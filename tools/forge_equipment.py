"""Build original game equipment in Blender 4.4. Run from the project root with
blender --background --factory-startup --python tools/forge_equipment.py
The script builds a new temporary scene. All measurements are in Blender metres.
"""
from pathlib import Path
from math import sin, cos, pi, tau, radians, sqrt, atan2
import struct
import json
import zlib
import bpy
import bmesh
import numpy as np
from mathutils import Vector, Matrix

ROOT = Path.cwd()
OUT = ROOT / "assets/models"
WORK = ROOT / "tmp/forge"
WORK.mkdir(parents=True, exist_ok=True)
(WORK / ".gdignore").touch()
N = 1024
S, H, A = "sakaaran_shield", "custom_mjolnir", "custom_stormbreaker"
# UV regions in bottom-left coordinates. Broad face artwork occupies the left square.
zones = dict(face=(0,0,768,768), steel=(0,768,384,256), dark=(384,768,384,256),
             gold=(768,768,256,256), leather=(768,384,256,384),
             wood=(768,128,256,256), light=(768,0,128,128), ivory=(896,0,128,128))
finishes = dict(face=([88,108,124],.41,.83),steel=([157,176,184],.32,.87),
                dark=([53,63,70],.42,.76),gold=([180,133,70],.38,.78),
                leather=([91,48,32],.66,.025),wood=([118,70,40],.59,.03),
                light=([115,232,255],.21,.18),ivory=([203,186,144],.52,.23))


def png(name, a):
    # Write the baked data channels directly, avoiding an extra view transform.
    def chunk(tag, data):
        return struct.pack(">I", len(data))+tag+data+struct.pack(">I",zlib.crc32(tag+data))
    raw = np.clip(a[::-1],0,255).astype(np.uint8)
    data = b''.join(b'\x00'+row.tobytes() for row in raw)
    file = WORK / (name+".png")
    file.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack(">IIBBBBB",N,N,8,2,0,0,0))+
                     chunk(b'IDAT',zlib.compress(data,5))+chunk(b'IEND',b''))
    return file


def bake(asset):
    """Rasterize procedural paint, cut channels, oxide and tool marks into PBR atlases."""
    rng = np.random.default_rng(482 + [S,H,A].index(asset))
    y,x = np.mgrid[:N,:N].astype('f')
    def field(nx,ny):
        lattice = rng.normal(size=(ny+1,nx+1)).astype('f')
        i,j = x*nx/N,y*ny/N
        f,g = i%1,j%1
        f,g = f*f*(3-2*f),g*g*(3-2*g)
        i,j = i.astype(int),j.astype(int)
        return (1-g)*(lattice[j,i]*(1-f)+lattice[j,i+1]*f)+g*(lattice[j+1,i]*(1-f)+lattice[j+1,i+1]*f)
    grain = rng.normal(size=x.shape).astype('f')
    mottled = field(10,10)*.42+field(40,40)*.33+field(145,145)*.24+grain*.17
    scratches = np.zeros_like(x)
    for _ in range(1150):
        i,j = rng.integers(0,N,2)
        n = int(rng.exponential(19)+3)
        a = rng.uniform(0,pi)
        k = np.arange(n)-n*.5
        scratches[(j+sin(a)*k).astype(int)%N,(i+cos(a)*k).astype(int)%N] = rng.uniform(.25,1)
    brush = field(8,870)
    pores = field(360,360)
    vein = np.sin(.76*x+3*field(23,4)+1.2*field(50,11))
    color = np.empty((N,N,3),dtype='f')
    luminous = np.zeros_like(color)
    rough,metal,height = [np.empty_like(x) for _ in range(3)]
    for key,(u,v,w,h) in zones.items():
        rgb,r,m = finishes[key]
        sl = np.s_[v:v+h,u:u+w]
        color[sl],rough[sl],metal[sl] = rgb,r,m
        height[sl] = (.065*brush+.042*grain-.135*scratches)[sl]
        if key in ('wood','leather'):
            detail = vein if key=='wood' else pores
            height[sl] += .16*detail[sl]
            color[sl] += detail[sl][...,None]*13
        if key=='light':
            luminous[sl] = [12,205,255]
    color += (mottled*11+grain*4+brush*6+scratches*42)[...,None]
    rough += .072*mottled+.032*grain-.16*scratches
    p = (x-384)/369
    q = (y-384)/369
    a = np.arctan2(q,p)
    r = np.hypot(p,q)
    face = (x<768)&(y<768)
    def paint(mask,rgb,gloss,metallic,depth=0):
        mask = mask&face
        color[mask] = rgb+(mottled[mask]*22+grain[mask]*5+scratches[mask]*55)[:,None]
        rough[mask] = gloss+mottled[mask]*.095
        metal[mask] = metallic
        height[mask] += depth
    if asset==S:
        wear = mottled+pores*.26+scratches*1.8
        intact = wear < .93
        paint(intact,[133,30,24],.51,.25,.19)
        # Offset chevrons in six radial fields, separated by charcoal enamel.
        tooth = np.abs((a*3/pi+.5)%1-.5)*2
        arrows = r+.19*tooth
        ivory = ((arrows>.54)&(arrows<.66)) | ((arrows>.72)&(arrows<.77)) | ((r>.853)&(r<.89))
        black = ((arrows>.655)&(arrows<.705)) | (tooth>.925) | ((r>.81)&(r<.845))
        paint(((tooth<.045)&(r<.8)&(r>.698))&intact,[239,179,109],.36,.68)
        paint(black & intact,[35,35,34],.6,.22)
        paint(ivory & (wear<.76),[225,213,177],.51,.18,.14)
        paint((np.abs(r-.795)<.006)&intact,[218,195,141],.35,.58)
        paint(((r>.34)&(r<.405))&(np.cos(a*48)>0),[42,40,39],.56,.35)
        paint((np.abs(r-.48)<.01)&intact,[198,141,72],.36,.72)
        height[face] -= ((wear>.93)&face)[face]*.28
    else:
        # Signed distance strokes are cut into the tangent height field before baking.
        def line(x1,y1,x2,y2):
            dx,dy=x2-x1,y2-y1
            t=np.clip(((p-x1)*dx+(q-y1)*dy)/(dx*dx+dy*dy),0,1)
            return np.hypot(p-x1-dx*t,q-y1-dy*t)
        cut = np.full_like(x,10)
        def strokes(points):
            for start,end in zip(points,points[1:]):
                np.minimum(cut,line(*start,*end),out=cut)
        if asset==H:
            for side in [-1,1]:
                for band in [-1,1]:
                    track = abs(q-(.77*side+band*.058*np.sin(p*20)))
                    paint((track<.019)&(abs(p)<.88),[200,162,96],.32,.82,.12)
            paint((abs(q)<.64)&(abs(p)<.86),[49,65,78],.45,.82,-.08)
            for sx in [-1,1]:
                strokes([(0,.56),(.18*sx,.12),(0,-.16),(.12*sx,-.33),(0,-.56)])
                strokes([(.33*sx,-.42),(.33*sx,.42),(.5*sx,.14),(.33*sx,-.07)])
                strokes([(.66*sx,.39),(.66*sx,-.39),(.8*sx,-.16)])
                strokes([(.55*sx,.38),(.66*sx,.12),(.79*sx,.41)])
        else:
            # Fine branching lightning in a swirled steel face.
            swirl = np.sin(54*r+4*np.sin(6*a)+mottled)
            color[face] += swirl[face,None]*8
            strokes([(-.94,.06),(-.58,.21),(-.33,.09),(-.1,.27),(.16,.11),(.49,.28),(.83,.2)])
            strokes([(-.33,.09),(-.16,-.12),(-.04,-.16),(.21,-.45),(.27,-.4),(.49,-.65)])
            strokes([(.16,.11),(.28,.4),(.5,.44),(.61,.7)])
            strokes([(-.16,-.12),(-.2,-.44),(-.14,-.51)])
        ratio = 1 if asset==H else .55
        paint(cut<.036*ratio,[16,23,28],.63,.63,-1.2)
        paint(cut<.014*ratio,[67,174,213],.23,.42,-.27)
        luminous[face] = (np.exp(-cut[face,None]/(.014*ratio))*[25,230,255])
    dy,dx = np.gradient(height)
    normal = np.stack((-dx,-dy,np.ones_like(x)),axis=2)
    normal /= np.linalg.norm(normal,axis=2)[...,None]
    orm = np.stack([np.ones_like(x),rough,metal],axis=2)
    result = {}
    for name,values in [('Albedo',color),('Normal',127.5+127.5*normal),('ORM',255*orm),('Emission',luminous)]:
        if name=='Emission' and asset==S:
            continue
        result[name] = png(asset+'_'+name,values)
    return result


def pbr(asset):
    paths = bake(asset)
    mat = bpy.data.materials.new(asset+' | Tempered')
    mat.use_nodes=True
    nodes = mat.node_tree.nodes
    link = mat.node_tree.links.new
    shader=nodes.get('Principled BSDF')
    tex={}
    for key,path in paths.items():
        t = nodes.new('ShaderNodeTexImage')
        t.image = bpy.data.images.load(str(path))
        if key in ['ORM','Normal']:
            t.image.colorspace_settings.name = 'Non-Color'
        tex[key] = t.outputs['Color']
    link(tex['Albedo'],shader.inputs['Base Color'])
    split=nodes.new('ShaderNodeSeparateColor')
    link(tex['ORM'],split.inputs[0])
    link(split.outputs[1],shader.inputs['Roughness'])
    link(split.outputs[2],shader.inputs['Metallic'])
    bump=nodes.new('ShaderNodeNormalMap')
    link(tex['Normal'],bump.inputs['Color'])
    link(bump.outputs[0],shader.inputs['Normal'])
    if 'Emission' in tex:
        link(tex['Emission'],shader.inputs['Emission Color'])
        shader.inputs['Emission Strength'].default_value=3.2
    return mat


def part(label,verts,faces,finish,bevel=0,smooth=False,art=None):
    mesh=bpy.data.meshes.new(label)
    mesh.from_pydata(verts,[],faces)
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    if bevel:
        edges = [e for e in bm.edges if e.is_manifold and e.calc_face_angle()>.48]
        if edges:
            bmesh.ops.bevel(bm,geom=edges,offset=bevel,segments=2,affect='EDGES',clamp_overlap=True)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    obj=bpy.data.objects.new(label,mesh)
    bpy.context.collection.objects.link(obj)
    mesh.materials.append(material)
    uv=mesh.uv_layers.new(name="UVMap")
    # Shared trim areas for small parts, hand-positioned front/back UVs for the three focal surfaces.
    for poly in mesh.polygons:
        normal=poly.normal
        axis=max(range(3),key=lambda k:abs(normal[k]))
        painted = art and axis==1 and (asset!=S or normal.y<0)
        x,y,w,h=zones['face' if painted else finish]
        for li in poly.loop_indices:
            pt=mesh.vertices[mesh.loops[li].vertex_index].co
            if painted:
                a,b,c,d=art
                u=.5+.48*(pt.x-a)/c
                v=.5+.48*(pt.z-b)/d
            else:
                i,j=((1,2),(0,2),(0,1))[axis]
                u=.5+pt[i]*(.96 if i<2 else .55)
                v=.5+(pt[j]-(.21 if asset==H else .08 if asset==A else 0))*(.56 if asset==A else .92)
            uv.data[li].uv=((x+max(6,min(w-6,w*u)))/N,(y+max(6,min(h-6,h*v)))/N)
        poly.use_smooth=smooth
    if smooth:
        for edge in mesh.edges:
            edge.use_edge_sharp=False
        mesh.set_sharp_from_angle(angle=.72)
    pieces.append(obj)
    return obj


def loft(label,rings,finish,bevel=0,smooth=False,art=None,closed=False,cap=True):
    n=len(rings[0])
    rows=len(rings)
    faces=[]
    for j in range(rows if closed else rows-1):
        for i in range(n):
            a=j*n
            b=(j+1)%rows*n
            k=(i+1)%n
            faces.append([a+i,a+k,b+k,b+i])
    if cap and not closed:
        faces.extend([list(reversed(range(n))),list(range(n*(rows-1),n*rows))])
    return part(label,[pt for row in rings for pt in row],faces,finish,bevel,smooth,art)


def panel(label,outline,y,depth,finish,b=0,art=None):
    return loft(label,[[(u,t,v) for u,v in outline] for t in (y-depth/2,y+depth/2)],finish,b,art=art)


def box(label,pos,dims,finish,b=0,art=None):
    x,y,z=pos
    u,v,w=[d*.5 for d in dims]
    return panel(label,[(x-u,z-w),(x+u,z-w),(x+u,z+w),(x-u,z+w)],y,v*2,finish,b,art)


def path(label,pts,radius,finish,n=8,loop=False):
    pts=list(map(Vector,pts))
    rings=[]
    # Parallel transport avoids the twist of a fixed up vector on curved branches.
    ref=None
    for j,pt in enumerate(pts):
        tangent=(pts[(j+1)%len(pts) if loop else min(j+1,len(pts)-1)]-pts[j-1 if j or loop else 0]).normalized()
        if ref is None:
            ref=Vector((1,0,0)) if abs(tangent.x)<.8 else Vector((0,1,0))
        ortho=tangent.cross(ref).normalized()
        ref=ortho.cross(tangent).normalized()
        r=radius[j] if isinstance(radius,list) else radius
        rings.append([pt+(ref*cos(tau*k/n)+ortho*sin(tau*k/n))*r for k in range(n)])
    return loft(label,rings,finish,smooth=True,closed=loop)


def hoop(label,r,y,thick,finish,n=56,center=(0,0),sides=6):
    path(label,[(center[0]+r*cos(i*tau/n),y,center[1]+r*sin(i*tau/n)) for i in range(n)],thick,finish,sides,True)


def lathe(label,profile,finish,n=24,center=(0,0),art=None):
    rings=[[(center[0]+r*cos(i*tau/n),y,center[1]+r*sin(i*tau/n)) for i in range(n)] for y,r in profile]
    return loft(label,rings,finish,smooth=True,art=art)


def ring_z(z,r,h,finish,n=16):
    path('Ferrule',[(0,0,z-h/2),(0,0,z+h/2)],r,finish,n)


def shield():
    # Shallow dished field, then individually relieved guard plates around the lip.
    lathe('Painted field',[(-.055,.424),(-.087,.441),(-.105,.398),(-.126,.265),(-.138,.12)],'dark',64,art=(0,0,.445,.445))
    for rad,y,thick,finish in [(.424,-.06,.017,'dark'),(.416,-.102,.009,'steel'),(.385,-.111,.005,'gold'),(.205,-.135,.006,'dark'),(.184,-.139,.007,'gold')]:
        hoop('Rolled lip',rad,y,thick,finish,44,sides=5)
    for j in range(16):
        a=tau*j/16
        rings=[]
        for k in range(5):
            t=a+(k-2)*.093
            rings.append([(r*cos(t),y,r*sin(t)) for r,y in [(.399,-.106),(.407,-.119),(.444,-.117),(.461,-.096),(.461,-.059),(.444,-.045),(.428,-.051),(.428,-.09)]])
        loft('Rim plate',rings,'steel' if j%4 else 'gold')
        for sign in [-1,1]:
            t=a+sign*.127
            lathe('Peened stud',[(-.116,.009),(-.121,.009),(-.125,.005)],'dark',6,(.425*cos(t),.425*sin(t)))
    lathe('Stepped boss',[(-.12,.184),(-.15,.17),(-.154,.152),(-.17,.146),(-.177,.115),(-.2,.088),(-.21,.047)],'steel',32)
    hoop('Boss molding',.133,-.176,.006,'gold',32)
    lathe('Blackened center',[(-.207,.055),(-.22,.045),(-.224,.027)],'dark',12)
    for j in range(6):
        t=j*tau/6
        panel('Sun ray',[(r*cos(t+s),r*sin(t+s)) for s,r in [(0,.236),(.123,.174),(0,.193),(-.123,.174)]],-.143,.012,'gold')
    # Recessed back, paired bowed leather loops, grip and squared bronze buckles.
    lathe('Liner',[(-.061,.362),(-.049,.337),(-.047,.27)],'leather',48)
    for r in [.24,.34]:
        hoop('Backing welt',r,-.047,.006,'gold' if r<.3 else 'dark',36,sides=5)
    path('Grip',[(0,0,-.142),(0,0,.142)],.023,'leather',14)
    for s in [-1,1]:
        box('Clamp',(0,-.024,s*.145),(.072,.082,.044),'gold',.005)
        x=s*.188
        folds=[]
        for k in range(13):
            y=-.046+.117*sin(pi*k/12)**.85
            z=-.184+.368*k/12
            folds.append([(x+dx,y+dy,z) for dx,dy in [(-.034,-.005),(.034,-.005),(.034,.005),(-.034,.005)]])
        loft('Oxhide arm loop',folds,'leather')
        for edge in [-1,1]:
            path('Strap binding',[(x+edge*.028,row[2][1],row[2][2]) for row in folds],.002,'gold',5)
        for z in [-.188,.188]:
            box('Strap anchor',(x,-.04,z),(.086,.022,.064),'dark')
            lathe('Anchor stud',[(-.03,.012),(-.02,.012),(-.017,.008)],'gold',8,(x,z))
        for z in [.04,.078]:
            box('Buckle rail',(x,.071,z),(.084,.012,.009),'gold')
        for dx in [-.04,.04]:
            box('Buckle side',(x+dx,.071,.059),(.008,.012,.048),'gold')


def hammer():
    # Stepped octagonal cheek windows on a deep chamfered billet.
    box("Forging",(0,0,.416),(.616,.314,.348),'steel',.041)
    for s in [-1,1]:
        box("Striking cap",(s*.309,0,.416),(.087,.303,.334),'dark',.021)
        box("Burnished end",(s*.35,0,.416),(.023,.275,.298),'steel',.009)
        box("End binding",(s*.284,0,.416),(.018,.315,.346),'gold',.005)
        for w,h,y,f in [(.259,.148,.155,'dark'),(.247,.136,.161,'gold'),(.236,.126,.166,'steel')]:
            c=.028
            pts=[(-w+c,-h),(w-c,-h),(w,-h+c),(w,h-c),(w-c,h),(-w+c,h),(-w,h-c),(-w,-h+c)]
            panel('Inlaid cheek',[(x,z+.416) for x,z in pts],y*s,.011,f,.002,(0,.416,w,h) if f=='steel' else None)
        for x in [-.207,.207]:
            for z in [.317,.515]:
                lathe('Inlay pin',[(s*.171,.009),(s*.175,.008),(s*.177,.005)],'gold',8,(x,z))
        # Fluted strike faces with a darker central stamp.
        for k in range(3):
            box("Die mark",(s*.362,0,.416+(k-1)*.055),(.003,.17-abs(k-1)*.035,.006),'dark')
    ring_z(.601,.105,.026,'dark',32)
    ring_z(.617,.079,.012,'gold',32)
    ring_z(.629,.066,.014,'steel',24)
    ring_z(0,.036,.51,'leather',20)
    for j in range(11):
        z=-.235+.044*j
        # Overlapping tilted leather bands with a contrasting narrow stitched border.
        for b,r,f in [(0,.04,'leather'),(.018,.041,'dark')]:
            rings=[]
            for dz in ([-.020,.018] if b==0 else [-.002,.002]):
                rings.append([(r*cos(tau*i/16),r*sin(tau*i/16),z+b+dz+.011*cos(tau*i/16)) for i in range(16)])
            loft('Bias wrap',rings,f,smooth=True,cap=False)
    for s in [-1,1]:
        for j,(radius,h) in enumerate([(.059,.022),(.048,.021),(.052,.009)]):
            ring_z(s*(.231-j*.019),radius,h,['steel','dark','gold'][j])
    ring_z(-.262,.061,.028,'dark')
    ring_z(-.282,.047,.016,'gold')
    hoop('Pommel loop',.047,0,.011,'steel',24,(0,-.326),8)


def axe():
    # Quad strips sweep from the socket to the hooked beard. Thin outer facets catch grazing light.
    sections=[]
    for j in range(25):
        t=j/24
        s=2*t-1
        outer=.539-.146*s*s-.055*t**6
        z=.858-.829*t
        inner=.066+.042*sin(t*pi)
        top=.712-.236*t
        row=[]
        for u,d in [(0,.085),(.33,.076),(.825,.045),(.862,.037),(1,.003)]:
            row.append((inner+(outer-inner)*u,d,top*(1-u)+z*u+.035*sin(pi*u)*(1-2*t)+.108*sin(pi*u)*t**6))
        sections.append(row)
    for side in [-1,1]:
        for a,b,f in [(0,2,'dark'),(2,3,'gold'),(3,4,'steel')]:
            rows=[[(x,side*y,z) for x,y,z in row[a:b+1]] for row in sections]
            verts=sum(rows,[])
            w=b-a+1
            faces=[[j*w+k,j*w+k+1,(j+1)*w+k+1,(j+1)*w+k] for j in range(24) for k in range(w-1)]
            if side<0:
                faces=[face[::-1] for face in faces]
            part('Honed crescent',verts,faces,f,art=(.281,.492,.227,.393) if a==0 else None,smooth=True)
    for strip in [sections[0],sections[-1],[row[0] for row in sections],[row[-1] for row in sections]]:
        pts=[(x,y*side,z) for x,y,z in strip for side in (-1,1)]
        part('Spine',pts,[[i,i+1,i+3,i+2] for i in range(0,len(pts)-2,2)],'steel')
    box('Eye',(0,0,.594),(.195,.203,.284),'dark',.026)
    panel('Hammer poll',[(-.34,.745),(-.04,.683),(-.04,.504),(-.34,.452)],0,.222,'steel',.023)
    box('Poll cap',(-.334,0,.598),(.082,.269,.32),'dark',.019)
    box('Poll face',(-.378,0,.598),(.029,.24,.293),'steel',.012)
    box('Poll band',(-.293,0,.598),(.016,.24,.268),'gold',.006)
    for side in [-1,1]:
        panel('Poll cheek',[(-.27,.679),(-.105,.65),(-.105,.555),(-.27,.523)],side*.112,.012,'dark',.003)
        for i in range(3):
            x=-.243+i*.051
            path('Vein',[(x,side*.12,.63),(x+.021,side*.12,.603),(x,side*.12,.566)],.003,'light',5)
    def limb(t):
        return Vector((.03*sin(t*7)-.009,.009*sin(t*11),-.63+1.404*t))
    path('Heartwood',[limb(i/35) for i in range(36)],[.037+.014*cos(i*.18)**2 for i in range(36)],'wood',12)
    for strand in range(6):
        points=[]
        seam=[]
        radii=[]
        for k in range(35):
            t=k/34
            phase=2.3*pi*t+strand*tau/6+.28*sin(11*t+strand)
            r=.041+.018*t**4+.011*cos(t*13+strand)**2
            vec=Vector((cos(phase),sin(phase),0))
            bulb=.068*max(0,sin((t-.731)*11.7)) if t>.731 else 0
            pt=limb(t)+vec*(r+bulb)
            radius=(.011+.018*t**4)*(.86+.14*sin(32*t+strand))
            points.append(pt)
            radii.append(radius)
            seam.append(pt+vec*radius*.9)
        path('Twisting root',points,radii,'leather' if strand%2 else 'wood',8)
        if strand%2==0:
            path('Live sap',seam[19:32],.0026,'light',5)
    for side in [-1,1]:
        for s in [-1,1]:
            root=[(.018*s,side*.048,.296),(.05*s,side*.092,.451),(.116*s,side*.133,.53),(.153*s,side*.125,.64),(.092*s,side*.119,.725),(.04*s,side*.071,.762)]
            path('Root claw',root,[.018,.034,.032,.026,.018,.009],'wood',10)
        path('Fork',[(.09,side*.12,.56),(.181,side*.091,.629),(.245,side*.074,.662),(.325,side*.058,.707)],[.03,.022,.015,.003],'wood',8)
        path('Fork',[(.106,side*.12,.54),(.164,side*.09,.462),(.236,side*.071,.382),(.277,side*.061,.29)],[.026,.018,.014,.003],'wood',8)
    for j in range(4):
        t=(j*1.37)
        pts=[]
        for k in range(22):
            f=k/21
            a=t+f*6
            pts.append((.088*cos(a)*(.76+.33*sin(pi*f)),.127*sin(a),.392+f*.332))
        path('Heartwood knot',pts,[.006+.013*sin(pi*k/21) for k in range(22)],'wood',7)
    for j in range(9):
        t=(.48+j*.033)/1.404
        pos=limb(t)
        path('Grip binding',[pos-Vector((0,0,.013)),pos+Vector((0,0,.013))],.062,'leather' if j not in (0,8) else 'gold',16)


def export_asset(asset):
    bpy.ops.object.select_all(action='DESELECT')
    for obj in pieces:
        obj.select_set(True)
    bpy.context.view_layer.objects.active=pieces[0]
    bpy.ops.object.join()
    obj=bpy.context.object
    obj.name=asset
    obj.data.name=asset+'_mesh'
    if asset==S:
        obj.data.transform(Matrix.Rotation(radians(-116),4,'Z'))
    # Bake n-gons before tangent generation to preserve the authored normal maps.
    bm=bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()
    tris=sum(len(f.vertices)-2 for f in obj.data.polygons)
    print('MESH',asset,tris,flush=True)
    if tris>=10000:
        raise ValueError("Too many triangles")
    target=WORK/(asset+'.glb')
    bpy.ops.export_scene.gltf(filepath=str(target),export_format='GLB',use_selection=True,
                              export_yup=True,export_animations=False,export_tangents=True,
                              export_image_format='AUTO',export_materials='EXPORT')
    data=target.read_bytes()
    length=struct.unpack_from('<I',data,12)[0]
    model=json.loads(data[20:20+length])
    assert all("TANGENT" in p["attributes"] for mesh in model["meshes"] for p in mesh["primitives"])
    binary=data[28+length:]
    for image in model['images']:
        view=model['bufferViews'][image['bufferView']]
        offset=view.get('byteOffset',0)
        assert binary[offset:offset+4]==b'\x89PNG'
        assert struct.unpack_from('>II',binary,offset+16)==(1024,1024)
    for mat in model['materials']:
        assert 'normalTexture' in mat
        assert 'baseColorTexture' in mat['pbrMetallicRoughness']
        assert 'metallicRoughnessTexture' in mat['pbrMetallicRoughness']
        if asset!=S:
            assert 'emissiveTexture' in mat
    exported=sum(model['accessors'][p['indices']]['count']//3 for mesh in model['meshes'] for p in mesh['primitives'])
    print('GLB',asset,exported,len(model['images']),len(data),flush=True)
    assert 0<exported<10000 and len(model['materials'])==1
    (OUT/target.name).write_bytes(data)
    bpy.data.objects.remove(obj,do_unlink=True)


if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for asset,build in [(S,shield),(H,hammer),(A,axe)]:
        pieces=[]
        material=pbr(asset)
        build()
        export_asset(asset)


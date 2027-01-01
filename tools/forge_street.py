"""Original Breakwater cast and traffic. Run with Blender 4.5.11 LTS from the repo.
Metres. Author in game axes (X right, Y up, Z forward), convert on creation.
UV0/UV1 carry the two bone indices, blend, surface finish and wheel pivots.
"""
from math import sin, cos, pi, sqrt, radians, acos, atan2
from pathlib import Path
from struct import pack
import bpy
from mathutils import Matrix, Vector, Quaternion

BASE = Path(__file__).resolve().parents[1]
ART = BASE / "art/street"
ART.mkdir(exist_ok=True)
assert bpy.app.version[:3] == (4, 5, 11)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.fps = 30
C = Matrix.Rotation(pi/2,4,'X')
def pt(p):
    return C @ Vector(p)

# Deform bone order is also the palette order.
joints = {}
def link(name, parent, p, q):
    joints[name] = (parent,p,q)
link('Hips',None,(0,.91,0),(0,1.11,0))
link('Spine','Hips',(0,1.11,0),(0,1.47,0))
link('Head','Spine',(0,1.47,0),(0,1.77,0))
for s,side in [(-1,'.L'),(1,'.R')]:
    link('Sleeve'+side,'Spine',(s*.211,1.405,0),(s*.248,1.115,-.021))
    link('Cuff'+side,'Sleeve'+side,(s*.248,1.115,-.021),(s*.245,.83,.029))
    link('Thigh'+side,'Hips',(s*.101,.91,0),(s*.104,.495,.023))
    link('Calf'+side,'Thigh'+side,(s*.104,.495,.023),(s*.105,.087,0))
    link('Boot'+side,'Calf'+side,(s*.105,.087,0),(s*.105,.087,.166))

arm=bpy.data.armatures.new('Promenade')
rig=bpy.data.objects.new('StreetRig',arm)
scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active=rig
rig.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
for name,(parent,a,b) in joints.items():
    bone=arm.edit_bones.new(name)
    bone.head, bone.tail=pt(a),pt(b)
    if parent:
        bone.parent=arm.edit_bones[parent]
bpy.ops.object.mode_set(mode='OBJECT')
rig.show_in_front=True
scene.frame_end=31
scene.frame_start=0
rig.animation_data_create()
# One 32-frame row block per action, with a duplicate terminal pose for loops.
poses=bytearray()
actions=['Walk','Idle','Turn','Stop','Start','Look','Avoid','React']
for state in actions:
    action=bpy.data.actions.new(state)
    action.use_fake_user=True
    rig.animation_data.action=action
    for frame in range(32):
        t=frame/31
        a=t*2*pi
        pulse=sin(pi*t)**2
        stride={'Idle':0,'Stop':(1-t)**2,'Start':1-(1-t)**2,'Look':.03,
                'Turn':.65,'React':.74}.get(state,1)
        lean={'Turn':-.13,'Avoid':.12,'React':-.14}.get(state,0)*pulse
        look={'Turn':.55,'Look':.85,'React':-.88,'Avoid':-.52}.get(state,0)*pulse
        def rot(x=0,y=0,z=0):
            return Quaternion((1,0,0),x) @ Quaternion((0,1,0),y) @ Quaternion((0,0,1),z)
        hip=rot(0,.089*sin(a)*stride,.044*cos(a)*stride)
        chest=rot(.025+.045*stride+.06*lean,-.158*sin(a)*stride+look*.38,lean-.042*cos(a)*stride)
        angles={'Hips':hip,'Spine':chest,'Head':rot(-.041+.041*sin(a),look+.043*sin(a),-lean*.5)}
        shift=Vector((.031*cos(a)*stride,(.040*cos(2*a)-.046)*stride-.005+.002*sin(a),0))
        for s,side in [(-1,'.L'),(1,'.R')]:
            u=a+(pi if s<0 else 0)
            travel=sin(u)*stride
            # Stance moves backwards at a constant 1.44 m per cycle.
            # Solve for the ankle in the sagittal plane using the two links.
            phase=(u/(2*pi)+.25)%1.
            swing=max(0,-cos(u))**2*stride
            recovery=max(0,phase*2-1)
            z=((.25-phase)*1.44 if phase<=.5 else .36*(6*recovery**2-4*recovery**3-1))*stride
            z+=s*.101*.089*sin(a)*stride
            height=.823+shift.y+s*.101*.044*cos(a)*stride-.119*swing
            joint=acos(min(1,(z*z+height*height-.4156**2-.4086**2)/(2*.4156*.4086)))
            thigh=atan2(-z,height)-atan2(.4086*sin(joint),.4156+.4086*cos(joint))+.055
            knee=joint-.111
            angles['Thigh'+side]=rot(thigh,0,-.081*cos(a)*stride)
            angles['Calf'+side]=rot(knee)
            angles['Boot'+side]=rot(-thigh-knee+.31*swing-.065*max(0,-travel)**5)
            fear=pulse if state=='React' else 0
            angles['Sleeve'+side]=rot(-.33*travel+.091-.36*fear,.055*s,s*(.037+fear*.21))
            angles['Cuff'+side]=rot(-.23-.14*max(0,travel)-fear*.89,0,-s*.04)
        for b in rig.pose.bones:
            basis=b.bone.matrix_local.to_quaternion()
            b.rotation_mode='QUATERNION'
            q=C.to_quaternion() @ angles[b.name] @ C.to_quaternion().inverted()
            b.rotation_quaternion=basis.inverted() @ q @ basis
            b.location=basis.inverted() @ pt(shift) if b.name=='Hips' else Vector()
            for prop in ['rotation_quaternion','location']:
                b.keyframe_insert(prop,frame=frame,group=b.name)
        scene.frame_set(frame)
        bpy.context.view_layer.update()
        for name in joints:
            m=C.inverted() @ rig.pose.bones[name].matrix @ arm.bones[name].matrix_local.inverted() @ C
            for row in list(m)[:3]:
                poses.extend(pack('<4f',*row))
rig.animation_data.action=bpy.data.actions['Walk']
scene.frame_set(0)
assert len(poses)==13*48*32*8
(BASE/'world/Promenade.poses').write_bytes(poses)

def begin():
    global vs,faces,attributes,smooth
    vs,faces,attributes,smooth=[],[],[],[]

def rgb(code):
    return tuple(((int(code[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4))

def vertex(pos,tint,joint,rough):
    vs.append(pt(pos))
    if isinstance(joint,str):
        joint=(joint,joint,0.)
    if isinstance(joint[0],str):
        b,c,w=joint
        pair=(list(joints).index(b),list(joints).index(c),w)
    else:
        pair=joint
    attributes.append((rgb(tint),*pair,rough))

def face(indices,soft=False):
    faces.append(tuple(indices))
    smooth.append(soft)

def rings(rows,tint,joint,rough=.74,n=12,power=1,soft=True):
    # Cross-sections in increasing Y. Each row can carry a different skin blend.
    start=len(vs)
    for h,(x,y,z,w,d,*extra) in enumerate(rows):
        for i in range(n):
            a=(i+.5)*2*pi/n
            u,v=(f*abs(f)**(power-1) for f in (cos(a),sin(a)))
            vertex((x+w*u,y,z+d*v),tint,extra[0] if extra else joint,rough)
        if h:
            k=start+(h-1)*n
            for i in range(n):
                j=(i+1)%n
                face((k+i,k+n+i,k+n+j,k+j),soft)
    face(range(start,start+n))
    face(reversed(range(len(vs)-n,len(vs))))

def orb(p,size,tint,joint,rough=.74,n=10):
    x,y,z=p
    w,h,d=size
    rings([(x,y+h*sin(a),z,w*cos(a),d*cos(a)) for a in (-1.45,-.85,-.33,.33,.85,1.45)],tint,joint,rough,n)

def box(p,size,tint,joint=(0,0,0),rough=.5,angle=0):
    k=len(vs)
    for dy in [-1,1]:
        for dx,dz in [(-1,-1),(1,-1),(1,1),(-1,1)]:
            x,y,z=dx*size[0]/2,dy*size[1]/2,dz*size[2]/2
            vertex((p[0]+x,p[1]+y*cos(angle)-z*sin(angle),p[2]+z*cos(angle)+y*sin(angle)),tint,joint,rough)
    for f in [(0,1,2,3),(7,6,5,4),(4,5,1,0),(5,6,2,1),(6,7,3,2),(7,4,0,3)]:
        face(k+i for i in f)

models=[]
def build(name,human=False):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vs,[],faces)
    mesh.update()
    assert not mesh.validate(),name
    for p,flag in zip(mesh.polygons,smooth):
        p.use_smooth=flag
    layer=mesh.color_attributes.new(name="Color",type="FLOAT_COLOR",domain="POINT")
    for e,item in zip(layer.data,attributes):
        e.color=(*item[0],1)
    for k in [0,1]:
        uv=mesh.uv_layers.new(name=['Links','Finish'][k])
        for li,loop in enumerate(mesh.loops):
            _,a,b,w,r=attributes[loop.vertex_index]
            uv.data[li].uv=(a,1-b) if not k else (w,1-r)
    obj=bpy.data.objects.new(name,mesh)
    scene.collection.objects.link(obj)
    models.append(obj)
    if human:
        obj.parent=rig
        obj.modifiers.new("Skin","ARMATURE").object=rig
        links=[obj.vertex_groups.new(name=b) for b in joints]
        for i,(_,a,b,w,_) in enumerate(attributes):
            links[a].add([i],1-w,'REPLACE')
            if w:
                links[b].add([i],w,'REPLACE')
    print("STREET_MESH",name,len(vs),len(faces))
    return obj
# Shared joint positions, independently cut garments and accessories.
for k,title in enumerate(['Rigger','Commuter','Courier']):
    begin()
    skin=['ad7154','774739','e2a681'][k]
    hair=['302120','261d21','623d27'][k]
    cloth=['bf5025','355765','dbb565'][k]
    hem=['663f30','172f40','526044'][k]
    pants=['263343','373033','334743'][k]
    head='Head'
    chest='Spine'
    hips='Hips'
    mid=(hips,chest,.52)
    rings([(0,.826,0,.146,.098),(0,.925,0,.18,.129),(0,1.02,0,.155,.119)],pants,hips)
    width=(1.09,.95,1)[k]
    low=[.942,.703,.968][k]
    rings([(0,low,-.01,.21*width,.151,hips),(0,.999,0,.186*width,.139,hips),
           (0,1.089,0,.17*width,.119,mid),(0,1.218,0,.16*width,.113),
           (0,1.335,.012,.191*width,.134),(0,1.416,0,.214*width,.107),
           (0,1.46,0,.113,.083)],cloth,chest,n=18,power=.8)
    rings([(0,low-.003,0,.21*width,.156),(0,low+.044,0,.211*width,.152)],hem,hips)
    rings([(0,1.395,0,.062,.068),(0,1.53,0,.057,.056),(0,1.568,.006,.055,.059)],skin,head)
    # Chin, cheek, brow and crown, with a shaped nose, lips and ears.
    rings([(0,1.49,.066,.033,.035),(0,1.514,.034,.065,.074),
           (0,1.566,.016,.081,.094),(0,1.607,.007,.088,.1),
           (0,1.66,0,.088,.105),(0,1.715,-.003,.084,.089),
           (0,1.747,0,.055,.057)],skin,head,.58,16,.85)
    rings([(0,1.56,.104,.016,.012),(0,1.575,.115,.016,.018),
           (0,1.611,.103,.009,.006)],skin,head,.56,8)
    orb((0,1.539,.109),(.024,.004,.003),'703d39',head,n=8)
    orb((0,1.688,-.019),(.099,.093,.117),hair,head)
    box((0,1.238,.134),(.011,.404,.012),hem,chest)
    for s,side in [(-1,'.L'),(1,'.R')]:
        orb((s*.088,1.584,.001),(.017,.031,.019),skin,head,n=7)
        orb((s*.037,1.6,.103),(.014,.005,.004),'3e2c29',head,n=8)
        box((s*.038,1.615,.101),(.036,.006,.005),hair,head)
        arm1,arm2='Sleeve'+side,'Cuff'+side
        thigh,shin,shoe='Thigh'+side,'Calf'+side,'Boot'+side
        rings([(s*.25,.86,.03,.039,.043,arm2),(s*.252,1.038,-.007,.057,.063,arm2),
               (s*.248,1.114,-.021,.057,.064,(arm1,arm2,.5)),
               (s*.232,1.25,-.012,.063,.072),(s*.204,1.401,0,.069,.089),
               (s*.187,1.44,.001,.047,.048,(arm1,chest,.58))],cloth,arm1)
        rings([(s*.25,.839,.028,.046,.054),(s*.25,.898,.023,.048,.056)],hem,arm2)
        orb((s*.248,.787,.044),(.032,.079,.041),skin,arm2)
        orb((s*.221,.797,.078),(.013,.04,.02),skin,arm2,n=7)
        rings([(s*.104,.106,0,.06,.069,shin),(s*.104,.314,-.012,.069,.081,shin),
               (s*.104,.481,.021,.066,.078,(thigh,shin,.68)),
               (s*.104,.55,.019,.074,.088,(thigh,shin,.17)),
               (s*.098,.736,0,.086,.101),(s*.096,.876,0,.094,.11),
               (s*.087,.955,0,.081,.093,(thigh,hips,.68))],pants,thigh,n=12)
        rings([(s*.104,.004,.052,.063,.139),(s*.104,.03,.052,.067,.144),
               (s*.104,.07,.046,.064,.133),(s*.104,.115,0,.056,.066)],'262126',shoe,.61,12,.64)
        rings([(s*.104,.003,.055,.067,.143),(s*.104,.024,.055,.069,.144)],'ad9676',shoe,.72,12,.64)
        box((s*.101,1.087,.112),(.098,.101,.034),hem,mid)
        box((s*.101,1.142,.117),(.106,.019,.041),cloth,mid)
        if k==0:
            box((s*.115,1.301,.121),(.041,.226,.038),'eddf9a',chest,.34)
            box((s*.171,.725,0),(.057,.146,.141),'384558',thigh)
            rings([(s*.234,1.215,-.01,.071,.08),(s*.232,1.252,-.01,.071,.08)],'faf0b5',arm1)
        elif k==1:
            orb((s*.075,1.583,-.046),(.048,.12,.087),hair,head)
            box((s*.038,1.598,.111),(.062,.031,.012),'2c1f1f',head,.18)
            box((s*.109,1.312,.137),(.033,.171,.026),hem,chest)
        else:
            box((s*.144,1.307,.113),(.04,.27,.061),'434334',chest)
            box((s*.135,1.232,-.185),(.05,.24,.106),hem,chest)
    if k==0:
        orb((0,1.703,0),(.114,.098,.13),'e38e24',head,.39)
        orb((0,1.676,.022),(.128,.014,.149),'f6ad48',head,.4)
        rings([(0,1.237,0,.203,.147),(0,1.285,0,.212,.151)],'f2da82',chest,.4)
    elif k==1:
        orb((0,1.743,-.115),(.08,.082,.074),hair,head)
        for y in [1.417,1.45,1.471]:
            orb((0,y,.007),(.135,.043,.124),'a54431',chest)
        box((.045,1.306,.154),(.074,.245,.025),'b35234',chest)
        box((.194,.999,-.035),(.126,.209,.22),'5d362b',hips,.52)
    else:
        rings([(0,1.633,0,.099,.118),(0,1.679,0,.108,.128),(0,1.739,0,.091,.103),
               (0,1.786,-.031,.054,.069)],'344233',head)
        box((0,1.239,-.196),(.303,.407,.166),'574536',chest)
        box((0,1.382,-.259),(.319,.128,.081),hem,chest)
        box((0,1.229,-.287),(.21,.017,.019),'e7cdb5',chest)
    build(title,True)
# Hub-axis tyres. A shared pivot per vertex lets one instanced mesh roll
# four tyres while its sprung chassis pitches independently.
def tyre(side,z,r,detail):
    n=20 if detail else 9
    h=r+.008
    pivot=(h,z,1.)
    for x,w,tint,sheen in [(.87,r,'161b20',.81),(.99,r*.65,'515860',.35),(1.01,r*.51,'24272a',.48)][:3 if detail else 2]:
        offset=len(vs)
        depth=.12 if x<.9 else .015
        for axis in (side*x-depth,side*x+depth):
            for i in range(n):
                a=i*2*pi/n
                vertex((axis,h+w*cos(a),z+w*sin(a)),tint,pivot,sheen)
        for i in range(n):
            j=(i+1)%n
            face((offset+i,offset+j,offset+j+n,offset+i+n),True)
        face(reversed(range(offset,offset+n)))
        face(range(offset+n,offset+n*2))
    if detail:
        for j in range(6):
            box((side*1.031,h,z),(.021,r*1.15,.033),'a0aab1',pivot,.24,j*pi/6)
        box((side*1.05,h,z),(.027,.095,.098),'414648',pivot,.35)

paint=['a23226','26616b','e6dfc9','d48225']
trim='212930'
glass='1a3442'
chrome='aab6b8'
fixed=(0,0,0)
for k,model in enumerate(['Saloon','Ranger','Parcel','Service']):
    for near in [True,False]:
        begin()
        p=paint[k]
        crown=[1.48,1.76,2.16,1.86][k]
        sill=[.888,1.061,1.03,1.12][k]
        zmid=[-.17,-.33,-.29,.51][k]
        half=[1.49,1.69,1.84,.889][k]
        rear=zmid-half
        front=zmid+half
        radius=[.325,.384,.347,.395][k]
        # Belt crease, tapering bonnet and compound greenhouse.
        rings([(0,.28,0,.84,2.01),(0,.47,0,.975,2.227),
               (0,sill-.18,0,.992,2.216),(0,sill,.01,.912,2.066),
               (0,sill+.023,0,.885,1.97)],p,fixed,.32,20 if near else 10,.238,False)
        rings([(0,sill,zmid,.923,half),(0,crown-.064,zmid-.123,.777,half-(.367 if k<2 else .19))],
              glass,fixed,.148,16 if near else 8,.21,False)
        box((0,crown-.026,zmid-.122),(1.603,.096,2*half-(.66 if k<2 else .32)),p,rough=.28)
        if k==2:
            box((0,1.369,-.804),(1.876,1.54,2.499),p,rough=.41)
            if near:
                for j in range(3):
                    for s in [-1,1]:
                        box((s*.949,1.26+j*.15,-.79),(.019,.068,2.46-j*.34),'bd5229')
                        box((s*.467,1.552,-2.071),(.902,1.081,.077),'c4c1af')
                box((0,1.554,-2.113),(.019,1.062,.019),trim)
        if k==3:
            box((0,1.121,-1.23),(1.77,.09,1.52),trim)
            for s in [-1,1]:
                box((s*.85,1.204,-1.135),(.153,.266,1.85),p)
                box((s*.75,1.526,-.496),(.081,.76,.084),chrome)
                box((s*.759,1.924,-.31),(.07,.08,3.15),trim)
            for j in range(5):
                box((0,1.994,-1.49+j*.61),(1.71,.075,.079),chrome)
        for s in [-1,1]:
            for axle in [-1.434,1.397]:
                tyre(s,axle,radius,near)
            box((s*.616,sill-.166,2.16),(.517,.131,.092),'fff1c7',rough=.11)
            box((s*.713,sill-.174,-2.142),(.393,.169,.142),'bd1725',rough=.12)
            if near:
                for i in range(3):
                    box((s*(.52+.105*i),sill-.165,2.216),(.072,.082,.028),'eef8ff',rough=.16)
                for j in ([.52] if k>=2 else [-1.34,-.27,.981]):
                    box((s*.983,sill-.257,j),(.014,.468,.015),trim)
                    box((s*.982,sill-.142,j+.148),(.037,.041,.199),chrome,rough=.31)
                for frac in ([.01,.84] if k>=2 else [.12,.47,.85]):
                    box((s*.84,(sill+crown)*.5,rear+2*half*frac),(.16,crown-sill,.086),trim)
                box((s*.925,sill+.02,zmid),(.031,.039,2*half),chrome)
                box((s*1.037,sill+.111,front-.292),(.268,.128,.216),p,rough=.3)
                box((s*1.057,sill+.113,front-.41),(.188,.097,.025),glass,rough=.12)
                box((s*.983,.394,0),(.067,.109,2.065),trim)
                if k in [1,2]:
                    box((s*.654,crown+.071,zmid-.126),(.065,.076,2*half-.81),trim)
        for s in [-1,1]:
            box((0,.432,s*2.19),(1.823,.146,.138),trim)
            box((0,.526,s*2.267),(.493,.142,.034),'e4dfd3')
        box((0,sill-.19,2.202),(.709,.269,.051),trim)
        if near:
            for j in range(4):
                box((0,sill-.281+j*.059,2.231),(.68,.017,.024),chrome,rough=.3)
            for s in [-1,1]:
                box((s*.591,.471,-2.27),(.261,.041,.024),'ab211c')
        build(model+('' if near else 'Far'))

# Save editable skinned humans and static vehicles. Export the runtime vertex
# streams in bind pose, with motion in the checked, uncompressed float palette.
for i,ob in enumerate(models):
    ob.location.x=(i+1)*3
    if i<3:
        ob.location.x=0
        ob.hide_set(i!=0)
        ob.modifiers[0].use_deform_preserve_volume=False
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(ART/'Promenade.blend'),compress=True)
bpy.ops.object.select_all(action='DESELECT')
for ob in models:
    ob.hide_set(False)
    ob.select_set(True)
    ob.modifiers.clear()
    ob.vertex_groups.clear()
    ob.parent=None
    ob.location=(0,0,0)
bpy.ops.export_scene.gltf(filepath=str(BASE/'world/Promenade.glb'),export_vertex_color='ACTIVE',
                          export_animations=False,export_skins=False,use_selection=True)

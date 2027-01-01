"""Build Kestrel's editable flight suit on the Phase 2 rig. Blender 4.5.11 LTS."""
from pathlib import Path
from math import pi, cos, sin, radians
import sys
import json

import bpy
from mathutils import Vector, Quaternion

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "art/hero"
target = ROOT / "art/hero/Kestrel.blend"
assert bpy.app.background and "--replace-suit" in sys.argv
bpy.ops.wm.open_mainfile(filepath=str(target))
rig = bpy.data.objects["Hero"]
old = bpy.data.objects["Kestrel"]
bpy.data.objects.remove(old,do_unlink=True)
if "Kestrel | detail study" in bpy.data.collections:
    study = bpy.data.collections["Kestrel | detail study"]
    for part in list(study.objects):
        bpy.data.objects.remove(part,do_unlink=True)
    bpy.data.collections.remove(study)
for data in list(bpy.data.meshes):
    if not data.users:
        bpy.data.meshes.remove(data)
for m in list(bpy.data.materials):
    if not m.users:
        bpy.data.materials.remove(m)
scene = bpy.context.scene
mats, verts, faces, slots, weights, coords = [], [], [], [], [], []


def finish(name, rgb, metal, rough, light=0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    shader = m.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*rgb, 1)
    shader.inputs["Metallic"].default_value = metal
    shader.inputs["Roughness"].default_value = rough
    m.diffuse_color = (*rgb, 1)
    if light:
        shader.inputs["Emission Color"].default_value = (*rgb, 1)
        shader.inputs["Emission Strength"].default_value = light
    mats.append(m)
    return len(mats)-1


knit = finish("K3 Knit",(.015,.024,.032),.02,.84)
steel = finish("K3 Blue",(.015,.072,.085),.41,.51)
gold = finish("K3 Brass",(.59,.263,.072),.89,.38)
bone = finish("K3 Enamel",(.576,.526,.401),.23,.51)
rubber = finish("K3 Elastomer",(.008,.011,.013),.04,.62)
lens = finish("K3 Lens",(.005,.020,.026),.56,.139)
lit = finish("K3 Amber",(1,.368,.06),.2,.24,2.4)
titan = finish("K3 Titanium",(.086,.113,.127),.73,.48)
def loft(joint, rows, material, start=None, end=None, power=.88, n=24, shape=None):
    """Cross sections in metres or fractional distance down a joint. Duplicate UV seam."""
    origin = Vector(start or (0,0,0))
    axis = Vector(end)-origin if end else Vector((0,0,1))
    side = Vector((0,1,0)).cross(axis).normalized()
    if side.length<.001: side=Vector((1,0,0))
    front = axis.normalized().cross(side)
    base = len(verts)
    for i, row in enumerate(rows):
        z, width, depth, *offset = row
        for k in range(n+1):
            angle = 2*pi*k/n
            x, y = cos(angle), sin(angle)
            u, v = (a*abs(a)**(power-1) if abs(a)>1e-8 else 0 for a in (x,y))
            p = origin + axis*z + side*(u*width) + front*(v*depth+(offset[0] if offset else 0))
            if shape:
                p += shape(u,v,i)
            weights.append(joint(z) if callable(joint) else {joint:1})
            coords.append((k/n, i/(len(rows)-1)))
            verts.append(p)
            if i and k:
                b = len(verts)-1
                faces.append((b-n-2,b-n-1,b,b-1))
                slots.append(material)
    top = base+(n+1)*(len(rows)-1)
    faces.extend([tuple(range(base+n-1,base-1,-1)),tuple(range(top,top+n))])
    slots.extend([material,material])


def seam(joint, a, b, w, mat, depth=None):
    d = depth or w
    loft(joint,[(0,w*.6,d*.6),(.06,w,d),(.94,w,d),(1,w*.6,d*.6)],mat,a,b,.56,7)


def torso(z):
    a = max(0,min(1,(z-1.01)/.15))
    b = max(0,min(1,(z-1.21)/.14))
    return {"Pelvis":1-a,"Spine":a-b,"Chest":b}



# A shell is a domed polygon with an inset bevel. Normal faces the viewer
# on either the front (+Y) or the back (-Y) of the rig.
def shell(j, pts, mat, back=1, bevel=.085, rise=.006):
    p=[Vector((x,y*back,z)) for x,y,z in pts]
    c=sum(p,Vector((0,0,0)))/len(p)
    if (p[1]-p[0]).cross(p[2]-p[1]).y*back<0:
        p.reverse()
    first=len(verts)
    n=len(p)
    for t,h in ((0,-.008),(0,0),(bevel,rise),(.88,rise*1.54)):
        for v in p:
            a=v.lerp(c,t)+Vector((0,back*h,0))
            coords.append((a.x*3,a.z*3))
            weights.append({j:1})
            verts.append(a)
    for i in range(n):
        k=(i+1)%n
        for r in range(3):
            a=first+r*n
            faces.append((a+i,a+k,a+k+n,a+i+n))
            slots.append(mat if r else rubber)
    faces.append(tuple(range(first+3*n,first+4*n)))
    slots.append(mat)
    faces.append(tuple(reversed(range(first,first+n))))
    slots.append(rubber)

def joint(j,center,radius,mat,axis=(1,0,0),deep=.016,n=12):
    c=Vector(center)
    d=Vector(axis).normalized()*deep
    loft(j,[(0,.88*radius,.88*radius),(.2,radius,radius),(.81,radius,radius),(1,.87*radius,.87*radius)],
         mat,c-d,c+d,.97,n)

loft(torso,[(.87,.107,.093),(.928,.169,.127),(.99,.178,.122),(1.075,.155,.116),
    (1.141,.133,.106),(1.22,.147,.11),(1.29,.177,.124),(1.368,.203,.143),(1.42,.224,.147),
    (1.47,.222,.136),(1.518,.173,.1),(1.546,.088,.081)],knit,n=36)
loft("Pelvis",[(.985,.168,.125),(1.001,.183,.132),(1.065,.171,.132),(1.069,.165,.12)],rubber)
loft("Spine",[(1.046,.162,.124),(1.18,.154,.124),(1.341,.195,.144)],knit)
for i in range(4):
    z=1.065+i*.058
    w=.152+i*.009
    loft("Spine",[(z,w*.92,.112),(z+.014,w,.125+i*.003),(z+.05,w+.004,.122+i*.003)],
        steel if i%2 else titan,power=.72,shape=lambda x,y,k:Vector((0,0,.035*abs(x))))
loft("Neck",[(1.461,.077,.072),(1.537,.078,.077),(1.648,.072,.074),(1.713,.067,.069)],knit,n=24)
for i in range(7):
    z=1.48+i*.023
    loft("Neck",[(z,.078,.079),(z+.015,.079,.081)],rubber if i%2 else knit,n=22)
loft("Chest",[(1.477,.166,.123),(1.526,.142,.129),(1.571,.126,.115),(1.578,.115,.103)],titan,
     power=.7,shape=lambda x,y,k:Vector((0,0,-.051*max(y,0)+.011*abs(x))))
# Faceted two-piece helmet with a swept brow, inset polarised lens and respirator.
loft("Head",[(1.606,.038,.057,.03),(1.641,.069,.091,.025),(1.702,.096,.114,.008),
    (1.79,.101,.119),(1.851,.088,.1),(1.883,.057,.065),(1.904,.017,.026)],rubber,n=32)
loft("Head",[(1.705,.1,.125,.008),(1.735,.108,.137,.006),(1.795,.111,.138,.006),(1.814,.108,.124,.004)],
     lens,power=.68,n=38,shape=lambda x,y,i:Vector((0,.008*y,-.044*max(0,y)**6+.012*abs(x))))
loft("Head",[(1.79,.111,.139,.002),(1.815,.113,.135),(1.85,.101,.12),(1.887,.068,.08),(1.909,.028,.039)],
     steel,power=.8,n=28,shape=lambda x,y,i:Vector((0,0,(-.034*max(0,y)**5+.017*abs(x))*(1-i/4))))
shell("Head",[(-.032,.134,1.686),(0,.153,1.718),(.032,.134,1.686),(.039,.119,1.638),
              (0,.135,1.614),(-.039,.119,1.638)],titan)
for i in range(4):
    z=1.641+i*.011
    seam("Head",(-.019,.144,z),(.019,.144,z),.003,rubber)
for f in (-1,1):
    shell("Chest",[(-.065,.19,1.425),(0,.151,1.467),(.065,.19,1.425),(0,.192,1.327)],titan,f)
    for i in range(3):
        z=1.35+i*.023
        for s in (-1,1):
            seam("Chest",(s*.003,f*.197,z),(s*(.022+i*.01),f*.194,z+.023),.0045,lit if i==1 else gold)
    shell("Pelvis",[(-.054,.133,1.059),(.054,.133,1.059),(.047,.133,1.001),(-.047,.133,1.001)],titan,f)
    seam("Pelvis",(-.026,.146*f,1.032),(.026,.146*f,1.032),.006,gold)
for s,suf in [(-1,".L"),(1,".R")]:
    def mirror(j,points,mat,f=1):
        shell(j,[(s*x,y,z) for x,y,z in points],mat,f)
    mirror("Head",[(.004,.149,1.764),(.018,.143,1.825),(.053,.083,1.886),(.087,.067,1.859),
                   (.107,.044,1.811),(.078,.116,1.79)],bone)
    mirror("Head",[(.024,.129,1.675),(.059,.118,1.696),(.097,.07,1.753),(.105,.009,1.696),
                   (.059,.079,1.628),(.034,.113,1.621)],steel)
    for a,b in [((.004,.153,1.757),(.071,.139,1.779)),((.071,.139,1.779),(.108,.065,1.803))]:
        seam("Head",(s*a[0],*a[1:]),(s*b[0],*b[1:]),.004,gold)
    seam("Head",(s*.018,.154,1.739),(s*.076,.139,1.756),.0022,lit)
    for i in range(3):
        seam("Head",(s*(.041+i*.009),.118-i*.006,1.652),(s*(.053+i*.01),.113-i*.008,1.678),.003,rubber)
    for x,w,m in [(.101,.048,titan),(.114,.039,gold),(.119,.034,rubber),(.125,.023,steel)]:
        joint("Head",(s*x,-.021,1.731),w,m,deep=.006,n=16)
    seam("Head",(s*.122,-.04,1.73),(s*.084,-.108,1.819),.013,bone)
    mirror("Head",[(0,.135,1.78),(.078,.108,1.824),(.093,.066,1.697),(.052,.103,1.653),(0,.12,1.69)],steel,-1)
    for j in range(4):
        seam("Head",(s*.011,-.137,1.717+j*.013),(s*.066,-.12,1.738+j*.013),.004,titan)
    for f in (1,-1):
        mirror("Chest",[(.009,.181,1.439),(.126,.152,1.51),(.204,.091,1.48),(.193,.127,1.392),
             (.142,.168,1.332),(.047,.177,1.3)],steel,f)
        mirror("Chest",[(.039,.182,1.466),(.12,.165,1.531),(.207,.116,1.509),(.18,.147,1.48),(.086,.186,1.434)],bone,f)
        for j in range(3):
            z=1.294-j*.027
            mirror("Chest",[(.012,.184,z),(.153,.168,z+.072),(.205,.124,z+.127),(.166,.166,z+.059),(.036,.18,z-.019)],
                   gold if j==0 else steel,f)
        for k in range(4):
            seam("Chest",(s*.124,f*.183,1.396+.011*k),(s*.174,f*.167,1.427+.011*k),.003,rubber)
        for x,z,y in [(.175,1.466,.143),(.09,1.344,.174),(.062,1.482,.162)]:
            joint("Chest",(s*x,f*y,z),.006,titan,(0,1,0),.004,8)
        for j in range(3):
            x=.078+j*.04
            y=.141-j*.02
            seam("Pelvis",(s*x,f*y,1.002),(s*x,f*y,1.058),.021,titan,.012)
        # Padded webbing and twin raised edge stitches along the load path.
        for top,bottom in [((.164,.095,1.54),(.104,.194,1.47)),((.104,.194,1.47),(.041,.197,1.414))]:
            for dx,m,r in [(0,knit,.014),(-.012,titan,.003),(.012,titan,.003)]:
                seam("Chest",(s*(top[0]+dx),f*top[1],top[2]),(s*(bottom[0]+dx),f*bottom[1],bottom[2]),r,m)
        for z in (1.444,1.459):
            seam("Chest",(s*.069,f*.209,z+.008),(s*.094,f*.207,z-.012),.003,gold)
        for k in range(3):
            z=1.107+.054*k
            mirror("Spine",[(.02,.137,z),(.13,.116,z+.047),(.111,.126,z+.006),(.049,.135,z-.021)],rubber,f)
        mirror("Pelvis",[(.042,.152,1.057),(.122,.135,1.063),(.133,.123,.97),(.051,.152,.961)],knit,f)
        seam("Pelvis",(s*.058,f*.157,1.022),(s*.115,f*.144,1.03),.005,gold)
    # Two vectoring exhaust stacks, separated from the pressure shell.
    for x,y,z in [(.123,-.154,1.417)]:
        a=(s*x,y,z-.13)
        b=(s*.176,-.134,z+.132)
        loft("Chest",[(-.07,.035,.032),(.04,.054,.047),(.78,.049,.044),(1,.038,.029)],rubber,a,b,.56,12)
        for j in range(8):
            t=j*.105
            loft("Chest",[(t,.056,.052),(t+.054,.059,.059)],gold if j==0 else titan,a,b,.58,12)
        seam("Chest",(s*.116,-.213,1.333),(s*.159,-.199,1.515),.006,lit)
        seam("Chest",(s*.073,-.175,1.307),(s*.126,-.169,1.554),.011,gold)
    for part,profile in {
        "UpperArm":[(-.09,.058,.064),(.06,.091,.097),(.31,.079,.087),(.49,.079,.088),(.59,.069,.076),(.79,.061,.059),(1.1,.041,.045)],
        "Forearm":[(-.12,.043,.046),(.08,.062,.065),(.35,.068,.069),(.8,.044,.048),(1.09,.035,.037)],
        "Thigh":[(-.11,.083,.091),(.19,.101,.119),(.4,.099,.108),(.52,.091,.099),(.69,.084,.092),(1.09,.057,.069)],
        "Shin":[(-.12,.062,.071),(.08,.071,.074),(.34,.069,.081,-.017),(.66,.057,.065,-.01),(.92,.042,.044),(1.05,.044,.052)]}.items():
        name=part+suf
        b=rig.data.bones[name]
        a,end=b.head_local,b.tail_local
        # Continuous cuffs on either side of the same hinge. Keep armour,
        # lateral hinge pins and the contact sole rigid on their carrier.
        child={"UpperArm":"Forearm","Thigh":"Shin","Shin":"Foot"}.get(part)
        def fabric(t):
            def ease(x):
                u=max(0,min(1,x))
                return u*u*(3-2*u)
            if t<.28:
                w=ease(.5+t/.50)
                return {b.parent.name:1-w,name:w}
            if child and t>.75:
                w=ease(.5+(t-1)/.50)
                return {name:1-w,child+suf:w}
            return {name:1}
        def band(t,u,w,d,m,skew=0):
            loft(name,[(t,w*.93,d*.94),(t+.009,w,d),(u-.009,w,d),(u,w*.93,d*.94)],m,a,end,.77,16,
                lambda x,y,i:Vector((0,0,skew*y)))
        loft(fabric,profile,knit,a,end,n=24)
        if part=="UpperArm":
            for j in range(3):
                band(-.15+.135*j,-.011+.135*j,.091+.014*(1-abs(j-1)),.098+.009*j,bone if j==0 else steel,-.039)
            for k in range(4):
                p=a.lerp(end,.29+k*.052)
                seam(name,p+Vector((0,-.084,.015)),p+Vector((s*.043,-.077,.022)),.005,titan)
            joint(name,a+Vector((s*.088,0,.052)),.051,titan,deep=.014)
            joint(name,a+Vector((s*.103,0,.052)),.036,rubber,deep=.008)
            joint(name,a+Vector((s*.112,0,.052)),.022,gold,deep=.003)
            band(.218,.26,.1,.111,gold,-.018)
            band(.52,.615,.083,.089,rubber,.015)
            for f in (-1,1):
                for j in range(3):
                    seam(name,a.lerp(end,.27)+Vector((s*(.034+j*.011),f*.084,0)),
                         a.lerp(end,.7)+Vector((s*.012,f*(.06+j*.005),0)),.004,gold if j==0 else titan)
            # Pleated sleeves follow the bend instead of stacking stiff rings.
            for i in range(6):
                t=.736+i*.055
                w=.062-.002*i
                loft(fabric,[(t,w,w),(t+.022,w+.007,w+.008),(t+.051,w,w)],titan if i==1 else rubber,a,end,.88,16)
        elif part=="Forearm":
            band(.09,.44,.074,.076,steel,.017)
            band(.45,.79,.063,.062,titan,.015)
            for t,w in [(.18,.077),(.43,.072),(.85,.055),(.94,.049)]:
                band(t,t+.04,w,w+.004,gold)
            seam(name,a.lerp(end,.13)+Vector((0,-.072,0)),a.lerp(end,.76)+Vector((0,-.06,0)),.01,bone)
        elif part=="Thigh":
            band(.17,.26,.103,.116,rubber,-.04)
            band(.24,.31,.103,.117,titan,-.04)
            band(.56,.63,.102,.109,steel,.016)
            for f in (-1,1):
                for k in range(2):
                    seam(name,a.lerp(end,.21)+Vector((s*(.041+k*.012),f*.105,0)),
                         a.lerp(end,.76)+Vector((s*(.01+k*.012),f*.087,0)),.004,titan if k else rubber)
            for j in range(6):
                t=.744+j*.049
                w=.082-.003*j
                loft(fabric,[(t,w,w+.005),(t+.018,w+.006,w+.012),(t+.048,w,w+.005)],rubber,a,end,.86,20)
            mirror(name,[(.082,.111,.85),(.166,.1,.842),(.198,.075,.786),(.177,.087,.673),
                         (.125,.105,.632),(.09,.108,.701)],steel)
            seam(name,(s*.159,.11,.818),(s*.179,.088,.726),.005,gold)
        else:
            band(-.07,.155,.081,.098,titan)
            band(.24,.46,.083,.094,steel)
            band(.44,.69,.071,.082,steel)
            for t,w in [(.187,.084),(.66,.072),(.8,.058),(.874,.058)]:
                band(t,t+.051,w,w,gold if t==.187 else rubber)
            mirror(name,[(.047,.114,.562),(.106,.154,.588),(.163,.116,.558),(.153,.124,.473),(.103,.139,.435),(.054,.122,.488)],bone)
            seam(name,(s*.104,.113,.399),(s*.104,.064,.189),.015,titan)
        if part in ["Shin","Forearm"]:
            for x,rad,m in [(.96,.056,titan),(1.12,.041,rubber),(1.2,.029,gold),(1.28,.016,titan)]:
                joint(name,a+Vector((s*x*(.069 if part=="Shin" else .05),0,0)),rad*(1 if part=="Shin" else .8),m,deep=.006)
    foot="Foot"+suf
    for m,rows in [(rubber,[(0,.064,.137,.074),(.024,.076,.162,.078),(.05,.074,.158,.076)]),
             (steel,[(.049,.075,.158,.075),(.077,.069,.151,.068),(.103,.065,.102,.036),(.151,.057,.059)])]:
        loft(foot,rows,m,(s*.105,0,0),(s*.105,0,1),.64)
    for j in range(4):
        seam(foot,(s*.057,.062+j*.025,.117-j*.011),(s*.153,.062+j*.025,.117-j*.011),.009,rubber if j%2 else titan)
    for j in range(8):
        seam(foot,(s*.042,-.051+j*.036,.019),(s*.168,-.051+j*.036,.019),.012,rubber)
    hand="Hand"+suf
    b=rig.data.bones[hand]
    a,end=b.head_local,b.tail_local
    # Three separately capped glove segments. Keep socket and palm transforms
    # intact while curving each finger on a different closing arc.
    loft(hand,[(-.08,.033,.036),(.15,.037,.045),(.42,.041,.051),(.65,.033,.046)],knit,a,end,n=16)
    for j in range(4):
        w=.0118-.00058*j
        p=a.lerp(end,.51)+Vector((s*.013,.035-j*.023,0))
        q=p+Vector((s*.013,0,-.039+.002*j))
        r=q+Vector((-s*.016,.001,-.027+.002*j))
        tip=r+Vector((-s*.022,.002,-.008))
        for u,v,m in [(p,q,steel),(q,r,knit),(r,tip,rubber)]:
            loft(hand,[(0,w*.83,w*.8),(.19,w,w),(.87,w,w*.9),(1,w*.64,w*.78)],m,u,v,n=9)
            joint(hand,u,w,titan,deep=.007,n=8)
        seam(hand,p+Vector((.008*s,0,.01)),a.lerp(end,.14)+Vector((.034*s,.028-j*.017,0)),.0038,titan)
    thumb=a.lerp(end,.18)+Vector((0,.044,0))
    bend=a.lerp(end,.61)+Vector((-.026*s,.065,0))
    seam(hand,thumb,bend,.017,steel)
    seam(hand,bend,bend+Vector((-.02*s,-.014,-.033)),.014,rubber)
    # Ankle gaiter, instep gussets and an articulated toe welded along the vamp.
    toe="Toe"+suf
    for i in range(4):
        z=.105+.019*i
        loft(lambda h:{foot:.83-i*.16,"Shin"+suf:.17+i*.16},
             [(z,.059,.064),(z+.008,.067,.067),(z+.018,.061,.064)],
             knit,(s*.105,0,0),(s*.105,0,1),n=14)
    mirror(foot,[(.048,.099,.094),(.075,.16,.089),(.135,.16,.089),(.162,.099,.094),
                 (.147,.08,.122),(.069,.08,.122)],titan)
    mirror(toe,[(.052,.19,.075),(.071,.236,.049),(.136,.236,.049),(.158,.19,.075),(.108,.176,.083)],steel)
    for i in range(3):
        joint(foot,(s*.175,.029+i*.025,.076),.006,gold,deep=.003,n=8)
    # Split deltoid and overlapping rib protectors. The lower lames travel
    # with the arm. The collar follows the clavicle.
    for f in [-1,1]:
        mirror("Shoulder"+suf,[(.145,.098,1.505),(.199,.072,1.555),(.281,.053,1.523),
                          (.284,.074,1.472),(.237,.099,1.448),(.194,.136,1.481)],titan,f)
        for i in range(3):
            z=1.495-.045*i
            mirror("UpperArm"+suf,[(.212,.092,z),(.273,.106,z+.02),(.334,.051,z+.009),
                                  (.317,.077,z-.038),(.264,.114,z-.047),(.227,.107,z-.031)],steel if i else bone,f)
            seam("UpperArm"+suf,(s*.235,f*.112,z-.022),(s*.282,f*.116,z-.033),.0028,gold)
        mirror("Chest",[(.031,.201,1.412),(.097,.19,1.464),(.183,.136,1.455),
                        (.18,.156,1.399),(.132,.184,1.36),(.057,.204,1.344)],steel,f)
        for j in range(4):
            seam("Chest",(s*(.06+.012*j),f*.21,1.389+.008*j),
                 (s*(.096+.012*j),f*(.203-.006*j),1.401+.008*j),.0037,knit)
        for j in range(3):
            z=1.118+.055*j
            mirror("Spine",[(.014,.15,z+.015),(.102,.134,z+.041),(.157,.071,z+.09),
                            (.155,.073,z+.027),(.109,.14,z-.006),(.027,.153,z-.021)],titan if j==1 else steel,f)
            seam("Spine",(s*.043,f*.158,z+.004),(s*.104,f*.146,z+.026),.002,rubber)
        # Pelvic bridge and stretch panels over the femoral hinge.
        mirror("Pelvis",[(.103,.12,1.065),(.174,.076,1.027),(.183,.059,.969),
                         (.125,.137,.936),(.098,.139,.975)],steel,f)
        for j in range(4):
            seam("Thigh"+suf,(s*(.087+j*.016),f*.103,.884),
                 (s*(.11+j*.017),f*.096,.822),.004,knit)
    for j in range(5):
        z=1.717+j*.008
        seam("Head",(s*.049,.153,z),(s*.089,.112,z+.021),.0021,titan)
    mirror("Head",[(.008,.158,1.74),(.016,.161,1.754),(.09,.126,1.77),
                   (.076,.14,1.744),(.027,.158,1.73)],lens)
    seam("Head",(s*.019,.163,1.74),(s*.069,.145,1.757),.0018,lit)
    mirror("Head",[(.018,.139,1.694),(.058,.133,1.711),(.097,.083,1.728),
                   (.088,.092,1.678),(.047,.13,1.645)],titan)
    for j in range(4):
        seam("Head",(s*(.029+j*.01),.142-j*.004,1.672),
             (s*(.039+j*.01),.139-j*.005,1.698),.003,knit)
    for j in range(5):
        seam("Head",(s*(.025+j*.009),-.127+j*.006,1.811),
             (s*(.037+j*.009),-.086+j*.005,1.862),.0038,titan)
    for j in range(3):
        seam("Chest",(s*(.05+j*.017),-.208,1.411),(s*(.097+j*.015),-.193,1.492),.006,steel)

mesh = bpy.data.meshes.new("KestrelSuit")
mesh.from_pydata(verts,[],faces)
mesh.update()
obj = bpy.data.objects.new("Kestrel",mesh)
scene.collection.objects.link(obj)
obj.parent = rig
obj.modifiers.new("Deform","ARMATURE").object = rig
for m in mats:
    mesh.materials.append(m)
uv = mesh.uv_layers.new(name="PanelUV")
for f,slot in zip(mesh.polygons,slots):
    f.material_index = slot
    f.use_smooth = len(f.vertices)==4
    for loop in f.loop_indices:
        uv.data[loop].uv = coords[mesh.loops[loop].vertex_index]
for i,group in enumerate(weights):
    for bone,value in group.items():
        if value>0:
            vg = obj.vertex_groups.get(bone) or obj.vertex_groups.new(name=bone)
            vg.add([i],value,"REPLACE")


# Keep a modifier-based close study outside the armature export hierarchy.
study = bpy.data.collections.new("Kestrel | detail study")
scene.collection.children.link(study)
high = obj.copy()
high.data = mesh.copy()
high.name = "Kestrel | bevel study"
high.parent = None
study.objects.link(high)
high.modifiers.clear()
edges = high.modifiers.new("Machined chamfers","BEVEL")
edges.segments = 3
edges.width = .0012
high.modifiers.new("Weighted highlights","WEIGHTED_NORMAL")
study.hide_render = True
study.hide_viewport = True
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(target), compress=True)
print("TAILORED",len(verts),len(faces))

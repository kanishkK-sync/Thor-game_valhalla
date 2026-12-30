"""Build Kestrel's editable flight suit on the Phase 2 rig. Blender 4.5.11 LTS."""
from pathlib import Path
from math import pi, cos, sin, radians
import sys
import json

import bpy
from mathutils import Vector, Quaternion

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "art/hero"
spec = json.loads((SOURCE / "manifest.json").read_text())
target = SOURCE / "Kestrel.blend"
assert bpy.app.background and bpy.app.version_string == spec["blender"]
if target.exists() and "--rebuild" not in sys.argv:
    raise SystemExit("Use export_hero.py -- --kestrel to keep authored changes")
bpy.ops.wm.open_mainfile(filepath=str(SOURCE / "Hero.blend"))
rig = bpy.data.objects["Hero"]
bpy.data.objects.remove(bpy.data.objects["FittingShell"], do_unlink=True)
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


knit = finish("Pressure knit", (.009,.019,.038), .06,.76)
steel = finish("Petrol ceramic", (.021,.092,.128), .58,.31)
bronze = finish("Oxide gold", (.78,.25,.046), .77,.29)
ivory = finish("Bone enamel", (.74,.68,.54), .31,.35)
rubber = finish("Vulcanized", (.008,.012,.018), .08,.52)
glass = finish("Polarized", (.013,.032,.043), .82,.13)
glow = finish("Arc amber", (1,.355,.062), .15,.24,3.4)


def loft(joint, rows, material, start=None, end=None, power=.88, n=24, shape=None):
    """Cross sections in metres or fractional distance down a joint. Duplicate UV seam."""
    origin = Vector(start or (0,0,0))
    axis = Vector(end)-origin if end else Vector((0,0,1))
    side = Vector((0,1,0)).cross(axis).normalized()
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
    loft(joint,[(0,w*.6,d*.6),(.06,w,d),(.94,w,d),(1,w*.6,d*.6)],mat,a,b,.55,10)


def torso(z):
    a = max(0,min(1,(z-1.01)/.15))
    b = max(0,min(1,(z-1.21)/.14))
    return {"Pelvis":1-a,"Spine":a-b,"Chest":b}


loft(torso,[(.885,.096,.079),(.958,.173,.114),(1.02,.178,.123),(1.12,.145,.109),
    (1.185,.149,.114),(1.27,.181,.13),(1.38,.214,.141),(1.477,.231,.145),
    (1.515,.203,.117),(1.557,.086,.078)],knit)
loft("Pelvis",[(1.018,.177,.124),(1.027,.185,.135),(1.079,.178,.132),(1.091,.17,.129)],rubber)
loft("Pelvis",[(1.063,.181,.134),(1.073,.18,.134)],bronze)
for i in range(3):
    z = 1.116+i*.058
    w = .151+i*.013
    loft("Spine",[(z,w,.119+i*.008),(z+.009,w+.006,.125+i*.008),(z+.062,w+.012,.124+i*.008)],steel,
         shape=lambda x,y,j: Vector((0,0,abs(x)*.035)))
# Swept breastplate, split collar and harness.
loft("Chest",[(1.235,.158,.131),(1.256,.182,.145),(1.36,.222,.159),(1.46,.231,.155),
    (1.509,.20,.134),(1.546,.092,.10)],steel,
    shape=lambda x,y,j: Vector((0,.012*abs(sin(x*pi))*y,abs(x)*(.074 if j<2 else .014))))
loft("Neck",[(1.49,.09,.083),(1.62,.075,.074),(1.675,.081,.074)],knit)
loft("Chest",[(1.509,.127,.118),(1.551,.112,.108),(1.59,.109,.106)],bronze,
     shape=lambda x,y,j: Vector((0,0,-.028*y)))
# Helmet has a recessed jaw, wraparound lens, swept temple blades and crown ridge.
loft("Head",[(1.624,.048,.059,.045),(1.647,.073,.101,.03),(1.709,.095,.119,.008),
    (1.787,.101,.122),(1.84,.092,.106),(1.883,.061,.079),(1.903,.025,.036)],ivory)
loft("Head",[(1.687,.091,.103,.022),(1.716,.103,.123,.01),(1.783,.108,.133),
    (1.816,.101,.122)],glass, power=.68,shape=lambda x,y,j: Vector((0,0,.021*abs(x))))
for z,w,d in [(1.759,.109,.135),(1.803,.107,.13)]:
    loft("Head",[(z,w,d),(z+.007,w,d)],glow if z<1.8 else bronze,
         power=.68,shape=lambda x,y,j: Vector((0,max(0,-y)*.055,.02*abs(x))))
# Recessed nape plate interrupts the visor on the back of the helm.
loft("Head",[(1.676,.062,.032),(1.733,.092,.048),(1.809,.089,.047),(1.862,.073,.032)],
     steel,(0,-.093,0),(0,-.093,1),.72)
for z in (1.717,1.738,1.759):
    seam("Head",(-.04,-.14,z),(.04,-.14,z),.004,bronze)
seam("Head",(0,.075,1.864),(0,-.061,1.898),.012,bronze)
for s, suffix in [(-1,".L"),(1,".R")]:
    seam("Head",(s*.082,.069,1.678),(s*.109,-.08,1.817),.022,steel)
    seam("Head",(s*.107,.011,1.731),(s*.107,-.117,1.83),.012,bronze)
    for face in (-1,1):
        for i,mat in enumerate((ivory,bronze)):
            z = 1.324-i*.036
            points = [(.008,.164,0),(.076,.175,.055),(.132,.152,.10),(.165,.123,.13),(.206,.068,.16)]
            for (ax,ay,az),(bx,by,bz) in zip(points,points[1:]):
                seam("Chest",(s*ax,face*ay,z+az),(s*bx,face*by,z+bz),.014 if not i else .008,mat)
        seam("Chest",(s*.009,.166*face,1.406),(s*.062,.165*face,1.454),.008,glow)
    # Twin exhaust vanes on a bolted spine frame.
    for j in range(3):
        a = s*(.062+.029*j)
        seam("Chest",(a,-.155,1.31+.02*j),(s*(.144+.033*j),-.139,1.573+.023*j),.023,steel)
        seam("Chest",(a,-.176,1.33+.02*j),(s*(.144+.033*j),-.161,1.578+.023*j),.006,bronze if j else glow)
    for i in range(4):
        seam("Chest",(s*.036,-.175,1.382+i*.032),(s*.076,-.174,1.393+i*.032),.005,ivory)
    for i in range(3):
        seam("Pelvis",(s*(.07+i*.04),.12-.018*i,1.025),(s*(.07+i*.04),.12-.018*i,1.085),.023,steel)
    for name, profile in {
        "UpperArm":[(-.19,.048,.064),(.02,.091,.095),(.24,.079,.08),(.47,.073,.078),(.7,.07,.068),(.96,.053,.055),(1.12,.035,.043)],
        "Forearm":[(-.11,.046,.05),(.1,.062,.067),(.32,.066,.069),(.77,.049,.05),(1.05,.037,.043)],
        "Thigh":[(-.1,.075,.089),(.17,.099,.114),(.45,.102,.111),(.74,.081,.086),(1.07,.062,.068)],
        "Shin":[(-.12,.058,.064),(.1,.071,.078),(.32,.077,.082,-.012),(.56,.066,.07,-.013),(.87,.043,.044),(1.06,.047,.048)]
    }.items():
        joint = name+suffix
        bone = rig.data.bones[joint]
        a,b = bone.head_local,bone.tail_local
        def part(rows, mat, power=.85):
            loft(joint,rows,mat,a,b,power)
        # Blend the inner suit across the hinge. Outer plates follow a single bone.
        parent = bone.parent.name
        def sleeve(t):
            blend = max(0,min(1,.45-2.5*t))
            return {parent:blend,joint:1-blend}
        loft(sleeve,profile,knit,a,b)
        if name == "UpperArm":
            part([(-.24,.052,.056),(-.13,.10,.107),(.135,.112,.113),(.27,.097,.10)],ivory,.71)
            part([(.26,.098,.102),(.32,.096,.096)],bronze)
            part([(.56,.075,.08),(.64,.075,.078)],steel)
        if name == "Forearm":
            part([(.08,.064,.07),(.19,.076,.079),(.54,.073,.071),(.88,.052,.054)],steel,.68)
            for t,w in [(.19,.078),(.79,.061),(.91,.054)]:
                part([(t,w,w+.003),(t+.04,w-.002,w)],bronze)
            seam(joint,a.lerp(b,.22)+Vector((0,-.078,0)),a.lerp(b,.72)+Vector((0,-.064,0)),.009,glow)
        if name == "Thigh":
            part([(.15,.103,.113),(.3,.108,.118),(.47,.106,.115),(.65,.091,.098)],steel)
            part([(.52,.105,.114),(.576,.102,.109)],rubber)
            part([(.61,.096,.106),(.633,.095,.105)],bronze)
            seam(joint,a+Vector((s*.1,0,-.094)),b+Vector((s*.083,0,.14)),.018,ivory)
        if name == "Shin":
            part([(-.11,.049,.044,.035),(.012,.078,.071,.026),(.18,.061,.061,.029)],bronze,.72)
            part([(.18,.075,.085),(.28,.083,.092,-.01),(.53,.078,.079,-.01),(.91,.055,.059)],steel,.73)
            for t,w in [(.26,.085),(.77,.067),(.86,.062)]:
                part([(t,w,w+.004,-.009),(t+.044,w-.002,w,-.009)],ivory if t<.3 else rubber)
            seam(joint,a+Vector((0,-.086,-.105)),b+Vector((0,-.06,.024)),.009,bronze)
    foot = "Foot"+suffix
    for mat,rows in [(rubber,[(0,.065,.143,.074),(.03,.073,.16,.079),(.046,.074,.158,.077)]),
                     (steel,[(.045,.074,.157,.077),(.077,.072,.151,.07),(.102,.062,.102,.034),(.166,.056,.06)])]:
        loft(foot,rows,mat,(s*.105,0,0),(s*.105,0,1),.62)
    seam(foot,(s*.105,-.078,.046),(s*.105,-.06,.124),.021,bronze)
    hand = "Hand"+suffix
    bone = rig.data.bones[hand]
    a,b = bone.head_local,bone.tail_local
    loft(hand,[(-.07,.041,.042),(.34,.049,.056),(.72,.047,.059),(.93,.029,.049)],rubber,a,b)
    for i in range(4):
        p = a.lerp(b,.64)+Vector((0,.036-i*.024,0))
        seam(hand,p+Vector((s*.034,0,.018)),p+Vector((s*.016,0,-.051)),.014,steel)
        seam(hand,p+Vector((s*.016,0,-.051)),p+Vector((-s*.022,0,-.064)),.013,rubber)
    seam(hand,a+Vector((-s*.025,.03,0)),a.lerp(b,.74)+Vector((-s*.02,.041,-.014)),.02,bronze)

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

# Sample existing FK in Blender, layer revised gestures and bake only local pose channels.
pose = rig.pose.bones
def layer(key, source, frames, gesture):
    samples = []
    rig.animation_data.action = bpy.data.actions["Hero_"+source]
    length = spec["actions"]["Hero_"+source]
    for i in range(frames+1):
        scene.frame_set(round(length*i/frames))
        samples.append({b.name:b.matrix_basis.copy() for b in pose if b.bone.use_deform})
    action = bpy.data.actions.new("Hero_"+key)
    action.use_fake_user = True
    rig.animation_data.action = action
    for i,sample in enumerate(samples):
        t = i/frames
        offsets = gesture(t)
        for name,mat in sample.items():
            bone = pose[name]
            bone.matrix_basis = mat
            if name in offsets:
                x,y,z = offsets[name]
                rest = bone.bone.matrix_local.to_quaternion()
                q = Quaternion((0,0,1),radians(z)) @ Quaternion((0,1,0),radians(y)) @ Quaternion((1,0,0),radians(x))
                bone.rotation_quaternion = rest.inverted() @ q @ rest @ bone.rotation_quaternion
            bone.keyframe_insert(data_path="rotation_quaternion",frame=i,group=name)
            if name=="Pelvis":
                bone.keyframe_insert(data_path="location",frame=i,group=name)
    spec["actions"][action.name] = frames


layer("Hover_Loop","Fall_Loop",56,lambda t:{
    "Pelvis":(8,0,0),"UpperArm.L":(-27,-23,0),"UpperArm.R":(-20,22,0),
    "Thigh.R":(14+4*sin(2*pi*t),0,0),"Shin.R":(-30,0,0),"Foot.L":(-24,0,0)})
layer("Flight_Turn_Right_Loop","Flight_Turn_Left_Loop",30,lambda t:{"Pelvis":(0,-58,0)})
layer("Ascent_Loop","Flight_Loop",42,lambda t:{"Pelvis":(53,0,0),"UpperArm.R":(39,0,0),"Neck":(-23,0,0)})
layer("Brake_Once","Fall_Loop",19,lambda t:{"Pelvis":(14+24*sin(t*pi),0,0),
    "Thigh.L":(38,0,0),"Shin.L":(-55,0,0),"UpperArm.R":(-42,0,0),"UpperArm.L":(-38,0,0)})
layer("Attack_Once","Idle_Loop",14,lambda t:{"Chest":(0,0,29*sin(t*2*pi)),
    "UpperArm.R":(113*sin(t*pi)**3,0,0),"Forearm.R":(-14*sin(t*pi),0,0)})
layer("Sprint_Loop","Run_Fwd_Loop",18,lambda t:{"Spine":(-11,0,0),
    "UpperArm.L":(14*cos(2*pi*t),0,0),"UpperArm.R":(-14*cos(2*pi*t),0,0)})
rig.animation_data.action = bpy.data.actions["Hero_Idle_Loop"]
scene.frame_set(0)
rig.show_in_front = False
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(target),compress=True)
(SOURCE/"kestrel.json").write_text(json.dumps(spec,indent=2)+"\n")
print("KESTREL",len(verts),len(faces),len(spec["actions"]))

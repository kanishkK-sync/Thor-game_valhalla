"""Construct a metre-scale maritime archive at the existing Central Quay pad.
Run from Blender background with --factory-startup. Rebuild replaces generated art.
"""
from pathlib import Path
import bpy
from math import sin, cos, pi

ROOT = Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = "METRIC"
palette = {}
def finish(name, rgb, rough, metal=0, glow=0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bs = mat.node_tree.nodes["Principled BSDF"]
    bs.inputs["Base Color"].default_value = (*rgb,1)
    bs.inputs["Metallic"].default_value = metal
    bs.inputs["Roughness"].default_value = rough
    if glow:
        bs.inputs["Emission Color"].default_value = (*rgb,1)
        bs.inputs["Emission Strength"].default_value = glow
    palette[name] = mat
    return name

sand = finish("Shell limestone",(.64,.47,.32),.68)
iron = finish("Gunmetal",(.033,.047,.05),.41,.58)
copper = finish("Satin copper",(.69,.27,.085),.33,.73)
sea = finish("Verdigris",(.026,.153,.137),.49,.46)
glass = finish("Reeded glass",(.018,.059,.079),.25,.43)
lamp = finish("Porcelain", (1,.54,.19),.31,0,3.0)
wood = finish("Cedar",(.35,.108,.032),.56)
rubber = finish("Membrane",(.09,.119,.139),.7)
batches = {}

def box(x,y,z,w,h,d,mat,group="Fabric",angle=0):
    # Local z is centred at the marked roof. Blender +Y maps to game -Z.
    vertices, faces, slots = batches.setdefault(group,([],[],[]))
    start = len(vertices)
    for k in (-1,1):
        for a,b in ((-1,-1),(1,-1),(1,1),(-1,1)):
            vertices.append((x+a*w/2,23-z-b*d*.5*cos(angle)+k*h*.5*sin(angle),
                             y+k*h*.5*cos(angle)+b*d*.5*sin(angle)))
    for face in [(0,1,2,3),(7,6,5,4),(4,5,1,0),(5,6,2,1),(6,7,3,2),(7,4,0,3)]:
        faces.append(tuple(start+i for i in face))
        slots.append(mat)

near = "Joinery"
# Dimensional shell. A five metre high public loggia cuts through the street wall.
box(-28,2.6,0,22,5.2,36,iron)
box(-26.4,16.87,0,25.2,23.34,36,sand)
box(-26,28.67,0,26.6,.26,36.5,rubber)
box(-15,4.75,0,4, .9,36,sea)
box(-13.15,4.26,0,.36,.20,36,copper)
for side in (-1,1):
    box(-15.55,2.15,side*11,2.9,4.3,14,iron)
    box(-13.6,2.1,side*11,1,4.2,14,glass)
    box(-13.06,.42,side*11,.24,.54,14,sand)
    for bay in range(4):
        z = side*(5.75+3.5*bay)
        for dz in (-1.71,0,1.71):
            box(-13,2.22,z+dz,.16,3.86,.076,copper,near)
        for level in (.79,3.33,3.55):
            box(-13,level,z,.15,.055,3.42,copper,near)
        for j in range(6):
            box(-12.99,3.64+.096*j,z,.14,.037,3.32,wood,near)
        box(-12.98,3.23,z,.1,.032,3.3,lamp,near)
        # Display vitrines with a small fleet of staggered brass sail sculptures.
        if bay%2==0:
            box(-12.79,.68,z,.58,1.06,2.95,sea)
            for k in range(3):
                box(-12.75,1.27,z+k*.54-.54,.39,.13,.48,copper,near)
                for j in range(9):
                    box(-12.75,1.4+j*.133,z+k*.54-.54+.019*j,.09,.119,.4-.041*j,
                        sand if k!=1 else copper,near)
    for z in [4,11,17.7]:
        box(-12.98,2.2,side*z,.85,4.1,.58,sand)
        for j in (-1,0,1):
            box(-12.54,2.24,side*z+.118*j,.034,3.76,.035,copper,near)
    box(-14.95,2.18,side*3.91,4.1,4.06,.22,wood)
    for j in range(23):
        box(-16.84+j*.17,2.18,side*3.77,.081,4.06,.095,copper,near)
    box(-16.87,2.14,side*1.9,.26,4.12,3.8,glass)
    for z in (.028,1.26,2.54,3.69):
        box(-16.68,2.12,side*z,.14,4.06,.062,copper,near)
    box(-16.64,2.97,side*1.87,.19,.085,3.75,copper,near)
    box(-16.51,1.43,side*.19,.065,1.09,.045,lamp,near)
    box(-15.8,.61,side*3.36,2,.92,.83,sea)
    for k in range(13):
        box(-16.7+.15*k,1.09,side*3.36,.088,.064,.76,wood,near)
    box(-13.1,4.97,side*11.65,.59,1.13,12.6,iron)
# Deep copper marquee, inset luminous rings, linked soffit battens.
box(-13.55,4.08,0,6.72,.36,9.28,iron)
box(-10.17,4.09,0,.12,.34,9.31,copper)
box(-10.15,5,0,.23,1.51,9.3,sea)
for k in range(36):
    box(-16.73+k*.18,3.86,0,.116,.09,8.82,wood,near)
for z in (-3.35,-1.19,1.19,3.35):
    box(-13.56,3.804,z,6.16,.025,.039,lamp,near)
for h in (4.28,5.72):
    box(-10.009,h,0,.071,.04,9.3,copper,near)
# Street facade and return elevations. Paired bays alternate with fluted stone fins.
for floor in range(6):
    h = 7.15+floor*3.86
    box(-13.35,h-1.7,0,1.04,.45,36.22,sea)
    box(-12.79,h-1.56,0,.13,.086,36.17,copper)
    for bay in range(10):
        z = -16.2+bay*3.6
        box(-13.67,h,z,.42,3.53,3.58,glass)
        for j in (-1,0,1):
            box(-13.37,h,z+j*.79,.2,3.46,.052,copper,near)
        box(-13.32,h+.81,z,.23,.071,3.29,iron,near)
        if (bay*7+floor*3)%13<3:
            box(-13.38,h+1.21,z,.09,.043,3.18,lamp,near)
    for side in (-1,1):
        for i in range(7):
            box(-15.8-i*3.45,h,side*18,3.06,2.98,.19,glass)
            box(-15.8-i*3.45,h,side*18.11,.082,2.98,.14,copper,near)
        box(-26,h-1.68,side*18,26,.26,.43,sea)
for bay in range(11):
    z = -18+bay*3.6
    box(-13.16,16.91,z,1.32,23.37,.45,sand)
    for j in (-1,1):
        box(-12.46,16.91,z+j*.136,.098,23.32,.064,copper,near)
for side in (-1,1):
    for j in range(8):
        box(-14.09-j*3.45,16.91,side*18,.21,23.32,.57,sand)
# Continue the stone rhythm around both returns. Inset louvres screen service bays.
for side in (-1,1):
    for j in range(7):
        x = -15.72-j*3.55
        box(x,2.54,side*18.07,3.28,4.8,.22,sea)
        box(x-1.69,2.55,side*18.18,.27,4.86,.58,sand)
        for k in range(14):
            box(x,1.35+.214*k,side*18.27,3.12,.076,.21,wood if j%3==0 else iron,near)
        box(x,4.57,side*18.28,2.95,.04,.16,lamp,near)
# Copper fins form a stepped wave above the entrance.
for j in range(-18,19):
    h = 2.7+1.7*cos(j*pi/19)
    box(-11.96,5.3+h/2,j*.24,.54,h,.087,copper)
# Plant enclosure and ribbed heat exchangers outside the marked landing rectangle.
box(-34,30.45,-10,6,3.3,7,sea)
box(-34,32.18,-10,6.3,.16,7.3,copper)
box(-34,30.07,-6.44,1.57,2.54,.14,iron)
for j in range(24):
    box(-30.95,29.02+j*.12,-10,.14,.061,6.72,iron,near)
for j in range(3):
    z = 3+4*j
    box(-34,29.72,z,3.6,1.84,3,sand)
    for k in range(10):
        box(-32.15,29.13+k*.13,z,.15,.06,2.71,iron,near)
        box(-34,30.675,z-1.19+k*.26,3.24,.078,.116,iron,near)
for s in (-1,1):
    for t in (-1,1):
        box(-26+s*5,28.806,t*6,2.2,.01,.21,lamp,near)
        box(-26+s*6,28.806,t*5,.21,.01,2.2,lamp,near)
# Preserve the major facade divisions in a single distant draw. Omit bevels,
# thin strips and detailed joinery. Collision remains on the full meshes only.
verts, faces, slots = batches["Fabric"]
proxy_v, proxy_f, colours = [], [], []
for start in range(0,len(verts),8):
    block = verts[start:start+8]
    extents = sorted(max(axis)-min(axis) for axis in zip(*block))
    if extents[0]<.075 or extents[1]<.23:
        continue
    shift = len(proxy_v)-start
    proxy_v.extend(block)
    face = start*6//8
    proxy_f.extend(tuple(index+shift for index in f) for f in faces[face:face+6])
    mat = palette[slots[face]]
    rgba = tuple(mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value)
    colours.extend([rgba]*8)
proxy = bpy.data.meshes.new("Distant")
proxy.from_pydata(proxy_v,[],proxy_f)
proxy.update()
layer = proxy.color_attributes.new(name="Color",type="FLOAT_COLOR",domain="POINT")
for key,rgba in enumerate(colours):
    layer.data[key].color = rgba
far = bpy.data.objects.new("Distant",proxy)
scene.collection.objects.link(far)
far.hide_set(True)
print("PROXY",len(proxy_f)*2,"triangles")
for name,(verts,faces,slots) in batches.items():
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    ob = bpy.data.objects.new(name,mesh)
    scene.collection.objects.link(ob)
    names = sorted(set(slots))
    for mat in names:
        mesh.materials.append(palette[mat])
    for f, key in zip(mesh.polygons, slots):
        f.material_index = names.index(key)
    bevel = ob.modifiers.new("Edge highlights","BEVEL")
    bevel.width = .021 if name=="Fabric" else .004
    bevel.segments = 1
    bevel.harden_normals = True
    ob.modifiers.new("Architectural normals","WEIGHTED_NORMAL")
target = ROOT/"art/architecture"
target.mkdir(exist_ok=True, parents=True)
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(target/"Archive.blend"),compress=True)
far.hide_set(False)
bpy.ops.export_scene.gltf(export_vertex_color="ACTIVE",filepath=str(ROOT/"world/Archive.glb"),export_apply=True,export_animations=False)

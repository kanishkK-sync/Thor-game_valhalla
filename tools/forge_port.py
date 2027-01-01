"""Original instanced port architecture. Metres, +X faces street, Z vertical in Blender."""
from math import cos, sin, pi
from pathlib import Path
import bpy

ROOT=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
geometry={}
iron=(.038,.047,.05)
patina=(.026,.133,.109)
cream=(.66,.51,.35)
tile=(.37,.113,.044)
gold=(.75,.36,.083)
glass=(.01,.053,.092)
linen=(.65,.59,.475)
light=(1,.65,.23)
wood=(.249,.1,.049)
slate=(.16,.18,.19)
def block(x,y,z,w,h,d,colour,angle=0):
    vs,fs,cs=geometry.setdefault(name,([],[],[]))
    a=len(vs)
    for k in [-1,1]:
        for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]:
            vs.append((x+i*w*.5,-z-j*d*.5*cos(angle)+k*h*.5*sin(angle),
                       y+k*h*.5*cos(angle)+j*d*.5*sin(angle)))
            cs.append((*colour,1))
    for face in [(0,1,2,3),(7,6,5,4),(4,5,1,0),(5,6,2,1),(6,7,3,2),(7,4,0,3)]:
        fs.append(tuple(a+i for i in face))

def arch(cy,rad,colour):
    for i in range(15):
        angle=(i+.5)*pi/15
        block(.21,cy+rad*sin(angle),rad*cos(angle),.43,.183 if i!=7 else .285,
              rad*pi/15+.006,colour,angle-pi*.5)

# Ground-floor kit. Three-dimensional framing around the spandrels and merchandise.
for variant,name in enumerate(["Bourse","Roastery","Portico"]):
    accent=[patina,tile,iron][variant]
    block(.04,1.99,0,.157,3.98,3.61,glass)
    block(.19,.43,0,.4,.63,3.57,slate)
    block(.21,.769,0,.49,.081,3.61,cream)
    for s in [-1,1]:
        block(.165,2.02,s*1.62,.38,3.86,.338,accent)
        block(.219,1.84,s*1.42,.27,2.84,.082,gold)
        for z in [1.54,1.64,1.74]:
            block(.382,2.07,s*z,.052,3.42,.039,cream if variant==0 else iron)
        for h in [.26,.48,3.48,3.63]:
            block(.209,h,s*1.62,.52,.112,.397,cream)
        block(.145,1.996,s*.65,.092,2.63,.052,iron)
    for h in [2.72,2.83,3.18]:
        block(.158,h,0,.137,.053,2.86,gold)
    if variant==0:
        arch(2.04,1.358,cream)
        for j in range(9):
            h=.35+abs(j-4)*.118
            block(.27,.83+h*.5,(j-4)*.258,.22,h,.19,wood if j%2 else gold)
            block(.27,.83+h,(j-4)*.258,.24,.046,.24,cream)
    elif variant==1:
        for i in range(12):
            block(.814,3.02,(i-5.5)*.293,1.47,.11,.294,cream if i%3==1 else accent)
            block(1.515,2.89,(i-5.5)*.293,.099,.24,.294,cream if i%3==1 else accent)
        for z in [-1.02,0,1.02]:
            block(.41,1.45,z,.051,1.4,.045,gold)
            block(.41,1.31,z,.056,.028,.89,cream)
        for i in range(8):
            block(.47,1.45,(i-3.5)*.3,.113,.24,.137,accent if i%3 else linen)
    else:
        for i in range(10):
            block(.49+i*.117,3.28,0,.063,.19,3.62,wood)
        block(1.61,3.299,0,.093,.252,3.61,iron)
        for i in range(3):
            block(.251,1.5+i*.44,0,.28,.05,2.54,wood)
            for j in range(6):
                block(.27,1.68+i*.44,(j-2.5)*.389,.136,.23,.102,cream if (i+j)%3 else gold)
    block(.29,3.87,0,.68,.52,3.61,accent)
    block(.591,3.54,0,.087,.043,3.48,light)
    block(.295,4.14,0,.722,.072,3.61,gold)

# Three shopfronts with different entrances, sight lines and cornices.
name="Cinema"
wine=(.29,.026,.022)
block(.05,2,0,.14,4,3.6,iron)
for s in [-1,1]:
    block(.16,1.46,s*.637,.12,2.78,1.19,glass)
    block(.286,1.28,s*.13,.055,.65,.038,gold)
    for k in range(4):
        block(.31-.05*k,1.88,s*(1.31+.123*k),.38,3.7,.104,cream if k%2 else gold)
    block(.28,1.68,s*.907,.07,.052,.59,gold)
    block(.23,.47,s*.64,.12,.7,1.18,wine)
block(.86,3.09,0,1.76,.27,3.58,wine)
block(1.68,3.4,0,.28,.53,3.59,linen)
for h in [3.15,3.32,3.49,3.66]:
    block(1.86,h,0,.11,.028,3.6,iron)
for j in range(13):
    block(1.73,2.94,(j-6)*.27,.104,.07,.087,light)
for j in range(-5,6):
    block(.47,3.79,j*.295,.3,.72-.062*abs(j),.204,gold if j%2 else wine)

name="Market"
block(.064,2,0,.16,4,3.58,glass)
for s in [-1,1]:
    block(.287,2,s*1.676,.54,4,.235,patina)
    block(.42,2.55,s*1.676,.43,.28,.37,cream)
for j in range(8):
    block(.75,3.21,(j-3.5)*.45,1.52,.12,.45,patina if j%2 else linen)
    block(1.51,3.05,(j-3.5)*.45,.09,.286,.44,patina if j%2 else linen)
block(.43,.55,0,.78,.87,3.24,wood)
for j in range(5):
    block(.84,.23+.17*j,0,.07,.037,3.24,iron)
for i in range(4):
    block(.49,1.016,(i-1.5)*.786,.72,.138,.74,cream)
    for j in range(3):
        block(.53,1.18,(i-1.5)*.786+(j-1)*.19,.48,.19+.074*(j%2),.17,
              [(.48,.065,.021),(.234,.36,.045),gold,patina][i])
block(.23,3.79,0,.49,.52,3.6,patina)
for i in range(6):
    block(.26,2.01,(i-2.5)*.52,.13,.75,.066,gold)

name="DryDock"
block(.08,2,0,.18,4,3.6,iron)
for j in range(14):
    block(.21,.27+j*.192,0,.15,.169,3.19,slate if j not in (8,9,10) else glass)
for s in [-1,1]:
    block(.27,1.98,s*1.66,.46,3.94,.22,tile)
    for i in range(5):
        block(.52,.36+i*.22,s*1.66,.091,.116,.23,gold)
    block(.31,3.38,s*.82,.19,.336,1.57,glass)
    block(.39,3.38,s*.82,.09,.35,.042,iron)
block(.66,3.71,0,1.38,.17,3.61,iron)
block(1.31,3.72,0,.13,.19,3.6,tile)
block(.81,3.59,0,.16,.066,1.47,light)

# Roof air handler. Dark plenum, twin vent grilles and side louvres.
name="Condenser"
block(0,.49,0,2.25,.98,4.5,slate)
block(0,.94,0,2.32,.15,4.59,linen)
for s in [-1,1]:
    block(0,1.032,s*1.07,1.81,.054,1.81,iron)
    for j in range(10):
        block(0,1.073,s*1.07+(j-4.5)*.176,1.79,.037,.041,slate)
    for j in range(4):
        block(s*1.141,.19+j*.188,0,.087,.096,4.15,iron)
    block(s*1.15,.49,.89,.097,.78,.38,cream)
    block(s*1.21,.7,.89,.035,.11,.29,tile)
    block(s*.92,.11,0,.26,.23,4.78,iron)

# Cast-iron arches, residential deep balconies, and vertical brise soleil.
for variant,name in enumerate(["Foundry","Terrace","Louvre"]):
    block(.03,1.52,0,.11,2.9,3.21,glass)
    if variant==0:
        arch(1.72,1.14,cream)
        for s in [-1,1]:
            block(.171,1.02,s*1.14,.36,1.55,.18,cream)
            block(.17,1.68,s*1.14,.431,.15,.304,slate)
        for z in (-.49,0,.49):
            block(.123,1.44,z,.128,2.21,.04,iron)
        block(.205,.244,0,.566,.215,2.77,cream)
    elif variant==1:
        block(.68,.136,0,1.48,.242,3.599,linen)
        block(1.342,.71,0,.126,.932,3.571,patina)
        for j in range(8):
            block(1.46,.74,(j-3.5)*.45,.062,1.,.044,cream)
        block(1.43,1.247,0,.18,.078,3.59,iron)
        block(.745,1.738,1.743,1.43,3.44,.102,linen)
        block(.15,1.76,0,.12,3.32,.064,iron)
    else:
        for j in range(-2,3):
            block(.298,1.79,j*.72,.558,3.59,.079,gold if j==0 else slate)
        block(.182,2.542,0,.231,.058,3.6,iron)
        block(.138,.192,0,.241,.37,3.6,iron)

name="Shelter"
block(0,2.83,0,1.91,.202,4.84,iron)
block(.925,2.82,0,.069,.089,4.78,gold)
for z in (-2.26,2.26):
    block(-.71,1.43,z,.163,2.79,.173,iron)
    block(-.39,1.42,z,.77,2.47,.096,patina)
    block(-.305,1.53,z-.07,.49,1.49,.105,cream)
block(-.75,1.6,0,.124,1.81,4.36,glass)
for j in range(6):
    block(-.52+j*.095,.571,0,.078,.095,3.51,wood)
for z in (-1.5,1.5):
    block(-.244,.294,z,.45,.512,.142,slate)
block(-.32,2.71,0,.065,.09,3.61,light)

name="Beacon"
block(0,2.05,0,.109,4.01,.111,iron)
block(0,.44,0,.26,.88,.26,iron)
block(0,3.42,0,.32,1.28,.46,iron)
for j,c in enumerate([patina,gold,(.62,.028,.014)]):
    block(.17,3.02+.41*j,0,.08,.245,.234,c)
    block(.21,3.2+.41*j,0,.212,.052,.292,iron)

# Adapted warehouse studio, tea shop, deep reveal and a tilted roof array.
# White filler in the display cases is ceramic, not an emissive rectangle.
name="Atelier"
block(.035,1.94,0,.137,3.88,3.6,glass)
for s in [-1,1]:
    block(.153,1.84,s*1.68,.346,3.68,.24,tile)
    for i in range(5):
        block(.268,.28+.72*i,s*1.68,.174,.098,.262,cream)
    block(.27,1.39,s*.936,.33,2.77,.071,iron)
    block(.255,1.579,s*.87,.088,.76,.029,gold)
    for j in range(3):
        block(.29,.56+j*.662,s*1.31,.36,.06,.649,wood)
        block(.257,.735+j*.662,s*1.25,.186,.283,.284,linen)
for i in range(7):
    block(.189,3.095,-1.5+i*.5,.073,.519,.054,iron)
block(.235,2.811,0,.345,.065,3.28,iron)
block(.48,3.52,0,.886,.143,3.52,patina)
for j in range(6):
    block(.87,3.478,(j-2.5)*.57,.129,.178,.063,gold)

name="Lantern"
block(.073,1.85,0,.18,3.7,3.58,glass)
for k in range(15):
    z=-1.68+.24*k
    block(.193,3.28,z,.202,1.15,.086,wood)
    if abs(z)>.79:
        block(.247,1.48,z,.13,2.48,.038,patina)
block(.51,2.78,0,1.09,.173,3.59,iron)
block(.51,2.66,0,.99,.048,3.54,gold)
for s in [-1,1]:
    block(.46,.39,s*1.31,.834,.73,.961,wood)
    block(.44,.791,s*1.31,.913,.081,1.005,cream)
    block(.684,2.257,s*1.39,.196,.648,.289,light)
    for h in [1.945,2.567]:
        block(.684,h,s*1.39,.248,.068,.337,iron)
    block(.191,1.375,s*.681,.14,2.73,.11,wood)
    block(.312,1.32,s*.115,.083,.61,.039,gold)

name="Oriole"
block(.048,1.78,0,.128,3.51,3.6,iron)
block(.122,1.82,0,.071,2.98,3.044,glass)
for s in [-1,1]:
    block(.29,1.81,s*1.646,.552,3.6,.288,cream)
    block(.365,1.81,s*1.512,.4,3.31,.045,patina)
    block(.21,1.82,s*.728,.16,3.08,.066,iron)
    block(.365,3.48,s*.816,.73,.238,1.632,linen)
block(.277,.262,0,.545,.265,3.43,patina)
block(.254,2.57,0,.297,.073,3.02,gold)
block(.62,.831,0,.049,.094,3.41,iron)
for j in range(9):
    block(.562,.548,(j-4)*.391,.058,.58,.03,iron)

name="Solar"
for j in [-1,1]:
    block(0,.265,j*1.52,6.41,.137,.14,iron)
    for i in [-1,1]:
        block(i*2.714,.27,j*1.52,.126,.541,.125,slate)
for i in range(6):
    for j in range(2):
        x,z=(i-2.5)*1.057,(j-.5)*1.844
        block(x,.763+z*.18,z,1.046,.094,1.863,slate,.178)
        block(x,.817+z*.18,z,1.004,.025,1.828,(.014,.041,.084),.178)
        for k in range(3):
            block(x,.839+z*.18+(k-1)*.081,z+(k-1)*.446,.997,.013,.021,slate,.178)

name="Canopy"
for j in [-1,1]:
    block(.392,1.342,j*1.53,.153,2.684,.154,patina)
    block(.392,.154,j*1.53,.298,.308,.301,iron)
    block(.699,.518,j*1.14,.817,.073,.12,iron)
block(.397,1.65,0,.064,2.035,3.083,glass)
for j in range(6):
    block(.529+j*.135,.618,0,.105,.087,2.64,wood)
block(.942,2.73,0,1.724,.116,3.6,patina)
block(1.617,2.663,0,.25,.045,3.25,light)

for name,(vs,fs,cols) in geometry.items():
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vs,[],fs)
    mesh.update()
    layer=mesh.color_attributes.new(name="Color",type="FLOAT_COLOR",domain="POINT")
    for c,value in zip(layer.data,cols):
        c.color=value
    ob=bpy.data.objects.new(name,mesh)
    scene.collection.objects.link(ob)
    ob.location.y=len(scene.objects)*5
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"art/architecture/PortKit.blend"),compress=True)
bpy.ops.export_scene.gltf(filepath=str(ROOT/"world/PortKit.glb"),export_vertex_color="ACTIVE",export_animations=False)

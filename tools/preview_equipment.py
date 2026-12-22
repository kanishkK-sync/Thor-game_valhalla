"""Re-import the three GLBs into a clean EEVEE studio and inspect each grip and silhouette."""
from pathlib import Path
import bpy
from math import radians
from mathutils import Vector, Matrix

ROOT = Path.cwd()
OUT = ROOT / 'docs/validation'
OUT.mkdir(parents=True,exist_ok=True)
(OUT/'.gdignore').touch()
if bpy.app.background:
    bpy.ops.wm.read_factory_settings(use_empty=True)
else:
    bpy.context.preferences.use_preferences_save=False
    bpy.context.preferences.view.show_splash=False
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
scene=bpy.context.scene
scene.render.engine='BLENDER_EEVEE_NEXT'
scene.eevee.taa_render_samples=24
scene.eevee.taa_samples=24
scene.render.resolution_x=1920
scene.render.resolution_y=1080
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.view_settings.view_transform='AgX'
scene.view_settings.look='AgX - Medium High Contrast'
world=bpy.data.worlds.new('Atelier')
scene.world=world
world.use_nodes=True
nodes=world.node_tree.nodes
tex=nodes.new('ShaderNodeTexEnvironment')
tex.image=bpy.data.images.load(str(Path(bpy.utils.resource_path('LOCAL'))/'datafiles/studiolights/world/studio.exr'))
world.node_tree.links.new(tex.outputs[0],nodes['Background'].inputs[0])
nodes['Background'].inputs[1].default_value=.32


def aim(obj,target):
    obj.rotation_euler=(Vector(target)-obj.location).to_track_quat('-Z','Y').to_euler()


def softbox(loc,color,power,size):
    bpy.ops.object.light_add(type='AREA',location=loc)
    obj=bpy.context.object
    obj.data.energy=power
    obj.data.color=color
    obj.data.shape='RECTANGLE'
    obj.data.size=size
    obj.data.size_y=size*.42
    aim(obj,(0,0,0))


def load(key):
    bpy.ops.import_scene.gltf(filepath=str(ROOT/'assets/models'/(key+'.glb')))
    return next(o for o in bpy.context.selected_objects if o.type=='MESH')


def pose(obj,position,yaw=0,roll=0,tilt=0):
    obj.matrix_world=(Matrix.Translation(Vector(position)) @ Matrix.Rotation(radians(roll),4,'Y')
        @ Matrix.Rotation(radians(tilt),4,'X') @ Matrix.Rotation(radians(yaw),4,'Z'))


def preview(name,width):
    cam.data.ortho_scale=width
    scene.render.filepath=str(OUT/(name+'.png'))
    if bpy.app.background:
        bpy.ops.render.render(write_still=True)


softbox((-2.8,-2.4,3.6),(1,.82,.65),245,3.8)
softbox((2.7,-1.75,1.5),(.56,.78,1),120,2.7)
softbox((-.4,.65,2.0),(.6,.8,1),200,2.2)
softbox((0,-3,-2.5),(.65,.81,1),85,3.5)
bpy.ops.mesh.primitive_plane_add(size=14,location=(0,1.0,0),rotation=(radians(90),0,0))
bg=bpy.data.materials.new('Midnight slate')
bg.diffuse_color=(.012,.022,.037,1)
bg.roughness=1
bpy.context.object.data.materials.append(bg)
bpy.ops.object.camera_add(location=(0,-8,.4))
cam=bpy.context.object
cam.data.type='ORTHO'
aim(cam,(0,0,0))
scene.camera=cam
shield=load('sakaaran_shield')
hammer=load('custom_mjolnir')
axe=load('custom_stormbreaker')
pose(shield,(-1,0,.0),136,-8,-6)
pose(hammer,(-.08,0,-.13),-24,12,-9)
pose(axe,(.92,0,-.075),23,-11,-6)
preview('equipment-studio',3.26)
hammer.hide_render=axe.hide_render=True
back=shield.copy()
edge=shield.copy()
scene.collection.objects.link(back)
scene.collection.objects.link(edge)
pose(shield,(-.8,0,0),116)
pose(edge,(.04,0,0),206)
pose(back,(.8,0,0),300)
preview('shield-views',2.76)
back.hide_render=edge.hide_render=shield.hide_render=True
hammer.hide_render=axe.hide_render=False
pose(hammer,(-.52,0,-.12),-23,15,-11)
pose(axe,(.43,0,-.10),23,-11,-6)
preview('equipment-grips',3.12)

if not bpy.app.background:
    # Run in a fresh Blender process with factory startup. Capture the rendered 3D area.
    window = bpy.context.window
    area = next(a for a in window.screen.areas if a.type=='VIEW_3D')
    space = area.spaces.active
    space.overlay.show_overlays=False
    space.show_region_toolbar=False
    space.show_gizmo=False
    space.shading.type='RENDERED'
    space.shading.use_scene_world_render=True
    space.shading.use_scene_lights_render=True
    space.region_3d.view_perspective='CAMERA'
    space.region_3d.view_camera_zoom=27
    cam.data.passepartout_alpha=1
    cam.data.ortho_scale=3.48
    shield.hide_set(False)
    back.hide_set(True)
    edge.hide_set(True)
    pose(shield,(-1,0,0),136,-8,-6)
    pose(hammer,(-.08,0,-.13),-24,12,-9)
    pose(axe,(.92,0,-.075),23,-11,-6)
    def shot(name):
        region=next(r for r in area.regions if r.type=='WINDOW')
        with bpy.context.temp_override(window=window,area=area,region=region):
            bpy.ops.screen.screenshot_area(filepath=str(OUT/(name+'.png')))
    def capture_side():
        try:
            shot('shield-viewport')
        finally:
            bpy.ops.wm.quit_blender()
    def capture_set():
        try:
            shot('equipment-viewport')
            hammer.hide_set(True)
            axe.hide_set(True)
            back.hide_set(False)
            edge.hide_set(False)
            pose(shield,(-.8,0,0),116)
            cam.data.ortho_scale=2.88
            bpy.app.timers.register(capture_side,first_interval=5)
        except Exception:
            bpy.ops.wm.quit_blender()
            raise
    bpy.app.timers.register(capture_set,first_interval=12)


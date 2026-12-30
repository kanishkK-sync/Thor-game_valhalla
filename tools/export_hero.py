"""Validate and export a saved character source in a disposable Blender process."""
from pathlib import Path
import shutil
import json
import tempfile
import sys

import bpy

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "art/hero"
kestrel = "--kestrel" in sys.argv
TARGET = ROOT / "assets/character" / ("Kestrel.glb" if kestrel else "HeroMotion.glb")
manifest = json.loads((SOURCE / ("kestrel.json" if kestrel else "manifest.json")).read_text(encoding="utf8"))
if not bpy.app.background or bpy.app.version_string != manifest["blender"]:
    raise RuntimeError("Run in background mode with Blender " + manifest["blender"])

bpy.ops.wm.open_mainfile(filepath=str(SOURCE / ("Kestrel.blend" if kestrel else "Hero.blend")))
scene = bpy.context.scene
rig = bpy.data.objects["Hero"]
assert scene.unit_settings.scale_length == 1
assert scene.render.fps / scene.render.fps_base == manifest["fps"]
for name, end in manifest["actions"].items():
    assert tuple(bpy.data.actions[name].frame_range) == (0, end), name
for bone in rig.pose.bones:
    # Only remove inactive constraints from the export copy. Bake active IK in Blender.
    for constraint in list(bone.constraints):
        if constraint.influence or rig.animation_data.drivers:
            raise RuntimeError("Bake rig constraints before export on " + bone.name)
        bone.constraints.remove(constraint)
bpy.ops.object.select_all(action='DESELECT')
rig.select_set(True)
for child in rig.children_recursive:
    if child.type == 'MESH':
        child.select_set(True)
bpy.context.view_layer.objects.active = rig
TARGET.parent.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory(dir=TARGET.parent) as stage:
    glb = Path(stage) / TARGET.name
    bpy.ops.export_scene.gltf(filepath=str(glb), **manifest["preset"])
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(glb))
    skeleton = next(obj for obj in bpy.context.scene.objects if obj.type == 'ARMATURE')
    parents = {bone.name: bone.parent.name if bone.parent else None for bone in skeleton.data.bones}
    assert parents == manifest["parents"]
    assert len(bpy.data.actions) == len(manifest["actions"])
    for name in manifest["actions"]:
        assert any(action.name.startswith(name) for action in bpy.data.actions), name
    # Promote through a sibling so the result inherits the asset folder permissions.
    with tempfile.NamedTemporaryFile(dir=TARGET.parent, delete=False) as output:
        with glb.open("rb") as source:
            shutil.copyfileobj(source, output)
    Path(output.name).replace(TARGET)
print("ROUND_TRIP_OK", len(parents), len(bpy.data.actions))

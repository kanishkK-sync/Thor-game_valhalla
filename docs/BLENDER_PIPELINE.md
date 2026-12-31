# Operation 02 · archive and character

The 31 December revision of [Kestrel](../art/hero/Kestrel.blend) is the current editable source. [Motion evidence](CENTRAL_QUAY.md) records the rebake and remaining turn drift. Continue to use the exporter below. Do not rerun either reconstruction script over later artwork. The one-time [correction](../tools/refine_kestrel.py) consumes a clean copy of the original 5a5b876 Blender file and rejects an already corrected rig. Use Blender 4.5.11 with auto-execution disabled. The suit's 18 clip names and lengths, existing parent graph, socket offsets and 25 exported bones remain unchanged.

For the [archive](../art/architecture/Archive.blend), edit Fabric and Joinery in place and keep the Distant proxy aligned, keep their names and material slots, and export the entire scene with modifiers enabled, animation disabled and +Y up to [world/Archive.glb](../world/Archive.glb). The scene uses the district origin, so leave object origins and placement intact. Use Blender in background mode with the saved file and the following Python expression via --python-expr from the project root.

```python
import bpy, pathlib
bpy.data.objects['Distant'].hide_set(False)
bpy.ops.export_scene.gltf(export_vertex_color='ACTIVE',filepath=str(pathlib.Path('world/Archive.glb').resolve()),export_apply=True,export_animations=False)
```

[forge_archive.py](../tools/forge_archive.py) is a full procedural rebuild from factory settings that replaces both archive files. The .gdignore next to the architecture source keeps Godot from trying to launch Blender during import. Import the GLBs in the pinned Vulkan editor. Recheck labels, ramp placement, material keys, culling and collisions after any geometry changes. The original fitting instructions below remain relevant for the character pipeline.

# Kestrel · authoring and export

Use the original [Kestrel.blend](../art/hero/Kestrel.blend) in **Blender 4.5.11 LTS**, hash 4db51e9d1e1e. The locally extracted portable executable is in `build/author/blender-4.5.11-windows-x64/blender.exe`. No global install, Claude or MCP connection is required. The 4.5.18 executable in another project is outside this pin. No Blender bridge was exposed to this session. The background API opened the project, read the original 12 actions, reported 33 pose bones and successfully ran glTF export and reimport. Blender warned that its user extension cache was unwritable in the sandbox. It could still save and validate the files.

## Source contract

Kestrel derives from the project's own [Hero.blend](../art/hero/Hero.blend) skeleton and motion studies. The segmented fitting shell is removed in the Kestrel source. The new flight suit uses contoured panels, an underlayer with blended joint weights, layered collar, visor and nape, two exhaust banks, boots, glove digits and belt fittings. Seven material slots distinguish knit, ceramic, metal, enamel, rubber, visor and amber emission. Panel-local UVs overlap for tiled finishes. The runtime adds coat and mapped grain to metal. The current look is a stylized first pass. Close-up seams, elbow deformation, rigid fingers and the pelvis fit need artist review. No facial rig, corrective shapes, baked fabric/wear atlas or independent cloth simulation is claimed.

The source uses metres, 30 fps and +Y forward. Exported gameplay forward is −Z. The pelvis moves relative to a stationary root. Four inactive IK chains are available in pose mode. Bake edits before export. Eight non-deforming controls stay in Blender. The 25 runtime bones include left and right hand sockets and a cape socket. Kestrel uses a rigid back assembly. The prototype cape remains in the harbor fixture. Movement belongs to PlayerController. AssetActor selects the imported clips using MotionFrame, including the impact speed recorded before slide resolution. Input can interrupt the takeoff and landing actions. The authored recovery study is still available for polish.

## Reproduction

From the checkout, in PowerShell, after saving edits to Kestrel.blend, run

```powershell
$blender = '.\build\author\blender-4.5.11-windows-x64\blender.exe'
& $blender --background --factory-startup --disable-autoexec --python-exit-code 2 --python tools/export_hero.py -- --kestrel
& $godot --path . --import
& $godot --path . res://tests/rig_smoke.tscn -- --kestrel
```

Use the Godot path from [handover](NEXT_SESSION_HANDOVER.md). The exporter reads [kestrel.json](../art/hero/kestrel.json), validates authored ranges, removes inactive constraints from its process copy, writes a selected binary glTF, reimports it, verifies the hierarchy and action set, and promotes it into [assets/character](../assets/character/Kestrel.glb). Keep its import sidecar. The Godot post-import hook restores loop suffixes. The fixture checks bone ancestry, scale, skin, toe direction, timing, loop flags, stationary root and sampled socket offsets. Run the flight replay for actual blend graph and hand movement tests.

`tools/forge_kestrel.py` is a **reconstruction tool**. The explicit `-- --rebuild` switch replaces Kestrel.blend and its manifest using the fitting source. Use it only to regenerate the procedural design in a safe working copy. Normal artist edits use the exporter above. Preserve the existing HeroMotion and the harbor actor as separate regression targets.

## Next animation review

Record side-on foot contact on street and curb at 25%, 50% and full speed. The original stride distances are shorter than the 7 and 11 m/s controller speeds. Cadence alone cannot guarantee planted feet. Author a longer sprint, directional starts and stops, turn-in-place, backward and lateral locomotion and a dedicated pull-out. Verify the harness and grip in both banks, add twist weights and correctives and compare the exported skin with Blender frame by frame before approving the art gate.

# Operation 07 · Kestrel and the street rig

Use Blender 4.5.11 LTS. The editable [Kestrel](../art/hero/Kestrel.blend) already contains the new suit and 27 layered actions. Export the current rig directly. To regenerate the geometry or actions from scratch, start in a separate working copy with the **Operation 06** Kestrel source at `6a65016`. Run `tools/tailor_kestrel.py -- --replace-suit` and then `tools/choreograph.py` with the same Blender flags below. The first script replaces the suit mesh. The second keys the upper body, shoulder and hand motion over the existing animation at 30 Hz. A rig marker blocks applying the additive pass twice. Running earlier action generators on the finished rig would overwrite its edits.

```powershell
& $blender -b --factory-startup --disable-autoexec --python-exit-code 2 -P tools/export_hero.py -- --kestrel
& $blender -b --factory-startup --disable-autoexec --python-exit-code 2 -P tools/forge_street.py
& $blender -b --factory-startup --disable-autoexec --python-exit-code 2 -P tools/forge_port.py
```

The last two commands rebuild whole libraries and overwrite their editable and runtime files. Save hand edits separately first. See the [export and reimport checks](validation/operation07/authoring.json) for the asset hashes, joint count and individual action checks. The current suit has 23,571 Blender vertices and 17,268 polygons. It reuses the existing mapped materials. Glove segments follow the hand bones. The toe plates follow the toe bones. Root travel remains with the controller.

## Street authoring and runtime

Open [Promenade.blend](../art/street/Promenade.blend). Only the Rigger is shown at the origin by default. Hide it and unhide Commuter or Courier in the Outliner to preview another skin on StreetRig. Use the Action Editor to select Walk, Idle, Turn, Stop, Start, Look, Avoid or React. Frames 0 through 31 at 30 Hz include a terminal sample. Vehicles and their lower-detail counterparts are parked away from the origin. Use attribute colors for inspection. The final finishes live in Godot.

[forge_street.py](../tools/forge_street.py) authors the mesh, groups and keys, evaluates the pose of each bone relative to bind in Blender, then writes [Promenade.poses](../world/Promenade.poses). Each row contains the three affine rows of 13 bones as little-endian RGBA float texels. The 39 × 256 palette is 159,744 bytes. Its action order matches the Gesture enum. The GLB contains unposed meshes and the runtime does its own skinning. The editable source retains the armature and vertex groups.

The first UV stream supplies joint indices, the second supplies blend weight and roughness. Vehicle streams contain wheel pivot and finish information. Keep compression and automatic mesh simplification disabled on this import. Use the explicitly authored Far meshes. Separate MultiMeshes share geometry, material and pose data. Each pedestrian receives current and previous pose indices, blend and tint. Moving strides use distance divided by 1.44 m, while stationary gestures use elapsed time. Inspect in-game with [cinematic](../tests/cinematic.gd), [living city](../tests/living_city.gd) and [the optional street camera](../tools/unbound_reel.gd). The camera accepts `--zebra` for the autonomous crossing.

The [PortKit source](../art/architecture/PortKit.blend) now holds 17 modules. The five additions are Atelier, Lantern, Oriole, Canopy and Solar. If changing footprints, check the matching box proxies in the Quay and district builders, the near and far culling bounds, and rooftop support on both sides of every seam.

# Operation 06 · Directional actions and PortKit

This section supersedes the forward-only guidance below. Use the checked-in [25-bone rig](../art/hero/Kestrel.blend), [clip manifest](../art/hero/kestrel.json) and [architectural kit](../art/architecture/PortKit.blend) with Blender 4.5.11 LTS. Back up manual changes before regeneration. The first script replaces nine named actions on the existing rig and saves the source and manifest. The last one rebuilds the entire kit. Run from the repository root with `$blender` pointing to the LTS executable.

```powershell
& $blender -b --factory-startup --disable-autoexec --python-exit-code 2 -P tools/author_metropolis.py
& $blender -b --factory-startup --disable-autoexec --python-exit-code 2 -P tools/export_hero.py -- --kestrel
& $blender -b --factory-startup --disable-autoexec --python-exit-code 2 -P tools/forge_port.py
```

The [authoring script](../tools/author_metropolis.py) keys limb poses at 30 Hz. Left and right strafe loops each span 16 frames, backpedal 18, standing pivots 21. Reversal, push, stop and moving landing span 8, 6, 9 and 11 frames. Land_Roll is a recovery step. The exporter reimported [the GLB](../assets/character/Kestrel.glb) with 25 bones and 27 actions, including the previous 18. Keep the weapon sockets unchanged. The travel carrier follows velocity while the skin compensates for lateral and backward travel. Check the visible rig heading with [living_motion](../tests/living_motion.gd), then the sole and support tests. Do not rotate the directional actions a second time.

[PortKit](../world/PortKit.glb) has twelve modules. Keep module names stable for the instance groups. The market canopy, cinema, dry dock and condenser share the existing finish. Check range bounds in the rendered [living_city](../tests/living_city.gd) fixture and compare occupied street views after export. A Blender extension cache write warning during kit generation did not prevent saving or exporting. No extension installation is required.

# Operation 05 · Hinge skinning

The current [Kestrel source](../art/hero/Kestrel.blend) and [runtime GLB](../assets/character/Kestrel.glb) were rebuilt with Blender 4.5.11 LTS. The skin now has 17,705 vertices and 12,932 polygons before glTF splitting. The parent influence rolls off across the shoulder, hip, elbow and knee. A corresponding distal blend carries the sleeves and trousers into the next joint. Six folded rings on each elbow and knee follow the same weights. The kneecaps, joint pins, shoulder plates, equipment and outsole retain their individual bone carriers. The hidden inspection copy is regenerated with the skin.

The Blender authoring script replaces the suit mesh. Save any manual mesh changes separately before rerunning it. From the repository root with the 4.5 LTS executable assigned to `$blender` run

```powershell
& $blender -b --factory-startup --disable-autoexec --python-exit-code 2 -P tools/tailor_kestrel.py -- --replace-suit
& $blender -b --factory-startup --disable-autoexec --python-exit-code 2 -P tools/export_hero.py -- --kestrel
```

The round trip returned 25 bones and 18 actions. Existing UV conventions, runtime surface maps, material slots and clip library are retained. Validate the imported model at 60 fixed steps per second with [the sole probe](../tests/central_quay.gd) and [direction and impact checks](../tests/unbound.gd). The controller rotates the visual carrier independently, so editing a clip to face sideways would turn twice. Keep all authored travel forward. The optional 5.1.2 extension trial was isolated from these files and is unnecessary for export.

# Operation 03 · Editable assets

Use Blender 4.5.11 LTS and work from the repository root. [Kestrel.blend](../art/hero/Kestrel.blend) is the current authoring file. The rigged mesh is under Hero. The hidden **Kestrel | detail study** collection holds a separate unrigged copy with 1.2 mm three-segment bevels and weighted normals for inspecting hard edges. It does not follow later runtime mesh edits automatically. The lower-cost skin is authored directly at 17,561 vertices and 12,920 polygons before export splits and triangulation. Export the armature hierarchy only. Keep the eight K3 material names and PanelUV. The alloy, knit, lens and lamp responses depend on those names in [AssetLibrary](../core/asset_library.gd).

The baked maps come from oversampled 2048² analytic height and wear fields, reduced to 512² OpenGL normals and roughness in Blender. These capture weave and tool marks. There is no sculpt-to-mesh ray projection. The glTF supplies UVs and base material factors. Godot binds the separate maps and clear coat. To rebuild just the maps or export the edited suit with the existing round-trip checks, use the following commands with the local Blender path.

```powershell
$blender = '.\build\author\blender-4.5.11-windows-x64\blender.exe'
& $blender -b --factory-startup --disable-autoexec --python-exit-code 2 -P tools/bake_suit.py
& $blender -b --factory-startup --disable-autoexec --python-exit-code 2 -P tools/export_hero.py -- --kestrel
```

[tailor_kestrel.py](../tools/tailor_kestrel.py) reconstructs the skin and study on the existing rig and explicitly requires `-- --replace-suit`. [forge_port.py](../tools/forge_port.py) rebuilds both PortKit files. Either reconstruction overwrites hand edits. Work in a disposable checkout when comparing generated output.

[PortKit.blend](../art/architecture/PortKit.blend) contains eight separate meshes with point-domain float colours. Metres, Z up, exterior normal along +X. The object spacing is for inspection. Godot uses each local mesh at its bay origin, with the 3.6 m width scaled to fit the frontage. Keep names, origins and active colour attributes intact. Export all objects to [PortKit.glb](../world/PortKit.glb) with Y up, active vertex colours and no animations. Reimport in Godot and check the matched shop, junction and district views after changes. Review [the runtime kit](../world/quay_kit.gd) separately for any collision change.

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

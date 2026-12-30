# Project Valhalla · Phase 1 technical audit

**28 December 2026 · Windows x86-64 · baseline `2161e1e5506a869464fc7f7be3669f7dee5baa8e`**

## Executive summary

**Keep Godot for the next foundation milestone.** Earthfall already has working *source systems* for third-person flight, camera collision, combat, weather, skeletal animation and a bounded encounter. Its biggest obstacle to becoming a city is ownership of world state. A player who crosses 244 m on either horizontal axis returns to spawn. The wave spawner resets the player, props and effects across the scene tree. Adding a second district to that design would make a local encounter capable of resetting both districts.

The first engineering milestone should let the same character and camera run in an exploration session independent of the harbor encounter. The first city milestone should prove repeatable streaming at the existing 48 m/s flight speed on the 4 GiB reference GPU. Expanding the art footprint before either result would make failures expensive to diagnose. The [master plan](VALHALLA_MASTER_PLAN.md) gives the ordered work and release gates.

**Build verdict.** The harbor runs on Godot 4.4.1 with Vulkan Forward+ on the RTX 3050 Laptop GPU. Five runtime suites passed all 128 assertions, and the separate asset fixture passed seven. The Windows x86-64 release exported and launched outside the source tree. The measured scenario covers the existing harbor. Continuous city traversal still needs a multi-district streaming trial.

## Repository and reproducibility

| Item | Verified result |
|---|---|
| Origin and branch | [kanishkK-sync/Thor-game_valhalla](https://github.com/kanishkK-sync/Thor-game_valhalla), public, default and only listed branch `main`. Local `main` tracks `origin/main`. |
| Revision | [2161e1e](https://github.com/kanishkK-sync/Thor-game_valhalla/commit/2161e1e5506a869464fc7f7be3669f7dee5baa8e), “Add project-valhalla files”, 22 Dec 2026. Its parent `80024353026e0c2c5e7532e254b4023a3d03fbc5`, “first commit”, is the root. |
| Ingestion | The selected folder was initially empty. Direct HTTPS Git transport failed, and the GitHub CLI configuration was inaccessible. The connected GitHub repository supplied the exact blob bytes, trees and both commits. Git cloned from that verified local mirror with the public URL recorded as origin. `git fsck --full` passed in the checkout. |
| Local layout | The usable checkout is the **Thor-game_valhalla** subfolder of the selected workspace. A root-level clone attempt could not write a Git pack index in the protected outer `.git`. Use the subfolder for Git commands and open its `project.godot`. |
| Size | 437 tracked files, 132,120,304 bytes (126.0 MiB) of file payloads. Local history pack 76.04 MiB. These measure different representations. |
| Working tree | Clean immediately after checkout, including an ignored-file scan. The two requested Markdown files are Phase 1 additions. No existing user edits were present in the checkout. Git warned that it could not read the user-wide ignore configuration. |
| Versions | Godot 4.4 feature level, launcher pins 4.4.1 stable, historical build `49a5bc7b6`. Project title “Project Valhalla: Earthfall”. Windows file/product metadata `1.0.0.0`. No application release version in `project.godot`. |
| Storage and automation | No gitlinks, submodule manifest, LFS attributes or tracked LFS pointer files identified. No checked-in CI workflow, package lock, engine executable, export template, release executable or game pack. |
| Ignore rules | Editor caches `.godot/`, `.import/`, translations, build/export/temp folders and optional MCP files are ignored. Import descriptors, generated CTEX data and its wrappers are deliberately tracked. Historical logs and GPU samples lie under ignored `tmp/`. |

### Filesystem map

File counts include metadata. The closing appendix enumerates every tracked path and its byte size at the audited revision.

| Directory | Files | Purpose and contents |
|---|---:|---|
| Root | 7 | Project settings and input map, audio bus layout, Windows export preset and launcher, README, validation history and ignore rules. |
| `addons/` | 165 | Terrain3D 1.0.2 editor UI, tools, example shaders/particles, brushes, license and platform binaries. The optional Godot MCP directory contains only a placeholder. |
| `assets/` | 103 | Nine model sources, model/import metadata, external or extracted PNGs, 17 compressed textures and wrappers. Audio stems and environment trim-sheet folders are reserved. |
| `core/` | 21 | Mission entry point, events, preferences, model registry, animation adapter, editor import, procedural meshes, storm, audio and combat effects. |
| `player/` | 17 | Player scene/controller, rig, secondary pose offsets, weapons, projectiles and orbital ability. |
| `world/` | 28 | Harbor scene, procedural buildings/roads, terrain and baked regions, relays, waves, destructible bodies and props. |
| `enemies/` | 6 | Trooper, interceptor and walker roles share one body/controller. Separate plasma and impact-pose scripts. |
| `audio/` | 2 | Storm audio implementation derived from the core audio director. |
| `shaders/` | 34 | 16 project shaders plus a shared include and corresponding UID files. Water, facades, sky, weather, wetness, equipment, VFX and screen overlays. |
| `ui/` | 12 | Code-built Godot Control/CanvasLayer title screen, pause/results, preferences, HUD and projected damage text. |
| `tests/` | 24 | Eight scene/script pairs including a fixture generator, model/import, equipment, combat, wet street, showcase and end-to-end mission checks. |
| `tools/` | 7 | Blender equipment generation and preview, Godot coastal terrain bake and replacement car palette. Some tools overwrite source assets when run. |
| `docs/` | 10 | Nine prior validation images and an engine import exclusion marker. |
| `build/` | 1 | Godot import exclusion marker only. |

## Build and launch report

**28 December reproduction.** GitHub main and the checkout both resolved to the SHA above. The first launcher attempt exited 1 because the editor was missing. The workspace now has a portable Godot 4.4.1 editor beside the checkout. With the launcher environment override, the launcher log records Forward+ startup. A disposable project copy completed the graphical import and a direct 120-frame main-scene run. Both the engine logs and the captured smoke-test output were checked for errors and warnings. No script, shader, missing-resource or crash diagnostics were recorded in these runs.

| Check on audited source | Observed result |
|---|---|
| Imported models, equipment, prototype combat, harbor showcase | 25/25, 15/15, 24/24 and 24/24 respectively. A separate headless repetition of the combat suite also passed. |
| Gold Master end-to-end scenario | 40/40 checks. Entered Play from title, paused, resumed, switched settings, restarted, reached victory and defeat, retried, and saved a 1920 x 1080 frame. |
| Terrain and effects | Wet-street run confirmed the vehicle landing decal. The synthetic asset generator, import and seven fixture assertions succeeded. |
| Resource stability | Ten resets returned to 2,173 live nodes, 211 resources and zero orphans. Godot renderer peak was 737,668,112 bytes during the Gold Master suite. |
| Export and standalone startup | Pack export produced 38,739,520 bytes. Using the matching Windows x86-64 templates, release export produced a 136,259,376-byte embedded-pack executable and a 3,549,184-byte Terrain3D DLL. Outside the source tree, the executable opened the Earthfall window, selected Vulkan Forward+ on the RTX 3050 and exited 0 after a 180-frame launch check. The gameplay assertions above ran against the project copy. |
| Local playable build | Open `build/phase1-windows/Valhalla.exe` with `libterrain.windows.release.x86_64.dll` in the same folder. Both files were compared byte-for-byte by hash with the tested package. |

For editor-backed play in this workspace, from the checkout run:

```powershell
$env:VALHALLA_GODOT_EXE = (Resolve-Path '..\Godot-4.4.1\Godot_v4.4.1-stable_win64.exe').Path
.\Play-Valhalla.cmd
```

**Recorded in the repository.** [VALIDATION.md](../VALIDATION.md) reports 88 original assertions plus 38 Gold Master assertions passing on Godot 4.4.1, plus a separate seven-assertion fixture and a wet-street capture. It reports no errors or warnings in those final runtime runs. A 38.7 MB PCK exported. Standalone Windows EXE generation was blocked by missing matching export templates. An earlier first-time headless textured GLB import emitted `Parameter "t" is null` from dummy texture storage. The report records a successful normal Forward+ import. The local-log links are mostly absent from Git, and the visual captures predate the two December 22 commits.

**Clean reproduction procedure.** Start in this checkout. Use the official standard Godot 4.4.1 Windows x86-64 editor/console and a Vulkan-capable driver. The game uses GDScript, so no .NET SDK, C++ compiler or external package restore is needed for the bundled Windows build. Blender is needed to regenerate authored assets. It is unnecessary to launch existing imports. Keep the bundled Terrain3D DLLs and `.gdextension` together. Point `VALHALLA_GODOT_EXE` at the editor for the normal launcher. For direct console use, set PowerShell's `$godot` to the console executable. Run from a clean disposable checkout when investigating importer writes.

```powershell
& $godot --version
& $godot --path . --rendering-method forward_plus --rendering-driver vulkan --import
& $godot --path . --rendering-method forward_plus --rendering-driver vulkan
& $godot --headless --path . res://tests/prototype_smoke.tscn
& $godot --path . --resolution 1920x1080 --rendering-method forward_plus --rendering-driver vulkan --max-fps 60 res://tests/gold_master_smoke.tscn
& $godot --headless --path . --export-pack "Windows Desktop" build/Valhalla.pck
& $godot --headless --path . --export-release "Windows Desktop" build/Valhalla.exe
```

The last command requires matching Windows export templates. Distribute and test the native Terrain3D release library with the embedded-PCK executable. Test the resulting folder outside the checkout. Evaluate startup and output logs as well as exit codes. The launcher returns after starting the game process. The synthetic asset check has a prerequisite: generate its fixture scene, run a regular editor import, then run the check. The normal project import uses `core/pbr_import.gd`, generates mipmaps, clamps textures to 1K and stores BPTC CTEX plus a typed resource wrapper.

## Current game and dependencies

| System | What the audited sources implement | Boundary of the evidence |
|---|---|---|
| Session | The main scene loads a live harbor title view. Play enters a three-wave encounter with a walker, three relays, health, victory/defeat, restart, pause and settings. | Encounter flow exists. A persistent exploration session is absent. |
| Traversal and camera | CharacterBody3D/Jolt, mouse look, camera-relative walk/sprint, jump/double jump, hover, hammer-dependent flight up to 48 m/s, dive and landing. The offset camera sweeps a sphere against scenery and changes FOV with speed. | Horizontal arena recovery activates past ±244 m, or below −18 m. No climbing, vaulting, wall-running, grappling or continuous district traversal found. |
| Combat and AI | Throw/recall, lightning, axe combo and beam, timed hit-stop, orbital strikes, directional shields and body impulses. Rigid-body enemy roles pursue the player, use local avoidance rays and bounded waves. | No generic city navigation graph, crowds, tactical city encounters or traffic AI. A frontal enemy shield does not establish a player parry/block system. |
| World | A saved 512 × 512 m heightfield, coast, crater, harbor blocks, roofs, overpass and water. Procedural street batches and launchable vehicles/containers. | Four 256-pixel regions, six mesh LODs and 64 m terrain collision radius. Urban content is constructed together. Vehicles are physics props. |
| Animation | Skinned glTF, semantic clip lookup, runtime AnimationTree, cadence control, attachment nodes, additive pose modifiers and procedural cape. | Hero has 24 source clips. Generated airborne poses fill a real authoring gap. |
| Presentation | Vulkan Forward+, custom shaders, Jolt Physics, Control/CanvasLayer UI, InputMap plus mouse events, AudioStreamGenerator stems on Godot buses, stereo mix settings. | No external sound middleware or authored audio recordings identified. Graphics tiers change render scale and effects. |
| Persistence and networking | ConfigFile persists validated preferences to `user://valhalla_settings.cfg` via staged rename. Encounter state is in memory. | No world save schema, inventory progression, online session or replication implementation found. |

**Visual inspection.** The current 1080p showcase frame shows a crowned character with a legible hammer and shield silhouette. The wet pavement picks up the lightning and the broad ring around the character. Consecutive building fronts repeat the same flat window grid, and the roofline has few distinctive landmarks. A district art trial should first test whether a player can recognize their landing roof from the air. The committed [harbor](validation/valhalla-gold-master.png) and [wet-street](validation/wet-street.png) images provide earlier comparison views. A still frame cannot establish flight feel or temporal stability.

### Runtime dependency graph

```mermaid
flowchart TD
    Config["project.godot"] --> Mission["Mission and menus"]
    Config --> Globals["EventBus and Settings"]
    Mission --> Arena["CoastalArena"]
    Arena --> Landscape["Terrain3D and baked regions"]
    Arena --> Population["Buildings, street props and waves"]
    Arena --> Player["PlayerController and camera"]
    Arena --> Presentation["Environment, HUD and audio"]
    Player --> Combat["WeaponManager and abilities"]
    Player --> Actors["AssetLibrary and AssetActor"]
    Population --> Actors
    Actors --> Imports["Imported glTF, skeletons and PBR"]
    Combat --> Globals
    Presentation --> Globals
```

Godot scenes compose the major nodes. GDScript also creates much of the active scene in `_ready()`. Jolt supplies rigid/character physics, Terrain3D supplies the native terrain clipmap, and Godot's editor converts sources into runtime resources. Runtime script classes connect through scene paths, groups, signals, static caches and some direct cross-references. There is a concrete ownership cycle: the player constructs its weapon manager/ability children, and those children read or mutate the player's state. The mission reaches through the arena to its player, HUD, spawner and audio. These are runtime dependencies even where a static preload graph would look acyclic. The current strengths are reusable scene fixtures, shared meshes/materials, isolated preference persistence, capped encounters and a working fallback path for missing optional models.

## Assets, references and character pipeline

### Model inventory

All filenames in this table are under `assets/models/`. Dimensions are approximate **mesh-local POSITION bounds** across primitives before node transforms, posing and runtime fitting. For multi-mesh assets these are a source-space indicator. Geometry memory is the sum of distinct vertex attribute and index accessor payloads, rounded in KiB. GPU packing, skinning, animation, textures, mipmaps, shared instances and engine overhead change actual residency.

| Asset | Source bytes | Dimensions X × Y × Z | Triangles / geometry KiB | Dependencies, current use and status |
|---|---:|---|---:|---|
| `hero.gltf` | 3,790,158 | 1.68 × 1.90 × 0.37 | 11,110 / 1,167 | Four meshes, one skin, 62 joints, 24 clips. Selected player fitted to 1.9 m with wrist and chest attachments. **Usable but needs optimization** for animation and deformation quality. |
| `Suit.gltf` | 3,315,342 | 1.76 × 1.86 × 0.37 | 7,674 / 820 | Five meshes, one skin, 62 joints, 24 clips. Outside the registry. **Unused** by normal gameplay. |
| `alien_trooper.gltf` | 1,213,599 | 4.65 × 3.81 × 1.34 | 4,724 / 205 | 43 joints, 14 clips, 512² atlas, fitted to 2 m, shield behavior in AI script. **Usable but needs optimization**. |
| `alien_drone.gltf` | 284,368 | 1.26 × 3.71 × 1.24 | 3,820 / 167 | Four joints, eight clips, 32² atlas, interceptor fitted to 1.2 m. **Placeholder** for premium close-ups. |
| `alien_mech.gltf` | 5,152,038 | 7.26 × 6.53 × 2.46 | 7,864 / 440 | 47 joints, 20 clips, 2K atlas reduced on import. Three skin-root branches. Walker fitted to 5.2 m. **Usable but needs optimization**. Largest individual file. |
| `car.glb` | 195,356 | 1.50 × 1.40 × 2.90 | 2,304 / 183 | Six meshes, 128² replacement `Textures/colormap.png`, fitted to the vehicle envelope. **Placeholder** street/physics prop. |
| `custom_mjolnir.glb` | 4,597,472 | 0.73 × 1.02 × 0.35 | 4,148 / 329 | Right wrist and thrown model, four 1K maps, Blender equipment generator. **Usable but needs optimization** and release provenance review. |
| `custom_stormbreaker.glb` | 4,639,780 | 0.93 × 1.50 × 0.33 | 8,106 / 476 | Right wrist, four 1K maps, same generator. **Usable but needs optimization** and release provenance review. |
| `sakaaran_shield.glb` | 4,813,328 | 0.47 × 0.92 × 0.84 | 8,244 / 546 | Left wrist, three 1K maps, same generator. **Usable but needs optimization** and release provenance review. |

### Other major assets

| Asset path or family | Format, size and dependencies | Memory, quality and status |
|---|---|---|
| `assets/models/*_Albedo.png`, `*_Normal.png`, `*_ORM.png`, `*_Emission.png` | 11 exported 1024² maps. Each byte-matches an embedded equipment PNG. Two weapons use four maps each and shield uses three. | About 1.33 MiB per 1K BC7 map including mips, roughly 14.7 MiB for 11 distinct resident maps under that assumption. **Usable but needs optimization**. Count shared runtime resources once. |
| Alien atlases and car palette | Source PNGs 32², 512², 2048² and 128². Three alien PNGs match embedded image payloads. The car resolves its external palette. | The mech source is capped to 1K. The 32² drone has little close-range detail. **Placeholder** or prototype quality depending on viewing distance. |
| `assets/textures/imported/*.ctex` and `*.ctex.res` | 17 pairs. CTEX payload files total 17,194,980 bytes and wrappers 6,856 bytes. Resolution is encoded in each filename. | Approximately 16.4 MiB of stored compressed texture data across the set. Actual residency depends on loads. **Usable but needs optimization** and engine-upgrade validation. |
| `world/terrain_data/` | Four height/control/color regions, one asset collection and six baked terrain texture resources. Three 128² surface sets. Saved ground depends on Terrain3D. | **Usable but needs optimization** for a larger world. For four float-height 256² tiles, height samples alone would take 1 MiB before control/color, collision, LOD buffers and overhead. |
| `world/city_detail.gd`, `world/street_detail_populator.gd` | Procedural facades, roof equipment, street furniture, 40 m MultiMesh cells, separate dynamic bodies. Buildings are assembled from geometry in code. | **Placeholder** urban art. Historical check counted 332 props and 20 dynamic bodies. Draw submission, shadows and node count matter more than source bytes. |
| `shaders/`, arena materials and procedural effects | Wet asphalt, facades, storm sky/lens, ocean, mist, rain and combat materials. `coastal_water.gdshader` had no literal project reference in the scan. | Active shaders **usable but need optimization**. Unreferenced water variant **unknown** until dynamic loads are excluded by runtime capture. |
| `docs/validation/*.png` | Nine documentary captures, about 16.5 MiB total. Two are 1586 × 858 and seven are 1920 × 1080. | Reference only. Excluded from game content. **Unused** at runtime. |
| `addons/terrain_3d/bin/` | Native multi-platform binaries including Windows debug and release x86-64. The Windows debug DLL is 4,220,416 bytes. | Required native dependency. **Usable** on the historical Windows target. Other platforms need their own smoke tests. |
| `assets/audio/stems/`, `assets/textures/trim_sheets/` | Reserved directories. The audio implementation synthesizes streams at runtime. | **Placeholder** source directories. No standalone dialogue, music recordings, traffic fleet, rigged civilian set or authored city building kit found. |

**Integrity checks.** Git object validation passed. All nine model containers parsed, buffer lengths and accessor bounds were valid, and external model references resolved. CRCs passed for tracked PNGs and inspected embedded PNGs. All 17 CTEX payload digests agreed with the filenames. Each wrapper exists. Checked importer source paths resolved. Literal scene external resources and script preloads resolved. No duplicate UID declarations appeared across the inspected import descriptors and UID sidecars. Full Godot deserialization and rendered deformation are separate outstanding checks.

No two nonempty tracked files were byte-identical. The 14 embedded/external PNG matches are meaningful content duplication despite distinct whole-file hashes. The model registry intentionally selects a procedural container when `container.glb` is absent. The synthetic test model is generated. Four Terrain3D Linux ARM64/RISC-V debug/release paths in `terrain.gdextension` are absent, while the Windows pair is present. A Markdown link scan found 61 distinct unresolved local targets, principally ignored validation artifacts. The README also ends in mixed-encoding text. Preserve all originals pending a decision about packaging and documentation.

### Blender as the canonical character source

The current hero exports a 62-joint skeleton with `CharacterArmature → Root → Body → Hips → Abdomen → Torso → Chest → Neck → Head`. Shoulders descend from Chest, arms reach `Wrist.L/R` and finger chains. Upper legs descend from Body, while `Foot.L/R` and `PT.L/R` descend directly from Root. A conventional shin-to-foot retarget assumption will fail. No mesh morph targets were found in the nine models. A facial rig, facial expressions, full-body IK, general retarget map, hair simulation and production cloth simulation were not evidenced. Code-driven cape segments, SkeletonModifier3D offsets and enemy impact poses provide secondary motion. Silhouette and wrist attachment are visible in the historical renders. Shoulder volume, foot contact and twist deformation through a complete motion cycle are unverified.

The current Blender Python tools rebuild and preview **equipment**. There are no tracked character-authoring `.blend` files. Use **Blender 4.4.3** for reproducing the old equipment toolchain. Adopt **Blender 4.5 LTS** as the proposed baseline for original character work after a round-trip test, then record the exact patch and exporter preset. [Blender release](https://www.blender.org/releases/4-5/) · [Godot retargeting guide](https://docs.godotengine.org/en/4.4/tutorials/assets_pipeline/retargeting_3d_skeletons.html)

1. Maintain one versioned source rig per character in Blender, in meters, with neutral rest pose, unit armature scale, explicit forward marker and a root at ground level. Preserve the old import adapter for the prototype. Define root motion and pelvis separately. Use consistent `.L/.R` names, sockets for both wrists and cape, an export-ready deform collection, and a separate IK/control collection.
2. Model, weight and retarget in Blender. Build foot and hand IK with pole controls, twist distribution and corrective shapes. Validate shoulder lift, deep squat, wrist turn and weapon grips. Prepare cape pin weights in Blender. Start with bones/baked motion for the cape and hair on the 4 GiB target. Use facial shape keys for blink, jaw and expressions only on characters that require them.
3. Organize one named Action per clip, e.g. `Hero_Locomotion_Run_Fwd_Loop`, `Hero_Air_Land_Heavy_Once`. Store rate, loop, contacts, root-motion policy and event markers in an export manifest. Keep locomotion in place while the controller owns displacement. Bake IK and constraints to deform bones at a declared sample rate. Preserve additive and root-motion variants explicitly.
4. Export glTF 2.0 GLB with skin, required actions, morph targets where used, applied mesh transforms, normals/tangents and declared texture color spaces. Test meter scale and facing using a marker and a known one-meter reference. Exclude authoring controls. Verify moving feet, shoulders and sockets after reimport into a clean Blender scene.
5. In Godot validate skeleton rest pose, bone map, bind transforms, 1.9 m reference height, action names/durations, foot contact, attachment alignment, LODs and material budget. Use SkeletonProfileHumanoid/BoneMap where shapes are compatible. Give the atypical legacy foot hierarchy an explicit correction or bake in Blender. Drive an AnimationTree with controller intent, grounded state, actual speed and vertical velocity. Layer runtime aim and foot placement after base locomotion.
6. Small future Blender command-line checks can validate names, parentage, normalized weights, missing images, control-bone leakage, action sampling and mesh budgets. Batch export only after one source rig can be rebuilt and reimported twice with matching metadata. Validate generated LOD deformation and facial corrective extremes visually before promotion.

## Rendering assessment

Forward+ is already producing a storm-lit district. High uses full-resolution 3D, TAA plus 2× MSAA, 48-step SSR and an 80 m directional shadow range. Balanced uses 90% scale per axis, 24-step SSR, TAA and 62 m shadows. Performance uses 75% scale, TAA and 43 m shadows with SSR, SSAO and volumetric fog disabled. UI remains at viewport resolution. Two 2048 shadow settings are present. The following costs are relative engineering/GPU estimates for this reference laptop. Each technique needs an A/B capture on the same flight route.

| Technique | Compatibility and current evidence | Visual gain and likely cost | Scalable implementation |
|---|---|---|---|
| PBR, roughness, metallic and normals | StandardMaterial3D, ORM data, equipment normal maps and a custom surface importer already exist. | High gain at street level. Texture footprint and material changes dominate. | Begin with calibrated albedo/roughness, tangent-space normal and packed ORM. Share trim sheets and tint by instance. |
| Scans, material blending, layers and dirt | Scanned production kit absent. Terrain blends procedural materials. Shader masks and decals fit Forward+. | High variety from a small palette. Each layered texture adds samples and residency. | Tile asphalt/brick, blend two materials near view, bake distant layers and dirt into atlases. |
| Clear coat and flakes | Hero polish enables clear coat on selected surfaces. A flake finish is feasible with shader detail. | Moderate close-range gain. Extra lobes/noisy highlights can shimmer in motion. | Use coat selectively for paint, a filtered micro-normal for flakes, and suppress at distance. |
| Displacement and parallax occlusion | Mesh/vertex displacement requires sufficient geometry and collision authoring. Height/deep parallax is available on suitable materials. | Real silhouettes justify geometry. Parallax improves shallow depth but steep views and extra samples cost GPU time. | Model roof edges and climbable ledges. Limit parallax to close, static surfaces. Use normals elsewhere. |
| Dynamic reflections, reflection probes and SSR | Arena uses sky reflection, SSR and a procedural additive beam reflection on asphalt. | Wet streets benefit strongly. SSR loses off-screen information. Frequent probe refreshes multiply rendering work. | Use a sky fallback and baked/local probes per district. Restrict dynamic refresh to selected near locations. Keep the existing SSR quality tiers. |
| Cascaded shadows, virtual shadows and contact | Godot directional shadows support split distances. No virtual-shadow-map pipeline observed. | Near contact anchors feet and vehicles. Long sun cascades cost fill and draw calls. | Budget near cascades and fade distant casters. Use AO or a small contact decal where fine contact is missing. Reserve virtual shadows for a separately justified renderer investigation. |
| Ambient occlusion | SSAO on two presets. Baked AO and material AO can survive lower tiers. | Strong at wall joints and under props. Screen-space cost follows pixel count and radius. | Bake facade cavities, use short-range SSAO close to camera, profile at street and skyline heights. |
| Volumetric lighting, fog, god rays and smoke | Global volumetric fog and local harbor FogVolume are present. Light shafts and local smoke are compatible with Forward+. | Depth cues and weather isolation are valuable. Volume resolution, overdraw and shadowed lights are expensive. | Atmospheric distance fog for skyline, a few local volumes/shafts for hero views. Use depth-faded smoke cards at lower quality. |
| Volumetric particles and destruction plumes | GPU particles, decals and bounded fragments exist. Full simulated volumetric particles would need extra systems. | Dense impacts read well up close. Overlapping plumes consume fill rate and memory. | Use flipbooks/impostors and a few nearby fog volumes. Cull hidden emitters and expire debris. |
| Atmospheric scattering and weather | Custom storm sky, player-local rain and fog exist. No continuous day/night/weather simulation found. | Skyline layering benefits flight. Real-time sky updates, shadows and probes can spike together. | Blend authored sky states and fog parameters. Decouple sun, probe and cloud update rates. |
| Wetness, puddles, rain reflections and ripples | Wet surface/asphalt and water shaders provide a starting point. No city-wide hydrology evidenced. | Wetness breaks material repetition. Extra reflections and animated normals raise shading cost. | One weather scalar plus authored drainage masks. Animate ripple normals near the camera. Render distant puddles with roughness/sky only. |
| Heat haze | Screen texture distortion or particles can approximate refraction. | Local exhaust adds motion cues. Large transparent quads and screen copies are costly. | Limit to a few hot sources on High and fade on distance. |
| Cinematic exposure, HDR and tone mapping | AgX, exposure and glow configured. HDR internal rendering and HDR monitor output are distinct deliverables. | Improves bright sky-to-alley transitions. Aggressive exposure can obscure landing cues. | Bound exposure changes, tune fixed reference views. Validate display HDR separately if it becomes a platform requirement. |
| Anti-aliasing | TAA on all three tiers. MSAA supplements High. | Essential for thin cables, window grids and flight. Ghosting, blur and fill cost vary. | Compare motion captures at street/roof speeds. Test sharpness, alpha foliage, disocclusion and ghost trails per tier. |
| Vegetation translucency and wind | Foliage kit absent. Two-sided/backlit materials and vertex shaders fit the renderer. | Helps canopy depth. Alpha overdraw and double-sided shadows can dominate parks. | Alpha scissor where possible, vertex-weighted wind, disabled distant leaf shadows. |
| Vegetation LOD, scattering, instancing and interaction | Terrain3D and MultiMesh provide building blocks. Active urban vegetation population not demonstrated. | Strong district identity. Oversized batches cull poorly. Per-plant physics is costly. | Seed scatter per cell. Use mesh to card to canopy proxies, per-cell bounds and small near-player bend volumes. |
| Per-object motion blur and depth of field | No exercised object-motion blur pass. Forward+ offers compositor extension points. Camera DOF is feasible. | Cinematic in controlled shots. Velocity/history passes cost GPU time and can hide traversal contacts. | Prefer existing speed lines and FOV in normal play. Reserve DOF for authored shots. Prototype blur only with verified skeletal motion vectors and a disable switch. |
| Camera shake, impact effects, GPU particles and destruction | Scripted recoil, shockwave materials, sparks, rain, rigid-body reactions and breakable props are implemented. | Strong feedback already. Stacked shake, transparent particles and debris simulation can mask collision signals. | Clamp additive shake, expose intensity, prioritize nearby effects, pool expensive emitters and replace distant damage with a material state. |
| Damage states | Prop deformation/tint, decals and fragments exist. Persistent district damage would need a stored state. | A changed silhouette or material reads clearly. Unique materials per instance undermine batching. | Use bounded shared damage variants, per-instance parameters and persistent IDs only for meaningful changes. |

Engine references: [Godot 4.4 materials](https://docs.godotengine.org/en/4.4/tutorials/3d/standard_material_3d.html), [rendering feature list](https://docs.godotengine.org/en/4.4/about/list_of_features.html), [compositor](https://docs.godotengine.org/en/4.4/tutorials/rendering/compositor.html), [3D optimization and culling](https://docs.godotengine.org/en/4.4/tutorials/performance/optimizing_3d_performance.html).

## Open-world feasibility and performance

The terrain clipmap solves ground mesh LOD and local ground collision. A flying character still needs buildings, roofs, cables, collision, navigation, lighting, audio and save state to arrive together. StreetDetailPopulator already partitions static batches into 40 m cells with a 150 m visibility end. Dynamic parts share a special bucket and update transforms/colors in physics ticks. Visibility ranges alone do not release their resources or suspend their logic.

| Subsystem | Proposed city architecture | Trial and failure condition |
|---|---|---|
| Streaming / partition | Store a manifest of independently loadable cells with stable district, cell and object IDs. Queue prioritized threaded resource requests in flight direction. Poll readiness, budget main-thread instantiation, support cancellation, activate collision first, then detail. Maintain a safe last-ready position. | Cross a boundary, reverse immediately, teleport and revisit. Reject duplicate objects, stale results from old requests, missing roofs or repeated whole-frame stalls. |
| Mesh LOD, HLOD, skyline, occlusion | Tile shared MultiMeshes by material and cell. Combine block silhouettes into mid-distance proxies and each district into a cheap skyline. Bake solid building occluders. Preserve landmark silhouettes from the air. | Compare street, roof and aerial views. Sweep camera across transitions, count draw calls by pass and verify that interiors, rear streets and props can leave residency. |
| Terrain and vertical spaces | Retain terrain regions for ground/water. Encode bridges, elevated roads, tunnels and interiors as separate geometry/nav layers with explicit portals. | Verify movement over/under one road, roof landings, interior entry, and sunlight transition. Terrain collision alone cannot represent an overhang. |
| Texture residency and memory | Package shared trims separately from unique cell assets. Use mipmaps and bounded texture sets. Coarse resource groups with explicit lifetimes provide the first texture streaming strategy. | Inspect high-water memory and eviction after backtracking. A mip chain by itself does not prove demand paging or eviction. |
| Population, traffic, navmesh | Bake pedestrian walkable surfaces per cell. Stitch compatible borders and use links for vertical transitions. Use lane graphs for vehicles, spatial queries for nearby encounters, and lower-rate offscreen agents. | Cross tile borders at nav seams, unload a neighbor mid-path, bound active agents, test a blocked intersection and a fast U-turn. |
| Physics and destruction | Near interactions use Jolt bodies. Middle distance uses simplified proxies. Distant traffic can be schedules and positions. Promote before the player reaches an actor, carry only meaningful damage across unloads. | Compare CPU time with static/dynamic counts, verify sleep/wake, sweep at maximum dive speed, and keep collision ready ahead of rendered detail. |
| Audio, background simulation and persistence | Crossfade district audio, stream long future ambience, pool local voices and budget occlusion queries. Simulate distant traffic/NPCs in time steps. Store small versioned changes against deterministic seeds. | Run two round trips, restart from a checkpoint, test interrupted writes, ensure no duplicate audio workers, voices or persistent actors. |

At 48 m/s the hero crosses 128 m in about 2.7 seconds. If a measured cold-load-to-collision p99 is two seconds, forward reach must exceed 96 m **plus** a turn/braking margin. This is an example for sizing a trial. A 55 m/s dive also needs a vertical safety envelope. Choose cell size and prefetch rings from the measured worst route, including 180° turns, and keep ahead-of-player collision independent of render-detail tiers. [Godot background loading](https://docs.godotengine.org/en/4.4/tutorials/io/background_loading.html) · [Navigation regions](https://docs.godotengine.org/en/4.4/tutorials/navigation/navigation_using_navigationregions.html)

### Evidence and proposed planning budgets

The 28 December encounter run averaged 60.4, 60.5 and 60.6 FPS on High, Balanced and Performance respectively. Its p95 frame times were 17.7, 17.3 and 17.5 ms, with zero draw-time pipeline compilations in those samples. Each preset spans 120 frames under a 60 FPS cap. Even Balanced exceeded the 16.7 ms frame budget at p95. The December 17 report recorded a 1,581 MiB whole-device VRAM peak across suites. The December 28 Godot renderer peak was 737,668,112 bytes. The two measurements have different scopes. Long travel, cold cell activation and rapid reversals still require dedicated profiling.

Assume Windows x86-64, RTX 3050 Laptop 4 GiB, 1080p output, Balanced internal scale, a 60 Hz target, single-player, and a future reference machine with 16 GiB RAM and an SSD. The GPU model was verified locally. RAM and storage assumptions below are design inputs. All numerical targets are provisional.

| Resource | Starting budget or sizing rule | How to decide |
|---|---|---|
| CPU | 16.7 ms frame period. Aim initially for 8–11 ms main-thread critical path including physics, with roughly 1–2 ms of incremental cell activation on typical frames. | Record p50/p95/p99 main and physics times, active bodies, script time, allocations and activation duration on cold/warm routes. CPU/GPU pipelines overlap. |
| GPU | Aim for 12–15 ms on Balanced to leave headroom within a 16.7 ms frame. Start with existing quality switches. | Use timestamped pass captures for shadows, opaque, transparency, SSR, volumetrics and post. Record draw calls per view and per shadow pass. Derive a draw ceiling where CPU submission actually saturates. |
| VRAM | Preserve the historical project ceiling of **2.4 GB decimal whole-device** (about 2,289 MiB) for the first streaming trial. Current desktop usage and peaks during paired-cell overlap consume that allowance. | Sample external device memory and Godot allocations separately. Test the busiest overlap and extended returns. Revisit art density if the observed ceiling prevents a representative block. |
| System RAM | On an assumed 16 GiB machine, begin with a 3–5 GiB game working-set envelope including overlapping cells. Keep editor and OS overhead separate. | Log process working set/private bytes plus mesh, animation, audio and staging pools. Expect a plateau across repeated round trips. |
| Storage | Plan from measured bytes per **unique** block and shared kit. Illustrative 100 blocks × 25–75 MiB compressed unique data gives 2.4–7.3 GiB before shared assets, audio, binaries and patch overhead. | Export one representative block and two variants. Measure incremental package size; avoid projecting from source Git size or counting shared textures 100 times. |
| Streaming bandwidth | At 48 m/s, a 128 m cell boundary arrives every 2.67 s. A 16–32 MiB compressed bundle implies about 6–12 MiB/s for one newly exposed cell per crossing. A three-cell front implies 18–36 MiB/s before bursts. | Measure disk throughput, decompression, upload time and main-thread activation separately. Profile diagonal turns and low-speed disks if supported. Do not promise HDD support from an SSD run. |

### Technical debt and release risks

| Severity | Evidence | Consequence and next action |
|---|---|---|
| Critical for distribution | Imported character/vehicle assets lack a per-asset license ledger in this tree. Existing product, equipment and ability names include franchise-associated references. Terrain3D has its own bundled license. | Block external reuse of unclear assets/branding until provenance and permitted uses are documented or original replacements exist. This is an evidence gap, not a determination of infringement. Preserve the prototype for internal regression. |
| High | `player/player_controller.gd:248` uses a fixed ±244 m recovery boundary. `world/siege_spawner.gd:18` resets tree-wide groups and the first player. `core/mission.gd` binds named arena children at startup. | More than one district or encounter can interfere with the session. Make recovery and encounter ownership explicit, keeping a legacy harbor adapter. |
| High | `core/asset_library.gd:6` and `:68` retain scenes and finishes statically. First scan loads all known model paths synchronously. World construction and batching happen in ready callbacks. | Loading a larger registry could stall traversal and keep whole districts resident. Keep shared hero assets resident; give district resources explicit load/unload owners. |
| High | Mission, spawner, weapon manager and orbital ability all assign `Engine.time_scale`. Camera authority also moves between title, hero and orbital cameras. | Pause, restart and interrupted traversal actions may restore the wrong owner. Centralize ownership transitions and test interruption pairs before adding abilities. |
| Medium | Import, runtime checks and a Windows release now reproduce on the reference laptop. Machine-specific logs live outside Git, and the repository has no automatic package check. | Archive results by commit and test the release on a second Windows machine, including a playable path from title to gameplay. |
| High | `core/pbr_import.gd` serializes a Godot-specific CTEX header, writes into source assets, and does not check every open/save result. Missing assets can silently select a procedural fallback. | Imports/upgrades may appear visually plausible with the wrong data. Keep the engine pinned, check selected asset identities and round-trip a fresh fixture before an upgrade. |
| Medium | Global group scans in targeting, HUD and spawner, per-tick updates of dynamic batch members, hardcoded coordinates, wave counts and actor size conventions. | Acceptable in a bounded arena. Profile and replace the costly queries with nearby registries and cell-owned data when measured. |
| Medium | Runtime builds animation graph from names; legs/feet use unusual ancestry; generated air poses and hardcoded bone names bind movement to this hero. | Introduce a validated skeleton and semantic manifest before scaling the animation library. Preserve clip fallbacks through the transition. |
| Medium | Fullscreen/post effects, per-player rain, real-time sky, repeated facades and synchronous mesh creation constrain scale. | Establish pass timings and asset variety targets on a representative street, roof and skyline before city expansion. |
| Low | README advertises 1,000 rain particles; `world/coastal_arena.gd:200` assigns 3,400. README has a mixed-encoding tail. Several declared Linux plugin architectures lack binaries. | Align documentation after measurement. Declare and test each supported platform explicitly. |
| Informational | Generated CTEX wrappers, import sidecars, preview images, optional procedural models and the core/derived audio director serve distinct purposes. | Preserve these dependencies. Exclude documentation from export and measure actual resource duplication before changing storage. |

### Asset acquisition and originality

| Category | Proposed source and method | Acceptance before use |
|---|---|---|
| Road, stone, brick, concrete and metal surfaces | Start with selected CC0 texture sets from Poly Haven or ambientCG. Assemble original modular trim/atlas layouts and wet/dry variants in Blender. | Record item URL, creator, license/date, scale, map convention, source checksum, import size and edited derivative. Verify the license applies to the asset. |
| Buildings, roofs, bridges, interiors and landmarks | Model an original modular Blender kit against a meter grid. Generate street/block placement using original layouts. Hand-author landmarks, entrances, hero sightlines and traversal silhouettes. | Verify grid alignment, separate collision, accessible roof contacts, UV density, HLOD silhouette and credible street-level scale. |
| Props and vegetation | Use licensed scans for generic rocks, bark and terrain detail. Build original street furniture, tree variants, foliage cards and interaction proxies. Procedurally scatter by district rules. | Check rights, triangle count, alpha coverage, wind weights, LOD transitions and batch compatibility in-engine. |
| Vehicles and crowds | Build original generic body styles and characters in Blender, share modular materials and rigs. Use lane simulation and visual variation later. | Document source authorship. Remove third-party marks from release assets. Validate collision, wheel/pivot locations, rig and near/far budgets. |
| Specialized packs | Consider a purchased pack only for a proven gap after a representative block is measured. For Fab/Megascans, retain the exact acquisition record and applicable listing license, including any engine limits. | Verify Godot use and redistribution in a compiled game are covered by that specific grant. Review older Quixel entitlements individually. No purchases or downloads were required for the audit. |

Sources: [Poly Haven license](https://polyhaven.com/license), [ambientCG license](https://docs.ambientcg.com/license/), [Fab Standard License](https://www.fab.com/eula). Maintain original character identity, equipment, branding, architecture, city layout, UI and audio. Use the requested superhero references to judge movement readability, responsiveness and visual craft.

## Engine decision and Phase 2 handoff

Keep **Godot 4.4.1 + Forward+ + Jolt + Terrain3D 1.0.2** for reproduction and the next foundation work. It already integrates the camera, rigs, equipment, physics and tests. A migration would require rebuilding and revalidating each of those interactions. Godot supplies async resource reads, visibility ranges, instancing and navigation regions. The project must still author cell ownership, scheduling, HLOD content, traffic, population simulation, world persistence and performance instrumentation.

If a representative multi-cell trial misses the agreed frame/residency target after measured bottlenecks have been addressed, collect the CPU/GPU timelines, residency captures, team effort and content costs. Compare the **same original block, hero, route and hardware** in a time-boxed alternative-engine trial only after authorization. Decide on measurable streaming or production-tooling advantages and the cost of replacing the working harbor systems. Shipping a premium-scale city remains a milestone decision.

**Phase 2 sequence:** pin and reproduce the baseline, define ownership and regression contracts, isolate session/recovery, stabilize input and movement, give the camera/time effects clear owners, expose an animation contract, then qualify the result on the existing harbor and an exploration test harness. The [master plan](VALHALLA_MASTER_PLAN.md) identifies files, dependencies, complexity, acceptance criteria and tests for each task. Phase 1 ends with the audit and plan.

## Appendix · revision inventory

This manifest excludes Git internals, editor caches and the two new planning documents. Sizes are Git blob bytes. Use `git ls-tree -r -l 2161e1e` to reproduce it.

<details>
<summary>All 437 tracked files</summary>

| Path | Bytes |
|---|---:|
| `.gitignore` | 300 |
| `Play-Valhalla.cmd` | 1,365 |
| `README.md` | 13,566 |
| `VALIDATION.md` | 17,225 |
| `addons/godot_mcp/.gitkeep` | 0 |
| `addons/terrain_3d/.gitkeep` | 0 |
| `addons/terrain_3d/LICENSE.txt` | 1,110 |
| `addons/terrain_3d/README.md` | 3,867 |
| `addons/terrain_3d/bin/libterrain.android.debug.arm32.so` | 3,538,968 |
| `addons/terrain_3d/bin/libterrain.android.debug.arm64.so` | 3,572,392 |
| `addons/terrain_3d/bin/libterrain.android.release.arm32.so` | 2,694,172 |
| `addons/terrain_3d/bin/libterrain.android.release.arm64.so` | 2,887,472 |
| `addons/terrain_3d/bin/libterrain.ios.debug.universal.dylib` | 1,701,232 |
| `addons/terrain_3d/bin/libterrain.ios.release.universal.dylib` | 1,289,896 |
| `addons/terrain_3d/bin/libterrain.linux.debug.x86_64.so` | 3,876,864 |
| `addons/terrain_3d/bin/libterrain.linux.release.x86_64.so` | 3,251,016 |
| `addons/terrain_3d/bin/libterrain.macos.debug.framework/libterrain.macos.debug` | 3,502,632 |
| `addons/terrain_3d/bin/libterrain.macos.release.framework/libterrain.macos.release` | 2,628,984 |
| `addons/terrain_3d/bin/libterrain.web.debug.wasm32.wasm` | 2,451,325 |
| `addons/terrain_3d/bin/libterrain.web.release.wasm32.wasm` | 2,047,823 |
| `addons/terrain_3d/bin/libterrain.windows.debug.x86_64.dll` | 4,220,416 |
| `addons/terrain_3d/bin/libterrain.windows.release.x86_64.dll` | 3,549,184 |
| `addons/terrain_3d/brushes/.gdignore` | 0 |
| `addons/terrain_3d/brushes/acrylic1.exr` | 12,881 |
| `addons/terrain_3d/brushes/circle0.exr` | 214,156 |
| `addons/terrain_3d/brushes/circle1.exr` | 11,022 |
| `addons/terrain_3d/brushes/circle2.exr` | 17,380 |
| `addons/terrain_3d/brushes/circle3.exr` | 10,895 |
| `addons/terrain_3d/brushes/circle4.exr` | 8,906 |
| `addons/terrain_3d/brushes/hill1.exr` | 198,208 |
| `addons/terrain_3d/brushes/hill2.exr` | 266,517 |
| `addons/terrain_3d/brushes/mountain1.exr` | 266,517 |
| `addons/terrain_3d/brushes/mountain2.exr` | 266,517 |
| `addons/terrain_3d/brushes/mountain3.exr` | 266,517 |
| `addons/terrain_3d/brushes/mountain4.exr` | 181,277 |
| `addons/terrain_3d/brushes/peak1.exr` | 25,254 |
| `addons/terrain_3d/brushes/peak2.exr` | 280,242 |
| `addons/terrain_3d/brushes/peak3.exr` | 290,239 |
| `addons/terrain_3d/brushes/ring1.exr` | 82,316 |
| `addons/terrain_3d/brushes/smoke.exr` | 10,348 |
| `addons/terrain_3d/brushes/square1.exr` | 2,321 |
| `addons/terrain_3d/brushes/square2.exr` | 2,973 |
| `addons/terrain_3d/brushes/square3.exr` | 4,264 |
| `addons/terrain_3d/brushes/square4.exr` | 7,498 |
| `addons/terrain_3d/brushes/square5.exr` | 11,564 |
| `addons/terrain_3d/brushes/stones.exr` | 1,581,369 |
| `addons/terrain_3d/brushes/terrain1.exr` | 303,941 |
| `addons/terrain_3d/brushes/terrain2.exr` | 339,271 |
| `addons/terrain_3d/brushes/terrain3.exr` | 314,338 |
| `addons/terrain_3d/brushes/terrain4.exr` | 341,265 |
| `addons/terrain_3d/brushes/terrain5.exr` | 302,296 |
| `addons/terrain_3d/brushes/terrain6.exr` | 236,240 |
| `addons/terrain_3d/brushes/texture1.exr` | 17,201 |
| `addons/terrain_3d/brushes/texture2.exr` | 872,793 |
| `addons/terrain_3d/brushes/texture3.exr` | 1,581,369 |
| `addons/terrain_3d/brushes/texture4.exr` | 1,581,369 |
| `addons/terrain_3d/brushes/texture5.exr` | 1,581,369 |
| `addons/terrain_3d/brushes/vegetation1.exr` | 12,597 |
| `addons/terrain_3d/extras/3rd_party/import_sgt.gd` | 1,832 |
| `addons/terrain_3d/extras/3rd_party/import_sgt.gd.uid` | 20 |
| `addons/terrain_3d/extras/3rd_party/project_on_terrain3d.gd` | 4,857 |
| `addons/terrain_3d/extras/3rd_party/project_on_terrain3d.gd.uid` | 19 |
| `addons/terrain_3d/extras/particle_example/Terrain3DParticles.tscn` | 1,004 |
| `addons/terrain_3d/extras/particle_example/grass.gdshader` | 2,455 |
| `addons/terrain_3d/extras/particle_example/grass.gdshader.uid` | 20 |
| `addons/terrain_3d/extras/particle_example/grass_material.tres` | 334 |
| `addons/terrain_3d/extras/particle_example/particles.gdshader` | 10,280 |
| `addons/terrain_3d/extras/particle_example/particles.gdshader.uid` | 20 |
| `addons/terrain_3d/extras/particle_example/process_material.tres` | 11,210 |
| `addons/terrain_3d/extras/particle_example/terrain_3D_particles.gd` | 7,966 |
| `addons/terrain_3d/extras/particle_example/terrain_3D_particles.gd.uid` | 20 |
| `addons/terrain_3d/extras/shaders/hex_grid.gdshaderinc` | 2,139 |
| `addons/terrain_3d/extras/shaders/hex_grid.gdshaderinc.uid` | 19 |
| `addons/terrain_3d/extras/shaders/lightweight.gdshader` | 15,416 |
| `addons/terrain_3d/extras/shaders/lightweight.gdshader.uid` | 20 |
| `addons/terrain_3d/extras/shaders/minimum.gdshader` | 8,856 |
| `addons/terrain_3d/extras/shaders/minimum.gdshader.uid` | 19 |
| `addons/terrain_3d/icons/autoshader.svg` | 6,187 |
| `addons/terrain_3d/icons/autoshader.svg.import` | 912 |
| `addons/terrain_3d/icons/color_paint.svg` | 5,914 |
| `addons/terrain_3d/icons/color_paint.svg.import` | 914 |
| `addons/terrain_3d/icons/height_add.svg` | 3,210 |
| `addons/terrain_3d/icons/height_add.svg.import` | 912 |
| `addons/terrain_3d/icons/height_div.svg` | 6,477 |
| `addons/terrain_3d/icons/height_div.svg.import` | 912 |
| `addons/terrain_3d/icons/height_flat.svg` | 3,228 |
| `addons/terrain_3d/icons/height_flat.svg.import` | 915 |
| `addons/terrain_3d/icons/height_mul.svg` | 6,628 |
| `addons/terrain_3d/icons/height_mul.svg.import` | 912 |
| `addons/terrain_3d/icons/height_slope.svg` | 3,204 |
| `addons/terrain_3d/icons/height_slope.svg.import` | 917 |
| `addons/terrain_3d/icons/height_smooth.svg` | 1,716 |
| `addons/terrain_3d/icons/height_smooth.svg.import` | 921 |
| `addons/terrain_3d/icons/height_sub.svg` | 3,242 |
| `addons/terrain_3d/icons/height_sub.svg.import` | 911 |
| `addons/terrain_3d/icons/holes.svg` | 1,105 |
| `addons/terrain_3d/icons/holes.svg.import` | 897 |
| `addons/terrain_3d/icons/layers.svg` | 3,639 |
| `addons/terrain_3d/icons/layers.svg.import` | 900 |
| `addons/terrain_3d/icons/multimesh.svg` | 1,785 |
| `addons/terrain_3d/icons/multimesh.svg.import` | 909 |
| `addons/terrain_3d/icons/navigation.svg` | 3,003 |
| `addons/terrain_3d/icons/navigation.svg.import` | 911 |
| `addons/terrain_3d/icons/picker_checked.svg` | 1,580 |
| `addons/terrain_3d/icons/picker_checked.svg.import` | 924 |
| `addons/terrain_3d/icons/region_add.svg` | 3,637 |
| `addons/terrain_3d/icons/region_add.svg.import` | 912 |
| `addons/terrain_3d/icons/region_remove.svg` | 3,704 |
| `addons/terrain_3d/icons/region_remove.svg.import` | 921 |
| `addons/terrain_3d/icons/terrain3d.svg` | 4,860 |
| `addons/terrain_3d/icons/terrain3d.svg.import` | 909 |
| `addons/terrain_3d/icons/texture_paint.svg` | 5,559 |
| `addons/terrain_3d/icons/texture_paint.svg.import` | 921 |
| `addons/terrain_3d/icons/texture_spray.svg` | 5,832 |
| `addons/terrain_3d/icons/texture_spray.svg.import` | 920 |
| `addons/terrain_3d/icons/wetness.svg` | 4,666 |
| `addons/terrain_3d/icons/wetness.svg.import` | 903 |
| `addons/terrain_3d/menu/bake_lod_dialog.gd` | 789 |
| `addons/terrain_3d/menu/bake_lod_dialog.gd.uid` | 20 |
| `addons/terrain_3d/menu/bake_lod_dialog.tscn` | 1,345 |
| `addons/terrain_3d/menu/baker.gd` | 15,975 |
| `addons/terrain_3d/menu/baker.gd.uid` | 19 |
| `addons/terrain_3d/menu/channel_packer.gd` | 18,460 |
| `addons/terrain_3d/menu/channel_packer.gd.uid` | 20 |
| `addons/terrain_3d/menu/channel_packer.tscn` | 23,513 |
| `addons/terrain_3d/menu/channel_packer_dragdrop.gd` | 508 |
| `addons/terrain_3d/menu/channel_packer_dragdrop.gd.uid` | 20 |
| `addons/terrain_3d/menu/channel_packer_import_template.txt` | 612 |
| `addons/terrain_3d/menu/directory_setup.gd` | 2,736 |
| `addons/terrain_3d/menu/directory_setup.gd.uid` | 19 |
| `addons/terrain_3d/menu/directory_setup.tscn` | 1,678 |
| `addons/terrain_3d/menu/terrain_menu.gd` | 3,230 |
| `addons/terrain_3d/menu/terrain_menu.gd.uid` | 19 |
| `addons/terrain_3d/plugin.cfg` | 185 |
| `addons/terrain_3d/src/asset_dock.gd` | 28,846 |
| `addons/terrain_3d/src/asset_dock.gd.uid` | 20 |
| `addons/terrain_3d/src/asset_dock.tscn` | 2,316 |
| `addons/terrain_3d/src/asset_dock_45.gd` | 27,999 |
| `addons/terrain_3d/src/asset_dock_45.gd.uid` | 20 |
| `addons/terrain_3d/src/asset_dock_45.tscn` | 2,445 |
| `addons/terrain_3d/src/double_slider.gd` | 4,363 |
| `addons/terrain_3d/src/double_slider.gd.uid` | 19 |
| `addons/terrain_3d/src/editor_plugin.gd` | 15,949 |
| `addons/terrain_3d/src/editor_plugin.gd.uid` | 20 |
| `addons/terrain_3d/src/gradient_operation_builder.gd` | 1,518 |
| `addons/terrain_3d/src/gradient_operation_builder.gd.uid` | 20 |
| `addons/terrain_3d/src/multi_picker.gd` | 1,942 |
| `addons/terrain_3d/src/multi_picker.gd.uid` | 20 |
| `addons/terrain_3d/src/operation_builder.gd` | 528 |
| `addons/terrain_3d/src/operation_builder.gd.uid` | 20 |
| `addons/terrain_3d/src/region_gizmo.gd` | 2,249 |
| `addons/terrain_3d/src/region_gizmo.gd.uid` | 20 |
| `addons/terrain_3d/src/tool_settings.gd` | 27,173 |
| `addons/terrain_3d/src/tool_settings.gd.uid` | 20 |
| `addons/terrain_3d/src/toolbar.gd` | 6,904 |
| `addons/terrain_3d/src/toolbar.gd.uid` | 20 |
| `addons/terrain_3d/src/ui.gd` | 21,451 |
| `addons/terrain_3d/src/ui.gd.uid` | 20 |
| `addons/terrain_3d/terrain.gdextension` | 1,501 |
| `addons/terrain_3d/terrain.gdextension.uid` | 20 |
| `addons/terrain_3d/tools/importer.gd` | 3,730 |
| `addons/terrain_3d/tools/importer.gd.uid` | 20 |
| `addons/terrain_3d/tools/importer.tscn` | 1,970 |
| `addons/terrain_3d/tools/region_mover.gd` | 1,787 |
| `addons/terrain_3d/tools/region_mover.gd.uid` | 20 |
| `addons/terrain_3d/utils/terrain_3d_objects.gd` | 6,725 |
| `addons/terrain_3d/utils/terrain_3d_objects.gd.uid` | 20 |
| `addons/terrain_3d/utils/transform_changed_notifier.gd` | 363 |
| `addons/terrain_3d/utils/transform_changed_notifier.gd.uid` | 20 |
| `assets/audio/stems/.gitkeep` | 0 |
| `assets/models/.gitkeep` | 0 |
| `assets/models/Suit.gltf` | 3,315,342 |
| `assets/models/Suit.gltf.import` | 934 |
| `assets/models/Textures/colormap.png` | 1,716 |
| `assets/models/Textures/colormap.png.import` | 831 |
| `assets/models/alien_drone.gltf` | 284,368 |
| `assets/models/alien_drone.gltf.import` | 954 |
| `assets/models/alien_drone_Atlas.png` | 626 |
| `assets/models/alien_drone_Atlas.png.import` | 916 |
| `assets/models/alien_mech.gltf` | 5,152,038 |
| `assets/models/alien_mech.gltf.import` | 952 |
| `assets/models/alien_mech_George_Texture.png` | 2,295,756 |
| `assets/models/alien_mech_George_Texture.png.import` | 940 |
| `assets/models/alien_trooper.gltf` | 1,213,599 |
| `assets/models/alien_trooper.gltf.import` | 961 |
| `assets/models/alien_trooper_Atlas.png` | 3,128 |
| `assets/models/alien_trooper_Atlas.png.import` | 922 |
| `assets/models/car.glb` | 195,356 |
| `assets/models/car.glb.import` | 928 |
| `assets/models/custom_mjolnir.glb` | 4,597,472 |
| `assets/models/custom_mjolnir.glb.import` | 961 |
| `assets/models/custom_mjolnir_custom_mjolnir_Albedo.png` | 1,362,897 |
| `assets/models/custom_mjolnir_custom_mjolnir_Albedo.png.import` | 973 |
| `assets/models/custom_mjolnir_custom_mjolnir_Emission.png` | 107,508 |
| `assets/models/custom_mjolnir_custom_mjolnir_Emission.png.import` | 978 |
| `assets/models/custom_mjolnir_custom_mjolnir_Normal.png` | 1,630,211 |
| `assets/models/custom_mjolnir_custom_mjolnir_Normal.png.import` | 1,033 |
| `assets/models/custom_mjolnir_custom_mjolnir_ORM.png` | 1,158,032 |
| `assets/models/custom_mjolnir_custom_mjolnir_ORM.png.import` | 964 |
| `assets/models/custom_stormbreaker.glb` | 4,639,780 |
| `assets/models/custom_stormbreaker.glb.import` | 976 |
| `assets/models/custom_stormbreaker_custom_stormbreaker_Albedo.png` | 1,312,571 |
| `assets/models/custom_stormbreaker_custom_stormbreaker_Albedo.png.import` | 1,002 |
| `assets/models/custom_stormbreaker_custom_stormbreaker_Emission.png` | 58,097 |
| `assets/models/custom_stormbreaker_custom_stormbreaker_Emission.png.import` | 1,009 |
| `assets/models/custom_stormbreaker_custom_stormbreaker_Normal.png` | 1,609,152 |
| `assets/models/custom_stormbreaker_custom_stormbreaker_Normal.png.import` | 1,073 |
| `assets/models/custom_stormbreaker_custom_stormbreaker_ORM.png` | 1,170,674 |
| `assets/models/custom_stormbreaker_custom_stormbreaker_ORM.png.import` | 993 |
| `assets/models/hero.gltf` | 3,790,158 |
| `assets/models/hero.gltf.import` | 934 |
| `assets/models/sakaaran_shield.glb` | 4,813,328 |
| `assets/models/sakaaran_shield.glb.import` | 964 |
| `assets/models/sakaaran_shield_sakaaran_shield_Albedo.png` | 1,430,949 |
| `assets/models/sakaaran_shield_sakaaran_shield_Albedo.png.import` | 979 |
| `assets/models/sakaaran_shield_sakaaran_shield_Normal.png` | 1,671,714 |
| `assets/models/sakaaran_shield_sakaaran_shield_Normal.png.import` | 1,041 |
| `assets/models/sakaaran_shield_sakaaran_shield_ORM.png` | 1,150,078 |
| `assets/models/sakaaran_shield_sakaaran_shield_ORM.png.import` | 970 |
| `assets/textures/imported/.gitkeep` | 0 |
| `assets/textures/imported/1b91a54ec96ea903b29d504382e6fbe3ebd07da45957f7baf48a8603efefa0f6_1024x1024.ctex` | 1,398,180 |
| `assets/textures/imported/1b91a54ec96ea903b29d504382e6fbe3ebd07da45957f7baf48a8603efefa0f6_1024x1024.ctex.res` | 404 |
| `assets/textures/imported/1b91a54ec96ea903b29d504382e6fbe3ebd07da45957f7baf48a8603efefa0f6_1024x1024.ctex.uid` | 20 |
| `assets/textures/imported/250064edf0642190b0b665448f41174af4a053256c2c8e21d44e5a51abc40d96_32x32.ctex` | 1,444 |
| `assets/textures/imported/250064edf0642190b0b665448f41174af4a053256c2c8e21d44e5a51abc40d96_32x32.ctex.res` | 400 |
| `assets/textures/imported/250064edf0642190b0b665448f41174af4a053256c2c8e21d44e5a51abc40d96_32x32.ctex.uid` | 20 |
| `assets/textures/imported/280c880eacd46ee6718b0fd0c08cb116f71f2ddabe2c7c17f9063237ab7250d1_1024x1024.ctex` | 1,398,180 |
| `assets/textures/imported/280c880eacd46ee6718b0fd0c08cb116f71f2ddabe2c7c17f9063237ab7250d1_1024x1024.ctex.res` | 404 |
| `assets/textures/imported/280c880eacd46ee6718b0fd0c08cb116f71f2ddabe2c7c17f9063237ab7250d1_1024x1024.ctex.uid` | 20 |
| `assets/textures/imported/39934b27ca592b846a66e8b2f07a7f15d62436e488a8924d2d579bb5befbbf7a_1024x1024.ctex` | 1,398,180 |
| `assets/textures/imported/39934b27ca592b846a66e8b2f07a7f15d62436e488a8924d2d579bb5befbbf7a_1024x1024.ctex.res` | 404 |
| `assets/textures/imported/39934b27ca592b846a66e8b2f07a7f15d62436e488a8924d2d579bb5befbbf7a_1024x1024.ctex.uid` | 19 |
| `assets/textures/imported/41e885392ed366c425ddafab103f859a377bd35564f7c364155ec2d27ddc54de_1024x1024.ctex` | 1,398,180 |
| `assets/textures/imported/41e885392ed366c425ddafab103f859a377bd35564f7c364155ec2d27ddc54de_1024x1024.ctex.res` | 404 |
| `assets/textures/imported/41e885392ed366c425ddafab103f859a377bd35564f7c364155ec2d27ddc54de_1024x1024.ctex.uid` | 19 |
| `assets/textures/imported/42b31e22a7850698bc58df56a4f587ca78b383e0f80a18c3cda77182c021a099_128x128.ctex` | 21,924 |
| `assets/textures/imported/42b31e22a7850698bc58df56a4f587ca78b383e0f80a18c3cda77182c021a099_128x128.ctex.res` | 402 |
| `assets/textures/imported/42b31e22a7850698bc58df56a4f587ca78b383e0f80a18c3cda77182c021a099_128x128.ctex.uid` | 20 |
| `assets/textures/imported/6cb3815af9af20833754c5380efefa4e0dd62cafec21a1b94c2bbc90d83898e0_1024x1024.ctex` | 1,398,180 |
| `assets/textures/imported/6cb3815af9af20833754c5380efefa4e0dd62cafec21a1b94c2bbc90d83898e0_1024x1024.ctex.res` | 404 |
| `assets/textures/imported/6cb3815af9af20833754c5380efefa4e0dd62cafec21a1b94c2bbc90d83898e0_1024x1024.ctex.uid` | 18 |
| `assets/textures/imported/716cfc16e7158cff56aee525c56a60ab681694a45b60f8e3b14e2499053bcb5b_128x128.ctex` | 21,924 |
| `assets/textures/imported/716cfc16e7158cff56aee525c56a60ab681694a45b60f8e3b14e2499053bcb5b_128x128.ctex.res` | 402 |
| `assets/textures/imported/716cfc16e7158cff56aee525c56a60ab681694a45b60f8e3b14e2499053bcb5b_128x128.ctex.uid` | 20 |
| `assets/textures/imported/724590a3ed0449dba2d8dcc8887e3edbec0ac3f31842750928a37cbbee3c59cf_1024x1024.ctex` | 1,398,180 |
| `assets/textures/imported/724590a3ed0449dba2d8dcc8887e3edbec0ac3f31842750928a37cbbee3c59cf_1024x1024.ctex.res` | 404 |
| `assets/textures/imported/724590a3ed0449dba2d8dcc8887e3edbec0ac3f31842750928a37cbbee3c59cf_1024x1024.ctex.uid` | 20 |
| `assets/textures/imported/7c246d50af4b7d2fb6f4f314954ac621a4037ad3bfbffd9a6bf548a3b6bc578e_1024x1024.ctex` | 1,398,180 |
| `assets/textures/imported/7c246d50af4b7d2fb6f4f314954ac621a4037ad3bfbffd9a6bf548a3b6bc578e_1024x1024.ctex.res` | 404 |
| `assets/textures/imported/7c246d50af4b7d2fb6f4f314954ac621a4037ad3bfbffd9a6bf548a3b6bc578e_1024x1024.ctex.uid` | 20 |
| `assets/textures/imported/9cf7ecdfaf06824f6257738e55d0cb2c646b7afd67984727f4624e725fa72a4e_1024x1024.ctex` | 1,398,180 |
| `assets/textures/imported/9cf7ecdfaf06824f6257738e55d0cb2c646b7afd67984727f4624e725fa72a4e_1024x1024.ctex.res` | 404 |
| `assets/textures/imported/9cf7ecdfaf06824f6257738e55d0cb2c646b7afd67984727f4624e725fa72a4e_1024x1024.ctex.uid` | 20 |
| `assets/textures/imported/9fb3bcbd4b9aaca4fb16597b5591021f4c65ee60e167389716fd8ba5c05da544_1024x1024.ctex` | 1,398,180 |
| `assets/textures/imported/9fb3bcbd4b9aaca4fb16597b5591021f4c65ee60e167389716fd8ba5c05da544_1024x1024.ctex.res` | 404 |
| `assets/textures/imported/9fb3bcbd4b9aaca4fb16597b5591021f4c65ee60e167389716fd8ba5c05da544_1024x1024.ctex.uid` | 20 |
| `assets/textures/imported/bcb98c25bb992234776b3638a3da8a45f287f179ae499c2141d4026a373690b2_1024x1024.ctex` | 1,398,180 |
| `assets/textures/imported/bcb98c25bb992234776b3638a3da8a45f287f179ae499c2141d4026a373690b2_1024x1024.ctex.res` | 404 |
| `assets/textures/imported/bcb98c25bb992234776b3638a3da8a45f287f179ae499c2141d4026a373690b2_1024x1024.ctex.uid` | 20 |
| `assets/textures/imported/bcd6de8e97b4ecb9b06ceb261acc7c5656dda81a03c6347f53514794c8aa7702_512x512.ctex` | 349,604 |
| `assets/textures/imported/bcd6de8e97b4ecb9b06ceb261acc7c5656dda81a03c6347f53514794c8aa7702_512x512.ctex.res` | 402 |
| `assets/textures/imported/bcd6de8e97b4ecb9b06ceb261acc7c5656dda81a03c6347f53514794c8aa7702_512x512.ctex.uid` | 19 |
| `assets/textures/imported/e6861544d22d694cd6b4165452ca3abcc34edc4b3d89d367317f4f8844b4b42b_1024x1024.ctex` | 1,398,180 |
| `assets/textures/imported/e6861544d22d694cd6b4165452ca3abcc34edc4b3d89d367317f4f8844b4b42b_1024x1024.ctex.res` | 404 |
| `assets/textures/imported/e6861544d22d694cd6b4165452ca3abcc34edc4b3d89d367317f4f8844b4b42b_1024x1024.ctex.uid` | 20 |
| `assets/textures/imported/ef410aaa2bdbe308b03a34729c1a918085cebc71fc355c03c8944e82afed8095_1024x1024.ctex` | 1,398,180 |
| `assets/textures/imported/ef410aaa2bdbe308b03a34729c1a918085cebc71fc355c03c8944e82afed8095_1024x1024.ctex.res` | 404 |
| `assets/textures/imported/ef410aaa2bdbe308b03a34729c1a918085cebc71fc355c03c8944e82afed8095_1024x1024.ctex.uid` | 20 |
| `assets/textures/imported/f7cba68729758d162fe2fc7b750342776587d1c414c900af7bbebe3be14985a3_128x128.ctex` | 21,924 |
| `assets/textures/imported/f7cba68729758d162fe2fc7b750342776587d1c414c900af7bbebe3be14985a3_128x128.ctex.res` | 402 |
| `assets/textures/imported/f7cba68729758d162fe2fc7b750342776587d1c414c900af7bbebe3be14985a3_128x128.ctex.uid` | 19 |
| `assets/textures/trim_sheets/.gitkeep` | 0 |
| `audio/storm_audio_director.gd` | 4,775 |
| `audio/storm_audio_director.gd.uid` | 20 |
| `build/.gdignore` | 1 |
| `core/asset_actor.gd` | 11,041 |
| `core/asset_actor.gd.uid` | 20 |
| `core/asset_library.gd` | 5,085 |
| `core/asset_library.gd.uid` | 20 |
| `core/audio_director.gd` | 2,030 |
| `core/audio_director.gd.uid` | 20 |
| `core/combat_effects.gd` | 11,551 |
| `core/combat_effects.gd.uid` | 19 |
| `core/event_bus.gd` | 610 |
| `core/event_bus.gd.uid` | 20 |
| `core/mission.gd` | 7,568 |
| `core/mission.gd.uid` | 19 |
| `core/mission.tscn` | 364 |
| `core/pbr_import.gd` | 3,207 |
| `core/pbr_import.gd.uid` | 20 |
| `core/procedural_geometry.gd` | 4,138 |
| `core/procedural_geometry.gd.uid` | 19 |
| `core/settings_manager.gd` | 2,806 |
| `core/settings_manager.gd.uid` | 20 |
| `core/storm_manager.gd` | 2,301 |
| `core/storm_manager.gd.uid` | 20 |
| `default_bus_layout.tres` | 860 |
| `docs/validation/.gdignore` | 0 |
| `docs/validation/equipment-grips.png` | 2,597,710 |
| `docs/validation/equipment-studio.png` | 2,930,366 |
| `docs/validation/equipment-viewport.png` | 1,579,161 |
| `docs/validation/mount-AXE.png` | 1,404,296 |
| `docs/validation/mount-HAMMER.png` | 1,336,811 |
| `docs/validation/shield-viewport.png` | 1,629,376 |
| `docs/validation/shield-views.png` | 2,972,657 |
| `docs/validation/valhalla-gold-master.png` | 1,401,871 |
| `docs/validation/wet-street.png` | 1,442,893 |
| `enemies/alien_plasma.gd` | 1,185 |
| `enemies/alien_plasma.gd.uid` | 19 |
| `enemies/alien_squad_ai.gd` | 9,350 |
| `enemies/alien_squad_ai.gd.uid` | 19 |
| `enemies/impact_pose.gd` | 1,103 |
| `enemies/impact_pose.gd.uid` | 20 |
| `export_presets.cfg` | 1,006 |
| `player/bifrost_ultimate.gd` | 5,041 |
| `player/bifrost_ultimate.gd.uid` | 20 |
| `player/body_weight.gd` | 2,974 |
| `player/body_weight.gd.uid` | 20 |
| `player/hero_rig.gd` | 6,206 |
| `player/hero_rig.gd.uid` | 20 |
| `player/mjolnir_projectile.gd` | 6,050 |
| `player/mjolnir_projectile.gd.uid` | 20 |
| `player/player.tscn` | 590 |
| `player/player_controller.gd` | 10,791 |
| `player/player_controller.gd.uid` | 20 |
| `player/stormbreaker_axe.gd` | 5,848 |
| `player/stormbreaker_axe.gd.uid` | 20 |
| `player/weapon_geometry.gd` | 3,206 |
| `player/weapon_geometry.gd.uid` | 20 |
| `player/weapon_manager.gd` | 4,625 |
| `player/weapon_manager.gd.uid` | 20 |
| `project.godot` | 7,628 |
| `shaders/bifrost_beam.gdshader` | 694 |
| `shaders/bifrost_beam.gdshader.uid` | 20 |
| `shaders/brush.gdshaderinc` | 229 |
| `shaders/brush.gdshaderinc.uid` | 19 |
| `shaders/building_facade.gdshader` | 2,435 |
| `shaders/building_facade.gdshader.uid` | 20 |
| `shaders/coastal_water.gdshader` | 371 |
| `shaders/coastal_water.gdshader.uid` | 19 |
| `shaders/forged_metal.gdshader` | 1,116 |
| `shaders/forged_metal.gdshader.uid` | 20 |
| `shaders/impact_particle.gdshader` | 535 |
| `shaders/impact_particle.gdshader.uid` | 20 |
| `shaders/invader_armor.gdshader` | 1,176 |
| `shaders/invader_armor.gdshader.uid` | 20 |
| `shaders/lightning_arc.gdshader` | 690 |
| `shaders/lightning_arc.gdshader.uid` | 20 |
| `shaders/ocean_water.gdshader` | 912 |
| `shaders/ocean_water.gdshader.uid` | 20 |
| `shaders/rain_streak.gdshader` | 445 |
| `shaders/rain_streak.gdshader.uid` | 20 |
| `shaders/sea_mist.gdshader` | 261 |
| `shaders/sea_mist.gdshader.uid` | 20 |
| `shaders/shock_front.gdshader` | 538 |
| `shaders/shock_front.gdshader.uid` | 20 |
| `shaders/speed_lines.gdshader` | 439 |
| `shaders/speed_lines.gdshader.uid` | 20 |
| `shaders/storm_lens.gdshader` | 600 |
| `shaders/storm_lens.gdshader.uid` | 20 |
| `shaders/storm_sky.gdshader` | 1,635 |
| `shaders/storm_sky.gdshader.uid` | 20 |
| `shaders/wet_asphalt.gdshader` | 2,293 |
| `shaders/wet_asphalt.gdshader.uid` | 20 |
| `shaders/wet_surface.gdshader` | 1,810 |
| `shaders/wet_surface.gdshader.uid` | 19 |
| `tests/asset_check.gd` | 1,400 |
| `tests/asset_check.gd.uid` | 19 |
| `tests/asset_check.tscn` | 164 |
| `tests/asset_fixture.gd` | 1,952 |
| `tests/asset_fixture.gd.uid` | 19 |
| `tests/asset_fixture.tscn` | 166 |
| `tests/equipment_smoke.gd` | 3,616 |
| `tests/equipment_smoke.gd.uid` | 20 |
| `tests/equipment_smoke.tscn` | 176 |
| `tests/gold_master_smoke.gd` | 16,618 |
| `tests/gold_master_smoke.gd.uid` | 20 |
| `tests/gold_master_smoke.tscn` | 196 |
| `tests/imported_models_smoke.gd` | 5,067 |
| `tests/imported_models_smoke.gd.uid` | 19 |
| `tests/imported_models_smoke.tscn` | 185 |
| `tests/phase4_showcase_smoke.gd` | 5,912 |
| `tests/phase4_showcase_smoke.gd.uid` | 20 |
| `tests/phase4_showcase_smoke.tscn` | 187 |
| `tests/prototype_smoke.gd` | 6,719 |
| `tests/prototype_smoke.gd.uid` | 20 |
| `tests/prototype_smoke.tscn` | 173 |
| `tests/wet_street_smoke.gd` | 1,638 |
| `tests/wet_street_smoke.gd.uid` | 20 |
| `tests/wet_street_smoke.tscn` | 176 |
| `tools/bake_coast.gd` | 989 |
| `tools/bake_coast.gd.uid` | 19 |
| `tools/bake_coast.tscn` | 162 |
| `tools/forge_equipment.py` | 22,775 |
| `tools/preview_equipment.py` | 5,180 |
| `tools/rebuild_car_palette.gd` | 759 |
| `tools/rebuild_car_palette.gd.uid` | 20 |
| `ui/combat_hud.gd` | 3,113 |
| `ui/combat_hud.gd.uid` | 20 |
| `ui/floating_combat_text.gd` | 2,405 |
| `ui/floating_combat_text.gd.uid` | 19 |
| `ui/main_menu.gd` | 999 |
| `ui/main_menu.gd.uid` | 20 |
| `ui/menu_overlay.gd` | 7,948 |
| `ui/menu_overlay.gd.uid` | 20 |
| `ui/pause_menu.gd` | 1,411 |
| `ui/pause_menu.gd.uid` | 20 |
| `ui/prototype_hud.gd` | 4,903 |
| `ui/prototype_hud.gd.uid` | 20 |
| `world/city_detail.gd` | 4,392 |
| `world/city_detail.gd.uid` | 20 |
| `world/coastal_arena.gd` | 8,409 |
| `world/coastal_arena.gd.uid` | 20 |
| `world/coastal_arena.tscn` | 2,160 |
| `world/coastal_landscape.gd` | 3,529 |
| `world/coastal_landscape.gd.uid` | 20 |
| `world/destructible_prop.gd` | 2,245 |
| `world/destructible_prop.gd.uid` | 20 |
| `world/overpass_pillar.gd` | 1,568 |
| `world/overpass_pillar.gd.uid` | 20 |
| `world/relay_beacon.gd` | 1,729 |
| `world/relay_beacon.gd.uid` | 20 |
| `world/siege_spawner.gd` | 2,086 |
| `world/siege_spawner.gd.uid` | 20 |
| `world/street_detail_populator.gd` | 8,470 |
| `world/street_detail_populator.gd.uid` | 20 |
| `world/terrain_data/coast_0_albedo.res` | 87,863 |
| `world/terrain_data/coast_0_normal.res` | 87,863 |
| `world/terrain_data/coast_1_albedo.res` | 87,863 |
| `world/terrain_data/coast_1_normal.res` | 87,863 |
| `world/terrain_data/coast_2_albedo.res` | 87,863 |
| `world/terrain_data/coast_2_normal.res` | 87,863 |
| `world/terrain_data/coastal_assets.res` | 4,503 |
| `world/terrain_data/terrain3d-01-01.res` | 117,941 |
| `world/terrain_data/terrain3d-01_00.res` | 220,623 |
| `world/terrain_data/terrain3d_00-01.res` | 126,214 |
| `world/terrain_data/terrain3d_00_00.res` | 223,653 |

</details>

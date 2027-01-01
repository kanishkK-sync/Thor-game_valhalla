# Project Valhalla · Operation 07 · Cinematic Metropolis

**[Project progress report](docs/PROJECT_PROGRESS.md)** · [Windows prerelease](https://github.com/kanishkK-sync/Thor-game_valhalla/releases/download/breakwater-op07/Valhalla-Operation07-Win64.zip) · [Offline gallery](https://github.com/kanishkK-sync/Thor-game_valhalla/releases/download/breakwater-op07/Valhalla-Operation07-Gallery.zip) · [Release notes and checksums](https://github.com/kanishkK-sync/Thor-game_valhalla/releases/tag/breakwater-op07)

[Play and compare](docs/OPERATION_07.md) · [Verification](docs/TEST_REPORT.md) · [Performance](docs/PERFORMANCE_REPORT.md) · [Handover](docs/NEXT_SESSION_HANDOVER.md)

Run **Play-Valhalla.cmd** from the Windows workspace and choose **Explore**. Use **H** to locate the outer districts. The [local gallery](docs/validation/operation07/index.html) compares 33 views and four silent replays. For the downloadable build, extract the entire ZIP and run `Breakwater/Valhalla.exe`. The 10-minute soak passed traversal. Frame pacing remains open. Earlier milestones follow.

# Project Valhalla · Operation 06 · Living Metropolis

[Play and compare](docs/OPERATION_06.md) · [Windows verification](docs/TEST_REPORT.md) · [Performance](docs/PERFORMANCE_REPORT.md) · [Developer handover](docs/NEXT_SESSION_HANDOVER.md)

Run **Play-Valhalla.cmd** from the configured Windows workspace and choose **Explore**. Try strafing and reversing on Central Quay, then use **H** to locate the two neighboring districts. At street level, stand by a crossing and step away to watch traffic resume. [Open the gallery locally](docs/validation/operation06/index.html) to compare 17 views and three motion recordings. The portable build is in `build/Valhalla-Operation06-Win64.zip` on the build machine. Earlier milestones follow.

# Project Valhalla · Operation 05 · Unbound

[Play and compare](docs/OPERATION_05.md) · [Windows results](docs/TEST_REPORT.md) · [Performance](docs/PERFORMANCE_REPORT.md) · [Developer handover](docs/NEXT_SESSION_HANDOVER.md)

Run **Play-Valhalla.cmd** from the configured Windows workspace and select **Explore**. The handover covers rebuilding from a clean checkout. Try a directional sprint on Central Quay, approach the new water towers and rooftop gardens, or step in front of traffic on the two street circuits. Open [the comparison viewer](docs/validation/operation05/index.html) locally to review matched captures and movement.

## Operation 04 · Three districts

[Open the route guide and screenshots](docs/OPERATION_04.md). Press **H** for bearings. From the starting street, head forward to the first intersection. Turn left for Ember Yards and the Timeworks clock, or right for Meridian Reach and the high gallery. Run `python -B tools/validate_breakwater.py --godot <console-editor-path> --districts` for both packaged routes.

# Project Valhalla · Breakwater

[Operation 03 · Gameplay comparison](docs/OPERATION_03.md) covers the revised Kestrel, daylight and Central Quay architecture. Open [the local comparison viewer](docs/validation/operation03/index.html) from a checkout to compare all 18 views with the previous lighting and current daylight.

[Operation 02 · Central Quay](docs/CENTRAL_QUAY.md) includes the new MARE facade, its rooftop and the revised Kestrel stride. From the start, head forward along the left sidewalk to the green canopy.

Native Windows exploration on Godot 4.4.1, Vulkan Forward+ and Jolt. The default scene is [Breakwater](core/breakwater.tscn). Choose **Explore** to enter the waterfront as Kestrel. The [current status](docs/PROJECT_STATUS.md), [reproduction guide](docs/NEXT_SESSION_HANDOVER.md), [asset rules](docs/ASSET_MANIFEST.md) and [measurements](docs/PERFORMANCE_REPORT.md) cover this development checkpoint.

Double-click **Play-Valhalla.cmd** to launch a verified local build in `build/Breakwater`. For source play set `VALHALLA_GODOT_EXE` to the full path of the 4.4.1 editor or open project.godot and press F5. Download the current Windows executable from the prerelease. Generated imports and caches stay local. To build from a clone use `python -B tools/validate_breakwater.py --godot <console-editor-path>` with matching Windows templates. Keep Valhalla.exe, the Terrain3D DLL and both license files together.

* Move with WASD and aim with the mouse. Jump with Space. Hold Shift in midair to fly along the camera direction, reaching 48 m/s.
* Release Shift and hold Space to brake into hover. Tap C or Ctrl to dive. Tap Space during descent to pull out. Look for amber corners on the lower roofs to the left of the central street.
* Escape pauses. Window mode, quality, view and sound settings persist. Returning to the title starts a fresh session on the next entry.

See [the Blender workflow](docs/BLENDER_PIPELINE.md) before regenerating the editable suit. Free flight has no story objectives. This bounded district is still in production.

## Earthfall harbor regression

The remaining controls and historical notes describe the separate internal [mission fixture](core/mission.tscn) and [coastal exploration fixture](core/exploration.tscn). Open the appropriate scene in the editor and press F6. Their older model imports are excluded from the Breakwater build.

### Harbor controls

| Input | Action |
| --- | --- |
| WASD / Shift | Move / sprint |
| Space | Jump, double jump, hold while falling to hover |
| Hold Shift in the air | Hammer flight along camera direction, up to 48 m/s |
| Hammer LMB | Throw at 68 m/s / curved recall |
| Hammer RMB + LMB | Aim and charge lightning throw |
| Axe LMB | Buffered three-hit cleave, lunge, third-hit shockwave |
| Axe RMB | Sustained lightning beam, consumes charge |
| Q / mouse wheel | Instant weapon swap |
| C / Ctrl airborne | Transition from flight or hover into dive slam |
| X / F | At full charge, trigger a five-strike Bifrost barrage around the aim point and nearby invaders |
| M | Mute or restore the Earthfall synth bus |
| R | Restart the mission from wave one |
| H / Escape | Toggle quick controls / pause or resume |

Throw assistance uses an 18-degree visible-target cone and velocity prediction within 60 metres. Recall samples alternate Bezier arcs against cover, pierces multiple enemies, and finishes with a real-time 40 ms hit-stop, directional camera kick, and sparks. Flight has banking, spring lag, 75–92° FOV, cape flutter, and screen-edge wind streaks. Enclosed geometry can still intersect a recall arc when every sampled route is blocked.

Shielded troopers block ordinary frontal attacks. Break shields with an axe heavy cleave or a recall approaching from behind. Interceptors lead the player's flight and fire faster plasma. Vehicles and containers transfer impact momentum to enemies. Corpses and fractured concrete collide with the world and let live actors pass.

## Harbor showcase

Follow crimson compass markers to two harbor rooftops and the eastern overpass plaza. Smash generators with a throw, cleave, dive or orbital strike. Each cyan pylon adds 25% of the base recharge rate of 2.5 percentage points per second. With all three liberated, passive regeneration reaches 4.375 points per second. Dive on the highway, launch a vehicle at a support, or strike it with Bifrost to fracture the pillar. The roadway stays traversable.

Complete all three waves, defeat the siege walker, and liberate all three relays to secure the harbor. The walker appears on wave three and has four gold armor segments and twelve crimson hull segments. Each segment represents 100 displayed HP. A defeat occurs when incoming plasma drains your health. Both debriefs show waves cleared, enemies defeated, relays liberated, peak consecutive hits, and active mission time.

## Terrain and street detail

[Terrain3D 1.0.2-stable](https://github.com/TokisanGames/Terrain3D/releases/tag/v1.0.2-stable) is installed and enabled with its official GDExtension binaries and MIT license. Package SHA-256: `a071850250ec5e596aa54da61c01d75768774eb379ee997584d426a45f4884a2`. This release supports Godot 4.4. The repository contains the addon, so no additional download is required.

The native terrain is a **512×512 m**, one-metre heightfield across four editable 256-pixel regions, with six clipmap LODs and a 64 m dynamic collision radius. It includes recessed shoreline, coastal cliffs, an impact crater, and a highway ramp. Three tiny procedural texture sets blend wet sand, basalt, and roadbed. Water uses animated waves, Fresnel response, sky/SSR reflections, and shoreline foam.

`world/terrain_data/` contains the saved terrain and texture resources. Select `CoastalLandscape/Terrain3D` in the arena to edit with the plugin. `tools/bake_coast.tscn` regenerates these resources from `CoastalLandscape.elevation()` and **overwrites terrain edits** when explicitly run.

The district contains multi-part buildings, roof trim, HVAC, antennas, harbor cranes and seawalls. `StreetDetailPopulator` places **332 props**, including **20 dynamic cars, trucks, and containers**, plus barriers, lamps, hydrants, traffic lights, water tanks, roof equipment, and rubble. Shared mesh/material batches use spatial cells for culling. MultiMesh reduces draw calls per mesh/material/pass, and dynamic instances follow separate Jolt bodies. Lamps are unshadowed and fade by distance.

## glTF / PBR pipeline

Place these filenames directly in `assets/models/`, import them in Godot, then restart the game:

| File | Replaces |
| --- | --- |
| `hero.gltf` / `hero.glb` | Player with skeletal weapon and cape attachments |
| `alien_trooper.gltf` / `.glb` | Shielded trooper visual |
| `alien_drone.gltf` / `.glb` | Aerial interceptor visual |
| `alien_mech.gltf` / `.glb` | Every-third-wave siege walker visual |
| `car.glb` | Car/truck visual |
| `container.glb` | Shipping container visual |

The supplied hero, trooper, drone, mech, and car are now selected automatically. `.gltf` takes precedence over `.glb` for a matching filename. Missing models use the procedural assemblies; the omitted container keeps its detailed instanced fallback. `Suit.gltf` is not selected by the registry. Supplied characters face +Z and are rotated to gameplay -Z, centered and scaled to their collision profiles (hero 1.9 m, trooper 2 m, drone 1.2 m, walker 5.2 m). Cars fit within the street vehicle envelope and receive matching box collision bounds. Mesh/material resources are shared; skeletons and animation libraries are independent per actor.

`AssetActor` binds the imported AnimationPlayer through an AnimationTree. Exact semantic names win over directional variants: Idle/Idle_Sword, Run/Walk, Jump/Fly/Fast_Flying, and Attack/Sword_Slash/Punch/Slash are recognized, with stagger and death clips. Attack windows survive locomotion updates; stagger and death interrupt them. The hero uses `Idle_Sword`, `Run`, `Walk`, and `Sword_Slash`. Its source has no Jump/Fly clips, so two lightweight skeletal poses provide airborne states. The trooper uses `Punch`; the drone uses `Flying_Idle` and `Fast_Flying`.

### Custom equipment

[EEVEE equipment preview](docs/validation/equipment-studio.png) · [Shield front, side and rear](docs/validation/shield-views.png) · [Godot hammer pose](docs/validation/mount-HAMMER.png) · [Godot axe pose](docs/validation/mount-AXE.png)

The shipped equipment uses `custom_mjolnir.glb`, `custom_stormbreaker.glb` and `sakaaran_shield.glb`. Author in metres with the grip at the origin and the haft along +Y. Keep the shield grip at the left wrist. Use 1K albedo, normal and roughness textures. The loader retains imported PBR materials and uses anisotropic filtering. Both the held and thrown hammer use the same preference. Without these files, the procedural hammer and axe remain equipped and the optional shield is omitted.

To rebuild from the project root with Blender 4.4.3, use the commands below. The first overwrites all three GLBs. The second reimports the exports and renders the studio views. Run the last command in a fresh Blender process for rendered viewport screenshots. The preview script quits that process after capture.

```powershell
blender --background --factory-startup --python-exit-code 2 --python tools/forge_equipment.py
blender --background --factory-startup --python-exit-code 2 --python tools/preview_equipment.py
blender --factory-startup --python-exit-code 2 --python tools/preview_equipment.py
```

The project imports embedded PNGs through the scene import defaults. Each asset has a single material with tangent-space normals and packed roughness (green) and metallic (blue). The two handheld props also have an emission atlas. After reimporting in Godot, run `tests/equipment_smoke.tscn` alongside `tests/imported_models_smoke.tscn` to verify the actual equipment paths, mount transforms, material maps, triangle budgets, swap visibility and thrown model.

Weapons mount to the hero's `Wrist.R` through BoneAttachment3D with imported-axis and scale compensation. The existing eight-segment cape is reparented to a `Chest` mount and continues its velocity/wind-driven animation. Alien materials retain atlas/normal detail under a shared dark gunmetal PBR shader with crimson emissive accents. A missing car dependency, `assets/models/Textures/colormap.png`, is supplied by a new 128×128 procedural paint/rubber/metal palette. It replaces the absent palette; it is not a recovered original texture.

The scene post-import script `core/pbr_import.gd` limits material textures to **1K**, creates mipmaps, compresses BPTC, and stores content-addressed Godot 4.4 CTEX resources in `assets/textures/imported/`. Keep each `.ctex` and its `.ctex.res` wrapper together in version control and exports. Source GLB PBR channels, mesh skins, and generated LODs are preserved. Existing imported GLBs need their Import Script set to `res://core/pbr_import.gd` and **Reimport**. Future first imports inherit the project defaults.

A synthetic skinned GLB previously validated skin preservation and 2048→1024 BC7 conversion. `tests/imported_models_smoke.tscn` now tests the supplied models, right-wrist/chest attachments, cape motion, semantic clips, enemy materials, cars, and container fallback. Godot 4.4.1's dummy renderer emitted a texture-storage diagnostic during first-time headless import of this textured GLB; normal Forward+ editor import and the imported-scene headless runtime check were clean. Use the regular editor for initial textured GLB imports.

## GPU budget

- Total target: **under 2.4 GB decimal**, including desktop applications. Measured GPU totals depend on other running applications. Re-profile after adding production assets.
- Standard textures and this automatic pipeline: **1024×1024 BPTC**. Share at most three environment trim sheets. The earlier 2K hero allowance is not used by this tighter pipeline.
- AgX tonemapping, TAA, 8× anisotropic filtering, 2048 directional and positional shadow maps, and preset-dependent SSAO, SSR, volumetric fog, MSAA and 3D scaling.
- Caps: 12 live enemies, 32 plasma bolts, 20 persistent physics props, 48 transient effects, 16 scorch decals, 1,000 rain particles. Corpses expire after 8 s, armor debris after 5 s, decals after 30 s.
- A 22.05 kHz synthesis worker feeds independent combat, ambience and score buses. Thunder voices are bounded and the Master bus applies a −1 dB peak limiter.

## Layout

| Path | Purpose |
| --- | --- |
| `addons/terrain_3d/` | Installed Terrain3D plugin, native binaries, license |
| `addons/godot_mcp/` | Reserved optional MCP tooling |
| `core/` | Events, storm, audio, effects, GLB/PBR pipeline |
| `player/` | Traversal, camera, procedural hero, weapons |
| `world/` | Arena, terrain data, instanced props, waves |
| `enemies/` | Squad roles, shields, interceptors, plasma |
| `shaders/`, `ui/` | Procedural surfaces, sky, VFX, HUD |
| `assets/models/`, `assets/textures/`, `assets/audio/` | Optional source assets and compressed imports |
| `tests/`, `tools/` | Gameplay smoke test, synthetic asset fixture, terrain baker |

## Validation

From PowerShell, replace `$godot` with the Godot 4.4.1 console executable path:

```powershell
& $godot --headless --path . --editor --import
& $godot --headless --path . --log-file ./tmp/headless.log res://tests/prototype_smoke.tscn
& $godot --path . --rendering-method forward_plus --rendering-driver vulkan --max-fps 60 --log-file ./tmp/forward.log res://tests/prototype_smoke.tscn
nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits
```

The smoke test exercises native terrain collision, prop counts, shield rules, multi-target recall, vehicle impulses, walker waves, flight/banking/dive, timed catch, axe finisher, maximum population, reset, and a coastline flyover. It samples Godot rendering allocations and saves screenshots under ignored `tmp/`. A headless renderer alone cannot validate GPU shader compilation or GPU memory. Final measurements and logs are recorded in `VALIDATION.md`.

To reproduce the optional asset fixture: run `tests/asset_fixture.tscn`, import the generated `pipeline_fixture.glb` in the Forward+ editor, then run `tests/asset_check.tscn`. These fixtures are diagnostic models and are not automatically selected by the gameplay loader.


Run the focused supplied-model check with `& $godot --path . --rendering-method forward_plus --rendering-driver vulkan --max-fps 60 --log-file ./tmp/models-forward.log res://tests/imported_models_smoke.tscn`.

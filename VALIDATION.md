# Gold Master validation — 17 December 2026

**88/88 original assertions and 38/38 Gold Master assertions passed.** The runtime suites used Godot 4.4.1 stable (49a5bc7b6), Vulkan Forward+, Jolt Physics, a 1920×1080 viewport, and a 60 FPS cap on the NVIDIA GeForce RTX 3050 Laptop GPU (4,096 MiB). All runtime checks exited successfully with zero logged errors or warnings.

| Runtime check | Result | Peak device VRAM | Samples |
| --- | ---: | ---: | ---: |
| [Imported models](tmp/gold-imported_models_smoke.log) | 25/25 | [1,581 MiB](tmp/gold-imported_models_smoke-gpu.csv) | 38 |
| [Equipment](tmp/gold-equipment_smoke.log) | 15/15 | [1,324 MiB](tmp/gold-equipment_smoke-gpu.csv) | 22 |
| [Prototype combat](tmp/gold-prototype_smoke.log) | 24/24 | [1,324 MiB](tmp/gold-prototype_smoke-gpu.csv) | 82 |
| [Phase 4 showcase](tmp/gold-phase4_showcase_smoke.log) | 24/24 | [774 MiB](tmp/gold-phase4_showcase_smoke-gpu.csv) | 31 |
| [Gold Master](tmp/gold-gold_master_smoke.log) | 38/38 | [959 MiB](tmp/gold-gold_master_smoke-gpu.csv) | 78 |
| [Synthetic asset fixture](tmp/gold-asset_check.log) | 7/7 | [232 MiB](tmp/gold-asset_check-gpu.csv) | 10 |
| [Wet-street showcase](tmp/gold-wet_street_smoke.log) | Landing decal verified | [1,322 MiB](tmp/gold-wet_street_smoke-gpu.csv) | 21 |

The highest whole-device sample was **1,581 MiB (1.66 GB)** against the 2.4 GB ceiling, a margin of about 708 MiB. Each CSV contains time-stamped NVIDIA device memory samples with a 150 ms delay between queries. Device totals include the desktop and driver, and sampling can miss short-lived peaks. Godot's separate Gold Master rendering counter peaked at **737,610,816 bytes**.

Ten consecutive restarts returned to **2,173 live nodes, 211 resources, zero orphan nodes and 310,025,344 renderer bytes**. Before and after counts matched in the sampled run. The suite exercised live title and pause input, settings save and reload, invalid preference fallback, mouse sensitivity and inverted Y, Jolt actor recovery, both collision-swept cameras, Bifrost suspension and resume, victory, defeat, and retry. The equipment suite verified the three GLBs, their grip and wrist alignment, and their PBR maps.

| Graphics preset | Mean FPS | 95th-percentile frame | Draw-time pipeline compilations |
| --- | ---: | ---: | ---: |
| High | 60.5 | 17.2 ms | 0 |
| Balanced | 60.5 | 16.7 ms | 0 |
| Performance | 60.5 | 16.7 ms | 0 |

Each profile sample covers 120 frames with a wave-three encounter, repeated shockwaves, and overlapping thunder. Balanced is the default. High renders at full 1080p. Balanced and Performance scale the 3D image while preserving the 1080p UI. The restart sequence and all three profile samples recorded zero draw-time pipeline compilations. These frame timings describe the sampled scenarios. [Godot 4.4 pipeline compilation counters](https://docs.godotengine.org/en/4.4/tutorials/performance/pipeline_compilations.html)

The Master bus peaked at **−10.43 dB** in the final runtime sample. The three generator stems reported zero new underruns during the overlapping-effects profile. Audio checks covered the mixer and generator telemetry.

### Launcher and Windows export

[Play-Valhalla.cmd](Play-Valhalla.cmd) started the installed Godot version in fullscreen with Vulkan Forward+. The [Windows x86_64 preset](export_presets.cfg) generated a [38.7 MB game pack](tmp/gold-export/Valhalla.pck) without export diagnostics. Standalone executable generation requires the matching Windows export templates, which were absent from the machine. Terrain3D is a native dependency that the executable must ship with. [Launcher log](tmp/gold-launcher.log) · [Pack export log](tmp/gold-export-pack.log) · [Windows release export log](tmp/gold-export-release.log) · [Godot 4.4 Windows export documentation](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_windows.html)

Reproduce the Gold Master run with the installed Godot 4.4.1 console executable. The capture option writes the hero PNG below.

```powershell
& $godot --path . --resolution 1920x1080 --rendering-method forward_plus --rendering-driver vulkan --max-fps 60 --log-file tmp/gold-gold_master_smoke.log res://tests/gold_master_smoke.tscn -- --capture
```

![1080p hero standing with Mjolnir and the shield as Bifrost strikes the wet harbor roadway](docs/validation/valhalla-gold-master.png)

# Prior validation — 16 December 2026

## Custom equipment

**88/88 checks passed** on Godot 4.4.1 stable Vulkan Forward+, Jolt Physics, RTX 3050 Laptop GPU, 1920×1080 with TAA, 2× MSAA and 8× anisotropic filtering. All four final Godot processes exited with code 0 and no logged errors or warnings.

| Scene and local log | Checks | Whole-device peak | Samples |
| --- | ---: | ---: | ---: |
| [Imported models](tmp/loadout-imported_models_smoke.log) | 25/25 | [616 MiB](tmp/loadout-imported_models_smoke-gpu.csv) | 33 |
| [Equipment](tmp/loadout-equipment_smoke.log) | 15/15 | [616 MiB](tmp/loadout-equipment_smoke-gpu.csv) | 19 |
| [Prototype](tmp/loadout-prototype_smoke.log) | 24/24 | [616 MiB](tmp/loadout-prototype_smoke-gpu.csv) | 81 |
| [Showcase](tmp/loadout-phase4_showcase_smoke.log) | 24/24 | [616 MiB](tmp/loadout-phase4_showcase_smoke-gpu.csv) | 30 |

The final maximum was 616 MiB over 163 nvidia-smi samples. Earlier equipment development runs reached 798 MiB. These device-wide readings include other applications. Queries had a 150 ms delay between samples and may miss transient peaks. The 2.4 GB ceiling is approximately 2,289 MiB.

| Export | Triangles | Attachment | Embedded maps |
| --- | ---: | --- | --- |
| [Shield](assets/models/sakaaran_shield.glb) | 8,244 | Wrist.L | Albedo, normal, ORM |
| [Hammer](assets/models/custom_mjolnir.glb) | 4,148 | Wrist.R | Albedo, normal, ORM, emission |
| [Axe](assets/models/custom_stormbreaker.glb) | 8,106 | Wrist.R | Albedo, normal, ORM, emission |

Each GLB contains one material and a zero-translation grip pivot at unit scale. The 11 embedded 1024×1024 PNGs matched the Godot source textures byte for byte. Blender emitted a sampler warning for packed roughness and metallic channels. Both channels use the same image and sampler. The dedicated equipment suite confirmed the imported paths, maps, triangle budgets, wrist bindings, swap visibility and thrown hammer. The original model suite still works with fallback gear.

Blender MCP and the requested reference JPEG were unavailable. The original shield was designed from the written brief, so reference fidelity is unverified. The assets were modeled and procedurally baked locally in portable Blender 4.4.3 and reimported for EEVEE inspection.

[Studio render](docs/validation/equipment-studio.png) · [EEVEE viewport](docs/validation/equipment-viewport.png) · [Shield viewport](docs/validation/shield-viewport.png) · [Front, side and back](docs/validation/shield-views.png) · [Weapon details](docs/validation/equipment-grips.png) · [Godot hammer](docs/validation/mount-HAMMER.png) · [Godot axe](docs/validation/mount-AXE.png)

## Previous checks — 14 December 2026

## Storm lighting and combat weight

**73/73 unchanged regression assertions passed.** Godot 4.4.1 stable (49a5bc7b6), Vulkan Forward+, Jolt Physics, NVIDIA GeForce RTX 3050 Laptop GPU, 1920×1080, TAA, 2× MSAA, 8× anisotropic filtering. The three suites exited with code 0 and zero logged errors or warnings.

| Final run | Passed | Device peak | Samples | Godot renderer bytes |
| --- | ---: | ---: | ---: | ---: |
| [Imported models](tmp/realism-imported_models_smoke.log) | 25/25 | [808 MiB](tmp/realism-imported_models_smoke-gpu.csv) | 36 | 474,801,760 at end |
| [Combat](tmp/realism-prototype_smoke.log) | 24/24 | [808 MiB](tmp/realism-prototype_smoke-gpu.csv) | 81 | 482,502,304 peak |
| [Showcase](tmp/realism-phase4_showcase_smoke.log) | 24/24 | [838 MiB](tmp/realism-phase4_showcase_smoke-gpu.csv) | 32 | 481,050,704 peak |

**838 MiB** was the highest whole-device reading across 149 regression samples, below 2.4 GB decimal (about 2,289 MiB). The runs used the command below with `--resolution 1920x1080` and a 60 FPS cap. Each local CSV records UTC and NVIDIA device-wide memory.used with a 150 ms delay between queries. This includes desktop allocations. Sampling can miss short spikes. Godot's counters overlap these figures.

### Wet-street combat capture

![Dive slam in wet plaza with reflected lightning, glowing scorch trails and launched vehicle](docs/validation/wet-street.png)

The separate [capture scene](tests/wet_street_smoke.tscn) stages a dive slam using a low camera with the HUD hidden. Its [vehicle drop check](tmp/realism-wet_street_smoke.log) confirmed a decal near the landing. The [capture run](tmp/realism-wet_street_smoke-gpu.csv) peaked at 838 MiB over 24 samples. It is excluded from the 73 assertions.

SSR handles opaque reflections. A procedural reflection supplements it for additive beam effects. Enemy limbs follow the rotating Jolt body through damped pose offsets. The rig uses a single physics body plus independent fragments. The Blender MCP connection and reference JPEG were absent, so only the supplied models and fallback equipment were validated. The optional baked GLBs have not been authored or measured.

## Phase 4 Endgame Showcase

**73/73 passed**, including all 49 original assertions. The three scenes ran separately in Godot 4.4.1 stable (49a5bc7b6), Vulkan Forward+ on the NVIDIA GeForce RTX 3050 Laptop GPU, Jolt Physics, 1920×1080, TAA, 2× MSAA and 8× anisotropic filtering. All three final processes exited with code 0 and no logged warnings, script errors or shader errors.

| Scene and local log | Passed | Whole-device peak | Samples | Godot renderer bytes |
| --- | ---: | ---: | ---: | ---: |
| [Imported models](tmp/phase4-imported_models_smoke.log) | 25/25 | [639 MiB](tmp/phase4-imported_models_smoke-gpu.csv) | 32 | 443,510,160 at end |
| [Prototype combat](tmp/phase4-prototype_smoke.log) | 24/24 | [639 MiB](tmp/phase4-prototype_smoke-gpu.csv) | 82 | 449,610,144 peak |
| [Phase 4 showcase](tmp/phase4-phase4_showcase_smoke.log) | 24/24 | [639 MiB](tmp/phase4-phase4_showcase_smoke-gpu.csv) | 29 | 445,706,528 peak |

The highest reading in these final runs was **639 MiB** across 143 samples. Earlier development runs reached 685 MiB. The 2.4 GB decimal limit is about 2,289 MiB. Each CSV records UTC time and total device memory from nvidia-smi, including desktop and driver allocations, with a 150 ms delay between queries. Sampling can miss brief spikes. Godot's resource counter overlaps the device figure and should be read separately.

The new suite covers generator playback and mute, projected label reuse and expiry, three relay captures and 1.75× regeneration, support collapse from slam, Jolt vehicle contact and orbital blast, wave-three telemetry, compass markers, charge gating, five strikes, hit-stop arbitration, shield break, vehicle launch, time and camera restoration, and mid-finisher reset. An intermediate render-timer check missed the barrage on one run. The final test observes an intermediate physics tick and checks completion separately. Audio validation covers playback state and routing, without a listening test.

[Finisher capture](tmp/phase4-orbit.png) · [Highway capture](tmp/phase4-highway.png). Logs, samples and captures are local outputs under the ignored tmp directory.

To reproduce, run each of the three scenes with the Godot 4.4.1 console executable and these arguments, substituting the corresponding scene name.

```text
--path . --resolution 1920x1080 --rendering-method forward_plus --rendering-driver vulkan --max-fps 60 res://tests/phase4_showcase_smoke.tscn
```

## Prior results — 8 December 2026

## Motion, material and combat refinement

Godot 4.4.1 Vulkan Forward+ on the RTX 3050 Laptop GPU passed the 25 imported-model checks and the 24 combat checks at 1920×1080 with TAA, 2× MSAA and 8× anisotropic filtering. Both processes exited successfully with zero logged script or shader errors. The maximum sampled whole-device memory was 738 MiB. Godot's peak rendering allocation during combat was 445,747,456 bytes.

[Model check](tmp/refinement-imported_models_smoke.log) · [Combat check](tmp/refinement-prototype_smoke.log) · [Combat GPU samples](tmp/refinement-prototype_smoke-gpu.csv)

## Supplied-model integration

Godot 4.4.1 Vulkan Forward+ loaded `hero.gltf`, `alien_trooper.gltf`, `alien_drone.gltf`, `alien_mech.gltf`, and `car.glb`. The regular editor import, focused model check, and full combat regression completed with **zero errors or warnings**.

- **25/25 model assertions:** format precedence, wrist/chest mounts, both weapons, cape wind motion, skeletal Run playback, held attack windows and locomotion resumption, all enemy roles/materials, Punch/Fast_Flying aliases, 14 imported Jolt cars, and six procedural containers.
- **24/24 combat assertions:** full existing terrain, flight, hammer/axe, shield, vehicle, wave-three walker, maximum-wave and reset checks with the new assets loaded.
- Peak sampled total device memory during the combat run: **717 MiB**, including desktop/driver usage, at approximately one-second intervals. This remains below the 2.4 GB target.
- Godot peak rendering resource counter: **256,811,008 bytes**. This is included within device usage, not additive.
- The focused model run separately sampled 687 MiB total GPU memory. Its captures were inspected for attachment alignment and enemy appearance.

The hero source contains no authored Jump/Fly clips; generated skeletal airborne poses supply those two states. Its authored Idle_Sword, Walk, Run, and Sword_Slash clips remain in use. The car's missing `Textures/colormap.png` dependency is now a 128×128 procedural replacement palette. The supplied model source files were preserved.

Evidence: [Forward+ import](tmp/models-import.log), [25 model assertions](tmp/models-forward.log), [24 combat assertions](tmp/models-combat-forward.log), [GPU samples](tmp/models-gpu-samples.csv), [hero](tmp/models-hero.png), [flight pose](tmp/models-flight.png), [enemy lineup](tmp/models-enemies.png).

## Earlier procedural baseline

Engine: Godot 4.4.1.stable.official.49a5bc7b6. Renderer: Vulkan Forward+. Physics: Jolt. Device: NVIDIA GeForce RTX 3050 Laptop GPU, 4096 MiB. Internal viewport: 1920×1080. Smoke-run presentation capped at 60 FPS.

## Headless check

`res://tests/prototype_smoke.tscn` passed all 24 assertions with exit code 0. The final log contains zero errors or warnings. Coverage includes native Terrain3D regions and cliff collision, 332 props, 20 dynamic bodies, shield rules, multi-enemy recall piercing, vehicle launch impulses, every-third-wave walkers, flight banking and dive transition, catch timing, axe finisher, 12-enemy waves, charge refill, and reset cleanup.

Log: [final-headless.log](tmp/final-headless.log).

## Forward+ smoke test

The same 24 assertions passed with zero shader compilation errors, script errors, or startup warnings. The run rendered the ocean/coastline, city materials, instanced props, maximum-wave encounter, beam, simultaneous impact effects, and terrain clipmap traversal.

| Measurement | Final observed value |
| --- | --- |
| Peak total device memory, `nvidia-smi` | **686 MiB** = **719,323,136 bytes** at the tool's whole-MiB precision |
| Peak Godot rendering allocation counter | **245,490,624 bytes** ≈ **234.118 MiB** |
| Total device target | **2,400,000,000 bytes** |
| GPU sampling interval | Approximately 1 second |

The device figure includes the game, driver, desktop, and other applications. The Godot counter is a separate view of rendering resources and must not be added to the device total. Sampling does not establish an upper bound for unobserved transient spikes or future imported assets. This measured run stayed below the requested ceiling with substantial headroom. The test runner used a 2288 MiB total-device stop guard.

Evidence: [Forward+ log](tmp/final-forward.log), [GPU samples](tmp/final-gpu-samples.csv), [coastline capture](tmp/upgrade-coast.png), [combat stress capture](tmp/upgrade-city.png). Logs and captures are local artifacts in ignored `tmp/`.

## GLB pipeline check

A locally generated fixture contained a skinned mesh, RightHand bone, four animation clips, and a 2048×2048 material texture. Seven assertions verified bone attachment, animation aliases, flight transition, disk-backed texture reload, 1024×1024 output, BPTC BC7 format, and skin preservation. The temporary model and its generated texture cache were removed from gameplay assets afterward.

Normal Forward+ editor import and imported-scene headless execution passed. First-time **headless textured GLB import** emitted Godot 4.4.1's dummy texture-storage diagnostic (`Parameter "t" is null`). Use Forward+ editor import for textured GLBs. That earlier baseline scene had no supplied character models. The newly supplied models have since passed the integration checks documented above; other arbitrary rigs remain unvalidated.

Evidence: [asset-pipeline-check.log](tmp/asset-pipeline-check.log), [fixture-forward-import.log](tmp/fixture-forward-import.log), [headless import diagnostic](tmp/fixture-import-final.log).


# Project Valhalla · Progress through Operation 07

**1 January 2027 · Breakwater · Windows development build**

[Download the Windows build](https://github.com/kanishkK-sync/Thor-game_valhalla/releases/download/breakwater-op07/Valhalla-Operation07-Win64.zip) · [Download the comparison gallery](https://github.com/kanishkK-sync/Thor-game_valhalla/releases/download/breakwater-op07/Valhalla-Operation07-Gallery.zip) · [Checksums](https://github.com/kanishkK-sync/Thor-game_valhalla/releases/download/breakwater-op07/Valhalla-Operation07-SHA256.txt) · [Release notes](https://github.com/kanishkK-sync/Thor-game_valhalla/releases/tag/breakwater-op07)

**Breakwater is playable across three connected districts.** Kestrel can leave Central Quay, fly between landmarks 1,080 m apart, land on marked roofs and return to streets where drivers and pedestrians react. The Windows release passed gameplay verification. The main obstacle to a stable 60 FPS experience is intermittent stuttering during extended play.

![Kestrel in Central Quay, captured in the running Godot game](validation/operation07/after/visor.jpg)

## How to try it

1. Extract the entire Windows ZIP. Keep the executable, Terrain3D library and two notices together. Open `Breakwater/Valhalla.exe` and choose **Explore**.
2. Use **WASD** and the mouse. Jump with **Space**, then hold **Shift** in the air to fly. Use **H** for landmark bearings. Release **Shift** and hold **Space** to brake. **C** or **Ctrl** starts a dive. **Space** cancels it.
3. Follow the main boulevard to the first intersection. Turn left for Ember Yards and the Timeworks clock, or right for Meridian Reach and the gallery bridge. At street level, watch the marked crossing one block beyond a portal. At altitude, look for the marked MARE roof on the return to Central Quay.
4. For comparisons, extract the gallery ZIP and open `Valhalla-Gallery/index.html`. The 33 image pairs, four silent recordings and playback controls work locally. Report links open GitHub.

[Flight guide and map](OPERATION_04.md) · [Current controls and setup](../README.md) · [In-repository gallery](validation/operation07/index.html)

## What changed across the project

| Milestone | Playable or technical result |
| --- | --- |
| [Original foundation](PHASE2_IMPLEMENTATION.md) | Established separate harbor mission and exploration sessions, controller, equipment, settings, audio, camera and a repeatable Blender-to-Godot animation workflow. The harbor remains a separate source scene with regression coverage. |
| [01 · Breakwater](https://github.com/kanishkK-sync/Thor-game_valhalla/tree/5a5b87636f828634b09b4764601b099f73c9e742) | Introduced the original Kestrel character and 18 actions, a native free-flight entry point, streamed waterfront detail, landing support and Windows roof-to-roof validation. |
| [02 · Central Quay](CENTRAL_QUAY.md) | Added the MARE Maritime Archive, recessed entrance, shopfront, curb access, roof equipment and landing markers. Measured sidewalk and rooftop foot contact. |
| [03 · Visual overhaul](OPERATION_03.md) | Reworked Kestrel’s suit and surfaces, port architecture, HDR daylight, photographic materials, camera and interface. Established matched gameplay comparisons. |
| [04 · Three districts](OPERATION_04.md) | Expanded from 0.272 to 0.925 km². Ember Yards and Meridian Reach added 42 blocks, independently streamed detail and collision, two flight approaches and local traffic and pedestrians. |
| [05 · Unbound](OPERATION_05.md) | Improved stride contact, roof silhouettes and street reactions. Added obstacle checks, yielding and recovery within a limited simulation budget. |
| [06 · Living Metropolis](OPERATION_06.md) | Added nine directional and transition actions, bringing Kestrel to 27. Revised district scheduling, visibility bounds and profiling. Established a repeatable three-district endurance route. |
| [07 · Cinematic Metropolis](OPERATION_07.md) | Rebuilt suit details and layered motion over 27 actions. Added three original pedestrian types, eight shared gestures, four vehicle types, a working crossing, five architecture modules, a coastal skyline, camera changes and independent city audio controls. |

## What the player sees

| Operation 06 | Operation 07 |
| --- | --- |
| ![Earlier western sidewalk](validation/operation07/before/west_life.jpg) | ![Worker, shopfronts and revised street](validation/operation07/after/west_life.jpg) |
| ![Earlier waterfront](validation/operation07/before/harbour.jpg) | ![Industrial roofs and coastal ridgeline](validation/operation07/after/harbour.jpg) |

The street camera follows a moving subject, so the framing varies. The coast is a sky effect. All stills and recordings come from Godot. The gallery includes [direction changes](validation/operation07/direction.mp4), [stride and landing](validation/operation07/stride.mp4), [traffic reactions](validation/operation07/crossing.mp4) and [an autonomous crossing](validation/operation07/zebra.mp4). The first three show 06 above 07. Quarter-speed review still shows a wide crossover during reversal. Sprint support moved as much as 13.2 mm in one tick.

## Verification and performance

The latest evidence comes from the Operation 07 Windows runs on an RTX 3050 Laptop GPU with 4 GB VRAM, AC power, 1920 × 1080 Balanced and 90% internal 3D scale. The fresh Operation 06 control used the same routes. The summary below uses the final separate release and soak runs. This publication rechecked the archived results, build contents and asset hashes without changing the game.

| Run | Average FPS | 1% low FPS | p95 frame time | Worst frame |
| --- | ---: | ---: | ---: | ---: |
| Operation 06 district control | 60.16 | 55.72 | 17.25 ms | 19.12 ms |
| Operation 07 districts | 60.16 | 52.93 | 17.13 ms | 43.18 ms |
| Operation 07 Central Quay | 60.21 | 48.76 | 17.17 ms | 34.13 ms |
| Operation 07 uncapped Quay | 194.67 | 94.88 | 6.45 ms | 53.64 ms |
| Operation 07 extended city run | 59.40 | 27.17 | 17.305 ms | 964.83 ms |

- **Regression coverage** — All 358 legacy assertions and 722 headless assertions passed. The 722 include 663 existing and 59 new checks. The separate 83 Kestrel rig checks overlap other coverage.
- **Streaming** — The short district route reached 48 m/s across 17 seams and 6,586 collision probes. The 608.27-second endurance run covered 22.05 km and 24 crossings with 55,786 probes, zero missing support, zero urgent loads and at most 12 active cells.
- **Street activity** — One local circuit runs up to 16 pedestrians and eight vehicles with an 18-query ceiling. Cars use steering and clearance rules. The player can trigger reactions, but the agents have no physical collision response.
- **Reliability** — The final release passed cold and warm starts, both Quay runs and district traversal. The installed executable completed 180 frames. Two earlier runs failed after Windows invalidated an audio endpoint. A separate ten-minute rerun passed the functional checks with audio enabled.
- **Pacing** — The 55 FPS low target remains unmet. Median district physics rose from 1.532 to 1.697 ms against the fresh control. The soak recorded 35 frames above 33.33 ms. The worst followed a three-second interval without a district mount. The traces do not establish a cause.

[Verification report](TEST_REPORT.md) · [Performance analysis](PERFORMANCE_REPORT.md) · [Per-effect measurements](OPERATION_07_RENDERING.md) · [Interrupted attempts](validation/operation07/interruptions.json) · [Soak events](validation/operation07/continuity.json)

## Production assets and scope

The source uses Godot 4.4.1 Forward+, Jolt and Blender 4.5.11 LTS. The [25-bone Kestrel](../art/hero/Kestrel.blend), [street cast and vehicles](../art/street/Promenade.blend), [17-module PortKit](../art/architecture/PortKit.blend) and [MARE](../art/architecture/Archive.blend) remain editable. The runtime models, pose data, shaders, test scenes and generation tools are versioned alongside them. The [asset manifest](ASSET_MANIFEST.md) documents source material and licenses. The [Blender guide](BLENDER_PIPELINE.md) explains how to export safely.

The Windows package focuses on free exploration. It contains no story campaign, multiplayer or citywide crowds. The older harbor scenario remains available through the source project. Buildings still share visible patterns, some armor bends intersect, and the water boundary is apparent from altitude. The current work demonstrates a playable slice of the intended game.

## Recommended next work

1. **Trace long frames first.** Correlate CPU scheduling, working-set changes, disk activity and presentation waits with the recorded stalls. Repeat the matched control and endurance runs before expanding the world.
2. **Exercise audio recovery.** Change Windows output devices during play and verify recovery without dismissing driver errors.
3. **Refine movement and street detail.** Revisit sprint support, crossover width and curb transitions. Give the most visible repeated facades and distant waterfront edges another art pass.

[Next-session handover](NEXT_SESSION_HANDOVER.md) · [Verified game source](https://github.com/kanishkK-sync/Thor-game_valhalla/tree/7309ec1776df1f1040314fe730bd0738762e1a4a) · [Operation 07 evidence](https://github.com/kanishkK-sync/Thor-game_valhalla/tree/b99b853c4e1aa82cd8d847867d4891df55527d7c/docs/validation/operation07)

The development branch is `dev/valhalla-breakwater`. The prerelease archives are attached to the development tag `breakwater-op07`. Generated engine caches, local tool installations and working copies of previous builds stay outside source control.

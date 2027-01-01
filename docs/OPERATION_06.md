# Operation 06 · Living Metropolis

**Windows build verified on the RTX 3050 Laptop.** Run `Play-Valhalla.cmd` from this workspace and select **Explore**. The portable archive is `build/Valhalla-Operation06-Win64.zip`. Extract the full Breakwater folder and keep the Terrain3D library beside the executable. Local builds remain outside Git. [Installed launch and file hashes](validation/operation06/installed.json) · [Verification](TEST_REPORT.md) · [Benchmarks](PERFORMANCE_REPORT.md) · [Handover](NEXT_SESSION_HANDOVER.md)

The runtime source is `1ab059b` on `dev/valhalla-breakwater`. The later changes are documentation, evidence and a test-only observation camera. Godot 4.4.1, Blender 4.5.11 LTS, the harbor and the three-district footprint remain in place. [The interrupted checkpoint](https://github.com/kanishkK-sync/Thor-game_valhalla/blob/88bd32d/docs/OPERATION_06.md) records the earlier failure.

## Try the changes

Start on Central Quay. Hold a fixed view while moving left and right, reverse quickly, then move backward and release. Turn in place and land from a running jump. Use **H** for landmarks. Fly west to the Timeworks clock deck or east to the gallery. Approach the marked crossings near either circuit at street level. Occupy a lane, wait for the van to stop, then back onto the pavement.

[Open the comparison gallery locally](validation/operation06/index.html) to inspect 17 pairs, three silent recordings, chapter jumps and quarter speed. GitHub readers can view [05 stills](validation/operation06/before), [06 stills](validation/operation06/after), [directional motion](validation/operation06/direction.mp4), [sidewalk and roof](validation/operation06/stride.mp4) or [street reactions](validation/operation06/crossing.mp4) separately.

| Operation 05 | Operation 06 |
| --- | --- |
| ![Original arcade](validation/operation06/before/east_street.jpg) | ![Market arcade, trees and road](validation/operation06/after/east_street.jpg) |
| ![Western factories](validation/operation06/before/west_street.jpg) | ![Loading bays and storefronts](validation/operation06/after/west_street.jpg) |
| ![Earlier waterfront](validation/operation06/before/harbour.jpg) | ![Western waterfront with turbine house](validation/operation06/after/harbour.jpg) |

All images are in-engine. The camera follows the walker in two views, so placement varies. The comparison videos stack 05 above 06 and sample alternate ticks of fixed 60 Hz replays at 30 fps. The crossing reel is 06 only. At 0.9–1.9 seconds in the directional comparison the visible torso now stays forward through reversal. The crossover still looks wide. The landing recovery near 6.4 seconds is a short step. The revised crossing camera keeps the van and player in frame as the player steps away. Roof equipment and street frontages vary more, but aerial window repetition, empty road stretches and stiff pedestrian limbs are still visible.

## Measured results

| AC district route | 05 | 06 |
| --- | ---: | ---: |
| Average FPS | 60.159 | 60.160 |
| 1% low FPS | 51.817 | 55.102 |
| Median physics ms | 1.707 | 1.251 |
| p99 frame ms | 18.158 | 17.458 |
| Worst frame ms | 21.714 | 32.137 |
| Worst mount ms | 3.998 | 1.869 |

The [consecutive comparison](PERFORMANCE_REPORT.md) recovered district physics time while retaining the interactions. Prefetched blocks publish once per rendered frame. Physics still installs urgent collision immediately. A distance margin skips an unchanged neighborhood only while no worker result is pending. Each static primitive now gets its transform before registration. Workers provide conservative bounds for immutable batches. A four-thread pool reduced [headless frame duration](validation/operation06/workers.json) on this machine. The Jolt warning seen during one preliminary run is also tracked in [Godot issue 110724](https://github.com/godotengine/godot/issues/110724). No crash stack links that warning to the earlier Windows fault.

The [AC rendered soak](validation/operation06/qualified.json) ran 604.559 seconds, 22.05 km and 24 additional crossings at 59.996 FPS with a 51.064 FPS low. It logged 55,786 probes, no support holes or missing cells, no urgent mounts and a maximum of 12 active cells. Nine frames exceeded 33.33 ms. One took 101.701 ms. Uncapped results were sensitive to background load and the final low remained below the original baseline. [Frame and memory traces](PERFORMANCE_REPORT.md) include all successful repeats.

[663 headless assertions](validation/operation06/tests.json) and [358 legacy assertions](validation/operation06/legacy.json) passed. The first soak at the earlier revision exited with [a Windows access violation](validation/operation06/failed-soak.json). Its cause remains unknown. One early replay failed Explore and a legacy scene-switch assertion failed once before passing unchanged. The final shipped build completed the required checks. These results cover a bounded demonstration on one laptop.

## Changes in the project

- **Kestrel.** The [Blender source](../art/hero/Kestrel.blend) gained nine keyed actions for two strafes, backpedaling, two standing pivots, reversal, acceleration, braking and a moving landing recovery step. Reimport returned 25 bones and 27 actions. The visible rig can face forward through lateral travel. Per-foot probes read height and surface normal. Curb support and step clearance were adjusted while retaining the controller and equipment sockets.
- **Three districts.** The [editable PortKit](../art/architecture/PortKit.blend) grew from eight to twelve modules with Cinema, Market, DryDock and Condenser. Roof machinery, western exhausts, copper crowns, eastern garden forms and street planting vary by location. Paving, road wear, crossing markings and foliage changed. Visibility margins reduce switching near the threshold. There is no full geometry crossfade. A trial fade made imported storefronts disappear and was removed. [Pipeline](BLENDER_PIPELINE.md) · [Credits](ASSET_MANIFEST.md)
- **Street interactions.** One active circuit still owns eight vehicles and sixteen walkers. Drivers maintain spacing and yield when the player occupies a marked crossing. Pedestrians react, wait and retry around obstructions. Distant walkers advance at 15 Hz. Staggered checks allow up to six vehicle rays, eight pedestrian rays and four lateral checks per physics tick. These agents remain non-solid and use local paths. There is no general junction scheduler.
- **Streaming and profiling.** Static bodies own shared collision shapes directly. Workers prepare primitive instance data, while the main thread installs shapes, publishes cells and handles imported module bounds. New measurements separate query, agent, shape, batching and publication time. The native runner supports paired street simulations and repeated district traversal.

## Character and regression evidence

[Capture logs](validation/operation06/captures.json) · [05 ankle samples](validation/operation06/direction05.csv.gz) · [06 ankle samples](validation/operation06/direction06.csv.gz)

| Movement | 05 maximum mm / pairs | 06 maximum mm / pairs |
| --- | ---: | ---: |
| Strafe left | 122.59 / 10 | <0.01 / 9 |
| Strafe right | 2.52 / 14 | 0.21 / 13 |
| Backpedal | 86.60 / 16 | 5.67 / 14 |

These are horizontal ankle movements across adjacent 60 Hz ticks within a 25 mm support band above 6.5 m/s. The windows are short and vary in length. Forward sole maxima on the street stayed around 5.35 mm walking, 4.92 running and 13.20 sprinting. Roof maxima stayed around 5.35, 4.92 and 13.19 mm. Sliding can still occur between clips and on uneven support.

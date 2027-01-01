# Operation 06 · Living Metropolis progress report

**Development stopped at the user's request. The Windows candidate is not cleared for release.** The first ten-minute graphics soak exited after 37.805 seconds with a Windows access violation (`0xC0000005`). The last successful landing was Timeworks. The trace ends mid-frame during high flight. The cause remains unknown. [Failure record and last output](validation/operation06/failed-soak.json) · [Partial trace](validation/operation06/failed-soak-partial.csv.gz)

Operation 05 (`cd9a338`) remains the playable version. Local recovery copies are `checkpoint/op05-cd9a338`, `build/Breakwater-Op05` and `build/Valhalla-Operation05-Win64.zip`. The launcher still uses `build/Breakwater`. Changes are on `dev/valhalla-breakwater`. The comparison harness is `227159b` and the game changes are `15040eb`. No engine change, district expansion, mission work or paid tool use occurred.

## Review the work

[Open the local comparison gallery](validation/operation06/index.html) from a checkout for the split view, 17 matched pairs, motion chapters and quarter-speed playback. GitHub readers can open the [original screenshots](validation/operation06/before), [updated screenshots](validation/operation06/after), [directional replay](validation/operation06/direction.mp4) and [street and roof replay](validation/operation06/stride.mp4) directly.

| Meridian Reach in Operation 05 | Meridian Reach during Operation 06 |
| --- | --- |
| ![Original arcade](validation/operation06/before/east_street.jpg) | ![Revised frontage, trees and road](validation/operation06/after/east_street.jpg) |
| ![Original western waterfront](validation/operation06/before/harbour.jpg) | ![Updated western waterfront](validation/operation06/after/harbour.jpg) |

These images came from Godot gameplay fixtures at 1920 × 1080. The two silent videos stack 05 above 06 at 30 fps, sampling alternate frames from fixed 60 Hz replays. The district images use the later storefront inspection pass. Central Quay stills and motion use the earlier development pass. No final recapture or complete normal-speed review was performed. The new market frontage and street surfaces are visible from the road. Repeated window grids and simplified distant masses remain obvious from the air.

## Changes in the project

- **Kestrel.** The [Blender source](../art/hero/Kestrel.blend) gained nine keyed actions for two strafes, backpedaling, two standing pivots, reversal, acceleration, braking and a moving landing recovery step. Reimport returned 25 bones and 27 actions. The visible rig can face forward through lateral travel. Per-foot probes read height and surface normal. Curb support and step clearance were adjusted while retaining the controller and equipment sockets.
- **Three districts.** The [editable PortKit](../art/architecture/PortKit.blend) grew from eight to twelve modules with Cinema, Market, DryDock and Condenser. Roof machinery, western exhausts, copper crowns, eastern garden forms and street planting vary by location. Paving, road wear, crossing markings and foliage changed. Visibility margins reduce switching near the threshold. There is no full geometry crossfade. A trial fade made imported storefronts disappear and was removed. [Pipeline](BLENDER_PIPELINE.md) · [Credits](ASSET_MANIFEST.md)
- **Street interactions.** One active circuit still owns eight vehicles and sixteen walkers. Drivers maintain spacing and yield when the player occupies a marked crossing. Pedestrians react, wait and retry around obstructions. Distant walkers advance at 15 Hz. Staggered checks allow up to six vehicle rays, eight pedestrian rays and four lateral checks per physics tick. These agents remain non-solid and use local paths. There is no general junction scheduler.
- **Streaming and profiling.** Static bodies own shared collision shapes directly. Workers prepare primitive instance data, while the main thread installs shapes, publishes cells and handles imported module bounds. New measurements separate query, agent, shape, batching and publication time. The native runner supports paired street simulations and repeated district traversal.

## Matched Windows measurements

Godot 4.4.1, Vulkan Forward+, RTX 3050 Laptop, 1920 × 1080 Balanced, internal scale 0.90. Each row is a single route run from the isolated Windows test export. The regular executable passed cold and warm startup. The district process exited successfully and wrote its data before the queue was stopped. Its summary was reconstructed from the saved CSV with the project's existing summary function. Final packaging and verification did not finish.

| Route | FPS | 1% low | p95 ms | p99 ms | Worst ms | Physics ms | GPU ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 05 districts | 60.160 | 50.964 | 17.135 | 18.511 | 21.626 | 1.838 | 4.728 |
| 06 districts | 60.162 | 53.085 | 17.299 | 17.988 | 30.785 | 1.880 | 4.774 |
| 05 Quay | 60.237 | 52.341 | 17.040 | 17.391 | 27.129 | 1.262 | 4.848 |
| 06 Quay | 60.238 | 52.549 | 17.166 | 17.471 | 27.420 | 1.234 | 4.841 |
| 05 Quay uncapped | 214.845 | 153.831 | 5.461 | 5.819 | 16.803 | 0.914 | 4.136 |
| 06 Quay uncapped | 214.827 | 141.295 | 5.513 | 5.974 | 17.791 | 1.345 | 4.133 |

**The district physics recovery target is still open.** Worst measured cell mount dropped from 3.156 to 1.649 ms. Median district physics rose by 0.042 ms. The 1% low and p99 improved, but p95 and the worst frame worsened. Uncapped Quay lows also fell. Some baseline runs overlapped local authoring or import work. Repeat under controlled idle conditions before assigning causes.

| District route | 05 | 06 |
| --- | ---: | ---: |
| Recorded frames / seconds | 3,711 / 61.686 | 3,712 / 61.700 |
| Median frame / frames over 33.33 ms | 16.662 ms / 0 | 16.662 ms / 0 |
| Median process / render CPU | 3.324 / 0.701 ms | 3.554 / 0.694 ms |
| Machine CPU share | 3.02% | 3.05% |
| Peak process working set | 909 MiB | 947 MiB |
| Peak sampled GPU memory, device-wide | 617 MiB | 617 MiB |
| Median draw calls | 250 | 258 |

Physics, process and GPU measures are median monitor readings. GPU memory includes other applications. The 1% low is the reciprocal of mean frame time among the slowest 1% of frames. Both district routes covered 2,586 m at up to 48 m/s, 17 seams, 6,586 probes, 44 loads and 32 evictions with 12 cells at peak. Both reported zero urgent mounts, holes or missing cells.

[05 measurements](validation/operation06/baseline.json) · [06 candidate](validation/operation06/candidate.json) · [05 district frames](validation/operation06/baseline-districts.csv.gz) · [06 district frames](validation/operation06/candidate-districts.csv.gz)

### Street costs

The [instrumented 05 comparison](validation/operation06/pair05.json) recorded median physics of 2.187 ms active and 1.631 ms dormant. Over 1,184 active ticks the 280.967 ms agent total included 41.534 ms in walker clearance, 15.281 ms in vehicle queries, 14.289 ms in proximity checks and 209.863 ms in remaining path, movement, pose, submission and timing work. This residual is the largest measured share. The 44 cell loads separately used 20.262 ms for shapes, 62.433 ms for batching and 7.823 ms for publication. The 06 paired run was stopped before starting. The 05 difference cannot establish savings in 06.

## Character and regression evidence

[Capture logs](validation/operation06/captures.json) · [05 ankle samples](validation/operation06/direction05.csv.gz) · [06 ankle samples](validation/operation06/direction06.csv.gz)

| Movement | 05 maximum mm / pairs | 06 maximum mm / pairs |
| --- | ---: | ---: |
| Strafe left | 122.59 / 10 | <0.01 / 9 |
| Strafe right | 2.52 / 14 | 0.21 / 13 |
| Backpedal | 86.60 / 16 | 5.67 / 14 |

These are horizontal ankle movements across adjacent 60 Hz ticks within a 25 mm support band above 6.5 m/s. The windows are short and vary in length. Forward sole maxima on the street stayed around 5.35 mm walking, 4.92 running and 13.20 sprinting. Roof maxima stayed around 5.35, 4.92 and 13.19 mm. Sliding can still occur between clips and on uneven support.

**658 headless checks passed** across Breakwater 308, districts 158, Unbound 87, Central Quay 47, living city 42 and directional motion 16. They include curb ascent and descent, ramp support, blocked walkers, yielding and restart, query bounds, LOD, settings and repeated travel. [Check-by-check results](validation/operation06/tests.json)

## Resume here

1. Preserve the failed run in `build/quay-20270101-103015`. Collect a native crash stack during repeated west-to-east high flight after Timeworks. Isolate buffer publication, shape lifetime and cell eviction in separate trials. None is a confirmed cause.
2. Run the candidate agent comparison and repeat the matched routes on an idle GPU. Investigate the physics and uncapped low regressions. Retain all existing interaction checks.
3. Run the remaining legacy release suite and rendered city bounds checks. Complete a fresh ten-minute rendered soak with both circuits, review final motion and recapture the final revision.
4. Only after passing verification, package the executable, Terrain3D DLL and both notices in a new archive. Check the archive and launcher hashes. Keep Operation 05 recoverable.

Use the pinned Windows console executable in `$godot` from the project root.

```powershell
python -B tools/validate_breakwater.py --godot $godot --city-pair
python -B tools/validate_breakwater.py --godot $godot --compare --districts
python -B tools/validate_phase2.py --godot $godot --release
python -B tools/validate_breakwater.py --godot $godot --district-soak
```

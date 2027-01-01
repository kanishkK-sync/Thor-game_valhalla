# Operation 07 · Windows verification

[Overview](OPERATION_07.md) · [Rendering study](OPERATION_07_RENDERING.md) · [Timings](PERFORMANCE_REPORT.md) · [Reproduce](NEXT_SESSION_HANDOVER.md)

Runtime development checkpoint `a4d5b11` and source revision `7309ec1` differ only by the Blender directory marker `art/street/.gdignore`. All gameplay assertions and timings use the same runtime assets. The six existing headless suites, legacy suite and benchmark routes retain their original acceptance criteria.

| Coverage | Observed result |
| --- | --- |
| [Legacy Windows suite](validation/operation07/legacy.json) | 20 checks passed, 358 assertions. Includes harbor, exploration, switching, imported assets, equipment, both rig checks, asset fixture, standalone and packaged traversal. |
| [Original headless scenes](validation/operation07/tests.json) | 663 assertions passed. Breakwater 308, districts 158, Unbound 87, Central Quay 47, living city 47 and directional motion 16. The last of 24 stress laps recorded 37,784 ticks, 1,828 nodes, 220 resources and zero orphan nodes. |
| [New headless coverage](../tests/cinematic.gd) | 59 passed. Checked sockets, runtime clips, palette size, motion and joint data, four vehicle LOD pairs, five new modules, crossing clearance, budgets, ambience preview and save/reload. The total with the old tests is 722. |
| [Blender and import](validation/operation07/authoring.json) | Blender 4.5.11 reimported 25 deform bones and 27 actions. Godot independently passed 83 rig checks, including names, parents, loop timing, nine sampled root and socket poses per action and unit scale. Some assertions overlap the legacy suite. |
| [Rendered inspection](validation/operation07/captures.json) | Central Quay 50, districts 25, living city 65, motion 16, interface and flight 29, street camera 4, autonomous crossing 1, effects lab 44. These include saved-frame checks. They are separate from regression totals. |
| [Release inspection](validation/operation07/pack-check.json) | 320 entries including the four runtime libraries, crest, materials, shaders and byte-identical pose stream. No editable Blender files, tests or legacy model imports in the normal Breakwater export. |
| [Packaged gameplay](validation/operation07/release.json) | Cold and warm starts, 72 capped, 75 uncapped and 31 district checks passed. The normal executable separately reached its title and exited cleanly after 180 frames. |
| [Rendered endurance](validation/operation07/retry.json) | 200 checks passed in 608.274 s. The 24 crossings covered 22,053 m with 55,786 probes, no missing support, no urgent loads and 12 peak cells. Pacing missed the target. |

### Contact and motion

[In-game traces and checks](validation/operation07/captures.json) · [Sole samples](validation/operation07/sole.csv.gz) · [Direction samples](validation/operation07/direction.csv.gz) · [Sidewalk and vehicle replay](validation/operation07/crossing.csv.gz) · [Zebra crossing](validation/operation07/zebra.csv.gz)

| Support window | Street pairs / maximum mm per tick | Roof pairs / maximum mm per tick |
| --- | ---: | ---: |
| Walk | 136 / 5.35 | 136 / 5.35 |
| Run | 14 / 4.92 | 12 / 4.92 |
| Sprint | 18 / 13.20 | 18 / 13.19 |

Median movement was below 0.004 mm per support tick. The depth minimum was about −0.10 mm. The separate directional test measured under 0.01 mm left, 0.21 mm right and 5.67 mm backward over 9, 13 and 14 pairs respectively. These reproduce 06 at the displayed precision. Short support windows cannot rule out visible skating during transitions. Existing tests also checked camera sweeps against the east facade and glazing, curb ascent and descent, split ramp support, roof recovery and interrupted dives.

The 60 Hz replays supplied alternate frames at 30 fps. Review used normal-rate frame sequences and decoded 0.25× samples around reversal, sprint, sidewalk response and the crossing. Each slow sample stretched one second to 120 frames with no optical interpolation. The comparison gallery also has live playback-rate controls. The crossing camera watches a selected pedestrian and will not align exactly between versions. The flight stills use the real controller, including the revised camera distance.

### Interrupted attempts

[Import, launch and device errors](validation/operation07/interruptions.json) · [Combined attempt and profile](validation/operation07/attempt.json)

The first full-project import waited on a popup. The new editable street library lacked the import exclusion used by the other two libraries. After adding it, both clean and warm imports passed. One startup reached the title but timed out before 180 frames. The cause was not isolated. Windows invalidated the WASAPI endpoint during one Quay run and again during the first complete ten-minute graphics run. Both were rejected by the existing verifier even though the gameplay scripts returned zero failures. The latter reached 604.575 s with 24 crossings and 55,786 probes. Keep these as failed attempts. No error filters, assertion counts, timeouts, frame caps or benchmark paths were loosened. Audio hot-plug stability remains unresolved.

# Operation 06 · Windows verification

The release uses game revision `1ab059b`, Godot 4.4.1, Vulkan Forward+ and Blender 4.5.11 LTS. [Living Metropolis report](OPERATION_06.md) · [Reproduction steps](NEXT_SESSION_HANDOVER.md)

| Coverage | Observed outcome |
| --- | --- |
| [Six headless scenes](validation/operation06/tests.json) | 663 assertions passed. Breakwater 308, district sweep 158, Unbound 87, Central Quay 47, living city 47, directional motion 16. Stress covered 24 laps and 37,784 physics ticks with no orphan nodes in the last sample. |
| [Rendered source fixtures](validation/operation06/captures.json) | 61 city checks, 16 directional checks, 52 Quay checks and 25 district postcard checks passed. Includes all twelve imported shop group bounds across the two hubs and transformed primitive coverage at three locations. |
| [Additional rendered scenes](validation/operation06/extras.json) | 29 visual checks and four street interaction checks passed. The optional observation tool now selects its camera after each traversal reset and checks camera ownership while recording. |
| [Legacy Windows suite](validation/operation06/legacy.json) | 20 stages and 358 assertions passed on the full rerun. Includes both harbor and exploration, menu switches, equipment, both rigs, asset reimport and a packaged route. |
| [AC Windows release](validation/operation06/repeat06.json) | Pack inspection, cold and warm startup, 73 capped and 73 uncapped Quay assertions, 31 district assertions passed. |
| [Street control experiment](validation/operation06/pair06.json) | 31 active and 26 dormant assertions. No active street work in the control. |
| [Real-time AC soak](validation/operation06/qualified.json) | 204 assertions passed. 604.559 seconds on the traversal clock, 332 block loads and 24 additional crossings, 55,786 supporting probes, no urgent mounts, gaps or missing cells. [Crossings and long frames](validation/operation06/continuity.json) |

Counts overlap across runs. Do not add them as unique features. The soak used a temporary native test entry from the same isolated inputs as the playable export. Tests are excluded from the normal game. The ordinary executable produced during the soak job and the packaged AC repeat are byte-identical. [Pack comparison](validation/operation06/pack-check.json) covers all 310 entries in each export. Two intermediate exports differed only in the compiled Terrain3D menu baker.

## Failures and retests

- The earlier [Windows access violation](validation/operation06/failed-soak.json) at 37.805 seconds had no usable stack. It did not recur in the completed soak or the later flights. The cause remains unresolved.
- The initial [resumed experiment](validation/operation06/resume-attempt.json) failed the Explore button check. Automated Breakwater fixtures now block physical viewport input, while retaining scripted actions, visible-button requirements and the focus-loss assertion. The playable game still handles normal input.
- A [headless trial](validation/operation06/workers.json) logged a Jolt job-limit warning. The four-worker runs completed without that warning. The warning alone does not establish the cause of the crash.
- One legacy run failed “Explore button enters one live session” while the other four session assertions passed. The unmodified rerun passed all five. This intermittent failure warrants continued observation.
- Windows switched from battery to AC during the first dormant route. Only the subsequent complete AC pair is used for agent comparisons. The original capture remains available in the soak report. The [performance report](PERFORMANCE_REPORT.md) includes frame spikes and uncapped variability.

# Operation 05 · Windows verification

[All new evidence](OPERATION_05.md) · [Reproduction](NEXT_SESSION_HANDOVER.md) · [Performance](PERFORMANCE_REPORT.md)

| Check | Outcome | What it exercised |
|---|---|---|
| [Full legacy regression](validation/operation05/legacy.json) | 20 stages, 340 assertions | Import and warm import, title, models, equipment, prototype, showcase, harbor gameplay, weather scene, original and Kestrel rigs, session switching, exploration, Windows release, standalone boot, packaged replay, reimport fixture |
| [Central Quay](validation/operation05/tests.json) | 47 passed | Existing 41 plus six maximum, median and sample-count gates for street and roof contact |
| [Three-district sweep](validation/operation05/tests.json) | 158 passed | Cruise and guard checks, teleported roof probes and actual dive contacts in all 42 wing cells, evicted-anchor recovery, agent sleep and lane yielding |
| [Accelerated stress](validation/operation05/tests.json) | 308 passed | 24 laps, 37,784 physics ticks, 1,580 nodes and 147 resources at first and last lap, no orphan nodes in lap samples |
| [Unbound](validation/operation05/tests.json) | 87 passed | Four headings and camera independence, neutral return, moving dive absorption and release, both hubs with inserted barriers and player crossings, queue spacing, dormancy, streaming drain and near/far wall equality |
| [Packaged Windows tests](validation/operation05/windows.json) | 72 capped Quay, 73 uncapped Quay, 30 districts | Live input, UI, animation, export, independent streaming, rooftop approaches and lane movement |
| [Rendered soak](validation/operation05/soak.json) | 273 passed | 603.226 seconds on the Central Quay route, 23 laps, 21.35 km, 164 activations and zero missing strips |
| [Street recording](validation/operation05/crossing.mp4) | Four passed | Approach, stop, restart and sidewalk reaction in the live scene |
| Blender 4.5.11 LTS | Round trip passed | 25 bones, 18 actions, rebuilt editable source and runtime skin |

## Evidence and scope

The normal Windows executable passed cold and warm startup, and the embedded pack check found 310 entries with the required assets. The instrumented route executables are separate test builds. No test entry, Blender project or legacy model library is required by the normal package. The release job captured its source just before the local implementation commit. Its digest matched the committed game files. The later soak was exported after README changes. The wrapper hashes README.md even though the export excludes it. Both independently built normal executables have identical SHA-256.

The cross-district replay uses movement controls for the measured 2,586.37 m. It crossed 17 boundaries, sampled 10 distinct wing cells, peaked at 48.00 m/s, and had a maximum physics step of 0.8001 m rounded up. Current and 24 m forward foundation queries returned 6,586 hits with zero gaps or missing active cells. There were 44 loads, 32 evictions, a peak of 12 active blocks and no guard mounts. The separate 42-cell landing sweep and barrier tests deliberately reposition the observer between tests.

No original assertion was removed or relaxed. The second contact pass added a 20 mm worst-pair ceiling, a 2 mm median ceiling, and minimum sample counts of 100 walking and 10 running or sprinting. The original gates still apply. Measured zeroes refer to the selected steady-state windows only.

## Problems encountered

- The first visual iteration exposed a large last-contact outlier despite a low sprint median. Widening every gait's acquisition window made running worse. The final solve restricts the wider window to high speed and blends vertical and horizontal support separately.
- A full-turn equivalent angle persisted after stopping. The carrier now normalizes its yaw. The new obstacle test initially broke route ordering by placing one car among other cars. The corrected setup rotates the queue together and checks spacing on both circuits.
- Two typing errors in an early facade pass prevented import. These were fixed before release. A scratch headless import also logged dummy-texture and editor-settings errors. One early headless sequence stopped after the district fixture reported zero failed assertions. The independent repeat returned exit zero from all four scenes. The real Vulkan imports and both Windows export checks ran separately.
- The isolated Material Maker sample failed to export, and the isolated Blender extension raised a shutdown error. See [tool trials](UNBOUND_TOOLS.md). Neither tool forms part of the build.

## Release files

The executable digest is `583dca726f44bec6ae34e7b943c3c626cb4a4606c3437e2a6bbe5e11cbec6de0`. The local `build/Valhalla-Operation05-Win64.zip` is 69,228,357 bytes. Its SHA-256 is `b49e0f100874550de5318d5c64ebb1f6dc21ab4a85f2449fc80016ba156be5e9`. Each of the four files in the ZIP and in the launcher directory was compared with the verified release job. Preserve the DLL and both notice files beside Valhalla.exe.

# Operation 04 · 1 January 2027

[Route guide](OPERATION_04.md) · [Performance report](PERFORMANCE_REPORT.md) · [Reproduction](NEXT_SESSION_HANDOVER.md)

The Windows release under `build/quay-20270101-090429` was built from `bdbe268`. The launcher and ZIP contain that verified normal export. All changes after that revision are tests, documentation and review material. The previous four runtime files and a Git checkpoint were preserved before editing.

| Fixture | Outcome | Scope |
|---|---|---|
| [Existing regression suite](validation/operation04/legacy.json) | 20 stages, 340 assertions passed | Godot import, original models and equipment, prototype, showcase, wet street, harbor, session switching, 53 original rig and 65 Kestrel rig assertions, exploration, Windows release, packaged coastal replay and reimport. Local folder `build/validation/run-wvo8982c`. |
| [Central Quay](validation/operation04/tests.json) | 41 assertions passed | Contact, camera, archive and rooftop checks. The original stride results remain within their prior tolerances. |
| [Fixed-step stress](validation/operation04/tests.json) | 308 assertions passed | 24 Quay return trips, 37,784 physics ticks, 22.29 km. No sustained scene growth or missing local strip. |
| [District sweep](validation/operation04/tests.json) | 158 assertions passed | Controller route followed by individual placements, ground and roof probes and 42 actual 13 m dive approaches. The sweep checks one representative deck per new block, recovery to a fully unloaded roof, queue drainage, idle agent shutdown and yielding. |
| [Rendered inspection](validation/operation04/tests.json) | 25 assertions passed | Landmark guidance on and off, pedestrians and traffic moving in both wings, 14 viewport images. The gallery uses selected observer positions distinct from performance sampling. |
| [Shipping pack and Quay](validation/operation04/windows.json) | Passed | 309 entries, cold and warm launches. The instrumented Quay release passed 72 checks including return to the saved central roof. |
| [Instrumented district export](validation/operation04/windows.json) | 30 assertions passed | Full-speed crossing, portals, verified hub behavior, high gallery and clock roof landings and measured preload coverage. |

The [recording](validation/operation04/Flight.mp4) has 2,346 captured frames verified by FFprobe at 30 FPS. The initial debug print rounded the odd tick count down and reported one fewer frame. The diagnostic now includes the frame at tick zero.

The new route flies with controller actions. It uses no positioning shortcuts during the 2,586 m measured traversal. Peak speed was 48.00 m/s. The longest physics step during route measurements was 0.8001 m rounded up. There were no misses among 6,586 paired current and 24 m forward ground-column probes. These rays sample below street level inside the block foundations. Separate Jolt probes and dives check roof height and landing. The 42-cell sweep deliberately repositions the player between isolated checks. Its guard loads are excluded from the continuous traversal count.

The first headless pedestrian check read a dummy renderer transform. The revised fixture independently checks simulated positions and verifies submitted instance movement when rendering. A first inspection also missed the guide dismissal because synthetic input followed screenshot readback within the same frame. The fixture separates those input frames. Both checks passed in the rendered route. Review led to refined vehicle profiles, clock ribs, dock equipment, portal bracing, arcades and tree placement. The detailed set remains concentrated around the player.

## Delivery integrity

- `build/Breakwater/Valhalla.exe` SHA-256 `c9faaf806a666b22181ddcd63b42195f8dc72ac42f0544c2a7995be05c90d1b3`
- `build/Valhalla-Operation04-Win64.zip` SHA-256 `169b5d299c5fdf3960d263e8be427536de152bfd16d2553536e80d65b25693e1`

All four ZIP members matched the verified release files byte for byte. The archive and executable remain local. Different hardware, every potential roof contact, collisions with cosmetic trim, long-duration streaming across the new wings and independent manual play are unverified. The [local map](validation/operation04/map.html) passed a script check for all seven selection buttons, diagram points and image references.

# Operation 03 · Native validation · 31 December 2026

The current shipping source is `61c2493`. Later commits through `f3c2357` change only capture and test tools. See [gameplay evidence](OPERATION_03.md), [performance measurements](PERFORMANCE_REPORT.md) and [reproduction commands](NEXT_SESSION_HANDOVER.md).

| Coverage | Result | Evidence |
|---|---|---|
| Authoring | Passed | Blender 4.5.11 reimported the new suit with 25 runtime bones and 18 actions. Godot verified the rig and animation contracts. |
| Existing Windows regressions | 20 steps, 340 assertions passed | [Legacy run](validation/operation03/legacy.json) at `3156f29`, before the district-only ventilation and shelter correction. Covers both rig tests, original harbor, equipment, session switching, wet street, exploration, test-only package and asset fixture. No legacy code changed after this run. |
| Central Quay | 41 assertions passed | [Support and interaction](validation/operation03/contact.json) on the corrected district. Includes the original street and roof checks, new terrace, flue, solar rack, HVAC, east camera obstruction, canopy and glazing samples. |
| Simulated stress | 308 assertions passed | [24 round trips](validation/operation03/stress.json), 37,784 physics ticks and 22.29 km. Includes the synthetic pause and held-action flush. No missing local strips, orphan nodes or sustained scene growth. |
| Gameplay capture | 29 assertions passed in each revised lighting mode | [Captured PNG hashes and checks](validation/operation03/capture.json). Mapped suit surfaces, clear coat, sky dimensions, settings transition, sprint, field of view, low flight speed and roof contact. Review included sampled frames of normal and quarter-speed video. The offline comparison page passed a separate script check for 54 paths, navigation, lighting selection and divider state. |
| Final Windows package | Passed | [Paired export](validation/operation03/paired.json) at `f3c2357`. Both startup checks passed, then 72 capped and 73 uncapped route assertions on the same instrumented export. |
| Real-time soak | Passed | [Full trace summary](validation/operation03/soak.json). 273 assertions, 603.192 s of timed traversal, 23 laps. No rejected log entries. A real focus pause restored sprint and the flight continued. The route recorded 21.35 km, zero missing strips and three frames above 33.33 ms. |

## Contacts and interruptions

At the west sidewalk and MARE roof the displayed sole probes showed median horizontal motion per adjacent support pair of 0.00 mm walking (151 pairs each), 0.003 mm running (12 each) and 27.63 / 27.62 mm sprinting (20 each). Worst sampled steady penetration was about 0.10 mm. The new boots maintain the earlier correction. The results do not prove locked feet during rapid turns, steps or uneven ground.

The [two interrupted runs](validation/operation03/interrupted.txt) used an older automation revision. Each lost synthetic sprint during a desktop focus change and missed a landing. The replay now records held actions and reasserts them when necessary. Player pause behavior is unchanged. The stress fixture injects the interruption, checks that pause is visible and requires restored flight before the original landing checks.

A [subsequent 603.205 s run](validation/operation03/audio-interruption.json) handled a real focus pause and completed 23 laps with no failed gameplay assertions. Windows invalidated the audio endpoint and Godot logged a WASAPI buffer error. That run failed the engine-log gate. The next full run used the same settings and validator. The application cannot guarantee seamless hot swapping of audio devices.

## Released files

The shipped four-file set is copied from `build/quay-20261231-212110` to `build/Breakwater`. The clean soak is in `build/quay-20261231-212421`. The [handover](NEXT_SESSION_HANDOVER.md) explains recovery. Test executables stay separate. The two runs have identical source hashes and independently generated EXE hashes. The shipping pack has 302 entries. It requires Kestrel, MARE, PortKit, representative textures and the sky and excludes test scenes, editable Blender sources and legacy models. Each archive member was compared to the launcher copy.

- Valhalla.exe SHA-256 `5e5f6556c3d644e397f6ee10975bb5427a1718fc223aa23ca08873d153b47df1`
- Local `build/Valhalla-Operation03-Win64.zip` SHA-256 `6e552d107ce49a901c8a233eaf87f74d18cdce57cac93d37075c63afae62fe27`

Other GPUs, prolonged idle, every roof or prop approach, independent manual controller testing and other Windows machines remain unverified.

# Operation 02 · 31 December 2026

Implementation `724def1` followed by distant geometry at `778cb76` on `dev/valhalla-breakwater`. The verified before state is `5a5b876`. See [matched screenshots, motion, sampling limitations and video instructions](CENTRAL_QUAY.md), [authoring](BLENDER_PIPELINE.md) and [profile](PERFORMANCE_REPORT.md).

## Tests run on Windows 11

| Run | Result | Reproduction and evidence |
|---|---|---|
| Unmodified baseline | Verified | Fresh release via validate_breakwater.py before editing game files. `build/quay-20261231-121556` includes the unmodified executable and profile. Local recovery branch `checkpoint/op01-5a5b876`. |
| Blender round trip | Passed | Blender 4.5.11 loaded and saved the editable suit, exported the revised GLB and reimported 25 runtime bones and 18 actions. Godot also verified imported ancestry, loops, clip lengths, root and attachments. |
| Harbor, coast and authoring regressions | 20 steps and 340 assertions passed | `python -B tools/validate_phase2.py --release --godot $godot`. Full output under `build/validation/run-6grwooo5`. Includes 41 packaged coastal route assertions and 65 Kestrel checks. |
| Central Quay | 33 checks passed | On the RTX 3050 with fixed simulation, title focus, settings bounds, display navigation, pause/HUD visibility, shader materials, joinery range, walking, running, sprinting, jump returns, foot contact, three vertical ray tests, entering and leaving the loggia, capsule blocking, camera collision, powered flight, rooftop plant collision, dive and landing. `build/central-final/test.log`, `sole.csv`, video and PNGs. |
| Accelerated traversal | 305 assertions passed | 24 round trips and 48 roof landings. 37,984 physics ticks at 60 Hz, or 633.07 simulated seconds. Measured flight windows covered 22,349.36 m. Peak 48 m/s, 165 activations, 161 evictions and zero missing local strips. First and last checkpoints each had 916 nodes, 98 resources and zero orphans. Static allocation rose 11,408 bytes between them. See `build/stress02/stress.log`. No graphics timing inference. |
| Native package and rendered replay | Player launched twice. 149 replay assertions passed including extra laps. | `build/quay-20261231-123310` includes the two startup logs, raw interval CSVs, pack table and run metadata. |

The latest successful legacy runner exercised the final game assets, with no change to the orbit assertion. The optional extended replay logic and a guard for unwritable traces in the new fixture were added independently of that suite. The final headless fixture also passed after the guard. The rendered test runner changes only its own virtual input and isolated profile. The main player package has the normal game entry point and excludes regression scenes.

The integrated suite, fixed-time films and stress checks preceded the additional far-detail mesh. The final archive also passed 31 headless assertions including a vertex-colour, surface-count and LOD parent check in `build/proxy/test.log`. The new mesh is visual only. Its three-dimensional collision still comes from the same two detailed meshes. The second release run exercised the final export. See [the performance report](PERFORMANCE_REPORT.md) for the distinction between both sets of samples.

The extended-run executable contains 269 embedded entries and has SHA-256 `8fd2da061e07c9a35d636042cf9fa48ee42158388c05290f5b71f4041e71a2f6`. Keep the adjacent DLL and two notices. The [benchmark](PERFORMANCE_REPORT.md) separates the matched sample from the additional repeat.

The verified launcher package at `build/Breakwater` comes from `build/quay-20261231-123837`. Both player launches and 71 release replay assertions passed. SHA-256 of the 101,158,464-byte executable is `cda2625b97f5502a32a3f1ed96c188d6fb4e7be6a64cdbd164c248679ba0000c`. The extended test preceded this additional level of detail.

## Debugging record

* The first import timed out before the new Blender source directory had its own .gdignore. Windows also denied cleanup of the loaded debug extension in that disposable run. Added the import exclusion, retaining the GLB under world. Subsequent fresh Vulkan imports succeeded. An intermediate headless import printed two dummy-renderer texture lookup errors. Use the pinned Vulkan import for qualification.
* The orbit cascade assertion failed once during concurrent recording. With no parallel graphics capture it passed on the same assertion. Timing contention is a possible cause. It has not been isolated experimentally.
* The first new fixture used the shared shutdown routine without assigning its viewport. The baseline data and captures were saved, then a null viewport error appeared at exit. The fixture now assigns the viewport. The separate unmodified package baseline passed cleanly.
* Corrected two fixture issues discovered in development. Live focus recovery had resumed a deliberate pause during a check. It is now disabled during that assertion. Normalized the blended ankle basis before quaternion conversion. The fixed-step and rendered gameplay replays subsequently ran without those errors.
* No separate ten-minute real-time soak, second machine, exhaustive facade or per-foot geometry sweep, or comparison of alternate presets was completed in this operation. Test outcomes support this block and route only.

## Historical baseline

# Breakwater verification · 30 December 2026

The Windows package passed startup and the separate release replay passed 71 assertions. The accelerated traversal passed 305 assertions. The playable checkpoint covers one district. Long rendered sessions, other PCs, directional foot planting and an expanded streaming world still need validation.

## Reproduce

Use [the handover commands](NEXT_SESSION_HANDOVER.md) and [Blender export instructions](BLENDER_PIPELINE.md). The saved baseline is `e4480b2`, integration is `561fcca` and the final roof and replay changes are in `3b271a7`. The raw package report records the parent commit and its dirty working tree because the tests preceded the implementation commit. The package digest below identifies the exact executable tested.

The Windows 11 machine ran Godot 4.4.1 official 49a5bc7b6, Forward+ on Vulkan with Jolt and the existing Terrain3D 1.0.2 extension. The [performance report](PERFORMANCE_REPORT.md) gives the hardware and graphics configuration. Git 2.56.0.windows.4, LFS 3.8.1, authenticated GitHub CLI 2.108.0 and Python 3.15.1 were checked. MSVC 19.51.36260 and Windows SDK 10.0.26100.0 compiled, linked and ran a native probe that reported 12 logical processors. The Unreal 5.9.0 NullRHI Python probe resolved ten feature classes in a disposable project. See [engine decision](ENGINE_DECISION.md) for its scope and earlier failed projectless invocations.

## Regression runs

| Run | Checks | Observations |
|---|---:|---|
| Restored Phase 2 | 234 | Imported models 25, equipment 15, prototype 24, showcase 24, gold master 40, fitting rig 53, session switch 5, exploration 41 and disposable asset 7. Import, warm start, title, wet-street decal and reimport checks also succeeded. |
| Integrated release suite | 340 | All 20 steps succeeded. Repeated the original 234, added 65 rig checks and ran a 41-check temporary Windows coastal replay. After ten harbor resets the counters remained at 2,176 nodes, 217 resources and zero orphans. The later roof and launcher edits were outside the legacy scenes. |
| Final player package | 2 launches | Fresh profile and warm restart both ran 180 frames and exited 0. Time to the ready marker was 6.680 s and 1.482 s respectively. An independent launch via Play-Valhalla.cmd reached the marker after correcting batch line endings. |
| Final Windows release replay | 71 | Two laps, four roof contacts, 1,599.98 m of measured travel, peak 48.00 m/s. Seventeen detail activations, 13 evictions and zero missing local strips. Both checkpoints had 904 nodes, 81 resources and no orphan nodes. |
| Isolated fixed-step stress | 305 | 24 round trips, 48 landings, 37,984 ticks at 60 Hz, 633.07 simulated seconds and 22,349.36 m in measured windows. 165 activations, 161 evictions and zero missing local strips. First and last lap had 904 nodes, 81 resources and zero orphans. Static allocation increased by 251,000 bytes between those samples. |

The [Windows replay](../tests/breakwater.gd) uses the district scene with deterministic action injection and isolates live mouse and keyboard events during the route. It verifies the live title, 17 distinct action mappings, animated hand movement, sprint, launch, banking, hover braking, dive and pull-out, landing and recovery. It also exercises pause ownership, camera and audio preferences, invalid display values, resident rooftop equipment and recovery to the last safe roof. This leaves manual input feel, audio balance and long-term controller comfort for human review.

## Art and build integrity

Blender 4.5.11 LTS opened the source and exported the skin using its background Python API. A live Blender MCP connection was unavailable. The user extension cache warning did not prevent saving. The [source](../art/hero/Kestrel.blend) has 25 runtime bones, eight control bones and 18 actions. Two exports produced the same [runtime GLB](../assets/character/Kestrel.glb) digest and passed reimport. The project also checks the imported skeleton, loops, action timing, scale and sockets.

| File | SHA-256 |
|---|---|
| Kestrel.blend | `01DDE2A90EC820860BC631F2D8D4AD6246DC12729D72AAD19AFD0317D684A88C` |
| Kestrel.glb | `0751FEC23B9740164D5660C56BDF363EBE1E776488C78F911056F047CDB70D91` |
| Valhalla.exe, 99,693,632 bytes | `D6EAD634FE9E56E9D5E1ECD59B1FA2EAD884A1060EE6634045A2180FE1D80EF6` |

The [packager](../tools/validate_breakwater.py) filters the source tree before import. Its player pack listing contains 261 entries, including the original Kestrel skin and excluding tests and unverified legacy art. The separate legacy package is an internal regression fixture. The four files in `build/Breakwater` were checked against the validated output. Keep the extension DLL and both notices with the executable.

[Title](validation/breakwater-title.png) · [street](validation/breakwater-street.png) · [flight](validation/breakwater-flight.png) · [impact](validation/breakwater-impact.png) · [settled roof](validation/breakwater-roof.png)

The five images are direct captures from the final release replay. The review found washed-out materials, a visor detail wrapping behind the head, coarse foliage and an 11 cm deck offset that hid the boots. Revised lighting, suit, trees and roof contact were recaptured. Repeated skyline silhouettes, rigid glove shapes and some gaps in decorative collision remain visible or reachable.

## Issues found and remaining coverage

* An early replay was sensitive to live input. One early recovery assertion also failed. The final harness logs the stored anchor and recovered position separately. Both passed on the final rendered and accelerated runs. The earlier recovery failure has no confirmed cause.
* Accelerated shutdown initially left three audio generator playback objects. Waiting 220 ms in wall time for the mixer removed the ObjectDB warnings. A verbose headless exit still reports one unclaimed static StringName, `servers`. The stable node counts alone cannot establish leak freedom.
* A stress trial during a concurrent export logged Jolt job-pool saturation and a worst detail activation of 14.864 ms. The isolated rerun showed no Jolt warning and a 1.338 ms maximum. The Windows replay recorded 1.385 ms. Only the rendered run contributes FPS figures.
* The fixed-step run exercises over ten minutes of simulation. A ten-minute real-time rendered soak, deliberate delayed disk reads, city preset comparisons, multiple districts and a second device remain open. The current streamer evicts detail only and keeps the district's physical support resident.

Raw local evidence is in `build/phase2-baseline.json`, `build/post-regression.json`, `build/quay-20261230-224354`, `build/stress-roof.log` and `build/stress-solo.log`. Generated builds and full machine-specific logs stay outside version control.

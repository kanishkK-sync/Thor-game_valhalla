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

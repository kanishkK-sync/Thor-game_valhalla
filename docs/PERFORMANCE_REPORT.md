# Operation 07 · Cinematic Metropolis

**The final district run met the average target and missed the 1% low target.** District median physics increased from 1.532 to 1.697 ms relative to the fresh 06 control. The endurance run completed with no gameplay errors, but stuttering prevents a stable-60 claim. Use these results as a development checkpoint.

[Original control](validation/operation07/before.json) · [Release](validation/operation07/release.json) · [Paired agent experiment and rejected soak](validation/operation07/attempt.json) · [Full repeat soak](validation/operation07/retry.json) · [Long frames and crossings](validation/operation07/continuity.json) · [Graphics comparisons](OPERATION_07_RENDERING.md)

### Measured frame delivery

Godot 4.4.1 Vulkan Forward+ on the RTX 3050 Laptop 4 GB, AC, Balanced at 1920 × 1080 with 90% internal 3D scale. The previous branch tip was exported again before edits. Final measurements use the unchanged input routes, with no external video recorder. The short Quay test keeps its built-in shot sequence. The other trials measure gameplay. Quay and district profiles cover their defined windows. The soak continuously includes approaches. The 1% low equals 1,000 divided by the mean of the slowest 1% of frames. Times are milliseconds. All frames, including pauses, remain in the tables.

| Version and route | Avg FPS | 1% low | p50 | p95 | p99 | Worst | >33.33 ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| 06 Quay | 60.24 | 52.73 | 16.667 | 17.036 | 17.390 | 27.075 | 0 |
| 07 Quay | 60.21 | 48.76 | 16.663 | 17.170 | 17.487 | 34.129 | 2 |
| 06 uncapped | 211.39 | 128.62 | 4.698 | 5.602 | 6.158 | 19.947 | 0 |
| 07 uncapped | 194.67 | 94.88 | 5.078 | 6.447 | 7.222 | 53.644 | 1 |
| 06 districts | 60.16 | 55.72 | 16.671 | 17.251 | 17.680 | 19.122 | 0 |
| 07 districts | 60.16 | 52.93 | 16.662 | 17.131 | 17.696 | 43.178 | 1 |
| 07 active | 60.19 | 54.67 | 16.664 | 17.128 | 17.616 | 32.282 | 0 |
| 07 dormant | 60.16 | 53.97 | 16.663 | 17.256 | 17.721 | 32.251 | 0 |
| 07 soak | 59.40 | 27.17 | 16.666 | 17.305 | 18.241 | 964.828 | 35 |

### Rendering and memory

| Route | Process | Physics | Render CPU | GPU | Draws | CPU share | Working set | Renderer | Device |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 06 Quay | 3.269 | 1.129 | 0.607 | 4.087 | 275 | 2.99% | 891 | 300 | 1476 |
| 07 Quay | 4.764 | 1.359 | 0.875 | 4.557 | 325 | 3.57% | 921 | 306 | 1823 |
| 06 uncapped | 5.400 | 0.966 | 0.646 | 4.143 | 273 | 8.77% | 969 | 302 | — |
| 07 uncapped | 6.915 | 1.792 | 1.112 | 4.427 | 324 | 8.49% | 931 | 306 | 1814 |
| 06 districts | 4.652 | 1.532 | 0.825 | 3.895 | 258 | 3.10% | 883 | 299 | 1439 |
| 07 districts | 4.815 | 1.697 | 0.905 | 4.182 | 303 | 3.32% | 917 | 304 | 1217 |
| 07 active | 4.101 | 1.420 | 0.720 | 4.765 | 303 | 2.79% | 944 | 304 | 796 |
| 07 dormant | 3.983 | 1.511 | 0.738 | 4.795 | 303 | 3.11% | 902 | 304 | 1273 |
| 07 soak | 5.346 | 1.801 | 0.949 | 4.859 | 379 | 3.41% | 917 | 306 | 1786 |


The first four timing columns in the second table are medians. Draws are median calls per frame. CPU share is the game’s fraction of machine capacity. The final three columns are peak MiB for the process working set, renderer counters and sampled device-wide memory. The latter includes unrelated GPU users and can miss peaks. The dash means the NVIDIA sampler returned no complete records. [Raw compressed traces](validation/operation07/) use prefixes before, release, attempt and retry.

A separate 07 district pass in the combined attempt averaged 60.16 FPS with a 55.94 low, p95 17.137 and median physics 1.352. Its uncapped Quay averaged 209.44. A subsequent audio error failed the overall job. The tables use the final separate release results for those routes. The extra city detail increased median district draws by 45 and GPU time by 0.287 ms against the fresh baseline. The previous historical 06 result was 1.251 ms district physics and a 55.10 low. These runs do not establish a performance improvement.

### Agents and streaming

The active and dormant entries are the two individually successful experiment checks in the combined attempt. Both precede the WASAPI error in the later endurance phase. The active circuit recorded 165,438 µs over 1,184 updates, about 0.140 ms per active tick including movement, queries and pose submission. Treat the active versus dormant physics difference as run variation. Dormant simulation cannot cost negative time.

The final short district route measured 2,586 m at up to 48 m/s. Across 17 seams and 6,586 probes it recorded 44 loads, 32 evictions, a 12-cell peak and a maximum 1.491 ms mount. The repeat soak recorded 332 loads, 25,181 shapes, 57.072 ms in shape setup, 237.916 ms batching, 45.769 ms publishing, 499.437 ms packing and a 3.947 ms worst mount. Those totals span the run and worker time may overlap. Reused shape resources and skipped scans are tracked separately. There were 33,894 skipped scans. The street circuits ran 18,824 updates, 147,734 walker and 112,944 vehicle rays, peak 18 queries per tick. Total agent work was 2,866.189 ms including 214.965 ms pedestrian queries, 255.696 ms vehicle queries and 103.271 ms proximity work. These counters do not isolate all engine allocations.

### Investigation of long frames

The [06 trace](validation/operation06/qualified-soak.csv.gz) contains a 101.701 ms frame at about 152.88 s in low flight. The two samples before and after hold six cells, 80 activations, 1,758 nodes and 170 resources. GPU time was 4.418 ms and render CPU 0.818 ms. There is no evidence there of a new load. A single Godot counter sample cannot establish the cause.

The combined 07 attempt reached 604.575 s and 24 crossings. It recorded four long frames, worst 45.512 ms, 60.00 average and 52.48 low, and **failed** due to an invalidated Windows audio endpoint. It is included to document variability. The independent repeat passed all functional checks. Its uninterrupted 36,131-frame trace lasted 608.258 s. Thirty-five intervals exceeded 33.33 ms, including a cluster near 196–198 s and six near half a second each around 348–351 s. The latter kept eight cells, 188 loads, 222 resources and approximately 4.8 ms reported GPU time. The worst interval occurred on approach at 434.4 s with the game focused. Last mount age was 3.000 s, last agent update 73 µs and reported GPU time 4.195 ms. Every long-frame log showed focus and at least 149 ms since the last mount. This argues against synchronous district publication as the immediate cause. It does not isolate OS scheduling, paging, driver waits or other main-thread work.

The 15–25%, 45–55% and 85–95% process-sample windows had median resident sizes of 913, 315 and 170 MiB. Device-wide sample medians were 826, 1,049 and 1,306 MiB. Renderer memory peaked near 306 MiB and ended near 302 MiB. Both sides repeatedly returned to 2,007 and 2,033 nodes with zero orphans. There is no runaway scene growth in those samples. The sharp working-set contraction warrants investigation. Capture a Windows scheduling, disk, page-fault and presentation trace alongside the same replay before changing the scheduler. A single snapshot of free memory after a run cannot prove memory pressure caused the pauses.

# Operation 06 · Windows measurements

Godot 4.4.1 Forward+ on the RTX 3050 Laptop 4 GB, 1920 × 1080 viewport, Balanced 90% internal scale. The title client can report 1920 × 1055. The capped route uses VSync and a 60 FPS limit. Test exports and normal releases share game inputs. Figures below use monitor medians for CPU and GPU and the reciprocal mean of the slowest 1% of frame times for lows. Monitor samples span multiple frames. Neither the CPU process column nor the GPU column can be summed with physics to reconstruct total frame time.

## Consecutive AC runs

[Original 05](validation/operation06/repeat05.json) · [Packaged 06](validation/operation06/repeat06.json) · [05 district frames](validation/operation06/repeat05-districts.csv.gz) · [06 district frames](validation/operation06/repeat06-districts.csv.gz)

| District flight | Operation 05 | Operation 06 |
| --- | ---: | ---: |
| Frames / seconds | 3,711 / 61.686 | 3,711 / 61.685 |
| Average FPS / 1% low | 60.159 / 51.817 | 60.160 / 55.102 |
| Frame p50 / p95 / p99 ms | 16.667 / 17.178 / 18.158 | 16.657 / 17.115 / 17.458 |
| Worst frame ms / frames over 33.33 ms | 21.714 / 0 | 32.137 / 0 |
| Process / physics ms | 3.234 / 1.707 | 3.703 / 1.251 |
| Render CPU / GPU ms | 0.641 / 4.778 | 0.628 / 4.392 |
| Worst cell mount ms | 3.998 | 1.869 |
| Median draw calls | 250 | 258 |
| Process peak working set MiB | 908 | 885 |
| Device-wide sampled peak MiB | 1,036 | 1,154 |
| Process share of machine CPU | 2.83% | 2.59% |

The same 2,586 m itinerary made 44 loads, 32 evictions, 17 seam crossings and 6,586 support probes per version. Median physics fell 26.7% and p99 improved. Process time rose 0.469 ms and the worst individual frame was longer. Normal prefetch publication now occurs once per rendered frame while the emergency collision guard stays in physics. This transfers some cost between monitors. Worst mount timing still includes construction and publication. A [separate AC run](validation/operation06/release06.json) gave 60.160 FPS, a 56.830 FPS low, 1.201 ms physics and 1.367 ms worst mount.

| Central Quay capped | Operation 05 | Operation 06 |
| --- | ---: | ---: |
| Average FPS / 1% low | 60.236 / 52.378 | 60.233 / 52.629 |
| Frame p95 / p99 ms | 17.007 / 17.354 | 16.985 / 17.231 |
| Process / physics ms | 3.881 / 1.189 | 3.265 / 0.928 |
| Render CPU / GPU ms | 0.710 / 4.839 | 0.620 / 4.720 |

## Agent and mounting costs

[05 instrumented pair](validation/operation06/pair05.json) · [06 AC pair](validation/operation06/pair06.json) · [Active frames](validation/operation06/pair06-active.csv.gz) · [Dormant frames](validation/operation06/pair06-dormant.csv.gz)

| Cumulative work for 1,184 active ticks | 05 | 06 |
| --- | ---: | ---: |
| Pedestrian rays / time ms | 37,888 / 41.534 | 10,242 / 13.509 |
| Vehicle rays / time ms | 7,158 / 15.281 | 7,104 / 15.838 |
| Proximity ms | 14.289 | 3.961 |
| Path, pose, submission and timer remainder ms | 209.863 | 97.705 |
| Total agent ms | 280.967 | 131.013 |
| Shapes installed / time ms | 3,011 / 20.262 | 3,103 / 6.651 |
| Batch assembly / scene publication ms | 62.433 / 7.823 | 22.677 / 4.496 |

Remaining path and pose work dominates. Total agent time fell 53.4%. Vehicle query cost rose slightly. Packing used another 45.821 ms of accumulated worker time, overlapping other work. The active flight reused 4,351 distance scans with a peak of 18 agent queries per tick. Median 06 physics was 1.289 ms active versus 1.217 ms dormant. The original pair measured 2.187 versus 1.631 ms under noisier conditions. Controls omit agents only in the isolated experiment. The route monitor difference includes scheduling and frame variation.

## Ten-minute real-time traversal

[Combined job](validation/operation06/qualified.json) · [All frames](validation/operation06/qualified-soak.csv.gz) · [Process](validation/operation06/qualified-soak-process.csv.gz) · [Device](validation/operation06/qualified-soak-device.csv.gz) · [Crossings and slow frames](validation/operation06/continuity.json)

The AC soak covered 22.053 km over 604.559 seconds including approaches, both occupied circuits and 24 extra crossings. It recorded 36,270 frame intervals covering 604.543 s at **59.996 FPS**, 51.064 FPS 1% low, 16.665 / 17.102 / 17.551 ms p50 / p95 / p99. Nine frames exceeded 33.33 ms. The longest was 101.701 ms during low flight at 152.88 s. Its physics monitor read 1.571 ms and GPU monitor 4.42 ms. No single mount exceeded 1.715 ms. The trace does not establish the source of that stall. Four focus interruptions were handled by the test replay and retained in the timing.

Median process / physics / render CPU / GPU were 4.005 / 1.452 / 0.773 / 5.079 ms. Process CPU share was 3.87%. Peak process working set was 953 MiB. Device samples peaked at 1,976 MiB including other applications. There were 332 loads, 23,899 shapes, 33,892 skipped scans and 18,824 active ticks. Every crossing report showed zero orphan nodes. The first combined job's short comparisons ran on battery or across a power transition and are excluded from the AC comparisons.

## Uncapped variability

These Quay samples used no engine FPS limit or VSync. Background GPU activity varied. The labels indicate the run order and do not imply an exclusive GPU.

| Windows AC sample | FPS | 1% low | p95 / p99 ms | Median GPU ms |
| --- | ---: | ---: | ---: | ---: |
| [05 initial baseline](validation/operation06/baseline.json) | 214.845 | 153.831 | 5.461 / 5.819 | 4.136 |
| [06 first AC](validation/operation06/release06.json) | 129.316 | 61.274 | 12.923 / 14.353 | 5.307 |
| [05 repeat](validation/operation06/repeat05.json) | 214.666 | 147.314 | 5.486 / 5.734 | 4.133 |
| [06 repeat](validation/operation06/repeat06.json) | 103.355 | 62.036 | 11.720 / 12.552 | 7.163 |
| [05 additional](validation/operation06/uncap05.json) | 103.829 | 70.268 | 11.700 / 12.212 | 7.197 |
| [06 additional](validation/operation06/uncap06.json) | 205.796 | 86.993 | 5.679 / 9.853 | 4.222 |
| [06 final](validation/operation06/idle06.json) | 205.693 | 130.754 | 5.894 / 6.367 | 4.248 |

The device reported 44% utilization after the first consecutive comparison and 0% before the final rerun. Both versions produced runs near 104 FPS. Comparing the initial 05 run to the final 06 run, uncapped average and lows were down 4.3% and 15.0% respectively. The faster 06 samples still show headroom, but this is a remaining concern. No universal 60 FPS guarantee is implied. The timing CSVs in the evidence directory include all completed comparisons, including the mixed-power job.

# Operation 05 · Unbound on Windows

[Release data](validation/operation05/windows.json) · [Quay trace](validation/operation05/quay.csv.gz) · [District trace](validation/operation05/districts.csv.gz) · [Uncapped trace](validation/operation05/uncapped.csv.gz) · [Operation 04 reference](validation/operation04/windows.json)

The instrumented Windows exports ran on the RTX 3050 Laptop GPU with 4 GB VRAM using Godot 4.4.1, Forward+ and Vulkan. Balanced uses a 1920 × 1080 viewport, 90% internal scale, nominally 1728 × 972. The Quay log reports a 1920 × 1055 client area. The capped runs used 60 FPS and VSync. Measurements cover the scripted street, skyline, flight and roof intervals. They exclude load time, the screenshot gallery and menu dwell. The two releases have the same number of measured samples in each capped phase.

| Route | Frames | Mean FPS | 1% low | p50 ms | p95 ms | p99 ms | Worst ms | >33 ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 04 Quay | 2,629 | 60.22 | 52.20 | 16.666 | 16.949 | 17.192 | 30.777 | 0 |
| 05 Quay | 2,629 | 60.24 | 53.56 | 16.660 | 16.947 | 17.195 | 26.684 | 0 |
| 04 districts | 3,711 | 60.16 | 53.74 | 16.666 | 16.984 | 17.876 | 19.925 | 0 |
| 05 districts | 3,711 | 60.16 | 51.73 | 16.668 | 17.306 | 18.431 | 20.715 | 0 |
| 05 Quay, uncapped | 7,731 | 210.61 | 136.74 | 4.737 | 5.757 | 6.141 | 18.753 | 0 |

## Where the time went

- On the Quay the median GPU interval fell from 5.27 to 4.85 ms. The median physics interval fell from 1.11 to 0.95 ms. Draws rose from 262 to 267. Cold and warm ready messages arrived at 9.574 s and 1.973 s. The matched run started after the headless stress phase and near the end of the separate headless fixture checks.
- Across the districts, GPU time fell from 5.24 to 4.76 ms. Median physics time rose from 1.62 to 2.05 ms and draws from 240 to 250. The busiest streaming mount took 2.944 ms versus 2.293 ms in 04. That timer covers main-thread assembly of one cell, excluding asynchronous generation. The district 1% low fell 2.01 FPS and p95 increased 0.322 ms. New solid geometry, controller reactions and physics queries warrant profiling separately. One paired sample cannot assign a cause.
- The device sampler recorded peaks of 1,327 MiB on Quay and 817 MiB across districts. These include other processes. Renderer memory and process memory counters have separate scopes. Never add them to these figures.
- The uncapped run used the same instrumented Quay executable with VSync off and FPS limit zero. Its frame-counted holds finish faster, so this is a headroom check only. A separate offline Blender extension probe overlapped part of that run. No uncapped district result was taken.
- Resource work included caching immutable box shapes by exact size, reusing primitive arrays while baking agents, optimizing their indices for cache locality, sharing wall shading across levels of detail and using the existing instance groups for new architecture. The shape dictionary retains a finite set of block sizes. Eviction releases block bodies and detail meshes.

The capped averages meet the 60 FPS target on these routes. Individual frames exceed 16.67 ms. Allow for power state, driver cache, scene order, background load and run-to-run variability. The next useful comparison is the same flight with pedestrian clearance queries and the extra supports timed independently.

## Ten-minute rendered soak

[Soak report and lap markers](validation/operation05/soak.json) · [Raw frame intervals](validation/operation05/soak.csv.gz)

The real-time Windows release test ran 23 laps in **603.226 seconds** on the Central Quay loop, with live graphics and the same 1080p Balanced preset. The route made 164 activations and 160 evictions over 21.352 km of repeated travel, with zero missing strips. At every lap boundary the log recorded 1,580 nodes, 147 resources, four active strips and no orphan nodes. The longest strip activation took 2.686 ms.

Timing data includes 31,228 frames across 519.402 seconds of labeled intervals. The route keeps rendering during transitions between those intervals. The total lap time comes from the monotonic clock in the game. The recorded phases averaged 60.12 FPS, 52.17 FPS 1% low, 16.664 ms p50, 17.102 ms p95 and 17.500 ms p99. The worst recorded interval was 28.843 ms. No recorded interval exceeded 33 ms. GPU time was 4.675 ms at the median. The NVIDIA sampler reported a device-wide high of 1,564 MiB in 1,205 samples.

The prolonged test exercises repeated transitions and roof landings in the central district. The two adjacent circuits were tested separately on a shorter cross-city route. Sustained crowd performance for ten uninterrupted minutes remains unmeasured.

# Operation 04 · District streaming · 1 January 2027

[Windows metrics](validation/operation04/windows.json) · [Original route trace](validation/operation04/quay.csv.gz) · [District trace](validation/operation04/districts.csv.gz)

Godot 4.4.1 on Windows, Vulkan Forward+, NVIDIA RTX 3050 Laptop GPU with 4 GB. Both instrumented Windows release exports used a 1920 × 1080 viewport on Balanced, 90% internal resolution (nominally 1728 × 972), 60 FPS limit and VSync. Windows reported a 1920 × 1055 client area with viewport stretch. Build and import began on battery. Windows reported external power during the Quay return flight, before and during the district run, and after the tests. An earlier battery-powered editor capture showed approximately 33 ms frame intervals. The measurements below cannot establish battery performance. Fixed-step images and headless checks are excluded.

| Route | Samples | Recorded s | Mean FPS | 1% low | p95 / p99 ms | Worst ms | Over 33.33 ms | GPU median ms |
|---|---:|---:|---:|---:|---|---:|---:|---:|
| Operation 03 Quay | 2,629 | 43.64 | 60.24 | 51.27 | 17.319 / 18.012 | 26.895 | 0 | 4.70 |
| Operation 04 Quay | 2,629 | 43.65 | 60.22 | 52.20 | 16.949 / 17.192 | 30.777 | 0 | 5.27 |
| Operation 04 across districts | 3,711 | 61.69 | 60.16 | 53.74 | 16.984 / 17.876 | 19.925 | 0 | 5.24 |

In the original route the median draw count rose from 241 to 262, the GPU median rose by 0.57 ms and the longest frame increased by 3.882 ms. The capped average remained very close. The new route's flight segment alone averaged 60.11 FPS over 3,293 frames, with p95 16.995 ms. Individual frames exceeded the 16.67 ms budget. The averages include short segment starts, so values slightly above the limiter can occur. These single runs do not establish a locked 60 FPS.

## Streaming cost and scope

The district route took 89.88 s including startup, transitions and landings. Its timed sections cover street, flight, roof and skyline. Frame time is callback-to-callback, and 1% low is 1,000 divided by the mean of the slowest rounded 1% of those frame times. Street, flight, roof and skyline sample windows use the same collection method as the older route. For the new test the cells and activations columns track outer district bodies. The original trace tracks Quay detail strips.

Peak active outer cells were 12 of 42. The slowest observed main-thread mount took 2.293 ms, including collision setup and rendering nodes. This excludes worker time, subsequent GPU work and idle proxy memory. There were 44 mounts, 32 evictions and zero guard loads in continuous movement. The observers recorded 17 address changes across 10 distinct outer cells, with no missing current cell or unsupported ground probe.

| Metric | Quay | Districts |
|---|---:|---:|
| Process peak working set, MiB | 926.6 | 1,035.0 |
| Renderer allocation peak, MiB | 298.9 | 298.1 |
| NVIDIA whole-device sampled peak, MiB | 1,965 | 1,448 |
| Peak draws | 457 | 480 |

The NVIDIA readings sample the entire GPU every 500 ms. They include unrelated processes. This operation measured capped play and ran a separate fixed-step stress check. It did not repeat Operation 03's uncapped or ten-minute real-time profiles.

# Operation 03 · Windows release · 31 December 2026

Godot 4.4.1 Forward+, Vulkan, RTX 3050 Laptop GPU with 4 GB. Release tests at `f3c2357` used the 1920 × 1080 viewport, Balanced preset, 0.90 internal 3D scale (nominally 1728 × 972) and isolated profiles. The desktop window client measured 1920 × 1055 with viewport stretching. This distinguishes viewport resolution from physical presentation. The paired runs share one instrumented release executable. The shipping export has its own startup checks and excludes the tests.

| Run | Frames | Sampled s | Mean FPS | 1% low | p50 / p95 / p99 ms | Max ms | Over 33.33 ms | GPU median ms | Whole GPU peak MiB |
|---|---:|---:|---:|---:|---|---:|---:|---:|---:|
| Operation 02 capped | 2,649 | 43.98 | 60.24 | 52.54 | 16.668 / 17.190 / 17.475 | 27.183 | 0 | 4.74 | 1374 |
| Operation 03 capped | 2,629 | 43.64 | 60.24 | 51.27 | 16.672 / 17.319 / 18.012 | 26.895 | 0 | 4.70 | 1406 |
| Operation 03 uncapped | 7,826 | 36.69 | 213.32 | 146.27 | 4.687 / 5.640 / 6.068 | 18.337 | 0 | 4.14 | n/a |
| Operation 03 soak | 31,226 | 519.38 | 60.12 | 50.08 | 16.672 / 17.294 / 18.085 | 45.770 | 3 | 4.71 | 2162 |

The short capped mean matched Operation 02 to two decimals. Relative to that baseline p95 rose 0.129 ms, p99 rose 0.537 ms and 1% low fell 1.27 FPS. Worst frame time fell 0.288 ms. Those are single runs with different visual workloads and movement tuning. They do not establish a repeatable improvement in pacing. The 60 FPS target is an average here. A locked frame rate is not demonstrated. Uncapped throughput measures this scene with both the engine limit and VSync disabled. It does not predict all other scenes or heavy GPU settings.

## Segment detail

Each cell gives mean FPS, p95 frame time in ms, median viewport GPU time in ms and median draw count.

| Section | Capped | Uncapped | Soak |
|---|---|---|---|
| Street | 60.89 / 17.44 / 4.80 / 411 | 184.22 / 6.26 / 4.93 / 411 | 60.52 / 17.13 / 4.74 / 411 |
| Skyline | 60.96 / 17.25 / 5.01 / 236 | 203.62 / 5.75 / 4.41 / 234 | 60.48 / 17.01 / 5.06 / 236 |
| Flight | 60.05 / 17.34 / 4.63 / 241 | 214.44 / 5.61 / 4.11 / 243 | 60.04 / 17.29 / 4.69 / 247 |
| Roof | 60.83 / 17.17 / 4.70 / 261 | 207.22 / 5.66 / 4.35 / 261 | 60.66 / 17.34 / 4.76 / 261 |

## Measurement notes

- The soak repeated 23 complete return trips over 603.192 real seconds. The timer starts after warm-up and the initial movement sequence. Rows are recorded during named segments. Some launch, transition, idle and capture intervals are outside those windows. Reported sample seconds differ from the wall clock. Fixed-rate movies and headless stress tests are excluded.
- Frame intervals come from the Godot process callback. Mean FPS is 1000 divided by mean milliseconds. The 1% low uses the mean of the slowest rounded 1% of those intervals. GPU times are Godot viewport counters. Some driver and presentation costs are outside them.
- Capped and uncapped renderer allocation peaks were 299.0 and 301.3 MiB. Peak process working sets were 893.0, 959.8 and 880.6 MiB for capped, uncapped and soak. NVIDIA telemetry is sampled at 500 ms for the whole GPU, including other processes. The short uncapped NVIDIA file did not flush a complete record. There is no whole-device peak for that run.
- On the shipped pair's executable, the title reported ready at 6.215 s on first launch with an isolated profile and 1.676 s on repeat. Shader and driver caches can differ. The executable is 126,665,056 bytes.
- Development samples before the final roof corrections measured 60.24 FPS capped and 176.16 FPS uncapped. A 133.705 ms frame immediately followed the switch out of VSync. The runner now configures the limit before title warm-up. All measured samples were retained in each run. The two older interrupted replay attempts and [the Windows audio incident](validation/operation03/audio-interruption.json) are documented in [the test report](TEST_REPORT.md).

[Paired metrics](validation/operation03/paired.json) · [Soak metrics](validation/operation03/soak.json) · [Capped CSV](validation/operation03/capped.csv.gz) · [Uncapped CSV](validation/operation03/uncapped.csv.gz) · [Soak CSV](validation/operation03/soak.csv.gz) · [Operation 02 metrics](validation/operation02/final-metrics.json)

# Operation 02 · 31 December 2026

## Final package · 778cb76

The final pass adds a single-surface level of detail beyond 115 m. Same release route and settings. [Raw summary](validation/operation02/final-metrics.json) and local `build/quay-20261231-123837` include the new run. The release test lasted 74.39 s including startup and captures. The title became ready after 6.268 s on a fresh profile and 2.064 s on a warm restart.

| Segment | Frames | Seconds | Mean FPS | 1% low | p50 / p95 / p99 ms | Max ms | Above 33.33 ms | Viewport CPU / GPU ms | Median draws / objects |
|---|---:|---:|---:|---:|---|---:|---:|---|---|
| Street | 134 | 2.20 | 60.89 | 56.15 | 16.668 / 17.256 / 17.542 | 17.811 | 0 | 0.66 / 5.00 | 341.0 / 441.0 |
| Skyline | 124 | 2.03 | 60.96 | 57.61 | 16.660 / 17.106 / 17.295 | 17.359 | 0 | 0.56 / 4.95 | 210.0 / 264.0 |
| Flight | 2035 | 33.89 | 60.05 | 51.44 | 16.669 / 17.177 / 17.504 | 27.183 | 0 | 0.63 / 4.66 | 221.0 / 263.0 |
| Roof | 356 | 5.85 | 60.82 | 56.58 | 16.669 / 17.253 / 17.475 | 17.859 | 0 | 0.62 / 4.76 | 241.5 / 318.5 |
| All | 2649 | 43.98 | 60.24 | 52.54 | 16.668 / 17.190 / 17.475 | 27.183 | 0 | 0.62 / 4.74 | 221.0 / 265.0 |

Median process and physics samples were 3.69 and 1.28 ms. Peak process working set was 898.7 MiB. The whole GPU peaked at 1374 MiB including the desktop. Peak draws were 341, with up to 441 objects and 927 nodes. `QUAY_ROUTE metres=1599.97847788408 peak_speed=48.0000190734863 step=0.91666793823242 missing=0 adds=17 evictions=13 worst_activate_us=1675`.

The average matched the fresh reference to two decimals. The 1% low fell 0.62 FPS, p95 increased 0.201 ms and p99 increased 0.213 ms. The slowest measured interval was 27.183 ms. Both samples exceeded the strict 16.67 ms target at p95. The final route had 39 more median draws than Operation 01, 11 fewer than the first Operation 02 build and the same 341-draw street peak as the first revision. Peak process working set increased by 89.3 MiB relative to Operation 01. Both final lap checks recorded 917 nodes, 101 resources and no orphan nodes.

The final repeat used a temporary Windows display and system sleep request, released at the end. The GPU reached P0 during the flight samples. Clock state and background activity differed between trials. The changes in low FPS cannot be attributed to the distant mesh alone. This is a short capped test with some remaining pacing cost. The longer test below used the previous revision and showed less consistent results.

## Baseline and first Operation 02 package

A fresh run on the unchanged 5a5b876 build precedes the revised 724def1 build. Both used the RTX 3050 Laptop GPU and Godot 4.4.1 Windows release template, 1920 × 1080 Balanced, 90% linear internal scale, 60 FPS cap, TAA and Vulkan Forward+. Same laptop and sampling definitions as the historical profile below. Timing excludes screenshot windows. The comparison covers the ordinary boulevard, skyline, flight and landing route. The archive entrance still needs its own cost measurement. See [before data](validation/operation02/before-metrics.json) and [after data](validation/operation02/after-metrics.json).

| Segment | Frames | Seconds | Mean FPS | 1% low | p50 / p95 / p99 ms | Max ms | Above 33.33 ms | Viewport CPU / GPU ms | Median draws / objects |
|---|---:|---:|---:|---:|---|---:|---:|---|---|
| Operation 01 fresh run | 2649 | 43.98 | 60.24 | 53.16 | 16.668 / 16.989 / 17.262 | 27.255 | 0 | 0.61 / 4.80 | 182.0 / 216.0 |
| Operation 02 | 2649 | 44.00 | 60.20 | 37.92 | 16.667 / 17.122 / 17.594 | 49.602 | 2 | 0.61 / 36.78 | 232.0 / 278.0 |
| Street | 134 | 2.20 | 60.89 | 56.86 | 16.675 / 17.134 / 17.405 | 17.586 | 0 | 0.68 / 4.93 | 341.0 / 441.0 |
| Flight | 2035 | 33.91 | 60.00 | 35.65 | 16.668 / 17.127 / 17.812 | 49.602 | 2 | 0.62 / 37.33 | 232.0 / 276.0 |
| Skyline | 124 | 2.03 | 60.97 | 57.60 | 16.668 / 17.143 / 17.223 | 17.360 | 0 | 0.62 / 4.96 | 210.0 / 264.0 |
| Roof | 356 | 5.85 | 60.83 | 44.94 | 16.660 / 17.029 / 17.384 | 27.744 | 0 | 0.56 / 36.78 | 243.5 / 320.5 |
| Extra laps | 9591 | 159.54 | 60.12 | 36.86 | 16.663 / 17.114 / 23.946 | 31.984 | 0 | 0.52 / 38.05 | 232.0 / 294.0 |

The additional real-time test ran in the same process after the normal sample. Its clock includes takeoffs and turnarounds, and its separate CSV covers flight and settled-roof timing windows. The test export ran for 261.57 seconds overall. The median process and physics counters for the comparable short route were 4.35 and 1.16 ms. Maximum recorded draws were 341, with up to 441 rendered objects, 926 nodes, 98 resources and 5 active strips.

* Baseline and revised peak process working sets were 809.4 and 975.1 MiB. Device-wide memory peaks were 1344 and 1382 MiB. The revised run includes extra laps in these peaks. Device values include other desktop processes.
* Time to the title marker with a fresh user profile was 7.377 s before and 6.551 s after. Warm starts were 1.708 s and 2.220 s. This is one pair of trials with uncontrolled driver caches.
* Normal route telemetry was `QUAY_ROUTE metres=1599.97847788408 peak_speed=48.0000190734863 step=0.91666793823242 missing=0 adds=17 evictions=13 worst_activate_us=2568`.
* Extended telemetry was `EXTENDED_COMPLETE elapsed_ms=186694 laps=7 missing=0 worst_activate_us=2568`. A publication interval measures just activating generated detail on the main thread.

The 1% low deteriorated in the first revision. During the second half of that sample the renderer GPU counter frequently exceeded the wall interval. Separate driver polling during the repeat recorded long stretches at P8 around 210 MHz. Avoid interpreting these counters as precise per-frame costs or attributing all timing changes to the asset. There was no change to the Windows power plan. The repeat ran for seven additional laps with 916 nodes and 98 resources at each checkpoint.

Raw evidence remains in `build/quay-20261231-121556` and `build/quay-20261231-123310`. The focused contact replay and accelerated stress run are excluded from all graphics figures.

## Historical profile

# Performance · 30 December 2026

**Balanced on the actual laptop.** The final Windows test export recorded 2,649 frames over 43.98 measured seconds. Mean 60.24 FPS, slowest 1% equivalent 52.65 FPS, median 16.675 ms, p95 17.030 ms, p99 17.394 ms, maximum 27.482 ms. No measured interval exceeded 33.33 ms. The 60 Hz cap limits interpretation and the p95 exceeds a strict 16.67 ms budget. Do not extrapolate to an expanded city.

## Conditions

Windows 11 Home Single Language 10.0.26300, Ryzen 7 155 with Radeon 740M, 6 cores and 12 logical processors. Windows reported 16,011,608 KiB visible RAM. NVIDIA GeForce RTX 3050 Laptop GPU, 4,096 MiB, NVIDIA 621.14, Vulkan 1.4.357. The integrated Radeon driver is 32.0.31062.9. WD PC SN5000S 512 GB SSD. Initial free space on C was approximately 71.94 GiB. K reported 14.28 GiB free. No caches were moved. Power state and external-display load were uncontrolled.

Godot 4.4.1 official 49a5bc7b6, Forward+, Jolt, 1920 × 1080 output, 90% internal linear scale (1728 × 972), TAA, no MSAA, SSR 24 steps, SSAO and volumetric fog, directional shadows to 62 m, project cap 60 FPS. These runs use the Windows release template. Startup was checked on the actual player executable. The benchmark was a separate release of the same district with a test entry point and the same model exclusion policy.

## Final Breakwater route

| Segment | Frames / seconds | Average FPS | 1% low | p50 / p95 / p99 ms | Viewport CPU / GPU median ms | Draws / rendered objects median |
|---|---:|---:|---:|---:|---:|---:|
| Boulevard | 134 / 2.20 | 60.89 | 58.19 | 16.67 / 17.06 / 17.15 | 0.64 / 5.05 | 186 / 286 |
| Skyline hover | 124 / 2.03 | 60.96 | 56.88 | 16.66 / 17.03 / 17.39 | 0.59 / 4.99 | 152 / 210 |
| Flight and dives | 2,035 / 33.89 | 60.05 | 51.59 | 16.68 / 17.01 / 17.35 | 0.62 / 4.85 | 182 / 215 |
| Settled roofs | 356 / 5.85 | 60.83 | 56.38 | 16.67 / 17.06 / 17.63 | 0.61 / 4.78 | 157.5 / 234.5 |

The harness measures wall intervals on process callbacks, keeps capture reads outside measured windows and starts a fresh clock for each segment. The first interval can be partial, which biases the short averages slightly above the cap. The 1% low is 1000 divided by the mean of the slowest rounded 1% of frame intervals. These game-loop intervals do not measure OS presentation timing. The separate test process ran for 73.83 s including launch and captures. Process and physics monitors reported overall medians of 3.33 and 1.19 ms. Renderer medians of 0.62 ms CPU and 4.84 ms GPU cover the measured viewport only. Counters update at different rates and overlap.

* Peak process working set 816.7 MiB. Windows process CPU time normalized across 12 logical processors was 3.06% over the harness lifetime. That figure includes process startup delay and says little about the busiest core.
* Driver polling saw up to 1,772 MiB total device memory in use, including desktop and other processes. A second sample stream during the run had a median GPU utilization of 39% and a peak of 43%. Samples were approximately 0.5 s apart and can miss brief peaks. Godot's renderer counter peaked at 300,443,616 bytes (286.53 MiB). This counter has a different scope from driver residency.
* The route measured 1,599.98 m of travel in its flight windows, a peak flight speed of 48.00 m/s, a largest physics step of 0.917 m during dive, 17 detail activations including the first three, 13 evictions, up to five resident strips and zero missing local strips. Maximum main-thread detail publication was 1.385 ms. This omits background preparation and GPU scheduling. Peak frame draws 203, rendered objects 287 and live nodes 914. Both lap checkpoints recorded 904 nodes, 81 resources and zero orphan nodes.
* Fresh import took 15.93 s and Windows export 7.77 s on the final run. Time to first rendered title was 6.68 s with a fresh user profile and 1.482 s on the warm restart. The earlier pre-roof build took 25.11 s and 1.548 s. A fresh profile does not clear driver caches. Treat first-run latency as unresolved. The earlier route averaged 60.24 FPS with p95 17.015 ms and 163 peak draws. Revised rooftop detail and collision raised peak draws to 203. The comparison combines several changes.

## Harbor comparison

Original `e4480b2` versus `561fcca`, same graphics stack, 120 capped wave-three frames per preset with combat effects. The subsequent roof change affects Breakwater only.

| Harbor preset | Before FPS / p95 ms | After FPS / p95 ms | After viewport CPU / GPU median ms |
|---|---:|---:|---:|
| High | 60.5 / 17.43 | 60.5 / 17.48 | 2.65 / 7.17 |
| Balanced | 60.5 / 17.90 | 60.5 / 17.71 | 2.35 / 5.36 |
| Performance | 60.6 / 17.84 | 60.6 / 17.45 | 2.60 / 3.57 |

The original coastal route recorded 880 samples at p50/p95/p99 16.67/17.39/18.84 ms. After integration those values were 16.66/17.36/18.85 ms, with one 46.69 ms maximum interval. Its separate release fixture recorded 881 samples at 16.66/17.31/17.67 ms and a 27.26 ms maximum. Inspect the project-backed hitch before claiming stable tail latency.

Local raw evidence is under `build/quay-20261230-224354` (results.json, process.csv, device.csv, sampled.csv, quay.csv and logs), `build/quay-20261230-223537` (first pass), `build/phase2-baseline.json` and `build/post-regression.json`. The short checks do not certify a ten-minute rendered session, other city presets, independent graphics costs, a cooked Unreal comparison or full disk streaming.

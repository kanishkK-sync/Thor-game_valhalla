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

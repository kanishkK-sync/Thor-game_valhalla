# Operation 05 · Unbound

[Interactive comparison](validation/operation05/index.html) · [Stride recording](validation/operation05/movement.mp4) · [Street reactions](validation/operation05/crossing.mp4) · [Performance](PERFORMANCE_REPORT.md) · [Tests](TEST_REPORT.md) · [Tool trials](UNBOUND_TOOLS.md)

Launch **Play-Valhalla.cmd** without a custom editor override. Select **Explore**. The [Operation 04 map](validation/operation04/map.html) and [flight directions](OPERATION_04.md) still apply. The three districts occupy the same 1,224 × 756 m footprint. The original harbor entry remains separate.

## What to try

1. On the starting street, move sideways, diagonally and back with the camera facing the MARE block. Kestrel follows actual ground travel. Stopping returns the suit to the camera heading. Try a jump, a running landing and a dive onto the marked roof. The body absorbs the impact before resuming the stride.
2. Follow the cross street west toward Timeworks. Look for the new water tanks above the sawtooth roofs. Turn back toward Meridian and use the high route over Central Quay to see the bronze exchange towers and the observation buildings to the east. H still toggles the deck bearings.
3. Approach either street circuit near X = ±396 m, Z = 0. The north lane at Z = −50.6 m runs eastward. Stand visibly ahead of an approaching car, then step clear. Try standing in the path of a walker around Z = −43 m. Jump to clear raised curbs. These are inspection locations within the existing city.

## Matched gameplay

Open the comparison page locally for the adjustable split and playback speed controls. These 1920 × 1080 images use the same test cameras and existing daylight. The game advances while the camera settles. Cloud, traffic and pedestrian positions can differ. No offline renders or generated images appear here.

| Operation 04 | Operation 05 |
|---|---|
| [![East street before](validation/operation05/before/east_street.jpg)](validation/operation05/before/east_street.jpg) | [![East street after](validation/operation05/after/east_street.jpg)](validation/operation05/after/east_street.jpg) |
| [![Ember Yards before](validation/operation05/before/yards.jpg)](validation/operation05/before/yards.jpg) | [![Ember Yards after](validation/operation05/after/yards.jpg)](validation/operation05/after/yards.jpg) |
| [![Reach before](validation/operation05/before/reach.jpg)](validation/operation05/before/reach.jpg) | [![Reach after](validation/operation05/after/reach.jpg)](validation/operation05/after/reach.jpg) |

## Motion and deformation

[Blender details](BLENDER_PIPELINE.md) · [Sole measurements](validation/operation05/movement.json) · [04 samples](validation/operation05/sole-before.csv.gz) · [05 samples](validation/operation05/sole-after.csv.gz)

The leg solver uses the measured thigh and shin lengths separately. It allows a wider support window at sprint speeds, separates vertical lift from horizontal pinning and levels the boot near the surface. Pivoting uses the displayed rig's yaw. Directional turns rotate the visual carrier at up to 13 radians per second. Control and camera axes stay independent. The moving landing now keeps the first part of the land or impact action. Pelvis compression peaks after about 78 ms, with up to 56 mm additional travel and a release by 390 ms.

The table reports horizontal displacement in millimetres per adjacent 60 Hz tick from displayed toe and heel probes within 25 mm of the support plane. Capture pairs differ when the foot enters or leaves the support band earlier. Near-zero values reflect a world-space lock and floating-point precision. They do not measure the accuracy of foot placement on uneven terrain.

| Site and gait | Pairs 04 / 05 | Median 04 / 05 | Maximum 04 / 05 |
|---|---:|---:|---:|
| Street walk | 151 / 136 | 0 / 0 | 55.78 / 5.36 |
| Street run | 14 / 14 | 0.0048 / 0.0048 | 4.92 / 4.92 |
| Street sprint | 20 / 18 | 27.627 / 0.0091 | 123.74 / 13.20 |
| Roof walk | 151 / 136 | 0 / 0 | 55.77 / 5.35 |
| Roof run | 12 / 12 | 0.0029 / 0.0019 | 4.92 / 4.92 |
| Roof sprint | 20 / 18 | 27.618 / 0.0038 | 123.71 / 13.19 |

The movement reel samples every other tick for 333 frames. I inspected decoded frames from the normal timeline and a quarter-speed sprint segment. The silhouette and joint motion remain close to the original. The support probe makes the contact correction easier to see than the wide shot. The central jump and sprint retain some rigid upper-body motion.

These are bounded corrections on the support plane. The player still uses forward-authored motion with visual turning. There are no independent backward or side-step clips, terrain-aware foot rays, full-body dynamics or cloth simulation. Quick reversals and curb edges deserve further work.

## Architecture and streaming

The center gained projecting copper ribs on exchange towers and striped shop awnings. The industrial west gained braced water towers, banded tanks and returns on the clock building. The eastern skyline now includes staggered observation crowns, aerials, solar canopies, garden terraces and brass trim on Meridian. Both outer circuits gained seating, signs and shelters.

A shared shader function shades remote wall bays. Between 80 and 120 horizontal metres, detailed outer walls converge toward the distant finish. Both use the same wall massing. Cells are still requested within 128 m and released beyond 161 m. The worker queue weighs current distance and a 650 ms prediction capped at 48 m/s. A 48 m guard handles discontinuities and recovery. Details such as benches, signs, vegetation, trim and cast shadows still switch at finite distances. The skyline remains bounded by the sea. Some modular patterns and broad roofs are readily visible from above.

## Local simulation

One eight-car, sixteen-walker circuit wakes within 160 m of its center and sleeps beyond 185 m. Cars probe at three lateral offsets, staggered over four ticks. They account for lane clearance, queue spacing and a short prediction of the player's crossing. Walkers keep individual progress, slow behind one another, steer away from a blocked center line and slow or look toward a nearby player. The inspection recording makes two deliberate placements outside the benchmark.

Agents sample physical obstacles and player motion. They remain non-solid and cannot serve as recovery surfaces. Vehicles stop for a blockage and resume when clear. Walkers have limited lateral space. There is no route replanning, impact damage, persistent schedule or guarantee of avoidance after sudden teleports. This is a bounded prototype with a visible cost in physics time.

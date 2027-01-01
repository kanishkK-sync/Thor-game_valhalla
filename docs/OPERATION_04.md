# Breakwater · Three districts

[Open the interactive flight guide](validation/operation04/map.html) from a checkout to explore the seven viewpoints and see the two routes.

[Watch the 78-second flight](validation/operation04/Flight.mp4). This silent 960 × 540 recording samples alternate viewport frames at a fixed simulation rate. The pilot visits both landmark decks and returns through the low western portal. The release measurements come from a separate real-time run.

**Press H** for live bearings to the three landing decks. The compass shows turn direction, remaining distance and deck elevation. It works on foot and in flight. Press H again to hide it. The original controls, start point and harbor entry remain available.

| Ember Yards · west | Meridian Reach · east |
|---|---|
| [![Timeworks and the foundries](validation/operation04/yards.jpg)](validation/operation04/yards.jpg) | [![Meridian towers](validation/operation04/reach.jpg)](validation/operation04/reach.jpg) |
| [![Iron portal](validation/operation04/portal-1.jpg)](validation/operation04/portal-1.jpg) | [![Gallery approach](validation/operation04/portal1.jpg)](validation/operation04/portal1.jpg) |
| [![Works](validation/operation04/west_street.jpg)](validation/operation04/west_street.jpg) | [![Garden avenue](validation/operation04/east_street.jpg)](validation/operation04/east_street.jpg) |

## Two ways across

1. **The low route.** From Explore, face down the main street and fly to the first full intersection, about 71 m ahead. Turn left toward Ember Yards or right toward Meridian Reach. Hold near 10 m altitude and follow the double line through the signed portals. Watch the road widen at each block. The western span has 18 m clearance and the eastern span has 30 m. Look for pedestrians and cars one block beyond each portal.
2. **The skyline route.** Find the [clock face](validation/operation04/clock.jpg) and land on the open roof above it. Leave from the south face, climb to roughly 170 m before crossing the central towers, then turn east toward the [twin spires](validation/operation04/gallery.jpg). The two landmarks are 1,080 m apart horizontally. Aim between the spires for the high bridge. Release Shift, hold Space to brake, then tap C to descend. Space cancels a dive.

| Destination | Centre in Godot metres (X, Y, Z) | Approach |
|---|---|---|
| Timeworks | −540, 60, −108 | Open centre, corner turrets |
| MARE | −26, 28.8, −23 | Marked archive roof in Central Quay |
| Meridian | 540, 108, −108 | High gallery between the towers |

[HUD](validation/operation04/guide.jpg) · [Quayside gantries](validation/operation04/harbour.jpg) · [West sidewalk](validation/operation04/west_life.jpg) · [East sidewalk](validation/operation04/east_life.jpg) · [West avenue](validation/operation04/west_avenue.jpg) · [East avenue](validation/operation04/east_avenue.jpg)

All images are 1920 × 1080 in-engine viewport captures, encoded as JPEG. The inspection fixture moves the observer and a separate camera for these stills. The measured release route uses the player controller. [Testing](TEST_REPORT.md) and [performance](PERFORMANCE_REPORT.md) distinguish those runs.

## World and streaming

Across 1,224 × 756 m, the terrain footprint grows from 0.272 to 0.925 km². The two wings add 42 blocks, each 144 × 108 m. The original central strip foundations and archive remain resident. The detailed Quay strips now unload when the pilot flies far to either side. Each outer block has a coarse visual proxy. Proxies have no physics, shops, actors or large per-block texture sets.

[CityCell](../world/city_cell.gd) builds individual block descriptions in metres. Road edges meet on cell centrelines. Foundry sheds, clock faces, chimney bands, gantries, stepped residential terraces, park walks, twin fins and bridges use original geometry and the existing material library. [DistrictStream](../world/district_stream.gd) requests blocks within 128 m of their horizontal bounds. Two workers at most prepare transforms and collision dimensions. The main physics thread installs the shapes and instanced geometry together before hiding the proxy. The normal path commits one finished job per tick. The 48 m guard can wait or build synchronously, including an instant return to a saved roof. Eviction beyond 161 m detaches the body, queues it for deletion and restores its proxy. Shutdown joins outstanding tasks. The prototype keeps all 42 proxies and shared meshes in memory. Scaling farther would need a separate distant region strategy.

## Street activity

[Promenade](../world/promenade.gd) activates one loop within 160 m of either (−396, 0, 0) or (396, 0, 0) and deactivates beyond 185 m, including altitude. Both loops share a fixed pool of eight cars and sixteen walkers. Cars follow rounded corners, regulate their gaps and slow for Kestrel. Walkers animate arms and legs along separate sidewalk paths. The inactive pool stays allocated and hidden. Only the proximity check runs while away. The vehicle and pedestrian meshes are visual actors with no rigid-body contacts. There is no citywide traffic graph, intersection priority system, population persistence or simulated economy.

## Current limits

The varied architecture uses recurring modular elements. Distant blocks simplify abruptly at the detail boundary. The district edges are visible from altitude. Major decks, buildings and equipment have collision, while some railings, trim and small props remain visual. The route and sweep cover representative contacts. They cannot rule out every collision edge case.

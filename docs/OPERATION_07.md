# Operation 07 · Cinematic Metropolis

[Compare all 33 views and four replays locally](validation/operation07/index.html) · [Verification](TEST_REPORT.md) · [Performance](PERFORMANCE_REPORT.md) · [Effect trials](OPERATION_07_RENDERING.md) · [Source assets](BLENDER_PIPELINE.md) · [Handover](NEXT_SESSION_HANDOVER.md)

Play with `Play-Valhalla.cmd` in the configured Windows workspace. Choose **Explore**, walk down Central Quay, then use **H** to find Timeworks and Meridian. Approach either neighboring district near ground level. Look for the marked crossing on the north side of the traffic circuit, around world X −455 or +337 and Z −51. Stand clear of the moving lane to watch a driver yield to the crossing worker. Try standing in the lane, then back out to let the vehicle move again.

Godot 4.4.1 Forward+, Blender 4.5.11 LTS, the original harbor and the three existing districts remain in place. The playable footprint is unchanged. The portable local archive is `build/Valhalla-Operation07-Win64.zip`. Extract the full Breakwater folder with the Terrain3D DLL and both notices. [Installed build checks and SHA-256 hashes](validation/operation07/installed.json) accompany the source revision `7309ec1`. Windows binaries stay in the local build folder.

## Visual review

| Operation 06 | Operation 07 |
| --- | --- |
| ![Original helmet](validation/operation07/before/visor.jpg) | ![Visor vents and shoulder plates](validation/operation07/after/visor.jpg) |
| ![Previous worker](validation/operation07/before/west_life.jpg) | ![Rigger on the western sidewalk](validation/operation07/after/west_life.jpg) |
| ![Previous industrial waterfront](validation/operation07/before/harbour.jpg) | ![Coast and western equipment](validation/operation07/after/harbour.jpg) |
| ![Previous high approach](validation/operation07/before/high.jpg) | ![Rooftops, distant ridge and heading](validation/operation07/after/high.jpg) |

The captures are from the in-engine cameras on the RTX 3050 Laptop. Earlier comparison frames come from the preserved final Operation 06 runs. Capture uses fixed 60 Hz input and simulation. Portrait, inspection and architectural cameras use the same placements. The follow camera, idle pose, walking subjects, impact particles and light can change between versions. The timing trials run separately. Quay’s original benchmark still saves its normal verification screenshots between sampled sections.

[Direction changes](validation/operation07/direction.mp4) · [Sidewalk and roof](validation/operation07/stride.mp4) · [Traffic and player response](validation/operation07/crossing.mp4) · [Autonomous crossing](validation/operation07/zebra.mp4)

The first three clips stack 06 above 07. The last clip shows 07 alone. In the street comparison a blue SUV takes the slot previously occupied by a white van. The worker passes Kestrel after the cut at 5.27 s. In the separate crossing shot a red saloon waits before the stripes. Agents still turn and react in predictable ways. Their simplified faces, identical outfits within each archetype, flat distant panels and sparse roads are apparent at close range.

### Kestrel and camera

The existing suit was rebuilt around the same 25 deform bones. Clavicle shells, layered flank plates, ringed elbows, segmented gloves, toe protection and the cheek and visor assembly give the silhouette more definition. The 27 Blender actions carry an additive performance pass, including counter-rotation in gait, directional gaze, arm and shoulder changes on bank, braking, takeoff, landing and recovery. The base foot and root contracts remain. No motion capture or independent finger rig was added. The changed torso movement is subtler in flight than in the portrait. The reversal still has a wide crossover and hard armor can intersect at extreme bends.

The Kestrel camera closes to 3.18 m at rest. Turn follow is filtered separately from distance. Speed eases the field of view, braking brings the camera in faster than acceleration extends it, and the touchdown impulse respects the existing comfort setting. The sphere sweep remains active. Heading, airspeed and altitude now share a compact flight readout. The title and startup emblem are original interface art. Settings includes an independent saved city ambience level. Menu navigation retains the existing keyboard and mouse paths.

### Street and skyline

Rigger, Commuter and Courier share a Blender armature, eight motion sets and a texture of sampled joint transforms. The bodies have different clothing, accessories and silhouettes. Vehicle meshes include a saloon, SUV, delivery van and utility truck with four explicitly simplified variants. Wheel spin follows distance traveled. Suspension pitch and brake response are visual. Cars keep lane spacing, player yielding and three-ray obstruction tests. Agents use lightweight clearance checks and have no rigid-body impact response.

One of the 16 walkers now travels between curbs. A reservation on the curved lane holds vehicles short of the pedestrian. The two-way test sampled both districts and required clearance and release. Nearby pedestrians update at physics rate, distant walkers at roughly 15 Hz with the same bounded query budget. One circuit of eight vehicles and 16 pedestrians activates inside 160 m and releases past 185 m. Vehicle detail changes across a 72–82 m band to limit switching.

The 17-piece kit adds two retail fronts, a window bay, seating canopy and rooftop solar assembly. Quay has new display rhythm, the western roofs carry more radio and tank equipment and the east uses greenhouse setbacks, fins and solar arrays. Matching near and distant facade patterns reduce changes during streaming. The ridgeline is drawn into the sky beyond the bay and has no playable terrain. Highly regular avenue spacing, visible grid repetition, boxy silhouettes and the abrupt water edge remain. Facade relief is a mixture of modeled details and shading. These are stylized, inspectable improvements with further art and pacing work still needed.

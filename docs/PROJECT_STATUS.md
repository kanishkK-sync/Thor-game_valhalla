# Operation 07 · Cinematic Metropolis

[Release and visual review](OPERATION_07.md) · [Verification](TEST_REPORT.md) · [Measured performance](PERFORMANCE_REPORT.md) · [Next work](NEXT_SESSION_HANDOVER.md)

Verified Windows development build at `7309ec1`. Kestrel, the street cast, traffic, architecture, coastal sky, camera and presentation have changed. The 358 legacy and 722 headless assertions passed. The rendered soak completed 24 crossings with zero missing collision. The district route averaged 60.16 FPS with a 52.93 low. The separate soak averaged 59.40 with a 27.17 low and 35 long frames. The stability and 1% low goals remain open. Earlier interrupted attempts include WASAPI invalidation. The three-district footprint and engine are unchanged.

# Operation 06 · Living Metropolis

[Windows release and remaining limitations](OPERATION_06.md) · [Regression evidence](TEST_REPORT.md) · [Measurements](PERFORMANCE_REPORT.md) · [Local interactive gallery](validation/operation06/index.html)

The three-district Windows build passed its ten-minute traversal, with 24 extra crossings, active street circuits and zero missing collision probes. Median district physics fell to 1.251 ms in the consecutive comparison. Kestrel has nine new actions and individual ankle support. Streets use a maximum of 18 agent clearance queries per tick. Known issues include uneven uncapped lows, occasional long frames and a previous Windows crash without an identified cause. The full rerun passed the legacy harbor suite. Earlier status entries follow.

# Operation 05 · Unbound

[Current playable changes and limits](OPERATION_05.md) · [Test results](TEST_REPORT.md) · [Frame times](PERFORMANCE_REPORT.md) · [Production pipeline](BLENDER_PIPELINE.md)

Kestrel turns into ground travel independently of the camera. A revised ankle solver, impact response and flexible elbow and knee sleeves run on the same rig. New skyline details, shelters and predictive loading cover the existing connected footprint. Local traffic now brakes at physical obstructions and for the player. Walkers can steer and pause. Moving actors remain non-solid. The existing harbor and flight routes remain available. There is no district expansion or engine migration.

# Operation 04 · 1 January 2027

[Ember Yards and Meridian Reach](OPERATION_04.md) now border Central Quay. The connected playable footprint measures 1,224 × 756 m. H toggles turn cues and deck heights. The 42 new blocks stream collision and detailed geometry independently around the pilot. Coarse skyline proxies and the original central foundations stay resident. Eight cars and sixteen walkers circulate near either demonstration block. The simplified actors do not participate in physics.

The [release profile](PERFORMANCE_REPORT.md) covers a continuous 2.59 km controller route plus the previous Quay route. [Verification](TEST_REPORT.md) distinguishes the flown sample from a separate all-cell inspection and lists unverified conditions. No new missions, districts outside the two wings, engine migration or changes to Kestrel's rig or clips.

# Operation 03 · 31 December 2026

The current district remains a native Windows exploration slice. [Review 18 game views under three conditions](OPERATION_03.md), [authoring notes](BLENDER_PIPELINE.md), [source assets](ASSET_MANIFEST.md), [test log](TEST_REPORT.md), [profile](PERFORMANCE_REPORT.md) and [handover](NEXT_SESSION_HANDOVER.md) supersede the earlier sections. The controller, 25 runtime bones, 18 actions, MARE, seven strips and previous harbor and coast remain. No new districts or story systems.

Kestrel has a replacement skin, separate armor construction and detail bakes. Central Quay has three facade families, three street modules, shelters, junctions, new roof arrangements and a daylight material pass. The denser geometry is concentrated along the central route. Distant walls still use procedural windows. The largest remaining limitations are planted sprint slide, rigid suit junctions, street prop collision coverage, repeated distant layouts and the visible city edge. This milestone does not establish AAA production quality.

# Operation 02 · Central Quay

31 December 2026. Continue from [MARE Maritime Archive](CENTRAL_QUAY.md) on dev/valhalla-breakwater. The playable district retains its original bounds and seven strips. The updated suit, contact correction, archive, paving, lighting and title, pause, settings and HUD revisions share the existing controller and scene. No engine change or new encounter was introduced. See [current verification](TEST_REPORT.md), [profile](PERFORMANCE_REPORT.md) and [handover](NEXT_SESSION_HANDOVER.md). The milestone table below describes the preceding checkpoint.

# Project Valhalla · Breakwater checkpoint

**30 December 2026 · Windows x64 · dev/valhalla-breakwater**

The incoming directory was a 474-file GitHub archive. Restoring the remote history and matching the index left a clean working tree at `e4480b21f1fd3d34ed1ab848d8dc1f825749db93`, the Phase 2 checkpoint. The older `2161e1e` audit snapshot predates the session split. Git fsck passed and no submodules, LFS pointers or missing game dependencies were detected. The recovery branch `checkpoint/phase2-e4480b2` is local. An older checkout beside the portable Godot installation was left alone.

**What to play.** Use [the launcher](../Play-Valhalla.cmd) or `build/Breakwater/Valhalla.exe` with its adjacent files. Explore opens the new district. A new session begins each time. Kestrel uses the existing exploration, physics, weapon, camera, audio and time systems. The old [harbor](../core/mission.tscn) and [coastal flight route](../core/exploration.tscn) are separate source fixtures.

| Milestone | Evidence and open gates |
|---|---|
| A · Recovery | Restored exact main, clean baseline launch, original assertions and before/after traces, tool checks, recovery branch and native package verified. |
| B · Engine | [Godot retained](ENGINE_DECISION.md). UE 5.9 scripting qualified. No comparable cooked UE GPU trial or migration. |
| C · Exploration | Existing session architecture retained. Added free flight independent of loadout for Kestrel, hover braking, dive cancellation, camera comfort preferences, measured impacts and a real rooftop recovery test. Broader controller feel and terrain QA remain. |
| D · Blender | Editable [Kestrel source](../art/hero/Kestrel.blend) and [runtime skin](../assets/character/Kestrel.glb). Eighteen actions, 17 runtime mappings and live playback checks. Needs foot planting, advanced deformation, directional coverage, cloth and finish refinement. |
| E · District | Seven 360 × 108 m strips form one 0.272 km² island with 112 building sites. Central Quay, North Bank and South Pier are areas in that district. The boulevard, shopfronts, towers, street furniture, roof clusters, sunset, wet asphalt and sea are a first art pass. No implication of an entire populated metropolis. |
| F · Streaming | Near-detail generation and eviction operate on top of resident solids. Roof landings, reversals and invalid-state recovery are tested. Disk-backed loading, collision eviction, cross-cell navigation, crowd simulation and lasting world saves remain open. |
| G · Graphics | [Rendering review](RENDERING_TECHNIQUES.md) covers each requested technique. No blanket acceptance of unprofiled effects. |
| H · Presentation | Live rooftop menu, controls, credits, HUD, pause, display and camera preferences, existing audio mixer and wind response. There is no world map, authored location ambience, remapping UI or motion blur. |
| I · QA | [Tests](TEST_REPORT.md) and [performance](PERFORMANCE_REPORT.md) distinguish clean import, launch, packaged route and accelerated stress. Longer rendered soaks and testing on a second PC are open. |

## Current boundaries

The next task is a closer player-scale art and locomotion review on the marked Central Quay roof and its nearest storefront. Preserve the deterministic route before expanding. See [next session](NEXT_SESSION_HANDOVER.md). This is a playable development checkpoint. It still has rigid costume panels, repeated street layouts, decorative props without full collision and no traffic or citizen simulation. The earlier third-party models remain quarantined from the playable build under the [asset manifest](ASSET_MANIFEST.md).

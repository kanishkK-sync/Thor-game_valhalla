# Resume after Operation 07 · Cinematic Metropolis

Continue on `dev/valhalla-breakwater`. Fetch and compare the remote tip before editing. `7309ec1776df1f1040314fe730bd0738762e1a4a` is the Windows source revision. The following commit contains documentation and evidence. Preserve main, the original harbor, all three districts and existing builds. The recovery branch `checkpoint/op06-6a65016` and `build/Breakwater-Op06` preserve the earlier state. Keep the Operation 06 ZIP and older copies.

[Operation report](OPERATION_07.md) · [Local gallery](validation/operation07/index.html) · [Tests](TEST_REPORT.md) · [Performance and stalls](PERFORMANCE_REPORT.md) · [Materials](OPERATION_07_RENDERING.md) · [Blender workflow](BLENDER_PIPELINE.md) · [Asset provenance](ASSET_MANIFEST.md)

Use `Play-Valhalla.cmd` without an editor override or extract `build/Valhalla-Operation07-Win64.zip`. The ZIP SHA-256 is `dde1c69828b8f2a7c9e6807095e94c2695a87fc5b7adf8c57def18b3022ed9a0`. The launcher copy passed 180 frames. [File hashes](validation/operation07/installed.json) cover the four local files and archive. The repo carries the editable and runtime assets. Windows deliverables are local.

### Next engineering work

1. Track the half-second process stalls before adding more graphics. The 608 s run passed traversal but the 1% low was 27.17 FPS. Correlate [timestamps](validation/operation07/continuity.json) with Windows CPU scheduling, working-set trims, disk and Present events. Repeat on AC after measuring system memory pressure. Preserve all bad intervals. Compare the historical 06 test, fresh control and separate 07 release on the same route.
2. Reproduce Windows audio-output invalidation separately. Two earlier attempts failed WASAPI checks. Hot unplug and recovery remain unverified. No dummy audio driver was used for Windows qualification.
3. Review the wide crossover, maximum sprint contact drift, elbow intersections and the worker’s stance at curb transitions. Keep the new 13-bone crowd palette separate from the 25-bone Kestrel rig. Use the asset guide before regeneration. Leave the street .gdignore marker beside the source.
4. Address repetitive upper walls, water edge and the sparse intermediate roads before expanding geography. Keep 16 walkers, eight cars and 18 queries until new measurements support an increase.

### Reproduce

Use Godot 4.4.1 Windows console with matching templates. Set `$godot` to the executable and run from the root. Keep the desktop visible and avoid changing audio devices. The combined command runs the short routes, active/dormant experiment and soak. Separate commands match the successful reruns.

```powershell
python -B tools/validate_phase2.py --godot $godot --release
python -B tools/validate_breakwater.py --godot $godot --qualify
python -B tools/validate_breakwater.py --godot $godot --district-soak
python -B tools/validate_breakwater.py --godot $godot --compare --districts
```

All three 07 Breakwater exports used the same source digest. [Pack comparison](validation/operation07/pack-differences.json) compares hashes of the 320 unpacked resources. The normal executable from the separate soak export differed from the delivered normal export only in the Terrain3D editor baker bytecode. The earlier combined run had an identical normal pack to the release. Instrumented executables select dedicated replay scenes. Never ship them.

For headless checks use `--headless --fixed-fps 60 res://tests/SCENE.tscn -- --output=ABSOLUTE_DIRECTORY` in a clean imported checkout with an existing output folder. Run central_quay, breakwater with --stress, districts with --sweep, living_motion, living_city, unbound and cinematic. Run rig_smoke with --kestrel. For captures remove --headless, use --resolution 1920x1080 and keep --fixed-fps 60. Run visual03, living_city with --check, districts with --capture --postcards, central_quay and living_motion with --movie, tools/unbound_reel with and without --zebra, and lighting_lab. Give each scene its own folder and isolated settings. Keep captures separate from profiling.

# Next session · Living Metropolis

Resume `dev/valhalla-breakwater` from the latest verified remote head. Operation 06 game source is `1ab059b`. The final evidence commit also fixes the optional street observation camera. Read [the report](OPERATION_06.md), [performance](PERFORMANCE_REPORT.md), [regressions](TEST_REPORT.md), [authoring](BLENDER_PIPELINE.md) and [credits](ASSET_MANIFEST.md).

Run `Play-Valhalla.cmd` with no editor override, or extract the four files in `build/Valhalla-Operation06-Win64.zip`. The ZIP SHA-256 is `1867cccb9e51dceb200d17aa8379fd14bf12629da2b63f28c2a50a4cf08f2d70`. [Installed hashes](validation/operation06/installed.json) include the 180-frame startup check. Preserve the previous local `build/Breakwater-Op05`, its ZIP and branch `checkpoint/op05-cd9a338`. The ignored detached worktrees in `build/cost-reference` and `build/op06-reference` reproduce instrumented and original 05 respectively. Keep main unchanged.

## Reproduction

Use Godot 4.4.1 stable Windows x64 with matching export templates and Blender 4.5.11 LTS. Use AC power throughout, close other GPU workloads, and keep the game foreground. Set `$godot` to the console executable. From the repository root run these sequentially.

```powershell
python -B tools/validate_breakwater.py --godot $godot --qualify
python -B tools/validate_phase2.py --godot $godot --release
```

The combined runner copies an isolated asset subset, checks the playable export and runs the capped, uncapped, district, active, dormant and ten-minute trials with the same game inputs. `--compare --districts`, `--city-pair`, `--district-soak` and `--uncapped` remain separate options. Check the power histories. The first combined job switched to AC mid-control. Use only its complete AC soak and the separately repeated AC comparisons. Archive raw results before repackaging.

After import, use a writable output folder per run. For each scene below run `& $godot --headless --fixed-fps 60 "res://tests/$scene.tscn" -- "--output=$dir"`, appending the named flag if present. Require zero failures. Keep headless work separate from timed rendering.

- `breakwater` with `--stress`, `districts` with `--sweep`, then `unbound`, `central_quay`, `living_city` and `living_motion`.
- For inspection replace headless with `--resolution 1920x1080` and retain fixed 60. Use `living_city`, `living_motion --movie`, `central_quay --movie`, `districts --capture --postcards`, `visual03` and `res://tools/unbound_reel.tscn` in distinct folders. Put scene flags after the double dash. Encode every second tick at 30 fps.

## Remaining concerns

A native Windows crash on the earlier build did not recur. Capture a stack if it returns, particularly leaving Timeworks on the high crossing. Also monitor the intermittent harbor switch failure, the 101.7 ms low-flight frame at 152.88 seconds and uncapped lows. Compare the four-worker limit on other CPUs. Keep prefetch safety, per-agent ray budgets and actual menu transitions under test. Visually prioritize crossing-step width, crowded foot placement, pedestrian posing and repetitious aerial facades within the same footprint. Material Maker and Higgsfield remain isolated. No new external tools or credits are needed.

# Historical handover · Operation 05 Unbound

Continue on **dev/valhalla-breakwater**. The implementation is **b126dcf**. Later evidence and documentation changes include a test-only street camera in tools. The verified parent was `cfb70bf`, backed up on local branch `checkpoint/op04-cfb70bf` and in `build/Breakwater-Op04`. The production Godot editor is 4.4.1, the authoring Blender is 4.5.11 LTS and the world is unchanged in extent. Leave main, the older builds, the harbor and the playable routes intact.

Read [the review and flight instructions](OPERATION_05.md), [test outcomes](TEST_REPORT.md), [performance analysis](PERFORMANCE_REPORT.md), [Blender workflow](BLENDER_PIPELINE.md) and [isolated tool findings](UNBOUND_TOOLS.md). The [offline comparison page](validation/operation05/index.html) needs the adjacent screenshots and two MP4s. Open it from a checkout.

## Run and reproduce

Use **Play-Valhalla.cmd** with no custom `VALHALLA_GODOT_EXE` override for the local build. The portable ZIP is `build/Valhalla-Operation05-Win64.zip`. Extract the entire Breakwater directory. The ignored ZIP and executables are local deliverables. The development branch carries source, Blender files, GLB, tests, traces and media.

On a clean Windows checkout with Godot 4.4.1 and matching export templates, run the native jobs sequentially. Set the editor path to the installed console executable. The test harness isolates imported assets and app preferences.

```powershell
$godot = 'C:\Users\kanishk\Documents\Projects\footballer\project valhalla\Godot-4.4.1\Godot_v4.4.1-stable_win64_console.exe'
python -B tools/validate_breakwater.py --godot $godot --compare --districts
python -B tools/validate_phase2.py --godot $godot --release
python -B tools/validate_breakwater.py --godot $godot --soak
```

The measured jobs were `build/quay-20270101-094426`, `build/validation/run-mgwwk1u9` and `build/quay-20270101-095254`. The first and third produced byte-identical normal executables. Look for VERIFIED and check the internal pack before updating the launcher. Copy Valhalla.exe, libterrain.windows.release.x86_64.dll, Godot-notices.txt and Terrain3D-license.txt from the verified output together. Keep instrumented test executables separate.

For the isolated fixtures below, set `$scratch` to an imported copy of the project. Use the Vulkan editor for initial import. Each scene must return zero and print QUAY_FAILURES=0. The recorded run used `build/central-dev` with the same game scripts and a reduced asset subset. Keep each capture in its own fresh folder to avoid reusing old frames.

```powershell
$dest = (New-Item -Force -ItemType Directory build/replay05).FullName
foreach ($scene in 'breakwater','districts','central_quay','unbound') {
    $flag = if ($scene -eq 'breakwater') {'--stress'} elseif ($scene -eq 'districts') {'--sweep'} else {'--check'}
    & $godot --path $scratch --headless --fixed-fps 60 --quit-after 65000 "res://tests/$scene.tscn" -- "--output=$dest" $flag
    if ($LASTEXITCODE) { throw $scene }
}
& $godot --path $scratch --resolution 1920x1080 --fixed-fps 60 res://tests/central_quay.tscn -- "--output=$dest" --movie
& $godot --path $scratch --resolution 1920x1080 --fixed-fps 60 res://tests/districts.tscn -- "--output=$dest" --capture --postcards
$street = (New-Item -Force -ItemType Directory build/replay05-crossing).FullName
& $godot --path $scratch --resolution 1920x1080 --fixed-fps 60 res://tools/unbound_reel.tscn -- "--output=$street"
```

Include the two unbound_reel files from tools in the scratch copy for the last command. The footage is silent and samples every other tick. Encode f%04d.jpg at 30 fps. The standard benchmark uses live wall time and no fixed timestep.

## Priorities for the next pass

- Profile district physics on the matched flight. Start by measuring clearance queries and shape attachment separately. The district p95 increased by 0.322 ms. Keep the 48 m guard and all coverage checks.
- Inspect the actor at brisk reversals, curbs and irregular roof equipment. The contact solver assumes one support plane. Ground travel turns the mesh into velocity. There are no native strafe or backpedal cycles.
- Improve the visibly repeated broad facades, flat roof areas and distant detail switches. The new wall function matches material response across LODs, while finer details still switch discretely.
- Stress the two circuits for longer than a pass through the streets. Queueing, stopping, bypass and restart are checked on both sides. The agents are non-solid and cannot resolve arbitrary blockages.
- Blender 5.1.2 and the trial extension remain isolated under build/isolated05. Do not enable them in the production authoring setup. No generated assets were integrated.

# Next session · Operation 04

Continue on `dev/valhalla-breakwater`. Operation 03 recovery is `825e70a` with local branch `checkpoint/op03-825e70a` and runtime backup `build/Breakwater-Op03`. The Operation 04 shipping implementation is `bdbe268`. Later changes cover test-only dive sweeps, recording, reports and media.

Open the [flight guide](OPERATION_04.md), [interactive map](validation/operation04/map.html), [test report](TEST_REPORT.md) and [performance profile](PERFORMANCE_REPORT.md). Launch **Play-Valhalla.cmd** to use the verified local four-file set in `build/Breakwater`. Clear a custom `VALHALLA_GODOT_EXE` override in the launching shell to use the package. The optional local portable copy is `build/Valhalla-Operation04-Win64.zip`. Extract all four files together. H toggles directions to MARE, Timeworks and Meridian.

## Reproduce

The following commands use the existing Godot 4.4.1 console editor, matching Windows export templates and isolated validation profiles. Run them sequentially on external power.

```powershell
$godot = 'C:\Users\kanishk\Documents\Projects\footballer\project valhalla\Godot-4.4.1\Godot_v4.4.1-stable_win64_console.exe'
python -B tools/validate_breakwater.py --godot $godot --districts
python -B tools/validate_phase2.py --godot $godot --release
```

The first tool retains the previous Quay replay and adds a second test-only export for the new route. Look for VERIFIED before promoting the normal package. The second tool covers the legacy sessions and packaged exploration route. Keep test executables out of the launcher.

For full cell coverage and replay captures use a disposable source checkout. Never compare fixed-step timings with native real-time measurements.

```powershell
$dir = (New-Item -ItemType Directory -Force build/city-review).FullName
$env:APPDATA = "$dir/user"
$env:LOCALAPPDATA = "$dir/local"
& $godot --path . --import
& $godot --path . --headless --fixed-fps 60 --quit-after 12000 res://tests/districts.tscn -- "--output=$dir" --sweep
& $godot --path . --resolution 1920x1080 --fixed-fps 60 --quit-after 1800 res://tests/districts.tscn -- "--output=$dir" --capture --postcards
& $godot --path . --resolution 1920x1080 --fixed-fps 60 --quit-after 6600 res://tests/districts.tscn -- "--output=$dir" --movie
```

The movie option samples alternate viewport frames for silent 30 FPS playback. Each run overwrites the local test trace. Native performance traces under `build/quay-20270101-090429` stay separate. The existing Central Quay, stress and Operation 03 visual fixtures below still work.

## Where to edit

- [CityCell](../world/city_cell.gd) defines addresses, shared street edges, module placements and solids. Update independent expected rooftop probes when intentionally changing roof heights.
- [DistrictStream](../world/district_stream.gd) handles workers, the safety guard, physics bodies and eviction. [Breakwater](../world/breakwater.gd) keeps the earlier Quay core. A larger city would need coarser region streaming to bound the current always-resident visual proxies.
- [Promenade](../world/promenade.gd) owns the bounded sidewalk and traffic pool. The two circuits use visual agents. Their next improvement is better gait, obstacle avoidance, lane transitions and signals.
- Check the low portal route first after any collision change. Inspect far-to-near appearance, pedestrian activation and the eastern bridge recovery case. Preserve the earlier harbor and coastal tests. Previous handovers follow for historical reference.

# Next session · Operation 03

Continue **dev/valhalla-breakwater**. `9e4c5c4` is the Operation 02 recovery point, also saved locally as `checkpoint/op02-9e4c5c4`. Its four Windows runtime files remain in `build/Breakwater-Op02`. `f09ece2` introduces the new assets and cameras, `3156f29` adds the previous lighting comparison, `61c2493` corrects the roof layouts and shelter collision, `1191fe3` pairs release measurements, and `f3c2357` restores synthetic held inputs after focus loss. The remaining changes are reports and review media. Older instructions below are historical.

Start with [the 18-view review](OPERATION_03.md), the [local comparison viewer](validation/operation03/index.html), [latest test evidence](TEST_REPORT.md), [performance report](PERFORMANCE_REPORT.md), [material credits](ASSET_MANIFEST.md) and [Blender workflow](BLENDER_PIPELINE.md). The live game runs through **Play-Valhalla.cmd** from the verified `build/Breakwater` directory. The title remains a live rooftop. The launcher honours an explicit `VALHALLA_GODOT_EXE` override.

## Reproduce on this laptop

Use the console executable and Windows release templates for Godot 4.4.1. Run the GPU jobs separately. Use test profiles or a temporary project copy for source captures. The validation scripts already isolate their project and user state.

```powershell
$godot = 'C:\Users\kanishk\Documents\Projects\footballer\project valhalla\Godot-4.4.1\Godot_v4.4.1-stable_win64_console.exe'
python -B tools/validate_phase2.py --release --godot $godot
python -B tools/validate_breakwater.py --godot $godot --compare
python -B tools/validate_breakwater.py --godot $godot --soak
```

For fixed-step checks in a disposable checkout, use the following commands. The visual run writes PNGs and sequential movie frames. Preserve the first directory before capturing the old lighting.

```powershell
$dir = (New-Item -ItemType Directory -Force build/review).FullName
$env:APPDATA = "$dir/user"
$env:LOCALAPPDATA = "$dir/local"
& $godot --path . --import
& $godot --path . --headless --fixed-fps 60 --quit-after 2600 res://tests/central_quay.tscn -- "--output=$dir"
& $godot --path . --headless --fixed-fps 60 --quit-after 65000 res://tests/breakwater.tscn -- --stress "--output=$dir"
& $godot --path . --resolution 1920x1080 --fixed-fps 60 --quit-after 2100 res://tests/visual03.tscn -- "--output=$dir" --movie
$evening = (New-Item -ItemType Directory -Force build/evening).FullName
& $godot --path . --resolution 1920x1080 --fixed-fps 60 --quit-after 2100 res://tests/visual03.tscn -- "--output=$evening" --op02-light
```

The source captures on this machine are in `build/op03-base`, `build/op03-evening` and `build/op03-release`. The last folder contains normal, quarter and vertically stacked comparison MP4s. Source recordings use simulation time. Use release CSVs to assess pacing. After a successful build copy the verified EXE, terrain DLL and both notices as one set. Keep the previous package.

## Next inspection points

The marked contact sites remain the west sidewalk (−8, 0.15, 17) and MARE deck (−26, 28.8, −23). Inspect planted sprint drift and rapid turns, suit panel intersections under the arms, small HUD type over the bright deck and the regular outer skyline. Test the shelter ends, patio plants and roof approaches if geometry changes. The module positions and collision boxes are in [quay_kit.gd](../world/quay_kit.gd). The module meshes come from [PortKit.blend](../art/architecture/PortKit.blend). Keep the old scenes available and use the source export procedure for the rig.

# Next session · after Operation 02

Use the existing GitHub repository [kanishkK-sync/Thor-game_valhalla](https://github.com/kanishkK-sync/Thor-game_valhalla/tree/dev/valhalla-breakwater). The development branch is **dev/valhalla-breakwater**. Do not start again from the December audit or merge the prototype into the district. The local workspace is `C:\Users\kanishk\Documents\Projects\Thor-game_valhalla-main`. The latest commit is the branch tip, available via `git log -1 --oneline`. The last implementation revision is recorded below. Documentation-only updates can follow it.

| Checkpoint | Change |
|---|---|
| `e4480b2` | Phase 2 on main and local recovery ref `checkpoint/phase2-e4480b2`. |
| `16a9120` | Editable suit, 18 actions, round-trip exporter, skin and socket checks. |
| `561fcca` | First native district, movement integration, display controls and repeatable Windows replay. |
| `3b271a7` | Corrected visible deck contact, roof material, HVAC and tank collision, launcher path and repeat stress test. |
| `5a5b876` | Operation 01. Recover locally via `checkpoint/op01-5a5b876`. The original four runtime files are backed up in `build/Breakwater-Op01`. |
| `724def1` | Operation 02. MARE, revised suit and contact solve, graphics and interface, contact fixture and extended benchmark. |
| `778cb76` | Distant archive facade, one vertex-coloured surface beyond 115 m, additional proxy check. |

## Play, build and verify

The verified local [build folder](../build/Breakwater) has Valhalla.exe, libterrain.windows.release.x86_64.dll, Godot-notices.txt and Terrain3D-license.txt. Keep them together. Generated executables are ignored by Git. The title uses the game camera and a real rooftop. Explore starts on the central street. Jump and hold Shift to fly. Release Shift and hold Space to brake. C dives, a tap of Space pulls out, and Escape pauses. No mission trigger exists in this district.

Use PowerShell from the root. The paths below were discovered on this laptop. Elsewhere set the equivalent local paths. Keep the target desktop available for native foreground tests. User profiles in the automated build scripts are isolated.

```powershell
git status -sb
git fetch origin
git log -3 --oneline
$godot = 'C:\Users\kanishk\Documents\Projects\footballer\project valhalla\Godot-4.4.1\Godot_v4.4.1-stable_win64_console.exe'
& $godot --version
python -B tools/validate_breakwater.py --godot $godot --extended
python -B tools/validate_phase2.py --release --godot $godot
```

The first runner creates a timestamped `build/quay-*` folder, including the verified output, logs, CSVs, pack listing and real frame captures. Only use an output that ends in VERIFIED. The second runner verifies the original models, harbor and both imported rigs, then runs an internal test-only legacy package. Do not distribute that test package. The extended flag records a separate three-minute real-time repeat after the benchmark. For the ten-minute version replace `--extended` with `--soak`. It skips the screenshot phase. For rapid physics regression on an imported disposable project copy use

```powershell
& $godot --path . --import
& $godot --path . --headless --fixed-fps 60 --quit-after 65000 res://tests/breakwater.tscn -- --stress
```

Require QUAY_FAILURES=0 and check the log for runtime errors. The stress flag requires 24 laps and at least 36,000 physics ticks. Timings from fixed FPS or the dummy renderer are invalid for rendering claims. Use [the Blender procedure](BLENDER_PIPELINE.md) when editing Kestrel.

For the launcher, copy only the four files named above from the verified run to `build/Breakwater`. Clear any intentional `VALHALLA_GODOT_EXE` override in the launching shell to use the package. The final local release is `build/quay-20261231-123837`. Balanced averaged 60.24 FPS with 52.54 FPS 1% low and 17.190 ms p95 at 1080p output. The earlier Operation 01 reference is `build/quay-20261230-224354`. On the RTX 3050 Laptop, the capped Balanced run at 1080p output averaged 60.24 FPS over 43.98 measured seconds, with p95 17.03 ms, a 52.65 FPS 1% low and 1,772 MiB peak whole-device memory use.

The [Operation 02 report](CENTRAL_QUAY.md) includes the location, matched captures, per-tick measurement and video commands. [Test results](TEST_REPORT.md) and [current measurements](PERFORMANCE_REPORT.md) cover the updated build. Run the legacy suite and packaged timing test sequentially, with the desktop available. Avoid competing graphics captures during the real-time orbit assertion. Use the Blender 4.5.11 LTS build in the local author directory, pinned Godot and matching export template, Python, Git and FFmpeg for video.

## Files and ownership

New source includes `art/architecture/Archive.blend`, `world/Archive.glb`, the revised Kestrel pair, `world/archive.gd`, archive and paving shaders, `player/quay_contact.gd`, `tests/central_quay.*`, `tools/sole_report.py` and two Blender scripts. `world/quay_kit.gd` skips just the marked building at strip zero. The meshes and camera obstruction use the same collision. See `git diff --name-status 5a5b876..HEAD` for this operation's complete list. The earlier ownership map follows.

* `core/breakwater.{gd,tscn}`, `core/player_session.gd` and `core/exploration.gd` extend the existing session. The separate mission, actor reset scopes, tests and fitting mannequin remain intact.
* `core/asset_actor.gd`, `core/asset_library.gd`, `player/{motion_frame,player_controller,weapon_manager,mjolnir_projectile,stormbreaker_axe}.gd` integrate Kestrel with the existing control and weapon contracts. Source and runtime assets are in `art/hero` and `assets/character`. See [manifest](ASSET_MANIFEST.md).
* `world/{quay_kit,breakwater}.gd`, `shaders/{afterglow,foliage,quay_facade,quay_roof,quay_water}.gdshader` own generation, batching, materials and detail lifetime. Camera and physics support are decoupled from detail publication.
* `core/settings_manager.gd`, `ui/{menu_overlay,quay_title,quay_hud}.gd`, `project.godot`, `export_presets.cfg`, `Play-Valhalla.cmd` and `.gitattributes` cover presentation, startup and packaging.
* `tests/breakwater.*`, `tests/rig_smoke.gd`, `tools/{validate_breakwater,validate_phase2,forge_kestrel,export_hero}.py`, README and the reports under docs complete the change. Use `git diff --name-status e4480b2..HEAD` for the authoritative list including UIDs.

## What to work on next

**Instrument individual boot support at the archive ramp.** Start on the street at (−5, 0.08, −23), face the doors, move onto the ramp and pivot in both directions. Capture a separate ray under heel and toe, the active platform and the final skinned sole position in one skeleton-update callback. Re-run both flat reference sites. Preserve the controller and the existing planted-motion samples. The current plane approximation cannot distinguish the street and sidewalk under opposite feet. Sprint and stationary pivot still slide. Examine whether shortening the support interval or changing transfer timing reduces both the median and tail without increasing foot penetration.

Then inspect the entrance's thin trim collision and the visible joinery cutoff in motion. Recheck wet paving under camera movement and measure a dedicated close-up route before judging material cost. The broad flight benchmark does not isolate the lobby. Keep the geography, engine and harbor regression fixtures unchanged. No narrative, quests or additional combat are needed.

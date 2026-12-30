# Project Valhalla · Phase 2 foundation

## Play and reproduce

Use **Play** for the original three-wave harbor mission. Use **Explore** for free movement in the same coastal environment. Escape opens pause, where **Return to title** lets you switch modes. A new session starts on each entry. Exploration has no wave, relay, victory, defeat or mission restart. R belongs to the harbor. Settings persist through the existing ConfigFile. The last safe position and the state of loose objects live for one exploration session.

For the flight route, face down the lane from the exploration spawn. Walk with WASD, sprint with Shift, release Shift and jump with Space. Hold Space into the descent to hover. With the hammer held, look up slightly and hold Shift to climb. Level out above the sea wall. The pier has illuminated edge posts and a deck 8 m above datum. Turn back over the pier, release Shift to brake, then press C or Ctrl to dive. Fly back toward the harbor.

The baseline is Windows x86-64, Godot 4.4.1 stable build 49a5bc7b6, Vulkan Forward+, Jolt, Terrain3D 1.0.2, 1920 × 1080 and Balanced at 90% linear 3D resolution on an RTX 3050 Laptop GPU with 4 GiB. The checkout was on main at 2161e1e5506a869464fc7f7be3669f7dee5baa8e, tracking https://github.com/kanishkK-sync/Thor-game_valhalla.git. Its tracked tree was clean. Both local planning files were included with the revision in the verified local checkpoint `build/phase2-baseline/2161e1e.zip`. Extract it into a fresh folder to reproduce the prior project. The previous executable also remains in `build/phase1-windows`.

From the project root on Windows with Python 3 and the sibling portable editor, run

```powershell
python tools/validate_phase2.py --release
```

Use `--godot` for a different 4.4.1 console path. Add `--soak` for a ten-minute traversal run. Release generation requires the matching Windows x86-64 export templates. Run with the game focused. Focus loss intentionally pauses gameplay. Logs, CSV traces and the run manifest go under `build/validation/run-*`. The manifest records HEAD, working-tree status and a digest of the tested source, including new files. The runner copies the project into a temporary directory without import caches and isolates user settings. The normal Windows Desktop release embeds its game pack, excludes tests and needs the Terrain3D release DLL next to the executable. A separate disposable release changes the entry scene to exercise the test route.

## Session and encounter boundaries

- `core/player_session.gd` connects the active player, environment, terrain camera, audio and pause UI. The scene owns the lifetime of those objects. The shared coastal scene keeps its existing Player path for compatibility. The menu transition stops audio, waits for the mixer, frees the outgoing world and installs the new scene at a deferred boundary.
- `core/mission.gd` owns the harbor title, three waves, objective counters and results. `world/coastal_arena.gd` explicitly grants its SiegeSpawner permission to reset the harbor player. A standalone spawner defaults to its own subtree and has no player reset target. Props, relays, enemies, debris, scorch marks, projectiles and transient effects are selected inside the assigned scope. Player reset is opt-in.
- `core/exploration.tscn` and `core/exploration.gd` use the shared world with encounter creation disabled. The runway through the parked vehicles starts at (37, 2, 0). The pier is a collision and recovery fixture. Horizontal flight is unrestricted. The terrain and landing surfaces are finite.
- `player/recovery_policy.gd` retains the last static ground transform, including yaw, with 8 cm of clearance. Movement and camera impulses clear on recovery. The provider rejects nonfinite poses and velocities, falls below −18 m and, in exploration, positions beneath the solid central plaza. Harbor alone checks ±244 m. A future streamed world must validate support availability before restoring a saved anchor.
- The title and pause UI retain the existing controls and graphics settings. The active player samples the InputMap once per physics tick via `player/control_input.gd`. Weapon and traversal logic read the same semantic fields. Mouse deltas apply the current sensitivity and invert-Y setting. No InputMap remapping is required.

## Traversal contract

The controller selects one movement mode before the body moves, then resolves surface contact after `move_and_slide`. Floor contact ends a dive immediately. Compatibility properties for older test scenes map to that same mode. The controller owns displacement. Every mode can enter recovery on invalid input to the physics step.

| Mode | Entry, authority and exit | Current visual and camera response |
|---|---|---|
| GROUNDED | Supported floor, walk 7 m/s or sprint 11 m/s, 35 m/s² horizontal acceleration. Jump at 9.5 m/s or leave the edge to enter air. | Idle, walk or run from measured horizontal speed. Follow view, 75° or 65° when aiming. |
| AIRBORNE | Jump or loss of support. Gravity 24 m/s², directional control and one additional jump. Hold jump on descent to hover, Shift with hammer to fly, dive input to descend. | Legacy airborne pose, follow camera. |
| HOVER | Held jump while descending. Vertical speed limited to −1.5 m/s. Release for gravity, fly or dive. | Hover pose and normal follow. |
| FLIGHT | Airborne with Shift and available hammer. Exponential steering toward aim at 48 m/s, rate 3.5/s. Release for braking, lose hammer for air, or dive. | Flight pose, turn bank, lag and speed-based 75–92° FOV. |
| DIVE | Airborne dive takes priority and locks velocity to 55 m/s down until contact. | Legacy airborne pose with follow view. Contact triggers the existing impact once. |
| LANDING | First supported tick after air. Compression uses incoming speed. Ordinary ground control resumes on the next supported tick. | Ground locomotion, impact response and FOV return. |
| RECOVERY | Invalid motion or explicit session reset. Restore anchor or bounded spawn, cancel orbital camera and temporary time effects, clear velocity and re-evaluate support. | Reset pose, pitch, bank, recoil and FOV. The title retains its camera through startup. |

`player/camera_authority.gd` selects title, follow or orbit and synchronizes the terrain camera. The existing follow and orbital solvers both sweep against geometry. Pause freezes the active shot. A restart cancels the cinematic and returns control to follow. `core/session_clock.gd` is the only gameplay writer of time scale. Pause suspends the tree at 1× and drops hit-stop. Cinematic time runs at 0.32× and overrides hit-stop at 0.05×. Hit-stop uses a real-time deadline. Recovery clears outstanding effects. The paused cinematic retains elapsed time until resume.

`player/motion_frame.gd` publishes support, mode, real velocity, horizontal speed, vertical velocity, turn rate, forward direction and jump, takeoff, landing, attack and ability pulses. The existing AssetActor consumes it for cadence, pose and interruption. The hero continues to use `assets/models/hero.gltf`, its semantic clip adapter, Chest and Wrist mounts and eight-segment cape. Missing required hero features produce diagnostics. Optional gear still uses the existing fallback behavior.

## Blender source rig and export specification

The character source is `art/hero/Hero.blend`, authored in Blender 4.5.11 LTS. The previous 4.4.3 equipment scripts are independent. Open the source, select Hero in Pose Mode and choose an action in the Action Editor. This original segmented mannequin qualifies joint motion, sockets and export. It has rigid segment weights for fitting. It does not qualify final organic deformation.

- Use metres, unit object scale, neutral A pose and Z up in Blender. The rig looks along +Y in Blender, which exports to gameplay −Z. Reference height is 1.90 m. Use one stationary Root, then Pelvis, Spine, Chest, Neck and Head. Both branches use Shoulder, UpperArm, Forearm, Hand or Thigh, Shin, Foot, Toe with .L and .R suffixes. The manifest records every exported parent.
- WeaponSocket.L/R follow their respective hands. CapeSocket follows Chest. Keep consistent grip axes across clips. Keep the control rig in Blender. The eight CTRL_ hand, foot and pole controls are excluded from the 25-bone export. Bake edited IK to FK before exporting. Add finger chains for articulated grips, twist distribution after testing skin volume, and facial controls and corrective shapes when a final mesh is available. Keep cloth weights and attach points in Blender.
- Use `Hero_<Action>[_<Direction>]_<Loop|Once>`. The twelve action names and lengths in frames live in `art/hero/manifest.json`. Idle, forward walk and run, jump start, fall, two landings, flight start, continuous flight, left bank, dive and recovery are the qualification set. No root translation drives the player. The current hero's unusual foot hierarchy needs an explicit retarget pass before replacing its animation data.
- Export the saved source in a background process. The exporter checks version, action ranges, units and hierarchy, strips inactive control constraints from its working copy, exports selected skin and actions, imports the GLB back into Blender and promotes the verified file to `assets/character/HeroMotion.glb`. The source builder `tools/hero_pipeline.py --rebuild` is for reconstructing the mannequin and overwrites edits. Use the exporter below for normal changes.

```powershell
& $blender --background --factory-startup --python-exit-code 2 --python tools/export_hero.py
```

The pinned preset uses glTF 2.0 binary, Y up, deform bones, selected objects, 30 fps, sampling every frame from zero and no animation size optimization. Godot consumes the loop suffix during import. `core/hero_import.gd` restores the Blender identifiers and retains the engine loop flag. `tests/rig_smoke.gd` checks the skin, scale, facing, bone parents, action IDs, timing, loop flags and socket offsets at nine samples per clip.

## Qualification and measurements

The baseline executable opened outside the editor. The original five suites passed 25 model, 15 equipment, 24 combat, 24 showcase and 40 Gold Master checks. The synthetic asset fixture passed seven checks and the wet street test confirmed its landing decal. Balanced averaged 60.5 FPS with a p95 of 18.1 ms. A second baseline run with percentile instrumentation measured p50 16.70, p95 17.66 and p99 19.39 ms.

The route records Cartesian position, speed, movement mode, camera mode, FOV, frame interval, processing time, physics time, viewport rendering time and cumulative failures. The headless route also passed with render-loop caps of 30 and 120 FPS, with the physics clock unchanged. These headless runs test behavior. Use the Forward+ runs below to evaluate presentation.

During development a headless dummy-renderer import reported a null texture, and a fixed-FPS headless run timed out after printing its final result. We use graphical Forward+ imports and require process exit as well as assertions. Early tests exposed a spawn on a parked car, a deferred reset that stole the title camera, and stale transforms on scene teardown. The free lane, title guard and deferred world replacement address those failures. The Blender console also reported a user extension-cache write denial. The saved source, binary export and Blender reimport succeeded.

## Scope and next decisions

The renderer remains Forward+ with the existing three quality levels. For scanned surfaces, coat and flakes, parallax, foliage transmission, wetness and ripples, reflections, shadow cascades, atmosphere, shafts, smoke, distortion, motion blur and depth of field, compare a single effect on the same route with and without it. Record camera visibility, temporal artifacts, GPU pass time and residency. Provide a less expensive tier or disable the effect before accepting it. Use the existing per-preset settings path and keep weather data separate from individual material instances.

Use original Blender work and licensed generic materials. Record source URL, creator, exact license, acquisition date, original filename, modifications and final resource path per imported asset. The Phase 1 provenance gaps still apply. Future hair, cloth and straps should consume the same body motion and socket transforms as the cape, with bounded local springs, distance tiers and explicit recovery reset. The project still uses a single active player and a global event bus. Concurrent populated districts, persistent world saves, traffic and streaming need separate qualification.

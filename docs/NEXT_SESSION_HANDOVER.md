# Next session · Breakwater

Use the existing GitHub repository [kanishkK-sync/Thor-game_valhalla](https://github.com/kanishkK-sync/Thor-game_valhalla/tree/dev/valhalla-breakwater). The development branch is **dev/valhalla-breakwater**. Do not start again from the December audit or merge the prototype into the district. The local workspace is `C:\Users\kanishk\Documents\Projects\Thor-game_valhalla-main`. The latest commit is the branch tip, available via `git log -1 --oneline`. The last implementation revision is recorded below. Documentation-only updates can follow it.

| Checkpoint | Change |
|---|---|
| `e4480b2` | Phase 2 on main and local recovery ref `checkpoint/phase2-e4480b2`. |
| `16a9120` | Editable suit, 18 actions, round-trip exporter, skin and socket checks. |
| `561fcca` | First native district, movement integration, display controls and repeatable Windows replay. |
| `3b271a7` | Corrected visible deck contact, roof material, HVAC and tank collision, launcher path and repeat stress test. |

## Play, build and verify

The verified local [build folder](../build/Breakwater) has Valhalla.exe, libterrain.windows.release.x86_64.dll, Godot-notices.txt and Terrain3D-license.txt. Keep them together. Generated executables are ignored by Git. The title uses the game camera and a real rooftop. Explore starts on the central street. Jump and hold Shift to fly. Release Shift and hold Space to brake. C dives, a tap of Space pulls out, and Escape pauses. No mission trigger exists in this district.

Use PowerShell from the root. The paths below were discovered on this laptop. Elsewhere set the equivalent local paths. Keep the target desktop available for native foreground tests. User profiles in the automated build scripts are isolated.

```powershell
git status -sb
git fetch origin
git log -3 --oneline
$godot = 'C:\Users\kanishk\Documents\Projects\footballer\project valhalla\Godot-4.4.1\Godot_v4.4.1-stable_win64_console.exe'
& $godot --version
python -B tools/validate_breakwater.py --godot $godot
python -B tools/validate_phase2.py --release --godot $godot
```

The first runner creates a timestamped `build/quay-*` folder, including the verified output, logs, CSVs, pack listing and real frame captures. Only use an output that ends in VERIFIED. The second runner verifies the original models, harbor and both imported rigs, then runs an internal test-only legacy package. Do not distribute that test package. To run the full real-time ten-minute graphics soak, append `--soak` to the first runner. It skips the screenshot phase. For rapid physics regression on an imported disposable project copy use

```powershell
& $godot --path . --import
& $godot --path . --headless --fixed-fps 60 --quit-after 65000 res://tests/breakwater.tscn -- --stress
```

Require QUAY_FAILURES=0 and check the log for runtime errors. The stress flag requires 24 laps and at least 36,000 physics ticks. Timings from fixed FPS or the dummy renderer are invalid for rendering claims. Use [the Blender procedure](BLENDER_PIPELINE.md) when editing Kestrel.

For the launcher, copy only the four files named above from the verified run to `build/Breakwater`. Clear any intentional `VALHALLA_GODOT_EXE` override in the launching shell to use the package. The last local run is `build/quay-20261230-224354`. On the RTX 3050 Laptop, the capped Balanced run at 1080p output averaged 60.24 FPS over 43.98 measured seconds, with p95 17.03 ms, a 52.65 FPS 1% low and 1,772 MiB peak whole-device memory use.

## Files and ownership

* `core/breakwater.{gd,tscn}`, `core/player_session.gd` and `core/exploration.gd` extend the existing session. The separate mission, actor reset scopes, tests and fitting mannequin remain intact.
* `core/asset_actor.gd`, `core/asset_library.gd`, `player/{motion_frame,player_controller,weapon_manager,mjolnir_projectile,stormbreaker_axe}.gd` integrate Kestrel with the existing control and weapon contracts. Source and runtime assets are in `art/hero` and `assets/character`. See [manifest](ASSET_MANIFEST.md).
* `world/{quay_kit,breakwater}.gd`, `shaders/{afterglow,foliage,quay_facade,quay_roof,quay_water}.gdshader` own generation, batching, materials and detail lifetime. Camera and physics support are decoupled from detail publication.
* `core/settings_manager.gd`, `ui/{menu_overlay,quay_title,quay_hud}.gd`, `project.godot`, `export_presets.cfg`, `Play-Valhalla.cmd` and `.gitattributes` cover presentation, startup and packaging.
* `tests/breakwater.*`, `tests/rig_smoke.gd`, `tools/{validate_breakwater,validate_phase2,forge_kestrel,export_hero}.py`, README and the reports under docs complete the change. Use `git diff --name-status e4480b2..HEAD` for the authoritative list including UIDs.

## What to work on next

**Build a foot-contact test on the Central Quay sidewalk at x = −8 m, z = 17 m and its marked roof at (−26, 28.8, −23).** Track toe and heel world drift through a walk, sprint, brake, turn, takeoff, landing and curb transition. Record side-view clips at normal speed and quarter speed. Refine the Blender strides and suit deformation against those recordings. In the same block replace the repeated storefront with a modeled recessed lobby and verify the camera cannot enter it. Re-run the route before adding more geography.

Keep the [test report](TEST_REPORT.md), [performance report](PERFORMANCE_REPORT.md) and [engine decision](ENGINE_DECISION.md) together. Outstanding risks include first-launch compilation cost, unqualified alternate tiers, uniform architecture, no navigation streaming, no cross-session saves, static full-district collision cost and provenance gaps in old harbor assets. Preserve the Windows Godot 4.4.1 stack and the previous fixture. The user requires approval before engine migration. Keep current work focused on exploration and free of paid dependencies.

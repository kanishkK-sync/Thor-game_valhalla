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

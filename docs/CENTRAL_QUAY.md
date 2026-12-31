# Operation 02 · MARE Maritime Archive

31 December 2026 · Godot 4.4.1 · Windows x64 · `dev/valhalla-breakwater`

On the title screen choose **Explore**. Walk north along the boulevard from the starting spot. The new building is on the left, one shopfront beyond the starting block. Look for **MARE** on a green canopy with a copper crown. Turn left at the dropped curb. Walk under the canopy to the closed glass doors. Take off from the street to reach the amber corner markers on the roof. There is no separate interior level.

## Matched views

| View | Operation 01 | Operation 02 |
|---|---|---|
| Quay from the road | [Corner](validation/operation02/before-corner.png) | [Corner](validation/operation02/after-corner.png) |
| Entrance from the curb | [Storefront](validation/operation02/before-lobby.png) | [Loggia](validation/operation02/after-lobby.png) |
| Rooftop title | [Title](validation/operation02/before-title.png) | [Title](validation/operation02/after-title.png) |
| Start of exploration | [Street](validation/operation02/before-street.png) | [Street](validation/operation02/after-street.png) |
| Pause | [Pause](validation/operation02/before-pause.png) | [Pause](validation/operation02/after-pause.png) |
| Settings | [Settings](validation/operation02/before-settings.png) | [Settings](validation/operation02/after-settings.png) |

Corner and entrance are fixed inspection cameras in the running scene. The corner and lobby captures preceded the additional distant mesh. The other views come from Windows release replays using the final runtime assets. The same initial scene, menu commands and camera coordinates were used on both revisions. The title portrait shows the suit from a three-quarter angle. Screenshots are direct viewport saves.

## Architecture and rendering

The [Blender source](../art/architecture/Archive.blend) contains editable Fabric and Joinery meshes with live bevel and weighted normal modifiers. The [runtime asset](../world/Archive.glb) is exported in metres. The existing pad remains at (−26, 28.8, −23) with the free landing area between the original markers. A deep portal, stepped canopy, individually modelled fins, copper frames, display plinths, sail studies, service louvres and a ventilated plant room replace the repeated bay kit at this site. The arcade has an inclined approach. Camera and player query the same static collision. This includes the roof, equipment, doors, piers, plinths, canopy, screen fins and detailed trim. Lettering is surface decoration.

[Assembly](../world/archive.gd) uses three visual ranges. Joinery and typography disappear at 78 m with a 6 m joinery margin. At 115 m with 7 m hysteresis the structure switches to one vertex-coloured surface of 3,504 triangles without bevels. The full shape supplies collision at every distance. Mesh import also generates automatic LODs. Triangle collision stays resident when the details are culled. This is a one-building solution. Profile a simplified collision proxy before repeating it. The runtime materials use eight authored slots with no new image maps. [Stone and opaque glass](../shaders/archive.gdshader) use world-space patterning and distance filtering. [Paving](../shaders/quay_paving.gdshader) adds offset flagstones, joints, a brass seam and variable wet roughness. An early periodic puddle pattern produced conspicuous bright islands in the lobby view. The revised lower-contrast noise and higher minimum roughness removed that repeating pattern. A warm local light illuminates the recess. The neighboring wet road still uses the original shader.

See [rendering review](RENDERING_TECHNIQUES.md) for the eleven techniques. The district uses the existing sky, AGX and screen-space reflections with adjusted haze, contrast, ambient energy, SSAO and directional bias. No extra full-screen effect, downloaded textures, real glass transmission, planar reflection or ray tracing was introduced. The facade's dark windows and warm interior hints are stylized. Long streets still repeat outside this block.

## Character and motion

The edited [Kestrel.blend](../art/hero/Kestrel.blend) retains the original action names, frame ranges, sockets and hierarchy. The [runtime skin](../assets/character/Kestrel.glb) has 25 exported bones and 18 actions. The correction script rebakes the leg arcs in Blender, advances the foot backwards over the stance interval, restores ground-facing boots, adds pelvic weight transfer and opposite shoulder swing, and feathers thigh fabric and shoulder plates. Arm elevation during flight, launch and landing is shared with the clavicle. The original rigid grip and harness anchors stay attached to their parent bones. The motion tree selects run at normal keyboard speed, scales all three cycles and shortens the fast crossfades. The controller still owns movement. A Kestrel-only [skeleton modifier](../player/quay_contact.gd) solves the final two-link leg positions against the body support plane and allows one foot to turn at a time.

| Median horizontal movement for adjacent near-ground samples, mm per 60 Hz tick | Sidewalk before | Sidewalk after | Roof before | Roof after |
|---|---:|---:|---:|---:|
| Walk at 1.6 m/s | 16.48 | 0.00 | 16.48 | 0.00 |
| Run at 7 m/s | 86.08 | 0.00 | 86.08 | 0.00 |
| Sprint at 11 m/s | 147.22 | 27.63 | 147.23 | 27.62 |
| Standing turn | 11.27 | 11.17 | 11.23 | 11.20 |

The [fixture](../tests/central_quay.gd) starts at (−8, 0.15, 17) and (−26, 28.8, −23). It samples boot points 65 mm behind and 210 mm ahead of each ankle, 90 mm down. Consecutive samples count when both are within 25 mm of the body support plane. Heights are relative to the player's origin. These are proxies for contact. No per-foot ray tests are implied, especially at the sidewalk edge. In the original suit the probe read the animated pose directly. The revised probe caches the pose at skeleton update so it includes the new leg modifier. Tick windows for each 307-tick traversal are 18–84, 104–120, 136–160 and 190–214. Window selection excludes acceleration, braking, jump and launch. Those transitions are recorded for visual review.

Near-ground pair counts changed with the longer airborne phases. Walk went from 181 to 151 pairs on each site. Run went from 42 to 14 on the sidewalk and 42 to 12 on the roof. Sprint went from 43 and 42 to 20 on each. A rounded zero median does not rule out slip at the edges of stance. The deepest measured sprint penetration improved from 25.7 mm on the sidewalk and 19.6 mm on the roof to under 1 mm. Sprint still drifts. Standing turns show little numerical improvement. The current solve is designed for flat surfaces. Separate sole height queries, curved trajectories, crossed slopes, and corrective skin shapes remain open.

## Reproduce the recording

Use the console editor and the imported project per [handover](NEXT_SESSION_HANDOVER.md). Keep test preferences isolated. In PowerShell run

```powershell
$out = (New-Item -ItemType Directory -Force build/contact-review).FullName
& $godot --path . --fixed-fps 60 --resolution 1280x720 res://tests/central_quay.tscn -- "--output=$out" --movie
python -B tools/sole_report.py "$out/sole.csv"
ffmpeg -framerate 30 -i "$out/f%04d.jpg" -c:v libx264 -crf 17 -pix_fmt yuv420p "$out/normal.mp4"
ffmpeg -i "$out/normal.mp4" -vf "setpts=4*PTS" -r 30 -c:v libx264 -crf 18 "$out/quarter.mp4"
```

Normal and quarter-speed copies use the same frames from every second simulation tick. The camera tracks Kestrel from the side and records 333 frames covering both ground sequences, jumps, turns and the start of powered flight. The subsequent camera, curb and dive checks run separately. Review the local videos under `build/before02` and `build/central-final`. The synchronized comparison in `build/central-final/comparison.mp4` places Operation 01 on the left and Operation 02 on the right. Frame capture uses fixed time and GPU readback. [Performance figures](PERFORMANCE_REPORT.md) come from a separate wall-clock release run.

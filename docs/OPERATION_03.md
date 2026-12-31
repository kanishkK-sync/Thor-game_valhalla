# Breakwater · Operation 03

Open the [interactive comparison](validation/operation03/index.html) from a local checkout. Select a camera and drag across the image. The selector switches between the old light on the new geometry and the release daylight. On GitHub use the table below. The [recorded route](validation/operation03/compare.mp4) stacks Operation 02 above Operation 03.

[![Kestrel at Central Quay](validation/operation03/final-street.jpg)](validation/operation03/final-street.jpg)

## How to see it in play

Run **Play-Valhalla.cmd**, choose **Explore**, turn around at the starting point and walk toward the arched frontage and transit shelters. The MARE archive remains down the left sidewalk in the original travel direction. The first intersection brings the brick and glass corners into the same frame. Jump and hold Shift to accelerate. Release Shift and hold Space to brake, then use C above the marked deck to land. Escape opens the pause menu.

## What changed on inspection

* **Silhouette and construction.** The earlier visor, pale shoulder caps and uniform limbs read as separate shells. Kestrel now has a fitted underlayer, articulated pauldron and knee assemblies, ribbed flex sections, helmet cheek plates, vented mask, polarised lens, stitched harness, layered abdomen, gauntlets, jointed fingers and treaded boots. The first revision exposed a neck gap and cropped the crest. The final pass closed the gap, fitted the webbing and belt, and raised the inspection camera slightly. The gold chevron, blue shell, original animation contracts and sockets remain.
* **Street and rooftops.** Foundry arches, terrace bays and louvres now sit in front of the facade surfaces. Bourse, Roastery and Portico modules replace the old blank shop ribbon. Near bays use real projections and recesses. Glazing and interior depth are stylised. Canopies, shelter seating, grates, traffic beacons, crossing marks, setback roofs, solar racks, flues and planted beds give the approach and descent more cues. Inspection prompted a second tree pass, more roof variation and a correction to mechanical plant placement. Shelters gained resident support for the canopy, seat, rear and ends.
* **Lighting.** The early compressed HDR import failed to reproduce the source sky. The current import preserves the sky and the test reads back the panorama dimensions. Daylight makes the stone and paving easier to read. The original light comparison shows that most road glare was removed by material changes. The bright roof makes the landing cracks and small HUD text less pronounced. See [eleven rendering decisions](RENDERING_TECHNIQUES.md).
* **Motion and UI.** The ground camera now sits 3.38 m back, extending to about 4.23 m at speed before lag and obstruction. Flight adds up to 12° to the preferred field of view. Roll is gentler, acceleration and air braking are quicker and the landing dip respects the shake control. The existing controller, top speed, action set, HUD and pause structure remain. A closer title portrait, tracked section labels, grouped input and audio settings and a pause-safe fade keep the menu hierarchy consistent.

## Captured views

| View | Operation 02 | Operation 03 with 02 sky, sun and grade | Operation 03 release |
|---|---|---|---|
| Helmet and chest | [Before](validation/operation03/base-visor.jpg) | [Same light](validation/operation03/dusk-visor.jpg) | [Daylight](validation/operation03/final-visor.jpg) |
| Street level | [Before](validation/operation03/base-street.jpg) | [Same light](validation/operation03/dusk-street.jpg) | [Daylight](validation/operation03/final-street.jpg) |
| Shopfront | [Before](validation/operation03/base-shop.jpg) | [Same light](validation/operation03/dusk-shop.jpg) | [Daylight](validation/operation03/final-shop.jpg) |
| Intersection | [Before](validation/operation03/base-junction.jpg) | [Same light](validation/operation03/dusk-junction.jpg) | [Daylight](validation/operation03/final-junction.jpg) |
| Aerial overview | [Before](validation/operation03/base-district.jpg) | [Same light](validation/operation03/dusk-district.jpg) | [Daylight](validation/operation03/final-district.jpg) |
| Archive corner | [Before](validation/operation03/base-corner.jpg) | [Same light](validation/operation03/dusk-corner.jpg) | [Daylight](validation/operation03/final-corner.jpg) |
| Archive entrance | [Before](validation/operation03/base-lobby.jpg) | [Same light](validation/operation03/dusk-lobby.jpg) | [Daylight](validation/operation03/final-lobby.jpg) |
| Walking | [Before](validation/operation03/base-walk.jpg) | [Same light](validation/operation03/dusk-walk.jpg) | [Daylight](validation/operation03/final-walk.jpg) |
| Sprinting | [Before](validation/operation03/base-sprint.jpg) | [Same light](validation/operation03/dusk-sprint.jpg) | [Daylight](validation/operation03/final-sprint.jpg) |
| Low flight | [Before](validation/operation03/base-low.jpg) | [Same light](validation/operation03/dusk-low.jpg) | [Daylight](validation/operation03/final-low.jpg) |
| High flight | [Before](validation/operation03/base-high.jpg) | [Same light](validation/operation03/dusk-high.jpg) | [Daylight](validation/operation03/final-high.jpg) |
| Rooftop landing | [Before](validation/operation03/base-impact.jpg) | [Same light](validation/operation03/dusk-impact.jpg) | [Daylight](validation/operation03/final-impact.jpg) |
| Settled on roof | [Before](validation/operation03/base-roof.jpg) | [Same light](validation/operation03/dusk-roof.jpg) | [Daylight](validation/operation03/final-roof.jpg) |
| Main menu | [Before](validation/operation03/base-title.jpg) | [Same light](validation/operation03/dusk-title.jpg) | [Daylight](validation/operation03/final-title.jpg) |
| Title portrait | [Before](validation/operation03/base-portrait.jpg) | [Same light](validation/operation03/dusk-portrait.jpg) | [Daylight](validation/operation03/final-portrait.jpg) |
| Pause | [Before](validation/operation03/base-pause.jpg) | [Same light](validation/operation03/dusk-pause.jpg) | [Daylight](validation/operation03/final-pause.jpg) |
| Settings | [Before](validation/operation03/base-settings.jpg) | [Same light](validation/operation03/dusk-settings.jpg) | [Daylight](validation/operation03/final-settings.jpg) |
| Display and camera | [Before](validation/operation03/base-display.jpg) | [Same light](validation/operation03/dusk-display.jpg) | [Daylight](validation/operation03/final-display.jpg) |

The 54 JPEGs are quality-93 encodes of full-size 1920 × 1080 Godot viewport PNGs. No generative artwork or offline character renders are used. The baseline is the original game at `9e4c5c4` with the inspection fixture added in a disposable copy. The archive, shop, intersection and district cameras use the same transforms. The dusk visor uses the earlier framing. The new title and follow camera are deliberate changes. The flight captures use the same inputs, so acceleration, effects and exact positions can differ. The earlier-light mode restores the sky, sun, exposure, saturation, contrast, ambient energy, glow, SSAO and fog settings. It keeps the new shaders and meshes.

The [capture route](../tests/visual03.gd) uses the playable scene with scripted input at fixed 60 Hz. The silent movie samples every second tick at 1280 × 720, 193 frames per revision. It covers walking, sprint, takeoff, low flight, climb and braking. The landing is documented in separate impact and settled frames. The normal and quarter-speed reviews use the same captured samples. No optical flow or frame synthesis. Fixed-step recording says nothing about real-time frame pacing. See [measurements](PERFORMANCE_REPORT.md).

## Remaining visual limitations

This is a playable vertical slice. The armor still has rigid transitions and some visible plate junctions. The suit maps are procedural relief bakes. Fast planted steps still slide. Window rhythms, some rooftop services and the finite district edge remain apparent from altitude. Shopfronts are exterior sets, and thin trim, small street props and plants do not each have collision. The primary buildings, roof obstacles, shelters and archive support use simplified shapes. The case for further work is strongest on garment deformation, shop interiors, the transition from near geometry to painted distant windows, small HUD contrast on bright surfaces and the skyline boundary. The footprint, harbor and coastal scenes remain unchanged.

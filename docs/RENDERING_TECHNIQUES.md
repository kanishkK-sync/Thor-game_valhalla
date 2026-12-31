# Operation 03 · Rendering decisions

Compare [the original road](validation/operation03/base-junction.jpg), [replacement with the earlier light](validation/operation03/dusk-junction.jpg) and [release daylight](validation/operation03/final-junction.jpg). The middle image isolates most of the surface and geometry changes. A new sun angle, the [Poly Haven sky](ASSET_MANIFEST.md), AgX, reduced bloom and lower fog density then make the crown of the road, brick reveals and foliage easier to read. The shader caps the brightest sky samples separately for the visible background and ambient lighting. A directional sun supplies direct illumination. This is a static time of day.

| Technique | Decision for this scene |
|---|---|
| Photoscanned surfaces | Use three photo-based PBR sets for asphalt, masonry and concrete. The [manifest](ASSET_MANIFEST.md) explains the available capture provenance. Normal and roughness maps preserve relief when specular glare falls away. |
| Clear coat | Use a 0.09 layer on the blue K3 panels only. Keep textile, rubber, exposed metal and visor separate. [Close view](validation/operation03/final-visor.jpg) |
| Parallax occlusion | Defer. The near arches, balcony edges, mullions and doors have geometry. Ray marching at grazing angles would compete with window filtering. |
| Dynamic reflections | Retain Godot SSR on Balanced plus sky radiance. Glazing is an opaque approximation. Off-screen objects may vanish from reflections. Asphalt roughness bottoms out at 0.37 and the specular response is restrained. |
| Vegetation translucency | Darken the cutout crowns and reduce backlight. The result is a two-sided lighting approximation. [Street](validation/operation03/final-street.jpg) |
| Cascaded shadows | Keep blended directional splits and the Balanced 62 m distance. SSAO at 1.38 and local joint shading support small contact details. |
| Ripples | Remove the earlier road-wide ripple effect from the active district. Static moisture and wheel paths suit the drier street. The previous shader remains available to legacy scenes. |
| Volumetric smoke | Defer. No continuous emission source on this route. Atmospheric fog remains active on Balanced. |
| Heat haze | Defer. Distortion would compete with the fine geometry moving past Kestrel at cruise speed. |
| God rays | Existing scattering and shadows provide some atmospheric depth. No dedicated shaft pass. |
| Per-object motion blur | Defer. The suit silhouette and roof approach need clear edges. Camera distance, bank, speed and lens changes convey acceleration. |

These are visual design decisions. The [profile](PERFORMANCE_REPORT.md) measures the combined release. It does not establish individual millisecond savings for the deferred effects.

# Operation 02 · Central Quay rendering review

Compare [the original entrance](validation/operation02/before-lobby.png) with [the current entrance](validation/operation02/after-lobby.png). In particular, check the depth of the soffit, the floor joints, the illuminated entrance and the repeated stone bays around the corner. [Technical notes](CENTRAL_QUAY.md) describe the three visual ranges and the first paving pass that was rejected during inspection.

* Retained current screen-space reflections, cascaded sun shadows and procedural road ripples. Ground roughness varies by spatial noise. The local profile reduces the bright wet patches seen on the first iteration. Screen-edge losses remain possible. The glazing uses opaque reflection and emissive colour.
* Preserved the existing suit coat, lit leaf approximation and atmospheric scattering. Sky radiance is static. The archive uses geometry for façade depth. These changes do not establish a separate light-shaft or subsurface-scattering pass.
* No photoscans or parallax occlusion were necessary for the modelled entrance. Heat haze, volumetric smoke and per-object motion blur remain deferred. No new full-screen pass was justified by these captures. No isolated technique benchmark was performed.
* Tuned SSAO, shadow bias, ambient level and distance haze for the selected block. This provides local darkening and existing shadow-map contact. There is no separate contact-shadow ray pass. No automatic exposure, dynamic GI or colour LUT was added. The existing AGX response and contrast control set the grade.

The following review and imagery belong to Operation 01.

# Rendering review · Breakwater

The [harbor baseline](PROJECT_AUDIT_PHASE1.md) and this branch use Godot 4.4.1 Forward+ on the same 4 GiB device. The new district is a separate environment and art pass. Its route measures the whole scene. The images below show the final Windows test export. None of the eleven effects has yet passed an independent visual, GPU and residency gate.

[Street](validation/breakwater-street.png) · [flight](validation/breakwater-flight.png) · [impact](validation/breakwater-impact.png) · [roof](validation/breakwater-roof.png) · [title](validation/breakwater-title.png)

## Observations from the actual renderer

The first district capture had pale glass, excessive atmospheric veiling, tree canopies made of obvious spheres and a luminous visor band visible across the back of the head. The next pass reduced ambient and volumetric intensity, differentiated glass and masonry, added backlit, wind-displaced foliage clusters, interrupted the helmet band with a vented nape and improved the chest trim. The central wet boulevard now has a warm horizon against cooler facades. Kestrel is more legible against the street. The title uses the actual animated skin, a dedicated light and a rooftop camera. Remaining weaknesses include long straight sightlines, repeating towers, empty side streets, repeated roof layouts and coarse glove and shoulder shapes. There are no pedestrians or moving cars. A still cannot certify stable shadows, foot contact or transition quality.

| Requested technology | Exposure in this branch | Cost and next isolated check |
|---|---|---|
| Photoscanned assets | No scan imported. Procedural wall and wet asphalt establish the reference. | Trial one licensed 1K pavement set. Compare tile scale, repetition, close normals and mip residency with the current shader. Keep the procedural surface as fallback. |
| Clear coat and flakes | Existing metal detail and clear coat are used on suit metal. The procedural detail is brushed grain. No discrete flake BRDF. | Compare roughness and highlight shimmer on a fixed helmet turn. Disable coat and grain independently before investing in painted flakes. |
| Reflections | Sky reflection plus preset SSR, explicit sky-only override. Low drops SSR. | Review screen-edge loss on a walking camera and street reflections. Measure SSR at 24/48/72 steps. No hardware RT. |
| Parallax occlusion | Deferred on flat walls. Facade recesses are shaded patterns with real fins, bay frames and canopies. | Test near-camera masonry only with step caps and a distance fade. Reject grazing shimmer or loss of depth readability. |
| Leaf translucency | Backlight approximation, displaced alpha-cutout canopy clusters and wind. Only resident detail carries foliage. | Compare against opaque clusters and card LOD at distance. Check shadow stipple and overdraw. This is early foliage art. |
| Cascaded shadows | 2048 directional atlas, split blending, 43/62/80/135 m by city quality. Existing camera follows the hero. | Compare landing silhouette and contact at sunset on every tier. Street shadow loss at long range remains visible. |
| Ripples | Existing wet asphalt uses analytic expanding rings, noise roughness and reflection response. Offshore sea uses time-varying normals. | Compare dry/wet and disable ring calculations for the dry interval. No fluid simulation or local wave propagation. |
| Volumetric smoke | Harbor retains its fog volume and VFX. No district smoke emitters. | Trial one vent behind a building. Compare bounded fog, sprite overdraw and omitted low-tier effect before propagation to other roofs. |
| Heat haze | Deferred. No district heat source merits a screen copy yet. | Trial a local distortion patch near exhaust and measure transparency and foreground leakage. Off by default. |
| God rays | A directional sun, anisotropic fog and depth haze supply scattering. Low or Light omits volumetrics. | Verify visible shafts and temporal stability through occluders before calling this a dedicated light-shaft feature. |
| Per-object motion blur | No blur pass or simulated blur setting. Bank, speed FOV and a hand trail carry speed. | Confirm skeletal and object velocities, disocclusion and compositor cost before any opt-in blur. Preserve the clear default. |

The current presentation uses AGX tonemapping, a static sky radiance map, ambient sky light, SSAO, limited glow and TAA. City High and Ultra add MSAA at 2× and 4×. The optional Ultra preset is unqualified on the reference device. Sky light approximates indirect lighting. No dynamic GI, time of day, depth of field, automatic resolution scaling, or general weather simulation was added. See [performance](PERFORMANCE_REPORT.md) for whole-route sampling.

## Geometry and scheduling

[Quay kit](../world/quay_kit.gd) creates deterministic per-strip recipes. Seven strips are 360 × 108 m each. A street surface, sidewalks, building shells, cores, towers, navigation markings and their principal colliders are built once. A landing pad's yellow corners are surface marks. The [roof membrane](../shaders/quay_roof.gdshader) and Jolt deck now agree in height after correcting an 11 cm offset. Tanks and air units have resident box colliders, so the round tanks have extra support at the corners. Decorative trims, benches, lamps, canopies and trees still lack full collision. Low-angle gameplay reveals small intersections. Props and districts have no persistent save data.

The [district owner](../world/breakwater.gd) computes near recipes on at most two workers. They manipulate only private value data. The main thread creates MultiMeshes, polls and joins jobs, discards stale results, activates at most one finished strip per frame, and drains outstanding jobs at teardown. Request below 1.8 strip lengths, release beyond 2.32. All-direction support avoids a stale roof anchor on a rapid return. Static collision cost still grows with the area. These are generated detail cells. There is no streaming of disk-backed districts, navigation, collision or textures yet.

[Godot MultiMesh](https://docs.godotengine.org/en/4.4/tutorials/performance/using_multimesh.html) culls batches together. The present long strips trade few submissions for excess invisible geometry. Test smaller groups in the cross-street direction before adding signs or more storefronts. Preserve [thread-safe boundaries](https://docs.godotengine.org/en/4.4/tutorials/performance/thread_safe_apis.html), test loaded resource lifetime on reversal and use [occluders](https://docs.godotengine.org/en/4.4/tutorials/3d/occlusion_culling.html) only after comparing street and aerial CPU cost.

# Cinematic Metropolis rendering study

[Captured images](validation/operation07/lab) · [All 1,320 GPU observations](validation/operation07/lighting.csv) · [Medians and p95](validation/operation07/gpu_ms.json) · [Test scene](../tests/lighting_lab.gd)

The RTX 3050 Laptop rendered the live world at 1920 × 1080 Balanced. The camera and simulation were held still while rendering continued. Each variant had 32 warm-up frames, 60 Godot viewport GPU readings and one subsequent PNG readback. The gallery contains JPEG copies of those captures. Times below are the lower median in milliseconds. These are whole-view comparisons, including material and pipeline changes. Changes smaller than ordinary drift should be treated as unresolved. This single pass does not predict costs for every view or show that the timings add together.

The [street reference](validation/operation07/lab/street.jpg) started at 4.462 and ended at 4.458. The [bay](validation/operation07/lab/bay.jpg) ranged from 3.474 to 3.477. The [portrait](validation/operation07/lab/portrait.jpg) varied from 5.102 to 4.931, enough to mask the cost of small material changes. Check the moving routes in the [performance report](PERFORMANCE_REPORT.md) separately.

| Technique | Measured comparison in ms | Decision and fallback |
| --- | --- | --- |
| Photographic PBR | Street 4.462, [asphalt and brick texture reads removed](validation/operation07/lab/plain.jpg) 4.345 | Keep existing Poly Haven maps for grain and mortar. Trilinear filtering is available. Some of the paving remains visible in the control. |
| Clear coat | Portrait 5.102 to 4.931, [uncoated](validation/operation07/lab/bare.jpg) 4.935 | Cost unresolved. Keep the existing single coated surface. Regular roughness handles the remaining suit. |
| Dynamic reflections | Street 4.462, [sky only](validation/operation07/lab/sky_only.jpg) 4.246 | Restrict screen-space reflections to 24 steps on Balanced. Use sky only on Low or via Reflections. Off-screen objects cannot be reconstructed. |
| Parallax occlusion | Street 4.462, [ten-step trial](validation/operation07/lab/parallax.jpg) 4.851, p95 5.929 | The trial used wear as a height proxy. The difference on the road was small and the source has no calibrated height. Ship normal mapping. |
| Leaf translucency | Street 4.462, [backlight off](validation/operation07/lab/opaque.jpg) 4.464 | Retain subtle backlighting on clustered foliage. Light effects removes it. This is a shading approximation. |
| Cascaded shadows | Street 4.462, [orthogonal map](validation/operation07/lab/one_shadow.jpg) 4.306 | Keep cascades to hold near contact and limit their range to 62 m on Balanced or 43 m on Short. |
| Water ripples | Bay 3.474, [normal perturbation off](validation/operation07/lab/flat_sea.jpg) 3.434 | Keep analytic moving waves. Light effects flattens the small normal variation. No interactive fluid solver was benchmarked. |
| Volumetric smoke | Street 4.462, [single ellipsoidal fog volume](validation/operation07/lab/plume.jpg) 4.464 | No convincing plume in the capture. Omit the volume. This only screens a static density proxy, with no simulated smoke. |
| Heat haze | Street 4.462, [9 × 3 m screen-reading quad](validation/operation07/lab/distortion.jpg) 4.657 | Omit. The additional screen read and refraction can distort a traffic silhouette. |
| Light shafts | Street 4.462, [denser anisotropic fog](validation/operation07/lab/shafts.jpg) 4.462 | The stronger scatter obscures the street. Keep a light volume with the existing shadowed sun. Light effects disables the volume. |
| Object motion blur | [Rigid vehicle](validation/operation07/lab/vehicle.jpg) 4.503, [nine-tap blur](validation/operation07/lab/rigid_blur.jpg) 4.686 | Omit. The test projects a 9.5 m/s rigid translation over a single frame and samples inside the vehicle mesh. It blurs the edges and omits skinned velocity. No estimate for a full motion-vector pipeline. |
| Atmospheric scattering | Bay 3.474, [fog and volume disabled](validation/operation07/lab/no_air.jpg) 3.252, [coast disabled](validation/operation07/lab/no_coast.jpg) 3.475 | Distance fog, a thin volume and a sky-only two-layer ridge soften the horizon. Keep the HDR lighting probe separate. Light effects keeps distance fog and drops volume and ridges. |
| Ambient light | Portrait 5.102 to 4.931, [flat ambient](validation/operation07/lab/flat_light.jpg) 4.893 | Use the existing HDR sky for directional fill. Flat ambient was an isolated control. Low retains the sky and drops SSAO. |

The captured effect variants are excluded from the playable pack. The in-game Display and camera controls change presets, render scale, reflection method, effect detail, shadow range and filtering. Use the Low preset with default overrides for the least expensive combination. The original Kestrel and environment maps remain covered by the [asset manifest](ASSET_MANIFEST.md).

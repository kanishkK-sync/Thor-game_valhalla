# Unbound · Tool evaluation

All trials used disposable files under `build/isolated05`. No output from the tools below ships with the game. The production model was edited and exported with Blender 4.5.11 LTS. The game remains on Godot 4.4.1.

## Material Maker 1.8

The [Windows release](https://github.com/RodZill4/material-maker/releases/tag/1.8) matched its published SHA-256 `4dc604a09b8f2143f429aaba42e0829a83137c4e8b0d91b79d610c542c5ee9ff`. Its bundled command-line documentation describes an export from a graph to a Godot target. I tried the bundled bricks.ptex graph with a private user profile, a disposable output folder and the following argument pattern.

```
material_maker.exe --export-material --target Godot -o <out> <bricks.ptex>
```

The executable initialized Vulkan on the 3050 and reached the export stage. It produced no usable maps. Retrying from the current directory and with absolute forward-slash paths returned Windows exit code 0xC0000005. Creating the missing user export_targets directory removed the diagnostic for that directory but the process still failed. The cause is unresolved. This rules out relying on this CLI configuration for a repeatable build. It says nothing about interactive authoring. The existing licensed PBR textures remain in use.

## meshoptimizer / gltfpack 1.3

The [Windows archive](https://github.com/zeux/meshoptimizer/releases/tag/v1.3) matched `f6e9c09d66af23da3da71b86f0652d2413e81c734e0aecd1cd3d0e6e6e8645c0`. I tested a disposable copy using [named node and material retention](https://github.com/zeux/meshoptimizer/blob/master/gltf/README.md) with quantization off.

```
gltfpack -i world/PortKit.glb -o build/isolated05/kit.glb -kn -km -noq -v
```

The file shrank from 227,732 to 200,780 bytes (11.8%). All eight node names remained present. The largest difference in POSITION accessor min/max was under 0.000000005 m. The tool reported eight draws, 3,156 triangles and 6,312 vertices before and after. A smaller source file alone does not establish faster Godot rendering. Keep the authored file. The runtime agent meshes instead use Godot's index cache optimization. The animated rig did not pass through a mesh rewriter.

## Higgsfield 1.5.65

The [official Blender extension page](https://higgsfield.ai/plugins/blender) leads to the [publisher manifest](https://hf-adobe-updates.higgsfield.ai/blender/manifest.json). The ZIP matched SHA-256 `2b5a262ccfa084b817e271b65f80f83ca85d4f180d8f447d2418e81ff116b98d`. Its manifest declares a minimum Blender version of 5.1.0 and GPL-3.0-or-later for the add-on. The add-on license does not certify rights to generated assets.

The isolated [Blender 5.1.2 portable build](https://download.blender.org/release/Blender5.1/) matched the publisher's [checksum list](https://download.blender.org/release/Blender5.1/blender-5.1.2.sha256). The test used factory startup, disabled auto-execution, offline mode and separate profile, configuration, temporary and extension directories. Manifest validation and local installation succeeded. The registration probe checked the Blender version, offline state and profile path, installed a Python audit hook denying socket connections, binds, DNS requests and child commands, enabled the extension transiently, verified the scene property, disabled it and verified removal.

Registration and removal passed. An Amplitude analytics worker raised `RuntimeError: cannot schedule new futures after shutdown` during interpreter exit, despite process status zero. Treat this as an incomplete compatibility result. No sign-in, credits, generation requests, project uploads or asset imports occurred. Blender 4.5 never loaded the extension. Do not promote generated content without explicit cost approval where applicable, confirmed rights, mesh and UV inspection, material review, rig validation and an in-engine benchmark.

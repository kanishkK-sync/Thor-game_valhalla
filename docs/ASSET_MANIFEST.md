# Operation 07 · Cinematic Metropolis

The three updated Blender libraries, animation keys, street rig and palette, vehicle bodies and LODs, interface crest, skyline shading and original kit details were authored for this project. See the [source and export guide](BLENDER_PIPELINE.md) and [hashes and export checks](validation/operation07/authoring.json). The loading PNG was rasterized from [the project vector mark](../ui/flight_mark.svg) with Godot. Interface fonts use installed system faces. No fonts are redistributed.

The existing Kestrel surface maps and Poly Haven HDR sky, brick, concrete and asphalt retain their earlier provenance below. No new third-party art, generated meshes, plugins, music or commercial-game content were imported. Godot notices and the Terrain3D license accompany the Windows package. All comparison imagery comes from running Godot scenes. FFmpeg encodes the silent replays. Blender, FFmpeg and the rendering experiment are excluded from the release.

# Operation 06 · Living Metropolis

The [nine keyed actions](../tools/author_metropolis.py), [four new PortKit modules](../tools/forge_port.py), skyline and street geometry, surface variation, road markings, support and traffic code are original project work. Existing Kestrel and PortKit sources and their runtime GLBs have been updated in place. The Operation 03 surface, lighting and font credits below still apply. No new third-party art, sound, fonts, generators or plug-ins ship. The Windows archive includes Godot and Terrain3D notices. The [review gallery](validation/operation06/index.html) uses in-engine stills and silent gameplay footage from this project. Blender and FFmpeg are production tools only.

# Operation 05 · Unbound

The suit mesh and pleated joints are original changes to the existing Kestrel source. The new structural elements, street furniture, pedestrian details and shader code are original project work. Materials and source licenses from Operations 03 and 04 continue to apply. No new third-party assets, generated meshes or music enter the executable. [Tool trials](UNBOUND_TOOLS.md) took place under the ignored local build directory. The interactive comparison uses game captures and a silent recording from the project itself.

# Operation 04 · City extensions

Ember Yards, Meridian Reach, the landmark geometry, district skyline shader, vehicle and pedestrian meshes, bearing display and inspection fixture are original project work. [CityCell](../world/city_cell.gd) and [Promenade](../world/promenade.gd) author the new geometry in code. The existing PortKit GLB and Operation 03 surface maps, daylight and character are reused. No third-party models, textures, audio, fonts or add-ons were acquired for this operation. The supplied external images were not embedded. [The gameplay captures](OPERATION_04.md) come from the live Godot scene.

# Operation 03 · Port kit, materials and Kestrel

The new [PortKit source](../art/architecture/PortKit.blend), [kit generator](../tools/forge_port.py), [tailored suit](../art/hero/Kestrel.blend), suit map bakes, shaders, geometry layouts and UI revisions are original project work. Blender and FFmpeg are authoring tools only. The release keeps the Godot and Terrain3D notices. No third-party character, city model, music or fonts were added.

## Source photography

The following assets were obtained from Poly Haven under [CC0](https://polyhaven.com/license). Direct file URLs, SHA-256 and sizes are in the [asset inventory](validation/operation03/assets.json). Sources were checked against the published download lengths and MD5 values. The project includes local copies and requires no runtime download. Poly Haven describes both [photogrammetry and photometric stereo](https://docs.polyhaven.com/en/faq). Individual catalog records do not establish which process was used for each map.

| Source | Credit | Use in Breakwater |
|---|---|---|
| [Asphalt 02](https://polyhaven.com/a/asphalt_02) | Rob Tuytel | 3 m road aggregate, fissures and surface response |
| [Brick Wall 001](https://polyhaven.com/a/brick_wall_001) | Dimitrios Savva, photography · Rob Tuytel, processing | Exposed masonry between windows |
| [Concrete Wall 004](https://polyhaven.com/a/concrete_wall_004) | Charlotte Baglioni, photography · Dario Barresi, processing | 2 m surface detail on paving |
| [Kloofendal 48d Partly Cloudy Pure Sky](https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky) | Greg Zaal, original · Jarod Guest, sky edits | 2048 × 1024 Radiance panorama |

Each surface uses one 1K diffuse, one OpenGL tangent-space normal and one roughness JPEG. The HDRI remains HDR at import. Four additional 512² Kestrel maps come from [the project baker](../tools/bake_suit.py). The inventory includes the source and runtime model pairs. Release pack checks require the block, archive, suit, representative maps and sky. Complete source attribution lives here and the title credits identify Poly Haven.

# Operation 02 · project-authored additions

31 December 2026. [Archive.blend](../art/architecture/Archive.blend), [Archive.glb](../world/Archive.glb), archive and paving shaders, sign layouts, display sculptures and the title emblem were created in this project. The [Kestrel revision](BLENDER_PIPELINE.md) edits the original project-owned rig. No new licensed models, photos, third-party textures, fonts, music or runtime dependencies were added. Existing owner terms apply. Preserve the existing Godot and Terrain3D notices.

The packager now requires both Kestrel.glb and Archive.glb. The latter lives under world. The filter under assets remains the same. Runtime SHA-256 digests are `36975425277C95197B175440218D692F5A5330B29A399A0729F1AB6A5E7C1358` for the suit and `D0B8CFBE5A079E1E0CF05945F4E6B24132182A60ED9461712B09EC196795F94C` for the archive. The images under validation/operation02 were captured in Godot. Local review MP4s are silent FFmpeg encodes of the captured frames.

# Asset provenance · Breakwater

The source checkout includes historical game assets with incomplete provenance. They remain available to internal regression scenes only. Project ownership here describes where the content came from. It does not grant a public license to reuse the original project.

| Asset and creator | Source and local path | Changes and runtime use | License, attribution and restrictions |
|---|---|---|---|
| Kestrel flight suit and 18 actions · Project Valhalla | [Phase 2 fitting source](https://github.com/kanishkK-sync/Thor-game_valhalla/blob/e4480b2/art/hero/Hero.blend), [editable suit](../art/hero/Kestrel.blend), [manifest](../art/hero/kestrel.json) | New authored panel mesh, weighted suit, glove fittings, helm, layered gestures and sampled animation. [GLB](../assets/character/Kestrel.glb) via [exporter](../tools/export_hero.py). Created 30 Dec 2026. | Original project work using the project-owned fitting rig. No external model, texture or motion clip used in this suit. Public reuse terms remain with the owner. |
| Breakwater kit, sky, foliage and sea · Project Valhalla | [Kit](../world/quay_kit.gd), [renderer](../world/breakwater.gd), [shaders](../shaders) | Original deterministic geometry and shaders, plus existing project-authored wet asphalt and runtime material finish. No downloaded scans or branded listings. | Project work. Preserve source authorship. No third-party art imported for this pass. |
| Audio and fonts | [Runtime audio](../audio/storm_audio_director.gd), [interface](../ui/menu_overlay.gd) | Existing generated audio buses, wind, impacts and procedural score. System font lookup uses Bahnschrift or local fallback. | No new music or audio files. No Windows font files copied, embedded or redistributed. |
| Godot contributors, including bundled Jolt | [Godot 4.4.1 stable](https://github.com/godotengine/godot/releases/tag/4.4.1-stable) · external editor and templates | Stock Windows x64 export template and built-in libraries. No added standalone physics plugin. | MIT engine and bundled third-party terms. Keep the generated Godot-notices.txt with the game. It includes engine license, third-party credits and texts from the template. |
| Terrain3D contributors | [1.0.2-stable](https://github.com/TokisanGames/Terrain3D/releases/tag/v1.0.2-stable), [license](../addons/terrain_3d/LICENSE.txt) | Existing native plugin at `addons/terrain_3d`. The coast fixture uses the saved terrain. Release DLL accompanies the executable. | MIT. Include copyright and permission notice. |
| Legacy imported models · provenance missing | [Original project inventory](PROJECT_AUDIT_PHASE1.md), `assets/models/{hero,Suit,alien_trooper,alien_drone,alien_mech}.gltf`, `car.glb`, associated images and `assets/textures/imported` | Pre-existing imported hero, enemies, vehicle and generated texture wrappers. Creator, source URLs, original grants and attribution unknown. | Excluded from playable export. Retain in the existing history for local regression. Obtain per-item proof before any distribution. |
| Existing franchise-associated equipment | `assets/models/{custom_mjolnir,custom_stormbreaker,sakaaran_shield}.glb`, maps, [equipment tool](../tools/forge_equipment.py) and historical screenshots | Existing local generation history does not establish branding/design permissions. | Excluded. Legacy ability and weapon class identifiers remain in source for compatibility. Review naming and design before commercial release. |

## Release boundary

Use [validate_breakwater.py](../tools/validate_breakwater.py). Its isolated copy accepts only Kestrel.glb and its sidecar under assets. The normal preset excludes historical models, cached textures, mannequin, tests, docs and tools. The validator checks the embedded PCK table, requires the new skin and rejects known legacy payloads. `pack.txt` is the actual file list. Do not redistribute the temporary test export from validate_phase2.py or an arbitrary editor pack. The repository predates this audit and has not been rewritten.

For future acquisitions, record creator, item URL, date, original filename and checksum, exact license revision and attribution, local path, edits, exported resolutions, and source versus compiled redistribution rights before staging files. No new paid pack, external texture collection or engine integration was needed.

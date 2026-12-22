class_name CoastalLandscape
extends Node3D
## Deterministic one-metre heightfield feeding Terrain3D's native clipmap and Jolt collision.
var terrain: Terrain3D
const MAP_SIZE: int = 512

static func elevation(x: float, z: float) -> float:
	var coast := -108.0 + sin(x * 0.027) * 10.0
	var shore := smoothstep(coast - 32.0, coast + 18.0, z)
	var edge := smoothstep(92.0, 148.0, maxf(absf(x), z))
	var cliffs := (18.0 + sin(x * 0.045) * 8.0 + sin(z * 0.067) * 5.0) * edge
	cliffs += (absf(sin(x*0.18+cos(z*0.07)))*3.5 + sin(z*0.23)*1.2) * edge
	var road := 1.0 - smoothstep(6.0, 12.0, absf(x - 80.0))
	cliffs = lerpf(cliffs, clampf((z - 60.0) * 0.12, 0.0, 18.0), road * smoothstep(70, 110, z))
	var crater := Vector2(x - 125.0, z - 30.0).length()
	var bowl := -7.0 * exp(-crater * crater / 140.0) + 2.5 * exp(-pow((crater - 16.0) / 3.0, 2.0))
	return lerpf(-10.0, -0.16 + cliffs + bowl, shore)

func _ready() -> void:
	if has_node("Terrain3D"):
		terrain = $Terrain3D
		terrain.set_camera(get_viewport().get_camera_3d())
		add_to_group("landscape")
		return
	terrain = Terrain3D.new()
	terrain.name = "Terrain3D"
	# Runtime generated assets have no resource path for Terrain3D's editor-cache reload.
	terrain.free_editor_textures = false
	terrain.region_size = 256
	terrain.mesh_size = 32
	terrain.mesh_lods = 6
	terrain.collision_radius = 64
	terrain.material = Terrain3DMaterial.new()
	terrain.material.world_background = 0
	terrain.assets = Terrain3DAssets.new()
	for index in range(3):
		var asset := Terrain3DTextureAsset.new()
		asset.name = ["Wet coastal sand", "Layered basalt", "Roadbed aggregate"][index]
		var albedo := Image.create(128,128,true,Image.FORMAT_RGBA8)
		var normal := Image.create(128,128,true,Image.FORMAT_RGBA8)
		var color: Color = [Color(0.28,0.24,0.17),Color(0.12,0.145,0.16),Color(0.08,0.1,0.12)][index]
		for y in range(128):
			for x in range(128):
				var grain := sin(x * 12.989 + y * 78.233) * 43758.545
				grain = grain - floorf(grain)
				var strata := sin(y * 0.5 + sin(x * 0.08)) * 0.12 if index == 1 else 0.0
				albedo.set_pixel(x,y,Color(color * (0.8 + grain * 0.4 + strata),grain))
				normal.set_pixel(x,y,Color(0.5 + (grain-0.5)*0.06,0.5 + strata*0.2,1,(0.68 if index == 1 else 0.45)+grain*0.2))
		albedo.generate_mipmaps()
		normal.generate_mipmaps()
		asset.albedo_texture = ImageTexture.create_from_image(albedo)
		asset.normal_texture = ImageTexture.create_from_image(normal)
		asset.uv_scale = 0.35
		asset.normal_depth = 0.25
		terrain.assets.set_texture(index,asset)
	add_child(terrain)
	var heights := Image.create(MAP_SIZE,MAP_SIZE,false,Image.FORMAT_RF)
	var colors := Image.create(MAP_SIZE,MAP_SIZE,false,Image.FORMAT_RGBA8)
	var bits := PackedByteArray()
	bits.resize(MAP_SIZE * MAP_SIZE * 4)
	for z in range(MAP_SIZE):
		for x in range(MAP_SIZE):
			var wx := float(x - 256)
			var wz := float(z - 256)
			var h := elevation(wx,wz)
			heights.set_pixel(x,z,Color(h,0,0))
			var slope := Vector2(elevation(wx+1,wz)-h,elevation(wx,wz+1)-h).length()
			var rock := clampf(slope * 1.7 + smoothstep(5.0,18.0,h),0,1)
			var road := absf(wx-80) < 6 and wz > 70
			bits.encode_u32((z*MAP_SIZE+x)*4, (2 << 27) if road else ((1 << 22) | (int(rock*255) << 14)))
			colors.set_pixel(x,z,Color(0.9,0.94,1,0.55))
	var controls := Image.create_from_data(MAP_SIZE,MAP_SIZE,false,Image.FORMAT_RF,bits)
	var maps: Array[Image] = [heights,controls,colors]
	terrain.data.import_images(maps,Vector3(-256,0,-256))
	terrain.set_camera(get_viewport().get_camera_3d())
	add_to_group("landscape")

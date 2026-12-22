extends Node3D
func _ready() -> void:
	var camera := Camera3D.new()
	camera.current = true
	add_child(camera)
	var landscape := CoastalLandscape.new()
	add_child(landscape)
	var terrain := landscape.terrain
	DirAccess.make_dir_recursive_absolute("res://world/terrain_data")
	for i in range(3):
		var asset: Terrain3DTextureAsset = terrain.assets.get_texture(i)
		ResourceSaver.save(asset.albedo_texture,"res://world/terrain_data/coast_%d_albedo.res" % i,ResourceSaver.FLAG_CHANGE_PATH)
		ResourceSaver.save(asset.normal_texture,"res://world/terrain_data/coast_%d_normal.res" % i,ResourceSaver.FLAG_CHANGE_PATH)
		asset.albedo_texture = load("res://world/terrain_data/coast_%d_albedo.res" % i)
		asset.normal_texture = load("res://world/terrain_data/coast_%d_normal.res" % i)
	terrain.data.save_directory("res://world/terrain_data")
	var result := ResourceSaver.save(terrain.assets,"res://world/terrain_data/coastal_assets.res")
	print("COAST_BAKE_RESULT=",result)
	get_tree().quit(result)

extends Node3D
var failures: int = 0
func check(value: bool, message: String) -> void:
	print("PASS: " if value else "FAIL: ",message)
	if not value:
		failures += 1
func _ready() -> void:
	var fixture := load("res://assets/models/pipeline_fixture.glb") as PackedScene
	if fixture == null:
		push_error("Generate and import the fixture with tests/asset_fixture.tscn first.")
		get_tree().quit(1)
		return
	var actor := AssetActor.new()
	add_child(actor)
	var model := fixture.instantiate()
	actor.add_child(model)
	actor.bind(model)
	check(actor.socket != null,"imported skeletal right-hand attachment")
	check(actor.clips.has("flight") and actor.clips.has("attack"),"imported animation aliases")
	actor.set_motion(&"flight")
	await get_tree().create_timer(0.3).timeout
	check(actor.playback.get_current_node() == &"flight","AnimationTree transition into flight")
	var meshes := model.find_children("*","MeshInstance3D",true,false)
	var surface: StandardMaterial3D = meshes[0].get_active_material(0)
	var texture := surface.albedo_texture as CompressedTexture2D
	check(texture != null,"imported texture retains disk-backed compressed data")
	if texture:
		check(texture.get_width() == 1024,"2K fixture downsampled to 1K")
		check(texture.get_image().get_format() == Image.FORMAT_BPTC_RGBA,"imported texture is BC7 BPTC")
	check(meshes[0].skin != null,"GLB skin preserved")
	get_tree().quit(failures)

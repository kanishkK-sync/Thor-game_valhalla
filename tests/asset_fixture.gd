extends Node
func _ready() -> void:
	var model := Node3D.new()
	model.name = "Fixture"
	add_child(model)
	var skeleton := Skeleton3D.new()
	skeleton.name = "Rig"
	model.add_child(skeleton)
	skeleton.add_bone("RightHand")
	skeleton.set_bone_rest(0,Transform3D.IDENTITY)
	var mesh := MeshInstance3D.new()
	mesh.name = "SkinnedMesh"
	skeleton.add_child(mesh)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for point in [Vector3(-0.5,0,0),Vector3(0,1,0),Vector3(0.5,0,0)]:
		tool.set_bones(PackedInt32Array([0,0,0,0]))
		tool.set_weights(PackedFloat32Array([1,0,0,0]))
		tool.set_uv(Vector2(point.x+0.5,point.y))
		tool.add_vertex(point)
	tool.generate_normals()
	mesh.mesh = tool.commit()
	mesh.skeleton = NodePath("..")
	mesh.skin = skeleton.create_skin_from_rest_transforms()
	var image := Image.create(2048,2048,false,Image.FORMAT_RGBA8)
	image.fill(Color(0.3,0.4,0.5))
	var surface := StandardMaterial3D.new()
	surface.albedo_texture = ImageTexture.create_from_image(image)
	mesh.set_surface_override_material(0,surface)
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	model.add_child(player)
	var library := AnimationLibrary.new()
	for clip in ["Idle","Run","Flight","Attack"]:
		var animation := Animation.new()
		animation.length = 1.0
		animation.loop_mode = Animation.LOOP_LINEAR
		var track := animation.add_track(Animation.TYPE_ROTATION_3D)
		animation.track_set_path(track,NodePath("Rig:RightHand"))
		animation.rotation_track_insert_key(track,0,Quaternion.IDENTITY)
		animation.rotation_track_insert_key(track,0.5,Quaternion(Vector3.UP,0.2))
		library.add_animation(clip,animation)
	player.add_animation_library("",library)
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var result := doc.append_from_scene(model,state)
	if result == OK:
		result = doc.write_to_filesystem(state,"res://assets/models/pipeline_fixture.glb")
	print("FIXTURE_EXPORT=",result)
	get_tree().quit(result)

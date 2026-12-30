extends Node
## Qualify the Blender skeleton independently of the playable legacy hero.
var failures := 0

func check(ok: bool, description: String) -> void:
	print("PASS: " if ok else "FAIL: ",description)
	failures += int(not ok)

func _ready() -> void:
	var suit := "--kestrel" in OS.get_cmdline_user_args()
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
		"res://art/hero/kestrel.json" if suit else "res://art/hero/manifest.json"))
	var scene := load("res://assets/character/Kestrel.glb" if suit else "res://assets/character/HeroMotion.glb") as PackedScene
	check(scene != null, "canonical GLB imported")
	if not scene:
		get_tree().quit(1)
		return
	var model := scene.instantiate()
	add_child(model)
	var skeleton := model.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
	var animator := model.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
	var mesh := model.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var height := mesh.get_aabb().size.y
	check(mesh.skin != null and absf(height-1.9) < 0.02 and model.scale.is_equal_approx(Vector3.ONE), "unit-scale 1.90 m skin")
	var expected: Dictionary = manifest.parents
	check(skeleton.get_bone_count() == expected.size(), "export excludes animator controls")
	for bone in expected:
		var index := skeleton.find_bone(bone)
		var parent := skeleton.get_bone_parent(index) if index >= 0 else -1
		var correct := parent == -1 if expected[bone] == null else parent == skeleton.find_bone(expected[bone])
		check(index >= 0 and correct, "bone parent " + bone)
	var toe := skeleton.get_bone_global_rest(skeleton.find_bone("Toe.R")).origin
	check(toe.z < -0.1 and toe.y < 0.1, "toe points along gameplay forward")
	for name in manifest.actions:
		var clip := animator.get_animation(name) if animator.has_animation(name) else null
		var loops: bool = name.ends_with("_Loop")
		check(clip != null and absf(clip.length-manifest.actions[name]/30.0) < 0.002 and clip.get_track_count() > 0 and (clip.loop_mode == Animation.LOOP_LINEAR) == loops, "action, loop and duration " + name)
		if not clip:
			continue
		animator.play(name)
		var stable := true
		for sample in 9:
			animator.seek(clip.length*sample/8.0,true)
			var root := skeleton.get_bone_global_pose(skeleton.find_bone("Root"))
			stable = stable and root.origin.length() < 0.001
			for socket in ["CapeSocket","WeaponSocket.R","WeaponSocket.L"]:
				var idx := skeleton.find_bone(socket)
				var mount := skeleton.get_bone_global_pose(idx)
				var parent := skeleton.get_bone_global_pose(skeleton.get_bone_parent(idx))
				stable = stable and mount.is_finite() and (parent.affine_inverse()*mount).origin.distance_to(skeleton.get_bone_rest(idx).origin) < 0.001
		check(stable,"root and socket offsets " + name)
	print("RIG_FAILURES=",failures)
	get_tree().quit(int(failures > 0))

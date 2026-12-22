extends Node
## Optional production equipment check. The base suite also supports procedural-only projects.
var failures := 0
var peak := 0

func _process(_delta: float) -> void:
	peak = maxi(peak,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED))

func check(ok: bool, description: String) -> void:
	print("PASS: " if ok else "FAIL: ",description)
	if not ok:
		failures += 1

func _ready() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func verify_mount(key: String, socket: Node3D, bone: StringName) -> void:
	var path := "res://assets/models/"+key+".glb"
	var found: Node3D
	if socket:
		for node in socket.find_children("*","Node3D",true,false):
			if node.scene_file_path == path:
				found = node
				break
	check(found != null and AssetLibrary.paths.get(key) == path, key+" uses imported GLB")
	if not found:
		return
	var attachment := socket.get_parent() as BoneAttachment3D
	check(attachment != null and attachment.bone_name == bone and found.global_position.distance_to(socket.global_position) < 0.001,key+" grip at "+bone)
	var count := 0
	var maps_ok := true
	for mesh in found.find_children("*","MeshInstance3D",true,false):
		for index in mesh.mesh.get_surface_count():
			var surface := mesh.get_active_material(index) as StandardMaterial3D
			count += mesh.mesh.surface_get_arrays(index)[Mesh.ARRAY_INDEX].size()/3
			if not surface:
				maps_ok = false
				continue
			var textures := [surface.albedo_texture,surface.normal_texture,surface.roughness_texture,surface.metallic_texture]
			if key != "sakaaran_shield":
				textures.append(surface.emission_texture)
			for tex in textures:
				if not tex or tex.get_width() != 1024 or tex.get_height() != 1024:
					maps_ok = false
	check(count > 0 and count < 10000, "%s has %d triangles" % [key,count])
	check(maps_ok,key+" 1K PBR texture bindings")

func run() -> void:
	var arena := preload("res://world/coastal_arena.tscn").instantiate()
	add_child(arena)
	await frames(45)
	var player: PlayerController = arena.get_node("Player")
	var hero := player.imported_hero
	verify_mount("custom_mjolnir",hero.socket,&"Wrist.R")
	verify_mount("custom_stormbreaker",hero.socket,&"Wrist.R")
	verify_mount("sakaaran_shield",hero.find_child("ShieldSocket",true,false),&"Wrist.L")
	arena.get_node("HUD").hide()
	player.set_physics_process(false)
	player.global_position = Vector3(40,0.1,20)
	player.rotation = Vector3.ZERO
	hero.set_motion(&"idle")
	var camera := Camera3D.new()
	arena.add_child(camera)
	camera.make_current()
	camera.global_position = Vector3(39.35,1.36,16.8)
	camera.look_at(Vector3(40,1.08,20))
	camera.fov = 42
	for mode in [&"HAMMER",&"AXE"]:
		player.weapons.mode = mode
		await frames(24)
		check(player.weapons.held_hammer.visible == (mode == &"HAMMER") and player.weapons.axe.visible == (mode == &"AXE"),String(mode)+" swap visibility")
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://tmp/mount-"+mode+".png")
	var projectile := MjolnirProjectile.new()
	arena.add_child(projectile)
	projectile.launch(player.weapons,player.hand.global_position,player.hand.global_position+Vector3.UP*4,0)
	check(projectile.visual.scene_file_path == "res://assets/models/custom_mjolnir.glb","thrown hammer reuses custom model")
	projectile.queue_free()
	print("EQUIPMENT_FAILURES=",failures)
	print("RENDERER_PEAK_BYTES=",peak)
	arena.get_node("AudioDirector").stop_audio()
	await get_tree().create_timer(0.2,true,false,true).timeout
	get_tree().quit(failures)

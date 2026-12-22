extends Node
## Integration coverage for the supplied rigs, their accessories, materials and physics proxies.
var arena: Node3D
var failures: int = 0
var started: int = 0

func _ready() -> void:
	started = Time.get_ticks_msec()
	call_deferred("run")

func _process(_delta: float) -> void:
	if Time.get_ticks_msec()-started > 45000:
		push_error("Imported model check timed out")
		get_tree().quit(1)

func frames(count: int) -> void:
	for i in range(count):
		await get_tree().physics_frame

func check(value: bool, message: String) -> void:
	print("PASS: " if value else "FAIL: ",message)
	if not value:
		failures += 1

func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://tmp")
	arena = load("res://world/coastal_arena.tscn").instantiate()
	add_child(arena)
	await frames(60)
	var player: PlayerController = arena.get_node("Player")
	var hero := player.imported_hero
	check(hero != null,"hero.gltf replaces fallback")
	check(AssetLibrary.paths.get("hero","").ends_with("hero.gltf"),"gltf selection precedence")
	if hero == null:
		await shutdown()
		return
	check(hero.socket.get_parent().bone_name == "Wrist.R","weapons bind to imported right wrist")
	check(hero.back_socket.get_parent().bone_name == "Chest","cape binds to imported chest")
	check(player.hero.cape_root.get_parent() == hero.back_socket and player.hero.cape_root.is_visible_in_tree(),"cape remains visible outside hidden fallback")
	check(player.weapons.held_hammer.get_parent() == hero.socket and player.weapons.axe.get_parent() == hero.socket,"both weapons use skeletal socket")
	check(hero.clips.get("attack") == &"Sword_Slash","hero slash alias selected")
	check(hero.clips.has("hover") and hero.clips.has("flight"),"hero generated airborne poses available")
	var cape_angle: Vector3 = player.hero.cape[3].rotation
	await frames(8)
	check(not cape_angle.is_equal_approx(player.hero.cape[3].rotation),"attached cape retains procedural wind animation")
	player.set_physics_process(false)
	hero.set_motion(&"run")
	await frames(20)
	var wrist := hero.skeleton.find_bone("Wrist.R")
	var before := hero.skeleton.get_bone_global_pose(wrist)
	await frames(12)
	check(not before.is_equal_approx(hero.skeleton.get_bone_global_pose(wrist)),"imported Run animates skeleton")
	hero.play_action(&"attack",0.5)
	hero.set_motion(&"run")
	await frames(10)
	check(hero.current_state == &"attack","attack survives locomotion updates")
	await frames(30)
	check(hero.current_state == &"run","locomotion resumes after action")
	for enemy in get_tree().get_nodes_in_group("invaders"):
		enemy.remove_from_group("invaders")
		enemy.queue_free()
	arena.get_node("SiegeSpawner").set_physics_process(false)
	var actors: Array[AlienSquadAI] = []
	for i in range(3):
		var enemy := AlienSquadAI.new()
		enemy.role = [&"TROOPER",&"INTERCEPTOR",&"WALKER"][i]
		enemy.position = Vector3(36+i*5,3 if i<2 else 3.4,10)
		arena.add_child(enemy)
		enemy.freeze = true
		enemy.set_physics_process(false)
		actors.append(enemy)
		check(enemy.imported != null,"imported "+String(enemy.role))
		if enemy.imported:
			var visual: MeshInstance3D = enemy.imported.find_children("*","MeshInstance3D",true,false)[0]
			check(visual.get_active_material(0) is ShaderMaterial,"gunmetal/crimson "+String(enemy.role))
			check(enemy.imported.clips.has("attack"),"attack clip "+String(enemy.role))
	check(actors[0].imported.clips.get("attack") == &"Punch","trooper Punch binding")
	check(actors[1].imported.clips.get("flight") == &"Fast_Flying","interceptor fast flight binding")
	actors[1].imported.set_motion(&"flight")
	var cars: int = 0
	var containers: int = 0
	for prop in get_tree().get_nodes_in_group("destructible_props"):
		if prop.has_meta("imported_model"):
			cars += 1
		else:
			containers += 1
	check(cars == 14,"fourteen imported Jolt cars")
	check(containers == 6 and not AssetLibrary.scenes.has("container"),"six procedural container fallbacks")
	# Inspect an uncrowded lineup from the front, with a separate close hero view.
	hero.set_motion(&"idle")
	player.global_position = Vector3(40,0.1,20)
	player.rotation = Vector3.ZERO
	var camera := Camera3D.new()
	arena.add_child(camera)
	camera.current = true
	camera.global_position = Vector3(40,1.4,16.7)
	camera.look_at(Vector3(40,1,20))
	await frames(45)
	await capture("models-hero.png")
	hero.set_motion(&"flight")
	await frames(30)
	await capture("models-flight.png")
	player.global_position = Vector3(30,0,20)
	camera.global_position = Vector3(41,4.2,0)
	camera.look_at(Vector3(41,2.8,10))
	await frames(45)
	await capture("models-enemies.png")
	print("MODEL_FAILURES=",failures)
	print("RENDERER_BYTES=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED))
	await shutdown()

func capture(file: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://tmp/"+file)

func shutdown() -> void:
	arena.get_node("AudioDirector").stop_audio()
	await get_tree().create_timer(0.2,true,false,true).timeout
	get_tree().quit(failures)

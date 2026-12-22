extends Node
var arena: Node3D
var failures: int = 0
var peak_renderer_bytes: int = 0

func check(condition: bool, message: String) -> void:
	print("PASS: " if condition else "FAIL: ",message)
	if not condition:
		failures += 1

func frames(count: int) -> void:
	for i in range(count):
		await get_tree().physics_frame
		peak_renderer_bytes = maxi(peak_renderer_bytes,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED))

func _ready() -> void:
	call_deferred("run")

func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://tmp")
	arena = load("res://world/coastal_arena.tscn").instantiate()
	add_child(arena)
	await frames(120)
	var player: PlayerController = arena.get_node("Player")
	var terrain: Terrain3D = arena.get_node("CoastalLandscape/Terrain3D")
	check(terrain.data.get_region_count() == 4,"four native Terrain3D regions")
	check(terrain.data.get_height(Vector3(0,0,-140)) < -2,"recessed ocean shoreline")
	check(terrain.data.get_height(Vector3(170,0,80)) > 8,"coastal cliff height")
	check(player.is_on_floor(),"player grounded on Jolt plaza")
	var details: StreetDetailPopulator = arena.get_node("StreetDetails")
	check(details.prop_count >= 300,"dense prop population %d" % details.prop_count)
	check(details.dynamic_parts.size() >= 240,"dynamic shared mesh instances preserve container fallback")
	check(get_tree().get_nodes_in_group("destructible_props").size() == 20,"20 destructible vehicles and containers")
	var trooper := AlienSquadAI.new()
	trooper.position = Vector3(45,1.1,40)
	arena.add_child(trooper)
	trooper.freeze = true
	await frames(2)
	var hp := trooper.health
	CombatEffects.hit(trooper,Vector3.BACK*1800,&"throw",trooper.global_position+Vector3.FORWARD*3)
	check(trooper.shielded and trooper.health == hp,"shield blocks frontal hammer")
	check(CombatEffects.hit(trooper,Vector3.FORWARD*1800,&"recall",trooper.global_position+Vector3.BACK*3),"rear recall breaks shield")
	check(trooper.dead,"rear recall destroys trooper")
	var armored := AlienSquadAI.new()
	armored.position = Vector3(48,1.1,40)
	arena.add_child(armored)
	check(CombatEffects.hit(armored,Vector3.BACK*1800,&"axe_heavy",armored.position+Vector3.FORWARD),"heavy axe shatters frontal shield")
	var return_targets: Array[AlienSquadAI] = []
	for z in [40.0,43.0]:
		var victim := AlienSquadAI.new()
		victim.position = Vector3(55,2,z)
		arena.add_child(victim)
		victim.shielded = false
		victim.freeze = true
		victim.set_physics_process(false)
		return_targets.append(victim)
	var returning := MjolnirProjectile.new()
	arena.add_child(returning)
	returning.launch(player.weapons,Vector3(55,2,37),Vector3(55,2,46),0)
	returning.set_physics_process(false)
	await frames(2)
	returning.sweep_return(Vector3(55,2,46))
	check(return_targets[0].dead and return_targets[1].dead,"recall sweep pierces multiple enemies")
	returning.queue_free()
	var prop: DestructibleProp = get_tree().get_nodes_in_group("destructible_props")[0]
	prop.take_hit(Vector3(1500,3000,0))
	await frames(5)
	check(prop.linear_velocity.length()>3,"Jolt vehicle launched by combat")
	var spawner: SiegeSpawner = arena.get_node("SiegeSpawner")
	spawner.reset_waves()
	await frames(3)
	for enemy in get_tree().get_nodes_in_group("invaders"):
		enemy.remove_from_group("invaders")
		enemy.queue_free()
	spawner.wave = 2
	spawner.start_wave()
	await frames(3)
	var bosses: int = 0
	for enemy in get_tree().get_nodes_in_group("invaders"):
		if enemy.role == &"WALKER":
			bosses += 1
	check(bosses == 1,"wave three contains one heavy siege walker")
	player.global_position = Vector3(40,18,40)
	player.velocity = Vector3.ZERO
	player.rotation = Vector3.ZERO
	player.pivot.rotation = Vector3.ZERO
	Input.action_press("sprint")
	player.flying = true
	await frames(60)
	check(player.velocity.length()>40,"hammer flight accelerates above 40 m/s")
	player.rotate_y(0.7)
	await frames(1)
	check(absf(player.bank)>0.001,"turn produces flight bank")
	Input.action_release("sprint")
	Input.action_press("slam_dive")
	await frames(2)
	check(player.diving and not player.flying,"seamless flight to seismic dive")
	Input.action_release("slam_dive")
	await frames(50)
	player.global_position = Vector3(0,2,5)
	player.velocity = Vector3.ZERO
	player.rotation = Vector3.ZERO
	player.pivot.rotation.x = -0.08
	await frames(60)
	var hammer := MjolnirProjectile.new()
	arena.add_child(hammer)
	player.weapons.hammer = hammer
	hammer.launch(player.weapons,player.hand.global_position,player.hand.global_position+Vector3(20,8,-25),0.8)
	await frames(15)
	hammer.recall()
	await frames(120)
	check(not is_instance_valid(player.weapons.hammer),"Bezier recall catches and clears hammer")
	check(Engine.time_scale == 1.0,"40ms catch hit-stop restores time scale")
	player.weapons.mode = &"AXE"
	for i in range(3):
		player.weapons.axe.cleave()
		await frames(29)
	check(player.weapons.axe.combo == 3 and player.weapons.axe.finisher_fired,"three-hit axe finisher")
	for enemy in get_tree().get_nodes_in_group("invaders"):
		enemy.remove_from_group("invaders")
		enemy.queue_free()
	spawner.wave = 5
	spawner.start_wave()
	await frames(3)
	check(get_tree().get_nodes_in_group("invaders").size() == 12,"maximum wave population with siege walker")
	for i in range(8):
		CombatEffects.shockwave(arena,Vector3(i*3-12,0,0))
	player.weapons.storm.add_charge(1)
	Input.action_press("secondary_action")
	await frames(30)
	Input.action_release("secondary_action")
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://tmp/upgrade-city.png")
	await frames(120)
	spawner.reset_waves()
	check(player.weapons.storm.charge > 0.99,"reset refills charge")
	await frames(5)
	check(spawner.wave == 1,"wave reset restores wave one")
	# Fly over the cliff and shore so clipmap LOD, water, terrain collision and prop batches render.
	player.global_position = Vector3(150,75,55)
	player.velocity = Vector3.ZERO
	player.diving = false
	player.rotation.y = 0
	player.pivot.rotation.x = -0.3
	await frames(150)
	check(player.is_on_floor(),"native Terrain3D Jolt cliff collision")
	var overview := Camera3D.new()
	arena.add_child(overview)
	overview.global_position = Vector3(115,65,-170)
	overview.look_at(Vector3(25,4,-50))
	overview.current = true
	terrain.set_camera(overview)
	await frames(90)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://tmp/upgrade-coast.png")
	print("RENDERER_PEAK_BYTES=",peak_renderer_bytes)
	print("SMOKE_FAILURES=",failures)
	arena.get_node("AudioDirector").stop_audio()
	await get_tree().create_timer(0.2,true,false,true).timeout
	get_tree().quit(failures)

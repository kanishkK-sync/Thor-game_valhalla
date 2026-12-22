extends Node
var failures := 0
var peak := 0

func check(ok: bool, title: String) -> void:
	print("PASS: " if ok else "FAIL: ",title)
	if not ok:
		failures += 1

func _process(_delta: float) -> void:
	peak = maxi(peak,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED))

func _ready() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func run() -> void:
	var arena := preload("res://world/coastal_arena.tscn").instantiate()
	add_child(arena)
	await frames(60)
	var player: PlayerController = arena.get_node("Player")
	var storm := player.weapons.storm
	var ult := player.ultimate
	var hud = arena.get_node("HUD/CombatHUD")
	var audio = arena.get_node("AudioDirector")
	var waves: SiegeSpawner = arena.get_node("SiegeSpawner")
	check(get_viewport().get_visible_rect().size == Vector2(1920,1080),"1080p viewport")
	check(audio.output.playing and audio.playback != null and AudioServer.get_bus_index("Earthfall") > 0,"live generator and Earthfall bus")
	Input.action_press("mute_storm")
	await frames(6)
	Input.action_release("mute_storm")
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Earthfall")),"M mutes the synth bus")
	check(hud.markers.size() == 3 and hud.boss == null,"three invasion bearings before boss wave")
	var pool = hud.popups
	for i in 20:
		EventBus.damage_popup.emit(Vector3(0,2,-5),300,&"slam",false)
	await frames(3)
	check(pool.get_child_count() == 16 and pool.cursor == 4 and pool.labels[0].visible,"projected damage reuses sixteen slots")
	var relays := get_tree().get_nodes_in_group("relays")
	for relay in relays:
		CombatEffects.blast(player,relay.global_position,3,1500)
	await frames(5)
	check(relays.size() == 3 and get_tree().get_node_count_in_group("liberated") == 3 and hud.markers.is_empty(),"all three shields smashed and markers retired")
	storm.add_charge(-1)
	storm._process(1.0)
	check(is_equal_approx(storm.charge,StormManager.BASE_REGEN*1.75),"three relays grant additive 75 percent regeneration")
	check(not ult.activate(),"partial charge rejected")
	await get_tree().create_timer(0.8,true,false,true).timeout
	check(not pool.labels[0].visible,"popups fade and release their slots")
	var pillars := get_tree().get_nodes_in_group("pillars")
	player.global_position = Vector3(80,8.1,-42)
	player.velocity = Vector3.ZERO
	player.pivot.rotation.x = -0.35
	await frames(10)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://tmp/phase4-highway.png")
	CombatEffects.blast(player,Vector3(80,8,-48),9,2400)
	check(pillars[0].collapsed and pillars[0].collision_layer == 0 and get_tree().get_node_count_in_group("debris") >= 8,"slam fractures a highway support into Jolt chunks")
	var car: DestructibleProp = get_tree().get_first_node_in_group("destructible_props")
	car.global_position = pillars[1].global_position + Vector3(-5,0,0)
	car.linear_velocity = Vector3.RIGHT*24
	await frames(18)
	check(pillars[1].collapsed,"vehicle impact collapses next pillar")
	CombatEffects.blast(player,pillars[2].global_position,6,3900,&"bifrost")
	check(pillars[2].collapsed,"orbital blast fractures concrete")
	waves.reset_waves()
	for unit in get_tree().get_nodes_in_group("invaders"):
		unit.remove_from_group("invaders")
		unit.queue_free()
	waves.wave = 2
	waves.start_wave()
	player.global_position = Vector3(0,0.1,22)
	player.rotation.y = PI
	player.pivot.rotation.x = 0
	await frames(32)
	check(hud.boss != null and hud.slide == 1 and hud.markers.has(hud.boss),"wave three walker slides in with compass marker")
	hud.boss.take_hit(Vector3.UP*300)
	check(hud.boss.health == 15.5 and hud.boss.stagger_time > 0,"walker telemetry follows damage and stagger")
	var trooper: AlienSquadAI = get_tree().get_first_node_in_group("invaders")
	trooper.global_position = Vector3(1,1,30)
	car.global_position = Vector3(-3,1,30)
	await frames(2)
	storm.add_charge(1)
	check(ult.activate() and is_equal_approx(Engine.time_scale,0.32) and ult.orbit.current,"full charge triggers orbit at 0.32 speed")
	player.weapons.freeze_frame()
	check(not ult.activate() and is_equal_approx(Engine.time_scale,0.32),"hit-stop and repeated activation cannot override orbit")
	# Observe the first intermediate physics tick instead of relying on a render timer.
	while ult.active and ult.strikes < 2 and Time.get_ticks_msec() - ult.start_ms < 700:
		await get_tree().physics_frame
	check(ult.active and ult.strikes >= 2 and ult.strikes < 5,"strikes cascade during real-time orbit")
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://tmp/phase4-orbit.png")
	await get_tree().create_timer(0.68,true,false,true).timeout
	check(ult.strikes == 5 and not ult.active and Engine.time_scale == 1 and player.camera.current,"five strikes restore camera and real time")
	check(storm.charge < 0.02,"finisher empties charge")
	check(not trooper.shielded and car.linear_velocity.length() > 1,"barrage breaks shields and launches cars")
	check(pool.get_child_count() == 16,"combat feedback pool stays bounded")
	storm.add_charge(1)
	Input.action_press("bifrost")
	await frames(2)
	Input.action_release("bifrost")
	check(ult.active and InputMap.action_get_events("bifrost").size() == 2,"dual-key action starts second barrage")
	waves.reset_waves()
	await frames(6)
	check(not ult.active and Engine.time_scale == 1 and player.camera.current and storm.charge == 1,"reset interrupts dilation and refills charge")
	check(hud.boss == null and hud.markers.size() == 3 and storm.regen_multiplier() == 1 and not pillars[0].collapsed,"reset restores supports, relays and compass")
	print("RENDERER_PEAK_BYTES=",peak)
	print("SHOWCASE_FAILURES=",failures)
	audio.stop_audio()
	await get_tree().create_timer(0.2,true,false,true).timeout
	get_tree().quit(failures)

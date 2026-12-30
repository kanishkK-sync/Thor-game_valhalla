extends Node
## Exercises the shipped entry point and leaves the player's real preferences alone.
const Mission = preload("res://core/mission.gd")
const SCENE := preload("res://core/mission.tscn")
const CAPTURE := "res://docs/validation/valhalla-gold-master.png"
var mission: Mission
var player: PlayerController
var failures := 0
var passed := 0
var peak_bytes := 0
var peak_master_db := -80.0

func _ready() -> void:
	run.call_deferred()

func _process(_delta: float) -> void:
	peak_bytes = maxi(peak_bytes,renderer_bytes())
	peak_master_db = maxf(peak_master_db,AudioServer.get_bus_peak_volume_left_db(0,0))

func check(ok: bool, description: String) -> void:
	print("PASS: " if ok else "FAIL: ",description)
	passed += int(ok)
	failures += int(not ok)

func renderer_bytes() -> int:
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)

func frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	get_viewport().push_input(event)
	event = event.duplicate()
	event.pressed = false
	get_viewport().push_input(event)

func press(menu: CanvasLayer, caption: String) -> void:
	for control: Node in menu.find_children("*","Button",true,false):
		if control.text == caption:
			control.pressed.emit()
			return
	check(false,"Missing menu action %s" % caption)

func run() -> void:
	var real_path: String = Settings.settings_path
	Settings.settings_path = "user://valhalla_gold_master_%d.cfg" % OS.get_process_id()
	Settings.load_settings()
	check(Settings.values == Settings.DEFAULTS,"missing settings use safe defaults")
	mission = SCENE.instantiate()
	add_child(mission)
	player = mission.player
	await frames(30)
	check(mission.state == Mission.State.TITLE and mission.title.root.visible and get_tree().paused,"launch opens title over a suspended arena")
	check(get_viewport().get_camera_3d() == mission.harbor_camera and mission.harbor_clock > 0.1,"title camera animates while physics is paused")
	check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and get_viewport().get_visible_rect().size == Vector2(1920,1080),"title has visible cursor and 1080p viewport")
	press(mission.title,"CONTROLS")
	check(mission.title.page == &"controls","title controls reference opens")
	key(KEY_ESCAPE)
	await frames(2)
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://tmp/gold-title.png")
	press(mission.title,"PLAY")
	await frames(25)
	check(mission.state == Mission.State.PLAYING and not get_tree().paused and player.camera.current and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED,"Play transfers to the live mission and captures mouse")
	var clock := Timer.new()
	clock.one_shot = true
	mission.arena.add_child(clock)
	clock.start(5.0)
	key(KEY_ESCAPE)
	await frames(4)
	var before := player.global_position
	var timer_before := clock.time_left
	var mission_before := mission.mission_time()
	await frames(14)
	check(mission.state == Mission.State.PAUSED and player.global_position == before and timer_before == clock.time_left and mission_before == mission.mission_time(),"Esc freezes bodies, gameplay timers and the mission clock")
	check(mission.audio.streams.all(func(stream): return stream.stream_paused) and Engine.time_scale == 1.0 and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE,"pause suspends the mixer stems and releases the mouse at normal engine scale")
	clock.queue_free()
	await verify_settings()
	press(mission.pause_menu,"Back")
	press(mission.pause_menu,"Resume")
	await frames(5)
	check(mission.state == Mission.State.PLAYING and not mission.audio.output.stream_paused and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED,"Resume restores mission input and audio")
	Settings.set_preference("sensitivity",1.65)
	Settings.set_preference("invert_y",true)
	var mouse := InputEventMouseMotion.new()
	mouse.screen_relative = Vector2(10,8)
	var yaw := player.rotation.y
	var pitch := player.pivot.rotation.x
	get_viewport().push_input(mouse)
	check(is_equal_approx(player.rotation.y-yaw,-0.04125) and is_equal_approx(player.pivot.rotation.x-pitch,0.033),"saved sensitivity and inverted Y drive the captured camera")
	Settings.load_settings()
	await verify_traversal()
	await verify_resets()
	await verify_camera_and_bifrost()
	await verify_outcomes()
	await profile_presets()
	if "--capture" in OS.get_cmdline_user_args():
		await capture_showcase()
	print("GOLD_MASTER_PASSES=",passed)
	print("GOLD_MASTER_FAILURES=",failures)
	print("RENDERER_PEAK_BYTES=",peak_bytes)
	print("MASTER_SAMPLE_PEAK_DB=%.2f" % peak_master_db)
	DirAccess.remove_absolute(Settings.settings_path)
	Settings.settings_path = real_path
	Settings.load_settings()
	mission.audio.stop_audio()
	await get_tree().create_timer(0.2,true,false,true).timeout
	get_tree().quit(0 if failures == 0 else 1)

func verify_settings() -> void:
	press(mission.pause_menu,"Settings")
	var picker := mission.pause_menu.root.find_child("GraphicsPreset",true,false) as OptionButton
	picker.select(2)
	picker.item_selected.emit(2)
	var sensitivity := mission.pause_menu.root.find_child("sensitivity",true,false) as HSlider
	sensitivity.value = 1.65
	var invert := mission.pause_menu.root.find_child("InvertY",true,false) as CheckButton
	invert.toggled.emit(true)
	for name_key in ["master","sfx","music"]:
		(mission.pause_menu.root.find_child(name_key,true,false) as HSlider).value = 0.55
	press(mission.pause_menu,"Save settings")
	var stored := ConfigFile.new()
	var saved := stored.load(Settings.settings_path) == OK
	if not saved:
		print("SETTINGS_SAVE_STATUS=",error_string(mission.pause_menu.last_save))
	check(saved and stored.get_value("preferences","graphics_preset",-1) == 2 and stored.get_value("preferences","invert_y",false),"pause settings save immediately to user storage")
	Settings.load_settings()
	check(is_equal_approx(Settings.values.sensitivity,1.65) and Settings.values.invert_y and is_equal_approx(Settings.values.master,0.55) and is_equal_approx(Settings.values.sfx,0.55) and is_equal_approx(Settings.values.music,0.55),"all preferences reload with the expected values")
	check(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")),linear_to_db(0.55)-12.0) and AudioServer.get_bus_effect(0,0) is AudioEffectHardLimiter,"mixed stems follow the volume controls and Master has a peak limiter")
	check(not mission.arena.environment.ssr_enabled and not mission.arena.environment.ssao_enabled and get_viewport().msaa_3d == Viewport.MSAA_DISABLED,"Performance applies live during pause")
	var invalid := ConfigFile.new()
	invalid.set_value("preferences","graphics_preset",17)
	invalid.set_value("preferences","sensitivity","invalid")
	invalid.set_value("preferences","invert_y",1)
	invalid.set_value("preferences","sfx",8.0)
	invalid.save(Settings.settings_path)
	Settings.load_settings()
	check(Settings.values == Settings.DEFAULTS,"invalid persisted values recover to safe defaults")
	await frames(3)

func verify_resets() -> void:
	key(KEY_R)
	await frames(20)
	var count_before := get_tree().get_node_count()
	var resources_before := int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	var orphans_before := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var renderer_before := renderer_bytes()
	var draw_compiles_before := draw_compiles()
	var clean := true
	for i in 10:
		var pillar: Node3D = get_tree().get_first_node_in_group("pillars")
		pillar.smash(&"bifrost")
		player.flying = true
		player.diving = true
		player.weapons.mode = &"AXE"
		player.weapons.axe.cleave()
		player.weapons.freeze_frame()
		var hammer := MjolnirProjectile.new()
		mission.arena.add_child(hammer)
		player.weapons.hammer = hammer
		hammer.launch(player.weapons,player.hand.global_position,Vector3(0,4,-20),1.0)
		key(KEY_R)
		await frames(3)
		clean = clean and mission.spawner.wave == 1 and not pillar.collapsed and not is_instance_valid(hammer)
		clean = clean and Engine.time_scale == 1.0 and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	await frames(24)
	check(clean and not player.diving and not player.flying and player.weapons.mode == &"HAMMER","ten rapid R resets clear slow motion, broken supports, projectiles and attack states")
	var orphans_after := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	check(get_tree().get_node_count() == count_before and orphans_after == orphans_before and get_tree().get_node_count_in_group("debris") == 0,"ten mission resets retain identical live node and orphan counts")
	check(renderer_bytes() <= renderer_before + 24*1024*1024 and int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)) <= resources_before + 4,"renderer allocation and live resources stabilize after rapid resets")
	print("RESET_NODES=%d→%d ORPHANS=%d→%d RESOURCES=%d→%d RENDERER_BYTES=%d→%d" % [
		count_before,get_tree().get_node_count(),orphans_before,orphans_after,
		resources_before,int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),renderer_before,renderer_bytes()])
	print("RESET_DRAW_COMPILATIONS=",draw_compiles()-draw_compiles_before)
	var enemy := get_tree().get_first_node_in_group("invaders") as AlienSquadAI
	enemy.global_position.y = -25.0
	player.global_position.y = -25.0
	await frames(10)
	check(player.global_position.y > 0.0 and enemy.global_position.y > 0.0 and not enemy.dead,"out-of-bounds actors recover above the road")

func verify_traversal() -> void:
	await frames(24)
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await frames(10)
	Input.action_press("jump")
	await frames(8)
	Input.action_release("jump")
	check(player.flying and not player.is_on_floor(),"holding Sprint through takeoff transitions directly into hammer flight")
	Input.action_press("slam_dive")
	await frames(2)
	check(player.diving and not player.flying,"Dive Slam takes priority over continued sprint input")
	Input.action_release("slam_dive")
	Input.action_release("sprint")
	Input.action_release("move_forward")

func verify_camera_and_bifrost() -> void:
	mission.arena.make_block("CameraStressWall",Vector3(0,3,2),Vector3(9,6,1),CombatEffects.material(Color.DIM_GRAY))
	var wall: StaticBody3D = mission.arena.get_node("CameraStressWall")
	await frames(8)
	check(player.camera.global_position.z < 1.35,"chase camera retracts before a wall and preserves near-plane clearance")
	player.weapons.storm.add_charge(1.0)
	Input.action_press("bifrost")
	await frames(4)
	Input.action_release("bifrost")
	check(player.ultimate.active and player.ultimate.orbit.current and player.ultimate.orbit.global_position.z < 1.35,"Bifrost blend sweeps against the same wall")
	key(KEY_ESCAPE)
	await frames(3)
	var strikes: int = player.ultimate.strikes
	await get_tree().create_timer(0.73,true,false,true).timeout
	check(mission.state == Mission.State.PAUSED and player.ultimate.active and player.ultimate.strikes == strikes and Engine.time_scale == 1.0,"Bifrost does not advance while the pause menu is open")
	key(KEY_ESCAPE)
	await frames(3)
	check(mission.state == Mission.State.PLAYING and is_equal_approx(Engine.time_scale,0.32),"resuming restores the remaining Bifrost time window")
	await get_tree().create_timer(0.75,true,false,true).timeout
	check(not player.ultimate.active and player.ultimate.strikes == 5 and Engine.time_scale == 1.0 and player.camera.current,"five strikes complete and restore the chase camera and time scale")
	player.weapons.storm.add_charge(1.0)
	Input.action_press("bifrost")
	await frames(3)
	Input.action_release("bifrost")
	key(KEY_ESCAPE)
	await frames(2)
	key(KEY_R)
	await frames(5)
	check(mission.state == Mission.State.PLAYING and not player.ultimate.active and player.camera.current and Engine.time_scale == 1.0,"R from the paused Bifrost cancels the cinematic and restarts")
	wall.queue_free()
	await frames(3)

func verify_outcomes() -> void:
	for wave in range(1,4):
		for enemy: AlienSquadAI in get_tree().get_nodes_in_group("invaders"):
			while not enemy.dead:
				enemy.take_hit(Vector3.UP*2400.0,&"bifrost")
		await frames(3)
		if wave < 3:
			check(mission.waves_cleared == wave and mission.wave_banner.visible,"wave %d shows its clear notice" % wave)
			mission.spawner.delay = 5.0
			await frames(3)
	check(mission.boss_defeated and mission.enemies_defeated == 24 and mission.state == Mission.State.PLAYING,"wave-three clear waits for the relay objective")
	for relay in get_tree().get_nodes_in_group("relays"):
		relay.smash(&"bifrost")
	await frames(4)
	check(mission.state == Mission.State.VICTORY and mission.pause_menu.page == &"result" and mission.relays_liberated == 3 and mission.peak_combo > 1 and mission.mission_time() > 0,"all objectives produce victory with mission statistics")
	press(mission.pause_menu,"Replay mission  [R]")
	await frames(5)
	var plasma := AlienPlasma.new()
	plasma.damage = PlayerController.MAX_HEALTH
	mission.arena.add_child(plasma)
	plasma.direction = Vector3.FORWARD
	plasma.global_position = player.global_position + Vector3(0,1,1)
	await frames(10)
	check(mission.state == Mission.State.DEFEAT and player.health == 0.0 and get_tree().paused and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE,"lethal plasma opens the defeat debrief")
	press(mission.pause_menu,"Retry mission  [R]")
	await frames(5)
	check(mission.state == Mission.State.PLAYING and player.health == PlayerController.MAX_HEALTH and mission.relays_liberated == 0 and mission.enemies_defeated == 0,"Retry restores health, waves and mission statistics")

func profile_presets() -> void:
	var viewport := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport, true)
	var initial_skips := audio_skips()
	mission.spawner.wave = 2
	for enemy in get_tree().get_nodes_in_group("invaders"):
		enemy.remove_from_group("invaders")
		enemy.queue_free()
	mission.spawner.start_wave()
	for preset in Settings.PRESETS.size():
		Settings.set_preference("graphics_preset",preset)
		await frames(20)
		var environmental: bool = mission.arena.environment.ssr_enabled == (preset < 2) and mission.arena.environment.ssao_enabled == (preset < 2)
		var antialiasing := get_viewport().msaa_3d == (Viewport.MSAA_2X if preset == 0 else Viewport.MSAA_DISABLED)
		var distance := is_equal_approx(mission.arena.sun.directional_shadow_max_distance,[80.0,62.0,43.0][preset])
		check(environmental and antialiasing and distance,"%s applies SSR, SSAO, MSAA and shadow range" % Settings.PRESETS[preset])
		var cpu := PackedFloat32Array()
		var gpu := PackedFloat32Array()
		var times := PackedFloat32Array()
		var start := Time.get_ticks_usec()
		var previous := start
		var draw_compiles_before := draw_compiles()
		for i in 120:
			if i % 30 == 0:
				EventBus.heavy_impact_landed.emit(Vector3.ZERO,1.0)
				EventBus.distant_thunder.emit(1.0)
				CombatEffects.shockwave(mission.arena,Vector3(-2+i/30.0,0,-8))
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			times.append((now-previous)/1000.0)
			previous = now
			cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport))
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
		times.sort()
		cpu.sort()
		gpu.sort()
		print("PROFILE %s RENDER_CPU_P50_MS=%.3f RENDER_GPU_P50_MS=%.3f" % [Settings.PRESETS[preset],cpu[59],gpu[59]])
		print("PROFILE %s FPS=%.1f P50_MS=%.2f P95_MS=%.2f P99_MS=%.2f DRAW_COMPILATIONS=%d" % [
			Settings.PRESETS[preset],120000000.0/(previous-start),times[59],times[113],times[118],draw_compiles()-draw_compiles_before])
	RenderingServer.viewport_set_measure_render_time(viewport, false)
	check(mission.audio.playback != null and mission.audio.stems.size() == 3,"stacked impacts retain the three live generator stems")
	check(peak_master_db < -1.0,"overlapping thunder and impact mix keeps sampled Master peak below -1 dB")
	check(audio_skips() == initial_skips,"no audio generator buffer underruns during the mix stress")

func draw_compiles() -> int:
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW)

func audio_skips() -> int:
	var skipped := 0
	for stream: AudioStreamGeneratorPlayback in mission.audio.stems:
		skipped += stream.get_skips()
	return skipped

func capture_showcase() -> void:
	Settings.set_preference("graphics_preset",0)
	key(KEY_R)
	await frames(25)
	player.global_position = Vector3(0,0.05,8)
	player.rotation.y = PI - 0.55
	var shot := Camera3D.new()
	mission.arena.add_child(shot)
	shot.fov = 53
	shot.global_position = Vector3(-3.4,1.05,11.25)
	shot.look_at(Vector3(0.85,1.43,7.9))
	shot.make_current()
	mission.arena.get_node("HUD").hide()
	await frames(18)
	CombatEffects.shockwave(mission.arena,Vector3(1.8,0,6.0))
	player.ultimate._strike(Vector3(5.0,0.0,8.0))
	CombatEffects.scorch(mission.arena,Vector3.ZERO+Vector3.BACK*8.2,5.8)
	EventBus.heavy_impact_landed.emit(Vector3(1.8,0,6.0),1.0)
	await frames(9)
	await RenderingServer.frame_post_draw
	var still := get_viewport().get_texture().get_image()
	check(still.get_size() == Vector2i(1920,1080) and still.save_png(CAPTURE) == OK,"saved the 1920×1080 Forward+ hero showcase")

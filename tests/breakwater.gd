extends Node
## Exercise live UI, input, blend graph and Jolt. The route uses no positional shortcuts.
var game: Node
var hero: PlayerController
var failures := 0
var recording := ""
var trace: FileAccess
var last_frame := 0
var viewport: RID
var capture := false
var output := "user://"
var distance_run := 0.0
var missing := 0
var peak_speed := 0.0
var max_step := 0.0
var previous := Vector3.ZERO
var replaying := false
var held_inputs := {}
var injected_pause := false

func hold_action(action: StringName, strength := 1.0) -> void:
	held_inputs[action] = strength
	Input.action_press(action,strength)

func end_action(action: StringName) -> void:
	held_inputs.erase(action)
	Input.action_release(action)

func check(ok: bool, message: String) -> void:
	print("PASS: " if ok else "FAIL: ",message)
	failures += int(not ok)

func _ready() -> void:
	# These replays drive real button signals and virtual actions. Avoid
	# physical clicks or Enter activating a focused button during warm-up.
	get_viewport().gui_disable_input = true
	run.call_deferred()

func _process(_delta: float) -> void:
	if recording.is_empty():
		return
	var now := Time.get_ticks_usec()
	trace.store_csv_line(PackedStringArray([recording,str((now-last_frame)*.001),
		str(Performance.get_monitor(Performance.TIME_PROCESS)*1000),
		str(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000),
		str(RenderingServer.viewport_get_measured_render_time_cpu(viewport)),
		str(RenderingServer.viewport_get_measured_render_time_gpu(viewport)),
		str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)),
		str(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		str(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		str(get_tree().get_node_count()),str(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		str(cell_count()),str(load_count()),str(hero.velocity.length())]))
	last_frame = now

func _physics_process(_delta: float) -> void:
	# Only the automated route may resume after a desktop focus change.
	if replaying and get_tree().paused:
		print("QUAY_FOCUS pause at ",hero.global_position)
		check(game.pause_menu.root.visible and Engine.time_scale==1.0,"focus pause before replay resume")
		game.resume()
	# A focus change clears even synthetic Input actions. Restore only actions
	# still down on the replay timeline. Never synthesize input in the game.
	if replaying:
		for action: StringName in held_inputs:
			if not Input.is_action_pressed(action):
				Input.action_press(action,held_inputs[action])
				print("QUAY_RESTORE ",action)
	if not recording.begins_with("flight"):
		return
	var p := hero.global_position
	var step := p.distance_to(previous)
	max_step = maxf(step,max_step)
	previous = p
	distance_run += step
	if hero.flying:
		peak_speed = maxf(peak_speed,hero.velocity.length())
	if not local_ready(p):
		missing += 1

func cell_count() -> int:
	return game.arena.resident.size()

func load_count() -> int:
	return game.arena.activations

func local_ready(p: Vector3) -> bool:
	return game.arena.resident.has(roundi(p.z/108.0))

func start(label: String) -> void:
	recording = label
	last_frame = Time.get_ticks_usec()
	previous = hero.global_position

func ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame

func frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame

func photo(label: String) -> void:
	if not capture:
		return
	await RenderingServer.frame_post_draw
	var err := get_viewport().get_texture().get_image().save_png(output.path_join(label+".png"))
	check(err==OK,"capture "+label)

func press(label: String) -> void:
	for button: Button in game.title.find_children("*","Button",true,false):
		if button.text==label and button.is_visible_in_tree():
			button.pressed.emit()
			return
	check(false,"button "+label)

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
		if arg=="--capture":
			capture = true
	viewport = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport,true)
	trace = FileAccess.open(output.path_join("quay.csv"),FileAccess.WRITE)
	if not trace:
		push_error("No writable trace path")
		get_tree().quit(1)
		return
	var notices := FileAccess.open(output.path_join("Godot-notices.txt"),FileAccess.WRITE)
	notices.store_line(Engine.get_license_text())
	notices.store_line(JSON.stringify(Engine.get_copyright_info(),"  "))
	var license_texts := Engine.get_license_info()
	for key in license_texts:
		notices.store_line(key+"\n"+license_texts[key])
	notices.close()
	trace.store_line("phase,frame_ms,process_ms,physics_ms,render_cpu_ms,render_gpu_ms,renderer_bytes,draw_calls,objects,nodes,resources,cells,activations,speed")
	game = preload("res://core/breakwater.tscn").instantiate()
	add_child(game)
	hero = game.player
	# Replay virtual actions without letting foreground key events steer the route.
	for action in InputMap.get_actions():
		if not String(action).begins_with("ui_"):
			InputMap.action_erase_events(action)
	hero.set_process_unhandled_input(false)
	# Configure pacing before title warm-up so swapchain recreation does
	# not fall inside the first street sample.
	if "--uncapped" in OS.get_cmdline_user_args():
		Engine.max_fps = 0
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	DisplayServer.window_set_title("Project Valhalla   /   Automated flight test")
	await frames(50)
	check(game.in_title and get_tree().paused and game.shot.current,"live rooftop title")
	check(hero.imported_hero != null and AssetLibrary.hero_diagnostic("kestrel",hero.imported_hero).is_empty(),"Kestrel imported")
	check(AssetLibrary.paths.keys()==["kestrel"],"no legacy model scans")
	var expected := ["idle","walk","run","sprint","hover","flight","ascent","dive","fall",
		"jump","launch","brake","land","impact","attack","left","right"]
	var seen := {}
	for key in expected:
		var clip: StringName = hero.imported_hero.clips.get(key,&"")
		check(not clip.is_empty() and not seen.has(clip) and hero.imported_hero.animation_player.has_animation(clip),"distinct suit action "+key)
		seen[clip] = true
	await photo("title")
	game.title.root.hide()
	await frames(3)
	await photo("portrait")
	game.title.root.show()
	press("Settings")
	await frames(6)
	await photo("settings")
	press("Display and camera")
	await frames(6)
	await photo("display")
	await verify_preferences()
	press("Back")
	press("Back")
	press("Explore")
	await ticks(65)
	check(hero.is_on_floor() and hero.camera.current and not get_tree().paused,"title to street")
	check(get_tree().get_node_count_in_group("invaders")==0,"no harbor population")
	await photo("street")
	game.pause()
	await frames(4)
	await photo("pause")
	check(get_tree().paused and game.pause_menu.root.visible,"pause owns the session")
	game.resume()
	check(not get_tree().paused and hero.camera.current,"resume returns to follow")
	replaying = true
	if "--quick" in OS.get_cmdline_user_args():
		await finish()
		return
	if DisplayServer.get_name()!="headless":
		check(get_viewport().get_texture().get_size()==Vector2(1920,1080),"1080p viewport")
		if "--uncapped" in OS.get_cmdline_user_args():
			check(Engine.max_fps==0 and DisplayServer.window_get_vsync_mode()==DisplayServer.VSYNC_DISABLED,"uncapped route")
	print("QUAY_PACING fps_limit=",Engine.max_fps," vsync=",DisplayServer.window_get_vsync_mode()," scale=",get_viewport().scaling_3d_scale," window=",get_viewport().size," viewport=",get_viewport().get_texture().get_size())
	start("street")
	await frames(135)
	recording = ""
	var bone := hero.imported_hero.skeleton
	var hand := bone.find_bone("Hand.R")
	var at_rest := bone.get_bone_global_pose(hand)
	hold_action("move_forward")
	await ticks(22)
	check(hero.imported_hero.current_state==&"run" or hero.imported_hero.current_state==&"walk","moving animation")
	hold_action("sprint")
	await ticks(32)
	check(hero.imported_hero.playback.get_current_node()==&"sprint","sprint in AnimationTree")
	check(at_rest.origin.distance_to(bone.get_bone_global_pose(hand).origin)>.03,"hand moved during playback")
	end_action("sprint")
	end_action("move_forward")
	await ticks(25)
	await launch(.58)
	await ticks(125)
	check(hero.flying and hero.velocity.length()>47 and hero.imported_hero.playback.get_current_node()==&"ascent","powered climb")
	await photo("ascent")
	hero.look(Vector2(0,-hero.pivot.rotation.x))
	await ticks(57)
	check(hero.imported_hero.playback.get_current_node()==&"flight","bank to level flight")
	await photo("flight")
	end_action("sprint")
	hold_action("jump")
	await ticks(68)
	end_action("jump")
	check(hero.mode==hero.Mode.HOVER and hero.motion.horizontal_speed<1,"precision air brake")
	hold_action("slam_dive")
	await ticks(2)
	end_action("slam_dive")
	await ticks(10)
	check(hero.diving and hero.imported_hero.current_state==&"dive","dive animation interrupt")
	hold_action("jump")
	await ticks(6)
	end_action("jump")
	check(hero.mode==hero.Mode.HOVER and hero.velocity.y>=-1.51,"abort dive without impact")
	await launch(.66)
	await ticks(96)
	hero.look(Vector2(0,-hero.pivot.rotation.x))
	await ticks(36)
	end_action("sprint")
	hold_action("jump")
	await ticks(55)
	hero.look(Vector2(.42,-.47))
	await frames(26)
	await photo("skyline")
	start("skyline")
	await frames(125)
	recording = ""
	end_action("jump")
	var laps := 0
	var extended := "--extended" in OS.get_cmdline_user_args()
	var soak := "--soak" in OS.get_cmdline_user_args()
	var stress := "--stress" in OS.get_cmdline_user_args()
	var minimum_laps := 24 if stress else 2
	var initial_resources := 0
	var initial_nodes := 0
	var first_tick := Engine.get_physics_frames()
	var begin := Time.get_ticks_msec()
	while true:
		await fly_to(-3)
		await fly_to(1)
		laps += 1
		trace.flush()
		var resources := int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
		var nodes := get_tree().get_node_count()
		print("QUAY_LAP ",laps," nodes=",nodes," resources=",resources," orphans=",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)," cells=",game.arena.resident.size()," static=",OS.get_static_memory_usage()," ticks=",Engine.get_physics_frames()-first_tick)
		if laps==1:
			initial_resources = resources
			initial_nodes = nodes
		if stress:
			check(resources<=initial_resources+2 and nodes<=initial_nodes+12 and Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)==0,"no sustained scene growth")
		if failures or (not soak and laps>=minimum_laps) or (soak and Time.get_ticks_msec()-begin>=600000):
			break
	if stress:
		check(injected_pause,"focus loss exercised during flight")
		check(laps>=24 and Engine.get_physics_frames()-first_tick>=36000,"ten minutes of simulated traversal")
	if soak:
		print("QUAY_SOAK elapsed_ms=",Time.get_ticks_msec()-begin," laps=",laps)
		check(Time.get_ticks_msec()-begin>=600000,"ten minute real-time soak")
	check(game.arena.activations>7 and game.arena.evictions>=3,"streamed strips reactivated")
	check(game.arena.resident.size()<=5 and missing==0,"bounded working set and no absent local strip")
	check(max_step<1.05 and peak_speed>=47.8,"continuous motion at cruise speed")
	print("QUAY_ROUTE metres=",distance_run," peak_speed=",peak_speed," step=",max_step," missing=",missing," adds=",game.arena.activations," evictions=",game.arena.evictions," worst_activate_us=",game.arena.worst_activation_us)
	if extended and failures==0:
		trace.close()
		trace = FileAccess.open(output.path_join("extended.csv"),FileAccess.WRITE)
		trace.store_line("phase,frame_ms,process_ms,physics_ms,render_cpu_ms,render_gpu_ms,renderer_bytes,draw_calls,objects,nodes,resources,cells,activations,speed")
		var repeated := 0
		var began := Time.get_ticks_msec()
		while Time.get_ticks_msec()-began<180000 and failures==0:
			await fly_to(-3)
			await fly_to(1)
			repeated += 1
			trace.flush()
			check(get_tree().get_node_count()<=initial_nodes+12 and Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)<=initial_resources+2,"extended route lifetime")
			print("QUAY_REPEAT ",repeated," nodes=",get_tree().get_node_count()," resources=",Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
		check(missing==0 and Time.get_ticks_msec()-began>=180000,"three minutes real-time coverage")
		print("EXTENDED_COMPLETE elapsed_ms=",Time.get_ticks_msec()-began," laps=",repeated," missing=",missing," worst_activate_us=",game.arena.worst_activation_us)
	var roof := hero.global_position
	print("QUAY_ANCHOR ",hero.recovery.anchor.origin," expected=",roof," paused=",get_tree().paused)
	check(hero.recovery.anchor.origin.distance_to(roof)<.12,"last static roof remembered")
	hero.global_position.y = -40
	await ticks(3)
	print("QUAY_RECOVERED ",hero.global_position," mode=",hero.mode)
	check(hero.global_position.distance_to(roof)<.3,"last rooftop recovery")
	await finish()

func launch(pitch: float) -> void:
	hero.look(Vector2(0,pitch-hero.pivot.rotation.x))
	if hero.is_on_floor():
		hold_action("jump")
		await ticks(2)
		end_action("jump")
	hold_action("sprint")
	await ticks(2)

func verify_preferences() -> void:
	var stored: String = Settings.settings_path
	Settings.settings_path = "user://quay_test_%d.cfg" % OS.get_process_id()
	var slider := game.title.root.find_child("fov",true,false) as HSlider
	var reflections := game.title.root.find_child("reflections",true,false) as OptionButton
	slider.value = 83
	reflections.item_selected.emit(1)
	Settings.set_preference("sfx",.48)
	Settings.set_preference("shadows",2)
	Settings.set_preference("scale",1)
	Settings.set_preference("effects",1)
	Settings.set_preference("shake",0.0)
	press("Save settings")
	Settings.load_settings()
	check(Settings.values.fov==83 and Settings.values.shake==0.0 and is_equal_approx(Settings.values.sfx,.48),"saved camera and audio settings")
	check(not game.arena.environment.ssr_enabled and not game.arena.environment.volumetric_fog_enabled and game.arena.sun.directional_shadow_max_distance==105 and is_equal_approx(get_viewport().scaling_3d_scale,.75),"display overrides applied")
	Settings.set_preference("fov",INF)
	Settings.set_preference("reflections",999)
	check(Settings.values.fov==75 and Settings.values.reflections==0,"invalid display settings rejected")
	DirAccess.remove_absolute(Settings.settings_path)
	Settings.settings_path = stored
	Settings.load_settings()
	await frames(20)

func fly_to(id: int) -> void:
	var goal := Vector3(-26,28.8,id*108-23)
	# Vertical clearance before turning over the next cornice.
	if hero.is_on_floor():
		hero.look(Vector2(-hero.rotation.y,0))
		await launch(1.23)
		await ticks(59)
	else:
		hold_action("sprint")
	start("flight_out" if id<0 else "flight_return")
	for i in 800:
		if i==135 and not injected_pause and "--stress" in OS.get_cmdline_user_args():
			injected_pause = true
			game.pause()
			Input.action_release("sprint")
			await ticks(2)
			check(not get_tree().paused and Input.is_action_pressed("sprint") and hero.flying,
				"replay recovers held flight after focus flush")
		var diff := goal-hero.global_position
		var horizontal := Vector2(diff.x,diff.z).length()
		if horizontal<1.85:
			break
		var heading := atan2(-diff.x,-diff.z)
		var pitch := clampf((65-hero.global_position.y)*.028,-.15,.32)
		hero.look(Vector2(angle_difference(hero.rotation.y,heading),pitch-hero.pivot.rotation.x))
		await ticks(1)
	end_action("sprint")
	var from := goal+Vector3.UP*32
	var hit := hero.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from,goal-Vector3.UP,1))
	check(not hit.is_empty() and absf(hit.position.y-goal.y)<.08,"Jolt roof support ready before dive")
	var vent := goal+Vector3(-7,0,4)
	var cover := hero.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(
		vent+Vector3.UP*4,vent-Vector3.UP,1))
	check(not cover.is_empty() and absf(cover.position.y-vent.y-(1.9 if id==0 else 1.8))<(.07 if id==0 else .04),"rooftop equipment has resident collision")
	hold_action("slam_dive")
	await ticks(2)
	end_action("slam_dive")
	for i in 165:
		if hero.motion.landing:
			break
		await ticks(1)
	recording = ""
	print("QUAY_CONTACT ",goal," actual=",hero.global_position)
	check(hero.motion.landing and hero.global_position.distance_to(goal)<2.1,"rooftop landing "+str(id))
	check(hero.imported_hero.current_state==&"impact","heavy landing triggered")
	await ticks(12)
	if capture:
		await photo("impact" if id<0 else "return")
	await ticks(40)
	check(hero.is_on_floor() and hero.imported_hero.current_state==&"idle","settled rooftop pose")
	if capture and id<0:
		await photo("roof")
		capture = false
	start("roof")
	await frames(90)
	recording = ""

func finish() -> void:
	replaying = false
	trace.close()
	RenderingServer.viewport_set_measure_render_time(viewport,false)
	game.audio.stop_audio()
	# --fixed-fps advances game timers faster than the audio server's real clock.
	var deadline := Time.get_ticks_msec()+220
	while Time.get_ticks_msec()<deadline:
		if DisplayServer.get_name()=="headless":
			OS.delay_msec(4)
		await get_tree().process_frame
	print("QUAY_FAILURES=",failures)
	get_tree().quit(int(failures>0))

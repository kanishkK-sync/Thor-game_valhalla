extends Node
## Replay the normal input path at fixed physics ticks. Only fault tests inject positions.
const EXPLORATION := preload("res://core/exploration.tscn")
const HARBOR := preload("res://core/mission.tscn")
var session: Node
var player: PlayerController
var failures := 0
var recording := false
var last_frame := 0
var times := PackedFloat32Array()
var peak_bytes := 0
var trace: FileAccess
var viewport: RID

func _ready() -> void:
	run.call_deferred()

func check(valid: bool, description: String) -> void:
	print("PASS: " if valid else "FAIL: ", description)
	failures += int(not valid)

func _process(_delta: float) -> void:
	if not recording:
		return
	var now := Time.get_ticks_usec()
	var ms := (now - last_frame) / 1000.0
	times.append(ms)
	last_frame = now
	peak_bytes = maxi(peak_bytes, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED))
	var p := player.global_position
	trace.store_line("%.3f,%.3f,%.3f,%.3f,%s,%s,%.2f,%.3f,%.3f,%.3f,%.3f,%.3f,%d" % [
		p.x,p.y,p.z,player.velocity.length(),player.motion.mode,player.view.Mode.keys()[player.view.mode],
		player.camera.fov,ms,Performance.get_monitor(Performance.TIME_PROCESS)*1000.0,
		Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.0,
		RenderingServer.viewport_get_measured_render_time_cpu(viewport),
		RenderingServer.viewport_get_measured_render_time_gpu(viewport),failures])

func ticks(count: int) -> void:
	for i in count:
		await get_tree().physics_frame

func run() -> void:
	session = EXPLORATION.instantiate()
	add_child(session)
	player = session.player
	await ticks(65)
	check(player.is_on_floor() and player.mode == player.Mode.GROUNDED, "exploration spawn grounded")
	check(not session.arena.has_node("SiegeSpawner") and get_tree().get_node_count_in_group("relays") == 0, "no encounter or relay")
	check(AssetLibrary.hero_diagnostic("hero",player.imported_hero).is_empty(), "required hero rig and motions")
	check("missing" in AssetLibrary.hero_diagnostic("missing", null), "missing hero diagnostic")
	check(AssetLibrary.equipment("absent") == null, "optional equipment omitted")
	test_time()
	await test_scope()
	await test_camera()
	viewport = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport,true)
	trace = FileAccess.open("user://route.csv",FileAccess.WRITE)
	if not trace:
		push_error("Cannot record route CSV")
		get_tree().quit(1)
		return
	trace.store_line("x,y,z,speed,mode,camera,fov,frame_ms,process_ms,physics_ms,render_cpu_ms,render_gpu_ms,errors")
	check(player.recovery.invalid(Transform3D(Basis.IDENTITY,Vector3(10,-1,3)),Vector3.ZERO), "below plaza rejected")
	check(not player.recovery.invalid(Transform3D(Basis.IDENTITY,Vector3(310,150,-280)),Vector3.ZERO), "high altitude travel")
	check(player.recovery.invalid(Transform3D.IDENTITY,Vector3(INF,0,0)), "reject nonfinite velocity")
	var start := Time.get_ticks_msec()
	var soak := "--soak" in OS.get_cmdline_user_args()
	var laps := 0
	while true:
		last_frame = Time.get_ticks_usec()
		recording = true
		await route()
		recording = false
		laps += 1
		trace.flush()
		print("ROUTE_LAP ",laps," nodes=",get_tree().get_node_count()," resources=",Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)," orphans=",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)," memory=",OS.get_static_memory_usage())
		if failures or not soak or Time.get_ticks_msec()-start >= 600000:
			break
		player.global_transform = Transform3D(Basis.IDENTITY,session.START)
		player.velocity = Vector3.ZERO
		player.pivot.rotation.x = 0
		await ticks(70)
	if soak and not failures:
		print("SOAK_COMPLETE")
	trace.close()
	RenderingServer.viewport_set_measure_render_time(viewport,false)
	times.sort()
	print("ROUTE_PROFILE samples=%d p50=%.2f p95=%.2f p99=%.2f max=%.2f renderer=%d" % [
		times.size(), times[int(times.size()*0.5)],times[int(times.size()*0.95)],times[int(times.size()*0.99)],times[-1],peak_bytes])
	await return_to_harbor()
	print("ROUTE_FAILURES=",failures)
	get_tree().quit(int(failures > 0))

func test_time() -> void:
	player.weapons.freeze_frame(150)
	check(Engine.time_scale == 0.05, "hit stop")
	session.pause()
	player.weapons.freeze_frame(200)
	check(get_tree().paused and Engine.time_scale == 1.0,"pause wins over hit stop")
	session.resume()
	check(Engine.time_scale == 1.0, "old hit stop discarded")
	player.clock.set_cinematic(true)
	player.weapons.freeze_frame(10)
	check(Engine.time_scale == 0.32,"cinematic priority")
	player.clock.recover()
	check(Engine.time_scale == 1.0,"recovery clears slowdown")

func test_scope() -> void:
	var encounter := Node3D.new()
	session.arena.add_child(encounter)
	var spawner := SiegeSpawner.new()
	spawner.scope = encounter
	encounter.add_child(spawner)
	var unrelated := Node3D.new()
	session.arena.add_child(unrelated)
	unrelated.add_to_group("transient_vfx")
	var outside_prop := get_tree().get_first_node_in_group("destructible_props") as RigidBody3D
	var initial := outside_prop.position
	outside_prop.position += Vector3.UP * 3.0
	var local := Node3D.new()
	encounter.add_child(local)
	local.add_to_group("transient_vfx")
	var before := player.global_position
	await ticks(3)
	spawner.reset_waves()
	check(is_instance_valid(unrelated) and not unrelated.is_queued_for_deletion() and not is_instance_valid(local),"reset scoped effects")
	check(outside_prop.position.y > initial.y+2.5,"unrelated prop preserved")
	outside_prop.position = initial
	outside_prop.linear_velocity = Vector3.ZERO
	check(player.global_position.distance_to(before) < 0.1 and spawner.members(&"invaders").size() == 6, "local reset preserves exploration player")
	encounter.queue_free()
	unrelated.queue_free()
	await ticks(4)

func test_camera() -> void:
	var origin := player.global_position
	var surface := StandardMaterial3D.new()
	session.arena.make_block("WallCheck",origin+Vector3(0,2,1.7),Vector3(4,4,0.3),surface)
	session.arena.make_block("RoofCheck",origin+Vector3(0,3,0),Vector3(5,0.3,5),surface)
	session.arena.make_block("CornerCheck",origin+Vector3(1.7,2,0),Vector3(0.3,4,4),surface)
	await ticks(4)
	check(player.camera.current and player.camera.position.z < 1.6, "follow retracts against wall")
	player.look(Vector2(PI/4,0))
	await ticks(3)
	check(player.camera.global_position.distance_to(origin) < 3, "corner sweep")
	Input.action_press("jump")
	await ticks(3)
	Input.action_release("jump")
	await ticks(40)
	check(player.is_on_floor() and player.camera.current, "low ceiling jump lands beside wall")
	for item in ["WallCheck","RoofCheck","CornerCheck"]:
		session.arena.get_node(item).queue_free()
	player.look(Vector2(-PI/4,0))
	await ticks(5)
	check(player.camera.position.z > 4.0, "camera clears obstruction")
	player.imported_hero.play_action(&"attack",0.42)
	await ticks(2)
	check(player.imported_hero.current_state == &"attack","attack overrides locomotion")
	player.weapons.storm.add_charge(1.0)
	Input.action_press("bifrost")
	await ticks(2)
	Input.action_release("bifrost")
	check(player.ultimate.active and player.imported_hero.action_remaining == 0,"ability interrupts attack")
	player.reset_traversal()
	await ticks(25)
	check(player.camera.current and Engine.time_scale == 1.0, "return to free movement")

func route() -> void:
	Input.action_press("move_forward")
	await ticks(24)
	check(player.motion.horizontal_speed > 6 and player.motion.grounded, "walk")
	Input.action_press("sprint")
	await ticks(20)
	check(player.motion.horizontal_speed > 10, "sprint")
	Input.action_release("sprint")
	Input.action_press("jump")
	await ticks(2)
	check(player.motion.jump and player.mode == player.Mode.AIRBORNE, "jump event")
	await ticks(30)
	check(player.mode == player.Mode.HOVER and player.motion.vertical_velocity >= -1.6,"hover")
	Input.action_release("jump")
	Input.action_release("move_forward")
	player.look(Vector2(0,0.24))
	Input.action_press("sprint")
	await ticks(1)
	check(player.motion.takeoff, "flight takeoff")
	await ticks(98)
	player.look(Vector2(0,-0.24))
	await ticks(45)
	check(player.flying and player.velocity.length() > 47 and player.camera.fov > 90,"flight speed and FOV")
	var position_before := player.global_position
	session._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await ticks(4)
	check(get_tree().paused and player.global_position == position_before, "focus loss pauses flight")
	session.resume()
	Input.action_press("sprint")
	for i in 260:
		if player.global_position.z < -264:
			break
		await ticks(1)
	check(player.global_position.z < -244 and player.flying,"cross former harbor limit")
	player.look(Vector2(PI,0))
	await ticks(38)
	check(player.velocity.z > 32 and player.motion.facing.z > 0.99, "reverse heading")
	Input.action_release("sprint")
	await ticks(22)
	check(player.velocity.z < 32 and not player.flying, "brake")
	Input.action_press("slam_dive")
	await ticks(2)
	Input.action_release("slam_dive")
	check(player.diving and not player.flying, "dive")
	for i in 85:
		if player.motion.landing:
			break
		await ticks(1)
	check(player.motion.landing and absf(player.global_position.y-8) < 0.15, "elevated landing event")
	await ticks(28)
	check(player.mode == player.Mode.GROUNDED and player.camera.fov < 78, "ground camera restored")
	var safe := player.global_position
	player.global_position.y = -40
	await ticks(1)
	check(player.mode == player.Mode.RECOVERY and player.global_position.distance_to(safe)<0.2, "recover to last pier contact")
	var bad := player.global_transform
	bad.origin.x = NAN
	check(player.recover_if_invalid(bad) and player.global_transform.is_finite(), "reject nonfinite pose before physics")
	await ticks(10)
	Input.action_press("sprint")
	Input.action_press("jump")
	await ticks(4)
	Input.action_release("jump")
	for i in 390:
		if player.global_position.z > -14:
			break
		await ticks(1)
	Input.action_release("sprint")
	check(player.global_position.distance_to(session.START) < 28, "fly back toward start")
	Input.action_press("slam_dive")
	await ticks(2)
	Input.action_release("slam_dive")
	await ticks(40)

func return_to_harbor() -> void:
	session.audio.stop_audio()
	await get_tree().create_timer(0.18,true,false,true).timeout
	session.free()
	await ticks(3)
	var harbor := HARBOR.instantiate()
	add_child(harbor)
	await ticks(4)
	check(get_tree().paused and harbor.harbor_camera.current and Engine.time_scale == 1.0, "clean harbor title")
	harbor.title.play_requested.emit()
	await ticks(6)
	harbor.player.global_position.x = 250.0
	await ticks(2)
	check(harbor.player.global_position.x < 1 and harbor.spawner.wave == 1, "harbor bounds retained")
	harbor.audio.stop_audio()
	await get_tree().create_timer(0.18,true,false,true).timeout

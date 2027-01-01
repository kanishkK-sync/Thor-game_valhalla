extends "res://tests/breakwater.gd"
const Cell = preload("res://world/city_cell.gd")
var stream: Node3D
var life: Node3D
var probes := 0
var holes := 0
var visited := {}
var cam := Camera3D.new()
var entered := {}
var seams := 0
var last_id := Vector2i.ZERO
var movie_frame := 0

func record_viewport() -> void:
	if movie_frame%2==0:
		var image := get_viewport().get_texture().get_image()
		image.resize(960,540,Image.INTERPOLATE_BILINEAR)
		if image.save_jpg(output.path_join("f%04d.jpg"%(movie_frame/2)),.93)!=OK:
			check(false,"save viewport recording")
			RenderingServer.frame_post_draw.disconnect(record_viewport)
	movie_frame += 1

func cell_count() -> int:
	return stream.active.size()

func load_count() -> int:
	return stream.loads

func local_ready(p: Vector3) -> bool:
	var id := Cell.address(p)
	if id!=last_id:
		seams += 1
	last_id = id
	if id.x==0:
		return super(p)
	visited[id] = true
	if life.hub:
		entered[life.hub] = true
	return stream.active.has(id)

func _physics_process(delta: float) -> void:
	super(delta)
	if not recording.begins_with("flight"):
		return
	var p := hero.global_position
	var v := hero.velocity
	v.y = 0
	# Probe the current ground column and the next 24 m independently of altitude.
	for offset in [0.,24.]:
		var at: Vector3 = p+v.normalized()*offset
		var query := PhysicsRayQueryParameters3D.create(Vector3(at.x,-.05,at.z),Vector3(at.x,-3,at.z),1)
		query.hit_from_inside = true
		var hit := hero.get_world_3d().direct_space_state.intersect_ray(query)
		probes += 1
		if hit.is_empty():
			holes += 1
			if holes<4:
				print("CITY_HOLE ",at)

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
		capture = capture or arg=="--capture"
	viewport = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport,true)
	trace = FileAccess.open(output.path_join("quay.csv"),FileAccess.WRITE)
	trace.store_line("phase,frame_ms,process_ms,physics_ms,render_cpu_ms,render_gpu_ms,renderer_bytes,draw_calls,objects,nodes,resources,cells,activations,speed")
	game = preload("res://core/breakwater.tscn").instantiate()
	add_child(game)
	hero = game.player
	stream = game.arena.districts
	life = game.arena.promenade
	for action in InputMap.get_actions():
		if not String(action).begins_with("ui_"):
			InputMap.action_erase_events(action)
	hero.set_process_unhandled_input(false)
	if "--uncapped" in OS.get_cmdline_user_args():
		Engine.max_fps = 0
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await frames(55)
	press("Explore")
	replaying = true
	await ticks(35)
	check(stream.active.is_empty() and life.hub==0 and life.updates==0,"centre starts without district bodies or AI")
	check(stream.skyline.size()==42,"two wings of 21 proxy blocks")
	if DisplayServer.get_name()!="headless":
		check(get_viewport().get_texture().get_size()==Vector2(1920,1080) and is_equal_approx(get_viewport().scaling_3d_scale,.9),"1080p Balanced")
	print("QUAY_PACING fps_limit=",Engine.max_fps," vsync=",DisplayServer.window_get_vsync_mode()," scale=",get_viewport().scaling_3d_scale," viewport=",get_viewport().get_texture().get_size())
	add_child(cam)
	hold_action("toggle_help")
	await frames(3)
	end_action("toggle_help")
	check(game.hud.guide.visible and "Meridian" in game.hud.guide.text,"landmark guidance")
	await photo("guide")
	await frames(2)
	hold_action("toggle_help")
	await frames(3)
	end_action("toggle_help")
	await frames(3)
	check(not game.hud.guide.visible,"guide dismissed")
	if "--postcards" in OS.get_cmdline_user_args():
		await postcards()
		await finish()
		return
	if "--movie" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless":
		RenderingServer.frame_post_draw.connect(record_viewport)
	await itinerary()
	if RenderingServer.frame_post_draw.is_connected(record_viewport):
		RenderingServer.frame_post_draw.disconnect(record_viewport)
		print("QUAY_MOVIE frames=",(movie_frame+1)/2)
	if "--sweep" in OS.get_cmdline_user_args():
		await sweep()
	await finish()

func itinerary() -> void:
	start("street")
	await frames(120)
	recording = ""
	await launch(.29)
	await leg(Vector3(-3,10,-54),210)
	await leg(Vector3(-396,10,-54),700)
	await brake()
	confirm_yards()
	await street_views(-1)
	end_action("jump")
	await lift(-1)
	await leg(Vector3(-540,85,-108),500)
	await touchdown(Cell.WEST,"timeworks")
	await inspect("yards",Vector3(-434,81,-24),Vector3(-540,27,-108))
	await inspect("clock",Vector3(-466,40,-90),Vector3(-540,39,-108))
	await depart(169.)
	await leg(Vector3(540,170,-108),1650)
	await touchdown(Cell.EAST,"meridian")
	await inspect("reach",Vector3(425,126,-15),Vector3(540,65,-108))
	await inspect("gallery",Vector3(535,77,-31),Vector3(540,80,-108))
	start("skyline")
	await frames(120)
	recording = ""
	await depart(172.)
	await leg(Vector3(396,159,-54),460)
	await brake()
	end_action("jump")
	await descend_to_street()
	await street_views(1)
	hero.look(Vector2(angle_difference(hero.rotation.y,PI/2),0))
	await launch(.32)
	await leg(Vector3(-396,10,-54),1240)
	await brake()
	end_action("jump")
	confirm_circuits()
	check(holes==0 and probes>5000,"no unsupported columns at speed")
	check(missing==0 and max_step<1.05 and peak_speed>=47.8,"continuous streamed flight at cruise")
	check(stream.loads>24 and stream.unloads>16 and stream.peak<=16,"bounded independent loading and eviction")
	check(stream.urgent==0,"prefetch beats safety guard at cruise")
	print("QUAY_CITY distance=",distance_run," speed=",peak_speed," max_step=",max_step," seams=",seams," unique=",visited.size()," probes=",probes," holes=",holes," missing=",missing," loads=",stream.loads," evictions=",stream.unloads," urgent=",stream.urgent," peak=",stream.peak," mount_us=",stream.worst_us," ai_frames=",life.updates)

func confirm_yards() -> void:
	check(life.hub==-1 and life.visible,"Yards circuit live")

func confirm_circuits() -> void:
	check(entered.has(1) and entered.has(-1),"both circuits entered")

func leg(goal: Vector3, limit: int) -> void:
	start("flight_high" if goal.y>100 else "flight_low")
	var captured := false
	for i in limit:
		var diff := goal-hero.global_position
		var length := Vector2(diff.x,diff.z).length()
		if length<1.75:
			break
		var pitch := clampf(diff.y*.046,-.69,.69)
		var heading := atan2(-diff.x,-diff.z)
		hero.look(Vector2(angle_difference(hero.rotation.y,heading),pitch-hero.pivot.rotation.x))
		if capture and not captured and goal.x< -300 and absf(hero.position.x+212)<1 and goal.y<20:
			recording = ""
			await photo("portal")
			captured = true
			start("flight_low")
		await ticks(1)
	recording = ""
	var delta := hero.position-goal
	print("CITY_LEG ",goal," actual=",hero.global_position)
	check(Vector2(delta.x,delta.z).length()<2 and absf(delta.y)<6,"flight waypoint "+str(goal))

func brake() -> void:
	end_action("sprint")
	hold_action("jump")
	await ticks(43)

func lift(side: int) -> void:
	hero.look(Vector2(angle_difference(hero.rotation.y,-side*PI/2),0))
	await launch(1.24)
	await ticks(106)

func depart(at: float) -> void:
	# Leave along the open south face of each roof.
	hero.look(Vector2(angle_difference(hero.rotation.y,PI),0))
	await launch(1.24)
	for i in 200:
		if hero.global_position.y>=at:
			break
		await ticks(1)

func touchdown(goal: Vector3, label: String) -> void:
	end_action("sprint")
	hold_action("slam_dive")
	await ticks(2)
	end_action("slam_dive")
	for i in 205:
		if hero.motion.landing:
			break
		await ticks(1)
	print("CITY_ROOF ",label," ",hero.position)
	check(hero.motion.landing and hero.position.distance_to(goal)<2.2,"land on "+label)
	await ticks(50)
	check(hero.is_on_floor() and hero.recovery.anchor.origin.distance_to(goal)<2.4,"remember "+label)
	check(life.hub==0,"circuit asleep on "+label)
	await photo(label)
	start("roof")
	await frames(90)
	recording = ""

func descend_to_street() -> void:
	hold_action("slam_dive")
	await ticks(2)
	end_action("slam_dive")
	await ticks(202)
	check(hero.is_on_floor() and absf(hero.position.y)<.04,"land between east blocks")

func street_views(side: int) -> void:
	var prefix := "west" if side<0 else "east"
	var x := side*396.
	var t: float = life.cars[0]
	var foot: Vector3 = life.people[0]
	var rendered: Transform3D = life.batches.coat0.get_instance_transform(0)
	await ticks(40)
	check(life.hub==side and absf(life.cars[0]-t)>.1,"moving traffic "+prefix)
	check(foot.distance_to(life.people[0])>.18,"pedestrian path advances "+prefix)
	if DisplayServer.get_name()!="headless":
		check(rendered.origin.distance_to(life.batches.coat0.get_instance_transform(0).origin)>.18,"walking pedestrians "+prefix)
	await inspect(prefix+"_street",Vector3(x-39,2.1,-54),Vector3(x+17,5,-41))
	await inspect(prefix+"_avenue",Vector3(x+66,4,-33),Vector3(x+54,5,29))
	if capture:
		for walker: Vector3 in life.people:
			if walker.z< -42 and absf(walker.x)<36:
				var at := life.position+walker
				await inspect(prefix+"_life",at+Vector3(5,1.62,-2.1),at+Vector3(0,.99,0))
				break
		for car: float in life.cars:
			var at: Vector3 = life.position+life.on_path(life.road,car,.01).origin
			if at.z< -49 and absf(at.x)<59:
				await inspect(prefix+"_traffic",at+Vector3(10,1.73,-3.34),at+Vector3(1.6,.98,0))
				break

func inspect(label: String, eye: Vector3, aim: Vector3) -> void:
	if not capture:
		return
	game.hud.hide()
	cam.current = true
	cam.fov = 65.
	cam.global_position = eye
	cam.look_at(aim)
	await frames(14)
	await photo(label)
	hero.camera.current = true
	game.hud.show()

func postcards() -> void:
	# Inspection-only placements. Keep these out of measured traversal.
	for side in [-1,1]:
		hero.reset_traversal()
		hero.global_position = Vector3(side*396,.21,-54)
		await ticks(38)
		await street_views(side)
		hero.reset_traversal()
		hero.global_position = (Cell.WEST if side<0 else Cell.EAST)+Vector3.UP*.1
		await ticks(38)
		if side<0:
			await inspect("yards",Vector3(-434,81,-24),Vector3(-540,27,-108))
			await inspect("clock",Vector3(-466,40,-90),Vector3(-540,39,-108))
			await inspect("harbour",Vector3(-662,49,73),Vector3(-528,15,-40))
		else:
			await inspect("reach",Vector3(425,126,-15),Vector3(540,65,-108))
			await inspect("gallery",Vector3(535,77,-31),Vector3(540,80,-108))
		hero.reset_traversal()
		hero.global_position = Vector3(side*227,1,-54)
		await ticks(29)
		await inspect("portal%d"%side,Vector3(side*212,7,-54),Vector3(side*266,13,-54))

func sweep() -> void:
	# Deliberate discontinuities are separate from the flight measurements.
	for id: Vector2i in stream.skyline:
		var p := Cell.center(id)+Vector3(62,5,41)
		hero.reset_traversal()
		hero.global_position = p
		await ticks(5)
		var hit := hero.get_world_3d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters3D.create(p,p-Vector3.UP*10,1))
		check(stream.active.has(id) and not hit.is_empty() and absf(hit.position.y-.15)<.025,"block support "+str(id))
		var roof := expected_roof(id)
		var top := hero.get_world_3d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters3D.create(roof+Vector3.UP*2,roof-Vector3.UP,1))
		check(not top.is_empty() and absf(top.position.y-roof.y)<.03,"roof support "+str(id))
		# One isolated downhill approach to an independent target in every cell.
		hero.reset_traversal()
		hero.global_position = roof+Vector3.UP*13
		await ticks(3)
		hold_action("slam_dive")
		await ticks(2)
		end_action("slam_dive")
		for i in 34:
			if hero.motion.landing:
				break
			await ticks(1)
		check(hero.motion.landing and hero.is_on_floor() and hero.global_position.distance_to(roof)<.04,
			"roof dive contact "+str(id))
	# Establish an anchor on the high bridge, move the observer away until
	# the body has been freed, then exercise the real recovery policy.
	hero.reset_traversal()
	hero.global_position = Cell.EAST+Vector3.UP*.18
	await ticks(24)
	check(hero.is_on_floor() and hero.recovery.anchor.origin.distance_to(Cell.EAST)<.2,"gallery recovery anchor")
	hero.reset_traversal()
	hero.global_position = Vector3(0,15,0)
	await ticks(10)
	var counter: int = life.updates
	await ticks(20)
	check(stream.active.is_empty() and stream.pending.is_empty(),"release all outer cells")
	check(life.updates==counter and not life.visible,"dormant promenade")
	hero.global_position.y = -40
	await ticks(16)
	check(hero.is_on_floor() and hero.global_position.distance_to(Cell.EAST)<.12,"reload an evicted landing on recovery")
	hero.reset_traversal()
	hero.global_position = Vector3(-396,.24,-50.6)
	await ticks(200)
	check(life.yields>0,"vehicles slow for player on road")

func expected_roof(id: Vector2i) -> Vector3:
	if id.y==-1 and absi(id.x)==3:
		return Cell.WEST if id.x<0 else Cell.EAST
	var seed_id := posmod(id.x*41+id.y*23,113)
	if id.x<0:
		return Cell.center(id)+Vector3(-31,14.4+3.6*(seed_id%5),21 if seed_id%2 else -21)
	var h := 43.2 if seed_id%3==0 else 10.8+3.6*(6+posmod(seed_id+5,13))
	return Cell.center(id)+Vector3(33,h,0)

extends "res://tests/breakwater.gd"
## Run against both source checkouts with identical inputs and camera offsets.
var cam := Camera3D.new()
var tick := 0
var baseline := false
var visited := {}
var seen := {}
var rig: Skeleton3D
var displayed := {}
var drift := {}
var pins := {}

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
		baseline = baseline or arg=="--op05"
		capture = capture or arg=="--movie"
	viewport = get_viewport().get_viewport_rid()
	trace = FileAccess.open(output.path_join("direction.csv"),FileAccess.WRITE)
	trace.store_line("tick,segment,clip,foot,x,y,z,speed,view_dot")
	game = preload("res://core/breakwater.tscn").instantiate()
	add_child(game)
	hero = game.player
	rig = hero.imported_hero.skeleton
	rig.skeleton_updated.connect(func():
		for foot in ["Foot.L","Foot.R"]:
			displayed[foot] = rig.get_bone_global_pose(rig.find_bone(foot)).origin)
	for action in InputMap.get_actions():
		if not String(action).begins_with("ui_"):
			InputMap.action_erase_events(action)
	hero.set_process_unhandled_input(false)
	await frames(24)
	press("Explore")
	replaying = true
	await ticks(22)
	hero.reset_traversal()
	hero.global_transform = Transform3D(Basis.IDENTITY,Vector3(1,.06,12))
	add_child(cam)
	cam.current = true
	cam.fov = 42
	game.hud.hide()
	await ticks(24)
	await sample("ready",18)
	hold_action("move_left")
	await sample("left",42)
	end_action("move_left")
	hold_action("move_right")
	await sample("right",67)
	end_action("move_right")
	await sample("halt",33)
	hold_action("move_back")
	await sample("back",57)
	end_action("move_back")
	await sample("settle",25)
	await sample("pivot_l",29,.047)
	await sample("pivot_r",29,-.047)
	hold_action("move_forward")
	await sample("accelerate",31)
	hold_action("jump")
	await sample("jump",2)
	end_action("jump")
	await sample("return",72)
	end_action("move_forward")
	await sample("brake",33)
	check(hero.is_on_floor(),"settled on roadway")
	if not baseline:
		for state in ["side_l","side_r","backpedal","push","stop","pivot_l","pivot_r","reverse","roll_in"]:
			check(visited.has(state) and hero.imported_hero.clips.has(state),"played "+state)
		for segment in ["left","right","back"]:
			check(seen.get(segment,0)>12,"camera-relative movement "+segment)
			var contact: Array = drift.get(segment,[])
			check(contact.size()>=7 and contact.max()<18.,"bounded directional drift "+segment)
	for segment in drift:
		var values: Array = drift[segment]
		values.sort()
		print("DIRECTION ",segment," pairs=",values.size()," max_mm=",values.back()," median_mm=",values[values.size()/2])
	await finish()

func sample(segment: String, duration: int, turn := 0.) -> void:
	pins.clear()
	for i in duration:
		if turn!=0:
			hero.look(Vector2(turn,0))
		await ticks(1)
		var playing: String = hero.imported_hero.playback.get_current_node()
		visited[playing] = true
		var focus := hero.position+Vector3.UP*.98
		cam.global_position = focus+Vector3(1.16,.32,3.82)
		cam.look_at(focus)
		var alignment := rig.global_basis.z.dot(hero.global_basis.z)
		if alignment>.96 and hero.motion.horizontal_speed>6.5:
			seen[segment] = seen.get(segment,0)+1
		for foot in displayed:
			var ankle: Vector3 = rig.global_transform*displayed[foot]
			ankle.y -= hero.position.y+.09
			trace.store_line("%d,%s,%s,%s,%.6f,%.6f,%.6f,%.4f,%.4f"%[tick,segment,playing,foot,ankle.x,ankle.y,ankle.z,hero.motion.horizontal_speed,alignment])
			if absf(ankle.y)<.025 and hero.motion.horizontal_speed>6.5 and segment in ["left","right","back"]:
				var point := Vector2(ankle.x,ankle.z)
				if pins.has(foot):
					if not drift.has(segment):
						drift[segment] = []
					drift[segment].append(point.distance_to(pins[foot])*1000.)
				pins[foot] = point
			else:
				pins.erase(foot)
		if capture and tick%2==0:
			await RenderingServer.frame_post_draw
			var image := get_viewport().get_texture().get_image()
			image.resize(960,540,Image.INTERPOLATE_BILINEAR)
			if image.save_jpg(output.path_join("m%04d.jpg"%(tick/2)),.96)!=OK:
				check(false,"write motion sample")
		tick += 1

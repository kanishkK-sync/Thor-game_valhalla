extends "res://tests/breakwater.gd"
## Optional inspection camera. Keep this scene and script in tools in the scratch
## project alongside the tests folder. Never used in a timed run or a normal release.
var camera := Camera3D.new()
var sample := 0

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
	viewport = get_viewport().get_viewport_rid()
	trace = FileAccess.open(output.path_join("crossing.csv"),FileAccess.WRITE)
	trace.store_line("tick,x,y,z,mode,yields,responses")
	game = preload("res://core/breakwater.tscn").instantiate()
	add_child(game)
	hero = game.player
	hero.set_process_unhandled_input(false)
	for action in InputMap.get_actions():
		if not String(action).begins_with("ui_"):
			InputMap.action_erase_events(action)
	await frames(28)
	press("Explore")
	replaying = true
	await ticks(20)
	game.hud.hide()
	add_child(camera)
	camera.fov = 51
	var life: Node3D = game.arena.promenade
	if "--zebra" in OS.get_cmdline_user_args():
		# Film the actual reservation with the player outside both lanes.
		hero.reset_traversal()
		hero.global_transform = Transform3D(Basis.IDENTITY,Vector3(455,.24,-46.55))
		camera.global_position = Vector3(344.6,2.1,-54.8)
		camera.look_at(Vector3(336.7,1.,-49.7))
		camera.current = true
		await record(445)
		check(life.zebra_stops>0 and life.cross_distance>6.,"active crossing and yielding")
		await finish()
		return
	var at := Vector3(410,.06,-50.6)
	hero.reset_traversal()
	hero.global_transform = Transform3D(Basis.IDENTITY,at)
	# reset_traversal restores the player camera. Select the observer after
	# each reset and keep the full curb approach inside its field of view.
	camera.global_position = at+Vector3(5.1,3.25,-6.2)
	camera.look_at(at+Vector3(-2.2,.84,.95))
	camera.current = true
	await ticks(34)
	await record(210)
	check(life.yields>0 and life.speeds[5]<1.,"vehicle gives way")
	hold_action("move_back")
	await record(61)
	end_action("move_back")
	await record(45)
	check(life.speeds[5]>3.,"vehicle resumes travel")
	# Second shot follows a naturally approaching walker. The player is
	# placed on the footpath once, leaving route phase and steering alone.
	var found := false
	for pos: Vector3 in life.people:
		if pos.z< -42. and absf(pos.x)<33:
			var spot: Vector3 = life.position+pos+Vector3(3.4,.07,0)
			hero.reset_traversal()
			hero.global_transform = Transform3D(Basis(Vector3.UP,PI*.5),spot)
			camera.global_position = spot+Vector3(2.21,1.49,-4.37)
			camera.look_at(spot+Vector3(-.77,.95,0))
			camera.current = true
			var prior: int = life.responses
			await ticks(6)
			await record(224)
			check(life.responses>prior,"sidewalk reaction")
			found = true
			break
	check(found,"scheduled sidewalk shot")
	await finish()

func record(count: int) -> void:
	for i in count:
		await ticks(1)
		var p := hero.global_position
		var life: Node3D = game.arena.promenade
		trace.store_line("%d,%.3f,%.3f,%.3f,%s,%d,%d"%[sample,p.x,p.y,p.z,hero.imported_hero.current_state,life.yields,life.responses])
		if sample%2==0 and DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			if not camera.current:
				check(false,"inspection camera lost the shot")
				return
			var image := get_viewport().get_texture().get_image()
			image.resize(1280,720,Image.INTERPOLATE_BILINEAR)
			if image.save_jpg(output.path_join("f%04d.jpg"%(sample/2)),.94)!=OK:
				check(false,"record crossing")
				return
		sample += 1

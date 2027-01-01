extends "res://tests/breakwater.gd"
## Run with --fixed-fps 60. The two sole probes use the actual boot outsole profile.
var cam := Camera3D.new()
var frame_no := 0
var rig: Skeleton3D
var movie := false
var old := false
var displayed := {}
var contacts := {}
var last := {}
var worst_floor := 0.0

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
		movie = movie or arg=="--movie"
		old = old or arg=="--baseline"
	capture = DisplayServer.get_name()!="headless"
	viewport = get_viewport().get_viewport_rid()
	trace = FileAccess.open(output.path_join("sole.csv"),FileAccess.WRITE)
	if not trace:
		push_error("Create the output directory before running Central Quay")
		get_tree().quit(1)
		return
	trace.store_line("frame,site,state,speed,foot,heel_x,heel_y,heel_z,toe_x,toe_y,toe_z")
	game = preload("res://core/breakwater.tscn").instantiate()
	add_child(game)
	hero = game.player
	rig = hero.imported_hero.skeleton
	rig.skeleton_updated.connect(func():
		for side in ["L","R"]:
			var bone := rig.find_bone("Foot."+side)
			displayed[bone] = rig.get_bone_global_pose(bone))
	for a in InputMap.get_actions():
		if not String(a).begins_with("ui_"):
			InputMap.action_erase_events(a)
	hero.set_process_unhandled_input(false)
	await frames(10)
	if not old:
		check(game.title.root.get_viewport().gui_get_focus_owner().text=="Explore","initial keyboard focus")
		press("Settings")
		await frames(4)
		check(game.title.page==&"settings" and game.title.panel.get_global_rect().end.y<1081,"settings fit the canvas")
		press("Display and camera")
		await frames(4)
		check(game.title.page==&"display" and game.title.panel.get_global_rect().end.y<1081,"display page fits")
		press("Back")
		press("Back")
	press("Explore")
	replaying = true
	await ticks(25)
	if not old:
		# Independent samples in the first strip. Check visible tops against Jolt,
		# including a camera approach to the opposing maisonette wall.
		for top in [Vector3(20,22.32,-25.3),Vector3(30.1,26.08,-17.8),
				Vector3(23.2,40.08,23),Vector3(-29,36.6,17),
				Vector3(27.34,27.88,-21.4),Vector3(-32.45,34.2,21.3),
				Vector3(-10.11,3.081,10.7),Vector3(10.11,3.081,10.7)]:
			var query := PhysicsRayQueryParameters3D.create(top+Vector3.UP*3,top-Vector3.UP*2,1)
			var contact := hero.get_world_3d().direct_space_state.intersect_ray(query)
			check(not contact.is_empty() and absf(contact.position.y-top.y)<.04,"port roof collision "+str(top))
		var shelter_ray := PhysicsRayQueryParameters3D.create(Vector3(8,1.65,10.7),Vector3(12,1.65,10.7),1)
		var back := hero.get_world_3d().direct_space_state.intersect_ray(shelter_ray)
		check(not back.is_empty() and absf(back.position.x-10.798)<.015,"shelter glazing stops approach")
		var wall := hero.clear_camera_path(Vector3(25,1.8,-23))
		check(wall.x>11.5 and wall.x<13,"camera sphere stays outside east facade")
		var archive: Node = game.arena.get_node("Archive")
		check(archive.surfaces.has("Reeded glass") and archive.surfaces.has("Shell limestone"),"two archive finishes loaded")
		check(archive.find_child("Joinery",true,false).visibility_range_end==78,"joinery LOD")
		replaying = false
		var proxy := archive.find_child("Distant",true,false) as MeshInstance3D
		var facade := archive.find_child("Fabric",true,false) as MeshInstance3D
		check(proxy.visibility_range_begin==115 and proxy.mesh.get_surface_count()==1 and
			proxy.mesh.surface_get_format(0)&Mesh.ARRAY_FORMAT_COLOR!=0 and
			facade.get_node(facade.visibility_parent)==proxy,"single coloured facade proxy")
		game.pause()
		await frames(3)
		check(not game.hud.visible and game.pause_menu.root.visible,"pause hides telemetry")
		game.resume()
		replaying = true
		check(game.hud.visible,"HUD restored")
	add_child(cam)
	cam.current = true
	game.hud.hide()
	cam.fov = 52
	cam.global_position = Vector3(1,2.4,5)
	cam.look_at(Vector3(-13,3.6,-18))
	await frames(16)
	await photo("corner")
	cam.global_position = Vector3(-6,1.65,-17)
	cam.look_at(Vector3(-14,1.9,-22))
	await frames(16)
	await photo("lobby")
	for roof in [false,true]:
		var pos := Vector3(-26,28.8,-23) if roof else Vector3(-8,.15,17)
		hero.global_transform = Transform3D(Basis.IDENTITY,pos+Vector3.UP*.04)
		hero.velocity = Vector3.ZERO
		await ticks(30)
		var site := "roof" if roof else "street"
		check(hero.is_on_floor() and absf(hero.position.y-pos.y)<.04,site+" grounded")
		var dead := InputMap.action_get_deadzone("move_forward")
		hold_action("move_forward",lerpf(dead,1.0,1.6/7))
		await segment(site,85)
		hold_action("move_forward")
		await segment(site,36)
		hold_action("sprint")
		await segment(site,40)
		end_action("sprint")
		end_action("move_forward")
		await segment(site,28)
		await segment(site,26,true)
		hold_action("jump")
		await segment(site,2)
		end_action("jump")
		await segment(site,90)
		check(hero.is_on_floor(),site+" jump return")
	await launch(.55)
	await segment("launch",52)
	end_action("sprint")
	if not old:
		for site in ["street","roof"]:
			for gait in ["walk","run","sprint"]:
				var samples: Array = contacts.get(site+gait,[])
				samples.sort()
				var mid: float = (samples[samples.size()/2]+samples[(samples.size()-1)/2])*.5 if samples.size()>0 else INF
				print("SOLE ",site,gait," pairs=",samples.size()," median_mm_per_tick=",mid*1000)
				check(samples.size()>=6 and mid<(.07 if gait=="sprint" else .022),site+" "+gait+" support drift")
				if not samples.is_empty():
					var worst: float = samples.back()
					print("SOLE_MAX ",site,gait," mm=",worst*1000)
					check(samples.size()>=(100 if gait=="walk" else 10) and mid<.002 and worst<.02,site+" "+gait+" bounded contact")
		print("SOLE_DEPTH ",worst_floor)
		check(worst_floor>-.018,"no deep sole penetration in steady gait")
		await archive_checks()
	await finish()

func segment(site: String, count: int, turn := false) -> void:
	for i in count:
		if turn:
			hero.look(Vector2(.048,0))
		await ticks(1)
		var h := hero.global_position.y
		for suffix in ["L","R"]:
			var idx := rig.find_bone("Foot."+suffix)
			var rest := rig.get_bone_global_rest(idx)
			var displayed_pose: Transform3D = displayed.get(idx,rig.get_bone_global_pose(idx))
			var pose := rig.global_transform*displayed_pose*rest.affine_inverse()
			var heel := pose*(rest.origin+Vector3(0,-.09,.065))
			var toe := pose*(rest.origin+Vector3(0,-.09,-.21))
			var t := frame_no%307
			var gait := "walk" if t in range(18,85) else ("run" if t in range(104,121) else ("sprint" if t in range(136,161) else ""))
			if site!="launch" and gait!="":
				worst_floor = minf(worst_floor,minf(heel.y,toe.y)-h)
				var key := site+gait
				for probe: Vector3 in [heel,toe]:
					var marker: String = key+suffix+("heel" if probe==heel else "toe")
					if absf(probe.y-h)<.025:
						var xz := Vector2(probe.x,probe.z)
						if last.has(marker):
							if not contacts.has(key):
								contacts[key] = []
							contacts[key].append(xz.distance_to(last[marker]))
						last[marker] = xz
					else:
						last.erase(marker)
			trace.store_csv_line(PackedStringArray([str(frame_no),site,hero.imported_hero.current_state,
				str(hero.motion.horizontal_speed),suffix,str(heel.x),str(heel.y-h),str(heel.z),str(toe.x),str(toe.y-h),str(toe.z)]))
		var target := hero.global_position+Vector3.UP*.95
		cam.global_position = target+Vector3(3.15,.02,0)
		cam.look_at(target)
		if movie and capture and frame_no%2==0:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg(output.path_join("f%04d.jpg"%[frame_no/2]),.94)
		frame_no += 1

func archive_checks() -> void:
	var space := hero.get_world_3d().direct_space_state
	for sample in [[-11.0,-23.0,4.25],[-34,-33,32.26],[-26,-23,28.8]]:
		var at := Vector3(sample[0],40,sample[1])
		if at.x==-11:
			at.y = 10
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at,at-Vector3.UP*40,1))
		check(not hit.is_empty() and absf(hit.position.y-sample[2])<.08,"canopy, plant or roof support "+str(at))
	hero.reset_traversal()
	hero.global_transform = Transform3D(Basis(Vector3.UP,PI*.5),Vector3(-5,.08,-23))
	hero.view.follow()
	await ticks(25)
	hold_action("move_forward")
	await ticks(85)
	check(hero.position.x < -12.9 and hero.is_on_floor(),"curb ramp to recessed lobby")
	await ticks(50)
	end_action("move_forward")
	check(hero.position.x > -16.75 and hero.position.x < -15,"lobby door blocks capsule")
	var clipped := hero.clear_camera_path(Vector3(-20,1.5,-23))
	check(clipped.x > -16.72 and clipped.x < -15,"camera sphere stops before glazing")
	hold_action("move_back")
	await ticks(90)
	end_action("move_back")
	await ticks(25)
	check(hero.position.x > -8,"exit across curb")
	await launch(.91)
	await ticks(125)
	await fly_to(0)

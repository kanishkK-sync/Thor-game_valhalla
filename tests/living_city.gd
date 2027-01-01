extends "res://tests/breakwater.gd"
const Cell = preload("res://world/city_cell.gd")
var stream: Node3D
var life: Node3D

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
	viewport = get_viewport().get_viewport_rid()
	trace = FileAccess.open(output.path_join("living.csv"),FileAccess.WRITE)
	game = preload("res://core/breakwater.tscn").instantiate()
	add_child(game)
	hero = game.player
	stream = game.arena.districts
	life = game.arena.promenade
	hero.set_process_unhandled_input(false)
	await frames(12)
	press("Explore")
	replaying = true
	await ticks(20)
	graphics()
	primitive_bounds()
	await surfaces()
	for side in [-1,1]:
		await circuit(side)
		await borders(side)
	await finish()

func primitive_bounds() -> void:
	# Compare the worker's analytical boxes with the real mesh bounds,
	# including rotated details and curved silhouettes on both landmarks.
	for key in [Vector2i(-3,-1),Vector2i(3,-1),Vector2i(2,0)]:
		var kit := Cell.new()
		kit.build(key,true)
		var complete := true
		var count := 0
		for style in kit.buffers:
			var mesh: Mesh = game.arena.meshes[style]
			var box: AABB = kit.buffer_bounds[style]
			var source := mesh.get_aabb()
			for item in kit.groups[style]:
				var frame: Transform3D = item[0]
				complete = complete and box.encloses(frame*source)
				count += 1
		check(complete and count>100,"packed bounds cover primitives "+str(key))

func graphics() -> void:
	var prefs := Settings.values.duplicate(true)
	for i in [1,2]:
		Settings.values.shadows = i
		Settings.values.scale = i
		Settings.values.effects = i
		game.arena.apply_graphics()
		check(game.arena.sun.directional_shadow_max_distance==(43. if i==1 else 105.),"shadow range "+str(i))
		check(is_equal_approx(get_viewport().scaling_3d_scale,.75 if i==1 else .9),"render scale "+str(i))
		check(game.arena.environment.ssao_enabled==(i==2),"occlusion setting "+str(i))
	Settings.values.merge(prefs,true)
	game.arena.apply_graphics()
	for name in ["Cinema","Market","DryDock","Condenser"]:
		var mesh: Mesh = game.arena.meshes[name]
		check(mesh is ArrayMesh and mesh.get_surface_count()==1 and mesh.get_aabb().size.y>.8,"imported "+name)

func place(at: Vector3) -> void:
	hero.reset_traversal()
	hero.global_transform = Transform3D(Basis.IDENTITY,at)
	await ticks(22)

func surfaces() -> void:
	await place(Vector3(185,.08,12))
	hold_action("move_right")
	await ticks(44)
	end_action("move_right")
	await ticks(14)
	print("CURB ascent=",hero.global_position)
	check(hero.is_on_floor() and hero.position.x>188.2 and absf(hero.position.y-.15)<.025,"ascend 150 mm curb")
	hold_action("move_left")
	await ticks(45)
	end_action("move_left")
	await ticks(15)
	check(hero.is_on_floor() and hero.position.x<187.7 and absf(hero.position.y)<.025,"step down to lane")
	var ramp := StaticBody3D.new()
	var support := CollisionShape3D.new()
	support.shape = BoxShape3D.new()
	support.shape.size = Vector3(6,.3,6)
	ramp.add_child(support)
	add_child(ramp)
	ramp.rotation.z = .17
	ramp.position = Vector3(0,1,20)
	var contact := hero.imported_hero.skeleton.get_node("QuayContact")
	contact.split_support = 0.
	contact.tilted_support = 0.
	await place(Vector3(0,1.21,20))
	check(hero.is_on_floor() and contact.tilted_support>.009 and contact.split_support>.019,"ankles read distinct ramp heights")
	hold_action("move_right")
	await ticks(20)
	end_action("move_right")
	check(hero.is_on_floor() and hero.position.y>1.3,"climb ramp")
	ramp.queue_free()

func circuit(side: int) -> void:
	var hub := Vector3(396*side,0,0)
	await place(hub+Vector3(59,.24,-46.55))
	life.profiling = true
	var first: int = life.plaza_yields
	var before: int = life.walk_rays
	var offset: float = life.road.get_closest_offset(Vector3(46,0,-50.6))
	for i in life.CARS:
		life.cars[i] = fposmod(offset+i*life.road.get_baked_length()/life.CARS,life.road.get_baked_length())
	await ticks(175)
	var car: Vector3 = life.on_path(life.road,life.cars[0],0.).origin
	check(life.plaza_yields>first and car.x<55 and car.x>52 and life.speeds[0]<.5,"stop before occupied zebra crossing")
	check(life.peak_queries<=18 and life.walk_rays-before<=175*12,"query budget on occupied circuit")
	hero.global_position = hub+Vector3(46,.24,-45.)
	var previous: float = life.speeds[0]
	var smooth := true
	for i in 95:
		await ticks(1)
		smooth = smooth and life.speeds[0]-previous<.069
		previous = life.speeds[0]
	check(smooth and previous>4.,"bounded acceleration after crossing")
	# Block both sides. A walker must wait, try another lane, and resume
	# after the obstruction is removed.
	var gate := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(.7,2.,4.5)
	gate.add_child(shape)
	add_child(gate)
	gate.position = hub+Vector3(0,1,-43.)
	var walk_at: float = life.walk.get_closest_offset(Vector3(-3.2,0,-43.))
	for i in life.WALKERS:
		life.strides[i] = fposmod(walk_at+i*life.walk.get_baked_length()/life.WALKERS,life.walk.get_baked_length())
	var attempts: int = life.detours
	await ticks(285)
	check(life.people[0].x<-.6 and life.detours>attempts,"blocked walker waits and retries")
	gate.queue_free()
	await ticks(190)
	check(life.people[0].x>.8 and life.pace[0]>1.,"blocked walker recovers")
	check(life.peak_queries<=18,"obstacle query cap with retries")

func borders(side: int) -> void:
	var key := Vector2i(side*2,0)
	var home := Cell.center(key)
	var block: StaticBody3D = stream.active[key]
	check(not stream.skyline[key].visible and block.get_shape_owners().size()>20,"active body owns support shapes")
	if DisplayServer.get_name()!="headless":
		var found := 0
		for child in block.get_children():
			if child is MultiMeshInstance3D and child.multimesh.mesh is ArrayMesh:
				var bounds: AABB = child.multimesh.get_aabb()
				check(bounds.size.length()>1. and bounds.get_center().distance_to(home)<125.,"local shop bounds")
				found += 1
		check(found>=3,"district bay groups submitted")
	var q := PhysicsRayQueryParameters3D.create(home+Vector3(0,1,43),home+Vector3(0,-1,43),1)
	check(not hero.get_world_3d().direct_space_state.intersect_ray(q).is_empty(),"pedestrian deck solid")
	# Resident at 143 m from edge, evict at 169 m, reload below 128 m.
	for distance in [143.,169.,143.,111.]:
		hero.global_position = home+Vector3(0,26,54+distance)
		await ticks(18)
		var expected: bool = distance==111. or (distance==143. and is_instance_valid(block))
		check(stream.active.has(key)==expected and stream.skyline[key].visible!=expected,"exclusive LOD at "+str(distance))
	var updates: int = life.updates
	var skipped: int = stream.skipped_scans
	await ticks(15)
	check(stream.skipped_scans>skipped,"stable residency reuses distance checks")
	check(life.hub==0 and updates==life.updates and not life.visible,"no sleeping agent work")
	check(stream.active.size()<=16 and stream.pending.size()<=2,"bounded publication queue")

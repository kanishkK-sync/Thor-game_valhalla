extends "res://tests/breakwater.gd"
## Independent actor, streaming and safety checks, outside the timed routes.
const Cell = preload("res://world/city_cell.gd")

func barrier(at: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	add_child(body)
	body.global_position = at+Vector3.UP*.9
	return body

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
	viewport = get_viewport().get_viewport_rid()
	trace = FileAccess.open(output.path_join("unbound.csv"),FileAccess.WRITE)
	game = preload("res://core/breakwater.tscn").instantiate()
	add_child(game)
	hero = game.player
	await frames(12)
	press("Explore")
	replaying = true
	await ticks(20)
	for actions in [["move_left"],["move_back"],["move_right","move_back"],["move_right"]]:
		hero.reset_traversal()
		hero.global_transform = Transform3D(Basis.IDENTITY,Vector3(0,.06,21))
		await ticks(12)
		for action in actions:
			hold_action(action)
		await ticks(27)
		var travel := hero.motion.actual_velocity.normalized()
		check(transport_aligned(travel),"face travel "+str(actions))
		check(absf(hero.rotation.y)<.001,"camera frame independent "+str(actions))
		for action in actions:
			end_action(action)
		await ticks(32)
		check(absf(hero.imported_hero.rotation.y)<.01,"return to neutral")
	hero.global_position = Vector3(0,15,21)
	await ticks(4)
	hold_action("slam_dive")
	await ticks(2)
	end_action("slam_dive")
	for tick in 30:
		await ticks(1)
		if hero.motion.landing:
			break
	check(hero.motion.landing and hero.weight.pelvis>=0,"Kestrel landing impulse")
	var first: float = hero.weight.compression
	hold_action("move_forward")
	await ticks(4)
	check(hero.weight.compression>first and hero.imported_hero.current_state==&"impact","absorb moving impact")
	await ticks(25)
	check(hero.weight.compression<.001 and hero.imported_hero.current_state==&"run","recover stride")
	end_action("move_forward")
	for side in [-1,1]:
		await interact(side)
	hero.reset_traversal()
	hero.global_position = Vector3(0,1,19)
	await ticks(20)
	var count: int = game.arena.promenade.updates
	await ticks(10)
	check(count==game.arena.promenade.updates and not game.arena.promenade.visible,"agents sleep off circuit")
	check(game.arena.districts.active.is_empty() and game.arena.districts.pending.is_empty(),"drain cell queues")
	for col in [-3,-2,-1,1,2,3]:
		for row in range(Cell.FIRST,Cell.LAST+1):
			var near := Cell.new()
			var far := Cell.new()
			near.build(Vector2i(col,row),true)
			far.build(Vector2i(col,row),false)
			check(near.groups.wall==far.groups.wall,"matched wall volumes "+str(Vector2i(col,row)))
	await finish()

func transport_aligned(travel: Vector3) -> bool:
	return travel.dot(-hero.imported_hero.global_basis.z.normalized())>.97

func interact(side: int) -> void:
	var life: Node3D = game.arena.promenade
	var center := Vector3(396*side,0,0)
	hero.reset_traversal()
	hero.global_position = center+Vector3(0,.24,-46)
	await ticks(16)
	check(life.hub==side,"enter circuit")
	# Place static obstacles on long straight segments, independent of frame timing.
	var road := center+Vector3(0,0,-50.6)
	var sidewalk := center+Vector3(0,.15,-43)
	var cone := barrier(road,Vector3(1.5,1.8,2.4))
	var fence := barrier(sidewalk,Vector3(.7,1.8,.7))
	# Move the entire circuit together, preserving the vehicle order.
	var front: float = life.road.get_closest_offset(road-center-Vector3.RIGHT*12)
	var walker: float = life.walk.get_closest_offset(sidewalk-center-Vector3.RIGHT*3.5)
	for i in life.CARS:
		life.cars[i] = fposmod(front+(i-4)*life.road.get_baked_length()/life.CARS,life.road.get_baked_length())
	for i in life.WALKERS:
		life.strides[i] = fposmod(walker+(i-8)*life.walk.get_baked_length()/life.WALKERS,life.walk.get_baked_length())
	var events: int = life.avoided
	var closest := INF
	for i in 192:
		await ticks(1)
		closest = minf(closest,(center+life.people[8]).distance_to(sidewalk))
	var car_at: Vector3 = center+life.on_path(life.road,life.cars[4],0.).origin
	check(car_at.x<road.x-3. and car_at.x>road.x-4.5 and life.speeds[4]<.3,"brake at solid obstacle")
	check(life.avoided>events and closest>.68 and life.people[8].x>0.,"walk around obstruction")
	cone.queue_free()
	fence.queue_free()
	var reactions: int = life.responses
	var yields: int = life.yields
	hero.global_position = center+life.people[8]+Vector3(2,.08,0)
	await ticks(38)
	check(life.responses>reactions,"pedestrian responds to player")
	hero.global_position = road+Vector3(8,.09,0)
	await ticks(140)
	var stopped: Vector3 = center+life.on_path(life.road,life.cars[4],0.).origin
	check(life.yields>yields and stopped.x>road.x and stopped.x<hero.global_position.x-3. and life.speeds[4]<.5,"traffic yields to player")
	hero.global_position = center+Vector3(0,.24,-46)
	await ticks(100)
	check(life.speeds[4]>4.,"traffic restarts")
	for i in life.CARS:
		check(fposmod(life.cars[(i+1)%life.CARS]-life.cars[i],life.road.get_baked_length())>=5.69,"queue spacing")

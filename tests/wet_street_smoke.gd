extends Node
## Reproducible ground-level action still and landing check outside the regression suites.
func _ready() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame

func run() -> void:
	var arena := preload("res://world/coastal_arena.tscn").instantiate()
	add_child(arena)
	await frames(45)
	var player: PlayerController = arena.get_node("Player")
	var car: DestructibleProp = get_tree().get_first_node_in_group("destructible_props")
	car.global_position = Vector3(5,6,10)
	car.sleeping = false
	car.linear_velocity = Vector3.DOWN*10
	await frames(50)
	var landed := false
	for mark in get_tree().get_nodes_in_group("scorch_marks"):
		if mark.global_position.distance_to(Vector3(5,0,10)) < 4:
			landed = true
	print("Vehicle landing decal = ",landed)
	player.global_position = Vector3(0,8,8)
	player.rotation.y = PI
	player.diving = true
	var units := get_tree().get_nodes_in_group("invaders")
	for i in 3:
		units[i].global_position = Vector3(2.8-i*2.9,1.25,11+i*0.6)
		units[i].shielded = false
		if units[i].shield:
			units[i].shield.hide()
	var shot := Camera3D.new()
	arena.add_child(shot)
	shot.fov = 53
	shot.global_position = Vector3(-3.0,0.94,12.5)
	shot.look_at(Vector3(0,1.3,8.5))
	shot.make_current()
	arena.get_node("HUD").hide()
	await frames(24)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://tmp/wet-street.png")
	arena.get_node("AudioDirector").stop_audio()
	await get_tree().create_timer(0.2,true,false,true).timeout
	get_tree().quit(0 if landed else 1)

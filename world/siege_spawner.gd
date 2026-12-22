class_name SiegeSpawner
extends Node3D
## Bounded escalating waves with a single reset path for enemies and effects.
var wave: int = 0
var delay: float = 0.0
var last_count: int = -1
var final_wave: int = 0
var cleared := false
var spawn_points: Array[Vector3] = [
	Vector3(-6,1.2,-12), Vector3(5,1.2,-14), Vector3(-10,3,-5),
	Vector3(10,4.2,-7), Vector3(-9,11.2,12), Vector3(5,3,12),
	Vector3(-20,1.2,0), Vector3(22,3,3), Vector3(0,1.2,-28),
	Vector3(-20,3,-25), Vector3(25,1.2,-15), Vector3(0,3,22)]

func _ready() -> void:
	call_deferred("reset_waves")

func reset_waves() -> void:
	var player := get_tree().get_first_node_in_group("player") as PlayerController
	get_tree().call_group("showcase_reset","reset_showcase")
	if player:
		player.reset_for_mission()
	Engine.time_scale = 1.0
	for prop in get_tree().get_nodes_in_group("destructible_props"):
		prop.reset_prop()
	for group in ["invaders", "debris", "plasma", "transient_vfx", "scorch_marks"]:
		for node in get_tree().get_nodes_in_group(group):
			node.remove_from_group(group)
			node.queue_free()
	wave = 0
	start_wave()

func start_wave() -> void:
	cleared = false
	delay = 0
	wave += 1
	var count := mini(4 + wave * 2, 12)
	for i in range(count):
		var unit := AlienSquadAI.new()
		unit.drone = i % 3 == 2
		unit.role = &"INTERCEPTOR" if unit.drone else &"TROOPER"
		if wave % 3 == 0 and i == count-1:
			unit.role = &"WALKER"
			unit.drone = false
		unit.position = spawn_points[i]
		if unit.role == &"WALKER":
			unit.position = Vector3(0,3.2,32)
		get_parent().add_child(unit)
	last_count = count
	EventBus.wave_changed.emit(wave, count)

func _physics_process(delta: float) -> void:
	if final_wave == 0 and Input.is_action_just_pressed("reset_targets"):
		reset_waves()
	var count := get_tree().get_nodes_in_group("invaders").size()
	if count != last_count:
		last_count = count
		EventBus.wave_changed.emit(wave, count)
	if count == 0:
		if not cleared:
			cleared = true
			EventBus.wave_cleared.emit(wave)
		if final_wave > 0 and wave >= final_wave:
			return
		delay += delta
		if delay >= 5.0:
			start_wave()

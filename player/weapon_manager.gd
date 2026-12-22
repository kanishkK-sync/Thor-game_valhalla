class_name WeaponManager
extends Node3D
## Routes weapon input, owns energy, and coordinates recall and catch feedback.
var player: PlayerController
var storm: StormManager
var mode: StringName = &"HAMMER"
var hammer: MjolnirProjectile
var axe: StormbreakerAxe
var held_hammer: Node3D
var aiming: bool = false
var throw_charge: float = 0.0
var hit_stop_until: int = 0

func setup(owner_player: PlayerController) -> void:
	player = owner_player
	storm = StormManager.new()
	add_child(storm)
	held_hammer = MjolnirProjectile.create_visual()
	if held_hammer.scene_file_path == AssetLibrary.paths.get("custom_mjolnir","-"):
		held_hammer.rotation_degrees = Vector3(-24,0,-24)
	player.hand.add_child(held_hammer)
	axe = StormbreakerAxe.new()
	player.hand.add_child(axe)
	axe.setup(self)
	axe.visible = false
	EventBus.weapon_mode_swapped.emit(mode)

func holding_hammer() -> bool:
	return mode == &"HAMMER" and not is_instance_valid(hammer)

func _process(_delta: float) -> void:
	if hit_stop_until > 0 and Time.get_ticks_msec() >= hit_stop_until:
		Engine.time_scale = 1.0
		hit_stop_until = 0

func _exit_tree() -> void:
	if hit_stop_until > 0:
		Engine.time_scale = 1.0

func clear_hit_stop() -> void:
	hit_stop_until = 0
	Engine.time_scale = 1.0

func reset_loadout() -> void:
	clear_hit_stop()
	if is_instance_valid(hammer):
		hammer.queue_free()
		hammer = null
	mode = &"HAMMER"
	held_hammer.show()
	axe.hide()
	axe.cancel_attack()
	aiming = false
	throw_charge = 0.0
	storm.reset_weather()
	EventBus.weapon_mode_swapped.emit(mode)

func _physics_process(delta: float) -> void:
	if player == null:
		return
	var active := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or DisplayServer.get_name() == "headless"
	if active and Input.is_action_just_pressed("swap_weapon"):
		mode = &"AXE" if mode == &"HAMMER" else &"HAMMER"
		axe.cancel_attack()
		throw_charge = 0.0
		if mode == &"AXE" and is_instance_valid(hammer):
			hammer.recall()
		EventBus.weapon_mode_swapped.emit(mode)
	held_hammer.visible = holding_hammer()
	axe.visible = mode == &"AXE"
	aiming = active and mode == &"HAMMER" and Input.is_action_pressed("secondary_action")
	if aiming and holding_hammer():
		throw_charge = minf(throw_charge + delta, 1.5)
	if active and Input.is_action_just_pressed("primary_action"):
		if mode == &"HAMMER":
			if is_instance_valid(hammer):
				hammer.recall()
			else:
				hammer = MjolnirProjectile.new()
				player.get_parent().add_child(hammer)
				hammer.launch(self, player.hand.global_position, hammer_target(), throw_charge / 1.5)
				throw_charge = 0.0
				held_hammer.visible = false
		else:
			axe.cleave()
	if not aiming:
		throw_charge = 0.0
	axe.tick(delta, active and mode == &"AXE" and Input.is_action_pressed("secondary_action"))

func aim_target() -> Vector3:
	var start := player.camera.global_position
	var end := start + player.aim_direction() * 100.0
	var query := PhysicsRayQueryParameters3D.create(start, end, 5, [player.get_rid()])
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	return hit.position if not hit.is_empty() else end

func caught_hammer() -> void:
	hammer = null
	player.shake = 0.16
	player.punch(Vector3(-0.6,0.35,-0.2),1.4)
	if player.weight:
		player.weight.strike(-1,true)
	CombatEffects.impact_flash(player.get_parent(),player.hand.global_position)
	EventBus.hammer_caught.emit()
	CombatEffects.impact_debris(player.get_parent(),player.hand.global_position)
	for i in range(8):
		CombatEffects.spark(player.get_parent(),player.hand.global_position+Vector3(cos(i*TAU/8),sin(i*TAU/8),0)*0.25,0.4)
	freeze_frame(40)

func freeze_frame(milliseconds: int = 40) -> void:
	if player.ultimate.active:
		return
	Engine.time_scale = 0.05
	hit_stop_until = maxi(hit_stop_until,Time.get_ticks_msec() + milliseconds)

func hammer_target() -> Vector3:
	var result := aim_target()
	var best_score: float = cos(deg_to_rad(18.0))
	for target in get_tree().get_nodes_in_group("invaders"):
		var offset: Vector3 = target.global_position - player.camera.global_position
		var distance := offset.length()
		if distance > 60.0 or distance < 1.0:
			continue
		var score := player.aim_direction().dot(offset.normalized())
		if score <= best_score:
			continue
		var query := PhysicsRayQueryParameters3D.create(player.hand.global_position,target.global_position,5,[player.get_rid()])
		var obstruction := player.get_world_3d().direct_space_state.intersect_ray(query)
		if not obstruction.is_empty() and obstruction.collider != target:
			continue
		best_score = score
		result = target.global_position + (target.linear_velocity * distance / 68.0).limit_length(8.0)
	return result

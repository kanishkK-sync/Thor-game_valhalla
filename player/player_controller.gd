class_name PlayerController
extends CharacterBody3D
## Camera-relative traversal with double jump, hover, hammer flight, and dive.
@export var hero_asset: String = "hero"
var pivot: Node3D
var camera: Camera3D
var hand: Node3D
var weapons: WeaponManager
var jumps: int = 0
var ultimate := preload("res://player/bifrost_ultimate.gd").new()
var flying: bool = false
var diving: bool = false
var shake: float = 0.0
var spawn_point := Vector3(0, 2, 0)
var look_sensitivity: float = 0.0025
var damage_enabled := false
const MAX_HEALTH := 100.0
var health := MAX_HEALTH
var flight_trail: GPUParticles3D
var hero: HeroRig
var camera_lag := Vector3.ZERO
var camera_sweep := SphereShape3D.new()
var camera_query := PhysicsShapeQueryParameters3D.new()
var recoil := Vector3.ZERO
var recoil_velocity := Vector3.ZERO
var camera_clock: float = 0.0
var combat_lunge := Vector3.ZERO
var bank: float = 0.0
var previous_yaw: float = 0.0
const BodyWeight = preload("res://player/body_weight.gd")
var weight: BodyWeight
var imported_hero: AssetActor
var last_attack_elapsed: float = 1.0
var was_attacking: bool = false
const FLIGHT_SPEED: float = 48.0

func _ready() -> void:
	add_to_group("player")
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)
	hero = $Hero
	pivot = Node3D.new()
	pivot.position.y = 1.5
	add_child(pivot)
	camera_sweep.radius = 0.25
	camera_query.shape = camera_sweep
	camera_query.collision_mask = 1
	camera_query.margin = 0.05
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 75
	camera.near = 0.075
	pivot.add_child(camera)
	camera.position = Vector3(0.65,0.0,4.5)
	hand = hero.weapon_socket
	imported_hero = AssetLibrary.instantiate(hero_asset,$ImportedVisuals)
	if imported_hero:
		hero.visible = false
		if imported_hero.skeleton:
			weight = BodyWeight.new()
			imported_hero.skeleton.add_child(weight)
		if imported_hero.socket:
			hand = imported_hero.socket
		else:
			hand = Node3D.new()
			imported_hero.add_child(hand)
			hand.position = Vector3(0.5,1.0,-0.1)
		if imported_hero.back_socket:
			hero.attach_cape(imported_hero.back_socket)
	var shield := AssetLibrary.equipment("sakaaran_shield")
	if shield:
		var mount: Node3D
		if imported_hero and imported_hero.skeleton:
			mount = imported_hero.bone_mount(["lefthand","handl","wristl"],"ShieldSocket",Vector3.ZERO)
		if not mount:
			mount = imported_hero if imported_hero else hero.elbows[0]
			shield.position = Vector3(-0.56,1.0,0) if imported_hero else Vector3(0,-0.33,0)
		mount.add_child(shield)
	weapons = $WeaponManager
	weapons.setup(self)
	add_child(ultimate)
	flight_trail = CombatEffects.trail(hand, 32)
	flight_trail.emitting = false
	var weapon_light := OmniLight3D.new()
	weapon_light.light_color = Color(0.1, 0.65, 1.0)
	weapon_light.light_energy = 0.7
	weapon_light.omni_range = 5
	weapon_light.shadow_enabled = false
	hand.add_child(weapon_light)
	var sky_fill := OmniLight3D.new()
	sky_fill.position = Vector3(0,2.4,1.5)
	sky_fill.light_color = Color(0.65,0.76,0.88)
	sky_fill.light_energy = 4.0
	sky_fill.omni_range = 6
	sky_fill.light_cull_mask = 2
	add_child(sky_fill)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sensitivity: float = look_sensitivity * Settings.values.sensitivity
		var vertical := -1.0 if Settings.values.invert_y else 1.0
		rotate_y(-event.screen_relative.x * sensitivity)
		pivot.rotation.x = clampf(pivot.rotation.x - event.screen_relative.y * sensitivity * vertical, -1.25, 1.25)

func take_damage(amount: float) -> void:
	if not damage_enabled or health <= 0.0 or amount <= 0.0:
		return
	health = maxf(0.0,health-amount)
	EventBus.hero_health_changed.emit(health)

func reset_for_mission() -> void:
	reset_traversal()
	weapons.reset_loadout()
	health = MAX_HEALTH
	EventBus.hero_health_changed.emit(health)
	if imported_hero:
		imported_hero.action_remaining = 0
		imported_hero.set_motion(&"idle")

func reset_traversal() -> void:
	ultimate.cancel()
	global_position = spawn_point
	rotation = Vector3.ZERO
	pivot.rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	combat_lunge = Vector3.ZERO
	camera_lag = Vector3.ZERO
	camera.rotation = Vector3.ZERO
	camera.position = Vector3(0.65,0.0,4.5)
	camera.fov = 75
	recoil = Vector3.ZERO
	recoil_velocity = Vector3.ZERO
	bank = 0.0
	shake = 0.0
	previous_yaw = 0.0
	flying = false
	diving = false
	jumps = 0
	flight_trail.emitting = false
	flight_trail.restart()
	flight_trail.emitting = false
	was_attacking = false
	last_attack_elapsed = 1.0

func clear_camera_path(destination: Vector3) -> Vector3:
	# The sphere starts inside the hero capsule, whose layer is excluded.
	var origin := global_position + Vector3.UP * 0.92
	camera_query.transform.origin = origin
	camera_query.motion = destination - origin
	var allowed := get_world_3d().direct_space_state.cast_motion(camera_query)
	return origin.lerp(destination,allowed[0])

func aim_direction() -> Vector3:
	return -camera.global_basis.z

func _physics_process(delta: float) -> void:
	var active := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or DisplayServer.get_name() == "headless"
	if active and Input.is_action_just_pressed("bifrost"):
		ultimate.activate()
	var grounded := is_on_floor()
	if grounded:
		jumps = 0
		flying = false
	if active and Input.is_action_just_pressed("jump") and jumps < 2 and not diving:
		velocity.y = 9.5
		jumps += 1
	if active and not grounded and not diving and Input.is_action_pressed("sprint") and weapons.holding_hammer():
		flying = true
	if not weapons.holding_hammer():
		flying = false
	if active and not grounded and Input.is_action_just_pressed("slam_dive"):
		diving = true
		flying = false
	if diving:
		velocity = Vector3(0, -55, 0)
	elif flying and active and Input.is_action_pressed("sprint"):
		velocity = velocity.lerp(aim_direction() * FLIGHT_SPEED, 1.0 - exp(-3.5 * delta))
	else:
		flying = false
		var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if active else Vector2.ZERO
		var direction := global_basis * Vector3(input.x, 0, input.y)
		var speed := 11.0 if active and Input.is_action_pressed("sprint") else 7.0
		velocity.x = move_toward(velocity.x, direction.x * speed, 35.0 * delta)
		velocity.z = move_toward(velocity.z, direction.z * speed, 35.0 * delta)
		velocity.y -= 24.0 * delta
		if active and Input.is_action_pressed("jump") and velocity.y < 0 and not grounded:
			velocity.y = maxf(velocity.y, -1.5)
	var fall_speed := -velocity.y
	if not flying and not diving:
		velocity += combat_lunge
		move_and_slide()
		velocity -= combat_lunge
	else:
		move_and_slide()
	combat_lunge = combat_lunge.move_toward(Vector3.ZERO,delta*35)
	var turn_rate := angle_difference(previous_yaw,rotation.y)/maxf(delta,0.001)
	previous_yaw = rotation.y
	var ground_speed := Vector2(get_real_velocity().x,get_real_velocity().z).length()
	if weight:
		if not grounded and is_on_floor():
			weight.compression = smoothstep(9.0,32.0,fall_speed)
		var eye := global_position+Vector3.UP*1.6
		var look := Vector3.ZERO
		if is_instance_valid(weapons.hammer):
			look = weapons.hammer.global_position-eye
		else:
			var nearest := 60.0
			for unit in get_tree().get_nodes_in_group("invaders"):
				var offset: Vector3 = unit.global_position-eye
				if offset.length() < nearest and offset.normalized().dot(aim_direction()) > cos(deg_to_rad(18)):
					var ray := PhysicsRayQueryParameters3D.create(eye,unit.global_position,1,[get_rid()])
					if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
						nearest = offset.length()
						look = offset
		weight.actor_basis = global_basis.orthonormalized()
		weight.track(delta,weight.actor_basis.inverse()*look.normalized())
		weight.update_weight(delta,ground_speed,turn_rate,is_on_floor())
	bank = lerpf(bank,clampf(turn_rate*-0.18,-0.5,0.5) if flying else 0.0,1-exp(-delta*5))
	hero.rotation.z = bank
	if imported_hero:
		imported_hero.rotation.z = bank
		var attacking := weapons.axe.attacking
		if (attacking and (not was_attacking or weapons.axe.elapsed < last_attack_elapsed)) or (active and weapons.mode == &"HAMMER" and Input.is_action_just_pressed("primary_action")):
			imported_hero.play_action(&"attack",0.42)
			if weight:
				weight.strike(-1.0 if attacking and weapons.axe.combo%2 == 0 else 1.0)
		imported_hero.match_stride(ground_speed,3.0,8.5)
		was_attacking = attacking
		last_attack_elapsed = weapons.axe.elapsed
		imported_hero.set_motion(&"flight" if flying else (&"hover" if not is_on_floor() else (&"run" if velocity.length()>8 else (&"walk" if velocity.length()>0.5 else &"idle"))))
	flight_trail.emitting = flying
	if diving and is_on_floor():
		diving = false
		CombatEffects.blast(self, global_position, 12.0, 2400.0)
		CombatEffects.shockwave(get_parent(), global_position)
		for i in range(12):
			CombatEffects.spark(get_parent(), global_position + Vector3(cos(i * TAU / 12.0), 0.3, sin(i * TAU / 12.0)) * 3, 3)
		EventBus.heavy_impact_landed.emit(global_position, 1.0)
		weapons.storm.add_charge(0.2)
		shake = 0.35
		punch(Vector3(-1,0,0.15),2.8)
	if global_position.y < -18.0 or maxf(absf(global_position.x),absf(global_position.z)) > 244.0:
		reset_traversal()
		weapons.clear_hit_stop()
	hero.turn = clampf(turn_rate,-4,4)
	hero.animate(delta, velocity, not is_on_floor(), flying, pivot.rotation.x, weapons.axe.attacking, weapons.storm.charge)
	update_camera(delta)

func hit_recoil(point: Vector3, strength: float) -> void:
	var local := global_basis.inverse()*(point-global_position).normalized()
	punch(Vector3(-0.65-local.y*0.25,local.x*0.52,-local.x*0.36),strength)
	shake = maxf(shake,0.11*strength)

func punch(direction: Vector3, strength: float) -> void:
	recoil_velocity = (recoil_velocity + direction * strength).limit_length(3.4)

func update_camera(delta: float) -> void:
	camera_clock += delta
	var local_velocity := global_basis.inverse() * velocity
	var desired_lag := (-local_velocity * 0.018).limit_length(0.5)
	camera_lag = camera_lag.lerp(desired_lag, 1.0-exp(-delta*6.0))
	recoil_velocity += (-recoil*110.0-recoil_velocity*20.0)*delta
	recoil += recoil_velocity*delta
	camera.rotation = recoil + Vector3(sin(camera_clock*1.7)*0.0015, sin(camera_clock*1.1)*0.001, bank*0.28)
	var target_fov := lerpf(75.0,92.0,clampf(velocity.length()/FLIGHT_SPEED,0,1)) if flying else (65.0 if weapons.aiming else 75.0)
	camera.fov = lerpf(camera.fov,target_fov,1.0-exp(-delta*5.0))
	shake = move_toward(shake,0.0,delta)
	var offset := Vector3(0.65 + sin(camera_clock*47)*shake*0.12,sin(camera_clock*59)*shake*0.1,4.5)
	camera.global_position = clear_camera_path(pivot.to_global(offset + camera_lag))

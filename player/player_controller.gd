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
enum Mode { GROUNDED, AIRBORNE, HOVER, FLIGHT, DIVE, LANDING, RECOVERY }
var mode_names := Mode.keys()
var mode := Mode.AIRBORNE
var recovery := preload("res://player/recovery_policy.gd").new()
var controls := preload("res://player/control_input.gd").new()
var motion := preload("res://player/motion_frame.gd").new()
var view := preload("res://player/camera_authority.gd").new()
var clock := preload("res://core/session_clock.gd").new()
# Compatibility accessors for existing arena fixtures that inject an airborne pose.
var flying: bool:
	get: return mode == Mode.FLIGHT
	set(value):
		if value:
			mode = Mode.FLIGHT
		elif flying:
			mode = Mode.AIRBORNE
var diving: bool:
	get: return mode == Mode.DIVE
	set(value):
		if value:
			mode = Mode.DIVE
		elif diving:
			mode = Mode.AIRBORNE
var shake: float = 0.0
var spawn_point := Vector3(0, 2, 0)
var look_sensitivity: float = 0.0025
var damage_enabled := false
const MAX_HEALTH := 100.0
var health := MAX_HEALTH
var flight_trail: GPUParticles3D
var dive_sparks: GPUParticles3D
var hero: HeroRig
var camera_lag := Vector3.ZERO
var camera_sweep := SphereShape3D.new()
var camera_query := PhysicsShapeQueryParameters3D.new()
var recoil := Vector3.ZERO
var recoil_velocity := Vector3.ZERO
var suit_boom := 3.18
var suit_lead := 0.0
var bank_follow := 0.0
var touchdown := 0.0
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
	camera.fov = 75
	camera.near = 0.075
	pivot.add_child(camera)
	view.chase = camera
	view.follow()
	camera.position = Vector3(0.65,0.0,4.5)
	hand = hero.weapon_socket
	imported_hero = AssetLibrary.instantiate(hero_asset,$ImportedVisuals)
	var issue := AssetLibrary.hero_diagnostic(hero_asset, imported_hero)
	if not issue.is_empty():
		push_warning(issue)
	if imported_hero:
		hero.visible = false
		if imported_hero.skeleton:
			weight = BodyWeight.new()
			imported_hero.skeleton.add_child(weight)
			if hero_asset == "kestrel":
				var contact := preload("res://player/quay_contact.gd").new()
				floor_snap_length = .215
				contact.name = "QuayContact"
				contact.body = self
				imported_hero.skeleton.add_child(contact)
		if imported_hero.socket:
			hand = imported_hero.socket
		else:
			hand = Node3D.new()
			imported_hero.add_child(hand)
			hand.position = Vector3(0.5,1.0,-0.1)
		if imported_hero.back_socket and hero_asset != "kestrel":
			hero.attach_cape(imported_hero.back_socket)
	var shield := AssetLibrary.equipment("sakaaran_shield") if hero_asset != "kestrel" else null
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
	dive_sparks = CombatEffects.dive_ring(self)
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

func _exit_tree() -> void:
	clock.recover()

func _process(_delta: float) -> void:
	clock.tick()

func _unhandled_input(event: InputEvent) -> void:
	look(controls.look(event, look_sensitivity))

func look(change: Vector2) -> void:
	if change != Vector2.ZERO and change.is_finite():
		rotate_y(change.x)
		pivot.rotation.x = clampf(pivot.rotation.x + change.y, -1.25, 1.25)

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
		if hero_asset == "kestrel":
			imported_hero.rotation.y = 0
			imported_hero.reset_heading()
		imported_hero.action_remaining = 0
		imported_hero.set_motion(&"idle")

func reset_traversal() -> void:
	ultimate.cancel()
	clock.recover()
	if view.mode != view.Mode.TITLE:
		view.follow()
	global_transform = recovery.anchor if recovery.exploration else Transform3D(Basis.IDENTITY, spawn_point)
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
	suit_lead = 0.
	bank_follow = 0.
	touchdown = 0.
	suit_boom = 3.18
	shake = 0.0
	previous_yaw = rotation.y
	mode = Mode.RECOVERY
	motion.jump = false
	motion.takeoff = false
	motion.landing = false
	motion.impact_speed = 0.0
	motion.attack_interrupt = true
	motion.ability_interrupt = true
	motion.update(self, &"RECOVERY", 0.0)
	if imported_hero:
		imported_hero.apply_motion(motion)
	jumps = 0
	flight_trail.emitting = false
	dive_sparks.global_position = Vector3(0, -300, 0)
	dive_sparks.emitting = false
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

func next_mode(grounded: bool) -> Mode:
	if grounded:
		return Mode.AIRBORNE if motion.jump else Mode.GROUNDED
	if recovery.exploration and diving and controls.jump and not controls.dive:
		return Mode.FLIGHT if controls.fly else Mode.HOVER
	if hero_asset == "kestrel" and flying and not controls.fly and controls.hover and not controls.dive:
		return Mode.HOVER
	if diving or controls.dive:
		return Mode.DIVE
	if controls.fly and (hero_asset == "kestrel" or weapons.holding_hammer()):
		return Mode.FLIGHT
	if controls.hover and velocity.y <= 0 and not motion.jump:
		return Mode.HOVER
	return Mode.AIRBORNE

# A raised trial sweep only follows a wall hit. Check overhead clearance
# and a walkable landing before lifting the capsule over a low curb.
func try_curb(delta: float) -> void:
	var step := Vector3(velocity.x,0.,velocity.z)*delta
	if step.length_squared()<.00001:
		return
	# A capsule stopped by a curb can have less than a centimetre of
	# travel on its first re-acceleration tick. Probe past the rounded toe.
	step = step.normalized()*maxf(.265,step.length())
	var up := Vector3.UP*.195
	var raised := global_transform.translated(up)
	if test_move(global_transform,up) or test_move(raised,step):
		return
	var contact := KinematicCollision3D.new()
	if test_move(raised.translated(step),-up,contact) and contact.get_normal().y>.76:
		var rise := up.y+contact.get_travel().y
		if rise>.008 and rise<.187:
			global_position.y += rise+.002

func recover_if_invalid(pose: Transform3D) -> bool:
	if not recovery.invalid(pose, velocity):
		return false
	reset_traversal()
	weapons.clear_hit_stop()
	return true

func _physics_process(delta: float) -> void:
	controls.sample()
	if recover_if_invalid(global_transform):
		return
	motion.ability_interrupt = controls.ability and ultimate.activate()
	var grounded := is_on_floor() and mode != Mode.RECOVERY
	if grounded:
		jumps = 0
	motion.jump = controls.jump and jumps < 2 and not diving and not (controls.dive and not grounded) and not (hero_asset=="kestrel" and flying)
	if motion.jump:
		velocity.y = 9.5
		jumps += 1
	var previous_mode := mode
	mode = next_mode(grounded)
	motion.takeoff = mode == Mode.FLIGHT and previous_mode != mode
	if previous_mode == Mode.DIVE and not diving and not grounded:
		velocity.y = maxf(velocity.y,-1.5)
	match mode:
		Mode.DIVE:
			velocity = Vector3(0, -55, 0)
		Mode.FLIGHT:
			var response := 4.6 if hero_asset=="kestrel" else 3.5
			velocity = velocity.lerp(aim_direction() * FLIGHT_SPEED, 1.0 - exp(-response * delta))
		_:
			var direction := global_basis * Vector3(controls.move.x, 0, controls.move.y)
			var speed := 11.0 if controls.sprint else 7.0
			# Holding hover brakes in about half a second even at full flight speed.
			var brake := (112.0 if hero_asset=="kestrel" else 95.0) if recovery.exploration and mode == Mode.HOVER else 35.0
			velocity.x = move_toward(velocity.x, direction.x * speed, brake * delta)
			velocity.z = move_toward(velocity.z, direction.z * speed, brake * delta)
			velocity.y -= 24.0 * delta
			if mode == Mode.HOVER:
				velocity.y = maxf(velocity.y, -1.5)
				if hero_asset=="kestrel" and previous_mode==Mode.FLIGHT:
					velocity.y = minf(velocity.y,0)
	var fall_speed := -velocity.y
	if not flying and not diving:
		if hero_asset=="kestrel" and grounded and not motion.jump and is_on_wall():
			try_curb(delta)
		velocity += combat_lunge
		move_and_slide()
		velocity -= combat_lunge
	else:
		move_and_slide()
	combat_lunge = combat_lunge.move_toward(Vector3.ZERO,delta*35)
	var turn_rate := angle_difference(previous_yaw,rotation.y)/maxf(delta,0.001)
	previous_yaw = rotation.y
	if recover_if_invalid(global_transform):
		return
	var was_diving := diving
	motion.landing = not grounded and is_on_floor()
	motion.impact_speed = maxf(0,fall_speed) if motion.landing else 0.0
	if motion.landing:
		mode = Mode.LANDING
		touchdown = smoothstep(5.,35.,fall_speed)
	elif mode == Mode.GROUNDED and not is_on_floor():
		mode = Mode.AIRBORNE
	recovery.remember(self)
	motion.update(self, mode_names[mode], turn_rate)
	motion.intent = controls.move if not controls.attack else Vector2.ZERO
	var ground_speed := motion.horizontal_speed
	if weight:
		if motion.landing:
			weight.land(fall_speed)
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
	var attacking := weapons.axe.attacking
	motion.attack_interrupt = (attacking and (not was_attacking or weapons.axe.elapsed < last_attack_elapsed)) or (weapons.mode == &"HAMMER" and controls.attack)
	if imported_hero:
		if hero_asset == "kestrel":
			# Keep the camera, attack vector and capsule in control space.
			var facing := 0.
			if motion.grounded and ground_speed > .48 and not attacking and not controls.attack:
				var travel := global_basis.inverse()*motion.actual_velocity
				facing = atan2(-travel.x,-travel.z)
			imported_hero.rotation.y = wrapf(rotate_toward(imported_hero.rotation.y,facing,delta*13.),-PI,PI)
		imported_hero.rotation.z = bank * (0.25 if hero_asset == "kestrel" else 1.0)
		if motion.attack_interrupt and weight:
			weight.strike(-1.0 if attacking and weapons.axe.combo%2 == 0 else 1.0)
		was_attacking = attacking
		last_attack_elapsed = weapons.axe.elapsed
		imported_hero.apply_motion(motion)
	flight_trail.emitting = flying
	if was_diving and motion.landing:
		CombatEffects.blast(self, global_position, 12.0, 2400.0)
		CombatEffects.shockwave(get_parent(), global_position)
		dive_sparks.global_position = global_position + Vector3.UP * 0.9
		dive_sparks.restart()
		EventBus.heavy_impact_landed.emit(global_position, 1.0)
		weapons.storm.add_charge(0.2)
		shake = 0.35
		punch(Vector3(-1,0,0.15),2.8)
	hero.turn = clampf(motion.turn_rate,-4,4)
	hero.animate(delta, motion.actual_velocity, not motion.grounded, flying, pivot.rotation.x, attacking, weapons.storm.charge)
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
	var comfort: float = Settings.values.shake if hero_asset=="kestrel" else 1.0
	camera.rotation = (recoil + Vector3(sin(camera_clock*1.7)*0.0015, sin(camera_clock*1.1)*0.001, bank*0.28))*comfort
	var base: float = Settings.values.fov if hero_asset=="kestrel" else 75.0
	var target_fov := lerpf(base,minf(base+17,100),clampf(velocity.length()/FLIGHT_SPEED,0,1)) if flying else (base-10 if weapons.aiming else base)
	if hero_asset=="kestrel":
		var speed_factor := smoothstep(6.,48.,velocity.length())
		var stretch := speed_factor if flying else 0.
		# Filter the chase distance separately from the faster turn lead.
		var easing := 1.-exp(-delta*(8.2 if stretch<suit_lead else 5.8))
		suit_lead = lerpf(suit_lead,stretch,easing)
		bank_follow = lerpf(bank_follow,bank*stretch,1.-exp(-delta*7.5))
		suit_boom = lerpf(suit_boom,3.18+suit_lead*.76+minf(velocity.length()/11.,1.)*.2,1.-exp(-delta*7.2))
		if flying:
			target_fov = minf(102.,base + 11.6*stretch + 3.2*maxf(0.,stretch-suit_lead))
		camera.rotation.z = (recoil.z+bank_follow*.13)*comfort
		touchdown = move_toward(touchdown,0.,delta*2.9)
	camera.fov = lerpf(camera.fov,target_fov,1.0-exp(-delta*5.0))
	shake = move_toward(shake,0.0,delta)
	var offset := Vector3(0.65 + sin(camera_clock*47)*shake*0.12*comfort,sin(camera_clock*59)*shake*0.1*comfort,4.5)
	if hero_asset=="kestrel":
		offset.z = suit_boom
		offset.y -= .15-.16*suit_lead+.145*sin(touchdown*PI)*comfort
		offset.x -= .11+.24*suit_lead-.39*bank_follow*comfort
	camera.global_position = clear_camera_path(pivot.to_global(offset + camera_lag))

class_name AlienSquadAI
extends RigidBody3D
## Steering-controlled invader that becomes free Jolt debris on a combat hit.
@export var drone: bool = false
@export var role: StringName = &"TROOPER"
var shielded: bool = true
var shield: MeshInstance3D
var imported: AssetActor
var incoming_velocity := Vector3.ZERO
var dead: bool = false
var target: PlayerController
var fire_cooldown: float = 2.0
var age: float = 0.0
var corpse_time: float = 0.0
var pieces: Array[MeshInstance3D] = []
var steering_side: float = 1.0
var health: float = 2.0
var stagger_time: float = 0.0
var flinch_angle := Vector2.ZERO
var recovery_transform: Transform3D

func _ready() -> void:
	drone = drone or role == &"INTERCEPTOR"
	shielded = not drone and role != &"WALKER"
	add_to_group("invaders")
	target = get_tree().get_first_node_in_group("player") as PlayerController
	recovery_transform = global_transform
	mass = 75
	if role == &"WALKER":
		mass = 450
		health = 16
	collision_layer = 4
	collision_mask = 7
	continuous_cd = true
	max_contacts_reported = 4
	lock_rotation = true
	gravity_scale = 0.0 if drone else 1.0
	fire_cooldown = randf_range(1.5, 4.0)
	steering_side = -1.0 if randf() < 0.5 else 1.0
	var armor := CombatEffects.material(Color(0.16,0.19,0.23), 0)
	var visor := CombatEffects.material(Color(1.0,0.12,0.025), 4)
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.55
	capsule.height = 1.2 if drone else 2.0
	shape.shape = capsule
	add_child(shape)
	if drone:
		part(Vector3(1.3,0.45,0.8), Vector3.ZERO, armor)
		part(Vector3(0.65,0.12,0.15), Vector3(0,0,-0.45), visor)
		part(Vector3(0.45,0.22,0.65), Vector3(-0.9,0,0), armor)
		part(Vector3(0.45,0.22,0.65), Vector3(0.9,0,0), armor)
		part(Vector3(0.25,0.1,0.4), Vector3(0,-0.3,0), visor)
	else:
		part(Vector3(0.85,0.85,0.5), Vector3(0,0.2,0), armor)
		part(Vector3(0.55,0.45,0.5), Vector3(0,0.8,0), armor)
		part(Vector3(0.48,0.09,0.08), Vector3(0,0.85,-0.29), visor)
		part(Vector3(0.35,0.75,0.4), Vector3(-0.6,0.25,0), armor)
		part(Vector3(0.35,0.75,0.4), Vector3(0.6,0.25,0), armor)
		part(Vector3(0.3,0.65,0.4), Vector3(-0.25,-0.65,0), armor)
		part(Vector3(0.3,0.65,0.4), Vector3(0.25,-0.65,0), armor)
	if role == &"WALKER":
		for piece in pieces:
			piece.scale *= 2.6
			piece.position *= 2.6
		capsule.radius = 1.45
		capsule.height = 5.2
		for side in [-1.0,1.0]:
			part(Vector3(0.65,0.7,2.5),Vector3(side*1.8,1,-0.5),armor)
			part(Vector3(0.4,0.3,0.1),Vector3(side*1.8,1,-1.8),visor)
	if shielded:
		shield = MeshInstance3D.new()
		var bubble := SphereMesh.new()
		bubble.radius = 0.85
		bubble.height = 2.3
		bubble.radial_segments = 24
		bubble.rings = 12
		shield.mesh = bubble
		shield.scale.z = 0.18
		shield.position.z = -0.6
		var energy := CombatEffects.material(Color(0.12,0.45,0.7,0.24),0.65)
		energy.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		shield.material_override = energy
		add_child(shield)
	var asset := "alien_drone" if drone else ("alien_mech" if role == &"WALKER" else "alien_trooper")
	imported = AssetLibrary.instantiate(asset,self)
	if imported:
		imported.position.y = -capsule.height*0.5
		for piece in pieces:
			piece.visible = false

func part(size: Vector3, point: Vector3, surface: Material) -> void:
	var visual := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	visual.mesh = box
	visual.position = point
	visual.material_override = surface
	add_child(visual)
	pieces.append(visual)

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var point := state.transform.origin
	if not dead and (point.y < -18.0 or maxf(absf(point.x),absf(point.z)) > 244.0):
		state.transform = recovery_transform
		state.linear_velocity = Vector3.ZERO
		state.angular_velocity = Vector3.ZERO
		incoming_velocity = Vector3.ZERO
		return
	CombatEffects.landing(get_parent(),state,incoming_velocity,2.1)
	incoming_velocity = state.linear_velocity

func _physics_process(delta: float) -> void:
	age += delta
	if dead:
		corpse_time += delta
		if corpse_time > 8.0:
			queue_free()
		return
	if not is_instance_valid(target):
		return
	if imported:
		flinch_angle = flinch_angle.lerp(Vector2.ZERO,1.0-exp(-delta*11.0))
		imported.rotation.x = flinch_angle.x
		imported.rotation.z = flinch_angle.y
		imported.match_stride(Vector2(linear_velocity.x,linear_velocity.z).length(),2.0,3.6)
	if stagger_time > 0:
		stagger_time -= delta
		if imported:
			imported.set_motion(&"stagger")
		return
	var offset := target.global_position - global_position
	var direction := Vector3(offset.x,0,offset.z).normalized()
	var query := PhysicsRayQueryParameters3D.create(global_position, global_position + direction * 3.5, 1)
	var obstacle := get_world_3d().direct_space_state.intersect_ray(query)
	if not obstacle.is_empty():
		direction = direction.rotated(Vector3.UP, steering_side * PI * 0.5)
	var speed := (54.0 if target.flying else 10.0) if drone else (1.8 if role == &"WALKER" else 3.4)
	if offset.length() < 5:
		speed = 0.0
	linear_velocity.x = move_toward(linear_velocity.x, direction.x * speed, delta * 12)
	linear_velocity.z = move_toward(linear_velocity.z, direction.z * speed, delta * 12)
	if drone:
		var intercept := target.global_position+target.velocity*0.45+Vector3(steering_side*4,2,0)
		var pursuit := intercept-global_position
		var desired_velocity := pursuit.normalized()*minf(speed,pursuit.length()*2)
		linear_velocity = linear_velocity.lerp(desired_velocity,1-exp(-delta*3))
		linear_velocity.y += clampf((3-global_position.y)*2,0,8)*delta
	if imported:
		imported.set_motion((&"flight" if linear_velocity.length()>1 else &"idle") if drone else (&"run" if linear_velocity.length()>3 else (&"walk" if linear_velocity.length()>0.5 else &"idle")))
	if direction.length_squared() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-offset.x,-offset.z), delta * 6)
	fire_cooldown -= delta
	if fire_cooldown <= 0 and offset.length() < 95:
		fire_cooldown = 1.2 if role == &"WALKER" else (1.4 if drone else randf_range(2.0,3.8))
		query.from = global_position
		query.to = target.global_position + Vector3.UP
		if get_world_3d().direct_space_state.intersect_ray(query).is_empty() and get_tree().get_nodes_in_group("plasma").size() < 32:
			var bolt := AlienPlasma.new()
			get_parent().add_child(bolt)
			bolt.global_position = global_position + Vector3.UP * 0.3
			bolt.direction = (query.to + target.velocity*minf(offset.length()/65.0,0.7) - bolt.global_position).normalized()
			bolt.speed = 65.0 if drone else (35.0 if role == &"WALKER" else 24.0)
			bolt.damage = 16.0 if role == &"WALKER" else (7.0 if drone else 9.0)
			if imported:
				imported.play_action(&"attack",0.6)
func take_hit(impulse: Vector3, attack: StringName = &"impact", origin: Vector3 = Vector3.ZERO) -> bool:
	if dead:
		apply_central_impulse(impulse)
		return false
	var local_hit := global_basis.inverse()*impulse.normalized()
	flinch_angle = Vector2(local_hit.z,-local_hit.x)*clampf(impulse.length()/1300.0,0.055,0.19)
	var armor_broken := false
	if shielded:
		var rear := (-global_basis.z).dot((origin-global_position).normalized()) < -0.15
		if attack in [&"axe_heavy", &"bifrost"] or (attack == &"recall" and rear):
			shielded = false
			armor_broken = true
			shield.visible = false
			CombatEffects.impact_debris(get_parent(),global_position)
		else:
			stagger_time = 0.15
			apply_central_impulse(impulse*0.2)
			CombatEffects.spark(get_parent(),global_position-global_basis.z,0.5)
			return false
	var damage := clampf(impulse.length()/600.0,0.03,3.0)
	health -= damage
	EventBus.damage_popup.emit(global_position + Vector3.UP * 1.4, roundi(damage * 100), attack, armor_broken)
	if health > 0:
		stagger_time = 0.3
		apply_central_impulse(impulse)
		return armor_broken
	dead = true
	remove_from_group("invaders")
	add_to_group("debris")
	collision_layer = 8
	collision_mask = 1
	EventBus.invader_defeated.emit(role)
	lock_rotation = false
	gravity_scale = 1.0
	freeze = false
	apply_central_impulse(impulse)
	var lever := Vector3.UP*0.19+global_basis.x*0.065
	var torque := lever.cross(impulse).limit_length(mass*2.3)
	apply_torque_impulse(torque)
	angular_damp = 1.6
	CombatEffects.impact_debris(get_parent(),global_position)
	CombatEffects.spark(get_parent(), global_position, 2.0)
	if imported:
		imported.set_motion(&"death")
		if imported.skeleton:
			var inertia := preload("res://enemies/impact_pose.gd").new()
			inertia.body = self
			imported.skeleton.add_child(inertia)
	# Two armor fragments per kill, each with a fixed lifetime.
	for i in [pieces.size()-1, pieces.size()-2]:
		var visual := pieces[i]
		var fragment := RigidBody3D.new()
		fragment.mass = 8
		fragment.collision_layer = 8
		fragment.collision_mask = 1
		get_parent().add_child(fragment)
		fragment.add_to_group("debris")
		fragment.global_transform = visual.global_transform
		visual.reparent(fragment)
		visual.transform = Transform3D.IDENTITY
		visual.visible = true
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = (visual.mesh as BoxMesh).size
		collision.shape = shape
		fragment.add_child(collision)
		fragment.apply_central_impulse(impulse * 0.08 + Vector3.UP * 50)
		fragment.apply_torque_impulse((visual.global_position-global_position).cross(impulse*0.025).limit_length(6))
		fragment.create_tween().tween_callback(fragment.queue_free).set_delay(5.0)
	return armor_broken

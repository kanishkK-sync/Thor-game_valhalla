class_name MjolnirProjectile
extends Node3D
## Swept hammer flight and quadratic Bezier recall with physics impacts.
var manager: WeaponManager
var visual: Node3D
var direction: Vector3
var charge: float = 0.0
var state: StringName = &"OUTBOUND"
var age: float = 0.0
var return_time: float = 0.0
var return_duration: float = 0.7
var return_start: Vector3
var return_control: Vector3
var struck: Array[RID] = []
var pinned: RigidBody3D
var embedded_body: RigidBody3D
var embedded_offset: Vector3
var sweep := SphereShape3D.new()
var lightning_trail: GPUParticles3D
const THROW_SPEED: float = 68.0

static func create_visual() -> Node3D:
	var custom := AssetLibrary.equipment("custom_mjolnir")
	return custom if custom else WeaponGeometry.hammer()

func launch(owner_manager: WeaponManager, origin: Vector3, target: Vector3, power: float) -> void:
	manager = owner_manager
	global_position = origin
	direction = (target - origin).normalized()
	charge = power
	if manager.player.hero_asset == "kestrel":
		visual = Node3D.new()
		var disc := TorusMesh.new()
		disc.inner_radius = 0.13
		disc.outer_radius = 0.24
		ProceduralGeometry.mesh(visual,disc,CombatEffects.material(Color(1,0.38,0.07),2.0))
	else:
		visual = create_visual()
	add_child(visual)
	lightning_trail = CombatEffects.trail(self)
	sweep.radius = 0.22

func recall() -> void:
	if state == &"RETURNING":
		return
	if is_instance_valid(pinned):
		pinned.freeze = false
		pinned.sleeping = false
	state = &"RETURNING"
	lightning_trail.emitting = true
	struck.clear()
	return_start = global_position
	return_control = choose_return_control()
	return_duration = clampf(return_start.distance_to(manager.player.global_position) / 45, 0.35, 1.4)

func _physics_process(delta: float) -> void:
	if manager == null or is_queued_for_deletion():
		return
	age += delta
	if state == &"EMBEDDED":
		lightning_trail.emitting = false
		if is_instance_valid(embedded_body):
			global_position = embedded_body.to_global(embedded_offset)
		if age > 12.0:
			recall()
		return
	visual.rotate_x(delta * 28)
	var destination: Vector3
	if state == &"RETURNING":
		return_time += delta
		var t := minf(return_time / return_duration, 1.0)
		destination = (1-t) * (1-t) * return_start + 2 * (1-t) * t * return_control + t*t * manager.player.hand.global_position
		sweep_return(destination)
		global_position = destination
		if t >= 1.0:
			manager.caught_hammer()
			queue_free()
		return
	destination = global_position + direction * THROW_SPEED * delta
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sweep
	query.transform = Transform3D(Basis.IDENTITY, global_position)
	query.motion = destination - global_position
	query.collision_mask = 5
	query.exclude = [manager.player.get_rid()]
	var space := get_world_3d().direct_space_state
	var fractions := space.cast_motion(query)
	if fractions[0] < 1.0:
		global_position += query.motion * fractions[0]
		query.transform.origin += query.motion * fractions[1]
		query.motion = Vector3.ZERO
		query.margin = 0.05
		var hits := space.intersect_shape(query, 4)
		for hit: Dictionary in hits:
			if hit.collider.has_method("smash"):
				hit.collider.smash(&"throw")
			var body := hit.collider as RigidBody3D
			if body:
				CombatEffects.hit(body, direction * (1600 + charge * 2000), &"throw", global_position)
				manager.freeze_frame(50)
				manager.player.hit_recoil(global_position,1.1)
				var wall_query := PhysicsRayQueryParameters3D.create(body.global_position, body.global_position + direction * 5, 1)
				var wall := space.intersect_ray(wall_query)
				if not wall.is_empty() and body is AlienSquadAI and body.dead:
					body.global_position = wall.position - direction * 0.6
					body.freeze = true
					pinned = body
					global_position = body.global_position - direction * 0.4
				embedded_body = body
				embedded_offset = body.to_local(global_position)
				manager.storm.add_charge(0.12)
				break
		state = &"EMBEDDED"
		CombatEffects.impact_flash(get_parent(),global_position)
		CombatEffects.spark(get_parent(), global_position, 2 + charge)
		if charge > 0.5:
			CombatEffects.mark_below(get_parent(),global_position,3.5)
			CombatEffects.blast(self, global_position, 5, charge * 1600, &"throw")
	else:
		global_position = destination
	if age > 3.0 or global_position.y < -10:
		recall()

func sweep_return(destination: Vector3) -> void:
	var distance := global_position.distance_to(destination)
	var steps := maxi(1, ceili(distance / 0.35))
	for step in range(steps + 1):
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = sweep
		query.transform = Transform3D(Basis.IDENTITY, global_position.lerp(destination, float(step) / steps))
		query.collision_mask = 4
		query.exclude = struck
		for hit: Dictionary in get_world_3d().direct_space_state.intersect_shape(query, 16):
			var body := hit.collider as RigidBody3D
			if body:
				struck.append(body.get_rid())
				var broken := CombatEffects.hit(body, (destination - global_position).normalized() * 1800 + Vector3.UP * 500, &"recall", global_position)
				if broken:
					manager.freeze_frame(65)
					manager.player.hit_recoil(body.global_position,1.5)
				CombatEffects.impact_flash(get_parent(),query.transform.origin)
				CombatEffects.spark(get_parent(),query.transform.origin)

func choose_return_control() -> Vector3:
	var end := manager.player.hand.global_position
	var midpoint := (return_start+end)*0.5
	var side := manager.player.global_basis.x
	var best := midpoint + side*8 + Vector3.UP*6
	var best_obstructions: int = 1000
	# Sample whole Bezier arcs against static geometry. Prefer the first clear dramatic arc.
	for lift in [6.0,16.0,36.0,70.0]:
		for direction_sign in [1.0,-1.0]:
			var candidate: Vector3 = midpoint+side*direction_sign*(8+lift*0.4)+Vector3.UP*lift
			var previous := return_start
			var obstructions: int = 0
			for i in range(1,25):
				var t := i/24.0
				var point: Vector3 = (1-t)*(1-t)*return_start+2*(1-t)*t*candidate+t*t*end
				var query := PhysicsRayQueryParameters3D.create(previous,point,1)
				if not get_world_3d().direct_space_state.intersect_ray(query).is_empty():
					obstructions += 1
				previous = point
			if obstructions < best_obstructions:
				best_obstructions = obstructions
				best = candidate
			if obstructions == 0:
				return best
	return best

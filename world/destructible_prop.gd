class_name DestructibleProp
extends RigidBody3D
## Jolt vehicle/container proxy. Shared MultiMeshes follow the body without per-part draw calls.
var start_transform: Transform3D
var health: float = 4.0
var impact_cooldown: float = 0.0
var incoming_velocity := Vector3.ZERO
var damaged: bool = false
var reset_generation := 0

func _ready() -> void:
	add_to_group("destructible_props")
	collision_layer = 4
	collision_mask = 7
	continuous_cd = true
	contact_monitor = true
	max_contacts_reported = 4
	start_transform = global_transform
	body_entered.connect(collided)

func take_hit(impulse: Vector3, _attack: StringName = &"impact", _origin: Vector3 = Vector3.ZERO) -> bool:
	freeze = false
	sleeping = false
	apply_central_impulse(impulse * clampf(sqrt(mass/75.0),1,4))
	apply_torque_impulse(Vector3(impulse.z,impulse.x,impulse.y)*0.1)
	health -= impulse.length()/2000.0
	if health <= 0 and not damaged:
		damaged = true
		CombatEffects.impact_debris(get_parent(),global_position)
	return false

func _physics_process(delta: float) -> void:
	incoming_velocity = linear_velocity
	impact_cooldown = maxf(0,impact_cooldown-delta)
	if global_position.y < -25 or global_position.length() > 400:
		reset_prop()

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	CombatEffects.landing(get_parent(),state,incoming_velocity,3.2)

func collided(body: Node) -> void:
	# Jolt may have already stopped the vehicle when body_entered fires.
	if body.has_method("smash") and maxf(incoming_velocity.length(),linear_velocity.length()) > 3.0:
		_deferred_smash.call_deferred(body,reset_generation)
	if body is AlienSquadAI and linear_velocity.length() > 3.0 and impact_cooldown <= 0:
		impact_cooldown = 0.12
		CombatEffects.hit(body,linear_velocity*mass*0.55,&"vehicle",global_position)

func reset_prop() -> void:
	reset_generation += 1
	incoming_velocity = Vector3.ZERO
	impact_cooldown = 0.0
	global_transform = start_transform
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	health = 4
	damaged = false
	freeze = false
	sleeping = false

func _deferred_smash(body: Node, generation: int) -> void:
	if generation == reset_generation and is_instance_valid(body) and not body.is_queued_for_deletion():
		body.smash(&"vehicle")

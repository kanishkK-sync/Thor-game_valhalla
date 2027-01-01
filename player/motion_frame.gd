extends RefCounted
## Per-tick motion readout. Events are pulses, displacement always belongs to the body.
var grounded := false
var mode: StringName
var actual_velocity := Vector3.ZERO
var horizontal_speed := 0.0
var local_travel := Vector2.ZERO
var intent := Vector2.ZERO
var vertical_velocity := 0.0
var turn_rate := 0.0
var facing := Vector3.FORWARD
var jump := false
var takeoff := false
var landing := false
var impact_speed := 0.0
var attack_interrupt := false
var ability_interrupt := false

func update(body: CharacterBody3D, state: StringName, turn: float) -> void:
	mode = state
	grounded = body.is_on_floor() and state != &"RECOVERY"
	actual_velocity = body.get_real_velocity() if state != &"RECOVERY" else Vector3.ZERO
	var relative := body.global_basis.inverse()*actual_velocity
	local_travel = Vector2(relative.x,relative.z)
	horizontal_speed = Vector2(actual_velocity.x, actual_velocity.z).length()
	vertical_velocity = actual_velocity.y
	turn_rate = turn
	facing = -body.global_basis.z

func locomotion() -> StringName:
	if mode == &"FLIGHT":
		return &"flight"
	if not grounded and mode != &"RECOVERY":
		return &"hover"
	if horizontal_speed > 8.0:
		return &"run"
	return &"walk" if horizontal_speed > 0.5 else &"idle"

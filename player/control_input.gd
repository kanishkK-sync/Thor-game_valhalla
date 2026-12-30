extends RefCounted
## Sample once at the start of the player's physics tick, before weapon processing.
var move := Vector2.ZERO
var jump := false
var sprint := false
var hover := false
var fly := false
var dive := false
var attack := false
var aim := false
var ability := false
var swap := false
var restart := false

func sample() -> void:
	var enabled := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or DisplayServer.get_name() == "headless"
	move = Input.get_vector("move_left", "move_right", "move_forward", "move_back") if enabled else Vector2.ZERO
	jump = enabled and Input.is_action_just_pressed("jump")
	sprint = enabled and Input.is_action_pressed("sprint")
	hover = enabled and Input.is_action_pressed("jump")
	fly = sprint
	dive = enabled and Input.is_action_just_pressed("slam_dive")
	attack = enabled and Input.is_action_just_pressed("primary_action")
	aim = enabled and Input.is_action_pressed("secondary_action")
	ability = enabled and Input.is_action_just_pressed("bifrost")
	swap = enabled and Input.is_action_just_pressed("swap_weapon")
	restart = enabled and Input.is_action_just_pressed("reset_targets")

func look(event: InputEvent, sensitivity: float) -> Vector2:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var relative: Vector2 = event.screen_relative
		if Settings.values.invert_y:
			relative.y *= -1
		return -relative * sensitivity * Settings.values.sensitivity
	return Vector2.ZERO

func pause_requested(event: InputEvent) -> bool:
	return event.is_action_pressed("ui_cancel") and not event.is_echo()

func restart_requested(event: InputEvent) -> bool:
	return event.is_action_pressed("reset_targets") and not event.is_echo()

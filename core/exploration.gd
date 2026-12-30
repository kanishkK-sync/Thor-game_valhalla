extends "res://core/player_session.gd"
## The player and world live for the entire free-roam session.
const START := Vector3(37,2,0)
@export var entry_point := START

func _ready() -> void:
	super()
	player.recovery.exploration = true
	# The solid plaza has no accessible space underneath. The coast can dip below sea level.
	player.recovery.floor_bounds = AABB(Vector3(-99,-18,-99), Vector3(198,17.5,198))
	player.recovery.anchor = Transform3D(Basis.IDENTITY, entry_point)
	player.global_position = entry_point
	player.view.follow()
	# Prepare the same shader variants and decal textures as the harbor title.
	CombatEffects.shockwave(arena, Vector3(0,-300,0))
	pause_menu.exploration = true
	pause_menu.resume_requested.connect(resume)
	resume()

func _input(event: InputEvent) -> void:
	if not leaving and player.controls.pause_requested(event):
		get_viewport().set_input_as_handled()
		if not get_tree().paused:
			pause()
		elif pause_menu.page == &"pause":
			resume()
		else:
			pause_menu.show_pause()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not leaving:
		pause()

func pause() -> void:
	if get_tree().paused:
		return
	player.ultimate.suspend()
	player.clock.pause(get_tree())
	audio.set_game_paused(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	pause_menu.show_pause()

func resume() -> void:
	pause_menu.save_preferences()
	pause_menu.root.hide()
	player.ultimate.resume()
	player.clock.resume(get_tree())
	audio.set_game_paused(false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

extends Node
## The active session owns its arena, player and pause routes. Encounter code is optional.
const PauseMenu = preload("res://ui/pause_menu.gd")
const EXPLORE := "res://core/exploration.tscn"
const TITLE := "res://core/mission.tscn"
var pause_menu := PauseMenu.new()
@export var title_path := TITLE
var leaving := false
@onready var arena := $CoastalArena
@onready var player: PlayerController = arena.get_node("Player")
@onready var audio := arena.get_node("AudioDirector")

func _ready() -> void:
	arena.closing = true
	get_tree().auto_accept_quit = false
	get_window().close_requested.connect(quit_game)
	add_child(pause_menu)
	pause_menu.title_requested.connect(switch_session.bind(title_path))
	pause_menu.quit_requested.connect(quit_game)
	var coast := arena.get_node_or_null("CoastalLandscape")
	if coast:
		player.view.terrain = coast.terrain

func switch_session(path: String) -> void:
	if leaving:
		return
	var destination := load(path) as PackedScene
	if not destination:
		push_error("Missing session " + path)
		return
	leaving = true
	pause_menu.save_preferences()
	player.ultimate.cancel()
	player.clock.pause(get_tree())
	audio.stop_audio()
	await get_tree().create_timer(0.15,true,false,true).timeout
	_switch_after_frame.bind(get_tree(), self, destination).call_deferred()

static func _switch_after_frame(tree: SceneTree, outgoing: Node, destination: PackedScene) -> void:
	if tree.current_scene != outgoing:
		return
	# Free the outgoing physics world before its actors can receive another callback.
	var next := destination.instantiate()
	if not next:
		push_error("Cannot instantiate " + destination.resource_path)
		return
	outgoing.free()
	tree.root.add_child(next)
	tree.current_scene = next

func quit_game() -> void:
	if leaving:
		return
	leaving = true
	pause_menu.save_preferences()
	player.ultimate.cancel()
	player.clock.pause(get_tree())
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	audio.stop_audio()
	await get_tree().create_timer(0.15,true,false,true).timeout
	get_tree().quit()

func _exit_tree() -> void:
	player.clock.release(get_tree())
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

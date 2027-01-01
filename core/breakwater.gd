extends "res://core/exploration.gd"
## Three connected districts for the title and free flight. Harbor remains its own test entry.
var title := preload("res://ui/quay_title.gd").new()
var shot := Camera3D.new()
var in_title := true
var hud := preload("res://ui/quay_hud.gd").new()

func _ready() -> void:
	super()
	player.recovery.floor_bounds = AABB(Vector3(-612,-18,-486),Vector3(1224,17.8,756))
	pause_menu.flight_suit = true
	add_child(title)
	title.enter.connect(begin)
	title.exit.connect(quit_game)
	add_child(hud)
	hud.player = player
	hud.hide()
	player.clock.pause(get_tree())
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	player.global_position = Vector3(-17.5,28.80,-39)
	player.rotation.y = 2.96
	add_child(shot)
	shot.fov = 32
	shot.global_position = player.global_position+Vector3(-1.25,1.50,1.84)
	shot.look_at(player.global_position+Vector3(-.42,1.36,-.34))
	var key := OmniLight3D.new()
	key.light_energy = 2.3
	key.light_color = Color("ffdcad")
	key.light_cull_mask = 2
	key.omni_range = 5
	shot.add_child(key)
	key.global_position = player.global_position+Vector3(-1.7,2.25,1.7)
	player.view.select(player.view.Mode.TITLE,shot)
	# Let only the authored idle run on the title.
	if player.imported_hero:
		player.imported_hero.animation_tree.process_mode = Node.PROCESS_MODE_ALWAYS
		player.imported_hero.skeleton.process_mode = Node.PROCESS_MODE_ALWAYS
	RenderingServer.frame_post_draw.connect(first_frame,CONNECT_ONE_SHOT)

func first_frame() -> void:
	if in_title and shot.current and player.imported_hero and player.imported_hero.asset_key=="kestrel":
		print("BREAKWATER_READY ms=",Time.get_ticks_msec()," strips=",arena.resident.size())

func begin() -> void:
	if not in_title or leaving:
		return
	in_title = false
	title.save_preferences()
	title.root.hide()
	shot.hide()
	if player.imported_hero:
		player.imported_hero.animation_tree.process_mode = Node.PROCESS_MODE_INHERIT
		player.imported_hero.skeleton.process_mode = Node.PROCESS_MODE_INHERIT
	player.reset_traversal()
	player.view.follow()
	hud.show()
	resume()

func _input(event: InputEvent) -> void:
	if in_title:
		if not leaving and player.controls.pause_requested(event):
			get_viewport().set_input_as_handled()
			title.show_title()
	else:
		super(event)

func pause() -> void:
	if not in_title:
		hud.hide()
		super()

func resume() -> void:
	super()
	if not in_title:
		hud.show()

func quit_game() -> void:
	title.save_preferences()
	super()

extends Node
## Keep this observer alive across real SceneTree switches initiated by menu buttons.
var failures := 0

func _ready() -> void:
	run.call_deferred()

func check(ok: bool, description: String) -> void:
	print("PASS: " if ok else "FAIL: ",description)
	failures += int(not ok)

func press(menu: CanvasLayer, text: String) -> void:
	for button: Button in menu.find_children("*","Button",true,false):
		if button.text == text and button.is_visible_in_tree():
			button.pressed.emit()
			return
	check(false,"Missing button " + text)

func wait_for_scene(scene: String) -> bool:
	for i in 240:
		await get_tree().process_frame
		var current := get_tree().current_scene
		if current and current.scene_file_path == scene and current.is_node_ready():
			return true
	push_error("Timed out switching to " + scene)
	get_tree().quit(1)
	return false

func run() -> void:
	var tree := get_tree()
	var mission := preload("res://core/mission.tscn").instantiate()
	tree.root.add_child(mission)
	tree.current_scene = mission
	await tree.process_frame
	press(mission.title,"EXPLORE")
	if not await wait_for_scene("res://core/exploration.tscn"):
		return
	var roam := tree.current_scene
	await tree.physics_frame
	check(not tree.paused and roam.player.camera.current and tree.get_node_count_in_group("player") == 1, "Explore button enters one live session")
	check(tree.get_node_count_in_group("invaders") == 0 and tree.get_node_count_in_group("relays") == 0, "encounter freed")
	if "--capture" in OS.get_cmdline_user_args():
		for i in 40:
			await tree.process_frame
		DirAccess.make_dir_recursive_absolute("res://tmp")
		var saved := get_viewport().get_texture().get_image().save_png("res://tmp/exploration.png")
		check(saved == OK,"exploration view saved")
	roam.player.weapons.freeze_frame(200)
	roam.pause()
	press(roam.pause_menu,"Return to title")
	if not await wait_for_scene("res://core/mission.tscn"):
		return
	mission = tree.current_scene
	check(tree.paused and mission.harbor_camera.current and Engine.time_scale == 1.0, "clean menu return")
	press(mission.title,"PLAY")
	for i in 8:
		await tree.physics_frame
	check(mission.player.camera.current and mission.spawner.wave == 1 and tree.get_node_count_in_group("invaders") == 6, "harbor starts with one wave")
	mission.audio.stop_audio()
	await tree.create_timer(0.2,true,false,true).timeout
	print("SWITCH_FAILURES=",failures)
	tree.quit(int(failures > 0))

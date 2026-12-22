extends Node
## Owns the session lifecycle. The arena is reused across retries.
const MainMenu = preload("res://ui/main_menu.gd")
const PauseMenu = preload("res://ui/pause_menu.gd")
const LAST_WAVE := 3
const RELAY_GOAL := 3
const COMBO_WINDOW_MS := 3000
enum State { TITLE, PLAYING, PAUSED, VICTORY, DEFEAT, CLOSING }

var state := State.TITLE
var title := MainMenu.new()
var pause_menu := PauseMenu.new()
var harbor_camera := Camera3D.new()
var harbor_clock := 0.0
var reset_pending := false
var elapsed_ms := 0
var resumed_at := 0
var waves_cleared := 0
var enemies_defeated := 0
var relays_liberated := 0
var boss_defeated := false
var current_combo := 0
var peak_combo := 0
var last_hit := -COMBO_WINDOW_MS
var wave_banner: Label
var banner_until := 0

@onready var arena := $CoastalArena
@onready var player: PlayerController = arena.get_node("Player")
@onready var spawner: SiegeSpawner = arena.get_node("SiegeSpawner")
@onready var audio := arena.get_node("AudioDirector")

func _ready() -> void:
	spawner.final_wave = LAST_WAVE
	arena.closing = true
	get_tree().auto_accept_quit = false
	get_window().close_requested.connect(quit_game)
	EventBus.invader_defeated.connect(_enemy_defeated)
	EventBus.wave_cleared.connect(_wave_cleared)
	EventBus.relay_liberated.connect(_relay_liberated)
	EventBus.damage_popup.connect(_combat_hit)
	EventBus.hero_health_changed.connect(_health_changed)
	arena.get_node("HUD").hide()
	add_child(title)
	add_child(pause_menu)
	title.play_requested.connect(request_restart)
	title.quit_requested.connect(quit_game)
	pause_menu.resume_requested.connect(resume_mission)
	pause_menu.restart_requested.connect(request_restart)
	pause_menu.quit_requested.connect(quit_game)
	wave_banner = arena.get_node("HUD").add_wave_banner()
	add_child(harbor_camera)
	harbor_camera.fov = 66
	harbor_camera.make_current()
	_move_harbor_camera(0.0)
	arena.get_node("CoastalLandscape").terrain.set_camera(harbor_camera)
	player.weapons.storm.process_mode = Node.PROCESS_MODE_ALWAYS
	arena.rain.process_mode = Node.PROCESS_MODE_ALWAYS
	audio.process_mode = Node.PROCESS_MODE_ALWAYS
	player.damage_enabled = true
	Engine.time_scale = 1.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	_warm_combat.call_deferred()

func _warm_combat() -> void:
	if state != State.TITLE:
		return
	# Register first-use effect surfaces while the title camera is up.
	var offstage := Vector3(0,-300,0)
	CombatEffects.shockwave(arena,offstage)
	player.ultimate.make_column(arena,offstage)

func _process(delta: float) -> void:
	if state == State.TITLE:
		_move_harbor_camera(delta)
	elif state == State.PLAYING:
		if player.health <= 0.0:
			_finish(false)
		elif waves_cleared == LAST_WAVE and boss_defeated and relays_liberated == RELAY_GOAL and not player.ultimate.active:
			_finish(true)
		elif wave_banner.visible and banner_until > 0 and mission_time() >= banner_until:
			wave_banner.hide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		match state:
			State.TITLE:
				title.show_title()
			State.PLAYING:
				pause_mission()
			State.PAUSED:
				if pause_menu.page == &"pause":
					resume_mission()
				else:
					pause_menu.show_pause()
	elif state not in [State.TITLE,State.CLOSING] and event.is_action_pressed("reset_targets") and not event.is_echo():
		get_viewport().set_input_as_handled()
		request_restart()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == State.PLAYING:
		pause_mission()

func _move_harbor_camera(delta: float) -> void:
	harbor_clock += delta
	harbor_camera.position = Vector3(37.0 + sin(harbor_clock*0.13)*5.0,26.0 + sin(harbor_clock*0.19)*1.9,4.0)
	harbor_camera.look_at(Vector3(-7.0,3.0,-92.0))

func pause_mission() -> void:
	if state != State.PLAYING:
		return
	elapsed_ms = mission_time()
	state = State.PAUSED
	player.ultimate.suspend()
	player.weapons.hit_stop_until = 0
	Engine.time_scale = 1.0
	audio.set_game_paused(true)
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	pause_menu.show_pause()

func resume_mission() -> void:
	if state != State.PAUSED:
		return
	pause_menu.save_preferences()
	player.ultimate.resume()
	_begin_play()

func request_restart() -> void:
	if reset_pending or state == State.CLOSING:
		return
	pause_menu.save_preferences()
	reset_pending = true
	_restart.call_deferred()

func _restart() -> void:
	reset_pending = false
	if state == State.CLOSING:
		return
	player.weapons.storm.process_mode = Node.PROCESS_MODE_INHERIT
	arena.rain.process_mode = Node.PROCESS_MODE_INHERIT
	audio.process_mode = Node.PROCESS_MODE_INHERIT
	waves_cleared = 0
	enemies_defeated = 0
	relays_liberated = 0
	boss_defeated = false
	current_combo = 0
	peak_combo = 0
	last_hit = -COMBO_WINDOW_MS
	elapsed_ms = 0
	wave_banner.hide()
	spawner.reset_waves()
	player.camera.make_current()
	arena.get_node("CoastalLandscape").terrain.set_camera(player.camera)
	title.root.hide()
	arena.get_node("HUD").show()
	_begin_play()

func _begin_play() -> void:
	pause_menu.root.hide()
	resumed_at = Time.get_ticks_msec()
	state = State.PLAYING
	get_tree().paused = false
	audio.set_game_paused(false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _finish(victory: bool) -> void:
	elapsed_ms = mission_time()
	state = State.VICTORY if victory else State.DEFEAT
	player.ultimate.cancel()
	player.weapons.hit_stop_until = 0
	Engine.time_scale = 1.0
	audio.set_game_paused(true)
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var seconds := int(elapsed_ms / 1000.0)
	pause_menu.show_result(victory,[
		str(waves_cleared),str(enemies_defeated),"%d / %d" % [relays_liberated,RELAY_GOAL],
		str(peak_combo),"%02d:%02d" % [int(seconds / 60.0),seconds % 60]
	])

func _enemy_defeated(role: StringName) -> void:
	if state == State.PLAYING:
		enemies_defeated += 1
		if role == &"WALKER" and spawner.wave >= LAST_WAVE:
			boss_defeated = true

func _wave_cleared(wave: int) -> void:
	if state != State.PLAYING:
		return
	waves_cleared = maxi(waves_cleared,wave)
	banner_until = mission_time() + 2700 if wave < LAST_WAVE else 0
	wave_banner.text = "WAVE %02d CLEARED" % wave
	if wave == LAST_WAVE and relays_liberated < RELAY_GOAL:
		wave_banner.text += "   /   LIBERATE THE REMAINING RELAYS"
	wave_banner.show()

func _relay_liberated() -> void:
	if state == State.PLAYING:
		relays_liberated += 1

func _combat_hit(_point: Vector3, damage: int, _attack: StringName, _broken: bool) -> void:
	if state == State.PLAYING and damage > 0:
		var now := mission_time()
		current_combo = current_combo + 1 if now - last_hit < COMBO_WINDOW_MS else 1
		last_hit = now
		peak_combo = maxi(peak_combo,current_combo)

func _health_changed(value: float) -> void:
	if state == State.PLAYING and value < PlayerController.MAX_HEALTH:
		current_combo = 0

func mission_time() -> int:
	return elapsed_ms + (Time.get_ticks_msec()-resumed_at if state == State.PLAYING else 0)

func quit_game() -> void:
	if state == State.CLOSING:
		return
	title.save_preferences()
	pause_menu.save_preferences()
	state = State.CLOSING
	get_tree().paused = true
	player.ultimate.cancel()
	Engine.time_scale = 1.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	audio.stop_audio()
	# Give Godot 4.4's mixer thread time to release the generators.
	await get_tree().create_timer(0.15,true,false,true).timeout
	get_tree().quit()

func _exit_tree() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

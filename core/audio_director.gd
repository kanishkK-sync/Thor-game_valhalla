class_name AudioDirector
extends Node
## Three sample-aligned stems on one synthesis worker.
const SAMPLE_RATE := 22050.0
const BUFFER_SECONDS := 0.18
var output: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var player: PlayerController
var streams: Array[AudioStreamPlayer] = []
var stems: Array[AudioStreamGeneratorPlayback] = []
var worker := Thread.new()
var state_lock := Mutex.new()
var running := false
var game_paused := false
var reset_pending := false

func _ready() -> void:
	add_to_group("audio_director")
	player = get_tree().get_first_node_in_group("player") as PlayerController
	for bus in [&"SFX",&"Ambience",&"Music"]:
		var stream := AudioStreamPlayer.new()
		var generator := AudioStreamGenerator.new()
		generator.mix_rate = SAMPLE_RATE
		generator.buffer_length = BUFFER_SECONDS
		stream.stream = generator
		add_child(stream)
		stream.bus = bus
		stream.play()
		stream.stream_paused = true
		streams.append(stream)
		stems.append(stream.get_stream_playback() as AudioStreamGeneratorPlayback)
	output = streams[0]
	playback = stems[0]
	running = true
	_fill_buffer()
	worker.start(_audio_worker)
	set_game_paused(false)

func set_game_paused(value: bool) -> void:
	state_lock.lock()
	game_paused = value
	state_lock.unlock()
	for stream in streams:
		stream.stream_paused = value

func reset_showcase() -> void:
	state_lock.lock()
	reset_pending = true
	state_lock.unlock()

func _exit_tree() -> void:
	stop_audio()

func stop_audio() -> void:
	state_lock.lock()
	var was_running := running
	running = false
	state_lock.unlock()
	if not was_running:
		return
	set_process(false)
	if worker.is_started():
		worker.wait_to_finish()
	for stream in streams:
		stream.stop()
		stream.stream = null
	playback = null
	stems.clear()

func _audio_worker() -> void:
	while true:
		state_lock.lock()
		var keep_running := running
		var paused := game_paused
		state_lock.unlock()
		if not keep_running:
			return
		if not paused:
			_fill_buffer()
		OS.delay_msec(4)

func _fill_buffer() -> void:
	pass

extends AudioDirector
## Bounded thunder voices, smoothed attacks and independent gain-staged stems.
const VOICES := 4
const DT := 1.0 / SAMPLE_RATE
var random := RandomNumberGenerator.new()
var pending_boom := 0.0
var pending_catch := false
var pending_swing := false
var muted := false
var wind_target := 0.0
var beam_target := 0.0
var drive_target := 0.0
var sample_clock := 0.0
var wind_filter := 0.0
var thunder_filter := 0.0
var wind_level := 0.0
var beam_level := 0.0
var envelope := 0.0
var transient_gain := 1.0
var clear_transients := false
var catch_age := 10.0
var swing_age := 10.0
var boom_ages := PackedFloat32Array([4.0,4.0,4.0,4.0])
var boom_strengths := PackedFloat32Array([0.0,0.0,0.0,0.0])

func _ready() -> void:
	add_to_group("showcase_reset")
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Earthfall"),false)
	EventBus.axe_swung.connect(_swing)
	EventBus.hammer_caught.connect(_catch)
	EventBus.heavy_impact_landed.connect(_impact)
	EventBus.distant_thunder.connect(_thunder)
	super()

func _swing() -> void:
	state_lock.lock()
	pending_swing = true
	state_lock.unlock()

func _catch() -> void:
	state_lock.lock()
	pending_catch = true
	state_lock.unlock()

func _impact(_point: Vector3, strength: float) -> void:
	_thunder(strength)

func _thunder(strength: float) -> void:
	state_lock.lock()
	pending_boom = maxf(pending_boom,clampf(strength,0.0,1.3))
	state_lock.unlock()

func _process(_delta: float) -> void:
	if not get_tree().paused and Input.is_action_just_pressed("mute_storm"):
		muted = not muted
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Earthfall"),muted)
	var drive := 0.0
	if is_instance_valid(player) and player.flying:
		drive = clampf(player.velocity.length()/45.0,0,1)
	for enemy in get_tree().get_nodes_in_group("invaders"):
		if enemy.role == &"WALKER":
			drive = 1.0
			break
	state_lock.lock()
	drive_target = drive
	wind_target = clampf(player.velocity.length()/28.0,0,1)
	beam_target = 1.0 if player.weapons.axe.beam.visible else 0.0
	state_lock.unlock()

func _fill_buffer() -> void:
	var count := mini(stems[0].get_frames_available(),mini(stems[1].get_frames_available(),stems[2].get_frames_available()))
	if count == 0:
		return
	state_lock.lock()
	if reset_pending:
		clear_transients = true
		pending_catch = false
		pending_swing = false
		pending_boom = 0.0
		reset_pending = false
	if not clear_transients:
		if pending_catch and catch_age > 0.30:
			catch_age = 0.0
		if pending_swing and swing_age > 0.38:
			swing_age = 0.0
		if pending_boom > 0.0:
			for i in VOICES:
				if boom_ages[i] >= 3.0:
					boom_ages[i] = 0.0
					boom_strengths[i] = pending_boom
					break
		pending_catch = false
		pending_swing = false
		pending_boom = 0.0
	var wind := wind_target
	var beam := beam_target
	var drive := drive_target
	state_lock.unlock()

	for i in count:
		sample_clock += DT
		catch_age += DT
		swing_age += DT
		wind_level = lerpf(wind_level,wind,DT*5.0)
		beam_level = lerpf(beam_level,beam,DT*20.0)
		envelope = lerpf(envelope,drive,DT*2.0)
		var noise := random.randf_range(-1,1)
		wind_filter = lerpf(wind_filter,noise,0.08)
		thunder_filter = lerpf(thunder_filter,noise,0.018)
		var sfx := _impact_sample(noise)
		var ambience := wind_filter * (0.19 + wind_level*0.5) + thunder_filter*0.24 + sin(sample_clock*TAU*38.0)*0.018
		var beat := fmod(sample_clock*2.8,1.0)
		var chord := sin(TAU*sample_clock*73.42) + sin(TAU*sample_clock*110.0)*0.55 + sin(TAU*sample_clock*146.97)*0.35
		var music := chord*envelope*0.21*sin(PI*beat)*exp(-beat*2.0)
		stems[0].push_frame(Vector2(sfx,sfx*0.97))
		stems[1].push_frame(Vector2(ambience,ambience-wind_filter*0.05))
		stems[2].push_frame(Vector2(music,music))

func _impact_sample(noise: float) -> float:
	var clank := (sin(catch_age*TAU*431.0)+sin(catch_age*TAU*713.0)*0.5+sin(catch_age*TAU*1193.0)*0.25)*exp(-catch_age*12.0)*0.24
	clank += noise*exp(-catch_age*110.0)*0.25
	clank *= smoothstep(0.0,0.003,catch_age)
	var sweep := (wind_filter*1.6 + 0.09*sin(TAU*swing_age*(420.0-510.0*swing_age))) * swing_age*28.0*exp(-swing_age*11.0)
	var crackle := (noise*0.12+sin(sample_clock*TAU*110.0)*0.035)*beam_level
	var boom := 0.0
	for i in VOICES:
		var age := boom_ages[i]
		if age >= 3.0:
			continue
		age += DT
		boom_ages[i] = age
		var tail := (thunder_filter*2.5+sin(age*TAU*(48.0-8.0*minf(age,2.0))))*exp(-age*1.8)*0.30
		var crack := noise * exp(-age*33.0) * 0.29
		boom += (tail+crack)*boom_strengths[i]*smoothstep(0.0,0.006,age)*(1.0-smoothstep(2.8,3.0,age))
	transient_gain = move_toward(transient_gain,0.0 if clear_transients else 1.0,DT*38.0)
	if clear_transients and transient_gain == 0.0:
		boom_ages.fill(4.0)
		catch_age = 10.0
		swing_age = 10.0
		clear_transients = false
	return tanh((clank+sweep+boom+crackle)*0.85)*transient_gain

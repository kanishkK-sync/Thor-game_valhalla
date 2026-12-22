extends Node3D
## Real-time cinematic clock. All physics queries run on physics ticks.
const DURATION := 650
var active := false
var strikes := 0
var start_ms: int
var suspended_at: int = -1
var orbit := Camera3D.new()
var zone: Vector3
var targets: Array[Node] = []
var columns: Array[Node3D] = []
@onready var hero: CharacterBody3D = get_parent()

func _ready() -> void:
	add_child(orbit)
	orbit.top_level = true
	orbit.near = 0.075

func activate() -> bool:
	if active or hero.weapons.storm.charge < 1.0:
		return false
	active = true
	strikes = 0
	hero.weapons.hit_stop_until = 0
	start_ms = Time.get_ticks_msec()
	suspended_at = -1
	Engine.time_scale = 0.32
	orbit.global_transform = hero.camera.global_transform
	orbit.fov = hero.camera.fov
	orbit.make_current()
	zone = hero.weapons.aim_target()
	if zone.distance_to(hero.global_position) > 65:
		zone = hero.global_position + hero.aim_direction().slide(Vector3.UP).normalized() * 14
	targets = get_tree().get_nodes_in_group("invaders")
	targets.sort_custom(func(a,b): return zone.distance_squared_to(a.global_position) < zone.distance_squared_to(b.global_position))
	return true

func _physics_process(_delta: float) -> void:
	if not active:
		return
	var elapsed := Time.get_ticks_msec() - start_ms
	while strikes < 5 and elapsed >= strikes * 115:
		var point := zone
		if strikes > 0:
			point += Vector3.RIGHT.rotated(Vector3.UP, strikes * PI/2) * 5
			while not targets.is_empty():
				var unit: Node = targets.pop_front()
				if is_instance_valid(unit) and not unit.dead and unit.global_position.distance_to(hero.global_position) < 70:
					point = unit.global_position
					break
		_strike(point)
		strikes += 1
	if elapsed >= DURATION:
		cancel()
		hero.weapons.storm.add_charge(-1.0)
	else:
		_frame_orbit(elapsed)

func _frame_orbit(elapsed: int) -> void:
	var t := clampf(float(elapsed) / DURATION, 0, 1)
	var blend := sin(PI*t)
	var focus := hero.global_position + Vector3.UP * 1.2
	var offset := Vector3(0,2.6,5).rotated(Vector3.UP, hero.rotation.y + lerpf(-1.1,0.28,t))
	var view := Transform3D(Basis.IDENTITY,focus + offset).looking_at(focus + (zone-focus).limit_length(12)*0.16)
	var frame: Transform3D = hero.camera.global_transform.interpolate_with(view,blend)
	frame.origin = hero.clear_camera_path(frame.origin + frame.basis * Vector3(sin(t*101)*0.034*blend,cos(t*137)*0.025*blend,0.0))
	orbit.global_transform = frame
	orbit.fov = hero.camera.fov + 13 * blend

func suspend() -> void:
	if active and suspended_at < 0:
		suspended_at = Time.get_ticks_msec()

func resume() -> void:
	if active and suspended_at >= 0:
		start_ms += Time.get_ticks_msec() - suspended_at
		suspended_at = -1
		Engine.time_scale = 0.32

func _strike(point: Vector3) -> void:
	var arena := hero.get_parent()
	var column := make_column(arena,point)
	columns.append(column)
	CombatEffects.blast(hero,point,11,3900,&"bifrost")
	CombatEffects.mark_below(arena,point,5.2,65)
	CombatEffects.impact_flash(arena,point)
	CombatEffects.spark(arena,point,3)
	EventBus.heavy_impact_landed.emit(point,0.95)

func make_column(arena: Node3D, point: Vector3) -> Node3D:
	var column := Node3D.new()
	arena.add_child(column)
	column.add_to_group("transient_vfx")
	column.global_position = point - Vector3.UP*2
	for i in range(3):
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/bifrost_beam.gdshader")
		mat.set_shader_parameter("layer",float(i))
		var shaft := ProceduralGeometry.rod(column,Vector3.ZERO,Vector3.UP*115,0.45+i*0.87,mat)
		shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var fade := shaft.create_tween().set_ignore_time_scale(true)
		fade.tween_method(func(value: float): mat.set_shader_parameter("power",value),1.0,0.0,0.19 if strikes else 0.62)
	# Thin branching leaders surround the spectral core.
	var arc := CombatEffects.material(Color("8ceaff"),4.0)
	arc.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	arc.distance_fade_min_distance = 1.5
	arc.distance_fade_max_distance = 5.5
	for branch in 3:
		var axis := Vector3.RIGHT.rotated(Vector3.UP,branch*TAU/3.0 + strikes)
		var tip := axis*2.2 + Vector3.UP*1.9
		for segment in 8:
			var end := axis*(2.5+sin(segment*4.3+branch)) + Vector3.UP*(3.5+segment*1.7)
			var bolt := ProceduralGeometry.rod(column,tip,end,0.032,arc)
			bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			tip = end
	var flicker := column.create_tween().set_ignore_time_scale(true)
	flicker.tween_property(arc,"emission_energy_multiplier",0.0,0.12)
	flicker.tween_callback(_hide_leaders.bind(column))
	return column

func _hide_leaders(column: Node3D) -> void:
	for i in range(3,column.get_child_count()):
		column.get_child(i).hide()

func cancel() -> void:
	if not active:
		return
	Engine.time_scale = 1.0
	active = false
	suspended_at = -1
	targets.clear()
	for column in columns:
		if is_instance_valid(column):
			column.queue_free()
	columns.clear()
	if hero.camera.is_inside_tree():
		hero.camera.make_current()

func _exit_tree() -> void:
	if active:
		Engine.time_scale = 1.0

extends Node3D
## Procedural storm arena with bounded weather, reflections, and alien waves.
@export var exploration := false
@export var ground_surface: ShaderMaterial
@export var rooftop_surface: ShaderMaterial
@export var storm_shader: Shader
@export var facade_surface: ShaderMaterial
var lens := ShaderMaterial.new()
var shafts := PackedVector4Array()
var next_flash := 3
var pulse_start := -1000
var environment: Environment
var sun: DirectionalLight3D
var rain: GPUParticles3D
@export var use_saved_graphics := false

func _impact(point: Vector3, strength: float) -> void:
	if strength < 0.8:
		return
	pulse_start = Time.get_ticks_msec()
	shafts[next_flash] = Vector4(point.x,point.y-1,point.z,1.9)
	next_flash = 3+(next_flash-2)%5

func reset_showcase() -> void:
	shafts.fill(Vector4.ZERO)
	next_flash = 3
	pulse_start = -1000
	var flash_pool := get_node_or_null("CombatFlashPool")
	if flash_pool:
		for lamp in flash_pool.get_children():
			if lamp.has_meta("fade"):
				lamp.get_meta("fade").kill()
			lamp.hide()
		flash_pool.set_meta("next_slot",0)

func _process(delta: float) -> void:
	var t := (Time.get_ticks_msec()-pulse_start)/220.0
	lens.set_shader_parameter("trauma",1.0-smoothstep(0,1,t))
	var i := 0
	for beacon in get_tree().get_nodes_in_group("relays"):
		if i >= 3:
			break
		var p: Vector3 = beacon.global_position
		shafts[i] = Vector4(p.x,p.y+3,p.z,0.85 if beacon.is_in_group("liberated") else -0.85)
		i += 1
	for j in range(3,8):
		shafts[j].w = maxf(0,shafts[j].w-delta*5.0)
	ground_surface.set_shader_parameter("shafts",shafts)

var closing: bool = false

func _ready() -> void:
	get_tree().auto_accept_quit = false
	shafts.resize(8)
	add_to_group("showcase_reset")
	EventBus.heavy_impact_landed.connect(_impact)
	var grading := CanvasLayer.new()
	grading.layer = 0
	add_child(grading)
	var overlay := ColorRect.new()
	grading.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lens.shader = preload("res://shaders/storm_lens.gdshader")
	overlay.material = lens
	var mist := FogVolume.new()
	mist.size = Vector3(220,10,52)
	mist.position = Vector3(0,0.5,-98)
	var fog := ShaderMaterial.new()
	fog.shader = preload("res://shaders/sea_mist.gdshader")
	mist.material = fog
	add_child(mist)
	environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var atmosphere := ShaderMaterial.new()
	atmosphere.shader = storm_shader
	sky.sky_material = atmosphere
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	sky.process_mode = Sky.PROCESS_MODE_REALTIME
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_sky_contribution = 0.0
	environment.ambient_light_color = Color(0.45,0.6,0.8)
	environment.ambient_light_energy = 0.35
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	environment.glow_enabled = true
	environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	environment.glow_intensity = 0.19
	environment.glow_hdr_scale = 1.1
	environment.glow_hdr_luminance_cap = 6.0
	environment.tonemap_exposure = 1.14
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 1.045
	environment.glow_hdr_threshold = 1.6
	environment.ssao_enabled = true
	environment.ssao_radius = 1.15
	environment.ssao_intensity = 0.88
	environment.ssao_detail = 0.25
	environment.ssr_enabled = true
	environment.ssr_max_steps = 48
	environment.volumetric_fog_enabled = true
	environment.volumetric_fog_density = 0.008
	environment.volumetric_fog_length = 70
	environment.volumetric_fog_albedo = Color(0.65,0.72,0.8)
	environment.volumetric_fog_anisotropy = 0.3
	environment.fog_enabled = true
	environment.fog_density = 0.0015
	environment.fog_sky_affect = 0.15
	environment.fog_light_color = Color(0.35,0.43,0.5)
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35,-35,0)
	sun.light_color = Color(0.6,0.75,1)
	sun.shadow_enabled = true
	sun.shadow_bias = 0.08
	sun.shadow_normal_bias = 1.25
	sun.directional_shadow_max_distance = 80
	add_child(sun)
	if use_saved_graphics:
		Settings.changed.connect(apply_graphics)
		apply_graphics()
	$Player/WeaponManager.storm.bind_weather(environment, sun)
	make_block("Asphalt", Vector3(0,-0.5,0), Vector3(200,1,200), ground_surface)
	var concrete: Material = facade_surface
	var rooftop: Material = facade_surface
	var sandstone := CombatEffects.material(Color(0.35,0.29,0.23))

	make_building("WestTower", Vector3(-16, 6, -15), Vector3(9, 12, 12), concrete)
	make_building("EastTower", Vector3(17, 9, -24), Vector3(12, 18, 10), concrete)
	make_building("PinWall", Vector3(0, 3, -19), Vector3(12, 6, 1.5), concrete)
	make_building("LowRoof", Vector3(9, 1.5, -7), Vector3(6, 3, 6), rooftop)
	make_building("MidRoof", Vector3(12, 3.5, 6), Vector3(6, 7, 7), rooftop)
	make_building("HighRoof", Vector3(-9, 5, 12), Vector3(8, 10, 8), rooftop)
	make_building("WestLedge", Vector3(-7, 1, -5), Vector3(4, 2, 4), facade_surface)
	make_building("NorthTower", Vector3(-4, 12, -36), Vector3(10, 24, 10), concrete)
	for side in [-1.0,1.0]:
		for i in range(4):
			var height := 12.0 + (i % 3)*6.0
			make_building("HarborBlock",Vector3(side*58,height*0.5,-58+i*36),Vector3(18,height,22),concrete)
	make_pillar(Vector3(-7, 3, -11), 6, sandstone)
	make_pillar(Vector3(6, 4, -28), 8, sandstone)
	if exploration:
		# A short landing pier beyond the sea wall, aligned with the flight lane.
		make_block("Pier", Vector3(35,3,-236), Vector3(32,10,76), rooftop_surface)
		for side in [-1, 1]:
			var edge := Vector3(35 + side * 15,8.08,-236)
			make_block("Edge", edge, Vector3(0.4,0.16,76), sandstone)
			var signal_light := CombatEffects.material(Color(0.15,0.9,1.0), 2.0)
			for z in [-270,-236,-202]:
				make_block("Guide", Vector3(edge.x,9,z), Vector3(0.35,2,0.35), signal_light)
	else:
		var spawner := SiegeSpawner.new()
		spawner.name = "SiegeSpawner"
		spawner.scope = self
		spawner.reset_player = $Player
		add_child(spawner)
	add_rain()
	CityDetail.district(self)
	var props := StreetDetailPopulator.new()
	props.name = "StreetDetails"
	props.include_relays = not exploration
	add_child(props)
	var audio := preload("res://audio/storm_audio_director.gd").new()
	audio.name = "AudioDirector"
	add_child(audio)

func apply_graphics() -> void:
	Settings.apply_graphics(get_viewport(),environment,sun)

func make_block(label: String, point: Vector3, size: Vector3, surface: Material) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = point
	body.collision_layer = 1
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = surface
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func make_pillar(point: Vector3, height: float, surface: Material) -> void:
	var body := StaticBody3D.new()
	body.position = point
	var visual := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.height = height
	mesh.top_radius = 0.9
	mesh.bottom_radius = 0.9
	visual.mesh = mesh
	visual.material_override = surface
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = height
	shape.radius = 0.9
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func add_rain() -> void:
	rain = GPUParticles3D.new()
	rain.amount = 3400
	rain.preprocess = 1.5
	rain.lifetime = 1.8
	rain.visibility_aabb = AABB(Vector3(-30,-10,-30),Vector3(60,45,60))
	rain.position.y = 15
	rain.fixed_fps = 60
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(22,2,22)
	process.direction = Vector3(0.1,-1,0.05)
	process.spread = 2
	process.particle_flag_align_y = true
	process.initial_velocity_min = 18
	process.initial_velocity_max = 22
	process.gravity = Vector3(0,-3,0)
	rain.process_material = process
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.021,0.38)
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://shaders/rain_streak.gdshader")
	mesh.material = surface
	rain.draw_pass_1 = mesh
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	$Player.add_child(rain)

func make_building(label: String, point: Vector3, size: Vector3, surface: Material) -> void:
	CityDetail.building(self,label,point,size,surface,rooftop_surface)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not closing:
		closing = true
		$AudioDirector.stop_audio()
		# Allow Godot 4.4's asynchronous audio-server fade-out to release playback.
		await get_tree().create_timer(0.15,true,false,true).timeout
		get_tree().quit()

extends Node3D
## Keep the original Quay backbone. The two outer districts stream in both axes.
var promenade := preload("res://world/promenade.gd").new()
var districts := preload("res://world/district_stream.gd").new()
const Kit = preload("res://world/quay_kit.gd")
var closing := false
var water := ShaderMaterial.new()
var environment := Environment.new()
var sun := DirectionalLight3D.new()
var meshes := {}
var port_finish := ShaderMaterial.new()
var resident := {}
var jobs := {}
var activations := 0
var evictions := 0
var worst_activation_us := 0
var street_font := SystemFont.new()
var window_choice := 0
var launch_size: Vector2i
var launch_mode: int

func _ready() -> void:
	street_font.font_names = PackedStringArray(["Bahnschrift","Segoe UI"])
	launch_size = get_window().size
	launch_mode = get_window().mode
	lighting()
	make_materials()
	var archive := preload("res://world/archive.gd").new()
	archive.name = "Archive"
	add_child(archive)
	for id in range(Kit.FIRST,Kit.LAST+1):
		var kit := Kit.new()
		kit.base(id)
		var body := StaticBody3D.new()
		body.name = "Quay%d" % id
		add_child(body)
		for box in kit.solids:
			var shape := BoxShape3D.new()
			shape.size = box.size
			var collision := CollisionShape3D.new()
			collision.shape = shape
			collision.position = box.get_center()
			body.add_child(collision)
		batch(kit,body)
	districts.name = "DistrictStream"
	add_child(districts)
	add_child(promenade)
	# Warm the first view before the title appears.
	for id in [-1,0,1]:
		var kit := Kit.new()
		kit.detail(id)
		activate(id,kit)
	var ocean := PlaneMesh.new()
	ocean.size = Vector2(6400,6400)
	var surface := MeshInstance3D.new()
	surface.mesh = ocean
	surface.position.y = -2.3
	surface.material_override = water
	add_child(surface)

func lighting() -> void:
	water.shader = preload("res://shaders/quay_water.gdshader")
	var sky := Sky.new()
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = preload("res://shaders/quay_day.gdshader")
	sky_mat.set_shader_parameter("cloud_panorama",preload("res://world/materials/kloofendal_48d_partly_cloudy_puresky_2k.hdr"))
	sky.sky_material = sky_mat
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = .53
	environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	environment.tonemap_exposure = 1.13
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 1.105
	environment.adjustment_saturation = 1.05
	environment.fog_enabled = true
	environment.fog_light_color = Color("a3bac3")
	environment.fog_light_energy = .65
	environment.fog_density = .00143
	environment.fog_sky_affect = .04
	environment.fog_sun_scatter = .058
	environment.volumetric_fog_density = .00018
	environment.volumetric_fog_length = 84
	environment.volumetric_fog_anisotropy = .42
	environment.glow_enabled = true
	environment.glow_intensity = .024
	environment.ssao_radius = .68
	environment.ssao_intensity = 1.85
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	sun.light_color = Color("ffe4c6")
	sun.light_energy = 2.65
	sun.shadow_enabled = true
	sun.directional_shadow_blend_splits = true
	sun.shadow_normal_bias = .87
	add_child(sun)
	sun.look_at(Vector3(.48,-1.075,.84))
	Settings.changed.connect(apply_graphics)
	apply_graphics()

func apply_graphics() -> void:
	Settings.apply_graphics(get_viewport(),environment,sun)
	environment.ssao_intensity = 1.38
	var prefs := Settings.values
	if prefs.ultra:
		get_viewport().msaa_3d = Viewport.MSAA_4X
		environment.ssr_max_steps = 72
		sun.directional_shadow_max_distance = 135
	if prefs.shadows:
		sun.directional_shadow_max_distance = 43 if prefs.shadows==1 else 105
	if prefs.scale:
		get_viewport().scaling_3d_scale = [0.0,.75,.9,1.0][prefs.scale]
	if prefs.reflections:
		environment.ssr_enabled = prefs.reflections==2
	if prefs.effects:
		environment.volumetric_fog_enabled = prefs.effects==2
		environment.ssao_enabled = prefs.effects==2
	environment.glow_enabled = prefs.effects!=1
	var simple: bool = prefs.effects==1 or (prefs.graphics_preset==2 and prefs.effects==0)
	if meshes.has("crown"):
		meshes.crown.material.set_shader_parameter("transmission",0. if simple else .22)
		meshes.asphalt.material.set_shader_parameter("dampness",0. if simple else 1.)
	water.set_shader_parameter("chop",0. if simple else 1.)
	environment.sky.sky_material.set_shader_parameter("coast",not simple)
	var finishes: Array = $Player.imported_hero.get_meta("finishes",[]) if $Player.imported_hero else []
	for finish: StandardMaterial3D in finishes:
		finish.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if prefs.texture_filter else BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if prefs.window==window_choice or DisplayServer.get_name()=="headless":
		return
	window_choice = prefs.window
	var window := get_window()
	if window_choice==4:
		window.mode = Window.MODE_FULLSCREEN
	else:
		window.mode = launch_mode if window_choice==0 else Window.MODE_WINDOWED
		if window.mode==Window.MODE_WINDOWED:
			window.size = [launch_size,Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)][window_choice]
			window.move_to_center()

func make_materials() -> void:
	port_finish.shader = preload("res://shaders/port_kit.gdshader")
	var samples := preload("res://world/PortKit.glb").instantiate()
	for sample: MeshInstance3D in samples.find_children("*","MeshInstance3D",true,false):
		meshes[String(sample.name)] = sample.mesh
	samples.free()
	for style in ["wall","matte","lit","round","glass","crown","asphalt","roof","quay"]:
		var mesh: PrimitiveMesh = BoxMesh.new()
		if style == "round":
			var tank := CylinderMesh.new()
			tank.height = 1
			tank.radial_segments = 16
			tank.rings = 1
			mesh = tank
		if style == "crown":
			var crown := SphereMesh.new()
			crown.height = 1
			crown.radial_segments = 9
			crown.rings = 5
			mesh = crown
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = .21 if style == "glass" else .68
		mat.metallic = .55 if style == "glass" else .08
		if style == "lit":
			mat.emission_enabled = true
			mat.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
			mat.emission = Color.WHITE
			mat.emission_energy_multiplier = 2.5
		mesh.material = mat
		if style == "wall" or style == "asphalt":
			var shader_mat := ShaderMaterial.new()
			shader_mat.shader = preload("res://shaders/quay_facade.gdshader") if style == "wall" else preload("res://shaders/quay_road.gdshader")
			if style == "wall":
				shader_mat.set_shader_parameter("brick",preload("res://world/materials/brick_wall_001_diffuse_1k.jpg"))
				shader_mat.set_shader_parameter("brick_n",preload("res://world/materials/brick_wall_001_nor_gl_1k.jpg"))
				shader_mat.set_shader_parameter("brick_r",preload("res://world/materials/brick_wall_001_rough_1k.jpg"))
			if style == "asphalt":
				shader_mat.set_shader_parameter("aggregate",preload("res://world/materials/asphalt_02_diff_1k.jpg"))
				shader_mat.set_shader_parameter("relief",preload("res://world/materials/asphalt_02_nor_gl_1k.jpg"))
				shader_mat.set_shader_parameter("wear",preload("res://world/materials/asphalt_02_rough_1k.jpg"))
			mesh.material = shader_mat
		if style == "quay":
			var stone := ShaderMaterial.new()
			stone.shader = preload("res://shaders/quay_paving.gdshader")
			stone.set_shader_parameter("concrete",preload("res://world/materials/concrete_wall_004_diff_1k.jpg"))
			stone.set_shader_parameter("trowel",preload("res://world/materials/concrete_wall_004_nor_gl_1k.jpg"))
			stone.set_shader_parameter("porosity",preload("res://world/materials/concrete_wall_004_rough_1k.jpg"))
			mesh.material = stone
		if style == "roof":
			var panels := ShaderMaterial.new()
			panels.shader = preload("res://shaders/quay_roof.gdshader")
			mesh.material = panels
		if style == "crown":
			var leaves := ShaderMaterial.new()
			leaves.shader = preload("res://shaders/foliage.gdshader")
			mesh.material = leaves
		meshes[style] = mesh

func batch(kit: Kit, parent: Node3D) -> void:
	for style in kit.groups:
		var items: Array = kit.groups[style]
		var data := MultiMesh.new()
		data.transform_format = MultiMesh.TRANSFORM_3D
		data.use_colors = true
		data.mesh = meshes[style]
		data.instance_count = items.size()
		if kit.buffers.has(style) and not data.mesh is ArrayMesh:
			# A streamed batch is immutable. Supply its CPU bounds before
			# upload so culling never needs to read transforms back.
			data.custom_aabb = kit.buffer_bounds[style]
			data.buffer = kit.buffers[style]
		else:
			for i in items.size():
				data.set_instance_transform(i,items[i][0])
				data.set_instance_color(i,items[i][1])
		var visual := MultiMeshInstance3D.new()
		visual.multimesh = data
		if data.mesh is ArrayMesh:
			visual.material_override = port_finish
			visual.visibility_range_end = 174 if style in ["Louvre","Terrace","Foundry","Condenser"] else 148
			visual.visibility_range_end_margin = 18
		if style in ["lit","asphalt"]:
			visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(visual)
	for shop in kit.signs:
		var text := Label3D.new()
		text.text = shop[2]
		text.position = shop[0]
		text.rotation.y = shop[1]
		text.font = street_font
		text.outline_size = 2
		text.modulate = Color("ffdfad")
		text.font_size = 54
		text.pixel_size = .013
		text.visibility_range_end = 100
		parent.add_child(text)

func activate(id: int, kit: Kit) -> void:
	var begin := Time.get_ticks_usec()
	var strip := Node3D.new()
	strip.name = "Detail%d" % id
	batch(kit,strip)
	add_child(strip)
	resident[id] = strip
	activations += 1
	worst_activation_us = maxi(worst_activation_us,Time.get_ticks_usec()-begin)

func _process(_delta: float) -> void:
	var z: float = $Player.global_position.z
	if not $Player.global_position.is_finite():
		return
	var lateral := maxf(0.,absf($Player.global_position.x)-180.)
	for id: int in resident.keys():
		if lateral>185 or absf(z-id*Kit.SPAN) > 2.32*Kit.SPAN:
			resident[id].queue_free()
			resident.erase(id)
			evictions += 1
	for id: int in jobs.keys():
		var job: Dictionary = jobs[id]
		if WorkerThreadPool.is_task_completed(job.task):
			WorkerThreadPool.wait_for_task_completion(job.task)
			jobs.erase(id)
			if lateral<160 and absf(z-id*Kit.SPAN) < 2.2*Kit.SPAN:
				activate(id,job.kit)
			break
	var nearest := roundi(z/Kit.SPAN)
	for offset in [0,-1,1,-2,2]:
		var id: int = nearest+offset
		if id<Kit.FIRST or id>Kit.LAST or jobs.has(id) or resident.has(id):
			continue
		if lateral<160 and absf(z-id*Kit.SPAN) < 1.8*Kit.SPAN and jobs.size()<2:
			var kit := Kit.new()
			jobs[id] = {"kit":kit, "task":WorkerThreadPool.add_task(kit.detail.bind(id))}

func _exit_tree() -> void:
	for job in jobs.values():
		WorkerThreadPool.wait_for_task_completion(job.task)
	jobs.clear()

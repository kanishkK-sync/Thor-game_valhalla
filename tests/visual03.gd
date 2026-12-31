extends "res://tests/breakwater.gd"
## Fixed 60 Hz contact sheet and motion capture. Exclude readbacks from profiling.
var film := false
var number := 0
var inspection := Camera3D.new()

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
		film = film or arg=="--movie"
	viewport = get_viewport().get_viewport_rid()
	trace = FileAccess.open(output.path_join("visual.log"),FileAccess.WRITE)
	capture = true
	game = preload("res://core/breakwater.tscn").instantiate()
	add_child(game)
	hero = game.player
	for a in InputMap.get_actions():
		if not String(a).begins_with("ui_"):
			InputMap.action_erase_events(a)
	hero.set_process_unhandled_input(false)
	var sky: Sky = game.arena.environment.sky
	if sky.sky_material is ShaderMaterial:
		var dome: Texture2D = sky.sky_material.get_shader_parameter("cloud_panorama")
		if dome:
			var sample := dome.get_image()
			if sample.is_compressed():
				sample.decompress()
			print("SKY ",sample.get_size()," ",sample.get_pixel(sample.get_width()/2,sample.get_height()/4))
	await frames(50)
	var mapped := 0
	var coated := 0
	for mat: StandardMaterial3D in AssetLibrary.finishes.values():
		if mat.normal_enabled and mat.normal_texture and mat.roughness_texture:
			mapped += 1
		if mat.clearcoat_enabled:
			coated += 1
	print("K3 mapped=",mapped," coated=",coated," surfaces=",AssetLibrary.finishes.size())
	check(mapped==6 and coated==1,"six mapped suit surfaces and one coated shell")
	check(sky.sky_material.get_shader_parameter("cloud_panorama").get_width()==2048,"HDR panorama loaded")
	var dusk := "--op02-light" in OS.get_cmdline_user_args()
	if dusk:
		# Cross-check geometry with the exact earlier sky, grade and key light.
		var original := ShaderMaterial.new()
		original.shader = preload("res://shaders/afterglow.gdshader")
		sky.sky_material = original
		var env: Environment = game.arena.environment
		env.ambient_light_energy = .45
		env.tonemap_exposure = 1.04
		env.adjustment_contrast = 1.10
		env.adjustment_saturation = 1.12
		env.fog_light_color = Color("7287ad")
		env.fog_density = .00152
		env.volumetric_fog_density = .00036
		env.glow_intensity = .12
		env.ssao_intensity = .73
		game.arena.sun.light_color = Color("ffd39b")
		game.arena.sun.light_energy = 2.15
		game.arena.sun.look_at(Vector3(.48,-.28,.84))
		await frames(35)
	await photo("title")
	game.title.root.hide()
	await frames(3)
	await photo("portrait")
	game.title.root.show()
	press("Settings")
	await frames(20)
	check(game.title.panel.get_global_rect().end.y<=get_viewport().get_visible_rect().size.y and game.title.panel.modulate.a>.99,"settings transition and vertical fit")
	await photo("settings")
	press("Display and camera")
	await frames(20)
	await photo("display")
	press("Back")
	press("Back")
	press("Explore")
	await ticks(65)
	await photo("street")
	game.pause()
	await frames(20)
	await photo("pause")
	game.resume()
	replaying = true
	add_child(inspection)
	game.hud.hide()
	if dusk:
		await view_at("visor",hero.position+Vector3(.36,1.59,-1.01),hero.position+Vector3(0,1.49,0),40)
	else:
		await view_at("visor",hero.position+Vector3(.36,1.605,-1.08),hero.position+Vector3(0,1.537,0),40)
	await view_at("corner",Vector3(1,2.4,5),Vector3(-13,3.6,-18),52)
	await view_at("lobby",Vector3(-6,1.65,-17),Vector3(-14,1.9,-22),52)
	await view_at("shop",Vector3(-3,1.64,2),Vector3(-13,2.8,18),58)
	await view_at("junction",Vector3(4.8,1.65,-46),Vector3(-6,5,-90),64)
	await view_at("district",Vector3(39,106,17),Vector3(-55,6,-110),63)
	hero.camera.current = true
	game.hud.show()
	await ticks(12)
	Input.action_press("move_forward",lerpf(InputMap.action_get_deadzone("move_forward"),1.0,1.6/7))
	await sequence(44)
	await photo("walk")
	Input.action_press("move_forward")
	Input.action_press("sprint")
	await sequence(44)
	check(hero.imported_hero.playback.get_current_node()==&"sprint","sprint on replacement skin")
	await photo("sprint")
	await sequence(18)
	Input.action_press("jump")
	await sequence(3)
	Input.action_release("move_forward")
	Input.action_release("jump")
	hero.look(Vector2(0,.095))
	await sequence(72)
	check(hero.flying and hero.velocity.length()>45,"low flight at speed")
	check(hero.camera.fov>Settings.values.fov+5,"flight framing widens with speed")
	await photo("low")
	hero.look(Vector2(0,.68))
	await sequence(128)
	hero.look(Vector2(.18,-.98))
	await sequence(37)
	await photo("high")
	Input.action_release("sprint")
	Input.action_press("jump")
	await sequence(40)
	Input.action_release("jump")
	await fly_to(-3)
	await finish()

func view_at(label: String, eye: Vector3, aim: Vector3, angle: float) -> void:
	inspection.current = true
	inspection.fov = angle
	inspection.global_position = eye
	inspection.look_at(aim)
	await frames(18)
	await photo(label)

func sequence(count: int) -> void:
	for i in count:
		await ticks(1)
		if film and number%2==0:
			await RenderingServer.frame_post_draw
			var frame := get_viewport().get_texture().get_image()
			frame.resize(1280,720,Image.INTERPOLATE_BILINEAR)
			frame.save_jpg(output.path_join("f%04d.jpg"%[number/2]),.94)
		number += 1

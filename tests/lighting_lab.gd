extends "res://tests/breakwater.gd"
## Developer-only paired viewport measurements. Freeze simulation, not rendering.
var camera := Camera3D.new()

func sample(label: String) -> void:
	await frames(32)
	var timings := PackedFloat32Array()
	for i in 60:
		await RenderingServer.frame_post_draw
		var value := RenderingServer.viewport_get_measured_render_time_gpu(viewport)
		timings.append(value)
		trace.store_csv_line([label,str(i),str(value)])
	timings.sort()
	print("LAB ",label," ",timings[29]," ",timings[56])
	check(timings[0]>0,"GPU clock "+label)
	await photo(label)

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
	viewport = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport,true)
	trace = FileAccess.open(output.path_join("lighting.csv"),FileAccess.WRITE)
	capture = true
	game = preload("res://core/breakwater.tscn").instantiate()
	add_child(game)
	hero = game.player
	await frames(22)
	press("Explore")
	await ticks(44)
	get_tree().paused = true
	game.hud.hide()
	add_child(camera)
	camera.current = true
	camera.global_position = hero.position+Vector3(.61,1.45,-1.94)
	camera.look_at(hero.position+Vector3(-.61,1.29,0))
	camera.fov = 55
	var arena: Node = game.arena
	var env: Environment = arena.environment
	var sun: DirectionalLight3D = arena.sun
	var road: ShaderMaterial = arena.meshes.asphalt.material
	var wall: ShaderMaterial = arena.meshes.wall.material
	var leaves: ShaderMaterial = arena.meshes.crown.material
	var sea: ShaderMaterial = arena.water
	var plate: StandardMaterial3D
	for mat: StandardMaterial3D in AssetLibrary.finishes.values():
		if mat.clearcoat_enabled:
			plate = mat
	await sample("portrait")
	plate.clearcoat_enabled = false
	await sample("bare")
	plate.clearcoat_enabled = true
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bbcbdc")
	await sample("flat_light")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	await sample("portrait_end")
	camera.global_position = Vector3(4.5,1.33,-44)
	camera.look_at(Vector3(-1,4.1,-72))
	camera.fov = 67
	await sample("street")
	var splits := sun.directional_shadow_mode
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	await sample("one_shadow")
	sun.directional_shadow_mode = splits
	env.ssr_enabled = false
	await sample("sky_only")
	env.ssr_enabled = true
	leaves.set_shader_parameter("transmission",0.)
	await sample("opaque")
	leaves.set_shader_parameter("transmission",.22)
	road.set_shader_parameter("dampness",0.)
	await sample("dry")
	road.set_shader_parameter("dampness",1.)
	var asphalt := road.shader
	var brick := wall.shader
	# Lab-only material variants. Remove the sampling instructions themselves.
	var simple := Shader.new()
	simple.code = asphalt.code.replace("texture(aggregate,q).rgb","vec3(.107)").replace("texture(wear,p.zx*.073).r",".5").replace("texture(wear,q).r",".5").replace("texture(relief,q).rgb","vec3(.5,.5,1.)")
	var plain := Shader.new()
	plain.code = brick.code.replace("texture(brick,uv).rgb","vec3(.27)").replace("texture(brick_r,uv).r",".5").replace("texture(brick_n,uv).rgb","vec3(.5,.5,1.)")
	road.shader = simple
	wall.shader = plain
	await sample("plain")
	road.shader = asphalt
	wall.shader = brick
	var height := Shader.new()
	height.code = asphalt.code.replace("vec3 tar=", """
	vec2 drift=(CAMERA_POSITION_WORLD.xz-p.xz)*.003/max(.25,CAMERA_POSITION_WORLD.y-p.y);
	float depth=0.;
	vec2 prev=q;
	float diff=texture(wear,q).r;
	float last=diff;
	for(int k=0;k<10;k++){
		if(diff<0.) break;
		prev=q;
		q-=drift*.1;
		depth+=.1;
		last=diff;
		diff=textureLod(wear,q,0.).r-depth;
	}
	q=mix(q,prev,clamp(-diff/max(.001,last-diff),0.,1.));
	vec3 tar=""")
	road.shader = height
	await sample("parallax")
	road.shader = asphalt
	await sample("street_end")
	var haze := MeshInstance3D.new()
	haze.mesh = QuadMesh.new()
	var screen := ShaderMaterial.new()
	screen.shader = Shader.new()
	screen.shader.code = """shader_type spatial;
	render_mode unshaded, cull_disabled, depth_draw_never;
	uniform sampler2D frame: hint_screen_texture,filter_linear;
	void fragment(){
		float strength=smoothstep(.5,.04,length(UV-.5));
		ALBEDO=texture(frame,SCREEN_UV+vec2(sin(UV.y*130.+TIME*8.),cos(UV.x*143.+TIME*3.))*.0023*strength).rgb;
	}"""
	haze.material_override = screen
	haze.scale = Vector3(9,3,1)
	add_child(haze)
	haze.position = Vector3(2,1.6,-51)
	await sample("distortion")
	haze.hide()
	var smoke := FogVolume.new()
	smoke.size = Vector3(4,8,4)
	smoke.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
	var fog := FogMaterial.new()
	fog.density = .39
	fog.albedo = Color("767882")
	fog.edge_fade = .64
	smoke.material = fog
	add_child(smoke)
	smoke.position = Vector3(3,4,-55)
	await sample("plume")
	smoke.hide()
	# Test a rigid object's projected translation using a second pass on
	# the actual mesh silhouette. No skeletal velocities or camera motion.
	var car := MeshInstance3D.new()
	car.mesh = arena.promenade.skins[1].mesh
	add_child(car)
	car.position = Vector3(3,.01,-50)
	car.rotation.y = -.96
	var paint := ShaderMaterial.new()
	paint.shader = Shader.new()
	paint.shader.code = "shader_type spatial; void fragment(){ALBEDO=COLOR.rgb;ROUGHNESS=.49;}"
	car.material_override = paint
	await sample("vehicle")
	var streak := ShaderMaterial.new()
	streak.shader = Shader.new()
	streak.shader.code = """shader_type spatial;
	render_mode unshaded,depth_draw_never;
	uniform sampler2D frame: hint_screen_texture,filter_linear;
	uniform vec2 velocity;
	void fragment(){
		vec3 sum=vec3(0.);
		for(int k=0;k<9;k++) sum+=texture(frame,SCREEN_UV+velocity*(float(k)/8.-.5)).rgb;
		ALBEDO=sum/9.;
	}"""
	var previous_center := car.position-car.basis.z*9.5/60.
	var motion := camera.unproject_position(car.position)-camera.unproject_position(previous_center)
	streak.set_shader_parameter("velocity",motion/get_viewport().get_visible_rect().size)
	paint.next_pass = streak
	await sample("rigid_blur")
	car.hide()
	env.volumetric_fog_density = .022
	env.volumetric_fog_anisotropy = .83
	await sample("shafts")
	env.volumetric_fog_density = .00018
	env.volumetric_fog_anisotropy = .42
	camera.position = Vector3(38,92,-352)
	camera.look_at(Vector3(-20,60,-516))
	await sample("bay")
	env.sky.sky_material.set_shader_parameter("coast",false)
	await sample("no_coast")
	env.sky.sky_material.set_shader_parameter("coast",true)
	env.fog_enabled = false
	env.volumetric_fog_enabled = false
	await sample("no_air")
	env.fog_enabled = true
	env.volumetric_fog_enabled = true
	sea.set_shader_parameter("chop",0.)
	await sample("flat_sea")
	sea.set_shader_parameter("chop",1.)
	await sample("bay_end")
	get_tree().paused = false
	await finish()

class_name CombatEffects
extends RefCounted
## Shared physics queries and short-lived procedural lightning effects.

static func material(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.35
	result.metallic = 0.5
	if glow > 0.0:
		result.emission_enabled = true
		result.emission = color
		result.emission_energy_multiplier = glow
	return result

static func blast(source: Node3D, center: Vector3, radius: float, force: float, attack: StringName = &"slam") -> void:
	var shape := SphereShape3D.new()
	shape.radius = radius
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, center)
	query.collision_mask = 4
	for hit: Dictionary in source.get_world_3d().direct_space_state.intersect_shape(query, 64):
		if hit.collider.has_method("smash"):
			hit.collider.smash(attack)
		var body := hit.collider as RigidBody3D
		if body == null or body.freeze:
			continue
		var offset := body.global_position - center
		var direction := (offset.normalized() + Vector3.UP * 0.7).normalized()
		CombatEffects.hit(body, direction * force * clampf(1.0 - offset.length() / radius, 0.2, 1.0), attack, center)
		body.apply_torque_impulse(Vector3(60, 0, 90))

static func spark(parent: Node3D, point: Vector3, scale_size: float = 1.0) -> void:
	if parent.get_tree().get_nodes_in_group("transient_vfx").size() >= 48:
		return
	emit_particles(parent,point,true,clampi(roundi(scale_size*5),3,16))

static func prepare_impact_lights(parent: Node3D) -> Node3D:
	var pool := parent.get_node_or_null("CombatFlashPool") as Node3D
	if not pool:
		pool = Node3D.new()
		pool.name = "CombatFlashPool"
		parent.add_child(pool)
		for i in range(6):
			var lamp := OmniLight3D.new()
			lamp.visible = false
			lamp.light_color = Color(0.48,0.79,1.0)
			lamp.omni_range = 7.5
			lamp.shadow_enabled = false
			pool.add_child(lamp)
	return pool

static func impact_flash(parent: Node3D, point: Vector3) -> void:
	var pool := prepare_impact_lights(parent)
	var slot := int(pool.get_meta("next_slot",0))
	pool.set_meta("next_slot",(slot+1)%pool.get_child_count())
	var lamp := pool.get_child(slot) as OmniLight3D
	var previous := lamp.get_meta("fade") as Tween if lamp.has_meta("fade") else null
	if previous:
		previous.kill()
	lamp.global_position = point+Vector3.UP*0.12
	lamp.light_energy = 3.0
	lamp.show()
	var fade := lamp.create_tween().set_ignore_time_scale(true)
	lamp.set_meta("fade",fade)
	fade.tween_property(lamp,"light_energy",0.0,0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade.tween_callback(lamp.hide)

static func hit(body: RigidBody3D, impulse: Vector3, attack: StringName = &"impact", origin: Vector3 = Vector3.ZERO) -> bool:
	if body.has_method("take_hit"):
		return body.take_hit(impulse,attack,origin)
	else:
		body.apply_central_impulse(impulse)
	return false

static func lightning_material() -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = preload("res://shaders/lightning_arc.gdshader")
	return result

static func trail(parent: Node3D, count: int = 24) -> GPUParticles3D:
	var particles := GPUParticles3D.new()
	particles.amount = count
	particles.lifetime = 0.35
	particles.trail_enabled = true
	particles.trail_lifetime = 0.22
	particles.fixed_fps = 30
	particles.visibility_aabb = AABB(Vector3(-25,-25,-25), Vector3(50,50,50))
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3.UP
	process.spread = 180
	process.initial_velocity_min = 0.2
	process.initial_velocity_max = 1.5
	process.gravity = Vector3.ZERO
	process.scale_min = 0.5
	process.scale_max = 1.0
	particles.process_material = process
	var ribbon := RibbonTrailMesh.new()
	ribbon.size = 0.085
	ribbon.sections = 8
	ribbon.section_segments = 3
	ribbon.curve = Curve.new()
	ribbon.curve.add_point(Vector2(0,0.9))
	ribbon.curve.add_point(Vector2(1,0.02))
	var surface := lightning_material()
	var gradient := Gradient.new()
	gradient.set_color(0, Color(0.2,0.8,1,1))
	gradient.set_color(1, Color(0.1,0.4,1,0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = gradient
	process.color_ramp = ramp
	ribbon.material = surface
	particles.draw_pass_1 = ribbon
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(particles)
	return particles

static func shockwave(parent: Node3D, point: Vector3) -> void:
	impact_flash(parent,point)
	impact_debris(parent, point)
	scorch(parent, point)
	if parent.get_tree().get_nodes_in_group("transient_vfx").size() >= 48:
		return
	var root := Node3D.new()
	parent.add_child(root)
	root.add_to_group("transient_vfx")
	root.global_position = point + Vector3.UP * 0.15
	var ring := MeshInstance3D.new()
	var front := PlaneMesh.new()
	front.size = Vector2(2,2)
	ring.mesh = front
	var wave_surface := ShaderMaterial.new()
	wave_surface.shader = preload("res://shaders/shock_front.gdshader")
	ring.material_override = wave_surface
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ring)
	for angle in [0.0, PI * 0.5]:
		var pillar := MeshInstance3D.new()
		var card := QuadMesh.new()
		card.size = Vector2(1.45,18)
		pillar.mesh = card
		var arc := lightning_material()
		arc.set_shader_parameter("energy",1.55)
		pillar.material_override = arc
		pillar.position.y = 8
		pillar.rotation.y = angle
		pillar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(pillar)
	var particles := trail(root, 24)
	var ribbon := particles.draw_pass_1 as RibbonTrailMesh
	ribbon.size = 0.032
	(ribbon.material as ShaderMaterial).set_shader_parameter("energy",1.45)
	particles.one_shot = true
	var process := particles.process_material as ParticleProcessMaterial
	process.initial_velocity_min = 8
	process.initial_velocity_max = 16
	particles.explosiveness = 1
	var tween := root.create_tween().set_parallel(true)
	tween.tween_property(ring,"scale",Vector3(12,1,12),0.55)
	tween.tween_method(func(value: float) -> void: wave_surface.set_shader_parameter("fade",value),0.95,0.0,0.55)
	for child in root.get_children():
		if child is MeshInstance3D and child != ring:
			var surface: ShaderMaterial = child.material_override
			tween.tween_method(func(value: float) -> void: surface.set_shader_parameter("fade", value), 1.0, 0.0, 0.5)
	tween.chain().tween_callback(root.queue_free)


static func mark_below(parent: Node3D, point: Vector3, diameter: float, depth: float = 4.0) -> void:
	var query := PhysicsRayQueryParameters3D.create(point+Vector3.UP*0.4,point-Vector3.UP*depth,1)
	var ground := parent.get_world_3d().direct_space_state.intersect_ray(query)
	if not ground.is_empty() and ground.normal.y > 0.75:
		scorch(parent,ground.position,diameter)
		impact_debris(parent,ground.position+Vector3.UP*0.08)

static func landing(parent: Node3D, state: PhysicsDirectBodyState3D, incoming: Vector3, diameter: float) -> void:
	if incoming.y > -5.5:
		return
	for i in state.get_contact_count():
		if state.get_contact_collider_object(i) is StaticBody3D and state.get_contact_local_normal(i).y > 0.65:
			var point := state.get_contact_collider_position(i)
			CombatEffects.scorch.call_deferred(parent,point,diameter)
			CombatEffects.impact_debris.call_deferred(parent,point+Vector3.UP*0.07)
			break

static var ember_texture: ImageTexture
static var scorch_texture: ImageTexture

static func impact_debris(parent: Node3D, point: Vector3) -> void:
	if parent.get_tree().get_nodes_in_group("transient_vfx").size() > 44:
		return
	emit_particles(parent,point,true,22)
	emit_particles(parent,point,false,14)

# Reuse a single world-space burst across dives. The ring covers the same
# three metre radius and 180 sparks as the original twelve small emitters.
static func dive_ring(parent: Node3D) -> GPUParticles3D:
	var particles := make_particles(true, 180)
	var material := particles.process_material as ParticleProcessMaterial
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	material.emission_ring_axis = Vector3.UP
	material.emission_ring_height = 0.1
	material.emission_ring_radius = 3.0
	material.emission_ring_inner_radius = 2.95
	particles.top_level = true
	parent.add_child(particles)
	particles.global_position = Vector3(0, -300, 0)
	particles.restart()
	return particles

static func emit_particles(parent: Node3D, point: Vector3, sparks: bool, count: int) -> void:
	var particles := make_particles(sparks, count)
	parent.add_child(particles)
	particles.global_position = point
	particles.add_to_group("transient_vfx")
	particles.finished.connect(particles.queue_free)
	particles.emitting = true

static func make_particles(sparks: bool, count: int) -> GPUParticles3D:
	var particles := GPUParticles3D.new()
	particles.emitting = false
	particles.amount = count
	particles.one_shot = true
	particles.explosiveness = 1
	particles.lifetime = 0.32 if sparks else 1.1
	particles.visibility_aabb = AABB(Vector3(-7,-3,-7),Vector3(14,12,14))
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	particles.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
	var process := ParticleProcessMaterial.new()
	process.particle_flag_align_y = true
	if sparks:
		var stretch := CurveXYZTexture.new()
		var width := Curve.new()
		width.add_point(Vector2(0,1))
		width.add_point(Vector2(1,1))
		var length_curve := Curve.new()
		length_curve.add_point(Vector2(0,0.12))
		length_curve.add_point(Vector2(1,1))
		stretch.curve_x = width
		stretch.curve_y = length_curve
		stretch.curve_z = width
		process.scale_over_velocity_min = 0
		process.scale_over_velocity_max = 12
		process.scale_over_velocity_curve = stretch
	process.direction = Vector3.UP
	process.spread = 78
	process.gravity = Vector3(0,-13,0) if sparks else Vector3(0.6,0.5,0.2)
	process.initial_velocity_min = 4.0 if sparks else 0.35
	process.initial_velocity_max = 12.0 if sparks else 1.5
	process.scale_min = 0.65
	process.scale_max = 1.3
	var ramp := GradientTexture1D.new()
	ramp.gradient = Gradient.new()
	ramp.gradient.set_color(0,Color.WHITE)
	ramp.gradient.set_color(1,Color(1,1,1,0))
	process.color_ramp = ramp
	particles.process_material = process
	var chip := QuadMesh.new()
	chip.size = Vector2(0.011,0.18) if sparks else Vector2(0.018,0.035)
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://shaders/impact_particle.gdshader")
	surface.set_shader_parameter("ember",not sparks)
	surface.set_shader_parameter("metal",sparks and count == 22)
	chip.material = surface
	particles.draw_pass_1 = chip
	return particles

static func scorch(parent: Node3D, point: Vector3, diameter: float = 8.0) -> void:
	if scorch_texture == null:
		var image := Image.create(256,256,false,Image.FORMAT_RGBA8)
		var embers := Image.create(256,256,false,Image.FORMAT_RGBA8)
		for y in range(256):
			for x in range(256):
				var p := Vector2(x-128,y-128)/128.0
				var r := p.length()
				var angle := atan2(p.y,p.x)
				var bend := sin(r*18+angle*3)*0.65+sin(r*47-angle*7)*0.33
				var crack := pow(maxf(0.0,cos(angle*13.0+bend)),38.0)
				var heat := (0.6+0.4*sin(r*58+angle*13))*crack*smoothstep(0.02,0.2,r)*(1-smoothstep(0.36,0.94,r))
				embers.set_pixel(x,y,Color(heat,heat*0.34,heat*0.06,heat))
				var ash := clampf(1-r,0,1)*0.45
				var alpha := (ash+crack*0.7)*clampf((1-r)*8,0,1)
				image.set_pixel(x,y,Color(0.025,0.022,0.018,alpha))
		image.generate_mipmaps()
		embers.generate_mipmaps()
		ember_texture = ImageTexture.create_from_image(embers)
		scorch_texture = ImageTexture.create_from_image(image)
	var marks := parent.get_tree().get_nodes_in_group("scorch_marks")
	if marks.size() >= 16:
		marks[0].remove_from_group("scorch_marks")
		marks[0].queue_free()
	var decal := Decal.new()
	decal.texture_albedo = scorch_texture
	decal.texture_emission = ember_texture
	decal.emission_energy = 2.2
	decal.size = Vector3(diameter,0.48,diameter)
	decal.rotation.y = randf()*TAU
	decal.cull_mask = 1
	decal.distance_fade_enabled = true
	decal.distance_fade_begin = 45
	decal.distance_fade_length = 15
	parent.add_child(decal)
	decal.global_position = point
	decal.add_to_group("scorch_marks")
	var cooling := decal.create_tween()
	cooling.tween_property(decal,"emission_energy",0.0,2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	cooling.tween_interval(10.0)
	cooling.tween_property(decal,"modulate:a",0.0,2.0)
	cooling.tween_callback(decal.queue_free)


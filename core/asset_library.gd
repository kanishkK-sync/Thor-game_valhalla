class_name AssetLibrary
extends RefCounted
## Convention-based glTF loading with deterministic .gltf precedence and shared resources.
const KEYS: Array[String] = ["hero","alien_trooper","alien_drone","alien_mech","car","container"]
const EQUIPMENT := ["custom_mjolnir","custom_stormbreaker","sakaaran_shield"]
static var scenes: Dictionary = {}
static var paths: Dictionary = {}
static var scanned: bool = false

static func scan() -> void:
	if scanned:
		return
	scanned = true
	for key in KEYS + EQUIPMENT:
		var extensions := ["glb"] if key in EQUIPMENT else ["gltf","glb"]
		for extension in extensions:
			var path := "res://assets/models/%s.%s" % [key,extension]
			if ResourceLoader.exists(path):
				var scene := load(path) as PackedScene
				if scene:
					scenes[key] = scene
					paths[key] = path
					break

# Equipment is authored in metres, with its origin at the grip and +Y along the haft.
static func equipment(key: String) -> Node3D:
	scan()
	if key not in EQUIPMENT or not scenes.has(key):
		return null
	var instance := (scenes[key] as PackedScene).instantiate()
	if not instance is Node3D or instance.find_children("*","MeshInstance3D",true,false).is_empty():
		instance.free()
		return null
	polish_surfaces(instance,key)
	for part in instance.find_children("*","MeshInstance3D",true,false):
		part.layers = 2
	return instance

static func hero_diagnostic(key: String, actor: AssetActor) -> String:
	if actor == null:
		return "Required hero missing at res://assets/models/%s.gltf or .glb. Using fallback." % key
	if not actor.skeleton or not actor.socket or not actor.back_socket:
		return "%s requires a skeleton, weapon hand and cape socket" % key
	for state in ["idle", "walk", "run", "attack", "flight", "hover"]:
		if not actor.clips.has(state):
			return "%s is missing the %s motion" % [key, state]
	return ""

static func instantiate(key: String, parent: Node3D) -> AssetActor:
	if key == "kestrel":
		if not scenes.has(key):
			var path := "res://assets/character/Kestrel.glb"
			if ResourceLoader.exists(path):
				scenes[key] = load(path)
				paths[key] = path
	else:
		scan()
	if not scenes.has(key):
		return null
	var actor := AssetActor.new()
	actor.name = key.to_pascal_case()+"Model"
	actor.asset_key = key
	parent.add_child(actor)
	var instance := (scenes[key] as PackedScene).instantiate()
	var model := instance as Node3D
	if model == null:
		instance.free()
		actor.queue_free()
		return null
	actor.add_child(model)
	if key == "kestrel":
		# Authored in metres and already facing -Z. No bounding-box fit or legacy flip.
		for mesh in model.find_children("*","MeshInstance3D",true,false):
			mesh.layers = 2
			mesh.extra_cull_margin = 1.4
		polish_surfaces(model,key)
		var materials := []
		for part in model.find_children("*","MeshInstance3D",true,false):
			for i in part.mesh.get_surface_count():
				var coating := part.get_active_material(i) as StandardMaterial3D
				if coating:
					materials.append(coating)
		actor.set_meta("finishes",materials)
		actor.model_bounds = actor.bounds_of(model)
		actor.bind(model)
		return actor
	polish_surfaces(model,key)
	# These supplied character packs face +Z; gameplay and weapons face -Z.
	if key != "car" and key != "container":
		model.rotation.y += PI
	var height: float = {"hero":1.9,"alien_trooper":2.0,"alien_drone":1.2,"alien_mech":5.2}.get(key,0.0)
	actor.fit_model(model,height,Vector3(1.9,1.5,4.3) if key == "car" else Vector3.ZERO)
	if key.begins_with("alien_"):
		actor.apply_invader_materials(model)
	if key == "hero":
		for mesh in model.find_children("*","MeshInstance3D",true,false):
			mesh.layers = 2
	actor.bind(model)
	return actor

static var finishes: Dictionary = {}
static var brushed_normal: ImageTexture
static var finish_map: ImageTexture

static func polish_surfaces(model: Node3D, key: String) -> void:
	for visual in model.find_children("*","MeshInstance3D",true,false):
		for index in range(visual.mesh.get_surface_count()):
			var source := visual.get_active_material(index) as StandardMaterial3D
			if not source:
				continue
			var wheel := key == "car" and "wheel" in String(visual.name).to_lower()
			var cache_key := "%d/%s/%s" % [source.get_instance_id(),key,wheel]
			if not finishes.has(cache_key):
				var surface := source.duplicate() as StandardMaterial3D
				surface.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				var metal := source.metallic > 0.5 or "metal" in source.resource_name.to_lower() or "gold" in source.resource_name.to_lower()
				if key=="kestrel" and source.resource_name not in ["K3 Lens","K3 Amber"]:
					var cloth := source.resource_name=="K3 Knit"
					surface.normal_enabled = true
					surface.normal_texture = preload("res://world/materials/weave_n.png") if cloth else preload("res://world/materials/alloy_n.png")
					surface.normal_scale = .72 if cloth else .57
					surface.roughness_texture = preload("res://world/materials/weave_r.png") if cloth else preload("res://world/materials/alloy_r.png")
					surface.roughness = minf(source.roughness*1.24,1.)
					surface.uv1_scale = Vector3(3,1.5,1) if cloth else Vector3.ONE
					surface.clearcoat_enabled = source.resource_name=="K3 Blue"
					surface.clearcoat = .09
					surface.clearcoat_roughness = .38
				if metal and key == "hero":
					surface.metallic = 0.84
					surface.roughness = 0.34
					surface.clearcoat_enabled = true
					surface.clearcoat = 0.26
					surface.clearcoat_roughness = 0.21
					surface.rim_enabled = true
					surface.rim = 0.12
					surface.rim_tint = 0.55
				if key == "car":
					metal = not wheel
					surface.metallic = 0.48 if metal else 0.02
					surface.roughness = 0.3 if metal else 0.75
				if metal and key in ["hero","car"]:
					if not brushed_normal:
						var image := Image.create(128,128,false,Image.FORMAT_RGB8)
						var finish := Image.create(128,128,false,Image.FORMAT_RGB8)
						for y in range(128):
							for x in range(128):
								var bend := sin(TAU*x/128.0)
								var grain := sin(TAU*y*11/128.0+bend) + 0.45*sin(TAU*y*25/128.0-bend)
								var scratch := smoothstep(0.96,1.0,sin(TAU*(x+17*y)/128.0))*maxf(0.0,sin(x*0.19+y*0.04))
								image.set_pixel(x,y,Color(0.5+0.017*bend,0.5+grain*0.055+scratch*0.065,1.0))
								finish.set_pixel(x,y,Color(0.91+0.045*grain-0.29*scratch,0.96+0.02*grain,1))
						finish.generate_mipmaps()
						finish_map = ImageTexture.create_from_image(finish)
						image.generate_mipmaps(true)
						brushed_normal = ImageTexture.create_from_image(image)
					surface.detail_enabled = true
					surface.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
					surface.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
					surface.uv2_triplanar = true
					surface.uv2_scale = Vector3.ONE*18
					surface.detail_normal = brushed_normal
					if not surface.roughness_texture:
						surface.roughness_texture = finish_map
					if not surface.metallic_texture:
						surface.metallic_texture = finish_map
						surface.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
				finishes[cache_key] = surface
			visual.set_surface_override_material(index,finishes[cache_key])

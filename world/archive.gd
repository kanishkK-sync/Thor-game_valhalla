extends Node3D
## Original facade and roof. Support comes from the same mesh as the visible stonework.
var surfaces := {}
var lettering := SystemFont.new()

func _ready() -> void:
	var archive := preload("res://world/Archive.glb").instantiate()
	add_child(archive)
	var distant := archive.find_child("Distant",true,false) as MeshInstance3D
	distant.visibility_range_begin = 115
	distant.visibility_range_begin_margin = 7
	var proxy_finish := StandardMaterial3D.new()
	proxy_finish.vertex_color_use_as_albedo = true
	proxy_finish.roughness = .54
	distant.material_override = proxy_finish
	for part: MeshInstance3D in archive.find_children("*","MeshInstance3D",true,false):
		if part==distant:
			continue
		part.visibility_parent = part.get_path_to(distant)
		# Structural collision persists through both visual cutoffs.
		if part.name=="Joinery":
			part.visibility_range_end = 78
			part.visibility_range_end_margin = 6
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.create_trimesh_collision()
		for i in part.mesh.get_surface_count():
			var mat := part.mesh.surface_get_material(i)
			var key := mat.resource_name
			if key in ["Shell limestone","Reeded glass"]:
				if not surfaces.has(key):
					var finish := ShaderMaterial.new()
					finish.shader = preload("res://shaders/archive.gdshader")
					finish.set_shader_parameter("stone",key=="Shell limestone")
					surfaces[key] = finish
				part.set_surface_override_material(i,surfaces[key])
	lettering.font_names = PackedStringArray(["Bahnschrift","Segoe UI"])
	signage("M  A  R  E",Vector3(-9.99,5.13,-23),.011)
	signage("M A R I T I M E    A R C H I V E",Vector3(-9.99,4.59,-23),.0035)
	signage("01      R E A D I N G    R O O M",Vector3(-12.78,4.99,-11.35),.0059)
	signage("02      C O L L E C T I O N S",Vector3(-12.78,4.99,-34.65),.0059)
	signage("CENTRAL QUAY      /      23",Vector3(-16.59,3.39,-23),.0032)
	var light := OmniLight3D.new()
	light.light_color = Color("ffc390")
	light.light_energy = 1.95
	light.omni_range = 5.4
	light.position = Vector3(-14,3.52,-23)
	light.distance_fade_enabled = true
	light.distance_fade_begin = 38
	add_child(light)
	# Bevel the street edge into a full-width approach at the archive.
	var ramp := CSGPolygon3D.new()
	ramp.polygon = PackedVector2Array([Vector2(-8,0),Vector2(-8,.15),Vector2(-6.81,0)])
	ramp.depth = 7.8
	ramp.position.z = -19.1
	ramp.use_collision = true
	var slab := StandardMaterial3D.new()
	slab.albedo_color = Color("888882")
	slab.roughness = .39
	ramp.material = slab
	add_child(ramp)

func signage(caption: String, pos: Vector3, scale_m: float) -> void:
	var sign := Label3D.new()
	sign.text = caption
	sign.font = lettering
	sign.position = pos
	sign.rotation.y = PI*.5
	sign.outline_size = 0
	sign.font_size = 96
	sign.pixel_size = scale_m
	sign.modulate = Color("ffe1b5")
	sign.visibility_range_end = 78
	add_child(sign)

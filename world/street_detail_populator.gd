class_name StreetDetailPopulator
extends Node3D
## Shared primitive/material batches, deterministic placement and bounded dynamic Jolt proxies.
var include_relays := true
var batches: Dictionary = {}
var dynamic_parts: Array[Dictionary] = []
var surfaces: Array[Material] = []
var box := BoxMesh.new()
var cylinder := CylinderMesh.new()
var prop_count: int = 0
var instance_count: int = 0

func _ready() -> void:
	box.size = Vector3.ONE
	cylinder.height = 1
	cylinder.top_radius = 0.5
	cylinder.bottom_radius = 0.5
	cylinder.radial_segments = 12
	for color in [Color(0.24,0.26,0.27),Color(0.07,0.1,0.12),Color(0.28,0.11,0.07),Color(0.15,0.22,0.2),Color(0.3,0.29,0.25)]:
		surfaces.append(ProceduralGeometry.forged_surface(color,0.42))
	var rubber := CombatEffects.material(Color(0.025,0.03,0.035))
	rubber.metallic = 0
	rubber.roughness = 0.86
	surfaces.append(rubber)
	surfaces.append(CombatEffects.material(Color(0.7,0.6,0.38),1.2))
	populate()
	build_highway()
	build_batches()

func piece(point: Vector3, size: Vector3, surface: int = 0, round_shape: bool = false, body: DestructibleProp = null, angle: Vector3 = Vector3.ZERO) -> void:
	var cell := Vector2i(floori(point.x/40),floori(point.z/40)) if body == null else Vector2i(99,99)
	var key := "%d_%d_%d_%d" % [surface,int(round_shape),cell.x,cell.y]
	if not batches.has(key):
		batches[key] = {"mesh":cylinder if round_shape else box,"surface":surfaces[surface],"parts":[]}
	var transform := Transform3D(Basis.from_euler(angle).scaled(size),point)
	batches[key].parts.append({"transform":transform,"body":body})
	instance_count += 1

func solid(point: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = point
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

	return body

func build_highway() -> void:
	var deck := solid(Vector3(80,7.6,0),Vector3(12,0.8,112))
	deck.name = "HarborHighway"
	var asphalt: Material = get_parent().ground_surface
	var concrete: Material = get_parent().rooftop_surface
	ProceduralGeometry.box(deck,Vector3(12,0.8,112),Vector3.ZERO,asphalt)
	for side in [-1,1]:
		var ramp := solid(Vector3(80,3.59,side*72),Vector3(12,0.8,33))
		ramp.rotation.x = side*atan(0.25)
		ProceduralGeometry.box(ramp,Vector3(12,0.8,33),Vector3.ZERO,asphalt)
		for z in range(-54,56,4):
			if abs(z) > 6:
				piece(Vector3(80+side*5.7,8.36,z),Vector3(0.48,0.72,4),0)
				piece(Vector3(80+side*5.7,8.74,z),Vector3(0.5,0.05,0.55),6)
			piece(Vector3(80+side*0.12,8.02,z),Vector3(0.09,0.02,2.5),6)
	for z in range(-48,49,16):
		var pillar := preload("res://world/overpass_pillar.gd").new()
		pillar.surface = concrete
		pillar.position = Vector3(80,3.6,z)
		add_child(pillar)
	var plaza := solid(Vector3(71,7.6,0),Vector3(6,0.8,12))
	ProceduralGeometry.box(plaza,Vector3(6,0.8,12),Vector3.ZERO,concrete)
	if not include_relays:
		return
	for point in [Vector3(-54,12.16,-54),Vector3(54,24.16,18),Vector3(71,8,0)]:
		var beacon := preload("res://world/relay_beacon.gd").new()
		beacon.position = point
		add_child(beacon)

func dynamic_prop(point: Vector3, container: bool, truck: bool = false) -> void:
	prop_count += 1
	var body := DestructibleProp.new()
	body.name = "Container" if container else ("Truck" if truck else "Car")
	body.mass = 1200 if container else (1100 if truck else 750)
	body.position = point
	var size := Vector3(2.5,2.6,6) if container else Vector3(1.9,1.5,4.3)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	var imported := AssetLibrary.instantiate("container" if container else "car",body)
	if imported:
		imported.position.y = -size.y*0.5
		# Fit the collision to the normalized imported car, retaining the Jolt body.
		if not container:
			shape.size = imported.model_bounds.size
			collision.position = imported.position + imported.model_bounds.get_center()
		body.set_meta("imported_model",imported)
		return
	if container:
		piece(Vector3.ZERO,size,3,false,body)
		for side in [-1.0,1.0]:
			for i in range(19):
				piece(Vector3(side*1.28,0,-2.85+i*0.3),Vector3(0.06,2.45,0.075),0,false,body)
			piece(Vector3(side*0.65,0,3.03),Vector3(0.045,2.5,0.05),1,false,body)
	else:
		piece(Vector3(0,-0.1,0),Vector3(1.85,0.65,4.2),2,false,body)
		piece(Vector3(0,0.45,0.25),Vector3(1.65,0.7,2.05),1,false,body)
		piece(Vector3(0,0.8,0.25),Vector3(1.7,0.08,2.15),2,false,body)
		for side in [-1.0,1.0]:
			for z in [-1.3,1.3]:
				piece(Vector3(side*0.96,-0.4,z),Vector3(0.68,0.24,0.68),5,true,body,Vector3(0,0,PI/2))
			piece(Vector3(side*0.6,-0.05,-2.13),Vector3(0.36,0.14,0.04),6,false,body)
		if truck:
			piece(Vector3(0,0.7,1.1),Vector3(1.85,1.3,2.4),4,false,body)

func populate() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7117
	for side in [-1.0,1.0]:
		for i in range(7):
			dynamic_prop(Vector3(side*34,0.9,-65+i*16),false,i%3 == 0)
		for i in range(18):
			var p := Vector3(side*41,0,-85+i*10)
			prop_count += 1
			piece(p+Vector3(0,0.17,0),Vector3(3.1,0.34,0.8),4)
			piece(p+Vector3(0,0.65,0),Vector3(3,0.85,0.35),4)
			solid(p+Vector3(0,0.5,0),Vector3(3.1,1,0.8))
		for i in range(9):
			var p := Vector3(side*29,0,-80+i*20)
			prop_count += 2
			piece(p+Vector3(0,3.7,0),Vector3(0.16,7.4,0.16),1,true)
			piece(p+Vector3(0,7.4,0.7),Vector3(0.12,0.12,1.5),1)
			piece(p+Vector3(0,7.3,1.5),Vector3(0.65,0.1,0.45),6)
			var lamp := SpotLight3D.new()
			lamp.position = p+Vector3(0,7.1,1.5)
			lamp.rotation_degrees.x = -90
			lamp.light_color = Color(0.85,0.72,0.5)
			lamp.light_energy = 1.5
			lamp.light_volumetric_fog_energy = 0.35
			lamp.spot_range = 10
			lamp.spot_angle = 42
			lamp.distance_fade_enabled = true
			lamp.distance_fade_begin = 32
			lamp.distance_fade_length = 12
			add_child(lamp)
			p += Vector3(2,0,3)
			piece(p+Vector3(0,0.45,0),Vector3(0.32,0.9,0.32),2,true)
			piece(p+Vector3(0,0.64,0),Vector3(0.65,0.18,0.18),0)
	for x in [-7.0,7.0]:
		for z in [-50.0,25.0]:
			prop_count += 1
			piece(Vector3(x,2.5,z),Vector3(0.12,5,0.12),1,true)
			piece(Vector3(x,4.7,z),Vector3(0.4,0.95,0.3),1)
			for i in range(3):
				piece(Vector3(x,4.4+i*0.26,z-0.17),Vector3(0.18,0.15,0.04),2 if i == 2 else 6)
	for i in range(6):
		dynamic_prop(Vector3(-55+i*14,1.4,-84),true)
	for rooftop in [Vector3(-16,12.2,-15),Vector3(17,18.2,-24),Vector3(-4,24.2,-36),Vector3(-9,10.2,12)]:
		for i in range(3):
			var p: Vector3 = rooftop+Vector3(-2+i*2,0,2)
			prop_count += 1
			piece(p+Vector3(0,0.5,0),Vector3(1.4,1,1.2),0)
			for fin in range(8):
				piece(p+Vector3(0,0.15+fin*0.1,-0.62),Vector3(1.25,0.035,0.06),1)
		prop_count += 1
		piece(rooftop+Vector3(2,2.3,-2),Vector3(2,2.5,2),4,true)
		for x in [-0.7,0.7]:
			for z in [-0.7,0.7]:
				piece(rooftop+Vector3(2+x,0.75,-2+z),Vector3(0.12,1.5,0.12),1)
	for i in range(220):
		var p := Vector3(rng.randf_range(-80,80),0.12,rng.randf_range(-85,85))
		# Keep the primary combat corridor clear.
		if absf(p.x) < 5:
			p.x += 10
		prop_count += 1
		piece(p,Vector3(rng.randf_range(0.2,0.7),rng.randf_range(0.15,0.4),rng.randf_range(0.2,0.8)),4,false,null,Vector3(0,rng.randf()*TAU,0.15))

func build_batches() -> void:
	for key: String in batches:
		var batch: Dictionary = batches[key]
		var visual := MultiMeshInstance3D.new()
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_colors = true
		multi.mesh = batch.mesh
		multi.instance_count = batch.parts.size()
		visual.multimesh = multi
		visual.material_override = batch.surface
		visual.visibility_range_end = 150 if "99_99" not in key else 0
		add_child(visual)
		for i in range(batch.parts.size()):
			var part: Dictionary = batch.parts[i]
			var transform: Transform3D = part.transform
			if part.body != null:
				transform = part.body.transform * transform
				dynamic_parts.append({"multi":multi,"index":i,"body":part.body,"local":part.transform})
			multi.set_instance_transform(i,transform)
			multi.set_instance_color(i,Color.WHITE)

func _physics_process(_delta: float) -> void:
	for part in dynamic_parts:
		var body: DestructibleProp = part.body
		if is_instance_valid(body):
			var local: Transform3D = part.local
			if body.damaged:
				local.origin.y *= 0.7
				local.basis = local.basis.scaled(Vector3(1,0.72,1))
			part.multi.set_instance_transform(part.index,body.transform * local)
			part.multi.set_instance_color(part.index,Color(0.3,0.32,0.34) if body.damaged else Color.WHITE)

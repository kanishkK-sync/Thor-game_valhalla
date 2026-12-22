class_name CityDetail
extends RefCounted
## Collidable architectural trim and a low-memory procedural coastal district.

static func building(arena: Node3D, label: String, center: Vector3, size: Vector3, facade: Material, roof: Material) -> void:
	arena.make_block(label,center,size,facade)
	var concrete := CombatEffects.material(Color(0.3,0.31,0.29))
	concrete.metallic = 0
	concrete.roughness = 0.7
	var steel := CombatEffects.material(Color(0.13,0.16,0.18))
	var top := center.y+size.y*0.5
	arena.make_block(label+"Plinth",Vector3(center.x,0.4,center.z),Vector3(size.x+0.5,0.8,size.z+0.5),concrete)
	arena.make_block(label+"Roof",Vector3(center.x,top+0.08,center.z),Vector3(size.x+0.25,0.16,size.z+0.25),roof)
	for side in [-1.0,1.0]:
		arena.make_block(label+"ParapetX",Vector3(center.x+side*(size.x*0.5-0.1),top+0.4,center.z),Vector3(0.2,0.7,size.z),concrete)
		arena.make_block(label+"ParapetZ",Vector3(center.x,top+0.4,center.z+side*(size.z*0.5-0.1)),Vector3(size.x,0.7,0.2),concrete)
		for floor_index in range(1,int(size.y/3.0)+1):
			var y := floor_index*3.0
			ProceduralGeometry.box(arena,Vector3(size.x+0.35,0.12,0.2),Vector3(center.x,y,center.z+side*size.z*0.5),concrete)
			ProceduralGeometry.box(arena,Vector3(0.2,0.12,size.z+0.35),Vector3(center.x+side*size.x*0.5,y,center.z),concrete)
		for x in range(int(size.x/2.4)+1):
			ProceduralGeometry.box(arena,Vector3(0.065,size.y,0.13),Vector3(center.x-size.x*0.5+x*2.4,center.y,center.z+side*size.z*0.5),steel)
		for z in range(int(size.z/2.4)+1):
			ProceduralGeometry.box(arena,Vector3(0.13,size.y,0.065),Vector3(center.x+side*size.x*0.5,center.y,center.z-size.z*0.5+z*2.4),steel)
	arena.make_block(label+"HVAC",Vector3(center.x-1,top+0.65,center.z),Vector3(1.8,1.1,1.3),steel)
	for i in range(8):
		ProceduralGeometry.box(arena,Vector3(1.6,0.025,0.03),Vector3(center.x-1,top+0.2+i*0.12,center.z-0.67),concrete)
	ProceduralGeometry.rod(arena,Vector3(center.x+1,top,center.z+1),Vector3(center.x+1,top+4,center.z+1),0.045,steel)
	for i in range(3):
		ProceduralGeometry.rod(arena,Vector3(center.x+0.3,top+2+i*0.5,center.z+1),Vector3(center.x+1.7,top+2+i*0.5,center.z+1),0.025,steel)

static func district(arena: Node3D) -> void:
	var concrete := CombatEffects.material(Color(0.28,0.3,0.29))
	concrete.metallic = 0
	var steel := CombatEffects.material(Color(0.09,0.12,0.14))
	var paint := CombatEffects.material(Color(0.65,0.58,0.35))
	paint.metallic = 0
	paint.roughness = 0.45
	for i in range(-12,13):
		for side in [-1.0,1.0]:
			ProceduralGeometry.box(arena,Vector3(0.1,0.008,2.5),Vector3(side*3,0.012,i*6),paint)
	for i in range(7):
		ProceduralGeometry.box(arena,Vector3(7,0.008,0.35),Vector3(0,0.014,17+i*0.8),paint)
	for i in range(6):
		var x := -25.0 if i%2 == 0 else 26.0
		var z := -28.0+floorf(i/2.0)*28.0
		var base := Vector3(x,0,z)
		ProceduralGeometry.rod(arena,base,base+Vector3(0,7,0),0.09,steel)
		ProceduralGeometry.rod(arena,base+Vector3(0,7,0),base+Vector3(2,7,0),0.06,steel)
		var lamp := CombatEffects.material(Color(1,0.7,0.37),1.5)
		ProceduralGeometry.box(arena,Vector3(0.9,0.1,0.35),base+Vector3(2,6.95,0),lamp)
		var light := OmniLight3D.new()
		light.position = base+Vector3(2,6.7,0)
		light.light_color = Color(1,0.72,0.4)
		light.light_energy = 1.3
		light.omni_range = 12
		light.distance_fade_enabled = true
		light.distance_fade_begin = 40
		light.distance_fade_length = 15
		arena.add_child(light)
		arena.make_block("Barricade",base+Vector3(3,0.55,3),Vector3(3.5,1.1,0.7),concrete)
	for side in [-1.0,1.0]:
		arena.make_block("SeaWall",Vector3(side*98,1,0),Vector3(1.5,2,196),concrete)
		arena.make_block("SeaWall",Vector3(0,1,side*98),Vector3(196,2,1.5),concrete)
	# The distant harbor uses a few dozen simple silhouettes beyond the playable seawall.
	for i in range(9):
		var x := -110+i*27.0
		ProceduralGeometry.box(arena,Vector3(20,8+i%3*4,18),Vector3(x,2,-130),steel)
		ProceduralGeometry.rod(arena,Vector3(x,0,-145),Vector3(x,34,-145),0.6,steel)
		ProceduralGeometry.rod(arena,Vector3(x,34,-145),Vector3(x+22,34,-145),0.45,steel)
		ProceduralGeometry.rod(arena,Vector3(x+22,34,-145),Vector3(x+22,12,-145),0.06,steel)
	var sea := PlaneMesh.new()
	sea.size = Vector2(900,900)
	sea.subdivide_width = 180
	sea.subdivide_depth = 180
	var water := ShaderMaterial.new()
	water.shader = preload("res://shaders/ocean_water.gdshader")
	ProceduralGeometry.mesh(arena,sea,water,Vector3(0,-2,0))

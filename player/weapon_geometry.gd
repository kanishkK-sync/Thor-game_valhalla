class_name WeaponGeometry
extends RefCounted
## Shared beveled weapon geometry with restrained runes, forged edges, and grip wraps.
static func hammer() -> Node3D:
	var root := Node3D.new()
	var steel := ProceduralGeometry.forged_surface(Color(0.3,0.35,0.38),0.24)
	var dark := CombatEffects.material(Color(0.1,0.12,0.13))
	var leather := CombatEffects.material(Color(0.12,0.055,0.025))
	leather.metallic = 0
	leather.roughness = 0.85
	var rune := CombatEffects.material(Color(0.11,0.62,0.88),2.05)
	rune.rim_enabled = true
	rune.rim = 0.42
	rune.subsurf_scatter_enabled = true
	rune.subsurf_scatter_strength = 0.14
	ProceduralGeometry.mesh(root,ProceduralGeometry.beveled_box(Vector3(0.7,0.4,0.38),0.06),steel,Vector3(0,0.42,0))
	ProceduralGeometry.rod(root,Vector3(0,-0.45,0),Vector3(0,0.3,0),0.045,leather)
	for side in [-1.0,1.0]:
		ProceduralGeometry.mesh(root,ProceduralGeometry.beveled_box(Vector3(0.07,0.33,0.32),0.025),dark,Vector3(side*0.34,0.42,0))
		for i in range(3):
			var x := -0.2+i*0.18
			# Blackened channels underneath the narrower luminous inlay.
			ProceduralGeometry.rod(root,Vector3(x,0.29,side*0.185),Vector3(x,0.54,side*0.185),0.017,dark)
			ProceduralGeometry.rod(root,Vector3(x,0.48,side*0.185),Vector3(x+0.076,0.404,side*0.185),0.016,dark)
			ProceduralGeometry.rod(root,Vector3(x,0.3,side*0.201),Vector3(x,0.53,side*0.201),0.008,rune)
			ProceduralGeometry.rod(root,Vector3(x,0.48,side*0.201),Vector3(x+0.07,0.41,side*0.201),0.008,rune)
	for i in range(12):
		var wrap := TorusMesh.new()
		wrap.inner_radius = 0.042
		wrap.outer_radius = 0.053
		wrap.rings = 12
		wrap.ring_segments = 6
		ProceduralGeometry.mesh(root,wrap,dark,Vector3(0,-0.4+i*0.048,0)).rotation.z = 0.12
	ProceduralGeometry.mesh(root,ProceduralGeometry.beveled_box(Vector3(0.1,0.09,0.1),0.02),steel,Vector3(0,-0.46,0))
	for part in root.get_children():
		if part is MeshInstance3D:
			part.layers = 2
	return root

static func axe() -> Node3D:
	var root := Node3D.new()
	var metal := ProceduralGeometry.forged_surface(Color(0.1,0.13,0.15),0.48)
	var edge := ProceduralGeometry.forged_surface(Color(0.38,0.43,0.46),0.24)
	edge.set_shader_parameter("edge_light",0.48)
	var wood := CombatEffects.material(Color(0.12,0.075,0.04))
	wood.metallic = 0.1
	wood.roughness = 0.8
	var rune := CombatEffects.material(Color(0.05,0.45,0.6),1.2)
	var points: Array[Vector3] = [Vector3(0,-0.7,0),Vector3(-0.035,-0.3,0.02),Vector3(0.03,0.1,0),Vector3(0,0.65,0)]
	for i in range(3):
		ProceduralGeometry.rod(root,points[i],points[i+1],0.065,wood)
	for side in [-1.0,1.0]:
		var blade := ProceduralGeometry.mesh(root,ProceduralGeometry.axe_blade(),edge,Vector3(0,0.55,0))
		blade.scale.x = side
		var inset := ProceduralGeometry.mesh(root,ProceduralGeometry.axe_blade(),metal,Vector3(0,0.55,0))
		inset.scale = Vector3(side*0.83,0.83,1.08)
		ProceduralGeometry.rod(root,Vector3(0,-0.1,0.03),Vector3(side*0.14,0.5,0.04),0.027,wood)
		ProceduralGeometry.rod(root,Vector3(side*0.14,0.5,0.04),Vector3(side*0.35,0.7,0.03),0.02,wood)
		ProceduralGeometry.rod(root,Vector3(side*0.12,0.4,-0.085),Vector3(side*0.3,0.72,-0.085),0.008,rune)
	for part in root.get_children():
		if part is MeshInstance3D:
			part.layers = 2
	return root

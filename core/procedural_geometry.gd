class_name ProceduralGeometry
extends RefCounted
## Small reusable geometry builders for architecture, armor, and forged tools.

static func forged_surface(color: Color, roughness: float = 0.32) -> ShaderMaterial:
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://shaders/forged_metal.gdshader")
	surface.set_shader_parameter("metal_color",color)
	surface.set_shader_parameter("base_roughness",roughness)
	return surface

static func rounded(parent: Node3D, size: Vector3, point: Vector3, surface: Material) -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 24
	sphere.rings = 12
	var result := mesh(parent,sphere,surface,point)
	result.scale = size
	result.layers = 2
	return result

static func mesh(parent: Node3D, geometry: Mesh, surface: Material, point: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = geometry
	node.material_override = surface
	node.position = point
	parent.add_child(node)
	return node

static func box(parent: Node3D, size: Vector3, point: Vector3, surface: Material) -> MeshInstance3D:
	var geometry := BoxMesh.new()
	geometry.size = size
	return mesh(parent, geometry, surface, point)

static func rod(parent: Node3D, start: Vector3, end: Vector3, radius: float, surface: Material) -> MeshInstance3D:
	var geometry := CylinderMesh.new()
	geometry.top_radius = radius * 0.85
	geometry.bottom_radius = radius
	geometry.height = start.distance_to(end)
	geometry.radial_segments = 12
	var node := mesh(parent, geometry, surface, (start + end) * 0.5)
	var axis := (end-start).normalized()
	var right := axis.cross(Vector3.FORWARD).normalized()
	if right.length_squared() < 0.01:
		right = Vector3.RIGHT
	node.basis = Basis(right, axis, right.cross(axis))
	return node

static func triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward: Vector3) -> void:
	if (b-a).cross(c-a).dot(outward) < 0:
		var swap := b
		b = c
		c = swap
	# Godot's clockwise front faces are opposite the mathematical outward cross product.
	for point in [a,c,b]:
		tool.set_normal(outward.normalized())
		tool.add_vertex(point)

static func beveled_box(size: Vector3, bevel: float) -> ArrayMesh:
	var half := size * 0.5
	var ring: Array[Vector2] = [
		Vector2(-half.x+bevel,-half.y), Vector2(half.x-bevel,-half.y),
		Vector2(half.x,-half.y+bevel), Vector2(half.x,half.y-bevel),
		Vector2(half.x-bevel,half.y), Vector2(-half.x+bevel,half.y),
		Vector2(-half.x,half.y-bevel), Vector2(-half.x,-half.y+bevel)]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var depths := [-half.z, -half.z+bevel, half.z-bevel, half.z]
	for layer in range(3):
		for i in range(8):
			var j := (i+1)%8
			var s1 := 0.88 if layer == 0 else 1.0
			var s2 := 0.88 if layer == 2 else 1.0
			var a := Vector3(ring[i].x*s1,ring[i].y*s1,depths[layer])
			var b := Vector3(ring[j].x*s1,ring[j].y*s1,depths[layer])
			var c := Vector3(ring[j].x*s2,ring[j].y*s2,depths[layer+1])
			var d := Vector3(ring[i].x*s2,ring[i].y*s2,depths[layer+1])
			var normal := (b-a).cross(d-a).normalized()
			if normal.dot((a+b+c+d)*0.25) < 0:
				normal = -normal
			triangle(tool,a,b,c,normal)
			triangle(tool,a,c,d,normal)
	for side in [-1.0,1.0]:
		for i in range(8):
			var j := (i+1)%8
			triangle(tool,Vector3(0,0,half.z*side),Vector3(ring[i].x*0.88,ring[i].y*0.88,half.z*side),Vector3(ring[j].x*0.88,ring[j].y*0.88,half.z*side),Vector3(0,0,side))
	return tool.commit()

static func axe_blade() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(20):
		var a := lerpf(-1.2,1.2,float(i)/20)
		var b := lerpf(-1.2,1.2,float(i+1)/20)
		for side in [-1.0,1.0]:
			var inner_a := Vector3(cos(a)*0.22,sin(a)*0.22,0.075*side)
			var inner_b := Vector3(cos(b)*0.22,sin(b)*0.22,0.075*side)
			var outer_a := Vector3(cos(a)*0.78,sin(a)*0.78,0.008*side)
			var outer_b := Vector3(cos(b)*0.78,sin(b)*0.78,0.008*side)
			var normal := Vector3(0.15,0,side)
			triangle(tool,inner_a,outer_a,outer_b,normal)
			triangle(tool,inner_a,outer_b,inner_b,normal)
	return tool.commit()

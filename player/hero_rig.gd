class_name HeroRig
extends Node3D
## Articulated armor hierarchy and an eight-joint, velocity-driven cloth cape.
var torso: Node3D
var shoulders: Array[Node3D] = []
var elbows: Array[Node3D] = []
var hips: Array[Node3D] = []
var knees: Array[Node3D] = []
var cape: Array[Node3D] = []
var weapon_socket: Node3D
var turn := 0.0
var spring_velocity: Array[Vector2] = []
var cape_root: Node3D
var stride: float = 0.0
var clock: float = 0.0

func _ready() -> void:
	var steel := ProceduralGeometry.forged_surface(Color(0.35,0.4,0.44),0.36)
	var trim := ProceduralGeometry.forged_surface(Color(0.65,0.5,0.25),0.28)
	var cloth := CombatEffects.material(Color(0.17,0.022,0.029))
	cloth.metallic = 0
	cloth.roughness = 0.95
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	var dark := CombatEffects.material(Color(0.035,0.045,0.055))
	torso = joint(self,Vector3(0,1.25,0))
	ProceduralGeometry.rounded(torso,Vector3(0.76,0.72,0.44),Vector3(0,0.05,0),dark)
	for side in [-1.0,1.0]:
		ProceduralGeometry.rounded(torso,Vector3(0.38,0.47,0.2),Vector3(side*0.18,0.13,-0.16),steel)
		for i in range(4):
			ProceduralGeometry.rounded(torso,Vector3.ONE*0.03,Vector3(side*0.26,0.24-i*0.09,-0.25),trim)
	armor(torso,Vector3(0.76,0.12,0.42),Vector3(0,-0.23,0),trim)
	for i in range(3):
		armor(torso,Vector3(0.5-i*0.06,0.045,0.04),Vector3(0,-0.05-i*0.06,-0.21),trim)
	for side in [-1.0,1.0]:
		armor(torso,Vector3(0.06,0.5,0.04),Vector3(side*0.25,0.08,-0.21),trim).rotation.z = side*0.16
		armor(torso,Vector3(0.18,0.12,0.05),Vector3(side*0.17,0.23,-0.22),trim)
	var neck := joint(torso,Vector3(0,0.43,0))
	ProceduralGeometry.rounded(neck,Vector3(0.37,0.46,0.37),Vector3.ZERO,steel)
	armor(neck,Vector3(0.31,0.065,0.035),Vector3(0,0.05,-0.18),dark)
	armor(neck,Vector3(0.04,0.24,0.05),Vector3(0,0.09,-0.2),trim)
	for side in [-1.0,1.0]:
		var shoulder := joint(torso,Vector3(side*0.48,0.2,0))
		shoulders.append(shoulder)
		ProceduralGeometry.rounded(shoulder,Vector3(0.38,0.3,0.46),Vector3(0,-0.02,0),trim)
		ProceduralGeometry.rounded(shoulder,Vector3(0.32,0.23,0.42),Vector3(0,0.02,-0.02),steel)
		ProceduralGeometry.rounded(shoulder,Vector3(0.25,0.38,0.29),Vector3(0,-0.2,0),steel)
		var elbow := joint(shoulder,Vector3(0,-0.37,0))
		elbows.append(elbow)
		ProceduralGeometry.rounded(elbow,Vector3(0.2,0.2,0.23),Vector3.ZERO,trim)
		armor(elbow,Vector3(0.25,0.3,0.3),Vector3(0,-0.17,0),steel)
		armor(elbow,Vector3(0.2,0.16,0.2),Vector3(0,-0.37,0),dark)
		if side > 0:
			weapon_socket = joint(elbow,Vector3(0,-0.38,-0.03))
			weapon_socket.name = "WeaponSocket"
		var hip := joint(self,Vector3(side*0.19,0.99,0))
		hips.append(hip)
		ProceduralGeometry.rounded(hip,Vector3(0.33,0.52,0.35),Vector3(0,-0.19,0),steel)
		var knee := joint(hip,Vector3(0,-0.43,0))
		knees.append(knee)
		ProceduralGeometry.rounded(knee,Vector3(0.32,0.23,0.36),Vector3(0,0,-0.06),trim)
		armor(knee,Vector3(0.27,0.38,0.29),Vector3(0,-0.22,0),steel)
		armor(knee,Vector3(0.3,0.18,0.49),Vector3(0,-0.45,-0.08),dark)
	var previous := joint(torso,Vector3(0,0.29,0.25))
	cape_root = previous
	for i in range(8):
		var segment := joint(previous,Vector3(0,0 if i == 0 else -0.18,0))
		var width := lerpf(0.8,1.08,float(i)/7)
		ProceduralGeometry.mesh(segment,cape_panel(width),cloth).layers = 2
		cape.append(segment)
		spring_velocity.append(Vector2.ZERO)
		previous = segment

func attach_cape(mount: Node3D) -> void:
	cape_root.reparent(mount,false)
	cape_root.transform = Transform3D.IDENTITY
	cape_root.visible = true

func cape_panel(width: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(8):
		var x1 := (float(i)/8-0.5)*width
		var x2 := (float(i+1)/8-0.5)*width
		var a := Vector3(x1,0,cos(i*PI*0.5)*0.025)
		var b := Vector3(x2,0,cos((i+1)*PI*0.5)*0.025)
		ProceduralGeometry.triangle(tool,a,b,b+Vector3.DOWN*0.2,Vector3.BACK)
		ProceduralGeometry.triangle(tool,a,b+Vector3.DOWN*0.2,a+Vector3.DOWN*0.2,Vector3.BACK)
	return tool.commit()

func joint(parent: Node3D, point: Vector3) -> Node3D:
	var result := Node3D.new()
	result.position = point
	parent.add_child(result)
	return result

func armor(parent: Node3D, size: Vector3, point: Vector3, surface: Material) -> MeshInstance3D:
	var piece := ProceduralGeometry.mesh(parent,ProceduralGeometry.beveled_box(size,minf(size.x,minf(size.y,size.z))*0.16),surface,point)
	piece.layers = 2
	return piece

func animate(delta: float, velocity: Vector3, airborne: bool, flight: bool, aim_pitch: float, attack: bool, storm: float) -> void:
	clock += delta
	var speed := Vector2(velocity.x,velocity.z).length()
	stride += delta*speed*1.25
	var gait := minf(speed/7.0,1.3)
	var blend := 1.0-exp(-12*delta)
	torso.position.y = 1.25 + sin(clock*1.85)*0.007 + absf(sin(stride))*0.025*gait
	torso.rotation.x = lerpf(torso.rotation.x,-0.2 if flight else -speed*0.004,blend)
	for i in range(2):
		var phase := stride + i*PI
		hips[i].rotation.x = lerpf(hips[i].rotation.x,-0.28 if airborne else sin(phase)*0.6*gait,blend)
		knees[i].rotation.x = lerpf(knees[i].rotation.x,0.6 if airborne else maxf(0,-sin(phase))*0.7*gait,blend)
		shoulders[i].rotation.x = lerpf(shoulders[i].rotation.x,0.2 if airborne else -sin(phase)*0.5*gait,blend)
		elbows[i].rotation.x = lerpf(elbows[i].rotation.x,0.3,blend)
	shoulders[1].rotation.x = lerpf(shoulders[1].rotation.x,(2.7 if flight else 0.65 + aim_pitch*0.4) + (0.35 if attack else 0),blend)
	elbows[1].rotation.x = 0.5
	# Damped angular springs propagate shoulder movement towards the hem.
	var steps := maxi(1,ceili(delta*120))
	var dt := delta/steps
	var air := clampf(velocity.length()/48.0,0,1)
	for step in steps:
		var previous := Vector2.ZERO
		for i in cape.size():
			var angle := Vector2(cape[i].rotation.x,cape[i].rotation.z)
			var wave := sin(clock*(3.4+air*6.0)-i*0.83)*(0.025+storm*0.018+air*0.07)
			var goal := Vector2(wave-air*0.026,0.017*sin(clock*3.1-i*0.7)-turn*0.012)
			if i == 0:
				goal = Vector2(-0.14-0.98*sqrt(air),-turn*0.055)
			elif i > 1:
				goal += previous*0.43
			var stiffness := 188.0-i*11
			spring_velocity[i] += ((goal-angle)*stiffness-spring_velocity[i]*14.0)*dt
			angle += spring_velocity[i]*dt
			cape[i].rotation = Vector3(angle.x,0,angle.y)
			previous = angle

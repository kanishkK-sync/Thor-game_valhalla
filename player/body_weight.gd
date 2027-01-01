extends SkeletonModifier3D
## Post-animation offsets. SkeletonModifier3D restores the authored pose after each update.
var pitch: float
var roll: float
var counter_turn := 0.0
var compression: float
var pelvis := -1
var impact := 0.0
var impact_time := 1.0
var strike_age: float = 1.0
var strike_side: float = 1.0
var breath := 0.0
var phase := 0.0
var actor_basis := Basis.IDENTITY
var gaze := Vector2.ZERO
var head := -1
var neck := -1
var shoulders: Array[int] = []
var chest: int = -1
var hips: int = -1
var knees: Array[int] = []

func _ready() -> void:
	var rig := get_skeleton()
	head = rig.find_bone("Head")
	neck = rig.find_bone("Neck")
	for bone in ["Shoulder.L","Shoulder.R"]:
		var shoulder := rig.find_bone(bone)
		if shoulder >= 0:
			shoulders.append(shoulder)
	chest = rig.find_bone("Chest")
	hips = rig.find_bone("Hips")
	pelvis = rig.find_bone("Pelvis")
	for bone in ["LowerLeg.L","LowerLeg.R"]:
		var index := rig.find_bone(bone)
		if index >= 0:
			knees.append(index)

func land(speed: float) -> void:
	if pelvis >= 0:
		impact = smoothstep(5.,30.,speed)
		impact_time = 0.
	else:
		compression = smoothstep(9.,32.,speed)

func update_weight(delta: float, speed: float, turning: float, grounded: bool) -> void:
	var response := 1.0-exp(-9.0*delta)
	pitch = lerpf(pitch,-0.09*clampf(speed/11.0,0,1) if grounded else 0.0,response)
	roll = lerpf(roll,clampf(-turning*speed*0.006,-0.12,0.12),response)
	if hips < 0 and not shoulders.is_empty():
		counter_turn = lerpf(counter_turn,clampf(turning*.037,-.21,.21) if grounded else 0.0,response)
	phase += delta * 1.85
	breath = sin(phase)*(1.0-smoothstep(0.1,4.0,speed)) if grounded else 0.0
	strike_age += delta
	if pelvis >= 0:
		impact_time += delta
		compression = impact*smoothstep(0.,.078,impact_time)*(1.-smoothstep(.078,.39,impact_time))
	else:
		compression = move_toward(compression,0.0,delta*3.5)

func track(delta: float, direction: Vector3) -> void:
	var goal := Vector2.ZERO
	if direction.z < -0.05:
		goal.x = clampf(asin(clampf(direction.y,-1,1)),-0.32,0.36)
		goal.y = clampf(atan2(-direction.x,-direction.z),-0.62,0.62)
	gaze = gaze.lerp(goal,1-exp(-delta*7))

func strike(side: float, catching: bool = false) -> void:
	strike_age = 0.11 if catching else 0.0
	strike_side = side

func _process_modification() -> void:
	var rig := get_skeleton()
	var twist := strike_side*(0.18*exp(-pow((strike_age-0.07)/0.045,2))-0.24*exp(-pow((strike_age-0.20)/0.09,2)))
	for bone in [neck,head]:
		if bone >= 0:
			var share := 0.38 if bone == neck and head >= 0 else (0.62 if neck >= 0 and head >= 0 else 1.0)
			var pose := rig.get_bone_global_pose(bone)
			var basis := (rig.global_basis * pose.basis).orthonormalized()
			var facing := actor_basis
			var aim := Basis.from_euler(Vector3(gaze.x,gaze.y,0)*share)
			var local := basis.inverse()*facing*aim*facing.inverse()*basis
			rig.set_bone_pose_rotation(bone,rig.get_bone_pose_rotation(bone)*local.get_rotation_quaternion())
	for shoulder in shoulders:
		rig.set_bone_pose_rotation(shoulder,rig.get_bone_pose_rotation(shoulder)*Quaternion(Vector3.RIGHT,breath*0.019))
	if chest >= 0:
		var offset := Quaternion.from_euler(Vector3(pitch-compression*0.12+breath*0.014,twist+counter_turn,roll))
		rig.set_bone_pose_rotation(chest,rig.get_bone_pose_rotation(chest)*offset)
	if pelvis >= 0 and compression > 0:
		var root := rig.get_bone_global_pose(pelvis)
		root.origin.y -= compression*.056
		rig.set_bone_global_pose(pelvis,root)
	if hips >= 0:
		rig.set_bone_pose_position(hips,rig.get_bone_pose_position(hips)+Vector3.DOWN*compression*0.09)
	for knee in knees:
		rig.set_bone_pose_rotation(knee,rig.get_bone_pose_rotation(knee)*Quaternion(Vector3.RIGHT,compression*0.21))

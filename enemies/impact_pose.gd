extends SkeletonModifier3D
## Follow the Jolt torso spin with damped, joint-limited limb lag after death.
var body: RigidBody3D
var joints: Array[int] = []
var lag := Vector3.ZERO
var speed := Vector3.ZERO

func _ready() -> void:
	var skeleton := get_skeleton()
	for bone in ["UpperArm.L","UpperArm.R","UpperLeg.L","UpperLeg.R","Torso","Neck"]:
		var index := skeleton.find_bone(bone)
		if index >= 0:
			joints.append(index)

func _physics_process(delta: float) -> void:
	var spin := body.global_basis.inverse()*body.angular_velocity
	var goal := (-spin*0.055).limit_length(0.55)
	speed += ((goal-lag)*130.0-speed*15.0)*delta
	lag = (lag+speed*delta).limit_length(0.58)

func _process_modification() -> void:
	var rig := get_skeleton()
	for index in joints:
		var pose := rig.get_bone_global_pose(index)
		var basis := (rig.global_basis*pose.basis).orthonormalized()
		var axis := basis.inverse()*body.global_basis*lag
		var factor := 0.35 if rig.get_bone_name(index) in ["Torso","Neck"] else 1.0
		rig.set_bone_pose_rotation(index,rig.get_bone_pose_rotation(index)*Quaternion.from_euler(axis*factor))

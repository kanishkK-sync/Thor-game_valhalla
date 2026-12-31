extends SkeletonModifier3D
## Bounded two-link solve on the current support plane. No root or controller motion.
var body: CharacterBody3D
var locks := {}
var planted_yaw := {}
var pivoting := -1
var transfer := 0.0
var chains := []

func _ready() -> void:
	var rig := get_skeleton()
	for suffix in [".L",".R"]:
		chains.append([rig.find_bone("Thigh"+suffix),rig.find_bone("Shin"+suffix),rig.find_bone("Foot"+suffix)])

func _process_modification() -> void:
	if not body.is_on_floor() or body.velocity.y > 1:
		locks.clear()
		pivoting = -1
		return
	var rig := get_skeleton()
	for chain: Array in chains:
		var foot: int = chain[2]
		var pose := rig.get_bone_global_pose(foot)
		var world := rig.global_transform * pose.origin
		var height := world.y-body.global_position.y-.09
		if height>.055:
			locks.erase(foot)
			if pivoting==foot:
				pivoting = -1
			continue
		var weight := 1.0-smoothstep(.012,.055,height)
		var target := Vector3(world.x,body.global_position.y+.09,world.z)
		if height<.02 and not locks.has(foot):
			locks[foot] = target
			planted_yaw[foot] = body.global_rotation.y
		if locks.has(foot):
			var pinned: Vector3 = locks[foot]
			var slip := target.distance_to(pinned)
			if slip>.205:
				locks.erase(foot)
			else:
				target = target.lerp(pinned,1.0-smoothstep(.105,.205,slip))
		# One support foot at a time during an on-the-spot yaw change.
		var yaw := 0.0
		if locks.has(foot) and body.velocity.length()<.25:
			yaw = angle_difference(body.global_rotation.y,planted_yaw[foot])
			if pivoting<0 and absf(yaw)>.29:
				pivoting = foot
				transfer = 0
			if pivoting==foot:
				transfer = minf(1,transfer+get_process_delta_time()*8)
				var blend := smoothstep(0,1,transfer)
				target = target.lerp(Vector3(world.x,target.y,world.z),blend)
				target.y += .058*sin(PI*transfer)
				yaw *= 1-blend
				if transfer>=1:
					locks.erase(foot)
					pivoting = -1
			yaw = clampf(yaw,-.68,.68)
		elif pivoting==foot:
			pivoting = -1
		var local := rig.to_local(world.lerp(target,weight))
		var hip := rig.get_bone_global_pose(chain[0]).origin
		var knee := rig.get_bone_global_pose(chain[1]).origin
		var axis := (local-hip).normalized()
		var pole := Vector3.FORWARD.slide(axis).normalized()
		var length := hip.distance_to(knee)
		var half := minf(length-.00001,hip.distance_to(local)*.5)
		var joint := hip+axis*half+pole*sqrt(maxf(0,length*length-half*half))
		align_joint(rig,chain[0],chain[1],joint)
		align_joint(rig,chain[1],foot,local)
		var result := rig.get_bone_global_pose(foot)
		result.basis = pose.basis.orthonormalized().slerp(Basis(Vector3.UP,yaw)*rig.get_bone_global_rest(foot).basis.orthonormalized(),weight)
		rig.set_bone_global_pose(foot,result)

func align_joint(rig: Skeleton3D, parent: int, child: int, goal: Vector3) -> void:
	var pose := rig.get_bone_global_pose(parent)
	var axis := rig.get_bone_global_pose(child).origin-pose.origin
	pose.basis = Basis(Quaternion(axis.normalized(),(goal-pose.origin).normalized()))*pose.basis
	rig.set_bone_global_pose(parent,pose)

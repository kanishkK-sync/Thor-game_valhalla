extends SkeletonModifier3D
## Cache one support query per ankle at physics rate. Animation can evaluate
## more often, but never accesses Jolt from the render callback.
var supports := {}
var probes := {}
var query := PhysicsRayQueryParameters3D.new()
var split_support := 0.
var balance := 0.
var pelvis := -1
var tilted_support := 0.
var body: CharacterBody3D
var locks := {}
var stepping := false
var planted_yaw := {}
var pivoting := -1
var transfer := 0.0
var chains := []

func _ready() -> void:
	var rig := get_skeleton()
	pelvis = rig.find_bone("Pelvis")
	for suffix in [".L",".R"]:
		chains.append([rig.find_bone("Thigh"+suffix),rig.find_bone("Shin"+suffix),rig.find_bone("Foot"+suffix)])
	query.collision_mask = 1
	query.exclude = [body.get_rid()]

func _physics_process(_delta: float) -> void:
	if not body.is_on_floor() or body.velocity.y>1:
		supports.clear()
		balance = 0.
		return
	var rig := get_skeleton()
	var space := body.get_world_3d().direct_space_state
	var goal := 0.
	var low := INF
	var high := -INF
	for chain: Array in chains:
		var foot: int = chain[2]
		if not probes.has(foot):
			continue
		var at: Vector3 = rig.global_transform*probes[foot]
		at.y = body.global_position.y
		query.from = at+Vector3.UP*.215
		query.to = at-Vector3.UP*.215
		var hit := space.intersect_ray(query)
		if hit.is_empty() or hit.normal.y<.74:
			supports.erase(foot)
			continue
		var elevation: float = hit.position.y-at.y
		if absf(elevation)<.003:
			elevation = 0.
		high = maxf(high,elevation)
		low = minf(low,elevation)
		# If a shoe overhangs a tall lateral edge, load the supporting
		# side. A full drop here would require lengthening the shin.
		var lateral: float = probes[foot].x
		if elevation<-.095 and absf(lateral)>.065 and absf(body.velocity.dot(rig.global_basis.x))<.55:
			var inward := -signf(lateral)*.183
			var move := rig.global_basis.x*inward
			query.from += move
			query.to += move
			var lip := space.intersect_ray(query)
			if not lip.is_empty() and absf(lip.position.y-at.y)<.02:
				goal = inward
				elevation = 0.
				hit = lip
		supports[foot] = Vector4(hit.normal.x,hit.normal.y,hit.normal.z,elevation)
		tilted_support = maxf(tilted_support,1.-hit.normal.y)
	balance = move_toward(balance,goal,_delta*.96)
	split_support = maxf(split_support,high-low)

func _process_modification() -> void:
	if not body.is_on_floor() or body.velocity.y > 1:
		locks.clear()
		pivoting = -1
		return
	var rig := get_skeleton()
	var moving := body.velocity.length()>.45
	if moving!=stepping:
		locks.clear()
		pivoting = -1
		stepping = moving
	if not is_zero_approx(balance):
		var root := rig.get_bone_global_pose(pelvis)
		root.origin.x += balance
		rig.set_bone_global_pose(pelvis,root)
	for chain: Array in chains:
		var foot: int = chain[2]
		var pose := rig.get_bone_global_pose(foot)
		probes[foot] = pose.origin-Vector3.RIGHT*balance
		var world := rig.global_transform * pose.origin
		var support: Vector4 = supports.get(foot,Vector4(0,1,0,0))
		var normal := rig.global_basis.inverse()*Vector3(support.x,support.y,support.z)
		var deck := body.global_position.y+support.w
		var height := world.y-body.global_position.y-.09
		if height>.055:
			locks.erase(foot)
			if pivoting==foot:
				pivoting = -1
			if height>.115:
				continue
			var flat := rig.get_bone_global_rest(foot).basis.orthonormalized()
			pose.basis = flat.slerp(pose.basis.orthonormalized(),smoothstep(.055,.115,height))
			rig.set_bone_global_pose(foot,pose)
			continue
		var weight := 1.0-smoothstep(.012,.055,height)
		var target := Vector3(world.x,deck+.09,world.z)
		if height<lerpf(.02,.036,smoothstep(8.,10.,body.velocity.length())) and not locks.has(foot):
			locks[foot] = target
			planted_yaw[foot] = rig.global_rotation.y
		if locks.has(foot):
			var pinned: Vector3 = locks[foot]
			pinned.y = target.y
			var slip := target.distance_to(pinned)
			# A sprint can move 183 mm in one physics tick. Allow the
			# ankle to finish its loaded phase before blending off the pin.
			var margin := .19*smoothstep(7.5,10.5,body.velocity.length())
			if stepping and body.velocity.length()<3.:
				margin = .095
			if slip>.205+margin:
				locks.erase(foot)
			else:
				target = target.lerp(pinned,1.0-smoothstep(.105+margin,.205+margin,slip))
		# One support foot at a time during an on-the-spot yaw change.
		var yaw := 0.0
		if locks.has(foot) and body.velocity.length()<.25:
			yaw = angle_difference(rig.global_rotation.y,planted_yaw[foot])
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
		# Blend lift independently from horizontal support. During swing
		# reduce toe-down pitch near the deck for actual boot clearance.
		var ankle := world.lerp(target,weight)
		if locks.has(foot):
			var pin := 1.-smoothstep(.034,.055,height)
			ankle.x = lerpf(ankle.x,target.x,pin)
			ankle.z = lerpf(ankle.z,target.z,pin)
		elif height>.02:
			ankle.y = maxf(ankle.y,deck+.122)
		var local := rig.to_local(ankle)
		var hip := rig.get_bone_global_pose(chain[0]).origin
		var knee := rig.get_bone_global_pose(chain[1]).origin
		var axis := (local-hip).normalized()
		var pole := Vector3.FORWARD.slide(axis).normalized()
		var length := hip.distance_to(knee)
		var shin := knee.distance_to(pose.origin)
		var span := clampf(hip.distance_to(local),absf(length-shin)+.00001,length+shin-.00001)
		var half := (span*span+length*length-shin*shin)/(2*span)
		var joint := hip+axis*half+pole*sqrt(maxf(0,length*length-half*half))
		align_joint(rig,chain[0],chain[1],joint)
		align_joint(rig,chain[1],foot,local)
		var result := rig.get_bone_global_pose(foot)
		if height>.02:
			weight = 1.
		result.basis = pose.basis.orthonormalized().slerp(Basis(Quaternion(Vector3.UP,normal.normalized()))*Basis(Vector3.UP,yaw)*rig.get_bone_global_rest(foot).basis.orthonormalized(),weight)
		rig.set_bone_global_pose(foot,result)

func align_joint(rig: Skeleton3D, parent: int, child: int, goal: Vector3) -> void:
	var pose := rig.get_bone_global_pose(parent)
	var axis := rig.get_bone_global_pose(child).origin-pose.origin
	pose.basis = Basis(Quaternion(axis.normalized(),(goal-pose.origin).normalized()))*pose.basis
	rig.set_bone_global_pose(parent,pose)

class_name AssetActor
extends Node3D
## Shared imported geometry, per-instance skeletons, semantic animation states and bone mounts.
var asset_key: String = ""
var skin_root: Node3D
var previous_input := Vector2.ZERO
var view_offset := 0.
var animation_tree: AnimationTree
var animation_player: AnimationPlayer
var playback: AnimationNodeStateMachinePlayback
var clips: Dictionary = {}
var socket: Node3D
var back_socket: Node3D
var skeleton: Skeleton3D
var current_state: StringName = &""
var requested_state: StringName = &"idle"
var action_remaining: float = 0.0
var model_bounds: AABB
static var invader_materials: Dictionary = {}

func fit_model(model: Node3D, target_height: float, vehicle_size: Vector3) -> void:
	if target_height <= 0 and vehicle_size == Vector3.ZERO:
		return
	var bounds := bounds_of(model)
	if vehicle_size != Vector3.ZERO and bounds.size.x > bounds.size.z:
		model.rotate_y(PI*0.5)
		bounds = bounds_of(model)
	var ratio := target_height / maxf(bounds.size.y,0.01)
	if vehicle_size != Vector3.ZERO:
		ratio = minf(vehicle_size.x/maxf(bounds.size.x,0.01),minf(vehicle_size.y/maxf(bounds.size.y,0.01),vehicle_size.z/maxf(bounds.size.z,0.01)))
	model.scale *= ratio
	model.position -= Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)*ratio
	model_bounds = bounds_of(model)

func bounds_of(model: Node3D) -> AABB:
	var result := AABB()
	var initialized := false
	for child in model.find_children("*","MeshInstance3D",true,false):
		var visual := child as MeshInstance3D
		if visual.mesh == null:
			continue
		var bounds: AABB = (global_transform.affine_inverse()*visual.global_transform)*visual.get_aabb()
		result = result.merge(bounds) if initialized else bounds
		initialized = true
	return result

func apply_invader_materials(model: Node3D) -> void:
	for visual in model.find_children("*","MeshInstance3D",true,false):
		for index in range(visual.mesh.get_surface_count()):
			var original: Material = visual.get_active_material(index)
			var key := original.get_instance_id() if original else 0
			if not invader_materials.has(key):
				var surface := ShaderMaterial.new()
				surface.shader = preload("res://shaders/invader_armor.gdshader")
				if original is StandardMaterial3D:
					surface.set_shader_parameter("source_tint",original.albedo_color)
					if original.albedo_texture:
						surface.set_shader_parameter("albedo_map",original.albedo_texture)
					if original.normal_texture:
						surface.set_shader_parameter("normal_map",original.normal_texture)
						surface.set_shader_parameter("use_normal",true)
				invader_materials[key] = surface
			visual.set_surface_override_material(index,invader_materials[key])

func bind(model: Node3D) -> void:
	skin_root = model
	var players := model.find_children("*","AnimationPlayer",true,false)
	var skeletons := model.find_children("*","Skeleton3D",true,false)
	for existing in model.find_children("*","AnimationTree",true,false):
		existing.active = false
	if not skeletons.is_empty():
		skeleton = skeletons[0] as Skeleton3D
		# Center the grip between the supplied hero's first two finger joints.
		var grip := Vector3(0,-0.035,-0.02)
		if asset_key == "hero" and skeleton.find_bone("Middle2.R") >= 0:
			grip = Vector3(0.012,-0.086,-0.032)
		socket = bone_mount(["righthand","handr","wristr"],"WeaponSocket",grip)
		back_socket = bone_mount(["upperchest","chest","spine2","spine02","torso"],"CapeSocket",Vector3(0,0.16,0.18))
		if asset_key == "kestrel":
			socket = bone_mount(["weaponsocketr"],"Grip",Vector3.ZERO)
			back_socket = bone_mount(["capesocket"],"Harness",Vector3.ZERO)
	if players.is_empty():
		return
	animation_player = players[0] as AnimationPlayer
	for library_name in animation_player.get_animation_library_list():
		var library := animation_player.get_animation_library(library_name).duplicate(true) as AnimationLibrary
		animation_player.remove_animation_library(library_name)
		animation_player.add_animation_library(library_name,library)
	if asset_key == "hero":
		add_airborne_poses()
	var aliases := {
		"idle":["idle","idleneutral","flyingidle"],
		"walk":["walk","run"], "run":["run","sprint","walk"],
		"hover":["jumpidle","hover","jump","fall","flyingidle"],
		"flight":["fly","fastflying","flight","flying","jump"],
		"attack":["attack","swordslash","slash","punchright","punch","headbutt","shoot","cleave"],
		"stagger":["hitreact","hitrecieve","hitreceive","hit","stagger"],
		"death":["death","die"]}
	var machine := AnimationNodeStateMachine.new()
	if asset_key == "hero":
		aliases["idle"] = ["idlesword","idle","idleneutral"]
	if asset_key == "kestrel":
		aliases = {
			"idle":["heroidleloop"], "walk":["herowalkfwdloop"], "run":["herorunfwdloop"],
			"sprint":["herosprintloop"], "hover":["herohoverloop"], "flight":["heroflightloop"],
			"ascent":["heroascentloop"], "dive":["herodiveloop"], "fall":["herofallloop"],
			"jump":["herojumpstartonce"], "launch":["heroflightstartonce"], "brake":["herobrakeonce"],
			"land":["herolandlightonce"], "impact":["herolandheavyonce"], "attack":["heroattackonce"],
			"left":["heroflightturnleftloop"], "right":["heroflightturnrightloop"],
			"side_l":["herostrafeleftloop"], "side_r":["herostraferightloop"],
			"backpedal":["herobackpedalloop"], "pivot_l":["heropivotleftloop"],
			"pivot_r":["heropivotrightloop"], "reverse":["heroreverseonce"],
			"push":["heropushonce"], "stop":["herostoponce"], "roll_in":["herolandrollonce"]}
	for state: String in aliases:
		var clip := match_clip(aliases[state])
		if clip == &"":
			continue
		var source := animation_player.get_animation(clip)
		# This actor owns its AnimationLibrary, while mesh/material resources stay shared.
		if asset_key != "kestrel":
			source.loop_mode = Animation.LOOP_NONE if state in ["attack","stagger","death"] else Animation.LOOP_LINEAR
		var animation := AnimationNodeAnimation.new()
		animation.animation = clip
		if state in ["walk","run","sprint","side_l","side_r","backpedal"]:
			var stride := AnimationNodeBlendTree.new()
			stride.add_node("Clip",animation)
			stride.add_node("Cadence",AnimationNodeTimeScale.new())
			stride.connect_node("Cadence",0,"Clip")
			stride.connect_node("output",0,"Cadence")
			machine.add_node(state,stride)
		else:
			machine.add_node(state,animation)
		if state == "attack":
			machine.add_node("attack_repeat",animation.duplicate())
		clips[state] = clip
	var states := clips.keys()
	if clips.has("attack"):
		states.append("attack_repeat")
	for from: String in states:
		for to: String in states:
			if from != to:
				var transition := AnimationNodeStateMachineTransition.new()
				transition.xfade_time = 0.14 if to in ["attack","attack_repeat","stagger"] else 0.2
				if asset_key == "kestrel":
					transition.xfade_time = 0.078 if to in ["jump","dive","impact","land","attack","sprint","run","push","stop","reverse","roll_in","side_l","side_r","backpedal"] else 0.15
				machine.add_transition(from,to,transition)
	if clips.is_empty():
		return
	animation_tree = AnimationTree.new()
	add_child(animation_tree)
	animation_tree.anim_player = animation_tree.get_path_to(animation_player)
	animation_tree.root_node = animation_tree.get_path_to(animation_player.get_node(animation_player.root_node))
	animation_tree.tree_root = machine
	animation_tree.active = true
	playback = animation_tree.get("parameters/playback")
	set_motion(&"idle")

func match_clip(aliases: Array) -> StringName:
	var names := animation_player.get_animation_list()
	# Exact semantic aliases win over Idle_Gun, Run_Back and other directional variations.
	for alias: String in aliases:
		for clip in names:
			if normalized(String(clip).get_slice("/",String(clip).get_slice_count("/")-1)) == alias:
				return clip
	for alias: String in aliases:
		for clip in names:
			if alias in normalized(String(clip)):
				return clip
	return &""

func normalized(value: String) -> String:
	return value.to_lower().replace("_","").replace(".","").replace("-","").replace(":","").replace(" ","")

func bone_mount(aliases: Array[String], label: String, offset: Vector3) -> Node3D:
	for alias in aliases:
		for index in range(skeleton.get_bone_count()):
			if not normalized(skeleton.get_bone_name(index)).ends_with(alias):
				continue
			var attachment := BoneAttachment3D.new()
			attachment.name = label+"Bone"
			attachment.bone_name = skeleton.get_bone_name(index)
			skeleton.add_child(attachment)
			var mount := Node3D.new()
			mount.name = label
			attachment.add_child(mount)
			var bone_rest := skeleton.global_transform*skeleton.get_bone_global_rest(index)
			# Compensate imported bone axes and model scale, retaining gameplay-sized accessories.
			mount.transform = bone_rest.affine_inverse()*Transform3D(global_basis,bone_rest.origin+global_basis*offset)
			return mount
	return null

func add_airborne_poses() -> void:
	if skeleton == null:
		return
	var library := AnimationLibrary.new()
	for state in ["Jump","Fly"]:
		if match_clip([state.to_lower(),"flying" if state == "Fly" else "hover"]) != &"":
			continue
		var pose := Animation.new()
		pose.length = 1.0
		pose.loop_mode = Animation.LOOP_LINEAR
		var root := animation_player.get_node(animation_player.root_node)
		var path := root.get_path_to(skeleton)
		var global_poses: Dictionary = {}
		for i in range(skeleton.get_bone_count()):
			var rest := skeleton.get_bone_rest(i)
			var parent_index := skeleton.get_bone_parent(i)
			var parent_pose: Transform3D = global_poses.get(parent_index,Transform3D.IDENTITY)
			var rotation := rest.basis.get_rotation_quaternion()
			var bone := skeleton.get_bone_name(i)
			var name_key := normalized(bone)
			if name_key.begins_with("upperarm"):
				var global_rest := skeleton.get_bone_global_rest(i)
				var side := -1.0 if name_key.ends_with("r") else 1.0
				var desired := Vector3(side*0.2,0.6,0.85) if state == "Fly" else Vector3(side*0.45,-0.7,0.25)
				var delta_rotation := Quaternion(global_rest.basis.y.normalized(),desired.normalized())
				var parent := skeleton.get_bone_parent(i)
				var parent_basis := skeleton.get_bone_global_rest(parent).basis if parent >= 0 else Basis.IDENTITY
				rotation = (parent_basis.inverse()*Basis(delta_rotation)*global_rest.basis).get_rotation_quaternion()
			elif name_key.begins_with("lowerleg"):
				rotation *= Quaternion(Vector3.RIGHT,0.35 if state == "Jump" else 0.12)
			elif name_key == "wristr" and state == "Fly":
				# Keep the hammer head above the fist as the arm reaches overhead.
				rotation = (parent_pose.basis.inverse()*skeleton.get_bone_global_rest(i).basis).orthonormalized().get_rotation_quaternion()
			global_poses[i] = parent_pose*Transform3D(Basis(rotation),rest.origin)
			var track := pose.add_track(Animation.TYPE_ROTATION_3D)
			pose.track_set_path(track,NodePath(String(path)+":"+bone))
			pose.rotation_track_insert_key(track,0,rotation)
		library.add_animation(state,pose)
	if not library.get_animation_list().is_empty():
		animation_player.add_animation_library("Valhalla",library)

const MotionFrame = preload("res://player/motion_frame.gd")

func apply_motion(frame: MotionFrame) -> void:
	if asset_key == "kestrel":
		flight_suit_motion(frame)
		return
	if frame.ability_interrupt or frame.mode == &"RECOVERY":
		action_remaining = 0
	elif frame.attack_interrupt:
		play_action(&"attack",0.42)
	match_stride(frame.horizontal_speed, 3.0, 8.5)
	set_motion(frame.locomotion())

var last_mode: StringName
var bank_response := 0.0

func reset_heading() -> void:
	previous_input = Vector2.ZERO
	view_offset = 0.
	skin_root.rotation.y = 0.

func directional(frame: MotionFrame, ordinary: StringName, dt: float) -> StringName:
	# The carrier tracks displacement. Offset the authored rig by the
	# clip's own axis, keeping the camera and equipped bones together.
	var state := ordinary
	var axis := 0.
	if frame.grounded and frame.horizontal_speed>.48:
		var v := frame.local_travel.normalized()
		if v.y>.71:
			state = &"backpedal"
			axis = PI
		elif absf(v.x)>.69:
			state = &"side_l" if v.x<0 else &"side_r"
			axis = PI*.5 if v.x<0 else -PI*.5
		if axis!=0.:
			animation_tree.set("parameters/%s/Cadence/scale"%state,clampf(frame.horizontal_speed/7.,.38,1.65))
	elif frame.grounded and absf(frame.turn_rate)>1.1:
		state = &"pivot_l" if frame.turn_rate>0 else &"pivot_r"
	var goal := wrapf(atan2(-frame.local_travel.x,-frame.local_travel.y)-axis,-PI,PI) if axis!=0. else 0.
	# Smooth in view space, including when the carrier turns 180 degrees.
	view_offset = rotate_toward(view_offset,goal,dt*10.)
	skin_root.rotation.y = angle_difference(rotation.y,view_offset)
	return state

func flight_suit_motion(frame: MotionFrame) -> void:
	var desired := frame.locomotion()
	var flight := frame.mode == &"FLIGHT"
	var dt := get_physics_process_delta_time()
	bank_response = lerpf(bank_response,clampf(frame.turn_rate,-4.0,4.0) if flight else 0.0,1-exp(-dt*7))
	# Reference speeds of the retargeted contact windows in Kestrel.blend.
	match_stride(frame.horizontal_speed,1.6,7.0/1.25)
	animation_tree.set("parameters/sprint/Cadence/scale",clampf(frame.horizontal_speed*.12,.8,1.5))
	if flight:
		if frame.vertical_velocity > 25:
			desired = &"ascent"
		elif absf(bank_response) > (0.38 if current_state in [&"left",&"right"] else 0.85):
			desired = &"left" if bank_response > 0 else &"right"
	elif frame.mode == &"DIVE":
		desired = &"dive"
	elif frame.mode == &"AIRBORNE":
		desired = &"fall"
	elif frame.grounded and frame.horizontal_speed > 9.5:
		desired = &"sprint"
	elif frame.grounded and frame.horizontal_speed > 3.6:
		desired = &"run"
	desired = directional(frame,desired,dt)
	var was := previous_input
	previous_input = frame.intent if frame.grounded else Vector2.ZERO
	if frame.ability_interrupt or frame.mode == &"RECOVERY":
		action_remaining = 0
		bank_response = 0
	elif frame.attack_interrupt:
		play_action(&"attack",0.42)
	elif frame.landing:
		var heavy := last_mode == &"DIVE" or frame.impact_speed > 20
		if not heavy and frame.horizontal_speed>1.:
			play_action(&"roll_in",.19)
		else:
			play_action(&"impact" if heavy else &"land",0.63 if heavy else 0.34)
	elif frame.takeoff:
		play_action(&"launch",0.51)
	elif frame.jump:
		play_action(&"jump",0.38)
	elif last_mode == &"FLIGHT" and frame.mode in [&"AIRBORNE",&"HOVER"]:
		play_action(&"brake",0.34)
	elif frame.grounded and action_remaining<=0. and was.dot(previous_input)<-.52:
		play_action(&"reverse",.218)
	elif frame.grounded and action_remaining<=0. and previous_input.is_zero_approx() and was.length()>.65 and frame.horizontal_speed>3.:
		play_action(&"stop",.19)
	elif frame.grounded and action_remaining<=0. and was.is_zero_approx() and previous_input.length()>.8 and frame.horizontal_speed<1.:
		play_action(&"push",.113)
	elif current_state != &"attack" and (frame.mode == &"DIVE" or
			(current_state in [&"land",&"impact"] and frame.horizontal_speed > 1.0
				and action_remaining < (.47 if current_state == &"impact" else .25)) or
			(current_state == &"jump" and frame.mode == &"HOVER")):
		action_remaining = 0
	last_mode = frame.mode
	set_motion(desired)

func match_stride(horizontal_speed: float, walk_reference: float, run_reference: float) -> void:
	if not animation_tree:
		return
	if clips.has("walk"):
		animation_tree.set("parameters/walk/Cadence/scale",clampf(horizontal_speed/walk_reference,0.4,2.4))
	if clips.has("run"):
		animation_tree.set("parameters/run/Cadence/scale",clampf(horizontal_speed/run_reference,0.5,1.65))

func set_motion(state: StringName) -> void:
	requested_state = state
	if state in [&"stagger",&"death"]:
		action_remaining = 0
	if action_remaining > 0 and state != &"death":
		return
	play_state(state)

func play_state(state: StringName, restart: bool = false) -> void:
	if playback == null:
		return
	var next: StringName = state if clips.has(String(state)) else (&"idle" if clips.has("idle") else StringName(clips.keys()[0]))
	if next != current_state or restart:
		if current_state == &"":
			playback.start(next,true)
		else:
			var destination := next
			if restart and next == &"attack" and playback.get_current_node() == &"attack":
				destination = &"attack_repeat"
			playback.travel(destination)
		current_state = next

func play_action(state: StringName = &"attack", duration: float = 0.45) -> void:
	if current_state == &"death":
		return
	action_remaining = duration
	play_state(state,true)

func _physics_process(delta: float) -> void:
	if action_remaining > 0:
		action_remaining = maxf(0,action_remaining-delta)
		if action_remaining == 0:
			play_state(requested_state)

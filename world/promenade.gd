extends Node3D
## Two short one-way demonstration circuits. Only the nearer one can be live.
## Read Jolt and player motion without turning moving scenery into landing anchors.
const CARS := 8
const WALKERS := 16
const IN_RADIUS := 160.
const OUT_RADIUS := 185.
var player: PlayerController
var hub := 0
var road := Curve3D.new()
var walk := Curve3D.new()
var cars := PackedFloat32Array()
var speeds := PackedFloat32Array()
var batches := {}
var people := PackedVector3Array()
var strides := PackedFloat32Array()
var offsets := PackedFloat32Array()
var pace := PackedFloat32Array()
var lane_stop := PackedFloat32Array()
const GROUPS := 4
const NEAR_SQ := 32.*32.
var obstacle_range := PackedFloat32Array()
var forward_range := PackedFloat32Array()
var side_room := PackedFloat32Array()
var delay := PackedFloat32Array()
var waiting := PackedFloat32Array()
var passing := PackedFloat32Array()
var plaza_yields := 0
var peak_walkers := 0
var peak_queries := 0
var work := 0
var detours := 0
var skins := []
var jackets := []
var responses := 0
var avoided := 0
var query := PhysicsRayQueryParameters3D.new()
var profiling := false
var last_agent_us := 0
var agent_us := 0
var driver_us := 0
var pedestrian_us := 0
var proximity_us := 0
var vehicle_rays := 0
var walk_rays := 0
var driving := false
var updates := 0
var yields := 0
const TYPES := ["Rigger","Commuter","Courier"]
const FLEET := ["Saloon","Ranger","Parcel","Service"]
const RADIUS := [.325,.384,.347,.395]
const STREET := preload("res://world/Promenade.glb")
enum Gesture { WALK, IDLE, TURN, STOP, START, LOOK, AVOID, REACT }
var atlas: ImageTexture
var distant := []
var coarse := PackedByteArray()
var rolling := PackedFloat32Array()
var pitch := PackedFloat32Array()
var gesture := PackedInt32Array()
var since := PackedFloat32Array()
var previous_pose := PackedInt32Array()
var pose := PackedInt32Array()
var cross_distance := 0.
var cross_direction := 1.
var cross_wait := 0.
var cross_reserve := false
var cross_at := 0.
var completed := 0
var zebra_stops := 0
var feet := PackedFloat32Array()

func _ready() -> void:
	player = get_parent().get_node("Player")
	circuit(road,68.5,50.6,7.)
	circuit(walk,60.4,43.,4.)
	cross_at = road.get_closest_offset(Vector3(-59,0,-50.6))
	var source := STREET.instantiate()
	var palette := FileAccess.get_file_as_bytes("res://world/Promenade.poses")
	assert(palette.size()==39*256*16)
	atlas = ImageTexture.create_from_image(Image.create_from_data(39,256,false,Image.FORMAT_RGBAF,palette))
	var fabric := ShaderMaterial.new()
	fabric.shader = preload("res://shaders/street_people.gdshader")
	fabric.set_shader_parameter("palette",atlas)
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://shaders/street_motor.gdshader")
	for i in TYPES.size():
		jackets.append(register(source,TYPES[i],"coat%d"%i,6 if i==0 else 5,fabric))
	for i in FLEET.size():
		skins.append(register(source,FLEET[i],"car%d"%i,2,paint))
		distant.append(register(source,FLEET[i]+"Far","far%d"%i,2,paint,true))
	source.free()
	rolling.resize(CARS)
	coarse.resize(CARS)
	pitch.resize(CARS)
	gesture.resize(WALKERS)
	since.resize(WALKERS)
	previous_pose.resize(WALKERS)
	pose.resize(WALKERS)
	feet.resize(WALKERS)
	obstacle_range.resize(WALKERS)
	forward_range.resize(WALKERS)
	side_room.resize(WALKERS)
	delay.resize(WALKERS)
	waiting.resize(WALKERS)
	passing.resize(WALKERS)
	query.collision_mask = 1
	query.exclude = [player.get_rid()]
	query.hit_from_inside = true
	strides.resize(WALKERS)
	offsets.resize(WALKERS)
	pace.resize(WALKERS)
	lane_stop.resize(CARS)
	people.resize(WALKERS)
	cars.resize(CARS)
	speeds.resize(CARS)
	hide()

func circuit(curve: Curve3D, w: float, d: float, r: float) -> void:
	curve.bake_interval = .42
	for corner in 4:
		var o := Vector3((w-r)*(1 if corner in [0,3] else -1),0,(d-r)*(1 if corner<2 else -1))
		for j in 9:
			var angle := (corner+j/8.)*PI*.5
			curve.add_point(o+Vector3(cos(angle)*r,0,sin(angle)*r))
	curve.add_point(curve.get_point_position(0))

func register(source: Node, model: String, key: String, count: int, mat: Material, far := false) -> MultiMesh:
	var sample := source.find_child(model,true,false) as MeshInstance3D
	assert(sample and sample.mesh.get_surface_count()==1,model)
	var data := MultiMesh.new()
	data.transform_format = MultiMesh.TRANSFORM_3D
	data.use_custom_data = true
	data.mesh = sample.mesh
	data.instance_count = count
	var visual := MultiMeshInstance3D.new()
	visual.name = model
	visual.multimesh = data
	visual.material_override = mat
	visual.extra_cull_margin = .48
	if far:
		visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(visual)
	batches[key] = data
	return data

func submit_walker(i: int, t: Transform3D, mode: Gesture, step: float, advance: float) -> void:
	if mode!=gesture[i]:
		previous_pose[i] = pose[i]
		gesture[i] = mode
		since[i] = 0.
	since[i] += step
	feet[i] = fposmod(feet[i]+advance/1.44,1.)
	var phase := feet[i]
	match mode:
		Gesture.IDLE,Gesture.LOOK:
			phase = fposmod(since[i]*.41,1.)
		Gesture.REACT:
			phase = minf(.62,since[i]*1.75) if advance<.001 else phase
		Gesture.STOP,Gesture.START:
			phase = minf(1.,since[i]*2.85)
	pose[i] = mode*32+roundi(phase*31.)
	people[i] = t.origin
	var type := i%3
	var body: MultiMesh = jackets[type]
	var scale_y: float = [.984,1.018,.962][type]+.013*(i%4)
	t.basis.y *= scale_y
	body.set_instance_transform(i/3,t)
	body.set_instance_custom_data(i/3,Color(pose[i],previous_pose[i],1.-smoothstep(0.,.145,since[i]),.83+.065*(i%5)))

# One of the sixteen pedestrians travels between opposite raised decks. A
# reservation uses distance along the bend, not line of sight through a corner.
func crossing_update(dt: float, local_player: Vector3) -> void:
	var i := WALKERS-1
	var at := Vector3(-59,0,-45.6-cross_distance)
	var direction := Vector3.FORWARD*cross_direction
	var to_player := local_player-at
	var blocked := absf(to_player.x)<.92 and absf(to_player.y)<2. and to_player.dot(direction)>0. and to_player.dot(direction)<1.1
	cross_wait = maxf(0.,cross_wait-dt)
	var velocity := 0.
	if cross_wait<.43:
		cross_reserve = true
	if cross_wait<=0. and not blocked:
		velocity = 1.51
		if (cross_distance<1.8 and cross_direction>0) or (cross_direction<0 and cross_distance>7.2 and cross_distance<9.4):
			for car in cars:
				var ahead := fposmod(cross_at-car,road.get_baked_length())
				if ahead<3.6 or ahead>road.get_baked_length()-3.4:
					velocity = 0.
	pace[i] = move_toward(pace[i],velocity,dt*4.6)
	var moved := pace[i]*dt
	cross_distance = clampf(cross_distance+cross_direction*moved,0.,16.8)
	if moved>0. and (cross_distance>=16.8 or cross_distance<=0.):
		cross_direction *= -1.
		cross_wait = 2.8
		cross_reserve = false
		pace[i] = 0.
		completed += 1
	at.z = -45.6-cross_distance
	at.y = .15*(1.-smoothstep(1.74,2.02,minf(cross_distance,16.8-cross_distance)))
	var yaw := PI if cross_direction>0 else 0.
	if cross_wait>1.96:
		yaw += PI*smoothstep(1.96,2.8,cross_wait)
	var state := Gesture.WALK if pace[i]>.1 else Gesture.LOOK
	if blocked:
		state = Gesture.REACT
		responses += 1
	submit_walker(i,Transform3D(Basis(Vector3.UP,yaw),at),state,dt,moved)

func on_path(curve: Curve3D, distance: float, lift: float) -> Transform3D:
	var length := curve.get_baked_length()
	var p := curve.sample_baked(fposmod(distance,length))
	var ahead := curve.sample_baked(fposmod(distance+.65,length))
	return Transform3D(Basis.looking_at(ahead-p,Vector3.UP,true),p+Vector3.UP*lift)

func clearance(at: Vector3, forward: Vector3, reach: float) -> float:
	var begin := Time.get_ticks_usec() if profiling else 0
	work += 1
	query.from = position+at+Vector3.UP*.73
	query.to = query.from+forward*reach
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if profiling:
		if driving:
			driver_us += Time.get_ticks_usec()-begin
			vehicle_rays += 1
		else:
			pedestrian_us += Time.get_ticks_usec()-begin
			walk_rays += 1
	return query.from.distance_to(hit.position) if hit else reach

func _physics_process(delta: float) -> void:
	var p := player.global_position
	if not p.is_finite():
		return
	if hub and p.distance_to(position)>OUT_RADIUS:
		hub = 0
		hide()
	var fresh := not hub
	if not hub:
		var candidate := Vector3(signf(p.x)*396,0,0)
		if absf(p.x)<180 or p.distance_to(candidate)>IN_RADIUS:
			return
		hub = signi(int(p.x))
		position = candidate
		cross_distance = 0.
		cross_direction = 1.
		cross_wait = .9
		cross_reserve = false
		since.fill(1.)
		gesture.fill(Gesture.WALK)
		pitch.fill(0.)
		rolling.fill(0.)
		for i in CARS:
			cars[i] = i*road.get_baked_length()/CARS
			speeds[i] = 7.
			lane_stop[i] = 15.
		for i in WALKERS:
			strides[i] = i*walk.get_baked_length()/(WALKERS-1)+sin(i*37.)*5.4
			offsets[i] = .55*sin(i*18.)
			pace[i] = 1.42
			obstacle_range[i] = 3.62
			forward_range[i] = 2.5
			side_room[i] = 0.
			waiting[i] = 0.
			passing[i] = 0.
			delay[i] = 0.
		show()
	var started := Time.get_ticks_usec() if profiling else 0
	work = 0
	var local_player := p-position
	var foot_traffic := absf(local_player.y)<2.5
	# The two zebra crossings on each approach have pedestrian priority.
	# Reserve a lane while the player waits on its curb or crosses it.
	var crossing := Vector3.ZERO
	if foot_traffic:
		if absf(absf(local_player.x)-59.)<1.7 and absf(absf(local_player.z)-50.6)<4.65:
			crossing = Vector3(signf(local_player.x)*59.,0,signf(local_player.z)*50.6)
		elif absf(absf(local_player.z)-41.)<1.6 and absf(absf(local_player.x)-68.5)<5.3:
			crossing = Vector3(signf(local_player.x)*68.5,0,signf(local_player.z)*41.)
	driving = true
	updates += 1
	var dt := minf(delta,.1)
	crossing_update(dt,local_player)
	for i in CARS:
		var t := on_path(road,cars[i],.01)
		var watch := Time.get_ticks_usec() if profiling else 0
		var stop_line := INF
		if cross_reserve and cross_distance<9.4:
			var arc := fposmod(cross_at-cars[i],road.get_baked_length())
			if arc>=3.6 and arc<17.:
				stop_line = arc-4.3
				zebra_stops += 1
		if t.origin.distance_squared_to(local_player)<22.*22.:
			var ahead := t.basis.transposed()*(local_player-t.origin)
			if ahead.z>=0 and ahead.z<14:
				var future := ahead+t.basis.transposed()*player.velocity*clampf((ahead.z-3.)/maxf(speeds[i],1.),0.,.48)
				if (absf(ahead.x)<1.72 and absf(ahead.y)<2.4) or (absf(future.x)<1.72 and absf(future.y)<2.4):
					stop_line = minf(stop_line,ahead.z-3.55)
			if crossing!=Vector3.ZERO:
				var stop := t.basis.transposed()*(crossing-t.origin)
				if stop.z>0. and stop.z<15. and absf(stop.x)<2.2:
					stop_line = minf(stop_line,stop.z-4.45)
					plaza_yields += 1
		if profiling:
			proximity_us += Time.get_ticks_usec()-watch
		# Refresh a pair each tick. Keep counting down the remaining
		# distance between samples, even at low rendering rates.
		if (updates+i)%GROUPS==0:
			lane_stop[i] = 16.
			for dx in [-.83,0.,.83]:
				lane_stop[i] = minf(lane_stop[i],clearance(t.origin+t.basis.x*dx,t.basis.z,16.))
		var gap := fposmod(cars[(i+1)%CARS]-cars[i],road.get_baked_length())
		var target := minf(9.5,maxf(0,(gap-6.)*1.4))
		var room := minf(gap-5.7,lane_stop[i]-2.85)
		if is_finite(stop_line):
			room = minf(room,stop_line)
			yields += 1
		room = maxf(0.,room)
		target = minf(target,minf(room*1.85,sqrt(18.*room)))
		var was_speed := speeds[i]
		speeds[i] = move_toward(speeds[i],target,dt*(14. if speeds[i]>target else 3.8))
		var advance := minf(speeds[i]*dt,room)
		cars[i] = fposmod(cars[i]+advance,road.get_baked_length())
		lane_stop[i] -= advance
		var kind := i%4
		var distance := t.origin.distance_squared_to(local_player)
		var far := distance>(72.*72. if coarse[i] else 82.*82.)
		if fresh or far!=bool(coarse[i]):
			coarse[i] = int(far)
			var hidden: MultiMesh = skins[kind] if far else distant[kind]
			hidden.set_instance_transform(i/4,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.00001),t.origin))
		var skin: MultiMesh = distant[kind] if far else skins[kind]
		rolling[i] = fposmod(rolling[i]+advance/RADIUS[kind],TAU)
		pitch[i] = lerpf(pitch[i],(was_speed-speeds[i])*.071,dt*9.)
		skin.set_instance_transform(i/4,t)
		skin.set_instance_custom_data(i/4,Color(rolling[i],pitch[i],float(was_speed>speeds[i]+.002),sin(cars[i]*1.8)*.007*speeds[i]/9.5))
	driving = false
	var simulated := 1
	for i in range(WALKERS-1):
		delay[i] += dt
		var sample := (updates+i)%GROUPS==0
		# A distant pedestrian is advanced in one accumulated 15 Hz step.
		# Close walkers still animate at 60 Hz using cached, counted-down rays.
		if not fresh and not sample and people[i].distance_squared_to(local_player)>NEAR_SQ:
			continue
		simulated += 1
		var step := minf(.1,delay[i])
		delay[i] = 0.
		var t := on_path(walk,strides[i],.15)
		var watch := Time.get_ticks_usec() if profiling else 0
		var nearby := foot_traffic and t.origin.distance_squared_to(local_player)<30.
		var delta_p := t.basis.transposed()*(local_player-t.origin) if nearby else Vector3.ZERO
		var home := .55*sin(i*18.)
		var lane := home
		var near_player := nearby and absf(delta_p.y)<2. and absf(delta_p.x)<2.35 and delta_p.z> -1. and delta_p.z<4.
		if profiling:
			proximity_us += Time.get_ticks_usec()-watch
		if sample:
			obstacle_range[i] = clearance(t.origin+t.basis.x*home-t.basis.z*.62,t.basis.z,3.62)
			forward_range[i] = clearance(t.origin+t.basis.x*offsets[i],t.basis.z,2.5)
		var obstacle := obstacle_range[i]
		if near_player:
			lane = -1.35 if delta_p.x>=0 else 1.35
			responses += 1
		elif obstacle<3.62:
			lane = passing[i] if passing[i]!=0. else (-1.35 if home>=0 else 1.35)
			avoided += 1
		else:
			passing[i] = 0.
		var change := move_toward(offsets[i],lane,step*1.68)-offsets[i]
		var pos := t.origin+t.basis.x*offsets[i]
		if sample:
			side_room[i] = 0.
			if absf(change)>.0001 and clearance(pos,t.basis.x*signf(change),.64)>.56:
				side_room[i] = signf(change)
		if side_room[i]*change>0.:
			offsets[i] += change
		t.origin += t.basis.x*offsets[i]
		var room := forward_range[i]-.53
		waiting[i] = waiting[i]+step if room<.14 and obstacle<3.62 and not near_player else 0.
		if waiting[i]>.64:
			passing[i] = -signf(lane)*1.35
			waiting[i] = 0.
			detours += 1
		if near_player and absf(delta_p.x-offsets[i])<1.:
			room = minf(room,delta_p.z-1.)
		var gap := fposmod(strides[(i+1)%(WALKERS-1)]-strides[i],walk.get_baked_length())
		room = maxf(0.,minf(room,gap-1.12))
		var old_pace := pace[i]
		pace[i] = move_toward(pace[i],minf(1.39+.17*sin(i*4.),room*1.67),step*4.2)
		var advance := minf(room,pace[i]*step)
		forward_range[i] -= advance
		strides[i] = fposmod(strides[i]+advance,walk.get_baked_length())
		var mode := Gesture.WALK
		if near_player:
			mode = Gesture.REACT
			t.basis *= Basis(Vector3.UP,clampf((delta_p.x-offsets[i])*.32,-.53,.53)*smoothstep(4.,1.,delta_p.z))
		elif pace[i]<.06:
			mode = Gesture.LOOK if waiting[i]>.4 else Gesture.IDLE
		elif old_pace>pace[i] and room<1.:
			mode = Gesture.STOP
		elif pace[i]<1.1 and old_pace<pace[i]:
			mode = Gesture.START
		elif obstacle<3.62:
			mode = Gesture.AVOID
		elif absf(t.basis.z.x)>.14 and absf(t.basis.z.z)>.14:
			mode = Gesture.TURN
		submit_walker(i,t,mode,step,advance)
	peak_walkers = maxi(peak_walkers,simulated)
	peak_queries = maxi(peak_queries,work)
	if profiling:
		last_agent_us = Time.get_ticks_usec()-started
		agent_us += last_agent_us

extends Node3D
## Two short one-way demonstration circuits. Only the nearer one can be live.
## Read Jolt and player motion without turning moving scenery into landing anchors.
const CARS := 8
const WALKERS := 16
const IN_RADIUS := 160.
const OUT_RADIUS := 185.
const PAINT := ["ac4936","efdfbd","506e79","d99043"]
const JACKETS := ["34485c","b06437","487875","80494c"]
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
var arms := []
var legs := []
var responses := 0
var avoided := 0
var arrays := {}
var query := PhysicsRayQueryParameters3D.new()
var profiling := false
var agent_us := 0
var driver_us := 0
var pedestrian_us := 0
var proximity_us := 0
var vehicle_rays := 0
var walk_rays := 0
var driving := false
var updates := 0
var yields := 0
var box := BoxMesh.new()
var orb := SphereMesh.new()
var wheel := CylinderMesh.new()
var finish := StandardMaterial3D.new()

func _ready() -> void:
	player = get_parent().get_node("Player")
	orb.radial_segments = 10
	orb.rings = 5
	wheel.radial_segments = 14
	wheel.height = 1
	wheel.rings = 1
	finish.vertex_color_use_as_albedo = true
	finish.roughness = .55
	finish.metallic = .13
	circuit(road,68.5,50.6,7.)
	circuit(walk,60.4,43.,4.)
	for i in 4:
		vehicle(i)
		walker(i)
	for palette in 4:
		skins.append(batches["car%d"%palette])
		jackets.append(batches["coat%d"%palette])
		arms.append(batches["arm%d"%palette])
		legs.append(batches["leg%d"%palette])
	arrays.clear()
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

# Bake small coloured solid parts once, then submit four bodies per clothing
# palette as instances. Legs and arms swing about hip and shoulder pivots.
func piece(st: SurfaceTool, mesh: PrimitiveMesh, p: Vector3, size: Vector3, color: String, tilt := 0.) -> void:
	if not arrays.has(mesh):
		arrays[mesh] = mesh.get_mesh_arrays()
	var shape: Array = arrays[mesh]
	var tint := Color(color).srgb_to_linear()
	var verts: PackedVector3Array = shape[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = shape[Mesh.ARRAY_NORMAL]
	var m := Basis(Vector3.FORWARD,tilt)*Basis.from_scale(size)
	var n := m.inverse().transposed()
	for index in shape[Mesh.ARRAY_INDEX]:
		st.set_color(tint)
		st.set_normal((n*normals[index]).normalized())
		st.add_vertex(p+m*verts[index])

func start_mesh() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st

func register(st: SurfaceTool, key: String, count: int) -> void:
	st.index()
	st.optimize_indices_for_cache()
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = st.commit()
	multi.instance_count = count
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = finish
	add_child(node)
	batches[key] = multi

# Eight-sided cross sections across the wheelbase with tapered glass and
# clipped body corners. Roof and shoulder widths vary along the length.
func coachwork(st: SurfaceTool, rows: Array, color: String) -> void:
	var prior: Array[Vector3] = []
	for row in rows:
		var w: float = row[1]
		var z: float = row[2]
		var cut: float = row[3]
		var ring: Array[Vector3] = []
		for xz in [Vector2(-w+cut,z),Vector2(w-cut,z),Vector2(w,z-cut),Vector2(w,-z+cut),
				Vector2(w-cut,-z),Vector2(-w+cut,-z),Vector2(-w,-z+cut),Vector2(-w,z-cut)]:
			ring.append(Vector3(xz.x,row[0],xz.y+row[4]))
		if not prior.is_empty():
			for i in 8:
				var j := (i+1)%8
				var normal: Vector3 = (prior[j]-prior[i]).cross(ring[i]-prior[i]).normalized()
				for pt in [prior[i],ring[i],prior[j],prior[j],ring[i],ring[j]]:
					st.set_normal(normal)
					st.set_color(Color(color).srgb_to_linear())
					st.add_vertex(pt)
		prior = ring
	for i in range(1,7):
		for pt in [prior[0],prior[i+1],prior[i]]:
			st.set_normal(Vector3.UP)
			st.set_color(Color(color).srgb_to_linear())
			st.add_vertex(pt)

func vehicle(idx: int) -> void:
	var st := start_mesh()
	var paint: String = PAINT[idx]
	var van := idx==1
	var cap := 1.89 if van else 1.43
	piece(st,box,Vector3(0,.43,0),Vector3(1.83,.28,4.36),"233039")
	coachwork(st,[[.35,.89,2.12,.18,0],[.57,.96,2.24,.23,0],[.87,.947,2.23,.21,0],
		[.973,.891,2.11,.24,-.02],[1.015,.88,1.58,.21,-.21]],paint)
	coachwork(st,[[1.016,.86,1.57,.22,-.21],[cap,.715,1.04,.2,-.31]],"1d3443")
	coachwork(st,[[cap,.74,1.1,.2,-.31],[cap+.06,.688,.99,.15,-.31]],paint)
	for z in [-1,1]:
		piece(st,box,Vector3(0,.51,z*2.195),Vector3(1.46,.045,.134),"879397")
		piece(st,box,Vector3(0,.41,z*2.137),Vector3(1.63,.084,.126),"262930")
	if van:
		piece(st,box,Vector3(0,1.43,-1.06),Vector3(1.86,.96,2.22),paint)
	for s in [-1,1]:
		for z in [-1.4,1.4]:
			piece(st,wheel,Vector3(s*.892,.35,z),Vector3(.68,.23,.68),"141922",PI*.5)
			piece(st,wheel,Vector3(s*1.017,.35,z),Vector3(.43,.034,.43),"acb6b8",PI*.5)
			piece(st,wheel,Vector3(s*1.04,.35,z),Vector3(.215,.024,.215),"47545e",PI*.5)
		piece(st,box,Vector3(s*.79,(cap+1.)/2,-.32),Vector3(.062,cap-.99,.11),paint,s*-.285)
		piece(st,box,Vector3(s*.916,.94,-.16),Vector3(.057,.032,3.14),"bac5c7")
		piece(st,box,Vector3(s*.964,.45,0),Vector3(.047,.12,2.16),"23282c")
		for z in [-1.15,-.16]:
			piece(st,box,Vector3(s*.955,.849,z),Vector3(.061,.045,.21),"bac5c7")
		piece(st,box,Vector3(s*.99,1.1,.86),Vector3(.21,.125,.28),paint)
		piece(st,box,Vector3(s*.587,.822,2.228),Vector3(.57,.142,.045),"fff3be")
		piece(st,box,Vector3(s*.651,.82,-2.226),Vector3(.42,.166,.056),"ff4726")
	piece(st,box,Vector3(0,.62,2.23),Vector3(1.09,.19,.044),"142029")
	piece(st,box,Vector3(0,.68,-2.244),Vector3(.51,.15,.044),"eee6c4")
	register(st,"car%d"%idx,CARS/4)

func walker(idx: int) -> void:
	var st := start_mesh()
	var cloth: String = JACKETS[idx]
	var skin: String = ["ac6849","d6a179","965c42","d29b68"][idx]
	piece(st,orb,Vector3(0,1.18,0),Vector3(.47,.68,.33),cloth)
	piece(st,box,Vector3(0,1.05,0),Vector3(.405,.35,.306),cloth)
	piece(st,orb,Vector3(0,1.63,.025),Vector3(.252,.32,.27),skin)
	piece(st,orb,Vector3(0,1.711,-.013),Vector3(.27,.218,.292),"3c2926")
	piece(st,box,Vector3(0,1.489,0),Vector3(.14,.16,.128),skin)
	piece(st,box,Vector3(0,1.23,-.161),Vector3(.32,.39,.14),"443e38")
	# Collars, shoulder straps, cap peaks and jacket hems.
	piece(st,orb,Vector3(0,1.45,0),Vector3(.38,.108,.35),"252e37")
	piece(st,box,Vector3(0,.973,0),Vector3(.42,.066,.317),"212e35")
	for side in [-1,1]:
		piece(st,box,Vector3(side*.146,1.28,.122),Vector3(.048,.415,.056),"453930",side*.14)
		piece(st,box,Vector3(side*.103,1.607,.031),Vector3(.051,.089,.065),skin)
	piece(st,box,Vector3(0,1.597,.153),Vector3(.041,.052,.044),skin)
	if idx%2==0:
		piece(st,orb,Vector3(0,1.722,0),Vector3(.282,.224,.301),cloth)
		piece(st,box,Vector3(0,1.699,.146),Vector3(.235,.025,.155),cloth)
	else:
		piece(st,box,Vector3(0,1.638,.143),Vector3(.223,.045,.033),"222936")
		piece(st,box,Vector3(0,1.178,-.235),Vector3(.29,.136,.08),cloth)
	register(st,"coat%d"%idx,WALKERS/4)
	st = start_mesh()
	piece(st,orb,Vector3(0,-.275,0),Vector3(.132,.65,.15),cloth)
	piece(st,orb,Vector3(0,-.604,0),Vector3(.102,.168,.113),skin)
	register(st,"arm%d"%idx,WALKERS/2)
	st = start_mesh()
	piece(st,orb,Vector3(0,-.215,0),Vector3(.188,.61,.198),"2b3640")
	piece(st,box,Vector3(0,-.617,-.01),Vector3(.127,.475,.155),"35404c")
	piece(st,box,Vector3(0,-.845,.043),Vector3(.157,.104,.276),"252426")
	register(st,"leg%d"%idx,WALKERS/2)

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
		for i in CARS:
			cars[i] = i*road.get_baked_length()/CARS
			speeds[i] = 7.
			lane_stop[i] = 15.
		for i in WALKERS:
			strides[i] = i*walk.get_baked_length()/WALKERS+sin(i*37.)*5.4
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
	for i in CARS:
		var t := on_path(road,cars[i],.01)
		var watch := Time.get_ticks_usec() if profiling else 0
		var stop_line := INF
		if t.origin.distance_squared_to(local_player)<22.*22.:
			var ahead := t.basis.transposed()*(local_player-t.origin)
			if ahead.z>=0 and ahead.z<14:
				var future := ahead+t.basis.transposed()*player.velocity*clampf((ahead.z-3.)/maxf(speeds[i],1.),0.,.48)
				if (absf(ahead.x)<1.72 and absf(ahead.y)<2.4) or (absf(future.x)<1.72 and absf(future.y)<2.4):
					stop_line = ahead.z-3.55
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
		speeds[i] = move_toward(speeds[i],target,dt*(14. if speeds[i]>target else 3.8))
		var advance := minf(speeds[i]*dt,room)
		cars[i] = fposmod(cars[i]+advance,road.get_baked_length())
		lane_stop[i] -= advance
		skins[i%4].set_instance_transform(i/4,t)
	driving = false
	var simulated := 0
	for i in WALKERS:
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
		var gap := fposmod(strides[(i+1)%WALKERS]-strides[i],walk.get_baked_length())
		room = maxf(0.,minf(room,gap-1.12))
		pace[i] = move_toward(pace[i],minf(1.39+.17*sin(i*4.),room*1.67),step*4.2)
		var advance := minf(room,pace[i]*step)
		forward_range[i] -= advance
		strides[i] = fposmod(strides[i]+advance,walk.get_baked_length())
		var phase := strides[i]*4.4
		var swing_weight := minf(1.,pace[i]/1.22)
		t.origin.y += .024*absf(sin(phase))*swing_weight
		if near_player:
			t.basis *= Basis(Vector3.UP,clampf((delta_p.x-offsets[i])*.32,-.53,.53)*smoothstep(4.,1.,delta_p.z))
		people[i] = t.origin
		jackets[i%4].set_instance_transform(i/4,t)
		for side in 2:
			var s := side*2-1
			var swing := sin(phase)*s*.43*swing_weight
			var arm := Transform3D(Basis(Vector3.RIGHT,-swing),Vector3(s*.24,1.391,0))
			var leg := Transform3D(Basis(Vector3.RIGHT,swing),Vector3(s*.101,.899,0))
			arms[i%4].set_instance_transform(i/4*2+side,t*arm)
			legs[i%4].set_instance_transform(i/4*2+side,t*leg)
	peak_walkers = maxi(peak_walkers,simulated)
	peak_queries = maxi(peak_queries,work)
	if profiling:
		agent_us += Time.get_ticks_usec()-started

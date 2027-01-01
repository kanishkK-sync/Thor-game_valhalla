extends Node3D
## No physics or detailed meshes are kept on the far skyline nodes.
const Cell = preload("res://world/city_cell.gd")
const REQUEST := 128.
const KEEP := 161.
const GUARD := 48.
# Identical immutable solids share a physics resource across active blocks.
var shapes := {}
var cylinders := {}
var active := {}
var skyline := {}
var pending := {}
var loads := 0
var unloads := 0
var urgent := 0
var peak := 0
var worst_us := 0
var last_mount_us := 0
var mounted_at := 0
var shape_us := 0
var packing_us := 0
var batch_us := 0
var publication_us := 0
var shape_count := 0
var scan_origin := Vector2.ZERO
var scan_radius := 0.
var skipped_scans := 0
var player: PlayerController
var arena: Node3D

func _ready() -> void:
	arena = get_parent()
	player = arena.get_node("Player")
	process_physics_priority = -50
	var far_material := ShaderMaterial.new()
	far_material.shader = preload("res://shaders/district_skyline.gdshader")
	for col in range(-3,4):
		if col==0:
			continue
		for row in range(Cell.FIRST,Cell.LAST+1):
			var id := Vector2i(col,row)
			var shell := Cell.new()
			shell.build(id,false)
			var far := Node3D.new()
			far.name = "Skyline_%d_%d"%[col,row]
			# Collapse all non-cylindrical proxy instances into one draw.
			var far_kit := Cell.new()
			var slots := {"wall":1,"asphalt":2,"quay":3,"glass":4}
			for style in shell.groups:
				var target := "round" if style=="round" else "matte"
				if not far_kit.groups.has(target):
					far_kit.groups[target] = []
				for item in shell.groups[style]:
					var tint: Color = item[1]
					if style in ["matte","round","glass"]:
						tint = tint.srgb_to_linear()
					tint.a = float(slots.get(style,0))*.2
					far_kit.groups[target].append([item[0],tint])
			arena.batch(far_kit,far)
			for visual: MultiMeshInstance3D in far.get_children():
				visual.material_override = far_material
				visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			skyline[id] = far
			add_child(far)

func distance_to_cell(p: Vector3, key: Vector2i) -> float:
	var d := (p-Cell.center(key)).abs()
	return Vector2(maxf(0,d.x-72),maxf(0,d.z-54)).length()

func mount(key: Vector2i, kit: Cell) -> void:
	var start := Time.get_ticks_usec()
	var body := StaticBody3D.new()
	body.name = "Block_%d_%d"%[key.x,key.y]
	for i in kit.solids.size():
		var box: AABB = kit.solids[i]
		# A shape owner keeps a local transform and a shared shape on
		# the static body without creating one scene node per primitive.
		var owner_id := body.create_shape_owner(body)
		body.shape_owner_set_transform(owner_id,Transform3D(Basis.IDENTITY,box.get_center()))
		if kit.drums.has(i):
			if not cylinders.has(box.size):
				var cylinder := CylinderShape3D.new()
				cylinder.radius = box.size.x*.5
				cylinder.height = box.size.y
				cylinders[box.size] = cylinder
			body.shape_owner_add_shape(owner_id,cylinders[box.size])
		else:
			if not shapes.has(box.size):
				var cube := BoxShape3D.new()
				cube.size = box.size
				shapes[box.size] = cube
			body.shape_owner_add_shape(owner_id,shapes[box.size])
	var shaped := Time.get_ticks_usec()
	shape_count += kit.solids.size()
	shape_us += shaped-start
	packing_us += kit.packing_us
	arena.batch(kit,body)
	var assembled := Time.get_ticks_usec()
	batch_us += assembled-shaped
	add_child(body)
	skyline[key].hide()
	active[key] = body
	loads += 1
	peak = maxi(active.size(),peak)
	publication_us += Time.get_ticks_usec()-assembled
	mounted_at = Time.get_ticks_usec()
	last_mount_us = mounted_at-start
	worst_us = maxi(worst_us,last_mount_us)

func resolve(key: Vector2i) -> Cell:
	var task: Dictionary = pending[key]
	WorkerThreadPool.wait_for_task_completion(task.ticket)
	pending.erase(key)
	return task.kit

func _process(_delta: float) -> void:
	# Submit at most one prefetched block per rendered frame. This keeps
	# mesh construction out of catch-up physics ticks. Collision and visual
	# publication remain atomic, and mount timing includes both.
	if pending.is_empty():
		return
	var p := player.global_position
	if player.recovery.invalid(player.global_transform,player.velocity):
		p = player.recovery.anchor.origin
	if not p.is_finite():
		return
	for key: Vector2i in pending.keys():
		if WorkerThreadPool.is_task_completed(pending[key].ticket):
			var kit := resolve(key)
			scan_radius = 0.
			if distance_to_cell(p,key)<KEEP:
				mount(key,kit)
				break

func _physics_process(_delta: float) -> void:
	var p := player.global_position
	if player.recovery.invalid(player.global_transform,player.velocity):
		p = player.recovery.anchor.origin
	if not p.is_finite():
		return
	# A block's planar distance can only change by the distance travelled.
	# Cache the smallest margin to a load or eviction boundary. Never skip
	# pending completions, large recovery jumps or a change of district.
	var here := Vector2(p.x,p.z)
	if pending.is_empty() and here.distance_squared_to(scan_origin)<scan_radius*scan_radius:
		skipped_scans += 1
		return
	scan_origin = here
	scan_radius = 0.
	# Rows beyond the search window start at least 216 m away.
	var margin := 16.
	for key: Vector2i in active.keys():
		var d := distance_to_cell(p,key)
		if d>KEEP:
			var body: StaticBody3D = active[key]
			remove_child(body)
			body.queue_free()
			active.erase(key)
			skyline[key].show()
			unloads += 1
		else:
			margin = minf(margin,KEEP-d)
	if absf(p.x)<180.-REQUEST:
		scan_radius = minf(margin,180.-REQUEST-absf(p.x))
		return
	var next := Vector2i.ZERO
	var best := INF
	# Resolve competing requests toward the predicted corridor. Current
	# position still owns the hard guard, residency and eviction tests.
	var ahead := p+player.velocity.limit_length(48.)*.65
	# This search covers only the current side and nearby rows. Even when the
	# pilot reverses, all directions have a full second of safety at 48 m/s.
	var row := Cell.address(p).y
	for x in range(1,4):
		for y in range(maxi(Cell.FIRST,row-2),mini(Cell.LAST,row+2)+1):
			var key := Vector2i(x*signi(int(p.x)),y)
			if active.has(key):
				continue
			var d := distance_to_cell(p,key)
			if d<=GUARD:
				# Also covers an instant recovery to a previously evicted anchor.
				var kit: Cell
				if pending.has(key):
					kit = resolve(key)
				else:
					kit = Cell.new()
					kit.build(key,true)
				urgent += 1
				mount(key,kit)
			elif d>=REQUEST:
				margin = minf(margin,d-REQUEST)
			elif not pending.has(key):
				var score := .45*d+.55*distance_to_cell(ahead,key)
				if score<best:
					best = score
					next = key
	if next.x!=0 and pending.size()<2:
		var kit := Cell.new()
		pending[next] = {"kit":kit,"ticket":WorkerThreadPool.add_task(kit.build.bind(next,true))}
	elif next.x==0 and pending.is_empty():
		scan_radius = margin

func _exit_tree() -> void:
	for key: Vector2i in pending.keys():
		resolve(key)

extends "res://tests/districts.gd"
## An isolated paired experiment. The normal districts scene always checks both hubs.
var quiet := false
var previous_tick := 0
var continuous := false
var began := 0
var busy_entries := 0

func _process(delta: float) -> void:
	if not continuous:
		super(delta)
		return
	var label := recording
	if label.is_empty():
		recording = "approach"
	last_frame = previous_tick
	super(delta)
	if last_frame-previous_tick>33333:
		print("QUAY_STALL at_ms=",last_frame/1000-began," gap_us=",last_frame-previous_tick,
			" section=",recording," focus=",get_window().has_focus()," pos=",hero.global_position,
			" cells=",cell_count()," loads=",load_count()," mount_us=",stream.last_mount_us,
			" mount_age_us=",last_frame-stream.mounted_at," hub=",life.hub," last_agent_us=",life.last_agent_us,
			" resources=",Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
			" gpu_ms=",RenderingServer.viewport_get_measured_render_time_gpu(viewport))
	previous_tick = last_frame
	recording = label

func confirm_yards() -> void:
	if quiet:
		check(life.hub==0 and not life.visible,"control has no active circuit")
	else:
		super()

func confirm_circuits() -> void:
	if quiet:
		check(life.updates==0 and life.hub==0,"control did no agent work")
	else:
		super()

func street_views(side: int) -> void:
	if quiet:
		await ticks(40)
	else:
		await super(side)

func itinerary() -> void:
	var args := OS.get_cmdline_user_args()
	quiet = "--no-agents" in args
	var long_run := "--district-soak" in args
	check(not (quiet and long_run),"soak always exercises both street circuits")
	life.profiling = true
	life.set_physics_process(not quiet)
	began = Time.get_ticks_msec()
	previous_tick = Time.get_ticks_usec()
	continuous = long_run
	await super()
	report("itinerary")
	if long_run and not failures:
		# The first route ends braking over the west boulevard. Repeat
		# crossings without teleporting or skipping the approach frames.
		var side := -1
		var minimum := 600000
		while not failures and (Time.get_ticks_msec()-began<minimum or busy_entries<2):
			await descend_to_street()
			var before: int = life.updates
			await street_views(side)
			check(life.hub==side and life.updates>=before+38,"working street circuit")
			busy_entries += 1
			side = -side
			hero.look(Vector2(angle_difference(hero.rotation.y,-side*PI/2),0))
			await launch(.32)
			await leg(Vector3(side*396,10,-54),1240)
			await brake()
			end_action("jump")
			check(holes==0 and missing==0 and stream.urgent==0 and stream.peak<=16 and max_step<1.05,"continuous repeated crossing")
			print("QUAY_CROSS ",busy_entries," side=",side," elapsed=",Time.get_ticks_msec()-began,
				" agents=",life.updates," nodes=",get_tree().get_node_count(),
				" orphans=",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
		continuous = false
		report("soak")
		var elapsed := Time.get_ticks_msec()-began
		check(elapsed>=minimum and busy_entries>=2 and life.updates>2000,"ten minutes with occupied streets")
		print("QUAY_METROPOLIS elapsed_ms=",elapsed," crossings=",busy_entries," metres=",distance_run,
			" holes=",holes," missing=",missing," probes=",probes," urgent=",stream.urgent," peak=",stream.peak)

func report(label: String) -> void:
	var other: int = life.agent_us-life.driver_us-life.pedestrian_us-life.proximity_us
	print("QUAY_COST phase=",label," agents=",int(not quiet)," ticks=",life.updates,
		" pedestrian_us=",life.pedestrian_us," vehicle_us=",life.driver_us," proximity_us=",life.proximity_us,
		" navigation_pose_us=",other," agent_us=",life.agent_us," walker_rays=",life.walk_rays,
		" vehicle_rays=",life.vehicle_rays," shapes=",stream.shape_count," loads=",stream.loads,
		" shapes_us=",stream.shape_us," batch_us=",stream.batch_us," publish_us=",stream.publication_us,
		" mount_max_us=",stream.worst_us," packing_us=",stream.packing_us,
		" peak_queries=",life.peak_queries," scans_saved=",stream.skipped_scans)

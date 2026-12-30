extends RefCounted
## Wall-clock hit stops expire independently of the simulation rate.
enum State { NORMAL, PAUSED, HIT_STOP, CINEMATIC_SLOW, RECOVERY }
var state := State.NORMAL
var hit_until := 0
var cinematic := false

func _apply(next: State) -> void:
	state = next
	match next:
		State.CINEMATIC_SLOW: Engine.time_scale = 0.32
		State.HIT_STOP: Engine.time_scale = 0.05
		_: Engine.time_scale = 1.0

func hit_stop(milliseconds: int) -> void:
	if state in [State.NORMAL, State.HIT_STOP]:
		hit_until = maxi(hit_until, Time.get_ticks_msec() + milliseconds)
		_apply(State.HIT_STOP)

func tick() -> void:
	if state == State.HIT_STOP and Time.get_ticks_msec() >= hit_until:
		clear_hit()

func clear_hit() -> void:
	hit_until = 0
	if state == State.HIT_STOP:
		_apply(State.NORMAL)

func set_cinematic(active: bool) -> void:
	cinematic = active
	hit_until = 0
	if state != State.PAUSED:
		_apply(State.CINEMATIC_SLOW if active else State.NORMAL)

func pause(tree: SceneTree) -> void:
	hit_until = 0
	_apply(State.PAUSED)
	tree.paused = true

func resume(tree: SceneTree) -> void:
	_apply(State.CINEMATIC_SLOW if cinematic else State.NORMAL)
	tree.paused = false

func recover() -> void:
	hit_until = 0
	cinematic = false
	if state != State.PAUSED:
		_apply(State.RECOVERY)
		_apply(State.NORMAL)

func release(tree: SceneTree) -> void:
	cinematic = false
	hit_until = 0
	resume(tree)

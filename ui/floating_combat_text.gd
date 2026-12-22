extends Control
## Fixed slots projected from world space. No per-hit nodes or tweens.
const CAPACITY := 16
var labels: Array[Label] = []
var points := PackedVector3Array()
var ages := PackedFloat32Array()
var cursor := 0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	points.resize(CAPACITY)
	ages.resize(CAPACITY)
	for i in CAPACITY:
		var item := Label.new()
		item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		item.size = Vector2(240,34)
		item.pivot_offset = item.size*0.5
		item.add_theme_font_size_override("font_size",19)
		item.add_theme_constant_override("outline_size",5)
		item.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(item)
		labels.append(item)
	reset_showcase()
	add_to_group("showcase_reset")
	EventBus.damage_popup.connect(pop)

func reset_showcase() -> void:
	cursor = 0
	ages.fill(1)
	for item in labels:
		item.hide()

func pop(point: Vector3, amount: int, attack: StringName, broken: bool) -> void:
	var item := labels[cursor]
	var prefix := ""
	if broken:
		prefix = "SHIELD BREAK!  "
	elif attack == &"slam":
		prefix = "SLAM!  "
	elif amount >= 250:
		prefix = "CRIT!  "
	item.text = prefix + (str(amount) if amount else "")
	item.modulate = Color.WHITE if prefix.is_empty() else Color("ffda88")
	points[cursor] = point
	ages[cursor] = 0
	cursor = (cursor+1)%CAPACITY

func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if not camera:
		return
	var occupied: Array[Rect2] = []
	for i in CAPACITY:
		if ages[i] >= 1:
			continue
		ages[i] += delta*1.35
		var t := ages[i]
		var item := labels[i]
		item.visible = t < 1 and camera.is_position_in_frustum(points[i])
		if item.visible:
			item.position = camera.unproject_position(points[i])-item.pivot_offset + Vector2((i%3-1)*22,-85*t-(i%2)*18)
			# Stack nearby impacts above the target, even when several bolts land together.
			var bounds := Rect2(item.position+Vector2(10,0), Vector2(220,34))
			for attempt in 5:
				var blocked := false
				for previous in occupied:
					if bounds.intersects(previous):
						blocked = true
						break
				if not blocked:
					break
				bounds.position.y -= 35
			if bounds.position.y < 150 or bounds.position.y < item.position.y-140:
				item.hide()
				continue
			occupied.append(bounds)
			item.position.y = bounds.position.y
			item.scale = Vector2.ONE*(1+0.32*sin(minf(t*6,1)*PI))
			item.modulate.a = 1-smoothstep(0.55,1,t)

extends CanvasLayer
## Compact combat readout with smoothly animated energy and optional help.
var mode_label: Label
var wave_label: Label
var charge_label: Label
var charge_bar: ProgressBar
var health_label: Label
var reticle: Label
var help: Label
var target_charge: float = 1.0
var speed_lines: ShaderMaterial

func label(parent: Node, text: String, size: int, color: Color) -> Label:
	var result := Label.new()
	result.text = text
	result.add_theme_font_size_override("font_size", size)
	result.add_theme_color_override("font_color", color)
	parent.add_child(result)
	return result

func _ready() -> void:
	var root := Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var edges := ColorRect.new()
	root.add_child(edges)
	edges.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	edges.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speed_lines = ShaderMaterial.new()
	speed_lines.shader = preload("res://shaders/speed_lines.gdshader")
	edges.material = speed_lines
	var top := VBoxContainer.new()
	root.add_child(top)
	top.position = Vector2(40,32)
	var exploring: bool = get_parent().get("exploration") == true
	label(top, "FREE EXPLORATION" if exploring else "EARTHFALL / COASTAL SIEGE", 13, Color(0.48,0.65,0.73))
	mode_label = label(top, "HAMMER", 28, Color(0.88,0.95,1))
	wave_label = label(top, "WAVE 01  /  6 HOSTILES", 15, Color(1,0.55,0.35))
	var bottom := VBoxContainer.new()
	root.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	bottom.offset_left = 40
	bottom.offset_top = -110
	bottom.offset_right = 300
	bottom.offset_bottom = -20
	bottom.custom_minimum_size.x = 260
	health_label = label(bottom,"HEALTH  100",16,Color("f4c489"))
	charge_label = label(bottom, "STORM  100%", 14, Color(0.5,0.85,1))
	charge_bar = ProgressBar.new()
	charge_bar.custom_minimum_size = Vector2(260,6)
	charge_bar.max_value = 1
	charge_bar.value = 1
	charge_bar.show_percentage = false
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.08,0.16,0.2,0.85)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.12,0.75,1)
	charge_bar.add_theme_stylebox_override("background", background)
	charge_bar.add_theme_stylebox_override("fill", fill)
	bottom.add_child(charge_bar)
	wave_label.visible = not exploring
	health_label.visible = not exploring
	label(bottom, "ESC  PAUSE     H  CONTROLS" if exploring else "ESC  PAUSE     R  RESTART     H  CONTROLS", 12, Color(0.55,0.65,0.72))
	help = label(root, "WASD  Move   /   SPACE  Double jump + hover\nSHIFT  Sprint + hammer flight   /   C or CTRL  Dive\nLMB  Throw · Recall · Cleave   /   RMB  Charge · Beam\nQ or WHEEL  Swap   /   ESC  Pause\nX or F  Bifrost at full charge   /   M  Toggle audio", 16, Color(0.8,0.9,1))
	help.position = Vector2(40,145)
	help.visible = false
	reticle = label(root, "+", 20, Color(0.65,0.9,1,0.8))
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.add_theme_color_override("font_outline_color", Color(0.0,0.05,0.08))
	reticle.add_theme_constant_override("outline_size", 3)
	reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	reticle.offset_left = -8
	reticle.offset_top = -22
	reticle.offset_right = 8
	reticle.offset_bottom = 22
	EventBus.weapon_mode_swapped.connect(update_weapon)
	EventBus.storm_charge_changed.connect(update_charge)
	EventBus.wave_changed.connect(update_wave)
	EventBus.hero_health_changed.connect(update_health)
	add_to_group("showcase_reset")

func add_wave_banner() -> Label:
	var item := label(get_child(0),"",24,Color("d6f3ff"))
	item.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	item.offset_left = -490
	item.offset_top = 178
	item.offset_right = 490
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.add_theme_color_override("font_outline_color",Color("061422"))
	item.add_theme_constant_override("outline_size",8)
	item.hide()
	return item

func reset_showcase() -> void:
	help.hide()
	charge_bar.value = 1.0
	speed_lines.set_shader_parameter("speed",0.0)

func update_health(value: float) -> void:
	health_label.text = "HEALTH  %d" % ceili(value)
	health_label.modulate = Color("ff5874") if value < 25.0 else Color.WHITE

func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as PlayerController
	if player:
		reticle.visible = not player.ultimate.active
		speed_lines.set_shader_parameter("speed",clampf((player.velocity.length()-18)/30,0,1) if player.flying else 0.0)
	charge_bar.value = lerpf(charge_bar.value, target_charge, 1.0-exp(-12*delta))
	if Input.is_action_just_pressed("toggle_help"):
		help.visible = not help.visible

func update_weapon(mode: StringName) -> void:
	mode_label.text = String(mode)

func update_charge(value: float) -> void:
	target_charge = value
	charge_label.text = "STORM  %d%%" % roundi(value*100)

func update_wave(wave: int, remaining: int) -> void:
	wave_label.text = "WAVE %02d  /  %d HOSTILES" % [wave, remaining] if remaining > 0 else "WAVE %02d  /  CLEARED" % wave

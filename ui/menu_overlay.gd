extends CanvasLayer
## Shared layout and controls for the title, pause and debrief screens.
const INK := Color("07131f")
const ICE := Color("a5deed")
const TEXT := Color("eef8fb")
const MUTED := Color("9bafbd")
const GOLD := Color("ffd389")
const CONTROLS := [
	["W A S D", "Move"], ["MOUSE", "Look / aim"],
	["SPACE", "Jump twice / hold to hover"], ["SHIFT", "Sprint / fly with Mjolnir equipped"],
	["C  /  CTRL", "Dive slam while airborne"], ["Q  /  WHEEL", "Swap weapons"],
	["LEFT CLICK", "Throw or recall Mjolnir / Stormbreaker cleave"],
	["RIGHT CLICK", "Charge Mjolnir / Stormbreaker beam"],
	["X  /  F", "Bifrost at full storm charge"],
	["ESC  /  R", "Pause / restart mission"], ["M  /  H", "Mute audio / show quick controls"]
]

var exploration := false
var flight_suit := false
var root: Control
var panel: PanelContainer
var body: VBoxContainer
var page := &""
var settings_dirty := false
var last_save := OK
var status: Label

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.theme = make_theme()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func make_theme() -> Theme:
	var result := Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Bahnschrift", "Segoe UI", "Noto Sans"])
	result.default_font = font
	result.default_font_size = 22
	result.set_color("font_color","Label",TEXT)
	for kind in ["Button","OptionButton","CheckButton"]:
		result.set_color("font_color",kind,TEXT)
		result.set_color("font_hover_color",kind,Color.WHITE)
		result.set_color("font_focus_color",kind,Color.WHITE)
		result.set_stylebox("normal",kind,box(Color("192b3b"),Color("354a58")))
		result.set_stylebox("hover",kind,box(Color("25465d"),ICE))
		result.set_stylebox("pressed",kind,box(Color("31546a"),ICE))
		var focus := box(Color.TRANSPARENT,ICE,2)
		result.set_stylebox("focus",kind,focus)
	return result

func box(fill: Color, border: Color, width: int = 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(1)
	style.content_margin_left = 18
	style.content_margin_right = 18
	return style

func build(section: StringName, left: bool = false) -> VBoxContainer:
	page = section
	if flight_suit:
		left = true
		for kind in ["Button","OptionButton","CheckButton"]:
			var t := root.theme
			var amber := Color("ffbd74")
			t.set_color("font_hover_color",kind,amber)
			t.set_color("font_focus_color",kind,amber)
			var background := Color("132334df") if kind=="OptionButton" else Color.TRANSPARENT
			t.set_stylebox("normal",kind,box(background,background,0))
			var mark := box(Color("ffb97012"),amber,0)
			mark.border_width_left = 3
			for state in ["focus","hover","pressed"]:
				t.set_stylebox(state,kind,mark)
	status = null
	for child in root.get_children():
		root.remove_child(child)
		child.queue_free()
	root.show()
	var shade := TextureRect.new()
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0,0.38,0.75,1.0])
	grad.colors = PackedColorArray([Color("060e18f8"),Color("060e18e0"),Color("060e1840"),Color("060e1820")])
	var texture := GradientTexture2D.new()
	if flight_suit:
		grad.offsets = PackedFloat32Array([0.0,.365,.70,1.0])
		grad.colors = PackedColorArray([Color("060f1cfb"),Color("07131ef1"),Color("04112132"),Color("04112100")])
	texture.gradient = grad
	shade.texture = texture if left else null
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	root.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not left:
		var dim := ColorRect.new()
		dim.color = Color("050d18a0")
		root.add_child(dim)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var placement := CenterContainer.new()
	root.add_child(placement)
	placement.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if left:
		placement.anchor_right = .48 if flight_suit else .43
	panel = PanelContainer.new()
	panel.custom_minimum_size.x = 684 if flight_suit else (626 if left else 646)
	if left:
		panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	else:
		var backdrop := box(Color("0b1825fa"),Color("36576b"))
		backdrop.content_margin_top = 32
		backdrop.content_margin_bottom = 32
		backdrop.content_margin_left = 36
		backdrop.content_margin_right = 36
		panel.add_theme_stylebox_override("panel",backdrop)
	placement.add_child(panel)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation",12)
	panel.add_child(body)
	if flight_suit:
		panel.modulate.a = .65
		var reveal := panel.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		reveal.tween_property(panel,"modulate:a",1.0,.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if flight_suit and page!=&"title":
		body.add_theme_constant_override("separation",12 if page==&"settings" else 16)
		var eyebrow := label(body,"BREAKWATER    /    KESTREL",17,Color("ffbd74"))
		var typeface := FontVariation.new()
		typeface.base_font = root.theme.default_font
		typeface.spacing_glyph = 4
		eyebrow.add_theme_font_override("font",typeface)
	return body

func label(parent: Control, value: String, pixels: int, tint: Color = TEXT) -> Label:
	var item := Label.new()
	item.text = value
	item.add_theme_font_size_override("font_size",pixels)
	item.add_theme_color_override("font_color",tint)
	parent.add_child(item)
	return item

func rule(parent: Control, tint: Color = ICE) -> void:
	var divider := ColorRect.new()
	divider.color = Color("a6bece52") if flight_suit else tint
	divider.custom_minimum_size.y = 2
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(divider)

func button(parent: Control, caption: String, action: Callable, primary: bool = false) -> Button:
	var item := Button.new()
	item.text = caption
	item.custom_minimum_size.y = 54
	item.alignment = HORIZONTAL_ALIGNMENT_LEFT
	item.pressed.connect(action)
	if flight_suit:
		item.add_theme_font_size_override("font_size",25)
		item.mouse_entered.connect(item.grab_focus)
		if primary:
			item.add_theme_color_override("font_color",Color("ffcb91"))
	elif primary:
		item.add_theme_stylebox_override("normal",box(Color("b8e7ef"),ICE))
		item.add_theme_color_override("font_color",INK)
		item.add_theme_color_override("font_focus_color",INK)
		item.add_theme_stylebox_override("focus",box(Color.TRANSPARENT,Color.WHITE,2))
	parent.add_child(item)
	return item

func controls_card(back: Callable) -> void:
	var content := build(&"controls")
	label(content,"Controls",44)
	rule(content)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",30)
	grid.add_theme_constant_override("v_separation",10)
	content.add_child(grid)
	for pair in CONTROLS:
		if flight_suit:
			var guide := {
				"SHIFT":"Sprint on foot / powered flight in air",
				"SPACE":"Jump twice / hold to brake and hover",
				"C  /  CTRL":"Dive / tap Space to pull out",
				"LEFT CLICK":"Throw or recall disc / axe cleave",
				"RIGHT CLICK":"Charge disc / sustain beam",
				"X  /  F":"Sky strike at full charge",
				"M  /  H":"Audio   /   Landmark bearings"}
			if guide.has(pair[0]):
				label(grid,pair[0],18,ICE)
				label(grid,guide[pair[0]],20)
				continue
		if exploration and pair[0] == "ESC  /  R":
			label(grid,"ESC",18,ICE)
			label(grid,"Pause",20)
			continue
		label(grid,pair[0],18,ICE)
		label(grid,pair[1],20)
	button(content,"Back",back).grab_focus()

func settings_card(back: Callable) -> void:
	var content := build(&"settings")
	label(content,"Settings",54 if flight_suit else 44)
	rule(content)
	var row := setting_row("Graphics preset")
	var presets := OptionButton.new()
	presets.name = "GraphicsPreset"
	presets.custom_minimum_size = Vector2(270,46)
	for preset in (["High","Balanced","Low","Ultra"] if flight_suit else Settings.PRESETS):
		presets.add_item(preset)
	presets.select(3 if flight_suit and Settings.values.ultra else Settings.values.graphics_preset)
	presets.item_selected.connect(func(index: int):
		change_setting("ultra",index==3)
		change_setting("graphics_preset",0 if index==3 else index))
	row.add_child(presets)
	if flight_suit:
		button(content,"Display and camera",display_card.bind(back))
		rule(content)
		label(content,"INPUT",17,Color("ffbd74"))
	slider("Mouse sensitivity","sensitivity",0.25,3.0,0.05, "%.2f×")
	row = setting_row("Invert Y")
	var toggle := CheckButton.new()
	toggle.name = "InvertY"
	toggle.button_pressed = Settings.values.invert_y
	toggle.toggled.connect(func(enabled: bool): change_setting("invert_y",enabled))
	row.add_child(toggle)
	if flight_suit:
		rule(content)
		label(content,"AUDIO",17,Color("ffbd74"))
	slider("Master volume","master",0.0,1.0,0.01,"%d%%")
	if flight_suit:
		slider("City ambience","ambience",0.0,1.0,0.01,"%d%%")
	slider("Sound effects" if flight_suit else "SFX volume","sfx",0.0,1.0,0.01,"%d%%")
	slider("Music volume","music",0.0,1.0,0.01,"%d%%")
	status = label(content,"Changes preview live.",18,MUTED)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation",12)
	content.add_child(actions)
	button(actions,"Save settings",func(): save_preferences(true),true).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(actions,"Back",back).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	presets.grab_focus()

func display_card(back: Callable) -> void:
	var content := build(&"display")
	label(content,"Display and camera",40)
	rule(content)
	var labels := {"window":"Window mode and size","scale":"3D resolution scale","shadows":"Shadow range",
		"reflections":"Reflections","effects":"Atmospheric effects","texture_filter":"Suit texture filtering"}
	for key: String in Settings.DISPLAY:
		var row := setting_row(labels[key])
		var options := OptionButton.new()
		options.name = key
		options.custom_minimum_size = Vector2(293,44)
		for option in Settings.DISPLAY[key]:
			options.add_item(option)
		options.select(Settings.values[key])
		options.item_selected.connect(display_changed.bind(key))
		row.add_child(options)
		if key=="window":
			options.grab_focus()
	rule(content)
	slider("Field of view","fov",60,90,1,"%d°")
	slider("Camera shake","shake",0,1,.05,"%d%%")
	status = label(content,"Individual choices override the graphics preset.",18,MUTED)
	button(content,"Save settings",func(): save_preferences(true),true)
	button(content,"Back",settings_card.bind(back))

func display_changed(index: int, key: String) -> void:
	change_setting(key,index)

func setting_row(caption: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 44
	body.add_child(row)
	label(row,caption,23 if flight_suit else 21).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return row

func slider(caption: String, key: String, low: float, high: float, step: float, format: String) -> void:
	var row := setting_row(caption)
	var bar := HSlider.new()
	bar.name = key
	bar.custom_minimum_size.x = 184
	if flight_suit:
		bar.custom_minimum_size = Vector2(216,32)
		for state in ["slider","grabber_area","grabber_area_highlight"]:
			var rail := StyleBoxFlat.new()
			rail.bg_color = Color("485768") if state=="slider" else Color("ffc686")
			rail.content_margin_top = 2
			rail.content_margin_bottom = 2
			bar.add_theme_stylebox_override(state,rail)
	bar.min_value = low
	bar.max_value = high
	bar.step = step
	bar.value = Settings.values[key]
	row.add_child(bar)
	var multiplier := 1.0 if key in ["sensitivity","fov"] else 100.0
	var readout := label(row,format % (bar.value * multiplier),21 if flight_suit else 18,TEXT if flight_suit else ICE)
	readout.custom_minimum_size.x = 78
	readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bar.value_changed.connect(func(value: float):
		readout.text = format % (value * multiplier)
		change_setting(key,value))

func change_setting(key: String, value: Variant) -> void:
	Settings.set_preference(key,value)
	settings_dirty = true
	if status:
		status.text = "Unsaved changes"

func save_preferences(force: bool = false) -> void:
	if not settings_dirty and not force:
		return
	last_save = Settings.save_settings()
	settings_dirty = last_save != OK
	if is_instance_valid(status):
		status.text = "Settings saved." if last_save == OK else "Could not save settings. Try again."


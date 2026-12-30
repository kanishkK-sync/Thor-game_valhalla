extends "res://ui/menu_overlay.gd"
signal enter
signal exit
const AMBER := Color("ffbc68")

func _ready() -> void:
	super()
	flight_suit = true
	exploration = true
	show_title()

func spaced(parent: Control, caption: String, size: int, space: int, color: Color) -> Label:
	var heading := label(parent,caption,size,color)
	var face := FontVariation.new()
	face.base_font = root.theme.default_font
	face.spacing_glyph = space
	heading.add_theme_font_override("font",face)
	return heading

func show_title() -> void:
	save_preferences()
	var column := build(&"title",true)
	column.add_theme_constant_override("separation",5)
	spaced(column,"PROJECT",23,11,AMBER)
	spaced(column,"VALHALLA",110,3,TEXT)
	spaced(column,"BREAKWATER    /    FREE FLIGHT",18,3,MUTED)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 68
	column.add_child(spacer)
	var actions := VBoxContainer.new()
	actions.custom_minimum_size.x = 367
	actions.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	actions.add_theme_constant_override("separation",6)
	column.add_child(actions)
	var routes := {"Explore":enter.emit, "Settings":settings_card.bind(show_title),
		"Controls":controls_card.bind(show_title),"Credits":credits,"Exit":exit.emit}
	for key in routes:
		var item := button(actions,key,routes[key])
		item.add_theme_font_size_override("font_size",29)
		item.add_theme_stylebox_override("normal",box(Color.TRANSPARENT,Color.TRANSPARENT,0))
		var bar := box(Color("111e29b0"),AMBER,0)
		bar.border_width_left = 4
		for state in ["focus","hover","pressed"]:
			item.add_theme_stylebox_override(state,bar)
		item.add_theme_color_override("font_hover_color",AMBER)
		item.add_theme_color_override("font_focus_color",AMBER)
		item.mouse_entered.connect(item.grab_focus)
		if key=="Explore":
			item.grab_focus()

func credits() -> void:
	var column := build(&"credits")
	label(column,"Project Valhalla",46)
	rule(column,AMBER)
	label(column,"Breakwater  /  Kestrel",25)
	label(column,"Original environment, suit and motion design",20,MUTED)
	label(column,"Created with Blender and Godot Engine",21)
	label(column,"Physics by Jolt   /   Coastal terrain by Terrain3D",20,MUTED)
	button(column,"Back",show_title).grab_focus()

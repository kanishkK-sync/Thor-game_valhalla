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
	var crest := TextureRect.new()
	crest.texture = preload("res://ui/flight_mark.svg")
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.custom_minimum_size = Vector2(114,64)
	crest.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(crest)
	spaced(column,"PROJECT",19,9,AMBER)
	var word := spaced(column,"VALHALLA",115,5,TEXT)
	var face := word.get_theme_font("font") as FontVariation
	face.variation_embolden = .31
	spaced(column,"BREAKWATER    /    FREE FLIGHT",20,4,Color("ccdae2"))
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 47
	column.add_child(spacer)
	var actions := VBoxContainer.new()
	actions.custom_minimum_size.x = 330
	actions.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	actions.add_theme_constant_override("separation",6)
	column.add_child(actions)
	var routes := {"Explore":enter.emit, "Settings":settings_card.bind(show_title),
		"Controls":controls_card.bind(show_title),"Credits":credits,"Exit":exit.emit}
	for key in routes:
		var item := button(actions,key,routes[key])
		item.add_theme_font_size_override("font_size",31)
		item.add_theme_stylebox_override("normal",box(Color.TRANSPARENT,Color.TRANSPARENT,0))
		var bar := box(Color("ffbb660b"),AMBER,0)
		bar.border_width_left = 4
		for state in ["focus","hover","pressed"]:
			item.add_theme_stylebox_override(state,bar)
		item.add_theme_color_override("font_hover_color",AMBER)
		item.add_theme_color_override("font_focus_color",AMBER)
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
	label(column,"Surface photography and sky   /   Poly Haven",20,MUTED)
	button(column,"Back",show_title).grab_focus()

extends "res://ui/menu_overlay.gd"

signal explore_requested
signal play_requested
signal quit_requested

func _ready() -> void:
	super()
	show_title()

func show_title() -> void:
	save_preferences()
	var content := build(&"title",true)
	label(content,"PROJECT VALHALLA",34,ICE)
	var title := label(content,"EARTHFALL",101)
	title.add_theme_constant_override("outline_size",5)
	title.add_theme_color_override("font_outline_color",Color("091622"))
	rule(content,Color("71b6cc"))
	label(content,"Break the siege. Liberate all three relay beacons.",22,Color("c1d3de"))
	var actions := VBoxContainer.new()
	actions.custom_minimum_size.x = 356
	actions.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	actions.add_theme_constant_override("separation",10)
	content.add_child(actions)
	button(actions,"PLAY",func(): play_requested.emit(),true).grab_focus()
	button(actions,"EXPLORE",func(): explore_requested.emit())
	button(actions,"CONTROLS",controls_card.bind(show_title))
	button(actions,"SETTINGS",settings_card.bind(show_title))
	button(actions,"QUIT",func(): quit_requested.emit())

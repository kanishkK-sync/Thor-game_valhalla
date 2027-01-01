extends "res://ui/menu_overlay.gd"

signal title_requested
signal resume_requested
signal restart_requested
signal quit_requested

func _ready() -> void:
	super()
	root.hide()

func show_pause() -> void:
	save_preferences()
	var content := build(&"pause")
	label(content,"Paused" if flight_suit else ("Exploration paused" if exploration else "Mission paused"),68 if flight_suit else 48)
	rule(content)
	if flight_suit:
		content.add_theme_constant_override("separation",10)
		label(content,"Free flight    /    Esc to resume",21,MUTED)
	button(content,"Resume",func(): resume_requested.emit(),true).grab_focus()
	button(content,"Settings",settings_card.bind(show_pause))
	button(content,"Controls",controls_card.bind(show_pause))
	if not exploration:
		button(content,"Restart mission  [R]",func(): restart_requested.emit())
	button(content,"Return to title",func(): title_requested.emit())
	button(content,"Quit to desktop",func(): quit_requested.emit())

func show_result(victory: bool, stats: Array[String]) -> void:
	var content := build(&"result")
	label(content,"Victory" if victory else "Mission failed",54,ICE if victory else GOLD)
	label(content,"Harbor secured" if victory else "Your health reached zero",23,MUTED)
	rule(content)
	var titles := ["Waves cleared","Enemies defeated","Relays liberated","Peak combo","Time elapsed"]
	for i in titles.size():
		var row := HBoxContainer.new()
		content.add_child(row)
		label(row,titles[i],23,MUTED).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label(row,stats[i],25)
	rule(content,Color("36576b"))
	button(content,"Replay mission  [R]" if victory else "Retry mission  [R]",func(): restart_requested.emit(),true).grab_focus()
	button(content,"Quit to desktop",func(): quit_requested.emit())

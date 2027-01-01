extends CanvasLayer
var player: PlayerController
var info := Label.new()
var telemetry := Label.new()
var district := ""
const Cell = preload("res://world/city_cell.gd")
var guide := Label.new()
var show_routes := false
var age := 0.0
var course := Label.new()

func _ready() -> void:
	layer = 3
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Bahnschrift","Segoe UI"])
	for readout in [info,telemetry,guide,course]:
		add_child(readout)
		readout.add_theme_font_override("font",font)
		readout.add_theme_font_size_override("font_size",21)
		readout.add_theme_color_override("font_outline_color",Color("071829cc"))
		readout.add_theme_constant_override("outline_size",3)
		readout.add_theme_color_override("font_shadow_color",Color("04111ddb"))
		readout.add_theme_constant_override("shadow_offset_y",2)
	info.add_theme_font_size_override("font_size",24)
	info.add_theme_color_override("font_color",Color("ffe2ba"))
	info.position = Vector2(62,60)
	guide.position = Vector2(62,105)
	guide.add_theme_color_override("font_color",Color("fff0cf"))
	guide.add_theme_constant_override("line_spacing",6)
	telemetry.position = Vector2(62,982)
	course.position = Vector2(62,948)
	course.add_theme_font_size_override("font_size",18)
	course.add_theme_color_override("font_color",Color("ffcb8d"))

func _process(delta: float) -> void:
	if not visible or not player:
		return
	var p := player.global_position
	var here := "Central Quay"
	if absf(p.x)>Cell.EXTENT or p.z < -486 or p.z>270:
		here = "Outer Bay"
	elif p.x < -180:
		here = "Ember Yards"
	elif p.x > 180:
		here = "Meridian Reach"
	elif p.z < -162:
		here = "North Bank"
	elif p.z > 54:
		here = "South Pier"
	if district!=here:
		district = here
		age = 0
	age += delta
	info.text = "B R E A K W A T E R     /     "+district
	info.modulate.a = 1.0-smoothstep(3.2,4.8,age)
	if Input.is_action_just_pressed("toggle_help"):
		show_routes = not show_routes
	guide.visible = show_routes
	if show_routes:
		guide.text = bearing("Timeworks",Cell.WEST)+"\n"+bearing("MARE",Vector3(-26,28.8,-23))+"\n"+bearing("Meridian",Cell.EAST)
	var meter := ""
	course.visible = player.flying
	if player.flying:
		var degrees := posmod(roundi(-rad_to_deg(player.rotation.y)),360)
		var points := ["N","NE","E","SE","S","SW","W","NW"]
		course.text = "FLIGHT    /    %03d°   %s" % [degrees,points[roundi(degrees/45.)%8]]
	if not player.is_on_floor():
		meter = "%03d km/h      ·      %d m altitude" % [roundi(player.velocity.length()*3.6),roundi(p.y)]
	elif age < 6.0:
		meter = "Space   Jump         Shift   Fly in air         Esc   Pause         H   Landmarks"
	if player.weapons.aiming or player.weapons.mode == &"AXE":
		meter += "     /     %s    %d%%" % ["AXE" if player.weapons.mode == &"AXE" else "DISC",roundi(player.weapons.storm.charge*100)]
	telemetry.text = meter

func bearing(title: String, target: Vector3) -> String:
	var delta := target-player.global_position
	var turn := rad_to_deg(angle_difference(player.rotation.y,atan2(-delta.x,-delta.z)))
	var hint := "Ahead" if absf(turn)<6 else (("Left" if turn>0 else "Right")+" %d°"%roundi(absf(turn)))
	if Vector2(delta.x,delta.z).length()<7:
		hint = "Overhead" if delta.y>5 else ("Below" if delta.y< -5 else "Arrived")
	return "%s    /    %s    ·    %d m    ·    deck %d m"%[title,hint,roundi(delta.length()),roundi(target.y)]

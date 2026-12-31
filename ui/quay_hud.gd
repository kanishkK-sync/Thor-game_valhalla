extends CanvasLayer
var player: PlayerController
var info := Label.new()
var telemetry := Label.new()
var district := ""
var age := 0.0

func _ready() -> void:
	layer = 3
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Bahnschrift","Segoe UI"])
	for readout in [info,telemetry]:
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
	telemetry.position = Vector2(61,982)

func _process(delta: float) -> void:
	if not visible or not player:
		return
	var p := player.global_position
	var here := "Central Quay"
	if absf(p.x)>180 or p.z < -486 or p.z>270:
		here = "Outer Bay"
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
	var meter := ""
	if not player.is_on_floor():
		meter = "%d km/h      ·      %d m" % [roundi(player.velocity.length()*3.6),roundi(p.y)]
	elif age < 6.0:
		meter = "Space   Jump         Shift   Fly in air         Esc   Pause"
	if player.weapons.aiming or player.weapons.mode == &"AXE":
		meter += "     /     %s    %d%%" % ["AXE" if player.weapons.mode == &"AXE" else "DISC",roundi(player.weapons.storm.charge*100)]
	telemetry.text = meter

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
		readout.add_theme_constant_override("outline_size",6)
	info.position = Vector2(62,60)
	telemetry.position = Vector2(61,982)

func _process(delta: float) -> void:
	if not visible or not player:
		return
	var p := player.global_position
	var here := "BREAKWATER   /   CENTRAL QUAY"
	if absf(p.x)>180 or p.z < -486 or p.z>270:
		here = "OUTER BAY"
	elif p.z < -162:
		here = "BREAKWATER   /   NORTH BANK"
	elif p.z > 54:
		here = "BREAKWATER   /   SOUTH PIER"
	if district!=here:
		district = here
		age = 0
	age += delta
	info.text = district
	info.modulate.a = 1.0-smoothstep(3.2,4.8,age)
	var meter := ""
	if not player.is_on_floor():
		meter = "%03d KM/H     /     %d M" % [roundi(player.velocity.length()*3.6),roundi(p.y)]
	elif age < 6.0:
		meter = "SPACE   Jump      SHIFT   Fly in air      ESC   Pause"
	if player.weapons.aiming or player.weapons.mode == &"AXE":
		meter += "     /     %s    %d%%" % ["AXE" if player.weapons.mode == &"AXE" else "DISC",roundi(player.weapons.storm.charge*100)]
	telemetry.text = meter

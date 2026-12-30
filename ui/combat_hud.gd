extends Control
const GOLD := Color("ffd483")
const ICE := Color("a1efff")
const RED := Color("ff445e")
const INK := Color("091320df")
var popups := preload("res://ui/floating_combat_text.gd").new()
var markers: Array[Node] = []
var boss: AlienSquadAI
var slide := 0.0
var heading := 0.0
@onready var arena := get_parent().get_parent()

func _ready() -> void:
	add_child(popups)
	add_to_group("showcase_reset")

func reset_showcase() -> void:
	boss = null
	slide = 0
	markers.clear()

func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if not camera:
		return
	heading = atan2(-camera.global_basis.z.x,camera.global_basis.z.z)
	markers.clear()
	for relay in get_tree().get_nodes_in_group("relays"):
		if not relay.is_in_group("liberated"):
			markers.append(relay)
	boss = null
	for enemy in get_tree().get_nodes_in_group("invaders"):
		if enemy.role == &"WALKER":
			boss = enemy
			markers.append(enemy)
	slide = move_toward(slide,1 if boss else 0,delta*4)
	queue_redraw()

func caption(x: float, y: float, value: String, tint: Color, px: int = 14) -> void:
	draw_string(ThemeDB.fallback_font,Vector2(x-125,y),value,HORIZONTAL_ALIGNMENT_CENTER,250,px,tint)

func _draw() -> void:
	var center := get_viewport_rect().size.x*0.5
	var hero: PlayerController = arena.get_node("Player")
	draw_rect(Rect2(center-330,16,660,49),INK)
	for i in 72:
		var x := center + wrapf(i*5-rad_to_deg(heading),-180,180)*1.8
		var major := i%18 == 0
		draw_line(Vector2(x,19),Vector2(x,29 if major else 23),ICE)
		if major:
			caption(x,43,["N","E","S","W"][i/18],ICE)
	draw_colored_polygon(PackedVector2Array([Vector2(center-5,14),Vector2(center+5,14),Vector2(center,22)]),GOLD)
	for marker in markers:
		if not is_instance_valid(marker):
			continue
		var offset: Vector3 = marker.global_position-hero.global_position
		var bearing := wrapf(atan2(offset.x,-offset.z)-heading,-PI,PI)
		var pos := Vector2(center+rad_to_deg(bearing)*1.8,55)
		var tint := GOLD if marker == boss else RED
		draw_circle(pos,6,tint)
		draw_circle(pos,3,INK)
		if marker == boss:
			draw_line(pos-Vector2(0,9),pos+Vector2(0,9),tint,2)
	var audio := arena.get_node_or_null("AudioDirector")
	if audio:
		caption(center*2-130,44,"M   /   " + ("MUTED" if audio.muted else "AUDIO ON"),ICE,13)
	if not arena.exploration:
		caption(center*2-130,68,"RELAYS   %d / 3" % get_tree().get_node_count_in_group("liberated"),GOLD,13)
	if hero.weapons.storm.charge >= 1 and not hero.ultimate.active:
		caption(140,get_viewport_rect().size.y-118,"X / F    BIFROST READY",GOLD)
	if not is_instance_valid(boss):
		return
	var y := 77.0 - 120.0 * pow(1-slide,3)
	draw_rect(Rect2(center-278,y,556,68),INK)
	caption(center-146,y+22,"SIEGE WALKER   /   HARBOR",GOLD,15)
	caption(center+162,y+22,"%d / 1600" % ceili(boss.health*100),Color.WHITE)
	for i in 16:
		var bar := Rect2(center-256+i*32,y+32,29,9)
		draw_rect(bar,Color("41313a"))
		bar.size.x *= clampf(boss.health-i,0,1)
		draw_rect(bar,GOLD if i >= 12 else RED)
	caption(center-205,y+58,"HULL",RED,11)
	caption(center+193,y+58,"ARMOR",GOLD,11)
	if boss.stagger_time > 0:
		caption(center,y+58,"STAGGERED",ICE,13)

extends StaticBody3D
## The generator is the hit target. Its mast remains after liberation.
var energy := CombatEffects.material(Color("fa1439"),3)
var shield: MeshInstance3D

func _ready() -> void:
	add_to_group("relays")
	add_to_group("showcase_reset")
	collision_layer = 5
	var armor := ProceduralGeometry.forged_surface(Color("24364a"))
	ProceduralGeometry.rod(self,Vector3.ZERO,Vector3.UP*0.45,1.6,armor)
	ProceduralGeometry.rod(self,Vector3.UP*0.4,Vector3.UP*3,0.37,energy)
	for i in range(4):
		var axis := Vector3.RIGHT.rotated(Vector3.UP,i*PI/2)
		ProceduralGeometry.rod(self,axis,axis*0.52+Vector3.UP*2.4,0.21,armor)
	var beam := ProceduralGeometry.rod(self,Vector3.UP*3,Vector3.UP*120,0.115,energy)
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var field := CombatEffects.material(Color(1,0.04,0.1,0.24),1.2)
	field.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shield = ProceduralGeometry.rounded(self,Vector3(3,3,3),Vector3.UP*1.5,field)
	shield.layers = 1
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.5
	collision.shape = shape
	collision.position.y = 1.5
	add_child(collision)

func smash(_attack: StringName) -> void:
	if is_in_group("liberated"):
		return
	add_to_group("liberated")
	shield.hide()
	energy.albedo_color = Color("26eeff")
	energy.emission = energy.albedo_color
	CombatEffects.spark(get_parent(),global_position + Vector3.UP,3)
	EventBus.damage_popup.emit(global_position + Vector3.UP*3,0,&"relay",true)
	EventBus.relay_liberated.emit()

func reset_showcase() -> void:
	if is_in_group("liberated"):
		remove_from_group("liberated")
	shield.show()
	energy.albedo_color = Color("fa1439")
	energy.emission = energy.albedo_color

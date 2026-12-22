extends StaticBody3D
var surface: Material
var collapsed := false

func _ready() -> void:
	add_to_group("pillars")
	add_to_group("showcase_reset")
	collision_layer = 5
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.4,7.2,2)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	add_child(collision)
	for y in [-2.4,0,2.4]:
		ProceduralGeometry.box(self,Vector3(2.4,2.36,2),Vector3(0,y,0),surface)
	ProceduralGeometry.box(self,Vector3(6,0.6,2.2),Vector3.UP*3.3,surface)

func smash(attack: StringName) -> void:
	if collapsed or attack not in [&"vehicle",&"slam",&"bifrost"]:
		return
	collapsed = true
	hide()
	collision_layer = 0
	collision_mask = 0
	CombatEffects.impact_debris(get_parent(),global_position)
	for i in range(8):
		var chunk := RigidBody3D.new()
		chunk.mass = 90
		chunk.collision_layer = 8
		chunk.collision_mask = 1
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.13,1.72,1.88)
		var collision := CollisionShape3D.new()
		collision.shape = shape
		chunk.add_child(collision)
		ProceduralGeometry.box(chunk,shape.size,Vector3.ZERO,surface)
		get_parent().add_child(chunk)
		chunk.add_to_group("debris")
		var side := 1 if i%2 else -1
		chunk.global_position = global_position + Vector3(side*0.6,floori(i/2.0)*1.8-2.7,0)
		chunk.apply_central_impulse(Vector3(side*440,120,randf_range(-330,330)))
		chunk.apply_torque_impulse(Vector3(58,20,side*120))
		chunk.create_tween().tween_callback(chunk.queue_free).set_delay(6.0)

func reset_showcase() -> void:
	collapsed = false
	collision_layer = 5
	collision_mask = 1
	show()

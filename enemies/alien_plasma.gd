class_name AlienPlasma
extends Node3D
## Visible, swept plasma bolt with bounded lifetime and player knockback.
var direction := Vector3.FORWARD
var lifetime: float = 0.0
var speed: float = 24.0
var damage: float = 9.0

func _ready() -> void:
	add_to_group("plasma")
	var visual := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.12
	capsule.height = 0.65
	visual.mesh = capsule
	visual.rotation.x = PI * 0.5
	visual.material_override = CombatEffects.material(Color(1,0.12,0.025), 5)
	add_child(visual)

func _physics_process(delta: float) -> void:
	if is_queued_for_deletion():
		return
	lifetime += delta
	var end := global_position + direction * speed * delta
	var query := PhysicsRayQueryParameters3D.create(global_position, end, 3)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var player := hit.collider as PlayerController
		if player:
			player.take_damage(damage)
			player.velocity += direction * 5
			player.shake = 0.25
			player.weapons.storm.add_charge(-0.04)
		CombatEffects.spark(get_parent(), hit.position, 0.5)
		queue_free()
		return
	global_position = end
	if lifetime > 4.0:
		queue_free()

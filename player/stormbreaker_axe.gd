class_name StormbreakerAxe
extends Node3D
## Three cleave windows with a buffered combo and charge-powered beam.
var manager: WeaponManager
var hitbox: Area3D
var hit_shape: CollisionShape3D
var ray: RayCast3D
var beam: MeshInstance3D
var blade_trail: GPUParticles3D
var next_burn := 0
var beam_flash_delay: float = 0.0
var combo: int = 0
var elapsed: float = 0.0
var attacking: bool = false
var buffered: bool = false
var hit_bodies: Array[RID] = []
var combo_window: float = 0.0
var finisher_fired: bool = false

func setup(owner_manager: WeaponManager) -> void:
	manager = owner_manager
	var custom := AssetLibrary.equipment("custom_stormbreaker") if manager.player.hero_asset != "kestrel" else null
	# Cant the held model away from the face, without rotating the gameplay socket.
	if custom:
		custom.rotation_degrees = Vector3(-38,0,-31)
	add_child(custom if custom else WeaponGeometry.axe())
	hitbox = Area3D.new()
	hitbox.collision_layer = 0
	hitbox.collision_mask = 4
	manager.player.add_child(hitbox)
	hitbox.position = Vector3(0, 1, -1.8)
	hit_shape = CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.8, 2.8, 3.6)
	hit_shape.shape = box
	hitbox.add_child(hit_shape)
	ray = RayCast3D.new()
	ray.collision_mask = 5
	ray.add_exception(manager.player)
	manager.player.pivot.add_child(ray)
	beam = MeshInstance3D.new()
	var edge := Node3D.new()
	edge.position = custom.basis * Vector3(0.48,0.55,0) if custom else Vector3(0.36,0.55,0)
	add_child(edge)
	blade_trail = CombatEffects.trail(edge,12)
	blade_trail.lifetime = 0.16
	blade_trail.trail_lifetime = 0.12
	blade_trail.emitting = false
	var card := QuadMesh.new()
	card.size = Vector2(0.30,1)
	beam.mesh = card
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.material_override = CombatEffects.lightning_material()
	manager.add_child(beam)
	beam.top_level = true
	beam.visible = false

func cleave() -> void:
	if attacking:
		buffered = true
		return
	combo = combo % 3 + 1 if combo_window > 0 else 1
	attacking = true
	EventBus.axe_swung.emit()
	finisher_fired = false
	manager.player.combat_lunge = -manager.player.global_basis.z * (10.0 if combo == 3 else 7.0)
	manager.player.punch(Vector3(-0.2,0.25 if combo%2 == 1 else -0.25,0.1),1.2)
	elapsed = 0
	hit_bodies.clear()

func cancel_attack() -> void:
	attacking = false
	buffered = false
	combo = 0
	combo_window = 0
	elapsed = 0
	finisher_fired = false
	hit_bodies.clear()
	next_burn = 0
	beam_flash_delay = 0
	rotation = Vector3.ZERO
	blade_trail.emitting = false
	if beam:
		beam.visible = false

func tick(delta: float, firing: bool) -> void:
	combo_window = maxf(0, combo_window - delta)
	blade_trail.emitting = attacking and elapsed >= 0.05 and elapsed < 0.29
	beam_flash_delay = maxf(0,beam_flash_delay-delta)
	if attacking:
		elapsed += delta
		rotation.z = sin(elapsed / 0.42 * PI) * (-1.8 if combo % 2 == 1 else 1.8)
		if combo == 3 and elapsed >= 0.18 and not finisher_fired:
			finisher_fired = true
			var origin := manager.player.global_position-manager.player.global_basis.z*2
			if manager.player.is_on_floor():
				CombatEffects.shockwave(manager.player.get_parent(),origin)
				CombatEffects.blast(manager.player,origin,6,1800,&"axe_heavy")
				EventBus.heavy_impact_landed.emit(origin,0.5)
			manager.player.punch(Vector3(-0.7,0.1,0),2)
		if elapsed >= 0.07 and elapsed <= 0.26:
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = hit_shape.shape
			query.transform = hit_shape.global_transform
			query.collision_mask = hitbox.collision_mask
			query.exclude = hit_bodies
			for hit: Dictionary in get_world_3d().direct_space_state.intersect_shape(query, 32):
				if hit.collider.has_method("smash"):
					hit.collider.smash(&"axe_heavy")
				var body := hit.collider as RigidBody3D
				if body and not body.freeze:
					hit_bodies.append(body.get_rid())
					var broken := CombatEffects.hit(body, (-manager.player.global_basis.z + Vector3.UP * 0.55) * (900 + combo * 450), &"axe_heavy",manager.player.global_position)
					manager.freeze_frame(65 if broken else (58 if combo == 3 else 42))
					manager.player.hit_recoil(body.global_position,1.4 if broken else 0.8)
					body.apply_torque_impulse(manager.player.global_basis.x * 65)
					manager.storm.add_charge(0.1)
					manager.player.shake = 0.15
					CombatEffects.impact_flash(manager.player.get_parent(),body.global_position)
					CombatEffects.spark(manager.player.get_parent(), body.global_position, 2)
		if elapsed >= 0.42:
			attacking = false
			rotation = Vector3.ZERO
			combo_window = 0.65
			if buffered:
				buffered = false
				cleave()
	beam.visible = firing and manager.storm.charge > 0 and not attacking
	if not beam.visible:
		return
	manager.storm.add_charge(-delta * 0.18)
	ray.target_position = ray.to_local(manager.aim_target())
	ray.force_raycast_update()
	var endpoint := ray.to_global(ray.target_position)
	if ray.is_colliding():
		endpoint = ray.get_collision_point()
		if Time.get_ticks_msec() >= next_burn and ray.get_collision_normal().y > 0.65:
			CombatEffects.mark_below(manager.player.get_parent(),endpoint,1.55)
			next_burn = Time.get_ticks_msec()+380
		if beam_flash_delay == 0.0:
			CombatEffects.impact_flash(manager.player.get_parent(),endpoint)
			beam_flash_delay = 0.14
		var body := ray.get_collider() as RigidBody3D
		if body and not body.freeze:
			CombatEffects.hit(body, manager.player.aim_direction() * 3000 * delta)
	var start := global_position
	var axis := endpoint - start
	if axis.length() < 0.01:
		beam.visible = false
		return
	var up := axis.normalized()
	var to_eye := manager.player.camera.global_position-(start+endpoint)*0.5
	var right := up.cross(to_eye).normalized()
	if right.length_squared() < 0.1:
		right = up.cross(manager.player.camera.global_basis.y).normalized()
	beam.global_transform = Transform3D(Basis(right, up * axis.length(), right.cross(up)), (start + endpoint) * 0.5)

extends RefCounted
var exploration := false
var anchor := Transform3D.IDENTITY
var floor_bounds: AABB

func invalid(pose: Transform3D, speed: Vector3) -> bool:
	if not pose.is_finite() or not speed.is_finite() or pose.origin.y < -18.0:
		return true
	if exploration:
		return floor_bounds.has_volume() and floor_bounds.has_point(pose.origin)
	return maxf(absf(pose.origin.x), absf(pose.origin.z)) > 244.0

func remember(body: CharacterBody3D) -> void:
	if exploration and body.is_on_floor() and not body.is_on_ceiling():
		for index in body.get_slide_collision_count():
			var contact := body.get_slide_collision(index)
			if contact.get_normal().dot(Vector3.UP) < cos(body.floor_max_angle):
				continue
			var surface := contact.get_collider()
			if surface is StaticBody3D or surface is Terrain3D:
				anchor = body.global_transform
				anchor.origin.y += 0.08
				break

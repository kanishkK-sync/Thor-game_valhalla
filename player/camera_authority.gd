extends RefCounted
enum Mode { FOLLOW, TITLE, ORBIT }
var mode := Mode.FOLLOW
var chase: Camera3D
var terrain: Terrain3D

func select(next: Mode, camera: Camera3D) -> void:
	mode = next
	camera.make_current()
	if is_instance_valid(terrain):
		terrain.set_camera(camera)

func follow() -> void:
	select(Mode.FOLLOW, chase)

@tool
extends "res://core/pbr_import.gd"
## Godot consumes the _Loop suffix during glTF import. Restore the Blender action IDs.
func _post_import(scene: Node) -> Object:
	super(scene)
	for animator: AnimationPlayer in scene.find_children("*","AnimationPlayer",true,false):
		for library_name in animator.get_animation_library_list():
			var library := animator.get_animation_library(library_name)
			for clip in library.get_animation_list():
				if library.get_animation(clip).loop_mode == Animation.LOOP_NONE or clip.ends_with("_Loop"):
					continue
				var original := String(clip) + "_Loop"
				if library.has_animation(original):
					push_error("Duplicate action " + original)
					continue
				library.rename_animation(clip, original)
	return scene

@tool
extends EditorScenePostImport
## Enforces shared 1K BPTC textures using Godot 4.4's disk-backed CTEX format.
## Disk-backed textures also support CPU reads during headless scene serialization.
func _post_import(scene: Node) -> Object:
	process_node(scene,{})
	return scene

func process_node(node: Node, textures: Dictionary) -> void:
	if node is MeshInstance3D and node.mesh:
		for index in range(node.mesh.get_surface_count()):
			var surface := node.get_active_material(index) as StandardMaterial3D
			if surface == null:
				continue
			for slot in range(BaseMaterial3D.TEXTURE_MAX):
				var original := surface.get_texture(slot)
				if original == null:
					continue
				var key := str(original.get_instance_id()) + str(slot == BaseMaterial3D.TEXTURE_NORMAL)
				if not textures.has(key):
					var image := original.get_image()
					if image == null:
						continue
					if image.is_compressed():
						image.decompress()
					var factor := minf(1.0,1024.0/maxi(image.get_width(),image.get_height()))
					image.resize(maxi(4,int(image.get_width()*factor)),maxi(4,int(image.get_height()*factor)),Image.INTERPOLATE_LANCZOS)
					image.generate_mipmaps(slot == BaseMaterial3D.TEXTURE_NORMAL)
					var error := image.compress(Image.COMPRESS_BPTC,Image.COMPRESS_SOURCE_NORMAL if slot == BaseMaterial3D.TEXTURE_NORMAL else Image.COMPRESS_SOURCE_GENERIC)
					if error != OK:
						push_error("BPTC compression failed for " + get_source_file())
						continue
					textures[key] = store_texture(image)
				surface.set_texture(slot,textures[key])
			node.mesh.surface_set_material(index,surface)
			node.set_surface_override_material(index,null)
		node.material_override = null
	for child in node.get_children():
		process_node(child,textures)

func store_texture(image: Image) -> Texture2D:
	var hash_context := HashingContext.new()
	hash_context.start(HashingContext.HASH_SHA256)
	hash_context.update(image.get_data())
	var digest := hash_context.finish().hex_encode()
	var directory := "res://assets/textures/imported"
	DirAccess.make_dir_recursive_absolute(directory)
	var path := "%s/%s_%dx%d.ctex" % [directory,digest,image.get_width(),image.get_height()]
	if not FileAccess.file_exists(path):
		var file := FileAccess.open(path,FileAccess.WRITE)
		# Godot 4.4.1 scene/resources/compressed_texture.cpp: GST2 version 1,
		# 36-byte file header, 16-byte Image header, then BC7/BC6H mip payload.
		file.store_buffer("GST2".to_ascii_buffer())
		file.store_32(1)
		file.store_32(image.get_width())
		file.store_32(image.get_height())
		for i in range(5):
			file.store_32(0)
		file.store_32(0) # DATA_FORMAT_IMAGE
		file.store_16(image.get_width())
		file.store_16(image.get_height())
		file.store_32(image.get_mipmap_count())
		file.store_32(image.get_format())
		file.store_buffer(image.get_data())
		file.close()
	var packed := CompressedTexture2D.new()
	var error := packed.load(path)
	if error != OK:
		push_error("Cannot read generated BPTC texture: " + path)
		return null
	# A .res wrapper preserves the concrete CompressedTexture2D type when materials
	# reload it with the generic Texture2D type hint.
	ResourceSaver.save(packed,path+".res")
	return load(path+".res") as CompressedTexture2D

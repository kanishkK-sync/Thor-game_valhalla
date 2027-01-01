extends "res://tests/living_city.gd"

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
	viewport = get_viewport().get_viewport_rid()
	trace = FileAccess.open(output.path_join("cinematic.csv"),FileAccess.WRITE)
	game = preload("res://core/breakwater.tscn").instantiate()
	add_child(game)
	hero = game.player
	life = game.arena.promenade
	stream = game.arena.districts
	await frames(12)
	var suit := hero.imported_hero
	check(suit.skeleton.get_bone_count()==25 and suit.socket!=null and suit.back_socket!=null,"Kestrel sockets on 25-bone rig")
	var list := suit.animation_player.get_animation_list()
	check(list.size()>=27,"Kestrel library retained")
	for key in list:
		var clip := suit.animation_player.get_animation(key)
		check(clip.length>0 and clip.get_track_count()>0,"nonempty runtime track "+key)
	press("Settings")
	await frames(12)
	var music: float = Settings.values.music
	var volume := game.title.root.find_child("ambience",true,false) as HSlider
	check(volume!=null and volume.is_visible_in_tree(),"ambience slider")
	if volume:
		var old_path := Settings.settings_path
		Settings.settings_path = "user://cinematic.cfg"
		volume.value = .32
		var db := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambience"))
		check(absf(db-linear_to_db(.32)+11)<.01,"independent city mix")
		press("Save settings")
		Settings.set_preference("ambience",1.)
		Settings.load_settings()
		check(is_equal_approx(Settings.values.ambience,.32) and Settings.values.music==music,"city mix round trip")
		Settings.settings_path = old_path
		Settings.load_settings()
	press("Back")
	press("Explore")
	replaying = true
	await ticks(15)
	var data := FileAccess.get_file_as_bytes("res://world/Promenade.poses")
	check(data.size()==39*256*16,"palette dimensions")
	var block := 39*32*16
	var poses := {}
	for action in 8:
		var sample := data.slice(block*action,block*(action+1))
		var animated := sample.slice(0,624)!=sample.slice(624*14,624*15)
		check(animated and not poses.has(sample),"unique moving gesture %d"%action)
		poses[sample] = true
	for model in life.jackets:
		var arrays: Array = model.mesh.surface_get_arrays(0)
		var valid := true
		var mixed := 0
		for i in arrays[Mesh.ARRAY_VERTEX].size():
			var id: Vector2 = arrays[Mesh.ARRAY_TEX_UV][i]
			var weight: Vector2 = arrays[Mesh.ARRAY_TEX_UV2][i]
			valid = valid and id.x>=0 and id.y>=0 and id.x<=12 and id.y<=12 and weight.x>=0 and weight.x<=1 and weight.y>0 and weight.y<=1
			mixed += int(weight.x>0 and weight.x<1)
		check(valid and mixed>50,"joint and roughness streams "+str(mixed))
	for i in life.skins.size():
		var near: int = life.skins[i].mesh.surface_get_array_len(0)
		var far: int = life.distant[i].mesh.surface_get_array_len(0)
		check(far>0 and far*2<near,"vehicle %d detail %d / %d"%[i,near,far])
	for key in ["Atelier","Lantern","Oriole","Canopy","Solar"]:
		check(game.arena.meshes.has(key),"published "+key)
	for side in [-1,1]:
		await place(Vector3(side*396+59,.24,-46.55))
		var before: int = life.completed
		var stops: int = life.zebra_stops
		var clear := true
		for step in 1860:
			await ticks(1)
			var dot: Vector3 = life.people[15]
			if absf(dot.z+50.6)<1.42:
				for offset in life.cars:
					var position: Vector3 = life.road.sample_baked(offset)
					clear = clear and (absf(position.x-dot.x)>2.65 or absf(position.z-dot.z)>2.3)
			if life.completed>=before+2:
				break
		check(clear and life.completed>=before+2,"clear two-way crossing "+str(side))
		check(life.zebra_stops>stops and not life.cross_reserve,"drivers yield and reservation releases")
		check(life.peak_queries<=18 and life.people.size()==16 and life.cars.size()==8,"bounded queries and agents")
	await finish()

extends SceneTree
## Probe visual OpenGL3 480x270 (diperbesar window 1440x810 nearest) untuk Self-Review Gate
## sebaran Rumput, Ilalang Emas, & Gelagah Air langsung di peta nyata bersama Arka.

const OUT_DIR: String = "/tmp/gt/grass_world"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	call_deferred("_capture_all")


func _capture_all() -> void:
	var targets: Array[Dictionary] = [
		{"rid": "village", "out": "01_village.png", "prefer": "NatGrass_"},
		{"rid": "meadow", "out": "02_meadow_plumes.png", "prefer": "NatReed_"},
		{"rid": "lake", "out": "03_lake_cattails.png", "prefer": "reed_cattail"},
		{"rid": "river", "out": "04_river_reeds.png", "prefer": "reed_cattail"},
		{"rid": "forest", "out": "05_forest_skirt.png", "prefer": "NatReed_"},
		{"rid": "snow", "out": "06_snow_frost_reeds.png", "prefer": "NatReed_"},
	]

	var player_ps: PackedScene = ResourceLoader.load("res://systems/player/player.tscn") as PackedScene

	for spec: Dictionary in targets:
		var rid: String = str(spec["rid"])
		var ps: PackedScene = ResourceLoader.load("res://maps/%s.tscn" % rid) as PackedScene
		if ps == null:
			continue
		var mroot: Node2D = ps.instantiate() as Node2D
		root.add_child(mroot)

		var ysorted: Node2D = mroot.get_node_or_null("YSorted") as Node2D
		var focus_pos: Vector2 = Vector2(480.0, 360.0)
		var pref: String = str(spec["prefer"])
		if ysorted != null:
			for ch: Node in ysorted.get_children():
				if ch is NatureProp:
					var np: NatureProp = ch as NatureProp
					if np.name.begins_with(pref) or np.prop_kind == pref:
						focus_pos = np.position
						break

		var cam: Camera2D = Camera2D.new()
		cam.position = focus_pos
		mroot.add_child(cam)
		cam.make_current()

		if player_ps != null and ysorted != null and pref != "reed_cattail":
			var pl: CharacterBody2D = player_ps.instantiate() as CharacterBody2D
			pl.position = focus_pos + Vector2(2.0, -3.0)
			ysorted.add_child(pl)

		for _i: int in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		var img: Image = root.get_viewport().get_texture().get_image()
		var save_p: String = "%s/%s" % [OUT_DIR, str(spec["out"])]
		img.save_png(save_p)
		print_rich("Saved probe: " + save_p)

		mroot.queue_free()
		for _j: int in 2:
			await process_frame

	quit(0)

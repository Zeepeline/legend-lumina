extends SceneTree
## Probe audit visual sebelum & sesudah perbaikan seluruh tangga + batuan di Desa & Kota.

const OUT_DIR: String = "/tmp/gt/stairs_audit"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	call_deferred("_run_shots")


func _run_shots() -> void:
	var tag: String = OS.get_environment("SHOT_TAG")
	if tag.is_empty():
		tag = "before"

	var shots: Array[Dictionary] = [
		{"rid": "village", "pos": Vector2(512.0, 74.0), "name": "01_village_north"},
		{"rid": "village", "pos": Vector2(856.0, 148.0), "name": "02_village_ne_terrace"},
		{"rid": "village", "pos": Vector2(512.0, 668.0), "name": "03_village_south"},
		{"rid": "village", "pos": Vector2(860.0, 588.0), "name": "04_village_se"},
		{"rid": "kakademi", "pos": Vector2(704.0, 648.0), "name": "05_kakademi_terrace"},
		{"rid": "kakademi", "pos": Vector2(704.0, 916.0), "name": "06_kakademi_entry"},
		{"rid": "kgate", "pos": Vector2(1300.0, 690.0), "name": "07_kgate_gate"},
		{"rid": "kpermukiman", "pos": Vector2(704.0, 320.0), "name": "08_kpermukiman_manor"},
	]

	var cur_rid: String = ""
	var mroot: Node2D = null
	var cam: Camera2D = null

	var shot_only: String = OS.get_environment("SHOT_ONLY")
	for sh: Dictionary in shots:
		if not shot_only.is_empty() and str(sh["name"]) != shot_only:
			continue
		var rid: String = str(sh["rid"])
		if rid != cur_rid:
			if mroot != null:
				mroot.queue_free()
				for _k: int in 2:
					await process_frame
			var ps: PackedScene = ResourceLoader.load("res://maps/%s.tscn" % rid) as PackedScene
			if ps == null:
				continue
			mroot = ps.instantiate() as Node2D
			root.add_child(mroot)
			cam = Camera2D.new()
			mroot.add_child(cam)
			cam.make_current()
			cur_rid = rid

		cam.position = sh["pos"] as Vector2
		for _i: int in 2:
			await process_frame
		RenderingServer.force_draw(false)
		var img: Image = root.get_viewport().get_texture().get_image()
		var out_p: String = "%s/%s_%s.png" % [OUT_DIR, tag, str(sh["name"])]
		img.save_png(out_p)
		print_rich("Saved: " + out_p)

	if mroot != null:
		mroot.queue_free()
	quit(0)

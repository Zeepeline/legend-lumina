extends "res://tools/build_v2_weapon_anchors.gd"
## Audit dan komposisi offline kombo, selalu memakai sumber pose/anchor yang sama.
func _init() -> void:
	if not _load_pivots():
		quit(1)
		return
	var anchors: Dictionary = _build_all_anchors()
	var anims: Dictionary = anchors["anims"] as Dictionary
	var grip_error: float = 0.0
	var join_error: float = 0.0
	for spec: Array in ActionMotion.WEAPON_SPECS:
		var anim: String = str(spec[0])
		for di: int in range(8):
			var frames: Array = (anims[anim] as Array)[di] as Array
			for fr: Array in frames:
				if ActionMotion.weapon_kind(anim) != "weapon_sword":
					var axis: Vector2 = Vector2(sin(deg_to_rad(float(fr[8]))), -cos(deg_to_rad(float(fr[8]))))
					var span: Vector2 = Vector2(float(fr[5])-float(fr[0]), float(fr[6])-float(fr[1]))
					grip_error = maxf(grip_error, absf(span.cross(axis)))
			var stage: int = ActionMotion.weapon_stage(anim)
			var previous: String = ActionMotion.weapon_kind(anim) + ("_2" if stage == 3 else ("_3" if stage == 1 else ""))
			var last_frame: int = 7 if stage == 1 else ActionMotion.WEAPON_CHAIN_LAST_FRAME
			var last: Array = ((anims[previous] as Array)[di] as Array)[last_frame] as Array
			var first: Array = frames[0] as Array
			for index: int in range(9):
				join_error = maxf(join_error, absf(float(first[index])-float(last[index])))
	print_rich("Audit kombo 9 klip × 8 arah: grip maks %.2f px; sambungan maks %.2f" % [grip_error, join_error])
	for kind: String in ["weapon_axe", "weapon_spear"]:
		var first_axis: Vector3 = ActionMotion.weapon_axis(kind, 4)
		var finisher_axis: Vector3 = ActionMotion.weapon_axis(kind + "_3", 4)
		var axis_difference: float = rad_to_deg(acos(clampf(first_axis.dot(finisher_axis), -1.0, 1.0)))
		print_rich("Perbedaan arah kontak %s tahap 1/3: %.1f derajat" % [kind, axis_difference])
	if grip_error > 0.2 or join_error > 0.2:
		push_error("Genggaman/sambungan kombo belum layak")
		quit(1)
		return
	if OS.get_environment("AUDIT_ONLY") == "1":
		print_rich("SELESAI audit kombo")
		quit(0)
		return
	var cfg: Dictionary = {
		"hair": "spiky", "hair_pal": [Color("#9a6a42"), Color("#684228"), Color("#3e2218"), Color("#f6d268"), Color("#a67028")],
		"top": "tunic", "top_pal": [Color("#72c478"), Color("#3c8c58"), Color("#204c3c"), Color("#f6d268"), Color("#a67028")],
		"bottom": "pants", "bottom_pal": [Color("#9c7856"), Color("#6e4e36"), Color("#442c22"), Color("#c49a68"), Color("#6a4628")],
		"boots": "boots", "boots_pal": [Color("#785238"), Color("#503224"), Color("#2c1816"), Color("#b88a56"), Color("#724c2a")],
		"weapon": "iron_sword", "preview_padding": 16
	}
	var sheet: Image = Image.create(2688, 672, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("#1c222c"))
	var metadata: Dictionary = {"timings": [], "cell": 112, "chain_last_frame": ActionMotion.WEAPON_CHAIN_LAST_FRAME}
	var fist: Image = Image.load_from_file(ProjectSettings.globalize_path(OUT_FIST_PNG))
	for kind: int in range(3):
		var kind_timings: Array = []
		cfg["weapon"] = ["iron_sword", "battle_axe", "iron_spear"][kind]
		for stage: int in range(3):
			var anim: String = ["weapon_sword", "weapon_axe", "weapon_spear"][kind] + ("_" + str(stage+1) if stage > 0 else "")
			var timings: Array = []
			var body: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_DIR + "human_doll_2d_v2_%s_8dir.png" % anim))
			if body == null:
				quit(1)
				return
			for fi: int in range(8):
				timings.append(ActionMotion.frame_duration(anim, fi))
				for view: int in range(2):
					var dir: int = 2 if view == 0 else 1
					var cell: Image = _compose_real_weapon_cell(body, anchors, fist, anim, dir, fi, cfg)
					sheet.blend_rect(cell, Rect2i(0,0,112,112), Vector2i((stage*8+fi)*112,(kind*2+view)*112))
			kind_timings.append(timings)
		(metadata["timings"] as Array).append(kind_timings)
	var dest: String = ProjectSettings.globalize_path("res://../docs/previews/")
	var err: Error = sheet.save_png(dest + "weapon_combo_123.png")
	var file: FileAccess = FileAccess.open(dest + "weapon_combo_123.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(metadata))
	file.close()
	print_rich("SELESAI preview kombo: %s" % error_string(err))
	quit(0 if err == OK else 1)

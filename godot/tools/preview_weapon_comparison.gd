extends "res://tools/build_v2_weapon_anchors.gd"
## Komposisi offline dari sheet hasil baker dan anchor yang sama dengan runtime.
func _init() -> void:
	if not _load_pivots():
		quit(1)
		return
	var anchors: Dictionary = _build_all_anchors()
	var worst_grip_error: float = 0.0
	for anim: String in ["weapon_axe", "weapon_spear"]:
		for dir_frames: Array in (anchors["anims"] as Dictionary)[anim] as Array:
			for fr: Array in dir_frames:
				var axis: Vector2 = Vector2(sin(deg_to_rad(float(fr[8]))), -cos(deg_to_rad(float(fr[8]))))
				var span: Vector2 = Vector2(float(fr[5])-float(fr[0]), float(fr[6])-float(fr[1]))
				worst_grip_error = maxf(worst_grip_error, absf(span.cross(axis)))
	print_rich("Audit jarak tangan kiri terhadap sumbu gagang (seluruh arah): %.2f px" % worst_grip_error)
	var fist: Image = Image.load_from_file(ProjectSettings.globalize_path(OUT_FIST_PNG))
	var cfg: Dictionary = {
		"hair": "spiky", "hair_pal": [Color("#9a6a42"), Color("#684228"), Color("#3e2218"), Color("#f6d268"), Color("#a67028")],
		"top": "tunic", "top_pal": [Color("#72c478"), Color("#3c8c58"), Color("#204c3c"), Color("#f6d268"), Color("#a67028")],
		"bottom": "pants", "bottom_pal": [Color("#9c7856"), Color("#6e4e36"), Color("#442c22"), Color("#c49a68"), Color("#6a4628")],
		"boots": "boots", "boots_pal": [Color("#785238"), Color("#503224"), Color("#2c1816"), Color("#b88a56"), Color("#724c2a")], "weapon": "iron_sword"
	}
	cfg["preview_padding"] = 16
	var result: Image = Image.create(1792, 672, false, Image.FORMAT_RGBA8)
	result.fill(Color("#1c222c"))
	var old: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_DIR + "human_doll_2d_v2_attack_8dir.png"))
	for row: int in range(6):
		var kind: int = row / 2
		var anim: String = ["weapon_sword", "weapon_axe", "weapon_spear"][kind]
		cfg["weapon"] = ["iron_sword", "battle_axe", "iron_spear"][kind]
		var dir: int = 2 if row % 2 == 0 else 1
		var body: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_DIR + "human_doll_2d_v2_%s_8dir.png" % anim))
		for fi: int in range(8):
			result.blend_rect(_compose_real_weapon_cell(old, anchors, fist, "attack", dir, fi, cfg), Rect2i(0,0,112,112), Vector2i(fi*112,row*112))
			result.blend_rect(_compose_real_weapon_cell(body, anchors, fist, anim, dir, fi, cfg), Rect2i(0,0,112,112), Vector2i((fi+8)*112,row*112))
	var err: Error = result.save_png(ProjectSettings.globalize_path("res://../docs/previews/weapon_comparison_review.png"))
	print_rich("SELESAI preview perbandingan senjata: %s" % error_string(err))
	quit(0 if err == OK else 1)

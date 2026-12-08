extends SceneTree
## Pengujian otomatis LuminaPixelCleanerEngine, LuminaPixelCleanerDock, & plugin.

const PLUGIN_SCRIPT_PATH: String = "res://addons/lumina_pixel_cleaner/plugin.gd"
const HOUSE_A_PNG: String = "res://assets/art/buildings/sp_houseA.png"
const RANCH_BODY_PNG: String = "res://assets/art/buildings/layered/village_ranch_body.png"
const HOUSE_ARKA_SCENE: String = "res://maps/buildings/layered_house_arka.tscn"

var _passed: int = 0
var _failed: int = 0
var _started: bool = false
var _finished: bool = false


func _process(_delta: float) -> bool:
	if _finished:
		return true
	if not _started:
		_started = true
		call_deferred(&"_run_all")
	return false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]PIXEL_CLEANER FAIL: %s[/color]" % msg)


func _run_all() -> void:
	await process_frame
	_test_presets()
	_test_quantizer_and_grout_specks()
	_test_cell_flattening_and_soft_seams()
	_test_synthetic_pipeline()
	_test_real_assets_in_memory()
	_test_backup_apply_restore_cycle()
	_test_node_and_dock_integration()

	print_rich(
		"[color=cyan]TEST_LUMINA_PIXEL_CLEANER: %d lolos, %d gagal[/color]" % [_passed, _failed]
	)
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_presets() -> void:
	var presets: Array[Dictionary] = LuminaPixelCleanerEngine.get_preset_list()
	_assert(presets.size() == 6, "memiliki 6 preset bawaan")
	var expected_ids: Array[String] = [
		"ai_pixel_ketat",
		"ai_material_6w",
		"palet_desa",
		"seimbang",
		"ringan",
		"sprite_kecil",
	]
	for pid: String in expected_ids:
		var opts: Dictionary = LuminaPixelCleanerEngine.get_preset_opts(pid)
		_assert(str(opts.get("id", "")) == pid, "preset %s tersedia" % pid)


func _test_quantizer_and_grout_specks() -> void:
	var pals: Array[Dictionary] = LuminaPixelPaletteQuantizer.get_curated_palette_list()
	_assert(pals.size() == 4, "memiliki 4 palet terkurasi")

	var desa_cols: PackedInt32Array = (
		LuminaPixelPaletteQuantizer.get_curated_palette_colors("desa_cozy")
	)
	_assert(desa_cols.size() == 18, "palet desa_cozy berisi 18 warna")
	var luma_sorted: bool = true
	var prev_luma: float = -1.0
	for cv: int in desa_cols:
		var r: float = float((cv >> 16) & 0xFF)
		var g: float = float((cv >> 8) & 0xFF)
		var b: float = float(cv & 0xFF)
		var cur_luma: float = 0.299 * r + 0.587 * g + 0.114 * b
		if cur_luma + 0.01 < prev_luma:
			luma_sorted = false
			break
		prev_luma = cur_luma
	_assert(luma_sorted, "warna palet terurut menaik berdasar luminansi")

	var house_img: Image = LuminaPixelCleanerEngine.load_source_image(HOUSE_A_PNG, false)
	if house_img != null:
		var ext_pal: PackedInt32Array = (
			LuminaPixelPaletteQuantizer.extract_palette_from_image(house_img, 12)
		)
		_assert(
			ext_pal.size() >= 2 and ext_pal.size() <= 12,
			"ekstrak palet PNG <= 12 warna (%d)" % ext_pal.size()
		)
		var sw: Image = LuminaPixelPaletteQuantizer.build_palette_swatch_image(ext_pal, 14)
		_assert(
			sw != null and not sw.is_empty() and sw.get_format() == Image.FORMAT_RGBA8,
			"strip swatch palet RGBA8 valid"
		)

	var w: int = 48
	var h: int = 48
	var ai_brick: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y: int in h:
		for x: int in w:
			var r: int = 155 + x
			var g: int = 84 + y
			var b: int = 40 + ((x + y) % 29)
			ai_brick.set_pixel(x, y, Color8(r, g, b, 255))

	var grout_shades: Array[Color] = [
		Color8(80, 13, 3, 255),
		Color8(80, 13, 3, 255),
		Color8(49, 7, 1, 255),
		Color8(68, 18, 10, 255),
		Color8(56, 22, 14, 255),
		Color8(74, 26, 16, 255),
	]
	for x: int in w:
		ai_brick.set_pixel(x, 24, grout_shades[x % grout_shades.size()])

	ai_brick.set_pixel(24, 12, Color8(49, 7, 1, 255))
	ai_brick.set_pixel(12, 34, Color8(248, 245, 232, 255))

	var ai_opts: Dictionary = LuminaPixelCleanerEngine.get_preset_opts("ai_material_6w")
	ai_opts["max_colors"] = 5
	ai_opts["quantize_mode"] = "kmeans"
	ai_opts["unify_dark_grout"] = true
	ai_opts["absorb_specks"] = true
	ai_opts["mode_filter_passes"] = 1

	var res: Dictionary = LuminaPixelCleanerEngine.clean_image(ai_brick, ai_opts)
	var clean_img: Image = res.get("image", null) as Image
	var st: Dictionary = res.get("stats", {}) as Dictionary
	_assert(bool(st.get("ok", false)) and clean_img != null, "bata AI sintetis berhasil dibersihkan")
	_assert(
		int(st["orig_colors"]) > 1500,
		"bata AI sintetis punya >1500 warna awal (%d)" % int(st["orig_colors"])
	)
	_assert(
		int(st["clean_colors"]) <= 5,
		"bata AI sintetis dipadatkan ke <= 5 warna (%d)" % int(st["clean_colors"])
	)
	_assert(
		int(st["elapsed_ms"]) < 500,
		"kuantisasi K-Means++ AI cepat (<500ms, got %d ms)" % int(st["elapsed_ms"])
	)

	var grout_colors: Dictionary = {}
	var first_grout: Color = clean_img.get_pixel(0, 24)
	for x: int in w:
		var gc: Color = clean_img.get_pixel(x, 24)
		var gkey: int = (gc.r8 << 16) | (gc.g8 << 8) | gc.b8
		grout_colors[gkey] = true
	_assert(
		grout_colors.size() == 1 and first_grout.a8 == 255,
		"garis sela horizontal 1px utuh & disatukan menjadi 1 warna (%d)" % grout_colors.size()
	)
	var fg_lum: float = (
		0.299 * float(first_grout.r8)
		+ 0.587 * float(first_grout.g8)
		+ 0.114 * float(first_grout.b8)
	)
	_assert(fg_lum <= 46.0 and fg_lum > 0.0, "warna sela tetap gelap non-hitam-pekat")

	var dark_dot: Color = clean_img.get_pixel(24, 12)
	var dd_lum: float = (
		0.299 * float(dark_dot.r8) + 0.587 * float(dark_dot.g8) + 0.114 * float(dark_dot.b8)
	)
	_assert(dd_lum > 46.0, "bintik gelap terisolasi di dalam bata terserap")

	var cream_dot: Color = clean_img.get_pixel(12, 34)
	var cream_nbr: Color = clean_img.get_pixel(13, 34)
	_assert(
		cream_dot.r8 == cream_nbr.r8 and cream_dot.g8 == cream_nbr.g8
		and cream_dot.b8 == cream_nbr.b8,
		"bintik terang kontras 1px di dalam bata terserap ke warna tetangga"
	)


func _build_dirty_synthetic_image() -> Image:
	var img: Image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	# 1. Debu yatim 1 px di pojok kiri atas & tepi semi-alpha lemah
	img.set_pixel(1, 1, Color8(180, 120, 90, 255))
	img.set_pixel(3, 5, Color8(160, 100, 80, 90))

	# 2. Badan tembok noisy + semi-alpha + outline #000000 di baris y=5 & y=26
	for y: int in range(5, 27):
		for x: int in range(5, 27):
			var is_border: bool = (x == 5 or x == 26 or y == 5 or y == 26)
			if is_border:
				img.set_pixel(x, y, Color8(0, 0, 0, 255))
			else:
				var tone: int = ((x * 7 + y * 13) % 24) - 12
				img.set_pixel(
					x,
					y,
					Color8(
						clampi(210 + tone, 120, 248),
						clampi(165 + tone, 90, 220),
						clampi(125 + tone, 70, 190),
						200 if (x == 6 and y < 12) else 255
					)
				)

	# 3. Fringe magenta di luar zona daun (x=7..10, y=6) & bintik noise 1px mencolok
	img.set_pixel(8, 6, Color8(210, 60, 195, 255))
	img.set_pixel(14, 14, Color8(245, 235, 220, 255))
	img.set_pixel(16, 18, Color8(255, 18, 12, 255))

	# 4. Daun hijau + bunga terang dekat daun (harus dilindungi dari penghapusan magenta)
	for y: int in range(20, 23):
		for x: int in range(8, 11):
			img.set_pixel(x, y, Color8(60, 145, 55, 255))
	img.set_pixel(11, 21, Color8(240, 225, 245, 255))

	# 5. Kaca jendela biru NightLightFx (x=18..22, y=10..15)
	for y: int in range(10, 16):
		for x: int in range(18, 23):
			img.set_pixel(x, y, Color8(48, 86, 175, 255))

	return img


func _test_synthetic_pipeline() -> void:
	var dirty: Image = _build_dirty_synthetic_image()
	var res: Dictionary = LuminaPixelCleanerEngine.clean_image(
		dirty, LuminaPixelCleanerEngine.get_preset_opts("seimbang")
	)
	var clean_img: Image = res.get("image", null) as Image
	var st: Dictionary = res.get("stats", {}) as Dictionary

	_assert(bool(st.get("ok", false)) and clean_img != null, "clean_image menghasilkan output valid")
	_assert(int(st["clean_semi_alpha"]) == 0, "0 semi-alpha setelah pembersihan")
	_assert(int(st["clean_pure_black"]) == 0, "0 hitam pekat #000000 setelah pembersihan")
	_assert(clean_img.get_pixel(1, 1).a8 == 0, "piksel yatim (1,1) dibuang bersih")
	_assert(clean_img.get_pixel(3, 5).a8 == 0, "piksel semi-alpha lemah (3,5) dibersihkan")
	_assert(int(st["clean_magenta"]) == 0, "fringe magenta di luar bunga dibersihkan")
	_assert(
		int(st["orig_nfx_glass"]) > 0 and int(st["orig_nfx_glass"]) == int(st["clean_nfx_glass"]),
		"jumlah piksel kaca NightLightFx 100%% utuh (%d == %d)" % [
			int(st["orig_nfx_glass"]), int(st["clean_nfx_glass"])
		]
	)
	var gpx: Color = clean_img.get_pixel(20, 12)
	_assert(
		gpx.r8 == 48 and gpx.g8 == 86 and gpx.b8 == 175,
		"piksel kaca biru NightLightFx tetap identik RGB"
	)
	var bflw: Color = clean_img.get_pixel(11, 21)
	_assert(bflw.r8 == 240 and bflw.g8 == 225 and bflw.b8 == 245, "bunga terang dekat daun terjaga")
	var border_col: Color = clean_img.get_pixel(5, 5)
	_assert(
		border_col.r8 == 46 and border_col.g8 == 30 and border_col.b8 == 34,
		"outline #000000 diganti ke tinta hangat #2E1E22"
	)
	_assert(
		int(st["clean_colors"]) < int(st["orig_colors"]),
		"jumlah warna berkurang (%d -> %d)" % [int(st["orig_colors"]), int(st["clean_colors"])]
	)
	_assert(
		int(st["clean_iso1px"]) <= int(st["orig_iso1px"]),
		"noise 1px tidak bertambah (%d -> %d)" % [int(st["orig_iso1px"]), int(st["clean_iso1px"])]
	)
	_assert(clean_img.get_pixel(16, 18).s <= 0.78, "over-coloring neon teredam")


func _test_real_assets_in_memory() -> void:
	var house_img: Image = LuminaPixelCleanerEngine.load_source_image(HOUSE_A_PNG, false)
	_assert(house_img != null and not house_img.is_empty(), "sp_houseA.png termuat")
	if house_img != null:
		var r1: Dictionary = LuminaPixelCleanerEngine.clean_image(
			house_img, LuminaPixelCleanerEngine.get_preset_opts("seimbang")
		)
		var s1: Dictionary = r1["stats"] as Dictionary
		_assert(int(s1["clean_pure_black"]) == 0, "sp_houseA seimbang 0 #000000")
		_assert(int(s1["clean_semi_alpha"]) == 0, "sp_houseA seimbang 0 semi-alpha")
		_assert(
			int(s1["clean_colors"]) <= int(s1["orig_colors"]),
			"sp_houseA jumlah warna turun/terkendali (%d -> %d)" % [
				int(s1["orig_colors"]), int(s1["clean_colors"])
			]
		)
		_assert(
			int(s1["elapsed_ms"]) < 3000,
			"kinerja cepat (<3s, got %d ms)" % int(s1["elapsed_ms"])
		)

		var r2: Dictionary = LuminaPixelCleanerEngine.clean_image(
			house_img, LuminaPixelCleanerEngine.get_preset_opts("ai_pixel_ketat")
		)
		var s2: Dictionary = r2["stats"] as Dictionary
		_assert(
			int(s2["clean_colors"]) <= 16,
			"preset ai_pixel_ketat menjaga <= 16 warna (%d)" % int(s2["clean_colors"])
		)

		var r3: Dictionary = LuminaPixelCleanerEngine.clean_image(
			house_img, LuminaPixelCleanerEngine.get_preset_opts("ai_material_6w")
		)
		var s3: Dictionary = r3["stats"] as Dictionary
		_assert(
			int(s3["clean_colors"]) <= 6,
			"preset ai_material_6w menjaga <= 6 warna (%d)" % int(s3["clean_colors"])
		)

	var raw_path: String = ProjectSettings.globalize_path("res://").path_join(
		"../tools/village_ranch_preview/source/village_ranch_raw.png"
	)
	if FileAccess.file_exists(raw_path):
		var raw_img: Image = Image.load_from_file(raw_path)
		_assert(raw_img != null and not raw_img.is_empty(), "village_ranch_raw.png termuat")
		if raw_img != null:
			raw_img.resize(240, 134, Image.INTERPOLATE_BILINEAR)
			var ra: Dictionary = LuminaPixelCleanerEngine.clean_image(
				raw_img, LuminaPixelCleanerEngine.get_preset_opts("ai_pixel_ketat")
			)
			var sa: Dictionary = ra["stats"] as Dictionary
			_assert(
				int(sa["orig_colors"]) > 500,
				"gambar AI downscaled punya >500 warna (%d)" % int(sa["orig_colors"])
			)
			_assert(
				int(sa["clean_colors"]) <= 16,
				"gambar AI dikuantisasi ke <= 16 warna (%d)" % int(sa["clean_colors"])
			)
			_assert(int(sa["clean_semi_alpha"]) == 0, "gambar AI 0 semi-alpha")
			_assert(int(sa["clean_pure_black"]) == 0, "gambar AI 0 #000000")
			_assert(
				int(sa["elapsed_ms"]) < 3500,
				"kuantisasi gambar AI cepat (<3500ms, got %d ms)" % int(sa["elapsed_ms"])
			)
			var ra_img: Image = ra["image"] as Image
			_assert(
				ra_img.get_pixel(0, 0).a8 == 0,
				"latar chroma magenta sudut village_ranch_raw menjadi transparan"
			)

			var rpd: Dictionary = LuminaPixelCleanerEngine.clean_image(
				raw_img, LuminaPixelCleanerEngine.get_preset_opts("palet_desa")
			)
			var spd: Dictionary = rpd["stats"] as Dictionary
			var pd_img: Image = rpd["image"] as Image
			_assert(
				int(spd["clean_colors"]) <= 24,
				"palet_desa pada gambar AI terjaga <= 24 warna (%d)" % int(spd["clean_colors"])
			)
			_assert(
				pd_img.get_pixel(0, 0).a8 == 0,
				"palet_desa juga membersihkan latar chroma magenta sudut"
			)

	var ranch_img: Image = LuminaPixelCleanerEngine.load_source_image(RANCH_BODY_PNG, false)
	_assert(ranch_img != null and not ranch_img.is_empty(), "village_ranch_body.png termuat")
	if ranch_img != null:
		var rr: Dictionary = LuminaPixelCleanerEngine.clean_image(
			ranch_img, LuminaPixelCleanerEngine.get_preset_opts("seimbang")
		)
		var rs: Dictionary = rr["stats"] as Dictionary
		_assert(int(rs["orig_nfx_glass"]) > 0, "village_ranch_body punya kaca NightLightFx")
		_assert(
			int(rs["orig_nfx_glass"]) == int(rs["clean_nfx_glass"]),
			"NightLightFx village_ranch_body terjaga 100%% (%d == %d)" % [
				int(rs["orig_nfx_glass"]), int(rs["clean_nfx_glass"])
			]
		)

		var rp: Dictionary = LuminaPixelCleanerEngine.clean_image(
			ranch_img, LuminaPixelCleanerEngine.get_preset_opts("palet_desa")
		)
		var sp: Dictionary = rp["stats"] as Dictionary
		_assert(
			int(sp["orig_nfx_glass"]) > 0
			and int(sp["clean_nfx_glass"]) == int(sp["orig_nfx_glass"]),
			"palet_desa menjaga kaca NightLightFx 100%% utuh (%d == %d)" % [
				int(sp["orig_nfx_glass"]), int(sp["clean_nfx_glass"])
			]
		)


func _test_backup_apply_restore_cycle() -> void:
	var tmp_dir: String = "/tmp/lumina_pixel_cleaner_test"
	var bak_dir: String = tmp_dir.path_join("backup")
	var sprite_path: String = tmp_dir.path_join("test_sprite.png")
	DirAccess.make_dir_recursive_absolute(tmp_dir)

	var dirty: Image = _build_dirty_synthetic_image()
	dirty.save_png(sprite_path)
	var orig_bytes: PackedByteArray = FileAccess.get_file_as_bytes(sprite_path)

	var st1: Dictionary = LuminaPixelCleanerEngine.apply_clean_to_file(
		sprite_path, LuminaPixelCleanerEngine.get_preset_opts("seimbang"), bak_dir
	)
	_assert(bool(st1.get("ok", false)), "apply_clean_to_file pertama berhasil")
	_assert(LuminaPixelCleanerEngine.has_backup(sprite_path, bak_dir), "cadangan asli tercipta")

	var st2: Dictionary = LuminaPixelCleanerEngine.apply_clean_to_file(
		sprite_path, LuminaPixelCleanerEngine.get_preset_opts("ai_material_6w"), bak_dir
	)
	_assert(bool(st2.get("ok", false)), "re-apply membaca ulang dari cadangan asli")
	_assert(
		int(st2["orig_pure_black"]) > 0,
		"re-apply tetap memakai gambar asli bertanda #000 dari backup"
	)

	var restored_ok: bool = LuminaPixelCleanerEngine.restore_from_backup(sprite_path, bak_dir)
	_assert(restored_ok, "restore_from_backup mengembalikan true")
	var after_bytes: PackedByteArray = FileAccess.get_file_as_bytes(sprite_path)
	_assert(after_bytes == orig_bytes, "isi PNG pasca-restore 100% identik bit-for-bit")

	_cleanup_dir_recursive(tmp_dir)


func _test_node_and_dock_integration() -> void:
	var ps: PackedScene = ResourceLoader.load(HOUSE_ARKA_SCENE) as PackedScene
	_assert(ps != null, "layered_house_arka.tscn dimuat")
	if ps != null:
		var inst: Node = ps.instantiate()
		var node_pngs: Array[String] = LuminaPixelCleanerEngine.collect_png_paths_from_node(inst)
		_assert(node_pngs.size() >= 4, "collect_png_paths_from_node menemukan >= 4 layer PNG")
		inst.free()

	var plugin_scr: Script = ResourceLoader.load(PLUGIN_SCRIPT_PATH) as Script
	_assert(plugin_scr != null and plugin_scr.can_instantiate(), "lumina_pixel_cleaner/plugin.gd valid")

	var dock: LuminaPixelCleanerDock = LuminaPixelCleanerDock.new()
	_assert(dock != null, "LuminaPixelCleanerDock terinstansiasi")
	var list: Array[String] = [HOUSE_A_PNG]
	dock.set_targets(list)
	_assert(dock.get_current_target_path() == HOUSE_A_PNG, "target aktif sp_houseA.png")
	dock.select_preset("ai_material_6w")
	var opts: Dictionary = dock.get_options()
	_assert(
		int(opts["max_colors"]) == 6
		and str(opts["quantize_mode"]) == "kmeans"
		and bool(opts["unify_dark_grout"])
		and bool(opts["absorb_specks"]),
		"preset ai_material_6w diterapkan ke UI"
	)
	dock.set_reference_png(HOUSE_A_PNG)
	var ref_opts: Dictionary = dock.get_options()
	_assert(
		str(ref_opts["quantize_mode"]) == "palette_snap"
		and str(ref_opts["reference_png_path"]) == HOUSE_A_PNG,
		"set_reference_png mengaktifkan mode palette_snap & path referensi"
	)
	dock.select_preset("ai_pixel_ketat")
	_assert(
		int(dock.get_options().get("cell_flatten", -1)) == 2,
		"preset ai_pixel_ketat menyetel cell_flatten == 2"
	)
	dock.select_preset("seimbang")
	_assert(
		int(dock.get_options().get("cell_flatten", -1)) == 0,
		"preset seimbang menyetel cell_flatten == 0"
	)
	dock.free()


func _test_cell_flattening_and_soft_seams() -> void:
	var w: int = 32
	var h: int = 16
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var terracotta: Color = Color8(190, 96, 56, 255)
	var mud_blotch: Color = Color8(138, 72, 46, 255)
	var stone_grey: Color = Color8(136, 134, 130, 255)
	var stone_blotch: Color = Color8(108, 106, 102, 255)
	var soft_seam: Color = Color8(92, 54, 42, 255)
	var dark_mortar: Color = Color8(80, 13, 3, 255)

	for y: int in h:
		for x: int in w:
			if x == 0 or x == w - 1 or y == 0 or y == h - 1:
				img.set_pixel(x, y, dark_mortar)
			elif x == 15:
				img.set_pixel(x, y, soft_seam)
			elif x < 15:
				img.set_pixel(x, y, terracotta)
			else:
				img.set_pixel(x, y, stone_grey)

	for y: int in range(6, 8):
		for x: int in range(5, 10):
			img.set_pixel(x, y, mud_blotch)
	img.set_pixel(1, 1, Color8(232, 166, 118, 255))

	for y: int in range(6, 8):
		for x: int in range(21, 25):
			img.set_pixel(x, y, stone_blotch)

	var opts: Dictionary = LuminaPixelCleanerEngine.get_preset_opts("ai_pixel_ketat")
	opts["max_colors"] = 12
	opts["cell_flatten"] = 2
	var res: Dictionary = LuminaPixelCleanerEngine.clean_image(img, opts)
	var clean_img: Image = res.get("image", null) as Image
	_assert(clean_img != null and not clean_img.is_empty(), "uji rata bidang menghasilkan gambar valid")

	var base_left: Color = clean_img.get_pixel(3, 3)
	var blotch_left: Color = clean_img.get_pixel(7, 6)
	var rim_speck: Color = clean_img.get_pixel(1, 1)
	_assert(
		blotch_left.r8 == base_left.r8 and blotch_left.g8 == base_left.g8
		and blotch_left.b8 == base_left.b8,
		"bercak shading 10px di dalam bata kiri diratakan ke warna dasar"
	)
	_assert(
		rim_speck.r8 == base_left.r8 and rim_speck.g8 == base_left.g8
		and rim_speck.b8 == base_left.b8,
		"bintik sudut 1px pucat pada bata kiri diserap ke warna dasar"
	)

	var seam_px: Color = clean_img.get_pixel(15, 7)
	var left_nbr: Color = clean_img.get_pixel(14, 7)
	var right_nbr: Color = clean_img.get_pixel(16, 7)
	var seam_lum: float = (
		0.299 * float(seam_px.r8) + 0.587 * float(seam_px.g8) + 0.114 * float(seam_px.b8)
	)
	var left_lum: float = (
		0.299 * float(left_nbr.r8) + 0.587 * float(left_nbr.g8) + 0.114 * float(left_nbr.b8)
	)
	var right_lum: float = (
		0.299 * float(right_nbr.r8) + 0.587 * float(right_nbr.g8) + 0.114 * float(right_nbr.b8)
	)
	_assert(
		seam_lum + 20.0 < left_lum and seam_lum + 20.0 < right_lum,
		"garis sela halus vertikal 1px tetap gelap & tidak terhapus"
	)

	var stone_clean: Color = clean_img.get_pixel(27, 10)
	var stone_patch: Color = clean_img.get_pixel(22, 6)
	_assert(
		absf(float(stone_clean.r8 - stone_clean.b8)) <= 18.0,
		"bata batu abu-abu tetap abu-abu & tidak tercampur warna terakota"
	)
	_assert(
		stone_patch.r8 == stone_clean.r8 and stone_patch.g8 == stone_clean.g8
		and stone_patch.b8 == stone_clean.b8,
		"bercak pada bata batu abu-abu ikut diratakan mulus"
	)


func _cleanup_dir_recursive(path: String) -> void:
	var dir: DirAccess = DirAccess.open(path)
	if dir == null:
		return
	for f: String in dir.get_files():
		dir.remove(f)
	for sub: String in dir.get_directories():
		_cleanup_dir_recursive(path.path_join(sub))
	DirAccess.remove_absolute(path)

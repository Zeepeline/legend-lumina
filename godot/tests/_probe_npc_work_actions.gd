extends SceneTree
## Probe visual OpenGL (4 panel 480x270 -> 960x540 nearest) untuk Self-Review Gate Siklus 2:
## Memeriksa keselarasan pegangan alat kerja, proporsi pada skin 2D flat 0.80x, Y-sorting,
## partikel & stasiun kerja (landasan, lesung, pelampung) di semua 13 profesi NPC.

const PIXEL_KIT_RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const OUT_DIR: String = "/Users/herlambang/.gemini/antigravity/brain/9e32426a-e30e-4618-9b3f-de87b5a11574/scratch"


func _init() -> void:
	call_deferred(&"_run")


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	await _render_panel_1_forge_repair()
	await _render_panel_2_sweep_fish()
	await _render_panel_3_craft_and_farm_v2()
	await _render_panel_4_carry_and_study()
	print_rich("[color=green]SELESAI: 4 panel self-review NPC Work Actions tersimpan di %s[/color]" % OUT_DIR)
	quit(0)


func _make_stage(title: String, bg_col: Color, tile_col: Color) -> Node2D:
	var stage: Node2D = Node2D.new()
	root.add_child(stage)

	var cam: Camera2D = Camera2D.new()
	cam.position = Vector2(240.0, 135.0)
	cam.zoom = Vector2.ONE
	cam.enabled = true
	stage.add_child(cam)
	cam.make_current()

	var bg: ColorRect = ColorRect.new()
	bg.color = bg_col
	bg.position = Vector2.ZERO
	bg.size = Vector2(480.0, 270.0)
	bg.z_index = -20
	stage.add_child(bg)

	# Lantai petak piksel lembut agar skala & bayangan kaki terlihat jelas
	for gx: int in range(0, 480, 32):
		for gy: int in range(28, 270, 32):
			if ((gx / 32) + (gy / 32)) % 2 == 0:
				var sq: ColorRect = ColorRect.new()
				sq.color = tile_col
				sq.position = Vector2(float(gx), float(gy))
				sq.size = Vector2(32.0, 32.0)
				sq.z_index = -19
				stage.add_child(sq)

	var header_bg: ColorRect = ColorRect.new()
	header_bg.color = Color(0.08, 0.07, 0.06, 0.92)
	header_bg.position = Vector2.ZERO
	header_bg.size = Vector2(480.0, 22.0)
	header_bg.z_index = 40
	stage.add_child(header_bg)

	var lbl: Label = Label.new()
	lbl.text = title
	lbl.position = Vector2(8.0, 3.0)
	lbl.add_theme_font_size_override(&"font_size", 10)
	lbl.add_theme_color_override(&"font_color", Color(1.0, 0.95, 0.78, 1.0))
	lbl.z_index = 41
	stage.add_child(lbl)

	return stage


func _spawn_showcase_actor(
	stage: Node2D,
	pos: Vector2,
	skin_name: String,
	label_text: String,
	tool_kind: StringName,
	facing_dir: String,
	is_working: bool,
	is_moving: bool,
	rig_action: String,
	rig_frame: int,
	trigger_impact: bool,
	sim_steps: int,
	water_rect: Rect2 = Rect2()
) -> void:
	if water_rect.size.x > 0.0:
		var wr: ColorRect = ColorRect.new()
		wr.color = Color(0.18, 0.48, 0.68, 0.95)
		wr.position = water_rect.position
		wr.size = water_rect.size
		wr.z_index = -15
		stage.add_child(wr)
		var rim: ColorRect = ColorRect.new()
		rim.color = Color(0.32, 0.64, 0.80, 0.95)
		rim.position = water_rect.position
		rim.size = Vector2(water_rect.size.x, 2.0)
		rim.z_index = -14
		stage.add_child(rim)

	var holder: Node2D = Node2D.new()
	holder.position = pos
	stage.add_child(holder)

	# Bayangan kaki NPC
	var sh: Polygon2D = Polygon2D.new()
	sh.color = Color(0.05, 0.04, 0.04, 0.36)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 12:
		var a: float = TAU * float(i) / 12.0
		pts.append(Vector2(cos(a) * 10.0, sin(a) * 4.5 + 3.0))
	sh.polygon = pts
	sh.z_index = -5
	holder.add_child(sh)

	var rig: PixelKitRig = PIXEL_KIT_RIG_SCENE.instantiate() as PixelKitRig
	rig.skin = skin_name
	rig.position = Vector2(0.0, NpcActor.PIXEL_KIT_FEET_Y)
	holder.add_child(rig)
	rig.face_vec(_dir_vec(facing_dir))
	if rig_frame >= 0:
		rig.hold_frame(rig_action, rig_frame)
	else:
		rig.play(rig_action)

	var fx: NpcWorkActionFx = NpcWorkActionFx.new()
	holder.add_child(fx)
	var bh: float = rig.get_visual_height()
	var is_chop: bool = rig_action == "chop"
	fx.set_work_state(tool_kind, facing_dir, is_working, is_moving, rig_frame, is_chop, bh)
	for _s: int in sim_steps:
		fx._process(0.08)
	if trigger_impact:
		fx.trigger_manual_impact()
		fx._process(0.04)
	fx.queue_redraw()

	var cap: Label = Label.new()
	cap.text = label_text
	cap.position = Vector2(-56.0, 10.0)
	cap.custom_minimum_size = Vector2(112.0, 26.0)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.add_theme_font_size_override(&"font_size", 8)
	cap.add_theme_color_override(&"font_color", Color(0.96, 0.96, 0.92, 1.0))
	cap.add_theme_color_override(&"font_shadow_color", Color(0.05, 0.04, 0.03, 0.95))
	cap.add_theme_constant_override(&"shadow_offset_x", 1)
	cap.add_theme_constant_override(&"shadow_offset_y", 1)
	cap.z_index = 25
	holder.add_child(cap)


func _dir_vec(d: String) -> Vector2:
	match d:
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
		"up":
			return Vector2.UP
		_:
			return Vector2.DOWN


func _capture_stage(stage: Node2D, filename: String) -> void:
	await process_frame
	await process_frame
	await process_frame
	var img: Image = root.get_texture().get_image()
	if img != null:
		if img.get_width() < 960:
			img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
		var out_path: String = "%s/%s" % [OUT_DIR, filename]
		img.save_png(out_path)
	stage.queue_free()
	await process_frame


func _render_panel_1_forge_repair() -> void:
	var st: Node2D = _make_stage(
		"PANEL 1: FORGE HAMMER (PakBesi / PandaiBesiKota) & MALLET (PekerjaBawah2)",
		Color(0.24, 0.21, 0.19, 1.0),
		Color(0.27, 0.24, 0.21, 1.0)
	)
	# Baris atas: Pandai besi memukul landasan (left, down, right) + ancang-ancang (f4)
	_spawn_showcase_actor(st, Vector2(72.0, 106.0), "smith_heavy_v7", "PakBesi (left)\nHantam f8 + Bara", &"forge_hammer", "left", true, false, "chop", 8, true, 2)
	_spawn_showcase_actor(st, Vector2(184.0, 106.0), "city_smith_v7", "PandaiBesiKota (down)\nHantam f8 + Landasan", &"forge_hammer", "down", true, false, "chop", 8, true, 2)
	_spawn_showcase_actor(st, Vector2(296.0, 106.0), "smith_heavy_v7", "PakBesi (right)\nAncang f4", &"forge_hammer", "right", true, false, "chop", 4, false, 2)
	_spawn_showcase_actor(st, Vector2(408.0, 106.0), "smith_heavy_v7", "PakBesi (up)\nHantam f8", &"forge_hammer", "up", true, false, "chop", 8, true, 2)
	# Baris bawah: Palu tukang kayu (repair) 4 arah
	_spawn_showcase_actor(st, Vector2(72.0, 212.0), "village_folk_m_v7", "PekerjaBawah2 (left)\nPalu Repair f8", &"mallet", "left", true, false, "chop", 8, true, 2)
	_spawn_showcase_actor(st, Vector2(184.0, 212.0), "village_folk_m_v7", "Tukang (down)\nPalu Repair f8", &"mallet", "down", true, false, "chop", 8, true, 2)
	_spawn_showcase_actor(st, Vector2(296.0, 212.0), "village_folk_m_v7", "Tukang (right)\nPalu Repair f8", &"mallet", "right", true, false, "chop", 8, true, 2)
	_spawn_showcase_actor(st, Vector2(408.0, 212.0), "smith_heavy_v7", "PandaiBesi Jalan\n(Tanpa Landasan)", &"forge_hammer", "right", false, true, "walk", 2, false, 1)
	await _capture_stage(st, "s2_panel1_forge_repair.png")


func _render_panel_2_sweep_fish() -> void:
	var st: Node2D = _make_stage(
		"PANEL 2: BROOM (Sekar / PenyapuPasar) & FISHING ROD (PakGun)",
		Color(0.26, 0.34, 0.22, 1.0),
		Color(0.29, 0.37, 0.25, 1.0)
	)
	# Baris atas: Menyapu 4 arah
	_spawn_showcase_actor(st, Vector2(72.0, 102.0), "village_folk_f_v7", "Sekar (down)\nSapu + Debu", &"broom", "down", true, false, "idle", 0, false, 8)
	_spawn_showcase_actor(st, Vector2(184.0, 102.0), "village_folk_f_v7", "PenyapuPasar (left)\nSapu Kiri", &"broom", "left", true, false, "idle", 0, false, 10)
	_spawn_showcase_actor(st, Vector2(296.0, 102.0), "village_folk_m_v7", "Penyapu (right)\nSapu Kanan", &"broom", "right", true, false, "idle", 0, false, 12)
	_spawn_showcase_actor(st, Vector2(408.0, 102.0), "village_folk_f_v7", "Sekar (up)\nSapu Belakang", &"broom", "up", true, false, "idle", 0, false, 8)
	# Baris bawah: Memancing 4 arah dengan air di bawah pelampung
	_spawn_showcase_actor(st, Vector2(72.0, 200.0), "village_folk_m_v7", "PakGun (down)\nJoran + Pelampung", &"fishing_rod", "down", true, false, "idle", 0, false, 12, Rect2(32.0, 212.0, 82.0, 32.0))
	_spawn_showcase_actor(st, Vector2(198.0, 210.0), "village_folk_m_v7", "PakGun (left)\nMemancing Kiri", &"fishing_rod", "left", true, false, "idle", 0, false, 14, Rect2(142.0, 198.0, 44.0, 32.0))
	_spawn_showcase_actor(st, Vector2(304.0, 210.0), "village_folk_m_v7", "PakGun (right)\nMemancing Kanan", &"fishing_rod", "right", true, false, "idle", 0, false, 16, Rect2(316.0, 198.0, 48.0, 32.0))
	_spawn_showcase_actor(st, Vector2(416.0, 226.0), "village_folk_m_v7", "PakGun (up)\nMemancing Utara", &"fishing_rod", "up", true, false, "idle", 0, false, 10, Rect2(376.0, 162.0, 84.0, 30.0))
	await _capture_stage(st, "s2_panel2_sweep_fish.png")


func _render_panel_3_craft_and_farm_v2() -> void:
	var st: Node2D = _make_stage(
		"PANEL 3: MORTAR, LADLE, BRUSH + RE-CHECK HOE/WATER/AXE (0.80x 2D SKIN)",
		Color(0.28, 0.25, 0.20, 1.0),
		Color(0.31, 0.28, 0.23, 1.0)
	)
	# Baris atas: Peramu Herbal (lesung+alu), Memasak (sendok+uap), Sikat Kuda
	_spawn_showcase_actor(st, Vector2(72.0, 104.0), "healer_sage_v7", "GuruLestari (down)\nLesung + Uap Herbal", &"mortar_pestle", "down", true, false, "idle", 0, false, 10)
	_spawn_showcase_actor(st, Vector2(184.0, 104.0), "healer_sage_v7", "PerawatKota (right)\nTumbuk Herbal", &"mortar_pestle", "right", true, false, "idle", 0, false, 12)
	_spawn_showcase_actor(st, Vector2(296.0, 104.0), "village_folk_f_v7", "BuWulan (down)\nSendok Masak + Uap", &"ladle", "down", true, false, "idle", 0, false, 14)
	_spawn_showcase_actor(st, Vector2(408.0, 104.0), "village_folk_m_v7", "KusirGerbang (left)\nSikat Kuda + Debu", &"brush", "left", true, false, "idle", 0, false, 10)
	# Baris bawah: Re-check skala 0.80x untuk PakDarto (hoe), BuLastri (watering_can), PakTarma (axe)
	_spawn_showcase_actor(st, Vector2(78.0, 212.0), "farmer_v7", "PakDarto 0.80x\nCangkul (left f8)", &"hoe", "left", true, false, "chop", 8, true, 2)
	_spawn_showcase_actor(st, Vector2(188.0, 212.0), "village_folk_f_v7", "BuLastri 0.80x\nGembor (right)", &"watering_can", "right", true, false, "chop", 9, false, 10)
	_spawn_showcase_actor(st, Vector2(298.0, 212.0), "village_folk_m_v7", "PakTarma 0.80x\nKapak (right f8)", &"axe", "right", true, false, "chop", 8, true, 2)
	_spawn_showcase_actor(st, Vector2(408.0, 212.0), "village_folk_m_v7", "PakTarma 0.80x\nAncang Kapak (f4)", &"axe", "right", true, false, "chop", 4, false, 1)
	await _capture_stage(st, "s2_panel3_craft.png")


func _render_panel_4_carry_and_study() -> void:
	var st: Node2D = _make_stage(
		"PANEL 4: CRATE CARRY (4 ARAH) + BOOK & QUILL SCROLL (AKADEMI / ARSIP)",
		Color(0.24, 0.24, 0.28, 1.0),
		Color(0.27, 0.27, 0.31, 1.0)
	)
	# Baris atas: Pengangkut peti (crate) dalam 4 arah (termasuk sambil berjalan)
	_spawn_showcase_actor(st, Vector2(72.0, 104.0), "village_folk_m_v7", "PakKarta (down)\nPeti Berdiri", &"crate", "down", true, false, "idle", 0, false, 6)
	_spawn_showcase_actor(st, Vector2(184.0, 104.0), "village_folk_m_v7", "PakKarta (right)\nAngkut Jalan", &"crate", "right", true, true, "walk", 3, false, 8)
	_spawn_showcase_actor(st, Vector2(296.0, 104.0), "village_folk_m_v7", "Pekerja (left)\nAngkut Jalan", &"crate", "left", true, true, "walk", 5, false, 8)
	_spawn_showcase_actor(st, Vector2(408.0, 104.0), "village_folk_m_v7", "PakKarta (up)\nPeti Belakang", &"crate", "up", true, true, "walk", 2, false, 6)
	# Baris bawah: Buku & Gulungan Pena (MuridAkademi & Arsiparis)
	_spawn_showcase_actor(st, Vector2(72.0, 212.0), "acad_student_m_v7", "MuridAkademi (down)\nKitab Terbuka", &"book", "down", true, false, "idle", 0, false, 12)
	_spawn_showcase_actor(st, Vector2(184.0, 212.0), "acad_student_m_v7", "Murid (right)\nMembaca Samping", &"book", "right", true, false, "idle", 0, false, 14)
	_spawn_showcase_actor(st, Vector2(296.0, 212.0), "healer_sage_v7", "Arsiparis (down)\nPerkamen + Pena", &"quill_scroll", "down", true, false, "idle", 0, false, 12)
	_spawn_showcase_actor(st, Vector2(408.0, 212.0), "acad_student_m_v7", "Murid13 (left)\nMenulis Samping", &"quill_scroll", "left", true, false, "idle", 0, false, 16)
	await _capture_stage(st, "s2_panel4_carry_study.png")

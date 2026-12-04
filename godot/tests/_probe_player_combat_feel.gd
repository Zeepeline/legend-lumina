extends SceneTree
## Probe visual OpenGL (4 panel 480x270 -> 960x540 nearest) untuk Self-Review Gate Siklus 4:
## Panel 1: Dodge Roll Afterimage (normal biru-es & Mist Stalker kabut perak) ke kanan & diagonal
## Panel 2: Hit-Flash merah-putih + percikan kejut + I-frame blink + DamageNumber anti-tumpuk 6 gaya
## Panel 3: Botol Cahaya Heal (pilar zamrud-emas + tanda '+') & Naik Level (pilar emas + cincin rune + LV.2!)
## Panel 4: Aura Status tubuh Arka (burn, poison, freeze — tanpa tutup wajah) & Momen Gugur (butiran jiwa emas)

const PIXEL_KIT_RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const OUT_DIR: String = "/Users/herlambang/.gemini/antigravity/brain/9e32426a-e30e-4618-9b3f-de87b5a11574/scratch"


func _init() -> void:
	call_deferred(&"_run")


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	await _render_panel_1_roll_afterimages()
	await _render_panel_2_hurt_and_damage_numbers()
	await _render_panel_3_heal_and_level_up()
	await _render_panel_4_status_and_defeat()
	print_rich("[color=green]SELESAI: 4 panel self-review Player Combat Feel tersimpan di %s[/color]" % OUT_DIR)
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
	bg.z_index = -30
	stage.add_child(bg)

	for gx: int in range(0, 480, 32):
		for gy: int in range(24, 270, 32):
			if ((gx / 32) + (gy / 32)) % 2 == 0:
				var sq: ColorRect = ColorRect.new()
				sq.color = tile_col
				sq.position = Vector2(float(gx), float(gy))
				sq.size = Vector2(32.0, 32.0)
				sq.z_index = -29
				stage.add_child(sq)

	var header: ColorRect = ColorRect.new()
	header.color = Color(0.08, 0.07, 0.06, 0.92)
	header.position = Vector2.ZERO
	header.size = Vector2(480.0, 22.0)
	header.z_index = 60
	stage.add_child(header)

	var lbl: Label = Label.new()
	lbl.text = title
	lbl.position = Vector2(8.0, 3.0)
	lbl.add_theme_font_size_override(&"font_size", 10)
	lbl.add_theme_color_override(&"font_color", Color(1.0, 0.95, 0.78, 1.0))
	lbl.z_index = 61
	stage.add_child(lbl)

	return stage


func _add_caption(parent: Node, pos: Vector2, text: String) -> void:
	var cap: Label = Label.new()
	cap.text = text
	cap.position = pos + Vector2(-68.0, 0.0)
	cap.custom_minimum_size = Vector2(136.0, 26.0)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.add_theme_font_size_override(&"font_size", 8)
	cap.add_theme_color_override(&"font_color", Color(0.98, 0.96, 0.90, 1.0))
	cap.add_theme_color_override(&"font_shadow_color", Color(0.05, 0.04, 0.03, 0.96))
	cap.add_theme_constant_override(&"shadow_offset_x", 1)
	cap.add_theme_constant_override(&"shadow_offset_y", 1)
	cap.z_index = 50
	parent.add_child(cap)


func _spawn_arka(stage: Node2D, pos: Vector2, face_dir: Vector2, action: String = "idle", frame_idx: int = 0, mod: Color = Color.WHITE) -> Node2D:
	var holder: Node2D = Node2D.new()
	holder.position = pos
	stage.add_child(holder)

	var sh: Polygon2D = Polygon2D.new()
	sh.color = Color(0.04, 0.04, 0.05, 0.36)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 12:
		var a: float = TAU * float(i) / 12.0
		pts.append(Vector2(cos(a) * 8.0, sin(a) * 3.5))
	sh.polygon = pts
	sh.z_index = -5
	holder.add_child(sh)

	var rig: PixelKitRig = PIXEL_KIT_RIG_SCENE.instantiate() as PixelKitRig
	rig.skin = "pengelana_v7"
	rig.position = Vector2(0.0, -28.0)
	rig.modulate = mod
	holder.add_child(rig)
	rig.face_vec(face_dir)
	rig.hold_frame(action, frame_idx)
	return holder


func _capture_stage(stage: Node2D, filename: String) -> void:
	await process_frame
	await process_frame
	await process_frame
	var img: Image = root.get_texture().get_image()
	if img != null:
		if img.get_width() < 960:
			img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
		img.save_png("%s/%s" % [OUT_DIR, filename])
	stage.queue_free()
	await process_frame


func _render_panel_1_roll_afterimages() -> void:
	var st: Node2D = _make_stage(
		"PANEL 1: DODGE ROLL AFTERIMAGE (STANDAR BIRU-ES & MIST STALKER PERAK)",
		Color(0.20, 0.28, 0.20, 1.0),
		Color(0.23, 0.31, 0.23, 1.0)
	)
	# Atas kiri: Roll standar ke kanan (3 bayangan berjejer di belakang Arka)
	var dir_r: Vector2 = Vector2.RIGHT
	for k: int in 3:
		var gx: float = 96.0 + float(k) * 20.0
		var af: PlayerFeedbackFx = PlayerFeedbackFx.spawn_roll_afterimage(st, Vector2(gx, 110.0), dir_r, k, false)
		af.set_process(false)
		af.step_for_preview(0.14 - float(k) * 0.05)
	_spawn_arka(st, Vector2(158.0, 110.0), dir_r, "run", 3, Color(0.88, 0.96, 1.08, 0.80))
	var dust1: PlayerFeedbackFx = PlayerFeedbackFx.spawn_roll_land_dust(st, Vector2(158.0, 110.0), dir_r)
	dust1.set_process(false)
	dust1.step_for_preview(0.08)
	_add_caption(st, Vector2(128.0, 128.0), "Guling Standar (Kanan)\n3 Siluet + Garis Angin")

	# Atas kanan: Mist Stalker diagonal kanan-atas
	var dir_d: Vector2 = Vector2(1.0, -0.55).normalized()
	for k: int in 3:
		var gp: Vector2 = Vector2(304.0, 124.0) + dir_d * (float(k) * 22.0)
		var af2: PlayerFeedbackFx = PlayerFeedbackFx.spawn_roll_afterimage(st, gp, dir_d, k, true)
		af2.set_process(false)
		af2.step_for_preview(0.13 - float(k) * 0.045)
	_spawn_arka(st, Vector2(304.0, 124.0) + dir_d * 68.0, dir_d, "run", 2, Color(0.92, 0.96, 1.08, 0.80))
	_add_caption(st, Vector2(342.0, 134.0), "Mist Stalker (Diagonal)\nBayangan Kabut Perak")

	# Bawah: Roll ke kiri (uji simetri arah sebaliknya)
	var dir_l: Vector2 = Vector2.LEFT
	for k: int in 3:
		var gx2: float = 286.0 - float(k) * 20.0
		var af3: PlayerFeedbackFx = PlayerFeedbackFx.spawn_roll_afterimage(st, Vector2(gx2, 214.0), dir_l, k, false)
		af3.set_process(false)
		af3.step_for_preview(0.14 - float(k) * 0.05)
	_spawn_arka(st, Vector2(224.0, 214.0), dir_l, "run", 3, Color(0.88, 0.96, 1.08, 0.80))
	_add_caption(st, Vector2(256.0, 232.0), "Guling Standar (Kiri)\nGaris Kecepatan Terbalik Mulus")

	await _capture_stage(st, "s4_panel1_roll.png")


func _render_panel_2_hurt_and_damage_numbers() -> void:
	var st: Node2D = _make_stage(
		"PANEL 2: HIT-FLASH MERAH-PUTIH, I-FRAME BLINK & DAMAGE NUMBER ANTI-TUMPUK",
		Color(0.22, 0.19, 0.20, 1.0),
		Color(0.25, 0.22, 0.23, 1.0)
	)
	DamageNumber.clear_recent_slots()

	# 1) Kiri: Momen kena pukul — kilat merah-putih + burst dampak + angka -12 merah
	_spawn_arka(st, Vector2(88.0, 172.0), Vector2.RIGHT, "idle", 0, Color(2.2, 0.72, 0.72, 0.96))
	var hb: PlayerFeedbackFx = PlayerFeedbackFx.spawn_hurt_burst(st, Vector2(88.0, 162.0), Vector2.LEFT)
	hb.set_process(false)
	hb.step_for_preview(0.06)
	var dn_hit: DamageNumber = DamageNumber.spawn_styled(st, Vector2(88.0, 162.0), "-12", &"player_hit")
	dn_hit.set_process(false)
	_add_caption(st, Vector2(88.0, 192.0), "Hit-Flash Merah-Putih\n+ Percikan & '-12'")

	# 2) Tengah: I-frame blink redup (0.48 alpha)
	_spawn_arka(st, Vector2(210.0, 172.0), Vector2.RIGHT, "idle", 0, Color(1.0, 1.0, 1.0, 0.48))
	_add_caption(st, Vector2(210.0, 192.0), "I-Frame Blink (0.48 alpha)\nJendela Kebal Terbaca")

	# 3) Kanan: 4 angka serentak di titik yang SAMA (kombo + Crit emas + +3 MP + +45 HP) — cek anti-tumpuk!
	_spawn_arka(st, Vector2(362.0, 176.0), Vector2.DOWN, "idle", 0, Color.WHITE)
	DamageNumber.clear_recent_slots()
	DamageNumber.spawn_styled(st, Vector2(362.0, 164.0), "16", &"normal")
	DamageNumber.spawn_styled(st, Vector2(362.0, 164.0), "38!", &"crit")
	DamageNumber.spawn_styled(st, Vector2(362.0, 164.0), "+3 MP", &"mp")
	DamageNumber.spawn_styled(st, Vector2(362.0, 164.0), "+45 HP", &"heal")
	_add_caption(st, Vector2(362.0, 196.0), "Anti-Tumpuk Serentak\nNormal + Crit + MP + HP")

	await _capture_stage(st, "s4_panel2_hurt_dmg.png")


func _render_panel_3_heal_and_level_up() -> void:
	var st: Node2D = _make_stage(
		"PANEL 3: BOTOL CAHAYA HEAL (ZAMRUD-EMAS) & NAIK LEVEL (PILAR RUNE EMAS)",
		Color(0.16, 0.20, 0.22, 1.0),
		Color(0.19, 0.23, 0.25, 1.0)
	)
	DamageNumber.clear_recent_slots()

	# Kiri: Minum Botol Cahaya
	var arka_h: Node2D = _spawn_arka(st, Vector2(138.0, 182.0), Vector2.DOWN, "idle", 0, Color.WHITE)
	var heal_fx: PlayerFeedbackFx = PlayerFeedbackFx.spawn_flask_heal(st, arka_h)
	heal_fx.set_process(false)
	heal_fx.step_for_preview(0.24)
	DamageNumber.spawn_styled(st, Vector2(138.0, 166.0), "+45 HP", &"heal")
	_add_caption(st, Vector2(138.0, 202.0), "Botol Cahaya Heal\nPilar Zamrud + '+' Naik")

	# Kanan: Naik Level (LV.2!)
	var arka_l: Node2D = _spawn_arka(st, Vector2(338.0, 182.0), Vector2.DOWN, "idle", 0, Color.WHITE)
	var lvl_fx: PlayerFeedbackFx = PlayerFeedbackFx.spawn_level_up(st, arka_l)
	lvl_fx.set_process(false)
	lvl_fx.step_for_preview(0.32)
	DamageNumber.spawn_styled(st, Vector2(338.0, 152.0), "LV.2!", &"level_up")
	_add_caption(st, Vector2(338.0, 202.0), "Naik Level (LV.2!)\nPilar Emas + Rune 1-px")

	await _capture_stage(st, "s4_panel3_heal_lvl.png")


func _render_panel_4_status_and_defeat() -> void:
	var st: Node2D = _make_stage(
		"PANEL 4: AURA STATUS TUBUH ARKA (BURN/POISON/FREEZE) & MOMEN GUGUR",
		Color(0.15, 0.16, 0.21, 1.0),
		Color(0.18, 0.19, 0.25, 1.0)
	)
	# 1) Terbakar (burn)
	var a1: Node2D = _spawn_arka(st, Vector2(74.0, 178.0), Vector2.DOWN, "idle", 0, Color(1.12, 0.88, 0.78, 1.0))
	var fx1: PlayerFeedbackFx = PlayerFeedbackFx.create_status_aura()
	a1.add_child(fx1)
	fx1.sync_statuses({&"burn": 4.0})
	fx1.set_process(false)
	fx1.step_for_preview(0.45)
	_add_caption(st, Vector2(74.0, 198.0), "Status Terbakar\nLidah Bara di Sisi")

	# 2) Diracuni (poison)
	var a2: Node2D = _spawn_arka(st, Vector2(186.0, 178.0), Vector2.DOWN, "idle", 0, Color(0.84, 1.12, 0.84, 1.0))
	var fx2: PlayerFeedbackFx = PlayerFeedbackFx.create_status_aura()
	a2.add_child(fx2)
	fx2.sync_statuses({&"poison": 4.0})
	fx2.set_process(false)
	fx2.step_for_preview(0.55)
	_add_caption(st, Vector2(186.0, 198.0), "Status Racun\nGelembung Hijau Sisi")

	# 3) Membeku (freeze)
	var a3: Node2D = _spawn_arka(st, Vector2(298.0, 178.0), Vector2.DOWN, "idle", 0, Color(0.78, 0.96, 1.18, 1.0))
	var fx3: PlayerFeedbackFx = PlayerFeedbackFx.create_status_aura()
	a3.add_child(fx3)
	fx3.sync_statuses({&"freeze": 4.0})
	fx3.set_process(false)
	fx3.step_for_preview(0.65)
	_add_caption(st, Vector2(298.0, 198.0), "Status Beku\nKristal Es & Embun Kaki")

	# 4) Gugur (Defeat Soul wisps)
	_spawn_arka(st, Vector2(408.0, 178.0), Vector2.DOWN, "idle", 0, Color(0.85, 0.84, 0.90, 0.78))
	var fx4: PlayerFeedbackFx = PlayerFeedbackFx.spawn_defeat_soul(st, Vector2(408.0, 174.0))
	fx4.set_process(false)
	fx4.step_for_preview(0.52)
	_add_caption(st, Vector2(408.0, 198.0), "Momen Gugur\nButiran Jiwa -> Jejak Cahaya")

	await _capture_stage(st, "s4_panel4_status_defeat.png")

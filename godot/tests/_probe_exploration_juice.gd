extends SceneTree
## Probe visual OpenGL (4 panel 480x270 -> 960x540 nearest) untuk Self-Review Gate Siklus 3:
## Panel 1: FishingSpot aktif (joran, senar 1-px, meteran kayu, telegraf '!') + Arwana Lumina & Botol melompat
## Panel 2: ChestProp tertutup berkilau vs terbuka (pilar cahaya emas + ikon pedang kristal / ramuan / koin)
## Panel 3: MiningNode 3 tahap retakan progresif (utuh -> retak halus -> retak dalam berkilau -> hancur + bongkahan)
## Panel 4: LightShrine (diam vs berkah doa pilar emas-cyan) & LightTrace (cincin rune piksel 1-px tajam)

const PIXEL_KIT_RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const CHEST_SCENE: PackedScene = preload("res://systems/world/chest.tscn")
const FISHING_SCENE: PackedScene = preload("res://systems/world/fishing_spot.tscn")
const OUT_DIR: String = "/Users/herlambang/.gemini/antigravity/brain/9e32426a-e30e-4618-9b3f-de87b5a11574/scratch"


func _init() -> void:
	call_deferred(&"_run")


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	await _render_panel_1_fishing()
	await _render_panel_2_chest()
	await _render_panel_3_mining()
	await _render_panel_4_shrine_and_trace()
	print_rich("[color=green]SELESAI: 4 panel self-review Exploration Juice tersimpan di %s[/color]" % OUT_DIR)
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
	cap.position = pos + Vector2(-60.0, 0.0)
	cap.custom_minimum_size = Vector2(120.0, 26.0)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.add_theme_font_size_override(&"font_size", 8)
	cap.add_theme_color_override(&"font_color", Color(0.98, 0.96, 0.90, 1.0))
	cap.add_theme_color_override(&"font_shadow_color", Color(0.05, 0.04, 0.03, 0.96))
	cap.add_theme_constant_override(&"shadow_offset_x", 1)
	cap.add_theme_constant_override(&"shadow_offset_y", 1)
	cap.z_index = 50
	parent.add_child(cap)


func _spawn_arka(stage: Node2D, pos: Vector2, face_dir: Vector2) -> Node2D:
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
	holder.add_child(rig)
	rig.face_vec(face_dir)
	rig.hold_frame("idle", 0)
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


func _render_panel_1_fishing() -> void:
	var st: Node2D = _make_stage(
		"PANEL 1: FISHING SPOT — JORAN, SENAR 1-PX, METERAN KAYU '!' & ARWANA MELOMPAT",
		Color(0.24, 0.36, 0.22, 1.0),
		Color(0.27, 0.39, 0.25, 1.0)
	)
	# Kolam air danau di kanan tiap adegan
	var w1: ColorRect = ColorRect.new()
	w1.color = Color(0.18, 0.48, 0.68, 1.0)
	w1.position = Vector2(106.0, 56.0)
	w1.size = Vector2(96.0, 86.0)
	w1.z_index = -15
	st.add_child(w1)

	var w2: ColorRect = ColorRect.new()
	w2.color = Color(0.18, 0.48, 0.68, 1.0)
	w2.position = Vector2(328.0, 56.0)
	w2.size = Vector2(116.0, 86.0)
	w2.z_index = -15
	st.add_child(w2)

	var w3: ColorRect = ColorRect.new()
	w3.color = Color(0.18, 0.48, 0.68, 1.0)
	w3.position = Vector2(62.0, 168.0)
	w3.size = Vector2(140.0, 42.0)
	w3.z_index = -15
	st.add_child(w3)

	var w4: ColorRect = ColorRect.new()
	w4.color = Color(0.18, 0.48, 0.68, 1.0)
	w4.position = Vector2(328.0, 174.0)
	w4.size = Vector2(116.0, 62.0)
	w4.z_index = -15
	st.add_child(w4)

	# 1) Kiri atas: Arka memancing ke kanan (jarak 34 px <= 46 px) — jarum tepat di zona emas ('!' aktif)
	var arka1: Node2D = _spawn_arka(st, Vector2(96.0, 110.0), Vector2.RIGHT)
	var spot1: FishingSpot = FISHING_SCENE.instantiate() as FishingSpot
	spot1.position = Vector2(130.0, 110.0)
	st.add_child(spot1)
	spot1.start_cast(arka1)
	spot1._sweet_center = 0.52
	spot1._bar_t = 0.52
	spot1._bar_speed = 0.0
	spot1.queue_redraw()
	_add_caption(st, Vector2(126.0, 144.0), "Memancing Aktif (Zona Emas)\nJoran + Senar + '!'")

	# 2) Kanan atas: Arwana Lumina legendaris + Botol Pesan melompat dari air ke Arka!
	var arka2: Node2D = _spawn_arka(st, Vector2(308.0, 110.0), Vector2.RIGHT)
	var spot2: FishingSpot = FISHING_SCENE.instantiate() as FishingSpot
	spot2.position = Vector2(376.0, 110.0)
	st.add_child(spot2)
	var catch_leg: ExplorationJuiceFx = ExplorationJuiceFx.spawn_fishing_catch_arc(
		st, spot2.position, arka2.position, Color(1.0, 0.92, 0.42), true, &"bottle"
	)
	catch_leg.set_process(false)
	catch_leg.step_for_preview(0.38)
	_add_caption(st, Vector2(352.0, 144.0), "Arwana Lumina (Legendaris)\n+ Botol Pesan Melompat")

	# 3) Kiri bawah: Arka memancing ke utara (jarak 40 px <= 46 px — pelampung di air terbuka utara kepala)
	var arka3: Node2D = _spawn_arka(st, Vector2(124.0, 234.0), Vector2.UP)
	var spot3: FishingSpot = FISHING_SCENE.instantiate() as FishingSpot
	spot3.position = Vector2(130.0, 194.0)
	st.add_child(spot3)
	spot3.start_cast(arka3)
	spot3._sweet_center = 0.50
	spot3._bar_t = 0.25
	spot3._bar_speed = 0.0
	spot3.queue_redraw()
	_add_caption(st, Vector2(130.0, 240.0), "Memancing ke Utara\nJoran dari Bahu Kanan")

	# 4) Kanan bawah: Gurame Danau (biru regional) + Koin Kuno melompat!
	var arka4: Node2D = _spawn_arka(st, Vector2(308.0, 212.0), Vector2.RIGHT)
	var spot4: FishingSpot = FISHING_SCENE.instantiate() as FishingSpot
	spot4.position = Vector2(376.0, 212.0)
	st.add_child(spot4)
	var catch_reg: ExplorationJuiceFx = ExplorationJuiceFx.spawn_fishing_catch_arc(
		st, spot4.position, arka4.position, Color(0.58, 0.88, 1.0), false, &"ancient_coin"
	)
	catch_reg.set_process(false)
	catch_reg.step_for_preview(0.36)
	_add_caption(st, Vector2(352.0, 238.0), "Gurame Danau + Koin Kuno\nParabola + Cipratan Piksel")

	await _capture_stage(st, "s3_panel1_fishing.png")


func _render_panel_2_chest() -> void:
	var st: Node2D = _make_stage(
		"PANEL 2: CHEST PROP — PILAR CAHAYA EMAS & IKON HADIAH NYATA",
		Color(0.22, 0.19, 0.17, 1.0),
		Color(0.25, 0.22, 0.20, 1.0)
	)
	var gs: GameStateStore = GameStateStore.ref
	# 1) Peti tertutup berkilau
	var c1: ChestProp = CHEST_SCENE.instantiate() as ChestProp
	c1.chest_id = &"preview_closed_chest"
	if gs != null:
		gs.set_flag(c1.chest_id, false)
	c1.position = Vector2(72.0, 174.0)
	st.add_child(c1)
	_add_caption(st, Vector2(72.0, 192.0), "Peti Tertutup\n(Shimmer Emas)")

	# 2) Peti terbuka — Pedang Kristal
	var c2: ChestProp = CHEST_SCENE.instantiate() as ChestProp
	c2.chest_id = &"preview_open_sword"
	c2.reward_item_id = &"crystal_sword"
	c2.reward_gold = 0
	if gs != null:
		gs.set_flag(c2.chest_id, true)
	c2.position = Vector2(186.0, 174.0)
	st.add_child(c2)
	var fx2: ExplorationJuiceFx = ExplorationJuiceFx.spawn_chest_reveal(st, c2.position + Vector2(0.0, -14.0), &"crystal_sword", 0)
	fx2.set_process(false)
	fx2.step_for_preview(0.34)
	_add_caption(st, Vector2(186.0, 192.0), "Hadiah Senjata\nPedang Kristal + Pilar")

	# 3) Peti terbuka — Ramuan + Lencana Koin
	var c3: ChestProp = CHEST_SCENE.instantiate() as ChestProp
	c3.chest_id = &"preview_open_potion"
	c3.reward_item_id = &"hi_potion"
	c3.reward_gold = 50
	if gs != null:
		gs.set_flag(c3.chest_id, true)
	c3.position = Vector2(300.0, 174.0)
	st.add_child(c3)
	var fx3: ExplorationJuiceFx = ExplorationJuiceFx.spawn_chest_reveal(st, c3.position + Vector2(0.0, -14.0), &"hi_potion", 50)
	fx3.set_process(false)
	fx3.step_for_preview(0.34)
	_add_caption(st, Vector2(300.0, 192.0), "Hadiah Item + Emas\nRamuan Besar + Koin")

	# 4) Peti terbuka — Emas Saja
	var c4: ChestProp = CHEST_SCENE.instantiate() as ChestProp
	c4.chest_id = &"preview_open_gold"
	c4.reward_item_id = &""
	c4.reward_gold = 120
	if gs != null:
		gs.set_flag(c4.chest_id, true)
	c4.position = Vector2(412.0, 174.0)
	st.add_child(c4)
	var fx4: ExplorationJuiceFx = ExplorationJuiceFx.spawn_chest_reveal(st, c4.position + Vector2(0.0, -14.0), &"", 120)
	fx4.set_process(false)
	fx4.step_for_preview(0.34)
	_add_caption(st, Vector2(412.0, 192.0), "Hadiah Emas\nIkon Koin + Kilau")

	await _capture_stage(st, "s3_panel2_chest.png")
	if gs != null:
		gs.set_flag(&"preview_closed_chest", false)
		gs.set_flag(&"preview_open_sword", false)
		gs.set_flag(&"preview_open_potion", false)
		gs.set_flag(&"preview_open_gold", false)


func _render_panel_3_mining() -> void:
	var st: Node2D = _make_stage(
		"PANEL 3: MINING NODE — RETAKAN PROGRESIF (3 -> 2 -> 1) & BONGKAHAN MELOMPAT",
		Color(0.20, 0.20, 0.23, 1.0),
		Color(0.23, 0.23, 0.26, 1.0)
	)
	var xs: Array[float] = [68.0, 178.0, 288.0, 398.0]
	var labels_ore: Array[String] = ["Bijih Utuh\n(3/3 Hit)", "Retak Halus\n(2/3 Hit)", "Retak Berkilau\n(1/3 Hit)", "Hancur + Ore\nMelompat"]
	var labels_cry: Array[String] = ["Kristal Utuh\n(3/3 Hit)", "Retak Halus\n(2/3 Hit)", "Retak Berkilau\n(1/3 Hit)", "Hancur + Shard\nMelompat"]

	# Baris atas: Bijih Besi (ore)
	for i: int in 4:
		var m: MiningNode = MiningNode.new()
		m.configure("p_ore_%d" % i, "ore", "rock")
		m.max_hits = 3
		m.position = Vector2(xs[i], 106.0)
		st.add_child(m)
		if i == 1:
			m._hits_left = 2
			m._crack_overlay.queue_redraw()
		elif i == 2:
			m._hits_left = 1
			m._crack_overlay.queue_redraw()
		elif i == 3:
			m._hits_left = 0
			m._depleted = true
			m._accent_sprite.visible = false
			m._sprite.modulate = Color(0.62, 0.62, 0.66, 0.90)
			var burst: ExplorationJuiceFx = ExplorationJuiceFx.spawn_mining_burst(st, m.position, "ore", true, m.position + Vector2(28.0, 4.0))
			burst.set_process(false)
			burst.step_for_preview(0.22)
		_add_caption(st, Vector2(xs[i], 118.0), labels_ore[i])

	# Baris bawah: Kristal Gua (crystal)
	for i: int in 4:
		var mc: MiningNode = MiningNode.new()
		mc.configure("p_cry_%d" % i, "crystal", "rock")
		mc.max_hits = 3
		mc.position = Vector2(xs[i], 210.0)
		st.add_child(mc)
		if i == 1:
			mc._hits_left = 2
			mc._crack_overlay.queue_redraw()
		elif i == 2:
			mc._hits_left = 1
			mc._crack_overlay.queue_redraw()
		elif i == 3:
			mc._hits_left = 0
			mc._depleted = true
			mc._accent_sprite.visible = false
			mc._sprite.modulate = Color(0.62, 0.62, 0.66, 0.90)
			var burst_c: ExplorationJuiceFx = ExplorationJuiceFx.spawn_mining_burst(st, mc.position, "crystal", true, mc.position + Vector2(28.0, 4.0))
			burst_c.set_process(false)
			burst_c.step_for_preview(0.22)
		_add_caption(st, Vector2(xs[i], 222.0), labels_cry[i])

	await _capture_stage(st, "s3_panel3_mining.png")


func _render_panel_4_shrine_and_trace() -> void:
	var st: Node2D = _make_stage(
		"PANEL 4: LIGHT SHRINE (CINCIN RUNE + PILAR BERKAH) & LIGHT TRACE (1-PX TAJAM)",
		Color(0.12, 0.14, 0.20, 1.0),
		Color(0.15, 0.17, 0.24, 1.0)
	)
	# 1) Altar diam (cincin rune piksel 1-px + butiran naik)
	var sh1: LightShrine = LightShrine.new()
	sh1.configure(&"p_shrine_idle")
	sh1.position = Vector2(76.0, 184.0)
	st.add_child(sh1)
	sh1._time = 1.4
	sh1.queue_redraw()
	_add_caption(st, Vector2(76.0, 204.0), "Altar Cahaya (Diam)\nCincin Rune 1-px")

	# 2) Altar menerima berkah doa (pilar emas-cyan + cincin mengembang + bintang puncak)
	var sh2: LightShrine = LightShrine.new()
	sh2.configure(&"p_shrine_bless")
	sh2.position = Vector2(194.0, 184.0)
	st.add_child(sh2)
	sh2._time = 0.8
	sh2.queue_redraw()
	var bless: ExplorationJuiceFx = ExplorationJuiceFx.spawn_shrine_blessing(st, sh2.position)
	bless.set_process(false)
	bless.step_for_preview(0.36)
	_add_caption(st, Vector2(194.0, 204.0), "Berkah Doa Altar\nPilar Emas-Cyan + Rune")

	# 3) Jejak Cahaya (LightTrace) — 100% piksel tajam tanpa draw_circle/draw_arc halus
	var tr1: LightTrace = LightTrace.new()
	tr1.position = Vector2(312.0, 184.0)
	st.add_child(tr1)
	tr1._time = 1.1
	tr1.queue_redraw()
	_add_caption(st, Vector2(312.0, 204.0), "Jejak Cahaya (Diam)\nElips Piksel 1-px Tajam")

	# 4) Jejak Cahaya saat emas dipulihkan
	var tr_fx: ExplorationJuiceFx = ExplorationJuiceFx.spawn_chest_reveal(st, Vector2(414.0, 176.0), &"coin", 85)
	tr_fx.set_process(false)
	tr_fx.step_for_preview(0.30)
	_add_caption(st, Vector2(414.0, 204.0), "Pemulihan Emas\nPilar & Koin Terpulih")

	await _capture_stage(st, "s3_panel4_shrine_trace.png")

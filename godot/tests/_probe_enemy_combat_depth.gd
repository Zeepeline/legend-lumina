extends SceneTree
## Probe visual OpenGL (4 panel 480x270 -> 960x540 nearest) untuk Self-Review Gate Siklus 5:
## Panel 1: Aggro '!' & Telegraf Musuh Biasa (Mimic/Slaver panah terjang melee 1-px + Bandit Archer garis bidik 1-px)
## Panel 2: Bos Fase 2 Enrage Burst & Aura Palet Khas (Ronin merah-putih, Morgath ungu-hijau, Kryos es cyan)
## Panel 3: Jendela Hukuman (is_punishable — uap + cincin emas putus-putus) vs BALAS! + Trailing HP Bar drain
## Panel 4: Drop Koin Emas & Ikon Item Fisik Melompat (tusk / pelt / shard) menuju Arka

const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const PIXEL_KIT_RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const MIMIC_DATA: EnemyData = preload("res://data/enemies/mimic.tres")
const SLAVER_DATA: EnemyData = preload("res://data/enemies/slaver.tres")
const ARCHER_DATA: EnemyData = preload("res://data/enemies/bandit_archer.tres")
const SAMURAI_DATA: EnemyData = preload("res://data/enemies/samurai.tres")
const WITCH_DATA: EnemyData = preload("res://data/enemies/witch.tres")
const KRYOS_DATA: EnemyData = preload("res://data/enemies/kryos.tres")
const OUT_DIR: String = "/Users/herlambang/.gemini/antigravity/brain/9e32426a-e30e-4618-9b3f-de87b5a11574/scratch"


func _init() -> void:
	call_deferred(&"_run")


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	await _render_panel_1_aggro_and_telegraphs()
	await _render_panel_2_boss_phase2()
	await _render_panel_3_punish_and_hp_trail()
	await _render_panel_4_loot_drop()
	print_rich("[color=green]SELESAI: 4 panel self-review Enemy Combat Depth tersimpan di %s[/color]" % OUT_DIR)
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


func _spawn_frozen_enemy(stage: Node2D, edata: EnemyData, pos: Vector2, dir: Vector2) -> EnemyBase:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and edata.is_boss and not String(edata.boss_flag).is_empty():
		gs.set_flag(edata.boss_flag, false)
	var en: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	en.data = edata
	en.position = pos
	stage.add_child(en)
	en.set_physics_process(false)
	if en.state_machine != null:
		en.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	en.face_toward(dir)
	en.play_anim(&"idle")
	return en


func _spawn_arka(stage: Node2D, pos: Vector2, dir: Vector2) -> Node2D:
	var holder: Node2D = Node2D.new()
	holder.position = pos
	stage.add_child(holder)
	var rig: PixelKitRig = PIXEL_KIT_RIG_SCENE.instantiate() as PixelKitRig
	rig.skin = "pengelana_v7"
	rig.position = Vector2(0.0, -28.0)
	holder.add_child(rig)
	rig.face_vec(dir)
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


func _render_panel_1_aggro_and_telegraphs() -> void:
	var st: Node2D = _make_stage(
		"PANEL 1: AGGRO '!' & TELEGRAF MUSUH BIASA (MELEE LUNGE & RANGED AIM 1-PX)",
		Color(0.20, 0.25, 0.19, 1.0),
		Color(0.23, 0.28, 0.22, 1.0)
	)
	# 1) Mimic Aggro '!'
	var e1: EnemyBase = _spawn_frozen_enemy(st, MIMIC_DATA, Vector2(72.0, 174.0), Vector2.RIGHT)
	var agg: EnemyCombatFx = EnemyCombatFx.spawn_aggro_alert(st, e1, e1.get_body_visual_height())
	agg.set_process(false)
	agg.step_for_preview(0.14)
	_add_caption(st, Vector2(72.0, 194.0), "Peti Mimic — Aggro '!'\nIsyarat Sadar Pemain")

	# 2) Bandit Melee (Slaver) — panah lantai terjang 1-px + HP bar di atas (cek bebas tumpang tindih!)
	var e2: EnemyBase = _spawn_frozen_enemy(st, SLAVER_DATA, Vector2(182.0, 174.0), Vector2.RIGHT)
	e2.hp = int(e2.max_hp * 0.7)
	e2._update_hp_bar()
	e2.set_telegraph_glow(true)
	var tele_m: EnemyCombatFx = EnemyCombatFx.spawn_enemy_telegraph(st, e2, Vector2.RIGHT, 0.50, false, false, e2.get_body_visual_height())
	tele_m.set_process(false)
	tele_m.step_for_preview(0.32)
	_add_caption(st, Vector2(196.0, 194.0), "Bandit Melee — Telegraf\nPanah Terjang + Kilat")

	# 3) Bandit Archer — garis bidik putus-putus 1-px + tanda rantai '!!'
	var e3: EnemyBase = _spawn_frozen_enemy(st, ARCHER_DATA, Vector2(326.0, 174.0), Vector2.RIGHT)
	e3.set_telegraph_glow(true)
	var tele_r: EnemyCombatFx = EnemyCombatFx.spawn_enemy_telegraph(st, e3, Vector2.RIGHT, 0.50, true, true, e3.get_body_visual_height())
	tele_r.set_process(false)
	tele_r.step_for_preview(0.38)
	_add_caption(st, Vector2(354.0, 194.0), "Bandit Pemanah — Bidik\nGaris 1-px + Chain '!!'")

	await _capture_stage(st, "s5_panel1_telegraphs.png")


func _render_panel_2_boss_phase2() -> void:
	var st: Node2D = _make_stage(
		"PANEL 2: BOS FASE 2 — GELOMBANG KEJUT ENRAGE & AURA PALET KHAS (15 FPS)",
		Color(0.14, 0.13, 0.17, 1.0),
		Color(0.17, 0.16, 0.20, 1.0)
	)
	var configs: Array[Dictionary] = [
		{"data": SAMURAI_DATA, "x": 86.0, "cap": "Ronin Fase 2\nAura Merah-Putih + Kejut"},
		{"data": WITCH_DATA, "x": 240.0, "cap": "Morgath Fase 2\nAura Ungu-Racun + Kejut"},
		{"data": KRYOS_DATA, "x": 394.0, "cap": "Kryos Fase 2\nAura Es Cyan + Kejut"},
	]
	for cfg: Dictionary in configs:
		var b: EnemyBase = _spawn_frozen_enemy(st, cfg["data"] as EnemyData, Vector2(float(cfg["x"]), 184.0), Vector2.DOWN)
		b.phase2 = true
		b._apply_visual_tint(b.base_tint())
		b._sync_combat_fx()
		if b._combat_fx != null:
			b._combat_fx.set_process(false)
			b._combat_fx.step_for_preview(0.42)
		var enrage: EnemyCombatFx = EnemyCombatFx.spawn_phase2_enrage(st, b.position, b.data.id)
		enrage.set_process(false)
		enrage.step_for_preview(0.28)
		_add_caption(st, Vector2(float(cfg["x"]), 204.0), str(cfg["cap"]))

	await _capture_stage(st, "s5_panel2_boss_phase2.png")


func _render_panel_3_punish_and_hp_trail() -> void:
	var st: Node2D = _make_stage(
		"PANEL 3: JENDELA HUKUMAN (IS_PUNISHABLE), 'BALAS!' & TRAILING HP BAR DRAIN",
		Color(0.19, 0.17, 0.18, 1.0),
		Color(0.22, 0.20, 0.21, 1.0)
	)
	DamageNumber.clear_recent_slots()

	# Kiri: Ronin terengah dalam jendela hukuman (cincin emas putus-putus + kepulan uap + bintang)
	var b1: EnemyBase = _spawn_frozen_enemy(st, SAMURAI_DATA, Vector2(126.0, 178.0), Vector2.DOWN)
	b1.set_punishable(true)
	if b1._combat_fx != null:
		b1._combat_fx.set_process(false)
		b1._combat_fx.step_for_preview(0.35)
	_add_caption(st, Vector2(126.0, 198.0), "Jendela Hukuman Terbuka\nCincin Emas + Uap Terengah")

	# Kanan: Bandit Melee kena serangan balasan 'BALAS! 32' + bar HP merah sudah turun sementara trail emas masih menyusut!
	var e2: EnemyBase = _spawn_frozen_enemy(st, SLAVER_DATA, Vector2(336.0, 178.0), Vector2.LEFT)
	e2.hp_bar_bg.visible = true
	e2.hp_bar_fill.size.x = 9.0
	if e2._hp_trail_fill != null:
		e2._hp_trail_fill.size.x = 18.0
	DamageNumber.spawn_styled(st, e2.position + Vector2(0.0, e2.hp_bar_bg.offset_top + 10.0), "BALAS! 32", &"crit")
	SlashVfx.spawn_impact(st, e2.position + Vector2(0.0, -12.0), true, Vector2.RIGHT, "sword", &"")
	_add_caption(st, Vector2(336.0, 198.0), "Hukuman 'BALAS! 32' (+25%)\n+ Bar HP Trail Putih-Emas")

	await _capture_stage(st, "s5_panel3_punish_trail.png")


func _render_panel_4_loot_drop() -> void:
	var st: Node2D = _make_stage(
		"PANEL 4: DROP KOIN EMAS & IKON ITEM FISIK MELOMPAT KE ARAH ARKA",
		Color(0.20, 0.26, 0.21, 1.0),
		Color(0.23, 0.29, 0.24, 1.0)
	)
	# Atas: Drop Tusk + 3 Koin Emas
	_spawn_arka(st, Vector2(118.0, 112.0), Vector2.RIGHT)
	var d1: EnemyCombatFx = EnemyCombatFx.spawn_enemy_loot_drop(st, Vector2(194.0, 104.0), Vector2(118.0, 112.0), 22, &"tusk")
	d1.set_process(false)
	d1.step_for_preview(0.32)
	_add_caption(st, Vector2(156.0, 128.0), "Drop Taring + 3 Koin Emas\nParabola Menuju Arka")

	# Atas kanan: Drop Pelt + 2 Koin Emas
	_spawn_arka(st, Vector2(304.0, 112.0), Vector2.RIGHT)
	var d2: EnemyCombatFx = EnemyCombatFx.spawn_enemy_loot_drop(st, Vector2(380.0, 104.0), Vector2(304.0, 112.0), 12, &"pelt")
	d2.set_process(false)
	d2.step_for_preview(0.34)
	_add_caption(st, Vector2(342.0, 128.0), "Drop Kulit + Koin Emas\nIkon Nyata 1:1")

	# Bawah: Drop Kristal Bos + 4 Koin Emas
	_spawn_arka(st, Vector2(204.0, 214.0), Vector2.RIGHT)
	var d3: EnemyCombatFx = EnemyCombatFx.spawn_enemy_loot_drop(st, Vector2(286.0, 206.0), Vector2(204.0, 214.0), 45, &"shard")
	d3.set_process(false)
	d3.step_for_preview(0.30)
	_add_caption(st, Vector2(246.0, 232.0), "Drop Kristal Bos + 4 Koin\nKilau Bintang Emas")

	await _capture_stage(st, "s5_panel4_loot_drop.png")

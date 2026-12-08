class_name SwampAtmosphereRig
extends Node2D
## Atmosfer hidup & reaktif cerita khusus Rawa Senja (`godot/maps/swamp.tscn`):
## - Lapisan bawah (`_WaterGroundOverlay`, z=-7/-6): tint air rawa keruh zaitun-zamrud
##   (perlahan jernih setelah `boss_morgath` dikalahkan), lingkaran rune altar Morgath,
##   gelembung lumpur kolam, & 6 katak rawa melompat di tepi kolam.
## - Lapisan atas (`self`, z=9): 8 pita kabut rawa melayang rendah, 34 kunang-kunang & spora
##   bioluminesen, asap cerobong Pondok Pertapa, uap kuali ramuan, serta pendar hangat lentera,
##   jendela pondok, jamur raksasa, & kristal ungu Morgath.
## Mematuhi standar performa Android R14 (15 FPS, VisibleOnScreenNotifier2D, 0 draw_circle, 0 alokasi di _draw).

const REDRAW_STEP: float = 0.066

const HUT_CHIMNEY_POS: Vector2 = Vector2(503.0, 31.0)
const CAULDRON_POS: Vector2 = Vector2(374.0, 262.0)
const ALTAR_CENTER: Vector2 = Vector2(640.0, 804.0)

const LANTERN_GLOWS: Array[Vector2] = [
	Vector2(584.0, 250.0),
	Vector2(324.0, 330.0),
	Vector2(928.0, 402.0),
	Vector2(772.0, 642.0),
]

const MUSHROOM_GLOWS_TEAL: Array[Vector2] = [
	Vector2(252.0, 336.0),
	Vector2(916.0, 328.0),
	Vector2(986.0, 456.0),
	Vector2(378.0, 628.0),
]

const MUSHROOM_GLOWS_PURPLE: Array[Vector2] = [
	Vector2(464.0, 884.0),
	Vector2(816.0, 884.0),
]

const CRYSTAL_GLOWS: Array[Vector2] = [
	Vector2(558.0, 772.0),
	Vector2(722.0, 772.0),
	Vector2(576.0, 848.0),
	Vector2(704.0, 848.0),
]

const RUIN_RUNE_GLOWS: Array[Vector2] = [
	Vector2(556.0, 626.0),
	Vector2(724.0, 626.0),
	Vector2(496.0, 844.0),
	Vector2(784.0, 844.0),
	Vector2(444.0, 788.0),
	Vector2(836.0, 788.0),
]

const BUBBLE_SPOTS: Array[Vector2] = [
	Vector2(178.0, 196.0),
	Vector2(230.0, 224.0),
	Vector2(1078.0, 198.0),
	Vector2(512.0, 434.0),
	Vector2(636.0, 444.0),
	Vector2(368.0, 476.0),
	Vector2(164.0, 738.0),
	Vector2(226.0, 790.0),
	Vector2(1062.0, 796.0),
	Vector2(1134.0, 816.0),
]

const FROG_SPOTS: Array[Vector2] = [
	Vector2(246.0, 246.0),
	Vector2(496.0, 408.0),
	Vector2(686.0, 452.0),
	Vector2(1024.0, 226.0),
	Vector2(242.0, 714.0),
	Vector2(996.0, 774.0),
]


class _WaterGroundOverlay extends Node2D:
	var water_spans: Array[Rect2] = []
	var anim_t: float = 0.0
	var morgath_cleared: bool = false
	var night_k: float = 0.0

	func _draw() -> void:
		# 1. Tint air rawa keruh zaitun-zamrud di atas WaterSurfaceLayer (jernih setelah Morgath kalah)
		var murky_a: float = (0.08 if morgath_cleared else 0.30) * (1.0 - night_k * 0.12)
		var water_tint: Color = (
			Color(0.14, 0.44, 0.40, murky_a)
			if morgath_cleared
			else Color(0.11, 0.28, 0.16, murky_a)
		)
		for sp: Rect2 in water_spans:
			draw_rect(sp, water_tint)

		# 2. Gelembung lumpur mengembang di permukaan 5 kolam rawa
		var bub_col: Color = Color(0.68, 0.90, 0.72, 0.72) if not morgath_cleared else Color(0.78, 0.96, 0.92, 0.56)
		for i: int in BUBBLE_SPOTS.size():
			var p: float = fmod(anim_t * 0.42 + float(i) * 0.27, 1.0)
			if p > 0.72:
				continue
			var bp: Vector2 = BUBBLE_SPOTS[i]
			var k: float = p / 0.72
			var rad: float = roundf(1.0 + k * 4.5)
			var c_cur: Color = Color(bub_col.r, bub_col.g, bub_col.b, bub_col.a * (1.0 - k))
			# Cincin piksel 4-sisi (tanpa draw_circle)
			draw_rect(Rect2(bp.x - rad, bp.y - rad * 0.5, rad * 2.0 + 1.0, 1.0), c_cur)
			draw_rect(Rect2(bp.x - rad, bp.y + rad * 0.5, rad * 2.0 + 1.0, 1.0), c_cur)
			draw_rect(Rect2(bp.x - rad, bp.y - rad * 0.5, 1.0, rad + 1.0), c_cur)
			draw_rect(Rect2(bp.x + rad, bp.y - rad * 0.5, 1.0, rad + 1.0), c_cur)

		# 3. Lingkaran rune Altar Morgath di tanah (640, 804)
		var pulse: float = 0.5 + 0.5 * sin(anim_t * (2.2 if morgath_cleared else 3.4))
		var rune_col: Color = (
			Color(0.34, 0.84, 0.68, 0.30 + pulse * 0.14)
			if morgath_cleared
			else Color(0.58, 0.24, 0.92, 0.44 + pulse * 0.20)
		)
		var rune_core: Color = (
			Color(0.68, 0.98, 0.86, 0.48 + pulse * 0.18)
			if morgath_cleared
			else Color(0.86, 0.56, 1.0, 0.62 + pulse * 0.22)
		)
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, ALTAR_CENTER, 46.0, 26.0, Color(rune_col.r, rune_col.g, rune_col.b, rune_col.a * 0.48))
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, ALTAR_CENTER, 28.0, 15.0, Color(0.16, 0.10, 0.26, 0.28 if not morgath_cleared else 0.12))
		for seg: int in 20:
			var a: float = float(seg) * TAU / 20.0 + anim_t * (0.12 if morgath_cleared else -0.22)
			var rx: float = roundf(ALTAR_CENTER.x + cos(a) * 43.0)
			var ry: float = roundf(ALTAR_CENTER.y + sin(a) * 24.0)
			draw_rect(Rect2(rx - 1.0, ry - 1.0, 3.0, 2.0), rune_core if (seg % 2 == 0) else rune_col)
		for seg2: int in 10:
			var a2: float = float(seg2) * TAU / 10.0 - anim_t * 0.18
			var rx2: float = roundf(ALTAR_CENTER.x + cos(a2) * 24.0)
			var ry2: float = roundf(ALTAR_CENTER.y + sin(a2) * 13.0)
			draw_rect(Rect2(rx2 - 1.0, ry2, 2.0, 2.0), rune_core)

		# 4. 6 Katak rawa piksel kecil melompat sesekali di tepi kolam
		var frog_body: Color = Color(0.32, 0.56, 0.30, 1.0)
		var frog_hi: Color = Color(0.56, 0.78, 0.42, 1.0)
		var frog_out: Color = Color(0.14, 0.24, 0.16, 1.0)
		var frog_eye: Color = Color(0.95, 0.86, 0.38, 1.0)
		for fi: int in FROG_SPOTS.size():
			var base_p: Vector2 = FROG_SPOTS[fi]
			var cyc: float = fmod(anim_t * 0.38 + float(fi) * 0.41, 1.0)
			var hop_y: float = 0.0
			var hop_x: float = 0.0
			var dir_s: float = 1.0 if (fi % 2 == 0) else -1.0
			if cyc < 0.22:
				var ht: float = cyc / 0.22
				hop_y = -roundf(sin(ht * PI) * 5.0)
				hop_x = roundf(sin(ht * PI) * 3.0 * dir_s)
			var fx: float = roundf(base_p.x + hop_x)
			var fy: float = roundf(base_p.y + hop_y)
			draw_rect(Rect2(base_p.x - 2.0, base_p.y + 1.0, 6.0, 2.0), Color(0.08, 0.14, 0.10, 0.34))
			draw_rect(Rect2(fx - 2.0, fy - 3.0, 6.0, 4.0), frog_out)
			draw_rect(Rect2(fx - 1.0, fy - 2.0, 4.0, 2.0), frog_body)
			draw_rect(Rect2(fx - 1.0, fy - 2.0, 2.0, 1.0), frog_hi)
			draw_rect(Rect2(fx + (1.0 if dir_s > 0.0 else -1.0), fy - 3.0, 1.0, 1.0), frog_eye)


class _GlowOverlay extends Node2D:
	var anim_t: float = 0.0
	var night_k: float = 0.0
	var morgath_cleared: bool = false
	var high_quality: bool = true
	var motes: Array[Dictionary] = []

	func _draw_soft_glow(center: Vector2, rx: float, ry: float, col: Color, strength: float) -> void:
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, rx, ry, Color(col.r, col.g, col.b, 0.065 * strength))
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, rx * 0.68, ry * 0.68, Color(col.r, col.g, col.b, 0.105 * strength))
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, rx * 0.38, ry * 0.38, Color(col.r, col.g, col.b, 0.17 * strength))

	func _draw() -> void:
		# Pendar hangat unshaded + additive bertingkat lembut (jendela & lentera Pondok ditangani native LayeredBuilding!)
		var warm_k: float = 0.24 + night_k * 0.76
		var pulse_w: float = 0.90 + 0.10 * sin(anim_t * 4.4)
		# Kuali ramuan Pertapa Sura + uap hijau berpendar + bara tungku bawah
		_draw_soft_glow(CAULDRON_POS, 24.0, 18.0, Color(0.28, 0.96, 0.74), warm_k * pulse_w * 1.15)
		_draw_soft_glow(CAULDRON_POS + Vector2(0.0, 16.0), 18.0, 11.0, Color(1.0, 0.56, 0.18), warm_k * pulse_w * 0.95)
		if high_quality:
			for ci: int in 4:
				var cp: float = fmod(anim_t * 0.52 + float(ci) * 0.25, 1.0)
				var cx: float = roundf(CAULDRON_POS.x + sin(cp * TAU + float(ci) * 1.5) * 3.5)
				var cy: float = roundf(CAULDRON_POS.y - 5.0 - cp * 18.0)
				draw_rect(Rect2(cx, cy, 2.0, 2.0), Color(0.52, 1.0, 0.82, (1.0 - cp) * 0.75))

		# 7 Tiang Lentera Jiwa Rawa pemandu jalan
		for li: int in LANTERN_GLOWS.size():
			var lp: Vector2 = LANTERN_GLOWS[li]
			var flk: float = 0.88 + 0.12 * sin(anim_t * 5.2 + float(li) * 1.7)
			_draw_soft_glow(lp, 30.0, 25.0, Color(0.98, 0.86, 0.42), warm_k * flk * 1.05)
			draw_rect(Rect2(roundf(lp.x - 1.0), roundf(lp.y - 1.0), 3.0, 3.0), Color(1.0, 0.98, 0.82, 0.55 * warm_k * flk))

		# 4 Rumpun Jamur Teal Bioluminesen (seukuran rumput, pendar lembut mungil)
		var mush_k: float = 0.22 + night_k * 0.74
		for mp: Vector2 in MUSHROOM_GLOWS_TEAL:
			_draw_soft_glow(mp, 10.0, 8.0, Color(0.26, 0.92, 0.80), mush_k * 0.82)

		# 2 Rumpun Jamur Ungu, 4 Kristal Korupsi, & 6 Rune Obelisk/Pilar Reruntuhan Aurel
		var p_col: Color = Color(0.36, 0.92, 0.76) if morgath_cleared else Color(0.74, 0.36, 1.0)
		for pp: Vector2 in MUSHROOM_GLOWS_PURPLE:
			_draw_soft_glow(pp, 10.0, 8.0, p_col, mush_k * (0.74 if morgath_cleared else 0.86))
		for cp_g: Vector2 in CRYSTAL_GLOWS:
			_draw_soft_glow(cp_g, 22.0, 18.0, p_col, mush_k * (0.85 if morgath_cleared else 1.05))
		for rp: Vector2 in RUIN_RUNE_GLOWS:
			_draw_soft_glow(rp, 14.0, 14.0, p_col, (0.16 + night_k * 0.68) * (0.72 if morgath_cleared else 0.92))

		# Aura lembut Altar Morgath saat malam
		var altar_p: float = 0.78 + 0.22 * sin(anim_t * 3.0)
		_draw_soft_glow(ALTAR_CENTER, 46.0, 26.0, p_col, mush_k * altar_p * 0.72)

		# 34 Kunang-kunang & spora bioluminesen berkedip tajam
		var mote_k: float = 0.58 + night_k * 0.42
		for md: Dictionary in motes:
			var base: Vector2 = md["base"] as Vector2
			var ph: float = float(md["phase"])
			var spd: float = float(md["speed"])
			var amp: Vector2 = md["amp"] as Vector2
			var kind: int = int(md["kind"])
			var px_m: float = roundf(base.x + sin(anim_t * spd + ph) * amp.x)
			var py_m: float = roundf(base.y + cos(anim_t * spd * 0.82 + ph * 1.3) * amp.y)
			var blink: float = 0.36 + 0.64 * (0.5 + 0.5 * sin(anim_t * (spd * 2.6) + ph * 2.1))
			var core_c: Color
			var halo_c: Color
			if kind == 2 and not morgath_cleared:
				core_c = Color(0.92, 0.68, 1.0, blink * mote_k)
				halo_c = Color(0.68, 0.34, 0.98, blink * 0.36 * mote_k)
			elif kind == 1:
				core_c = Color(0.56, 1.0, 0.88, blink * mote_k)
				halo_c = Color(0.24, 0.88, 0.74, blink * 0.34 * mote_k)
			else:
				core_c = Color(1.0, 0.96, 0.54, blink * mote_k)
				halo_c = Color(0.84, 0.88, 0.30, blink * 0.36 * mote_k)
			draw_rect(Rect2(px_m - 2.0, py_m - 2.0, 5.0, 5.0), Color(halo_c.r, halo_c.g, halo_c.b, halo_c.a * 0.45))
			draw_rect(Rect2(px_m - 1.0, py_m - 1.0, 3.0, 3.0), halo_c)
			draw_rect(Rect2(px_m, py_m, 1.0, 1.0), core_c)


var _t: float = 0.0
var _redraw_accum: float = 0.0
var _ground_overlay: _WaterGroundOverlay = null
var _glow_overlay: _GlowOverlay = null
var _motes: Array[Dictionary] = []
var _mists: Array[Dictionary] = []
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _on_screen: bool = true
var _boot_frames: int = 0


func _ready() -> void:
	name = "SwampAtmosphereRig"
	z_index = 9
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_init_motes_and_mists()
	_setup_ground_overlay()
	_setup_glow_overlay()
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisNotifier"
	_vis_notifier.rect = Rect2(0.0, 0.0, 1280.0, 960.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_refresh_process_state()
	_sync_overlay_state()
	queue_redraw()


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_screen_entered() -> void:
	_on_screen = true
	_refresh_process_state()


func _on_screen_exited() -> void:
	_on_screen = false
	_refresh_process_state()


func _on_quality_changed(_high: bool) -> void:
	_refresh_process_state()
	_sync_overlay_state()
	queue_redraw()
	if _ground_overlay != null:
		_ground_overlay.queue_redraw()
	if _glow_overlay != null:
		_glow_overlay.queue_redraw()


func _refresh_process_state() -> void:
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	set_process(high and _on_screen)


func _setup_ground_overlay() -> void:
	var parent_map: Node = get_parent()
	if parent_map == null:
		return
	var existing: _WaterGroundOverlay = get_node_or_null("SwampGroundAtmosphere") as _WaterGroundOverlay
	if existing != null:
		_ground_overlay = existing
		return
	_ground_overlay = _WaterGroundOverlay.new()
	_ground_overlay.name = "SwampGroundAtmosphere"
	_ground_overlay.z_as_relative = false
	_ground_overlay.z_index = -8
	_ground_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var gter: TileMapLayer = parent_map.get_node_or_null("GroundTerrain") as TileMapLayer
	if gter != null:
		_ground_overlay.water_spans = _collect_water_spans(gter)
	add_child(_ground_overlay)


func _setup_glow_overlay() -> void:
	var existing: _GlowOverlay = get_node_or_null("SwampGlowAtmosphere") as _GlowOverlay
	if existing != null:
		_glow_overlay = existing
		return
	_glow_overlay = _GlowOverlay.new()
	_glow_overlay.name = "SwampGlowAtmosphere"
	_glow_overlay.z_index = 1
	_glow_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var mat: CanvasItemMaterial = CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow_overlay.material = mat
	_glow_overlay.motes = _motes
	add_child(_glow_overlay)


static func _collect_water_spans(gter: TileMapLayer) -> Array[Rect2]:
	var spans: Array[Rect2] = []
	var ur: Rect2i = gter.get_used_rect()
	for r: int in range(ur.position.y, ur.end.y):
		var start_c: int = -1
		for c: int in range(ur.position.x, ur.end.x + 1):
			var is_w: bool = false
			if c < ur.end.x:
				var ac: Vector2i = gter.get_cell_atlas_coords(Vector2i(c, r))
				is_w = ac.x >= 12 and ac.y <= 1
			if is_w and start_c < 0:
				start_c = c
			elif not is_w and start_c >= 0:
				spans.append(Rect2(float(start_c * 16), float(r * 16), float((c - start_c) * 16), 16.0))
				start_c = -1
	return spans


func _init_motes_and_mists() -> void:
	_motes.clear()
	_mists.clear()
	# 34 kunang-kunang & spora bioluminesen tersebar di seluruh zona rawa
	var centers: Array[Vector2] = [
		Vector2(490.0, 260.0), Vector2(430.0, 310.0), Vector2(560.0, 380.0),
		Vector2(210.0, 210.0), Vector2(310.0, 390.0), Vector2(150.0, 440.0),
		Vector2(820.0, 340.0), Vector2(960.0, 460.0), Vector2(1070.0, 210.0),
		Vector2(880.0, 580.0), Vector2(1060.0, 780.0), Vector2(200.0, 740.0),
		Vector2(560.0, 730.0), Vector2(720.0, 730.0), Vector2(640.0, 810.0),
		Vector2(510.0, 830.0), Vector2(780.0, 830.0),
	]
	for i: int in 34:
		var base: Vector2 = centers[i % centers.size()]
		var ang: float = float(i) * 2.39996
		var rad: float = 18.0 + float((i * 23) % 58)
		var kind: int = 2 if base.y > 670.0 else (1 if (i % 3 == 0) else 0)
		_motes.append({
			"base": base + Vector2(cos(ang) * rad, sin(ang) * rad * 0.72),
			"phase": float(i) * 0.73,
			"speed": 0.65 + float(i % 5) * 0.14,
			"amp": Vector2(8.0 + float(i % 4) * 3.0, 5.0 + float((i + 1) % 3) * 3.0),
			"kind": kind,
		})
	# 8 pita kabut tipis rawa mengalir perlahan dari barat ke timur
	var mist_rows: Array[Vector3] = [
		Vector3(180.0, 210.0, 210.0),
		Vector3(620.0, 250.0, 240.0),
		Vector3(1040.0, 200.0, 200.0),
		Vector3(340.0, 430.0, 270.0),
		Vector3(780.0, 470.0, 240.0),
		Vector3(210.0, 750.0, 230.0),
		Vector3(640.0, 780.0, 280.0),
		Vector3(1050.0, 800.0, 230.0),
	]
	for mi: int in mist_rows.size():
		var mr: Vector3 = mist_rows[mi]
		_mists.append({
			"x": mr.x,
			"y": mr.y,
			"w": mr.z,
			"h": 22.0 + float((mi % 3) * 6),
			"spd": 6.5 + float(mi % 4) * 2.2,
			"phase": float(mi) * 1.15,
		})


func _process(delta: float) -> void:
	if DisplayServer.get_name() != "headless" and _boot_frames < 2:
		_boot_frames += 1
		if _boot_frames == 2 and _vis_notifier != null and not _vis_notifier.is_on_screen():
			_on_screen = false
			_refresh_process_state()
			return
	_t += delta
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	_sync_overlay_state()
	queue_redraw()
	if _ground_overlay != null:
		_ground_overlay.queue_redraw()
	if _glow_overlay != null:
		_glow_overlay.queue_redraw()


func _sync_overlay_state() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var h: float = gs.world_hour if gs != null else 10.0
	var nk: float = NightLightFx.night_factor(h)
	var cleared: bool = gs != null and (bool(gs.get_flag(&"boss_witch", false)) or bool(gs.get_flag(&"boss_morgath", false)))
	var high: bool = gs == null or gs.visual_quality_high
	if _ground_overlay != null:
		_ground_overlay.anim_t = _t
		_ground_overlay.morgath_cleared = cleared
		_ground_overlay.night_k = nk
	if _glow_overlay != null:
		_glow_overlay.anim_t = _t
		_glow_overlay.night_k = nk
		_glow_overlay.morgath_cleared = cleared
		_glow_overlay.high_quality = high


func _draw() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var high: bool = gs == null or gs.visual_quality_high
	var h: float = gs.world_hour if gs != null else 10.0
	var night_k: float = NightLightFx.night_factor(h)
	var cleared: bool = gs != null and (bool(gs.get_flag(&"boss_witch", false)) or bool(gs.get_flag(&"boss_morgath", false)))

	# 1. Kabut rawa rendah mengalir pelan (lebih tipis setelah Morgath dikalahkan; asap cerobong Pondok ditangani native LayeredHousePolish)
	var mist_base_a: float = (0.055 if cleared else 0.115) + night_k * 0.035
	var mist_col: Color = (
		Color(0.76, 0.90, 0.84, mist_base_a)
		if cleared
		else Color(0.64, 0.74, 0.68, mist_base_a)
	)
	for m: Dictionary in _mists:
		var mw: float = float(m["w"])
		var mh: float = float(m["h"])
		var mx: float = fmod(float(m["x"]) + _t * float(m["spd"]), 1460.0) - 90.0
		var my: float = float(m["y"]) + sin(_t * 0.45 + float(m["phase"])) * 4.0
		var col_cur: Color = mist_col
		if not cleared and my > 660.0:
			col_cur = Color(0.64, 0.54, 0.80, mist_base_a * 1.18)
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(roundf(mx), roundf(my)), mw * 0.5, mh * 0.5, col_cur)

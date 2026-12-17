class_name SwampAtmosphereRig
extends Node2D
## Atmosfer hidup & reaktif cerita khusus Rawa Senja (`godot/maps/swamp.tscn`):
## - Lapisan bawah (`_WaterGroundOverlay`, z=-7/-6): tint air rawa keruh zaitun-zamrud
##   (perlahan jernih setelah `boss_morgath` dikalahkan), lingkaran rune altar Morgath,
##   gelembung lumpur kolam, & 6 katak rawa melompat di tepi kolam.
## - Lapisan atas (`self`, z=9): 8 pita kabut rawa melayang rendah, 34 kunang-kunang & spora
##   bioluminesen, asap cerobong Pondok Pertapa, uap kuali ramuan, serta pendar hangat lentera,
##   jendela pondok, jamur raksasa, & kristal ungu Morgath.
## Payoff Bab 2 (dunia bereaksi): sebelum `boss_witch` tumbang rawa pekat ungu beracun (kabut tebal,
## asap racun di zona altar, rune gelisah). Setelah Morgath kalah, `restore_k` naik halus 0->1 (~5 dtk)
## sehingga pemain menyaksikan kabut menipis, warna bergeser ke mint-jernih tenang, & air menjernih.
## Mematuhi standar performa Android R14 (15 FPS, VisibleOnScreenNotifier2D, 0 draw_circle, 0 alokasi di _draw).

const REDRAW_STEP: float = 0.066
## Kecepatan pemulihan visual per detik saat Morgath tumbang di depan mata pemain.
const RESTORE_SPEED: float = 0.2
const SWAMP_FULL_RECT: Rect2 = Rect2(-120.0, -64.0, 1520.0, 1088.0)

## Kepulan asap racun ungu rendah di sekitar altar Morgath (hanya pekat sebelum Bab 2 tuntas).
const TOXIC_PUFFS: Array[Vector3] = [
	Vector3(560.0, 742.0, 70.0),
	Vector3(726.0, 748.0, 64.0),
	Vector3(640.0, 862.0, 84.0),
	Vector3(470.0, 820.0, 58.0),
	Vector3(812.0, 826.0, 58.0),
]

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
	var owner_rig: SwampAtmosphereRig = null
	var water_spans: Array[Rect2] = []
	var anim_t: float = 0.0
	var morgath_cleared: bool = false
	var restore_k: float = 0.0
	var rune_rot: float = 0.0
	var rune_phase: float = 0.0
	var night_k: float = 0.0

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_water_and_ground(self)


class _GlowOverlay extends Node2D:
	var owner_rig: SwampAtmosphereRig = null
	var anim_t: float = 0.0
	var night_k: float = 0.0
	var morgath_cleared: bool = false
	var restore_k: float = 0.0
	var high_quality: bool = true
	var motes: Array[Dictionary] = []

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_glow_overlay(self)


var _t: float = 0.0
var _rune_rot: float = 0.0
var _rune_phase: float = 0.0
var _restore_k: float = 0.0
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
	_restore_k = 1.0 if _is_swamp_restored() else 0.0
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
	if EventsBus.ref != null and not EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
		EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)
	_refresh_process_state()
	_sync_overlay_state()
	queue_redraw()


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
	if EventsBus.ref != null and EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
		EventsBus.ref.enemy_defeated.disconnect(_on_enemy_defeated)


## Payoff Bab 2: rawa dianggap pulih setelah Penyihir Rawa Morgath dikalahkan (aman terhadap null).
static func _is_swamp_restored() -> bool:
	if GameStateStore.ref == null:
		return false
	return bool(GameStateStore.ref.flags.get("boss_witch", false)) or bool(GameStateStore.ref.flags.get("boss_morgath", false))


## Saat proses visual tidur (mode Hemat / di luar layar), lompat langsung ke status pulih agar tidak basi.
func _on_enemy_defeated(_enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	if is_processing():
		return
	_restore_k = 1.0 if _is_swamp_restored() else 0.0
	_sync_overlay_state()
	queue_redraw()
	if _ground_overlay != null:
		_ground_overlay.queue_redraw()
	if _glow_overlay != null:
		_glow_overlay.queue_redraw()


func _on_screen_entered() -> void:
	_on_screen = true
	_refresh_process_state()


func _on_screen_exited() -> void:
	_on_screen = false
	_refresh_process_state()


func _on_quality_changed(_high: bool) -> void:
	_restore_k = 1.0 if _is_swamp_restored() else 0.0
	_refresh_process_state()
	_sync_overlay_state()
	queue_redraw()
	if _ground_overlay != null:
		_ground_overlay.queue_redraw()
	if _glow_overlay != null:
		_glow_overlay.queue_redraw()


func _refresh_process_state() -> void:
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	var on_scr: bool = DisplayServer.get_name() == "headless" or _on_screen
	set_process(high and on_scr)


func _camera_local_rect(margin: float = 48.0) -> Rect2:
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return SWAMP_FULL_RECT.grow(margin)
	var vp: Viewport = get_viewport()
	if vp == null:
		return SWAMP_FULL_RECT.grow(margin)
	var cam: Camera2D = vp.get_camera_2d()
	if cam == null or cam.zoom.x <= 0.0 or cam.zoom.y <= 0.0:
		return SWAMP_FULL_RECT.grow(margin)
	var half: Vector2 = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(margin, margin)
	var center_local: Vector2 = to_local(cam.get_screen_center_position())
	return Rect2(center_local - half, half * 2.0)


func _setup_ground_overlay() -> void:
	var parent_map: Node = get_parent()
	if parent_map == null:
		return
	var existing: _WaterGroundOverlay = get_node_or_null("SwampGroundAtmosphere") as _WaterGroundOverlay
	if existing != null:
		_ground_overlay = existing
		_ground_overlay.owner_rig = self
		return
	_ground_overlay = _WaterGroundOverlay.new()
	_ground_overlay.name = "SwampGroundAtmosphere"
	_ground_overlay.owner_rig = self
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
		_glow_overlay.owner_rig = self
		return
	_glow_overlay = _GlowOverlay.new()
	_glow_overlay.name = "SwampGlowAtmosphere"
	_glow_overlay.owner_rig = self
	_glow_overlay.z_index = 1
	_glow_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_glow_overlay.material = NightLightFx.additive_light_material()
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
			"x": fposmod(mr.x, 1460.0),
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
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	var step: float = _redraw_accum
	_redraw_accum = 0.0
	_t = fmod(_t + step, 3600.0)
	# Rawa pulih bertahap di depan mata pemain (bukan berganti mendadak)
	var restore_target: float = 1.0 if _is_swamp_restored() else 0.0
	_restore_k = move_toward(_restore_k, restore_target, step * RESTORE_SPEED)
	# Fase terakumulasi terbungkus modulo: kecepatan berubah mulus tanpa akumulator tak terbatas
	var mist_mult: float = lerpf(1.0, 0.6, _restore_k)
	for mi: int in _mists.size():
		var m: Dictionary = _mists[mi]
		m["x"] = fposmod(float(m["x"]) + step * mist_mult * float(m["spd"]), 1460.0)
	_rune_rot = fposmod(_rune_rot + step * lerpf(-0.22, 0.12, _restore_k), TAU)
	_rune_phase = fmod(_rune_phase + step * lerpf(3.4, 2.0, _restore_k), TAU)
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
	var cleared: bool = _restore_k >= 0.5
	var high: bool = gs == null or gs.visual_quality_high
	if _ground_overlay != null:
		_ground_overlay.anim_t = _t
		_ground_overlay.morgath_cleared = cleared
		_ground_overlay.restore_k = _restore_k
		_ground_overlay.rune_rot = _rune_rot
		_ground_overlay.rune_phase = _rune_phase
		_ground_overlay.night_k = nk
	if _glow_overlay != null:
		_glow_overlay.anim_t = _t
		_glow_overlay.night_k = nk
		_glow_overlay.morgath_cleared = cleared
		_glow_overlay.restore_k = _restore_k
		_glow_overlay.high_quality = high


func _draw_water_and_ground(canvas: _WaterGroundOverlay) -> void:
	var view_rect: Rect2 = _camera_local_rect(48.0)
	var rk: float = canvas.restore_k
	# 1. Tint air rawa keruh zaitun-zamrud di atas WaterSurfaceLayer (menjernih bertahap setelah Morgath kalah)
	var murky_a: float = lerpf(0.30, 0.07, rk) * (1.0 - canvas.night_k * 0.12)
	var water_rgb: Color = Color(0.11, 0.28, 0.16).lerp(Color(0.16, 0.46, 0.44), rk)
	var water_tint: Color = Color(water_rgb.r, water_rgb.g, water_rgb.b, murky_a)
	for sp: Rect2 in canvas.water_spans:
		if not view_rect.intersects(sp):
			continue
		canvas.draw_rect(sp, water_tint)

	# 2. Gelembung lumpur mengembang di permukaan 5 kolam rawa (makin jarang & bening setelah pulih)
	var bub_col: Color = Color(0.68, 0.90, 0.72, 0.72).lerp(Color(0.80, 0.97, 0.94, 0.50), rk)
	var bub_window: float = lerpf(0.72, 0.40, rk)
	for i: int in BUBBLE_SPOTS.size():
		var bp: Vector2 = BUBBLE_SPOTS[i]
		if not view_rect.has_point(bp):
			continue
		var p: float = fmod(canvas.anim_t * 0.42 + float(i) * 0.27, 1.0)
		if p > bub_window:
			continue
		var k: float = p / bub_window
		var rad: float = roundf(1.0 + k * 4.5)
		var c_cur: Color = Color(bub_col.r, bub_col.g, bub_col.b, bub_col.a * (1.0 - k))
		# Cincin piksel 4-sisi (tanpa draw_circle)
		canvas.draw_rect(Rect2(bp.x - rad, bp.y - rad * 0.5, rad * 2.0 + 1.0, 1.0), c_cur)
		canvas.draw_rect(Rect2(bp.x - rad, bp.y + rad * 0.5, rad * 2.0 + 1.0, 1.0), c_cur)
		canvas.draw_rect(Rect2(bp.x - rad, bp.y - rad * 0.5, 1.0, rad + 1.0), c_cur)
		canvas.draw_rect(Rect2(bp.x + rad, bp.y - rad * 0.5, 1.0, rad + 1.0), c_cur)

	# 3. Lingkaran rune Altar Morgath di tanah (640, 804): gelisah ungu -> tenang mint
	if view_rect.intersects(Rect2(ALTAR_CENTER.x - 50.0, ALTAR_CENTER.y - 30.0, 100.0, 60.0)):
		var pulse: float = 0.5 + 0.5 * sin(canvas.rune_phase)
		var rune_col: Color = Color(0.58, 0.24, 0.92, 0.44 + pulse * 0.20).lerp(Color(0.34, 0.84, 0.68, 0.28 + pulse * 0.12), rk)
		var rune_core: Color = Color(0.86, 0.56, 1.0, 0.62 + pulse * 0.22).lerp(Color(0.68, 0.98, 0.86, 0.46 + pulse * 0.16), rk)
		ExplorationJuiceFx.draw_pixel_filled_ellipse(canvas, ALTAR_CENTER, 46.0, 26.0, Color(rune_col.r, rune_col.g, rune_col.b, rune_col.a * 0.48))
		ExplorationJuiceFx.draw_pixel_filled_ellipse(canvas, ALTAR_CENTER, 28.0, 15.0, Color(0.16, 0.10, 0.26, lerpf(0.28, 0.10, rk)))
		for seg: int in 20:
			var a: float = float(seg) * TAU / 20.0 + canvas.rune_rot
			var rx: float = roundf(ALTAR_CENTER.x + cos(a) * 43.0)
			var ry: float = roundf(ALTAR_CENTER.y + sin(a) * 24.0)
			canvas.draw_rect(Rect2(rx - 1.0, ry - 1.0, 3.0, 2.0), rune_core if (seg % 2 == 0) else rune_col)
		for seg2: int in 10:
			var a2: float = float(seg2) * TAU / 10.0 - canvas.anim_t * 0.18
			var rx2: float = roundf(ALTAR_CENTER.x + cos(a2) * 24.0)
			var ry2: float = roundf(ALTAR_CENTER.y + sin(a2) * 13.0)
			canvas.draw_rect(Rect2(rx2 - 1.0, ry2, 2.0, 2.0), rune_core)

	# 4. 6 Katak rawa piksel kecil melompat sesekali di tepi kolam
	var frog_body: Color = Color(0.32, 0.56, 0.30, 1.0)
	var frog_hi: Color = Color(0.56, 0.78, 0.42, 1.0)
	var frog_out: Color = Color(0.14, 0.24, 0.16, 1.0)
	var frog_eye: Color = Color(0.95, 0.86, 0.38, 1.0)
	for fi: int in FROG_SPOTS.size():
		var base_p: Vector2 = FROG_SPOTS[fi]
		if not view_rect.has_point(base_p):
			continue
		var cyc: float = fmod(canvas.anim_t * 0.38 + float(fi) * 0.41, 1.0)
		var hop_y: float = 0.0
		var hop_x: float = 0.0
		var dir_s: float = 1.0 if (fi % 2 == 0) else -1.0
		if cyc < 0.22:
			var ht: float = cyc / 0.22
			hop_y = -roundf(sin(ht * PI) * 5.0)
			hop_x = roundf(sin(ht * PI) * 3.0 * dir_s)
		var fx: float = roundf(base_p.x + hop_x)
		var fy: float = roundf(base_p.y + hop_y)
		canvas.draw_rect(Rect2(base_p.x - 2.0, base_p.y + 1.0, 6.0, 2.0), Color(0.08, 0.14, 0.10, 0.34))
		canvas.draw_rect(Rect2(fx - 2.0, fy - 3.0, 6.0, 4.0), frog_out)
		canvas.draw_rect(Rect2(fx - 1.0, fy - 2.0, 4.0, 2.0), frog_body)
		canvas.draw_rect(Rect2(fx - 1.0, fy - 2.0, 2.0, 1.0), frog_hi)
		canvas.draw_rect(Rect2(fx + (1.0 if dir_s > 0.0 else -1.0), fy - 3.0, 1.0, 1.0), frog_eye)


func _draw_soft_glow_culled(canvas: Node2D, view_rect: Rect2, center: Vector2, rx: float, ry: float, col: Color, strength: float) -> void:
	if not view_rect.intersects(Rect2(center.x - rx, center.y - ry, rx * 2.0, ry * 2.0)):
		return
	ExplorationJuiceFx.draw_pixel_filled_ellipse(canvas, center, rx, ry, Color(col.r, col.g, col.b, 0.065 * strength))
	ExplorationJuiceFx.draw_pixel_filled_ellipse(canvas, center, rx * 0.68, ry * 0.68, Color(col.r, col.g, col.b, 0.105 * strength))
	ExplorationJuiceFx.draw_pixel_filled_ellipse(canvas, center, rx * 0.38, ry * 0.38, Color(col.r, col.g, col.b, 0.17 * strength))


func _draw_glow_overlay(canvas: _GlowOverlay) -> void:
	var view_rect: Rect2 = _camera_local_rect(48.0)
	var anim_t: float = canvas.anim_t
	var night_k: float = canvas.night_k
	var rk: float = canvas.restore_k
	# Pendar hangat unshaded + additive bertingkat lembut (jendela & lentera Pondok ditangani native LayeredBuilding!)
	var warm_k: float = 0.24 + night_k * 0.76
	var pulse_w: float = 0.90 + 0.10 * sin(anim_t * 4.4)
	# Kuali ramuan Pertapa Sura + uap hijau berpendar + bara tungku bawah
	_draw_soft_glow_culled(canvas, view_rect, CAULDRON_POS, 24.0, 18.0, Color(0.28, 0.96, 0.74), warm_k * pulse_w * 1.15)
	_draw_soft_glow_culled(canvas, view_rect, CAULDRON_POS + Vector2(0.0, 16.0), 18.0, 11.0, Color(1.0, 0.56, 0.18), warm_k * pulse_w * 0.95)
	if canvas.high_quality and view_rect.has_point(CAULDRON_POS):
		for ci: int in 4:
			var cp: float = fmod(anim_t * 0.52 + float(ci) * 0.25, 1.0)
			var cx: float = roundf(CAULDRON_POS.x + sin(cp * TAU + float(ci) * 1.5) * 3.5)
			var cy: float = roundf(CAULDRON_POS.y - 5.0 - cp * 18.0)
			canvas.draw_rect(Rect2(cx, cy, 2.0, 2.0), Color(0.52, 1.0, 0.82, (1.0 - cp) * 0.75))

	# Tiang Lentera Jiwa Rawa pemandu jalan
	for li: int in LANTERN_GLOWS.size():
		var lp: Vector2 = LANTERN_GLOWS[li]
		if not view_rect.intersects(Rect2(lp.x - 30.0, lp.y - 25.0, 60.0, 50.0)):
			continue
		var flk: float = 0.88 + 0.12 * sin(anim_t * 5.2 + float(li) * 1.7)
		_draw_soft_glow_culled(canvas, view_rect, lp, 30.0, 25.0, Color(0.98, 0.86, 0.42), warm_k * flk * 1.05)
		canvas.draw_rect(Rect2(roundf(lp.x - 1.0), roundf(lp.y - 1.0), 3.0, 3.0), Color(1.0, 0.98, 0.82, 0.55 * warm_k * flk))

	# 4 Rumpun Jamur Teal Bioluminesen (seukuran rumput, pendar lembut mungil)
	var mush_k: float = 0.22 + night_k * 0.74
	for mp: Vector2 in MUSHROOM_GLOWS_TEAL:
		_draw_soft_glow_culled(canvas, view_rect, mp, 10.0, 8.0, Color(0.26, 0.92, 0.80), mush_k * 0.82)

	# 2 Rumpun Jamur Ungu, 4 Kristal Korupsi, & 6 Rune Obelisk/Pilar Reruntuhan Aurel
	var p_col: Color = Color(0.74, 0.36, 1.0).lerp(Color(0.40, 0.92, 0.78), rk)
	var corrupt_flick: float = 1.0 + (1.0 - rk) * 0.14 * sin(anim_t * 6.3)
	for pp: Vector2 in MUSHROOM_GLOWS_PURPLE:
		_draw_soft_glow_culled(canvas, view_rect, pp, 10.0, 8.0, p_col, mush_k * lerpf(0.86, 0.72, rk))
	for cp_g: Vector2 in CRYSTAL_GLOWS:
		_draw_soft_glow_culled(canvas, view_rect, cp_g, 22.0, 18.0, p_col, mush_k * lerpf(1.05, 0.80, rk) * corrupt_flick)
	for rp: Vector2 in RUIN_RUNE_GLOWS:
		_draw_soft_glow_culled(canvas, view_rect, rp, 14.0, 14.0, p_col, (0.16 + night_k * 0.68) * lerpf(0.92, 0.70, rk))

	# Aura lembut Altar Morgath saat malam (denyut menenang setelah Bab 2)
	var altar_p: float = 1.0 - lerpf(0.22, 0.08, rk) * (0.5 - 0.5 * sin(anim_t * 3.0))
	_draw_soft_glow_culled(canvas, view_rect, ALTAR_CENTER, 46.0, 26.0, p_col, mush_k * altar_p * 0.72)

	# 34 Kunang-kunang & spora bioluminesen berkedip tajam
	var mote_view: Rect2 = view_rect.grow(20.0)
	var mote_k: float = 0.58 + night_k * 0.42
	for md: Dictionary in canvas.motes:
		var base: Vector2 = md["base"] as Vector2
		if not mote_view.has_point(base):
			continue
		var ph: float = float(md["phase"])
		var spd: float = float(md["speed"])
		var amp: Vector2 = md["amp"] as Vector2
		var kind: int = int(md["kind"])
		var px_m: float = roundf(base.x + sin(anim_t * spd + ph) * amp.x)
		var py_m: float = roundf(base.y + cos(anim_t * spd * 0.82 + ph * 1.3) * amp.y)
		var blink: float = 0.36 + 0.64 * (0.5 + 0.5 * sin(anim_t * (spd * 2.6) + ph * 2.1))
		var core_c: Color
		var halo_c: Color
		if kind == 2 and rk < 0.999:
			core_c = Color(0.92, 0.68, 1.0, blink * mote_k).lerp(Color(0.60, 1.0, 0.88, blink * mote_k), rk)
			halo_c = Color(0.68, 0.34, 0.98, blink * 0.36 * mote_k).lerp(Color(0.26, 0.88, 0.74, blink * 0.34 * mote_k), rk)
		elif kind == 1 or kind == 2:
			core_c = Color(0.56, 1.0, 0.88, blink * mote_k)
			halo_c = Color(0.24, 0.88, 0.74, blink * 0.34 * mote_k)
		else:
			core_c = Color(1.0, 0.96, 0.54, blink * mote_k)
			halo_c = Color(0.84, 0.88, 0.30, blink * 0.36 * mote_k)
		canvas.draw_rect(Rect2(px_m - 2.0, py_m - 2.0, 5.0, 5.0), Color(halo_c.r, halo_c.g, halo_c.b, halo_c.a * 0.45))
		canvas.draw_rect(Rect2(px_m - 1.0, py_m - 1.0, 3.0, 3.0), halo_c)
		canvas.draw_rect(Rect2(px_m, py_m, 1.0, 1.0), core_c)


func _draw() -> void:
	var view_rect: Rect2 = _camera_local_rect(48.0)
	var gs: GameStateStore = GameStateStore.ref
	var high: bool = gs == null or gs.visual_quality_high
	var h: float = gs.world_hour if gs != null else 10.0
	var night_k: float = NightLightFx.night_factor(h)
	var rk: float = _restore_k
	var toxic_k: float = 1.0 - rk

	# 1. Kabut rawa rendah mengalir pelan (menipis, melambat & menjernih setelah Morgath dikalahkan;
	#    asap cerobong Pondok ditangani native LayeredHousePolish)
	var mist_base_a: float = lerpf(0.115, 0.050, rk) + night_k * lerpf(0.035, 0.025, rk)
	var mist_rgb: Color = Color(0.64, 0.74, 0.68).lerp(Color(0.80, 0.93, 0.88), rk)
	var toxic_rgb: Color = Color(0.62, 0.50, 0.80).lerp(mist_rgb, rk)
	for mi: int in _mists.size():
		var m: Dictionary = _mists[mi]
		var mw: float = float(m["w"])
		var mh: float = float(m["h"])
		var mx: float = float(m["x"]) - 90.0
		var my: float = float(m["y"]) + sin(_t * 0.45 + float(m["phase"])) * 4.0
		if not view_rect.intersects(Rect2(mx - mw * 0.5, my - mh * 0.5, mw, mh)):
			continue
		# Setelah pulih, separuh pita kabut memudar hampir habis (rawa terasa lapang & jernih)
		var band_a: float = mist_base_a * (1.0 - rk * 0.75 if (mi % 2 == 1) else 1.0)
		var col_cur: Color = Color(mist_rgb.r, mist_rgb.g, mist_rgb.b, band_a)
		if my > 660.0:
			col_cur = Color(toxic_rgb.r, toxic_rgb.g, toxic_rgb.b, band_a * lerpf(1.18, 1.0, rk))
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(roundf(mx), roundf(my)), mw * 0.5, mh * 0.5, col_cur)

	# 2. Kepulan asap racun ungu pekat di zona altar Morgath (hilang seiring rawa pulih)
	if toxic_k <= 0.01 or not high:
		return
	for pfi: int in TOXIC_PUFFS.size():
		var pf: Vector3 = TOXIC_PUFFS[pfi]
		var max_rx: float = pf.z * 0.55 + 12.0
		if not view_rect.intersects(Rect2(pf.x - max_rx, pf.y - max_rx * 0.5 - 6.0, max_rx * 2.0, max_rx + 12.0)):
			continue
		var breathe: float = 0.5 + 0.5 * sin(_t * 0.7 + float(pfi) * 1.3)
		var pcx: float = roundf(pf.x + sin(_t * 0.25 + float(pfi)) * 10.0)
		var pcy: float = roundf(pf.y - breathe * 4.0)
		var pa: float = (0.050 + night_k * 0.020) * toxic_k * (0.75 + 0.25 * breathe)
		var prx: float = pf.z * (0.46 + 0.06 * breathe)
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(pcx, pcy), prx, prx * 0.36, Color(0.58, 0.38, 0.78, pa))
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(pcx, pcy - 2.0), prx * 0.55, prx * 0.20, Color(0.70, 0.48, 0.90, pa * 0.9))

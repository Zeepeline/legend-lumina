class_name FishingSpot
extends Area2D
## Titik memancing pixel-art cozy:
## riak air konsentris 1-px, bayangan ikan berenang lembut, dan cipratan air saat menangkap ikan.

const IDLE_REDRAW_STEP: float = 1.0 / 15.0
const CURIO_BOTTLE_KEYS: Array[String] = [
	"curio_bottle_1",
	"curio_bottle_2",
	"curio_bottle_3",
	"curio_bottle_4",
]

@export var prompt_key: String = "prompt_fish"

@onready var ripple: Polygon2D = get_node_or_null("Ripple") as Polygon2D
@onready var legacy_bob: Polygon2D = get_node_or_null("Bob") as Polygon2D

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _time: float = 0.0
var _phase: float = 0.0
var _catch_pulse: float = 0.0
var _is_fishing: bool = false
var _fisher: Node2D = null
var _cast_visual: ModularCharacterV2
var _bar_t: float = 0.0
var _bar_speed: float = 1.65
var _sweet_center: float = 0.52
var _sweet_half: float = 0.17
var _gold_half: float = 0.06
var _session_timer: float = 0.0
var _last_catch_info: Dictionary = {}
var _on_screen: bool = true
var _idle_accum: float = 0.0
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _hud_overlay: Node2D = null
var _region_id: StringName = &""
var _fish_shadow_col: Color = Color(0.08, 0.24, 0.36, 0.42)
var _fish_swim_rate: float = 1.15
var _announced_water_recovery: bool = false
var _was_dark_bobber: bool = false
var _rod_hand: Vector2 = Vector2.ZERO
var _rod_tip: Vector2 = Vector2.ZERO
var _rod_ctrl: Vector2 = Vector2.ZERO


func get_last_catch_info() -> Dictionary:
	return _last_catch_info


static func _is_morgath_cleared(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	return bool(gs.flags.get("boss_witch", false)) or bool(gs.flags.get("boss_morgath", false))


static func _compact_sentence(raw: String, max_len: int = 128) -> String:
	var clean: String = raw.strip_edges().replace(String.chr(0x2013), "-").replace(String.chr(0x2014), "-")
	if clean.is_empty():
		return ""
	var dot_idx: int = clean.find(". ")
	var excl_idx: int = clean.find("! ")
	var cut: int = -1
	if dot_idx >= 0 and excl_idx >= 0:
		cut = mini(dot_idx, excl_idx)
	elif dot_idx >= 0:
		cut = dot_idx
	elif excl_idx >= 0:
		cut = excl_idx
	var out: String = clean.substr(0, cut + 1) if cut >= 0 else clean
	if out.length() > max_len:
		var sp_cut: int = out.rfind(" ", max_len - 3)
		out = (out.substr(0, sp_cut) if sp_cut > 40 else out.substr(0, max_len - 3)) + "..."
	return out


## Ringkasan kondisi perairan wilayah ini, termasuk pemulihan air Rawa/Sungai Senja pasca Morgath
## serta catatan perairan reaktif 8 cabang 3 Benang Merah (BM1-BM3).
static func get_water_ecology_summary(region_id: StringName, gs: GameStateStore) -> String:
	var recovered: bool = _is_morgath_cleared(gs)
	var base_summary: String = ""
	if recovered and region_id == &"swamp":
		base_summary = "Air Rawa Senja mulai menjernih sejak kabut Morgath surut; kolam terasa jauh lebih tenang."
	elif recovered and region_id == &"river":
		base_summary = "Arus Sungai Senja kembali bersih sejak kabut rawa reda; kawanan ikan hilir mulai ramai lagi."
	else:
		var note: String = AnglerDatabase.region_water_note(region_id)
		if note.is_empty():
			note = AnglerGuildDatabase.watershed_note_for(region_id)
		base_summary = _compact_sentence(note)
	var branch_note: String = AnglerGuildDatabase.branch_watershed_note(gs)
	if branch_note.is_empty():
		return base_summary
	var compact_branch: String = _compact_sentence(branch_note, 160)
	if base_summary.is_empty():
		return compact_branch
	return "%s %s" % [base_summary, compact_branch]


## Catatan ekologi ringkas saat menangkap spesies baru, langka, Kakap Teluk pesisir, atau perairan pulih pasca Morgath.
static func build_catch_ecology_note(sp_id: StringName, region_id: StringName, gs: GameStateStore, is_legendary: bool) -> String:
	var recovered: bool = _is_morgath_cleared(gs)
	if recovered and region_id == &"swamp":
		if is_legendary:
			return "Arwana Cahaya menyambar di Rawa Senja yang kini jernih - pertanda kabut Morgath telah sirna."
		if sp_id == &"catfish_swamp":
			return "Air Rawa Senja mulai pulih sejak kabut Morgath sirna; Lele Kabut tak lagi berbau lumpur pekat."
	if recovered and region_id == &"river":
		if is_legendary:
			return "Sisik Arwana Cahaya berkilau di arus Sungai Senja yang kembali jernih dari hulu."
		if sp_id == &"barbel_river":
			return "Arus Sungai Senja kembali bersih sejak kabut rawa surut; kawanan Tawes Senja lagi giat menyongsong hulu."
	var sp_note: String = AnglerDatabase.ecology_note(sp_id)
	if not sp_note.is_empty():
		return _compact_sentence(sp_note)
	return get_water_ecology_summary(region_id, gs)


func _resolve_region_id(gs: GameStateStore) -> StringName:
	var rid: StringName = WorldLayout.region_at(global_position)
	if rid == &"" and gs != null:
		rid = WorldLayout.id_from_path(gs.current_map)
	return rid


func _refresh_water_mood() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_region_id = _resolve_region_id(gs)
	var recovered: bool = _is_morgath_cleared(gs)
	if _region_id == &"swamp":
		_fish_shadow_col = Color(0.08, 0.28, 0.36, 0.48) if recovered else Color(0.11, 0.20, 0.16, 0.34)
		_fish_swim_rate = 1.28 if recovered else 0.85
	elif _region_id == &"river":
		_fish_shadow_col = Color(0.08, 0.28, 0.40, 0.50) if recovered else Color(0.09, 0.24, 0.34, 0.40)
		_fish_swim_rate = 1.32 if recovered else 1.12
	else:
		_fish_shadow_col = Color(0.08, 0.24, 0.36, 0.42)
		_fish_swim_rate = 1.15


func _enter_tree() -> void:
	if _vis_notifier != null and is_instance_valid(_vis_notifier):
		if not _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.connect(_on_screen_entered)
		if not _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.connect(_on_screen_exited)
	if _hud_overlay != null and is_instance_valid(_hud_overlay):
		if not _hud_overlay.draw.is_connected(_on_hud_overlay_draw):
			_hud_overlay.draw.connect(_on_hud_overlay_draw)


func _ready() -> void:
	_rng.randomize()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_phase = fmod(absf(global_position.x * 0.07 + global_position.y * 0.11), TAU)
	if ripple != null:
		ripple.visible = false
	if legacy_bob != null:
		legacy_bob.visible = false
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisNotifier"
	_vis_notifier.rect = Rect2(-32.0, -32.0, 64.0, 64.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	_hud_overlay = Node2D.new()
	_hud_overlay.name = "FishingHudOverlay"
	_hud_overlay.z_index = 10
	_hud_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hud_overlay.material = NightLightFx.unshaded_material()
	_hud_overlay.draw.connect(_on_hud_overlay_draw)
	add_child(_hud_overlay)
	_refresh_water_mood()
	_was_dark_bobber = is_dark_water_for_bobber()
	_sync_process_state()


func _exit_tree() -> void:
	if _is_fishing:
		_cancel_fishing()
	if _vis_notifier != null and is_instance_valid(_vis_notifier):
		if _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.disconnect(_on_screen_entered)
		if _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.disconnect(_on_screen_exited)
	if _hud_overlay != null and is_instance_valid(_hud_overlay):
		if _hud_overlay.draw.is_connected(_on_hud_overlay_draw):
			_hud_overlay.draw.disconnect(_on_hud_overlay_draw)
	set_process(false)


func is_dark_water_for_bobber() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	var rid: StringName = _region_id
	if rid == &"" and gs != null:
		rid = _resolve_region_id(gs)
	if rid == &"cave":
		return true
	if gs != null and gs.current_map.contains("cave"):
		return true
	var raw_h: float = gs.world_hour if gs != null else 12.0
	var h: float = fposmod(raw_h, 24.0) if is_finite(raw_h) else 12.0
	return NightLightFx.night_factor(h) > 0.05


func _on_screen_entered() -> void:
	_on_screen = true
	_refresh_water_mood()
	_was_dark_bobber = is_dark_water_for_bobber()
	if _hud_overlay != null:
		_hud_overlay.queue_redraw()
	_sync_process_state()


func _on_screen_exited() -> void:
	_on_screen = false
	_sync_process_state()


func _sync_process_state() -> void:
	set_process(_is_fishing or _catch_pulse > 0.0 or _on_screen)


func is_fishing_active() -> bool:
	return _is_fishing


func get_cursor_ratio() -> float:
	return pingpong(_bar_t, 1.0)


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_time = fmod(_time + delta, 3600.0)
	if _catch_pulse > 0.0:
		_catch_pulse = maxf(0.0, _catch_pulse - delta)
		if _catch_pulse <= 0.0:
			_sync_process_state()
	if _is_fishing:
		_bar_t = fmod(_bar_t + delta * _bar_speed, 2.0)
		_session_timer += delta
		if _fisher == null or not is_instance_valid(_fisher) or _fisher.global_position.distance_to(global_position) > 46.0 or _session_timer > 6.5 or (is_instance_valid(_cast_visual) and not _cast_visual.fishing_tip().is_finite()):
			_cancel_fishing()
	if _is_fishing or _catch_pulse > 0.0:
		queue_redraw()
		if _hud_overlay != null:
			_hud_overlay.queue_redraw()
		return
	var next_idle: float = _idle_accum + delta
	if next_idle >= IDLE_REDRAW_STEP:
		_idle_accum = fmod(next_idle, IDLE_REDRAW_STEP)
		queue_redraw()
		var dark_now: bool = is_dark_water_for_bobber()
		if _hud_overlay != null and (dark_now or _was_dark_bobber):
			_was_dark_bobber = dark_now
			_hud_overlay.queue_redraw()
	else:
		_idle_accum = next_idle


func _compute_bob_y(t: float, in_gold: bool) -> float:
	var bob_freq: float = 16.0 if in_gold else (8.5 if _is_fishing else 3.4)
	var bob_amp: float = 2.0 if in_gold else (1.5 if _is_fishing else 1.0)
	return roundf(sin(t * bob_freq) * bob_amp) + (2.0 if (_catch_pulse > 0.45 or in_gold) else 0.0)


func _draw_water_ripples_on(canvas: CanvasItem, t: float, in_gold: bool) -> void:
	for r_i: int in 2:
		var speed: float = 1.35 if in_gold else (0.95 if _catch_pulse > 0.0 else 0.52)
		var p: float = fmod(t * speed + float(r_i) * 0.5, 1.0)
		var rx: float = 3.0 + p * (11.5 if in_gold else 9.5)
		var ry: float = 1.5 + p * (5.2 if in_gold else 4.5)
		var a: float = (1.0 - p) * (0.90 if (in_gold or _catch_pulse > 0.0) else 0.58)
		var rcol: Color = Color(1.0, 0.94, 0.62, a) if in_gold else Color(0.88, 0.98, 1.0, a)
		ExplorationJuiceFx.draw_pixel_ellipse(canvas, Vector2.ZERO, rx, ry, rcol, 24)


func _draw_bobber_on(canvas: CanvasItem, bob_y: float) -> void:
	canvas.draw_rect(Rect2(-2.0, -5.0 + bob_y, 4.0, 5.0), Color(0.18, 0.14, 0.16, 0.92))
	canvas.draw_rect(Rect2(-1.0, -4.0 + bob_y, 2.0, 2.0), Color(0.92, 0.28, 0.22, 1.0))
	canvas.draw_rect(Rect2(-1.0, -2.0 + bob_y, 2.0, 1.0), Color(0.98, 0.96, 0.92, 1.0))
	canvas.draw_rect(Rect2(0.0, -6.0 + bob_y, 1.0, 1.0), Color(0.28, 0.22, 0.18, 0.9))


func _draw() -> void:
	var t: float = _time + _phase
	# Bayangan ikan kecil berenang melingkar di bawah air
	var fish_ang: float = t * _fish_swim_rate
	var fx: float = roundf(cos(fish_ang) * 5.0)
	var fy: float = roundf(sin(fish_ang) * 2.5)
	draw_rect(Rect2(fx - 2.0, fy, 4.0, 2.0), _fish_shadow_col)
	var tail_dx: float = -3.0 if sin(fish_ang) < 0.0 else 3.0
	draw_rect(Rect2(fx + tail_dx, fy, 1.0, 2.0), _fish_shadow_col)

	var cursor_val: float = get_cursor_ratio()
	var in_gold: bool = _is_fishing and absf(cursor_val - _sweet_center) <= _gold_half
	var use_overlay: bool = _is_fishing and _hud_overlay != null
	var bobber_on_overlay: bool = _hud_overlay != null and (_is_fishing or is_dark_water_for_bobber())

	# Riak air biasa tetap shaded alami; saat in_gold aktif pindah ke _hud_overlay unshaded
	if not (use_overlay and in_gold):
		_draw_water_ripples_on(self, t, in_gold)

	var bob_y: float = _compute_bob_y(t, in_gold)
	# Saat siang tidak memancing, pelampung diam tetap shaded alami di self._draw().
	# Saat malam/gua atau memancing aktif, pelampung berpindah ke _hud_overlay unshaded (tanpa gambar ganda).
	if not bobber_on_overlay:
		_draw_bobber_on(self, bob_y)

	# Batang joran kayu tetap digambar alami di self._draw(), senar tipis di _hud_overlay saat aktif
	if _is_fishing and _fisher != null and is_instance_valid(_fisher):
		if use_overlay:
			_draw_player_rod_only(t, in_gold)
		else:
			_draw_player_rod_and_line(bob_y, t, in_gold)


func _on_hud_overlay_draw() -> void:
	if _hud_overlay == null:
		return
	var t: float = _time + _phase
	if not _is_fishing:
		if is_dark_water_for_bobber():
			var idle_bob_y: float = _compute_bob_y(t, false)
			_draw_bobber_on(_hud_overlay, idle_bob_y)
		return
	var cursor_val: float = get_cursor_ratio()
	var in_gold: bool = absf(cursor_val - _sweet_center) <= _gold_half
	var bob_y: float = _compute_bob_y(t, in_gold)
	if in_gold:
		_draw_water_ripples_on(_hud_overlay, t, true)
	_draw_bobber_on(_hud_overlay, bob_y)
	if _fisher != null and is_instance_valid(_fisher):
		_draw_fishing_line_on(_hud_overlay, bob_y, t, in_gold)
	_draw_timing_bar(cursor_val, t, in_gold, _hud_overlay)


func _update_fallback_rod_points(t: float, in_gold: bool) -> void:
	if _fisher == null or not is_instance_valid(_fisher):
		_rod_hand = Vector2.ZERO
		_rod_tip = Vector2.ZERO
		_rod_ctrl = Vector2.ZERO
		return
	var fl: Vector2 = to_local(_fisher.global_position)
	var to_bob: Vector2 = -fl
	var flex: float = (sin(t * 28.0) * 1.4 + 3.5) if in_gold else sin(t * 2.4) * 0.8
	if fl.y > 10.0 and absf(to_bob.x) < 18.0:
		# Memancing menghadap utara: joran melengkung elegan dari sisi bahu kanan (tidak menutupi kepala/punggung)
		_rod_hand = fl + Vector2(8.0, -18.0)
		_rod_tip = Vector2(_rod_hand.x + 6.0, minf(-14.0, _rod_hand.y - 22.0) + flex)
		_rod_ctrl = _rod_hand.lerp(_rod_tip, 0.55) + Vector2(5.0, -4.0)
	else:
		var side_x: float = 6.0 if absf(to_bob.x) < 6.0 else (6.0 if to_bob.x >= 0.0 else -6.0)
		_rod_hand = fl + Vector2(side_x, -14.0)
		var dist: float = to_bob.length()
		var rod_dir: Vector2 = to_bob.normalized() if dist > 2.0 else Vector2(1.0, 0.0)
		_rod_tip = _rod_hand + rod_dir * clampf(dist * 0.56, 12.0, 23.0) + Vector2(0.0, -14.0 + flex)
		_rod_ctrl = _rod_hand.lerp(_rod_tip, 0.55) + Vector2(0.0, -6.0)


func _draw_player_rod_only(t: float, in_gold: bool) -> void:
	if is_instance_valid(_cast_visual):
		return
	_update_fallback_rod_points(t, in_gold)
	var hand: Vector2 = _rod_hand
	var tip: Vector2 = _rod_tip
	var ctrl: Vector2 = _rod_ctrl

	# Joran bambu melengkung solid (segmen dinamis agar tidak putus-putus di jarak mana pun)
	var rod_len: float = hand.distance_to(tip)
	var segs: int = maxi(14, int(roundf(rod_len * 0.85)))
	for i: int in range(segs + 1):
		var u: float = float(i) / float(segs)
		var q0: Vector2 = hand.lerp(ctrl, u)
		var q1: Vector2 = ctrl.lerp(tip, u)
		var pt: Vector2 = q0.lerp(q1, u)
		var thick: float = 2.0 if i < 4 else 1.5
		var px: float = roundf(pt.x)
		var py: float = roundf(pt.y)
		draw_rect(Rect2(px - 0.5, py - 0.5, thick + 1.0, thick + 1.0), Color(0.11, 0.08, 0.07, 0.96))
		var bcol: Color = Color(0.38, 0.22, 0.11, 1.0) if i <= 1 else (Color(0.80, 0.60, 0.32, 1.0) if i % 2 == 0 else Color(0.58, 0.39, 0.19, 1.0))
		draw_rect(Rect2(px, py, thick, thick), bcol)
	draw_rect(Rect2(roundf(tip.x), roundf(tip.y), 2.0, 2.0), Color(0.94, 0.78, 0.38, 1.0))


func _draw_fishing_line_on(canvas: CanvasItem, bob_y: float, t: float, in_gold: bool) -> void:
	var line_col: Color = Color(1.0, 0.96, 0.72, 0.92) if in_gold else Color(0.88, 0.96, 1.0, 0.84)
	var bob_anchor: Vector2 = Vector2(0.0, -6.0 + bob_y)
	if is_instance_valid(_cast_visual):
		var projected_tip: Vector2 = _cast_visual.fishing_tip()
		if projected_tip.is_finite():
			ExplorationJuiceFx.draw_pixel_line(canvas, to_local(projected_tip), bob_anchor, line_col)
		return
	_update_fallback_rod_points(t, in_gold)
	ExplorationJuiceFx.draw_pixel_line(canvas, _rod_tip, bob_anchor, line_col)


func _draw_player_rod_and_line(bob_y: float, t: float, in_gold: bool) -> void:
	_draw_player_rod_only(t, in_gold)
	_draw_fishing_line_on(self, bob_y, t, in_gold)


func _draw_timing_bar(cursor_val: float, t: float, in_gold: bool, canvas: CanvasItem = null) -> void:
	var target: CanvasItem = canvas if canvas != null else (_hud_overlay if _hud_overlay != null else self)
	var bw: float = 42.0
	var bh: float = 7.0
	var bx: float = -bw * 0.5
	var by: float = -33.0
	# Bingkai batu gading ukir + paku sudut emas antik (tema Ivory HUD)
	target.draw_rect(Rect2(bx - 2.0, by - 2.0, bw + 4.0, bh + 4.0), Color(0.114, 0.082, 0.098, 0.98))
	target.draw_rect(Rect2(bx - 1.0, by - 1.0, bw + 2.0, bh + 2.0), Color(0.596, 0.533, 0.553, 1.0))
	target.draw_rect(Rect2(bx - 1.0, by - 1.0, bw + 2.0, 1.0), Color(0.910, 0.871, 0.788, 1.0))
	# 4 paku sudut emas antik
	var gold_stud: Color = Color(0.957, 0.796, 0.494, 1.0)
	target.draw_rect(Rect2(bx - 1.0, by - 1.0, 1.0, 1.0), gold_stud)
	target.draw_rect(Rect2(bx + bw, by - 1.0, 1.0, 1.0), gold_stud)
	target.draw_rect(Rect2(bx - 1.0, by + bh, 1.0, 1.0), gold_stud)
	target.draw_rect(Rect2(bx + bw, by + bh, 1.0, 1.0), gold_stud)
	# Rel dalam plum gelap berkontras tinggi
	target.draw_rect(Rect2(bx, by, bw, bh), Color(0.153, 0.114, 0.137, 0.98))
	target.draw_rect(Rect2(bx, by, bw, 1.0), Color(0.098, 0.071, 0.090, 0.96))
	# Zona tangkap biru kristal Lumina
	var g0: float = clampf(_sweet_center - _sweet_half, 0.0, 1.0)
	var g1: float = clampf(_sweet_center + _sweet_half, 0.0, 1.0)
	var gx: float = bx + roundf(g0 * bw)
	var gw: float = maxf(2.0, roundf((g1 - g0) * bw))
	target.draw_rect(Rect2(gx, by, gw, bh), Color(0.24, 0.68, 0.84, 0.96))
	target.draw_rect(Rect2(gx, by, gw, 1.0), Color(0.64, 0.95, 1.0, 0.96))
	# Zona sempurna emas berdenyut
	var p0: float = clampf(_sweet_center - _gold_half, 0.0, 1.0)
	var p1: float = clampf(_sweet_center + _gold_half, 0.0, 1.0)
	var px: float = bx + roundf(p0 * bw)
	var pw: float = maxf(2.0, roundf((p1 - p0) * bw))
	var pulse: float = 0.5 + 0.5 * sin(t * 10.0)
	var gold_c: Color = Color(1.0, lerpf(0.84, 0.96, pulse), lerpf(0.24, 0.56, pulse), 1.0) if in_gold else Color(0.98, 0.82, 0.26, 1.0)
	target.draw_rect(Rect2(px, by, pw, bh), gold_c)
	target.draw_rect(Rect2(px, by, pw, 1.0), Color(1.0, 0.98, 0.76, 1.0))
	# Jarum penunjuk putih tajam berbingkai hitam
	var cx: float = bx + roundf(cursor_val * (bw - 2.0))
	target.draw_rect(Rect2(cx - 1.0, by - 2.0, 3.0, bh + 4.0), Color(0.08, 0.06, 0.05, 0.98))
	target.draw_rect(Rect2(cx, by - 1.0, 1.0, bh + 2.0), Color(1.0, 1.0, 1.0, 1.0))
	# Telegraf sambaran '!' emas memantul di atas meteran saat jarum masuk zona emas
	if in_gold:
		var ex_y: float = by - 12.0 + roundf(sin(t * 18.0) * 1.5)
		target.draw_rect(Rect2(-2.0, ex_y - 1.0, 4.0, 9.0), Color(0.12, 0.08, 0.06, 0.96))
		target.draw_rect(Rect2(-1.0, ex_y, 2.0, 4.0), Color(1.0, 0.92, 0.34, 1.0))
		target.draw_rect(Rect2(-1.0, ex_y, 2.0, 1.0), Color(1.0, 1.0, 0.86, 1.0))
		target.draw_rect(Rect2(-1.0, ex_y + 5.0, 2.0, 2.0), Color(1.0, 0.84, 0.24, 1.0))
		ExplorationJuiceFx.draw_pixel_star(target, Vector2(-6.0, ex_y + 2.0), 1, Color(1.0, 0.96, 0.64, 0.95))
		ExplorationJuiceFx.draw_pixel_star(target, Vector2(6.0, ex_y + 2.0), 1, Color(1.0, 0.96, 0.64, 0.95))


func _spawn_splash(big: bool = false) -> void:
	if get_parent() != null:
		ExplorationJuiceFx.spawn_water_splash(get_parent(), global_position, big)


func _end_cast(reel: bool) -> void:
	_cast_visual = null
	if is_instance_valid(_fisher) and _fisher is Player:
		var p: Player = _fisher as Player
		if p.activities.active == "kerja_pancing":
			p.activities.end_cast(p, reel)


func _cancel_fishing() -> void:
	_end_cast(false)
	_is_fishing = false
	_catch_pulse = 0.0
	_fisher = null
	z_index = 0
	prompt_key = "prompt_fish"
	queue_redraw()
	if _hud_overlay != null:
		_hud_overlay.queue_redraw()
	_sync_process_state()
	if EventsBus.ref != null:
		EventsBus.ref.interact_prompt_changed.emit(prompt_key, false)


func start_cast(by: Node) -> void:
	HitStop.cancel()
	_is_fishing = true
	_fisher = by as Node2D
	z_index = 12
	_bar_t = _rng.randf_range(0.05, 0.30)
	_bar_speed = _rng.randf_range(1.45, 1.85)
	_sweet_center = _rng.randf_range(0.36, 0.68)
	var focus_mult: float = GameStateStore.ref.meal_fish_focus_mult() if GameStateStore.ref != null else 1.0
	_sweet_half = minf(0.30, 0.17 * focus_mult)
	_gold_half = minf(0.12, 0.06 * focus_mult)
	_session_timer = 0.0
	prompt_key = "prompt_reel"
	_catch_pulse = 0.35
	_refresh_water_mood()
	_sync_process_state()
	queue_redraw()
	if _hud_overlay != null:
		_hud_overlay.queue_redraw()
	_spawn_splash(false)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_footstep(&"water")
	if _fisher != null:
		var dir_to_water: Vector2 = global_position - _fisher.global_position
		if _fisher.has_method("update_facing"):
			_fisher.call("update_facing", dir_to_water)
		if _fisher is Player:
			var p: Player = _fisher as Player
			if p.activities.start(p, "kerja_pancing", false, 1.0, true):
				_cast_visual = p.get_pixel_rig().get_v2_visual()
		var rig_node: Node = _fisher.get("_rig") as Node
		if rig_node != null and rig_node.has_method("face") and rig_node.has_method("play_pose"):
			rig_node.call("face", dir_to_water)
			rig_node.call("play_pose", "fish")
	if EventsBus.ref != null:
		EventsBus.ref.interact_prompt_changed.emit(prompt_key, true)


## Evaluasi tarikan pancing pada posisi jarum `cursor_val` (0..1). Mengembalikan jumlah ikan yang didapat (0, 1, atau 2).
func resolve_reel_at(cursor_val: float) -> int:
	_end_cast(true)
	var gs: GameStateStore = GameStateStore.ref
	var fisher_world: Vector2 = _fisher.global_position if (_fisher != null and is_instance_valid(_fisher)) else (global_position + Vector2(-20.0, 0.0))
	_is_fishing = false
	_fisher = null
	z_index = 0
	prompt_key = "prompt_fish"
	queue_redraw()
	if _hud_overlay != null:
		_hud_overlay.queue_redraw()
	if EventsBus.ref != null:
		EventsBus.ref.interact_prompt_changed.emit(prompt_key, true)
	var diff: float = absf(cursor_val - _sweet_center)
	var is_perfect: bool = diff <= _gold_half
	var is_hit: bool = diff <= _sweet_half or (gs != null and gs.relaxed_mode)
	if not is_hit:
		_catch_pulse = 0.3
		_sync_process_state()
		_spawn_splash(false)
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_footstep(&"water")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_fish_miss"))
		return 0
	var qty: int = 2 if is_perfect else 1
	var sp_info: Dictionary = {}
	var sp_name: String = tr("item_fish_name")
	var sp_cm: int = 0
	var sp_tint: Color = Color(1.0, 0.92, 0.42, 1.0) if is_perfect else Color(0.58, 0.88, 1.0, 1.0)
	var sp_legendary: bool = false
	var is_record: bool = false
	var rid: StringName = _resolve_region_id(gs)
	var eco_note: String = ""
	var water_note: String = ""
	var morgath_recovered: bool = _is_morgath_cleared(gs) and (rid == &"swamp" or rid == &"river")
	_refresh_water_mood()
	if gs != null:
		gs.add_item(&"fish", qty)
		gs.record_fish()
		if is_perfect:
			gs.grant_rewards(0, 5)
		var rolled: Dictionary = AnglerDatabase.roll_species_for_region(rid, is_perfect, _rng)
		var sp_dict: Dictionary = rolled.get("species", {}) as Dictionary
		if not sp_dict.is_empty():
			var sp_id: StringName = sp_dict["id"] as StringName
			sp_cm = int(rolled.get("size_cm", 20))
			var sp_gold: int = int(sp_dict.get("bonus_gold", 0))
			sp_tint = sp_dict.get("tint", sp_tint) as Color
			sp_legendary = bool(sp_dict.get("legendary", false))
			var is_first_sp: bool = not gs.caught_fish_species.has(String(sp_id))
			is_record = gs.record_species_catch(sp_id, sp_cm, sp_gold)
			sp_name = tr(String(sp_dict["name_key"]))
			if is_first_sp:
				gs.grant_rewards(10, 0)
			eco_note = build_catch_ecology_note(sp_id, rid, gs, sp_legendary)
			water_note = get_water_ecology_summary(rid, gs)
			var daily_order: Dictionary = AnglerGuildDatabase.daily_order_for(gs)
			var order_theme: Dictionary = daily_order.get("theme", {}) as Dictionary
			var matches_order: bool = (not daily_order.is_empty()) and (not bool(daily_order.get("done", false))) and (order_theme.get("featured_species", &"") as StringName) == sp_id
			var guild_note: String = AnglerGuildDatabase.order_ecology_note(daily_order.get("id", &"") as StringName) if matches_order else ""
			sp_info = {
				"id": sp_id,
				"name": sp_name,
				"size_cm": sp_cm,
				"is_new": is_first_sp,
				"is_record": is_record,
				"tint": sp_tint,
				"legendary": sp_legendary,
				"region_id": rid,
				"ecology_note": eco_note,
				"water_note": water_note,
				"morgath_water_recovered": morgath_recovered,
				"matches_guild_order": matches_order,
				"guild_order_note": guild_note,
			}
	_last_catch_info = sp_info
	_catch_pulse = 0.95
	_sync_process_state()
	var curio_kind: StringName = roll_curio_bonus(is_perfect)
	if get_parent() != null:
		ExplorationJuiceFx.spawn_fishing_catch_arc(get_parent(), global_position, fisher_world, sp_tint, sp_legendary, curio_kind)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"chest")
	if EventsBus.ref != null:
		var base_msg: String = ""
		var is_new_sp: bool = not sp_info.is_empty() and bool(sp_info.get("is_new", false))
		if is_new_sp:
			base_msg = tr("msg_fish_new_species") % [sp_name, sp_cm]
		elif not sp_info.is_empty() and is_record:
			base_msg = tr("msg_fish_new_record") % [sp_name, sp_cm]
		else:
			base_msg = tr("msg_fish_perfect") if is_perfect else tr("msg_fish_caught")
		var sp_caught_id: StringName = sp_info.get("id", &"") as StringName
		var show_recovery_once: bool = morgath_recovered and not _announced_water_recovery
		var show_eco: bool = is_new_sp or sp_legendary or show_recovery_once or (is_record and sp_caught_id == &"snapper_coast")
		if show_recovery_once:
			_announced_water_recovery = true
		if show_eco and not eco_note.is_empty():
			EventsBus.ref.notification_requested.emit("%s\n%s" % [base_msg, eco_note])
		else:
			EventsBus.ref.notification_requested.emit(base_msg)
	var pop_txt: String = ("+%d %s (%dcm)!" % [qty, sp_name, sp_cm]) if sp_cm > 0 else (("+" + str(qty) + " " + tr("item_fish_name") + "!") if is_perfect else ("+1 " + tr("item_fish_name")))
	var pop_col: Color = Color(1.0, 0.88, 0.36) if (is_perfect or sp_legendary) else Color(0.55, 0.88, 1.0)
	if get_parent() != null and DisplayServer.get_name() != "headless":
		DamageNumber.spawn(get_parent(), position + Vector2(0.0, -14.0), pop_txt, pop_col)
	return qty


## Peluang curio langka saat memancing (Botol Pesan Lore, Koin Kuno, atau Pecahan Kristal Air).
## Mengembalikan jenis curio yang didapat ("bottle", "ancient_coin", "water_shard", atau "none").
func roll_curio_bonus(is_perfect: bool, forced_roll: float = -1.0) -> StringName:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return &"none"
	var chance: float = 0.24 if is_perfect else 0.08
	var r: float = forced_roll if forced_roll >= 0.0 else _rng.randf()
	if r >= chance:
		return &"none"
	var norm: float = r / maxf(0.001, chance)
	if norm < 0.42:
		var chosen_key: String = CURIO_BOTTLE_KEYS[0]
		for k: String in CURIO_BOTTLE_KEYS:
			if not bool(gs.flags.get(k, false)):
				chosen_key = k
				break
		var first_find: bool = not bool(gs.flags.get(chosen_key, false))
		gs.flags[chosen_key] = true
		if first_find:
			gs.grant_rewards(15, 0)
		if get_parent() != null and DisplayServer.get_name() != "headless":
			DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -20.0), tr("msg_curio_bottle_pop"), Color(0.62, 0.94, 1.0))
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_curio_bottle_found"))
			if DisplayServer.get_name() != "headless":
				var dlg: DialogueData = DialogueData.new()
				dlg.id = StringName(chosen_key)
				dlg.speaker_key = "ui_curio_bottle_title"
				dlg.line_keys = PackedStringArray([chosen_key])
				DialogueBox.pending_sheet = null
				DialogueBox.pending_portrait_rect = Rect2()
				DialogueBox.pending_activity = ""
				EventsBus.ref.dialogue_requested.emit(dlg)
		return &"bottle"
	if norm < 0.74:
		gs.grant_rewards(0, 18)
		if get_parent() != null and DisplayServer.get_name() != "headless":
			DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -20.0), "+18 G!", Color(1.0, 0.88, 0.34))
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_curio_coin_found"))
		return &"ancient_coin"
	gs.add_item(&"shard", 1)
	if get_parent() != null and DisplayServer.get_name() != "headless":
		DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -20.0), "+1 %s" % ItemDatabase.display_name(&"shard"), Color(0.76, 0.86, 1.0))
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_curio_shard_found"))
	return &"water_shard"


func interact(by: Node) -> void:
	if DisplayServer.get_name() == "headless" and not _is_fishing and by == null:
		resolve_reel_at(_sweet_center)
		return
	if not _is_fishing:
		start_cast(by)
	else:
		resolve_reel_at(get_cursor_ratio())

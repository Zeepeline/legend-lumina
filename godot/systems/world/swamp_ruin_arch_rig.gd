class_name SwampRuinArchRig
extends Node2D
## Pengendali visual & atmosfer 3-layer untuk Gapura Reruntuhan Menara Aurel (`swamp_ruin_arch.tscn`):
## 1) `BaseSprite` (z=-1): undakan & pelataran altar batu retak yang dapat diinjak pemain.
## 2) `Body` (Y-Sorted StaticBody2D): kedua pilar menara kiri & kanan (lorong tengah terbuka 72 px).
## 3) `TopFade` (z=4): lengkungan batu patah bagian atas yang memudar ke 32% saat pemain melintas
##    di bawah atau di belakang gapura (`TopFadeArea`), serta pendar rune & lumut reaktif `boss_witch`.
## Pemulihan halus pasca `boss_witch`: cahaya rune & lumut perlahan bergeser dari ungu pekat gelisah
## menuju pendar tenang kebiruan dan hijau muda (~5 dtk, selaras `SwampAtmosphereRig`).
## Mematuhi standar performa Android R14 (15 FPS, VisibleOnScreenNotifier2D, 0 draw_circle, 0 alokasi di _draw).

const TOP_FADE_ALPHA: float = 0.32
const REDRAW_STEP: float = 0.066
const RESTORE_SPEED: float = 0.2

@export var pillar_rune_positions: PackedVector2Array = PackedVector2Array([
	Vector2(-56.0, -70.0),
	Vector2(56.0, -70.0),
])
@export var crystal_positions: PackedVector2Array = PackedVector2Array([
	Vector2(-38.0, -36.0),
	Vector2(38.0, -36.0),
])
@export var moss_glow_positions: PackedVector2Array = PackedVector2Array([
	Vector2(-44.0, -96.0),
	Vector2(44.0, -96.0),
	Vector2(-24.0, -110.0),
	Vector2(24.0, -110.0),
])

var _top_sprite: Sprite2D = null
var _top_fade_area: Area2D = null
var _notifier: VisibleOnScreenNotifier2D = null
var _glow_layer: _ArchNightGlowLayer = null
var _fade_tween: Tween = null
var _top_faded: bool = false
var _bodies_behind: Array[Node] = []
var _night_strength: float = 0.0
var _morgath_cleared: bool = false
var _restore_k: float = 0.0
var _frame_accum: float = 0.0
var _on_screen: bool = true
var _high_quality: bool = true


class _ArchNightGlowLayer extends Node2D:
	var phase: float = 0.0
	var strength: float = 0.0
	var cleared: bool = false
	var restore_k: float = 0.0
	var rune_positions: PackedVector2Array = PackedVector2Array()
	var crystal_pts: PackedVector2Array = PackedVector2Array()
	var moss_pts: PackedVector2Array = PackedVector2Array()

	func _draw_soft_glow(center: Vector2, rx: float, ry: float, col: Color, alpha_scale: float) -> void:
		if alpha_scale <= 0.005 or rx <= 1.0:
			return
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, rx, ry, Color(col.r, col.g, col.b, 0.08 * alpha_scale))
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, rx * 0.65, ry * 0.65, Color(col.r, col.g, col.b, 0.14 * alpha_scale))
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, rx * 0.35, ry * 0.35, Color(col.r, col.g, col.b, 0.24 * alpha_scale))

	func _draw() -> void:
		var rk: float = restore_k
		var corrupt_k: float = 1.0 - rk
		var k: float = lerpf(0.28, 0.22, rk) + strength * lerpf(0.72, 0.62, rk)
		# Rune pilar: ungu pekat menakutkan -> biru-toska tenang pasca boss_witch
		var rune_col: Color = Color(0.70, 0.26, 0.98).lerp(Color(0.44, 0.90, 0.86), rk)
		# Lumut & kristal pangkal: ungu keruh -> hijau muda segar yang teduh
		var moss_col: Color = Color(0.66, 0.32, 0.92).lerp(Color(0.54, 0.96, 0.74), rk)
		var pulse_spd: float = lerpf(3.3, 1.6, rk)
		var jitter: float = corrupt_k * 0.09 * sin(phase * 7.1)
		var pulse: float = clampf(lerpf(0.86, 0.93, rk) + lerpf(0.14, 0.07, rk) * sin(phase * pulse_spd) + jitter, 0.68, 1.10)

		for rp: Vector2 in rune_positions:
			_draw_soft_glow(rp, 15.0, 22.0, rune_col, k * pulse)
		for cp: Vector2 in crystal_pts:
			_draw_soft_glow(cp, 14.0, 14.0, moss_col, k * pulse * 0.92)
		# Pendar lumut halus sepanjang lengkungan batu patah + spora tenang 1-px
		for mi: int in moss_pts.size():
			var mp: Vector2 = moss_pts[mi]
			var m_pulse: float = 0.86 + 0.14 * sin(phase * 1.4 + float(mi) * 1.5)
			_draw_soft_glow(mp, 10.0, 8.0, moss_col, (0.18 + strength * 0.56) * m_pulse * lerpf(0.65, 0.90, rk))
			var drift_t: float = fmod(phase * lerpf(0.32, 0.20, rk) + float(mi) * 0.25, 1.0)
			var mx: float = roundf(mp.x + sin(drift_t * TAU + float(mi)) * 2.0)
			var my: float = roundf(mp.y - drift_t * 10.0)
			var ma: float = sin(drift_t * PI) * (0.36 + strength * 0.42)
			draw_rect(Rect2(mx, my, 1.0, 1.0), Color(moss_col.r, moss_col.g, moss_col.b, ma))


static func _is_swamp_restored() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return false
	return bool(gs.get_flag(&"boss_witch", false)) or bool(gs.get_flag(&"boss_morgath", false))


func _ready() -> void:
	y_sort_enabled = true
	_top_sprite = get_node_or_null(^"TopFade") as Sprite2D
	_top_fade_area = get_node_or_null(^"TopFadeArea") as Area2D
	_notifier = get_node_or_null(^"VisibleOnScreenNotifier2D") as VisibleOnScreenNotifier2D

	if _top_fade_area != null:
		if not _top_fade_area.body_entered.is_connected(_on_top_area_entered):
			_top_fade_area.body_entered.connect(_on_top_area_entered)
		if not _top_fade_area.body_exited.is_connected(_on_top_area_exited):
			_top_fade_area.body_exited.connect(_on_top_area_exited)

	if _notifier != null:
		if not _notifier.screen_entered.is_connected(_on_screen_entered):
			_notifier.screen_entered.connect(_on_screen_entered)
		if not _notifier.screen_exited.is_connected(_on_screen_exited):
			_notifier.screen_exited.connect(_on_screen_exited)
	_on_screen = true

	_morgath_cleared = _is_swamp_restored()
	_restore_k = 1.0 if _morgath_cleared else 0.0
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high

	_glow_layer = _ArchNightGlowLayer.new()
	_glow_layer.name = "ArchNightGlow"
	_glow_layer.z_index = 5
	_glow_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_glow_layer.material = NightLightFx.additive_light_material()
	_glow_layer.rune_positions = pillar_rune_positions
	_glow_layer.crystal_pts = crystal_positions
	_glow_layer.moss_pts = moss_glow_positions
	add_child(_glow_layer)

	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if not EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)

	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 12.0
	_update_visual_state(hour)
	_sync_process_state()


func _exit_tree() -> void:
	if _top_fade_area != null:
		if _top_fade_area.body_entered.is_connected(_on_top_area_entered):
			_top_fade_area.body_entered.disconnect(_on_top_area_entered)
		if _top_fade_area.body_exited.is_connected(_on_top_area_exited):
			_top_fade_area.body_exited.disconnect(_on_top_area_exited)
	if _notifier != null:
		if _notifier.screen_entered.is_connected(_on_screen_entered):
			_notifier.screen_entered.disconnect(_on_screen_entered)
		if _notifier.screen_exited.is_connected(_on_screen_exited):
			_notifier.screen_exited.disconnect(_on_screen_exited)
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.disconnect(_on_enemy_defeated)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null
	_bodies_behind.clear()


func is_top_faded() -> bool:
	return _top_faded


func get_restore_ratio() -> float:
	return _restore_k


func _on_screen_entered() -> void:
	_on_screen = true
	_sync_process_state()


func _on_screen_exited() -> void:
	if DisplayServer.get_name() == "headless":
		_on_screen = true
		return
	_on_screen = false
	_sync_process_state()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	if not _high_quality:
		_morgath_cleared = _is_swamp_restored()
		_restore_k = 1.0 if _morgath_cleared else 0.0
	_sync_process_state()
	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 12.0
	_update_visual_state(hour)


func _on_enemy_defeated(_enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	if not is_processing():
		_morgath_cleared = _is_swamp_restored()
		_restore_k = 1.0 if _morgath_cleared else 0.0
		var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 12.0
		_update_visual_state(hour)


func _sync_process_state() -> void:
	var eff_on_screen: bool = DisplayServer.get_name() == "headless" or _on_screen
	set_process(_high_quality and eff_on_screen)


func _on_time_changed(hour: float) -> void:
	_update_visual_state(hour)


func _update_visual_state(hour: float) -> void:
	_night_strength = NightLightFx.night_factor(hour)
	_morgath_cleared = _is_swamp_restored()
	if not is_processing():
		_restore_k = 1.0 if _morgath_cleared else 0.0
	if _glow_layer != null:
		_glow_layer.strength = _night_strength
		_glow_layer.cleared = _restore_k >= 0.5
		_glow_layer.restore_k = _restore_k
		_glow_layer.queue_redraw()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if (not _on_screen and DisplayServer.get_name() != "headless") or _glow_layer == null:
		return
	var target_k: float = 1.0 if _is_swamp_restored() else 0.0
	_restore_k = move_toward(_restore_k, target_k, delta * RESTORE_SPEED)
	_morgath_cleared = _restore_k >= 0.5
	_frame_accum += delta
	if _frame_accum < REDRAW_STEP:
		return
	_glow_layer.phase = fmod(_glow_layer.phase + _frame_accum, 3600.0)
	_frame_accum = 0.0
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		_glow_layer.strength = NightLightFx.night_factor(gs.world_hour)
	_glow_layer.cleared = _morgath_cleared
	_glow_layer.restore_k = _restore_k
	_glow_layer.queue_redraw()


func _on_top_area_entered(body: Node) -> void:
	if body == null or not body.is_in_group(&"player"):
		return
	if not _bodies_behind.has(body):
		_bodies_behind.append(body)
	_set_top_faded(true)


func _on_top_area_exited(body: Node) -> void:
	if body != null:
		_bodies_behind.erase(body)
	if _bodies_behind.is_empty():
		_set_top_faded(false)


func _set_top_faded(faded: bool) -> void:
	if _top_faded == faded:
		return
	_top_faded = faded
	if _top_sprite == null:
		return
	var target_a: float = TOP_FADE_ALPHA if faded else 1.0
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if not is_inside_tree():
		_top_sprite.modulate.a = target_a
		return
	_fade_tween = create_tween()
	_fade_tween.tween_property(_top_sprite, ^"modulate:a", target_a, 0.16)

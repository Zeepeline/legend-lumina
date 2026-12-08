class_name FounderStatueRig
extends Node2D
## Pengendali visual & atmosfer Monumen Patung Pendiri Akademi Lumina (`city_founder_statue.tscn`):
## 1) Memudarkan bagian atas patung (`TopFade` -> 0.35) saat pemain melintas di belakang monumen.
## 2) Menampilkan lapisan cahaya malam (`_NightGlowLayer`) pada Tongkat Kristal & 4 Lentera Sudut
##    dengan polling hemat 15 FPS, culling `VisibleOnScreenNotifier2D`, serta nol kebocoran sinyal.

const TOP_FADE_ALPHA: float = 0.35
const STAFF_CRYSTAL_POS: Vector2 = Vector2(-21.0, -196.0)
const LANTERN_POSITIONS: Array[Vector2] = [
	Vector2(-44.0, -109.0),
	Vector2(49.0, -117.0),
	Vector2(-43.0, -66.0),
	Vector2(42.0, -72.0),
]

var _top_sprite: Sprite2D = null
var _top_fade_area: Area2D = null
var _notifier: VisibleOnScreenNotifier2D = null
var _glow_layer: _FounderNightGlowLayer = null
var _fade_tween: Tween = null
var _top_faded: bool = false
var _bodies_behind: Array[Node] = []
var _night_strength: float = 0.0
var _frame_accum: float = 0.0
var _on_screen: bool = true


class _FounderNightGlowLayer:
	extends Node2D

	var phase: float = 0.0
	var strength: float = 0.0

	func _draw_soft_poly_halo(center: Vector2, radius: float, col: Color, alpha_scale: float) -> void:
		if alpha_scale <= 0.005 or radius <= 1.0:
			return
		var rings: Array[Vector2] = [
			Vector2(1.0, 0.22),
			Vector2(0.68, 0.36),
			Vector2(0.38, 0.56),
		]
		var segs: int = 16
		for ring_spec: Vector2 in rings:
			var r_now: float = radius * ring_spec.x
			var pts: PackedVector2Array = PackedVector2Array()
			for si: int in segs:
				var ang: float = TAU * float(si) / float(segs)
				pts.append(center + Vector2(cos(ang) * r_now, sin(ang) * r_now * 0.88))
			var c_ring: Color = Color(col.r, col.g, col.b, ring_spec.y * alpha_scale)
			draw_colored_polygon(pts, c_ring)

	func _draw() -> void:
		if strength <= 0.01:
			return
		var pulse_crys: float = 0.90 + 0.10 * sin(phase * 2.1)
		_draw_soft_poly_halo(
			STAFF_CRYSTAL_POS,
			34.0,
			Color(0.49, 0.91, 1.0, 1.0),
			strength * 0.62 * pulse_crys
		)
		_draw_soft_poly_halo(
			STAFF_CRYSTAL_POS + Vector2(14.0, 18.0),
			22.0,
			Color(0.62, 0.93, 1.0, 1.0),
			strength * 0.20 * pulse_crys
		)
		for li: int in LANTERN_POSITIONS.size():
			var lpos: Vector2 = LANTERN_POSITIONS[li]
			var pulse_l: float = 0.92 + 0.08 * sin(phase * 1.7 + float(li) * 1.3)
			_draw_soft_poly_halo(lpos, 21.0, Color(1.0, 0.82, 0.43, 1.0), strength * 0.54 * pulse_l)
		var mote_offsets: Array[Vector2] = [
			Vector2(-22.0, 8.0),
			Vector2(36.0, 18.0),
			Vector2(-12.0, 108.0),
			Vector2(38.0, 104.0),
			Vector2(0.0, 152.0),
		]
		for mi: int in mote_offsets.size():
			var mp: Vector2 = STAFF_CRYSTAL_POS + mote_offsets[mi]
			mp.y += sin(phase * 1.5 + float(mi) * 1.7) * 2.5
			var alpha_m: float = strength * (0.55 + 0.35 * sin(phase * 2.4 + float(mi)))
			var is_cyan: bool = (mi == 0 or mi == 3)
			var mcol: Color = Color(0.73, 0.97, 1.0, alpha_m) if is_cyan else Color(1.0, 0.92, 0.58, alpha_m)
			draw_rect(Rect2(mp - Vector2(1.0, 1.0), Vector2(2.0, 2.0)), mcol)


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

	_glow_layer = _FounderNightGlowLayer.new()
	_glow_layer.name = "FounderNightGlow"
	_glow_layer.z_index = 3
	var mat: CanvasItemMaterial = CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow_layer.material = mat
	add_child(_glow_layer)

	if EventsBus.ref != null and not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
		EventsBus.ref.time_of_day_changed.connect(_on_time_changed)

	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 12.0
	_update_night_strength(hour)
	set_process(DisplayServer.get_name() != "headless")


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
	if EventsBus.ref != null and EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
		EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null
	_bodies_behind.clear()


func _process(delta: float) -> void:
	if not _on_screen or _night_strength <= 0.01 or _glow_layer == null:
		return
	_frame_accum += delta
	if _frame_accum < 1.0 / 15.0:
		return
	_glow_layer.phase += _frame_accum
	_frame_accum = 0.0
	_glow_layer.queue_redraw()


func _on_screen_entered() -> void:
	_on_screen = true


func _on_screen_exited() -> void:
	_on_screen = false


func _on_time_changed(hour: float) -> void:
	_update_night_strength(hour)


func set_preview_hour(hour: float) -> void:
	_update_night_strength(hour)


func get_night_glow_alpha() -> float:
	return _night_strength


func is_top_faded() -> bool:
	return _top_faded


func _update_night_strength(hour: float) -> void:
	if hour >= 19.0 or hour < 5.2:
		_night_strength = 1.0
	elif hour >= 17.0:
		_night_strength = clampf((hour - 17.0) / 2.0, 0.0, 1.0)
	elif hour >= 5.2 and hour < 6.5:
		_night_strength = clampf(1.0 - (hour - 5.2) / 1.3, 0.0, 1.0)
	else:
		_night_strength = 0.0
	if _glow_layer != null:
		_glow_layer.strength = _night_strength
		_glow_layer.visible = _night_strength > 0.01
		_glow_layer.queue_redraw()


func _is_player_body(body: Node) -> bool:
	if body == null:
		return false
	return body.is_in_group(&"player") or body.is_in_group("player") or body.name == &"Player"


func _on_top_area_entered(body: Node) -> void:
	if not _is_player_body(body):
		return
	if not _bodies_behind.has(body):
		_bodies_behind.append(body)
	_apply_top_fade(true)


func _on_top_area_exited(body: Node) -> void:
	_bodies_behind.erase(body)
	if _bodies_behind.is_empty():
		_apply_top_fade(false)


func _apply_top_fade(faded: bool) -> void:
	if _top_faded == faded:
		return
	_top_faded = faded
	if _top_sprite == null:
		return
	var target_alpha: float = TOP_FADE_ALPHA if faded else 1.0
	if not is_inside_tree() or DisplayServer.get_name() == "headless":
		_top_sprite.modulate.a = target_alpha
		return
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(_top_sprite, "modulate:a", target_alpha, 0.16)

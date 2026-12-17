class_name BoatActor
extends Node2D
## Aktor perahu / sekoci dayung 3 arah (bawah, atas, samping-cermin) untuk jalur Sungai Senja & Teluk.
## Lembar `boat_trade_sheet.png` (256×192, sel 64×64):
## - Baris 0: south | Baris 1: north | Baris 2: west (east memakai flip_h = true)
## - Kolom 0..1: perahu kosong (2 frame dayung)
## - Kolom 2..3: perahu bermuatan kargo (2 frame dayung)

const BOAT_SHEET: Texture2D = preload("res://assets/art/transport/boat_trade_sheet.png")
const CELL_SIZE: float = 64.0
const ROW_FRAME_INTERVAL: float = 0.42
const ROW_REDRAW_INTERVAL: float = 0.05
const IDLE_REDRAW_INTERVAL: float = 0.125
const TIME_ROLLOVER_SECONDS: float = 3600.0
const ELLIPSE_SEGS: int = 16
const SHADOW_OUTER_COLOR: Color = Color(0.03, 0.13, 0.22, 0.30)
const SHADOW_INNER_COLOR: Color = Color(0.02, 0.08, 0.15, 0.22)
const WAKE_FOAM_COLOR: Color = Color(0.84, 0.96, 1.0, 0.36)
const DISRUPTED_TINT: Color = Color(1.0, 0.90, 0.80, 1.0)
const LANTERN_GLOW_COLOR: Color = Color(1.0, 0.72, 0.30, 0.48)
const LANTERN_GLOW_SCALE: Vector2 = Vector2(0.38, 0.30)


## Titik sumbu lentera piksel tajam (tetap terlihat di malam hari meskipun halo aditif mati di Mode Hemat).
class BoatLanternWick extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(-2.0, -2.0, 4.0, 4.0), Color(1.0, 0.72, 0.28, 0.56))
		draw_rect(Rect2(-1.0, -1.0, 2.0, 2.0), Color(1.0, 0.96, 0.76, 0.98))


@export var fleet_id: StringName = &""
@export var boat_name: String = ""
@export var loaded: bool = true
@export var is_moving: bool = true
@export var facing_dir: Vector2 = Vector2.DOWN

var _sprite: Sprite2D = null
var _lantern_wick: BoatLanternWick = null
var _lantern_glow: Sprite2D = null
var _lantern_poll_timer: float = 0.0
var _lantern_base_pos: Vector2 = Vector2(0.0, 3.0)
var _last_lantern_hour: float = -99.0
var _high_quality: bool = true
var _ready_done: bool = false
var _row: int = 0
var _flip_h: bool = false
var _row_frame: int = 0
var _row_timer: float = 0.0
var _row_redraw_timer: float = 0.0
var _idle_redraw_timer: float = 0.0
var _t: float = 0.0
var _disrupted: bool = false
var _unit_circle: PackedVector2Array = PackedVector2Array()
var _outer_shadow_pts: PackedVector2Array = PackedVector2Array()
var _inner_shadow_pts: PackedVector2Array = PackedVector2Array()
var _wake_pts: PackedVector2Array = PackedVector2Array()


func _enter_tree() -> void:
	if _ready_done:
		_connect_events()
		_update_lantern_glow()


func _ready() -> void:
	_ensure_ellipse_buffers()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite = Sprite2D.new()
	_sprite.name = "BoatSprite"
	_sprite.texture = BOAT_SHEET
	_sprite.region_enabled = true
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.centered = true
	_sprite.offset = Vector2(0.0, -8.0)
	add_child(_sprite)
	_lantern_wick = BoatLanternWick.new()
	_lantern_wick.name = "LanternWick"
	_lantern_wick.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_lantern_wick.material = NightLightFx.unshaded_material()
	_lantern_wick.z_index = 1
	_lantern_wick.visible = false
	add_child(_lantern_wick)
	_lantern_glow = Sprite2D.new()
	_lantern_glow.name = "LanternGlow"
	_lantern_glow.texture = NightLightFx.radial_light_texture()
	_lantern_glow.material = NightLightFx.additive_light_material()
	_lantern_glow.centered = true
	_lantern_glow.scale = LANTERN_GLOW_SCALE
	_lantern_glow.modulate = LANTERN_GLOW_COLOR
	_lantern_glow.z_index = 1
	_lantern_glow.visible = false
	add_child(_lantern_glow)
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_connect_events()
	face(facing_dir)
	set_disrupted(_disrupted)
	_apply_region()
	_update_lantern_glow()
	queue_redraw()
	_ready_done = true


func _exit_tree() -> void:
	_disconnect_events()


func _connect_events() -> void:
	if EventsBus.ref == null:
		return
	if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_of_day_changed):
		EventsBus.ref.time_of_day_changed.connect(_on_time_of_day_changed)
	if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
		EventsBus.ref.visual_quality_changed.connect(_on_visual_quality_changed)


func _disconnect_events() -> void:
	if EventsBus.ref == null:
		return
	if EventsBus.ref.time_of_day_changed.is_connected(_on_time_of_day_changed):
		EventsBus.ref.time_of_day_changed.disconnect(_on_time_of_day_changed)
	if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
		EventsBus.ref.visual_quality_changed.disconnect(_on_visual_quality_changed)


func _on_time_of_day_changed(hour: float) -> void:
	_update_lantern_glow(hour)


func _on_visual_quality_changed(high: bool) -> void:
	_high_quality = high
	_update_lantern_glow()


func face(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		return
	facing_dir = dir.normalized()
	var prev_row: int = _row
	var prev_flip: bool = _flip_h
	if absf(facing_dir.x) >= absf(facing_dir.y):
		_row = 2
		_flip_h = facing_dir.x > 0.0
	elif facing_dir.y < 0.0:
		_row = 1
		_flip_h = false
	else:
		_row = 0
		_flip_h = false
	_apply_region()
	_sync_lantern_position()
	if prev_row != _row or prev_flip != _flip_h:
		queue_redraw()


func set_loaded(val: bool) -> void:
	if loaded == val:
		return
	loaded = val
	_apply_region()


func set_moving(val: bool) -> void:
	if is_moving == val:
		return
	is_moving = val
	if not is_moving:
		_row_frame = 0
		_row_timer = 0.0
		_row_redraw_timer = 0.0
		_apply_region()
	queue_redraw()


func set_disrupted(val: bool) -> void:
	_disrupted = val
	if _disrupted:
		_row_frame = 0
		_row_timer = 0.0
		_row_redraw_timer = 0.0
	if _sprite != null:
		_sprite.modulate = DISRUPTED_TINT if _disrupted else Color.WHITE
	_apply_region()
	queue_redraw()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_t = fmod(_t + delta, TIME_ROLLOVER_SECONDS)
	if _sprite == null:
		return
	var actively_rowing: bool = is_moving and not _disrupted
	if actively_rowing:
		_idle_redraw_timer = 0.0
		_row_timer += delta
		var frame_changed: bool = false
		if _row_timer >= ROW_FRAME_INTERVAL:
			_row_timer = fmod(_row_timer, ROW_FRAME_INTERVAL)
			_row_frame = 1 - _row_frame
			_apply_region()
			frame_changed = true
		_row_redraw_timer += delta
		if _row_redraw_timer >= ROW_REDRAW_INTERVAL or frame_changed:
			if _row_redraw_timer >= ROW_REDRAW_INTERVAL:
				_row_redraw_timer = fmod(_row_redraw_timer, ROW_REDRAW_INTERVAL)
			_sprite.position.y = sin(_t * 2.2) * 0.35
			_sync_lantern_bob()
			queue_redraw()
	else:
		_row_redraw_timer = 0.0
		if _row_frame != 0:
			_row_frame = 0
			_apply_region()
		_idle_redraw_timer -= delta
		if _idle_redraw_timer <= 0.0:
			_idle_redraw_timer = IDLE_REDRAW_INTERVAL
			_sprite.position.y = sin(_t * 2.2) * 0.9
			_sync_lantern_bob()
			queue_redraw()

	_lantern_poll_timer -= delta
	var gs: GameStateStore = GameStateStore.ref
	var cur_hour: float = gs.world_hour if gs != null else -99.0
	var hour_jumped: bool = is_finite(cur_hour) and absf(cur_hour - _last_lantern_hour) >= 0.5
	if _lantern_poll_timer <= 0.0 or hour_jumped:
		_lantern_poll_timer = IDLE_REDRAW_INTERVAL
		_update_lantern_glow()
	else:
		_sync_lantern_bob()


func _sync_lantern_bob() -> void:
	var bob_y: float = _sprite.position.y if _sprite != null else 0.0
	var target_pos: Vector2 = Vector2(_lantern_base_pos.x, _lantern_base_pos.y + bob_y)
	if _lantern_wick != null and _lantern_wick.visible:
		_lantern_wick.position = target_pos
	if _lantern_glow != null and _lantern_glow.visible:
		_lantern_glow.position = target_pos


func _sync_lantern_position() -> void:
	if _row == 2:
		_lantern_base_pos = Vector2(12.0 if _flip_h else -12.0, -7.0)
	elif _row == 1:
		_lantern_base_pos = Vector2(0.0, -15.0)
	else:
		_lantern_base_pos = Vector2(0.0, 3.0)
	var bob_y: float = _sprite.position.y if _sprite != null else 0.0
	var target_pos: Vector2 = Vector2(_lantern_base_pos.x, _lantern_base_pos.y + bob_y)
	if _lantern_wick != null:
		_lantern_wick.position = target_pos
	if _lantern_glow != null:
		_lantern_glow.position = target_pos


func _update_lantern_glow(override_hour: float = NAN) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var raw_hour: float = override_hour
	if not is_finite(raw_hour) and gs != null and is_finite(gs.world_hour):
		raw_hour = gs.world_hour
	var show_lantern: bool = false
	if is_finite(raw_hour):
		_last_lantern_hour = raw_hour
		var h: float = fposmod(raw_hour, 24.0)
		show_lantern = h >= 17.5 or h < 6.0
	else:
		_last_lantern_hour = -99.0
	var bob_y: float = _sprite.position.y if _sprite != null else 0.0
	var target_pos: Vector2 = Vector2(_lantern_base_pos.x, _lantern_base_pos.y + bob_y)
	if _lantern_wick != null:
		_lantern_wick.visible = show_lantern
		if show_lantern:
			_lantern_wick.position = target_pos
	if _lantern_glow != null:
		_lantern_glow.visible = show_lantern and _high_quality
		if _lantern_glow.visible:
			_lantern_glow.modulate = LANTERN_GLOW_COLOR
			_lantern_glow.position = target_pos


func _apply_region() -> void:
	if _sprite == null:
		return
	var base_col: int = 2 if loaded else 0
	var col: int = base_col + (_row_frame if (is_moving and not _disrupted) else 0)
	_sprite.region_rect = Rect2(float(col) * CELL_SIZE, float(_row) * CELL_SIZE, CELL_SIZE, CELL_SIZE)
	_sprite.flip_h = _flip_h


func _ensure_ellipse_buffers() -> void:
	if _unit_circle.size() == ELLIPSE_SEGS:
		return
	_unit_circle.resize(ELLIPSE_SEGS)
	_outer_shadow_pts.resize(ELLIPSE_SEGS)
	_inner_shadow_pts.resize(ELLIPSE_SEGS)
	_wake_pts.resize(ELLIPSE_SEGS)
	for i: int in ELLIPSE_SEGS:
		var ang: float = TAU * float(i) / float(ELLIPSE_SEGS)
		_unit_circle[i] = Vector2(cos(ang), sin(ang))


func _draw() -> void:
	_ensure_ellipse_buffers()
	# Bayangan air elips tipis di bawah lambung perahu (selaras orientasi horizontal vs vertikal)
	var is_side: bool = (_row == 2)
	var rx: float = 23.0 if is_side else 13.0
	var ry: float = 8.0 if is_side else 18.0
	var bob_scale: float = 1.0 + sin(_t * 2.2) * 0.03
	var center: Vector2 = Vector2(0.0, 3.0 if is_side else 1.0)
	_draw_water_ellipse(_outer_shadow_pts, center, rx * bob_scale, ry * bob_scale, SHADOW_OUTER_COLOR)
	_draw_water_ellipse(_inner_shadow_pts, center + Vector2(0.0, -1.0), rx * 0.72 * bob_scale, ry * 0.72 * bob_scale, SHADOW_INNER_COLOR)

	# Riak tipis di buritan saat sedang mendayung
	if is_moving and not _disrupted:
		var pulse: float = fmod(_t * 1.4, 1.0)
		var wake_alpha: float = (1.0 - pulse) * WAKE_FOAM_COLOR.a
		var wake_col: Color = Color(WAKE_FOAM_COLOR.r, WAKE_FOAM_COLOR.g, WAKE_FOAM_COLOR.b, wake_alpha)
		var stern_offset: Vector2 = -facing_dir.normalized() * (22.0 if is_side else 20.0)
		var wake_pos: Vector2 = center + stern_offset * (0.85 + pulse * 0.35)
		var wake_rx: float = lerpf(4.0, 9.0, pulse)
		var wake_ry: float = lerpf(2.0, 4.5, pulse)
		_draw_water_ellipse(_wake_pts, wake_pos, wake_rx, wake_ry, wake_col)


func _draw_water_ellipse(buf: PackedVector2Array, center: Vector2, rx: float, ry: float, col: Color) -> void:
	for i: int in ELLIPSE_SEGS:
		var u: Vector2 = _unit_circle[i]
		buf[i] = Vector2(center.x + u.x * rx, center.y + u.y * ry)
	draw_colored_polygon(buf, col)

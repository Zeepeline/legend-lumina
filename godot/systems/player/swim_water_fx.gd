class_name SwimWaterFx
extends Node2D
## Cincin riak oval pixel-snapped di sekeliling karakter saat mengapung, berenang, & awal memanjat.
## Nonaktif total (`visible = false`, `set_process(false)`) ketika berada di darat.

const RING_CENTER: Vector2 = Vector2(0.0, -10.5)
const REDRAW_STEP: float = 0.05
const OVAL_STEPS: int = 64

static var _unit_cos: PackedFloat32Array = PackedFloat32Array()
static var _unit_sin: PackedFloat32Array = PackedFloat32Array()

var _active: bool = false
var _moving: bool = false
var _phase: float = 0.0
var _redraw_accum: float = 0.0
var _ring_color: Color = Color(0.84, 0.96, 1.0, 0.78)
var _foam_color: Color = Color(0.96, 1.0, 1.0, 0.90)


static func _ensure_trig_tables() -> void:
	if _unit_cos.size() == OVAL_STEPS and _unit_sin.size() == OVAL_STEPS:
		return
	_unit_cos.resize(OVAL_STEPS)
	_unit_sin.resize(OVAL_STEPS)
	for i: int in OVAL_STEPS:
		var a: float = (float(i) / float(OVAL_STEPS)) * TAU
		_unit_cos[i] = cos(a)
		_unit_sin[i] = sin(a)


static func _sample_unit_sin(angle_rad: float) -> float:
	_ensure_trig_tables()
	var norm: float = (fposmod(angle_rad, TAU) / TAU) * float(OVAL_STEPS)
	var base_f: float = floorf(norm)
	var i0: int = int(base_f) % OVAL_STEPS
	var i1: int = (i0 + 1) % OVAL_STEPS
	return lerpf(_unit_sin[i0], _unit_sin[i1], norm - base_f)


func _ready() -> void:
	_ensure_trig_tables()
	z_index = -1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false
	set_process(false)


func set_water_state(
	active: bool,
	moving: bool = false,
	ring_col: Color = Color(0.84, 0.96, 1.0, 0.78),
	foam_col: Color = Color(0.96, 1.0, 1.0, 0.90)
) -> void:
	_active = active
	_moving = moving
	_ring_color = ring_col
	_foam_color = foam_col
	_redraw_accum = 0.0
	visible = active
	set_process(active and DisplayServer.get_name() != "headless")
	if active:
		queue_redraw()


func _process(delta: float) -> void:
	if not _active or not is_finite(delta) or delta <= 0.0:
		return
	var speed: float = 4.2 if _moving else 2.2
	_phase = fmod(_phase + delta * speed, TAU)
	_redraw_accum += delta
	if _redraw_accum >= REDRAW_STEP:
		_redraw_accum = fmod(_redraw_accum, REDRAW_STEP)
		queue_redraw()


func _draw() -> void:
	if not _active:
		return
	var t0: float = 0.5 + 0.5 * _sample_unit_sin(_phase)
	var t1: float = 0.5 + 0.5 * _sample_unit_sin(_phase + PI * 0.85)
	_draw_pixel_oval(
		RING_CENTER,
		8.5 + (2.0 if _moving else 1.0) * t0,
		3.2 + (0.8 if _moving else 0.4) * t0,
		Color(_ring_color.r, _ring_color.g, _ring_color.b, _ring_color.a * (0.62 + 0.38 * (1.0 - t0))),
		true
	)
	if _moving:
		_draw_pixel_oval(
			RING_CENTER + Vector2(0.0, 0.5),
			11.5 + 2.8 * t1,
			4.4 + 1.1 * t1,
			Color(_foam_color.r, _foam_color.g, _foam_color.b, _foam_color.a * 0.46 * (1.0 - t1)),
			false
		)


func _draw_pixel_oval(center: Vector2, rx: float, ry: float, col: Color, with_crest: bool) -> void:
	_ensure_trig_tables()
	var prev_x: int = 9999
	var prev_y: int = 9999
	var crest_col: Color = Color(_foam_color.r, _foam_color.g, _foam_color.b, minf(1.0, col.a + 0.16))
	for i: int in OVAL_STEPS:
		var px: int = roundi(center.x + _unit_cos[i] * rx)
		var py: int = roundi(center.y + _unit_sin[i] * ry)
		if px == prev_x and py == prev_y:
			continue
		prev_x = px
		prev_y = py
		# Sisakan celah tipis alami di belakang-tengah & garis buih cerah di sisi/depan
		var mod_i: int = i & 15
		if mod_i == 14 or mod_i == 15:
			continue
		draw_rect(Rect2(float(px), float(py), 1.0, 1.0), crest_col if (with_crest and mod_i >= 3 and mod_i <= 6) else col)

class_name SwimWaterFx
extends Node2D
## Cincin riak oval pixel-snapped di sekeliling karakter saat mengapung, berenang, & awal memanjat.
## Nonaktif total (`visible = false`, `set_process(false)`) ketika berada di darat.

const RING_CENTER: Vector2 = Vector2(0.0, -10.5)

var _active: bool = false
var _moving: bool = false
var _phase: float = 0.0
var _ring_color: Color = Color(0.84, 0.96, 1.0, 0.78)
var _foam_color: Color = Color(0.96, 1.0, 1.0, 0.90)


func _ready() -> void:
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
	visible = active
	set_process(active and DisplayServer.get_name() != "headless")
	if active:
		queue_redraw()


func _process(delta: float) -> void:
	if not _active:
		return
	var speed: float = 4.2 if _moving else 2.2
	_phase = fmod(_phase + delta * speed, TAU)
	queue_redraw()


func _draw() -> void:
	if not _active:
		return
	var t0: float = 0.5 + 0.5 * sin(_phase)
	var t1: float = 0.5 + 0.5 * sin(_phase + PI * 0.85)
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
	var steps: int = 64
	var prev_pt: Vector2i = Vector2i(9999, 9999)
	for i: int in range(steps):
		var a: float = (float(i) / float(steps)) * TAU
		var px: int = roundi(center.x + cos(a) * rx)
		var py: int = roundi(center.y + sin(a) * ry)
		var pt: Vector2i = Vector2i(px, py)
		if pt == prev_pt:
			continue
		prev_pt = pt
		# Sisakan celah tipis alami di belakang-tengah & garis buih cerah di sisi/depan
		var mod_i: int = posmod(i, 16)
		if mod_i == 14 or mod_i == 15:
			continue
		var c_draw: Color = col
		if with_crest and (mod_i >= 3 and mod_i <= 6):
			c_draw = Color(_foam_color.r, _foam_color.g, _foam_color.b, minf(1.0, col.a + 0.16))
		draw_rect(Rect2(float(px), float(py), 1.0, 1.0), c_draw)

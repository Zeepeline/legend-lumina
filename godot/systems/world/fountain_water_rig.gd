class_name FountainWaterRig
extends Node2D
## Rig animasi air mancur pixel-art murni untuk fountain.png & sp_b_acad_fountain.png:
## aliran air turun berkilau pada pancuran, riak elips piksel 1-px di kolam, dan buih percikan.

const REDRAW_STEP: float = 0.05

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _is_acad: bool = false
var _phase: float = 0.0
var _vis_notifier: VisibleOnScreenNotifier2D = null


func _ready() -> void:
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-48.0, -84.0, 96.0, 96.0)
	_vis_notifier.screen_entered.connect(func() -> void: set_process(true); queue_redraw())
	_vis_notifier.screen_exited.connect(func() -> void: set_process(false))
	add_child(_vis_notifier)
	set_process(_vis_notifier.is_on_screen())


func configure(is_academy: bool, seed_val: float = 0.0) -> void:
	_is_acad = is_academy
	_phase = seed_val


func _process(delta: float) -> void:
	_time += delta
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	queue_redraw()


func _draw_pixel_ellipse(center: Vector2, rx: float, ry: float, col: Color, segments: int) -> void:
	var prev: Vector2i = Vector2i(-9999, -9999)
	for i: int in segments:
		var ang: float = (float(i) / float(segments)) * TAU
		var px: int = int(roundf(center.x + cos(ang) * rx))
		var py: int = int(roundf(center.y + sin(ang) * ry))
		var cur: Vector2i = Vector2i(px, py)
		if cur != prev:
			draw_rect(Rect2(float(px), float(py), 1.0, 1.0), col)
			prev = cur


func _draw() -> void:
	var t: float = _time + _phase
	var foam_hi: Color = Color(0.94, 0.99, 1.0, 0.84)
	var stream_col: Color = Color(0.76, 0.95, 1.0, 0.66)
	var ripple_col: Color = Color(0.86, 0.98, 1.0, 0.56)

	if _is_acad:
		# sp_b_acad_fountain.png (61x56, offset (0, -28)) -> puncak di (0, -48), kolam di y=-27..-19
		var jets: Array[Vector2] = [Vector2(-14.0, -39.0), Vector2(0.0, -37.0), Vector2(13.0, -39.0)]
		for j: int in jets.size():
			var jp: Vector2 = jets[j]
			var off: float = fmod(t * 14.0 + float(j) * 3.1, 10.0)
			for k: int in 2:
				var y0: float = jp.y + fmod(off + float(k) * 5.0, 10.0)
				draw_rect(Rect2(floorf(jp.x - 1.0), floorf(y0), 2.0, 2.0), stream_col)
			# Buih titik jatuh di permukaan kolam
			var sp_r: float = 1.5 + sin(t * 5.2 + float(j) * 2.0) * 0.8
			draw_rect(Rect2(floorf(jp.x - sp_r), floorf(jp.y + 11.0), floorf(sp_r * 2.0), 1.0), foam_hi)
		# Riak elips piksel 1-px murni di kolam
		for r_i: int in 2:
			var p: float = fmod(t * 0.62 + float(r_i) * 0.5, 1.0)
			var rx: float = 4.0 + p * 13.0
			var ry: float = 1.5 + p * 4.0
			var a: float = (1.0 - p) * 0.52
			_draw_pixel_ellipse(Vector2(0.0, -24.0), rx, ry, Color(ripple_col.r, ripple_col.g, ripple_col.b, a), 28)
		# Kilau puncak air mancur menempel tepat pada ujung pancuran
		var top_pulse: float = sin(t * 4.5) * 0.5 + 0.5
		if top_pulse > 0.35:
			draw_rect(Rect2(-1.0, -49.0 - roundf(top_pulse), 2.0, 1.0), foam_hi)
	else:
		# fountain.png (83x85, offset (0, -42.5)) -> puncak di (0, -70), kolam di y=-48..-28
		var jets2: Array[Vector2] = [Vector2(-12.0, -61.0), Vector2(0.0, -58.0), Vector2(14.0, -61.0)]
		for j: int in jets2.size():
			var jp: Vector2 = jets2[j]
			var off: float = fmod(t * 16.0 + float(j) * 4.2, 16.0)
			for k: int in 3:
				var y0: float = jp.y + fmod(off + float(k) * 5.3, 16.0)
				draw_rect(Rect2(floorf(jp.x - 1.0), floorf(y0), 2.0, 2.0), stream_col)
			var sp_r: float = 2.0 + sin(t * 5.0 + float(j) * 1.9) * 1.0
			draw_rect(Rect2(floorf(jp.x - sp_r), floorf(jp.y + 18.0), floorf(sp_r * 2.0), 1.0), foam_hi)
		for r_i: int in 2:
			var p: float = fmod(t * 0.58 + float(r_i) * 0.5, 1.0)
			var rx: float = 5.0 + p * 17.0
			var ry: float = 2.0 + p * 6.0
			var a: float = (1.0 - p) * 0.52
			_draw_pixel_ellipse(Vector2(0.0, -37.0), rx, ry, Color(ripple_col.r, ripple_col.g, ripple_col.b, a), 36)
		# Semburan puncak air yang menyatu dengan ujung batu (tidak melayang jauh di atas)
		var crown_p: float = fmod(t * 2.6, 1.0)
		var drop_y: float = -70.0 - sin(crown_p * PI) * 2.0
		draw_rect(Rect2(-1.0, floorf(drop_y), 2.0, 2.0), foam_hi)
		draw_rect(Rect2(floorf(-3.0 - crown_p * 2.0), floorf(-68.0 + crown_p * 4.0), 1.0, 1.0), stream_col)
		draw_rect(Rect2(floorf(3.0 + crown_p * 2.0), floorf(-68.0 + crown_p * 4.0), 1.0, 1.0), stream_col)

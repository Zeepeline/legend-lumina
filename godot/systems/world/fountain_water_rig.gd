class_name FountainWaterRig
extends Node2D
## Rig animasi air mancur pixel-art murni untuk fountain.png & sp_b_acad_fountain.png:
## aliran air turun berkilau pada pancuran, riak elips piksel 1-px di kolam, dan buih percikan.

const REDRAW_STEP: float = 0.05
const ACAD_JETS: PackedVector2Array = [
	Vector2(-14.0, -39.0), Vector2(0.0, -37.0), Vector2(13.0, -39.0),
]
const ACAD_SPLASH_PTS: PackedVector2Array = [
	Vector2(-14.0, -28.0), Vector2(0.0, -26.0), Vector2(13.0, -28.0),
]
const JETS: PackedVector2Array = [
	Vector2(-12.0, -61.0), Vector2(0.0, -58.0), Vector2(14.0, -61.0),
]
const SPLASH_PTS: PackedVector2Array = [
	Vector2(-12.0, -43.0), Vector2(0.0, -40.0), Vector2(14.0, -43.0),
]

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _is_acad: bool = false
var _phase: float = 0.0
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _high_quality: bool = true


func _ready() -> void:
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-48.0, -84.0, 96.0, 96.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_refresh_process_state(true)


func _exit_tree() -> void:
	if _vis_notifier != null and is_instance_valid(_vis_notifier):
		if _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.disconnect(_on_screen_entered)
		if _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.disconnect(_on_screen_exited)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_screen_entered() -> void:
	_refresh_process_state(true)


func _on_screen_exited() -> void:
	set_process(false)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_redraw_accum = 0.0
	_refresh_process_state(true)


func _refresh_process_state(force_static_draw: bool = false) -> void:
	if not _high_quality:
		set_process(false)
		if force_static_draw:
			queue_redraw()
		return
	var on_screen: bool = _vis_notifier != null and is_instance_valid(_vis_notifier) and _vis_notifier.is_on_screen()
	set_process(on_screen)
	if on_screen or force_static_draw:
		queue_redraw()


func configure(is_academy: bool, seed_val: float = 0.0) -> void:
	_is_acad = is_academy
	_phase = seed_val


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if not _high_quality:
		set_process(false)
		return
	_time = fmod(_time + delta, 3600.0)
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
		for j: int in ACAD_JETS.size():
			var jp: Vector2 = ACAD_JETS[j]
			var sp: Vector2 = ACAD_SPLASH_PTS[j]
			var off: float = fmod(t * 14.0 + float(j) * 3.1, 10.0)
			for k: int in 2:
				var y0: float = jp.y + fmod(off + float(k) * 5.0, 10.0)
				draw_rect(Rect2(floorf(jp.x - 1.0), floorf(y0), 2.0, 2.0), stream_col)
			# Buih titik jatuh di permukaan kolam
			var sp_r: float = 1.5 + sin(t * 5.2 + float(j) * 2.0) * 0.8
			draw_rect(Rect2(floorf(sp.x - sp_r), floorf(sp.y), floorf(sp_r * 2.0), 1.0), foam_hi)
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
		for j: int in JETS.size():
			var jp: Vector2 = JETS[j]
			var sp: Vector2 = SPLASH_PTS[j]
			var off: float = fmod(t * 16.0 + float(j) * 4.2, 16.0)
			for k: int in 3:
				var y0: float = jp.y + fmod(off + float(k) * 5.3, 16.0)
				draw_rect(Rect2(floorf(jp.x - 1.0), floorf(y0), 2.0, 2.0), stream_col)
			var sp_r: float = 2.0 + sin(t * 5.0 + float(j) * 1.9) * 1.0
			draw_rect(Rect2(floorf(sp.x - sp_r), floorf(sp.y), floorf(sp_r * 2.0), 1.0), foam_hi)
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

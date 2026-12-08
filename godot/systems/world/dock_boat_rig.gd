class_name DockBoatRig
extends Node2D
## Perahu kayu mengapung lembut di tepi dermaga (Danau Cermin & Sungai Senja) lengkap dengan
## patok tambat kayu di daratan, tali tambat melengkung realistis, dan riak air piksel 1-px.

const BOAT_TEX: Texture2D = preload("res://assets/art/props/prop_wooden_boat.png")

@export var post_offset: Vector2 = Vector2(28.0, 26.0)
@export var flip_boat: bool = false
@export var phase_offset: float = 0.0
@export var with_pier: bool = false

const REDRAW_STEP: float = 0.05

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _boat_spr: Sprite2D = null
var _high_quality: bool = true
var _on_screen: bool = true
var _vis_notifier: VisibleOnScreenNotifier2D = null


func configure(moor_post_offset: Vector2, mirrored: bool = false, phase: float = 0.0, show_pier: bool = false) -> void:
	post_offset = moor_post_offset
	flip_boat = mirrored
	phase_offset = phase
	with_pier = show_pier


## Kotak lantai kayu dermaga dalam koordinat lokal DockBoatRig (untuk deteksi langkah kayu T6).
func get_pier_local_rect() -> Rect2:
	if not with_pier:
		return Rect2()
	return Rect2(roundf(post_offset.x) - 10.0, roundf(post_offset.y) - 12.0, 24.0, 24.0)


func _ready() -> void:
	name = "DockBoatRig"
	z_index = -3
	_boat_spr = Sprite2D.new()
	_boat_spr.name = "BoatSprite"
	_boat_spr.texture = BOAT_TEX
	_boat_spr.flip_h = flip_boat
	_boat_spr.z_index = 1
	add_child(_boat_spr)
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-64.0, -48.0, 128.0, 96.0)
	_vis_notifier.screen_entered.connect(func() -> void: _on_screen = true; set_process(_high_quality); queue_redraw())
	_vis_notifier.screen_exited.connect(func() -> void: _on_screen = false; set_process(false))
	add_child(_vis_notifier)
	_on_screen = _vis_notifier.is_on_screen()
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_on_quality_changed(GameStateStore.ref == null or GameStateStore.ref.visual_quality_high)


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	set_process(high and _on_screen)
	if not high and _boat_spr != null:
		_boat_spr.position = Vector2.ZERO
		queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _boat_spr != null:
		var bob_y: float = roundf(sin(_time * 1.85 + phase_offset) * 1.15)
		var drift_x: float = roundf(sin(_time * 0.92 + phase_offset * 1.4) * 0.65)
		_boat_spr.position = Vector2(drift_x, bob_y)
	queue_redraw()


func _draw() -> void:
	var boff: Vector2 = _boat_spr.position if _boat_spr != null else Vector2.ZERO
	# 1. Bayangan gelap lembut di bawah lunas perahu
	draw_rect(Rect2(boff.x - 21.0, boff.y + 8.0, 42.0, 3.0), Color(0.08, 0.24, 0.34, 0.34))
	draw_rect(Rect2(boff.x - 16.0, boff.y + 11.0, 32.0, 2.0), Color(0.08, 0.24, 0.34, 0.20))

	# 2. Riak air 1-px berdenyut pelan mengitari lunas perahu
	if _high_quality:
		for ring_i: int in 2:
			var p: float = fmod(_time * 0.42 + phase_offset * 0.3 + float(ring_i) * 0.5, 1.0)
			var a: float = sin(p * PI) * 0.46
			if a > 0.03:
				var rx: float = 25.0 + p * 8.0
				var ry: float = 8.5 + p * 4.0
				_draw_pixel_ellipse(boff + Vector2(0.0, 5.0), rx, ry, Color(0.88, 0.97, 0.99, a))

	# 2.5 Dermaga kayu pendek (Danau Cermin) menjulur dari tepi pasir menuju patok tambat
	if with_pier:
		_draw_wooden_pier(Vector2(roundf(post_offset.x), roundf(post_offset.y)))

	# 3. Patok tambat kayu mungil di tepi pantai/dermaga
	var px: float = roundf(post_offset.x)
	var py: float = roundf(post_offset.y)
	# Bayangan patok
	draw_rect(Rect2(px - 3.0, py + 1.0, 8.0, 3.0), Color(0.10, 0.14, 0.12, 0.35))
	# Tiang kayu (outline cokelat tua + isian kayu + lilitan tali + tutup atas)
	draw_rect(Rect2(px - 3.0, py - 9.0, 6.0, 11.0), Color(0.22, 0.13, 0.08, 1.0))
	draw_rect(Rect2(px - 2.0, py - 8.0, 4.0, 9.0), Color(0.58, 0.37, 0.21, 1.0))
	draw_rect(Rect2(px - 2.0, py - 8.0, 2.0, 8.0), Color(0.73, 0.49, 0.29, 1.0))
	draw_rect(Rect2(px - 2.0, py - 8.0, 4.0, 2.0), Color(0.84, 0.64, 0.42, 1.0))
	# Lilitan tali rami di leher patok
	draw_rect(Rect2(px - 3.0, py - 5.0, 6.0, 2.0), Color(0.80, 0.72, 0.54, 1.0))
	draw_rect(Rect2(px - 3.0, py - 4.0, 6.0, 1.0), Color(0.54, 0.46, 0.32, 1.0))

	# 4. Tali tambat melengkung (catenary) dari haluan perahu ke patok tambat
	var bow_anchor: Vector2 = boff + Vector2(-21.0 if flip_boat else 21.0, -1.0)
	var post_anchor: Vector2 = Vector2(px, py - 5.0)
	var rope_steps: int = maxi(8, int(roundf(bow_anchor.distance_to(post_anchor) * 0.9)))
	var prev_pt: Vector2i = Vector2i(9999, 9999)
	for i: int in range(rope_steps + 1):
		var t: float = float(i) / float(rope_steps)
		var sag: float = sin(t * PI) * 4.0
		var pt_f: Vector2 = bow_anchor.lerp(post_anchor, t) + Vector2(0.0, sag)
		var pt: Vector2i = Vector2i(int(roundf(pt_f.x)), int(roundf(pt_f.y)))
		if pt != prev_pt:
			draw_rect(Rect2(float(pt.x), float(pt.y) + 1.0, 1.0, 1.0), Color(0.32, 0.24, 0.15, 0.75))
			draw_rect(Rect2(float(pt.x), float(pt.y), 1.0, 1.0), Color(0.84, 0.76, 0.58, 0.96))
			prev_pt = pt


func _draw_wooden_pier(post_p: Vector2) -> void:
	# Dermaga kayu pendek 28x24 px berpalet sama persis dengan jembatan kayu horizontal (river_2.png)
	var x0: float = post_p.x - 10.0
	var y0: float = post_p.y - 12.0
	var pw: float = 24.0
	var ph: float = 24.0
	# Bayangan air di sisi utara/kiri dermaga
	draw_rect(Rect2(x0 - 2.0, y0 - 2.0, pw + 4.0, 4.0), Color(0.08, 0.24, 0.34, 0.28))
	draw_rect(Rect2(x0 + 1.0, y0 + ph, pw - 2.0, 3.0), Color(0.10, 0.14, 0.10, 0.28))
	# Bingkai luar & rel kayu kiri-kanan
	draw_rect(Rect2(x0, y0, pw, ph), Color(0.22, 0.13, 0.08, 1.0))
	draw_rect(Rect2(x0 + 1.0, y0 + 1.0, 2.0, ph - 2.0), Color(0.56, 0.36, 0.20, 1.0))
	draw_rect(Rect2(x0 + pw - 3.0, y0 + 1.0, 2.0, ph - 2.0), Color(0.56, 0.36, 0.20, 1.0))
	# 5 papan kayu melintang dengan highlight & celah antar-papan
	for pi: int in 5:
		var py: float = y0 + 2.0 + float(pi) * 4.0
		var hi_col: Color = Color(0.84, 0.65, 0.44, 1.0) if (pi % 2) == 0 else Color(0.79, 0.59, 0.38, 1.0)
		var md_col: Color = Color(0.68, 0.47, 0.28, 1.0)
		draw_rect(Rect2(x0 + 4.0, py, pw - 8.0, 1.0), hi_col)
		draw_rect(Rect2(x0 + 4.0, py + 1.0, pw - 8.0, 2.0), md_col)
	# Tiang pancang sudut depan di air
	for cx: float in [x0 - 1.0, x0 + pw - 3.0]:
		draw_rect(Rect2(cx, y0 - 3.0, 4.0, 6.0), Color(0.22, 0.13, 0.08, 1.0))
		draw_rect(Rect2(cx + 1.0, y0 - 2.0, 2.0, 4.0), Color(0.76, 0.54, 0.32, 1.0))
		draw_rect(Rect2(cx + 1.0, y0 - 2.0, 2.0, 1.0), Color(0.90, 0.72, 0.48, 1.0))


func _draw_pixel_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var steps: int = maxi(24, int(roundf((rx + ry) * 2.4)))
	var prev: Vector2i = Vector2i(9999, 9999)
	for i: int in range(steps):
		var ang: float = TAU * float(i) / float(steps)
		# Hanya gambar setengah bawah & samping lunas agar tampak realistis mengelilingi perahu
		if sin(ang) < -0.25:
			continue
		var pt: Vector2i = Vector2i(int(roundf(center.x + cos(ang) * rx)), int(roundf(center.y + sin(ang) * ry)))
		if pt != prev:
			draw_rect(Rect2(float(pt.x), float(pt.y), 1.0, 1.0), col)
			prev = pt

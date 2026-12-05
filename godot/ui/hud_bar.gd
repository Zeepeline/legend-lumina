@tool
class_name HudGradientBar
extends Control
## Bilah kemajuan bergaya Cozy Fantasy Storybook: kapsul membulat bertepi tinta arang
## hand-inked (#231c1a, 0 #000000), isi bercahaya cat air, dan jejak penyusutan halus.

@export var bg_color: Color = Color(0.227, 0.180, 0.251, 1.0)
@export var border_color: Color = Color(0.137, 0.110, 0.102, 1.0)
@export var fill_top: Color = Color(0.839, 0.376, 0.314, 1.0)
@export var fill_bottom: Color = Color(0.580, 0.212, 0.184, 1.0)
@export var ghost_top: Color = Color(0.910, 0.745, 0.361, 1.0)
@export var ghost_bottom: Color = Color(0.910, 0.745, 0.361, 1.0)
@export var highlight: Color = Color(0.941, 0.580, 0.502, 1.0)
@export var show_ghost: bool = false

var _ratio: float = 1.0
var _ghost_ratio: float = 1.0


func set_ratios(fill_ratio: float, ghost_ratio: float = -1.0) -> void:
	var nr: float = clampf(fill_ratio, 0.0, 1.0)
	var ng: float = clampf(ghost_ratio, 0.0, 1.0) if ghost_ratio >= 0.0 else _ghost_ratio
	if not is_equal_approx(nr, _ratio) or not is_equal_approx(ng, _ghost_ratio):
		_ratio = nr
		_ghost_ratio = ng
		queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 4.0 or h < 3.0:
		return

	var pad: float = 0.5
	var outer: Rect2 = Rect2(pad, pad, w - pad * 2.0, h - pad * 2.0)
	var r: float = clampf((outer.size.y) * 0.45, 1.0, 2.6)
	var wob: float = 0.22 if h >= 5.0 else 0.12

	# Latar wadah berujung membulat organik
	var bg_pts: PackedVector2Array = _pill_poly(outer, r, wob, int(w + h))
	draw_colored_polygon(bg_pts, bg_color)

	var ix0: float = outer.position.x + 0.7
	var iy0: float = outer.position.y + 0.7
	var iw: float = maxf(1.0, outer.size.x - 1.4)
	var ih: float = maxf(1.0, outer.size.y - 1.4)

	if show_ghost and _ghost_ratio > _ratio + 0.004:
		var gw: float = clampf(iw * _ghost_ratio, 1.0, iw)
		var g_rect: Rect2 = Rect2(ix0, iy0, gw, ih)
		_draw_safe_fill(g_rect, minf(r * 0.75, minf(g_rect.size.x, g_rect.size.y) * 0.42), ghost_top)

	var fw: float = iw * _ratio
	if _ratio > 0.0 and fw < 1.2:
		fw = 1.2
	if fw >= 1.2:
		var f_rect: Rect2 = Rect2(ix0, iy0, minf(fw, iw), ih)
		var fr: float = minf(r * 0.75, minf(f_rect.size.x, f_rect.size.y) * 0.42)
		_draw_safe_fill(f_rect, fr, fill_top)
		if ih >= 2.2 and f_rect.size.x > 3.0:
			var bot_pts: PackedVector2Array = PackedVector2Array([
				Vector2(ix0 + fr * 0.5, iy0 + ih * 0.58),
				Vector2(ix0 + f_rect.size.x - fr * 0.5, iy0 + ih * 0.58),
				Vector2(ix0 + f_rect.size.x - fr * 0.5, iy0 + ih),
				Vector2(ix0 + fr * 0.5, iy0 + ih),
			])
			draw_colored_polygon(bot_pts, Color(fill_bottom.r, fill_bottom.g, fill_bottom.b, 0.72))
			draw_polyline(
				PackedVector2Array([
					Vector2(ix0 + maxf(0.8, fr * 0.6), iy0 + 0.4),
					Vector2(ix0 + f_rect.size.x - maxf(0.8, fr * 0.6), iy0 + 0.4),
				]),
				Color(highlight.r, highlight.g, highlight.b, 0.80),
				0.65,
				true
			)

	# Border pena tinta arang (#231c1a) halus & organik
	var ink_loop: PackedVector2Array = bg_pts.duplicate()
	ink_loop.append(bg_pts[0])
	var ink_w: float = 0.85 if h >= 5.0 else 0.70
	draw_polyline(ink_loop, Color(border_color.r, border_color.g, border_color.b, 0.94), ink_w, true)


func _draw_safe_fill(rect: Rect2, r: float, col: Color) -> void:
	if rect.size.x <= 0.5 or rect.size.y <= 0.5:
		return
	if rect.size.x < 3.2 or rect.size.y < 2.2 or r < 0.75:
		draw_rect(rect, col)
		return
	var pts: PackedVector2Array = _pill_poly(rect, r, 0.0, 5)
	if Geometry2D.triangulate_polygon(pts).is_empty():
		draw_rect(rect, col)
		return
	draw_colored_polygon(pts, col)


func _pill_poly(rect: Rect2, r: float, wobble: float, seed_v: int) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var x0: float = rect.position.x
	var y0: float = rect.position.y
	var x1: float = x0 + rect.size.x
	var y1: float = y0 + rect.size.y
	var max_cr: float = minf(rect.size.x, rect.size.y) * 0.44
	if max_cr < 0.55:
		return PackedVector2Array([
			Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)
		])
	var cr: float = minf(maxf(0.55, r), max_cr)
	var centers: Array[Vector2] = [
		Vector2(x0 + cr, y0 + cr),
		Vector2(x1 - cr, y0 + cr),
		Vector2(x1 - cr, y1 - cr),
		Vector2(x0 + cr, y1 - cr),
	]
	var starts: Array[float] = [PI, -PI * 0.5, 0.0, PI * 0.5]
	for ci: int in 4:
		var c: Vector2 = centers[ci]
		var a0: float = starts[ci]
		for s: int in 4:
			var ang: float = a0 + (PI * 0.5) * (float(s) / 3.0)
			var pt: Vector2 = c + Vector2(cos(ang), sin(ang)) * cr
			if pts.is_empty() or pts[pts.size() - 1].distance_squared_to(pt) > 0.0025:
				pts.append(pt)
		if ci == 0 or ci == 2:
			var p_a: Vector2 = Vector2(x0 + cr, y0) if ci == 0 else Vector2(x1 - cr, y1)
			var p_b: Vector2 = Vector2(x1 - cr, y0) if ci == 0 else Vector2(x0 + cr, y1)
			var dir_y: float = -1.0 if ci == 0 else 1.0
			var span: float = p_a.distance_to(p_b)
			if wobble > 0.01 and span > 12.0:
				var steps: int = maxi(2, int(span / 11.0))
				for k: int in range(1, steps):
					var t: float = float(k) / float(steps)
					var wv: float = sin(t * 7.0 + float(seed_v + ci * 13)) * wobble * sin(t * PI)
					pts.append(p_a.lerp(p_b, t) + Vector2(0.0, dir_y * wv))
	return pts

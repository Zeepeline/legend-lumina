class_name EnvImpactVfx
extends Node2D
## Environmental VFX & Impact VFX pixel-art untuk Legenda Lumina:
## 1) Reaksi lingkungan permukaan (daun terbang di rumput, kerikil memantul lalu diam di tanah/batu,
##    serpihan salju, cipratan air) + bekas retakan/hangus sementara di tanah (ground decal).
## 2) Impact VFX bergaya Souls/Hexal: 1-frame Impact Cross kontras tinggi pada critical/finisher
##    serta percikan spesifik jenis musuh (slime/golem batu/bandit).

enum Mode { GROUND_DECAL, PARTICLES, IMPACT_CROSS, PIXEL_SLASH, WEAPON_BURST }

const COL_STEEL_WHITE: Color = Color(1.0, 1.0, 1.0, 1.0)
const COL_STEEL_SILVER: Color = Color(0.86, 0.93, 1.0, 1.0)
const DECAL_CRACK_ANGLES: Array[float] = [-2.75, -1.95, -0.95, -0.22, 0.58, 2.25]
const DECAL_FADE_STEP: float = 0.055

var _mode: Mode = Mode.PARTICLES:
	set(value):
		_mode = value
		_decal_static_queued = false
		_decal_fade_accum = DECAL_FADE_STEP
		_apply_mode_material()
var _age: float = 0.0
var _life: float = 0.55
var _particles: Array[Dictionary] = []
var _decal_kind: StringName = &"crack"
var _decal_radius: float = 16.0
var _decal_static_queued: bool = false
var _decal_fade_accum: float = DECAL_FADE_STEP
var _tri_buf: PackedVector2Array = PackedVector2Array()
var _poly_work_buf: PackedVector2Array = PackedVector2Array()
var _ribbon_outer: PackedVector2Array = PackedVector2Array()
var _ribbon_mid: PackedVector2Array = PackedVector2Array()
var _ribbon_inner: PackedVector2Array = PackedVector2Array()
var _cross_angle: float = 0.0
var _cross_col: Color = Color.WHITE
var _slash_angle: float = 0.0
var _slash_radius: float = 20.0
var _slash_flip: float = 1.0
var _slash_accent: Color = Color(0.85, 0.22, 0.16, 1.0)
var _slash_is_thrust: bool = false
var _burst_weapon: String = "sword"
var _burst_angle: float = 0.0
var _burst_heavy: bool = false
var _burst_flip: float = 1.0
var _force_unshaded: bool = false


static func _is_unshaded_mode(m: Mode) -> bool:
	return m == Mode.IMPACT_CROSS or m == Mode.PIXEL_SLASH or m == Mode.WEAPON_BURST


static func _normalize_burst_weapon(weapon_type: String) -> String:
	var raw_clean: String = weapon_type.strip_edges().to_lower()
	if raw_clean.is_empty():
		return "sword"
	if raw_clean == "greatsword" or raw_clean == "knight_greatsword" or raw_clean == "royal_greatsword" or raw_clean.contains("greatsword"):
		return "greatsword"
	if raw_clean == "archstaff" or raw_clean.contains("archstaff"):
		return "staff"
	return Hitbox.normalize_weapon_type(raw_clean)


func _apply_mode_material() -> void:
	material = NightLightFx.unshaded_material() if (_force_unshaded or _is_unshaded_mode(_mode)) else null


func _init() -> void:
	_tri_buf.resize(3)


func _ready() -> void:
	if _tri_buf.size() != 3:
		_tri_buf.resize(3)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_mode_material()
	set_process(true)
	if _mode == Mode.GROUND_DECAL:
		_decal_static_queued = true
		_decal_fade_accum = DECAL_FADE_STEP
	queue_redraw()


func _process(delta: float) -> void:
	if not is_finite(delta):
		return
	_age += delta
	if _age >= _life:
		queue_free()
		return
	if _mode == Mode.GROUND_DECAL:
		var u_dec: float = clampf(_age / maxf(0.01, _life), 0.0, 1.0)
		if u_dec < 0.65:
			if not _decal_static_queued:
				_decal_static_queued = true
				queue_redraw()
			return
		_decal_fade_accum += delta
		if _decal_fade_accum >= DECAL_FADE_STEP:
			_decal_fade_accum = 0.0
			queue_redraw()
		return
	if _mode == Mode.PARTICLES:
		for p: Dictionary in _particles:
			if bool(p.get("stopped", false)):
				continue
			var pos: Vector2 = p["pos"] as Vector2
			var vel: Vector2 = p["vel"] as Vector2
			var grav: float = float(p["grav"])
			var drag: float = float(p["drag"])
			var floor_y: float = float(p["floor_y"])
			vel.y += grav * delta
			vel *= maxf(0.0, 1.0 - drag * delta)
			pos += vel * delta
			if pos.y >= floor_y:
				pos.y = floor_y
				var bounce: float = float(p["bounce"])
				if bounce > 0.05 and absf(vel.y) > 22.0:
					vel.y = -absf(vel.y) * bounce
					vel.x *= 0.65
					p["bounce"] = bounce * 0.45
				else:
					vel = Vector2.ZERO
					p["stopped"] = true
			p["pos"] = pos
			p["vel"] = vel
	queue_redraw()


func _draw() -> void:
	var u: float = clampf(_age / maxf(0.01, _life), 0.0, 1.0)
	match _mode:
		Mode.GROUND_DECAL:
			_draw_ground_decal(u)
		Mode.IMPACT_CROSS:
			_draw_impact_cross(u)
		Mode.PIXEL_SLASH:
			_draw_pixel_slash(u)
		Mode.WEAPON_BURST:
			_draw_weapon_burst(u)
		Mode.PARTICLES:
			_draw_particles(u)


func _draw_ground_decal(u: float) -> void:
	var alpha: float = 1.0 if u < 0.65 else clampf((1.0 - u) / 0.35, 0.0, 1.0)
	var r: float = _decal_radius
	var dark_col: Color = Color(0.11, 0.10, 0.13, 0.62 * alpha)
	var rim_col: Color = Color(0.86, 0.78, 0.64, 0.36 * alpha)
	if _decal_kind == &"scorch":
		dark_col = Color(0.08, 0.06, 0.07, 0.72 * alpha)
		rim_col = Color(0.95, 0.52, 0.18, 0.42 * alpha)
	elif _decal_kind == &"frost":
		dark_col = Color(0.42, 0.76, 0.92, 0.55 * alpha)
		rim_col = Color(0.94, 0.99, 1.0, 0.68 * alpha)
	# Elips pusat retakan/hangus
	for k: int in range(-int(r * 0.32), int(r * 0.32) + 1):
		var span: float = r * 0.68 * sqrt(maxf(0.0, 1.0 - pow(float(k) / maxf(1.0, r * 0.34), 2.0)))
		draw_rect(Rect2(roundf(-span), float(k), roundf(span * 2.0), 1.0), dark_col)
	# 6 garis retak asimetris memancar keluar
	for idx: int in DECAL_CRACK_ANGLES.size():
		var ang: float = DECAL_CRACK_ANGLES[idx]
		var seg_len: float = r * (0.75 + 0.35 * float(idx % 2))
		var p1: Vector2 = Vector2(cos(ang), sin(ang) * 0.52) * (seg_len * 0.48)
		var p2: Vector2 = Vector2(cos(ang + 0.14), sin(ang + 0.14) * 0.52) * seg_len
		draw_line(Vector2.ZERO, p1.round(), dark_col, 1.5)
		draw_line(p1.round(), p2.round(), dark_col, 1.0)
		draw_line(p1.round() + Vector2(0.0, 1.0), p2.round() + Vector2(0.0, 1.0), rim_col, 1.0)


func _draw_impact_cross(u: float) -> void:
	var a: float = clampf(1.0 - u, 0.0, 1.0)
	var grow: float = 0.72 + u * 0.55
	var ink: Color = Color(0.09, 0.11, 0.17, 0.88 * a)
	var core: Color = Color(_cross_col.r, _cross_col.g, _cross_col.b, a)
	# 1) Garis potong diagonal panjang setipis silet (ala Hexal / Souls)
	var d_dir: Vector2 = Vector2(cos(_cross_angle), sin(_cross_angle))
	var n_dir: Vector2 = Vector2(-d_dir.y, d_dir.x)
	var len_main: float = 24.0 * grow
	var len_sub: float = 11.0 * grow
	draw_line(-d_dir * len_main, d_dir * len_main, ink, 3.0 * a + 1.0)
	draw_line(-d_dir * len_main, d_dir * len_main, core, 1.4 * a + 0.6)
	draw_line(-n_dir * len_sub, n_dir * len_sub, ink, 2.2 * a + 0.6)
	draw_line(-n_dir * len_sub, n_dir * len_sub, core, 1.1 * a + 0.5)
	# 2) Inti bintang 1-frame
	if u < 0.48:
		var r0: float = 4.0 * (1.0 - u)
		draw_rect(Rect2(-r0, -r0, r0 * 2.0, r0 * 2.0), Color(1.0, 1.0, 1.0, a))


func _draw_particles(u: float) -> void:
	var fade: float = 1.0 if u < 0.62 else clampf((1.0 - u) / 0.38, 0.0, 1.0)
	for p: Dictionary in _particles:
		var pos: Vector2 = (p["pos"] as Vector2).round()
		var col: Color = p["col"] as Color
		var col2: Color = p["col2"] as Color
		var sz: float = float(p["size"])
		var kind: StringName = p["kind"] as StringName
		var c_main: Color = Color(col.r, col.g, col.b, col.a * fade)
		var c_sub: Color = Color(col2.r, col2.g, col2.b, col2.a * fade)
		if kind == &"streak":
			var vel: Vector2 = p["vel"] as Vector2
			var tail_mult: float = maxf(1.0, sz / 1.5)
			var tail: Vector2 = vel.normalized() * minf(7.0 * tail_mult, (1.5 + vel.length() * 0.025) * tail_mult) if vel.length_squared() > 4.0 else Vector2.RIGHT
			draw_line((pos - tail).round(), pos, c_sub, 1.0, false)
			draw_line((pos - tail * 0.45).round(), pos, c_main, 1.0, false)
		elif kind == &"needle":
			var vel_n: Vector2 = p["vel"] as Vector2
			var n_dir_v: Vector2 = vel_n.normalized() if vel_n.length_squared() > 4.0 else Vector2.RIGHT
			var n_len: float = minf(11.0, 3.0 + vel_n.length() * 0.036) * maxf(1.0, sz / 1.5)
			draw_line((pos - n_dir_v * n_len).round(), pos, c_sub, 1.0, false)
			draw_line((pos - n_dir_v * (n_len * 0.55)).round(), pos, c_main, 1.0, false)
			draw_rect(Rect2(pos.x, pos.y, 1.0, 1.0), Color(1.0, 1.0, 1.0, fade))
		elif kind == &"rune_star":
			var arm: float = maxf(1.0, roundf(sz * (1.15 if u < 0.45 else (0.85 if u < 0.78 else 0.5))))
			var px_i: float = pos.x
			var py_i: float = pos.y
			draw_rect(Rect2(px_i - arm, py_i, arm * 2.0 + 1.0, 1.0), c_sub)
			draw_rect(Rect2(px_i, py_i - arm, 1.0, arm * 2.0 + 1.0), c_sub)
			draw_rect(Rect2(px_i, py_i, 1.0, 1.0), c_main)
			if arm >= 2.0:
				draw_rect(Rect2(px_i - 1.0, py_i, 3.0, 1.0), c_main)
				draw_rect(Rect2(px_i, py_i - 1.0, 1.0, 3.0), c_main)
		elif kind == &"leaf":
			var sway: float = roundf(sin(_age * 11.0 + float(p["seed"])) * 2.0)
			draw_rect(Rect2(pos.x + sway, pos.y, sz + 1.0, sz), c_main)
			draw_rect(Rect2(pos.x + sway, pos.y + 1.0, sz, 1.0), c_sub)
		elif kind == &"chunk":
			var bsz: float = maxf(2.0, roundf(sz))
			draw_rect(Rect2(pos.x - 1.0, pos.y - 1.0, bsz + 2.0, bsz + 2.0), Color(0.09, 0.10, 0.15, 0.85 * fade))
			draw_rect(Rect2(pos.x, pos.y, bsz, bsz), c_main)
			draw_rect(Rect2(pos.x, pos.y + bsz - 1.0, bsz, 1.0), c_sub)
		elif kind == &"dust":
			var step_sz: float = roundf(sz * (1.2 if u < 0.45 else (1.0 if u < 0.78 else 0.6)))
			if step_sz >= 1.0:
				draw_rect(Rect2(pos.x, pos.y, step_sz, step_sz), c_main)
				if step_sz >= 2.0:
					draw_rect(Rect2(pos.x, pos.y + step_sz - 1.0, step_sz, 1.0), c_sub)
		else:
			draw_rect(Rect2(pos.x, pos.y, sz, sz), c_main)
			if sz >= 2.0:
				draw_rect(Rect2(pos.x, pos.y + sz - 1.0, sz, 1.0), c_sub)


func _draw_pixel_ring(center: Vector2, rx: float, ry: float, col: Color, px_size: float = 1.0, rot: float = 0.0, steps: int = 24) -> void:
	if (rx < 1.0 and ry < 1.0) or steps <= 0:
		return
	var ca: float = cos(rot)
	var sa: float = sin(rot)
	var sz: float = maxf(1.0, roundf(px_size))
	var prev_px: int = -999999
	var prev_py: int = -999999
	var first_px: int = -999999
	var first_py: int = -999999
	for i: int in steps:
		var ang: float = TAU * float(i) / float(steps)
		var lx: float = cos(ang) * rx
		var ly: float = sin(ang) * ry
		var px: int = roundi(center.x + lx * ca - ly * sa)
		var py: int = roundi(center.y + lx * sa + ly * ca)
		if px == prev_px and py == prev_py:
			continue
		if i > 0 and px == first_px and py == first_py:
			continue
		if i == 0:
			first_px = px
			first_py = py
		prev_px = px
		prev_py = py
		draw_rect(Rect2(float(px), float(py), sz, sz), col)


func _draw_tri(a: Vector2, b: Vector2, c: Vector2, col: Color, min_cross: float = 0.5) -> void:
	if absf((b - a).cross(c - a)) < min_cross:
		return
	if _tri_buf.size() != 3:
		_tri_buf.resize(3)
	_tri_buf[0] = a
	_tri_buf[1] = b
	_tri_buf[2] = c
	draw_colored_polygon(_tri_buf, col)


func _draw_convex_quad(v0: Vector2, v1: Vector2, v2: Vector2, v3: Vector2, col: Color) -> void:
	_draw_tri(v0, v1, v2, col, 0.5)
	_draw_tri(v0, v2, v3, col, 0.5)


func _draw_safe_poly(verts: PackedVector2Array, col: Color) -> void:
	var n_in: int = verts.size()
	if n_in < 3:
		return
	if n_in == 3:
		_draw_tri(verts[0], verts[1], verts[2], col, 1.0)
		return
	if n_in == 4:
		var v0: Vector2 = verts[0]
		var v1: Vector2 = verts[1]
		var v2: Vector2 = verts[2]
		var v3: Vector2 = verts[3]
		if (
			v0.distance_squared_to(v1) > 0.25
			and v1.distance_squared_to(v2) > 0.25
			and v2.distance_squared_to(v3) > 0.25
			and v3.distance_squared_to(v0) > 0.25
		):
			var c0: float = (v1 - v0).cross(v2 - v1)
			var c1: float = (v2 - v1).cross(v3 - v2)
			var c2: float = (v3 - v2).cross(v0 - v3)
			var c3: float = (v0 - v3).cross(v1 - v0)
			if (c0 >= 0.0 and c1 >= 0.0 and c2 >= 0.0 and c3 >= 0.0) or (c0 <= 0.0 and c1 <= 0.0 and c2 <= 0.0 and c3 <= 0.0):
				var q_area2: float = (
					(v0.x * v1.y - v1.x * v0.y)
					+ (v1.x * v2.y - v2.x * v1.y)
					+ (v2.x * v3.y - v3.x * v2.y)
					+ (v3.x * v0.y - v0.x * v3.y)
				)
				if absf(q_area2) >= 1.0:
					_draw_tri(v0, v1, v2, col, 0.5)
					_draw_tri(v0, v2, v3, col, 0.5)
				return
	_poly_work_buf.clear()
	for pt: Vector2 in verts:
		if _poly_work_buf.is_empty() or _poly_work_buf[_poly_work_buf.size() - 1].distance_squared_to(pt) > 0.25:
			_poly_work_buf.append(pt)
	if _poly_work_buf.size() > 2 and _poly_work_buf[_poly_work_buf.size() - 1].distance_squared_to(_poly_work_buf[0]) <= 0.25:
		_poly_work_buf.remove_at(_poly_work_buf.size() - 1)
	var n_clean: int = _poly_work_buf.size()
	if n_clean < 3:
		return
	if n_clean == 3:
		_draw_tri(_poly_work_buf[0], _poly_work_buf[1], _poly_work_buf[2], col, 1.0)
		return
	var area2: float = 0.0
	for i: int in n_clean:
		var a: Vector2 = _poly_work_buf[i]
		var b: Vector2 = _poly_work_buf[(i + 1) % n_clean]
		area2 += a.x * b.y - b.x * a.y
	if absf(area2) < 1.0:
		return
	if Geometry2D.triangulate_polygon(_poly_work_buf).size() < 3:
		return
	draw_colored_polygon(_poly_work_buf, col)


func _draw_ribbon_strip(outer_pts: PackedVector2Array, inner_pts: PackedVector2Array, col: Color) -> void:
	var n: int = mini(outer_pts.size(), inner_pts.size())
	if n < 2:
		return
	for k: int in range(n - 1):
		var o0: Vector2 = outer_pts[k]
		var o1: Vector2 = outer_pts[k + 1]
		var i0: Vector2 = inner_pts[k]
		var i1: Vector2 = inner_pts[k + 1]
		_draw_tri(o0, o1, i1, col, 0.5)
		_draw_tri(o0, i1, i0, col, 0.5)


func _draw_pixel_starburst(center: Vector2, outer_r: float, inner_r: float, points: int, rot: float, col: Color) -> void:
	var verts: PackedVector2Array = PackedVector2Array()
	var total: int = points * 2
	for i: int in total:
		var ang: float = rot + TAU * float(i) / float(total)
		var r: float = outer_r if (i % 2 == 0) else inner_r
		var pt: Vector2 = (center + Vector2(cos(ang) * r, sin(ang) * r)).round()
		if verts.is_empty() or verts[verts.size() - 1] != pt:
			verts.append(pt)
	if verts.size() > 2 and verts[verts.size() - 1] == verts[0]:
		verts.remove_at(verts.size() - 1)
	_draw_safe_poly(verts, col)


func _draw_weapon_burst(u: float) -> void:
	# 100% hard-edge pixel art impact burst per kelas senjata (step-crisp, tanpa blur)
	var step_a: float = 1.0 if u < 0.62 else (0.72 if u < 0.84 else 0.38)
	var ink: Color = Color(0.09, 0.10, 0.16, 0.92 * step_a)
	var white: Color = Color(1.0, 1.0, 1.0, step_a)
	var d_dir: Vector2 = Vector2(cos(_burst_angle), sin(_burst_angle))
	var n_dir: Vector2 = Vector2(-d_dir.y, d_dir.x)
	var heavy_mult: float = 1.32 if _burst_heavy else 1.0

	match _burst_weapon:
		"sword":
			# Slash spark diagonal tipis putih-emas
			var diag_ang: float = _burst_angle + (0.68 * _burst_flip)
			var sd: Vector2 = Vector2(cos(diag_ang), sin(diag_ang))
			var sn: Vector2 = Vector2(-sd.y, sd.x)
			var len_main: float = (18.0 + 10.0 * u) * heavy_mult
			var half_w: float = maxf(1.0, (2.2 if u < 0.45 else 1.0) * (1.2 if _burst_heavy else 1.0))
			var gold: Color = Color(1.0, 0.84, 0.36, step_a)
			_draw_convex_quad(
				(-sd * (len_main + 2.0)).round(),
				(sn * (half_w + 1.5)).round(),
				(sd * (len_main + 2.0)).round(),
				(-sn * (half_w + 1.5)).round(),
				ink
			)
			_draw_convex_quad(
				(-sd * len_main).round(),
				(sn * (half_w + 0.6)).round(),
				(sd * len_main).round(),
				(-sn * (half_w + 0.6)).round(),
				gold
			)
			_draw_convex_quad(
				(-sd * (len_main * 0.86)).round(),
				(sn * maxf(0.8, half_w * 0.5)).round(),
				(sd * (len_main * 0.86)).round(),
				(-sn * maxf(0.8, half_w * 0.5)).round(),
				white
			)
			if _burst_heavy and u < 0.65:
				var sub_len: float = 11.0 * (0.85 + u * 0.45)
				draw_line((-sn * sub_len).round(), (sn * sub_len).round(), gold, 2.0, false)
				draw_line((-sn * (sub_len * 0.78)).round(), (sn * (sub_len * 0.78)).round(), white, 1.0, false)
			if u < 0.42:
				_draw_pixel_starburst(Vector2.ZERO, 6.0 * heavy_mult, 2.0, 4, diag_ang, white)

		"greatsword":
			# Tebasan pedang besar: slash spark diagonal 1.25x lebih panjang & tebal + kilatan silang emas-baja
			var gs_mult: float = heavy_mult * 1.25
			var gs_ang: float = _burst_angle + (0.64 * _burst_flip)
			var gsd: Vector2 = Vector2(cos(gs_ang), sin(gs_ang))
			var gsn: Vector2 = Vector2(-gsd.y, gsd.x)
			var gs_len: float = (18.0 + 11.0 * u) * gs_mult
			var gs_w: float = maxf(1.5, (2.6 if u < 0.48 else 1.3) * (1.25 if _burst_heavy else 1.05))
			var gs_gold: Color = Color(1.0, 0.82, 0.32, step_a)
			_draw_convex_quad(
				(-gsd * (gs_len + 2.5)).round(),
				(gsn * (gs_w + 1.8)).round(),
				(gsd * (gs_len + 2.5)).round(),
				(-gsn * (gs_w + 1.8)).round(),
				ink
			)
			_draw_convex_quad(
				(-gsd * gs_len).round(),
				(gsn * (gs_w + 0.8)).round(),
				(gsd * gs_len).round(),
				(-gsn * (gs_w + 0.8)).round(),
				gs_gold
			)
			_draw_convex_quad(
				(-gsd * (gs_len * 0.88)).round(),
				(gsn * maxf(1.0, gs_w * 0.55)).round(),
				(gsd * (gs_len * 0.88)).round(),
				(-gsn * maxf(1.0, gs_w * 0.55)).round(),
				white
			)
			if u < 0.68:
				var gs_sub: float = (12.0 + u * 5.0) * (1.25 if _burst_heavy else 1.0)
				draw_line((-gsn * gs_sub).round(), (gsn * gs_sub).round(), ink, 3.0, false)
				draw_line((-gsn * (gs_sub * 0.9)).round(), (gsn * (gs_sub * 0.9)).round(), gs_gold, 2.0, false)
				draw_line((-gsn * (gs_sub * 0.72)).round(), (gsn * (gs_sub * 0.72)).round(), white, 1.0, false)
			if u < 0.48:
				_draw_pixel_starburst(Vector2.ZERO, 7.5 * gs_mult, 2.8 * heavy_mult, 4, gs_ang, white)

		"bow":
			# Tusukan anak panah: jarum angin putih-emas + pinggiran hijau/cyan tajam searah panah
			var bow_len: float = (20.0 + 12.0 * u) * heavy_mult
			var bow_back: float = 6.0 * heavy_mult
			var bow_w: float = (2.2 if u < 0.45 else 1.2) * heavy_mult
			var wind_col: Color = Color(0.46, 0.94, 0.78, step_a)
			var arrow_gold: Color = Color(1.0, 0.94, 0.70, step_a)
			_draw_tri(
				(-d_dir * (bow_back + 1.0) + n_dir * (bow_w + 1.0)).round(),
				(d_dir * (bow_len + 2.0)).round(),
				(-d_dir * (bow_back + 1.0) - n_dir * (bow_w + 1.0)).round(),
				ink,
				1.0
			)
			_draw_tri(
				(-d_dir * bow_back + n_dir * bow_w).round(),
				(d_dir * bow_len).round(),
				(-d_dir * bow_back - n_dir * bow_w).round(),
				wind_col,
				1.0
			)
			_draw_tri(
				(-d_dir * (bow_back * 0.45) + n_dir * maxf(0.8, bow_w * 0.48)).round(),
				(d_dir * (bow_len + 1.0)).round(),
				(-d_dir * (bow_back * 0.45) - n_dir * maxf(0.8, bow_w * 0.48)).round(),
				arrow_gold,
				1.0
			)
			var w_ring_pos: Vector2 = d_dir * (2.0 + u * 6.0)
			_draw_pixel_ring(w_ring_pos, (1.8 + u * 1.8) * heavy_mult, (5.0 + u * 6.5) * heavy_mult, wind_col, 1.0, _burst_angle, 18)
			if u < 0.40:
				draw_rect(Rect2(-1.0, -1.0, 3.0, 3.0), white)

		"staff", "archstaff":
			# Ledakan rune arkana radial: bintang 6-titik + cincin rune ungu-lumina & putih-emas
			var lumina_violet: Color = Color(0.68, 0.42, 1.0, step_a)
			var rune_gold: Color = Color(1.0, 0.94, 0.72, step_a)
			var r_rune: float = (6.0 + u * 11.0) * heavy_mult
			_draw_pixel_ring(Vector2.ZERO, r_rune + 1.0, r_rune + 1.0, ink, 1.0, 0.0, 22)
			_draw_pixel_ring(Vector2.ZERO, r_rune, r_rune, lumina_violet, 1.0, 0.0, 22)
			if u < 0.65:
				var s_mult: float = (1.1 if u < 0.30 else clampf(1.0 - (u - 0.30) / 0.35, 0.3, 1.0)) * heavy_mult
				_draw_pixel_starburst(Vector2.ZERO, 10.5 * s_mult, 4.2 * s_mult, 6, _burst_angle + u * 0.4, ink)
				_draw_pixel_starburst(Vector2.ZERO, 9.0 * s_mult, 3.4 * s_mult, 6, _burst_angle + u * 0.4, lumina_violet)
				_draw_pixel_starburst(Vector2.ZERO, 5.5 * s_mult, 2.0 * s_mult, 6, _burst_angle + u * 0.4, rune_gold)
			if u < 0.42:
				draw_rect(Rect2(-2.0, -2.0, 4.0, 4.0), white)

		"spear":
			# Jarum tusuk piercing flash + cincin kejut sempit searah tusukan
			var pierce_len: float = (22.0 + 11.0 * u) * heavy_mult
			var back_len: float = 7.0 * heavy_mult
			var w_out: float = (2.8 if u < 0.45 else 1.5) * heavy_mult
			var w_in: float = maxf(1.0, w_out * 0.52)
			var cyan: Color = Color(0.56, 0.90, 1.0, step_a)
			_draw_tri(
				(-d_dir * (back_len + 1.0) + n_dir * (w_out + 1.0)).round(),
				(d_dir * (pierce_len + 2.0)).round(),
				(-d_dir * (back_len + 1.0) - n_dir * (w_out + 1.0)).round(),
				ink,
				1.0
			)
			_draw_tri(
				(-d_dir * back_len + n_dir * w_out).round(),
				(d_dir * pierce_len).round(),
				(-d_dir * back_len - n_dir * w_out).round(),
				cyan,
				1.0
			)
			_draw_tri(
				(-d_dir * (back_len * 0.55) + n_dir * w_in).round(),
				(d_dir * (pierce_len + 1.0)).round(),
				(-d_dir * (back_len * 0.55) - n_dir * w_in).round(),
				white,
				1.0
			)
			# Cincin kejut sempit (Mach ring) tegak lurus arah tusukan
			var ring_pos: Vector2 = d_dir * (3.0 + u * 5.0)
			var ring_rx: float = (2.2 + u * 2.0) * heavy_mult
			var ring_ry: float = (6.5 + u * 8.5) * heavy_mult
			_draw_pixel_ring(ring_pos, ring_rx + 1.0, ring_ry + 1.0, cyan, 1.0, _burst_angle, 22)
			_draw_pixel_ring(ring_pos, ring_rx, ring_ry, white, 1.0, _burst_angle, 20)
			if _burst_heavy and u > 0.16:
				var ring2_pos: Vector2 = d_dir * (9.0 + u * 6.0)
				_draw_pixel_ring(ring2_pos, ring_rx * 0.72, ring_ry * 0.66, white, 1.0, _burst_angle, 16)

		"axe":
			# Tebasan lebar + garis robekan kasar + bintang pecah berat
			var ember: Color = Color(0.90, 0.30, 0.16, step_a) if _burst_heavy else Color(0.96, 0.56, 0.22, step_a)
			var cream: Color = Color(1.0, 0.94, 0.76, step_a)
			var segs: int = 8
			var arc_r: float = (13.0 + u * 7.0) * heavy_mult
			var arc_w: float = (5.5 if u < 0.50 else 3.0) * heavy_mult
			var a0: float = _burst_angle - 1.18 * _burst_flip
			var a1: float = _burst_angle + 1.18 * _burst_flip
			_ribbon_outer.resize(segs + 1)
			_ribbon_inner.resize(segs + 1)
			_ribbon_mid.resize(segs + 1)
			for k: int in range(segs + 1):
				var t: float = float(k) / float(segs)
				var ang: float = lerpf(a0, a1, t)
				var taper: float = 0.25 + 0.75 * sin(t * PI)
				var ca: float = cos(ang)
				var sa: float = sin(ang)
				_ribbon_outer[k] = Vector2(ca * arc_r, sa * arc_r * 0.78).round()
				_ribbon_inner[k] = Vector2(ca * maxf(2.0, arc_r - arc_w * taper), sa * maxf(2.0, arc_r - arc_w * taper) * 0.78).round()
				_ribbon_mid[k] = Vector2(ca * maxf(2.0, arc_r - arc_w * 0.48 * taper), sa * maxf(2.0, arc_r - arc_w * 0.48 * taper) * 0.78).round()
			_draw_ribbon_strip(_ribbon_outer, _ribbon_inner, ember)
			_draw_ribbon_strip(_ribbon_outer, _ribbon_mid, cream)
			# Dua garis robekan berat
			var gash_len: float = (13.0 + u * 5.0) * heavy_mult
			for side_s: float in [-3.0, 3.0]:
				var off_v: Vector2 = n_dir * side_s
				draw_line((off_v - d_dir * (gash_len * 0.5)).round(), (off_v + d_dir * gash_len).round(), ink, 3.0, false)
				draw_line((off_v - d_dir * (gash_len * 0.4)).round(), (off_v + d_dir * (gash_len * 0.9)).round(), white, 1.0, false)
			if u < 0.46:
				_draw_pixel_starburst(Vector2.ZERO, 9.0 * heavy_mult, 4.0 * heavy_mult, 5, _burst_angle + 0.3, white)

		"hammer":
			# Cincin gelombang kejut tanah + bintang benturan tebal
			var ground_c: Vector2 = Vector2(0.0, 7.0)
			var rx: float = (10.0 + u * 20.0) * heavy_mult
			var ry: float = rx * 0.46
			var dust_hi: Color = Color(0.95, 0.86, 0.66, step_a)
			var dust_lo: Color = Color(0.66, 0.52, 0.34, step_a)
			var gold_hot: Color = Color(1.0, 0.74, 0.24, step_a)
			_draw_pixel_ring(ground_c + Vector2(0.0, 1.0), rx + 1.0, ry + 1.0, dust_lo, 2.0, 0.0, 28)
			_draw_pixel_ring(ground_c, rx, ry, white if u < 0.28 else dust_hi, 2.0 if _burst_heavy else 1.0, 0.0, 28)
			if _burst_heavy:
				var rx2: float = (6.0 + u * 12.0) * heavy_mult
				_draw_pixel_ring(ground_c, rx2, rx2 * 0.46, gold_hot, 1.0, 0.0, 20)
			# Bintang benturan tebal (heavy impact starburst) di titik kontak
			if u < 0.72:
				var star_scale: float = (1.15 if u < 0.30 else clampf(1.0 - (u - 0.30) / 0.42, 0.25, 1.0)) * heavy_mult
				_draw_pixel_starburst(Vector2.ZERO, 13.5 * star_scale, 6.2 * star_scale, 7, _burst_angle * 0.5, ink)
				_draw_pixel_starburst(Vector2.ZERO, 11.5 * star_scale, 5.0 * star_scale, 7, _burst_angle * 0.5, gold_hot)
				_draw_pixel_starburst(Vector2.ZERO, 7.5 * star_scale, 3.2 * star_scale, 7, _burst_angle * 0.5, white)

		_:
			# Unarmed: gelombang kejut mikro putih tajam ala martial arts
			var rim: Color = Color(0.74, 0.90, 1.0, step_a)
			var r_micro: float = (4.5 + u * 9.5) * heavy_mult
			_draw_pixel_ring(Vector2.ZERO, r_micro + 1.0, r_micro + 1.0, rim, 1.0, 0.0, 20)
			_draw_pixel_ring(Vector2.ZERO, r_micro, r_micro, white, 1.0, 0.0, 20)
			if u < 0.55:
				var r0: float = 3.0 + u * 4.0
				var r1: float = (8.0 + u * 7.0) * heavy_mult
				for k: int in 4:
					var ang: float = _burst_angle + PI * 0.25 + float(k) * PI * 0.5
					var dv: Vector2 = Vector2(cos(ang), sin(ang))
					draw_line((dv * r0).round(), (dv * r1).round(), ink, 2.0, false)
					draw_line((dv * r0).round(), (dv * r1).round(), white, 1.0, false)
			if u < 0.35:
				var csz: float = 4.0 if _burst_heavy else 3.0
				draw_rect(Rect2(-roundf(csz * 0.5), -roundf(csz * 0.5), csz, csz), white)


static func _is_low_visual_quality() -> bool:
	return GameStateStore.ref != null and not GameStateStore.ref.visual_quality_high


## Environmental VFX: reaksi permukaan (daun/kerikil/salju/air) + retakan tanah sementara pada hantaman berat.
static func spawn_ground_reaction(
	parent: Node,
	world_pos: Vector2,
	dir: Vector2,
	heavy: bool,
	element_id: StringName = &"",
	force_in_headless: bool = false
) -> void:
	if parent == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return
	var low_q: bool = _is_low_visual_quality()
	var surface: StringName = _detect_surface()
	if heavy:
		var decal: EnvImpactVfx = EnvImpactVfx.new()
		decal._mode = Mode.GROUND_DECAL
		decal.global_position = world_pos.round()
		decal.z_index = -1
		decal._life = 2.6
		decal._decal_radius = 18.0
		if element_id in [&"fire", &"lightning", &"burn"]:
			decal._decal_kind = &"scorch"
		elif element_id in [&"ice", &"water", &"freeze"]:
			decal._decal_kind = &"frost"
		else:
			decal._decal_kind = &"crack"
		parent.add_child(decal)

	var fx: EnvImpactVfx = EnvImpactVfx.new()
	fx._mode = Mode.PARTICLES
	fx.global_position = world_pos.round()
	fx.z_index = 4
	fx._life = 0.65 if heavy else 0.42
	var base_ang: float = dir.angle() if dir.length_squared() > 0.01 else 0.0
	var count: int = (4 if heavy else 2) if low_q else (9 if heavy else 4)
	for i: int in count:
		var spread: float = randf_range(-1.35, 1.35) if not heavy else randf_range(-PI, PI)
		var ang: float = base_ang + spread
		var spd: float = randf_range(34.0, 92.0) * (1.25 if heavy else 0.85)
		var kind: StringName = &"grit"
		var col1: Color = Color(0.68, 0.58, 0.44, 1.0)
		var col2: Color = Color(0.36, 0.28, 0.20, 1.0)
		var grav: float = 320.0
		var drag: float = 2.4
		var bounce: float = 0.35
		var sz: float = 2.0 if (heavy and i % 2 == 0) else 1.5
		if surface == &"grass" and i % 2 == 0:
			kind = &"leaf"
			col1 = Color(0.42, 0.78, 0.34, 1.0)
			col2 = Color(0.22, 0.48, 0.20, 1.0)
			grav = 68.0
			drag = 3.2
			bounce = 0.0
		elif surface == &"water":
			col1 = Color(0.86, 0.96, 1.0, 0.95)
			col2 = Color(0.38, 0.74, 0.94, 0.85)
			grav = 260.0
			bounce = 0.2
		elif surface == &"snow":
			col1 = Color(0.95, 0.98, 1.0, 0.95)
			col2 = Color(0.68, 0.84, 0.96, 0.85)
			grav = 140.0
			bounce = 0.15
		elif surface == &"stone":
			col1 = Color(0.62, 0.64, 0.68, 1.0)
			col2 = Color(0.28, 0.30, 0.36, 1.0)
			grav = 420.0
			bounce = 0.42
		fx._particles.append({
			"pos": Vector2(randf_range(-4.0, 4.0), randf_range(-2.0, 2.0)),
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd * 0.55 - randf_range(26.0, 68.0)),
			"grav": grav,
			"drag": drag,
			"bounce": bounce,
			"floor_y": randf_range(1.0, 6.0),
			"size": sz,
			"col": col1,
			"col2": col2,
			"kind": kind,
			"seed": randf() * TAU,
			"stopped": false,
		})
	parent.add_child(fx)


## Percikan benturan & efek spesifik kelas senjata (unarmed, sword, greatsword, spear, axe, hammer, bow, staff).
## 100% hard-edge pixel art, ramah performa (auto queue_free).
static func spawn_weapon_hit_burst(
	parent: Node,
	pos: Vector2,
	dir: Vector2,
	weapon_type: String = "sword",
	is_heavy: bool = false,
	element_id: StringName = &"",
	force_in_headless: bool = false
) -> void:
	if parent == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return
	var low_q: bool = _is_low_visual_quality()
	var is_fire_w: bool = element_id == &"fire" or element_id == &"burn"
	var w_class: String = _normalize_burst_weapon(weapon_type)
	var d: Vector2 = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	var base_ang: float = d.angle()

	var burst: EnvImpactVfx = EnvImpactVfx.new()
	burst._mode = Mode.WEAPON_BURST
	burst.global_position = pos.round()
	burst.z_index = 13
	burst._burst_weapon = w_class
	burst._burst_angle = base_ang
	burst._burst_heavy = is_heavy
	burst._burst_flip = 1.0 if randf() < 0.5 else -1.0
	match w_class:
		"unarmed":
			burst._life = 0.125 if is_heavy else 0.095
		"sword":
			burst._life = 0.14 if is_heavy else 0.11
		"greatsword":
			burst._life = 0.17 if is_heavy else 0.135
		"spear":
			burst._life = 0.145 if is_heavy else 0.11
		"axe":
			burst._life = 0.165 if is_heavy else 0.13
		"hammer":
			burst._life = 0.21 if is_heavy else 0.16
		"bow":
			burst._life = 0.13 if is_heavy else 0.10
		"staff", "archstaff":
			burst._life = 0.16 if is_heavy else 0.125
		_:
			burst._life = 0.13 if is_heavy else 0.10
	parent.add_child(burst)

	if w_class == "hammer" and is_heavy:
		var decal: EnvImpactVfx = EnvImpactVfx.new()
		decal._mode = Mode.GROUND_DECAL
		decal.global_position = (pos + Vector2(0.0, 8.0)).round()
		decal.z_index = -1
		decal._life = 2.2
		decal._decal_radius = 16.0
		decal._decal_kind = &"crack"
		parent.add_child(decal)

	var fx: EnvImpactVfx = EnvImpactVfx.new()
	fx._force_unshaded = true
	fx._mode = Mode.PARTICLES
	fx.global_position = pos.round()
	fx.z_index = 12
	var count: int = 5
	match w_class:
		"unarmed":
			fx._life = 0.24 if is_heavy else 0.18
			count = (3 if is_heavy else 2) if low_q else (7 if is_heavy else 4)
			for i: int in count:
				var ang: float = base_ang + randf_range(-1.35, 1.35)
				var spd: float = randf_range(70.0, 145.0) * (1.2 if is_heavy else 0.95)
				fx._particles.append({
					"pos": Vector2.ZERO,
					"vel": Vector2(cos(ang) * spd, sin(ang) * spd),
					"grav": 40.0,
					"drag": 6.8,
					"bounce": 0.0,
					"floor_y": 14.0,
					"size": 1.5 if i % 2 == 0 else 1.0,
					"col": Color(1.0, 1.0, 1.0, 1.0),
					"col2": Color(0.76, 0.90, 1.0, 1.0),
					"kind": &"streak",
					"seed": randf() * TAU,
					"stopped": false,
				})
		"sword":
			fx._life = 0.30 if is_heavy else 0.22
			count = (4 if is_heavy else 2) if low_q else (9 if is_heavy else 5)
			var diag_base: float = base_ang + 0.68 * burst._burst_flip
			for i: int in count:
				var side_sign: float = 1.0 if i % 2 == 0 else -1.0
				var ang: float = diag_base + (0.0 if side_sign > 0.0 else PI) + randf_range(-0.32, 0.32)
				var spd: float = randf_range(95.0, 195.0) * (1.18 if is_heavy else 0.95)
				fx._particles.append({
					"pos": Vector2.ZERO,
					"vel": Vector2(cos(ang) * spd, sin(ang) * spd - randf_range(8.0, 26.0)),
					"grav": 180.0,
					"drag": 3.4,
					"bounce": 0.25,
					"floor_y": randf_range(9.0, 15.0),
					"size": 1.5,
					"col": Color(1.0, 0.99, 0.88, 1.0) if is_fire_w else COL_STEEL_WHITE,
					"col2": Color(1.0, 0.56, 0.20, 1.0) if is_fire_w else COL_STEEL_SILVER,
					"kind": &"streak",
					"seed": randf() * TAU,
					"stopped": false,
				})
		"spear":
			fx._life = 0.26 if is_heavy else 0.20
			count = (3 if is_heavy else 2) if low_q else (7 if is_heavy else 4)
			for i: int in count:
				var ang: float = base_ang + randf_range(-0.36, 0.36)
				var spd: float = randf_range(125.0, 230.0) * (1.18 if is_heavy else 0.95)
				fx._particles.append({
					"pos": d * randf_range(0.0, 5.0),
					"vel": Vector2(cos(ang) * spd, sin(ang) * spd),
					"grav": 70.0,
					"drag": 4.2,
					"bounce": 0.0,
					"floor_y": 18.0,
					"size": 1.5,
					"col": Color(1.0, 1.0, 1.0, 1.0),
					"col2": Color(0.52, 0.88, 1.0, 1.0),
					"kind": &"streak",
					"seed": randf() * TAU,
					"stopped": false,
				})
		"axe":
			fx._life = 0.44 if is_heavy else 0.34
			count = (6 if is_heavy else 3) if low_q else (12 if is_heavy else 7)
			for i: int in count:
				var ang: float = base_ang + randf_range(-1.15, 1.15)
				var is_chunk: bool = i % 3 != 0
				var spd: float = randf_range(68.0, 155.0) * (1.22 if is_heavy else 0.95)
				fx._particles.append({
					"pos": Vector2(randf_range(-3.0, 3.0), randf_range(-2.0, 2.0)),
					"vel": Vector2(cos(ang) * spd, sin(ang) * spd * 0.65 - randf_range(34.0, 74.0)),
					"grav": 430.0 if is_chunk else 240.0,
					"drag": 1.9,
					"bounce": 0.40 if is_chunk else 0.20,
					"floor_y": randf_range(8.0, 14.0),
					"size": (3.0 if (is_heavy and i % 2 == 0) else 2.0) if is_chunk else 1.5,
					"col": Color(0.96, 0.72, 0.36, 1.0) if is_chunk else COL_STEEL_WHITE,
					"col2": Color(0.58, 0.24, 0.12, 1.0) if is_chunk else (Color(0.94, 0.42, 0.16, 1.0) if is_fire_w else COL_STEEL_SILVER),
					"kind": &"chunk" if is_chunk else &"streak",
					"seed": randf() * TAU,
					"stopped": false,
				})
		"hammer":
			fx._life = 0.54 if is_heavy else 0.42
			count = (7 if is_heavy else 4) if low_q else (15 if is_heavy else 9)
			for i: int in count:
				var ang: float = TAU * float(i) / float(count) + randf_range(-0.22, 0.22)
				var is_rock: bool = i % 2 == 0
				var spd: float = randf_range(52.0, 132.0) * (1.25 if is_heavy else 0.92)
				fx._particles.append({
					"pos": Vector2(cos(ang) * 4.0, 6.0 + sin(ang) * 2.0),
					"vel": Vector2(cos(ang) * spd, sin(ang) * spd * 0.45 - (randf_range(48.0, 96.0) if is_rock else randf_range(16.0, 38.0))),
					"grav": 480.0 if is_rock else 65.0,
					"drag": 1.6 if is_rock else 4.2,
					"bounce": 0.45 if is_rock else 0.0,
					"floor_y": randf_range(8.0, 15.0),
					"size": (3.0 if (is_heavy and i % 4 == 0) else 2.0) if is_rock else (4.0 if is_heavy else 3.0),
					"col": Color(0.66, 0.65, 0.68, 1.0) if is_rock else Color(0.88, 0.80, 0.64, 1.0),
					"col2": Color(0.30, 0.30, 0.35, 1.0) if is_rock else Color(0.62, 0.52, 0.38, 1.0),
					"kind": &"chunk" if is_rock else &"dust",
					"seed": randf() * TAU,
					"stopped": false,
				})
		"greatsword":
			fx._life = 0.36 if is_heavy else 0.27
			count = (5 if is_heavy else 3) if low_q else (12 if is_heavy else 7)
			var gs_diag: float = base_ang + 0.64 * burst._burst_flip
			for i: int in count:
				var is_heavy_shard: bool = i % 3 == 0
				var side_sign: float = 1.0 if i % 2 == 0 else -1.0
				var ang: float = gs_diag + (0.0 if side_sign > 0.0 else PI) + randf_range(-0.40, 0.40)
				var spd: float = randf_range(95.0, 195.0) * 1.25 * (1.18 if is_heavy else 0.95)
				fx._particles.append({
					"pos": Vector2(randf_range(-2.0, 2.0), randf_range(-2.0, 2.0)),
					"vel": Vector2(cos(ang) * spd, sin(ang) * spd - randf_range(14.0, 38.0)),
					"grav": 260.0 if is_heavy_shard else 185.0,
					"drag": 2.4 if is_heavy_shard else 3.2,
					"bounce": 0.35 if is_heavy_shard else 0.25,
					"floor_y": randf_range(9.0, 15.0),
					"size": (3.0 if is_heavy else 2.5) if is_heavy_shard else 1.875,
					"col": Color(1.0, 0.96, 0.78, 1.0) if (is_fire_w or is_heavy_shard) else COL_STEEL_WHITE,
					"col2": Color(1.0, 0.56, 0.20, 1.0) if is_fire_w else (Color(0.96, 0.76, 0.30, 1.0) if is_heavy_shard else COL_STEEL_SILVER),
					"kind": &"chunk" if is_heavy_shard else &"streak",
					"seed": randf() * TAU,
					"stopped": false,
				})
		"bow":
			fx._life = 0.25 if is_heavy else 0.19
			count = (4 if is_heavy else 3) if low_q else (6 if is_heavy else 5)
			for i: int in count:
				var ang: float = base_ang + randf_range(-0.28, 0.28)
				var spd: float = randf_range(135.0, 235.0) * (1.15 if is_heavy else 0.98)
				fx._particles.append({
					"pos": d * randf_range(0.0, 4.0),
					"vel": Vector2(cos(ang) * spd, sin(ang) * spd),
					"grav": 28.0,
					"drag": 4.4,
					"bounce": 0.0,
					"floor_y": 20.0,
					"size": 1.6 if i % 2 == 0 else 1.3,
					"col": Color(1.0, 0.97, 0.78, 1.0),
					"col2": Color(1.0, 0.58, 0.22, 1.0) if is_fire_w else Color(0.46, 0.94, 0.78, 1.0),
					"kind": &"needle",
					"seed": randf() * TAU,
					"stopped": false,
				})
		"staff", "archstaff":
			fx._life = 0.34 if is_heavy else 0.26
			count = (4 if is_heavy else 3) if low_q else (8 if is_heavy else 6)
			for i: int in count:
				var ang: float = TAU * float(i) / float(count) + randf_range(-0.18, 0.18)
				var spd: float = randf_range(64.0, 124.0) * (1.18 if is_heavy else 0.96)
				fx._particles.append({
					"pos": Vector2(cos(ang) * 2.0, sin(ang) * 2.0),
					"vel": Vector2(cos(ang) * spd, sin(ang) * spd),
					"grav": 12.0,
					"drag": 4.6,
					"bounce": 0.0,
					"floor_y": 24.0,
					"size": 2.0 if (is_heavy or i % 2 == 0) else 1.5,
					"col": Color(1.0, 0.96, 0.80, 1.0),
					"col2": Color(1.0, 0.56, 0.24, 1.0) if is_fire_w else Color(0.68, 0.42, 1.0, 1.0),
					"kind": &"rune_star",
					"seed": randf() * TAU,
					"stopped": false,
				})
	parent.add_child(fx)


## Impact VFX: 1-frame Impact Cross kontras tinggi (crit/finisher) + percikan spesifik jenis musuh.
static func spawn_hit_reaction(
	parent: Node,
	world_pos: Vector2,
	hit_dir: Vector2,
	enemy_id: StringName,
	is_heavy_or_crit: bool,
	element_id: StringName = &"",
	force_in_headless: bool = false
) -> void:
	if parent == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return
	var low_q: bool = _is_low_visual_quality()
	var is_fire_hit: bool = element_id == &"fire" or element_id == &"burn"
	var base_ang: float = hit_dir.angle() if hit_dir.length_squared() > 0.01 else 0.0
	if is_heavy_or_crit:
		var cross: EnvImpactVfx = EnvImpactVfx.new()
		cross._mode = Mode.IMPACT_CROSS
		cross.global_position = world_pos.round()
		cross.z_index = 12
		cross._life = 0.085
		cross._cross_angle = base_ang + randf_range(-0.35, 0.35)
		cross._cross_col = Color(1.0, 0.95, 0.78, 1.0)
		parent.add_child(cross)

	var fx: EnvImpactVfx = EnvImpactVfx.new()
	fx._mode = Mode.PARTICLES
	fx.global_position = world_pos.round()
	fx.z_index = 11
	fx._life = 0.34 if is_heavy_or_crit else 0.24
	var is_slime: bool = enemy_id in [&"slime", &"ember_slime", &"shroom"]
	var is_stone: bool = enemy_id in [&"golem", &"golemi", &"golemk", &"mimic"]
	var count: int = (4 if is_heavy_or_crit else 2) if low_q else (8 if is_heavy_or_crit else 4)
	for i: int in count:
		var ang: float = base_ang + randf_range(-0.85, 0.85)
		var spd: float = randf_range(75.0, 175.0) * (1.25 if is_heavy_or_crit else 0.9)
		var kind: StringName = &"streak"
		var c1: Color = Color(1.0, 0.98, 0.84, 1.0) if is_fire_hit else COL_STEEL_WHITE
		var c2: Color = Color(1.0, 0.56, 0.20, 1.0) if is_fire_hit else COL_STEEL_SILVER
		var grav: float = 280.0
		var bounce: float = 0.4
		var sz: float = 2.0
		if is_slime:
			kind = &"grit"
			c1 = Color(1.0, 0.58, 0.22, 1.0) if enemy_id == &"ember_slime" else Color(0.55, 0.92, 0.52, 1.0)
			c2 = Color(0.72, 0.22, 0.08, 1.0) if enemy_id == &"ember_slime" else Color(0.24, 0.56, 0.26, 1.0)
			grav = 340.0
			bounce = 0.5
		elif is_stone:
			kind = &"grit" if i % 2 == 0 else &"streak"
			c1 = Color(0.76, 0.78, 0.82, 1.0) if kind == &"grit" else (Color(1.0, 0.96, 0.72, 1.0) if is_fire_hit else COL_STEEL_WHITE)
			c2 = Color(0.32, 0.34, 0.40, 1.0) if kind == &"grit" else (Color(1.0, 0.62, 0.22, 1.0) if is_fire_hit else COL_STEEL_SILVER)
			grav = 460.0
			bounce = 0.45
		fx._particles.append({
			"pos": Vector2.ZERO,
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd - randf_range(16.0, 48.0)),
			"grav": grav,
			"drag": 2.2,
			"bounce": bounce,
			"floor_y": randf_range(8.0, 15.0),
			"size": sz,
			"col": c1,
			"col2": c2,
			"kind": kind,
			"seed": randf() * TAU,
			"stopped": false,
		})
	parent.add_child(fx)


func _draw_pixel_slash(u: float) -> void:
	# 100% hard-edge 2-tone pixel slash ala F47G5f5G2VE (putih murni di tepi luar + aksen tipis di dalam, 1-2 frame snappy!)
	var a: float = 1.0 if u < 0.55 else clampf((1.0 - u) / 0.45, 0.0, 1.0)
	if a <= 0.05:
		return
	var ux: float = cos(_slash_angle)
	var uy: float = sin(_slash_angle)
	var nx: float = -uy
	var ny: float = ux
	var white_col: Color = Color(1.0, 1.0, 1.0, a)
	var acc_col: Color = Color(_slash_accent.r, _slash_accent.g, _slash_accent.b, a)
	if _slash_is_thrust:
		# Tusukan tombak 2-tone lancip lurus (2 pasang segitiga simetris, zero-alloc)
		var len_f: float = _slash_radius * (1.15 + u * 0.25)
		var w_out: float = 3.2 * (1.0 - u * 0.45)
		var w_in: float = 1.8 * (1.0 - u * 0.45)
		var a_l: Vector2 = Vector2(-ux * 6.0 + nx * w_out, -uy * 6.0 + ny * w_out).round()
		var a_tip: Vector2 = Vector2(ux * len_f, uy * len_f).round()
		var a_r: Vector2 = Vector2(-ux * 6.0 - nx * w_out, -uy * 6.0 - ny * w_out).round()
		var a_tail: Vector2 = Vector2(-ux * 2.0, -uy * 2.0).round()
		_draw_tri(a_l, a_tip, a_tail, acc_col, 0.5)
		_draw_tri(a_tip, a_r, a_tail, acc_col, 0.5)
		var w_l: Vector2 = Vector2(-ux * 3.0 + nx * w_in, -uy * 3.0 + ny * w_in).round()
		var w_tip: Vector2 = Vector2(ux * (len_f + 3.0), uy * (len_f + 3.0)).round()
		var w_r: Vector2 = Vector2(-ux * 3.0 - nx * w_in, -uy * 3.0 - ny * w_in).round()
		var w_tail: Vector2 = Vector2(ux * 1.0, uy * 1.0).round()
		_draw_tri(w_l, w_tip, w_tail, white_col, 0.5)
		_draw_tri(w_tip, w_r, w_tail, white_col, 0.5)
		return
	# Sabit datar top-down rapat di depan karakter (sweep -1.15..+1.15 rad, zero-alloc buffers)
	var segs: int = 12
	var start_a: float = _slash_angle - 1.12 * _slash_flip + u * 0.42 * _slash_flip
	var end_a: float = _slash_angle + 1.08 * _slash_flip
	var rx: float = _slash_radius
	var ry: float = _slash_radius * 0.64
	_ribbon_outer.resize(segs + 1)
	_ribbon_mid.resize(segs + 1)
	_ribbon_inner.resize(segs + 1)
	var max_w: float = (5.2 if u < 0.5 else 3.0)
	var acc_w: float = (2.4 if u < 0.5 else 1.2)
	for k: int in range(segs + 1):
		var t: float = float(k) / float(segs)
		var ang: float = lerpf(start_a, end_a, t)
		var taper: float = sin(t * PI)
		var w_w: float = max_w * taper
		var w_a: float = (max_w + acc_w) * taper
		var ca: float = cos(ang)
		var sa: float = sin(ang)
		_ribbon_outer[k] = Vector2(ca * rx, sa * ry).round()
		_ribbon_mid[k] = Vector2(ca * maxf(2.0, rx - w_w), sa * maxf(2.0, ry - w_w * 0.64)).round()
		_ribbon_inner[k] = Vector2(ca * maxf(2.0, rx - w_a), sa * maxf(2.0, ry - w_a * 0.64)).round()
	_draw_ribbon_strip(_ribbon_outer, _ribbon_inner, acc_col)
	_draw_ribbon_strip(_ribbon_outer, _ribbon_mid, white_col)


## Slash piksel solid 2-tone super snappy ala F47G5f5G2VE (putih murni + aksen tipis, 1-2 frame).
static func spawn_pixel_slash(
	parent: Node,
	world_pos: Vector2,
	dir: Vector2,
	combo_step: int,
	weapon_type: String = "sword",
	force_in_headless: bool = false
) -> void:
	if parent == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return
	var d: Vector2 = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	var fx: EnvImpactVfx = EnvImpactVfx.new()
	fx._mode = Mode.PIXEL_SLASH
	fx.global_position = (world_pos + d * 10.0).round()
	fx.z_index = -1 if d.y < -0.35 else 6
	fx._life = 0.095 if combo_step < 3 else 0.115
	fx._slash_angle = d.angle()
	fx._slash_radius = 22.0 if combo_step >= 3 else 18.0
	fx._slash_flip = 1.0 if (combo_step % 2 == 1) else -1.0
	fx._slash_is_thrust = weapon_type == "spear" and combo_step != 2
	if combo_step >= 3:
		fx._slash_accent = Color(0.88, 0.22, 0.18, 1.0)
	elif weapon_type == "axe" or weapon_type == "hammer" or weapon_type == "greatsword":
		fx._slash_accent = Color(0.95, 0.72, 0.28, 1.0)
	else:
		fx._slash_accent = Color(0.54, 0.80, 0.94, 1.0)
	parent.add_child(fx)


## Motion VFX: garis kecepatan ramping (speed streaks) saat dodge/roll agar terasa cepat & responsif.
static func spawn_dodge_streak(
	parent: Node,
	world_pos: Vector2,
	dir: Vector2,
	force_in_headless: bool = false
) -> void:
	if parent == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return
	var streak_cnt: int = 2 if _is_low_visual_quality() else 4
	var fx: EnvImpactVfx = EnvImpactVfx.new()
	fx._mode = Mode.PARTICLES
	fx.global_position = world_pos.round() + Vector2(0.0, -8.0)
	fx.z_index = 5
	fx._life = 0.22
	var back_ang: float = (-dir).angle() if dir.length_squared() > 0.01 else PI
	var n_vec: Vector2 = Vector2(-sin(back_ang), cos(back_ang))
	for i: int in streak_cnt:
		var lat: float = (float(i) - float(streak_cnt - 1) * 0.5) * 3.8
		var spd: float = randf_range(65.0, 125.0)
		fx._particles.append({
			"pos": n_vec * lat,
			"vel": Vector2(cos(back_ang) * spd, sin(back_ang) * spd),
			"grav": 0.0,
			"drag": 4.2,
			"bounce": 0.0,
			"floor_y": 999.0,
			"size": 1.5,
			"col": Color(0.96, 0.99, 1.0, 0.92),
			"col2": Color(0.54, 0.82, 0.96, 0.72),
			"kind": &"streak",
			"seed": randf() * TAU,
			"stopped": false,
		})
	parent.add_child(fx)


static func _detect_surface() -> StringName:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return &"grass"
	var rid: StringName = WorldLayout.id_from_path(gs.current_map)
	if rid == &"snow":
		return &"snow"
	if rid in [&"cave", &"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah"]:
		return &"stone"
	if rid == &"desa_pesisir":
		return &"water"
	return &"grass"

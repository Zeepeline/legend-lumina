class_name WaterShimmerLayer
extends Node2D
## Efek shoreline foam (buih pantai berombak), kilau ombak, & riak air animasi (z_index = -5).
## Dioptimalkan dengan kamera-culling, throttle 15 FPS, dan array datar bertipe agar hemat CPU/GPU.

const REDRAW_STEP: float = 0.066
const CULL_MARGIN_PROC: float = 48.0
const CULL_MARGIN_DRAW: float = 24.0
const JAG_PROFILE: Array[float] = [1.0, 2.0, 1.0, 1.0, 2.0, 1.0, 2.0, 1.0]

var _shore_p0: PackedVector2Array = PackedVector2Array()
var _shore_p1: PackedVector2Array = PackedVector2Array()
var _shore_n: PackedVector2Array = PackedVector2Array()
var _shore_ph: PackedFloat32Array = PackedFloat32Array()

var _glint_pos: PackedVector2Array = PackedVector2Array()
var _glint_len: PackedFloat32Array = PackedFloat32Array()
var _glint_ph: PackedFloat32Array = PackedFloat32Array()
var _glint_spd: PackedFloat32Array = PackedFloat32Array()

var _sparkle_pos: PackedVector2Array = PackedVector2Array()
var _sparkle_ph: PackedFloat32Array = PackedFloat32Array()
var _sparkle_spd: PackedFloat32Array = PackedFloat32Array()

var _ripple_pos: PackedVector2Array = PackedVector2Array()
var _ripple_ph: PackedFloat32Array = PackedFloat32Array()
var _ripple_spd: PackedFloat32Array = PackedFloat32Array()

var _local_bounds: Rect2 = Rect2()
var _has_bounds: bool = false
var _time: float = 0.0
var _redraw_accum: float = 0.0


func setup_from_water_layer(water: TileMapLayer) -> void:
	z_index = -5
	_clear_all()
	if water == null:
		return
	var cells: Array[Vector2i] = water.get_used_cells()
	_populate_from_cells(cells)


func setup_from_terrain_layer(terrain: TileMapLayer) -> void:
	z_index = -5
	_clear_all()
	if terrain == null:
		return
	var edge_layer: TileMapLayer = null
	if terrain.get_parent() != null:
		edge_layer = terrain.get_parent().get_node_or_null("GroundEdge") as TileMapLayer
	var water_cells: Array[Vector2i] = []
	var steep_cells: Dictionary = {}
	for cell: Vector2i in terrain.get_used_cells():
		var ac: Vector2i = terrain.get_cell_atlas_coords(cell)
		if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
			water_cells.append(cell)
			if edge_layer != null:
				var eac: Vector2i = edge_layer.get_cell_atlas_coords(cell)
				if eac.y >= 14 and eac.y <= 17:
					steep_cells[cell] = true
	_populate_from_cells(water_cells, steep_cells)


func _clear_all() -> void:
	_shore_p0.clear()
	_shore_p1.clear()
	_shore_n.clear()
	_shore_ph.clear()
	_glint_pos.clear()
	_glint_len.clear()
	_glint_ph.clear()
	_glint_spd.clear()
	_sparkle_pos.clear()
	_sparkle_ph.clear()
	_sparkle_spd.clear()
	_ripple_pos.clear()
	_ripple_ph.clear()
	_ripple_spd.clear()
	_local_bounds = Rect2()
	_has_bounds = false
	set_process(false)


func _populate_from_cells(cells: Array[Vector2i], steep_cells: Dictionary = {}) -> void:
	if cells.is_empty():
		set_process(false)
		return
	var wset: Dictionary = {}
	var min_x: int = 999999
	var max_x: int = -999999
	var min_y: int = 999999
	var max_y: int = -999999
	for c: Vector2i in cells:
		wset[c] = true
		min_x = mini(min_x, c.x)
		max_x = maxi(max_x, c.x)
		min_y = mini(min_y, c.y)
		max_y = maxi(max_y, c.y)

	_local_bounds = Rect2(
		float(min_x) * 16.0 - 8.0,
		float(min_y) * 16.0 - 8.0,
		float(max_x - min_x + 1) * 16.0 + 16.0,
		float(max_y - min_y + 1) * 16.0 + 16.0
	)
	_has_bounds = true

	for cell: Vector2i in cells:
		var h: int = absi(cell.x * 73856093 ^ cell.y * 19349663)
		var x0: float = float(cell.x) * 16.0
		var y0: float = float(cell.y) * 16.0
		var ph: float = float(h % 628) * 0.01
		var is_steep: bool = steep_cells.has(cell)
		var has_n: bool = cell.y > min_y and not wset.has(cell + Vector2i(0, -1))
		var has_s: bool = cell.y < max_y and not wset.has(cell + Vector2i(0, 1))
		var has_w: bool = cell.x > min_x and not wset.has(cell + Vector2i(-1, 0))
		var has_e: bool = cell.x < max_x and not wset.has(cell + Vector2i(1, 0))

		# Deteksi tepian pantai (jangan gambar buih di sisi yang menyentuh batas luar peta agar sungai antar-wilayah mulus)
		if is_steep:
			# Bantaran curam Opsi B: geser garis buih tepat ke kaki tebing 3/4 agar tidak menimpa rumput/dinding!
			var hx0: float = x0 + (5.5 if has_w else 1.0)
			var hx1: float = x0 + (10.5 if has_e else 15.0)
			var wall_foot_y: float = 9.5 if (has_n and has_s) else 12.5
			if has_n and hx1 - hx0 >= 3.0:
				_shore_p0.append(Vector2(hx0, y0 + wall_foot_y))
				_shore_p1.append(Vector2(hx1, y0 + wall_foot_y))
				_shore_n.append(Vector2(0.0, 1.0))
				_shore_ph.append(ph)
			if has_s and hx1 - hx0 >= 3.0:
				_shore_p0.append(Vector2(hx0, y0 + 11.5))
				_shore_p1.append(Vector2(hx1, y0 + 11.5))
				_shore_n.append(Vector2(0.0, -1.0))
				_shore_ph.append(ph)
			var vy0: float = y0 + (wall_foot_y if has_n else 1.0)
			var vy1: float = y0 + (11.5 if has_s else 15.0)
			if has_w and vy1 - vy0 >= 3.0:
				_shore_p0.append(Vector2(x0 + 5.5, vy0))
				_shore_p1.append(Vector2(x0 + 5.5, vy1))
				_shore_n.append(Vector2(1.0, 0.0))
				_shore_ph.append(ph)
			if has_e and vy1 - vy0 >= 3.0:
				_shore_p0.append(Vector2(x0 + 10.5, vy0))
				_shore_p1.append(Vector2(x0 + 10.5, vy1))
				_shore_n.append(Vector2(-1.0, 0.0))
				_shore_ph.append(ph)
		else:
			if has_n:
				_shore_p0.append(Vector2(x0 + 1.0, y0 + 2.5))
				_shore_p1.append(Vector2(x0 + 15.0, y0 + 2.5))
				_shore_n.append(Vector2(0.0, 1.0))
				_shore_ph.append(ph)
			if has_s:
				_shore_p0.append(Vector2(x0 + 1.0, y0 + 13.5))
				_shore_p1.append(Vector2(x0 + 15.0, y0 + 13.5))
				_shore_n.append(Vector2(0.0, -1.0))
				_shore_ph.append(ph)
			if has_w:
				_shore_p0.append(Vector2(x0 + 2.5, y0 + 1.0))
				_shore_p1.append(Vector2(x0 + 2.5, y0 + 15.0))
				_shore_n.append(Vector2(1.0, 0.0))
				_shore_ph.append(ph)
			if has_e:
				_shore_p0.append(Vector2(x0 + 13.5, y0 + 1.0))
				_shore_p1.append(Vector2(x0 + 13.5, y0 + 15.0))
				_shore_n.append(Vector2(-1.0, 0.0))
				_shore_ph.append(ph)

		# Hindari menaruh kilau/bintang air di atas dinding/sudut tebing kering pada sel tepi curam!
		if is_steep:
			continue

		if h % 5 == 0:
			_glint_pos.append(Vector2(x0 + float(h % 10) + 3.0, y0 + float((h / 7) % 10) + 3.0))
			_glint_len.append(4.0 + float(h % 5))
			_glint_ph.append(ph)
			_glint_spd.append(1.4 + float(h % 10) * 0.12)
		elif h % 11 == 0:
			_sparkle_pos.append(Vector2(floorf(x0 + 3.0 + float(h % 10)), floorf(y0 + 3.0 + float((h / 13) % 10))))
			_sparkle_ph.append(float(h % 314) * 0.02)
			_sparkle_spd.append(1.6 + float(h % 7) * 0.22)
		elif h % 17 == 0:
			_ripple_pos.append(Vector2(x0 + 8.0, y0 + 8.0))
			_ripple_ph.append(float(h % 100) * 0.01)
			_ripple_spd.append(0.35 + float(h % 5) * 0.06)

	var has_any: bool = (
		not _shore_p0.is_empty()
		or not _glint_pos.is_empty()
		or not _sparkle_pos.is_empty()
		or not _ripple_pos.is_empty()
	)
	set_process(has_any)


func _get_visible_local_rect(margin: float) -> Rect2:
	var vp: Viewport = get_viewport()
	if vp == null:
		return Rect2()
	var cam: Camera2D = vp.get_camera_2d()
	if cam == null or cam.zoom.x <= 0.0 or cam.zoom.y <= 0.0:
		return Rect2()
	var half: Vector2 = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(margin, margin)
	var center_local: Vector2 = cam.get_screen_center_position() - global_position
	return Rect2(center_local - half, half * 2.0)


func _process(delta: float) -> void:
	_time += delta
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _has_bounds:
		var vis: Rect2 = _get_visible_local_rect(CULL_MARGIN_PROC)
		if vis.size != Vector2.ZERO and not vis.intersects(_local_bounds):
			return
	queue_redraw()


func _draw() -> void:
	var vis: Rect2 = _get_visible_local_rect(CULL_MARGIN_DRAW)
	var cull: bool = vis.size != Vector2.ZERO
	if cull and _has_bounds and not vis.intersects(_local_bounds):
		return
	var min_x: float = vis.position.x
	var max_x: float = vis.end.x
	var min_y: float = vis.position.y
	var max_y: float = vis.end.y

	# 1) Buih tepian pantai pixel-art bergerigi tipis (1-2px) mengikuti kontur gerigi pantai + riak luar 1px
	var foam_col: Color = Color(0.88, 0.98, 0.97, 0.68)
	var shore_count: int = _shore_p0.size()
	for si: int in shore_count:
		var p0: Vector2 = _shore_p0[si]
		if cull and (p0.x < min_x or p0.x > max_x or p0.y < min_y or p0.y > max_y):
			continue
		var p1: Vector2 = _shore_p1[si]
		var n: Vector2 = _shore_n[si]
		var ph: float = _shore_ph[si]
		var wave: float = sin(_time * 2.0 + ph) * 0.5 + 0.5
		var pulse: float = roundf(wave)
		var is_horiz: bool = absf(n.y) > 0.5
		var wave2: float = fmod(_time * 0.55 + ph * 0.16, 1.0)
		var a2: float = (1.0 - wave2) * 0.55
		var r2_col: Color = Color(0.95, 1.0, 0.99, a2)
		var off2: float = roundf(1.5 + wave2 * 2.0)
		var ph_i: int = int(ph * 10.0)

		for i: int in 8:
			var t0: float = float(i) * 0.125
			var seg_pos: Vector2 = p0.lerp(p1, t0)
			var depth: float = JAG_PROFILE[(i + ph_i) & 7] + pulse
			if is_horiz:
				var fy: float = seg_pos.y if n.y > 0.0 else (seg_pos.y - depth)
				draw_rect(Rect2(floorf(seg_pos.x), floorf(fy), 2.0, depth), foam_col)
				if a2 > 0.10 and ((i & 1) == 0 or i == 3):
					var ry: float = seg_pos.y + n.y * (depth + off2)
					draw_rect(Rect2(floorf(seg_pos.x), floorf(ry), 2.0, 1.0), r2_col)
			else:
				var fx: float = seg_pos.x if n.x > 0.0 else (seg_pos.x - depth)
				draw_rect(Rect2(floorf(fx), floorf(seg_pos.y), depth, 2.0), foam_col)
				if a2 > 0.10 and ((i & 1) == 0 or i == 3):
					var rx: float = seg_pos.x + n.x * (depth + off2)
					draw_rect(Rect2(floorf(rx), floorf(seg_pos.y), 1.0, 2.0), r2_col)

	# 2) Kilau ombak horizontal pixel-aligned
	var glint_count: int = _glint_pos.size()
	for gi: int in glint_count:
		var p: Vector2 = _glint_pos[gi]
		if cull and (p.x < min_x or p.x > max_x or p.y < min_y or p.y > max_y):
			continue
		var ph: float = _glint_ph[gi]
		var spd: float = _glint_spd[gi]
		var wave: float = sin(_time * spd + ph)
		if wave > 0.20:
			var wlen: float = _glint_len[gi]
			var a: float = (wave - 0.20) * 0.50
			var drift: float = floorf(sin(_time * 0.8 + ph) * 2.5)
			draw_rect(Rect2(floorf(p.x + drift - wlen * 0.5), floorf(p.y), floorf(wlen), 1.0), Color(0.88, 0.97, 1.0, a))

	# 3) Cozy pixel water sparkles (bintang 4-titik berkedip — meredup saat hujan turun)
	var is_raining: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain"
	if not is_raining:
		var sp_count: int = _sparkle_pos.size()
		for spi: int in sp_count:
			var sp_pos: Vector2 = _sparkle_pos[spi]
			if cull and (sp_pos.x < min_x or sp_pos.x > max_x or sp_pos.y < min_y or sp_pos.y > max_y):
				continue
			var tw: float = sin(_time * _sparkle_spd[spi] + _sparkle_ph[spi])
			if tw > 0.52:
				var k: float = clampf((tw - 0.52) / 0.48, 0.0, 1.0)
				var sx: float = sp_pos.x
				var sy: float = sp_pos.y
				draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 0.99, 0.92, 0.55 + k * 0.45))
				if k > 0.35:
					var arm_col: Color = Color(0.82, 0.96, 1.0, k * 0.72)
					draw_rect(Rect2(sx - 1.0, sy, 1.0, 1.0), arm_col)
					draw_rect(Rect2(sx + 1.0, sy, 1.0, 1.0), arm_col)
					draw_rect(Rect2(sx, sy - 1.0, 1.0, 1.0), arm_col)
					draw_rect(Rect2(sx, sy + 1.0, 1.0, 1.0), arm_col)
				if k > 0.78:
					var tip_col: Color = Color(0.76, 0.93, 1.0, (k - 0.78) * 2.2)
					draw_rect(Rect2(sx - 2.0, sy, 1.0, 1.0), tip_col)
					draw_rect(Rect2(sx + 2.0, sy, 1.0, 1.0), tip_col)
					draw_rect(Rect2(sx, sy - 2.0, 1.0, 1.0), tip_col)
					draw_rect(Rect2(sx, sy + 2.0, 1.0, 1.0), tip_col)

	# 4) Riak air 1-px (tenang saat cerah; tetesan hujan padat berpercik saat hujan)
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	var rp_count: int = _ripple_pos.size()
	for rpi: int in rp_count:
		var p: Vector2 = _ripple_pos[rpi]
		if cull and (p.x < min_x or p.x > max_x or p.y < min_y or p.y > max_y):
			continue
		var spd: float = _ripple_spd[rpi] * (2.6 if is_raining else 1.0)
		var t: float = fmod(_time * spd + _ripple_ph[rpi], 1.0)
		var rx: float = 1.5 + t * (6.0 if is_raining else 5.2)
		var ry: float = 0.9 + t * (3.2 if is_raining else 2.8)
		var a: float = (1.0 - t) * (0.62 if is_raining else 0.34)
		if a > 0.04:
			_draw_pixel_ripple(p, rx, ry, Color(0.86, 0.97, 1.0, a))
			if is_raining and t < 0.22:
				draw_rect(Rect2(roundf(p.x), roundf(p.y - 1.0), 1.0, 2.0), Color(0.96, 1.0, 1.0, (1.0 - t / 0.22) * 0.85))
	# Saat hujan di Kualitas Tinggi, tambah riak tetesan hujan di titik-titik kilau ombak yang terlihat
	if is_raining and high:
		for i: int in range(0, glint_count, 2):
			var gp: Vector2 = _glint_pos[i]
			if cull and (gp.x < min_x or gp.x > max_x or gp.y < min_y or gp.y > max_y):
				continue
			var t2: float = fmod(_time * 1.45 + _glint_ph[i] * 0.37, 1.0)
			var a2: float = sin(t2 * PI) * 0.56
			if a2 > 0.05:
				_draw_pixel_ripple(gp, 1.4 + t2 * 4.6, 0.8 + t2 * 2.4, Color(0.84, 0.96, 1.0, a2))


func _draw_pixel_ripple(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var steps: int = maxi(10, int(roundf((rx + ry) * 3.0)))
	var prev: Vector2i = Vector2i(9999, 9999)
	for i: int in range(steps):
		var ang: float = TAU * float(i) / float(steps)
		var pt: Vector2i = Vector2i(int(roundf(center.x + cos(ang) * rx)), int(roundf(center.y + sin(ang) * ry)))
		if pt != prev:
			draw_rect(Rect2(float(pt.x), float(pt.y), 1.0, 1.0), col)
			prev = pt

class_name WaterShimmerLayer
extends Node2D
## Efek shoreline foam (buih pantai berombak), kilau ombak, & riak air animasi (z_index = -5).
## Sadar wilayah & progres cerita (teluk Desa Pesisir, Rawa & Sungai Senja pulih pasca `boss_witch`),
## dioptimalkan dengan kamera-culling, throttle FPS, Mode Hemat, dan array datar bertipe agar hemat CPU/GPU.

const REDRAW_STEP: float = 0.066
const REDRAW_STEP_LOW: float = 0.16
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

var _region_id: StringName = &""
var _local_bounds: Rect2 = Rect2()
var _has_bounds: bool = false
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _high_quality: bool = true
var _world_hour: float = 10.0
var _swamp_cleared: bool = false


func setup_from_water_layer(water: TileMapLayer, region_id: StringName = &"") -> void:
	z_index = -5
	_clear_all()
	if water == null:
		return
	_region_id = region_id if region_id != &"" else _detect_region_from_node(water.get_parent())
	var cells: Array[Vector2i] = water.get_used_cells()
	_populate_from_cells(cells)


func setup_from_terrain_layer(terrain: TileMapLayer, region_id: StringName = &"") -> void:
	z_index = -5
	_clear_all()
	if terrain == null:
		return
	var parent_node: Node = terrain.get_parent()
	_region_id = region_id if region_id != &"" else _detect_region_from_node(parent_node)
	var edge_layer: TileMapLayer = null
	if parent_node != null:
		edge_layer = parent_node.get_node_or_null("GroundEdge") as TileMapLayer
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


static func _detect_region_from_node(node: Node) -> StringName:
	if node == null:
		return &""
	if not node.scene_file_path.is_empty():
		var from_scene: StringName = WorldLayout.id_from_path(node.scene_file_path)
		if from_scene != &"":
			return from_scene
	var low_name: String = String(node.name).to_lower()
	if low_name.contains("pesisir"):
		return &"desa_pesisir"
	if low_name.contains("swamp") or low_name.contains("rawa"):
		return &"swamp"
	if low_name.contains("river") or low_name.contains("sungai"):
		return &"river"
	if low_name.contains("lake") or low_name.contains("danau"):
		return &"lake"
	return &""


func _ready() -> void:
	if _region_id == &"":
		_region_id = _detect_region_from_node(get_parent())
	if _region_id == &"" and _has_bounds:
		_region_id = WorldLayout.region_at(global_position + _local_bounds.get_center())
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"enemy_defeated") and not EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)
	_sync_world_state()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"enemy_defeated") and EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.disconnect(_on_enemy_defeated)


func _sync_world_state() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_high_quality = gs == null or gs.visual_quality_high
	_world_hour = gs.world_hour if gs != null else 10.0
	_swamp_cleared = gs != null and bool(gs.flags.get("boss_witch", false))
	if is_processing():
		queue_redraw()


func _on_time_changed(hour: float) -> void:
	_world_hour = hour
	if is_processing():
		queue_redraw()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	if is_processing():
		queue_redraw()


func _on_weather_changed(_mode: StringName) -> void:
	if is_processing():
		queue_redraw()


func _on_enemy_defeated(enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	if enemy_id == &"witch" or enemy_id == &"boss_witch":
		_sync_world_state()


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
	if not is_finite(delta):
		return
	var dt: float = maxf(0.0, delta)
	_time = fmod(_time + dt, TAU * 1000.0)
	_redraw_accum += dt
	var step_limit: float = REDRAW_STEP if _high_quality else REDRAW_STEP_LOW
	if _redraw_accum < step_limit:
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

	var high: bool = _high_quality and (GameStateStore.ref == null or GameStateStore.ref.visual_quality_high)
	var swamp_clean: bool = _swamp_cleared or (GameStateStore.ref != null and bool(GameStateStore.ref.flags.get("boss_witch", false)))
	var is_bay: bool = _region_id == &"desa_pesisir"
	var is_swamp_murky: bool = _region_id == &"swamp" and not swamp_clean
	var is_swamp_restored: bool = _region_id == &"swamp" and swamp_clean
	var is_river_restored: bool = _region_id == &"river" and swamp_clean
	var is_river_tainted: bool = _region_id == &"river" and not swamp_clean

	# Warna air & ritme ombak menyesuaikan identitas teluk, rawa/sungai pulih, dan jam senja/malam
	var golden_k: float = 0.0
	if _world_hour >= 16.0 and _world_hour < 18.8:
		golden_k = sin(((_world_hour - 16.0) / 2.8) * PI)
	var night_k: float = NightLightFx.night_factor(_world_hour)

	var foam_col: Color = Color(0.88, 0.98, 0.97, 0.68)
	var wave_spd: float = 2.0
	var glint_rgb: Color = Color(0.88, 0.97, 1.0, 1.0)
	var glint_mult: float = 1.0
	var sparkle_core_rgb: Color = Color(1.0, 0.99, 0.92, 1.0)
	var sparkle_arm_rgb: Color = Color(0.82, 0.96, 1.0, 1.0)

	if is_bay:
		# Teluk Desa Pesisir: buih laut lebih segar & ombak pantai sedikit lebih hidup
		foam_col = Color(0.92, 0.99, 1.0, 0.74)
		wave_spd = 2.45
		glint_rgb = Color(0.90, 0.99, 1.0, 1.0)
		glint_mult = 1.18
	elif is_swamp_murky:
		# Rawa Senja sebelum Morgath kalah: buih keruh zaitun, riak berat, tanpa kilau bintang cerah
		foam_col = Color(0.56, 0.76, 0.62, 0.44)
		wave_spd = 1.25
		glint_rgb = Color(0.62, 0.82, 0.68, 1.0)
		glint_mult = 0.55
	elif is_swamp_restored:
		# Rawa Senja pulih pasca boss_witch: buih mint jernih & kilau hangat kembali
		foam_col = Color(0.76, 0.98, 0.92, 0.66)
		wave_spd = 1.85
		glint_rgb = Color(0.78, 0.98, 0.92, 1.0)
		glint_mult = 0.96
		sparkle_arm_rgb = Color(0.70, 0.98, 0.88, 1.0)
	elif is_river_restored:
		# Jalur Sungai Senja pulih pasca boss_witch: aliran bening berkilau cerah
		foam_col = Color(0.90, 0.99, 0.98, 0.72)
		wave_spd = 2.15
		glint_rgb = Color(0.92, 0.99, 1.0, 1.0)
		glint_mult = 1.12
	elif is_river_tainted:
		# Sungai Senja sebelum Morgath kalah: sedikit redup oleh kabut hulu
		foam_col = Color(0.78, 0.90, 0.88, 0.58)
		glint_rgb = Color(0.76, 0.90, 0.92, 1.0)
		glint_mult = 0.84

	if golden_k > 0.02 and not is_swamp_murky:
		glint_rgb = glint_rgb.lerp(Color(1.0, 0.90, 0.66, 1.0), golden_k * 0.55)
		sparkle_core_rgb = sparkle_core_rgb.lerp(Color(1.0, 0.92, 0.62, 1.0), golden_k * 0.60)
		sparkle_arm_rgb = sparkle_arm_rgb.lerp(Color(1.0, 0.84, 0.56, 1.0), golden_k * 0.45)
	elif night_k > 0.05:
		glint_rgb = glint_rgb.lerp(Color(0.74, 0.88, 1.0, 1.0), night_k * 0.45)
		glint_mult *= lerpf(1.0, 0.76, night_k)

	# 1) Buih tepian pantai pixel-art bergerigi tipis (1-2px) mengikuti kontur gerigi pantai + riak luar 1px
	var shore_count: int = _shore_p0.size()
	for si: int in shore_count:
		var p0: Vector2 = _shore_p0[si]
		if cull and (p0.x < min_x or p0.x > max_x or p0.y < min_y or p0.y > max_y):
			continue
		var p1: Vector2 = _shore_p1[si]
		var n: Vector2 = _shore_n[si]
		var ph: float = _shore_ph[si]
		var wave: float = sin(_time * wave_spd + ph) * 0.5 + 0.5
		var pulse: float = roundf(wave)
		var is_horiz: bool = absf(n.y) > 0.5
		var ph_i: int = int(ph * 10.0)

		if high:
			var wave2: float = fmod(_time * (0.68 if is_bay else 0.55) + ph * 0.16, 1.0)
			var a2: float = (1.0 - wave2) * (0.62 if is_bay else 0.55)
			var r2_col: Color = Color(foam_col.r, foam_col.g, foam_col.b, a2)
			var off2: float = roundf(1.5 + wave2 * 2.0)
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
		else:
			# Mode Hemat Android: 4 sub-segmen lebar 4 px tanpa outer ripple sekunder (pangkas 50% draw_rect pantai)
			var seg_span: float = absf(p1.x - p0.x) if is_horiz else absf(p1.y - p0.y)
			var low_w: float = 4.0 if seg_span >= 11.0 else 2.0
			for i: int in 4:
				var t0: float = float(i) * 0.25
				var seg_pos: Vector2 = p0.lerp(p1, t0)
				var depth: float = JAG_PROFILE[((i << 1) + ph_i) & 7] + pulse
				if is_horiz:
					var fy: float = seg_pos.y if n.y > 0.0 else (seg_pos.y - depth)
					draw_rect(Rect2(floorf(seg_pos.x), floorf(fy), low_w, depth), foam_col)
				else:
					var fx: float = seg_pos.x if n.x > 0.0 else (seg_pos.x - depth)
					draw_rect(Rect2(floorf(fx), floorf(seg_pos.y), depth, low_w), foam_col)

	# 2) Kilau ombak horizontal pixel-aligned
	var glint_count: int = _glint_pos.size()
	var glint_step: int = 1 if high else 2
	for gi: int in range(0, glint_count, glint_step):
		var p: Vector2 = _glint_pos[gi]
		if cull and (p.x < min_x or p.x > max_x or p.y < min_y or p.y > max_y):
			continue
		var ph: float = _glint_ph[gi]
		var spd: float = _glint_spd[gi] * (1.15 if is_bay else 1.0)
		var wave: float = sin(_time * spd + ph)
		if wave > 0.20:
			var wlen: float = _glint_len[gi]
			var a: float = clampf((wave - 0.20) * 0.50 * glint_mult, 0.0, 0.72)
			var drift: float = floorf(sin(_time * 0.8 + ph) * 2.5)
			draw_rect(Rect2(floorf(p.x + drift - wlen * 0.5), floorf(p.y), floorf(wlen), 1.0), Color(glint_rgb.r, glint_rgb.g, glint_rgb.b, a))

	# 3) Cozy pixel water sparkles (bintang 4-titik berkedip — meredup saat hujan, rawa keruh, atau Mode Hemat)
	var is_raining: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.is_raining_active()
	if high and not is_raining and not is_swamp_murky:
		var sp_count: int = _sparkle_pos.size()
		var sp_alpha_mult: float = 1.12 if (is_bay or is_river_restored) else (0.90 if is_swamp_restored else 1.0)
		for spi: int in sp_count:
			var sp_pos: Vector2 = _sparkle_pos[spi]
			if cull and (sp_pos.x < min_x or sp_pos.x > max_x or sp_pos.y < min_y or sp_pos.y > max_y):
				continue
			var tw: float = sin(_time * _sparkle_spd[spi] + _sparkle_ph[spi])
			if tw > 0.52:
				var k: float = clampf((tw - 0.52) / 0.48, 0.0, 1.0)
				var sx: float = sp_pos.x
				var sy: float = sp_pos.y
				var core_a: float = clampf((0.55 + k * 0.45) * sp_alpha_mult, 0.0, 1.0)
				draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(sparkle_core_rgb.r, sparkle_core_rgb.g, sparkle_core_rgb.b, core_a))
				if k > 0.35:
					var arm_col: Color = Color(sparkle_arm_rgb.r, sparkle_arm_rgb.g, sparkle_arm_rgb.b, clampf(k * 0.72 * sp_alpha_mult, 0.0, 0.88))
					draw_rect(Rect2(sx - 1.0, sy, 1.0, 1.0), arm_col)
					draw_rect(Rect2(sx + 1.0, sy, 1.0, 1.0), arm_col)
					draw_rect(Rect2(sx, sy - 1.0, 1.0, 1.0), arm_col)
					draw_rect(Rect2(sx, sy + 1.0, 1.0, 1.0), arm_col)
				if k > 0.78:
					var tip_col: Color = Color(sparkle_arm_rgb.r, sparkle_arm_rgb.g, sparkle_arm_rgb.b, clampf((k - 0.78) * 2.2 * sp_alpha_mult, 0.0, 0.75))
					draw_rect(Rect2(sx - 2.0, sy, 1.0, 1.0), tip_col)
					draw_rect(Rect2(sx + 2.0, sy, 1.0, 1.0), tip_col)
					draw_rect(Rect2(sx, sy - 2.0, 1.0, 1.0), tip_col)
					draw_rect(Rect2(sx, sy + 2.0, 1.0, 1.0), tip_col)

	# 4) Riak air 1-px (tenang saat cerah; tetesan hujan padat berpercik saat hujan)
	var rp_count: int = _ripple_pos.size()
	var rp_step: int = 1 if high else 2
	for rpi: int in range(0, rp_count, rp_step):
		var p: Vector2 = _ripple_pos[rpi]
		if cull and (p.x < min_x or p.x > max_x or p.y < min_y or p.y > max_y):
			continue
		var spd: float = _ripple_spd[rpi] * (2.6 if is_raining else 1.0)
		var t: float = fmod(_time * spd + _ripple_ph[rpi], 1.0)
		var rx: float = 1.5 + t * (6.0 if is_raining else 5.2)
		var ry: float = 0.9 + t * (3.2 if is_raining else 2.8)
		var a: float = (1.0 - t) * (0.62 if is_raining else 0.34)
		if a > 0.04:
			_draw_pixel_ripple(p, rx, ry, Color(glint_rgb.r, glint_rgb.g, glint_rgb.b, a))
			if is_raining and high and t < 0.22:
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
				_draw_pixel_ripple(gp, 1.4 + t2 * 4.6, 0.8 + t2 * 2.4, Color(glint_rgb.r, glint_rgb.g, glint_rgb.b, a2))


func _draw_pixel_ripple(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var steps: int = maxi(10, int(roundf((rx + ry) * 3.0)))
	var prev: Vector2i = Vector2i(9999, 9999)
	for i: int in range(steps):
		var ang: float = TAU * float(i) / float(steps)
		var pt: Vector2i = Vector2i(int(roundf(center.x + cos(ang) * rx)), int(roundf(center.y + sin(ang) * ry)))
		if pt != prev:
			draw_rect(Rect2(float(pt.x), float(pt.y), 1.0, 1.0), col)
			prev = pt

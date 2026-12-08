class_name LivedInPropsRig
extends Node2D
## Properti keseharian reaktif ala Witchbrook (terhubung ke NpcLife, jam dunia, & cuaca):
## - Sepatu / bot hujan depan pintu rumah & asrama (hilang saat penghuni keluar, jadi bot hujan saat hujan)
## - Uap teh hangat, kue/teko, & lilin meja di kafe kampus saat jam buka
## - Gembor penyiram biru & kilau herba lembut di kebun herbal akademi
## - Jemuran warga di desa/permukiman (otomatis diangkat saat hujan turun atau malam)

const REDRAW_STEP: float = 0.066
const CULL_MARGIN: float = 112.0
const CUP_OFFSETS: Array[Vector2] = [
	Vector2(-11.0, -25.0),
	Vector2(11.0, -21.0),
]
const CLOTH_COLORS: Array[Color] = [
	Color(0.92, 0.88, 0.78, 1.0),
	Color(0.42, 0.64, 0.86, 1.0),
	Color(0.84, 0.44, 0.36, 1.0),
	Color(0.56, 0.76, 0.52, 1.0),
]

var _region_id: StringName = &""
var _doors: Array[Dictionary] = []
var _cafes: Array[Vector2] = []
var _cafe_baked_art: Array[bool] = []
var _gardens: Array[Vector2] = []
var _clotheslines: Array[Dictionary] = []

var _hour: float = 9.0
var _rain_intensity: float = 0.0
var _puddle_wetness: float = 0.0
var _high_quality: bool = true
var _t: float = 0.0
var _poll_acc: float = 0.0
var _redraw_accum: float = 0.0
var _overlay_bounds: Rect2 = Rect2()

var _ground_layer: _DoorstepGroundLayer = null
var _overlay_layer: _PropsOverlayLayer = null


class _DoorstepGroundLayer extends Node2D:
	var owner_rig: LivedInPropsRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_ground_props(self)


class _PropsOverlayLayer extends Node2D:
	var owner_rig: LivedInPropsRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_overlay_props(self)


func configure(rid: StringName, ysorted: Node) -> void:
	_region_id = rid
	_doors.clear()
	_cafes.clear()
	_cafe_baked_art.clear()
	_gardens.clear()
	_clotheslines.clear()

	# 1) Kumpulkan seluruh pintu rumah/asrama dari NpcLifeSpotDatabase
	var dorm_nodes: Dictionary = {}
	if rid == &"kakademi" and ysorted != null:
		var dw: Node2D = ysorted.get_node_or_null(^"AcadDormW") as Node2D
		var de: Node2D = ysorted.get_node_or_null(^"AcadDormE") as Node2D
		if dw != null:
			dorm_nodes["acad_dorm_w"] = dw.position + Vector2(-11.0, 2.0)
		if de != null:
			dorm_nodes["acad_dorm_e"] = de.position + Vector2(-11.0, 2.0)

	var spots: Array = NpcLifeSpotDatabase.get_spots(String(rid))
	for sp_v: Variant in spots:
		var sp: Dictionary = sp_v as Dictionary
		if str(sp.get("kind", "")) != "home" or not sp.has("door"):
			continue
		var sid: String = str(sp.get("id", ""))
		var door_pos: Vector2 = dorm_nodes.get(sid, sp["door"] as Vector2) as Vector2
		_doors.append({
			"spot": sp,
			"id": sid,
			"pos": door_pos,
			"boots": 0,
			"seed": absi(sid.hash()),
		})

	# 2) Deteksi meja kafe & kebun herbal di Akademi dari node YSorted
	if rid == &"kakademi" and ysorted != null:
		for ch: Node in ysorted.get_children():
			if not (ch is Node2D):
				continue
			var n: String = String(ch.name)
			if n.begins_with("AcadCafe"):
				_cafes.append((ch as Node2D).position)
				var cspr: Sprite2D = ch.get_node_or_null(^"Sprite2D") as Sprite2D
				var has_baked: bool = cspr != null and cspr.texture != null and cspr.texture.resource_path.contains("student_center/cafe_table_")
				_cafe_baked_art.append(has_baked)
			elif n == "AcadHerbGardenW":
				_gardens.append((ch as Node2D).position)

	# 3) Pasang tali jemuran di halaman rumah warga (area aman, bebas jalan & pintu)
	if rid == &"village":
		_clotheslines.append({"a": Vector2(246.0, 560.0), "b": Vector2(276.0, 560.0), "seed": 27})
	elif rid == &"kpermukiman":
		_clotheslines.append({"a": Vector2(246.0, 650.0), "b": Vector2(284.0, 650.0), "seed": 41})
		_clotheslines.append({"a": Vector2(500.0, 728.0), "b": Vector2(536.0, 728.0), "seed": 59})

	_compute_overlay_bounds()
	_sync_state(true)


func _compute_overlay_bounds() -> void:
	var has_pt: bool = false
	var min_p: Vector2 = Vector2.ZERO
	var max_p: Vector2 = Vector2.ZERO
	for cp: Vector2 in _cafes:
		if not has_pt:
			min_p = cp
			max_p = cp
			has_pt = true
		else:
			min_p = min_p.min(cp)
			max_p = max_p.max(cp)
	for gp: Vector2 in _gardens:
		if not has_pt:
			min_p = gp
			max_p = gp
			has_pt = true
		else:
			min_p = min_p.min(gp)
			max_p = max_p.max(gp)
	for cl: Dictionary in _clotheslines:
		for ep: Vector2 in [cl["a"] as Vector2, cl["b"] as Vector2]:
			if not has_pt:
				min_p = ep
				max_p = ep
				has_pt = true
			else:
				min_p = min_p.min(ep)
				max_p = max_p.max(ep)
	_overlay_bounds = Rect2(min_p - Vector2(64.0, 64.0), (max_p - min_p) + Vector2(128.0, 128.0)) if has_pt else Rect2()


func _ready() -> void:
	name = "LivedInPropsRig"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ground_layer = _DoorstepGroundLayer.new()
	_ground_layer.name = "DoorstepGround"
	_ground_layer.z_index = -2
	_ground_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ground_layer.owner_rig = self
	add_child(_ground_layer)

	_overlay_layer = _PropsOverlayLayer.new()
	_overlay_layer.name = "PropsOverlay"
	_overlay_layer.z_index = 4
	_overlay_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_overlay_layer.owner_rig = self
	add_child(_overlay_layer)

	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_env_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_env_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_sync_state(true)
	_update_process_mode()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_env_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_env_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_env_changed(_h: float) -> void:
	_sync_state(false)


func _on_weather_changed(_mode: StringName) -> void:
	_sync_state(false)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_update_process_mode()
	if _overlay_layer != null:
		_overlay_layer.queue_redraw()


func _update_process_mode() -> void:
	set_process(_high_quality and DisplayServer.get_name() != "headless")


func has_active_overlay_animation() -> bool:
	if not _high_quality:
		return false
	if not _cafes.is_empty() and (is_cafe_served(_hour, _rain_intensity) or is_cafe_candle_lit(_hour, _rain_intensity)):
		return true
	if not _gardens.is_empty() and _hour >= 6.5 and _hour < 19.0 and _rain_intensity < 0.45:
		return true
	if not _clotheslines.is_empty() and is_clothesline_hung(_hour, _rain_intensity, _puddle_wetness):
		return true
	return false


func _is_overlay_near_camera() -> bool:
	if _overlay_bounds.size == Vector2.ZERO:
		return true
	var vp: Viewport = get_viewport()
	var cam: Camera2D = vp.get_camera_2d() if vp != null else null
	if cam == null or cam.zoom.x <= 0.0 or cam.zoom.y <= 0.0:
		return true
	var half: Vector2 = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(CULL_MARGIN, CULL_MARGIN)
	var center_local: Vector2 = to_local(cam.get_screen_center_position())
	var cam_rect: Rect2 = Rect2(center_local - half, half * 2.0)
	return cam_rect.intersects(_overlay_bounds)


func _process(delta: float) -> void:
	_t += delta
	_poll_acc += delta
	if _poll_acc >= 0.45:
		_poll_acc = 0.0
		_sync_state(false)
	if DisplayServer.get_name() == "headless":
		return
	if not has_active_overlay_animation():
		_redraw_accum = 0.0
		return
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _overlay_layer != null and _is_overlay_near_camera():
		_overlay_layer.queue_redraw()


func _sync_state(force_redraw: bool) -> void:
	var prev_rain: float = _rain_intensity
	if GameStateStore.ref != null:
		_hour = GameStateStore.ref.world_hour
	if WeatherOverlay.ref != null:
		_rain_intensity = WeatherOverlay.ref.rain_intensity
		_puddle_wetness = WeatherOverlay.ref.puddle_wetness
	else:
		_rain_intensity = 0.0
		_puddle_wetness = 0.0

	var changed: bool = force_redraw or absf(_rain_intensity - prev_rain) > 0.05
	var map_key: String = String(_region_id)
	for i: int in _doors.size():
		var d: Dictionary = _doors[i]
		var sp: Dictionary = d["spot"] as Dictionary
		var cnt: int = compute_door_boots(map_key, sp, _hour, _rain_intensity)
		if cnt != int(d["boots"]):
			d["boots"] = cnt
			_doors[i] = d
			changed = true

	if changed:
		if _ground_layer != null:
			_ground_layer.queue_redraw()
		if _overlay_layer != null:
			_overlay_layer.queue_redraw()


static func compute_door_boots(map_key: String, spot: Dictionary, hour: float, rain_intensity: float) -> int:
	var occ: int = NpcLife.occupants(map_key, spot)
	if occ > 0:
		return mini(3, occ)
	var h: float = fposmod(hour, 24.0)
	var sid: String = str(spot.get("id", ""))
	if h >= 21.0 or h < 5.5:
		return 2 if sid.begins_with("acad_dorm") else 1
	if rain_intensity >= 0.45:
		return 1
	return 0


static func is_cafe_served(hour: float, rain_intensity: float) -> bool:
	var h: float = fposmod(hour, 24.0)
	return h >= 7.5 and h < 19.5 and rain_intensity < 0.38


static func is_cafe_candle_lit(hour: float, rain_intensity: float) -> bool:
	var h: float = fposmod(hour, 24.0)
	return h >= 16.5 and h < 22.0 and rain_intensity < 0.45


static func is_clothesline_hung(hour: float, rain_intensity: float, puddle_wetness: float) -> bool:
	var h: float = fposmod(hour, 24.0)
	return h >= 7.0 and h < 17.5 and rain_intensity < 0.12 and puddle_wetness < 0.18


func get_door_count() -> int:
	return _doors.size()


func get_active_boot_pairs() -> int:
	var total: int = 0
	for d: Dictionary in _doors:
		total += int(d.get("boots", 0))
	return total


func get_cafe_count() -> int:
	return _cafes.size()


func get_garden_count() -> int:
	return _gardens.size()


func _draw_ground_props(canvas: CanvasItem) -> void:
	var wet_boots: bool = _rain_intensity >= 0.15 or _puddle_wetness >= 0.25
	for d: Dictionary in _doors:
		var pos: Vector2 = d["pos"] as Vector2
		var x: float = roundf(pos.x)
		var y: float = roundf(pos.y)
		# Keset sabut hangat tepat di ambang pintu
		canvas.draw_rect(Rect2(x - 6.0, y, 12.0, 4.0), Color(0.32, 0.22, 0.13, 0.85))
		canvas.draw_rect(Rect2(x - 5.0, y + 1.0, 10.0, 2.0), Color(0.56, 0.42, 0.25, 0.90))
		var boots: int = int(d["boots"])
		if boots <= 0:
			continue
		var sd: int = int(d["seed"])
		for bi: int in boots:
			var bx: float = x + 8.0 + float(bi) * 6.0
			var by: float = y - 1.0 + float(bi % 2)
			_draw_boot_pair(canvas, bx, by, wet_boots, (sd + bi) % 3)

	# Gembor penyiram logam biru di samping kebun herbal akademi
	for gpos: Vector2 in _gardens:
		_draw_watering_can(canvas, roundf(gpos.x + 45.0), roundf(gpos.y - 5.0))


func _draw_boot_pair(canvas: CanvasItem, bx: float, by: float, wellies: bool, variant: int) -> void:
	# Bayangan tipis di bawah sepatu
	canvas.draw_rect(Rect2(bx - 1.0, by + 3.0, 6.0, 1.0), Color(0.08, 0.06, 0.05, 0.35))
	var main_col: Color
	var hi_col: Color
	if wellies:
		# Bot hujan karet hijau lumut ala Witchbrook
		main_col = Color(0.24, 0.50, 0.30, 1.0)
		hi_col = Color(0.46, 0.74, 0.50, 1.0)
	elif variant == 0:
		main_col = Color(0.44, 0.25, 0.14, 1.0)
		hi_col = Color(0.64, 0.40, 0.24, 1.0)
	elif variant == 1:
		main_col = Color(0.24, 0.28, 0.44, 1.0)
		hi_col = Color(0.42, 0.48, 0.68, 1.0)
	else:
		main_col = Color(0.48, 0.20, 0.22, 1.0)
		hi_col = Color(0.68, 0.36, 0.36, 1.0)
	var sole_col: Color = Color(0.16, 0.11, 0.08, 1.0)
	var h: float = 4.0 if wellies else 3.0
	var top_y: float = by + 3.0 - h
	# Sepatu kiri & kanan sejajar rapi dengan outline tipis agar tajam di atas batu paving
	var out_c: Color = Color(0.10, 0.08, 0.06, 0.92)
	for bi: int in 2:
		var sx: float = bx if bi == 0 else bx + 4.0
		canvas.draw_rect(Rect2(sx - 1.0, top_y - 1.0, 4.0, h + 2.0), out_c)
		canvas.draw_rect(Rect2(sx, top_y, 2.0, h), main_col)
		canvas.draw_rect(Rect2(sx, top_y, 1.0, 1.0), hi_col)
		canvas.draw_rect(Rect2(sx, by + 2.0, 2.0, 1.0), sole_col)


func _draw_watering_can(canvas: CanvasItem, wx: float, wy: float) -> void:
	# Bayangan tanah
	canvas.draw_rect(Rect2(wx - 4.0, wy + 5.0, 10.0, 2.0), Color(0.08, 0.07, 0.05, 0.32))
	var outline: Color = Color(0.12, 0.20, 0.30, 1.0)
	var body: Color = Color(0.26, 0.52, 0.74, 1.0)
	var hi: Color = Color(0.56, 0.80, 0.96, 1.0)
	var rim: Color = Color(0.84, 0.78, 0.60, 1.0)
	# Badan gembor (6x5 px)
	canvas.draw_rect(Rect2(wx - 3.0, wy, 7.0, 6.0), outline)
	canvas.draw_rect(Rect2(wx - 2.0, wy + 1.0, 5.0, 4.0), body)
	canvas.draw_rect(Rect2(wx - 2.0, wy + 1.0, 2.0, 2.0), hi)
	# Pegangan lengkung atas & belakang
	canvas.draw_rect(Rect2(wx - 2.0, wy - 2.0, 4.0, 1.0), outline)
	canvas.draw_rect(Rect2(wx - 4.0, wy, 1.0, 4.0), outline)
	# Moncong penyiram diagonal ke kanan atas + kepala rose kuning kuningan
	canvas.draw_rect(Rect2(wx + 4.0, wy + 2.0, 2.0, 1.0), body)
	canvas.draw_rect(Rect2(wx + 5.0, wy + 1.0, 2.0, 1.0), body)
	canvas.draw_rect(Rect2(wx + 6.0, wy, 2.0, 2.0), rim)


func _draw_overlay_props(canvas: CanvasItem) -> void:
	# 1) Meja kafe kampus: uap teh hangat, kue/teko, & lilin senja
	var served: bool = is_cafe_served(_hour, _rain_intensity)
	var candle: bool = is_cafe_candle_lit(_hour, _rain_intensity)
	for ci: int in _cafes.size():
		var cp: Vector2 = _cafes[ci]
		var cx: float = roundf(cp.x)
		var cy: float = roundf(cp.y)
		var has_baked: bool = ci < _cafe_baked_art.size() and _cafe_baked_art[ci]
		if served:
			# Piring kue kecil / teko di depan meja kafe (hanya jika belum terlukis pada sprite meja baru)
			if not has_baked:
				canvas.draw_rect(Rect2(cx - 3.0, cy - 19.0, 6.0, 3.0), Color(0.92, 0.90, 0.86, 0.96))
				canvas.draw_rect(Rect2(cx - 2.0, cy - 20.0, 4.0, 2.0), Color(0.76, 0.50, 0.24, 1.0))
				canvas.draw_rect(Rect2(cx - 1.0, cy - 21.0, 2.0, 1.0), Color(0.96, 0.84, 0.64, 1.0))
			# Uap teh halus naik dari 2 cangkir kafe (kiri & kanan)
			for cup_off: Vector2 in CUP_OFFSETS:
				for si: int in 2:
					var ph: float = fposmod(_t * 0.75 + float(ci) * 0.37 + float(si) * 0.5 + cup_off.x * 0.05, 1.0)
					var sx: float = roundf(cx + cup_off.x + sin(_t * 3.0 + float(si) * 2.1) * 1.2)
					var sy: float = roundf(cy + cup_off.y - ph * 6.0)
					var sa: float = (1.0 - ph) * 0.62
					canvas.draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(0.98, 0.96, 0.90, sa))
		if candle:
			var fl: float = 0.78 + 0.22 * sin(_t * 9.5 + float(ci) * 1.9)
			var lx: float = cx - 7.0 if has_baked else cx - 4.0
			var ly: float = cy - 23.0 if has_baked else cy - 28.0
			canvas.draw_rect(Rect2(lx - 2.0, ly - 3.0, 5.0, 5.0), Color(1.0, 0.76, 0.30, 0.22 * fl))
			canvas.draw_rect(Rect2(lx, ly, 1.0, 2.0), Color(0.96, 0.92, 0.82, 1.0))
			canvas.draw_rect(Rect2(lx, ly - 2.0, 1.0, 2.0), Color(1.0, 0.78, 0.24, 0.95 * fl))
			canvas.draw_rect(Rect2(lx, ly - 1.0, 1.0, 1.0), Color(1.0, 0.98, 0.84, 1.0))

	# 2) Kilau herba lembut di kebun herbal akademi (siang cerah)
	if not _gardens.is_empty() and _hour >= 6.5 and _hour < 19.0 and _rain_intensity < 0.45:
		for gpos: Vector2 in _gardens:
			for ki: int in 5:
				var cycle: float = fposmod(_t * 0.52 + float(ki) * 0.23, 1.0)
				if cycle > 0.42:
					continue
				var pulse: float = sin(cycle / 0.42 * PI)
				var gx: float = roundf(gpos.x - 28.0 + float((ki * 17) % 58))
				var gy: float = roundf(gpos.y - 46.0 + float((ki * 11) % 24) - cycle * 3.0)
				var col: Color = Color(0.84, 1.0, 0.68, pulse * 0.85) if ki % 2 == 0 else Color(1.0, 0.95, 0.62, pulse * 0.80)
				canvas.draw_rect(Rect2(gx, gy, 1.0, 1.0), col)
				if pulse > 0.55:
					canvas.draw_rect(Rect2(gx - 1.0, gy, 3.0, 1.0), Color(col.r, col.g, col.b, pulse * 0.35))
					canvas.draw_rect(Rect2(gx, gy - 1.0, 1.0, 3.0), Color(col.r, col.g, col.b, pulse * 0.35))

	# 3) Jemuran warga (pakaian otomatis diangkat saat hujan / malam)
	var hung: bool = is_clothesline_hung(_hour, _rain_intensity, _puddle_wetness)
	for cl: Dictionary in _clotheslines:
		_draw_clothesline(canvas, cl["a"] as Vector2, cl["b"] as Vector2, int(cl["seed"]), hung)


func _draw_clothesline(canvas: CanvasItem, a: Vector2, b: Vector2, sd: int, hung: bool) -> void:
	var ax: float = roundf(a.x)
	var ay: float = roundf(a.y)
	var bx: float = roundf(b.x)
	var by: float = roundf(b.y)
	var post_col: Color = Color(0.38, 0.24, 0.14, 1.0)
	var post_hi: Color = Color(0.54, 0.36, 0.22, 1.0)
	var rope_col: Color = Color(0.76, 0.70, 0.58, 0.90)
	# Tiang kiri & kanan
	for pi: int in 2:
		var px: float = ax if pi == 0 else bx
		canvas.draw_rect(Rect2(px - 1.0, ay + 1.0, 4.0, 1.0), Color(0.08, 0.06, 0.05, 0.28))
		canvas.draw_rect(Rect2(px, ay - 13.0, 2.0, 14.0), post_col)
		canvas.draw_rect(Rect2(px, ay - 13.0, 1.0, 13.0), post_hi)
	# Tali jemuran melendut
	var span: float = bx - ax
	var steps: int = maxi(6, int(span * 0.5))
	for si: int in steps:
		var u: float = float(si) / float(steps)
		var rx: float = roundf(lerpf(ax + 1.0, bx, u))
		var ry: float = roundf(lerpf(ay, by, u) - 12.0 + sin(u * PI) * 2.4)
		canvas.draw_rect(Rect2(rx, ry, 2.0, 1.0), rope_col)
	if not hung:
		return
	for ci: int in 3:
		var u: float = 0.22 + float(ci) * 0.28
		var cx: float = roundf(lerpf(ax + 1.0, bx, u))
		var cy: float = roundf(lerpf(ay, by, u) - 11.0 + sin(u * PI) * 2.4)
		var sway: float = roundf(sin(_t * 2.6 + float(sd) + float(ci) * 1.4) * 0.85)
		var col: Color = CLOTH_COLORS[(sd + ci) % CLOTH_COLORS.size()]
		var shade: Color = col.darkened(0.24)
		var cw: float = 6.0 if ci != 1 else 5.0
		var ch: float = 7.0 if ci == 0 else 6.0
		# Jepitan jemuran + kain berkibar halus
		canvas.draw_rect(Rect2(cx - 2.0, cy - 1.0, 1.0, 1.0), post_col)
		canvas.draw_rect(Rect2(cx + cw - 3.0, cy - 1.0, 1.0, 1.0), post_col)
		canvas.draw_rect(Rect2(cx - 2.0, cy, cw, 3.0), col)
		canvas.draw_rect(Rect2(cx - 2.0 + sway, cy + 3.0, cw, ch - 3.0), col)
		canvas.draw_rect(Rect2(cx - 2.0 + sway, cy + ch - 1.0, cw, 1.0), shade)

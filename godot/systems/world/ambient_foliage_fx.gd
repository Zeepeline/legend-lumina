class_name AmbientFoliageFx
extends Node2D
## Kelopak bunga musim semi & daun gugur lembut per bioma (pixel-snapped, nol shader).
## Otomatis mati (0% CPU) saat mode Kualitas Hemat, hujan, atau malam pekat.

enum ThemeKind { BLOSSOM, FOREST_LEAF, AUTUMN_LEAF }

const REDRAW_STEP: float = 0.05

var _bounds: Vector2 = Vector2(1024.0, 720.0)
var _theme: int = ThemeKind.BLOSSOM
var _items: Array[Dictionary] = []
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _alpha: float = 1.0
var _weather_mode: StringName = &"clear"


func configure(region_id: StringName, area_size: Vector2) -> void:
	_bounds = area_size
	var count: int = 26
	var palette: Array[Color] = []
	match region_id:
		&"village", &"meadow":
			_theme = ThemeKind.BLOSSOM
			count = 28
			palette = [
				Color(1.0, 0.96, 0.94, 0.84),
				Color(1.0, 0.82, 0.87, 0.82),
				Color(1.0, 0.92, 0.72, 0.78),
			]
		&"forest", &"deepwood", &"lake", &"river":
			_theme = ThemeKind.FOREST_LEAF
			count = 32 if (region_id == &"forest" or region_id == &"deepwood") else 22
			palette = [
				Color(0.86, 0.62, 0.24, 0.82),
				Color(0.76, 0.44, 0.18, 0.78),
				Color(0.54, 0.76, 0.30, 0.80),
				Color(0.68, 0.84, 0.36, 0.78),
			]
		_:
			_theme = ThemeKind.AUTUMN_LEAF
			count = 16
			palette = [
				Color(0.84, 0.62, 0.26, 0.74),
				Color(0.72, 0.46, 0.20, 0.70),
			]

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = abs(String(region_id).hash()) + 409
	_items.clear()
	for i: int in count:
		_items.append({
			"x": rng.randf_range(24.0, maxf(64.0, area_size.x - 24.0)),
			"y": rng.randf_range(24.0, maxf(64.0, area_size.y - 24.0)),
			"vx": rng.randf_range(6.0, 13.0),
			"vy": rng.randf_range(7.0, 14.0),
			"amp": rng.randf_range(6.0, 15.0),
			"freq": rng.randf_range(1.1, 2.2),
			"ph": rng.randf_range(0.0, TAU),
			"col": palette[i % palette.size()],
		})


func _ready() -> void:
	name = "AmbientFoliageFx"
	z_index = 11
	add_to_group(&"ambient_foliage")
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
	if WeatherOverlay.ref != null:
		_weather_mode = WeatherOverlay.ref.weather_mode
	_refresh_activity()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)


func _on_time_changed(_hour: float) -> void:
	_refresh_activity()


func _on_quality_changed(_high: bool) -> void:
	_refresh_activity()


func _on_weather_changed(mode: StringName) -> void:
	_weather_mode = mode
	_refresh_activity()


func _refresh_activity() -> void:
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if not high:
		_alpha = 0.0
		visible = false
		set_process(false)
		return
	var is_raining: bool = _weather_mode == &"rain" or (WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain")
	if is_raining:
		_alpha = 0.0
		visible = false
		set_process(false)
		return
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
	var nf: float = NightLightFx.night_factor(h)
	# Siang-sore penuh, memudar saat malam pekat agar kunang-kunang menjadi bintang utama
	_alpha = clampf(1.0 - maxf(0.0, nf - 0.15) * 1.15, 0.0, 1.0)
	var active: bool = _alpha > 0.06
	visible = active
	set_process(active)
	if active:
		queue_redraw()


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
	var dt: float = minf(delta, 0.05)
	_time += dt
	_redraw_accum += dt
	if _redraw_accum < REDRAW_STEP:
		return
	var step: float = _redraw_accum
	_redraw_accum = 0.0
	var vis: Rect2 = _get_visible_local_rect(48.0)
	if vis.size != Vector2.ZERO and not vis.intersects(Rect2(Vector2.ZERO, _bounds)):
		return
	var w: float = maxf(64.0, _bounds.x)
	var h: float = maxf(64.0, _bounds.y)
	for it: Dictionary in _items:
		var nx: float = float(it["x"]) + float(it["vx"]) * step
		var ny: float = float(it["y"]) + float(it["vy"]) * step
		if nx > w + 12.0:
			nx = -10.0
		if ny > h + 12.0:
			ny = -10.0
		it["x"] = nx
		it["y"] = ny
	queue_redraw()


func _draw() -> void:
	if _alpha <= 0.04 or _items.is_empty():
		return
	var vis: Rect2 = _get_visible_local_rect(24.0)
	var cull: bool = vis.size != Vector2.ZERO
	if cull and not vis.intersects(Rect2(Vector2.ZERO, _bounds)):
		return
	for it: Dictionary in _items:
		var ph: float = float(it["ph"])
		var freq: float = float(it["freq"])
		var sway: float = sin(_time * freq + ph)
		var px: float = roundf(float(it["x"]) + sway * float(it["amp"]))
		var py: float = roundf(float(it["y"]) + cos(_time * freq * 0.7 + ph) * 2.5)
		if cull and not vis.has_point(Vector2(px, py)):
			continue
		var base_c: Color = it["col"] as Color
		var c: Color = Color(base_c.r, base_c.g, base_c.b, base_c.a * _alpha)
		# Siluet piksel berputar lembut saat melayang
		if _theme == ThemeKind.BLOSSOM:
			if sway >= 0.0:
				draw_rect(Rect2(px, py, 2.0, 1.0), c)
				draw_rect(Rect2(px + 1.0, py + 1.0, 1.0, 1.0), Color(c.r, c.g, c.b, c.a * 0.65))
			else:
				draw_rect(Rect2(px, py, 1.0, 2.0), c)
				draw_rect(Rect2(px + 1.0, py, 1.0, 1.0), Color(c.r, c.g, c.b, c.a * 0.65))
		else:
			# Daun gugur sedikit lebih berisi (2x2 / diagonal 3 px)
			if sway >= 0.0:
				draw_rect(Rect2(px, py, 2.0, 1.0), c)
				draw_rect(Rect2(px + 1.0, py + 1.0, 2.0, 1.0), Color(c.r * 0.82, c.g * 0.82, c.b * 0.82, c.a * 0.88))
			else:
				draw_rect(Rect2(px + 1.0, py, 2.0, 1.0), c)
				draw_rect(Rect2(px, py + 1.0, 2.0, 1.0), Color(c.r * 0.82, c.g * 0.82, c.b * 0.82, c.a * 0.88))

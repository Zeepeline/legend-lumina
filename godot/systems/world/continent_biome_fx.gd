class_name ContinentBiomeFx
extends Node2D
## Partikel angin mikro reaktif bioma alami di alam terbuka Benua Lumina.
## Mengikuti kamera pemain (pixel-snapped, nol shader), otomatis mati saat di dalam scene wilayah
## (agar tidak ganda dengan AmbientFoliageFx wilayah), saat mode Kualitas Hemat, atau saat hujan.

const REDRAW_STEP: float = 0.05
const POLL_STEP: float = 0.30
const IDLE_REGION_POLL_STEP: float = 0.25
const PARTICLE_COUNT: int = 28
const BOX_W: float = 700.0
const BOX_H: float = 420.0
const BASE_VIEWPORT_SIZE: Vector2 = Vector2(480.0, 270.0)
const DEFAULT_OUTDOOR_ZOOM: float = 0.75
const WRAP_MARGIN_X: float = 120.0
const WRAP_MARGIN_Y: float = 100.0

var _world: BenuaWorld = null
var _biome: StringName = &""
var _drawn_biome: StringName = &"grassland"
var _items: Array[Dictionary] = []
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _poll_accum: float = POLL_STEP
var _alpha: float = 0.0
var _target_alpha: float = 0.0
var _has_drawn: bool = false
var _weather_mode: StringName = &"clear"
var _anchor: Vector2 = Vector2.ZERO
var _anchor_ready: bool = false
var _box_size: Vector2 = Vector2(BOX_W, BOX_H)
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func configure(world: BenuaWorld) -> void:
	_world = world


func _ready() -> void:
	name = "ContinentBiomeFx"
	z_index = 12
	_rng.seed = 20261216
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
	if WeatherOverlay.ref != null:
		_weather_mode = WeatherOverlay.ref.weather_mode
	_rebuild_particles(&"grassland")
	_refresh_activity()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)


func _on_quality_changed(_high: bool) -> void:
	_refresh_activity()


func _on_weather_changed(mode: StringName) -> void:
	_weather_mode = mode
	_refresh_activity()


func _is_raining_now() -> bool:
	if _weather_mode == &"rain":
		return true
	if WeatherOverlay.ref != null and WeatherOverlay.ref.is_raining_active() and _weather_mode != &"clear":
		return true
	return false


func _refresh_activity() -> void:
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	var active: bool = high and not _is_raining_now()
	visible = active
	set_process(active)
	if not active:
		_alpha = 0.0
		_target_alpha = 0.0
		if _has_drawn:
			_has_drawn = false
			queue_redraw()
	else:
		_poll_accum = POLL_STEP


func _biome_profile(biome: StringName) -> Dictionary:
	match biome:
		&"autumn_woods":
			return {
				"vx": Vector2(10.0, 20.0), "vy": Vector2(9.0, 17.0),
				"amp": Vector2(9.0, 19.0), "freq": Vector2(1.1, 2.2),
				"shape": &"leaf",
				"palette": [
					Color(0.94, 0.56, 0.20, 0.86),
					Color(0.84, 0.34, 0.20, 0.84),
					Color(0.96, 0.78, 0.28, 0.82),
					Color(0.76, 0.42, 0.16, 0.80),
				],
			}
		&"flower_meadow":
			return {
				"vx": Vector2(6.0, 14.0), "vy": Vector2(5.0, 11.0),
				"amp": Vector2(8.0, 16.0), "freq": Vector2(1.0, 2.0),
				"shape": &"petal",
				"palette": [
					Color(1.0, 0.96, 0.94, 0.86),
					Color(0.98, 0.72, 0.84, 0.84),
					Color(0.68, 0.86, 0.98, 0.82),
					Color(0.99, 0.90, 0.58, 0.80),
				],
			}
		&"golden_steppe":
			return {
				"vx": Vector2(20.0, 34.0), "vy": Vector2(2.0, 7.0),
				"amp": Vector2(4.0, 10.0), "freq": Vector2(1.7, 2.9),
				"shape": &"blade",
				"palette": [
					Color(0.94, 0.84, 0.42, 0.82),
					Color(0.84, 0.76, 0.36, 0.78),
					Color(0.98, 0.92, 0.62, 0.76),
				],
			}
		&"pine_highlands":
			return {
				"vx": Vector2(12.0, 22.0), "vy": Vector2(4.0, 9.0),
				"amp": Vector2(5.0, 12.0), "freq": Vector2(1.3, 2.4),
				"shape": &"needle",
				"palette": [
					Color(0.36, 0.60, 0.46, 0.80),
					Color(0.50, 0.72, 0.56, 0.76),
					Color(0.82, 0.90, 0.88, 0.50),
				],
			}
		&"woodland":
			return {
				"vx": Vector2(4.0, 9.5), "vy": Vector2(5.5, 11.0),
				"amp": Vector2(8.0, 16.0), "freq": Vector2(0.9, 1.8),
				"shape": &"leaf",
				"palette": [
					Color(0.38, 0.64, 0.30, 0.78),
					Color(0.52, 0.74, 0.36, 0.74),
					Color(0.40, 0.80, 1.0, 0.45),
				],
			}
		&"river_valley":
			return {
				"vx": Vector2(6.0, 13.0), "vy": Vector2(3.0, 8.0),
				"amp": Vector2(7.0, 14.0), "freq": Vector2(0.9, 1.7),
				"shape": &"mote",
				"palette": [
					Color(0.82, 0.96, 0.86, 0.70),
					Color(0.64, 0.88, 0.68, 0.74),
					Color(0.96, 0.98, 0.76, 0.78),
				],
			}
		&"wetland":
			return {
				"vx": Vector2(3.0, 7.0), "vy": Vector2(-3.0, 3.0),
				"amp": Vector2(6.0, 12.0), "freq": Vector2(0.6, 1.3),
				"shape": &"mist",
				"palette": [
					Color(0.70, 0.84, 0.74, 0.46),
					Color(0.56, 0.76, 0.64, 0.42),
					Color(0.86, 0.92, 0.72, 0.52),
				],
			}
		&"coastal":
			return {
				"vx": Vector2(18.0, 30.0), "vy": Vector2(2.0, 6.0),
				"amp": Vector2(3.5, 8.5), "freq": Vector2(0.9, 1.7),
				"shape": &"spray",
				"palette": [
					Color(0.92, 0.98, 1.0, 0.50),
					Color(0.78, 0.94, 0.98, 0.44),
					Color(0.98, 1.0, 1.0, 0.56),
				],
			}
		_:
			return {
				"vx": Vector2(7.0, 14.0), "vy": Vector2(6.0, 12.0),
				"amp": Vector2(6.0, 14.0), "freq": Vector2(1.1, 2.0),
				"shape": &"petal",
				"palette": [
					Color(0.98, 0.96, 0.86, 0.76),
					Color(0.76, 0.88, 0.46, 0.74),
					Color(0.98, 0.88, 0.56, 0.72),
				],
			}


func get_wrap_box_size() -> Vector2:
	var vis_size: Vector2 = BASE_VIEWPORT_SIZE
	var zoom_v: Vector2 = Vector2(DEFAULT_OUTDOOR_ZOOM, DEFAULT_OUTDOOR_ZOOM)
	if is_inside_tree():
		var vp: Viewport = get_viewport()
		if vp != null:
			var vrect: Rect2 = vp.get_visible_rect()
			if vrect.size.x > 1.0 and vrect.size.y > 1.0:
				vis_size = vrect.size
			var cam: Camera2D = vp.get_camera_2d()
			if cam != null and is_instance_valid(cam) and cam.zoom.x > 0.05 and cam.zoom.y > 0.05:
				zoom_v = cam.zoom
			elif GameStateStore.ref != null:
				var gz: float = maxf(0.05, GameStateStore.ref.get_outdoor_camera_zoom())
				zoom_v = Vector2(gz, gz)
	elif GameStateStore.ref != null:
		var gz_fallback: float = maxf(0.05, GameStateStore.ref.get_outdoor_camera_zoom())
		zoom_v = Vector2(gz_fallback, gz_fallback)
	var vis_world: Vector2 = Vector2(vis_size.x / zoom_v.x, vis_size.y / zoom_v.y)
	return Vector2(
		maxf(BOX_W, vis_world.x + WRAP_MARGIN_X),
		maxf(BOX_H, vis_world.y + WRAP_MARGIN_Y)
	)


func _rebuild_particles(biome: StringName) -> void:
	_drawn_biome = biome
	_box_size = get_wrap_box_size()
	var hw: float = _box_size.x * 0.5
	var hh: float = _box_size.y * 0.5
	var prof: Dictionary = _biome_profile(biome)
	var vx_r: Vector2 = prof["vx"] as Vector2
	var vy_r: Vector2 = prof["vy"] as Vector2
	var amp_r: Vector2 = prof["amp"] as Vector2
	var freq_r: Vector2 = prof["freq"] as Vector2
	var pal: Array = prof["palette"] as Array
	var shape: StringName = prof["shape"] as StringName
	_items.clear()
	for i: int in PARTICLE_COUNT:
		_items.append({
			"x": _anchor.x + _rng.randf_range(-hw, hw),
			"y": _anchor.y + _rng.randf_range(-hh, hh),
			"vx": _rng.randf_range(vx_r.x, vx_r.y),
			"vy": _rng.randf_range(vy_r.x, vy_r.y),
			"amp": _rng.randf_range(amp_r.x, amp_r.y),
			"freq": _rng.randf_range(freq_r.x, freq_r.y),
			"ph": _rng.randf_range(0.0, TAU),
			"col": pal[i % pal.size()],
			"shape": shape,
		})


func _update_anchor() -> void:
	var has_target: bool = false
	var pos: Vector2 = _anchor
	if is_inside_tree():
		var vp: Viewport = get_viewport()
		var cam: Camera2D = vp.get_camera_2d() if vp != null else null
		if cam != null and is_instance_valid(cam):
			pos = cam.get_screen_center_position()
			has_target = true
	if not has_target:
		var pl: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
		if pl != null and is_instance_valid(pl):
			pos = pl.global_position
			has_target = true
	if not has_target:
		return
	if not _anchor_ready:
		var shift: Vector2 = pos - _anchor
		for it: Dictionary in _items:
			it["x"] = float(it["x"]) + shift.x
			it["y"] = float(it["y"]) + shift.y
		_anchor_ready = true
	_anchor = pos


func _compute_target_alpha(biome: StringName) -> float:
	if biome == &"":
		return 0.0
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
	var nf: float = NightLightFx.night_factor(h)
	# Lembah sungai & rawa tetap lembut bercahaya saat senja/malam.
	if biome == &"river_valley" or biome == &"wetland":
		return clampf(0.85 - nf * 0.25, 0.45, 0.95)
	return clampf(1.0 - maxf(0.0, nf - 0.20) * 1.10, 0.0, 1.0)


func _detect_player_wild_biome() -> StringName:
	if _world == null or not is_instance_valid(_world):
		return &""
	var pl: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if pl == null or not is_instance_valid(pl):
		return &""
	var p: Vector2 = pl.global_position
	# Bila berada di dalam kotak wilayah yang sudah punya AmbientFoliageFx sendiri, redupkan.
	var rid: StringName = WorldLayout.region_at(p)
	if rid != &"":
		return &""
	var land: StringName = ContinentGeography.land_biome_at(p)
	if land == &"wetland":
		return &"wetland"
	var terrain: ContinentTerrain = _world.get_continent_terrain()
	if terrain != null and terrain.is_beach_at(p):
		return &"coastal"
	return land


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if GameStateStore.ref != null and not GameStateStore.ref.visual_quality_high:
		_refresh_activity()
		return
	_time = fmod(_time + delta, 3600.0)
	var dt: float = minf(delta, 0.05)
	if _alpha <= 0.005 and _biome == &"" and _target_alpha <= 0.005:
		_poll_accum += delta
		if _poll_accum < IDLE_REGION_POLL_STEP:
			return
		_poll_accum = 0.0
		var idle_detected: StringName = _detect_player_wild_biome()
		if idle_detected == &"":
			_alpha = 0.0
			if _has_drawn:
				_has_drawn = false
				queue_redraw()
			return
		_biome = idle_detected
		_update_anchor()
		_rebuild_particles(idle_detected)
		_target_alpha = _compute_target_alpha(idle_detected)
	else:
		_update_anchor()
		_poll_accum += dt
		if _poll_accum >= POLL_STEP:
			_poll_accum = 0.0
			var detected: StringName = _detect_player_wild_biome()
			_biome = detected
			if detected == &"":
				_target_alpha = 0.0
			elif detected != _drawn_biome:
				if _alpha <= 0.05:
					_rebuild_particles(detected)
					_target_alpha = _compute_target_alpha(detected)
				else:
					# Redupkan dulu bioma lama sebelum beralih agar transisi tetap mulus tanpa potong mendadak.
					_target_alpha = 0.0
			else:
				_target_alpha = _compute_target_alpha(detected)
	_alpha = lerpf(_alpha, _target_alpha, clampf(dt * 3.0, 0.0, 1.0))
	if _biome != &"" and _biome != _drawn_biome and _alpha <= 0.05:
		_rebuild_particles(_biome)
		_target_alpha = _compute_target_alpha(_biome)
	if _alpha <= 0.02:
		_alpha = 0.0
		if _has_drawn:
			_has_drawn = false
			queue_redraw()
		return
	_redraw_accum += dt
	if _redraw_accum < REDRAW_STEP:
		return
	var step: float = _redraw_accum
	_redraw_accum = 0.0
	_box_size = get_wrap_box_size()
	var box_w: float = _box_size.x
	var box_h: float = _box_size.y
	var hw: float = box_w * 0.5
	var hh: float = box_h * 0.5
	for it: Dictionary in _items:
		var wx: float = float(it["x"]) + float(it["vx"]) * step
		var wy: float = float(it["y"]) + float(it["vy"]) * step
		var dx: float = wx - _anchor.x
		var dy: float = wy - _anchor.y
		if dx > hw or dx < -hw:
			wx = _anchor.x + fposmod(dx + hw, box_w) - hw
		if dy > hh or dy < -hh:
			wy = _anchor.y + fposmod(dy + hh, box_h) - hh
		it["x"] = wx
		it["y"] = wy
	queue_redraw()


func _draw() -> void:
	if _alpha <= 0.02 or _items.is_empty():
		_has_drawn = false
		return
	_has_drawn = true
	var origin: Vector2 = global_position
	for it: Dictionary in _items:
		var ph: float = float(it["ph"])
		var freq: float = float(it["freq"])
		var sway: float = sin(_time * freq + ph)
		var px: float = roundf(float(it["x"]) - origin.x + sway * float(it["amp"]))
		var py: float = roundf(float(it["y"]) - origin.y + cos(_time * freq * 0.7 + ph) * 2.5)
		var base_c: Color = it["col"] as Color
		var c: Color = Color(base_c.r, base_c.g, base_c.b, base_c.a * _alpha)
		var shape: StringName = it["shape"] as StringName
		match shape:
			&"leaf":
				var dark: Color = Color(c.r * 0.72, c.g * 0.68, c.b * 0.64, c.a * 0.9)
				if sway >= 0.0:
					draw_rect(Rect2(px, py, 2.0, 1.0), c)
					draw_rect(Rect2(px + 1.0, py + 1.0, 2.0, 1.0), dark)
				else:
					draw_rect(Rect2(px + 1.0, py, 2.0, 1.0), c)
					draw_rect(Rect2(px, py + 1.0, 2.0, 1.0), dark)
			&"blade":
				if sway >= 0.0:
					draw_rect(Rect2(px, py, 3.0, 1.0), c)
				else:
					draw_rect(Rect2(px, py, 2.0, 1.0), c)
					draw_rect(Rect2(px + 2.0, py + 1.0, 1.0, 1.0), Color(c.r, c.g, c.b, c.a * 0.7))
			&"needle":
				draw_rect(Rect2(px, py, 2.0, 1.0), c)
				draw_rect(Rect2(px + 2.0, py + (1.0 if sway > 0.0 else 0.0), 1.0, 1.0), Color(c.r, c.g, c.b, c.a * 0.65))
			&"spray":
				draw_rect(Rect2(px - 1.0, py, 4.0, 1.0), Color(c.r, c.g, c.b, c.a * 0.52))
				draw_rect(Rect2(px, py, 2.0, 1.0), c)
			&"mist":
				draw_rect(Rect2(px - 1.0, py, 3.0, 2.0), Color(c.r, c.g, c.b, c.a * 0.45))
				draw_rect(Rect2(px, py, 1.0, 1.0), c)
			&"mote":
				draw_rect(Rect2(px, py, 2.0, 2.0), Color(c.r, c.g, c.b, c.a * 0.45))
				draw_rect(Rect2(px, py, 1.0, 1.0), c)
			_:
				if sway >= 0.0:
					draw_rect(Rect2(px, py, 2.0, 1.0), c)
					draw_rect(Rect2(px + 1.0, py + 1.0, 1.0, 1.0), Color(c.r, c.g, c.b, c.a * 0.68))
				else:
					draw_rect(Rect2(px, py, 1.0, 2.0), c)
					draw_rect(Rect2(px + 1.0, py, 1.0, 1.0), Color(c.r, c.g, c.b, c.a * 0.68))

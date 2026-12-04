class_name FireflySwarm
extends Node2D
## Kawanan kunang-kunang hangat yang muncul alami saat senja & malam di desa, danau, sungai, hutan, dan padang.
## Pada siang hari node otomatis tidur (set_process(false), biaya CPU = 0%).

const REDRAW_STEP: float = 0.05

var _bounds: Vector2 = Vector2(1024.0, 720.0)
var _flies: Array[Dictionary] = []
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _alpha: float = 0.0
var _weather_mode: StringName = &"clear"


func configure(area_size: Vector2, count: int = 24, seed_val: int = 101) -> void:
	_bounds = area_size
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_val
	_flies.clear()
	for _i: int in count:
		_flies.append({
			"cx": rng.randf_range(48.0, maxf(64.0, area_size.x - 48.0)),
			"cy": rng.randf_range(48.0, maxf(64.0, area_size.y - 48.0)),
			"rx": rng.randf_range(12.0, 32.0),
			"ry": rng.randf_range(8.0, 22.0),
			"spd": rng.randf_range(0.45, 0.95),
			"ph": rng.randf_range(0.0, TAU),
			"blink": rng.randf_range(1.6, 3.2),
		})


func _ready() -> void:
	name = "FireflySwarm"
	z_index = 12
	var mat: CanvasItemMaterial = CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
	if WeatherOverlay.ref != null:
		_weather_mode = WeatherOverlay.ref.weather_mode
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	_on_time_changed(h)


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)


func _on_quality_changed(_high: bool) -> void:
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	_on_time_changed(h)


func _on_weather_changed(mode: StringName) -> void:
	_weather_mode = mode
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	_on_time_changed(h)


func _is_raining_now() -> bool:
	if _weather_mode == &"rain":
		return true
	if WeatherOverlay.ref != null and WeatherOverlay.ref.is_raining_active() and _weather_mode != &"clear":
		return true
	return false


func _on_time_changed(hour: float) -> void:
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if not high or _is_raining_now():
		_alpha = 0.0
		visible = false
		set_process(false)
		return
	var nf: float = NightLightFx.night_factor(hour)
	_alpha = nf
	var active: bool = nf > 0.04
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
	_time += delta
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	var vis: Rect2 = _get_visible_local_rect(48.0)
	if vis.size != Vector2.ZERO and not vis.intersects(Rect2(Vector2.ZERO, _bounds)):
		return
	queue_redraw()


func _draw() -> void:
	if _alpha <= 0.02 or _flies.is_empty():
		return
	var vis: Rect2 = _get_visible_local_rect(24.0)
	var cull: bool = vis.size != Vector2.ZERO
	if cull and not vis.intersects(Rect2(Vector2.ZERO, _bounds)):
		return
	for f: Dictionary in _flies:
		var ph: float = float(f["ph"])
		var spd: float = float(f["spd"])
		var px: float = roundf(float(f["cx"]) + cos(_time * spd + ph) * float(f["rx"]))
		var py: float = roundf(float(f["cy"]) + sin(_time * spd * 1.4 + ph) * float(f["ry"]))
		if cull and not vis.has_point(Vector2(px, py)):
			continue
		var glow: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * float(f["blink"]) + ph * 2.0))
		var a: float = _alpha * glow
		if a < 0.08:
			continue
		# Halo hangat 3x3 + inti piksel terang 1x1
		draw_rect(Rect2(px - 1.0, py - 1.0, 3.0, 3.0), Color(0.86, 0.96, 0.42, a * 0.28))
		draw_rect(Rect2(px, py, 1.0, 1.0), Color(0.98, 1.0, 0.72, a * 0.95))

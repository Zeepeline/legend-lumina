class_name CampfireRig
extends Node2D
## Rig api unggun pixel-art untuk perkemahan & halaman warga/desa:
## bara arang berdenyut, lidah api menari 1-px, percikan bara naik, asap hangat,
## serta cahaya PointLight2D yang bereaksi hangat terhadap senja/malam, hujan, salju, & angin wilayah.

const REDRAW_STEP: float = 0.05

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _phase: float = 0.0
var _night_factor: float = 0.0
var _is_raining: bool = false
var _is_snowing: bool = false
var _wind_lean: float = 0.0
var _light: PointLight2D = null
var _embers: CPUParticles2D = null
var _smoke: CPUParticles2D = null
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _high_quality: bool = true
var _on_screen: bool = true


func _ready() -> void:
	name = "CampfireRig"
	z_index = 1
	_phase = fmod(absf(global_position.x * 0.09 + global_position.y * 0.13), TAU)
	_detect_region_breeze()
	_build_fx()
	_attach_cooking_spot()
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-150.0, -150.0, 300.0, 300.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_on_screen = DisplayServer.get_name() == "headless" or _vis_notifier.is_on_screen()
	_refresh_environment()
	_refresh_fx()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)


func _detect_region_breeze() -> void:
	var rid: StringName = WorldLayout.region_at(global_position)
	match rid:
		&"desa_pesisir":
			_wind_lean = 1.2
		&"desa_ternak", &"meadow":
			_wind_lean = 0.9
		&"desa_pertanian":
			_wind_lean = 0.45
		&"snow":
			_wind_lean = 0.8
		_:
			_wind_lean = 0.25


func _on_screen_entered() -> void:
	_on_screen = true
	_refresh_fx()


func _on_screen_exited() -> void:
	if DisplayServer.get_name() == "headless":
		_on_screen = true
		return
	_on_screen = false
	_refresh_fx()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_refresh_fx()


func _on_time_changed(_hour: float) -> void:
	_refresh_environment()
	_refresh_fx()


func _on_weather_changed(_mode: StringName) -> void:
	_refresh_environment()
	_refresh_fx()


func _refresh_environment() -> void:
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
	_night_factor = NightLightFx.night_factor(h)
	_is_raining = WeatherOverlay.ref != null and WeatherOverlay.ref.is_raining_active()
	_is_snowing = WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"snow"
	if _light != null:
		# Pendar api unggun menghangat & melebar alami saat senja-malam atau di salju
		var base_scale: float = lerpf(0.86, 1.12, _night_factor) * (0.90 if _is_raining else 1.0)
		_light.texture_scale = base_scale
		_light.color = Color(1.0, 0.66, 0.30, 1.0) if not _is_snowing else Color(1.0, 0.62, 0.24, 1.0)
	if _smoke != null:
		_smoke.gravity = Vector2(4.0 + _wind_lean * 6.0, -6.0)
		_smoke.color = Color(0.80, 0.82, 0.84, 0.30) if _is_raining else Color(0.68, 0.64, 0.60, 0.24)
	if _embers != null:
		_embers.gravity = Vector2(3.0 + _wind_lean * 5.0, -10.0)
		_embers.color = Color(1.0, 0.72, 0.24, 0.72) if _is_raining else Color(1.0, 0.78, 0.28, 0.94)


func _refresh_fx() -> void:
	var on_scr: bool = DisplayServer.get_name() == "headless" or _on_screen
	var active: bool = _high_quality and on_scr
	_set_fx_active(active)
	queue_redraw()


func _set_fx_active(active: bool) -> void:
	set_process(active)
	if _light != null:
		_light.enabled = active
	if _embers != null:
		_embers.emitting = active and not _is_raining
	if _smoke != null:
		_smoke.emitting = active
	if active:
		queue_redraw()


func _attach_cooking_spot() -> void:
	if get_node_or_null("CookingSpot") != null:
		return
	var spot: CookingSpot = CookingSpot.new()
	spot.name = "CookingSpot"
	spot.station_title_key = "ui_cook_campfire_title"
	spot.interact_radius = 26.0
	add_child(spot)


func _build_fx() -> void:
	_light = PointLight2D.new()
	_light.name = "FireLight"
	_light.position = Vector2(0.0, -4.0)
	_light.color = Color(1.0, 0.64, 0.28, 1.0)
	_light.texture = NightLightFx.radial_light_texture()
	_light.texture_scale = 0.92
	_light.energy = 0.72
	add_child(_light)

	_smoke = CPUParticles2D.new()
	_smoke.name = "SmokeFx"
	_smoke.position = Vector2(0.0, -8.0)
	_smoke.amount = 6
	_smoke.lifetime = 1.6
	_smoke.direction = Vector2(0.25, -1.0)
	_smoke.spread = 18.0
	_smoke.gravity = Vector2(4.0, -6.0)
	_smoke.initial_velocity_min = 6.0
	_smoke.initial_velocity_max = 11.0
	_smoke.scale_amount_min = 2.0
	_smoke.scale_amount_max = 3.6
	_smoke.color = Color(0.68, 0.64, 0.60, 0.24)
	add_child(_smoke)

	_embers = CPUParticles2D.new()
	_embers.name = "EmberFx"
	_embers.position = Vector2(0.0, -5.0)
	_embers.amount = 7
	_embers.lifetime = 1.05
	_embers.direction = Vector2(0.0, -1.0)
	_embers.spread = 32.0
	_embers.gravity = Vector2(3.0, -10.0)
	_embers.initial_velocity_min = 10.0
	_embers.initial_velocity_max = 20.0
	_embers.scale_amount_min = 1.0
	_embers.scale_amount_max = 1.8
	_embers.color = Color(1.0, 0.76, 0.26, 0.92)
	if _embers != null:
		_embers.material = NightLightFx.unshaded_material()
	add_child(_embers)


func _process(delta: float) -> void:
	_time = fmod(_time + delta, 3600.0)
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _light != null:
		var t: float = _time + _phase
		var base_e: float = lerpf(0.46, 0.92, _night_factor) * (1.08 if _is_snowing else 1.0) * (0.80 if _is_raining else 1.0)
		_light.energy = base_e + 0.14 * sin(t * 7.3) + 0.06 * sin(t * 15.1)
	queue_redraw()


func _draw() -> void:
	var t: float = _time + _phase
	var lean: float = roundf(_wind_lean)
	var sway_a: float = roundf(sin(t * 7.5) * 1.2) + lean
	var sway_b: float = roundf(sin(t * 10.8 + 1.4) * 1.0) + lean
	var tall_base: float = -1.5 if _is_raining else (0.8 if _night_factor > 0.4 else 0.0)
	var tall: float = roundf(sin(t * 9.2) * (1.0 if _is_raining else 1.5) + tall_base)

	# Bara arang menyala hangat di dasar tungku kayu
	var coal_pulse: float = 0.72 + 0.28 * sin(t * 4.6)
	draw_rect(Rect2(-5.0, -2.0, 10.0, 2.0), Color(0.86, 0.26, 0.08, 0.48 * coal_pulse))
	draw_rect(Rect2(-3.0, -2.0, 2.0, 1.0), Color(1.0, 0.56, 0.18, 0.85 * coal_pulse))
	draw_rect(Rect2(1.0, -1.0, 2.0, 1.0), Color(1.0, 0.68, 0.24, 0.80 * coal_pulse))

	# Lapisan api luar (oranye hangat)
	draw_rect(Rect2(-4.0, -5.0, 8.0, 4.0), Color(0.95, 0.36, 0.12, 0.86))
	draw_rect(Rect2(-3.0 + roundf(sway_a * 0.5), -8.0 - roundf(tall * 0.5), 6.0, 4.0), Color(0.98, 0.48, 0.14, 0.88))
	if not _is_raining or sin(t * 6.0) > -0.2:
		draw_rect(Rect2(-1.0 + sway_a, -11.0 - tall, 3.0, 3.0), Color(1.0, 0.62, 0.18, 0.85))

	# Inti api kuning-krem terang
	draw_rect(Rect2(-2.0, -5.0, 4.0, 3.0), Color(1.0, 0.84, 0.32, 0.94))
	draw_rect(Rect2(-1.0 + roundf(sway_b * 0.5), -7.0 - roundf(tall * 0.4), 2.0, 3.0), Color(1.0, 0.96, 0.68, 0.95))
	# Percikan lidah puncak
	if not _is_raining and sin(t * 12.0) > 0.2:
		draw_rect(Rect2(sway_b, -13.0 - tall, 1.0, 2.0), Color(1.0, 0.82, 0.30, 0.85))

class_name ChimneySmokeRig
extends Node2D
## Kepulan asap pixel-art lembut yang membumbung dari cerobong rumah warga, kedai, dan pandai besi.
## Memakai gumpalan piksel bulat berlapis (bukan titik CPUParticles 1-px) agar serasi dengan gaya pixel art cozy.

const REDRAW_STEP: float = 0.066

var _is_forge: bool = false
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _phase: float = 0.0
var _activity_level: float = 1.0
var _high_quality: bool = true
var _on_screen: bool = true
var _vis_notifier: VisibleOnScreenNotifier2D = null


func configure(is_forge: bool) -> void:
	_is_forge = is_forge


## Tingkat keaktifan asap cerobong berdasarkan jam & cuaca (0..1):
## - Pandai besi: penuh di jam kerja (06:00–19:00), bara lambat tipis di malam hari.
## - Rumah/dapur: penuh saat jam masak pagi (05:30–09:30), sore-malam (16:30–22:30), atau saat hujan sejuk.
static func activity_for_hour(hour: float, is_forge: bool, is_raining: bool = false) -> float:
	var h: float = fposmod(hour, 24.0)
	if is_forge:
		if h >= 6.0 and h < 19.0:
			return 1.0
		if h >= 19.0 and h < 20.5:
			return lerpf(1.0, 0.25, (h - 19.0) / 1.5)
		if h >= 5.0 and h < 6.0:
			return lerpf(0.25, 1.0, h - 5.0)
		return 0.25
	var base: float = 0.28
	if (h >= 5.5 and h < 9.5) or (h >= 16.5 and h < 22.5):
		base = 1.0
	elif h >= 9.5 and h < 11.0:
		base = lerpf(1.0, 0.28, (h - 9.5) / 1.5)
	elif h >= 15.0 and h < 16.5:
		base = lerpf(0.28, 1.0, (h - 15.0) / 1.5)
	elif h >= 22.5 and h < 23.5:
		base = lerpf(1.0, 0.22, h - 22.5)
	if is_raining:
		base = maxf(base, 0.78)
	return clampf(base, 0.0, 1.0)


func _ready() -> void:
	name = "ChimneySmokeRig"
	z_index = 6
	_phase = fmod(absf(global_position.x * 0.07 + global_position.y * 0.11), TAU)
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-32.0, -56.0, 72.0, 72.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	_on_screen = _vis_notifier.is_on_screen()
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_refresh_activity()
	_apply_quality()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)


func _on_screen_entered() -> void:
	_on_screen = true
	_apply_quality()


func _on_screen_exited() -> void:
	_on_screen = false
	_apply_quality()


func _on_time_changed(_hour: float) -> void:
	_refresh_activity()


func _on_weather_changed(_mode: StringName) -> void:
	_refresh_activity()


func _refresh_activity() -> void:
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	var raining: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.is_raining_active()
	_activity_level = activity_for_hour(h, _is_forge, raining)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_apply_quality()


func _apply_quality() -> void:
	visible = _high_quality
	set_process(_high_quality and _on_screen)


func _process(delta: float) -> void:
	_time += delta * lerpf(0.65, 1.0, _activity_level)
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	queue_redraw()


func _draw_pixel_puff(cx: float, cy: float, radius: int, col: Color, hi_col: Color) -> void:
	var x0: float = roundf(cx)
	var y0: float = roundf(cy)
	if radius <= 1:
		draw_rect(Rect2(x0 - 1.0, y0 - 1.0, 3.0, 2.0), col)
	elif radius == 2:
		draw_rect(Rect2(x0 - 2.0, y0 - 1.0, 5.0, 3.0), col)
		draw_rect(Rect2(x0 - 1.0, y0 - 2.0, 3.0, 5.0), col)
		draw_rect(Rect2(x0 - 1.0, y0 - 1.0, 2.0, 1.0), hi_col)
	else:
		draw_rect(Rect2(x0 - 3.0, y0 - 1.0, 7.0, 4.0), col)
		draw_rect(Rect2(x0 - 2.0, y0 - 2.0, 5.0, 6.0), col)
		draw_rect(Rect2(x0 - 2.0, y0 - 1.0, 3.0, 2.0), hi_col)


func _draw() -> void:
	if _activity_level <= 0.05:
		return
	var max_count: int = 6 if _is_forge else 5
	var count: int = maxi(2, int(roundf(float(max_count) * lerpf(0.5, 1.0, _activity_level))))
	var cycle: float = 3.2 if _is_forge else 3.8
	var rise_h: float = (30.0 if _is_forge else 24.0) * lerpf(0.70, 1.0, _activity_level)
	var base_rgb: Color = Color(0.54, 0.50, 0.48, 1.0) if _is_forge else Color(0.92, 0.90, 0.86, 1.0)
	var hi_rgb: Color = Color(0.76, 0.72, 0.68, 1.0) if _is_forge else Color(1.0, 0.99, 0.96, 1.0)

	for i: int in count:
		var p: float = fmod((_time + _phase + float(i) * (cycle / float(count))) / cycle, 1.0)
		var y: float = -p * rise_h
		var drift_x: float = p * 11.0 + sin(p * TAU + _phase + float(i)) * 2.2
		var fade_in: float = clampf(p / 0.16, 0.0, 1.0)
		var fade_out: float = clampf((1.0 - p) / 0.45, 0.0, 1.0)
		var alpha: float = fade_in * fade_out * (0.62 if _is_forge else 0.56) * _activity_level
		if alpha <= 0.03:
			continue
		var rad: int = 1 if p < 0.22 else (2 if p < 0.62 else 3)
		_draw_pixel_puff(
			drift_x,
			y,
			rad,
			Color(base_rgb.r, base_rgb.g, base_rgb.b, alpha),
			Color(hi_rgb.r, hi_rgb.g, hi_rgb.b, alpha * 0.75)
		)

	# Percikan bara kecil khas tungku pandai besi (hanya aktif saat jam tempa siang)
	if _is_forge and _activity_level >= 0.65:
		for s_i: int in 2:
			var sp: float = fmod((_time * 1.15 + _phase + float(s_i) * 0.5), 1.0)
			if sp < 0.65:
				var sx: float = roundf(sp * 8.0 + sin(sp * 9.0 + float(s_i)) * 2.0)
				var sy: float = roundf(-2.0 - sp * 18.0)
				var sa: float = (1.0 - sp / 0.65) * 0.92 * _activity_level
				draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 0.74, 0.22, sa))

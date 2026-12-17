class_name ChimneySmokeRig
extends Node2D
## Kepulan asap pixel-art hangat yang membumbung dari cerobong rumah warga, kedai, lumbung,
## pondok herba, pengasapan pesisir, dan pandai besi lintas wilayah (termasuk 4 desa baru).
## Memakai gumpalan piksel bulat berlapis (bukan titik CPUParticles 1-px) agar serasi dengan gaya pixel art cozy.

const REDRAW_STEP: float = 0.066

var _is_forge: bool = false
var _forge_explicit: bool = false
var _profile: StringName = &"house"
var _region_id: StringName = &""
var _wind_drift: float = 11.0
var _warmth_boost: float = 0.0
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _phase: float = 0.0
var _activity_level: float = 1.0
var _night_factor: float = 0.0
var _is_raining: bool = false
var _high_quality: bool = true
var _on_screen: bool = true
var _vis_notifier: VisibleOnScreenNotifier2D = null


func configure(is_forge: bool) -> void:
	_is_forge = is_forge
	_forge_explicit = is_forge
	if is_forge:
		_profile = &"forge"


func configure_profile(profile: StringName) -> void:
	_profile = profile
	_is_forge = (profile == &"forge")
	_forge_explicit = _is_forge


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


static func activity_for_profile(hour: float, profile: StringName, is_raining: bool = false) -> float:
	if profile == &"forge":
		return activity_for_hour(hour, true, is_raining)
	if profile == &"house":
		return activity_for_hour(hour, false, is_raining)
	var h: float = fposmod(hour, 24.0)
	var base: float = 0.35
	match profile:
		&"inn":
			# Kedai & penginapan hangat menyala lebih lama di pagi dan larut malam
			if (h >= 5.5 and h < 11.0) or (h >= 15.5 and h < 23.5):
				base = 1.0
			elif h >= 11.0 and h < 15.5:
				base = 0.58
			else:
				base = 0.38
			if is_raining:
				base = maxf(base, 0.86)
		&"barn":
			# Tungku pengeringan lumbung/peternakan/pos kafilah
			if (h >= 5.5 and h < 10.5) or (h >= 16.0 and h < 22.0):
				base = 0.95
			elif h >= 10.5 and h < 16.0:
				base = 0.44
			else:
				base = 0.26
			if is_raining:
				base = maxf(base, 0.82)
		&"herb_hearth":
			# Tungku penyulingan/pengeringan herba Desa Rempah (stabil hangat sepanjang hari)
			if h >= 6.0 and h < 22.0:
				base = 0.88
			else:
				base = 0.34
			if is_raining:
				base = maxf(base, 0.84)
		&"coastal_smoke":
			# Rumah pengasapan ikan & dapur nelayan Desa Pesisir
			if h >= 6.0 and h < 18.5:
				base = 0.96
			elif h >= 18.5 and h < 22.0:
				base = 0.76
			else:
				base = 0.26
			if is_raining:
				base = maxf(base, 0.76)
		_:
			return activity_for_hour(hour, false, is_raining)
	return clampf(base, 0.0, 1.0)


func _detect_context() -> void:
	_region_id = WorldLayout.region_at(global_position)
	match _region_id:
		&"desa_ternak", &"meadow":
			_wind_drift = 15.5
		&"desa_pesisir":
			_wind_drift = 16.5
		&"desa_pertanian":
			_wind_drift = 12.5
			_warmth_boost = 0.18
		&"desa_rempah":
			_wind_drift = 9.5
			_warmth_boost = 0.12
		&"ibu_kota":
			_wind_drift = 10.5
			_warmth_boost = 0.14
		_:
			_wind_drift = 11.0
			_warmth_boost = 0.0

	if _forge_explicit:
		_profile = &"forge"
		_is_forge = true
		return

	var p: Node = get_parent()
	var pname: String = String(p.name).to_lower() if p != null else ""
	var ppath: String = p.scene_file_path.to_lower() if p != null else ""
	var tag: String = pname + " " + ppath
	if tag.contains("blacksmith") or tag.contains("forge") or tag.contains("pandai"):
		_is_forge = true
		_profile = &"forge"
	elif tag.contains("inn") or tag.contains("tavern") or tag.contains("kedai") or tag.contains("canteen") or tag.contains("bakery"):
		_profile = &"inn"
		_warmth_boost = maxf(_warmth_boost, 0.28)
	elif tag.contains("ranch") or tag.contains("barn") or tag.contains("lumbung") or tag.contains("mill") or tag.contains("caravan"):
		_profile = &"barn"
		_warmth_boost = maxf(_warmth_boost, 0.16)
	elif _region_id == &"desa_rempah":
		_profile = &"herb_hearth"
	elif _region_id == &"desa_pesisir":
		_profile = &"coastal_smoke"


func _ready() -> void:
	name = "ChimneySmokeRig"
	z_index = 8
	_phase = fmod(absf(global_position.x * 0.07 + global_position.y * 0.11), TAU)
	_detect_context()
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
	_on_screen = DisplayServer.get_name() == "headless" or _vis_notifier.is_on_screen()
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
	if DisplayServer.get_name() == "headless":
		_on_screen = true
		return
	_on_screen = false
	_apply_quality()


func _on_time_changed(_hour: float) -> void:
	_refresh_activity()


func _on_weather_changed(_mode: StringName) -> void:
	_refresh_activity()


func _refresh_activity() -> void:
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	_is_raining = WeatherOverlay.ref != null and WeatherOverlay.ref.is_raining_active()
	_night_factor = NightLightFx.night_factor(h)
	_activity_level = activity_for_profile(h, _profile, _is_raining)
	var on_scr: bool = DisplayServer.get_name() == "headless" or _on_screen
	if _high_quality and on_scr:
		queue_redraw()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_apply_quality()


func _apply_quality() -> void:
	var on_scr: bool = DisplayServer.get_name() == "headless" or _on_screen
	visible = _high_quality
	set_process(_high_quality and on_scr)


func _process(delta: float) -> void:
	_time = fmod(_time + delta * lerpf(0.65, 1.0, _activity_level), 4256.0)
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
	var max_count: int = 6 if (_is_forge or _profile == &"inn") else 5
	var count: int = maxi(2, int(roundf(float(max_count) * lerpf(0.5, 1.0, _activity_level))))
	var cycle: float = 3.2 if _is_forge else (3.5 if _profile == &"inn" else 3.8)
	var rain_low: float = 0.86 if _is_raining else 1.0
	var rise_h: float = (30.0 if _is_forge else (26.0 if _profile == &"inn" else 24.0)) * lerpf(0.70, 1.0, _activity_level) * rain_low
	var drift_total: float = _wind_drift * (1.22 if _is_raining else 1.0)

	var base_rgb: Color = Color(0.92, 0.90, 0.86, 1.0)
	var hi_rgb: Color = Color(1.0, 0.99, 0.96, 1.0)
	if _is_forge:
		base_rgb = Color(0.54, 0.50, 0.48, 1.0)
		hi_rgb = Color(0.76, 0.72, 0.68, 1.0)
	elif _profile == &"inn":
		base_rgb = Color(0.95, 0.91, 0.84, 1.0)
		hi_rgb = Color(1.0, 0.97, 0.90, 1.0)
	elif _profile == &"herb_hearth":
		base_rgb = Color(0.88, 0.93, 0.88, 1.0)
		hi_rgb = Color(0.97, 1.0, 0.96, 1.0)
	elif _profile == &"barn":
		base_rgb = Color(0.94, 0.90, 0.82, 1.0)
		hi_rgb = Color(1.0, 0.97, 0.90, 1.0)

	# Rona hangat perapian memantul pada kepulan terbawah saat senja/malam atau hujan sejuk
	var warm_k: float = clampf((_night_factor * 0.65 + (0.20 if _is_raining else 0.0) + _warmth_boost * _night_factor) * _activity_level, 0.0, 0.60)
	var hearth_glow: Color = Color(1.0, 0.78, 0.46, 1.0)

	for i: int in count:
		var p: float = fmod((_time + _phase + float(i) * (cycle / float(count))) / cycle, 1.0)
		var y: float = -p * rise_h
		var drift_x: float = p * drift_total + sin(p * TAU + _phase + float(i)) * 2.2
		var fade_in: float = clampf(p / 0.16, 0.0, 1.0)
		var fade_out: float = clampf((1.0 - p) / 0.45, 0.0, 1.0)
		var alpha: float = fade_in * fade_out * (0.62 if _is_forge else 0.56) * _activity_level
		if alpha <= 0.03:
			continue
		var rad: int = 1 if p < 0.22 else (2 if p < 0.62 else 3)
		var low_w: float = clampf(1.0 - p / 0.36, 0.0, 1.0) * warm_k
		var cur_base: Color = base_rgb.lerp(hearth_glow, low_w * 0.48)
		var cur_hi: Color = hi_rgb.lerp(hearth_glow, low_w * 0.58)
		_draw_pixel_puff(
			drift_x,
			y,
			rad,
			Color(cur_base.r, cur_base.g, cur_base.b, alpha),
			Color(cur_hi.r, cur_hi.g, cur_hi.b, alpha * 0.75)
		)

	# Percikan bara kecil khas tungku pandai besi (jam tempa siang) atau tungku kedai/lumbung hangat saat malam
	var show_sparks: bool = (_is_forge and _activity_level >= 0.65) or (not _is_forge and _night_factor >= 0.28 and _activity_level >= 0.72 and (_profile == &"inn" or _profile == &"barn" or _warmth_boost > 0.1))
	if show_sparks:
		var spark_n: int = 2 if _is_forge else 1
		for s_i: int in spark_n:
			var sp: float = fmod((_time * (1.15 if _is_forge else 0.85) + _phase + float(s_i) * 0.5), 1.0)
			if sp < 0.60:
				var sx: float = roundf(sp * (drift_total * 0.72) + sin(sp * 9.0 + float(s_i)) * 1.8)
				var sy: float = roundf(-2.0 - sp * (18.0 if _is_forge else 12.0))
				var sa: float = (1.0 - sp / 0.60) * (0.92 if _is_forge else 0.74 * _night_factor) * _activity_level
				if sa > 0.08:
					draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 0.76, 0.26, sa))

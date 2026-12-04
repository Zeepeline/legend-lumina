class_name DeepwoodAtmosphere
extends Node2D
## Atmosfer Hutan Dalam (T-29):
## - Berkas cahaya matahari siang/sore cerah & berkas bulan perak lembut malam cerah (0 sunbeam malam/hujan!)
## - Pita kabut pixel-stepped organik berlapis lembut (bukan kotak persegi kaku)
## - Kunang-kunang hanya aktif saat senja/malam tidak hujan deras; tidur 0% CPU di mode Hemat.

const SUNBEAMS: Array[Dictionary] = [
	{"pos": Vector2(560.0, 355.0), "w": 110.0, "h": 240.0, "col": Color(0.95, 1.0, 0.72, 0.13)},
	{"pos": Vector2(1310.0, 795.0), "w": 92.0, "h": 210.0, "col": Color(0.90, 0.98, 0.72, 0.11)},
	{"pos": Vector2(1820.0, 1320.0), "w": 100.0, "h": 220.0, "col": Color(0.65, 0.96, 0.88, 0.11)},
	{"pos": Vector2(2260.0, 402.0), "w": 84.0, "h": 195.0, "col": Color(0.96, 1.0, 0.78, 0.12)},
	{"pos": Vector2(1460.0, 215.0), "w": 68.0, "h": 170.0, "col": Color(0.76, 0.86, 1.0, 0.12)},
]

const MIST_BANDS: Array[Dictionary] = [
	{"pos": Vector2(620.0, 520.0), "w": 360.0, "h": 54.0, "speed": 7.0, "phase": 0.4},
	{"pos": Vector2(1240.0, 960.0), "w": 420.0, "h": 62.0, "speed": 5.5, "phase": 1.8},
	{"pos": Vector2(1780.0, 1180.0), "w": 380.0, "h": 56.0, "speed": 6.2, "phase": 3.1},
	{"pos": Vector2(960.0, 1380.0), "w": 400.0, "h": 60.0, "speed": 5.0, "phase": 4.5},
	{"pos": Vector2(1940.0, 560.0), "w": 340.0, "h": 52.0, "speed": 6.8, "phase": 2.3},
]

var _time: float = 0.0
var _fireflies: CPUParticles2D = null
var _spores: CPUParticles2D = null
var _sync_accum: float = 0.0


func _ready() -> void:
	z_index = 40
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_spawn_spores()
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_env_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_env_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_env_changed):
			EventsBus.ref.weather_changed.connect(_on_env_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_env_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_env_changed)
	sync_atmosphere_state()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_env_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_env_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_env_changed):
			EventsBus.ref.weather_changed.disconnect(_on_env_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_env_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_env_changed)


func _on_env_changed(_arg: Variant = null) -> void:
	sync_atmosphere_state()


func _is_high_quality() -> bool:
	return GameStateStore.ref == null or GameStateStore.ref.visual_quality_high


func _current_hour() -> float:
	return GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0


func _current_rain_w() -> float:
	if WeatherOverlay.ref == null:
		return 0.0
	if WeatherOverlay.ref.weather_mode == &"rain":
		return maxf(WeatherOverlay.ref.get_rain_intensity(), 0.85)
	return WeatherOverlay.ref.get_rain_intensity()


func _is_cleared() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	return gs != null and bool(gs.flags.get("boss_slaver_captain", false)) and bool(gs.flags.get("boss_squeen", false))


func get_visual_state_snapshot() -> Dictionary:
	var high_q: bool = _is_high_quality()
	var h: float = _current_hour()
	var rain_w: float = _current_rain_w()
	var sun_k: float = 0.0
	if h >= 6.5 and h < 18.5:
		sun_k = sin(((h - 6.5) / 12.0) * PI) * clampf(1.0 - rain_w * 1.15, 0.0, 1.0)
	var moon_k: float = 0.0
	if h >= 20.0 or h < 4.8:
		moon_k = clampf(1.0 - rain_w * 1.35, 0.0, 1.0)
	var ff_active: bool = high_q and (h >= 17.5 or h < 5.5) and rain_w < 0.45
	var sp_active: bool = high_q and rain_w < 0.65
	var cleared_mult: float = 0.58 if _is_cleared() else 1.0
	var mist_a: float = (0.042 + rain_w * 0.022 + (0.014 if (h >= 17.5 or h < 6.0) else 0.0)) * cleared_mult
	if not high_q:
		sun_k = 0.0
		moon_k = 0.0
		mist_a = 0.0
	return {
		"high_quality": high_q,
		"sunbeam_strength": sun_k,
		"sunbeam_active": sun_k > 0.02,
		"moonbeam_strength": moon_k,
		"moonbeam_active": moon_k > 0.05,
		"fireflies_active": ff_active,
		"spores_active": sp_active,
		"mist_alpha": mist_a,
	}


func sync_atmosphere_state() -> void:
	var snap: Dictionary = get_visual_state_snapshot()
	var high_q: bool = bool(snap["high_quality"])
	visible = high_q
	set_process(high_q)
	if _fireflies != null and is_instance_valid(_fireflies):
		var ff_on: bool = bool(snap["fireflies_active"])
		_fireflies.emitting = ff_on
		_fireflies.visible = ff_on
	if _spores != null and is_instance_valid(_spores):
		var sp_on: bool = bool(snap["spores_active"])
		_spores.emitting = sp_on
		_spores.visible = sp_on
	if high_q:
		queue_redraw()


func _process(delta: float) -> void:
	if not _is_high_quality():
		sync_atmosphere_state()
		return
	_time += delta
	_sync_accum += delta
	if _sync_accum >= 0.25:
		_sync_accum = 0.0
		sync_atmosphere_state()
	queue_redraw()


func _spawn_spores() -> void:
	var fireflies: CPUParticles2D = CPUParticles2D.new()
	fireflies.name = "ForestFireflies"
	fireflies.position = Vector2(1200.0, 896.0)
	fireflies.amount = 64
	fireflies.lifetime = 6.5
	fireflies.preprocess = 3.0
	fireflies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fireflies.emission_rect_extents = Vector2(1140.0, 840.0)
	fireflies.direction = Vector2(0.15, -1.0)
	fireflies.spread = 55.0
	fireflies.gravity = Vector2.ZERO
	fireflies.initial_velocity_min = 3.0
	fireflies.initial_velocity_max = 9.0
	fireflies.scale_amount_min = 1.5
	fireflies.scale_amount_max = 2.4
	fireflies.color = Color(0.92, 1.0, 0.56, 0.78)
	var add_m: CanvasItemMaterial = CanvasItemMaterial.new()
	add_m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	fireflies.material = add_m
	add_child(fireflies)
	_fireflies = fireflies

	var spores: CPUParticles2D = CPUParticles2D.new()
	spores.name = "MysticSpores"
	spores.position = Vector2(1200.0, 896.0)
	spores.amount = 40
	spores.lifetime = 7.5
	spores.preprocess = 3.5
	spores.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	spores.emission_rect_extents = Vector2(1120.0, 820.0)
	spores.direction = Vector2(-0.2, -1.0)
	spores.spread = 65.0
	spores.gravity = Vector2.ZERO
	spores.initial_velocity_min = 2.0
	spores.initial_velocity_max = 6.0
	spores.scale_amount_min = 1.2
	spores.scale_amount_max = 2.0
	spores.color = Color(0.58, 0.92, 1.0, 0.50)
	add_child(spores)
	_spores = spores


func _draw() -> void:
	var snap: Dictionary = get_visual_state_snapshot()
	if not bool(snap["high_quality"]):
		return

	# 1) Pita kabut pixel-stepped organik berlapis lembut (tanpa tepi kotak persegi kaku)
	var base_mist_a: float = float(snap["mist_alpha"])
	var h: float = _current_hour()
	var is_night: bool = h >= 19.5 or h < 5.5
	var mist_rgb: Color = Color(0.58, 0.74, 0.88, 1.0) if is_night else Color(0.74, 0.88, 0.82, 1.0)
	const STRIPS: int = 7
	for m: Dictionary in MIST_BANDS:
		var base_p: Vector2 = m["pos"] as Vector2
		var mw: float = float(m["w"])
		var mh: float = float(m["h"])
		var ph: float = float(m["phase"])
		var drift_x: float = sin(_time * 0.22 + ph) * 38.0
		var strip_h: float = maxf(2.0, roundf(mh / float(STRIPS)))
		var center: Vector2 = Vector2(roundf(base_p.x + drift_x), roundf(base_p.y))
		var pulse_m: float = 0.85 + 0.15 * sin(_time * 0.35 + ph)
		for s_i: int in STRIPS:
			var u: float = (float(s_i) + 0.5) / float(STRIPS)
			var arch: float = sin(u * PI)
			var row_w: float = roundf((mw * (0.42 + 0.58 * arch)) * 0.5) * 2.0
			var row_off_x: float = roundf(sin(_time * 0.32 + ph + float(s_i) * 0.85) * 14.0)
			var ry: float = roundf(center.y - mh * 0.5 + float(s_i) * strip_h)
			var ra: float = base_mist_a * arch * pulse_m
			draw_rect(Rect2(center.x - row_w * 0.5 + row_off_x, ry, row_w, strip_h), Color(mist_rgb.r, mist_rgb.g, mist_rgb.b, ra))

	# 2) Berkas cahaya matahari siang/sore cerah ATAU berkas cahaya bulan perak saat malam cerah
	var sun_k: float = float(snap["sunbeam_strength"])
	var moon_k: float = float(snap["moonbeam_strength"])
	if sun_k <= 0.02 and moon_k <= 0.05:
		return

	var use_moon: bool = moon_k > sun_k
	var beam_k: float = moon_k if use_moon else sun_k
	for sb: Dictionary in SUNBEAMS:
		var p: Vector2 = sb["pos"] as Vector2
		var w: float = float(sb["w"])
		var bh: float = float(sb["h"])
		var raw_col: Color = sb["col"] as Color
		var col: Color = Color(0.62, 0.80, 1.0, 0.075) if use_moon else raw_col
		var pulse: float = 0.86 + 0.14 * sin(_time * 0.9 + p.x * 0.01)
		var top_col: Color = Color(col.r, col.g, col.b, col.a * pulse * beam_k)
		var bot_col: Color = Color(col.r, col.g, col.b, 0.0)
		var slant: float = 42.0
		var pts: PackedVector2Array = PackedVector2Array([
			p + Vector2(-w * 0.36 - slant, -bh),
			p + Vector2(w * 0.36 - slant, -bh),
			p + Vector2(w * 0.56, 22.0),
			p + Vector2(-w * 0.56, 22.0),
		])
		draw_polygon(pts, PackedColorArray([top_col, top_col, bot_col, bot_col]))
		var core_top: Color = Color(col.r, col.g, col.b, col.a * 0.82 * pulse * beam_k)
		var core_pts: PackedVector2Array = PackedVector2Array([
			p + Vector2(-w * 0.16 - slant, -bh),
			p + Vector2(w * 0.16 - slant, -bh),
			p + Vector2(w * 0.24, 16.0),
			p + Vector2(-w * 0.24, 16.0),
		])
		draw_polygon(core_pts, PackedColorArray([core_top, core_top, bot_col, bot_col]))
		# Kolam cahaya lembut berbentuk elips piksel berundak di tanah clearing (tanpa tepi kotak keras)
		var pool_rx: float = w * 0.40
		var pool_ry: float = w * 0.16
		const POOL_ROWS: int = 6
		var prow_h: float = maxf(2.0, roundf((pool_ry * 2.0) / float(POOL_ROWS)))
		for pr: int in POOL_ROWS:
			var pu: float = (float(pr) + 0.5) / float(POOL_ROWS)
			var pa: float = sin(pu * PI)
			var rw: float = roundf(pool_rx * 2.0 * pa * 0.5) * 2.0
			var ry_p: float = roundf(p.y - pool_ry + float(pr) * prow_h)
			draw_rect(
				Rect2(roundf(p.x - rw * 0.5), ry_p, rw, prow_h),
				Color(col.r, col.g, col.b, col.a * 0.42 * pa * pulse * beam_k)
			)

class_name ContinentBiomeSignature
extends Node2D
## Efek "Signature Visual" alami per bioma di alam terbuka Benua Lumina:
## - Dataran Tinggi Pinus (`pine_highlands`): pita kabut pegunungan tipis + bayangan elang gunung melintas.
## - Lembah Sungai (`river_valley`): kilau cahaya matahari di permukaan air sungai + kabut embun pagi (05:30–09:00).
## - Sabana Emas (`golden_steppe`): sapuan garis angin ilalang berkilau cepat melintasi padang terbuka.
## - Rawa Alami (`wetland`): gelembung permukaan air rawa pecah melingkar.
## - Hutan Gugur (`autumn_woods`): sinar sore hangat miring + daun gugur besar melayang.
## 100% pixel-snapped, nol shader tambahan, tidur 0% CPU di Mode Hemat atau dalam permukiman.

const POLL_STEP: float = 0.35
const REDRAW_STEP: float = 0.055
const WATER_RESCAN_DIST_SQ: float = 1024.0 # 32 px
const TELEPORT_THRESHOLD_SQ: float = 160000.0 # 400 px
const SIGNATURE_BIOMES: Array[StringName] = [
	&"pine_highlands",
	&"river_valley",
	&"golden_steppe",
	&"wetland",
	&"autumn_woods",
]


## Sub-lapisan permukaan air (z absolut -12: di atas GroundTerrain -15 / GroundEdge -14,
## di bawah jembatan -5/-6 & YSort 0) khusus kilau matahari sungai & gelembung air rawa.
class _WaterSurfaceLayer extends Node2D:
	var drawn_biome: StringName = &""
	var alpha: float = 0.0
	var anim_time: float = 0.0
	var water_points: Array[Dictionary] = []

	func _draw() -> void:
		if alpha <= 0.02 or water_points.is_empty():
			return
		if drawn_biome == &"river_valley":
			var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
			var rain: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
			var nf: float = NightLightFx.night_factor(hour)
			var sun_k: float = clampf(1.0 - nf * 1.35, 0.0, 1.0) * clampf(1.0 - rain * 1.4, 0.0, 1.0) * alpha
			if sun_k <= 0.08:
				return
			for wp_rec: Dictionary in water_points:
				var lp: Vector2 = ((wp_rec["wp"] as Vector2) - global_position).round()
				var period: float = float(wp_rec["period"])
				var ct: float = fposmod(anim_time + float(wp_rec["ph"]), period)
				if ct < 0.72:
					var g: float = sin((ct / 0.72) * PI)
					var a: float = g * g * 0.85 * sun_k
					draw_rect(Rect2(lp.x - 1.0, lp.y, 3.0, 1.0), Color(0.92, 0.99, 1.0, a * 0.55))
					draw_rect(Rect2(lp.x, lp.y, 1.0, 1.0), Color(1.0, 0.99, 0.88, a))
		elif drawn_biome == &"wetland":
			for wp_rec: Dictionary in water_points:
				var lp: Vector2 = ((wp_rec["wp"] as Vector2) - global_position).round()
				var period: float = float(wp_rec["period"])
				var ct: float = fposmod(anim_time + float(wp_rec["ph"]), period)
				if ct < 0.55:
					var a: float = (0.45 + 0.45 * (ct / 0.55)) * alpha
					draw_rect(Rect2(lp.x, lp.y, 2.0, 2.0), Color(0.76, 0.92, 0.80, a * 0.75))
					draw_rect(Rect2(lp.x, lp.y, 1.0, 1.0), Color(0.95, 1.0, 0.94, a))
				elif ct < 1.15:
					var prog: float = (ct - 0.55) / 0.60
					var rad: float = roundf(2.0 + prog * 4.0)
					var a2: float = (1.0 - prog) * 0.55 * alpha
					var rc: Color = Color(0.80, 0.94, 0.84, a2)
					draw_rect(Rect2(lp.x - rad, lp.y, 1.0, 1.0), rc)
					draw_rect(Rect2(lp.x + rad, lp.y, 1.0, 1.0), rc)
					draw_rect(Rect2(lp.x - rad + 1.0, lp.y - roundf(rad * 0.5), maxf(1.0, rad * 2.0 - 1.0), 1.0), rc)
					draw_rect(Rect2(lp.x - rad + 1.0, lp.y + roundf(rad * 0.5), maxf(1.0, rad * 2.0 - 1.0), 1.0), rc)


## Sub-lapisan kabut embun pagi rendah (z absolut -2: di atas tanah & di bawah pohon/karakter YSort).
class _GroundMistLayer extends Node2D:
	var drawn_biome: StringName = &""
	var dew_alpha: float = 0.0
	var anim_time: float = 0.0

	func _draw() -> void:
		if dew_alpha <= 0.03:
			return
		var col_outer: Color = Color(0.86, 0.95, 0.96, 0.14 * dew_alpha)
		var col_core: Color = Color(0.93, 0.98, 0.99, 0.18 * dew_alpha)
		if drawn_biome == &"wetland":
			col_outer = Color(0.80, 0.92, 0.86, 0.15 * dew_alpha)
			col_core = Color(0.88, 0.96, 0.91, 0.19 * dew_alpha)
		for i: int in 5:
			var fi: float = float(i)
			var raw_x: float = fposmod(fi * 148.0 - global_position.x * 0.85 + anim_time * (6.0 + fi * 1.4), 740.0) - 370.0
			var raw_y: float = fposmod(fi * 76.0 - global_position.y * 0.85 + sin(anim_time * 0.45 + fi * 1.7) * 6.0, 380.0) - 190.0
			var w: float = 84.0 + fi * 14.0
			var h: float = 10.0 + float(i % 2) * 4.0
			var rx: float = roundf(raw_x - w * 0.5)
			var ry: float = roundf(raw_y)
			draw_rect(Rect2(rx, ry, w, h), col_outer)
			draw_rect(Rect2(rx + 12.0, ry + 2.0, w - 24.0, maxf(4.0, h - 4.0)), col_core)


var _world: BenuaWorld = null
var _terrain: ContinentTerrain = null
var _water_layer: _WaterSurfaceLayer = null
var _mist_layer: _GroundMistLayer = null
var _biome: StringName = &""
var _drawn_biome: StringName = &""
var _anchor: Vector2 = Vector2.ZERO
var _has_anchor: bool = false
var _time: float = 0.0
var _poll_acc: float = 0.0
var _redraw_acc: float = 0.0
var _alpha: float = 0.0
var _target_alpha: float = 0.0
var _has_drawn: bool = false
var _upper_dirty: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Dataran Tinggi Pinus: bayangan elang + kabut pegunungan tipis
var _eagle_active: bool = false
var _eagle_pos: Vector2 = Vector2.ZERO
var _eagle_vel: Vector2 = Vector2(44.0, 12.0)
var _eagle_timer: float = 4.5
var _pine_mists: Array[Dictionary] = []

# Sabana Emas: sapuan angin melintang cepat
var _wind_streaks: Array[Dictionary] = []

# Lembah Sungai & Rawa: sampel ubin air di dekat kamera untuk kilau matahari / gelembung rawa
var _water_points: Array[Dictionary] = []
var _water_scan_acc: float = 0.0
var _last_water_scan_pos: Vector2 = Vector2.INF
var _last_water_scan_biome: StringName = &""
var _autumn_ray_buf: PackedVector2Array = PackedVector2Array()


func configure(world: BenuaWorld) -> void:
	_world = world
	if world != null:
		_terrain = world.get_continent_terrain()


func _ready() -> void:
	name = "ContinentBiomeSignature"
	z_index = 7
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rng.seed = 202612169
	_autumn_ray_buf.resize(4)
	_init_pools()
	_water_layer = _WaterSurfaceLayer.new()
	_water_layer.name = "WaterSurfaceLayer"
	_water_layer.z_as_relative = false
	_water_layer.z_index = -12
	_water_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_water_layer.water_points = _water_points
	add_child(_water_layer)
	_mist_layer = _GroundMistLayer.new()
	_mist_layer.name = "GroundMistLayer"
	_mist_layer.z_as_relative = false
	_mist_layer.z_index = -2
	_mist_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_mist_layer)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_refresh_activity()


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_quality_changed(_high: bool) -> void:
	_refresh_activity()


func _refresh_activity() -> void:
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	visible = high
	if _water_layer != null:
		_water_layer.visible = high
	if _mist_layer != null:
		_mist_layer.visible = high
	if not high and _has_drawn:
		_has_drawn = false
		_upper_dirty = false
		_alpha = 0.0
		_drawn_biome = &""
		_water_points.clear()
		_last_water_scan_pos = Vector2.INF
		_last_water_scan_biome = &""
		if _water_layer != null:
			_water_layer.drawn_biome = &""
			_water_layer.alpha = 0.0
			_water_layer.queue_redraw()
		if _mist_layer != null:
			_mist_layer.drawn_biome = &""
			_mist_layer.dew_alpha = 0.0
			_mist_layer.queue_redraw()
		queue_redraw()
	set_process(high)


func _init_pools() -> void:
	_pine_mists.clear()
	for i: int in 4:
		_pine_mists.append({
			"x": _rng.randf_range(-340.0, 340.0),
			"y": _rng.randf_range(-170.0, 170.0),
			"w": _rng.randf_range(76.0, 132.0),
			"h": _rng.randf_range(12.0, 20.0),
			"vx": _rng.randf_range(11.0, 19.0),
			"ph": _rng.randf_range(0.0, TAU),
		})
	_wind_streaks.clear()
	for i: int in 4:
		_wind_streaks.append({
			"x": _rng.randf_range(-320.0, 320.0),
			"y": _rng.randf_range(-160.0, 160.0),
			"len": _rng.randf_range(16.0, 28.0),
			"vx": _rng.randf_range(78.0, 118.0),
			"ph": _rng.randf_range(0.0, TAU),
			"period": _rng.randf_range(2.6, 4.4),
		})


func get_active_biome() -> StringName:
	return _biome


func is_eagle_active() -> bool:
	return _eagle_active


func get_water_feature_count() -> int:
	return _water_points.size()


func get_morning_dew_alpha() -> float:
	return _mist_layer.dew_alpha if _mist_layer != null else 0.0


func _detect_biome_at(p: Vector2) -> StringName:
	if _world == null or not is_instance_valid(_world):
		return &""
	if WorldLayout.region_at(p) != &"":
		return &""
	var land: StringName = ContinentGeography.land_biome_at(p)
	if land == &"wetland":
		return land
	if _terrain != null and _terrain.is_beach_at(p):
		return &"coastal"
	return land


func _scan_nearby_water(center: Vector2) -> void:
	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
	var nf: float = NightLightFx.night_factor(hour)
	if _drawn_biome == &"river_valley" and nf > 0.75 and (hour < 5.3 or hour > 9.2):
		if not _water_points.is_empty():
			_water_points.clear()
			if _water_layer != null:
				_water_layer.queue_redraw()
		_last_water_scan_pos = Vector2.INF
		return
	var biome_changed: bool = (_drawn_biome != _last_water_scan_biome)
	if not biome_changed and _last_water_scan_pos != Vector2.INF and center.distance_squared_to(_last_water_scan_pos) < WATER_RESCAN_DIST_SQ:
		return
	_water_points.clear()
	_last_water_scan_pos = center
	_last_water_scan_biome = _drawn_biome
	if _terrain == null:
		return
	var is_wetland: bool = (_drawn_biome == &"wetland")
	var max_pts: int = 12 if is_wetland else 22
	var cell0: Vector2i = Vector2i(floori(center.x / 16.0), floori(center.y / 16.0))
	for dy: int in range(-9, 10, 2):
		for dx: int in range(-15, 16, 2):
			if _water_points.size() >= max_pts:
				return
			var wp: Vector2 = Vector2(float((cell0.x + dx) * 16 + 8), float((cell0.y + dy) * 16 + 8))
			if _terrain.water_at(wp) and not _terrain.is_bridge_at(wp):
				var h: int = absi(((cell0.x + dx) * 73856093) ^ ((cell0.y + dy) * 19349663))
				if (h % 3) == 0:
					_water_points.append({
						"wp": wp,
						"ph": float(h % 100) * 0.0628,
						"period": (3.2 + float(h % 5) * 0.7) if is_wetland else (1.8 + float(h % 4) * 0.55),
					})


func _activate_drawn_biome(next_biome: StringName) -> void:
	var prev_biome: StringName = _drawn_biome
	_drawn_biome = next_biome
	if prev_biome != next_biome:
		_water_points.clear()
		_last_water_scan_pos = Vector2.INF
		_last_water_scan_biome = &""
		_water_scan_acc = 1.0
		if _water_layer != null:
			_water_layer.drawn_biome = next_biome
			if prev_biome == &"river_valley" or prev_biome == &"wetland":
				_water_layer.alpha = 0.0
				_water_layer.queue_redraw()
		if prev_biome != &"" and prev_biome != &"wetland" and next_biome == &"wetland":
			_upper_dirty = true


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var dt: float = minf(delta, 0.05)
	_time = fmod(_time + dt, 3600.0)
	if _water_layer != null:
		_water_layer.anim_time = _time
	if _mist_layer != null:
		_mist_layer.anim_time = _time

	var pl: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	var has_pl: bool = pl != null and is_instance_valid(pl)
	var gpos_shift: Vector2 = Vector2.ZERO
	if has_pl:
		_anchor = pl.global_position
		var new_gpos: Vector2 = _anchor.round()
		if _has_anchor:
			gpos_shift = new_gpos - global_position
			if gpos_shift.length_squared() > TELEPORT_THRESHOLD_SQ:
				gpos_shift = Vector2.ZERO
		global_position = new_gpos
		_has_anchor = true

	_poll_acc += dt
	if _poll_acc >= POLL_STEP:
		_poll_acc = 0.0
		var detected: StringName = _detect_biome_at(_anchor) if has_pl else &""
		_biome = detected
		var is_sig: bool = detected in SIGNATURE_BIOMES
		if is_sig:
			if _drawn_biome == &"" or _drawn_biome == detected or _alpha <= 0.05:
				_activate_drawn_biome(detected)
				_target_alpha = 1.0
			else:
				# Transisi lintas dua bioma signature: fade-out bioma lama dulu secara mulus
				_target_alpha = 0.0
		else:
			_target_alpha = 0.0

	var switching_sig: bool = (_biome in SIGNATURE_BIOMES) and (_drawn_biome != &"") and (_drawn_biome != _biome)
	var fade_rate: float = 5.0 if switching_sig else 3.0
	_alpha = lerpf(_alpha, _target_alpha, clampf(dt * fade_rate, 0.0, 1.0))

	if switching_sig and _alpha <= 0.05:
		_activate_drawn_biome(_biome)
		_target_alpha = 1.0

	if _alpha <= 0.02 and _target_alpha <= 0.02:
		_alpha = 0.0
		if _has_drawn or _drawn_biome != &"":
			_has_drawn = false
			_upper_dirty = false
			_drawn_biome = &""
			_water_points.clear()
			_last_water_scan_pos = Vector2.INF
			_last_water_scan_biome = &""
			if _water_layer != null:
				_water_layer.drawn_biome = &""
				_water_layer.alpha = 0.0
				_water_layer.queue_redraw()
			if _mist_layer != null:
				_mist_layer.drawn_biome = &""
				_mist_layer.dew_alpha = 0.0
				_mist_layer.queue_redraw()
			queue_redraw()
		return

	if _drawn_biome == &"":
		return

	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
	var rain: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0

	# Update simulasi per bioma yang sedang digambar (termasuk selama fade-out)
	if _drawn_biome == &"pine_highlands":
		for m: Dictionary in _pine_mists:
			var nx: float = fposmod(float(m["x"]) - gpos_shift.x + float(m["vx"]) * dt + 380.0, 760.0) - 380.0
			var ny: float = fposmod(float(m["y"]) - gpos_shift.y + 210.0, 420.0) - 210.0
			m["x"] = nx
			m["y"] = ny
		var day_clear: bool = hour >= 6.8 and hour <= 17.5 and rain < 0.25
		if _eagle_active:
			_eagle_pos += _eagle_vel * dt - gpos_shift
			if _eagle_pos.x > 390.0 or _eagle_pos.x < -390.0 or _eagle_pos.y > 250.0 or _eagle_pos.y < -250.0 or not day_clear:
				_eagle_active = false
				_eagle_timer = _rng.randf_range(14.0, 22.0)
		elif day_clear:
			_eagle_timer -= dt
			if _eagle_timer <= 0.0:
				_eagle_active = true
				_eagle_pos = Vector2(-360.0, _rng.randf_range(-130.0, 80.0))
				_eagle_vel = Vector2(_rng.randf_range(40.0, 56.0), _rng.randf_range(8.0, 18.0))
	elif _drawn_biome == &"golden_steppe":
		for ws: Dictionary in _wind_streaks:
			var raw_x: float = float(ws["x"]) - gpos_shift.x + float(ws["vx"]) * dt
			var ny_w: float = fposmod(float(ws["y"]) - gpos_shift.y + 195.0, 390.0) - 195.0
			if raw_x > 350.0:
				raw_x = fposmod(raw_x + 350.0, 700.0) - 350.0
				ny_w = _rng.randf_range(-165.0, 165.0)
			elif raw_x < -350.0:
				raw_x = fposmod(raw_x + 350.0, 700.0) - 350.0
			ws["x"] = raw_x
			ws["y"] = ny_w
	elif _drawn_biome == &"river_valley" or _drawn_biome == &"wetland":
		_water_scan_acc += dt
		if _water_scan_acc >= 0.55:
			_water_scan_acc = 0.0
			_scan_nearby_water(_anchor)

	_redraw_acc += dt
	if _redraw_acc >= REDRAW_STEP:
		_redraw_acc = 0.0
		_has_drawn = true
		var is_water_biome: bool = (_drawn_biome == &"river_valley" or _drawn_biome == &"wetland")
		if is_water_biome and _water_layer != null:
			_water_layer.drawn_biome = _drawn_biome
			_water_layer.alpha = _alpha
			_water_layer.anim_time = _time
			_water_layer.queue_redraw()
		if _mist_layer != null:
			var dew_k: float = WorldMicroclimate.effective_morning_dew(hour, _drawn_biome, rain) * _alpha
			if _drawn_biome not in [&"river_valley", &"wetland", &"pine_highlands"]:
				dew_k = 0.0
			var had_mist: bool = _mist_layer.dew_alpha > 0.03
			_mist_layer.drawn_biome = _drawn_biome
			_mist_layer.dew_alpha = dew_k
			_mist_layer.anim_time = _time
			if dew_k > 0.03 or had_mist:
				_mist_layer.queue_redraw()
		if _drawn_biome != &"wetland":
			_upper_dirty = false
			queue_redraw()
		elif _upper_dirty:
			_upper_dirty = false
			queue_redraw()


func _draw() -> void:
	if _alpha <= 0.02 or _drawn_biome == &"":
		return
	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
	var rain: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
	var nf: float = NightLightFx.night_factor(hour)

	match _drawn_biome:
		&"pine_highlands":
			_draw_pine_highlands(nf, rain)
		&"river_valley":
			_draw_river_valley_mist(hour)
		&"golden_steppe":
			_draw_golden_steppe(nf, rain)
		&"autumn_woods":
			_draw_autumn_woods(hour, nf, rain)


func _draw_pine_highlands(nf: float, rain: float) -> void:
	# 1. Pita kabut pegunungan tipis mengalir di sela pinus
	var mist_a: float = lerpf(0.085, 0.125, nf) * _alpha
	for m: Dictionary in _pine_mists:
		var mx: float = roundf(float(m["x"]))
		var my: float = roundf(float(m["y"]) + sin(_time * 0.55 + float(m["ph"])) * 5.0)
		var mw: float = roundf(float(m["w"]))
		var mh: float = roundf(float(m["h"]))
		draw_rect(Rect2(mx - mw * 0.5, my, mw, mh), Color(0.84, 0.92, 0.90, mist_a * 0.55))
		draw_rect(Rect2(mx - mw * 0.34, my + 2.0, mw * 0.68, maxf(4.0, mh - 4.0)), Color(0.90, 0.96, 0.95, mist_a))

	# 2. Bayangan elang gunung meluncur di atas tanah saat siang cerah
	if _eagle_active and rain < 0.25:
		var ep: Vector2 = _eagle_pos.round()
		var flap: float = sin(_time * 3.8)
		var sc: Color = Color(0.05, 0.09, 0.11, 0.24 * _alpha)
		# Badan elang + ekor kipas
		draw_rect(Rect2(ep.x - 5.0, ep.y - 2.0, 11.0, 4.0), sc)
		draw_rect(Rect2(ep.x - 9.0, ep.y - 1.0, 4.0, 2.0), sc)
		draw_rect(Rect2(ep.x + 6.0, ep.y - 1.0, 3.0, 2.0), sc)
		# Sayap lebar meluncur (sedikit mengepak lembut)
		var wing_y: float = -8.0 if flap >= 0.0 else -6.0
		draw_rect(Rect2(ep.x - 4.0, ep.y + wing_y, 7.0, 6.0), sc)
		draw_rect(Rect2(ep.x - 2.0, ep.y + wing_y - 3.0, 4.0, 3.0), sc)
		draw_rect(Rect2(ep.x - 4.0, ep.y + 2.0, 7.0, 6.0), sc)
		draw_rect(Rect2(ep.x - 2.0, ep.y + 8.0, 4.0, 3.0), sc)


func _draw_river_valley_mist(hour: float) -> void:
	# Embun pagi rendah sungai kini digambar pada _GroundMistLayer (z=-2); tambahan uap tipis tepat di atas sampel air
	var rain: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
	var morning_k: float = WorldMicroclimate.morning_dew_factor(hour, rain) * _alpha
	if morning_k > 0.05:
		for i: int in mini(6, _water_points.size()):
			var lp2: Vector2 = ((_water_points[i]["wp"] as Vector2) - global_position).round()
			var drift: float = roundf(sin(_time * 0.6 + float(i)) * 8.0)
			draw_rect(Rect2(lp2.x - 14.0 + drift, lp2.y - 4.0, 28.0, 6.0), Color(0.86, 0.96, 0.98, 0.12 * morning_k))


func _draw_golden_steppe(nf: float, rain: float) -> void:
	# Sapuan garis angin ilalang berkilau hangat melintasi sabana terbuka
	var vis_k: float = clampf(1.0 - nf * 0.9, 0.15, 1.0) * clampf(1.0 - rain * 1.2, 0.0, 1.0) * _alpha
	if vis_k < 0.05:
		return
	for ws: Dictionary in _wind_streaks:
		var period: float = float(ws["period"])
		var ct: float = fposmod(_time + float(ws["ph"]), period)
		if ct > 1.35:
			continue
		var env: float = sin((ct / 1.35) * PI)
		var a: float = env * 0.34 * vis_k
		var sx: float = roundf(float(ws["x"]))
		var sy: float = roundf(float(ws["y"]) + sin(_time * 3.0 + float(ws["ph"])) * 3.0)
		var slen: float = roundf(float(ws["len"]) * (0.65 + 0.35 * env))
		draw_rect(Rect2(sx, sy, slen, 1.0), Color(1.0, 0.96, 0.78, a))
		draw_rect(Rect2(sx + slen * 0.35, sy - 1.0, slen * 0.45, 1.0), Color(1.0, 0.98, 0.88, a * 0.65))


func _draw_autumn_woods(hour: float, nf: float, rain: float) -> void:
	# Berkas cahaya sore keemasan hangat miring di sela tajuk Hutan Gugur (kurva halus tanpa lompatan)
	var day_env: float = smoothstep(7.2, 8.8, hour) * (1.0 - smoothstep(17.2, 18.4, hour))
	var light_k: float = 1.0 - smoothstep(0.05, 0.60, nf)
	var dry_k: float = 1.0 - smoothstep(0.0, 0.40, rain)
	var base_warm: float = lerpf(0.085, 0.14, smoothstep(13.2, 15.6, hour))
	var warm_k: float = base_warm * day_env * light_k * dry_k * _alpha
	if warm_k <= 0.005:
		return
	if _autumn_ray_buf.size() != 4:
		_autumn_ray_buf.resize(4)
	var col: Color = Color(1.0, 0.82, 0.44, warm_k)
	var beam_span: float = 840.0
	for i: int in 3:
		var raw_bx: float = fposmod(float(i) * 280.0 - global_position.x * 0.75 - global_position.y * 0.14, beam_span) - 420.0
		var bx: float = roundf(raw_bx + sin(_time * 0.35 + float(i) * 2.1) * 10.0)
		_autumn_ray_buf[0] = Vector2(bx, -200.0)
		_autumn_ray_buf[1] = Vector2(bx + 36.0, -200.0)
		_autumn_ray_buf[2] = Vector2(bx + 104.0, 200.0)
		_autumn_ray_buf[3] = Vector2(bx + 54.0, 200.0)
		draw_colored_polygon(_autumn_ray_buf, col)

class_name WeatherOverlay
extends Control
## Efek cuaca dinamis: Hujan 2 lapis (parallax), percikan butiran bergravitasi (beads),
## kabut mendung & kabut fajar/pesisir ringan, kilat petir 2-kedipan, dan Salju.
## Aman terhadap `GameStateStore.ref == null` dan menghormati Mode Hemat (`visual_quality_high`).

static var ref: WeatherOverlay = null

const RAIN_BG_COUNT: int = 55
const RAIN_FG_COUNT: int = 65
const MAX_SPLASHES: int = 44
const MAX_SPLASHES_LOW: int = 14
const MAX_SPLASH_BEADS: int = 4
const SNOW_COUNT: int = 65
const GRAV: float = 140.0
const RAIN_RAMP_IN_SEC: float = 8.0
const RAIN_RAMP_OUT_SEC: float = 6.0
const SNOW_RAMP_SEC: float = 5.0
const FOG_RAMP_SEC: float = 4.0
const WET_RISE_SEC: float = 14.0
const WET_DRY_SEC: float = 24.0
const LOW_QUALITY_REDRAW_STEP: float = 0.05

var weather_mode: StringName = &"clear" # &"clear" | &"rain" | &"snow"
var auto_weather: bool = true
var rain_intensity: float = 0.0
var snow_intensity: float = 0.0
var fog_intensity: float = 0.0
var puddle_wetness: float = 0.0
var _snow_calm: bool = false
var _high_quality: bool = true
var _cached_region: StringName = &"village"
var _fog_time: float = 0.0
var _low_redraw_accum: float = 0.0

var _rain_bg: Array[Dictionary] = []
var _rain_fg: Array[Dictionary] = []
var _splashes: Array[Dictionary] = []
var _splash_cursor: int = 0
var _active_splashes: int = 0
var _snow_flakes: Array[Dictionary] = []
var _splash_acc: float = 0.0
var _lt_cd: float = 12.0
var _lt_t: float = 0.0
var _cycle_timer: float = 45.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _enter_tree() -> void:
	ref = self


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
		if EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.disconnect(_on_enemy_defeated)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
	if ref == self:
		ref = null


func _ready() -> void:
	name = "WeatherOverlay"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.randomize()
	_init_particles()
	_high_quality = _is_high_quality()
	_cached_region = _active_region_id(GameStateStore.ref)
	if EventsBus.ref != null:
		if not EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.connect(_on_map_changed)
		if not EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)


func _is_high_quality() -> bool:
	return GameStateStore.ref == null or GameStateStore.ref.visual_quality_high


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	if not high:
		fog_intensity = 0.0
		_lt_t = 0.0
		_ensure_splash_pool()
		for i: int in range(MAX_SPLASHES_LOW, _splashes.size()):
			var sp_hi: Dictionary = _splashes[i]
			if bool(sp_hi["active"]):
				sp_hi["active"] = false
				_active_splashes = maxi(0, _active_splashes - 1)
		_splash_cursor = _splash_cursor % MAX_SPLASHES_LOW
	queue_redraw()


func is_swamp_cleared() -> bool:
	return GameStateStore.ref != null and bool(GameStateStore.ref.flags.get("boss_witch", false))


func is_snow_calmed() -> bool:
	return GameStateStore.ref != null and bool(GameStateStore.ref.flags.get("boss_kryos", false))


func is_snow_calm() -> bool:
	return _snow_calm


func get_rain_intensity() -> float:
	if weather_mode == &"rain" and rain_intensity <= 0.001 and not is_processing():
		return 1.0
	return rain_intensity


func get_snow_intensity() -> float:
	if weather_mode == &"snow" and snow_intensity <= 0.001 and not is_processing():
		return 1.0
	return snow_intensity


func get_fog_intensity() -> float:
	return fog_intensity


func get_wetness() -> float:
	return puddle_wetness


func get_weather_intensity() -> float:
	return maxf(get_rain_intensity(), get_snow_intensity())


func is_raining_active() -> bool:
	return weather_mode == &"rain" or rain_intensity >= 0.15


func get_active_splash_count() -> int:
	return _active_splashes


func get_splash_pool_size() -> int:
	return _splashes.size()


## Menggulir siklus `auto_weather` saat pemain menghabiskan waktu di dalam ruangan (mis. tidur semalaman)
## sesuai `hours * 25.0` detik dunia agar hujan singkat sebelum masuk kamar tidak membeku semalaman.
func advance_hours_while_indoor(hours: float) -> void:
	if hours <= 0.0 or not auto_weather:
		return
	var rem_sec: float = hours * 25.0
	var prev_mode: StringName = weather_mode
	var rid: StringName = _cached_region if _cached_region != &"" else _active_region_id(GameStateStore.ref)
	var guard: int = 0
	while rem_sec > 0.0 and guard < 64:
		guard += 1
		var wait_sec: float = maxf(0.0, _cycle_timer)
		var seg_dt: float = minf(rem_sec, wait_sec)
		if seg_dt > 0.0:
			var rain_target: float = 1.0 if weather_mode == &"rain" else 0.0
			var rain_rate: float = (1.0 / RAIN_RAMP_IN_SEC) if rain_target > rain_intensity else (1.0 / RAIN_RAMP_OUT_SEC)
			rain_intensity = move_toward(rain_intensity, rain_target, rain_rate * seg_dt)

			var snow_target: float = 1.0 if weather_mode == &"snow" else 0.0
			snow_intensity = move_toward(snow_intensity, snow_target, (1.0 / SNOW_RAMP_SEC) * seg_dt)

			if rain_intensity > 0.15:
				puddle_wetness = move_toward(puddle_wetness, minf(1.0, rain_intensity * 1.05), (1.0 / WET_RISE_SEC) * seg_dt)
			else:
				puddle_wetness = move_toward(puddle_wetness, 0.0, (1.0 / WET_DRY_SEC) * seg_dt)

			_cycle_timer -= seg_dt
			rem_sec -= seg_dt

		if _cycle_timer <= 0.0001:
			if rid == &"snow":
				weather_mode = &"snow"
				_cycle_timer = 60.0
			elif rid == &"swamp" and not is_swamp_cleared():
				weather_mode = &"rain"
				_cycle_timer = 60.0
			elif weather_mode == &"clear":
				weather_mode = &"rain"
				_lt_cd = _rng.randf_range(9.0, 16.0)
				_cycle_timer = _rng.randf_range(40.0, 65.0)
			else:
				weather_mode = &"clear"
				_lt_t = 0.0
				_cycle_timer = _rng.randf_range(55.0, 90.0)
		elif rem_sec <= 0.0001:
			break

	if rain_intensity <= 0.005:
		_clear_splashes()
		_lt_t = 0.0
	if weather_mode != prev_mode:
		if EventsBus.ref != null:
			EventsBus.ref.weather_changed.emit(weather_mode)
		if is_inside_tree():
			get_tree().call_group(&"ambient_foliage", &"_refresh_activity")
	queue_redraw()


func set_weather(mode: StringName, manual: bool = true, instant: bool = false) -> void:
	var prev: StringName = weather_mode
	weather_mode = mode
	auto_weather = not manual
	if mode != &"rain":
		_lt_t = 0.0
		if instant:
			rain_intensity = 0.0
			puddle_wetness = 0.0
			_clear_splashes()
	else:
		if prev != &"rain":
			_lt_cd = _rng.randf_range(8.0, 15.0)
		if instant:
			rain_intensity = 1.0
			puddle_wetness = 0.85
	if mode == &"snow" and instant:
		snow_intensity = 1.0
	elif mode != &"snow" and instant:
		snow_intensity = 0.0
	if prev != mode and EventsBus.ref != null:
		EventsBus.ref.weather_changed.emit(weather_mode)
	if is_inside_tree():
		get_tree().call_group(&"ambient_foliage", &"_refresh_activity")
	queue_redraw()


func cycle_weather() -> StringName:
	if weather_mode == &"clear":
		set_weather(&"rain", true)
	elif weather_mode == &"rain":
		set_weather(&"snow", true)
	else:
		set_weather(&"clear", true)
	return weather_mode


func _on_map_changed(map_path: String, _spawn: StringName) -> void:
	var prev: StringName = weather_mode
	var rid: StringName = WorldLayout.id_from_path(map_path)
	_cached_region = rid if rid != &"" else &"village"
	if rid == &"snow":
		weather_mode = &"snow"
		snow_intensity = 1.0
		rain_intensity = 0.0
		puddle_wetness = 0.0
		_clear_splashes()
		_snow_calm = is_snow_calmed()
	elif rid == &"swamp" and auto_weather:
		_snow_calm = false
		snow_intensity = 0.0
		if is_swamp_cleared():
			weather_mode = &"clear"
			rain_intensity = 0.0
			puddle_wetness = 0.0
			fog_intensity = 0.0
			_clear_splashes()
			_lt_t = 0.0
		else:
			weather_mode = &"rain"
			rain_intensity = 1.0
			puddle_wetness = 0.85
	elif auto_weather and weather_mode == &"snow":
		weather_mode = &"clear"
		snow_intensity = 0.0
		_snow_calm = false
	else:
		_snow_calm = false
		if weather_mode == &"rain" and rain_intensity <= 0.001:
			rain_intensity = 1.0
			puddle_wetness = maxf(puddle_wetness, 0.75)
	if prev != weather_mode:
		if EventsBus.ref != null:
			EventsBus.ref.weather_changed.emit(weather_mode)
		if is_inside_tree():
			get_tree().call_group(&"ambient_foliage", &"_refresh_activity")
	queue_redraw()


func _active_region_id(gs: GameStateStore) -> StringName:
	if SceneService.ref != null and SceneService.ref.get_benua_world() != null:
		var pl: Node2D = SceneService.ref.get_current_player()
		if pl != null and is_instance_valid(pl):
			var at_rid: StringName = WorldLayout.region_at(pl.global_position)
			if at_rid != &"":
				return at_rid
	if gs != null and not gs.current_map.is_empty():
		var from_map: StringName = WorldLayout.id_from_path(gs.current_map)
		if from_map != &"":
			return from_map
	return &"village"


func _target_fog_intensity(gs: GameStateStore, rid: StringName) -> float:
	if not _high_quality or gs == null:
		return 0.0
	if rid == &"swamp" and not is_swamp_cleared():
		return 0.42 if rain_intensity > 0.1 else 0.28
	var wild_biome: StringName = AudioService.ref.get_wild_biome() if AudioService.ref != null else &""
	var target_ctx: StringName = wild_biome if wild_biome != &"" else rid
	var dew: float = WorldMicroclimate.effective_morning_dew(gs.world_hour, target_ctx, rain_intensity)
	if dew > 0.02:
		return dew * 0.36
	return 0.0


func _on_enemy_defeated(enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var rid: StringName = _active_region_id(gs)
	if (enemy_id == &"witch" or enemy_id == &"boss_witch" or is_swamp_cleared()) and rid == &"swamp":
		if weather_mode == &"rain" and auto_weather:
			set_weather(&"clear", false)
			if EventsBus.ref != null:
				EventsBus.ref.notification_requested.emit("Kabut gelap mereda... langit Rawa Senja perlahan cerah!")
	elif (enemy_id == &"kryos" or enemy_id == &"boss_kryos" or is_snow_calmed()) and rid == &"snow":
		if not _snow_calm:
			_snow_calm = true
			queue_redraw()
			if EventsBus.ref != null:
				EventsBus.ref.weather_changed.emit(weather_mode)
				EventsBus.ref.notification_requested.emit("Badai salju Puncak Beku melunak... angin utara kembali tenang.")


func _init_particles() -> void:
	_rain_bg.clear()
	for i: int in RAIN_BG_COUNT:
		_rain_bg.append({
			"x": _rng.randf_range(0.0, 540.0),
			"y": _rng.randf_range(0.0, 290.0),
			"speed": _rng.randf_range(230.0, 280.0),
			"len": _rng.randf_range(5.0, 8.0),
		})
	_rain_fg.clear()
	for i: int in RAIN_FG_COUNT:
		_rain_fg.append({
			"x": _rng.randf_range(0.0, 540.0),
			"y": _rng.randf_range(0.0, 290.0),
			"speed": _rng.randf_range(350.0, 430.0),
			"len": _rng.randf_range(8.0, 13.0),
		})
	_snow_flakes.clear()
	for i: int in SNOW_COUNT:
		_snow_flakes.append({
			"x": _rng.randf_range(0.0, 500.0),
			"y": _rng.randf_range(0.0, 280.0),
			"speed": _rng.randf_range(18.0, 36.0),
			"r": _rng.randf_range(0.9, 1.9),
			"phase": _rng.randf_range(0.0, TAU),
		})
	_ensure_splash_pool()


func _ensure_splash_pool() -> void:
	if _splashes.size() == MAX_SPLASHES:
		return
	_splashes.clear()
	for i: int in MAX_SPLASHES:
		var beads: Array[Dictionary] = []
		for b_i: int in MAX_SPLASH_BEADS:
			beads.append({
				"vx": 0.0,
				"vy": 0.0,
				"r": 1.0,
			})
		_splashes.append({
			"active": false,
			"x": 0.0,
			"y": 0.0,
			"age": 0.0,
			"max": 0.25,
			"bead_count": 0,
			"beads": beads,
		})
	_splash_cursor = 0
	_active_splashes = 0


func _clear_splashes() -> void:
	for sp: Dictionary in _splashes:
		sp["active"] = false
	_splash_cursor = 0
	_active_splashes = 0


func _spawn_splash(vw: float, vh: float) -> void:
	_ensure_splash_pool()
	var max_sp: int = MAX_SPLASHES if _high_quality else MAX_SPLASHES_LOW
	var slot_idx: int = -1
	for step_i: int in max_sp:
		var cand: int = (_splash_cursor + step_i) % max_sp
		if not bool(_splashes[cand]["active"]):
			slot_idx = cand
			_splash_cursor = (cand + 1) % max_sp
			break
	if slot_idx < 0:
		return
	var sp: Dictionary = _splashes[slot_idx]
	sp["active"] = true
	_active_splashes += 1
	sp["x"] = _rng.randf_range(10.0, maxf(11.0, vw - 10.0))
	sp["y"] = _rng.randf_range(18.0, maxf(19.0, vh - 8.0))
	sp["age"] = 0.0
	sp["max"] = _rng.randf_range(0.22, 0.30)
	var cnt: int = (2 if not _high_quality else (3 + (1 if _rng.randf() < 0.45 else 0)))
	sp["bead_count"] = cnt
	var beads: Array = sp["beads"] as Array
	for i: int in cnt:
		var s: float = (float(i) / float(maxi(1, cnt - 1)) - 0.5) * 2.0
		var b: Dictionary = beads[i] as Dictionary
		b["vx"] = s * _rng.randf_range(13.0, 24.0) + _rng.randf_range(-3.0, 3.0)
		b["vy"] = -_rng.randf_range(20.0, 34.0)
		b["r"] = _rng.randf_range(0.7, 1.15)


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var dt: float = minf(delta, 0.05)
	var gs: GameStateStore = GameStateStore.ref
	_high_quality = _is_high_quality()
	if gs != null and (gs.is_indoor or gs.is_dark_cave):
		if visible:
			visible = false
		return
	if not visible:
		visible = true

	var rid: StringName = _active_region_id(gs)
	_cached_region = rid

	if auto_weather and (get_tree() == null or not get_tree().paused):
		_cycle_timer -= dt
		if _cycle_timer <= 0.0:
			if rid == &"snow":
				weather_mode = &"snow"
				_cycle_timer = 60.0
			elif rid == &"swamp" and not is_swamp_cleared():
				weather_mode = &"rain"
				_cycle_timer = 60.0
			elif weather_mode == &"clear":
				weather_mode = &"rain"
				_lt_cd = _rng.randf_range(9.0, 16.0)
				_cycle_timer = _rng.randf_range(40.0, 65.0)
				if EventsBus.ref != null:
					EventsBus.ref.weather_changed.emit(weather_mode)
					EventsBus.ref.notification_requested.emit("Langit mendung... gerimis mulai turun membasahi tanah.")
				if is_inside_tree():
					get_tree().call_group(&"ambient_foliage", &"_refresh_activity")
			else:
				weather_mode = &"clear"
				_lt_t = 0.0
				_cycle_timer = _rng.randf_range(55.0, 90.0)
				if EventsBus.ref != null:
					EventsBus.ref.weather_changed.emit(weather_mode)
					EventsBus.ref.notification_requested.emit("Hujan perlahan reda. Langit mulai cerah.")
				if is_inside_tree():
					get_tree().call_group(&"ambient_foliage", &"_refresh_activity")

	# Transisi intensitas cuaca bertahap (mendung -> gerimis -> hujan deras -> reda -> genangan mengering)
	var rain_target: float = 1.0 if weather_mode == &"rain" else 0.0
	var rain_rate: float = (1.0 / RAIN_RAMP_IN_SEC) if rain_target > rain_intensity else (1.0 / RAIN_RAMP_OUT_SEC)
	rain_intensity = move_toward(rain_intensity, rain_target, rain_rate * dt)

	var snow_target: float = 1.0 if weather_mode == &"snow" else 0.0
	snow_intensity = move_toward(snow_intensity, snow_target, (1.0 / SNOW_RAMP_SEC) * dt)

	var fog_target: float = _target_fog_intensity(gs, rid)
	fog_intensity = move_toward(fog_intensity, fog_target, (1.0 / FOG_RAMP_SEC) * dt)

	if rain_intensity > 0.15:
		puddle_wetness = move_toward(puddle_wetness, minf(1.0, rain_intensity * 1.05), (1.0 / WET_RISE_SEC) * dt)
	else:
		puddle_wetness = move_toward(puddle_wetness, 0.0, (1.0 / WET_DRY_SEC) * dt)

	if rain_intensity <= 0.005 and snow_intensity <= 0.005 and fog_intensity <= 0.005:
		if _active_splashes > 0:
			_clear_splashes()
			queue_redraw()
		return

	if fog_intensity > 0.005:
		_fog_time = fmod(_fog_time + dt, 3600.0)

	var vp_sz: Vector2 = get_viewport_rect().size
	var vw: float = maxf(480.0, maxf(size.x, vp_sz.x))
	var vh: float = maxf(270.0, maxf(size.y, vp_sz.y))
	var slant_bg: float = 0.22 if rid == &"desa_pesisir" else 0.19
	var slant_fg: float = 0.25 if rid == &"desa_pesisir" else 0.22
	if rain_intensity > 0.005:
		var spd_scale: float = lerpf(0.72, 1.0, rain_intensity)
		var bg_step: int = 1 if _high_quality else 2
		# Lapis belakang (lebih pelan)
		for bi: int in range(0, _rain_bg.size(), bg_step):
			var d: Dictionary = _rain_bg[bi]
			var spd: float = float(d["speed"]) * spd_scale
			d["x"] = float(d["x"]) - spd * slant_bg * dt
			d["y"] = float(d["y"]) + spd * dt
			if float(d["y"]) > vh + 12.0 or float(d["x"]) < -12.0:
				d["x"] = _rng.randf_range(0.0, vw + 75.0)
				d["y"] = _rng.randf_range(-20.0, -4.0)
		# Lapis depan (lebih cepat & miring)
		for fi: int in range(0, _rain_fg.size(), bg_step):
			var d: Dictionary = _rain_fg[fi]
			var spd: float = float(d["speed"]) * spd_scale
			d["x"] = float(d["x"]) - spd * slant_fg * dt
			d["y"] = float(d["y"]) + spd * dt
			if float(d["y"]) > vh + 14.0 or float(d["x"]) < -14.0:
				d["x"] = _rng.randf_range(0.0, vw + 95.0)
				d["y"] = _rng.randf_range(-24.0, -4.0)

		# Percikan tanah + butiran air (beads), rapat sesuai intensitas hujan & kualitas visual
		_ensure_splash_pool()
		var max_sp: int = MAX_SPLASHES if _high_quality else MAX_SPLASHES_LOW
		var splash_rate: float = (42.0 if _high_quality else 16.0) * rain_intensity * rain_intensity
		_splash_acc = minf(_splash_acc + dt * splash_rate, 4.0)
		while _splash_acc >= 1.0:
			_splash_acc -= 1.0
			if _active_splashes < max_sp:
				_spawn_splash(vw, vh)
		if _active_splashes > 0:
			for i: int in _splashes.size():
				var sp: Dictionary = _splashes[i]
				if not bool(sp["active"]):
					continue
				var age: float = float(sp["age"]) + dt
				if age >= float(sp["max"]):
					sp["active"] = false
					_active_splashes = maxi(0, _active_splashes - 1)
				else:
					sp["age"] = age

		# Kilat petir 2-kedipan hanya saat hujan deras (>= 0.72) di Kualitas Tinggi
		if _high_quality and rain_intensity >= 0.72:
			_lt_cd -= dt
			if _lt_cd <= 0.0:
				_lt_cd = _rng.randf_range(11.0, 20.0)
				_lt_t = 0.45
		if _lt_t > 0.0:
			_lt_t = maxf(0.0, _lt_t - dt)
	if snow_intensity > 0.005:
		var spd_mult: float = 0.52 if _snow_calm else 1.0
		var wind_mult: float = 0.35 if _snow_calm else 1.0
		var snow_step: int = 1 if _high_quality else 2
		for si: int in range(0, _snow_flakes.size(), snow_step):
			var sf: Dictionary = _snow_flakes[si]
			var spd: float = float(sf["speed"]) * spd_mult
			var ph: float = fmod(float(sf["phase"]) + dt * (1.1 if _snow_calm else 1.6), TAU)
			sf["phase"] = ph
			sf["x"] = float(sf["x"]) + (sin(ph) * 14.0 * wind_mult - 8.0 * wind_mult) * dt
			sf["y"] = float(sf["y"]) + spd * dt
			if float(sf["y"]) > vh + 6.0:
				sf["y"] = -4.0
				sf["x"] = _rng.randf_range(0.0, vw + 20.0)
			if float(sf["x"]) < -6.0:
				sf["x"] = vw + 4.0

	if not _high_quality:
		_low_redraw_accum += dt
		if _low_redraw_accum < LOW_QUALITY_REDRAW_STEP:
			return
		_low_redraw_accum = 0.0
	queue_redraw()


func _draw() -> void:
	if rain_intensity <= 0.005 and snow_intensity <= 0.005 and fog_intensity <= 0.005:
		return
	var draw_sz: Vector2 = Vector2(maxf(480.0, size.x), maxf(270.0, size.y))
	var high: bool = _high_quality and _is_high_quality()
	var rid: StringName = _cached_region

	# 0. Pita kabut fajar / rawa sangat tipis (hanya Kualitas Tinggi, alpha <= 0.055 agar piksel 480x270 tetap tajam)
	if high and fog_intensity > 0.005:
		var fi: float = clampf(fog_intensity, 0.0, 1.0)
		var mist_rgb: Color = Color(0.84, 0.92, 0.96, 1.0)
		if rid == &"swamp" and not is_swamp_cleared():
			mist_rgb = Color(0.42, 0.56, 0.48, 1.0)
		elif rid == &"desa_rempah":
			mist_rgb = Color(0.76, 0.92, 0.86, 1.0)
		for bi: int in 3:
			var band_y: float = roundf(draw_sz.y * (0.24 + float(bi) * 0.28) + sin(_fog_time * (0.28 + float(bi) * 0.09) + float(bi) * 2.1) * 6.0)
			var band_h: float = roundf(22.0 + float(bi) * 8.0)
			var band_a: float = fi * (0.045 if bi == 1 else 0.035)
			draw_rect(Rect2(0.0, band_y, draw_sz.x, band_h), Color(mist_rgb.r, mist_rgb.g, mist_rgb.b, band_a))

	if rain_intensity > 0.005:
		var ri: float = clampf(rain_intensity, 0.0, 1.0)
		var slant_bg: float = 0.22 if rid == &"desa_pesisir" else 0.19
		var slant_fg: float = 0.25 if rid == &"desa_pesisir" else 0.22
		# 1. Kabut mendung tipis menyesuaikan wilayah (tetap ringan & terbaca di 480x270)
		var haze_col: Color = Color(0.11, 0.204, 0.314, 0.12 * ri)
		if rid == &"swamp" and not is_swamp_cleared():
			haze_col = Color(0.10, 0.21, 0.24, 0.13 * ri)
		elif rid == &"desa_pesisir":
			haze_col = Color(0.12, 0.23, 0.33, 0.11 * ri)
		draw_rect(Rect2(Vector2.ZERO, draw_sz), haze_col)

		# 2. Lapis hujan belakang (muncul duluan saat gerimis)
		var bg_n: int = clampi(int(ceil(float(_rain_bg.size()) * ri)), 0, _rain_bg.size())
		var bg_a: float = 0.28 * clampf(ri * 1.15, 0.0, 1.0)
		var step: int = 1 if high else 2
		for i: int in range(0, bg_n, step):
			var d: Dictionary = _rain_bg[i]
			var p: Vector2 = Vector2(float(d["x"]), float(d["y"]))
			var l: float = float(d["len"]) * lerpf(0.70, 1.0, ri)
			draw_line(p, p + Vector2(-l * slant_bg, l), Color(0.72, 0.85, 0.98, bg_a), 0.8)

		# 3. Percikan tanah + butiran air memantul (Mode Hemat memakai rect 1-px ringan tanpa draw_circle)
		if _active_splashes > 0:
			for sp: Dictionary in _splashes:
				if not bool(sp["active"]):
					continue
				var sx: float = float(sp["x"])
				var sy: float = float(sp["y"])
				var age: float = float(sp["age"])
				var p: float = age / maxf(0.01, float(sp["max"]))
				var ma: float = sin(p * PI) * 0.42 * ri
				if high:
					var rx: float = 2.0 + p * 3.4
					var ry: float = 0.7 + p * 0.75
					draw_set_transform(Vector2(sx, sy), 0.0, Vector2(1.0, ry / rx))
					draw_circle(Vector2.ZERO, rx, Color(0.824, 0.933, 1.0, ma))
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
					if p < 0.32:
						draw_circle(Vector2(sx, sy - 0.4), 0.95, Color(1.0, 1.0, 1.0, (1.0 - p / 0.32) * 0.85 * ri))
					var beads: Array = sp["beads"] as Array
					var b_cnt: int = mini(int(sp["bead_count"]), beads.size())
					for bi_idx: int in b_cnt:
						var b: Dictionary = beads[bi_idx] as Dictionary
						var bx: float = sx + float(b["vx"]) * age
						var by: float = sy + float(b["vy"]) * age + 0.5 * GRAV * age * age
						var ba: float = maxf(0.0, (1.0 - p * p) * 0.88 * ri)
						var br: float = float(b["r"]) * (1.0 - p * 0.4)
						draw_circle(Vector2(bx, by), br, Color(0.90, 0.96, 1.0, ba))
				else:
					var rw: float = roundf(2.0 + p * 4.0)
					draw_rect(Rect2(roundf(sx - rw * 0.5), roundf(sy), rw, 1.0), Color(0.84, 0.94, 1.0, ma))
					if p < 0.35:
						draw_rect(Rect2(roundf(sx), roundf(sy - 1.0), 1.0, 1.0), Color(0.96, 0.99, 1.0, (1.0 - p / 0.35) * 0.75 * ri))

		# 4. Lapis hujan depan (mulai muncul setelah gerimis menebal > 0.14)
		var fg_k: float = clampf((ri - 0.14) / 0.86, 0.0, 1.0)
		var fg_n: int = clampi(int(ceil(float(_rain_fg.size()) * fg_k)), 0, _rain_fg.size())
		var fg_a: float = 0.58 * fg_k
		for i: int in range(0, fg_n, step):
			var d: Dictionary = _rain_fg[i]
			var p: Vector2 = Vector2(float(d["x"]), float(d["y"]))
			var l: float = float(d["len"]) * lerpf(0.75, 1.0, fg_k)
			draw_line(p, p + Vector2(-l * slant_fg, l), Color(0.82, 0.92, 1.0, fg_a), 1.0)

		# 5. Kilat petir 2-kedipan (#d0e8ff)
		if high and _lt_t > 0.0:
			var el: float = 0.45 - _lt_t
			var fa: float = 0.82 if el < 0.07 else (0.16 if el < 0.14 else (0.62 if el < 0.23 else maxf(0.0, 0.62 * (1.0 - (el - 0.23) / 0.22))))
			draw_rect(Rect2(Vector2.ZERO, draw_sz), Color(0.816, 0.910, 1.0, fa * 0.44 * ri))
	if snow_intensity > 0.005:
		var si: float = clampf(snow_intensity, 0.0, 1.0)
		var flake_alpha: float = (0.56 if _snow_calm else 0.78) * si
		var snow_n: int = clampi(int(ceil(float(_snow_flakes.size()) * si)), 0, _snow_flakes.size())
		var snow_step: int = 2 if (not high or _snow_calm) else 1
		for i: int in range(0, snow_n, snow_step):
			var sf: Dictionary = _snow_flakes[i]
			var p: Vector2 = Vector2(float(sf["x"]), float(sf["y"]))
			if high:
				draw_circle(p, float(sf["r"]), Color(0.94, 0.98, 1.0, flake_alpha))
			else:
				var sz: float = 2.0 if float(sf["r"]) >= 1.4 else 1.0
				draw_rect(Rect2(roundf(p.x), roundf(p.y), sz, sz), Color(0.94, 0.98, 1.0, flake_alpha))

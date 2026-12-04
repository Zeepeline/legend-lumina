class_name WeatherOverlay
extends Control
## Efek cuaca dinamis persis versi web: Hujan 2 lapis (parallax), percikan butiran bergravitasi (beads), kabut biru, kilat petir 2-kedipan, dan Salju.

static var ref: WeatherOverlay = null

const RAIN_BG_COUNT: int = 55
const RAIN_FG_COUNT: int = 65
const MAX_SPLASHES: int = 44
const SNOW_COUNT: int = 65
const GRAV: float = 140.0
const RAIN_RAMP_IN_SEC: float = 8.0
const RAIN_RAMP_OUT_SEC: float = 6.0
const SNOW_RAMP_SEC: float = 5.0
const WET_RISE_SEC: float = 14.0
const WET_DRY_SEC: float = 24.0

var weather_mode: StringName = &"clear" # &"clear" | &"rain" | &"snow"
var auto_weather: bool = true
var rain_intensity: float = 0.0
var snow_intensity: float = 0.0
var puddle_wetness: float = 0.0
var _snow_calm: bool = false

var _rain_bg: Array[Dictionary] = []
var _rain_fg: Array[Dictionary] = []
var _splashes: Array[Dictionary] = []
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
	if ref == self:
		ref = null


func _ready() -> void:
	name = "WeatherOverlay"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.randomize()
	_init_particles()
	if EventsBus.ref != null:
		EventsBus.ref.map_changed.connect(_on_map_changed)
		EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)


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


func get_wetness() -> float:
	return puddle_wetness


func get_weather_intensity() -> float:
	return maxf(get_rain_intensity(), get_snow_intensity())


func is_raining_active() -> bool:
	return weather_mode == &"rain" or rain_intensity >= 0.15


func set_weather(mode: StringName, manual: bool = true, instant: bool = false) -> void:
	var prev: StringName = weather_mode
	weather_mode = mode
	auto_weather = not manual
	if mode != &"rain":
		_lt_t = 0.0
		if instant:
			rain_intensity = 0.0
			puddle_wetness = 0.0
			_splashes.clear()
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
	if rid == &"snow":
		weather_mode = &"snow"
		snow_intensity = 1.0
		rain_intensity = 0.0
		puddle_wetness = 0.0
		_splashes.clear()
		_snow_calm = is_snow_calmed()
	elif rid == &"swamp" and auto_weather:
		_snow_calm = false
		snow_intensity = 0.0
		if is_swamp_cleared():
			weather_mode = &"clear"
			rain_intensity = 0.0
			puddle_wetness = 0.0
			_splashes.clear()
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
	if prev != weather_mode and EventsBus.ref != null:
		EventsBus.ref.weather_changed.emit(weather_mode)
	queue_redraw()


func _active_region_id(gs: GameStateStore) -> StringName:
	if SceneService.ref != null and SceneService.ref.get_benua_world() != null:
		var pl: Node2D = SceneService.ref.get_current_player()
		if pl != null and is_instance_valid(pl):
			var at_rid: StringName = WorldLayout.region_at(pl.global_position)
			if at_rid != &"":
				return at_rid
	return WorldLayout.id_from_path(gs.current_map) if gs != null else &"village"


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


func _spawn_splash(vw: float, vh: float) -> void:
	var sx: float = _rng.randf_range(10.0, vw - 10.0)
	var sy: float = _rng.randf_range(18.0, vh - 8.0)
	var cnt: int = 3 + (1 if _rng.randf() < 0.45 else 0)
	var beads: Array[Dictionary] = []
	for i: int in cnt:
		var s: float = (float(i) / float(cnt - 1) - 0.5) * 2.0
		beads.append({
			"vx": s * _rng.randf_range(13.0, 24.0) + _rng.randf_range(-3.0, 3.0),
			"vy": -_rng.randf_range(20.0, 34.0),
			"r": _rng.randf_range(0.7, 1.15),
		})
	_splashes.append({
		"x": sx,
		"y": sy,
		"age": 0.0,
		"max": _rng.randf_range(0.22, 0.30),
		"beads": beads,
	})


func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and (gs.is_indoor or gs.is_dark_cave):
		if visible:
			visible = false
		return
	if not visible:
		visible = true

	if auto_weather and (get_tree() == null or not get_tree().paused):
		_cycle_timer -= dt
		if _cycle_timer <= 0.0:
			var rid: StringName = _active_region_id(gs)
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

	if rain_intensity > 0.15:
		puddle_wetness = move_toward(puddle_wetness, minf(1.0, rain_intensity * 1.05), (1.0 / WET_RISE_SEC) * dt)
	else:
		puddle_wetness = move_toward(puddle_wetness, 0.0, (1.0 / WET_DRY_SEC) * dt)

	if rain_intensity <= 0.005 and snow_intensity <= 0.005:
		if not _splashes.is_empty():
			_splashes.clear()
			queue_redraw()
		return

	var vp_sz: Vector2 = get_viewport_rect().size
	var vw: float = maxf(480.0, maxf(size.x, vp_sz.x))
	var vh: float = maxf(270.0, maxf(size.y, vp_sz.y))
	if rain_intensity > 0.005:
		var spd_scale: float = lerpf(0.72, 1.0, rain_intensity)
		# Lapis belakang (lebih pelan)
		for d: Dictionary in _rain_bg:
			var spd: float = float(d["speed"]) * spd_scale
			d["x"] = float(d["x"]) - spd * 0.19 * dt
			d["y"] = float(d["y"]) + spd * dt
			if float(d["y"]) > vh + 12.0 or float(d["x"]) < -12.0:
				d["x"] = _rng.randf_range(0.0, vw + 75.0)
				d["y"] = _rng.randf_range(-20.0, -4.0)
		# Lapis depan (lebih cepat & miring)
		for d: Dictionary in _rain_fg:
			var spd: float = float(d["speed"]) * spd_scale
			d["x"] = float(d["x"]) - spd * 0.22 * dt
			d["y"] = float(d["y"]) + spd * dt
			if float(d["y"]) > vh + 14.0 or float(d["x"]) < -14.0:
				d["x"] = _rng.randf_range(0.0, vw + 95.0)
				d["y"] = _rng.randf_range(-24.0, -4.0)

		# Percikan tanah + butiran air (beads), rapat sesuai intensitas hujan
		var splash_rate: float = 42.0 * rain_intensity * rain_intensity
		_splash_acc = minf(_splash_acc + dt * splash_rate, 4.0)
		while _splash_acc >= 1.0:
			_splash_acc -= 1.0
			if _splashes.size() < MAX_SPLASHES:
				_spawn_splash(vw, vh)
		for i: int in range(_splashes.size() - 1, -1, -1):
			var sp: Dictionary = _splashes[i]
			var age: float = float(sp["age"]) + dt
			if age >= float(sp["max"]):
				_splashes.remove_at(i)
			else:
				sp["age"] = age

		# Kilat petir 2-kedipan hanya saat hujan cukup deras (>= 0.72)
		if rain_intensity >= 0.72:
			_lt_cd -= dt
			if _lt_cd <= 0.0:
				_lt_cd = _rng.randf_range(11.0, 20.0)
				_lt_t = 0.45
		if _lt_t > 0.0:
			_lt_t = maxf(0.0, _lt_t - dt)
	if snow_intensity > 0.005:
		var spd_mult: float = 0.52 if _snow_calm else 1.0
		var wind_mult: float = 0.35 if _snow_calm else 1.0
		for sf: Dictionary in _snow_flakes:
			var spd: float = float(sf["speed"]) * spd_mult
			var ph: float = float(sf["phase"]) + dt * (1.1 if _snow_calm else 1.6)
			sf["phase"] = ph
			sf["x"] = float(sf["x"]) + (sin(ph) * 14.0 * wind_mult - 8.0 * wind_mult) * dt
			sf["y"] = float(sf["y"]) + spd * dt
			if float(sf["y"]) > vh + 6.0:
				sf["y"] = -4.0
				sf["x"] = _rng.randf_range(0.0, vw + 20.0)
			if float(sf["x"]) < -6.0:
				sf["x"] = vw + 4.0

	queue_redraw()


func _draw() -> void:
	if rain_intensity <= 0.005 and snow_intensity <= 0.005:
		return
	var draw_sz: Vector2 = Vector2(maxf(480.0, size.x), maxf(270.0, size.y))
	if rain_intensity > 0.005:
		var ri: float = clampf(rain_intensity, 0.0, 1.0)
		# 1. Kabut mendung biru tipis (#1c3450), menebal halus mengikuti intensitas
		draw_rect(Rect2(Vector2.ZERO, draw_sz), Color(0.11, 0.204, 0.314, 0.12 * ri))

		# 2. Lapis hujan belakang (muncul duluan saat gerimis)
		var bg_n: int = clampi(int(ceil(float(_rain_bg.size()) * ri)), 0, _rain_bg.size())
		var bg_a: float = 0.28 * clampf(ri * 1.15, 0.0, 1.0)
		for i: int in bg_n:
			var d: Dictionary = _rain_bg[i]
			var p: Vector2 = Vector2(float(d["x"]), float(d["y"]))
			var l: float = float(d["len"]) * lerpf(0.70, 1.0, ri)
			draw_line(p, p + Vector2(-l * 0.19, l), Color(0.72, 0.85, 0.98, bg_a), 0.8)

		# 3. Percikan tanah + butiran air memantul (beads)
		for sp: Dictionary in _splashes:
			var sx: float = float(sp["x"])
			var sy: float = float(sp["y"])
			var age: float = float(sp["age"])
			var p: float = age / maxf(0.01, float(sp["max"]))
			var ma: float = sin(p * PI) * 0.42 * ri
			var rx: float = 2.0 + p * 3.4
			var ry: float = 0.7 + p * 0.75
			draw_set_transform(Vector2(sx, sy), 0.0, Vector2(1.0, ry / rx))
			draw_circle(Vector2.ZERO, rx, Color(0.824, 0.933, 1.0, ma))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if p < 0.32:
				draw_circle(Vector2(sx, sy - 0.4), 0.95, Color(1.0, 1.0, 1.0, (1.0 - p / 0.32) * 0.85 * ri))
			var beads: Array = sp["beads"]
			for b_var: Variant in beads:
				var b: Dictionary = b_var as Dictionary
				var bx: float = sx + float(b["vx"]) * age
				var by: float = sy + float(b["vy"]) * age + 0.5 * GRAV * age * age
				var ba: float = maxf(0.0, (1.0 - p * p) * 0.88 * ri)
				var br: float = float(b["r"]) * (1.0 - p * 0.4)
				draw_circle(Vector2(bx, by), br, Color(0.90, 0.96, 1.0, ba))

		# 4. Lapis hujan depan (mulai muncul setelah gerimis menebal > 0.14)
		var fg_k: float = clampf((ri - 0.14) / 0.86, 0.0, 1.0)
		var fg_n: int = clampi(int(ceil(float(_rain_fg.size()) * fg_k)), 0, _rain_fg.size())
		var fg_a: float = 0.58 * fg_k
		for i: int in fg_n:
			var d: Dictionary = _rain_fg[i]
			var p: Vector2 = Vector2(float(d["x"]), float(d["y"]))
			var l: float = float(d["len"]) * lerpf(0.75, 1.0, fg_k)
			draw_line(p, p + Vector2(-l * 0.22, l), Color(0.82, 0.92, 1.0, fg_a), 1.0)

		# 5. Kilat petir 2-kedipan (#d0e8ff)
		if _lt_t > 0.0:
			var el: float = 0.45 - _lt_t
			var fa: float = 0.82 if el < 0.07 else (0.16 if el < 0.14 else (0.62 if el < 0.23 else maxf(0.0, 0.62 * (1.0 - (el - 0.23) / 0.22))))
			draw_rect(Rect2(Vector2.ZERO, draw_sz), Color(0.816, 0.910, 1.0, fa * 0.44 * ri))
	if snow_intensity > 0.005:
		var si: float = clampf(snow_intensity, 0.0, 1.0)
		var flake_alpha: float = (0.56 if _snow_calm else 0.78) * si
		var snow_n: int = clampi(int(ceil(float(_snow_flakes.size()) * si)), 0, _snow_flakes.size())
		for i: int in snow_n:
			if _snow_calm and (i % 2) == 1:
				continue
			var sf: Dictionary = _snow_flakes[i]
			var p: Vector2 = Vector2(float(sf["x"]), float(sf["y"]))
			draw_circle(p, float(sf["r"]), Color(0.94, 0.98, 1.0, flake_alpha))

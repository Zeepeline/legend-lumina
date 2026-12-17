class_name FireflySwarm
extends Node2D
## Kawanan kunang-kunang hangat yang muncul alami saat senja & malam per wilayah:
## desa, danau, sungai, hutan, padang, 4 desa baru, serta Rawa Senja pulih pasca `boss_witch`.
## Pada siang hari, saat hujan, atau di Mode Hemat node otomatis tidur (set_process(false), CPU 0%).

const REDRAW_STEP: float = 0.05
const REF_AREA_PX2: float = 1032192.0 # ~1024x1008 (Desa Lumina)
const MAX_FLY_COUNT: int = 84

const SUPPORTED_REGIONS: Array[StringName] = [
	&"village", &"lake", &"forest", &"deepwood", &"river", &"meadow",
	&"desa_pertanian", &"desa_rempah", &"desa_ternak", &"desa_pesisir",
	&"swamp",
]

var _bounds: Vector2 = Vector2(1024.0, 720.0)
var _region_id: StringName = &""
var _requested_count: int = -1
var _seed_val: int = 101
var _fly_cx: PackedFloat32Array = PackedFloat32Array()
var _fly_cy: PackedFloat32Array = PackedFloat32Array()
var _fly_rx: PackedFloat32Array = PackedFloat32Array()
var _fly_ry: PackedFloat32Array = PackedFloat32Array()
var _fly_spd: PackedFloat32Array = PackedFloat32Array()
var _fly_ph: PackedFloat32Array = PackedFloat32Array()
var _fly_blink: PackedFloat32Array = PackedFloat32Array()
var _fly_tone: PackedInt32Array = PackedInt32Array()
var _halo_palette: PackedColorArray = PackedColorArray()
var _core_palette: PackedColorArray = PackedColorArray()
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _alpha: float = 0.0
var _weather_mode: StringName = &"clear"


func _init() -> void:
	material = NightLightFx.additive_light_material()


static func supports_region(region_id: StringName) -> bool:
	return SUPPORTED_REGIONS.has(region_id)


func get_fly_count() -> int:
	return _fly_cx.size()


static func default_count_for_region(region_id: StringName, area_size: Vector2 = Vector2(1024.0, 1008.0)) -> int:
	var base: int = 24
	match region_id:
		&"lake", &"forest":
			base = 34
		&"deepwood":
			base = 44
		&"desa_pertanian":
			base = 28
		&"desa_rempah":
			base = 30
		&"desa_ternak":
			base = 12
		&"desa_pesisir":
			base = 10
		&"swamp":
			base = 26
		_:
			base = 24
	var area_ratio: float = clampf((area_size.x * area_size.y) / REF_AREA_PX2, 0.65, 2.4)
	return clampi(int(roundf(float(base) * area_ratio)), 8, MAX_FLY_COUNT)


func configure_for_region(region_id: StringName, area_size: Vector2, seed_val: int = -1) -> void:
	var s: int = seed_val if seed_val >= 0 else (absi(String(region_id).hash()) + 17)
	configure(area_size, -1, s, region_id)


func configure(area_size: Vector2, count: int = 24, seed_val: int = 101, region_id: StringName = &"") -> void:
	_bounds = area_size
	_requested_count = count
	_seed_val = seed_val
	_region_id = region_id
	_rebuild_swarm()


func _detect_region_id() -> StringName:
	if _region_id != &"":
		return _region_id
	var p: Node = get_parent()
	if p != null and not p.scene_file_path.is_empty():
		var from_scene: StringName = WorldLayout.id_from_path(p.scene_file_path)
		if from_scene != &"":
			return from_scene
	if is_inside_tree():
		var center_world: Vector2 = global_position + _bounds * 0.5
		var at_rid: StringName = WorldLayout.region_at(center_world)
		if at_rid != &"":
			return at_rid
	return &""


func _is_swamp_restored() -> bool:
	return GameStateStore.ref != null and bool(GameStateStore.ref.flags.get("boss_witch", false))


func _rebuild_swarm() -> void:
	var rid: StringName = _region_id
	var rx_min: float = 12.0
	var rx_max: float = 32.0
	var ry_min: float = 8.0
	var ry_max: float = 22.0
	var spd_min: float = 0.45
	var spd_max: float = 0.95
	var blink_min: float = 1.6
	var blink_max: float = 3.2

	match rid:
		&"desa_pertanian":
			# Kunang-kunang hangat ladang emas-madu
			_halo_palette = [
				Color(0.98, 0.84, 0.34, 1.0),
				Color(0.98, 0.84, 0.34, 1.0),
				Color(0.90, 0.94, 0.44, 1.0),
			]
			_core_palette = [
				Color(1.0, 0.96, 0.68, 1.0),
				Color(1.0, 0.96, 0.68, 1.0),
				Color(1.0, 0.99, 0.78, 1.0),
			]
			rx_min = 14.0
			rx_max = 34.0
		&"desa_rempah":
			# Pendar teal-lumut lembut khas lumut lumen & kebun herba berundak
			_halo_palette = [
				Color(0.24, 0.88, 0.76, 1.0),
				Color(0.24, 0.88, 0.76, 1.0),
				Color(0.86, 0.84, 0.40, 1.0),
			]
			_core_palette = [
				Color(0.68, 1.0, 0.92, 1.0),
				Color(0.68, 1.0, 0.92, 1.0),
				Color(0.98, 0.96, 0.72, 1.0),
			]
			spd_min = 0.36
			spd_max = 0.76
			blink_min = 1.3
			blink_max = 2.6
		&"desa_ternak":
			# Kunang-kunang tipis & berangin di padang kandang timur
			_halo_palette = [
				Color(0.90, 0.92, 0.50, 1.0),
				Color(0.82, 0.94, 0.58, 1.0),
			]
			_core_palette = [
				Color(1.0, 0.98, 0.80, 1.0),
				Color(0.96, 1.0, 0.84, 1.0),
			]
			rx_min = 16.0
			rx_max = 38.0
			ry_min = 6.0
			ry_max = 16.0
		&"desa_pesisir":
			# Pendar tipis dermaga pesisir (emas hangat & mutiara laut pucat)
			_halo_palette = [
				Color(0.88, 0.92, 0.62, 1.0),
				Color(0.56, 0.90, 0.96, 1.0),
			]
			_core_palette = [
				Color(1.0, 0.98, 0.82, 1.0),
				Color(0.88, 0.98, 1.0, 1.0),
			]
			rx_min = 14.0
			rx_max = 34.0
			ry_min = 6.0
			ry_max = 15.0
		&"swamp":
			# Kunang-kunang rawa pulih mint hangat pasca Morgath (boss_witch)
			_halo_palette = [
				Color(0.38, 0.94, 0.74, 1.0),
				Color(0.38, 0.94, 0.74, 1.0),
				Color(0.86, 0.96, 0.54, 1.0),
			]
			_core_palette = [
				Color(0.78, 1.0, 0.90, 1.0),
				Color(0.78, 1.0, 0.90, 1.0),
				Color(1.0, 0.99, 0.80, 1.0),
			]
			spd_min = 0.38
			spd_max = 0.80
			blink_min = 1.4
			blink_max = 2.8
		&"deepwood":
			# Kunang-kunang biru bercahaya khas Hutan Dalam
			_halo_palette = [
				Color(0.20, 0.58, 1.0, 1.0),
				Color(0.30, 0.80, 1.0, 1.0),
				Color(0.36, 0.54, 1.0, 1.0),
			]
			_core_palette = [
				Color(0.86, 0.97, 1.0, 1.0),
				Color(0.92, 0.99, 1.0, 1.0),
				Color(0.84, 0.93, 1.0, 1.0),
			]
			spd_min = 0.34
			spd_max = 0.76
			blink_min = 1.2
			blink_max = 2.5
		&"lake":
			# Kunang-kunang Danau Cermin: hangat emas + sedikit kilau biru-air lembut
			_halo_palette = [
				Color(0.86, 0.96, 0.42, 1.0),
				Color(0.86, 0.96, 0.42, 1.0),
				Color(0.52, 0.92, 0.88, 1.0),
			]
			_core_palette = [
				Color(0.98, 1.0, 0.72, 1.0),
				Color(0.98, 1.0, 0.72, 1.0),
				Color(0.84, 1.0, 0.96, 1.0),
			]
		_:
			_halo_palette = [Color(0.86, 0.96, 0.42, 1.0)]
			_core_palette = [Color(0.98, 1.0, 0.72, 1.0)]

	var final_count: int
	if _requested_count <= 0:
		final_count = default_count_for_region(rid, _bounds)
	elif rid == &"desa_ternak" or rid == &"desa_pesisir":
		final_count = mini(_requested_count, default_count_for_region(rid, _bounds))
	else:
		final_count = clampi(_requested_count, 1, MAX_FLY_COUNT)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = _seed_val
	_fly_cx.resize(final_count)
	_fly_cy.resize(final_count)
	_fly_rx.resize(final_count)
	_fly_ry.resize(final_count)
	_fly_spd.resize(final_count)
	_fly_ph.resize(final_count)
	_fly_blink.resize(final_count)
	_fly_tone.resize(final_count)
	var max_cx: float = maxf(64.0, _bounds.x - 48.0)
	var max_cy: float = maxf(64.0, _bounds.y - 48.0)
	var pal_n: int = maxi(1, _halo_palette.size())
	for i: int in final_count:
		_fly_cx[i] = rng.randf_range(48.0, max_cx)
		_fly_cy[i] = rng.randf_range(48.0, max_cy)
		_fly_rx[i] = rng.randf_range(rx_min, rx_max)
		_fly_ry[i] = rng.randf_range(ry_min, ry_max)
		_fly_spd[i] = rng.randf_range(spd_min, spd_max)
		_fly_ph[i] = rng.randf_range(0.0, TAU)
		_fly_blink[i] = rng.randf_range(blink_min, blink_max)
		_fly_tone[i] = i % pal_n
	_sync_z_index()


func _sync_z_index() -> void:
	z_index = 0 if _region_id == &"deepwood" else 12


func _ready() -> void:
	name = "FireflySwarm"
	material = NightLightFx.additive_light_material()
	var detected: StringName = _detect_region_id()
	if detected != _region_id:
		_region_id = detected
		_rebuild_swarm()
	_sync_z_index()
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"enemy_defeated") and not EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)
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
		if EventsBus.ref.has_signal(&"enemy_defeated") and EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.disconnect(_on_enemy_defeated)


func _on_quality_changed(_high: bool) -> void:
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	_on_time_changed(h)


func _on_weather_changed(mode: StringName) -> void:
	_weather_mode = mode
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	_on_time_changed(h)


func _on_enemy_defeated(enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	if _region_id != &"swamp":
		return
	if enemy_id == &"witch" or enemy_id == &"boss_witch" or _is_swamp_restored():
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
	# Di Rawa Senja, kunang-kunang mint hangat baru muncul setelah Morgath (boss_witch) dikalahkan.
	if _region_id == &"swamp" and not _is_swamp_restored():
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
	if not is_finite(delta):
		return
	var dt: float = maxf(0.0, delta)
	_time = fmod(_time + dt, TAU * 1000.0)
	_redraw_accum += dt
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	var vis: Rect2 = _get_visible_local_rect(48.0)
	if vis.size != Vector2.ZERO and not vis.intersects(Rect2(Vector2.ZERO, _bounds)):
		return
	queue_redraw()


func _draw() -> void:
	var n: int = _fly_cx.size()
	if _alpha <= 0.02 or n == 0:
		return
	var vis: Rect2 = _get_visible_local_rect(24.0)
	var cull: bool = vis.size != Vector2.ZERO
	if cull and not vis.intersects(Rect2(Vector2.ZERO, _bounds)):
		return
	var min_x: float = vis.position.x
	var max_x: float = vis.end.x
	var min_y: float = vis.position.y
	var max_y: float = vis.end.y
	var pal_n: int = _halo_palette.size()
	var core_n: int = _core_palette.size()
	var default_halo: Color = Color(0.86, 0.96, 0.42, 1.0)
	var default_core: Color = Color(0.98, 1.0, 0.72, 1.0)
	var halo_strength: float = 0.24 if (_region_id == &"desa_ternak" or _region_id == &"desa_pesisir") else 0.28
	for i: int in n:
		var ph: float = _fly_ph[i]
		var spd: float = _fly_spd[i]
		var px: float = roundf(_fly_cx[i] + cos(_time * spd + ph) * _fly_rx[i])
		var py: float = roundf(_fly_cy[i] + sin(_time * spd * 1.4 + ph) * _fly_ry[i])
		if cull and (px < min_x or px > max_x or py < min_y or py > max_y):
			continue
		var glow: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * _fly_blink[i] + ph * 2.0))
		var a: float = _alpha * glow
		if a < 0.08:
			continue
		var ti: int = _fly_tone[i]
		var hc: Color = _halo_palette[ti] if (ti >= 0 and ti < pal_n) else default_halo
		var cc: Color = _core_palette[ti] if (ti >= 0 and ti < core_n) else default_core
		# Halo hangat 3x3 + inti piksel terang 1x1
		draw_rect(Rect2(px - 1.0, py - 1.0, 3.0, 3.0), Color(hc.r, hc.g, hc.b, a * halo_strength))
		draw_rect(Rect2(px, py, 1.0, 1.0), Color(cc.r, cc.g, cc.b, a * 0.95))

class_name CloudShadows
extends Node2D
## Bayangan awan yang berjalan pelan di atas peta luar (gaya pixel art).
## Menutupi area kamera saja; memakai tekstur FastNoiseLite seamless (2 lookup per piksel — ringan di Android)
## pada koordinat dunia sehingga bayangan tetap "menempel" ke dunia saat kamera bergerak.

const SHADER: Shader = preload("res://systems/world/cloud_shadows.gdshader")
const MARGIN: float = 32.0
const BASE_INTENSITY: float = 0.30
const FADE_SPEED: float = 0.6
const DEFAULT_WIND: Vector2 = Vector2(7.0, 2.5)
const SCALE_MAIN: float = 0.0019
const SCALE_DETAIL: float = 0.0046
const DETAIL_WIND_MULT: float = 1.22
const PERIOD_MAIN: float = 1.0 / SCALE_MAIN
const PERIOD_DETAIL: float = 1.0 / SCALE_DETAIL
const DEFAULT_BIOME_PROFILE: Dictionary = {"mult": 1.0, "wind": DEFAULT_WIND}
const BIOME_PROFILES: Dictionary = {
	&"flower_meadow": {"mult": 1.22, "wind": Vector2(9.2, 3.0)},
	&"golden_steppe": {"mult": 1.30, "wind": Vector2(15.0, 4.0)},
	&"coastal": {"mult": 1.18, "wind": Vector2(13.5, 3.5)},
	&"pine_highlands": {"mult": 1.24, "wind": Vector2(12.5, 4.5)},
	&"woodland": {"mult": 0.40, "wind": Vector2(5.5, 2.0)},
	&"autumn_woods": {"mult": 0.88, "wind": Vector2(8.0, 2.8)},
	&"river_valley": {"mult": 1.04, "wind": Vector2(7.8, 2.6)},
	&"wetland": {"mult": 0.84, "wind": Vector2(5.2, 1.8)},
	&"grassland": {"mult": 1.12, "wind": Vector2(8.6, 2.8)},
}

static var _noise_tex: Texture2D = null

var _rect: ColorRect = null
var _mat: ShaderMaterial = null
var _drift_main: Vector2 = Vector2.ZERO
var _drift_detail: Vector2 = Vector2.ZERO
var _level: float = 0.0
var _biome_mult: float = 1.0
var _wind_cur: Vector2 = DEFAULT_WIND
var _target_biome_mult: float = 1.0
var _target_wind: Vector2 = DEFAULT_WIND
var _biome_poll_acc: float = 0.0
var _active_biome: StringName = &""


static func biome_cloud_profile(biome: StringName) -> Dictionary:
	return BIOME_PROFILES.get(biome, DEFAULT_BIOME_PROFILE) as Dictionary


func _sync_biome_targets(biome: StringName) -> void:
	var prof: Dictionary = biome_cloud_profile(biome)
	_target_biome_mult = float(prof["mult"])
	_target_wind = prof["wind"] as Vector2


static func _shared_noise_texture() -> Texture2D:
	if _noise_tex == null:
		var fn: FastNoiseLite = FastNoiseLite.new()
		fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		fn.seed = 4072
		fn.frequency = 0.022
		fn.fractal_type = FastNoiseLite.FRACTAL_FBM
		fn.fractal_octaves = 3
		fn.fractal_lacunarity = 2.0
		fn.fractal_gain = 0.5
		var img: Image = fn.get_seamless_image(128, 128, false, false, 0.18)
		_noise_tex = ImageTexture.create_from_image(img)
	return _noise_tex


func _ready() -> void:
	name = "CloudShadows"
	z_index = 60
	z_as_relative = false
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.set_shader_parameter(&"noise_tex", _shared_noise_texture())
	_mat.set_shader_parameter(&"scale_main", SCALE_MAIN)
	_mat.set_shader_parameter(&"scale_detail", SCALE_DETAIL)
	_mat.set_shader_parameter(&"drift_main", _drift_main)
	_mat.set_shader_parameter(&"drift_detail", _drift_detail)
	_rect = ColorRect.new()
	_rect.name = "Shadow"
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.color = Color.WHITE
	_rect.material = _mat
	add_child(_rect)
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"time_of_day_changed") and not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"map_changed") and not EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.connect(_on_map_changed)
	_refresh_quality()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"time_of_day_changed") and EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"map_changed") and EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)


func _is_high_quality() -> bool:
	return GameStateStore.ref == null or GameStateStore.ref.visual_quality_high


func _on_quality_changed(_high: bool) -> void:
	_refresh_quality()


func _on_time_changed(hour: float) -> void:
	var snap_dark: bool = hour >= 19.5 or hour <= 4.5
	_evaluate_sleep_state(snap_dark)


func _on_weather_changed(_mode: StringName) -> void:
	_evaluate_sleep_state(false)


func _on_map_changed(_map_path: String, _spawn_id: StringName) -> void:
	_biome_poll_acc = 0.40
	var gs: GameStateStore = GameStateStore.ref
	var snap_indoor: bool = gs != null and (gs.is_indoor or gs.is_dark_cave)
	_evaluate_sleep_state(snap_indoor)


func _evaluate_sleep_state(snap_off_when_zero: bool) -> void:
	if not _is_high_quality():
		_refresh_quality()
		return
	var tgt: float = _target_level()
	if snap_off_when_zero and tgt <= 0.0001:
		_level = 0.0
	if _level <= 0.0001 and tgt <= 0.0001:
		_level = 0.0
		visible = false
		if _mat != null:
			_mat.set_shader_parameter(&"intensity", 0.0)
		set_process(false)
		return
	if not is_processing():
		set_process(true)


func _refresh_quality() -> void:
	if not _is_high_quality():
		visible = false
		_level = 0.0
		set_process(false)
		if _mat != null:
			_mat.set_shader_parameter(&"intensity", 0.0)
		return
	_active_biome = _detect_wild_biome()
	_sync_biome_targets(_active_biome)
	var tgt: float = _target_level()
	_level = tgt
	visible = _level > 0.001
	if _mat != null:
		_mat.set_shader_parameter(&"intensity", clampf(BASE_INTENSITY * _level * _biome_mult, 0.0, 0.44))
	if _level <= 0.0001 and tgt <= 0.0001:
		_level = 0.0
		visible = false
		set_process(false)
		return
	set_process(true)
	if visible:
		_update_rect_bounds()


func _update_rect_bounds() -> void:
	if _rect == null or not is_inside_tree():
		return
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var inv: Transform2D = vp.get_canvas_transform().affine_inverse()
	var vis: Rect2 = vp.get_visible_rect()
	var tl: Vector2 = inv * vis.position
	var br: Vector2 = inv * vis.end
	var r: Rect2 = Rect2(tl, br - tl).abs().grow(MARGIN)
	_rect.position = r.position - global_position
	_rect.size = r.size


func _process(delta: float) -> void:
	if not is_finite(delta):
		return
	if not _is_high_quality():
		_refresh_quality()
		return
	if is_inside_tree() and get_tree().paused:
		return
	var dt: float = clampf(delta, 0.0, 0.1)
	_biome_poll_acc += dt
	if _biome_poll_acc >= 0.40:
		_biome_poll_acc = 0.0
		var next_biome: StringName = _detect_wild_biome()
		if next_biome != _active_biome:
			_active_biome = next_biome
			_sync_biome_targets(_active_biome)
	_biome_mult = lerpf(_biome_mult, _target_biome_mult, clampf(dt * 1.4, 0.0, 1.0))
	_wind_cur = _wind_cur.lerp(_target_wind, clampf(dt * 1.2, 0.0, 1.0))
	_drift_main.x = fposmod(_drift_main.x + _wind_cur.x * dt, PERIOD_MAIN)
	_drift_main.y = fposmod(_drift_main.y + _wind_cur.y * dt, PERIOD_MAIN)
	_drift_detail.x = fposmod(_drift_detail.x + _wind_cur.x * DETAIL_WIND_MULT * dt, PERIOD_DETAIL)
	_drift_detail.y = fposmod(_drift_detail.y + _wind_cur.y * DETAIL_WIND_MULT * dt, PERIOD_DETAIL)
	var tgt: float = _target_level()
	_level = move_toward(_level, tgt, FADE_SPEED * dt)
	if _level <= 0.0001 and tgt <= 0.0001:
		_level = 0.0
		visible = false
		if _mat != null:
			_mat.set_shader_parameter(&"intensity", 0.0)
		set_process(false)
		return
	visible = _level > 0.001
	if not visible:
		return
	_update_rect_bounds()
	_mat.set_shader_parameter(&"drift_main", _drift_main)
	_mat.set_shader_parameter(&"drift_detail", _drift_detail)
	_mat.set_shader_parameter(&"intensity", clampf(BASE_INTENSITY * _level * _biome_mult, 0.0, 0.44))


func _detect_wild_biome() -> StringName:
	if SceneService.ref == null:
		return &""
	var bw: BenuaWorld = SceneService.ref.get_benua_world()
	if bw == null or SceneService.ref.get_current_map() != bw:
		return &""
	var pl: Node2D = SceneService.ref.get_current_player()
	if pl == null or not is_instance_valid(pl):
		return &""
	var p: Vector2 = pl.global_position
	if WorldLayout.region_at(p) != &"":
		return &""
	var land: StringName = ContinentGeography.land_biome_at(p)
	if land == &"wetland":
		return &"wetland"
	var terrain: ContinentTerrain = bw.get_continent_terrain()
	if terrain != null and terrain.is_beach_at(p):
		return &"coastal"
	return land


## 1 = penuh, 0 = mati. Bergantung pada lokasi, cuaca, dan jam.
## Saat hujan mulai turun (0..0.38), awan mendung sedikit menebal sebelum melunak menjadi mendung rata.
func _target_level() -> float:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or not gs.visual_quality_high or gs.is_indoor or gs.is_dark_cave:
		return 0.0
	var day_k: float = _daylight(gs.world_hour)
	if WeatherOverlay.ref != null:
		var snow_w: float = WeatherOverlay.ref.get_snow_intensity()
		if snow_w > 0.01:
			return day_k * maxf(0.0, 1.0 - snow_w)
		var rain_w: float = WeatherOverlay.ref.get_rain_intensity()
		if rain_w > 0.005:
			var gather_boost: float = sin(clampf(rain_w / 0.45, 0.0, 1.0) * PI) * 0.35
			var rain_mult: float = clampf(1.0 + gather_boost - rain_w * 0.72, 0.28, 1.35)
			return day_k * rain_mult
	return day_k


## Penuh 07:00–17:00, memudar ke 0 pada 05:00 dan 19:00.
static func _daylight(hour: float) -> float:
	if hour >= 7.0 and hour <= 17.0:
		return 1.0
	if hour > 5.0 and hour < 7.0:
		return (hour - 5.0) / 2.0
	if hour > 17.0 and hour < 19.0:
		return (19.0 - hour) / 2.0
	return 0.0

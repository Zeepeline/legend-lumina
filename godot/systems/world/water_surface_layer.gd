class_name WaterSurfaceLayer
extends TileMapLayer
## Lapisan permukaan air dinamis (riak, caustics, pantulan langit/awan & bintang malam).
## Menyalin ubin air dari GroundTerrain tanpa tabrakan agar tetap berada di bawah GroundEdge,
## GroundDeco, WaterShimmer, dan jembatan.

const WATER_SHADER: Shader = preload("res://systems/world/water_mirror.gdshader")

var _region_id: StringName = &"village"
var _mat: ShaderMaterial = null
var _last_atmo_signature: int = -1
var _effective_weather_mode: StringName = &"clear"
var _last_wo_mode: StringName = &""
var _effective_high: bool = true
var _last_gs_high: bool = true
var _effective_hour: float = 10.0
var _last_gs_hour: float = -1.0
var _shader_push_count: int = 0


func setup_from_terrain(terrain: TileMapLayer, region_id: StringName) -> void:
	name = "WaterSurfaceLayer"
	_region_id = region_id
	tile_set = terrain.tile_set
	collision_enabled = false
	navigation_enabled = false
	z_index = -8
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clear()

	var count: int = 0
	for cell: Vector2i in terrain.get_used_cells():
		var ac: Vector2i = terrain.get_cell_atlas_coords(cell)
		if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
			var sid: int = terrain.get_cell_source_id(cell)
			var alt: int = terrain.get_cell_alternative_tile(cell)
			set_cell(cell, sid, ac, alt)
			count += 1

	if count == 0:
		visible = false
		return

	_mat = ShaderMaterial.new()
	_mat.shader = WATER_SHADER
	material = _mat
	_last_atmo_signature = -1
	_sync_external_sources()
	_apply_atmosphere(true)


func _sync_external_sources() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_last_gs_high = gs == null or gs.visual_quality_high
	_effective_high = _last_gs_high
	if gs != null:
		_last_gs_hour = gs.world_hour
		_effective_hour = _last_gs_hour
	if WeatherOverlay.ref != null:
		_last_wo_mode = WeatherOverlay.ref.weather_mode
		_effective_weather_mode = _last_wo_mode


func _ready() -> void:
	_sync_external_sources()
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_apply_atmosphere(false)


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_time_changed(hour: float) -> void:
	_effective_hour = hour
	if GameStateStore.ref != null:
		_last_gs_hour = GameStateStore.ref.world_hour
	_apply_atmosphere(false)


func _on_weather_changed(mode: StringName) -> void:
	_effective_weather_mode = mode
	if WeatherOverlay.ref != null:
		_last_wo_mode = WeatherOverlay.ref.weather_mode
	_apply_atmosphere(true)


func _on_quality_changed(high: bool) -> void:
	_effective_high = high
	if GameStateStore.ref != null:
		_last_gs_high = GameStateStore.ref.visual_quality_high
	_apply_atmosphere(true)


func get_shader_push_count() -> int:
	return _shader_push_count


func get_atmosphere_params() -> Dictionary:
	if _mat == null:
		return {}
	return {
		"ripple_speed": float(_mat.get_shader_parameter(&"ripple_speed")),
		"caustic_strength": float(_mat.get_shader_parameter(&"caustic_strength")),
		"star_strength": float(_mat.get_shader_parameter(&"star_strength")),
		"reflection_strength": float(_mat.get_shader_parameter(&"reflection_strength")),
	}


func _compute_atmo_signature(h: float, is_rain: bool, high: bool) -> int:
	var time_slot: int = int(floor(fposmod(h, 24.0) * 12.0))
	var rain_bit: int = 1 if is_rain else 0
	var high_bit: int = 1 if high else 0
	var biome_bits: int = 3 if _region_id == &"snow" else (2 if _region_id == &"swamp" else (1 if _region_id == &"lake" else 0))
	var tint_bits: int = int(modulate.to_rgba32()) & 0xFFFF
	return (tint_bits << 15) | (biome_bits << 12) | (time_slot << 2) | (rain_bit << 1) | high_bit


func _apply_atmosphere(force: bool = false) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and gs.visual_quality_high != _last_gs_high:
		_last_gs_high = gs.visual_quality_high
		_effective_high = _last_gs_high
	if gs != null and not is_equal_approx(gs.world_hour, _last_gs_hour):
		_last_gs_hour = gs.world_hour
		_effective_hour = _last_gs_hour
	if WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode != _last_wo_mode:
		_last_wo_mode = WeatherOverlay.ref.weather_mode
		_effective_weather_mode = _last_wo_mode

	var high: bool = _effective_high
	var h: float = _effective_hour
	var is_rain: bool = _effective_weather_mode == &"rain"
	var sig: int = _compute_atmo_signature(h, is_rain, high)
	if not force and _mat != null and sig == _last_atmo_signature:
		return
	_last_atmo_signature = sig

	visible = high and _mat != null
	if not visible or _mat == null:
		return

	var is_lake: bool = _region_id == &"lake"
	var is_swamp: bool = _region_id == &"swamp"
	var is_snow: bool = _region_id == &"snow"

	var base_refl: float = 0.27 if is_lake else (0.14 if is_swamp else 0.18)
	var base_caust: float = 0.14 if is_lake else (0.05 if is_swamp else 0.11)
	var night_k: float = NightLightFx.night_factor(h)

	var sky_day: Color = Color(0.58, 0.84, 0.96)
	var cloud_day: Color = Color(0.96, 0.98, 0.94)
	if is_swamp:
		sky_day = Color(0.42, 0.60, 0.52)
		cloud_day = Color(0.76, 0.86, 0.78)
	elif is_snow:
		sky_day = Color(0.66, 0.82, 0.96)
		cloud_day = Color(0.96, 0.98, 1.0)

	var sky_col: Color = sky_day
	var cloud_col: Color = cloud_day
	if h >= 16.0 and h < 18.8:
		var gk: float = sin(((h - 16.0) / 2.8) * PI)
		sky_col = sky_day.lerp(Color(0.92, 0.68, 0.52), gk * 0.75)
		cloud_col = cloud_day.lerp(Color(1.0, 0.88, 0.66), gk * 0.80)
	if night_k > 0.01:
		sky_col = sky_col.lerp(Color(0.14, 0.22, 0.44), night_k)
		cloud_col = cloud_col.lerp(Color(0.32, 0.42, 0.66), night_k)

	var caust: float = base_caust * (1.0 - night_k * 0.85) * (0.25 if is_rain else 1.0)
	var stars: float = (0.85 if is_lake else 0.35) * night_k * (0.0 if (is_rain or is_swamp) else 1.0)
	var spd: float = 1.45 if is_rain else (0.85 if is_lake else 1.05)

	_mat.set_shader_parameter(&"sky_color", Vector3(sky_col.r, sky_col.g, sky_col.b))
	_mat.set_shader_parameter(&"cloud_color", Vector3(cloud_col.r, cloud_col.g, cloud_col.b))
	_mat.set_shader_parameter(&"reflection_strength", base_refl * (0.65 if is_rain else 1.0))
	_mat.set_shader_parameter(&"caustic_strength", caust)
	_mat.set_shader_parameter(&"star_strength", stars)
	_mat.set_shader_parameter(&"ripple_speed", spd)
	_shader_push_count += 1

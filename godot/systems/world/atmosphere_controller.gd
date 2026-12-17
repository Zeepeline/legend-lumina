class_name AtmosphereController
extends CanvasLayer
## Pengatur atmosfer cozy 1-pass (layer 4, tepat di bawah WeatherLayer & UILayer):
## Split-toning per waktu & bioma (sesuai ART_BIBLE.md) + berkas cahaya pagi/golden hour.
## Otomatis nonaktif bila kualitas visual diset ke Hemat (untuk HP Android kelas bawah).

static var ref: AtmosphereController = null

const GRADE_SHADER: Shader = preload("res://systems/world/atmosphere_grade.gdshader")
const SUNBEAM_SHADER: Shader = preload("res://systems/world/sunbeam_overlay.gdshader")
const LERP_SPEED: float = 2.6

const OPEN_SUNBEAM_REGIONS: Array[StringName] = [
	&"village", &"meadow", &"lake", &"river", &"road", &"forest",
	&"kgate", &"kpasar", &"kpermukiman", &"kakademi",
	&"desa_pertanian", &"desa_rempah", &"desa_ternak", &"desa_pesisir", &"ibu_kota",
]
## Batas atas vignette luar ruangan agar tepi layar 480×270 tetap terbaca saat malam + cuaca.
const OUTDOOR_VIG_CAP: float = 0.28

## Identitas visual 4 desa baru & Ibu Kota (dicampur di atas preset waktu; makin malam makin tipis
## supaya malam tetap terasa malam). Kunci: sh/hi = target tint + bobot, sat/con/vig = tambahan,
## lumen = pendar lumut tipis di bayangan saat senja/malam, beam = pengali & warna berkas cahaya.
const REGION_IDENTITY: Dictionary = {
	# Cahaya emas ladang hangat: highlight gandum, bayangan ungu-lembut senja ladang.
	&"desa_pertanian": {
		"sh": Vector3(0.86, 0.86, 0.95), "sh_w": 0.26,
		"hi": Vector3(1.09, 1.00, 0.83), "hi_w": 0.40,
		"hi_lift": Vector3(0.010, 0.006, 0.0),
		"sat": 0.03, "con": 0.0, "vig": -0.02,
		"vig_col": Vector3(0.14, 0.10, 0.06), "vig_col_w": 0.40,
		"lumen": Vector3(0.0, 0.0, 0.0),
		"beam_mult": 1.15,
		"beam_am": Color(1.0, 0.93, 0.70, 0.13), "beam_pm": Color(1.0, 0.78, 0.42, 0.17),
	},
	# Teduh sage-amber kebun herba berundak + pendar lumut lumen tipis sore/malam.
	&"desa_rempah": {
		"sh": Vector3(0.74, 0.90, 0.80), "sh_w": 0.32,
		"hi": Vector3(1.06, 0.99, 0.84), "hi_w": 0.28,
		"hi_lift": Vector3(0.006, 0.004, 0.0),
		"sat": 0.0, "con": 0.0, "vig": 0.02,
		"vig_col": Vector3(0.06, 0.12, 0.08), "vig_col_w": 0.50,
		"lumen": Vector3(0.0, 0.014, 0.009),
		"beam_mult": 0.68,
		"beam_am": Color(0.94, 1.0, 0.76, 0.10), "beam_pm": Color(1.0, 0.84, 0.52, 0.13),
	},
	# Padang tinggi lapang berangin sejuk: bayangan biru langit, vignette paling ringan.
	&"desa_ternak": {
		"sh": Vector3(0.80, 0.94, 1.05), "sh_w": 0.26,
		"hi": Vector3(1.03, 1.02, 0.95), "hi_w": 0.22,
		"hi_lift": Vector3(0.006, 0.008, 0.006),
		"sat": 0.02, "con": 0.01, "vig": -0.03,
		"vig_col": Vector3(0.08, 0.13, 0.16), "vig_col_w": 0.30,
		"lumen": Vector3(0.0, 0.0, 0.0),
		"beam_mult": 1.0,
		"beam_am": Color(1.0, 0.98, 0.88, 0.11), "beam_pm": Color(1.0, 0.84, 0.56, 0.14),
	},
	# Biru-garam pesisir segar: bayangan laut, highlight putih buih.
	&"desa_pesisir": {
		"sh": Vector3(0.76, 0.92, 1.07), "sh_w": 0.32,
		"hi": Vector3(1.04, 1.03, 0.97), "hi_w": 0.30,
		"hi_lift": Vector3(0.008, 0.010, 0.010),
		"sat": 0.02, "con": 0.0, "vig": -0.02,
		"vig_col": Vector3(0.05, 0.12, 0.18), "vig_col_w": 0.45,
		"lumen": Vector3(0.0, 0.0, 0.0),
		"beam_mult": 1.0,
		"beam_am": Color(0.96, 0.99, 0.92, 0.12), "beam_pm": Color(1.0, 0.80, 0.56, 0.15),
	},
	# Gading-emas megah berwibawa: highlight batu gading, bayangan netral sejuk, kontras sedikit tegas.
	&"ibu_kota": {
		"sh": Vector3(0.84, 0.88, 0.99), "sh_w": 0.22,
		"hi": Vector3(1.07, 1.02, 0.88), "hi_w": 0.36,
		"hi_lift": Vector3(0.012, 0.008, 0.002),
		"sat": 0.01, "con": 0.02, "vig": 0.0,
		"vig_col": Vector3(0.12, 0.09, 0.06), "vig_col_w": 0.40,
		"lumen": Vector3(0.0, 0.0, 0.0),
		"beam_mult": 1.05,
		"beam_am": Color(1.0, 0.95, 0.80, 0.12), "beam_pm": Color(1.0, 0.84, 0.52, 0.16),
	},
}

## Identitas atmosfer untuk 8 bioma darat alami + pesisir saat menjelajah alam terbuka Benua Lumina.
const BIOME_IDENTITY: Dictionary = {
	&"flower_meadow": {
		"sh": Vector3(0.82, 0.96, 0.96), "sh_w": 0.24,
		"hi": Vector3(1.07, 1.03, 0.91), "hi_w": 0.34,
		"hi_lift": Vector3(0.010, 0.008, 0.003),
		"sat": 0.04, "con": 0.0, "vig": -0.02,
		"vig_col": Vector3(0.09, 0.14, 0.10), "vig_col_w": 0.32,
		"lumen": Vector3(0.0, 0.0, 0.0),
		"beam_mult": 1.15,
		"beam_am": Color(1.0, 0.97, 0.82, 0.13), "beam_pm": Color(1.0, 0.86, 0.58, 0.16),
	},
	&"autumn_woods": {
		"sh": Vector3(0.84, 0.78, 0.92), "sh_w": 0.30,
		"hi": Vector3(1.11, 0.97, 0.80), "hi_w": 0.42,
		"hi_lift": Vector3(0.014, 0.007, 0.0),
		"sat": 0.05, "con": 0.02, "vig": 0.02,
		"vig_col": Vector3(0.16, 0.09, 0.05), "vig_col_w": 0.46,
		"lumen": Vector3(0.0, 0.0, 0.0),
		"beam_mult": 1.18,
		"beam_am": Color(1.0, 0.90, 0.64, 0.14), "beam_pm": Color(1.0, 0.72, 0.36, 0.18),
	},
	&"pine_highlands": {
		"sh": Vector3(0.75, 0.92, 1.07), "sh_w": 0.32,
		"hi": Vector3(1.02, 1.03, 0.99), "hi_w": 0.28,
		"hi_lift": Vector3(0.006, 0.009, 0.010),
		"sat": 0.01, "con": 0.02, "vig": -0.01,
		"vig_col": Vector3(0.06, 0.11, 0.15), "vig_col_w": 0.40,
		"lumen": Vector3(0.0, 0.0, 0.0),
		"beam_mult": 0.95,
		"beam_am": Color(0.95, 0.99, 0.94, 0.12), "beam_pm": Color(1.0, 0.86, 0.62, 0.14),
	},
	&"golden_steppe": {
		"sh": Vector3(0.84, 0.90, 1.02), "sh_w": 0.26,
		"hi": Vector3(1.10, 1.01, 0.83), "hi_w": 0.40,
		"hi_lift": Vector3(0.012, 0.008, 0.0),
		"sat": 0.03, "con": 0.01, "vig": -0.03,
		"vig_col": Vector3(0.14, 0.11, 0.06), "vig_col_w": 0.34,
		"lumen": Vector3(0.0, 0.0, 0.0),
		"beam_mult": 1.12,
		"beam_am": Color(1.0, 0.95, 0.74, 0.13), "beam_pm": Color(1.0, 0.80, 0.44, 0.17),
	},
	&"woodland": {
		"sh": Vector3(0.70, 0.92, 0.86), "sh_w": 0.36,
		"hi": Vector3(1.02, 1.00, 0.88), "hi_w": 0.24,
		"hi_lift": Vector3(0.004, 0.006, 0.0),
		"sat": 0.01, "con": 0.01, "vig": 0.06,
		"vig_col": Vector3(0.05, 0.11, 0.07), "vig_col_w": 0.50,
		"lumen": Vector3(0.0, 0.0, 0.0),
		"beam_mult": 0.72,
		"beam_am": Color(0.94, 1.0, 0.78, 0.11), "beam_pm": Color(1.0, 0.86, 0.54, 0.14),
	},
	&"river_valley": {
		"sh": Vector3(0.75, 0.94, 1.01), "sh_w": 0.28,
		"hi": Vector3(1.03, 1.02, 0.92), "hi_w": 0.26,
		"hi_lift": Vector3(0.006, 0.010, 0.006),
		"sat": 0.03, "con": 0.0, "vig": -0.01,
		"vig_col": Vector3(0.06, 0.13, 0.13), "vig_col_w": 0.36,
		"lumen": Vector3(0.0, 0.0, 0.0),
		"beam_mult": 1.05,
		"beam_am": Color(0.96, 1.0, 0.88, 0.12), "beam_pm": Color(1.0, 0.84, 0.56, 0.15),
	},
	&"wetland": {
		"sh": Vector3(0.74, 0.89, 0.80), "sh_w": 0.38,
		"hi": Vector3(0.98, 1.00, 0.90), "hi_w": 0.22,
		"hi_lift": Vector3(0.002, 0.005, 0.002),
		"sat": -0.05, "con": 0.0, "vig": 0.07,
		"vig_col": Vector3(0.06, 0.10, 0.08), "vig_col_w": 0.52,
		"lumen": Vector3(0.0, 0.0, 0.0),
		"beam_mult": 0.45,
		"beam_am": Color(0.90, 0.96, 0.84, 0.08), "beam_pm": Color(0.96, 0.84, 0.62, 0.10),
	},
	&"coastal": {
		"sh": Vector3(0.76, 0.92, 1.07), "sh_w": 0.32,
		"hi": Vector3(1.04, 1.03, 0.98), "hi_w": 0.30,
		"hi_lift": Vector3(0.008, 0.010, 0.010),
		"sat": 0.02, "con": 0.0, "vig": -0.02,
		"vig_col": Vector3(0.05, 0.12, 0.18), "vig_col_w": 0.44,
		"lumen": Vector3(0.0, 0.0, 0.0),
		"beam_mult": 1.05,
		"beam_am": Color(0.96, 0.99, 0.94, 0.12), "beam_pm": Color(1.0, 0.82, 0.58, 0.15),
	},
}

var _sunbeam_rect: ColorRect = null
var _sunbeam_mat: ShaderMaterial = null
var _grade_rect: ColorRect = null
var _grade_mat: ShaderMaterial = null

var _cur_sh_tint: Vector3 = Vector3(0.82, 0.94, 1.0)
var _cur_sh_lift: Vector3 = Vector3(0.014, 0.032, 0.044)
var _cur_hi_tint: Vector3 = Vector3(1.04, 1.01, 0.92)
var _cur_hi_lift: Vector3 = Vector3(0.014, 0.010, 0.0)
var _cur_split: float = 0.50
var _cur_sat: float = 1.07
var _cur_con: float = 1.02
var _cur_vig: float = 0.09
var _cur_vig_col: Vector3 = Vector3(0.08, 0.14, 0.16)
var _cur_beam_alpha: float = 0.0
var _cur_beam_col: Color = Color(1.0, 0.96, 0.80, 0.11)
var _target: Dictionary = {}
var _dirty: bool = true
var _settled: bool = false
var _last_rain_w: float = -1.0
var _last_snow_w: float = -1.0
var _weather_poll_accum: float = 0.0
var _biome_poll_accum: float = 0.0
var _last_wild_biome: StringName = &""
var _bound_viewport: Viewport = null
var _last_viewport_size: Vector2 = Vector2(480.0, 270.0)


func _enter_tree() -> void:
	ref = self


func _exit_tree() -> void:
	if _bound_viewport != null and is_instance_valid(_bound_viewport):
		if _bound_viewport.size_changed.is_connected(_on_viewport_size_changed):
			_bound_viewport.size_changed.disconnect(_on_viewport_size_changed)
	_bound_viewport = null
	if EventsBus.ref != null:
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.disconnect(_on_enemy_defeated)
		if EventsBus.ref.has_signal(&"quest_updated") and EventsBus.ref.quest_updated.is_connected(_on_story_progress):
			EventsBus.ref.quest_updated.disconnect(_on_story_progress)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
	if ref == self:
		ref = null


func _ready() -> void:
	layer = 4
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_nodes()
	_bound_viewport = get_viewport()
	if _bound_viewport != null and not _bound_viewport.size_changed.is_connected(_on_viewport_size_changed):
		_bound_viewport.size_changed.connect(_on_viewport_size_changed)
	_sync_viewport_metrics()
	if EventsBus.ref != null:
		EventsBus.ref.map_changed.connect(_on_map_changed)
		EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)
		if EventsBus.ref.has_signal(&"quest_updated"):
			EventsBus.ref.quest_updated.connect(_on_story_progress)
		if EventsBus.ref.has_signal(&"weather_changed"):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed"):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_apply_instant()


func _on_viewport_size_changed() -> void:
	_sync_viewport_metrics()


func _sync_viewport_metrics() -> void:
	var vp_size: Vector2 = Vector2(480.0, 270.0)
	var vp: Viewport = _bound_viewport if (_bound_viewport != null and is_instance_valid(_bound_viewport)) else (get_viewport() if is_inside_tree() else null)
	if vp != null:
		var vrect: Rect2 = vp.get_visible_rect()
		if vrect.size.x > 1.0 and vrect.size.y > 1.0:
			vp_size = vrect.size
	var safe_size: Vector2 = Vector2(maxf(vp_size.x, 1.0), maxf(vp_size.y, 1.0))
	_last_viewport_size = safe_size
	if _grade_mat != null:
		_grade_mat.set_shader_parameter(&"viewport_size", safe_size)
	if _sunbeam_mat != null:
		_sunbeam_mat.set_shader_parameter(&"viewport_size", safe_size)


func _build_nodes() -> void:
	_sunbeam_mat = ShaderMaterial.new()
	_sunbeam_mat.shader = SUNBEAM_SHADER
	_sunbeam_rect = ColorRect.new()
	_sunbeam_rect.name = "SunbeamOverlay"
	_sunbeam_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sunbeam_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sunbeam_rect.material = _sunbeam_mat
	add_child(_sunbeam_rect)

	_grade_mat = ShaderMaterial.new()
	_grade_mat.shader = GRADE_SHADER
	_grade_rect = ColorRect.new()
	_grade_rect.name = "AtmosphereGrade"
	_grade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_grade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grade_rect.material = _grade_mat
	add_child(_grade_rect)


func _on_map_changed(_path: String, _spawn: StringName) -> void:
	_apply_instant()


func _on_time_changed(_hour: float) -> void:
	_dirty = true
	_settled = false
	_refresh_visibility()


func _on_weather_changed(_mode: StringName) -> void:
	_dirty = true
	_settled = false
	_refresh_visibility()


func _on_quality_changed(_high: bool) -> void:
	_dirty = true
	_settled = false
	_refresh_visibility()


func _on_enemy_defeated(_enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	_dirty = true
	_settled = false
	_refresh_visibility()


## Prasasti Gua Batu / bendera cerita lain berubah tanpa musuh tumbang -> hitung ulang suasana.
func _on_story_progress() -> void:
	_dirty = true
	_settled = false


func get_target_snapshot() -> Dictionary:
	if _dirty or _target.is_empty():
		_target = _compute_target()
		_dirty = false
	return _target.duplicate()


func _active_wild_biome() -> StringName:
	if GameStateStore.ref != null and (GameStateStore.ref.is_indoor or GameStateStore.ref.is_dark_cave):
		return &""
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


func _active_region_id(gs: GameStateStore) -> StringName:
	if SceneService.ref != null and SceneService.ref.get_benua_world() != null:
		var pl: Node2D = SceneService.ref.get_current_player()
		if pl != null and is_instance_valid(pl):
			var at_rid: StringName = WorldLayout.region_at(pl.global_position)
			if at_rid != &"":
				return at_rid
	return WorldLayout.id_from_path(gs.current_map) if gs != null else &"village"


func _is_high_quality() -> bool:
	if GameStateStore.ref == null:
		return true
	return GameStateStore.ref.visual_quality_high


func _refresh_visibility() -> void:
	var high: bool = _is_high_quality()
	set_process(high)
	if _grade_rect != null:
		_grade_rect.visible = high
	if _sunbeam_rect != null:
		_sunbeam_rect.visible = high and _cur_beam_alpha > 0.005


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if not _is_high_quality():
		if _grade_rect != null and _grade_rect.visible:
			_refresh_visibility()
		return
	_weather_poll_accum += delta
	if _weather_poll_accum >= 0.12:
		_weather_poll_accum = 0.0
		var rw: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
		var sw: float = WeatherOverlay.ref.get_snow_intensity() if WeatherOverlay.ref != null else 0.0
		if absf(rw - _last_rain_w) > 0.005 or absf(sw - _last_snow_w) > 0.005:
			_last_rain_w = rw
			_last_snow_w = sw
			_dirty = true
			_settled = false
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or (not gs.is_indoor and not gs.is_dark_cave):
		_biome_poll_accum += delta
		if _biome_poll_accum >= 0.35:
			_biome_poll_accum = 0.0
			var wb: StringName = _active_wild_biome()
			if wb != _last_wild_biome:
				_last_wild_biome = wb
				_dirty = true
				_settled = false
	if _settled and not _dirty:
		return
	if _dirty or _target.is_empty():
		_target = _compute_target()
		_dirty = false
	var w: float = clampf(delta * LERP_SPEED, 0.0, 1.0)
	var t_sh_tint: Vector3 = _target["sh_tint"] as Vector3
	var t_sh_lift: Vector3 = _target["sh_lift"] as Vector3
	var t_hi_tint: Vector3 = _target["hi_tint"] as Vector3
	var t_hi_lift: Vector3 = _target["hi_lift"] as Vector3
	var t_split: float = float(_target["split"])
	var t_sat: float = float(_target["sat"])
	var t_con: float = float(_target["con"])
	var t_vig: float = float(_target["vig"])
	var t_vig_col: Vector3 = _target["vig_col"] as Vector3
	var t_beam_a: float = float(_target["beam_a"])
	var t_beam_col: Color = _target["beam_col"] as Color
	_cur_sh_tint = _cur_sh_tint.lerp(t_sh_tint, w)
	_cur_sh_lift = _cur_sh_lift.lerp(t_sh_lift, w)
	_cur_hi_tint = _cur_hi_tint.lerp(t_hi_tint, w)
	_cur_hi_lift = _cur_hi_lift.lerp(t_hi_lift, w)
	_cur_split = lerpf(_cur_split, t_split, w)
	_cur_sat = lerpf(_cur_sat, t_sat, w)
	_cur_con = lerpf(_cur_con, t_con, w)
	_cur_vig = lerpf(_cur_vig, t_vig, w)
	_cur_vig_col = _cur_vig_col.lerp(t_vig_col, w)
	_cur_beam_alpha = lerpf(_cur_beam_alpha, t_beam_a, w)
	_cur_beam_col = _cur_beam_col.lerp(t_beam_col, w)
	if (
		_cur_sh_tint.distance_squared_to(t_sh_tint) < 0.000004
		and _cur_hi_tint.distance_squared_to(t_hi_tint) < 0.000004
		and absf(_cur_vig - t_vig) < 0.001
		and absf(_cur_beam_alpha - t_beam_a) < 0.001
		and absf(_cur_sat - t_sat) < 0.001
	):
		_cur_sh_tint = t_sh_tint
		_cur_sh_lift = t_sh_lift
		_cur_hi_tint = t_hi_tint
		_cur_hi_lift = t_hi_lift
		_cur_split = t_split
		_cur_sat = t_sat
		_cur_con = t_con
		_cur_vig = t_vig
		_cur_vig_col = t_vig_col
		_cur_beam_alpha = t_beam_a
		_cur_beam_col = t_beam_col
		_settled = true
	_push_uniforms()


func _apply_instant() -> void:
	_target = _compute_target()
	_dirty = false
	_settled = true
	_biome_poll_accum = 0.0
	_last_wild_biome = _active_wild_biome()
	_last_rain_w = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
	_last_snow_w = WeatherOverlay.ref.get_snow_intensity() if WeatherOverlay.ref != null else 0.0
	_cur_sh_tint = _target["sh_tint"] as Vector3
	_cur_sh_lift = _target["sh_lift"] as Vector3
	_cur_hi_tint = _target["hi_tint"] as Vector3
	_cur_hi_lift = _target["hi_lift"] as Vector3
	_cur_split = float(_target["split"])
	_cur_sat = float(_target["sat"])
	_cur_con = float(_target["con"])
	_cur_vig = float(_target["vig"])
	_cur_vig_col = _target["vig_col"] as Vector3
	_cur_beam_alpha = float(_target["beam_a"])
	_cur_beam_col = _target["beam_col"] as Color
	_push_uniforms()


func _push_uniforms() -> void:
	_refresh_visibility()
	if _grade_mat != null:
		_grade_mat.set_shader_parameter(&"shadow_tint", _cur_sh_tint)
		_grade_mat.set_shader_parameter(&"shadow_lift", _cur_sh_lift)
		_grade_mat.set_shader_parameter(&"highlight_tint", _cur_hi_tint)
		_grade_mat.set_shader_parameter(&"highlight_lift", _cur_hi_lift)
		_grade_mat.set_shader_parameter(&"split_strength", _cur_split)
		_grade_mat.set_shader_parameter(&"saturation", _cur_sat)
		_grade_mat.set_shader_parameter(&"contrast", _cur_con)
		_grade_mat.set_shader_parameter(&"vignette_strength", _cur_vig)
		_grade_mat.set_shader_parameter(&"vignette_color", _cur_vig_col)
	if _sunbeam_mat != null:
		_sunbeam_mat.set_shader_parameter(&"ray_color", _cur_beam_col)
		_sunbeam_mat.set_shader_parameter(&"intensity", _cur_beam_alpha)


func _preset_day() -> Dictionary:
	return {
		"sh_tint": Vector3(0.82, 0.94, 1.0),
		"sh_lift": Vector3(0.014, 0.032, 0.044),
		"hi_tint": Vector3(1.04, 1.01, 0.92),
		"hi_lift": Vector3(0.014, 0.010, 0.0),
		"split": 0.52,
		"sat": 1.07,
		"con": 1.02,
		"vig": 0.09,
		"vig_col": Vector3(0.08, 0.14, 0.16),
	}


func _preset_golden() -> Dictionary:
	return {
		"sh_tint": Vector3(0.76, 0.70, 0.96),
		"sh_lift": Vector3(0.036, 0.020, 0.056),
		"hi_tint": Vector3(1.08, 0.96, 0.82),
		"hi_lift": Vector3(0.022, 0.010, 0.0),
		"split": 0.64,
		"sat": 1.09,
		"con": 1.04,
		"vig": 0.18,
		"vig_col": Vector3(0.14, 0.07, 0.14),
	}


func _preset_night() -> Dictionary:
	return {
		"sh_tint": Vector3(0.64, 0.74, 1.05),
		"sh_lift": Vector3(0.024, 0.038, 0.095),
		"hi_tint": Vector3(1.20, 1.03, 0.74),
		"hi_lift": Vector3(0.040, 0.024, 0.0),
		"split": 0.76,
		"sat": 1.12,
		"con": 1.06,
		"vig": 0.25,
		"vig_col": Vector3(0.04, 0.06, 0.15),
	}


func _preset_dawn() -> Dictionary:
	return {
		"sh_tint": Vector3(0.78, 0.82, 1.02),
		"sh_lift": Vector3(0.030, 0.026, 0.052),
		"hi_tint": Vector3(1.07, 0.98, 0.88),
		"hi_lift": Vector3(0.020, 0.012, 0.004),
		"split": 0.58,
		"sat": 1.06,
		"con": 1.02,
		"vig": 0.14,
		"vig_col": Vector3(0.10, 0.09, 0.16),
	}


func _lerp_preset(a: Dictionary, b: Dictionary, t: float) -> Dictionary:
	var k: float = clampf(t, 0.0, 1.0)
	return {
		"sh_tint": (a["sh_tint"] as Vector3).lerp(b["sh_tint"] as Vector3, k),
		"sh_lift": (a["sh_lift"] as Vector3).lerp(b["sh_lift"] as Vector3, k),
		"hi_tint": (a["hi_tint"] as Vector3).lerp(b["hi_tint"] as Vector3, k),
		"hi_lift": (a["hi_lift"] as Vector3).lerp(b["hi_lift"] as Vector3, k),
		"split": lerpf(float(a["split"]), float(b["split"]), k),
		"sat": lerpf(float(a["sat"]), float(b["sat"]), k),
		"con": lerpf(float(a["con"]), float(b["con"]), k),
		"vig": lerpf(float(a["vig"]), float(b["vig"]), k),
		"vig_col": (a["vig_col"] as Vector3).lerp(b["vig_col"] as Vector3, k),
	}


func _compute_target() -> Dictionary:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		var fallback: Dictionary = _preset_day()
		fallback["beam_a"] = 0.0
		fallback["beam_col"] = Color(1.0, 0.96, 0.80, 0.11)
		return fallback

	if gs.is_indoor:
		return {
			"sh_tint": Vector3(0.86, 0.78, 0.80),
			"sh_lift": Vector3(0.022, 0.015, 0.016),
			"hi_tint": Vector3(1.05, 0.99, 0.88),
			"hi_lift": Vector3(0.014, 0.008, 0.0),
			"split": 0.55,
			"sat": 1.08,
			"con": 1.04,
			"vig": 0.25,
			"vig_col": Vector3(0.08, 0.04, 0.04),
			"beam_a": 0.0,
			"beam_col": Color(1.0, 0.94, 0.74, 0.10),
		}

	if gs.is_dark_cave:
		var cave_res: Dictionary = {
			"sh_tint": Vector3(0.68, 0.72, 1.08),
			"sh_lift": Vector3(0.020, 0.022, 0.068),
			"hi_tint": Vector3(0.92, 1.08, 1.12),
			"hi_lift": Vector3(0.015, 0.025, 0.032),
			"split": 0.72,
			"sat": 1.10,
			"con": 1.05,
			"vig": 0.34,
			"vig_col": Vector3(0.03, 0.03, 0.09),
			"beam_a": 0.0,
			"beam_col": Color(0.65, 0.92, 1.0, 0.08),
		}
		# Gua Batu: Golem Kuno ditundukkan -> urat kristal tenang; prasasti terbaca -> biru-jernih hangat.
		if WorldLayout.id_from_path(gs.current_map) == &"cave" and bool(gs.flags.get("boss_golemk", false)):
			var settle_w: float = 1.0 if bool(gs.flags.get("ch2_cave_stele_read", false)) else 0.55
			cave_res["hi_tint"] = (cave_res["hi_tint"] as Vector3).lerp(Vector3(1.0, 1.06, 1.08), settle_w * 0.6)
			cave_res["hi_lift"] = (cave_res["hi_lift"] as Vector3).lerp(Vector3(0.022, 0.024, 0.026), settle_w)
			cave_res["vig"] = lerpf(0.34, 0.29, settle_w)
			cave_res["vig_col"] = (cave_res["vig_col"] as Vector3).lerp(Vector3(0.04, 0.05, 0.09), settle_w)
		return cave_res

	var h: float = gs.world_hour
	var res: Dictionary
	if h >= 7.0 and h < 16.0:
		res = _preset_day()
	elif h >= 16.0 and h < 18.0:
		res = _lerp_preset(_preset_day(), _preset_golden(), (h - 16.0) / 2.0)
	elif h >= 18.0 and h < 19.6:
		res = _lerp_preset(_preset_golden(), _preset_night(), (h - 18.0) / 1.6)
	elif h >= 19.6 or h < 5.0:
		res = _preset_night()
	elif h >= 5.0 and h < 6.0:
		res = _lerp_preset(_preset_night(), _preset_dawn(), h - 5.0)
	else:
		res = _lerp_preset(_preset_dawn(), _preset_day(), h - 6.0)

	var wild_biome: StringName = _active_wild_biome()
	var rid: StringName = _active_region_id(gs)
	var captain_cleared: bool = bool(gs.flags.get("boss_slaver_captain", false))
	var deepwood_cleared: bool = captain_cleared and bool(gs.flags.get("boss_squeen", false))
	var swamp_cleared: bool = bool(gs.flags.get("boss_witch", false))
	var snow_calmed: bool = bool(gs.flags.get("boss_kryos", false))
	if wild_biome != &"":
		if BIOME_IDENTITY.has(wild_biome):
			_apply_region_identity(res, BIOME_IDENTITY[wild_biome] as Dictionary, h)
	elif rid == &"deepwood":
		if deepwood_cleared:
			res["sh_tint"] = (res["sh_tint"] as Vector3).lerp(Vector3(0.76, 0.95, 0.88), 0.22)
			res["vig"] = maxf(float(res["vig"]), 0.13)
		elif captain_cleared:
			# Markas Kapten Bandit bersih: rimba sedikit lega & hangat tipis meski sarang laba-laba masih ada.
			res["sh_tint"] = (res["sh_tint"] as Vector3).lerp(Vector3(0.70, 0.93, 0.88), 0.34)
			res["hi_tint"] = (res["hi_tint"] as Vector3).lerp(Vector3(1.06, 1.01, 0.88), 0.16)
			res["vig"] = maxf(float(res["vig"]), 0.17)
		else:
			res["sh_tint"] = (res["sh_tint"] as Vector3).lerp(Vector3(0.66, 0.92, 0.88), 0.45)
			res["vig"] = maxf(float(res["vig"]), 0.22)
	elif rid == &"swamp":
		if swamp_cleared:
			res["sh_tint"] = (res["sh_tint"] as Vector3).lerp(Vector3(0.80, 0.94, 0.86), 0.18)
			res["vig"] = maxf(float(res["vig"]), 0.11)
			res["sat"] = maxf(float(res["sat"]), 1.06)
		else:
			res["sh_tint"] = (res["sh_tint"] as Vector3).lerp(Vector3(0.72, 0.88, 0.78), 0.45)
			res["vig"] = maxf(float(res["vig"]), 0.20)
	elif rid == &"snow":
		if snow_calmed:
			res["sh_tint"] = (res["sh_tint"] as Vector3).lerp(Vector3(0.82, 0.93, 1.04), 0.24)
			res["hi_tint"] = (res["hi_tint"] as Vector3).lerp(Vector3(1.04, 1.02, 0.98), 0.30)
			res["vig"] = minf(float(res["vig"]), 0.12)
		else:
			res["sh_tint"] = (res["sh_tint"] as Vector3).lerp(Vector3(0.76, 0.90, 1.08), 0.48)
			res["hi_tint"] = (res["hi_tint"] as Vector3).lerp(Vector3(1.02, 1.03, 1.06), 0.45)
	elif rid == &"kbawah":
		res["vig"] = maxf(float(res["vig"]), 0.22)
	elif REGION_IDENTITY.has(rid):
		_apply_region_identity(res, REGION_IDENTITY[rid] as Dictionary, h)

	var rain_w: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
	var snow_w: float = WeatherOverlay.ref.get_snow_intensity() if WeatherOverlay.ref != null else 0.0
	if rain_w > 0.005:
		# Hujan bertahap: desaturasi lembut, bayangan biru sejuk, vignette nyaman
		res["sat"] = lerpf(float(res["sat"]), 0.88, rain_w * 0.70)
		res["sh_tint"] = (res["sh_tint"] as Vector3).lerp(Vector3(0.70, 0.84, 1.02), rain_w * 0.42)
		res["hi_tint"] = (res["hi_tint"] as Vector3).lerp(Vector3(0.90, 0.96, 1.05), rain_w * 0.46)
		res["vig"] = maxf(float(res["vig"]), lerpf(float(res["vig"]), float(res["vig"]) + 0.06, rain_w))
	elif snow_w > 0.005:
		var dull_w: float = (0.15 if (rid == &"snow" and snow_calmed) else 0.35) * snow_w
		res["sat"] = lerpf(float(res["sat"]), 0.96, dull_w)
		res["hi_tint"] = (res["hi_tint"] as Vector3).lerp(Vector3(0.94, 0.98, 1.04), (0.20 if (rid == &"snow" and snow_calmed) else 0.40) * snow_w)
	else:
		# Embun pagi alami 05:30–08:30: semburat sejuk segar ringan di lembah sungai, rawa, & dataran pinus
		var dew_ctx: StringName = wild_biome if wild_biome != &"" else rid
		var dew_w: float = WorldMicroclimate.effective_morning_dew(h, dew_ctx, rain_w)
		if dew_w > 0.02:
			res["sh_lift"] = (res["sh_lift"] as Vector3) + Vector3(0.008, 0.014, 0.018) * dew_w
			res["hi_tint"] = (res["hi_tint"] as Vector3).lerp(Vector3(0.95, 0.99, 1.03), dew_w * 0.24)

	var clear_k: float = clampf(1.0 - maxf(rain_w, snow_w), 0.0, 1.0)
	var beam_a: float = 0.0
	var beam_col: Color = Color(1.0, 0.96, 0.80, 0.11)
	var allow_sunbeam: bool = (
		(clear_k > 0.01 and wild_biome != &"")
		or (clear_k > 0.01 and OPEN_SUNBEAM_REGIONS.has(rid))
		or (clear_k > 0.01 and rid == &"deepwood" and deepwood_cleared)
		or (clear_k > 0.01 and rid == &"swamp" and swamp_cleared)
		or (rid == &"snow" and snow_calmed)
	)
	if allow_sunbeam:
		var beam_weather_mult: float = 1.0 if (rid == &"snow" and snow_calmed) else clear_k
		if h >= 6.5 and h < 10.5:
			beam_a = sin(((h - 6.5) / 4.0) * PI) * beam_weather_mult
			beam_col = Color(1.0, 0.96, 0.80, 0.11)
		elif h >= 15.8 and h < 18.8:
			beam_a = sin(((h - 15.8) / 3.0) * PI) * beam_weather_mult
			beam_col = Color(1.0, 0.82, 0.50, 0.15)
		if wild_biome != &"" and BIOME_IDENTITY.has(wild_biome) and beam_a > 0.0:
			var b_ident: Dictionary = BIOME_IDENTITY[wild_biome] as Dictionary
			beam_a = clampf(beam_a * float(b_ident["beam_mult"]), 0.0, 1.0)
			beam_col = (b_ident["beam_am"] as Color) if h < 12.0 else (b_ident["beam_pm"] as Color)
		elif wild_biome == &"" and REGION_IDENTITY.has(rid) and beam_a > 0.0:
			var ident: Dictionary = REGION_IDENTITY[rid] as Dictionary
			beam_a = clampf(beam_a * float(ident["beam_mult"]), 0.0, 1.0)
			beam_col = (ident["beam_am"] as Color) if h < 12.0 else (ident["beam_pm"] as Color)
	res["beam_a"] = beam_a
	res["beam_col"] = beam_col
	# Jaga keterbacaan gameplay: vignette luar ruangan tidak pernah menelan tepi layar.
	res["vig"] = clampf(float(res["vig"]), 0.04, OUTDOOR_VIG_CAP)
	return res


## Campur identitas visual wilayah ke preset waktu. Bobot menipis saat malam (night_factor)
## agar suasana malam tetap gelap-biru & lentera tetap menonjol.
func _apply_region_identity(res: Dictionary, ident: Dictionary, h: float) -> void:
	var nk: float = NightLightFx.night_factor(h)
	var w: float = 1.0 - nk * 0.55
	res["sh_tint"] = (res["sh_tint"] as Vector3).lerp(ident["sh"] as Vector3, float(ident["sh_w"]) * w)
	res["hi_tint"] = (res["hi_tint"] as Vector3).lerp(ident["hi"] as Vector3, float(ident["hi_w"]) * w)
	res["hi_lift"] = (res["hi_lift"] as Vector3) + (ident["hi_lift"] as Vector3) * w
	res["sat"] = float(res["sat"]) + float(ident["sat"]) * w
	res["con"] = float(res["con"]) + float(ident["con"]) * w
	res["vig"] = float(res["vig"]) + float(ident["vig"])
	res["vig_col"] = (res["vig_col"] as Vector3).lerp(ident["vig_col"] as Vector3, float(ident["vig_col_w"]) * w)
	# Pendar lumut lumen (Desa Rempah): angkat bayangan hijau-teal tipis mulai sore hingga malam.
	var lumen: Vector3 = ident["lumen"] as Vector3
	if lumen.length_squared() > 0.0:
		var dusk_k: float = clampf((h - 15.5) / 2.5, 0.0, 1.0) if h >= 12.0 else nk
		res["sh_lift"] = (res["sh_lift"] as Vector3) + lumen * maxf(dusk_k, nk)

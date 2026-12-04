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
]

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


func _enter_tree() -> void:
	ref = self


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.disconnect(_on_enemy_defeated)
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
	if EventsBus.ref != null:
		EventsBus.ref.map_changed.connect(_on_map_changed)
		EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)
		if EventsBus.ref.has_signal(&"weather_changed"):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed"):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_apply_instant()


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


func get_target_snapshot() -> Dictionary:
	if _dirty or _target.is_empty():
		_target = _compute_target()
		_dirty = false
	return _target.duplicate()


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
	if _grade_rect != null:
		_grade_rect.visible = high
	if _sunbeam_rect != null:
		_sunbeam_rect.visible = high and _cur_beam_alpha > 0.005


func _process(delta: float) -> void:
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
		return {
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

	var rid: StringName = _active_region_id(gs)
	var deepwood_cleared: bool = bool(gs.flags.get("boss_slaver_captain", false)) and bool(gs.flags.get("boss_squeen", false))
	var swamp_cleared: bool = bool(gs.flags.get("boss_witch", false))
	var snow_calmed: bool = bool(gs.flags.get("boss_kryos", false))
	if rid == &"deepwood":
		if deepwood_cleared:
			res["sh_tint"] = (res["sh_tint"] as Vector3).lerp(Vector3(0.76, 0.95, 0.88), 0.22)
			res["vig"] = maxf(float(res["vig"]), 0.13)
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

	var clear_k: float = clampf(1.0 - maxf(rain_w, snow_w), 0.0, 1.0)
	var beam_a: float = 0.0
	var beam_col: Color = Color(1.0, 0.96, 0.80, 0.11)
	var allow_sunbeam: bool = (
		(clear_k > 0.01 and OPEN_SUNBEAM_REGIONS.has(rid))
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
	res["beam_a"] = beam_a
	res["beam_col"] = beam_col
	return res

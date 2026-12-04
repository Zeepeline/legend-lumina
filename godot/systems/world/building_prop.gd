@tool
class_name BuildingProp
extends StaticBody2D

const PEEK_SHADER: Shader = preload("res://systems/world/peek_through.gdshader")
const CURTAIN_SHADER: Shader = preload("res://systems/world/curtain_sway.gdshader")
static var _curtain_mat_pool: Array[ShaderMaterial] = []

@onready var sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D
@onready var fade_area: Area2D = get_node_or_null("FadeArea") as Area2D

var _fade_tween: Tween = null
var _peek_mat: ShaderMaterial = null
var _peek_val: float = 0.0
var _window_glow: Sprite2D = null
var _porch_light: Sprite2D = null
var _curtain_overlay: Sprite2D = null
var _interior_audio: AudioStreamPlayer2D = null
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _on_screen: bool = true
var _want_porch_on: bool = false
var _light_tween: Tween = null
var _light_seed: String = ""
var _light_profile: String = "home"
var _light_tint: Color = Color(1.0, 0.86, 0.48, 1.0)


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if fade_area != null:
		fade_area.body_entered.connect(_on_fade_entered)
		fade_area.body_exited.connect(_on_fade_exited)
	_setup_night_lights()
	_setup_animated_rig()
	if not (self is SproutTree):
		NightLightFx.ensure_occluders_for_body(self)
	if _has_night_fx():
		_setup_visibility_culling()
		if EventsBus.ref != null:
			if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
				EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
			if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
				EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if GameStateStore.ref != null:
			_apply_night_immediate(GameStateStore.ref.world_hour)


func _exit_tree() -> void:
	if Engine.is_editor_hint():
		return
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
	if _light_tween != null and _light_tween.is_valid():
		_light_tween.kill()
	_light_tween = null
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null
	if _interior_audio != null and is_instance_valid(_interior_audio) and _interior_audio.playing:
		_interior_audio.stop()


func _has_night_fx() -> bool:
	return _window_glow != null or _porch_light != null or _curtain_overlay != null or _interior_audio != null


static func _get_pooled_curtain_mat(phase: float) -> ShaderMaterial:
	if _curtain_mat_pool.is_empty():
		for bi: int in 6:
			var m: ShaderMaterial = ShaderMaterial.new()
			m.shader = CURTAIN_SHADER
			m.set_shader_parameter("phase", TAU * float(bi) / 6.0)
			_curtain_mat_pool.append(m)
	var idx: int = posmod(int(roundf((phase / TAU) * 6.0)), 6)
	return _curtain_mat_pool[idx]


func _setup_visibility_culling() -> void:
	if _vis_notifier != null:
		return
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "NightFxVisibility"
	_vis_notifier.rect = Rect2(-160.0, -180.0, 320.0, 260.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	_on_screen = _vis_notifier.is_on_screen()
	_sync_screen_fx()


func _on_screen_entered() -> void:
	_on_screen = true
	_sync_screen_fx()


func _on_screen_exited() -> void:
	_on_screen = false
	_sync_screen_fx()


func _sync_screen_fx() -> void:
	if _porch_light != null:
		_porch_light.visible = _want_porch_on and _on_screen
	if _interior_audio != null and AudioServer.get_driver_name() != "Dummy":
		if _on_screen:
			if not _interior_audio.playing:
				_interior_audio.play(float(abs(name.hash()) % 250) / 100.0)
		elif _interior_audio.playing:
			_interior_audio.stop()


func _setup_night_lights() -> void:
	if sprite == null or sprite.texture == null:
		return
	var tex_path: String = sprite.texture.resource_path
	if not NightLightFx.is_lit_building_path(tex_path) and not NightLightFx.is_lit_building_path(scene_file_path):
		return
	_light_seed = "%s|%d|%d" % [String(name), int(roundf(position.x / 8.0)), int(roundf(position.y / 8.0))]
	_light_profile = NightLightFx.classify_building_light_profile(tex_path + "|" + scene_file_path, String(name))
	_light_tint = NightLightFx.building_warm_tint(_light_seed)
	var wtex: Texture2D = NightLightFx.window_glow_for(sprite.texture)
	if wtex != null:
		_window_glow = Sprite2D.new()
		_window_glow.name = "WindowGlow"
		_window_glow.texture = wtex
		_window_glow.offset = sprite.offset
		_window_glow.material = NightLightFx.unshaded_material()
		var wg_tint: Color = Color.WHITE.lerp(_light_tint, 0.35)
		_window_glow.modulate = Color(wg_tint.r, wg_tint.g, wg_tint.b, 0.0)
		_window_glow.visible = false
		sprite.add_child(_window_glow)
		_curtain_overlay = Sprite2D.new()
		_curtain_overlay.name = "CurtainSway"
		_curtain_overlay.texture = wtex
		_curtain_overlay.offset = sprite.offset
		_curtain_overlay.material = _get_pooled_curtain_mat(float(abs(name.hash()) % 628) / 100.0)
		_curtain_overlay.modulate.a = 0.0
		_curtain_overlay.visible = false
		sprite.add_child(_curtain_overlay)
	_porch_light = Sprite2D.new()
	_porch_light.name = "PorchLight"
	_porch_light.position = Vector2(0.0, -10.0)
	_porch_light.texture = NightLightFx.radial_light_texture()
	_porch_light.scale = Vector2(0.76, 0.54)
	_porch_light.z_index = 4
	_porch_light.material = NightLightFx.additive_light_material()
	_porch_light.modulate = Color(_light_tint.r, _light_tint.g, _light_tint.b, 0.0)
	_porch_light.visible = false
	add_child(_porch_light)
	_setup_interior_audio()


func _setup_animated_rig() -> void:
	if sprite == null or sprite.texture == null:
		return
	var lp: String = (sprite.texture.resource_path + "|" + scene_file_path).to_lower()
	if lp.contains("sp_b_windmill") and get_node_or_null("WindmillRotor") == null:
		# Poros kayu di sp_b_windmill.png (116x140, offset y=-70) berada tepat di y = -63 dari pangkal.
		var rotor: WindmillRotor = WindmillRotor.new()
		rotor.position = Vector2(0.0, -63.0)
		add_child(rotor)
	elif (lp.ends_with("/fountain.png") or lp.contains("sp_b_acad_fountain")) and get_node_or_null("FountainWaterRig") == null:
		var fw: FountainWaterRig = FountainWaterRig.new()
		fw.name = "FountainWaterRig"
		fw.z_index = 1
		fw.configure(lp.contains("acad_fountain"), float(abs(name.hash()) % 628) / 100.0)
		add_child(fw)
	_setup_chimney_smoke(lp)
	_setup_shop_sign(lp)


func _setup_chimney_smoke(lp: String) -> void:
	if get_node_or_null("ChimneySmokeRig") != null:
		return
	var chimney_pos: Vector2 = Vector2.ZERO
	var is_forge: bool = false
	if lp.contains("/sp_house_thatch.png"):
		chimney_pos = Vector2(35.0, -142.0)
	elif lp.contains("/sp_house_thatch_l.png"):
		chimney_pos = Vector2(-4.0, -162.0)
	elif lp.contains("/sp_housea.png"):
		chimney_pos = Vector2(-35.0, -142.0)
	elif lp.contains("/sp_house_brown_cottage.png") or lp.contains("/sp_house_red_cottage.png"):
		chimney_pos = Vector2(35.0, -140.0)
	elif lp.contains("/sp_blacksmith_forge.png"):
		chimney_pos = Vector2(32.0, -149.0)
		is_forge = true
	elif lp.contains("/sp_blacksmith_thatch.png"):
		chimney_pos = Vector2(34.0, -150.0)
		is_forge = true
	elif lp.contains("/sp_b_tavern.png"):
		chimney_pos = Vector2(31.0, -143.0)
	elif lp.contains("sp_b_barakbayaran.png"):
		chimney_pos = Vector2(27.0, -104.0)
	elif lp.contains("sp_houseb.png"):
		chimney_pos = Vector2(-28.0, -150.0)
	elif lp.contains("sp_housec.png"):
		chimney_pos = Vector2(32.0, -164.0)
	elif lp.contains("bld_main.png"):
		chimney_pos = Vector2(126.0, -368.0)
	elif lp.contains("bld_forge.png"):
		chimney_pos = Vector2(0.0, -178.0)
		is_forge = true
	elif lp.contains("bld_canteen.png"):
		chimney_pos = Vector2(80.0, -196.0)
	elif lp.contains("city_service_bakery"):
		chimney_pos = Vector2(45.0, -177.0)
	elif lp.contains("city_service_inn"):
		chimney_pos = Vector2(-49.0, -181.0)
	elif lp.contains("sp_b_wide_townhouse.png"):
		chimney_pos = Vector2(-54.0, -174.0)
	elif lp.contains("sp_b_corner_l_house.png"):
		chimney_pos = Vector2(37.0, -174.0)
	elif lp.contains("sp_b_industrial_row.png"):
		chimney_pos = Vector2(42.0, -168.0)
	else:
		return
	if sprite.flip_h:
		chimney_pos.x = -chimney_pos.x
	chimney_pos = chimney_pos * sprite.scale
	var smoke: ChimneySmokeRig = ChimneySmokeRig.new()
	smoke.position = chimney_pos
	smoke.configure(is_forge)
	add_child(smoke)


func _setup_shop_sign(lp: String) -> void:
	if get_node_or_null("ShopSignRig") != null:
		return
	var sign_id: StringName = &""
	var sign_pos: Vector2 = Vector2.ZERO
	var face_left: bool = false
	var nl: String = name.to_lower()
	if lp.contains("/sp_blacksmith_thatch.png") or lp.contains("/sp_blacksmith_forge.png"):
		sign_id = &"blacksmith"
		sign_pos = Vector2(-60.0, -56.0)
		face_left = true
	elif lp.contains("city_service_inn"):
		sign_id = &"inn"
		sign_pos = Vector2(65.0, -68.0)
	elif lp.contains("sp_b_tavern.png"):
		sign_id = &"inn"
		sign_pos = Vector2(92.0, -62.0)
	elif lp.contains("/sp_house_thatch_l.png") and nl.contains("inn"):
		sign_id = &"inn"
		sign_pos = Vector2(-68.0, -54.0)
		face_left = true
	elif lp.contains("city_service_bakery"):
		sign_id = &"food"
		sign_pos = Vector2(63.0, -62.0)
	elif lp.contains("city_basic_shop") or lp.contains("city_service_apothecary"):
		sign_id = &"general"
		sign_pos = Vector2(62.0, -62.0)
	else:
		return
	if sprite.flip_h:
		sign_pos.x = -sign_pos.x
		face_left = not face_left
	sign_pos = sign_pos * sprite.scale
	var sign_rig: ShopSignRig = ShopSignRig.new()
	sign_rig.position = sign_pos
	sign_rig.configure(sign_id, face_left, float(abs(name.hash()) % 628) / 100.0)
	add_child(sign_rig)


func _setup_interior_audio() -> void:
	if AudioService.ref == null:
		return
	_interior_audio = AudioStreamPlayer2D.new()
	_interior_audio.name = "InteriorMurmur"
	_interior_audio.stream = AudioService.ref.house_interior_stream()
	_interior_audio.bus = &"Ambience"
	_interior_audio.volume_db = -28.0
	_interior_audio.max_distance = 118.0
	_interior_audio.attenuation = 2.2
	add_child(_interior_audio)


func _compute_light_factor(hour: float) -> float:
	var rain_w: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
	if WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain" and rain_w < 0.25:
		rain_w = maxf(rain_w, 0.35)
	return NightLightFx.building_light_factor(hour, _light_seed, _light_profile, rain_w)


func _on_weather_changed(_mode: StringName) -> void:
	if GameStateStore.ref != null:
		_on_time_changed(GameStateStore.ref.world_hour)


func _apply_night_immediate(hour: float) -> void:
	var k: float = _compute_light_factor(hour)
	var is_on: bool = k > 0.02
	_want_porch_on = is_on
	if _window_glow != null:
		_window_glow.visible = is_on
		_window_glow.modulate.a = k * 0.92
	if _porch_light != null:
		_porch_light.visible = is_on and _on_screen
		_porch_light.modulate = Color(_light_tint.r, _light_tint.g, _light_tint.b, k * 0.36)
	if _curtain_overlay != null:
		_curtain_overlay.visible = is_on
		_curtain_overlay.modulate.a = k
	if _interior_audio != null:
		_interior_audio.volume_db = lerpf(-32.0, -24.0, k)


func _on_time_changed(hour: float) -> void:
	if not _has_night_fx() or not is_inside_tree():
		return
	var k: float = _compute_light_factor(hour)
	var is_on: bool = k > 0.02
	_want_porch_on = is_on
	if not _on_screen:
		_apply_night_immediate(hour)
		return
	if _light_tween != null and _light_tween.is_valid():
		_light_tween.kill()
	_light_tween = create_tween().set_parallel(true)
	if _window_glow != null:
		_window_glow.visible = is_on or _window_glow.modulate.a > 0.01
		_light_tween.tween_property(_window_glow, "modulate:a", k * 0.92, 1.15)
	if _porch_light != null:
		_porch_light.visible = (is_on or _porch_light.modulate.a > 0.01) and _on_screen
		_light_tween.tween_property(_porch_light, "modulate:a", k * 0.36, 1.0)
	if _curtain_overlay != null:
		_curtain_overlay.visible = is_on
		_light_tween.tween_property(_curtain_overlay, "modulate:a", k, 1.35)
	if _interior_audio != null:
		_light_tween.tween_property(_interior_audio, "volume_db", lerpf(-32.0, -24.0, k), 1.2)


func _on_fade_entered(body: Node) -> void:
	if body.is_in_group(&"player"):
		_set_peek_state(true)


func _on_fade_exited(body: Node) -> void:
	if body.is_in_group(&"player"):
		_set_peek_state(false)


func _set_peek_state(active: bool) -> void:
	if sprite == null or not is_inside_tree():
		return
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if high and (sprite.material == null or sprite.material == _peek_mat):
		if _peek_mat == null:
			_peek_mat = ShaderMaterial.new()
			_peek_mat.shader = PEEK_SHADER
			_peek_mat.set_shader_parameter(&"radius_px", 26.0)
			_peek_mat.set_shader_parameter(&"cutout_amount", 0.0)
		sprite.material = _peek_mat
		sprite.modulate.a = 1.0
		if _fade_tween != null and _fade_tween.is_valid():
			_fade_tween.kill()
		_fade_tween = create_tween()
		_fade_tween.tween_method(_apply_peek_val, _peek_val, 1.0 if active else 0.0, 0.16)
	else:
		_tween_alpha(0.45 if active else 1.0)


func _apply_peek_val(v: float) -> void:
	_peek_val = v
	if _peek_mat != null:
		_peek_mat.set_shader_parameter(&"cutout_amount", v)


func _tween_alpha(target_a: float) -> void:
	if sprite == null or not is_inside_tree():
		return
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(sprite, "modulate:a", target_a, 0.16)

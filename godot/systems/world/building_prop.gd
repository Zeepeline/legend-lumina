@tool
class_name BuildingProp
extends StaticBody2D

const PEEK_SHADER: Shader = preload("res://systems/world/peek_through.gdshader")
const CURTAIN_SHADER: Shader = preload("res://systems/world/curtain_sway.gdshader")
## Irisan vertikal Full Arch Kincir Angin (200x258) agar Y-sort mengikuti dasar miring oktagonal & gudang kiri.
const WINDMILL_Y_SLICES: Array[Vector3i] = [
	Vector3i(0, 48, -44),   # Gudang gandum kiri (-100..-52)
	Vector3i(48, 16, -20),  # Karung tepung & palet kiri (-52..-36)
	Vector3i(64, 88, -1),   # Tangga batu & pintu lengkung depan (-36..+52)
	Vector3i(152, 10, -21), # Dinding miring oktagonal kanan 1 (+52..+62)
	Vector3i(162, 10, -28), # Dinding miring oktagonal kanan 2 (+62..+72)
	Vector3i(172, 10, -36), # Dinding miring oktagonal kanan 3 (+72..+82)
	Vector3i(182, 18, -44), # Sudut batu oktagonal kanan (+82..+100)
]
const PEEK_MAT_POOL_MAX: int = 12
static var _curtain_mat_pool: Array[ShaderMaterial] = []
static var _peek_mat_pool: Array[ShaderMaterial] = []

@onready var sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D
@onready var fade_area: Area2D = get_node_or_null("FadeArea") as Area2D

var _fade_tween: Tween = null
var _peek_mat: ShaderMaterial = null
var _peek_val: float = 0.0
var _y_sort_slices: Array[Sprite2D] = []
var _rotor_ref: WindmillRotor = null
var _window_glow: Sprite2D = null
var _window_glow_nodes: Array[Sprite2D] = []
var _porch_light: Sprite2D = null
var _curtain_overlay: Sprite2D = null
var _curtain_nodes: Array[Sprite2D] = []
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
		if not (self is SproutTree):
			_ensure_fade_area_walk_behind()
		if not fade_area.body_entered.is_connected(_on_fade_entered):
			fade_area.body_entered.connect(_on_fade_entered)
		if not fade_area.body_exited.is_connected(_on_fade_exited):
			fade_area.body_exited.connect(_on_fade_exited)
	_setup_animated_rig()
	_setup_night_lights()
	if not (self is SproutTree):
		BuildingGroundPolish.attach_to_building_prop(self, sprite)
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
	if fade_area != null and is_instance_valid(fade_area):
		if fade_area.body_entered.is_connected(_on_fade_entered):
			fade_area.body_entered.disconnect(_on_fade_entered)
		if fade_area.body_exited.is_connected(_on_fade_exited):
			fade_area.body_exited.disconnect(_on_fade_exited)
	if _vis_notifier != null and is_instance_valid(_vis_notifier):
		if _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.disconnect(_on_screen_entered)
		if _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.disconnect(_on_screen_exited)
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
	_release_peek_mat()
	if _interior_audio != null and is_instance_valid(_interior_audio) and _interior_audio.playing:
		_interior_audio.stop()


func _has_night_fx() -> bool:
	return _window_glow != null or _porch_light != null or _curtain_overlay != null or _interior_audio != null


## Menjamin FadeArea menutupi jalur walk-behind tepat di balik tepi utara kolisi bangunan.
func _ensure_fade_area_walk_behind() -> void:
	if fade_area == null:
		return
	var col_top_local: float = 1e9
	for ch: Node in get_children():
		if ch is CollisionShape2D:
			var cs: CollisionShape2D = ch as CollisionShape2D
			if cs.disabled or cs.shape == null:
				continue
			var br: Rect2 = cs.shape.get_rect()
			var y_top: float = cs.position.y + br.position.y
			if y_top < col_top_local:
				col_top_local = y_top
	if col_top_local > 1e8:
		return
	var fade_cs: CollisionShape2D = null
	for fch: Node in fade_area.get_children():
		if fch is CollisionShape2D and not (fch as CollisionShape2D).disabled and (fch as CollisionShape2D).shape is RectangleShape2D:
			fade_cs = fch as CollisionShape2D
			break
	if fade_cs == null:
		return
	var frect: RectangleShape2D = fade_cs.shape as RectangleShape2D
	var cur_top: float = fade_area.position.y + fade_cs.position.y - frect.size.y * 0.5
	var cur_bot: float = fade_area.position.y + fade_cs.position.y + frect.size.y * 0.5
	var target_bot: float = maxf(cur_bot, col_top_local + 2.0)
	if target_bot <= cur_bot + 0.5:
		return
	var dup: RectangleShape2D = frect.duplicate() as RectangleShape2D
	dup.size.y = target_bot - cur_top
	fade_cs.shape = dup
	fade_cs.position.y = (cur_top + target_bot) * 0.5 - fade_area.position.y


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
	if not _vis_notifier.screen_entered.is_connected(_on_screen_entered):
		_vis_notifier.screen_entered.connect(_on_screen_entered)
	if not _vis_notifier.screen_exited.is_connected(_on_screen_exited):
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
	# Window glow scan runs off the main thread (was a 30-230 ms hitch per building on chunk load).
	NightLightFx.request_window_glow(sprite.texture, _on_window_glow_ready)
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


func _add_window_fx_pair(
	parent_sp: Sprite2D,
	wtex: Texture2D,
	wg_tint: Color,
	cmat: ShaderMaterial,
	use_region: bool
) -> void:
	var wg: Sprite2D = Sprite2D.new()
	wg.name = "WindowGlow"
	wg.texture = wtex
	wg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	wg.centered = parent_sp.centered
	wg.flip_h = parent_sp.flip_h
	wg.offset = parent_sp.offset
	if use_region:
		wg.region_enabled = true
		wg.region_rect = parent_sp.region_rect
	wg.material = NightLightFx.unshaded_material()
	wg.modulate = Color(wg_tint.r, wg_tint.g, wg_tint.b, 0.0)
	wg.visible = false
	parent_sp.add_child(wg)
	_window_glow_nodes.append(wg)

	var co: Sprite2D = Sprite2D.new()
	co.name = "CurtainSway"
	co.texture = wtex
	co.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	co.centered = parent_sp.centered
	co.flip_h = parent_sp.flip_h
	co.offset = parent_sp.offset
	if use_region:
		co.region_enabled = true
		co.region_rect = parent_sp.region_rect
	co.material = cmat
	co.modulate.a = 0.0
	co.visible = false
	parent_sp.add_child(co)
	_curtain_nodes.append(co)


func _on_window_glow_ready(wtex: Texture2D) -> void:
	if wtex == null or sprite == null or not is_instance_valid(sprite) or _window_glow != null:
		return
	var wg_tint: Color = Color.WHITE.lerp(_light_tint, 0.35)
	var cmat: ShaderMaterial = _get_pooled_curtain_mat(float(abs(name.hash()) % 628) / 100.0)
	if not _y_sort_slices.is_empty():
		for sl: Sprite2D in _y_sort_slices:
			_add_window_fx_pair(sl, wtex, wg_tint, cmat, true)
	else:
		_add_window_fx_pair(sprite, wtex, wg_tint, cmat, false)
	if not _window_glow_nodes.is_empty():
		_window_glow = _window_glow_nodes[0]
	if not _curtain_nodes.is_empty():
		_curtain_overlay = _curtain_nodes[0]
	if is_inside_tree() and GameStateStore.ref != null:
		var k: float = _compute_light_factor(GameStateStore.ref.world_hour)
		var is_on: bool = k > 0.02
		for wg: Sprite2D in _window_glow_nodes:
			wg.visible = is_on
			wg.modulate.a = k * 0.92
		for co: Sprite2D in _curtain_nodes:
			co.visible = is_on
			co.modulate.a = k


func _setup_animated_rig() -> void:
	if sprite == null or sprite.texture == null:
		return
	var lp: String = (sprite.texture.resource_path + "|" + scene_file_path).to_lower()
	if lp.contains("sp_b_windmill"):
		var rotor: WindmillRotor = get_node_or_null("WindmillRotor") as WindmillRotor
		if rotor == null:
			# Poros kayu-besi pada sp_b_windmill.png Full Arch (200x258, offset y=-129) berada di (15, -164) dari alas.
			rotor = WindmillRotor.new()
			rotor.position = Vector2(15.0, -164.0)
			add_child(rotor)
		_rotor_ref = rotor
		_setup_octagonal_y_sort_slices()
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
		chimney_pos = Vector2(20.0, -118.0)
	elif lp.contains("/sp_house_thatch_l.png"):
		chimney_pos = Vector2(-52.0, -140.0)
	elif lp.contains("/sp_housea.png"):
		chimney_pos = Vector2(-30.0, -126.0)
	elif lp.contains("/sp_house_brown_cottage.png") or lp.contains("/sp_house_red_cottage.png"):
		chimney_pos = Vector2(35.0, -140.0)
	elif lp.contains("/sp_blacksmith_forge.png"):
		chimney_pos = Vector2(46.0, -156.0)
		is_forge = true
	elif lp.contains("/sp_blacksmith_thatch.png"):
		chimney_pos = Vector2(37.0, -150.0)
		is_forge = true
	elif lp.contains("/sp_b_tavern.png"):
		chimney_pos = Vector2(31.0, -143.0)
	elif lp.contains("sp_b_barakbayaran.png"):
		chimney_pos = Vector2(27.0, -104.0)
	elif lp.contains("sp_houseb.png"):
		chimney_pos = Vector2(-28.0, -127.0)
	elif lp.contains("sp_housec.png"):
		chimney_pos = Vector2(29.0, -134.0)
	elif lp.contains("bld_main.png"):
		chimney_pos = Vector2(126.0, -368.0)
	elif lp.contains("bld_forge.png"):
		chimney_pos = Vector2(0.0, -178.0)
		is_forge = true
	elif lp.contains("bld_canteen.png"):
		chimney_pos = Vector2(80.0, -196.0)
	elif lp.contains("bld_house.png"):
		chimney_pos = Vector2(50.0, -171.0)
	elif lp.contains("city_basic_townhouse"):
		chimney_pos = Vector2(-45.0, -171.0)
	elif lp.contains("city_basic_shop"):
		chimney_pos = Vector2(46.0, -171.0)
	elif lp.contains("city_service_bakery"):
		chimney_pos = Vector2(50.0, -161.0)
	elif lp.contains("city_service_inn"):
		chimney_pos = Vector2(-50.0, -171.0)
	elif lp.contains("city_service_apothecary"):
		chimney_pos = Vector2(-50.0, -169.0)
	elif lp.contains("city_service_carpenter"):
		chimney_pos = Vector2(-54.0, -169.0)
	elif lp.contains("sp_b_wide_townhouse.png"):
		chimney_pos = Vector2(-51.0, -164.0)
	elif lp.contains("sp_b_corner_l_house.png"):
		chimney_pos = Vector2(45.0, -150.0)
	elif lp.contains("sp_b_industrial_row.png"):
		chimney_pos = Vector2(51.0, -160.0)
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
	if lp.contains("/sp_blacksmith_thatch.png"):
		sign_id = &"blacksmith"
		sign_pos = Vector2(-56.0, -52.0)
		face_left = true
	elif lp.contains("/sp_blacksmith_forge.png"):
		sign_id = &"blacksmith"
		sign_pos = Vector2(-74.0, -64.0)
		face_left = true
	elif lp.contains("city_service_inn"):
		sign_id = &"inn"
		sign_pos = Vector2(76.0, -64.0)
	elif lp.contains("sp_b_tavern.png"):
		sign_id = &"inn"
		sign_pos = Vector2(92.0, -62.0)
	elif lp.contains("/sp_house_thatch_l.png") and nl.contains("inn"):
		sign_id = &"inn"
		sign_pos = Vector2(-62.0, -52.0)
		face_left = true
	elif lp.contains("city_service_bakery"):
		sign_id = &"food"
		sign_pos = Vector2(-58.0, -68.0)
		face_left = true
	elif lp.contains("city_basic_shop") or lp.contains("city_service_apothecary"):
		sign_id = &"general"
		sign_pos = Vector2(-68.0, -62.0)
		face_left = true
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
	for wg: Sprite2D in _window_glow_nodes:
		if is_instance_valid(wg):
			wg.visible = is_on
			wg.modulate.a = k * 0.92
	if _porch_light != null:
		_porch_light.visible = is_on and _on_screen
		_porch_light.modulate = Color(_light_tint.r, _light_tint.g, _light_tint.b, k * 0.36)
	for co: Sprite2D in _curtain_nodes:
		if is_instance_valid(co):
			co.visible = is_on
			co.modulate.a = k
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
	_light_tween = create_tween()
	_light_tween.set_ignore_time_scale(true)
	_light_tween.set_parallel(true)
	for wg: Sprite2D in _window_glow_nodes:
		if is_instance_valid(wg):
			wg.visible = is_on or wg.modulate.a > 0.01
			_light_tween.tween_property(wg, "modulate:a", k * 0.92, 1.15)
	if _porch_light != null:
		_porch_light.visible = (is_on or _porch_light.modulate.a > 0.01) and _on_screen
		_light_tween.tween_property(_porch_light, "modulate:a", k * 0.36, 1.0)
	for co: Sprite2D in _curtain_nodes:
		if is_instance_valid(co):
			co.visible = is_on
			_light_tween.tween_property(co, "modulate:a", k, 1.35)
	if _interior_audio != null:
		_light_tween.tween_property(_interior_audio, "volume_db", lerpf(-32.0, -24.0, k), 1.2)


func _on_fade_entered(body: Node) -> void:
	if body.is_in_group(&"player"):
		_set_peek_state(true)


func _on_fade_exited(body: Node) -> void:
	if body.is_in_group(&"player"):
		_set_peek_state(false)


func _setup_octagonal_y_sort_slices() -> void:
	if sprite == null or sprite.texture == null or not _y_sort_slices.is_empty():
		return
	if sprite.texture.get_width() != 200 or sprite.texture.get_height() != 258:
		return
	y_sort_enabled = true
	# Sembunyikan gambar dasar tanpa mematikan sprite.visible agar WindowGlow & CurtainSway malam tetap tampil.
	sprite.self_modulate.a = 0.0
	for i: int in WINDMILL_Y_SLICES.size():
		var spec: Vector3i = WINDMILL_Y_SLICES[i]
		var sl: Sprite2D = Sprite2D.new()
		sl.name = "WindmillYSlice_%d" % i
		sl.texture = sprite.texture
		sl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sl.region_enabled = true
		sl.region_rect = Rect2(float(spec.x), 0.0, float(spec.y), 258.0)
		sl.centered = true
		var cx: float = float(spec.x) + float(spec.y) * 0.5 - 100.0
		if sprite.flip_h:
			sl.flip_h = true
			cx = -cx
		var y_base: float = float(spec.z)
		sl.position = Vector2(cx, y_base)
		sl.offset = Vector2(0.0, -129.0 - y_base)
		add_child(sl)
		_y_sort_slices.append(sl)


func _peek_target_sprites() -> Array[Sprite2D]:
	var targets: Array[Sprite2D] = []
	if not _y_sort_slices.is_empty():
		targets.append_array(_y_sort_slices)
	elif sprite != null:
		targets.append(sprite)
	if _rotor_ref != null and is_instance_valid(_rotor_ref):
		targets.append(_rotor_ref)
	return targets


static func _acquire_peek_mat(initial_cutout: float = 0.0) -> ShaderMaterial:
	var mat: ShaderMaterial = null
	while not _peek_mat_pool.is_empty():
		var candidate: ShaderMaterial = _peek_mat_pool.pop_back()
		if candidate != null and is_instance_valid(candidate):
			mat = candidate
			break
	if mat == null:
		mat = ShaderMaterial.new()
		mat.shader = PEEK_SHADER
	mat.set_shader_parameter(&"radius_px", 26.0)
	mat.set_shader_parameter(&"cutout_amount", initial_cutout)
	return mat


func _release_peek_mat() -> void:
	if _peek_mat == null:
		_peek_val = 0.0
		return
	var mat: ShaderMaterial = _peek_mat
	_peek_mat = null
	_peek_val = 0.0
	for sp: Sprite2D in _peek_target_sprites():
		if sp != null and is_instance_valid(sp) and sp.material == mat:
			sp.material = null
	mat.set_shader_parameter(&"radius_px", 26.0)
	mat.set_shader_parameter(&"cutout_amount", 0.0)
	if _peek_mat_pool.size() < PEEK_MAT_POOL_MAX and not _peek_mat_pool.has(mat):
		_peek_mat_pool.append(mat)


func _set_peek_state(active: bool) -> void:
	if sprite == null or not is_inside_tree():
		return
	var targets: Array[Sprite2D] = _peek_target_sprites()
	if targets.is_empty():
		return
	var lead: Sprite2D = targets[0]
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if high and (lead.material == null or lead.material == _peek_mat):
		if _fade_tween != null and _fade_tween.is_valid():
			_fade_tween.kill()
		_fade_tween = null
		if active:
			if _peek_mat == null:
				_peek_mat = _acquire_peek_mat(_peek_val)
			for sp: Sprite2D in targets:
				sp.material = _peek_mat
				sp.modulate.a = 1.0
			_fade_tween = create_tween()
			_fade_tween.set_ignore_time_scale(true)
			_fade_tween.tween_method(_apply_peek_val, _peek_val, 1.0, 0.16)
		else:
			if _peek_mat == null:
				_peek_val = 0.0
				for sp: Sprite2D in targets:
					sp.modulate.a = 1.0
				return
			for sp: Sprite2D in targets:
				if sp.material == null or sp.material == _peek_mat:
					sp.material = _peek_mat
				sp.modulate.a = 1.0
			_fade_tween = create_tween()
			_fade_tween.set_ignore_time_scale(true)
			_fade_tween.tween_method(_apply_peek_val, _peek_val, 0.0, 0.16)
			_fade_tween.tween_callback(_release_peek_mat)
	else:
		if _peek_mat != null:
			_release_peek_mat()
		_tween_alpha(0.45 if active else 1.0)


func _apply_peek_val(v: float) -> void:
	_peek_val = v
	if _peek_mat != null:
		_peek_mat.set_shader_parameter(&"cutout_amount", v)


func _tween_alpha(target_a: float) -> void:
	if sprite == null or not is_inside_tree():
		return
	var targets: Array[Sprite2D] = _peek_target_sprites()
	if targets.is_empty():
		return
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.set_ignore_time_scale(true)
	_fade_tween.set_parallel(true)
	for sp: Sprite2D in targets:
		_fade_tween.tween_property(sp, "modulate:a", target_a, 0.16)

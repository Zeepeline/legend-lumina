@tool
class_name ModularHouse
extends StaticBody2D
## Bangunan modular reusable yang memadukan sprite pixel-art asli (atap segitiga lancip & tekstur tangan)
## dengan shader ganti warna atap, penggabungan sayap (compound wide/L-shape), cermin, kanopi, & papan toko.

const ROOF_SHADER: Shader = preload("res://systems/world/roof_recolor.gdshader")
const KIT_TEX: Texture2D = preload("res://assets/art/buildings/building_kit.png")
static var _roof_mat_cache: Dictionary = {}
static var _porch_add_mat: CanvasItemMaterial = null

const BASE_TEXTURES: Array[String] = [
	"res://assets/art/buildings/sp_house_red_cottage.png",    # 0: Cottage Lebar (atap miring + cerobong)
	"res://assets/art/buildings/sp_house_brown_cottage.png",  # 1: Cottage Tinggi (atap lancip + tong)
	"res://assets/art/buildings/sp_houseA.png",               # 2: Rumah Pedesaan A
	"res://assets/art/buildings/sp_houseB.png",               # 3: Rumah Pedesaan B
	"res://assets/art/buildings/sp_houseC.png",               # 4: Rumah Pedesaan C
	"res://assets/art/buildings/sp_b_cityHouse1.png",         # 5: Ruko Kota 1
	"res://assets/art/buildings/sp_b_cityHouse2.png",         # 6: Ruko Kota 2
	"res://assets/art/buildings/sp_b_cityHouse3.png",         # 7: Ruko Kota 3
	"res://assets/art/buildings/sp_b_cityHouse4.png",         # 8: Ruko Kota 4
	"res://assets/art/buildings/sp_b_cityHouse5.png",         # 9: Ruko Kota 5
	"res://assets/art/buildings/sp_b_acad_dorm.png",          # 10: Gedung Sayap Lebar
	"res://assets/art/buildings/sp_b_gar_barracks.png",       # 11: Barak/Balai Panjang
	"res://assets/art/buildings/sp_b_barakBayaran.png",       # 12: Rumah Batu & Kayu
	"res://assets/art/buildings/sp_b_balaiDewan.png",         # 13: Balai Bertingkat
]

enum RoofColor { ORIGINAL, TERRACOTTA_RED, ROYAL_BLUE, SLATE_BLUE, WARM_BROWN, MOSS_GREEN, BURGUNDY }
enum WingMode { SINGLE, DOUBLE_WIDE, WING_LEFT, WING_RIGHT }
enum AwningColor { NONE, RED_WHITE, BLUE_WHITE, GREEN_WHITE, ORANGE_WHITE, PURPLE_WHITE }
enum ShopSign { NONE, TAVERN, WEAPON, POTION, MAGIC, CLINIC }

@export_range(0, 13, 1) var base_variant: int = 0:
	set(v):
		base_variant = clampi(v, 0, BASE_TEXTURES.size() - 1)
		_rebuild()

@export_range(0, 13, 1) var wing_variant: int = 5:
	set(v):
		wing_variant = clampi(v, 0, BASE_TEXTURES.size() - 1)
		_rebuild()

@export var wing_mode: WingMode = WingMode.SINGLE:
	set(v):
		wing_mode = v
		_rebuild()

@export var roof_color: RoofColor = RoofColor.ORIGINAL:
	set(v):
		roof_color = v
		_rebuild()

@export var flip_h: bool = false:
	set(v):
		flip_h = v
		_rebuild()

@export var awning_color: AwningColor = AwningColor.NONE:
	set(v):
		awning_color = v
		_rebuild()

@export var shop_sign: ShopSign = ShopSign.NONE:
	set(v):
		shop_sign = v
		_rebuild()

var _visuals: Node2D = null
var _col_shape: CollisionShape2D = null
var _fade_area: Area2D = null
var _fade_shape: CollisionShape2D = null
var _target_alpha: float = 1.0
var _glow_sprites: Array[Sprite2D] = []
var _porch_glow: Sprite2D = null
var _light_tween: Tween = null
var _light_seed: String = ""
var _light_profile: String = "home"
var _light_tint: Color = Color(1.0, 0.86, 0.48, 1.0)


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_light_seed = "%s|%d|%d" % [String(name), int(roundf(position.x / 8.0)), int(roundf(position.y / 8.0))]
	var base_p: String = BASE_TEXTURES[clampi(base_variant, 0, BASE_TEXTURES.size() - 1)]
	_light_profile = "shop" if shop_sign != ShopSign.NONE else NightLightFx.classify_building_light_profile(base_p, String(name))
	if shop_sign == ShopSign.TAVERN:
		_light_profile = "all_night"
	_light_tint = NightLightFx.building_warm_tint(_light_seed)
	_rebuild()
	if not Engine.is_editor_hint():
		set_process(false)
		if EventsBus.ref != null:
			if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
				EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
			if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
				EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if GameStateStore.ref != null:
			_apply_night_factor_immediate(_compute_light_factor(GameStateStore.ref.world_hour))


func _exit_tree() -> void:
	if Engine.is_editor_hint():
		return
	if _light_tween != null and is_instance_valid(_light_tween):
		_light_tween.kill()
		_light_tween = null
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _visuals == null:
		set_process(false)
		return
	if not is_equal_approx(_visuals.modulate.a, _target_alpha):
		_visuals.modulate.a = lerpf(_visuals.modulate.a, _target_alpha, minf(1.0, delta * 10.0))
	else:
		_visuals.modulate.a = _target_alpha
		set_process(false)


func _ensure_containers() -> void:
	if _visuals == null:
		_visuals = get_node_or_null("Visuals") as Node2D
	if _visuals == null:
		_visuals = Node2D.new()
		_visuals.name = "Visuals"
		add_child(_visuals)

	if _col_shape == null:
		_col_shape = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _col_shape == null:
		_col_shape = CollisionShape2D.new()
		_col_shape.name = "CollisionShape2D"
		add_child(_col_shape)

	if not Engine.is_editor_hint() and _fade_area == null:
		_fade_area = get_node_or_null("RoofFadeArea") as Area2D
		if _fade_area == null:
			_fade_area = Area2D.new()
			_fade_area.name = "RoofFadeArea"
			_fade_area.collision_layer = 0
			_fade_area.collision_mask = 2
			_fade_area.monitoring = true
			_fade_area.monitorable = false
			add_child(_fade_area)
			_fade_shape = CollisionShape2D.new()
			_fade_shape.name = "FadeShape"
			_fade_area.add_child(_fade_shape)
			_fade_area.body_entered.connect(_on_fade_entered)
			_fade_area.body_exited.connect(_on_fade_exited)


func _on_fade_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_target_alpha = 0.45
		set_process(true)


func _on_fade_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_target_alpha = 1.0
		set_process(true)


func _roof_palette(rc: RoofColor) -> Array[Color]:
	match rc:
		RoofColor.ROYAL_BLUE:
			return [Color("#1f3562"), Color("#345ca4"), Color("#5684d4")]
		RoofColor.SLATE_BLUE:
			return [Color("#2b3444"), Color("#47566e"), Color("#6b7c98")]
		RoofColor.WARM_BROWN:
			return [Color("#4a2d1a"), Color("#784b2c"), Color("#a66e46")]
		RoofColor.MOSS_GREEN:
			return [Color("#24482c"), Color("#3a7046"), Color("#589664")]
		RoofColor.BURGUNDY:
			return [Color("#4c1928"), Color("#7c2b44"), Color("#a64460")]
		_:
			return [Color("#68221c"), Color("#a83d2e"), Color("#d45f46")]


func _make_roof_material() -> ShaderMaterial:
	if roof_color == RoofColor.ORIGINAL:
		return null
	if not Engine.is_editor_hint() and _roof_mat_cache.has(roof_color):
		return _roof_mat_cache[roof_color] as ShaderMaterial
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = ROOF_SHADER
	var pal: Array[Color] = _roof_palette(roof_color)
	mat.set_shader_parameter("recolor_enabled", true)
	mat.set_shader_parameter("roof_cutoff_y", 0.56)
	mat.set_shader_parameter("col_dark", pal[0])
	mat.set_shader_parameter("col_mid", pal[1])
	mat.set_shader_parameter("col_hi", pal[2])
	if not Engine.is_editor_hint():
		_roof_mat_cache[roof_color] = mat
	return mat


func _load_tex(idx: int) -> Texture2D:
	var path: String = BASE_TEXTURES[clampi(idx, 0, BASE_TEXTURES.size() - 1)]
	return ResourceLoader.load(path) as Texture2D


func _add_bldg_sprite(tex: Texture2D, pos: Vector2, mirrored: bool, mat: ShaderMaterial, z: int = 0) -> void:
	if tex == null:
		return
	var spr: Sprite2D = Sprite2D.new()
	spr.texture = tex
	spr.flip_h = mirrored
	spr.offset = Vector2(0.0, -float(tex.get_height()) * 0.5)
	spr.position = pos
	spr.z_index = z
	if mat != null:
		spr.material = mat
	_visuals.add_child(spr)
	if not Engine.is_editor_hint():
		# Window glow scan runs off the main thread to avoid a hitch on chunk load.
		NightLightFx.request_window_glow(tex, _on_window_glow_ready.bind(spr, mirrored))


func _on_window_glow_ready(wtex: Texture2D, spr: Sprite2D, mirrored: bool) -> void:
	if wtex == null or spr == null or not is_instance_valid(spr):
		return
	var glow: Sprite2D = Sprite2D.new()
	glow.name = "WindowGlow"
	glow.texture = wtex
	glow.flip_h = mirrored
	glow.offset = spr.offset
	glow.material = NightLightFx.unshaded_material()
	var k: float = _compute_light_factor(GameStateStore.ref.world_hour) if GameStateStore.ref != null else 0.0
	var wg_tint: Color = Color.WHITE.lerp(_light_tint, 0.35)
	glow.modulate = Color(wg_tint.r, wg_tint.g, wg_tint.b, k * 0.92)
	glow.visible = glow.modulate.a > 0.01
	spr.add_child(glow)
	_glow_sprites.append(glow)


func _compute_light_factor(hour: float) -> float:
	var rain_w: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
	if WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain" and rain_w < 0.25:
		rain_w = maxf(rain_w, 0.35)
	return NightLightFx.building_light_factor(hour, _light_seed, _light_profile, rain_w)


func _on_weather_changed(_mode: StringName) -> void:
	if GameStateStore.ref != null:
		_on_time_changed(GameStateStore.ref.world_hour)


func _apply_night_factor_immediate(k: float) -> void:
	var vis_on: bool = k > 0.02
	for glow: Sprite2D in _glow_sprites:
		if is_instance_valid(glow):
			glow.modulate.a = k * 0.92
			glow.visible = vis_on
	if _porch_glow != null and is_instance_valid(_porch_glow):
		_porch_glow.modulate.a = k * 0.32
		_porch_glow.visible = vis_on


func _on_time_changed(hour: float) -> void:
	if _glow_sprites.is_empty() and (_porch_glow == null or not is_instance_valid(_porch_glow)):
		return
	var k: float = _compute_light_factor(hour)
	var is_on: bool = k > 0.02
	if _light_tween != null and _light_tween.is_valid():
		_light_tween.kill()
	_light_tween = create_tween().set_parallel(true)
	for glow: Sprite2D in _glow_sprites:
		if is_instance_valid(glow):
			glow.visible = is_on or glow.modulate.a > 0.01
			_light_tween.tween_property(glow, "modulate:a", k * 0.92, 1.1)
	if _porch_glow != null and is_instance_valid(_porch_glow):
		_porch_glow.visible = is_on or _porch_glow.modulate.a > 0.01
		_light_tween.tween_property(_porch_glow, "modulate:a", k * 0.32, 1.1)


func _rebuild() -> void:
	if not is_inside_tree():
		return
	_ensure_containers()
	_glow_sprites.clear()
	_porch_glow = null
	for ch: Node in _visuals.get_children():
		ch.queue_free()

	var main_tex: Texture2D = _load_tex(base_variant)
	if main_tex == null:
		return
	var mat: ShaderMaterial = _make_roof_material()
	var total_w: float = float(main_tex.get_width())
	var total_h: float = float(main_tex.get_height())

	match wing_mode:
		WingMode.SINGLE:
			_add_bldg_sprite(main_tex, Vector2.ZERO, flip_h, mat, 0)
		WingMode.DOUBLE_WIDE:
			var wing_tex: Texture2D = _load_tex(wing_variant)
			var w1: float = float(main_tex.get_width())
			var w2: float = float(wing_tex.get_width()) if wing_tex != null else w1
			var sep: float = (w1 + w2) * 0.42
			_add_bldg_sprite(main_tex, Vector2(-sep * 0.5, 0.0), flip_h, mat, 0)
			if wing_tex != null:
				_add_bldg_sprite(wing_tex, Vector2(sep * 0.5, 4.0), not flip_h, mat, 1)
				total_w = sep + (w1 + w2) * 0.5
				total_h = maxf(total_h, float(wing_tex.get_height()))
		WingMode.WING_LEFT:
			var wing_tex: Texture2D = _load_tex(wing_variant)
			var w1: float = float(main_tex.get_width())
			var w2: float = float(wing_tex.get_width()) if wing_tex != null else w1 * 0.8
			if wing_tex != null:
				_add_bldg_sprite(wing_tex, Vector2(-w1 * 0.42, 8.0), flip_h, mat, 1)
			_add_bldg_sprite(main_tex, Vector2(w2 * 0.28, 0.0), not flip_h, mat, 0)
			total_w = w1 * 0.7 + w2 * 0.7
		WingMode.WING_RIGHT:
			var wing_tex: Texture2D = _load_tex(wing_variant)
			var w1: float = float(main_tex.get_width())
			var w2: float = float(wing_tex.get_width()) if wing_tex != null else w1 * 0.8
			_add_bldg_sprite(main_tex, Vector2(-w2 * 0.28, 0.0), flip_h, mat, 0)
			if wing_tex != null:
				_add_bldg_sprite(wing_tex, Vector2(w1 * 0.42, 8.0), not flip_h, mat, 1)
			total_w = w1 * 0.7 + w2 * 0.7

	# Kanopi toko (awning) di bagian depan bawah bangunan
	if awning_color != AwningColor.NONE:
		var ac: int = int(awning_color) - 1
		var aw_count: int = clampi(int(total_w / 24.0), 2, 5)
		var start_x: float = -float(aw_count * 16) * 0.5
		for i: int in aw_count:
			var spr: Sprite2D = Sprite2D.new()
			spr.texture = KIT_TEX
			spr.region_enabled = true
			spr.region_rect = Rect2(ac * 16, 8 * 16, 16, 16)
			spr.centered = false
			spr.position = Vector2(start_x + float(i * 16), -34.0)
			spr.z_index = 2
			_visuals.add_child(spr)

	# Papan toko gantung
	if shop_sign != ShopSign.NONE:
		var sc: int = int(shop_sign) - 1
		var s_spr: Sprite2D = Sprite2D.new()
		s_spr.texture = KIT_TEX
		s_spr.region_enabled = true
		s_spr.region_rect = Rect2(sc * 16, 9 * 16, 16, 16)
		s_spr.position = Vector2(total_w * 0.24 * (-1.0 if flip_h else 1.0), -30.0)
		s_spr.z_index = 3
		_visuals.add_child(s_spr)

	# Bias cahaya hangat beranda depan (additive unshaded — nol beban shadow untuk Android)
	if not Engine.is_editor_hint():
		_porch_glow = Sprite2D.new()
		_porch_glow.name = "PorchGlow"
		_porch_glow.texture = NightLightFx.radial_light_texture()
		_porch_glow.position = Vector2(0.0, -14.0)
		_porch_glow.scale = Vector2(0.58, 0.42)
		_porch_glow.z_index = 4
		if _porch_add_mat == null:
			_porch_add_mat = CanvasItemMaterial.new()
			_porch_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			_porch_add_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		_porch_glow.material = _porch_add_mat
		var pk: float = _compute_light_factor(GameStateStore.ref.world_hour) if GameStateStore.ref != null else 0.0
		_porch_glow.modulate = Color(_light_tint.r, _light_tint.g, _light_tint.b, pk * 0.32)
		_porch_glow.visible = pk > 0.02
		_visuals.add_child(_porch_glow)

	# Collision & RoofFadeArea otomatis sesuai ukuran gabungan
	var col_rect: RectangleShape2D = RectangleShape2D.new()
	col_rect.size = Vector2(maxf(64.0, total_w - 16.0), 42.0)
	_col_shape.shape = col_rect
	_col_shape.position = Vector2(0.0, -23.0)

	if _fade_shape != null:
		var f_rect: RectangleShape2D = RectangleShape2D.new()
		f_rect.size = Vector2(maxf(64.0, total_w - 12.0), maxf(48.0, total_h - 42.0))
		_fade_shape.shape = f_rect
		_fade_shape.position = Vector2(0.0, -(total_h + 42.0) * 0.5)

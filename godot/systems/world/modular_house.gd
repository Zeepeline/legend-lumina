@tool
class_name ModularHouse
extends StaticBody2D
## Bangunan modular reusable yang memadukan sprite pixel-art asli (atap segitiga lancip & tekstur tangan)
## dengan shader ganti warna atap, penggabungan sayap (compound wide/L-shape), cermin, kanopi, & papan toko.

const ROOF_SHADER: Shader = preload("res://systems/world/roof_recolor.gdshader")
const KIT_TEX: Texture2D = preload("res://assets/art/buildings/building_kit.png")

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


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_rebuild()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _visuals == null:
		return
	if not is_equal_approx(_visuals.modulate.a, _target_alpha):
		_visuals.modulate.a = lerpf(_visuals.modulate.a, _target_alpha, minf(1.0, delta * 10.0))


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


func _on_fade_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_target_alpha = 1.0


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
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = ROOF_SHADER
	var pal: Array[Color] = _roof_palette(roof_color)
	mat.set_shader_parameter("recolor_enabled", true)
	mat.set_shader_parameter("roof_cutoff_y", 0.56)
	mat.set_shader_parameter("col_dark", pal[0])
	mat.set_shader_parameter("col_mid", pal[1])
	mat.set_shader_parameter("col_hi", pal[2])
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


func _rebuild() -> void:
	if not is_inside_tree():
		return
	_ensure_containers()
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

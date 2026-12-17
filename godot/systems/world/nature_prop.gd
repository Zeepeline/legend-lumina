@tool
class_name NatureProp
extends StaticBody2D
## Semak, rumput tinggi, & batu organik (YSorted mid-ground).
## Batu besar solid (punya collision di pangkal); semak & rumput memakai shader GPU
## foliage_sway.gdshader (gelombang angin dunia + menyibak saat pemain lewat, nol CPU _process).

const FOLIAGE_SHADER: Shader = preload("res://systems/world/foliage_sway.gdshader")

const TEX_MAP: Dictionary = {
	"grass_dry_windswept": "res://assets/art/nature/grass_dry_windswept.png",
	"grass_dry_thistle": "res://assets/art/nature/grass_dry_thistle.png",
	"bush_dry_scrub": "res://assets/art/nature/bush_dry_scrub.png",
	"rock_dry_layered": "res://assets/art/nature/rock_dry_layered.png",
	"grass_swamp_fern": "res://assets/art/nature/grass_swamp_fern.png",
	"bush_swamp_moss": "res://assets/art/nature/bush_swamp_moss.png",
	"bush_swamp_reeds": "res://assets/art/nature/bush_swamp_reeds.png",
	"rock_swamp_sunken": "res://assets/art/nature/rock_swamp_sunken.png",
	"grass_snow_frost": "res://assets/art/nature/grass_snow_frost.png",
	"bush_snow_low": "res://assets/art/nature/bush_snow_low.png",
	"rock_snow_crag": "res://assets/art/nature/rock_snow_crag.png",
	"rock_snow_cluster": "res://assets/art/nature/rock_snow_cluster.png",
	"bush_green": "res://assets/art/nature/bush_green.png",
	"bush_berry": "res://assets/art/nature/bush_berry.png",
	"bush_swamp": "res://assets/art/nature/bush_swamp.png",
	"bush_snow": "res://assets/art/nature/bush_snow.png",
	"bush_flower": "res://assets/art/props/acad_bush_flower.png",
	"rock_big": "res://assets/art/nature/rock_big.png",
	"rock_small": "res://assets/art/nature/rock_small.png",
	"rock_moss": "res://assets/art/nature/rock_moss.png",
	"rock_snow": "res://assets/art/nature/rock_snow.png",
	"rock_river": "res://assets/art/nature/rock_river.png",
	"rock_dry": "res://assets/art/nature/rock_dry.png",
	"rock_boulder": "res://assets/art/nature/rock_boulder.png",
	"rock_moss_big": "res://assets/art/nature/rock_moss_big.png",
	"fallen_leaves": "res://assets/art/nature/clutter_fallen_leaves.png",
	"branch": "res://assets/art/nature/clutter_branch.png",
	"thick_grass": "res://assets/art/nature/clutter_thick_grass.png",
	"thick_grass_dark": "res://assets/art/nature/clutter_thick_grass_dark.png",
	"thick_grass_dry": "res://assets/art/nature/clutter_thick_grass_dry.png",
	"clovers": "res://assets/art/nature/clutter_clovers.png",
	"pebbles": "res://assets/art/nature/clutter_pebbles.png",
	"grass_tuft_spring": "res://assets/art/nature/grass_tuft_spring.png",
	"grass_flower_spring": "res://assets/art/nature/grass_flower_spring.png",
	"grass_tuft_forest": "res://assets/art/nature/grass_tuft_forest.png",
	"grass_flower_forest": "res://assets/art/nature/grass_flower_forest.png",
	"grass_tuft_river": "res://assets/art/nature/grass_tuft_river.png",
	"grass_tuft_dry": "res://assets/art/nature/grass_tuft_dry.png",
	"grass_flower_dry": "res://assets/art/nature/grass_flower_dry.png",
	"grass_tuft_swamp": "res://assets/art/nature/grass_tuft_swamp.png",
	"grass_tuft_snow": "res://assets/art/nature/grass_tuft_snow.png",
	"grass_mid_spring": "res://assets/art/nature/grass_mid_spring.png",
	"grass_mid_forest": "res://assets/art/nature/grass_mid_forest.png",
	"grass_mid_river": "res://assets/art/nature/grass_mid_river.png",
	"grass_mid_dry": "res://assets/art/nature/grass_mid_dry.png",
	"grass_mid_swamp": "res://assets/art/nature/grass_mid_swamp.png",
	"grass_mid_snow": "res://assets/art/nature/grass_mid_snow.png",
	"reed_plume_spring": "res://assets/art/nature/reed_plume_spring.png",
	"reed_plume_forest": "res://assets/art/nature/reed_plume_forest.png",
	"reed_plume_gold": "res://assets/art/nature/reed_plume_gold.png",
	"reed_plume_gold_b": "res://assets/art/nature/reed_plume_gold_b.png",
	"reed_plume_snow": "res://assets/art/nature/reed_plume_snow.png",
	"reed_cattail": "res://assets/art/nature/reed_cattail.png",
	"reed_cattail_swamp": "res://assets/art/nature/reed_cattail_swamp.png",
	"bush_autumn": "res://assets/art/nature/bush_autumn.png",
	"bush_pine_shrub": "res://assets/art/nature/bush_pine_shrub.png",
	"bush_flower_spring": "res://assets/art/nature/bush_flower_spring.png",
	"bush_fern_cluster": "res://assets/art/nature/bush_fern_cluster.png",
	"clutter_autumn_leaves": "res://assets/art/nature/clutter_autumn_leaves.png",
	"clutter_fallen_leaves": "res://assets/art/nature/clutter_fallen_leaves.png",
	"rock_highland_granite": "res://assets/art/nature/rock_highland_granite.png",
	"rock_grassy_crag": "res://assets/art/nature/rock_grassy_crag.png",
	"grass_flower_meadow_blue": "res://assets/art/nature/grass_flower_meadow_blue.png",
	"grass_flower_meadow_pink": "res://assets/art/nature/grass_flower_meadow_pink.png",
	"grass_tall_steppe_gold": "res://assets/art/nature/grass_tall_steppe_gold.png",
}

static var _shared_mats: Dictionary = {}
static var _boulder_shape: RectangleShape2D = null
static var _rock_shape: RectangleShape2D = null

@export var prop_kind: String = "bush_green":
	set(v):
		prop_kind = v
		if is_inside_tree():
			_rebuild_visual()
			if not Engine.is_editor_hint():
				_sync_rustle_registration()

var _sprite: Sprite2D = null
var _is_bush: bool = false


func _init() -> void:
	collision_layer = 0
	collision_mask = 0


func _ready() -> void:
	_rebuild_visual()
	set_process(false)
	if Engine.is_editor_hint():
		return
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_sync_rustle_registration()


func _sync_rustle_registration() -> void:
	if not is_inside_tree() or Engine.is_editor_hint():
		return
	FoliageRustleSystem.unregister_global(get_instance_id())
	var rustle_kind: StringName = FoliageRustleSystem.classify_asset_kind(prop_kind)
	if rustle_kind != &"":
		FoliageRustleSystem.register_global(get_instance_id(), global_position, rustle_kind, _sprite)


func _exit_tree() -> void:
	if Engine.is_editor_hint():
		return
	FoliageRustleSystem.unregister_global(get_instance_id())
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_quality_changed(_high: bool) -> void:
	_apply_foliage_material()


func _rebuild_visual() -> void:
	_is_bush = prop_kind.begins_with("bush_")
	var path: String = str(TEX_MAP.get(prop_kind, TEX_MAP["bush_green"]))
	var tex: Texture2D = ResourceLoader.load(path) as Texture2D

	_sprite = get_node_or_null("Sprite") as Sprite2D
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite"
		add_child(_sprite)
	_sprite.texture = tex
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.rotation = 0.0
	_sprite.scale = Vector2.ONE
	if tex != null:
		if _is_mid_grass() or prop_kind.begins_with("reed_"):
			_sprite.offset = Vector2(0.0, -tex.get_height() * 0.5 + 2.0)
			_sprite.z_index = 0
		elif prop_kind.begins_with("grass_"):
			_sprite.offset = Vector2(0.0, -tex.get_height() * 0.35)
			_sprite.z_index = -2
		elif prop_kind.begins_with("bush_") or prop_kind.begins_with("rock_"):
			_sprite.offset = Vector2(0.0, -tex.get_height() * 0.42)
			_sprite.z_index = 0
		else:
			_sprite.offset = Vector2.ZERO
			_sprite.z_index = -2

	_apply_foliage_material()

	var is_boulder: bool = prop_kind in [
		"rock_boulder", "rock_moss_big", "rock_dry_layered", "rock_swamp_sunken", "rock_snow_crag",
		"rock_highland_granite", "rock_grassy_crag",
	]
	var is_solid: bool = (
		is_boulder
		or prop_kind == "rock_big"
		or prop_kind == "rock_moss"
		or prop_kind == "rock_snow"
		or prop_kind == "rock_dry"
	)
	var col_node: CollisionShape2D = get_node_or_null("Col") as CollisionShape2D
	if is_solid:
		collision_layer = 1
		collision_mask = 0
		if col_node == null:
			col_node = CollisionShape2D.new()
			col_node.name = "Col"
			add_child(col_node)
		col_node.shape = _get_solid_shape(is_boulder)
		col_node.position = Vector2(0.0, -3.0) if is_boulder else Vector2(0.0, -2.0)
	else:
		collision_layer = 0
		collision_mask = 0
		if col_node != null:
			col_node.queue_free()


static func _get_solid_shape(is_boulder: bool) -> RectangleShape2D:
	if is_boulder:
		if _boulder_shape == null:
			_boulder_shape = RectangleShape2D.new()
			_boulder_shape.size = Vector2(26.0, 12.0)
		return _boulder_shape
	if _rock_shape == null:
		_rock_shape = RectangleShape2D.new()
		_rock_shape.size = Vector2(18.0, 9.0)
	return _rock_shape


func _is_mid_grass() -> bool:
	return (
		prop_kind.begins_with("grass_mid_")
		or prop_kind == "grass_dry_windswept"
		or prop_kind == "grass_tall_steppe_gold"
		or prop_kind == "grass_tall_lean"
	)


func _apply_foliage_material() -> void:
	if _sprite == null:
		return
	var is_reed: bool = prop_kind.begins_with("reed_")
	var is_mid_grass: bool = _is_mid_grass()
	var is_tuft: bool = prop_kind.begins_with("thick_grass") or (prop_kind.begins_with("grass_") and not is_mid_grass)
	var is_swayable: bool = _is_bush or is_reed or is_mid_grass or is_tuft or prop_kind == "clovers"
	if Engine.is_editor_hint() or not is_swayable:
		_sprite.material = null
		return
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if not high:
		_sprite.material = null
		return
	var preset: String = "clover"
	if _is_bush:
		preset = "bush"
	elif is_reed:
		preset = "reed"
	elif is_mid_grass:
		preset = "mid_grass"
	elif is_tuft:
		preset = "grass"
	_sprite.material = _get_shared_mat(preset)


static func _get_shared_mat(preset: String) -> ShaderMaterial:
	if _shared_mats.has(preset):
		return _shared_mats[preset] as ShaderMaterial
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = FOLIAGE_SHADER
	match preset:
		"bush":
			mat.set_shader_parameter(&"sway_speed", 1.8)
			mat.set_shader_parameter(&"sway_pixels", 1.2)
			mat.set_shader_parameter(&"part_radius", 26.0)
			mat.set_shader_parameter(&"part_pixels", 4.5)
		"reed":
			mat.set_shader_parameter(&"sway_speed", 2.0)
			mat.set_shader_parameter(&"sway_pixels", 1.8)
			mat.set_shader_parameter(&"part_radius", 24.0)
			mat.set_shader_parameter(&"part_pixels", 4.5)
		"mid_grass":
			mat.set_shader_parameter(&"sway_speed", 2.1)
			mat.set_shader_parameter(&"sway_pixels", 1.5)
			mat.set_shader_parameter(&"part_radius", 23.0)
			mat.set_shader_parameter(&"part_pixels", 4.0)
		"grass":
			mat.set_shader_parameter(&"sway_speed", 2.2)
			mat.set_shader_parameter(&"sway_pixels", 1.2)
			mat.set_shader_parameter(&"part_radius", 18.0)
			mat.set_shader_parameter(&"part_pixels", 2.5)
		_:
			mat.set_shader_parameter(&"sway_speed", 2.0)
			mat.set_shader_parameter(&"sway_pixels", 1.0)
			mat.set_shader_parameter(&"part_radius", 16.0)
			mat.set_shader_parameter(&"part_pixels", 2.0)
	_shared_mats[preset] = mat
	return mat

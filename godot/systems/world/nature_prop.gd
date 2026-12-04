@tool
class_name NatureProp
extends StaticBody2D
## Semak, rumput tinggi, & batu organik (YSorted mid-ground).
## Batu besar solid (punya collision di pangkal); semak & rumput memakai shader GPU
## foliage_sway.gdshader (gelombang angin dunia + menyibak saat pemain lewat, nol CPU _process).

const FOLIAGE_SHADER: Shader = preload("res://systems/world/foliage_sway.gdshader")

const TEX_MAP: Dictionary = {
	"bush_green": "res://assets/art/nature/bush_green.png",
	"bush_berry": "res://assets/art/nature/bush_berry.png",
	"bush_swamp": "res://assets/art/nature/bush_swamp.png",
	"bush_snow": "res://assets/art/nature/bush_snow.png",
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
}

static var _shared_mats: Dictionary = {}

@export var prop_kind: String = "bush_green":
	set(v):
		prop_kind = v
		if is_inside_tree():
			_rebuild_visual()

var _sprite: Sprite2D = null
var _is_bush: bool = false


func _ready() -> void:
	_rebuild_visual()
	set_process(false)
	if Engine.is_editor_hint():
		return
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)


func _exit_tree() -> void:
	if Engine.is_editor_hint():
		return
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
		if prop_kind.begins_with("bush_") or prop_kind.begins_with("rock_"):
			_sprite.offset = Vector2(0.0, -tex.get_height() * 0.42)
			_sprite.z_index = 0
		else:
			_sprite.offset = Vector2.ZERO
			_sprite.z_index = -2

	_apply_foliage_material()

	var is_boulder: bool = (prop_kind == "rock_boulder" or prop_kind == "rock_moss_big")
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
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = Vector2(26.0, 12.0) if is_boulder else Vector2(18.0, 9.0)
		col_node.shape = shape
		col_node.position = Vector2(0.0, -3.0) if is_boulder else Vector2(0.0, -2.0)
	else:
		collision_layer = 0
		collision_mask = 0
		if col_node != null:
			col_node.queue_free()


func _apply_foliage_material() -> void:
	if _sprite == null:
		return
	var is_swayable: bool = _is_bush or prop_kind.begins_with("thick_grass") or prop_kind == "clovers"
	if Engine.is_editor_hint() or not is_swayable:
		_sprite.material = null
		return
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if not high:
		_sprite.material = null
		return
	var preset: String = "bush" if _is_bush else ("grass" if prop_kind.begins_with("thick_grass") else "clover")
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
			mat.set_shader_parameter(&"part_radius", 24.0)
			mat.set_shader_parameter(&"part_pixels", 3.5)
		"grass":
			mat.set_shader_parameter(&"sway_speed", 2.2)
			mat.set_shader_parameter(&"sway_pixels", 1.4)
			mat.set_shader_parameter(&"part_radius", 20.0)
			mat.set_shader_parameter(&"part_pixels", 3.0)
		_:
			mat.set_shader_parameter(&"sway_speed", 2.0)
			mat.set_shader_parameter(&"sway_pixels", 1.0)
			mat.set_shader_parameter(&"part_radius", 16.0)
			mat.set_shader_parameter(&"part_pixels", 2.0)
	_shared_mats[preset] = mat
	return mat

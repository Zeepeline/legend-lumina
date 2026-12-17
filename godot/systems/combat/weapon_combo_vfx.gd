extends Node2D

const ROOT: String = "res://assets/art/vfx/weapon_combo/"
const KINDS: Array[String] = ["sword", "axe", "spear"]
const LAYERS: Array[String] = ["angular_motion_smear", "ground_dust", "smear_front"]
const DEFAULT_CONTACT: Vector2 = Vector2(72.0, 92.0)
static var _contacts: Dictionary = {}
var _sprites: Array[Sprite2D] = []
var _life: float = -1.0


## Memetakan kelas senjata ke strip VFX melee yang valid ("sword"/"axe"/"spear").
## Mengembalikan "" untuk tipe jarak jauh/non-melee ("bow", "staff", "archstaff", "unarmed")
## agar tidak pernah menghasilkan KINDS.find(...) == -1 atau crash lookup contacts.json.
static func resolve_kind(kind: String) -> String:
	var key: String = kind.strip_edges().to_lower()
	if key.is_empty():
		return ""
	match key:
		"bow", "longbow", "busur", "staff", "archstaff", "wand", "tongkat", "unarmed", "fist", "fists", "none":
			return ""
		"sword", "greatsword", "blade", "katana", "pedang":
			return "sword"
		"axe", "hammer", "warhammer", "mace", "maul", "kapak", "palu":
			return "axe"
		"spear", "lance", "halberd", "pike", "tombak":
			return "spear"
	if key.contains("bow") or key.contains("staff"):
		return ""
	if key.contains("spear"):
		return "spear"
	if key.contains("axe") or key.contains("hammer"):
		return "axe"
	if key.contains("sword"):
		return "sword"
	return ""


static func contact(kind: String, stage: int, direction: int) -> Vector2:
	var resolved: String = resolve_kind(kind)
	if resolved.is_empty():
		return DEFAULT_CONTACT
	if _contacts.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "contacts.json"))
		if parsed is Dictionary:
			_contacts = parsed as Dictionary
	var safe_stage: int = clampi(stage, 1, 3)
	var safe_dir: int = clampi(direction, 0, 7)
	var contact_key: String = "weapon_%s_%d_%d" % [resolved, safe_stage, safe_dir]
	if not _contacts.has(contact_key):
		return DEFAULT_CONTACT
	var point: Array = _contacts[contact_key] as Array
	if point.size() < 2:
		return DEFAULT_CONTACT
	return Vector2(float(point[0]), float(point[1]))


func sync(kind: String, stage: int, direction: int, frame: int, enabled: bool) -> void:
	var resolved: String = resolve_kind(kind)
	var kind_idx: int = KINDS.find(resolved)
	if not enabled or kind_idx < 0:
		visible = false
		return
	visible = true
	var safe_stage: int = clampi(stage, 1, 3)
	var safe_dir: int = clampi(direction, 0, 7)
	if _sprites.is_empty():
		for index: int in range(LAYERS.size()):
			var sprite: Sprite2D = Sprite2D.new()
			sprite.texture = ResourceLoader.load(ROOT + "weapon_vfx_" + LAYERS[index] + ".png") as Texture2D
			sprite.region_enabled = true
			sprite.centered = false
			sprite.position = Vector2(-72, -92)
			sprite.z_index = 8 if index == 2 else -2
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			add_child(sprite)
			_sprites.append(sprite)
	for index: int in range(_sprites.size()):
		var sprite: Sprite2D = _sprites[index]
		sprite.visible = (frame >= 4 and frame <= 6) if index == 1 else frame == 3
		var column: int = (safe_stage - 1) * 3 + clampi(frame - 4, 0, 2) if index == 1 else safe_stage - 1
		sprite.region_rect = Rect2(column * 144, (kind_idx * 8 + safe_dir) * 144, 144, 144)


static func impact(parent: Node, world_point: Vector2, kind: String, stage: int, direction: int) -> void:
	if not is_instance_valid(parent):
		return
	var resolved: String = resolve_kind(kind)
	var kind_idx: int = KINDS.find(resolved)
	if kind_idx < 0:
		return
	var safe_stage: int = clampi(stage, 1, 3)
	var safe_dir: int = clampi(direction, 0, 7)
	var script: GDScript = ResourceLoader.load("res://systems/combat/weapon_combo_vfx.gd") as GDScript
	var effect: Node2D = script.new() as Node2D
	parent.add_child(effect)
	effect.global_position = world_point
	effect.set("_life", 0.06)
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = ResourceLoader.load(ROOT + "weapon_vfx_hit_impact.png") as Texture2D
	sprite.centered = false
	sprite.region_enabled = true
	sprite.region_rect = Rect2((safe_stage - 1) * 144, (kind_idx * 8 + safe_dir) * 144, 144, 144)
	sprite.position = -contact(resolved, safe_stage, safe_dir)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	effect.z_index = 20
	effect.add_child(sprite)


func _process(delta: float) -> void:
	if _life >= 0.0:
		_life -= delta
		if _life <= 0.0:
			queue_free()

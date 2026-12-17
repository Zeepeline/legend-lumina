class_name Hitbox
extends Area2D

const WEAPON_TYPES: Array[String] = [
	"unarmed",
	"sword",
	"spear",
	"axe",
	"hammer",
	"bow",
	"staff",
]

@export var damage: int = 10
@export var knockback: float = 120.0
@export var is_crit: bool = false
@export var status_effect: StringName = &""
@export var status_duration: float = 0.0
@export var weapon_type: String = ""
@export var weapon_id: StringName = &""
@export var element_id: StringName = &""
@export var combo_stage: int = 0
@export var is_heavy_hit: bool = false
@export var poise_damage: float = 0.0

var source: Node2D = null
var contact_vfx: Callable = Callable()
var push_direction: Vector2 = Vector2.ZERO
var _hit_ids: Dictionary = {}
var _deactivated_gate: bool = false


func _ready() -> void:
	monitoring = false
	monitorable = false


static func normalize_weapon_type(raw_type: String) -> String:
	var key: String = raw_type.strip_edges().to_lower()
	match key:
		"", "unarmed", "fist", "fists", "punch", "hand", "bare", "tinju":
			return "unarmed"
		"sword", "blade", "katana", "pedang", "greatsword":
			return "sword"
		"spear", "lance", "halberd", "pike", "tombak":
			return "spear"
		"axe", "greataxe", "hatchet", "kapak":
			return "axe"
		"hammer", "warhammer", "mace", "maul", "club", "palu":
			return "hammer"
		"bow", "longbow", "busur":
			return "bow"
		"staff", "archstaff", "wand", "tongkat":
			return "staff"
		_:
			return "sword"


func resolved_weapon_type(fallback: String = "") -> String:
	if not weapon_type.strip_edges().is_empty():
		return normalize_weapon_type(weapon_type)
	if not fallback.strip_edges().is_empty():
		return normalize_weapon_type(fallback)
	return ""


## Mengembalikan kelas senjata untuk feedback HitStop/benturan (mengenali "greatsword" saat weapon_type == "greatsword"
## atau senjata pemain adalah knight_greatsword / royal_greatsword, tanpa mengubah normalize_weapon_type).
func effective_feedback_weapon_type(fallback: String = "") -> String:
	var raw_own: String = weapon_type.strip_edges().to_lower()
	var raw_fb: String = fallback.strip_edges().to_lower()
	if raw_own == "greatsword" or raw_fb == "greatsword":
		return "greatsword"
	if weapon_id == &"knight_greatsword" or weapon_id == &"royal_greatsword":
		if raw_own != "unarmed":
			return "greatsword"
	var base_type: String = resolved_weapon_type(fallback)
	if weapon_id == &"" and (base_type == "" or base_type == "sword") and raw_own != "unarmed" and raw_fb != "unarmed":
		if source != null and source.is_in_group(&"player") and GameStateStore.ref != null:
			var eq_wid: StringName = GameStateStore.ref.equipped_weapon_id
			if eq_wid == &"knight_greatsword" or eq_wid == &"royal_greatsword":
				return "greatsword"
	return base_type


func is_heavy() -> bool:
	return is_heavy_hit or is_crit or combo_stage >= 3


## Menghitung kerusakan poise akhir berdasarkan nilai eksplisit atau formula CombatMath.
func resolved_poise_damage(fallback_weapon_type: String = "") -> float:
	if poise_damage > 0.0:
		return poise_damage
	return CombatMath.poise_damage_for(
		effective_feedback_weapon_type(fallback_weapon_type),
		combo_stage,
		is_heavy(),
		is_crit
	)


func configure_hit(p_weapon_type: String = "", p_combo_stage: int = 0, p_heavy: bool = false) -> void:
	if not p_weapon_type.strip_edges().is_empty():
		var raw_clean: String = p_weapon_type.strip_edges().to_lower()
		weapon_type = "greatsword" if raw_clean == "greatsword" else normalize_weapon_type(p_weapon_type)
	combo_stage = maxi(0, p_combo_stage)
	is_heavy_hit = p_heavy


func build_hit_context(fallback_weapon_type: String = "") -> Dictionary:
	return {
		"damage": damage,
		"knockback": knockback,
		"is_crit": is_crit,
		"is_heavy": is_heavy(),
		"weapon_type": effective_feedback_weapon_type(fallback_weapon_type),
		"weapon_id": weapon_id,
		"element_id": element_id,
		"combo_stage": combo_stage,
		"poise_damage": resolved_poise_damage(fallback_weapon_type),
		"status_effect": status_effect,
		"status_duration": status_duration,
		"push_direction": push_direction,
		"source": source,
		"contact_vfx": contact_vfx,
	}


func reset_swing() -> void:
	_hit_ids.clear()


func set_active(enabled: bool) -> void:
	_deactivated_gate = not enabled
	if enabled:
		reset_swing()
	else:
		poise_damage = 0.0
	set_deferred("monitorable", enabled)


func can_hit(target: Node) -> bool:
	if _deactivated_gate:
		return false
	if target == null or target == source:
		return false
	return not _hit_ids.has(target.get_instance_id())


func register_hit(target: Node) -> void:
	if target != null:
		_hit_ids[target.get_instance_id()] = true

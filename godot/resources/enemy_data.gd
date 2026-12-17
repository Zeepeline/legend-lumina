class_name EnemyData
extends Resource

@export var id: StringName = &""
@export var name_key: String = ""
@export var sprite_sheet: Texture2D
@export var frame_size: Vector2i = Vector2i(42, 35)
## Lima arah dasar (selatan, barat daya, barat, barat laut, utara), timur dicerminkan.
@export var directional_sheet: bool = false
@export var ai_type: String = "melee"
@export_enum("auto", "frontline", "flanker", "ranged", "stationary") var ai_role: String = "auto"
@export var alert_radius: float = 95.0
## Jumlah ekor sekali muncul; >1 = berburu sebagai kawanan (systems/enemies/pack_brain.gd).
@export_range(1, 4) var pack_size: int = 1
@export var is_boss: bool = false
@export var boss_flag: StringName = &""
@export var sprite_tint: Color = Color.WHITE
@export var sprite_scale: float = 1.0
@export var rig_skin: String = ""
@export var rig_weapon: String = ""
@export var projectile_color: Color = Color(0.62, 0.92, 0.45)
@export var projectile_kind: StringName = &"orb"
@export var max_hp: int = 50
@export var attack: int = 15
@export var defense: int = 4
@export var move_speed: float = 48.0
@export var aggro_radius: float = 115.0
@export var attack_range: float = 28.0
@export var leash_radius: float = 200.0
@export var windup_sec: float = 0.45
@export var attack_sec: float = 0.24
@export var recover_sec: float = 0.55
@export var exp_reward: int = 22
@export var gold_min: int = 5
@export var gold_max: int = 9
@export var collision_radius: float = 9.0
@export var lunge_speed: float = 155.0
@export var drop_item_id: StringName = &""
@export_range(0.0, 1.0) var drop_chance: float = 0.0

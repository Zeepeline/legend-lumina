extends CharacterBody2D

const CELL_SIZE: float = 32.0
const DIR_COL: Dictionary = {
	"south": 0,
	"south_west": 1,
	"west": 2,
	"north_west": 3,
	"north": 4,
}
const DIR_PIVOTS: Dictionary = {
	"south": {"ax_b": -7.0, "ax_f": 6.0, "lx_b": -4.0, "lx_f": 3.0},
	"south_west": {"ax_b": -6.0, "ax_f": 6.0, "lx_b": -3.0, "lx_f": 4.0},
	"west": {"ax_b": 1.0, "ax_f": -1.0, "lx_b": 1.0, "lx_f": -1.0},
	"north_west": {"ax_b": -4.0, "ax_f": 6.0, "lx_b": -3.0, "lx_f": 4.0},
	"north": {"ax_b": -6.0, "ax_f": 6.0, "lx_b": -4.0, "lx_f": 4.0},
}

@export var speed: float = 120.0

@onready var rig: Node2D = $PixelViewport/Rig
@onready var anim: AnimationPlayer = $AnimationPlayer

@onready var torso: Sprite2D = $PixelViewport/Rig/Torso
@onready var head: Sprite2D = $PixelViewport/Rig/Torso/Head
@onready var arm_front: Sprite2D = $PixelViewport/Rig/Torso/ArmFront
@onready var arm_back: Sprite2D = $PixelViewport/Rig/Torso/ArmBack
@onready var leg_front: Sprite2D = $PixelViewport/Rig/Torso/LegFront
@onready var leg_back: Sprite2D = $PixelViewport/Rig/Torso/LegBack

var _current_dir_name: String = ""
var _is_attacking: bool = false


func _ready() -> void:
	_set_part_direction("south")
	anim.animation_finished.connect(_on_animation_finished)
	if anim.has_animation("idle"):
		anim.play("idle")


func _physics_process(_delta: float) -> void:
	var dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	if Input.is_action_just_pressed("attack") and not _is_attacking:
		if dir != Vector2.ZERO:
			_update_direction(dir)
		_start_punch()
		return

	if _is_attacking:
		velocity = dir * (speed * 0.25)
		move_and_slide()
		return

	velocity = dir * speed
	move_and_slide()

	if dir != Vector2.ZERO:
		_update_direction(dir)
		var target_anim: String = get_walk_anim_for_dir(_current_dir_name)
		if anim.current_animation != target_anim and anim.has_animation(target_anim):
			_reset_limb_scale_and_y()
			anim.play(target_anim)
	else:
		if anim.current_animation != "idle" and anim.has_animation("idle"):
			_reset_limb_scale_and_y()
			anim.play("idle")


func get_walk_anim_for_dir(dir_name: String) -> String:
	if dir_name in ["south", "north"]:
		return "walk_front"
	if dir_name in ["south_west", "north_west"]:
		return "walk_diag"
	return "walk"


func get_punch_anim_for_dir(dir_name: String) -> String:
	match dir_name:
		"south":
			return "punch_front"
		"north":
			return "punch_back"
		"south_west":
			return "punch_diag_down"
		"north_west":
			return "punch_diag_up"
		_:
			return "punch_side"


func _start_punch() -> void:
	_is_attacking = true
	_reset_limb_scale_and_y()
	var punch_anim: String = get_punch_anim_for_dir(_current_dir_name)
	if anim.has_animation(punch_anim):
		anim.play(punch_anim)
	else:
		_is_attacking = false


func _on_animation_finished(anim_name: StringName) -> void:
	if String(anim_name).begins_with("punch"):
		_is_attacking = false
		_reset_limb_scale_and_y()


func _reset_limb_scale_and_y() -> void:
	torso.rotation = 0.0
	# rotasi kaki/lengan juga dinolkan: animasi pukul tidak mengunci kaki, jadi tanpa ini kaki tetap miring dari pose jalan
	leg_front.rotation = 0.0
	leg_back.rotation = 0.0
	arm_front.rotation = 0.0
	arm_back.rotation = 0.0
	leg_front.scale = Vector2.ONE
	leg_back.scale = Vector2.ONE
	arm_front.scale = Vector2.ONE
	arm_back.scale = Vector2.ONE
	var pv: Dictionary = DIR_PIVOTS.get(_current_dir_name, DIR_PIVOTS["south"]) as Dictionary
	leg_front.position = Vector2(pv["lx_f"] as float, 6.0)
	leg_back.position = Vector2(pv["lx_b"] as float, 6.0)
	arm_front.position = Vector2(pv["ax_f"] as float, -5.0)
	arm_back.position = Vector2(pv["ax_b"] as float, -5.0)
	arm_front.show_behind_parent = false
	arm_back.show_behind_parent = true


func _update_direction(dir: Vector2) -> void:
	# Flip horizontal otomatis untuk arah kanan (SE, E, NE)
	if dir.x > 0.1:
		rig.scale.x = -1.0
	elif dir.x < -0.1:
		rig.scale.x = 1.0

	var abs_x: float = absf(dir.x)

	# Penukaran region kolom 5 arah utama (S, SW, W, NW, N)
	if dir.y > 0.5 and abs_x < 0.3:
		_set_part_direction("south")
	elif dir.y > 0.3 and abs_x >= 0.3:
		_set_part_direction("south_west")
	elif absf(dir.y) <= 0.3:
		_set_part_direction("west")
	elif dir.y < -0.3 and abs_x >= 0.3:
		_set_part_direction("north_west")
	else:
		_set_part_direction("north")


func _set_part_direction(dir_name: String) -> void:
	if dir_name == _current_dir_name:
		return
	_current_dir_name = dir_name

	var col: int = DIR_COL.get(dir_name, 0) as int
	var x: float = float(col) * CELL_SIZE
	head.region_rect = Rect2(x, 0.0 * CELL_SIZE, CELL_SIZE, CELL_SIZE)
	torso.region_rect = Rect2(x, 1.0 * CELL_SIZE, CELL_SIZE, CELL_SIZE)
	arm_front.region_rect = Rect2(x, 2.0 * CELL_SIZE, CELL_SIZE, CELL_SIZE)
	arm_back.region_rect = Rect2(x, 3.0 * CELL_SIZE, CELL_SIZE, CELL_SIZE)
	leg_front.region_rect = Rect2(x, 4.0 * CELL_SIZE, CELL_SIZE, CELL_SIZE)
	leg_back.region_rect = Rect2(x, 5.0 * CELL_SIZE, CELL_SIZE, CELL_SIZE)

	var pv: Dictionary = DIR_PIVOTS.get(dir_name, DIR_PIVOTS["south"]) as Dictionary
	arm_front.position = Vector2(pv["ax_f"] as float, -5.0)
	arm_back.position = Vector2(pv["ax_b"] as float, -5.0)
	leg_front.position = Vector2(pv["lx_f"] as float, 6.0)
	leg_back.position = Vector2(pv["lx_b"] as float, 6.0)

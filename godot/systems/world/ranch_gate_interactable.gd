class_name RanchGateInteractable
extends Interactable
## Pintu pagar peternakan interaktif (`[E]`) yang menyinkronkan sprite buka/tutup dan kolider gerbang.

signal gate_toggled(is_open: bool)

@export var starts_open: bool = true
@export var open_prompt_text: String = "[E] Buka Pintu Pagar"
@export var close_prompt_text: String = "[E] Tutup Pintu Pagar"
@export var open_sprite_path: NodePath = NodePath()
@export var closed_sprite_path: NodePath = NodePath()
@export var closed_collider_path: NodePath = NodePath()
@export var sfx_id: StringName = &"door_open"
@export var push_clear_half_width: float = 36.0
@export var push_clear_half_depth: float = 14.0

var _is_open: bool = true
var _bounce_tween: Tween = null


func _ready() -> void:
	super._ready()
	add_to_group(&"ranch_gate_interactable")
	set_gate_open(starts_open, false)


func _exit_tree() -> void:
	if _bounce_tween != null and is_instance_valid(_bounce_tween):
		_bounce_tween.kill()
	_bounce_tween = null


func is_gate_open() -> bool:
	return _is_open


func interact(by: Node) -> void:
	if DialogueBox.ref != null and DialogueBox.ref.visible:
		return
	var next_open: bool = not _is_open
	set_gate_open(next_open, true)
	if not next_open:
		_push_actor_clear(by)
	gate_toggled.emit(_is_open)
	super.interact(by)
	if is_instance_valid(by) and by.has_method(&"_refresh_interact_prompt"):
		by.call(&"_refresh_interact_prompt")


func set_gate_open(open_state: bool, play_fx: bool = false) -> void:
	_is_open = open_state
	dynamic_prompt = close_prompt_text if _is_open else open_prompt_text

	var open_sp: Sprite2D = _get_sprite(open_sprite_path)
	if open_sp != null:
		open_sp.visible = _is_open
	var closed_sp: Sprite2D = _get_sprite(closed_sprite_path)
	if closed_sp != null:
		closed_sp.visible = not _is_open

	var closed_col: CollisionShape2D = get_node_or_null(closed_collider_path) as CollisionShape2D
	if closed_col != null:
		closed_col.disabled = _is_open

	if play_fx:
		_play_gate_fx(open_sp if _is_open else closed_sp)


func _get_sprite(path: NodePath) -> Sprite2D:
	if path.is_empty():
		return null
	return get_node_or_null(path) as Sprite2D


func _push_actor_clear(by: Node) -> void:
	if by == null or not is_instance_valid(by) or not (by is Node2D):
		return
	var actor: Node2D = by as Node2D
	var delta: Vector2 = actor.global_position - global_position
	if absf(delta.x) > push_clear_half_width or absf(delta.y) >= push_clear_half_depth:
		return
	var push_sign: float = 1.0 if delta.y >= 0.0 else -1.0
	actor.global_position.y = global_position.y + push_sign * push_clear_half_depth


func _play_gate_fx(active_sprite: Sprite2D) -> void:
	if AudioServer.get_driver_name() != "Dummy" and AudioService.ref != null and sfx_id != &"":
		AudioService.ref.play_sfx_id(sfx_id, &"SFX", -9.0)
	if DisplayServer.get_name() == "headless" or active_sprite == null:
		return
	if _bounce_tween != null and is_instance_valid(_bounce_tween):
		_bounce_tween.kill()
	active_sprite.scale = Vector2(1.04, 0.94)
	_bounce_tween = create_tween()
	_bounce_tween.tween_property(active_sprite, ^"scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

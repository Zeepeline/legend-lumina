class_name ChestProp
extends StaticBody2D

const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")
const TEX_CLOSED: Texture2D = preload("res://assets/art/interior/int_chest.png")
const TEX_OPEN: Texture2D = preload("res://assets/art/interior/int_chest_open.png")

@export var chest_id: StringName = &"chest_01"
@export var reward_item_id: StringName = &"potion"
@export var reward_qty: int = 1
@export var reward_gold: int = 0

@onready var sprite: Sprite2D = $Sprite2D
@onready var interactable: Interactable = $Interactable

var _shimmer_mat: ShaderMaterial = null
var _open_tween: Tween = null


func _ready() -> void:
	interactable.prompt_key = "prompt_chest"
	interactable.interacted.connect(_on_interacted)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_refresh_visual()


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_quality_changed(_high: bool) -> void:
	_refresh_visual()


func _refresh_visual() -> void:
	var opened: bool = GameStateStore.ref != null and bool(GameStateStore.ref.get_flag(chest_id, false))
	if opened:
		sprite.texture = TEX_OPEN
		sprite.offset = Vector2(0.0, -15.5)
		sprite.modulate = Color(0.92, 0.90, 0.88, 1.0)
	else:
		sprite.texture = TEX_CLOSED
		sprite.offset = Vector2(0.0, -13.5)
		sprite.modulate = Color.WHITE
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if opened or not high:
		sprite.material = null
	else:
		if _shimmer_mat == null:
			_shimmer_mat = ShaderMaterial.new()
			_shimmer_mat.shader = SHIMMER_SHADER
			_shimmer_mat.set_shader_parameter(&"shine_color", Color(1.0, 0.95, 0.72, 1.0))
			_shimmer_mat.set_shader_parameter(&"shine_strength", 0.50)
			_shimmer_mat.set_shader_parameter(&"cycle_seconds", 4.0)
			_shimmer_mat.set_shader_parameter(&"phase_offset", float(abs(String(chest_id).hash()) % 400) / 100.0)
		sprite.material = _shimmer_mat


func _play_open_pop() -> void:
	# Animasi rig engsel tutup peti: sedikit mengempis lalu melenting membuka tutup + pilar cahaya & ikon hadiah!
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null
	var tw: Tween = create_tween().set_ignore_time_scale(true)
	_open_tween = tw
	tw.tween_property(sprite, "scale", Vector2(1.12, 0.86), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(_refresh_visual)
	tw.tween_property(sprite, "scale", Vector2(0.94, 1.12), 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(sprite, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_SINE)
	if get_parent() != null:
		ExplorationJuiceFx.spawn_chest_reveal(get_parent(), global_position + Vector2(0.0, -14.0), reward_item_id, reward_gold)


func _on_interacted(_by: Node) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if bool(gs.get_flag(chest_id, false)):
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_chest_empty"))
		return
	gs.set_flag(chest_id, true)
	if is_instance_valid(_by) and _by.has_method(&"play_open_chest"):
		_by.call(&"play_open_chest", global_position)
	_play_open_pop()
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"chest")

	var parts: PackedStringArray = PackedStringArray()
	if not String(reward_item_id).is_empty() and reward_qty > 0:
		gs.add_item(reward_item_id, reward_qty)
		var label: String = ItemDatabase.display_name(reward_item_id)
		if reward_qty > 1:
			label = "%s x%d" % [label, reward_qty]
		parts.append(label)
	if reward_gold > 0:
		gs.grant_rewards(0, reward_gold)
		parts.append("%d %s" % [reward_gold, tr("ui_gold")])
	var summary: String = ", ".join(parts)
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_chest_open") % summary)
	if get_parent() != null and DisplayServer.get_name() != "headless":
		DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -38.0), "+%s" % summary, Color(1.0, 0.88, 0.35))

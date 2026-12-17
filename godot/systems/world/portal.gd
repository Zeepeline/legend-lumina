class_name Portal
extends Area2D

@export_file("*.tscn") var target_map: String = ""
@export var target_spawn_id: StringName = &"default"

var _triggered: bool = false
var _door_visual: Node2D = null
var _door_leaf: Polygon2D = null
var _door_tw: Tween = null


func _ready() -> void:
	monitoring = true
	monitorable = false
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)
	if String(name).begins_with("Door"):
		_setup_door_visual()
		if target_map.contains("/interiors/"):
			var fx: DoorThresholdFx = DoorThresholdFx.new()
			add_child(fx)


func _exit_tree() -> void:
	if _door_tw != null and _door_tw.is_valid():
		_door_tw.kill()
	_door_tw = null
	if body_entered.is_connected(_on_body_entered):
		body_entered.disconnect(_on_body_entered)
	if body_exited.is_connected(_on_body_exited):
		body_exited.disconnect(_on_body_exited)


func _is_ui_blocking() -> bool:
	if get_tree() != null and get_tree().paused:
		return true
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return true
	if StoryManager.ref != null and (StoryManager.ref.is_modal_open() or StoryManager.ref.is_in_cutscene()):
		return true
	return false


func _is_body_blocked(body: Node) -> bool:
	if _is_ui_blocking():
		return true
	var sm_var: Variant = body.get("state_machine")
	if sm_var is StateMachine:
		var sm: StateMachine = sm_var as StateMachine
		if sm.is_in(&"Dead") or sm.is_in(&"Locked"):
			return true
	return false


func _on_body_entered(body: Node) -> void:
	if _triggered or not body.is_in_group(&"player") or target_map.is_empty():
		return
	if SceneService.ref == null or SceneService.ref.is_busy():
		return
	if _is_body_blocked(body):
		return
	_triggered = true
	if _door_visual != null:
		_open_door()
	else:
		call_deferred(&"_trigger_transition")


func _on_body_exited(body: Node) -> void:
	if not body.is_in_group(&"player"):
		return
	if _triggered and (SceneService.ref == null or not SceneService.ref.is_busy()):
		_triggered = false
		if _door_visual != null:
			_door_visual.visible = false


func _setup_door_visual() -> void:
	_door_visual = Node2D.new()
	_door_visual.name = "DoorVisual"
	_door_visual.position = Vector2(0.0, -9.0)
	_door_visual.z_index = 0
	_door_visual.visible = false
	add_child(_door_visual)
	_door_leaf = Polygon2D.new()
	_door_leaf.color = Color(0.055, 0.035, 0.045, 1.0)
	_door_leaf.position.x = -8.0
	_door_leaf.polygon = PackedVector2Array([
		Vector2(0.0, -12.0), Vector2(16.0, -12.0), Vector2(16.0, 10.0), Vector2(0.0, 10.0),
	])
	_door_visual.add_child(_door_leaf)


func _open_door() -> void:
	HitStop.cancel()
	if _door_tw != null and _door_tw.is_valid():
		_door_tw.kill()
	_door_tw = null
	_door_visual.visible = true
	_door_leaf.scale = Vector2(0.05, 1.0)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"door_open", &"SFX", -10.0)
	_door_tw = create_tween()
	_door_tw.set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	_door_tw.set_ignore_time_scale(true)
	_door_tw.tween_property(_door_leaf, "scale:x", 1.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_door_tw.tween_interval(0.12)
	_door_tw.tween_callback(_trigger_transition)


func _trigger_transition() -> void:
	HitStop.cancel()
	if SceneService.ref == null or SceneService.ref.is_busy() or _is_ui_blocking():
		_triggered = false
		if _door_visual != null:
			_door_visual.visible = false
		return
	SceneService.ref.change_map(target_map, target_spawn_id, DisplayServer.get_name() != "headless")

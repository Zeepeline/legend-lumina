class_name BedInteractable
extends Interactable


func _ready() -> void:
	super._ready()
	prompt_key = "prompt_bed"
	interacted.connect(_on_interacted)


func _on_interacted(_by: Node) -> void:
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return
	if get_tree() != null and get_tree().paused:
		return
	if GameStateStore.ref == null:
		return
	GameStateStore.ref.advance_to_morning()
	var slot_id: int = SaveService.ref.active_slot if SaveService.ref != null else 1
	if SaveService.ref != null and not SaveService.ref.auto_save_suppressed:
		SaveService.ref.save_slot(slot_id)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"heal")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_slept"))

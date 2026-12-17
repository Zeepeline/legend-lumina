class_name StudentCenterDoor
extends Interactable
## Pintu masuk Pusat Pelajar & Kafe Teras di Distrik Akademi (kakademi).
## Memberikan sambutan hangat selaras kanon Akademi Cahaya (Rektor Seno & Kinanti) serta panduan 10 kursi teras.


func _ready() -> void:
	super._ready()
	dynamic_prompt = "[E] Masuk Pusat Pelajar"
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _exit_tree() -> void:
	if interacted.is_connected(_on_interacted):
		interacted.disconnect(_on_interacted)


func _on_interacted(_by: Node) -> void:
	if (get_tree() != null and get_tree().paused) or (DialogueBox.ref != null and DialogueBox.ref.is_open()) or (StoryManager.ref != null and StoryManager.ref.is_in_cutscene()):
		return
	if EventsBus.ref == null:
		return
	HitStop.cancel()
	var dlg: DialogueData = DialogueData.new()
	dlg.id = &"student_center_door"
	dlg.speaker_key = "Pengurus Pusat Pelajar"
	dlg.line_keys = PackedStringArray([
		"Selamat datang di Pusat Pelajar Akademi Cahaya! Para murid dan pengelana bebas melepas lelah di serambi ini.",
		"Kamu bisa duduk santai di sepuluh kursi kafe teras atau menikmati teh hangat sambil melihat catatan lapangan Kinanti di papan warta dekat halaman.",
		"Ruang dalam sedang dipakai persiapan diskusi terbuka arahan Rektor Seno tentang stabilitas lentera kristal, jadi silakan beristirahat di teras kapan saja.",
	])
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"ui_open")
	EventsBus.ref.dialogue_requested.emit(dlg)

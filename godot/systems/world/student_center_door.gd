class_name StudentCenterDoor
extends Interactable
## Pintu masuk Student Center & Kafe Mahasiswa di Distrik Akademi (kakademi).
## Memberikan sambutan hangat serta panduan fasilitas kafe dan 10 kursi duduk teras.


func _ready() -> void:
	super._ready()
	dynamic_prompt = "[E] Masuk Student Center"
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _on_interacted(_by: Node) -> void:
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return
	if EventsBus.ref == null:
		return
	var dlg: DialogueData = DialogueData.new()
	dlg.id = &"student_center_door"
	dlg.speaker_key = "Pengurus Student Center"
	dlg.line_keys = PackedStringArray([
		"Selamat datang di Student Center Akademi Sihir Lumina!",
		"Teras kafe terbuka untuk semua murid dan pengembara. Kamu bisa duduk bersantai di salah satu dari 10 kursi kafe atau menikmati seduhan teh hangat di meja teras.",
		"Ruang dalam sedang dirapikan panitia festival akademi, silakan beristirahat di teras kapan saja untuk memulihkan tenaga!",
	])
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"ui_open")
	EventsBus.ref.dialogue_requested.emit(dlg)

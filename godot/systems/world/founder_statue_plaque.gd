class_name FounderStatuePlaque
extends Interactable
## Plakat perunggu Monumen Patung Pendiri Akademi Lumina di Alun-Alun Pasar (kpasar).
## Menampilkan kisah singkat Arkimag Pertama dan penyintas Kerajaan Aurel saat diajak bicara.


func _ready() -> void:
	super._ready()
	dynamic_prompt = "[E] Baca Prasasti Pendiri"
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _exit_tree() -> void:
	if interacted.is_connected(_on_interacted):
		interacted.disconnect(_on_interacted)


func _on_interacted(_by: Node) -> void:
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return
	if EventsBus.ref == null:
		return
	var dlg: DialogueData = DialogueData.new()
	dlg.id = &"founder_statue_plaque"
	dlg.speaker_key = "Prasasti Pendiri Akademi Lumina"
	dlg.line_keys = PackedStringArray([
		"\"Untuk mengenang Arkimag Pertama dan para penyintas Kerajaan Aurel yang mendirikan Akademi Cahaya di tepi Danau Cermin.\"",
		"\"Kitab yang ia dekap menyimpan catatan sejarah Ordo Penjaga Cahaya, sementara lentera kristal di tangannya menjadi janji agar Kota Seribu Lentera tak pernah padam ditelan akar kegelapan.\"",
		"\"Semoga langkah para penjelajah dan murid Akademi selalu diterangi harapan—siang maupun malam.\"",
	])
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"ui_open")
	EventsBus.ref.dialogue_requested.emit(dlg)

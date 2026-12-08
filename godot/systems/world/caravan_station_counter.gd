class_name CaravanStationCounter
extends Interactable
## Loket interaktif Pos Kafilah & Stasiun Angkutan di Distrik Gerbang Kota Lumina (`kgate`).
## Menampilkan jadwal keberangkatan kafilah dan catatan logistik jalur perdagangan benua.


func _ready() -> void:
	super._ready()
	dynamic_prompt = "[E] Loket & Gudang Kafilah"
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
	dlg.id = &"caravan_station_counter"
	dlg.speaker_key = "Loket Pos Kafilah Gerbang Kota"
	dlg.line_keys = PackedStringArray([
		"Jadwal Kafilah Hari Ini: Kereta logistik Pasar Kota bertolak pukul 08.00 & 14.00; pasokan kayu serta bijih besi tiba dari Jalan Raya Lama sebelum senja.",
		"Catatan Gudang: Seluruh peti ramuan, gandum, dan perlengkapan pengelana wajib dicatat di loket utama sebelum kuda istirahat di bilik kandang sebelah timur.",
		"Rambu Pelintas: Bangku tunggu di beranda terbuka untuk kusir maupun pengelana yang hendak beristirahat sebelum melanjutkan perjalanan."
	])
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"ui_open")
	EventsBus.ref.dialogue_requested.emit(dlg)

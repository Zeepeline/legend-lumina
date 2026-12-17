class_name FounderStatuePlaque
extends Interactable
## Plakat perunggu Monumen Patung Pendiri Kota & Akademi Lumina di Alun-Alun Pasar (kpasar).
## Menampilkan kisah singkat Perang Akar, runtuhnya Kerajaan Aurel, Ordo Penjaga Cahaya,
## dan berdirinya Kota Lumina saat diajak bicara.


func _ready() -> void:
	super._ready()
	dynamic_prompt = "[E] Baca Prasasti Pendiri"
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
	var lines: PackedStringArray = PackedStringArray([
		"\"Untuk mengenang para pendiri Kota Lumina dan penyintas Kerajaan Aurel yang selamat dari Perang Akar hampir seribu tahun silam.\"",
		"\"Usai Kerajaan Aurel runtuh, Ordo Penjaga Cahaya menancapkan paku-paku kristal di penjuru benua, lalu para penyintas membangun Kota Seribu Lentera dan Akademi Cahaya di tepi Danau Cermin.\"",
		"\"Kitab di lengan patung ini melambangkan catatan sejarah yang wajib dijaga, dan lentera kristal di tongkatnya adalah janji agar kota tetap terang, siang maupun malam.\"",
	])
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and (bool(gs.get_flag(&"ch2_cave_stele_read", false)) or gs.story_stage >= 15):
		lines.append("Di sudut bawah plakat perunggu, terukir lambang obor kecil Ordo Penjaga Cahaya, pola yang sama dengan kepingan lencana kuningan di sakumu.")
	var dlg: DialogueData = DialogueData.new()
	dlg.id = &"founder_statue_plaque"
	dlg.speaker_key = "Prasasti Pendiri Kota Lumina"
	dlg.line_keys = lines
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"ui_open")
	EventsBus.ref.dialogue_requested.emit(dlg)

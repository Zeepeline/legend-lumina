class_name CivicInteriorInteractable
extends Interactable
## Titik interaksi cozy untuk 5 interior layanan kota & rumah Lina:
## clinic_kitchen, balai_dewan, garnisun_hall, linahome, dan cathedral_hall.
## Seluruh halaman diambil dari CivicInteriorDatabase (konflik abu-abu: utang Serikat,
## gaji penjaga gerbang, ransum Panglima Gandewa, Dapur Umum Kota Bawah) lalu dibersihkan
## dari en-dash/em-dash agar selalu tajam di lumina_pixel.fnt.

const DASH_EN: String = "\u2013"
const DASH_EM: String = "\u2014"

## Catatan dapur rumah Lina (skala desa): harga bahan naik, tetangga tetap didahulukan.
const LINA_PANTRY_NOTES: Array[String] = [
	"Nota belanja terselip di halaman resep: garam dan tepung di kios Bu Sari naik dua keping sejak gerobak Serikat dari Pasar Raya makin jarang lewat. Tulisan Bu Wulan di bawahnya: 'Kurangi gula di adonan, jangan kurangi porsi untuk tetangga.'",
	"Coretan Lina di pinggir halaman: 'Galih bilang angka di buku catatannya tidak bohong, Tetua Bram bilang angka tidak bisa dimakan. Dua-duanya benar, dan itu yang bikin pusing.'",
	"Resep roti bekal ronda: Bu Wulan menandai takaran untuk Penjaga Desa dan Pemburu Raka. Catatan kecil: 'Tepung Lumbung Barat makin mahal, ganti separuh dengan ubi dari ladang Pak Darto.'",
]

@export var activity_kind: StringName = &"clinic_cabinet"
var owner_rig: Node2D = null
var _read_count: int = 0


func configure(kind: StringName, rig: Node2D) -> void:
	activity_kind = kind
	owner_rig = rig
	refresh_prompt()


func _ready() -> void:
	super._ready()
	refresh_prompt()
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _exit_tree() -> void:
	if interacted.is_connected(_on_interacted):
		interacted.disconnect(_on_interacted)


func refresh_prompt() -> void:
	match activity_kind:
		&"clinic_cabinet":
			dynamic_prompt = "[E] Periksa Lemari Ramuan Klinik"
		&"council_decree":
			dynamic_prompt = "[E] Baca Papan Maklumat & Kas Kota"
		&"garrison_board":
			dynamic_prompt = "[E] Tinjau Papan Latihan Garnisun"
		&"lina_recipe_book":
			dynamic_prompt = "[E] Baca Buku Resep & Catatan Lina"
		&"cathedral_alms":
			dynamic_prompt = "[E] Baca Buku Amal Aula Katedral"
		_:
			dynamic_prompt = "[E] Periksa"


func _on_interacted(_by: Node) -> void:
	if (get_tree() != null and get_tree().paused) or (DialogueBox.ref != null and DialogueBox.ref.is_open()) or (StoryManager.ref != null and StoryManager.ref.is_in_cutscene()):
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var w_mode: StringName = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else &"clear"

	match activity_kind:
		&"clinic_cabinet":
			var res: Dictionary = CivicInteriorDatabase.inspect_clinic_cabinet(gs, w_mode)
			if not bool(res.get("ok", false)):
				return
			if bool(res.get("claimed_reward", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -10.0), Color(0.56, 0.96, 0.72, 1.0))
				_notify("Tonik Klinik: Status bersih, +%d HP, +%d MP, +%d EXP!" % [
					CivicInteriorDatabase.CLINIC_HEAL_HP,
					CivicInteriorDatabase.CLINIC_RESTORE_MP,
					CivicInteriorDatabase.CLINIC_EXP,
				])
			var pages_c: PackedStringArray = res["pages"] as PackedStringArray
			pages_c.append(_rotating_note("Buku Rujukan Klinik (halaman lain)", CivicInteriorDatabase.CLINIC_LEDGER_NOTES, gs))
			_emit_dialogue("Lemari Ramuan Klinik", pages_c)
		&"council_decree":
			var cres: Dictionary = CivicInteriorDatabase.read_council_decree(gs)
			if not bool(cres.get("ok", false)):
				return
			if bool(cres.get("first_read", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -10.0), Color(1.0, 0.88, 0.44, 1.0))
				_notify("Maklumat Balai Dewan: +%d EXP!" % CivicInteriorDatabase.COUNCIL_FIRST_EXP)
			var pages_d: PackedStringArray = cres["pages"] as PackedStringArray
			pages_d.append(_rotating_note("Lampiran Kas Terselip", CivicInteriorDatabase.COUNCIL_LEDGER_NOTES, gs))
			_emit_dialogue("Papan Maklumat & Kas Kota", pages_d)
		&"garrison_board":
			var gres: Dictionary = CivicInteriorDatabase.inspect_garrison_board(gs, gs.world_hour, w_mode)
			if not bool(gres.get("ok", false)):
				return
			if bool(gres.get("claimed_reward", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -10.0), Color(1.0, 0.66, 0.36, 1.0))
				_notify("Latihan Garnisun: Stamina penuh, +%d HP, +%d EXP!" % [
					CivicInteriorDatabase.GARRISON_HEAL_HP,
					CivicInteriorDatabase.GARRISON_EXP,
				])
			var pages_g: PackedStringArray = gres["pages"] as PackedStringArray
			pages_g.append(_rotating_note("Berkas Barak di Bawah Papan", CivicInteriorDatabase.GARRISON_RATION_NOTES, gs))
			_emit_dialogue("Papan Latihan Garnisun", pages_g)
		&"lina_recipe_book":
			var lres: Dictionary = CivicInteriorDatabase.read_lina_notes(gs)
			if not bool(lres.get("ok", false)):
				return
			if bool(lres.get("claimed_reward", false)):
				_play_sfx(&"heal")
				_burst(position + Vector2(0.0, -8.0), Color(1.0, 0.84, 0.56, 1.0))
				_notify("Kue Madu Bu Wulan: +%d HP, +%d MP, +%d EXP!" % [
					CivicInteriorDatabase.LINAHOME_HEAL_HP,
					CivicInteriorDatabase.LINAHOME_RESTORE_MP,
					CivicInteriorDatabase.LINAHOME_EXP,
				])
			var pages_l: PackedStringArray = lres["pages"] as PackedStringArray
			pages_l.append(_lina_pantry_note(gs))
			_emit_dialogue("Buku Resep & Catatan Lina", pages_l)
		&"cathedral_alms":
			_burst(position + Vector2(0.0, -8.0), Color(1.0, 0.90, 0.56, 1.0))
			_emit_dialogue("Buku Amal Aula Katedral", _cathedral_pages(gs))
	_read_count += 1
	refresh_prompt()


## Halaman tambahan yang berputar di setiap baca ulang, selalu berbeda dari catatan harian
## yang sudah dimuat database (indeks harian + 1 + jumlah baca).
func _rotating_note(label: String, notes: Array[String], gs: GameStateStore) -> String:
	if notes.size() <= 1:
		return ""
	var day_idx: int = posmod(maxi(1, gs.world_day) - 1, notes.size())
	var step: int = 1 + posmod(_read_count, notes.size() - 1)
	return "%s: %s" % [label, notes[posmod(day_idx + step, notes.size())]]


func _lina_pantry_note(gs: GameStateStore) -> String:
	var idx: int = posmod(maxi(1, gs.world_day) - 1 + _read_count, LINA_PANTRY_NOTES.size())
	return LINA_PANTRY_NOTES[idx]


func _cathedral_pages(gs: GameStateStore) -> PackedStringArray:
	var pages: PackedStringArray = PackedStringArray()
	pages.append("Kotak Amal Aula Katedral - Hari %d (%s): Kotak kayu berpita emas ini menampung sumbangan warga dari semua distrik. Sekarung gandum kecil bersandar di sampingnya, menunggu diantar ke Dapur Umum Kota Bawah." % [gs.world_day, gs.day_name()])
	pages.append(CivicInteriorDatabase.cathedral_almsgiving_note(gs))
	pages.append(_rotating_note("Halaman Buku Amal Lainnya", CivicInteriorDatabase.CATHEDRAL_LEDGER_NOTES, gs))
	return pages


static func clean_text(raw: String) -> String:
	return raw.replace(DASH_EN, "-").replace(DASH_EM, "-")


func _emit_dialogue(speaker: String, lines: PackedStringArray) -> void:
	if EventsBus.ref == null:
		return
	var cleaned: PackedStringArray = PackedStringArray()
	for ln: String in lines:
		if not ln.strip_edges().is_empty():
			cleaned.append(clean_text(ln))
	if cleaned.is_empty():
		return
	HitStop.cancel()
	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("civic_%s" % String(activity_kind))
	dlg.speaker_key = clean_text(speaker)
	dlg.line_keys = cleaned
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	EventsBus.ref.dialogue_requested.emit(dlg)


func _notify(msg: String) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(clean_text(msg))


func _play_sfx(sfx_id: StringName) -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(sfx_id)


func _burst(pos: Vector2, col: Color) -> void:
	if owner_rig != null and owner_rig.has_method(&"spawn_civic_burst"):
		owner_rig.call(&"spawn_civic_burst", pos, col)

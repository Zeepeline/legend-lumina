class_name HomeFarm
extends Node2D
## Ladang pinjaman MC di desa: membuat empat FarmBed dari HomeFarmDatabase.
## Juga merangkai catatan kebun (asal benih Pak Darto, lumbung Bu Prapti di Desa Pertanian,
## nasihat Nimas dari Desa Rempah) untuk ditampilkan FarmBed saat petak diperiksa/dirawat.
## Catatan "sekali per sesi" hanya disimpan di memori, TIDAK menyentuh flag save.

const LORE_SPEAKER: String = "Ladang Pinjaman"

## Catatan yang sudah tampil pada sesi bermain ini (tidak ikut tersimpan).
static var _session_notes: Dictionary = {}
static var _last_session_play_sec: float = -1.0
static var _last_session_day: int = -1

var beds: Array[FarmBed] = []


func _ready() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		var play_sec: float = gs.play_time_sec if is_finite(gs.play_time_sec) else 0.0
		if (
			play_sec < 30.0
			or (_last_session_play_sec >= 0.0 and play_sec + 1.0 < _last_session_play_sec)
			or (_last_session_day > 0 and gs.world_day < _last_session_day)
		):
			_session_notes.clear()
		_last_session_play_sec = play_sec
		_last_session_day = gs.world_day
	for i: int in HomeFarmDatabase.bed_count():
		var bed: FarmBed = FarmBed.new()
		bed.name = "FarmBed_%d" % i
		bed.bed_idx = i
		bed.position = HomeFarmDatabase.BED_CENTERS[i]
		add_child(bed)
		beds.append(bed)
	if EventsBus.ref != null:
		if not EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.connect(_on_day_changed)
		if not EventsBus.ref.quest_updated.is_connected(refresh):
			EventsBus.ref.quest_updated.connect(refresh)


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.disconnect(_on_day_changed)
		if EventsBus.ref.quest_updated.is_connected(refresh):
			EventsBus.ref.quest_updated.disconnect(refresh)


func refresh() -> void:
	for bed: FarmBed in beds:
		if bed != null and is_instance_valid(bed):
			bed.refresh()


func _on_day_changed(_day: int, _dow: int) -> void:
	refresh()


## Baris pemeriksaan petak yang sedang tumbuh: sisa hari, tahap tumbuh, watak petak, catatan tanaman.
static func look_lines(gs: GameStateStore, idx: int, days_text: String) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	if not days_text.is_empty():
		lines.append(days_text)
	_append_note(lines, HomeFarmDatabase.growth_note(gs, idx))
	_append_note(lines, HomeFarmDatabase.bed_note(idx))
	if idx >= 0 and idx < HomeFarmDatabase.BED_CROPS.size():
		_append_note(lines, HomeFarmDatabase.crop_note(HomeFarmDatabase.BED_CROPS[idx]))
	return lines


## Catatan yang menyertai pekerjaan kebun, masing-masing hanya sekali per sesi.
## weed  -> pesan Pak Darto + watak petak pertama yang dibersihkan
## plant -> catatan tanaman + asal benih dari lumbung Bu Prapti (sekali per jenis tanaman)
## harvest -> nasihat Nimas untuk tanam berikutnya
static func action_lines(idx: int, action: StringName) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	var key: String = ""
	match action:
		&"weed":
			key = "weed"
			if not _session_notes.has(key):
				_append_note(lines, HomeFarmDatabase.seed_source_note(&"darto"))
				_append_note(lines, HomeFarmDatabase.bed_note(idx))
		&"plant":
			var crop: StringName = HomeFarmDatabase.BED_CROPS[idx] if idx >= 0 and idx < HomeFarmDatabase.BED_CROPS.size() else &""
			key = "plant_%s" % String(crop)
			if not _session_notes.has(key):
				_append_note(lines, HomeFarmDatabase.crop_note(crop))
				if not _session_notes.has("seed_prapti"):
					_append_note(lines, HomeFarmDatabase.seed_source_note(&"prapti"))
		&"harvest":
			key = "harvest"
			if not _session_notes.has(key):
				var h_crop: StringName = HomeFarmDatabase.BED_CROPS[idx] if idx >= 0 and idx < HomeFarmDatabase.BED_CROPS.size() else &""
				_append_note(lines, HomeFarmDatabase.seed_source_note(&"nimas"))
				_append_note(lines, HomeFarmDatabase.economy_synergy_hint(h_crop))
	return lines


## Tandai catatan pekerjaan sudah tampil (dipanggil hanya bila dialog benar-benar dibuka).
static func mark_action_shown(idx: int, action: StringName) -> void:
	match action:
		&"weed":
			_session_notes["weed"] = true
		&"plant":
			var crop: StringName = HomeFarmDatabase.BED_CROPS[idx] if idx >= 0 and idx < HomeFarmDatabase.BED_CROPS.size() else &""
			_session_notes["plant_%s" % String(crop)] = true
			_session_notes["seed_prapti"] = true
		&"harvest":
			_session_notes["harvest"] = true


static func _append_note(lines: PackedStringArray, note: String) -> void:
	var t: String = note.strip_edges()
	if not t.is_empty() and not lines.has(t):
		lines.append(t)

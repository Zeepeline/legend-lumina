class_name HomeFarmDatabase
extends RefCounted
## Data & aturan ladang pinjaman MC di Desa Lumina (empat petak guludan di barat desa).
## Status tersimpan di GameStateStore.flags["home_farm"] = {"0": {"s": BedState, "d": hari_disiram}}.

enum BedState { WILD, CLEARED, TILLED, SEEDED, GROWING }

const FLAG: String = "home_farm"
const BED_SIZE: Vector2 = Vector2(48.0, 36.0)
const CROPS_PER_BED: int = 6
## Titik tengah petak (koordinat lokal peta desa).
const BED_CENTERS: Array[Vector2] = [
	Vector2(76.0, 666.0), Vector2(132.0, 666.0), Vector2(76.0, 714.0), Vector2(132.0, 714.0),
]
const BED_CROPS: Array[StringName] = [&"carrot", &"cabbage", &"cabbage", &"carrot"]
## Umur (hari sejak disiram) saat tanaman masuk tahap tunas, sedang, matang.
const GROWTH_DAYS: Array[int] = [2, 3, 4]

## Catatan kebun untuk tampilan. "note_key" boleh ditambahkan ke lumina.csv kapan saja;
## selama kuncinya belum ada, teks "note" dipakai sebagai cadangan.
const CROP_NOTES: Dictionary = {
	&"carrot": {
		"note_key": "farm_note_carrot",
		"note": "Wortel Lumbung Barat. Benihnya dibawa Pak Darto dari karung cadangan Bu Prapti di Desa Pertanian, dipilih dari umbi paling lurus musim lalu. Wortel suka tanah yang dicangkul dalam. Kalau tanahnya keras, umbinya bengkok seperti jari kedinginan.",
	},
	&"cabbage": {
		"note_key": "farm_note_cabbage",
		"note": "Kol Desa Lumina. Kata Pak Darto, kol itu tanaman paling jujur. Rajin disiram, kepalanya padat. Malas sedikit, daunnya habis dimakan ulat. Bu Rina selalu menunggu panen kol untuk sup hangat di Kedai Daun Emas.",
	},
}

## Asal benih dan nasihat yang menyertainya.
const SEED_SOURCES: Dictionary = {
	&"darto": {
		"name": "Pak Darto",
		"region": &"village",
		"note_key": "farm_seed_darto",
		"note": "Pak Darto meminjamkan empat petak guludan di barat desa beserta segenggam benih. Pesannya cuma satu: tanah yang dipinjam harus dikembalikan lebih subur daripada saat diterima.",
	},
	&"prapti": {
		"name": "Bu Prapti",
		"region": &"desa_pertanian",
		"note_key": "farm_seed_prapti",
		"note": "Benih wortel dan kol berasal dari lumbung putih Bu Prapti di Desa Pertanian. Ia menjaga cadangan benih tujuh ladang seperti menjaga anak sendiri, jadi setiap butir yang sampai ke Desa Lumina sudah ia hitung.",
	},
	&"nimas": {
		"name": "Nimas",
		"region": &"desa_rempah",
		"note_key": "farm_seed_nimas",
		"note": "Nimas dari Desa Rempah menitip pesan untuk para penggarap: tanam selajur serai di ujung guludan supaya ulat kol enggan mampir. Kalau lumut di pagar ladang mendadak pucat tanpa sebab, catat harinya dan kabari dia.",
	},
}

## Watak tiap petak (urutan sama dengan BED_CENTERS).
const BED_NOTES: Array[String] = [
	"Petak barat laut. Bekas guludan lama Pak Darto yang sempat terbengkalai. Rumputnya liat, tapi tanah di bawahnya hitam dan gembur.",
	"Petak timur laut. Paling dulu disapa matahari pagi, jadi tunasnya sering muncul lebih cepat.",
	"Petak barat daya. Tanahnya menahan air lebih lama. Kol betah di sini asal airnya tidak menggenang.",
	"Petak tenggara. Paling dekat jalan setapak, sering dilirik warga yang lewat sambil menyapa.",
]

## Keterangan tahap tumbuh: 0 benih, 1 tunas, 2 sedang, 3 matang.
const GROWTH_NOTES: Array[String] = [
	"Benih baru terkubur. Jaga tanahnya tetap lembap.",
	"Tunas hijau mungil mulai mengintip dari guludan.",
	"Daunnya makin lebar. Sebentar lagi bisa dipanen.",
	"Sudah matang. Panen sebelum didahului ulat.",
]


static func bed_count() -> int:
	return BED_CENTERS.size()


## Catatan hangat tentang tanaman (wortel/kol); "" bila tidak dikenal.
static func crop_note(crop: StringName) -> String:
	var entry: Variant = CROP_NOTES.get(crop, {})
	if not entry is Dictionary or (entry as Dictionary).is_empty():
		return ""
	var d: Dictionary = entry as Dictionary
	return _localized(str(d.get("note_key", "")), str(d.get("note", "")))


## Cerita asal benih: &"darto", &"prapti", atau &"nimas".
static func seed_source_note(source: StringName) -> String:
	var entry: Variant = SEED_SOURCES.get(source, {})
	if not entry is Dictionary or (entry as Dictionary).is_empty():
		return ""
	var d: Dictionary = entry as Dictionary
	return _localized(str(d.get("note_key", "")), str(d.get("note", "")))


static func bed_note(idx: int) -> String:
	if idx < 0 or idx >= BED_NOTES.size():
		return ""
	return BED_NOTES[idx]


## Keterangan tahap tumbuh petak yang sedang ditanami; "" bila belum ditanam.
static func growth_note(gs: GameStateStore, idx: int) -> String:
	if gs == null or idx < 0 or idx >= bed_count() or state_of(gs, idx) != BedState.GROWING:
		return ""
	return GROWTH_NOTES[clampi(growth_of(gs, idx), 0, GROWTH_NOTES.size() - 1)]


## Petunjuk sinergi hasil panen kebun dengan Sup Panen Desa (+ Garam Pesisir), Roti Gandum Lumina (Lumbung Barat), & Pasar Raya Kota Lumina.
static func economy_synergy_hint(crop_id: StringName = &"") -> String:
	var carrot_name: String = ItemDatabase.display_name(&"carrot").replace("\u2013", "-").replace("\u2014", "-")
	var cabbage_name: String = ItemDatabase.display_name(&"cabbage").replace("\u2013", "-").replace("\u2014", "-")
	var salt_name: String = ItemDatabase.display_name(&"sea_salt").replace("\u2013", "-").replace("\u2014", "-")
	var salt_src: String = ItemDatabase.source_hint_for(&"sea_salt").replace("\u2013", "-").replace("\u2014", "-")
	var wheat_name: String = ItemDatabase.display_name(&"wheat_sack").replace("\u2013", "-").replace("\u2014", "-")
	var stew_name: String = _localized("meal_harvest_stew_name", "Sup Panen Desa").replace("\u2013", "-").replace("\u2014", "-")
	var loaf_name: String = _localized("meal_wheat_loaf_name", "Roti Gandum Lumina").replace("\u2013", "-").replace("\u2014", "-")
	var salt_clause: String = ("%s (%s)" % [salt_name, salt_src]) if not salt_src.is_empty() else salt_name
	var lead_crop: String = "%s dan %s" % [carrot_name, cabbage_name]
	if crop_id == &"carrot":
		lead_crop = "%s (bersama %s)" % [carrot_name, cabbage_name]
	elif crop_id == &"cabbage":
		lead_crop = "%s (bersama %s)" % [cabbage_name, carrot_name]
	return "Panen %s dapat dimasak menjadi %s bersama %s di perapian, dipadukan %s dari %s Lumbung Barat, atau dijual ke Pasar Raya Kota Lumina yang selalu membutuhkan sayur segar." % [
		lead_crop,
		stew_name,
		salt_clause,
		loaf_name,
		wheat_name,
	]


static func _localized(key: String, fallback: String) -> String:
	if key.is_empty():
		return fallback
	var text: String = String(TranslationServer.translate(key))
	return fallback if text.is_empty() or text == key else text


## Lahan baru boleh digarap setelah Pak Darto meminjamkannya (Bab 1A hari ke-2).
static func is_open(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	if gs.story_stage == 5:
		return int(gs.flags.get("ch1a_day", 0)) >= 2 and int(gs.flags.get("ch1a_farm_state", 0)) >= 1
	return gs.story_stage > 5


static func state_of(gs: GameStateStore, idx: int) -> BedState:
	if gs == null:
		return BedState.WILD
	return clampi(int(_bed(gs, idx).get("s", BedState.WILD)), BedState.WILD, BedState.GROWING) as BedState


static func _watered_day(gs: GameStateStore, idx: int) -> int:
	if gs == null:
		return 1
	var cur_day: int = maxi(1, gs.world_day)
	var bed_dict: Dictionary = _bed(gs, idx)
	if bed_dict.is_empty():
		return cur_day
	var stored_raw: int = int(bed_dict.get("d", cur_day))
	var clamped_d: int = mini(maxi(1, stored_raw), cur_day)
	if stored_raw > gs.world_day or stored_raw < 1:
		bed_dict["d"] = clamped_d
	return clamped_d


static func days_left(gs: GameStateStore, idx: int) -> int:
	if gs == null:
		return GROWTH_DAYS.back()
	var cur_day: int = maxi(1, gs.world_day)
	var watered_day: int = _watered_day(gs, idx)
	return clampi(GROWTH_DAYS.back() - (cur_day - watered_day), 0, GROWTH_DAYS.back())


## 0 benih, 1 tunas, 2 sedang, 3 matang.
static func growth_of(gs: GameStateStore, idx: int) -> int:
	if gs == null:
		return 0
	if state_of(gs, idx) != BedState.GROWING:
		_watered_day(gs, idx)
		return 0
	var age: int = GROWTH_DAYS.back() - days_left(gs, idx)
	var stage: int = 0
	for need: int in GROWTH_DAYS:
		stage += int(age >= need)
	return stage


static func growth_stage(gs: GameStateStore, idx: int) -> int:
	return growth_of(gs, idx)


## Pekerjaan berikutnya di petak ini; "look" bila tanaman masih tumbuh.
static func next_action(gs: GameStateStore, idx: int) -> StringName:
	match state_of(gs, idx):
		BedState.WILD: return &"weed"
		BedState.CLEARED: return &"hoe"
		BedState.TILLED: return &"plant"
		BedState.SEEDED: return &"water"
	return &"harvest" if growth_of(gs, idx) >= GROWTH_DAYS.size() else &"look"


## Jalankan pekerjaan berikutnya. Mengembalikan nama pekerjaan, "" bila tidak ada yang berubah.
static func apply_next(gs: GameStateStore, idx: int) -> StringName:
	if gs == null or idx < 0 or idx >= bed_count():
		return &""
	var action: StringName = next_action(gs, idx)
	match action:
		&"weed": _store(gs, idx, BedState.CLEARED)
		&"hoe": _store(gs, idx, BedState.TILLED)
		&"plant": _store(gs, idx, BedState.SEEDED)
		&"water": _store(gs, idx, BedState.GROWING)
		&"harvest":
			_store(gs, idx, BedState.TILLED)
			gs.add_item(BED_CROPS[idx], CROPS_PER_BED)
		_: return &""
	return action


## Petak yang sudah ditanam dan disiram.
static func growing_beds(gs: GameStateStore) -> Array[int]:
	var out: Array[int] = []
	for i: int in bed_count():
		if state_of(gs, i) == BedState.GROWING:
			out.append(i)
	return out


static func _bed(gs: GameStateStore, idx: int) -> Dictionary:
	if gs == null:
		return {}
	var all: Variant = gs.flags.get(FLAG, {})
	if not all is Dictionary:
		return {}
	var bed: Variant = (all as Dictionary).get(str(idx), {})
	return bed as Dictionary if bed is Dictionary else {}


static func _store(gs: GameStateStore, idx: int, state: BedState) -> void:
	if gs == null:
		return
	if not gs.flags.get(FLAG) is Dictionary:
		gs.flags[FLAG] = {}
	(gs.flags[FLAG] as Dictionary)[str(idx)] = {"s": int(state), "d": maxi(1, gs.world_day)}

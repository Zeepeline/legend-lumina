class_name AcademyActivitiesDatabase
extends RefCounted
## Data & logika murni aktivitas interaktif harian di Akademi Cahaya Lumina (ala Witchbrook):
## 1) Observatorium Bintang: 7 Rasi Bintang Lumina berputar per day_of_week -> Berkah Bintang harian.
## 2) Rumah Kaca Botani: 3 tahap (kering -> tersiram/otomatis hujan -> mekar hari berikutnya -> panen).
## 3) Kafe Teh Kampus: menu seduhan dinamis sesuai jam & cuaca.
## 4) Praktikum Fokus Lingkaran Rune: latihan mastery jurus & pemulihan MP saat jam kelas.
## Seluruh teks bebas karakter en-dash (U+2013) demi kompatibilitas lumina_pixel.fnt.

const FLAG_ASTRO_ID: String = "astro_blessing_id"
const FLAG_ASTRO_DAY: String = "astro_blessing_day"
const FLAG_GH_STAGE: String = "acad_gh_stage"
const FLAG_GH_WATERED_DAY: String = "acad_gh_watered_day"
const FLAG_GH_RAIN_NOTIFIED_DAY: String = "acad_gh_rain_day"
const FLAG_CAFE_FREE_DAY: String = "acad_cafe_free_day"

const CAFE_PRICE_GOLD: int = 8
const CAFE_HEAL_HP: int = 22
const CAFE_RESTORE_MP: int = 14
const GREENHOUSE_HARVEST_EXP: int = 12
const RUNE_PRACTICE_EXP: int = 12

const DEFAULT_BONUSES: Dictionary = {
	"max_hp": 0,
	"max_mp": 0,
	"atk": 0,
	"def": 0,
	"mag": 0,
	"crit_bonus": 0.0,
	"speed_mult": 1.0,
	"stamina_regen_mult": 1.0,
	"exp_mult": 1.0,
	"gold_mult": 1.0,
}

## 7 Rasi Bintang Lumina (indeks 0..6 = Hari Cahaya .. Hari Pasar).
const CONSTELLATIONS: Array[Dictionary] = [
	{
		"id": &"lantern_dawn",
		"day_of_week": 0,
		"name": "Rasi Lentera Fajar",
		"short": "Lentera",
		"bonus_text": "+2 MAG",
		"lore": "Gugus empat bintang emas berbentuk lentera yang dulu dipakai para penyintas Aurel menentukan titik pendirian Kota Lumina; kini jadi tolok ukur kalibrasi prisma Akademi.",
		"color": Color(1.0, 0.88, 0.46, 1.0),
		"stars": [Vector2(0.0, -9.0), Vector2(-6.0, -1.0), Vector2(6.0, -1.0), Vector2(0.0, 7.0)],
		"edges": [[0, 1], [0, 2], [1, 3], [2, 3]],
		"bonuses": {"mag": 2},
	},
	{
		"id": &"wind_compass",
		"day_of_week": 1,
		"name": "Rasi Kompas Angin",
		"short": "Kompas",
		"bonus_text": "+8% Gerak, +15% Stamina",
		"lore": "Lima bintang terang penuntun kafilah Juragan Mahesa melintasi Padang Angin dan pelaut Nahkoda Pandu saat kabut teluk turun di malam hari.",
		"color": Color(0.58, 0.92, 1.0, 1.0),
		"stars": [Vector2(0.0, -9.0), Vector2(8.0, 0.0), Vector2(0.0, 8.0), Vector2(-8.0, 0.0), Vector2(0.0, 0.0)],
		"edges": [[0, 4], [1, 4], [2, 4], [3, 4], [0, 1]],
		"bonuses": {"speed_mult": 1.08, "stamina_regen_mult": 1.15},
	},
	{
		"id": &"dew_crown",
		"day_of_week": 2,
		"name": "Rasi Mahkota Embun",
		"short": "Embun",
		"bonus_text": "+12 HP, +2 DEF",
		"lore": "Lengkungan bintang biru jernih di atas hulu Sungai Senja; para peneliti herbologi memakainya menandai waktu terbaik memanen lumut lumen tanpa merusak akarnya.",
		"color": Color(0.52, 0.84, 1.0, 1.0),
		"stars": [Vector2(-9.0, 3.0), Vector2(-5.0, -5.0), Vector2(0.0, -7.0), Vector2(5.0, -5.0), Vector2(9.0, 3.0)],
		"edges": [[0, 1], [1, 2], [2, 3], [3, 4]],
		"bonuses": {"max_hp": 12, "def": 2},
	},
	{
		"id": &"lyra_harp",
		"day_of_week": 3,
		"name": "Rasi Lyra",
		"short": "Lyra",
		"bonus_text": "+6 MP, +1 MAG",
		"lore": "Rasi harpa kesayangan para pelajar Akademi Cahaya; pantulannya paling jernih di Kolam Bintang tempat Kinanti dan Nadia sering bertukar catatan malam.",
		"color": Color(0.76, 0.72, 1.0, 1.0),
		"stars": [Vector2(-4.0, -8.0), Vector2(4.0, -7.0), Vector2(-6.0, 2.0), Vector2(5.0, 3.0), Vector2(0.0, 8.0)],
		"edges": [[0, 1], [0, 2], [1, 3], [2, 4], [3, 4]],
		"bonuses": {"max_mp": 6, "mag": 1},
	},
	{
		"id": &"ember_blade",
		"day_of_week": 4,
		"name": "Rasi Bara Purba",
		"short": "Bara",
		"bonus_text": "+2 ATK, +5% Crit",
		"lore": "Garis bintang merah keemasan yang dihormati para penempa senjata, penjaga gerbang, dan pemburu Balai Tapak Senja saat menempuh jalur berbahaya.",
		"color": Color(1.0, 0.70, 0.42, 1.0),
		"stars": [Vector2(7.0, -8.0), Vector2(1.0, -2.0), Vector2(-4.0, 3.0), Vector2(-7.0, 7.0), Vector2(-1.0, 6.0)],
		"edges": [[0, 1], [1, 2], [2, 3], [2, 4]],
		"bonuses": {"atk": 2, "crit_bonus": 0.05},
	},
	{
		"id": &"north_warden",
		"day_of_week": 5,
		"name": "Rasi Penjaga Utara",
		"short": "Utara",
		"bonus_text": "+2 MAG, +15% EXP",
		"lore": "Bintang penunjuk utara di atas Puncak Beku yang dulu menjadi panduan ekspedisi Ordo Penjaga Cahaya; dalam lima tahun terakhir, pendar pantulannya di prisma kota mulai menurun tipis.",
		"color": Color(0.74, 0.88, 1.0, 1.0),
		"stars": [Vector2(0.0, -9.0), Vector2(-6.0, -3.0), Vector2(6.0, -3.0), Vector2(-4.0, 5.0), Vector2(4.0, 5.0), Vector2(0.0, 0.0)],
		"edges": [[0, 1], [0, 2], [1, 3], [2, 4], [0, 5], [3, 5], [4, 5]],
		"bonuses": {"mag": 2, "exp_mult": 1.15},
	},
	{
		"id": &"golden_scales",
		"day_of_week": 6,
		"name": "Rasi Timbangan Emas",
		"short": "Timbangan",
		"bonus_text": "+15% Emas, +10% EXP",
		"lore": "Rasi keseimbangan bagi pedagang, petani lima desa, dan pelajar yang berkumpul pada Hari Pasar - pengingat bahwa angka di buku kas tetap terikat nasib warga.",
		"color": Color(1.0, 0.90, 0.40, 1.0),
		"stars": [Vector2(0.0, -8.0), Vector2(-8.0, -2.0), Vector2(8.0, -2.0), Vector2(-8.0, 5.0), Vector2(8.0, 5.0)],
		"edges": [[0, 1], [0, 2], [1, 3], [2, 4], [1, 2]],
		"bonuses": {"gold_mult": 1.15, "exp_mult": 1.10},
	},
]

const ACADEMY_DISCUSSIONS: Array[Dictionary] = [
	{
		"topic": "Kurva Lentera Sektor Timur",
		"speakers": "Kinanti & Reno",
		"line": "Reno: \"Kinanti, kamu yakin mau bawa tabel selisih tiga peti itu ke depan Rektor Seno?\" Kinanti: \"Kalau kita diam saja menunggu anggaran baru, lentera Kota Bawah bisa padam duluan.\"",
	},
	{
		"topic": "Sampel Lumut Lumen Desa Rempah",
		"speakers": "Nadia & Murid Kebun",
		"line": "Nadia: \"Lihat warna daun kiriman Nimas ini - tepinya keunguan dan terasa dingin.\" Murid Kebun: \"Padahal di Rumah Kaca kita siram teratur. Memang tanah sekitar tambang tua yang berubah.\"",
	},
	{
		"topic": "Pemangkasan Anggaran Prisma",
		"speakers": "Dua Peneliti Senior",
		"line": "Peneliti A: \"Bendahara Dananjaya memangkas dana lensa kita seperempat lagi bulan ini.\" Peneliti B: \"Katanya kas Istana tersedot pengadaan besi dan ransum pasukan Panglima Gandewa.\"",
	},
	{
		"topic": "Arsip Terkunci & Kisah Morgath",
		"speakers": "Pelajar Tahun Ketiga",
		"line": "Pelajar: \"Kabarnya dulu Tetua Bram dari Desa Lumina pernah mengajar di sini bersama Rektor Seno sebelum kasus pengusiran Morgath. Pantas rak sejarah Perang Akar selalu digembok.\"",
	},
	{
		"topic": "Kabar Pelabuhan Benua Timur",
		"speakers": "Asisten Observatorium & Tamu Arsip",
		"line": "Asisten: \"Duta Soraya dari Benua Timur sempat bertanya tentang alat ukur pendar kita. Katanya di seberang lautan, mercusuar mereka sudah lebih dulu meredup.\"",
	},
]


const BRANCH_ACADEMY_FLAG_ORDER: Array[String] = [
	"bm1_pajak_ditinjau_istana",
	"bm1_kuota_kompromi_aktif",
	"bm1_jalur_pangan_terbuka",
	"bm2_kontrak_galih_aktif",
	"bm2_jalur_tikus_disegel",
	"bm2_peti_bertanda_dilacak",
	"bm3_ekologi_pulih_keras",
	"bm3_manifes_timur_terbuka",
	"bm_nota_widya_diam",
	"bm_nota_bratasena_buka",
	"bm_buku_publikasi_terbuka",
	"bm_buku_protokol_terkendali",
	"bm_sendaru_reformasi_cakra",
	"bm_sendaru_pasokan_gandewa",
	"bm_balai_mandiri_koperasi",
	"bm_balai_piagam_garnisun",
	"bm_kuil_rawat_warga",
	"bm_kuil_jaga_katedral",
]

const BRANCH_ACADEMY_NOTES: Dictionary = {
	"bm1_pajak_ditinjau_istana": "Forum Kafe Kampus: Pelajar ekonomi menelaah salinan audit pajak Lumbung Barat yang dikirim Pangeran Cakra sambil membandingkannya dengan data panen tujuh ladang.",
	"bm1_kuota_kompromi_aktif": "Kantin & Ruang Baca: Pasokan roti gandum kampus kembali lancar berkat kuota kompromi Dewan, walau diskusi sore pelajar tetap menyoroti sempitnya margin petani desa.",
	"bm1_jalur_pangan_terbuka": "Catatan Kinanti: Mahasiswa dari keluarga pekerja Kota Bawah lega mendengar tungku Dapur Umum Guru Lestari kembali penuh oleh gandum langsung Desa Pertanian.",
	"bm2_kontrak_galih_aktif": "Catatan Rumah Kaca: Nadia mengingatkan murid botani agar memantau laporan pengumpul liar di pinggiran Hutan Lumina sejak arus angkutan desa selatan kembali ramai.",
	"bm2_jalur_tikus_disegel": "Observatorium Bintang: Penutupan jalan tikus timur oleh Kapten Bratasena membuat pendar lentera sektor selatan lebih stabil saat pengamatan malam hari.",
	"bm2_peti_bertanda_dilacak": "Diskusi Arsip: Terbongkarnya jejak peti kristal bertanda hingga catatan Ibu Kota memicu kajian terbuka soal kaitan kuota bayangan dengan penurunan daya prisma.",
	"bm3_ekologi_pulih_keras": "Rumah Kaca Botani: Sampel lumut lumen kiriman Nimas kembali berpendar cerah setelah panen liar dihentikan, namun laboratorium harus menghemat persediaan tabung kaca.",
	"bm3_manifes_timur_terbuka": "Kajian Lintas Laut: Salinan manifes Benua Timur dari Duta Soraya menjadi bahan kuliah utama minggu ini untuk memetakan gejala redupnya kristal di dua benua.",
	"bm_nota_widya_diam": "Catatan Pengukuran: Kinanti menandai lonjakan getaran singkat pada malam satu peti bercap kuningan lolos dari gerbang, sementara dana rutin kota tetap aman.",
	"bm_nota_bratasena_buka": "Ruang Uji Kristal: Sampel dari peti gelap sitaan Kapten Bratasena diperiksa bersama Rektor Seno dan Kinanti untuk membuktikan ketidakcocokan daftar muatan resmi.",
	"bm_buku_publikasi_terbuka": "Pelataran Medali: Salinan buku data tandingan Kinanti dan Pangeran Cakra dibaca terbuka oleh pengajar dan pelajar; untuk pertama kalinya kurva paku segel dibahas tanpa kunci gembok.",
	"bm_buku_protokol_terkendali": "Protokol Riset: Rektor Seno membatasi akses ruang riset gabungan bersama utusan Benua Timur demi mencegah kepanikan pasar, sementara sebagian murid meneruskan catatan lapangan di luar kelas.",
	"bm_sendaru_reformasi_cakra": "Asrama Pelajar: Reformasi wajib militer sukarela Pangeran Cakra meredakan kecemasan pelajar asal lima desa sehingga kelas praktikum rune kembali dihadiri penuh.",
	"bm_sendaru_pasokan_gandewa": "Catatan Anggaran Kampus: Prioritas pasokan cepat menuju Benteng Sendaru membuat dana penggantian lensa observatorium tetap ketat, namun jalur riset utara lebih aman dikawal.",
	"bm_balai_mandiri_koperasi": "Forum Survei Lapangan: Kemandirian Balai Tapak Senja lewat koperasi lima desa membuat Pengintai Lintang tetap leluasa menyetor data satwa gelisah dari hutan dan ladang ke meja botani Akademi.",
	"bm_balai_piagam_garnisun": "Catatan Ekspedisi Utara: Piagam Garnisun Balai Tapak Senja memperlancar pengawalan peneliti Akademi ke jalur utara berbaja lengkap, walau catatan lapangan dari desa selatan datang lebih jarang.",
	"bm_kuil_rawat_warga": "Bengkel Prisma & Meja Kinanti: Panduan terbuka perawatan lentera dari Pendeta Elian, Pertapa Sura, dan Penjaga Nila membuat lima desa rutin mengirim bacaan pendar sendiri, sementara Rektor Seno memperketat pencatatan agar serpihan tidak bocor ke pemburu liar.",
	"bm_kuil_jaga_katedral": "Ruang Kalibrasi Akademi: Kerja sama penjagaan terpusat Rektor Seno dan Uskup Vaelen menjaga lentera Kota Lumina menyala stabil dan meredam penjarah serpihan, namun tumpukan surat permintaan kuota dari lima desa luar memicu debat sengit di kafe pelajar.",
}


static func _clean_dashes(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


static func _flag_int(v: Variant, fallback: int = 0) -> int:
	if v is int:
		return v as int
	if v is float:
		var fv: float = v as float
		return int(fv) if is_finite(fv) else fallback
	if v is String or v is StringName:
		var s: String = str(v)
		if s.is_valid_int():
			return s.to_int()
		if s.is_valid_float():
			return int(s.to_float())
	return fallback


static func prune_old_flags(gs: Object) -> int:
	if gs == null:
		return 0
	var flags_v: Variant = gs.get(&"flags")
	if not (flags_v is Dictionary):
		return 0
	var flags_dict: Dictionary = flags_v as Dictionary
	if flags_dict.is_empty():
		return 0
	var cur_day: int = maxi(1, _flag_int(gs.get(&"world_day"), 1))
	var keys: Array = flags_dict.keys()
	var stale_keys: Array[Variant] = []
	var erase_astro_id: bool = false
	var has_valid_astro_day: bool = false

	for raw_k: Variant in keys:
		var ks: String = str(raw_k)
		if ks == FLAG_ASTRO_DAY:
			if _flag_int(flags_dict[raw_k], 0) != cur_day:
				stale_keys.append(raw_k)
				erase_astro_id = true
			else:
				has_valid_astro_day = true
		elif ks == FLAG_GH_RAIN_NOTIFIED_DAY or ks == FLAG_CAFE_FREE_DAY:
			if _flag_int(flags_dict[raw_k], 0) != cur_day:
				stale_keys.append(raw_k)
		elif ks.begins_with("acad_rune_") and ks.ends_with("_day"):
			if _flag_int(flags_dict[raw_k], 0) != cur_day:
				stale_keys.append(raw_k)

	if erase_astro_id or not has_valid_astro_day:
		for raw_k2: Variant in keys:
			if str(raw_k2) == FLAG_ASTRO_ID and not stale_keys.has(raw_k2):
				stale_keys.append(raw_k2)

	var gh_stage: int = clampi(_flag_int(flags_dict.get(FLAG_GH_STAGE, flags_dict.get(StringName(FLAG_GH_STAGE), 0)), 0), 0, 2)
	for raw_k3: Variant in keys:
		if str(raw_k3) != FLAG_GH_WATERED_DAY:
			continue
		if gh_stage != 1:
			if not stale_keys.has(raw_k3):
				stale_keys.append(raw_k3)
		else:
			var wday: int = _flag_int(flags_dict[raw_k3], 0)
			if wday > cur_day:
				flags_dict[raw_k3] = (cur_day - 1) if cur_day > 1 else -1

	var removed: int = 0
	for rk: Variant in stale_keys:
		if flags_dict.erase(rk):
			removed += 1
	return removed


## Ringkasan baca-saja pasokan bahan riset & kantin Akademi Cahaya dari WorldEconomySim (bebas U+2013/U+2014).
static func economy_supply_note(gs: Object) -> String:
	if gs == null:
		return ""
	var econ_v: Variant = gs.get(&"economy_sim")
	if not (econ_v is WorldEconomySim):
		return ""
	var econ: WorldEconomySim = econ_v as WorldEconomySim
	var flags_v: Variant = gs.get(&"flags")
	var flags_dict: Dictionary = flags_v as Dictionary if flags_v is Dictionary else {}
	var sand_tag: Dictionary = econ.get_supply_tag(&"desa_pesisir", &"fine_sand", flags_dict)
	var herb_tag: Dictionary = econ.get_supply_tag(&"kakademi", &"herb", flags_dict)
	var honey_tag: Dictionary = econ.get_supply_tag(&"kakademi", &"honey", flags_dict)
	var carrot_lvl: int = econ.get_supply_level(&"kpasar", &"carrot", flags_dict)
	var cabbage_lvl: int = econ.get_supply_level(&"kpasar", &"cabbage", flags_dict)
	var min_veg: int = mini(carrot_lvl, cabbage_lvl)
	var veg_label: String = "lancar" if min_veg >= 0 else ("ketat" if min_veg == -1 else "tersendat")
	var raw_note: String = "Catatan Pasokan Kampus: Pasir halus kuarsa lensa observatorium (%s), stok herba dan madu seduhan (%s/%s), serta kiriman wortel dan kubis kantin kampus berstatus %s." % [
		str(sand_tag.get("short", "Normal")),
		str(herb_tag.get("short", "Normal")),
		str(honey_tag.get("short", "Normal")),
		veg_label,
	]
	return _clean_dashes(raw_note)


static func all_branch_academy_notes(gs: GameStateStore) -> Array[String]:
	var out: Array[String] = []
	if gs == null:
		return out
	for flag_key: String in BRANCH_ACADEMY_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var note: String = str(BRANCH_ACADEMY_NOTES.get(flag_key, ""))
		if not note.is_empty():
			out.append(_clean_dashes(note))
	return out


## Mengembalikan catatan kegiatan/diskusi Akademi Cahaya berdasarkan 18 flag Okta-Quest.
## Mengembalikan "" saat gs == null atau 0 flag cabang aktif.
static func branch_academy_note(gs: GameStateStore) -> String:
	var notes: Array[String] = all_branch_academy_notes(gs)
	if notes.is_empty():
		return ""
	return notes[posmod(maxi(1, gs.world_day) - 1, notes.size())]


static func constellation_for_day(day_of_week: int) -> Dictionary:
	var idx: int = posmod(day_of_week, CONSTELLATIONS.size())
	return CONSTELLATIONS[idx]


static func get_constellation(id: StringName) -> Dictionary:
	for c: Dictionary in CONSTELLATIONS:
		if (c["id"] as StringName) == id:
			return c
	return {}


static func bonuses_for(id: StringName) -> Dictionary:
	var out: Dictionary = DEFAULT_BONUSES.duplicate()
	var c: Dictionary = get_constellation(id)
	if c.is_empty():
		return out
	var b: Dictionary = c.get("bonuses", {}) as Dictionary
	for k: Variant in b.keys():
		out[k] = b[k]
	return out


static func is_observatory_clear_night(hour: float, rain_intensity: float) -> bool:
	if rain_intensity >= 0.25:
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= 18.5 or h < 5.0


static func resolve_greenhouse_stage(gs: GameStateStore, rain_intensity: float, puddle_wetness: float) -> Dictionary:
	if gs == null:
		return {"stage": 0, "auto_watered": false}
	var stage: int = clampi(int(gs.flags.get(FLAG_GH_STAGE, 0)), 0, 2)
	var watered_day: int = int(gs.flags.get(FLAG_GH_WATERED_DAY, 0))
	var auto_watered: bool = false

	if stage == 1 and watered_day != 0 and gs.world_day != watered_day:
		stage = 2
		gs.flags[FLAG_GH_STAGE] = 2
		gs.flags.erase(FLAG_GH_WATERED_DAY)

	if stage == 0 and (rain_intensity >= 0.15 or puddle_wetness >= 0.25):
		stage = 1
		gs.flags[FLAG_GH_STAGE] = 1
		gs.flags[FLAG_GH_WATERED_DAY] = gs.world_day
		if int(gs.flags.get(FLAG_GH_RAIN_NOTIFIED_DAY, 0)) != gs.world_day:
			gs.flags[FLAG_GH_RAIN_NOTIFIED_DAY] = gs.world_day
			auto_watered = true

	return {"stage": stage, "auto_watered": auto_watered}


static func water_greenhouse(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	var cur: int = clampi(int(gs.flags.get(FLAG_GH_STAGE, 0)), 0, 2)
	if cur != 0:
		return false
	gs.flags[FLAG_GH_STAGE] = 1
	gs.flags[FLAG_GH_WATERED_DAY] = gs.world_day
	return true


static func harvest_greenhouse(gs: GameStateStore) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var cur: int = clampi(int(gs.flags.get(FLAG_GH_STAGE, 0)), 0, 2)
	if cur < 2:
		return {"ok": false}
	var main_item: StringName = &"ether" if (gs.world_day % 2 == 1) else &"potion"
	gs.add_item(main_item, 1)
	gs.add_item(&"honey", 1)
	gs.grant_rewards(GREENHOUSE_HARVEST_EXP, 0)
	gs.record_env_action("env_herbs_picked", 1)
	gs.flags[FLAG_GH_STAGE] = 0
	gs.flags.erase(FLAG_GH_WATERED_DAY)
	return {
		"ok": true,
		"items": [main_item, &"honey"],
		"exp": GREENHOUSE_HARVEST_EXP,
	}


static func cafe_menu_for(hour: float, rain_intensity: float, gs: GameStateStore) -> Dictionary:
	var h: float = fposmod(hour, 24.0)
	var tea_name: String = "Teh Mint Sungai Senja"
	var flavor: String = "Seduhan daun mint segar racikan kiriman Nimas dari Desa Rempah; di meja sebelah, dua pelajar sedang memperdebatkan kurva pendar lentera kota."
	if rain_intensity >= 0.10:
		tea_name = "Teh Jahe Madu Gerimis"
		flavor = "Aroma jahe hangat dan madu hutan mengusir dinginnya rintik hujan sambil menemani peneliti yang menunggu awan menipis di Observatorium."
	elif h >= 16.0:
		tea_name = "Teh Chamomile Senja"
		flavor = "Seduhan kelopak senja menenangkan pikiran seusai jam praktikum; Kinanti sering duduk di bangku pojok mencocokkan catatan lapangan di jam ini."
	var is_weekend_or_star: bool = gs != null and ((not gs.is_academy_study_day()) or gs.day_of_week() == 5)
	var free_available: bool = is_weekend_or_star and gs != null and int(gs.flags.get(FLAG_CAFE_FREE_DAY, 0)) != gs.world_day
	var cost: int = 0 if free_available else CAFE_PRICE_GOLD
	return {
		"name": tea_name,
		"flavor": flavor,
		"cost": cost,
		"is_free_perk": free_available,
		"heal_hp": CAFE_HEAL_HP,
		"restore_mp": CAFE_RESTORE_MP,
	}


static func campus_discussion_for(gs: GameStateStore, hour: float, weather_mode: StringName, index: int = 0) -> Dictionary:
	var day_num: int = gs.world_day if gs != null else 1
	var h_slot: int = int(floor(fposmod(hour, 24.0) / 6.0))
	var spec: Dictionary = (ACADEMY_DISCUSSIONS[posmod(day_num - 1 + h_slot + absi(index), ACADEMY_DISCUSSIONS.size())] as Dictionary).duplicate()
	if weather_mode == &"rain":
		spec["line"] = "%s (Mereka memelankan suara di bawah beranda beratap kaca saat hujan turun.)" % str(spec.get("line", ""))
	return spec


static func greenhouse_botanical_note(stage: int, rain_intensity: float) -> String:
	if stage <= 0:
		return "Pot herba embun dan lumut lumen uji tampak kering; air hujan atau siraman gembor biru akan menjaga akarnya tetap hangat."
	if stage == 1:
		return "Embun hujan menjaga daun herba tetap segar, berbanding terbalik dengan sampel pucat yang ditemukan Nimas di dekat tanah bekas galian kristal." if rain_intensity >= 0.15 else "Tunas herba embun tumbuh stabil di bawah kubah kaca; catatan Nadia mengingatkan agar tidak mencampurnya dengan tanah tambang yang dingin."
	return "Bunga herba embun mekar penuh siap dipanen - sebagian sarinya biasa disisihkan untuk Klinik Perawat Kenanga dan peramu Desa Rempah."


static func rune_practice_flag(rune_id: StringName) -> String:
	return "acad_rune_%s_day" % String(rune_id)


static func can_practice_rune(gs: GameStateStore, rune_id: StringName, hour: float, rain_intensity: float) -> bool:
	if gs == null:
		return false
	if AcademyAtmosphereRig.practice_rune_alpha(hour, gs.is_academy_study_day(), rain_intensity) < 0.25:
		return false
	return int(gs.flags.get(rune_practice_flag(rune_id), 0)) != gs.world_day


static func complete_rune_practice(gs: GameStateStore, rune_id: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var fk: String = rune_practice_flag(rune_id)
	if int(gs.flags.get(fk, 0)) == gs.world_day:
		return {"ok": false}
	gs.flags[fk] = gs.world_day
	var sk_id: StringName = gs.active_skill_id if gs.active_skill_id != &"" else &"fire"
	gs.restore_mp(gs.total_max_mp())
	gs.grant_rewards(RUNE_PRACTICE_EXP, 0)
	gs.record_skill_use(sk_id)
	var uses_after: int = gs.record_skill_use(sk_id)
	return {
		"ok": true,
		"skill_id": sk_id,
		"uses_after": uses_after,
		"exp": RUNE_PRACTICE_EXP,
	}

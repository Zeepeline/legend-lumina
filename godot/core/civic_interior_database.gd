class_name CivicInteriorDatabase
extends RefCounted
## Data & logika murni storytelling serta aktivitas harian 4 interior:
## - clinic_kitchen: Lemari Ramuan Klinik & tonik herbal Perawat Sari (1x/hari)
## - balai_dewan: Papan Maklumat & Kas Kota dinamis (Hari Pasar & bos diamankan)
## - garnisun_hall: Papan Latihan Garnisun & peregangan prajurit (1x/hari)
## - linahome: Buku Resep & Catatan Lina + kue hangat Bu Wulan (1x/hari)
## Seluruh teks bebas karakter en-dash (U+2013) demi kompatibilitas lumina_pixel.fnt.

const FLAG_CLINIC_TONIC_DAY: String = "civic_clinic_tonic_day"
const FLAG_COUNCIL_DECREE_READ: String = "civic_council_decree_read"
const FLAG_GARRISON_DRILL_DAY: String = "civic_garrison_drill_day"
const FLAG_LINAHOME_CAKE_DAY: String = "civic_linahome_cake_day"

const CLINIC_HEAL_HP: int = 20
const CLINIC_RESTORE_MP: int = 10
const CLINIC_EXP: int = 8

const COUNCIL_FIRST_EXP: int = 8

const GARRISON_HEAL_HP: int = 15
const GARRISON_EXP: int = 8

const LINAHOME_HEAL_HP: int = 18
const LINAHOME_RESTORE_MP: int = 8
const LINAHOME_EXP: int = 6

const BOSS_KEYS: Array[String] = [
	"boss_forest",
	"boss_golemk",
	"boss_swamp",
	"boss_ice",
	"boss_lake",
]


static func can_claim_clinic_tonic(gs: GameStateStore) -> bool:
	return gs != null and int(gs.flags.get(FLAG_CLINIC_TONIC_DAY, 0)) != gs.world_day


static func inspect_clinic_cabinet(gs: GameStateStore, weather_mode: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var weather_note: String = "Musim hujan meningkatkan keluhan masuk angin; Perawat Sari merebus jahe dan daun mint sejak subuh." if weather_mode == &"rain" else "Udara cerah hari ini membuat ramuan kering di rak Klinik tetap harum dan siap diracik."
	var claimed_today: bool = can_claim_clinic_tonic(gs)
	if claimed_today:
		gs.flags[FLAG_CLINIC_TONIC_DAY] = gs.world_day
		gs.clear_all_statuses()
		gs.heal_player(CLINIC_HEAL_HP)
		gs.restore_mp(CLINIC_RESTORE_MP)
		gs.grant_rewards(CLINIC_EXP, 0)
	return {
		"ok": true,
		"claimed_reward": claimed_today,
		"pages": PackedStringArray([
			"Catatan Kesehatan Klinik Kota Lumina - Hari %d (%s): %s" % [gs.world_day, gs.day_name(), weather_note],
			("Perawat Sari menyodorkan gelas tonik herbal hangat (status bersih, +%d HP, +%d MP, +%d EXP)!" % [CLINIC_HEAL_HP, CLINIC_RESTORE_MP, CLINIC_EXP]) if claimed_today else "Persediaan tonik harianmu sudah diminum. Kembalilah esok bila tubuh terasa lelah.",
		]),
	}


static func count_secured_bosses(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	var c: int = 0
	for k: String in BOSS_KEYS:
		if bool(gs.flags.get(k, false)):
			c += 1
	return c


static func read_council_decree(gs: GameStateStore) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var bosses: int = count_secured_bosses(gs)
	var market_txt: String = "Hari Pasar berlangsung meriah! Pajak lapak sementara diringankan demi pedagang kecil." if gs.is_market_day() else "Hari kerja rutin dewan - kas kota dialokasikan untuk perawatan lentera gerbang dan jembatan."
	var safety_txt: String = ""
	if bosses == 0:
		safety_txt = "Jalur luar kota masih berstatus waspada; para penjelajah diimbau membawa ramuan."
	elif bosses < 3:
		safety_txt = "%d wilayah berbahaya telah diamankan sehingga arus kafilah pangan mulai stabil." % bosses
	else:
		safety_txt = "%d ancaman besar Benua Lumina telah diredam! Dewan mencatat nama %s dengan hormat." % [bosses, gs.player_name]

	var first_time: bool = not bool(gs.flags.get(FLAG_COUNCIL_DECREE_READ, false))
	if first_time:
		gs.flags[FLAG_COUNCIL_DECREE_READ] = true
		gs.grant_rewards(COUNCIL_FIRST_EXP, 0)
	return {
		"ok": true,
		"first_read": first_time,
		"bosses_secured": bosses,
		"pages": PackedStringArray([
			"Maklumat Balai Dewan Kota Lumina - Hari %d (%s): %s" % [gs.world_day, gs.day_name(), market_txt],
			"Laporan Keamanan & Wilayah (%d lokasi tercatat): %s%s" % [
				gs.visited_maps.size(),
				safety_txt,
				(" (+%d EXP)" % COUNCIL_FIRST_EXP) if first_time else "",
			],
		]),
	}


static func can_claim_garrison_drill(gs: GameStateStore) -> bool:
	return gs != null and int(gs.flags.get(FLAG_GARRISON_DRILL_DAY, 0)) != gs.world_day


static func inspect_garrison_board(gs: GameStateStore, hour: float, weather_mode: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var h: float = fposmod(hour, 24.0)
	var shift_txt: String = ""
	if h >= 18.0 or h < 6.0:
		shift_txt = "Regu malam Sersan Bima berjaga ganda di Gerbang Seribu Lentera hingga fajar."
	elif weather_mode == &"rain":
		shift_txt = "Patroli gerimis Kapten Bratasena menyisir jalan batu utama dan pintu tambang barat."
	else:
		shift_txt = "Patroli siang Kapten Bratasena & Sersan Bima memantau gerbang selatan dan alun-alun pasar."
	var claimed_today: bool = can_claim_garrison_drill(gs)
	if claimed_today:
		gs.flags[FLAG_GARRISON_DRILL_DAY] = gs.world_day
		gs.stamina = gs.max_stamina
		gs.heal_player(GARRISON_HEAL_HP)
		gs.grant_rewards(GARRISON_EXP, 0)
	return {
		"ok": true,
		"claimed_reward": claimed_today,
		"pages": PackedStringArray([
			"Papan Jadwal & Latihan Garnisun - Hari %d (%s): %s" % [gs.world_day, gs.day_name(), shift_txt],
			("Kamu mengikuti peregangan disiplin prajurit (Stamina penuh, +%d HP, +%d EXP)!" % [GARRISON_HEAL_HP, GARRISON_EXP]) if claimed_today else "Peregangan latihan hari ini sudah selesai. Jaga kuda-kuda saat bertarung!",
		]),
	}


static func can_claim_linahome_cake(gs: GameStateStore) -> bool:
	return gs != null and int(gs.flags.get(FLAG_LINAHOME_CAKE_DAY, 0)) != gs.world_day


static func read_lina_notes(gs: GameStateStore) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var note_txt: String = ""
	if gs.story_stage <= 0:
		note_txt = "Catatan Lina: \"Resep kue madu Ibu selalu bikin semangat sebelum pergi ke Hutan Lumina bersama Arka!\""
	elif gs.story_stage <= 2:
		note_txt = "Catatan Lina: \"Perjalanan kami makin jauh menuju Kota Lumina. Aku menandai bumbu hangat untuk bekal di jalan!\""
	else:
		note_txt = "Catatan Lina: \"Walau benua penuh tantangan, meja makan hangat di Desa Lumina akan selalu jadi rumah untuk pulang.\""
	var claimed_today: bool = can_claim_linahome_cake(gs)
	if claimed_today:
		gs.flags[FLAG_LINAHOME_CAKE_DAY] = gs.world_day
		gs.heal_player(LINAHOME_HEAL_HP)
		gs.restore_mp(LINAHOME_RESTORE_MP)
		gs.grant_rewards(LINAHOME_EXP, 0)
	return {
		"ok": true,
		"claimed_reward": claimed_today,
		"pages": PackedStringArray([
			"Buku Resep & Catatan Lina - %s" % note_txt,
			("Bu Wulan menyuguhkan sepotong kue madu hangat (+%d HP, +%d MP, +%d EXP)!" % [LINAHOME_HEAL_HP, LINAHOME_RESTORE_MP, LINAHOME_EXP]) if claimed_today else "Aroma teh dan kue madu di meja rumah Lina terasa sangat menenangkan.",
		]),
	}

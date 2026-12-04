class_name InteriorStoryDatabase
extends RefCounted
## Data & logika murni Environmental Storytelling & Ritual Interaktif untuk 5 interior utama:
## inn, kinn, temple, cathedral_hall, & elderhome.
## Seluruh teks bebas karakter en-dash (U+2013) demi kompatibilitas lumina_pixel.fnt.

const FLAG_CANDLES_TOTAL: String = "sanctuary_candles_lit"
const FLAG_ELDER_MAP_READ: String = "elder_map_studied"
const SOUP_EXP_REWARD: int = 8
const CANDLE_EXP_REWARD: int = 10
const ELDER_MAP_FIRST_EXP: int = 6

const GUESTBOOK_ENTRIES: Dictionary = {
	&"inn": [
		{"guest": "Budi (Kurir Desa)", "note": "Sup jamur Bu Rina selalu jadi alasan terbaik mampir sebelum mengirim surat ke kota."},
		{"guest": "Lina", "note": "Hujan malam di Desa Lumina paling enak didengarkan sambil minum teh hangat di sini."},
		{"guest": "Taro (Pengelana)", "note": "Kasur penginapan ini jauh lebih empuk daripada batu Gua Batu. Akan kembali lagi!"},
		{"guest": "Pak Darto", "note": "Hasil panen pekan ini melimpah. Terima kasih atas kopi pagi yang harum, Bu Rina."},
		{"guest": "Nadia (Pelajar)", "note": "Singgah sebentar sepulang mencari sampel herba di pinggir Hutan Lumina."},
		{"guest": "Sinta (Pedagang)", "note": "Menitipkan dua keranjang gandum sebelum berangkat pagi-pagi menuju Pasar Lumina."},
		{"guest": "Reno (Sarjana)", "note": "Suasana desa yang tenang membuat catatan astronomiku selesai dua kali lebih cepat."},
	],
	&"kinn": [
		{"guest": "Sinta (Pedagang)", "note": "Ramai sekali menjelang Hari Pasar! Kamar lantai atas penuh pedagang dari timur."},
		{"guest": "Bima (Kurir Kota)", "note": "Sup rempah Bu Laras langsung menghilangkan penat setelah lari dari Gerbang Timur."},
		{"guest": "Nadia (Pelajar)", "note": "Malam ini langit cerah di Observatorium, tapi mampir makan hangat dulu di sini."},
		{"guest": "Taro (Pengelana)", "note": "Mendengar kabar dari nelayan bahwa ikan besar sering muncul di Danau Cermin fajar hari."},
		{"guest": "Reno (Sarjana)", "note": "Lampu-lampu jalan Pasar Lumina tampak indah dari jendela penginapan malam ini."},
		{"guest": "Warga Permukiman", "note": "Musik hangat penginapan kota selalu bikin betah berbincang sampai larut."},
		{"guest": "Prajurit Gerbang", "note": "Lepas tugas jaga malam - tidak ada yang mengalahkan semangkuk sup rempah panas!"},
	],
}

const SANCTUARY_PRAYERS: Array[String] = [
	"Nyala lilin kecil menari tenang, membawa doa kedamaian bagi seluruh Benua Lumina.",
	"Cahaya lembut lilin doa menyatu dengan kilau Kristal, menenangkan setiap luka dan lelah.",
	"Semoga langkah para penjaga dan pengelana selalu diterangi di tengah hujan maupun gelap.",
	"Api doa menyala hangat sepanjang hari ini sebagai tanda syukur dan keteguhan hati.",
]


static func soup_flag(room_id: StringName) -> String:
	return "inn_soup_day_%s" % String(room_id)


static func candle_flag(room_id: StringName) -> String:
	return "sanctuary_candle_day_%s" % String(room_id)


static func guestbook_pages(room_id: StringName, gs: GameStateStore, weather_mode: StringName, read_idx: int) -> PackedStringArray:
	var pool: Array = GUESTBOOK_ENTRIES.get(room_id, GUESTBOOK_ENTRIES[&"inn"]) as Array
	var day_num: int = gs.world_day if gs != null else 1
	var day_lbl: String = gs.day_name() if gs != null else "Hari Cahaya"
	var base: int = (maxi(1, day_num) - 1 + absi(read_idx)) % pool.size()
	var e1: Dictionary = pool[base] as Dictionary
	var e2: Dictionary = pool[(base + 2) % pool.size()] as Dictionary
	var title: String = "Buku Tamu Penginapan Desa" if room_id == &"inn" else "Buku Tamu Penginapan Kota"
	var pages: PackedStringArray = PackedStringArray()
	pages.append("%s - Hari %d (%s): %s menulis: \"%s\"" % [
		title, day_num, day_lbl, str(e1["guest"]), str(e1["note"]),
	])
	pages.append("Halaman Berikutnya - %s menulis: \"%s\"" % [
		str(e2["guest"]), str(e2["note"]),
	])
	if weather_mode == &"rain":
		pages.append("Catatan Meja Depan: Hari sedang hujan - handuk kering dan perapian siap menghangatkan setiap tamu.")
	elif gs != null and gs.is_market_day():
		pages.append("Catatan Meja Depan: Selamat Hari Pasar! Banyak tamu dari desa dan kota singgah hari ini.")
	return pages


static func soup_spec(room_id: StringName, gs: GameStateStore) -> Dictionary:
	var is_city: bool = room_id == &"kinn"
	var base_cost: int = 12 if is_city else 8
	var is_low_hp_free: bool = false
	if not is_city and gs != null and gs.total_max_hp() > 0:
		if float(gs.hp) < float(gs.total_max_hp()) * 0.5:
			is_low_hp_free = true
	return {
		"name": "Sup Rempah Kota" if is_city else "Sup Jamur Desa",
		"cost": 0 if is_low_hp_free else base_cost,
		"is_low_hp_free": is_low_hp_free,
		"desc": "Kaldu rempah harum khas dapur Bu Laras yang memulihkan tenaga sepenuhnya." if is_city else "Sup jamur hutan hangat buatan Bu Rina yang menyegarkan badan seketika.",
	}


static func can_order_soup(room_id: StringName, gs: GameStateStore) -> bool:
	if gs == null:
		return false
	return int(gs.flags.get(soup_flag(room_id), 0)) != gs.world_day


static func order_inn_soup(room_id: StringName, gs: GameStateStore) -> Dictionary:
	if gs == null or not can_order_soup(room_id, gs):
		return {"ok": false, "reason": "already_eaten"}
	var sp: Dictionary = soup_spec(room_id, gs)
	var cost: int = int(sp["cost"])
	if cost > 0 and gs.gold < cost:
		return {"ok": false, "reason": "no_gold", "cost": cost, "name": str(sp["name"])}
	if cost > 0:
		gs.gold = maxi(0, gs.gold - cost)
	gs.flags[soup_flag(room_id)] = gs.world_day
	gs.clear_all_statuses()
	gs.heal_player(gs.total_max_hp())
	gs.restore_mp(gs.total_max_mp())
	gs.stamina = gs.max_stamina
	gs.grant_rewards(SOUP_EXP_REWARD, 0)
	return {
		"ok": true,
		"name": str(sp["name"]),
		"desc": str(sp["desc"]),
		"cost": cost,
		"is_low_hp_free": bool(sp["is_low_hp_free"]),
		"exp": SOUP_EXP_REWARD,
	}


static func are_sanctuary_candles_lit(room_id: StringName, gs: GameStateStore) -> bool:
	if gs == null:
		return false
	return int(gs.flags.get(candle_flag(room_id), 0)) == gs.world_day


static func light_sanctuary_candles(room_id: StringName, gs: GameStateStore) -> Dictionary:
	if gs == null:
		return {"ok": false}
	if are_sanctuary_candles_lit(room_id, gs):
		return {"ok": false, "already_lit": true}
	gs.flags[candle_flag(room_id)] = gs.world_day
	var total: int = int(gs.flags.get(FLAG_CANDLES_TOTAL, 0)) + 1
	gs.flags[FLAG_CANDLES_TOTAL] = total
	gs.clear_all_statuses()
	gs.heal_player(35)
	gs.restore_mp(gs.total_max_mp())
	gs.grant_rewards(CANDLE_EXP_REWARD, 0)
	return {
		"ok": true,
		"total_lit": total,
		"prayer": SANCTUARY_PRAYERS[(total - 1) % SANCTUARY_PRAYERS.size()],
		"exp": CANDLE_EXP_REWARD,
	}


static func count_defeated_major_bosses(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	var c: int = 0
	if bool(gs.flags.get("boss_slaver_captain", false)) or bool(gs.flags.get("boss_goblin_king", false)) or bool(gs.flags.get("boss_gking", false)):
		c += 1
	for f: String in ["boss_golemk", "boss_witch", "boss_kryos"]:
		if bool(gs.flags.get(f, false)):
			c += 1
	return c


static func chronicle_pages(gs: GameStateStore) -> PackedStringArray:
	var day_num: int = gs.world_day if gs != null else 1
	var day_lbl: String = gs.day_name() if gs != null else "Hari Cahaya"
	var visited_cnt: int = gs.visited_maps.size() if gs != null else 1
	var bosses: int = count_defeated_major_bosses(gs)
	var lanterns: int = int(gs.flags.get(MarketFestivalDatabase.FLAG_LANTERNS_RELEASED, 0)) if gs != null else 0
	var candles: int = int(gs.flags.get(FLAG_CANDLES_TOTAL, 0)) if gs != null else 0
	var pname: String = gs.player_name if gs != null else "Arka"
	var pages: PackedStringArray = PackedStringArray()
	pages.append("Prasasti Kronik Cahaya - Hari %d (%s): %s telah menjejak %d wilayah dan meredakan %d ancaman besar Benua Lumina." % [
		day_num, day_lbl, pname, visited_cnt, bosses,
	])
	pages.append("Jejak Doa & Perayaan: %d kali Lilin Doa dinyalakan di tempat suci, serta %d Lentera Langit telah dilepas pada Hari Pasar." % [
		candles, lanterns,
	])
	return pages


static func elder_map_pages(gs: GameStateStore) -> PackedStringArray:
	var forest_safe: bool = gs != null and (bool(gs.flags.get("boss_slaver_captain", false)) or bool(gs.flags.get("boss_goblin_king", false)) or bool(gs.flags.get("boss_gking", false)))
	var cave_safe: bool = gs != null and bool(gs.flags.get("boss_golemk", false))
	var swamp_safe: bool = gs != null and bool(gs.flags.get("boss_witch", false))
	var snow_safe: bool = gs != null and bool(gs.flags.get("boss_kryos", false))
	var pages: PackedStringArray = PackedStringArray()
	pages.append("Peta Ekspedisi Tetua Bram - Status Keamanan Benua: Hutan Dalam (%s), Gua Batu (%s), Rawa Senja (%s), Puncak Beku (%s)." % [
		"Tenang" if forest_safe else "Waspada",
		"Tenang" if cave_safe else "Waspada",
		"Tenang" if swamp_safe else "Waspada",
		"Tenang" if snow_safe else "Waspada",
	])
	var next_tip: String = "Seluruh penjuru benua mulai damai - luangkan waktu mengunjungi Akademi, Danau Cermin, dan Hari Pasar!"
	if not forest_safe:
		next_tip = "Catatan Tetua: Ikuti jalur timur dari Desa Lumina menuju Hutan Dalam dan selalu siapkan ramuan."
	elif not cave_safe:
		next_tip = "Catatan Tetua: Gema dari Gua Batu di utara Sungai Senja perlu diperiksa dengan senjata tertempa."
	elif not swamp_safe:
		next_tip = "Catatan Tetua: Kabut di Rawa Senja tebal - bawa penawar racun sebelum melangkah jauh."
	elif not snow_safe:
		next_tip = "Catatan Tetua: Badai salju Puncak Beku di utara menanti - siapkan zirah hangat dan Berkah Bintang."
	pages.append(next_tip)
	return pages

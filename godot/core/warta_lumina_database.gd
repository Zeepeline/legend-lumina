class_name WartaLuminaDatabase
extends RefCounted
## Edisi harian Warta Lumina (terinspirasi The Witchbrook Oracle):
## Berita papan pengumuman yang otomatis berubah mengikuti hari (siklus 7 hari Lumina),
## cuaca saat ini, distrik papan berada, dan progres cerita/bos yang telah ditaklukkan.

const DISTRICT_BULLETINS: Dictionary = {
	&"board_village": [
		"Panen wortel & gandum Desa Lumina melimpah; Bu Sari menyiapkan stok bekal segar di lapak alun-alun.",
		"Karavan kafilah desa-kota berangkat rutin melintasi Jalan Raya Lama sepanjang siang hari.",
		"Penginapan Desa Lumina ramai hangat tiap malam — warga berkumpul menikmati teh dan cerita petualang.",
	],
	&"board_market": [
		"Oven Toko Roti Pasar Lumina menyala sejak subuh memakai gandum kiriman Desa Kincir.",
		"Balai Lelang Juru Lelang Bastian membuka penawaran artefak langka pukul 08:00-18:00 setiap hari biasa.",
		"Serikat dagang mengingatkan pedagang menutup lapak dengan terpal rapi saat pukul 20:00 tiba.",
	],
	&"board_city": [
		"Garnisun Gerbang Seribu Lentera melaporkan jalur kereta niaga kota dalam kondisi tertib.",
		"Pelancong dari arah Padang Angin diimbau menambat kereta di pos kafilah timur gerbang.",
		"Lentera jalan Kota Lumina kini menyala otomatis lebih awal ketika awan hujan menggelayut.",
	],
	&"board_dewan": [
		"Balai Dewan Permukiman membuka layanan catatan warga dari pagi hingga sore hari.",
		"Taman Timur dan pelataran Katedral Cahaya menjadi tempat teduh favorit warga saat gerimis turun.",
		"Dewan Kota mengapresiasi ketertiban warga selama pekan ini.",
	],
	&"board_academy": [
		"Jadwal Kuliah Akademi Lumina: Kelas mantra pagi pukul 08:00, praktikum siang pukul 12:00, dan kajian sore pukul 16:00.",
		"Perpustakaan & Arsip Cahaya menerima peminjaman gulungan mantra hingga pukul 21:30.",
		"Kebun Herbal Barat melaporkan bunga mana tumbuh subur — murid dilarang memetik tanpa izin pembimbing.",
	],
}

const MARKET_DAY_HEADLINES: Dictionary = {
	&"board_village": "EDISI KHUSUS HARI PASAR: Pak Darto membawa hasil kebun segar ke alun-alun & lapak desa ramai sejak pagi!",
	&"board_market": "EDISI KHUSUS HARI PASAR: Lelang akbar Juru Lelang Bastian buka pukul 07:00-20:00 - seluruh lapak memasang panji perayaan!",
	&"board_city": "EDISI KHUSUS HARI PASAR: Arus kafilah dan pengunjung memadati Gerbang Kota menuju Pasar Lumina.",
	&"board_dewan": "EDISI KHUSUS HARI PASAR: Warga Permukiman berbondong-bondong meramaikan alun-alun & Pasar Lumina.",
	&"board_academy": "EDISI KHUSUS HARI PASAR: Guru Tua membuka forum diskusi sihir terbuka di Plaza Medali — murid libur kuliah rutin!",
}


static func headline_for(board_id: StringName, gs: GameStateStore, weather_mode: StringName = &"clear") -> Dictionary:
	var day_num: int = gs.world_day if gs != null else 1
	var dow: int = gs.day_of_week() if gs != null else 0
	var day_label: String = gs.day_name() if gs != null else "Hari Cahaya"
	var edition: String = "Warta Lumina · Hari ke-%d (%s)" % [day_num, day_label]

	var headline: String = ""
	if gs != null and gs.is_market_day():
		headline = str(MARKET_DAY_HEADLINES.get(board_id, MARKET_DAY_HEADLINES[&"board_market"]))
	elif board_id == &"board_academy" and gs != null and not gs.is_academy_study_day():
		headline = "Akhir Pekan Akademi (%s): Tidak ada jam kuliah wajib — murid bersantai di kafe kampus & Kolam Bintang." % day_label
	else:
		var world_news: Array[String] = _world_progress_news(gs)
		var local_list: Array = DISTRICT_BULLETINS.get(board_id, DISTRICT_BULLETINS[&"board_village"]) as Array
		var combined: Array[String] = []
		for wn: String in world_news:
			combined.append(wn)
		for ln: Variant in local_list:
			combined.append(str(ln))
		if not combined.is_empty():
			var idx: int = posmod(day_num - 1 + absi(String(board_id).hash()) % 3, combined.size())
			headline = combined[idx]

	var weather_note: String = "Prakiraan Cuaca: Cerah bersahabat untuk bepergian."
	if weather_mode == &"rain":
		weather_note = "Prakiraan Cuaca: Hujan turun — siapkan payung atau berteduh di beranda & paviliun."
	elif weather_mode == &"snow":
		weather_note = "Prakiraan Cuaca: Salju dingin menyelimuti utara — kenakan pakaian hangat."
	elif dow == 5:
		weather_note = "Info Pekan: Besok adalah Hari Pasar Lumina! Siapkan koin dan daftar belanjamu."

	return {
		"edition": edition,
		"headline": headline,
		"weather_note": weather_note,
	}


static func _world_progress_news(gs: GameStateStore) -> Array[String]:
	var list: Array[String] = []
	if gs == null:
		return list
	if bool(gs.flags.get("boss_witch", false)):
		list.append("Kabar Benua: Kabut gelap Rawa Senja mereda sejak Penyihir Rawa ditaklukkan!")
	if bool(gs.flags.get("boss_kryos", false)):
		list.append("Kabar Benua: Badai salju Puncak Beku melunak — angin utara kembali tenang.")
	if bool(gs.flags.get("snow_braziers_blessed", false)):
		list.append("Kabar Benua: Obor-obor kuno Celah Tulang Naga kembali menyala — jalur pendakian Puncak Beku kini terang!")
	if bool(gs.flags.get("meadow_chimes_harmonized", false)):
		list.append("Kabar Benua: Lonceng Angin Desa Kincir kembali berdenting selaras — panen gandum Padang Angin melimpah!")
	if GuildCommissionDatabase.completed_total(gs) >= 3:
		list.append("Kabar Serikat: Pengiriman komoditas warga lintas pos meningkat pesat berkat giatnya para pengelana!")
	if bool(gs.flags.get("lake_lanterns_blessed", false)):
		list.append("Kabar Benua: Lentera Cermin Suci kembali berkilau tenang di tepian Danau Cermin!")
	if bool(gs.flags.get("swamp_wards_purified", false)):
		list.append("Kabar Benua: Totem Segel Pemurnian Rawa Senja aktif kembali - udara tenggara kian bersih!")
	if int(gs.flags.get("env_traps_harvested", 0)) >= 1 or AnglerGuildDatabase.completed_orders(gs) >= 2:
		list.append("Kabar Niaga: Tangkapan ikan Sungai Senja menuju rumah garam Desa Muara kembali melimpah!")
	if bool(gs.flags.get("boss_slaver_captain", false)) or bool(gs.flags.get("boss_goblin_king", false)):
		list.append("Kabar Benua: Jalur Hutan Lumina jauh lebih aman bagi kafilah dan pemburu.")
	if bool(gs.flags.get("boss_squeen", false)):
		list.append("Kabar Benua: Sarang laba-laba Hutan Dalam tak lagi mengancam pemukiman sekitar.")
	return list

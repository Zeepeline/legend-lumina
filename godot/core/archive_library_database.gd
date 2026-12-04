class_name ArchiveLibraryDatabase
extends RefCounted
## Katalog buku Perpustakaan Arsip Akademi Lumina per rumpun ilmu
## lengkap dengan catatan peminjam terakhir & coretan pinggir murid (ala Witchbrook).
## Seluruh teks menghindari en-dash (U+2013) demi kompatibilitas penuh lumina_pixel.fnt.

const ARCHIVE_IDS: Array[StringName] = [
	&"archive_shelf_light",
	&"archive_shelf_herb",
	&"archive_shelf_history",
	&"archive_loan_desk",
]

const SHELVES: Dictionary = {
	&"archive_shelf_light": {
		"discipline": "Rumpun Sihir Cahaya & Astronomi",
		"books": [
			{
				"title": "Atlas Rasi Bintang Lumina",
				"excerpt": "Rasi Lyra dan Penjaga Utara menandai puncak aliran mana malam di atas Kota Lumina.",
				"borrower": "Nadia (Pelajar Akademi)",
				"day_label": "Hari Angin",
				"margin_note": "Rasi Lyra paling jelas dilihat dari Kolam Bintang lewat pukul 20.00!",
			},
			{
				"title": "Dasar Lingkaran Rune Cahaya",
				"excerpt": "Lingkaran praktikum di pelataran utama hanya berpendar stabil pada jam kelas pagi hingga sore.",
				"borrower": "Reno (Sarjana Akademi)",
				"day_label": "Hari Cahaya",
				"margin_note": "Titik simpul utara harus ditarik searah jarum jam agar tidak meleset.",
			},
			{
				"title": "Risalah Jam Pasir Mana",
				"excerpt": "Pasir biru kristal mengukur batas waktu ujian tulis dan latihan konsentrasi para murid.",
				"borrower": "Guru Tua Akademi",
				"day_label": "Hari Daun",
				"margin_note": "Jangan pernah membalik jam pasir sebelum semua pena bulu diletakkan.",
			},
		],
	},
	&"archive_shelf_herb": {
		"discipline": "Rumpun Herbologi & Alkimia",
		"books": [
			{
				"title": "Kompendium Herba Embun",
				"excerpt": "Tunas herba embun tumbuh subur di petak barat kampus dan otomatis segar setiap kali hujan turun.",
				"borrower": "Murid Kebun (Asrama Barat)",
				"day_label": "Hari Air",
				"margin_note": "Gembor biru jangan lupa dikembalikan ke sebelah kotak kebun barat!",
			},
			{
				"title": "Panduan Seduhan Teh & Ramuan Hangat",
				"excerpt": "Seduhan daun mint Sungai Senja dan madu hutan meredakan lelah setelah patroli hujan.",
				"borrower": "Sinta (Pedagang Kota)",
				"day_label": "Hari Bara",
				"margin_note": "Cocok disajikan hangat di kafe kampus saat hujan sore turun.",
			},
			{
				"title": "Catatan Rumah Kaca Akademi",
				"excerpt": "Atap kaca mempertahankan hangat matahari bagi flora langka dari Rawa Senja dan Puncak Beku.",
				"borrower": "Nadia (Pelajar Akademi)",
				"day_label": "Hari Bintang",
				"margin_note": "Kunang-kunang sering berkumpul di depan rumah kaca selepas senja.",
			},
		],
	},
	&"archive_shelf_history": {
		"discipline": "Rumpun Sejarah & Kronik Benua",
		"books": [
			{
				"title": "Kronik Pendirian Akademi Lumina",
				"excerpt": "Akademi didirikan di sisi utara kota agar para pelajar dapat mengamati bintang jauh dari hiruk pasar.",
				"borrower": "Taro (Pengelana)",
				"day_label": "Hari Bintang",
				"margin_note": "Patung Naga di halaman barat konon diukir dari batu gerbang pertama kota.",
			},
			{
				"title": "Peta Jalur Kafilah & Hari Pasar",
				"excerpt": "Setiap Hari Pasar, pedagang dan pelajar beramai-ramai melintasi poros Pasar hingga Gerbang Timur.",
				"borrower": "Bima (Kurir Kota)",
				"day_label": "Hari Pasar",
				"margin_note": "Pagi Hari Pasar adalah waktu tersibuk mengantar surat antar distrik!",
			},
			{
				"title": "Catatan Air Terjun & Danau Cermin",
				"excerpt": "Permukaan Danau Cermin memantulkan cahaya fajar paling jernih di seluruh Benua Lumina.",
				"borrower": "Reno (Sarjana Akademi)",
				"day_label": "Hari Angin",
				"margin_note": "Perlu dicocokkan ulang dengan arsip pengukuran air musim lalu.",
			},
		],
	},
}

const DAILY_LOAN_ENTRIES: Array[Dictionary] = [
	{"borrower": "Nadia (Pelajar)", "book": "Atlas Rasi Bintang Lumina", "note": "Dikembalikan tepat sebelum bel pukul 12.00."},
	{"borrower": "Reno (Sarjana)", "book": "Dasar Lingkaran Rune Cahaya", "note": "Masih dipakai untuk praktikum pelataran utama."},
	{"borrower": "Murid Kebun", "book": "Kompendium Herba Embun", "note": "Dipinjam bersama catatan perawatan kebun barat."},
	{"borrower": "Bima (Kurir)", "book": "Peta Jalur Kafilah & Hari Pasar", "note": "Menyalin rute pintas menuju Gerbang Kota."},
	{"borrower": "Sinta (Pedagang)", "book": "Panduan Seduhan Teh & Ramuan Hangat", "note": "Mencari resep teh hangat untuk lapak hujan."},
	{"borrower": "Taro (Pengelana)", "book": "Kronik Pendirian Akademi Lumina", "note": "Menyelipkan sketsa Patung Naga di halaman belakang."},
	{"borrower": "Guru Tua Akademi", "book": "Risalah Jam Pasir Mana", "note": "Persiapan jadwal ujian pekan depan."},
]


static func is_archive_id(id: StringName) -> bool:
	return id in ARCHIVE_IDS


static func build_pages(id: StringName, gs: GameStateStore, weather_mode: StringName, read_index: int) -> PackedStringArray:
	if id == &"archive_loan_desk":
		return build_loan_desk_pages(gs, weather_mode)
	if not SHELVES.has(id):
		return PackedStringArray()
	var shelf: Dictionary = SHELVES[id] as Dictionary
	var books: Array = shelf.get("books", []) as Array
	if books.is_empty():
		return PackedStringArray()
	var idx: int = absi(read_index) % books.size()
	var b: Dictionary = books[idx] as Dictionary
	var pages: PackedStringArray = PackedStringArray()
	pages.append("[%s] \"%s\" - %s" % [
		str(shelf.get("discipline", "Arsip")),
		str(b.get("title", "")),
		str(b.get("excerpt", "")),
	])
	pages.append("Log Peminjam Terakhir: %s (%s). Coretan pinggir: \"%s\"" % [
		str(b.get("borrower", "Anonim")),
		str(b.get("day_label", "Hari Cahaya")),
		str(b.get("margin_note", "")),
	])
	return pages


static func build_loan_desk_pages(gs: GameStateStore, weather_mode: StringName) -> PackedStringArray:
	var day_num: int = gs.world_day if gs != null else 1
	var day_name: String = gs.day_name() if gs != null else "Hari Cahaya"
	var i1: int = (maxi(1, day_num) - 1) % DAILY_LOAN_ENTRIES.size()
	var i2: int = (i1 + 2) % DAILY_LOAN_ENTRIES.size()
	var e1: Dictionary = DAILY_LOAN_ENTRIES[i1]
	var e2: Dictionary = DAILY_LOAN_ENTRIES[i2]
	var pages: PackedStringArray = PackedStringArray()
	pages.append("Buku Log Arsip - Hari %d (%s): [1] %s meminjam \"%s\" (%s)" % [
		day_num,
		day_name,
		str(e1["borrower"]),
		str(e1["book"]),
		str(e1["note"]),
	])
	pages.append("Catatan Berikutnya: [2] %s meminjam \"%s\" (%s)" % [
		str(e2["borrower"]),
		str(e2["book"]),
		str(e2["note"]),
	])
	if weather_mode == &"rain":
		pages.append("Pesan Arsiparis: Hujan di luar cukup deras - harap jemur mantel di dekat pintu agar perkamen tetap kering.")
	elif gs != null and gs.is_market_day():
		pages.append("Pesan Arsiparis: Selamat Hari Pasar! Hari ini ruang baca tetap buka untuk yang mencari ketenangan.")
	elif gs != null and not gs.is_academy_study_day():
		pages.append("Pesan Arsiparis: Akhir pekan kampus - banyak murid membaca buku rasi bintang dan jurnal perjalanan.")
	else:
		pages.append("Pesan Arsiparis: Harap kembalikan gulungan sebelum bel sore berbunyi pukul 18.00.")
	return pages

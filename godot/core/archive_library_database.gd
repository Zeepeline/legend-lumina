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
		"discipline": "Rumpun Sihir Cahaya, Segel & Astronomi",
		"books": [
			{
				"title": "Risalah Paku Segel Kristal (Salinan Terbatas)",
				"excerpt": "Urat kristal di tambang tua peninggalan Ordo Penjaga Cahaya bukan batu hias biasa, melainkan paku segel penahan getaran dari bawah akar. Bila dicongkel melampaui ambang, penjaga batu kuno bereaksi dan lentera kota ikut meredup.",
				"borrower": "Kinanti (Asisten Peneliti Arsip)",
				"day_label": "Hari Bintang",
				"margin_note": "Cocok dengan laporan Gua Batu! Pendar lentera sektor timur turun dua tingkat seminggu setelah tiga gerobak peti tertutup lewat Gerbang Kota.",
			},
			{
				"title": "Neraca Serpihan & Pengukuran Lentera Kota",
				"excerpt": "Catatan berkala kestabilan prisma lentera di lima distrik Kota Lumina selama lima tahun terakhir. Grafik pendar memperlihatkan penurunan tipis namun terus-menerus di sektor timur dan Kota Bawah.",
				"borrower": "Kinanti (Asisten Peneliti Arsip)",
				"day_label": "Hari Bara",
				"margin_note": "Ada selisih 3 peti kristal bermuatan tinggi antara buku pos Kapten Bratasena dan manifes gudang Saudagar Prawira. Rektor Seno belum mengizinkan data ini dibawa ke Balai Dewan.",
			},
			{
				"title": "Atlas Rasi Bintang & Korespondensi Timur",
				"excerpt": "Rasi Lyra dan Penjaga Utara menandai puncak aliran mana malam di atas Kota Lumina. Lampiran terlipat di halaman akhir mencatat kabar pelaut bahwa batu cahaya pelabuhan di Benua Timur lebih dulu meredup.",
				"borrower": "Rektor Seno (Kepala Akademi)",
				"day_label": "Hari Angin",
				"margin_note": "Utusan Benua Timur menanyakan cara pengukuran pendar kita. Jangan bocorkan lokasi urat aktif sebelum Dewan dan Istana satu suara.",
			},
			{
				"title": "Dasar Lingkaran Rune Cahaya",
				"excerpt": "Lingkaran praktikum di pelataran utama hanya berpendar stabil pada jam kelas pagi hingga sore. Pemeliharaan prisma lantai membutuhkan anggaran tetap setiap pergantian musim serta pasir halus kuarsa murni dari Desa Pesisir untuk pengasahan ulang lensa.",
				"borrower": "Reno (Sarjana Akademi)",
				"day_label": "Hari Cahaya",
				"margin_note": "Titik simpul utara harus ditarik searah jarum jam. Anggaran penggantian prisma dan karung pasir kuarsa lagi-lagi dipangkas oleh perbendaharaan Istana.",
			},
		],
	},
	&"archive_shelf_herb": {
		"discipline": "Rumpun Herbologi, Ekologi & Alkimia",
		"books": [
			{
				"title": "Laporan Ekologi Lumut Lumen & Bunga Lentera",
				"excerpt": "Lumut lumen dan bunga lentera di lereng Desa Rempah hanya mekar penuh di atas tanah yang menyimpan pendar kristal utuh. Begitu serpihan tanah dikeruk, kelopaknya layu dalam hitungan pekan.",
				"borrower": "Kinanti (Asisten Peneliti Arsip)",
				"day_label": "Hari Daun",
				"margin_note": "Sampel kiriman Nimas dari Desa Rempah membuktikan mutasi ungu muncul tepat di jalur penggalian liar. Pengumpul kota mengira lumut ini rumput biasa.",
			},
			{
				"title": "Analisis Air Hulu Sungai Senja & Residu Rawa",
				"excerpt": "Sampel air dari hilir Rawa Senja hingga dermaga Desa Pesisir mengandung endapan gelap berbau besi busuk yang merusak tangkapan ikan. Pola racunnya cocok dengan praktik alkimia akar yang dilarang Akademi.",
				"borrower": "Nadia (Pelajar Herbologi)",
				"day_label": "Hari Air",
				"margin_note": "Nahkoda Pandu sudah dua kali mengirim botol sampel air keruh ini, tapi laporannya masih tertahan di meja administrasi.",
			},
			{
				"title": "Kompendium Herba Embun & Rumah Kaca",
				"excerpt": "Tunas herba embun tumbuh subur di petak barat kampus di atas media saring pasir halus kuarsa Desa Pesisir serta kompos sisa rotasi wortel dan kubis Desa Pertanian. Sarinya dipakai Klinik Kota dan Kang Jati untuk meredakan sesak paru buruh tambang.",
				"borrower": "Murid Kebun (Asrama Barat)",
				"day_label": "Hari Air",
				"margin_note": "Gembor biru jangan lupa dikembalikan ke sebelah kotak kebun barat! Sebagian daun saga sisihkan untuk titipan Perawat Kenanga.",
			},
			{
				"title": "Panduan Seduhan Teh & Ramuan Lapangan",
				"excerpt": "Seduhan daun mint Sungai Senja, jahe kering, dan madu hutan meredakan dingin seusai patroli hujan maupun perjalanan panjang melintasi Padang Angin.",
				"borrower": "Pengintai Lintang (Balai Pemburu)",
				"day_label": "Hari Bara",
				"margin_note": "Nimas di Desa Rempah memakai takaran jahe lebih tipis agar tidak mematikan rasa daun mint. Cocok disajikan hangat di kafe kampus.",
			},
		],
	},
	&"archive_shelf_history": {
		"discipline": "Rumpun Sejarah, Perang Akar & Kronik Aurel",
		"books": [
			{
				"title": "Kronik Perang Akar & Runtuhnya Kerajaan Aurel",
				"excerpt": "Sekitar seribu tahun silam, Perang Akar meruntuhkan Kerajaan Aurel dan membelah jalan-jalan kuno di pedalaman hutan. Para penyintas menancapkan segel kristal di titik-titik kunci lalu mendirikan Kota Lumina jauh di utara.",
				"borrower": "Rektor Seno (Kepala Akademi)",
				"day_label": "Hari Bintang",
				"margin_note": "Reruntuhan di Hutan Dalam dan Benteng Sendaru adalah saksi batas tua Aurel. Jilid lampiran segel tetap dikunci sesuai kesepakatan dengan Takhta.",
			},
			{
				"title": "Berita Acara Pengusiran Morgath (Arsip 19 Tahun Lalu)",
				"excerpt": "Dewan Pengajar yang dipimpin Rektor Seno dan Tetua Bram memutuskan mencabut jubah dan mengusir murid berbakat Morgath dari Akademi Cahaya setelah ia diam-diam membuka paku segel untuk mendengarkan gema bawah akar.",
				"borrower": "Tetua Bram (Arsip Lama)",
				"day_label": "Hari Bara",
				"margin_note": "Catatan tinta tua Bram: Ilmu yang kehilangan rasa takut terhadap akibatnya hanya akan membuka pintu yang tidak mampu ia tutup kembali.",
			},
			{
				"title": "Catatan Terakhir Selene & Jalur Timur (16 Tahun Lalu)",
				"excerpt": "Pada malam langit Desa Lumina berpendar biru-emas dan bumi bergetar, Penjaga Cahaya terakhir Selene menyegel ulang retakan selatan, meninggalkan kepingan lencana kuningan Ordo, lalu melangkah menuju jalur tambang tua dan pelabuhan timur tanpa pernah kembali.",
				"borrower": "Cakra (Juru Ukur Jalan)",
				"day_label": "Hari Angin",
				"margin_note": "Nama Selene juga muncul di catatan lama pelaut timur. Mengapa surat peringatannya ke Istana dan berkas jalur tambang timur berhenti di tahun yang sama?",
			},
			{
				"title": "Peta Jalur Kafilah Lima Desa & Hari Pasar",
				"excerpt": "Rantai pangan dan barang Kota Lumina ditopang lima desa: Desa Lumina di selatan, Desa Pertanian di barat dengan rotasi gandum, wortel, dan kubis, Desa Rempah di lereng, Desa Ternak di jalur kafilah timur, serta Desa Pesisir pemasok garam dan pasir halus kuarsa di dermaga teluk.",
				"borrower": "Wakil Dewan Widya (Salinan Staf)",
				"day_label": "Hari Pasar",
				"margin_note": "Bila jalur gandum serta sayur wortel dan kubis Desa Pertanian tersendat pajak atau jalan tikus timur dipakai peti tak berizin, yang paling dulu terasa kosong adalah lumbung Kota Bawah.",
			},
		],
	},
}

const DAILY_LOAN_ENTRIES: Array[Dictionary] = [
	{"borrower": "Kinanti (Asisten Peneliti)", "book": "Neraca Serpihan & Pengukuran Lentera Kota", "note": "Menyalin ulang selisih tiga peti gerbang timur sebelum bel siang."},
	{"borrower": "Cakra (Juru Ukur Jalan)", "book": "Catatan Terakhir Selene & Jalur Timur (16 Tahun Lalu)", "note": "Membaca tenang di sudut barat sambil mencatat rute pelabuhan timur."},
	{"borrower": "Rektor Seno (Kepala Akademi)", "book": "Kronik Perang Akar & Runtuhnya Kerajaan Aurel", "note": "Memeriksa ulang segel rak terdalam dan mengunci lampiran asli."},
	{"borrower": "Nadia (Pelajar Herbologi)", "book": "Laporan Ekologi Lumut Lumen & Bunga Lentera", "note": "Mencocokkan sampel daun pucat titipan Nimas dari Desa Rempah."},
	{"borrower": "Pengintai Lintang (Balai Pemburu)", "book": "Berita Acara Pengusiran Morgath (Arsip 19 Tahun Lalu)", "note": "Mencari petunjuk hubungan kabut Rawa Senja dengan migrasi monster."},
	{"borrower": "Reno (Sarjana Akademi)", "book": "Dasar Lingkaran Rune Cahaya", "note": "Masih dipakai untuk praktikum pelataran utama dan laporan alat."},
	{"borrower": "Juru Tulis Balai Dewan", "book": "Peta Jalur Kafilah Lima Desa & Hari Pasar", "note": "Diminta Wakil Dewan Widya untuk memeriksa ulang jalur gandum."},
]

const BRANCH_ARCHIVE_FLAG_ORDER: Array[String] = [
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

const BRANCH_ARCHIVE_ADDENDA: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		"shelf": &"archive_shelf_history",
		"author": "Kinanti (Asisten Peneliti Arsip)",
		"title": "Lampiran Audit Timbangan Lumbung Barat",
		"note": "Salinan peninjauan pajak Desa Pertanian dari Pangeran Cakra membuktikan susut timbangan selama ini berasal dari penimbunan gudang kota, bukan gagal panen Bu Prapti.",
	},
	"bm1_kuota_kompromi_aktif": {
		"shelf": &"archive_shelf_history",
		"author": "Rektor Seno (Kepala Akademi)",
		"title": "Lampiran Kesepakatan Kuota Pangan Kota",
		"note": "Kesepakatan Wakil Dewan Widya dan Saudagar Prawira meredam gejolak harga gandum di lima distrik; ruang baca mencatat ketegangan pangan turun tanpa memicu kerusuhan pasar.",
	},
	"bm1_jalur_pangan_terbuka": {
		"shelf": &"archive_shelf_history",
		"author": "Kinanti (Asisten Peneliti Arsip)",
		"title": "Lampiran Distribusi Langsung Kota Bawah",
		"note": "Jalur gandum langsung dari Desa Pertanian menuju Dapur Umum Guru Lestari dan Kang Jati menopang ratusan keluarga pekerja meski memicu razia cukai ketat di gerbang.",
	},
	"bm2_kontrak_galih_aktif": {
		"shelf": &"archive_shelf_herb",
		"author": "Kinanti (Asisten Peneliti Arsip)",
		"title": "Lampiran Pengamatan Pinggiran Hutan Selatan",
		"note": "Kontrak terbatas Galih memulihkan stok Desa Lumina dan kandang Juragan Mahesa, namun tim lapangan mencatat pengumpul luar mulai sering terlihat di tepi Hutan Lumina.",
	},
	"bm2_jalur_tikus_disegel": {
		"shelf": &"archive_shelf_light",
		"author": "Rektor Seno (Kepala Akademi)",
		"title": "Lampiran Penutupan Jalur Selundupan Timur",
		"note": "Penyegelan jalan tikus Desa Ternak oleh Kapten Bratasena memangkas kebocoran serpihan kristal tanpa izin; grafik pendar lentera timur mulai melambat penurunannya.",
	},
	"bm2_peti_bertanda_dilacak": {
		"shelf": &"archive_shelf_light",
		"author": "Kinanti (Asisten Peneliti Arsip)",
		"title": "Lampiran Bukti Kuota Bayangan Perbendaharaan",
		"note": "Peti kristal bertanda yang dilacak bersama Kapten Bratasena membuktikan selisih tiga peti gerbang terhubung langsung ke kuota bayangan Bendahara Dananjaya di Ibu Kota.",
	},
	"bm3_ekologi_pulih_keras": {
		"shelf": &"archive_shelf_herb",
		"author": "Kinanti (Asisten Peneliti Arsip)",
		"title": "Lampiran Pemulihan Lumut Lumen & Teluk Selatan",
		"note": "Data terbaru kiriman Nimas dan Nahkoda Pandu menunjukkan lumut lumen Desa Rempah serta air Desa Pesisir pulih cepat pasca penyitaan keras, meski stok tabung kaca Akademi menipis.",
	},
	"bm3_manifes_timur_terbuka": {
		"shelf": &"archive_shelf_light",
		"author": "Rektor Seno (Kepala Akademi)",
		"title": "Lampiran Salinan Manifes Pelabuhan Benua Timur",
		"note": "Salinan manifes kapal dari Nahkoda Pandu dan pertukaran data Duta Soraya menegaskan krisis redupnya kristal berlangsung lintas benua; riset penstabil kini tak lagi berjalan dalam gelap.",
	},
	"bm_nota_widya_diam": {
		"shelf": &"archive_shelf_history",
		"author": "Arsiparis Akademi Cahaya",
		"title": "Lampiran Perpanjangan Nota Kas & Celah Gerbang",
		"note": "Pencairan nota utang lunak Balai Dewan menyelamatkan gaji tiga puluh penjaga gerbang dan subsidi gandum tanpa gejolak, namun catatan pos malam menandai satu peti kristal lolos lewat klausul jalur cepat.",
	},
	"bm_nota_bratasena_buka": {
		"shelf": &"archive_shelf_history",
		"author": "Kinanti (Asisten Peneliti Arsip)",
		"title": "Lampiran Penyegelan Peti Jalur Cepat Gerbang Kota",
		"note": "Salinan klausul jalur cepat yang diserahkan ke Kapten Bratasena berhasil membongkar peti kristal gelap di Gerbang Seribu Lentera, meski Serikat Dagang langsung membekukan sementara pinjaman darurat Balai Dewan.",
	},
	"bm_buku_publikasi_terbuka": {
		"shelf": &"archive_shelf_light",
		"author": "Kinanti (Asisten Peneliti Arsip)",
		"title": "Lampiran Publikasi Terbuka Buku Data Paku Segel",
		"note": "Naskah terbuka bersama Pangeran Cakra dan pertukaran data Duta Soraya mengakhiri penutupan kurva redup lentera; Pasar Raya sempat resah sepekan, namun pengukuran kini diawasi banyak pihak secara transparan.",
	},
	"bm_buku_protokol_terkendali": {
		"shelf": &"archive_shelf_light",
		"author": "Rektor Seno (Kepala Akademi)",
		"title": "Lampiran Protokol Riset Gabungan Akademi dan Benua Timur",
		"note": "Protokol terkendali bersama Ratu Wali Nirmala dan Duta Soraya menjaga ketertiban kota serta mempercepat riset penstabil kristal, meski Kinanti tetap menyimpan salinan pengawasan mandiri dari Kota Bawah.",
	},
	"bm_sendaru_reformasi_cakra": {
		"shelf": &"archive_shelf_history",
		"author": "Kinanti (Asisten Peneliti Arsip)",
		"title": "Lampiran Audit Anggaran Barak & Reformasi Sukarela Sendaru",
		"note": "Salinan dekrit Pangeran Cakra dan catatan giliran Ksatria Wira membuktikan sebagian pos biaya barak selama ini tumpang tindih; lima desa terbebas dari tarik paksa, tetapi kesiapan pos Benteng Sendaru tercatat menipis selama masa transisi.",
	},
	"bm_sendaru_pasokan_gandewa": {
		"shelf": &"archive_shelf_history",
		"author": "Rektor Seno (Kepala Akademi)",
		"title": "Lampiran Laporan Gerakan Garda Surya & Logistik Benteng Sendaru",
		"note": "Rekap pengerahan cepat Panglima Agung Gandewa yang ditopang neraca darurat Bendahara Utama Dananjaya mengokohkan pertahanan batas tua Aurel di Benteng Sendaru, namun mencatat lonjakan tekanan ransum serta cukai atas lima desa.",
	},
	"bm_balai_mandiri_koperasi": {
		"shelf": &"archive_shelf_history",
		"author": "Kinanti (Asisten Peneliti Arsip)",
		"title": "Lampiran Sumpah Koperasi Balai Pemburu Tapak Senja",
		"note": "Daftar iuran desa dan kafilah yang dipaku di papan kontrak Ketua Baskara menunjukkan Balai tetap bebas menjawab panggilan desa tanpa izin pos mana pun, tetapi catatan gudang Lingga mencatat persediaan baja dan paku untuk perawatan senjata menipis dari bulan ke bulan.",
	},
	"bm_balai_piagam_garnisun": {
		"shelf": &"archive_shelf_history",
		"author": "Rektor Seno (Kepala Akademi)",
		"title": "Lampiran Piagam Pasokan Garnisun untuk Balai Pemburu",
		"note": "Salinan piagam yang dicap Juru Kontrak Tantri menjamin kiriman baja dan upah tetap bagi pemburu muda, namun pasal prioritas pos perbatasan membuat panggilan desa di luar jalur patroli harus menunggu giliran, dan Ketua Baskara mencatat keberatannya di tepi lembar.",
	},
	"bm_kuil_rawat_warga": {
		"shelf": &"archive_shelf_light",
		"author": "Kinanti (Asisten Peneliti Arsip)",
		"title": "Lampiran Panduan Perawatan Lentera Terbuka Lima Desa",
		"note": "Salinan panduan teknis yang disusun Pendeta Elian bersama Pertapa Sura dan Penjaga Nila memungkinkan perajin lima desa merawat sendiri lentera serta tanda paku segel lokal, walau catatan pinggir Katedral memperingatkan meningkatnya risiko kebocoran serpihan ke pemburu liar.",
	},
	"bm_kuil_jaga_katedral": {
		"shelf": &"archive_shelf_light",
		"author": "Rektor Seno (Kepala Akademi)",
		"title": "Lampiran Protokol Penjagaan Terpusat Serpihan Katedral & Akademi",
		"note": "Pemusatan stok serpihan kristal dan pemeliharaan lentera di bawah Katedral Uskup Vaelen bersama Akademi Cahaya menjaga nyala Kota Lumina stabil dan aman dari penjarah gelap, namun arsip mencatat ketergantungan desa luar terhadap jadwal kuota kota kian tinggi.",
	},
}


static func branch_archive_addenda(gs: GameStateStore) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if gs == null:
		return out
	for flag_key: String in BRANCH_ARCHIVE_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		if BRANCH_ARCHIVE_ADDENDA.has(flag_key):
			var raw: Dictionary = BRANCH_ARCHIVE_ADDENDA[flag_key] as Dictionary
			out.append({
				"flag": flag_key,
				"shelf": raw.get("shelf", &"archive_shelf_light") as StringName,
				"author": str(raw.get("author", "")),
				"title": str(raw.get("title", "")),
				"note": str(raw.get("note", "")),
			})
	return out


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
	var addenda: Array[Dictionary] = branch_archive_addenda(gs)
	var matching: Array[Dictionary] = []
	for ad: Dictionary in addenda:
		if (ad["shelf"] as StringName) == id:
			matching.append(ad)
	if not matching.is_empty():
		var pick: Dictionary = matching[absi(read_index) % matching.size()]
		pages.append("Lampiran Arsip Terbaru - \"%s\" (%s): %s" % [
			str(pick["title"]),
			str(pick["author"]),
			str(pick["note"]),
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
		pages.append("Pesan Arsiparis: Hujan di luar cukup deras - harap jemur mantel di dekat pintu agar perkamen Perang Akar dan buku neraca tetap kering.")
	elif gs != null and gs.is_market_day():
		pages.append("Pesan Arsiparis: Hari Pasar sedang ramai di selatan! Ruang baca tetap hening, namun rak segel terdalam hanya dibuka atas izin Rektor Seno.")
	elif gs != null and not gs.is_academy_study_day():
		pages.append("Pesan Arsiparis: Akhir pekan kampus - beberapa peneliti dan tamu luar biasa mampir menyalin peta lama serta catatan lentera.")
	else:
		pages.append("Pesan Arsiparis: Kembalikan gulungan sebelum bel sore pukul 18.00. Berkas bertanda pita biru milik Kinanti harap tidak dipindahkan.")
	var addenda: Array[Dictionary] = branch_archive_addenda(gs)
	if not addenda.is_empty():
		var pick: Dictionary = addenda[(maxi(1, day_num) - 1) % addenda.size()]
		pages.append("Lampiran Masuk Terbaru - \"%s\" oleh %s: %s" % [
			str(pick["title"]),
			str(pick["author"]),
			str(pick["note"]),
		])
	return pages

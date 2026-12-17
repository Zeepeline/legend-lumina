class_name WartaLuminaDatabase
extends RefCounted
## Edisi harian Warta Lumina:
## Berita papan pengumuman yang otomatis berubah mengikuti hari (siklus 7 hari Lumina),
## cuaca saat ini, distrik papan berada, dan progres dunia yang telah dicapai bersama warga.
## Seluruh teks bebas karakter en-dash (U+2013) dan em-dash (U+2014).

const NEWS_BALAI_TAPAK_SENJA: String = "Edisi Balai Pemburu Tapak Senja: Ketua Baskara kembali menolak desakan wajib militer Panglima Gandewa, sementara bengkel Perakit Lingga terus menempa Zirah Besar Ksatria dan perkakas pemburu garis depan."
const NEWS_PADANG_ANGIN: String = "Edisi Padang Angin: Pengintai Lintang mencatat pergeseran migrasi monster dari timur laut mendekati kincir Padang Angin; kian banyak pemburu mengandalkan Busur Panjang Rimba dan jaga pos bersama warga."
const NEWS_AKADEMI_CAHAYA: String = "Edisi Akademi Cahaya: Rektor Seno bersama asisten peneliti Kinanti meninjau lentera kota serta riset Tongkat Kristal Akademi guna menjaga kestabilan pendar di lima distrik."
const NEWS_ISTANA_IBU_KOTA: String = "Edisi Istana Ibu Kota: Garda Surya di bawah Ksatria Wira menggelar pengawalan resmi di pelataran istana, sementara publik menyoroti sikap diam Ratu Wali Nirmala di tengah perdebatan neraca Bendahara Dananjaya."
const NEWS_LUMBUNG_BARAT: String = "Edisi Lumbung Barat: Bu Prapti dari Desa Pertanian memprotes tingginya jatah ransum dan cukai gandum saat stok gudang pasar menumpuk, sementara antrean Dapur Umum Kota Bawah makin panjang."
const NEWS_KEBUN_REMPAH: String = "Edisi Kebun Rempah: Nimas dari Desa Rempah melaporkan layunya lumut lumen dan bunga lentera di lereng desa seiring maraknya pengumpul kota serta pengerukan serpihan kristal."
const NEWS_KAFILAH_TIMUR: String = "Edisi Jalur Timur: Juragan Mahesa di Desa Ternak mengeluhkan naiknya harga garam pakan dan maraknya gerobak malam tak berbendera yang menghindari pos pemeriksaan Gerbang Kota."
const NEWS_DERMAGA_TELUK: String = "Edisi Dermaga Teluk: Nahkoda Pandu di Desa Pesisir mencatat surutnya tangkapan kakap akibat air keruh dari hulu Rawa Senja, sekaligus kabar pelaut soal batu cahaya yang meredup di Benua Timur."

const PILLAR_EDITIONS: Array[Dictionary] = [
	{
		"id": &"warta_balai_tapak_senja",
		"title": "Edisi Balai Pemburu Tapak Senja",
		"board_id": &"board_city",
		"region_id": &"kgate",
		"headline": NEWS_BALAI_TAPAK_SENJA,
	},
	{
		"id": &"warta_padang_angin",
		"title": "Edisi Padang Angin",
		"board_id": &"board_market",
		"region_id": &"meadow",
		"headline": NEWS_PADANG_ANGIN,
	},
	{
		"id": &"warta_akademi_cahaya",
		"title": "Edisi Akademi Cahaya",
		"board_id": &"board_academy",
		"region_id": &"kakademi",
		"headline": NEWS_AKADEMI_CAHAYA,
	},
	{
		"id": &"warta_istana_ibu_kota",
		"title": "Edisi Istana Ibu Kota",
		"board_id": &"board_dewan",
		"region_id": &"ibu_kota",
		"headline": NEWS_ISTANA_IBU_KOTA,
	},
	{
		"id": &"warta_lumbung_barat",
		"title": "Edisi Lumbung Barat",
		"board_id": &"board_village",
		"region_id": &"desa_pertanian",
		"headline": NEWS_LUMBUNG_BARAT,
	},
	{
		"id": &"warta_kebun_rempah",
		"title": "Edisi Kebun Rempah",
		"board_id": &"board_academy",
		"region_id": &"desa_rempah",
		"headline": NEWS_KEBUN_REMPAH,
	},
	{
		"id": &"warta_kafilah_timur",
		"title": "Edisi Jalur Timur",
		"board_id": &"board_market",
		"region_id": &"desa_ternak",
		"headline": NEWS_KAFILAH_TIMUR,
	},
	{
		"id": &"warta_dermaga_teluk",
		"title": "Edisi Dermaga Teluk",
		"board_id": &"board_city",
		"region_id": &"desa_pesisir",
		"headline": NEWS_DERMAGA_TELUK,
	},
]

const DISTRICT_BULLETINS: Dictionary = {
	&"board_village": [
		"Stok lapak Bu Sari dan tungku Kedai Daun Emas tertolong kiriman kebun Desa Lumina, sementara Galih menanti kepastian gerobak garam dari Desa Pesisir.",
		"Pemburu Raka dan penjaga desa memperketat ronda tepi Hutan Lumina setelah bekas sepatu bot berat serta pemanen lumut liar terlihat di jalur selatan.",
		"Kafilah dari Lumbung Barat Desa Pertanian dan Kebun Desa Rempah melintasi Jalan Raya Lama sepanjang siang menuju Pasar Lumina.",
		NEWS_LUMBUNG_BARAT,
	],
	&"board_market": [
		"Oven Pasar Lumina menyala sejak subuh memakai tepung gandum Desa Pertanian dan Padang Angin, sementara warga mengeluhkan selisih harga karung di gudang Serikat Dagang Saudagar Prawira.",
		"Balai Lelang Juru Lelang Bastian buka pukul 08:00-18:00; kiriman perkakas besi Kota Lumina, wol Desa Ternak, dan ikan asap Desa Pesisir ramai ditawar.",
		"Seorang juru ukur jalan muda bertali peta merah-emas terlihat mencatat harga gandum dan obat dari lapak ke lapak tanpa menyebut nama instansinya.",
		NEWS_PADANG_ANGIN,
		NEWS_KAFILAH_TIMUR,
	],
	&"board_city": [
		"Garnisun Gerbang Seribu Lentera di bawah Kapten Bratasena memperketat pemeriksaan peti tertutup dari jalur timur di tengah polemik izin jalur cepat.",
		"Papan kontrak Juru Kontrak Tantri di Balai Pemburu Tapak Senja mencatat lonjakan laporan monster gelisah di sepanjang Padang Angin hingga mulut Gua Batu.",
		"Lentera jalan Kota Lumina kini menyala lebih awal saat hujan turun, sementara teknisi Akademi memeriksa dua tiang sektor timur yang pendarnya melemah.",
		NEWS_BALAI_TAPAK_SENJA,
		NEWS_DERMAGA_TELUK,
	],
	&"board_dewan": [
		"Balai Dewan di bawah Wakil Dewan Widya menggelar rapat panjang membahas defisit kas kota, tagihan pajak Bendahara Dananjaya, dan anggaran gaji penjaga gerbang.",
		"Utusan dagang Benua Timur, Duta Soraya, kembali mengajukan barter baja halus dan obat demam untuk pasokan rempah serta komoditas pelabuhan.",
		"Paguyuban Kota Bawah pimpinan Kang Jati bersama Dapur Umum Guru Lestari meminta Dewan memastikan distribusi gandum Desa Pertanian sampai tanpa penimbunan.",
		NEWS_ISTANA_IBU_KOTA,
	],
	&"board_academy": [
		"Jadwal Akademi Cahaya: Kelas mantra pagi pukul 08:00, praktikum siang pukul 12:00, dan kajian sore pukul 16:00; Arsip Cahaya buka hingga pukul 21:30.",
		"Asisten peneliti Kinanti membandingkan sampel lumut lumen dari Nimas di Desa Rempah dengan catatan redupnya lentera sektor timur Kota Lumina.",
		"Kebun Herbal kampus mengingatkan murid agar tidak memanen bunga lentera liar di luar izin pembimbing karena pertumbuhannya melambat musim ini.",
		NEWS_AKADEMI_CAHAYA,
		NEWS_KEBUN_REMPAH,
	],
	&"board_kbawah": [
		"Dapur Umum Guru Lestari melayani warga pagi dan sore; Kang Jati mengatur pembagian gandum serta salep herba agar lorong selatan tetap tenang.",
		"Bengkel tempa berat Kota Bawah menampung pesanan perkakas desa dan pelat baja pemburu, sementara Gelanggang Uji Tempur ramai oleh anggota baru Balai Tapak Senja.",
		NEWS_LUMBUNG_BARAT,
	],
	&"board_ibu_kota": [
		"Garnisun Istana di bawah Panglima Gandewa menarik tambahan kuda angkut dan ransum dari jalur timur demi penguatan pos Benteng Sendaru.",
		"Ruang Perbendaharaan Bendahara Dananjaya meninjau ulang neraca dagang baja dan obat bersama perwakilan pelabuhan Duta Soraya.",
		NEWS_ISTANA_IBU_KOTA,
	],
	&"board_ibukota": [
		"Garnisun Istana di bawah Panglima Gandewa menarik tambahan kuda angkut dan ransum dari jalur timur demi penguatan pos Benteng Sendaru.",
		"Ruang Perbendaharaan Bendahara Dananjaya meninjau ulang neraca dagang baja dan obat bersama perwakilan pelabuhan Duta Soraya.",
		NEWS_ISTANA_IBU_KOTA,
	],
	&"board_pertanian": [
		"Lumbung Barat Desa Pertanian di bawah Bu Prapti menimbang wortel, kol, dan karung gandum kering sejak fajar untuk diberangkatkan ke Pasar Lumina dan dapur warga Kota Bawah.",
		"Petani tujuh ladang bergotong royong menambal atap penggilingan dengan kayu serta paku kiriman balik kafilah Kota Lumina.",
		NEWS_LUMBUNG_BARAT,
	],
	&"board_rempah": [
		"Peramu Nimas menjadwalkan giliran petik herba dan spora lumut di teras berundak Desa Rempah agar tunas muda tetap lestari.",
		"Rak pengering Desa Rempah menyiapkan kiriman salep herba dan madu hutan menuju Pasar Lumina serta ruang riset Akademi Cahaya.",
		NEWS_KEBUN_REMPAH,
	],
	&"board_ternak": [
		"Juragan Mahesa memeriksa tapal kuda beban dan gulungan wol hangat di kandang Desa Ternak sebelum kafilah timur bertolak menuju Ibu Kota.",
		"Penggembala jalur timur menanti pasokan garam pakan dari Desa Pesisir sambil mewaspadai kawanan monster di perbatasan Rawa Senja.",
		NEWS_KAFILAH_TIMUR,
	],
	&"board_pesisir": [
		"Dermaga Teluk Desa Pesisir pimpinan Nahkoda Pandu menyalakan tungku pengasapan kakap dan tambak garam sejak air pasang pagi.",
		"Perahu Teluk Pesisir dan kafilah darat bergantian memuat garam laut, ikan asap, dan pasir halus kaca lentera sembari menunggu kiriman kayu tambal lambung.",
		NEWS_DERMAGA_TELUK,
	],
	&"board_road": [
		"Pos Simpang Jalan Raya Lama memantau arus gerobak lima desa yang bertemu sebelum memasuki Gerbang Seribu Lentera Kota Lumina.",
		"Pengawal kafilah dan pemburu Balai Tapak Senja berpatroli berpasangan di tikungan rimba untuk mencegah penyergapan bandit jalanan.",
		NEWS_BALAI_TAPAK_SENJA,
	],
	&"board_river": [
		"Jalur Sungai Senja ramai dilintasi Tongkang Sungai Senja yang membawa kayu dan hasil tangkapan tawar dari Danau Cermin menuju hilir.",
		"Nelayan tepian sungai memeriksa bubu pagi sambil mewaspadai arus keruh dari arah Rawa Senja.",
		NEWS_DERMAGA_TELUK,
	],
	&"board_meadow": [
		"Kincir Padang Angin milik Pak Joko berputar kencang menggiling gandum sabana sembari menjadi titik singgah kafilah barat dan timur.",
		"Pengintai Lintang bersama warga sabana memantau pergerakan satwa liar di perbukitan berangin sekitar pos kincir.",
		NEWS_PADANG_ANGIN,
	],
}

const MARKET_DAY_HEADLINES: Dictionary = {
	&"board_village": "EDISI KHUSUS HARI PASAR: Pak Darto menata hasil kebun di alun-alun Desa Lumina, gerobak gandum Desa Pertanian dan herba Desa Rempah singgah sejak pagi!",
	&"board_market": "EDISI KHUSUS HARI PASAR: Lelang akbar Juru Lelang Bastian buka pukul 07:00-20:00; roti gandum Lumbung Barat, gulungan wol Desa Ternak, dan ikan asap Desa Pesisir memadati lapak!",
	&"board_city": "EDISI KHUSUS HARI PASAR: Kereta kafilah dari lima desa memadati Gerbang Seribu Lentera dengan subsidi ongkos separuh harga dari pagi hingga senja.",
	&"board_dewan": "EDISI KHUSUS HARI PASAR: Warga Permukiman dan Kota Bawah meramaikan alun-alun; malam nanti lentera kertas kembali dilepas dari pelataran pasar.",
	&"board_academy": "EDISI KHUSUS HARI PASAR: Akademi Cahaya membuka forum diskusi terbuka di Plaza Medali sementara murid libur kuliah rutin dan berkeliling pasar.",
	&"board_kbawah": "EDISI KHUSUS HARI PASAR: Lapak perkakas Kota Bawah dan Dapur Umum ramai warga; karung gandum dan ikan asap segar akhirnya masuk ke lorong selatan.",
	&"board_ibu_kota": "EDISI KHUSUS HARI PASAR: Pengawalan Garda Surya di gerbang istana berjalan tertib saat rombongan dagang dari Kota Lumina dan pesisir melintas.",
	&"board_ibukota": "EDISI KHUSUS HARI PASAR: Pengawalan Garda Surya di gerbang istana berjalan tertib saat rombongan dagang dari Kota Lumina dan pesisir melintas.",
	&"board_pertanian": "EDISI KHUSUS HARI PASAR: Lumbung Barat Desa Pertanian melepas rombongan gerobak gandum dan sayur segar dengan ongkos angkut separuh harga!",
	&"board_rempah": "EDISI KHUSUS HARI PASAR: Kebun Desa Rempah menggelar pasar ikat herba harum dan madu lereng langsung dari rak pengering Nimas!",
	&"board_ternak": "EDISI KHUSUS HARI PASAR: Lapangan Kandang Desa Ternak ramai barter gulungan wol hangat, kulit pelana, dan perbekalan kafilah timur!",
	&"board_pesisir": "EDISI KHUSUS HARI PASAR: Dermaga Desa Pesisir membuka lelang pagi garam laut murni dan ikan asap hangat hasil tangkapan teluk!",
	&"board_road": "EDISI KHUSUS HARI PASAR: Iring-iringan kafilah lima desa memenuhi Jalan Raya Lama menuju Kota Lumina dengan tarif tumpangan separuh harga!",
	&"board_river": "EDISI KHUSUS HARI PASAR: Tongkang Sungai Senja menambah jadwal angkut hasil pancingan dan kayu tepian menuju pasar hilir!",
	&"board_meadow": "EDISI KHUSUS HARI PASAR: Pelataran kincir Padang Angin Pak Joko dipadati pedagang tepung gandum sabana dan pengelana lintas jalur!",
}

const BOARD_ALIAS_MAP: Dictionary = {
	&"board_ibu_kota": &"board_ibukota",
	&"board_guild": &"board_city",
	&"board_kgate": &"board_city",
}

const BOARD_CORRIDOR_REGIONS: Dictionary = {
	&"board_village": [&"village", &"lake", &"road"],
	&"board_market": [&"kpasar", &"kgate"],
	&"board_city": [&"kgate", &"kpasar", &"road"],
	&"board_dewan": [&"kpermukiman", &"kpasar", &"ibu_kota"],
	&"board_academy": [&"kakademi", &"desa_rempah", &"kpasar"],
	&"board_kbawah": [&"kbawah", &"kpasar", &"desa_pertanian"],
	&"board_ibukota": [&"ibu_kota", &"kpasar", &"desa_ternak", &"desa_pesisir"],
	&"board_ibu_kota": [&"ibu_kota", &"kpasar", &"desa_ternak", &"desa_pesisir"],
	&"board_pertanian": [&"desa_pertanian", &"kpasar", &"road"],
	&"board_rempah": [&"desa_rempah", &"kpasar", &"kakademi"],
	&"board_ternak": [&"desa_ternak", &"desa_pesisir", &"ibu_kota"],
	&"board_pesisir": [&"desa_pesisir", &"swamp", &"ibu_kota"],
	&"board_road": [&"road", &"village", &"desa_pertanian", &"desa_rempah", &"kgate", &"kpasar"],
	&"board_river": [&"river", &"lake", &"swamp", &"village"],
	&"board_meadow": [&"meadow", &"desa_ternak", &"kpasar", &"road"],
}

const BRANCH_NEWS_ORDER: PackedStringArray = [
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

const BRANCH_NEWS_HEADLINES: Dictionary = {
	"bm1_pajak_ditinjau_istana": "Edisi Lumbung & Istana: Ratu Wali Nirmala menangguhkan denda Lumbung Barat dan membuka audit pajak; petani lega, tetapi pasokan Pasar Lumina sempat tersendat.",
	"bm1_kuota_kompromi_aktif": "Edisi Dewan & Pasar: Widya dan Prawira meneken kuota gandum kompromi; harga tepung dan gaji penjaga gerbang aman, tetapi margin petani tetap sempit.",
	"bm1_jalur_pangan_terbuka": "Edisi Kota Bawah: Gandum Bu Prapti dan Kang Jati kini mengalir ke Dapur Umum Guru Lestari; antrean mereda, tetapi razia gerbang diperketat.",
	"bm2_kontrak_galih_aktif": "Edisi Niaga Desa: Kontrak terbatas Galih memulihkan stok garam dan perkakas serta menjaga kandang Mahesa; ronda mencatat pengumpul liar mengintip tepi hutan.",
	"bm2_jalur_tikus_disegel": "Edisi Gerbang Timur: Kapten Bratasena menyegel jalan tikus dan memotong penyelundupan kristal; Galih kena denda makelar dan Desa Ternak diaudit ketat.",
	"bm2_peti_bertanda_dilacak": "Edisi Investigasi Pasar: Pelacakan peti bertanda membongkar kuota bayangan sampai catatan Dananjaya; bukti di tangan Garnisun, preman makelar meresahkan kuli.",
	"bm3_ekologi_pulih_keras": "Edisi Ekologi & Pesisir: Panen liar di lereng Nimas dihentikan dan palang dermaga selatan ditutup; lumut lumen pulih cepat, tetapi botol kaca langka.",
	"bm3_manifes_timur_terbuka": "Edisi Akademi & Teluk: Manifes Benua Timur dari Duta Soraya dibaca peneliti Akademi, kayu dan obat tiba di Desa Pesisir; lereng rempah pulih lebih lambat.",
	"bm_nota_widya_diam": "Edisi Dewan & Gerbang: Widya memastikan gaji penjaga gerbang dan subsidi gandum cair tepat waktu, namun kabar satu peti kristal bercap kuningan lolos beredar.",
	"bm_nota_bratasena_buka": "Edisi Gerbang & Serikat: Kapten Bratasena membongkar peti gelap bercap kuningan dan menuntut audit terbuka; Serikat Prawira membekukan pinjaman Balai Dewan.",
	"bm_buku_publikasi_terbuka": "Edisi Akademi & Publik: Kinanti dan Pangeran Cakra membuka buku data tandingan paku segel; warga menyambut baik, meski pedagang Pasar Lumina sempat resah.",
	"bm_buku_protokol_terkendali": "Edisi Akademi & Istana: Rektor Seno dan Ratu Nirmala menerapkan protokol riset terkendali demi pasar tenang; Kinanti tetap memantau lentera Kota Bawah.",
	"bm_sendaru_reformasi_cakra": "Edisi Istana & Sendaru: Pangeran Cakra mengesahkan wajib militer sukarela dan audit barak terbuka; lima desa bebas tarik paksa, regu jaga Sendaru menipis.",
	"bm_sendaru_pasokan_gandewa": "Edisi Garda Surya & Perbatasan: Panglima Gandewa mengamankan pasokan cepat ke Benteng Sendaru; pertahanan kokoh, namun ransum dan cukai desa tetap berat.",
	"bm_balai_mandiri_koperasi": "Edisi Balai Pemburu: Ketua Baskara memilih iuran koperasi lima desa dan kafilah; panggilan monster desa tetap didahulukan, namun dana bengkel Balai menipis.",
	"bm_balai_piagam_garnisun": "Edisi Balai & Garnisun: Balai Tapak Senja meneken Piagam Garnisun bersama Kapten Bratasena; baja dan gaji aman, namun patroli perbatasan menggeser pos desa.",
	"bm_kuil_rawat_warga": "Edisi Kuil & Desa: Pendeta Elian membagi panduan perawatan lentera ke perajin lima desa; desa kian mandiri, namun Katedral cemas kebocoran serpihan kristal.",
	"bm_kuil_jaga_katedral": "Edisi Katedral & Akademi: Uskup Vaelen dan Rektor Seno memusatkan stok serpihan lentera di kota; lentera kota stabil, namun desa luar makin bergantung kuota.",
}


static func _canonical_board_id(board_id: StringName) -> StringName:
	if BOARD_ALIAS_MAP.has(board_id):
		return BOARD_ALIAS_MAP[board_id] as StringName
	return board_id


static func _corridor_regions_for(board_id: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	var key_id: StringName = board_id if BOARD_CORRIDOR_REGIONS.has(board_id) else _canonical_board_id(board_id)
	var raw_list: Array = BOARD_CORRIDOR_REGIONS.get(key_id, [&"village", &"kpasar"]) as Array
	for reg_v: Variant in raw_list:
		out.append(reg_v as StringName)
	return out


static func _clean_dashes(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


static func _cargo_summary_names(cargo_items: Array, max_items: int = 3) -> String:
	var names: PackedStringArray = PackedStringArray()
	for it_v: Variant in cargo_items:
		if names.size() >= max_items:
			break
		var item_sn: StringName = StringName(str(it_v))
		if item_sn == &"":
			continue
		names.append(_clean_dashes(ItemDatabase.display_name(item_sn)))
	return ", ".join(names) if not names.is_empty() else "komoditas niaga"


static func _fleet_touches_corridor(st: Dictionary, corridor: Array[StringName]) -> bool:
	if st.is_empty() or corridor.is_empty():
		return false
	var orig: StringName = StringName(str(st.get("origin", &"")))
	var dst: StringName = StringName(str(st.get("dest", &"")))
	if corridor.has(orig) or corridor.has(dst):
		return true
	var stops_v: Variant = st.get("stops", [])
	if stops_v is Array:
		for sp_v: Variant in (stops_v as Array):
			var sp_sn: StringName = StringName(str(sp_v))
			if sp_sn != &"" and corridor.has(sp_sn):
				return true
	return false


static func _ordered_corridor_fleets(
	board_id: StringName,
	corridor: Array[StringName],
	source_fleets: Array[Dictionary]
) -> Array[Dictionary]:
	var canon_board: StringName = _canonical_board_id(board_id)
	var prefer_boat: bool = canon_board == &"board_river" or canon_board == &"board_pesisir"
	var primary_reg: Array[StringName] = []
	if not corridor.is_empty():
		primary_reg.append(corridor[0])
	var pri_pref: Array[Dictionary] = []
	var pri_rest: Array[Dictionary] = []
	var secondary: Array[Dictionary] = []
	for st: Dictionary in source_fleets:
		if not _fleet_touches_corridor(st, corridor):
			continue
		if not primary_reg.is_empty() and _fleet_touches_corridor(st, primary_reg):
			var is_boat: bool = StringName(str(st.get("mode", &"cart"))) == &"boat"
			if prefer_boat and is_boat:
				pri_pref.append(st)
			else:
				pri_rest.append(st)
		else:
			secondary.append(st)
	var out: Array[Dictionary] = []
	out.append_array(pri_pref)
	out.append_array(pri_rest)
	out.append_array(secondary)
	return out


static func _corridor_disrupted_fleet(board_id: StringName, gs: GameStateStore) -> Dictionary:
	if gs == null or gs.transport_sim == null:
		return {}
	var corridor: Array[StringName] = _corridor_regions_for(board_id)
	var disrupted: Array[Dictionary] = gs.transport_sim.get_disrupted_fleets()
	var ordered: Array[Dictionary] = _ordered_corridor_fleets(board_id, corridor, disrupted)
	if not ordered.is_empty():
		return ordered[0]
	return {}


static func live_trade_bulletin_for(board_id: StringName, gs: GameStateStore) -> String:
	if gs == null:
		return ""
	var corridor: Array[StringName] = _corridor_regions_for(board_id)
	var parts: PackedStringArray = PackedStringArray()

	if gs.transport_sim != null:
		var all_fleets: Array[Dictionary] = gs.transport_sim.get_all_fleet_states()
		var local_fleets: Array[Dictionary] = _ordered_corridor_fleets(board_id, corridor, all_fleets)

		var picked_disr: Dictionary = {}
		for st: Dictionary in local_fleets:
			if (st.get("status", &"en_route") as StringName) == &"disrupted":
				picked_disr = st
				break
		if picked_disr.is_empty():
			for st: Dictionary in all_fleets:
				if (st.get("status", &"en_route") as StringName) == &"disrupted":
					picked_disr = st
					break

		if not picked_disr.is_empty():
			var fwd_d: bool = bool(picked_disr.get("going_forward", true))
			var target_d: StringName = (picked_disr.get("dest", &"") as StringName) if fwd_d else (picked_disr.get("origin", &"") as StringName)
			var target_name_d: String = _clean_dashes(ContinentGeography.canonical_region_name(String(target_d)))
			var cargo_txt_d: String = _cargo_summary_names(picked_disr.get("cargo_items", []) as Array, 3)
			var disr_boat: bool = StringName(str(picked_disr.get("mode", &"cart"))) == &"boat"
			if disr_boat:
				parts.append("Perairan Rawan: %s arah %s terhadang (%s) - cek Suar Pantai." % [
					_clean_dashes(str(picked_disr.get("name", "Armada Air"))),
					target_name_d,
					cargo_txt_d,
				])
			else:
				parts.append("Jalur Rawan: %s arah %s terhadang (%s)." % [
					_clean_dashes(str(picked_disr.get("name", "Kafilah"))),
					target_name_d,
					cargo_txt_d,
				])
		else:
			var scan_pool: Array[Dictionary] = local_fleets if not local_fleets.is_empty() else all_fleets
			var picked_unload: Dictionary = {}
			var picked_rain: Dictionary = {}
			for st: Dictionary in scan_pool:
				var st_code: StringName = st.get("status", &"en_route") as StringName
				if picked_unload.is_empty() and (st_code == &"unloading" or float(st.get("wait_hours", 0.0)) > 0.0):
					picked_unload = st
				if picked_rain.is_empty() and st_code == &"delayed_rain":
					picked_rain = st
			if not picked_unload.is_empty():
				var fwd_u: bool = bool(picked_unload.get("going_forward", true))
				var at_reg: StringName = (picked_unload.get("origin", &"") as StringName) if fwd_u else (picked_unload.get("dest", &"") as StringName)
				var at_name: String = _clean_dashes(ContinentGeography.canonical_region_name(String(at_reg)))
				var unload_boat: bool = StringName(str(picked_unload.get("mode", &"cart"))) == &"boat"
				if unload_boat:
					parts.append("Arus Niaga: %s baru bersandar bongkar muat di dermaga %s." % [
						_clean_dashes(str(picked_unload.get("name", "Armada Air"))),
						at_name,
					])
				else:
					parts.append("Arus Niaga: %s baru tiba bongkar muat di %s." % [
						_clean_dashes(str(picked_unload.get("name", "Kafilah"))),
						at_name,
					])
			elif not picked_rain.is_empty():
				var fwd_r: bool = bool(picked_rain.get("going_forward", true))
				var to_reg_r: StringName = (picked_rain.get("dest", &"") as StringName) if fwd_r else (picked_rain.get("origin", &"") as StringName)
				var to_name_r: String = _clean_dashes(ContinentGeography.canonical_region_name(String(to_reg_r)))
				parts.append("Arus Niaga: %s menuju %s melambat karena hujan." % [
					_clean_dashes(str(picked_rain.get("name", "Kafilah"))),
					to_name_r,
				])
			elif not scan_pool.is_empty():
				var lead: Dictionary = scan_pool[0]
				var fwd_l: bool = bool(lead.get("going_forward", true))
				var to_reg_l: StringName = (lead.get("dest", &"") as StringName) if fwd_l else (lead.get("origin", &"") as StringName)
				var to_name_l: String = _clean_dashes(ContinentGeography.canonical_region_name(String(to_reg_l)))
				var lead_boat: bool = StringName(str(lead.get("mode", &"cart"))) == &"boat"
				if lead_boat:
					parts.append("Arus Niaga: %s berlayar lancar menuju %s." % [
						_clean_dashes(str(lead.get("name", "Armada Air"))),
						to_name_l,
					])
				else:
					parts.append("Arus Niaga: %s bergerak lancar menuju %s." % [
						_clean_dashes(str(lead.get("name", "Kafilah"))),
						to_name_l,
					])

	if gs.economy_sim != null:
		var demands: Array[Dictionary] = gs.economy_sim.get_urgent_demands()
		if not demands.is_empty():
			var chosen_demand: Dictionary = {}
			for dm: Dictionary in demands:
				var dm_reg: StringName = dm.get("region_id", &"") as StringName
				if corridor.has(dm_reg):
					chosen_demand = dm
					break
			if chosen_demand.is_empty():
				chosen_demand = demands[0]
			var dm_reg_id: StringName = chosen_demand.get("region_id", &"") as StringName
			var dm_reg_name: String = _clean_dashes(str(chosen_demand.get("region_name", ContinentGeography.canonical_region_name(String(dm_reg_id)))))
			var dm_items: PackedStringArray = PackedStringArray()
			for dm2: Dictionary in demands:
				if (dm2.get("region_id", &"") as StringName) == dm_reg_id and dm_items.size() < 3:
					var iid: StringName = dm2.get("item_id", &"") as StringName
					if iid != &"":
						dm_items.append(_clean_dashes(ItemDatabase.display_name(iid)))
			if not dm_items.is_empty():
				parts.append("Dicari Mendesak (%s): %s." % [dm_reg_name, ", ".join(dm_items)])

	if gs.has_guild_tax_exemption():
		parts.append("Izin Bebas Pungutan Serikat aktif (-10% dihapus di Pasar Kota).")

	return _clean_dashes(" ".join(parts))


static func pillar_edition_for(region_id: StringName) -> Dictionary:
	for ed: Dictionary in PILLAR_EDITIONS:
		if (ed["region_id"] as StringName) == region_id:
			return ed
	return {}


static func headline_for(board_id: StringName, gs: GameStateStore, weather_mode: StringName = &"clear") -> Dictionary:
	var day_num: int = gs.world_day if gs != null else 1
	var dow: int = gs.day_of_week() if gs != null else 0
	var day_label: String = gs.day_name() if gs != null else "Hari Cahaya"
	var edition: String = "Warta Lumina · Hari ke-%d (%s)" % [day_num, day_label]
	var lookup_board: StringName = board_id if DISTRICT_BULLETINS.has(board_id) else _canonical_board_id(board_id)

	var headline: String = ""
	var corridor_disr: Dictionary = _corridor_disrupted_fleet(board_id, gs)
	if not corridor_disr.is_empty():
		var disr_fwd: bool = bool(corridor_disr.get("going_forward", true))
		var disr_to: StringName = (corridor_disr.get("dest", &"") as StringName) if disr_fwd else (corridor_disr.get("origin", &"") as StringName)
		var disr_to_name: String = _clean_dashes(ContinentGeography.canonical_region_name(String(disr_to)))
		var disr_cargo_txt: String = _cargo_summary_names(corridor_disr.get("cargo_items", []) as Array, 3)
		var disr_is_boat: bool = StringName(str(corridor_disr.get("mode", &"cart"))) == &"boat"
		if disr_is_boat:
			headline = _clean_dashes("DARURAT JALUR PERAIRAN: %s menuju %s terhadang di perairan rawan saat mengangkut %s; nyalakan Suar Pantai terdekat untuk memulihkan pasokan!" % [
				str(corridor_disr.get("name", "Armada Air")),
				disr_to_name,
				disr_cargo_txt,
			])
		else:
			headline = _clean_dashes("DARURAT JALUR NIAGA: %s menuju %s terhadang di titik rawan saat mengangkut %s; pasokan tujuan mulai menipis!" % [
				str(corridor_disr.get("name", "Kafilah")),
				disr_to_name,
				disr_cargo_txt,
			])
	elif gs != null and gs.is_market_day():
		headline = str(MARKET_DAY_HEADLINES.get(lookup_board, MARKET_DAY_HEADLINES[&"board_market"]))
	elif lookup_board == &"board_academy" and gs != null and not gs.is_academy_study_day():
		headline = "Akhir Pekan Akademi (%s): Tidak ada jam kuliah wajib; para murid bersantai di kafe kampus dan Kolam Bintang sambil bertukar catatan." % day_label
	else:
		var world_news: Array[String] = _world_progress_news(gs)
		var local_list: Array = DISTRICT_BULLETINS.get(lookup_board, DISTRICT_BULLETINS[&"board_village"]) as Array
		var combined: Array[String] = []
		for wn: String in world_news:
			combined.append(wn)
		for ln: Variant in local_list:
			combined.append(str(ln))
		if not combined.is_empty():
			var idx: int = posmod(day_num - 1 + absi(String(lookup_board).hash()) % 3, combined.size())
			headline = combined[idx]

	var weather_note: String = "Prakiraan Cuaca: Cerah bersahabat untuk perjalanan kafilah dan pejalan kaki."
	if weather_mode == &"rain":
		weather_note = "Prakiraan Cuaca: Hujan turun; siapkan mantel atau berteduh di beranda dan paviliun."
	elif weather_mode == &"snow":
		weather_note = "Prakiraan Cuaca: Salju dingin menyelimuti utara; kenakan pakaian hangat sebelum mendaki."
	elif dow == 5:
		weather_note = "Info Pekan: Besok adalah Hari Pasar Lumina! Ongkos kafilah dipotong separuh dan lapak lima desa berkumpul."

	var trade_note: String = live_trade_bulletin_for(board_id, gs)

	return {
		"edition": edition,
		"headline": _clean_dashes(headline),
		"weather_note": weather_note,
		"trade_note": trade_note,
	}


static func branch_news_headlines(gs: GameStateStore) -> Array[String]:
	var list: Array[String] = []
	if gs == null:
		return list
	for flag_key: String in BRANCH_NEWS_ORDER:
		if bool(gs.flags.get(flag_key, false)):
			var raw_line: String = str(BRANCH_NEWS_HEADLINES.get(flag_key, ""))
			if not raw_line.is_empty():
				list.append(_clean_dashes(raw_line))
	return list


static func _world_progress_news(gs: GameStateStore) -> Array[String]:
	var list: Array[String] = []
	if gs == null:
		return list
	list.append_array(branch_news_headlines(gs))
	if bool(gs.flags.get("boss_witch", false)):
		list.append("Kabar Benua: Kabut racun Morgath di Rawa Senja akhirnya reda; air Sungai Senja perlahan jernih kembali hingga dermaga Desa Pesisir.")
	if bool(gs.flags.get("boss_golemk", false)):
		list.append("Kabar Benua: Golem Purba di Gua Batu kembali tenang; para peneliti dan pemburu memperingatkan bahaya mencongkel urat kristal tambang tua.")
	if bool(gs.flags.get("boss_kryos", false)):
		list.append("Kabar Benua: Badai salju Puncak Beku melunak setelah Naga Es Kryos ditenangkan bersama Penjaga Nila; jalur celah utara kembali terbuka.")
	if bool(gs.flags.get("snow_braziers_blessed", false)):
		list.append("Kabar Benua: Obor-obor kuno Pegunungan Tulang Naga kembali menyala terang, memandu rombongan pendaki dan pengangkut kayu utara.")
	if bool(gs.flags.get("meadow_chimes_harmonized", false)):
		list.append("Kabar Benua: Lonceng Angin Padang Angin kembali berdenting selaras; Pak Joko dan petani sabana melaporkan panen gandum membaik.")
	if GuildCommissionDatabase.completed_total(gs) >= 3:
		list.append("Kabar Balai Pemburu: Kerja sama para pemburu dan pengawal kafilah melancarkan pengiriman komoditas lintas pos pekan ini.")
	if bool(gs.flags.get("lake_lanterns_blessed", false)):
		list.append("Kabar Benua: Lentera Cermin di tepian Danau Cermin kembali berkilau tenang di bawah penjagaan Pendeta Elian.")
	if bool(gs.flags.get("swamp_wards_purified", false)):
		list.append("Kabar Benua: Segel pemurnian di tepian Rawa Senja aktif kembali atas bantuan Pertapa Sura; udara tenggara kian bersih.")
	if int(gs.flags.get("env_traps_harvested", 0)) >= 1 or AnglerGuildDatabase.completed_orders(gs) >= 2:
		list.append("Kabar Niaga: Tangkapan ikan Sungai Senja menuju rumah garam dan rak asap Desa Pesisir kembali pulih.")
	if bool(gs.flags.get("boss_slaver_captain", false)) or bool(gs.flags.get("boss_goblin_king", false)):
		list.append("Kabar Benua: Komplotan Bandit Penjarah Hutan Dalam berhasil dibubarkan bersama pemburu selatan; jalur ke Desa Lumina kini jauh lebih aman.")
	if bool(gs.flags.get("boss_squeen", false)):
		list.append("Kabar Benua: Koloni jamur raksasa di pedalaman Hutan Dalam mereda; jalur pemburu dan pengumpul herba mulai pulih.")
	return list

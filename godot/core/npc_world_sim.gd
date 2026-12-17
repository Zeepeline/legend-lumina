class_name NpcWorldSim
extends RefCounted
## Mesin simulasi dunia NPC 2-lapisan ala Witchbrook ("Spellbound by Simulation"):
## 1) Persistensi NPC chunk: menyimpan posisi dunia, arah, dan kebutuhan NpcLife saat chunk dibongkar,
##    lalu terus menggerakkan mereka dengan biaya minimal (low-fidelity) di latar belakang sehingga
##    saat pemain kembali, NPC berada di posisi berjalan alaminya (nol teleportasi).
## 2) Komuter Lintas Distrik Kota Lumina: 5 warga kota yang benar-benar berjalan kaki menembus
##    perbatasan antar 5 distrik (kgate <-> kpasar <-> kakademi / kpermukiman / kbawah) lewat
##    graf jalan beraspal terverifikasi.
## 3) Rumor & status dunia: kabar warga per wilayah (21 wilayah aktif) yang ikut bergeser mengikuti
##    progres cerita, serta riak halus 3 Benang Merah (pangan & pajak, serpihan kristal, segel & ekologi).
##    Semua teks bebas en-dash, bebas pemujaan pahlawan, dan tidak membuka rahasia sebelum waktunya.

static var active: NpcWorldSim = null

const COMMUTER_SPAWN_DIST: float = 760.0
const COMMUTER_DESPAWN_DIST: float = 940.0
const LOW_FI_STEP_INTERVAL: float = 0.50
const MAX_STEP_DELTA: float = 5.0
const MAX_CLOCK_JUMP_HOURS: float = 48.0
const CLOCK_JUMP_SLICE_HOURS: float = 0.50
const COMMUTER_NIGHT_REST_START: float = 21.0
const COMMUTER_NIGHT_REST_END: float = 5.5
const COMMUTER_SHELTER_NIGHT_START: float = 22.5
const COMMUTER_SHELTER_NIGHT_END: float = 5.0
const COMMUTER_HEAVY_RAIN_THRESHOLD: float = 0.62
const COMMUTER_SHELTER_ARRIVE_DIST: float = 12.0

const COMMUTER_SHELTER_NODES: Array[StringName] = [
	&"perm_plaza",
	&"kgate_mid",
	&"kbw_center",
	&"acad_medallion",
	&"kgate_south",
]

const RAIN_DUTY_EXACT_NPCS: Dictionary = {
	"KaptenBratasena": true,
	"PemanahRaka": true,
	"PanglimaGandewa": true,
	"PengintaiLintang": true,
	"PemburuRaka": true,
	"PengawasGelanggang": true,
}

## Graf jalan beraspal bebas collision menghubungkan 5 distrik Kota Lumina dalam koordinat global.
const LEGACY_CITY_ROAD_NODES: Dictionary = {
	# Gerbang Kota (origin 1112, 160)
	&"kgate_south": Vector2(2412.0, 900.0),
	&"kgate_mid": Vector2(2412.0, 600.0),
	&"kgate_north": Vector2(2412.0, 280.0),
	&"kgate_gate_n": Vector2(2412.0, 222.0),
	# Pasar Lumina (origin 1612, -1040)
	&"kpasar_gate_s": Vector2(2412.0, 98.0),
	&"kpasar_south": Vector2(2412.0, -80.0),
	&"kpasar_plaza_s": Vector2(2412.0, -300.0),
	&"kpasar_plaza_sw": Vector2(2292.0, -320.0),
	&"kpasar_plaza_se": Vector2(2532.0, -320.0),
	&"kpasar_ring_w": Vector2(2272.0, -420.0),
	&"kpasar_ring_e": Vector2(2552.0, -420.0),
	&"kpasar_west_mid": Vector2(2172.0, -420.0),
	&"kpasar_east_mid": Vector2(2652.0, -420.0),
	&"kpasar_west_far": Vector2(1972.0, -420.0),
	&"kpasar_east_far": Vector2(2852.0, -420.0),
	&"kpasar_gate_w": Vector2(1674.0, -420.0),
	&"kpasar_gate_e": Vector2(3150.0, -420.0),
	&"kpasar_nw_turn": Vector2(2272.0, -602.0),
	&"kpasar_ne_turn": Vector2(2552.0, -602.0),
	&"kpasar_plaza_n": Vector2(2412.0, -602.0),
	&"kpasar_north": Vector2(2412.0, -736.0),
	&"kpasar_gate_n": Vector2(2412.0, -900.0),
	# Akademi Lumina (origin 1708, -2032)
	&"acad_gate_s": Vector2(2412.0, -1107.0),
	&"acad_south_fork": Vector2(2412.0, -1172.0),
	&"acad_se_turn": Vector2(2508.0, -1172.0),
	&"acad_se_walk": Vector2(2508.0, -1088.0),
	&"acad_medallion": Vector2(2412.0, -1272.0),
	&"acad_main_plaza": Vector2(2412.0, -1458.0),
	&"acad_east_walk": Vector2(2564.0, -1458.0),
	&"acad_cafe": Vector2(2804.0, -1088.0),
	# Permukiman Kota (origin 3212, -920)
	&"perm_gate_w": Vector2(3274.0, -420.0),
	&"perm_west": Vector2(3562.0, -400.0),
	&"perm_plaza": Vector2(3916.0, -400.0),
	&"perm_balai": Vector2(3562.0, -502.0),
	# Kota Bawah (origin 412, -920)
	&"kbw_gate_e": Vector2(1550.0, -400.0),
	&"kbw_east": Vector2(1392.0, -400.0),
	&"kbw_center": Vector2(1052.0, -400.0),
	&"kbw_south": Vector2(1052.0, -206.0),
	&"kbw_arena": Vector2(892.0, -206.0),
}

static var CITY_ROAD_NODES: Dictionary = _relocated_city_nodes()


static func _relocated_city_nodes() -> Dictionary:
	var nodes: Dictionary = {}
	for key: Variant in LEGACY_CITY_ROAD_NODES:
		var node_id: String = str(key)
		var rid: StringName = &"kpasar"
		if node_id.begins_with("kgate"):
			rid = &"kgate"
		elif node_id.begins_with("acad"):
			rid = &"kakademi"
		elif node_id.begins_with("perm"):
			rid = &"kpermukiman"
		elif node_id.begins_with("kbw"):
			rid = &"kbawah"
		nodes[key] = WorldLayout.legacy_to_world(LEGACY_CITY_ROAD_NODES[key] as Vector2, rid)
	return nodes


const CITY_ROAD_EDGES: Array[Array] = [
	[&"kgate_south", &"kgate_mid"],
	[&"kgate_mid", &"kgate_north"],
	[&"kgate_north", &"kgate_gate_n"],
	[&"kgate_gate_n", &"kpasar_gate_s"],
	[&"kpasar_gate_s", &"kpasar_south"],
	[&"kpasar_south", &"kpasar_plaza_s"],
	[&"kpasar_plaza_s", &"kpasar_plaza_sw"],
	[&"kpasar_plaza_s", &"kpasar_plaza_se"],
	[&"kpasar_plaza_sw", &"kpasar_ring_w"],
	[&"kpasar_plaza_se", &"kpasar_ring_e"],
	[&"kpasar_ring_w", &"kpasar_west_mid"],
	[&"kpasar_ring_e", &"kpasar_east_mid"],
	[&"kpasar_west_mid", &"kpasar_west_far"],
	[&"kpasar_west_far", &"kpasar_gate_w"],
	[&"kpasar_east_mid", &"kpasar_east_far"],
	[&"kpasar_east_far", &"kpasar_gate_e"],
	[&"kpasar_ring_w", &"kpasar_nw_turn"],
	[&"kpasar_ring_e", &"kpasar_ne_turn"],
	[&"kpasar_nw_turn", &"kpasar_plaza_n"],
	[&"kpasar_ne_turn", &"kpasar_plaza_n"],
	[&"kpasar_plaza_n", &"kpasar_north"],
	[&"kpasar_north", &"kpasar_gate_n"],
	[&"kpasar_gate_n", &"acad_gate_s"],
	[&"acad_gate_s", &"acad_south_fork"],
	[&"acad_south_fork", &"acad_medallion"],
	[&"acad_medallion", &"acad_main_plaza"],
	[&"acad_main_plaza", &"acad_east_walk"],
	[&"acad_south_fork", &"acad_se_turn"],
	[&"acad_se_turn", &"acad_se_walk"],
	[&"acad_se_walk", &"acad_cafe"],
	[&"kpasar_gate_e", &"perm_gate_w"],
	[&"perm_gate_w", &"perm_west"],
	[&"perm_west", &"perm_plaza"],
	[&"perm_west", &"perm_balai"],
	[&"kpasar_gate_w", &"kbw_gate_e"],
	[&"kbw_gate_e", &"kbw_east"],
	[&"kbw_east", &"kbw_center"],
	[&"kbw_center", &"kbw_south"],
	[&"kbw_south", &"kbw_arena"],
]

## 5 warga komuter persisten lintas distrik Kota Lumina.
const COMMUTER_DEFS: Array[Dictionary] = [
	{
		"id": &"KomuterPelajarNadia",
		"display_name": "Nadia (Pelajar Akademi)",
		"skin": "acad_student_f_v7",
		"speed": 35.0,
		"lines": [
			"Tiap pagi aku jalan dari Permukiman, lewat Distrik Pasar, terus naik ke Akademi Cahaya.",
			"Hari Pasar aku selalu mampir beli roti. Rotinya makin kecil, harganya malah makin besar.",
			"Kak Kinanti minta aku mencatat lentera mana yang paling cepat redup. Gang timur juara terus.",
		],
		"schedule": [
			{"start": 6.0, "end": 11.5, "node": &"acad_main_plaza", "activity": "Berangkat belajar ke Akademi Cahaya"},
			{"start": 11.5, "end": 15.0, "node": &"kpasar_plaza_se", "activity": "Makan siang hemat di Distrik Pasar"},
			{"start": 15.0, "end": 18.5, "node": &"acad_cafe", "activity": "Mengulang catatan di kedai Akademi"},
			{"start": 18.5, "end": 6.0, "node": &"perm_plaza", "activity": "Pulang ke Distrik Permukiman"},
		],
		"market_schedule": [
			{"start": 6.0, "end": 10.0, "node": &"acad_medallion", "activity": "Mengikuti forum pagi Akademi"},
			{"start": 10.0, "end": 17.5, "node": &"kpasar_plaza_se", "activity": "Menawar roti di Hari Pasar"},
			{"start": 17.5, "end": 6.0, "node": &"perm_plaza", "activity": "Pulang membawa belanjaan ke Permukiman"},
		],
	},
	{
		"id": &"KomuterKurirBima",
		"display_name": "Bima (Kurir Lintas Distrik)",
		"skin": "city_citizen_m_v7",
		"speed": 42.0,
		"carry_prop": &"peddler_pack",
		"lines": [
			"Surat dari Gerbang Kota sampai Akademi nggak boleh telat. Hujan pun aku tetap jalan.",
			"Belakangan banyak berkas bercap Balai Dewan buat gudang Serikat Dagang. Isinya? Bukan urusan kurir.",
			"Kalau mau titip kabar ke Kota Bawah, titip saja. Aku lewat sana tiap siang.",
		],
		"schedule": [
			{"start": 6.0, "end": 9.5, "node": &"acad_gate_s", "activity": "Mengantar surat ke Gerbang Akademi"},
			{"start": 9.5, "end": 13.0, "node": &"perm_balai", "activity": "Mengantar berkas ke Balai Dewan"},
			{"start": 13.0, "end": 16.5, "node": &"kbw_center", "activity": "Mengantar paket ke Kota Bawah"},
			{"start": 16.5, "end": 20.0, "node": &"kpasar_plaza_s", "activity": "Mengambil titipan di Distrik Pasar"},
			{"start": 20.0, "end": 6.0, "node": &"kgate_mid", "activity": "Kembali ke pos kurir Gerbang Kota"},
		],
	},
	{
		"id": &"KomuterPedagangSinta",
		"display_name": "Sinta (Pemasok Rempah)",
		"skin": "city_citizen_f_v7",
		"speed": 33.0,
		"carry_prop": &"goods_basket",
		"lines": [
			"Aku memasok rempah dari gudang Kota Bawah ke lapak-lapak Distrik Pasar.",
			"Kiriman dari Desa Rempah makin tipis. Kata Nimas, lerengnya butuh istirahat dulu.",
			"Menjelang malam lapak ditutup terpal, lalu aku pulang ke Kota Bawah. Lorongnya gelap, lenteranya cepat padam.",
		],
		"schedule": [
			{"start": 6.0, "end": 16.5, "node": &"kpasar_west_mid", "activity": "Memasok rempah ke Distrik Pasar"},
			{"start": 16.5, "end": 6.0, "node": &"kbw_center", "activity": "Pulang ke gudang Kota Bawah"},
		],
		"market_schedule": [
			{"start": 6.0, "end": 19.0, "node": &"kpasar_west_mid", "activity": "Berjualan rempah di Hari Pasar"},
			{"start": 19.0, "end": 6.0, "node": &"kbw_center", "activity": "Pulang ke Kota Bawah usai Hari Pasar"},
		],
	},
	{
		"id": &"KomuterSarjanaReno",
		"display_name": "Reno (Asisten Arsip)",
		"skin": "acad_student_m_v7",
		"speed": 34.0,
		"lines": [
			"Aku bolak-balik antara Arsip Akademi dan Balai Dewan untuk menyalin catatan kota.",
			"Rak terdalam Arsip masih disegel. Aku cuma boleh menyalin daftar isinya.",
			"Lewat alun-alun pasar, aku suka menghitung harga tepung di papan. Angkanya naik terus.",
		],
		"schedule": [
			{"start": 6.0, "end": 12.5, "node": &"perm_balai", "activity": "Menyalin arsip kota di Balai Dewan"},
			{"start": 12.5, "end": 19.0, "node": &"acad_main_plaza", "activity": "Menyusun catatan di Akademi Cahaya"},
			{"start": 19.0, "end": 6.0, "node": &"acad_medallion", "activity": "Kembali ke asrama Akademi"},
		],
	},
	{
		"id": &"KomuterPengelanaTaro",
		"display_name": "Taro (Pelintas Kafilah)",
		"skin": "pengelana_v7",
		"speed": 34.0,
		"carry_prop": &"peddler_pack",
		"lines": [
			"Begitu sampai Gerbang Kota, aku langsung ke Distrik Pasar cari bekal.",
			"Jalan Raya Lama makin rawan. Kafilah sekarang berangkat bareng pemburu Balai Tapak Senja.",
			"Kapten Bratasena memeriksa peti kami satu per satu. Tapi gerobak Serikat kok lewat begitu saja, ya?",
		],
		"schedule": [
			{"start": 7.0, "end": 16.0, "node": &"kpasar_plaza_sw", "activity": "Mencari perbekalan di Distrik Pasar"},
			{"start": 16.0, "end": 7.0, "node": &"kgate_south", "activity": "Kembali ke pos kafilah Gerbang Kota"},
		],
	},
]

## Interior ikut wilayah luar tempat pintunya berada (rumor warga mengikuti wilayah induk).
const INTERIOR_PARENT: Dictionary = {
	&"inn": &"village", &"home": &"village", &"home_gallery": &"village",
	&"elderhome": &"village", &"linahome": &"village",
	&"temple": &"lake",
	&"kinn": &"kpasar", &"arsip": &"kakademi", &"garnisun_hall": &"kgate", &"arena": &"kbawah",
	&"balai_dewan": &"kpermukiman", &"cathedral_hall": &"kpermukiman", &"clinic_kitchen": &"kpermukiman",
}

## Lapisan dunia tiap wilayah: desa, kota, istana, atau alam liar.
const REGION_LAYER: Dictionary = {
	&"village": &"desa", &"desa_pertanian": &"desa", &"desa_rempah": &"desa",
	&"desa_ternak": &"desa", &"desa_pesisir": &"desa",
	&"kgate": &"kota", &"kpasar": &"kota", &"kpermukiman": &"kota", &"kakademi": &"kota", &"kbawah": &"kota",
	&"ibu_kota": &"istana",
	&"training_glade": &"liar", &"forest": &"liar", &"deepwood": &"liar", &"river": &"liar", &"lake": &"liar",
	&"meadow": &"liar", &"cave": &"liar", &"swamp": &"liar", &"snow": &"liar", &"road": &"liar",
}

## Kabar sehari-hari warga per wilayah (21 wilayah aktif). Riak halus 3 Benang Merah, tanpa membuka rahasia.
const REGION_RUMORS: Dictionary = {
	&"village": [
		"Rak Bu Sari makin kosong. Gerobak garam telat lagi.",
		"Galih rajin sekali mencatat. Katanya buat orang kota.",
		"Pak Besi bilang harga arang naik sejak jalur selatan sepi.",
		"Sore-sore, daun Pohon Induk kok kelihatan kurang bercahaya, ya?",
	],
	&"desa_pertanian": [
		"Lumbung putih harus penuh sebelum penagih pajak datang.",
		"Timbangan Serikat selalu berat sebelah, kata orang sini.",
		"Separuh panen ditarik buat ransum barak. Sisanya buat benih.",
		"Bu Prapti memang galak, tapi tak ada anak sini yang tidur lapar.",
	],
	&"desa_rempah": [
		"Bunga lentera di undakan atas makin malas mekar pas senja.",
		"Pengumpul kota membabat lumut sampai akarnya. Mana bisa tumbuh lagi?",
		"Nimas melarang siapa pun memetik di lereng utara minggu ini.",
		"Tabung lumut di rumah peramu, pendarnya tinggal separuh.",
	],
	&"desa_ternak": [
		"Kuda yang pulang dari jalur timur matanya merah, gelisah terus.",
		"Pajak kandang naik, pesanan wol dari kota malah turun.",
		"Jangan tanya soal gerobak yang lewat tengah malam, ya.",
		"Kalau lonceng kafilah Juragan Mahesa bunyi, berarti ada tamu jauh.",
	],
	&"desa_pesisir": [
		"Air dari hulu kadang bawa bau besi. Ikan pada minggir ke tengah.",
		"Semalam ada sekoci sandar tanpa lentera. Siapa, ya?",
		"Kelasi timur bilang, batu cahaya di negerinya juga meredup.",
		"Ikan asap laku, tapi kayu perbaikan perahu makin mahal.",
	],
	&"kgate": [
		"Kapten Bratasena memeriksa manifes peti satu per satu.",
		"Balai Pemburu Tapak Senja menempel makin banyak selebaran buruan.",
		"Monster di Jalan Raya Lama makin berani mendekati tembok.",
		"Gerobak berbendera Serikat lolos tanpa bongkar lagi. Aneh.",
	],
	&"kpasar": [
		"Harga gandum naik lagi. Kemarin masih bisa beli dua karung.",
		"Gudang Serikat penuh, tapi lapak tepung malah kosong.",
		"Saudagar Prawira hafal nama semua kuli. Itu yang bikin orang segan.",
		"Balai lelang Bastian kebanjiran barang dari jalur timur.",
	],
	&"kpermukiman": [
		"Lentera jalan di gang timur makin cepat redup tiap malam.",
		"Balai Dewan rapat sampai larut lagi. Katanya soal kas kota.",
		"Wakil Dewan Widya kelihatan capek sekali belakangan ini.",
		"Petisi harga tepung sudah tiga kali ditolak meja juru tulis.",
	],
	&"kakademi": [
		"Rak terdalam Arsip masih disegel. Rektor tak kasih izin.",
		"Kinanti mengukur lentera sambil menggerutu soal angka janggal.",
		"Prisma di tongkat Rektor Seno makin sering berkedip redup.",
		"Kalau ditanya soal kristal, para guru mendadak sibuk.",
	],
	&"kbawah": [
		"Antrean bubur di Dapur Umum makin panjang tiap pagi.",
		"Kang Jati bilang: bagi beras dulu, marahnya belakangan.",
		"Ada karung gandum tanpa nomor masuk lewat lorong basah.",
		"Lentera Kota Bawah selalu yang pertama padam.",
	],
	&"ibu_kota": [
		"Garda Surya berlatih sejak subuh. Ada apa, sih?",
		"Daftar wajib militer ditempel lagi di Lapangan Baris.",
		"Kapal dari Benua Timur makin sering sandar membawa utusan.",
		"Ratu Wali jarang menerima rakyat belakangan ini.",
	],
	&"training_glade": [
		"Ayunan yang rapi lebih berguna daripada ayunan yang keras.",
		"Penjaga Desa berlatih menahan gerbang berdua-dua.",
	],
	&"forest": [
		"Ambil kayu seperlunya. Hutan juga butuh waktu.",
		"Burung di hutan selatan kadang mendadak senyap.",
	],
	&"deepwood": [
		"Jangan masuk terlalu dalam tanpa pemandu.",
		"Batu reruntuhan Aurel di sini terasa dingin disentuh.",
	],
	&"river": [
		"Arus Sungai Senja deras sehabis hujan. Jangan dekat tepi.",
		"Barang hanyut sering tersangkut di batu-batu hilir.",
	],
	&"lake": [
		"Pantulan Danau Cermin terasa lebih pucat dari tahun lalu.",
		"Pendeta Elian merawat kuil itu sendirian sejak lama.",
	],
	&"meadow": [
		"Gandum kincir Pak Joko ditagih dua pihak sekaligus.",
		"Pengintai Lintang mencatat tiap kawanan monster yang lewat.",
	],
	&"cave": [
		"Bekas congkelan di dinding gua itu masih baru.",
		"Gema di lorong dalam kadang terdengar seperti napas berat.",
	],
	&"swamp": [
		"Kabut rawa bikin mata perih. Tutup hidungmu kalau lewat.",
		"Pertapa Sura tak suka tamu, tapi dia tahu jalan yang aman.",
	],
	&"snow": [
		"Angin Puncak Beku bisa membekukan jari dalam sekejap.",
		"Penjaga Nila hafal tiap celah es di lereng ini.",
	],
	&"road": [
		"Kafilah gandum kadang tertahan berhari-hari di jalan ini.",
		"Pos jaga Jalan Raya Lama kekurangan orang.",
	],
}

## Urutan kanonik 18 flag cabang Okta-Quest (8 BM1-BM3 + 4 Nota & Buku + 2 Sendaru + 2 Sumpah Balai + 2 Lentera Kuil).
const BRANCH_FLAG_ORDER: PackedStringArray = [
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

## Rumor warga reaktif per cabang Benang Merah di 5 Desa, 5 Distrik Kota Lumina, Ibu Kota, & jalur terkait.
const BRANCH_REGION_RUMORS: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		&"desa_pertanian": [
			"Surat peninjauan pajak dari Istana akhirnya turun. Benih tujuh ladang Bu Prapti selamat dari sitaan.",
		],
		&"meadow": [
			"Pak Joko ikut bersaksi soal cukai gilingan Padang Angin. Petani barat lega, walau pasar kota sempat gaduh.",
		],
		&"kpasar": [
			"Sejak Istana mengaudit buku pajak, gudang Serikat menahan karung tiga hari. Harga tepung sempat loncat sebelum mulai turun.",
		],
		&"kbawah": [
			"Pengawasan gerbang makin ketat selama audit pajak berjalan. Kiriman tak bernomor ke Dapur Umum jadi seret lagi.",
		],
		&"kpermukiman": [
			"Balai Dewan sibuk merapikan catatan cukai setelah surat dari Ibu Kota turun. Perawat Kenanga ikut menghitung ulang jatah pangan klinik.",
		],
		&"ibu_kota": [
			"Meja Bendahara Dananjaya mendadak ramai berkas audit gandum dari Desa Pertanian. Ratu Wali Nirmala turun tangan langsung.",
		],
		&"_desa": [
			"Kabar dari barat, Istana akhirnya meninjau ulang pajak gandum Desa Pertanian. Semoga pungutan desa lain ikut diringankan.",
		],
		&"_kota": [
			"Audit pajak dari Ibu Kota bikin pemeriksaan gerobak pangan di kota makin ketat, walau pasokan pasar sempat tersendat tiga hari.",
		],
	},
	"bm1_kuota_kompromi_aktif": {
		&"desa_pertanian": [
			"Lumbung Bu Prapti batal disita lewat kuota kompromi, tapi potongan harga Serikat bikin untung petani tetap tipis.",
		],
		&"meadow": [
			"Kincir Padang Angin tetap menggiling sesuai kuota baru Balai Dewan. Aman, meski petani mengeluh marginnya sempit.",
		],
		&"kpasar": [
			"Stok tepung Pasar Lumina stabil lagi sejak Saudagar Prawira dan Wakil Dewan Widya meneken kuota kompromi. Kuli gudang tak jadi dirumahkan.",
		],
		&"kpermukiman": [
			"Wakil Dewan Widya akhirnya bisa bernapas sedikit. Subsidi tepung cair, dan gaji penjaga gerbang aman sampai akhir musim.",
		],
		&"kbawah": [
			"Harga roti di kota memang tenang, tapi di Kota Bawah orang masih menggerutu karena timbangan tetap dipegang Serikat.",
		],
		&"kgate": [
			"Izin jalur cepat Serikat diperpanjang lewat nota kompromi. Gaji pos gerbang aman, meski sebagian penjaga masih masam.",
		],
		&"ibu_kota": [
			"Bendahara Dananjaya tampak puas melihat kuota kompromi Kota Lumina berjalan. Neraca pangan kota aman tanpa gejolak.",
		],
		&"_desa": [
			"Katanya Desa Pertanian dan Balai Dewan sepakat soal kuota gandum. Harga pasar stabil, walau petani masih harus berhemat.",
		],
		&"_kota": [
			"Kuota kompromi pangan meredakan gejolak harga roti di sekitar Akademi Cahaya, walau mahasiswa masih memperdebatkan monopoli Serikat.",
		],
	},
	"bm1_jalur_pangan_terbuka": {
		&"kbawah": [
			"Panci Dapur Umum Guru Lestari penuh lagi berkat karung gandum dari Desa Pertanian. Kang Jati minta warga tetap jaga lorong tetap tenang.",
		],
		&"desa_pertanian": [
			"Bu Prapti dan petani sini lega melihat beras sampai langsung ke Kota Bawah, meski gerobak harus ekstra waspada melewati razia gerbang.",
		],
		&"kpasar": [
			"Gudang penimbunan Serikat terbongkar dan talangan kas kota dibekukan. Lapak Pasar Lumina jadi tegang menunggu harga baru.",
		],
		&"kgate": [
			"Garnisun memperketat pemeriksaan tiap karung gandum yang melintas di Gerbang Kota sejak jalur pangan Kota Bawah dibuka.",
		],
		&"kpermukiman": [
			"Balai Dewan pusing tujuh keliling karena Serikat menahan pinjaman darurat, sementara Perawat Kenanga lega pasien lorong bawah tak lagi kelaparan.",
		],
		&"ibu_kota": [
			"Istana mulai membahas kebocoran cukai pangan Kota Lumina. Panglima Gandewa meminta patroli jalur barat diperketat.",
		],
		&"_desa": [
			"Kudengar petani Desa Pertanian mengirim gandum langsung ke Kota Bawah. Berani sekali, padahal razia pajak gerbang makin galak.",
		],
		&"_kota": [
			"Kabar jebolnya gudang penimbunan sampai ke Akademi Cahaya. Lorong Kota Bawah tertolong, tapi kas Balai Dewan ikut tersendat.",
		],
	},
	"bm2_kontrak_galih_aktif": {
		&"village": [
			"Rak kios Bu Sari penuh garam dan perkakas lagi sejak kontrak terbatas Galih jalan. Cuma Pemburu Raka makin sering mengusir pengumpul liar di tepi hutan.",
		],
		&"forest": [
			"Hati-hati di pinggiran Hutan Lumina. Sejak pasokan desa ramai lagi, pengumpul liar dari luar makin berani masuk mencari serpihan.",
		],
		&"desa_ternak": [
			"Kandang Juragan Mahesa luput dari penggeledahan dan dua puluh keluarga sini bisa bekerja lagi. Tak ada lagi kuda yang disewakan untuk peti gelap.",
		],
		&"kpasar": [
			"Kafilah timur dan pasokan desa berjalan lancar tanpa keributan audit. Saudagar Prawira senang barang tetap mengalir ke Pasar Lumina.",
		],
		&"kgate": [
			"Jalur timur kelihatan tenang di permukaan, tapi Kapten Bratasena masih curiga soal selisih tiga peti yang sempat lenyap di malam hari.",
		],
		&"ibu_kota": [
			"Kiriman kuda beban dan wol dari Desa Ternak tiba tepat waktu di Ibu Kota tanpa gangguan audit.",
		],
		&"_desa": [
			"Kios Desa Lumina mulai pulih lewat kontrak baru Galih dan kandang Desa Ternak selamat, meski pengumpul luar makin sering terlihat dekat hutan.",
		],
		&"_kota": [
			"Pasokan desa selatan ke Kota Lumina lancar kembali, walau peneliti Akademi Cahaya cemas mendengar pengumpul liar bermunculan di tepi hutan.",
		],
	},
	"bm2_jalur_tikus_disegel": {
		&"kgate": [
			"Kapten Bratasena akhirnya menyegel jalan tikus berbatu di koridor timur. Pengawal gerbang bekerja lembur memeriksa surat jalan tiap kafilah.",
		],
		&"desa_ternak": [
			"Jalan tikus timur resmi disegel Garnisun. Audit surat jalan bikin jadwal kafilah Juragan Mahesa tersendat, tapi kuda kami tak lagi pulang menggigil.",
		],
		&"village": [
			"Galih harus menanggung denda pembatalan dari makelar kota, untung Bu Sari dan Tetua Bram ikut membantu. Setidaknya tepi hutan kini bersih dari penyelundup.",
		],
		&"road": [
			"Sejak jalan tikus timur disegel Kapten Bratasena, patroli Jalan Raya Lama terasa jauh lebih tertib dan aman.",
		],
		&"kpasar": [
			"Audit ketat koridor timur memotong jalur gelap makelar, tapi sebagian kuli Pasar Lumina mengeluh kiriman barang timur jadi lambat.",
		],
		&"ibu_kota": [
			"Panglima Gandewa memuji penyegelan jalur gelap timur, sementara meja Bendahara Dananjaya mendadak sibuk menyusun ulang catatan pasokan.",
		],
		&"_desa": [
			"Penyelundupan kristal lewat jalan tikus timur diputus Garnisun. Hutan lebih aman, meski warga Desa Ternak harus menghadapi pemeriksaan ketat.",
		],
		&"_kota": [
			"Penyegelan jalan tikus timur oleh Kapten Bratasena bikin penyelundupan surut, walau ongkos angkut dari timur sempat melambat.",
		],
	},
	"bm2_peti_bertanda_dilacak": {
		&"kpasar": [
			"Gudang transit berstempel ganda di Pasar Lumina digerebek usai peti gelap bertanda lumut dilacak. Upah lembur kuli sempat susut dan preman makelar makin galak.",
		],
		&"kakademi": [
			"Kinanti menerima salinan jejak peti kristal yang mengarah sampai ke Ibu Kota. Para peneliti Akademi Cahaya mulai berani bicara lebih terbuka.",
		],
		&"kgate": [
			"Kapten Bratasena memegang bukti kertas soal kuota bayangan dari jalur timur. Penjagaan gerbang makin siaga mengantisipasi balasan preman makelar.",
		],
		&"ibu_kota": [
			"Bisik-bisik di pelataran istana makin santer soal nota kuota bayangan di meja Bendahara Dananjaya. Para juru tulis mendadak irit bicara.",
		],
		&"desa_ternak": [
			"Syukurlah kandang Desa Ternak tidak ikut dibongkar saat peti bertanda itu dilacak sampai ke kota. Jalan batu timur jauh lebih tenang sekarang.",
		],
		&"kbawah": [
			"Kabar kuota bayangan Istana sampai juga ke Kota Bawah. Kang Jati mengingatkan warga jangan terpancing preman Serikat yang sedang kalap.",
		],
		&"_desa": [
			"Katanya peti kristal gelap berhasil dilacak sampai ke catatan pejabat Ibu Kota. Peternak timur selamat, tapi orang Serikat sedang naik pitam.",
		],
		&"_kota": [
			"Terbongkarnya jejak kuota bayangan bikin rapat Balai Dewan memanas. Banyak pihak berjaga menghadapi balasan kaki tangan makelar.",
		],
	},
	"bm3_ekologi_pulih_keras": {
		&"desa_rempah": [
			"Pendar lumut lumen di teras Nimas mulai pulih sejak panen liar dihentikan. Botol kaca dari kota memang terputus, jadi peramu memakai guci tanah liat dulu.",
		],
		&"desa_pesisir": [
			"Palang dermaga selatan Desa Pesisir resmi diturunkan terhadap peti kristal gelap. Air teluk membaik, meski tiga perahu nelayan harus menunggu kayu tambal dari darat.",
		],
		&"kakademi": [
			"Rektor Seno menghargai penyitaan peti kristal di pesisir karena grafik pendar Akademi Cahaya mulai stabil, walau persediaan tabung kaca dan obat timur menipis.",
		],
		&"kpermukiman": [
			"Perawat Kenanga di Klinik Timur harus menghemat botol kaca dan obat demam sejak kiriman dari pelabuhan selatan menyusut.",
		],
		&"kpasar": [
			"Herba Desa Rempah dan ikan Desa Pesisir mulai melimpah lagi, tetapi makelar membalas dengan menaikkan harga barang kaca dan perkakas timur.",
		],
		&"ibu_kota": [
			"Utusan dagang Benua Timur menarik sebagian kapal obat dan baja setelah dermaga selatan menolak kiriman kristal. Ruang perbendaharaan ikut tegang.",
		],
		&"_desa": [
			"Lereng Desa Rempah dan teluk Desa Pesisir membaik cepat usai pengiriman kristal disita, walau barang kaca dari kota makin langka.",
		],
		&"_kota": [
			"Lentera kota tak lagi cepat meredup sejak pengiriman kristal diputus di Desa Pesisir, tetapi pasokan botol kaca dan obat luar jadi tipis.",
		],
	},
	"bm3_manifes_timur_terbuka": {
		&"kakademi": [
			"Kinanti dan peneliti Akademi Cahaya sibuk menyalin buku manifes Benua Timur dari Duta Soraya. Baru kali ini data gejala lintas laut terbuka selebar itu.",
		],
		&"desa_pesisir": [
			"Kayu perbaikan perahu dari Duta Soraya sudah diturunkan di dermaga Desa Pesisir, sementara pos pantai dijaga ketat usai dua peti kristal itu berlayar.",
		],
		&"desa_rempah": [
			"Nimas mengatur jadwal petik bergilir agar para buruh tetap bisa menebus obat tanpa mencabut akar. Lereng lumut pulih lebih pelan, tapi tak ada lagi panen nekat.",
		],
		&"kpermukiman": [
			"Peti obat demam dari dermaga selatan akhirnya sampai ke Klinik Timur milik Perawat Kenanga. Antrean pasien pelan-pelan berkurang.",
		],
		&"kbawah": [
			"Ibu buruh dari lorong sini sudah membaik berkat herba Desa Rempah, dan bocoran gudang penimbunan Serikat bikin harga pangan Kota Bawah lebih terkendali.",
		],
		&"kpasar": [
			"Lokasi gudang simpanan rahasia Serikat terbongkar oleh para buruh. Saudagar Prawira terpaksa menurunkan sebagian pungutan di Pasar Lumina.",
		],
		&"ibu_kota": [
			"Duta Soraya menyerahkan salinan penuh catatan pelayaran Benua Timur ke pihak Akademi Cahaya, sementara dermaga selatan dijaga ketat oleh prajurit.",
		],
		&"_desa": [
			"Kabar dari Desa Pesisir, kayu perahu dan obat masuk bersamaan dengan terbukanya manifes Benua Timur, meski kebun rempah butuh waktu lebih lama untuk pulih.",
		],
		&"_kota": [
			"Penjagaan arah pelabuhan selatan diperketat setelah salinan manifes Benua Timur beredar di Akademi Cahaya dan gudang penimbunan Serikat terbongkar.",
		],
	},
	"bm_nota_widya_diam": {
		&"kpermukiman": [
			"Wakil Dewan Widya berhasil mencairkan gaji gerbang dan subsidi gandum tepat waktu, meski raut mukanya tampak berat setiap kali melihat surat bercap kuningan.",
		],
		&"kgate": [
			"Gaji penjaga Gerbang Seribu Lentera memang aman bulan ini, tapi Kapten Bratasena geram karena satu peti kristal bercap kuningan dibiarkan lewat begitu saja.",
		],
		&"kpasar": [
			"Subsidi tepung di Pasar Lumina tetap cair berkat kesepakatan tenang Balai Dewan dan Serikat. Pedagang lega, meski kuli berbisik soal satu peti tertutup yang hilang dari catatan.",
		],
		&"kakademi": [
			"Kinanti mencatat lonjakan getaran kecil di sektor timur tepat pada malam satu peti bercap kuningan itu lolos dari gerbang kota.",
		],
		&"kbawah": [
			"Subsidi gandum membantu dapur warga tetap mengepul, tapi sebagian pekerja lorong curiga soal peti kristal yang melenggang tanpa diperiksa di gerbang.",
		],
		&"ibu_kota": [
			"Meja Bendahara Dananjaya tampak tenang setelah nota cap kuningan dari Kota Lumina selesai tanpa kegaduhan di ruang sidang.",
		],
		&"_desa": [
			"Kabar dari kota, subsidi gandum dan gaji pos gerbang aman, walau katanya ada satu peti kristal gelap yang lolos lewat jalur cepat.",
		],
		&"_kota": [
			"Kas Balai Dewan tidak jadi kolaps dan subsidi pangan cair, tetapi soal peti kristal yang lolos di gerbang masih jadi bahan bisik-bisik.",
		],
	},
	"bm_nota_bratasena_buka": {
		&"kgate": [
			"Kapten Bratasena akhirnya membongkar peti gelap bercap kuningan di depan saksi gerbang! Penjaga bangga, walau jatah uang makan pos pekan ini harus dihemat.",
		],
		&"kpermukiman": [
			"Balai Dewan lembur sepanjang malam menambal kas kota setelah Saudagar Prawira membekukan pinjaman darurat akibat penyitaan peti di gerbang.",
		],
		&"kpasar": [
			"Serikat Dagang menahan talangan dagang sementara usai peti bercap kuningan dibongkar di gerbang. Banyak pemilik lapak ikut gusar pada ulah makelar besar.",
		],
		&"kakademi": [
			"Rektor Seno dan Kinanti ikut mengamati serpihan kristal sitaan Kapten Bratasena yang terbukti tidak terdaftar pada manifes resmi kota.",
		],
		&"kbawah": [
			"Warga Kota Bawah memuji keberanian Kapten Bratasena membongkar peti gelap, sambil berjaga kalau harga kebutuhan pokok naik gara-gara Serikat menahan pinjaman.",
		],
		&"ibu_kota": [
			"Berita penyitaan peti bercap kuningan di gerbang Kota Lumina memicu teguran keras di pelataran Istana terhadap jalur bayangan perbendaharaan.",
		],
		&"_desa": [
			"Kudengar penjaga gerbang kota membongkar peti kristal gelap milik makelar besar. Pasar sempat ketat karena pinjaman dibekukan, tapi banyak yang mendukung.",
		],
		&"_kota": [
			"Pembongkaran peti bercap kuningan oleh Kapten Bratasena bikin Serikat Dagang murka dan menahan pinjaman kas kota, tapi kepercayaan warga pada gerbang pulih.",
		],
	},
	"bm_buku_publikasi_terbuka": {
		&"kakademi": [
			"Pelataran Akademi Cahaya ramai oleh peneliti yang menyalin buku data tandingan Kinanti dan Pangeran Cakra. Data paku segel dan catatan Benua Timur tak lagi ditutup-tutupi.",
		],
		&"kpasar": [
			"Begitu salinan buku data soal paku segel menyebar, sebagian pedagang Pasar Lumina sempat panik memborong garam dan minyak lampu sebelum akhirnya ditenangkan Dewan.",
		],
		&"kpermukiman": [
			"Wakil Dewan Widya dan para tetua permukiman sibuk meredam kecemasan warga setelah buku data tandingan Akademi dipublikasikan secara terbuka.",
		],
		&"kgate": [
			"Para pemburu Balai Tapak Senja menyambut baik keterbukaan data paku segel Kinanti karena jalur patroli rawan kini bisa dipetakan dengan jujur.",
		],
		&"kbawah": [
			"Untuk pertama kalinya warga Kota Bawah bisa membaca sendiri alasan lentera lorong sering meredup. Kang Jati menyebut keterbukaan Kinanti dan Cakra sangat membantu.",
		],
		&"ibu_kota": [
			"Ratu Wali Nirmala harus menggelar pengarahan terbuka bersama Duta Soraya untuk menenangkan bangsawan Istana usai publikasi buku data tandingan.",
		],
		&"_desa": [
			"Salinan kabar dari Akademi Cahaya soal gejala paku segel dan Benua Timur sudah sampai ke desa. Sempat bikin warga cemas, tapi lebih baik tahu kenyataannya.",
		],
		&"_kota": [
			"Publikasi terbuka buku data Kinanti dan Pangeran Cakra sempat bikin pasar resah, namun kini peneliti dan warga bisa saling berbagi fakta tanpa desas-desus.",
		],
	},
	"bm_buku_protokol_terkendali": {
		&"kakademi": [
			"Rektor Seno menjalankan protokol riset gabungan bersama utusan Benua Timur di balik pintu tertutup; suasana kampus tenang, tapi Kinanti tampak jarang terlihat di ruang baca utama.",
		],
		&"ibu_kota": [
			"Ratu Wali Nirmala dan Duta Soraya mengawal pertukaran catatan teknis secara senyap agar ketertiban benua terjaga tanpa memicu kepanikan di pasar.",
		],
		&"kpasar": [
			"Aktivitas Pasar Lumina berjalan normal tanpa gejolak harga; kebanyakan pedagang tidak tahu bahwa Akademi sedang meriset data tandingan secara diam-diam.",
		],
		&"kpermukiman": [
			"Warga Permukiman memuji ketenangan kota di bawah protokol Rektor Seno dan Istana, meski beberapa juru tulis merasa ada laporan penting yang disimpan rapat.",
		],
		&"kgate": [
			"Pos Gerbang Seribu Lentera menerima edaran teknis tanpa rincian panjang; arus kafilah tetap tertib dan bebas isu kepanikan.",
		],
		&"kbawah": [
			"Kinanti belakangan lebih sering turun ke lorong Kota Bawah bersama Kang Jati mencatat sendiri pendar lentera, karena rakyat bawah tak diberi akses protokol tertutup Akademi.",
		],
		&"_desa": [
			"Kota Lumina tampak tenang dan pasar tidak goyah, meski rumor dari pengelana bilang Akademi sedang meneliti catatan Benua Timur secara rahasia.",
		],
		&"_kota": [
			"Protokol terkendali Rektor Seno dan Ratu Wali Nirmala menjaga pasar tetap stabil, tetapi sebagian warga Kota Bawah bertanya-tanya kenapa hasilnya belum diumumkan.",
		],
	},
	"bm_sendaru_reformasi_cakra": {
		&"ibu_kota": [
			"Papan wajib militer di Lapangan Baris resmi diganti daftar sukarelawan setelah Pangeran Cakra dan Ksatria Wira membuka audit anggaran barak. Sebagian perwira Garda Surya masih mengkhawatirkan tipisnya regu Benteng Sendaru.",
		],
		&"kgate": [
			"Kapten Bratasena membantu Ksatria Wira mencatat sukarelawan perbatasan di Gerbang Seribu Lentera. Jalur utara diminta lebih waspada selama pergantian regu Benteng Sendaru berlangsung.",
		],
		&"kpasar": [
			"Pedagang Pasar Lumina bernapas lega karena buruh angkut muda tidak lagi cemas dipanggil paksa ke utara, meski kabar kesiapan barak Sendaru yang sempat menipis masih jadi obrolan warung.",
		],
		&"kpermukiman": [
			"Warga Permukiman dan juru tulis Balai Dewan memperbincangkan salinan audit anggaran barak Pangeran Cakra. Banyak orang tua lega anak-anak muda tidak lagi ditarik paksa.",
		],
		&"kbawah": [
			"Suasana lorong Kota Bawah jauh lebih reda sejak surat wajib militer paksa dicabut oleh Pangeran Cakra. Kang Jati mengingatkan pemuda bengkel tetap saling jaga tanpa terpancing isu perbatasan.",
		],
		&"desa_pertanian": [
			"Ladang Bu Prapti kembali ramai oleh tenaga muda yang batal ditarik paksa ke Benteng Sendaru. Panen musim ini akhirnya bisa dikerjakan tanpa kekurangan tangan.",
		],
		&"desa_ternak": [
			"Juragan Mahesa dan para peternak lega kuda beban serta anak muda kandang tidak lagi dirampas lewat surat tarik paksa, walau kusir utara tetap bergerak berkelompok.",
		],
		&"_desa": [
			"Kabar dari Ibu Kota, Pangeran Cakra mengesahkan wajib militer sukarela dan mengaudit anggaran barak. Desa bebas tarik paksa, meski barak Benteng Sendaru sempat kekurangan orang.",
		],
		&"_kota": [
			"Audit anggaran barak Pangeran Cakra dan jadwal sukarelawan Ksatria Wira meredakan keresahan wajib militer di kota, walau penjagaan Benteng Sendaru sedang dalam masa transisi tipis.",
		],
	},
	"bm_sendaru_pasokan_gandewa": {
		&"ibu_kota": [
			"Barisan Garda Surya dan kereta ransum berangkat penuh dari Lapangan Baris menuju Benteng Sendaru atas perintah Panglima Agung Gandewa dan kunci anggaran Bendahara Dananjaya.",
		],
		&"kgate": [
			"Iring-iringan logistik baja dan ransum menuju Benteng Sendaru melintas padat di Gerbang Seribu Lentera. Jalur strategis dijaga ketat Garda Surya, tapi pungutan gerobak terasa makin berat.",
		],
		&"kpasar": [
			"Pasokan gandum dan daging asap banyak tersedot untuk memenuhi kontrak darurat Benteng Sendaru. Harga di Pasar Lumina naik tipis akibat tarikan ransum desa yang diperketat.",
		],
		&"kpermukiman": [
			"Warga Permukiman merasa lebih aman mendengar Benteng Sendaru penuh terisi Garda Surya, tetapi meja Wakil Dewan Widya kembali dibanjiri surat keluhan cukai dari lima desa.",
		],
		&"kbawah": [
			"Tekanan tarikan ransum dan cukai untuk pasokan cepat Panglima Gandewa membuat harga bahan pokok di Kota Bawah ikut ketat; Dapur Umum Guru Lestari kembali bekerja ekstra keras.",
		],
		&"desa_pertanian": [
			"Gerobak setoran gandum untuk ransum Benteng Sendaru bertambah berat sejak neraca darurat Bendahara Dananjaya dikunci. Petani lega perbatasan aman, tapi cadangan benih makin tipis.",
		],
		&"desa_ternak": [
			"Kandang Desa Ternak kembali menanggung kewajiban sewa kuda beban dan cukai berat demi konvoi cepat Panglima Gandewa ke Benteng Sendaru.",
		],
		&"_desa": [
			"Benteng Sendaru kini berdiri kokoh dijaga Garda Surya, tetapi pungutan cukai dan tarikan ransum desa di bawah kebijakan Panglima Gandewa terasa makin berat.",
		],
		&"_kota": [
			"Pasokan cepat Panglima Gandewa dan Bendahara Dananjaya membuat perbatasan aman dari gangguan besar, namun keluhan beratnya cukai dan ransum desa terdengar di seluruh sudut kota.",
		],
	},
	"bm_balai_mandiri_koperasi": {
		&"kgate": [
			"Ketua Baskara menempelkan buku iuran koperasi lima desa di papan Balai Tapak Senja. Pemburu bebas mendahulukan panggilan rakyat, tapi Perakit Lingga harus memutar otak menambal bilah dengan dana bengkel tipis.",
		],
		&"village": [
			"Tetua Bram mengajak warga Desa Lumina ikut iuran hasil kebun untuk koperasi Balai Pemburu. Begitu ada gangguan babi hutan di pinggir ladang, regu Balai langsung datang tanpa menunggu izin barak kota.",
		],
		&"kpasar": [
			"Para kusir kafilah di Pasar Lumina senang iuran koperasi mereka dibalas pengawalan cepat oleh Balai Tapak Senja, meski pandai besi kota bilang pesanan baja baru dari Balai terpaksa dikurangi.",
		],
		&"kpermukiman": [
			"Warga Permukiman menghormati tekad Ketua Baskara menjaga kemandirian Balai Pemburu, walau beberapa pegawai Dewan mencemaskan kemampuan kas koperasi bila gelombang monster besar tiba bersamaan.",
		],
		&"kbawah": [
			"Di lorong Kota Bawah, Pemburu Yuda dan Kang Jati menukar besi bekas bengkel demi membantu bengkel Perakit Lingga yang sedang berhemat sejak Balai memilih jalur koperasi mandiri.",
		],
		&"ibu_kota": [
			"Di Ibu Kota, keputusan Balai Tapak Senja memilih koperasi mandiri dibahas dengan nada beragam; Panglima Gandewa menyayangkan celah koordinasi perbatasan, sedangkan Pangeran Cakra memuji semangat gotong royong desa.",
		],
		&"meadow": [
			"Pak Joko di Padang Angin lega pemburu Balai masih cepat menjawab panggilan ladang saat hama rimba turun, lalu menyisihkan sekantung tepung untuk dapur pemburu.",
		],
		&"_desa": [
			"Kabarnya Balai Pemburu Tapak Senja bertahan mandiri lewat iuran koperasi lima desa dan kafilah; panggilan monster kampung selalu cepat dijawab, walau dana senjata Balai sedang ketat.",
		],
		&"_kota": [
			"Keputusan Ketua Baskara menjaga Balai Tapak Senja tetap mandiri lewat koperasi disambut hangat warga biasa, meski kas baja dan perawatan senjata di bengkel Balai terlihat makin hemat.",
		],
	},
	"bm_balai_piagam_garnisun": {
		&"kgate": [
			"Piagam Garnisun kini tergantung di samping papan Balai Tapak Senja bersama tanda tangan Kapten Bratasena. Peti baja dan gaji pemburu aman setiap bulan, tapi perintah pos perbatasan selalu naik ke urutan teratas.",
		],
		&"village": [
			"Warga Desa Lumina mendengar Balai Pemburu kini ditopang baja dan gaji Garnisun; bagus bagi pemburu, tapi laporan gangguan monster di dekat desa kecil harus menunggu giliran setelah pos perbatasan beres.",
		],
		&"kpasar": [
			"Bengkel Pasar Lumina sibuk memasok baja tempa dan pelapis zirah sejak Balai Tapak Senja meneken Piagam Garnisun, sementara pedagang desa terpencil mengeluh ongkos sewa pengawal swasta naik.",
		],
		&"kpermukiman": [
			"Warga Permukiman merasa tenang melihat regu Balai Tapak Senja dan Kapten Bratasena berpatroli rapi dengan perlengkapan lengkap, meski surat keluhan desa pinggiran tentang lambatnya tanggapan makin sering mampir ke Balai Dewan.",
		],
		&"kbawah": [
			"Di Kota Bawah, beberapa pemburu muda lega menerima gaji tetap dari Piagam Garnisun, namun warga lorong khawatir aturan barak membuat Balai tidak lagi sebebas dulu menolong kampung kecil.",
		],
		&"ibu_kota": [
			"Panglima Agung Gandewa menyambut penandatanganan Piagam Garnisun Balai Tapak Senja sebagai penguat barisan perbatasan, sehingga kiriman baja dan barak dari Ibu Kota langsung mengalir teratur.",
		],
		&"meadow": [
			"Pak Joko melihat regu Balai berpiagam melintas gagah menuju jalur perbatasan utara, tetapi petani Padang Angin harus menunggu dua hari lebih lama saat meminta bantuan mengusir satwa liar dekat pagar gandum.",
		],
		&"_desa": [
			"Sejak Balai Tapak Senja meneken Piagam Garnisun, baja dan gaji pemburu memang terjamin, namun panggilan gangguan monster dari desa terpencil kini kerap kalah prioritas oleh pos perbatasan.",
		],
		&"_kota": [
			"Piagam Garnisun bersama Kapten Bratasena dan Panglima Gandewa menstabilkan gaji serta senjata Balai Tapak Senja, walau kabar tertundanya bantuan untuk desa jauh memicu perdebatan di kedai kota.",
		],
	},
	"bm_kuil_rawat_warga": {
		&"lake": [
			"Pendeta Elian menyalin panduan perawatan lentera kristal dan membagikannya langsung ke perajin lima desa di serambi Kuil Penjaga Cahaya. Warga lega bisa merawat pelita sendiri, walau ronda tepi danau kini makin waspada terhadap pemburu serpihan liar.",
		],
		&"village": [
			"Pak Besi dan Tetua Bram menerima salinan panduan rawat lentera dari Kuil Penjaga Cahaya. Desa Lumina tak perlu lagi menunggu kurir kota tiap kali pelita alun-alun berkedip, asal lemari serpihan dijaga rapat.",
		],
		&"kpermukiman": [
			"Di pelataran Katedral, Uskup Vaelen mengingatkan jemaat bahwa menyebarkan cara rawat paku segel ke banyak tangan berisiko memancing penjarah serpihan, walau sebagian warga menghargai kemandirian lima desa.",
		],
		&"kakademi": [
			"Kinanti membantu menyalin diagram perawatan lentera agar mudah dibaca perajin desa, sementara Rektor Seno mengingatkan agar Akademi tetap memantau celah kebocoran serpihan di pasar luar.",
		],
		&"kbawah": [
			"Perajin bengkel Kota Bawah menyambut gembira panduan terbuka Pendeta Elian karena mereka kini bisa merawat sendiri lentera lorong selatan tanpa menunggu antrean jatah atas.",
		],
		&"swamp": [
			"Pertapa Sura menuliskan catatan tanda retakan akar sebagai pelengkap panduan lentera warga agar perajin desa tahu kapan paku segel tidak boleh disentuh paksa.",
		],
		&"snow": [
			"Penjaga Nila mengirim catatan perawatan lentera tahan beku dari lereng utara untuk dibagikan ke lima desa bersama panduan Kuil Penjaga Cahaya.",
		],
		&"_desa": [
			"Kabarnya Pendeta Elian, Pertapa Sura, dan Penjaga Nila membagikan panduan perawatan lentera ke perajin lima desa; desa kian mandiri, meski Katedral cemas kebocoran serpihan ke pemburu liar.",
		],
		&"_kota": [
			"Pembagian panduan perawatan lentera ke lima desa disambut hangat warga kecil, tetapi di Katedral dan Akademi muncul kekhawatiran serpihan kristal makin sulit diawasi dari penjarah.",
		],
		&"_istana": [
			"Istana mencatat laporan Katedral atas panduan terbuka Pendeta Elian bagi perajin lima desa; kemandirian desa meredam keluhan kuota, namun panglima wilayah mencemaskan kebocoran serpihan ke pemburu liar.",
		],
	},
	"bm_kuil_jaga_katedral": {
		&"lake": [
			"Stok serpihan cadangan Kuil Penjaga Cahaya kini dicatat bersama Katedral dan Akademi. Pendar lentera kota stabil dan penjarah menjauh, meski Pendeta Elian mencemaskan lambatnya kuota perbaikan untuk desa pinggiran.",
		],
		&"village": [
			"Sejak perawatan lentera dipusatkan di Katedral dan Akademi, Desa Lumina harus menunggu kedatangan kurir resmi tiap pekan agar pelita tepi jalan kembali terang.",
		],
		&"kpermukiman": [
			"Lentera di sekitar Katedral dan Balai Dewan berpendar paling stabil sepanjang tahun berkat penjagaan terpusat Uskup Vaelen dan Rektor Seno, meski surat permintaan kuota dari desa luar menumpuk.",
		],
		&"kakademi": [
			"Rektor Seno dan juru rawat Katedral menata ruang simpan serpihan terkunci agar tidak bocor ke pemburu liar; kalibrasi lentera kota terjaga rapi sementara desa luar menunggu jadwal kiriman.",
		],
		&"kbawah": [
			"Lampu utama di tangga Kota Bawah memang lebih jarang padam di bawah perawatan terpusat Katedral, namun warga lorong pinggiran masih mengeluh giliran penggantian serpihan selalu datang paling akhir.",
		],
		&"swamp": [
			"Pertapa Sura menyayangkan penjagaan terpusat membuat warga desa tak lagi diajarkan membaca tanda paku segel sendiri, meski ia mengakui penjarah liar di sekitar jalur kuil berkurang.",
		],
		&"snow": [
			"Penjaga Nila mencatat kiriman serpihan resmi dari Katedral dan Akademi ke pos utara berjalan tertib, namun desa-desa kecil di lembah makin bergantung pada jadwal kurir kota.",
		],
		&"_desa": [
			"Katedral Uskup Vaelen dan Akademi Rektor Seno memusatkan stok serpihan lentera di kota agar aman dari penjarah; lentera kota stabil, tetapi desa luar makin bergantung pada kuota kiriman.",
		],
		&"_kota": [
			"Penjagaan terpusat Katedral dan Akademi membuat lentera Kota Lumina menyala stabil dan meredam pencurian serpihan, walau ketergantungan desa luar terhadap kuota kota jadi perbincangan hangat.",
		],
		&"_istana": [
			"Dewan Istana menerima laporan keamanan Uskup Vaelen dan Rektor Seno tentang pemusatan stok serpihan Katedral; penyelundupan mereda, namun permohonan tambahan kuota dari lima desa luar kian menumpuk.",
		],
	},
}

static var _adj_cache: Dictionary = {}
static var _road_node_ids: Array[StringName] = []
static var _road_node_points: PackedVector2Array = PackedVector2Array()
static var _path_cache: Dictionary = {}
static var _commuter_actor_refs: Dictionary = {}


## Wilayah luar untuk id peta mana pun (interior dipetakan ke wilayah induknya).
static func resolve_region(map_id: StringName) -> StringName:
	return INTERIOR_PARENT.get(map_id, map_id) as StringName


## Lapisan dunia wilayah: &"desa", &"kota", &"istana", &"liar", atau &"" bila tak dikenal.
static func region_layer(map_id: StringName) -> StringName:
	return REGION_LAYER.get(resolve_region(map_id), &"") as StringName


static func _flag(flags: Dictionary, key: String) -> bool:
	return bool(flags.get(key, false))


## Rumor warga dinamis khusus 18 cabang Benang Merah (Okta-Quest 8/8: BM1-BM3, Nota, Buku, Sendaru, Balai, Kuil) untuk [param region_id].
static func branch_rumors(region_id: StringName, gs: GameStateStore) -> Array[String]:
	if gs == null:
		return []
	return _branch_rumors_for_flags(resolve_region(region_id), gs.flags)


static func _branch_rumors_for_flags(rid: StringName, flags: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if flags.is_empty():
		return out
	var layer: StringName = REGION_LAYER.get(rid, &"") as StringName
	var layer_key: StringName = &""
	if layer == &"desa":
		layer_key = &"_desa"
	elif layer == &"kota":
		layer_key = &"_kota"
	elif layer == &"istana":
		layer_key = &"_istana"
	for flag_key: String in BRANCH_FLAG_ORDER:
		if not _flag(flags, flag_key):
			continue
		var entry: Dictionary = BRANCH_REGION_RUMORS.get(flag_key, {}) as Dictionary
		if entry.is_empty():
			continue
		var picked: Array = []
		if entry.has(rid):
			picked = entry[rid] as Array
		elif layer_key != &"" and entry.has(layer_key):
			picked = entry[layer_key] as Array
		for raw_line: Variant in picked:
			var line: String = str(raw_line)
			if not line.is_empty():
				out.append(line)
	return out


## Rumor & status dunia yang dibisikkan warga di [param map_id] sesuai progres cerita.
## Tahap: 3-6 = Bab 1A, 7 = serbuan malam, 8 = makam, 9-11 = pengejaran, 12-13 = Bab 2, 14 = Bab 3, 15-16 = Bab 4, 17+ = Bab 5.
static func region_rumors(map_id: StringName, stage: int, flags: Dictionary) -> Array[String]:
	var rid: StringName = resolve_region(map_id)
	var out: Array[String] = []
	for line: Variant in REGION_RUMORS.get(rid, []) as Array:
		out.append(str(line))
	var layer: StringName = REGION_LAYER.get(rid, &"") as StringName
	var captain_down: bool = _flag(flags, "boss_slaver_captain") or _flag(flags, "boss_gking") or _flag(flags, "boss_goblin_king")
	var golem_calm: bool = _flag(flags, "boss_golemk")
	var swamp_clear: bool = _flag(flags, "boss_witch") or _flag(flags, "ch2_morgath_resolved")
	var kryos_calm: bool = _flag(flags, "boss_kryos")

	# Desa Lumina: denyut Bab 1 (firasat, malam badai, duka, lalu bangkit pelan-pelan).
	if rid == &"village" or rid == &"training_glade":
		if stage >= 3 and stage <= 6:
			out.append("Pagar ladang Pak Darto rusak lagi. Bukan babi hutan, kayaknya.")
			out.append("Ada bekas sepatu bot berat di batas selatan. Bukan sepatu warga sini.")
			out.append("Anak yang hanyut dari sungai itu rajin juga, ya. Tak banyak omong.")
		elif stage == 7:
			out.append("Masuk rumah! Palang pintunya!")
			out.append("Jangan dekati lumbung, ada orang asing di sana!")
		elif stage >= 8 and stage <= 11:
			out.append("Desa jadi sunyi tanpa tawa Mila.")
			out.append("Ada makam kecil sekarang di bawah pohon timur laut.")
			out.append("Lumbung sudah dipalang ulang. Kami ronda bergiliran.")
			if stage >= 9:
				out.append("Semoga Pemburu Raka dan anak itu pulang dengan selamat.")
		elif stage >= 12:
			out.append("Penjaga Desa sekarang ronda berempat tiap malam.")
			out.append("Kadang aku masih menoleh ke alun-alun, menunggu Mila lari lewat.")
		if stage >= 12:
			out.append("Tetua Bram sering termenung di beranda sejak surat bersegel itu dibawa pulang.")
	if rid == &"forest" and stage >= 3 and stage <= 9 and not captain_down:
		out.append("Jejak roda di tanah lunak ini bukan punya gerobak penebang.")

	# Dampak pertarungan & penyelidikan terhadap wilayah lain.
	if captain_down and (rid == &"forest" or rid == &"deepwood" or rid == &"village"):
		out.append("Jalur gerobak di Hutan Lumina aman lagi untuk penebang.")
	if golem_calm:
		if rid == &"cave":
			out.append("Gua Batu sekarang sunyi. Penambang liar pun takut kembali.")
		elif rid == &"kpasar" or rid == &"kgate":
			out.append("Katanya penambang liar dari Gua Batu kabur ke kota.")
	if swamp_clear:
		if rid == &"swamp" or rid == &"river":
			out.append("Air Sungai Senja tak lagi menghitam. Lega rasanya.")
		elif rid == &"desa_pesisir":
			out.append("Sejak kabut rawa hilang, air teluk pelan-pelan jernih lagi.")
	elif rid == &"desa_pesisir" or rid == &"river":
		out.append("Ada lendir ungu tersangkut di jala. Dari hulu, pasti.")
	if kryos_calm and (rid == &"snow" or rid == &"meadow"):
		out.append("Badai di lereng utara mereda sejak obor tua itu menyala lagi.")

	# Riak 3 Benang Merah yang makin terasa seiring waktu.
	if stage >= 12:
		if layer == &"kota":
			out.append("Gerobak batu dari timur makin sering masuk lewat gerbang.")
		elif layer == &"desa":
			out.append("Orang Serikat datang lagi menawar harga panen. Makin murah saja.")
	if stage >= 15:
		if layer == &"kota" or layer == &"istana":
			out.append("Monster dekat tembok makin gelisah. Balai Pemburu kekurangan orang.")
		elif rid == &"lake":
			out.append("Kuil di tepi danau kembali didatangi orang. Ada apa, ya?")
	if stage >= 17 and rid == &"kakademi":
		out.append("Kudengar ada pengelana dari selatan diizinkan masuk Arsip. Jarang sekali.")
	out.append_array(_branch_rumors_for_flags(rid, flags))
	return out


## Pasangan obrolan warga (tanya-jawab) yang memantulkan 3 Benang Merah sesuai lapisan wilayah.
static func thread_banter_pairs(map_id: StringName, stage: int) -> Array[Dictionary]:
	var layer: StringName = region_layer(map_id)
	var pairs: Array[Dictionary] = []
	match layer:
		&"desa":
			pairs.append({"ask": "Gerobak Serikat lewat lagi semalam.", "ask_emote": &"alert", "reply": "Tanpa bendera, kan? Aku juga lihat.", "reply_emote": &"alert"})
			pairs.append({"ask": "Harga gandum di kota naik, beli dari kita ditekan.", "ask_emote": &"wave", "reply": "Kita yang tanam, mereka yang untung.", "reply_emote": &"tea"})
		&"kota":
			pairs.append({"ask": "Tepung naik dua keping lagi.", "ask_emote": &"alert", "reply": "Gudang penuh, lapak kosong. Aneh, kan?", "reply_emote": &"idea"})
			pairs.append({"ask": "Lentera gang kita padam duluan lagi.", "ask_emote": &"star", "reply": "Minyaknya sama, nyalanya beda. Entahlah.", "reply_emote": &"idea"})
		&"istana":
			pairs.append({"ask": "Daftar wajib militer ditempel lagi.", "ask_emote": &"alert", "reply": "Semoga nama adikku tak ada di sana.", "reply_emote": &"heart"})
		&"liar":
			pairs.append({"ask": "Monster di jalur ini makin gelisah.", "ask_emote": &"alert", "reply": "Jalan berdua saja, jangan sendirian.", "reply_emote": &"wave"})
	if stage >= 12 and layer != &"":
		pairs.append({"ask": "Kristal di kotak lentera kok makin pucat?", "ask_emote": &"star", "reply": "Kata orang Akademi cuma musim. Aku tak yakin.", "reply_emote": &"idea"})
	return pairs


## Balon ucapan ambient 5 komuter lintas distrik, ikut jadwal, cuaca, Hari Pasar, dan progres cerita.
static func commuter_barks(cid: StringName, stage: int, flags: Dictionary, market_day: bool, raining: bool) -> Array[String]:
	var out: Array[String] = []
	match cid:
		&"KomuterPelajarNadia":
			out.append("Telat sedikit, Guru bisa marah!")
			out.append("Lentera nomor tujuh redup lagi. Catat dulu.")
			if market_day:
				out.append("Rotinya tinggal sedikit, harus cepat!")
			if raining:
				out.append("Bukuku jangan sampai basah...")
			if _flag(flags, "bm3_manifes_timur_terbuka"):
				out.append("Kak Kinanti begadang menyalin manifes Benua Timur di Akademi Cahaya.")
			if _flag(flags, "bm3_ekologi_pulih_keras"):
				out.append("Lentera gang timur tak secepat kemarin redupnya. Lumayan!")
		&"KomuterKurirBima":
			out.append("Permisi, permisi! Surat mendesak!")
			out.append("Tiga berkas ke Balai Dewan, satu ke Kota Bawah...")
			if raining:
				out.append("Untung tas suratku berlapis lilin.")
			if _flag(flags, "bm1_pajak_ditinjau_istana"):
				out.append("Berkas audit pajak dari Ibu Kota tebal sekali hari ini.")
			if _flag(flags, "bm1_jalur_pangan_terbuka"):
				out.append("Gerbang diperketat, tapi Dapur Umum Kota Bawah tak lagi kehabisan beras.")
		&"KomuterPedagangSinta":
			out.append("Kunyitnya tinggal sekarung. Desa Rempah lagi seret.")
			out.append("Gudang Serikat beli murah, jual mahal. Ya sudahlah.")
			if market_day:
				out.append("Hari Pasar! Rempah segar, harga pas!")
			if _flag(flags, "bm1_kuota_kompromi_aktif"):
				out.append("Harga tepung stabil sejak kuota kompromi, walau untungnya tetap tipis.")
			if _flag(flags, "bm3_ekologi_pulih_keras"):
				out.append("Herba Desa Rempah mulai segar lagi, cuma botol kacanya susah dicari.")
		&"KomuterSarjanaReno":
			out.append("Salinan ini harus selesai sebelum Arsip tutup.")
			out.append("Angka di catatan kota dan catatan Akademi kok beda, ya?")
			if _flag(flags, "boss_golemk"):
				out.append("Ada laporan prasasti dari Gua Batu masuk Arsip. Guru-guru heboh.")
			if stage >= 17:
				out.append("Pengelana dari selatan itu boleh masuk Arsip? Jarang sekali.")
			if _flag(flags, "bm2_peti_bertanda_dilacak"):
				out.append("Ada catatan kuota bayangan masuk meja Balai Dewan. Semua juru tulis tegang.")
			if _flag(flags, "bm3_manifes_timur_terbuka"):
				out.append("Salinan catatan gejala Benua Timur sudah tiba di Akademi Cahaya.")
		&"KomuterPengelanaTaro":
			out.append("Pundakku pegal. Jalan Raya Lama tak ada habisnya.")
			out.append("Kalau ke selatan, ikut rombongan pemburu saja. Lebih aman.")
			if _flag(flags, "boss_witch") or _flag(flags, "ch2_morgath_resolved"):
				out.append("Kabut Rawa Senja sudah hilang, katanya. Jalur selatan bisa lancar lagi.")
			if _flag(flags, "bm2_kontrak_galih_aktif"):
				out.append("Kios Desa Lumina ramai lagi, tapi tepi hutan banyak pengumpul asing.")
			if _flag(flags, "bm2_jalur_tikus_disegel"):
				out.append("Jalan tikus timur disegel Kapten Bratasena. Antrean surat jalan jadi panjang.")
	return out

## State persisten NPC per chunk: "<home_region>|<npc_name>" -> Dictionary.
var _chunk_npcs: Dictionary = {}
var _chunk_npc_keys: Array[String] = []
## State persisten 5 komuter lintas distrik: StringName -> Dictionary.
var _commuters: Dictionary = {}
var _commuter_ids: Array[StringName] = []
var _sim_accum: float = 0.0
var _last_total_hour: float = -1.0
var _last_gs_day: int = -1
var _last_hour_of_day: float = -1.0


func _init() -> void:
	_ensure_adjacency()
	var gs: GameStateStore = GameStateStore.ref
	var init_h: float = _sanitize_hour(gs.world_hour if gs != null else 9.0)
	var init_dow: int = gs.day_of_week() if gs != null else 0
	_init_commuters(init_h, init_dow)


static func _sanitize_hour(hour: float) -> float:
	if is_finite(hour):
		return fposmod(hour, 24.0)
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and is_finite(gs.world_hour):
		return fposmod(gs.world_hour, 24.0)
	return 9.0


static func _current_rain_intensity(override_rain_intensity: float = -1.0) -> float:
	if is_finite(override_rain_intensity) and override_rain_intensity >= 0.0:
		return override_rain_intensity
	if WeatherOverlay.ref != null and is_finite(WeatherOverlay.ref.rain_intensity):
		return maxf(0.0, WeatherOverlay.ref.rain_intensity)
	return 0.0


static func _is_rain_duty_npc(npc_name: String) -> bool:
	if RAIN_DUTY_EXACT_NPCS.has(npc_name):
		return true
	return (
		npc_name.contains("Penjaga")
		or npc_name.contains("Prajurit")
		or npc_name.contains("Ksatria")
	)


static func _ensure_adjacency() -> void:
	if not _adj_cache.is_empty() and not _road_node_ids.is_empty():
		return
	_adj_cache.clear()
	_road_node_ids.clear()
	_road_node_points.clear()
	for k: Variant in CITY_ROAD_NODES:
		var nid: StringName = k as StringName
		var pt: Vector2 = CITY_ROAD_NODES[nid] as Vector2
		_adj_cache[nid] = []
		_road_node_ids.append(nid)
		_road_node_points.append(pt)
	for edge: Array in CITY_ROAD_EDGES:
		var a: StringName = edge[0] as StringName
		var b: StringName = edge[1] as StringName
		(_adj_cache[a] as Array).append(b)
		(_adj_cache[b] as Array).append(a)


static func nearest_road_node(world_pos: Vector2) -> StringName:
	_ensure_adjacency()
	if not world_pos.is_finite() or _road_node_ids.is_empty():
		return &"kpasar_plaza_s"
	var best_id: StringName = _road_node_ids[0]
	var best_d2: float = INF
	for i: int in _road_node_ids.size():
		var d2: float = world_pos.distance_squared_to(_road_node_points[i])
		if d2 < best_d2:
			best_d2 = d2
			best_id = _road_node_ids[i]
	return best_id


static func _nearest_shelter_node(world_pos: Vector2) -> StringName:
	_ensure_adjacency()
	if not world_pos.is_finite():
		return COMMUTER_SHELTER_NODES[0]
	var best_id: StringName = COMMUTER_SHELTER_NODES[0]
	var best_d2: float = INF
	for i: int in COMMUTER_SHELTER_NODES.size():
		var sid: StringName = COMMUTER_SHELTER_NODES[i]
		if not CITY_ROAD_NODES.has(sid):
			continue
		var p: Vector2 = CITY_ROAD_NODES[sid] as Vector2
		var d2: float = world_pos.distance_squared_to(p)
		if d2 < best_d2:
			best_d2 = d2
			best_id = sid
	return best_id


static func _find_road_path_cached(from_node: StringName, to_node: StringName) -> Array[Vector2]:
	_ensure_adjacency()
	if not CITY_ROAD_NODES.has(from_node) or not CITY_ROAD_NODES.has(to_node):
		var empty_path: Array[Vector2] = []
		return empty_path
	if _path_cache.has(from_node):
		var cached_bucket: Dictionary = _path_cache[from_node] as Dictionary
		if cached_bucket.has(to_node):
			return cached_bucket[to_node] as Array[Vector2]

	var out: Array[Vector2] = []
	if from_node == to_node:
		out.append(CITY_ROAD_NODES[to_node] as Vector2)
	else:
		var queue: Array[StringName] = [from_node]
		var prev: Dictionary = {from_node: &""}
		var head: int = 0
		var found: bool = false
		while head < queue.size():
			var cur: StringName = queue[head]
			head += 1
			if cur == to_node:
				found = true
				break
			for nb_var: Variant in _adj_cache.get(cur, []) as Array:
				var nb: StringName = nb_var as StringName
				if not prev.has(nb):
					prev[nb] = cur
					queue.append(nb)
		if not found:
			out.append(CITY_ROAD_NODES[to_node] as Vector2)
		else:
			var rev: Array[StringName] = []
			var step_n: StringName = to_node
			while step_n != &"":
				rev.append(step_n)
				step_n = prev.get(step_n, &"") as StringName
			rev.reverse()
			for nid: StringName in rev:
				out.append(CITY_ROAD_NODES[nid] as Vector2)

	var bucket: Dictionary = _path_cache.get(from_node, {}) as Dictionary
	bucket[to_node] = out
	_path_cache[from_node] = bucket
	return out


## Mencari rute node graf jalan terpendek (BFS ter-cache) antar 2 simpul di 5 distrik Kota Lumina.
static func find_road_path(from_node: StringName, to_node: StringName) -> Array[Vector2]:
	return _find_road_path_cached(from_node, to_node).duplicate()


func _sync_clock_anchor(safe_hour: float) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var day_num: int = maxi(1, gs.world_day) if gs != null else 1
	_last_gs_day = day_num
	_last_hour_of_day = safe_hour
	_last_total_hour = float(day_num - 1) * 24.0 + safe_hour


func _init_commuters(hour: float, dow: int) -> void:
	_commuters.clear()
	_commuter_ids.clear()
	var safe_hour: float = _sanitize_hour(hour)
	var safe_dow: int = posmod(dow, 7) if dow >= 0 else 0
	_sync_clock_anchor(safe_hour)
	var night_rest: bool = is_commuter_night_rest_hour(safe_hour)
	var eff_rain: float = _current_rain_intensity()
	for def: Dictionary in COMMUTER_DEFS:
		var cid: StringName = def["id"] as StringName
		_commuter_ids.append(cid)
		var slot: Dictionary = _commuter_slot_for(def, safe_hour, safe_dow)
		var start_node: StringName = slot.get("node", &"kpasar_plaza_s") as StringName
		var start_pos: Vector2 = CITY_ROAD_NODES.get(start_node, Vector2(2412.0, -300.0)) as Vector2
		var want_shelter: bool = should_commuter_shelter(cid, safe_hour, eff_rain)
		var shelter_target: StringName = &""
		var init_activity: String = str(slot.get("activity", "Berjalan melintasi Kota Lumina"))
		if want_shelter:
			shelter_target = _nearest_shelter_node(start_pos)
			start_node = shelter_target
			start_pos = CITY_ROAD_NODES.get(shelter_target, start_pos) as Vector2
			init_activity = (
				"Beristirahat malam di dalam ruangan"
				if is_commuter_deep_night_hour(safe_hour)
				else "Berteduh dari hujan deras"
			)
		var cp: StringName = def.get("carry_prop", &"") as StringName
		var init_path: Array[Vector2] = [start_pos]
		var existing_ref: WeakRef = _commuter_actor_refs.get(cid, null) as WeakRef
		var st: Dictionary = {
			"id": cid,
			"def": def,
			"world_pos": start_pos,
			"facing": "down",
			"target_node": start_node,
			"activity": init_activity,
			"carry_prop": cp,
			"carry_prop_active": cp != &"" and not night_rest and not want_shelter,
			"path": init_path,
			"path_idx": 0,
			"is_high_fi": false,
			"shelter_mode": want_shelter,
			"shelter_target_node": shelter_target,
			"sheltered_indoors": want_shelter,
			"_actor_hidden_by_shelter": false,
			"actor_ref": existing_ref,
		}
		_commuters[cid] = st
		if existing_ref != null:
			_sync_commuter_actor_shelter(cid, st)


static func is_commuter_night_rest_hour(hour: float) -> bool:
	if not is_finite(hour):
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= COMMUTER_NIGHT_REST_START or h < COMMUTER_NIGHT_REST_END


static func is_commuter_deep_night_hour(hour: float) -> bool:
	if not is_finite(hour):
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= COMMUTER_SHELTER_NIGHT_START or h < COMMUTER_SHELTER_NIGHT_END


static func should_commuter_shelter(cid: StringName, hour: float, rain_intensity: float) -> bool:
	if is_commuter_deep_night_hour(hour):
		return true
	var ri: float = rain_intensity if is_finite(rain_intensity) else 0.0
	if ri >= COMMUTER_HEAVY_RAIN_THRESHOLD:
		if cid == &"KomuterKurirBima":
			return false
		return true
	return false


static func commuter_carry_prop(cid: StringName) -> StringName:
	for def: Dictionary in COMMUTER_DEFS:
		if (def["id"] as StringName) == cid:
			return def.get("carry_prop", &"") as StringName
	return &""


static func _apply_actor_shelter_visual(actor: Node, sheltered: bool) -> void:
	if actor == null or not is_instance_valid(actor):
		return
	if actor is CanvasItem:
		(actor as CanvasItem).visible = not sheltered
	var inter: Area2D = actor.get_node_or_null("Interactable") as Area2D
	if inter != null:
		inter.monitoring = not sheltered
		inter.monitorable = not sheltered
	if actor is CollisionObject2D:
		var co: CollisionObject2D = actor as CollisionObject2D
		if not actor.has_meta(&"_shelter_orig_layer") and co.collision_layer != 0:
			actor.set_meta(&"_shelter_orig_layer", co.collision_layer)
		if not actor.has_meta(&"_shelter_orig_mask") and co.collision_mask != 0:
			actor.set_meta(&"_shelter_orig_mask", co.collision_mask)
		if sheltered:
			co.collision_layer = 0
			co.collision_mask = 0
			if actor is CharacterBody2D:
				(actor as CharacterBody2D).velocity = Vector2.ZERO
		else:
			co.collision_layer = int(actor.get_meta(&"_shelter_orig_layer", 8))
			co.collision_mask = int(actor.get_meta(&"_shelter_orig_mask", 129))


func _resolve_commuter_actor(cid: StringName, st: Dictionary) -> Node:
	var wref: WeakRef = st.get("actor_ref", null) as WeakRef
	if wref != null:
		var obj: Object = wref.get_ref()
		if obj != null and is_instance_valid(obj) and obj is Node:
			return obj as Node
		st["actor_ref"] = null
	var sref: WeakRef = _commuter_actor_refs.get(cid, null) as WeakRef
	if sref != null:
		var sobj: Object = sref.get_ref()
		if sobj != null and is_instance_valid(sobj) and sobj is Node:
			st["actor_ref"] = sref
			return sobj as Node
		_commuter_actor_refs.erase(cid)
	return null


func _sync_commuter_actor_shelter(cid: StringName, st: Dictionary) -> void:
	var actor: Node = _resolve_commuter_actor(cid, st)
	var sheltered: bool = bool(st.get("sheltered_indoors", false))
	if actor == null:
		st["_actor_hidden_by_shelter"] = false
		return
	_apply_actor_shelter_visual(actor, sheltered)
	st["_actor_hidden_by_shelter"] = sheltered


func _update_commuter_shelter_arrival(cid: StringName, st: Dictionary, safe_hour: float, eff_rain: float) -> void:
	if not should_commuter_shelter(cid, safe_hour, eff_rain):
		var was_sheltered: bool = bool(st.get("sheltered_indoors", false)) or bool(st.get("_actor_hidden_by_shelter", false))
		st["shelter_mode"] = false
		st["shelter_target_node"] = &""
		st["sheltered_indoors"] = false
		if was_sheltered:
			_sync_commuter_actor_shelter(cid, st)
		return
	var cur_pos: Vector2 = st.get("world_pos", Vector2.ZERO) as Vector2
	if not cur_pos.is_finite():
		var fallback_n: StringName = st.get("target_node", &"kpasar_plaza_s") as StringName
		cur_pos = CITY_ROAD_NODES.get(fallback_n, Vector2(2412.0, -300.0)) as Vector2
		st["world_pos"] = cur_pos
	var shelter_node: StringName = st.get("shelter_target_node", &"") as StringName
	if shelter_node == &"" or not CITY_ROAD_NODES.has(shelter_node):
		shelter_node = _nearest_shelter_node(cur_pos)
		st["shelter_target_node"] = shelter_node
	var shelter_pos: Vector2 = CITY_ROAD_NODES[shelter_node] as Vector2
	var arrived: bool = cur_pos.distance_to(shelter_pos) <= COMMUTER_SHELTER_ARRIVE_DIST
	if arrived:
		st["carry_prop_active"] = false
	var prev_sheltered: bool = bool(st.get("sheltered_indoors", false))
	st["sheltered_indoors"] = arrived
	if arrived != prev_sheltered or arrived != bool(st.get("_actor_hidden_by_shelter", false)):
		_sync_commuter_actor_shelter(cid, st)


static func apply_commuter_actor_props(actor: Node, def: Dictionary) -> void:
	if actor == null or not is_instance_valid(actor):
		return
	var cid: StringName = def.get("id", &"") as StringName
	if cid == &"":
		cid = StringName(actor.name)
	if cid != &"":
		var wref: WeakRef = weakref(actor)
		_commuter_actor_refs[cid] = wref
		if active != null and active._commuters.has(cid):
			var st: Dictionary = active._commuters[cid] as Dictionary
			st["actor_ref"] = wref
			_apply_actor_shelter_visual(actor, bool(st.get("sheltered_indoors", false)))
			st["_actor_hidden_by_shelter"] = bool(st.get("sheltered_indoors", false))
	var cp: StringName = def.get("carry_prop", &"") as StringName
	if cp == &"":
		cp = commuter_carry_prop(cid)
	actor.set(&"carry_prop_override", cp)
	if cp != &"":
		actor.set_meta("carry_prop_kind", cp)
	elif actor.has_meta("carry_prop_kind"):
		actor.remove_meta("carry_prop_kind")
	if actor.is_inside_tree() and actor.has_method(&"_sync_work_fx"):
		actor.call(&"_sync_work_fx")


static func _commuter_slot_for(def: Dictionary, hour: float, dow: int) -> Dictionary:
	var h: float = _sanitize_hour(hour)
	var slots: Array = def.get("schedule", []) as Array
	if dow == 6 and def.has("market_schedule"):
		slots = def.get("market_schedule", slots) as Array
	for raw: Variant in slots:
		var sl: Dictionary = raw as Dictionary
		var s: float = float(sl.get("start", 0.0))
		var e: float = float(sl.get("end", 24.0))
		if s < e:
			if h >= s and h < e:
				return sl
		else:
			if h >= s or h < e:
				return sl
	return slots[0] as Dictionary if not slots.is_empty() else {}


static func _chunk_key(rid: StringName, npc_name: String) -> String:
	return "%s|%s" % [String(rid), npc_name]


func has_chunk_record(rid: StringName, npc_name: String) -> bool:
	return _chunk_npcs.has(_chunk_key(rid, npc_name))


func get_chunk_record(rid: StringName, npc_name: String) -> Dictionary:
	return _chunk_npcs.get(_chunk_key(rid, npc_name), {}) as Dictionary


func get_commuter_state(cid: StringName) -> Dictionary:
	return _commuters.get(cid, {}) as Dictionary


func all_commuter_ids() -> Array[StringName]:
	return _commuter_ids


## Dipanggil saat NPC masuk ke chunk aktif: kembalikan posisi & kebutuhan terakhir (tanpa teleportasi).
func restore_or_register_chunk_npc(rid: StringName, npc_name: String, initial_world_pos: Vector2,
		facing: String, speed: float, hour_offset: float, needs: Dictionary) -> Dictionary:
	var safe_pos: Vector2 = initial_world_pos if initial_world_pos.is_finite() else Vector2.ZERO
	var safe_spd: float = maxf(24.0, speed) if is_finite(speed) else 34.0
	var safe_off: float = hour_offset if is_finite(hour_offset) else 0.0
	var key: String = _chunk_key(rid, npc_name)
	if _chunk_npcs.has(key):
		var rec: Dictionary = _chunk_npcs[key] as Dictionary
		rec["is_high_fi"] = true
		return rec
	var fresh: Dictionary = {
		"key": key,
		"npc_name": npc_name,
		"home_region": rid,
		"world_pos": safe_pos,
		"facing": facing,
		"speed": safe_spd,
		"hour_offset": safe_off,
		"needs": needs.duplicate(true),
		"is_high_fi": true,
	}
	_chunk_npcs[key] = fresh
	_chunk_npc_keys.append(key)
	return fresh


## Simpan snapshot terbaru dari NpcActor aktif ke state persisten.
func snapshot_chunk_npc(rid: StringName, npc_name: String, world_pos: Vector2,
		facing: String, needs: Dictionary, mark_unloaded: bool = false) -> void:
	var key: String = _chunk_key(rid, npc_name)
	if not _chunk_npcs.has(key):
		var init_pos: Vector2 = world_pos if world_pos.is_finite() else Vector2.ZERO
		_chunk_npcs[key] = {
			"key": key,
			"npc_name": npc_name,
			"home_region": rid,
			"world_pos": init_pos,
			"facing": facing,
			"speed": 34.0,
			"hour_offset": 0.0,
			"needs": needs.duplicate(true),
			"is_high_fi": not mark_unloaded,
		}
		_chunk_npc_keys.append(key)
		return
	var rec: Dictionary = _chunk_npcs[key] as Dictionary
	if world_pos.is_finite():
		rec["world_pos"] = world_pos
	rec["facing"] = facing
	if not needs.is_empty():
		rec["needs"] = needs.duplicate(true)
	if mark_unloaded:
		rec["is_high_fi"] = false


## Sinkronkan posisi komuter dari node NpcActor aktif (High-Fidelity -> state persisten).
func sync_commuter_from_actor(cid: StringName, world_pos: Vector2, facing: String, high_fi: bool) -> void:
	if not _commuters.has(cid):
		return
	var st: Dictionary = _commuters[cid] as Dictionary
	if world_pos.is_finite():
		st["world_pos"] = world_pos
	st["facing"] = facing
	st["is_high_fi"] = high_fi
	var gs: GameStateStore = GameStateStore.ref
	var ref_h: float = _last_hour_of_day if _last_hour_of_day >= 0.0 else (gs.world_hour if gs != null else 9.0)
	var safe_h: float = _sanitize_hour(ref_h)
	_update_commuter_shelter_arrival(cid, st, safe_h, _current_rain_intensity())


func _remaining_commuter_waypoints(st: Dictionary) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var raw_path: Array = st.get("path", []) as Array
	var start_i: int = maxi(0, int(st.get("path_idx", 0)))
	for i: int in range(start_i, raw_path.size()):
		out.append(raw_path[i] as Vector2)
	return out


## Periksa apakah tujuan komuter berubah karena jam/hari/teduh, dan bangun rute jalan baru bila berubah.
func refresh_commuter_goal(cid: StringName, hour: float, dow: int, rain_intensity: float = -1.0) -> bool:
	if not _commuters.has(cid):
		return false
	var safe_hour: float = _sanitize_hour(hour)
	var safe_dow: int = posmod(dow, 7) if dow >= 0 else 0
	var eff_rain: float = _current_rain_intensity(rain_intensity)
	var st: Dictionary = _commuters[cid] as Dictionary
	var def: Dictionary = st["def"] as Dictionary
	var cur_pos: Vector2 = st.get("world_pos", Vector2.ZERO) as Vector2
	if not cur_pos.is_finite():
		var fallback_node: StringName = st.get("target_node", &"kpasar_plaza_s") as StringName
		cur_pos = CITY_ROAD_NODES.get(fallback_node, Vector2(2412.0, -300.0)) as Vector2
		st["world_pos"] = cur_pos

	var want_shelter: bool = should_commuter_shelter(cid, safe_hour, eff_rain)
	var want_node: StringName = &"kpasar_plaza_s"
	var want_act: String = "Berjalan melintasi Kota Lumina"
	if want_shelter:
		var locked_shelter: StringName = st.get("shelter_target_node", &"") as StringName
		if not bool(st.get("shelter_mode", false)) or locked_shelter == &"" or not CITY_ROAD_NODES.has(locked_shelter):
			locked_shelter = _nearest_shelter_node(cur_pos)
		st["shelter_mode"] = true
		st["shelter_target_node"] = locked_shelter
		want_node = locked_shelter
		want_act = (
			"Beristirahat malam di dalam ruangan"
			if is_commuter_deep_night_hour(safe_hour)
			else "Berteduh dari hujan deras"
		)
	else:
		if bool(st.get("shelter_mode", false)) or bool(st.get("sheltered_indoors", false)):
			st["shelter_mode"] = false
			st["shelter_target_node"] = &""
			st["sheltered_indoors"] = false
			_sync_commuter_actor_shelter(cid, st)
		var slot: Dictionary = _commuter_slot_for(def, safe_hour, safe_dow)
		if slot.is_empty():
			return false
		want_node = slot.get("node", &"kpasar_plaza_s") as StringName
		want_act = str(slot.get("activity", "Berjalan melintasi Kota Lumina"))

	var cp_kind: StringName = st.get("carry_prop", &"") as StringName
	if want_node == (st["target_node"] as StringName) and want_act == str(st["activity"]):
		_update_commuter_shelter_arrival(cid, st, safe_hour, eff_rain)
		var cur_path: Array = st.get("path", []) as Array
		var cur_idx: int = int(st.get("path_idx", 0))
		var moving_bg: bool = (
			not cur_path.is_empty()
			and cur_idx < cur_path.size()
			and cur_pos.distance_to(cur_path[cur_path.size() - 1] as Vector2) > 10.0
		)
		st["carry_prop_active"] = (
			cp_kind != &""
			and not bool(st.get("sheltered_indoors", false))
			and (moving_bg or not is_commuter_night_rest_hour(safe_hour))
		)
		return false

	var from_node: StringName = nearest_road_node(cur_pos)
	var new_path: Array[Vector2] = _find_road_path_cached(from_node, want_node)
	st["target_node"] = want_node
	st["activity"] = want_act
	st["path"] = new_path
	st["path_idx"] = 0
	_update_commuter_shelter_arrival(cid, st, safe_hour, eff_rain)
	st["carry_prop_active"] = (
		cp_kind != &""
		and not bool(st.get("sheltered_indoors", false))
		and (new_path.size() > 1 or not is_commuter_night_rest_hour(safe_hour))
	)
	if bool(st.get("is_high_fi", false)):
		var live_actor: Node = _resolve_commuter_actor(cid, st)
		if live_actor != null and live_actor.has_method(&"set_commuter_route"):
			live_actor.call(&"set_commuter_route", _remaining_commuter_waypoints(st), want_act)
	return true


func _step_single_slice(
	move_dt_sec: float,
	hours_dt: float,
	safe_hour: float,
	safe_dow: int,
	is_raining: bool,
	eff_rain: float,
	include_high_fi_commuters: bool
) -> void:
	# 1) NPC chunk yang sedang tidak di-load (Low-Fidelity persistence)
	for i: int in _chunk_npc_keys.size():
		var key: String = _chunk_npc_keys[i]
		var rec: Dictionary = _chunk_npcs[key] as Dictionary
		if bool(rec.get("is_high_fi", false)):
			continue
		var rid: StringName = rec["home_region"] as StringName
		var reg_rect: Rect2i = WorldLayout.get_rect(rid)
		if reg_rect.size == Vector2i.ZERO:
			continue
		var npc_name: String = str(rec["npc_name"])
		var raw_off: float = float(rec.get("hour_offset", 0.0))
		var h_eff: float = safe_hour + (raw_off if is_finite(raw_off) else 0.0)
		var slot: Dictionary = NpcScheduleDatabase.get_slot_for_hour(npc_name, h_eff, safe_dow)
		if slot.is_empty():
			continue
		var target_local: Vector2 = slot.get("pos", Vector2(reg_rect.size) * 0.5) as Vector2
		if is_raining and not _is_rain_duty_npc(npc_name):
			var night_s: Dictionary = NpcScheduleDatabase.get_slot_for_hour(npc_name, 2.0, safe_dow)
			if not night_s.is_empty():
				target_local = night_s.get("pos", target_local) as Vector2
		var target_world: Vector2 = Vector2(reg_rect.position) + target_local
		var cur_pos: Vector2 = rec["world_pos"] as Vector2
		if not cur_pos.is_finite():
			cur_pos = target_world
			rec["world_pos"] = cur_pos
		var raw_spd: float = float(rec.get("speed", 34.0))
		var spd: float = maxf(24.0, raw_spd) if is_finite(raw_spd) else 34.0
		var diff: Vector2 = target_world - cur_pos
		if diff.length() > 2.0:
			var next_pos: Vector2 = cur_pos.move_toward(target_world, spd * move_dt_sec)
			rec["world_pos"] = next_pos
			rec["facing"] = _dir_to_facing(diff)
		else:
			rec["facing"] = str(slot.get("facing", rec.get("facing", "down")))

		var needs: Dictionary = rec.get("needs", {}) as Dictionary
		var h_norm: float = fposmod(h_eff, 24.0)
		for n_key: String in NpcLife.NEEDS:
			var raw_v: float = float(needs.get(n_key, 0.3))
			var cur_v: float = raw_v if is_finite(raw_v) else 0.3
			var rise_r: float = float(NpcLife.RISE_PER_HOUR.get(n_key, 0.06))
			if n_key == "energy" and (h_norm >= 21.0 or h_norm < 6.0):
				cur_v = maxf(0.05, cur_v - 0.35 * hours_dt)
			else:
				cur_v = clampf(cur_v + rise_r * hours_dt * 0.65, 0.0, 0.95)
			needs[n_key] = cur_v
		rec["needs"] = needs

	# 2) Komuter lintas distrik Kota Lumina
	for i: int in _commuter_ids.size():
		var cid: StringName = _commuter_ids[i]
		var st: Dictionary = _commuters[cid] as Dictionary
		var is_hi: bool = bool(st.get("is_high_fi", false))
		if is_hi and not include_high_fi_commuters:
			refresh_commuter_goal(cid, safe_hour, safe_dow, eff_rain)
			_update_commuter_shelter_arrival(cid, st, safe_hour, eff_rain)
			continue
		if is_hi and include_high_fi_commuters:
			var pre_actor: Node = _resolve_commuter_actor(cid, st)
			if pre_actor is Node2D and (pre_actor as Node2D).global_position.is_finite():
				st["world_pos"] = (pre_actor as Node2D).global_position
		refresh_commuter_goal(cid, safe_hour, safe_dow, eff_rain)
		var path: Array = st.get("path", []) as Array
		var idx: int = int(st.get("path_idx", 0))
		var pos_c: Vector2 = st["world_pos"] as Vector2
		if not pos_c.is_finite():
			var fb_node: StringName = st.get("target_node", &"kpasar_plaza_s") as StringName
			pos_c = CITY_ROAD_NODES.get(fb_node, Vector2(2412.0, -300.0)) as Vector2
			st["world_pos"] = pos_c
		if not path.is_empty() and idx < path.size():
			var def: Dictionary = st["def"] as Dictionary
			var raw_spd_c: float = float(def.get("speed", 35.0))
			var spd_c: float = maxf(24.0, raw_spd_c) if is_finite(raw_spd_c) else 35.0
			var remain: float = spd_c * move_dt_sec
			while remain > 0.0 and idx < path.size():
				var wp: Vector2 = path[idx] as Vector2
				var dv: Vector2 = wp - pos_c
				var dist: float = dv.length()
				if dist <= remain:
					pos_c = wp
					remain -= dist
					idx += 1
					if dist > 0.5:
						st["facing"] = _dir_to_facing(dv)
				else:
					pos_c += dv.normalized() * remain
					st["facing"] = _dir_to_facing(dv)
					remain = 0.0
			st["world_pos"] = pos_c
			st["path_idx"] = idx
		_update_commuter_shelter_arrival(cid, st, safe_hour, eff_rain)
		var cp_bg: StringName = st.get("carry_prop", &"") as StringName
		st["carry_prop_active"] = (
			cp_bg != &""
			and not bool(st.get("sheltered_indoors", false))
			and (idx < path.size() or not is_commuter_night_rest_hour(safe_hour))
		)
		if is_hi and include_high_fi_commuters:
			var post_actor: Node = _resolve_commuter_actor(cid, st)
			if post_actor is Node2D:
				(post_actor as Node2D).global_position = pos_c
				post_actor.set(&"facing_dir", str(st["facing"]))
				if post_actor.has_method(&"set_commuter_route"):
					post_actor.call(&"set_commuter_route", _remaining_commuter_waypoints(st), str(st.get("activity", "")))


## Tick simulasi latar belakang (Low-Fidelity): murah CPU (dipanggil tiap 0.5 dtk),
## memajukan semua NPC chunk yang sedang tidak di-load & komuter (termasuk saat lompat jam tidur/kafilah).
func step_background(delta: float, hour: float, dow: int, is_raining: bool = false, rain_intensity: float = -1.0) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var step_dt: float = minf(delta, MAX_STEP_DELTA)
	var safe_hour: float = _sanitize_hour(hour)
	var safe_dow: int = posmod(dow, 7) if dow >= 0 else 0
	var eff_rain: float = _current_rain_intensity(rain_intensity)
	var eff_raining: bool = is_raining or eff_rain >= 0.15

	var gs: GameStateStore = GameStateStore.ref
	var cur_gs_day: int = maxi(1, gs.world_day) if gs != null else (_last_gs_day if _last_gs_day >= 1 else 1)
	if _last_total_hour < 0.0 or not is_finite(_last_total_hour) or _last_hour_of_day < 0.0:
		_sync_clock_anchor(safe_hour)

	var hour_jump: float = 0.0
	if gs != null and cur_gs_day < _last_gs_day:
		# Save lebih awal dimuat: resync anchor jam tanpa simulasi mundur.
		_sync_clock_anchor(safe_hour)
	elif gs != null and cur_gs_day > _last_gs_day:
		hour_jump = float(cur_gs_day - _last_gs_day) * 24.0 + (safe_hour - _last_hour_of_day)
	else:
		if safe_hour >= _last_hour_of_day - 0.0001:
			hour_jump = maxf(0.0, safe_hour - _last_hour_of_day)
		else:
			hour_jump = (24.0 - _last_hour_of_day) + safe_hour

	var base_hours_dt: float = step_dt / 25.0
	if is_finite(hour_jump) and hour_jump > base_hours_dt + 0.08:
		var clamped_jump: float = minf(hour_jump, MAX_CLOCK_JUMP_HOURS)
		var base_total: float = _last_total_hour
		var target_total: float = base_total + clamped_jump
		var total_day_end: int = int(floorf(target_total / 24.0))
		var cursor_h: float = base_total
		while cursor_h < target_total - 0.0001:
			var slice_h: float = minf(CLOCK_JUMP_SLICE_HOURS, target_total - cursor_h)
			cursor_h += slice_h
			var slice_clock: float = fposmod(cursor_h, 24.0)
			var slice_day_idx: int = int(floorf(cursor_h / 24.0))
			var slice_dow: int = posmod(safe_dow - (total_day_end - slice_day_idx), 7)
			_step_single_slice(
				slice_h * 25.0,
				slice_h,
				slice_clock,
				slice_dow,
				eff_raining,
				eff_rain,
				true
			)
		_last_gs_day = cur_gs_day
		_last_hour_of_day = safe_hour
		_last_total_hour = float(cur_gs_day - 1) * 24.0 + safe_hour if gs != null else target_total
		return

	_step_single_slice(step_dt, base_hours_dt, safe_hour, safe_dow, eff_raining, eff_rain, false)
	_last_gs_day = cur_gs_day
	_last_hour_of_day = safe_hour
	_last_total_hour = (
		float(cur_gs_day - 1) * 24.0 + safe_hour
		if gs != null
		else (_last_total_hour + maxf(base_hours_dt, hour_jump))
	)


func tick_throttled(delta: float, hour: float, dow: int, is_raining: bool = false, rain_intensity: float = -1.0) -> bool:
	if not is_finite(_sim_accum) or _sim_accum < 0.0:
		_sim_accum = 0.0
	if not is_finite(delta) or delta <= 0.0:
		return false
	_sim_accum = minf(_sim_accum + minf(delta, MAX_STEP_DELTA), MAX_STEP_DELTA)
	if _sim_accum < LOW_FI_STEP_INTERVAL:
		return false
	var step_dt: float = clampf(_sim_accum, 0.0, MAX_STEP_DELTA)
	_sim_accum = 0.0
	step_background(step_dt, hour, dow, is_raining, rain_intensity)
	return true


static func _dir_to_facing(v: Vector2) -> String:
	if absf(v.x) > absf(v.y):
		return "right" if v.x >= 0.0 else "left"
	return "down" if v.y >= 0.0 else "up"

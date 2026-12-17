class_name GuildCommissionDatabase
extends RefCounted
## Sistem Komisi Harian Balai Pemburu Tapak Senja & Warga di 5 Papan Warta Benua Lumina.
## Memilih 2 komisi harian deterministik per papan berdasarkan (world_day, board_id),
## memberikan bonus +25% Emas pada Hari Pasar, mencatat alasan ekologis & risiko lapangan,
## serta melacak pangkat pemburu bersama 8 tokoh Balai Pemburu & Garda Surya.

const GUILD_ROSTER_NOTES: Dictionary = {
	&"KetuaBaskara": {
		"title": "Ketua Balai Pemburu Tapak Senja",
		"rank": "Surya (Purnatugas)",
		"role_note": "Menjaga kemandirian Balai dari wajib militer Panglima Gandewa dan tekanan cap Serikat Dagang, sambil memastikan pemburu turun ke lapangan dengan kepala dingin dan bekal utuh.",
	},
	&"JuruKontrakTantri": {
		"title": "Juru Kontrak & Peringkat",
		"rank": "Pengurus",
		"role_note": "Menyaring setiap lembar buruan sebelum dipaku ke papan agar pemburu muda tidak terjerumus ke kontrak gelap tanpa keterangan makhluk maupun risiko medan.",
	},
	&"PerakitLingga": {
		"title": "Perakit Senjata & Quartermaster",
		"rank": "Pengurus",
		"role_note": "Merawat keseimbangan bilah, pasak gagang, dan pelapis zirah lima gaya tempur di tengah ketatnya jatah baja resmi dari Ibu Kota.",
	},
	&"PemburuDirga": {
		"title": "Pemburu Peringkat Surya (Bilah Abu)",
		"rank": "Surya",
		"role_note": "Menangani kontrak buruan berat di sekitar urat kristal dan reruntuhan sambil melacak pola migrasi monster yang makin nekat mendekati jalur kafilah.",
	},
	&"PengintaiLintang": {
		"title": "Pengintai & Pelacak Bestiarium",
		"rank": "Perak",
		"role_note": "Memetakan pergeseran habitat dari Padang Angin sampai Jalan Raya Lama bersama Pemburu Raka dan Nimas agar warga tahu kapan jalur aman dilalui.",
	},
	&"KsatriaDamar": {
		"title": "Vanguard Balai (Tembok Besi)",
		"rank": "Perak",
		"role_note": "Menahan barisan depan saat buruan besar mengamuk di dekat tambang atau gerbang, serta memastikan perlengkapan pelindung pemburu baru layak pakai.",
	},
	&"PemburuYuda": {
		"title": "Pemburu Muda Kota Bawah",
		"rank": "Besi",
		"role_note": "Mengambil kontrak pasokan dan pengawalan jarak dekat demi membantu dapur warga serta biaya obat di Kota Bawah, belajar bertahan hidup tanpa menempuh jalan pintas.",
	},
	&"KsatriaWira": {
		"title": "Pengawal Utama Garda Surya",
		"rank": "Garda Istana",
		"role_note": "Menjaga pelataran Ibu Kota Kerajaan sekaligus bertukar laporan keamanan koridor utara dengan Balai Pemburu ketika satwa liar mulai resah melintasi batas perbatasan.",
	},
	&"RektorSeno": {
		"title": "Rektor Akademi Cahaya",
		"rank": "Mitra Akademi",
		"role_note": "Memimpin kajian anomali pendar lentera dan arsip sejarah Akademi Cahaya; bekerja sama terbatas dengan Balai Pemburu untuk memperoleh sampel residu kristal tanpa mengusik urat utama.",
	},
}

const TAKE_FLAG_PREFIX: String = "comm_take_"
const DONE_FLAG_PREFIX: String = "comm_done_"

const BOARD_ALIASES: Dictionary = {
	&"board_guild": &"board_city",
	&"board_kgate": &"board_city",
	&"board_ibu_kota": &"board_ibukota",
}

const BRANCH_ADVISORY_ORDER: PackedStringArray = [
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

const BRANCH_GUILD_ADVISORIES: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		"flag": "bm1_pajak_ditinjau_istana",
		"author": &"JuruKontrakTantri",
		"author_label": "Juru Kontrak Tantri",
		"title": "Nota Audit Gerbang & Koridor Barat",
		"sector": "Gerbang Kota, Padang Angin, & Desa Pertanian",
		"note": "Audit pajak Istana atas Lumbung Barat Desa Pertanian meringankan denda petani, tetapi pemeriksaan surat jalan di Gerbang Kota dan jalur Padang Angin melambat sementara jalur informal ke Kota Bawah tersendat. Pemburu yang mengambil kontrak pengawalan wajib membawa salinan cap resmi Balai agar muatan pangan tidak tertahan petugas cukai.",
		"operational_effect": "Surat jalan cap Balai wajib dilampirkan pada kontrak pengawalan gandum koridor barat.",
	},
	"bm1_kuota_kompromi_aktif": {
		"flag": "bm1_kuota_kompromi_aktif",
		"author": &"PerakitLingga",
		"author_label": "Perakit Lingga",
		"title": "Nota Ransum & Perawatan Bilah",
		"sector": "Pasar Lumina & Bengkel Balai",
		"note": "Kuota kompromi Wakil Dewan Widya dan Saudagar Prawira menjaga pasokan tepung Pasar Lumina tetap rata sehingga ransum harian anggota Balai aman, namun margin petani tipis dan harga paku serta bijih bengkel belum turun. Lingga meminta setiap pemburu memeriksa pasak gagang dan mengasah bilah lebih rutin agar bengkel tidak kehabisan suku cadang baja.",
		"operational_effect": "Prioritas perawatan bilah lama dan penjatahan bijih besi di bengkel Balai.",
	},
	"bm1_jalur_pangan_terbuka": {
		"flag": "bm1_jalur_pangan_terbuka",
		"author": &"KetuaBaskara",
		"author_label": "Ketua Baskara",
		"title": "Arahan Kenetralan Razia Pangan",
		"sector": "Kota Bawah & Gerbang Seribu Lentera",
		"note": "Aliran gandum langsung dari Desa Pertanian bersama Bu Prapti dan Kang Jati meredakan antrean dapur warga Kota Bawah, tetapi Garnisun memperketat razia cukai dan Serikat menekan gerobak warga. Baskara menegaskan anggota Balai Tapak Senja tidak menerima upah penyitaan pangan dari Serikat maupun ikut mencegat rombongan warga.",
		"operational_effect": "Balai menolak kontrak penagihan cukai dan menjaga koridor aman dari gangguan monster saja.",
	},
	"bm2_kontrak_galih_aktif": {
		"flag": "bm2_kontrak_galih_aktif",
		"author": &"PengintaiLintang",
		"author_label": "Pengintai Lintang",
		"title": "Pemantauan Pengumpul Liar Hutan",
		"sector": "Tepi Hutan Lumina, Hutan Dalam, & Desa Ternak",
		"note": "Kontrak pasokan terbatas Galih memulihkan stok kios Desa Lumina dan menyelamatkan kandang kuda Desa Ternak, tetapi jejak pengumpul luar makin sering terlihat di pinggiran Hutan Lumina serta Hutan Dalam. Lintang meminta regu pengintai mencatat arah gerak mereka dan menjaga satwa hutan tidak terusik ke jalan kafilah.",
		"operational_effect": "Tambahan pos pantau pengumpul liar di pinggir hutan selatan dan jalur kafilah timur.",
	},
	"bm2_jalur_tikus_disegel": {
		"flag": "bm2_jalur_tikus_disegel",
		"author": &"KetuaBaskara",
		"author_label": "Ketua Baskara",
		"title": "Pengetatan Patroli Koridor Timur",
		"sector": "Jalan Raya Lama, Gerbang Timur, & Desa Ternak",
		"note": "Penyegelan jalan tikus berbatu oleh Kapten Bratasena memutus jalur penyelundupan peti kristal dan menenangkan pinggir hutan, namun audit surat jalan di Desa Ternak dan pengawasan koridor timur jauh lebih ketat. Baskara menyelaraskan giliran patroli Balai bersama pos gerbang agar pemburu dan penjaga tidak saling tumpang tindih.",
		"operational_effect": "Koordinasi jadwal ronda Balai dengan garnisun timur; gangguan bandit jalanan menurun.",
	},
	"bm2_peti_bertanda_dilacak": {
		"flag": "bm2_peti_bertanda_dilacak",
		"author": &"JuruKontrakTantri",
		"author_label": "Juru Kontrak Tantri",
		"title": "Peringatan Balasan Preman Makelar",
		"sector": "Distrik Pasar, Gerbang Kota, & Koridor Ibu Kota",
		"note": "Terbukanya jejak peti bertanda lumut hingga neraca Bendahara Dananjaya memberi bukti penting bagi Garnisun dan Akademi Cahaya, tetapi preman bayaran Serikat mulai mengintimidasi kuli angkut di sekitar gudang Distrik Pasar. Tantri menetapkan kontrak pengawalan dekat dermaga darat dan pasar wajib dijalankan berpasangan.",
		"operational_effect": "Kontrak pengawalan di sekitar gudang pasar berstatus waspada tinggi dan dikerjakan berpasangan.",
	},
	"bm3_ekologi_pulih_keras": {
		"flag": "bm3_ekologi_pulih_keras",
		"author": &"PerakitLingga",
		"author_label": "Perakit Lingga",
		"title": "Penghematan Botol Kaca & Baja Impor",
		"sector": "Desa Rempah, Desa Pesisir, & Bengkel Balai",
		"note": "Penertiban panen liar di lereng Desa Rempah dan penutupan palang dermaga Desa Pesisir memulihkan pendar lumut lumen lebih cepat, namun makelar membalas dengan memutus pasokan botol kaca serta menipiskan kiriman baja timur. Lingga mengumpulkan ulang botol salep kosong dari anggota dan memprioritaskan tambal zirah dibanding tempaan baru.",
		"operational_effect": "Botol ramuan bekas didaur ulang di bengkel Balai dan stok baja impor dihemat ketat.",
	},
	"bm3_manifes_timur_terbuka": {
		"flag": "bm3_manifes_timur_terbuka",
		"author": &"PengintaiLintang",
		"author_label": "Pengintai Lintang",
		"title": "Pengawasan Pesisir Teluk Karang",
		"sector": "Desa Pesisir, Teluk Karang, & Lereng Desa Rempah",
		"note": "Salinan manifes Benua Timur sedang ditelaah peneliti Akademi Cahaya sementara kiriman obat untuk Perawat Kenanga dan kayu perahu tiba di Desa Pesisir, namun dua peti kristal terlanjur berlayar dan pelabuhan selatan dijaga ketat. Lintang menambah patroli pengamatan pesisir Teluk Karang serta memantau lereng Desa Rempah yang pulih lebih lambat.",
		"operational_effect": "Pengamatan berkala di pesisir Teluk Karang dan catatan anomali diteruskan ke Akademi Cahaya.",
	},
	"bm_nota_widya_diam": {
		"flag": "bm_nota_widya_diam",
		"author": &"KetuaBaskara",
		"author_label": "Ketua Baskara",
		"title": "Pantauan Peti Kuningan Pasca Nota Dewan",
		"sector": "Gerbang Seribu Lentera & Koridor Timur",
		"note": "Gaji penjaga gerbang dan subsidi gandum memang cair sesuai keputusan Wakil Dewan Widya, namun lolosnya satu peti kristal bercap kuningan menandakan celah jalur cepat masih terbuka. Baskara meminta pemburu di pos gerbang mencatat setiap gerobak malam bertanda kuningan tanpa memicu bentrok terbuka.",
		"operational_effect": "Pencatatan diam-diam rute gerobak bercap kuningan di luar jam bongkar resmi.",
	},
	"bm_nota_bratasena_buka": {
		"flag": "bm_nota_bratasena_buka",
		"author": &"JuruKontrakTantri",
		"author_label": "Juru Kontrak Tantri",
		"title": "Kemandirian Logistik Usai Sita Gerbang",
		"sector": "Gerbang Kota, Pasar Lumina, & Balai Dewan",
		"note": "Kapten Bratasena membongkar peti gelap bercap kuningan di depan saksi gerbang dan Serikat Dagang langsung membekukan pinjaman darurat Balai Dewan. Tantri mengingatkan seluruh anggota agar mengutamakan kontrak pengawalan pangan warga dan tidak menerima upah penekanan dari kaki tangan makelar.",
		"operational_effect": "Kas Balai diprioritaskan untuk stok obat dan pengawalan kafilah pangan mandiri.",
	},
	"bm_buku_publikasi_terbuka": {
		"flag": "bm_buku_publikasi_terbuka",
		"author": &"PengintaiLintang",
		"author_label": "Pengintai Lintang",
		"title": "Pemetaan Ulang Patroli Berbasis Data Terbuka",
		"sector": "Akademi Cahaya, Padang Angin, & Hutan Lumina",
		"note": "Publikasi buku data tandingan Kinanti dan Pangeran Cakra memberi Balai peta jujur mengenai titik paku segel yang melemah serta gejala serupa di Benua Timur. Lintang menyesuaikan jadwal patroli satwa gelisah sembari membantu menenangkan warga pasar yang sempat cemas oleh kabar tersebut.",
		"operational_effect": "Rute pengintaian Balai diselaraskan dengan tabel paku segel terbuka milik Akademi.",
	},
	"bm_buku_protokol_terkendali": {
		"flag": "bm_buku_protokol_terkendali",
		"author": &"PerakitLingga",
		"author_label": "Perakit Lingga",
		"title": "Perawatan Lentera Lapangan & Catatan Kota Bawah",
		"sector": "Kota Bawah, Akademi Cahaya, & Bengkel Balai",
		"note": "Protokol terkendali Rektor Seno dan Ratu Wali Nirmala menjaga pasar tetap tenang selama riset gabungan Akademi dan Benua Timur berlangsung, namun warga lorong bawah belum menerima penjelasan terbuka. Lingga menampung catatan lentera mandiri Kinanti agar pelita patroli pemburu tetap stabil di sektor selatan.",
		"operational_effect": "Kalibrasi lentera patroli Balai mengikuti pembacaan lapangan Kinanti di Kota Bawah.",
	},
	"bm_sendaru_reformasi_cakra": {
		"flag": "bm_sendaru_reformasi_cakra",
		"author": &"KetuaBaskara",
		"author_label": "Ketua Baskara",
		"title": "Koordinasi Sukarela Pasca Reformasi Wajib Militer",
		"sector": "Ibu Kota, Benteng Sendaru, & Lima Desa",
		"note": "Reformasi wajib militer sukarela dan audit barak Pangeran Cakra mengakhiri tekanan tarik paksa terhadap pemburu dan pemuda desa, tetapi kekuatan jaga Benteng Sendaru sempat menipis selama masa peralihan. Baskara membuka regu bantu sukarela bersama Ksatria Wira untuk menambal celah patroli perbatasan utara.",
		"operational_effect": "Balai tetap merdeka dan mengerahkan patroli bantuan sukarela di jalur utara.",
	},
	"bm_sendaru_pasokan_gandewa": {
		"flag": "bm_sendaru_pasokan_gandewa",
		"author": &"JuruKontrakTantri",
		"author_label": "Juru Kontrak Tantri",
		"title": "Pengawalan Desa di Tengah Tekanan Ransum Barak",
		"sector": "Ibu Kota, Jalan Raya Lama, & Lima Desa",
		"note": "Pasokan cepat Panglima Agung Gandewa memperkokoh pertahanan Benteng Sendaru dan barisan Garda Surya, namun beban setoran ransum serta cukai terhadap lima desa tetap terasa berat. Tantri memperluas kontrak pengawalan kafilah bahan pokok desa agar warga tidak dirugikan bandit saat menyetor jatah logistik.",
		"operational_effect": "Penambahan kontrak pengawalan kafilah desa di jalur utara dan Jalan Raya Lama.",
	},
	"bm_balai_mandiri_koperasi": {
		"flag": "bm_balai_mandiri_koperasi",
		"author": &"KetuaBaskara",
		"author_label": "Ketua Baskara",
		"title": "Mandiri Koperasi & Penghematan Bengkel Balai",
		"sector": "Gerbang Kota, Lima Desa, & Jalur Kafilah",
		"note": "Balai Pemburu Tapak Senja menolak pengambilalihan barak dan memilih berdiri lewat iuran koperasi lima desa serta kafilah niaga. Panggilan gangguan monster dari ladang dan desa terpencil tetap menjadi prioritas utama, namun kas pengadaan baja serta perbaikan senjata di bengkel Perakit Lingga harus dihemat ketat.",
		"operational_effect": "Prioritas penuh pada panggilan darurat lima desa; anggota diimbau menyetor bijih dan merawat perlengkapan secara mandiri.",
	},
	"bm_balai_piagam_garnisun": {
		"flag": "bm_balai_piagam_garnisun",
		"author": &"JuruKontrakTantri",
		"author_label": "Juru Kontrak Tantri",
		"title": "Piagam Garnisun & Jadwal Pos Perbatasan",
		"sector": "Gerbang Seribu Lentera, Jalan Raya Lama, & Pos Perbatasan",
		"note": "Penandatanganan Piagam Garnisun bersama Kapten Bratasena dan Panglima Agung Gandewa menjamin pasokan baja, gaji rutin, serta barak Balai Pemburu Tapak Senja. Sebagai gantinya, papan kontrak wajib mendahulukan pengamanan pos perbatasan dan koridor strategis sehingga panggilan desa terpencil harus mengantre giliran.",
		"operational_effect": "Pasokan baja dan upah kontrak stabil di bawah Piagam Garnisun; penugasan perbatasan mendahului permintaan desa kecil.",
	},
	"bm_kuil_rawat_warga": {
		"flag": "bm_kuil_rawat_warga",
		"author": &"PengintaiLintang",
		"author_label": "Pengintai Lintang",
		"title": "Ronda Pencegahan Pemburu Liar di Sekitar Lentera Desa",
		"sector": "Danau Cermin, Lima Desa, Rawa Senja, & Puncak Beku",
		"note": "Pembagian panduan perawatan lentera dan paku segel oleh Pendeta Elian, Pertapa Sura, serta Penjaga Nila membuat perajin lima desa sanggup merawat pelita jalur tanpa menunggu kiriman kota. Namun Katedral memperingatkan bahwa terbukanya teknik rawat itu mulai menarik pengumpul liar yang mengincar serpihan longgar, sehingga Lintang menambah jalur pantau di sekitar tiang lentera desa.",
		"operational_effect": "Pengintaian tambahan di sekitar tiang lentera desa dan jalur Danau Cermin untuk mencegah penjarahan serpihan.",
	},
	"bm_kuil_jaga_katedral": {
		"flag": "bm_kuil_jaga_katedral",
		"author": &"PerakitLingga",
		"author_label": "Perakit Lingga",
		"title": "Penjatahan Serpihan Lentera Terpusat & Kawal Kurir Kota",
		"sector": "Distrik Permukiman, Akademi Cahaya, Gerbang Kota, & Jalur Desa",
		"note": "Pemusatan stok serpihan kristal dan perawatan lentera di bawah Katedral Uskup Vaelen serta Akademi Rektor Seno membuat lentera Kota Lumina menyala stabil dan jauh lebih aman dari tangan pemburu liar. Sebagai konsekuensinya, perajin desa dan bengkel luar harus mengantre kuota resmi kota, sehingga Lingga mengoordinasikan kawal kurir lentera agar desa luar tidak dibiarkan gelap terlalu lama.",
		"operational_effect": "Perawatan lentera patroli Balai mengikuti kuota resmi Katedral; tambahan kawal bagi kurir pasokan lentera ke desa luar.",
	},
}

const TEMPLATES: Array[Dictionary] = [
	{
		"id": &"comm_village_ore",
		"boards": [&"board_village", &"board_city", &"board_kbawah", &"board_ternak"],
		"kind": "deliver_item",
		"item_id": &"ore",
		"need": 2,
		"patron": &"PerakitLingga",
		"co_patron": &"KetuaBaskara",
		"name_key": "comm_village_ore_name",
		"desc_key": "comm_village_ore_desc",
		"field_brief": "Pasokan baja resmi dari Ibu Kota makin sering tersendat kuota, jadi bengkel desa dan Balai butuh bijih mentah untuk menambal mata bilah yang retak.",
		"eco_reason": "Monster bercangkang batu di sekitar Gua Batu makin sering berkeliaran keluar lorong sejak penambang liar mengganggu urat kristal, membuat senjata pemburu cepat tumpul.",
		"risk_note": "Jangan menambang terlalu dalam di dekat lorong gua saat tanah mulai bergetar; cukup kumpulkan bijih dari tepian aman.",
		"gold": 48,
		"exp": 32,
	},
	{
		"id": &"comm_village_fish",
		"boards": [&"board_village", &"board_market", &"board_river", &"board_pesisir"],
		"kind": "deliver_item",
		"item_id": &"fish",
		"need": 2,
		"patron": &"PemburuYuda",
		"co_patron": &"JuruKontrakTantri",
		"name_key": "comm_village_fish_name",
		"desc_key": "comm_village_fish_desc",
		"field_brief": "Dapur pos gerbang dan warga sekitar kekurangan lauk segar sejak kiriman ikan laut dari Desa Pesisir merosot bulan ini.",
		"eco_reason": "Aliran keruh dari arah Rawa Senja membuat ikan di muara Desa Pesisir menjauh ke laut lepas, sehingga kebutuhan pangan beralih ke perairan tawar.",
		"risk_note": "Waspadai tepian Sungai Senja menjelang sore; lendir liar kadang muncul di rumput basah dekat jembatan.",
		"gold": 17,
		"exp": 38,
	},
	{
		"id": &"comm_market_honey",
		"boards": [&"board_market", &"board_dewan", &"board_rempah", &"board_meadow"],
		"kind": "deliver_item",
		"item_id": &"honey",
		"need": 2,
		"patron": &"JuruKontrakTantri",
		"co_patron": &"PemburuYuda",
		"name_key": "comm_market_honey_name",
		"desc_key": "comm_market_honey_desc",
		"field_brief": "Madu liar dibutuhkan klinik dan Balai Pemburu untuk campuran salep luka gores serta minuman hangat setelah patroli hujan.",
		"eco_reason": "Saat pasokan herba murni dari Desa Rempah terserap pesanan barak, madu hutan jadi bahan penopang utama agar pemburu tidak kehabisan obat lapangan.",
		"risk_note": "Kawanan serangga dan babi hutan di pinggir kebun mudah terpancing bau manis; jaga jarak saat memanen.",
		"gold": 28,
		"exp": 46,
	},
	{
		"id": &"comm_academy_jelly",
		"boards": [&"board_academy", &"board_market", &"board_river", &"board_rempah"],
		"kind": "deliver_item",
		"item_id": &"jelly",
		"need": 3,
		"patron": &"PengintaiLintang",
		"co_patron": &"JuruKontrakTantri",
		"name_key": "comm_academy_jelly_name",
		"desc_key": "comm_academy_jelly_desc",
		"field_brief": "Lintang dan peneliti lapangan di Akademi butuh sampel jeli terbaru untuk membandingkan perubahan suhu lendir di sepanjang tepi sungai dan padang.",
		"eco_reason": "Ketika urat kristal tanah melemah, koloni slime cenderung bergeser mendekati sumber air dangkal dan mengubah keasaman lumpur di dekat ladang.",
		"risk_note": "Lendir yang tampak jinak bisa melukai mata bila pecah terlalu dekat; tuntaskan dengan jarak tebasan yang rapi.",
		"gold": 46,
		"exp": 36,
	},
	{
		"id": &"comm_garrison_pelt",
		"boards": [&"board_city", &"board_dewan", &"board_ibukota", &"board_ternak"],
		"kind": "deliver_item",
		"item_id": &"pelt",
		"need": 3,
		"patron": &"KsatriaDamar",
		"co_patron": &"KsatriaWira",
		"name_key": "comm_garrison_pelt_name",
		"desc_key": "Pasok 3 Bulu Hangat untuk bengkel zirah Garnisun.",
		"field_brief": "Pelapis kulit di balik pelat dada cepat lapuk karena ronda malam dan hujan di Gerbang Kota maupun jalur menuju Ibu Kota.",
		"eco_reason": "Meningkatnya patroli malam di koridor kafilah memaksa Ksatria Damar dan Ksatria Wira mengganti bantalan zirah lebih cepat agar penjaga muda tidak cedera bahu.",
		"risk_note": "Jangan kejar kawanan serigala sendirian sampai masuk semak gelap; tarik mereka ke tanah lapang lebih dulu.",
		"gold": 26,
		"exp": 48,
	},
	{
		"id": &"comm_forge_tusk",
		"boards": [&"board_city", &"board_village", &"board_pertanian", &"board_kbawah"],
		"kind": "deliver_item",
		"item_id": &"tusk",
		"need": 2,
		"patron": &"PerakitLingga",
		"co_patron": &"KsatriaDamar",
		"name_key": "comm_forge_tusk_name",
		"desc_key": "comm_forge_tusk_desc",
		"field_brief": "Lingga membutuhkan taring keras untuk pasak hulu pedang, kapak, tombak, dan palu perang yang sering longgar setelah dipakai menghantam cangkang tebal.",
		"eco_reason": "Babi hutan dan satwa bertaring dari rimba selatan terdorong keluar mendekati pagar ladang karena sarangnya terusik getaran tambang dan pembalakan.",
		"risk_note": "Hati-hati dengan serudukan lurus di jalur sempit; geser ke samping sebelum membalas.",
		"gold": 62,
		"exp": 40,
	},
	{
		"id": &"comm_academy_shard",
		"boards": [&"board_academy", &"board_dewan", &"board_ibukota"],
		"kind": "deliver_item",
		"item_id": &"shard",
		"need": 2,
		"patron": &"JuruKontrakTantri",
		"co_patron": &"PemburuDirga",
		"name_key": "comm_academy_shard_name",
		"desc_key": "Serahkan 2 Pecahan Kristal bagi kajian segel Akademi.",
		"field_brief": "Hanya serpihan kristal lepas hasil temuan atau sitaan di lapangan yang diterima untuk dicocokkan dengan catatan redupnya lentera kota.",
		"eco_reason": "Balai dan Akademi melarang pencongkelan urat aktif; sampel lepas dipakai mengukur seberapa cepat pendar kristal merosot di berbagai wilayah.",
		"risk_note": "Jangan pernah mencongkel dinding gua atau menerima pesanan serpihan tanpa cap resmi dari Tantri.",
		"gold": 43,
		"exp": 68,
	},
	{
		"id": &"comm_daily_angler",
		"boards": [&"board_village", &"board_market", &"board_dewan", &"board_river", &"board_pesisir"],
		"kind": "daily_stat",
		"stat_key": "fish_count",
		"need": 2,
		"patron": &"PemburuYuda",
		"co_patron": &"PengintaiLintang",
		"name_key": "comm_daily_angler_name",
		"desc_key": "comm_daily_angler_desc",
		"field_brief": "Selain menambah lauk dapur warga dan Kota Bawah, hasil pancingan harian membantu kami memantau apakah ikan di Danau Cermin dan Sungai Senja masih sehat.",
		"eco_reason": "Perubahan perilaku ikan sering menjadi pertanda paling awal bila kabut rawa atau getaran bawah tanah mulai memengaruhi perairan tawar.",
		"risk_note": "Pilih tepian yang lapang agar kamu cepat melihat kalau ada satwa liar mendekat dari balik alang-alang.",
		"gold": 50,
		"exp": 35,
	},
	{
		"id": &"comm_daily_artisan",
		"boards": [&"board_village", &"board_market", &"board_academy", &"board_rempah", &"board_pesisir"],
		"kind": "daily_stat",
		"stat_key": "craft_count",
		"need": 1,
		"patron": &"PerakitLingga",
		"co_patron": &"KetuaBaskara",
		"name_key": "comm_daily_artisan_name",
		"desc_key": "comm_daily_artisan_desc",
		"field_brief": "Ketua Baskara dan Lingga mendorong setiap pemburu untuk rutin merawat perlengkapan, menajamkan bilah, atau meracik ramuan sebelum mengambil kontrak berat.",
		"eco_reason": "Ketika pasokan obat dan baja pasar tidak menentu, kemandirian merakit bekal sendiri jadi pembeda antara pulang utuh dan tersangkut di tengah hutan.",
		"risk_note": "Periksa pasak senjata dan stok ramuan sebelum melangkah keluar gerbang; jangan mengandalkan keberuntungan semata.",
		"gold": 45,
		"exp": 32,
	},
	{
		"id": &"comm_daily_patrol",
		"boards": [&"board_city", &"board_dewan", &"board_academy", &"board_road", &"board_pertanian", &"board_ternak", &"board_ibukota"],
		"kind": "daily_stat",
		"stat_key": "kill_count",
		"need": 4,
		"patron": &"PemburuDirga",
		"co_patron": &"KsatriaWira",
		"name_key": "comm_daily_patrol_name",
		"desc_key": "comm_daily_patrol_desc",
		"field_brief": "Gerobak gandum dari Desa Pertanian dan kafilah kuda Juragan Mahesa berkali-kali terhambat monster gelisah di sepanjang Jalan Raya Lama.",
		"eco_reason": "Setiap kali pendar kristal di pinggiran melemah, satwa dan monster dari tepi hutan terdorong ke jalan terbuka yang masih diterangi lentera kafilah.",
		"risk_note": "Dirga mengingatkan: jangan terpancing mengejar satu target sampai dikepung gerombolan lain di sisi jalan. Laporan keamanan jalur ini juga diteruskan ke Ksatria Wira di koridor Ibu Kota.",
		"gold": 64,
		"exp": 44,
	},
	# 3 Komisi Buruan Balai Pemburu Tapak Senja - Trilogi Kelas Arka
	{
		"id": &"comm_iron_vanguard",
		"boards": [&"board_city", &"board_dewan", &"board_ibukota", &"board_kbawah"],
		"kind": "daily_stat",
		"stat_key": "kill_count",
		"need": 5,
		"patron": &"KetuaBaskara",
		"co_patron": &"KsatriaDamar",
		"class_tag": &"knight",
		"target_enemies": [&"golem", &"skel", &"ember_slime", &"bandit_brute", &"brute_knight"],
		"name_key": "comm_iron_vanguard_name",
		"desc_key": "comm_iron_vanguard_desc",
		"field_brief": "Ketua Baskara dan Ksatria Damar membuka kontrak barisan depan untuk menahan makhluk bercangkang batu dan rangka tua yang merayap keluar dekat tambang serta reruntuhan.",
		"eco_reason": "Getaran dari penambangan kristal liar membuat golem penjaga dan makhluk bawah tanah berkeliaran jauh dari relung asalnya hingga mengancam jalur penambang bijih.",
		"risk_note": "Hantaman musuh bertubuh batu sanggup mematahkan perisai retak. Pastikan zirahmu terpasang rapat dan jaga ritme napas saat bertahan.",
		"gold": 92,
		"exp": 60,
		"reward_items": {&"ore": 2, &"ember_core": 1},
	},
	{
		"id": &"comm_wind_scout",
		"boards": [&"board_city", &"board_village", &"board_market", &"board_meadow", &"board_pertanian"],
		"kind": "daily_stat",
		"stat_key": "kill_count",
		"need": 4,
		"patron": &"PengintaiLintang",
		"co_patron": &"PemburuYuda",
		"class_tag": &"archer",
		"target_enemies": [&"plant", &"bandit_archer", &"samurai"],
		"name_key": "comm_wind_scout_name",
		"desc_key": "comm_wind_scout_desc",
		"field_brief": "Pengintai Lintang mencatat tanaman liar agresif dan pemanah pengacau mulai mendekati tepian ladang Padang Angin serta persimpangan kafilah timur.",
		"eco_reason": "Saat burung hutan selatan mendadak senyap dan hama rimba bergeser ke padang rumput, ladang gandum Pak Joko dan jalur angkut desa langsung jadi sasaran empuk.",
		"risk_note": "Pemanah pengacau sering bersembunyi di balik pepohonan tinggi; baca arah angin dan manfaatkan jarak tembak sebelum mereka sempat mengepung.",
		"gold": 78,
		"exp": 52,
		"reward_items": {&"cloud_fiber": 2, &"pelt": 1},
	},
	{
		"id": &"comm_arcane_crystal",
		"boards": [&"board_academy", &"board_city", &"board_dewan"],
		"kind": "deliver_item",
		"item_id": &"pebble_shard",
		"need": 2,
		"patron": &"RektorSeno",
		"co_patron": &"PemburuDirga",
		"class_tag": &"mage",
		"target_enemies": [&"wisp", &"golemi", &"ember_slime"],
		"name_key": "comm_arcane_crystal_name",
		"desc_key": "comm_arcane_crystal_desc",
		"field_brief": "Akademi Cahaya dan Dirga meminta serpih batu bergetar dari makhluk anomali di sekitar urat kristal dingin tanpa mengusik urat utamanya.",
		"eco_reason": "Wisp dan golem es yang berkumpul di sekitar urat kristal meredup meninggalkan residu resonansi tidak stabil yang memengaruhi lentera kota dan lumut lumen.",
		"risk_note": "Residu makhluk anomali menyengat tajam jika kamu kehabisan tenaga di jarak dekat. Bawa Eter secukupnya dan mundur bila suhu tanah mendadak turun.",
		"gold": 84,
		"exp": 56,
		"reward_items": {&"shard": 1, &"ether": 1},
	},
	# 5 Komisi Logistik & Pengawalan Jalur Kafilah Benua (§5.3 #4)
	{
		"id": &"comm_caravan_escort",
		"boards": [
			&"board_guild",
			&"board_road",
			&"board_kgate",
			&"board_village",
			&"board_market",
			&"board_city",
			&"board_dewan",
			&"board_academy",
			&"board_kbawah",
			&"board_ibukota",
			&"board_pertanian",
			&"board_rempah",
			&"board_ternak",
			&"board_pesisir",
			&"board_river",
			&"board_meadow",
		],
		"kind": "daily_stat",
		"stat_key": "kill_count",
		"need": 3,
		"patron": &"PemburuDirga",
		"co_patron": &"KsatriaDamar",
		"target_enemies": [&"slaver", &"bandit_archer", &"bandit_brute"],
		"name_key": "comm_caravan_escort_name",
		"desc_key": "comm_caravan_escort_desc",
		"field_brief": "Gerobak komoditas dari Desa Pertanian, Desa Ternak, dan Desa Pesisir kembali dihadang komplotan bandit di tikungan sepi Jalan Raya Lama.",
		"eco_reason": "Ketika patroli garnisun tersedot ke gerbang utara, kawanan penjarah memanfaatkan celah rute kafilah sehingga pasokan pangan dan rempah desa terancam terhambat.",
		"risk_note": "Pemanah bandit sering menembak dari pinggir jalan sementara bandit kekar maju menahan langkah. Pecah barisan mereka lebih dulu sebelum mendekat.",
		"gold": 120,
		"exp": 75,
		"grants_tax_exempt": true,
	},
	{
		"id": &"comm_urgent_supply",
		"boards": [
			&"board_guild",
			&"board_road",
			&"board_kgate",
			&"board_village",
			&"board_market",
			&"board_city",
			&"board_dewan",
			&"board_academy",
			&"board_ibukota",
			&"board_pertanian",
			&"board_rempah",
			&"board_ternak",
			&"board_pesisir",
			&"board_river",
			&"board_meadow",
			&"board_kbawah",
		],
		"kind": "deliver_item",
		"item_id": &"wheat_sack",
		"need": 5,
		"patron": &"JuruKontrakTantri",
		"co_patron": &"PemburuYuda",
		"name_key": "comm_urgent_supply_name",
		"desc_key": "Serahkan 5 Karung Gandum untuk menutup kekurangan logistik pos kafilah dan dapur kota hari ini. Hadiah khusus: Izin Bebas Pungutan Serikat 24 jam di Pasar Kota.",
		"field_brief": "Juru Kontrak Tantri membuka permintaan pasokan darurat gandum untuk menjaga stok gudang pos kafilah dan ransum warga saat pengiriman utama terlambat.",
		"eco_reason": "Keterlambatan satu rombongan gerobak dari Lumbung Barat langsung memicu lonjakan harga pangan di Pasar Kota bila cadangan serikat tidak segera diisi ulang.",
		"risk_note": "Pastikan karung gandum disimpan kering di tas sebelum diserahkan ke papan serikat; manfaatkan rute kafilah Desa Pertanian untuk menghemat waktu tempuh.",
		"gold": 32,
		"exp": 65,
		"grants_tax_exempt": true,
	},
	{
		"id": &"comm_supply_carrot_ration",
		"boards": [&"board_pertanian", &"board_road", &"board_market", &"board_kbawah"],
		"kind": "deliver_item",
		"item_id": &"carrot",
		"need": 6,
		"patron": &"PemburuYuda",
		"co_patron": &"JuruKontrakTantri",
		"name_key": "Ransum Wortel Dapur Lorong & Pos",
		"desc_key": "Serahkan 6 Wortel segar untuk dapur warga Kota Bawah dan pos pengawal jalan raya. Hadiah khusus: Izin Bebas Pungutan Serikat 24 jam di Pasar Kota.",
		"field_brief": "Pemburu Yuda dan Juru Kontrak Tantri menghimpun wortel segar dari ladang barat agar panci sup Dapur Umum Kota Bawah serta ransum pos jalan tetap terisi.",
		"eco_reason": "Saat gerobak sayur tertahan antrean gerbang atau cuaca hujan, harga umbi segar di pasar kota melonjak dan memberatkan keluarga pekerja lorong selatan.",
		"risk_note": "Bawa ikatan wortel langsung dari Lumbung Barat Desa Pertanian lewat Jalan Raya Lama dan hindari kawanan satwa liar di tikungan hutan.",
		"gold": 19,
		"exp": 46,
		"grants_tax_exempt": true,
	},
	{
		"id": &"comm_supply_cabbage_ration",
		"boards": [&"board_ternak", &"board_pertanian", &"board_city", &"board_ibukota"],
		"kind": "deliver_item",
		"item_id": &"cabbage",
		"need": 5,
		"patron": &"KsatriaDamar",
		"co_patron": &"KsatriaWira",
		"name_key": "Pasokan Kol Segar Barak & Kafilah",
		"desc_key": "Antarkan 5 Kol segar bagi dapur penjaga gerbang, kandang timur, dan koridor Ibu Kota. Hadiah khusus: Izin Bebas Pungutan Serikat 24 jam di Pasar Kota.",
		"field_brief": "Ksatria Damar dan Ksatria Wira membutuhkan pasokan kol segar tahan simpan untuk ransum regu jaga gerbang serta bekal kusir kuda beban jalur timur.",
		"eco_reason": "Padatnya lalu lintas pengawalan menuju Ibu Kota membuat cadangan sayur segar di pos perbatasan cepat habis dibanding hari biasa.",
		"risk_note": "Simpan kol tetap utuh selama melintasi Padang Angin dan koridor timur; manfaatkan tumpangan kafilah bila membawa muatan penuh.",
		"gold": 20,
		"exp": 48,
		"grants_tax_exempt": true,
	},
	{
		"id": &"comm_beacon_fine_sand",
		"boards": [&"board_pesisir", &"board_river", &"board_academy", &"board_dewan"],
		"kind": "deliver_item",
		"item_id": &"fine_sand",
		"need": 3,
		"patron": &"RektorSeno",
		"co_patron": &"PengintaiLintang",
		"name_key": "Pasir Kuarsa Lensa Suar Pantai",
		"desc_key": "Serahkan 3 Pasir Halus untuk peleburan kaca lentera kota dan perawatan Suar Pantai. Hadiah khusus: Izin Bebas Pungutan Serikat 24 jam di Pasar Kota.",
		"field_brief": "Teknisi Akademi Cahaya dan Pengintai Lintang membutuhkan pasir kuarsa halus pantai selatan guna mencetak kaca pelindung Suar Pantai dan lentera dermaga.",
		"eco_reason": "Angin garam teluk dan kabut lembap muara Rawa Senja membuat kaca pelindung suar cepat buram sehingga perahu niaga rawan kehilangan panduan malam.",
		"risk_note": "Gumpal Pasir kerap bersembunyi menyerupai gundukan pantai di Desa Pesisir; jaga jarak tebasan saat mengumpulkan butiran pasir bersihnya.",
		"gold": 16,
		"exp": 56,
		"grants_tax_exempt": true,
	},
]


static func completed_total(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	return maxi(0, int(gs.flags.get("guild_commissions_done", 0)))


static func rank_title_for(total_done: int) -> String:
	if total_done >= 12:
		return TranslationServer.translate("guild_rank_4")
	if total_done >= 7:
		return TranslationServer.translate("guild_rank_3")
	if total_done >= 3:
		return TranslationServer.translate("guild_rank_2")
	return TranslationServer.translate("guild_rank_1")


static func get_template(comm_id: StringName) -> Dictionary:
	for t: Dictionary in TEMPLATES:
		if (t["id"] as StringName) == comm_id:
			return t
	return {}


static func commissions_for_class(class_tag: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: Dictionary in TEMPLATES:
		if (t.get("class_tag", &"") as StringName) == class_tag:
			out.append(t)
	return out


static func commissions_for_patron(patron_id: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: Dictionary in TEMPLATES:
		var p_main: StringName = t.get("patron", &"") as StringName
		var p_co: StringName = t.get("co_patron", &"") as StringName
		if p_main == patron_id or p_co == patron_id:
			out.append(t)
	return out


static func field_brief_for(comm_id: StringName) -> String:
	var tmpl: Dictionary = get_template(comm_id)
	return str(tmpl.get("field_brief", ""))


static func eco_reason_for(comm_id: StringName) -> String:
	var tmpl: Dictionary = get_template(comm_id)
	return str(tmpl.get("eco_reason", ""))


static func risk_note_for(comm_id: StringName) -> String:
	var tmpl: Dictionary = get_template(comm_id)
	return str(tmpl.get("risk_note", ""))


static func roster_note_for(member_id: StringName) -> Dictionary:
	return (GUILD_ROSTER_NOTES.get(member_id, {}) as Dictionary).duplicate()


static func _stat_value(gs: GameStateStore, stat_key: String) -> int:
	if gs == null:
		return 0
	match stat_key:
		"fish_count":
			return gs.fish_count
		"craft_count":
			return gs.craft_count
		"kill_count":
			return gs.kill_count
		_:
			return 0


static func _stat_value_for_template(gs: GameStateStore, tmpl: Dictionary) -> int:
	if gs == null or tmpl.is_empty():
		return 0
	var stat_key: String = str(tmpl.get("stat_key", ""))
	if stat_key == "kill_count":
		var targets_v: Variant = tmpl.get("target_enemies", [])
		if targets_v is Array:
			var targets: Array = targets_v as Array
			if not targets.is_empty():
				var total: int = 0
				for tid_v: Variant in targets:
					var key: String = String(tid_v)
					if gs.defeated_enemies.has(key):
						total += int(gs.defeated_enemies.get(key, 0))
					elif gs.defeated_enemies.has(StringName(key)):
						total += int(gs.defeated_enemies.get(StringName(key), 0))
				return total
	return _stat_value(gs, stat_key)


static func progress_of(gs: GameStateStore, comm_id: StringName) -> int:
	if gs == null:
		return 0
	var tmpl: Dictionary = get_template(comm_id)
	if tmpl.is_empty():
		return 0
	var kind: String = str(tmpl.get("kind", ""))
	if kind == "deliver_item":
		var iid: StringName = tmpl.get("item_id", &"") as StringName
		return InventoryLogic.count_item(gs.inventory, iid)
	var take_k: String = _take_flag_key(gs.world_day, comm_id)
	if not gs.flags.has(take_k):
		return 0
	var cur_v: int = _stat_value_for_template(gs, tmpl)
	var base_v: int = int(gs.flags.get(take_k, cur_v))
	return maxi(0, cur_v - base_v)


static func is_ready_to_claim(gs: GameStateStore, comm_id: StringName) -> bool:
	if gs == null:
		return false
	var tmpl: Dictionary = get_template(comm_id)
	if tmpl.is_empty():
		return false
	var st: Dictionary = _build_entry_state(tmpl, gs, gs.is_market_day())
	return str(st.get("status", "")) == "ready"


static func _take_flag_key(world_day: int, comm_id: StringName) -> String:
	return "comm_take_%d_%s" % [world_day, String(comm_id)]


static func _done_flag_key(world_day: int, comm_id: StringName) -> String:
	return "comm_done_%d_%s" % [world_day, String(comm_id)]


static func effective_gold(tmpl: Dictionary, is_market_day: bool) -> int:
	var base_g: int = int(tmpl.get("gold", 40))
	if is_market_day:
		return roundi(float(base_g) * 1.25)
	return base_g


static func _canonical_board_id(board_id: StringName) -> StringName:
	if BOARD_ALIASES.has(board_id):
		return BOARD_ALIASES[board_id] as StringName
	return board_id


static func has_board_commissions(board_id: StringName) -> bool:
	if board_id == &"":
		return false
	var eff_board: StringName = _canonical_board_id(board_id)
	for t: Dictionary in TEMPLATES:
		var boards: Array = t.get("boards", []) as Array
		if boards.has(board_id) or boards.has(eff_board):
			return true
	return false


static func prune_old_flags(gs: GameStateStore) -> int:
	if gs == null or gs.flags.is_empty():
		return 0
	var cutoff_day: int = gs.world_day
	var stale_keys: Array[Variant] = []
	for raw_k: Variant in gs.flags.keys():
		var k_str: String = str(raw_k)
		var rest: String = ""
		if k_str.begins_with(TAKE_FLAG_PREFIX):
			rest = k_str.substr(TAKE_FLAG_PREFIX.length())
		elif k_str.begins_with(DONE_FLAG_PREFIX):
			rest = k_str.substr(DONE_FLAG_PREFIX.length())
		else:
			continue
		var sep_idx: int = rest.find("_")
		if sep_idx <= 0:
			continue
		var day_str: String = rest.substr(0, sep_idx)
		if day_str.is_valid_int() and day_str.to_int() != cutoff_day:
			stale_keys.append(raw_k)
	for rk: Variant in stale_keys:
		gs.flags.erase(rk)
	return stale_keys.size()


## Mengembalikan 2 komisi harian deterministik untuk papan & hari dunia aktif.
static func daily_commissions_for(board_id: StringName, gs: GameStateStore) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if gs == null:
		return out
	var eff_board: StringName = _canonical_board_id(board_id if board_id != &"" else &"board_village")
	var pool: Array[Dictionary] = []
	for t: Dictionary in TEMPLATES:
		var boards: Array = t["boards"] as Array
		if boards.has(eff_board) or (board_id != &"" and boards.has(board_id)):
			pool.append(t)
	if pool.size() < 2:
		pool = TEMPLATES.duplicate()

	var day_n: int = maxi(1, gs.world_day)
	var b_seed: int = absi(String(eff_board).hash()) % 97
	var idx_a: int = posmod(day_n * 3 + b_seed, pool.size())
	var idx_b: int = posmod(idx_a + 1 + (day_n + b_seed) % maxi(1, pool.size() - 1), pool.size())
	if idx_b == idx_a:
		idx_b = (idx_a + 1) % pool.size()

	var is_mkt: bool = gs.is_market_day()
	for idx: int in [idx_a, idx_b]:
		var tmpl: Dictionary = pool[idx]
		out.append(_build_entry_state(tmpl, gs, is_mkt))
	return out


static func _build_entry_state(tmpl: Dictionary, gs: GameStateStore, is_mkt: bool) -> Dictionary:
	var cid: StringName = tmpl["id"] as StringName
	var kind: String = str(tmpl["kind"])
	var need: int = int(tmpl["need"])
	var done_k: String = _done_flag_key(gs.world_day, cid)
	var take_k: String = _take_flag_key(gs.world_day, cid)
	var is_done: bool = bool(gs.flags.get(done_k, false))
	var status: String = "available"
	var progress_txt: String = ""

	if is_done:
		status = "done"
		progress_txt = "%d/%d" % [need, need]
	elif kind == "deliver_item":
		var iid: StringName = tmpl["item_id"] as StringName
		var have: int = InventoryLogic.count_item(gs.inventory, iid)
		progress_txt = "%s %d/%d" % [ItemDatabase.display_name(iid), mini(have, need), need]
		status = "ready" if have >= need else "insufficient"
	else:
		var cur_v: int = _stat_value_for_template(gs, tmpl)
		if not gs.flags.has(take_k):
			status = "available"
			progress_txt = "0/%d" % need
		else:
			var base_v: int = int(gs.flags.get(take_k, cur_v))
			var gained: int = maxi(0, cur_v - base_v)
			progress_txt = "%d/%d" % [mini(gained, need), need]
			status = "ready" if gained >= need else "active"

	var reward_items_tmpl: Dictionary = tmpl.get("reward_items", {}) as Dictionary
	var grants_tax_exempt: bool = bool(tmpl.get("grants_tax_exempt", false))
	return {
		"template": tmpl,
		"id": cid,
		"kind": kind,
		"status": status,
		"progress": progress_txt,
		"gold": effective_gold(tmpl, is_mkt),
		"exp": int(tmpl.get("exp", 30)),
		"reward_items": reward_items_tmpl.duplicate(),
		"grants_tax_exempt": grants_tax_exempt,
		"market_bonus": is_mkt,
		"patron": tmpl.get("patron", &"") as StringName,
		"field_brief": str(tmpl.get("field_brief", "")),
		"eco_reason": str(tmpl.get("eco_reason", "")),
		"risk_note": str(tmpl.get("risk_note", "")),
	}


static func accept_commission(gs: GameStateStore, comm_id: StringName) -> bool:
	if gs == null:
		return false
	var tmpl: Dictionary = get_template(comm_id)
	if tmpl.is_empty() or str(tmpl.get("kind", "")) != "daily_stat":
		return false
	var done_k: String = _done_flag_key(gs.world_day, comm_id)
	var take_k: String = _take_flag_key(gs.world_day, comm_id)
	if bool(gs.flags.get(done_k, false)) or gs.flags.has(take_k):
		return false
	gs.flags[take_k] = _stat_value_for_template(gs, tmpl)
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	return true


static func take_commission(gs: GameStateStore, comm_id: StringName) -> bool:
	return accept_commission(gs, comm_id)


static func claim_commission(gs: GameStateStore, comm_id: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var tmpl: Dictionary = get_template(comm_id)
	if tmpl.is_empty():
		return {"ok": false}
	var state: Dictionary = _build_entry_state(tmpl, gs, gs.is_market_day())
	if str(state.get("status", "")) != "ready":
		return {"ok": false}

	var kind: String = str(tmpl["kind"])
	if kind == "deliver_item":
		var iid: StringName = tmpl["item_id"] as StringName
		var need: int = int(tmpl["need"])
		if not InventoryLogic.remove_item(gs.inventory, iid, need):
			return {"ok": false}
		if EventsBus.ref != null:
			EventsBus.ref.inventory_changed.emit()

	var done_k: String = _done_flag_key(gs.world_day, comm_id)
	gs.flags[done_k] = true
	var new_total: int = completed_total(gs) + 1
	gs.flags["guild_commissions_done"] = new_total
	var grants_tax_exempt: bool = bool(tmpl.get("grants_tax_exempt", false))
	if grants_tax_exempt:
		gs.flags["guild_tax_exempt_day"] = gs.world_day
		gs.grant_guild_tax_exemption(24.0)
	var gold_rw: int = int(state["gold"])
	var exp_rw: int = int(state["exp"])
	gs.grant_rewards(exp_rw, gold_rw)
	var reward_items: Dictionary = tmpl.get("reward_items", {}) as Dictionary
	var granted_items: Dictionary = {}
	if not reward_items.is_empty():
		var added_any: bool = false
		for rw_key: Variant in reward_items.keys():
			var rw_id: StringName = StringName(str(rw_key))
			var rw_qty: int = int(reward_items[rw_key])
			if rw_id != &"" and rw_qty > 0 and ItemDatabase.get_item(rw_id) != null:
				InventoryLogic.add_item(gs.inventory, rw_id, rw_qty)
				granted_items[rw_id] = rw_qty
				added_any = true
		if added_any and EventsBus.ref != null:
			EventsBus.ref.inventory_changed.emit()
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()

	var reward_parts: PackedStringArray = PackedStringArray(["+%dG" % gold_rw, "+%d EXP" % exp_rw])
	for gk: Variant in granted_items.keys():
		var gid: StringName = StringName(str(gk))
		var gqty: int = int(granted_items[gk])
		if gqty > 0:
			reward_parts.append("+%d %s" % [gqty, ItemDatabase.display_name(gid)])
	if grants_tax_exempt:
		reward_parts.append("Izin Bebas Pungutan Serikat (24 jam di Pasar Kota)")

	return {
		"ok": true,
		"gold": gold_rw,
		"exp": exp_rw,
		"reward_items": granted_items,
		"grants_tax_exempt": grants_tax_exempt,
		"reward_text": " · ".join(reward_parts),
		"total_done": new_total,
		"rank_title": rank_title_for(new_total),
	}


static func _clean_dashes(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


## Mengembalikan daftar nota lapangan aktif Balai Pemburu Tapak Senja untuk cabang BM1-BM3.
static func active_branch_advisories(gs: GameStateStore) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if gs == null:
		return out
	for flag_key: String in BRANCH_ADVISORY_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var raw_entry: Variant = BRANCH_GUILD_ADVISORIES.get(flag_key, {})
		if not (raw_entry is Dictionary):
			continue
		var entry: Dictionary = (raw_entry as Dictionary).duplicate()
		if entry.is_empty():
			continue
		entry["flag"] = flag_key
		entry["author_label"] = _clean_dashes(str(entry.get("author_label", "")))
		entry["title"] = _clean_dashes(str(entry.get("title", "")))
		entry["sector"] = _clean_dashes(str(entry.get("sector", "")))
		entry["note"] = _clean_dashes(str(entry.get("note", "")))
		entry["operational_effect"] = _clean_dashes(str(entry.get("operational_effect", "")))
		out.append(entry)
	return out


## Mengembalikan ringkasan teks nota lapangan aktif Balai Pemburu untuk seluruh cabang BM1-BM3.
static func branch_advisory_summary(gs: GameStateStore) -> String:
	var advisories: Array[Dictionary] = active_branch_advisories(gs)
	if advisories.is_empty():
		return ""
	var lines: PackedStringArray = PackedStringArray()
	for adv: Dictionary in advisories:
		var author_lbl: String = str(adv.get("author_label", ""))
		var title_txt: String = str(adv.get("title", ""))
		var note_txt: String = str(adv.get("note", ""))
		if author_lbl != "" and title_txt != "":
			lines.append("[%s] %s: %s" % [author_lbl, title_txt, note_txt])
		elif note_txt != "":
			lines.append(note_txt)
	return _clean_dashes("\n".join(lines))

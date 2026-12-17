class_name DistrictLifeDatabase
extends RefCounted
## Data & logika murni atmosfer serta aktivitas harian 3 distrik Kota Lumina:
## - kgate (Gerbang Seribu Lentera): Buku Log Gerbang & teh hangat penjaga
## - kpermukiman (Taman Bangsawan & Katedral): Harum Taman & Lonceng Katedral 12:00/18:00
## - kbawah (Industri & Pasar Malam): Kedai Pasar Malam & Buku Shift Tambang (+1 ore di Hari Bara/Pasar)
## Seluruh teks bebas en-dash (U+2013) demi kompatibilitas lumina_pixel.fnt.

const FLAG_GATE_LOG_DAY: String = "district_gate_log_day"
const FLAG_GARDEN_DAY: String = "district_garden_day"
const FLAG_NIGHT_STALL_DAY: String = "district_night_stall_day"
const FLAG_MINE_SHIFT_DAY: String = "district_mine_shift_day"
const FLAG_CATHEDRAL_BELL_NOON_DAY: String = "district_cathedral_noon_day"
const FLAG_CATHEDRAL_BELL_DUSK_DAY: String = "district_cathedral_dusk_day"

const DAILY_DISTRICT_FLAGS: Array[String] = [
	FLAG_GATE_LOG_DAY,
	FLAG_GARDEN_DAY,
	FLAG_NIGHT_STALL_DAY,
	FLAG_MINE_SHIFT_DAY,
	FLAG_CATHEDRAL_BELL_NOON_DAY,
	FLAG_CATHEDRAL_BELL_DUSK_DAY,
]

const DISTRICT_FLEET_PRIORITY: Dictionary = {
	&"kgate": [
		&"kafilah_poros_barat",
		&"kafilah_lumbung_barat",
		&"kafilah_kebun_rempah",
		&"kafilah_kerajaan",
		&"kafilah_timur_mahesa",
		&"tongkang_sungai_senja",
		&"perahu_teluk_pesisir",
	],
	&"kpasar": [
		&"kafilah_lumbung_barat",
		&"kafilah_kebun_rempah",
		&"kafilah_poros_barat",
		&"perahu_teluk_pesisir",
		&"tongkang_sungai_senja",
		&"kafilah_timur_mahesa",
		&"kafilah_kerajaan",
	],
	&"kpermukiman": [
		&"kafilah_kerajaan",
		&"kafilah_lumbung_barat",
		&"kafilah_timur_mahesa",
		&"kafilah_poros_barat",
		&"kafilah_kebun_rempah",
		&"tongkang_sungai_senja",
		&"perahu_teluk_pesisir",
	],
	&"kakademi": [
		&"kafilah_kebun_rempah",
		&"tongkang_sungai_senja",
		&"perahu_teluk_pesisir",
		&"kafilah_timur_mahesa",
		&"kafilah_poros_barat",
		&"kafilah_lumbung_barat",
		&"kafilah_kerajaan",
	],
	&"kbawah": [
		&"kafilah_kerajaan",
		&"kafilah_lumbung_barat",
		&"tongkang_sungai_senja",
		&"perahu_teluk_pesisir",
		&"kafilah_poros_barat",
		&"kafilah_kebun_rempah",
		&"kafilah_timur_mahesa",
	],
}

const NIGHT_STALL_COST: int = 10
const GATE_TEA_HEAL_HP: int = 15
const GATE_LOG_EXP: int = 8
const GARDEN_RESTORE_MP: int = 16
const GARDEN_EXP: int = 8
const NIGHT_STALL_EXP: int = 12
const MINE_SHIFT_EXP: int = 10

const GATE_LOGS: Array[String] = [
	"3 kereta gandum dari Desa Pertanian (titipan Bu Prapti) dan 1 gerobak kincir Pak Joko masuk gerbang - dua karung tercatat susut timbangan sebelum sampai gudang Pasar Raya.",
	"Kinanti dan dua pelajar Akademi melintas membawa tabung sampel lumut lumen dari Desa Rempah serta buku pengukuran lentera sektor timur.",
	"Kurir Balai Dewan membawa segel surat tagihan dari Ibu Kota untuk Wakil Dewan Widya; Kapten Bratasena menahan sementara dua peti tertutup tanpa daftar muatan.",
	"Gerobak ikan asap dan garam awet kiriman Nahkoda Pandu dari Desa Pesisir masuk pagi buta; kusir mengeluhkan bau besi dari hilir Rawa Senja.",
	"Kafilah kuda Juragan Mahesa dari Desa Ternak menurunkan pasokan wol dan kayu bakar, lalu langsung berbelok ke bengkel Perakit Lingga di dekat Balai Pemburu.",
	"Pengintai Lintang dan Dirga 'Bilah Abu' kembali dari Jalan Raya Lama membawa catatan migrasi serigala; seorang juru ukur bernama Cakra ikut melintas menuju Kota Bawah.",
	"Hari Pasar! Arus kereta dagang meningkat dua kali lipat sejak fajar - kuli Pasar Raya berteriak berebut bongkar muat sementara petugas gerbang kewalahan memeriksa izin jalur cepat.",
]

const NIGHT_MARKET_DISHES: Array[Dictionary] = [
	{"name": "Sate Rempah Bara", "rumor": "Pemburu dari Balai Tapak sering makan di sini lepas tugas. Kata Yuda, ada makelar pasar nawarin upah dobel buat kawal peti malam tanpa cap Tantri."},
	{"name": "Wedang Jahe Lentera", "rumor": "Lampu lorong Kota Bawah makin cepat redup kalau tengah malam ada gerobak peti kristal lewat gerbang timur - Kinanti kemarin sampai ikut mencatat di pinggir selokan."},
	{"name": "Roti Panggang Bawang Kota", "rumor": "Subuh tadi tiga karung gandum tak bernomor lagi-lagi mendarat dekat Dapur Umum Guru Lestari. Warga diam saja; yang penting anak-anak tidak tidur lapar."},
	{"name": "Sup Tulang Pekerja", "rumor": "Buruh Lembah Besi kemarin ribut di belakang Balai Lelang Bastian menuntut uang bahaya ke Saudagar Prawira. Katanya lorong tambang makin dingin sejak kristal dikeruk dalam."},
	{"name": "Nasi Bakar Ikan Asap Teluk", "rumor": "Garam dan ikannya datang dari dermaga Nahkoda Pandu. Kelasi pesisir bilang kapal timur berani bayar mahal demi tiap serpihan kristal dari benua kita."},
	{"name": "Ketan Hangat Kelapa", "rumor": "Cakra si juru ukur jalan kemarin duduk lama di bangku pojok ngobrol sama Kang Jati. Sopan sekali cara bicaranya - jelas bukan tukang ukur biasa."},
]

const DISTRICT_PROFILES: Dictionary = {
	&"kgate": {
		"name": "Gerbang Seribu Lentera",
		"tone": "Perlintasan kafilah, barak pemeriksaan cukai Kapten Bratasena, dan markas Balai Pemburu Tapak Senja.",
	},
	&"kpasar": {
		"name": "Distrik Pasar Raya",
		"tone": "Denyut dagang benua, teriakan lapak pangan, Balai Lelang Bastian, dan gudang Serikat Dagang Saudagar Prawira.",
	},
	&"kpermukiman": {
		"name": "Distrik Permukiman & Balai Dewan",
		"tone": "Taman air mancur yang tenang, Katedral tua, rumah keluarga berada, dan Balai Dewan tempat Wakil Dewan Widya bergulat dengan kas kota.",
	},
	&"kakademi": {
		"name": "Distrik Akademi Cahaya",
		"tone": "Pelataran rune, observatorium, rumah kaca, dan Arsip Akademi di bawah pengawasan ketat Rektor Seno.",
	},
	&"kbawah": {
		"name": "Kota Bawah",
		"tone": "Bengkel berat, saluran air berlumut, Dapur Umum Guru Lestari, klinik lorong Kang Jati, dan kehangatan Pasar Malam pekerja.",
	},
}

const DISTRICT_AMBIENT_CHATTER: Dictionary = {
	&"kgate": [
		"Penjaga Gerbang: \"Tunjukkan surat muatan! Gerobak bercap kuningan jalur cepat silakan minggir ke lajur kanan - tunggu tanda tangan Kapten Bratasena.\"",
		"Kuli Kafilah: \"Roda kereta patah dua kali di Jalan Raya Lama, sekarang cukai masuk naik lagi. Untung kuda Juragan Mahesa tahan banting.\"",
		"Pemburu Balai Tapak: \"Jangan asal cabut lembar merah di papan Tantri! Kalau nama buruannya dikosongkan, tanyakan dulu ke Ketua Baskara atau Dirga.\"",
		"Pembantu Bengkel Lingga: \"Baja jatah Istana ditahan lagi bulan ini. Bilang ke para pemburu, rawat baik-baik mata kapak dan pasak palunya!\"",
	],
	&"kpasar": [
		"Pedagang Gandum: \"Tepung barat baru turun! Jangan protes ke aku kalau harganya naik dua keping - tanya ke gudang besar kenapa stok ditahan sejak kemarin!\"",
		"Penjaja Garam Pesisir: \"Garam awet asli Desa Pesisir! Lebih susah didapat sejak air hulu Rawa Senja keruh, cepat beli sebelum habis diborong kafe!\"",
		"Pengunjung Balai Lelang: \"Juru Lelang Bastian lagi-lagi melepas serpihan kristal bening ke makelar luar. Konon utusan Benua Timur berani tawar tiga kali lipat.\"",
		"Kuli Gudang Serikat: \"Orang-orang gampang mencela Saudagar Prawira, padahal kalau gudang ini tutup, tiga ratus kepala keluarga di pasar mau makan apa?\"",
	],
	&"kpermukiman": [
		"Warga Permukiman: \"Taman air mancur memang tenang, tapi lihat lentera sudut selatan semalam - berkedip dua kali seperti sumbu mau habis.\"",
		"Juru Tulis Balai Dewan: \"Wakil Dewan Widya belum pulang sejak subuh. Surat tagihan Bendahara Dananjaya datang berbarengan dengan keluhan lumbung Bu Prapti.\"",
		"Pengunjung Katedral: \"Lonceng siang membuat hati sedikit lega, meski rumor wajib militer Panglima Gandewa mulai membuat para orang tua gelisah.\"",
		"Pedagang Sutra: \"Katanya kas kota lagi tekor besar. Selama jalan utama tetap aman dan lentera menyala, biarlah urusan nota utang diselesaikan Dewan.\"",
	],
	&"kakademi": [
		"Pelajar Sihir: \"Kamu dengar perdebatan di depan Arsip tadi? Kinanti bersikeras kurva redup lentera timur bukan salah perawatan prisma.\"",
		"Peneliti Herbologi: \"Bunga lentera di pot uji mendadak pucat begitu kita pakai contoh tanah dari pinggir tambang tua. Persis seperti surat Nimas dari Desa Rempah.\"",
		"Asisten Astronomi: \"Anggaran pengganti lensa dipotong lagi bulan ini, tapi Rektor Seno tetap melarang siapa pun membuka rak Perang Akar di ruang atas.\"",
		"Mahasiswa Senior: \"Kalau mau belajar tenang tanpa dengar kabar pajak atau perang, duduk saja di kafe halaman - teh mint di sini bikin kepala jernih.\"",
	],
	&"kbawah": [
		"Antrean Dapur Umum: \"Syukurlah bubur Guru Lestari masih mengepul pagi ini. Katanya tadi malam ada kiriman karung tanpa nama lewat pintu belakang.\"",
		"Buruh Bengkel: \"Anak-anak muda di lorong barat makin panas gara-gara razia cukai dan surat wajib militer. Untung Kang Jati masih bisa menahan mereka.\"",
		"Pedagang Pasar Malam: \"Ayo mampir! Sate rempah dan wedang jahe masih panas - gratis cerita jalanan buat yang pulang kerja lembur dari tambang barat!\"",
		"Pekerja Tambang: \"Jangan sentuh batu dingin di lorong terdalam tanpa sarung tebal. Minggu lalu dua gerobak baru keluar, besoknya lampu lorong sini langsung meredup.\"",
	],
}

const BRANCH_FLAG_ORDER: Array[String] = [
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

const BRANCH_DISTRICT_NOTES: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		&"kgate": "Laporan Cukai Gerbang: Surat audit pajak dari Ibu Kota sudah ditempel di pos Kapten Bratasena - kereta gandum Desa Pertanian diperiksa ketat bersama timbangan resmi.",
		&"kpasar": "Pedagang Gandum: \"Petugas audit Istana baru saja menyalin buku gudang Serikat. Penimbunan mulai berkurang, tapi antrean pemeriksaan di gerbang makin panjang.\"",
		&"kpermukiman": "Juru Tulis Balai Dewan: \"Wakil Dewan Widya lega peninjauan pajak Istana akhirnya mencatat keluhan Bu Prapti, walau tagihan kota tetap ketat.\"",
		&"kakademi": "Peneliti Arsip: \"Pangeran Cakra mengirim salinan laporan pangan Desa Pertanian ke meja baca Akademi agar pola paceklik ikut dipetakan.\"",
		&"kbawah": "Warga Kota Bawah: \"Razia gerbang makin rapat sejak audit Istana turun - kiriman gandum tak bernomor buat Dapur Umum Guru Lestari sempat tersendat dua malam.\"",
	},
	"bm1_kuota_kompromi_aktif": {
		&"kgate": "Laporan Cukai Gerbang: Izin kuota kompromi Balai Dewan dan Serikat Dagang berlaku mulai subuh ini - gerobak gandum barat melintas tertib tanpa antre panjang.",
		&"kpasar": "Kuli Pasar Raya: \"Harga tepung akhirnya tenang sejak Wakil Dewan Widya dan Saudagar Prawira meneken kuota baru. Kuli bongkar bisa makan teratur lagi pekan ini.\"",
		&"kpermukiman": "Warga Permukiman: \"Suasana Balai Dewan jauh lebih reda hari ini. Kuota kompromi membuat harga roti di sekitar taman kembali masuk akal.\"",
		&"kakademi": "Mahasiswa Senior: \"Kantin Akademi tidak lagi mengeluh kekurangan gandum, meski kabar dari Padang Angin dan Desa Pertanian bilang untung petani masih tipis.\"",
		&"kbawah": "Buruh Bengkel: \"Harga roti di pasar atas memang stabil, tapi Kang Jati bilang jatah warga lorong masih bergantung pada janji gudang Serikat.\"",
	},
	"bm1_jalur_pangan_terbuka": {
		&"kgate": "Laporan Cukai Gerbang: Patroli cukai diperketat dua lapis di gerbang selatan gara-gara selisih karung gandum yang mengalir langsung menuju Kota Bawah.",
		&"kpasar": "Pedagang Pasar Raya: \"Stok gandum gudang atas agak menyusut karena sebagian hasil panen barat dialihkan ke bawah. Makelar Serikat sibuk mencari alasan.\"",
		&"kpermukiman": "Juru Tulis Balai Dewan: \"Nota protes Serikat Dagang menumpuk di meja Widya soal jalur pangan Desa Pertanian, namun jumlah laporan warga kelaparan turun drastis.\"",
		&"kakademi": "Kinanti: \"Kabar baik dari lorong selatan - Dapur Umum Guru Lestari kembali penuh berkat jalur pangan Bu Prapti dan Kang Jati.\"",
		&"kbawah": "Antrean Dapur Umum: \"Pagi ini bubur hangat lebih kental dan cukup sampai pekerja pulang malam! Jalur pangan langsung dari Bu Prapti benar-benar menyelamatkan lorong ini.\"",
	},
	"bm2_kontrak_galih_aktif": {
		&"kgate": "Laporan Cukai Gerbang: Gerobak garam dan perkakas berkontrak terbatas milik Galih lewat lancar menuju Desa Lumina bersama kuda angkut Juragan Mahesa.",
		&"kpasar": "Makelar Serikat: \"Kontrak desa selatan sudah jalan! Kios Bu Sari kembali ramai, walau beberapa pengumpul luar ikut melirik pinggiran Hutan Lumina.\"",
		&"kpermukiman": "Pedagang Sutra: \"Pasokan wol dari Desa Ternak dan garam jalur selatan kembali mengalir lancar sejak urusan kuda Juragan Mahesa beres.\"",
		&"kakademi": "Peneliti Herbologi: \"Kami mendengar pengumpul swasta mulai sering berkeliaran di tepi hutan selatan - semoga mereka tidak mengganggu lumut lumen dekat Pohon Induk.\"",
		&"kbawah": "Pekerja Tambang: \"Kafilah timur Juragan Mahesa masih mengantar pasokan ke bengkel kita, tapi kusirnya bilang tepi hutan kini makin banyak pendatang asing.\"",
	},
	"bm2_jalur_tikus_disegel": {
		&"kgate": "Laporan Cukai Gerbang: Kapten Bratasena memasang palang jaga permanen di jalan tikus timur - penyelundupan peti kristal tanpa cap resmi terhenti total.",
		&"kpasar": "Pengunjung Balai Lelang: \"Harga serpihan kristal gelap melonjak karena jalan tikus Desa Ternak disegel garnisun. Beberapa makelar terpaksa menanggung denda kontrak.\"",
		&"kpermukiman": "Warga Permukiman: \"Kabarnya gerobak resmi di Jalan Raya Lama jauh lebih aman sekarang, meski Desa Ternak sedang menjalani pemeriksaan pembukuan ketat.\"",
		&"kakademi": "Rektor Seno: \"Tertutupnya jalur selundupan timur memberi waktu berharga bagi Akademi untuk memantau kestabilan lentera sektor selatan.\"",
		&"kbawah": "Pemburu Muda Yuda: \"Makelar gelap di pojok Pasar Malam mendadak menghilang sejak Kapten Bratasena menyegel jalur timur dan mencatat denda kontrak Galih.\"",
	},
	"bm2_peti_bertanda_dilacak": {
		&"kgate": "Laporan Cukai Gerbang: Dua peti kristal bertanda khusus yang ditahan di gerbang mengungkap rute bayangan hingga ruang perbendaharaan Ibu Kota.",
		&"kpasar": "Kuli Gudang Serikat: \"Sejak peti bertanda itu terlacak ke meja atas, Serikat tidak lagi berani memotong harga kuli dan pedagang kecil terlalu dalam di Pasar Raya.\"",
		&"kpermukiman": "Juru Tulis Balai Dewan: \"Wakil Dewan Widya diam-diam menyimpan salinan bukti kuota bayangan Bendahara Dananjaya untuk rapat kota berikutnya.\"",
		&"kakademi": "Kinanti: \"Bukti peti bertanda yang dilacak sampai Ibu Kota cocok persis dengan tabel penurunan pendar lentera timur di buku catatanku!\"",
		&"kbawah": "Buruh Bengkel: \"Preman suruhan makelar sempat ribut di ujung lorong, tapi sekarang warga tahu ke mana larinya bijih dan kristal yang selama ini ditahan.\"",
	},
	"bm3_ekologi_pulih_keras": {
		&"kgate": "Laporan Cukai Gerbang: Peti kristal gelap yang disita dari pelabuhan selatan disimpan di bawah kunci ganda; pasokan botol kaca makelar untuk sementara melambat.",
		&"kpasar": "Penjaja Ikan Teluk: \"Ikan dari Desa Pesisir kembali segar dan melimpah! Hanya saja pengrajin botol kaca mengeluh kiriman dari makelar timur tersendat.\"",
		&"kpermukiman": "Pengunjung Katedral: \"Lentera malam di sekitar taman terasa lebih hangat dan stabil belakangan ini, sejalan dengan pulihnya lereng Desa Rempah.\"",
		&"kakademi": "Peneliti Herbologi: \"Sita keras di lereng rempah dan dermaga membuat lumut lumen kembali berpendar terang, meski pasokan tabung kaca Akademi harus dihemat.\"",
		&"kbawah": "Pasien Klinik Kang Jati: \"Perawat Kenanga dari Akademi dan Kang Jati harus menghemat botol ramuan kaca, tetapi herba segar dari Nimas kini jauh lebih manjur.\"",
	},
	"bm3_manifes_timur_terbuka": {
		&"kgate": "Laporan Cukai Gerbang: Kapal kayu dan paku perbaikan dermaga dari jalur timur kembali masuk lewat Desa Pesisir bersama salinan manifes terbuka untuk Akademi.",
		&"kpasar": "Pedagang Pasar Raya: \"Terbukanya catatan gudang Serikat lewat informasi buruh membuat pungutan pasar atas melonggar, dan pasokan baja timur tetap datang.\"",
		&"kpermukiman": "Warga Permukiman: \"Utusan Duta Soraya terlihat bertukar catatan gejala kristal secara terbuka dengan Akademi - ternyata Benua Timur menghadapi kabut serupa.\"",
		&"kakademi": "Kinanti: \"Salinan manifes Benua Timur membuka mata kami soal pola redupnya kristal lintas lautan, walau Nimas masih bekerja keras memulihkan lereng rempah.\"",
		&"kbawah": "Warga Lorong Selatan: \"Buruh yang kemarin dibantu obat rempahnya pulang membawa kabar lokasi gudang timbunan Serikat. Kali ini warga bawah tidak dibiarkan sendirian.\"",
	},
	"bm_nota_widya_diam": {
		&"kgate": "Laporan Cukai Gerbang: Gaji regu penjaga cair penuh hari ini sesuai nota Balai Dewan, namun Kapten Bratasena menandai selisih satu peti kristal bercap kuningan yang melintas tanpa dibongkar.",
		&"kpasar": "Pedagang Gandum: \"Subsidi tepung dari Balai Dewan turun tepat waktu sehingga harga roti tidak melompat, walau kuli gudang masih membicarakan peti tertutup tadi malam.\"",
		&"kpermukiman": "Juru Tulis Balai Dewan: \"Wakil Dewan Widya berhasil mengamankan gaji gerbang dan subsidi pangan tanpa bentrok dengan Serikat, meski lembar nota kuningan itu tetap membebani pikirannya.\"",
		&"kakademi": "Kinanti: \"Grafik lentera timur mencatat getaran tipis tepat pada jam satu peti bercap kuningan itu dilewatkan di gerbang - aku menyimpannya di catatan lapangan.\"",
		&"kbawah": "Buruh Bengkel: \"Harga tepung di pasar aman karena subsidi cair, tapi kabar peti kristal yang lolos di gerbang bikin warga lorong makin waspada.\"",
	},
	"bm_nota_bratasena_buka": {
		&"kgate": "Laporan Cukai Gerbang: Peti gelap bercap kuningan resmi disita Kapten Bratasena sebagai barang bukti terbuka; regu pos berjaga ketat meski anggaran belanja barak menipis sementara.",
		&"kpasar": "Kuli Gudang Serikat: \"Saudagar Prawira membekukan pinjaman darurat Balai Dewan begitu peti bercap kuningan dibongkar di gerbang. Suasana Pasar Raya jadi tegang sepanjang siang.\"",
		&"kpermukiman": "Juru Tulis Balai Dewan: \"Wakil Dewan Widya memutar otak menambal kas kota usai pembekuan pinjaman Serikat, namun warga sekitar taman menghargai transparansi pemeriksaan gerbang.\"",
		&"kakademi": "Peneliti Arsip: \"Sampel dari peti gelap sitaan Kapten Bratasena membuktikan adanya pengiriman serpihan kristal di luar daftar resmi Akademi.\"",
		&"kbawah": "Antrean Dapur Umum: \"Kang Jati ikut mengawasi harga beras sejak pinjaman kota dibekukan Serikat, tapi banyak pekerja sini salut pada sikap tegas Kapten Bratasena.\"",
	},
	"bm_buku_publikasi_terbuka": {
		&"kgate": "Laporan Cukai Gerbang: Balai Pemburu Tapak Senja menerima salinan buku data tandingan Kinanti dan Pangeran Cakra sebagai acuan baru pemetaan jalur rawan paku segel.",
		&"kpasar": "Pedagang Pasar Raya: \"Salinan terbuka buku data paku segel sempat bikin pembeli memborong minyak lampu dan garam pagi tadi, sebelum petugas Dewan menenangkan suasana pasar.\"",
		&"kpermukiman": "Warga Permukiman: \"Rapat Balai Dewan penuh oleh warga yang meminta penjelasan lanjut setelah buku data Kinanti dan Pangeran Cakra dipublikasikan secara terbuka.\"",
		&"kakademi": "Kinanti: \"Dengan terbukanya buku data tandingan dan pertukaran catatan Benua Timur, akhirnya semua peneliti dan warga bisa ikut menjaga keseimbangan tanpa ditutup-tutupi.\"",
		&"kbawah": "Warga Kota Bawah: \"Selembar ringkasan buku data Kinanti ditempel di dekat Dapur Umum Guru Lestari - akhirnya kami tahu kenapa lampu lorong selatan sering meredup.\"",
	},
	"bm_buku_protokol_terkendali": {
		&"kgate": "Laporan Cukai Gerbang: Arus kafilah dan penjagaan gerbang berjalan tenang tanpa kepanikan pasar mengikuti edaran protokol terkendali dari Akademi dan Istana.",
		&"kpasar": "Pedagang Pasar Raya: \"Pasar hari ini ramai dan stabil seperti biasa; tak ada kepanikan harga karena Akademi dan Istana memilih riset senyap tanpa pengumuman gaduh.\"",
		&"kpermukiman": "Pengunjung Katedral: \"Ketertiban kota tetap terjaga berkat protokol Rektor Seno dan Ratu Wali Nirmala, walau sebagian warga penasaran isi riset bersama Benua Timur.\"",
		&"kakademi": "Rektor Seno: \"Protokol terkendali menjaga kerja sama teknis Akademi dan Benua Timur tetap berjalan tanpa mengguncang pasar, meski Kinanti memilih meneliti sendiri di Kota Bawah.\"",
		&"kbawah": "Buruh Bengkel: \"Kinanti datang lagi sore ini membawa alat ukur lentera ke lorong selatan; katanya kalau hasil riset Akademi belum dibuka, warga bawah tetap harus dijaga langsung.\"",
	},
	"bm_sendaru_reformasi_cakra": {
		&"kgate": "Laporan Cukai Gerbang: Surat wajib militer paksa dari utara resmi dicabut; Kapten Bratasena dan Ksatria Wira membuka meja pendaftaran sukarelawan selagi regu Benteng Sendaru bertransisi.",
		&"kpasar": "Kuli Pasar Raya: \"Kuli-kuli muda di gudang akhirnya bisa kerja tenang tanpa takut diseret surat tarik paksa sejak reformasi sukarela Pangeran Cakra, meski kusir utara bilang pos Sendaru sempat agak lengang.\"",
		&"kpermukiman": "Juru Tulis Balai Dewan: \"Salinan audit anggaran barak dari Pangeran Cakra membuat Wakil Dewan Widya bisa memangkas pungutan darurat kota, walau surat kesiapan Benteng Sendaru tetap dipantau.\"",
		&"kakademi": "Peneliti Arsip: \"Rincian audit biaya garnisun yang dibuka Pangeran Cakra dan Ksatria Wira kini diarsipkan bersama peta batas Benteng Sendaru di ruang baca sejarah.\"",
		&"kbawah": "Buruh Bengkel: \"Tidak ada lagi petugas penarik paksa yang menyisir lorong barat sejak reformasi sukarela Cakra disahkan; suasana bengkel dan Pasar Malam jauh lebih tenang.\"",
	},
	"bm_sendaru_pasokan_gandewa": {
		&"kgate": "Laporan Cukai Gerbang: Konvoi cepat ransum, baja, dan barisan Garda Surya menuju Benteng Sendaru dikawal penuh sesuai perintah Panglima Agung Gandewa; pos gerbang menerapkan antrean cukai ketat.",
		&"kpasar": "Pedagang Gandum: \"Kereta pasokan cepat untuk Benteng Sendaru menyerap banyak karung dari desa barat; jalur dagang memang aman oleh Garda Surya, tapi harga eceran naik terasa.\"",
		&"kpermukiman": "Warga Permukiman: \"Kabarnya tembok Benteng Sendaru berdiri amat kokoh berkat anggaran darurat Bendahara Dananjaya, namun surat keberatan cukai desa kembali menumpuk di Balai Dewan.\"",
		&"kakademi": "Mahasiswa Senior: \"Laporan pengerahan penuh Garda Surya ke Benteng Sendaru dibahas hangat di halaman kampus - perbatasan kuat, tetapi sebagian sarjana mencemaskan napas ekonomi lima desa.\"",
		&"kbawah": "Antrean Dapur Umum: \"Perbatasan memang terjaga rapat oleh Panglima Gandewa, tapi beratnya setoran ransum desa bikin harga beras di Kota Bawah ikut mencekik keluarga pekerja.\"",
	},
	"bm_balai_mandiri_koperasi": {
		&"kgate": "Laporan Cukai Gerbang: Balai Pemburu Tapak Senja resmi beroperasi dengan iuran koperasi lima desa dan kafilah; Ketua Baskara tetap memprioritaskan panggilan darurat desa, sementara bengkel Balai menghemat setiap batang baja.",
		&"kpasar": "Kusir Kafilah: \"Iuran koperasi kami untuk Balai Tapak Senja terbayar lunas karena regu pemburu langsung turun saat jalan desa terancam, meski Perakit Lingga harus menambal pedang lama daripada membeli tempaan baru.\"",
		&"kpermukiman": "Juru Tulis Balai Dewan: \"Wakil Dewan Widya mencatat kemandirian Balai lewat koperasi desa menenangkan keluhan warga pinggiran, walau dana perawatan senjata mereka masih jauh lebih tipis daripada anggaran barak.\"",
		&"kakademi": "Peneliti Herbologi: \"Balai Tapak Senja yang tetap bebas dari komando barak masih cepat mengirim Pengintai Lintang membantu pemetaan satwa gelisah di sekitar hutan dan ladang.\"",
		&"kbawah": "Buruh Bengkel: \"Bengkel Kang Jati ikut menyisihkan paku dan besi sisa untuk bengkel Perakit Lingga; selama Balai tidak terikat piagam atas, warga bawah merasa masih punya kawan di Gerbang Kota.\"",
	},
	"bm_balai_piagam_garnisun": {
		&"kgate": "Laporan Cukai Gerbang: Piagam Garnisun resmi berlaku di Balai Tapak Senja bersama Kapten Bratasena; peti baja dan gaji pemburu mengalir lancar, namun perintah jaga pos perbatasan mendahului papan kontrak desa.",
		&"kpasar": "Pandai Besi Pasar Raya: \"Pesanan baja dan perbaikan zirah dari Balai Tapak Senja naik tajam sejak Piagam Garnisun diteken, tetapi pedagang desa selatan mengeluh harus menunggu giliran pengawalan lebih lama.\"",
		&"kpermukiman": "Warga Permukiman: \"Patroli gabungan pemburu berpiagam dan regu Garnisun membuat gerbang kota terlihat amat tertib, walau beberapa utusan desa kecil datang ke Balai Dewan menanyakan laporan monster mereka yang belum dijemput.\"",
		&"kakademi": "Mahasiswa Senior: \"Masuknya Balai Tapak Senja ke bawah Piagam Garnisun memperkuat jalur riset perbatasan utara, meski beberapa peneliti lapangan menyayangkan berkurangnya regu pemantau di desa selatan.\"",
		&"kbawah": "Pemburu Muda Yuda: \"Gaji bulanan dan baja baru dari Piagam Garnisun memang meringankan beban keluarga pemburu, tapi rasanya berat tiap kali panggilan dari desa kecil harus ditaruh di bawah jadwal perbatasan.\"",
	},
	"bm_kuil_rawat_warga": {
		&"kgate": "Laporan Cukai Gerbang: Pos gerbang diminta memeriksa ketat gerobak pengumpul luar usai panduan perawatan lentera Pendeta Elian dibagikan ke lima desa; lentera jalur luar menyala mandiri namun Katedral mewaspadai pencurian serpihan.",
		&"kpasar": "Pedagang Minyak Lampu: \"Perajin dari lima desa ramai membeli rangka kuningan dan kaca pelita sejak panduan perawatan Kuil dibuka, sementara pengawas Katedral ikut memantau agar tak ada serpihan liar diperjualbelikan.\"",
		&"kpermukiman": "Pengunjung Katedral: \"Uskup Vaelen terus mengingatkan agar pembagian ilmu rawat lentera ke desa dibarengi pengawasan ketat, sebab bila serpihan bocor ke pemburu liar seluruh jalur bisa terancam.\"",
		&"kakademi": "Kinanti: \"Membagi panduan perawatan lentera bersama Pendeta Elian, Pertapa Sura, dan Penjaga Nila membuat desa tak lagi lumpuh saat pelita meredup, asal kita ikut memantau celah penjarah.\"",
		&"kbawah": "Buruh Bengkel: \"Salinan panduan rawat lentera sudah sampai ke bengkel Kang Jati! Sekarang kalau lampu lorong selatan berkedip, kami bisa merawatnya sendiri tanpa menunggu petugas atas turun seminggu kemudian.\"",
	},
	"bm_kuil_jaga_katedral": {
		&"kgate": "Laporan Cukai Gerbang: Peti serpihan lentera resmi bersegel Katedral dan Akademi kini melintas di bawah kawalan ketat; upaya penyelundupan serpihan merosot tajam dan tiang Gerbang Seribu Lentera berpendar stabil.",
		&"kpasar": "Pedagang Pasar Raya: \"Malam di Pasar Raya terang dan tenang sejak Uskup Vaelen dan Rektor Seno memusatkan perawatan lentera di kota, tapi pedagang desa mengeluh tidak lagi bisa memperbaiki pelita kampung tanpa kuota resmi.\"",
		&"kpermukiman": "Juru Tulis Balai Dewan: \"Penjagaan terpusat di Katedral menstabilkan nyala seluruh taman dan jalan utama kota, namun Wakil Dewan Widya mulai menerima keluhan desa luar yang merasa makin bergantung pada kuota kota.\"",
		&"kakademi": "Rektor Seno: \"Memusatkan stok serpihan di Katedral dan Akademi mencegah kebocoran ke tangan pemburu liar serta menjaga kestabilan lentera kota, meski kita wajib memastikan kurir kuota desa tidak terlambat.\"",
		&"kbawah": "Warga Kota Bawah: \"Lampu jalan utama memang jadi jauh lebih awet di bawah pengawasan Katedral, tapi kami di lorong pinggiran tetap harus menanti jadwal petugas resmi setiap kali lentera meredup.\"",
	},
}


static func is_night_market_open(hour: float, rain_intensity: float) -> bool:
	if rain_intensity >= 0.42:
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= 17.5 or h < 5.5


static func is_gate_lanterns_lit(hour: float, rain_intensity: float) -> bool:
	if rain_intensity >= 0.25:
		return true
	var h: float = fposmod(hour, 24.0)
	return h >= 17.5 or h < 6.0


static func are_butterflies_out(hour: float, rain_intensity: float) -> bool:
	if rain_intensity >= 0.20:
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= 7.0 and h < 17.5


static func cathedral_bell_slot(hour: float) -> StringName:
	var h: float = fposmod(hour, 24.0)
	if h >= 12.0 and h < 12.35:
		return &"noon"
	if h >= 18.0 and h < 18.35:
		return &"dusk"
	return &""


static func prune_old_flags(gs: Object) -> int:
	if gs == null:
		return 0
	var flags_v: Variant = gs.get(&"flags")
	if not (flags_v is Dictionary):
		return 0
	var flags_dict: Dictionary = flags_v as Dictionary
	if flags_dict.is_empty():
		return 0
	var cur_day: int = int(gs.get(&"world_day"))
	var stale_keys: Array[Variant] = []
	for fk: String in DAILY_DISTRICT_FLAGS:
		if flags_dict.has(fk) and int(flags_dict[fk]) != cur_day:
			stale_keys.append(fk)
		var fk_sn: StringName = StringName(fk)
		if flags_dict.has(fk_sn) and int(flags_dict[fk_sn]) != cur_day:
			stale_keys.append(fk_sn)
	var removed: int = 0
	for rk: Variant in stale_keys:
		if flags_dict.erase(rk):
			removed += 1
	return removed


static func _format_cargo_list(items_v: Variant, max_items: int = 3) -> String:
	if not (items_v is Array):
		return ""
	var out: PackedStringArray = PackedStringArray()
	for it_v: Variant in (items_v as Array):
		if out.size() >= max_items:
			break
		var iid: StringName = StringName(str(it_v))
		var nm: String = ContinentGeography.sanitize_text(ItemDatabase.display_name(iid)).strip_edges()
		if not nm.is_empty() and not out.has(nm):
			out.append(nm)
	return ", ".join(out)


## Peringatan & kabar arus niaga live untuk distrik kota: mencakup status `disrupted` seluruh 7 armada
## (termasuk `perahu_teluk_pesisir` & `tongkang_sungai_senja`) serta lonjakan permintaan `-2` atas 14 komoditas
## (termasuk `carrot`, `cabbage`, & `fine_sand`).
static func live_trade_alert_for_district(district_id: StringName, gs: Object) -> String:
	if gs == null:
		return ""
	var eff_dist: StringName = district_id if DISTRICT_PROFILES.has(district_id) else &"kgate"
	var tsim_v: Variant = gs.get(&"transport_sim")
	var esim_v: Variant = gs.get(&"economy_sim")
	var flags_v: Variant = gs.get(&"flags")
	var fl_dict: Dictionary = (flags_v as Dictionary) if (flags_v is Dictionary) else {}

	var disrupted_st: Dictionary = {}
	if tsim_v is WorldTransportSim:
		var tsim: WorldTransportSim = tsim_v as WorldTransportSim
		var prio_list: Array = DISTRICT_FLEET_PRIORITY.get(eff_dist, WorldTransportSim.FLEET_ORDER) as Array
		for fid_v: Variant in prio_list:
			var fid: StringName = fid_v as StringName
			if tsim.get_fleet_status(fid) == &"disrupted":
				disrupted_st = tsim.get_fleet_state(fid)
				if not disrupted_st.is_empty():
					break
		if disrupted_st.is_empty():
			for fid2: StringName in WorldTransportSim.FLEET_ORDER:
				if tsim.get_fleet_status(fid2) == &"disrupted":
					disrupted_st = tsim.get_fleet_state(fid2)
					if not disrupted_st.is_empty():
						break

	var local_urgent: PackedStringArray = PackedStringArray()
	var city_urgent: PackedStringArray = PackedStringArray()
	if esim_v is WorldEconomySim:
		var esim: WorldEconomySim = esim_v as WorldEconomySim
		for item_id: StringName in WorldEconomySim.TRADE_COMMODITIES:
			if esim.get_supply_level(eff_dist, item_id, fl_dict) <= -2:
				var nm_loc: String = ContinentGeography.sanitize_text(ItemDatabase.display_name(item_id)).strip_edges()
				if not nm_loc.is_empty() and not local_urgent.has(nm_loc) and local_urgent.size() < 3:
					local_urgent.append(nm_loc)
		if local_urgent.is_empty() and eff_dist != &"kpasar":
			for item_id2: StringName in WorldEconomySim.TRADE_COMMODITIES:
				if esim.get_supply_level(&"kpasar", item_id2, fl_dict) <= -2:
					var nm_mkt: String = ContinentGeography.sanitize_text(ItemDatabase.display_name(item_id2)).strip_edges()
					if not nm_mkt.is_empty() and not city_urgent.has(nm_mkt) and city_urgent.size() < 3:
						city_urgent.append(nm_mkt)
		if local_urgent.is_empty() and city_urgent.is_empty():
			for urg_entry: Dictionary in esim.get_urgent_demands():
				var urg_iid: StringName = urg_entry.get("item_id", &"") as StringName
				if urg_iid == &"":
					continue
				var nm_any: String = ContinentGeography.sanitize_text(ItemDatabase.display_name(urg_iid)).strip_edges()
				if not nm_any.is_empty() and not city_urgent.has(nm_any) and city_urgent.size() < 3:
					city_urgent.append(nm_any)

	var urgent_pick: PackedStringArray = local_urgent if not local_urgent.is_empty() else city_urgent
	var parts: PackedStringArray = PackedStringArray()

	if not disrupted_st.is_empty():
		var df_id: StringName = disrupted_st.get("id", &"") as StringName
		var df_name: String = ContinentGeography.sanitize_text(str(disrupted_st.get("name", "Armada Niaga")))
		var cargo_str: String = _format_cargo_list(disrupted_st.get("active_cargo_items", disrupted_st.get("cargo_items", [])))
		if df_id == &"perahu_teluk_pesisir":
			if not cargo_str.is_empty():
				parts.append("%s pengangkut %s sedang terhadang di perairan tenggara Desa Pesisir (Suar Pantai teluk menyala meminta bantuan)." % [df_name, cargo_str])
			else:
				parts.append("%s sedang terhadang di perairan tenggara Desa Pesisir (Suar Pantai teluk menyala meminta bantuan)." % df_name)
		elif df_id == &"tongkang_sungai_senja":
			if not cargo_str.is_empty():
				parts.append("%s pengangkut %s tertahan pencegat di hilir muara Sungai Senja (periksa Suar Pantai di tepian barat Rawa Senja)." % [df_name, cargo_str])
			else:
				parts.append("%s tertahan pencegat di hilir muara Sungai Senja (periksa Suar Pantai di tepian barat Rawa Senja)." % df_name)
		else:
			var fwd: bool = bool(disrupted_st.get("going_forward", true))
			var tgt_reg: StringName = (disrupted_st.get("dest", &"kpasar") as StringName) if fwd else (disrupted_st.get("origin", &"village") as StringName)
			var tgt_label: String = ContinentGeography.canonical_region_name(String(tgt_reg))
			if not cargo_str.is_empty():
				parts.append("%s pengangkut %s terhadang di jalur menuju %s." % [df_name, cargo_str, tgt_label])
			else:
				parts.append("%s terhadang di jalur menuju %s." % [df_name, tgt_label])

	if not urgent_pick.is_empty():
		var dist_label: String = str((DISTRICT_PROFILES.get(eff_dist, DISTRICT_PROFILES[&"kgate"]) as Dictionary).get("name", "Kota Lumina"))
		if not local_urgent.is_empty():
			parts.append("Permintaan mendesak di %s: stok %s sedang sangat dicari pedagang." % [dist_label, ", ".join(urgent_pick)])
		else:
			parts.append("Lonjakan permintaan pasar kota: pasokan %s sedang menipis tajam." % ", ".join(urgent_pick))

	if parts.is_empty():
		return ""
	return ContinentGeography.sanitize_text(" ".join(parts))


static func check_and_mark_cathedral_bell(gs: GameStateStore, hour: float) -> StringName:
	if gs == null:
		return &""
	prune_old_flags(gs)
	var slot: StringName = cathedral_bell_slot(hour)
	if slot == &"":
		return &""
	var fk: String = FLAG_CATHEDRAL_BELL_NOON_DAY if slot == &"noon" else FLAG_CATHEDRAL_BELL_DUSK_DAY
	if int(gs.flags.get(fk, 0)) == gs.world_day:
		return &""
	gs.flags[fk] = gs.world_day
	return slot


static func can_claim_gate_log(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	prune_old_flags(gs)
	return int(gs.flags.get(FLAG_GATE_LOG_DAY, 0)) != gs.world_day


static func district_profile(district_id: StringName) -> Dictionary:
	return (DISTRICT_PROFILES.get(district_id, DISTRICT_PROFILES[&"kgate"]) as Dictionary).duplicate()


static func branch_district_note(district_id: StringName, gs: GameStateStore) -> String:
	if gs == null:
		return ""
	var active_notes: Array[String] = []
	for flag_key: String in BRANCH_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var by_dist: Dictionary = BRANCH_DISTRICT_NOTES.get(flag_key, {}) as Dictionary
		var note: String = str(by_dist.get(district_id, by_dist.get(&"kgate", "")))
		if not note.is_empty():
			active_notes.append(note)
	if active_notes.is_empty():
		return ""
	var pick_idx: int = posmod(maxi(1, gs.world_day) - 1, active_notes.size())
	return active_notes[pick_idx]


static func district_chatter(district_id: StringName, gs: GameStateStore, hour: float, weather_mode: StringName, index: int = 0) -> String:
	var base_pool: Array = DISTRICT_AMBIENT_CHATTER.get(district_id, DISTRICT_AMBIENT_CHATTER[&"kgate"]) as Array
	var pool: Array[String] = []
	for raw_line: Variant in base_pool:
		pool.append(str(raw_line))
	if gs != null:
		for flag_key: String in BRANCH_FLAG_ORDER:
			if not bool(gs.flags.get(flag_key, false)):
				continue
			var by_dist: Dictionary = BRANCH_DISTRICT_NOTES.get(flag_key, {}) as Dictionary
			var bnote: String = str(by_dist.get(district_id, ""))
			if not bnote.is_empty():
				pool.append(bnote)
	if pool.is_empty():
		return ""
	var day_num: int = gs.world_day if gs != null else 1
	var h_slot: int = int(floor(fposmod(hour, 24.0) / 6.0))
	var line: String = pool[posmod(day_num - 1 + h_slot + absi(index), pool.size())]
	if weather_mode == &"rain":
		return "%s (Hujan sore membuat warga berbicara lebih cepat di bawah kanopi.)" % line
	return line


static func read_gate_log(gs: GameStateStore, weather_mode: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var dow: int = gs.day_of_week()
	var entry: String = GATE_LOGS[posmod(dow, GATE_LOGS.size())]
	var weather_note: String = "Cuaca hujan membuat petugas memasang lentera gerbang lebih awal sementara kusir berteduh di depan Balai Pemburu." if weather_mode == &"rain" else "Lampu gerbang disiapkan menyala saat senja tiba; penjaga tetap memeriksa cap muatan dengan teliti."
	var chatter: String = district_chatter(&"kgate", gs, gs.world_hour, weather_mode, dow)
	var branch_note: String = branch_district_note(&"kgate", gs)
	var claimed_today: bool = can_claim_gate_log(gs)
	if claimed_today:
		gs.flags[FLAG_GATE_LOG_DAY] = gs.world_day
		gs.heal_player(GATE_TEA_HEAL_HP)
		gs.stamina = gs.max_stamina
		gs.grant_rewards(GATE_LOG_EXP, 0)
	var pages: PackedStringArray = PackedStringArray([
		"Buku Log Gerbang Seribu Lentera - Hari %d (%s): %s" % [gs.world_day, gs.day_name(), entry],
		"%s %s" % [
			weather_note,
			"Penjaga menyuguhkan secangkir teh hangat (+%d HP, Stamina penuh, +%d EXP)!" % [GATE_TEA_HEAL_HP, GATE_LOG_EXP] if claimed_today else "Terima kasih telah memeriksa laporan gerbang hari ini.",
		],
		"Suasana Gerbang - %s" % chatter,
	])
	if not branch_note.is_empty():
		pages.append("Catatan Perkembangan Benua - %s" % branch_note)
	return {
		"ok": true,
		"claimed_reward": claimed_today,
		"pages": pages,
	}


static func can_claim_garden(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	prune_old_flags(gs)
	return int(gs.flags.get(FLAG_GARDEN_DAY, 0)) != gs.world_day


static func visit_noble_garden(gs: GameStateStore, weather_mode: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var weather_desc: String = "Aroma tanah basah dan bunga taman terasa sejuk di bawah rintik hujan; lonceng Katedral bergema lembut di balik pepohonan." if weather_mode == &"rain" else "Kupu-kupu dan harum kelopak mawar menenangkan pikiran di tepi air mancur, jauh dari riuh tawar-menawar Pasar Raya di selatan."
	var chatter: String = district_chatter(&"kpermukiman", gs, gs.world_hour, weather_mode, gs.world_day)
	var branch_note: String = branch_district_note(&"kpermukiman", gs)
	var claimed_today: bool = can_claim_garden(gs)
	if claimed_today:
		gs.flags[FLAG_GARDEN_DAY] = gs.world_day
		gs.clear_all_statuses()
		gs.restore_mp(GARDEN_RESTORE_MP)
		gs.grant_rewards(GARDEN_EXP, 0)
	var pages: PackedStringArray = PackedStringArray([
		"Taman Air Mancur Permukiman: %s" % weather_desc,
		"Aliran mana terasa jernih kembali (+%d MP, status bersih, +%d EXP)!" % [GARDEN_RESTORE_MP, GARDEN_EXP] if claimed_today else "Suasana taman tetap damai menemani langkahmu di Distrik Permukiman.",
		"Obrolan di Tepi Taman - %s" % chatter,
	])
	if not branch_note.is_empty():
		pages.append("Kabar Distrik Permukiman - %s" % branch_note)
	return {
		"ok": true,
		"claimed_reward": claimed_today,
		"pages": pages,
	}


static func can_order_night_stall(gs: GameStateStore, hour: float, rain_intensity: float) -> bool:
	if gs == null:
		return false
	prune_old_flags(gs)
	if not is_night_market_open(hour, rain_intensity):
		return false
	return int(gs.flags.get(FLAG_NIGHT_STALL_DAY, 0)) != gs.world_day


static func order_night_stall(gs: GameStateStore, hour: float, rain_intensity: float) -> Dictionary:
	if gs == null:
		return {"ok": false, "reason": "closed"}
	prune_old_flags(gs)
	if not is_night_market_open(hour, rain_intensity):
		return {"ok": false, "reason": "closed"}
	if int(gs.flags.get(FLAG_NIGHT_STALL_DAY, 0)) == gs.world_day:
		return {"ok": false, "reason": "already_eaten"}
	if gs.gold < NIGHT_STALL_COST:
		return {"ok": false, "reason": "no_gold", "cost": NIGHT_STALL_COST}
	var dish: Dictionary = NIGHT_MARKET_DISHES[posmod(gs.world_day - 1, NIGHT_MARKET_DISHES.size())]
	gs.gold = maxi(0, gs.gold - NIGHT_STALL_COST)
	gs.flags[FLAG_NIGHT_STALL_DAY] = gs.world_day
	gs.heal_player(gs.total_max_hp())
	gs.restore_mp(gs.total_max_mp())
	gs.stamina = gs.max_stamina
	gs.grant_rewards(NIGHT_STALL_EXP, 0)
	return {
		"ok": true,
		"dish_name": str(dish["name"]),
		"rumor": str(dish["rumor"]),
		"cost": NIGHT_STALL_COST,
		"exp": NIGHT_STALL_EXP,
	}


static func is_mine_bonus_day(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	var dow: int = gs.day_of_week()
	return dow == 4 or dow == 6 # Hari Bara (4) atau Hari Pasar (6)


static func can_claim_mine_shift(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	prune_old_flags(gs)
	return int(gs.flags.get(FLAG_MINE_SHIFT_DAY, 0)) != gs.world_day


static func _resolve_weather_mode(gs: Object, weather: StringName) -> StringName:
	if weather != &"":
		return weather
	if gs != null:
		var gs_w: Variant = gs.get(&"weather_mode")
		if gs_w is StringName and (gs_w as StringName) != &"":
			return gs_w as StringName
		if gs_w is String and not (gs_w as String).is_empty():
			return StringName(gs_w as String)
	if WeatherOverlay.ref != null:
		return WeatherOverlay.ref.weather_mode
	return &"clear"


static func inspect_mine_shift(gs: GameStateStore, weather: StringName = &"") -> Dictionary:
	if gs == null:
		return {"ok": false}
	var eff_weather: StringName = _resolve_weather_mode(gs, weather)
	var bonus_ore: bool = is_mine_bonus_day(gs)
	var claimed_today: bool = can_claim_mine_shift(gs)
	var got_ore: bool = false
	if claimed_today:
		gs.flags[FLAG_MINE_SHIFT_DAY] = gs.world_day
		gs.grant_rewards(MINE_SHIFT_EXP, 0)
		if bonus_ore:
			gs.add_item(&"ore", 1)
			got_ore = true
	var report: String = "Urat bijih besi hari ini melimpah sebelum kiriman resmi Istana datang - kepala regu dan rekan Perakit Lingga menyisakan 1x Bijih untukmu!" if bonus_ore else "Penggalian hari ini berjalan ketat di bawah kuota baja Bendahara Dananjaya; bijih tambahan biasanya tersisa pada Hari Bara dan Hari Pasar."
	if eff_weather == &"rain":
		report += " Pompa drainase pintu tambang barat ikut dinyalakan selama hujan turun."
	var lower_chatter: String = district_chatter(&"kbawah", gs, gs.world_hour, eff_weather, gs.world_day)
	var branch_note: String = branch_district_note(&"kbawah", gs)
	var pages: PackedStringArray = PackedStringArray([
		"Catatan Shift Tambang Barat - Hari %d (%s): %s" % [gs.world_day, gs.day_name(), report],
		("Kamu mencatat laporan tambang dan kondisi lorong dingin (+%d EXP%s)!" % [MINE_SHIFT_EXP, ", +1x Bijih" if got_ore else ""]) if claimed_today else "Catatan shift hari ini sudah kamu periksa.",
		"Suara Kota Bawah - %s" % lower_chatter,
	])
	if not branch_note.is_empty():
		pages.append("Kabar Kota Bawah - %s" % branch_note)
	return {
		"ok": true,
		"claimed_reward": claimed_today,
		"got_ore": got_ore,
		"pages": pages,
	}

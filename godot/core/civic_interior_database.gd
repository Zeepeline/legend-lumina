class_name CivicInteriorDatabase
extends RefCounted
## Data & logika murni storytelling serta aktivitas harian 4 interior:
## - clinic_kitchen: Lemari Ramuan Klinik & tonik herbal Perawat Kenanga (1x/hari)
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

const CLINIC_LEDGER_NOTES: Array[String] = [
	"Buku Rujukan Obat: Tiga buruh tambang dari Kota Bawah datang dengan batuk debu dingin. Kang Jati menitipkan rebusan herba sementara menunggu kiriman daun saga segar dari Nimas di Desa Rempah.",
	"Catatan Stok Klinik: Harga botol kaca dan salep naik dua kali lipat sejak pengumpul kota membabat lereng rempah. Perawat Kenanga menyisihkan separuh stok untuk pasien tak mampu tanpa mencatat tagihan.",
	"Daftar Pasien Rutin: Ibu dari pemburu muda Yuda memerlukan ramuan paru tiap awal bulan - tagihan makelar obat terlalu berat, sehingga Klinik bekerja sama dengan Dapur Umum Guru Lestari untuk subsidi bubur hangat.",
	"Nota Barter Medis: Dua peti garam bersih kiriman Nahkoda Pandu dari Desa Pesisir ditukar langsung dengan perban linen untuk prajurit gerbang dan pemburu Balai Tapak yang terluka.",
]

const COUNCIL_LEDGER_NOTES: Array[String] = [
	"Lampiran Kas Balai Dewan: Nota pinjaman lunak dari Saudagar Prawira ditandatangani Wakil Dewan Widya demi membayar gaji tiga puluh penjaga gerbang. Di sudut bawah tertera cap kuningan izin jalur cepat tanpa bongkar bagi peti khusus Serikat.",
	"Berkas Keberatan Desa: Surat Bu Prapti dari Desa Pertanian menuntut peninjauan ulang takaran timbangan gandum dan pengurangan tarikan ransum Panglima Gandewa sebelum cadangan benih tujuh ladang habis.",
	"Tumpukan Arsip Tertunda: Laporan air hulu berbau besi dari Nahkoda Pandu (Desa Pesisir) dan permintaan perbaikan lentera sektor timur masih menunggu pencairan dana dari Bendahara Dananjaya di Ibu Kota.",
	"Daftar Subsidi Pangan: Jatah tepung bersubsidi untuk Kota Bawah tersisa kurang dari sepuluh hari. Coretan pensil Widya di pinggir kertas: 'Kalau Dapur Umum Guru Lestari berhenti mengepul, bukan cuma pasar yang gaduh.'",
]

const GARRISON_RATION_NOTES: Array[String] = [
	"Nota Komando Istana: Surat wajib militer Panglima Gandewa meminta tambahan tenaga muda dari Desa Ternak dan Kota Bawah. Catatan pinggir Kapten Bratasena: 'Jangan panggil putra tunggal keluarga peternak sebelum kita bicara dengan Juragan Mahesa.'",
	"Daftar Ransum Barak: Jatah gandum dan daging asap regu jaga dipotong seperlima bulan ini. Sersan Bima membagi teko teh jahe dengan pemburu Balai Tapak Senja yang ikut memantau Jalan Raya Lama.",
	"Buku Pengawasan Gerbang: Empat peti berat bercap jalur cepat melintas tengah malam tanpa dibuka. Kapten Bratasena menandai tanggalnya dengan tinta merah untuk dicocokkan bersama catatan lapangan Kinanti.",
	"Koordinasi Lapangan: Ketua Baskara dan Juru Kontrak Tantri mengirim rekap migrasi monster dari Pengintai Lintang - seluruh regu selatan diminta memeriksa ujung tombak dan cadangan obor sebelum hujan malam.",
]

const CATHEDRAL_LEDGER_NOTES: Array[String] = [
	"Buku Amal Aula Katedral: Sekarung gandum tanpa nama pengirim diletakkan di serambi subuh tadi untuk diteruskan ke Dapur Umum Kota Bawah - warga menduga kiriman itu datang lewat jalur gelap Desa Pertanian.",
	"Catatan Lentera Altar: Lilin dan prisma di kubah katedral memerlukan perawatan lebih sering bulan ini karena pendar kristal kota terasa makin dingin menjelang tengah malam.",
	"Pesan Pendeta Aula: Pintu Katedral terbuka bagi prajurit Garnisun, kuli Pasar Raya, maupun warga Kota Bawah. Di bawah atap ini, tidak ada cap pajak atau piagam utang yang dibawa masuk.",
]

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

const BRANCH_CIVIC_NOTES: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Pemeriksaan pajak Istana di Desa Pertanian membuat harga bahan pangan desa mulai wajar, namun razia gerbang sempat menahan dua kiriman bubur untuk pasien Kota Bawah.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya melampirkan salinan audit timbangan Istana sebagai bukti bahwa penimbunan gudang Pasar Raya memang memicu lonjakan harga tepung.",
		&"garnisun_hall": "Papan Garnisun: Surat perintah Panglima Gandewa meminta regu jaga memeriksa setiap kereta gandum Desa Pertanian sesuai takaran audit baru dari Ibu Kota.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral mencatat antrean warga Kota Bawah di serambi amal bertambah sejak razia gerbang diperketat pasca audit pajak.",
	},
	"bm1_kuota_kompromi_aktif": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Kuota kompromi gandum Dewan dan Serikat menjaga harga roti stabil bagi keluarga pasien rawat jalan di Kota Lumina.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya menandai nota kuota kompromi dengan tinta hijau - gaji tiga puluh penjaga gerbang dan pasokan pasar aman untuk musim ini.",
		&"garnisun_hall": "Papan Garnisun: Arus ransum barak kembali tertib setelah kuota pangan kota disepakati, meski Panglima Gandewa tetap menagih kesiapan pasukan cadangan.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral bersyukur gejolak harga roti mereda, sambil mengingatkan para jemaat agar tidak melupakan beban petani di Desa Pertanian dan Padang Angin.",
	},
	"bm1_jalur_pangan_terbuka": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Pasien kurang gizi dari Kota Bawah berkurang drastis pekan ini berkat aliran gandum langsung dari Bu Prapti ke Dapur Umum Guru Lestari.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya menghadapi nota protes keras Serikat Dagang soal jalur pangan Kota Bawah, tetapi mencatat angka kelaparan kota turun tajam.",
		&"garnisun_hall": "Papan Garnisun: Instruksi Panglima Gandewa memperketat patroli gerbang selatan untuk melacak karung tanpa cap cukai, sementara Kapten Bratasena menahan diri agar tak memicu bentrok warga.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral menuliskan doa syukur bagi para petani dan pekerja lorong yang saling berbagi gandum tanpa menunggu izin berbelit.",
	},
	"bm2_kontrak_galih_aktif": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Kiriman garam awet dan perban kain melalui kontrak desa selatan kembali lancar, meski beberapa pemburu mengeluhkan pengumpul luar di pinggir hutan.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya mencatat pulihnya arus dagang Desa Lumina dan Desa Ternak lewat kontrak terbatas Galih dan kafilah Juragan Mahesa.",
		&"garnisun_hall": "Papan Garnisun: Pengawal jalur selatan diminta memantau pengumpul swasta yang ikut masuk tepi hutan setelah kontrak desa dibuka; pasokan kuda Juragan Mahesa tetap aman.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral mendoakan agar kembalinya dagang desa tidak mengorbankan ketenangan hutan dan keselamatan para penjelajah muda.",
	},
	"bm2_jalur_tikus_disegel": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Korban luka buruh kawal gelap dari jalur timur tidak lagi berdatangan ke Klinik sejak jalan tikus Desa Ternak ditutup permanen.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya menerima laporan penutupan jalur tikus timur dari Kapten Bratasena serta berkas denda kontrak makelar terhadap Galih.",
		&"garnisun_hall": "Papan Garnisun: Panglima Gandewa memuji penutupan jalur penyelundupan timur oleh Kapten Bratasena dan memerintahkan pemeriksaan berkala atas buku kandang Desa Ternak.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral mencatat udara gerbang timur terasa lebih tenteram tanpa iring-iringan peti gelap tengah malam.",
	},
	"bm2_peti_bertanda_dilacak": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Dua kuli yang sempat berselisih dengan preman makelar telah dirawat di Klinik; terbukanya bukti peti bertanda membuat pekerja pasar lebih berani melapor.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya menyimpan rapat salinan bukti peti kristal bertanda yang mengarah ke kuota bayangan Bendahara Dananjaya di Ibu Kota.",
		&"garnisun_hall": "Papan Garnisun: Kapten Bratasena memasang penjagaan tambahan di pos bukti gerbang setelah dua peti bertanda membongkar keterlibatan oknum logistik atas.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral menulis bahwa kebenaran yang terungkap memang mengundang kegaduhan, tetapi jauh lebih sehat daripada dusta yang menggerogoti diam-diam.",
	},
	"bm3_ekologi_pulih_keras": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Persediaan botol kaca Klinik harus dihemat karena makelar memutus suplai, tetapi sari herba segar dari lereng Desa Rempah jauh lebih manjur dari sebelumnya.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya meninjau keluhan kelangkaan botol kaca dan baja timur, sambil mencatat membaiknya hasil tangkapan ikan Desa Pesisir.",
		&"garnisun_hall": "Papan Garnisun: Panglima Gandewa memperingatkan berkurangnya kiriman baja dari Benua Timur akibat penyitaan peti kristal di dermaga selatan; perawatan senjata barak diutamakan.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral mencatat nyala lentera altar dan kubah kembali tenang dan hangat seiring pulihnya lumut lumen serta air teluk selatan.",
	},
	"bm3_manifes_timur_terbuka": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Pengobatan ibu buruh miskin berjalan baik dan pasokan obat pelabuhan timur tetap masuk, walau Klinik turut membantu menghemat rempah Desa Rempah.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya menerima salinan manifes kapal Benua Timur dan laporan gudang timbunan Serikat untuk melonggarkan pungutan pasar kecil.",
		&"garnisun_hall": "Papan Garnisun: Pasokan baja timur tetap tiba di pelabuhan Desa Pesisir, namun regu pantai diminta waspada karena monster pesisir sempat gelisah di sekitar jalur kapal.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral mendoakan keselamatan warga Benua Timur yang pelabuhannya dilanda kabut gelap, sesuai kabar terbuka dari Duta Soraya.",
	},
	"bm_nota_widya_diam": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Subsidi gandum Balai Dewan cair tepat waktu sehingga suplai bubur pasien Kota Bawah aman bulan ini, meski beberapa kuli membicarakan satu peti dingin yang lolos tengah malam di gerbang.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya mencairkan gaji tiga puluh penjaga gerbang dan subsidi gandum lewat perpanjangan nota utang lunak, sambil mencatat satu peti bersegel jalur cepat lolos tanpa bongkar.",
		&"garnisun_hall": "Papan Garnisun: Gaji tiga puluh penjaga gerbang dan ransum barak turun penuh tanpa ancaman pengambilalihan Panglima Gandewa, namun Kapten Bratasena melingkari tinta merah atas satu kiriman peti kristal yang lolos.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral mencatat antrean warga di serambi amal mereda setelah subsidi tepung cair, sembari mendoakan agar harga diam atas peti malam itu tidak kelak menagih lebih mahal.",
	},
	"bm_nota_bratasena_buka": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Dibongkarnya peti kristal gelap di gerbang membuat kuli angkut lebih tenang bekerja, tetapi pembekuan pinjaman sementara Serikat membuat anggaran perban kota agak ketat.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya menyusun ulang pos anggaran darurat setelah Serikat Dagang membekukan pinjaman lunak pasca pembongkaran klausul jalur cepat di Gerbang Kota.",
		&"garnisun_hall": "Papan Garnisun: Kapten Bratasena menyegel peti kristal gelap di Gerbang Seribu Lentera berdasarkan salinan klausul jalur cepat; Panglima Gandewa memantau ketatnya kas gaji barak sementara waktu.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral membuka kotak dana cadangan jemaat untuk membantu keluarga penjaga dan dapur umum selama pembekuan pinjaman Serikat masih berlangsung.",
	},
	"bm_buku_publikasi_terbuka": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Publikasi terbuka buku data Kinanti dan Pangeran Cakra sempat membuat beberapa warga cemas menanyakan redupnya lentera, namun kini pasien paham mengapa debu tambang harus dijauhi.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya mengeluarkan edaran penenang Pasar Raya setelah publikasi terbuka data paku segel dan catatan Benua Timur sempat memicu keresahan pedagang eceran.",
		&"garnisun_hall": "Papan Garnisun: Kapten Bratasena menambah regu penertiban di sekitar lapak Pasar Raya selama keresahan awal publikasi data paku segel, sementara Panglima Gandewa meminta laporan pendar timur diperbarui harian.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral menggelar doa tenang di serambi katedral bagi warga yang gelisah membaca catatan paku segel dan kabar Benua Timur, menegaskan bahwa terang kejujuran lebih baik daripada desas-desus.",
	},
	"bm_buku_protokol_terkendali": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Pasar dan klinik berjalan tertib tanpa kepanikan harga obat, namun Kinanti sempat singgah memeriksa catatan pasien Kota Bawah agar gejala redup lentera tetap terpantau.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya mencatat kondisi Pasar Raya tetap stabil di bawah protokol riset terkendali Rektor Seno dan Ratu Wali Nirmala, meski surat tanya dari warga Kota Bawah mulai berdatangan.",
		&"garnisun_hall": "Papan Garnisun: Panglima Gandewa melaporkan situasi gerbang dan pasar tetap tertib tanpa gejolak harga; regu malam hanya diminta menjaga kerahasiaan kurir riset gabungan Akademi dan Benua Timur.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral mencatat ketenangan kota memang terjaga oleh protokol tertutup Istana dan Akademi, tetapi berharap warga Kota Bawah kelak tetap diberi hak mengetahui nasib lentera mereka.",
	},
	"bm_sendaru_reformasi_cakra": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Para ibu dari Kota Bawah dan desa sekitar tidak lagi datang dengan keluhan cemas sejak Pangeran Cakra mencabut surat tarik paksa, namun klinik menyiapkan cadangan perban ekstra bagi regu sukarelawan yang bertugas jauh di perbatasan.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya melampirkan salinan audit terbuka anggaran barak dari Pangeran Cakra dan Ksatria Wira - beban pungutan darurat atas warga menurun, walau surat peringatan kesiapan Benteng Sendaru masih dibahas rapat.",
		&"garnisun_hall": "Papan Garnisun: Panglima Gandewa mencatat penipisan sementara personel jaga Benteng Sendaru selama peralihan menuju wajib militer sukarela; Kapten Bratasena membantu Ksatria Wira menyusun giliran sukarelawan agar jalur luar tetap aman.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral memanjatkan syukur atas dihentikannya tarik paksa pemuda desa, sembari mendoakan keselamatan para sukarelawan yang berdiri menjaga tembok Benteng Sendaru.",
	},
	"bm_sendaru_pasokan_gandewa": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Rombongan Garda Surya membuat jalur menuju kota relatif aman dari perampok, tetapi naiknya tarikan ransum desa membuat sebagian keluarga pekerja kembali meminta tambahan bubur bergizi di klinik.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya menumpuk berkas keberatan cukai desa yang meningkat seiring penguncian anggaran darurat Bendahara Dananjaya untuk pasokan cepat Panglima Gandewa ke Benteng Sendaru.",
		&"garnisun_hall": "Papan Garnisun: Panglima Gandewa melaporkan barak Benteng Sendaru terisi penuh oleh Garda Surya, baja, dan kuda beban; Kapten Bratasena mencatat kesiapan tembok sangat kokoh meski keluhan pungutan dari desa dan Kota Bawah makin nyaring.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral menerima lebih banyak titipan doa bagi petani dan peternak yang menanggung beratnya cukai ransum Benteng Sendaru, meski warga bersyukur pertahanan perbatasan berdiri teguh.",
	},
	"bm_balai_mandiri_koperasi": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Pemburu Balai Tapak Senja yang cepat mendatangi desa terpencil membantu menekan jumlah warga luka akibat serangan satwa, namun klinik ikut menyisihkan kain perban karena kas koperasi Balai sedang hemat.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya mengesahkan pencatatan koperasi iuran lima desa dan kafilah bagi Balai Pemburu Tapak Senja; layanan darurat desa terjaga meski dana perbaikan senjata Balai sangat terbatas.",
		&"garnisun_hall": "Papan Garnisun: Kapten Bratasena menghormati pilihan mandiri Ketua Baskara dan tetap menjaga saluran tukar kabar lapangan, sementara Panglima Gandewa mencatat bahwa regu Balai tidak terikat kewajiban rotasi pos perbatasan.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral menuliskan doa bagi kemandirian Balai Pemburu Tapak Senja dan gotong royong lima desa, berharap keterbatasan baja tidak mengurangi keselamatan para pemburu di lapangan.",
	},
	"bm_balai_piagam_garnisun": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Perlengkapan baja baru dan jadwal barak dari Piagam Garnisun mengurangi luka berat pada pemburu jalur utama, tetapi beberapa petani desa pinggiran datang berobat sendiri setelah bantuan Balai terlambat tiba.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya menyimpan salinan Piagam Garnisun Balai Tapak Senja sambil menindaklanjuti surat keluhan kepala desa yang merasa panggilan monster kampung kini kalah prioritas oleh pos perbatasan.",
		&"garnisun_hall": "Papan Garnisun: Kapten Bratasena dan Panglima Agung Gandewa meresmikan jalur pasokan baja, gaji rutin, serta barak bersama bagi Balai Tapak Senja dengan ketentuan utama mendahulukan pengamanan pos perbatasan.",
		&"cathedral_hall": "Buku Amal Katedral: Pendeta Katedral bersyukur para pemburu akhirnya memperoleh penghidupan dan zirah yang layak melalui Piagam Garnisun, seraya mengingatkan agar warga desa terpencil tidak dilupakan dalam pembagian perlindungan.",
	},
	"bm_kuil_rawat_warga": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Salinan panduan perawatan lentera dari Pendeta Elian membantu perajin Kota Bawah menjaga lampu ruang rawat tetap hangat sepanjang malam tanpa menunggu kurir kota, meski warga diminta mewaspadai serpihan lepas.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya mencatat pembagian panduan perawatan lentera ke perajin lima desa mengurangi keluhan lampu padam dari kampung luar, sambil menanggapi surat kekhawatiran Katedral soal risiko kebocoran serpihan.",
		&"garnisun_hall": "Papan Garnisun: Kapten Bratasena memerintahkan regu patroli jalan raya mengawasi pengumpul luar yang mungkin mengincar serpihan lentera desa setelah panduan perawatan Kuil Penjaga Cahaya dibagikan terbuka.",
		&"cathedral_hall": "Buku Amal Katedral: Uskup Vaelen mencatat keberatan resmi atas penyebaran panduan perawatan lentera ke luar pengawasan Katedral karena cemas serpihan bocor ke pemburu liar, namun tetap mendoakan keselamatan perajin lima desa.",
	},
	"bm_kuil_jaga_katedral": {
		&"clinic_kitchen": "Catatan Klinik Perawat Kenanga: Lentera utama di sekitar Klinik dan lorong atas berpendar amat stabil di bawah perawatan terpusat Katedral dan Akademi, walau beberapa perajin desa luar mengeluh pasokan perbaikan kampungnya terlambat.",
		&"balai_dewan": "Lampiran Balai Dewan: Wakil Dewan Widya mengarsipkan piagam penjagaan terpusat stok serpihan oleh Uskup Vaelen dan Rektor Seno; penerangan Kota Lumina stabil, namun kepala lima desa menuntut kepastian jadwal kuota kiriman.",
		&"garnisun_hall": "Papan Garnisun: Pemusatan stok serpihan di Katedral dan Akademi mempermudah Kapten Bratasena mengamankan gudang lentera dari penjarah gelap, sementara regu kawal dijadwalkan mengantar kuota mingguan ke desa luar.",
		&"cathedral_hall": "Buku Amal Katedral: Uskup Vaelen meresmikan lemari penyimpanan serpihan terpusat bersama Akademi Cahaya demi menjaga kestabilan lentera kota dari pemburu liar, sembari mencatat tanggung jawab berat memenuhi kuota desa luar tepat waktu.",
	},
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
	for raw_k: Variant in keys:
		var ks: String = str(raw_k)
		if ks == FLAG_COUNCIL_DECREE_READ:
			continue
		if ks == FLAG_CLINIC_TONIC_DAY or ks == FLAG_GARRISON_DRILL_DAY or ks == FLAG_LINAHOME_CAKE_DAY:
			if _flag_int(flags_dict[raw_k], 0) != cur_day:
				stale_keys.append(raw_k)
	var removed: int = 0
	for rk: Variant in stale_keys:
		if flags_dict.erase(rk):
			removed += 1
	return removed


## Baris lampiran kas logistik Balai Dewan untuk memantau neraca 14 komoditas pokok kota (bebas U+2013/U+2014).
static func live_commodity_ledger_line(gs: Object) -> String:
	if gs == null:
		return ""
	var econ_v: Variant = gs.get(&"economy_sim")
	if not (econ_v is WorldEconomySim):
		return ""
	var econ: WorldEconomySim = econ_v as WorldEconomySim
	var flags_v: Variant = gs.get(&"flags")
	var flags_dict: Dictionary = flags_v as Dictionary if flags_v is Dictionary else {}
	var wheat_s: String = str(econ.get_supply_tag(&"kpasar", &"wheat_sack", flags_dict).get("short", "Normal"))
	var carrot_l: int = econ.get_supply_level(&"kpasar", &"carrot", flags_dict)
	var cabbage_l: int = econ.get_supply_level(&"kpasar", &"cabbage", flags_dict)
	var veg_s: String = "Surplus" if mini(carrot_l, cabbage_l) >= 1 else ("Normal" if mini(carrot_l, cabbage_l) == 0 else ("Defisit" if mini(carrot_l, cabbage_l) == -1 else "Mendesak"))
	var salt_s: String = str(econ.get_supply_tag(&"kpasar", &"sea_salt", flags_dict).get("short", "Normal"))
	var herb_s: String = str(econ.get_supply_tag(&"kpasar", &"herb", flags_dict).get("short", "Normal"))
	var nails_s: String = str(econ.get_supply_tag(&"kpasar", &"nails", flags_dict).get("short", "Normal"))
	var sand_s: String = str(econ.get_supply_tag(&"desa_pesisir", &"fine_sand", flags_dict).get("short", "Normal"))
	var raw_line: String = "Rekap Neraca %d Komoditas Balai Dewan: Gandum (%s), Wortel & Kubis (%s), Garam Laut (%s), Herba (%s), Paku Besi (%s), Pasir Halus Kuarsa (%s)." % [
		WorldEconomySim.TRADE_COMMODITIES.size(),
		wheat_s,
		veg_s,
		salt_s,
		herb_s,
		nails_s,
		sand_s,
	]
	return _clean_dashes(raw_line)


static func _normalize_civic_kind(building_kind: StringName) -> StringName:
	match building_kind:
		&"clinic", &"clinic_kitchen":
			return &"clinic_kitchen"
		&"council", &"balai_dewan":
			return &"balai_dewan"
		&"garrison", &"garnisun_hall":
			return &"garnisun_hall"
		&"cathedral", &"cathedral_hall":
			return &"cathedral_hall"
		_:
			return building_kind


static func branch_civic_note(building_kind: StringName, gs: GameStateStore) -> String:
	if gs == null:
		return ""
	var kind: StringName = _normalize_civic_kind(building_kind)
	var active: Array[String] = []
	for flag_key: String in BRANCH_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var by_kind: Dictionary = BRANCH_CIVIC_NOTES.get(flag_key, {}) as Dictionary
		var note: String = str(by_kind.get(kind, ""))
		if not note.is_empty():
			active.append(note)
	if active.is_empty():
		return ""
	return active[posmod(maxi(1, gs.world_day) - 1, active.size())]


static func can_claim_clinic_tonic(gs: GameStateStore) -> bool:
	return gs != null and int(gs.flags.get(FLAG_CLINIC_TONIC_DAY, 0)) != gs.world_day


static func inspect_clinic_cabinet(gs: GameStateStore, weather_mode: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var weather_note: String = "Musim hujan meningkatkan keluhan masuk angin dan sesak napas warga Kota Bawah; Perawat Kenanga merebus jahe, daun mint, dan sisa sari rempah kiriman Nimas sejak subuh." if weather_mode == &"rain" else "Udara cerah hari ini membuat rak herba Klinik tetap kering, meski botol lumut lumen dari Desa Rempah makin sulit didapat."
	var ledger_note: String = CLINIC_LEDGER_NOTES[posmod(maxi(1, gs.world_day) - 1, CLINIC_LEDGER_NOTES.size())]
	var branch_note: String = branch_civic_note(&"clinic_kitchen", gs)
	var claimed_today: bool = can_claim_clinic_tonic(gs)
	if claimed_today:
		gs.flags[FLAG_CLINIC_TONIC_DAY] = gs.world_day
		gs.clear_all_statuses()
		gs.heal_player(CLINIC_HEAL_HP)
		gs.restore_mp(CLINIC_RESTORE_MP)
		gs.grant_rewards(CLINIC_EXP, 0)
	var pages: PackedStringArray = PackedStringArray([
		"Catatan Kesehatan Klinik Kota Lumina - Hari %d (%s): %s" % [gs.world_day, gs.day_name(), weather_note],
		("Perawat Kenanga menyodorkan gelas tonik herbal hangat (status bersih, +%d HP, +%d MP, +%d EXP)!" % [CLINIC_HEAL_HP, CLINIC_RESTORE_MP, CLINIC_EXP]) if claimed_today else "Persediaan tonik harianmu sudah diminum. Kembalilah esok bila badanmu terasa letih.",
		ledger_note,
	])
	if not branch_note.is_empty():
		pages.append(branch_note)
	return {
		"ok": true,
		"claimed_reward": claimed_today,
		"pages": pages,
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
	var market_txt: String = "Hari Pasar berlangsung meriah! Wakil Dewan Widya meringankan retribusi lapak kecil, meski antrean keluhan harga tepung dan tagihan kas Istana masih menumpuk di meja juru tulis." if gs.is_market_day() else "Hari kerja rutin Balai Dewan - Wakil Dewan Widya membagi kas kota yang ketat antara gaji tiga puluh penjaga gerbang, perawatan lentera, dan subsidi tepung."
	var safety_txt: String = ""
	if bosses == 0:
		safety_txt = "Jalur luar kota berstatus waspada akibat bandit penjarah dan monster gelisah; pelancong diimbau bergerak berkelompok dan membawa penawar."
	elif bosses < 3:
		safety_txt = "%d jalur berbahaya telah diredakan bersama penjaga dan pemburu Balai Tapak sehingga kafilah pangan dari desa barat mulai kembali masuk." % bosses
	else:
		safety_txt = "%d gangguan besar Benua Lumina telah diredakan lewat kerja sama warga, penjaga gerbang, pemburu, dan %s. Arus logistik perlahan stabil." % [bosses, gs.player_name]
	var ledger_note: String = COUNCIL_LEDGER_NOTES[posmod(maxi(1, gs.world_day) - 1, COUNCIL_LEDGER_NOTES.size())]
	var branch_note: String = branch_civic_note(&"balai_dewan", gs)

	var first_time: bool = not bool(gs.flags.get(FLAG_COUNCIL_DECREE_READ, false))
	if first_time:
		gs.flags[FLAG_COUNCIL_DECREE_READ] = true
		gs.grant_rewards(COUNCIL_FIRST_EXP, 0)
	var pages: PackedStringArray = PackedStringArray([
		"Maklumat Balai Dewan Kota Lumina - Hari %d (%s): %s" % [gs.world_day, gs.day_name(), market_txt],
		"Laporan Keamanan & Wilayah (%d dari 21 wilayah tercatat): %s%s" % [
			gs.visited_maps.size(),
			safety_txt,
			(" (+%d EXP)" % COUNCIL_FIRST_EXP) if first_time else "",
		],
		ledger_note,
	])
	if not branch_note.is_empty():
		pages.append(branch_note)
	var commodity_line: String = live_commodity_ledger_line(gs)
	if not commodity_line.is_empty():
		pages.append(commodity_line)
	return {
		"ok": true,
		"first_read": first_time,
		"bosses_secured": bosses,
		"pages": pages,
	}


static func can_claim_garrison_drill(gs: GameStateStore) -> bool:
	return gs != null and int(gs.flags.get(FLAG_GARRISON_DRILL_DAY, 0)) != gs.world_day


static func inspect_garrison_board(gs: GameStateStore, hour: float, weather_mode: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var h: float = fposmod(hour, 24.0)
	var shift_txt: String = ""
	if h >= 18.0 or h < 6.0:
		shift_txt = "Regu malam Sersan Bima berjaga ganda di Gerbang Seribu Lentera hingga fajar sambil mencatat setiap gerobak tertutup yang lewat."
	elif weather_mode == &"rain":
		shift_txt = "Patroli gerimis Kapten Bratasena menyisir jalan batu utama, pintu tambang barat, dan jalan tikus timur tempat kafilah gelap sering melintas."
	else:
		shift_txt = "Patroli siang Kapten Bratasena & Sersan Bima memantau gerbang selatan, alun-alun pasar, serta antrean jatah pangan Kota Bawah."
	var ration_note: String = GARRISON_RATION_NOTES[posmod(maxi(1, gs.world_day) - 1, GARRISON_RATION_NOTES.size())]
	var branch_note: String = branch_civic_note(&"garnisun_hall", gs)
	var claimed_today: bool = can_claim_garrison_drill(gs)
	if claimed_today:
		gs.flags[FLAG_GARRISON_DRILL_DAY] = gs.world_day
		gs.stamina = gs.max_stamina
		gs.heal_player(GARRISON_HEAL_HP)
		gs.grant_rewards(GARRISON_EXP, 0)
	var pages: PackedStringArray = PackedStringArray([
		"Papan Jadwal & Latihan Garnisun - Hari %d (%s): %s" % [gs.world_day, gs.day_name(), shift_txt],
		("Kamu mengikuti peregangan disiplin prajurit bersama regu jaga (Stamina penuh, +%d HP, +%d EXP)!" % [GARRISON_HEAL_HP, GARRISON_EXP]) if claimed_today else "Peregangan latihan hari ini sudah selesai. Jaga kuda-kuda dan jangan lengah saat menghadapi kelompok musuh.",
		ration_note,
	])
	if not branch_note.is_empty():
		pages.append(branch_note)
	return {
		"ok": true,
		"claimed_reward": claimed_today,
		"pages": pages,
	}


static func can_claim_linahome_cake(gs: GameStateStore) -> bool:
	return gs != null and int(gs.flags.get(FLAG_LINAHOME_CAKE_DAY, 0)) != gs.world_day


static func read_lina_notes(gs: GameStateStore) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var note_txt: String = ""
	if gs.story_stage <= 0:
		note_txt = "Catatan Lina: \"Resep kue madu Ibu selalu bikin semangat sebelum membantu warga mencari kayu dan beri di tepi Hutan Lumina!\""
	elif gs.story_stage <= 2:
		note_txt = "Catatan Lina: \"Kabar dari kios Bu Sari bilang harga garam kota naik lagi, sementara Galih dan Tetua Bram terus berdebat. Aku menandai bumbu hangat untuk bekal perjalanan ke Kota Lumina.\""
	else:
		note_txt = "Catatan Lina: \"Walau kabar dari kota dan lima desa terdengar makin rumit, meja makan hangat di Desa Lumina akan selalu jadi tempat pulang bersama warga.\""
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


static func cathedral_almsgiving_note(gs: GameStateStore) -> String:
	var day_num: int = gs.world_day if gs != null else 1
	var base_note: String = CATHEDRAL_LEDGER_NOTES[posmod(maxi(1, day_num) - 1, CATHEDRAL_LEDGER_NOTES.size())]
	var branch_note: String = branch_civic_note(&"cathedral_hall", gs)
	if branch_note.is_empty():
		return base_note
	return "%s %s" % [base_note, branch_note]

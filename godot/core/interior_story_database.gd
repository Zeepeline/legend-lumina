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
		{"guest": "Galih (Juru Catat Desa)", "note": "Menghitung ulang daftar garam untuk kios Bu Sari sambil minum teh Bu Rina. Kalau gerobak Serikat dari Pasar Raya telat lagi pekan ini, harga tepung di desa pasti ikut naik."},
		{"guest": "Bu Prapti (Lumbung Barat)", "note": "Singgah sepulang bertukar bibit dengan Pak Darto. Harga beli gandum di Kota Lumina ditekan makin sempit, tapi porsi sup jamur Bu Rina masih jujur seperti dulu."},
		{"guest": "Nimas (Desa Rempah)", "note": "Mengantar botol salep untuk kios Bu Sari. Sepanjang pinggir Hutan Lumina, lumut lumen terasa lebih pucat dan dingin dari musim lalu - semoga cuma karena mendung panjang."},
		{"guest": "Juragan Mahesa (Desa Ternak)", "note": "Mengistirahatkan dua kuda beban sebelum memutar ke jalur timur. Aneh, kuda-kuda belakangan gelisah tiap gerobak berpeti kristal melintas dekat batas hutan."},
		{"guest": "Pemburu Raka", "note": "Titip pesan di meja depan: jejak sepatu bot berat dan arang obor terlihat lagi di selatan desa. Jangan melintas sendirian lewat senja tanpa penawar dan lentera."},
		{"guest": "Cakra (Juru Ukur Jalan)", "note": "Mencatat jarak Desa Lumina ke Padang Angin dan memeriksa patok jalan. Sup di sini jauh lebih hangat daripada jamuan kaku - catatan: harga gandum desa lebih masuk akal dari kota."},
		{"guest": "Bu Sari (Kios Desa)", "note": "Duduk melepas penat seusai tutup warung. Rak obat mulai terisi lagi berkat kiriman Nimas, walau gerobak kain dan garam dari kota masih tersendat hujan."},
		{"guest": "Pak Darto (Petani Desa)", "note": "Selesai membetulkan pagar ladang timur yang rusak semalam. Kopi pagi Bu Rina selalu bikin tenaga balik sebelum turun ke pematang."},
		{"guest": "Pengintai Lintang (Balai Pemburu)", "note": "Singgah bertukar catatan jejak dengan Raka. Kawanan serigala hutan bergeser ke selatan bukan mencari mangsa, melainkan menjauhi getaran dari arah Gua Batu."},
		{"guest": "Nahkoda Pandu (Desa Pesisir)", "note": "Naik ke darat menukar dua tong garam awet dengan gandum desa. Angin barat membawa cuaca tenang dua hari ke depan, tapi air sungai hulu perlu segera jernih lagi."},
	],
	&"kinn": [
		{"guest": "Kinanti (Peneliti Akademi)", "note": "Mengeringkan buku catatan lapangan habis mengukur lentera sektor timur. Tiga malam berturut-turut pendarnya turun tepat seusai gerobak peti tertutup melewati Gerbang Kota."},
		{"guest": "Dirga 'Bilah Abu' (Balai Pemburu)", "note": "Sup rempah Bu Laras paling pas menghangatkan bahu sepulang dari Jalan Raya Lama. Jangan ambil kontrak papan tanpa cap resmi - tanyakan dulu ke Tantri."},
		{"guest": "Yuda (Pemburu Kota Bawah)", "note": "Mampir menanyakan jadwal kafilah ke selatan. Upah kontrak biasa tipis sekali buat tebus obat ibu, tapi setidaknya semangkuk kaldu di sini ramah di kantong."},
		{"guest": "Cakra (Juru Ukur Jalan)", "note": "Lantai atas ramai pedagang meributkan harga gandum dan cukai gerbang. Aku duduk di sudut sambil memetakan ulang jalur pangan dari Desa Pertanian hingga Kota Bawah."},
		{"guest": "Wakil Dewan Widya", "note": "Singgah larut malam minum teh jahe hangat di pojok ruangan. Di Balai Dewan semua angka terdengar rapi; baru di meja Bu Laras aku mendengar harga beras yang sebenarnya."},
		{"guest": "Juragan Mahesa (Desa Ternak)", "note": "Menginap semalam sebelum mengantar kuda angkut ke Jalan Raya Lama. Hujan sore membuat jalan batu licin, dan lentera gerbang terasa makin redup dibanding tahun lalu."},
		{"guest": "Nahkoda Pandu (Desa Pesisir)", "note": "Menunggu balasan Balai Dewan soal racun hulu dari Rawa Senja. Sementara itu, pelaut jalur timur terus menawar mahal setiap serpihan kristal yang muncul di pelabuhan."},
		{"guest": "Saudagar Prawira (Serikat Dagang)", "note": "Menjamu dua mandor angkut dari timur di meja tengah. Hujan menahan gerobak gandum dua hari di jalan, tapi gudang pasar tetap dibuka bagi pedagang kecil."},
		{"guest": "Perakit Lingga (Balai Pemburu)", "note": "Mencari kabar kiriman bijih besi dari Kota Bawah. Kalau baja dari perbendaharaan terus ditahan, pandai besi gerbang harus memutar otak supaya bilah pemburu tak patah."},
		{"guest": "Duta Soraya (Utusan Timur)", "note": "Malam di Kota Lumina masih terang oleh ratusan lentera dan aroma sup hangat. Di pelabuhan negeriku, warga sudah lama lupa rasanya pulang tanpa kabut pekat."},
	],
}

const BRANCH_GUESTBOOK_FLAG_ORDER: Array[String] = [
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

const BRANCH_GUESTBOOK_ENTRIES: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		&"inn": {"guest": "Bu Prapti (Desa Pertanian)", "note": "Singgah minum sup Bu Rina sepulang mendampingi pemeriksa pajak dari Ibu Kota. Timbangan lumbung akhirnya dicatat jujur, walau antrean surat di gerbang kota jadi jauh lebih ketat."},
		&"kinn": {"guest": "Pangeran Cakra (Juru Ukur Jalan)", "note": "Menyalin hasil peninjauan pajak Desa Pertanian di meja sudut Bu Laras. Buku gudang Pasar Raya kini tidak mudah diputar balik, tetapi aku masih mencari cara agar Kota Bawah tak kehabisan gandum."},
	},
	"bm1_kuota_kompromi_aktif": {
		&"inn": {"guest": "Bu Prapti (Desa Pertanian)", "note": "Membawa tepung gilingan dari kincir angin Padang Angin. Kuota kompromi Dewan dan Serikat membuat kereta gandum lancar lagi, meski petani masih harus pintar-pintar menghemat benih."},
		&"kinn": {"guest": "Wakil Dewan Widya (Balai Dewan)", "note": "Teh jahe Bu Laras terasa jauh lebih tenang malam ini. Kuota kompromi menahan gejolak harga tepung di Pasar Raya tanpa perlu membekukan gaji penjaga gerbang."},
	},
	"bm1_jalur_pangan_terbuka": {
		&"inn": {"guest": "Bu Prapti (Desa Pertanian)", "note": "Titip kabar untuk Bu Rina: tiga gerobak gandum barat sudah sampai selamat ke Dapur Umum di Kota Bawah. Razia cukai memang makin cerewet, tapi setidaknya tak ada anak yang tidur lapar."},
		&"kinn": {"guest": "Kang Jati (Kota Bawah)", "note": "Jarang-jarang aku makan sampai ke Pasar Raya, tapi malam ini ku traktir sup rempah Bu Laras buat dua mandor yang membantu membuka jalur pangan langsung ke Kota Bawah."},
	},
	"bm2_kontrak_galih_aktif": {
		&"inn": {"guest": "Galih (Juru Catat Desa)", "note": "Kontrak terbatas untuk kios Bu Sari dan kandang Juragan Mahesa resmi berjalan! Garam dan paku desa aman lagi, walau aku berjanji ke Pak Joko di Padang Angin bakal mengawasi pengumpul luar."},
		&"kinn": {"guest": "Juragan Mahesa (Desa Ternak)", "note": "Kuda beban dari kandang timur sudah tenang kembali dan rute dagang berjalan normal. Aku pesan dua mangkuk sup hangat sebelum pulang ke Padang Angin dan Desa Ternak."},
	},
	"bm2_jalur_tikus_disegel": {
		&"inn": {"guest": "Galih (Juru Catat Desa)", "note": "Sempat kena denda makelar kota gara-gara klausul kontrak yang kubuka, tapi aku lega hutan selatan tidak lagi dilewati gerobak gelap. Terima kasih atas sup hangatnya, Bu Rina."},
		&"kinn": {"guest": "Juragan Mahesa (Desa Ternak)", "note": "Jalan tikus timur kini dipalang ketat oleh Kapten Bratasena dan kandangku sedang diperiksa buku angkutannya. Berat di awal, tapi jauh lebih tenang ketimbang menarik peti kristal gelap."},
	},
	"bm2_peti_bertanda_dilacak": {
		&"inn": {"guest": "Kinanti (Peneliti Akademi)", "note": "Singgah sebentar di Desa Lumina sambil membawa salinan catatan peti bertanda. Jejaknya mengarah langsung ke meja perbendaharaan Ibu Kota - data ini tak bisa lagi disembunyikan."},
		&"kinn": {"guest": "Pangeran Cakra (Juru Ukur Jalan)", "note": "Duduk lama bersama Kinanti di lantai atas Bu Laras mencocokkan cap peti bertanda dengan kuota bayangan Ibu Kota. Serikat di Pasar Raya tampak jauh lebih berhati-hati sejak semalam."},
	},
	"bm3_ekologi_pulih_keras": {
		&"inn": {"guest": "Nimas (Desa Rempah)", "note": "Lumut lumen di lereng utara mulai berpendar biru-teal lagi setelah pemanenan liar dan sekoci kristal dihentikan! Botol kaca memang agak susah didapat, tapi tanah kita bernapas kembali."},
		&"kinn": {"guest": "Kinanti (Peneliti Akademi)", "note": "Perawat Kenanga dan tim herbologi Akademi harus menghemat botol kaca bulan ini, namun angka pendar lentera timur dan air teluk Desa Pesisir membaik nyata sejak penyitaan dilakukan."},
	},
	"bm3_manifes_timur_terbuka": {
		&"inn": {"guest": "Nahkoda Pandu (Desa Pesisir)", "note": "Naik ke desa membawa garam segar dan kabar baik: kayu perbaikan perahu sudah tiba di dermaga Desa Pesisir, sementara salinan manifes kapal timur telah kuserahkan ke Akademi."},
		&"kinn": {"guest": "Duta Soraya (Utusan Timur)", "note": "Berbagi meja teh hangat di penginapan Bu Laras bersama Kinanti untuk menukar catatan gejala kristal lintas lautan. Gelap di Benua Timur belum usai, tetapi kini kita tak lagi menebak dalam diam."},
	},
	"bm_nota_widya_diam": {
		&"inn": {"guest": "Galih (Juru Catat Desa)", "note": "Kabar dari kusir kota bilang gaji penjaga gerbang dan subsidi gandum aman bulan ini berkat nota Balai Dewan. Hanya saja beberapa pengawal bisik-bisik ada satu peti kristal yang lewat tanpa diperiksa."},
		&"kinn": {"guest": "Wakil Dewan Widya (Balai Dewan)", "note": "Singgah minum teh jahe larut malam seusai menandatangani pencairan gaji tiga puluh penjaga dan subsidi tepung. Kota tetap tenang malam ini, tapi satu peti yang lolos lewat klausul itu terus mengganjal di kepala."},
	},
	"bm_nota_bratasena_buka": {
		&"inn": {"guest": "Pemburu Raka", "note": "Kusir dari Gerbang Kota bercerita Kapten Bratasena baru saja membongkar peti kristal gelap lewat salinan klausul jalur cepat. Serikat memang sedang membekukan pinjaman darurat kota, tapi jalur malam jauh lebih bersih."},
		&"kinn": {"guest": "Kapten Bratasena (Garnisun Kota)", "note": "Mampir sebentar menyeduh kaldu hangat seusai menyegel peti gelap di Gerbang Seribu Lentera. Serikat membekukan pinjaman sementara Balai Dewan, jadi regu kami ikut berhemat sambil menjaga celah itu tetap tertutup."},
	},
	"bm_buku_publikasi_terbuka": {
		&"inn": {"guest": "Nimas (Desa Rempah)", "note": "Salinan buku data Kinanti dan Pangeran Cakra sampai juga ke desa! Pasar kota memang sempat riuh sehari dua hari, tetapi setidaknya warga lima desa kini paham mengapa pendar lumut dan lentera melemah."},
		&"kinn": {"guest": "Pangeran Cakra (Juru Ukur Jalan)", "note": "Meja-meja di lantai bawah ramai membahas publikasi terbuka data paku segel dan catatan Duta Soraya. Kegelisahan awal di pasar mulai mereda begitu warga melihat angka nyata ketimbang gosip lorong."},
	},
	"bm_buku_protokol_terkendali": {
		&"inn": {"guest": "Cakra (Juru Ukur Jalan)", "note": "Mampir menghangatkan badan di kedai Bu Rina seusai pertemuan Istana. Riset gabungan Akademi dan Benua Timur berjalan tertib tanpa membuat pasar panik, meski Kinanti memilih tetap memantau sendiri dari Kota Bawah."},
		&"kinn": {"guest": "Kinanti (Peneliti Akademi)", "note": "Lantai atas tetap tenang dan harga sup Bu Laras tidak bergejolak di bawah protokol terkendali Rektor Seno dan Ratu Wali Nirmala. Aku menghormati ketertiban itu, tetapi buku catatanku di Kota Bawah tidak akan ditutup."},
	},
	"bm_sendaru_reformasi_cakra": {
		&"inn": {"guest": "Juragan Mahesa (Desa Ternak)", "note": "Singgah minum sup Bu Rina dengan dada jauh lebih lega. Reformasi wajib militer sukarela Pangeran Cakra menghentikan penarikan paksa anak-anak muda dan kuda kandang kami, meski kusir utara harus tetap hati-hati selagi barak Sendaru menyusun regu pengganti."},
		&"kinn": {"guest": "Ksatria Wira (Pengawal Istana)", "note": "Sempat mencicipi kaldu rempah Bu Laras di sela menyusun jadwal giliran sukarelawan bersama catatan audit anggaran Pangeran Cakra. Pos Benteng Sendaru memang agak tipis bulan ini, tetapi tidak ada lagi keluarga desa yang kehilangan anaknya secara paksa."},
	},
	"bm_sendaru_pasokan_gandewa": {
		&"inn": {"guest": "Bu Prapti (Desa Pertanian)", "note": "Sup jamur Bu Rina masih hangat, tapi pundak petani barat terasa berat sejak perintah pasokan cepat Panglima Gandewa dan Bendahara Dananjaya turun. Benteng Sendaru memang berdiri kokoh oleh Garda Surya, namun jatah ransum dan cukai desa tak boleh dibiarkan mencekik selamanya."},
		&"kinn": {"guest": "Kapten Bratasena (Garnisun Kota)", "note": "Mampir sebentar menenangkan leher seusai melepas iring-iringan ransum, baja, dan Garda Surya menuju Benteng Sendaru. Pertahanan perbatasan kini rapat tanpa celah, hanya saja aku ikut prihatin mendengar keluhan pungutan dari desa dan Kota Bawah."},
	},
	"bm_balai_mandiri_koperasi": {
		&"inn": {"guest": "Pemburu Raka", "note": "Singgah di kedai Bu Rina sepulang dari Balai Tapak Senja. Sumpah koperasi sudah dipaku di papan kontrak, jadi desa yang menyumbang boleh memanggil kami lebih dulu. Dana perbaikan senjata memang tipis, tetapi kami berangkat tanpa menunggu izin siapa pun."},
		&"kinn": {"guest": "Pemburu Dirga (Balai Pemburu)", "note": "Duduk lama di lantai atas Bu Laras menyalin jadwal giliran jaga desa untuk bulan ini. Iuran koperasi kecil tetapi tidak putus, dan Ketua Baskara sudah berjanji tak ada panggilan desa yang ditinggal."},
	},
	"bm_balai_piagam_garnisun": {
		&"inn": {"guest": "Pemburu Yuda (Kota Bawah)", "note": "Akhirnya upahku dibayar tepat waktu sejak piagam Garnisun dicap Balai. Rasanya aneh menaati pasal pos perbatasan, tapi sup Bu Rina terasa lebih tenang bila kantong tidak kosong di akhir bulan."},
		&"kinn": {"guest": "Juru Kontrak Tantri (Balai Pemburu)", "note": "Menyeduh teh jahe Bu Laras sambil menghitung kiriman baja pertama dari Garnisun. Gudang Lingga penuh lagi, hanya saja tiap panggilan desa kini harus kucocokkan dulu dengan jadwal pos perbatasan sebelum pemburu berangkat."},
	},
	"bm_kuil_rawat_warga": {
		&"inn": {"guest": "Pendeta Elian (Kuil Danau Cermin)", "note": "Singgah minum teh hangat Bu Rina sepulang mengantar salinan panduan perawatan lentera ke bengkel Pak Besi. Lima desa kini bisa merawat pelitanya sendiri tanpa antre kuota kota, walau aku tetap berdoa agar serpihan cadangan tak jatuh ke penjarah liar."},
		&"kinn": {"guest": "Kinanti (Peneliti Akademi)", "note": "Menyalin daftar perajin desa yang menerima panduan perawatan lentera Pendeta Elian di meja pojok Bu Laras. Warga Kota Bawah dan lima desa lega bisa merawat pelita sendiri, meski Katedral dan Rektor Seno masih mencemaskan kebocoran serpihan ke pemburu liar."},
	},
	"bm_kuil_jaga_katedral": {
		&"inn": {"guest": "Pak Besi (Pandai Besi Desa)", "note": "Menyeruput kopi Bu Rina sambil menunggu kurir serpihan resmi dari Katedral dan Akademi. Kabarnya lentera Kota Lumina menyala stabil dan penjarah menjauh, tapi desa luar seperti kita kini harus sabar menunggu jadwal jatah kota."},
		&"kinn": {"guest": "Uskup Vaelen (Katedral Cahaya)", "note": "Mampir singkat sepulang memeriksa ruang simpan serpihan bersama Rektor Seno. Lentera jalan di seluruh distrik kota kini berpendar stabil dan bebas pencurian; tinggal kami kejar keterlambatan kuota perbaikan untuk lima desa luar."},
	},
}

const SANCTUARY_PRAYERS: Array[String] = [
	"Nyala lilin kecil menari tenang di depan altar, membawa doa agar tanah dan warga di seluruh Benua Lumina tetap tenteram.",
	"Cahaya lembut lilin doa memantul di batu kuno kuil, meredakan lelah perjalanan tanpa janji kosong.",
	"Semoga para petani, nelayan, penjaga gerbang, dan pemburu selalu pulang dengan selamat di tengah hujan maupun gelap.",
	"Api doa menyala hangat mengenang para Penjaga Cahaya terdahulu yang merawat benua dalam sunyi, termasuk jejak Selene 16 tahun silam.",
	"Di hadapan altar tua ini, tidak ada nama yang ditinggikan seorang diri - keselamatan benua selalu dipikul bersama.",
]


const PREFIX_SOUP_DAY: String = "inn_soup_day_"
const PREFIX_CANDLE_DAY: String = "sanctuary_candle_day_"


static func soup_flag(room_id: StringName) -> String:
	return "%s%s" % [PREFIX_SOUP_DAY, String(room_id)]


static func candle_flag(room_id: StringName) -> String:
	return "%s%s" % [PREFIX_CANDLE_DAY, String(room_id)]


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
		if ks == FLAG_CANDLES_TOTAL or ks == FLAG_ELDER_MAP_READ:
			continue
		if ks.begins_with(PREFIX_SOUP_DAY) or ks.begins_with(PREFIX_CANDLE_DAY):
			if _flag_int(flags_dict[raw_k], 0) != cur_day:
				stale_keys.append(raw_k)
	var removed: int = 0
	for rk: Variant in stale_keys:
		if flags_dict.erase(rk):
			removed += 1
	return removed


static func branch_guestbook_entries(room_id: StringName, gs: GameStateStore) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if gs == null:
		return out
	var key_room: StringName = &"kinn" if room_id == &"kinn" else &"inn"
	for flag_key: String in BRANCH_GUESTBOOK_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var by_room: Dictionary = BRANCH_GUESTBOOK_ENTRIES.get(flag_key, {}) as Dictionary
		if by_room.has(key_room):
			var raw: Dictionary = by_room[key_room] as Dictionary
			out.append({
				"flag": flag_key,
				"guest": str(raw.get("guest", "")),
				"note": str(raw.get("note", "")),
			})
	return out


static func guestbook_pages(room_id: StringName, gs: GameStateStore, weather_mode: StringName, read_idx: int) -> PackedStringArray:
	var pool: Array = GUESTBOOK_ENTRIES.get(room_id, GUESTBOOK_ENTRIES[&"inn"]) as Array
	var day_num: int = gs.world_day if gs != null else 1
	var day_lbl: String = gs.day_name() if gs != null else "Hari Cahaya"
	var base: int = (maxi(1, day_num) - 1 + absi(read_idx)) % pool.size()
	var e1: Dictionary = pool[base] as Dictionary
	var e2: Dictionary = pool[(base + 2) % pool.size()] as Dictionary
	var title: String = "Buku Tamu Penginapan Daun Emas" if room_id == &"inn" else "Buku Tamu Penginapan Seribu Lentera"
	var pages: PackedStringArray = PackedStringArray()
	pages.append("%s - Hari %d (%s): %s menulis: \"%s\"" % [
		title, day_num, day_lbl, str(e1["guest"]), str(e1["note"]),
	])
	pages.append("Halaman Berikutnya - %s menulis: \"%s\"" % [
		str(e2["guest"]), str(e2["note"]),
	])
	var branch_entries: Array[Dictionary] = branch_guestbook_entries(room_id, gs)
	if not branch_entries.is_empty():
		var be: Dictionary = branch_entries[(maxi(1, day_num) - 1 + absi(read_idx)) % branch_entries.size()]
		pages.append("Catatan Terbaru - %s menulis: \"%s\"" % [
			str(be["guest"]), str(be["note"]),
		])
	if weather_mode == &"rain":
		var rain_note: String = "Catatan Meja Depan Bu Rina: Hujan deras di luar - handuk kering, perapian, dan kuah sup panas siap menghangatkan setiap tamu." if room_id == &"inn" else "Catatan Meja Depan Bu Laras: Hujan mengguyur kota - lantai atas penuh kusir dan pelancong yang menunggu jalan batu kering."
		pages.append(rain_note)
	elif gs != null and gs.is_market_day():
		var mkt_note: String = "Catatan Meja Depan: Hari Pasar tiba! Gerobak desa dan kurir kota bergantian singgah menanyakan harga gandum dan garam." if room_id == &"inn" else "Catatan Meja Depan: Hari Pasar di Kota Lumina! Pedagang dari lima desa, peneliti Akademi, dan pemburu memenuhi ruang makan."
		pages.append(mkt_note)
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
	pages.append("Prasasti Kronik Cahaya - Hari %d (%s): %s bersama warga dan para penjaga telah menjejak %d dari 21 wilayah serta meredakan %d gangguan besar di Benua Lumina." % [
		day_num, day_lbl, pname, visited_cnt, bosses,
	])
	pages.append("Catatan Altar & Perayaan: %d kali Lilin Doa dinyalakan di ruang hening, serta %d Lentera Langit telah dilepas pada Hari Pasar." % [
		candles, lanterns,
	])
	pages.append("Ukiran Pinggir Prasasti: Sejak runtuhnya Kerajaan Aurel seribu tahun lalu, kristal di perut bumi berfungsi sebagai paku segel penahan bahaya bawah akar. Bukan takdir satu orang yang menjaganya, melainkan kepedulian lima desa, lima distrik Kota Lumina, dan semua yang masih mengingat sumpah lama.")
	return pages


static func elder_map_pages(gs: GameStateStore) -> PackedStringArray:
	var forest_safe: bool = gs != null and (bool(gs.flags.get("boss_slaver_captain", false)) or bool(gs.flags.get("boss_goblin_king", false)) or bool(gs.flags.get("boss_gking", false)))
	var cave_safe: bool = gs != null and bool(gs.flags.get("boss_golemk", false))
	var swamp_safe: bool = gs != null and bool(gs.flags.get("boss_witch", false))
	var snow_safe: bool = gs != null and bool(gs.flags.get("boss_kryos", false))
	var stage: int = gs.story_stage if gs != null else 0
	var pages: PackedStringArray = PackedStringArray()
	pages.append("Peta Ekspedisi Tetua Bram - Status Keamanan Benua: Hutan Dalam (%s), Gua Batu (%s), Rawa Senja (%s), Puncak Beku (%s)." % [
		"Tenang" if forest_safe else "Waspada",
		"Tenang" if cave_safe else "Waspada",
		"Tenang" if swamp_safe else "Waspada",
		"Tenang" if snow_safe else "Waspada",
	])
	var next_tip: String = "Catatan Tetua Bram: Jalur selatan dan utara mulai terbaca. Lanjutkan penyelidikan ke Arsip Akademi Cahaya di Kota Lumina bersama Rektor Seno dan cek kabar lima desa benua."
	if not forest_safe:
		next_tip = "Catatan Tetua Bram: Ikuti jalur timur dari Desa Lumina ke Hutan Lumina hingga Hutan Dalam. Bicaralah dengan Pemburu Raka bila melacak gerobak bandit penjarah - jangan bergerak sendirian."
	elif not cave_safe:
		next_tip = "Catatan Tetua Bram: Setelah jejak kontrak kristal terungkap, periksa Padang Angin dan tambang tua Gua Batu di utara Sungai Senja. Bawa senjata tertempa dan penawar."
	elif not swamp_safe:
		next_tip = "Catatan Tetua Bram: Air Sungai Senja yang menghitam bersumber dari Rawa Senja. Bawa penawar racun dan temui Pertapa Sura sebelum menghadapi kabut Morgath."
	elif not snow_safe:
		next_tip = "Catatan Tetua Bram: Getaran bawah tanah terdengar sampai Puncak Beku di utara. Temui Penjaga Nila, siapkan zirah hangat, dan periksa Relief Obor kuno di sana."
	elif stage < 17:
		next_tip = "Catatan Tetua Bram: Singgahlah ke Kuil Penjaga Cahaya di Danau Cermin bersama Pendeta Elian, lalu susuri Jalan Raya Lama ke Kota Lumina untuk membuka gulungan lama di Arsip Akademi."
	pages.append(next_tip)
	var geo_note: String = "Tanda Tinta 21 Wilayah: Lima desa penopang (Desa Lumina, Desa Pertanian, Desa Rempah, Desa Ternak, Desa Pesisir) terhubung ke lima distrik Kota Lumina dan Ibu Kota Kerajaan di utara. Enam penanda kuno ditandai melingkar: Reruntuhan Aurel, Menara Pengawas, Lingkar Batu Rimba, Benteng Sendaru, Mercusuar Tua Tanjung Timur, dan Pohon Raksasa Peralihan."
	if stage >= 15:
		geo_note += " (Catatan tipis di sudut peta: garis tinta merah dari jalur tambang tua mengarah ke pelabuhan timur - jejak terakhir Selene 16 tahun silam.)"
	pages.append(geo_note)
	return pages

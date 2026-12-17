class_name InnEveningGathering
extends Node2D
## Suasana Tavern Hidup ("Living Tavern") sepanjang hari & puncak ramai malam di `inn` (Kedai & Penginapan Daun Emas)
## dan `kinn` (Penginapan Seribu Lentera):
## - Tamu duduk santai di konter & meja makan (3 tamu siang, 6 tamu malam di Tavern 480x320; 2/4 di kinn 320x256)
## - Interaksi memesan makanan & minuman langsung ke pemilik/kasir (`BuRina` / `BuLaras`)
## - Kasir/pemilik aktif bergerak di belakang konter menyiapkan & melayani pesanan
## - Percakapan & dialog tamu dinamis mengikuti `story_stage` dan status dunia (Hari 1, Bab 1A lanjut,
##   duka hangat mengenang Mila pasca Bab 1B/1C tanpa hero-worship, hingga rumor 3 benang merah Bab 2-5).

const NPC_SCENE: PackedScene = preload("res://systems/npc/npc.tscn")

# ---- Daftar Tamu Tavern Desa Lumina (`inn`, 480x320) ----
const VILLAGE_DAY_GUESTS: Array[Dictionary] = [
	{
		"name": "PakKarta",
		"name_key": "npc_karta_name",
		"pos": Vector2(211.0, 126.0),
		"facing": "up",
		"pose": "sit",
		"role": "counter",
	},
	{
		"name": "MbakAyu",
		"name_key": "npc_ayu_name",
		"pos": Vector2(313.0, 198.0),
		"facing": "right",
		"pose": "sit",
		"role": "table_r",
	},
	{
		"name": "Sekar",
		"name_key": "npc_sekar_name",
		"pos": Vector2(364.0, 198.0),
		"facing": "left",
		"pose": "sit",
		"role": "table_r",
	},
]

const VILLAGE_EVENING_GUESTS: Array[Dictionary] = [
	{
		"name": "PakBesi",
		"name_key": "npc_smith_name",
		"pos": Vector2(211.0, 126.0),
		"facing": "up",
		"pose": "sit",
		"role": "counter",
	},
	{
		"name": "PakKarta",
		"name_key": "npc_karta_name",
		"pos": Vector2(279.0, 126.0),
		"facing": "up",
		"pose": "sit",
		"role": "counter",
	},
	{
		"name": "PakTarma",
		"name_key": "npc_tarma_name",
		"pos": Vector2(133.0, 198.0),
		"facing": "right",
		"pose": "sit",
		"role": "table_l",
	},
	{
		"name": "PakDarto",
		"name_key": "npc_farmer_name",
		"pos": Vector2(184.0, 198.0),
		"facing": "left",
		"pose": "sit",
		"role": "table_l",
	},
	{
		"name": "Lina",
		"name_key": "npc_lina_name",
		"pos": Vector2(313.0, 198.0),
		"facing": "right",
		"pose": "sit",
		"role": "table_r",
	},
	{
		"name": "MbakAyu",
		"name_key": "npc_ayu_name",
		"pos": Vector2(364.0, 198.0),
		"facing": "left",
		"pose": "sit",
		"role": "table_r",
	},
]

# ---- Daftar Tamu Penginapan Kota Lumina (`kinn`, 320x256) ----
const CITY_DAY_GUESTS: Array[Dictionary] = [
	{
		"name": "BudiKurir",
		"name_key": "npc_courier",
		"pos": Vector2(132.0, 133.0),
		"facing": "up",
		"pose": "sit",
		"role": "counter",
	},
	{
		"name": "WargaPasar",
		"name_key": "npc_citizen",
		"pos": Vector2(184.0, 133.0),
		"facing": "up",
		"pose": "sit",
		"role": "table_l",
	},
]

const CITY_EVENING_GUESTS: Array[Dictionary] = [
	{
		"name": "BudiKurir",
		"name_key": "npc_courier",
		"pos": Vector2(132.0, 133.0),
		"facing": "up",
		"pose": "sit",
		"role": "counter",
	},
	{
		"name": "WargaPasar",
		"name_key": "npc_citizen",
		"pos": Vector2(184.0, 133.0),
		"facing": "up",
		"pose": "sit",
		"role": "table_l",
	},
	{
		"name": "PandaiBesiKota",
		"name_key": "npc_city_smith",
		"pos": Vector2(47.0, 180.0),
		"facing": "right",
		"pose": "sit",
		"role": "table_r",
	},
	{
		"name": "MuridAkademi4",
		"name_key": "npc_acad_student",
		"pos": Vector2(97.0, 180.0),
		"facing": "left",
		"pose": "sit",
		"role": "table_r",
	},
]

# ---- Skenario Pesan Makanan ke Kasir / Pemilik Tavern ----
const FOOD_ORDER_SKITS: Array[Dictionary] = [
	{
		"ask": "Bu, pesan semangkuk sup jamur hangat ya!",
		"ask_emote": &"food",
		"reply": "Siap! Kuahnya baru mendidih, langsung kuantar!",
		"reply_emote": &"food",
		"thanks": "Wah, aromanya langsung bikin lapar! Ini koinnya.",
		"thanks_emote": &"coin",
	},
	{
		"ask": "Ada roti panggang keju yang masih hangat, Bu?",
		"ask_emote": &"food",
		"reply": "Ada dong! Baru keluar dari panggangan, renyah sekali!",
		"reply_emote": &"smile",
		"thanks": "Mantap! Roti buatan sini memang paling juara.",
		"thanks_emote": &"heart",
	},
	{
		"ask": "Pesan ikan bakar danau satu porsi ya, Bu!",
		"ask_emote": &"food",
		"reply": "Siap meluncur! Tadi pagi ikannya segar dari Danau Cermin.",
		"reply_emote": &"food",
		"thanks": "Terima kasih Bu! Rasanya gurih sekali!",
		"thanks_emote": &"smile",
	},
	{
		"ask": "Bu, seporsi semur daging dan kentang buat tenaga!",
		"ask_emote": &"food",
		"reply": "Ini dia porsi hangat, biar capek seharian langsung hilang!",
		"reply_emote": &"food",
		"thanks": "Pas sekali! Terima kasih banyak, Bu!",
		"thanks_emote": &"coin",
	},
]

# ---- Skenario Pesan Minuman ke Kasir / Pemilik Tavern ----
const DRINK_ORDER_SKITS: Array[Dictionary] = [
	{
		"ask": "Bu, teh madu hangat satu cangkir ya!",
		"ask_emote": &"tea",
		"reply": "Segera datang! Madu hutan segar baru diantar pagi tadi.",
		"reply_emote": &"tea",
		"thanks": "Ahh... manis dan hangatnya pas sekali!",
		"thanks_emote": &"heart",
	},
	{
		"ask": "Boleh tambah satu gelas sari apel hangat, Bu?",
		"ask_emote": &"tea",
		"reply": "Siap! Hati-hati ya, cangkirnya masih agak panas.",
		"reply_emote": &"smile",
		"thanks": "Segar banget! Ini bayarannya sekalian ya, Bu.",
		"thanks_emote": &"coin",
	},
	{
		"ask": "Bu, seduhkan teh herba hangat satu lagi dong!",
		"ask_emote": &"tea",
		"reply": "Ini dia, daun herbanya wangi sekali hari ini!",
		"reply_emote": &"herb",
		"thanks": "Wah, badan langsung terasa rileks lagi!",
		"thanks_emote": &"smile",
	},
]

# ---- Pesanan Tenang Saat Masa Duka Mila di Kedai Daun Emas (story_stage 8..11) ----
const GRIEF_ORDER_SKITS: Array[Dictionary] = [
	{
		"ask": "Bu Rina, boleh minta dua cangkir teh hangat buat teman ronda?",
		"ask_emote": &"tea",
		"reply": "Tentu. Minum pelan-pelan dulu, malam di luar masih dingin.",
		"reply_emote": &"heart",
		"thanks": "Terima kasih, Bu. Biar kita jaga desa bergantian.",
		"thanks_emote": &"tea",
	},
	{
		"ask": "Sup hangatnya masih ada, Bu? Baru selesai berbenah pagar ladang.",
		"ask_emote": &"food",
		"reply": "Masih ada sepanci penuh. Makan yang cukup ya, jangan sampai tumbang.",
		"reply_emote": &"food",
		"thanks": "Makasih banyak, Bu. Hangatnya bikin dada sedikit lega.",
		"thanks_emote": &"heart",
	},
	{
		"ask": "Bu, titip seporsi roti hangat buat Penjaga Desa di gerbang ya.",
		"ask_emote": &"food",
		"reply": "Sudah kubungkuskan sekalian teh jahe. Terima kasih sudah ikut bantu.",
		"reply_emote": &"smile",
		"thanks": "Sama-sama, Bu. Warga sini kan memang saling jaga.",
		"thanks_emote": &"heart",
	},
]

# ---- Percakapan Kedai Daun Emas (`inn`) Berdasarkan Progres Cerita ----
# 1) Hari 1 (story_stage 0..4): obrolan wajar soal orang asing & stok kios Bu Sari yang tipis
const INN_SKITS_DAY1: Array[Dictionary] = [
	{
		"a": "Tadi lihat orang asing yang datang dari arah tepi hutan? Bajunya masih lembap kena air sungai.",
		"a_emote": &"rumor",
		"b": "Iya, wajahnya kelihatan lelah sekali. Untung Bu Rina mau menyuguhkan sup hangat dulu.",
		"b_emote": &"tea",
	},
	{
		"a": "Barusan mampir ke kios Bu Sari, rak garam sama kainnya mulai tipis lagi.",
		"a_emote": &"coin",
		"b": "Gerobak pasokan dari Kota Lumina telat dua hari. Galih sampai bolak-balik cek catatan.",
		"b_emote": &"rumor",
	},
	{
		"a": "Katanya pengelana baru itu sampai lupa asalnya dari mana setelah terseret arus Sungai Senja.",
		"a_emote": &"rumor",
		"b": "Kasihan juga. Asal mau kerja jujur bareng warga, desa ini nggak pernah menutup pintu.",
		"b_emote": &"smile",
	},
	{
		"a": "Kayu bakar tungku kedai hampir habis, padahal cuaca sore begini makin cepat dingin.",
		"a_emote": &"idea",
		"b": "Benar, kalau stok kayu aman, sup jamur Bu Rina baru terasa paling sedap.",
		"b_emote": &"food",
	},
	{
		"a": "Kios Bu Sari kemarin kehabisan botol penawar biasa, untung Nimas mau kirim stok dari Desa Rempah.",
		"a_emote": &"herb",
		"b": "Semoga jalannya lancar, harga barang dari kota belakangan makin susah ditebak.",
		"b_emote": &"coin",
	},
]

# 2) Bab 1A Lanjut (story_stage 5..6): bisik-bisik soal jalur hutan selatan & gerobak dagang telat
const INN_SKITS_CH1A_LATE: Array[Dictionary] = [
	{
		"a": "Aneh nggak sih? Dua hari ini burung di pinggir Hutan Lumina selatan mendadak senyap.",
		"a_emote": &"alert",
		"b": "Pemburu Raka juga bilang begitu. Katanya sempat ada bekas sepatu bot berat dekat batas ladang.",
		"b_emote": &"rumor",
	},
	{
		"a": "Gerobak dagang dari Pasar Lumina telat lagi pekan ini. Kios Bu Sari sampai kehabisan tepung.",
		"a_emote": &"coin",
		"b": "Kusir yang lewat kemarin bilang jalur hutan selatan terasa kurang aman kalau sudah lewat senja.",
		"b_emote": &"alert",
	},
	{
		"a": "Pagar ladang timur Pak Darto patah semalam, tapi bekasnya bukan seperti serudukan babi hutan.",
		"a_emote": &"alert",
		"b": "Penjaga Desa sudah minta warga merapatkan ronda malam. Lebih baik pulang sebelum gelap.",
		"b_emote": &"rumor",
	},
	{
		"a": "Pendatang baru yang tinggal di gubuk kosong itu rajin juga ya, tadi ikut bantu angkut hasil ladang.",
		"a_emote": &"smile",
		"b": "Iya, nggak banyak omong tapi tangannya cekatan. Mila saja sekarang sudah berani menyapa.",
		"b_emote": &"heart",
	},
	{
		"a": "Katanya sempat tercium bau arang obor ter dari arah tepi hutan selatan kemarin malam.",
		"a_emote": &"rumor",
		"b": "Semoga cuma pelancong numpang lewat... tapi tetap saja bikin tidur kurang tenang.",
		"b_emote": &"alert",
	},
]

# 3) Bab 1B Malam Badai (story_stage 7)
const INN_SKITS_STORM: Array[Dictionary] = [
	{
		"a": "Hujannya deras sekali... suara ribut di alun-alun tadi itu bandit penjarah?!",
		"a_emote": &"alert",
		"b": "Penjaga Desa dan warga sedang menahan sisi timur gerbang! Semoga semua selamat!",
		"b_emote": &"alert",
	},
	{
		"a": "Kunci pintu samping baik-baik, jangan sampai ada yang keluyuran sendirian di badai ini.",
		"a_emote": &"alert",
		"b": "Bu Rina sudah siapkan air hangat dan perban di belakang kalau ada warga yang luka.",
		"b_emote": &"heart",
	},
]

# 4) Pasca Bab 1B/1C (story_stage 8..11): duka hangat mengenang Mila & solidaritas warga (BUKAN hero-worship)
const INN_SKITS_GRIEF: Array[Dictionary] = [
	{
		"a": "Lihat bangku kecil di sudut dekat pintu itu... rasanya masih aneh melihatnya kosong tanpa Mila.",
		"a_emote": &"heart",
		"b": "Biasanya sore begini dia duduk di sana sambil dengar cerita orang dewasa dan menggoyang kakinya.",
		"b_emote": &"tea",
	},
	{
		"a": "Bu Rina menyalakan lilin kecil di pojok konter sejak pagi. Katanya biar Mila nggak merasa sendirian.",
		"a_emote": &"heart",
		"b": "Tadi aku lihat bunga liar baru ditaruh di bawah pohon timur laut. Banyak warga mampir sebelum kerja.",
		"b_emote": &"heart",
	},
	{
		"a": "Aku masih ingat Mila bangga sekali cerita soal pita merah peninggalan ibunya. Katanya itu tanda berani.",
		"a_emote": &"tea",
		"b": "Sekarang desa ini harus saling menguatkan. Jangan ada lagi warga yang menghadapi bahaya sendirian.",
		"b_emote": &"heart",
	},
	{
		"a": "Malam ini aku ambil giliran ronda selatan bareng Penjaga Desa. Pak Besi sudah perbaiki tombak cadangan.",
		"a_emote": &"rumor",
		"b": "Aku ikut jaga sampai tengah malam. Nanti gantian sama Pak Darto, biar semua sempat tidur.",
		"b_emote": &"smile",
	},
	{
		"a": "Untung Pemburu Raka mau turun langsung ikut melacak jejak gerobak bandit ke Hutan Lumina.",
		"a_emote": &"rumor",
		"b": "Betul. Urusan komplotan bersenjata nggak boleh dipikul satu orang saja - kita jaga desa bareng.",
		"b_emote": &"heart",
	},
]

# Tambahan saat sandera kembali & Surat Kontrak ditemukan (story_stage == 11)
const INN_SKITS_GRIEF_RESCUED: Array[Dictionary] = [
	{
		"a": "Lega sekali melihat warga yang sempat ditawan akhirnya pulang bareng Sambo dan Pemburu Raka.",
		"a_emote": &"heart",
		"b": "Iya, meski kursi kecil Mila tetap kosong, setidaknya keluarga lain bisa berkumpul lagi malam ini.",
		"b_emote": &"tea",
	},
	{
		"a": "Kudengar bandit di Hutan Dalam itu dibayar makelar kota buat menjarah serpihan kristal tambang tua.",
		"a_emote": &"alert",
		"b": "Pantas saja mereka nekat. Tetua Bram kelihatan murung sekali waktu melihat surat kontraknya.",
		"b_emote": &"rumor",
	},
]

# 5) Bab 2-5 (story_stage >= 12): rumor realistis 3 benang merah di Kedai Daun Emas
const INN_SKITS_THREADS: Array[Dictionary] = [
	{
		"a": "Bu Prapti dari Desa Pertanian cerita harga gandum ditekan makin tipis sama Serikat Prawira di pasar kota.",
		"a_emote": &"coin",
		"b": "Padahal di sini harga tepung malah naik. Katanya banyak karung ditahan buat cukai dan ransum utara.",
		"b_emote": &"rumor",
	},
	{
		"a": "Pengintai Lintang dari Balai Pemburu Tapak Senja kemarin mampir bertukar catatan jejak sama Raka.",
		"a_emote": &"rumor",
		"b": "Katanya Ketua Baskara sibuk berat - satwa hutan dan monster makin gelisah tiap kristal meredup.",
		"b_emote": &"alert",
	},
	{
		"a": "Nimas dari Desa Rempah bilang lumut lumen di tepi hutan makin pucat sejak penambang liar mengorek gua.",
		"a_emote": &"herb",
		"b": "Kuda beban Juragan Mahesa juga konon selalu gelisah tiap gerobak peti tertutup lewat jalur timur.",
		"b_emote": &"rumor",
	},
	{
		"a": "Nahkoda Pandu dari Desa Pesisir kemarin naik menukar garam. Katanya kapal dari Benua Timur makin sering merapat.",
		"a_emote": &"rumor",
		"b": "Kabarnya kristal di negeri timur mulai padam, jadi pelaut asing menawar mahal serpihan kristal dari sini.",
		"b_emote": &"coin",
	},
	{
		"a": "Tadi siang ada juru ukur jalan bernama Cakra mampir makan sup. Orangnya ramah, teliti mencatat harga gandum.",
		"a_emote": &"book",
		"b": "Anehnya dia juga tanya soal rute karung pangan dari Desa Pertanian sampai ke Kota Bawah.",
		"b_emote": &"idea",
	},
]

const INN_SKIT_SWAMP_DARK: Dictionary = {
	"a": "Air Sungai Senja di hilir makin gelap kena kabut dari Rawa Senja. Nelayan sampai susah cari ikan.",
	"a_emote": &"alert",
	"b": "Semoga Pertapa Sura dan rombongan yang ke rawa bisa segera menghentikan racunnya sebelum panen gagal.",
	"b_emote": &"rumor",
}

const INN_SKIT_SWAMP_HEALED: Dictionary = {
	"a": "Kabar baik dari hilir! Air Rawa Senja mulai pulih dan arus Sungai Senja berangsur jernih lagi!",
	"a_emote": &"star",
	"b": "Syukurlah! Nahkoda Pandu di Desa Pesisir bilang ikan mulai berani naik ke muara lagi.",
	"b_emote": &"heart",
}

# ---- Percakapan Penginapan Seribu Lentera (`kinn`) Berdasarkan Progres Cerita ----
const KINN_SKITS_DAY1: Array[Dictionary] = [
	{
		"a": "Antrean gerobak di Gerbang Kota panjang sekali pagi ini. Kapten Bratasena memeriksa muatan satu-satu.",
		"a_emote": &"rumor",
		"b": "Wajar sih, banyak pedagang baru datang dan kiriman dari desa selatan belum juga tiba.",
		"b_emote": &"coin",
	},
	{
		"a": "Harga garam dan obat di Distrik Pasar lumayan ketat pekan ini, padahal Hari Pasar sebentar lagi.",
		"a_emote": &"coin",
		"b": "Untung semangkuk sup rempah Bu Laras di sini masih ramah buat kantong kurir.",
		"b_emote": &"food",
	},
	{
		"a": "Murid-murid Akademi Cahaya di utara lagi sibuk mencatat jadwal lentera jalan tiap sore.",
		"a_emote": &"book",
		"b": "Memang beberapa lentera di gang timur agak redup, padahal musim hujan belum puncak.",
		"b_emote": &"idea",
	},
]

const KINN_SKITS_CH1A_LATE: Array[Dictionary] = [
	{
		"a": "Gerobak pasokan ke Desa Lumina telat lagi. Kusir bilang jalur hutan selatan terasa janggal belakangan.",
		"a_emote": &"alert",
		"b": "Ada rumor gerombolan bersenjata berkeliaran dekat batas hutan selatan. Kurir pun disuruh jalan berdua.",
		"b_emote": &"rumor",
	},
	{
		"a": "Di Pasar Lumina tadi sempat ramai pedagang berdebat soal stok tepung yang tertahan di gudang Serikat.",
		"a_emote": &"coin",
		"b": "Makin susah buat warung kecil di desa maupun di Kota Bawah kalau pasokan terus tersendat.",
		"b_emote": &"rumor",
	},
	{
		"a": "Pengawas di Balai Pemburu Tapak Senja barusan menempel pengumuman baru soal jejak di jalan selatan.",
		"a_emote": &"rumor",
		"b": "Baguslah, jalur dagang memang harus dipantau bareng antara penjaga gerbang dan pemburu.",
		"b_emote": &"idea",
	},
]

const KINN_SKITS_GRIEF: Array[Dictionary] = [
	{
		"a": "Dengar kabar dari selatan? Bandit penjarah nekat menyerbu Desa Lumina waktu hujan badai kemarin.",
		"a_emote": &"alert",
		"b": "Kasihan warganya... kabarnya sampai ada anak kecil desa yang gugur. Tadi kurir ikut menitip salep ke sana.",
		"b_emote": &"heart",
	},
	{
		"a": "Aku heran, sejak kapan perampok hutan biasa berani menyerbu desa berpenjaga dan menyandera warga?",
		"a_emote": &"rumor",
		"b": "Banyak yang curiga ada makelar di kota yang membiayai mereka. Balai Pemburu juga ikut menyelidiki.",
		"b_emote": &"alert",
	},
	{
		"a": "Untung Pemburu Raka dan warga desa saling bahu-membahu mengejar gerobak sandera ke Hutan Dalam.",
		"a_emote": &"rumor",
		"b": "Begitulah seharusnya. Kalau desa selatan goyah, pasokan ke Kota Lumina juga ikut terdampak.",
		"b_emote": &"tea",
	},
]

const KINN_SKITS_THREADS: Array[Dictionary] = [
	{
		"a": "Di Balai Dewan angka pajak terdengar rapi, tapi di Pasar semua tahu gudang Serikat Prawira menimbun gandum.",
		"a_emote": &"coin",
		"b": "Kabarnya Bu Prapti dari Desa Pertanian diam-diam menyalurkan sebagian karung ke Kang Jati di Kota Bawah.",
		"b_emote": &"rumor",
	},
	{
		"a": "Kinanti di Akademi terus mencocokkan catatan lentera redup sama buku gerbang Kapten Bratasena.",
		"a_emote": &"book",
		"b": "Tiap kali peti tertutup lolos dari jalan tikus timur dekat Desa Ternak, lentera sektor timur ikut meredup.",
		"b_emote": &"alert",
	},
	{
		"a": "Di Balai Pemburu Tapak Senja, Tantri dan Ketua Baskara kebanjiran laporan monster gelisah di tambang tua.",
		"a_emote": &"rumor",
		"b": "Perakit Lingga sampai pusing cari bijih besi, soalnya kiriman baja dari perbendaharaan masih ditahan.",
		"b_emote": &"alert",
	},
	{
		"a": "Pelaut dari Desa Pesisir cerita sekoci malam sering bersandar dekat dermaga Nahkoda Pandu.",
		"a_emote": &"rumor",
		"b": "Katanya kapal dari Benua Timur berani bayar tinggi buat serpihan kristal - negeri mereka sedang krisis cahaya.",
		"b_emote": &"coin",
	},
	{
		"a": "Kurir dari Ibu Kota bilang Panglima Gandewa menarik ransum baru dan Bendahara Dananjaya menaikkan kuota.",
		"a_emote": &"rumor",
		"b": "Wakil Dewan Widya pasti terjepit lagi di tengah. Untung ada juru ukur jalan yang keliling mengecek kenyataan.",
		"b_emote": &"idea",
	},
]

const KINN_SKIT_SWAMP_DARK: Dictionary = {
	"a": "Kiriman ikan dari Desa Pesisir turun drastis gara-gara air hitam dari Rawa Senja masuk ke Sungai Senja.",
	"a_emote": &"alert",
	"b": "Nahkoda Pandu sampai bolak-balik kirim surat ke Balai Dewan minta bantuan penanganan di hulu.",
	"b_emote": &"rumor",
}

const KINN_SKIT_SWAMP_HEALED: Dictionary = {
	"a": "Kabar bagus di Pasar pagi ini: air Rawa Senja sudah mulai pulih dan kiriman ikan dari Pesisir kembali lancar!",
	"a_emote": &"star",
	"b": "Akhirnya kabar baik juga. Semoga urusan gandum dan kristal bisa ikut beres pelan-pelan.",
	"b_emote": &"smile",
}

const KEEPER_IDLE_LINES_INN: Array[String] = [
	"Ada yang mau tambah sup jamur atau teh madu?",
	"Silakan duduk santai, hidangan hangat selalu siap!",
	"Aroma roti panggang baru matang nih, siapa mau?",
	"Senang sekali melihat kedai ini hangat dan akrab!",
]

const KEEPER_IDLE_LINES_KINN: Array[String] = [
	"Silakan istirahat, sup rempah hangat baru saja matang!",
	"Kamar di atas sudah rapi kalau ada pelancong yang lelah.",
	"Teh jahe hangat siap, cocok buat melepas penat perjalanan!",
	"Selamat datang di Seribu Lentera, silakan bertukar kabar!",
]

const KEEPER_GRIEF_LINES_INN: Array[String] = [
	"Minum teh hangat dulu ya. Jangan menanggung duka sendirian.",
	"Sup panas masih ada di panci, ambil saja buat teman ronda malam.",
	"Lilin kecil di sudut konter tetap kunyalakan malam ini, untuk Mila.",
	"Terima kasih sudah saling menjaga. Kedai ini selalu terbuka untuk warga.",
]

const KEEPER_STORM_LINES_INN: Array[String] = [
	"Tetap tenang di dalam dulu, hujan badai di luar masih kencang.",
	"Air hangat dan perban sudah kusiapkan di belakang konter.",
]

const KEEPER_PATROL_XS: Array[float] = [202.0, 232.0, 268.0]
const STORY_SYNC_INTERVAL: float = 0.50

# ---- Skit & Dialog Reaktif Siklus 3-Hari Pasar (dow 5 = jelang, 6 = Hari Pasar, 0 = sesudah) ----
const MARKET_CYCLE_SKITS_INN: Dictionary = {
	5: {
		"a": "Besok sudah Hari Pasar! Galih dan Pak Darto dari sore tadi sibuk mengikat karung panen buat dibawa pagi-pagi.",
		"a_emote": &"coin",
		"b": "Bu Sari juga sudah menyiapkan meja tambahan. Malam jelang Hari Pasar begini suasana desa selalu terasa hidup.",
		"b_emote": &"smile",
	},
	6: {
		"a": "Ramai sekali Hari Pasar tadi! Lapak Bu Sari serta kiriman sayur dan rempah langsung dikerubungi warga sejak pagi.",
		"a_emote": &"star",
		"b": "Potongan harga Hari Pasar memang paling ditunggu. Untung masih kebagian garam laut dan roti hangat buat di rumah.",
		"b_emote": &"coin",
	},
	0: {
		"a": "Sehari sesudah Hari Pasar, alun-alun kembali tenang dan Galih tinggal merapikan catatan sisa muatan kemarin.",
		"a_emote": &"tea",
		"b": "Enaknya sehari usai Hari Pasar itu dapur rumah masih wangi bumbu segar dan persediaan garam aman buat sepekan.",
		"b_emote": &"smile",
	},
}

const MARKET_CYCLE_SKITS_KINN: Dictionary = {
	5: {
		"a": "Malam jelang Hari Pasar begini kamar penginapan penuh kusir dari lima desa yang baru masuk gerbang.",
		"a_emote": &"coin",
		"b": "Besok pagi lapak Pasar Lumina buka potongan harga besar, jadi banyak pedagang menyiapkan stok dari malam ini.",
		"b_emote": &"star",
	},
	6: {
		"a": "Hari Pasar di Pasar Lumina hari ini luar biasa padat! Dari gandum Bu Prapti sampai wol Mahesa habis ditawar warga.",
		"a_emote": &"star",
		"b": "Palu lelang Bastian juga tak berhenti berbunyi. Malam Hari Pasar paling pas ditutup makan hangat di Seribu Lentera.",
		"b_emote": &"coin",
	},
	0: {
		"a": "Sehari sesudah Hari Pasar, penyapu pasar kerja sejak subuh sementara gerobak kafilah mulai bertolak pulang ke desa.",
		"a_emote": &"tea",
		"b": "Pedagang di Seribu Lentera juga kelihatan lega menghitung hasil jualan kemarin sambil menyantap sup hangat.",
		"b_emote": &"coin",
	},
}

const MARKET_CYCLE_GUEST_LINES_INN: Dictionary = {
	5: "Besok sudah Hari Pasar, warga mulai menyiapkan hasil kebun dan daftar belanja sejak malam ini.",
	6: "Hari Pasar hari ini ramai sekali, lumayan bisa menukar hasil panen dengan harga bahan pokok yang lebih bersahabat.",
	0: "Sehari sesudah Hari Pasar rasanya tenang lagi, tinggal menata bekal dapur yang kemarin sempat dibeli di lapak.",
}

const MARKET_CYCLE_GUEST_LINES_KINN: Dictionary = {
	5: "Malam jelang Hari Pasar begini banyak pedagang luar menginap supaya besok pagi kebagian lapak bagus di Pasar Lumina.",
	6: "Suasana Hari Pasar di Pasar Lumina meriah sekali hari ini, hampir semua lapak komoditas penuh pembeli sampai petang.",
	0: "Sehari sesudah Hari Pasar, para kusir kafilah mulai berkemas pulang membawa paku, kayu, dan pesanan warga desa.",
}

const MARKET_CYCLE_KEEPER_LINES: Dictionary = {
	5: "Besok Hari Pasar lho, makan yang hangat malam ini biar besok pagi segar berbelanja!",
	6: "Selamat Hari Pasar! Seharian lapak ramai sekali, mari hangatkan badan dengan sup dan teh!",
	0: "Sehari sesudah Hari Pasar rasanya lega, stok bumbu dapur penginapan akhirnya terisi penuh lagi!",
}

# ---- Skit & Petunjuk Koridor / Suar Pantai untuk Ke-7 Armada Saat status == &"disrupted" ----
const DISRUPTED_FLEET_SKITS: Dictionary = {
	&"kafilah_poros_barat": {
		"a": "Kabar darurat dari kusir pos! Kafilah Poros Barat pembawa kayu dan madu desa terhadang pencegat di koridor Jalan Raya Lama!",
		"a_emote": &"alert",
		"b": "Pantas kiriman garam ke selatan tertahan. Kalau ada yang menyisir Jalan Raya Lama dekat Danau Cermin, jalurnya pasti terbuka lagi.",
		"b_emote": &"rumor",
	},
	&"kafilah_lumbung_barat": {
		"a": "Gawat, Kafilah Lumbung Barat pembawa karung gandum, wortel, dan kol dari Desa Pertanian dicegat di simpang barat Jalan Raya Lama!",
		"a_emote": &"alert",
		"b": "Kalau gerobak pangan Bu Prapti di koridor barat itu belum ditolong, pasokan gandum ke Pasar Lumina bisa langsung seret.",
		"b_emote": &"coin",
	},
	&"kafilah_kebun_rempah": {
		"a": "Gerobak Kafilah Kebun Rempah yang mengangkut herba dan madu Nimas kabarnya terhadang di jalur tengah menuju Jalan Raya Lama.",
		"a_emote": &"alert",
		"b": "Semoga segera ada pengawal yang mengamankan koridor tengah itu sebelum stok ramuan obat di pasar ikut menipis.",
		"b_emote": &"herb",
	},
	&"kafilah_timur_mahesa": {
		"a": "Lonceng gerobak timur belum terdengar - Kafilah Timur Mahesa terhadang di koridor timur antara Rawa Senja dan Desa Ternak!",
		"a_emote": &"alert",
		"b": "Muatan wol domba, garam laut, dan pasir halus kaca lentera pasti tertahan sampai jalur timur itu dibersihkan.",
		"b_emote": &"rumor",
	},
	&"kafilah_kerajaan": {
		"a": "Konvoi Kafilah Kerajaan pembawa bijih besi dan paku kabarnya dihadang perampok di poros jalan timur antara Gerbang Kota dan Ibu Kota!",
		"a_emote": &"alert",
		"b": "Bengkel kota sampai menahan pesanan tempa sambil menunggu pengawal membuka kembali jalan raya kerajaan itu.",
		"b_emote": &"coin",
	},
	&"tongkang_sungai_senja": {
		"a": "Tongkang Sungai Senja terjebak pencegat di hilir! Awak perahunya menyalakan Suar Pantai darurat di tepi muara barat Rawa Senja!",
		"a_emote": &"alert",
		"b": "Siapa pun yang menolong dari Suar Pantai barat Rawa Senja itu bakal menyelamatkan kiriman kayu dan garam jalur sungai.",
		"b_emote": &"idea",
	},
	&"perahu_teluk_pesisir": {
		"a": "Kabar dari teluk selatan: Perahu Teluk Pesisir dihadang perompak dekat dermaga, dan Suar Pantai di pantai pasir Desa Pesisir sudah menyala!",
		"a_emote": &"alert",
		"b": "Kalau pencegat di dekat Suar Pantai Desa Pesisir itu dibereskan, pasokan garam laut dan ikan asap pasti lancar kembali.",
		"b_emote": &"idea",
	},
}

const DISRUPTED_FLEET_HINTS: Dictionary = {
	&"kafilah_poros_barat": "Kudengar Kafilah Poros Barat sedang terhadang di koridor Jalan Raya Lama antara Danau Cermin dan Gerbang Kota.",
	&"kafilah_lumbung_barat": "Kabarnya Kafilah Lumbung Barat pembawa gandum, wortel, dan kol tertahan pencegat di simpang barat Jalan Raya Lama.",
	&"kafilah_kebun_rempah": "Kafilah Kebun Rempah pembawa herba Nimas kabarnya sedang terhadang di koridor tengah menuju Jalan Raya Lama.",
	&"kafilah_timur_mahesa": "Kusir timur mengabarkan Kafilah Timur Mahesa sedang tertahan di koridor timur antara Rawa Senja dan Desa Ternak.",
	&"kafilah_kerajaan": "Kafilah Kerajaan pengangkut bijih besi dan paku kabarnya terhadang di poros jalan timur antara Gerbang Kota dan Ibu Kota.",
	&"tongkang_sungai_senja": "Awak Tongkang Sungai Senja menyalakan Suar Pantai darurat di tepi muara barat Rawa Senja karena perahunya dihadang.",
	&"perahu_teluk_pesisir": "Perahu Teluk Pesisir sedang tertahan di teluk selatan - Suar Pantai darurat di pantai pasir Desa Pesisir sudah dinyalakan.",
}

var _inn_kind: String = "inn"
var _spawned_guests: Array[NpcActor] = []
var _guest_roles: Dictionary = {}
var _keeper: NpcActor = null
var _steam_fx: CPUParticles2D = null
var _current_shift: String = "" # "" | "day" | "evening"
var _last_story_stage: int = -1
var _last_swamp_healed: bool = false
var _last_trade_sig: int = -1
var _story_sync_accum: float = 0.0
var _skit_cooldown: float = 2.0
var _skit_steps: Array[Dictionary] = []
var _skit_turn: int = 0
var _last_food_idx: int = -1
var _last_drink_idx: int = -1
var _last_rumor_idx: int = -1
var _notified_evening: bool = false


func configure(inn_kind: String) -> void:
	_inn_kind = inn_kind


static func is_gathering_hour(hour: float) -> bool:
	var h: float = fposmod(hour, 24.0) if is_finite(hour) else 12.0
	return h >= 19.0 or h < 4.5


func _ready() -> void:
	name = "InnEveningGathering"
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	call_deferred(&"_sync_gathering")


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
	_clear_guests()


func _on_quality_changed(_high: bool) -> void:
	_sync_steam_quality(GameStateStore.ref)


func _on_time_changed(_hour: float) -> void:
	_sync_gathering()


func _sync_gathering() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var target_shift: String = "evening" if is_gathering_hour(gs.world_hour) else "day"
	if target_shift == _current_shift and not _spawned_guests.is_empty():
		_check_story_sync(gs)
		return
	_current_shift = target_shift
	_spawn_guests(target_shift)
	set_process(true)


func _find_map_ysorted() -> Node2D:
	if SceneService.ref == null:
		return null
	var cmap: Node = SceneService.ref.get_current_map()
	if cmap == null:
		return null
	var ys: Node2D = cmap.get_node_or_null("YSorted") as Node2D
	return ys if ys != null else (cmap as Node2D)


func _boss_progress_count() -> int:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return 0
	var count: int = 0
	if bool(gs.flags.get("boss_slaver_captain", false)) or bool(gs.flags.get("boss_gking", false)) or bool(gs.flags.get("boss_goblin_king", false)):
		count += 1
	for f: String in ["boss_golemk", "boss_witch", "boss_kryos"]:
		if bool(gs.flags.get(f, false)):
			count += 1
	return count


func _story_phase(gs: GameStateStore) -> StringName:
	if gs == null:
		return &"day1"
	var st: int = gs.story_stage
	if st == 0:
		return &"threads" if _boss_progress_count() >= 1 else &"day1"
	if st <= 4:
		return &"day1"
	if st <= 6:
		return &"ch1a_late"
	if st == 7:
		return &"ch1b_storm"
	if st <= 11:
		return &"ch1_grief"
	return &"threads"


func _is_swamp_healed(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	return bool(gs.flags.get("boss_witch", false)) or gs.story_stage >= 14


func _is_day1_meal_objective(gs: GameStateStore) -> bool:
	if gs == null or _inn_kind != "inn":
		return false
	return gs.story_stage == 3 and not bool(gs.flags.get("ch1a_ate_food", false))


func _is_solemn_inn_phase(phase: StringName) -> bool:
	return _inn_kind == "inn" and (phase == &"ch1b_storm" or phase == &"ch1_grief")


func _compute_trade_state_sig(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	var dow_bits: int = posmod(gs.day_of_week(), 7)
	var qual_bit: int = (1 << 3) if gs.visual_quality_high else 0
	var fleet_mask: int = 0
	if gs.transport_sim != null:
		for i: int in WorldTransportSim.FLEET_ORDER.size():
			var fid: StringName = WorldTransportSim.FLEET_ORDER[i]
			if gs.transport_sim.get_fleet_status(fid) == &"disrupted":
				fleet_mask |= (1 << i)
	return (fleet_mask << 4) | qual_bit | dow_bits


func _market_cycle_guest_line(gs: GameStateStore) -> String:
	if gs == null:
		return ""
	var dow: int = posmod(gs.day_of_week(), 7)
	var table: Dictionary = MARKET_CYCLE_GUEST_LINES_INN if _inn_kind == "inn" else MARKET_CYCLE_GUEST_LINES_KINN
	if not table.has(dow):
		return ""
	return str(table[dow])


func _disrupted_fleet_guest_line(guest_name: String, gs: GameStateStore) -> String:
	if gs == null or gs.transport_sim == null:
		return ""
	var disrupted_count: int = 0
	for i: int in WorldTransportSim.FLEET_ORDER.size():
		var fid_chk: StringName = WorldTransportSim.FLEET_ORDER[i]
		if gs.transport_sim.get_fleet_status(fid_chk) == &"disrupted" and DISRUPTED_FLEET_HINTS.has(fid_chk):
			disrupted_count += 1
	if disrupted_count <= 0:
		return ""
	var target_idx: int = absi(guest_name.hash()) % disrupted_count
	var cur_idx: int = 0
	for i: int in WorldTransportSim.FLEET_ORDER.size():
		var fid: StringName = WorldTransportSim.FLEET_ORDER[i]
		if gs.transport_sim.get_fleet_status(fid) == &"disrupted" and DISRUPTED_FLEET_HINTS.has(fid):
			if cur_idx == target_idx:
				return str(DISRUPTED_FLEET_HINTS[fid])
			cur_idx += 1
	return ""


func _check_story_sync(gs: GameStateStore) -> void:
	if gs == null:
		return
	_sync_steam_quality(gs)
	var healed: bool = _is_swamp_healed(gs)
	var trade_sig: int = _compute_trade_state_sig(gs)
	if gs.story_stage == _last_story_stage and healed == _last_swamp_healed and trade_sig == _last_trade_sig:
		return
	_last_story_stage = gs.story_stage
	_last_swamp_healed = healed
	_last_trade_sig = trade_sig
	_refresh_guest_dialogues(gs)


func _refresh_guest_dialogues(gs: GameStateStore) -> void:
	var phase: StringName = _story_phase(gs)
	for g: NpcActor in _spawned_guests:
		if not is_instance_valid(g):
			continue
		var dlg: DialogueData = DialogueData.new()
		dlg.id = StringName("tavern_%s_%s" % [g.name.to_lower(), String(phase)])
		dlg.speaker_key = g.npc_name_key
		dlg.line_keys = PackedStringArray(_build_guest_dialogue_lines(g.name, phase, gs))
		g.dialogue = dlg


func _build_guest_dialogue_lines(guest_name: String, phase: StringName, gs: GameStateStore) -> Array[String]:
	var lines: Array[String] = _build_base_guest_dialogue_lines(guest_name, phase, gs)
	if _is_solemn_inn_phase(phase):
		return lines
	var market_line: String = _market_cycle_guest_line(gs)
	if not market_line.is_empty():
		lines.append(market_line)
	var fleet_line: String = _disrupted_fleet_guest_line(guest_name, gs)
	if not fleet_line.is_empty():
		lines.append(fleet_line)
	return lines


func _build_base_guest_dialogue_lines(guest_name: String, phase: StringName, gs: GameStateStore) -> Array[String]:
	var swamp_ok: bool = _is_swamp_healed(gs)
	var stage: int = gs.story_stage if gs != null else 0
	match guest_name:
		"PakKarta":
			match phase:
				&"day1":
					return [
						"Sup jamur buatan Bu Rina selalu jadi obat capek paling pas setelah seharian bekerja.",
						"Kios Bu Sari lagi agak tipis stok garamnya gara-gara gerobak dari kota telat pekan ini.",
					]
				&"ch1a_late":
					return [
						"Kamu sudah dengar? Dua hari ini burung di tepi Hutan Lumina selatan terasa sepi sekali.",
						"Gerobak dagang dari Pasar Lumina juga telat lagi. Semoga jalur selatan nggak ada apa-apa.",
					]
				&"ch1b_storm":
					return [
						"Hujannya kencang sekali. Penjaga Desa dan warga sedang berjaga di depan gerbang.",
					]
				&"ch1_grief":
					if stage == 11:
						return [
							"Syukurlah warga yang ditawan bisa pulang bareng Sambo dan Pemburu Raka.",
							"Bangku kecil di sudut itu tetap terasa kosong tanpa Mila, tapi setidaknya malam ini kita masih berkumpul.",
						]
					return [
						"Rasanya masih sepi melihat sudut kedai tanpa celoteh Mila. Bu Rina sampai menyalakan lilin kecil di konter.",
						"Duduklah sebentar kalau capek. Urusan jaga desa malam ini biar kita tanggung bergantian.",
					]
				_:
					return [
						"Kemarin Bu Prapti mampir cerita harga gandum di Pasar Raya makin ditekan Serikat Prawira.",
						"Untung di desa kita masih bisa saling tukar hasil panen, walau kabar dari kota makin rumit.",
					]
		"MbakAyu":
			match phase:
				&"day1":
					return [
						"Oh, kamu pengelana yang baru sampai dari arah sungai tadi ya? Duduk saja dulu biar badanmu hangat.",
						"Roti panggang keju Bu Rina enak sekali, apalagi kalau cuaca sore mulai dingin.",
					]
				&"ch1a_late":
					return [
						"Tadi aku lihat kamu bantu warga di ladang. Desa kecil begini cepat akrab kalau saling membantu.",
						"Cuma akhir-akhir ini orang-orang agak waswas soal jalur hutan selatan dan gerobak kota yang telat.",
					]
				&"ch1b_storm":
					return [
						"Jangan keluar sendirian dulu kalau belum perlu, badainya deras dan situasi di luar sedang tegang.",
					]
				&"ch1_grief":
					return [
						"Mila dulu suka sekali duduk di dekat sini sambil memutar pita merah peninggalan ibunya.",
						"Aku bantu Bu Rina menyiapkan teh hangat buat warga yang giliran ronda. Kamu juga jangan lupa makan ya.",
					]
				_:
					return [
						"Nimas dari Desa Rempah tadi titip salep ke kios Bu Sari. Katanya lumut lumen di tepi hutan makin pucat.",
						"Banyak urusan besar di luar desa sekarang, tapi malam di Kedai Daun Emas tetap bikin hati tenang.",
					]
		"Sekar":
			match phase:
				&"day1":
					return [
						"Tadi pagi ikan di Danau Cermin lagi sering muncul dekat dermaga, cocok buat istirahat sebentar.",
						"Kalau butuh bahan pokok, kios Bu Sari agak terbatas hari ini soalnya kiriman kota belum tiba.",
					]
				&"ch1a_late":
					return [
						"Kata Galih, catatan gerobak dari Pasar Lumina meleset dua hari dari jadwal biasa.",
						"Kalau mau ke tepi hutan selatan, sebaiknya jangan lewat sore hari ya.",
					]
				&"ch1b_storm":
					return [
						"Semoga Penjaga Desa dan semua warga di luar baik-baik saja di tengah badai ini.",
					]
				&"ch1_grief":
					return [
						"Tadi pagi aku ikut menaruh bunga di bawah pohon timur laut buat Mila.",
						"Kita semua saling menjaga sekarang. Kalau butuh teman jalan ke kebun atau gerbang, panggil saja.",
					]
				_:
					if swamp_ok:
						return [
							"Senang sekali dengar air Rawa Senja mulai pulih! Nelayan di Desa Pesisir bilang ikan mulai naik lagi.",
							"Semoga setelah ini jalur dagang dan kebun warga ikut kembali tenang.",
						]
					return [
						"Kabarnya Balai Pemburu Tapak Senja di Gerbang Kota kebanjiran laporan monster gelisah di tambang tua.",
						"Semoga jalur sungai dan ladang desa kita tetap aman dari gangguan.",
					]
		"PakBesi":
			match phase:
				&"day1":
					return [
						"Palu dan landasan sudah kuistirahatkan. Sekarang waktunya menyeruput teh hangat.",
						"Kalau kamu butuh peralatan atau perbaikan besi, mampir saja ke bengkelku besok pagi.",
					]
				&"ch1a_late":
					return [
						"Penjaga Desa minta beberapa mata tombak diasah ulang gara-gara pagar ladang rusak semalam.",
						"Entah siapa yang lewat batas hutan selatan, yang jelas lebih baik kita siap-siap.",
					]
				&"ch1b_storm":
					return [
						"Gerendel bengkel sudah kukunci dan tombak cadangan sudah kubagikan ke Penjaga Desa.",
					]
				&"ch1_grief":
					return [
						"Bengkelku lembur membetulkan perisai dan tombak Penjaga Desa. Nggak usah bayar, ini buat warga sendiri.",
						"Mila anak yang ceria... cara terbaik mengenangnya adalah memastikan desa ini saling jaga lebih erat.",
					]
				_:
					return [
						"Perakit Lingga di Balai Pemburu cerita kiriman bijih besi dari perbendaharaan kota tersendat terus.",
						"Kalau pandai besi kota saja kesulitan baja, kita di desa harus makin cermat merawat bilah yang ada.",
					]
		"PakTarma":
			match phase:
				&"day1":
					return [
						"Malam begini paling enak duduk di kedai sambil dengar kabar dari pelancong yang mampir.",
						"Kabarnya stok kios Bu Sari agak menipis, semoga gerobak kota segera datang besok.",
					]
				&"ch1a_late":
					return [
						"Hati-hati kalau melintas ke Hutan Lumina selatan. Katanya ada bekas arang obor dan sepatu bot berat di sana.",
						"Jangan jalan sendirian lewat senja ya, kabari warga dulu kalau mau keluar batas desa.",
					]
				&"ch1b_storm":
					return [
						"Warga sudah diminta berkumpul di tempat aman sambil menunggu Penjaga Desa menahan penyusup.",
					]
				&"ch1_grief":
					return [
						"Malam ini giliranku ronda bareng Pak Darto dan Penjaga Desa. Kita bagi waktu biar nggak ada yang kelelahan.",
						"Pemburu Raka tahu betul jalan setapak Hutan Dalam. Syukurlah pengejaran bandit nggak dipikul sendiri.",
					]
				_:
					return [
						"Nahkoda Pandu dari Desa Pesisir bilang kapal-kapal dari Benua Timur makin sering berlabuh malam.",
						"Konon kristal di negeri mereka padam, makanya ada yang berani menawar mahal serpihan kristal di sini.",
					]
		"PakDarto":
			match phase:
				&"day1":
					return [
						"Wah, kamu mampir juga! Seharian di ladang paling nikmat ditutup duduk hangat di kedai Bu Rina.",
						"Kalau besok ada waktu luang, mampir saja ke kebun - selalu ada pekerjaan jujur yang bisa dikerjakan bareng.",
					]
				&"ch1a_late":
					return [
						"Pagar ladang timurku rusak lagi semalam, padahal jejaknya sama sekali bukan babi hutan.",
						"Makasih sudah sering bantu di desa beberapa hari ini. Tetap waspada kalau lewat jalan selatan ya.",
					]
				&"ch1b_storm":
					return [
						"Lumbung dan kandang harus dijaga, tapi keselamatan warga jauh lebih penting malam ini.",
					]
				&"ch1_grief":
					return [
						"Mila sering lewat pematang pagi-pagi cuma buat menyapa sambil bawa keranjang kecil...",
						"Jangan memendam semuanya sendiri ya. Malam ini duduklah bareng kami, minum sup hangat Bu Rina dulu.",
					]
				_:
					return [
						"Bu Prapti dari Desa Pertanian cerita gandum makin susah dijual wajar gara-gara cengkeraman Serikat Prawira.",
						"Syukurlah petani desa masih saling tukar bibit dan kabar. Kalau air sungai jernih, panen bakal bertahan.",
					]
		"Lina":
			match phase:
				&"day1":
					return [
						"Hai! Kamu baru sampai di Desa Lumina ya? Suasana kedai Bu Rina memang paling hangat buat istirahat.",
						"Kalau hujan turun di luar, suara rintiknya terdengar tenang sekali dari dalam sini.",
					]
				&"ch1a_late":
					return [
						"Akhir-akhir ini warga banyak berbisik soal hutan selatan dan gerobak kota yang telat.",
						"Jangan lupa istirahat cukup ya, kamu kelihatan sibuk membantu banyak warga beberapa hari ini.",
					]
				&"ch1b_storm":
					return [
						"Ibu menyuruh semua warga tetap di dalam sampai Penjaga Desa memberi tanda aman.",
					]
				&"ch1_grief":
					return [
						"Aku dan ibu tadi ikut merapikan bunga di bawah pohon tempat Mila dimakamkan.",
						"Bangku kecil di pojok itu memang terasa kosong, tapi hangatnya warga malam ini bikin kita nggak sendirian.",
					]
				_:
					return [
						"Ibu bilang kalau mau bepergian jauh ke Kota Lumina atau desa tetangga, jangan lupa bawa bekal hangat.",
						"Kabar dari lima desa makin banyak belakangan ini, semoga semuanya bisa selesai dengan damai.",
					]
		"BudiKurir":
			match phase:
				&"day1":
					return [
						"Huh, kaki rasanya mau copot keliling Gerbang dan Pasar seharian! Untung penginapan Bu Laras nyaman.",
						"Kabar hari ini: antrean karavan di Gerbang Kota agak padat, jadi kiriman ke desa selatan mundur sehari.",
					]
				&"ch1a_late":
					return [
						"Rute ke selatan agak tegang belakangan. Beberapa kusir mengaku melihat perampok mengintai tepi hutan.",
						"Besok pagi aku harus antar berkas ke Distrik Akademi dulu sebelum mengecek jadwal karavan selatan.",
					]
				&"ch1_grief":
					return [
						"Kabar serbuan bandit di Desa Lumina sudah sampai ke pos kurir. Tadi kami patungan menitipkan salep ke selatan.",
						"Aneh juga, bandit biasa nggak berani serapi itu. Pasti ada yang menyokong mereka dari jalur dagang.",
					]
				_:
					return [
						"Belakangan banyak surat bercap Balai Dewan buat gudang Serikat Prawira, sementara gandum Bu Prapti malah seret.",
						"Kabar bagusnya, ada juru ukur jalan bernama Cakra yang rajin mengecek jalur pangan sampai ke Kota Bawah.",
					]
		"WargaPasar":
			match phase:
				&"day1":
					return [
						"Pasar Lumina ramai sekali tadi siang. Malam begini paling enak bertukar kabar di Seribu Lentera.",
						"Harga rempah dan garam sedang agak naik karena beberapa gerobak dari luar telat masuk gerbang.",
					]
				&"ch1a_late":
					return [
						"Gudang besar di Pasar mulai menahan stok tepung. Warung-warung kecil jadi harus memutar modal.",
						"Katanya jalur selatan dekat Hutan Lumina kurang aman beberapa hari ini.",
					]
				&"ch1_grief":
					return [
						"Turut berduka mendengar kabar Desa Lumina diserbu bandit. Pedagang pasar ikut prihatin mendengar ada korban warga.",
						"Semoga Kapten Bratasena dan Balai Pemburu bisa membongkar siapa yang mendanai komplotan itu.",
					]
				_:
					if swamp_ok:
						return [
							"Alhamdulillah, air Rawa Senja kabarnya mulai pulih! Pedagang ikan dari Desa Pesisir mulai berdatangan lagi.",
							"Sekarang tinggal urusan harga gandum Serikat Prawira dan kapal-kapal timur yang bikin warga pasar penasaran.",
						]
					return [
						"Ikan dari Desa Pesisir sempat seret karena air gelap dari Rawa Senja mengalir ke hilir.",
						"Sementara itu, di dermaga katanya pelaut Benua Timur berani menawar serpihan kristal dengan harga gila.",
					]
		"PandaiBesiKota":
			match phase:
				&"day1", &"ch1a_late":
					return [
						"Pekerjaan menempa baja itu melelahkan, tapi melihat bilah seimbang selalu memuaskan.",
						"Kalau mampir ke Gerbang Kota, Balai Pemburu Tapak Senja biasanya ramai pemburu mengecek perlengkapan.",
					]
				&"ch1_grief":
					return [
						"Kabar bandit menyerang desa selatan bikin banyak pemburu di Gerbang Kota ikut geram.",
						"Kalau bilahmu butuh perawatan sebelum perjalanan jauh, rawat baik-baik - jangan mengandalkan keberuntungan.",
					]
				_:
					return [
						"Perakit Lingga di Balai Pemburu mengeluh baja dari perbendaharaan ditahan terus buat urusan Ibu Kota.",
						"Padahal Ketua Baskara dan para pemburu makin sering menghadapi monster gelisah gara-gara kristal meredup.",
					]
		"MuridAkademi4":
			match phase:
				&"day1", &"ch1a_late":
					return [
						"Rektor Seno memberi banyak bacaan hari ini... kepalaku butuh semangkuk sup hangat Bu Laras!",
						"Di Akademi, kami mencatat lentera sektor timur agak cepat redup belakangan ini.",
					]
				&"ch1_grief":
					return [
						"Kami dengar kabar duka dari Desa Lumina. Kinanti bilang komplotan bandit itu mencurigakan karena mengincar kristal.",
						"Kalau sempat ke Distrik Akademi, ruang baca dan taman Kolam Bintang selalu tenang buat menenangkan pikiran.",
					]
				_:
					return [
						"Kinanti sedang membandingkan catatan lumut lumen dari Desa Rempah dengan buku catatan Gerbang Kota.",
						"Aneh sekali: tiap kali peti tertutup lolos dari jalur Desa Ternak ke pelabuhan timur, pendar lentera ikut turun.",
					]
		_:
			return [
				"Malam yang hangat di penginapan. Silakan duduk sebentar sambil menikmati teh atau sup.",
			]


func _spawn_guests(shift: String) -> void:
	_clear_guests()
	var ys: Node2D = _find_map_ysorted()
	if ys == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var defs: Array[Dictionary] = VILLAGE_DAY_GUESTS
	if _inn_kind == "inn":
		defs = VILLAGE_EVENING_GUESTS if shift == "evening" else VILLAGE_DAY_GUESTS
	else:
		defs = CITY_EVENING_GUESTS if shift == "evening" else CITY_DAY_GUESTS

	for cfg: Dictionary in defs:
		var npc_node: NpcActor = NPC_SCENE.instantiate() as NpcActor
		if npc_node == null:
			continue
		var guest_name: String = str(cfg["name"])
		npc_node.name = guest_name
		npc_node.v2_outfit_key_override = guest_name
		npc_node.is_tavern_guest = true
		npc_node.tavern_director_managed = true
		npc_node.tavern_pose = str(cfg.get("pose", "idle"))
		npc_node.npc_name_key = str(cfg["name_key"])
		npc_node.facing_dir = str(cfg["facing"])
		npc_node.position = cfg["pos"] as Vector2
		npc_node.wander_radius = 0.0

		ys.add_child(npc_node)
		_spawned_guests.append(npc_node)
		_guest_roles[npc_node] = str(cfg.get("role", "table_l"))

	_last_story_stage = gs.story_stage if gs != null else -1
	_last_swamp_healed = _is_swamp_healed(gs)
	_last_trade_sig = _compute_trade_state_sig(gs)
	_story_sync_accum = 0.0
	_refresh_guest_dialogues(gs)

	# Temukan pemilik/kasir tavern (`BuRina` di inn, `BuLaras` di kinn) agar aktif melayani
	_keeper = null
	for ch: Node in ys.get_children():
		if ch is NpcActor and not _spawned_guests.has(ch):
			var kp: NpcActor = ch as NpcActor
			kp.set_physics_process(true)
			_keeper = kp
			break

	_spawn_cozy_steam()
	_skit_steps.clear()
	_skit_cooldown = 1.8
	if shift == "day":
		_notified_evening = false
	elif shift == "evening" and not _notified_evening and EventsBus.ref != null:
		_notified_evening = true
		var phase: StringName = _story_phase(gs)
		if _inn_kind == "inn" and phase == &"ch1_grief":
			EventsBus.ref.notification_requested.emit("Malam tenang di Kedai Daun Emas. Warga berkumpul saling menguatkan sambil mengenang Mila.")
		elif _inn_kind == "inn" and phase == &"ch1b_storm":
			pass
		else:
			EventsBus.ref.notification_requested.emit(tr("msg_inn_gathering"))


func _sync_steam_quality(gs: GameStateStore) -> void:
	if _steam_fx == null or not is_instance_valid(_steam_fx):
		return
	var allow_steam: bool = gs == null or gs.visual_quality_high
	_steam_fx.material = NightLightFx.unshaded_material()
	_steam_fx.visible = allow_steam
	_steam_fx.emitting = allow_steam


func _spawn_cozy_steam() -> void:
	if _steam_fx != null and is_instance_valid(_steam_fx):
		_sync_steam_quality(GameStateStore.ref)
		return
	_steam_fx = CPUParticles2D.new()
	_steam_fx.name = "TavernWarmSteam"
	_steam_fx.material = NightLightFx.unshaded_material()
	_steam_fx.position = Vector2(196.0, 86.0) if _inn_kind == "inn" else Vector2(146.0, 100.0)
	_steam_fx.z_index = 6
	_steam_fx.amount = 5
	_steam_fx.lifetime = 1.9
	_steam_fx.direction = Vector2(0.0, -1.0)
	_steam_fx.spread = 28.0
	_steam_fx.gravity = Vector2(2.0, -6.0)
	_steam_fx.initial_velocity_min = 4.0
	_steam_fx.initial_velocity_max = 9.0
	_steam_fx.scale_amount_min = 1.5
	_steam_fx.scale_amount_max = 2.6
	_steam_fx.color = Color(1.0, 0.94, 0.78, 0.36)
	add_child(_steam_fx)
	_sync_steam_quality(GameStateStore.ref)


func _clear_guests() -> void:
	_skit_steps.clear()
	_guest_roles.clear()
	_keeper = null
	for g: NpcActor in _spawned_guests:
		if is_instance_valid(g):
			var parent_node: Node = g.get_parent()
			if parent_node != null:
				parent_node.remove_child(g)
			g.queue_free()
	_spawned_guests.clear()
	if _steam_fx != null and is_instance_valid(_steam_fx):
		_steam_fx.queue_free()
	_steam_fx = null


func _is_dialogue_busy() -> bool:
	var dlg_open: bool = DialogueBox.ref != null and DialogueBox.ref.is_open()
	var cs_open: bool = StoryManager.ref != null and StoryManager.ref.is_in_cutscene()
	return dlg_open or cs_open


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if _spawned_guests.is_empty() or _is_dialogue_busy():
		return
	_story_sync_accum += delta
	if _story_sync_accum >= STORY_SYNC_INTERVAL:
		_story_sync_accum = 0.0
		_check_story_sync(GameStateStore.ref)

	# Jalankan langkah-langkah skenario yang sedang aktif
	if not _skit_steps.is_empty():
		var next_step: Dictionary = _skit_steps[0]
		var wait_left: float = float(next_step["delay"]) - delta
		next_step["delay"] = wait_left
		if wait_left <= 0.0:
			_skit_steps.remove_at(0)
			_execute_skit_step(next_step)
		return

	_skit_cooldown -= delta
	if _skit_cooldown > 0.0:
		return

	_schedule_next_skit()
	_skit_cooldown = randf_range(4.2, 6.4)


func _execute_skit_step(step: Dictionary) -> void:
	var actor: NpcActor = step.get("actor", null) as NpcActor
	if actor == null or not is_instance_valid(actor):
		return
	if step.has("walk_to"):
		var wp: Vector2 = step["walk_to"] as Vector2
		var wf: String = str(step.get("walk_facing", "down"))
		actor.walk_tavern_to(wp, wf)
	var txt: String = str(step.get("text", ""))
	if not txt.is_empty():
		var emote: StringName = step.get("emote", &"") as StringName
		var dur: float = float(step.get("duration", 3.1))
		var pose: String = str(step.get("pose", ""))
		var face_pt: Vector2 = Vector2(INF, INF)
		var face_actor: NpcActor = step.get("face_actor", null) as NpcActor
		if face_actor != null and is_instance_valid(face_actor):
			face_pt = face_actor.global_position
		var sx: float = float(step.get("shift_x", 0.0))
		var sy: float = float(step.get("shift_y", -6.0))
		actor.say_tavern_line(txt, emote, dur, pose, face_pt, sx, sy)


func _schedule_next_skit() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var phase: StringName = _story_phase(gs)
	# Saat Bab 1B badai di inn atau objektif makan Hari 1 belum selesai, biarkan Bu Rina siap di konter
	if _is_day1_meal_objective(gs) or (_inn_kind == "inn" and phase == &"ch1b_storm"):
		_queue_rumor_skit()
		return

	# Rotasi alami: 0 = pesan makanan, 1 = rumor cerita, 2 = pesan minuman, 3 = rumor / sapaan kasir
	var kind: int = _skit_turn % 4
	_skit_turn += 1
	match kind:
		0:
			if not _queue_order_skit(true):
				_queue_rumor_skit()
		1:
			_queue_rumor_skit()
		2:
			if not _queue_order_skit(false):
				_queue_rumor_skit()
		_:
			if randf() < 0.72:
				_queue_rumor_skit()
			else:
				_queue_keeper_idle_skit()


func _pick_unique_index(size: int, last_idx: int) -> int:
	if size <= 1:
		return 0
	var idx: int = randi() % size
	if idx == last_idx:
		idx = (idx + 1) % size
	return idx


func _get_counter_guests() -> Array[NpcActor]:
	var res: Array[NpcActor] = []
	for g: NpcActor in _spawned_guests:
		if is_instance_valid(g) and str(_guest_roles.get(g, "")) == "counter":
			res.append(g)
	return res


func _get_table_pairs() -> Array[Array]:
	var pairs: Array[Array] = []
	var by_role: Dictionary = {}
	for g: NpcActor in _spawned_guests:
		if not is_instance_valid(g):
			continue
		var r: String = str(_guest_roles.get(g, ""))
		if not by_role.has(r):
			by_role[r] = []
		(by_role[r] as Array).append(g)
	for r_key: Variant in by_role.keys():
		var grp: Array = by_role[r_key] as Array
		if grp.size() >= 2:
			pairs.append([grp[0], grp[1]])
	if pairs.is_empty() and _spawned_guests.size() >= 2:
		pairs.append([_spawned_guests[0], _spawned_guests[1]])
	return pairs


func _keeper_service_pos(guest: NpcActor) -> Vector2:
	if _inn_kind == "inn":
		var gx: float = clampf(guest.position.x, 196.0, 276.0)
		return Vector2(gx, 86.0)
	return _keeper.position if _keeper != null else Vector2(150.0, 96.0)


func _queue_order_skit(is_food: bool) -> bool:
	if _keeper == null or not is_instance_valid(_keeper):
		return false
	var candidates: Array[NpcActor] = _get_counter_guests()
	if candidates.is_empty():
		candidates = _spawned_guests
	if candidates.is_empty():
		return false
	var guest: NpcActor = candidates[randi() % candidates.size()]
	var phase: StringName = _story_phase(GameStateStore.ref)
	var is_grief_inn: bool = _inn_kind == "inn" and phase == &"ch1_grief"
	var pool: Array[Dictionary] = GRIEF_ORDER_SKITS if is_grief_inn else (FOOD_ORDER_SKITS if is_food else DRINK_ORDER_SKITS)
	var idx: int = _pick_unique_index(pool.size(), _last_food_idx if is_food else _last_drink_idx)
	if is_food:
		_last_food_idx = idx
	else:
		_last_drink_idx = idx
	var skit: Dictionary = pool[idx]
	var serve_pos: Vector2 = _keeper_service_pos(guest)
	var prep_pos: Vector2 = Vector2(198.0, 86.0) if _inn_kind == "inn" else serve_pos

	# Langkah 1: Tamu memesan makanan/minuman & kasir bergerak ke kuali/dapur konter
	_skit_steps.append({
		"delay": 0.0,
		"actor": guest,
		"text": str(skit["ask"]),
		"emote": skit["ask_emote"] as StringName,
		"duration": 3.0,
		"pose": "talk_gesture" if is_grief_inn else "wave",
		"face_actor": _keeper,
		"shift_x": -10.0 if guest.position.x < 240.0 else 10.0,
		"shift_y": -6.0,
	})
	if _inn_kind == "inn":
		_skit_steps.append({
			"delay": 0.4,
			"actor": _keeper,
			"walk_to": prep_pos,
			"walk_facing": "down",
		})
	# Langkah 2: Kasir/pemilik melangkah ke depan tamu & menyajikan pesanan
	_skit_steps.append({
		"delay": 2.2,
		"actor": _keeper,
		"walk_to": serve_pos,
		"walk_facing": "down",
		"text": str(skit["reply"]),
		"emote": skit["reply_emote"] as StringName,
		"duration": 3.0,
		"pose": "give",
		"face_actor": guest,
		"shift_x": 0.0,
		"shift_y": -10.0,
	})
	# Langkah 3: Tamu menikmati pesanan & berterima kasih
	_skit_steps.append({
		"delay": 2.6,
		"actor": guest,
		"text": str(skit["thanks"]),
		"emote": skit["thanks_emote"] as StringName,
		"duration": 2.8,
		"pose": "eat" if is_food else "drink",
		"face_actor": _keeper,
		"shift_x": -10.0 if guest.position.x < 240.0 else 10.0,
		"shift_y": -6.0,
	})
	return true


func _rumor_pool_for_state(gs: GameStateStore) -> Array[Dictionary]:
	var phase: StringName = _story_phase(gs)
	var stage: int = gs.story_stage if gs != null else 0
	var swamp_ok: bool = _is_swamp_healed(gs)
	var pool: Array[Dictionary] = []

	if _inn_kind == "inn":
		match phase:
			&"day1":
				pool = INN_SKITS_DAY1.duplicate()
			&"ch1a_late":
				pool = INN_SKITS_CH1A_LATE.duplicate()
			&"ch1b_storm":
				pool = INN_SKITS_STORM.duplicate()
			&"ch1_grief":
				pool = INN_SKITS_GRIEF.duplicate()
				if stage == 11:
					for rs: Dictionary in INN_SKITS_GRIEF_RESCUED:
						pool.append(rs)
			_:
				pool = INN_SKITS_THREADS.duplicate()
				pool.append(INN_SKIT_SWAMP_HEALED if swamp_ok else INN_SKIT_SWAMP_DARK)
	else:
		match phase:
			&"day1":
				pool = KINN_SKITS_DAY1.duplicate()
			&"ch1a_late":
				pool = KINN_SKITS_CH1A_LATE.duplicate()
			&"ch1b_storm", &"ch1_grief":
				pool = KINN_SKITS_GRIEF.duplicate()
			_:
				pool = KINN_SKITS_THREADS.duplicate()
				pool.append(KINN_SKIT_SWAMP_HEALED if swamp_ok else KINN_SKIT_SWAMP_DARK)

	if not _is_solemn_inn_phase(phase) and gs != null:
		var dow: int = posmod(gs.day_of_week(), 7)
		var market_skits: Dictionary = MARKET_CYCLE_SKITS_INN if _inn_kind == "inn" else MARKET_CYCLE_SKITS_KINN
		if market_skits.has(dow):
			pool.append(market_skits[dow] as Dictionary)
		if gs.transport_sim != null:
			for i: int in WorldTransportSim.FLEET_ORDER.size():
				var fid: StringName = WorldTransportSim.FLEET_ORDER[i]
				if gs.transport_sim.get_fleet_status(fid) == &"disrupted" and DISRUPTED_FLEET_SKITS.has(fid):
					pool.append(DISRUPTED_FLEET_SKITS[fid] as Dictionary)
	return pool


func _queue_rumor_skit() -> void:
	var pairs: Array[Array] = _get_table_pairs()
	if pairs.is_empty():
		return
	var chosen_pair: Array = pairs[randi() % pairs.size()]
	var a: NpcActor = chosen_pair[0] as NpcActor
	var b: NpcActor = chosen_pair[1] as NpcActor
	if not is_instance_valid(a) or not is_instance_valid(b):
		return
	if randf() < 0.5:
		var tmp: NpcActor = a
		a = b
		b = tmp

	var gs: GameStateStore = GameStateStore.ref
	var phase: StringName = _story_phase(gs)
	var pool: Array[Dictionary] = _rumor_pool_for_state(gs)
	if pool.is_empty():
		return
	var idx: int = _pick_unique_index(pool.size(), _last_rumor_idx)
	_last_rumor_idx = idx
	var skit: Dictionary = pool[idx]
	var away_a: float = -12.0 if b.position.x >= a.position.x else 12.0
	var solemn: bool = phase == &"ch1_grief" or phase == &"ch1b_storm"
	var b_pose: String = "nod" if solemn else ("laugh" if randf() < 0.30 else "nod")

	_skit_steps.append({
		"delay": 0.0,
		"actor": a,
		"text": str(skit["a"]),
		"emote": skit["a_emote"] as StringName,
		"duration": 3.4,
		"pose": "talk_gesture",
		"face_actor": b,
		"shift_x": away_a,
		"shift_y": -6.0,
	})
	_skit_steps.append({
		"delay": 2.7,
		"actor": b,
		"text": str(skit["b"]),
		"emote": skit["b_emote"] as StringName,
		"duration": 3.3,
		"pose": b_pose,
		"face_actor": a,
		"shift_x": -away_a,
		"shift_y": -6.0,
	})


func _keeper_idle_lines_for_state(gs: GameStateStore) -> Array[String]:
	var phase: StringName = _story_phase(gs)
	if _inn_kind == "inn" and phase == &"ch1_grief":
		return KEEPER_GRIEF_LINES_INN
	if _inn_kind == "inn" and phase == &"ch1b_storm":
		return KEEPER_STORM_LINES_INN
	var base: Array[String] = KEEPER_IDLE_LINES_INN if _inn_kind == "inn" else KEEPER_IDLE_LINES_KINN
	if gs == null:
		return base
	var out: Array[String] = base.duplicate()
	var dow: int = posmod(gs.day_of_week(), 7)
	if MARKET_CYCLE_KEEPER_LINES.has(dow):
		out.append(str(MARKET_CYCLE_KEEPER_LINES[dow]))
	if gs.transport_sim != null:
		for i: int in WorldTransportSim.FLEET_ORDER.size():
			var fid: StringName = WorldTransportSim.FLEET_ORDER[i]
			if gs.transport_sim.get_fleet_status(fid) == &"disrupted" and DISRUPTED_FLEET_HINTS.has(fid):
				out.append(str(DISRUPTED_FLEET_HINTS[fid]))
	return out


func _queue_keeper_idle_skit() -> void:
	if _keeper == null or not is_instance_valid(_keeper):
		return
	var gs: GameStateStore = GameStateStore.ref
	var phase: StringName = _story_phase(gs)
	var lines: Array[String] = _keeper_idle_lines_for_state(gs)
	var emote: StringName = &"smile"
	var pose: String = "wave"
	if _inn_kind == "inn" and phase == &"ch1_grief":
		emote = &"heart"
		pose = "nod"
	elif _inn_kind == "inn" and phase == &"ch1b_storm":
		emote = &"alert"
		pose = "talk_gesture"

	var line: String = lines[randi() % lines.size()]
	var target_x: float = KEEPER_PATROL_XS[randi() % KEEPER_PATROL_XS.size()]
	if line.contains("terhadang") or line.contains("tertahan") or line.contains("Suar Pantai"):
		emote = &"alert"
		pose = "talk_gesture"
	elif line.contains("Hari Pasar"):
		emote = &"coin"
	_skit_steps.append({
		"delay": 0.0,
		"actor": _keeper,
		"walk_to": Vector2(target_x, 86.0) if _inn_kind == "inn" else _keeper.position,
		"walk_facing": "down",
		"text": line,
		"emote": emote,
		"duration": 3.1,
		"pose": pose,
		"shift_x": 0.0,
		"shift_y": -10.0,
	})

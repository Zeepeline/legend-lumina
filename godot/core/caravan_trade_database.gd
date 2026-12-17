class_name CaravanTradeDatabase
extends RefCounted
## Sistem Barter & Pertukaran Komoditas Kafilah Lintas Wilayah Benua Lumina.
## Menyelaraskan arus ekonomi 5 Desa (kayu/madu Desa Lumina, gandum Desa Pertanian, herba/rempah
## Desa Rempah, susu/wol/ternak Desa Ternak, ikan asap/garam Desa Pesisir), Padang Angin, Jalan Raya Lama,
## dan perkakas/logam Kota Lumina dengan kuota 1x per tawaran per hari + Lot Spesial Hari Pasar.

const REGIONAL_OFFERS: Dictionary = {
	&"village": [
		{
			"id": &"barter_vil_ore_hipot",
			"name_key": "barter_vil_ore_hipot_name",
			"desc": "Tukar bijih besi dan kulit buruan hutan selatan dengan ramuan pemulih untuk keperluan bengkel Pak Besi dan ronda Desa Lumina.",
			"cost_gold": 0,
			"give_items": {"ore": 2, "pelt": 1},
			"reward_gold": 22,
			"reward_items": {"hi_potion": 1},
			"icon_id": &"hi_potion",
		},
		{
			"id": &"barter_vil_honey_ether",
			"name_key": "barter_vil_honey_ether_name",
			"desc": "Madu bunga hutan selatan dicari peramu Desa Rempah dan pembeli kota; ditukar dengan eter pemulih tenaga sihir.",
			"cost_gold": 0,
			"give_items": {"honey": 2},
			"reward_gold": 22,
			"reward_items": {"ether": 1},
			"icon_id": &"ether",
		},
	],
	&"desa_pertanian": [
		{
			"id": &"barter_tani_veg_bread",
			"name_key": "Barter Gandum & Sayur Lumbung Barat",
			"desc": "Tukar hasil kebun segar dengan sekarung gandum dan roti hangat penggilingan Lumbung Barat milik Bu Prapti.",
			"cost_gold": 0,
			"give_items": {"carrot": 3, "cabbage": 2},
			"reward_gold": 0,
			"reward_items": {"bread_mila": 1, "wheat_sack": 1},
			"icon_id": &"bread_mila",
		},
		{
			"id": &"barter_tani_wood_gold",
			"name_key": "Pasokan Kayu & Paku Perbaikan Lumbung",
			"desc": "Kayu papan dan paku besi Kota Lumina dibutuhkan Bu Prapti untuk menambal atap lumbung, dibalas roti hangat serta karung gandum kering.",
			"cost_gold": 0,
			"give_items": {"wood": 2, "nails": 2},
			"reward_gold": 8,
			"reward_items": {"bread_mila": 2, "wheat_sack": 1},
			"icon_id": &"wood",
		},
		{
			"id": &"barter_tani_forage_stew",
			"name_key": "Ransum Sayur & Beri Tepian Rimba",
			"desc": "Wortel dan kol segar ladang barat dipadukan beri liar tepian rimba oleh dapur lumbung Bu Prapti menjadi roti hangat serta ramuan bekal.",
			"cost_gold": 0,
			"give_items": {"carrot": 2, "cabbage": 2, "wild_berry": 1},
			"reward_gold": 0,
			"reward_items": {"bread_mila": 2, "potion": 1},
			"icon_id": &"wild_berry",
		},
	],
	&"desa_rempah": [
		{
			"id": &"barter_rempah_moss_tonic",
			"name_key": "Racikan Penawar & Sari Lumut Nimas",
			"desc": "Spora lumut sehat dan inti embun diramu Nimas menjadi tonik pemulih serta penawar racun tanpa harga cekik makelar kota.",
			"cost_gold": 0,
			"give_items": {"moss_spore": 2, "dewdrop_core": 1},
			"reward_gold": 20,
			"reward_items": {"dew_moss_tonic": 1, "antidote": 1},
			"icon_id": &"dew_moss_tonic",
		},
		{
			"id": &"barter_rempah_honey_ether",
			"name_key": "Tukar Madu & Jeli Kebun Rempah",
			"desc": "Madu dan jeli pengikat ramuan dibutuhkan rak pengering Desa Rempah untuk menjaga pasokan herba serta eter murah bagi warga.",
			"cost_gold": 0,
			"give_items": {"honey": 1, "jelly": 2},
			"reward_gold": 16,
			"reward_items": {"ether": 1, "herb": 1},
			"icon_id": &"ether",
		},
		{
			"id": &"barter_rempah_pine_elixir",
			"name_key": "Sulih Eter Pinus & Mint Sungai",
			"desc": "Daun herba kebun berundak, mint segar tepian sungai, dan kacang pinus dataran tinggi disuling Nimas menjadi dua botol eter jernih.",
			"cost_gold": 0,
			"give_items": {"herb": 1, "river_mint": 1, "pine_cone_nut": 1},
			"reward_gold": 6,
			"reward_items": {"ether": 2},
			"icon_id": &"pine_cone_nut",
		},
	],
	&"desa_ternak": [
		{
			"id": &"barter_ternak_fiber_gold",
			"name_key": "Barter Wol, Susu & Kulit Kandang Timur",
			"desc": "Serat halus dan kulit tebal dipakai Juragan Mahesa menambal pelana serta selimut kuda kafilah jalur timur, ditukar wol hangat dan ramuan.",
			"cost_gold": 0,
			"give_items": {"cloud_fiber": 2, "pelt": 1},
			"reward_gold": 36,
			"reward_items": {"wool_fleece": 1, "hi_potion": 1},
			"icon_id": &"cloud_fiber",
		},
		{
			"id": &"barter_ternak_veg_oil",
			"name_key": "Pakan Segar & Besi Tapal Kafilah",
			"desc": "Sayur pakan dan bijih besi tapal kuda ditukar dengan minyak bilah serta roti bekal perjalanan dari pos kandang timur.",
			"cost_gold": 0,
			"give_items": {"cabbage": 2, "ore": 1},
			"reward_gold": 4,
			"reward_items": {"fire_blade_oil": 1, "bread_mila": 1},
			"icon_id": &"fire_blade_oil",
		},
		{
			"id": &"barter_ternak_mushroom_oil",
			"name_key": "Salep Pelana & Minyak Jamur Rimba",
			"desc": "Gumpalan wol, kol pakan, dan jamur hutan diolah pos kandang Juragan Mahesa menjadi minyak bilah penghangat serta ramuan pemulih pengawal.",
			"cost_gold": 0,
			"give_items": {"wool_fleece": 1, "cabbage": 1, "forest_mushroom": 2},
			"reward_gold": 0,
			"reward_items": {"fire_blade_oil": 1, "potion": 2},
			"icon_id": &"forest_mushroom",
		},
	],
	&"desa_pesisir": [
		{
			"id": &"barter_pesisir_fish_gold",
			"name_key": "Barter Ikan Asap & Garam Dermaga Teluk",
			"desc": "Ikan segar dan pasir halus untuk tungku penggaraman ditukar dengan ikan asap awetan khas dermaga Nahkoda Pandu.",
			"cost_gold": 0,
			"give_items": {"fish": 2, "fine_sand": 1},
			"reward_gold": 10,
			"reward_items": {"grilled_fish": 1},
			"icon_id": &"grilled_fish",
		},
		{
			"id": &"barter_pesisir_boat_kit",
			"name_key": "Kayu Tambal Perahu & Paku Dermaga",
			"desc": "Kayu perbaikan lambung dan paku besi membantu nelayan Desa Pesisir merawat perahu, dibalas garam teluk serta ikan asap dermaga.",
			"cost_gold": 0,
			"give_items": {"wood": 4, "nails": 4},
			"reward_gold": 2,
			"reward_items": {"sea_salt": 1, "grilled_fish": 1},
			"icon_id": &"nails",
		},
		{
			"id": &"barter_pesisir_clam_glass",
			"name_key": "Kaca Suar Pasir & Kerang Teluk",
			"desc": "Pasir kuarsa halus dan cangkang kerang teluk dipakai juru suar dermaga Nahkoda Pandu merawat lensa Suar Pantai, ditukar pecahan kristal serta roti bekal.",
			"cost_gold": 0,
			"give_items": {"fine_sand": 2, "coastal_clam": 2},
			"reward_gold": 0,
			"reward_items": {"shard": 1, "bread_mila": 1},
			"icon_id": &"coastal_clam",
		},
	],
	&"meadow": [
		{
			"id": &"barter_mdw_fish_bread",
			"name_key": "barter_mdw_fish_bread_name",
			"desc": "Ikan segar dari jalur sungai dan pesisir ditukar dengan roti gandum hangat kincir Padang Angin Pak Joko serta uang saku jalan.",
			"cost_gold": 0,
			"give_items": {"fish": 2},
			"reward_gold": 6,
			"reward_items": {"bread_mila": 2},
			"icon_id": &"bread_mila",
		},
		{
			"id": &"barter_mdw_tusk_gold",
			"name_key": "barter_mdw_tusk_gold_name",
			"desc": "Taring dan kulit buruan Padang Angin dibeli kafilah jalur timur yang melintas menuju kandang Desa Ternak.",
			"cost_gold": 0,
			"give_items": {"tusk": 2, "pelt": 1},
			"reward_gold": 55,
			"reward_items": {"bread_mila": 1},
			"icon_id": &"bread_mila",
		},
	],
	&"road": [
		{
			"id": &"barter_rd_bread_ether",
			"name_key": "barter_rd_bread_ether_name",
			"desc": "Roti gandum kiriman Desa Pertanian dan Padang Angin menjadi bekal utama pengawal kafilah sepanjang Jalan Raya Lama.",
			"cost_gold": 0,
			"give_items": {"bread_mila": 2},
			"reward_gold": 12,
			"reward_items": {"ether": 1},
			"icon_id": &"ether",
		},
		{
			"id": &"barter_rd_jelly_shard",
			"name_key": "barter_rd_jelly_shard_name",
			"desc": "Jeli dan taring buruan ditukar dengan satu serpihan kristal resmi sitaan pos jalan raya yang telah dicatat petugas.",
			"cost_gold": 0,
			"give_items": {"jelly": 3, "tusk": 1},
			"reward_gold": 0,
			"reward_items": {"shard": 1},
			"icon_id": &"shard",
		},
		{
			"id": &"barter_rd_ember_extract",
			"name_key": "barter_rd_ember_extract_name",
			"desc": "Campuran jeli dan bijih besi disuling di pos persinggahan menjadi gel bara untuk menghangatkan perjalanan ke utara.",
			"cost_gold": 0,
			"give_items": {"jelly": 2, "ore": 1},
			"reward_gold": 12,
			"reward_items": {"ember_gel": 1},
			"icon_id": &"ember_gel",
		},
	],
	&"kgate": [
		{
			"id": &"barter_city_gfish_gold",
			"name_key": "barter_city_gfish_gold_name",
			"desc": "Ikan asap pesisir dan madu desa laris diborong dapur garnisun Gerbang Seribu Lentera serta anggota Balai Pemburu.",
			"cost_gold": 0,
			"give_items": {"grilled_fish": 2, "honey": 1},
			"reward_gold": 80,
			"reward_items": {},
			"icon_id": &"grilled_fish",
		},
		{
			"id": &"barter_city_ore_shard",
			"name_key": "barter_city_ore_shard_name",
			"desc": "Bijih tambang dan taring monster diserahkan ke bengkel Perakit Lingga di Gerbang Kota demi bahan tempa perkakas dan bilah.",
			"cost_gold": 0,
			"give_items": {"ore": 3, "tusk": 1},
			"reward_gold": 20,
			"reward_items": {"shard": 1},
			"icon_id": &"shard",
		},
		{
			"id": &"barter_city_ember_bounty",
			"name_key": "barter_city_ember_bounty_name",
			"desc": "Gel bara dari mulut Gua Batu ditukar dengan ramuan besar untuk tim pengintai Balai Pemburu di rute dingin.",
			"cost_gold": 0,
			"give_items": {"ember_gel": 2},
			"reward_gold": 20,
			"reward_items": {"hi_potion": 1},
			"icon_id": &"hi_potion",
		},
	],
	&"kpasar": [
		{
			"id": &"barter_mkt_gfish_gold",
			"name_key": "barter_city_gfish_gold_name",
			"desc": "Setoran ikan asap Desa Pesisir dan madu hutan selatan bernilai tinggi di lapak kuliner Distrik Pasar Kota Lumina.",
			"cost_gold": 0,
			"give_items": {"grilled_fish": 2, "honey": 1},
			"reward_gold": 84,
			"reward_items": {},
			"icon_id": &"grilled_fish",
		},
		{
			"id": &"barter_mkt_ore_shard",
			"name_key": "barter_city_ore_shard_name",
			"desc": "Kontrak logam bengkel Kota Lumina yang memasok perkakas desa, baja tempa, dan pecahan kristal terdata di Pasar Raya.",
			"cost_gold": 0,
			"give_items": {"ore": 3, "tusk": 1},
			"reward_gold": 25,
			"reward_items": {"shard": 1},
			"icon_id": &"shard",
		},
		{
			"id": &"barter_mkt_ember_bounty",
			"name_key": "barter_city_ember_bounty_name",
			"desc": "Stok gel bara untuk tungku bengkel Kota Lumina dan rombongan niaga yang menembus celah Pegunungan Tulang Naga.",
			"cost_gold": 0,
			"give_items": {"ember_gel": 2},
			"reward_gold": 25,
			"reward_items": {"hi_potion": 1},
			"icon_id": &"hi_potion",
		},
		{
			"id": &"barter_mkt_city_tools",
			"name_key": "Paket Perkakas & Paku Bengkel Kota",
			"desc": "Perkakas tempa dan paku besi produksi bengkel Kota Lumina untuk memperbaiki lumbung Desa Pertanian, kandang Desa Ternak, dan perahu Desa Pesisir.",
			"cost_gold": 0,
			"give_items": {"ore": 2, "wood": 1},
			"reward_gold": 20,
			"reward_items": {"nails": 3},
			"icon_id": &"nails",
		},
	],
	&"ibu_kota": [
		{
			"id": &"barter_capital_wool_steel",
			"name_key": "Kontrak Wol & Bijih Bengkel Istana",
			"desc": "Gudang logistik Ibu Kota menukar wol hangat Desa Ternak dan bijih besi dengan dana perbendaharaan serta ramuan besar bagi pengawal.",
			"cost_gold": 0,
			"give_items": {"wool_fleece": 2, "ore": 1},
			"reward_gold": 21,
			"reward_items": {"hi_potion": 1},
			"icon_id": &"hi_potion",
		},
		{
			"id": &"barter_capital_grain_ether",
			"name_key": "Setoran Gandum & Garam Perbendaharaan",
			"desc": "Karung gandum Lumbung Barat dan garam teluk Desa Pesisir ditebus perbendaharaan Bendahara Dananjaya dengan emas serta eter resmi.",
			"cost_gold": 0,
			"give_items": {"wheat_sack": 2, "sea_salt": 1},
			"reward_gold": 12,
			"reward_items": {"ether": 1},
			"icon_id": &"ether",
		},
	],
}

const MARKET_DAY_SPECIAL: Dictionary = {
	"id": &"barter_market_day_special",
	"name_key": "barter_market_special_name",
	"desc": "Lot gabungan Hari Pasar hasil iuran kafilah lima desa dan bengkel Kota Lumina: bekal tempur lengkap plus satu serpihan kristal resmi.",
	"cost_gold": 85,
	"give_items": {"ore": 1},
	"reward_gold": 0,
	"reward_items": {"shard": 1, "hi_potion": 1},
	"icon_id": &"shard",
}

const REGION_TRADE_SUMMARIES: Dictionary = {
	&"village": "Desa Lumina memasok kayu hutan selatan, madu, dan hasil kebun, serta sangat bergantung pada gerobak garam dan perkakas kota.",
	&"desa_pertanian": "Lumbung Barat Desa Pertanian pimpinan Bu Prapti adalah tulang punggung gandum benua yang juga mengirim pasokan senyap ke Kota Bawah.",
	&"desa_rempah": "Kebun berundak Desa Rempah milik Nimas mengolah herba, rempah, dan sari lumut sehat untuk ramuan warga desa.",
	&"desa_ternak": "Kandang dan Kafilah Timur Desa Ternak pimpinan Juragan Mahesa memasok susu, wol hangat, kulit pelana, dan kuda beban.",
	&"desa_pesisir": "Dermaga Teluk Desa Pesisir pimpinan Nahkoda Pandu menghasilkan kakap asap dan garam laut yang ditukar kayu perahu serta beras darat.",
	&"meadow": "Kincir angin Pak Joko di Padang Angin menggiling gandum sabana dan menjadi simpul pertemuan kafilah barat-timur.",
	&"road": "Jalan Raya Lama menyatukan rombongan niaga lima desa menuju Gerbang Seribu Lentera Kota Lumina.",
	&"kgate": "Gerbang Kota Lumina memeriksa peti niaga dan memasok perlengkapan Balai Pemburu Tapak Senja.",
	&"kpasar": "Distrik Pasar Kota Lumina mengolah logam menjadi perkakas desa sekaligus menjadi pusat gudang Serikat Dagang dan Balai Lelang.",
	&"ibu_kota": "Ibu Kota Kerajaan menghimpun gandum, garam, wol, dan logam benua melalui gudang logistik timur serta perbendaharaan Bendahara Dananjaya.",
}


const BARTER_FLAG_PREFIX: String = "caravan_barter_"

const BRANCH_BULLETIN_ORDER: PackedStringArray = [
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

const BRANCH_TRADE_BULLETINS: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		"default": "Audit pajak Istana atas Lumbung Barat meringankan beban gerobak gandum Desa Pertanian, tetapi antrean pemeriksaan surat jalan di Gerbang Kota sempat menahan arus bongkar muat ke Pasar Lumina dan Kota Bawah.",
		"regions": {
			&"desa_pertanian": "Penangguhan denda pajak Istana membuat Lumbung Barat Desa Pertanian leluasa menyisihkan stok kayu dan paku perbaikan lumbung sebelum memberangkatkan kafilah gandum.",
			&"meadow": "Pelataran kincir Padang Angin Pak Joko menampung antrean gerobak gandum dari barat yang menunggu giliran pemeriksaan surat jalan menuju Kota Lumina.",
			&"kgate": "Petugas Gerbang Kota memeriksa segel karung gandum dan berkas cukai satu per satu selama audit Istana berlangsung sehingga ritme masuk gerobak melambat.",
			&"kpasar": "Audit pajak Istana memaksa gudang Serikat Dagang di Pasar Lumina membuka catatan timbangan gandum; pasokan tepung sempat tersendat tiga hari sebelum berangsur normal.",
			&"kbawah": "Pengawasan gerbang selama audit pajak Istana menahan jalur kiriman gandum informal ke lorong Kota Bawah sampai kepastian jatah resmi tiba.",
			&"ibu_kota": "Perbendaharaan Ibu Kota menahan potongan cukai lama Lumbung Barat sambil mencocokkan laporan timbangan karung gandum dari jalur barat.",
		},
	},
	"bm1_kuota_kompromi_aktif": {
		"default": "Kuota kompromi Dewan dan Serikat menjaga arus karung gandum dari Lumbung Barat menuju Pasar Lumina tetap teratur, meski margin angkut petani tetap sempit dan pungutan lapak Serikat masih utuh.",
		"regions": {
			&"desa_pertanian": "Lumbung Barat Desa Pertanian memenuhi kuota kompromi gandum tepat waktu agar denda dicabut, tetapi sisa kas petani masih tipis untuk membeli perkakas bengkel kota.",
			&"kpasar": "Kesepakatan kuota Wakil Dewan Widya dan Saudagar Prawira menstabilkan harga tepung di Pasar Lumina, sementara pungutan pajak Serikat atas pedagang luar tetap berjalan penuh.",
			&"kpermukiman": "Distribusi roti dan karung gandum di Distrik Permukiman stabil di bawah kuota kompromi Dewan sehingga warga tidak lagi berebut pasokan pagi.",
			&"kbawah": "Dapur Umum Kota Bawah menerima jatah tepung tetap dari kuota kompromi kota, namun warga lorong selatan masih merasakan mahalnya harga eceran lapak pasar.",
			&"road": "Iring-iringan gerobak gandum melintasi Jalan Raya Lama mengikuti jadwal angkut mingguan yang disepakati Dewan dan Serikat.",
		},
	},
	"bm1_jalur_pangan_terbuka": {
		"default": "Jalur pangan langsung dari Lumbung Barat mengalirkan gandum ke Dapur Umum Kota Bawah, sementara Serikat memperketat pungutan dan razia surat muat di Pasar Lumina.",
		"regions": {
			&"desa_pertanian": "Kafilah Lumbung Barat Desa Pertanian membagi karung gandum langsung ke lorong Kota Bawah bersama Bu Prapti dan Kang Jati dengan pengawalan bergilir.",
			&"kbawah": "Karung gandum Lumbung Barat kini masuk langsung ke Dapur Umum Kota Bawah tanpa potong gudang Serikat, meredakan antrean warga sejak subuh.",
			&"kpasar": "Saudagar Prawira memperketat pajak Serikat dan razia surat muat di Pasar Lumina menyusul berkurangnya setoran gandum Lumbung Barat ke gudang pusat.",
			&"kgate": "Pemeriksaan muatan karung dari barat di Gerbang Kota jauh lebih ketat sehingga kusir gerobak perlu memperhitungkan waktu singgah lebih panjang.",
			&"road": "Rombongan pangan di Jalan Raya Lama memecah jadwal keberangkatan agar kiriman gandum tetap lancar di tengah pemeriksaan razia pajak.",
		},
	},
	"bm2_kontrak_galih_aktif": {
		"default": "Kontrak pasokan terbatas Galih memulihkan stok garam dan perkakas di kios desa serta menyelamatkan kuda beban Desa Ternak, walau kusir mewaspadai pengumpul liar di pinggir hutan.",
		"regions": {
			&"village": "Kios Bu Sari dan bengkel Desa Lumina kembali menerima kiriman garam serta paku tepat waktu lewat kontrak terbatas Galih tanpa lonjakan harga.",
			&"desa_ternak": "Kandang kuda beban Juragan Mahesa di Desa Ternak luput dari penyitaan sehingga kafilah timur tetap penuh mengangkut wol dan kulit pelana.",
			&"road": "Arus kafilah Desa Lumina dan Desa Ternak di Jalan Raya Lama kembali lancar, tetapi kusir dilarang menepi di pinggir rimba karena maraknya pengumpul liar.",
			&"kpasar": "Pasokan wol dan perkakas desa masuk normal ke Pasar Lumina melalui kontrak resmi Galih yang tercatat di loket kafilah.",
		},
	},
	"bm2_jalur_tikus_disegel": {
		"default": "Penyegelan jalan tikus timur oleh Kapten Bratasena mengamankan jalur utama kafilah dari penyelundup, namun audit kuda di Desa Ternak dan denda Galih sempat menahan stok awal.",
		"regions": {
			&"desa_ternak": "Kandang kuda dan gerobak Desa Ternak menjalani audit surat jalan berlapis usai jalan tikus disegel; pasokan garam pakan dan kiriman wol sempat melambat.",
			&"village": "Denda makelar yang ditanggung Galih membuat modal belanja kios Desa Lumina menyempit sementara hingga putaran kafilah pekan berikutnya tiba.",
			&"road": "Jalan Raya Lama jauh lebih aman bagi rombongan niaga sejak jalur gelap koridor timur ditutup dan pemeriksaan Kapten Bratasena berjalan penuh.",
			&"kgate": "Bongkar muat peti di Gerbang Kota berlangsung lebih tertib karena seluruh gerobak timur kini wajib melewati jalur resmi berlentera.",
			&"kpasar": "Terputusnya peti gelap dari timur mengalihkan permintaan ke komoditas legal di Pasar Lumina meski sebagian makelar masih mempertahankan pungutan gudang.",
		},
	},
	"bm2_peti_bertanda_dilacak": {
		"default": "Pelacakan peti bertanda lumut membongkar kuota bayangan hingga Ibu Kota, menggoyahkan jaringan makelar Pasar Lumina namun memicu ketegangan bagi kuli bongkar muat.",
		"regions": {
			&"kpasar": "Terbongkarnya kuota bayangan mengguncang wibawa gudang makelar di Pasar Lumina, tetapi preman bayaran Serikat membuat kuli pasar dan kusir ekstra waspada saat bongkar muat.",
			&"ibu_kota": "Neraca logistik Bendahara Dananjaya di Ibu Kota mendapat sorotan ketat setelah jejak peti gelap terungkap; pengadaan wol dan bijih istana dicatat ulang.",
			&"desa_ternak": "Juragan Mahesa mencatat gerobak malam tak berbendera berkurang di sekitar Desa Ternak sejak pelacakan peti gelap menyentuh meja pejabat Ibu Kota.",
			&"kakademi": "Pengiriman sampel resmi ke Akademi Cahaya kini diangkut dengan segel terdata agar tidak lagi terselip di antara peti niaga gelap.",
			&"kgate": "Petugas Gerbang Kota menambah pencatatan nomor peti pada setiap kafilah yang melintas menuju Pasar Lumina dan Ibu Kota.",
		},
	},
	"bm3_ekologi_pulih_keras": {
		"default": "Penertiban panen liar memulihkan stok herba Desa Rempah dan tangkapan ikan Desa Pesisir lebih cepat, namun makelar memutus pasokan botol kaca serta menipiskan kayu perahu.",
		"regions": {
			&"desa_rempah": "Kebun berundak Nimas di Desa Rempah mulai pulih dengan pasokan herba sehat, tetapi putusnya kiriman botol kaca memaksa peramu mengumpulkan ulang botol bekas warga.",
			&"desa_pesisir": "Perairan Teluk Desa Pesisir berangsur jernih dan hasil garam serta kakap asap membaik, namun penutupan palang dermaga selatan membuat stok kayu tambal perahu menipis.",
			&"kakademi": "Ruang racik Akademi Cahaya merasakan kelangkaan botol kaca dan obat impor timur meski mutu sampel lumut lumen dari Desa Rempah meningkat.",
			&"kpasar": "Harga ramuan botol kaca dan perkakas baja impor di Pasar Lumina naik akibat balasan makelar, sementara herba segar dan ikan asap lokal kembali mudah didapat.",
			&"ibu_kota": "Gudang Ibu Kota menahan jatah baja halus dan obat timur menyusul penutupan tegas pengapalan kristal di pelabuhan selatan.",
		},
	},
	"bm3_manifes_timur_terbuka": {
		"default": "Terbukanya manifes Benua Timur dan bocornya gudang Serikat meringankan tekanan pajak Pasar Lumina serta menghadirkan kayu perahu dan obat di Desa Pesisir, walau pemulihan lereng rempah melambat.",
		"regions": {
			&"desa_pesisir": "Kayu tambal perahu dan kiriman obat untuk Perawat Kenanga tiba di Dermaga Desa Pesisir bersama Nahkoda Pandu; perdagangan garam dan ikan asap ramai meski pelabuhan dijaga ketat.",
			&"kpasar": "Terbongkarnya gudang penimbunan Serikat Dagang melemahkan cengkeraman pajak Serikat di Pasar Lumina dan mendorong stok pangan yang sempat ditahan keluar ke lapak.",
			&"desa_rempah": "Pasokan botol kaca ke Desa Rempah tetap mengalir, tetapi pemulihan lumut lumen dan herba lereng Nimas berjalan lebih lambat sehingga giliran petik tetap dibatasi.",
			&"kakademi": "Kafilah pelabuhan mengantar salinan manifes Benua Timur ke Akademi Cahaya untuk dicocokkan peneliti bersama laporan stok obat lapangan.",
			&"ibu_kota": "Pertukaran garam, kayu perahu, dan obat timur bersama utusan Duta Soraya tetap berjalan di Ibu Kota sementara Serikat terpaksa membuka sebagian pembukuan gudangnya.",
		},
	},
	"bm_nota_widya_diam": {
		"default": "Subsidi tepung dan gaji pos Gerbang Kota cair sesuai nota Wakil Dewan Widya sehingga arus kafilah harian lancar, walau kusir berbisik soal satu peti kristal bercap kuningan yang lolos tanpa pemeriksaan.",
		"regions": {
			&"kgate": "Pos Gerbang Kota berjalan normal dengan gaji regu terjamin, namun daftar muatan jalur cepat bercap kuningan kembali menjadi perhatian para kusir.",
			&"kpasar": "Subsidi gandum Balai Dewan menahan lonjakan harga tepung di Pasar Lumina, sehingga gerobak komoditas desa dapat membongkar muatan tanpa hambatan.",
			&"kpermukiman": "Pengiriman pangan ke Distrik Permukiman aman berkat pencairan subsidi Dewan meski rapat di balik pintu tertutup masih membahas nota kuningan.",
		},
	},
	"bm_nota_bratasena_buka": {
		"default": "Pembongkaran peti gelap bercap kuningan oleh Kapten Bratasena memulihkan keadilan antrean di Gerbang Kota, tetapi pembekuan pinjaman darurat Serikat menahan tempo pembayaran sejumlah lapak pasar.",
		"regions": {
			&"kgate": "Antrean gerobak di Gerbang Kota kini diperiksa setara tanpa hak istimewa cap kuningan setelah penyitaan terbuka Kapten Bratasena.",
			&"kpasar": "Saudagar Prawira membekukan pinjaman darurat Balai Dewan sehingga sebagian pedagang besar di Pasar Lumina memilih transaksi tunai langsung dengan kafilah desa.",
			&"ibu_kota": "Kabar penyitaan peti gelap di gerbang Kota Lumina mendorong pemeriksaan ulang daftar muatan resmi yang masuk ke gudang logistik Ibu Kota.",
		},
	},
	"bm_buku_publikasi_terbuka": {
		"default": "Publikasi terbuka buku data tandingan Kinanti dan Pangeran Cakra sempat memicu borong minyak lampu dan garam di Pasar Lumina, namun kini jalur dagang dan pertukaran catatan Benua Timur berjalan jujur.",
		"regions": {
			&"kpasar": "Sempat terjadi antrean belanja garam dan minyak lampu usai publikasi buku data paku segel, tetapi kafilah lima desa cepat menstabilkan pasokan Pasar Lumina.",
			&"kakademi": "Kiriman buku salinan dan sampel resmi menuju Akademi Cahaya meningkat setelah pertukaran catatan terbuka dengan utusan Benua Timur berjalan.",
			&"desa_pesisir": "Pelabuhan Desa Pesisir mencatat meningkatnya permintaan garam dan pengiriman catatan cuaca bagi kapal niaga yang melintas ke timur.",
		},
	},
	"bm_buku_protokol_terkendali": {
		"default": "Protokol terkendali Rektor Seno dan Ratu Wali Nirmala menjaga harga serta arus kafilah antarwilayah tetap tenang tanpa kepanikan, sementara riset gabungan Akademi dan Benua Timur berlangsung senyap.",
		"regions": {
			&"kpasar": "Lapak Pasar Lumina beroperasi stabil tanpa gejolak beli panik karena hasil riset Akademi dan Istana dijaga ketat dalam protokol tertutup.",
			&"ibu_kota": "Gudang logistik Ibu Kota menyalurkan kiriman riset tertutup antara Akademi Cahaya dan delegasi Duta Soraya tanpa mengganggu jadwal kafilah umum.",
			&"kbawah": "Kafilah pasokan harian Kota Bawah tetap lancar, namun pekerja lorong selatan lebih sering melihat Kinanti memeriksa lentera pos bersama Kang Jati.",
		},
	},
	"bm_sendaru_reformasi_cakra": {
		"default": "Reformasi wajib militer sukarela Pangeran Cakra membuat kusir muda lima desa tenang menggerakkan kafilah pangan, meski pengawalan di jalan utara menuju Benteng Sendaru butuh kewaspadaan ekstra.",
		"regions": {
			&"ibu_kota": "Audit transparan anggaran barak Pangeran Cakra merapikan pembayaran kontrak wol dan gandum bagi kafilah yang memasok Ibu Kota.",
			&"desa_pertanian": "Petani muda Desa Pertanian tidak lagi terancam tarik paksa sehingga panen dan pengiriman karung gandum ke jalur timur tetap penuh tenaga.",
			&"desa_ternak": "Kandang Juragan Mahesa dapat memutar seluruh kusir kawakannya untuk jalur dagang, sembari mengatur iringan berpasangan di ruas utara yang lebih sepi.",
		},
	},
	"bm_sendaru_pasokan_gandewa": {
		"default": "Pengamanan pasokan cepat Panglima Agung Gandewa memperkokoh patroli Garda Surya di jalur utara dan Benteng Sendaru, namun setoran ransum serta pungutan cukai desa ikut menekan modal kafilah.",
		"regions": {
			&"ibu_kota": "Gudang logistik Ibu Kota penuh oleh kiriman wol, besi, dan gandum prioritas untuk Benteng Sendaru dengan pengawalan ketat Garda Surya.",
			&"road": "Jalan Raya Lama dipadati rombongan logistik barak di bawah kawalan prajurit; jalanan aman dari bandit namun antrean pos pemeriksaan lebih panjang.",
			&"desa_pertanian": "Setoran ransum cepat untuk Benteng Sendaru menguras cadangan gerobak Desa Pertanian sehingga petani menghemat biaya perbaikan perkakas.",
		},
	},
	"bm_balai_mandiri_koperasi": {
		"default": "Koperasi iuran lima desa dan kafilah menjaga Balai Pemburu Tapak Senja tetap bebas mengawal jalur desa dari gangguan monster, walau pengadaan baja serta perbaikan senjata di bengkel Balai berjalan amat hemat.",
		"regions": {
			&"kgate": "Pos Balai di Gerbang Kota mencatat setoran iuran koperasi kafilah dari lima desa; kontrak pengawalan gerobak rakyat lancar, namun rak baja Perakit Lingga terlihat tipis.",
			&"village": "Warga Desa Lumina menyisihkan sebagian hasil kayu dan madu untuk kas koperasi Balai agar panggilan bahaya di pinggir hutan selatan selalu direspons cepat.",
			&"desa_pertanian": "Bu Prapti dan petani Lumbung Barat rutin menyumbang sebagian hasil gandum ke koperasi Balai sebagai jaminan kawal bagi gerobak panen.",
			&"desa_ternak": "Juragan Mahesa meneken kesepakatan iuran koperasi kafilah bersama Ketua Baskara sehingga gerobak ternak timur diprioritaskan pemburu saat melintasi padang rawan.",
			&"road": "Pengawal Balai Tapak Senja kerap terlihat mendampingi rombongan kecil di Jalan Raya Lama dengan zirah tambalan yang dirawat hemat.",
			&"kpasar": "Bengkel logam Pasar Lumina menerima pesanan tambal senjata satuan dari Balai karena kas koperasi desa belum sanggup membeli baja tempa baru secara borongan.",
		},
	},
	"bm_balai_piagam_garnisun": {
		"default": "Piagam Garnisun mengamankan kiriman baja, gaji, dan barak Balai Pemburu Tapak Senja di jalur utama, namun prioritas pos perbatasan membuat kafilah desa terpencil sering menunggu giliran kawal lebih lama.",
		"regions": {
			&"kgate": "Gerbang Kota ramai oleh pengiriman peti baja dan surat tugas bersama Kapten Bratasena untuk Balai Tapak Senja, sementara surat aduan desa pinggiran menumpuk di meja Juru Kontrak Tantri.",
			&"village": "Kusir kecil dari Desa Lumina mengeluh jadwal kawal Balai kini lebih sering tertahan ke pos perbatasan, meski gerobak resmi menuju kota terasa lebih tertib.",
			&"road": "Jalan Raya Lama dan jalur utama menuju utara dijaga terpadu oleh regu Garnisun bersama pemburu berpiagam lengkap berbaja baru.",
			&"kpasar": "Pasokan perlengkapan bengkel Pasar Lumina ke Balai meningkat pesat berkat dana Piagam Garnisun, tetapi pedagang kecil desa selatan harus menyewa pengawal sendiri di luar jalur utama.",
			&"ibu_kota": "Gudang logistik Ibu Kota menambahkan alokasi baja dan ransum rutin bagi Balai Tapak Senja atas rekomendasi Panglima Agung Gandewa untuk memperkuat pos perbatasan.",
		},
	},
	"bm_kuil_rawat_warga": {
		"default": "Panduan perawatan lentera dari Pendeta Elian dan Pertapa Sura memungkinkan lima desa merawat tiang pelita jalurnya secara mandiri, namun Katedral memperingatkan munculnya pemburu liar yang mengincar serpihan longgar di rute sepi.",
		"regions": {
			&"village": "Perajin Desa Lumina dan bengkel Pak Besi kini merawat sendiri pelita tepi jalan tanpa menunggu kurir kota, sembari menjaga kotak cadangan serpihan dari orang asing.",
			&"desa_rempah": "Nimas memadukan panduan perawatan Pendeta Elian dengan lumut lumen lereng agar pelita jalur rempah tetap hangat bagi kafilah sore.",
			&"road": "Lentera batu di sepanjang Jalan Raya Lama menyala lebih rata berkat giliran rawat perajin desa, meski kusir diminta melapor bila melihat pengumpul gelap mengutak-atik tiang lampu.",
			&"kpasar": "Lapak minyak lampu dan kawat kuningan Pasar Lumina ramai dibeli utusan perajin lima desa, sementara utusan Katedral memeriksa surat asal serpihan di gerbang.",
		},
	},
	"bm_kuil_jaga_katedral": {
		"default": "Pemusatan stok serpihan dan perawatan lentera di bawah Katedral Uskup Vaelen serta Akademi Rektor Seno menjaga nyala Kota Lumina stabil dan aman dari penjarah, tetapi kafilah desa luar harus menunggu jadwal kuota resmi kota.",
		"regions": {
			&"kgate": "Gerbang Seribu Lentera berpendar stabil sepanjang malam berkat pasokan serpihan terpusat dari gudang Katedral dan kalibrasi Akademi Cahaya.",
			&"village": "Desa Lumina dan jalur barat harus menanti kiriman kuota perawatan lentera dari Katedral yang hanya tiba sepekan sekali bersama rombongan kawal.",
			&"road": "Kurir bersegel Katedral dan Akademi melintas bergiliran di Jalan Raya Lama mengganti serpihan lentera resmi, menekan pencurian namun membuat pos desa pinggiran menunggu giliran.",
			&"kpasar": "Kestabilan lentera Pasar Raya dan Distrik Permukiman memperlancar bongkar muat senja, sementara pedagang desa mengeluh tidak lagi diizinkan membeli serpihan perbaikan secara bebas.",
		},
	},
}


static func _used_flag_key(world_day: int, offer_id: StringName) -> String:
	return "%s%d_%s" % [BARTER_FLAG_PREFIX, world_day, String(offer_id)]


## Menghapus seluruh flag kuota barter harian (`caravan_barter_<hari>_*`) di luar hari aktif (`!= world_day`),
## aman untuk kunci bertipe `String` maupun `StringName`.
static func prune_old_flags(gs: GameStateStore) -> int:
	if gs == null or gs.flags.is_empty():
		return 0
	var cur_day: int = maxi(1, gs.world_day)
	var prefix_len: int = BARTER_FLAG_PREFIX.length()
	var stale_keys: Array[Variant] = []
	for raw_k: Variant in gs.flags.keys():
		var k_str: String = str(raw_k)
		if not k_str.begins_with(BARTER_FLAG_PREFIX):
			continue
		var rest: String = k_str.substr(prefix_len)
		var sep_idx: int = rest.find("_")
		if sep_idx <= 0:
			continue
		var day_str: String = rest.substr(0, sep_idx)
		if day_str.is_valid_int() and day_str.to_int() != cur_day:
			stale_keys.append(raw_k)
	for rk: Variant in stale_keys:
		gs.flags.erase(rk)
	return stale_keys.size()


static func _normalize_origin(origin_id: StringName) -> StringName:
	if REGIONAL_OFFERS.has(origin_id):
		return origin_id
	if origin_id in [&"kpermukiman", &"kakademi", &"kbawah"]:
		return &"kpasar"
	return &"village"


static func offer_description(offer_id: StringName) -> String:
	var offer: Dictionary = get_offer(offer_id)
	return str(offer.get("desc", ""))


static func region_trade_summary(origin_id: StringName) -> String:
	var key_id: StringName = _normalize_origin(origin_id)
	return str(REGION_TRADE_SUMMARIES.get(key_id, ""))


static func offers_for(origin_id: StringName, gs: GameStateStore) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if gs == null:
		return out
	prune_old_flags(gs)
	var key_id: StringName = _normalize_origin(origin_id)
	var base_list: Array = REGIONAL_OFFERS.get(key_id, REGIONAL_OFFERS[&"village"]) as Array
	for raw_v: Variant in base_list:
		out.append(_build_offer_state(raw_v as Dictionary, gs))
	if gs.is_market_day():
		out.append(_build_offer_state(MARKET_DAY_SPECIAL, gs))
	return out


static func get_offer(offer_id: StringName) -> Dictionary:
	if (MARKET_DAY_SPECIAL["id"] as StringName) == offer_id:
		return MARKET_DAY_SPECIAL
	for k: Variant in REGIONAL_OFFERS.keys():
		var arr: Array = REGIONAL_OFFERS[k] as Array
		for raw_v: Variant in arr:
			var d: Dictionary = raw_v as Dictionary
			if (d["id"] as StringName) == offer_id:
				return d
	return {}


static func can_afford(gs: GameStateStore, offer: Dictionary) -> bool:
	if gs == null or offer.is_empty():
		return false
	var oid: StringName = offer["id"] as StringName
	if bool(gs.flags.get(_used_flag_key(gs.world_day, oid), false)):
		return false
	if oid == &"barter_market_day_special" and not gs.is_market_day():
		return false
	if gs.gold < int(offer.get("cost_gold", 0)):
		return false
	var give: Dictionary = offer.get("give_items", {}) as Dictionary
	for ik: Variant in give.keys():
		var iid: StringName = StringName(str(ik))
		if InventoryLogic.count_item(gs.inventory, iid) < int(give[ik]):
			return false
	return true


static func _build_offer_state(offer: Dictionary, gs: GameStateStore) -> Dictionary:
	var oid: StringName = offer["id"] as StringName
	var used: bool = bool(gs.flags.get(_used_flag_key(gs.world_day, oid), false))
	var affordable: bool = (not used) and can_afford(gs, offer)
	return {
		"offer": offer,
		"id": oid,
		"used": used,
		"can_trade": affordable,
		"cost_text": format_cost(gs, offer),
		"reward_text": format_reward(offer),
		"desc": str(offer.get("desc", "")),
	}


static func format_cost(gs: GameStateStore, offer: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	var cg: int = int(offer.get("cost_gold", 0))
	if cg > 0:
		parts.append("%dG" % cg)
	var give: Dictionary = offer.get("give_items", {}) as Dictionary
	for ik: Variant in give.keys():
		var iid: StringName = StringName(str(ik))
		var have: int = InventoryLogic.count_item(gs.inventory, iid) if gs != null else 0
		parts.append("%s %d/%d" % [ItemDatabase.display_name(iid), have, int(give[ik])])
	return " + ".join(parts)


static func format_reward(offer: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	var rew_items: Dictionary = offer.get("reward_items", {}) as Dictionary
	for rk: Variant in rew_items.keys():
		var rid: StringName = StringName(str(rk))
		parts.append("+%d %s" % [int(rew_items[rk]), ItemDatabase.display_name(rid)])
	var rg: int = int(offer.get("reward_gold", 0))
	if rg > 0:
		parts.append("+%dG" % rg)
	return " · ".join(parts)


static func execute_trade(gs: GameStateStore, offer_id: StringName) -> Dictionary:
	prune_old_flags(gs)
	var offer: Dictionary = get_offer(offer_id)
	if not can_afford(gs, offer):
		return {"ok": false}
	var cg: int = int(offer.get("cost_gold", 0))
	if cg > 0:
		gs.gold -= cg
	var give: Dictionary = offer.get("give_items", {}) as Dictionary
	for ik: Variant in give.keys():
		var iid: StringName = StringName(str(ik))
		if not InventoryLogic.remove_item(gs.inventory, iid, int(give[ik])):
			return {"ok": false}
	var rew_items: Dictionary = offer.get("reward_items", {}) as Dictionary
	for rk: Variant in rew_items.keys():
		var rid: StringName = StringName(str(rk))
		gs.add_item(rid, int(rew_items[rk]))
	var rg: int = int(offer.get("reward_gold", 0))
	if rg > 0:
		gs.gold += rg
	gs.flags[_used_flag_key(gs.world_day, offer_id)] = true
	gs.flags["caravan_trades_done"] = int(gs.flags.get("caravan_trades_done", 0)) + 1
	if EventsBus.ref != null:
		EventsBus.ref.inventory_changed.emit()
		EventsBus.ref.player_stats_changed.emit()
	return {
		"ok": true,
		"reward_text": format_reward(offer),
	}


static func _clean_dashes(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


## Mengembalikan buletin dampak cabang BM1-BM3 pada rute kafilah & stok untuk wilayah tertentu.
static func branch_trade_bulletin(region_id: StringName, gs: GameStateStore) -> String:
	if gs == null:
		return ""
	var lines: PackedStringArray = PackedStringArray()
	var norm_id: StringName = _normalize_origin(region_id) if region_id != &"" else &""
	for flag_key: String in BRANCH_BULLETIN_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var raw_entry: Variant = BRANCH_TRADE_BULLETINS.get(flag_key, {})
		if not (raw_entry is Dictionary):
			continue
		var entry: Dictionary = raw_entry as Dictionary
		var regions_v: Variant = entry.get("regions", {})
		var line: String = ""
		if regions_v is Dictionary:
			var regions_dict: Dictionary = regions_v as Dictionary
			if region_id != &"" and regions_dict.has(region_id):
				line = str(regions_dict.get(region_id, ""))
			elif norm_id != &"" and regions_dict.has(norm_id):
				line = str(regions_dict.get(norm_id, ""))
		if line.is_empty():
			line = str(entry.get("default", ""))
		if not line.is_empty():
			lines.append(_clean_dashes(line))
	return _clean_dashes(" ".join(lines))


## Mengembalikan daftar seluruh buletin dagang lintas wilayah yang aktif dari cabang BM1-BM3.
static func all_branch_trade_bulletins(gs: GameStateStore) -> Array[String]:
	var out: Array[String] = []
	if gs == null:
		return out
	for flag_key: String in BRANCH_BULLETIN_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var raw_entry: Variant = BRANCH_TRADE_BULLETINS.get(flag_key, {})
		if not (raw_entry is Dictionary):
			continue
		var line: String = str((raw_entry as Dictionary).get("default", ""))
		if not line.is_empty():
			out.append(_clean_dashes(line))
	return out

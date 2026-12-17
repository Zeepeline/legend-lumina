class_name WorldEncounterSpawner
extends Node2D
## Spawner World Encounters & Gatherables di medan antarwilayah Benua Lumina.
## Mengisi ruang antarwilayah dengan:
## - Bahan ramuan/herbal & gatherables (herbal, jamur, madu, kayu, bijih)
## - Spot istirahat di sepanjang jalan (api unggun + pulih HP/MP)
## - Pos pengintai bandit penjarah (api unggun + bandit + peti hadiah + sisa jejak yang bisa diperiksa)
## - Perkemahan pelintas jalan (kafilah, patroli Balai Pemburu, pengumpul rempah, pedagang)
## - Peti tersembunyi di alam liar

const CHEST_SCENE: PackedScene = preload("res://systems/world/chest.tscn")
const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const ANIMAL_SCENE: PackedScene = preload("res://systems/world/ambient_animal.tscn")
const BANDIT_ARCHER_DATA: EnemyData = preload("res://data/enemies/bandit_archer.tres")
## Berkas data lama tetap bernama slaver.tres demi kompatibilitas; isinya Bandit Penjarah.
const BANDIT_RAIDER_DATA: EnemyData = preload("res://data/enemies/slaver.tres")
const BANDIT_BRUTE_DATA: EnemyData = preload("res://data/enemies/bandit_brute.tres")
const SKEL_DATA: EnemyData = preload("res://data/enemies/skel.tres")
const GOLEM_DATA: EnemyData = preload("res://data/enemies/golem.tres")
const WISP_DATA: EnemyData = preload("res://data/enemies/wisp.tres")

const TEX_TENT_TRAVELER: Texture2D = preload("res://assets/art/world/encounters/tent_traveler.png")
const TEX_TENT_BANDIT: Texture2D = preload("res://assets/art/world/encounters/tent_bandit.png")
const TEX_RUIN_PILLAR: Texture2D = preload("res://assets/art/world/encounters/ruin_pillar.png")
const TEX_RUIN_ALTAR: Texture2D = preload("res://assets/art/world/encounters/ruin_altar.png")
const TEX_GATHER_HERB: Texture2D = preload("res://assets/art/world/encounters/gather_herb.png")
const TEX_GATHER_MUSHROOM: Texture2D = preload("res://assets/art/world/encounters/gather_mushroom.png")
const TEX_GATHER_ORE: Texture2D = preload("res://assets/art/world/encounters/gather_ore.png")
const TEX_GATHER_WOOD: Texture2D = preload("res://assets/art/world/encounters/gather_wood.png")

const WILD_ANIMAL_SPECIES: Array[String] = ["rabbit", "squirrel", "deer"]

const CELL_SIZE: float = 768.0
const LOAD_RING: int = 2
const UNLOAD_RING: int = 3
const REGION_MARGIN: float = 96.0
## Jarak aman ke tepi air/pantai (ubin tabrakan air lebih lebar dari poligon `water_at` hingga ~16 px).
const WILD_EDGE_MARGIN: float = 24.0
const WILD_EDGE_OFFSETS: Array[Vector2] = [
	Vector2(WILD_EDGE_MARGIN, 0.0),
	Vector2(-WILD_EDGE_MARGIN, 0.0),
	Vector2(0.0, WILD_EDGE_MARGIN),
	Vector2(0.0, -WILD_EDGE_MARGIN),
]
const UPDATE_INTERVAL: float = 0.55
const CAMP_ANCHOR_CLEAR_RADIUS: float = 195.0
const SITE_ANCHOR_CLEAR_RADIUS: float = 140.0
const GATHER_ANCHOR_CLEAR_RADIUS: float = 64.0
const PEDDLER_WATER_CLEARANCE: float = 22.0
const NEAR_DISRUPTION_MAX_DIST: float = 18000.0
const BRUTE_DEEPWOOD_GROW: float = 2600.0
const BRUTE_ROAD_GROW: float = 2400.0
const BRUTE_VILLAGE_SAFE_GROW: float = 1200.0
const CAMP_ENEMY_FALLBACK_OFFSETS: Array[Vector2] = [
	Vector2(36.0, 18.0),
	Vector2(-38.0, 18.0),
	Vector2(36.0, -16.0),
	Vector2(0.0, 32.0),
	Vector2(22.0, 26.0),
	Vector2(-22.0, 26.0),
]

## "verb" = kata kerja ajakan di petunjuk interaksi, "done" = bentuk pasif saat sudah diambil hari ini.
const GATHER_TABLE: Array[Dictionary] = [
	{"kind": "herb", "label": "Herbal Liar", "verb": "Petik", "done": "dipetik", "item": &"herb", "qty": 2, "color": Color(0.28, 0.78, 0.36)},
	{"kind": "mushroom", "label": "Jamur Lumut", "verb": "Petik", "done": "dipetik", "item": &"moss_spore", "qty": 1, "color": Color(0.45, 0.85, 0.62)},
	{"kind": "honey", "label": "Sarang Madu", "verb": "Ambil", "done": "diambil", "item": &"honey", "qty": 1, "color": Color(0.95, 0.78, 0.24)},
	{"kind": "wood", "label": "Ranting Kering", "verb": "Pungut", "done": "dipungut", "item": &"wood", "qty": 2, "color": Color(0.62, 0.43, 0.25)},
	{"kind": "ore", "label": "Batu Bijih", "verb": "Cungkil", "done": "dicungkil", "item": &"ore", "qty": 1, "color": Color(0.58, 0.66, 0.74)},
	{"kind": "antidote", "label": "Daun Penawar", "verb": "Petik", "done": "dipetik", "item": &"antidote", "qty": 1, "color": Color(0.32, 0.82, 0.75)},
	{"kind": "dew", "label": "Embun Kristal", "verb": "Tampung", "done": "ditampung", "item": &"dewdrop_core", "qty": 1, "color": Color(0.45, 0.85, 0.98)},
]

const CHEST_LOOT: Array[Dictionary] = [
	{"item": &"potion", "qty": 2, "gold": 25},
	{"item": &"hi_potion", "qty": 1, "gold": 40},
	{"item": &"ether", "qty": 1, "gold": 30},
	{"item": &"fire_blade_oil", "qty": 1, "gold": 35},
	{"item": &"bread_mila", "qty": 2, "gold": 20},
]

const RUIN_LOOT: Array[Dictionary] = [
	{"item": &"hi_potion", "qty": 1, "gold": 65},
	{"item": &"ether", "qty": 2, "gold": 55},
	{"item": &"shard", "qty": 1, "gold": 75},
	{"item": &"fire_blade_oil", "qty": 2, "gold": 60},
]

const RUIN_LORE: Array[String] = [
	"Prasasti Kuno: \"Batu ini dipasang untuk menandai jalan, bukan untuk disembah. Siapa pun yang lewat, rawatlah jalannya.\"",
	"Prasasti Kuno: Hurufnya sudah aus dimakan hujan. Hanya satu kata yang masih terbaca, \"jaga\". Di sela retakan pilar, sisa kristal tampak redup.",
	"Prasasti Kuno: \"Dari menara ke menara, api penanda menyambung kabar sampai ke ujung benua.\"",
	"Prasasti Kuno: Ada bekas pahatan yang sengaja dicongkel dari tengah batu ini. Goresan pahatnya masih tajam, belum lama dikerjakan.",
	"Prasasti Kuno: \"Menara pengawas boleh runtuh, tetapi jalan yang kami bangun akan tetap menyambung desa ke desa.\"",
]

## Pelintas yang wajar ditemui di pinggir jalan benua (selaras kanon Jalan Raya Lama).
const TRAVELER_LINES: Array[String] = [
	"Kusir Kafilah Timur: \"Kami rombongan Juragan Mahesa, bawa gulungan wol dan bulu hangat ke Kota Lumina. Kalau kamu lihat gerobak tanpa lonceng lewat malam-malam, jangan diikuti. Itu bukan rombongan kami.\"",
	"Pemburu Balai Tapak Senja: \"Patroli Balai sedang menyisir pinggir jalan. Monster makin gelisah belakangan ini, jadi jangan tidur terlalu jauh dari api unggun.\"",
	"Pengumpul Rempah: \"Aku memetik herba titipan Nimas dari Desa Rempah. Anehnya, lumut di batu-batu sini makin pucat. Dulu kalau malam masih berpendar.\"",
	"Pelintas Jalan Raya Lama: \"Jalan batu ini lebih tua dari kakek buyutku. Ikuti saja batunya, pasti sampai kota. Yang tersesat biasanya yang cari jalan pintas.\"",
	"Penjual Ikan Asap: \"Ikan asap Desa Pesisir, masih harum dari para-para. Kata Nahkoda Pandu, kapal Benua Timur makin sering sandar malam-malam. Aneh, kan?\"",
	"Petani Lumbung Barat: \"Gerobak gandum Bu Prapti harus sampai kota sebelum gelap. Sejak penjarah berkeliaran di jalur selatan, kami selalu jalan berombongan.\"",
	"Pembawa Hasil Panen Barat: \"Gerobak kami memuat wortel dan kol kubis segar dari ladang Desa Pertanian untuk Pasar Lumina serta Dapur Umum Kota Bawah. Embun pagi menjaga sayurannya tetap renyah sampai gerbang.\"",
	"Pengangkut Pasir Tepian: \"Karung pasir halus kuarsa dari tepian Desa Pesisir ini dipesan perajin kaca lentera Akademi Cahaya dan penjaga lensa Suar Pantai.\"",
]

## Jejak yang tertinggal di pos pengintai bandit penjarah.
const BANDIT_CAMP_NOTES: Array[String] = [
	"Sisa Perkemahan: Baranya masih hangat. Di kain tenda ada coretan arang, hitungan gerobak yang lewat hari ini, ditandai per lonceng.",
	"Sisa Perkemahan: Selembar kertas lusuh berisi jam pergantian jaga Gerbang Kota Lumina. Seseorang mengintai jalan ini dengan teliti.",
	"Sisa Perkemahan: Karung goni bercap Lumbung Barat, isinya sudah kosong. Bu Prapti pasti ingin tahu soal ini.",
	"Sisa Perkemahan: Tali tambang dan obor tersusun rapi. Ini bukan kemah pelancong, ini pos pengintai penjarah.",
]

static var _daily_flag_regex: RegEx = null
static var _spatial_cache_ready: bool = false
static var _excluded_camp_anchors: PackedVector2Array = PackedVector2Array()
static var _excluded_site_anchors: PackedVector2Array = PackedVector2Array()
static var _expanded_region_rects: Array[Rect2] = []

## Urutan 18 flag cabang Okta-Quest untuk tanggapan pelintas jalan (hanya dipakai saat interaksi, tidak menyentuh RNG spawn).
const HEXA_TRAVELER_FLAG_ORDER: Array[String] = [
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

## Tanggapan pelintas per flag. Kunci "0"."5" = indeks TRAVELER_LINES (0 kusir, 1 pemburu, 2 pengumpul rempah,
## 3 pelintas jalan, 4 penjual ikan, 5 petani); "_default" dipakai bila tak ada kunci khusus. Membumi, tanpa pemujaan pahlawan.
const HEXA_TRAVELER_REMARKS: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		"_default": "Katanya timbangan lumbung kini diperiksa Istana. Antrean lama, tapi takarannya jujur.",
		"5": "Petani Lumbung Barat: \"Karung kami ditimbang ulang di gerbang. Lama, tapi pajaknya tercatat apa adanya.\"",
	},
	"bm1_kuota_kompromi_aktif": {
		"_default": "Kabarnya kuota gandum Dewan dan Serikat sudah disepakati. Harga tepung di pasar mulai tenang.",
		"0": "Kusir Kafilah Timur: \"Kuota bergilir bikin muatan gandum kami lebih bisa ditebak. Ongkos pun lebih jelas.\"",
	},
	"bm1_jalur_pangan_terbuka": {
		"_default": "Orang bilang gandum kini mengalir langsung ke dapur umum Kota Bawah. Semoga bertahan lama.",
		"5": "Petani Lumbung Barat: \"Sebagian karung kami langsung ke Kota Bawah sekarang. Lebih jauh, tapi dapur umum jadi penuh.\"",
	},
	"bm2_kontrak_galih_aktif": {
		"_default": "Garam dan perkakas kembali tersedia berkat kontrak terbatas di Desa Lumina.",
		"2": "Pengumpul Rempah: \"Pengumpul luar sekarang wajib lapor dulu sebelum memetik di tepi hutan. Aturan baru, tapi masuk akal.\"",
	},
	"bm2_jalur_tikus_disegel": {
		"_default": "Jalan tikus timur sudah ditutup. Malam-malam di jalan ini terasa lebih sunyi.",
		"0": "Kusir Kafilah Timur: \"Jalan tikus timur ditutup. Rombongan resmi seperti kami kini lewat jalan besar, ongkosnya sedikit naik.\"",
	},
	"bm2_peti_bertanda_dilacak": {
		"_default": "Katanya jejak peti bertanda dilacak sampai ruang perbendaharaan Ibu Kota.",
		"0": "Kusir Kafilah Timur: \"Sejak peti bertanda dilacak, makelar besar jadi hati-hati. Surat jalan kami diperiksa dua kali.\"",
	},
	"bm3_ekologi_pulih_keras": {
		"_default": "Lumut lumen dan air teluk kabarnya mulai pulih, meski botol kaca jadi langka.",
		"4": "Penjual Ikan Asap: \"Air teluk jernih lagi, tangkapan naik. Tapi kayu perbaikan perahu susah dicari.\"",
	},
	"bm3_manifes_timur_terbuka": {
		"_default": "Kayu perahu dan obat dari timur akhirnya tiba. Catatan pelayaran mereka kini dibaca terbuka.",
		"0": "Kusir Kafilah Timur: \"Muatan dari dermaga selatan kembali ramai. Manifes kapal timur kini diperiksa terang-terangan.\"",
		"4": "Penjual Ikan Asap: \"Kayu tambal perahu datang bersama obat dari timur. Dermaga ramai lagi.\"",
	},
	"bm_nota_widya_diam": {
		"_default": "Gaji penjaga gerbang cair tenang bulan ini, tapi orang masih berbisik soal satu peti bercap kuningan.",
	},
	"bm_nota_bratasena_buka": {
		"_default": "Peti gelap dibongkar di Gerbang Kota. Harga gandum agak naik, tapi aturan tak lagi ditekuk diam-diam.",
		"1": "Pemburu Balai Tapak Senja: \"Peti Serikat kini dibongkar di gerbang. Antrean panjang, tapi jalan raya terasa lebih jujur.\"",
		"3": "Pelintas Jalan Raya Lama: \"Aku lewat gerbang kemarin, petinya dibongkar satu per satu. Lama, tapi orang bilang itu perlu.\"",
	},
	"bm_buku_publikasi_terbuka": {
		"_default": "Data lentera sudah dibuka untuk umum. Pasar sempat resah, tapi orang kini bicara dengan fakta.",
		"1": "Pemburu Balai Tapak Senja: \"Catatan kurva lentera dibaca terbuka. Monster gelisah bukan kabar burung lagi.\"",
		"3": "Pelintas Jalan Raya Lama: \"Di alun-alun orang ramai membahas data lentera. Resah, tapi setidaknya semua tahu duduk perkaranya.\"",
	},
	"bm_buku_protokol_terkendali": {
		"_default": "Kota tenang di bawah protokol riset yang dijaga rapat, meski warga lorong bawah masih menebak-nebak.",
	},
	"bm_sendaru_reformasi_cakra": {
		"_default": "Surat tarik paksa desa dicabut. Keluarga penggembala dan petani tidur lebih tenang sekarang.",
		"5": "Petani Lumbung Barat: \"Anak-anak kami tak jadi ditarik. Sukarelawan berupah mulai berdatangan ke pos perbatasan.\"",
	},
	"bm_sendaru_pasokan_gandewa": {
		"_default": "Ransum dan baja berangkat ke Benteng Sendaru. Jatah desa menipis, cukai terasa berat.",
		"1": "Pemburu Balai Tapak Senja: \"Kereta baja dan ransum ke Sendaru lewat tiap pekan. Jalan raya ramai, tapi desa berhemat.\"",
		"3": "Pelintas Jalan Raya Lama: \"Kereta ransum ke Sendaru memenuhi jalan. Kasih jalan saja, nanti mereka lewat.\"",
	},
	"bm_balai_mandiri_koperasi": {
		"_default": "Balai Tapak Senja bertahan mandiri lewat iuran koperasi desa dan kafilah. Panggilan kampung cepat dijawab, walau bengkel Balai serba hemat.",
		"0": "Kusir Kafilah Timur: \"Kami ikut iuran koperasi Balai Tapak Senja. Gerobak desa tetap jadi prioritas mereka saat ada gangguan di jalan.\"",
		"1": "Pemburu Balai Tapak Senja: \"Zirah kami memang ditambal hemat di bengkel Lingga, tapi kami bebas langsung turun waktu desa memanggil.\"",
		"5": "Petani Lumbung Barat: \"Iuran gandum kecil buat koperasi Balai jauh lebih ringan dibanding melihat ladang dirusak monster tanpa bantuan.\"",
	},
	"bm_balai_piagam_garnisun": {
		"_default": "Balai Tapak Senja kini meneken Piagam Garnisun. Baja dan gaji pemburu aman, tapi pos perbatasan didahulukan daripada panggilan desa jauh.",
		"0": "Kusir Kafilah Timur: \"Jalan utama dijaga rapi pemburu berpiagam dan Garnisun, tapi rute kampung pinggiran harus antre kawal lebih lama.\"",
		"1": "Pemburu Balai Tapak Senja: \"Bilah baru dan gaji rutin dari Piagam Garnisun memang melegakan, meski berat rasanya menunda laporan desa kecil.\"",
		"3": "Pelintas Jalan Raya Lama: \"Regu Balai kini berpatroli sebaris dengan Garnisun menuju perbatasan utara. Jalur besar terasa jauh lebih tertib.\"",
	},
	"bm_kuil_rawat_warga": {
		"_default": "Panduan perawatan lentera dari Pendeta Elian dibagikan terbuka ke lima desa. Warga kini mandiri merawat pelita, walau Katedral cemas serpihan bocor ke pemburu liar.",
		"1": "Pemburu Balai Tapak Senja: \"Perajin desa sekarang paham tanda paku segel berkat panduan Pendeta Elian dan Pertapa Sura. Tinggal kami awasi pemburu liar yang mengincar bengkel desa.\"",
		"2": "Pengumpul Rempah: \"Pelita di jalur Desa Rempah menyala lagi sejak perajin kampung boleh merawatnya sendiri. Tak perlu lagi menunggu kurir kota berminggu-minggu.\"",
		"3": "Pelintas Jalan Raya Lama: \"Di tiap persinggahan desa, orang membahas buku panduan lentera dari Kuil Danau Cermin. Lega rasanya jalan malam makin terang.\"",
	},
	"bm_kuil_jaga_katedral": {
		"_default": "Katedral dan Akademi memusatkan stok serpihan lentera di kota agar aman dari penjarah. Lentera kota stabil, tapi lima desa luar makin bergantung pada kuota kiriman.",
		"0": "Kusir Kafilah Timur: \"Kurir kuota serpihan dari Katedral dan Akademi sekarang dikawal ketat. Penjarah memang menjauh, tapi desa luar menunggu jatah lebih lama.\"",
		"1": "Pemburu Balai Tapak Senja: \"Jalur Danau Cermin jauh lebih sepi dari pencuri serpihan sejak Katedral mengunci stoknya, meski warga kampung pinggiran mengeluh kuota perbaikan lambat.\"",
		"5": "Petani Lumbung Barat: \"Lentera Kota Lumina memang terang terus di bawah Katedral, tapi tiang pelita di tepi ladang kami harus menunggu kiriman resmi tiap pekan.\"",
	},
}

var _world: Node2D = null
var _elapsed: float = 0.0
var _closing: bool = false
var _cells: Dictionary = {}
var _last_center: Vector2i = Vector2i(999999, 999999)


func _ready() -> void:
	if GameStateStore.ref != null:
		_prune_old_encounter_flags(GameStateStore.ref)
	if EventsBus.ref != null:
		if not EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.connect(_on_day_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_visual_quality_changed)


func configure(world: Node2D) -> void:
	_world = world
	name = "WorldEncounters"
	y_sort_enabled = true
	if GameStateStore.ref != null:
		_prune_old_encounter_flags(GameStateStore.ref)


func _exit_tree() -> void:
	_closing = true
	if EventsBus.ref != null:
		if EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.disconnect(_on_day_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_visual_quality_changed)
	_cells.clear()
	_last_center = Vector2i(999999, 999999)


func _on_day_changed(_world_day: int, _day_of_week: int) -> void:
	if GameStateStore.ref != null:
		_prune_old_encounter_flags(GameStateStore.ref)


func _on_visual_quality_changed(high: bool) -> void:
	for key: Variant in _cells.keys():
		var cell: Vector2i = key as Vector2i
		var cell_node: Node2D = _cells[cell] as Node2D
		if not is_instance_valid(cell_node):
			continue
		var motes: CPUParticles2D = cell_node.get_node_or_null(^"AmbientLeafMotes") as CPUParticles2D
		if not high:
			if motes != null:
				motes.emitting = false
				motes.visible = false
		else:
			if motes != null:
				motes.visible = true
				motes.emitting = true
			elif DisplayServer.get_name() != "headless":
				var cell_center: Vector2 = Vector2((float(cell.x) + 0.5) * CELL_SIZE, (float(cell.y) + 0.5) * CELL_SIZE)
				_spawn_ambient_particles(cell_node, cell_center)


func _physics_process(delta: float) -> void:
	if _closing or _world == null:
		return
	if not is_finite(delta) or delta <= 0.0:
		return
	if not is_finite(_elapsed) or _elapsed < 0.0:
		_elapsed = 0.0
	_elapsed += delta
	if _elapsed < UPDATE_INTERVAL:
		return
	_elapsed = fmod(_elapsed, UPDATE_INTERVAL)
	var player: Node2D = _world.get("_player") as Node2D
	if not is_instance_valid(player):
		return
	_update_cells(player.global_position)


func _update_cells(player_pos: Vector2) -> void:
	var center: Vector2i = Vector2i(floori(player_pos.x / CELL_SIZE), floori(player_pos.y / CELL_SIZE))
	if center == _last_center:
		return
	_last_center = center
	var to_remove: Array[Vector2i] = []
	for key: Variant in _cells.keys():
		var cell: Vector2i = key as Vector2i
		if maxi(absi(cell.x - center.x), absi(cell.y - center.y)) > UNLOAD_RING:
			to_remove.append(cell)
	for cell: Vector2i in to_remove:
		var node: Node2D = _cells[cell] as Node2D
		if is_instance_valid(node):
			node.queue_free()
		_cells.erase(cell)

	for dy: int in range(-LOAD_RING, LOAD_RING + 1):
		for dx: int in range(-LOAD_RING, LOAD_RING + 1):
			var cell: Vector2i = Vector2i(center.x + dx, center.y + dy)
			if not _cells.has(cell):
				_cells[cell] = _build_cell(cell)


func _build_cell(cell: Vector2i) -> Node2D:
	var root: Node2D = Node2D.new()
	root.name = "EncCell_%d_%d" % [cell.x, cell.y]
	root.y_sort_enabled = true
	add_child(root)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = _cell_seed(cell)
	var origin: Vector2 = Vector2(float(cell.x) * CELL_SIZE, float(cell.y) * CELL_SIZE)
	var cell_center: Vector2 = origin + Vector2(CELL_SIZE * 0.5, CELL_SIZE * 0.5)

	# 1. Gatherables (herbal, jamur, madu, kayu, bijih): 3 kandidat per sel.
	for i: int in range(3):
		var gpos: Vector2 = origin + Vector2(rng.randf_range(72.0, CELL_SIZE - 72.0), rng.randf_range(72.0, CELL_SIZE - 72.0))
		if _is_open_wild_point(gpos, GATHER_ANCHOR_CLEAR_RADIUS) and not ContinentGeography.road_at(gpos):
			var entry: Dictionary = GATHER_TABLE[rng.randi() % GATHER_TABLE.size()]
			var flag_id: StringName = StringName("wild_gather_%d_%d_%d" % [cell.x, cell.y, i])
			_spawn_gatherable(root, gpos, entry, flag_id)

	# 2. Cek kedekatan dengan jalan utama untuk Spot Istirahat atau Perkemahan Pelancong.
	var road_pt: Vector2 = ContinentGeography.nearest_road_point(cell_center)
	var dist_to_road: float = cell_center.distance_to(road_pt)
	var roll: float = rng.randf()

	if dist_to_road <= CELL_SIZE * 0.52:
		var side_offset: Vector2 = Vector2(rng.randf_range(-56.0, 56.0), rng.randf_range(-56.0, 56.0))
		if side_offset.length() < 34.0:
			side_offset = side_offset.normalized() * 42.0 if side_offset.length() > 0.1 else Vector2(42.0, 0.0)
		var camp_pos: Vector2 = road_pt + side_offset
		if _is_open_wild_point(camp_pos, CAMP_ANCHOR_CLEAR_RADIUS) and not ContinentGeography.road_at(camp_pos):
			if roll < 0.45:
				_spawn_rest_spot(root, camp_pos)
			elif roll < 0.78:
				_spawn_traveler_camp(root, camp_pos, cell, rng)
			else:
				_spawn_bandit_camp(root, camp_pos, cell, rng)
		# Tambahkan 1 gatherable di pinggir jalan agar mudah dijumpai saat berjalan lurus.
		var road_herb: Vector2 = road_pt - side_offset
		if _is_open_wild_point(road_herb, GATHER_ANCHOR_CLEAR_RADIUS) and not ContinentGeography.road_at(road_herb):
			var r_entry: Dictionary = GATHER_TABLE[rng.randi() % GATHER_TABLE.size()]
			_spawn_gatherable(root, road_herb, r_entry, StringName("wild_gather_road_%d_%d" % [cell.x, cell.y]))
	else:
		# Di luar jalan utama: Reruntuhan Kuno, Perkemahan Bandit, atau Peti Tersembunyi.
		var wild_pos: Vector2 = origin + Vector2(rng.randf_range(140.0, CELL_SIZE - 140.0), rng.randf_range(140.0, CELL_SIZE - 140.0))
		if _is_open_wild_point(wild_pos, CAMP_ANCHOR_CLEAR_RADIUS):
			if roll < 0.34:
				_spawn_ancient_ruin(root, wild_pos, cell, rng)
			elif roll < 0.64:
				_spawn_bandit_camp(root, wild_pos, cell, rng)
			elif roll < 0.85:
				_spawn_hidden_chest(root, wild_pos, cell, rng)

	# 3. Ambient Life di alam liar: satwa liar + partikel daun (dipangkas saat Mode Hemat agar ringan di Android).
	var high_visual: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	var animal_count: int = (1 + (rng.randi() % 2)) if high_visual else (1 if (((cell.x + cell.y) & 1) == 0) else 0)
	for a_idx: int in range(animal_count):
		var apos: Vector2 = origin + Vector2(rng.randf_range(96.0, CELL_SIZE - 96.0), rng.randf_range(96.0, CELL_SIZE - 96.0))
		if _is_open_wild_point(apos, GATHER_ANCHOR_CLEAR_RADIUS) and not ContinentGeography.road_at(apos):
			var animal: AmbientAnimal = ANIMAL_SCENE.instantiate() as AmbientAnimal
			if animal != null:
				animal.species = WILD_ANIMAL_SPECIES[rng.randi() % WILD_ANIMAL_SPECIES.size()]
				animal.position = apos
				root.add_child(animal)

	if DisplayServer.get_name() != "headless" and high_visual:
		_spawn_ambient_particles(root, cell_center)

	return root


static func _append_unique_anchor(dst: PackedVector2Array, pt: Vector2) -> void:
	if pt == Vector2.ZERO or not pt.is_finite():
		return
	for existing: Vector2 in dst:
		if existing.distance_squared_to(pt) < 1.0:
			return
	dst.append(pt)


static func _ensure_expanded_region_rects() -> void:
	if not _expanded_region_rects.is_empty():
		return
	for key: Variant in WorldLayout.REGIONS.keys():
		var reg_info: Dictionary = WorldLayout.REGIONS[key] as Dictionary
		var r: Rect2i = reg_info.get("rect", Rect2i()) as Rect2i
		_expanded_region_rects.append(Rect2(r).grow(REGION_MARGIN))


static func _ensure_spatial_exclusions() -> void:
	if _spatial_cache_ready:
		return
	_spatial_cache_ready = true
	_excluded_camp_anchors = PackedVector2Array()
	_excluded_site_anchors = PackedVector2Array()
	_expanded_region_rects.clear()
	_ensure_expanded_region_rects()

	# 1. Ke-4 titik persimpangan Musafir Kelana
	var crossroads: Array[Vector2] = []
	if BenuaTrafficController.active_instance != null and is_instance_valid(BenuaTrafficController.active_instance):
		BenuaTrafficController.active_instance._ensure_peddler_crossroads()
		for cp_live: Vector2 in BenuaTrafficController.active_instance._peddler_crossroads:
			crossroads.append(cp_live)
	if crossroads.size() < 4:
		crossroads = _build_peddler_crossroads()
	for xpt: Vector2 in crossroads:
		_append_unique_anchor(_excluded_camp_anchors, xpt)

	# 2. Ke-7 chokepoint_pos WorldTransportSim + ke-2 CURATED_BOAT_SHORE_SPOTS
	var tsim: WorldTransportSim = (
		GameStateStore.ref.transport_sim
		if (GameStateStore.ref != null and GameStateStore.ref.transport_sim != null)
		else WorldTransportSim.new()
	)
	for st: Dictionary in tsim.get_all_fleet_states():
		var cp_pos: Vector2 = st.get("chokepoint_pos", Vector2.ZERO) as Vector2
		_append_unique_anchor(_excluded_camp_anchors, cp_pos)
	for shore_v: Variant in BenuaTrafficController.CURATED_BOAT_SHORE_SPOTS.values():
		if shore_v is Vector2:
			_append_unique_anchor(_excluded_camp_anchors, shore_v as Vector2)

	# 3. Seluruh titik landmarks & activities dari ContinentGeography.data()
	var design: Dictionary = ContinentGeography.data()
	for group: String in ["landmarks", "activities"]:
		var list_v: Variant = design.get(group, [])
		if list_v is Array:
			for rec_v: Variant in (list_v as Array):
				if rec_v is Dictionary:
					var pos_v: Variant = (rec_v as Dictionary).get("position", [])
					if pos_v is Array and (pos_v as Array).size() >= 2:
						var coords: Array = pos_v as Array
						_append_unique_anchor(_excluded_site_anchors, Vector2(float(coords[0]), float(coords[1])))


static func _build_peddler_crossroads() -> Array[Vector2]:
	_ensure_expanded_region_rects()
	var out: Array[Vector2] = []
	var road_map: Dictionary = {}
	for entry: Dictionary in ContinentGeography.roads():
		var rid: String = str(entry.get("id", ""))
		var pts_v: Variant = entry.get("points", PackedVector2Array())
		if not rid.is_empty() and pts_v is PackedVector2Array:
			var pts: PackedVector2Array = pts_v as PackedVector2Array
			if pts.size() >= 2:
				road_map[rid] = pts

	_try_append_crossroad(
		out,
		_pick_road_junction(
			road_map.get("gate-road", PackedVector2Array()) as PackedVector2Array,
			road_map.get("new-central", PackedVector2Array()) as PackedVector2Array
		)
	)
	_try_append_crossroad(
		out,
		_pick_road_junction(
			road_map.get("new-west", PackedVector2Array()) as PackedVector2Array,
			road_map.get("road-lake", PackedVector2Array()) as PackedVector2Array
		)
	)
	_try_append_crossroad(
		out,
		_pick_road_midpoint(road_map.get("capital", PackedVector2Array()) as PackedVector2Array, 0.50)
	)
	_try_append_crossroad(
		out,
		_pick_road_junction(
			road_map.get("new-east", PackedVector2Array()) as PackedVector2Array,
			road_map.get("new-coast", PackedVector2Array()) as PackedVector2Array
		)
	)
	if out.size() < 4:
		for entry2: Dictionary in ContinentGeography.roads():
			if out.size() >= 4:
				break
			var pts2: PackedVector2Array = entry2.get("points", PackedVector2Array()) as PackedVector2Array
			if pts2.size() < 4:
				continue
			_try_append_crossroad(out, _pick_road_midpoint(pts2, 0.50))
	return out


static func _try_append_crossroad(dst: Array[Vector2], pt: Vector2) -> void:
	if pt == Vector2.ZERO or dst.size() >= 4:
		return
	if not _is_safe_peddler_road_point(pt):
		return
	for existing: Vector2 in dst:
		if existing.distance_squared_to(pt) < 900.0 * 900.0:
			return
	dst.append(pt)


static func _pick_road_junction(primary: PackedVector2Array, secondary: PackedVector2Array) -> Vector2:
	if primary.is_empty() and secondary.is_empty():
		return Vector2.ZERO
	if primary.is_empty():
		return _pick_road_midpoint(secondary, 0.50)
	if secondary.is_empty():
		return _pick_road_midpoint(primary, 0.50)
	var sec_head: Vector2 = secondary[0]
	var sec_tail: Vector2 = secondary[secondary.size() - 1]
	var idx_head: int = _nearest_poly_idx(primary, sec_head)
	var idx_tail: int = _nearest_poly_idx(primary, sec_tail)
	var anchor_idx: int = idx_head
	if primary[idx_tail].distance_squared_to(sec_tail) < primary[idx_head].distance_squared_to(sec_head):
		anchor_idx = idx_tail
	var from_primary: Vector2 = _scan_poly_safe_point(primary, anchor_idx)
	if from_primary != Vector2.ZERO:
		return from_primary
	var sec_anchor: int = 0 if anchor_idx == idx_head else (secondary.size() - 1)
	return _scan_poly_safe_point(secondary, sec_anchor)


static func _pick_road_midpoint(poly: PackedVector2Array, ratio: float) -> Vector2:
	if poly.is_empty():
		return Vector2.ZERO
	var start_idx: int = clampi(roundi(float(poly.size() - 1) * ratio), 0, poly.size() - 1)
	return _scan_poly_safe_point(poly, start_idx)


static func _nearest_poly_idx(poly: PackedVector2Array, target: Vector2) -> int:
	var best_idx: int = 0
	var best_d2: float = INF
	for i: int in range(poly.size()):
		var d2: float = poly[i].distance_squared_to(target)
		if d2 < best_d2:
			best_d2 = d2
			best_idx = i
	return best_idx


static func _scan_poly_safe_point(poly: PackedVector2Array, center_idx: int) -> Vector2:
	if poly.is_empty():
		return Vector2.ZERO
	var n: int = poly.size()
	for radius: int in range(n):
		var i_fwd: int = center_idx + radius
		if i_fwd >= 0 and i_fwd < n:
			var cand_f: Vector2 = _nudge_road_shoulder(poly, i_fwd)
			if cand_f != Vector2.ZERO:
				return cand_f
		if radius > 0:
			var i_bwd: int = center_idx - radius
			if i_bwd >= 0 and i_bwd < n:
				var cand_b: Vector2 = _nudge_road_shoulder(poly, i_bwd)
				if cand_b != Vector2.ZERO:
					return cand_b
	return Vector2.ZERO


static func _nudge_road_shoulder(poly: PackedVector2Array, idx: int) -> Vector2:
	var base_pt: Vector2 = poly[idx]
	if not _is_safe_peddler_road_point(base_pt):
		return Vector2.ZERO
	var prev_pt: Vector2 = poly[maxi(0, idx - 1)]
	var next_pt: Vector2 = poly[mini(poly.size() - 1, idx + 1)]
	var tangent: Vector2 = next_pt - prev_pt
	if tangent.length_squared() > 0.01:
		var normal: Vector2 = Vector2(-tangent.y, tangent.x).normalized()
		for side_sign: float in [1.0, -1.0]:
			var shoulder: Vector2 = base_pt + normal * (10.0 * side_sign)
			if ContinentGeography.road_at(shoulder) and _is_safe_peddler_road_point(shoulder):
				return shoulder
	return base_pt


static func _is_safe_peddler_road_point(pt: Vector2) -> bool:
	if not ContinentGeography.is_land(pt) or ContinentGeography.water_at(pt):
		return false
	for probe_dir: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var probe: Vector2 = pt + probe_dir * PEDDLER_WATER_CLEARANCE
		if not ContinentGeography.is_land(probe) or ContinentGeography.water_at(probe):
			return false
	for expanded: Rect2 in _expanded_region_rects:
		if expanded.has_point(pt):
			return false
	return true


static func _is_land_with_edge_margin(pos: Vector2) -> bool:
	if not ContinentGeography.is_land(pos) or ContinentGeography.water_at(pos):
		return false
	for edge_off: Vector2 in WILD_EDGE_OFFSETS:
		var edge_pt: Vector2 = pos + edge_off
		if not ContinentGeography.is_land(edge_pt) or ContinentGeography.water_at(edge_pt):
			return false
	return true


static func _region_rect_grown(reg_id: StringName, margin: float) -> Rect2:
	var key_str: String = String(reg_id)
	var info_v: Variant = null
	if WorldLayout.REGIONS.has(reg_id):
		info_v = WorldLayout.REGIONS[reg_id]
	elif WorldLayout.REGIONS.has(key_str):
		info_v = WorldLayout.REGIONS[key_str]
	if info_v is Dictionary:
		var r: Rect2i = (info_v as Dictionary).get("rect", Rect2i()) as Rect2i
		if r.size.x > 0 and r.size.y > 0:
			return Rect2(r).grow(margin)
	return Rect2()


static func _is_bandit_brute_camp_zone(pos: Vector2) -> bool:
	var village_safe: Rect2 = _region_rect_grown(&"village", BRUTE_VILLAGE_SAFE_GROW)
	if village_safe.has_area() and village_safe.has_point(pos):
		return false
	var cur_reg: StringName = WorldLayout.region_at(pos)
	if cur_reg == &"deepwood" or cur_reg == &"road":
		return true
	var deepwood_zone: Rect2 = _region_rect_grown(&"deepwood", BRUTE_DEEPWOOD_GROW)
	if deepwood_zone.has_area() and deepwood_zone.has_point(pos):
		return true
	var road_zone: Rect2 = _region_rect_grown(&"road", BRUTE_ROAD_GROW)
	if road_zone.has_area() and road_zone.has_point(pos):
		return true
	return false


static func _pick_safe_camp_enemy_pos(camp_pos: Vector2, preferred_off: Vector2, occupied: Array[Vector2]) -> Vector2:
	var candidates: Array[Vector2] = [preferred_off]
	for off: Vector2 in CAMP_ENEMY_FALLBACK_OFFSETS:
		if off != preferred_off:
			candidates.append(off)
	for off: Vector2 in candidates:
		var cand: Vector2 = camp_pos + off
		if not _is_land_with_edge_margin(cand):
			continue
		var overlaps: bool = false
		for occ: Vector2 in occupied:
			if cand.distance_to(occ) < 28.0:
				overlaps = true
				break
		if not overlaps:
			return cand
	var compact_dir: Vector2 = preferred_off.normalized() if preferred_off.length_squared() > 0.01 else Vector2.RIGHT
	return camp_pos + compact_dir * minf(preferred_off.length(), 18.0)


func _is_open_wild_point(pos: Vector2, min_anchor_clear: float = CAMP_ANCHOR_CLEAR_RADIUS) -> bool:
	_ensure_spatial_exclusions()
	if not _is_land_with_edge_margin(pos):
		return false
	for expanded: Rect2 in _expanded_region_rects:
		if expanded.has_point(pos):
			return false
	var camp_r: float = maxf(0.0, min_anchor_clear)
	if camp_r > 0.0:
		var camp_r_sq: float = camp_r * camp_r
		for anchor: Vector2 in _excluded_camp_anchors:
			if pos.distance_squared_to(anchor) < camp_r_sq:
				return false
		var site_r: float = minf(camp_r, SITE_ANCHOR_CLEAR_RADIUS)
		var site_r_sq: float = site_r * site_r
		for site_pt: Vector2 in _excluded_site_anchors:
			if pos.distance_squared_to(site_pt) < site_r_sq:
				return false
	return true


func _cell_seed(cell: Vector2i) -> int:
	var h: int = (cell.x * 73856093) ^ (cell.y * 19349663) ^ 0x51A7F3
	return absi(h) + 1


func _spawn_gatherable(parent: Node2D, pos: Vector2, entry: Dictionary, flag_id: StringName) -> void:
	var node: Node2D = Node2D.new()
	node.name = String(flag_id)
	node.position = pos
	node.material = NightLightFx.unshaded_material()
	parent.add_child(node)

	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite"
	spr.texture = _gather_texture(str(entry["kind"]))
	spr.offset = Vector2(0.0, -5.0)
	spr.material = NightLightFx.unshaded_material()
	node.add_child(spr)

	var glint: _GatherNightGlint = _GatherNightGlint.new()
	glint.name = "GatherNightGlint"
	glint.z_index = 1
	glint.spark_color = entry.get("color", Color(0.75, 0.96, 0.72, 1.0)) as Color
	glint.material = NightLightFx.unshaded_material()
	node.add_child(glint)

	var label: String = str(entry["label"])
	var verb: String = str(entry.get("verb", "Ambil"))
	var done_word: String = str(entry.get("done", "diambil"))
	var interact: Interactable = _make_interactable(node, "%s %s" % [verb, label], 26.0)
	var item_id: StringName = entry["item"] as StringName
	var qty: int = int(entry["qty"])

	var day_flag: StringName = _daily_flag(flag_id)
	if GameStateStore.ref != null and bool(GameStateStore.ref.get_flag(day_flag, false)):
		spr.modulate = Color(0.55, 0.55, 0.55, 0.35)
		spr.material = null
		glint.visible = false

	interact.interacted.connect(func(_by: Node) -> void:
		var gs: GameStateStore = GameStateStore.ref
		if gs == null:
			return
		var cur_flag: StringName = _daily_flag(flag_id)
		if bool(gs.get_flag(cur_flag, false)):
			if EventsBus.ref != null:
				EventsBus.ref.notification_requested.emit("%s di sini sudah %s hari ini. Datang lagi besok." % [label, done_word])
			return
		gs.set_flag(cur_flag, true)
		if _by is Player:
			var picker: Player = _by as Player
			picker.update_facing(node.global_position - picker.global_position)
			picker.activities.start(picker, "kerja_ambil", false, 1.6, true)
		gs.add_item(item_id, qty)
		spr.modulate = Color(0.55, 0.55, 0.55, 0.35)
		spr.material = null
		glint.visible = false
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"pickup")
		var item_name: String = ItemDatabase.display_name(item_id)
		var msg: String = "%s: +%d %s" % [label, qty, item_name]
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(msg)
		if DisplayServer.get_name() != "headless":
			DamageNumber.spawn(parent, pos + Vector2(0.0, -20.0), "+%d %s" % [qty, item_name], Color(0.55, 0.96, 0.58))
	)


func _spawn_rest_spot(parent: Node2D, pos: Vector2) -> void:
	var spot: Node2D = Node2D.new()
	spot.name = "RestSpot"
	spot.position = pos
	parent.add_child(spot)

	var decor: _CampDecorVisual = _CampDecorVisual.new()
	decor.camp_kind = "rest"
	spot.add_child(decor)

	var fire: CampfireRig = CampfireRig.new()
	spot.add_child(fire)

	var interact: Interactable = _make_interactable(spot, "Istirahat di Api Unggun", 34.0)
	interact.interacted.connect(func(_by: Node) -> void:
		var gs: GameStateStore = GameStateStore.ref
		if gs == null:
			return
		gs.heal_player(9999)
		if gs.get("mp") != null and gs.get("max_mp") != null:
			gs.set("mp", gs.get("max_mp"))
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"heal")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Kamu beristirahat sejenak di api unggun pinggir jalan. HP & MP pulih penuh.")
		if DisplayServer.get_name() != "headless":
			DamageNumber.spawn(parent, pos + Vector2(0.0, -28.0), "HP & MP PULIH", Color(0.45, 0.95, 0.65))
	)


## Memilih 1 tanggapan pelintas dari flag Hexa-Quest aktif (prioritas flag yang punya kalimat khusus untuk jenis pelintas ini).
## Mengembalikan "" bila 0 flag aktif. Murni fungsi statis: tidak memakai RNG spawn sehingga tata letak dunia tetap sama.
static func hexa_traveler_remark(flags: Dictionary, line_idx: int, seed_idx: int) -> String:
	if flags.is_empty():
		return ""
	var specific: Array[String] = []
	var generic: Array[String] = []
	var key_idx: String = str(line_idx)
	for flag_key: String in HEXA_TRAVELER_FLAG_ORDER:
		if not bool(flags.get(flag_key, false)):
			continue
		var by_idx: Dictionary = HEXA_TRAVELER_REMARKS.get(flag_key, {}) as Dictionary
		if by_idx.has(key_idx):
			specific.append(str(by_idx[key_idx]))
		else:
			var dflt: String = str(by_idx.get("_default", ""))
			if not dflt.is_empty():
				generic.append(dflt)
	var pool: Array[String] = specific if not specific.is_empty() else generic
	if pool.is_empty():
		return ""
	return pool[posmod(seed_idx, pool.size())]


static func _region_center_for(reg_id: StringName) -> Vector2:
	var key_str: String = String(reg_id)
	var info_v: Variant = null
	if WorldLayout.REGIONS.has(reg_id):
		info_v = WorldLayout.REGIONS[reg_id]
	elif WorldLayout.REGIONS.has(key_str):
		info_v = WorldLayout.REGIONS[key_str]
	if info_v is Dictionary:
		var r: Rect2i = (info_v as Dictionary).get("rect", Rect2i()) as Rect2i
		if r.size.x > 0 and r.size.y > 0:
			return Rect2(r).get_center()
	return Vector2(INF, INF)


## Kabar langsung pencegatan kafilah/perahu di koridor terdekat (<= 18000 px), permintaan mendesak 14 komoditas,
## atau keramaian Hari Pasar (murni statis, 0 RNG).
static func live_trade_traveler_remark(gs: GameStateStore, near_world_pos: Vector2 = Vector2(INF, INF)) -> String:
	if gs == null:
		return ""
	var is_mkt: bool = gs.is_market_day()
	var has_valid_pos: bool = near_world_pos.is_finite()
	if gs.transport_sim != null:
		var disrupted_list: Array[Dictionary] = gs.transport_sim.get_disrupted_fleets()
		if not disrupted_list.is_empty():
			var picked_fleet: Dictionary = {}
			if has_valid_pos:
				var max_d2: float = NEAR_DISRUPTION_MAX_DIST * NEAR_DISRUPTION_MAX_DIST
				var best_d2: float = max_d2
				for st: Dictionary in disrupted_list:
					var fid: StringName = st.get("id", &"") as StringName
					var anchor: Vector2 = st.get("chokepoint_pos", st.get("pos", Vector2.ZERO)) as Vector2
					if BenuaTrafficController.CURATED_BOAT_SHORE_SPOTS.has(fid):
						anchor = BenuaTrafficController.CURATED_BOAT_SHORE_SPOTS[fid] as Vector2
					var d2: float = near_world_pos.distance_squared_to(anchor)
					if d2 <= best_d2:
						best_d2 = d2
						picked_fleet = st
			else:
				picked_fleet = disrupted_list[0]
			if not picked_fleet.is_empty():
				var fleet_name: String = ContinentGeography.sanitize_text(str(picked_fleet.get("name", "Kafilah Dagang")))
				var going_fwd: bool = bool(picked_fleet.get("going_forward", true))
				var target_reg: StringName = (picked_fleet.get("dest", &"") as StringName) if going_fwd else (picked_fleet.get("origin", &"") as StringName)
				var dst_label: String = ContinentGeography.canonical_region_name(String(target_reg))
				var is_boat: bool = StringName(str(picked_fleet.get("mode", &"cart"))) == &"boat"
				if is_boat:
					if is_mkt:
						return "Kabar Jalur Hari Pasar: \"Padahal lapak Hari Pasar sedang ramai, tetapi %s terhadang di perairan menuju %s - periksa Suar Pantai terdekat!\"" % [fleet_name, dst_label]
					return "Kabar Jalur: \"%s sedang terhadang di perairan menuju %s - warga telah menyalakan Suar Pantai untuk mencari bantuan!\"" % [fleet_name, dst_label]
				if is_mkt:
					return "Kabar Jalur Hari Pasar: \"Padahal alun-alun sudah ramai menyambut Hari Pasar, tetapi %s malah dicegat penjarah di jalur menuju %s!\"" % [fleet_name, dst_label]
				return "Kabar Jalur: \"Hati-hati di depan, %s sedang dicegat penjarah di jalur menuju %s!\"" % [fleet_name, dst_label]
	if gs.economy_sim != null:
		var demands: Array[Dictionary] = gs.economy_sim.get_urgent_demands()
		if not demands.is_empty():
			var chosen_demand: Dictionary = demands[0]
			if has_valid_pos:
				var best_reg_d2: float = INF
				for dm: Dictionary in demands:
					var cand_reg: StringName = dm.get("region_id", &"") as StringName
					var reg_ctr: Vector2 = _region_center_for(cand_reg)
					if reg_ctr.is_finite():
						var rd2: float = near_world_pos.distance_squared_to(reg_ctr)
						if rd2 < best_reg_d2:
							best_reg_d2 = rd2
							chosen_demand = dm
			var dm_reg_id: StringName = chosen_demand.get("region_id", &"") as StringName
			var dm_reg_name: String = ContinentGeography.sanitize_text(
				str(chosen_demand.get("region_name", ContinentGeography.canonical_region_name(String(dm_reg_id))))
			)
			var dm_items: PackedStringArray = PackedStringArray()
			for dm2: Dictionary in demands:
				if (dm2.get("region_id", &"") as StringName) == dm_reg_id and dm_items.size() < 3:
					var iid: StringName = dm2.get("item_id", &"") as StringName
					if iid != &"":
						dm_items.append(ContinentGeography.sanitize_text(ItemDatabase.display_name(iid)))
			if not dm_items.is_empty():
				var items_txt: String = ", ".join(dm_items)
				if is_mkt:
					return "Kabar Niaga Hari Pasar: \"Di tengah ramainya Hari Pasar, lapak %s sedang mencari pasokan mendesak %s dengan harga beli bagus.\"" % [dm_reg_name, items_txt]
				return "Kabar Niaga: \"Pedagang di %s sedang mencari pasokan mendesak %s. Kalau kamu punya stok lebih, harganya sedang bagus di sana.\"" % [dm_reg_name, items_txt]
	if is_mkt:
		return "Kabar Hari Pasar: \"Hari ini Hari Pasar! Rombongan kafilah lima desa memadati jalan raya dan tarif pos tumpangan dipotong separuh.\""
	return ""


func _spawn_traveler_camp(parent: Node2D, pos: Vector2, cell: Vector2i, rng: RandomNumberGenerator) -> void:
	var camp: Node2D = Node2D.new()
	camp.name = "TravelerCamp"
	camp.position = pos
	parent.add_child(camp)

	var tent: StaticBody2D = _make_solid_sprite(TEX_TENT_TRAVELER, Vector2(-18.0, -14.0), Vector2(34.0, 20.0), Vector2(1.45, 1.45))
	camp.add_child(tent)

	var decor: _CampDecorVisual = _CampDecorVisual.new()
	decor.camp_kind = "rest"
	camp.add_child(decor)

	var fire: CampfireRig = CampfireRig.new()
	fire.position = Vector2(22.0, 8.0)
	camp.add_child(fire)

	var line_idx: int = rng.randi() % TRAVELER_LINES.size()
	var gift_flag: StringName = StringName("wild_traveler_gift_%d_%d" % [cell.x, cell.y])
	var interact: Interactable = _make_interactable(camp, "Sapa Pelintas", 38.0)
	interact.interacted.connect(func(_by: Node) -> void:
		var gs: GameStateStore = GameStateStore.ref
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(TRAVELER_LINES[line_idx])
			var hexa_remark: String = hexa_traveler_remark(gs.flags if gs != null else {}, line_idx, cell.x * 31 + cell.y + (gs.world_day if gs != null else 0))
			if not hexa_remark.is_empty():
				EventsBus.ref.notification_requested.emit(hexa_remark)
			var trade_remark: String = live_trade_traveler_remark(gs, pos)
			if not trade_remark.is_empty():
				EventsBus.ref.notification_requested.emit(trade_remark)
		if gs != null and not bool(gs.get_flag(gift_flag, false)):
			gs.set_flag(gift_flag, true)
			gs.add_item(&"bread_mila", 1)
			if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
				AudioService.ref.play_sfx_id(&"pickup")
			if DisplayServer.get_name() != "headless":
				DamageNumber.spawn(parent, pos + Vector2(0.0, -28.0), "+1 Roti Bekal", Color(1.0, 0.88, 0.45))
	)


func _spawn_bandit_camp(parent: Node2D, pos: Vector2, cell: Vector2i, rng: RandomNumberGenerator) -> void:
	if StoryManager.ref != null and StoryManager.ref.is_prolog_tutorial_active():
		return
	var camp: Node2D = Node2D.new()
	camp.name = "BanditCamp"
	camp.position = pos
	parent.add_child(camp)

	var tent: StaticBody2D = _make_solid_sprite(TEX_TENT_BANDIT, Vector2(-18.0, -14.0), Vector2(34.0, 20.0), Vector2(1.45, 1.45))
	camp.add_child(tent)

	var decor: _CampDecorVisual = _CampDecorVisual.new()
	decor.camp_kind = "rest"
	camp.add_child(decor)

	var fire: CampfireRig = CampfireRig.new()
	camp.add_child(fire)

	# Peti hadiah di perkemahan bandit.
	_spawn_hidden_chest(parent, pos + Vector2(-28.0, -14.0), cell, rng)

	# Jejak pengintai yang bisa diperiksa. Indeks dari koordinat sel agar urutan RNG spawn tidak berubah.
	var note_idx: int = absi(cell.x * 31 + cell.y * 17) % BANDIT_CAMP_NOTES.size()
	var note_spot: Node2D = Node2D.new()
	note_spot.name = "CampNote"
	note_spot.position = Vector2(14.0, 6.0)
	camp.add_child(note_spot)
	var note_interact: Interactable = _make_interactable(note_spot, "Periksa Sisa Perkemahan", 20.0)
	note_interact.interacted.connect(func(_by: Node) -> void:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(BANDIT_CAMP_NOTES[note_idx])
	)

	# 1-2 bandit menjaga perkemahan. Di koridor Hutan Dalam (deepwood) & Jalan Raya Lama (road),
	# sebagian besar pos dijaga duet Pemanah Bandit + Bandit Kekar agar regu BanditBrain aktif
	# serta selaras dengan Bestiary (map_deepwood) dan komisi pengawalan kafilah.
	var count: int = 1 + (rng.randi() % 2)
	var use_brute_squad: bool = _is_bandit_brute_camp_zone(pos) and posmod(cell.x * 13 + cell.y * 29, 3) != 0
	if use_brute_squad:
		count = 2
	var occupied: Array[Vector2] = []
	for i: int in range(count):
		var enemy: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
		if enemy == null:
			continue
		if i == 0:
			enemy.data = BANDIT_ARCHER_DATA
		elif use_brute_squad:
			enemy.data = BANDIT_BRUTE_DATA
			enemy.pack_limit = 1
		else:
			enemy.data = BANDIT_RAIDER_DATA
		var preferred_off: Vector2 = Vector2(36.0, 18.0) if i == 0 else Vector2(-38.0, 18.0)
		var spawn_pos: Vector2 = _pick_safe_camp_enemy_pos(pos, preferred_off, occupied)
		occupied.append(spawn_pos)
		enemy.position = spawn_pos
		parent.add_child(enemy)


func _spawn_ancient_ruin(parent: Node2D, pos: Vector2, cell: Vector2i, rng: RandomNumberGenerator) -> void:
	var ruin: Node2D = Node2D.new()
	ruin.name = "AncientRuin_%d_%d" % [cell.x, cell.y]
	ruin.position = pos
	parent.add_child(ruin)

	var decor: _RuinDecorVisual = _RuinDecorVisual.new()
	ruin.add_child(decor)

	var altar: StaticBody2D = _make_solid_sprite(TEX_RUIN_ALTAR, Vector2(0.0, -6.0), Vector2(18.0, 12.0))
	ruin.add_child(altar)

	for p_off: Vector2 in [Vector2(-38.0, -24.0), Vector2(38.0, -24.0), Vector2(-38.0, 20.0), Vector2(38.0, 20.0)]:
		var pillar: StaticBody2D = _make_solid_sprite(TEX_RUIN_PILLAR, p_off, Vector2(14.0, 10.0))
		ruin.add_child(pillar)

	# Prasasti / Altar Kuno yang bisa diperiksa untuk lore + bonus EXP 1x.
	var lore_idx: int = rng.randi() % RUIN_LORE.size()
	var lore_flag: StringName = StringName("wild_ruin_lore_%d_%d" % [cell.x, cell.y])
	var interact: Interactable = _make_interactable(ruin, "Periksa Prasasti Kuno", 36.0)
	interact.interacted.connect(func(_by: Node) -> void:
		var gs: GameStateStore = GameStateStore.ref
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(RUIN_LORE[lore_idx])
		if gs != null and not bool(gs.get_flag(lore_flag, false)):
			gs.set_flag(lore_flag, true)
			gs.grant_rewards(25, 0)
			if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
				AudioService.ref.play_sfx_id(&"pickup")
			if DisplayServer.get_name() != "headless":
				DamageNumber.spawn(parent, pos + Vector2(0.0, -32.0), "+25 EXP", Color(0.62, 0.85, 1.0))
	)

	# Peti kuno di dalam reruntuhan.
	var chest: ChestProp = CHEST_SCENE.instantiate() as ChestProp
	if chest != null:
		var loot: Dictionary = RUIN_LOOT[rng.randi() % RUIN_LOOT.size()]
		chest.chest_id = StringName("wild_ruin_chest_%d_%d" % [cell.x, cell.y])
		chest.reward_item_id = loot["item"] as StringName
		chest.reward_qty = int(loot["qty"])
		chest.reward_gold = int(loot["gold"])
		chest.position = pos + Vector2(0.0, -28.0)
		_attach_chest_night_glint(chest)
		parent.add_child(chest)

	# 1-2 penjaga reruntuhan (tengkorak, wisp, atau golem).
	var pool: Array[EnemyData] = [SKEL_DATA, WISP_DATA, GOLEM_DATA]
	var count: int = 1 + (rng.randi() % 2)
	for i: int in range(count):
		var enemy: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
		if enemy == null:
			continue
		enemy.data = pool[rng.randi() % pool.size()]
		enemy.position = pos + Vector2(48.0 if i == 0 else -48.0, 22.0)
		parent.add_child(enemy)


func _spawn_hidden_chest(parent: Node2D, pos: Vector2, cell: Vector2i, rng: RandomNumberGenerator) -> void:
	var chest: ChestProp = CHEST_SCENE.instantiate() as ChestProp
	if chest == null:
		return
	var loot: Dictionary = CHEST_LOOT[rng.randi() % CHEST_LOOT.size()]
	chest.chest_id = StringName("wild_chest_%d_%d" % [cell.x, cell.y])
	chest.reward_item_id = loot["item"] as StringName
	chest.reward_qty = int(loot["qty"])
	chest.reward_gold = int(loot["gold"])
	chest.position = pos
	_attach_chest_night_glint(chest)
	parent.add_child(chest)


func _attach_chest_night_glint(chest: ChestProp) -> void:
	if chest == null:
		return
	chest.material = NightLightFx.unshaded_material()
	var glint: _ChestNightGlint = _ChestNightGlint.new()
	glint.name = "HiddenChestGlint"
	glint.chest_id = chest.chest_id
	glint.z_index = 1
	glint.material = NightLightFx.unshaded_material()
	chest.add_child(glint)


func _make_interactable(parent: Node2D, label: String, radius: float) -> Interactable:
	var inter: Interactable = Interactable.new()
	inter.name = "Interactable"
	inter.collision_layer = 64
	inter.collision_mask = 0
	inter.prompt_key = label
	var shape: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	inter.add_child(shape)
	parent.add_child(inter)
	return inter


func _make_solid_sprite(tex: Texture2D, pos: Vector2, col_size: Vector2, spr_scale: Vector2 = Vector2.ONE) -> StaticBody2D:
	var body: StaticBody2D = StaticBody2D.new()
	body.position = pos
	body.collision_mask = 0
	var spr: Sprite2D = Sprite2D.new()
	spr.texture = tex
	spr.scale = spr_scale
	body.add_child(spr)
	var col: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = col_size
	col.shape = rect
	col.position = Vector2(0.0, 4.0)
	body.add_child(col)
	return body


func _daily_flag(base_flag: StringName) -> StringName:
	var day: int = 0
	if GameStateStore.ref != null:
		day = GameStateStore.ref.world_day
	return StringName("%s_d%d" % [String(base_flag), day])


## Menghapus flag gatherable harian kedaluwarsa (`wild_gather_[road_]<x>_<y>[_<i>]_d<hari>`)
## ketika `hari != gs.world_day` tanpa menyentuh flag permanen maupun flag cerita.
static func prune_old_flags(gs: GameStateStore) -> void:
	if gs == null or gs.flags.is_empty():
		return
	var cur_day: int = gs.world_day
	if _daily_flag_regex == null:
		_daily_flag_regex = RegEx.new()
		_daily_flag_regex.compile("^wild_gather_(?:road_-?\\d+_-?\\d+|-?\\d+_-?\\d+_\\d+)_d(-?\\d+)$")
	var stale_keys: Array[Variant] = []
	for raw_k: Variant in gs.flags.keys():
		var k_str: String = String(raw_k)
		if not k_str.begins_with("wild_gather_"):
			continue
		var m: RegExMatch = _daily_flag_regex.search(k_str)
		if m == null:
			continue
		var day_str: String = m.get_string(1)
		if day_str.is_valid_int() and day_str.to_int() != cur_day:
			stale_keys.append(raw_k)
	for rk: Variant in stale_keys:
		gs.flags.erase(rk)


func _prune_old_encounter_flags(gs: GameStateStore) -> void:
	prune_old_flags(gs)


func _gather_texture(kind: String) -> Texture2D:
	match kind:
		"mushroom":
			return TEX_GATHER_MUSHROOM
		"ore":
			return TEX_GATHER_ORE
		"wood":
			return TEX_GATHER_WOOD
		_:
			return TEX_GATHER_HERB


func _spawn_ambient_particles(parent: Node2D, center: Vector2) -> void:
	if GameStateStore.ref != null and not GameStateStore.ref.visual_quality_high:
		return
	var p: CPUParticles2D = CPUParticles2D.new()
	p.name = "AmbientLeafMotes"
	p.position = center
	p.amount = 10
	p.lifetime = 5.5
	p.preprocess = 0.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(CELL_SIZE * 0.45, CELL_SIZE * 0.45)
	p.direction = Vector2(1.0, 0.35)
	p.spread = 35.0
	p.gravity = Vector2(0.0, 4.0)
	p.initial_velocity_min = 6.0
	p.initial_velocity_max = 16.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 2.5
	p.color = Color(0.88, 0.96, 0.72, 0.65)
	p.z_index = 4
	parent.add_child(p)


class _CampDecorVisual extends Node2D:
	var camp_kind: String = "rest"

	func _draw() -> void:
		# Alas tanah piksel bertingkat (tanpa lingkaran vektor mulus)
		draw_rect(Rect2(-22.0, -10.0, 44.0, 24.0), Color(0.46, 0.36, 0.24, 0.28))
		draw_rect(Rect2(-16.0, -14.0, 32.0, 32.0), Color(0.46, 0.36, 0.24, 0.28))
		draw_rect(Rect2(-14.0, -8.0, 28.0, 18.0), Color(0.38, 0.29, 0.19, 0.32))
		# Batang kayu duduk di sebelah api unggun
		draw_rect(Rect2(-24.0, 10.0, 20.0, 5.0), Color(0.45, 0.29, 0.16))
		draw_rect(Rect2(-24.0, 10.0, 20.0, 2.0), Color(0.58, 0.39, 0.23))


class _RuinRuneOverlay extends Node2D:
	func _draw() -> void:
		# Lingkaran rune sian bercahaya tipis di tengah & ukiran prasasti (tetap terbaca tajam di malam hari)
		draw_arc(Vector2.ZERO, 16.0, 0.0, TAU, 24, Color(0.45, 0.82, 0.96, 0.55), 2.0)
		draw_rect(Rect2(-3.0, -10.0, 6.0, 2.0), Color(0.52, 0.88, 1.0, 0.85))
		draw_rect(Rect2(-3.0, -6.0, 6.0, 2.0), Color(0.52, 0.88, 1.0, 0.70))


class _RuinDecorVisual extends Node2D:
	func _ready() -> void:
		var rune_overlay: _RuinRuneOverlay = _RuinRuneOverlay.new()
		rune_overlay.name = "RuinRuneOverlay"
		rune_overlay.z_index = 1
		rune_overlay.material = NightLightFx.unshaded_material()
		add_child(rune_overlay)

	func _draw() -> void:
		# Lantai batu kuno retak
		draw_rect(Rect2(-46.0, -34.0, 92.0, 68.0), Color(0.38, 0.40, 0.42, 0.55))
		draw_rect(Rect2(-38.0, -26.0, 76.0, 52.0), Color(0.46, 0.49, 0.50, 0.65))
		# Empat pilar batu patah (kiri-atas, kanan-atas, kiri-bawah, kanan-bawah)
		var pillars: Array[Vector2] = [
			Vector2(-38.0, -28.0),
			Vector2(30.0, -28.0),
			Vector2(-38.0, 16.0),
			Vector2(30.0, 16.0),
		]
		for p: Vector2 in pillars:
			draw_rect(Rect2(p.x, p.y - 18.0, 10.0, 22.0), Color(0.54, 0.56, 0.58))
			draw_rect(Rect2(p.x, p.y - 18.0, 10.0, 4.0), Color(0.68, 0.70, 0.72))
			# Lumut di pangkal pilar
			draw_rect(Rect2(p.x + 1.0, p.y - 2.0, 8.0, 4.0), Color(0.26, 0.48, 0.28, 0.85))
		# Batu prasasti di tengah
		draw_rect(Rect2(-6.0, -14.0, 12.0, 18.0), Color(0.48, 0.52, 0.56))


class _GatherNightGlint extends Node2D:
	var spark_color: Color = Color(0.75, 0.96, 0.72, 1.0)

	func _draw() -> void:
		draw_rect(Rect2(2.0, -11.0, 3.0, 1.0), Color(spark_color.r, spark_color.g, spark_color.b, 0.42))
		draw_rect(Rect2(3.0, -12.0, 1.0, 3.0), Color(spark_color.r, spark_color.g, spark_color.b, 0.42))
		draw_rect(Rect2(3.0, -11.0, 1.0, 1.0), Color(1.0, 0.99, 0.94, 0.85))


class _ChestNightGlint extends Node2D:
	var chest_id: StringName = &""

	func _ready() -> void:
		material = NightLightFx.unshaded_material()
		_sync_opened()
		var parent_node: Node = get_parent()
		if parent_node != null:
			var inter: Interactable = parent_node.get_node_or_null(^"Interactable") as Interactable
			if inter != null and not inter.interacted.is_connected(_on_chest_interacted):
				inter.interacted.connect(_on_chest_interacted)

	func _on_chest_interacted(_by: Node) -> void:
		_sync_opened()

	func _sync_opened() -> void:
		var opened: bool = (
			chest_id != &""
			and GameStateStore.ref != null
			and bool(GameStateStore.ref.get_flag(chest_id, false))
		)
		visible = not opened

	func _draw() -> void:
		# Titik kilau unshaded halus ala BiomeForageNode + pendar kunci kuningan agar peti terbaca di malam gelap
		draw_rect(Rect2(3.0, -17.0, 3.0, 1.0), Color(1.0, 0.88, 0.46, 0.46))
		draw_rect(Rect2(4.0, -18.0, 1.0, 3.0), Color(1.0, 0.88, 0.46, 0.46))
		draw_rect(Rect2(4.0, -17.0, 1.0, 1.0), Color(1.0, 0.98, 0.90, 0.88))
		draw_rect(Rect2(-1.0, -10.0, 2.0, 1.0), Color(1.0, 0.84, 0.42, 0.62))

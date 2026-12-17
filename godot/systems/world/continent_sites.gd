class_name ContinentSites
extends Node2D
## Klaster lokal dari data dunia; pemanggil mengirim posisi dunia tiap 0,25 detik.
## Menyediakan penataan prop berlapis serta titik inspeksi interaktif (ReadableProp)
## untuk seluruh 6 landmark dan 16 klaster lingkungan Benua Lumina.

const DESIGN_PATH: String = "res://data/world/benua_design.json"
const TREE_SCENE: PackedScene = preload("res://systems/world/sprout_tree.tscn")
const ANIMAL_SCENE: PackedScene = preload("res://systems/world/ambient_animal.tscn")
const SEAT_SCRIPT: Script = preload("res://systems/world/seat_interactable.gd")
const FONT: Font = preload("res://assets/art/ui/lumina_pixel.fnt")
const SPAWN_DISTANCE: float = 900.0
const REMOVE_DISTANCE: float = 1200.0
const SHARED_SITE_LIGHT_SIZE: int = 96

static var _shared_site_light_tex: GradientTexture2D = null
static var _tex_cache: Dictionary = {}
static var _scene_cache: Dictionary = {}

## Cerita lingkungan interaktif (2-3 baris) untuk 6 landmark & 16 klaster aktivitas.
const SITE_LORE: Dictionary = {
	"ruins": {
		"prompt": "Amati",
		"prop": "props/prop_runestone.png",
		"col": Vector2(14.0, 8.0),
		"lines": [
			"Akar pohon purba yang membatu membelah fondasi pualam istana Kerajaan Aurel, sisa keruntuhan Perang Akar dari seribu tahun silam.",
			"Di balik lumut tebal pada ambang gerbang masih terukir lambang obor Ordo Penjaga Cahaya, pola yang terasa sangat akrab dengan kepingan lencana kuningan tua.",
			"Jejak sepatu baru di debu lantai batu menandakan penyelidik atau pemburu kristal gelap belum lama ini menyusuri lorong luar reruntuhan.",
		],
	},
	"fort": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Dinding batu Benteng Sendaru masih menyimpan bekas barikade berat peninggalan Perang Akar yang dulu menahan garis tepian rawa tenggara.",
			"Di celah tiang menara terselip pasak pengintaian berstempel resimen Panglima Gandewa, lengkap dengan goresan kapur jadwal ronda pekan ini.",
			"Sisa abu perbekalan yang dingin menandakan pasukan pengintai Ibu Kota baru saja memantau pergerakan jalur rawa dan kapal pesisir dari tempat ini.",
		],
	},
	"tower": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Bekas pos jaga kayu dan batu di ambang Hutan Dalam ini dulu memantau batas rimba agar warga Desa Lumina tidak tersesat saat kabut turun.",
			"Kini anak tangganya dipenuhi jelaga bekas obor ter milik bandit penjarah yang pernah memakai menara ini untuk mengintai jalur selatan.",
			"Pada pangkal tiang kayu terdapat goresan cakar dalam milik satwa hutan yang makin gelisah karena cahaya kristal di pedalaman meredup.",
		],
	},
	"lighthouse": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Di meja batu dekat kaki mercusuar tersimpan buku catatan minyak lentera usang dan lentera sinyal berkerak garam laut.",
			"Lembar terakhir memuat sandi kedip tiga kali untuk sekoci malam di luar dermaga resmi, selaras dengan desas-desus mengenai Nahkoda Pandu di Desa Pesisir.",
			"Catatan pinggir bertinta biru menyebut kapal utusan Duta Soraya dari Benua Timur tengah mencari serpihan kristal karena kristal negeri mereka ikut padam.",
		],
	},
	"stones": {
		"prompt": "Amati",
		"prop": "props/prop_runestone.png",
		"col": Vector2(14.0, 8.0),
		"lines": [
			"Sembilan bongkah batu purba berdiri melingkar di inti rimba, permukaannya diselimuti lumut lumen yang dulu berpendar biru lembut sepanjang malam.",
			"Di sisi luar lingkaran, lumut lumen tampak mengering dan meredup, gejala yang sama dengan yang dikhawatirkan Nimas di Desa Rempah dan dicatat Kinanti di Distrik Akademi.",
			"Jika telinga didekatkan ke batu tengah, terdengar getaran halus dari bawah tanah, seolah urat kristal di kedalaman terusik pengerukan liar.",
		],
	},
	"tree": {
		"prompt": "Amati",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Pohon tua raksasa ini berdiri tepat di batas peralihan antara rimba selatan dan hamparan Padang Angin, menjadi patokan arah sejak zaman leluhur desa.",
			"Pada dahan rendahnya terikat puluhan potongan kain warna-warni dari pengelana, pemburu, dan kurir desa sebagai penanda jalur pulang saat kabut sore turun.",
			"Sebilah kain biru kusam berikat tali rami tampak baru saja dipasang pengintai Balai Pemburu Tapak Senja yang memantau pergerakan satwa liar.",
		],
	},
	"activity-1": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Kincir kayu dan petak gandum di pinggiran Desa Lumina ini menyuplai tepung harian bagi dapur warga serta sup hangat di kedai Bu Rina.",
			"Karung gandum di dekat lumbung dicap tanggal panen terbaru, tetapi sebagian pagar ladang tampak baru saja ditambal setelah diganggu satwa liar.",
			"Catatan kapur di papan lumbung menyebut kiriman gandum tambahan dari Pak Joko di Padang Angin makin sering tertahan oleh pemeriksaan di jalan.",
		],
	},
	"activity-2": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Petak pangan dan lumbung penyimpanan di pinggiran Desa Pertanian ini dirawat warga di bawah arahan Bu Prapti.",
			"Di sisi gerobak tertera daftar setoran pajak hasil panen dan jatah ransum yang diminta Panglima Gandewa serta Bendahara Dananjaya.",
			"Beberapa karung tanpa cap bea cukai ditumpuk terpisah di sudut teduh, disisihkan diam-diam untuk dikirim kepada dapur umum Kang Jati dan Guru Lestari di Kota Bawah.",
		],
	},
	"activity-3": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Kotak-kotak kebun berundak di luar Desa Rempah ini penuh herba wangi, jahe hutan, dan bunga lentera yang biasa diteliti Nimas.",
			"Beberapa baris bunga lentera di sisi timur tampak layu sebelum mekar, padahal tanahnya lembap dan tidak terserang hama biasa.",
			"Sebuah papan catatan Nimas meminta siapa pun yang melihat pengerukan serpihan kristal di hulu segera memberi kabar ke Desa Rempah.",
		],
	},
	"activity-4": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Padang rumput terbuka dan lumbung pakan di tepi Desa Ternak ini tempat penggembala merawat ternak sekaligus menyiapkan hewan beban kafilah.",
			"Tumpukan jerami dan tali kekang masih menyimpan debu jalur tikus timur yang kerap ditempuh rombongan dagang Juragan Mahesa.",
			"Di balik papan lumbung tertempel daftar muatan peti berat tanpa stempel gerbang, tanda sebagian barang tidak melewati pos Kapten Bratasena.",
		],
	},
	"activity-5": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Tambatan kayu di pesisir luar Desa Pesisir ini dipenuhi rak pengasapan ikan, jala basah, dan aroma garam laut dari teluk timur.",
			"Buku log nelayan di dekat tiang tambat mencatat pasang surut sekaligus dua catatan kecil tentang sekoci tanpa lentera yang merapat lewat tengah malam.",
			"Para nelayan memilih diam ketika ditanya mengenai muatan peti kayu berat yang diizinkan bersandar atas sepengetahuan Nahkoda Pandu.",
		],
	},
	"activity-6": {
		"prompt": "Baca",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Penginapan tepi Jalan Raya Lama ini menjadi persinggahan utama para kusir, pengelana, dan kurir antara Kota Lumina dan desa-desa selatan.",
			"Papan kabar di depan serambi penuh catatan pelancong: harga gandum di Distrik Pasar melonjak dan patroli Garda Surya makin sering melintas.",
			"Aroma sup hangat dan kayu bakar dari dapur memberi rasa aman sejenak sebelum perjalanan dilanjutkan menembus senja.",
		],
	},
	"activity-7": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Kemah kecil di tepian rimba ini kerap dipakai pemburu Desa Lumina dan anggota Balai Pemburu Tapak Senja sebelum masuk ke Hutan Dalam.",
			"Di tanah dekat bara api tergores peta jalur aman untuk menghindari kabut pekat dan sarang satwa gelisah di sekitar Menara Pengawas Runtuh.",
			"Pesan singkat yang ditinggalkan Pemburu Raka dan Pemburu Dirga mengingatkan agar obor selalu dijaga menyala selepas matahari condong.",
		],
	},
	"activity-8": {
		"prompt": "Amati",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Dermaga kayu sunyi di tepi barat Danau Cermin ini menghadap langsung ke permukaan air tenang yang memantulkan langit seperti kaca.",
			"Bubu ikan dan keranjang pancing warga tergantung rapi, menandakan perairan di sini tetap jernih dibandingkan hilir Rawa Senja.",
			"Dari ujung papan dermaga, siluet pulau Kuil Penjaga Cahaya tampak samar di kejauhan saat kabut pagi perlahan menipis.",
		],
	},
	"activity-9": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Pos kafilah di koridor utama menuju Ibu Kota Kerajaan ini menjadi titik temu rombongan dagang Juragan Mahesa dan kurir Serikat Dagang.",
			"Di sisi tenda terselip salinan surat izin jalur cepat bertanda tangan Wakil Dewan Widya serta sisa bara perapian yang masih hangat.",
			"Para kusir berbisik tentang seorang juru ukur jalan berpakaian sederhana yang sering mencatat harga pangan di sini, tanpa tahu ia sebenarnya Pangeran Cakra.",
		],
	},
	"activity-10": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Gerobak dagang berstempel Serikat Dagang milik Saudagar Prawira ini terperosok dengan poros roda patah di bahu jalan.",
			"Karung gandum yang tumpah tampak sudah sebagian dipindahkan terburu-buru, menyisakan lembar nota utang pangan Desa Pertanian yang basah embun.",
			"Di sela papan retak juga menempel debu biru pucat halus, tanda gerobak ini sempat menyembunyikan serpihan kristal di bawah tumpukan gandum.",
		],
	},
	"activity-11": {
		"prompt": "Amati",
		"prop": "props/prop_tombstone.png",
		"col": Vector2(14.0, 8.0),
		"lines": [
			"Makam batu berlumut ini berdiri sunyi di jalur samping Hutan Dalam, jauh dari hiruk pikuk jalan dagang utama.",
			"Pada nisan batunya terukir lentera kecil dan tulisan pudar: 'Bagi para penjaga jalur selatan yang menjaga pelita tetap menyala.'",
			"Setangkai bunga liar segar di ambang tangga menunjukkan masih ada sesepuh desa sekitar yang diam-diam datang berziarah.",
		],
	},
	"activity-12": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Tumpukan kayu bakar yang belum habis terbakar dan pasak pagar yang patah menandakan rombongan di sini berkemas sangat tergesa-gesa.",
			"Di tanah lembap tercetak jejak sepatu bot berat dan bekas roda peti yang ditarik menuju Reruntuhan Kota Kuno Aurel.",
			"Robekan kain pembungkus berbau belerang dan debu kristal tertinggal di semak, bekas malam persinggahan para pemburu kristal gelap.",
		],
	},
	"activity-13": {
		"prompt": "Amati",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Undakan batu di sisi Padang Angin ini memecah arus anak sungai yang mengalir jernih menuju lembah Sungai Senja.",
			"Bangku kayu sederhana di tepinya kerap dipakai gembala serta Pengintai Lintang untuk rehat sambil mengamati pergerakan jalur timur.",
			"Gemericik air membantu meredam deru angin padang, meski arus atas belakangan membawa sedikit serpihan lumut kering dari hulu.",
		],
	},
	"activity-14": {
		"prompt": "Amati",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Dari hamparan batu tebing rendah ini, bentangan jalan timur menuju Desa Ternak, pelabuhan pesisir, dan siluet menara Ibu Kota Kerajaan tampak jelas.",
			"Bangku kayu tua di tepiannya dipenuhi goresan inisial para kusir kafilah yang sering berhenti membaca arah angin laut.",
			"Pada malam yang cerah, kerlip lentera Mercusuar Tua Tanjung Timur kadang terlihat samar jauh di garis ufuk tenggara.",
		],
	},
	"activity-15": {
		"prompt": "Amati",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Hamparan bunga liar di kantong sunyi Padang Angin ini menjadi tempat warga Desa Lumina memetik kelopak untuk teh herbal dan hiasan rumah.",
			"Hembusan angin timur membawa wangi bunga hingga ke pinggiran desa, menciptakan suasana hangat setiap menjelang sore.",
			"Di sela rumpun bunga tampak bekas keranjang anyaman dan jejak langkah ringan warga yang memetik kelopak pagi tadi.",
		],
	},
	"activity-16": {
		"prompt": "Periksa",
		"prop": "props/prop_signpost.png",
		"col": Vector2(12.0, 6.0),
		"lines": [
			"Tanah lembap di jalur peralihan hutan dan lembah sungai ini dipenuhi jejak kaki rusa serta kelinci yang berlari menjauhi rimba pedalaman.",
			"Para pemburu mencatat satwa liar makin sering turun mendekati tepian sungai setiap kali getaran halus terasa dari arah Gua Batu dan Rawa Senja.",
			"Pada sebatang ranting patah tergantung sehelai bulu halus dan takik pisau pemburu sebagai penanda arah kembali ke jalan utama.",
		],
	},
}

var _records: Array[Dictionary] = []
var _active: Dictionary = {}
var _loaded: bool = false
var _last_lights_enabled: bool = true
var _last_halo_strength: float = -1.0


func _ready() -> void:
	_last_lights_enabled = _should_enable_site_lights()
	_last_halo_strength = _site_halo_strength()
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_visual_quality_changed)
		if EventsBus.ref.has_signal(&"time_of_day_changed") and not EventsBus.ref.time_of_day_changed.is_connected(_on_time_of_day_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_of_day_changed)


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_visual_quality_changed)
		if EventsBus.ref.has_signal(&"time_of_day_changed") and EventsBus.ref.time_of_day_changed.is_connected(_on_time_of_day_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_of_day_changed)


func _on_visual_quality_changed(_high: bool) -> void:
	_sync_active_site_lights(true)


func _on_time_of_day_changed(_hour: float) -> void:
	_sync_active_site_lights(false)


func _read_design() -> void:
	_loaded = true
	var data: Dictionary = ContinentGeography.data()
	if data.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DESIGN_PATH))
		if not parsed is Dictionary:
			push_error("Data lokasi benua tidak dapat dibaca.")
			return
		data = parsed
	for group: String in ["landmarks", "activities"]:
		for record_v: Variant in data.get(group, []):
			if record_v is Dictionary:
				_records.append(record_v as Dictionary)


func update_at(world_pos: Vector2) -> void:
	if not _loaded:
		_read_design()
	_sync_active_site_lights(false)
	for record: Dictionary in _records:
		var coords: Array = record["position"]
		var point: Vector2 = Vector2(float(coords[0]), float(coords[1]))
		var distance: float = point.distance_to(world_pos)
		var id: String = str(record["id"])
		if distance <= SPAWN_DISTANCE and not _active.has(id):
			var site: Node2D = Node2D.new()
			site.name = id.replace("-", "_")
			site.y_sort_enabled = true
			add_child(site)
			site.global_position = point
			_active[id] = site
			_populate(site, record)
		elif distance > REMOVE_DISTANCE and _active.has(id):
			var old: Node2D = _active[id] as Node2D
			remove_child(old)
			old.queue_free()
			_active.erase(id)
		if _active.has(id):
			var site: Node2D = _active[id] as Node2D
			var label: Label = site.get_node_or_null("NamaLokasi") as Label
			if label != null:
				label.visible = distance < 110.0


static func _get_cached_texture(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var tex: Texture2D = ResourceLoader.load(path) as Texture2D
	_tex_cache[path] = tex
	return tex


static func building(parent: Node2D, kind: String, at: Vector2, node_name: String) -> Node2D:
	var path: String = "res://maps/buildings/layered_%s.tscn" % kind
	var packed: PackedScene = null
	if _scene_cache.has(path):
		packed = _scene_cache[path] as PackedScene
	else:
		packed = ResourceLoader.load(path) as PackedScene
		_scene_cache[path] = packed
	assert(packed != null, "Bangunan tidak tersedia: " + path)
	var node: Node2D = packed.instantiate() as Node2D
	node.name = node_name
	node.position = at
	parent.add_child(node)
	return node


static func prop(parent: Node2D, file: String, at: Vector2, collision: Vector2 = Vector2.ZERO, depth: int = 0) -> void:
	var path: String = "res://assets/art/" + file
	var texture: Texture2D = _get_cached_texture(path)
	if texture == null:
		return
	var in_editor: bool = Engine.is_editor_hint()
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = texture
	sprite.offset.y = -float(texture.get_height()) * 0.5
	sprite.z_index = depth
	if collision == Vector2.ZERO:
		sprite.position = at
		parent.add_child(sprite)
		if in_editor:
			sprite.owner = parent
		return
	var body: StaticBody2D = StaticBody2D.new()
	body.position = at
	body.collision_mask = 0
	parent.add_child(body)
	if in_editor:
		body.owner = parent
	body.add_child(sprite)
	if in_editor:
		sprite.owner = parent
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = collision
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = shape
	collider.position.y = -collision.y * 0.5
	body.add_child(collider)
	if in_editor:
		collider.owner = parent
	if file.contains("bench") or file.contains("chair"):
		var seat: Area2D = Area2D.new()
		seat.name = "SeatInteractable"
		seat.collision_layer = 64
		seat.collision_mask = 0
		seat.set_script(SEAT_SCRIPT)
		body.add_child(seat)
		if in_editor:
			seat.owner = parent
		var area: CollisionShape2D = CollisionShape2D.new()
		var circle: CircleShape2D = CircleShape2D.new()
		circle.radius = maxf(18.0, collision.x * 0.55)
		area.shape = circle
		seat.add_child(area)
		if in_editor:
			area.owner = parent


static func _prop_safe(site: Node2D, file: String, at: Vector2, collision: Vector2 = Vector2.ZERO, depth: int = 0) -> void:
	if collision != Vector2.ZERO and _on_road(site, at, maxf(14.0, collision.x * 0.5)):
		return
	prop(site, file, at, collision, depth)


static func nature(parent: Node2D, node_name: String, kind: String, at: Vector2) -> void:
	var node: NatureProp = NatureProp.new()
	node.name = node_name
	node.prop_kind = kind
	node.position = at
	node.collision_mask = 0
	parent.add_child(node)
	if Engine.is_editor_hint():
		node.owner = parent


static func _nature_safe(site: Node2D, node_name: String, kind: String, at: Vector2, half_width: float = 18.0) -> void:
	if _on_road(site, at, half_width):
		return
	nature(site, node_name, kind, at)


static func tree(parent: Node2D, at: Vector2, variant: String) -> void:
	var node: Node2D = TREE_SCENE.instantiate() as Node2D
	node.position = at
	node.set("variant", variant)
	parent.add_child(node)
	if Engine.is_editor_hint():
		node.owner = parent


static func animal(parent: Node2D, node_name: String, species: String, at: Vector2) -> void:
	var node: Node2D = ANIMAL_SCENE.instantiate() as Node2D
	node.name = node_name
	node.position = at
	node.set("species", species)
	parent.add_child(node)
	if Engine.is_editor_hint():
		node.owner = parent


static func dock(parent: Node2D, at: Vector2) -> void:
	# Dek walkable; hanya tiang menjadi penghalang, bukan seluruh dermaga.
	prop(parent, "swamp/swamp_pier_dock_deck.png", at, Vector2.ZERO, -1)
	prop(parent, "swamp/swamp_pier_dock_posts.png", at)
	_prop_safe(parent, "props/river_fish_trap.png", at + Vector2(-58, 0), Vector2(20, 12))


static func _should_enable_site_lights() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return true
	if not gs.visual_quality_high:
		return false
	var h: float = fposmod(gs.world_hour, 24.0)
	if h >= 8.0 and h <= 16.5:
		return false
	return true


static func _site_halo_strength() -> float:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return 1.0
	var h: float = fposmod(gs.world_hour, 24.0)
	if h >= 18.5 or h < 5.5:
		return 1.0
	if h > 16.5 and h < 18.5:
		return (h - 16.5) / 2.0
	if h >= 5.5 and h < 8.0:
		return 1.0 - (h - 5.5) / 2.5
	return 0.0


static func _get_shared_site_light_texture() -> GradientTexture2D:
	if _shared_site_light_tex == null:
		var gradient: Gradient = Gradient.new()
		gradient.colors = PackedColorArray([Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0)])
		gradient.offsets = PackedFloat32Array([0.0, 1.0])
		var texture: GradientTexture2D = GradientTexture2D.new()
		texture.gradient = gradient
		texture.width = SHARED_SITE_LIGHT_SIZE
		texture.height = SHARED_SITE_LIGHT_SIZE
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5, 0.5)
		texture.fill_to = Vector2(1.0, 0.5)
		_shared_site_light_tex = texture
	return _shared_site_light_tex


func _sync_active_site_lights(force: bool = false) -> void:
	var want_on: bool = _should_enable_site_lights()
	var halo_k: float = _site_halo_strength()
	if not force and want_on == _last_lights_enabled and absf(halo_k - _last_halo_strength) < 0.02:
		return
	_last_lights_enabled = want_on
	_last_halo_strength = halo_k
	var halo_vis: bool = halo_k > 0.01
	for site_v: Variant in _active.values():
		var site: Node2D = site_v as Node2D
		if site == null or not is_instance_valid(site):
			continue
		if site.has_meta(&"_site_lights"):
			var list_v: Variant = site.get_meta(&"_site_lights")
			if list_v is Array:
				for item: Variant in (list_v as Array):
					if item is PointLight2D and is_instance_valid(item):
						(item as PointLight2D).enabled = want_on
		if site.has_meta(&"_site_halos"):
			var halos_v: Variant = site.get_meta(&"_site_halos")
			if halos_v is Array:
				for h_item: Variant in (halos_v as Array):
					if h_item is Sprite2D and is_instance_valid(h_item):
						var h_spr: Sprite2D = h_item as Sprite2D
						h_spr.visible = halo_vis
						if halo_vis:
							var base_col: Color = (h_spr.get_meta(&"_base_col") as Color) if h_spr.has_meta(&"_base_col") else Color(1.0, 0.85, 0.52, 0.36)
							h_spr.modulate = Color(base_col.r, base_col.g, base_col.b, base_col.a * halo_k)


static func _add_soft_light(site: Node2D, at: Vector2, inner_col: Color, _outer_col: Color, energy_val: float, tex_size: int = 96) -> void:
	var light: PointLight2D = PointLight2D.new()
	light.texture = _get_shared_site_light_texture()
	light.texture_scale = float(maxi(16, tex_size)) / float(SHARED_SITE_LIGHT_SIZE)
	light.color = inner_col
	light.position = at
	light.energy = energy_val
	light.enabled = _should_enable_site_lights()
	site.add_child(light)
	var lights: Array[PointLight2D] = []
	if site.has_meta(&"_site_lights"):
		var list_v: Variant = site.get_meta(&"_site_lights")
		if list_v is Array:
			for item: Variant in (list_v as Array):
				if item is PointLight2D and is_instance_valid(item):
					lights.append(item as PointLight2D)
	lights.append(light)
	site.set_meta(&"_site_lights", lights)

	# Halo ringan unshaded/additive agar situs bercahaya malam (Mercusuar, Pos Kafilah, Penginapan, dll.)
	# tetap berpendar hangat pada jam malam bahkan saat Mode Hemat mematikan PointLight2D.
	var halos: Array[Sprite2D] = []
	if site.has_meta(&"_site_halos"):
		var halos_v: Variant = site.get_meta(&"_site_halos")
		if halos_v is Array:
			for h_item: Variant in (halos_v as Array):
				if h_item is Sprite2D and is_instance_valid(h_item):
					halos.append(h_item as Sprite2D)
	var halo: Sprite2D = Sprite2D.new()
	halo.name = "SiteNightHalo" if halos.is_empty() else ("SiteNightHalo_%d" % halos.size())
	halo.texture = NightLightFx.radial_light_texture()
	halo.material = NightLightFx.additive_light_material()
	halo.position = at
	halo.z_index = 2
	var halo_scale: float = float(maxi(16, tex_size)) / 128.0 * 1.15
	halo.scale = Vector2(halo_scale, halo_scale)
	var base_alpha: float = clampf(inner_col.a * 0.52, 0.22, 0.58)
	var base_col: Color = Color(inner_col.r, inner_col.g, inner_col.b, base_alpha)
	halo.set_meta(&"_base_col", base_col)
	var halo_k: float = _site_halo_strength()
	halo.visible = halo_k > 0.01
	halo.modulate = Color(base_col.r, base_col.g, base_col.b, base_col.a * halo_k)
	site.add_child(halo)
	halos.append(halo)
	site.set_meta(&"_site_halos", halos)


## Benda padat tidak boleh menutup jalan yang melintasi lokasi.
static func _on_road(site: Node2D, at: Vector2, half_width: float) -> bool:
	for dx: float in [-half_width, 0.0, half_width]:
		for dy: float in [-24.0, -8.0, 8.0]:
			if ContinentGeography.road_at(site.global_position + at + Vector2(dx, dy)):
				return true
	return false


static func _find_safe_offset(site: Node2D, candidates: Array[Vector2], half_width: float) -> Vector2:
	for candidate: Vector2 in candidates:
		if not _on_road(site, candidate, half_width):
			return candidate
	return Vector2.INF


func _build_site_lines(record: Dictionary) -> PackedStringArray:
	var id: String = str(record.get("id", ""))
	var out: PackedStringArray = PackedStringArray()
	if SITE_LORE.has(id):
		var spec: Dictionary = SITE_LORE[id] as Dictionary
		var raw_lines: Array = spec.get("lines", []) as Array
		for ln: Variant in raw_lines:
			out.append(ContinentGeography.sanitize_text(str(ln)))
		return out
	var desc: String = ContinentGeography.sanitize_text(str(record.get("description", "")))
	if not desc.is_empty():
		out.append(desc)
	else:
		out.append("Tanda perjalanan di %s." % ContinentGeography.sanitize_text(str(record.get("name", "Benua Lumina"))))
	return out


func _sign_and_inspect(site: Node2D, record: Dictionary) -> void:
	var id: String = str(record.get("id", ""))
	var title: String = ContinentGeography.sanitize_text(str(record.get("name", "")))
	var spec: Dictionary = SITE_LORE.get(id, {}) as Dictionary
	var prop_file: String = str(spec.get("prop", "props/prop_signpost.png"))
	var col_size: Vector2 = spec.get("col", Vector2(12.0, 6.0)) as Vector2
	var verb: String = str(spec.get("prompt", "Periksa"))

	var candidates: Array[Vector2] = [
		Vector2(-70.0, 75.0),
		Vector2(70.0, 75.0),
		Vector2(-88.0, 42.0),
		Vector2(88.0, 42.0),
		Vector2(-60.0, -56.0),
		Vector2(60.0, -56.0),
		Vector2(0.0, 96.0),
	]
	if id == "stones":
		candidates = [
			Vector2(0.0, 12.0),
			Vector2(-68.0, 72.0),
			Vector2(68.0, 72.0),
			Vector2(0.0, 118.0),
		]
	elif id == "grave":
		candidates = [
			Vector2(-52.0, 64.0),
			Vector2(52.0, 64.0),
			Vector2(-74.0, 40.0),
			Vector2(74.0, 40.0),
		]

	var safe_pos: Vector2 = _find_safe_offset(site, candidates, maxf(14.0, col_size.x * 0.5))
	if safe_pos != Vector2.INF:
		var path: String = "res://assets/art/" + prop_file
		var texture: Texture2D = _get_cached_texture(path)
		if texture != null:
			var in_editor: bool = Engine.is_editor_hint()
			var body: StaticBody2D = StaticBody2D.new()
			body.name = "SiteInspectProp"
			body.position = safe_pos
			body.collision_layer = 1
			body.collision_mask = 0
			site.add_child(body)
			if in_editor:
				body.owner = site

			var sprite: Sprite2D = Sprite2D.new()
			sprite.name = "Sprite"
			sprite.texture = texture
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sprite.offset.y = -float(texture.get_height()) * 0.5
			body.add_child(sprite)
			if in_editor:
				sprite.owner = site

			var shape: RectangleShape2D = RectangleShape2D.new()
			shape.size = col_size
			var collider: CollisionShape2D = CollisionShape2D.new()
			collider.shape = shape
			collider.position.y = -col_size.y * 0.5
			body.add_child(collider)
			if in_editor:
				collider.owner = site

			var rp: ReadableProp = ReadableProp.new()
			rp.name = "ReadableProp"
			rp.collision_layer = 64
			rp.collision_mask = 0
			var safe_id: String = id.replace("-", "_")
			var prompt_k: String = "prompt_env_inspect" if verb == "Amati" else "prompt_read_sign"
			rp.configure(
				StringName("site_%s" % safe_id),
				title,
				false,
				_build_site_lines(record),
				prompt_k,
				"",
				0
			)
			rp.dynamic_prompt = "[E] %s · %s" % [verb, title]
			var ics: CollisionShape2D = CollisionShape2D.new()
			var ish: CircleShape2D = CircleShape2D.new()
			ish.radius = 24.0
			ics.shape = ish
			ics.position = Vector2(0.0, -6.0)
			rp.add_child(ics)
			if in_editor:
				ics.owner = site
			body.add_child(rp)
			if in_editor:
				rp.owner = site

	var label: Label = Label.new()
	label.name = "NamaLokasi"
	label.material = NightLightFx.unshaded_material()
	label.text = title
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.position = Vector2(-140, 84)
	label.size = Vector2(280, 18)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	site.add_child(label)


func _populate(site: Node2D, record: Dictionary) -> void:
	_sign_and_inspect(site, record)
	var id: String = str(record["id"])
	match id:
		"ruins", "fort":
			var Arch: PackedScene = preload("res://maps/buildings/swamp_ruin_arch.tscn")
			var gateway: Node2D = Arch.instantiate() as Node2D
			site.add_child(gateway)
			gateway.position = Vector2(0, -70)
			for i: int in 8:
				var x: float = -300 + (i % 4) * 200
				var y: float = -300 if i < 4 else 180
				if i != 5 and i != 6 and not _on_road(site, Vector2(x, y), 50.0):
					prop(site, "swamp/swamp_ruin_wall_h.png", Vector2(x, y), Vector2(80, 14))
				if not _on_road(site, Vector2(x + 65, y + 35), 22.0):
					prop(site, "swamp/swamp_ruin_pillar_broken.png", Vector2(x + 65, y + 35), Vector2(24, 18))
			for i: int in 12:
				prop(site, "swamp/swamp_ruin_rubble.png", Vector2(-260 + (i * 83) % 540, -200 + (i * 67) % 370))
			if id == "ruins":
				_prop_safe(site, "props/road_aurel_pillar.png", Vector2(-110, -35), Vector2(18, 12))
				_prop_safe(site, "props/road_aurel_pillar.png", Vector2(110, -35), Vector2(18, 12))
				_prop_safe(site, "swamp/swamp_ruin_obelisk.png", Vector2(150, 62), Vector2(20, 14))
				_prop_safe(site, "props/prop_cave_crystal.png", Vector2(-148, 36), Vector2(14, 10))
				_prop_safe(site, "swamp/swamp_lantern_post.png", Vector2(88, 28), Vector2(12, 8))
				_nature_safe(site, "BatuLumutAurel1", "rock_moss", Vector2(-180, -110), 16.0)
				_nature_safe(site, "BatuLumutAurel2", "rock_moss", Vector2(175, -105), 16.0)
				_add_soft_light(site, Vector2(88, 8), Color(0.48, 0.86, 1.0, 0.65), Color(0.28, 0.68, 0.96, 0.0), 0.9, 96)
			else:
				building(site, "bandit_tower", Vector2(-280, -200), "MenaraBenteng")
				_prop_safe(site, "props/prop_crate_small.png", Vector2(-215, -148), Vector2(16, 10))
				_prop_safe(site, "props/city/city_water_barrel.png", Vector2(-190, -155), Vector2(14, 10))
				_prop_safe(site, "props/prop_woodpile.png", Vector2(-165, -120), Vector2(20, 12))
				_prop_safe(site, "buildings/bandit_camp/bandit_campfire.png", Vector2(-120, -128), Vector2(18, 10))
				_prop_safe(site, "props/city/city_wall_lantern.png", Vector2(-248, -162))
				_add_soft_light(site, Vector2(-120, -134), Color(1.0, 0.72, 0.36, 0.62), Color(1.0, 0.56, 0.22, 0.0), 0.95, 96)
		"tower", "lighthouse":
			building(site, "bandit_tower", Vector2.ZERO, "Menara")
			if id == "tower":
				for i: int in 5:
					prop(site, "swamp/swamp_ruin_rubble.png", Vector2(-100 + i * 45, 15 + i % 2 * 24))
				_prop_safe(site, "props/prop_crate_small.png", Vector2(64, 34), Vector2(16, 10))
				_prop_safe(site, "props/prop_woodpile.png", Vector2(-82, 34), Vector2(20, 12))
				_prop_safe(site, "props/village_week/fence_broken.png", Vector2(96, -18))
				prop(site, "nature/clutter_branch.png", Vector2(-42, 48))
				_nature_safe(site, "BatuMenara", "rock_moss", Vector2(105, 42), 16.0)
			else:
				prop(site, "props/city/city_wall_lantern.png", Vector2(0, -104))
				_add_soft_light(site, Vector2(0, -118), Color(1.0, 0.88, 0.5, 0.8), Color(1.0, 0.8, 0.3, 0.0), 1.4, 128)
				_prop_safe(site, "props/prop_house_arka_barrel.png", Vector2(56, 26), Vector2(14, 10))
				_prop_safe(site, "props/prop_crate_small.png", Vector2(78, 34), Vector2(16, 10))
				_prop_safe(site, "props/city/city_rope_coil.png", Vector2(-52, 32))
				_prop_safe(site, "props/benchWood.png", Vector2(68, 66), Vector2(36, 12))
		"stones":
			for i: int in 9:
				var angle: float = float(i) / 9.0 * TAU
				var at: Vector2 = Vector2(cos(angle) * 135, sin(angle) * 95)
				if not _on_road(site, at, 24.0):
					nature(site, "Batu%d" % i, "rock_boulder", at)
			_prop_safe(site, "props/prop_cave_crystal.png", Vector2(-46, -24), Vector2(14, 10))
			_prop_safe(site, "props/prop_cave_crystal.png", Vector2(52, -18), Vector2(14, 10))
			_nature_safe(site, "LumutLingkar1", "bush_swamp_moss", Vector2(-86, 46), 14.0)
			_nature_safe(site, "LumutLingkar2", "bush_swamp_moss", Vector2(88, 42), 14.0)
			prop(site, "nature/grass_flower_forest.png", Vector2(-28, 34))
			prop(site, "nature/grass_flower_forest.png", Vector2(34, 30))
			_add_soft_light(site, Vector2(0, -6), Color(0.45, 0.90, 1.0, 0.52), Color(0.24, 0.72, 0.95, 0.0), 0.85, 112)
		"tree":
			tree(site, Vector2.ZERO, "giant")
			_prop_safe(site, "props/benchWood.png", Vector2(82, 46), Vector2(36, 12))
			_prop_safe(site, "props/lampPost.png", Vector2(-84, 36), Vector2(12, 8))
			prop(site, "nature/rock_cluster_pebbles.png", Vector2(-46, 52))
			prop(site, "nature/clutter_branch.png", Vector2(46, 62))
			prop(site, "nature/grass_wildflower_gold.png", Vector2(-72, 14))
			prop(site, "nature/grass_wildflower_gold.png", Vector2(96, 18))
			_add_soft_light(site, Vector2(-84, 12), Color(1.0, 0.86, 0.48, 0.56), Color(1.0, 0.74, 0.30, 0.0), 0.8, 88)
		_:
			_activity(site, record)


func _activity(site: Node2D, record: Dictionary) -> void:
	var id: String = str(record.get("id", ""))
	var icon: String = str(record.get("icon", ""))
	match icon:
		"millfarm", "farm":
			building(site, "village_mill" if icon == "millfarm" else "village_barn", Vector2(130, -60), "BangunanKebun")
			for y: int in 5:
				for x: int in 7:
					prop(site, "props/city/city_herb_box.png" if id == "activity-3" else "props/crop_wheat.png", Vector2(-210 + x * 24, -100 + y * 25))
			if id == "activity-3":
				_prop_safe(site, "props/city/city_spice_shelf.png", Vector2(42, 18), Vector2(24, 12))
				_prop_safe(site, "props/city/city_flowerbox_yellow.png", Vector2(86, 26), Vector2(22, 10))
				prop(site, "props/city/city_watering_can.png", Vector2(16, 36))
				prop(site, "nature/bush_flower_spring.png", Vector2(-228, 34))
			elif icon == "millfarm":
				_prop_safe(site, "props/meadow_scarecrow.png", Vector2(-236, -34), Vector2(14, 10))
				_prop_safe(site, "props/meadow_hay_bale.png", Vector2(48, 22), Vector2(22, 12))
				_prop_safe(site, "props/city/city_sack_stack.png", Vector2(84, 24), Vector2(22, 12))
				_prop_safe(site, "props/prop_woodpile.png", Vector2(124, 34), Vector2(20, 12))
			else:
				_prop_safe(site, "props/meadow_scarecrow.png", Vector2(-234, -28), Vector2(14, 10))
				_prop_safe(site, "props/city/city_sack_stack.png", Vector2(48, 24), Vector2(22, 12))
				_prop_safe(site, "props/city/city_handcart.png", Vector2(86, 34), Vector2(24, 12))
				_prop_safe(site, "props/city/city_water_barrel.png", Vector2(122, 22), Vector2(14, 10))
		"pasture":
			building(site, "village_barn", Vector2(100, -100), "LumbungPakan")
			for i: int in 5:
				animal(site, "Bebek%d" % i, "duck", Vector2(-150 + i * 35, 15))
			_prop_safe(site, "props/city/city_hay_stack.png", Vector2(36, -18), Vector2(26, 14))
			_prop_safe(site, "props/city/city_feed_trough.png", Vector2(-28, -22), Vector2(28, 12))
			_prop_safe(site, "props/city/city_water_barrel.png", Vector2(86, 20), Vector2(14, 10))
			_prop_safe(site, "props/city/city_hitch_post.png", Vector2(132, 28), Vector2(18, 10))
			_prop_safe(site, "props/prop_crate_small.png", Vector2(158, -12), Vector2(16, 10))
		"dock":
			dock(site, Vector2.ZERO)
			for i: int in 3:
				prop(site, "props/city/city_tray_fish.png", Vector2(85 + i * 30, -35))
			_prop_safe(site, "props/city/city_rope_coil.png", Vector2(56, 22))
			if id == "activity-5":
				_prop_safe(site, "props/river_drying_rack.png", Vector2(120, 26), Vector2(28, 12))
				_prop_safe(site, "props/prop_house_arka_barrel.png", Vector2(72, 34), Vector2(14, 10))
				_prop_safe(site, "props/prop_crate_small.png", Vector2(96, 40), Vector2(16, 10))
			else:
				_prop_safe(site, "props/lake_mirror_lantern.png", Vector2(78, 28), Vector2(12, 8))
				_prop_safe(site, "props/benchWood.png", Vector2(120, 44), Vector2(36, 12))
				_add_soft_light(site, Vector2(78, 10), Color(0.55, 0.90, 1.0, 0.52), Color(0.32, 0.72, 0.98, 0.0), 0.78, 84)
		"inn":
			building(site, "city_inn", Vector2.ZERO, "Penginapan")
			_prop_safe(site, "props/benchWood.png", Vector2(-130, 20), Vector2(36, 12))
			_prop_safe(site, "props/prop_outdoor_table.png", Vector2(118, 28), Vector2(28, 14))
			_prop_safe(site, "props/prop_woodpile.png", Vector2(-128, -28), Vector2(20, 12))
			_prop_safe(site, "props/prop_house_arka_barrel.png", Vector2(118, -16), Vector2(14, 10))
			_prop_safe(site, "props/city/city_flowerbox_pink.png", Vector2(-84, 34), Vector2(22, 10))
			_prop_safe(site, "props/lampPost.png", Vector2(82, 46), Vector2(12, 8))
			_add_soft_light(site, Vector2(82, 22), Color(1.0, 0.84, 0.44, 0.65), Color(1.0, 0.70, 0.28, 0.0), 0.95, 96)
		"camp":
			building(site, "caravan_station" if id == "activity-9" else "bandit_leader_tent", Vector2(0, -70), "TempatSinggah")
			_prop_safe(site, "buildings/bandit_camp/bandit_campfire.png", Vector2(90, 30), Vector2(20, 12))
			_add_soft_light(site, Vector2(90, 22), Color(1.0, 0.74, 0.34, 0.66), Color(1.0, 0.58, 0.20, 0.0), 0.95, 96)
			if id == "activity-9":
				_prop_safe(site, "props/city/city_sack_stack.png", Vector2(-94, 24), Vector2(22, 12))
				_prop_safe(site, "props/city/city_handcart.png", Vector2(-126, 36), Vector2(24, 12))
				_prop_safe(site, "props/prop_outdoor_table.png", Vector2(138, 22), Vector2(28, 14))
				_prop_safe(site, "props/lampPost.png", Vector2(54, 48), Vector2(12, 8))
			else:
				_prop_safe(site, "props/benchWood.png", Vector2(44, 36), Vector2(36, 12))
				_prop_safe(site, "props/prop_woodpile.png", Vector2(128, 24), Vector2(20, 12))
				_prop_safe(site, "props/prop_crate_small.png", Vector2(-84, 24), Vector2(16, 10))
				prop(site, "props/city/city_rope_coil.png", Vector2(-58, 34))
		"cart":
			_prop_safe(site, "props/gpt_city_cart.png", Vector2.ZERO, Vector2(48, 24))
			prop(site, "swamp/swamp_ruin_rubble.png", Vector2(55, 10))
			_prop_safe(site, "props/city/city_sack_grain.png", Vector2(-46, 18), Vector2(16, 10))
			_prop_safe(site, "props/city/city_sack_closed.png", Vector2(42, 26), Vector2(14, 10))
			_prop_safe(site, "props/prop_crate_small.png", Vector2(-68, -6), Vector2(16, 10))
			prop(site, "nature/clutter_branch.png", Vector2(24, 38))
		"grave":
			building(site, "mausoleum", Vector2.ZERO, "Makam")
			_prop_safe(site, "props/lake_mirror_lantern.png", Vector2(64, 42), Vector2(12, 8))
			_nature_safe(site, "BatuMakam1", "rock_moss", Vector2(-86, 24), 14.0)
			prop(site, "nature/grass_flower_spring.png", Vector2(-28, 46))
			prop(site, "nature/grass_flower_spring.png", Vector2(34, 44))
			prop(site, "nature/bush_flower_spring.png", Vector2(86, 18))
			_add_soft_light(site, Vector2(64, 24), Color(0.68, 0.88, 1.0, 0.48), Color(0.45, 0.72, 0.95, 0.0), 0.72, 80)
		"camp-old":
			_prop_safe(site, "props/farm/wood_log.png", Vector2.ZERO, Vector2(20, 12))
			prop(site, "props/village_week/fence_broken.png", Vector2(60, -15))
			_prop_safe(site, "props/prop_woodpile.png", Vector2(-44, -22), Vector2(20, 12))
			_prop_safe(site, "props/prop_crate_small.png", Vector2(42, 26), Vector2(16, 10))
			prop(site, "nature/clutter_branch.png", Vector2(-24, 28))
			prop(site, "nature/clutter_fallen_leaves.png", Vector2(18, -28))
		"flowers":
			for i: int in 65:
				var f_tex: String = "nature/grass_wildflower_gold.png" if (i % 5 == 0) else "nature/grass_flower_spring.png"
				prop(site, f_tex, Vector2(-200 + (i * 59) % 400, -160 + (i * 71) % 300))
			_prop_safe(site, "props/benchWood.png", Vector2(84, 54), Vector2(36, 12))
			_prop_safe(site, "props/city/city_flowerbox_white.png", Vector2(42, 54), Vector2(22, 10))
			prop(site, "nature/bush_flower_spring.png", Vector2(-92, -46))
			prop(site, "nature/bush_flower_spring.png", Vector2(104, -52))
		"tracks":
			for i: int in 4:
				animal(site, "Satwa%d" % i, "deer" if i == 0 else "rabbit", Vector2(i * 55 - 70, -i * 32))
			_prop_safe(site, "swamp/swamp_mossy_stump.png", Vector2(-88, 34), Vector2(18, 12))
			prop(site, "nature/bush_fern_cluster.png", Vector2(72, 22))
			prop(site, "nature/clutter_branch.png", Vector2(-24, 42))
			prop(site, "nature/clutter_fallen_leaves.png", Vector2(28, 16))
		"falls", "cliff":
			# Batu tebing native tersedia; air terjun memerlukan relief/air induk.
			for i: int in 7:
				var rx: float = -150 + i * 48
				var ry: float = -40 - (i % 3) * 22
				_nature_safe(site, "BatuTebing%d" % i, "rock_boulder", Vector2(rx, ry), 20.0)
			_prop_safe(site, "props/benchWood.png", Vector2(85, 50), Vector2(36, 12))
			if icon == "falls":
				prop(site, "nature/reed_cattail.png", Vector2(-118, 22))
				prop(site, "nature/reed_cattail.png", Vector2(124, 18))
				_nature_safe(site, "BatuLumutAir", "rock_moss", Vector2(-58, 24), 16.0)
			else:
				_prop_safe(site, "props/snow_wayfinder_cairn.png", Vector2(-96, 36), Vector2(14, 10))
				prop(site, "nature/grass_dry_windswept.png", Vector2(132, 30))
				prop(site, "nature/rock_dry_layered.png", Vector2(-134, 18))

class_name ArchiveInteriorRig
extends Node2D
## Dekorasi & interaksi perpustakaan Arsip Akademi (arsip) terinspirasi Witchbrook Library:
## - 4 panji rumpun ilmu berwarna di dinding utara (Sejarah, Sihir Cahaya, Herbologi, Astronomi)
## - Lampu meja banker hijau zamrud, buku log terbuka + pena bulu, & jam pasir sihir cyan di meja baca
## - Partikel debu emas melayang di dalam sinar jendela
## - 4 titik baca interaktif (3 rak buku rumpun ilmu + 1 buku log peminjaman meja) dengan log peminjam terakhir
## Isi baca: ArchiveLibraryDatabase.build_pages() lewat ReadableProp (3 rak x 4 jilid = 12 buku,
## berputar tiap baca ulang) + build_loan_desk_pages() untuk meja pinjam harian.

const BANNER_SPECS: Array[Dictionary] = [
	{"pos": Vector2(46.0, 20.0), "cloth": Color(0.56, 0.16, 0.22, 1.0), "trim": Color(0.92, 0.76, 0.34, 1.0), "symbol": "history"},
	{"pos": Vector2(86.0, 20.0), "cloth": Color(0.18, 0.34, 0.66, 1.0), "trim": Color(0.94, 0.80, 0.36, 1.0), "symbol": "light"},
	{"pos": Vector2(234.0, 20.0), "cloth": Color(0.18, 0.48, 0.30, 1.0), "trim": Color(0.90, 0.78, 0.38, 1.0), "symbol": "herb"},
	{"pos": Vector2(274.0, 20.0), "cloth": Color(0.36, 0.22, 0.58, 1.0), "trim": Color(0.70, 0.90, 1.0, 1.0), "symbol": "astro"},
]

const INTERACT_SPECS: Array[Dictionary] = [
	{"name": "ArchiveShelfLight", "id": &"archive_shelf_light", "title": "Rak Sihir Cahaya & Astronomi", "pos": Vector2(82.0, 82.0), "radius": 26.0},
	{"name": "ArchiveShelfHerb", "id": &"archive_shelf_herb", "title": "Rak Herbologi & Alkimia", "pos": Vector2(238.0, 82.0), "radius": 26.0},
	{"name": "ArchiveShelfHistory", "id": &"archive_shelf_history", "title": "Rak Sejarah Benua Lumina", "pos": Vector2(68.0, 142.0), "radius": 24.0},
	{"name": "ArchiveLoanDesk", "id": &"archive_loan_desk", "title": "Buku Log Peminjaman Arsip", "pos": Vector2(160.0, 146.0), "radius": 24.0},
]

const REDRAW_STEP: float = 0.066
const TIME_ROLLOVER_SECONDS: float = 3600.0

var _high_quality: bool = true
var _quality_configured: bool = false
var _ready_done: bool = false
var _t: float = 0.0
var _redraw_accum: float = 0.0
var _wall_layer: _ArchiveWallBannersLayer = null
var _desk_layer: _ArchiveDeskAndMotesLayer = null
var _glow_layer: _ArchiveDeskUnshadedLayer = null


class _ArchiveWallBannersLayer extends Node2D:
	var owner_rig: ArchiveInteriorRig = null

	func _exit_tree() -> void:
		owner_rig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_wall_banners(self)


class _ArchiveDeskAndMotesLayer extends Node2D:
	var owner_rig: ArchiveInteriorRig = null

	func _exit_tree() -> void:
		owner_rig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_desk_and_motes(self)


class _ArchiveDeskUnshadedLayer extends Node2D:
	var owner_rig: ArchiveInteriorRig = null

	func _exit_tree() -> void:
		owner_rig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_desk_unshaded_glow(self)


func configure(high_quality: bool) -> void:
	_high_quality = high_quality
	_quality_configured = true


func is_high_quality() -> bool:
	return _high_quality


func _enter_tree() -> void:
	if _ready_done:
		if _wall_layer != null:
			_wall_layer.owner_rig = self
		if _desk_layer != null:
			_desk_layer.owner_rig = self
		if _glow_layer != null:
			_glow_layer.owner_rig = self
		_connect_quality_signal()


func _ready() -> void:
	name = "ArchiveInteriorRig"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_as_relative = false

	_wall_layer = _ArchiveWallBannersLayer.new()
	_wall_layer.name = "ArchiveBannersLayer"
	_wall_layer.z_index = -1
	_wall_layer.z_as_relative = false
	_wall_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_wall_layer.owner_rig = self
	add_child(_wall_layer)

	_desk_layer = _ArchiveDeskAndMotesLayer.new()
	_desk_layer.name = "ArchiveDeskPropsLayer"
	_desk_layer.z_index = 2
	_desk_layer.z_as_relative = false
	_desk_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_desk_layer.owner_rig = self
	add_child(_desk_layer)

	_glow_layer = _ArchiveDeskUnshadedLayer.new()
	_glow_layer.name = "ArchiveDeskGlowLayer"
	_glow_layer.z_index = 3
	_glow_layer.z_as_relative = false
	_glow_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_glow_layer.material = NightLightFx.unshaded_material()
	_glow_layer.owner_rig = self
	add_child(_glow_layer)

	_spawn_archive_interactables()
	if not _quality_configured and GameStateStore.ref != null:
		_high_quality = GameStateStore.ref.visual_quality_high
	_connect_quality_signal()
	_apply_quality()
	_ready_done = true


func _connect_quality_signal() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)


func _exit_tree() -> void:
	if _wall_layer != null:
		_wall_layer.owner_rig = null
	if _desk_layer != null:
		_desk_layer.owner_rig = null
	if _glow_layer != null:
		_glow_layer.owner_rig = null
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_apply_quality()
	if _desk_layer != null:
		_desk_layer.queue_redraw()
	if _glow_layer != null:
		_glow_layer.queue_redraw()


func _apply_quality() -> void:
	set_process(_high_quality and DisplayServer.get_name() != "headless")


func _spawn_archive_interactables() -> void:
	for spec: Dictionary in INTERACT_SPECS:
		var node_name: String = str(spec["name"])
		if get_node_or_null(node_name) != null:
			continue
		var arch_id: StringName = spec["id"] as StringName
		if not ArchiveLibraryDatabase.is_archive_id(arch_id):
			print_verbose("ArchiveInteriorRig: id arsip tidak dikenal %s" % String(arch_id))
			continue
		var rp: ReadableProp = ReadableProp.new()
		rp.name = node_name
		rp.position = spec["pos"] as Vector2
		rp.configure(
			arch_id,
			str(spec["title"]),
			false,
			PackedStringArray([intro_line_for(arch_id)]),
			"prompt_read_sign"
		)
		var cs: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = float(spec["radius"])
		cs.shape = sh
		rp.add_child(cs)
		add_child(rp)


## Baris cadangan ReadableProp (wajib tidak kosong); halaman sebenarnya selalu dibangun
## ArchiveLibraryDatabase saat dibaca.
static func intro_line_for(arch_id: StringName) -> String:
	if arch_id == &"archive_loan_desk":
		return "Buku log peminjaman Arsip Akademi terbuka di halaman hari ini."
	var shelf: Dictionary = ArchiveLibraryDatabase.SHELVES.get(arch_id, {}) as Dictionary
	var books: Array = shelf.get("books", []) as Array
	return "%s - %d jilid tersusun rapi di rak ini." % [str(shelf.get("discipline", "Arsip Akademi")), books.size()]


## Jumlah total jilid di 3 rak rumpun ilmu (harus 12) untuk verifikasi katalog.
static func count_catalog_books() -> int:
	var total: int = 0
	for spec: Dictionary in INTERACT_SPECS:
		var shelf: Dictionary = ArchiveLibraryDatabase.SHELVES.get(spec["id"] as StringName, {}) as Dictionary
		total += (shelf.get("books", []) as Array).size()
	return total


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_t = fmod(_t + delta, TIME_ROLLOVER_SECONDS)
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _desk_layer != null:
		_desk_layer.queue_redraw()
	if _glow_layer != null:
		_glow_layer.queue_redraw()


func _draw_wall_banners(canvas: CanvasItem) -> void:
	var rod_col: Color = Color(0.42, 0.28, 0.14, 1.0)
	var rod_hi: Color = Color(0.84, 0.70, 0.36, 1.0)
	var shadow: Color = Color(0.08, 0.05, 0.04, 0.28)
	for bs: Dictionary in BANNER_SPECS:
		var p: Vector2 = bs["pos"] as Vector2
		var x: float = roundf(p.x)
		var y: float = roundf(p.y)
		var cloth: Color = bs["cloth"] as Color
		var dark: Color = cloth.darkened(0.28)
		var trim: Color = bs["trim"] as Color
		# Bayangan & batang gantung kuningan
		canvas.draw_rect(Rect2(x - 6.0, y + 2.0, 13.0, 17.0), shadow)
		canvas.draw_rect(Rect2(x - 7.0, y - 1.0, 14.0, 2.0), rod_col)
		canvas.draw_rect(Rect2(x - 7.0, y - 1.0, 2.0, 2.0), rod_hi)
		canvas.draw_rect(Rect2(x + 5.0, y - 1.0, 2.0, 2.0), rod_hi)
		# Kain panji bertakik V bawah + lis emas
		canvas.draw_rect(Rect2(x - 5.0, y + 1.0, 10.0, 14.0), cloth)
		canvas.draw_rect(Rect2(x - 5.0, y + 1.0, 10.0, 1.0), trim)
		canvas.draw_rect(Rect2(x - 5.0, y + 1.0, 1.0, 13.0), trim)
		canvas.draw_rect(Rect2(x + 4.0, y + 1.0, 1.0, 13.0), trim)
		canvas.draw_rect(Rect2(x - 4.0, y + 15.0, 3.0, 2.0), dark)
		canvas.draw_rect(Rect2(x + 1.0, y + 15.0, 3.0, 2.0), dark)
		canvas.draw_rect(Rect2(x - 4.0, y + 17.0, 1.0, 1.0), trim)
		canvas.draw_rect(Rect2(x + 3.0, y + 17.0, 1.0, 1.0), trim)
		# Lambang rumpun ilmu 5x5 di tengah panji
		var sym: String = str(bs["symbol"])
		if sym == "light":
			canvas.draw_rect(Rect2(x, y + 5.0, 1.0, 5.0), trim)
			canvas.draw_rect(Rect2(x - 2.0, y + 7.0, 5.0, 1.0), trim)
			canvas.draw_rect(Rect2(x - 1.0, y + 6.0, 3.0, 3.0), Color(1.0, 0.96, 0.72, 1.0))
		elif sym == "herb":
			canvas.draw_rect(Rect2(x - 1.0, y + 5.0, 3.0, 3.0), Color(0.56, 0.92, 0.52, 1.0))
			canvas.draw_rect(Rect2(x, y + 8.0, 1.0, 3.0), trim)
		elif sym == "astro":
			canvas.draw_rect(Rect2(x - 2.0, y + 6.0, 2.0, 3.0), trim)
			canvas.draw_rect(Rect2(x, y + 5.0, 2.0, 1.0), trim)
			canvas.draw_rect(Rect2(x, y + 9.0, 2.0, 1.0), trim)
			canvas.draw_rect(Rect2(x + 1.0, y + 7.0, 1.0, 1.0), Color(1.0, 0.96, 0.72, 1.0))
		else:
			# Gulungan / buku sejarah
			canvas.draw_rect(Rect2(x - 2.0, y + 5.0, 5.0, 5.0), Color(0.96, 0.90, 0.74, 1.0))
			canvas.draw_rect(Rect2(x, y + 5.0, 1.0, 5.0), dark)


func _draw_desk_and_motes(canvas: CanvasItem) -> void:
	# 1) Label pita warna kecil di tepi atas 2 rak buku utara agar rumpun ilmu terbaca sekilas
	canvas.draw_rect(Rect2(76.0, 40.0, 12.0, 3.0), Color(0.18, 0.36, 0.70, 0.95))
	canvas.draw_rect(Rect2(78.0, 41.0, 8.0, 1.0), Color(0.96, 0.84, 0.40, 0.95))
	canvas.draw_rect(Rect2(232.0, 40.0, 12.0, 3.0), Color(0.18, 0.50, 0.30, 0.95))
	canvas.draw_rect(Rect2(234.0, 41.0, 8.0, 1.0), Color(0.94, 0.84, 0.42, 0.95))

	# 2) Set meja baca tengah Arsip (ArsipTable di 160, 140 - permukaan meja sekitar y = 123..131)
	# a. Rangka & kaki kuningan lampu meja banker hijau zamrud (kiri meja)
	var bx: float = 148.0
	var by: float = 126.0
	var dark_out: Color = Color(0.14, 0.10, 0.08, 0.92)
	canvas.draw_rect(Rect2(bx - 4.0, by - 6.0, 9.0, 5.0), dark_out)
	canvas.draw_rect(Rect2(bx - 3.0, by + 1.0, 7.0, 4.0), dark_out)
	canvas.draw_rect(Rect2(bx - 2.0, by + 2.0, 5.0, 2.0), Color(0.58, 0.44, 0.18, 1.0))
	canvas.draw_rect(Rect2(bx, by - 2.0, 1.0, 4.0), Color(0.76, 0.60, 0.24, 1.0))
	canvas.draw_rect(Rect2(bx - 3.0, by - 5.0, 7.0, 3.0), Color(0.12, 0.54, 0.34, 1.0))

	# b. Buku log peminjaman terbuka + pena bulu di tengah meja
	var kx: float = 156.0
	var ky: float = 126.0
	canvas.draw_rect(Rect2(kx - 1.0, ky, 9.0, 6.0), Color(0.32, 0.18, 0.10, 1.0))
	canvas.draw_rect(Rect2(kx, ky + 1.0, 3.0, 4.0), Color(0.98, 0.94, 0.82, 1.0))
	canvas.draw_rect(Rect2(kx + 4.0, ky + 1.0, 3.0, 4.0), Color(0.98, 0.94, 0.82, 1.0))
	canvas.draw_rect(Rect2(kx, ky + 2.0, 3.0, 1.0), Color(0.54, 0.44, 0.32, 0.8))
	canvas.draw_rect(Rect2(kx + 4.0, ky + 3.0, 3.0, 1.0), Color(0.54, 0.44, 0.32, 0.8))
	# Pena bulu miring ke kanan atas
	canvas.draw_rect(Rect2(kx + 7.0, ky - 1.0, 1.0, 3.0), Color(0.96, 0.96, 0.98, 1.0))
	canvas.draw_rect(Rect2(kx + 8.0, ky - 3.0, 2.0, 2.0), Color(0.92, 0.94, 0.98, 1.0))

	# c. Bingkai perunggu jam pasir sihir mini (kanan meja)
	var hx: float = 171.0
	var hy: float = 123.0
	canvas.draw_rect(Rect2(hx - 3.0, hy - 5.0, 7.0, 11.0), Color(0.14, 0.11, 0.09, 0.82))
	canvas.draw_rect(Rect2(hx - 2.0, hy - 4.0, 5.0, 1.0), Color(0.86, 0.70, 0.28, 1.0))
	canvas.draw_rect(Rect2(hx - 2.0, hy + 4.0, 5.0, 1.0), Color(0.86, 0.70, 0.28, 1.0))
	canvas.draw_rect(Rect2(hx - 2.0, hy - 3.0, 1.0, 7.0), Color(0.74, 0.58, 0.24, 0.92))
	canvas.draw_rect(Rect2(hx + 2.0, hy - 3.0, 1.0, 7.0), Color(0.74, 0.58, 0.24, 0.92))

	# 3) Partikel debu emas melayang tenang di dalam 2 berkas sinar jendela
	if _high_quality:
		for mi: int in 9:
			var ph: float = float(mi) * 1.29
			var cyc: float = fposmod(_t * 0.14 + float(mi) * 0.13, 1.0)
			var mx: float = roundf(138.0 + float((mi * 13) % 62) + sin(_t * 0.9 + ph) * 3.0)
			var my: float = roundf(42.0 + cyc * 108.0)
			var ma: float = sin(cyc * PI) * 0.58
			canvas.draw_rect(Rect2(mx, my, 1.0, 1.0), Color(1.0, 0.96, 0.78, ma))


func _draw_desk_unshaded_glow(canvas: CanvasItem) -> void:
	# Sub-layer unshaded: pendar hangat kap lampu kerja kuningan/zamrud & pasir kristal jam pasir sian
	var bx: float = 148.0
	var by: float = 126.0
	var lamp_glow: float = 0.84 + 0.16 * sin(_t * 3.2)
	canvas.draw_rect(Rect2(bx - 2.0, by - 5.0, 5.0, 1.0), Color(0.42, 0.90, 0.60, 0.92 * lamp_glow))
	canvas.draw_rect(Rect2(bx - 4.0, by - 2.0, 9.0, 4.0), Color(1.0, 0.86, 0.44, 0.22 * lamp_glow))
	canvas.draw_rect(Rect2(bx - 2.0, by - 2.0, 5.0, 2.0), Color(0.98, 0.96, 0.68, 0.56 * lamp_glow))

	var hx: float = 171.0
	var hy: float = 123.0
	var pulse: float = 0.78 + 0.22 * sin(_t * 4.0)
	canvas.draw_rect(Rect2(hx - 1.0, hy - 3.0, 3.0, 2.0), Color(0.42, 0.90, 1.0, 0.94 * pulse))
	canvas.draw_rect(Rect2(hx, hy - 1.0, 1.0, 2.0), Color(0.76, 0.98, 1.0, 0.96))
	canvas.draw_rect(Rect2(hx - 1.0, hy + 2.0, 3.0, 2.0), Color(0.32, 0.82, 0.98, 0.96 * pulse))
	var grain_y: float = roundf(hy + fposmod(_t * 4.0, 2.0))
	canvas.draw_rect(Rect2(hx, grain_y, 1.0, 1.0), Color(0.90, 1.0, 1.0, 1.0))

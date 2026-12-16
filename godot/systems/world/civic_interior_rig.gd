class_name CivicInteriorRig
extends Node2D
## Storytelling mikro & titik interaksi cozy untuk 5 interior:
## - clinic_kitchen (panci rebusan ber-uap, rak botol ramuan berwarna, set teh, papan jadwal dapur)
## - balai_dewan (panji emblem Dewan, berkas segel lilin & pena bulu, papan maklumat, debu sinar)
## - garnisun_hall (peta taktis berbidak merah-biru, rak perisai & papan latihan, debu hangat)
## - linahome (buku resep terbuka, teko teh ber-uap & piring kue di atas meja makan tengah)
## - cathedral_hall (kotak amal berpita emas + buku amal & sekarung gandum untuk Dapur Umum Kota Bawah,
##   dicerminkan dengan podium Kronik InteriorStoryRig; aktif bila InteriorAtmosphere memasang rig ini di aula)
## Isi halaman: CivicInteriorDatabase (utang Serikat, gaji gerbang, ransum Gandewa, Dapur Umum).
## Hemat CPU Android 480x270: static props di _static_layer (0 redraw rutin),
## FX beranimasi 20 FPS di _fx_layer, 0 alokasi di _draw(), Low-quality mematikan _process().

const REDRAW_STEP: float = 0.05

const SUPPORTED_ROOMS: Array[String] = [
	"clinic_kitchen",
	"balai_dewan",
	"garnisun_hall",
	"linahome",
	"cathedral_hall",
]

## Kotak amal di lorong kiri aula katedral, simetris dengan podium Kronik (204, 198).
const CATHEDRAL_ALMS_POS: Vector2 = Vector2(116.0, 198.0)
const COL_BURLAP: Color = Color(0.78, 0.66, 0.42, 1.0)

const COL_OUTLINE: Color = Color(0.18, 0.11, 0.07, 1.0)
const COL_SHADOW: Color = Color(0.08, 0.06, 0.05, 0.30)
const COL_WOOD: Color = Color(0.46, 0.28, 0.16, 1.0)
const COL_WOOD_HI: Color = Color(0.64, 0.42, 0.24, 1.0)
const COL_PAPER: Color = Color(0.96, 0.92, 0.80, 1.0)
const COL_INK: Color = Color(0.44, 0.34, 0.26, 0.85)
const COL_GOLD: Color = Color(0.96, 0.80, 0.30, 1.0)
const COL_ROYAL_BLUE: Color = Color(0.22, 0.38, 0.72, 1.0)
const COL_CRIMSON: Color = Color(0.80, 0.22, 0.22, 1.0)
const COL_POT_IRON: Color = Color(0.24, 0.24, 0.28, 1.0)
const COL_CERAMIC: Color = Color(0.92, 0.88, 0.82, 1.0)
const COL_TEA: Color = Color(0.68, 0.42, 0.18, 1.0)
const COL_STEEL: Color = Color(0.64, 0.70, 0.78, 1.0)

const JAR_COLORS: Array[Color] = [
	Color(0.86, 0.26, 0.28, 1.0),
	Color(0.32, 0.76, 0.44, 1.0),
	Color(0.34, 0.64, 0.94, 1.0),
	Color(0.94, 0.76, 0.26, 1.0),
]

const DUST_ANCHORS: Array[Vector2] = [
	Vector2(102.0, 62.0),
	Vector2(124.0, 92.0),
	Vector2(198.0, 66.0),
	Vector2(218.0, 96.0),
	Vector2(158.0, 78.0),
]

var _room: String = ""
var _high_quality: bool = true
var _t: float = 0.0
var _redraw_acc: float = 0.0
var _bursts: Array[Dictionary] = []
var _interactables: Array[CivicInteriorInteractable] = []

var _static_layer: _CivicStaticLayer = null
var _fx_layer: _CivicFxLayer = null


class _CivicStaticLayer extends Node2D:
	var owner_rig: CivicInteriorRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_static_props(self)


class _CivicFxLayer extends Node2D:
	var owner_rig: CivicInteriorRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_animated_fx(self)


func configure(room_name: String, high_quality: bool) -> void:
	_room = room_name.to_lower()
	_high_quality = high_quality


func _ready() -> void:
	name = "CivicInteriorRig"
	z_index = 2
	z_as_relative = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_static_layer = _CivicStaticLayer.new()
	_static_layer.name = "CivicStaticProps"
	_static_layer.z_index = 2
	_static_layer.z_as_relative = false
	_static_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_static_layer.owner_rig = self
	add_child(_static_layer)

	_fx_layer = _CivicFxLayer.new()
	_fx_layer.name = "CivicAnimatedFx"
	_fx_layer.z_index = 6
	_fx_layer.z_as_relative = false
	_fx_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var unshaded: CanvasItemMaterial = CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_fx_layer.material = unshaded
	_fx_layer.owner_rig = self
	add_child(_fx_layer)

	_spawn_interactables()
	_static_layer.queue_redraw()
	_fx_layer.queue_redraw()
	_update_process_mode()

	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"day_changed") and not EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.connect(_on_day_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"day_changed") and EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.disconnect(_on_day_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_day_changed(_d: int, _dow: int) -> void:
	for inter: CivicInteriorInteractable in _interactables:
		if is_instance_valid(inter):
			inter.refresh_prompt()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_update_process_mode()
	if _fx_layer != null:
		_fx_layer.queue_redraw()


func _update_process_mode() -> void:
	set_process(_high_quality and DisplayServer.get_name() != "headless")


func _spawn_interactables() -> void:
	_interactables.clear()
	var specs: Array[Dictionary] = []
	match _room:
		"clinic_kitchen":
			specs.append({"name": "InteractClinicCabinet", "kind": &"clinic_cabinet", "pos": Vector2(74.0, 94.0), "radius": 24.0})
		"balai_dewan":
			specs.append({"name": "InteractCouncilDecree", "kind": &"council_decree", "pos": Vector2(64.0, 120.0), "radius": 24.0})
		"garnisun_hall":
			specs.append({"name": "InteractGarrisonBoard", "kind": &"garrison_board", "pos": Vector2(96.0, 128.0), "radius": 24.0})
		"linahome":
			specs.append({"name": "InteractLinaRecipes", "kind": &"lina_recipe_book", "pos": Vector2(68.0, 80.0), "radius": 20.0})
		"cathedral_hall":
			specs.append({"name": "InteractCathedralAlms", "kind": &"cathedral_alms", "pos": CATHEDRAL_ALMS_POS, "radius": 22.0})

	for sp: Dictionary in specs:
		var nm: String = str(sp["name"])
		var ex: CivicInteriorInteractable = get_node_or_null(nm) as CivicInteriorInteractable
		if ex != null:
			_interactables.append(ex)
			continue
		var inter: CivicInteriorInteractable = CivicInteriorInteractable.new()
		inter.name = nm
		inter.position = sp["pos"] as Vector2
		inter.configure(sp["kind"] as StringName, self)
		var cs: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = float(sp["radius"])
		cs.shape = sh
		inter.add_child(cs)
		add_child(inter)
		_interactables.append(inter)


func get_interactable_count() -> int:
	return _interactables.size()


static func supports_room(room_name: String) -> bool:
	return room_name.to_lower() in SUPPORTED_ROOMS


func spawn_civic_burst(pos: Vector2, col: Color) -> void:
	if not _high_quality or DisplayServer.get_name() == "headless":
		return
	_bursts.append({"pos": pos, "color": col, "t": 0.0, "dur": 0.95})
	if _fx_layer != null:
		_fx_layer.queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	if not _bursts.is_empty():
		var kept: Array[Dictionary] = []
		for b: Dictionary in _bursts:
			var nt: float = float(b["t"]) + delta
			if nt < float(b["dur"]):
				b["t"] = nt
				kept.append(b)
		_bursts = kept
	_redraw_acc += delta
	if _redraw_acc >= REDRAW_STEP:
		_redraw_acc = 0.0
		if _fx_layer != null:
			_fx_layer.queue_redraw()


func _draw_static_props(canvas: CanvasItem) -> void:
	match _room:
		"clinic_kitchen":
			# 1) Papan jadwal dapur umum berkaki kayu di samping ranjang (214, 72), bebas kepala PerawatSari
			_draw_standing_board(canvas, 214.0, 72.0, COL_ROYAL_BLUE)
			# 2) Deretan 4 botol ramuan berwarna di rak ClinicJarShelf (72, 74 -> rak atas y=53)
			for ji: int in JAR_COLORS.size():
				var jx: float = 59.0 + float(ji) * 7.0
				var jy: float = 53.0
				canvas.draw_rect(Rect2(jx - 1.0, jy - 2.0, 5.0, 5.0), COL_OUTLINE)
				canvas.draw_rect(Rect2(jx, jy - 1.0, 3.0, 3.0), JAR_COLORS[ji])
				canvas.draw_rect(Rect2(jx, jy - 2.0, 3.0, 1.0), COL_PAPER)
			# 3) Panci rebusan herbal hangat di tungku tengah ClinicStove (126, 52)
			canvas.draw_rect(Rect2(122.0, 50.0, 8.0, 6.0), COL_OUTLINE)
			canvas.draw_rect(Rect2(123.0, 51.0, 6.0, 4.0), COL_POT_IRON)
			canvas.draw_rect(Rect2(124.0, 51.0, 4.0, 2.0), Color(0.46, 0.80, 0.36, 1.0))
			# 4) Teko porselen (kiri) & cangkir teh hangat (kanan) di atas meja makan kiri clinic_kitchen_bg.png
			canvas.draw_rect(Rect2(42.0, 166.0, 6.0, 6.0), COL_OUTLINE)
			canvas.draw_rect(Rect2(43.0, 167.0, 4.0, 4.0), COL_CERAMIC)
			canvas.draw_rect(Rect2(44.0, 166.0, 2.0, 1.0), COL_GOLD)
			canvas.draw_rect(Rect2(70.0, 168.0, 4.0, 4.0), COL_OUTLINE)
			canvas.draw_rect(Rect2(71.0, 169.0, 2.0, 2.0), COL_CERAMIC)
			canvas.draw_rect(Rect2(71.0, 169.0, 2.0, 1.0), COL_TEA)

		"balai_dewan":
			# 1) Papan Maklumat berdiri rapi di sisi kiri (64, 120) simetris dengan CouncilChest (256, 124) & bebas rak buku
			_draw_standing_board(canvas, 64.0, 120.0, COL_GOLD)
			# 2) Berkas bersegel lilin merah + tempat tinta & pena bulu di atas CouncilDeskMain (160, 105)
			canvas.draw_rect(Rect2(149.0, 101.0, 11.0, 8.0), COL_OUTLINE)
			canvas.draw_rect(Rect2(150.0, 102.0, 9.0, 6.0), COL_PAPER)
			canvas.draw_rect(Rect2(151.0, 103.0, 6.0, 1.0), COL_INK)
			canvas.draw_rect(Rect2(151.0, 105.0, 5.0, 1.0), COL_INK)
			canvas.draw_rect(Rect2(156.0, 105.0, 2.0, 2.0), COL_CRIMSON) # segel lilin merah
			# Wadah tinta & pena bulu putih di sisi kanan meja
			canvas.draw_rect(Rect2(165.0, 103.0, 4.0, 4.0), COL_OUTLINE)
			canvas.draw_rect(Rect2(166.0, 104.0, 2.0, 2.0), COL_ROYAL_BLUE)
			canvas.draw_rect(Rect2(167.0, 99.0, 2.0, 4.0), COL_PAPER)
			canvas.draw_rect(Rect2(169.0, 97.0, 2.0, 3.0), COL_PAPER)

		"garnisun_hall":
			# 1) Rak perisai baja berkaki kayu di lantai sisi kanan (218, 126) simetris dengan Papan Latihan (96, 126)
			_draw_shield_rack(canvas, 218.0, 126.0)
			# 2) Papan Latihan Garnisun berdiri di (96, 126) bebas dari GarBarrelL (60, 124) & GarTacticsTable (160, 134)
			_draw_standing_board(canvas, 96.0, 126.0, COL_CRIMSON)
			# 3) Peta taktis ringkas (16x9 px) + bidak merah-biru pas di dalam meja bundar GarTacticsTable (160, 119)
			canvas.draw_rect(Rect2(152.0, 115.0, 16.0, 9.0), COL_OUTLINE)
			canvas.draw_rect(Rect2(153.0, 116.0, 14.0, 7.0), COL_PAPER)
			canvas.draw_rect(Rect2(154.0, 118.0, 12.0, 1.0), COL_INK)
			canvas.draw_rect(Rect2(156.0, 120.0, 8.0, 1.0), COL_INK)
			# Bidak taktis biru (kota) & merah (ancaman)
			canvas.draw_rect(Rect2(155.0, 117.0, 2.0, 2.0), COL_ROYAL_BLUE)
			canvas.draw_rect(Rect2(158.0, 120.0, 2.0, 2.0), COL_ROYAL_BLUE)
			canvas.draw_rect(Rect2(163.0, 117.0, 2.0, 2.0), COL_CRIMSON)
			canvas.draw_rect(Rect2(164.0, 120.0, 2.0, 2.0), COL_CRIMSON)

		"linahome":
			# Meja makan tengah di int_room1.png (flip_h=true): permukaan x=61..87, vas bunga di x=74
			# Kiri vas: buku resep terbuka (62..71, 62..68)
			canvas.draw_rect(Rect2(62.0, 62.0, 9.0, 6.0), COL_OUTLINE)
			canvas.draw_rect(Rect2(63.0, 63.0, 3.0, 4.0), COL_PAPER)
			canvas.draw_rect(Rect2(67.0, 63.0, 3.0, 4.0), COL_PAPER)
			canvas.draw_rect(Rect2(63.0, 64.0, 3.0, 1.0), COL_INK)
			canvas.draw_rect(Rect2(67.0, 65.0, 3.0, 1.0), COL_INK)
			# Kanan vas: teko teh & piring kue madu hangat (79..86, 61..70)
			canvas.draw_rect(Rect2(79.0, 61.0, 5.0, 5.0), COL_OUTLINE)
			canvas.draw_rect(Rect2(80.0, 62.0, 3.0, 3.0), COL_CERAMIC)
			canvas.draw_rect(Rect2(81.0, 61.0, 1.0, 1.0), COL_GOLD)
			canvas.draw_rect(Rect2(79.0, 66.0, 7.0, 4.0), COL_OUTLINE)
			canvas.draw_rect(Rect2(80.0, 67.0, 5.0, 2.0), Color(0.92, 0.70, 0.30, 1.0))

		"cathedral_hall":
			# Kotak amal + buku amal terbuka + sekarung gandum titipan di lorong kiri (bebas bangku & karpet)
			_draw_alms_box(canvas, CATHEDRAL_ALMS_POS.x, CATHEDRAL_ALMS_POS.y)


func _draw_wall_board(canvas: CanvasItem, x: float, y: float, w: float, h: float, accent: Color) -> void:
	var hw: float = floorf(w * 0.5)
	var hh: float = floorf(h * 0.5)
	canvas.draw_rect(Rect2(x - hw, y - hh, w, h), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - hw + 1.0, y - hh + 1.0, w - 2.0, h - 2.0), COL_WOOD_HI)
	canvas.draw_rect(Rect2(x - hw + 2.0, y - hh + 2.0, w - 4.0, h - 4.0), COL_PAPER)
	canvas.draw_rect(Rect2(x - hw + 3.0, y - hh + 3.0, w - 6.0, 2.0), accent)
	canvas.draw_rect(Rect2(x - hw + 3.0, y - hh + 6.0, w - 8.0, 1.0), COL_INK)
	canvas.draw_rect(Rect2(x - hw + 3.0, y - hh + 8.0, w - 10.0, 1.0), COL_INK)


func _draw_wall_crest_banner(canvas: CanvasItem, x: float, y: float) -> void:
	canvas.draw_rect(Rect2(x - 6.0, y - 10.0, 12.0, 2.0), COL_GOLD)
	canvas.draw_rect(Rect2(x - 5.0, y - 8.0, 10.0, 16.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 4.0, y - 7.0, 8.0, 14.0), COL_ROYAL_BLUE)
	canvas.draw_rect(Rect2(x - 2.0, y - 3.0, 4.0, 5.0), COL_GOLD)
	canvas.draw_rect(Rect2(x - 1.0, y - 2.0, 2.0, 3.0), COL_PAPER)


func _draw_standing_board(canvas: CanvasItem, x: float, y: float, header_col: Color) -> void:
	canvas.draw_rect(Rect2(x - 10.0, y + 3.0, 21.0, 2.0), COL_SHADOW)
	# Kaki penyangga papan kayu beroutline tegas
	canvas.draw_rect(Rect2(x - 8.0, y - 3.0, 4.0, 7.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 7.0, y - 3.0, 2.0, 6.0), COL_WOOD_HI)
	canvas.draw_rect(Rect2(x + 4.0, y - 3.0, 4.0, 7.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x + 5.0, y - 3.0, 2.0, 6.0), COL_WOOD_HI)
	# Bingkai & kertas pengumuman
	canvas.draw_rect(Rect2(x - 10.0, y - 16.0, 20.0, 14.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 9.0, y - 15.0, 18.0, 12.0), COL_WOOD_HI)
	canvas.draw_rect(Rect2(x - 7.0, y - 13.0, 14.0, 8.0), COL_PAPER)
	canvas.draw_rect(Rect2(x - 6.0, y - 12.0, 12.0, 2.0), header_col)
	canvas.draw_rect(Rect2(x - 6.0, y - 9.0, 10.0, 1.0), COL_INK)
	canvas.draw_rect(Rect2(x - 6.0, y - 7.0, 8.0, 1.0), COL_INK)


func _draw_alms_box(canvas: CanvasItem, x: float, y: float) -> void:
	canvas.draw_rect(Rect2(x - 6.0, y + 3.0, 20.0, 2.0), COL_SHADOW)
	# Kotak amal kayu beroutline tegas + pita emas & celah koin
	canvas.draw_rect(Rect2(x - 5.0, y - 6.0, 11.0, 10.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 4.0, y - 5.0, 9.0, 8.0), COL_WOOD)
	canvas.draw_rect(Rect2(x - 4.0, y - 5.0, 9.0, 1.0), COL_WOOD_HI)
	canvas.draw_rect(Rect2(x - 2.0, y - 4.0, 5.0, 1.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 4.0, y - 1.0, 9.0, 1.0), COL_GOLD)
	# Buku amal terbuka berpita merah di atas tutup kotak
	canvas.draw_rect(Rect2(x - 4.0, y - 10.0, 9.0, 4.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 3.0, y - 9.0, 3.0, 2.0), COL_PAPER)
	canvas.draw_rect(Rect2(x + 1.0, y - 9.0, 3.0, 2.0), COL_PAPER)
	canvas.draw_rect(Rect2(x, y - 9.0, 1.0, 3.0), COL_CRIMSON)
	# Sekarung gandum kecil bersandar di sisi kanan kotak
	canvas.draw_rect(Rect2(x + 7.0, y - 4.0, 6.0, 8.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x + 8.0, y - 3.0, 4.0, 6.0), COL_BURLAP)
	canvas.draw_rect(Rect2(x + 8.0, y - 3.0, 4.0, 1.0), COL_WOOD)
	canvas.draw_rect(Rect2(x + 9.0, y - 5.0, 2.0, 1.0), COL_GOLD)


func _draw_shield_rack(canvas: CanvasItem, x: float, y: float) -> void:
	canvas.draw_rect(Rect2(x - 13.0, y + 3.0, 27.0, 2.0), COL_SHADOW)
	# Kaki penyangga rak kayu berdiri di lantai
	canvas.draw_rect(Rect2(x - 11.0, y - 4.0, 4.0, 8.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 10.0, y - 3.0, 2.0, 6.0), COL_WOOD_HI)
	canvas.draw_rect(Rect2(x + 7.0, y - 4.0, 4.0, 8.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x + 8.0, y - 3.0, 2.0, 6.0), COL_WOOD_HI)
	# Papan rak & 2 perisai baja prajurit
	canvas.draw_rect(Rect2(x - 13.0, y - 15.0, 26.0, 12.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 12.0, y - 14.0, 24.0, 10.0), COL_WOOD)
	for si: int in 2:
		var sx: float = x - 6.0 if si == 0 else x + 6.0
		canvas.draw_rect(Rect2(sx - 4.0, y - 13.0, 8.0, 8.0), COL_OUTLINE)
		canvas.draw_rect(Rect2(sx - 3.0, y - 12.0, 6.0, 6.0), COL_STEEL)
		canvas.draw_rect(Rect2(sx - 1.0, y - 11.0, 2.0, 4.0), COL_CRIMSON)


func _draw_animated_fx(canvas: CanvasItem) -> void:
	if _high_quality:
		match _room:
			"clinic_kitchen":
				# Uap hangat naik dari panci rebusan ClinicStove (126, 50) & teko ClinicTable (157, 123)
				_draw_steam(canvas, 126.0, 50.0, 3, 0.2)
				_draw_steam(canvas, 157.0, 123.0, 2, 1.4)
			"balai_dewan", "garnisun_hall":
				# Debu cahaya hangat melayang pelan di dalam sinar jendela
				for di: int in DUST_ANCHORS.size():
					var p: Vector2 = DUST_ANCHORS[di]
					var cyc: float = fposmod(_t * 0.22 + float(di) * 0.21, 1.0)
					var dx: float = roundf(p.x + sin(_t * 1.1 + float(di) * 1.9) * 5.0)
					var dy: float = roundf(p.y + cos(_t * 0.8 + float(di) * 1.4) * 3.0)
					var da: float = sin(cyc * PI) * 0.55
					canvas.draw_rect(Rect2(dx, dy, 1.0, 1.0), Color(1.0, 0.94, 0.68, da))
			"linahome":
				# Uap tipis hangat naik dari teko teh di meja rumah Lina (81, 60)
				_draw_steam(canvas, 81.0, 60.0, 2, 0.7)

	# Burst interaksi
	for b: Dictionary in _bursts:
		var prog: float = clampf(float(b["t"]) / maxf(0.1, float(b["dur"])), 0.0, 1.0)
		var pos: Vector2 = b["pos"] as Vector2
		var col: Color = b["color"] as Color
		var fade: float = 1.0 - prog
		var rad: float = 4.0 + prog * 14.0
		for pi: int in 8:
			var ang: float = float(pi) * (TAU / 8.0) + prog * 0.9
			var px: float = roundf(pos.x + cos(ang) * rad)
			var py: float = roundf(pos.y + sin(ang) * rad * 0.65 - prog * 8.0)
			canvas.draw_rect(Rect2(px, py, 2.0, 2.0), Color(col.r, col.g, col.b, fade * 0.92))


func _draw_steam(canvas: CanvasItem, x: float, y: float, count: int, seed_ph: float) -> void:
	for si: int in count:
		var ph: float = fposmod(_t * 0.75 + seed_ph + float(si) * (1.0 / float(count)), 1.0)
		var sx: float = roundf(x + float(si - 1) * 1.5 + sin(_t * 3.0 + float(si) * 2.1) * 1.1)
		var sy: float = roundf(y - ph * 8.0)
		canvas.draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(0.98, 0.96, 0.90, (1.0 - ph) * 0.72))

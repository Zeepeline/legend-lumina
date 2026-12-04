class_name InteriorAtmosphere
extends Node2D
## Pencahayaan hangat otomatis untuk semua peta interior (perapian, lilin/lentera berdenyut,
## altar Kristal Lumina berkilau, & sinar jendela miring).
## Hidup di bawah WorldRoot pada main.tscn agar tetap utuh walau seluruh peta diregenerasi.

const WINDOW_SHAFT_SHADER: Shader = preload("res://systems/world/window_shaft.gdshader")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")
const LANTERN_TEX: Texture2D = preload("res://assets/art/interior/int_lantern.png")
const CANDLESTAND_TEX: Texture2D = preload("res://assets/art/interior/int_candlestand.png")
const HALL_BG_TEXTURES: Dictionary = {
	"temple": preload("res://assets/art/interior/int_hall_temple.png"),
	"arsip": preload("res://assets/art/interior/int_hall_arsip.png"),
	"cathedral_hall": preload("res://assets/art/interior/int_hall_cathedral.png"),
	"kinn": preload("res://assets/art/interior/int_hall_kinn.png"),
	"arena": preload("res://assets/art/interior/int_hall_arena.png"),
}


class InteriorFlamesLayer extends Node2D:
	var flames: Array[Dictionary] = []
	var t_acc: float = 0.0
	var redraw_acc: float = 0.0

	func _process(delta: float) -> void:
		if flames.is_empty():
			return
		t_acc += delta
		redraw_acc += delta
		if redraw_acc >= 0.05:
			redraw_acc = 0.0
			queue_redraw()

	func _draw() -> void:
		for f: Dictionary in flames:
			var p: Vector2 = f["pos"] as Vector2
			var ph: float = float(f["phase"])
			var is_hearth: bool = bool(f["hearth"])
			var sway: float = roundf(sin(t_acc * 7.5 + ph) * 0.65)
			var flicker: float = 0.78 + 0.22 * sin(t_acc * 11.2 + ph * 1.8)
			if is_hearth:
				# Lidah api perapian hangat + 2 percikan bara naik
				draw_rect(Rect2(p.x - 4.0, p.y - 2.0, 9.0, 4.0), Color(0.95, 0.42, 0.12, 0.55 * flicker))
				draw_rect(Rect2(p.x - 2.0 + sway, p.y - 4.0, 5.0, 4.0), Color(1.0, 0.72, 0.24, 0.85 * flicker))
				draw_rect(Rect2(p.x - 1.0 + sway, p.y - 3.0, 3.0, 2.0), Color(1.0, 0.96, 0.76, 0.95))
				for si: int in 2:
					var sp: float = fmod(t_acc * 0.85 + ph + float(si) * 0.5, 1.0)
					var sx: float = roundf(p.x + sin(t_acc * 4.0 + float(si) * 2.5) * 3.0)
					var sy: float = roundf(p.y - 2.0 - sp * 10.0)
					draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 0.84, 0.40, (1.0 - sp) * 0.85))
			else:
				# Halo lembut + lidah api lilin/lentera 2x3 px berdenyut hangat
				draw_rect(Rect2(p.x - 2.0, p.y - 3.0, 5.0, 5.0), Color(1.0, 0.72, 0.26, 0.22 * flicker))
				draw_rect(Rect2(p.x - 1.0, p.y - 2.0, 2.0, 3.0), Color(1.0, 0.66, 0.20, 0.88 * flicker))
				draw_rect(Rect2(p.x + sway * 0.5, p.y - 3.0, 1.0, 1.0), Color(1.0, 0.82, 0.36, 0.82 * flicker))
				draw_rect(Rect2(p.x, p.y - 1.0, 1.0, 1.0), Color(1.0, 0.98, 0.84, 0.98))


var _lights: Array[Dictionary] = []
var _shafts: Array[Dictionary] = []
var _flames_layer: InteriorFlamesLayer = null
var _add_mat: CanvasItemMaterial = null


func _ready() -> void:
	name = "InteriorAtmosphere"
	z_index = 55
	z_as_relative = false
	_add_mat = CanvasItemMaterial.new()
	_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_add_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	if EventsBus.ref != null:
		EventsBus.ref.map_changed.connect(_on_map_changed)
		EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed"):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	call_deferred(&"_rebuild")


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_map_changed(_path: String, _spawn: StringName) -> void:
	call_deferred(&"_rebuild")


func _on_time_changed(_hour: float) -> void:
	_update_shaft_colors()


func _on_quality_changed(_high: bool) -> void:
	call_deferred(&"_rebuild")


func _process(_delta: float) -> void:
	if _lights.is_empty():
		return
	var t: float = float(Time.get_ticks_msec()) * 0.006
	for entry: Dictionary in _lights:
		var lt: PointLight2D = entry["light"] as PointLight2D
		var glow: Sprite2D = entry["glow"] as Sprite2D
		var base_e: float = float(entry["base_e"])
		var base_a: float = float(entry["base_a"])
		var ph: float = float(entry["phase"])
		var flick: float = 0.04 * sin(t + ph) + 0.025 * sin(t * 2.3 + ph * 1.7)
		if is_instance_valid(lt):
			lt.energy = maxf(0.1, base_e + flick)
		if is_instance_valid(glow):
			glow.modulate.a = clampf(base_a + flick * 0.35, 0.05, 0.45)


func _clear_all() -> void:
	_lights.clear()
	_shafts.clear()
	_flames_layer = null
	for ch: Node in get_children():
		ch.queue_free()


func _rebuild() -> void:
	_clear_all()
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or (not gs.is_indoor and not gs.is_dark_cave):
		visible = false
		set_process(false)
		return

	if gs.is_dark_cave:
		var cave_fx: CaveAtmosphereFx = CaveAtmosphereFx.new()
		add_child(cave_fx)
		visible = true
		set_process(false)
		return

	var map_file: String = gs.current_map.get_file().get_basename().to_lower()
	var high: bool = gs.visual_quality_high

	# Latar arsitektur ruangan 320x256 (dinding batu/kayu, jendela kaca patri, karpet, & bingkai gelap)
	# tetap aktif bahkan pada mode Kualitas Hemat agar ruangan selalu utuh & megah.
	if HALL_BG_TEXTURES.has(map_file):
		_add_hall_backdrop(HALL_BG_TEXTURES[map_file] as Texture2D)

	# Altar Kristal Lumina tetap tampil pada mode Hemat (hanya partikel/kilau yang hemat CPU)
	if map_file == "temple":
		_add_crystal_altar(Vector2(160.0, 86.0), true)
		_add_candlestand_prop(Vector2(122.0, 86.0))
		_add_candlestand_prop(Vector2(198.0, 86.0))
	elif map_file == "cathedral_hall":
		_add_crystal_altar(Vector2(160.0, 102.0), false)
	elif map_file == "home":
		_add_hearth_cooking_spot(Vector2(38.0, 44.0))
	elif map_file == "inn" or map_file == "kinn":
		_add_inn_gathering(map_file)
	elif map_file == "arsip":
		_add_archive_interior_rig(high)
	if map_file in ["inn", "kinn", "temple", "cathedral_hall", "elderhome"]:
		_add_interior_story_rig(map_file, high)
	if map_file in ["clinic_kitchen", "balai_dewan", "garnisun_hall", "linahome"]:
		_add_civic_interior_rig(map_file, high)

	if not high:
		visible = HALL_BG_TEXTURES.has(map_file) or map_file in ["home", "inn", "kinn", "elderhome", "clinic_kitchen", "balai_dewan", "garnisun_hall", "linahome"]
		set_process(false)
		return

	_flames_layer = InteriorFlamesLayer.new()
	_flames_layer.name = "InteriorFlames"
	_flames_layer.z_index = 4
	_flames_layer.z_as_relative = false
	add_child(_flames_layer)

	match map_file:
		"home":
			_add_warm_light(Vector2(38.0, 36.0), Color(1.0, 0.66, 0.28, 1.0), 0.78, 0.52, Vector2(0.30, 0.26), 0.24, 0.4)
			_add_flame(Vector2(38.0, 36.0), 0.4, true)
			_add_window_shaft(Vector2(62.0, 15.0), Vector2(34.0, 48.0), 0.34, 0.24)
			_add_window_shaft(Vector2(92.0, 15.0), Vector2(34.0, 46.0), 0.32, 0.22)
		"linahome":
			# RoomBg int_room1.png (127x111) memakai flip_h = true -> perapian di kanan (x = 89) & 2 jendela di kiri
			# z_index = -1 agar api perapian berada di atas RoomBg (-2) tetapi di BELAKANG BuWulan (0)
			_flames_layer.z_index = -1
			_add_warm_light(Vector2(89.0, 36.0), Color(1.0, 0.66, 0.28, 1.0), 0.78, 0.52, Vector2(0.30, 0.26), 0.24, 0.6)
			_add_flame(Vector2(89.0, 36.0), 0.6, true)
			_add_window_shaft(Vector2(16.0, 15.0), Vector2(34.0, 46.0), 0.28, 0.22)
			_add_window_shaft(Vector2(44.0, 15.0), Vector2(34.0, 48.0), 0.28, 0.24)
		"clinic_kitchen":
			# Tungku dapur hangat ClinicStove (126, 74 -> firebox y=64), sorot lembut meja teh ClinicTable (168, 146), & 2 sinar jendela
			_add_warm_light(Vector2(126.0, 62.0), Color(1.0, 0.66, 0.28, 1.0), 1.05, 0.50, Vector2(0.34, 0.28), 0.22, 0.5)
			_add_flame(Vector2(126.0, 64.0), 0.5, true)
			_add_warm_light(Vector2(168.0, 132.0), Color(1.0, 0.84, 0.48, 1.0), 0.85, 0.34, Vector2(0.28, 0.24), 0.14, 1.7)
			_add_window_shaft(Vector2(76.0, 14.0), Vector2(56.0, 92.0), 0.28, 0.24)
			_add_window_shaft(Vector2(194.0, 14.0), Vector2(56.0, 92.0), 0.28, 0.24)
		"balai_dewan":
			# 2 tempat lilin CouncilCandleL/R (114/206, 92; tinggi 35 -> sumbu y=61), sorot meja dewan (160, 114), & 2 sinar jendela
			_add_warm_light(Vector2(114.0, 62.0), Color(1.0, 0.78, 0.38, 1.0), 0.95, 0.46, Vector2(0.28, 0.24), 0.18, 0.8)
			_add_flame(Vector2(114.0, 61.0), 0.8, false)
			_add_warm_light(Vector2(206.0, 62.0), Color(1.0, 0.78, 0.38, 1.0), 0.95, 0.46, Vector2(0.28, 0.24), 0.18, 2.2)
			_add_flame(Vector2(206.0, 61.0), 2.2, false)
			_add_warm_light(Vector2(160.0, 112.0), Color(1.0, 0.82, 0.46, 1.0), 0.95, 0.36, Vector2(0.30, 0.26), 0.14, 1.5)
			_add_window_shaft(Vector2(78.0, 14.0), Vector2(56.0, 96.0), 0.28, 0.24)
			_add_window_shaft(Vector2(190.0, 14.0), Vector2(56.0, 96.0), 0.28, 0.24)
		"garnisun_hall":
			# 2 tiang lentera GarLanternL/R (110/204, 88; tinggi 35 -> nyala y=59), cahaya meja taktis (160, 126), & 2 sinar jendela
			_add_warm_light(Vector2(110.0, 60.0), Color(1.0, 0.72, 0.32, 1.0), 0.98, 0.48, Vector2(0.28, 0.24), 0.18, 0.6)
			_add_flame(Vector2(110.0, 59.0), 0.6, false)
			_add_warm_light(Vector2(204.0, 60.0), Color(1.0, 0.72, 0.32, 1.0), 0.98, 0.48, Vector2(0.28, 0.24), 0.18, 2.0)
			_add_flame(Vector2(204.0, 59.0), 2.0, false)
			_add_warm_light(Vector2(160.0, 124.0), Color(1.0, 0.78, 0.42, 1.0), 0.95, 0.36, Vector2(0.30, 0.26), 0.15, 1.3)
			_add_window_shaft(Vector2(78.0, 14.0), Vector2(54.0, 94.0), 0.28, 0.22)
			_add_window_shaft(Vector2(192.0, 14.0), Vector2(54.0, 94.0), 0.28, 0.22)
		"home_gallery":
			# Lilin meja kurator tengah + 2 lentera duduk di sudut lemari pajangan + 2 berkas cahaya jendela loteng
			_add_warm_light(Vector2(108.0, 95.0), Color(1.0, 0.74, 0.36, 1.0), 0.92, 0.46, Vector2(0.32, 0.28), 0.20, 0.7)
			_add_flame(Vector2(108.0, 95.0), 0.7, false)
			_add_lantern_prop(Vector2(47.0, 77.0), 1.3)
			_add_warm_light(Vector2(47.0, 75.0), Color(1.0, 0.78, 0.40, 1.0), 0.72, 0.38, Vector2(0.24, 0.22), 0.16, 1.3)
			_add_flame(Vector2(47.0, 73.0), 1.3, false)
			_add_lantern_prop(Vector2(193.0, 77.0), 2.5)
			_add_warm_light(Vector2(193.0, 75.0), Color(0.86, 0.92, 1.0, 1.0), 0.72, 0.38, Vector2(0.24, 0.22), 0.16, 2.5)
			_add_flame(Vector2(193.0, 73.0), 2.5, false)
			_add_window_shaft(Vector2(74.0, 15.0), Vector2(40.0, 58.0), 0.32, 0.22)
			_add_window_shaft(Vector2(166.0, 15.0), Vector2(40.0, 58.0), 0.32, 0.22)
		"inn":
			_add_lantern_prop(Vector2(86.0, 32.0), 1.2)
			_add_warm_light(Vector2(86.0, 30.0), Color(1.0, 0.74, 0.36, 1.0), 0.85, 0.46, Vector2(0.28, 0.26), 0.20, 1.2)
			_add_flame(Vector2(86.0, 29.0), 1.2, false)
			_add_window_shaft(Vector2(56.0, 14.0), Vector2(36.0, 48.0), 0.32, 0.24)
		"elderhome":
			_add_warm_light(Vector2(61.0, 52.0), Color(1.0, 0.72, 0.34, 1.0), 0.72, 0.50, Vector2(0.24, 0.22), 0.24, 2.1)
			_add_flame(Vector2(61.0, 51.0), 2.1, false)
			_add_window_shaft(Vector2(55.0, 13.0), Vector2(30.0, 46.0), 0.30, 0.22)
			_add_window_shaft(Vector2(78.0, 13.0), Vector2(30.0, 46.0), 0.30, 0.22)
		"kinn":
			_add_lantern_prop(Vector2(120.0, 114.0), 0.8)
			_add_warm_light(Vector2(120.0, 114.0), Color(1.0, 0.72, 0.34, 1.0), 1.15, 0.48, Vector2(0.36, 0.32), 0.20, 0.8)
			_add_flame(Vector2(120.0, 111.0), 0.8, false)
			_add_candlestand_prop(Vector2(214.0, 96.0))
			_add_warm_light(Vector2(214.0, 80.0), Color(1.0, 0.74, 0.38, 1.0), 1.05, 0.44, Vector2(0.32, 0.28), 0.18, 2.7)
			_add_flame(Vector2(214.0, 78.0), 2.7, false)
			_add_window_shaft(Vector2(76.0, 14.0), Vector2(54.0, 76.0), 0.34, 0.20)
			_add_window_shaft(Vector2(198.0, 14.0), Vector2(54.0, 76.0), 0.34, 0.20)
		"arsip":
			# Lampu meja banker hijau-emas (kiri meja) + pendaran jam pasir sihir cyan (kanan meja) + tempat lilin baca
			_add_warm_light(Vector2(148.0, 123.0), Color(0.68, 0.96, 0.70, 1.0), 0.72, 0.40, Vector2(0.24, 0.20), 0.16, 1.1)
			_add_warm_light(Vector2(171.0, 123.0), Color(0.46, 0.92, 1.0, 1.0), 0.56, 0.34, Vector2(0.18, 0.16), 0.15, 2.3)
			_add_warm_light(Vector2(118.0, 124.0), Color(1.0, 0.74, 0.36, 1.0), 0.78, 0.42, Vector2(0.24, 0.22), 0.18, 0.5)
			_add_flame(Vector2(118.0, 123.0), 0.5, false)
			# Dua berkas sinar matahari diagonal sejajar persis 2 jendela lancet int_hall_arsip.png
			_add_window_shaft(Vector2(130.0, 15.0), Vector2(64.0, 132.0), 0.30, 0.30)
			_add_window_shaft(Vector2(160.0, 15.0), Vector2(64.0, 132.0), 0.30, 0.30)
		"temple":
			_add_warm_light(Vector2(160.0, 66.0), Color(0.68, 0.94, 1.0, 1.0), 1.35, 0.52, Vector2(0.46, 0.40), 0.22, 0.5)
			_add_warm_light(Vector2(122.0, 70.0), Color(1.0, 0.78, 0.40, 1.0), 0.65, 0.36, Vector2(0.22, 0.20), 0.16, 1.4)
			_add_warm_light(Vector2(198.0, 70.0), Color(1.0, 0.78, 0.40, 1.0), 0.65, 0.36, Vector2(0.22, 0.20), 0.16, 2.8)
			_add_flame(Vector2(122.0, 68.0), 1.4, false)
			_add_flame(Vector2(198.0, 68.0), 2.8, false)
			_add_window_shaft(Vector2(116.0, 16.0), Vector2(92.0, 116.0), 0.24, 0.24)
		"cathedral_hall":
			_add_warm_light(Vector2(106.0, 70.0), Color(1.0, 0.80, 0.42, 1.0), 1.05, 0.44, Vector2(0.30, 0.26), 0.18, 0.7)
			_add_warm_light(Vector2(214.0, 70.0), Color(1.0, 0.80, 0.42, 1.0), 1.05, 0.44, Vector2(0.30, 0.26), 0.18, 2.2)
			_add_warm_light(Vector2(160.0, 84.0), Color(0.76, 0.95, 1.0, 1.0), 1.30, 0.46, Vector2(0.42, 0.36), 0.20, 1.4)
			_add_flame(Vector2(106.0, 69.0), 0.7, false)
			_add_flame(Vector2(214.0, 69.0), 2.2, false)
			_add_window_shaft(Vector2(86.0, 14.0), Vector2(56.0, 96.0), 0.26, 0.24)
			_add_window_shaft(Vector2(198.0, 14.0), Vector2(56.0, 96.0), 0.26, 0.24)
		"arena":
			# 4 obor dinding gelanggang + 2 lentera tiang samping + sorot cahaya atap koloseum
			var torch_xs: Array[float] = [86.0, 178.0, 270.0, 362.0]
			for ti: int in torch_xs.size():
				var tx: float = torch_xs[ti]
				var ph: float = 0.5 + float(ti) * 1.35
				_add_warm_light(Vector2(tx, 29.0), Color(1.0, 0.68, 0.26, 1.0), 0.95, 0.48, Vector2(0.28, 0.24), 0.20, ph)
				_add_flame(Vector2(tx, 27.0), ph, false)
			_add_warm_light(Vector2(110.0, 88.0), Color(1.0, 0.74, 0.36, 1.0), 1.0, 0.40, Vector2(0.26, 0.22), 0.15, 1.1)
			_add_warm_light(Vector2(338.0, 88.0), Color(1.0, 0.74, 0.36, 1.0), 1.0, 0.40, Vector2(0.26, 0.22), 0.15, 2.4)
			_add_window_shaft(Vector2(148.0, 36.0), Vector2(150.0, 140.0), 0.18, 0.16)
		_:
			visible = false
			set_process(false)
			return

	visible = true
	set_process(true)
	_update_shaft_colors()


func _add_hall_backdrop(tex: Texture2D) -> void:
	if tex == null:
		return
	var dark_bg: ColorRect = ColorRect.new()
	dark_bg.name = "HallVoidBackdrop"
	dark_bg.position = Vector2(-640.0, -420.0)
	dark_bg.size = Vector2(1760.0, 1280.0)
	dark_bg.color = Color(0.05, 0.035, 0.035, 1.0)
	dark_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dark_bg.z_index = -14
	dark_bg.z_as_relative = false
	add_child(dark_bg)

	var bg: Sprite2D = Sprite2D.new()
	bg.name = "HallRoomBg"
	bg.texture = tex
	bg.centered = false
	bg.position = Vector2.ZERO
	bg.z_index = -3
	bg.z_as_relative = false
	add_child(bg)


func _add_crystal_altar(pos: Vector2, with_pedestal: bool) -> void:
	var rig: LuminaCrystalRig = LuminaCrystalRig.new()
	rig.position = pos
	rig.z_index = 1
	rig.z_as_relative = false
	rig.configure(with_pedestal)
	add_child(rig)


func _add_hearth_cooking_spot(pos: Vector2) -> void:
	var spot: CookingSpot = CookingSpot.new()
	spot.name = "HearthCookingSpot"
	spot.position = pos
	spot.station_title_key = "ui_cook_hearth_title"
	spot.interact_radius = 20.0
	add_child(spot)


func _add_inn_gathering(inn_kind: String) -> void:
	var g: InnEveningGathering = InnEveningGathering.new()
	g.configure(inn_kind)
	add_child(g)


func _add_archive_interior_rig(high_quality: bool) -> void:
	var rig: ArchiveInteriorRig = ArchiveInteriorRig.new()
	rig.configure(high_quality)
	add_child(rig)


func _add_interior_story_rig(room_name: String, high_quality: bool) -> void:
	var rig: InteriorStoryRig = InteriorStoryRig.new()
	rig.configure(room_name, high_quality)
	add_child(rig)


func _add_civic_interior_rig(room_name: String, high_quality: bool) -> void:
	var rig: CivicInteriorRig = CivicInteriorRig.new()
	rig.configure(room_name, high_quality)
	add_child(rig)


func _add_candlestand_prop(pos: Vector2) -> void:
	var sp: Sprite2D = Sprite2D.new()
	sp.name = "SanctuaryCandle_%d" % int(pos.x)
	sp.texture = CANDLESTAND_TEX
	sp.position = pos
	sp.offset = Vector2(0.0, -14.0)
	sp.z_index = 0
	sp.z_as_relative = false
	add_child(sp)


func _add_lantern_prop(pos: Vector2, phase: float) -> void:
	var sp: Sprite2D = Sprite2D.new()
	sp.name = "TableLantern_%d" % int(pos.x)
	sp.texture = LANTERN_TEX
	sp.position = pos
	sp.offset = Vector2(0.0, -5.0)
	sp.scale = Vector2(0.75, 0.75)
	sp.z_index = 2
	sp.z_as_relative = false
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = SHIMMER_SHADER
	mat.set_shader_parameter(&"shine_color", Color(1.0, 0.90, 0.56, 1.0))
	mat.set_shader_parameter(&"shine_strength", 0.32)
	mat.set_shader_parameter(&"cycle_seconds", 4.6)
	mat.set_shader_parameter(&"pulse_strength", 0.14)
	mat.set_shader_parameter(&"phase_offset", phase)
	sp.material = mat
	add_child(sp)


func _add_flame(pos: Vector2, phase: float, is_hearth: bool) -> void:
	if _flames_layer != null:
		_flames_layer.flames.append({"pos": pos, "phase": phase, "hearth": is_hearth})


func _add_warm_light(pos: Vector2, col: Color, tex_scale: float, energy: float, glow_scale: Vector2, glow_a: float, phase: float) -> void:
	var lt: PointLight2D = PointLight2D.new()
	lt.name = "InteriorLight_%d" % _lights.size()
	lt.position = pos
	lt.color = col
	lt.texture = NightLightFx.radial_light_texture()
	lt.texture_scale = tex_scale
	lt.energy = energy
	add_child(lt)

	var glow: Sprite2D = Sprite2D.new()
	glow.name = "InteriorGlow_%d" % _lights.size()
	glow.position = pos
	glow.z_index = 3
	glow.z_as_relative = false
	glow.texture = NightLightFx.radial_light_texture()
	glow.scale = glow_scale
	glow.material = _add_mat
	glow.modulate = Color(col.r, col.g, col.b, glow_a)
	add_child(glow)

	_lights.append({
		"light": lt,
		"glow": glow,
		"base_e": energy,
		"base_a": glow_a,
		"phase": phase,
	})


func _add_window_shaft(pos: Vector2, sz: Vector2, slant: float, base_alpha: float) -> void:
	var cr: ColorRect = ColorRect.new()
	cr.name = "WindowShaft_%d" % _shafts.size()
	cr.position = pos
	cr.size = sz
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = WINDOW_SHAFT_SHADER
	mat.set_shader_parameter(&"slant", slant)
	cr.material = mat
	add_child(cr)
	_shafts.append({"mat": mat, "base_alpha": base_alpha})


func _update_shaft_colors() -> void:
	if _shafts.is_empty() or GameStateStore.ref == null:
		return
	var h: float = GameStateStore.ref.world_hour
	var rgb: Color = Color(1.0, 0.94, 0.74, 1.0)
	var mult: float = 1.0
	if h >= 16.0 and h < 18.8:
		var k: float = (h - 16.0) / 2.8
		rgb = Color(1.0, 0.94, 0.74).lerp(Color(1.0, 0.76, 0.44), k)
		mult = lerpf(1.0, 1.10, k)
	elif h >= 18.8 or h < 5.5:
		rgb = Color(0.62, 0.76, 1.0)
		mult = 0.52
	elif h >= 5.5 and h < 7.0:
		var k2: float = (h - 5.5) / 1.5
		rgb = Color(0.76, 0.78, 0.96).lerp(Color(1.0, 0.94, 0.74), k2)
		mult = lerpf(0.62, 1.0, k2)

	for s: Dictionary in _shafts:
		var mat: ShaderMaterial = s["mat"] as ShaderMaterial
		var ba: float = float(s["base_alpha"])
		if mat != null:
			mat.set_shader_parameter(&"shaft_color", Color(rgb.r, rgb.g, rgb.b, clampf(ba * mult, 0.06, 0.34)))

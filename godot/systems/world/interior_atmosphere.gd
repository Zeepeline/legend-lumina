class_name InteriorAtmosphere
extends Node2D
## Pencahayaan nyata (PointLight2D ber-shadow real-time + LightOccluder2D objek/sekat +
## cahaya jendela dinamis siang/sore/malam + api perapian/lentera berdenyut) untuk semua
## 13 peta interior di Legenda Lumina.
## Hidup di bawah WorldRoot pada main.tscn agar tetap utuh walau seluruh peta diregenerasi.

const WINDOW_SHAFT_SHADER: Shader = preload("res://systems/world/window_shaft.gdshader")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")
const OBJECT_SHADOW_SHADER: Shader = preload("res://systems/world/interior_object_shadow.gdshader")
const SHADOW_COLOR_WARM: Color = Color(0.06, 0.03, 0.02, 0.62)
const SHADOW_COLOR_COOL: Color = Color(0.04, 0.05, 0.10, 0.56)
const LIGHT_FLICKER_STEP: float = 0.05
const PROP_SHADOW_PATHS: Dictionary = {
	"inn": "res://assets/art/interior/shadows/inn_props.png",
	"home": "res://assets/art/interior/shadows/home_props.png",
	"home_gallery": "res://assets/art/interior/shadows/home_gallery_props.png",
	"elderhome": "res://assets/art/interior/shadows/elderhome_props.png",
	"linahome": "res://assets/art/interior/shadows/linahome_props.png",
	"temple": "res://assets/art/interior/shadows/temple_props.png",
	"kinn": "res://assets/art/interior/shadows/kinn_props.png",
	"arsip": "res://assets/art/interior/shadows/arsip_props.png",
	"balai_dewan": "res://assets/art/interior/shadows/balai_dewan_props.png",
	"cathedral_hall": "res://assets/art/interior/shadows/cathedral_hall_props.png",
	"clinic_kitchen": "res://assets/art/interior/shadows/clinic_kitchen_props.png",
	"garnisun_hall": "res://assets/art/interior/shadows/garnisun_hall_props.png",
	"arena": "res://assets/art/interior/shadows/arena_props.png",
}


class InteriorFlamesLayer extends Node2D:
	var flames: Array[Dictionary] = []
	var steams: Array[Dictionary] = []
	var motes: Array[Dictionary] = []
	var t_acc: float = 0.0
	var redraw_acc: float = 0.0

	func _process(delta: float) -> void:
		if not is_finite(delta) or delta <= 0.0:
			return
		t_acc = fmod(t_acc + delta, 3600.0)
		if flames.is_empty() and steams.is_empty() and motes.is_empty():
			return
		redraw_acc += delta
		if redraw_acc >= 0.05:
			redraw_acc = 0.0
			if DisplayServer.get_name() != "headless":
				queue_redraw()

	func _draw() -> void:
		for m: Dictionary in motes:
			var mp: Vector2 = m["pos"] as Vector2
			var mph: float = float(m["phase"])
			var msp: float = float(m["speed"])
			var mx: float = roundf(mp.x + sin(t_acc * msp + mph) * 5.0)
			var my: float = roundf(mp.y + cos(t_acc * msp * 0.72 + mph * 1.3) * 3.5)
			var ma: float = 0.14 + 0.22 * (0.5 + 0.5 * sin(t_acc * 1.15 + mph * 2.1))
			draw_rect(Rect2(mx, my, 1.0, 1.0), Color(1.0, 0.94, 0.76, ma))
		for s: Dictionary in steams:
			var sp_base: Vector2 = s["pos"] as Vector2
			var sph: float = float(s["phase"])
			var sw: float = float(s["width"])
			for wi: int in 3:
				var prog: float = fmod(t_acc * 0.42 + sph + float(wi) * 0.333, 1.0)
				var wx: float = roundf(sp_base.x + sin(t_acc * 2.4 + sph + float(wi) * 2.1) * (sw * 0.45) + (float(wi) - 1.0) * (sw * 0.25))
				var wy: float = roundf(sp_base.y - prog * 12.0)
				var wa: float = sin(prog * PI) * 0.34
				var sz: float = 2.0 if prog > 0.35 and prog < 0.78 else 1.0
				draw_rect(Rect2(wx, wy, sz, 1.0), Color(0.98, 0.95, 0.88, wa))
		for f: Dictionary in flames:
			var p: Vector2 = f["pos"] as Vector2
			var ph: float = float(f["phase"])
			var is_hearth: bool = bool(f["hearth"])
			var sway: float = roundf(sin(t_acc * 7.5 + ph) * 0.65)
			var flicker: float = 0.78 + 0.22 * sin(t_acc * 11.2 + ph * 1.8)
			if is_hearth:
				draw_rect(Rect2(p.x - 4.0, p.y - 2.0, 9.0, 4.0), Color(0.95, 0.42, 0.12, 0.55 * flicker))
				draw_rect(Rect2(p.x - 2.0 + sway, p.y - 4.0, 5.0, 4.0), Color(1.0, 0.72, 0.24, 0.85 * flicker))
				draw_rect(Rect2(p.x - 1.0 + sway, p.y - 3.0, 3.0, 2.0), Color(1.0, 0.96, 0.76, 0.95))
				for si: int in 2:
					var sp: float = fmod(t_acc * 0.85 + ph + float(si) * 0.5, 1.0)
					var sx: float = roundf(p.x + sin(t_acc * 4.0 + float(si) * 2.5) * 3.0)
					var sy: float = roundf(p.y - 2.0 - sp * 10.0)
					draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 0.84, 0.40, (1.0 - sp) * 0.85))
			else:
				draw_rect(Rect2(p.x - 2.0, p.y - 3.0, 5.0, 5.0), Color(1.0, 0.72, 0.26, 0.22 * flicker))
				draw_rect(Rect2(p.x - 1.0, p.y - 2.0, 2.0, 3.0), Color(1.0, 0.66, 0.20, 0.88 * flicker))
				draw_rect(Rect2(p.x + sway * 0.5, p.y - 3.0, 1.0, 1.0), Color(1.0, 0.82, 0.36, 0.82 * flicker))
				draw_rect(Rect2(p.x, p.y - 1.0, 1.0, 1.0), Color(1.0, 0.98, 0.84, 0.98))


var _lights: Array[Dictionary] = []
var _window_lights: Array[Dictionary] = []
var _shafts: Array[Dictionary] = []
var _shadow_light_positions: Array[Vector2] = []
var _flames_layer: InteriorFlamesLayer = null
var _add_mat: CanvasItemMaterial = null
var _shadow_mat: ShaderMaterial = null
var _t_acc: float = 0.0
var _flicker_acc: float = 0.0


func _ready() -> void:
	name = "InteriorAtmosphere"
	z_index = 55
	z_as_relative = false
	_add_mat = NightLightFx.additive_light_material()
	if EventsBus.ref != null:
		if not EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.connect(_on_map_changed)
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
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
	_update_time_lights()


func _on_quality_changed(_high: bool) -> void:
	call_deferred(&"_rebuild")


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_t_acc = fmod(_t_acc + delta, 3600.0)
	if _lights.is_empty():
		return
	_flicker_acc += delta
	if _flicker_acc < LIGHT_FLICKER_STEP:
		return
	_flicker_acc = 0.0
	var t: float = _t_acc * 6.0
	for entry: Dictionary in _lights:
		var lt: PointLight2D = entry["light"] as PointLight2D
		var glow: Sprite2D = entry["glow"] as Sprite2D
		var base_e: float = float(entry["base_e"])
		var base_a: float = float(entry["base_a"])
		var ph: float = float(entry["phase"])
		var flick: float = 0.045 * sin(t + ph) + 0.025 * sin(t * 2.3 + ph * 1.7)
		if is_instance_valid(lt):
			lt.energy = maxf(0.12, base_e + flick)
		if is_instance_valid(glow):
			glow.modulate.a = clampf(base_a + flick * 0.35, 0.05, 0.45)


func _clear_all() -> void:
	_lights.clear()
	_window_lights.clear()
	_shafts.clear()
	_shadow_light_positions.clear()
	_flames_layer = null
	_shadow_mat = null
	for ch: Node in get_children():
		remove_child(ch)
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

	# Elemen interaktif & cerita ruangan (tetap aktif pada mode Hemat)
	if map_file == "temple":
		_add_crystal_altar(Vector2(160.0, 96.0), true)
	elif map_file == "cathedral_hall":
		_add_crystal_altar(Vector2(160.0, 92.0), false)
	elif map_file == "home":
		_add_hearth_cooking_spot(Vector2(46.0, 76.0))
	elif map_file == "inn" or map_file == "kinn":
		_add_inn_gathering(map_file)
	elif map_file == "arsip":
		_add_archive_interior_rig(high)
	if map_file in ["inn", "kinn", "temple", "cathedral_hall", "elderhome"]:
		_add_interior_story_rig(map_file, high)
	if map_file in ["clinic_kitchen", "balai_dewan", "garnisun_hall", "linahome"]:
		_add_civic_interior_rig(map_file, high)

	if not high:
		visible = map_file in [
			"home", "inn", "kinn", "elderhome", "temple", "arsip",
			"cathedral_hall", "clinic_kitchen", "balai_dewan", "garnisun_hall", "linahome",
		]
		set_process(false)
		return

	_flames_layer = InteriorFlamesLayer.new()
	_flames_layer.name = "InteriorFlames"
	_flames_layer.z_index = 4
	_flames_layer.z_as_relative = false
	_flames_layer.set_process(DisplayServer.get_name() != "headless")
	add_child(_flames_layer)
	_add_object_shadow_layers(map_file)

	match map_file:
		"inn":
			# Tavern Desa Lumina (480x320) - pusat cahaya tepat di inti api/lentera masing-masing objek
			var inn_grief: bool = gs.story_stage >= 8 and gs.story_stage <= 11
			var inn_e_mult: float = 0.94 if inn_grief else 1.0
			_add_warm_light(Vector2(117.0, 66.0), Color(1.0, 0.62, 0.24, 1.0), 1.35, 0.85 * inn_e_mult, Vector2(0.36, 0.30), 0.22, 0.4, true)
			_add_flame(Vector2(117.0, 66.0), 0.4, true)
			_add_warm_light(Vector2(124.0, 124.4), Color(1.0, 0.76, 0.38, 1.0), 1.10, 0.58 * inn_e_mult, Vector2(0.28, 0.24), 0.16, 1.1, true)
			_add_flame(Vector2(124.0, 124.4), 1.1, false)
			_add_warm_light(Vector2(390.0, 108.4), Color(1.0, 0.76, 0.38, 1.0), 1.15, 0.60 * inn_e_mult, Vector2(0.28, 0.24), 0.16, 1.7, true)
			_add_flame(Vector2(390.0, 108.4), 1.7, false)
			_add_warm_light(Vector2(57.0, 192.4), Color(1.0, 0.76, 0.38, 1.0), 1.10, 0.56 * inn_e_mult, Vector2(0.26, 0.22), 0.14, 2.3, true)
			_add_flame(Vector2(57.0, 192.4), 2.3, false)
			_add_warm_light(Vector2(158.0, 253.4), Color(1.0, 0.76, 0.38, 1.0), 1.25, 0.64 * inn_e_mult, Vector2(0.28, 0.24), 0.15, 2.9, true)
			_add_flame(Vector2(158.0, 253.4), 2.9, false)
			_add_warm_light(Vector2(338.0, 183.4), Color(1.0, 0.76, 0.38, 1.0), 1.25, 0.64 * inn_e_mult, Vector2(0.28, 0.24), 0.15, 3.5, true)
			_add_flame(Vector2(338.0, 183.4), 3.5, false)
			_add_warm_light(Vector2(426.0, 197.4), Color(1.0, 0.74, 0.36, 1.0), 1.05, 0.52 * inn_e_mult, Vector2(0.24, 0.20), 0.14, 4.1, false)
			_add_flame(Vector2(426.0, 197.4), 4.1, false)
			_add_warm_light(Vector2(424.0, 257.4), Color(1.0, 0.74, 0.36, 1.0), 1.05, 0.52 * inn_e_mult, Vector2(0.24, 0.20), 0.14, 4.7, false)
			_add_flame(Vector2(424.0, 257.4), 4.7, false)
			if inn_grief:
				# Cahaya kecil hangat lilin kenangan Mila di pojok konter Bu Rina
				_add_warm_light(Vector2(270.0, 88.0), Color(1.0, 0.78, 0.36, 1.0), 0.55, 0.42, Vector2(0.16, 0.14), 0.15, 0.9, false)
			# Uap hangat kuali sup di konter saji & kuali dapur + debu hangat melayang
			_add_steam(Vector2(196.0, 86.0), 0.2, 5.0)
			_add_steam(Vector2(61.0, 55.0), 0.65, 4.0)
			_add_dust_motes(Rect2(36.0, 48.0, 408.0, 224.0), 12, 701)
			_add_window_light_and_shaft(Vector2(66.0, 44.0), Vector2(46.0, 62.0), 0.26, 0.20, 0.85, 0.42)
			# Sekat dapur, konter, meja, barel, pot -> real shadow!
			_add_occluders_safe([
				Rect2(14, 102, 54, 12), Rect2(108, 102, 46, 12), Rect2(146, 18, 12, 92),
				Rect2(318, 18, 12, 118), Rect2(162, 88, 138, 22),
				Rect2(26, 178, 52, 18), Rect2(146, 178, 25, 42), Rect2(326, 178, 25, 42),
				Rect2(146, 248, 25, 42), Rect2(326, 248, 25, 42),
				Rect2(414, 192, 24, 22), Rect2(412, 252, 24, 22), Rect2(46, 250, 24, 22),
				Rect2(26, 142, 32, 16), Rect2(160, 122, 14, 22),
			])

		"home":
			# Rumah Arka (320x224)
			_add_warm_light(Vector2(44.0, 64.2), Color(1.0, 0.62, 0.24, 1.0), 1.25, 0.86, Vector2(0.34, 0.28), 0.22, 0.4, true)
			_add_flame(Vector2(44.0, 64.2), 0.4, true)
			_add_steam(Vector2(44.0, 58.0), 0.3, 3.5)
			_add_dust_motes(Rect2(32.0, 48.0, 256.0, 144.0), 7, 307)
			_add_warm_light(Vector2(178.0, 38.4), Color(1.0, 0.78, 0.40, 1.0), 1.15, 0.56, Vector2(0.26, 0.22), 0.16, 1.2, true)
			_add_flame(Vector2(178.0, 38.4), 1.2, false)
			_add_warm_light(Vector2(73.0, 127.5), Color(1.0, 0.76, 0.38, 1.0), 1.05, 0.52, Vector2(0.24, 0.20), 0.14, 2.4, true)
			_add_flame(Vector2(73.0, 127.5), 2.4, false)
			_add_window_light_and_shaft(Vector2(94.0, 46.0), Vector2(40.0, 66.0), 0.28, 0.22, 0.90, 0.46)
			_add_window_light_and_shaft(Vector2(206.0, 46.0), Vector2(40.0, 66.0), 0.28, 0.22, 0.90, 0.46)
			_add_occluders_safe([
				Rect2(124, 52, 36, 18), Rect2(270, 74, 26, 40), Rect2(249, 88, 12, 12),
				Rect2(42, 122, 50, 28), Rect2(26, 184, 32, 16),
				Rect2(114, 184, 14, 14), Rect2(278, 184, 16, 16),
			])

		"home_gallery":
			# Galeri Loteng Arka (240x176)
			_add_warm_light(Vector2(90.0, 34.4), Color(1.0, 0.78, 0.40, 1.0), 0.95, 0.52, Vector2(0.24, 0.20), 0.16, 0.8, true)
			_add_flame(Vector2(90.0, 34.4), 0.8, false)
			_add_warm_light(Vector2(149.0, 34.4), Color(1.0, 0.78, 0.40, 1.0), 0.95, 0.52, Vector2(0.24, 0.20), 0.16, 1.9, true)
			_add_flame(Vector2(149.0, 34.4), 1.9, false)
			_add_warm_light(Vector2(137.5, 90.5), Color(1.0, 0.76, 0.36, 1.0), 1.00, 0.56, Vector2(0.26, 0.22), 0.16, 2.7, true)
			_add_flame(Vector2(137.5, 90.5), 2.7, false)
			_add_window_light_and_shaft(Vector2(56.0, 42.0), Vector2(36.0, 58.0), 0.28, 0.22, 0.82, 0.44)
			_add_window_light_and_shaft(Vector2(183.0, 42.0), Vector2(36.0, 58.0), 0.28, 0.22, 0.82, 0.44)
			_add_occluders_safe([
				Rect2(16, 76, 34, 34), Rect2(188, 76, 34, 34),
				Rect2(93, 94, 52, 22), Rect2(16, 142, 14, 14), Rect2(210, 142, 14, 14),
			])

		"elderhome":
			# Rumah Tetua Desa (320x224)
			_add_warm_light(Vector2(42.0, 64.2), Color(1.0, 0.62, 0.24, 1.0), 1.25, 0.86, Vector2(0.34, 0.28), 0.22, 0.5, true)
			_add_flame(Vector2(42.0, 64.2), 0.5, true)
			_add_steam(Vector2(42.0, 58.0), 0.4, 3.2)
			_add_dust_motes(Rect2(36.0, 52.0, 248.0, 136.0), 7, 419)
			_add_warm_light(Vector2(272.0, 38.4), Color(1.0, 0.78, 0.40, 1.0), 1.05, 0.54, Vector2(0.26, 0.22), 0.16, 1.5, true)
			_add_flame(Vector2(272.0, 38.4), 1.5, false)
			_add_warm_light(Vector2(177.5, 118.5), Color(1.0, 0.76, 0.38, 1.0), 1.15, 0.60, Vector2(0.28, 0.24), 0.16, 2.1, true)
			_add_flame(Vector2(177.5, 118.5), 2.1, false)
			_add_warm_light(Vector2(62.0, 148.4), Color(1.0, 0.76, 0.38, 1.0), 0.90, 0.48, Vector2(0.22, 0.18), 0.14, 3.0, true)
			_add_flame(Vector2(62.0, 148.4), 3.0, false)
			_add_window_light_and_shaft(Vector2(160.0, 46.0), Vector2(44.0, 72.0), 0.26, 0.22, 0.95, 0.48)
			_add_occluders_safe([
				Rect2(76, 52, 36, 18), Rect2(212, 52, 36, 18), Rect2(270, 74, 26, 40),
				Rect2(134, 124, 52, 22), Rect2(48, 146, 26, 20),
				Rect2(26, 184, 16, 16), Rect2(256, 184, 14, 16), Rect2(280, 184, 14, 14),
			])

		"linahome":
			# Rumah Lina & Bu Wulan (320x224)
			_add_warm_light(Vector2(40.0, 64.2), Color(1.0, 0.62, 0.24, 1.0), 1.25, 0.86, Vector2(0.34, 0.28), 0.22, 0.6, true)
			_add_flame(Vector2(40.0, 64.2), 0.6, true)
			_add_warm_light(Vector2(286.0, 38.4), Color(1.0, 0.78, 0.40, 1.0), 1.05, 0.54, Vector2(0.26, 0.22), 0.16, 1.8, true)
			_add_flame(Vector2(286.0, 38.4), 1.8, false)
			_add_warm_light(Vector2(166.0, 137.4), Color(1.0, 0.76, 0.38, 1.0), 1.15, 0.58, Vector2(0.26, 0.22), 0.15, 2.6, true)
			_add_flame(Vector2(166.0, 137.4), 2.6, false)
			_add_window_light_and_shaft(Vector2(114.0, 46.0), Vector2(40.0, 66.0), 0.28, 0.22, 0.90, 0.46)
			_add_window_light_and_shaft(Vector2(200.0, 46.0), Vector2(40.0, 66.0), 0.28, 0.22, 0.90, 0.46)
			_add_occluders_safe([
				Rect2(66, 62, 46, 18), Rect2(226, 52, 36, 18), Rect2(270, 74, 26, 40),
				Rect2(134, 134, 52, 26), Rect2(26, 148, 22, 16),
				Rect2(26, 182, 16, 16), Rect2(50, 184, 14, 14), Rect2(278, 184, 16, 16),
			])

		"temple":
			# Kuil Penjaga Cahaya (320x256)
			var altar_e: float = 0.84 if gs.story_stage >= 15 else 0.76
			_add_warm_light(Vector2(160.0, 86.0), Color(0.62, 0.92, 1.0, 1.0), 1.55, altar_e, Vector2(0.46, 0.40), 0.22, 0.5, true, true)
			_add_dust_motes(Rect2(44.0, 64.0, 232.0, 148.0), 8, 523)
			_add_warm_light(Vector2(108.0, 73.7), Color(1.0, 0.72, 0.30, 1.0), 1.05, 0.62, Vector2(0.26, 0.22), 0.18, 1.2, true)
			_add_flame(Vector2(108.0, 73.7), 1.2, false)
			_add_warm_light(Vector2(211.0, 73.7), Color(1.0, 0.72, 0.30, 1.0), 1.05, 0.62, Vector2(0.26, 0.22), 0.18, 2.4, true)
			_add_flame(Vector2(211.0, 73.7), 2.4, false)
			_add_warm_light(Vector2(118.0, 203.7), Color(1.0, 0.72, 0.30, 1.0), 0.95, 0.56, Vector2(0.24, 0.20), 0.16, 3.1, true)
			_add_flame(Vector2(118.0, 203.7), 3.1, false)
			_add_warm_light(Vector2(201.0, 203.7), Color(1.0, 0.72, 0.30, 1.0), 0.95, 0.56, Vector2(0.24, 0.20), 0.16, 4.0, true)
			_add_flame(Vector2(201.0, 203.7), 4.0, false)
			_add_window_light_and_shaft(Vector2(160.0, 44.0), Vector2(56.0, 86.0), 0.24, 0.22, 1.05, 0.42)
			_add_occluders_safe([
				Rect2(24, 52, 36, 18), Rect2(260, 52, 36, 18),
				Rect2(46, 164, 50, 10), Rect2(46, 190, 50, 10),
				Rect2(224, 164, 50, 10), Rect2(224, 190, 50, 10),
				Rect2(24, 214, 16, 16), Rect2(278, 214, 16, 16),
			])

		"kinn":
			# Penginapan Kota Lumina (320x256)
			_add_warm_light(Vector2(126.0, 38.4), Color(1.0, 0.78, 0.40, 1.0), 1.15, 0.62, Vector2(0.28, 0.24), 0.18, 0.8, true)
			_add_flame(Vector2(126.0, 38.4), 0.8, false)
			_add_warm_light(Vector2(72.0, 166.4), Color(1.0, 0.74, 0.36, 1.0), 1.10, 0.60, Vector2(0.26, 0.22), 0.16, 1.9, true)
			_add_flame(Vector2(72.0, 166.4), 1.9, false)
			_add_warm_light(Vector2(160.0, 108.0), Color(1.0, 0.76, 0.38, 1.0), 1.05, 0.42, Vector2(0.24, 0.20), 0.10, 2.7, false)
			_add_steam(Vector2(146.0, 100.0), 0.35, 4.0)
			_add_dust_motes(Rect2(36.0, 56.0, 248.0, 152.0), 8, 613)
			_add_window_light_and_shaft(Vector2(46.0, 44.0), Vector2(44.0, 72.0), 0.28, 0.22, 0.90, 0.46)
			_add_window_light_and_shaft(Vector2(268.0, 44.0), Vector2(44.0, 72.0), 0.28, 0.22, 0.90, 0.46)
			_add_occluders_safe([
				Rect2(66, 52, 52, 18), Rect2(112, 100, 96, 24), Rect2(268, 154, 26, 40),
				Rect2(58, 160, 28, 24), Rect2(26, 106, 16, 42),
				Rect2(24, 214, 16, 16), Rect2(280, 214, 14, 14),
			])

		"arsip":
			# Arsip & Perpustakaan Kota (320x256)
			_add_dust_motes(Rect2(40.0, 60.0, 240.0, 148.0), 8, 739)
			_add_warm_light(Vector2(140.0, 38.4), Color(1.0, 0.78, 0.40, 1.0), 1.05, 0.54, Vector2(0.26, 0.22), 0.16, 0.5, true)
			_add_flame(Vector2(140.0, 38.4), 0.5, false)
			_add_warm_light(Vector2(179.0, 38.4), Color(1.0, 0.78, 0.40, 1.0), 1.05, 0.54, Vector2(0.26, 0.22), 0.16, 1.6, true)
			_add_flame(Vector2(179.0, 38.4), 1.6, false)
			_add_warm_light(Vector2(177.5, 108.5), Color(0.84, 0.94, 0.76, 1.0), 1.15, 0.58, Vector2(0.28, 0.24), 0.16, 2.3, true)
			_add_flame(Vector2(177.5, 108.5), 2.3, false)
			_add_warm_light(Vector2(259.0, 156.4), Color(1.0, 0.76, 0.38, 1.0), 1.05, 0.54, Vector2(0.24, 0.20), 0.15, 3.2, true)
			_add_flame(Vector2(259.0, 156.4), 3.2, false)
			_add_window_light_and_shaft(Vector2(160.0, 44.0), Vector2(56.0, 92.0), 0.28, 0.24, 1.00, 0.48)
			_add_occluders_safe([
				Rect2(24, 52, 36, 18), Rect2(68, 52, 36, 18), Rect2(216, 52, 36, 18), Rect2(260, 52, 36, 18),
				Rect2(134, 112, 52, 22), Rect2(46, 150, 26, 44), Rect2(246, 150, 26, 44),
				Rect2(24, 214, 16, 16), Rect2(278, 214, 16, 16),
			])

		"balai_dewan":
			# Balai Dewan Kota (320x256)
			_add_warm_light(Vector2(100.0, 75.7), Color(1.0, 0.72, 0.32, 1.0), 1.10, 0.62, Vector2(0.28, 0.24), 0.18, 0.8, true)
			_add_flame(Vector2(100.0, 75.7), 0.8, false)
			_add_warm_light(Vector2(218.0, 75.7), Color(1.0, 0.72, 0.32, 1.0), 1.10, 0.62, Vector2(0.28, 0.24), 0.18, 2.2, true)
			_add_flame(Vector2(218.0, 75.7), 2.2, false)
			_add_warm_light(Vector2(177.5, 96.5), Color(1.0, 0.80, 0.44, 1.0), 1.10, 0.54, Vector2(0.26, 0.22), 0.15, 1.5, true)
			_add_flame(Vector2(177.5, 96.5), 1.5, false)
			_add_window_light_and_shaft(Vector2(78.0, 44.0), Vector2(48.0, 82.0), 0.28, 0.22, 0.95, 0.46)
			_add_window_light_and_shaft(Vector2(240.0, 44.0), Vector2(48.0, 82.0), 0.28, 0.22, 0.95, 0.46)
			_add_occluders_safe([
				Rect2(24, 52, 36, 18), Rect2(260, 52, 36, 18),
				Rect2(134, 98, 52, 24),
				Rect2(42, 156, 50, 10), Rect2(42, 186, 50, 10),
				Rect2(226, 156, 50, 10), Rect2(226, 186, 50, 10),
				Rect2(24, 214, 16, 16), Rect2(278, 214, 16, 16),
			])

		"cathedral_hall":
			# Aula Katedral Kota (320x256)
			_add_dust_motes(Rect2(44.0, 62.0, 232.0, 148.0), 8, 821)
			_add_warm_light(Vector2(160.0, 88.0), Color(0.76, 0.94, 1.0, 1.0), 1.45, 0.66, Vector2(0.42, 0.36), 0.20, 1.4, true, true)
			_add_warm_light(Vector2(94.0, 69.7), Color(1.0, 0.74, 0.32, 1.0), 1.15, 0.64, Vector2(0.28, 0.24), 0.18, 0.7, true)
			_add_flame(Vector2(94.0, 69.7), 0.7, false)
			_add_warm_light(Vector2(224.0, 69.7), Color(1.0, 0.74, 0.32, 1.0), 1.15, 0.64, Vector2(0.28, 0.24), 0.18, 2.2, true)
			_add_flame(Vector2(224.0, 69.7), 2.2, false)
			_add_warm_light(Vector2(177.5, 74.5), Color(1.0, 0.78, 0.40, 1.0), 0.95, 0.48, Vector2(0.22, 0.18), 0.14, 3.1, true)
			_add_flame(Vector2(177.5, 74.5), 3.1, false)
			_add_window_light_and_shaft(Vector2(64.0, 44.0), Vector2(46.0, 82.0), 0.26, 0.22, 0.90, 0.44)
			_add_window_light_and_shaft(Vector2(160.0, 44.0), Vector2(54.0, 88.0), 0.26, 0.24, 1.00, 0.46)
			_add_window_light_and_shaft(Vector2(256.0, 44.0), Vector2(46.0, 82.0), 0.26, 0.22, 0.90, 0.44)
			_add_occluders_safe([
				Rect2(134, 78, 52, 22),
				Rect2(42, 138, 50, 10), Rect2(42, 166, 50, 10), Rect2(42, 194, 50, 10),
				Rect2(226, 138, 50, 10), Rect2(226, 166, 50, 10), Rect2(226, 194, 50, 10),
				Rect2(24, 214, 16, 16), Rect2(278, 214, 16, 16),
			])

		"clinic_kitchen":
			# Klinik & Dapur Umum (320x256)
			_add_warm_light(Vector2(38.0, 64.2), Color(1.0, 0.62, 0.24, 1.0), 1.25, 0.86, Vector2(0.34, 0.28), 0.22, 0.5, true)
			_add_flame(Vector2(38.0, 64.2), 0.5, true)
			_add_steam(Vector2(38.0, 58.0), 0.25, 3.6)
			_add_dust_motes(Rect2(40.0, 58.0, 236.0, 148.0), 6, 907)
			_add_warm_light(Vector2(154.0, 38.4), Color(1.0, 0.78, 0.40, 1.0), 1.15, 0.58, Vector2(0.28, 0.24), 0.16, 1.7, true)
			_add_flame(Vector2(154.0, 38.4), 1.7, false)
			_add_warm_light(Vector2(79.0, 169.4), Color(1.0, 0.76, 0.38, 1.0), 1.05, 0.54, Vector2(0.24, 0.20), 0.14, 2.5, true)
			_add_flame(Vector2(79.0, 169.4), 2.5, false)
			_add_window_light_and_shaft(Vector2(106.0, 44.0), Vector2(44.0, 74.0), 0.28, 0.22, 0.90, 0.46)
			_add_window_light_and_shaft(Vector2(228.0, 44.0), Vector2(44.0, 74.0), 0.28, 0.22, 0.90, 0.46)
			_add_occluders_safe([
				Rect2(68, 60, 46, 18), Rect2(24, 96, 16, 34), Rect2(166, 52, 36, 18),
				Rect2(48, 164, 50, 26), Rect2(268, 74, 26, 40), Rect2(268, 138, 26, 40),
				Rect2(246, 110, 12, 12), Rect2(26, 212, 22, 16),
				Rect2(106, 214, 14, 14), Rect2(278, 212, 16, 16),
			])

		"garnisun_hall":
			# Aula Garnisun Penjaga (320x256)
			_add_warm_light(Vector2(90.0, 38.4), Color(1.0, 0.74, 0.34, 1.0), 1.10, 0.60, Vector2(0.26, 0.22), 0.16, 0.6, true)
			_add_flame(Vector2(90.0, 38.4), 0.6, false)
			_add_warm_light(Vector2(228.0, 38.4), Color(1.0, 0.74, 0.34, 1.0), 1.10, 0.60, Vector2(0.26, 0.22), 0.16, 2.0, true)
			_add_flame(Vector2(228.0, 38.4), 2.0, false)
			_add_warm_light(Vector2(160.0, 148.4), Color(1.0, 0.76, 0.38, 1.0), 1.25, 0.64, Vector2(0.30, 0.26), 0.16, 1.3, true)
			_add_flame(Vector2(160.0, 148.4), 1.3, false)
			_add_warm_light(Vector2(278.0, 203.7), Color(1.0, 0.68, 0.28, 1.0), 1.05, 0.62, Vector2(0.26, 0.22), 0.18, 2.8, true)
			_add_flame(Vector2(278.0, 203.7), 2.8, false)
			_add_occluders_safe([
				Rect2(26, 52, 42, 18), Rect2(252, 52, 42, 18),
				Rect2(146, 144, 28, 22), Rect2(268, 136, 26, 40),
				Rect2(26, 104, 16, 42), Rect2(26, 208, 34, 18),
			])

		"arena":
			# Gelanggang / Arena Pertarungan (448x352)
			var braziers: Array[Vector2] = [
				Vector2(54.0, 79.7), Vector2(392.0, 79.7),
				Vector2(54.0, 279.7), Vector2(392.0, 279.7),
			]
			for bi: int in braziers.size():
				var bp: Vector2 = braziers[bi]
				var ph: float = 0.5 + float(bi) * 1.35
				_add_warm_light(bp, Color(1.0, 0.66, 0.26, 1.0), 1.45, 0.74, Vector2(0.32, 0.28), 0.20, ph, true)
				_add_flame(bp, ph, false)
			# Sorot terbuka atap gelanggang di tengah
			_add_window_light_and_shaft(Vector2(224.0, 120.0), Vector2(150.0, 140.0), 0.18, 0.16, 1.95, 0.42)
			_add_occluders_safe([
				Rect2(22, 152, 26, 28), Rect2(400, 152, 26, 28),
				Rect2(26, 230, 16, 40), Rect2(406, 230, 16, 40),
				Rect2(88, 72, 50, 10), Rect2(310, 72, 50, 10),
			])
		_:
			visible = false
			set_process(false)
			return

	visible = true
	set_process(true)
	_update_time_lights()


func _add_object_shadow_layers(map_file: String) -> void:
	## Memasang Contact Shadow (AO) + Directional Cast Shadow per objek furnitur/prop
	## di lantai (z_index = -1), tepat di atas RoomBg (-2) dan di bawah YSorted (0).
	if not PROP_SHADOW_PATHS.has(map_file):
		return
	var tex_path: String = str(PROP_SHADOW_PATHS[map_file])
	if not ResourceLoader.exists(tex_path):
		return
	var props_tex: Texture2D = ResourceLoader.load(tex_path) as Texture2D
	if props_tex == null:
		return

	_shadow_mat = ShaderMaterial.new()
	_shadow_mat.shader = OBJECT_SHADOW_SHADER
	_shadow_mat.set_shader_parameter(&"shadow_color", Color(0.08, 0.04, 0.03, 0.56))
	_shadow_mat.set_shader_parameter(&"shadow_offset", Vector2(2.5, 4.0))
	_shadow_mat.set_shader_parameter(&"contact_strength", 0.68)
	_shadow_mat.set_shader_parameter(&"cast_strength", 0.54)

	var shadow_spr: Sprite2D = Sprite2D.new()
	shadow_spr.name = "ObjectShadowSprite"
	shadow_spr.centered = false
	shadow_spr.position = Vector2.ZERO
	shadow_spr.z_index = -1
	shadow_spr.z_as_relative = false
	shadow_spr.texture = props_tex
	shadow_spr.material = _shadow_mat
	add_child(shadow_spr)

	var props_spr: Sprite2D = Sprite2D.new()
	props_spr.name = "PropsCrispSprite"
	props_spr.centered = false
	props_spr.position = Vector2.ZERO
	props_spr.z_index = -1
	props_spr.z_as_relative = false
	props_spr.texture = props_tex
	add_child(props_spr)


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
	spot.interact_radius = 24.0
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


func _add_flame(pos: Vector2, phase: float, is_hearth: bool) -> void:
	if _flames_layer != null:
		_flames_layer.flames.append({"pos": pos, "phase": phase, "hearth": is_hearth})


func _add_steam(pos: Vector2, phase: float, width: float = 4.0) -> void:
	if _flames_layer != null:
		_flames_layer.steams.append({"pos": pos, "phase": phase, "width": width})


func _add_dust_motes(area: Rect2, count: int, seed_val: int) -> void:
	if _flames_layer == null:
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_val
	for i: int in count:
		var mp: Vector2 = Vector2(
			rng.randf_range(area.position.x, area.end.x),
			rng.randf_range(area.position.y, area.end.y)
		)
		_flames_layer.motes.append({
			"pos": mp,
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(0.35, 0.68),
		})


func _add_warm_light(
	pos: Vector2,
	col: Color,
	tex_scale: float,
	energy: float,
	glow_scale: Vector2,
	glow_a: float,
	phase: float,
	cast_shadow: bool = true,
	cool_shadow: bool = false,
) -> void:
	var lt: PointLight2D = PointLight2D.new()
	lt.name = "InteriorLight_%d" % _lights.size()
	lt.position = pos
	lt.color = col
	lt.texture = NightLightFx.radial_light_texture()
	lt.texture_scale = tex_scale
	lt.energy = energy
	if cast_shadow:
		lt.shadow_enabled = true
		lt.shadow_filter = PointLight2D.SHADOW_FILTER_PCF5
		lt.shadow_filter_smooth = 1.8
		lt.shadow_color = SHADOW_COLOR_COOL if cool_shadow else SHADOW_COLOR_WARM
		_shadow_light_positions.append(pos)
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


func _add_window_light_and_shaft(
	light_pos: Vector2,
	shaft_sz: Vector2,
	slant: float,
	base_alpha: float,
	tex_scale: float,
	base_energy: float,
) -> void:
	var lt: PointLight2D = PointLight2D.new()
	lt.name = "WindowLight_%d" % _window_lights.size()
	lt.position = light_pos
	lt.color = Color(1.0, 0.94, 0.78, 1.0)
	lt.texture = NightLightFx.radial_light_texture()
	lt.texture_scale = tex_scale
	lt.energy = base_energy
	lt.shadow_enabled = true
	lt.shadow_filter = PointLight2D.SHADOW_FILTER_PCF5
	lt.shadow_filter_smooth = 2.0
	lt.shadow_color = SHADOW_COLOR_WARM
	add_child(lt)
	_shadow_light_positions.append(light_pos)
	_window_lights.append({"light": lt, "base_e": base_energy})

	var cr: ColorRect = ColorRect.new()
	cr.name = "WindowShaft_%d" % _shafts.size()
	cr.position = Vector2(light_pos.x - shaft_sz.x * 0.5, maxf(12.0, light_pos.y - 26.0))
	cr.size = shaft_sz
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = WINDOW_SHAFT_SHADER
	mat.set_shader_parameter(&"slant", slant)
	cr.material = mat
	add_child(cr)
	_shafts.append({"mat": mat, "base_alpha": base_alpha})


func _add_occluders_safe(rects: Array[Rect2]) -> void:
	## Memasang LightOccluder2D nyata pada objek/furnitur/sekat dinding.
	## Otomatis melewati kotak yang melingkupi pusat PointLight2D agar sumber cahaya tidak terperangkap.
	var idx: int = 0
	for r: Rect2 in rects:
		var padded: Rect2 = r.grow(2.0)
		var traps_light: bool = false
		for lp: Vector2 in _shadow_light_positions:
			if padded.has_point(lp):
				traps_light = true
				break
		if traps_light:
			continue
		var occ: LightOccluder2D = LightOccluder2D.new()
		occ.name = "InteriorOccluder_%d" % idx
		var poly: OccluderPolygon2D = OccluderPolygon2D.new()
		poly.closed = true
		poly.cull_mode = OccluderPolygon2D.CULL_DISABLED
		poly.polygon = PackedVector2Array([
			r.position,
			Vector2(r.position.x + r.size.x, r.position.y),
			r.position + r.size,
			Vector2(r.position.x, r.position.y + r.size.y),
		])
		occ.occluder = poly
		add_child(occ)
		idx += 1


func _update_time_lights() -> void:
	if GameStateStore.ref == null:
		return
	var h: float = GameStateStore.ref.world_hour
	var rgb: Color = Color(1.0, 0.94, 0.74, 1.0)
	var mult: float = 1.0
	var win_e_mult: float = 1.0
	if h >= 16.0 and h < 18.8:
		var k: float = (h - 16.0) / 2.8
		rgb = Color(1.0, 0.94, 0.74).lerp(Color(1.0, 0.72, 0.40), k)
		mult = lerpf(1.0, 1.08, k)
		win_e_mult = lerpf(1.0, 0.85, k)
	elif h >= 18.8 or h < 5.5:
		rgb = Color(0.58, 0.74, 1.0)
		mult = 0.45
		win_e_mult = 0.32
	elif h >= 5.5 and h < 7.0:
		var k2: float = (h - 5.5) / 1.5
		rgb = Color(0.76, 0.78, 0.96).lerp(Color(1.0, 0.94, 0.74), k2)
		mult = lerpf(0.62, 1.0, k2)
		win_e_mult = lerpf(0.48, 1.0, k2)

	for s: Dictionary in _shafts:
		var mat: ShaderMaterial = s["mat"] as ShaderMaterial
		var ba: float = float(s["base_alpha"])
		if mat != null:
			mat.set_shader_parameter(&"shaft_color", Color(rgb.r, rgb.g, rgb.b, clampf(ba * mult, 0.06, 0.34)))

	for wl: Dictionary in _window_lights:
		var lt: PointLight2D = wl["light"] as PointLight2D
		var be: float = float(wl["base_e"])
		if is_instance_valid(lt):
			lt.color = rgb
			lt.energy = be * win_e_mult
			lt.shadow_color = SHADOW_COLOR_COOL if (h >= 18.8 or h < 5.5) else SHADOW_COLOR_WARM

	if _shadow_mat != null:
		var is_night: bool = (h >= 18.8 or h < 5.5)
		var sh_col: Color = Color(0.05, 0.04, 0.07, 0.62) if is_night else Color(0.08, 0.04, 0.03, 0.54)
		var sh_off: Vector2 = Vector2(2.2, 3.8)
		if h >= 6.0 and h < 12.0:
			var t_m: float = (h - 6.0) / 6.0
			sh_off = Vector2(lerpf(3.2, 1.6, t_m), lerpf(4.2, 3.6, t_m))
		elif h >= 12.0 and h < 18.8:
			var t_a: float = (h - 12.0) / 6.8
			sh_off = Vector2(lerpf(1.6, -2.4, t_a), lerpf(3.6, 4.2, t_a))
		_shadow_mat.set_shader_parameter(&"shadow_color", sh_col)
		_shadow_mat.set_shader_parameter(&"shadow_offset", sh_off)

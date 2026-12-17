class_name HorseCart
extends Node2D
## Kuda (QuadRig) yang menarik gerobak. Gambar gerobak = tools/rig/cut_cart.py → godot/assets/rig/<cart>/
## (cart.png 5 arah, wheel.png roda samping berputar, cart.json). Gerobak benda kaku: hanya digeser per arah
## (CART_OFFSET, relatif titik tanah kuda) supaya ujung tiang (sudah diperpanjang oleh cut_cart.py) tepat di tali
## pelana kuda, lalu diurutkan di belakang kuda (S/SW/W) atau di depannya (N/NW). Perpanjangan tiang DEKAT
## (cart_front.png) selalu digambar di depan kuda; tiang jauh tambahan (cart_back.png) selalu di belakangnya. Saat berjalan roda samping berputar & bak gerobak memantul 1 px.
## Pakai: face(Vector2), play_pose("idle" | "walk" | "eat").

@export var cart: String = "cart_open"
@export var horse_skin: String = "horse"
## Kusir: "" = tanpa kusir, "mc" = base model tokoh utama, selain itu nama skin rig NPC (mis. "girl_red").
## Kusir = player_rig biasa (bukan pemain) dengan pose "sit"; jadi semua karakter rig — termasuk MC — bisa duduk.
@export var driver: String = ""
## Jenis muatan bak khusus `cart_open`: &"" (kosong), &"grain", &"wood", &"crates", &"fish_salt".
@export var cargo_type: StringName = &""
@export var initial_dir: Vector2 = Vector2.DOWN
@export var initial_pose: String = "idle"
@export var route_points: Array[Vector2] = []
@export var move_speed: float = 26.0
@export var pause_at_ends: float = 2.5

const CARGO_TEXTURES: Dictionary = {
	&"grain": preload("res://assets/rig/cart_open/cargo/cargo_grain.png"),
	&"wood": preload("res://assets/rig/cart_open/cargo/cargo_wood.png"),
	&"crates": preload("res://assets/rig/cart_open/cargo/cargo_crates.png"),
	&"fish_salt": preload("res://assets/rig/cart_open/cargo/cargo_fish_salt.png"),
}

static var _cart_info_cache: Dictionary = {}

## Arah samping/serong: gerobak digeser supaya ujung tiang DEKAT (cart.json "shaft_end", sudah diperpanjang oleh
## cut_cart.py) tepat di tali pelana kuda HITCH (relatif titik tanah kuda); tampak samping tanah gerobak = tanah kuda.
## Depan/belakang (tiang tertutup): letak gerobak langsung (CART_OFFSET).
const HITCH: Dictionary = {"south_west": Vector2(0, -18), "west": Vector2(1, 0), "north_west": Vector2(-8, -28)}
const CART_OFFSET: Dictionary = {
	"cart_open": {"south": Vector2(0, -15), "north": Vector2(0, 48)},
	"cart_covered": {"south": Vector2(0, -15), "north": Vector2(0, 86)},
}
## Titik PINGGUL kusir (bangku) relatif titik tanah-tengah gerobak, arah hadap barat/serong/depan/belakang.
## Kusir digambar di depan gerobak (S/SW/W: duduk di tepi depan, kaki menggantung di depan papan) atau di
## belakangnya (N/NW: papan depan & atap menutupi badan bawahnya), selalu di balik kuda pada S/SW/W.
const SEAT: Dictionary = {
	"cart_open": {"south": Vector2(0, -22), "south_west": Vector2(-18, -35), "west": Vector2(-5, -42),
		"north_west": Vector2(-8, -50), "north": Vector2(0, -58)},
	"cart_covered": {"south": Vector2(0, -55), "south_west": Vector2(-21, -40), "west": Vector2(-35, -33),
		"north_west": Vector2(-27, -62), "north": Vector2(0, -59)},
}
const LANTERN_OFFSET: Dictionary = {
	"cart_open": {"south": Vector2(14, -28), "south_west": Vector2(-8, -41), "west": Vector2(7, -46),
		"north_west": Vector2(4, -54), "north": Vector2(14, -60)},
	"cart_covered": {"south": Vector2(16, -56), "south_west": Vector2(-10, -46), "west": Vector2(-22, -42),
		"north_west": Vector2(-15, -66), "north": Vector2(16, -62)},
}
const OCTANT_DIRS: Array[String] = ["west", "south_west", "south", "south_west", "west", "north_west", "north", "north_west"]
const HIP_Y: float = -6.0   # pinggul pose duduk relatif titik tanah rig
const DIR_COL: Dictionary = {"south": 0, "south_west": 1, "west": 2, "north_west": 3, "north": 4}
const WHEEL_FPS: float = 12.0
const TIME_ROLLOVER_SECONDS: float = 3600.0
const LANTERN_NIGHT_START: float = 18.0
const LANTERN_NIGHT_END: float = 5.5
const LANTERN_HALO_COLOR: Color = Color(1.0, 0.76, 0.34, 0.44)
const LANTERN_HALO_SCALE: Vector2 = Vector2(0.36, 0.28)
const YIELD_CHECK_INTERVAL: float = 0.08
const YIELD_FWD_MIN: float = -8.0
const YIELD_FWD_MAX: float = 52.0
const YIELD_LATERAL_MAX: float = 24.0
const YIELD_SCAN_RADIUS_SQ: float = 64.0 * 64.0

var horse: QuadRig = null
var driver_rig: Node2D = null
var _reins: Reins = null
const REIN_COLOR: Color = Color8(58, 36, 24)
const PLAYER_RIG_SCENE_PATH: String = "res://systems/player/player_rig.tscn"


## Sumbu piksel kecil lentera tiang gerobak (tetap menyala tajam di malam hari termasuk Mode Hemat).
class CartLanternWick extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(-1.0, -3.0, 2.0, 5.0), Color(0.24, 0.16, 0.10, 0.90))
		draw_rect(Rect2(-2.0, -2.0, 4.0, 4.0), Color(1.0, 0.72, 0.28, 0.56))
		draw_rect(Rect2(-1.0, -1.0, 2.0, 2.0), Color(1.0, 0.96, 0.76, 0.98))


## Tali kekang: dua garis 1 px melengkung (melendut) dari kepalan kusir ke mulut kuda, digambar per piksel.
class Reins:
	extends Node2D
	var lines: Array = []   # [[a: Vector2, b: Vector2], ...]
	var color: Color = Color.BLACK

	func _draw() -> void:
		for ln: Array in lines:
			var a: Vector2 = ln[0] as Vector2
			var b: Vector2 = ln[1] as Vector2
			var sag: float = 2.0 + a.distance_to(b) * 0.05
			var n: int = int(a.distance_to(b) * 2.0) + 2
			var last: Vector2i = Vector2i(999999, 0)
			for i: int in n + 1:
				var t: float = float(i) / float(n)
				var p: Vector2 = a.lerp(b, t) + Vector2(0.0, sag * 4.0 * t * (1.0 - t))
				var q: Vector2i = Vector2i(roundi(p.x), roundi(p.y))
				if q != last:
					draw_rect(Rect2(Vector2(q), Vector2.ONE), color)
					last = q


var _cart_unit: Node2D = null
var _horse_unit: Node2D = null
var _cart_root: Node2D = null
var _cart_spr: Sprite2D = null
var _cargo_spr: Sprite2D = null
var _lantern_root: Node2D = null
var _lantern_wick: CartLanternWick = null
var _lantern_glow: Sprite2D = null
var _lantern_base_pos: Vector2 = Vector2(7.0, -46.0)
var _high_quality: bool = true
var _current_hour: float = 10.0
var _ready_done: bool = false
var _front_root: Node2D = null
var _back_root: Node2D = null
var _back_spr: Sprite2D = null
var _front_spr: Sprite2D = null
var _wheels: Array[Sprite2D] = []
var _wheel_frames: int = 1
var _wheel_y: Array[float] = []
var _info: Dictionary = {}
var _dir: String = "south"
var _cart_pos: Vector2 = Vector2.ZERO
var _cart_flip: bool = false
var _facing_vec: Vector2 = Vector2.DOWN
var _walking: bool = false
var _t: float = 0.0
var _route_idx: int = 0
var _route_step: int = 1
var _route_wait: float = 0.0
var _last_face_dir: Vector2 = Vector2.ZERO
var _yield_check_timer: float = 0.0
var _yielding_ahead: bool = false
var _driver_disp: Sprite2D = null
var _driver_vp: SubViewport = null
var _driver_forearms: Array[RigLimb] = []
var _reins_settle_frames: int = 2
var _last_rein_endpoints: PackedVector2Array = PackedVector2Array()


func _enter_tree() -> void:
	if _ready_done:
		_connect_env_signals()
		_refresh_lantern_state()


func _ready() -> void:
	z_index = 0
	z_as_relative = true
	y_sort_enabled = true
	add_to_group(&"horse_carts")
	_facing_vec = initial_dir.normalized() if initial_dir != Vector2.ZERO else Vector2.DOWN
	var base_path: String = "res://assets/rig/%s/" % cart
	if _cart_info_cache.has(cart):
		_info = _cart_info_cache[cart] as Dictionary
	else:
		var f: FileAccess = FileAccess.open(base_path + "cart.json", FileAccess.READ)
		if f == null:
			push_warning("gerobak '%s' tidak ada" % cart)
			return
		var parsed: Variant = JSON.parse_string(f.get_as_text())
		if not (parsed is Dictionary):
			push_warning("cart.json gerobak '%s' tidak valid" % cart)
			return
		_cart_info_cache[cart] = parsed as Dictionary
		_info = _cart_info_cache[cart] as Dictionary
	_cart_unit = Node2D.new()
	_cart_unit.name = "CartUnit"
	_cart_unit.z_index = 0
	_cart_unit.z_as_relative = true
	_cart_unit.y_sort_enabled = false
	add_child(_cart_unit)
	_horse_unit = Node2D.new()
	_horse_unit.name = "HorseUnit"
	_horse_unit.z_index = 0
	_horse_unit.z_as_relative = true
	_horse_unit.y_sort_enabled = false
	add_child(_horse_unit)
	var cell: Array = _info["cell"] as Array
	var anchor_y: float = float(_info["anchor_y"])
	_cart_root = Node2D.new()
	_cart_root.name = "Cart"
	_cart_unit.add_child(_cart_root)
	_cart_spr = Sprite2D.new()
	_cart_spr.name = "Body"
	_cart_spr.texture = ResourceLoader.load(base_path + "cart.png") as Texture2D
	_cart_spr.region_enabled = true
	_cart_spr.centered = false
	_cart_spr.offset = Vector2(-float(cell[0]) / 2.0, -anchor_y)
	_cart_root.add_child(_cart_spr)
	_cargo_spr = Sprite2D.new()
	_cargo_spr.name = "CargoOverlay"
	_cargo_spr.region_enabled = true
	_cargo_spr.centered = false
	_cargo_spr.offset = _cart_spr.offset
	_cargo_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cargo_spr.visible = false
	_cart_root.add_child(_cargo_spr)

	_lantern_root = Node2D.new()
	_lantern_root.name = "CartLantern"
	_lantern_root.z_index = 1
	_cart_root.add_child(_lantern_root)
	_lantern_wick = CartLanternWick.new()
	_lantern_wick.name = "LanternWick"
	_lantern_wick.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_lantern_wick.material = NightLightFx.unshaded_material()
	_lantern_wick.visible = false
	_lantern_root.add_child(_lantern_wick)
	_lantern_glow = Sprite2D.new()
	_lantern_glow.name = "LanternGlow"
	_lantern_glow.texture = NightLightFx.radial_light_texture()
	_lantern_glow.material = NightLightFx.additive_light_material()
	_lantern_glow.centered = true
	_lantern_glow.scale = LANTERN_HALO_SCALE
	_lantern_glow.modulate = LANTERN_HALO_COLOR
	_lantern_glow.visible = false
	_lantern_root.add_child(_lantern_glow)

	var wdata: Array = ((_info["dirs"] as Dictionary)["west"] as Dictionary).get("wheels", []) as Array
	var wtex: Texture2D = null
	if not wdata.is_empty():
		wtex = ResourceLoader.load(base_path + "wheel.png") as Texture2D
	for wi: int in wdata.size():
		var wd: Dictionary = wdata[wi] as Dictionary
		var sz: float = float(wd["size"])
		_wheel_frames = int(wd["frames"])
		var w: Sprite2D = Sprite2D.new()
		w.name = "Wheel%d" % wi
		w.texture = wtex
		w.region_enabled = true
		w.region_rect = Rect2(0.0, float(wi) * sz, sz, sz)
		var p: Array = wd["pos"] as Array
		w.position = Vector2(float(p[0]), float(p[1]))
		_wheel_y.append(float(p[1]))
		w.show_behind_parent = true   # bak gerobak menutupi separuh atas roda
		_cart_spr.add_child(w)
		_wheels.append(w)
	_front_root = Node2D.new()
	_front_root.name = "CartFront"
	_front_spr = Sprite2D.new()
	_front_spr.texture = ResourceLoader.load(base_path + "cart_front.png") as Texture2D
	_front_spr.region_enabled = true
	_front_spr.centered = false
	_front_spr.offset = _cart_spr.offset
	_front_root.add_child(_front_spr)
	_back_root = Node2D.new()
	_back_root.name = "CartBack"   # tiang jauh (selalu di balik kuda)
	_back_spr = Sprite2D.new()
	_back_spr.texture = ResourceLoader.load(base_path + "cart_back.png") as Texture2D
	_back_spr.region_enabled = true
	_back_spr.centered = false
	_back_spr.offset = _cart_spr.offset
	_back_root.add_child(_back_spr)
	_cart_unit.add_child(_back_root)
	horse = QuadRig.new()
	horse.name = "Horse"
	horse.skin = horse_skin
	horse.z_index = 0
	horse.z_as_relative = true
	_horse_unit.add_child(horse)
	if driver != "":
		driver_rig = (ResourceLoader.load(PLAYER_RIG_SCENE_PATH) as PackedScene).instantiate() as Node2D
		driver_rig.name = "Driver"
		driver_rig.z_index = 0
		driver_rig.z_as_relative = true
		driver_rig.y_sort_enabled = false
		driver_rig.set("skin", "" if driver == "mc" else driver)
		driver_rig.set("controlled", false)
		(driver_rig as CollisionObject2D).collision_layer = 0
		(driver_rig as CollisionObject2D).collision_mask = 0
		for cam: Node in driver_rig.find_children("*", "Camera2D", true, false):
			(cam as Camera2D).enabled = false   # kamera pemain di adegan rig jangan merebut kamera game
		_cart_unit.add_child(driver_rig)
		driver_rig.set_physics_process(false)
		_cache_driver_nodes()
		_reins = Reins.new()
		_reins.name = "Reins"
		_reins.color = REIN_COLOR
		_reins.z_index = 0
		_reins.z_as_relative = true
		_cart_unit.add_child(_reins)
	_horse_unit.add_child(_front_root)
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_current_hour = GameStateStore.ref.world_hour if (GameStateStore.ref != null and is_finite(GameStateStore.ref.world_hour)) else 10.0
	_connect_env_signals()
	face(initial_dir)
	set_cargo_type(cargo_type)
	_refresh_lantern_state()
	if initial_pose != "idle":
		play_pose(initial_pose)
	_ready_done = true


func _exit_tree() -> void:
	_disconnect_env_signals()


func _connect_env_signals() -> void:
	if EventsBus.ref == null:
		return
	if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_of_day_changed):
		EventsBus.ref.time_of_day_changed.connect(_on_time_of_day_changed)
	if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
		EventsBus.ref.visual_quality_changed.connect(_on_visual_quality_changed)
	if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
		EventsBus.ref.weather_changed.connect(_on_weather_changed)


func _disconnect_env_signals() -> void:
	if EventsBus.ref == null:
		return
	if EventsBus.ref.time_of_day_changed.is_connected(_on_time_of_day_changed):
		EventsBus.ref.time_of_day_changed.disconnect(_on_time_of_day_changed)
	if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
		EventsBus.ref.visual_quality_changed.disconnect(_on_visual_quality_changed)
	if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
		EventsBus.ref.weather_changed.disconnect(_on_weather_changed)


func _on_time_of_day_changed(hour: float) -> void:
	if is_finite(hour):
		_current_hour = hour
	_refresh_lantern_state()


func _on_visual_quality_changed(high: bool) -> void:
	_high_quality = high
	_refresh_lantern_state()


func _on_weather_changed(_mode: StringName) -> void:
	_refresh_lantern_state()


static func _is_dark_rain_active() -> bool:
	if WeatherOverlay.ref == null or not is_instance_valid(WeatherOverlay.ref):
		return false
	return WeatherOverlay.ref.weather_mode == &"rain" or WeatherOverlay.ref.rain_intensity > 0.35


func _should_light_lantern() -> bool:
	var h: float = fposmod(_current_hour, 24.0)
	if h >= LANTERN_NIGHT_START or h < LANTERN_NIGHT_END:
		return true
	return _is_dark_rain_active()


func _sync_lantern_anchor(bob: float = 0.0) -> void:
	var dir_map: Dictionary = LANTERN_OFFSET.get(cart, LANTERN_OFFSET["cart_open"]) as Dictionary
	_lantern_base_pos = dir_map.get(_dir, Vector2(7.0, -46.0)) as Vector2
	if _lantern_root != null:
		_lantern_root.position = Vector2(_lantern_base_pos.x, _lantern_base_pos.y - bob)


func _refresh_lantern_state() -> void:
	var lit: bool = _should_light_lantern()
	if _lantern_wick != null:
		_lantern_wick.visible = lit
	if _lantern_glow != null:
		_lantern_glow.visible = lit and _high_quality


func is_lantern_lit() -> bool:
	return _lantern_wick != null and _lantern_wick.visible


func is_lantern_halo_visible() -> bool:
	return _lantern_glow != null and _lantern_glow.visible


func _set_unit_children(unit: Node2D, ordered: Array[Node]) -> void:
	var at: int = 0
	for n: Node in ordered:
		if n == null:
			continue
		var p: Node = n.get_parent()
		if p != unit:
			if p != null:
				p.remove_child(n)
			unit.add_child(n)
		unit.move_child(n, at)
		at += 1


func get_facing_vector() -> Vector2:
	return _facing_vec


func get_cart_ground_global() -> Vector2:
	return global_position + _cart_pos


func get_cart_body_center_global() -> Vector2:
	var sx: float = -1.0 if _cart_flip else 1.0
	var body_off: Vector2 = Vector2.ZERO
	match _dir:
		"south":
			body_off = Vector2(0.0, -18.0)
		"south_west":
			body_off = Vector2(6.0 * sx, -14.0)
		"west":
			body_off = Vector2(10.0 * sx, 0.0)
		"north_west":
			body_off = Vector2(-6.0 * sx, -14.0)
		"north":
			body_off = Vector2(0.0, -18.0)
	return global_position + _cart_pos + body_off


func closest_hull_point_global(world_pt: Vector2) -> Vector2:
	var fwd: Vector2 = _facing_vec if _facing_vec.length_squared() > 0.001 else Vector2.DOWN
	var tail_pt: Vector2 = get_cart_body_center_global() - fwd * 28.0
	var head_pt: Vector2 = global_position + fwd * 20.0
	var seg: Vector2 = head_pt - tail_pt
	var seg_len_sq: float = seg.length_squared()
	if seg_len_sq <= 0.001:
		return global_position
	var t_proj: float = clampf((world_pt - tail_pt).dot(seg) / seg_len_sq, 0.0, 1.0)
	return tail_pt + seg * t_proj


func is_yielding() -> bool:
	return _yielding_ahead


func is_active_traffic() -> bool:
	return _walking or _yielding_ahead


func refresh_yield_state() -> bool:
	_yielding_ahead = _check_pedestrian_in_front_corridor()
	return _yielding_ahead


func _check_pedestrian_in_front_corridor() -> bool:
	if not is_inside_tree() or not visible:
		return false
	var tree: SceneTree = get_tree()
	if tree == null:
		return false
	var fwd: Vector2 = _facing_vec if _facing_vec.length_squared() > 0.001 else Vector2.DOWN
	var right: Vector2 = Vector2(-fwd.y, fwd.x)
	var origin: Vector2 = global_position
	for p_node: Node in tree.get_nodes_in_group(&"player"):
		var p2d: Node2D = p_node as Node2D
		if p2d == null or p2d == driver_rig or not p2d.visible or not p2d.is_inside_tree():
			continue
		var rel_p: Vector2 = p2d.global_position - origin
		if rel_p.length_squared() > YIELD_SCAN_RADIUS_SQ:
			continue
		var fwd_p: float = rel_p.dot(fwd)
		if fwd_p >= YIELD_FWD_MIN and fwd_p <= YIELD_FWD_MAX and absf(rel_p.dot(right)) <= YIELD_LATERAL_MAX:
			return true
	for n_node: Node in tree.get_nodes_in_group(&"npcs"):
		var npc2d: Node2D = n_node as Node2D
		if npc2d == null or npc2d == driver_rig or not npc2d.visible or not npc2d.is_inside_tree():
			continue
		var rel_n: Vector2 = npc2d.global_position - origin
		if rel_n.length_squared() > YIELD_SCAN_RADIUS_SQ:
			continue
		var fwd_n: float = rel_n.dot(fwd)
		if fwd_n >= YIELD_FWD_MIN and fwd_n <= YIELD_FWD_MAX and absf(rel_n.dot(right)) <= YIELD_LATERAL_MAX:
			return true
	return false


func _cache_driver_nodes() -> void:
	_driver_disp = null
	_driver_vp = null
	_driver_forearms.clear()
	if driver_rig == null:
		return
	_driver_disp = driver_rig.get_node_or_null(^"DisplaySprite") as Sprite2D
	_driver_vp = driver_rig.get_node_or_null(^"PixelViewport") as SubViewport
	var fa_front: RigLimb = driver_rig.get_node_or_null(^"PixelViewport/Rig/Torso/ArmFront/Forearm") as RigLimb
	var fa_back: RigLimb = driver_rig.get_node_or_null(^"PixelViewport/Rig/Torso/ArmBack/Forearm") as RigLimb
	if fa_front != null and fa_back != null:
		_driver_forearms = [fa_front, fa_back]


func set_cargo_type(cargo: StringName) -> void:
	cargo_type = cargo
	if _cargo_spr == null:
		return
	if cargo_type == &"":
		_cargo_spr.texture = null
		_cargo_spr.visible = false
		return
	if cart == "cart_open" and CARGO_TEXTURES.has(cargo_type):
		_cargo_spr.texture = CARGO_TEXTURES[cargo_type] as Texture2D
		if _cart_spr != null:
			_cargo_spr.region_rect = _cart_spr.region_rect
		_cargo_spr.visible = true
	else:
		_cargo_spr.texture = null
		_cargo_spr.visible = false


func face(dir: Vector2) -> void:
	if dir == Vector2.ZERO or horse == null:
		return
	_facing_vec = dir.normalized()
	horse.face(dir)
	var oct: int = posmod(roundi(rad_to_deg(dir.angle()) / 45.0), 8)
	_dir = OCTANT_DIRS[oct]
	var flip: bool = oct in [0, 1, 7]
	_cart_flip = flip
	var col: int = DIR_COL[_dir] as int
	var cell: Array = _info["cell"] as Array
	_cart_spr.region_rect = Rect2(float(col) * float(cell[0]), 0.0, float(cell[0]), float(cell[1]))
	if _cargo_spr != null:
		_cargo_spr.region_rect = _cart_spr.region_rect
	var off: Vector2 = Vector2.ZERO
	var dinfo: Dictionary = (_info["dirs"] as Dictionary)[_dir] as Dictionary
	if HITCH.has(_dir) and dinfo.has("shaft_end"):
		var se: Array = dinfo["shaft_end"] as Array
		off = (HITCH[_dir] as Vector2) - Vector2(float(se[0]), float(se[1]))
		if _dir == "west":
			off.y = 0.0
	else:
		off = (CART_OFFSET[cart] as Dictionary)[_dir] as Vector2
	_cart_pos = Vector2(-off.x if flip else off.x, off.y)
	_horse_unit.position = Vector2.ZERO
	_cart_unit.position = _cart_pos
	_cart_root.position = Vector2.ZERO
	_cart_root.scale.x = -1.0 if flip else 1.0
	_sync_lantern_anchor(0.0)
	# Pisahkan unit kuda (titik tanah kuda = 0) & unit gerobak (titik tanah roda = _cart_pos)
	# agar YSort dunia menyortir entitas di utara/selatan roda kanvas gerobak secara akurat.
	var behind_cart: bool = _dir in ["north", "north_west"]
	if behind_cart:
		move_child(_horse_unit, 0)
		move_child(_cart_unit, 1)
		_set_unit_children(_horse_unit, [_back_root, horse])
		_set_unit_children(_cart_unit, [driver_rig, _reins, _cart_root, _front_root])
	elif _dir == "south":   # tali di balik kuda (kuda menghadap kamera)
		move_child(_cart_unit, 0)
		move_child(_horse_unit, 1)
		_set_unit_children(_cart_unit, [_back_root, _cart_root, driver_rig, _reins])
		_set_unit_children(_horse_unit, [horse, _front_root])
	else:
		move_child(_cart_unit, 0)
		move_child(_horse_unit, 1)
		_set_unit_children(_cart_unit, [_back_root, _cart_root, driver_rig])
		_set_unit_children(_horse_unit, [horse, _reins, _front_root])
	_back_root.position = _cart_pos if (_back_root.get_parent() == _horse_unit) else Vector2.ZERO
	_back_root.scale = _cart_root.scale
	_back_spr.region_rect = _cart_spr.region_rect
	_front_root.position = _cart_pos if (_front_root.get_parent() == _horse_unit) else Vector2.ZERO
	_front_root.scale = _cart_root.scale
	_front_spr.region_rect = _cart_spr.region_rect
	if _reins != null:
		_reins.position = Vector2.ZERO if (_reins.get_parent() == _horse_unit) else -_cart_pos
	for w: Sprite2D in _wheels:
		w.visible = _dir == "west"
	if driver_rig != null:
		_reins_settle_frames = 2
		driver_rig.call("face", dir)
		driver_rig.call("play_pose", "sit")
		_place_driver(0.0)


func _place_driver(bob: float) -> void:
	if driver_rig == null:
		return
	var seat: Vector2 = (SEAT[cart] as Dictionary)[_dir] as Vector2
	driver_rig.position = Vector2(seat.x * _cart_root.scale.x, seat.y - HIP_Y - bob)
	if _walking:
		_update_reins()
	elif _reins_settle_frames > 0:
		_reins_settle_frames -= 1
		_update_reins()


func _ensure_driver_hand_cache() -> bool:
	if driver_rig == null or _cart_unit == null:
		return false
	if _driver_disp == null or _driver_vp == null or _driver_forearms.size() < 2:
		_cache_driver_nodes()
	return _driver_disp != null and _driver_vp != null and _driver_forearms.size() >= 2


func _compute_hand_point(idx: int, col: int, base_off: Vector2) -> Vector2:
	var fa: RigLimb = _driver_forearms[idx]
	var grip: Vector2 = (RigLimbData.GRIP[idx] as Array)[col] as Vector2
	return base_off + (fa.global_transform * grip.rotated(fa.quant_angle))


## Kepalan kusir (titik genggam di lengan bawah) relatif HorseCart: [0] tangan depan, [1] tangan belakang.
func _hand_points() -> Array[Vector2]:
	var out: Array[Vector2] = []
	if not _ensure_driver_hand_cache():
		return out
	var col: int = DIR_COL[_dir] as int
	var vp_half: Vector2 = Vector2(_driver_vp.size) * 0.5
	var base_off: Vector2 = _cart_unit.position + driver_rig.position + _driver_disp.position + _driver_disp.offset - vp_half
	out.append(_compute_hand_point(0, col, base_off))
	out.append(_compute_hand_point(1, col, base_off))
	return out


func _update_reins() -> void:
	if _reins == null or horse == null:
		return
	if not _ensure_driver_hand_cache():
		if not _reins.lines.is_empty():
			_reins.lines.clear()
			_last_rein_endpoints.clear()
			_reins.queue_redraw()
		return
	var bits: Array[Vector2] = horse.bit_points()
	var bit_cnt: int = bits.size()
	if bit_cnt <= 0:
		if not _reins.lines.is_empty():
			_reins.lines.clear()
			_last_rein_endpoints.clear()
			_reins.queue_redraw()
		return
	var col: int = DIR_COL[_dir] as int
	var vp_half: Vector2 = Vector2(_driver_vp.size) * 0.5
	var base_off: Vector2 = _cart_unit.position + driver_rig.position + _driver_disp.position + _driver_disp.offset - vp_half
	var p0: Vector2 = _compute_hand_point(0, col, base_off)
	var p1: Vector2 = _compute_hand_point(1, col, base_off)
	var b0: Vector2 = bits[0]
	var b1: Vector2 = bits[1] if bit_cnt >= 2 else b0
	var pair_cnt: int = 2 if bit_cnt >= 2 else 1
	if pair_cnt == 2 and (_dir == "south" or _dir == "north"):   # tampak depan/belakang: tangan kiri layar → sisi kiri layar mulut (tidak menyilang)
		if p1.x < p0.x:
			var tmp_p: Vector2 = p0
			p0 = p1
			p1 = tmp_p
		if b1.x < b0.x:
			var tmp_b: Vector2 = b0
			b0 = b1
			b1 = tmp_b
	var horse_pos: Vector2 = horse.position
	var end_b0: Vector2 = horse_pos + b0
	var end_b1: Vector2 = horse_pos + b1
	var need_redraw: bool = (_last_rein_endpoints.size() != pair_cnt * 2)
	if not need_redraw:
		if _last_rein_endpoints[0].distance_squared_to(p0) >= 0.04 or _last_rein_endpoints[1].distance_squared_to(end_b0) >= 0.04:
			need_redraw = true
		elif pair_cnt == 2 and (_last_rein_endpoints[2].distance_squared_to(p1) >= 0.04 or _last_rein_endpoints[3].distance_squared_to(end_b1) >= 0.04):
			need_redraw = true
	if not need_redraw:
		return
	if _reins.lines.size() != pair_cnt:
		_reins.lines.resize(pair_cnt)
		for k: int in pair_cnt:
			_reins.lines[k] = [Vector2.ZERO, Vector2.ZERO]
	var line0: Array = _reins.lines[0] as Array
	line0[0] = p0
	line0[1] = end_b0
	if pair_cnt == 2:
		var line1: Array = _reins.lines[1] as Array
		line1[0] = p1
		line1[1] = end_b1
	_last_rein_endpoints.resize(pair_cnt * 2)
	_last_rein_endpoints[0] = p0
	_last_rein_endpoints[1] = end_b0
	if pair_cnt == 2:
		_last_rein_endpoints[2] = p1
		_last_rein_endpoints[3] = end_b1
	_reins.queue_redraw()


func play_pose(base: String, restart: bool = false) -> void:
	var prev_walking: bool = _walking
	_walking = base == "walk"
	if prev_walking != _walking:
		_reins_settle_frames = 2
	if driver_rig != null:
		driver_rig.call("play_pose", "sit")
	if horse != null:
		horse.play_pose(base, restart)


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if _cart_spr == null:
		return
	if route_points.is_empty():
		_yielding_ahead = false
	elif route_points.size() >= 2:
		_yield_check_timer -= delta
		if _yield_check_timer <= 0.0:
			_yield_check_timer = YIELD_CHECK_INTERVAL
			_yielding_ahead = _check_pedestrian_in_front_corridor()
		_process_route(delta)
	else:
		_yielding_ahead = false
	var wheel_mod: int = maxi(_wheel_frames, 1)
	if _walking:
		_t = fmod(_t + delta, TIME_ROLLOVER_SECONDS)
	var fr: int = int(_t * WHEEL_FPS) % wheel_mod
	for wi: int in _wheels.size():
		var w: Sprite2D = _wheels[wi]
		var sz: float = w.region_rect.size.x
		w.region_rect.position.x = float(fr) * sz
	# bak memantul 1 px dua kali per putaran langkah kuda (roda tetap di tanah)
	# (hanya tampak samping: di arah lain roda menyatu dengan gambar gerobak, jadi gerobak tidak boleh terangkat)
	var bob: float = 1.0 if _walking and _dir == "west" and int(_t * 8.0) % 2 == 1 else 0.0
	_cart_spr.position.y = -bob
	if _cargo_spr != null:
		_cargo_spr.position.y = -bob
	if _lantern_root != null:
		_lantern_root.position.y = _lantern_base_pos.y - bob
	_front_spr.position.y = -bob
	_back_spr.position.y = -bob
	_place_driver(bob)
	for wi: int in _wheels.size():
		_wheels[wi].position.y = _wheel_y[wi] + bob


func _process_route(delta: float) -> void:
	if _route_wait > 0.0:
		_route_wait -= delta
		if _route_wait <= 0.0 and not _yielding_ahead:
			play_pose("walk")
		return
	if _yielding_ahead:
		if _walking:
			play_pose("idle")
		return
	var target: Vector2 = route_points[_route_idx]
	var diff: Vector2 = target - position
	if diff.length() <= 3.0:
		position = target
		var next_idx: int = _route_idx + _route_step
		if next_idx >= route_points.size() or next_idx < 0:
			_route_step = -_route_step
			_route_idx += _route_step
			_route_wait = pause_at_ends
			play_pose("idle")
		else:
			_route_idx = next_idx
		return
	var dir: Vector2 = diff.normalized()
	if _last_face_dir.distance_to(dir) > 0.15:
		_last_face_dir = dir
		face(dir)
		_yielding_ahead = _check_pedestrian_in_front_corridor()
		if _yielding_ahead:
			if _walking:
				play_pose("idle")
			return
	if not _walking:
		play_pose("walk")
	position += dir * move_speed * delta

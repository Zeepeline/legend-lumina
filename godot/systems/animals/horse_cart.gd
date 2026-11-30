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
@export var initial_dir: Vector2 = Vector2.DOWN
@export var initial_pose: String = "idle"
@export var route_points: Array[Vector2] = []
@export var move_speed: float = 26.0
@export var pause_at_ends: float = 2.5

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
const HIP_Y: float = -6.0   # pinggul pose duduk relatif titik tanah rig
const DIR_COL: Dictionary = {"south": 0, "south_west": 1, "west": 2, "north_west": 3, "north": 4}
const WHEEL_FPS: float = 12.0

var horse: QuadRig = null
var driver_rig: Node2D = null
var _reins: Reins = null
const REIN_COLOR: Color = Color8(58, 36, 24)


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
var _cart_root: Node2D = null
var _cart_spr: Sprite2D = null
var _front_root: Node2D = null
var _back_root: Node2D = null
var _back_spr: Sprite2D = null
var _front_spr: Sprite2D = null
var _wheels: Array[Sprite2D] = []
var _wheel_frames: int = 1
var _wheel_y: Array[float] = []
var _info: Dictionary = {}
var _dir: String = "south"
var _walking: bool = false
var _t: float = 0.0
var _route_idx: int = 0
var _route_step: int = 1
var _route_wait: float = 0.0
var _last_face_dir: Vector2 = Vector2.ZERO


func _ready() -> void:
	var base_path: String = "res://assets/rig/%s/" % cart
	var f: FileAccess = FileAccess.open(base_path + "cart.json", FileAccess.READ)
	if f == null:
		push_warning("gerobak '%s' tidak ada" % cart)
		return
	_info = JSON.parse_string(f.get_as_text()) as Dictionary
	var cell: Array = _info["cell"] as Array
	var anchor_y: float = float(_info["anchor_y"])
	_cart_root = Node2D.new()
	_cart_root.name = "Cart"
	add_child(_cart_root)
	_cart_spr = Sprite2D.new()
	_cart_spr.name = "Body"
	_cart_spr.texture = ResourceLoader.load(base_path + "cart.png") as Texture2D
	_cart_spr.region_enabled = true
	_cart_spr.centered = false
	_cart_spr.offset = Vector2(-float(cell[0]) / 2.0, -anchor_y)
	_cart_root.add_child(_cart_spr)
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
	add_child(_back_root)
	horse = QuadRig.new()
	horse.name = "Horse"
	horse.skin = horse_skin
	add_child(horse)
	if driver != "":
		driver_rig = (ResourceLoader.load("res://systems/player/player_rig.tscn") as PackedScene).instantiate() as Node2D
		driver_rig.name = "Driver"
		driver_rig.set("skin", "" if driver == "mc" else driver)
		driver_rig.set("controlled", false)
		(driver_rig as CollisionObject2D).collision_layer = 0
		(driver_rig as CollisionObject2D).collision_mask = 0
		for cam: Node in driver_rig.find_children("*", "Camera2D", true, false):
			(cam as Camera2D).enabled = false   # kamera pemain di adegan rig jangan merebut kamera game
		add_child(driver_rig)
		driver_rig.set_physics_process(false)
		_reins = Reins.new()
		_reins.name = "Reins"
		_reins.color = REIN_COLOR
		add_child(_reins)
	add_child(_front_root)
	face(initial_dir)
	if initial_pose != "idle":
		play_pose(initial_pose)


func face(dir: Vector2) -> void:
	if dir == Vector2.ZERO or horse == null:
		return
	horse.face(dir)
	var oct: int = posmod(roundi(rad_to_deg(dir.angle()) / 45.0), 8)
	var names: Array[String] = ["west", "south_west", "south", "south_west", "west", "north_west", "north", "north_west"]
	_dir = names[oct]
	var flip: bool = oct in [0, 1, 7]
	var col: int = DIR_COL[_dir] as int
	var cell: Array = _info["cell"] as Array
	_cart_spr.region_rect = Rect2(float(col) * float(cell[0]), 0.0, float(cell[0]), float(cell[1]))
	var off: Vector2 = Vector2.ZERO
	var dinfo: Dictionary = (_info["dirs"] as Dictionary)[_dir] as Dictionary
	if HITCH.has(_dir) and dinfo.has("shaft_end"):
		var se: Array = dinfo["shaft_end"] as Array
		off = (HITCH[_dir] as Vector2) - Vector2(float(se[0]), float(se[1]))
		if _dir == "west":
			off.y = 0.0
	else:
		off = (CART_OFFSET[cart] as Dictionary)[_dir] as Vector2
	_cart_root.position = Vector2(-off.x if flip else off.x, off.y)
	_cart_root.scale.x = -1.0 if flip else 1.0
	# gerobak di belakang kuda bila kuda menghadap ke bawah/samping; di depannya bila kuda menghadap ke atas
	# urutan: tiang jauh → (gerobak, kusir, kuda) atau (kuda, kusir, gerobak) → perpanjangan tiang dekat
	var behind_cart: bool = _dir in ["north", "north_west"]
	var order: Array[Node] = [_back_root]
	if behind_cart:
		order.append_array([horse, driver_rig, _reins, _cart_root])
	elif _dir == "south":   # tali di balik kuda (kuda menghadap kamera)
		order.append_array([_cart_root, driver_rig, _reins, horse])
	else:
		order.append_array([_cart_root, driver_rig, horse, _reins])
	order.append(_front_root)
	var at: int = 0
	for n: Node in order:
		if n != null:
			move_child(n, at)
			at += 1
	_back_root.position = _cart_root.position
	_back_root.scale = _cart_root.scale
	_back_spr.region_rect = _cart_spr.region_rect
	_front_root.position = _cart_root.position
	_front_root.scale = _cart_root.scale
	_front_spr.region_rect = _cart_spr.region_rect
	for w: Sprite2D in _wheels:
		w.visible = _dir == "west"
	if driver_rig != null:
		driver_rig.call("face", dir)
		driver_rig.call("play_pose", "sit")
		_place_driver(0.0)


func _place_driver(bob: float) -> void:
	if driver_rig == null:
		return
	var seat: Vector2 = (SEAT[cart] as Dictionary)[_dir] as Vector2
	driver_rig.position = _cart_root.position + Vector2(seat.x * _cart_root.scale.x, seat.y - HIP_Y - bob)
	_update_reins()


## Kepalan kusir (titik genggam di lengan bawah) relatif HorseCart: [0] tangan depan, [1] tangan belakang.
func _hand_points() -> Array[Vector2]:
	var out: Array[Vector2] = []
	var disp: Sprite2D = driver_rig.get_node(^"DisplaySprite") as Sprite2D
	var vp: SubViewport = driver_rig.get_node(^"PixelViewport") as SubViewport
	var col: int = DIR_COL[_dir] as int
	for k: int in 2:
		var fa: RigLimb = driver_rig.get_node(NodePath("PixelViewport/Rig/Torso/%s/Forearm" % ["ArmFront", "ArmBack"][k])) as RigLimb
		var grip: Vector2 = (RigLimbData.GRIP[k] as Array)[col] as Vector2
		var p: Vector2 = fa.global_transform * grip.rotated(fa.quant_angle)
		out.append(driver_rig.position + disp.position + disp.offset + p - Vector2(vp.size) / 2.0)
	return out


func _update_reins() -> void:
	if _reins == null or horse == null:
		return
	var hands: Array[Vector2] = _hand_points()
	var bits: Array[Vector2] = horse.bit_points()
	_reins.lines.clear()
	if _dir in ["south", "north"]:   # tampak depan/belakang: tangan kiri layar → sisi kiri layar mulut (tidak menyilang)
		hands.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		bits.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	for k: int in mini(hands.size(), bits.size()):
		_reins.lines.append([hands[k], horse.position + bits[k]])
	_reins.queue_redraw()


func play_pose(base: String, restart: bool = false) -> void:
	_walking = base == "walk"
	if driver_rig != null:
		driver_rig.call("play_pose", "sit")
	if horse != null:
		horse.play_pose(base, restart)


func _process(delta: float) -> void:
	if _cart_spr == null:
		return
	if route_points.size() >= 2:
		_process_route(delta)
	if _walking:
		_t += delta
	var fr: int = int(_t * WHEEL_FPS) % maxi(_wheel_frames, 1)
	for wi: int in _wheels.size():
		var w: Sprite2D = _wheels[wi]
		var sz: float = w.region_rect.size.x
		w.region_rect.position.x = float(fr) * sz
	# bak memantul 1 px dua kali per putaran langkah kuda (roda tetap di tanah)
	# (hanya tampak samping: di arah lain roda menyatu dengan gambar gerobak, jadi gerobak tidak boleh terangkat)
	var bob: float = 1.0 if _walking and _dir == "west" and int(_t * 8.0) % 2 == 1 else 0.0
	_cart_spr.position.y = -bob
	_front_spr.position.y = -bob
	_back_spr.position.y = -bob
	_place_driver(bob)
	_update_reins()
	for wi: int in _wheels.size():
		_wheels[wi].position.y = _wheel_y[wi] + bob


func _process_route(delta: float) -> void:
	if _route_wait > 0.0:
		_route_wait -= delta
		if _route_wait <= 0.0:
			play_pose("walk")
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
	if not _walking:
		play_pose("walk")
	position += dir * move_speed * delta

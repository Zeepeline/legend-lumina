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

## letak titik tanah-tengah gerobak relatif titik tanah kuda (arah hadap barat / serong / depan / belakang)
const CART_OFFSET: Dictionary = {
	"cart_open": {"south": Vector2(0, -12), "south_west": Vector2(36, -22), "west": Vector2(55, 0),
		"north_west": Vector2(34, 30), "north": Vector2(0, 30)},
	"cart_covered": {"south": Vector2(0, -12), "south_west": Vector2(51, -25), "west": Vector2(68, 0),
		"north_west": Vector2(47, 50), "north": Vector2(0, 66)},
}
const DIR_COL: Dictionary = {"south": 0, "south_west": 1, "west": 2, "north_west": 3, "north": 4}
const WHEEL_FPS: float = 12.0

var horse: QuadRig = null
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
	add_child(_front_root)
	face(Vector2.DOWN)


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
	var off: Vector2 = (CART_OFFSET[cart] as Dictionary)[_dir] as Vector2
	_cart_root.position = Vector2(-off.x if flip else off.x, off.y)
	_cart_root.scale.x = -1.0 if flip else 1.0
	# gerobak di belakang kuda bila kuda menghadap ke bawah/samping; di depannya bila kuda menghadap ke atas
	move_child(_back_root, 0)
	move_child(_cart_root, 2 if _dir in ["north", "north_west"] else 1)
	_back_root.position = _cart_root.position
	_back_root.scale = _cart_root.scale
	_back_spr.region_rect = _cart_spr.region_rect
	_front_root.position = _cart_root.position
	_front_root.scale = _cart_root.scale
	_front_spr.region_rect = _cart_spr.region_rect
	for w: Sprite2D in _wheels:
		w.visible = _dir == "west"


func play_pose(base: String, restart: bool = false) -> void:
	_walking = base == "walk"
	if horse != null:
		horse.play_pose(base, restart)


func _process(delta: float) -> void:
	if _cart_spr == null:
		return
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
	for wi: int in _wheels.size():
		_wheels[wi].position.y = _wheel_y[wi] + bob

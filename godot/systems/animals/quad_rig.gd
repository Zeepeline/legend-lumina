class_name QuadRig
extends Node2D
## Rig hewan BERKAKI EMPAT (prototipe: kuda NPC). Sama prinsipnya dengan rig manusia (player_rig):
## potongan dipotong dari gambar pemilik (tools/rig/cut_quad.py), kaki/kepala/ekor = RigLimb yang memilih gambar
## RotSprite tiap 15° (tools/rig/bake_quad.py) lewat `pose_angle` — tidak ada rotasi/skala langsung.
## Bedanya: garis tepi ASLI gambar dipertahankan (tanpa shader garis tepi), dan seluruh node + animasi dibangun
## di kode dari godot/assets/rig/<skin>/rig.json.
##
## Ruas: 0 kaki depan-dekat, 1 depan-jauh, 2 belakang-dekat, 3 belakang-jauh (atas), 4–7 bawahnya, 8 kepala, 9 ekor.
## Tiap ruas atas/kepala/ekor menempel di "Mount" (Node2D) yang diletakkan di pivotnya per arah, sehingga animasi
## cukup menggerakkan posisi lokal (0 = diam) & sudut — sama untuk semua arah.
## Animasi: idle_*, walk_*, eat_* dengan akhiran _side (samping & serong) atau _front (depan/belakang);
## jalan serong = walk_diag (kaki digeser, bukan diputar).
## Pakai: face(Vector2), play_pose("idle" | "walk" | "eat").

@export var skin: String = "horse"

const OUTLINE_SHADER: Shader = preload("res://systems/animals/quad_outline.gdshader")
const VIEW: Vector2i = Vector2i(128, 104)
const GROUND_Y: float = 97.0
const BODY_CELL: float = 80.0
const LIMB_CELL: float = 64.0
const TIME_ROLLOVER_SECONDS: float = 3600.0
const DIR_COL: Dictionary = {"south": 0, "south_west": 1, "west": 2, "north_west": 3, "north": 4}
const DIR_ORDER: Array[String] = ["south", "south_west", "west", "north_west", "north"]
const OCTANT_DIRS: Array[String] = ["west", "south_west", "south", "south_west", "west", "north_west", "north", "north_west"]
const LEG_NAMES: Array[String] = ["LegFN", "LegFF", "LegHN", "LegHF"]
const MOUNT_ORDER: Array[String] = ["LegFF", "LegHF", "Tail", "Head", "LegFN", "LegHN"]
const PART_INDEX_BY_NAME: Dictionary = {"LegFN": 0, "LegFF": 1, "LegHN": 2, "LegHF": 3, "Head": 8, "Tail": 9}
const HEAD_TAIL_NAMES: Array[String] = ["Head", "Tail"]
const FAR_LEG_NAMES: Array[String] = ["LegFF", "LegHF"]

static var _rig_json_cache: Dictionary = {}

var _data: Dictionary = {}
var _limb_tex: Texture2D = null
var _rig: Node2D = null
var _body: Sprite2D = null
var _display: Sprite2D = null
var _mounts: Dictionary = {}   # nama → Node2D
var _limbs: Dictionary = {}    # nama → RigLimb (ruas atas / kepala / ekor)
var _lowers: Dictionary = {}   # nama kaki → RigLimb bawah
var _dir: String = "south"
var _flip: bool = false
var _base: String = "idle"
var _anim_clock: float = 0.0
var anim: AnimationPlayer = null


static func _load_rig_json(skin_name: String) -> Dictionary:
	if _rig_json_cache.has(skin_name):
		return _rig_json_cache[skin_name] as Dictionary
	var json_path: String = "res://assets/rig/%s/rig.json" % skin_name
	var f: FileAccess = FileAccess.open(json_path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return {}
	var data_dict: Dictionary = parsed as Dictionary
	_rig_json_cache[skin_name] = data_dict
	return data_dict


func _ready() -> void:
	var base_path: String = "res://assets/rig/%s/" % skin
	_data = _load_rig_json(skin)
	if _data.is_empty():
		push_warning("rig hewan '%s' tidak ada" % skin)
		return
	_limb_tex = ResourceLoader.load(base_path + "limbs_rot.png") as Texture2D
	_build_nodes(ResourceLoader.load(base_path + "body.png") as Texture2D)
	_build_anims()
	face(Vector2.DOWN)
	play_pose("idle")


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_anim_clock = fmod(_anim_clock + delta, TIME_ROLLOVER_SECONDS)


func _build_nodes(body_tex: Texture2D) -> void:
	var vp: SubViewport = SubViewport.new()
	vp.name = "PixelViewport"
	vp.size = VIEW
	vp.transparent_bg = true
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	vp.snap_2d_transforms_to_pixel = true   # posisi animasi pecahan → dibulatkan (tanpa piksel bocor/terbelah)
	vp.snap_2d_vertices_to_pixel = true
	add_child(vp)
	_rig = Node2D.new()
	_rig.name = "Rig"
	_rig.position = Vector2(VIEW.x / 2.0, GROUND_Y)
	vp.add_child(_rig)
	_body = Sprite2D.new()
	_body.name = "Body"
	_body.texture = body_tex
	_body.region_enabled = true
	_rig.add_child(_body)
	# urutan gambar: kaki jauh & (kadang) ekor/kepala di balik badan, lalu kaki dekat di depan
	for nm: String in MOUNT_ORDER:
		var mount: Node2D = Node2D.new()
		mount.name = "Mount" + nm
		_body.add_child(mount)
		_mounts[nm] = mount
		var limb: RigLimb = RigLimb.new()
		limb.name = nm
		limb.part = PART_INDEX_BY_NAME[nm] as int
		mount.add_child(limb)
		_limbs[nm] = limb
		if nm.begins_with("Leg"):
			var low: RigLimb = RigLimb.new()
			low.name = "Forearm" if limb.part <= 1 else "Shin"
			low.part = limb.part + 4
			limb.add_child(low)
			_lowers[nm] = low
	var joints: Array = []
	for k: int in 4:
		var row: Array = []
		for dn: String in DIR_ORDER:
			var li: Variant = ((_data[dn] as Dictionary)["legs"] as Array)[k]
			var j: Vector2 = Vector2(0, 5)
			if li != null:
				var ja: Array = (li as Dictionary)["joint"] as Array
				j = Vector2(float(ja[0]), float(ja[1]))
			row.append(j)
		joints.append(row)
	for nm_v: Variant in _limbs.keys():
		var nm: String = str(nm_v)
		var limb: RigLimb = _limbs[nm] as RigLimb
		limb.apply_skin(_limb_tex, joints)
		limb.material = null   # garis tepi asli dipertahankan
		limb.cell = LIMB_CELL
		limb.region_filter_clip_enabled = true   # posisi pecahan saat badan memantul: jangan ambil piksel sel tetangga
		if _lowers.has(nm):
			(_lowers[nm] as RigLimb).material = null
			(_lowers[nm] as RigLimb).region_filter_clip_enabled = true
			(_lowers[nm] as RigLimb).cell = LIMB_CELL
	_display = Sprite2D.new()
	_display.name = "DisplaySprite"
	_display.texture = vp.get_texture()
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = OUTLINE_SHADER   # piksel terluar siluet = hitam garis tepi
	_display.material = mat
	_display.position = Vector2(0.0, -(GROUND_Y - VIEW.y / 2.0))
	add_child(_display)
	anim = AnimationPlayer.new()
	anim.name = "AnimationPlayer"
	add_child(anim)


func face(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		return
	var a: float = rad_to_deg(dir.angle())   # 0 = kanan, 90 = bawah
	var oct: int = posmod(roundi(a / 45.0), 8)
	_dir = OCTANT_DIRS[oct]
	_flip = oct in [0, 1, 7]   # timur = cermin barat
	_apply_dir()
	play_pose(_base, true)


func _apply_dir() -> void:
	if _body == null or not _data.has(_dir):
		return
	var info: Dictionary = _data[_dir] as Dictionary
	var col: int = DIR_COL[_dir] as int
	_body.region_rect = Rect2(float(col) * BODY_CELL, 0.0, BODY_CELL, BODY_CELL)
	_body.position = Vector2(0.0, -float(info["body_ground"]) - 1.0)
	var legs: Array = info["legs"] as Array
	for k: int in 4:
		var nm: String = LEG_NAMES[k]
		var li: Variant = legs[k]
		(_mounts[nm] as Node2D).visible = li != null
		if li != null:
			var p: Array = (li as Dictionary)["pos"] as Array
			(_mounts[nm] as Node2D).position = Vector2(float(p[0]), float(p[1]))
	for nm: String in HEAD_TAIL_NAMES:
		var key: String = nm.to_lower()
		var pv: Variant = info.get(key)
		(_mounts[nm] as Node2D).visible = pv != null
		if pv != null:
			(_mounts[nm] as Node2D).position = Vector2(float((pv as Array)[0]), float((pv as Array)[1]))
		(_limbs[nm] as RigLimb).show_behind_parent = bool(info.get(key + "_behind", false))
	for nm: String in FAR_LEG_NAMES:
		(_limbs[nm] as RigLimb).show_behind_parent = true
	for nm_v: Variant in _limbs.keys():
		var nm: String = str(nm_v)
		(_limbs[nm] as RigLimb).set_dir_col(col)
	_display.flip_h = _flip


## Titik kekang (mulut kuda) relatif node QuadRig — ikut ayunan/anggukan kepala (dipakai tali kekang kusir).
## [0] = sisi dekat, [1] = sisi jauh.
func bit_points() -> Array[Vector2]:
	var out: Array[Vector2] = []
	var info: Dictionary = _data.get(_dir, {}) as Dictionary
	if not info.has("bit") or not _limbs.has("Head"):
		return out
	var head: RigLimb = _limbs["Head"] as RigLimb
	var base: Vector2 = Vector2(VIEW.x / 2.0, GROUND_Y)
	for b: Variant in info["bit"] as Array:
		var off: Vector2 = Vector2(float((b as Array)[0]), float((b as Array)[1]))
		var p: Vector2 = head.global_position + off.rotated(head.quant_angle) - base
		if _flip:
			p.x = -p.x
		out.append(p + _display.position + Vector2(0.0, GROUND_Y - VIEW.y / 2.0))
	return out


func play_pose(base: String, restart: bool = false) -> void:
	_base = base
	var suffix: String = "_front" if _dir in ["south", "north"] else "_side"
	if base == "walk" and _dir in ["south_west", "north_west"]:
		suffix = "_diag"
	var a: String = base + suffix
	if anim != null and anim.has_animation(a) and (restart or anim.current_animation != a):
		reset_pose()
		anim.play(a)


## Semua sudut & geseran animasi kembali ke 0 (dipanggil sebelum ganti animasi).
func reset_pose() -> void:
	if _rig == null:
		return
	_rig.position.y = GROUND_Y
	for nm_v: Variant in _limbs.keys():
		var nm: String = str(nm_v)
		var limb: RigLimb = _limbs[nm] as RigLimb
		limb.position = Vector2.ZERO
		limb.pose_angle = 0.0
		if _lowers.has(nm):
			(_lowers[nm] as RigLimb).pose_angle = 0.0


# ---------------------------------------------------------------------------------------------- animasi
const B: String = "PixelViewport/Rig/Body/"

func _track(an: Animation, path: String, times: Array, vals: Array) -> void:
	var ti: int = an.add_track(Animation.TYPE_VALUE)
	an.track_set_path(ti, NodePath(path))
	an.track_set_interpolation_type(ti, Animation.INTERPOLATION_LINEAR)
	for i: int in times.size():
		an.track_insert_key(ti, float(times[i]), vals[i])


func _leg(path_leg: String) -> String:
	return B + "Mount" + path_leg + "/" + path_leg


func _build_anims() -> void:
	var lib: AnimationLibrary = AnimationLibrary.new()
	var t_walk: Array = [0.0, 0.2, 0.4, 0.6, 0.8]
	var t_idle: Array = [0.0, 0.6, 1.2, 1.8, 2.4]
	var defs: Dictionary = {}
	# jalan samping/serong: pasangan diagonal (depan-dekat + belakang-jauh) bergantian dengan pasangan lain;
	# kaki yang sedang diayun ke depan menekuk di bawah (kuku terangkat ke belakang). Badan naik-turun 1 px.
	var a_up: Array = [0.3, 0.0, -0.3, 0.0, 0.3]
	var b_up: Array = [-0.3, 0.0, 0.3, 0.0, -0.3]
	var a_low: Array = [0.0, 0.0, 0.0, -0.8, 0.0]
	var b_low: Array = [0.0, -0.8, 0.0, 0.0, 0.0]
	defs["walk_side"] = [0.8, true, [
		[_leg("LegFN") + ":pose_angle", t_walk, a_up], [_leg("LegHF") + ":pose_angle", t_walk, a_up],
		[_leg("LegFF") + ":pose_angle", t_walk, b_up], [_leg("LegHN") + ":pose_angle", t_walk, b_up],
		[_leg("LegFN") + "/Forearm:pose_angle", t_walk, a_low], [_leg("LegHF") + "/Shin:pose_angle", t_walk, a_low],
		[_leg("LegFF") + "/Forearm:pose_angle", t_walk, b_low], [_leg("LegHN") + "/Shin:pose_angle", t_walk, b_low],
		["PixelViewport/Rig:position:y", t_walk, [GROUND_Y, GROUND_Y - 1.0, GROUND_Y, GROUND_Y - 1.0, GROUND_Y]],
		[B + "MountHead/Head:pose_angle", t_walk, [0.0, 0.1, 0.0, 0.1, 0.0]],
		[B + "MountTail/Tail:pose_angle", t_walk, [0.1, -0.1, 0.1, -0.1, 0.1]],
	]]
	# jalan serong: kaki kurus kuda pecah bila diputar di sudut serong → digeser maju/mundur + diangkat saja
	var a_x: Array = [1.0, 0.0, -1.0, 0.0, 1.0]
	var b_x: Array = [-1.0, 0.0, 1.0, 0.0, -1.0]
	var a_y: Array = [0.0, 0.0, 0.0, -2.0, 0.0]
	var b_y: Array = [0.0, -2.0, 0.0, 0.0, 0.0]
	defs["walk_diag"] = [0.8, true, [
		[_leg("LegFN") + ":position:x", t_walk, a_x], [_leg("LegHF") + ":position:x", t_walk, a_x],
		[_leg("LegFF") + ":position:x", t_walk, b_x], [_leg("LegHN") + ":position:x", t_walk, b_x],
		[_leg("LegFN") + ":position:y", t_walk, a_y], [_leg("LegHF") + ":position:y", t_walk, a_y],
		[_leg("LegFF") + ":position:y", t_walk, b_y], [_leg("LegHN") + ":position:y", t_walk, b_y],
		["PixelViewport/Rig:position:y", t_walk, [GROUND_Y, GROUND_Y - 1.0, GROUND_Y, GROUND_Y - 1.0, GROUND_Y]],
		[B + "MountHead/Head:pose_angle", t_walk, [0.0, 0.1, 0.0, 0.1, 0.0]],
		[B + "MountTail/Tail:pose_angle", t_walk, [0.1, -0.1, 0.1, -0.1, 0.1]],
	]]
	# jalan depan/belakang: kaki terangkat bergantian (kuku naik 2 px), badan naik-turun
	defs["walk_front"] = [0.8, true, [
		[_leg("LegFN") + ":position:y", t_walk, [0.0, -2.0, 0.0, 0.0, 0.0]],
		[_leg("LegFF") + ":position:y", t_walk, [0.0, 0.0, 0.0, -2.0, 0.0]],
		[_leg("LegHN") + ":position:y", t_walk, [0.0, 0.0, 0.0, -2.0, 0.0]],
		[_leg("LegHF") + ":position:y", t_walk, [0.0, -2.0, 0.0, 0.0, 0.0]],
		["PixelViewport/Rig:position:y", t_walk, [GROUND_Y, GROUND_Y - 1.0, GROUND_Y, GROUND_Y - 1.0, GROUND_Y]],
		[B + "MountHead/Head:position:y", t_walk, [0.0, 1.0, 0.0, 1.0, 0.0]],
		[B + "MountTail/Tail:pose_angle", t_walk, [0.1, -0.1, 0.1, -0.1, 0.1]],
	]]
	# diam: ekor mengibas pelan, kepala sesekali mengangguk
	defs["idle_side"] = [2.4, true, [
		[B + "MountTail/Tail:pose_angle", t_idle, [0.0, 0.2, 0.0, -0.15, 0.0]],
		[B + "MountHead/Head:pose_angle", t_idle, [0.0, 0.0, 0.1, 0.0, 0.0]],
	]]
	defs["idle_front"] = [2.4, true, [
		[B + "MountTail/Tail:pose_angle", t_idle, [0.0, 0.2, 0.0, -0.15, 0.0]],
		[B + "MountHead/Head:position:y", t_idle, [0.0, 0.0, 1.0, 0.0, 0.0]],
	]]
	# makan rumput: kepala turun ke tanah lalu mengunyah (naik-turun kecil)
	defs["eat_side"] = [1.6, true, [
		[B + "MountHead/Head:pose_angle", [0.0, 0.3, 0.8, 1.2, 1.6], [-0.8, -0.9, -0.8, -0.9, -0.8]],
		[B + "MountTail/Tail:pose_angle", t_idle, [0.0, 0.2, 0.0, -0.15, 0.0]],
	]]
	defs["eat_front"] = [1.6, true, [
		[B + "MountHead/Head:position:y", [0.0, 0.4, 0.8, 1.2, 1.6], [3.0, 4.0, 3.0, 4.0, 3.0]],
		[B + "MountTail/Tail:pose_angle", t_idle, [0.0, 0.2, 0.0, -0.15, 0.0]],
	]]
	for nm_v: Variant in defs.keys():
		var nm: String = str(nm_v)
		var d: Array = defs[nm] as Array
		var an: Animation = Animation.new()
		an.length = float(d[0])
		an.loop_mode = Animation.LOOP_LINEAR if bool(d[1]) else Animation.LOOP_NONE
		for tr: Variant in d[2] as Array:
			var t: Array = tr as Array
			_track(an, String(t[0]), t[1] as Array, t[2] as Array)
		lib.add_animation(StringName(nm), an)
	anim.add_animation_library(&"", lib)

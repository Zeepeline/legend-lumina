class_name PixelKitRig
extends Node2D
## Komponen rig karakter reusable berbasis Pixel Rig Kit (88x88, 8 arah, baked lossless).
## Satu sistem untuk semua karakter (pengelana_v7, knight_v7_2, dst.) — cukup ganti `skin`.

signal action_finished(action_name: String)

const DIRS: Array[String] = ["S", "SW", "W", "NW", "N", "NE", "E", "SE"]
static var _tex_cache: Dictionary = {}
static var _meta_cache: Dictionary = {}


static func clear_unused_cache(keep_skins: Dictionary = {}) -> void:
	for k: Variant in _tex_cache.keys().duplicate():
		var path_str: String = String(k)
		var keep: bool = false
		for sname: Variant in keep_skins.keys():
			if path_str.contains("/rig/%s/" % String(sname)):
				keep = true
				break
		if not keep:
			_tex_cache.erase(k)


static func get_skin_portrait_rect(skin_name: String) -> Rect2:
	var meta: Dictionary = _load_meta_dict(skin_name)
	var raw: Variant = meta.get("portrait_rect", null)
	if raw is Array and (raw as Array).size() == 4:
		var arr: Array = raw as Array
		return Rect2(float(arr[0]), float(arr[1]), float(arr[2]), float(arr[3]))
	return Rect2(33.0, 22.0, 22.0, 22.0)


static func get_skin_idle_rect(skin_name: String) -> Rect2:
	var meta: Dictionary = _load_meta_dict(skin_name)
	if meta.has("packed") and meta.has("rects"):
		var packed: Dictionary = meta["packed"] as Dictionary
		var rects: Array = meta["rects"] as Array
		if packed.has("S_idle"):
			var idxs: Array = packed["S_idle"] as Array
			if not idxs.is_empty():
				var ridx: int = int(idxs[0])
				if ridx >= 0 and ridx < rects.size():
					var r: Array = rects[ridx] as Array
					if int(r[0]) == 0:
						return Rect2(float(r[1]), float(r[2]), maxf(1.0, float(r[3])), maxf(1.0, float(r[4])))
	return get_skin_portrait_rect(skin_name)


static func _load_meta_dict(skin_name: String) -> Dictionary:
	if _meta_cache.has(skin_name):
		return _meta_cache[skin_name] as Dictionary
	var meta_path: String = "res://assets/rig/%s/anim_meta.json" % skin_name
	if not FileAccess.file_exists(meta_path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
	if not (parsed is Dictionary):
		return {}
	_meta_cache[skin_name] = parsed
	return parsed as Dictionary

@export var skin: String = "pengelana_v7":
	set(v):
		skin = v
		if is_node_ready():
			_load_skin(skin)

@export var playback_speed: float = 1.0
## Rasa gerak ala Souls (2026-12-07): belok bertahap lewat arah di antaranya, langkah diselesaikan dulu sebelum
## berdiri diam. Matikan untuk perilaku lama (langsung ganti arah & langsung diam).
@export var smooth_motion: bool = true
## Detik per 45° saat belok bertahap (180° = 4 langkah ≈ 0,13 dtk).
const TURN_STEP_TIME: float = 0.033

var current_dir: String = "S"
var current_action: String = "idle"
var current_frame: int = 0

var _meta: Dictionary = {}
var _cell: int = 88
var _clock: float = 0.0
var _ready_ok: bool = false
var _frozen: bool = false
var _stop_frame: int = -1
var _loop_from_frame: int = -1
var _sprite: Sprite2D = Sprite2D.new()
var _target_dir: String = "S"
var _turn_clock: float = 0.0
## Berhenti dari jalan/lari: kaki dilanjutkan (2×) sampai frame melintas (kedua kaki rapat, ¼ & ¾ siklus) lalu diam.
var _settle_to: String = ""
var _settle_frame: int = -1


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.region_filter_clip_enabled = true
	add_child(_sprite)
	_load_skin(skin)


func set_skin(skin_name: String) -> void:
	skin = skin_name


func set_sprite_material(mat: Material) -> void:
	if _sprite != null:
		_sprite.material = mat


func get_build_id() -> String:
	return str(_meta.get("build", "normal"))


func get_visual_height() -> float:
	var feet_y: int = int(_meta.get("feet_y", 72))
	var head_top: int = int(_meta.get("head_top", 22))
	return float(maxi(36, feet_y - head_top))


func get_portrait_rect() -> Rect2:
	var raw: Variant = _meta.get("portrait_rect", null)
	if raw is Array and (raw as Array).size() == 4:
		var arr: Array = raw as Array
		return Rect2(float(arr[0]), float(arr[1]), float(arr[2]), float(arr[3]))
	return Rect2(33.0, 22.0, 22.0, 22.0)


func is_action_looping(action_name: String = "") -> bool:
	if not _ready_ok:
		return true
	var a: String = current_action if action_name.is_empty() else action_name
	var anims: Dictionary = _meta["animations"] as Dictionary
	if not anims.has(a):
		return true
	return bool((anims[a] as Dictionary).get("loop", true))


func face_vec(v: Vector2) -> void:
	if v.length_squared() < 0.01:
		return
	var idx: int = posmod(roundi(atan2(-v.x, v.y) / (PI / 4.0)), 8)
	face_dir(DIRS[idx], false)   # dari arah gerak/target: belok bertahap


## Hadap arah 8-mata-angin. snap = langsung (bawaan, untuk pemanggil yang menyetel arah eksplisit);
## face_vec() memakai belok bertahap.
func face_dir(dir_name: String, snap: bool = true) -> void:
	if not (dir_name in DIRS):
		return
	_target_dir = dir_name
	# serangan/aksi tak berulang = arah dikunci saat mulai (langsung), selain itu belok bertahap
	if snap or not smooth_motion or not is_action_looping():
		if current_dir == dir_name:
			return
		current_dir = dir_name
		_turn_clock = 0.0
		_refresh()
		return
	if current_dir != dir_name and _turn_clock <= 0.0:
		_turn_one_step()


## Langsung menghadap (tanpa belok bertahap), mis. awal serangan/guling.
func snap_face_vec(v: Vector2) -> void:
	if v.length_squared() < 0.01:
		return
	face_dir(DIRS[posmod(roundi(atan2(-v.x, v.y) / (PI / 4.0)), 8)], true)


func _turn_one_step() -> void:
	var cur: int = DIRS.find(current_dir)
	var diff: int = posmod(DIRS.find(_target_dir) - cur, 8)
	if diff == 0:
		return
	var step: int = 1 if diff < 4 else -1
	if diff == 4:   # berbalik 180°: lewat arah yang menghadap kamera (S), bukan memunggungi
		step = -1 if cur in [1, 2, 3] else 1
	current_dir = DIRS[posmod(cur + step, 8)]
	_turn_clock = TURN_STEP_TIME
	_refresh()


func rotate_step(step: int) -> void:
	var idx: int = posmod(DIRS.find(current_dir) + step, DIRS.size())
	face_dir(DIRS[idx], true)


func has_action(action_name: String) -> bool:
	if not _ready_ok:
		return false
	var anims: Dictionary = _meta.get("animations", {}) as Dictionary
	return anims.has(action_name)


func hold_frame(action_name: String, frame_idx: int) -> void:
	_settle_frame = -1
	_settle_to = ""
	if not _ready_ok:
		return
	var anims: Dictionary = _meta["animations"] as Dictionary
	if not anims.has(action_name):
		return
	var total_f: int = maxi(int((anims[action_name] as Dictionary)["frames"]), 1)
	current_action = action_name
	current_frame = clampi(frame_idx, 0, total_f - 1)
	_clock = 0.0
	_frozen = true
	_stop_frame = -1
	_loop_from_frame = -1
	_refresh()


func play_until(action_name: String, stop_frame: int, loop_from_frame: int = -1) -> void:
	_settle_frame = -1
	_settle_to = ""
	if not _ready_ok:
		return
	var anims: Dictionary = _meta["animations"] as Dictionary
	if not anims.has(action_name):
		return
	var total_f: int = maxi(int((anims[action_name] as Dictionary)["frames"]), 1)
	var clamped_stop: int = clampi(stop_frame, 0, total_f - 1)
	var clamped_loop: int = clampi(loop_from_frame, -1, clamped_stop) if loop_from_frame >= 0 else -1
	if current_action == action_name and _stop_frame == clamped_stop and _loop_from_frame == clamped_loop:
		return
	_frozen = false
	_stop_frame = clamped_stop
	_loop_from_frame = clamped_loop
	current_action = action_name
	current_frame = 0
	_clock = 0.0
	_refresh()


func play_from_frame(action_name: String, start_frame: int) -> void:
	_settle_frame = -1
	_settle_to = ""
	if not _ready_ok:
		return
	var anims: Dictionary = _meta["animations"] as Dictionary
	if not anims.has(action_name):
		return
	var total_f: int = maxi(int((anims[action_name] as Dictionary)["frames"]), 1)
	_frozen = false
	_stop_frame = -1
	_loop_from_frame = -1
	current_action = action_name
	current_frame = clampi(start_frame, 0, total_f - 1)
	_clock = 0.0
	_refresh()


func play(action_name: String) -> void:
	if not _ready_ok:
		return
	if _settle_frame >= 0:
		if action_name == _settle_to:
			return
		_settle_frame = -1   # jalan lagi sebelum sempat diam → lanjutkan siklus kaki tanpa putus
		_settle_to = ""
		if action_name == current_action:
			return
	if current_action == action_name and not _frozen and _stop_frame < 0:
		return
	var anims: Dictionary = _meta["animations"] as Dictionary
	if not anims.has(action_name):
		return
	if smooth_motion and action_name == "idle" and (current_action == "walk" or current_action == "run") \
			and not _frozen and _stop_frame < 0:
		var n: int = maxi(int((anims[current_action] as Dictionary)["frames"]), 1)
		var best: int = -1
		for p: int in [n / 4, 3 * n / 4]:
			var ahead: int = posmod(p - current_frame, n)
			if ahead <= n / 4 and (best < 0 or ahead < posmod(best - current_frame, n)):
				best = p
		if best >= 0 and best != current_frame:
			_settle_to = action_name
			_settle_frame = best
			return
	var was_frozen: bool = _frozen or _stop_frame >= 0
	_frozen = false
	_stop_frame = -1
	_loop_from_frame = -1
	var phase: float = 0.0
	if not was_frozen and (current_action == "walk" or current_action == "run") and (action_name == "walk" or action_name == "run"):
		var old: Dictionary = anims[current_action] as Dictionary
		phase = (float(current_frame) + _clock * float(old["fps"])) / float(old["frames"])
	current_action = action_name
	var nxt: Dictionary = anims[current_action] as Dictionary
	var idx: float = phase * float(nxt["frames"])
	current_frame = mini(int(idx), int(nxt["frames"]) - 1)
	_clock = (idx - float(current_frame)) / float(nxt["fps"])
	_refresh()


func restart(action_name: String) -> void:
	_settle_frame = -1
	_settle_to = ""
	if current_dir != _target_dir:   # aksi baru (serangan/guling) mengunci arah tujuan langsung
		current_dir = _target_dir
	_turn_clock = 0.0
	if not _ready_ok:
		return
	var anims: Dictionary = _meta["animations"] as Dictionary
	if not anims.has(action_name):
		return
	_frozen = false
	_stop_frame = -1
	_loop_from_frame = -1
	current_action = action_name
	current_frame = 0
	_clock = 0.0
	_refresh()


func _load_skin(skin_name: String) -> void:
	var parsed: Dictionary = _load_meta_dict(skin_name)
	if parsed.is_empty():
		push_warning("PixelKitRig: anim_meta.json tidak ditemukan/valid untuk skin '%s'" % skin_name)
		_ready_ok = false
		return
	_meta = parsed
	_cell = int(_meta.get("cell", 88))
	_sprite.position = Vector2(-float(_cell) * 0.5, -float(_cell) * 0.5)
	current_frame = 0
	_clock = 0.0
	_frozen = false
	_stop_frame = -1
	_loop_from_frame = -1
	_ready_ok = true
	_refresh()


func _process(delta: float) -> void:
	if not _ready_ok:
		return
	if _turn_clock > 0.0:
		_turn_clock -= delta
		if _turn_clock <= 0.0:
			_turn_clock = 0.0
			if current_dir != _target_dir:
				_turn_one_step()
	if _frozen:
		return
	var anims: Dictionary = _meta["animations"] as Dictionary
	if not anims.has(current_action):
		return
	var info: Dictionary = anims[current_action] as Dictionary
	var fps: float = maxf(float(info["fps"]), 1.0)
	var total_frames: int = maxi(int(info["frames"]), 1)
	var duration: float = 1.0 / fps
	_clock += delta * playback_speed * (2.0 if _settle_frame >= 0 else 1.0)
	while _clock >= duration:
		_clock -= duration
		if _settle_frame >= 0 and current_frame == _settle_frame:
			var to: String = _settle_to
			_settle_frame = -1
			_settle_to = ""
			play(to)
			return
		if _stop_frame >= 0 and current_frame >= _stop_frame:
			if _loop_from_frame >= 0:
				current_frame = _loop_from_frame
				_refresh()
				continue
			current_frame = _stop_frame
			_frozen = true
			_refresh()
			return
		current_frame += 1
		if _stop_frame >= 0 and current_frame >= _stop_frame:
			if _loop_from_frame >= 0:
				current_frame = _stop_frame
				_refresh()
				continue
			current_frame = _stop_frame
			_frozen = true
			_refresh()
			return
		if current_frame >= total_frames:
			if bool(info.get("loop", true)):
				current_frame = 0
			else:
				var finished_act: String = current_action
				play("idle")
				action_finished.emit(finished_act)
				return
		_refresh()


func _get_atlas(path: String) -> Texture2D:
	if not _tex_cache.has(path):
		_tex_cache[path] = ResourceLoader.load(path)
	return _tex_cache[path] as Texture2D


func _refresh() -> void:
	if not _ready_ok:
		return
	var key: String = "%s_%s" % [current_dir, current_action]
	if _meta.has("packed") and _meta.has("rects"):
		var packed: Dictionary = _meta["packed"] as Dictionary
		if packed.has(key):
			var idx_list: Array = packed[key] as Array
			if not idx_list.is_empty():
				var fidx: int = clampi(current_frame, 0, idx_list.size() - 1)
				var rects: Array = _meta["rects"] as Array
				var r: Array = rects[int(idx_list[fidx])] as Array
				var s_id: int = int(r[0])
				var ax: float = float(r[1])
				var ay: float = float(r[2])
				var w: float = float(r[3])
				var h: float = float(r[4])
				var ox: float = float(r[5])
				var oy: float = float(r[6])
				var fname: String = "sheet.png" if s_id == 0 else "combat.png"
				var tex: Texture2D = _get_atlas("res://assets/rig/%s/%s" % [skin, fname])
				if tex == null:
					return
				_sprite.texture = tex
				_sprite.region_rect = Rect2(ax, ay, maxf(1.0, w), maxf(1.0, h))
				_sprite.position = Vector2(-float(_cell) * 0.5 + ox, -float(_cell) * 0.5 + oy)
				return
	_sprite.position = Vector2(-float(_cell) * 0.5, -float(_cell) * 0.5)
	var rows: Dictionary = _meta.get("rows", {}) as Dictionary
	if rows.has(key):
		var sheet_path: String = "res://assets/rig/%s/sheet.png" % skin
		var sheet: Texture2D = _get_atlas(sheet_path)
		if sheet == null:
			return
		var row_idx: int = int(rows[key])
		_sprite.texture = sheet
		_sprite.region_rect = Rect2(float(current_frame * _cell), float(row_idx * _cell), float(_cell), float(_cell))
		return
	var path: String = "res://assets/rig/%s/baked/%s.png" % [skin, key]
	var atlas: Texture2D = _get_atlas(path)
	if atlas == null:
		return
	_sprite.texture = atlas
	_sprite.region_rect = Rect2(float(current_frame * _cell), 0.0, float(_cell), float(_cell))

class_name PixelKitRig
extends Node2D
## Komponen rig karakter reusable berbasis Pixel Rig Kit (88x88, 8 arah, baked lossless).
## Satu sistem untuk semua karakter (pengelana_v7, knight_v7_2, dst.) — cukup ganti `skin`.

signal action_finished(action_name: String)

const DIRS: Array[String] = ["S", "SW", "W", "NW", "N", "NE", "E", "SE"]
const SWIM_CLIP_SHADER: Shader = preload("res://systems/player/swim_water_clip.gdshader")
const WEAPON_ANCHORS_PATH: String = "res://assets/rig/weapons/hero_weapon_anchors.json"
const WEAPON_HAND_COLS: int = 6
const WEAPON_HAND_CELL: int = 64
const WEAPON_BACK_CELL: int = 48
const BACK_DIR_SPEC: Dictionary = {
	"S": [0, false],
	"SW": [1, false],
	"W": [2, false],
	"NW": [3, false],
	"N": [4, false],
	"NE": [3, true],
	"E": [2, true],
	"SE": [1, true],
}
const HAND_ACTIONS: Array[String] = ["jab", "cross", "uppercut", "chop", "windup"]
const HIDDEN_WEAPON_ACTIONS: Array[String] = ["swim_idle", "swim_move", "climb_bank", "die"]

static var _tex_cache: Dictionary = {}
static var _meta_cache: Dictionary = {}
static var _weapon_anchors: Dictionary = {}
static var _weapon_anchors_loaded: bool = false
static var _weapon_hand_tex_cache: Dictionary = {}
static var _weapon_back_tex_cache: Dictionary = {}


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

@export var weapon_id: String = "":
	set(v):
		var norm: String = _normalize_weapon_id(v)
		if weapon_id == norm:
			return
		weapon_id = norm
		if is_node_ready():
			_refresh_weapon()

@export var playback_speed: float = 1.0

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
var _weapon_sprite: Sprite2D = Sprite2D.new()
var _weapon_mode: String = "none"
var _weapon_in_front: bool = false
var _base_material: Material = null
var _water_mat: ShaderMaterial = null
var _water_clip_enabled: bool = false
var _water_clip_y: float = 88.0
var _cur_ox: float = 0.0
var _cur_oy: float = 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.region_filter_clip_enabled = true
	add_child(_sprite)
	_ensure_weapon_anchors_loaded()
	_weapon_sprite.name = "WeaponSprite"
	_weapon_sprite.centered = true
	_weapon_sprite.region_enabled = true
	_weapon_sprite.region_filter_clip_enabled = true
	_weapon_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_weapon_sprite.z_as_relative = true
	_weapon_sprite.z_index = 0
	_weapon_sprite.visible = false
	add_child(_weapon_sprite)
	_load_skin(skin)


func set_skin(skin_name: String) -> void:
	skin = skin_name


func set_weapon(wid: String) -> void:
	weapon_id = wid


func get_weapon_id() -> String:
	return weapon_id


func get_weapon_mode() -> String:
	return _weapon_mode


func is_weapon_visible() -> bool:
	return _weapon_sprite != null and _weapon_sprite.visible


func is_weapon_in_front() -> bool:
	return _weapon_in_front


func set_sprite_material(mat: Material) -> void:
	_base_material = mat
	if _sprite != null and not _water_clip_enabled:
		_sprite.material = mat


func get_swim_water_y() -> float:
	return float(_meta.get("swim_water_y", 61.0))


func set_water_clip(
	enabled: bool,
	clip_cell_y: float = 88.0,
	foam_col: Color = Color(0.86, 0.96, 1.0, 1.0),
	tint_col: Color = Color(0.24, 0.56, 0.78, 1.0)
) -> void:
	_water_clip_enabled = enabled
	_water_clip_y = clip_cell_y
	if not enabled:
		if _sprite != null:
			_sprite.material = _base_material
		return
	if _water_mat == null:
		_water_mat = ShaderMaterial.new()
		_water_mat.shader = SWIM_CLIP_SHADER
	_water_mat.set_shader_parameter(&"cell_ox", _cur_ox)
	_water_mat.set_shader_parameter(&"cell_oy", _cur_oy)
	_water_mat.set_shader_parameter(&"clip_cell_y", clip_cell_y)
	_water_mat.set_shader_parameter(&"foam_color", foam_col)
	_water_mat.set_shader_parameter(&"tint_color", tint_col)
	if _sprite != null:
		_sprite.material = _water_mat


func get_build_id() -> String:
	return str(_meta.get("build", "normal"))


func get_cell_size() -> int:
	return _cell


func get_sit_seat_y() -> float:
	return float(_meta.get("sit_seat_y", 64.0))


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
	face_dir(DIRS[idx])


func face_dir(dir_name: String) -> void:
	if not (dir_name in DIRS) or current_dir == dir_name:
		return
	current_dir = dir_name
	_refresh()


func rotate_step(step: int) -> void:
	var idx: int = posmod(DIRS.find(current_dir) + step, DIRS.size())
	face_dir(DIRS[idx])


func has_action(action_name: String) -> bool:
	if not _ready_ok:
		return false
	var anims: Dictionary = _meta.get("animations", {}) as Dictionary
	return anims.has(action_name)


## `{"frames", "fps", "loop"}` of an action from anim_meta.json, or `{}` if missing.
func get_action_info(action_name: String) -> Dictionary:
	if not _ready_ok:
		return {}
	var anims: Dictionary = _meta.get("animations", {}) as Dictionary
	return anims.get(action_name, {}) as Dictionary


func hold_frame(action_name: String, frame_idx: int) -> void:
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
	if not _ready_ok or (current_action == action_name and not _frozen and _stop_frame < 0):
		return
	var anims: Dictionary = _meta["animations"] as Dictionary
	if not anims.has(action_name):
		return
	var was_frozen: bool = _frozen or _stop_frame >= 0
	_frozen = false
	_stop_frame = -1
	_loop_from_frame = -1
	var phase: float = 0.0
	var loco_pair: bool = (current_action == "walk" or current_action == "run") and (action_name == "walk" or action_name == "run")
	var swim_pair: bool = (current_action == "swim_idle" or current_action == "swim_move") and (action_name == "swim_idle" or action_name == "swim_move")
	if not was_frozen and (loco_pair or swim_pair):
		var old: Dictionary = anims[current_action] as Dictionary
		phase = (float(current_frame) + _clock * float(old["fps"])) / float(old["frames"])
	current_action = action_name
	var nxt: Dictionary = anims[current_action] as Dictionary
	var idx: float = phase * float(nxt["frames"])
	current_frame = mini(int(idx), int(nxt["frames"]) - 1)
	_clock = (idx - float(current_frame)) / float(nxt["fps"])
	_refresh()


func restart(action_name: String) -> void:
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
	if not _ready_ok or _frozen:
		return
	var anims: Dictionary = _meta["animations"] as Dictionary
	if not anims.has(current_action):
		return
	var info: Dictionary = anims[current_action] as Dictionary
	var fps: float = maxf(float(info["fps"]), 1.0)
	var total_frames: int = maxi(int(info["frames"]), 1)
	var duration: float = 1.0 / fps
	_clock += delta * playback_speed
	while _clock >= duration:
		_clock -= duration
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


static func _normalize_weapon_id(wid: String) -> String:
	var trimmed: String = wid.strip_edges()
	if trimmed == "sword":
		return "iron_sword"
	return trimmed


static func _ensure_weapon_anchors_loaded() -> void:
	if _weapon_anchors_loaded:
		return
	_weapon_anchors_loaded = true
	if not FileAccess.file_exists(WEAPON_ANCHORS_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(WEAPON_ANCHORS_PATH))
	if parsed is Dictionary:
		var root_d: Dictionary = parsed as Dictionary
		if root_d.has("dirs") and root_d["dirs"] is Dictionary:
			_weapon_anchors = root_d["dirs"] as Dictionary


static func _get_weapon_tex(wid: String, is_hand: bool) -> Texture2D:
	var cache: Dictionary = _weapon_hand_tex_cache if is_hand else _weapon_back_tex_cache
	if cache.has(wid):
		return cache[wid] as Texture2D
	var suffix: String = "hand_rot" if is_hand else "back"
	var path: String = "res://assets/rig/weapons/%s_%s.png" % [wid, suffix]
	if not ResourceLoader.exists(path):
		cache[wid] = null
		return null
	var tex: Texture2D = ResourceLoader.load(path) as Texture2D
	cache[wid] = tex
	return tex


func _lookup_weapon_anchor(dir_name: String, action_name: String, f_idx: int) -> Array:
	if not _weapon_anchors.has(dir_name):
		return []
	var dir_dict: Dictionary = _weapon_anchors[dir_name] as Dictionary
	var act_key: String = action_name
	if not dir_dict.has(act_key):
		act_key = "idle"
	if not dir_dict.has(act_key):
		return []
	var frames_arr: Array = dir_dict[act_key] as Array
	if frames_arr.is_empty():
		return []
	var clamped: int = clampi(f_idx, 0, frames_arr.size() - 1)
	var item: Variant = frames_arr[clamped]
	if item is Array:
		return item as Array
	return []


func _refresh() -> void:
	if not _ready_ok:
		return
	_refresh_body_sprite()
	_refresh_weapon()


func _refresh_body_sprite() -> void:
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
				var fname: String = "sheet.png" if s_id == 0 else ("water.png" if s_id == 2 else "combat.png")
				var tex: Texture2D = _get_atlas("res://assets/rig/%s/%s" % [skin, fname])
				if tex == null:
					return
				_cur_ox = ox
				_cur_oy = oy
				if _water_clip_enabled and _water_mat != null:
					_water_mat.set_shader_parameter(&"cell_ox", ox)
					_water_mat.set_shader_parameter(&"cell_oy", oy)
				_sprite.texture = tex
				_sprite.region_rect = Rect2(ax, ay, maxf(1.0, w), maxf(1.0, h))
				_sprite.position = Vector2(-float(_cell) * 0.5 + ox, -float(_cell) * 0.5 + oy)
				return
	_cur_ox = 0.0
	_cur_oy = 0.0
	if _water_clip_enabled and _water_mat != null:
		_water_mat.set_shader_parameter(&"cell_ox", 0.0)
		_water_mat.set_shader_parameter(&"cell_oy", 0.0)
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


func _refresh_weapon() -> void:
	if _weapon_sprite == null:
		return
	if not _ready_ok or weapon_id.is_empty() or (current_action in HIDDEN_WEAPON_ACTIONS):
		_weapon_sprite.visible = false
		_weapon_mode = "none"
		return
	_ensure_weapon_anchors_loaded()
	var anchor: Array = _lookup_weapon_anchor(current_dir, current_action, current_frame)
	if anchor.size() < 8:
		_weapon_sprite.visible = false
		_weapon_mode = "none"
		return
	var half_cell: float = float(_cell) * 0.5
	if current_action in HAND_ACTIONS:
		var hand_tex: Texture2D = _get_weapon_tex(weapon_id, true)
		if hand_tex == null:
			_weapon_sprite.visible = false
			_weapon_mode = "none"
			return
		var hx: float = float(anchor[3])
		var hy: float = float(anchor[4])
		var deg: float = float(anchor[6]) if weapon_id == "iron_spear" else float(anchor[5])
		var h_front: bool = int(anchor[7]) != 0
		var mirror_single_edge: bool = (weapon_id == "wood_axe") and (current_dir in ["W", "NW", "SW"])
		var rot_deg: float = -deg if mirror_single_edge else deg
		var step_idx: int = posmod(roundi(rot_deg / 15.0), 24)
		var col: int = step_idx % WEAPON_HAND_COLS
		@warning_ignore("integer_division")
		var row: int = step_idx / WEAPON_HAND_COLS
		_weapon_sprite.texture = hand_tex
		_weapon_sprite.region_rect = Rect2(
			float(col * WEAPON_HAND_CELL),
			float(row * WEAPON_HAND_CELL),
			float(WEAPON_HAND_CELL),
			float(WEAPON_HAND_CELL)
		)
		_weapon_sprite.flip_h = mirror_single_edge
		_weapon_sprite.position = Vector2(hx - half_cell, hy - half_cell)
		_weapon_sprite.z_index = 0
		_weapon_in_front = h_front
		move_child(_weapon_sprite, get_child_count() - 1 if h_front else 0)
		_weapon_sprite.visible = true
		_weapon_mode = "hand"
		return

	var back_tex: Texture2D = _get_weapon_tex(weapon_id, false)
	if back_tex == null:
		_weapon_sprite.visible = false
		_weapon_mode = "none"
		_weapon_in_front = false
		return
	var bx: float = float(anchor[0])
	var by: float = float(anchor[1])
	var b_front: bool = int(anchor[2]) != 0
	var spec: Array = BACK_DIR_SPEC.get(current_dir, [0, false]) as Array
	var dir_col: int = int(spec[0])
	var do_flip: bool = bool(spec[1])
	_weapon_sprite.texture = back_tex
	_weapon_sprite.region_rect = Rect2(
		float(dir_col * WEAPON_BACK_CELL),
		0.0,
		float(WEAPON_BACK_CELL),
		float(WEAPON_BACK_CELL)
	)
	_weapon_sprite.flip_h = do_flip
	_weapon_sprite.position = Vector2(bx - half_cell, by - half_cell)
	_weapon_sprite.z_index = 0
	_weapon_in_front = b_front
	move_child(_weapon_sprite, get_child_count() - 1 if b_front else 0)
	_weapon_sprite.visible = true
	_weapon_mode = "back"

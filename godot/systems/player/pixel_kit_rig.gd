class_name PixelKitRig
extends Node2D
## Komponen rig karakter reusable berbasis Pixel Rig Kit (88x88, 8 arah, baked lossless).
## Satu sistem untuk semua karakter (pengelana_v7, knight_v7_2, dst.) — cukup ganti `skin`.

signal action_finished(action_name: String)

const DIRS: Array[String] = ["S", "SW", "W", "NW", "N", "NE", "E", "SE"]
const SWIM_CLIP_SHADER: Shader = preload("res://systems/player/swim_water_clip.gdshader")
const WEAPON_ANCHORS_PATH: String = "res://assets/rig/weapons/hero_weapon_anchors.json"
const WEAPON_HAND_COLS: int = 6
const V2_GROUND_Y: float = 24.0
## Seberapa dalam badan V2 tenggelam saat berenang (px), urut DIRS. Arah depan lebih dangkal
## supaya wajah dan tangan yang mengarah ke kamera tetap di atas air.
const V2_SWIM_SINK: Array[float] = [8.0, 9.0, 10.0, 11.0, 11.0, 11.0, 10.0, 9.0]
## Nilai clip_cell_y saat seluruh badan sudah di atas air (dipakai Mantle saat naik ke tepi).
const WATER_CLIP_DRY_Y: float = 88.0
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
const HAND_ACTIONS: Array[String] = ["jab", "cross", "hook", "uppercut", "finisher", "chop", "windup"]
const V2_EXTRA_ACTIONS: Array[String] = ["bow_shoot", "staff_cast", "chop", "cross", "jab", "uppercut", "hurt", "die"]
const HIDDEN_WEAPON_ACTIONS: Array[String] = ["swim_idle", "swim_move", "climb_bank", "die"]
const MODULAR_V2_SCENE: PackedScene = preload("res://assets/rig_3d_v2/modular_character_v2.tscn")
const V2_ACTION_MOTION: Script = preload("res://assets/rig_3d_v2/v2_action_motion.gd")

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
	if skin_name == "hero_arka_v7":
		return Rect2(20.0, 6.0, 24.0, 24.0)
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
		_v2_look_dirty = true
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

@export var playback_speed: float = 1.0:
	set(v):
		if playback_speed == v:
			return
		playback_speed = v
		if _v2_visual != null and is_instance_valid(_v2_visual):
			_v2_visual.playback_speed = 0.0 if _frozen else playback_speed
@export var use_v2_visual: bool = false
## Tinggi lompatan sprite V2 dalam piksel (0 = menapak).
var v2_lift: float = 0.0
@export var v2_work_tool: String = "":
	set(v):
		if v2_work_tool == v:
			return
		v2_work_tool = v
		if is_node_ready():
			_sync_v2_visual()
## Senjata yang diayun dua tangan menggantikan cangkul pada pose farm_hoe ("" = cangkul biasa).
var v2_tool_weapon: String = "":
	set(v):
		if v2_tool_weapon == v:
			return
		v2_tool_weapon = v
		if is_node_ready():
			_sync_v2_visual()
## Nama node NPC: kunci outfit khusus di bagian "npcs" pada outfits.json (opsional).
@export var v2_outfit_key: String = "":
	set(v):
		if v2_outfit_key == v:
			return
		v2_outfit_key = v
		_v2_look_dirty = true
		if is_node_ready():
			_sync_v2_visual()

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
var _v2_start_frame: int = 0
var _v2_stop_frame: int = -1
var _v2_loop_from_frame: int = -1
var _sprite: Sprite2D = Sprite2D.new()
var _weapon_sprite: Sprite2D = Sprite2D.new()
var _weapon_mode: String = "none"
var _weapon_in_front: bool = false
var _base_material: Material = null
var _water_mat: ShaderMaterial = null
var _water_clip_enabled: bool = false
var _water_clip_y: float = 88.0
var _water_foam: Color = Color.WHITE
var _water_tint: Color = Color.WHITE
var _cur_ox: float = 0.0
var _cur_oy: float = 0.0
var _v2_visual: ModularCharacterV2 = null
## Busana eksplisit (pemain); null = ikuti tabel outfit skin/NPC.
var _v2_appearance: CharacterAppearance = null
var _v2_look_dirty: bool = true
var _v2_cached_held: String = "none"
var _v2_cached_weapon_color: String = ""
var _v2_cached_body_type: String = "normal"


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
	if use_v2_visual:
		set_process(false)
		_v2_visual = MODULAR_V2_SCENE.instantiate() as ModularCharacterV2
		if _v2_visual != null:
			# PixelKit root sudah berada di -28 px; V2 perlu turun ke ground anchor actor.
			_v2_visual.position = Vector2(0.0, V2_GROUND_Y)
			_v2_visual.visible = true
			_v2_visual.skip_foot_shadow = true
			_v2_visual.defer_initial_refresh = true
			add_child(_v2_visual)
	_load_skin(skin)
	_sync_v2_visual()


func set_skin(skin_name: String) -> void:
	skin = skin_name


func set_weapon(wid: String) -> void:
	weapon_id = wid
	_sync_v2_visual()


## Pakai busana tertentu (pemain: pakaian tersimpan + zirah terpasang). null = kembali ke tabel outfit.
func set_appearance(look: CharacterAppearance) -> void:
	if look == _v2_appearance or (look != null and look.same_as(_v2_appearance)):
		return
	_v2_appearance = look.copy() if look != null else null
	_v2_look_dirty = true
	_sync_v2_visual()


func get_v2_visual() -> ModularCharacterV2:
	return _v2_visual


func is_v2_action_finished() -> bool:
	if _v2_visual != null and is_instance_valid(_v2_visual):
		return _v2_visual.is_action_finished()
	return false


func get_v2_current_frame() -> int:
	if use_v2_visual and _v2_visual != null and is_instance_valid(_v2_visual):
		return _v2_visual.current_frame_index()
	return current_frame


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
	_water_foam = foam_col
	_water_tint = tint_col
	_sync_v2_water()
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
	if _v2_visual != null and is_instance_valid(_v2_visual):
		var bt: String = _v2_visual.body_type
		if bt in ["slim", "athletic", "child", "heavy", "hulking"]:
			return bt
	return str(_meta.get("build", "normal"))


func get_cell_size() -> int:
	return _cell


func get_sit_seat_y() -> float:
	return float(_meta.get("sit_seat_y", 64.0))


func get_visual_height() -> float:
	if _v2_visual != null and is_instance_valid(_v2_visual):
		match _v2_visual.body_type:
			"child":
				return 30.0
			"slim":
				return 36.0
			"athletic":
				return 39.5
			"heavy":
				return 41.5
			"hulking":
				return 45.0
			_:
				return 38.0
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
	_sync_v2_visual()


func rotate_step(step: int) -> void:
	var idx: int = posmod(DIRS.find(current_dir) + step, DIRS.size())
	face_dir(DIRS[idx])


## Pose V2 yang diputar langsung oleh ModularCharacterV2 (termasuk jurus Rantai Jurus).
func _is_v2_pose(action_name: String) -> bool:
	return V2_ACTION_MOTION.POSES.has(action_name) or V2_ACTION_MOTION.Combo.has(action_name) or V2_ACTION_MOTION.Activity.CLIPS.has(action_name)


## Angkat sprite V2 (px) tanpa memindahkan bayangan aktor — dipakai lompatan jurus.
func set_v2_lift(px: float) -> void:
	v2_lift = px
	_sync_v2_water()


func has_action(action_name: String) -> bool:
	if use_v2_visual and (action_name in ["idle", "walk", "run"] or HAND_ACTIONS.has(action_name) or V2_EXTRA_ACTIONS.has(action_name) or _is_v2_pose(action_name)):
		return true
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
	if use_v2_visual and has_action(action_name) and (not _ready_ok or not (_meta.get("animations", {}) as Dictionary).has(action_name)):
		var clamped_v2: int = maxi(0, frame_idx)
		if _frozen and current_action == action_name and current_frame == clamped_v2:
			return
		current_action = action_name
		current_frame = clamped_v2
		_clock = 0.0
		_frozen = true
		_stop_frame = -1
		_loop_from_frame = -1
		_v2_start_frame = 0
		_v2_stop_frame = -1
		_v2_loop_from_frame = -1
		_sync_v2_visual(true)
		return
	if not _ready_ok:
		return
	var anims: Dictionary = _meta["animations"] as Dictionary
	if not anims.has(action_name):
		return
	var total_f: int = maxi(int((anims[action_name] as Dictionary)["frames"]), 1)
	var clamped_f: int = clampi(frame_idx, 0, total_f - 1)
	if _frozen and current_action == action_name and current_frame == clamped_f:
		return
	current_action = action_name
	current_frame = clamped_f
	_clock = 0.0
	_frozen = true
	_stop_frame = -1
	_loop_from_frame = -1
	_v2_start_frame = 0
	_v2_stop_frame = -1
	_v2_loop_from_frame = -1
	_refresh()
	_sync_v2_visual(true)


func play_until(action_name: String, stop_frame: int, loop_from_frame: int = -1) -> void:
	if use_v2_visual and has_action(action_name) and (not _ready_ok or not (_meta.get("animations", {}) as Dictionary).has(action_name)):
		if current_action == action_name and _stop_frame == stop_frame and _loop_from_frame == loop_from_frame and not _frozen:
			return
		current_action = action_name
		current_frame = 0
		_clock = 0.0
		_frozen = false
		_stop_frame = stop_frame
		_loop_from_frame = loop_from_frame
		var v2_anim_only: String = _v2_action_name()
		_v2_start_frame = 0
		_v2_stop_frame = _map_frame_to_v2(action_name, stop_frame, v2_anim_only, false)
		_v2_loop_from_frame = mini(_v2_stop_frame, _map_frame_to_v2(action_name, loop_from_frame, v2_anim_only, true)) if (loop_from_frame >= 0 and _v2_stop_frame >= 0) else -1
		_sync_v2_visual(true)
		return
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
	if use_v2_visual:
		var v2_anim: String = _v2_action_name()
		_v2_start_frame = 0
		_v2_stop_frame = _map_frame_to_v2(action_name, clamped_stop, v2_anim, false)
		_v2_loop_from_frame = mini(_v2_stop_frame, _map_frame_to_v2(action_name, clamped_loop, v2_anim, true)) if (clamped_loop >= 0 and _v2_stop_frame >= 0) else -1
		_sync_v2_visual(true)


func play_from_frame(action_name: String, start_frame: int) -> void:
	if use_v2_visual and has_action(action_name) and (not _ready_ok or not (_meta.get("animations", {}) as Dictionary).has(action_name)):
		current_action = action_name
		current_frame = maxi(0, start_frame)
		_clock = 0.0
		_frozen = false
		_stop_frame = -1
		_loop_from_frame = -1
		var v2_anim_only: String = _v2_action_name()
		_v2_start_frame = _map_frame_to_v2(action_name, start_frame, v2_anim_only, true)
		_v2_stop_frame = -1
		_v2_loop_from_frame = -1
		_sync_v2_visual(true)
		return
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
	if use_v2_visual:
		var v2_anim: String = _v2_action_name()
		_v2_start_frame = _map_frame_to_v2(action_name, current_frame, v2_anim, true)
		_v2_stop_frame = -1
		_v2_loop_from_frame = -1
		_sync_v2_visual(true)


func play(action_name: String) -> void:
	if use_v2_visual and has_action(action_name) and (not _ready_ok or not (_meta.get("animations", {}) as Dictionary).has(action_name)):
		if current_action == action_name and not _frozen and _stop_frame < 0 and _v2_stop_frame < 0 and _v2_start_frame == 0:
			return
		current_action = action_name
		current_frame = 0
		_clock = 0.0
		_frozen = false
		_stop_frame = -1
		_loop_from_frame = -1
		_v2_start_frame = 0
		_v2_stop_frame = -1
		_v2_loop_from_frame = -1
		_sync_v2_visual(true)
		return
	if not _ready_ok or (current_action == action_name and not _frozen and _stop_frame < 0 and _v2_stop_frame < 0 and _v2_start_frame == 0):
		return
	var anims: Dictionary = _meta["animations"] as Dictionary
	if not anims.has(action_name):
		return
	var was_frozen: bool = _frozen or _stop_frame >= 0 or _v2_stop_frame >= 0 or _v2_start_frame > 0
	_frozen = false
	_stop_frame = -1
	_loop_from_frame = -1
	_v2_start_frame = 0
	_v2_stop_frame = -1
	_v2_loop_from_frame = -1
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
	_sync_v2_visual()


func restart(action_name: String) -> void:
	if use_v2_visual and has_action(action_name) and (not _ready_ok or not (_meta.get("animations", {}) as Dictionary).has(action_name)):
		current_action = action_name
		current_frame = 0
		_clock = 0.0
		_frozen = false
		_stop_frame = -1
		_loop_from_frame = -1
		_v2_start_frame = 0
		_v2_stop_frame = -1
		_v2_loop_from_frame = -1
		_sync_v2_visual(true)
		return
	if not _ready_ok:
		return
	var anims: Dictionary = _meta["animations"] as Dictionary
	if not anims.has(action_name):
		return
	_frozen = false
	_stop_frame = -1
	_loop_from_frame = -1
	_v2_start_frame = 0
	_v2_stop_frame = -1
	_v2_loop_from_frame = -1
	current_action = action_name
	current_frame = 0
	_clock = 0.0
	_refresh()
	_sync_v2_visual(true)


## Mainkan pose kerja dua tangan dengan senjata weapon_id, mulai dari frame tertentu.
func swing_tool(pose: String, weapon_id_held: String, start_frame: int) -> void:
	v2_tool_weapon = weapon_id_held
	restart(pose)
	if _v2_visual != null and is_instance_valid(_v2_visual):
		_v2_visual.play_anim_variant(pose, _v2_dir_index(), start_frame)


func _v2_dir_index() -> int:
	return maxi(0, DIRS.find(current_dir))


func _v2_action_name() -> String:
	if _is_v2_pose(current_action):
		return current_action
	match current_action:
		"idle", "walk", "run", "attack", "roll", "cast", "hurt", "die":
			return current_action
		"chop":
			if v2_work_tool == "hoe": return "farm_hoe"
			if v2_work_tool == "broom": return "sweep"
			if v2_work_tool == "hammer": return "hammer"
			if _frozen: return "interact"
			return "attack"
		"bow_shoot": return "cast"
		"staff_cast": return "cast"
		"kneel", "sit": return "sit_idle"
		"jab": return "jab"
		"cross": return "cross"
		"hook": return "hook"
		"uppercut": return "uppercut"
		"finisher": return "finisher"
		"windup": return "attack"
		_: return "idle"


func _v2_weapon_name() -> String:
	if weapon_id.is_empty() or weapon_id == "none":
		if _v2_look_dirty:
			return str(V2ItemCatalog.outfit_config(skin, v2_outfit_key).get("held", "none"))
		return _v2_cached_held
	if weapon_id.contains("spear"): return "iron_spear"
	if weapon_id.contains("hammer"): return "iron_hammer"
	if weapon_id.contains("axe"): return "battle_axe"
	if weapon_id.contains("academy_staff") or weapon_id.contains("archmage_staff") or weapon_id.contains("archstaff"): return "archstaff"
	if weapon_id.contains("staff"): return "staff"
	if weapon_id.contains("greatsword"): return "greatsword"
	if weapon_id.contains("bow"): return "bow"
	if weapon_id.contains("katana"): return "steel_sword"
	if weapon_id.contains("sword"): return "iron_sword"
	return "none"


func _v2_look() -> CharacterAppearance:
	if _v2_appearance != null:
		return _v2_appearance
	return _v2_look_from_cfg(V2ItemCatalog.outfit_config(skin, v2_outfit_key))


func _v2_look_from_cfg(cfg: Dictionary) -> CharacterAppearance:
	if _v2_appearance != null:
		return _v2_appearance
	var effective_cfg: Dictionary = cfg if not cfg.is_empty() else V2ItemCatalog.preset(_v2_preset())
	return CharacterAppearance.from_config(effective_cfg)


## Cadangan untuk skin yang belum terdaftar di outfits.json: tebak dari nama skin.
func _v2_preset() -> String:
	var low: String = skin.to_lower()
	if low.contains("guard") or low.contains("knight"):
		return "knight_armor"
	if low.contains("mage") or low.contains("elder") or low.contains("priest"):
		return "mage_robe"
	if low.contains("lina") or low.contains("villager_f") or low.contains("girl"):
		return "ranger_leather"
	if low.contains("hero") or low.contains("arka") or low.contains("mc"):
		return "arka_tunic"
	if low.contains("farmer") or low.contains("folk_f") or low.contains("matron") or low.contains("healer"):
		return "ranger_leather"
	if low.contains("smith") or low.contains("brute") or low.contains("heavy") or low.contains("brawler"):
		return "knight_armor"
	return "arka_tunic" if absi(skin.hash()) % 2 == 0 else "ranger_leather"


## Petakan indeks frame legacy (12-16 frame) secara proporsional & tepat ke indeks frame klip V2 aktual.
func _map_frame_to_v2(action_name: String, legacy_frame: int, v2_anim: String, is_start: bool) -> int:
	if legacy_frame < 0:
		return -1
	if _v2_visual == null or not is_instance_valid(_v2_visual):
		return maxi(0, legacy_frame)
	var v2_count: int = maxi(1, _v2_visual.anim_frame_count(v2_anim))
	# Charge pemain ("windup") dipetakan ke fase ancang-ancang "attack" (0..2), bukan ayunan penuh.
	if action_name == "windup" and v2_anim == "attack":
		return clampi(1 if is_start else 2, 0, v2_count - 1)
	var anims: Dictionary = _meta.get("animations", {}) as Dictionary
	var has_legacy: bool = _ready_ok and anims.has(action_name)
	if not has_legacy and _is_v2_pose(action_name):
		if action_name == "angry_stomp":
			# Frame 3 = puncak kaki terangkat, frame 4 = hentakan tanah.
			if not is_start and legacy_frame >= 4:
				return clampi(3, 0, v2_count - 1)
			if is_start and legacy_frame == 5:
				return clampi(4, 0, v2_count - 1)
		elif action_name == "cast":
			# Frame 3 = puncak angkat tangan/tongkat, frame 4 = rilis.
			if not is_start and legacy_frame == 4:
				return clampi(3, 0, v2_count - 1)
			if is_start and legacy_frame == 5:
				return clampi(4, 0, v2_count - 1)
		return clampi(legacy_frame, 0, v2_count - 1)
	var legacy_total: int = 0
	if has_legacy:
		legacy_total = maxi(1, int((anims[action_name] as Dictionary).get("frames", 0)))
	else:
		match action_name:
			"bow_shoot", "staff_cast", "chop", "uppercut":
				legacy_total = 16
			"cross":
				legacy_total = 15
			"jab":
				legacy_total = 12
			"windup":
				legacy_total = 10
			_:
				legacy_total = v2_count
	if legacy_total == v2_count:
		return clampi(legacy_frame, 0, v2_count - 1)
	var scaled: float = (float(legacy_frame) / float(legacy_total)) * float(v2_count)
	var mapped: int = roundi(scaled) if is_start else int(floorf(scaled))
	return clampi(mapped, 0, v2_count - 1)


func _sync_v2_visual(force_restart: bool = false) -> void:
	if _v2_visual == null or not is_instance_valid(_v2_visual):
		return
	var anim: String = _v2_action_name()
	_v2_visual.face_variant = "arka_ref" if skin == "hero_arka_v7" else ""
	_v2_visual.playback_speed = 0.0 if _frozen else playback_speed
	if _v2_look_dirty:
		_v2_look_dirty = false
		var cfg: Dictionary = V2ItemCatalog.outfit_config(skin, v2_outfit_key)
		_v2_cached_held = str(cfg.get("held", "none"))
		var bt: String = str(cfg.get("body_type", "normal"))
		_v2_cached_body_type = bt if V2ItemCatalog.VALID_BODY_TYPES.has(bt) else "normal"
		_v2_cached_weapon_color = str(cfg.get("weapon_color", ""))
		_v2_visual.body_type = _v2_cached_body_type
		var wpn_init: String = _v2_weapon_name()
		if weapon_id.is_empty() or weapon_id == "none":
			if _v2_cached_weapon_color != "" and V2ItemCatalog.has_palette(_v2_cached_weapon_color):
				_v2_visual.weapon_color = _v2_cached_weapon_color
			elif wpn_init == "greatsword":
				_v2_visual.weapon_color = "steel"
			elif wpn_init == "bow":
				_v2_visual.weapon_color = "bow_yew_wood" if V2ItemCatalog.has_palette("bow_yew_wood") else "brown"
			elif wpn_init == "archstaff":
				_v2_visual.weapon_color = "staff_academy_crystal" if V2ItemCatalog.has_palette("staff_academy_crystal") else "mage_crystal"
		_v2_visual.apply_appearance(_v2_look_from_cfg(cfg))
	var wpn_name: String = _v2_weapon_name()
	if weapon_id.contains("royal_greatsword"):
		var target_wc: String = "greatsword_gold" if V2ItemCatalog.has_palette("greatsword_gold") else "steel"
		if _v2_visual.weapon_color != target_wc:
			_v2_visual.weapon_color = target_wc
	elif weapon_id.contains("greatsword"):
		if _v2_visual.weapon_color != "steel":
			_v2_visual.weapon_color = "steel"
	elif weapon_id.contains("wind_longbow"):
		var target_bow_wc: String = "bow_wind_lumina" if V2ItemCatalog.has_palette("bow_wind_lumina") else "steel"
		if _v2_visual.weapon_color != target_bow_wc:
			_v2_visual.weapon_color = target_bow_wc
	elif weapon_id.contains("bow"):
		var target_yew_wc: String = "bow_yew_wood" if V2ItemCatalog.has_palette("bow_yew_wood") else "brown"
		if _v2_visual.weapon_color != target_yew_wc:
			_v2_visual.weapon_color = target_yew_wc
	elif weapon_id.contains("archmage_staff"):
		var target_arch_wc: String = "staff_lumina_star" if V2ItemCatalog.has_palette("staff_lumina_star") else "mage_crystal"
		if _v2_visual.weapon_color != target_arch_wc:
			_v2_visual.weapon_color = target_arch_wc
	elif weapon_id.contains("academy_staff") or weapon_id.contains("archstaff"):
		var target_acad_wc: String = "staff_academy_crystal" if V2ItemCatalog.has_palette("staff_academy_crystal") else "mage_crystal"
		if _v2_visual.weapon_color != target_acad_wc:
			_v2_visual.weapon_color = target_acad_wc
	_v2_visual.set_weapon(wpn_name)
	_v2_visual.tool_weapon = v2_tool_weapon
	var is_work_prop_anim: bool = anim in ["hammer", "farm_hoe", "sweep", "use_item"]
	var target_prop: String = "auto"
	if v2_work_tool == "none":
		target_prop = "none"
	elif is_work_prop_anim and v2_work_tool in ["hammer", "hoe", "broom", "potion"]:
		target_prop = v2_work_tool
	if _v2_visual.prop_style != target_prop:
		_v2_visual.prop_style = target_prop
	if _frozen:
		var hold_f: int = 3 if (current_action == "chop" and anim == "interact") else _map_frame_to_v2(current_action, current_frame, anim, false)
		_v2_visual.play_anim_range(anim, _v2_dir_index(), hold_f, hold_f, force_restart)
	elif _v2_stop_frame >= 0 or _v2_start_frame > 0:
		_v2_visual.play_anim_range(anim, _v2_dir_index(), _v2_start_frame, _v2_stop_frame, force_restart, _v2_loop_from_frame)
	elif current_action == "jab" or current_action == "cross" or current_action == "uppercut":
		_v2_visual.play_anim(anim, _v2_dir_index(), force_restart)
	elif current_action == "hook":
		_v2_visual.play_anim_variant(anim, _v2_dir_index(), 3, force_restart)
	elif current_action == "finisher":
		_v2_visual.play_anim_variant(anim, _v2_dir_index(), 4, force_restart)
	else:
		_v2_visual.play_anim(anim, _v2_dir_index(), force_restart)
	if _v2_visual.defer_initial_refresh:
		_v2_visual.commit_initial_refresh()
	_sync_v2_water()


## Garis air tetap di satu tinggi; badannya yang turun ke air, lalu naik lagi saat memanjat tepi.
func _sync_v2_water() -> void:
	if _v2_visual == null or not is_instance_valid(_v2_visual):
		return
	if not _water_clip_enabled:
		_v2_visual.position = Vector2(0.0, V2_GROUND_Y - roundf(v2_lift))
		_v2_visual.set_water_clip(false)
		return
	var depth: float = clampf(inverse_lerp(WATER_CLIP_DRY_Y, get_swim_water_y(), _water_clip_y), 0.0, 1.0)
	var body_y: float = V2_GROUND_Y + roundf(V2_SWIM_SINK[_v2_dir_index()] * depth)
	_v2_visual.position = Vector2(0.0, body_y)
	var water_y: float = roundf(_water_clip_y - float(_cell) * 0.5 - body_y)
	_v2_visual.set_water_clip(true, water_y, _water_foam, _water_tint)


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
	_v2_start_frame = 0
	_v2_stop_frame = -1
	_v2_loop_from_frame = -1
	_ready_ok = true
	_refresh()


func _process(delta: float) -> void:
	if use_v2_visual:
		return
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
		# Pose yang hanya ada di V2 tidak punya lembar lama.
		_tex_cache[path] = ResourceLoader.load(path) if ResourceLoader.exists(path) else null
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
	if use_v2_visual:
		# V2 menggambar badan dan senjata sendiri. Jangan membaca atlas renderer
		# lama hanya untuk menyembunyikannya kembali pada setiap frame.
		_sprite.visible = false
		_weapon_sprite.visible = false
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

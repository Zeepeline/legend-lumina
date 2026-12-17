@tool
class_name ModularCharacterV2
extends Node2D
const Activity = preload("res://assets/rig_3d_v2/gerak/klip.gd")
const ActionMotion = preload("res://assets/rig_3d_v2/v2_action_motion.gd")
const ComboVfx = preload("res://systems/combat/weapon_combo_vfx.gd")
var use_weapon_attack_vfx: bool = false
var _combo_vfx: Node2D = null
## Komponen Karakter Modular V2 (Terpisah di res://assets/rig_3d_v2/)
## Menumpuk layer pakaian modular + senjata asli pemilik (res://assets/rig/weapons/*_hand_rot.png)
## dengan overlay kepalan jari menggenggam (HandGripOverlay, z_index=6) agar tangan benar-benar mencengkeram gagang!
## Urutan Z:
##   WeaponBack (-2) -> HairBack (-1) -> BaseBody (0) -> Boots (1) -> Bottom (2) -> Top (3)
##   -> HairFront (4) -> WeaponFront (5) -> HandGripOverlay (6)

const BASE_DIR: String     = "res://assets/rig_3d_v2/"
const LAYERS_DIR: String   = "res://assets/rig_3d_v2/layers/"
const WEAPONS_DIR: String  = "res://assets/rig/weapons/"
const ANCHORS_PATH: String = "res://assets/rig_3d_v2/v2_hand_anchors.json"
## Data bersama hanya dibaca; tidak perlu parse/copy JSON untuk setiap tamu/NPC.
static var _shared_anchors: Dictionary = {}
static var _anchors_loaded: bool = false
static var _anchors_modified: int = -1
const MAX_SHARED_TEX_CACHE: int = 320
const BASE_SPEAR_ANGLES: PackedFloat32Array = [15.0, 330.0, 330.0, 330.0, 345.0, 30.0, 30.0, 15.0]
const BASE_BLADE_ANGLES: PackedFloat32Array = [135.0, 225.0, 255.0, 300.0, 225.0, 45.0, 105.0, 135.0]
static var _shared_tex_cache: Dictionary = {}
static var _exists_cache: Dictionary = {}
static var _shared_support_cache: Dictionary = {}
static var _shared_palette_mats: Dictionary = {}
static var _shared_body_mats: Dictionary = {}
static var _shared_foot_shadow_tex: ImageTexture = null


static func clear_shared_cache() -> void:
	_shared_tex_cache.clear()
	_exists_cache.clear()
	_shared_support_cache.clear()
	_shared_palette_mats.clear()
	_shared_body_mats.clear()
	_shared_foot_shadow_tex = null


static func _cached_exists(path: String) -> bool:
	if path.is_empty():
		return false
	if _exists_cache.has(path):
		return bool(_exists_cache[path])
	var ok: bool = ResourceLoader.exists(path)
	_exists_cache[path] = ok
	return ok


static func _evict_shared_tex_cache() -> void:
	var keys: Array = _shared_tex_cache.keys()
	var drop_n: int = mini(64, keys.size())
	for i: int in range(drop_n):
		_shared_tex_cache.erase(keys[i])


static func _get_shared_palette_material(pal_name: String) -> ShaderMaterial:
	var pal: Array = V2ItemCatalog.palette(pal_name)
	if pal.size() < 5:
		return null
	var key: String = pal_name if V2ItemCatalog.has_palette(pal_name) else V2ItemCatalog.FALLBACK_PALETTE
	if _shared_palette_mats.has(key):
		return _shared_palette_mats[key] as ShaderMaterial
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = RECOLOR_SHADER
	_write_palette_uniforms(mat, pal)
	mat.set_shader_parameter(&"water_on", false)
	_shared_palette_mats[key] = mat
	return mat


static func _write_palette_uniforms(mat: ShaderMaterial, pal: Array) -> void:
	var col_sh: Color = pal[2] as Color
	var col_ol: Color = V2ItemCatalog.outline_color(col_sh)
	mat.set_shader_parameter(&"col_hi",      pal[0] as Color)
	mat.set_shader_parameter(&"col_mid",     pal[1] as Color)
	mat.set_shader_parameter(&"col_sh",      col_sh)
	mat.set_shader_parameter(&"col_trim_hi", pal[3] as Color)
	mat.set_shader_parameter(&"col_trim_sh", pal[4] as Color)
	mat.set_shader_parameter(&"col_outline", col_ol)


static func _get_shared_body_material(skin_id: String, eye_id: String) -> ShaderMaterial:
	var key: String = skin_id + "|" + eye_id
	if _shared_body_mats.has(key):
		return _shared_body_mats[key] as ShaderMaterial
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = RECOLOR_SHADER
	mat.set_shader_parameter(&"recolor", false)
	mat.set_shader_parameter(&"skin_tint", V2ItemCatalog.skin_tint(skin_id))
	mat.set_shader_parameter(&"eye_color", V2ItemCatalog.eye_color(eye_id))
	mat.set_shader_parameter(&"water_on", false)
	_shared_body_mats[key] = mat
	return mat
const FIST_PATH: String    = "res://assets/rig_3d_v2/v2_hand_grip_fist.png"
const PROPS_DIR: String    = "res://assets/rig_3d_v2/props/"
const PROP_STYLES: PackedStringArray = ["hammer", "hoe", "broom", "potion"]
const WORK_PROP_ANIMS: Dictionary = {
	"hammer": "hammer",
	"farm_hoe": "hoe",
	"sweep": "broom",
	"use_item": "potion",
}
const HIDE_WEAPON_EXPR_ANIMS: PackedStringArray = [
	"pray", "stretch", "scratch_head", "clap", "wave", "bow",
	"sit_idle", "cry", "sad", "dance", "cheer",
]
const NEUTRAL_WEAPON_ANIMS: PackedStringArray = [
	"idle", "walk", "run", "look_around", "think", "talk",
	"nod", "point", "shrug", "tap_foot", "laugh", "angry_stomp",
]
const LAYERED_WEAPONS: PackedStringArray = ["greatsword", "bow", "archstaff", "staff"]
const ACTIVITY_FALLBACK_ANIMS: Dictionary = {
	"harian_napas": "idle",
	"harian_henti": "idle",
	"harian_rem": "idle",
	"jelajah_rem": "idle",
	"harian_tengok": "look_around",
	"harian_regang": "stretch",
	"santai_regang": "stretch",
	"harian_garuk": "scratch_head",
	"harian_mulai": "walk",
	"harian_jalan": "walk",
	"jelajah_senyap": "walk",
	"jelajah_titi": "walk",
	"jelajah_pagar": "roll",
	"jelajah_dinding": "push",
	"jelajah_tepi": "push",
	"jelajah_darat": "roll",
	"jelajah_putar": "run",
	"harian_pacu": "run",
	"harian_lari": "run",
	"santai_bangku": "sit_idle",
	"santai_dermaga": "sit_idle",
	"santai_sila": "sit_idle",
	"santai_hangat": "sit_idle",
	"santai_suling": "sit_idle",
	"santai_baca": "think",
	"santai_rebah": "sleep",
	"kerja_bicara": "talk",
	"kerja_tambang": "hammer",
	"kerja_tebang": "hammer",
	"kerja2_cangkul": "farm_hoe",
	"kerja2_masak": "interact",
	"kerja2_buka": "interact",
	"kerja2_makan": "use_item",
	"kerja2_minum": "use_item",
	"kerja_ambil": "pickup",
	"kerja2_tanam": "pickup",
	"kerja2_panen": "pickup",
	"kerja_siram": "pickup",
	"kerja2_bawa": "pickup",
	"kerja_pancing": "interact",
}
const ATTACK_VARIANTS: Dictionary = {
	"hook": [3, 4, 5, 7],
	"finisher": [4, 5, 6, 7],
}
# Ayunan senjata tidak boleh memakai sudut pukulan tangan kosong. Nilai ini
# adalah offset sudut per frame serangan (0 = guard, 3-4 = impact), sehingga
# gagang tetap berada di tangan sementara bilah mengikuti busur tebas/tusuk.
const WEAPON_ATTACK_SWINGS: Dictionary = {
	"blade": {
		"attack": [0.0, -50.0, -25.0, 80.0, 105.0, 55.0, 15.0, 0.0],
		"jab": [0.0, -20.0, 45.0, 95.0, 45.0, 10.0, 0.0, 0.0],
		"cross": [0.0, -15.0, 30.0, 110.0, 85.0, 20.0, 0.0, 0.0],
		"hook": [0.0, -40.0, 20.0, 110.0, 140.0, 60.0, 15.0, 0.0],
		"uppercut": [0.0, -35.0, -10.0, 35.0, 90.0, 55.0, 10.0, 0.0],
		"finisher": [0.0, -55.0, 20.0, 120.0, 155.0, 70.0, 15.0, 0.0],
	},
	"axe": {
		"attack": [0.0, -65.0, -35.0, 105.0, 145.0, 75.0, 20.0, 0.0],
		"jab": [0.0, -25.0, 30.0, 80.0, 35.0, 5.0, 0.0, 0.0],
		"cross": [0.0, -20.0, 25.0, 125.0, 105.0, 25.0, 0.0, 0.0],
		"hook": [0.0, -55.0, 25.0, 135.0, 170.0, 85.0, 20.0, 0.0],
		"uppercut": [0.0, -45.0, -5.0, 45.0, 110.0, 65.0, 10.0, 0.0],
		"finisher": [0.0, -75.0, 30.0, 145.0, 180.0, 90.0, 20.0, 0.0],
	},
	"spear": {
		"attack": [0.0, -15.0, -30.0, -55.0, -65.0, -35.0, -10.0, 0.0],
		"jab": [0.0, -15.0, -55.0, -75.0, -85.0, -50.0, -15.0, 0.0],
		"cross": [0.0, -10.0, -40.0, -70.0, -80.0, -45.0, -10.0, 0.0],
		"hook": [0.0, -20.0, -45.0, -70.0, -80.0, -40.0, -10.0, 0.0],
		"uppercut": [0.0, -10.0, -25.0, -45.0, -55.0, -30.0, -8.0, 0.0],
		"finisher": [0.0, -25.0, -55.0, -80.0, -95.0, -50.0, -10.0, 0.0],
	},
}
const RECOLOR_SHADER: Shader = preload("res://assets/rig_3d_v2/modular_recolor_v2.gdshader")

const REAL_WEAPONS: PackedStringArray = [
	"starter_sword", "iron_sword", "steel_sword", "crystal_sword",
	"iron_spear", "battle_axe", "wood_axe", "iron_hammer",
]

# Palet, preset outfit, dan daftar item dibaca dari data: lihat items/palettes.json,
# items/outfit_presets.json, dan items/defs/*.tres (V2ItemCatalog).
const ITEM_SLOTS: PackedStringArray = ["hair", "top", "bottom", "boots"]

# Jurus Arka V3 asli (eksperimen/arka_v32 + arka_v33): atlas tubuh utuh 80x80
# (titik kaki 40,59) plus efek depan/belakang 104x96 di ruang panggung, dengan
# titik awal tubuh di (52,73). Hanya untuk Arka berbusana bawaan; busana lain
# memakai bake lapisan V2.
const V3_JURUS_DIR: String = "res://assets/rig_3d_v2/v3_jurus/"
const V3_VFX_OFFSET: Vector2 = Vector2(0.0, -25.0)
const GREATSWORD_RAGAM_SCALE: Vector2 = Vector2(1.24, 1.24)

## Pratinjau klip baru; integrasi gameplay perlu menyamakan jendela damage.
@export var use_weapon_attack_clips: bool = false

@export_enum("normal", "athletic", "slim", "child", "heavy", "hulking") var body_type: String = "normal":
	set(v):
		if body_type == v:
			return
		body_type = v
		_apply_body_type_scale()
		_refresh_textures()

## Wajah khusus pemain; atlas badan umum tetap dipakai NPC lain.
var face_variant: String = "":
	set(v):
		if face_variant == v:
			return
		face_variant = v
		_refresh_textures()

@export var hair_style: String = "spiky":
	set(v):
		if hair_style == v:
			return
		hair_style = v
		_refresh_textures()
@export var hair_color: String = "dark_brown":
	set(v):
		if hair_color == v:
			return
		hair_color = v
		_refresh_colors()

@export var top_style: String = "tunic":
	set(v):
		if top_style == v:
			return
		top_style = v
		_refresh_textures()
@export var top_color: String = "forest":
	set(v):
		if top_color == v:
			return
		top_color = v
		_refresh_colors()

@export var bottom_style: String = "pants":
	set(v):
		if bottom_style == v:
			return
		bottom_style = v
		_refresh_textures()
@export var bottom_color: String = "brown":
	set(v):
		if bottom_color == v:
			return
		bottom_color = v
		_refresh_colors()

@export var boots_style: String = "boots":
	set(v):
		if boots_style == v:
			return
		boots_style = v
		_refresh_textures()
@export var boots_color: String = "dark_leather":
	set(v):
		if boots_color == v:
			return
		boots_color = v
		_refresh_colors()

@export_enum("none", "starter_sword", "iron_sword", "steel_sword", "crystal_sword", "iron_spear", "battle_axe", "wood_axe", "iron_hammer", "staff", "greatsword", "bow", "archstaff") var weapon_style: String = "iron_sword":
	set(v):
		if weapon_style == v:
			return
		weapon_style = v
		_refresh_textures()
@export var weapon_color: String = "mage_crystal":
	set(v):
		if weapon_color == v:
			return
		weapon_color = v
		_refresh_colors()

@export_range(0.1, 3.0) var playback_speed: float = 1.0

## Properti tangan sebagai sprite terpisah. "auto" = sesuai gerakan (palu/cangkul/sapu/ramuan).
@export_enum("auto", "none", "hammer", "hoe", "broom", "potion") var prop_style: String = "auto":
	set(v):
		if prop_style == v:
			return
		prop_style = v
		_refresh_textures()

## Senjata yang digenggam dua tangan menggantikan cangkul (dipakai saat menebang pohon).
var tool_weapon: String = "":
	set(v):
		if tool_weapon == v:
			return
		tool_weapon = v
		_refresh_textures()

@export_enum("idle", "walk", "run", "attack", "jab", "cross", "hook", "uppercut", "finisher", "roll", "cast", "hurt", "die", "pickup", "use_item", "interact", "sit_down", "stand_up", "wave", "bow", "nod", "shrug", "point", "clap", "cheer", "talk", "laugh", "scratch_head", "look_around", "think", "tap_foot", "sad", "cry", "angry_stomp", "stretch", "dance", "hammer", "farm_hoe", "sweep", "push", "sit_idle", "pray", "lie_down", "sleep", "get_up") var current_anim: String = "idle":
	set(v):
		current_anim = v
		_action_finished = false
		_stop_frame_idx = -1
		_loop_from_frame_idx = -1
		_frame_acc = 0.0
		_frame_idx = 0
		_refresh_textures()

@export_range(0, 7) var current_dir: int = 0:
	set(v):
		var direction: int = clampi(v, 0, 7)
		if current_dir == direction:
			return
		current_dir = direction
		_apply_frame()

var _spr_wpn_back: Sprite2D = null
var _spr_hair_back: Sprite2D = null
var _spr_body: Sprite2D = null
var _spr_boots: Sprite2D = null
var _spr_bottom: Sprite2D = null
var _spr_top: Sprite2D = null
var _spr_hair_front: Sprite2D = null
var _spr_wpn_front: Sprite2D = null
var _spr_real_wpn: Sprite2D = null
var _spr_hand_grip: Sprite2D = null
var _spr_weapon_grip_l: Sprite2D = null
var _spr_prop: Sprite2D = null
var _spr_prop_grip: Sprite2D = null
var _spr_prop_grip_l: Sprite2D = null
var _spr_vfx_back: Sprite2D = null
var _spr_vfx_front: Sprite2D = null
var _v3_full: bool = false
var _vfx_anchor: Vector2 = Vector2.ZERO
var _vfx_local: bool = false
var _greatsword_ragam_active: bool = false

var _activity_item: Sprite2D
var _activity_prop_id: String = ""
var _activity_seat: Sprite2D
var portable_seat: bool = false
var scene_has_prop: bool = false
var _frame_acc: float = 0.0
var _frame_idx: int = 0
var _action_finished: bool = false
var _stop_frame_idx: int = -1
var _loop_from_frame_idx: int = -1

signal action_finished(anim_name: String)
var _anchors: Dictionary = {}
var _layer_sprites: Array[Sprite2D] = []
var _body_layer_sprites: Array[Sprite2D] = []
var _fist_sprites: Array[Sprite2D] = []
var _body_water_mat: ShaderMaterial = null
var _water_mats: Dictionary = {}
var _in_water: bool = false
var _water_y: float = 0.0
var _water_foam: Color = Color.WHITE
var _water_tint: Color = Color.WHITE
var skip_foot_shadow: bool = false
var defer_initial_refresh: bool = false

## Kunci di items/body_tones.json; kosong = kulit/mata dasar.
var skin_tone: String = "":
	set(v):
		if skin_tone == v:
			return
		skin_tone = v
		_refresh_body_material()
var eye_tone: String = "":
	set(v):
		if eye_tone == v:
			return
		eye_tone = v
		_refresh_body_material()


func _ready() -> void:
	_load_anchors()
	_ensure_layers()
	if defer_initial_refresh:
		return
	_refresh_body_material()
	_refresh_textures()
	_refresh_colors()


func commit_initial_refresh() -> void:
	if not defer_initial_refresh:
		return
	defer_initial_refresh = false
	_refresh_body_material()
	_refresh_textures()
	_refresh_colors()


func anim_frame_count(anim_name: String) -> int:
	return _anim_frame_count(anim_name)


func _anim_frame_count(an: String) -> int:
	var resolved: String = _resolved_anim(an)
	if _asset_anim_name(resolved).begins_with("weapon_"): return 8
	if ATTACK_VARIANTS.has(resolved): return (ATTACK_VARIANTS[resolved] as Array).size()
	if ActionMotion.is_pose(resolved): return ActionMotion.frame_count(resolved)
	if resolved == "idle": return 4
	return 8


func _anim_fps(an: String) -> float:
	var resolved: String = _resolved_anim(an)
	if ATTACK_VARIANTS.has(resolved): return 12.0
	if resolved == "idle": return 5.0
	if resolved == "walk": return 10.0
	if resolved == "run": return 14.0
	return 10.0


var jurus_controlled: bool = false
var classic_combo_fx: bool = false
var basic_combo_fx: bool = false
var original_v31: bool = false
var preview_body_only: bool = false
var _applying_look: bool = false


func seek_jurus(frame: int, root: Vector3) -> void:
	jurus_controlled = true
	_frame_idx = frame
	_vfx_anchor = global_position - Vector2(root.x, root.y - root.z)
	_apply_frame()


func _process(delta: float) -> void:
	if jurus_controlled and current_anim.begins_with("combo_"):
		_pin_jurus_vfx()
		return
	if use_weapon_attack_vfx and _asset_anim_name(current_anim).begins_with("weapon_"):
		return # Gameplay menggerakkan frame bersama hitbox melalui physics clock.
	_pin_jurus_vfx()
	if _action_finished:
		return
	var resolved: String = _resolved_anim(current_anim)
	var max_f: int = _anim_frame_count(resolved)
	var is_action: bool = ActionMotion.is_pose(resolved) or ATTACK_VARIANTS.has(resolved)
	if _stop_frame_idx >= 0 and _frame_idx >= _stop_frame_idx and _loop_from_frame_idx < 0:
		_frame_idx = _stop_frame_idx
		return
	_frame_acc += delta * playback_speed
	var duration_anim: String = _asset_anim_name(resolved)
	var duration: float = ActionMotion.frame_duration(duration_anim, _frame_idx % max_f) if ActionMotion.is_pose(duration_anim) else 1.0 / _anim_fps(resolved)
	while _frame_acc >= duration:
		_frame_acc -= duration
		if _stop_frame_idx >= 0 and _frame_idx >= _stop_frame_idx:
			if _loop_from_frame_idx >= 0:
				_frame_idx = _loop_from_frame_idx
				_apply_frame()
				duration = ActionMotion.frame_duration(duration_anim, _frame_idx) if ActionMotion.is_pose(duration_anim) else 1.0 / _anim_fps(resolved)
				continue
			_frame_idx = _stop_frame_idx
			_apply_frame()
			return
		if is_action and _frame_idx + 1 >= max_f and not ActionMotion.is_loop(resolved):
			_action_finished = true
			action_finished.emit(current_anim)
			return
		_frame_idx = (_frame_idx + 1) % max_f
		if _stop_frame_idx >= 0 and _frame_idx >= _stop_frame_idx:
			_frame_idx = _stop_frame_idx
			_apply_frame()
			if _loop_from_frame_idx < 0:
				return
			duration = ActionMotion.frame_duration(duration_anim, _frame_idx) if ActionMotion.is_pose(duration_anim) else 1.0 / _anim_fps(resolved)
			continue
		_apply_frame()
		duration = ActionMotion.frame_duration(duration_anim, _frame_idx) if ActionMotion.is_pose(duration_anim) else 1.0 / _anim_fps(resolved)


func apply_outfit_preset(preset_id: String) -> void:
	var cfg: Dictionary = V2ItemCatalog.preset(preset_id)
	if cfg.is_empty():
		return
	_applying_look = true
	hair_style = str(cfg["hair"])
	hair_color = str(cfg["hair_color"])
	top_style = str(cfg["top"])
	top_color = str(cfg["top_color"])
	bottom_style = str(cfg["bottom"])
	bottom_color = str(cfg["bottom_color"])
	boots_style = str(cfg["boots"])
	boots_color = str(cfg["boots_color"])
	weapon_style = str(cfg["weapon"])
	_applying_look = false
	_refresh_textures()
	_refresh_colors()


## Pasang item busana ke slotnya sendiri, mis. equip("top_iron_armor", "steel"). Warna kosong = warna default item.
func equip(item_id: String, color_id: String = "") -> bool:
	var look: CharacterAppearance = current_appearance()
	if not look.wear(item_id, color_id):
		return false
	apply_appearance(look)
	return true


## Lepas isi slot ("hair"/"top"/"bottom"/"boots"). false bila slot memang kosong.
func unequip(slot: String) -> bool:
	var look: CharacterAppearance = current_appearance()
	if not look.remove(slot):
		return false
	apply_appearance(look)
	return true


func current_appearance() -> CharacterAppearance:
	var cfg: Dictionary = {}
	for slot: String in ITEM_SLOTS:
		cfg[slot] = _style_of(slot)
		cfg[slot + "_color"] = str(get(slot + "_color"))
	cfg["skin"] = skin_tone
	cfg["eyes"] = eye_tone
	return CharacterAppearance.from_config(cfg)


## Pasang seluruh busana sekaligus; hanya slot yang berubah yang dimuat ulang. Senjata tidak disentuh.
func apply_appearance(look: CharacterAppearance) -> void:
	_applying_look = true
	for slot: String in ITEM_SLOTS:
		var d: V2ItemDef = V2ItemCatalog.get_def(look.item_in(slot))
		var style: String = d.style if d != null else "none"
		if _style_of(slot) != style:
			set(slot + "_style", style)
		if d != null and str(get(slot + "_color")) != look.color_in(slot):
			set(slot + "_color", look.color_in(slot))
	if skin_tone != look.skin:
		skin_tone = look.skin
	if eye_tone != look.eyes:
		eye_tone = look.eyes
	_applying_look = false
	_refresh_body_material()
	_refresh_textures()
	_refresh_colors()


func set_hair(style: String, color_id: String = "") -> void:
	hair_style = style
	if color_id != "":
		hair_color = color_id


func set_top(style: String, color_id: String = "") -> void:
	top_style = style
	if color_id != "":
		top_color = color_id


func set_bottom(style: String, color_id: String = "") -> void:
	bottom_style = style
	if color_id != "":
		bottom_color = color_id


func set_boots(style: String, color_id: String = "") -> void:
	boots_style = style
	if color_id != "":
		boots_color = color_id


func set_weapon(style: String, color_id: String = "") -> void:
	weapon_style = style
	if color_id != "":
		weapon_color = color_id


func play_anim(anim_name: String, dir_idx: int, restart: bool = false) -> void:
	if anim_name not in ["idle", "walk", "run"] and not ActionMotion.is_pose(anim_name) and not ATTACK_VARIANTS.has(anim_name):
		return
	current_dir = dir_idx
	if not restart and current_anim == anim_name:
		if _stop_frame_idx >= 0 or _loop_from_frame_idx >= 0:
			_stop_frame_idx = -1
			_loop_from_frame_idx = -1
		return
	# Kedua siklus punya delapan pose dengan urutan kaki yang sama.
	if not restart and current_anim in ["walk", "run"] and anim_name in ["walk", "run"]:
		var step: int = _frame_idx
		var phase: float = _frame_acc * _anim_fps(current_anim)
		current_anim = anim_name
		_frame_idx = step
		_frame_acc = phase / _anim_fps(anim_name)
		_apply_frame()
	else:
		current_anim = anim_name


func play_anim_variant(anim_name: String, dir_idx: int, start_frame: int, restart: bool = true) -> void:
	if anim_name not in ["idle", "walk", "run"] and not ActionMotion.is_pose(anim_name) and not ATTACK_VARIANTS.has(anim_name):
		return
	current_dir = dir_idx
	if current_anim != anim_name or restart:
		current_anim = anim_name
		_stop_frame_idx = -1
		_loop_from_frame_idx = -1
		_frame_idx = 0 if ATTACK_VARIANTS.has(anim_name) else clampi(start_frame, 0, maxi(0, _anim_frame_count(anim_name) - 1))
		_frame_acc = 0.0
		_action_finished = false
		_apply_frame()


## Putar animasi dari `start_f` dan (opsional) berhenti menahan pose puncak di `stop_f` (atau loop ke `loop_from_f`).
func play_anim_range(
	anim_name: String,
	dir_idx: int,
	start_f: int = 0,
	stop_f: int = -1,
	force_restart: bool = true,
	loop_from_f: int = -1
) -> void:
	if anim_name not in ["idle", "walk", "run"] and not ActionMotion.is_pose(anim_name) and not ATTACK_VARIANTS.has(anim_name):
		return
	current_dir = dir_idx
	var resolved: String = _resolved_anim(anim_name)
	var max_f: int = maxi(1, _anim_frame_count(resolved))
	var clamped_start: int = clampi(start_f, 0, max_f - 1)
	var clamped_stop: int = clampi(stop_f, 0, max_f - 1) if stop_f >= 0 else -1
	var clamped_loop: int = clampi(loop_from_f, 0, clamped_stop) if (clamped_stop >= 0 and loop_from_f >= 0) else -1
	if not force_restart and current_anim == anim_name and _stop_frame_idx == clamped_stop and _loop_from_frame_idx == clamped_loop:
		return
	if current_anim != anim_name:
		current_anim = anim_name
	_stop_frame_idx = clamped_stop
	_loop_from_frame_idx = clamped_loop
	_frame_idx = clamped_start
	if _stop_frame_idx >= 0 and _frame_idx > _stop_frame_idx and _loop_from_frame_idx < 0:
		_frame_idx = _stop_frame_idx
	_frame_acc = 0.0
	_action_finished = false
	_apply_frame()


func _load_anchors() -> void:
	if _anchors_loaded and not OS.has_feature("editor"):
		_anchors = _shared_anchors
		return
	if not FileAccess.file_exists(ANCHORS_PATH):
		return
	# Editor/tool bake dapat memperbarui JSON tanpa menutup proses Godot.
	var modified: int = FileAccess.get_modified_time(ANCHORS_PATH) if OS.has_feature("editor") else 0
	if _anchors_loaded and modified == _anchors_modified:
		_anchors = _shared_anchors
		return
	var f: FileAccess = FileAccess.open(ANCHORS_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		_shared_anchors = parsed as Dictionary
		_anchors_loaded = true
		_anchors_modified = modified
		_anchors = _shared_anchors


func _ensure_layers() -> void:
	if not preview_body_only and not skip_foot_shadow:
		_ensure_foot_shadow()
	_spr_wpn_back   = _get_or_make_sprite("WeaponBack",      -2, true)
	_spr_hair_back  = _get_or_make_sprite("HairBack",        -1, true)
	_spr_body       = _get_or_make_sprite("BaseBody",         0, false)
	_spr_boots      = _get_or_make_sprite("Boots",            1, true)
	_spr_bottom     = _get_or_make_sprite("Bottom",           2, true)
	_spr_top        = _get_or_make_sprite("Top",              3, true)
	_spr_hair_front = _get_or_make_sprite("HairFront",        4, true)
	_spr_wpn_front  = _get_or_make_sprite("WeaponFront",      5, true)
	_spr_real_wpn   = _get_or_make_sprite("RealWeaponSprite", 5, false)
	_spr_hand_grip  = _get_or_make_sprite("HandGripOverlay",  6, false)
	_spr_real_wpn.offset = Vector2.ZERO
	_spr_prop       = _get_or_make_sprite("PropSprite",       5, false)
	_spr_prop_grip  = _get_or_make_sprite("PropGripOverlay",  6, false)
	_spr_prop.offset = Vector2.ZERO
	_spr_prop_grip.offset = Vector2(0.0, 1.0)
	var fist_tex: Texture2D = _load_tex(FIST_PATH)
	_spr_prop_grip.texture = fist_tex
	_spr_prop_grip_l = _get_or_make_sprite("PropGripOverlayL", 6, false)
	_spr_prop_grip_l.offset = Vector2(0.0, 1.0)
	_spr_prop_grip_l.texture = fist_tex
	_spr_hand_grip.offset = Vector2(0.0, 1.0)
	_spr_hand_grip.texture = fist_tex
	_spr_weapon_grip_l = _get_or_make_sprite("WeaponGripLeft", 6, false)
	_spr_weapon_grip_l.offset = Vector2(0.0, 1.0)
	_spr_weapon_grip_l.texture = fist_tex
	_spr_weapon_grip_l.visible = false
	_spr_vfx_back = _get_or_make_sprite("JurusVfxBack", -3, false)
	_spr_vfx_front = _get_or_make_sprite("JurusVfxFront", 7, false)
	_spr_vfx_back.offset = V3_VFX_OFFSET
	_spr_vfx_back.visible = false
	_spr_vfx_front.offset = V3_VFX_OFFSET
	_spr_vfx_front.visible = false
	_layer_sprites = [
		_spr_wpn_back, _spr_hair_back, _spr_body,
		_spr_boots, _spr_bottom, _spr_top,
		_spr_hair_front, _spr_wpn_front,
		_spr_vfx_back, _spr_vfx_front,
	]
	_body_layer_sprites = [
		_spr_body, _spr_boots, _spr_bottom, _spr_top,
		_spr_hair_back, _spr_hair_front, _spr_wpn_back, _spr_wpn_front,
	]
	_fist_sprites = [_spr_hand_grip, _spr_weapon_grip_l, _spr_prop_grip, _spr_prop_grip_l]


func _ensure_foot_shadow() -> void:
	var sh: Sprite2D = get_node_or_null("FootShadow") as Sprite2D
	if sh == null:
		sh = Sprite2D.new()
		sh.name = "FootShadow"
		sh.centered = true
		sh.offset = Vector2(0.0, -1.0)
		sh.z_index = -3
		sh.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if _shared_foot_shadow_tex == null:
			var im: Image = Image.create(20, 8, false, Image.FORMAT_RGBA8)
			for y: int in range(8):
				for x: int in range(20):
					var dx: float = (float(x) - 9.5) / 9.2
					var dy: float = (float(y) - 3.5) / 3.4
					var d2: float = dx * dx + dy * dy
					if d2 <= 0.55:
						im.set_pixel(x, y, Color(0.08, 0.06, 0.12, 0.42))
					elif d2 <= 1.0:
						im.set_pixel(x, y, Color(0.08, 0.06, 0.12, 0.22))
			_shared_foot_shadow_tex = ImageTexture.create_from_image(im)
		sh.texture = _shared_foot_shadow_tex
		add_child(sh)


func _combo_weapon_layer_path(part: String, asset_anim: String) -> String:
	if weapon_style.is_empty() or weapon_style == "none":
		return ""
	var path: String = LAYERS_DIR + "weapon_%s_%s_%s_8dir.png" % [weapon_style, part, asset_anim]
	return path if _cached_exists(path) else ""


func _greatsword_ragam_palette() -> String:
	if not weapon_color.is_empty() and V2ItemCatalog.has_palette(weapon_color):
		return weapon_color
	return "steel"


## Membedakan visual Pedang Besar Ksatria/Kerajaan pada kombo ragam_pedang_1..4
## saat sheet weapon_greatsword_*_combo_ragam_pedang_* belum tersedia:
## memperbesar bilah di sheet arka_ragam_pedang_* berporos di tinggi tangan/dada
## dan menerapkan palet baja/emas pedang besar aktif.
func _apply_greatsword_ragam_vfx(enabled: bool) -> void:
	_greatsword_ragam_active = enabled
	var pivot_local: Vector2 = Vector2(52.0, 48.0) - ComboDatabase.ELEMENT_ORIGIN
	for layer: Sprite2D in [_spr_vfx_back, _spr_vfx_front]:
		if layer == null:
			continue
		if enabled:
			layer.position = pivot_local
			layer.offset = Vector2.ZERO
			layer.scale = GREATSWORD_RAGAM_SCALE
			_apply_palette(layer, _greatsword_ragam_palette(), false)
		else:
			layer.scale = Vector2.ONE
			layer.material = null


## Atlas jurus V3 utuh untuk Arka berbusana bawaan; "" = pakai lapisan V2.
func _v3_jurus_path(asset_anim: String) -> String:
	if not asset_anim.begins_with("combo_") or face_variant != "arka_ref" or body_type != "normal":
		return ""
	if hair_style != "arka_ref" or top_style != "arka_ref" or bottom_style != "pants" or boots_style != "boots":
		return ""
	if hair_color != "arka_brown" or top_color != "arka_forest" or bottom_color != "brown" or boots_color != "dark_leather":
		return ""
	if asset_anim != "combo_pendekar" and asset_anim != "combo_lumina":
		if not _combo_weapon_layer_path("front", asset_anim).is_empty() or not _combo_weapon_layer_path("back", asset_anim).is_empty():
			return ""
	var path: String = V3_JURUS_DIR + "arka_%s.png" % asset_anim.trim_prefix("combo_")
	return path if _cached_exists(path) else ""


func _pin_jurus_vfx() -> void:
	if not preview_body_only and not _vfx_local and current_anim.begins_with("combo_") and _spr_vfx_back != null:
		_spr_vfx_back.global_position = _vfx_anchor
		_spr_vfx_front.global_position = _vfx_anchor


func _get_or_make_sprite(node_name: String, z_ord: int, _with_recolor: bool) -> Sprite2D:
	var spr: Sprite2D = get_node_or_null(node_name) as Sprite2D
	if spr == null:
		spr = Sprite2D.new()
		spr.name = node_name
		spr.centered = true
		spr.offset = Vector2(0.0, -20.0)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(spr)
	spr.z_index = z_ord
	return spr


func _load_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _shared_tex_cache.has(path):
		return _shared_tex_cache[path] as Texture2D
	if not _cached_exists(path):
		if _shared_tex_cache.size() >= MAX_SHARED_TEX_CACHE:
			_evict_shared_tex_cache()
		_shared_tex_cache[path] = null
		return null
	var tex: Texture2D = ResourceLoader.load(path) as Texture2D
	if _shared_tex_cache.size() >= MAX_SHARED_TEX_CACHE:
		_evict_shared_tex_cache()
	_shared_tex_cache[path] = tex
	return tex


func _is_real_weapon(w: String) -> bool:
	return REAL_WEAPONS.has(w)


func _supports_weapon_attack_clips(w: String) -> bool:
	return _is_real_weapon(w) or w == "greatsword"


func _asset_anim_name(anim: String) -> String:
	var source_anim: String = "attack" if ATTACK_VARIANTS.has(anim) else anim
	var eff_w: String = _effective_weapon()
	if use_weapon_attack_clips and _supports_weapon_attack_clips(eff_w):
		var suffix: String = "_2" if anim == "cross" else ("_3" if anim in ["hook", "uppercut", "finisher"] else "")
		if eff_w.contains("spear") and source_anim in ["attack", "jab", "cross", "hook", "uppercut", "finisher"]:
			return "weapon_spear" + suffix
		if eff_w.contains("axe") and source_anim in ["attack", "jab", "cross", "hook", "uppercut", "finisher"]:
			return "weapon_axe" + suffix
		if eff_w.contains("sword") and source_anim in ["attack", "jab", "cross", "hook", "uppercut", "finisher"]:
			return "weapon_sword" + suffix
	return source_anim


## Skala seragam seluruh node untuk semua 6 tipe tubuh agar piksel tetap persegi tajam (0% mixel)
## dan titik kaki tetap berjangkar di (0, 0) secara konsisten di seluruh animasi.
func _apply_body_type_scale() -> void:
	match body_type:
		"child":
			scale = Vector2(0.76, 0.76)
		"slim":
			scale = Vector2(0.94, 0.94)
		"athletic":
			scale = Vector2(1.06, 1.06)
		"heavy":
			scale = Vector2(1.14, 1.14)
		"hulking":
			scale = Vector2(1.24, 1.24)
		_:
			scale = Vector2.ONE


func _outfit_support_key() -> String:
	return "%s|%s|%s|%s|%s" % [hair_style, top_style, bottom_style, boots_style, weapon_style]


## Cek apakah seluruh slot pakaian/senjata aktif memiliki atlas di Activity.DIR (gerak/) untuk klip ini.
func supports_activity_clip(anim: String) -> bool:
	if not Activity.CLIPS.has(anim):
		return true
	var full_key: String = _outfit_support_key() + "|" + anim
	if _shared_support_cache.has(full_key):
		return bool(_shared_support_cache[full_key])
	var ok: bool = _check_activity_clip_support(anim)
	_shared_support_cache[full_key] = ok
	return ok


func _check_activity_clip_support(anim: String) -> bool:
	var hidden: PackedStringArray = _hidden_slots()
	for slot: String in ITEM_SLOTS:
		if hidden.has(slot):
			continue
		var style: String = _style_of(slot)
		if style.is_empty() or style == "none":
			continue
		var d: V2ItemDef = V2ItemCatalog.find(slot, style)
		if d == null:
			continue
		var path: String = d.layer_path(Activity.DIR, anim, "front" if d.split_back else "")
		if not _cached_exists(path):
			return false
	if LAYERED_WEAPONS.has(weapon_style):
		var wpath: String = Activity.DIR + "weapon_%s_front_%s_8dir.png" % [weapon_style, anim]
		if not _cached_exists(wpath):
			return false
	return true


func _resolve_safe_activity_anim(anim: String) -> String:
	return str(ACTIVITY_FALLBACK_ANIMS.get(anim, "idle"))


func _resolved_anim(anim: String) -> String:
	if Activity.CLIPS.has(anim) and not supports_activity_clip(anim):
		return _resolve_safe_activity_anim(anim)
	return anim


## Durasi efektif 1 siklus untuk klip Activity (mengikuti animasi fallback bila atlas gerak/ tidak lengkap).
func activity_clip_duration(anim: String) -> float:
	if not Activity.CLIPS.has(anim):
		return 0.0
	if supports_activity_clip(anim):
		return Activity.duration(anim)
	var resolved: String = _resolve_safe_activity_anim(anim)
	var count: int = _anim_frame_count(resolved)
	if ActionMotion.is_pose(resolved):
		var total: float = 0.0
		for i: int in range(count):
			total += ActionMotion.frame_duration(resolved, i)
		return maxf(total, 0.1)
	return float(count) / maxf(_anim_fps(resolved), 1.0)


func _refresh_textures() -> void:
	if _applying_look or defer_initial_refresh or _spr_body == null:
		return
	_apply_body_type_scale()
	var an: String = current_anim
	var activity: bool = Activity.CLIPS.has(an)
	if activity and not supports_activity_clip(an):
		an = _resolve_safe_activity_anim(an)
		activity = false
	var asset_anim: String = _asset_anim_name(an)
	var wstyle: String = _effective_weapon()
	var hframes_n: int = _anim_frame_count(an)
	var tex_hframes_n: int = 8 if ATTACK_VARIANTS.has(an) else hframes_n
	if hframes_n > 0 and _frame_idx >= hframes_n:
		_frame_idx = _frame_idx % hframes_n

	var body_dir: String = Activity.DIR if activity else BASE_DIR
	var body_path: String = body_dir + "human_doll_2d_v2_%s_8dir.png" % asset_anim
	if face_variant != "":
		var face_dir: String = Activity.DIR if activity else BASE_DIR + "bodies/"
		var face_path: String = face_dir + "%s_%s_8dir.png" % [face_variant, asset_anim]
		if _cached_exists(face_path):
			body_path = face_path
	var v3_path: String = _v3_jurus_path(asset_anim)
	_v3_full = v3_path != ""
	var offset_y: float = -19.0 if asset_anim.begins_with("combo_ragam_") or (original_v31 and asset_anim.begins_with("combo_")) else -20.0
	if activity:
		offset_y = Activity.offset_y(an)
	_setup_activity_layers(an)
	var offset_v: Vector2 = Vector2(0.0, offset_y)
	for layer: Sprite2D in _body_layer_sprites:
		layer.offset = offset_v
	if _v3_full:
		body_path = v3_path
		_vfx_anchor = global_position
	var fx: String = ""
	_vfx_local = false
	_apply_greatsword_ragam_vfx(false)
	if not preview_body_only and asset_anim.begins_with("combo_") and asset_anim != "combo_alih":
		var clip: String = asset_anim.trim_prefix("combo_")
		fx = ComboDatabase.element_atlas(clip, basic_combo_fx)
		_vfx_local = not fx.is_empty()
		if not _vfx_local:
			fx = V3_JURUS_DIR + "arka_" + clip
		_vfx_anchor = global_position
		for layer: Sprite2D in [_spr_vfx_back, _spr_vfx_front]:
			layer.position = Vector2.ZERO
			layer.offset = Vector2(52, 48) - ComboDatabase.ELEMENT_ORIGIN if _vfx_local else V3_VFX_OFFSET
	_set_spr_tex(_spr_vfx_back, fx + "_belakang.png" if fx != "" else "", hframes_n)
	_set_spr_tex(_spr_vfx_front, fx + "_depan.png" if fx != "" else "", hframes_n)
	_set_spr_tex(_spr_body, body_path, tex_hframes_n)
	if _v3_full:
		for spr: Sprite2D in [_spr_boots, _spr_bottom, _spr_top, _spr_hair_back, _spr_hair_front, _spr_wpn_back, _spr_wpn_front, _spr_real_wpn, _spr_hand_grip, _spr_weapon_grip_l]:
			spr.visible = false
		_spr_prop.texture = null
		_spr_prop.visible = false
		_spr_prop_grip.visible = false
		_spr_prop_grip_l.visible = false
		_apply_frame()
		return
	# Tanpa stretch horizontal non-uniform pada layer pakaian agar tidak menyatu/mixels.
	_spr_top.scale = Vector2.ONE
	_spr_bottom.scale = Vector2.ONE
	_spr_boots.scale = Vector2.ONE
	var hidden: PackedStringArray = _hidden_slots()
	_set_spr_tex(_spr_boots, _slot_layer("boots", boots_style, asset_anim, "", hidden), tex_hframes_n)
	_set_spr_tex(_spr_bottom, _slot_layer("bottom", bottom_style, asset_anim, "", hidden), tex_hframes_n)
	_set_spr_tex(_spr_top, _slot_layer("top", top_style, asset_anim, "", hidden), tex_hframes_n)
	var hair_def: V2ItemDef = V2ItemCatalog.find("hair", hair_style)
	if hair_def != null and hair_def.split_back:
		_set_spr_tex(_spr_hair_back, _slot_layer("hair", hair_style, asset_anim, "back", hidden), tex_hframes_n)
		_set_spr_tex(_spr_hair_front, _slot_layer("hair", hair_style, asset_anim, "front", hidden), tex_hframes_n)
	else:
		_set_spr_tex(_spr_hair_back, "", hframes_n)
		_set_spr_tex(_spr_hair_front, _slot_layer("hair", hair_style, asset_anim, "", hidden), tex_hframes_n)

	if asset_anim.begins_with("combo_"):
		if asset_anim == "combo_lumina":
			_spr_real_wpn.texture = _load_tex(WEAPONS_DIR + "crystal_sword_hand_rot.png")
			_spr_real_wpn.hframes = 6
			_spr_real_wpn.vframes = 4
		var dua: bool = asset_anim == "combo_pendekar"
		var wpn_back_path: String = LAYERS_DIR + "pendekar_belakang.png" if dua else ""
		var wpn_front_path: String = LAYERS_DIR + "pendekar_depan.png" if dua else ""
		if not dua and asset_anim != "combo_lumina":
			wpn_back_path = _combo_weapon_layer_path("back", asset_anim)
			wpn_front_path = _combo_weapon_layer_path("front", asset_anim)
		_set_spr_tex(_spr_wpn_back, wpn_back_path, tex_hframes_n)
		_set_spr_tex(_spr_wpn_front, wpn_front_path, tex_hframes_n)
		var has_combo_wpn_layer: bool = not wpn_back_path.is_empty() or not wpn_front_path.is_empty()
		if not has_combo_wpn_layer and not preview_body_only and _vfx_local and wstyle == "greatsword" and asset_anim.begins_with("combo_ragam_pedang_"):
			_apply_greatsword_ragam_vfx(true)
	elif _is_real_weapon(wstyle):
		_set_spr_tex(_spr_wpn_back, "", hframes_n)
		_set_spr_tex(_spr_wpn_front, "", hframes_n)
		var wpath: String = (BASE_DIR + "iron_spear_long_hand_rot.png") if wstyle == "iron_spear" else ((PROPS_DIR + "prop_hammer_hand_rot.png") if wstyle == "iron_hammer" else (WEAPONS_DIR + "%s_hand_rot.png" % wstyle))
		var wtex: Texture2D = _load_tex(wpath)
		_spr_real_wpn.texture = wtex
		_spr_real_wpn.hframes = 6
		_spr_real_wpn.vframes = 4
		_spr_real_wpn.visible = (wtex != null)
	elif wstyle == "staff" or wstyle == "greatsword" or wstyle == "bow" or wstyle == "archstaff":
		_spr_real_wpn.visible = false
		_spr_hand_grip.visible = false
		_spr_weapon_grip_l.visible = false
		_set_spr_tex(_spr_wpn_back,  LAYERS_DIR + "weapon_%s_back_%s_8dir.png" % [wstyle, asset_anim], tex_hframes_n)
		_set_spr_tex(_spr_wpn_front, LAYERS_DIR + "weapon_%s_front_%s_8dir.png" % [wstyle, asset_anim], tex_hframes_n)
	else:
		_spr_real_wpn.visible = false
		_spr_hand_grip.visible = false
		_spr_weapon_grip_l.visible = false
		_set_spr_tex(_spr_wpn_back, "", hframes_n)
		_set_spr_tex(_spr_wpn_front, "", hframes_n)

	var pstyle: String = _effective_prop()
	_spr_prop.texture = _load_tex(PROPS_DIR + "prop_%s_hand_rot.png" % pstyle) if PROP_STYLES.has(pstyle) else null
	if pstyle == "hoe" and _is_real_weapon(tool_weapon):
		_spr_prop.texture = _load_tex(WEAPONS_DIR + "%s_hand_rot.png" % tool_weapon)
	if _spr_prop.texture != null:
		_spr_prop.hframes = 6
		_spr_prop.vframes = 4
	_spr_prop.visible = false
	_spr_prop_grip.visible = false
	_spr_prop_grip_l.visible = false

	_apply_frame()


func _setup_activity_layers(anim: String) -> void:
	if _activity_item != null:
		_activity_item.hide()
		_activity_item.texture = null
	if _activity_seat != null:
		_activity_seat.hide()
	if not Activity.CLIPS.has(anim):
		return
	if portable_seat and anim in ["santai_bangku", "santai_dermaga", "santai_baca", "santai_regang"]:
		if _activity_seat == null:
			_activity_seat = _get_or_make_sprite("ActivitySeat", -4, false)
		var long_seat: bool = anim in ["santai_bangku", "santai_dermaga"]
		_activity_seat.texture = _load_tex(Activity.DIR + "bangku.png") if long_seat else preload("res://assets/art/interior/prop_kit/tav_stool.png")
		_activity_seat.vframes = 8 if long_seat else 1
		_activity_seat.offset = Vector2.ZERO if long_seat else Vector2(0, -5)
		_activity_seat.show()
	_activity_prop_id = "kerja_joran" if scene_has_prop and anim == "kerja_pancing" else anim
	if (scene_has_prop and anim != "kerja_pancing") or not Activity.Props.LAYERS.has(_activity_prop_id):
		return
	var info: Array = Activity.Props.LAYERS[_activity_prop_id]
	if _activity_item == null:
		_activity_item = _get_or_make_sprite("ActivityProp", 6, false)
		_activity_item.centered = false
	_activity_item.texture = _load_tex(Activity.DIR + "prop_" + _activity_prop_id + ".png")
	_activity_item.offset = Vector2(float(info[0]), float(info[1]) - 1.0)
	_activity_item.hframes = int(info[2])
	_activity_item.vframes = int(info[3])
	_activity_item.visible = _activity_item.texture != null


func fishing_tip() -> Vector2:
	if current_anim != "kerja_pancing" or _activity_prop_id != "kerja_joran" or not supports_activity_clip(current_anim):
		return Vector2.INF
	var idx: int = current_dir * Activity.count(current_anim) + _frame_idx
	if idx < 0 or idx >= Activity.Props.ROD_TIPS.size():
		return Vector2.INF
	var xy: Array = Activity.Props.ROD_TIPS[idx]
	return to_global(Vector2(float(xy[0]), float(xy[1]) - 1.0))


func seek_activity(frame: int) -> void:
	if not Activity.CLIPS.has(current_anim):
		return
	var next_frame: int = 0
	if supports_activity_clip(current_anim):
		next_frame = clampi(frame, 0, Activity.count(current_anim) - 1)
	else:
		var resolved: String = _resolved_anim(current_anim)
		var fallback_count: int = maxi(1, _anim_frame_count(resolved))
		var src_count: int = maxi(1, Activity.count(current_anim))
		var u: float = clampf(float(frame) / float(src_count), 0.0, 0.9999)
		next_frame = clampi(int(u * float(fallback_count)), 0, fallback_count - 1)
	if next_frame != _frame_idx:
		_frame_idx = next_frame
		_apply_frame()


func _style_of(slot: String) -> String:
	match slot:
		"hair": return hair_style
		"top": return top_style
		"bottom": return bottom_style
		"boots": return boots_style
	return ""


## Slot yang ditutup item lain (V2ItemDef.hides_slots), mis. jubah panjang menutup bawahan.
func _hidden_slots() -> PackedStringArray:
	var out: PackedStringArray = []
	for slot: String in ITEM_SLOTS:
		var d: V2ItemDef = V2ItemCatalog.find(slot, _style_of(slot))
		if d != null:
			out.append_array(d.hides_slots)
	return out


func _slot_layer(slot: String, style: String, anim: String, part: String, hidden: PackedStringArray) -> String:
	if hidden.has(slot):
		return ""
	var d: V2ItemDef = V2ItemCatalog.find(slot, style)
	if d == null:
		return ""
	var base_dir: String = Activity.DIR if Activity.CLIPS.has(anim) else LAYERS_DIR
	var path: String = d.layer_path(base_dir, anim, part)
	if not _cached_exists(path) and part != "back":
		if anim.begins_with("combo_ragam_") or anim == "combo_alih":
			const BASE_LAYER: Dictionary = {"top": "top_arka_ref", "bottom": "bottom_pants", "boots": "boots_boots", "hair": "hair_arka_ref"}
			if BASE_LAYER.has(slot):
				var fallback_base: String = LAYERS_DIR + "%s_%s_8dir.png" % [str(BASE_LAYER[slot]), anim]
				if _cached_exists(fallback_base):
					return fallback_base
		if slot == "boots" and (anim.begins_with("combo_") or style == "shoes"):
			var fallback_boots: String = base_dir + "boots_boots_%s_8dir.png" % anim
			if _cached_exists(fallback_boots):
				return fallback_boots
	return path


## Inspector: pilihan gaya tiap slot dibangun dari katalog, jadi item baru langsung muncul.
func _validate_property(property: Dictionary) -> void:
	var prop_name: String = str(property.name)
	if prop_name.ends_with("_style") and ITEM_SLOTS.has(prop_name.trim_suffix("_style")):
		var styles: PackedStringArray = ["none"]
		styles.append_array(V2ItemCatalog.styles_for_slot(prop_name.trim_suffix("_style")))
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(styles)


func _set_spr_tex(spr: Sprite2D, path: String, hframes_n: int) -> void:
	var tex: Texture2D = _load_tex(path)
	spr.texture = tex
	spr.visible = (tex != null)
	if tex != null:
		if spr.frame >= hframes_n * 8:
			spr.frame = 0
		spr.hframes = hframes_n
		spr.vframes = 8


func _refresh_colors() -> void:
	if _applying_look or defer_initial_refresh or _spr_body == null:
		return
	_apply_palette(_spr_hair_back,  hair_color,   _in_water)
	_apply_palette(_spr_hair_front, hair_color,   _in_water)
	_apply_palette(_spr_top,        top_color,    _in_water)
	_apply_palette(_spr_bottom,     bottom_color, _in_water)
	_apply_palette(_spr_boots,      boots_color,  _in_water)
	_apply_palette(_spr_wpn_back,   weapon_color, false)
	_apply_palette(_spr_wpn_front,  weapon_color, false)
	if _greatsword_ragam_active:
		var gs_pal: String = _greatsword_ragam_palette()
		_apply_palette(_spr_vfx_back, gs_pal, false)
		_apply_palette(_spr_vfx_front, gs_pal, false)
	else:
		if _spr_vfx_back != null:
			_spr_vfx_back.material = null
		if _spr_vfx_front != null:
			_spr_vfx_front.material = null


func _apply_palette(spr: Sprite2D, pal_name: String, use_water: bool = false) -> void:
	if spr == null:
		return
	if not use_water:
		var shared_mat: ShaderMaterial = _get_shared_palette_material(pal_name)
		if shared_mat != null:
			spr.material = shared_mat
		return
	var pal: Array = V2ItemCatalog.palette(pal_name)
	if pal.size() < 5:
		return
	var key: StringName = spr.name
	var local_mat: ShaderMaterial = _water_mats.get(key, null) as ShaderMaterial
	if local_mat == null:
		local_mat = ShaderMaterial.new()
		local_mat.shader = RECOLOR_SHADER
		_water_mats[key] = local_mat
	_write_palette_uniforms(local_mat, pal)
	local_mat.set_shader_parameter(&"water_on", true)
	local_mat.set_shader_parameter(&"water_y", _water_y)
	local_mat.set_shader_parameter(&"foam_color", _water_foam)
	local_mat.set_shader_parameter(&"tint_color", _water_tint)
	spr.material = local_mat


func _get_carry_angle_deg(w_id: String, dir_idx: int, swing_deg: float) -> float:
	if w_id.contains("spear"):
		var s_sign: float = -0.55 if (dir_idx == 1 or dir_idx == 2 or dir_idx == 3) else 0.55
		return BASE_SPEAR_ANGLES[dir_idx] + swing_deg * s_sign
	var s_sign: float = -1.0 if (dir_idx == 1 or dir_idx == 2 or dir_idx == 3) else 1.0
	return BASE_BLADE_ANGLES[dir_idx] + swing_deg * s_sign


func _weapon_attack_swing(w_id: String, anim: String, frame_idx: int) -> float:
	var profile: String = ""
	if w_id.contains("spear"):
		profile = "spear"
	elif w_id.contains("axe") or w_id.contains("hammer"):
		profile = "axe"
	elif w_id.contains("sword") or w_id == "starter_sword" or w_id == "crystal_sword":
		profile = "blade"
	if profile == "" or not (WEAPON_ATTACK_SWINGS[profile] as Dictionary).has(anim):
		return 0.0
	var swings: Array = ((WEAPON_ATTACK_SWINGS[profile] as Dictionary)[anim] as Array)
	return float(swings[clampi(frame_idx, 0, swings.size() - 1)])


func _weapon_combo_kind(anim: String) -> String:
	if anim.begins_with("weapon_"):
		var raw: String = ActionMotion.weapon_kind(anim).trim_prefix("weapon_")
		if ComboVfx.KINDS.has(raw):
			return raw
	var eff_w: String = _effective_weapon()
	if eff_w.contains("bow"):
		return "bow"
	if eff_w.contains("staff"):
		return "staff"
	if eff_w.contains("spear"):
		return "spear"
	if eff_w.contains("axe") or eff_w.contains("hammer"):
		return "axe"
	return "sword"


func _weapon_combo_stage(anim: String) -> int:
	if anim.begins_with("weapon_"):
		return clampi(ActionMotion.weapon_stage(anim), 1, 3)
	if anim == "cross":
		return 2
	if anim in ["hook", "uppercut", "finisher"]:
		return 3
	return 1


func weapon_contact_local() -> Vector2:
	var anim: String = _asset_anim_name(current_anim)
	return ComboVfx.contact(_weapon_combo_kind(anim), _weapon_combo_stage(anim), current_dir) - Vector2(72, 92)


func stop_weapon_combo() -> void:
	use_weapon_attack_vfx = false
	use_weapon_attack_clips = false
	if _combo_vfx != null:
		_combo_vfx.visible = false


func seek_weapon_combo(elapsed: float) -> void:
	var anim: String = _asset_anim_name(current_anim)
	if not anim.begins_with("weapon_"):
		return
	_frame_idx = ActionMotion.frame_at_time(anim, elapsed)
	_frame_acc = 0.0
	_apply_frame()


func weapon_impact_callback() -> Callable:
	var anim: String = _asset_anim_name(current_anim)
	return ComboVfx.impact.bind(_weapon_combo_kind(anim), _weapon_combo_stage(anim), current_dir)


func _apply_frame() -> void:
	if defer_initial_refresh or _spr_body == null:
		return
	var resolved: String = _resolved_anim(current_anim)
	var max_f: int = _anim_frame_count(resolved)
	var f_i: int = _frame_idx % max_f
	var asset_anim: String = _asset_anim_name(resolved)
	if use_weapon_attack_vfx and asset_anim.begins_with("weapon_"):
		if _combo_vfx == null:
			_combo_vfx = ComboVfx.new()
			add_child(_combo_vfx)
		_combo_vfx.sync(_weapon_combo_kind(asset_anim), _weapon_combo_stage(asset_anim), current_dir, f_i, true)
	elif _combo_vfx != null:
		_combo_vfx.visible = false
	if ATTACK_VARIANTS.has(resolved) and not asset_anim.begins_with("weapon_"):
		f_i = int((ATTACK_VARIANTS[resolved] as Array)[f_i])
	_spr_weapon_grip_l.visible = false
	var f_coord := Vector2i(f_i, current_dir)
	if _activity_seat != null and _activity_seat.visible and _activity_seat.vframes == 8:
		_activity_seat.frame = current_dir
	if _activity_item != null and _activity_item.visible and Activity.Props.LAYERS.has(_activity_prop_id):
		var idx: int = current_dir * max_f + f_i
		_activity_item.frame = idx
		var behind: String = Activity.Props.LAYERS[_activity_prop_id][4]
		_activity_item.z_index = -3 if behind[idx] == "1" else 6
	# Putaran Arka V3.1 sudah ada di atlas utuh, tetapi belum di lapisan pakaian.
	var pose_coord: Vector2i = f_coord
	if not _v3_full and asset_anim == "combo_akrobat":
		pose_coord.y = posmod(current_dir - clampi(f_i - 6, 0, 8), 8)
	for spr: Sprite2D in _layer_sprites:
		if spr != null and spr.visible:
			spr.frame_coords = f_coord if spr == _spr_vfx_back or spr == _spr_vfx_front else pose_coord
	if asset_anim.begins_with("combo_"):
		_spr_prop.visible = false
		_spr_prop_grip.visible = false
		_spr_prop_grip_l.visible = false
		_pin_jurus_vfx()
		var lumina: bool = not _v3_full and asset_anim == "combo_lumina"
		_spr_real_wpn.visible = lumina
		_spr_hand_grip.visible = lumina
		if lumina:
			var pose: Array = ComboDatabase.V31_TRACKS.data.lumina[current_dir][f_i]
			var front: bool = int(pose[10]) == 1
			_spr_real_wpn.position = Vector2(pose[3], pose[4])
			_spr_real_wpn.frame = int(pose[9])
			_spr_real_wpn.z_index = 5 if front else -2
			_spr_hand_grip.position = _spr_real_wpn.position - _spr_hand_grip.offset
			_spr_hand_grip.z_index = 6 if front else -1
		return

	var wstyle: String = _effective_weapon()
	if _is_real_weapon(wstyle) and _anchors.has("anims") and _spr_body.texture != null:
		var anims_d: Dictionary = _anchors["anims"] as Dictionary
		var anchor_valid: bool = false
		if anims_d.has(asset_anim):
			var dirs_a: Array = anims_d[asset_anim] as Array
			if current_dir < dirs_a.size():
				var dir_frames: Array = dirs_a[current_dir] as Array
				if f_i < dir_frames.size() and dir_frames[f_i] is Array:
					var fr_a: Array = dir_frames[f_i] as Array
					if fr_a.size() >= 4:
						var hx: float = float(fr_a[0])
						var hy: float = float(fr_a[1])
						var in_front_i: int = int(fr_a[2])
						var swing_deg: float = float(fr_a[3])
						if in_front_i >= 0:
							anchor_valid = true
							var in_front: bool = (in_front_i == 1)
							var half_cell: float = float(_spr_body.texture.get_height()) / 16.0
							var local_p: Vector2 = Vector2(hx - half_cell, hy - half_cell + _spr_body.offset.y)
							var weapon_swing: float = _weapon_attack_swing(wstyle, resolved, f_i)
							if weapon_swing != 0.0 or ATTACK_VARIANTS.has(resolved):
								swing_deg = weapon_swing
							var deg: float = _get_carry_angle_deg(wstyle, current_dir, swing_deg)
							if asset_anim.begins_with("weapon_") and fr_a.size() > 8:
								deg = float(fr_a[8])
							var idx: int = posmod(int(roundf(deg / 15.0)), 24)
							_spr_real_wpn.visible = (_spr_real_wpn.texture != null)
							_spr_real_wpn.position = local_p
							_spr_real_wpn.frame = idx
							_spr_real_wpn.z_index = 5 if in_front else -2
							# Tangan tetap harus terlihat menutup gagang ketika lengan berada di
							# belakang badan.  Sebelumnya overlay hanya dinyalakan untuk tangan
							# depan, sehingga pada beberapa fase run senjata tampak melayang.
							# Letakkan kepalan di antara senjata belakang dan badan; untuk tangan
							# depan letakkan di atas bilah/gagang seperti saat bake audit.
							_spr_hand_grip.position = local_p
							_spr_hand_grip.z_index = 6 if in_front else -1
							_spr_hand_grip.visible = _spr_real_wpn.texture != null
							var wkind: String = ActionMotion.weapon_kind(asset_anim)
							if (wkind == "weapon_axe" or wkind == "weapon_spear") and fr_a.size() >= 8:
								_spr_weapon_grip_l.position = Vector2(float(fr_a[5]) - half_cell, float(fr_a[6]) - half_cell + _spr_body.offset.y)
								_spr_weapon_grip_l.z_index = 6 if int(fr_a[7]) == 1 else -1
								_spr_weapon_grip_l.visible = _spr_real_wpn.visible
		if not anchor_valid:
			_spr_real_wpn.visible = false
			_spr_hand_grip.visible = false
			_spr_weapon_grip_l.visible = false
	else:
		if _spr_real_wpn != null:
			_spr_real_wpn.visible = false
		if _spr_hand_grip != null:
			_spr_hand_grip.visible = false
		if _spr_weapon_grip_l != null:
			_spr_weapon_grip_l.visible = false
	_apply_prop_frame(f_i)


func current_frame_index() -> int:
	return _frame_idx


func stop_frame_index() -> int:
	return _stop_frame_idx


func is_action_finished() -> bool:
	return _action_finished


## Titik genggam tangan kanan pada frame ini (koordinat node ini); z = 1 di depan badan, 0 di belakang.
## x = INF bila gerakan ini tidak punya data tangan.
func right_hand_local() -> Vector3:
	var anims_d: Dictionary = _anchors.get("anims", {}) as Dictionary
	var asset_anim: String = _asset_anim_name(_resolved_anim(current_anim))
	if not anims_d.has(asset_anim) or _spr_body == null or _spr_body.texture == null:
		return Vector3(INF, INF, 0.0)
	var frames: Array = (anims_d[asset_anim] as Array)[current_dir] as Array
	var fr_a: Array = frames[_frame_idx % frames.size()] as Array
	var half_cell: float = float(_spr_body.texture.get_height()) / 16.0
	return Vector3(float(fr_a[0]) - half_cell, float(fr_a[1]) - half_cell + _spr_body.offset.y, float(int(fr_a[2]) == 1))


## Badan hanya memakai material saat perlu: warna kulit/mata khusus (shared pool saat kering), atau lokal saat di air.
func _refresh_body_material() -> void:
	if _applying_look or defer_initial_refresh or _spr_body == null:
		return
	var toned: bool = skin_tone != "" or eye_tone != ""
	var shared_body_mat: ShaderMaterial = _get_shared_body_material(skin_tone, eye_tone) if toned else null
	if _in_water:
		if _body_water_mat == null:
			_body_water_mat = _new_body_material()
		_tint_body_material(_body_water_mat)
		_body_water_mat.set_shader_parameter(&"water_on", true)
		_body_water_mat.set_shader_parameter(&"water_y", _water_y)
		_body_water_mat.set_shader_parameter(&"foam_color", _water_foam)
		_body_water_mat.set_shader_parameter(&"tint_color", _water_tint)
		_spr_body.material = _body_water_mat
	else:
		_spr_body.material = shared_body_mat
	for spr: Sprite2D in _fist_sprites:
		spr.material = shared_body_mat


func _new_body_material() -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = RECOLOR_SHADER
	mat.set_shader_parameter(&"recolor", false)
	return mat


func _tint_body_material(mat: ShaderMaterial) -> void:
	mat.set_shader_parameter(&"skin_tint", V2ItemCatalog.skin_tint(skin_tone))
	mat.set_shader_parameter(&"eye_color", V2ItemCatalog.eye_color(eye_tone))


## Rendam badan sampai garis air water_y (piksel lokal, 0 = telapak, negatif = ke atas).
func set_water_clip(enabled: bool, water_y: float = 0.0, foam: Color = Color.WHITE, tint: Color = Color.WHITE) -> void:
	if _spr_body == null:
		return
	# Karakter kering tidak perlu mengirim ulang parameter enam material per frame.
	if not enabled and not _in_water:
		return
	_water_y = water_y
	_water_foam = foam
	_water_tint = tint
	if _in_water != enabled:
		_in_water = enabled
		if not enabled:
			_water_mats.clear()
			_body_water_mat = null
		_refresh_body_material()
		_refresh_colors()
		return
	if _body_water_mat != null:
		_body_water_mat.set_shader_parameter(&"water_on", true)
		_body_water_mat.set_shader_parameter(&"water_y", water_y)
		_body_water_mat.set_shader_parameter(&"foam_color", foam)
		_body_water_mat.set_shader_parameter(&"tint_color", tint)
	for mat_v: Variant in _water_mats.values():
		var mat: ShaderMaterial = mat_v as ShaderMaterial
		if mat == null:
			continue
		mat.set_shader_parameter(&"water_on", true)
		mat.set_shader_parameter(&"water_y", water_y)
		mat.set_shader_parameter(&"foam_color", foam)
		mat.set_shader_parameter(&"tint_color", tint)


func _should_hide_weapon(anim: String) -> bool:
	if WORK_PROP_ANIMS.has(anim) or HIDE_WEAPON_EXPR_ANIMS.has(anim):
		return true
	if NEUTRAL_WEAPON_ANIMS.has(anim):
		return false
	return ActionMotion.hides_weapon(anim)


func _effective_weapon() -> String:
	return "none" if _should_hide_weapon(_resolved_anim(current_anim)) else weapon_style


func _effective_prop() -> String:
	var resolved: String = _resolved_anim(current_anim)
	if prop_style == "auto" or prop_style.is_empty():
		if WORK_PROP_ANIMS.has(resolved):
			return str(WORK_PROP_ANIMS[resolved])
		return ActionMotion.auto_prop(resolved)
	return prop_style


## Tempel properti terpisah ke titik genggam tangan kanan + arah lengan bawah (anchor indeks 4).
func _apply_prop_frame(f_i: int) -> void:
	if _spr_prop == null or _spr_prop.texture == null or _spr_body == null or _spr_body.texture == null or not _anchors.has("anims"):
		if _spr_prop != null:
			_spr_prop.visible = false
		if _spr_prop_grip != null:
			_spr_prop_grip.visible = false
		if _spr_prop_grip_l != null:
			_spr_prop_grip_l.visible = false
		return
	var pstyle: String = _effective_prop()
	var anims_d: Dictionary = _anchors["anims"] as Dictionary
	var resolved: String = _resolved_anim(current_anim)
	var asset_anim: String = "attack" if ATTACK_VARIANTS.has(resolved) else resolved
	if not anims_d.has(asset_anim):
		_spr_prop.visible = false
		_spr_prop_grip.visible = false
		_spr_prop_grip_l.visible = false
		return
	if pstyle == "potion" and resolved == "use_item" and not ActionMotion.prop_visible(resolved, f_i):
		_spr_prop.visible = false
		_spr_prop_grip.visible = false
		_spr_prop_grip_l.visible = false
		return
	var dirs_a: Array = anims_d[asset_anim] as Array
	if current_dir >= dirs_a.size():
		_spr_prop.visible = false
		_spr_prop_grip.visible = false
		_spr_prop_grip_l.visible = false
		return
	var dir_frames: Array = dirs_a[current_dir] as Array
	if f_i >= dir_frames.size() or not (dir_frames[f_i] is Array):
		_spr_prop.visible = false
		_spr_prop_grip.visible = false
		_spr_prop_grip_l.visible = false
		return
	var fr_a: Array = dir_frames[f_i] as Array
	var in_front_i: int = int(fr_a[2]) if fr_a.size() >= 3 else -1
	if in_front_i < 0 or fr_a.size() < 5:
		_spr_prop.visible = false
		_spr_prop_grip.visible = false
		_spr_prop_grip_l.visible = false
		return
	var fa: float = float(fr_a[4])
	var deg: float = fa
	if pstyle == "potion":
		# Botol tegak; saat tangan naik ke mulut, leher botol miring mengikuti lengan.
		var w: float = wrapf(fa, -180.0, 180.0)
		deg = w * 0.6 if absf(w) < 100.0 else 0.0
	var half_cell: float = float(_spr_body.texture.get_height()) / 16.0
	var local_p: Vector2 = Vector2(float(fr_a[0]) - half_cell, float(fr_a[1]) - half_cell + _spr_body.offset.y)
	var in_front: bool = (in_front_i == 1)
	var two_hand: bool = ActionMotion.is_two_handed_prop(pstyle) and fr_a.size() >= 8
	var local_l: Vector2 = Vector2.ZERO
	if two_hand:
		local_l = Vector2(float(fr_a[5]) - half_cell, float(fr_a[6]) - half_cell + _spr_body.offset.y)
		var shaft: Vector2 = local_l - local_p
		if shaft.length() > 0.5:
			# Sudut layar 0 = atas, searah jarum jam (sama dengan sheet rotasi 24 arah).
			deg = rad_to_deg(atan2(shaft.x, -shaft.y))
		in_front = in_front or int(fr_a[7]) == 1
	_spr_prop.visible = true
	_spr_prop.position = local_p
	_spr_prop.frame = posmod(int(roundf(deg / 15.0)), 24)
	_spr_prop.z_index = 5 if in_front else -2
	_spr_prop_grip.position = local_p
	_spr_prop_grip.visible = in_front
	_spr_prop_grip_l.position = local_l
	_spr_prop_grip_l.visible = two_hand and int(fr_a[7]) == 1

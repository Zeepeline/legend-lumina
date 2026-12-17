@tool
class_name V2ItemCatalog
extends RefCounted
## Katalog item busana V2: memuat semua V2ItemDef dari items/defs/, palet, dan preset outfit.
## Dipakai bersama runtime (ModularCharacterV2) dan tool bake, jadi tidak ada daftar item hardcode.

const DEFS_DIR: String = "res://assets/rig_3d_v2/items/defs/"
const PALETTES_PATH: String = "res://assets/rig_3d_v2/items/palettes.json"
const PRESETS_PATH: String = "res://assets/rig_3d_v2/items/outfit_presets.json"
## Outfit per skin dan per NPC (nama node). Nilai = {"preset": id} + override slot/warna opsional.
const OUTFITS_PATH: String = "res://assets/rig_3d_v2/items/outfits.json"
## Warna kulit (pengali warna dasar) dan warna mata badan V2.
const BODY_TONES_PATH: String = "res://assets/rig_3d_v2/items/body_tones.json"
const FALLBACK_PALETTE: String = "forest"
const VALID_BODY_TYPES: PackedStringArray = ["normal", "athletic", "slim", "child", "heavy", "hulking"]
const CROWD_FIELDS: PackedStringArray = [
	"body_type", "hair", "hair_color",
	"top", "top_color", "bottom", "bottom_color",
	"boots", "boots_color", "skin", "eyes", "weapon_color"
]

static var _defs: Array[V2ItemDef] = []
static var _by_id: Dictionary = {}
static var _palettes: Dictionary = {}
static var _presets: Dictionary = {}
static var _outfits: Dictionary = {}
static var _crowd_pools: Dictionary = {}
static var _body_tones: Dictionary = {}
static var _outfit_cache: Dictionary = {}
static var _loaded: bool = false


static func reload() -> void:
	_loaded = false
	_outfit_cache.clear()
	_ensure_loaded()


static func all_defs() -> Array[V2ItemDef]:
	_ensure_loaded()
	return _defs


static func defs_for_slot(slot: String) -> Array[V2ItemDef]:
	_ensure_loaded()
	var out: Array[V2ItemDef] = []
	for d: V2ItemDef in _defs:
		if d.slot == slot:
			out.append(d)
	return out


static func get_def(item_id: String) -> V2ItemDef:
	_ensure_loaded()
	return _by_id.get(StringName(item_id)) as V2ItemDef


## Item untuk slot + gaya runtime, mis. ("hair", "long") -> hair_long. null bila "none"/tidak ada.
static func find(slot: String, style: String) -> V2ItemDef:
	if style == "" or style == "none":
		return null
	return get_def("%s_%s" % [slot, style])


static func styles_for_slot(slot: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for d: V2ItemDef in defs_for_slot(slot):
		out.append(d.style)
	return out


static func palette(color_id: String) -> Array:
	_ensure_loaded()
	return _palettes.get(color_id, _palettes.get(FALLBACK_PALETTE, [])) as Array


static func has_palette(id: String) -> bool:
	_ensure_loaded()
	return _palettes.has(id)


static func palette_ids() -> PackedStringArray:
	_ensure_loaded()
	return PackedStringArray(_palettes.keys())


static func preset(preset_id: String) -> Dictionary:
	_ensure_loaded()
	return _presets.get(preset_id, {}) as Dictionary


static func preset_ids() -> PackedStringArray:
	_ensure_loaded()
	return PackedStringArray(_presets.keys())


## Outfit dari tabel: entri NPC (nama node) menang atas entri skin. {} bila keduanya tidak terdaftar.
## Bila npc_key tidak terdaftar di npcs namun skin punya crowd_pools, variasi deterministik FNV-1a diterapkan.
static func outfit_config(skin: String, npc_key: String = "") -> Dictionary:
	_ensure_loaded()
	var cache_key: String = skin + "\u001f" + npc_key
	if _outfit_cache.has(cache_key):
		return _outfit_cache[cache_key] as Dictionary
	var out: Dictionary = {}
	var npcs: Dictionary = _outfits.get("npcs", {}) as Dictionary
	if not npc_key.is_empty() and npcs.has(npc_key):
		var npc_entry: Dictionary = npcs.get(npc_key, {}) as Dictionary
		if not npc_entry.is_empty():
			out = preset(str(npc_entry.get("preset", ""))).duplicate()
			out.merge(npc_entry, true)
			out.erase("preset")
	else:
		var skins: Dictionary = _outfits.get("skins", {}) as Dictionary
		var entry: Dictionary = skins.get(skin, {}) as Dictionary
		if not entry.is_empty():
			out = preset(str(entry.get("preset", ""))).duplicate()
			out.merge(entry, true)
			out.erase("preset")
			if not npc_key.is_empty() and _crowd_pools.has(skin):
				_apply_crowd_variation(out, skin, npc_key)
	out.make_read_only()
	_outfit_cache[cache_key] = out
	return out


## Hash FNV-1a 32-bit deterministik lintas platform untuk variasi NPC kerumunan.
static func _fnv1a_32(seed_str: String) -> int:
	var h: int = 2166136261
	var bytes: PackedByteArray = seed_str.to_utf8_buffer()
	for b: int in bytes:
		h = ((h ^ int(b)) * 16777619) & 0xffffffff
	return h


static func _is_valid_crowd_value(field: String, val: String) -> bool:
	match field:
		"body_type":
			return VALID_BODY_TYPES.has(val)
		"hair", "top", "bottom", "boots":
			return val == "none" or find(field, val) != null
		"hair_color", "top_color", "bottom_color", "boots_color", "weapon_color":
			return _palettes.has(val)
		"skin":
			return val.is_empty() or (_body_tones.get("skin", {}) as Dictionary).has(val)
		"eyes":
			return val.is_empty() or (_body_tones.get("eyes", {}) as Dictionary).has(val)
		_:
			return false


static func _apply_crowd_variation(cfg: Dictionary, skin: String, npc_key: String) -> void:
	var raw_pool: Variant = _crowd_pools.get(skin, null)
	if not raw_pool is Dictionary:
		return
	var pool: Dictionary = raw_pool as Dictionary
	for field: String in CROWD_FIELDS:
		if not pool.has(field):
			continue
		var raw_opts: Variant = pool.get(field, null)
		if not raw_opts is Array:
			continue
		var valid_opts: Array[String] = []
		for opt: Variant in raw_opts as Array:
			var val: String = str(opt)
			if _is_valid_crowd_value(field, val) and not valid_opts.has(val):
				valid_opts.append(val)
		if valid_opts.is_empty():
			continue
		var idx: int = _fnv1a_32(npc_key + "|" + field) % valid_opts.size()
		if field == "bottom_color":
			var top_col: String = str(cfg.get("top_color", ""))
			if valid_opts[idx] == top_col and valid_opts.size() >= 2:
				idx = (idx + 1) % valid_opts.size()
		cfg[field] = valid_opts[idx]
	if bool(pool.get("sync_boots_to_top", false)):
		var top_color: String = str(cfg.get("top_color", ""))
		if _palettes.has(top_color):
			cfg["boots_color"] = top_color


static func has_npc_outfit(npc_key: String) -> bool:
	_ensure_loaded()
	return (_outfits.get("npcs", {}) as Dictionary).has(npc_key)


## Pengali warna kulit; putih = kulit dasar.
static func skin_tint(skin_id: String) -> Color:
	_ensure_loaded()
	return Color(str((_body_tones.get("skin", {}) as Dictionary).get(skin_id, "#ffffff")))


## Warna mata; transparan = mata dasar.
static func eye_color(eye_id: String) -> Color:
	_ensure_loaded()
	return Color(str((_body_tones.get("eyes", {}) as Dictionary).get(eye_id, "#00000000")))


## Warna garis tepi layer busana, diturunkan dari warna bayangan paletnya.
static func outline_color(shadow: Color) -> Color:
	return shadow.darkened(0.32).lerp(Color(0.18, 0.14, 0.28, 1.0), 0.22)


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	_load_defs()
	_palettes = _load_palettes()
	_presets = _load_json(PRESETS_PATH)
	_outfits = _load_json(OUTFITS_PATH)
	_crowd_pools = _outfits.get("crowd_pools", {}) as Dictionary
	_body_tones = _load_json(BODY_TONES_PATH)


static func _load_defs() -> void:
	_defs.clear()
	_by_id.clear()
	# list_directory memetakan .remap di build ekspor, jadi aman di editor maupun game.
	for f: String in ResourceLoader.list_directory(DEFS_DIR):
		if not f.ends_with(".tres"):
			continue
		var d: V2ItemDef = ResourceLoader.load(DEFS_DIR + f) as V2ItemDef
		if d == null or d.id == &"":
			push_warning("V2ItemCatalog: definisi item tidak valid: %s" % f)
			continue
		if _by_id.has(d.id):
			push_warning("V2ItemCatalog: ID item ganda: %s" % d.id)
			continue
		_defs.append(d)
		_by_id[d.id] = d
	_defs.sort_custom(func(a: V2ItemDef, b: V2ItemDef) -> bool:
		var sa: int = V2ItemDef.SLOTS.find(a.slot)
		var sb: int = V2ItemDef.SLOTS.find(b.slot)
		return sa < sb if sa != sb else a.order < b.order)


static func _load_palettes() -> Dictionary:
	var out: Dictionary = {}
	var raw: Dictionary = _load_json(PALETTES_PATH)
	for k: String in raw.keys():
		var cols: Array = []
		for hex: Variant in raw[k] as Array:
			cols.append(Color(str(hex)))
		out[k] = cols
	return out


static func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("V2ItemCatalog: file data tidak ada: %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed as Dictionary if parsed is Dictionary else {}

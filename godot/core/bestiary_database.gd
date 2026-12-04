class_name BestiaryDatabase
extends RefCounted

const ENTRIES: Array[Dictionary] = [
	# Monster Liar (16)
	{"id": &"bat", "res": preload("res://data/enemies/bat.tres"), "map_key": "map_forest", "holy_weak": false},
	{"id": &"bee", "res": preload("res://data/enemies/bee.tres"), "map_key": "map_meadow", "holy_weak": false},
	{"id": &"snake", "res": preload("res://data/enemies/snake.tres"), "map_key": "map_forest", "holy_weak": false},
	{"id": &"shroom", "res": preload("res://data/enemies/shroom.tres"), "map_key": "map_forest", "holy_weak": false},
	{"id": &"boar", "res": preload("res://data/enemies/boar.tres"), "map_key": "map_training_glade", "holy_weak": false},
	{"id": &"plant", "res": preload("res://data/enemies/plant.tres"), "map_key": "map_meadow", "holy_weak": false},
	{"id": &"frog", "res": preload("res://data/enemies/frog.tres"), "map_key": "map_lake", "holy_weak": false},
	{"id": &"wisp", "res": preload("res://data/enemies/wisp.tres"), "map_key": "map_lake", "holy_weak": true},
	{"id": &"skel", "res": preload("res://data/enemies/skel.tres"), "map_key": "map_cave", "holy_weak": false},
	{"id": &"ghost", "res": preload("res://data/enemies/ghost.tres"), "map_key": "map_deepwood", "holy_weak": true},
	{"id": &"slaver", "res": preload("res://data/enemies/slaver.tres"), "map_key": "map_road", "holy_weak": false},
	{"id": &"bandit_archer", "res": preload("res://data/enemies/bandit_archer.tres"), "map_key": "map_deepwood", "holy_weak": false},
	{"id": &"mimic", "res": preload("res://data/enemies/mimic.tres"), "map_key": "map_cave", "holy_weak": false},
	{"id": &"golem", "res": preload("res://data/enemies/golem.tres"), "map_key": "map_cave", "holy_weak": false},
	{"id": &"salam", "res": preload("res://data/enemies/salam.tres"), "map_key": "map_snow", "holy_weak": false},
	{"id": &"golemi", "res": preload("res://data/enemies/golemi.tres"), "map_key": "map_snow", "holy_weak": false},
	# Penguasa & Bos (7)
	{"id": &"squeen", "res": preload("res://data/enemies/squeen.tres"), "map_key": "map_deepwood", "holy_weak": false},
	{"id": &"gsnake", "res": preload("res://data/enemies/gsnake.tres"), "map_key": "map_river", "holy_weak": false},
	{"id": &"slaver_captain", "res": preload("res://data/enemies/slaver_captain.tres"), "map_key": "map_arena", "holy_weak": false},
	{"id": &"golemk", "res": preload("res://data/enemies/golemk.tres"), "map_key": "map_cave", "holy_weak": false},
	{"id": &"samurai", "res": preload("res://data/enemies/samurai.tres"), "map_key": "map_meadow", "holy_weak": false},
	{"id": &"witch", "res": preload("res://data/enemies/witch.tres"), "map_key": "map_swamp", "holy_weak": false},
	{"id": &"kryos", "res": preload("res://data/enemies/kryos.tres"), "map_key": "map_snow", "holy_weak": false},
]

const FALLBACK_RIG_PORTRAIT: Texture2D = preload("res://assets/art/monsters/esh_slaver.png")
static var _rig_preview_cache: Dictionary = {}


static func _pixel_kit_preview_texture(rig_skin: String) -> Texture2D:
	var resolved: String = str(EnemyBase.PIXEL_KIT_SKIN_UPGRADES.get(rig_skin, rig_skin))
	if _rig_preview_cache.has(resolved):
		return _rig_preview_cache[resolved] as Texture2D
	var meta_path: String = "res://assets/rig/%s/anim_meta.json" % resolved
	var sheet_path: String = "res://assets/rig/%s/sheet.png" % resolved
	if not FileAccess.file_exists(meta_path) or not ResourceLoader.exists(sheet_path):
		return null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
	if not (parsed is Dictionary):
		return null
	var meta: Dictionary = parsed as Dictionary
	var sheet_tex: Texture2D = ResourceLoader.load(sheet_path) as Texture2D
	if sheet_tex == null:
		return null
	var region: Rect2 = Rect2(0.0, 0.0, float(int(meta.get("cell", 88))), float(int(meta.get("cell", 88))))
	if meta.has("packed") and meta.has("rects"):
		var packed: Dictionary = meta["packed"] as Dictionary
		var rects: Array = meta["rects"] as Array
		if packed.has("S_idle"):
			var idx_list: Array = packed["S_idle"] as Array
			if not idx_list.is_empty():
				var r: Array = rects[int(idx_list[0])] as Array
				region = Rect2(float(r[1]), float(r[2]), maxf(1.0, float(r[3])), maxf(1.0, float(r[4])))
	var at: AtlasTexture = AtlasTexture.new()
	at.atlas = sheet_tex
	at.region = region
	_rig_preview_cache[resolved] = at
	return at


static func is_discovered(gs: GameStateStore, entry: Dictionary) -> bool:
	if gs == null:
		return false
	var eid: StringName = entry["id"] as StringName
	if gs.get_enemy_kills(eid) > 0:
		return true
	var ed: EnemyData = entry["res"] as EnemyData
	if ed != null and ed.is_boss and not String(ed.boss_flag).is_empty():
		if bool(gs.get_flag(ed.boss_flag, false)):
			return true
	return false


static func effective_kills(gs: GameStateStore, entry: Dictionary) -> int:
	if gs == null:
		return 0
	var eid: StringName = entry["id"] as StringName
	var k: int = gs.get_enemy_kills(eid)
	if k > 0:
		return k
	var ed: EnemyData = entry["res"] as EnemyData
	if ed != null and ed.is_boss and not String(ed.boss_flag).is_empty():
		if bool(gs.get_flag(ed.boss_flag, false)):
			return 1
	return 0


static func discovered_count(gs: GameStateStore) -> int:
	var n: int = 0
	for entry: Dictionary in ENTRIES:
		if is_discovered(gs, entry):
			n += 1
	return n


static func preview_texture(ed: EnemyData) -> Texture2D:
	if ed == null:
		return null
	if not ed.rig_skin.is_empty():
		var rig_preview: Texture2D = _pixel_kit_preview_texture(ed.rig_skin)
		if rig_preview != null:
			return rig_preview
	var tex: Texture2D = ed.sprite_sheet
	var fsize: Vector2i = ed.frame_size
	if tex == null:
		tex = FALLBACK_RIG_PORTRAIT
		fsize = Vector2i(76, 50)
	var at: AtlasTexture = AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2(0.0, 0.0, float(fsize.x), float(fsize.y))
	return at

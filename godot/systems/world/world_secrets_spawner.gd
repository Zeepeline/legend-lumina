class_name WorldSecretsSpawner
extends RefCounted
## Penebar sudut eksplorasi cozy & objek tebas di Benua Lumina (R-03 & T-23):
## - 5 Batu Prasasti Lumina ber-lore di lake, meadow, road, snow, dan deepwood (T-23)
## - Klaster guci, peti kayu kecil, dan semak liar yang bisa ditebas (R-03)
##   di village, forest, meadow, river, dan road tanpa mengganggu jalur NPC atau pintu.

const RUNESTONE_TEX: Texture2D = preload("res://assets/art/props/prop_runestone.png")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")
const CHEST_PATH: String = "res://systems/world/chest.tscn"

static var _shared_runestone_shimmer_mat: ShaderMaterial = null


static func get_shared_runestone_shimmer_material() -> ShaderMaterial:
	if _shared_runestone_shimmer_mat == null:
		var smat: ShaderMaterial = ShaderMaterial.new()
		smat.shader = SHIMMER_SHADER
		smat.set_shader_parameter(&"shine_color", Color(0.54, 0.94, 1.0, 1.0))
		smat.set_shader_parameter(&"shine_strength", 0.34)
		smat.set_shader_parameter(&"cycle_seconds", 4.4)
		smat.set_shader_parameter(&"pulse_strength", 0.14)
		_shared_runestone_shimmer_mat = smat
	return _shared_runestone_shimmer_mat


class RunestoneShimmerSync extends Node:
	var target_sprite: Sprite2D = null
	var read_flag: String = ""

	func _enter_tree() -> void:
		if EventsBus.ref != null:
			if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
				EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
			if not EventsBus.ref.quest_updated.is_connected(_refresh):
				EventsBus.ref.quest_updated.connect(_refresh)
		_refresh()

	func _exit_tree() -> void:
		if EventsBus.ref != null:
			if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
				EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
			if EventsBus.ref.quest_updated.is_connected(_refresh):
				EventsBus.ref.quest_updated.disconnect(_refresh)

	func _on_quality_changed(_high: bool) -> void:
		_refresh()

	func _refresh() -> void:
		if target_sprite == null or not is_instance_valid(target_sprite):
			return
		var gs: GameStateStore = GameStateStore.ref
		var high_q: bool = gs == null or gs.visual_quality_high
		var is_read: bool = gs != null and not read_flag.is_empty() and bool(gs.flags.get(read_flag, false))
		target_sprite.material = WorldSecretsSpawner.get_shared_runestone_shimmer_material() if (high_q and not is_read) else null

## T-25: Peti rahasia tersembunyi di balik kanopi pohon rimbun (peek_through.gdshader)
const CANOPY_CHESTS: Dictionary = {
	&"forest": {
		"name": "ForestCanopyChest",
		"chest_id": &"forest_canopy_secret",
		"pos": Vector2(527.0, 378.0),
		"item": &"hi_potion",
		"qty": 1,
		"gold": 40,
	},
	&"deepwood": {
		"name": "DeepwoodCanopyChest",
		"chest_id": &"deepwood_canopy_secret",
		"pos": Vector2(749.0, 248.0),
		"item": &"shard",
		"qty": 2,
		"gold": 55,
	},
}

const RUNESTONES: Dictionary = {
	&"lake": {
		"id": &"runestone_lake",
		"pos": Vector2(994.0, 466.0),
		"title_key": "ui_runestone_lake_title",
		"line_keys": ["rune_lake_1", "rune_lake_2"],
		"extra_lines": [
			"Di sisi bawah prasasti terukir lambang obor kecil yang persis sama dengan pola kepingan lencana kuningan tua, pertanda pulau Kuil Penjaga Cahaya memang peninggalan Ordo tersebut.",
		],
		"flag": "runestone_lake_read",
	},
	&"meadow": {
		"id": &"runestone_meadow",
		"pos": Vector2(432.0, 344.0),
		"title_key": "ui_runestone_meadow_title",
		"line_keys": ["rune_meadow_1", "rune_meadow_2"],
		"extra_lines": [
			"Di pangkal batu terselip catatan kapur Pengintai Lintang dari Balai Pemburu Tapak Senja: arah timur menuju Gua Batu belakangan kerap didatangi penambang gelap.",
		],
		"flag": "runestone_meadow_read",
	},
	&"road": {
		"id": &"runestone_road",
		"pos": Vector2(396.0, 1796.0),
		"title_key": "ui_runestone_road_title",
		"line_keys": ["rune_road_1", "rune_road_2"],
		"extra_lines": [
			"Goresan kapur terbaru di sisi tonggak mencatat antrean gerobak gandum dari Desa Pertanian serta pemeriksaan ketat Kapten Bratasena di Gerbang Kota Lumina.",
		],
		"flag": "runestone_road_read",
	},
	&"snow": {
		"id": &"runestone_snow",
		"pos": Vector2(698.0, 1054.0),
		"title_key": "ui_runestone_snow_title",
		"line_keys": ["rune_snow_1", "rune_snow_2"],
		"extra_lines": [
			"Di balik lapisan bunga es tampak pahatan sosok penjaga berobor yang mengingatkan pada kisah Selene enam belas tahun silam.",
		],
		"flag": "runestone_snow_read",
	},
	&"deepwood": {
		"id": &"runestone_aurel",
		"pos": Vector2(1460.0, 268.0),
		"title_key": "ui_runestone_aurel_title",
		"line_keys": ["rune_aurel_1", "rune_aurel_2", "rune_aurel_3"],
		"extra_lines": [
			"Lumut lumen di sisi luar prasasti tampak meredup kering, gejala ekologi yang sama dengan temuan Nimas di Desa Rempah dan catatan Kinanti di Distrik Akademi.",
		],
		"flag": "runestone_aurel_read",
	},
}

const DESTRUCTIBLE_CLUSTERS: Dictionary = {
	&"village": [
		{"pos": Vector2(604.0, 926.0), "kind": "pot"},
		{"pos": Vector2(620.0, 932.0), "kind": "pot"},
		{"pos": Vector2(610.0, 944.0), "kind": "crate"},
		{"pos": Vector2(648.0, 924.0), "kind": "bush"},
		{"pos": Vector2(664.0, 930.0), "kind": "bush"},
		{"pos": Vector2(544.0, 174.0), "kind": "crate"},
		{"pos": Vector2(560.0, 178.0), "kind": "pot"},
	],
	&"forest": [
		{"pos": Vector2(468.0, 152.0), "kind": "bush"},
		{"pos": Vector2(484.0, 160.0), "kind": "bush"},
		{"pos": Vector2(474.0, 174.0), "kind": "crate"},
		{"pos": Vector2(568.0, 176.0), "kind": "bush"},
		{"pos": Vector2(584.0, 182.0), "kind": "bush"},
	],
	&"meadow": [
		{"pos": Vector2(296.0, 384.0), "kind": "bush"},
		{"pos": Vector2(280.0, 386.0), "kind": "bush"},
		{"pos": Vector2(280.0, 402.0), "kind": "crate"},
		{"pos": Vector2(296.0, 408.0), "kind": "pot"},
	],
	&"river": [
		{"pos": Vector2(352.0, 368.0), "kind": "bush"},
		{"pos": Vector2(368.0, 374.0), "kind": "crate"},
		{"pos": Vector2(382.0, 368.0), "kind": "pot"},
	],
	&"road": [
		{"pos": Vector2(496.0, 1784.0), "kind": "crate"},
		{"pos": Vector2(512.0, 1790.0), "kind": "pot"},
		{"pos": Vector2(502.0, 1802.0), "kind": "pot"},
	],
}


const LIGHT_SHRINES: Dictionary = {
	&"deepwood": {"id": &"shrine_deepwood", "pos": Vector2(2288.0, 384.0)},
	&"swamp": {"id": &"shrine_swamp", "pos": Vector2(604.0, 132.0)},
	&"snow": {"id": &"shrine_snow", "pos": Vector2(602.0, 1068.0)},
}

const STANDALONE_SHRINES: Dictionary = {
	"res://maps/cave.tscn": {"id": &"shrine_cave", "pos": Vector2(106.0, 796.0)},
}


static func attach_to_region(chunk: Node2D, rid: StringName) -> void:
	if chunk == null:
		return
	var ys: Node2D = chunk.get_node_or_null("YSorted") as Node2D
	var target: Node2D = ys if ys != null else chunk

	if RUNESTONES.has(rid):
		var cfg: Dictionary = RUNESTONES[rid] as Dictionary
		_spawn_runestone(target, cfg)

	if LIGHT_SHRINES.has(rid):
		var scfg: Dictionary = LIGHT_SHRINES[rid] as Dictionary
		_spawn_light_shrine(target, scfg)

	var region_path: String = WorldLayout.path_from_id(rid)
	_spawn_light_trace_if_matching(target, region_path)

	if CANOPY_CHESTS.has(rid):
		_spawn_secret_chest(target, CANOPY_CHESTS[rid] as Dictionary)

	if DESTRUCTIBLE_CLUSTERS.has(rid):
		var list: Array = DESTRUCTIBLE_CLUSTERS[rid] as Array
		for i: int in list.size():
			var item: Dictionary = list[i] as Dictionary
			var dp_name: String = "SecretDestructible_%s_%d" % [String(rid), i]
			if target.get_node_or_null(dp_name) != null:
				continue
			var dp: DestructibleProp = DestructibleProp.new()
			dp.name = dp_name
			dp.position = item["pos"] as Vector2
			dp.configure(str(item["kind"]), false)
			target.add_child(dp)

	WorldMicroPoiSpawner.attach_to_region(chunk, rid)


static func attach_standalone_map(map_root: Node2D, map_path: String) -> void:
	if map_root == null:
		return
	var ys: Node2D = map_root.get_node_or_null("YSorted") as Node2D
	var target: Node2D = ys if ys != null else map_root
	if STANDALONE_SHRINES.has(map_path):
		var scfg: Dictionary = STANDALONE_SHRINES[map_path] as Dictionary
		_spawn_light_shrine(target, scfg)
	if map_path == "res://maps/interiors/home.tscn" and target.get_node_or_null("HomesteadController") == null:
		var hc: HomesteadController = HomesteadController.new()
		target.add_child(hc)
	if map_path == "res://maps/interiors/home_gallery.tscn" and target.get_node_or_null("GalleryController") == null:
		var gc: GalleryController = GalleryController.new()
		target.add_child(gc)
	if map_path == "res://maps/cave.tscn":
		_spawn_cave_cracked_secret(target)
	_spawn_light_trace_if_matching(target, map_path)
	WorldMicroPoiSpawner.attach_standalone_map(map_root, map_path)


static func _spawn_secret_chest(parent_node: Node2D, cfg: Dictionary) -> void:
	var cname: String = str(cfg["name"])
	if parent_node.get_node_or_null(cname) != null:
		return
	var ch: ChestProp = (ResourceLoader.load(CHEST_PATH) as PackedScene).instantiate() as ChestProp
	if ch == null:
		return
	ch.name = cname
	ch.position = cfg["pos"] as Vector2
	ch.chest_id = cfg["chest_id"] as StringName
	ch.reward_item_id = cfg["item"] as StringName
	ch.reward_qty = int(cfg["qty"])
	ch.reward_gold = int(cfg["gold"])
	parent_node.add_child(ch)


static func _spawn_cave_cracked_secret(parent_node: Node2D) -> void:
	if parent_node.get_node_or_null("CaveCrackedSecretChest") == null:
		_spawn_secret_chest(parent_node, {
			"name": "CaveCrackedSecretChest",
			"chest_id": &"cave_cracked_secret",
			"pos": Vector2(246.0, 408.0),
			"item": &"shard",
			"qty": 2,
			"gold": 65,
		})
	var hidden_chest: Node2D = parent_node.get_node_or_null("CaveCrackedSecretChest") as Node2D
	if parent_node.get_node_or_null("CaveCrackedWall") == null:
		var cw: DestructibleProp = DestructibleProp.new()
		cw.name = "CaveCrackedWall"
		cw.position = Vector2(256.0, 408.0)
		cw.configure("cracked_wall", true, &"cave_cracked_wall_broken", 2)
		cw.link_hidden_secret(hidden_chest)
		parent_node.add_child(cw)


static func _spawn_light_shrine(parent_node: Node2D, scfg: Dictionary) -> void:
	var sname: String = "LightShrine_%s" % String(scfg["id"])
	if parent_node.get_node_or_null(sname) != null:
		return
	var shrine: LightShrine = LightShrine.new()
	shrine.name = sname
	shrine.position = scfg["pos"] as Vector2
	shrine.configure(scfg["id"] as StringName)
	parent_node.add_child(shrine)


static func _spawn_light_trace_if_matching(parent_node: Node2D, map_path: String) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.lost_gold_amount <= 0 or map_path.is_empty():
		return
	if gs.lost_gold_map != map_path:
		return
	var existing: Node = parent_node.get_node_or_null("LightTrace")
	if existing != null:
		existing.queue_free()
	var tr_node: LightTrace = LightTrace.new()
	tr_node.position = gs.lost_gold_pos
	parent_node.add_child(tr_node)


static func _spawn_runestone(parent_node: Node2D, cfg: Dictionary) -> void:
	var stone_name: String = "AncientRunestone_%s" % String(cfg["id"])
	if parent_node.get_node_or_null(stone_name) != null:
		return
	var body: StaticBody2D = StaticBody2D.new()
	body.name = stone_name
	body.position = cfg["pos"] as Vector2
	body.collision_layer = 1
	body.collision_mask = 0

	var bcs: CollisionShape2D = CollisionShape2D.new()
	var bsh: RectangleShape2D = RectangleShape2D.new()
	bsh.size = Vector2(14.0, 8.0)
	bcs.shape = bsh
	bcs.position = Vector2(0.0, -3.0)
	body.add_child(bcs)

	var sp: Sprite2D = Sprite2D.new()
	sp.name = "Sprite"
	sp.texture = RUNESTONE_TEX
	sp.offset = Vector2(0.0, -13.0)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var gs_r: GameStateStore = GameStateStore.ref
	var r_flag: String = str(cfg.get("flag", ""))
	var is_read: bool = gs_r != null and not r_flag.is_empty() and bool(gs_r.flags.get(r_flag, false))
	var high_q: bool = gs_r == null or gs_r.visual_quality_high
	if high_q and not is_read:
		sp.material = get_shared_runestone_shimmer_material()
	body.add_child(sp)

	var r_sync: RunestoneShimmerSync = RunestoneShimmerSync.new()
	r_sync.name = "RunestoneShimmerSync"
	r_sync.target_sprite = sp
	r_sync.read_flag = r_flag
	body.add_child(r_sync)

	var rp: ReadableProp = ReadableProp.new()
	rp.name = "ReadableProp"
	rp.collision_layer = 64
	rp.collision_mask = 0
	var raw_lines: Array = cfg["line_keys"] as Array
	var packed_lines: PackedStringArray = PackedStringArray()
	for lk: Variant in raw_lines:
		packed_lines.append(str(lk))
	var extra_lines: Array = cfg.get("extra_lines", []) as Array
	for ex: Variant in extra_lines:
		packed_lines.append(ContinentGeography.sanitize_text(str(ex)))
	rp.configure(
		cfg["id"] as StringName,
		str(cfg["title_key"]),
		false,
		packed_lines,
		"prompt_read_runestone",
		str(cfg["flag"]),
		15
	)
	var ics: CollisionShape2D = CollisionShape2D.new()
	var ish: CircleShape2D = CircleShape2D.new()
	ish.radius = 22.0
	ics.shape = ish
	ics.position = Vector2(0.0, -6.0)
	rp.add_child(ics)
	body.add_child(rp)

	parent_node.add_child(body)

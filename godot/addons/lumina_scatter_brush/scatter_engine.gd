@tool
class_name LuminaScatterEngine
extends RefCounted
## Mesin penempatan & penghapusan vegetasi/prop alam Legenda Lumina.
## Mematuhi aturan terrain, jarak aman bangunan/jembatan/portal/ladang, dan sightline pohon.

const SPROUT_TREE_SCENE_PATH: String = "res://systems/world/sprout_tree.tscn"
const NATURE_PROP_SCRIPT_PATH: String = "res://systems/world/nature_prop.gd"
const BRIDGES_DATA_PATH: String = "res://core/bridges_data.gd"
const MEADOW_KIT_PATH: String = "res://systems/world/meadow_biome_kit_spawner.gd"
const SNOW_KIT_PATH: String = "res://systems/world/snow_biome_kit_spawner.gd"
const WATERWAYS_KIT_PATH: String = "res://systems/world/waterways_biome_kit_spawner.gd"

const PRESET_DEFS: Array[Dictionary] = [
	{
		"id": "grass_tuft",
		"label": "Rumput Pendek & Bunga",
		"prefix": "NatGrass",
		"default_gap": 12.0,
		"pad": 7.0,
		"is_tree": false,
		"is_deco": false,
	},
	{
		"id": "grass_mid",
		"label": "Rumput Sedang (Y-Sort)",
		"prefix": "NatGrass",
		"default_gap": 14.0,
		"pad": 8.0,
		"is_tree": false,
		"is_deco": false,
	},
	{
		"id": "reed_plume",
		"label": "Ilalang Tinggi (Darat)",
		"prefix": "NatReed",
		"default_gap": 16.0,
		"pad": 9.0,
		"is_tree": false,
		"is_deco": false,
	},
	{
		"id": "reed_cattail",
		"label": "Gelagah Air (Tepi Dangkal)",
		"prefix": "NatReed",
		"default_gap": 14.0,
		"pad": 6.0,
		"is_tree": false,
		"is_deco": false,
	},
	{
		"id": "bush",
		"label": "Semak Organik",
		"prefix": "NatBush",
		"default_gap": 18.0,
		"pad": 9.0,
		"is_tree": false,
		"is_deco": false,
	},
	{
		"id": "rock",
		"label": "Batu Alam",
		"prefix": "NatRock",
		"default_gap": 20.0,
		"pad": 10.0,
		"is_tree": false,
		"is_deco": false,
	},
	{
		"id": "tree",
		"label": "Pohon (SproutTree)",
		"prefix": "NatTree",
		"default_gap": 42.0,
		"pad": 12.0,
		"is_tree": true,
		"is_deco": false,
	},
	{
		"id": "ground_deco",
		"label": "Bunga Lantai (GroundDeco)",
		"prefix": "Deco",
		"default_gap": 16.0,
		"pad": 0.0,
		"is_tree": false,
		"is_deco": true,
	},
]

const BIOME_LABELS: Array[Dictionary] = [
	{"id": "auto", "label": "Otomatis (Ikuti Peta)"},
	{"id": "spring", "label": "Desa / Danau / Musim Semi"},
	{"id": "forest", "label": "Hutan / Rimba"},
	{"id": "river", "label": "Sungai / Sakura"},
	{"id": "dry", "label": "Padang Angin / Jalan Raya"},
	{"id": "snow", "label": "Puncak Beku / Salju"},
	{"id": "swamp", "label": "Rawa Senja"},
	{"id": "city", "label": "Kota Lumina"},
]

const GROUND_DECO_TILES: Array[Vector2i] = [
	Vector2i(0, 7), Vector2i(1, 7), Vector2i(2, 7), Vector2i(3, 7),
	Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7),
	Vector2i(8, 7), Vector2i(13, 7), Vector2i(14, 7), Vector2i(15, 7),
	Vector2i(0, 8), Vector2i(1, 8), Vector2i(2, 8), Vector2i(3, 8),
]

const TREE_CANOPY_FRAMES: int = 8
const TREE_SIDE_INSET: float = 7.0
const TREE_TOP_INSET: float = 5.0
const TREE_BOTTOM_INSET: float = 9.0

static var _const_cache: Dictionary = {}
static var _tree_scene_cache: PackedScene = null
static var _nature_script_cache: GDScript = null


static func get_preset_list() -> Array[Dictionary]:
	return PRESET_DEFS


static func get_preset_def(preset_id: String) -> Dictionary:
	for p: Dictionary in PRESET_DEFS:
		if str(p["id"]) == preset_id:
			return p
	return PRESET_DEFS[0]


static func get_biome_list() -> Array[Dictionary]:
	return BIOME_LABELS


static func detect_region_id(scene_root: Node) -> String:
	if scene_root == null:
		return ""
	if not scene_root.scene_file_path.is_empty():
		return scene_root.scene_file_path.get_file().get_basename().to_lower()
	return str(scene_root.name).to_lower()


static func detect_biome(scene_root: Node) -> String:
	var rid: String = detect_region_id(scene_root)
	if rid.begins_with("k"):
		return "city"
	match rid:
		"forest", "deepwood":
			return "forest"
		"river":
			return "river"
		"meadow", "road":
			return "dry"
		"snow":
			return "snow"
		"swamp":
			return "swamp"
		_:
			return "spring"


static func resolve_biome(scene_root: Node, selected_biome: String) -> String:
	if selected_biome.is_empty() or selected_biome == "auto":
		return detect_biome(scene_root)
	return selected_biome


static func build_context(scene_root: Node) -> Dictionary:
	var ctx: Dictionary = {
		"root": scene_root,
		"region_id": detect_region_id(scene_root),
		"terrain": null,
		"deco": null,
		"ysorted": null,
		"map_rect": Rect2(-2000.0, -2000.0, 8000.0, 8000.0),
		"farm_cells": {},
		"forbidden_rects": [] as Array[Rect2],
		"forbidden_pts": [] as Array[Vector2],
		"placed_nature": [] as Array[Vector2],
		"placed_trees": [] as Array[Vector2],
		"sightline_targets": [] as Array[Vector2],
	}
	if scene_root == null:
		return ctx

	var rid: String = str(ctx["region_id"])
	var terrain: TileMapLayer = scene_root.get_node_or_null(^"GroundTerrain") as TileMapLayer
	var deco: TileMapLayer = scene_root.get_node_or_null(^"GroundDeco") as TileMapLayer
	var ysorted: Node = scene_root.get_node_or_null(^"YSorted")
	if ysorted == null:
		ysorted = scene_root
	ctx["terrain"] = terrain
	ctx["deco"] = deco
	ctx["ysorted"] = ysorted

	if terrain != null:
		var used: Rect2i = terrain.get_used_rect()
		if used.size.x > 0 and used.size.y > 0:
			ctx["map_rect"] = Rect2(
				float(used.position.x * 16),
				float(used.position.y * 16),
				float(used.size.x * 16),
				float(used.size.y * 16)
			)

	var farm_cells: Dictionary = ctx["farm_cells"] as Dictionary
	for fname: String in ["FarmSoil", "GroundFarm"]:
		var ftml: TileMapLayer = scene_root.get_node_or_null(NodePath(fname)) as TileMapLayer
		if ftml == null:
			continue
		for fc: Vector2i in ftml.get_used_cells():
			for dy: int in range(-1, 2):
				for dx: int in range(-1, 2):
					farm_cells[fc + Vector2i(dx, dy)] = true

	var f_rects: Array[Rect2] = ctx["forbidden_rects"] as Array[Rect2]
	var f_pts: Array[Vector2] = ctx["forbidden_pts"] as Array[Vector2]
	var p_nat: Array[Vector2] = ctx["placed_nature"] as Array[Vector2]
	var p_trees: Array[Vector2] = ctx["placed_trees"] as Array[Vector2]
	var s_targets: Array[Vector2] = ctx["sightline_targets"] as Array[Vector2]

	if rid == "village":
		f_rects.append(Rect2(512.0 - 92.0, 656.0 - 74.0, 184.0, 148.0))

	_collect_scene_obstacles(scene_root, Transform2D.IDENTITY, f_rects, f_pts, p_nat, p_trees, s_targets)
	_append_bridges_and_biome_kits(rid, f_rects, f_pts)
	return ctx


static func plan_scatter_nodes(
	ctx: Dictionary,
	center: Vector2,
	opts: Dictionary
) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var preset: String = str(opts.get("preset", "grass_tuft"))
	var pdef: Dictionary = get_preset_def(preset)
	if bool(pdef.get("is_deco", false)):
		return results

	var terrain: TileMapLayer = ctx.get("terrain", null) as TileMapLayer
	var map_rect: Rect2 = ctx.get("map_rect", Rect2(-2000.0, -2000.0, 8000.0, 8000.0)) as Rect2
	var farm_cells: Dictionary = ctx.get("farm_cells", {}) as Dictionary
	var f_rects: Array[Rect2] = ctx.get("forbidden_rects", []) as Array[Rect2]
	var f_pts: Array[Vector2] = ctx.get("forbidden_pts", []) as Array[Vector2]
	var p_nat: Array[Vector2] = ctx.get("placed_nature", []) as Array[Vector2]
	var p_trees: Array[Vector2] = ctx.get("placed_trees", []) as Array[Vector2]
	var s_targets: Array[Vector2] = ctx.get("sightline_targets", []) as Array[Vector2]

	var radius: float = maxf(6.0, float(opts.get("radius", 56.0)))
	var count: int = clampi(int(opts.get("count", 3)), 1, 24)
	var min_gap: float = maxf(6.0, float(opts.get("min_gap", pdef.get("default_gap", 14.0))))
	var respect_rules: bool = bool(opts.get("respect_rules", true))
	var biome: String = resolve_biome(ctx.get("root", null) as Node, str(opts.get("biome", "auto")))
	var young_ratio: float = clampf(float(opts.get("young_ratio", 0.35)), 0.0, 1.0)
	var pad_px: float = float(pdef.get("pad", 8.0))
	var is_tree: bool = bool(pdef.get("is_tree", false))

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	if opts.has("seed"):
		rng.seed = int(opts["seed"])
	else:
		rng.randomize()

	var local_placed: Array[Vector2] = []
	var max_attempts: int = count * 16
	var attempts: int = 0
	while results.size() < count and attempts < max_attempts:
		attempts += 1
		var ang: float = rng.randf_range(0.0, TAU)
		var dist: float = sqrt(rng.randf()) * radius
		var cand: Vector2 = (center + Vector2(cos(ang) * dist, sin(ang) * dist)).round()
		if _too_close(cand, local_placed, min_gap):
			continue

		if respect_rules:
			if not _within_safe_margin(cand, map_rect):
				continue
			if preset == "reed_cattail":
				if not _is_valid_cattail_spot(terrain, biome, cand, f_rects, f_pts, p_nat, min_gap):
					continue
			else:
				var ok_land: bool = _is_valid_land_spot(
					terrain,
					farm_cells,
					cand,
					pad_px,
					f_rects,
					f_pts,
					p_trees if is_tree else p_nat,
					min_gap,
					is_tree
				)
				if not ok_land:
					continue
				if is_tree and _tree_blocks_sightline(cand, s_targets):
					continue
		else:
			if _too_close(cand, p_trees if is_tree else p_nat, min_gap):
				continue

		local_placed.append(cand)
		var entry: Dictionary = {
			"pos": cand,
			"preset": preset,
			"prefix": str(pdef["prefix"]),
			"is_tree": is_tree,
			"kind": "",
			"variant": "",
			"young": false,
		}
		if is_tree:
			var tpick: Dictionary = _pick_tree_spec(biome, young_ratio, rng)
			entry["variant"] = str(tpick["variant"])
			entry["young"] = bool(tpick["young"])
		else:
			var kind: String = _pick_nature_kind(preset, biome, rng)
			entry["kind"] = kind
			if preset == "reed_plume" and kind.begins_with("grass_mid_"):
				entry["prefix"] = "NatGrass"
		results.append(entry)

	return results


static func plan_deco_cells(
	ctx: Dictionary,
	center: Vector2,
	opts: Dictionary
) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var terrain: TileMapLayer = ctx.get("terrain", null) as TileMapLayer
	var deco: TileMapLayer = ctx.get("deco", null) as TileMapLayer
	if deco == null:
		return out

	var farm_cells: Dictionary = ctx.get("farm_cells", {}) as Dictionary
	var f_rects: Array[Rect2] = ctx.get("forbidden_rects", []) as Array[Rect2]
	var respect_rules: bool = bool(opts.get("respect_rules", true))
	var radius: float = maxf(8.0, float(opts.get("radius", 56.0)))
	var count: int = clampi(int(opts.get("count", 4)), 1, 32)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	if opts.has("seed"):
		rng.seed = int(opts["seed"])
	else:
		rng.randomize()

	var min_c: Vector2i = Vector2i(
		floori((center.x - radius) / 16.0),
		floori((center.y - radius) / 16.0)
	)
	var max_c: Vector2i = Vector2i(
		floori((center.x + radius) / 16.0),
		floori((center.y + radius) / 16.0)
	)
	var candidates: Array[Vector2i] = []
	for y: int in range(min_c.y, max_c.y + 1):
		for x: int in range(min_c.x, max_c.x + 1):
			var cell: Vector2i = Vector2i(x, y)
			var cell_center: Vector2 = Vector2(float(x) * 16.0 + 8.0, float(y) * 16.0 + 8.0)
			if cell_center.distance_to(center) > radius:
				continue
			if respect_rules:
				if farm_cells.has(cell):
					continue
				if not _is_grass_tile_for_deco(terrain, cell):
					continue
				if _point_in_rects(cell_center, f_rects):
					continue
			if deco.get_cell_source_id(cell) != -1:
				continue
			candidates.append(cell)

	candidates.sort_custom(
		func(a: Vector2i, b: Vector2i) -> bool:
			return a.y < b.y or (a.y == b.y and a.x < b.x)
	)
	var picked: Dictionary = {}
	var max_try: int = candidates.size() * 2
	while out.size() < count and not candidates.is_empty() and max_try > 0:
		max_try -= 1
		var cell: Vector2i = candidates[rng.randi() % candidates.size()]
		if picked.has(cell):
			continue
		picked[cell] = true
		var tile: Vector2i = GROUND_DECO_TILES[rng.randi() % GROUND_DECO_TILES.size()]
		var alt: int = TileSetAtlasSource.TRANSFORM_FLIP_H if rng.randf() < 0.5 else 0
		out.append({
			"cell": cell,
			"source_id": 0,
			"atlas": tile,
			"alt": alt,
			"old_src": deco.get_cell_source_id(cell),
			"old_atlas": deco.get_cell_atlas_coords(cell),
			"old_alt": deco.get_cell_alternative_tile(cell),
		})
	return out


static func register_planted_in_context(ctx: Dictionary, planned: Array[Dictionary]) -> void:
	var p_nat: Array[Vector2] = ctx.get("placed_nature", []) as Array[Vector2]
	var p_trees: Array[Vector2] = ctx.get("placed_trees", []) as Array[Vector2]
	for entry: Dictionary in planned:
		var pos: Vector2 = entry["pos"] as Vector2
		if bool(entry.get("is_tree", false)):
			p_trees.append(pos)
			p_nat.append(pos)
		else:
			p_nat.append(pos)


static func instantiate_planned_node(
	entry: Dictionary,
	parent: Node,
	reserved_names: Dictionary
) -> Node2D:
	var prefix: String = str(entry.get("prefix", "NatProp"))
	var node_name: String = next_unique_name(parent, prefix, reserved_names)
	var pos: Vector2 = (entry["pos"] as Vector2).round()

	if bool(entry.get("is_tree", false)):
		if _tree_scene_cache == null:
			_tree_scene_cache = ResourceLoader.load(SPROUT_TREE_SCENE_PATH) as PackedScene
		if _tree_scene_cache == null:
			return null
		var tree_node: Node2D = _tree_scene_cache.instantiate() as Node2D
		if tree_node == null:
			return null
		tree_node.name = node_name
		tree_node.position = pos
		tree_node.set(&"variant", str(entry.get("variant", "big")))
		tree_node.set(&"young", bool(entry.get("young", false)))
		return tree_node

	if _nature_script_cache == null:
		_nature_script_cache = ResourceLoader.load(NATURE_PROP_SCRIPT_PATH) as GDScript
	if _nature_script_cache == null:
		return null
	var prop_node: Node2D = _nature_script_cache.new() as Node2D
	if prop_node == null:
		return null
	prop_node.name = node_name
	prop_node.position = pos
	prop_node.set(&"prop_kind", str(entry.get("kind", "bush_green")))
	return prop_node


static func next_unique_name(parent: Node, prefix: String, reserved_names: Dictionary) -> String:
	var idx: int = 0
	var max_idx: int = 100000
	while idx < max_idx:
		var cand: String = "%s_%d" % [prefix, idx]
		if not reserved_names.has(cand):
			if parent == null or parent.get_node_or_null(NodePath(cand)) == null:
				reserved_names[cand] = true
				return cand
		idx += 1
	var fallback: String = "%s_%d" % [prefix, Time.get_ticks_usec()]
	reserved_names[fallback] = true
	return fallback


static func find_erasable_nodes(
	scene_root: Node,
	center: Vector2,
	radius: float,
	preset: String,
	only_matching: bool
) -> Array[Node2D]:
	var found: Array[Node2D] = []
	if scene_root == null:
		return found
	var ysorted: Node = scene_root.get_node_or_null(^"YSorted")
	if ysorted == null:
		ysorted = scene_root
	for ch: Node in ysorted.get_children():
		if not (ch is Node2D):
			continue
		var n2: Node2D = ch as Node2D
		if not n2.visible:
			continue
		if n2.position.distance_to(center) > radius:
			continue
		var is_tree: bool = _node_has_script_suffix(n2, ["sprout_tree.gd"])
		var is_nature: bool = _node_has_script_suffix(n2, ["nature_prop.gd"])
		if not is_tree and not is_nature:
			continue
		if only_matching and not _node_matches_preset(n2, is_tree, preset):
			continue
		found.append(n2)
	return found


static func find_erasable_deco_cells(
	scene_root: Node,
	center: Vector2,
	radius: float
) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if scene_root == null:
		return out
	var deco: TileMapLayer = scene_root.get_node_or_null(^"GroundDeco") as TileMapLayer
	if deco == null:
		return out
	var min_c: Vector2i = Vector2i(
		floori((center.x - radius) / 16.0),
		floori((center.y - radius) / 16.0)
	)
	var max_c: Vector2i = Vector2i(
		floori((center.x + radius) / 16.0),
		floori((center.y + radius) / 16.0)
	)
	for y: int in range(min_c.y, max_c.y + 1):
		for x: int in range(min_c.x, max_c.x + 1):
			var cell: Vector2i = Vector2i(x, y)
			var cell_center: Vector2 = Vector2(float(x) * 16.0 + 8.0, float(y) * 16.0 + 8.0)
			if cell_center.distance_to(center) > radius:
				continue
			var src: int = deco.get_cell_source_id(cell)
			if src == -1:
				continue
			out.append({
				"cell": cell,
				"old_src": src,
				"old_atlas": deco.get_cell_atlas_coords(cell),
				"old_alt": deco.get_cell_alternative_tile(cell),
			})
	return out


static func _node_matches_preset(n2: Node2D, is_tree: bool, preset: String) -> bool:
	if preset == "tree":
		return is_tree
	if is_tree:
		return false
	var kind: String = str(n2.get(&"prop_kind"))
	match preset:
		"grass_tuft":
			return kind.begins_with("grass_tuft_") or kind.begins_with("grass_flower_")
		"grass_mid":
			return kind.begins_with("grass_mid_")
		"reed_plume":
			return kind.begins_with("reed_plume_") or kind.begins_with("grass_mid_")
		"reed_cattail":
			return kind.begins_with("reed_cattail")
		"bush":
			return kind.begins_with("bush_")
		"rock":
			return kind.begins_with("rock_")
		_:
			return false


static func _collect_scene_obstacles(
	node: Node,
	parent_xform: Transform2D,
	f_rects: Array[Rect2],
	f_pts: Array[Vector2],
	p_nat: Array[Vector2],
	p_trees: Array[Vector2],
	s_targets: Array[Vector2]
) -> void:
	var cur_xform: Transform2D = parent_xform
	if node is Node2D:
		cur_xform = parent_xform * (node as Node2D).transform
	var pos: Vector2 = cur_xform.origin

	var is_tree: bool = _node_has_script_suffix(node, ["sprout_tree.gd"])
	var is_nature: bool = _node_has_script_suffix(node, ["nature_prop.gd"])
	var is_npc: bool = _node_has_script_suffix(node, ["npc.gd"])
	var is_portal: bool = _node_has_script_suffix(node, ["portal.gd"])
	var is_spawn: bool = _node_has_script_suffix(node, ["spawn_point.gd"])
	var is_building: bool = _node_has_script_suffix(
		node,
		["layered_building.gd", "building_prop.gd", "modular_house.gd"]
	)

	if is_npc or is_portal or is_spawn:
		s_targets.append(pos)
	if is_tree:
		p_trees.append(pos)
		p_nat.append(pos)
		return
	if is_nature:
		p_nat.append(pos)
		return
	if is_portal:
		f_rects.append(Rect2(pos - Vector2(38.0, 38.0), Vector2(76.0, 76.0)))
		return
	if is_spawn:
		f_rects.append(Rect2(pos - Vector2(36.0, 36.0), Vector2(72.0, 72.0)))
		return
	if is_building or _looks_like_structure(node.name):
		if node is Node2D:
			f_rects.append(_estimate_structure_rect(node as Node2D, pos).grow(12.0))
		return
	if node is Sprite2D and node.name.begins_with("Bridge"):
		var bspr: Sprite2D = node as Sprite2D
		var bsz: Vector2 = Vector2(80.0, 80.0)
		if bspr.texture != null:
			bsz = bspr.texture.get_size() * bspr.scale.abs()
		var origin: Vector2 = pos - (bsz * 0.5 if bspr.centered else Vector2.ZERO)
		f_rects.append(Rect2(origin, bsz).grow(28.0))
		return

	var parent: Node = node.get_parent()
	if parent != null and parent.name == &"YSorted" and node is Node2D:
		if not String(node.name).begins_with("NatDeco_"):
			f_pts.append(pos)

	for ch: Node in node.get_children():
		_collect_scene_obstacles(ch, cur_xform, f_rects, f_pts, p_nat, p_trees, s_targets)


static func _append_bridges_and_biome_kits(
	rid: String,
	f_rects: Array[Rect2],
	f_pts: Array[Vector2]
) -> void:
	var rid_sn: StringName = StringName(rid)
	var br_map: Variant = _get_script_const(BRIDGES_DATA_PATH, "LIST")
	if br_map is Dictionary and (br_map as Dictionary).has(rid_sn):
		var br_arr: Array = (br_map as Dictionary)[rid_sn] as Array
		for bv: Variant in br_arr:
			var br_i: Rect2i = bv as Rect2i
			f_rects.append(Rect2(Vector2(br_i.position), Vector2(br_i.size)).grow(28.0))

	if rid == "meadow":
		var entries: Variant = _get_script_const(MEADOW_KIT_PATH, "MEADOW_ENTRIES")
		_append_kit_points(entries, f_pts)
	elif rid == "snow":
		var entries: Variant = _get_script_const(SNOW_KIT_PATH, "ENTRIES")
		_append_kit_points(entries, f_pts)
	else:
		var reg_map: Variant = _get_script_const(WATERWAYS_KIT_PATH, "REGION_ENTRIES")
		if reg_map is Dictionary and (reg_map as Dictionary).has(rid_sn):
			_append_kit_points((reg_map as Dictionary)[rid_sn], f_pts)


static func _append_kit_points(entries_var: Variant, f_pts: Array[Vector2]) -> void:
	if not (entries_var is Array):
		return
	for item_v: Variant in entries_var as Array:
		if item_v is Dictionary and (item_v as Dictionary).has("pos"):
			f_pts.append((item_v as Dictionary)["pos"] as Vector2)


static func _get_script_const(path: String, const_name: String) -> Variant:
	var key: String = "%s::%s" % [path, const_name]
	if _const_cache.has(key):
		return _const_cache[key]
	var scr: Script = ResourceLoader.load(path) as Script
	if scr == null:
		return null
	var cmap: Dictionary = scr.get_script_constant_map()
	var val: Variant = cmap.get(const_name, null)
	_const_cache[key] = val
	return val


static func _node_has_script_suffix(node: Node, suffixes: PackedStringArray) -> bool:
	var scr: Script = node.get_script() as Script
	while scr != null:
		var rpath: String = scr.resource_path
		for sfx: String in suffixes:
			if rpath.ends_with(sfx):
				return true
		scr = scr.get_base_script()
	return false


static func _looks_like_structure(node_name: String) -> bool:
	for kw: String in [
		"House", "Inn", "Shop", "Smith", "Temple", "Windmill",
		"Arch", "Tower", "Gate", "Stall", "Terrace", "Shrine", "CaveEntrance",
	]:
		if node_name.contains(kw):
			return true
	return false


static func _estimate_structure_rect(n2: Node2D, world_pos: Vector2) -> Rect2:
	var porch: Sprite2D = n2.get_node_or_null(^"PorchFloor") as Sprite2D
	if porch != null and porch.texture != null:
		var psz: Vector2 = porch.texture.get_size() * porch.scale.abs()
		var ptl: Vector2 = world_pos + porch.position + porch.offset
		if porch.centered:
			ptl -= psz * 0.5
		return Rect2(ptl, Vector2(psz.x, psz.y + 34.0))
	for ch: Node in n2.get_children():
		if ch is Sprite2D:
			var spr: Sprite2D = ch as Sprite2D
			if spr.texture != null:
				var sz: Vector2 = spr.texture.get_size() * spr.scale.abs()
				var tl: Vector2 = world_pos + spr.position + spr.offset
				if spr.centered:
					tl -= sz * 0.5
				return Rect2(tl, Vector2(sz.x, sz.y + 34.0))
	return Rect2(world_pos - Vector2(64.0, 88.0), Vector2(128.0, 122.0))


static func _within_safe_margin(pos: Vector2, map_rect: Rect2) -> bool:
	return (
		pos.x >= map_rect.position.x + 28.0
		and pos.x <= map_rect.end.x - 28.0
		and pos.y >= map_rect.position.y + 40.0
		and pos.y <= map_rect.end.y - 24.0
	)


static func _is_walkable_nature(terrain: TileMapLayer, cell: Vector2i) -> bool:
	if terrain == null:
		return true
	var atlas: Vector2i = terrain.get_cell_atlas_coords(cell)
	if atlas == Vector2i(-1, -1):
		return false
	if atlas.y == 0 and atlas.x >= 0 and atlas.x < 4:
		return true
	if atlas.y == 1 and atlas.x >= 4 and atlas.x < 12:
		return true
	return false


static func _is_grass_tile_for_deco(terrain: TileMapLayer, cell: Vector2i) -> bool:
	if terrain == null:
		return true
	var atlas: Vector2i = terrain.get_cell_atlas_coords(cell)
	return atlas.y == 0 and atlas.x >= 0 and atlas.x < 4


static func _is_shallow_riparian_water(
	terrain: TileMapLayer,
	cell: Vector2i,
	is_swamp: bool
) -> bool:
	if terrain == null:
		return false
	var a: Vector2i = terrain.get_cell_atlas_coords(cell)
	var is_water: bool = false
	if is_swamp:
		is_water = (a.y == 1 and a.x >= 12 and a.x < 16) or (a.y == 0 and a.x >= 12 and a.x < 16)
	else:
		is_water = (a.y == 0 and a.x >= 12 and a.x < 16)
	if not is_water:
		return false

	var touches_land: bool = false
	var water_nb: int = 0
	for off: Vector2i in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
		var na: Vector2i = terrain.get_cell_atlas_coords(cell + off)
		if na == Vector2i(-1, -1):
			continue
		if (na.y == 0 or na.y == 1) and na.x >= 12:
			water_nb += 1
		elif (na.y == 0 and na.x < 12) or (na.y == 1 and na.x >= 4 and na.x < 12):
			touches_land = true
	return touches_land and water_nb >= 1


static func _is_valid_land_spot(
	terrain: TileMapLayer,
	farm_cells: Dictionary,
	pos: Vector2,
	pad_px: float,
	f_rects: Array[Rect2],
	f_pts: Array[Vector2],
	existing_pts: Array[Vector2],
	min_gap: float,
	is_tree: bool
) -> bool:
	var offsets: Array[Vector2] = [
		Vector2.ZERO,
		Vector2(-pad_px, 0.0),
		Vector2(pad_px, 0.0),
		Vector2(0.0, -pad_px * 0.5),
		Vector2(0.0, pad_px * 0.4),
	]
	for off: Vector2 in offsets:
		var sp: Vector2 = pos + off
		var scell: Vector2i = Vector2i(floori(sp.x / 16.0), floori(sp.y / 16.0))
		if farm_cells.has(scell) or not _is_walkable_nature(terrain, scell):
			return false
	if is_tree and terrain != null:
		var center_c: Vector2i = Vector2i(floori(pos.x / 16.0), floori(pos.y / 16.0))
		var ac: Vector2i = terrain.get_cell_atlas_coords(center_c)
		if ac.y == 0 and ac.x >= 4 and ac.x < 8:
			return false
	if _point_in_rects(pos, f_rects):
		return false
	if _too_close(pos, f_pts, 36.0 if not is_tree else 44.0):
		return false
	if _too_close(pos, existing_pts, min_gap):
		return false
	return true


static func _is_valid_cattail_spot(
	terrain: TileMapLayer,
	biome: String,
	pos: Vector2,
	f_rects: Array[Rect2],
	f_pts: Array[Vector2],
	existing_pts: Array[Vector2],
	min_gap: float
) -> bool:
	if terrain == null:
		return false
	var cell: Vector2i = Vector2i(floori(pos.x / 16.0), floori(pos.y / 16.0))
	if not _is_shallow_riparian_water(terrain, cell, biome == "swamp"):
		return false
	if _point_in_rects(pos, f_rects):
		return false
	if _too_close(pos, f_pts, 36.0):
		return false
	if _too_close(pos, existing_pts, min_gap):
		return false
	return true


static func _tree_blocks_sightline(tree_pos: Vector2, s_targets: Array[Vector2]) -> bool:
	var frame_sz: Vector2 = Vector2(64.0, 96.0)
	var canopy: Rect2 = Rect2(
		tree_pos + Vector2(
			-frame_sz.x * 0.5 + TREE_SIDE_INSET,
			-frame_sz.y + TREE_TOP_INSET
		),
		Vector2(
			frame_sz.x - TREE_SIDE_INSET * 2.0,
			frame_sz.y - TREE_TOP_INSET - TREE_BOTTOM_INSET
		)
	)
	for tpos: Vector2 in s_targets:
		if tree_pos.y > tpos.y + 3.0 and canopy.has_point(tpos):
			return true
	return false


static func _point_in_rects(pos: Vector2, rects: Array[Rect2]) -> bool:
	for r: Rect2 in rects:
		if r.has_point(pos):
			return true
	return false


static func _too_close(pos: Vector2, pts: Array[Vector2], min_gap: float) -> bool:
	var sq: float = min_gap * min_gap
	for p: Vector2 in pts:
		if pos.distance_squared_to(p) < sq:
			return true
	return false


static func _pick_tree_spec(
	biome: String,
	young_ratio: float,
	rng: RandomNumberGenerator
) -> Dictionary:
	var variant: String = "big"
	var roll: float = rng.randf()
	match biome:
		"forest":
			if roll < 0.45:
				variant = "tall_dark"
			elif roll < 0.78:
				variant = "big_dark"
			else:
				variant = "tall"
		"river":
			if roll < 0.45:
				variant = "river_tall"
			elif roll < 0.85:
				variant = "river_big"
			else:
				variant = "sakura_tall"
		"dry":
			variant = "dry_tall" if roll < 0.6 else "dry_big"
		"snow":
			variant = "snow_tall" if roll < 0.6 else "snow"
		"swamp":
			variant = "swamp_tall" if roll < 0.65 else "swamp"
		"city":
			if roll < 0.5:
				variant = "big"
			elif roll < 0.8:
				variant = "big_dark"
			else:
				variant = "sakura_tall"
		_:
			if roll < 0.55:
				variant = "big"
			elif roll < 0.8:
				variant = "big_dark"
			elif roll < 0.9:
				variant = "apple"
			else:
				variant = "orange"
	return {
		"variant": variant,
		"young": rng.randf() < young_ratio,
	}


static func _pick_nature_kind(
	preset: String,
	biome: String,
	rng: RandomNumberGenerator
) -> String:
	match preset:
		"grass_tuft":
			return _pick_tuft_kind(biome, rng)
		"grass_mid":
			return _pick_mid_kind(biome)
		"reed_plume":
			return _pick_plume_kind(biome, rng)
		"reed_cattail":
			return "reed_cattail_swamp" if biome == "swamp" else "reed_cattail"
		"bush":
			return _pick_bush_kind(biome, rng)
		"rock":
			return _pick_rock_kind(biome, rng)
		_:
			return "grass_tuft_spring"


static func _pick_tuft_kind(biome: String, rng: RandomNumberGenerator) -> String:
	var flower: bool = rng.randf() < 0.35
	match biome:
		"snow":
			return "grass_tuft_snow"
		"swamp":
			return "grass_tuft_swamp"
		"dry":
			return "grass_flower_dry" if flower else "grass_tuft_dry"
		"forest":
			return "grass_flower_forest" if flower else "grass_tuft_forest"
		"river":
			return "grass_flower_spring" if (flower and rng.randf() < 0.5) else "grass_tuft_river"
		_:
			return "grass_flower_spring" if flower else "grass_tuft_spring"


static func _pick_mid_kind(biome: String) -> String:
	match biome:
		"snow":
			return "grass_mid_snow"
		"swamp":
			return "grass_mid_swamp"
		"dry":
			return "grass_mid_dry"
		"forest":
			return "grass_mid_forest"
		"river":
			return "grass_mid_river"
		_:
			return "grass_mid_spring"


static func _pick_plume_kind(biome: String, rng: RandomNumberGenerator) -> String:
	match biome:
		"dry":
			return "reed_plume_gold" if rng.randf() < 0.65 else "reed_plume_gold_b"
		"forest":
			return "reed_plume_forest"
		"snow":
			return "reed_plume_snow"
		"swamp":
			return "grass_mid_swamp"
		_:
			return "reed_plume_spring"


static func _pick_bush_kind(biome: String, rng: RandomNumberGenerator) -> String:
	match biome:
		"snow":
			return "bush_snow"
		"swamp":
			return "bush_swamp"
		"city":
			return "bush_flower" if rng.randf() < 0.55 else "bush_green"
		_:
			return "bush_berry" if rng.randf() < 0.25 else "bush_green"


static func _pick_rock_kind(biome: String, rng: RandomNumberGenerator) -> String:
	var roll: float = rng.randf()
	if biome == "snow":
		return "rock_snow" if roll < 0.72 else "rock_boulder"
	if biome == "forest" or biome == "swamp":
		if roll < 0.25:
			return "rock_moss_big"
		return "rock_moss" if roll < 0.72 else "rock_big"
	if biome == "dry":
		if roll < 0.22:
			return "rock_boulder"
		return "rock_dry" if roll < 0.6 else "rock_small"
	if roll < 0.2:
		return "rock_boulder"
	return "rock_river" if roll < 0.65 else "rock_small"

@tool
class_name LuminaGroundEdgeSync
extends RefCounted
## Utilitas sinkronisasi tepian bergerigi 8-arah (GroundEdge) dan pembersihan GroundDeco.
## Aman berjalan di Godot Editor (@tool) maupun headless test tanpa bergantung pada skrip non-@tool.


static func classify_atlas(ac: Vector2i, swamp_as_grass: bool = false) -> int:
	if ac.x < 0 or ac.y < 0:
		return -1
	if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
		return 2
	if ac.y == 0 and ac.x >= 8 and ac.x < 12:
		return 3
	if (ac.y == 0 and ac.x >= 4 and ac.x < 8) or (ac.y == 1 and ac.x < 4) or (ac.y == 9 and ac.x < 8):
		return 1
	if (ac.y == 0 and ac.x < 4) or (swamp_as_grass and ac.y == 1 and ac.x >= 8 and ac.x < 12):
		return 0
	return 4


static func cell_kind_at(terrain: TileMapLayer, cell: Vector2i, swamp_as_grass: bool = false) -> int:
	if terrain == null or terrain.get_cell_source_id(cell) == -1:
		return -1
	return classify_atlas(terrain.get_cell_atlas_coords(cell), swamp_as_grass)


static func is_grass_only_deco(ac: Vector2i) -> bool:
	if ac.y == 7:
		return ac.x < 9 or ac.x >= 13
	if ac.y == 8:
		return ac.x < 4
	return false


static func region_flags_for_root(scene_root: Node) -> Dictionary:
	var rid: String = ""
	if scene_root != null and not scene_root.scene_file_path.is_empty():
		rid = scene_root.scene_file_path.get_file().get_basename()
	var is_city: bool = rid.begins_with("k")
	var use_steep: bool = (not is_city) and rid != "snow" and rid != "swamp"
	return {
		"region_id": rid,
		"is_city": is_city,
		"use_steep": use_steep,
	}


static func collect_farm_cells(scene_root: Node) -> Dictionary:
	var farm_cells: Dictionary = {}
	if scene_root == null:
		return farm_cells
	for fname: String in ["FarmSoil", "GroundFarm"]:
		var ftml: TileMapLayer = scene_root.get_node_or_null(NodePath(fname)) as TileMapLayer
		if ftml != null:
			for fc: Vector2i in ftml.get_used_cells():
				farm_cells[fc] = true
	return farm_cells


static func snapshot_terrain(terrain: TileMapLayer) -> Dictionary:
	var snap: Dictionary = {}
	if terrain == null:
		return snap
	for c: Vector2i in terrain.get_used_cells():
		snap[c] = terrain.get_cell_atlas_coords(c)
	return snap


static func diff_and_update_snapshot(
	terrain: TileMapLayer,
	prev_snapshot: Dictionary
) -> Array[Vector2i]:
	var changed: Array[Vector2i] = []
	if terrain == null:
		prev_snapshot.clear()
		return changed
	var cur: Dictionary = snapshot_terrain(terrain)
	for cell_var: Variant in cur.keys():
		var c: Vector2i = cell_var as Vector2i
		if not prev_snapshot.has(c) or prev_snapshot[c] != cur[c]:
			changed.append(c)
	for old_var: Variant in prev_snapshot.keys():
		var oc: Vector2i = old_var as Vector2i
		if not cur.has(oc):
			changed.append(oc)
	prev_snapshot.clear()
	for cell_var: Variant in cur.keys():
		prev_snapshot[cell_var] = cur[cell_var]
	return changed


static func compute_edge_for_cell(
	terrain: TileMapLayer,
	cell: Vector2i,
	is_city: bool,
	use_steep: bool,
	farm_cells: Dictionary,
	swamp_as_grass: bool = false
) -> Dictionary:
	var empty_res: Dictionary = {"has_edge": false, "atlas": Vector2i(-1, -1), "alt": 0}
	if terrain == null or farm_cells.has(cell):
		return empty_res
	var k: int = cell_kind_at(terrain, cell, swamp_as_grass)
	if k < 0:
		return empty_res
	var h: int = absi(cell.x * 37 + cell.y * 73 + cell.x * cell.y * 11)
	if k == 2:
		return _compute_water_edge(terrain, cell, use_steep, h)
	if not is_city and (k == 1 or k == 3 or k == 4):
		return _compute_land_edge(terrain, cell, k, h, swamp_as_grass)
	return empty_res


static func migrate_water_layer_to_terrain(scene_root: Node) -> Array[Vector2i]:
	var moved: Array[Vector2i] = []
	if scene_root == null:
		return moved
	var terrain: TileMapLayer = scene_root.get_node_or_null(^"GroundTerrain") as TileMapLayer
	var water: TileMapLayer = scene_root.get_node_or_null(^"GroundWater") as TileMapLayer
	if terrain == null or water == null:
		return moved
	var used: Array[Vector2i] = water.get_used_cells()
	if used.is_empty():
		return moved
	for c: Vector2i in used:
		var src_id: int = water.get_cell_source_id(c)
		var ac: Vector2i = water.get_cell_atlas_coords(c)
		var alt: int = water.get_cell_alternative_tile(c)
		if src_id != -1:
			terrain.set_cell(c, src_id, ac, alt)
			moved.append(c)
		water.erase_cell(c)
	return moved


static func sync_cells_and_neighbors(
	scene_root: Node,
	changed_cells: Array[Vector2i],
	clean_deco: bool = true,
	deco_cache: Dictionary = {}
) -> Dictionary:
	var res: Dictionary = {"edges_updated": 0, "deco_cleaned": 0, "deco_restored": 0}
	if scene_root == null or changed_cells.is_empty():
		return res
	var terrain: TileMapLayer = scene_root.get_node_or_null(^"GroundTerrain") as TileMapLayer
	var edge: TileMapLayer = scene_root.get_node_or_null(^"GroundEdge") as TileMapLayer
	if terrain == null or edge == null:
		return res
	var deco: TileMapLayer = scene_root.get_node_or_null(^"GroundDeco") as TileMapLayer
	var flags: Dictionary = region_flags_for_root(scene_root)
	var is_city: bool = bool(flags["is_city"])
	var use_steep: bool = bool(flags["use_steep"])
	var swamp_as_grass: bool = String(flags["region_id"]) == "swamp"
	var farm_cells: Dictionary = collect_farm_cells(scene_root)

	var todo: Dictionary = {}
	for c: Vector2i in changed_cells:
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				todo[Vector2i(c.x + dx, c.y + dy)] = true

	var edges_updated: int = 0
	for nc_var: Variant in todo.keys():
		var nc: Vector2i = nc_var as Vector2i
		var edge_res: Dictionary = compute_edge_for_cell(
			terrain, nc, is_city, use_steep, farm_cells, swamp_as_grass
		)
		if _apply_edge_cell(edge, nc, edge_res):
			edges_updated += 1
	res["edges_updated"] = edges_updated

	if clean_deco and deco != null:
		_sync_deco_for_cells(terrain, deco, changed_cells, deco_cache, res)
	return res


static func sync_all(scene_root: Node, clean_deco: bool = false) -> Dictionary:
	var res: Dictionary = {"edges_updated": 0, "deco_cleaned": 0, "deco_restored": 0}
	if scene_root == null:
		return res
	var terrain: TileMapLayer = scene_root.get_node_or_null(^"GroundTerrain") as TileMapLayer
	var edge: TileMapLayer = scene_root.get_node_or_null(^"GroundEdge") as TileMapLayer
	if terrain == null or edge == null:
		return res
	var deco: TileMapLayer = scene_root.get_node_or_null(^"GroundDeco") as TileMapLayer
	var flags: Dictionary = region_flags_for_root(scene_root)
	var is_city: bool = bool(flags["is_city"])
	var use_steep: bool = bool(flags["use_steep"])
	var swamp_as_grass: bool = String(flags["region_id"]) == "swamp"
	var farm_cells: Dictionary = collect_farm_cells(scene_root)

	var edges_updated: int = 0
	var used: Array[Vector2i] = terrain.get_used_cells()
	for c: Vector2i in used:
		var edge_res: Dictionary = compute_edge_for_cell(
			terrain, c, is_city, use_steep, farm_cells, swamp_as_grass
		)
		if _apply_edge_cell(edge, c, edge_res):
			edges_updated += 1
	for ec: Vector2i in edge.get_used_cells():
		if terrain.get_cell_source_id(ec) == -1:
			edge.erase_cell(ec)
			edges_updated += 1
	res["edges_updated"] = edges_updated

	if clean_deco and deco != null:
		var empty_cache: Dictionary = {}
		_sync_deco_for_cells(terrain, deco, used, empty_cache, res)
	return res


static func _compute_water_edge(
	terrain: TileMapLayer,
	cell: Vector2i,
	use_steep: bool,
	h: int
) -> Dictionary:
	var empty_res: Dictionary = {"has_edge": false, "atlas": Vector2i(-1, -1), "alt": 0}
	if use_steep:
		var bn: bool = _is_non_water(terrain, cell + Vector2i(0, -1))
		var be: bool = _is_non_water(terrain, cell + Vector2i(1, 0))
		var bs: bool = _is_non_water(terrain, cell + Vector2i(0, 1))
		var bw: bool = _is_non_water(terrain, cell + Vector2i(-1, 0))
		var bnw: bool = _is_non_water(terrain, cell + Vector2i(-1, -1))
		var bne: bool = _is_non_water(terrain, cell + Vector2i(1, -1))
		var bse: bool = _is_non_water(terrain, cell + Vector2i(1, 1))
		var bsw: bool = _is_non_water(terrain, cell + Vector2i(-1, 1))
		var alt_b: bool = ((cell.x + cell.y) & 1) == 1
		var b_atlas: Vector2i = bank_edge_8dir(bn, be, bs, bw, bnw, bne, bse, bsw, alt_b)
		if b_atlas.x >= 0:
			return {"has_edge": true, "atlas": b_atlas, "alt": 0}
		if terrain.get_cell_atlas_coords(cell).y == 1:
			var wd: int = 0
			if _is_shallow_water(terrain, cell + Vector2i(0, -1)):
				wd |= 1
			if _is_shallow_water(terrain, cell + Vector2i(1, 0)):
				wd |= 2
			if _is_shallow_water(terrain, cell + Vector2i(0, 1)):
				wd |= 4
			if _is_shallow_water(terrain, cell + Vector2i(-1, 0)):
				wd |= 8
			if wd > 0:
				return {"has_edge": true, "atlas": Vector2i(wd, 18), "alt": 0}
		return empty_res

	var smask: int = 0
	if _is_non_water(terrain, cell + Vector2i(0, -1)):
		smask |= 1
	if _is_non_water(terrain, cell + Vector2i(1, 0)):
		smask |= 2
	if _is_non_water(terrain, cell + Vector2i(0, 1)):
		smask |= 4
	if _is_non_water(terrain, cell + Vector2i(-1, 0)):
		smask |= 8
	if smask > 0:
		return {"has_edge": true, "atlas": Vector2i(smask, 5), "alt": _flip_alt(smask, h)}
	return empty_res


static func _compute_land_edge(
	terrain: TileMapLayer,
	cell: Vector2i,
	k: int,
	h: int,
	swamp_as_grass: bool = false
) -> Dictionary:
	var gn: bool = cell_kind_at(terrain, cell + Vector2i(0, -1), swamp_as_grass) == 0
	var ge_b: bool = cell_kind_at(terrain, cell + Vector2i(1, 0), swamp_as_grass) == 0
	var gs_b: bool = cell_kind_at(terrain, cell + Vector2i(0, 1), swamp_as_grass) == 0
	var gw_b: bool = cell_kind_at(terrain, cell + Vector2i(-1, 0), swamp_as_grass) == 0
	var gnw: bool = cell_kind_at(terrain, cell + Vector2i(-1, -1), swamp_as_grass) == 0
	var gne: bool = cell_kind_at(terrain, cell + Vector2i(1, -1), swamp_as_grass) == 0
	var gse: bool = cell_kind_at(terrain, cell + Vector2i(1, 1), swamp_as_grass) == 0
	var gsw: bool = cell_kind_at(terrain, cell + Vector2i(-1, 1), swamp_as_grass) == 0
	var alt_g: bool = ((cell.x + cell.y) & 1) == 1
	var g_atlas: Vector2i = grass_edge_8dir(gn, ge_b, gs_b, gw_b, gnw, gne, gse, gsw, alt_g)
	if g_atlas.x >= 0:
		return {"has_edge": true, "atlas": g_atlas, "alt": 0}
	if k == 3:
		var dmask: int = 0
		if cell_kind_at(terrain, cell + Vector2i(0, -1)) == 1:
			dmask |= 1
		if cell_kind_at(terrain, cell + Vector2i(1, 0)) == 1:
			dmask |= 2
		if cell_kind_at(terrain, cell + Vector2i(0, 1)) == 1:
			dmask |= 4
		if cell_kind_at(terrain, cell + Vector2i(-1, 0)) == 1:
			dmask |= 8
		if dmask > 0:
			return {"has_edge": true, "atlas": Vector2i(dmask, 6), "alt": _flip_alt(dmask, h)}
	return {"has_edge": false, "atlas": Vector2i(-1, -1), "alt": 0}


static func _is_non_water(terrain: TileMapLayer, cell: Vector2i) -> bool:
	var nb_k: int = cell_kind_at(terrain, cell)
	return nb_k != -1 and nb_k != 2


static func _is_shallow_water(terrain: TileMapLayer, cell: Vector2i) -> bool:
	return cell_kind_at(terrain, cell) == 2 and terrain.get_cell_atlas_coords(cell).y == 0


static func _flip_alt(mask: int, h: int) -> int:
	if h % 2 != 1:
		return 0
	if mask == 1 or mask == 4:
		return TileSetAtlasSource.TRANSFORM_FLIP_H
	if mask == 2 or mask == 8:
		return TileSetAtlasSource.TRANSFORM_FLIP_V
	return 0


static func _apply_edge_cell(edge: TileMapLayer, cell: Vector2i, edge_res: Dictionary) -> bool:
	if bool(edge_res["has_edge"]):
		var ac: Vector2i = edge_res["atlas"] as Vector2i
		var alt: int = int(edge_res["alt"])
		if (
			edge.get_cell_source_id(cell) == 0
			and edge.get_cell_atlas_coords(cell) == ac
			and edge.get_cell_alternative_tile(cell) == alt
		):
			return false
		edge.set_cell(cell, 0, ac, alt)
		return true
	if edge.get_cell_source_id(cell) != -1:
		edge.erase_cell(cell)
		return true
	return false


static func _sync_deco_for_cells(
	terrain: TileMapLayer,
	deco: TileMapLayer,
	cells: Array[Vector2i],
	deco_cache: Dictionary,
	stats: Dictionary
) -> void:
	var cleaned: int = int(stats.get("deco_cleaned", 0))
	var restored: int = int(stats.get("deco_restored", 0))
	for c: Vector2i in cells:
		var k: int = cell_kind_at(terrain, c)
		var src_id: int = deco.get_cell_source_id(c)
		if k == 2 or (k == 1 and src_id != -1 and is_grass_only_deco(deco.get_cell_atlas_coords(c))):
			if src_id != -1:
				var ac: Vector2i = deco.get_cell_atlas_coords(c)
				var alt: int = deco.get_cell_alternative_tile(c)
				deco_cache[c] = [src_id, ac.x, ac.y, alt]
				deco.erase_cell(c)
				cleaned += 1
		elif k == 0 and deco_cache.has(c) and src_id == -1:
			var entry: Array = deco_cache[c] as Array
			deco.set_cell(
				c,
				int(entry[0]),
				Vector2i(int(entry[1]), int(entry[2])),
				int(entry[3])
			)
			deco_cache.erase(c)
			restored += 1
	stats["deco_cleaned"] = cleaned
	stats["deco_restored"] = restored


static func _edge_8dir(
	n: bool, e: bool, s: bool, w: bool,
	nw: bool, ne: bool, se: bool, sw: bool,
	alt_variant: bool,
	base_row: int, corner_row: int, sub_row: int, diag_row: int
) -> Vector2i:
	var card: int = (1 if n else 0) | (2 if e else 0) | (4 if s else 0) | (8 if w else 0)
	var c_nw: bool = nw and not n and not w
	var c_ne: bool = ne and not n and not e
	var c_se: bool = se and not s and not e
	var c_sw: bool = sw and not s and not w
	var om: int = (1 if c_nw else 0) | (2 if c_ne else 0) | (4 if c_se else 0) | (8 if c_sw else 0)
	if card == 0:
		return Vector2i(om, corner_row) if om > 0 else Vector2i(-1, -1)
	if om == 0:
		if alt_variant:
			match card:
				1:
					return Vector2i(12, sub_row)
				2:
					return Vector2i(13, sub_row)
				4:
					return Vector2i(14, sub_row)
				8:
					return Vector2i(15, sub_row)
		return Vector2i(card, base_row)
	match card:
		1:
			var sub: int = (1 if c_se else 0) | (2 if c_sw else 0)
			return Vector2i(sub - 1, sub_row)
		2:
			var sub: int = (1 if c_nw else 0) | (2 if c_sw else 0)
			return Vector2i(3 + sub - 1, sub_row)
		4:
			var sub: int = (1 if c_nw else 0) | (2 if c_ne else 0)
			return Vector2i(6 + sub - 1, sub_row)
		8:
			var sub: int = (1 if c_ne else 0) | (2 if c_se else 0)
			return Vector2i(9 + sub - 1, sub_row)
		3:
			return Vector2i(0, diag_row)
		6:
			return Vector2i(1, diag_row)
		12:
			return Vector2i(2, diag_row)
		9:
			return Vector2i(3, diag_row)
	return Vector2i(card, base_row)


static func grass_edge_8dir(
	n: bool, e: bool, s: bool, w: bool,
	nw: bool, ne: bool, se: bool, sw: bool,
	alt_variant: bool
) -> Vector2i:
	return _edge_8dir(n, e, s, w, nw, ne, se, sw, alt_variant, 4, 11, 12, 13)


static func bank_edge_8dir(
	n: bool, e: bool, s: bool, w: bool,
	nw: bool, ne: bool, se: bool, sw: bool,
	alt_variant: bool
) -> Vector2i:
	return _edge_8dir(n, e, s, w, nw, ne, se, sw, alt_variant, 14, 15, 16, 17)

class_name RainShelterDetector
extends RefCounted
## Menentukan apa yang berada tepat di atas kepala Arka saat hujan luar ruangan:
## - &"open": lapangan terbuka, jalan, dermaga terbuka, belakang bangunan (cuma tertutup sprite), atau balkon tanpa atap
## - &"tree": di bawah tajuk pohon hidup (tetesan besar tidak beraturan melalui daun)
## - &"shelter": di bawah beranda beratap, tritisan/overhang atap, atau lorong beratap
## - &"shelter_edge": di bawah naungan atap tepat dekat tepi/talang atap (tetesan lebih tajam)

const GROUP_LAYERED_BUILDING: StringName = &"layered_building"
const GROUP_SHELTER_ZONE: StringName = &"rain_shelter_zone"
const GROUP_CANOPY_TREE: StringName = &"rain_canopy_tree"
const EDGE_BAND_PX: float = 11.0
const MAX_TREE_REACH_SQ: float = 135.0 * 135.0

const RES_OPEN: Dictionary = {"state": &"open", "edge_proximity": 0.0}
const RES_TREE: Dictionary = {"state": &"tree", "edge_proximity": 0.0}
const RES_SHELTER_CENTER: Dictionary = {"state": &"shelter", "edge_proximity": 0.0}
const EMPTY_RECTS: Array = []

static var _cache_msec: int = -1000
static var _cache_tree_id: int = 0
static var _cache_level: int = -999
static var _cache_pos: Vector2 = Vector2(1e9, 1e9)
static var _cache_res: Dictionary = {}


static func invalidate_cache() -> void:
	_cache_msec = -1000
	_cache_tree_id = 0
	_cache_level = -999
	_cache_pos = Vector2(1e9, 1e9)
	_cache_res = {}


static func sample_when_raining(tree: SceneTree, player_pos: Vector2, player_level: int = 0, is_raining: bool = true) -> Dictionary:
	if not is_raining:
		return RES_OPEN
	return sample_overhead(tree, player_pos, player_level)


static func sample_overhead(tree: SceneTree, player_pos: Vector2, player_level: int = 0) -> Dictionary:
	if tree == null:
		return RES_OPEN

	var tree_id: int = tree.get_instance_id()
	var now_msec: int = Time.get_ticks_msec()
	if (
		tree_id == _cache_tree_id
		and player_level == _cache_level
		and (now_msec - _cache_msec) >= 0
		and (now_msec - _cache_msec) <= 33
		and player_pos.distance_squared_to(_cache_pos) <= 4.0
		and not _cache_res.is_empty()
	):
		return _cache_res

	var res: Dictionary = RES_OPEN
	var edge_prox: float = _check_shelters(tree, player_pos, player_level)
	if edge_prox >= 0.0:
		if edge_prox <= 0.0001:
			res = RES_SHELTER_CENTER
		else:
			var st: StringName = &"shelter_edge" if edge_prox >= 0.35 else &"shelter"
			res = {"state": st, "edge_proximity": edge_prox}
	elif _check_tree_canopy(tree, player_pos):
		res = RES_TREE

	_cache_msec = now_msec
	_cache_tree_id = tree_id
	_cache_level = player_level
	_cache_pos = player_pos
	_cache_res = res
	return res


static func _check_shelters(tree: SceneTree, player_pos: Vector2, player_level: int) -> float:
	var covered: bool = false
	var best_inner_dist: float = -1.0

	for node: Node in tree.get_nodes_in_group(GROUP_LAYERED_BUILDING):
		var bldg: Node2D = node as Node2D
		if bldg == null or not bldg.is_visible_in_tree():
			continue
		if bldg.global_position.distance_squared_to(player_pos) > 360.0 * 360.0:
			continue
		if not bldg.has_method(&"get_rain_shelter_rects"):
			continue
		var rects: Array = bldg.call(&"get_rain_shelter_rects", player_level) as Array
		if rects.is_empty():
			continue
		var local_p: Vector2 = bldg.to_local(player_pos)
		var open_all_sides: bool = bool(bldg.get_meta(&"rain_shelter_open_all_sides", false))
		for r_var: Variant in rects:
			var rect: Rect2 = r_var as Rect2
			if rect.has_point(local_p):
				covered = true
				var d: float = _distance_to_roof_edge(local_p, rect, open_all_sides)
				if d > best_inner_dist:
					best_inner_dist = d

	for node: Node in tree.get_nodes_in_group(GROUP_SHELTER_ZONE):
		var zone: Node2D = node as Node2D
		if zone == null or not zone.is_visible_in_tree():
			continue
		if zone.global_position.distance_squared_to(player_pos) > 960.0 * 960.0:
			continue
		var rects: Array = _extract_zone_rects(zone, player_level)
		if rects.is_empty():
			continue
		var local_p: Vector2 = zone.to_local(player_pos)
		var open_all_sides: bool = bool(zone.get_meta(&"rain_shelter_open_all_sides", false))
		for r_var: Variant in rects:
			var rect: Rect2 = r_var as Rect2
			if rect.has_point(local_p):
				covered = true
				var d: float = _distance_to_roof_edge(local_p, rect, open_all_sides)
				if d > best_inner_dist:
					best_inner_dist = d

	if not covered:
		return -1.0
	return clampf(1.0 - (best_inner_dist / EDGE_BAND_PX), 0.0, 1.0)


static func _extract_zone_rects(zone: Node2D, player_level: int) -> Array:
	if zone.has_method(&"get_rain_shelter_rects"):
		return zone.call(&"get_rain_shelter_rects", player_level) as Array
	var zone_level: int = int(zone.get_meta(&"rain_shelter_level", 0))
	if zone_level != player_level:
		return EMPTY_RECTS
	var raw: Variant = zone.get_meta(&"rain_shelter_rects", EMPTY_RECTS)
	if raw is Array:
		return raw as Array
	if raw is Rect2:
		return [raw as Rect2]
	return EMPTY_RECTS


static func _distance_to_roof_edge(p: Vector2, rect: Rect2, open_all_sides: bool) -> float:
	var dl: float = p.x - rect.position.x
	var dr: float = rect.end.x - p.x
	var db: float = rect.end.y - p.y
	var d: float = minf(minf(dl, dr), db)
	if open_all_sides:
		var dt: float = p.y - rect.position.y
		d = minf(d, dt)
	return maxf(0.0, d)


static func _check_tree_canopy(tree: SceneTree, player_pos: Vector2) -> bool:
	for node: Node in tree.get_nodes_in_group(GROUP_CANOPY_TREE):
		var tnode: Node2D = node as Node2D
		if tnode == null or not tnode.is_visible_in_tree():
			continue
		if tnode.global_position.distance_squared_to(player_pos) > MAX_TREE_REACH_SQ:
			continue
		if tnode.has_method(&"is_felled") and bool(tnode.call(&"is_felled")):
			continue
		var radius: float = float(tnode.get_meta(&"canopy_radius", 42.0))
		var offset: Vector2 = tnode.get_meta(&"canopy_offset", Vector2(0.0, -22.0)) as Vector2
		var center: Vector2 = tnode.global_position + offset
		var dx: float = player_pos.x - center.x
		var dy: float = player_pos.y - center.y
		if absf(dx) > radius or absf(dy) > radius:
			continue
		var nx: float = dx / maxf(1.0, radius)
		var ny: float = dy / maxf(1.0, radius * 0.78)
		if nx * nx + ny * ny <= 1.0:
			return true
	return false

class_name PlayerWaterNav
extends RefCounted
## Utilitas statis deteksi air, jembatan, & target memanjat tepi sungai untuk Player.

const LAYER_WORLD: int = 1
const LAYER_NPC: int = 8
const LAYER_WATER: int = 128

const FOOT_BOX_SIZE: Vector2 = Vector2(13.0, 7.0)
const FOOT_OFFSET: Vector2 = Vector2(0.0, -3.0)
const BLOCK_BOX_SIZE: Vector2 = Vector2(11.0, 5.5)

const FOOT_SAMPLE_0: Vector2 = FOOT_OFFSET
const FOOT_SAMPLE_1: Vector2 = Vector2(-FOOT_BOX_SIZE.x * 0.5, -6.5)
const FOOT_SAMPLE_2: Vector2 = Vector2(FOOT_BOX_SIZE.x * 0.5, -6.5)
const FOOT_SAMPLE_3: Vector2 = Vector2(-FOOT_BOX_SIZE.x * 0.5, 0.5)
const FOOT_SAMPLE_4: Vector2 = Vector2(FOOT_BOX_SIZE.x * 0.5, 0.5)

const WATER_ENTRY_DISTS: Array[float] = [18.0, 22.0, 14.0, 26.0]
const BANK_MANTLE_ANGLES: Array[float] = [0.0, 0.35, -0.35]
const BANK_MANTLE_DISTS: Array[float] = [12.0, 16.0, 20.0, 24.0, 28.0]

static var _point_query: PhysicsPointQueryParameters2D = null
static var _shape_query: PhysicsShapeQueryParameters2D = null
static var _block_rect_shape: RectangleShape2D = null
static var _ray_query: PhysicsRayQueryParameters2D = null
static var _empty_rids: Array[RID] = []
static var _single_exclude_rids: Array[RID] = []

static var _bridge_cache_root_id: int = 0
static var _bridge_cache_n1: int = -1
static var _bridge_cache_n2: int = -1
static var _bridge_cache_last1: int = 0
static var _bridge_cache_last2: int = 0
static var _bridge_cache_nodes: Array[Node] = []


static func resolve_map_root(player: Node, world_pos: Vector2) -> Node:
	if player == null:
		return null
	var parent_node: Node = player.get_parent()
	if parent_node == null:
		return null
	if parent_node.name == &"Chunks":
		var target_rid: StringName = WorldLayout.region_at(world_pos)
		var child_count: int = parent_node.get_child_count()
		for i: int in child_count:
			var ch: Node = parent_node.get_child(i)
			if ch is Node2D and target_rid != &"" and str(ch.get_meta("region_id", "")) == str(target_rid):
				return ch
		for j: int in child_count:
			var ch2: Node = parent_node.get_child(j)
			var rid2: StringName = StringName(str(ch2.get_meta("region_id", "")))
			if WorldLayout.is_benua_id(rid2) and WorldLayout.get_rect(rid2).has_point(Vector2i(world_pos)):
				return ch2
	if parent_node.name == &"YSorted" and parent_node.get_parent() != null:
		return parent_node.get_parent()
	return parent_node


static func get_region_id_at(player: Node, world_pos: Vector2) -> StringName:
	var root_node: Node = resolve_map_root(player, world_pos)
	if root_node == null:
		return &""
	return StringName(str(root_node.get_meta("region_id", root_node.name)).to_lower())


static func get_biome_water_colors(player: Node, world_pos: Vector2) -> Dictionary:
	var rid: StringName = get_region_id_at(player, world_pos)
	if rid == &"swamp":
		return {
			"foam": Color(0.84, 0.93, 0.72, 0.94),
			"tint": Color(0.24, 0.36, 0.24, 1.0),
			"ring": Color(0.76, 0.88, 0.64, 0.76),
		}
	if rid == &"snow":
		return {
			"foam": Color(0.93, 0.98, 1.0, 0.96),
			"tint": Color(0.32, 0.62, 0.86, 1.0),
			"ring": Color(0.88, 0.96, 1.0, 0.82),
		}
	return {
		"foam": Color(0.88, 0.97, 1.0, 0.95),
		"tint": Color(0.22, 0.56, 0.80, 1.0),
		"ring": Color(0.84, 0.96, 1.0, 0.80),
	}


static func _is_bridge_or_dock_candidate(ch_b: Node) -> bool:
	if ch_b is DockBoatRig:
		return true
	return ch_b is Sprite2D and String(ch_b.name).begins_with("Bridge")


static func _node_covers_bridge_point(ch_b: Node, local_pos: Vector2) -> bool:
	if ch_b is DockBoatRig:
		var dbr: DockBoatRig = ch_b as DockBoatRig
		var pr: Rect2 = dbr.get_pier_local_rect()
		return pr.size.x > 0.0 and pr.has_point(local_pos - dbr.position)
	if ch_b is Sprite2D:
		var bspr: Sprite2D = ch_b as Sprite2D
		if bspr.texture != null:
			var bsz: Vector2 = bspr.texture.get_size() * bspr.scale
			var bpos: Vector2 = bspr.position - (bsz * 0.5 if bspr.centered else Vector2.ZERO)
			return Rect2(bpos, bsz).grow(2.0).has_point(local_pos)
	return false


static func _ensure_bridge_cache(root_node: Node, ys_node: Node) -> void:
	var root_id: int = root_node.get_instance_id()
	var n1: int = root_node.get_child_count()
	var last1: int = root_node.get_child(n1 - 1).get_instance_id() if n1 > 0 else 0
	var n2: int = ys_node.get_child_count() if ys_node != null else -1
	var last2: int = ys_node.get_child(n2 - 1).get_instance_id() if n2 > 0 else 0
	var valid: bool = (
		root_id == _bridge_cache_root_id
		and n1 == _bridge_cache_n1
		and n2 == _bridge_cache_n2
		and last1 == _bridge_cache_last1
		and last2 == _bridge_cache_last2
	)
	if valid:
		for cached_n: Node in _bridge_cache_nodes:
			if not is_instance_valid(cached_n):
				valid = false
				break
	if valid:
		return
	_bridge_cache_root_id = root_id
	_bridge_cache_n1 = n1
	_bridge_cache_n2 = n2
	_bridge_cache_last1 = last1
	_bridge_cache_last2 = last2
	_bridge_cache_nodes.clear()
	for i: int in n1:
		var ch_r: Node = root_node.get_child(i)
		if _is_bridge_or_dock_candidate(ch_r):
			_bridge_cache_nodes.append(ch_r)
	if ys_node != null and n2 > 0:
		for j: int in n2:
			var ch_y: Node = ys_node.get_child(j)
			if _is_bridge_or_dock_candidate(ch_y):
				_bridge_cache_nodes.append(ch_y)


static func is_point_on_bridge(player: Node, world_pos: Vector2) -> bool:
	if player != null and player.get_parent() != null and player.get_parent().name == &"Chunks":
		var world: BenuaWorld = player.get_parent().get_parent() as BenuaWorld
		if world != null and world.get_continent_terrain() != null and world.get_continent_terrain().is_bridge_at(world_pos):
			return true
	var root_node: Node = resolve_map_root(player, world_pos)
	if root_node == null:
		return false
	var root_2d: Node2D = root_node as Node2D
	var local_pos: Vector2 = world_pos
	if root_2d != null:
		local_pos = root_2d.to_local(world_pos) if root_2d.is_inside_tree() else (world_pos - root_2d.position)
	var rid_cur: StringName = StringName(str(root_node.get_meta("region_id", root_node.name)).to_lower())
	if BridgesData.LIST.has(rid_cur):
		var br_list: Array = BridgesData.LIST[rid_cur] as Array
		for br_v: Variant in br_list:
			if Rect2(br_v as Rect2i).grow(2.0).has_point(local_pos):
				return true
	var ys_node: Node = root_node.get_node_or_null("YSorted")
	_ensure_bridge_cache(root_node, ys_node)
	if _bridge_cache_nodes.is_empty():
		return false
	for ch_b: Node in _bridge_cache_nodes:
		if _node_covers_bridge_point(ch_b, local_pos):
			return true
	return false


static func _is_tile_water(player: Node, world_pos: Vector2) -> bool:
	if player != null and player.get_parent() != null and player.get_parent().name == &"Chunks" and WorldLayout.region_at(world_pos) == &"":
		var benua: BenuaWorld = player.get_parent().get_parent() as BenuaWorld
		if benua != null and benua.get_continent_terrain() != null:
			return benua.get_continent_terrain().water_at(world_pos)
		return ContinentGeography.water_at(world_pos)
	var root_node: Node = resolve_map_root(player, world_pos)
	if root_node == null:
		return false
	var root_2d: Node2D = root_node as Node2D
	var local_pos: Vector2 = world_pos
	if root_2d != null:
		local_pos = root_2d.to_local(world_pos) if root_2d.is_inside_tree() else (world_pos - root_2d.position)
	var cell: Vector2i = Vector2i(floori(local_pos.x / 16.0), floori(local_pos.y / 16.0))
	var gter: TileMapLayer = root_node.get_node_or_null("GroundTerrain") as TileMapLayer
	if gter != null and gter.get_cell_source_id(cell) != -1:
		var ac: Vector2i = gter.get_cell_atlas_coords(cell)
		return ac.x >= 12 and (ac.y == 0 or ac.y == 1)
	var gw: TileMapLayer = root_node.get_node_or_null("GroundWater") as TileMapLayer
	if gw != null and gw.get_cell_source_id(cell) != -1:
		return true
	return false


static func is_point_in_water(player: Node2D, world_pos: Vector2) -> bool:
	if player == null or is_point_on_bridge(player, world_pos):
		return false
	if player.is_inside_tree() and player.get_world_2d() != null:
		var space: PhysicsDirectSpaceState2D = player.get_world_2d().direct_space_state
		if space != null:
			if _point_query == null:
				_point_query = PhysicsPointQueryParameters2D.new()
			_point_query.position = world_pos
			_point_query.collision_mask = LAYER_WATER
			_point_query.collide_with_bodies = true
			_point_query.collide_with_areas = false
			_point_query.exclude = _empty_rids
			if not space.intersect_point(_point_query, 1).is_empty():
				return true
	return _is_tile_water(player, world_pos)


static func is_footbox_clear_of_water(player: Node2D, world_pos: Vector2) -> bool:
	if is_point_in_water(player, world_pos + FOOT_SAMPLE_0):
		return false
	if is_point_in_water(player, world_pos + FOOT_SAMPLE_1):
		return false
	if is_point_in_water(player, world_pos + FOOT_SAMPLE_2):
		return false
	if is_point_in_water(player, world_pos + FOOT_SAMPLE_3):
		return false
	if is_point_in_water(player, world_pos + FOOT_SAMPLE_4):
		return false
	return true


static func is_point_world_blocked(player: CollisionObject2D, world_pos: Vector2) -> bool:
	if player == null or not player.is_inside_tree() or player.get_world_2d() == null:
		return false
	var space: PhysicsDirectSpaceState2D = player.get_world_2d().direct_space_state
	if space == null:
		return false
	if _block_rect_shape == null:
		_block_rect_shape = RectangleShape2D.new()
		_block_rect_shape.size = BLOCK_BOX_SIZE
	else:
		_block_rect_shape.size = BLOCK_BOX_SIZE
	if _shape_query == null:
		_shape_query = PhysicsShapeQueryParameters2D.new()
	_shape_query.shape = _block_rect_shape
	_shape_query.transform = Transform2D(0.0, world_pos + FOOT_OFFSET)
	_shape_query.motion = Vector2.ZERO
	_shape_query.margin = 0.0
	_shape_query.collision_mask = LAYER_WORLD | LAYER_NPC
	_shape_query.collide_with_bodies = true
	_shape_query.collide_with_areas = false
	if _single_exclude_rids.size() != 1:
		_single_exclude_rids.resize(1)
	_single_exclude_rids[0] = player.get_rid()
	_shape_query.exclude = _single_exclude_rids
	var blocked: bool = not space.intersect_shape(_shape_query, 1).is_empty()
	_shape_query.exclude = _empty_rids
	return blocked


static func is_path_world_clear(player: CollisionObject2D, from_pos: Vector2, to_pos: Vector2) -> bool:
	if player == null or not player.is_inside_tree() or player.get_world_2d() == null:
		return true
	var space: PhysicsDirectSpaceState2D = player.get_world_2d().direct_space_state
	if space == null:
		return true
	if _ray_query == null:
		_ray_query = PhysicsRayQueryParameters2D.new()
	_ray_query.from = from_pos + FOOT_OFFSET
	_ray_query.to = to_pos + FOOT_OFFSET
	_ray_query.collision_mask = LAYER_WORLD
	_ray_query.collide_with_bodies = true
	_ray_query.collide_with_areas = false
	_ray_query.hit_from_inside = false
	if _single_exclude_rids.size() != 1:
		_single_exclude_rids.resize(1)
	_single_exclude_rids[0] = player.get_rid()
	_ray_query.exclude = _single_exclude_rids
	var clear: bool = space.intersect_ray(_ray_query).is_empty()
	_ray_query.exclude = _empty_rids
	return clear


static func can_player_start_swim(player: Player) -> bool:
	if player == null or not player.is_inside_tree():
		return false
	if player._is_sitting or player.is_in_combat():
		return false
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return false
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		if gs.is_indoor or gs.is_dark_cave:
			return false
		if gs.story_stage == 1:
			return false
	return true


static func find_water_entry_target(player: Player, dir: Vector2) -> Dictionary:
	if not can_player_start_swim(player) or dir.length_squared() < 0.01:
		return {"ok": false}
	var dir_n: Vector2 = dir.normalized()
	for dist: float in WATER_ENTRY_DISTS:
		var cand: Vector2 = player.global_position + dir_n * dist
		if not is_point_in_water(player, cand + FOOT_OFFSET):
			continue
		if is_point_world_blocked(player, cand):
			continue
		if not is_path_world_clear(player, player.global_position, cand):
			continue
		return {"ok": true, "target": cand, "dir": dir_n}
	return {"ok": false}


static func find_bank_mantle_target(player: Player, dir: Vector2) -> Dictionary:
	if player == null or dir.length_squared() < 0.01:
		return {"ok": false}
	var base_dir: Vector2 = dir.normalized()
	for ang: float in BANK_MANTLE_ANGLES:
		var cand_dir: Vector2 = base_dir.rotated(ang)
		for dist: float in BANK_MANTLE_DISTS:
			var cand: Vector2 = player.global_position + cand_dir * dist
			if is_point_on_bridge(player, cand):
				continue
			if not is_footbox_clear_of_water(player, cand):
				continue
			if is_point_world_blocked(player, cand):
				continue
			if not is_path_world_clear(player, player.global_position, cand):
				continue
			return {"ok": true, "target": cand, "dir": cand_dir}
	return {"ok": false}

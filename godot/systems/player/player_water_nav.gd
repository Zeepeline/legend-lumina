class_name PlayerWaterNav
extends RefCounted
## Utilitas statis deteksi air, jembatan, & target memanjat tepi sungai untuk Player.

const LAYER_WORLD: int = 1
const LAYER_NPC: int = 8
const LAYER_WATER: int = 128

const FOOT_BOX_SIZE: Vector2 = Vector2(13.0, 7.0)
const FOOT_OFFSET: Vector2 = Vector2(0.0, -3.0)


static func resolve_map_root(player: Node, world_pos: Vector2) -> Node:
	if player == null:
		return null
	var parent_node: Node = player.get_parent()
	if parent_node == null:
		return null
	if parent_node.name == &"Chunks":
		var target_rid: StringName = WorldLayout.region_at(world_pos)
		for ch: Node in parent_node.get_children():
			if ch is Node2D and target_rid != &"" and str(ch.get_meta("region_id", "")) == str(target_rid):
				return ch
		for ch2: Node in parent_node.get_children():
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


static func is_point_on_bridge(player: Node, world_pos: Vector2) -> bool:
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
	for container_b: Node in [root_node, ys_node]:
		if container_b == null:
			continue
		for ch_b: Node in container_b.get_children():
			if ch_b is DockBoatRig:
				var dbr: DockBoatRig = ch_b as DockBoatRig
				var pr: Rect2 = dbr.get_pier_local_rect()
				if pr.size.x > 0.0 and pr.has_point(local_pos - dbr.position):
					return true
			elif ch_b is Sprite2D and ch_b.name.begins_with("Bridge"):
				var bspr: Sprite2D = ch_b as Sprite2D
				if bspr.texture != null:
					var bsz: Vector2 = bspr.texture.get_size() * bspr.scale
					var bpos: Vector2 = bspr.position - (bsz * 0.5 if bspr.centered else Vector2.ZERO)
					if Rect2(bpos, bsz).grow(2.0).has_point(local_pos):
						return true
	return false


static func _is_tile_water(player: Node, world_pos: Vector2) -> bool:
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
			var pq: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
			pq.position = world_pos
			pq.collision_mask = LAYER_WATER
			pq.collide_with_bodies = true
			pq.collide_with_areas = false
			if not space.intersect_point(pq, 1).is_empty():
				return true
	return _is_tile_water(player, world_pos)


static func is_footbox_clear_of_water(player: Node2D, world_pos: Vector2) -> bool:
	var half_w: float = FOOT_BOX_SIZE.x * 0.5
	var samples: Array[Vector2] = [
		world_pos + FOOT_OFFSET,
		world_pos + Vector2(-half_w, -6.5),
		world_pos + Vector2(half_w, -6.5),
		world_pos + Vector2(-half_w, 0.5),
		world_pos + Vector2(half_w, 0.5),
	]
	for pt: Vector2 in samples:
		if is_point_in_water(player, pt):
			return false
	return true


static func is_point_world_blocked(player: CollisionObject2D, world_pos: Vector2) -> bool:
	if player == null or not player.is_inside_tree() or player.get_world_2d() == null:
		return false
	var space: PhysicsDirectSpaceState2D = player.get_world_2d().direct_space_state
	if space == null:
		return false
	var shp: RectangleShape2D = RectangleShape2D.new()
	shp.size = Vector2(11.0, 5.5)
	var sq: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	sq.shape = shp
	sq.transform = Transform2D(0.0, world_pos + FOOT_OFFSET)
	sq.collision_mask = LAYER_WORLD | LAYER_NPC
	sq.collide_with_bodies = true
	sq.collide_with_areas = false
	sq.exclude = [player.get_rid()]
	return not space.intersect_shape(sq, 1).is_empty()


static func is_path_world_clear(player: CollisionObject2D, from_pos: Vector2, to_pos: Vector2) -> bool:
	if player == null or not player.is_inside_tree() or player.get_world_2d() == null:
		return true
	var space: PhysicsDirectSpaceState2D = player.get_world_2d().direct_space_state
	if space == null:
		return true
	var rq: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
		from_pos + FOOT_OFFSET,
		to_pos + FOOT_OFFSET,
		LAYER_WORLD,
		[player.get_rid()]
	)
	rq.collide_with_bodies = true
	rq.collide_with_areas = false
	return space.intersect_ray(rq).is_empty()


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
	for dist: float in [18.0, 22.0, 14.0, 26.0]:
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
	var angles: Array[float] = [0.0, 0.35, -0.35]
	for ang: float in angles:
		var cand_dir: Vector2 = base_dir.rotated(ang)
		for dist: float in [12.0, 16.0, 20.0, 24.0, 28.0]:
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

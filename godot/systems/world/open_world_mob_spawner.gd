extends Node2D
## Mob kecil pada medan penghubung: rumput, tepian air tawar, dan pasir pesisir.

const ENEMY: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const SLIME: EnemyData = preload("res://data/enemies/ember_slime.tres")
const SAND_BLOB: EnemyData = preload("res://data/enemies/sand_blob.tres")
const MOSS_BALL: EnemyData = preload("res://data/enemies/moss_ball.tres")
const WATER_DROP: EnemyData = preload("res://data/enemies/water_drop.tres")
const LIVING_PEBBLE: EnemyData = preload("res://data/enemies/living_pebble.tres")
const CLOUD_PUDDING: EnemyData = preload("res://data/enemies/cloud_pudding.tres")
const TWIG_DOLL: EnemyData = preload("res://data/enemies/twig_doll.tres")
const BANDIT_BRUTE: EnemyData = preload("res://data/enemies/bandit_brute.tres")
const STEP: int = 256
const MAX_ACTIVE: int = 10
const LOW_ACTIVE: int = 7
const RESPAWN_SECONDS: float = 120.0
const SPAWN_RADIUS: float = 760.0
const DESPAWN_RADIUS: float = 1100.0
const CARAVAN_SAFE_RADIUS: float = 240.0
const SHOP_BEACON_SAFE_RADIUS: float = 220.0
const COAST_BUILDING_SAFE_RADIUS_SQ: float = 240.0 * 240.0
const COAST_NPC_SAFE_RADIUS_SQ: float = 160.0 * 160.0
const ENEMY_SPACING_RADIUS_SQ: float = 96.0 * 96.0
const ROAD_CARAVAN_POST_LOCAL: Vector2 = Vector2(395.0, 1185.0)
const KGATE_CARAVAN_STATION_LOCAL: Vector2 = Vector2(1668.0, 562.0)
const MEADOW_SHOP_LOCAL: Vector2 = Vector2(248.0, 372.0)
const SETTLEMENTS: Array[StringName] = [&"village", &"arena", &"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah", &"desa_pertanian", &"desa_rempah", &"desa_ternak", &"desa_pesisir", &"ibu_kota"]
const FOOTPRINT: Array[Vector2] = [Vector2.ZERO, Vector2(-24, -24), Vector2(24, -24), Vector2(-24, 24), Vector2(24, 24)]
const SAND_OFFSETS: Array[Vector2] = [Vector2.ZERO, Vector2(0, -16), Vector2(0, 16), Vector2(-16, 0), Vector2(16, 0), Vector2(0, -32), Vector2(0, 32), Vector2(-32, 0), Vector2(32, 0)]
const FRESHWATER_DISTANCES: Array[float] = [64.0, 128.0]
const FRESHWATER_AXES: Array[Vector2] = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2(-0.707, -0.707), Vector2(0.707, -0.707), Vector2(-0.707, 0.707), Vector2(0.707, 0.707)]
const OPEN_SPAWN_BIOMES: Array[StringName] = [
	&"grassland", &"flower_meadow", &"woodland", &"autumn_woods",
	&"pine_highlands", &"golden_steppe", &"river_valley",
]

var _world: Node2D = null
var _terrain: ContinentTerrain = null
var _active: Dictionary = {}
var _defeated: Dictionary = {}
var _packs: Dictionary = {} # key -> anggota kawanan yang pernah tercatat
var _sites: Array[Vector2] = []
var _safe_trade_anchors: PackedVector2Array = PackedVector2Array()
var _safe_trade_radii: PackedFloat32Array = PackedFloat32Array()
var _safe_trade_ready: bool = false
var _rock_site: Vector2 = Vector2.ZERO
var _wind_site: Vector2 = Vector2.ZERO
var _forest_site: Vector2 = Vector2.ZERO
var _deepwood_site: Vector2 = Vector2.ZERO
var _road_site: Vector2 = Vector2.ZERO
var _village_site: Vector2 = Vector2.ZERO
var _elapsed: float = 0.0
var _closing: bool = false
var _circle_shape: CircleShape2D = CircleShape2D.new()
var _shape_query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
var _candidate_cursor: int = 0
var _candidate_center: Vector2i = Vector2i(2147483647, 2147483647)
var _in_spawn_cycle: bool = false
var _cached_enemy_positions: PackedVector2Array = PackedVector2Array()
var _cached_npc_positions: PackedVector2Array = PackedVector2Array()
var _coast_bldg_region_id: int = 0
var _coast_bldg_sig: int = -1
var _coast_bldg_positions: PackedVector2Array = PackedVector2Array()


func _init() -> void:
	_circle_shape.radius = SLIME.collision_radius + 6.0
	_shape_query.shape = _circle_shape
	_shape_query.collision_mask = 141
	_shape_query.collide_with_areas = false


static func _region_to_world(rid: StringName, local_pos: Vector2) -> Vector2:
	return Vector2(WorldLayout.get_rect(rid).position) + local_pos


func _add_safe_trade_anchor(world_pos: Vector2, radius: float) -> void:
	if not world_pos.is_finite() or radius <= 0.0:
		return
	_safe_trade_anchors.append(world_pos)
	_safe_trade_radii.append(radius)


func _ensure_safe_trade_anchors() -> void:
	if _safe_trade_ready:
		return
	_safe_trade_ready = true
	_safe_trade_anchors.clear()
	_safe_trade_radii.clear()
	# 1) Seluruh 10 Pos Kafilah (9 CARAVAN_POSTS + pos road KusirKafilah + CaravanStation kgate) -> radius 240 px
	for rid_v: Variant in WorldEnvBinder.CARAVAN_POSTS.keys():
		var rid: StringName = rid_v as StringName
		var ccfg: Dictionary = WorldEnvBinder.CARAVAN_POSTS[rid] as Dictionary
		if ccfg.has("pos"):
			_add_safe_trade_anchor(_region_to_world(rid, ccfg["pos"] as Vector2), CARAVAN_SAFE_RADIUS)
	_add_safe_trade_anchor(_region_to_world(&"road", ROAD_CARAVAN_POST_LOCAL), CARAVAN_SAFE_RADIUS)
	_add_safe_trade_anchor(_region_to_world(&"kgate", KGATE_CARAVAN_STATION_LOCAL), CARAVAN_SAFE_RADIUS)

	# 2) Seluruh 6 Lapak Toko Regional (+ meadow_shop PedagangBayu) -> radius 220 px
	for srid_v: Variant in WorldEnvBinder.REGIONAL_SHOPS.keys():
		var srid: StringName = srid_v as StringName
		var scfg: Dictionary = WorldEnvBinder.REGIONAL_SHOPS[srid] as Dictionary
		if scfg.has("pos"):
			_add_safe_trade_anchor(_region_to_world(srid, scfg["pos"] as Vector2), SHOP_BEACON_SAFE_RADIUS)
	_add_safe_trade_anchor(_region_to_world(&"meadow", MEADOW_SHOP_LOCAL), SHOP_BEACON_SAFE_RADIUS)

	# 3) Kedua Suar Penyelamatan Perahu BoatRescueBeacon_* -> radius 220 px
	for spot_key: Variant in BenuaTrafficController.CURATED_BOAT_SHORE_SPOTS.keys():
		var spot_pos: Vector2 = BenuaTrafficController.CURATED_BOAT_SHORE_SPOTS[spot_key] as Vector2
		_add_safe_trade_anchor(spot_pos, SHOP_BEACON_SAFE_RADIUS)


func _is_trade_safe(point: Vector2) -> bool:
	_ensure_safe_trade_anchors()
	for i: int in _safe_trade_anchors.size():
		var r: float = _safe_trade_radii[i]
		if point.distance_squared_to(_safe_trade_anchors[i]) < r * r:
			return false
	return true


func get_active_population_limit() -> int:
	if GameStateStore.ref != null and not GameStateStore.ref.visual_quality_high:
		return LOW_ACTIVE
	return MAX_ACTIVE


func configure(world: Node2D) -> void:
	_world = world
	if world != null and world.has_method(&"get_continent_terrain"):
		_terrain = world.call(&"get_continent_terrain") as ContinentTerrain
	elif world != null:
		_terrain = world.get("_continent_terrain") as ContinentTerrain
	else:
		_terrain = null
	name = "SlimeLiar"
	y_sort_enabled = true
	_circle_shape.radius = SLIME.collision_radius + 6.0
	_shape_query.shape = _circle_shape
	_shape_query.collision_mask = 141
	_shape_query.collide_with_areas = false
	_sites.clear()
	_safe_trade_ready = false
	_ensure_safe_trade_anchors()
	var design: Dictionary = ContinentGeography.data()
	_rock_site = ContinentGeography.region_center("cave")
	_wind_site = ContinentGeography.region_center("meadow")
	_forest_site = ContinentGeography.region_center("forest")
	_deepwood_site = ContinentGeography.region_center("deepwood")
	_road_site = ContinentGeography.region_center("road")
	_village_site = ContinentGeography.region_center("village")
	for group: String in ["landmarks", "activities"]:
		var group_items: Array = design.get(group, []) as Array
		for item_v: Variant in group_items:
			var site: Dictionary = item_v as Dictionary
			var raw: Array = site["position"] as Array
			_sites.append(Vector2(float(raw[0]), float(raw[1])))


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return


func _physics_process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if _closing or not is_instance_valid(_world) or not is_instance_valid(_terrain):
		return
	_elapsed += delta
	if _elapsed < 0.5:
		return
	_elapsed = 0.0
	var player: Node2D = _world.call(&"get_player") as Node2D if _world.has_method(&"get_player") else _world.get("_player") as Node2D
	if not is_instance_valid(player):
		return
	_update_at(player.global_position)


func _refresh_group_position_caches() -> void:
	_cached_enemy_positions.clear()
	_cached_npc_positions.clear()
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	for enemy_node: Node in tree.get_nodes_in_group(&"enemies"):
		if enemy_node is Node2D and is_instance_valid(enemy_node):
			_cached_enemy_positions.append((enemy_node as Node2D).global_position)
	for npc_node: Node in tree.get_nodes_in_group(&"npcs"):
		if npc_node is Node2D and is_instance_valid(npc_node):
			_cached_npc_positions.append((npc_node as Node2D).global_position)


func _update_at(player_point: Vector2) -> void:
	var active_keys: Array[Vector2i] = []
	active_keys.assign(_active.keys())
	for key: Vector2i in active_keys:
		var enemy: EnemyBase = _active[key] as EnemyBase
		if not is_instance_valid(enemy):
			_active.erase(key)
			_packs.erase(key)
			continue
		if enemy.pack_brain != null:
			_packs[key] = enemy.get_pack_members()
		if enemy.hp <= 0:
			_hand_over(key, enemy)
			continue
		if enemy.global_position.distance_to(player_point) > DESPAWN_RADIUS or not _ground_ready(enemy.home_pos):
			_dismiss(enemy)
	var limit: int = get_active_population_limit()
	# Saat kualitas diturunkan, lepaskan slime terjauh dari pemain terlebih dahulu.
	var live: Array[Vector2i] = []
	live.assign(_active.keys())
	var live_dists: Dictionary = {}
	for key: Vector2i in live:
		live_dists[key] = (_active[key] as Node2D).global_position.distance_squared_to(player_point)
	live.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return float(live_dists[a]) > float(live_dists[b]))
	var population: int = 0
	for key: Vector2i in live:
		population += _head_count(_active[key] as EnemyBase)
	while population > limit and not live.is_empty():
		var drop_key: Vector2i = live.pop_front()
		var enemy: EnemyBase = _active[drop_key] as EnemyBase
		population -= _head_count(enemy)
		if enemy.hp > 0:
			_dismiss(enemy)
	if population >= limit:
		return
	if StoryManager.ref != null and StoryManager.ref.is_prolog_tutorial_active():
		return
	var candidates: Array[Vector2i] = []
	var candidate_positions: Dictionary = {}
	var candidate_dists: Dictionary = {}
	var center: Vector2i = Vector2i((player_point / float(STEP)).floor())
	if center != _candidate_center:
		_candidate_center = center
		_candidate_cursor = 0
	for y: int in range(center.y - 3, center.y + 4):
		for x: int in range(center.x - 3, center.x + 4):
			var ckey: Vector2i = Vector2i(x, y)
			var cpos: Vector2 = slot_position(ckey)
			candidates.append(ckey)
			candidate_positions[ckey] = cpos
			candidate_dists[ckey] = cpos.distance_squared_to(player_point)
	candidates.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return float(candidate_dists[a]) < float(candidate_dists[b]))
	var min_spawn_sq: float = 220.0 * 220.0
	var max_spawn_sq: float = SPAWN_RADIUS * SPAWN_RADIUS
	var attempts: int = 0
	_refresh_group_position_caches()
	_in_spawn_cycle = true
	for scan_index: int in candidates.size():
		var candidate_index: int = (_candidate_cursor + scan_index) % candidates.size()
		var key: Vector2i = candidates[candidate_index]
		if _active.has(key) or _cooldown(key) > 0.0:
			continue
		var anchor: Vector2 = candidate_positions[key] as Vector2
		var anchor_dist_sq: float = float(candidate_dists[key])
		if anchor_dist_sq < min_spawn_sq or anchor_dist_sq > max_spawn_sq or _on_screen(anchor, player_point):
			continue
		attempts += 1
		var point: Vector2 = _spawn_point(key)
		var point_dist_sq: float = point.distance_squared_to(player_point)
		if point_dist_sq >= min_spawn_sq and point_dist_sq <= max_spawn_sq and not _on_screen(point, player_point) and can_spawn_at(point):
			_in_spawn_cycle = false
			_spawn(key, point, limit - population)
			_candidate_cursor = (candidate_index + 1) % candidates.size()
			return # Hanya satu instance baru per pemeriksaan.
		if attempts >= 12:
			_in_spawn_cycle = false
			_candidate_cursor = (candidate_index + 1) % candidates.size()
			return
	_in_spawn_cycle = false
	_candidate_cursor = 0


static func _slot_offset(x: int, y: int, salt: int) -> int:
	var h: int = (x * 374761393 + y * 668265263 + salt * 2147483647) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
	h = (h ^ (h >> 16)) & 0x7fffffff
	return -56 + (h % 113)


func slot_position(key: Vector2i) -> Vector2:
	return Vector2(key * STEP) + Vector2(128 + _slot_offset(key.x, key.y, 101), 128 + _slot_offset(key.x, key.y, 103))


func _spawn_point(key: Vector2i) -> Vector2:
	var anchor: Vector2 = slot_position(key)
	if not _is_sand(anchor):
		return anchor
	# Pita pasir lebih sempit dari grid slot: geser maksimal dua ubin ke pasir aman.
	for offset: Vector2 in SAND_OFFSETS:
		var point: Vector2 = anchor + offset
		if _is_sand(point) and can_spawn_at(point):
			return point
	return anchor


func _cooldown_id(key: Vector2i) -> String:
	return "open_slime:%d:%d" % [key.x, key.y]


func _cooldown(key: Vector2i) -> float:
	return GameStateStore.ref.get_world_cooldown_remaining(_cooldown_id(key)) if GameStateStore.ref != null else 0.0


func _record_defeat(key: Vector2i) -> void:
	if _defeated.has(key):
		return
	_defeated[key] = true
	if GameStateStore.ref != null:
		GameStateStore.ref.set_world_cooldown(_cooldown_id(key), RESPAWN_SECONDS)


## Sekawanan dihitung per ekor supaya kepadatan medan tetap MAX_ACTIVE.
func _head_count(enemy: EnemyBase) -> int:
	return maxi(1, enemy.get_pack_members().size())


func _dismiss(enemy: EnemyBase) -> void:
	if not is_instance_valid(enemy):
		return
	var group: Array[EnemyBase] = enemy.get_pack_members()
	enemy.queue_free()
	for member: EnemyBase in group:
		if is_instance_valid(member) and member != enemy:
			member.queue_free()


## Slot diwariskan ke anggota yang masih hidup; kalah hanya bila sekawanan habis.
func _hand_over(key: Vector2i, fallen: EnemyBase) -> void:
	var pack_list: Array = _packs.get(key, []) as Array
	for item: Variant in pack_list:
		if not is_instance_valid(item):
			continue
		var member: EnemyBase = item as EnemyBase
		if member != fallen and member.hp > 0 and not member.is_queued_for_deletion():
			_active[key] = member
			var cb: Callable = _on_enemy_exiting.bind(key, member)
			if not member.tree_exiting.is_connected(cb):
				member.tree_exiting.connect(cb)
			return
	_record_defeat(key)


func _spawn(key: Vector2i, point: Vector2, room: int = MAX_ACTIVE) -> EnemyBase:
	var enemy: EnemyBase = ENEMY.instantiate() as EnemyBase
	enemy.data = _enemy_data(key, point)
	enemy.name = "%s_%d_%d" % [enemy.data.id, key.x, key.y]
	enemy.position = to_local(point)
	enemy.pack_limit = 1 if enemy.data == BANDIT_BRUTE else maxi(1, room)
	_defeated.erase(key)
	_active[key] = enemy
	enemy.tree_exiting.connect(_on_enemy_exiting.bind(key, enemy))
	add_child(enemy)
	return enemy


func _is_bandit_brute_slot(key: Vector2i, point: Vector2, biome: StringName) -> bool:
	if _village_site != Vector2.ZERO and point.distance_to(_village_site) < 1200.0:
		return false
	var near_deepwood: bool = _deepwood_site != Vector2.ZERO and point.distance_to(_deepwood_site) < 2200.0
	var near_road_hub: bool = _road_site != Vector2.ZERO and point.distance_to(_road_site) < 1800.0
	var roll: int = posmod(key.x * 37 + key.y * 41, 12)
	if near_deepwood or near_road_hub:
		return roll == 0 or roll == 6
	if biome in [&"woodland", &"autumn_woods"]:
		return roll == 0
	if biome in [&"grassland", &"golden_steppe", &"river_valley"] and not ContinentGeography.roads().is_empty():
		var nearest_road: Vector2 = ContinentGeography.nearest_road_point(point)
		var road_dist: float = point.distance_to(nearest_road)
		if road_dist > 0.01 and road_dist < 260.0:
			return roll == 0
	return false


func _enemy_data(key: Vector2i, point: Vector2) -> EnemyData:
	if _is_sand(point):
		return SAND_BLOB
	if _near_freshwater(point):
		return WATER_DROP
	var biome: StringName = ContinentGeography.biome_at(point)
	if _is_bandit_brute_slot(key, point, biome):
		return BANDIT_BRUTE
	if biome == &"river_valley" and posmod(key.x * 17 + key.y * 29, 3) == 0:
		return WATER_DROP
	if biome in [&"woodland", &"autumn_woods"] and (point.distance_to(_forest_site) < 1800.0 or posmod(key.x * 29 + key.y * 31, 3) == 0):
		return TWIG_DOLL
	if biome == &"pine_highlands":
		return LIVING_PEBBLE if posmod(key.x * 13 + key.y * 19, 3) != 0 else CLOUD_PUDDING
	if biome == &"golden_steppe":
		var roll: int = posmod(key.x * 19 + key.y * 23, 5)
		if roll <= 1:
			return CLOUD_PUDDING
		if roll == 2:
			return LIVING_PEBBLE
		return SLIME
	if point.distance_to(_wind_site) < 1800.0 or (biome in [&"grassland", &"flower_meadow"] and posmod(key.x * 19 + key.y * 23, 11) == 0):
		return CLOUD_PUDDING
	if point.distance_to(_rock_site) < 1800.0 or (biome == &"grassland" and posmod(key.x * 13 + key.y * 17, 9) == 0):
		return LIVING_PEBBLE
	if biome in [&"woodland", &"autumn_woods", &"river_valley"] or posmod(key.x * 7 + key.y * 11, 3) != 0:
		return MOSS_BALL
	return SLIME


func _near_freshwater(point: Vector2) -> bool:
	# Air aktual yang sudah tampil di dalam siluet daratan: sungai/danau, bukan laut.
	for distance: float in FRESHWATER_DISTANCES:
		for axis: Vector2 in FRESHWATER_AXES:
			var probe: Vector2 = point + axis * distance
			if not ContinentGeography.is_land(probe) or not ContinentGeography.water_at(probe):
				continue
			var atlas: Vector2i = _ground_atlas(probe)
			if atlas.x >= 12 and atlas.y >= 0 and atlas.y <= 1:
				return true
	return false


func _on_enemy_exiting(key: Vector2i, enemy: EnemyBase) -> void:
	if _active.get(key) != enemy:
		return
	if enemy.hp <= 0:
		_hand_over(key, enemy)
		if _active.get(key) != enemy:
			return
	_active.erase(key)
	_packs.erase(key)
	_defeated.erase(key)


func _ground_atlas(point: Vector2) -> Vector2i:
	if not is_instance_valid(_world) or not is_instance_valid(_terrain):
		return Vector2i(-1, -1)
	var rid: StringName = WorldLayout.region_at(point)
	var ground: TileMapLayer = null
	var cell: Vector2i
	if rid != &"":
		if rid != &"desa_pesisir":
			return Vector2i(-1, -1)
		var loaded_v: Variant = _world.get("_loaded_chunks")
		if not (loaded_v is Dictionary):
			return Vector2i(-1, -1)
		var loaded: Dictionary = loaded_v as Dictionary
		var region: Node2D = loaded.get(rid) as Node2D
		if not is_instance_valid(region) or not region.visible:
			return Vector2i(-1, -1)
		ground = region.get_node_or_null("GroundTerrain") as TileMapLayer
		cell = Vector2i((region.to_local(point) / 16.0).floor())
		var deck: TileMapLayer = region.get_node_or_null("PierDeck") as TileMapLayer
		if deck != null and deck.get_cell_source_id(cell) != -1:
			return Vector2i(-1, -1)
	else:
		var key: Vector2i = Vector2i((point / float(ContinentTerrain.CHUNK)).floor())
		if not _terrain.has_loaded_chunk(key):
			return Vector2i(-1, -1)
		var chunk: Node2D = _terrain.get_loaded_chunk(key)
		if not is_instance_valid(chunk) or not chunk.visible:
			return Vector2i(-1, -1)
		ground = chunk.get_node_or_null("GroundTerrain") as TileMapLayer
		cell = Vector2i((point / 16.0).floor()) - key * 32
	if ground == null or ground.get_cell_source_id(cell) != 0:
		return Vector2i(-1, -1)
	if _terrain.get_local_decks().has(Vector2i((point / 16.0).floor())):
		return Vector2i(-1, -1)
	return ground.get_cell_atlas_coords(cell)


func _is_sand(point: Vector2) -> bool:
	var atlas: Vector2i = _ground_atlas(point)
	return atlas.y == 0 and atlas.x >= 8 and atlas.x < 12


func _ground_ready(point: Vector2) -> bool:
	var atlas: Vector2i = _ground_atlas(point)
	if WorldLayout.region_at(point) == &"desa_pesisir":
		return atlas.y == 0 and atlas.x >= 8 and atlas.x < 12
	return atlas.y == 0 and ((atlas.x >= 0 and atlas.x < 4) or (atlas.x >= 8 and atlas.x < 12))


func can_spawn_at(point: Vector2) -> bool:
	if not _is_trade_safe(point):
		return false
	if not is_instance_valid(_world) or not is_instance_valid(_terrain):
		return false
	var sandy: bool = _is_sand(point)
	for rid_v: Variant in WorldLayout.REGIONS.keys():
		var rid: StringName = rid_v as StringName
		if rid == &"desa_pesisir" and sandy:
			continue
		var rect: Rect2 = Rect2(WorldLayout.get_rect(rid))
		if rect.grow(320.0 if rid in SETTLEMENTS else 48.0).has_point(point):
			return false
	for site: Vector2 in _sites:
		if point.distance_squared_to(site) < 280.0 * 280.0:
			return false
	if sandy and not _coast_safe(point):
		return false
	for offset: Vector2 in FOOTPRINT:
		if not _ground_ready(point + offset) or _terrain.road_at(point + offset):
			return false
	if not sandy and ContinentGeography.biome_at(point) not in OPEN_SPAWN_BIOMES:
		return false
	if _in_spawn_cycle:
		for epos: Vector2 in _cached_enemy_positions:
			if epos.distance_squared_to(point) < ENEMY_SPACING_RADIUS_SQ:
				return false
	else:
		var tree: SceneTree = get_tree()
		if tree != null:
			for enemy: Node in tree.get_nodes_in_group(&"enemies"):
				if enemy is Node2D and (enemy as Node2D).global_position.distance_squared_to(point) < ENEMY_SPACING_RADIUS_SQ:
					return false
	var world_2d: World2D = get_world_2d()
	if world_2d == null or world_2d.direct_space_state == null:
		return false
	if _shape_query.shape == null:
		_circle_shape.radius = SLIME.collision_radius + 6.0
		_shape_query.shape = _circle_shape
	_shape_query.transform = Transform2D(0.0, point)
	_shape_query.collision_mask = 141
	_shape_query.collide_with_areas = false
	return world_2d.direct_space_state.intersect_shape(_shape_query, 1).is_empty()


static func _is_coast_building_node(child: Node) -> bool:
	if not (child is Node2D):
		return false
	if child.scene_file_path.begins_with("res://maps/buildings/"):
		return true
	return child is LayeredBuilding or child is BuildingProp


func _ensure_coast_building_cache(region: Node2D) -> void:
	var ysorted: Node = region.get_node_or_null(^"YSorted")
	var sig: int = region.get_child_count() * 10007 + (ysorted.get_child_count() if ysorted != null else 0)
	var rid_inst: int = region.get_instance_id()
	if rid_inst == _coast_bldg_region_id and sig == _coast_bldg_sig:
		return
	_coast_bldg_region_id = rid_inst
	_coast_bldg_sig = sig
	_coast_bldg_positions.clear()
	for child: Node in region.get_children():
		if _is_coast_building_node(child):
			_coast_bldg_positions.append((child as Node2D).global_position)
	if ysorted != null:
		for ychild: Node in ysorted.get_children():
			if _is_coast_building_node(ychild):
				_coast_bldg_positions.append((ychild as Node2D).global_position)


func _coast_safe(point: Vector2) -> bool:
	if is_instance_valid(_world):
		var loaded_v: Variant = _world.get("_loaded_chunks")
		if loaded_v is Dictionary:
			var loaded: Dictionary = loaded_v as Dictionary
			var region: Node2D = loaded.get(&"desa_pesisir") as Node2D
			if is_instance_valid(region):
				_ensure_coast_building_cache(region)
				for bpos: Vector2 in _coast_bldg_positions:
					if bpos.distance_squared_to(point) < COAST_BUILDING_SAFE_RADIUS_SQ:
						return false
	if _in_spawn_cycle:
		for npos: Vector2 in _cached_npc_positions:
			if npos.distance_squared_to(point) < COAST_NPC_SAFE_RADIUS_SQ:
				return false
	else:
		var tree: SceneTree = get_tree()
		if tree != null:
			for npc: Node in tree.get_nodes_in_group(&"npcs"):
				if npc is Node2D and (npc as Node2D).global_position.distance_squared_to(point) < COAST_NPC_SAFE_RADIUS_SQ:
					return false
	return true


func _on_screen(point: Vector2, player_point: Vector2) -> bool:
	var center: Vector2 = player_point
	var base: Vector2 = Vector2(480, 270)
	var vp: Viewport = get_viewport()
	if vp != null:
		var vp_size: Vector2 = get_viewport_rect().size
		var aspect: float = vp_size.aspect() if vp_size.y > 0.0 else 0.0
		if aspect > base.aspect():
			base.x = base.y * aspect
		elif aspect > 0.0:
			base.y = base.x / aspect
	var zoom: Vector2 = Vector2(0.75, 0.75)
	var camera: Camera2D = vp.get_camera_2d() if vp != null else null
	if camera != null and camera.zoom.x > 0.0 and camera.zoom.y > 0.0:
		center = camera.get_screen_center_position()
		zoom = camera.zoom
	var half: Vector2 = base / zoom * 0.5 + Vector2(48, 48)
	return Rect2(center - half, half * 2.0).has_point(point)


func shutdown() -> void:
	_closing = true
	_in_spawn_cycle = false
	_cached_enemy_positions.clear()
	_cached_npc_positions.clear()
	_coast_bldg_positions.clear()
	_coast_bldg_region_id = 0
	_coast_bldg_sig = -1
	var active_keys: Array[Vector2i] = []
	active_keys.assign(_active.keys())
	for key: Vector2i in active_keys:
		var enemy: EnemyBase = _active[key] as EnemyBase
		if is_instance_valid(enemy):
			if enemy.hp <= 0:
				_hand_over(key, enemy)
				enemy = _active.get(key) as EnemyBase
			if is_instance_valid(enemy):
				var cb: Callable = _on_enemy_exiting.bind(key, enemy)
				if enemy.tree_exiting.is_connected(cb):
					enemy.tree_exiting.disconnect(cb)
				_dismiss(enemy)
	_active.clear()
	_packs.clear()
	_defeated.clear()


func _exit_tree() -> void:
	shutdown()

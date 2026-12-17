extends SceneTree
## Memastikan semua jalan benua bisa dilalui: dari titik datang tiap wilayah sampai keluar
## batasnya, lalu sepanjang ruas di antara wilayah. Memakai collider asli dunia streaming.

const CELL: int = 16
const MARGIN: float = 160.0
const BODY_MASK: int = 137
const STATION_STEP: float = 16.0
const BATCH: float = 512.0
## Jalur samping berakhir di bangunan/batu lokasinya; sekelilingnya lapangan terbuka.
const SITE_RADIUS: float = 330.0

var _passed: int = 0
var _failed: int = 0
var _world: BenuaWorld = null
var _query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()


func _initialize() -> void:
	create_timer(540.0, true, false, true).timeout.connect(
		func() -> void:
			print_rich("[color=red]FAIL: watchdog test_continent_travel[/color]")
			quit(1)
	)
	_run.call_deferred()


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _run() -> void:
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 6.0
	_query.shape = shape
	_query.collision_mask = BODY_MASK
	_world = BenuaWorld.new()
	root.add_child(_world)
	_world.set_physics_process(false)
	var only: String = OS.get_environment("ONLY_REGION")
	for key: Variant in WorldLayout.REGIONS:
		if only.is_empty() or only == str(key):
			await _test_region_exits(key as StringName)
	if only.is_empty():
		await _test_open_roads()
		await _test_building_chunk_has_no_collision()
		await _test_wild_flora()
		_test_scene_water_wins()
		await _test_fishing_bay()
		_test_snow_gateway()
		await _test_player_walks_out_of_farm()
	_world.cleanup()
	_world.queue_free()
	await process_frame
	print_rich("TEST_CONTINENT_TRAVEL: %d lolos, %d gagal" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _build_terrain(area: Rect2) -> void:
	var terrain: ContinentTerrain = _world.get_continent_terrain()
	var low: Vector2i = Vector2i((area.position / float(ContinentTerrain.CHUNK)).floor())
	var high: Vector2i = Vector2i((area.end / float(ContinentTerrain.CHUNK)).floor())
	for y: int in range(low.y, high.y + 1):
		for x: int in range(low.x, high.x + 1):
			if not terrain._chunks.has(Vector2i(x, y)):
				terrain._pending.append(Vector2i(x, y))
	while terrain._job != null or not terrain._pending.is_empty():
		terrain._work(32)


func _clear_terrain() -> void:
	var terrain: ContinentTerrain = _world.get_continent_terrain()
	for key: Variant in terrain._chunks.keys():
		(terrain._chunks[key] as Node).queue_free()
	terrain._chunks.clear()


func _free_at(point: Vector2) -> bool:
	_query.transform = Transform2D(0.0, point)
	return root.world_2d.direct_space_state.intersect_shape(_query, 1).is_empty()


func _blocker_at(point: Vector2) -> String:
	_query.transform = Transform2D(0.0, point)
	var names: PackedStringArray = PackedStringArray()
	for hit: Dictionary in root.world_2d.direct_space_state.intersect_shape(_query, 4):
		names.append(str(_world.get_path_to(hit["collider"] as Node)))
	return ", ".join(names)


func _exit_points(rect: Rect2) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for road: Dictionary in ContinentGeography.roads():
		var points: PackedVector2Array = road.points
		for i: int in range(points.size() - 1):
			if rect.has_point(points[i]) != rect.has_point(points[i + 1]):
				var outside: Vector2 = points[i + 1] if rect.has_point(points[i]) else points[i]
				result.append({"id": str(road.id), "point": outside})
	return result


func _test_region_exits(rid: StringName) -> void:
	var rect: Rect2 = Rect2(WorldLayout.get_rect(rid))
	_world._load_region(rid)
	_build_terrain(rect.grow(MARGIN + 200.0))
	for other: Variant in WorldLayout.REGIONS:
		if other != rid and Rect2(WorldLayout.get_rect(other as StringName)).intersects(rect.grow(MARGIN)):
			_world._load_region(other as StringName)
	await physics_frame
	await physics_frame
	var area: Rect2 = rect.grow(MARGIN + 100.0)
	var start: Vector2 = rect.position + _world._find_local_spawn(_world._loaded_chunks[rid], rid, &"default")
	_check(_free_at(start), "%s: titik datang bebas (%s)" % [rid, _blocker_at(start)])
	var reached: Dictionary = _flood(start, area)
	for exit: Dictionary in _exit_points(rect.grow(MARGIN)):
		var goal: Vector2i = Vector2i(((exit.point as Vector2) / CELL).floor())
		var ok: bool = false
		for dy: int in range(-2, 3):
			for dx: int in range(-2, 3):
				ok = ok or reached.has(goal + Vector2i(dx, dy))
		_check(ok, "%s: jalan '%s' tersambung ke %s" % [rid, exit.id, exit.point])
	for loaded: StringName in _world.get_loaded_region_ids():
		_world._unload_region(loaded)
	_clear_terrain()
	await process_frame
	await physics_frame


func _flood(start: Vector2, area: Rect2) -> Dictionary:
	var seen: Dictionary = {}
	var first: Vector2i = Vector2i((start / CELL).floor())
	var queue: Array[Vector2i] = []
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if _free_at(Vector2(first + Vector2i(dx, dy)) * CELL + Vector2(8, 8)):
				queue.append(first + Vector2i(dx, dy))
				seen[first + Vector2i(dx, dy)] = true
	var head: int = 0
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + step
			var point: Vector2 = Vector2(next) * CELL + Vector2(8, 8)
			if seen.has(next) or not area.has_point(point) or not _free_at(point):
				continue
			seen[next] = true
			queue.append(next)
	return seen


func _test_open_roads() -> void:
	for road: Dictionary in ContinentGeography.roads():
		var points: PackedVector2Array = road.points
		var stations: Array[Array] = []
		for i: int in range(points.size() - 1):
			var normal: Vector2 = (points[i + 1] - points[i]).normalized().orthogonal()
			var count: int = maxi(1, ceili(points[i].distance_to(points[i + 1]) / STATION_STEP))
			for n: int in count:
				var point: Vector2 = points[i].lerp(points[i + 1], float(n) / float(count))
				if WorldLayout.region_at(point) == &"" and not _is_own_site(point, points):
					stations.append([point, normal])
		var blocked: Array[Vector2] = []
		var index: int = 0
		while index < stations.size():
			var origin: Vector2 = stations[index][0]
			var area: Rect2 = Rect2(origin, Vector2.ZERO)
			var last: int = index
			while last < stations.size() and origin.distance_to(stations[last][0]) < BATCH:
				area = area.expand(stations[last][0] as Vector2)
				last += 1
			_build_terrain(area.grow(32.0))
			_world._continent_sites.call(&"update_at", area.get_center())
			await physics_frame
			await physics_frame
			for s: int in range(index, last):
				var at: Vector2 = stations[s][0]
				var side: Vector2 = stations[s][1]
				if not (_free_at(at) or _free_at(at + side * 8.0) or _free_at(at - side * 8.0)):
					blocked.append(at)
			index = last
			_clear_terrain()
		var detail: String = "" if blocked.is_empty() else "%d titik, pertama %s" % [blocked.size(), blocked[0]]
		_check(blocked.is_empty(), "ruas '%s' bebas hambatan (%s)" % [road.id, detail])


func _is_own_site(point: Vector2, road: PackedVector2Array) -> bool:
	for group: String in ["landmarks", "activities"]:
		for site: Dictionary in ContinentGeography.data()[group]:
			var at: Vector2 = Vector2(float(site.position[0]), float(site.position[1]))
			var is_end: bool = minf(at.distance_to(road[0]), at.distance_to(road[road.size() - 1])) < 64.0
			if is_end and point.distance_to(at) < SITE_RADIUS:
				return true
	return false


func _test_building_chunk_has_no_collision() -> void:
	var terrain: ContinentTerrain = _world.get_continent_terrain()
	terrain._begin_chunk(Vector2i(2, 2))
	terrain._paint_rows(4)
	_check(not terrain._job_ground.collision_enabled, "collider petak mati selama dibangun")
	while terrain._job != null:
		terrain._paint_rows(32)
	var chunk: Node2D = terrain._chunks[Vector2i(2, 2)]
	_check(chunk.visible and (chunk.get_node("GroundTerrain") as TileMapLayer).collision_enabled, "collider petak hidup saat tampil")
	_clear_terrain()
	await process_frame


func _flora_print(chunk: Node2D) -> Array[String]:
	var found: Array[String] = []
	for child: Node in chunk.get_node("Flora").get_children():
		if child is Sprite2D:
			found.append("%s %s" % [(child as Sprite2D).texture.resource_path, (child as Sprite2D).position])
	return found


## Lahan antarwilayah rimbun, tetapi jalan, air, dan peta wilayah tetap bersih dan hutan bisa ditembus.
func _test_wild_flora() -> void:
	var terrain: ContinentTerrain = _world.get_continent_terrain()
	var farm: Rect2 = Rect2(WorldLayout.get_rect(&"desa_pertanian"))
	for job: Array in [["padang", Vector2(farm.end.x, farm.position.y) + Vector2(900, 900), 15], ["hutan", Vector2(10800, 28700), 150], ["rawa", Vector2(29500, 28550), 60]]:
		var area: Rect2 = Rect2((job[1] as Vector2) - Vector2(700, 500), Vector2(1400, 1000))
		_build_terrain(area.grow(40.0))
		await physics_frame
		await physics_frame
		var trees: int = 0
		var misplaced: int = 0
		for key: Variant in terrain._chunks:
			var chunk: Node2D = terrain._chunks[key]
			_check((chunk.get_node("Flora/Batang") as StaticBody2D).collision_layer == 1, "%s: batang padat setelah tampil" % job[0])
			for child: Node in chunk.get_node("Flora").get_children():
				var sprite: Sprite2D = child as Sprite2D
				if sprite == null:
					continue
				# Jalan dan air digambar per petak, jadi periksa titik tengah petaknya.
				var at: Vector2 = ((chunk.position + sprite.position) / CELL).floor() * CELL + Vector2(8, 8)
				if sprite.hframes == ContinentFlora.TREE_FRAMES:
					trees += 1
					for up: int in range(0, 112, 16):
						misplaced += int(terrain.road_at(at - Vector2(0, up)))
				misplaced += int(terrain.water_at(at) or terrain.road_at(at) or WorldLayout.region_at(at) != &"")
		_check(trees >= int(job[2]), "%s: pohon cukup banyak (%d)" % [job[0], trees])
		_check(misplaced == 0, "%s: tanaman tidak menutup jalan, air, atau wilayah (%d)" % [job[0], misplaced])
		var free_cells: int = 0
		for y: int in range(int(area.position.y / CELL) + 1, int(area.end.y / CELL) - 1):
			for x: int in range(int(area.position.x / CELL) + 1, int(area.end.x / CELL) - 1):
				free_cells += int(_free_at(Vector2(x, y) * CELL + Vector2(8, 8)))
		var reached: int = _flood(ContinentGeography.nearest_road_point(job[1] as Vector2), area).size()
		_check(reached > free_cells * 0.97, "%s: hutan bisa ditembus dari jalan (%d/%d)" % [job[0], reached, free_cells])
		var sample: Vector2i = Vector2i(((job[1] as Vector2) / float(ContinentTerrain.CHUNK)).floor())
		var before: Array[String] = _flora_print(terrain._chunks[sample] as Node2D)
		_clear_terrain()
		_build_terrain(Rect2(job[1] as Vector2, Vector2.ONE))
		_check(_flora_print(terrain._chunks[sample] as Node2D) == before, "%s: tumbuh sama saat dikunjungi lagi" % job[0])
		_clear_terrain()
		await process_frame
	terrain.update_at(Vector2(10800, 28700), true)
	var shown: int = 0
	for key: Variant in terrain._chunks:
		shown += int(((terrain._chunks[key] as Node).get_node("Flora") as CanvasItem).visible)
	_check(shown == 9, "hanya sembilan petak tanaman terdekat yang diurutkan (%d)" % shown)
	_clear_terrain()
	terrain._center = Vector2i(2147483647, 2147483647)
	await process_frame


func _test_scene_water_wins() -> void:
	var terrain: ContinentTerrain = _world.get_continent_terrain()
	var flooded: int = 0
	for rid: Variant in WorldLayout.REGIONS:
		var rect: Rect2i = WorldLayout.get_rect(rid as StringName)
		for y: int in range(rect.position.y + 8, rect.end.y, 64):
			for x: int in range(rect.position.x + 8, rect.end.x, 64):
				flooded += 1 if terrain.water_at(Vector2(x, y)) else 0
	_check(flooded == 0, "air benua tidak menimpa peta wilayah (%d titik)" % flooded)


func _test_fishing_bay() -> void:
	var rid: StringName = &"desa_pesisir"
	var rect: Rect2i = WorldLayout.get_rect(rid)
	_world._load_region(rid)
	_build_terrain(Rect2(rect).grow(250.0))
	await physics_frame
	await physics_frame
	var origin: Vector2 = Vector2(rect.position)
	var player: Player = _world.start_at(rid) as Player
	# Yang diperiksa dek dan barangnya; Nelayan Tua (lapisan warga, 8) memang berdiri di ujung dermaga.
	var full_mask: int = _query.collision_mask
	_query.collision_mask = full_mask & ~8
	for pier: Rect2i in BridgesData.LIST[rid]:
		var middle: Vector2 = origin + Vector2(pier.get_center())
		var along: Vector2 = Vector2.RIGHT if pier.size.x > pier.size.y else Vector2.DOWN
		var blocked: int = 0
		for n: int in range(-maxi(pier.size.x, pier.size.y) / 2 + 12, maxi(pier.size.x, pier.size.y) / 2 - 12, 8):
			blocked += 0 if _free_at(middle + along * n) else 1
		_check(blocked == 0, "dermaga %s bisa dilalui ujung ke ujung" % pier)
		_check(not PlayerWaterNav.is_point_in_water(player, middle), "pemain tidak berenang di dermaga %s" % pier)
	_query.collision_mask = full_mask
	_check(PlayerWaterNav.is_point_in_water(player, origin + Vector2(1230, 1400)), "tengah teluk adalah air")
	await _test_dock_fishing(player, origin)
	var terrain: ContinentTerrain = _world.get_continent_terrain()
	for y: int in [1720, 1900, 2030]:
		_check(terrain.water_at(origin + Vector2(-24, y)) and terrain.water_at(origin + Vector2(rect.size.x + 24, y)), "laut menerus ke luar scene di y=%d" % y)
	_check(terrain.water_at(origin + Vector2(900, rect.size.y + 24)), "laut menerus ke selatan")
	_check(not terrain.water_at(origin + Vector2(-24, 1500)), "daratan barat desa tetap darat")
	player.queue_free()
	_world._player = null
	_world._unload_region(rid)
	_clear_terrain()
	await process_frame
	await physics_frame


## Dari tepi dek pemain harus bisa menjangkau titik pancing, melempar, dan mendapat ikan laut.
func _test_dock_fishing(player: Player, origin: Vector2) -> void:
	var spots: Array[Node] = _world._loaded_chunks[&"desa_pesisir"].find_children("Pancing*", "Area2D", true, false)
	_check(spots.size() == 3, "tiga titik pancing di dermaga (%d)" % spots.size())
	var gs: GameStateStore = GameStateStore.ref
	for node: Node in spots:
		var spot: FishingSpot = node as FishingSpot
		var local: Vector2 = spot.global_position - origin
		_check(PlayerWaterNav.is_point_in_water(player, spot.global_position), "%s berada di air" % spot.name)
		var stand: Vector2 = Vector2.INF
		for pier: Rect2i in BridgesData.LIST[&"desa_pesisir"]:
			var edge: Vector2 = local.clamp(Vector2(pier.position) + Vector2(8, 10), Vector2(pier.end) - Vector2(8, 10))
			if edge.distance_to(local) < stand.distance_to(local):
				stand = edge
		player.global_position = origin + stand
		player.velocity = Vector2.ZERO
		player.call(&"update_facing", local - stand)
		for i: int in 4:
			await physics_frame
		_check(player._nearest_interactable() == spot, "%s terjangkau dari dek" % spot.name)
		spot.interact(player)
		_check(spot.is_fishing_active(), "%s: kail terlempar" % spot.name)
		for i: int in 10:
			await process_frame
		_check(spot.is_fishing_active(), "%s: pancingan tidak batal sendiri di tepi dek" % spot.name)
		_check(spot.resolve_reel_at(spot._sweet_center + spot._sweet_half * 0.8) == 1, "%s: ikan didapat" % spot.name)
	_check(gs != null and gs.caught_fish_species.has("snapper_coast"), "ikan teluk tercatat sebagai Kakap Teluk")


func _test_snow_gateway() -> void:
	_check(WorldLayout.gateway_region(&"snow") == &"meadow", "Puncak Beku dicapai lewat Padang Angin")
	_check(WorldLayout.get_rect(&"snow").size == Vector2i(1280, 1200) and not WorldLayout.is_benua_id(&"snow"), "ukuran Puncak Beku tetap dikenal UI")
	_check(WorldLayout.gateway_region(&"lake") == &"lake", "wilayah benua menjadi gerbangnya sendiri")
	var meadow: Node = (load("res://maps/meadow.tscn") as PackedScene).instantiate()
	_world._strip_seamless_portals(meadow as Node2D, &"meadow")
	var portal: Portal = meadow.get_node_or_null("ToSnow") as Portal
	_check(portal != null and not portal.is_queued_for_deletion(), "portal Puncak Beku tetap ada")
	meadow.free()


func _test_player_walks_out_of_farm() -> void:
	var player: Player = _world.start_at(&"desa_pertanian") as Player
	var rect: Rect2 = Rect2(WorldLayout.get_rect(&"desa_pertanian"))
	player.position = rect.position + Vector2(1700, 777)
	_world.set_physics_process(true)
	_world.get_continent_terrain().update_at(player.position, true)
	Input.action_press(&"move_right")
	for i: int in 180:
		await physics_frame
	Input.action_release(&"move_right")
	_check(player.position.x > rect.end.x + 60.0, "pemain berjalan keluar Desa Pertanian (x=%.0f, batas=%.0f)" % [player.position.x, rect.end.x])
	_check(not player.is_swimming() if player.has_method("is_swimming") else true, "pemain tidak berenang di jalan")

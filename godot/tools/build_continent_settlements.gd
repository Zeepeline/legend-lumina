extends SceneTree
## Generator lokal: tidak membangun ulang benua atau peta lama.
const H: Script = preload("res://tools/map_builder_helper.gd")
const TILESET: TileSet = preload("res://maps/tilesets/lumina_overworld.tres")
const CITY_TILESET: TileSet = preload("res://maps/tilesets/sprout_overworld.tres")
const SITES: Script = preload("res://systems/world/continent_sites.gd")

func _init() -> void:
	if "--inspect" in OS.get_cmdline_user_args():
		call_deferred(&"_inspect")
		return
	# Desa Pesisir dibangun terpisah oleh tools/build_fishing_village.gd.
	for id: String in ["desa_rempah", "desa_ternak", "ibu_kota"]:
		_build(id)
	quit()

func _inspect() -> void:
	for id: String in ["desa_rempah", "desa_ternak", "desa_pesisir", "ibu_kota"]:
		var path: String = "res://maps/%s.tscn" % id
		var packed: PackedScene = ResourceLoader.load(path) as PackedScene
		assert(packed != null)
		var scene: Node2D = packed.instantiate() as Node2D
		root.add_child(scene)
		assert(scene.get_node_or_null("SpawnPoints/Default") is Marker2D)
		assert((scene.get_node("GroundTerrain") as TileMapLayer).get_used_cells().size() > 100)
		root.remove_child(scene)
		scene.free()
	var sites: Node2D = SITES.new()
	root.add_child(sites)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SITES.DESIGN_PATH))
	var count: int = 0
	for group: String in ["landmarks", "activities"]:
		for record: Dictionary in data[group]:
			var p: Array = record["position"]
			sites.update_at(Vector2(float(p[0]), float(p[1])))
			assert(sites.get_child_count() >= 1)
			count += 1
	sites.update_at(Vector2(-100000, -100000))
	assert(sites.get_child_count() == 0)
	root.remove_child(sites)
	sites.free()
	print_rich("[color=green]4 scene dimuat; %d lokasi dibuat/dilepas tanpa galat.[/color]" % count)
	quit()

func _building(root: Node2D, kind: String, at: Vector2, label: String) -> void:
	SITES.building(root, kind, at, label).owner = root

func _prop(root: Node2D, file: String, at: Vector2, solid: Vector2 = Vector2.ZERO) -> void:
	H.add_prop(root, root, "Properti%d" % root.get_child_count(), "res://assets/art/" + file, at, solid)

func _path(layer: TileMapLayer, points: PackedVector2Array, width: float, source: int = 0) -> void:
	for i: int in range(points.size() - 1):
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var steps: int = maxi(1, int(a.distance_to(b) / 8.0))
		for n: int in steps + 1:
			var p: Vector2 = a.lerp(b, float(n) / steps)
			for y: int in range(int((p.y - width) / 16), int((p.y + width) / 16) + 1):
				for x: int in range(int((p.x - width) / 16), int((p.x + width) / 16) + 1):
					if Vector2(x * 16 + 8, y * 16 + 8).distance_to(p) < width:
						layer.set_cell(Vector2i(x, y), source, Vector2i(posmod(x * 7 + y * 3, 4) + (4 if source == 0 else 0), 0 if source == 0 else posmod(x + y * 5, 4)))

func _build(id: String) -> void:
	var capital: bool = id == "ibu_kota"
	var size: Vector2 = Vector2(4096, 3584) if capital else (Vector2(2048, 1792) if id == "desa_ternak" else Vector2(1792, 1536))
	var spawn: Vector2 = Vector2(2048, 2800) if capital else (Vector2(1024, 1150) if id == "desa_ternak" else Vector2(896, 1000))
	var root: Node2D = Node2D.new()
	root.name = id.to_pascal_case()
	root.y_sort_enabled = true
	root.set_meta("is_indoor", false)
	root.set_meta("settlement_size", size)
	var ground: TileMapLayer = TileMapLayer.new()
	ground.name = "GroundTerrain"
	ground.tile_set = TILESET
	ground.z_index = -8
	root.add_child(ground)
	ground.owner = root
	# Pulau rumput bertepi organik menyambung terrain induk; tidak ada dinding batas.
	for y: int in int(size.y / 16):
		for x: int in int(size.x / 16):
			var q: Vector2 = (Vector2(x * 16, y * 16) - size * 0.5) / (size * 0.48)
			if q.length() < 1.0 + sin(y * 0.23) * 0.025 + cos(x * 0.19) * 0.02:
				ground.set_cell(Vector2i(x, y), 0, Vector2i(posmod(x * 7 + y * 3, 4), 0))
	var path: TileMapLayer = TileMapLayer.new()
	path.name = "GroundPaths"
	path.tile_set = CITY_TILESET if capital else TILESET
	path.z_index = -7
	root.add_child(path)
	path.owner = root
	var spawns: Node2D = Node2D.new()
	spawns.name = "SpawnPoints"
	root.add_child(spawns)
	spawns.owner = root
	H.add_spawn(spawns, root, "Default", &"default", spawn)
	if capital:
		_capital(root, path, spawn)
	else:
		_village(root, path, id, spawn)
	if not capital:
		_edges(root, path)
	H.save_scene(root, "res://maps/%s.tscn" % id)
	print_rich("[color=green]Permukiman disimpan: %s[/color]" % id)

func _village(root: Node2D, path: TileMapLayer, id: String, spawn: Vector2) -> void:
	var center: Vector2 = spawn + Vector2(-20, -170)
	_path(path, PackedVector2Array([Vector2(100, 830), center + Vector2(-340, 20), center, center + Vector2(300, -40), Vector2(1690, 700)]), 38)
	_path(path, PackedVector2Array([Vector2(880, 1500), spawn, center + Vector2(60, -140), Vector2(950, 220)]), 34)
	_path(path, PackedVector2Array([center + Vector2(-55, 20), center + Vector2(70, 8)]), 90)
	_building(root, "village_well", center + Vector2(0, -30), "Sumur")
	var homes: Array[Vector2] = [Vector2(430, 540), Vector2(800, 450), Vector2(1220, 510), Vector2(480, 980), Vector2(1240, 1040), Vector2(780, 1290)]
	for i: int in homes.size():
		var at: Vector2 = homes[i]
		_building(root, "house_cottage" if i % 2 == 0 else "house_arka", at, "Rumah%d" % i)
		var approach: Vector2 = (center + at) * 0.5 + Vector2(30, 45)
		if at.y > center.y:
			approach = at + Vector2(-185 if at.x > center.x else 185, 60)
		_path(path, PackedVector2Array([center, approach, at + Vector2(30, 12)]), 22)
		_prop(root, "props/city/city_herb_box.png", at + Vector2(-130, -25), Vector2(24, 10))
		_prop(root, "props/city/city_hay_bale.png", at + Vector2(140, -30), Vector2(20, 12))
	for at: Vector2 in [Vector2(210, 390), Vector2(590, 250), Vector2(1120, 270), Vector2(1500, 420), Vector2(260, 1160), Vector2(1470, 1280)]:
		H.add_tree(root, root, "Pohon%d" % root.get_child_count(), at, "tall")
	if id == "desa_rempah":
		_building(root, "stall_potion", Vector2(1420, 820), "LapakRempah")
		for y: int in 5:
			for x: int in 7:
				_prop(root, "props/city/city_herb_box.png", Vector2(225 + x * 28, 660 + y * 26))
	elif id == "desa_ternak":
		_building(root, "village_barn", Vector2(1680, 1080), "LumbungPakan")
		_building(root, "village_ranch", Vector2(1660, 1510), "Kandang")
		for i: int in 5:
			H.add_animal(root, root, "Bebek%d" % i, "duck", Vector2(1510 + i * 33, 1250 + (i % 2) * 28))
		for i: int in 4:
			_prop(root, "props/meadow_hay_bale.png", Vector2(1800, 1140 + i * 38), Vector2(24, 16))

func _capital(root: Node2D, path: TileMapLayer, spawn: Vector2) -> void:
	_path(path, PackedVector2Array([Vector2(2000, 3520), spawn, Vector2(2120, 2180), Vector2(2048, 1500), Vector2(2048, 800)]), 72, 3)
	_path(path, PackedVector2Array([Vector2(700, 2180), Vector2(1400, 2290), Vector2(2120, 2180), Vector2(2850, 2260), Vector2(3400, 2110)]), 60, 3)
	_path(path, PackedVector2Array([Vector2(1820, 1710), Vector2(2270, 1710)]), 260, 3)
	_building(root, "acad_main_hall", Vector2(2048, 1000), "Istana")
	_building(root, "noble_manor", Vector2(1550, 1240), "SayapBaratIstana")
	_building(root, "noble_manor", Vector2(2540, 1240), "SayapTimurIstana")
	_prop(root, "buildings/fountain.png", Vector2(2048, 1710), Vector2(65, 38))
	_prop(root, "buildings/sp_b_gatehouse.png", Vector2(2048, 3270), Vector2(0, 0))
	for x: float in [-96.0, 96.0]:
		var body: StaticBody2D = StaticBody2D.new()
		body.name = "PilarGerbang%d" % root.get_child_count()
		body.position = Vector2(2048 + x, 3248)
		body.collision_mask = 0
		root.add_child(body)
		body.owner = root
		var col: CollisionShape2D = CollisionShape2D.new()
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = Vector2(64, 44)
		col.shape = shape
		body.add_child(col)
		col.owner = root
	for y: int in 3:
		for x: int in 4:
			var at: Vector2 = Vector2(870 + x * 770, 1990 + y * 490 + (x % 2) * 50)
			_building(root, "house_cottage" if (x + y) % 2 == 0 else "house_arka", at, "Rumah%d_%d" % [x, y])
			_path(path, PackedVector2Array([at + Vector2(30, 15), Vector2(at.x + 60, 2180 + y * 490), Vector2(2060, 2180 + y * 490)]), 30, 3)
			_prop(root, "props/city/city_herb_box.png", at + Vector2(-140, -12), Vector2(25, 12))
	_building(root, "market_pavilion", Vector2(2880, 1810), "BalaiPasar")
	_building(root, "city_inn", Vector2(1180, 1660), "Penginapan")
	for at: Vector2 in [Vector2(1720, 1710), Vector2(2380, 1710), Vector2(1700, 1480), Vector2(2400, 1480)]:
		_prop(root, "props/benchWood.png", at, Vector2(36, 12))
	for i: int in 12:
		H.add_tree(root, root, "PohonKota%d" % i, Vector2(460 if i < 6 else 3620, 900 + (i % 6) * 440), "tall")

func _edges(root: Node2D, path: TileMapLayer) -> void:
	var edges: TileMapLayer = TileMapLayer.new()
	edges.name = "GroundEdge"
	edges.tile_set = TILESET
	edges.z_index = -6
	root.add_child(edges)
	edges.owner = root
	var neighbors: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT,
		Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)]
	for cell: Vector2i in path.get_used_cells():
		var grass: Array[bool] = []
		for delta: Vector2i in neighbors:
			grass.append(path.get_cell_source_id(cell + delta) == -1)
		var atlas: Vector2i = H.grass_edge_8dir(grass[0], grass[1], grass[2], grass[3],
			grass[4], grass[5], grass[6], grass[7], ((cell.x + cell.y) & 1) == 1)
		if atlas.x >= 0:
			edges.set_cell(cell, 0, atlas)

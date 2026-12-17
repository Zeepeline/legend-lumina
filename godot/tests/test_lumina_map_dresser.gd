extends SceneTree
## Pengujian LuminaDresserEngine, panel, dan plugin Rias Peta (semua di memori, peta tidak disimpan).

const MAPS: Array[String] = [
	"village", "meadow", "lake", "road", "forest", "deepwood", "river", "snow", "swamp", "kpasar",
]
const PLUGIN: GDScript = preload("res://addons/lumina_map_dresser/plugin.gd")
const BENUA: GDScript = preload("res://systems/world/benua_world.gd")

var _passed: int = 0
var _failed: int = 0
var _started: bool = false


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run_all()
	return false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]MAP_DRESSER FAIL: %s[/color]" % msg)


func _run_all() -> void:
	for rid: String in MAPS:
		_test_map(rid)
	_test_village_installed()
	_test_meadow_installed()
	_test_lake_installed()
	_test_forest_installed()
	_test_dock()
	print("TEST_LUMINA_MAP_DRESSER: %d lolos, %d gagal" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _load_map(rid: String) -> Node:
	return (load("res://maps/%s.tscn" % rid) as PackedScene).instantiate()


func _test_map(rid: String) -> void:
	var root: Node = _load_map(rid)
	var terrain: TileMapLayer = LuminaDresserEngine.get_terrain(root)
	var start: int = Time.get_ticks_msec()
	var img: Image = LuminaDresserEngine.build_tone_image(root, 0.24, 34)
	var ms: int = Time.get_ticks_msec() - start
	_assert(img.get_size() == terrain.get_used_rect().size * 16, "%s ukuran gradasi" % rid)

	var off_grass: int = 0
	var colored: int = 0
	var grass: int = 0
	var origin: Vector2i = terrain.get_used_rect().position
	for cell: Vector2i in terrain.get_used_cells():
		var is_grass: bool = LuminaDresserEngine.is_grass(terrain.get_cell_atlas_coords(cell))
		for p: Vector2i in [Vector2i(1, 2), Vector2i(8, 8), Vector2i(14, 13)]:
			var hit: bool = img.get_pixelv((cell - origin) * 16 + p).a > 0.0
			grass += int(is_grass)
			colored += int(is_grass and hit)
			off_grass += int(hit and not is_grass)
	_assert(off_grass == 0, "%s gradasi hanya di rumput" % rid)
	var cover: float = float(colored) / maxf(1.0, float(grass))
	_assert(cover > 0.3 and cover < 0.6, "%s cakupan gradasi %.2f" % [rid, cover])

	var biome: String = LuminaScatterEngine.resolve_biome(root, "auto")
	start = Time.get_ticks_msec()
	var plants: Array[Dictionary] = LuminaDresserEngine.plan_plants(root, biome, 1.0, 34)
	var plant_ms: int = Time.get_ticks_msec() - start
	_assert(plants.size() >= 6, "%s dapat rumpun (%d)" % [rid, plants.size()])
	var bad: int = 0
	for plan: Dictionary in plants:
		var cell: Vector2i = Vector2i(((plan["pos"] as Vector2) / 16.0).floor())
		bad += int(not LuminaDresserEngine.is_grass(terrain.get_cell_atlas_coords(cell)))
	_assert(bad == 0, "%s rumpun hanya di rumput" % rid)
	if rid == "meadow":
		var mids: int = 0
		for plan: Dictionary in plants:
			mids += int(str(plan["kind"]).begins_with("grass_mid_"))
		_assert(mids > 0, "meadow punya variasi rumput sedang")
	_test_depth(root, terrain, rid)
	_assert(
		str(plants) == str(LuminaDresserEngine.plan_plants(root, biome, 1.0, 34)),
		"%s pola sama untuk nomor yang sama" % rid
	)
	print("%s: cakupan %.2f, %d rumpun, %d ms + %d ms" % [rid, cover, plants.size(), ms, plant_ms])
	root.free()


## Warna dalam hanya di air, tidak menempel pantai maupun tepi peta.
func _test_depth(root: Node, terrain: TileMapLayer, rid: String) -> void:
	var start: int = Time.get_ticks_msec()
	var img: Image = LuminaDresserEngine.build_depth_image(root, 34)
	var ms: int = Time.get_ticks_msec() - start
	if img == null:
		_assert(not rid in ["lake", "meadow"], "%s harus punya air dalam" % rid)
		return
	var used: Rect2i = terrain.get_used_rect()
	_assert(img.get_size() == used.size * 16, "%s ukuran air dalam" % rid)
	var bad: int = 0
	var deep: int = 0
	for cell: Vector2i in terrain.get_used_cells():
		var open_water: bool = used.grow(-1).has_point(cell)
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				var atlas: Vector2i = terrain.get_cell_atlas_coords(cell + Vector2i(dx, dy))
				open_water = open_water and LuminaDresserEngine.is_water(atlas)
		for p: Vector2i in [Vector2i(1, 2), Vector2i(8, 8), Vector2i(14, 13)]:
			var hit: bool = img.get_pixelv((cell - used.position) * 16 + p).a > 0.0
			deep += int(hit)
			bad += int(hit and not open_water)
	_assert(deep > 0, "%s air dalam tidak kosong" % rid)
	_assert(bad == 0, "%s air dalam jauh dari pantai (%d)" % [rid, bad])
	print("%s: air dalam %d titik, %d ms" % [rid, deep, ms])


func _test_village_installed() -> void:
	var root: Node = _load_map("village")
	var tone: Sprite2D = root.get_node_or_null(^"GroundTone") as Sprite2D
	var terrain: TileMapLayer = LuminaDresserEngine.get_terrain(root)
	_assert(tone != null and tone.texture != null, "desa punya gradasi")
	_assert(tone.texture.get_size() == Vector2(1024, 1008), "ukuran gradasi desa")
	var order: Array[int] = [
		terrain.get_index(), tone.get_index(), root.get_node(^"GroundPaving").get_index()
	]
	_assert(order[0] < order[1] and order[1] < order[2], "urutan tanah < gradasi < paving")
	_assert(LuminaDresserEngine.find_dress_plants(root).size() == 81, "81 rumpun riasan desa")

	var installed: TileMapLayer = root.get_node(^"GroundPaving") as TileMapLayer
	var made: TileMapLayer = LuminaDresserEngine.make_paving_node(root)
	_assert(
		made.get_used_cells().size() == installed.get_used_cells().size(),
		"paving tombol sama dengan paving desa"
	)
	made.free()

	# Terapkan ulang tidak boleh menyentuh tanaman yang ditanam tangan.
	var existing: Array[Node] = LuminaDresserEngine.find_existing(root, true, true, true, true)
	_assert(existing.size() == 83, "riasan lama dikenali semua")
	_assert(not existing.has(root.get_node(^"YSorted/NatGrass_3")), "tanaman manual aman")

	var opts: Dictionary = {
		"biome": "auto", "tone": true, "plants": true, "paving": true, "depth": true,
		"strength": 0.24, "density": 1.0, "seed": 34,
	}
	var nodes: Array[Dictionary] = PLUGIN.build_nodes(root, opts)
	_assert(nodes.size() > 20, "plugin membuat node riasan")
	for entry: Dictionary in nodes:
		_assert((entry["node"] as Node).owner == null, "node pratinjau tanpa owner")
		(entry["node"] as Node).free()
	root.free()


func _test_meadow_installed() -> void:
	var root: Node = _load_map("meadow")
	var tone: Sprite2D = root.get_node_or_null(^"GroundTone") as Sprite2D
	_assert(tone != null and tone.texture != null, "meadow punya gradasi")
	_assert(not root.has_node(^"GroundPaving"), "meadow tetap tanpa paving")
	_assert(LuminaDresserEngine.find_dress_plants(root).size() == 114, "114 rumpun riasan meadow")
	var terrain: TileMapLayer = LuminaDresserEngine.get_terrain(root)
	var floating: int = 0
	for child: Node in root.get_node(^"YSorted").get_children():
		if child.name.begins_with("NatDeco_"):
			var cell: Vector2i = Vector2i(((child as Node2D).position / 16.0).floor())
			var atlas: Vector2i = terrain.get_cell_atlas_coords(cell)
			floating += int(atlas.y <= 1 and atlas.x >= 12)
	var drowned: int = 0
	for plant: Node in LuminaDresserEngine.find_dress_plants(root):
		var pcell: Vector2i = Vector2i(((plant as Node2D).position / 16.0).floor())
		drowned += int(not LuminaDresserEngine.is_grass(terrain.get_cell_atlas_coords(pcell)))
	_assert(drowned == 0, "rumpun meadow tidak tenggelam (%d)" % drowned)
	# Perapian gembala & herba dimunculkan saat runtime; tepi sungai tidak boleh menelannya.
	for poi: Vector2 in [Vector2(672.0, 861.0), Vector2(888.0, 176.0), Vector2(816.0, 515.0)]:
		var acell: Vector2i = terrain.get_cell_atlas_coords(Vector2i((poi / 16.0).floor()))
		_assert(acell.x < 12, "titik %s tetap di darat" % poi)
	var depth: Sprite2D = root.get_node_or_null(^"GroundDepth") as Sprite2D
	_assert(depth != null and depth.texture.get_size() == Vector2(1440, 1040), "warna air dalam")
	_assert(
		depth.get_index() > terrain.get_index()
		and depth.get_index() < root.get_node(^"GroundEdge").get_index(),
		"warna dalam di antara tanah dan tepi"
	)
	_assert(floating == 0, "meadow tanpa hiasan mengapung (%d)" % floating)
	root.free()


func _test_lake_installed() -> void:
	var root: Node = _load_map("lake")
	var terrain: TileMapLayer = LuminaDresserEngine.get_terrain(root)
	var last: int = terrain.get_index()
	for layer: String in ["GroundTone", "GroundDepth"]:
		var node: Sprite2D = root.get_node_or_null(layer) as Sprite2D
		_assert(node != null and node.texture.get_size() == Vector2(1408, 992), "danau: " + layer)
		_assert(node.get_index() > last, "urutan lapisan danau")
		last = node.get_index()
	_assert(last < root.get_node(^"GroundEdge").get_index(), "tepi danau di atas warna")
	var boat: Vector2 = BENUA.LAKE_BOAT_POS
	var post: Vector2 = boat + BENUA.LAKE_BOAT_POST
	var boat_tile: Vector2i = terrain.get_cell_atlas_coords(Vector2i((boat / 16.0).floor()))
	var post_tile: Vector2i = terrain.get_cell_atlas_coords(Vector2i((post / 16.0).floor()))
	_assert(LuminaDresserEngine.is_water(boat_tile), "perahu danau di air")
	_assert(not LuminaDresserEngine.is_water(post_tile), "patok dermaga danau di darat")
	var pois: Array[Vector2] = [
		Vector2(488, 475), Vector2(272, 176), Vector2(464, 757), Vector2(690, 214),
		Vector2(360, 632), Vector2(812, 668), Vector2(994, 466), Vector2(820, 780),
	]
	for poi: Vector2 in pois:
		var acell: Vector2i = terrain.get_cell_atlas_coords(Vector2i((poi / 16.0).floor()))
		_assert(not LuminaDresserEngine.is_water(acell), "titik danau %s di darat" % poi)
	var wet: int = 0
	for child: Node in root.get_node(^"YSorted").get_children():
		if child.name.begins_with("Nat"):
			var cell: Vector2i = Vector2i(((child as Node2D).position / 16.0).floor())
			wet += int(LuminaDresserEngine.is_water(terrain.get_cell_atlas_coords(cell)))
	_assert(wet == 0, "danau tanpa hiasan mengapung (%d)" % wet)
	_assert(LuminaDresserEngine.find_dress_plants(root).size() > 80, "rumpun danau terpasang")
	# Potongan tanah kecil sisa generator sudah ditutup rumput; jalan utama tetap.
	var dirt: Dictionary = {}
	for cell: Vector2i in terrain.get_used_cells():
		if LuminaDresserEngine.is_dirt_road(terrain.get_cell_atlas_coords(cell)):
			dirt[cell] = true
	var sizes: Array[int] = []
	while not dirt.is_empty():
		var group: Array[Vector2i] = [dirt.keys()[0]]
		dirt.erase(group[0])
		var idx: int = 0
		while idx < group.size():
			for off: Vector2i in LuminaDresserEngine.NEIGHBORS_4:
				if dirt.erase(group[idx] + off):
					group.append(group[idx] + off)
			idx += 1
		sizes.append(group.size())
	sizes.sort()
	_assert(sizes == ([17, 59, 201, 215] as Array[int]), "jalan danau utuh %s" % str(sizes))
	root.free()


func _test_forest_installed() -> void:
	var root: Node = _load_map("forest")
	var terrain: TileMapLayer = LuminaDresserEngine.get_terrain(root)
	for layer: String in ["GroundTone", "GroundDepth"]:
		var node: Sprite2D = root.get_node_or_null(layer) as Sprite2D
		_assert(node != null and node.texture.get_size() == Vector2(1280, 1200), "hutan: " + layer)
	var wet: int = 0
	for child: Node in root.get_node(^"YSorted").get_children():
		var cell: Vector2i = Vector2i(((child as Node2D).position / 16.0).floor())
		wet += int(LuminaDresserEngine.is_water(terrain.get_cell_atlas_coords(cell)))
	_assert(wet == 0, "hutan: tidak ada isi peta di dalam sungai (%d)" % wet)
	_assert(LuminaDresserEngine.find_dress_plants(root).size() > 80, "rumpun hutan terpasang")
	# Jalan dari portal desa harus menyambung, dan jembatan tetap bertumpu di darat.
	for cell: Vector2i in [Vector2i(32, 0), Vector2i(34, 1), Vector2i(36, 2), Vector2i(38, 3)]:
		_assert(
			LuminaDresserEngine.is_dirt_road(terrain.get_cell_atlas_coords(cell)),
			"jalan desa-hutan %s" % cell
		)
	for cell: Vector2i in [Vector2i(32, 38), Vector2i(41, 38)]:
		_assert(
			not LuminaDresserEngine.is_water(terrain.get_cell_atlas_coords(cell)),
			"ujung jembatan hutan %s di darat" % cell
		)
	root.free()


func _test_dock() -> void:
	var dock: LuminaDresserDock = LuminaDresserDock.new()
	var opts: Dictionary = dock.get_options()
	_assert(opts["tone"] and opts["plants"] and not opts["paving"], "pilihan bawaan panel")
	_assert(opts["depth"], "air dalam aktif bawaan")
	_assert(str(opts["biome"]) == "auto", "biome bawaan otomatis")
	dock.free()

extends SceneTree
## Merapikan edit manual KPasar tanpa membangun ulang distrik dari generator.
## Fokus: kios yang bertumpuk, pohon kota, tonjolan paving kecil, dan curb.

const MAP_PATH: String = "res://maps/kpasar.tscn"
const ROAD_ATLAS_ROW: int = 9
const PAVING_ATLAS_ROW: int = 1
const CITY_VARIANT_COUNT: int = 4
const MODULAR_HOUSE_SCENE: PackedScene = preload("res://maps/buildings/modular_house.tscn")

const DENSE_BUILDINGS: Array[Dictionary] = [
	{"name": "PasarDenseNW1", "pos": Vector2(105.0, 414.0), "base": 7, "roof": 3, "awning": 2, "sign": 1},
	{"name": "PasarDenseNW2", "pos": Vector2(398.0, 426.0), "base": 9, "roof": 1, "awning": 0, "sign": 0},
	{"name": "PasarDenseNE1", "pos": Vector2(1184.0, 418.0), "base": 5, "roof": 5, "awning": 4, "sign": 4},
	{"name": "PasarDenseSW1", "pos": Vector2(108.0, 958.0), "base": 8, "roof": 2, "awning": 3, "sign": 0},
	{"name": "PasarDenseSW2", "pos": Vector2(372.0, 944.0), "base": 5, "roof": 4, "awning": 1, "sign": 2},
	{"name": "PasarDenseSW3", "pos": Vector2(112.0, 1132.0), "base": 6, "roof": 6, "awning": 2, "sign": 0},
	{"name": "PasarDenseSW4", "pos": Vector2(468.0, 1126.0), "base": 9, "roof": 1, "awning": 4, "sign": 3},
	{"name": "PasarDenseSE1", "pos": Vector2(1192.0, 942.0), "base": 6, "roof": 3, "awning": 5, "sign": 4},
	{"name": "PasarDenseSE2", "pos": Vector2(1198.0, 1128.0), "base": 5, "roof": 2, "awning": 1, "sign": 1},
	{"name": "PasarDenseSE3", "pos": Vector2(928.0, 1136.0), "base": 8, "roof": 5, "awning": 3, "sign": 0},
]

const EXTRA_TREES: Array[Array] = [
	["PasarOrganicTree_00", Vector2(82.0, 292.0), "big"],
	["PasarOrganicTree_01", Vector2(326.0, 304.0), "tall"],
	["PasarOrganicTree_02", Vector2(628.0, 286.0), "big"],
	["PasarOrganicTree_03", Vector2(978.0, 310.0), "tall"],
	["PasarOrganicTree_04", Vector2(1252.0, 278.0), "big"],
	["PasarOrganicTree_05", Vector2(1512.0, 316.0), "tall"],
	["PasarOrganicTree_06", Vector2(174.0, 534.0), "big"],
	["PasarOrganicTree_07", Vector2(1418.0, 516.0), "tall"],
	["PasarOrganicTree_08", Vector2(214.0, 754.0), "tall"],
	["PasarOrganicTree_09", Vector2(1392.0, 770.0), "big"],
	["PasarOrganicTree_10", Vector2(118.0, 872.0), "big"],
	["PasarOrganicTree_11", Vector2(438.0, 858.0), "tall"],
	["PasarOrganicTree_12", Vector2(638.0, 882.0), "big"],
	["PasarOrganicTree_13", Vector2(982.0, 866.0), "tall"],
	["PasarOrganicTree_14", Vector2(1260.0, 878.0), "big"],
	["PasarOrganicTree_15", Vector2(1518.0, 852.0), "tall"],
	# Pohon tambahan di sekitar sumbu kota ditempatkan di dalam kapling,
	# bukan pada jalur putih utama yang harus tetap terbaca.
	["PasarOrganicTree_16", Vector2(650.0, 318.0), "tall"],
	["PasarOrganicTree_17", Vector2(952.0, 274.0), "big"],
	["PasarOrganicTree_18", Vector2(648.0, 914.0), "big"],
	["PasarOrganicTree_19", Vector2(958.0, 886.0), "tall"],
]

const STALL_POSITIONS: Dictionary = {
	"StallNW3": Vector2(585.0, 485.0),
	"StallNW4": Vector2(655.0, 435.0),
	"StallNE1": Vector2(1015.0, 485.0),
	"StallNE2": Vector2(1125.0, 478.0),
	"StallNE3": Vector2(1235.0, 485.0),
	"StallNE4": Vector2(945.0, 435.0),
	"StallSE3": Vector2(1235.0, 705.0),
}

const TREE_LAYOUT: Dictionary = {
	"PasarBoulevardWTree_0": [Vector2(265.0, 585.0), "tall"],
	"PasarBoulevardWTree_1": [Vector2(265.0, 710.0), "big"],
	"PasarBoulevardETree_0": [Vector2(1168.0, 500.0), "tall"],
	"PasarBoulevardETree_2": [Vector2(1232.0, 540.0), "big"],
	"PasarBoulevardETree_3": [Vector2(1168.0, 610.0), "big"],
	"PasarBoulevardETree_4": [Vector2(1232.0, 650.0), "tall"],
	"PasarBoulevardETree_1": [Vector2(1335.0, 710.0), "big"],
	"PasarBlockTreesTree_0": [Vector2(110.0, 180.0), "tall"],
	"PasarBlockTreesTree_1": [Vector2(690.0, 180.0), "big"],
	"PasarBlockTreesTree_2": [Vector2(910.0, 180.0), "big"],
	"PasarBlockTreesTree_4": [Vector2(110.0, 825.0), "tall"],
	"PasarBlockTreesTree_5": [Vector2(690.0, 825.0), "tall"],
	"PasarBlockTreesTree_6": [Vector2(910.0, 825.0), "tall"],
	"PasarBlockTreesTree_7": [Vector2(1490.0, 825.0), "big"],
}

const REMOVE_TREES: Array[String] = [
	"PasarBoulevardETree_5",
	"PasarBoulevardETree_6",
	"PasarBoulevardETree_7",
	"PasarBoulevardETree_8",
	"PasarBlockTreesTree_8",
	"PasarBlockTreesTree_9",
	"PasarBlockTreesTree_10",
	"PasarBlockTreesTree_11",
]


func _init() -> void:
	var packed: PackedScene = ResourceLoader.load(MAP_PATH) as PackedScene
	if packed == null:
		push_error("refine_kpasar: KPasar tidak dapat dimuat")
		quit(1)
		return
	var map: Node2D = packed.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
	if map == null:
		push_error("refine_kpasar: root KPasar tidak valid")
		quit(1)
		return

	var ysorted: Node2D = map.get_node("YSorted") as Node2D
	var ground: TileMapLayer = map.get_node("GroundTerrain") as TileMapLayer
	var curb: Node2D = map.get_node("CityCurbs") as Node2D
	var added_buildings: int = _ensure_dense_buildings(ysorted, map)
	var added_trees: int = _ensure_extra_trees(ysorted, map)
	var moved_stalls: int = _align_stalls(ysorted)
	var tree_changes: int = _tidy_trees(ysorted)
	var reshaped_road: int = _reshape_south_blocks(ground)
	var filled_paving: int = _fill_thin_paving_fingers(ground)
	curb.call("rebuild_from_ground_terrain")
	curb.set("tampilkan_area_penghapus", false)

	var output: PackedScene = PackedScene.new()
	var pack_error: Error = output.pack(map)
	if pack_error != OK:
		map.free()
		push_error("refine_kpasar: gagal mengepak scene (%d)" % pack_error)
		quit(1)
		return
	var save_error: Error = ResourceSaver.save(output, MAP_PATH)
	map.free()
	if save_error != OK:
		push_error("refine_kpasar: gagal menyimpan scene (%d)" % save_error)
		quit(1)
		return
	print_rich(
		"[color=green]KPasar dirapikan: %d bangunan baru, %d pohon baru, %d kios, %d perubahan pohon, %d sel blok jalan, %d tonjolan paving.[/color]"
		% [added_buildings, added_trees, moved_stalls, tree_changes, reshaped_road, filled_paving]
	)
	quit(0)


func _align_stalls(ysorted: Node2D) -> int:
	var changed: int = 0
	for node_name: String in STALL_POSITIONS:
		var stall: Node2D = ysorted.get_node_or_null(node_name) as Node2D
		if stall == null:
			continue
		var target: Vector2 = STALL_POSITIONS[node_name] as Vector2
		if stall.position != target:
			stall.position = target
			changed += 1
	return changed


func _ensure_dense_buildings(ysorted: Node2D, map: Node2D) -> int:
	var added: int = 0
	for setup: Dictionary in DENSE_BUILDINGS:
		var node_name: String = str(setup["name"])
		var house: ModularHouse = ysorted.get_node_or_null(node_name) as ModularHouse
		if house == null:
			house = MODULAR_HOUSE_SCENE.instantiate() as ModularHouse
			house.name = node_name
			ysorted.add_child(house)
			house.owner = map
			added += 1
		house.position = setup["pos"] as Vector2
		house.base_variant = int(setup["base"])
		house.roof_color = int(setup["roof"]) as ModularHouse.RoofColor
		house.awning_color = int(setup["awning"]) as ModularHouse.AwningColor
		house.shop_sign = int(setup["sign"]) as ModularHouse.ShopSign
	return added


func _ensure_extra_trees(ysorted: Node2D, map: Node2D) -> int:
	var added: int = 0
	for setup: Array in EXTRA_TREES:
		var node_name: String = str(setup[0])
		var tree: SproutTree = ysorted.get_node_or_null(node_name) as SproutTree
		if tree == null:
			MapBuilderHelper.add_tree(
				ysorted,
				map,
				node_name,
				setup[1] as Vector2,
				str(setup[2]),
				true
			)
			tree = ysorted.get_node_or_null(node_name) as SproutTree
			added += 1
		if tree != null:
			tree.position = setup[1] as Vector2
			tree.variant = str(setup[2])
			tree.young = true
	return added


func _tidy_trees(ysorted: Node2D) -> int:
	var changed: int = 0
	for node_name: String in REMOVE_TREES:
		var extra: Node = ysorted.get_node_or_null(node_name)
		if extra == null:
			continue
		ysorted.remove_child(extra)
		extra.free()
		changed += 1

	for node_name: String in TREE_LAYOUT:
		var tree: Node2D = ysorted.get_node_or_null(node_name) as Node2D
		if tree == null:
			continue
		var setup: Array = TREE_LAYOUT[node_name] as Array
		var target: Vector2 = setup[0] as Vector2
		var target_variant: String = str(setup[1])
		if tree.position != target:
			tree.position = target
			changed += 1
		if str(tree.get("variant")) != target_variant:
			tree.set("variant", target_variant)
			changed += 1
		if bool(tree.get("show_understory")):
			tree.set("show_understory", false)
			changed += 1

	# Pohon pembatas juga berada di atas paving kota; jangan tampilkan petak
	# rumput 8x8 di bawahnya.
	for child: Node in ysorted.get_children():
		if child is SproutTree and bool(child.get("show_understory")):
			child.set("show_understory", false)
			changed += 1
	return changed


func _fill_thin_paving_fingers(ground: TileMapLayer) -> int:
	var to_road: Array[Vector2i] = []
	for cell: Vector2i in ground.get_used_cells():
		if _ground_kind(ground, cell) != 1:
			continue
		var road_neighbors: int = 0
		for direction: Vector2i in [
			Vector2i.LEFT,
			Vector2i.RIGHT,
			Vector2i.UP,
			Vector2i.DOWN,
		]:
			if _ground_kind(ground, cell + direction) == 2:
				road_neighbors += 1
		# Hanya hilangkan tonjolan satu petak yang dikepung jalan. Jalur putih
		# manual milik pemilik tidak pernah diubah oleh langkah ini.
		if road_neighbors >= 3:
			to_road.append(cell)

	for cell: Vector2i in to_road:
		var variant: int = posmod(cell.x * 37 + cell.y * 73, CITY_VARIANT_COUNT)
		ground.set_cell(cell, 0, Vector2i(variant, ROAD_ATLAS_ROW))
	return to_road.size()


func _reshape_south_blocks(ground: TileMapLayer) -> int:
	var changed: int = 0
	# Bersihkan pola jalan setapak lama yang terlalu berkelok di dua kapling
	# selatan. Rumput/petak pohon tidak disentuh.
	for zone: Rect2i in [Rect2i(0, 50, 43, 25), Rect2i(57, 50, 43, 25)]:
		for row: int in range(zone.position.y, zone.end.y):
			for col: int in range(zone.position.x, zone.end.x):
				var cell: Vector2i = Vector2i(col, row)
				if _ground_kind(ground, cell) == 2:
					changed += _set_ground_kind(ground, cell, 1)

	# Jalan lintang depan bangunan, jalan bawah, lalu satu penghubung di
	# tengah masing-masing blok. Sisi timur sengaja digeser 1-2 petak agar
	# distrik tetap mudah dibaca tanpa terlihat sebagai cerminan sisi barat.
	for road_rect: Rect2i in [
		Rect2i(0, 50, 43, 3),
		Rect2i(57, 50, 43, 3),
		Rect2i(0, 59, 43, 4),
		Rect2i(57, 60, 43, 4),
		Rect2i(0, 70, 43, 5),
		Rect2i(57, 69, 43, 5),
		Rect2i(23, 62, 4, 8),
		Rect2i(71, 63, 4, 6),
		# Akses lurus apotek menuju jalan bawah.
		Rect2i(12, 66, 3, 4),
	]:
		for row: int in range(road_rect.position.y, road_rect.end.y):
			for col: int in range(road_rect.position.x, road_rect.end.x):
				changed += _set_ground_kind(ground, Vector2i(col, row), 2)
	return changed


func _set_ground_kind(ground: TileMapLayer, cell: Vector2i, kind: int) -> int:
	var current: int = _ground_kind(ground, cell)
	if current not in [1, 2] or current == kind:
		return 0
	var row: int = ROAD_ATLAS_ROW if kind == 2 else PAVING_ATLAS_ROW
	var variant: int = posmod(cell.x * 37 + cell.y * 73, CITY_VARIANT_COUNT)
	ground.set_cell(cell, 0, Vector2i(variant, row))
	return 1


func _ground_kind(ground: TileMapLayer, cell: Vector2i) -> int:
	var atlas: Vector2i = ground.get_cell_atlas_coords(cell)
	if atlas.y == ROAD_ATLAS_ROW and atlas.x >= 0 and atlas.x < CITY_VARIANT_COUNT:
		return 2
	if atlas.y == PAVING_ATLAS_ROW and atlas.x >= 0 and atlas.x < CITY_VARIANT_COUNT:
		return 1
	return 0

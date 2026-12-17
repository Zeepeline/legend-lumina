extends "res://tools/build_continent_settlements.gd"
## Membangun maps/desa_pesisir.tscn: desa nelayan di tepi teluk (pilihan B pemilik).
## Garis air di tepi kiri/kanan harus sama dengan FISHING_VILLAGE di tools/export_continent_design.mjs.
## Setelah ini jalankan tools/build_region_road_links.gd.

const COLS: int = 112
const ROWS: int = 128
const PLAZA: Vector2 = Vector2(876, 830)
const SPAWN: Vector2 = Vector2(950, 640)
const HOMES: Array[Vector2] = [
	Vector2(430, 540), Vector2(765, 450), Vector2(1200, 510), Vector2(260, 1180), Vector2(1580, 590), Vector2(620, 1120)
]
const FISHING_DOCK_POS: Vector2 = Vector2(944, 1120)
const FISHER_HOUSE_POS: Vector2 = Vector2(240, 1280)
const TREES: Array[Vector2] = [
	Vector2(210, 390), Vector2(590, 250), Vector2(1120, 270), Vector2(1430, 330), Vector2(90, 1010), Vector2(150, 700),
	Vector2(330, 800), Vector2(620, 890), Vector2(180, 1440), Vector2(1730, 800), Vector2(90, 1330),
	# Pohon kelapa tambahan di sepanjang hamparan pasir pantai selatan & tepi teluk
	Vector2(140, 1560), Vector2(220, 1615), Vector2(655, 1615),
	Vector2(785, 1165), Vector2(1160, 995), Vector2(1450, 1015), Vector2(1690, 1530),
]
## Titik pancing: anjungan atas & bawah FishingDock timur serta dermaga T Rumah Nelayan barat.
const FISHING: Array[Vector2] = [Vector2(1032, 1272), Vector2(1032, 1536), Vector2(842, 1536)]
## Warga dan posisi kerjanya; jadwalnya di NpcScheduleDatabase.
## Nelayan berdiri di anjungan bawah FishingDock (bebas collider air & pagar dermaga).
const VILLAGERS: Array[Array] = [
	["NelayanTua", "npc_fisher_old_name", "res://data/dialogues/nelayan_tua_greet.tres", Vector2(1080, 1528), "left"],
	["PenjemurIkan", "npc_fish_dryer_name", "res://data/dialogues/penjemur_ikan_greet.tres", Vector2(1330, 1048), "up"],
	["PembetulJala", "npc_net_mender_name", "res://data/dialogues/pembetul_jala_greet.tres", Vector2(832, 1298), "down"],
]
const PIER_STRIP: Texture2D = preload("res://assets/art/bridges/river_2.png")
const RUMAH_PESISIR_A: PackedScene = preload("res://maps/buildings/rumah_pesisir.tscn")
const RUMAH_PESISIR_B: PackedScene = preload("res://maps/buildings/pesisir_b.tscn")
const FISHING_DOCK_LEFT: PackedScene = preload("res://maps/buildings/fishing_dock_left.tscn")
const FISHER_HOUSE: PackedScene = preload("res://maps/buildings/fisher.tscn")
## Pusat kaki tangga rumah panggung 320x288 (centered=false) agar sejajar titik HOMES.
const STILT_ANCHOR_OFFSET: Vector2 = Vector2(-160.0, -264.0)

var _root: Node2D = null
var _kinds: Dictionary = {}


func _init() -> void:
	_build_bay.call_deferred()


func _build_bay() -> void:
	_root = Node2D.new()
	_root.name = "DesaPesisir"
	_root.y_sort_enabled = true
	_root.set_meta("is_indoor", false)
	_root.set_meta("settlement_size", Vector2(COLS, ROWS) * 16.0)
	var ground: TileMapLayer = _layer("GroundTerrain", -8)
	var edge: TileMapLayer = _layer("GroundEdge", -7)
	_plan_ground()
	for cell: Vector2i in _kinds:
		var variation: int = posmod(cell.x * 7 + cell.y * 3 + cell.x * cell.y * 11, 4)
		ground.set_cell(cell, 0, (_kinds[cell] as Vector2i) + Vector2i(variation, 0))
	_paint_edges(ground, edge)
	_piers(_layer("PierDeck", -5))
	var spawns: Node2D = Node2D.new()
	spawns.name = "SpawnPoints"
	_own(spawns)
	H.add_spawn(spawns, _root, "Default", &"default", SPAWN)
	_furnish()
	H.save_scene(_root, "res://maps/desa_pesisir.tscn")
	print("Desa Pesisir disimpan.")
	_root.free()
	quit()


func _own(node: Node) -> void:
	_root.add_child(node)
	node.owner = _root


func _layer(layer_name: String, depth: int) -> TileMapLayer:
	var layer: TileMapLayer = TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = TILESET
	layer.z_index = depth
	_own(layer)
	return layer


## Jarak kira-kira ke garis air; positif berarti laut.
func _sea_depth(point: Vector2) -> float:
	var south: float = point.y - (1660.0 + 34.0 * sin(point.x / 190.0) + 18.0 * sin(point.x / 71.0 + 1.0))
	var ratio: Vector2 = (point - Vector2(1230, 1620)) / Vector2(430, 560)
	var angle: float = ratio.angle()
	var rim: float = 1.0 + 0.05 * sin(angle * 5.0) + 0.03 * sin(angle * 9.0 + 1.0)
	return maxf(south, (rim - ratio.length()) * 450.0)


func _plan_ground() -> void:
	var path: TileMapLayer = TileMapLayer.new()
	path.tile_set = TILESET
	_path(path, PackedVector2Array([PLAZA, PLAZA + Vector2(300, -40), Vector2(1590, 715)]), 34)
	_path(path, PackedVector2Array([PLAZA + Vector2(40, -60), Vector2(950, 640), Vector2(950, 0)]), 30)
	_path(path, PackedVector2Array([PLAZA + Vector2(-55, 20), PLAZA + Vector2(70, 8)]), 90)
	_path(path, PackedVector2Array([PLAZA, Vector2(820, 1050), Vector2(740, 1300), Vector2(610, 1615), Vector2(408, 1615)]), 34)
	_path(path, PackedVector2Array([PLAZA + Vector2(300, -40), Vector2(1400, 930), Vector2(1580, 940), Vector2(1700, 1060), Vector2(1748, 1412)]), 26)
	var routes: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(460, 552), Vector2(683, 730), PLAZA]),
		PackedVector2Array([Vector2(770, 462), Vector2(830, 685), PLAZA]),
		PackedVector2Array([Vector2(1230, 522), Vector2(1068, 715), PLAZA]),
		PackedVector2Array([Vector2(290, 1192), Vector2(480, 1080), Vector2(850, 990)]),
		PackedVector2Array([Vector2(1610, 602), Vector2(1600, 715)]),
		PackedVector2Array([Vector2(620, 1132), Vector2(730, 1150), Vector2(790, 1150)]),
	]
	for route: PackedVector2Array in routes:
		_path(path, route, 22)
	for y: int in ROWS:
		for x: int in COLS:
			var cell: Vector2i = Vector2i(x, y)
			var point: Vector2 = Vector2(x * 16 + 8, y * 16 + 8)
			var depth: float = _sea_depth(point)
			var kind: Vector2i = Vector2i.ZERO
			if depth > 110.0 + 20.0 * sin(point.x / 90.0):
				kind = Vector2i(12, 1)
			elif depth > 0.0:
				kind = Vector2i(12, 0)
			elif depth > -176.0 - 20.0 * sin(point.x / 120.0 + point.y / 150.0):
				kind = Vector2i(8, 0)
			elif path.get_cell_source_id(cell) != -1:
				kind = Vector2i(4, 0)
			_kinds[cell] = kind
	path.free()
	_fill_grass_slivers()


## Rumput selebar satu-dua petak di antara jalan dan pasir terlihat seperti lubang.
func _fill_grass_slivers() -> void:
	var fill: Dictionary = {}
	for cell: Vector2i in _kinds:
		if _kinds[cell] != Vector2i.ZERO:
			continue
		for axis: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
			var near: Array[Vector2i] = [cell + axis, cell - axis]
			if (_bare(near[0]) and (_bare(near[1]) or _bare(cell - axis * 2))) or (_bare(near[1]) and _bare(cell + axis * 2)):
				var sandy: bool = false
				for step: int in range(-2, 3):
					sandy = sandy or _kinds.get(cell + axis * step, Vector2i.ZERO) == Vector2i(8, 0)
				fill[cell] = Vector2i(8, 0) if sandy else Vector2i(4, 0)
				break
	_kinds.merge(fill, true)


func _bare(cell: Vector2i) -> bool:
	return _kinds.get(cell, Vector2i.ZERO) != Vector2i.ZERO


func _paint_edges(ground: TileMapLayer, edge: TileMapLayer) -> void:
	for cell: Vector2i in ground.get_used_cells():
		var found: Dictionary = LuminaGroundEdgeSync.compute_edge_for_cell(ground, cell, false, false, {}, false)
		if bool(found["has_edge"]):
			edge.set_cell(cell, 0, found["atlas"] as Vector2i, int(found["alt"]))
			continue
		if _kinds[cell] != Vector2i(12, 1):
			continue
		var mask: int = 0
		var sides: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
		for i: int in 4:
			if _kinds.get(cell + sides[i], Vector2i.ZERO) == Vector2i(12, 0):
				mask |= 1 << i
		if mask > 0:
			edge.set_cell(cell, 0, Vector2i(mask, 18))


## Kedua dermaga teluk (Fisher barat & FishingDock timur) memakai scene berlapis sendiri;
## BridgesData.LIST[&"desa_pesisir"] tetap dipakai BenuaWorld untuk melepas collider air di bawah lantai dek.
func _piers(_deck: TileMapLayer) -> void:
	return


func _pile(region: Rect2, at: Vector2) -> void:
	if _sea_depth(at + Vector2(region.size.x * 0.5, 4)) < 4.0:
		return
	var sprite: Sprite2D = Sprite2D.new()
	sprite.name = "Tiang%d" % _root.get_child_count()
	sprite.texture = PIER_STRIP
	sprite.region_enabled = true
	sprite.region_rect = region
	sprite.centered = false
	sprite.position = at
	sprite.z_index = -6
	_own(sprite)


func _furnish() -> void:
	_building(_root, "village_well", PLAZA + Vector2(0, -30), "Sumur")
	var dock: Node2D = FISHING_DOCK_LEFT.instantiate() as Node2D
	dock.name = "GudangJala"
	dock.position = FISHING_DOCK_POS
	_own(dock)
	var fisher_house: Node2D = FISHER_HOUSE.instantiate() as Node2D
	fisher_house.name = "RumahNelayanBarat"
	fisher_house.position = FISHER_HOUSE_POS
	_own(fisher_house)
	for i: int in HOMES.size():
		var house_scene: PackedScene = RUMAH_PESISIR_A if i % 2 == 0 else RUMAH_PESISIR_B
		var house: Node2D = house_scene.instantiate() as Node2D
		house.name = "Rumah%d" % i
		house.position = (HOMES[i] + STILT_ANCHOR_OFFSET).round()
		_own(house)
		_prop(_root, "props/city/city_herb_box.png", HOMES[i] + Vector2(-130, -25), Vector2(24, 10))
	for at: Vector2 in [Vector2(1705, 1498), Vector2(1730, 1545), Vector2(1330, 1026), Vector2(1380, 1030)]:
		_prop(_root, "props/river_drying_rack.png", at, Vector2(22, 8))
	for i: int in 3:
		_prop(_root, "props/river_fish_trap.png", Vector2(772 + i * 34, 1458), Vector2(20, 8))
		_prop(_root, "props/city/city_tray_fish.png", Vector2(1615 + i * 36, 1165), Vector2(30, 10))
	_prop(_root, "props/prop_wooden_boat.png", Vector2(880, 1250), Vector2(44, 10))
	for i: int in FISHING.size():
		H.add_fishing_spot(_root, "Pancing%d" % i, FISHING[i])
	_prop(_root, "props/city/city_tray_fish.png", Vector2(1286, 1046), Vector2(30, 10))
	_prop(_root, "props/city/city_rope_coil.png", Vector2(795, 1296), Vector2(24, 8))
	for villager: Array in VILLAGERS:
		H.add_npc(_root, _root, villager[0], villager[1], "res://assets/art/npc/npc_gun.png", villager[2], villager[3], villager[4])
	for at: Vector2 in TREES:
		H.add_tree(_root, _root, "Pohon%d" % _root.get_child_count(), at, "coconut")

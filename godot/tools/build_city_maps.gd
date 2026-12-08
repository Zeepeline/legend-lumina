class_name CityMapsBuilder
extends RefCounted

const CITY_CURB_LAYER_SCRIPT: Script = preload("res://systems/world/city_curb_layer.gd")
const LAYERED_BUILDING_SCRIPT: Script = preload("res://systems/world/layered_building.gd")
const LAYERED_CARAVAN_STATION_SCENE: PackedScene = preload("res://maps/buildings/layered_caravan_station.tscn")
const LAYERED_NOBLE_MANOR_SCENE: PackedScene = preload("res://maps/buildings/layered_noble_manor.tscn")
const LAYERED_BALAI_DEWAN_SCENE: PackedScene = preload("res://maps/buildings/layered_balai_dewan.tscn")
const LAYERED_CATHEDRAL_SCENE: PackedScene = preload("res://maps/buildings/layered_cathedral.tscn")
const LAYERED_MAUSOLEUM_SCENE: PackedScene = preload("res://maps/buildings/layered_mausoleum.tscn")
const LAYERED_KBW_ARENA_SCENE: PackedScene = preload("res://maps/buildings/layered_kbw_arena.tscn")
const LAYERED_KBW_BLACKSMITH_SCENE: PackedScene = preload("res://maps/buildings/layered_kbw_blacksmith.tscn")
const LAYERED_KBW_MINE_SCENE: PackedScene = preload("res://maps/buildings/layered_kbw_mine.tscn")
const LAYERED_KBW_CARPENTER_SCENE: PackedScene = preload("res://maps/buildings/layered_kbw_carpenter.tscn")
const LAYERED_KBW_WAREHOUSE_SCENE: PackedScene = preload("res://maps/buildings/layered_kbw_warehouse.tscn")
const STUDENT_CENTER_DOOR_SCRIPT: Script = preload("res://systems/world/student_center_door.gd")

const KPASAR_STALL_SPECS: Array[Array] = [
	["layered_stall_food", "StallNW1", Vector2(376, 504)],
	["layered_stall_weapon", "StallNW2", Vector2(478, 504)],
	["layered_stall_butcher", "StallNW3", Vector2(580, 504)],
	["layered_stall_scroll", "StallNE1", Vector2(1020, 504)],
	["layered_stall_weapon", "StallNE2", Vector2(1122, 504)],
	["layered_stall_butcher", "StallNE3", Vector2(1224, 504)],
	["layered_stall_butcher", "StallSW1", Vector2(404, 796)],
	["layered_stall_food", "StallSW2", Vector2(506, 796)],
	["layered_stall_scroll", "StallSW3", Vector2(608, 796)],
	["layered_stall_butcher", "StallSE1", Vector2(992, 796)],
	["layered_stall_potion", "StallSE2", Vector2(1094, 796)],
	["layered_stall_scroll", "StallSE3", Vector2(1196, 796)],
]

const KPASAR_PAVILION_SPECS: Array[Array] = [
	["layered_market_pavilion", "PasarPavilionNW", Vector2(408, 390)],
	["layered_market_pavilion", "PasarPavilionNE", Vector2(1192, 390)],
]

const KPASAR_BANNER_POSITIONS: Array[Vector2] = [
	Vector2(720, 426),
	Vector2(880, 426),
	Vector2(720, 882),
	Vector2(880, 882),
]

const KPASAR_CAFE_SPECS: Array[Array] = [
	["SW", Vector2(408, 868)],
	["SE", Vector2(1190, 868)],
]

const KPASAR_PROP_ITEMS: Array[Array] = [
	# Blok NW (sekitar Pendopo & kios barat laut — hindari jalur stroll 540,340 & jalan y=278..320)
	["water_barrel", Vector2(494, 376)],
	["basket_bread", Vector2(522, 384)],
	["flowerbox_yellow", Vector2(576, 338)],
	["handcart", Vector2(660, 356)],
	["crate_apples", Vector2(618, 354)],
	["sack_stack", Vector2(648, 394)],
	["crate_veggies", Vector2(680, 390)],
	# Blok NE (sekitar Pendopo & kios timur laut — bebas MarketSmuggleCrate 1130,340)
	["spice_shelf", Vector2(928, 352)],
	["fabric_bolts", Vector2(966, 354)],
	["pottery_set", Vector2(938, 384)],
	["barrel", Vector2(1106, 386)],
	# Blok SW (vignette sudut kios SW & pojok logistik timur-bawah — bebas jalur belanja y=814)
	["water_barrel", Vector2(346, 786)],
	["flowerbox_yellow", Vector2(352, 878)],
	["handcart", Vector2(604, 868)],
	["crate_veggies", Vector2(642, 874)],
	["basket_veg", Vector2(574, 876)],
	["sack_stack", Vector2(668, 858)],
	# Blok SE (vignette rempah-tembikar barat-bawah & pojok kue/gudang SE)
	["spice_shelf", Vector2(940, 862)],
	["pottery_set", Vector2(976, 876)],
	["sack_grain", Vector2(936, 882)],
	["flowerbox_pink", Vector2(1248, 878)],
	["crate_closed", Vector2(1254, 786)],
	["tray_bread", Vector2(1124, 874)],
	# Halaman samping 3 gedung layanan (Bakery, Apothecary, Shop — PasarInnBldg sudah punya serambi bersih)
	["sack_stack", Vector2(1096, 262)],
	["tray_bread", Vector2(1242, 262)],
	["basket_bread", Vector2(1246, 228)],
	["herb_box", Vector2(346, 1026)],
	["clay_pots", Vector2(346, 994)],
	["watering_can", Vector2(496, 1062)],
	["flowerbox_pink", Vector2(492, 1096)],
	["fabric_bolts", Vector2(1104, 1102)],
	["crate_closed", Vector2(1104, 1020)],
	["crate_apples", Vector2(1253, 1094)],
	["barrel", Vector2(1254, 1048)],
	# Kantong halaman belakang blok ruko tepi barat & timur (asimetris, bebas cermin mekanis)
	["wood_shed", Vector2(126, 344)],
	["water_barrel", Vector2(164, 354)],
	["flowerbox_white", Vector2(272, 342)],
	["flowerbox_pink", Vector2(1328, 342)],
	["clay_pots", Vector2(1436, 356)],
	["broom_bucket", Vector2(1470, 346)],
	["barrel", Vector2(124, 728)],
	["crate_apples", Vector2(160, 738)],
	["sack_stack", Vector2(132, 760)],
	["wood_shed", Vector2(256, 736)],
	["handcart", Vector2(1454, 738)],
	["crate_veggies", Vector2(1414, 730)],
	["water_barrel", Vector2(1474, 768)],
	# Aksen gerbang kavling pasar utara (di tepi batu utara, jauh dari jalan y=278..320)
	["flowerbox_pink", Vector2(496, 336)],
	["flowerbox_white", Vector2(1018, 336)],
	# Patok batu membingkai plaza Patung Pendiri
	["stone_bollard", Vector2(736, 456)],
	["stone_bollard", Vector2(864, 456)],
	["stone_bollard", Vector2(736, 782)],
	["stone_bollard", Vector2(864, 782)],
]


static func build_all(ts: TileSet, buildings: Dictionary) -> void:
	_build_kgate(ts, buildings)
	_build_kpasar(ts, buildings)
	_build_kpermukiman(ts, buildings)
	_build_kakademi(ts, buildings)
	_build_kbawah(ts, buildings)
	_build_kinn(ts)
	_build_arsip(ts)
	_build_cathedral_hall(ts)
	_build_balai_dewan(ts)
	_build_garnisun_hall(ts)
	_build_clinic_kitchen(ts)
	_build_arena(ts)


static func _place_building(
	ysorted: Node2D,
	root: Node,
	buildings: Dictionary,
	key: String,
	node_name: String,
	pos: Vector2
) -> void:
	var inst: Node2D = (buildings[key] as PackedScene).instantiate() as Node2D
	inst.name = node_name
	inst.position = pos
	ysorted.add_child(inst)
	inst.owner = root


static func _add_wall_run_h(ysorted: Node2D, root: Node, prefix: String, x_start: float, x_end: float, y: float) -> void:
	if x_end <= x_start + 1.0:
		MapBuilderHelper.add_prop(ysorted, root, "%sH_0" % prefix, "res://assets/art/buildings/sp_b_citywall_h.png", Vector2(x_start, y), Vector2(108, 22))
		return
	var span: float = x_end - x_start
	var n_steps: int = maxi(1, int(ceili(span / 108.0)))
	var step: float = span / float(n_steps)
	for idx: int in n_steps + 1:
		var x: float = roundf(x_start + step * float(idx))
		MapBuilderHelper.add_prop(ysorted, root, "%sH_%d" % [prefix, idx], "res://assets/art/buildings/sp_b_citywall_h.png", Vector2(x, y), Vector2(108, 22))


static func _add_wall_run_v(ysorted: Node2D, root: Node, prefix: String, x: float, y_start: float, y_end: float) -> void:
	var y: float = y_start
	var idx: int = 0
	while y <= y_end:
		MapBuilderHelper.add_prop(ysorted, root, "%sV_%d" % [prefix, idx], "res://assets/art/buildings/sp_b_citywall_v.png", Vector2(x, y), Vector2(36, 116))
		y += 116.0
		idx += 1
	if y - 116.0 < y_end - 16.0:
		MapBuilderHelper.add_prop(ysorted, root, "%sV_%d" % [prefix, idx], "res://assets/art/buildings/sp_b_citywall_v.png", Vector2(x, y_end), Vector2(36, 116))


static func _add_wall_tower(ysorted: Node2D, root: Node, node_name: String, pos: Vector2) -> void:
	MapBuilderHelper.add_prop(ysorted, root, node_name, "res://assets/art/buildings/sp_b_citywall_tower.png", pos, Vector2(64, 30))


static func _add_wall_banners(ysorted: Node2D, root: Node, prefix: String, xs: Array[float], y: float) -> void:
	for idx: int in xs.size():
		MapBuilderHelper.add_prop(ysorted, root, "%s_%d" % [prefix, idx], "res://assets/art/props/gpt_city_banner.png", Vector2(xs[idx], y), Vector2.ZERO)


static func _add_garden_cluster(ysorted: Node2D, root: Node, prefix: String, positions: Array[Vector2]) -> void:
	var textures: Array[String] = [
		"res://assets/art/props/gpt_city_flower_p.png",
		"res://assets/art/props/gpt_city_flower_w.png",
		"res://assets/art/nature/bush_green.png",
		"res://assets/art/nature/bush_berry.png",
	]
	for idx: int in positions.size():
		var tex: String = textures[idx % textures.size()]
		MapBuilderHelper.add_prop(ysorted, root, "%s_%d" % [prefix, idx], tex, positions[idx], Vector2.ZERO)


static func _add_ground_prop(ysorted: Node2D, root: Node, node_name: String, tex_path: String, pos: Vector2) -> void:
	var spr: Sprite2D = Sprite2D.new()
	spr.name = node_name
	spr.texture = MapBuilderHelper.load_res(tex_path) as Texture2D
	spr.position = pos
	spr.z_index = -1
	ysorted.add_child(spr)
	spr.owner = root


static func _city_ground_kind(img: Image, x0: int, y0: int, cell_size: int) -> int:
	var color_sum: Vector3 = Vector3.ZERO
	var sample_count: int = 0
	var x_end: int = mini(x0 + cell_size, img.get_width())
	var y_end: int = mini(y0 + cell_size, img.get_height())
	for y: int in range(y0, y_end):
		for x: int in range(x0, x_end):
			var color: Color = img.get_pixel(x, y)
			color_sum += Vector3(color.r, color.g, color.b)
			sample_count += 1
	if sample_count == 0:
		return 0
	var mean: Vector3 = color_sum / float(sample_count) * 255.0
	var lightness: float = (mean.x + mean.y + mean.z) / 3.0
	var chroma: float = maxf(mean.x, maxf(mean.y, mean.z)) - minf(mean.x, minf(mean.y, mean.z))
	if chroma < 34.0 and lightness >= 156.0:
		return 2 # Ubin jalan terang.
	if chroma < 38.0 and lightness >= 126.0:
		return 1 # Paving latar untuk bangunan/trotoar.
	return 0 # Rumput, air, atau permukaan lain.


static func _is_city_curb_boundary(first: int, second: int) -> bool:
	# Setiap pergantian permukaan kota membutuhkan batu tepi: jalan terang
	# bertemu paving blok, serta kedua jenis paving bertemu taman/rumput.
	# Versi lama hanya menangani 1 <-> 2 sehingga curb menghilang di banyak
	# sisi kavling hijau dan berhenti sebelum sudut.
	return first != second and (first > 0 or second > 0)


static func _add_ground_aligned_curbs(root: Node, region_id: StringName) -> void:
	var rel_path: String = "res://assets/art/ground/gnd_%s_custom.png" % str(region_id)
	var img: Image = Image.load_from_file(ProjectSettings.globalize_path(rel_path))
	if img == null or img.is_empty():
		push_warning("Curb kota tidak dapat membaca tanah: %s" % rel_path)
		return

	var cell_size: int = 8
	var cols: int = ceili(float(img.get_width()) / float(cell_size))
	var rows: int = ceili(float(img.get_height()) / float(cell_size))
	var kinds: Array[int] = []
	kinds.resize(cols * rows)
	for row: int in rows:
		for col: int in cols:
			kinds[row * cols + col] = _city_ground_kind(img, col * cell_size, row * cell_size, cell_size)

	# Pasang curb pada semua pergantian permukaan kota. Ini menutup sisi taman
	# dan sudut kavling yang sebelumnya hilang karena hanya 1 <-> 2 diproses.
	var curb_segments: PackedVector2Array = PackedVector2Array()
	for row: int in range(1, rows):
		var run_start: int = -1
		for col: int in range(cols + 1):
			var is_boundary: bool = false
			if col < cols:
				var above: int = kinds[(row - 1) * cols + col]
				var below: int = kinds[row * cols + col]
				is_boundary = _is_city_curb_boundary(above, below)
			if is_boundary and run_start < 0:
				run_start = col
			elif not is_boundary and run_start >= 0:
				curb_segments.append(Vector2(run_start * cell_size, row * cell_size))
				curb_segments.append(Vector2(mini(col * cell_size, img.get_width()), row * cell_size))
				run_start = -1

	for col: int in range(1, cols):
		var run_start: int = -1
		for row: int in range(rows + 1):
			var is_boundary: bool = false
			if row < rows:
				var left: int = kinds[row * cols + col - 1]
				var right: int = kinds[row * cols + col]
				is_boundary = _is_city_curb_boundary(left, right)
			if is_boundary and run_start < 0:
				run_start = row
			elif not is_boundary and run_start >= 0:
				curb_segments.append(Vector2(col * cell_size, run_start * cell_size))
				curb_segments.append(Vector2(col * cell_size, mini(row * cell_size, img.get_height())))
				run_start = -1

	if curb_segments.is_empty():
		return
	var curb_layer: Node2D = Node2D.new()
	curb_layer.name = "CityCurbs"
	curb_layer.set_script(CITY_CURB_LAYER_SCRIPT)
	curb_layer.set("curb_segments", curb_segments)
	curb_layer.z_index = -7
	root.add_child(curb_layer)
	curb_layer.owner = root


static func _add_city_tree_grate(ysorted: Node2D, root: Node, node_name: String, pos: Vector2) -> void:
	var grate: Polygon2D = Polygon2D.new()
	grate.name = node_name + "Grate"
	grate.position = pos
	grate.polygon = PackedVector2Array([
		Vector2(-10, -5), Vector2(10, -5), Vector2(12, -3), Vector2(12, 3),
		Vector2(9, 5), Vector2(-9, 5), Vector2(-12, 3), Vector2(-12, -3),
	])
	grate.color = Color("65594b")
	grate.z_index = -3
	ysorted.add_child(grate)
	grate.owner = root

	var rim: Line2D = Line2D.new()
	rim.name = "Rim"
	rim.points = PackedVector2Array([
		Vector2(-10, -5), Vector2(10, -5), Vector2(12, -3), Vector2(12, 3),
		Vector2(9, 5), Vector2(-9, 5), Vector2(-12, 3), Vector2(-12, -3), Vector2(-10, -5),
	])
	rim.width = 2.0
	rim.default_color = Color("968a77")
	rim.antialiased = false
	grate.add_child(rim)
	rim.owner = root


static func _add_city_tree_row(
	ysorted: Node2D,
	root: Node,
	prefix: String,
	positions: Array[Vector2],
	is_young: bool = true
) -> void:
	for idx: int in positions.size():
		var pos: Vector2 = positions[idx]
		var tree_variant: String = "tall" if idx % 2 == 0 else "big"
		MapBuilderHelper.add_tree(ysorted, root, "%sTree_%d" % [prefix, idx], pos, tree_variant, is_young)


static func _add_modular_house(
	ysorted: Node2D,
	root: Node,
	node_name: String,
	pos: Vector2,
	cfg: Dictionary
) -> void:
	var ps: PackedScene = MapBuilderHelper.load_res("res://maps/buildings/modular_house.tscn") as PackedScene
	var inst: Node2D = ps.instantiate() as Node2D
	inst.name = node_name
	inst.position = pos
	for k: String in cfg.keys():
		inst.set(k, cfg[k])
	ysorted.add_child(inst)
	inst.owner = root


static func _add_horse_cart(ysorted: Node2D, root: Node, node_name: String, pos: Vector2, route: Array[Vector2]) -> void:
	var cart_node: Node2D = Node2D.new()
	cart_node.name = node_name
	cart_node.position = pos
	cart_node.set_script(MapBuilderHelper.load_res("res://systems/animals/horse_cart.gd"))
	cart_node.set("cart", "cart_covered")
	cart_node.set("driver", "villager_female")
	cart_node.set("initial_dir", Vector2(-1.0, 0.0))
	cart_node.set("initial_pose", "walk")
	cart_node.set("route_points", route)
	ysorted.add_child(cart_node)
	cart_node.owner = root


static func _city_prop_col(prop_id: String) -> Vector2:
	match prop_id:
		"wood_shed":
			return Vector2(36.0, 14.0)
		"handcart":
			return Vector2(34.0, 16.0)
		"hay_stack", "hay_bale":
			return Vector2(32.0, 12.0)
		"hitch_post", "feed_trough":
			return Vector2(34.0, 10.0)
		"meat_rack", "spice_shelf":
			return Vector2(30.0, 12.0)
		"flowerbox_pink", "flowerbox_white", "flowerbox_yellow", "herb_box":
			return Vector2(30.0, 10.0)
		"water_barrel", "sack_stack", "crate_closed", "crate_apples", "crate_veggies", "crate_empty", "crate_fruit_open":
			return Vector2(26.0, 12.0)
		"barrel", "chop_stump", "clay_pots", "broom_bucket", "fabric_bolts", "pottery_set", "linen_stack", "tray_fish", "tray_bread":
			return Vector2(22.0, 10.0)
		"stone_bollard":
			return Vector2(14.0, 10.0)
		"basket_bread", "basket_veg", "basket_empty", "sack_closed", "sack_grain", "bucket", "watering_can", "rope_coil":
			return Vector2(16.0, 8.0)
		_:
			return Vector2(20.0, 10.0)


static func _add_city_prop_batch(
	ysorted: Node2D,
	root: Node,
	prefix: String,
	items: Array[Array]
) -> void:
	for idx: int in items.size():
		var item: Array = items[idx]
		var prop_id: String = str(item[0])
		var pos: Vector2 = item[1] as Vector2
		var tex_path: String = "res://assets/art/props/city/city_%s.png" % prop_id
		var col_sz: Vector2 = _city_prop_col(prop_id)
		if item.size() >= 3:
			col_sz = item[2] as Vector2
		MapBuilderHelper.add_prop(ysorted, root, "%s_%d" % [prefix, idx], tex_path, pos, col_sz)


static func _build_kgate(ts: TileSet, buildings: Dictionary) -> void:
	var cols: int = 118
	var rows: int = 56
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("KGate", ts, cols, rows)
	var root: Node2D = m["root"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]

	MapBuilderHelper.build_ground_from_custom_png(
		m, &"kgate", &"city", true,
		[[Vector2(81, 55), Vector2(81, 44), 2.5]],
		[Rect2i(74, 44, 16, 12)]
	)
	_add_ground_aligned_curbs(root, &"kgate")

	# Tembok benteng selatan + gerbang utama + menara sudut & tembok samping
	_place_building(ysorted, root, buildings, "gatehouse", "Gatehouse", Vector2(1300, 700))
	_place_building(ysorted, root, buildings, "citywall_l", "CityWallL", Vector2(969, 696))
	_place_building(ysorted, root, buildings, "citywall_r", "CityWallR", Vector2(1630, 696))
	_add_wall_tower(ysorted, root, "GateWallTowerW", Vector2(724, 702))
	_add_wall_tower(ysorted, root, "GateWallTowerE", Vector2(1862, 702))
	_add_wall_run_v(ysorted, root, "GateWallSideW", 724.0, 24.0, 668.0)
	_add_wall_run_v(ysorted, root, "GateWallSideE", 1862.0, 24.0, 668.0)

	# Pohon hijau & cemara mengapit jalan masuk luar gerbang selatan
	for pp: Vector2 in [
		Vector2(1170, 795), Vector2(1110, 845), Vector2(1210, 860),
		Vector2(1430, 795), Vector2(1490, 845), Vector2(1390, 860),
		Vector2(1010, 815), Vector2(1590, 815),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "GatePine_%d_%d" % [int(pp.x), int(pp.y)], "res://assets/art/nature/tree_pine.png", pp, Vector2(20, 12))

	# === SISI BARAT DALAM GERBANG (3 baris rapi mengikuti blueprint!) ===
	# Baris Atas Barat (y=178): Townhouse luas kiri + gudang halaman tengah + 2 ruko berdempet kanan
	_place_building(ysorted, root, buildings, "wide_townhouse", "SouthRowW1", Vector2(848, 178))
	_place_building(ysorted, root, buildings, "garden_shed", "GateNWYardShed", Vector2(970, 146))
	_add_modular_house(ysorted, root, "SouthRowW2a", Vector2(1058, 178), {"base_variant": 5, "wing_mode": 0, "roof_color": 1, "awning_color": 1})
	_add_modular_house(ysorted, root, "SouthRowW2b", Vector2(1124, 178), {"base_variant": 6, "wing_mode": 0, "roof_color": 1, "awning_color": 4, "flip_h": true})
	# Baris Tengah Barat (y=342): Barak Bayaran + Tavern/Penginapan atap merah kanan
	_place_building(ysorted, root, buildings, "barak_bayaran", "BarakBayaran", Vector2(870, 342))
	_place_building(ysorted, root, buildings, "city_service_inn", "SouthTavern", Vector2(1065, 342))
	# Baris Bawah Barat (y=520..640): Bengkel kayu + Rumah sudut atap lumut + Air mancur kecil + Sumur + Bangku
	_place_building(ysorted, root, buildings, "city_service_carpenter", "SouthWorkshopW", Vector2(815, 515))
	_place_building(ysorted, root, buildings, "corner_l_house_flip", "SouthGuildHallW", Vector2(972, 545))
	_place_building(ysorted, root, buildings, "acad_fountain", "GateFountain", Vector2(1098, 455))
	_place_building(ysorted, root, buildings, "well", "GateWell", Vector2(1176, 442))
	MapBuilderHelper.add_prop(ysorted, root, "TavernTable1", "res://assets/art/props/bench.png", Vector2(930, 628), Vector2(36, 10))
	MapBuilderHelper.add_prop(ysorted, root, "TavernTable2", "res://assets/art/props/bench.png", Vector2(1015, 628), Vector2(36, 10))
	MapBuilderHelper.add_prop(ysorted, root, "SouthWoodW", "res://assets/art/props/prop_woodpile.png", Vector2(785, 565), Vector2(40, 14))
	MapBuilderHelper.add_prop(ysorted, root, "SouthCratesW", "res://assets/art/buildings/sp_b_acad_crates.png", Vector2(955, 188), Vector2(36, 14))

	# === SISI TIMUR DALAM GERBANG (3 baris rapi mengikuti blueprint!) ===
	# Baris Atas Timur (y=178): 2 rumah biru berdempet kiri + Rumah sudut atap lumut & meja luar kanan
	_add_modular_house(ysorted, root, "SouthRowE1a", Vector2(1465, 178), {"base_variant": 6, "wing_mode": 0, "roof_color": 2, "awning_color": 2})
	_add_modular_house(ysorted, root, "SouthRowE1b", Vector2(1532, 178), {"base_variant": 7, "wing_mode": 0, "roof_color": 2, "awning_color": 3, "flip_h": true})
	_place_building(ysorted, root, buildings, "corner_l_house", "SouthRowE2", Vector2(1725, 178))
	MapBuilderHelper.add_prop(ysorted, root, "TavernTable3", "res://assets/art/props/prop_outdoor_table.png", Vector2(1690, 212), Vector2(34, 16))
	MapBuilderHelper.add_prop(ysorted, root, "RestTableE2", "res://assets/art/props/prop_outdoor_table.png", Vector2(1760, 212), Vector2(34, 16))
	# Kompleks Pos Kafilah & Stasiun Angkutan 4-Layer + Kandang Kuda Terbuka di sisi tenggara gerbang
	var caravan_node: Node2D = LAYERED_CARAVAN_STATION_SCENE.instantiate() as Node2D
	caravan_node.name = "CaravanStation"
	caravan_node.position = Vector2(1668, 562)
	ysorted.add_child(caravan_node)
	caravan_node.owner = root

	# Pohon hijau & bunga di kantong taman dalam gerbang (0 di atas jalan!)
	for gt: Array in [
		[Vector2(772, 265), "big", true], [Vector2(1176, 175), "tall", true],
		[Vector2(1176, 335), "big", true], [Vector2(1148, 525), "tall", true],
		[Vector2(822, 636), "big", true], [Vector2(1418, 175), "tall", true],
	]:
		MapBuilderHelper.add_tree(ysorted, root, "GateDecoTree_%d_%d" % [int((gt[0] as Vector2).x), int((gt[0] as Vector2).y)], gt[0], gt[1], gt[2])
	_add_garden_cluster(ysorted, root, "GateParkDeco", [
		Vector2(1226, 405), Vector2(1374, 405), Vector2(1226, 565), Vector2(1374, 565),
		Vector2(1148, 505), Vector2(785, 662), Vector2(1430, 662),
	])
	_add_wall_banners(ysorted, root, "GateWallBan", [840.0, 1060.0, 1520.0, 1740.0], 710.0)
	_add_horse_cart(ysorted, root, "CityHorseCart", Vector2(1668, 572), [Vector2(1668, 572), Vector2(1460, 572), Vector2(1780, 572)])

	# Halaman Garnisun Barat (luar tembok barat, terhubung lewat celah tembok y=330..450)
	_place_building(ysorted, root, buildings, "gar_hall", "GarHall", Vector2(380, 222))
	_place_building(ysorted, root, buildings, "gar_barracks", "GarBarracksW", Vector2(150, 342))
	_place_building(ysorted, root, buildings, "gar_barracks2", "GarBarracksE", Vector2(580, 342))
	_place_building(ysorted, root, buildings, "camp_tent", "GarRestTentW", Vector2(170, 720))
	_place_building(ysorted, root, buildings, "camp_tent", "GarRestTentE", Vector2(570, 720))

	MapBuilderHelper.add_prop(ysorted, root, "GarDummyW", "res://assets/art/buildings/sp_b_gar_dummy.png", Vector2(285, 470), Vector2(18, 10))
	MapBuilderHelper.add_prop(ysorted, root, "GarDummyE", "res://assets/art/buildings/sp_b_gar_dummy.png", Vector2(475, 470), Vector2(18, 10))
	MapBuilderHelper.add_prop(ysorted, root, "GarBag", "res://assets/art/buildings/sp_b_gar_bag.png", Vector2(272, 590), Vector2(16, 10))
	MapBuilderHelper.add_prop(ysorted, root, "GarShields", "res://assets/art/buildings/sp_b_gar_shields.png", Vector2(488, 592), Vector2(18, 10))
	MapBuilderHelper.add_prop(ysorted, root, "GarTarget1", "res://assets/art/buildings/sp_b_gar_target.png", Vector2(320, 650), Vector2(20, 12))
	MapBuilderHelper.add_prop(ysorted, root, "GarTarget2", "res://assets/art/buildings/sp_b_gar_target2.png", Vector2(380, 650), Vector2(20, 12))
	MapBuilderHelper.add_prop(ysorted, root, "GarTarget3", "res://assets/art/buildings/sp_b_gar_target3.png", Vector2(440, 650), Vector2(20, 12))
	MapBuilderHelper.add_prop(ysorted, root, "GarSupply", "res://assets/art/buildings/sp_b_gar_supply.png", Vector2(150, 180), Vector2(54, 24))
	MapBuilderHelper.add_prop(ysorted, root, "GarRack", "res://assets/art/buildings/sp_b_gar_rack.png", Vector2(580, 700), Vector2(52, 20))
	MapBuilderHelper.add_prop(ysorted, root, "GarHay", "res://assets/art/buildings/sp_b_gar_hayrack.png", Vector2(170, 780), Vector2(60, 20))
	MapBuilderHelper.add_prop(ysorted, root, "GarBarricade", "res://assets/art/buildings/sp_b_gar_barricade.png", Vector2(580, 780), Vector2(60, 20))

	# Pengisi kavling kosong Garnisun & halaman rumah Gerbang Kota (gudang logistik, sumur, klaster pekarangan)
	_place_building(ysorted, root, buildings, "garden_shed", "GarArmoryShed", Vector2(178, 520))
	_place_building(ysorted, root, buildings, "covered_well", "GarCourtyardWell", Vector2(618, 495))
	MapBuilderHelper.add_prop(ysorted, root, "GarCampTable1", "res://assets/art/props/prop_outdoor_table.png", Vector2(342, 728), Vector2(34, 16))
	MapBuilderHelper.add_prop(ysorted, root, "GarCampTable2", "res://assets/art/props/prop_outdoor_table.png", Vector2(414, 728), Vector2(34, 16))
	_add_city_prop_batch(ysorted, root, "GateCityProp", [
		# Garnisun Barat (gudang senjata, sumur, perkemahan & tepi halaman latih)
		["wood_shed", Vector2(114, 514)],
		["chop_stump", Vector2(118, 550)],
		["barrel", Vector2(236, 516)],
		["crate_closed", Vector2(238, 550)],
		["water_barrel", Vector2(564, 502)],
		["feed_trough", Vector2(624, 536)],
		["hay_stack", Vector2(656, 498)],
		["hitch_post", Vector2(552, 540)],
		["barrel", Vector2(296, 728)],
		["sack_stack", Vector2(462, 728)],
		["wood_shed", Vector2(378, 764)],
		["crate_closed", Vector2(562, 412)],
		["barrel", Vector2(600, 414)],
		["rope_coil", Vector2(636, 416)],
		# Kota Gerbang Barat (sekitar rumah NW, barak bayaran, tavern & bengkel kayu)
		["water_barrel", Vector2(912, 190)],
		["flowerbox_pink", Vector2(782, 186)],
		["flowerbox_white", Vector2(1162, 186)],
		["wood_shed", Vector2(952, 316)],
		["chop_stump", Vector2(956, 350)],
		["water_barrel", Vector2(926, 352)],
		["hay_stack", Vector2(786, 312)],
		["barrel", Vector2(784, 348)],
		["crate_closed", Vector2(816, 350)],
		["flowerbox_yellow", Vector2(1152, 348)],
		["barrel", Vector2(1144, 316)],
		["handcart", Vector2(854, 558)],
		["sack_stack", Vector2(894, 578)],
		["hay_stack", Vector2(776, 528)],
		["water_barrel", Vector2(818, 566)],
		# Kota Gerbang Timur (sekitar rumah NE, pelataran Pos Kafilah & jalan utama)
		["flowerbox_white", Vector2(1576, 184)],
		["water_barrel", Vector2(1644, 188)],
		["wood_shed", Vector2(1642, 148)],
		["hitch_post", Vector2(1476, 464)],
		["feed_trough", Vector2(1856, 464)],
		["hay_bale", Vector2(1856, 524)],
		["barrel", Vector2(1478, 504)],
		["stone_bollard", Vector2(1240, 200)],
		["stone_bollard", Vector2(1360, 200)],
		["stone_bollard", Vector2(1240, 350)],
		["stone_bollard", Vector2(1360, 350)],
		["stone_bollard", Vector2(1240, 535)],
		["stone_bollard", Vector2(1360, 535)],
	])

	# Lampu, spanduk & properti jalan raya utama (x=1225..1375)
	for ly: float in [180.0, 360.0, 540.0, 745.0]:
		MapBuilderHelper.add_prop(ysorted, root, "GateLampL_%d" % int(ly), "res://assets/art/props/gpt_city_lamp.png", Vector2(1228, ly), Vector2(10, 8))
		MapBuilderHelper.add_prop(ysorted, root, "GateLampR_%d" % int(ly), "res://assets/art/props/gpt_city_lamp.png", Vector2(1372, ly), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "GateBannerL", "res://assets/art/props/gpt_city_banner.png", Vector2(1258, 600), Vector2.ZERO)
	MapBuilderHelper.add_prop(ysorted, root, "GateBannerR", "res://assets/art/props/gpt_city_banner.png", Vector2(1342, 600), Vector2.ZERO)
	MapBuilderHelper.add_prop(ysorted, root, "GateBannerSmL", "res://assets/art/props/gpt_city_banner_sm.png", Vector2(1196, 742), Vector2(10, 6))
	MapBuilderHelper.add_prop(ysorted, root, "GateBannerSmR", "res://assets/art/props/gpt_city_banner_sm.png", Vector2(1404, 742), Vector2(10, 6))
	MapBuilderHelper.add_prop(ysorted, root, "GateBoard", "res://assets/art/props/gpt_city_board.png", Vector2(1188, 612), Vector2(28, 12))
	MapBuilderHelper.add_prop(ysorted, root, "GateFlowerW", "res://assets/art/props/gpt_city_flower_w.png", Vector2(1248, 760), Vector2.ZERO)
	MapBuilderHelper.add_prop(ysorted, root, "GateFlowerP", "res://assets/art/props/gpt_city_flower_p.png", Vector2(1352, 760), Vector2.ZERO)
	for bp: Vector2 in [
		Vector2(1228, 552), Vector2(1372, 552), Vector2(1228, 588), Vector2(1372, 588),
		Vector2(1228, 692), Vector2(1372, 692), Vector2(1228, 728), Vector2(1372, 728),
	]:
		MapBuilderHelper.add_nature_prop(ysorted, root, "GateBush_%d_%d" % [int(bp.x), int(bp.y)], "bush_flower", bp)

	MapBuilderHelper.add_chest(ysorted, root, "KGateChest1", &"kgate_c1", &"hi_potion", 1, 70, Vector2(1514, 468))

	MapBuilderHelper.add_npc(ysorted, root, "KaptenBratasena", "npc_bratasena", "res://assets/art/npc/npc_sheet_gk1.png", "res://data/dialogues/bratasena_greet.tres", Vector2(410, 265), "down")
	MapBuilderHelper.add_npc(ysorted, root, "PrajuritAnggara", "npc_anggara", "res://assets/art/npc/npc_mc_gk2.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(330, 500), "down", 16.0)
	MapBuilderHelper.add_npc(ysorted, root, "PemanahRaka", "npc_raka_archer", "res://assets/art/npc/npc_sheet_gk3.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(380, 590), "down")
	MapBuilderHelper.add_npc(ysorted, root, "PakSardi", "npc_sardi", "res://assets/art/npc/npc_mc_gk4.png", "res://data/dialogues/citizen_greet.tres", Vector2(1470, 640), "down")
	var merc_items: Array[StringName] = [&"hi_potion", &"ether", &"iron_spear", &"battle_axe"]
	MapBuilderHelper.add_npc(ysorted, root, "PerekrutBayaran", "npc_merc", "res://assets/art/npc/npc_sheet_merc1.png", "res://data/dialogues/merc_greet.tres", Vector2(1140, 410), "down", 0.0, &"mercenary_bounty", "ui_shop_bounty", merc_items)
	MapBuilderHelper.add_npc(ysorted, root, "BudiKurir", "npc_courier", "res://assets/art/npc/npc_sheet_courier.png", "res://data/dialogues/courier_greet.tres", Vector2(1130, 590), "down", 12.0)
	MapBuilderHelper.add_npc(ysorted, root, "PenjagaGerbangL", "npc_guard_name", "res://assets/art/npc/npc_mc_guard_spear.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(1256, 742), "down")
	MapBuilderHelper.add_npc(ysorted, root, "PenjagaGerbangR", "npc_guard_name", "res://assets/art/npc/npc_mc_guard_spear.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(1344, 742), "down")
	# NPC ambient membuat garnisun, jalur pendatang, dan pangkalan kereta aktif.
	MapBuilderHelper.add_npc(ysorted, root, "PrajuritLatihan", "npc_guard_name", "res://assets/art/npc/npc_mc_guard.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(430, 470), "left", 10.0)
	MapBuilderHelper.add_npc(ysorted, root, "WargaGerbang", "npc_citizen", "res://assets/art/npc/npc_mc_pm2.png", "res://data/dialogues/citizen_greet.tres", Vector2(1030, 610), "right", 14.0)
	MapBuilderHelper.add_npc(ysorted, root, "KusirGerbang", "npc_citizen", "res://assets/art/npc/npc_mc_darma.png", "res://data/dialogues/citizen_greet.tres", Vector2(1580, 610), "left", 8.0)
	MapBuilderHelper.add_npc(ysorted, root, "PenjagaTembokBarat", "npc_guard_name", "res://assets/art/npc/npc_mc_guard_spear.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(850, 625), "down")

	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(1300, 740))
	MapBuilderHelper.add_spawn(spawns, root, "FromRoad", &"from_road", Vector2(1300, 825))
	MapBuilderHelper.add_spawn(spawns, root, "FromKPasar", &"from_kpasar", Vector2(1300, 62))
	MapBuilderHelper.add_spawn(spawns, root, "FromGarrison", &"from_garrison", Vector2(380, 254))
	MapBuilderHelper.add_portal(root, "ToRoad", Vector2(1300, 882), "res://maps/road.tscn", &"from_kgate")
	MapBuilderHelper.add_portal(root, "ToKPasar", Vector2(1300, 14), "res://maps/kpasar.tscn", &"from_kgate")
	MapBuilderHelper.add_portal(root, "DoorGarrison", Vector2(380, 226), "res://maps/interiors/garnisun_hall.tscn", &"default", Vector2(30, 14))

	MapBuilderHelper.add_open_tree_border(ysorted, root, &"kgate", 1888, 896, 120, "big", "tall", [Rect2(680, 600, 1200, 160)])
	MapBuilderHelper.populate_nature_and_deco(m, &"kgate", &"city", [Vector2(1205, 550), Vector2(1300, 740)], [Rect2(90, 120, 620, 690), Rect2(740, 80, 1110, 600)])
	MapBuilderHelper.add_open_borders(root, &"kgate")
	MapBuilderHelper.save_scene(root, "res://maps/kgate.tscn")


static func _build_kpasar(ts: TileSet, buildings: Dictionary) -> void:
	var cols: int = 100
	var rows: int = 75
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("KPasar", ts, cols, rows)
	var root: Node2D = m["root"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]

	MapBuilderHelper.build_ground_from_custom_png(m, &"kpasar", &"city", true)
	_add_ground_aligned_curbs(root, &"kpasar")

	# Hiasan pohon hijau rimbun di jalur rumput boulevard, 4 lengkung hijau bundaran,
	# dan sabuk hijau pinggiran luar (100% mengikuti blueprint, 0 pohon di atas jalan).
	var kpasar_ground: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/art/ground/gnd_kpasar_custom.png"))
	var kpasar_deco_trees: Array[Array] = [
		# Sabuk rumput utara (mengapit tembok/gerbang utara)
		[Vector2(170, 36), "big", false],
		[Vector2(330, 38), "tall", false],
		[Vector2(490, 36), "big", true],
		[Vector2(630, 38), "tall", false],
		[Vector2(970, 38), "tall", false],
		[Vector2(1110, 36), "big", true],
		[Vector2(1270, 38), "tall", false],
		[Vector2(1430, 36), "big", false],
		# Jalur rumput median kiri & kanan jalan utama Utara-Selatan (x=716 & x=884)
		[Vector2(716, 175), "tall", true],
		[Vector2(716, 365), "tall", true],
		[Vector2(716, 840), "tall", true],
		[Vector2(716, 1025), "tall", true],
		[Vector2(884, 175), "tall", true],
		[Vector2(884, 365), "tall", true],
		[Vector2(884, 840), "tall", true],
		[Vector2(884, 1025), "tall", true],
		# 4 lengkung rumput hijau mengapit bundaran air mancur pusat (seperti blueprint!)
		[Vector2(636, 470), "big", true],
		[Vector2(964, 470), "big", true],
		[Vector2(636, 750), "big", true],
		[Vector2(964, 750), "big", true],
		# Jalur rumput median atas & bawah jalan utama Timur-Barat (y=538 & y=682)
		[Vector2(140, 538), "big", true],
		[Vector2(245, 538), "tall", true],
		[Vector2(420, 538), "tall", true],
		[Vector2(535, 538), "big", true],
		[Vector2(1065, 538), "big", true],
		[Vector2(1180, 538), "tall", true],
		[Vector2(1355, 538), "tall", true],
		[Vector2(1460, 538), "big", true],
		[Vector2(140, 682), "tall", true],
		[Vector2(245, 682), "big", true],
		[Vector2(420, 682), "big", true],
		[Vector2(535, 682), "tall", true],
		[Vector2(1065, 682), "tall", true],
		[Vector2(1180, 682), "big", true],
		[Vector2(1355, 682), "big", true],
		[Vector2(1460, 682), "tall", true],
		# Sabuk rumput sisi Barat, Timur, & Selatan luar
		[Vector2(30, 260), "tall", false],
		[Vector2(30, 420), "big", true],
		[Vector2(30, 790), "big", true],
		[Vector2(30, 960), "tall", false],
		[Vector2(1570, 260), "tall", false],
		[Vector2(1570, 420), "big", true],
		[Vector2(1570, 790), "big", true],
		[Vector2(1570, 960), "tall", false],
		[Vector2(380, 1170), "big", true],
		[Vector2(620, 1170), "tall", true],
		[Vector2(980, 1170), "tall", true],
		[Vector2(1220, 1170), "big", true],
	]
	for idx: int in kpasar_deco_trees.size():
		var td: Array = kpasar_deco_trees[idx]
		var pos: Vector2 = td[0] as Vector2
		var on_road: bool = false
		if kpasar_ground != null and not kpasar_ground.is_empty():
			for dy: int in [-12, 0, 12]:
				for dx: int in [-12, 0, 12]:
					var sx: int = clampi(int(pos.x) + dx, 0, kpasar_ground.get_width() - 8)
					var sy: int = clampi(int(pos.y) + dy, 0, kpasar_ground.get_height() - 8)
					if _city_ground_kind(kpasar_ground, sx, sy, 8) == 2:
						on_road = true
						break
				if on_road:
					break
		if not on_road:
			MapBuilderHelper.add_tree(ysorted, root, "PasarDecoTree_%d" % idx, pos, str(td[1]), bool(td[2]))

	# Alun-Alun Tengah: Monumen Patung Pendiri Akademi Lumina tepat di pusat bundaran (800, 610)
	_place_building(ysorted, root, buildings, "city_founder_statue", "PasarFounderStatue", Vector2(800, 672))

	# Sambungan sudut tembok benteng dalam (menyatukan kbawah/kpermukiman/kakademi/kgate tanpa celah)
	_add_wall_run_h(ysorted, root, "PasarCornerNW", 24.0, 120.0, 184.0)
	_add_wall_run_v(ysorted, root, "PasarCornerNW", 120.0, 24.0, 168.0)
	_add_wall_tower(ysorted, root, "PasarTowerNW", Vector2(120, 184))
	_add_wall_run_h(ysorted, root, "PasarCornerNE", 1480.0, 1576.0, 184.0)
	_add_wall_run_v(ysorted, root, "PasarCornerNE", 1480.0, 24.0, 168.0)
	_add_wall_tower(ysorted, root, "PasarTowerNE", Vector2(1480, 184))
	_add_wall_run_h(ysorted, root, "PasarCornerSW", 24.0, 224.0, 1096.0)
	_add_wall_run_v(ysorted, root, "PasarCornerSW", 224.0, 1112.0, 1188.0)
	_add_wall_tower(ysorted, root, "PasarTowerSW", Vector2(224, 1096))
	_add_wall_run_h(ysorted, root, "PasarCornerSE", 1362.0, 1576.0, 1096.0)
	_add_wall_run_v(ysorted, root, "PasarCornerSE", 1362.0, 1112.0, 1188.0)
	_add_wall_tower(ysorted, root, "PasarTowerSE", Vector2(1362, 1096))

	# Kios pasar arsitektural 4-layer di 4 kavling alun-alun terdalam (NW-5, NE-4, SW-2, SE-1)
	for st: Array in KPASAR_STALL_SPECS:
		_place_building(ysorted, root, buildings, st[0], st[1], st[2])

	# Sub-parcel kavling kotak rapi (seperti blueprint): tiap sub-parcel terisi 2-3 ruko/rumah
	# kota berdempet rapat yang pas di dalam blok paving gelap tanpa melanggar jalan kecil.
	var mod_pasar: Array[Array] = [
		# --- KUADRAN NW ---
		# NW-1 (104..294, y=268): 3 ruko berdempet
		["PasarNW1_a", Vector2(138, 268), {"base_variant": 5, "wing_mode": 0, "roof_color": 1, "awning_color": 1}],
		["PasarNW1_b", Vector2(200, 268), {"base_variant": 6, "wing_mode": 0, "roof_color": 2, "awning_color": 2}],
		["PasarNW1_c", Vector2(262, 268), {"base_variant": 8, "wing_mode": 0, "roof_color": 4, "awning_color": 3}],
		# NW-2 (344..520, y=268): Penginapan (PasarInnBldg di bawah)
		# NW-3 (566..694, y=268): 2 ruko berdempet
		["PasarNW3_a", Vector2(600, 268), {"base_variant": 7, "wing_mode": 0, "roof_color": 3, "awning_color": 4}],
		["PasarNW3_b", Vector2(662, 268), {"base_variant": 5, "wing_mode": 0, "roof_color": 1, "awning_color": 2, "flip_h": true}],
		# NW-4 (104..294, y=495): 3 ruko berdempet
		["PasarNW4_a", Vector2(138, 495), {"base_variant": 6, "wing_mode": 0, "roof_color": 3, "awning_color": 5}],
		["PasarNW4_b", Vector2(202, 495), {"base_variant": 7, "wing_mode": 0, "roof_color": 1, "awning_color": 1, "shop_sign": 3}],
		["PasarNW4_c", Vector2(264, 495), {"base_variant": 9, "wing_mode": 0, "roof_color": 2, "awning_color": 4}],
		# --- KUADRAN NE ---
		# NE-1 (906..1034, y=268): 2 ruko berdempet
		["PasarNE1_a", Vector2(938, 268), {"base_variant": 5, "wing_mode": 0, "roof_color": 2, "awning_color": 2}],
		["PasarNE1_b", Vector2(1000, 268), {"base_variant": 7, "wing_mode": 0, "roof_color": 1, "awning_color": 3, "flip_h": true}],
		# NE-2 (1080..1256, y=268): Toko Roti (PasarBakery di bawah)
		# NE-3 (1306..1496, y=268): 3 ruko berdempet
		["PasarNE3_a", Vector2(1340, 268), {"base_variant": 8, "wing_mode": 0, "roof_color": 4, "awning_color": 1}],
		["PasarNE3_b", Vector2(1402, 268), {"base_variant": 6, "wing_mode": 0, "roof_color": 2, "awning_color": 5, "shop_sign": 2}],
		["PasarNE3_c", Vector2(1464, 268), {"base_variant": 5, "wing_mode": 0, "roof_color": 1, "awning_color": 2}],
		# NE-5 (1306..1496, y=495): 3 ruko berdempet
		["PasarNE5_a", Vector2(1340, 495), {"base_variant": 9, "wing_mode": 0, "roof_color": 1, "awning_color": 4}],
		["PasarNE5_b", Vector2(1398, 495), {"base_variant": 7, "wing_mode": 0, "roof_color": 3, "awning_color": 2}],
		["PasarNE5_c", Vector2(1462, 495), {"base_variant": 6, "wing_mode": 0, "roof_color": 2, "awning_color": 1, "flip_h": true}],
		# --- KUADRAN SW ---
		# SW-1 (104..282, y=876): 3 ruko berdempet
		["PasarSW1_a", Vector2(136, 876), {"base_variant": 5, "wing_mode": 0, "roof_color": 3, "awning_color": 2}],
		["PasarSW1_b", Vector2(194, 876), {"base_variant": 8, "wing_mode": 0, "roof_color": 1, "awning_color": 4, "shop_sign": 1}],
		["PasarSW1_c", Vector2(252, 876), {"base_variant": 9, "wing_mode": 0, "roof_color": 4, "awning_color": 1}],
		# SW-3 (104..282, y=1100): 3 ruko berdempet
		["PasarSW3_a", Vector2(136, 1100), {"base_variant": 6, "wing_mode": 0, "roof_color": 1, "awning_color": 5}],
		["PasarSW3_b", Vector2(196, 1100), {"base_variant": 5, "wing_mode": 0, "roof_color": 2, "awning_color": 2}],
		["PasarSW3_c", Vector2(252, 1100), {"base_variant": 9, "wing_mode": 0, "roof_color": 4, "awning_color": 3}],
		# SW-4 (332..508, y=1100): Apotek (PasarApothecary di bawah)
		# SW-5 (554..694, y=1100): 2 ruko berdempet
		["PasarSW5_a", Vector2(592, 1100), {"base_variant": 7, "wing_mode": 0, "roof_color": 2, "awning_color": 1}],
		["PasarSW5_b", Vector2(656, 1100), {"base_variant": 8, "wing_mode": 0, "roof_color": 1, "awning_color": 4, "flip_h": true}],
		# --- KUADRAN SE ---
		# SE-2 (1318..1496, y=876): 3 ruko berdempet
		["PasarSE2_a", Vector2(1348, 876), {"base_variant": 9, "wing_mode": 0, "roof_color": 2, "awning_color": 3}],
		["PasarSE2_b", Vector2(1404, 876), {"base_variant": 8, "wing_mode": 0, "roof_color": 1, "awning_color": 2, "shop_sign": 4}],
		["PasarSE2_c", Vector2(1464, 876), {"base_variant": 5, "wing_mode": 0, "roof_color": 3, "awning_color": 4}],
		# SE-3 (906..1046, y=1100): 2 ruko berdempet
		["PasarSE3_a", Vector2(944, 1100), {"base_variant": 8, "wing_mode": 0, "roof_color": 1, "awning_color": 2}],
		["PasarSE3_b", Vector2(1008, 1100), {"base_variant": 7, "wing_mode": 0, "roof_color": 2, "awning_color": 5, "flip_h": true}],
		# SE-4 (1092..1268, y=1100): Toko Kota (PasarShop di bawah)
		# SE-5 (1318..1496, y=1100): 3 ruko berdempet
		["PasarSE5_a", Vector2(1348, 1100), {"base_variant": 9, "wing_mode": 0, "roof_color": 4, "awning_color": 1}],
		["PasarSE5_b", Vector2(1404, 1100), {"base_variant": 5, "wing_mode": 0, "roof_color": 1, "awning_color": 2}],
		["PasarSE5_c", Vector2(1464, 1100), {"base_variant": 6, "wing_mode": 0, "roof_color": 3, "awning_color": 3, "flip_h": true}],
	]
	for mp: Array in mod_pasar:
		_add_modular_house(ysorted, root, mp[0], mp[1], mp[2])
	_place_building(ysorted, root, buildings, "city_service_inn", "PasarInnBldg", Vector2(432, 268))
	_place_building(ysorted, root, buildings, "city_service_bakery", "PasarBakery", Vector2(1168, 268))
	_place_building(ysorted, root, buildings, "city_service_apothecary", "PasarApothecary", Vector2(420, 1100))
	_place_building(ysorted, root, buildings, "city_basic_shop", "PasarShop", Vector2(1180, 1100))

	# Pendopo pasar 4-layer, meja kafe berbangku, & vignette properti pasar organik
	add_kpasar_pavilions_and_props(ysorted, root, buildings)

	# Properti mikro alun-alun & jalan pasar (pot tanaman, bunga, lampu)
	for pl: Vector2 in [
		Vector2(695, 475), Vector2(905, 475), Vector2(695, 765), Vector2(905, 765),
		Vector2(305, 550), Vector2(1295, 550), Vector2(305, 705), Vector2(1295, 705),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "Planter_%d_%d" % [int(pl.x), int(pl.y)], "res://assets/art/props/planter.png", pl, Vector2(20, 10))
	_add_garden_cluster(ysorted, root, "PasarFlower", [
		Vector2(732, 514), Vector2(868, 514), Vector2(732, 704), Vector2(868, 704),
		Vector2(675, 165), Vector2(925, 165), Vector2(700, 1075), Vector2(900, 1075),
	])

	# Lampu jalan, bangku taman & spanduk merah di sepanjang jalan utama + alun-alun
	for lp: Vector2 in [
		Vector2(695, 535), Vector2(905, 535), Vector2(695, 705), Vector2(905, 705),
		Vector2(720, 220), Vector2(880, 220), Vector2(720, 960), Vector2(880, 960),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "Lamp_%d_%d" % [int(lp.x), int(lp.y)], "res://assets/art/props/gpt_city_lamp2.png", lp, Vector2(10, 8))
	for bp: Vector2 in KPASAR_BANNER_POSITIONS:
		MapBuilderHelper.add_prop(ysorted, root, "Banner_%d_%d" % [int(bp.x), int(bp.y)], "res://assets/art/props/gpt_city_banner_sm.png", bp, Vector2(10, 6))
	for hp: Vector2 in [
		Vector2(220, 564), Vector2(340, 564), Vector2(460, 564),
		Vector2(1140, 564), Vector2(1260, 564), Vector2(1380, 564),
		Vector2(220, 676), Vector2(340, 676), Vector2(460, 676),
		Vector2(1140, 676), Vector2(1260, 676), Vector2(1380, 676),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "PasarHedge_%d_%d" % [int(hp.x), int(hp.y)], "res://assets/art/props/acad_hedge_h.png", hp, Vector2(56, 14))
	for bp: Vector2 in [
		Vector2(710, 540), Vector2(890, 540), Vector2(710, 700), Vector2(890, 700),
	]:
		MapBuilderHelper.add_nature_prop(ysorted, root, "PasarBush_%d_%d" % [int(bp.x), int(bp.y)], "bush_flower", bp)

	MapBuilderHelper.add_chest(ysorted, root, "KPasarChest1", &"kpasar_c1", &"ether", 2, 90, Vector2(620, 1020))

	var city_market_items: Array[StringName] = [&"potion", &"hi_potion", &"ether", &"grilled_fish", &"shard"]
	var city_smith_items: Array[StringName] = [&"steel_sword", &"crystal_sword", &"iron_spear", &"battle_axe", &"iron_chainmail", &"stone_armor"]
	MapBuilderHelper.add_npc(ysorted, root, "PedagangKota", "npc_city_merchant", "res://assets/art/npc/npc_sheet_ps1.png", "res://data/dialogues/city_market_greet.tres", Vector2(655, 520), "down", 0.0, &"city_market", "ui_shop_city_market", city_market_items)
	MapBuilderHelper.add_npc(ysorted, root, "PandaiBesiKota", "npc_city_smith", "res://assets/art/npc/npc_sheet_smith.png", "res://data/dialogues/city_smith_greet.tres", Vector2(945, 520), "down", 0.0, &"city_smith", "ui_shop_city_smith", city_smith_items)
	var auction_items: Array[StringName] = [&"shard", &"hi_potion", &"crystal_sword", &"stone_armor"]
	MapBuilderHelper.add_npc(ysorted, root, "JuruLelangBastian", "npc_bastian", "res://assets/art/npc/npc_mc_elder.png", "res://data/dialogues/bastian_greet.tres", Vector2(740, 355), "down", 0.0, &"city_auction", "ui_shop_auction", auction_items)
	MapBuilderHelper.add_npc(ysorted, root, "WargaPasar", "npc_citizen", "res://assets/art/npc/npc_sheet_ps2.png", "res://data/dialogues/citizen_greet.tres", Vector2(620, 680), "down", 18.0)
	MapBuilderHelper.add_npc(ysorted, root, "PenjagaPasar", "npc_guard_name", "res://assets/art/npc/npc_mc_guard_spear.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(1310, 610), "left")
	MapBuilderHelper.add_npc(ysorted, root, "PembeliPasarBarat", "npc_citizen", "res://assets/art/npc/npc_mc_girl.png", "res://data/dialogues/citizen_greet.tres", Vector2(520, 620), "right", 16.0)
	MapBuilderHelper.add_npc(ysorted, root, "PembeliPasarTimur", "npc_citizen", "res://assets/art/npc/npc_mc_pm2.png", "res://data/dialogues/citizen_greet.tres", Vector2(1080, 620), "left", 16.0)
	MapBuilderHelper.add_npc(ysorted, root, "PedagangSayurPasar", "npc_city_merchant", "res://assets/art/npc/npc_mc_ps1.png", "res://data/dialogues/city_market_greet.tres", Vector2(506, 770), "down")
	MapBuilderHelper.add_npc(ysorted, root, "PenyapuPasar", "npc_citizen", "res://assets/art/npc/npc_mc_farmer.png", "res://data/dialogues/citizen_greet.tres", Vector2(820, 850), "down", 10.0)
	MapBuilderHelper.add_npc(ysorted, root, "KurirPasar", "npc_citizen", "res://assets/art/npc/npc_mc_courier.png", "res://data/dialogues/citizen_greet.tres", Vector2(800, 280), "down", 20.0)

	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(800, 730))
	MapBuilderHelper.add_spawn(spawns, root, "FromKGate", &"from_kgate", Vector2(800, 1138))
	MapBuilderHelper.add_spawn(spawns, root, "FromKAkademi", &"from_kakademi", Vector2(800, 140))
	MapBuilderHelper.add_spawn(spawns, root, "FromKBawah", &"from_kbawah", Vector2(62, 620))
	MapBuilderHelper.add_spawn(spawns, root, "FromKPermukiman", &"from_kpermukiman", Vector2(1538, 620))
	MapBuilderHelper.add_spawn(spawns, root, "FromKInn", &"from_kinn", Vector2(432, 300))

	MapBuilderHelper.add_portal(root, "ToKGate", Vector2(800, 1186), "res://maps/kgate.tscn", &"from_kpasar")
	MapBuilderHelper.add_portal(root, "ToKAkademi", Vector2(800, 14), "res://maps/kakademi.tscn", &"from_kpasar")
	MapBuilderHelper.add_portal(root, "ToKBawah", Vector2(14, 620), "res://maps/kbawah.tscn", &"from_kpasar", Vector2(22, 60))
	MapBuilderHelper.add_portal(root, "ToKPermukiman", Vector2(1586, 620), "res://maps/kpermukiman.tscn", &"from_kpasar", Vector2(22, 60))
	MapBuilderHelper.add_portal(root, "DoorKInn", Vector2(432, 272), "res://maps/interiors/kinn.tscn", &"default", Vector2(28, 16))

	MapBuilderHelper.add_open_tree_border(ysorted, root, &"kpasar", 1600, 1200, 130, "big", "tall")
	MapBuilderHelper.populate_nature_and_deco(m, &"kpasar", &"city", [Vector2(800, 620), Vector2(800, 445)], [Rect2(300, 400, 1000, 470)])
	MapBuilderHelper.add_open_borders(root, &"kpasar")
	MapBuilderHelper.save_scene(root, "res://maps/kpasar.tscn")


## Memasang Pendopo pasar 4-layer, 2 set meja kafe berbangku, & 53 properti vignette tematik kpasar.
static func add_kpasar_pavilions_and_props(
	ysorted: Node2D,
	root: Node,
	buildings: Dictionary
) -> void:
	for pv: Array in KPASAR_PAVILION_SPECS:
		_place_building(ysorted, root, buildings, str(pv[0]), str(pv[1]), pv[2] as Vector2)
	for cf: Array in KPASAR_CAFE_SPECS:
		add_kpasar_cafe_table_set(ysorted, root, str(cf[0]), cf[1] as Vector2)
	_add_city_prop_batch(ysorted, root, "PasarCityProp", KPASAR_PROP_ITEMS)


## Memasang 1 set meja kafe pasar 3-tahap Y-Sorted (kursi kiri/kanan, SeatInteractable, meja tengah).
static func add_kpasar_cafe_table_set(
	ysorted: Node2D,
	root: Node,
	zone_tag: String,
	center_pos: Vector2
) -> void:
	var chair_l_tex: Texture2D = MapBuilderHelper.load_res(
		"res://assets/art/academy/student_center/cafe_chair_left.png"
	) as Texture2D
	var chair_r_tex: Texture2D = MapBuilderHelper.load_res(
		"res://assets/art/academy/student_center/cafe_chair_right.png"
	) as Texture2D
	var table_tex: Texture2D = MapBuilderHelper.load_res(
		"res://assets/art/props/prop_outdoor_table.png"
	) as Texture2D
	var zone_lower: String = zone_tag.to_lower()

	for side_idx: int in 2:
		var is_left: bool = side_idx == 0
		var side_upper: String = "L" if is_left else "R"
		var side_lower: String = "l" if is_left else "r"
		var chair_dx: float = -26.0 if is_left else 26.0
		var seat_dx: float = -24.0 if is_left else 24.0
		var exit_dx: float = -18.0 if is_left else 18.0

		var ch_spr: Sprite2D = Sprite2D.new()
		ch_spr.name = "PasarCafeChair%s_%s" % [zone_tag, side_upper]
		ch_spr.texture = chair_l_tex if is_left else chair_r_tex
		ch_spr.centered = false
		ch_spr.offset = Vector2(-9.0, -30.0)
		ch_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ch_spr.position = Vector2(center_pos.x + chair_dx, center_pos.y - 2.0)
		ysorted.add_child(ch_spr)
		ch_spr.owner = root

		var seat: Area2D = Area2D.new()
		seat.name = "Seat_pasar_cafe_%s_%s" % [zone_lower, side_lower]
		seat.position = Vector2(center_pos.x + seat_dx, center_pos.y)
		seat.collision_layer = 64
		seat.collision_mask = 0
		seat.set_script(MapBuilderHelper.SEAT_SCRIPT)
		seat.set(&"seat_offset", Vector2.ZERO)
		seat.set(&"seat_facing", Vector2.RIGHT if is_left else Vector2.LEFT)
		seat.set(&"seat_cushion_y", -13.0)
		seat.set(&"exit_offset", Vector2(exit_dx, -14.0))
		ysorted.add_child(seat)
		seat.owner = root

		var scs: CollisionShape2D = CollisionShape2D.new()
		scs.name = "CollisionShape2D"
		var scir: CircleShape2D = CircleShape2D.new()
		scir.radius = 16.0
		scs.shape = scir
		scs.position = Vector2(-4.0 if is_left else 4.0, -2.0)
		seat.add_child(scs)
		scs.owner = root

	var tbody: StaticBody2D = StaticBody2D.new()
	tbody.name = "PasarCafeTable%s" % zone_tag
	tbody.position = Vector2(center_pos.x, center_pos.y + 2.0)
	tbody.collision_layer = 1
	tbody.collision_mask = 0
	ysorted.add_child(tbody)
	tbody.owner = root

	var tspr: Sprite2D = Sprite2D.new()
	tspr.name = "Sprite2D"
	tspr.texture = table_tex
	tspr.centered = false
	tspr.offset = Vector2(-22.0, -32.0)
	tspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tbody.add_child(tspr)
	tspr.owner = root
	_add_rect_col(tbody, root, "CollisionShape2D", Vector2(34.0, 14.0), Vector2(0.0, -7.0))


static func _build_kpermukiman(ts: TileSet, buildings: Dictionary) -> void:
	var cols: int = 88
	var rows: int = 62
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("KPermukiman", ts, cols, rows)
	var root: Node2D = m["root"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]

	MapBuilderHelper.build_ground_from_custom_png(m, &"kpermukiman", &"city", true)
	_add_ground_aligned_curbs(root, &"kpermukiman")

	# Pohon hijau di sabuk taman sekitar teras Manor, sudut luar, & tepi jalan (0 di atas jalan)
	var perm_ground: Image = Image.load_from_file(ProjectSettings.globalize_path("res://assets/art/ground/gnd_kpermukiman_custom.png"))
	for idx: int in 24:
		var pts: Array[Array] = [
			# Sabuk rumput utara di sekitar tembok & teras Manor
			[Vector2(150, 82), "big", true], [Vector2(360, 82), "tall", true],
			[Vector2(500, 125), "big", true], [Vector2(510, 235), "tall", false],
			[Vector2(510, 345), "big", true], [Vector2(900, 125), "big", true],
			[Vector2(896, 235), "tall", false], [Vector2(896, 345), "big", true],
			[Vector2(1040, 82), "tall", true], [Vector2(1142, 82), "big", true],
			# Lengkung hijau sekitar bundaran pusat & sisi jalan selatan
			[Vector2(600, 410), "tall", true], [Vector2(808, 410), "tall", true],
			[Vector2(600, 600), "tall", true], [Vector2(808, 600), "tall", true],
			[Vector2(660, 740), "tall", true], [Vector2(748, 740), "tall", true],
			# Sabuk hijau luar bawah & timur
			[Vector2(150, 920), "big", true], [Vector2(360, 920), "tall", true],
			[Vector2(520, 920), "big", true], [Vector2(890, 920), "big", true],
			[Vector2(1050, 920), "tall", true], [Vector2(1260, 920), "big", true],
			[Vector2(1352, 320), "tall", true], [Vector2(1352, 680), "big", true],
		]
		var td: Array = pts[idx]
		var pos: Vector2 = td[0] as Vector2
		var on_road: bool = false
		if perm_ground != null and not perm_ground.is_empty():
			for dy: int in [-10, 0, 10]:
				for dx: int in [-10, 0, 10]:
					var sx: int = clampi(int(pos.x) + dx, 0, perm_ground.get_width() - 8)
					var sy: int = clampi(int(pos.y) + dy, 0, perm_ground.get_height() - 8)
					if _city_ground_kind(perm_ground, sx, sy, 8) == 2:
						on_road = true
						break
				if on_road:
					break
		if not on_road:
			MapBuilderHelper.add_tree(ysorted, root, "PermDecoTree_%d" % idx, pos, str(td[1]), bool(td[2]))

	# 1) Manor Bangsawan 4-Layer Walkable Porch (Chateau Mansard Melengkung)
	var noble_manor_node: Node2D = LAYERED_NOBLE_MANOR_SCENE.instantiate() as Node2D
	noble_manor_node.name = "NobleManor"
	noble_manor_node.position = Vector2(704, 336)
	ysorted.add_child(noble_manor_node)
	noble_manor_node.owner = root
	# 2) Taman Air Mancur Formal di pojok Tenggara (SE-PARK, di tengah kolam 4-lobus!)
	_place_building(ysorted, root, buildings, "acad_fountain", "GardenFountain", Vector2(1186, 726))
	for hp: Vector2 in [
		Vector2(1105, 620), Vector2(1267, 620),
		Vector2(1105, 835), Vector2(1267, 835),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "GardenHedge_%d_%d" % [int(hp.x), int(hp.y)], "res://assets/art/props/acad_hedge_h.png", hp, Vector2(56, 14))
	for cp: Vector2 in [Vector2(1125, 668), Vector2(1247, 668), Vector2(1125, 786), Vector2(1247, 786)]:
		MapBuilderHelper.add_prop(ysorted, root, "GardenCypress_%d_%d" % [int(cp.x), int(cp.y)], "res://assets/art/buildings/sp_b_acad_cypress.png", cp, Vector2(12, 8))
	_add_garden_cluster(ysorted, root, "PermGardenFl", [
		Vector2(635, 435), Vector2(773, 435), Vector2(635, 575), Vector2(773, 575),
		Vector2(560, 395), Vector2(848, 395),
		Vector2(1090, 665), Vector2(1282, 665), Vector2(1090, 795), Vector2(1282, 795),
	])

	# 3) Katedral 4-Layer (Menara Gotik Runcing) & Klinik Putih (sub-kavling SE-1)
	var cathedral_node: Node2D = LAYERED_CATHEDRAL_SCENE.instantiate() as Node2D
	cathedral_node.name = "LuminaCathedral"
	cathedral_node.position = Vector2(1048, 400)
	ysorted.add_child(cathedral_node)
	cathedral_node.owner = root
	_place_building(ysorted, root, buildings, "city_service_apothecary", "EastClinicHall", Vector2(890, 770))

	# 4) Pemakaman Berpagar Besi & Rotunda Mausoleum 4-Layer di sub-kavling oktagonal NE-2
	var mausoleum_node: Node2D = LAYERED_MAUSOLEUM_SCENE.instantiate() as Node2D
	mausoleum_node.name = "EastMausoleum"
	mausoleum_node.position = Vector2(1235, 212)
	ysorted.add_child(mausoleum_node)
	mausoleum_node.owner = root
	for tp: Vector2 in [
		Vector2(1164, 168), Vector2(1306, 168),
		Vector2(1164, 208), Vector2(1306, 208),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "Tomb_%d_%d" % [int(tp.x), int(tp.y)], "res://assets/art/props/prop_tombstone.png", tp, Vector2(16, 10))

	# 5) Balai Dewan 4-Layer (Kubah Lonceng Emas Oktagonal) & Rumah Elit Modular
	var balai_node: Node2D = LAYERED_BALAI_DEWAN_SCENE.instantiate() as Node2D
	balai_node.name = "BalaiDewan"
	balai_node.position = Vector2(350, 402)
	ysorted.add_child(balai_node)
	balai_node.owner = root
	var mod_perm: Array[Array] = [
		# NW-1 & NW-2 (L-notched) & NW-3
		["PermNW1_a", Vector2(118, 232), {"base_variant": 5, "wing_mode": 0, "roof_color": 2}],
		["PermNW1_b", Vector2(182, 232), {"base_variant": 6, "wing_mode": 0, "roof_color": 3}],
		["PermNW2_a", Vector2(310, 224), {"base_variant": 7, "wing_mode": 0, "roof_color": 1}],
		["PermNW2_b", Vector2(378, 224), {"base_variant": 8, "wing_mode": 0, "roof_color": 2, "flip_h": true}],
		["PermNW5", Vector2(150, 464), {"base_variant": 5, "wing_mode": 0, "roof_color": 2, "awning_color": 3}],
		# NE-1 & NE-5
		["PermNE1_a", Vector2(1002, 216), {"base_variant": 6, "wing_mode": 0, "roof_color": 2}],
		["PermNE1_b", Vector2(1066, 216), {"base_variant": 5, "wing_mode": 0, "roof_color": 1}],
		["PermNE5", Vector2(1248, 464), {"base_variant": 6, "wing_mode": 0, "roof_color": 2, "flip_h": true}],
		# SW-2, SW-3, SW-4
		["PermSW2", Vector2(300, 646), {"base_variant": 5, "wing_mode": 0, "roof_color": 3}],
		["PermSW3_b", Vector2(288, 860), {"base_variant": 7, "wing_mode": 0, "roof_color": 1, "awning_color": 3}],
		["PermSW4_a", Vector2(465, 720), {"base_variant": 6, "wing_mode": 0, "roof_color": 2}],
		["PermSW4_b", Vector2(548, 860), {"base_variant": 5, "wing_mode": 0, "roof_color": 1, "awning_color": 2}],
		# SE-1 (L-vertikal berundak)
		["PermSE1_b", Vector2(890, 860), {"base_variant": 8, "wing_mode": 0, "roof_color": 2}],
	]
	for pm: Array in mod_perm:
		_add_modular_house(ysorted, root, pm[0], pm[1], pm[2])
	# Rumah bangsawan lebar & rumah sudut atap lumut (memperkaya arsitektur kavling besar)
	_place_building(ysorted, root, buildings, "wide_townhouse", "PermNW3", Vector2(150, 356))
	_place_building(ysorted, root, buildings, "corner_l_house", "PermNE4", Vector2(1248, 356))
	_place_building(ysorted, root, buildings, "wide_townhouse_flip", "PermSW1", Vector2(154, 676))
	_place_building(ysorted, root, buildings, "city_basic_townhouse", "PermVillaW2", Vector2(156, 860))
	_place_building(ysorted, root, buildings, "city_basic_shop", "PermVillaW3", Vector2(468, 860))
	# Pengisi kavling kosong & taman bangsawan: pergola merambat, sumur halaman, gudang herbal klinik, bangku & pot
	_place_building(ysorted, root, buildings, "yard_pergola", "PermPergolaW", Vector2(506, 442))
	_place_building(ysorted, root, buildings, "yard_pergola", "PermPergolaE", Vector2(902, 442))
	_place_building(ysorted, root, buildings, "covered_well", "PermSWCourtyardWell", Vector2(592, 712))
	_place_building(ysorted, root, buildings, "garden_shed", "PermClinicShed", Vector2(992, 862))
	MapBuilderHelper.add_prop(ysorted, root, "PermCourtBenchSW", "res://assets/art/props/bench.png", Vector2(286, 716), Vector2(36, 10))
	MapBuilderHelper.add_prop(ysorted, root, "PermClinicBenchW", "res://assets/art/props/bench.png", Vector2(806, 764), Vector2(36, 10))
	MapBuilderHelper.add_prop(ysorted, root, "PermParkBenchW", "res://assets/art/props/bench.png", Vector2(1105, 728), Vector2(36, 10))
	MapBuilderHelper.add_prop(ysorted, root, "PermParkBenchE", "res://assets/art/props/bench.png", Vector2(1267, 728), Vector2(36, 10))
	MapBuilderHelper.add_prop(ysorted, root, "DewanNoticeBoard", "res://assets/art/props/gpt_city_board.png", Vector2(264, 396), Vector2(28, 12))
	MapBuilderHelper.add_prop(ysorted, root, "DewanLampE", "res://assets/art/props/gpt_city_lamp2.png", Vector2(436, 396), Vector2(10, 8))
	_add_city_prop_batch(ysorted, root, "PermCityProp", [
		# Teras Manor Bangsawan (simetris elegan)
		["stone_bollard", Vector2(572, 290)],
		["stone_bollard", Vector2(836, 290)],
		["stone_bollard", Vector2(572, 345)],
		["stone_bollard", Vector2(836, 345)],
		["flowerbox_pink", Vector2(572, 232)],
		["flowerbox_pink", Vector2(836, 232)],
		["clay_pots", Vector2(572, 194)],
		["clay_pots", Vector2(836, 194)],
		# Pelataran Balai Dewan & Katedral
		["stone_bollard", Vector2(286, 412)],
		["stone_bollard", Vector2(414, 412)],
		["flowerbox_white", Vector2(266, 326)],
		["flowerbox_white", Vector2(434, 326)],
		["stone_bollard", Vector2(962, 406)],
		["stone_bollard", Vector2(1134, 406)],
		["flowerbox_white", Vector2(962, 354)],
		["flowerbox_white", Vector2(1134, 354)],
		# Halaman SW & sumur SW-tengah
		["flowerbox_white", Vector2(236, 718)],
		["flowerbox_pink", Vector2(336, 718)],
		["clay_pots", Vector2(218, 672)],
		["watering_can", Vector2(346, 668)],
		["flowerbox_pink", Vector2(572, 622)],
		["flowerbox_white", Vector2(614, 622)],
		# Halaman Klinik Timur (kebun herbal kanan bebas papan gantung & ruang tunggu kiri)
		["herb_box", Vector2(996, 636)],
		["herb_box", Vector2(996, 674)],
		["flowerbox_yellow", Vector2(996, 712)],
		["clay_pots", Vector2(996, 748)],
		["watering_can", Vector2(960, 758)],
		["flowerbox_white", Vector2(802, 650)],
		["water_barrel", Vector2(800, 704)],
		["flowerbox_pink", Vector2(802, 822)],
		["stone_bollard", Vector2(796, 608)],
		# Taman Air Mancur Tenggara
		["flowerbox_pink", Vector2(1148, 620)],
		["flowerbox_pink", Vector2(1224, 620)],
		["watering_can", Vector2(1240, 816)],
	])
	_add_wall_banners(ysorted, root, "PermWallBanN", [220.0, 480.0, 760.0, 1020.0, 1260.0], 78.0)
	_add_wall_banners(ysorted, root, "PermWallBanS", [220.0, 520.0, 820.0, 1120.0], 986.0)

	MapBuilderHelper.add_prop(ysorted, root, "PermLamp1", "res://assets/art/props/gpt_city_lamp2.png", Vector2(620, 415), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "PermLamp2", "res://assets/art/props/gpt_city_lamp2.png", Vector2(780, 415), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "PermLamp3", "res://assets/art/props/gpt_city_lamp2.png", Vector2(1090, 560), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "PermBench1", "res://assets/art/props/bench.png", Vector2(620, 490), Vector2(36, 10))
	MapBuilderHelper.add_prop(ysorted, root, "PermBench2", "res://assets/art/props/bench.png", Vector2(780, 490), Vector2(36, 10))
	MapBuilderHelper.add_prop(ysorted, root, "PermFlower1", "res://assets/art/props/gpt_city_flower_p.png", Vector2(640, 355), Vector2.ZERO)
	MapBuilderHelper.add_prop(ysorted, root, "PermFlower2", "res://assets/art/props/gpt_city_flower_w.png", Vector2(760, 355), Vector2.ZERO)
	for bp: Vector2 in [
		Vector2(608, 432), Vector2(768, 432), Vector2(608, 568), Vector2(768, 568),
	]:
		MapBuilderHelper.add_nature_prop(ysorted, root, "PermBush_%d_%d" % [int(bp.x), int(bp.y)], "bush_flower", bp)

	MapBuilderHelper.add_chest(ysorted, root, "KPermChest1", &"kperm_c1", &"hi_potion", 2, 85, Vector2(965, 250))
	MapBuilderHelper.add_npc(ysorted, root, "PetugasDewan", "npc_dewan", "res://assets/art/npc/npc_sheet_pm1.png", "res://data/dialogues/dewan_greet.tres", Vector2(688, 412), "down")
	MapBuilderHelper.add_npc(ysorted, root, "WargaPermukiman", "npc_citizen", "res://assets/art/npc/npc_sheet_pm2.png", "res://data/dialogues/citizen_greet.tres", Vector2(630, 535), "down", 18.0)
	MapBuilderHelper.add_npc(ysorted, root, "PenjagaPerm", "npc_guard_name", "res://assets/art/npc/npc_mc_guard_spear.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(260, 540), "down")
	MapBuilderHelper.add_npc(ysorted, root, "WargaPermukiman2", "npc_citizen", "res://assets/art/npc/npc_mc_girl.png", "res://data/dialogues/citizen_greet.tres", Vector2(760, 520), "left", 16.0)
	MapBuilderHelper.add_npc(ysorted, root, "BangsawanKota", "npc_citizen", "res://assets/art/npc/npc_mc_pm1.png", "res://data/dialogues/citizen_greet.tres", Vector2(704, 360), "down", 8.0)
	MapBuilderHelper.add_npc(ysorted, root, "PerawatKota", "npc_citizen", "res://assets/art/npc/npc_mc_lestari.png", "res://data/dialogues/citizen_greet.tres", Vector2(900, 700), "down", 10.0)
	MapBuilderHelper.add_npc(ysorted, root, "PeziarahKatedral", "npc_citizen", "res://assets/art/npc/npc_mc_mom.png", "res://data/dialogues/citizen_greet.tres", Vector2(1050, 460), "up", 10.0)
	MapBuilderHelper.add_npc(ysorted, root, "TukangKebunKota", "npc_citizen", "res://assets/art/npc/npc_mc_farmer.png", "res://data/dialogues/citizen_greet.tres", Vector2(1186, 820), "up", 12.0)

	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(688, 560))
	MapBuilderHelper.add_spawn(spawns, root, "FromKPasar", &"from_kpasar", Vector2(62, 500))
	MapBuilderHelper.add_spawn(spawns, root, "FromCathedral", &"from_cathedral", Vector2(1048, 412))
	MapBuilderHelper.add_spawn(spawns, root, "FromBalaiDewan", &"from_balai_dewan", Vector2(350, 418))
	MapBuilderHelper.add_spawn(spawns, root, "FromClinic", &"from_clinic", Vector2(890, 802))
	MapBuilderHelper.add_portal(root, "ToKPasar", Vector2(14, 500), "res://maps/kpasar.tscn", &"from_kpermukiman", Vector2(22, 60))
	MapBuilderHelper.add_portal(root, "DoorCathedral", Vector2(1048, 375), "res://maps/interiors/cathedral_hall.tscn", &"default", Vector2(28, 14))
	MapBuilderHelper.add_portal(root, "DoorBalaiDewan", Vector2(350, 378), "res://maps/interiors/balai_dewan.tscn", &"default", Vector2(28, 14))
	MapBuilderHelper.add_portal(root, "DoorClinic", Vector2(890, 774), "res://maps/interiors/clinic_kitchen.tscn", &"default", Vector2(28, 14))

	_add_wall_run_h(ysorted, root, "PermWallN", 24.0, 1344.0, 64.0)
	_add_wall_run_h(ysorted, root, "PermWallS", 24.0, 1344.0, 976.0)
	_add_wall_run_v(ysorted, root, "PermWallE", 1384.0, 120.0, 948.0)
	_add_wall_tower(ysorted, root, "PermTowerNE", Vector2(1372, 92))
	_add_wall_tower(ysorted, root, "PermTowerSE", Vector2(1372, 978))

	MapBuilderHelper.add_open_tree_border(ysorted, root, &"kpermukiman", 1408, 992, 120, "big", "tall")
	MapBuilderHelper.populate_nature_and_deco(m, &"kpermukiman", &"city", [Vector2(700, 475), Vector2(700, 625)], [Rect2(490, 290, 420, 330), Rect2(1020, 110, 320, 210)])
	MapBuilderHelper.add_open_borders(root, &"kpermukiman")
	MapBuilderHelper.save_scene(root, "res://maps/kpermukiman.tscn")


static func _build_kakademi(ts: TileSet, _buildings: Dictionary) -> void:
	## Distrik Akademi mengikuti gambar referensi pemilik (2026-12-01): gedung utama besar di atas teras berlangkan,
	## tangga krem berpegangan langkan, bangunan kampus beratap biru/ungu berpapan nama, taman & murid.
	## Objek dibaca dari res://data/maps/kakademi_layout.json (dibuat python3 tools/academy/build_academy.py).
	var cols: int = 88
	var rows: int = 62
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("KAkademi", ts, cols, rows)
	var root: Node2D = m["root"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]

	MapBuilderHelper.build_ground_from_custom_png(m, &"kakademi", &"city", true)
	_add_ground_aligned_curbs(root, &"kakademi")
	_build_from_layout_json(ysorted, root, "res://data/maps/kakademi_layout.json")

	_add_wall_banners(ysorted, root, "AcadWallBanN", [220.0, 460.0, 948.0, 1188.0], 78.0)
	_add_wall_banners(ysorted, root, "AcadWallBanS", [220.0, 440.0, 968.0, 1188.0], 986.0)
	MapBuilderHelper.add_prop(ysorted, root, "AcadEntryStairs", "res://assets/art/buildings/sp_b_grand_stairs.png", Vector2(704, 977), Vector2.ZERO, -1)
	MapBuilderHelper.add_stair_zone(ysorted, root, "AcadEntryStairZone", Vector2(704.0, 944.0), Vector2(80.0, 65.0), 9, &"stone", 2.0)
	MapBuilderHelper.add_stair_zone(ysorted, root, "AcadTerraceStairZone", Vector2(704.0, 654.0), Vector2(86.0, 108.0), 15, &"stone", 2.0)
	for cheek_i: int in 2:
		var cheek_body: StaticBody2D = StaticBody2D.new()
		cheek_body.name = "AcadEntryCheekW" if cheek_i == 0 else "AcadEntryCheekE"
		cheek_body.collision_layer = 1
		cheek_body.collision_mask = 0
		cheek_body.position = Vector2(656.0 if cheek_i == 0 else 752.0, 943.0)
		root.add_child(cheek_body)
		cheek_body.owner = root
		var cheek_cs: CollisionShape2D = CollisionShape2D.new()
		cheek_cs.name = "CollisionShape2D"
		var cheek_rs: RectangleShape2D = RectangleShape2D.new()
		cheek_rs.size = Vector2(16.0, 66.0)
		cheek_cs.shape = cheek_rs
		cheek_body.add_child(cheek_cs)
		cheek_cs.owner = root

	MapBuilderHelper.add_chest(ysorted, root, "KAkademiChest1", &"kakademi_c1", &"ether", 3, 100, Vector2(318, 566))

	MapBuilderHelper.add_npc(ysorted, root, "GuruTuaAkademi", "npc_acad_guru", "res://assets/art/npc/npc_sheet_ac1.png", "res://data/dialogues/acad_guru_greet.tres", Vector2(810, 660), "down", 0.0, &"", "", [], &"holy", 150)
	MapBuilderHelper.add_npc(ysorted, root, "MuridAkademi", "npc_acad_student", "res://assets/art/npc/npc_sheet_ac2.png", "res://data/dialogues/acad_student_greet.tres", Vector2(822, 834), "down", 18.0)
	MapBuilderHelper.add_npc(ysorted, root, "PenjagaAkademi", "npc_guard_name", "res://assets/art/npc/npc_mc_guard_spear.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(756, 904), "down")

	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(704, 880))
	MapBuilderHelper.add_spawn(spawns, root, "FromKPasar", &"from_kpasar", Vector2(704, 925))
	MapBuilderHelper.add_spawn(spawns, root, "FromArsip", &"from_arsip", Vector2(704, 428))
	MapBuilderHelper.add_portal(root, "ToKPasar", Vector2(704, 978), "res://maps/kpasar.tscn", &"from_kakademi")
	MapBuilderHelper.add_portal(root, "DoorArsip", Vector2(704, 400), "res://maps/interiors/arsip.tscn", &"default", Vector2(36, 14))

	_add_wall_run_h(ysorted, root, "AcadWallN", 56.0, 1352.0, 64.0)
	_add_wall_run_h(ysorted, root, "AcadWallSW", 56.0, 592.0, 976.0)
	_add_wall_run_h(ysorted, root, "AcadWallSE", 816.0, 1352.0, 976.0)
	_add_wall_run_v(ysorted, root, "AcadWallW", 24.0, 120.0, 956.0)
	_add_wall_run_v(ysorted, root, "AcadWallE", 1384.0, 120.0, 956.0)
	_add_wall_tower(ysorted, root, "AcadTowerNW", Vector2(36, 92))
	_add_wall_tower(ysorted, root, "AcadTowerNE", Vector2(1372, 92))
	_add_wall_tower(ysorted, root, "AcadTowerSW", Vector2(36, 978))
	_add_wall_tower(ysorted, root, "AcadTowerSE", Vector2(1372, 978))

	MapBuilderHelper.add_open_borders(root, &"kakademi")
	MapBuilderHelper.save_scene(root, "res://maps/kakademi.tscn")


## Membangun objek peta dari file layout JSON (sprite/bangunan, dinding tak terlihat, pohon, NPC).
static func _build_from_layout_json(ysorted: Node2D, root: Node, json_path: String) -> void:
	var txt: String = FileAccess.get_file_as_string(json_path)
	var data: Variant = JSON.parse_string(txt)
	if not data is Dictionary:
		push_error("Layout tidak valid: %s" % json_path)
		return
	var objs: Array = (data as Dictionary).get("objects", []) as Array
	var counts: Dictionary = {}
	for ov: Variant in objs:
		var o: Dictionary = ov as Dictionary
		var kind: String = str(o.get("kind", ""))
		var pa: Array = o.get("pos", [0, 0]) as Array
		var pos: Vector2 = Vector2(float(pa[0]), float(pa[1])) if pa.size() >= 2 else Vector2.ZERO
		var base: String = str(o.get("name", ""))
		if base.is_empty():
			var stem: String = str(o.get("tex", o.get("variant", kind))).get_file().get_basename()
			var n: int = int(counts.get(stem, 0))
			counts[stem] = n + 1
			base = "Acad_%s_%d" % [stem, n]
		match kind:
			"sprite":
				_add_layout_sprite(ysorted, root, base, o, pos)
			"wall":
				var ra: Array = o["rect"] as Array
				var body: StaticBody2D = StaticBody2D.new()
				body.name = base
				body.collision_layer = 1
				body.collision_mask = 0
				body.position = Vector2(float(ra[0]) + float(ra[2]) * 0.5, float(ra[1]) + float(ra[3]) * 0.5)
				root.add_child(body)
				body.owner = root
				var cs: CollisionShape2D = CollisionShape2D.new()
				cs.name = "CollisionShape2D"
				var rs: RectangleShape2D = RectangleShape2D.new()
				rs.size = Vector2(float(ra[2]), float(ra[3]))
				cs.shape = rs
				body.add_child(cs)
				cs.owner = root
			"tree":
				var tree_name: String = "AcadTree_%d_%d" % [int(pos.x), int(pos.y)]
				MapBuilderHelper.add_tree(ysorted, root, tree_name, pos, str(o.get("variant", "big_dark")), bool(o.get("young", false)))
				var tree_node: SproutTree = ysorted.get_node_or_null(tree_name) as SproutTree
				if tree_node != null and not bool(o.get("understory", true)):
					tree_node.show_understory = false
			"layered_student_center":
				_add_layered_student_center(ysorted, root, base, pos)
			"npc":
				MapBuilderHelper.add_npc(ysorted, root, base, str(o.get("name_key", "npc_acad_student")), str(o["sheet"]), str(o.get("dialogue", "")), pos, str(o.get("facing", "down")), float(o.get("wander", 0.0)))


static func _add_rect_col(parent: StaticBody2D, root: Node, col_name: String, sz: Vector2, pos: Vector2) -> void:
	var cs: CollisionShape2D = CollisionShape2D.new()
	cs.name = col_name
	var rs: RectangleShape2D = RectangleShape2D.new()
	rs.size = sz
	cs.shape = rs
	cs.position = pos
	parent.add_child(cs)
	cs.owner = root


static func _add_sc_static_prop(ysorted: Node2D, root: Node, prop_name: String, tex_path: String, pos: Vector2, col_sz: Vector2, col_y: float = 0.0) -> void:
	var tex: Texture2D = MapBuilderHelper.load_res(tex_path) as Texture2D
	if tex == null:
		push_warning("Tekstur Student Center tidak ada: %s" % tex_path)
		return
	var sb: StaticBody2D = StaticBody2D.new()
	sb.name = prop_name
	sb.position = pos
	sb.collision_layer = 1
	sb.collision_mask = 0
	ysorted.add_child(sb)
	sb.owner = root

	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = tex
	spr.centered = true
	spr.offset = Vector2(0.0, -float(tex.get_height()) * 0.5)
	sb.add_child(spr)
	spr.owner = root

	if col_sz.x > 0.0 and col_sz.y > 0.0:
		_add_rect_col(sb, root, "CollisionShape2D", col_sz, Vector2(0.0, -col_sz.y * 0.5 + col_y))


static func _add_layered_student_center(ysorted: Node2D, root: Node, node_name: String, origin: Vector2) -> void:
	var base_art: String = "res://assets/art/academy/student_center/"

	# A. Node bangunan 4-layer StudentCenter (`LayeredBuilding`)
	var sc: Node2D = Node2D.new()
	sc.name = node_name
	sc.position = origin
	sc.y_sort_enabled = true
	sc.set_script(LAYERED_BUILDING_SCRIPT)
	sc.set(&"roof_fade_alpha", 0.32)
	var shadows: Array[Vector4] = [
		Vector4(122.0, 352.0, 26.0, 9.0),
		Vector4(174.0, 424.0, 26.0, 9.0),
		Vector4(390.0, 352.0, 26.0, 9.0),
		Vector4(338.0, 424.0, 26.0, 9.0),
		Vector4(452.0, 392.0, 22.0, 8.0),
		Vector4(68.0, 265.0, 15.0, 5.0),
		Vector4(156.0, 243.0, 19.0, 5.0),
		Vector4(212.0, 241.0, 10.0, 4.0),
		Vector4(300.0, 241.0, 10.0, 4.0),
		Vector4(356.0, 243.0, 19.0, 5.0),
		Vector4(306.0, 273.0, 10.0, 4.0),
		Vector4(42.0, 177.0, 13.0, 5.0),
		Vector4(62.0, 217.0, 22.0, 7.0),
		Vector4(470.0, 177.0, 13.0, 5.0),
		Vector4(450.0, 217.0, 22.0, 7.0),
		Vector4(62.0, 467.0, 22.0, 7.0),
		Vector4(128.0, 467.0, 22.0, 7.0),
		Vector4(384.0, 467.0, 22.0, 7.0),
		Vector4(450.0, 467.0, 22.0, 7.0),
		Vector4(94.0, 69.0, 22.0, 7.0),
		Vector4(418.0, 69.0, 22.0, 7.0),
		Vector4(186.0, 471.0, 9.0, 4.0),
		Vector4(326.0, 471.0, 9.0, 4.0),
		Vector4(54.0, 71.0, 9.0, 4.0),
		Vector4(472.0, 69.0, 9.0, 4.0),
	]
	sc.set(&"shadow_specs", shadows)
	ysorted.add_child(sc)
	sc.owner = root

	# Layer 1: Teras batu flagstone datar + mozaik kompas
	var porch: Sprite2D = Sprite2D.new()
	porch.name = "PorchFloor"
	porch.texture = MapBuilderHelper.load_res(base_art + "student_center_porch_floor.png") as Texture2D
	porch.centered = false
	porch.z_index = -1
	sc.add_child(porch)
	porch.owner = root

	# Layer 2: Dinding & kanopi bangunan (`WALL_WING_BASE_Y = 237`)
	var body: StaticBody2D = StaticBody2D.new()
	body.name = "Body"
	body.position = Vector2(0.0, 237.0)
	body.collision_layer = 1
	body.collision_mask = 0
	sc.add_child(body)
	body.owner = root

	var body_spr: Sprite2D = Sprite2D.new()
	body_spr.name = "Sprite2D"
	body_spr.texture = MapBuilderHelper.load_res(base_art + "student_center_body.png") as Texture2D
	body_spr.centered = false
	body_spr.position = Vector2(0.0, -237.0)
	body.add_child(body_spr)
	body_spr.owner = root

	_add_rect_col(body, root, "WallMainCol", Vector2(312.0, 86.0), Vector2(256.0, -45.0))
	_add_rect_col(body, root, "WingRailLeftCol", Vector2(82.0, 10.0), Vector2(59.0, -1.0))
	_add_rect_col(body, root, "WingRailRightCol", Vector2(82.0, 10.0), Vector2(453.0, -1.0))

	# Layer 3: Pagar kayu teras depan & samping (`TERRACE_RAIL_Y = 452`)
	var front_rail: StaticBody2D = StaticBody2D.new()
	front_rail.name = "FrontRailing"
	front_rail.position = Vector2(0.0, 452.0)
	front_rail.collision_layer = 1
	front_rail.collision_mask = 0
	sc.add_child(front_rail)
	front_rail.owner = root

	var rail_spr: Sprite2D = Sprite2D.new()
	rail_spr.name = "Sprite2D"
	rail_spr.texture = MapBuilderHelper.load_res(base_art + "student_center_front_railing.png") as Texture2D
	rail_spr.centered = false
	rail_spr.position = Vector2(0.0, -452.0)
	front_rail.add_child(rail_spr)
	rail_spr.owner = root

	_add_rect_col(front_rail, root, "SideRailLeftCol", Vector2(8.0, 219.0), Vector2(22.0, -107.5))
	_add_rect_col(front_rail, root, "SideRailRightCol", Vector2(8.0, 219.0), Vector2(490.0, -107.5))
	_add_rect_col(front_rail, root, "FrontRailLeftCol", Vector2(186.0, 12.0), Vector2(111.0, -4.0))
	_add_rect_col(front_rail, root, "FrontRailRightCol", Vector2(186.0, 12.0), Vector2(401.0, -4.0))

	# Layer 4: Atap lengkung Bell-Cast Mansard & Barrel-Arch (z=2, fade 32%)
	var roof: Sprite2D = Sprite2D.new()
	roof.name = "Roof"
	roof.texture = MapBuilderHelper.load_res(base_art + "student_center_roof.png") as Texture2D
	roof.centered = false
	roof.z_index = 2
	sc.add_child(roof)
	roof.owner = root

	var fade_area: Area2D = Area2D.new()
	fade_area.name = "RoofFadeArea"
	fade_area.collision_layer = 0
	fade_area.collision_mask = 2
	sc.add_child(fade_area)
	fade_area.owner = root
	var fcol: CollisionShape2D = CollisionShape2D.new()
	fcol.name = "CollisionShape2D"
	var frect: RectangleShape2D = RectangleShape2D.new()
	frect.size = Vector2(332.0, 110.0)
	fcol.shape = frect
	fcol.position = Vector2(256.0, 105.0)
	fade_area.add_child(fcol)
	fcol.owner = root

	# Interaksi pintu depan Student Center
	var door_area: Area2D = Area2D.new()
	door_area.name = "DoorInteractable"
	door_area.position = Vector2(256.0, 246.0)
	door_area.collision_layer = 64
	door_area.collision_mask = 0
	door_area.set_script(STUDENT_CENTER_DOOR_SCRIPT)
	sc.add_child(door_area)
	door_area.owner = root
	var dcol: CollisionShape2D = CollisionShape2D.new()
	dcol.name = "CollisionShape2D"
	var dcir: CircleShape2D = CircleShape2D.new()
	dcir.radius = 24.0
	dcol.shape = dcir
	door_area.add_child(dcol)
	dcol.owner = root

	# B. 5 set meja kafe modular 4-tahap Y-Sorted langsung di `ysorted` (`AcadCafeTable0..4`)
	var chair_l_tex: Texture2D = MapBuilderHelper.load_res(base_art + "cafe_chair_left.png") as Texture2D
	var chair_r_tex: Texture2D = MapBuilderHelper.load_res(base_art + "cafe_chair_right.png") as Texture2D
	var table_specs: Array[Dictionary] = [
		{"idx": 0, "rel": Vector2(122.0, 352.0), "table": "cafe_table_cream.png", "canopy": "cafe_umbrella_cream_canopy.png", "bistro": false},
		{"idx": 1, "rel": Vector2(174.0, 424.0), "table": "cafe_table_stripe.png", "canopy": "cafe_umbrella_stripe_canopy.png", "bistro": false},
		{"idx": 2, "rel": Vector2(390.0, 352.0), "table": "cafe_table_stripe.png", "canopy": "cafe_umbrella_stripe_canopy.png", "bistro": false},
		{"idx": 3, "rel": Vector2(338.0, 424.0), "table": "cafe_table_cream.png", "canopy": "cafe_umbrella_cream_canopy.png", "bistro": false},
		{"idx": 4, "rel": Vector2(452.0, 392.0), "table": "cafe_table_bistro.png", "canopy": "", "bistro": true},
	]
	for tspec: Dictionary in table_specs:
		var tid: int = int(tspec["idx"])
		var tpos: Vector2 = origin + (tspec["rel"] as Vector2)
		var is_bistro: bool = bool(tspec["bistro"])
		var left_dx: float = -18.0 if is_bistro else -24.0
		var right_dx: float = 18.0 if is_bistro else 24.0
		var seat_x_l: float = -17.0 if is_bistro else -22.0
		var seat_x_r: float = 17.0 if is_bistro else 22.0
		var cushion_y: float = -12.0 if is_bistro else -13.0

		# Tahap 1: Kursi kiri & kanan (`sort_y = tpos.y - 2`)
		for si: int in 2:
			var is_left: bool = si == 0
			var side_tag: String = "e" if is_left else "w"
			var ch_spr: Sprite2D = Sprite2D.new()
			ch_spr.name = "CafeChair_sc_seat_%d_%s" % [tid, side_tag]
			ch_spr.texture = chair_l_tex if is_left else chair_r_tex
			ch_spr.centered = false
			ch_spr.offset = Vector2(-9.0, -30.0)
			ch_spr.position = Vector2(tpos.x + (left_dx if is_left else right_dx), tpos.y - 2.0)
			ysorted.add_child(ch_spr)
			ch_spr.owner = root

			# Tahap 2: Titik duduk `SeatInteractable` (`sort_y = tpos.y`)
			var seat: Area2D = Area2D.new()
			seat.name = "Seat_sc_seat_%d_%s" % [tid, side_tag]
			seat.position = Vector2(tpos.x + (seat_x_l if is_left else seat_x_r), tpos.y)
			seat.collision_layer = 64
			seat.collision_mask = 0
			seat.set_script(MapBuilderHelper.SEAT_SCRIPT)
			seat.set(&"seat_offset", Vector2.ZERO)
			seat.set(&"seat_facing", Vector2.RIGHT if is_left else Vector2.LEFT)
			seat.set(&"seat_cushion_y", cushion_y)
			var ex_off: Vector2
			if is_bistro and not is_left:
				ex_off = Vector2(-6.0, 20.0)
			elif int(roundf((tspec["rel"] as Vector2).y)) >= 420:
				ex_off = Vector2(-18.0, -14.0) if is_left else Vector2(18.0, -14.0)
			else:
				ex_off = Vector2(-18.0, 12.0) if is_left else Vector2(18.0, 12.0)
			seat.set(&"exit_offset", ex_off)
			ysorted.add_child(seat)
			seat.owner = root

			var scs: CollisionShape2D = CollisionShape2D.new()
			scs.name = "CollisionShape2D"
			var scir: CircleShape2D = CircleShape2D.new()
			scir.radius = 16.0
			scs.shape = scir
			scs.position = Vector2(-4.0 if is_left else 4.0, -2.0)
			seat.add_child(scs)
			scs.owner = root

		# Tahap 3: Meja tanpa kursi menempel (`sort_y = tpos.y + 2`, menutupi lutut duduk)
		var t_tex: Texture2D = MapBuilderHelper.load_res(base_art + str(tspec["table"])) as Texture2D
		var tbody: StaticBody2D = StaticBody2D.new()
		tbody.name = "AcadCafeTable%d" % tid
		tbody.position = Vector2(tpos.x, tpos.y + 2.0)
		tbody.collision_layer = 1
		tbody.collision_mask = 0
		ysorted.add_child(tbody)
		tbody.owner = root

		var tspr: Sprite2D = Sprite2D.new()
		tspr.name = "Sprite2D"
		tspr.texture = t_tex
		tspr.centered = false
		tspr.offset = Vector2(-float(t_tex.get_width()) * 0.5, -float(t_tex.get_height()))
		tbody.add_child(tspr)
		tspr.owner = root

		var col_sz: Vector2 = Vector2(16.0, 8.0) if is_bistro else Vector2(20.0, 10.0)
		var col_y: float = -6.0 if is_bistro else -7.0
		_add_rect_col(tbody, root, "CollisionShape2D", col_sz, Vector2(0.0, col_y))

		# Tahap 4: Kubah payung kafe (`sort_y = tpos.y + 16`, menaungi kepala pemain duduk)
		var c_path: String = str(tspec["canopy"])
		if not c_path.is_empty():
			var c_tex: Texture2D = MapBuilderHelper.load_res(base_art + c_path) as Texture2D
			var cspr: Sprite2D = Sprite2D.new()
			cspr.name = "CafeCanopy_%d" % tid
			cspr.texture = c_tex
			cspr.centered = false
			cspr.offset = Vector2(-float(c_tex.get_width()) * 0.5, -float(c_tex.get_height()) - 14.0)
			cspr.position = Vector2(tpos.x, tpos.y + 16.0)
			ysorted.add_child(cspr)
			cspr.owner = root

	# C. Properti teras & taman hidup Student Center langsung di `ysorted`
	var props_spec: Array[Array] = [
		["AcadSCBoard", "res://assets/art/props/gpt_city_board.png", origin + Vector2(68.0, 266.0), Vector2(26.0, 10.0), 0.0],
		["AcadSCFlowerboxL", base_art + "cafe_flowerbox.png", origin + Vector2(156.0, 244.0), Vector2(34.0, 10.0), 0.0],
		["AcadSCUrnL", base_art + "cafe_stone_urn.png", origin + Vector2(212.0, 242.0), Vector2(16.0, 8.0), 0.0],
		["AcadSCUrnR", base_art + "cafe_stone_urn.png", origin + Vector2(300.0, 242.0), Vector2(16.0, 8.0), 0.0],
		["AcadSCFlowerboxR", base_art + "cafe_flowerbox.png", origin + Vector2(356.0, 244.0), Vector2(34.0, 10.0), 0.0],
		["AcadSCMenuEasel", base_art + "cafe_menu_easel.png", origin + Vector2(306.0, 274.0), Vector2(16.0, 8.0), 0.0],
		["AcadSCTopiaryL", base_art + "acad_topiary_bush.png", origin + Vector2(42.0, 178.0), Vector2(20.0, 10.0), 0.0],
		["AcadSCAlcoveLav", base_art + "acad_flowerbed_lavender.png", origin + Vector2(62.0, 218.0), Vector2(38.0, 12.0), 0.0],
		["AcadSCTopiaryR", base_art + "acad_topiary_bush.png", origin + Vector2(470.0, 178.0), Vector2(20.0, 10.0), 0.0],
		["AcadSCAlcoveRose", base_art + "acad_flowerbed_rose.png", origin + Vector2(450.0, 218.0), Vector2(38.0, 12.0), 0.0],
		["AcadSCFrontBed1", base_art + "acad_flowerbed_lavender.png", origin + Vector2(62.0, 468.0), Vector2(38.0, 12.0), 0.0],
		["AcadSCFrontBed2", base_art + "acad_flowerbed_rose.png", origin + Vector2(128.0, 468.0), Vector2(38.0, 12.0), 0.0],
		["AcadSCFrontBed3", base_art + "acad_flowerbed_rose.png", origin + Vector2(384.0, 468.0), Vector2(38.0, 12.0), 0.0],
		["AcadSCFrontBed4", base_art + "acad_flowerbed_lavender.png", origin + Vector2(450.0, 468.0), Vector2(38.0, 12.0), 0.0],
		["AcadSCRearBedL", base_art + "acad_flowerbed_lavender.png", origin + Vector2(94.0, 70.0), Vector2(38.0, 12.0), 0.0],
		["AcadSCRearBedR", base_art + "acad_flowerbed_rose.png", origin + Vector2(418.0, 70.0), Vector2(38.0, 12.0), 0.0],
		["AcadSCLampGateL", base_art + "acad_lamp_ornate.png", origin + Vector2(186.0, 472.0), Vector2(8.0, 6.0), 0.0],
		["AcadSCLampGateR", base_art + "acad_lamp_ornate.png", origin + Vector2(326.0, 472.0), Vector2(8.0, 6.0), 0.0],
		["AcadSCLampNorthW", base_art + "acad_lamp_ornate.png", Vector2(894.0, 524.0), Vector2(8.0, 6.0), 0.0],
		["AcadSCLampNorthE", base_art + "acad_lamp_ornate.png", Vector2(1312.0, 522.0), Vector2(8.0, 6.0), 0.0],
	]
	for ps: Array in props_spec:
		_add_sc_static_prop(ysorted, root, str(ps[0]), str(ps[1]), ps[2] as Vector2, ps[3] as Vector2, float(ps[4]))


static func _add_layout_sprite(ysorted: Node2D, root: Node, node_name: String, o: Dictionary, pos: Vector2) -> void:
	var tex_path_s: String = str(o["tex"])
	if MapBuilderHelper.BUSH_TEX_TO_KIND.has(tex_path_s):
		MapBuilderHelper.add_nature_prop(ysorted, root, node_name, String(MapBuilderHelper.BUSH_TEX_TO_KIND[tex_path_s]), pos)
		return
	var tex: Texture2D = MapBuilderHelper.load_res(tex_path_s) as Texture2D
	if tex == null:
		push_warning("Tekstur tidak ada: %s" % str(o["tex"]))
		return
	var h: float = float(tex.get_height())
	var sc: float = float(o.get("scale", 1.0))
	var spr: Sprite2D = Sprite2D.new()
	spr.texture = tex
	spr.flip_h = bool(o.get("flip", false))
	spr.scale = Vector2(sc, sc)
	spr.offset = Vector2(0.0, -h * 0.5)
	var col_arr: Array = o.get("col", []) as Array
	var z: int = int(o.get("z", 0))
	if col_arr.is_empty() and not o.has("plaque"):
		spr.name = node_name
		spr.position = pos
		spr.z_index = z
		ysorted.add_child(spr)
		spr.owner = root
		return
	var body: StaticBody2D = StaticBody2D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0
	body.z_index = z
	var fade: bool = bool(o.get("fade", false))
	if fade:
		body.set_script(MapBuilderHelper.BUILDING_SCRIPT)
	ysorted.add_child(body)
	body.owner = root
	spr.name = "Sprite2D"
	body.add_child(spr)
	spr.owner = root
	var col_sz: Vector2 = Vector2.ZERO
	if not col_arr.is_empty():
		col_sz = Vector2(float(col_arr[0]), float(col_arr[1]))
		var col: CollisionShape2D = CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var rect: RectangleShape2D = RectangleShape2D.new()
		rect.size = col_sz
		col.shape = rect
		col.position = Vector2(0.0, -col_sz.y * 0.5 + float(o.get("col_y", 0)))
		body.add_child(col)
		col.owner = root
	if o.has("plaque"):
		var ptex: Texture2D = MapBuilderHelper.load_res(str(o["plaque"])) as Texture2D
		if ptex != null:
			var pl: Sprite2D = Sprite2D.new()
			pl.name = "NamePlaque"
			pl.texture = ptex
			pl.centered = false
			pl.position = Vector2(-float(ptex.get_width()) * 0.5, float(o.get("plaque_dy", -58)))
			spr.add_child(pl)
			pl.owner = root
	if fade:
		var fade_area: Area2D = Area2D.new()
		fade_area.name = "FadeArea"
		fade_area.collision_layer = 0
		fade_area.collision_mask = 2
		body.add_child(fade_area)
		fade_area.owner = root
		var fcol: CollisionShape2D = CollisionShape2D.new()
		fcol.name = "CollisionShape2D"
		var frect: RectangleShape2D = RectangleShape2D.new()
		var fw: float = maxf(64.0, col_sz.x + 12.0)
		var fh: float = maxf(36.0, h - col_sz.y - 8.0)
		frect.size = Vector2(fw, fh)
		fcol.shape = frect
		fcol.position = Vector2(0.0, -col_sz.y - fh * 0.5 - 4.0)
		fade_area.add_child(fcol)
		fcol.owner = root
	var lower_tex: String = str(o["tex"]).to_lower()
	if lower_tex.contains("bench") and not col_arr.is_empty():
		var seat: Area2D = Area2D.new()
		seat.name = "SeatInteractable"
		seat.collision_layer = 64
		seat.collision_mask = 0
		seat.position = Vector2.ZERO
		seat.set_script(MapBuilderHelper.SEAT_SCRIPT)
		body.add_child(seat)
		seat.owner = root
		var seat_shape: CollisionShape2D = CollisionShape2D.new()
		seat_shape.name = "CollisionShape2D"
		var seat_circle: CircleShape2D = CircleShape2D.new()
		seat_circle.radius = maxf(18.0, col_sz.x * 0.55)
		seat_shape.shape = seat_circle
		seat.add_child(seat_shape)
		seat_shape.owner = root


static func _build_kbawah(ts: TileSet, buildings: Dictionary) -> void:
	var cols: int = 75
	var rows: int = 62
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("KBawah", ts, cols, rows)
	var root: Node2D = m["root"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]

	MapBuilderHelper.build_ground_from_custom_png(m, &"kbawah", &"city", true)
	_add_ground_aligned_curbs(root, &"kbawah")

	# Pohon hijau di jalur rumput median poros N-S & sabuk luar tembok (0 di atas jalan)
	for bt: Array in [
		[Vector2(544, 185), "tall", true], [Vector2(544, 365), "tall", true],
		[Vector2(544, 650), "tall", true], [Vector2(544, 835), "tall", true],
		[Vector2(656, 185), "tall", true], [Vector2(656, 365), "tall", true],
		[Vector2(656, 650), "tall", true], [Vector2(656, 835), "tall", true],
	]:
		MapBuilderHelper.add_tree(ysorted, root, "BawahMedTree_%d_%d" % [int((bt[0] as Vector2).x), int((bt[0] as Vector2).y)], bt[0], bt[1], bt[2])

	# Zona Industri Barat 4-Layer Walkable Porch: Pandai Besi, Mulut Tambang, Kemah, Gudang, Tukang Kayu, & Gelanggang
	for kbw_spec: Array in [
		[LAYERED_KBW_BLACKSMITH_SCENE, "WestBlacksmith", Vector2(450, 368)],
		[LAYERED_KBW_MINE_SCENE, "WestMineEntrance", Vector2(180, 898)],
		[LAYERED_KBW_ARENA_SCENE, "ArenaHall", Vector2(404, 688)],
		[LAYERED_KBW_WAREHOUSE_SCENE, "KbwRowM2", Vector2(160, 256)],
		[LAYERED_KBW_CARPENTER_SCENE, "KbwRowM4", Vector2(205, 426)],
	]:
		var kbw_node: Node2D = (kbw_spec[0] as PackedScene).instantiate() as Node2D
		kbw_node.name = str(kbw_spec[1])
		kbw_node.position = kbw_spec[2] as Vector2
		ysorted.add_child(kbw_node)
		kbw_node.owner = root
	_place_building(ysorted, root, buildings, "camp_tent", "WorkTent", Vector2(165, 715))

	# Permukiman pekerja padat di sisi Timur (NE & SE baris ruko + rumah petak industri lebar) + blok barat
	var mod_kbw: Array[Array] = [
		# Barat (NW-2, NW-3, SW-4)
		["KbwNW2", Vector2(328, 208), {"base_variant": 5, "wing_mode": 0, "roof_color": 4}],
		["KbwNW3", Vector2(460, 208), {"base_variant": 6, "wing_mode": 0, "roof_color": 3}],
		["KbwSW4", Vector2(445, 845), {"base_variant": 7, "wing_mode": 0, "roof_color": 4}],
		# Timur Atas (NE baris ruko pekerja padat)
		["KbwNE1a", Vector2(776, 186), {"base_variant": 5, "wing_mode": 0, "roof_color": 4}],
		["KbwNE1b", Vector2(856, 186), {"base_variant": 6, "wing_mode": 0, "roof_color": 3}],
		["KbwNE1c", Vector2(936, 186), {"base_variant": 8, "wing_mode": 0, "roof_color": 1}],
		["KbwNE1d", Vector2(1108, 186), {"base_variant": 7, "wing_mode": 0, "roof_color": 4, "flip_h": true}],
		["KbwNE2a", Vector2(770, 276), {"base_variant": 9, "wing_mode": 0, "roof_color": 3}],
		["KbwNE2b", Vector2(912, 276), {"base_variant": 5, "wing_mode": 0, "roof_color": 4}],
		["KbwNE2c", Vector2(1108, 276), {"base_variant": 6, "wing_mode": 0, "roof_color": 1}],
		["KbwNE3a", Vector2(725, 434), {"base_variant": 8, "wing_mode": 0, "roof_color": 4}],
		["KbwNE3c", Vector2(1108, 434), {"base_variant": 5, "wing_mode": 0, "roof_color": 4}],
		# Timur Bawah (SE baris ruko pekerja padat)
		["KbwSE1a", Vector2(792, 638), {"base_variant": 6, "wing_mode": 0, "roof_color": 3}],
		["KbwSE1b", Vector2(952, 638), {"base_variant": 5, "wing_mode": 0, "roof_color": 4}],
		["KbwSE1c", Vector2(1108, 638), {"base_variant": 8, "wing_mode": 0, "roof_color": 1}],
		["KbwSE2a", Vector2(812, 724), {"base_variant": 7, "wing_mode": 0, "roof_color": 4}],
		["KbwSE2b", Vector2(990, 724), {"base_variant": 6, "wing_mode": 0, "roof_color": 3, "flip_h": true}],
		["KbwSE3a", Vector2(720, 898), {"base_variant": 5, "wing_mode": 0, "roof_color": 4}],
		["KbwSE3c", Vector2(1108, 898), {"base_variant": 7, "wing_mode": 0, "roof_color": 1}],
	]
	for mk: Array in mod_kbw:
		_add_modular_house(ysorted, root, mk[0], mk[1], mk[2])
	# Rumah petak industri lebar, gudang pekerja & sumur bersama mengisi blok kosong NE & SE
	_place_building(ysorted, root, buildings, "industrial_row_flip", "KbwNE3b", Vector2(924, 442))
	_place_building(ysorted, root, buildings, "industrial_row", "KbwSE3b", Vector2(905, 894))
	_place_building(ysorted, root, buildings, "covered_well", "KbwNECommunityWell", Vector2(808, 424))
	_place_building(ysorted, root, buildings, "garden_shed", "KbwNEShed", Vector2(1012, 268))
	_place_building(ysorted, root, buildings, "garden_shed", "KbwSEShed", Vector2(1090, 746))

	# Properti industri padat: meja makan pekerja, jemuran kain, tumpukan kayu, kereta barang, peti, lampu
	MapBuilderHelper.add_prop(ysorted, root, "WorkTable1", "res://assets/art/props/prop_outdoor_table.png", Vector2(232, 635), Vector2(34, 16))
	MapBuilderHelper.add_prop(ysorted, root, "WorkTable2", "res://assets/art/props/prop_outdoor_table.png", Vector2(284, 635), Vector2(34, 16))
	MapBuilderHelper.add_prop(ysorted, root, "Laundry1", "res://assets/art/props/prop_laundry_line.png", Vector2(336, 396), Vector2(68, 12))
	MapBuilderHelper.add_prop(ysorted, root, "Laundry2", "res://assets/art/props/prop_laundry_line.png", Vector2(724, 314), Vector2(68, 12))
	MapBuilderHelper.add_prop(ysorted, root, "Laundry3", "res://assets/art/props/prop_laundry_line.png", Vector2(1038, 318), Vector2(68, 12))
	MapBuilderHelper.add_prop(ysorted, root, "Woodpile1", "res://assets/art/props/prop_woodpile.png", Vector2(180, 635), Vector2(42, 16))
	MapBuilderHelper.add_prop(ysorted, root, "Woodpile2", "res://assets/art/props/prop_woodpile.png", Vector2(580, 650), Vector2(42, 16))
	MapBuilderHelper.add_prop(ysorted, root, "Woodpile3", "res://assets/art/props/prop_woodpile.png", Vector2(365, 760), Vector2(42, 16))
	MapBuilderHelper.add_prop(ysorted, root, "MineCartProp", "res://assets/art/props/gpt_city_cart.png", Vector2(345, 815), Vector2(32, 16))
	MapBuilderHelper.add_prop(ysorted, root, "KbwCrates1", "res://assets/art/buildings/sp_b_acad_crates.png", Vector2(590, 560), Vector2(38, 16))
	MapBuilderHelper.add_prop(ysorted, root, "KbwCrates2", "res://assets/art/buildings/sp_b_acad_crates.png", Vector2(862, 668), Vector2(38, 16))
	MapBuilderHelper.add_prop(ysorted, root, "KbwSupply", "res://assets/art/buildings/sp_b_gar_supply.png", Vector2(575, 745), Vector2(48, 22))
	_add_city_prop_batch(ysorted, root, "KbwCityProp", [
		# Halaman industri NW (antara gudang, tukang kayu & pandai besi)
		["wood_shed", Vector2(288, 268)],
		["chop_stump", Vector2(336, 274)],
		["handcart", Vector2(316, 326)],
		["barrel", Vector2(286, 356)],
		["crate_closed", Vector2(114, 304)],
		["water_barrel", Vector2(346, 356)],
		["sack_stack", Vector2(394, 212)],
		["barrel", Vector2(512, 212)],
		# Halaman pekerja NE (sekitar sumur bersama, gudang & jemuran — bebas atap rumah petak)
		["water_barrel", Vector2(784, 316)],
		["broom_bucket", Vector2(822, 316)],
		["barrel", Vector2(1032, 376)],
		["wood_shed", Vector2(1038, 428)],
		["chop_stump", Vector2(1062, 384)],
		# Halaman pekerja SE (sekitar rumah petak lebar & gudang pekerja)
		["wood_shed", Vector2(704, 748)],
		["chop_stump", Vector2(746, 750)],
		["water_barrel", Vector2(694, 668)],
		["barrel", Vector2(738, 672)],
		["handcart", Vector2(898, 654)],
		["sack_stack", Vector2(1032, 654)],
		["barrel", Vector2(866, 738)],
		["broom_bucket", Vector2(780, 738)],
		["crate_closed", Vector2(798, 868)],
		["wood_shed", Vector2(1024, 808)],
		["water_barrel", Vector2(1022, 766)],
		# Area Tambang & Pasar Malam SW (menjaga jalur penambang & slot pedagang malam lapang)
		["crate_closed", Vector2(124, 616)],
		["sack_stack", Vector2(160, 620)],
		["rope_coil", Vector2(124, 652)],
		["barrel", Vector2(270, 846)],
		["crate_empty", Vector2(294, 848)],
		["spice_shelf", Vector2(510, 818)],
		["crate_apples", Vector2(510, 854)],
		["barrel", Vector2(366, 846)],
	])
	MapBuilderHelper.add_prop(ysorted, root, "KbwLamp1", "res://assets/art/props/gpt_city_lamp.png", Vector2(540, 495), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "KbwLamp2", "res://assets/art/props/gpt_city_lamp.png", Vector2(1040, 505), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "KbwLamp3", "res://assets/art/props/gpt_city_lamp.png", Vector2(245, 505), Vector2(10, 8))
	for bp: Vector2 in [
		Vector2(538, 150), Vector2(646, 150), Vector2(538, 270), Vector2(646, 270),
		Vector2(538, 390), Vector2(646, 390), Vector2(538, 620), Vector2(646, 620),
		Vector2(538, 760), Vector2(646, 760), Vector2(538, 880), Vector2(646, 880),
	]:
		MapBuilderHelper.add_nature_prop(ysorted, root, "KbwBush_%d_%d" % [int(bp.x), int(bp.y)], "bush_flower", bp)
	_add_wall_banners(ysorted, root, "BawahWallBanN", [200.0, 480.0, 760.0, 1020.0], 78.0)
	_add_wall_banners(ysorted, root, "BawahWallBanS", [200.0, 480.0, 760.0, 1020.0], 986.0)

	MapBuilderHelper.add_chest(ysorted, root, "KBawahChest1", &"kbawah_c1", &"ore", 3, 95, Vector2(110, 700))

	var night_items: Array[StringName] = [&"hi_potion", &"ether", &"grilled_fish", &"steel_sword", &"iron_chainmail"]
	MapBuilderHelper.add_npc(ysorted, root, "GuruLestari", "npc_lestari", "res://assets/art/npc/npc_lestari.png", "res://data/dialogues/lestari_greet.tres", Vector2(665, 560), "down", 0.0, &"", "", [], &"heal", 0)
	var arena_items: Array[StringName] = [&"potion", &"hi_potion", &"grilled_fish"]
	MapBuilderHelper.add_npc(ysorted, root, "PengawasGelanggang", "npc_arena_master", "res://assets/art/npc/npc_sheet_bw1.png", "res://data/dialogues/arena_master_greet.tres", Vector2(765, 765), "down", 0.0, &"arena_master", "ui_shop_arena", arena_items)
	MapBuilderHelper.add_npc(ysorted, root, "PedagangMalam", "npc_night_merchant", "res://assets/art/npc/npc_mc_merchant.png", "res://data/dialogues/night_merchant_greet.tres", Vector2(490, 710), "down", 0.0, &"night_market", "ui_shop_night", night_items)
	MapBuilderHelper.add_npc(ysorted, root, "WargaBawah", "npc_citizen", "res://assets/art/npc/npc_sheet_farmer.png", "res://data/dialogues/citizen_greet.tres", Vector2(375, 495), "down", 18.0)
	MapBuilderHelper.add_npc(ysorted, root, "PenambangKota", "npc_citizen", "res://assets/art/npc/npc_mc_gk2.png", "res://data/dialogues/citizen_greet.tres", Vector2(180, 912), "down", 10.0)
	MapBuilderHelper.add_npc(ysorted, root, "PekerjaBawah1", "npc_citizen", "res://assets/art/npc/npc_mc_joko.png", "res://data/dialogues/citizen_greet.tres", Vector2(260, 700), "right", 14.0)
	MapBuilderHelper.add_npc(ysorted, root, "PekerjaBawah2", "npc_citizen", "res://assets/art/npc/npc_mc_wati.png", "res://data/dialogues/citizen_greet.tres", Vector2(760, 510), "left", 14.0)
	MapBuilderHelper.add_npc(ysorted, root, "TukangKayuBawah", "npc_citizen", "res://assets/art/npc/npc_mc_darma.png", "res://data/dialogues/citizen_greet.tres", Vector2(245, 430), "down", 10.0)
	MapBuilderHelper.add_npc(ysorted, root, "WargaBawah2", "npc_citizen", "res://assets/art/npc/npc_mc_girl.png", "res://data/dialogues/citizen_greet.tres", Vector2(970, 520), "left", 18.0)

	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(620, 520))
	MapBuilderHelper.add_spawn(spawns, root, "FromKPasar", &"from_kpasar", Vector2(1138, 500))
	MapBuilderHelper.add_spawn(spawns, root, "FromArena", &"from_arena", Vector2(400, 730))
	MapBuilderHelper.add_portal(root, "ToKPasar", Vector2(1186, 500), "res://maps/kpasar.tscn", &"from_kbawah", Vector2(22, 60))
	MapBuilderHelper.add_portal(root, "DoorArena", Vector2(404, 668), "res://maps/interiors/arena.tscn", &"default", Vector2(32, 18))

	_add_wall_run_h(ysorted, root, "BawahWallN", 56.0, 1176.0, 64.0)
	_add_wall_run_h(ysorted, root, "BawahWallS", 56.0, 1176.0, 976.0)
	_add_wall_run_v(ysorted, root, "BawahWallW", 24.0, 120.0, 948.0)
	_add_wall_tower(ysorted, root, "BawahTowerNW", Vector2(36, 92))
	_add_wall_tower(ysorted, root, "BawahTowerSW", Vector2(36, 978))

	MapBuilderHelper.add_open_tree_border(ysorted, root, &"kbawah", 1200, 992, 120, "big", "tall")
	MapBuilderHelper.populate_nature_and_deco(m, &"kbawah", &"city", [Vector2(715, 685), Vector2(620, 520)], [Rect2(140, 220, 920, 640)])
	MapBuilderHelper.add_open_borders(root, &"kbawah")
	MapBuilderHelper.save_scene(root, "res://maps/kbawah.tscn")


static func _apply_layered_room_bg(m: Dictionary, bg_path: String, w: int, h: int) -> void:
	var root: Node2D = m["root"]
	for key in ["dirt", "grass", "sand", "water"]:
		if m.has(key) and is_instance_valid(m[key]):
			(m[key] as Node).queue_free()
	if root.has_node("GroundSprite"):
		root.get_node("GroundSprite").queue_free()

	var bg_dark: ColorRect = ColorRect.new()
	bg_dark.name = "Backdrop"
	bg_dark.color = Color(0.094, 0.059, 0.055, 1.0)
	bg_dark.position = Vector2(-240, -160)
	bg_dark.size = Vector2(w + 480, h + 320)
	bg_dark.z_index = -5
	root.add_child(bg_dark)
	bg_dark.owner = root

	var bg: Sprite2D = Sprite2D.new()
	bg.name = "RoomBg"
	bg.texture = MapBuilderHelper.load_res(bg_path) as Texture2D
	bg.centered = false
	bg.z_index = -2
	root.add_child(bg)
	bg.owner = root


static func _build_kinn(ts: TileSet) -> void:
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("KInn", ts, 20, 16)
	var root: Node2D = m["root"]
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.5)
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]
	_apply_layered_room_bg(m, "res://assets/art/interior/layered/kinn_bg.png", 320, 256)

	MapBuilderHelper.add_bed(root, "RestBed", Vector2(258, 174))
	MapBuilderHelper.add_npc(ysorted, root, "BuLaras", "npc_laras", "res://assets/art/npc/npc_sheet_in1.png", "res://data/dialogues/laras_greet.tres", Vector2(150, 96), "down")
	MapBuilderHelper.add_chest(ysorted, root, "KInnChest", &"kinn_c1", &"grilled_fish", 2, 35, Vector2(68, 92))

	MapBuilderHelper.add_borders(root, [
		Rect2(0, 0, 320, 62), Rect2(0, 0, 16, 256), Rect2(304, 0, 16, 256),
		Rect2(0, 238, 140, 18), Rect2(180, 238, 140, 18),
		Rect2(110, 104, 96, 24), Rect2(264, 152, 30, 44),
		Rect2(44, 144, 52, 42), Rect2(24, 108, 18, 46),
	])
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(160, 206))
	MapBuilderHelper.add_portal(root, "ToKPasar", Vector2(160, 244), "res://maps/kpasar.tscn", &"from_kinn", Vector2(44, 18))
	MapBuilderHelper.save_scene(root, "res://maps/interiors/kinn.tscn")


static func _build_arsip(ts: TileSet) -> void:
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("Arsip", ts, 20, 16)
	var root: Node2D = m["root"]
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.5)
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]
	_apply_layered_room_bg(m, "res://assets/art/interior/layered/arsip_bg.png", 320, 256)

	MapBuilderHelper.add_npc(ysorted, root, "Arsiparis", "npc_archivist", "res://assets/art/npc/npc_sheet_ar1.png", "res://data/dialogues/archivist_greet.tres", Vector2(160, 98), "down")
	MapBuilderHelper.add_chest(ysorted, root, "ArsipChest", &"arsip_c1", &"shard", 3, 60, Vector2(252, 128))

	MapBuilderHelper.add_borders(root, [
		Rect2(0, 0, 320, 62), Rect2(0, 0, 16, 256), Rect2(304, 0, 16, 256),
		Rect2(0, 238, 140, 18), Rect2(180, 238, 140, 18),
		Rect2(118, 108, 84, 22), Rect2(40, 156, 56, 42), Rect2(224, 156, 56, 42),
	])
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(160, 206))
	MapBuilderHelper.add_portal(root, "ToKAkademi", Vector2(160, 244), "res://maps/kakademi.tscn", &"from_arsip", Vector2(44, 18))
	MapBuilderHelper.save_scene(root, "res://maps/interiors/arsip.tscn")


static func _build_cathedral_hall(ts: TileSet) -> void:
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("CathedralHall", ts, 20, 16)
	var root: Node2D = m["root"]
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.5)
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]
	_apply_layered_room_bg(m, "res://assets/art/interior/layered/cathedral_hall_bg.png", 320, 256)

	var holy_items: Array[StringName] = [&"potion", &"hi_potion", &"ether", &"honey"]
	MapBuilderHelper.add_npc(
		ysorted, root, "PendetaKatedral", "npc_vaelen",
		"res://assets/art/npc/npc_mc_tp1.png",
		"res://data/dialogues/cathedral_priest_greet.tres",
		Vector2(160, 114), "down", 0.0,
		&"cathedral_sanctum", "ui_shop_cathedral", holy_items
	)
	MapBuilderHelper.add_chest(ysorted, root, "CathedralChest", &"cathedral_c1", &"hi_potion", 2, 75, Vector2(258, 96))

	MapBuilderHelper.add_borders(root, [
		Rect2(0, 0, 320, 62), Rect2(0, 0, 16, 256), Rect2(304, 0, 16, 256),
		Rect2(0, 238, 140, 18), Rect2(180, 238, 140, 18),
		Rect2(128, 78, 64, 24), Rect2(92, 70, 14, 24), Rect2(214, 70, 14, 24),
		Rect2(38, 136, 76, 12), Rect2(38, 164, 76, 12), Rect2(38, 192, 76, 12),
		Rect2(206, 136, 76, 12), Rect2(206, 164, 76, 12), Rect2(206, 192, 76, 12),
	])
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(160, 206))
	MapBuilderHelper.add_portal(root, "ToKPermukiman", Vector2(160, 244), "res://maps/kpermukiman.tscn", &"from_cathedral", Vector2(44, 18))
	MapBuilderHelper.save_scene(root, "res://maps/interiors/cathedral_hall.tscn")


static func _add_interior_clue_area(parent: Node, owner_root: Node, clue_id: String, title_text: String, pos: Vector2, radius: float = 28.0) -> void:
	var ia: WorldPropInteractable = WorldPropInteractable.new()
	ia.name = "EnvInteractable"
	ia.position = pos
	ia.configure("clue", clue_id, title_text, "", radius)
	parent.add_child(ia)
	ia.owner = owner_root


static func _build_balai_dewan(ts: TileSet) -> void:
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("BalaiDewanHall", ts, 20, 16)
	var root: Node2D = m["root"]
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.5)
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]
	_apply_layered_room_bg(m, "res://assets/art/interior/layered/balai_dewan_bg.png", 320, 256)

	_add_interior_clue_area(ysorted, root, "council_ledger", "Berkas Pajak Serikat Dagang", Vector2(160, 126), 30.0)
	MapBuilderHelper.add_npc(
		ysorted, root, "JuruTulisDewan", "npc_council_scribe",
		"res://assets/art/npc/npc_sheet_pm1.png",
		"res://data/dialogues/council_scribe_greet.tres",
		Vector2(160, 134), "down"
	)
	MapBuilderHelper.add_chest(ysorted, root, "CouncilChest", &"balai_dewan_c1", &"ether", 1, 65, Vector2(256, 124))

	MapBuilderHelper.add_borders(root, [
		Rect2(0, 0, 320, 62), Rect2(0, 0, 16, 256), Rect2(304, 0, 16, 256),
		Rect2(0, 238, 140, 18), Rect2(180, 238, 140, 18),
		Rect2(108, 92, 104, 28), Rect2(84, 76, 14, 24), Rect2(222, 76, 14, 24),
		Rect2(40, 154, 64, 12), Rect2(40, 184, 64, 12),
		Rect2(216, 154, 64, 12), Rect2(216, 184, 64, 12),
	])
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(160, 206))
	MapBuilderHelper.add_portal(root, "ToKPermukiman", Vector2(160, 244), "res://maps/kpermukiman.tscn", &"from_balai_dewan", Vector2(44, 18))
	MapBuilderHelper.save_scene(root, "res://maps/interiors/balai_dewan.tscn")


static func _build_garnisun_hall(ts: TileSet) -> void:
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("GarnisunHall", ts, 20, 16)
	var root: Node2D = m["root"]
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.5)
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]
	_apply_layered_room_bg(m, "res://assets/art/interior/layered/garnisun_hall_bg.png", 320, 256)

	MapBuilderHelper.add_bed(root, "RestBed", Vector2(256, 156))
	_add_interior_clue_area(ysorted, root, "garrison_tactics", "Peta Patroli Benua", Vector2(160, 174), 30.0)
	MapBuilderHelper.add_npc(
		ysorted, root, "SersanBima", "npc_garrison_qm",
		"res://assets/art/npc/npc_mc_guard.png",
		"res://data/dialogues/garrison_qm_greet.tres",
		Vector2(158, 96), "down"
	)
	MapBuilderHelper.add_chest(ysorted, root, "GarnisunChest", &"garnisun_c1", &"potion", 2, 55, Vector2(64, 178))

	MapBuilderHelper.add_borders(root, [
		Rect2(0, 0, 320, 62), Rect2(0, 0, 16, 256), Rect2(304, 0, 16, 256),
		Rect2(0, 238, 140, 18), Rect2(180, 238, 140, 18),
		Rect2(130, 124, 60, 48), Rect2(266, 134, 30, 44),
		Rect2(26, 102, 18, 42), Rect2(26, 206, 40, 20), Rect2(264, 204, 14, 24),
	])
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(160, 206))
	MapBuilderHelper.add_portal(root, "ToKGate", Vector2(160, 244), "res://maps/kgate.tscn", &"from_garrison", Vector2(44, 18))
	MapBuilderHelper.save_scene(root, "res://maps/interiors/garnisun_hall.tscn")


static func _build_clinic_kitchen(ts: TileSet) -> void:
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("ClinicKitchenHall", ts, 20, 16)
	var root: Node2D = m["root"]
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.5)
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]
	_apply_layered_room_bg(m, "res://assets/art/interior/layered/clinic_kitchen_bg.png", 320, 256)

	var cook_spot: CookingSpot = CookingSpot.new()
	cook_spot.name = "ClinicCookingSpot"
	cook_spot.position = Vector2(40, 96)
	cook_spot.station_title_key = "ui_cook_clinic_title"
	cook_spot.interact_radius = 28.0
	ysorted.add_child(cook_spot)
	cook_spot.owner = root

	MapBuilderHelper.add_bed(root, "RestBed", Vector2(256, 100))
	MapBuilderHelper.add_npc(
		ysorted, root, "PerawatSari", "npc_clinic_nurse",
		"res://assets/art/npc/npc_mc_lestari.png",
		"res://data/dialogues/clinic_nurse_greet.tres",
		Vector2(182, 96), "down"
	)
	MapBuilderHelper.add_chest(ysorted, root, "ClinicChest", &"clinic_c1", &"honey", 2, 40, Vector2(64, 134))

	MapBuilderHelper.add_borders(root, [
		Rect2(0, 0, 320, 62), Rect2(0, 0, 16, 256), Rect2(304, 0, 16, 256),
		Rect2(0, 238, 140, 18), Rect2(180, 238, 140, 18),
		Rect2(24, 56, 34, 30), Rect2(28, 164, 58, 28),
		Rect2(26, 202, 38, 22), Rect2(266, 76, 30, 104), Rect2(216, 108, 42, 24),
	])
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(160, 206))
	MapBuilderHelper.add_portal(root, "ToKPermukiman", Vector2(160, 244), "res://maps/kpermukiman.tscn", &"from_clinic", Vector2(44, 18))
	MapBuilderHelper.save_scene(root, "res://maps/interiors/clinic_kitchen.tscn")


static func _build_arena(ts: TileSet) -> void:
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("Arena", ts, 28, 22)
	var root: Node2D = m["root"]
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.25)
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]
	_apply_layered_room_bg(m, "res://assets/art/interior/layered/arena_bg.png", 448, 352)

	MapBuilderHelper.add_enemy(ysorted, root, "ArenaChamp", "slaver_captain", Vector2(224, 132))
	MapBuilderHelper.add_enemy(ysorted, root, "ArenaGuard1", "slaver", Vector2(145, 190))
	MapBuilderHelper.add_enemy(ysorted, root, "ArenaGuard2", "slaver", Vector2(305, 190))

	MapBuilderHelper.add_borders(root, [
		Rect2(0, 0, 448, 66), Rect2(0, 0, 18, 352), Rect2(430, 0, 18, 352),
		Rect2(0, 336, 198, 16), Rect2(250, 336, 198, 16),
		Rect2(48, 82, 14, 24), Rect2(386, 82, 14, 24),
		Rect2(48, 280, 14, 24), Rect2(386, 280, 14, 24),
		Rect2(24, 152, 26, 26), Rect2(398, 152, 26, 26),
		Rect2(24, 228, 18, 44), Rect2(406, 228, 18, 44),
	])
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(224, 300))
	MapBuilderHelper.add_portal(root, "ToKBawah", Vector2(224, 340), "res://maps/kbawah.tscn", &"from_arena", Vector2(48, 18))
	var trial_ctrl: Node = Node.new()
	trial_ctrl.name = "ArenaTrialController"
	trial_ctrl.set_script(MapBuilderHelper.load_res("res://systems/world/arena_trial_controller.gd"))
	root.add_child(trial_ctrl)
	trial_ctrl.owner = root
	MapBuilderHelper.save_scene(root, "res://maps/interiors/arena.tscn")

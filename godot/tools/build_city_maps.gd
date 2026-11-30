class_name CityMapsBuilder
extends RefCounted


static func build_all(ts: TileSet, buildings: Dictionary) -> void:
	_build_kgate(ts, buildings)
	_build_kpasar(ts, buildings)
	_build_kpermukiman(ts, buildings)
	_build_kakademi(ts, buildings)
	_build_kbawah(ts, buildings)
	_build_kinn(ts)
	_build_arsip(ts)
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
	var x: float = x_start
	var idx: int = 0
	while x <= x_end:
		MapBuilderHelper.add_prop(ysorted, root, "%sH_%d" % [prefix, idx], "res://assets/art/buildings/sp_b_citywall_h.png", Vector2(x, y), Vector2(104, 22))
		x += 104.0
		idx += 1
	if x - 104.0 < x_end - 16.0:
		MapBuilderHelper.add_prop(ysorted, root, "%sH_%d" % [prefix, idx], "res://assets/art/buildings/sp_b_citywall_h.png", Vector2(x_end, y), Vector2(104, 22))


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
		var col: Vector2 = Vector2.ZERO if idx % 4 < 2 else Vector2(14, 8)
		MapBuilderHelper.add_prop(ysorted, root, "%s_%d" % [prefix, idx], tex, positions[idx], col)


static func _add_ground_prop(ysorted: Node2D, root: Node, node_name: String, tex_path: String, pos: Vector2) -> void:
	var spr: Sprite2D = Sprite2D.new()
	spr.name = node_name
	spr.texture = MapBuilderHelper.load_res(tex_path) as Texture2D
	spr.position = pos
	spr.z_index = -1
	ysorted.add_child(spr)
	spr.owner = root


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

	# Tembok benteng selatan + gerbang utama + menara sudut & tembok samping
	_place_building(ysorted, root, buildings, "gatehouse", "Gatehouse", Vector2(1300, 700))
	_place_building(ysorted, root, buildings, "citywall_l", "CityWallL", Vector2(969, 696))
	_place_building(ysorted, root, buildings, "citywall_r", "CityWallR", Vector2(1630, 696))
	_add_wall_tower(ysorted, root, "GateWallTowerW", Vector2(724, 702))
	_add_wall_tower(ysorted, root, "GateWallTowerE", Vector2(1862, 702))
	_add_wall_run_v(ysorted, root, "GateWallSideW", 724.0, 24.0, 668.0)
	_add_wall_run_v(ysorted, root, "GateWallSideE", 1862.0, 24.0, 668.0)

	# Pohon cemara/pinus mengapit jalan masuk luar gerbang selatan
	for pp: Vector2 in [
		Vector2(1170, 795), Vector2(1110, 845), Vector2(1210, 860),
		Vector2(1430, 795), Vector2(1490, 845), Vector2(1390, 860),
		Vector2(1010, 815), Vector2(1590, 815),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "GatePine_%d_%d" % [int(pp.x), int(pp.y)], "res://assets/art/nature/tree_pine.png", pp, Vector2(20, 12))

	# Sisi Kiri Jalan Raya (Dalam Gerbang): Tavern, meja luar, sakura, sumur, blok rumah padat
	_place_building(ysorted, root, buildings, "tavern", "SouthTavern", Vector2(1000, 560))
	MapBuilderHelper.add_prop(ysorted, root, "TavernTable1", "res://assets/art/props/prop_outdoor_table.png", Vector2(930, 622), Vector2(34, 16))
	MapBuilderHelper.add_prop(ysorted, root, "TavernTable2", "res://assets/art/props/prop_outdoor_table.png", Vector2(1005, 622), Vector2(34, 16))
	MapBuilderHelper.add_prop(ysorted, root, "TavernTable3", "res://assets/art/props/prop_outdoor_table.png", Vector2(1080, 622), Vector2(34, 16))
	MapBuilderHelper.add_prop(ysorted, root, "GateSakuraW1", "res://assets/art/nature/tree_sakura.png", Vector2(822, 636), Vector2(22, 12))
	MapBuilderHelper.add_prop(ysorted, root, "GateSakuraW2", "res://assets/art/nature/tree_sakura.png", Vector2(1152, 636), Vector2(22, 12))
	_place_building(ysorted, root, buildings, "well", "GateWell", Vector2(1196, 442))
	_add_modular_house(ysorted, root, "SouthWorkshopW", Vector2(820, 495), {"base_variant": 1, "wing_mode": 0, "roof_color": 4, "flip_h": false})
	_add_modular_house(ysorted, root, "SouthGuildHallW", Vector2(1070, 355), {"base_variant": 10, "wing_mode": 0, "roof_color": 1, "awning_color": 1, "shop_sign": 2})
	_place_building(ysorted, root, buildings, "barak_bayaran", "BarakBayaran", Vector2(860, 342))
	_add_modular_house(ysorted, root, "SouthRowW1", Vector2(870, 195), {"base_variant": 5, "wing_variant": 0, "wing_mode": 3, "roof_color": 3, "awning_color": 2})
	_add_modular_house(ysorted, root, "SouthRowW2", Vector2(1095, 190), {"base_variant": 7, "wing_variant": 6, "wing_mode": 1, "roof_color": 6, "shop_sign": 3, "flip_h": true})
	MapBuilderHelper.add_prop(ysorted, root, "SouthWoodW", "res://assets/art/props/prop_woodpile.png", Vector2(785, 558), Vector2(40, 14))
	MapBuilderHelper.add_prop(ysorted, root, "SouthCratesW", "res://assets/art/buildings/sp_b_acad_crates.png", Vector2(960, 422), Vector2(36, 14))

	# Sisi Kanan Jalan Raya (Dalam Gerbang): Kandang kuda, kemah, taman berpagar & blok rumah modular asli
	_place_building(ysorted, root, buildings, "gar_stable", "GarStable", Vector2(1510, 588))
	_place_building(ysorted, root, buildings, "gar_pen", "GarPen", Vector2(1684, 620))
	_place_building(ysorted, root, buildings, "camp_tent", "GateTent1", Vector2(1765, 495))
	_place_building(ysorted, root, buildings, "camp_tent", "GateTent2", Vector2(1670, 480))
	_add_modular_house(ysorted, root, "SouthCottageE1", Vector2(1525, 325), {"base_variant": 0, "wing_mode": 0, "roof_color": 4, "flip_h": true})
	_add_modular_house(ysorted, root, "SouthHouseE2", Vector2(1735, 330), {"base_variant": 8, "wing_variant": 2, "wing_mode": 2, "roof_color": 1, "awning_color": 4})
	_add_modular_house(ysorted, root, "SouthRowE1", Vector2(1495, 185), {"base_variant": 9, "wing_variant": 5, "wing_mode": 1, "roof_color": 2, "flip_h": false})
	_add_modular_house(ysorted, root, "SouthRowE2", Vector2(1730, 185), {"base_variant": 6, "wing_variant": 1, "wing_mode": 3, "roof_color": 5, "awning_color": 3})
	# Taman berpagar hijau kanan-tengah (seperti area taman bermain di referensi)
	MapBuilderHelper.add_prop(ysorted, root, "ParkFenceS1", "res://assets/art/props/gpt_city_fence.png", Vector2(1485, 432), Vector2(40, 10))
	MapBuilderHelper.add_prop(ysorted, root, "ParkFenceS2", "res://assets/art/props/gpt_city_fence.png", Vector2(1575, 432), Vector2(40, 10))
	MapBuilderHelper.add_prop(ysorted, root, "ParkBenchE", "res://assets/art/props/benchWood.png", Vector2(1530, 390), Vector2(36, 10))
	MapBuilderHelper.add_prop(ysorted, root, "StableHayE", "res://assets/art/buildings/sp_b_gar_hayrack.png", Vector2(1775, 622), Vector2(54, 18))
	_add_garden_cluster(ysorted, root, "GateParkDeco", [
		Vector2(1465, 375), Vector2(1595, 375), Vector2(1475, 408), Vector2(1585, 408),
		Vector2(785, 662), Vector2(865, 662), Vector2(1115, 662), Vector2(1430, 662),
	])
	_add_wall_banners(ysorted, root, "GateWallBan", [840.0, 1060.0, 1520.0, 1740.0], 710.0)
	_add_horse_cart(ysorted, root, "CityHorseCart", Vector2(1420, 470), [Vector2(1420, 470), Vector2(1380, 470), Vector2(1380, 625)])

	# Halaman Garnisun Barat (luar tembok barat, terhubung lewat celah tembok y=330..450)
	_place_building(ysorted, root, buildings, "gar_hall", "GarHall", Vector2(380, 222))
	_place_building(ysorted, root, buildings, "gar_barracks", "GarBarracksW", Vector2(150, 342))
	_place_building(ysorted, root, buildings, "gar_barracks2", "GarBarracksE", Vector2(580, 342))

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

	# Lampu, spanduk & properti jalan raya utama (x=1225..1375)
	for ly: float in [180.0, 360.0, 540.0, 745.0]:
		MapBuilderHelper.add_prop(ysorted, root, "GateLampL_%d" % int(ly), "res://assets/art/props/gpt_city_lamp.png", Vector2(1228, ly), Vector2(10, 8))
		MapBuilderHelper.add_prop(ysorted, root, "GateLampR_%d" % int(ly), "res://assets/art/props/gpt_city_lamp.png", Vector2(1372, ly), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "GateBannerL", "res://assets/art/props/gpt_city_banner.png", Vector2(1258, 600), Vector2.ZERO)
	MapBuilderHelper.add_prop(ysorted, root, "GateBannerR", "res://assets/art/props/gpt_city_banner.png", Vector2(1342, 600), Vector2.ZERO)
	MapBuilderHelper.add_prop(ysorted, root, "GateBannerSmL", "res://assets/art/props/gpt_city_banner_sm.png", Vector2(1196, 742), Vector2(10, 6))
	MapBuilderHelper.add_prop(ysorted, root, "GateBannerSmR", "res://assets/art/props/gpt_city_banner_sm.png", Vector2(1404, 742), Vector2(10, 6))
	MapBuilderHelper.add_prop(ysorted, root, "GateBoard", "res://assets/art/props/gpt_city_board.png", Vector2(1198, 652), Vector2(28, 12))
	MapBuilderHelper.add_prop(ysorted, root, "GateCart", "res://assets/art/props/gpt_city_cart.png", Vector2(1610, 515), Vector2(32, 16))
	MapBuilderHelper.add_prop(ysorted, root, "GateFlowerW", "res://assets/art/props/gpt_city_flower_w.png", Vector2(1248, 760), Vector2.ZERO)
	MapBuilderHelper.add_prop(ysorted, root, "GateFlowerP", "res://assets/art/props/gpt_city_flower_p.png", Vector2(1352, 760), Vector2.ZERO)
	MapBuilderHelper.add_prop(ysorted, root, "GateRockL", "res://assets/art/nature/gpt_city_rock_lg.png", Vector2(930, 835), Vector2(32, 16))
	MapBuilderHelper.add_prop(ysorted, root, "GateRockR", "res://assets/art/nature/gpt_city_rock_sm.png", Vector2(1670, 835), Vector2(24, 12))

	MapBuilderHelper.add_shrine(ysorted, root, Vector2(1205, 550))
	MapBuilderHelper.add_chest(ysorted, root, "KGateChest1", &"kgate_c1", &"hi_potion", 1, 70, Vector2(1785, 595))

	MapBuilderHelper.add_npc(ysorted, root, "KaptenBratasena", "npc_bratasena", "res://assets/art/npc/npc_sheet_gk1.png", "res://data/dialogues/bratasena_greet.tres", Vector2(410, 265), "down")
	MapBuilderHelper.add_npc(ysorted, root, "PrajuritAnggara", "npc_anggara", "res://assets/art/npc/npc_mc_gk2.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(330, 500), "down", 16.0)
	MapBuilderHelper.add_npc(ysorted, root, "PemanahRaka", "npc_raka_archer", "res://assets/art/npc/npc_sheet_gk3.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(380, 590), "down")
	MapBuilderHelper.add_npc(ysorted, root, "PakSardi", "npc_sardi", "res://assets/art/npc/npc_mc_gk4.png", "res://data/dialogues/citizen_greet.tres", Vector2(1470, 640), "down")
	MapBuilderHelper.add_npc(ysorted, root, "PerekrutBayaran", "npc_merc", "res://assets/art/npc/npc_sheet_merc1.png", "res://data/dialogues/merc_greet.tres", Vector2(910, 395), "down")
	MapBuilderHelper.add_npc(ysorted, root, "BudiKurir", "npc_courier", "res://assets/art/npc/npc_sheet_courier.png", "res://data/dialogues/courier_greet.tres", Vector2(1130, 590), "down", 12.0)
	MapBuilderHelper.add_npc(ysorted, root, "PenjagaGerbangL", "npc_guard_name", "res://assets/art/npc/npc_mc_guard_spear.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(1256, 742), "down")
	MapBuilderHelper.add_npc(ysorted, root, "PenjagaGerbangR", "npc_guard_name", "res://assets/art/npc/npc_mc_guard_spear.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(1344, 742), "down")

	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(1300, 740))
	MapBuilderHelper.add_spawn(spawns, root, "FromRoad", &"from_road", Vector2(1300, 825))
	MapBuilderHelper.add_spawn(spawns, root, "FromKPasar", &"from_kpasar", Vector2(1300, 62))
	MapBuilderHelper.add_portal(root, "ToRoad", Vector2(1300, 882), "res://maps/road.tscn", &"from_kgate")
	MapBuilderHelper.add_portal(root, "ToKPasar", Vector2(1300, 14), "res://maps/kpasar.tscn", &"from_kgate")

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

	# Alun-Alun Air Mancur Pusat
	_place_building(ysorted, root, buildings, "fountain", "PasarFountain", Vector2(800, 620))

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

	# Kios pasar warna-warni mengelilingi alun-alun air mancur (4 kuadran + kios sudut)
	var stalls: Array[Array] = [
		["market_stall", "StallNW1", Vector2(365, 485)],
		["stall_food", "StallNW2", Vector2(475, 478)],
		["stall_potion", "StallNW3", Vector2(585, 485)],
		["market_stall", "StallNW4", Vector2(655, 435)],
		["stall_weapon", "StallNE1", Vector2(1015, 485)],
		["stall_scroll", "StallNE2", Vector2(1125, 478)],
		["market_stall", "StallNE3", Vector2(1235, 485)],
		["market_stall", "StallNE4", Vector2(945, 435)],
		["stall_butcher", "StallSW1", Vector2(365, 765)],
		["stall_food", "StallSW2", Vector2(475, 772)],
		["stall_scroll", "StallSW3", Vector2(585, 765)],
		["market_stall", "StallSW4", Vector2(660, 815)],
		["stall_potion", "StallSE1", Vector2(1015, 765)],
		["stall_weapon", "StallSE2", Vector2(1125, 772)],
		["stall_butcher", "StallSE3", Vector2(1235, 765)],
		["market_stall", "StallSE4", Vector2(940, 815)],
	]
	for st: Array in stalls:
		_place_building(ysorted, root, buildings, st[0], st[1], st[2])

	# Blok rumah & ruko modular pixel-art asli (gabungan sayap + variasi warna atap & kanopi)
	var mod_pasar: Array[Array] = [
		["PasarModN1", Vector2(265, 275), {"base_variant": 5, "wing_variant": 0, "wing_mode": 1, "roof_color": 1, "awning_color": 1}],
		["PasarModN2", Vector2(445, 288), {"base_variant": 6, "wing_variant": 8, "wing_mode": 3, "roof_color": 2, "awning_color": 2, "shop_sign": 3}],
		["PasarInnBldg", Vector2(615, 278), {"base_variant": 10, "wing_mode": 0, "roof_color": 6, "awning_color": 1, "shop_sign": 1}],
		["PasarModN4", Vector2(985, 278), {"base_variant": 7, "wing_variant": 9, "wing_mode": 2, "roof_color": 2, "awning_color": 4, "shop_sign": 4}],
		["PasarModN5", Vector2(1165, 258), {"base_variant": 1, "wing_variant": 5, "wing_mode": 1, "roof_color": 4, "awning_color": 3, "flip_h": true}],
		["PasarModN6", Vector2(1340, 258), {"base_variant": 8, "wing_variant": 0, "wing_mode": 3, "roof_color": 1, "awning_color": 5, "shop_sign": 2}],
		["PasarModS1", Vector2(300, 1005), {"base_variant": 0, "wing_variant": 6, "wing_mode": 1, "roof_color": 4, "awning_color": 4}],
		["PasarModS2", Vector2(475, 1022), {"base_variant": 7, "wing_variant": 5, "wing_mode": 2, "roof_color": 1, "awning_color": 1, "shop_sign": 2}],
		["PasarModS3", Vector2(635, 1000), {"base_variant": 9, "wing_variant": 1, "wing_mode": 3, "roof_color": 3, "awning_color": 2, "flip_h": true}],
		["PasarModS4", Vector2(965, 1000), {"base_variant": 5, "wing_variant": 8, "wing_mode": 1, "roof_color": 1, "awning_color": 3, "shop_sign": 3}],
		["PasarModS5", Vector2(1125, 1022), {"base_variant": 6, "wing_variant": 2, "wing_mode": 2, "roof_color": 6, "awning_color": 5}],
		["PasarModS6", Vector2(1300, 1005), {"base_variant": 8, "wing_variant": 7, "wing_mode": 1, "roof_color": 2, "awning_color": 2}],
		["PasarModW1", Vector2(165, 485), {"base_variant": 0, "wing_variant": 5, "wing_mode": 2, "roof_color": 3, "awning_color": 2}],
		["PasarModW2", Vector2(165, 818), {"base_variant": 6, "wing_variant": 1, "wing_mode": 3, "roof_color": 1, "awning_color": 4, "shop_sign": 1}],
		["PasarModE1", Vector2(1435, 485), {"base_variant": 7, "wing_variant": 9, "wing_mode": 2, "roof_color": 2, "awning_color": 5, "shop_sign": 4}],
		["PasarModE2", Vector2(1435, 818), {"base_variant": 8, "wing_variant": 0, "wing_mode": 1, "roof_color": 5, "awning_color": 3}],
	]
	for mp: Array in mod_pasar:
		_add_modular_house(ysorted, root, mp[0], mp[1], mp[2])

	# Properti mikro alun-alun & jalan pasar (pot tanaman, peti, bunga, lampu, spanduk)
	for pl: Vector2 in [
		Vector2(695, 475), Vector2(905, 475), Vector2(695, 765), Vector2(905, 765),
		Vector2(305, 550), Vector2(1295, 550), Vector2(305, 705), Vector2(1295, 705),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "Planter_%d_%d" % [int(pl.x), int(pl.y)], "res://assets/art/props/planter.png", pl, Vector2(20, 10))
	MapBuilderHelper.add_prop(ysorted, root, "PasarCratesW", "res://assets/art/buildings/sp_b_acad_crates.png", Vector2(315, 435), Vector2(36, 14))
	MapBuilderHelper.add_prop(ysorted, root, "PasarCratesE", "res://assets/art/buildings/sp_b_acad_crates.png", Vector2(1285, 435), Vector2(36, 14))
	_add_garden_cluster(ysorted, root, "PasarFlower", [
		Vector2(730, 565), Vector2(870, 565), Vector2(730, 675), Vector2(870, 675),
		Vector2(675, 165), Vector2(925, 165), Vector2(700, 1075), Vector2(900, 1075),
	])

	# Lampu jalan, bangku taman & spanduk merah di sepanjang jalan utama + alun-alun
	for lp: Vector2 in [
		Vector2(695, 535), Vector2(905, 535), Vector2(695, 705), Vector2(905, 705),
		Vector2(720, 220), Vector2(880, 220), Vector2(720, 960), Vector2(880, 960),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "Lamp_%d_%d" % [int(lp.x), int(lp.y)], "res://assets/art/props/gpt_city_lamp2.png", lp, Vector2(10, 8))
	for bp: Vector2 in [Vector2(720, 360), Vector2(880, 360), Vector2(720, 850), Vector2(880, 850)]:
		MapBuilderHelper.add_prop(ysorted, root, "Banner_%d_%d" % [int(bp.x), int(bp.y)], "res://assets/art/props/gpt_city_banner_sm.png", bp, Vector2(10, 6))
	MapBuilderHelper.add_prop(ysorted, root, "PlazaBenchW", "res://assets/art/props/bench.png", Vector2(695, 620), Vector2(36, 10))
	MapBuilderHelper.add_prop(ysorted, root, "PlazaBenchE", "res://assets/art/props/bench.png", Vector2(905, 620), Vector2(36, 10))

	MapBuilderHelper.add_shrine(ysorted, root, Vector2(800, 445))
	MapBuilderHelper.add_chest(ysorted, root, "KPasarChest1", &"kpasar_c1", &"ether", 2, 90, Vector2(496, 945))

	var city_market_items: Array[StringName] = [&"potion", &"hi_potion", &"ether", &"grilled_fish", &"shard"]
	var city_smith_items: Array[StringName] = [&"steel_sword", &"crystal_sword", &"iron_spear", &"battle_axe", &"iron_chainmail", &"stone_armor"]
	MapBuilderHelper.add_npc(ysorted, root, "PedagangKota", "npc_city_merchant", "res://assets/art/npc/npc_sheet_ps1.png", "res://data/dialogues/city_market_greet.tres", Vector2(655, 520), "down", 0.0, &"city_market", "ui_shop_city_market", city_market_items)
	MapBuilderHelper.add_npc(ysorted, root, "PandaiBesiKota", "npc_city_smith", "res://assets/art/npc/npc_sheet_smith.png", "res://data/dialogues/city_smith_greet.tres", Vector2(945, 520), "down", 0.0, &"city_smith", "ui_shop_city_smith", city_smith_items)
	MapBuilderHelper.add_npc(ysorted, root, "JuruLelangBastian", "npc_bastian", "res://assets/art/npc/npc_mc_elder.png", "res://data/dialogues/bastian_greet.tres", Vector2(740, 355), "down")
	MapBuilderHelper.add_npc(ysorted, root, "WargaPasar", "npc_citizen", "res://assets/art/npc/npc_sheet_ps2.png", "res://data/dialogues/citizen_greet.tres", Vector2(650, 725), "down", 18.0)
	MapBuilderHelper.add_npc(ysorted, root, "PenjagaPasar", "npc_guard_name", "res://assets/art/npc/npc_mc_guard_spear.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(1470, 620), "left")

	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(800, 730))
	MapBuilderHelper.add_spawn(spawns, root, "FromKGate", &"from_kgate", Vector2(800, 1138))
	MapBuilderHelper.add_spawn(spawns, root, "FromKAkademi", &"from_kakademi", Vector2(800, 140))
	MapBuilderHelper.add_spawn(spawns, root, "FromKBawah", &"from_kbawah", Vector2(62, 620))
	MapBuilderHelper.add_spawn(spawns, root, "FromKPermukiman", &"from_kpermukiman", Vector2(1538, 620))
	MapBuilderHelper.add_spawn(spawns, root, "FromKInn", &"from_kinn", Vector2(632, 312))

	MapBuilderHelper.add_portal(root, "ToKGate", Vector2(800, 1186), "res://maps/kgate.tscn", &"from_kpasar")
	MapBuilderHelper.add_portal(root, "ToKAkademi", Vector2(800, 14), "res://maps/kakademi.tscn", &"from_kpasar")
	MapBuilderHelper.add_portal(root, "ToKBawah", Vector2(14, 620), "res://maps/kbawah.tscn", &"from_kpasar", Vector2(22, 60))
	MapBuilderHelper.add_portal(root, "ToKPermukiman", Vector2(1586, 620), "res://maps/kpermukiman.tscn", &"from_kpasar", Vector2(22, 60))
	MapBuilderHelper.add_portal(root, "DoorKInn", Vector2(632, 276), "res://maps/interiors/kinn.tscn", &"default", Vector2(28, 16))

	MapBuilderHelper.add_open_tree_border(ysorted, root, &"kpasar", 1600, 1200, 130, "big", "tall")
	MapBuilderHelper.populate_nature_and_deco(m, &"kpasar", &"city", [Vector2(800, 620), Vector2(800, 445)], [Rect2(300, 400, 1000, 470)])
	MapBuilderHelper.add_open_borders(root, &"kpasar")
	MapBuilderHelper.save_scene(root, "res://maps/kpasar.tscn")


static func _build_kpermukiman(ts: TileSet, buildings: Dictionary) -> void:
	var cols: int = 88
	var rows: int = 62
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("KPermukiman", ts, cols, rows)
	var root: Node2D = m["root"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]

	MapBuilderHelper.build_ground_from_custom_png(m, &"kpermukiman", &"city", true)

	# Manor Bangsawan + Taman Formal Rimbun (air mancur, sakura, wisteria, pagar tanaman keliling, bunga)
	_place_building(ysorted, root, buildings, "noble_manor", "NobleManor", Vector2(700, 255))
	_place_building(ysorted, root, buildings, "acad_fountain", "GardenFountain", Vector2(700, 475))
	for sp: Vector2 in [Vector2(525, 380), Vector2(875, 380), Vector2(505, 195), Vector2(895, 195)]:
		MapBuilderHelper.add_prop(ysorted, root, "GardenSakura_%d_%d" % [int(sp.x), int(sp.y)], "res://assets/art/nature/tree_sakura.png", sp, Vector2(22, 12))
	MapBuilderHelper.add_prop(ysorted, root, "GardenWisteriaW", "res://assets/art/nature/tree_wisteria.png", Vector2(545, 560), Vector2(20, 12))
	MapBuilderHelper.add_prop(ysorted, root, "GardenWisteriaE", "res://assets/art/nature/tree_wisteria.png", Vector2(855, 560), Vector2(20, 12))
	for hp: Vector2 in [
		Vector2(525, 318), Vector2(598, 318), Vector2(802, 318), Vector2(875, 318),
		Vector2(525, 605), Vector2(598, 605), Vector2(802, 605), Vector2(875, 605),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "GardenHedge_%d_%d" % [int(hp.x), int(hp.y)], "res://assets/art/props/prop_garden_hedge.png", hp, Vector2(56, 14))
	for cp: Vector2 in [Vector2(628, 345), Vector2(772, 345), Vector2(628, 565), Vector2(772, 565)]:
		MapBuilderHelper.add_prop(ysorted, root, "GardenCypress_%d_%d" % [int(cp.x), int(cp.y)], "res://assets/art/buildings/sp_b_acad_cypress.png", cp, Vector2(12, 8))
	_add_garden_cluster(ysorted, root, "PermGardenFl", [
		Vector2(565, 365), Vector2(835, 365), Vector2(585, 425), Vector2(815, 425),
		Vector2(585, 535), Vector2(815, 535), Vector2(545, 250), Vector2(855, 250),
		Vector2(505, 440), Vector2(895, 440), Vector2(1110, 440), Vector2(1265, 440),
	])

	# Katedral / Gereja Kaca Patri di sisi Timur + Klinik Putih berpalang merah di selatannya
	_place_building(ysorted, root, buildings, "cathedral", "LuminaCathedral", Vector2(1185, 505))
	_add_modular_house(ysorted, root, "EastClinicHall", Vector2(1185, 765), {"base_variant": 10, "wing_mode": 0, "roof_color": 3, "shop_sign": 5})

	# Pemakaman Berpagar Besi di pojok Timur Laut
	_place_building(ysorted, root, buildings, "mausoleum", "EastMausoleum", Vector2(1185, 195))
	for tp: Vector2 in [
		Vector2(1065, 165), Vector2(1110, 165), Vector2(1260, 165), Vector2(1305, 165),
		Vector2(1065, 230), Vector2(1110, 230), Vector2(1260, 230), Vector2(1305, 230),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "Tomb_%d_%d" % [int(tp.x), int(tp.y)], "res://assets/art/props/prop_tombstone.png", tp, Vector2(16, 10))
	for fx: float in [1050.0, 1118.0, 1255.0, 1318.0]:
		MapBuilderHelper.add_prop(ysorted, root, "CemFenceS_%d" % int(fx), "res://assets/art/props/prop_iron_fence.png", Vector2(fx, 290), Vector2(58, 12))

	# Balai Dewan, Toko Sihir & Blok Rumah Elit Modular pixel-art asli
	_place_building(ysorted, root, buildings, "balai_dewan", "BalaiDewan", Vector2(335, 310))
	var mod_perm: Array[Array] = [
		["PermVillaW1", Vector2(165, 280), {"base_variant": 9, "wing_variant": 6, "wing_mode": 1, "roof_color": 2}],
		["PermMagicGuild", Vector2(375, 628), {"base_variant": 0, "wing_variant": 7, "wing_mode": 3, "roof_color": 1, "awning_color": 2, "shop_sign": 4}],
		["PermVillaW2", Vector2(175, 768), {"base_variant": 8, "wing_variant": 5, "wing_mode": 2, "roof_color": 6, "awning_color": 1}],
		["PermVillaW3", Vector2(375, 782), {"base_variant": 6, "wing_variant": 9, "wing_mode": 1, "roof_color": 2, "flip_h": true}],
		["PermVillaS1", Vector2(615, 778), {"base_variant": 5, "wing_variant": 0, "wing_mode": 3, "roof_color": 1, "awning_color": 3}],
		["PermVillaS2", Vector2(820, 778), {"base_variant": 7, "wing_variant": 8, "wing_mode": 1, "roof_color": 2}],
		["PermVillaS3", Vector2(990, 628), {"base_variant": 0, "wing_variant": 1, "wing_mode": 2, "roof_color": 5, "awning_color": 3, "shop_sign": 3}],
	]
	for pm: Array in mod_perm:
		_add_modular_house(ysorted, root, pm[0], pm[1], pm[2])
	_add_wall_banners(ysorted, root, "PermWallBanN", [220.0, 480.0, 760.0, 1020.0, 1260.0], 78.0)
	_add_wall_banners(ysorted, root, "PermWallBanS", [220.0, 520.0, 820.0, 1120.0], 986.0)

	MapBuilderHelper.add_prop(ysorted, root, "PermLamp1", "res://assets/art/props/gpt_city_lamp2.png", Vector2(620, 415), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "PermLamp2", "res://assets/art/props/gpt_city_lamp2.png", Vector2(780, 415), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "PermLamp3", "res://assets/art/props/gpt_city_lamp2.png", Vector2(1090, 560), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "PermBench1", "res://assets/art/props/bench.png", Vector2(620, 490), Vector2(36, 10))
	MapBuilderHelper.add_prop(ysorted, root, "PermBench2", "res://assets/art/props/bench.png", Vector2(780, 490), Vector2(36, 10))
	MapBuilderHelper.add_prop(ysorted, root, "PermFlower1", "res://assets/art/props/gpt_city_flower_p.png", Vector2(640, 355), Vector2.ZERO)
	MapBuilderHelper.add_prop(ysorted, root, "PermFlower2", "res://assets/art/props/gpt_city_flower_w.png", Vector2(760, 355), Vector2.ZERO)

	MapBuilderHelper.add_chest(ysorted, root, "KPermChest1", &"kperm_c1", &"hi_potion", 2, 85, Vector2(965, 250))
	MapBuilderHelper.add_npc(ysorted, root, "PetugasDewan", "npc_dewan", "res://assets/art/npc/npc_sheet_pm1.png", "res://data/dialogues/dewan_greet.tres", Vector2(335, 370), "down")
	MapBuilderHelper.add_npc(ysorted, root, "WargaPermukiman", "npc_citizen", "res://assets/art/npc/npc_sheet_pm2.png", "res://data/dialogues/citizen_greet.tres", Vector2(630, 535), "down", 18.0)
	MapBuilderHelper.add_npc(ysorted, root, "PenjagaPerm", "npc_guard_name", "res://assets/art/npc/npc_mc_guard_spear.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(150, 520), "down")

	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(688, 560))
	MapBuilderHelper.add_spawn(spawns, root, "FromKPasar", &"from_kpasar", Vector2(62, 500))
	MapBuilderHelper.add_portal(root, "ToKPasar", Vector2(14, 500), "res://maps/kpasar.tscn", &"from_kpermukiman", Vector2(22, 60))

	_add_wall_run_h(ysorted, root, "PermWallN", 24.0, 1344.0, 64.0)
	_add_wall_run_h(ysorted, root, "PermWallS", 24.0, 1344.0, 976.0)
	_add_wall_run_v(ysorted, root, "PermWallE", 1384.0, 120.0, 948.0)
	_add_wall_tower(ysorted, root, "PermTowerNE", Vector2(1372, 92))
	_add_wall_tower(ysorted, root, "PermTowerSE", Vector2(1372, 978))

	MapBuilderHelper.add_open_tree_border(ysorted, root, &"kpermukiman", 1408, 992, 120, "big", "tall")
	MapBuilderHelper.populate_nature_and_deco(m, &"kpermukiman", &"city", [Vector2(700, 475), Vector2(700, 625)], [Rect2(490, 290, 420, 330), Rect2(1020, 110, 320, 210)])
	MapBuilderHelper.add_open_borders(root, &"kpermukiman")
	MapBuilderHelper.save_scene(root, "res://maps/kpermukiman.tscn")


static func _build_kakademi(ts: TileSet, buildings: Dictionary) -> void:
	var cols: int = 88
	var rows: int = 62
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("KAkademi", ts, cols, rows)
	var root: Node2D = m["root"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]

	MapBuilderHelper.build_ground_from_custom_png(m, &"kakademi", &"city", true)

	# Istana / Akademi Utama di puncak tengah Citadela + sayap beratap biru royal & rumah kaca
	_place_building(ysorted, root, buildings, "academy", "AcademyMain", Vector2(704, 345))
	_add_modular_house(ysorted, root, "AcadWingW", Vector2(365, 565), {"base_variant": 10, "wing_mode": 0, "roof_color": 2, "flip_h": false})
	_add_modular_house(ysorted, root, "AcadWingE", Vector2(1110, 345), {"base_variant": 10, "wing_mode": 0, "roof_color": 2, "flip_h": true})
	_place_building(ysorted, root, buildings, "acad_greenhouse", "AcadGreenhouse", Vector2(1210, 565))
	_place_building(ysorted, root, buildings, "acad_gate", "AcadGate", Vector2(704, 678))

	# Kompleks Penjara / Barak Benteng di pojok Barat Laut (bersekat tembok batu + pagar besi)
	_place_building(ysorted, root, buildings, "prison_block", "CitadelPrison", Vector2(215, 285))
	_add_wall_run_v(ysorted, root, "PrisonWallE", 355.0, 130.0, 395.0)
	_add_wall_tower(ysorted, root, "PrisonTowerSE", Vector2(355, 410))
	MapBuilderHelper.add_prop(ysorted, root, "PrisonWallSW", "res://assets/art/buildings/sp_b_acad_wall.png", Vector2(115, 405), Vector2(72, 16))
	MapBuilderHelper.add_prop(ysorted, root, "PrisonWallSE", "res://assets/art/buildings/sp_b_acad_wall.png", Vector2(298, 405), Vector2(72, 16))
	MapBuilderHelper.add_prop(ysorted, root, "PrisonFenceW", "res://assets/art/props/prop_iron_fence.png", Vector2(162, 405), Vector2(56, 12))
	MapBuilderHelper.add_prop(ysorted, root, "PrisonFenceE", "res://assets/art/props/prop_iron_fence.png", Vector2(268, 405), Vector2(56, 12))

	# Kolam Bintang taman citadela + Pohon Sakura rimbun & taman bunga istana
	_place_building(ysorted, root, buildings, "star_pond", "CitadelStarPond", Vector2(975, 585))
	for sp: Vector2 in [
		Vector2(495, 280), Vector2(445, 200), Vector2(555, 190),
		Vector2(915, 280), Vector2(860, 190), Vector2(965, 205),
		Vector2(545, 595), Vector2(855, 595),
		Vector2(215, 815), Vector2(1185, 815),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "AcadSakura_%d_%d" % [int(sp.x), int(sp.y)], "res://assets/art/nature/tree_sakura.png", sp, Vector2(22, 12))
	for hp: Vector2 in [
		Vector2(465, 345), Vector2(945, 345),
		Vector2(465, 745), Vector2(945, 745),
		Vector2(345, 745), Vector2(1065, 745),
	]:
		MapBuilderHelper.add_prop(ysorted, root, "AcadHedge_%d_%d" % [int(hp.x), int(hp.y)], "res://assets/art/props/prop_garden_hedge.png", hp, Vector2(56, 14))
	_add_garden_cluster(ysorted, root, "AcadGardenFl", [
		Vector2(435, 265), Vector2(545, 255), Vector2(865, 255), Vector2(975, 265),
		Vector2(475, 155), Vector2(935, 155), Vector2(150, 775), Vector2(310, 845),
		Vector2(440, 825), Vector2(965, 825), Vector2(1095, 845), Vector2(1255, 775),
		Vector2(895, 540), Vector2(1055, 540),
	])
	_add_wall_banners(ysorted, root, "AcadWallBanN", [220.0, 460.0, 948.0, 1188.0], 78.0)
	_add_wall_banners(ysorted, root, "AcadWallBanS", [220.0, 440.0, 968.0, 1188.0], 986.0)

	# Tangga Batu Besar di pintu masuk selatan Citadela + patung penjaga
	_add_ground_prop(ysorted, root, "AcadEntryStairs", "res://assets/art/buildings/sp_b_grand_stairs.png", Vector2(704, 946))
	MapBuilderHelper.add_prop(ysorted, root, "AcadGuardStatueW", "res://assets/art/buildings/sp_b_acad_statue.png", Vector2(618, 922), Vector2(36, 18))
	MapBuilderHelper.add_prop(ysorted, root, "AcadGuardStatueE", "res://assets/art/buildings/sp_b_acad_statue.png", Vector2(790, 922), Vector2(36, 18))

	var fx: int = 160
	while fx <= 600:
		MapBuilderHelper.add_prop(ysorted, root, "AcadFenceL_%d" % fx, "res://assets/art/buildings/sp_b_acad_fence.png", Vector2(fx, 676), Vector2(78, 14))
		fx += 81
	fx = 808
	while fx <= 1248:
		MapBuilderHelper.add_prop(ysorted, root, "AcadFenceR_%d" % fx, "res://assets/art/buildings/sp_b_acad_fence.png", Vector2(fx, 676), Vector2(78, 14))
		fx += 81

	MapBuilderHelper.add_prop(ysorted, root, "AcadLampW", "res://assets/art/buildings/sp_b_acad_lamp.png", Vector2(620, 585), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "AcadLampE", "res://assets/art/buildings/sp_b_acad_lamp.png", Vector2(788, 585), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "AcadBoard", "res://assets/art/buildings/sp_b_acad_board.png", Vector2(582, 650), Vector2(54, 16))
	MapBuilderHelper.add_prop(ysorted, root, "AcadBench1", "res://assets/art/buildings/sp_b_acad_bench.png", Vector2(975, 650), Vector2(42, 14))
	MapBuilderHelper.add_prop(ysorted, root, "AcadBench2", "res://assets/art/buildings/sp_b_acad_bench.png", Vector2(850, 795), Vector2(42, 14))
	MapBuilderHelper.add_prop(ysorted, root, "AcadCypress1", "res://assets/art/buildings/sp_b_acad_cypress.png", Vector2(610, 470), Vector2(12, 8))
	MapBuilderHelper.add_prop(ysorted, root, "AcadCypress2", "res://assets/art/buildings/sp_b_acad_cypress.png", Vector2(798, 470), Vector2(12, 8))
	MapBuilderHelper.add_prop(ysorted, root, "AcadTopiary1", "res://assets/art/buildings/sp_b_acad_topiary.png", Vector2(910, 505), Vector2(12, 8))
	MapBuilderHelper.add_prop(ysorted, root, "AcadPotTree", "res://assets/art/buildings/sp_b_acad_pottree.png", Vector2(640, 710), Vector2(12, 8))

	MapBuilderHelper.add_shrine(ysorted, root, Vector2(704, 775))
	MapBuilderHelper.add_chest(ysorted, root, "KAkademiChest1", &"kakademi_c1", &"ether", 3, 100, Vector2(1075, 655))

	MapBuilderHelper.add_npc(ysorted, root, "GuruTuaAkademi", "npc_acad_guru", "res://assets/art/npc/npc_sheet_ac1.png", "res://data/dialogues/acad_guru_greet.tres", Vector2(640, 580), "down", 0.0, &"", "", [], &"holy", 150)
	MapBuilderHelper.add_npc(ysorted, root, "MuridAkademi", "npc_acad_student", "res://assets/art/npc/npc_sheet_ac2.png", "res://data/dialogues/acad_student_greet.tres", Vector2(920, 720), "down", 18.0)
	MapBuilderHelper.add_npc(ysorted, root, "PenjagaAkademi", "npc_guard_name", "res://assets/art/npc/npc_mc_guard_spear.png", "res://data/dialogues/guard_gate_greet.tres", Vector2(645, 735), "down")

	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(704, 815))
	MapBuilderHelper.add_spawn(spawns, root, "FromKPasar", &"from_kpasar", Vector2(704, 925))
	MapBuilderHelper.add_spawn(spawns, root, "FromArsip", &"from_arsip", Vector2(704, 382))
	MapBuilderHelper.add_portal(root, "ToKPasar", Vector2(704, 978), "res://maps/kpasar.tscn", &"from_kakademi")
	MapBuilderHelper.add_portal(root, "DoorArsip", Vector2(704, 352), "res://maps/interiors/arsip.tscn", &"default", Vector2(32, 16))

	_add_wall_run_h(ysorted, root, "AcadWallN", 56.0, 1352.0, 64.0)
	_add_wall_run_h(ysorted, root, "AcadWallSW", 56.0, 600.0, 976.0)
	_add_wall_run_h(ysorted, root, "AcadWallSE", 808.0, 1352.0, 976.0)
	_add_wall_run_v(ysorted, root, "AcadWallW", 24.0, 120.0, 956.0)
	_add_wall_run_v(ysorted, root, "AcadWallE", 1384.0, 120.0, 956.0)
	_add_wall_tower(ysorted, root, "AcadTowerNW", Vector2(36, 92))
	_add_wall_tower(ysorted, root, "AcadTowerNMid", Vector2(704, 76))
	_add_wall_tower(ysorted, root, "AcadTowerNE", Vector2(1372, 92))
	_add_wall_tower(ysorted, root, "AcadTowerSW", Vector2(36, 978))
	_add_wall_tower(ysorted, root, "AcadTowerSE", Vector2(1372, 978))

	MapBuilderHelper.add_open_tree_border(ysorted, root, &"kakademi", 1408, 992, 120, "big", "tall")
	MapBuilderHelper.populate_nature_and_deco(m, &"kakademi", &"city", [Vector2(704, 775), Vector2(704, 815)], [Rect2(120, 180, 1180, 520)])
	MapBuilderHelper.add_open_borders(root, &"kakademi")
	MapBuilderHelper.save_scene(root, "res://maps/kakademi.tscn")


static func _build_kbawah(ts: TileSet, buildings: Dictionary) -> void:
	var cols: int = 75
	var rows: int = 62
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("KBawah", ts, cols, rows)
	var root: Node2D = m["root"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]

	MapBuilderHelper.build_ground_from_custom_png(m, &"kbawah", &"city", true)

	# Zona Industri Barat: Pandai Besi menyala, Mulut Tambang, Bengkel, Jemuran & Gelanggang
	_place_building(ysorted, root, buildings, "blacksmith", "WestBlacksmith", Vector2(480, 610))
	_place_building(ysorted, root, buildings, "mine_entrance", "WestMineEntrance", Vector2(225, 815))
	_place_building(ysorted, root, buildings, "camp_tent", "WorkTent", Vector2(285, 575))
	_place_building(ysorted, root, buildings, "blades", "ArenaHall", Vector2(835, 735))

	# Permukiman pekerja & bengkel modular pixel-art asli (gabungan cottage miring + atap slate/cokelat/merah)
	var mod_kbw: Array[Array] = [
		["KbwRowN1", Vector2(195, 265), {"base_variant": 0, "wing_variant": 1, "wing_mode": 1, "roof_color": 4}],
		["KbwRowN2", Vector2(415, 258), {"base_variant": 2, "wing_variant": 4, "wing_mode": 2, "roof_color": 3}],
		["KbwRowN3", Vector2(635, 268), {"base_variant": 1, "wing_variant": 3, "wing_mode": 3, "roof_color": 0, "flip_h": true}],
		["KbwRowN4", Vector2(865, 258), {"base_variant": 0, "wing_variant": 2, "wing_mode": 1, "roof_color": 1}],
		["KbwRowN5", Vector2(1055, 265), {"base_variant": 4, "wing_mode": 0, "roof_color": 3, "flip_h": true}],
		["KbwRowM1", Vector2(205, 430), {"base_variant": 3, "wing_variant": 0, "wing_mode": 2, "roof_color": 3}],
		["KbwRowM2", Vector2(435, 426), {"base_variant": 1, "wing_variant": 2, "wing_mode": 3, "roof_color": 4, "awning_color": 4}],
		["KbwRowM3", Vector2(675, 430), {"base_variant": 0, "wing_variant": 4, "wing_mode": 1, "roof_color": 1, "flip_h": true}],
		["KbwRowM4", Vector2(935, 426), {"base_variant": 12, "wing_variant": 3, "wing_mode": 2, "roof_color": 3}],
		["KbwRowS1", Vector2(145, 628), {"base_variant": 1, "wing_mode": 0, "roof_color": 4}],
		["KbwRowS2", Vector2(560, 848), {"base_variant": 2, "wing_variant": 0, "wing_mode": 1, "roof_color": 3}],
		["KbwRowS3", Vector2(1025, 748), {"base_variant": 5, "wing_variant": 1, "wing_mode": 3, "roof_color": 4, "awning_color": 1}],
	]
	for mk: Array in mod_kbw:
		_add_modular_house(ysorted, root, mk[0], mk[1], mk[2])

	# Properti industri padat: meja makan pekerja, jemuran kain, tumpukan kayu, kereta barang, peti, lampu
	MapBuilderHelper.add_prop(ysorted, root, "WorkTable1", "res://assets/art/props/prop_outdoor_table.png", Vector2(255, 635), Vector2(34, 16))
	MapBuilderHelper.add_prop(ysorted, root, "WorkTable2", "res://assets/art/props/prop_outdoor_table.png", Vector2(325, 635), Vector2(34, 16))
	MapBuilderHelper.add_prop(ysorted, root, "Laundry1", "res://assets/art/props/prop_laundry_line.png", Vector2(385, 345), Vector2(68, 12))
	MapBuilderHelper.add_prop(ysorted, root, "Laundry2", "res://assets/art/props/prop_laundry_line.png", Vector2(720, 345), Vector2(68, 12))
	MapBuilderHelper.add_prop(ysorted, root, "Laundry3", "res://assets/art/props/prop_laundry_line.png", Vector2(925, 345), Vector2(68, 12))
	MapBuilderHelper.add_prop(ysorted, root, "Woodpile1", "res://assets/art/props/prop_woodpile.png", Vector2(390, 650), Vector2(42, 16))
	MapBuilderHelper.add_prop(ysorted, root, "Woodpile2", "res://assets/art/props/prop_woodpile.png", Vector2(580, 650), Vector2(42, 16))
	MapBuilderHelper.add_prop(ysorted, root, "Woodpile3", "res://assets/art/props/prop_woodpile.png", Vector2(365, 760), Vector2(42, 16))
	MapBuilderHelper.add_prop(ysorted, root, "MineCartProp", "res://assets/art/props/gpt_city_cart.png", Vector2(345, 815), Vector2(32, 16))
	MapBuilderHelper.add_prop(ysorted, root, "KbwCrates1", "res://assets/art/buildings/sp_b_acad_crates.png", Vector2(590, 560), Vector2(38, 16))
	MapBuilderHelper.add_prop(ysorted, root, "KbwCrates2", "res://assets/art/buildings/sp_b_acad_crates.png", Vector2(920, 655), Vector2(38, 16))
	MapBuilderHelper.add_prop(ysorted, root, "KbwSupply", "res://assets/art/buildings/sp_b_gar_supply.png", Vector2(575, 745), Vector2(48, 22))
	MapBuilderHelper.add_prop(ysorted, root, "KbwLamp1", "res://assets/art/props/gpt_city_lamp.png", Vector2(540, 495), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "KbwLamp2", "res://assets/art/props/gpt_city_lamp.png", Vector2(1040, 505), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "KbwLamp3", "res://assets/art/props/gpt_city_lamp.png", Vector2(245, 505), Vector2(10, 8))
	_add_wall_banners(ysorted, root, "BawahWallBanN", [200.0, 480.0, 760.0, 1020.0], 78.0)
	_add_wall_banners(ysorted, root, "BawahWallBanS", [200.0, 480.0, 760.0, 1020.0], 986.0)

	MapBuilderHelper.add_shrine(ysorted, root, Vector2(715, 685))
	MapBuilderHelper.add_chest(ysorted, root, "KBawahChest1", &"kbawah_c1", &"ore", 3, 95, Vector2(145, 705))

	var night_items: Array[StringName] = [&"hi_potion", &"ether", &"grilled_fish", &"steel_sword", &"iron_chainmail"]
	MapBuilderHelper.add_npc(ysorted, root, "GuruLestari", "npc_lestari", "res://assets/art/npc/npc_lestari.png", "res://data/dialogues/lestari_greet.tres", Vector2(665, 560), "down", 0.0, &"", "", [], &"heal", 0)
	MapBuilderHelper.add_npc(ysorted, root, "PengawasGelanggang", "npc_arena_master", "res://assets/art/npc/npc_sheet_bw1.png", "res://data/dialogues/arena_master_greet.tres", Vector2(765, 765), "down")
	MapBuilderHelper.add_npc(ysorted, root, "PedagangMalam", "npc_night_merchant", "res://assets/art/npc/npc_mc_merchant.png", "res://data/dialogues/night_merchant_greet.tres", Vector2(490, 710), "down", 0.0, &"night_market", "ui_shop_night", night_items)
	MapBuilderHelper.add_npc(ysorted, root, "WargaBawah", "npc_citizen", "res://assets/art/npc/npc_sheet_farmer.png", "res://data/dialogues/citizen_greet.tres", Vector2(375, 495), "down", 18.0)

	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(620, 520))
	MapBuilderHelper.add_spawn(spawns, root, "FromKPasar", &"from_kpasar", Vector2(1138, 500))
	MapBuilderHelper.add_spawn(spawns, root, "FromArena", &"from_arena", Vector2(835, 780))
	MapBuilderHelper.add_portal(root, "ToKPasar", Vector2(1186, 500), "res://maps/kpasar.tscn", &"from_kbawah", Vector2(22, 60))
	MapBuilderHelper.add_portal(root, "DoorArena", Vector2(835, 740), "res://maps/interiors/arena.tscn", &"default", Vector2(32, 18))

	_add_wall_run_h(ysorted, root, "BawahWallN", 56.0, 1176.0, 64.0)
	_add_wall_run_h(ysorted, root, "BawahWallS", 56.0, 1176.0, 976.0)
	_add_wall_run_v(ysorted, root, "BawahWallW", 24.0, 120.0, 948.0)
	_add_wall_tower(ysorted, root, "BawahTowerNW", Vector2(36, 92))
	_add_wall_tower(ysorted, root, "BawahTowerSW", Vector2(36, 978))

	MapBuilderHelper.add_open_tree_border(ysorted, root, &"kbawah", 1200, 992, 120, "big_dark", "tall_dark")
	MapBuilderHelper.populate_nature_and_deco(m, &"kbawah", &"city", [Vector2(715, 685), Vector2(620, 520)], [Rect2(140, 220, 920, 640)])
	MapBuilderHelper.add_open_borders(root, &"kbawah")
	MapBuilderHelper.save_scene(root, "res://maps/kbawah.tscn")


static func _build_kinn(ts: TileSet) -> void:
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("KInn", ts, 20, 16)
	var root: Node2D = m["root"]
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.5)
	var dirt: TileMapLayer = m["dirt"]
	var grass: TileMapLayer = m["grass"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]
	var grid: Array[bool] = m["grid"]

	MapBuilderHelper.carve_ellipse(grid, 20, 16, Vector2(10, 8), 8.0, 6.0)
	MapBuilderHelper.apply_grass_autotile(grass, grid, 20, 16)
	grass.modulate = Color(0.55, 0.44, 0.34)
	dirt.modulate = Color(0.84, 0.72, 0.56)

	MapBuilderHelper.add_prop(ysorted, root, "KInnBed", "res://assets/art/interior/int_bed_red.png", Vector2(246, 86), Vector2(32, 22))
	MapBuilderHelper.add_bed(root, "RestBed", Vector2(246, 108))
	MapBuilderHelper.add_prop(ysorted, root, "KInnTable", "res://assets/art/interior/int_table_round.png", Vector2(120, 130), Vector2(30, 16))
	MapBuilderHelper.add_prop(ysorted, root, "KInnRug", "res://assets/art/interior/int_rug_red.png", Vector2(160, 175), Vector2.ZERO, -1)
	MapBuilderHelper.add_npc(ysorted, root, "BuLaras", "npc_laras", "res://assets/art/npc/npc_sheet_in1.png", "res://data/dialogues/laras_greet.tres", Vector2(150, 96), "down")
	MapBuilderHelper.add_chest(ysorted, root, "KInnChest", &"kinn_c1", &"grilled_fish", 2, 35, Vector2(68, 92))

	MapBuilderHelper.add_borders(root, [
		Rect2(0, 0, 320, 12), Rect2(0, 0, 12, 256), Rect2(308, 0, 12, 256),
		Rect2(0, 244, 136, 12), Rect2(184, 244, 136, 12),
	])
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(160, 206))
	MapBuilderHelper.add_portal(root, "ToKPasar", Vector2(160, 244), "res://maps/kpasar.tscn", &"from_kinn", Vector2(44, 18))
	MapBuilderHelper.save_scene(root, "res://maps/interiors/kinn.tscn")


static func _build_arsip(ts: TileSet) -> void:
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("Arsip", ts, 20, 16)
	var root: Node2D = m["root"]
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.5)
	var dirt: TileMapLayer = m["dirt"]
	var grass: TileMapLayer = m["grass"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]
	var grid: Array[bool] = m["grid"]

	MapBuilderHelper.carve_ellipse(grid, 20, 16, Vector2(10, 8), 8.2, 6.2)
	MapBuilderHelper.apply_grass_autotile(grass, grid, 20, 16)
	grass.modulate = Color(0.36, 0.34, 0.48)
	dirt.modulate = Color(0.68, 0.64, 0.72)

	MapBuilderHelper.add_prop(ysorted, root, "BookcaseL", "res://assets/art/interior/int_bookshelf.png", Vector2(82, 76), Vector2(36, 18))
	MapBuilderHelper.add_prop(ysorted, root, "BookcaseR", "res://assets/art/interior/int_bookshelf.png", Vector2(238, 76), Vector2(36, 18))
	MapBuilderHelper.add_prop(ysorted, root, "ArsipTable", "res://assets/art/interior/int_table_flower.png", Vector2(160, 140), Vector2(32, 16))
	MapBuilderHelper.add_prop(ysorted, root, "ArsipRug", "res://assets/art/interior/int_rug_blue.png", Vector2(160, 168), Vector2.ZERO, -1)
	MapBuilderHelper.add_npc(ysorted, root, "Arsiparis", "npc_archivist", "res://assets/art/npc/npc_sheet_ar1.png", "res://data/dialogues/archivist_greet.tres", Vector2(160, 98), "down")
	MapBuilderHelper.add_chest(ysorted, root, "ArsipChest", &"arsip_c1", &"shard", 3, 60, Vector2(252, 128))

	MapBuilderHelper.add_borders(root, [
		Rect2(0, 0, 320, 12), Rect2(0, 0, 12, 256), Rect2(308, 0, 12, 256),
		Rect2(0, 244, 136, 12), Rect2(184, 244, 136, 12),
	])
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(160, 206))
	MapBuilderHelper.add_portal(root, "ToKAkademi", Vector2(160, 244), "res://maps/kakademi.tscn", &"from_arsip", Vector2(44, 18))
	MapBuilderHelper.save_scene(root, "res://maps/interiors/arsip.tscn")


static func _build_arena(ts: TileSet) -> void:
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("Arena", ts, 28, 22)
	var root: Node2D = m["root"]
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.25)
	var dirt: TileMapLayer = m["dirt"]
	var grass: TileMapLayer = m["grass"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]
	var grid: Array[bool] = m["grid"]

	MapBuilderHelper.carve_ellipse(grid, 28, 22, Vector2(14, 11), 11.5, 9.0)
	MapBuilderHelper.apply_grass_autotile(grass, grid, 28, 22)
	grass.modulate = Color(0.55, 0.42, 0.34)
	dirt.modulate = Color(0.76, 0.62, 0.48)

	MapBuilderHelper.add_prop(ysorted, root, "ArenaLampL", "res://assets/art/props/gpt_city_lamp.png", Vector2(110, 120), Vector2(10, 8))
	MapBuilderHelper.add_prop(ysorted, root, "ArenaLampR", "res://assets/art/props/gpt_city_lamp.png", Vector2(338, 120), Vector2(10, 8))
	MapBuilderHelper.add_enemy(ysorted, root, "ArenaChamp", "slaver_captain", Vector2(224, 132))
	MapBuilderHelper.add_enemy(ysorted, root, "ArenaGuard1", "slaver", Vector2(145, 190))
	MapBuilderHelper.add_enemy(ysorted, root, "ArenaGuard2", "slaver", Vector2(305, 190))

	MapBuilderHelper.add_borders(root, [
		Rect2(0, 0, 448, 12), Rect2(0, 0, 12, 352), Rect2(436, 0, 12, 352),
		Rect2(0, 340, 196, 12), Rect2(252, 340, 196, 12),
	])
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(224, 300))
	MapBuilderHelper.add_portal(root, "ToKBawah", Vector2(224, 340), "res://maps/kbawah.tscn", &"from_arena", Vector2(48, 18))
	MapBuilderHelper.save_scene(root, "res://maps/interiors/arena.tscn")

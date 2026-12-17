class_name WorldMicroPoiSpawner
extends RefCounted
## Penebar Micro-POI terukur di 9 wilayah alam Benua Lumina (Hutan, Hutan Dalam, Padang Angin,
## Sungai Senja, Rawa Senja, Puncak Beku, Danau Cermin, Jalan Raya Lama, dan Gua Batu).
## Mengisi kantong-kantong 480x270 yang sepi dengan 4 jenis konten interaktif:
## - "mining": Urat Bijih Besi & Serpihan Kristal (MiningNode) untuk bahan tempa +1..+3
## - "camp": Perkemahan Petualang (CampfireRig memasak + titik istirahat singkat camp_rest)
## - "vignette": Rambu arah jalan, gerobak kafilah, perahu tua, tugu kuno ber-lore + objek tebas
## - "forage": Rumpun beri/herba liar (WorldPropInteractable "herb") untuk memasak di alam liar

const CAMPFIRE_BASE_TEX: Texture2D = preload("res://assets/art/buildings/bandit_camp/bandit_campfire.png")
const WOODPILE_TEX: Texture2D = preload("res://assets/art/props/prop_woodpile.png")
const BENCH_WOOD_TEX: Texture2D = preload("res://assets/art/props/benchWood.png")
const SIGNPOST_TEX: Texture2D = preload("res://assets/art/props/prop_signpost.png")
const CART_TEX: Texture2D = preload("res://assets/art/props/crateCart.png")
const BOAT_TEX: Texture2D = preload("res://assets/art/props/prop_wooden_boat.png")
const TOMBSTONE_TEX: Texture2D = preload("res://assets/art/props/prop_tombstone.png")
const BUSH_BERRY_TEX: Texture2D = preload("res://assets/art/nature/bush_berry.png")
const BUSH_SWAMP_TEX: Texture2D = preload("res://assets/art/nature/bush_swamp.png")
const BUSH_SNOW_TEX: Texture2D = preload("res://assets/art/nature/bush_snow.png")

const REGION_POIS: Dictionary = {
	&"forest": [
		{"kind": "camp", "id": "forest_hunter_camp", "pos": Vector2(360.0, 424.0), "title": "Kemah Pemburu Hutan"},
		{"kind": "mining", "id": "forest_ore_sw", "pos": Vector2(320.0, 1020.0), "vein": "ore", "style": "moss"},
		{"kind": "mining", "id": "forest_ore_se", "pos": Vector2(1072.0, 1020.0), "vein": "ore", "style": "moss"},
		{
			"kind": "vignette", "id": "forest_sign_cross", "pos": Vector2(856.0, 672.0), "prop": "signpost",
			"title": "Rambu Simpang Hutan",
			"lore": "Papan kayu berlumut bertuliskan: 'Utara: Desa Lumina · Barat: Hutan Dalam (Waspada kabut) · Timur: Jalur Sungai Senja'. Di tiangnya tergores tanda pisau Pemburu Raka yang memantau jejak bandit penjarah dan satwa gelisah.",
		},
		{"kind": "forage", "id": "forest_berry_ne", "pos": Vector2(952.0, 176.0), "style": "berry", "title": "Rumpun Beri Hutan"},
	],
	&"deepwood": [
		{"kind": "camp", "id": "deepwood_camp_w", "pos": Vector2(696.0, 741.0), "title": "Kemah Penjelajah Rimba"},
		{"kind": "camp", "id": "deepwood_camp_e", "pos": Vector2(1680.0, 741.0), "title": "Perapian Penjaga Hutan"},
		{"kind": "mining", "id": "deepwood_crystal_w", "pos": Vector2(224.0, 1040.0), "vein": "crystal", "style": "moss"},
		{"kind": "mining", "id": "deepwood_ore_sw", "pos": Vector2(248.0, 1363.0), "vein": "ore", "style": "moss"},
		{"kind": "mining", "id": "deepwood_ore_se", "pos": Vector2(2160.0, 1613.0), "vein": "ore", "style": "moss"},
		{
			"kind": "vignette", "id": "deepwood_moss_cart", "pos": Vector2(720.0, 1565.0), "prop": "cart",
			"title": "Gerobak Pemburu Lumut",
			"lore": "Gerobak kayu ini penuh sisa lumut lumen yang layu dan serbuk kristal pucat. Nimas di Desa Rempah telah lama mencurigai pengerukan liar di rimba ini, sementara stempel roda besinya mirip kiriman gelap menuju makelar Distrik Pasar.",
		},
		{
			"kind": "vignette", "id": "deepwood_aurel_pillar", "pos": Vector2(1200.0, 1613.0), "prop": "tombstone",
			"title": "Tugu Penjaga Cahaya Kuno",
			"lore": "Batu penanda zaman Kerajaan Aurel bertuliskan: 'Di bawah rimba ini bersemayam akar kuno, biarlah cahaya menjaga tidur panjangnya.' Di alas batunya terukir lambang obor Ordo Penjaga Cahaya.",
		},
		{"kind": "forage", "id": "deepwood_berry_s", "pos": Vector2(1752.0, 1589.0), "style": "berry", "title": "Rumpun Beri Rimba"},
	],
	&"meadow": [
		{"kind": "camp", "id": "meadow_shepherd_camp", "pos": Vector2(672.0, 861.0), "title": "Kemah Gembala Padang"},
		{"kind": "mining", "id": "meadow_ore_ne", "pos": Vector2(1008.0, 248.0), "vein": "ore", "style": "rock"},
		{"kind": "mining", "id": "meadow_ore_e", "pos": Vector2(1200.0, 491.0), "vein": "ore", "style": "rock"},
		{
			"kind": "vignette", "id": "meadow_road_sign", "pos": Vector2(816.0, 515.0), "prop": "signpost",
			"title": "Rambu Simpul Padang Angin",
			"lore": "Penunjuk arah batu di simpang angin: 'Barat: Desa Lumina & Kincir Pak Joko · Utara: Puncak Beku · Timur: Gua Batu & Dataran Timur'. Di tiangnya tertancap paku penanda Pengintai Lintang dari Balai Pemburu Tapak Senja.",
		},
		{"kind": "forage", "id": "meadow_herb_n", "pos": Vector2(888.0, 176.0), "style": "berry", "title": "Rumpun Herba Sabana"},
	],
	&"river": [
		{"kind": "camp", "id": "river_angler_camp", "pos": Vector2(734.0, 805.0), "title": "Perapian Pemancing Senja"},
		{"kind": "mining", "id": "river_ore_nw", "pos": Vector2(248.0, 248.0), "vein": "ore", "style": "river"},
		{"kind": "mining", "id": "river_ore_ne", "pos": Vector2(2314.0, 176.0), "vein": "ore", "style": "river"},
		{
			"kind": "vignette", "id": "river_old_boat", "pos": Vector2(336.0, 707.0), "prop": "boat",
			"title": "Perahu Kayu Tua",
			"lore": "Perahu kayu tua yang ditambatkan ke tepian ini masih menyimpan bau garam teluk dari hilir Desa Pesisir. Di lambungnya tergores sandi tambat kurir sungai yang menghindari pemeriksaan jalan utama.",
		},
		{
			"kind": "vignette", "id": "river_cross_sign", "pos": Vector2(1229.0, 176.0), "prop": "signpost",
			"title": "Rambu Penyeberangan Sungai",
			"lore": "Rambu kayu kokoh bertuliskan: 'Barat: Hutan Lumina · Timur: Rawa Senja'. Catatan kapur terbaru mengingatkan air hilir sempat menghitam karena kabut racun Morgath dari arah rawa.",
		},
		{
			"kind": "vignette", "id": "river_salt_cart", "pos": Vector2(1795.0, 499.0), "prop": "cart",
			"title": "Gerobak Garam Pesisir",
			"lore": "Karung garam dan ikan asap dari dermaga Desa Pesisir dalam jaringan Nahkoda Pandu, siap diangkut menyusuri tepian sungai menuju Desa Lumina dan pasar Kota Lumina.",
		},
		{"kind": "forage", "id": "river_berry_n", "pos": Vector2(830.0, 176.0), "style": "berry", "title": "Rumpun Beri Tepi Arus"},
	],
	&"swamp": [
		{"kind": "camp", "id": "swamp_ward_camp", "pos": Vector2(320.0, 784.0), "title": "Kemah Penangkal Kabut"},
		{
			"kind": "vignette", "id": "swamp_mist_sign", "pos": Vector2(368.0, 784.0), "prop": "signpost",
			"title": "Papan Peringatan Pertapa Sura",
			"lore": "Papan kayu bernoda getah rawa berpesan: 'Kabut racun di rawa timur berasal dari sihir terlarang Morgath, mantan murid Akademi Cahaya. Ikuti obor dan jangan melangkah jauh ke lumpur dalam tanpa penawar.'",
		},
		{"kind": "mining", "id": "swamp_crystal_ne", "pos": Vector2(952.0, 176.0), "vein": "crystal", "style": "moss"},
		{"kind": "mining", "id": "swamp_ore_nw", "pos": Vector2(392.0, 176.0), "vein": "ore", "style": "moss"},
		{"kind": "forage", "id": "swamp_herb_se", "pos": Vector2(904.0, 784.0), "style": "swamp", "title": "Rumpun Herba Rawa"},
	],
	&"snow": [
		{"kind": "camp", "id": "snow_climber_camp", "pos": Vector2(952.0, 444.0), "title": "Perapian Pendaki Puncak"},
		{"kind": "mining", "id": "snow_crystal_nw", "pos": Vector2(392.0, 224.0), "vein": "crystal", "style": "snow"},
		{"kind": "mining", "id": "snow_ore_se", "pos": Vector2(1024.0, 792.0), "vein": "ore", "style": "snow"},
		{
			"kind": "vignette", "id": "snow_pass_sign", "pos": Vector2(368.0, 468.0), "prop": "signpost",
			"title": "Rambu Celah Puncak Beku",
			"lore": "Rambu besi berembun salju: 'Utara: Puncak Beku (Sarang Naga Es Kryos) · Selatan: Padang Angin & Desa Lumina'. Pesan kapur Penjaga Nila mengingatkan bahwa getaran bawah tanah membuat puncak makin tidak tenang.",
		},
		{"kind": "forage", "id": "snow_herb_w", "pos": Vector2(272.0, 672.0), "style": "snow", "title": "Rumpun Akar Hangat"},
	],
	&"lake": [
		{"kind": "camp", "id": "lake_shore_camp", "pos": Vector2(488.0, 475.0), "title": "Perkemahan Tepi Cermin"},
		{"kind": "mining", "id": "lake_crystal_nw", "pos": Vector2(272.0, 176.0), "vein": "crystal", "style": "river"},
		{
			"kind": "vignette", "id": "lake_pilgrim_boat", "pos": Vector2(1016.0, 675.0), "prop": "boat",
			"title": "Perahu Ziarah Kuil",
			"lore": "Perahu kecil berukir lambang obor Ordo Penjaga Cahaya. Dulu dipakai para penjaga dan Pendeta Elian menyeberang ke pulau Kuil Penjaga Cahaya di tengah Danau Cermin.",
		},
		{"kind": "forage", "id": "lake_berry_sw", "pos": Vector2(464.0, 757.0), "style": "berry", "title": "Rumpun Beri Danau"},
	],
	&"road": [
		{"kind": "camp", "id": "road_caravan_camp", "pos": Vector2(424.0, 739.0), "title": "Pos Api Unggun Kafilah"},
		{"kind": "mining", "id": "road_ore_s", "pos": Vector2(488.0, 1573.0), "vein": "ore", "style": "rock"},
		{
			"kind": "vignette", "id": "road_milestone", "pos": Vector2(416.0, 953.0), "prop": "signpost",
			"title": "Batu Tonggak Jalan Raya Lama",
			"lore": "Batu mil peninggalan Kerajaan Aurel: 'Utara: Gerbang Kota Lumina & Balai Pemburu Tapak Senja · Selatan: Danau Cermin & Desa Lumina'. Jalur utama kafilah antara lima desa dan Kota Seribu Lentera.",
		},
		{
			"kind": "vignette", "id": "road_rest_cart", "pos": Vector2(608.0, 1810.0), "prop": "cart",
			"title": "Gerobak Kafilah Istirahat",
			"lore": "Gerobak beroda besi berstempel Serikat Dagang Saudagar Prawira, memuat karung gandum dari Desa Pertanian milik Bu Prapti yang berhenti menanti giliran pemeriksaan Kapten Bratasena.",
		},
	],
}

const STANDALONE_POIS: Dictionary = {
	"res://maps/cave.tscn": [
		{"kind": "mining", "id": "cave_crystal_nw", "pos": Vector2(272.0, 176.0), "vein": "crystal", "style": "rock"},
		{"kind": "mining", "id": "cave_ore_w", "pos": Vector2(200.0, 549.0), "vein": "ore", "style": "rock"},
		{"kind": "mining", "id": "cave_crystal_ne", "pos": Vector2(848.0, 176.0), "vein": "crystal", "style": "rock"},
		{"kind": "mining", "id": "cave_ore_se", "pos": Vector2(728.0, 691.0), "vein": "ore", "style": "rock"},
		{
			"kind": "vignette", "id": "cave_mine_cart", "pos": Vector2(248.0, 715.0), "prop": "cart",
			"title": "Kereta Tambang Tua",
			"lore": "Kereta bijih berkarat peninggalan tambang tua Ordo Penjaga Cahaya. Bekas pahatan baru di roda besinya menunjukkan penambang liar kembali mencongkel urat kristal paku segel hingga Golem Purba penjaga gua mengamuk.",
		},
	],
}


static func attach_to_region(chunk: Node2D, rid: StringName) -> int:
	if chunk == null:
		return 0
	var target: Node2D = chunk.get_node_or_null("YSorted") as Node2D
	if target == null:
		target = chunk
	var count: int = 0
	if REGION_POIS.has(rid):
		count += _spawn_list(target, REGION_POIS[rid] as Array, rid)
	if rid == &"snow":
		count += SnowBiomeKitSpawner.attach_to_snow(target)
	elif rid == &"meadow":
		count += MeadowBiomeKitSpawner.attach_to_meadow(target)
	elif rid in [&"lake", &"river", &"swamp", &"road"]:
		count += WaterwaysBiomeKitSpawner.attach_to_region(target, rid)
	return count


static func attach_standalone_map(map_root: Node2D, map_path: String) -> int:
	if map_root == null or not STANDALONE_POIS.has(map_path):
		return 0
	var target: Node2D = map_root.get_node_or_null("YSorted") as Node2D
	if target == null:
		target = map_root
	var count: int = _spawn_list(target, STANDALONE_POIS[map_path] as Array)
	if map_path == "res://maps/cave.tscn":
		count += MeadowBiomeKitSpawner.attach_to_cave(target)
	return count


static func _spawn_list(target: Node2D, entries: Array, rid: StringName = &"") -> int:
	var added: int = 0
	for item_v: Variant in entries:
		var item: Dictionary = item_v as Dictionary
		var kind: String = str(item.get("kind", ""))
		match kind:
			"mining":
				if _spawn_mining(target, item):
					added += 1
			"camp":
				if _spawn_camp(target, item, rid):
					added += 1
			"vignette":
				if _spawn_vignette(target, item):
					added += 1
			"forage":
				if _spawn_forage(target, item):
					added += 1
	return added


static func _spawn_mining(target: Node2D, item: Dictionary) -> bool:
	var nid: String = str(item["id"])
	var node_name: String = "MiningNode_%s" % nid
	if target.get_node_or_null(node_name) != null:
		return false
	var mn: MiningNode = MiningNode.new()
	mn.name = node_name
	mn.position = item["pos"] as Vector2
	mn.configure(nid, str(item.get("vein", "ore")), str(item.get("style", "rock")))
	target.add_child(mn)
	return true


static func _infer_region_id(target: Node2D) -> StringName:
	if target == null:
		return &""
	var cur: Node = target
	while cur != null:
		var key: StringName = StringName(String(cur.name).to_snake_case())
		if WorldTransportSim.REGION_ROAD_PATHS.has(key) or REGION_POIS.has(key):
			return key
		cur = cur.get_parent()
	return &""


static func _collect_region_road_polylines(rid: StringName) -> Array[Array]:
	var polylines: Array[Array] = []
	if rid == &"":
		return polylines
	if WorldTransportSim.REGION_ROAD_PATHS.has(rid):
		polylines.append(WorldTransportSim.REGION_ROAD_PATHS[rid] as Array)
	if rid == &"road" and WorldTransportSim.REGION_ROAD_PATHS.has(&"road_from_west"):
		polylines.append(WorldTransportSim.REGION_ROAD_PATHS[&"road_from_west"] as Array)
	elif rid == &"ibu_kota" and WorldTransportSim.REGION_ROAD_PATHS.has(&"ibu_kota_west"):
		polylines.append(WorldTransportSim.REGION_ROAD_PATHS[&"ibu_kota_west"] as Array)
	return polylines


static func _min_dist_to_polylines(pt: Vector2, polylines: Array[Array]) -> float:
	var best: float = INF
	for poly: Array in polylines:
		var n: int = poly.size()
		if n == 1:
			best = minf(best, pt.distance_to(poly[0] as Vector2))
		for i: int in range(n - 1):
			var a: Vector2 = poly[i] as Vector2
			var b: Vector2 = poly[i + 1] as Vector2
			var closest: Vector2 = Geometry2D.get_closest_point_to_segment(pt, a, b)
			best = minf(best, pt.distance_to(closest))
	return best


static func _is_camp_near_road_corridor(cand: Vector2, polylines: Array[Array], min_clear_px: float = 44.0) -> bool:
	if polylines.is_empty():
		return false
	for check_pt: Vector2 in [cand, cand + Vector2(22.0, -4.0), cand + Vector2(-22.0, 4.0)]:
		if _min_dist_to_polylines(check_pt, polylines) < min_clear_px:
			return true
	return false


static func _resolve_camp_clear_pos(target: Node2D, base_pos: Vector2, rid: StringName = &"") -> Vector2:
	if target == null:
		return base_pos
	var eff_rid: StringName = rid if rid != &"" else _infer_region_id(target)
	var polylines: Array[Array] = _collect_region_road_polylines(eff_rid)
	var tree_positions: Array[Vector2] = []
	for child: Node in target.get_children():
		if child is SproutTree:
			tree_positions.append((child as Node2D).position)
	if tree_positions.is_empty() and not _is_camp_near_road_corridor(base_pos, polylines):
		return base_pos
	var candidates: Array[Vector2] = [
		Vector2.ZERO,
		Vector2(-48.0, 0.0),
		Vector2(48.0, 0.0),
		Vector2(0.0, -44.0),
		Vector2(0.0, 44.0),
		Vector2(-56.0, -32.0),
		Vector2(56.0, -32.0),
	]
	for off: Vector2 in candidates:
		var cand: Vector2 = base_pos + off
		if _is_camp_near_road_corridor(cand, polylines):
			continue
		var blocked: bool = false
		for tp: Vector2 in tree_positions:
			var dx: float = absf(tp.x - cand.x)
			var dy: float = tp.y - cand.y
			if dx < 36.0 and dy > -16.0 and dy < 82.0:
				blocked = true
				break
		if not blocked:
			return cand
	return base_pos


static func _spawn_camp(target: Node2D, item: Dictionary, rid: StringName = &"") -> bool:
	var cid: String = str(item["id"])
	var node_name: String = "TravelCamp_%s" % cid
	if target.get_node_or_null(node_name) != null:
		return false
	var camp: Node2D = Node2D.new()
	camp.name = node_name
	camp.position = _resolve_camp_clear_pos(target, item["pos"] as Vector2, rid)
	camp.y_sort_enabled = true

	# 1) Api unggun utama + CampfireRig (otomatis menyediakan CookingSpot memasak & PointLight2D!)
	var fire_base: StaticBody2D = StaticBody2D.new()
	fire_base.name = "CampfireBase"
	fire_base.collision_layer = 1
	fire_base.collision_mask = 0
	var fcs: CollisionShape2D = CollisionShape2D.new()
	var fsh: RectangleShape2D = RectangleShape2D.new()
	fsh.size = Vector2(16.0, 10.0)
	fcs.shape = fsh
	fcs.position = Vector2(0.0, -3.0)
	fire_base.add_child(fcs)
	var fspr: Sprite2D = Sprite2D.new()
	fspr.name = "Sprite"
	fspr.texture = CAMPFIRE_BASE_TEX
	fspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fspr.offset = Vector2(0.0, -6.0)
	fire_base.add_child(fspr)
	var rig: CampfireRig = CampfireRig.new()
	rig.name = "CampfireRig"
	fire_base.add_child(rig)
	camp.add_child(fire_base)

	# 2) Bangku kayu + titik istirahat hangat (camp_rest) di sisi kiri api unggun
	var rest_seat: Node2D = Node2D.new()
	rest_seat.name = "CampRestBench"
	rest_seat.position = Vector2(-22.0, 4.0)
	var bspr: Sprite2D = Sprite2D.new()
	bspr.texture = BENCH_WOOD_TEX
	bspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bspr.offset = Vector2(0.0, -6.0)
	rest_seat.add_child(bspr)
	var env_rest: WorldPropInteractable = WorldPropInteractable.new()
	env_rest.name = "EnvInteractable"
	env_rest.configure("camp_rest", "camp_%s" % cid, str(item.get("title", "Perkemahan")), "", 24.0)
	rest_seat.add_child(env_rest)
	camp.add_child(rest_seat)

	# 3) Tumpukan kayu bakar di sisi kanan sebagai jangkar visual perkemahan
	var logs: Sprite2D = Sprite2D.new()
	logs.name = "CampWoodpile"
	logs.position = Vector2(22.0, -4.0)
	logs.texture = WOODPILE_TEX
	logs.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	logs.scale = Vector2(0.72, 0.72)
	logs.offset = Vector2(0.0, -8.0)
	camp.add_child(logs)

	target.add_child(camp)
	return true


static func _spawn_vignette(target: Node2D, item: Dictionary) -> bool:
	var vid: String = str(item["id"])
	var node_name: String = "WildVignette_%s" % vid
	if target.get_node_or_null(node_name) != null:
		return false
	var prop_type: String = str(item.get("prop", "signpost"))
	var body: StaticBody2D = StaticBody2D.new()
	body.name = node_name
	body.position = item["pos"] as Vector2
	body.collision_layer = 1
	body.collision_mask = 0

	var bcs: CollisionShape2D = CollisionShape2D.new()
	var bsh: RectangleShape2D = RectangleShape2D.new()
	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite"
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	match prop_type:
		"cart":
			spr.texture = CART_TEX
			spr.offset = Vector2(0.0, -10.0)
			bsh.size = Vector2(24.0, 12.0)
		"boat":
			spr.texture = BOAT_TEX
			spr.offset = Vector2(0.0, -8.0)
			bsh.size = Vector2(24.0, 12.0)
		"tombstone":
			spr.texture = TOMBSTONE_TEX
			spr.offset = Vector2(0.0, -10.0)
			bsh.size = Vector2(14.0, 8.0)
		_:
			spr.texture = SIGNPOST_TEX
			spr.offset = Vector2(0.0, -10.0)
			bsh.size = Vector2(12.0, 8.0)
	bcs.shape = bsh
	bcs.position = Vector2(0.0, -3.0)
	body.add_child(bcs)
	body.add_child(spr)

	var env_area: WorldPropInteractable = WorldPropInteractable.new()
	env_area.name = "EnvInteractable"
	env_area.configure(
		"inspect",
		"wild_%s" % vid,
		str(item.get("title", "Tanda Alam")),
		str(item.get("lore", "")),
		26.0
	)
	body.add_child(env_area)
	target.add_child(body)

	# Tambahkan 1 peti kayu/guci tebas di samping gerobak/tugu sebagai imbalan eksplorasi ringan!
	if prop_type in ["cart", "tombstone"]:
		var d_name: String = "WildLootCrate_%s" % vid
		if target.get_node_or_null(d_name) == null:
			var dp: DestructibleProp = DestructibleProp.new()
			dp.name = d_name
			dp.position = (item["pos"] as Vector2) + Vector2(22.0, 6.0)
			dp.configure("crate" if prop_type == "cart" else "pot", false)
			target.add_child(dp)
	return true


static func _spawn_forage(target: Node2D, item: Dictionary) -> bool:
	var fid: String = str(item["id"])
	var node_name: String = "WildForage_%s" % fid
	if target.get_node_or_null(node_name) != null:
		return false
	var holder: Node2D = Node2D.new()
	holder.name = node_name
	holder.position = item["pos"] as Vector2

	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite"
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var st: String = str(item.get("style", "berry"))
	match st:
		"swamp":
			spr.texture = BUSH_SWAMP_TEX
		"snow":
			spr.texture = BUSH_SNOW_TEX
		_:
			spr.texture = BUSH_BERRY_TEX
	spr.offset = Vector2(0.0, -8.0)
	holder.add_child(spr)

	var env_herb: WorldPropInteractable = WorldPropInteractable.new()
	env_herb.name = "EnvInteractable"
	env_herb.configure("herb", "wild_forage_%s" % fid, str(item.get("title", "Rumpun Herba")), "", 24.0)
	holder.add_child(env_herb)
	target.add_child(holder)
	return true

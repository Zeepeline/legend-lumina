class_name WorldEnvBinder
extends RefCounted
## Pengikat otomatis interaksi lingkungan ke seluruh properti/bangunan desa & kota saat peta dimuat.
## Idempoten (tidak menggandakan node jika dipanggil ulang), aman untuk headless maupun runtime.

const TEX_SIGNPOST: Texture2D = preload("res://assets/art/props/prop_signpost.png")
const TEX_CRATE_SMALL: Texture2D = preload("res://assets/art/props/prop_crate_small.png")
const TEX_ROCK_RIVER: Texture2D = preload("res://assets/art/nature/rock_river.png")
const TEX_CAVE_CRYSTAL: Texture2D = preload("res://assets/art/props/prop_cave_crystal.png")
const TEX_CITY_BOARD: Texture2D = preload("res://assets/art/props/gpt_city_board.png")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")

## Pos Persinggahan Jasa Kereta Kafilah (Fast Travel in-world) di 4 pemukiman utama (di road ada NPC KusirKafilah).
const CARAVAN_POSTS: Dictionary = {
	&"village": {"pos": Vector2(552.0, 892.0), "title": "Pos Kafilah Desa Lumina"},
	&"meadow": {"pos": Vector2(366.0, 392.0), "title": "Pos Kafilah Desa Kincir"},
	&"kgate": {"pos": Vector2(1420.0, 588.0), "title": "Pos Kafilah Gerbang Kota"},
	&"kpasar": {"pos": Vector2(748.0, 916.0), "title": "Pos Kafilah Pasar Lumina"},
}

## Papan Rekor & Tantangan Gelanggang Distrik Bawah.
const ARENA_BOARDS: Dictionary = {
	&"kbawah": {"pos": Vector2(672.0, 742.0), "title": "Papan Rekor Gelanggang"},
}

## Objek penyelidikan fisik untuk side quest konflik lokal & investigasi penyelundupan kristal (Bab 6).
const REGIONAL_CLUE_PROPS: Dictionary = {
	&"meadow": {
		"node_name": "MeadowBoundaryMarker",
		"clue_id": "meadow_boundary_marker",
		"title": "Patok Batas Ladang Baru",
		"pos": Vector2(448.0, 296.0),
		"tex_kind": "signpost",
		"radius": 28.0,
	},
	&"road": {
		"node_name": "RoadSupplyCart",
		"clue_id": "road_supply_cart",
		"title": "Karung Pangan Desa Kincir",
		"pos": Vector2(486.0, 1180.0),
		"tex_kind": "crate",
		"radius": 28.0,
	},
	&"river": {
		"node_name": "RiverClaritySpot",
		"clue_id": "river_clarity_spot",
		"title": "Tepian Air Sungai Senja",
		"pos": Vector2(1144.0, 686.0),
		"tex_kind": "river_rock",
		"radius": 30.0,
	},
	&"kpasar": {
		"node_name": "MarketSmuggleCrate",
		"clue_id": "kpasar_smuggle_crate",
		"title": "Peti Bersegel Serikat Dagang",
		"pos": Vector2(1130.0, 340.0),
		"tex_kind": "smuggle_crate",
		"radius": 28.0,
	},
}

const LANDMARK_INSPECT: Dictionary = {
	"PasarBakery": ["Toko Roti Pasar Lumina", "Aroma gandum panggang dari Desa Kincir selalu menguar dari oven bata toko roti tertua di Pasar Lumina."],
	"LuminaCathedral": ["Katedral Cahaya Lumina", "Katedral megah tempat warga berdoa dan menyimpan catatan suci Penjaga Cahaya."],
	"NobleManor": ["Manor Bangsawan Utara", "Kediaman keluarga bangsawan tua yang dahulu membiayai pembangunan tembok Kota Lumina."],
	"ArenaHall": ["Gelanggang Pertarungan Lumina", "Pintu gerbang Gelanggang tempat para petarung menguji teknik di hadapan warga Distrik Bawah."],
	"EastMausoleum": ["Makam Kehormatan Timur", "Makam tenang bagi para pahlawan penjaga gerbang yang gugur menjaga kedamaian kota."],
	"Gatehouse": ["Gerbang Seribu Lentera", "Gerbang utama Kota Lumina yang tak pernah padam lenteranya siang maupun malam."],
	"AcadDragonStatueW": ["Patung Naga Penjaga Akademi", "Patung batu tua lambang kebijaksanaan yang telah berdiri sejak Akademi Sihir didirikan."],
}

## Klaster guci & peti tebas aman di halaman belakang kota (bebas jalan, pintu, & NPC).
const CITY_DESTRUCTIBLES: Dictionary = {
	&"kgate": [
		{"pos": Vector2(142.0, 560.0), "kind": "crate"},
		{"pos": Vector2(158.0, 564.0), "kind": "pot"},
		{"pos": Vector2(902.0, 588.0), "kind": "pot"},
		{"pos": Vector2(1456.0, 548.0), "kind": "crate"},
	],
	&"kbawah": [
		{"pos": Vector2(132.0, 278.0), "kind": "crate"},
		{"pos": Vector2(148.0, 282.0), "kind": "pot"},
		{"pos": Vector2(704.0, 804.0), "kind": "pot"},
		{"pos": Vector2(720.0, 808.0), "kind": "crate"},
	],
}


static func attach_to_region(chunk: Node2D, rid: StringName) -> int:
	if chunk == null:
		return 0
	var ysorted: Node = chunk.get_node_or_null("YSorted")
	if ysorted == null:
		ysorted = chunk
	var bound: int = 0
	var crop_herb_pts: Array[Vector2] = []

	for child: Node in ysorted.get_children():
		if not (child is Node2D):
			continue
		if child is NpcActor or child is EnemyBase or child.get("chest_id") != null:
			continue
		var cname: String = String(child.name)

		# 1) Papan Maklumat Balai Dewan di Permukiman -> Papan Misi & Warta interaktif
		if rid == &"kpermukiman" and cname == "DewanNoticeBoard":
			if child.get_node_or_null("ReadableProp") == null:
				_attach_dewan_board(child)
				bound += 1
			continue

		# Lewati properti yang sudah punya interaksi khusus (bangku, papan baca, perapian masak)
		if child.get_node_or_null("EnvInteractable") != null:
			if cname.to_lower().begins_with("crop_"):
				crop_herb_pts.append((child as Node2D).position)
			continue
		if child.get_node_or_null("SeatInteractable") != null or child.get_node_or_null("ReadableProp") != null or child.get_node_or_null("CookingSpot") != null:
			continue

		var tex_path: String = _extract_sprite_tex_path(child).to_lower()
		var lower_name: String = cname.to_lower()
		var unique_id: String = "%s_%s" % [String(rid), cname]

		# Lapak pasar sadar-jam (terpal tutup malam & panji meriah di Hari Pasar)
		if (lower_name.begins_with("stall") or lower_name.contains("marketstall") or lower_name.contains("nightstall") or tex_path.contains("stall")) and child.get_node_or_null("MarketStallRig") == null:
			var stall_rig: MarketStallRig = MarketStallRig.new()
			stall_rig.name = "MarketStallRig"
			if child is LayeredBuilding and lower_name.begins_with("stall"):
				stall_rig.configure_layered(child as LayeredBuilding, lower_name.contains("night"))
			else:
				var stall_spr: Sprite2D = _find_first_sprite(child)
				stall_rig.configure(stall_spr, lower_name.contains("night"))
			child.add_child(stall_rig)
			bound += 1

		if lower_name.contains("well") or tex_path.contains("sp_b_well") or tex_path.contains("sp_b_covered_well"):
			_add_env_area(child, "well", unique_id, "Sumur", "", 36.0, Vector2(0.0, -8.0))
			bound += 1
		elif lower_name.contains("fountain") or lower_name.contains("starpond") or tex_path.contains("fountain") or tex_path.contains("star_pond"):
			_add_env_area(child, "fountain", unique_id, "Air Mancur", "", 54.0, Vector2(0.0, -14.0))
			bound += 1
		elif tex_path.contains("city_herb_box") or tex_path.contains("acad_veg_garden") or tex_path.contains("village_farm_wheat") or tex_path.contains("/crop_"):
			if lower_name.begins_with("crop_"):
				var cpos: Vector2 = (child as Node2D).position
				var too_close: bool = false
				for hp: Vector2 in crop_herb_pts:
					if hp.distance_to(cpos) < 56.0:
						too_close = true
						break
				if too_close:
					continue
				crop_herb_pts.append(cpos)
			_add_env_area(child, "herb", unique_id, "Kebun Herbal", "", 28.0, Vector2(0.0, -4.0))
			bound += 1
		elif lower_name.contains("lamp") or tex_path.contains("gpt_city_lamp") or tex_path.contains("lamppost") or tex_path.contains("acad_lamp"):
			_add_env_area(child, "lantern", unique_id, "Lentera Jalan", "", 26.0, Vector2(0.0, -4.0))
			bound += 1
		elif lower_name.contains("dummy") or lower_name.contains("target") or tex_path.contains("gar_dummy") or tex_path.contains("gar_target") or tex_path.contains("acad_dummy"):
			_add_env_area(child, "training_dummy", unique_id, "Sasaran Latih", "", 28.0, Vector2(0.0, -6.0))
			bound += 1
		elif lower_name.contains("blacksmith") or lower_name.contains("smith") or tex_path.contains("sp_blacksmith_") or tex_path.contains("bld_forge"):
			_add_env_area(child, "forge", unique_id, "Tungku Pandai Besi", "", 48.0, Vector2(0.0, 4.0))
			bound += 1
		elif tex_path.contains("city_chop_stump"):
			_add_env_area(child, "wood_chop", unique_id, "Tunggul Kayu", "", 26.0, Vector2(0.0, -4.0))
			bound += 1
		elif LANDMARK_INSPECT.has(cname):
			var info: Array = LANDMARK_INSPECT[cname] as Array
			var rad: float = 48.0 if cname in ["BalaiDewan", "LuminaCathedral", "NobleManor", "ArenaHall", "Gatehouse"] else 34.0
			_add_env_area(child, "inspect", unique_id, str(info[0]), str(info[1]), rad, Vector2(0.0, 6.0))
			bound += 1

	# 2) Tebar klaster guci/peti tebas aman di halaman belakang kota (idempoten)
	if CITY_DESTRUCTIBLES.has(rid):
		var d_list: Array = CITY_DESTRUCTIBLES[rid] as Array
		for i: int in d_list.size():
			var dname: String = "CityDestructible_%s_%d" % [String(rid), i]
			if ysorted.get_node_or_null(dname) != null:
				continue
			var item: Dictionary = d_list[i] as Dictionary
			var dp: DestructibleProp = DestructibleProp.new()
			dp.name = dname
			dp.position = item["pos"] as Vector2
			dp.configure(str(item["kind"]), false)
			ysorted.add_child(dp)
			bound += 1

	# 3) Pasang objek penyelidikan konflik lokal & penyelundupan kristal (idempoten)
	if REGIONAL_CLUE_PROPS.has(rid):
		var cfg: Dictionary = REGIONAL_CLUE_PROPS[rid] as Dictionary
		if _spawn_regional_clue(ysorted, cfg):
			bound += 1

	# 4) Pasang Pos Jasa Kereta Kafilah (Fast Travel in-world) & Papan Rekor Gelanggang (idempoten)
	if CARAVAN_POSTS.has(rid):
		var ccfg: Dictionary = CARAVAN_POSTS[rid] as Dictionary
		if _spawn_utility_post(ysorted, "CaravanPost_%s" % String(rid), ccfg["pos"] as Vector2, TEX_SIGNPOST, Vector2(0.0, -11.0), "caravan", "caravan_%s" % String(rid), str(ccfg["title"]), 26.0):
			bound += 1
	if ARENA_BOARDS.has(rid):
		var acfg: Dictionary = ARENA_BOARDS[rid] as Dictionary
		if _spawn_utility_post(ysorted, "ArenaRecordBoard", acfg["pos"] as Vector2, TEX_CITY_BOARD, Vector2(0.0, -14.0), "arena_board", "arena_board_kbawah", str(acfg["title"]), 26.0):
			bound += 1

	# 5) Pasang properti keseharian reaktif (sepatu depan pintu, kafe kampus, kebun, jemuran)
	if rid in [&"village", &"kpermukiman", &"kpasar", &"kgate", &"kbawah", &"kakademi", &"meadow", &"lake"]:
		if chunk.get_node_or_null("LivedInPropsRig") == null:
			var lived_rig: LivedInPropsRig = LivedInPropsRig.new()
			lived_rig.name = "LivedInPropsRig"
			lived_rig.configure(rid, ysorted)
			chunk.add_child(lived_rig)
			bound += 1

	# 6) Pasang atmosfer magis khusus Distrik Akademi (rune praktikum, fairy lights, burung, kunang-kunang)
	if rid == &"kakademi" and chunk.get_node_or_null("AcademyAtmosphereRig") == null:
		var acad_rig: AcademyAtmosphereRig = AcademyAtmosphereRig.new()
		acad_rig.name = "AcademyAtmosphereRig"
		chunk.add_child(acad_rig)
		bound += 1

	# 7) Pasang 4 aktivitas interaktif harian kampus Akademi (Observatorium, Rumah Kaca, Kafe, Praktikum Rune)
	if rid == &"kakademi" and chunk.get_node_or_null("AcademyActivitiesRig") == null:
		var act_rig: AcademyActivitiesRig = AcademyActivitiesRig.new()
		act_rig.name = "AcademyActivitiesRig"
		chunk.add_child(act_rig)
		bound += 1

	# 8) Pasang Festival Hari Pasar, Lentera Langit Malam, & Merpati Alun-Alun di kpasar & village
	if rid in [&"kpasar", &"village"] and chunk.get_node_or_null("MarketFestivalRig") == null:
		var fest_rig: MarketFestivalRig = MarketFestivalRig.new()
		fest_rig.name = "MarketFestivalRig"
		fest_rig.configure(rid)
		chunk.add_child(fest_rig)
		bound += 1

	# 9) Pasang atmosfer hidup & aktivitas khas 3 distrik Kota Lumina (kgate, kpermukiman, kbawah)
	if rid in [&"kgate", &"kpermukiman", &"kbawah"] and chunk.get_node_or_null("CityDistrictAtmosphereRig") == null:
		var dist_rig: CityDistrictAtmosphereRig = CityDistrictAtmosphereRig.new()
		dist_rig.name = "CityDistrictAtmosphereRig"
		dist_rig.configure(rid)
		chunk.add_child(dist_rig)
		bound += 1

	# 10) Pasang Contact Shadow, Ground Blending, Panji/Obor, & Lampu Menara Tembok Kota
	if rid in [&"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah"]:
		bound += BuildingGroundPolish.attach_to_city_walls(chunk)

	# 11) Pasang NPC Penjaga Patroli di Atas Tembok Kota & Benteng Gerbang Utama
	if rid in [&"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah"] and chunk.get_node_or_null("CityWallPatrolRig") == null:
		var wall_patrol: CityWallPatrolRig = CityWallPatrolRig.new()
		wall_patrol.name = "CityWallPatrolRig"
		wall_patrol.configure(rid, ysorted as Node2D)
		chunk.add_child(wall_patrol)
		bound += wall_patrol.get_guard_count()

	return bound


static func _spawn_utility_post(
	ysorted: Node,
	nname: String,
	pos: Vector2,
	tex: Texture2D,
	spr_offset: Vector2,
	kind: String,
	uid: String,
	title: String,
	radius: float
) -> bool:
	if ysorted.get_node_or_null(nname) != null:
		return false
	var body: StaticBody2D = StaticBody2D.new()
	body.name = nname
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0
	var bcs: CollisionShape2D = CollisionShape2D.new()
	var bsh: RectangleShape2D = RectangleShape2D.new()
	bsh.size = Vector2(14.0, 8.0)
	bcs.shape = bsh
	bcs.position = Vector2(0.0, -3.0)
	body.add_child(bcs)
	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.offset = spr_offset
	body.add_child(spr)
	_add_env_area(body, kind, uid, title, "", radius, Vector2(0.0, -4.0))
	ysorted.add_child(body)
	return true


static func _spawn_regional_clue(ysorted: Node, cfg: Dictionary) -> bool:
	var nname: String = str(cfg["node_name"])
	if ysorted.get_node_or_null(nname) != null:
		return false
	var body: StaticBody2D = StaticBody2D.new()
	body.name = nname
	body.position = cfg["pos"] as Vector2
	body.collision_layer = 1
	body.collision_mask = 0

	var bcs: CollisionShape2D = CollisionShape2D.new()
	var bsh: RectangleShape2D = RectangleShape2D.new()
	bsh.size = Vector2(14.0, 8.0)
	bcs.shape = bsh
	bcs.position = Vector2(0.0, -3.0)
	body.add_child(bcs)

	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tkind: String = str(cfg.get("tex_kind", "crate"))
	match tkind:
		"signpost":
			spr.texture = TEX_SIGNPOST
			spr.offset = Vector2(0.0, -11.0)
		"river_rock":
			spr.texture = TEX_ROCK_RIVER
			spr.offset = Vector2(0.0, -6.0)
		_:
			spr.texture = TEX_CRATE_SMALL
			spr.offset = Vector2(0.0, -8.0)
	body.add_child(spr)

	if tkind == "smuggle_crate":
		var cryst: Sprite2D = Sprite2D.new()
		cryst.name = "CrystalGlint"
		cryst.texture = TEX_CAVE_CRYSTAL
		cryst.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cryst.position = Vector2(6.0, -2.0)
		cryst.scale = Vector2(0.45, 0.45)
		cryst.offset = Vector2(0.0, -8.0)
		if GameStateStore.ref == null or GameStateStore.ref.visual_quality_high:
			var smat: ShaderMaterial = ShaderMaterial.new()
			smat.shader = SHIMMER_SHADER
			smat.set_shader_parameter(&"shine_color", Color(0.54, 0.94, 1.0, 1.0))
			smat.set_shader_parameter(&"shine_strength", 0.48)
			smat.set_shader_parameter(&"cycle_seconds", 3.6)
			cryst.material = smat
		body.add_child(cryst)
	elif tkind == "river_rock":
		if GameStateStore.ref == null or GameStateStore.ref.visual_quality_high:
			var rmat: ShaderMaterial = ShaderMaterial.new()
			rmat.shader = SHIMMER_SHADER
			rmat.set_shader_parameter(&"shine_color", Color(0.62, 0.95, 1.0, 1.0))
			rmat.set_shader_parameter(&"shine_strength", 0.30)
			rmat.set_shader_parameter(&"cycle_seconds", 4.2)
			spr.material = rmat

	_add_env_area(
		body,
		"clue",
		str(cfg["clue_id"]),
		str(cfg["title"]),
		"",
		float(cfg.get("radius", 28.0)),
		Vector2(0.0, -4.0)
	)
	ysorted.add_child(body)
	return true


static func _find_first_sprite(node: Node) -> Sprite2D:
	var spr: Sprite2D = node as Sprite2D
	if spr == null:
		spr = node.get_node_or_null("Sprite2D") as Sprite2D
	if spr == null:
		spr = node.get_node_or_null("Sprite") as Sprite2D
	return spr


static func _extract_sprite_tex_path(node: Node) -> String:
	var spr: Sprite2D = node as Sprite2D
	if spr == null:
		spr = node.get_node_or_null("Sprite2D") as Sprite2D
	if spr == null:
		spr = node.get_node_or_null("Sprite") as Sprite2D
	if spr != null and spr.texture != null:
		if spr.texture is AtlasTexture and (spr.texture as AtlasTexture).atlas != null:
			return (spr.texture as AtlasTexture).atlas.resource_path
		return spr.texture.resource_path
	var aspr: AnimatedSprite2D = node.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if aspr != null and aspr.sprite_frames != null and aspr.sprite_frames.has_animation(&"default") and aspr.sprite_frames.get_frame_count(&"default") > 0:
		var ft: Texture2D = aspr.sprite_frames.get_frame_texture(&"default", 0)
		if ft is AtlasTexture and (ft as AtlasTexture).atlas != null:
			return (ft as AtlasTexture).atlas.resource_path
		if ft != null:
			return ft.resource_path
	return node.scene_file_path


static func _add_env_area(
	parent_node: Node,
	kind: String,
	unique_id: String,
	title: String,
	lore_text: String,
	radius: float,
	offset: Vector2
) -> void:
	var area: WorldPropInteractable = WorldPropInteractable.new()
	area.name = "EnvInteractable"
	area.position = offset
	area.configure(kind, unique_id, title, lore_text, radius)
	parent_node.add_child(area)


static func _attach_dewan_board(board_node: Node) -> void:
	var rp: ReadableProp = ReadableProp.new()
	rp.name = "ReadableProp"
	rp.collision_layer = 64
	rp.collision_mask = 0
	rp.configure(
		&"board_dewan",
		"ui_board_dewan",
		true,
		PackedStringArray(["board_dewan_1", "board_dewan_2", "board_dewan_3"])
	)
	var cs: CollisionShape2D = CollisionShape2D.new()
	var cc: CircleShape2D = CircleShape2D.new()
	cc.radius = 28.0
	cs.shape = cc
	rp.add_child(cs)
	board_node.add_child(rp)

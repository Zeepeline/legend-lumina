extends SceneTree
## Tes regresi & verifikasi untuk res://tests/audit_env_ux.gd:
## - Deteksi flag runtime lengkap (CollectionDatabase, FishingSpot, WorldSecretsSpawner, WorldEnvBinder, DestructibleProp)
## - Cakupan jenis quest baru (flag_count, visited_all, count_or_visited) termasuk negative tests
## - Deteksi air GroundTerrain + pengecualian jembatan (BridgesData & Sprite2D Bridge*)
## - Routing standalone map (cave.tscn) & kehadiran home_gallery.tscn di INTERIORS

const AUDIT_SCRIPT: GDScript = preload("res://tests/audit_env_ux.gd")
const OVERWORLD_TS: TileSet = preload("res://maps/tilesets/lumina_overworld.tres")

var _passed: int = 0
var _failed: int = 0


func _init() -> void:
	_test_interiors_include_home_gallery()
	_test_known_world_flags_discovery()
	_test_quest_audit_positive_and_negative()
	_test_cave_standalone_spawner_and_destructible()
	_test_spawn_in_water_and_bridge_exemption()

	print_rich("[b]=== test_audit_env_ux: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _test_interiors_include_home_gallery() -> void:
	var interiors: Array = AUDIT_SCRIPT.INTERIORS
	var has_gallery: bool = false
	var gallery_path: String = ""
	for item_var: Variant in interiors:
		var item: Dictionary = item_var as Dictionary
		if str(item.get("id", "")) == "home_gallery":
			has_gallery = true
			gallery_path = str(item.get("path", ""))
			break
	_check(has_gallery, "INTERIORS memuat home_gallery")
	_check(gallery_path == "res://maps/interiors/home_gallery.tscn", "Path home_gallery sesuai")
	_check(ResourceLoader.exists(gallery_path), "Scene home_gallery.tscn tersedia di disk")


func _test_known_world_flags_discovery() -> void:
	var known: Dictionary = AUDIT_SCRIPT.collect_known_world_flags({}, {})
	var required_flags: Array[String] = [
		"curio_bottle_1",
		"curio_bottle_2",
		"curio_bottle_3",
		"curio_bottle_4",
		"cave_cracked_wall_broken",
		"chest_forest_canopy_secret",
		"chest_deepwood_canopy_secret",
		"meadow_boundary_inspected",
		"supply_road_recovered",
		"river_water_checked",
		"clue_smuggle_crate",
	]
	for fk: String in required_flags:
		_check(known.has(fk), "collect_known_world_flags menemukan '%s'" % fk)

	for rs_var: Variant in WorldSecretsSpawner.RUNESTONES.values():
		var rs: Dictionary = rs_var as Dictionary
		var rfk: String = str(rs.get("flag", ""))
		_check(not rfk.is_empty() and known.has(rfk), "collect_known_world_flags menemukan runestone flag '%s'" % rfk)

	for entry: Dictionary in CollectionDatabase.ENTRIES:
		var cf: String = str(entry.get("flag", &""))
		if not cf.is_empty():
			_check(known.has(cf), "collect_known_world_flags menemukan collection flag '%s'" % cf)


func _collect_boss_flags_from_data() -> Dictionary:
	var boss_flags: Dictionary = {}
	var dir: DirAccess = DirAccess.open("res://data/enemies")
	if dir != null:
		dir.list_dir_begin()
		var fname: String = dir.get_next()
		while not fname.is_empty():
			if fname.ends_with(".tres"):
				var full_path: String = "res://data/enemies/" + fname
				var ed: EnemyData = ResourceLoader.load(full_path) as EnemyData
				if ed != null and ed.is_boss and ed.boss_flag != &"":
					boss_flags[str(ed.boss_flag)] = true
			fname = dir.get_next()
		dir.list_dir_end()
	return boss_flags


func _test_quest_audit_positive_and_negative() -> void:
	var boss_flags: Dictionary = _collect_boss_flags_from_data()
	_check(not boss_flags.is_empty(), "Boss flags dari data/enemies/*.tres ditemukan")
	var known: Dictionary = AUDIT_SCRIPT.collect_known_world_flags(boss_flags, {})
	var real_findings: Array[String] = AUDIT_SCRIPT.audit_quest_list(QuestDatabase.QUESTS, known)
	_check(real_findings.is_empty(), "Semua QuestDatabase.QUESTS lolos audit tanpa temuan (got %d: %s)" % [
		real_findings.size(), "; ".join(real_findings),
	])

	# Negative test: pastikan audit_quest_list TIDAK membisu pada quest yang rusak
	var fake_quests: Array[Dictionary] = [
		{
			"id": &"fake_flag_all",
			"kind": "flag_all",
			"keys": [&"curio_bottle_1", &"nonexistent_flag_alpha"],
		},
		{
			"id": &"fake_flag_any",
			"kind": "flag_any",
			"keys": [&"nonexistent_flag_beta", &"nonexistent_flag_gamma"],
		},
		{
			"id": &"fake_flag_count_fail",
			"kind": "flag_count",
			"target": 3,
			"keys": [&"curio_bottle_1", &"missing_fc_1", &"missing_fc_2"],
		},
		{
			"id": &"fake_flag_count_pass",
			"kind": "flag_count",
			"target": 2,
			"keys": [&"curio_bottle_1", &"curio_bottle_2", &"missing_fc_optional"],
		},
		{
			"id": &"fake_visited_all",
			"kind": "visited_all",
			"keys": ["res://maps/village.tscn", "res://maps/does_not_exist_123.tscn"],
		},
		{
			"id": &"fake_count_or_visited",
			"kind": "count_or_visited",
			"visited_keys": ["res://maps/missing_interior_999.tscn"],
		},
	]
	var neg_findings: Array[String] = AUDIT_SCRIPT.audit_quest_list(fake_quests, known)
	var joined_neg: String = "\n".join(neg_findings)
	_check(neg_findings.size() == 5, "Negative quest test menghasilkan tepat 5 temuan (got %d)" % neg_findings.size())
	_check(joined_neg.contains("fake_flag_all"), "Menangkap flag_all tidak valid")
	_check(joined_neg.contains("fake_flag_any"), "Menangkap flag_any semua tidak valid")
	_check(joined_neg.contains("fake_flag_count_fail"), "Menangkap flag_count kekurangan flag valid")
	_check(not joined_neg.contains("fake_flag_count_pass"), "Meloloskan flag_count yang sudah memenuhi target")
	_check(joined_neg.contains("fake_visited_all"), "Menangkap visited_all path hilang")
	_check(joined_neg.contains("fake_count_or_visited"), "Menangkap count_or_visited path hilang")


func _test_cave_standalone_spawner_and_destructible() -> void:
	var cave_path: String = "res://maps/cave.tscn"
	var packed: PackedScene = ResourceLoader.load(cave_path) as PackedScene
	_check(packed != null, "cave.tscn berhasil dimuat")
	if packed == null:
		return
	var root: Node2D = packed.instantiate() as Node2D
	_check(root != null, "cave.tscn ter-instantiate sebagai Node2D")
	if root == null:
		return
	WorldSecretsSpawner.attach_standalone_map(root, cave_path)

	var found_wall: bool = false
	var found_mining: bool = false
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is DestructibleProp:
			var dp: DestructibleProp = cur as DestructibleProp
			if dp.persist_flag == &"cave_cracked_wall_broken":
				found_wall = true
		elif cur is MiningNode:
			found_mining = true
		for ch: Node in cur.get_children():
			stack.append(ch)
	_check(found_wall, "attach_standalone_map memasang CaveCrackedWall dengan persist_flag='cave_cracked_wall_broken'")
	_check(found_mining, "attach_standalone_map memasang MiningNode di cave.tscn")
	root.free()


func _test_spawn_in_water_and_bridge_exemption() -> void:
	var root: Node2D = Node2D.new()
	var gter: TileMapLayer = TileMapLayer.new()
	gter.name = "GroundTerrain"
	gter.tile_set = OVERWORLD_TS
	root.add_child(gter)

	# (5, 5) = air dangkal (12, 0), (6, 5) = air dalam (14, 1), (7, 5) = rumput (0, 0)
	gter.set_cell(Vector2i(5, 5), 0, Vector2i(12, 0))
	gter.set_cell(Vector2i(6, 5), 0, Vector2i(14, 1))
	gter.set_cell(Vector2i(7, 5), 0, Vector2i(0, 0))

	_check(AUDIT_SCRIPT.is_spawn_in_water(root, Vector2(88.0, 88.0), &"village"), "Mendeteksi air dangkal di GroundTerrain")
	_check(AUDIT_SCRIPT.is_spawn_in_water(root, Vector2(104.0, 88.0), &"village"), "Mendeteksi air dalam di GroundTerrain")
	_check(not AUDIT_SCRIPT.is_spawn_in_water(root, Vector2(120.0, 88.0), &"village"), "Rumput GroundTerrain tidak dianggap air")

	# Jembatan horizontal dari BridgesData.LIST[&"snow"] = Rect2i(664, 832, 192, 48) -> titik (760, 856) -> sel (47, 53)
	gter.set_cell(Vector2i(47, 53), 0, Vector2i(12, 1))
	_check(AUDIT_SCRIPT.is_spawn_in_water(root, Vector2(760.0, 856.0), &"village"), "Air tanpa jembatan tetap terdeteksi")
	_check(not AUDIT_SCRIPT.is_spawn_in_water(root, Vector2(760.0, 856.0), &"snow"), "Air di bawah jembatan BridgesData.LIST dikecualikan")

	# Jembatan dari Sprite2D Bridge*
	var bspr: Sprite2D = Sprite2D.new()
	bspr.name = "BridgeWoodenTest"
	var ptex: PlaceholderTexture2D = PlaceholderTexture2D.new()
	ptex.size = Vector2(32.0, 32.0)
	bspr.texture = ptex
	bspr.position = Vector2(88.0, 88.0)
	root.add_child(bspr)
	_check(not AUDIT_SCRIPT.is_spawn_in_water(root, Vector2(88.0, 88.0), &"village"), "Air di bawah Sprite2D Bridge* dikecualikan")

	root.free()

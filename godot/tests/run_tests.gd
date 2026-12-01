extends SceneTree

var _passed: int = 0
var _failed: int = 0
var _sections_done: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	_test_combat_math()
	_test_inventory_and_craft()
	_test_skills_and_quests()
	_test_game_state_and_save()
	_test_audio_service()
	_test_localization_and_sprites()
	_test_data_resources()
	_test_all_24_maps()
	_test_benua_openworld_and_hud()
	_test_river_and_bridge_connectivity()
	_test_npc_schedule_database()
	_test_npc_profession_and_ambient_pool()
	_test_npc_scene_integration()
	print_rich("[b]Test Summary: %d sections, %d passed, %d failed[/b]" % [_sections_done, _passed, _failed])
	var ok: bool = _failed == 0 and _sections_done == 13
	quit(0 if ok else 1)
	return true


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL: %s[/color]" % msg)


func _load_res(path: String) -> Resource:
	return ResourceLoader.load(path)


func _test_combat_math() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 42
	var min_hit: Dictionary = CombatMath.compute_damage(1, 999, 1, 1.0, 0.0, rng)
	_assert(int(min_hit["amount"]) == 1, "damage vs high def floors at 1")
	_assert(not bool(min_hit["is_crit"]), "0 crit chance does not crit")

	rng.seed = 99
	var c1: Dictionary = CombatMath.compute_damage(16, 4, 1, 1.0, 0.0, rng)
	rng.seed = 99
	var c3: Dictionary = CombatMath.compute_damage(16, 4, 3, 1.0, 0.0, rng)
	_assert(int(c3["amount"]) > int(c1["amount"]), "combo 3 exceeds combo 1")

	rng.seed = 99
	var chg: Dictionary = CombatMath.compute_charge_damage(16, 4, 1.0, rng)
	_assert(int(chg["amount"]) >= int(c3["amount"]), "charge spin damage >= combo 3")

	var mag_dmg: int = CombatMath.compute_magic_damage(12, 4, 1.9, rng)
	_assert(mag_dmg >= 15, "magic damage scales properly")

	var e_norm: int = CombatMath.compute_enemy_damage(20, 4, false, rng)
	var e_relax: int = CombatMath.compute_enemy_damage(20, 4, true, rng)
	_assert(e_relax < e_norm, "relaxed mode reduces enemy damage")
	_assert(CombatMath.stamina_cost(14.0, true) == 7.0, "relaxed mode halves stamina cost")
	_assert(CombatMath.compute_flask_heal(100) == 45, "flask heals 45%")

	var exp_res: Dictionary = CombatMath.apply_exp(1, 15, 25)
	_assert(int(exp_res["level"]) == 2 and int(exp_res["exp"]) == 20 and int(exp_res["levels_gained"]) == 1, "apply_exp level up")
	_sections_done += 1


func _test_inventory_and_craft() -> void:
	var inv: Dictionary = {}
	InventoryLogic.add_item(inv, &"potion", 2)
	InventoryLogic.add_item(inv, &"potion", 3)
	_assert(InventoryLogic.count_item(inv, &"potion") == 5, "add_item accumulates qty")
	_assert(InventoryLogic.remove_item(inv, &"potion", 2) and InventoryLogic.count_item(inv, &"potion") == 3, "remove_item subtracts qty")
	_assert(not InventoryLogic.remove_item(inv, &"potion", 9), "remove_item rejects insufficient qty")

	var b_fail: Dictionary = InventoryLogic.buy_item(5, inv, 10, &"ether", 1)
	_assert(not bool(b_fail["ok"]) and int(b_fail["gold"]) == 5, "buy_item fails without gold")
	var b_ok: Dictionary = InventoryLogic.buy_item(30, inv, 10, &"ether", 2)
	_assert(bool(b_ok["ok"]) and int(b_ok["gold"]) == 10 and InventoryLogic.count_item(inv, &"ether") == 2, "buy_item deducts gold and adds item")

	var s_ok: Dictionary = InventoryLogic.sell_item(10, inv, 5, &"ether", 1)
	_assert(bool(s_ok["ok"]) and int(s_ok["gold"]) == 15 and InventoryLogic.count_item(inv, &"ether") == 1, "sell_item removes item and adds gold")

	var pot_rec: Dictionary = CraftLogic.get_recipe(&"potion")
	_assert(not pot_rec.is_empty(), "CraftLogic potion recipe present")
	var craft_inv: Dictionary = {"jelly": 2}
	_assert(not CraftLogic.can_craft(craft_inv, pot_rec), "CraftLogic rejects insufficient ingredients")
	InventoryLogic.add_item(craft_inv, &"jelly", 2)
	_assert(CraftLogic.can_craft(craft_inv, pot_rec), "CraftLogic allows crafting when enough")
	_assert(CraftLogic.consume_ingredients(craft_inv, pot_rec) and InventoryLogic.count_item(craft_inv, &"jelly") == 1, "CraftLogic consumes exact ingredients")
	_sections_done += 1


func _test_skills_and_quests() -> void:
	_assert(SkillDatabase.all_ids().size() == 5, "5 magic skills defined")
	_assert(SkillDatabase.tier_for_uses(0) == 1, "tier 1 below 10 uses")
	_assert(SkillDatabase.tier_for_uses(10) == 2, "tier 2 at 10 uses")
	_assert(SkillDatabase.tier_for_uses(25) == 3, "tier 3 at 25 uses")
	_assert(SkillDatabase.tier_multiplier(3) > SkillDatabase.tier_multiplier(1), "tier 3 mult > tier 1")

	_assert(QuestDatabase.QUESTS.size() == 9, "9 quests defined")
	_assert(QuestDatabase.ACHIEVEMENTS.size() == 6, "6 achievements defined")
	var q_forest: Dictionary = QuestDatabase.get_quest(&"q_forest_bandits")
	_assert(not QuestDatabase.is_completed(q_forest, {"flags": {}}), "q_forest_bandits incomplete initially")
	_assert(QuestDatabase.is_completed(q_forest, {"flags": {"mb_goblin": true}}), "q_forest_bandits complete on mb_goblin")
	for flag: String in ["boss_gchief", "boss_gking", "boss_slaver_captain"]:
		_assert(QuestDatabase.is_completed(q_forest, {"flags": {flag: true}}), "Misi hutan mengenali " + flag)
	var q_king: Dictionary = QuestDatabase.get_quest(&"sq_goblin_king")
	for king_flag: String in ["boss_gking", "boss_goblin_king"]:
		_assert(not QuestDatabase.is_completed(q_king, {"flags": {king_flag: true}}), "Misi dua bos menunggu Ratu Laba-laba")
		_assert(QuestDatabase.is_completed(q_king, {"flags": {king_flag: true, "boss_squeen": true}}), "Misi dua bos mengenali " + king_flag)
	var q_shrines: Dictionary = QuestDatabase.get_quest(&"sq_shrines")
	_assert(QuestDatabase.is_completed(q_shrines, {"unlocked_shrines": ["a", "b", "c", "d", "e"]}), "sq_shrines completes at 5 shrines")
	var ach_city: Dictionary = QuestDatabase.ACHIEVEMENTS[5]
	_assert(not QuestDatabase.is_completed(ach_city, {"visited_maps": ["res://maps/kgate.tscn"]}), "ach_city_all needs all 5 city districts")
	_assert(QuestDatabase.is_completed(ach_city, {"visited_maps": [
		"res://maps/kgate.tscn", "res://maps/kpasar.tscn", "res://maps/kpermukiman.tscn",
		"res://maps/kakademi.tscn", "res://maps/kbawah.tscn",
	]}), "ach_city_all completes when all 5 city maps visited")
	_sections_done += 1


func _test_game_state_and_save() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	_assert(gs != null and sv != null, "autoload singletons active")
	if gs == null or sv == null:
		return

	var test_dir: String = "user://test_saves"
	sv.delete_slot(99, test_dir)
	gs.reset()

	_assert(gs.spend_mp(8) and gs.mp == 22, "spend_mp deducts mp")
	_assert(gs.restore_mp(5) == 5 and gs.mp == 27, "restore_mp caps correctly")

	var base_atk: int = gs.total_attack()
	gs.add_item(&"iron_sword", 1)
	_assert(gs.equip_weapon(&"iron_sword") and gs.total_attack() > base_atk, "equip_weapon boosts total_attack")

	var base_def: int = gs.total_defense()
	gs.add_item(&"iron_chainmail", 1)
	_assert(gs.equip_armor(&"iron_chainmail") and gs.total_defense() > base_def and gs.total_max_hp() == 120, "equip_armor boosts def & max_hp")

	gs.damage_player(30)
	_assert(gs.use_item(&"potion"), "use_item heals player")
	gs.mark_map_visited("res://maps/forest.tscn")
	gs.unlock_shrine("res://maps/forest.tscn")
	gs.advance_to_morning()
	_assert(gs.world_hour == 7.0 and gs.flask_charges == gs.flask_max, "advance_to_morning restores and sets 07:00")

	_assert(not gs.learn_skill(&"holy", 150), "learn_skill rejects when gold insufficient")
	gs.grant_rewards(0, 200)
	_assert(gs.learn_skill(&"holy", 150) and gs.learned_skills.has(&"holy"), "learn_skill learns skill and deducts gold")
	_assert(gs.cycle_active_skill() == &"holy" and gs.active_skill_id == &"holy", "cycle_active_skill cycles to holy")

	gs.add_item(&"jelly", 3)
	var before_pot: int = InventoryLogic.count_item(gs.inventory, &"potion")
	_assert(gs.craft_recipe(&"potion") and InventoryLogic.count_item(gs.inventory, &"potion") == before_pot + 1 and gs.craft_count == 1, "craft_recipe creates potion")

	gs.set_flag(&"mb_goblin", true)
	var gold_before_q: int = gs.gold
	_assert(gs.claim_quest(&"q_forest_bandits") and gs.gold > gold_before_q and gs.claimed_quests.has(&"q_forest_bandits"), "claim_quest rewards exp and gold")

	_assert(sv.save_slot(99, test_dir), "save_slot v4 writes cleanly")
	gs.reset()
	_assert(sv.load_slot(99, test_dir), "load_slot v4 restores cleanly")
	_assert(gs.equipped_weapon_id == &"iron_sword" and gs.equipped_armor_id == &"iron_chainmail", "loaded equipment matches")
	_assert(gs.learned_skills.has(&"holy") and gs.active_skill_id == &"holy", "loaded skills match")
	_assert(gs.claimed_quests.has(&"q_forest_bandits") and gs.craft_count == 1, "loaded quests & craft count match")

	var v1_payload: Dictionary = {"version": 1, "state": {"hp": 50, "max_hp": 100, "gold": 12}}
	var migrated: Dictionary = sv.migrate(v1_payload)
	var m_state: Dictionary = migrated["state"]
	_assert(int(migrated["version"]) == SaveService.SAVE_VERSION, "v1 migrates to v4")
	_assert(int(m_state.get("max_mp", 0)) == 30 and str(m_state.get("equipped_weapon_id", "")) == "starter_sword", "v2->v3 fills mp and weapon")
	_assert(str(m_state.get("active_skill_id", "")) == "fire" and (m_state.get("learned_skills", []) as Array).has("fire"), "v3->v4 fills default skills")

	var bad_dir_err: Error = DirAccess.make_dir_recursive_absolute(test_dir)
	_assert(bad_dir_err == OK or bad_dir_err == ERR_ALREADY_EXISTS, "test save dir exists")
	var bad_path: String = "%s/slot_98.json" % test_dir
	var bad_f: FileAccess = FileAccess.open(bad_path, FileAccess.WRITE)
	bad_f.store_string("{invalid json")
	bad_f.close()
	_assert(not sv.load_slot(98, test_dir), "corrupted json fails safely")
	sv.delete_slot(98, test_dir)
	sv.delete_slot(99, test_dir)
	gs.reset()
	_sections_done += 1


func _test_audio_service() -> void:
	var au: AudioService = AudioService.ref
	_assert(au != null, "AudioService active")
	if au == null:
		return
	_assert(AudioService.BGM_VILLAGE != null and AudioService.BGM_EXPLORATION != null, "village/exploration MP3 loaded")
	_assert(AudioService.BGM_BATTLE != null and AudioService.BGM_BOSS != null, "battle/boss MP3 loaded")
	_assert(AudioService.BGM_VILLAGE.loop, "BGM_VILLAGE loop enabled")
	_assert(au.region_bgm_for_map("res://maps/village.tscn") == AudioService.BGM_VILLAGE, "village maps to BGM_VILLAGE")
	_assert(au.region_bgm_for_map("res://maps/kpasar.tscn") == AudioService.BGM_VILLAGE, "kpasar maps to BGM_VILLAGE")
	_assert(au.region_bgm_for_map("res://maps/forest.tscn") == AudioService.BGM_EXPLORATION, "forest maps to BGM_EXPLORATION")
	_assert(au.region_bgm_for_map("res://maps/interiors/arena.tscn") == AudioService.BGM_BATTLE, "arena maps to BGM_BATTLE")
	for sfx_key: StringName in [&"swing", &"swing_heavy", &"hit", &"crit", &"fireball", &"spin"]:
		_assert(au._sfx_bank.has(sfx_key), "SFX bank contains %s" % sfx_key)
	_sections_done += 1


func _test_localization_and_sprites() -> void:
	TranslationServer.set_locale("id")
	_assert(tr("map_village") == "Desa Lumina", "village loc")
	_assert(tr("map_kpasar") == "Distrik Pasar", "kpasar loc")
	_assert(tr("map_kakademi") == "Distrik Akademi", "kakademi loc")
	_assert(tr("map_arsip") == "Arsip Akademi Cahaya", "arsip loc")
	_assert(tr("skill_holy") == "Lentera Suci", "skill_holy loc")
	_assert(tr("q_city_lumina") == "Gerbang Seribu Lentera", "q_city_lumina loc")
	_assert(tr("item_grilled_fish_name") == "Ikan Bakar Lumina", "grilled fish loc")
	_assert(tr("ui_journal_title") == "Jurnal, Jurus & Kerajinan", "journal title loc")
	_assert(tr("recipe_potion").contains("Ramuan"), "recipe_potion loc")

	for skin: StringName in [&"mc2_slave", &"mc2"]:
		var sf: SpriteFrames = HeroSprites.get_frames(skin)
		_assert(sf != null and sf.has_animation(&"walk_down_side") and sf.has_animation(&"atk3_side"), "HeroSprites %s valid" % skin)
	_sections_done += 1


func _test_data_resources() -> void:
	var seen_ids: Dictionary = {}
	var counts: Dictionary = {"weapons": 0, "armors": 0, "items": 0, "enemies": 0, "dialogues": 0}
	var folders: Array[Array] = [
		["weapons", "res://data/weapons"],
		["armors", "res://data/armors"],
		["items", "res://data/items"],
		["enemies", "res://data/enemies"],
		["dialogues", "res://data/dialogues"],
	]
	for pair: Array in folders:
		var tag: String = pair[0]
		var folder: String = pair[1]
		var dir: DirAccess = DirAccess.open(folder)
		_assert(dir != null, "data folder exists: %s" % folder)
		if dir == null:
			continue
		for fname: String in dir.get_files():
			var clean_name: String = fname.trim_suffix(".remap")
			if not clean_name.ends_with(".tres"):
				continue
			var full_path: String = "%s/%s" % [folder, clean_name]
			var res: Resource = _load_res(full_path)
			_assert(res != null, "resource loads: %s" % full_path)
			if res == null:
				continue
			var id_val: StringName = res.get("id")
			var unique_key: String = "%s:%s" % [folder, String(id_val)]
			_assert(not String(id_val).is_empty() and not seen_ids.has(unique_key), "unique id %s" % unique_key)
			seen_ids[unique_key] = true
			counts[tag] = int(counts[tag]) + 1
			if res is EnemyData:
				var ed: EnemyData = res as EnemyData
				_assert(ed.sprite_sheet != null, "enemy sprite_sheet non-null: %s" % ed.id)
				if ed.sprite_sheet != null:
					_assert(ed.sprite_sheet.get_width() == ed.frame_size.x * 4, "enemy width matches 4 cols: %s" % ed.id)
					_assert(ed.sprite_sheet.get_height() == ed.frame_size.y * 6, "enemy height matches 6 rows: %s" % ed.id)
			elif res is WeaponData:
				_assert(ItemDatabase.has_weapon(id_val), "ItemDatabase knows weapon %s" % id_val)
			elif res is ArmorData:
				_assert(ItemDatabase.has_armor(id_val), "ItemDatabase knows armor %s" % id_val)
			elif res is ItemData:
				_assert(ItemDatabase.get_item(id_val) != null, "ItemDatabase knows item %s" % id_val)
			elif res is DialogueData:
				var dd: DialogueData = res as DialogueData
				_assert(not dd.line_keys.is_empty(), "dialogue has lines: %s" % dd.id)
	_assert(int(counts["weapons"]) == 6, "6 WeaponData .tres present (found %d)" % counts["weapons"])
	_assert(int(counts["armors"]) == 4, "4 ArmorData .tres present (found %d)" % counts["armors"])
	_assert(int(counts["items"]) == 12, "12 ItemData .tres present (found %d)" % counts["items"])
	_assert(int(counts["enemies"]) == 24, "24 EnemyData .tres present (found %d)" % counts["enemies"])
	_assert(int(counts["dialogues"]) == 38, "38 DialogueData .tres present (found %d)" % counts["dialogues"])
	_sections_done += 1


func _test_all_24_maps() -> void:
	var maps_info: Dictionary = {
		"res://maps/village.tscn": {"size": Vector2i(64, 45), "indoor": false, "spawns": [&"default", &"from_glade", &"from_forest", &"from_meadow", &"from_lake", &"from_home", &"from_inn", &"from_elderhome", &"from_linahome"]},
		"res://maps/training_glade.tscn": {"size": Vector2i(40, 30), "indoor": false, "spawns": [&"from_village", &"default"]},
		"res://maps/forest.tscn": {"size": Vector2i(80, 75), "indoor": false, "spawns": [&"default", &"from_village", &"from_deepwood", &"from_river"]},
		"res://maps/meadow.tscn": {"size": Vector2i(90, 65), "indoor": false, "spawns": [&"default", &"from_village", &"from_cave", &"from_snow", &"from_swamp"]},
		"res://maps/lake.tscn": {"size": Vector2i(88, 62), "indoor": false, "spawns": [&"default", &"from_village", &"from_road", &"from_temple"]},
		"res://maps/cave.tscn": {"size": Vector2i(70, 58), "indoor": false, "spawns": [&"default", &"from_meadow"]},
		"res://maps/swamp.tscn": {"size": Vector2i(80, 60), "indoor": false, "spawns": [&"default", &"from_meadow", &"from_river"]},
		"res://maps/snow.tscn": {"size": Vector2i(80, 75), "indoor": false, "spawns": [&"default", &"from_meadow"]},
		"res://maps/deepwood.tscn": {"size": Vector2i(150, 112), "indoor": false, "spawns": [&"default", &"from_forest"]},
		"res://maps/river.tscn": {"size": Vector2i(162, 62), "indoor": false, "spawns": [&"default", &"from_forest", &"from_swamp"]},
		"res://maps/road.tscn": {"size": Vector2i(56, 125), "indoor": false, "spawns": [&"default", &"from_lake", &"from_kgate"]},
		"res://maps/kgate.tscn": {"size": Vector2i(118, 56), "indoor": false, "spawns": [&"default", &"from_road", &"from_kpasar"]},
		"res://maps/kpasar.tscn": {"size": Vector2i(100, 75), "indoor": false, "spawns": [&"default", &"from_kgate", &"from_kakademi", &"from_kbawah", &"from_kpermukiman", &"from_kinn"]},
		"res://maps/kpermukiman.tscn": {"size": Vector2i(88, 62), "indoor": false, "spawns": [&"default", &"from_kpasar"]},
		"res://maps/kakademi.tscn": {"size": Vector2i(88, 62), "indoor": false, "spawns": [&"default", &"from_kpasar", &"from_arsip"]},
		"res://maps/kbawah.tscn": {"size": Vector2i(75, 62), "indoor": false, "spawns": [&"default", &"from_kpasar", &"from_arena"]},
		"res://maps/interiors/home.tscn": {"size": Vector2i.ZERO, "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/inn.tscn": {"size": Vector2i.ZERO, "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/elderhome.tscn": {"size": Vector2i.ZERO, "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/linahome.tscn": {"size": Vector2i.ZERO, "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/temple.tscn": {"size": Vector2i(20, 16), "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/kinn.tscn": {"size": Vector2i(20, 16), "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/arsip.tscn": {"size": Vector2i(20, 16), "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/arena.tscn": {"size": Vector2i(28, 22), "indoor": true, "spawns": [&"default"]},
	}
	var allowed_tree_species: Dictionary = {
		"res://maps/village.tscn": ["big", "tall", "apple", "orange"],
		"res://maps/training_glade.tscn": ["big_dark", "tall_dark"],
		"res://maps/forest.tscn": ["big_dark", "tall_dark"],
		"res://maps/meadow.tscn": ["big", "tall"],
		"res://maps/lake.tscn": ["river_big", "river_tall"],
		"res://maps/swamp.tscn": ["swamp"],
		"res://maps/snow.tscn": ["snow", "snow_tall"],
		"res://maps/deepwood.tscn": ["giant", "tall_dark"],
		"res://maps/river.tscn": ["river_big", "river_tall"],
		"res://maps/road.tscn": ["dry_big", "dry_tall"],
	}

	var instantiated: Dictionary = {}
	for path: String in maps_info:
		var packed: PackedScene = _load_res(path) as PackedScene
		_assert(packed != null, "map loads: %s" % path)
		if packed == null:
			continue
		var map_node: Node = packed.instantiate()
		instantiated[path] = map_node
		var spec: Dictionary = maps_info[path]
		_assert(bool(map_node.get_meta("is_indoor", false)) == bool(spec["indoor"]), "%s is_indoor flag matches" % path)
		if not bool(spec["indoor"]):
			_assert(is_equal_approx(float(map_node.get_meta("camera_zoom", 1.0)), 1.25), "%s outdoor camera_zoom == 1.25" % path)
			var bare_count: int = int(map_node.get_meta("bare_ground_patch_count", 0))
			if path in ["res://maps/village.tscn", "res://maps/forest.tscn", "res://maps/meadow.tscn"]:
				_assert(bare_count > 0, "%s has contextual bare-ground patches" % path)
			elif path in ["res://maps/swamp.tscn", "res://maps/snow.tscn", "res://maps/kgate.tscn"]:
				_assert(bare_count == 0, "%s excludes bare-ground patches" % path)

		var expected_sz: Vector2i = spec["size"]
		if expected_sz != Vector2i.ZERO:
			var dirt: TileMapLayer = map_node.get_node_or_null("GroundDirt") as TileMapLayer
			var gspr: Sprite2D = map_node.get_node_or_null("GroundSprite") as Sprite2D
			var gter: TileMapLayer = map_node.get_node_or_null("GroundTerrain") as TileMapLayer
			_assert(dirt != null or gter != null or (gspr != null and gspr.texture != null), "%s has ground layer" % path)
			if dirt != null:
				_assert(dirt.tile_set != null and dirt.tile_set.resource_path == "res://maps/tilesets/sprout_overworld.tres", "%s shares sprout_overworld.tres" % path)
				_assert(dirt.get_used_rect().size == expected_sz, "%s GroundDirt size matches %s" % [path, expected_sz])
				var holes: int = 0
				for r: int in expected_sz.y:
					for c: int in expected_sz.x:
						if dirt.get_cell_source_id(Vector2i(c, r)) == -1:
							holes += 1
				_assert(holes == 0, "%s GroundDirt has 0 holes" % path)
			if not bool(spec["indoor"]):
				var grass: TileMapLayer = map_node.get_node_or_null("GroundGrass") as TileMapLayer
				if grass != null and dirt != null:
					_assert(grass.get_used_cells().size() > 80, "%s GroundGrass painted" % path)
					_assert(dirt.z_index < 0 and grass.z_index < 0, "%s ground layers keep negative z_index" % path)
				elif gter != null:
					_assert(gter.z_index < 0 and gter.get_used_cells().size() > 80, "%s GroundTerrain valid" % path)
				else:
					_assert(gspr != null and gspr.z_index < 0, "%s GroundSprite keeps negative z_index" % path)
		else:
			var room_bg: Sprite2D = map_node.get_node_or_null("RoomBg") as Sprite2D
			_assert(room_bg != null and room_bg.texture != null, "%s RoomBg valid" % path)

		var ysorted: Node = map_node.get_node_or_null("YSorted")
		if ysorted != null:
			for ch: Node in ysorted.get_children():
				if ch is SproutTree and allowed_tree_species.has(path):
					var allowed_species: Array = allowed_tree_species[path] as Array
					var tree_variant: String = (ch as SproutTree).variant
					_assert(tree_variant in allowed_species, "%s tree %s matches its biome" % [path, tree_variant])
				if ch is NpcActor:
					var npc_n: NpcActor = ch as NpcActor
					_assert(npc_n.sprite_sheet != null, "%s NPC %s has sprite_sheet" % [path, npc_n.name])

		var spawn_ids: Dictionary = {}
		var spawns_node: Node = map_node.get_node_or_null("SpawnPoints")
		_assert(spawns_node != null, "%s has SpawnPoints" % path)
		if spawns_node != null:
			for child: Node in spawns_node.get_children():
				var sid: StringName = child.get("spawn_id")
				_assert(not spawn_ids.has(sid), "%s unique spawn %s" % [path, sid])
				spawn_ids[sid] = true
			var req_spawns: Array = spec["spawns"]
			for req: StringName in req_spawns:
				_assert(spawn_ids.has(req), "%s contains spawn %s" % [path, req])
		instantiated[path + "_spawns"] = spawn_ids

	for path: String in maps_info:
		var map_node: Node = instantiated.get(path, null)
		if map_node == null:
			continue
		var portal_count: int = 0
		for child: Node in map_node.get_children():
			if child is Portal:
				portal_count += 1
				var portal: Portal = child as Portal
				_assert(ResourceLoader.exists(portal.target_map), "portal target exists: %s" % portal.target_map)
				var tspawns: Dictionary = instantiated.get(portal.target_map + "_spawns", {})
				_assert(tspawns.has(portal.target_spawn_id), "portal target spawn valid: %s -> %s" % [portal.target_map, portal.target_spawn_id])
		_assert(portal_count >= 1, "%s has >= 1 portal" % path)

	for path: String in maps_info:
		var m: Node = instantiated.get(path, null)
		if m != null:
			m.free()
	_sections_done += 1


func _test_benua_openworld_and_hud() -> void:
	_assert(WorldLayout.REGIONS.size() == 14, "WorldLayout defines 14 outdoor regions")
	_assert(WorldLayout.SEAMLESS_PAIRS.size() == 13, "WorldLayout defines 13 seamless links")

	var keys: Array = WorldLayout.REGIONS.keys()
	var overlaps: int = 0
	for i: int in keys.size():
		var ra: Rect2 = Rect2(WorldLayout.get_rect(keys[i] as StringName))
		for j: int in range(i + 1, keys.size()):
			var rb: Rect2 = Rect2(WorldLayout.get_rect(keys[j] as StringName))
			if ra.intersects(rb, false):
				overlaps += 1
	_assert(overlaps == 0, "all 91 Benua region pairs have 0 interior overlap")

	for pair: Array in WorldLayout.SEAMLESS_PAIRS:
		var a: StringName = pair[0]
		var b: StringName = pair[1]
		var ra: Rect2 = Rect2(WorldLayout.get_rect(a))
		var rb: Rect2 = Rect2(WorldLayout.get_rect(b))
		_assert(ra.intersects(rb, true), "seamless link %s <-> %s touches on border" % [a, b])

	var cb: Rect2i = WorldLayout.continent_bounds()
	_assert(cb.size.x > 7000 and cb.size.y > 7000, "continent bounds > 7000x7000 (%s)" % cb.size)
	_assert(WorldLayout.region_at(Vector2(3500.0, 3360.0)) == &"village", "region_at resolves village")
	_assert(WorldLayout.region_at(Vector2(2400.0, -400.0)) == &"kpasar", "region_at resolves kpasar")

	var bw: BenuaWorld = BenuaWorld.new()
	get_root().add_child(bw)
	var p: Node2D = bw.start_at(&"village", &"default")
	_assert(p != null, "BenuaWorld spawns player at village")
	_assert(bw.get_active_region() == &"village", "BenuaWorld active region is village")
	_assert(bw.get_node_or_null("WildFiller") != null, "BenuaWorld has WildFiller textured backdrop")
	var chunks_node: Node2D = bw.get_node_or_null("Chunks") as Node2D
	_assert(chunks_node != null and chunks_node.y_sort_enabled, "BenuaWorld Chunks y_sort_enabled")
	var loaded_v: Array[StringName] = bw.get_loaded_region_ids()
	_assert(loaded_v.has(&"village") and loaded_v.has(&"forest") and loaded_v.has(&"meadow") and loaded_v.has(&"lake"), "village streams adjacent chunks")
	_assert(not loaded_v.has(&"kakademi"), "distant kakademi not loaded at village")

	var v_chunk: Node2D = bw.get_node_or_null("Chunks/Village") as Node2D
	_assert(v_chunk != null, "Village chunk present")
	var door_home_ok: bool = false
	var forest_portal_stripped: bool = true
	if v_chunk != null:
		for ch: Node in v_chunk.get_children():
			if ch is Portal:
				var pt: Portal = ch as Portal
				if pt.name == "DoorHome" and not pt.is_queued_for_deletion():
					door_home_ok = true
				if pt.name == "ToForest" and not pt.is_queued_for_deletion():
					forest_portal_stripped = false
	_assert(door_home_ok, "BenuaWorld keeps interior doors intact")
	_assert(forest_portal_stripped, "BenuaWorld strips seamless edge portals")

	bw.update_streaming_at(Vector2(2400.0, -1000.0))
	var loaded_city: Array[StringName] = bw.get_loaded_region_ids()
	_assert(loaded_city.has(&"kpasar") and loaded_city.has(&"kakademi"), "BenuaWorld streams city chunks north")
	get_root().remove_child(bw)
	bw.free()

	# Verifikasi kepadatan pohon & dekorasi alam serta terbukanya sambungan antarwilayah
	var min_trees: Dictionary = {
		&"village": 20, &"forest": 50, &"deepwood": 90, &"meadow": 35,
		&"snow": 35, &"swamp": 35, &"lake": 35, &"river": 45, &"road": 35,
	}
	for k: Variant in min_trees.keys():
		var rid: StringName = k as StringName
		var m_packed: PackedScene = _load_res(WorldLayout.path_from_id(rid)) as PackedScene
		if m_packed != null:
			var mn: Node2D = m_packed.instantiate() as Node2D
			var ys: Node = mn.get_node_or_null("YSorted")
			var tc: int = 0
			if ys != null:
				for c: Node in ys.get_children():
					if c is SproutTree:
						tc += 1
			_assert(tc >= int(min_trees[rid]), "%s has organic trees (%d >= %d)" % [rid, tc, int(min_trees[rid])])
			mn.free()

	var seam_points: Array[Array] = [
		[&"village", &"forest", Vector2(3512, 3720)],
		[&"village", &"meadow", Vector2(4024, 3266)],
		[&"village", &"lake", Vector2(3000, 3556)],
		[&"forest", &"river", Vector2(4280, 4250)],
		[&"river", &"swamp", Vector2(6872, 4200)],
		[&"road", &"kgate", Vector2(2412, 1056)],
		[&"kgate", &"kpasar", Vector2(2412, 160)],
		[&"kpasar", &"kakademi", Vector2(2412, -1040)],
	]
	for sp: Array in seam_points:
		var a_id: StringName = sp[0]
		var b_id: StringName = sp[1]
		var wpos: Vector2 = sp[2]
		for side_id: StringName in [a_id, b_id]:
			var r_rect: Rect2i = WorldLayout.get_rect(side_id)
			var lpos: Vector2 = wpos - Vector2(r_rect.position)
			var blocked: bool = false
			for br: Rect2 in WorldLayout.outer_boundary_rects(side_id, 12.0):
				if br.has_point(lpos):
					blocked = true
			_assert(not blocked, "seam %s <-> %s open at %s" % [a_id, b_id, wpos])

	# Verifikasi seluruh varian pohon SproutTree, aset Shrine, & aset baru yang dipulihkan
	var tree_scene: PackedScene = _load_res("res://systems/world/sprout_tree.tscn") as PackedScene
	if tree_scene != null:
		for vname: String in [
			"big", "tall", "big_dark", "tall_dark", "river_big", "river_tall", "dry_big", "dry_tall",
			"apple", "orange", "snow", "snow_tall", "swamp", "giant",
		]:
			var tr_n: SproutTree = tree_scene.instantiate() as SproutTree
			tr_n.variant = vname
			root.add_child(tr_n)
			var understory: Sprite2D = tr_n.get_node_or_null(^"Understory") as Sprite2D
			_assert(understory != null and understory.texture != null, "%s tree has understory texture" % vname)
			_assert(understory != null and understory.texture.get_width() == 128 and understory.texture.get_height() == 128, "%s tree influence covers 8x8 tiles" % vname)
			_assert(understory != null and understory.material is ShaderMaterial, "%s tree understory filters grass with shader" % vname)
			var should_show_understory: bool = vname not in ["snow", "snow_tall", "swamp"]
			_assert(understory != null and understory.visible == should_show_understory, "%s tree uses correct understory visibility" % vname)
			root.remove_child(tr_n)
			tr_n.free()

		var understory_tex: Texture2D = _load_res("res://assets/art/ground/gnd_tree_understory.png") as Texture2D
		if understory_tex != null:
			var understory_img: Image = understory_tex.get_image()
			var uses_hard_alpha: bool = true
			for y: int in understory_img.get_height():
				for x: int in understory_img.get_width():
					var alpha: float = understory_img.get_pixel(x, y).a
					if alpha > 0.01 and alpha < 0.99:
						uses_hard_alpha = false
						break
				if not uses_hard_alpha:
					break
			_assert(uses_hard_alpha, "tree understory uses hard pixel-art boundary without soft gradient")
			_assert(understory_img.get_pixel(64, 64).a > 0.99, "tree understory center is uniformly filled")
			_assert(understory_img.get_pixel(0, 0).a < 0.01, "tree understory corners are cut organically")

	var shrine_scene: PackedScene = _load_res("res://systems/world/shrine.tscn") as PackedScene
	if shrine_scene != null:
		var sh: Node = shrine_scene.instantiate()
		var spr: Sprite2D = sh.get_node_or_null("Sprite2D") as Sprite2D
		_assert(spr != null and spr.texture != null and spr.texture.resource_path.ends_with("sp_b_shrine.png"), "Shrine uses sp_b_shrine.png texture")
		sh.free()

	for rp: String in [
		"res://assets/art/ground/gnd_sand_sprout.png",
		"res://assets/art/ground/gnd_grass_dark.png",
		"res://assets/art/ground/gnd_tree_understory.png",
		"res://assets/art/ground/lumina_tileset.png",
		"res://assets/art/props/gpt_palisade_wall_long.png",
		"res://assets/art/buildings/gpt_orc_gate.png",
		"res://assets/art/npc/npc_mc_hunter.png",
		"res://assets/art/npc/npc_mc_joko.png",
		"res://assets/art/npc/npc_mc_bayu.png",
	]:
		_assert(ResourceLoader.exists(rp), "restored texture exists: %s" % rp)

	var hud_scene: PackedScene = _load_res("res://ui/hud.tscn") as PackedScene
	_assert(hud_scene != null, "hud.tscn loads cleanly")
	if hud_scene != null:
		var hud: Control = hud_scene.instantiate() as Control
		_assert(hud.get_node_or_null("StatsPanel/HBox/VBox/ExpRow/ExpBar/ExpFill") != null, "HUD has ExpFill bar")
		_assert(hud.get_node_or_null("TopRightCapsule/HBox/CompassLabel") != null, "HUD has CompassLabel")
		_assert(hud.get_node_or_null("TopRightCapsule/HBox/FlaskLabel") != null, "HUD has FlaskLabel")
		_assert(hud.get_node_or_null("QuestCard/VBox/Header/QuestToggleBtn") != null, "HUD has collapsible QuestCard")
		_assert(hud.get_node_or_null("RegionBanner") != null, "HUD has RegionBanner")
		_assert(hud.get_node_or_null("BossPanel/VBox/BossHpBar/Phase2Line") != null, "HUD has Boss Phase2Line")
		var sbar: Node = hud.get_node_or_null("SpellBar")
		_assert(sbar != null and sbar is SpellBar, "HUD mounts SpellBar script")
		hud.free()

	var wm_scene: PackedScene = _load_res("res://ui/world_map.tscn") as PackedScene
	_assert(wm_scene != null, "world_map.tscn loads cleanly")
	if wm_scene != null:
		var wm: Control = wm_scene.instantiate() as Control
		var mc: WorldMapCanvas = wm.get_node_or_null("Center/Panel/Margin/VBox/MapCanvas") as WorldMapCanvas
		_assert(mc != null, "WorldMap mounts WorldMapCanvas")
		if mc != null:
			mc.fit_continent()
			mc.zoom_in()
			mc.zoom_out()
			mc.focus_player()
			_assert(mc.world_to_canvas(Vector2(3500.0, 3360.0)) != Vector2.ZERO, "WorldMapCanvas transforms world coordinates")
		wm.free()

	# Verifikasi BenuaWorld.get_caravan_position() & _update_caravan()
	var bw_caravan: BenuaWorld = BenuaWorld.new()
	var chunks: Node2D = Node2D.new()
	bw_caravan._chunks_root = chunks
	bw_caravan.add_child(chunks)
	var c_p0: Vector2 = bw_caravan.get_caravan_position()
	_assert(c_p0 == BenuaWorld.CARAVAN_ROUTE[0], "BenuaWorld caravan starts at CARAVAN_ROUTE[0]")
	bw_caravan._update_caravan(1.0, c_p0 + Vector2(5000.0, 5000.0))
	var c_p1: Vector2 = bw_caravan.get_caravan_position()
	_assert(c_p1 != c_p0, "BenuaWorld caravan moves along CARAVAN_ROUTE")
	_assert(chunks.get_node_or_null(^"ContinentCaravan") == null, "ContinentCaravan does not spawn when player far")
	bw_caravan._update_caravan(0.1, c_p1 + Vector2(32.0, 0.0))
	var c_node: Node = chunks.get_node_or_null(^"ContinentCaravan")
	_assert(c_node != null and c_node is HorseCart, "ContinentCaravan spawns HorseCart when player near")
	var c_paused_pos: Vector2 = bw_caravan.get_caravan_position()
	bw_caravan._update_caravan(0.5, c_paused_pos + Vector2(32.0, 0.0))
	_assert(bw_caravan.get_caravan_position() == c_paused_pos, "ContinentCaravan yields and pauses when player within 52 px")
	_assert(bw_caravan._caravan_greet_cd > 0.0, "ContinentCaravan sets greet cooldown when yielding to player")
	bw_caravan._caravan_step = 1
	_assert(bw_caravan.get_caravan_greeting() == "Permisi, karavan menuju kota!", "caravan greeting when heading to city")
	bw_caravan._caravan_step = -1
	_assert(bw_caravan.get_caravan_greeting() == "Permisi, karavan kembali ke desa!", "caravan greeting when returning to village")
	bw_caravan._caravan_step = 1
	bw_caravan._update_caravan(0.5, c_paused_pos + Vector2(120.0, 0.0))
	_assert(bw_caravan.get_caravan_position() != c_paused_pos, "ContinentCaravan resumes moving when player steps away")
	bw_caravan._update_caravan(0.1, c_p1 + Vector2(5000.0, 5000.0))
	_assert(bw_caravan._caravan_node == null, "ContinentCaravan despawns when player far")
	bw_caravan.free()

	_sections_done += 1


func _test_river_and_bridge_connectivity() -> void:
	var global_water: Dictionary = {}
	for k: Variant in WorldLayout.REGIONS.keys():
		var rid: StringName = k as StringName
		var reg: Dictionary = WorldLayout.REGIONS[rid]
		var rect: Rect2i = reg["rect"]
		var gx0: int = rect.position.x / 16
		var gy0: int = rect.position.y / 16
		var packed: PackedScene = _load_res(str(reg["path"])) as PackedScene
		if packed == null:
			continue
		var root: Node2D = packed.instantiate() as Node2D
		var terrain: TileMapLayer = root.get_node_or_null("GroundTerrain") as TileMapLayer
		var local_water: Dictionary = {}
		if terrain != null:
			for c: Vector2i in terrain.get_used_cells():
				var ac: Vector2i = terrain.get_cell_atlas_coords(c)
				if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
					local_water[c] = true
					global_water[Vector2i(gx0 + c.x, gy0 + c.y)] = rid

		# Pastikan setiap node Bridge_* punya ubin air di bawah tengah jembatannya
		for ch: Node in root.get_children():
			if ch is Sprite2D and ch.name.begins_with("Bridge"):
				var bspr: Sprite2D = ch as Sprite2D
				if bspr.texture != null:
					var bsz: Vector2 = bspr.texture.get_size() * bspr.scale
					var mid: Vector2i = Vector2i(int((bspr.position.x + bsz.x * 0.5) / 16.0), int((bspr.position.y + bsz.y * 0.5) / 16.0))
					var has_w: bool = false
					for dy: int in [-1, 0, 1]:
						for dx: int in [-1, 0, 1]:
							if local_water.has(mid + Vector2i(dx, dy)):
								has_w = true
								break
						if has_w:
							break
					_assert(has_w, "%s/%s sits over water" % [str(rid), bspr.name])
		root.free()

	# Cek 5 perbatasan sungai utama lintas wilayah
	var linked: Dictionary = {}
	for gc: Variant in global_water.keys():
		var pos: Vector2i = gc as Vector2i
		var ra: StringName = global_water[pos]
		for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			var nb: Vector2i = pos + d
			if global_water.has(nb):
				var rb: StringName = global_water[nb]
				if ra != rb:
					var key: String = "%s<->%s" % [str(ra), str(rb)] if str(ra) < str(rb) else "%s<->%s" % [str(rb), str(ra)]
					linked[key] = true

	for req: String in ["forest<->lake", "forest<->river", "meadow<->snow", "meadow<->river", "river<->swamp"]:
		_assert(linked.has(req), "river border connected: %s" % req)

	_sections_done += 1


func _test_npc_schedule_database() -> void:
	_assert(NpcScheduleDatabase.get_slot_for_hour("UnknownNpc", 9.0).is_empty(), "unknown npc returns empty slot")

	# Regresi: setiap pose kerja di jadwal harus punya animasi rig untuk SEMUA arah hadap
	# (dulu work_* menghadap bawah/atas mencari *_front yang tidak ada → NPC membeku di idle).
	var pose_anim: Dictionary = {"farm": "work_farm", "forge": "work_forge", "sell": "work_sell", "water": "pickup", "sit": "sit", "idle": "idle"}
	var rig_ps: PackedScene = _load_res("res://systems/player/player_rig.tscn") as PackedScene
	var rig: Node2D = rig_ps.instantiate() as Node2D
	var rig_ap: AnimationPlayer = rig.get_node("AnimationPlayer") as AnimationPlayer
	var used_poses: Dictionary = {}
	for npc_id: Variant in NpcScheduleDatabase.SCHEDULES.keys():
		for raw_slot: Variant in NpcScheduleDatabase.SCHEDULES[npc_id] as Array:
			used_poses[str((raw_slot as Dictionary).get("pose", "idle"))] = true
	for pose: Variant in used_poses.keys():
		if not pose_anim.has(pose):
			continue
		for dir_name: String in ["south", "south_west", "west", "north_west", "north"]:
			var anim_name: String = rig.call("get_base_anim_for_dir", pose_anim[pose], dir_name)
			_assert(rig_ap.has_animation(anim_name), "rig anim for pose '%s' facing %s exists (%s)" % [pose, dir_name, anim_name])
	rig.free()

	# Pagi (06:00 - 11:00)
	var darto_morning: Dictionary = NpcScheduleDatabase.get_slot_for_hour("PakDarto", 8.0)
	_assert(str(darto_morning.get("pose", "")) == "farm", "PakDarto morning pose is farm")
	var lina_morning: Dictionary = NpcScheduleDatabase.get_slot_for_hour("Lina", 7.5)
	_assert(str(lina_morning.get("pose", "")) == "water", "Lina morning pose is water")
	var besi_morning: Dictionary = NpcScheduleDatabase.get_slot_for_hour("PakBesi", 9.0)
	_assert(str(besi_morning.get("pose", "")) == "forge", "PakBesi morning pose is forge")

	# Siang (11:00 - 14:00)
	var darto_noon: Dictionary = NpcScheduleDatabase.get_slot_for_hour("PakDarto", 12.5)
	_assert(str(darto_noon.get("pose", "")) == "idle", "PakDarto noon pose is idle")
	_assert(str(darto_noon.get("activity", "")).contains("sumur"), "PakDarto noon rests near well")
	var bram_noon: Dictionary = NpcScheduleDatabase.get_slot_for_hour("TetuaBram", 13.0)
	_assert(str(bram_noon.get("activity", "")).contains("alun-alun"), "TetuaBram noon monitors plaza")

	# Sore (14:00 - 18:00)
	var darto_afternoon: Dictionary = NpcScheduleDatabase.get_slot_for_hour("PakDarto", 16.0)
	_assert(str(darto_afternoon.get("pose", "")) == "farm", "PakDarto afternoon pose is farm")
	var lina_afternoon: Dictionary = NpcScheduleDatabase.get_slot_for_hour("Lina", 16.5)
	_assert(str(lina_afternoon.get("pose", "")) == "sit", "Lina afternoon pose is sit")

	# Malam & lintas tengah malam (18:00/20:00 - 06:00)
	for night_hour: float in [22.0, 0.0, 3.5, 5.9, -2.0, 26.0]:
		var darto_night: Dictionary = NpcScheduleDatabase.get_slot_for_hour("PakDarto", night_hour)
		_assert(str(darto_night.get("pose", "")) == "idle", "PakDarto night pose at %.1f" % night_hour)
		_assert(str(darto_night.get("activity", "")).contains("rumah"), "PakDarto night home at %.1f" % night_hour)
	var sari_night: Dictionary = NpcScheduleDatabase.get_slot_for_hour("BuSari", 21.5)
	_assert(str(sari_night.get("activity", "")).contains("Membereskan"), "BuSari closes stall at night")
	var anggara_midnight: Dictionary = NpcScheduleDatabase.get_slot_for_hour("PrajuritAnggara", 1.5)
	_assert(str(anggara_midnight.get("activity", "")).contains("Jaga malam"), "PrajuritAnggara night watch past midnight")

	# Jadwal NPC Kota: kpasar & kakademi
	for city_npc: String in ["PedagangKota", "PandaiBesiKota", "JuruLelangBastian", "WargaPasar", "PenjagaPasar", "GuruTuaAkademi", "MuridAkademi", "PenjagaAkademi"]:
		_assert(not NpcScheduleDatabase.get_slot_for_hour(city_npc, 9.0).is_empty(), "%s has morning slot" % city_npc)
		_assert(not NpcScheduleDatabase.get_slot_for_hour(city_npc, 14.0).is_empty(), "%s has afternoon slot" % city_npc)
		_assert(not NpcScheduleDatabase.get_slot_for_hour(city_npc, 23.0).is_empty(), "%s has night slot" % city_npc)
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("PedagangKota", 10.0).get("pose", "")) == "sell", "PedagangKota morning pose is sell")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("PandaiBesiKota", 10.0).get("pose", "")) == "forge", "PandaiBesiKota morning pose is forge")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("PenjagaPasar", 10.0).get("pose", "")) == "patrol", "PenjagaPasar morning pose is patrol")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("MuridAkademi", 14.0).get("pose", "")) == "sit", "MuridAkademi afternoon pose is sit")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("PenjagaAkademi", 2.0).get("pose", "")) == "idle", "PenjagaAkademi midnight pose is idle")

	# Jadwal NPC Kota: kpermukiman & kbawah
	for perm_npc: String in ["PetugasDewan", "WargaPermukiman", "PenjagaPerm", "GuruLestari", "PengawasGelanggang", "PedagangMalam", "WargaBawah"]:
		_assert(not NpcScheduleDatabase.get_slot_for_hour(perm_npc, 9.0).is_empty(), "%s has morning slot" % perm_npc)
		_assert(not NpcScheduleDatabase.get_slot_for_hour(perm_npc, 15.0).is_empty(), "%s has afternoon slot" % perm_npc)
		_assert(not NpcScheduleDatabase.get_slot_for_hour(perm_npc, 23.0).is_empty(), "%s has night slot" % perm_npc)
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("WargaPermukiman", 14.0).get("pose", "")) == "sit", "WargaPermukiman afternoon pose is sit")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("PenjagaPerm", 10.0).get("pose", "")) == "patrol", "PenjagaPerm morning pose is patrol")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("PedagangMalam", 21.0).get("pose", "")) == "sell", "PedagangMalam night pose is sell")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("PengawasGelanggang", 12.0).get("pose", "")) == "patrol", "PengawasGelanggang midday pose is patrol")

	# Jadwal NPC kgate & interior (inn, kinn, arsip)
	for gate_int_npc: String in ["KaptenBratasena", "PemanahRaka", "PakSardi", "PerekrutBayaran", "PenjagaGerbangL", "PenjagaGerbangR", "BuRina", "BuLaras", "Arsiparis"]:
		_assert(not NpcScheduleDatabase.get_slot_for_hour(gate_int_npc, 9.0).is_empty(), "%s has morning slot" % gate_int_npc)
		_assert(not NpcScheduleDatabase.get_slot_for_hour(gate_int_npc, 15.0).is_empty(), "%s has afternoon slot" % gate_int_npc)
		_assert(not NpcScheduleDatabase.get_slot_for_hour(gate_int_npc, 23.0).is_empty(), "%s has night slot" % gate_int_npc)
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("PenjagaGerbangL", 10.0).get("pose", "")) == "patrol", "PenjagaGerbangL morning pose is patrol")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("BuRina", 14.0).get("pose", "")) == "sell", "BuRina afternoon pose is sell")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("BuLaras", 22.0).get("pose", "")) == "idle", "BuLaras night pose is idle")

	# Pastikan semua NPC di NpcScheduleDatabase.SCHEDULES punya slot valid di 00:00, 08:00, 14:00, 22:00
	# serta seluruh pose & facing memakai nilai yang didukung
	var valid_poses: Array[String] = ["idle", "farm", "forge", "sell", "water", "sit", "patrol"]
	var valid_facings: Array[String] = ["up", "down", "left", "right"]
	for npc_key: Variant in NpcScheduleDatabase.SCHEDULES.keys():
		var npc_id: String = str(npc_key)
		for check_h: float in [0.0, 8.0, 14.0, 22.0]:
			var slot: Dictionary = NpcScheduleDatabase.get_slot_for_hour(npc_id, check_h)
			_assert(not slot.is_empty(), "%s has valid slot at %.1f" % [npc_id, check_h])
		var all_slots: Array = NpcScheduleDatabase.SCHEDULES[npc_id] as Array
		for raw_s: Variant in all_slots:
			var s: Dictionary = raw_s as Dictionary
			_assert(valid_poses.has(str(s.get("pose", ""))), "%s slot pose valid: %s" % [npc_id, str(s.get("pose", ""))])
			_assert(valid_facings.has(str(s.get("facing", ""))), "%s slot facing valid: %s" % [npc_id, str(s.get("facing", ""))])

	# Audit lintas semua scene peta: 14 wilayah WorldLayout.REGIONS + 8 interior
	var scene_paths: Array[String] = []
	var region_bounds: Dictionary = {}
	for rid: Variant in WorldLayout.REGIONS.keys():
		var reg: Dictionary = WorldLayout.REGIONS[rid]
		var rpath: String = str(reg.get("path", ""))
		scene_paths.append(rpath)
		var rrect: Rect2i = reg["rect"]
		region_bounds[rpath] = Rect2(Vector2(16.0, 16.0), Vector2(rrect.size) - Vector2(32.0, 32.0))
	for int_name: String in ["arena", "arsip", "elderhome", "home", "inn", "kinn", "linahome", "temple"]:
		scene_paths.append("res://maps/interiors/%s.tscn" % int_name)
	for spath: String in scene_paths:
		var packed: PackedScene = _load_res(spath) as PackedScene
		_assert(packed != null, "scene loadable for NPC audit: %s" % spath)
		if packed == null:
			continue
		var root: Node = packed.instantiate()
		var ysorted: Node = root.get_node_or_null(^"YSorted")
		if ysorted != null:
			for ch: Node in ysorted.get_children():
				if ch is NpcActor:
					var npc_id: String = String(ch.name)
					_assert(NpcScheduleDatabase.SCHEDULES.has(npc_id), "NpcActor %s in %s has schedule" % [npc_id, spath])
					if region_bounds.has(spath) and NpcScheduleDatabase.SCHEDULES.has(npc_id):
						var safe_bounds: Rect2 = region_bounds[spath] as Rect2
						var slots: Array = NpcScheduleDatabase.SCHEDULES[npc_id] as Array
						for raw_slot: Variant in slots:
							var slot: Dictionary = raw_slot as Dictionary
							var pos: Vector2 = slot.get("pos", Vector2.ZERO) as Vector2
							_assert(safe_bounds.has_point(pos), "%s pos %s inside %s bounds" % [npc_id, str(pos), spath])
							var wps: Array = slot.get("waypoints", []) as Array
							for raw_wp: Variant in wps:
								var wp: Vector2 = raw_wp as Vector2
								_assert(safe_bounds.has_point(wp), "%s waypoint %s inside %s bounds" % [npc_id, str(wp), spath])
		root.free()

	_sections_done += 1


func _test_npc_profession_and_ambient_pool() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore active for NPC ambient test")
	if gs == null:
		return
	gs.reset()

	var npc: NpcActor = NpcActor.new()
	npc.name = "PakDarto"
	_assert(npc._get_profession_id() == &"farmer", "PakDarto profession is farmer")
	npc.name = "PakBesi"
	_assert(npc._get_profession_id() == &"blacksmith", "PakBesi profession is blacksmith")
	npc.name = "PandaiBesiKota"
	_assert(npc._get_profession_id() == &"blacksmith", "PandaiBesiKota profession is blacksmith")
	npc.name = "BuSari"
	_assert(npc._get_profession_id() == &"merchant", "BuSari profession is merchant")
	npc.name = "PenjagaGerbang"
	_assert(npc._get_profession_id() == &"guard", "Penjaga profession is guard")
	npc.name = "PrajuritAnggara"
	_assert(npc._get_profession_id() == &"guard", "Prajurit profession is guard")
	npc.name = "TetuaBram"
	_assert(npc._get_profession_id() == &"elder", "TetuaBram profession is elder")
	for scholar_name: String in ["GuruTuaAkademi", "GuruLestari", "MuridAkademi", "Arsiparis", "MasterArena"]:
		npc.name = scholar_name
		_assert(npc._get_profession_id() == &"scholar", "%s profession is scholar" % scholar_name)
	for inn_name: String in ["BuRina", "BuLaras"]:
		npc.name = inn_name
		_assert(npc._get_profession_id() == &"innkeeper", "%s profession is innkeeper" % inn_name)
	npc.name = "BudiKurir"
	_assert(npc._get_profession_id() == &"courier", "BudiKurir profession is courier")
	npc.name = "Lina"
	_assert(npc._get_profession_id() == &"villager", "Lina profession is villager")

	# NPC yang berpapasan memilih jalur samping, tetapi tidak berbalik dari tujuan.
	var peer: NpcActor = NpcActor.new()
	npc.global_position = Vector2.ZERO
	peer.global_position = Vector2(12.0, 0.0)
	var crowd_avoidance: Vector2 = npc._character_avoidance(Vector2.RIGHT, peer.global_position, peer.get_instance_id(), NpcActor.NPC_PERSONAL_SPACE)
	_assert(absf(crowd_avoidance.y) > 0.01, "NPC crowd avoidance adds lateral movement")
	_assert(crowd_avoidance.x < 0.0, "NPC crowd avoidance keeps personal distance")
	var behind_avoidance: Vector2 = npc._character_avoidance(Vector2.RIGHT, Vector2(-12.0, 0.0), peer.get_instance_id(), NpcActor.NPC_PERSONAL_SPACE)
	_assert(behind_avoidance == Vector2.ZERO, "NPC ignores characters safely behind it")
	peer.free()

	# Verifikasi waktu hari (pagi, siang, sore, malam)
	npc.name = "PakDarto"
	gs.world_hour = 8.0
	gs.story_stage = 0
	var morning_pool: Array[String] = npc._get_ambient_pool()
	_assert(morning_pool.has("Tanah hari ini subur."), "farmer pool has profession line")
	_assert(morning_pool.has("Selamat pagi! Udara masih segar."), "pool has morning line at 08:00")
	_assert(not morning_pool.has("Malam semakin larut, berhati-hatilah."), "pool excludes night line at 08:00")
	_assert(morning_pool.has("Kabarnya hutan di timur mulai dipenuhi goblin."), "pool reflects story_stage 0")

	gs.world_hour = 13.0
	gs.story_stage = 2
	var noon_pool: Array[String] = npc._get_ambient_pool()
	_assert(noon_pool.has("Matahari tepat di atas kepala."), "pool has noon line at 13:00")
	_assert(noon_pool.has("Semoga Teguh dan pemburu baik-baik saja di hutan."), "pool reflects story_stage 2")

	gs.world_hour = 17.0
	gs.story_stage = 3
	gs.set_flag("boss_goblin_king", true)
	var afternoon_pool: Array[String] = npc._get_ambient_pool()
	_assert(afternoon_pool.has("Senja mulai turun di Lumina."), "pool has afternoon line at 17:00")
	_assert(afternoon_pool.has("Perjalanan ke Kota Lumina penuh tantangan."), "pool reflects story_stage >= 3")
	_assert(afternoon_pool.has("Hutan sudah aman dari Raja Goblin!"), "pool reflects defeated boss_goblin_king")

	gs.world_hour = 22.5
	npc._is_raining = true
	var night_pool: Array[String] = npc._get_ambient_pool()
	_assert(night_pool.has("Malam semakin larut, berhati-hatilah."), "pool has night line at 22:30")
	_assert(night_pool.has("Hujan deras, ayo berteduh!"), "pool has rain line when raining")

	# Verifikasi sapaan malam khusus penjaga vs non-penjaga
	npc.name = "PenjagaGerbang"
	npc._is_raining = false
	gs.world_hour = 23.0
	var guard_night_pool: Array[String] = npc._get_ambient_pool()
	_assert(guard_night_pool.has("Malam tenang di pos jaga."), "guard night pool has watch line")
	_assert(guard_night_pool.has("Tetap siaga hingga fajar."), "guard night pool has dawn watch line")
	gs.world_hour = 10.0
	var guard_day_pool: Array[String] = npc._get_ambient_pool()
	_assert(not guard_day_pool.has("Malam tenang di pos jaga."), "guard day pool excludes night watch line")
	npc.name = "PakDarto"
	gs.world_hour = 23.0
	_assert(not npc._get_ambient_pool().has("Malam tenang di pos jaga."), "non-guard night pool excludes guard watch line")

	# Verifikasi sapaan kedekatan pemain & cooldown + get_current_activity()
	npc.visible = true
	npc._is_talking = false
	npc._has_danger = false
	npc._player_greet_cooldown = 0.0
	_assert(npc._try_greet_nearby_player(), "nearby player greet triggers when ready")
	_assert(npc._player_greet_cooldown > 0.0, "nearby player greet sets cooldown")
	_assert(not npc._try_greet_nearby_player(), "nearby player greet respects cooldown")

	npc._player_greet_cooldown = 0.0
	npc._is_talking = true
	_assert(not npc._try_greet_nearby_player(), "nearby player greet suppressed while talking")
	npc._is_talking = false
	npc._has_danger = true
	_assert(not npc._try_greet_nearby_player(), "nearby player greet suppressed during danger")
	npc._has_danger = false
	npc.visible = false
	_assert(not npc._try_greet_nearby_player(), "nearby player greet suppressed when hidden")

	npc.name = "PakDarto"
	npc._hour_offset = 0.0
	gs.world_hour = 8.0
	npc._refresh_schedule()
	_assert(npc.get_current_activity() == "Bertani merawat petak kebun", "get_current_activity reflects morning slot")
	gs.world_hour = 12.0
	npc._refresh_schedule()
	_assert(npc.get_current_activity() == "Istirahat dekat sumur", "get_current_activity updates to noon slot")

	# Verifikasi _is_sitting_now()
	npc.name = "Lina"
	npc._has_schedule = true
	npc._is_raining = false
	npc._has_danger = false
	gs.world_hour = 16.0
	npc._refresh_schedule()
	npc.global_position = Vector2(688, 294)
	_assert(npc._is_sitting_now(), "Lina is sitting when at bench slot")
	npc.global_position = Vector2(500, 294)
	_assert(not npc._is_sitting_now(), "Lina not sitting when far from bench")
	npc.global_position = Vector2(688, 294)
	npc._is_raining = true
	_assert(not npc._is_sitting_now(), "Lina not sitting while raining")
	npc._is_raining = false
	npc._has_danger = true
	_assert(not npc._is_sitting_now(), "Lina not sitting during danger")
	npc._has_danger = false

	# Verifikasi DialogueBox.pending_activity
	var dbox_scene: PackedScene = _load_res("res://systems/dialogue/dialogue_box.tscn") as PackedScene
	_assert(dbox_scene != null, "dialogue_box.tscn loadable")
	if dbox_scene != null:
		var dbox: DialogueBox = dbox_scene.instantiate() as DialogueBox
		root.add_child(dbox)
		var dd: DialogueData = DialogueData.new()
		dd.id = &"test_act"
		dd.speaker_key = "npc_lina_name"
		dd.line_keys = ["dlg_elder_1"]
		DialogueBox.pending_activity = npc.get_current_activity()
		dbox._on_dialogue_requested(dd)
		_assert(dbox.hint_label.text == "Duduk santai di bangku desa" and dbox.hint_label.visible, "DialogueBox displays pending_activity")
		_assert(DialogueBox.pending_activity.is_empty(), "DialogueBox clears pending_activity after consume")
		dbox._is_typing = false
		dbox._advance()
		_assert(not dbox.hint_label.visible and dbox.hint_label.text.is_empty(), "DialogueBox resets hint_label on close")
		root.remove_child(dbox)
		dbox.free()

	# Verifikasi _on_dialogue_finished mengembalikan facing_dir ke jadwal aktif
	npc.name = "PakDarto"
	npc._has_schedule = true
	npc._hour_offset = 0.0
	gs.world_hour = 8.0
	npc._refresh_schedule()
	npc.facing_dir = "down"
	npc._is_talking = true
	npc._on_dialogue_finished(&"test_dlg")
	_assert(not npc._is_talking and npc.facing_dir == "left", "_on_dialogue_finished restores schedule facing_dir")

	# Verifikasi _on_near_body_exited mengembalikan facing_dir saat pemain menjauh
	var fake_player: Node2D = Node2D.new()
	fake_player.add_to_group(&"player")
	npc.facing_dir = "down"
	npc.velocity = Vector2.ZERO
	npc._is_talking = false
	npc._on_near_body_exited(fake_player)
	_assert(npc.facing_dir == "left", "_on_near_body_exited restores schedule facing_dir when idle")

	npc.facing_dir = "down"
	npc._is_talking = true
	npc._on_near_body_exited(fake_player)
	_assert(npc.facing_dir == "down", "_on_near_body_exited keeps facing_dir while talking")
	fake_player.free()

	# Verifikasi _get_role_badge_text() untuk toko, guru jurus, dan warga biasa
	npc.visible = true
	npc.shop_id = &""
	npc.teach_skill_id = &""
	_assert(npc._get_role_badge_text() == "", "villager has empty role badge")
	npc.shop_id = &"city_market"
	_assert(npc._get_role_badge_text() == "[Toko]", "shop NPC has [Toko] role badge")
	npc.shop_id = &""
	npc.teach_skill_id = &"holy"
	_assert(npc._get_role_badge_text() == "[Jurus]", "skill teacher has [Jurus] role badge before learning")
	gs.grant_rewards(0, 200)
	_assert(gs.learn_skill(&"holy", 150), "learn holy skill for badge test")
	_assert(npc._get_role_badge_text() == "", "skill teacher clears role badge after skill learned")

	# Verifikasi badge [Misi] berdasarkan story_stage
	npc.teach_skill_id = &""
	npc.npc_name_key = "npc_elder_name"
	gs.story_stage = 2
	_assert(npc._get_role_badge_text() == "", "TetuaBram has no mission badge at story_stage 2")
	gs.story_stage = 3
	_assert(npc._get_role_badge_text() == "[Misi]", "TetuaBram has [Misi] badge at story_stage 3")
	gs.story_stage = 4
	_assert(npc._get_role_badge_text() == "[Misi]", "TetuaBram has [Misi] badge at story_stage 4")
	gs.story_stage = 5
	_assert(npc._get_role_badge_text() == "", "TetuaBram clears [Misi] badge at story_stage 5")

	# Verifikasi NPC cerita & misi sampingan (PakTeguh & PemburuRaka)
	gs.reset()
	npc.visible = true
	npc.npc_name_key = "npc_teguh_name"
	gs.story_stage = 0
	_assert(not npc._should_hide_for_story(), "PakTeguh visible at story_stage 0")
	_assert(npc._get_role_badge_text() == "[Misi]", "PakTeguh has [Misi] badge at story_stage 0")
	_assert(npc._get_ambient_pool().has("Arus Sungai Senja mulai tenang, tapi tetap waspada."), "PakTeguh pool reflects story_stage 0")
	gs.story_stage = 1
	_assert(npc._should_hide_for_story(), "PakTeguh hidden at story_stage 1")
	npc.visible = false
	npc._social_pause = 0.0
	npc.receive_social_greeting(Vector2.ZERO)
	_assert(npc._social_pause == 0.0, "hidden NPC ignores social greeting")
	_assert(npc._get_role_badge_text() == "", "hidden NPC has no role badge")
	_assert(not npc._try_greet_nearby_player(), "hidden NPC does not greet player")

	npc.visible = true
	npc.npc_name_key = "npc_hunter_name"
	gs.story_stage = 2
	_assert(npc._should_hide_for_story(), "PemburuRaka hidden at story_stage 2")
	gs.story_stage = 3
	_assert(not npc._should_hide_for_story(), "PemburuRaka visible at story_stage 3")
	_assert(npc._get_role_badge_text() == "[Misi]", "PemburuRaka has [Misi] badge before q_forest_bandits done")
	_assert(npc._get_ambient_pool().has("Bandit dan goblin masih berkeliaran di hutan."), "PemburuRaka pool reflects active bandit quest")
	gs.set_flag("boss_gking", true)
	_assert(npc._get_role_badge_text() == "", "PemburuRaka clears [Misi] badge after q_forest_bandits done")
	_assert(npc._get_ambient_pool().has("Hutan jauh lebih tenang sejak pimpinan mereka tumbang."), "PemburuRaka pool reflects completed bandit quest")

	# Verifikasi tata letak vertikal _ambient_label agar tidak bertumpuk dengan name_label / _role_badge
	var test_nl: Label = Label.new()
	test_nl.visible = false
	npc.name_label = test_nl
	npc.shop_id = &""
	npc.teach_skill_id = &""
	npc.npc_name_key = ""
	_assert(npc._compute_ambient_label_y() == -54.0, "ambient label at -54 when no name_label and no badge")
	test_nl.visible = true
	_assert(npc._compute_ambient_label_y() == -68.0, "ambient label shifts to -68 above visible name_label")
	npc.shop_id = &"city_market"
	_assert(npc._compute_ambient_label_y() == -80.0, "ambient label shifts to -80 above role badge")
	test_nl.free()
	npc.name_label = null

	# Verifikasi reaksi peduli saat HP pemain rendah (<= 35%) vs penuh
	gs.reset()
	npc.shop_id = &""
	npc.teach_skill_id = &""
	npc.npc_name_key = ""
	npc.name = "PakDarto"
	gs.hp = gs.max_hp
	_assert(npc._get_low_hp_greeting() == "", "full HP returns empty low-HP greeting")
	_assert(not npc._get_ambient_pool().has("Lukamu tampak parah, istirahatlah!"), "full HP excludes low-HP care line")
	gs.hp = int(float(gs.max_hp) * 0.35)
	_assert(npc._get_low_hp_greeting() == "Lukamu tampak parah, istirahatlah!", "low HP returns care line for villager/farmer")
	_assert(npc._get_ambient_pool().has("Lukamu tampak parah, istirahatlah!"), "low HP adds care line for villager/farmer")
	npc.name = "BuRina"
	_assert(npc._get_low_hp_greeting() == "Mampir ke penginapan kalau butuh istirahat!", "low HP returns innkeeper care line")
	_assert(npc._get_ambient_pool().has("Mampir ke penginapan kalau butuh istirahat!"), "low HP adds innkeeper care line")
	_assert(not npc._get_ambient_pool().has("Lukamu tampak parah, istirahatlah!"), "innkeeper uses innkeeper-specific low-HP line")
	npc.name = "BuSari"
	_assert(npc._get_low_hp_greeting() == "Butuh ramuan penyembuh? Mampir ke warung!", "low HP returns merchant care line")
	_assert(npc._get_ambient_pool().has("Butuh ramuan penyembuh? Mampir ke warung!"), "low HP adds merchant care line")
	npc.visible = true
	npc._is_talking = false
	npc._has_danger = false
	npc._player_greet_cooldown = 0.0
	_assert(npc._try_greet_nearby_player(), "nearby greet triggers on critical player HP")
	_assert(npc._player_greet_cooldown > 0.0, "nearby greet sets cooldown on critical player HP")
	if npc._ambient_label != null:
		_assert(npc._ambient_label.text == "Butuh ramuan penyembuh? Mampir ke warung!", "ambient label text matches low-HP merchant greeting")

	# Verifikasi _count_defeated_bosses() dan pujian reputasi pahlawan (>= 2 bos)
	gs.reset()
	npc.shop_id = &""
	npc.teach_skill_id = &""
	npc.npc_name_key = ""
	npc.name = "PakBesi"
	_assert(npc._count_defeated_bosses() == 0, "defeated bosses starts at 0")
	gs.set_flag("boss_gking", true)
	gs.set_flag("boss_goblin_king", true)
	_assert(npc._count_defeated_bosses() == 1, "boss_gking and boss_goblin_king count once")
	_assert(not npc._get_ambient_pool().has("Senjatamu telah teruji melawan para penguasa bayangan!"), "1 boss does not trigger reputation praise")
	gs.set_flag("boss_golemk", true)
	_assert(npc._count_defeated_bosses() == 2, "second boss increments count to 2")
	_assert(npc._get_ambient_pool().has("Senjatamu telah teruji melawan para penguasa bayangan!"), "blacksmith praises player at >= 2 bosses")
	npc.name = "PenjagaGerbang"
	_assert(npc._get_ambient_pool().has("Hormat kami untuk sang pahlawan Lumina!"), "guard salutes player at >= 2 bosses")
	npc.name = "TetuaBram"
	_assert(npc._get_ambient_pool().has("Kebijaksanaan dan keteguhanmu menerangi benua ini."), "elder praises wisdom at >= 2 bosses")
	npc.name = "PakDarto"
	_assert(npc._get_ambient_pool().has("Namamu kini dikenal sebagai pelindung Lumina!"), "villager praises protector at >= 2 bosses")

	# Verifikasi pengakuan tertinggi (>= 4 bos)
	gs.set_flag("boss_witch", true)
	_assert(npc._count_defeated_bosses() == 3, "third boss increments count to 3")
	_assert(not npc._get_ambient_pool().has("Seluruh benua bersyukur atas jasamu, Legenda Lumina!"), "3 bosses do not trigger legend praise")
	gs.set_flag("boss_kryos", true)
	_assert(npc._count_defeated_bosses() == 4, "fourth boss increments count to 4")
	_assert(npc._get_ambient_pool().has("Seluruh benua bersyukur atas jasamu, Legenda Lumina!"), "villager praises legend at 4 bosses")
	npc.name = "TetuaBram"
	_assert(npc._get_ambient_pool().has("Namamu akan dikenang sepanjang sejarah Lumina!"), "elder praises legend at 4 bosses")
	npc.name = "GuruTuaAkademi"
	_assert(npc._get_ambient_pool().has("Namamu akan dikenang sepanjang sejarah Lumina!"), "scholar praises legend at 4 bosses")

	# Verifikasi warna kontras _get_role_badge_color()
	var col_misi: Color = npc._get_role_badge_color("[Misi]")
	var col_jurus: Color = npc._get_role_badge_color("[Jurus]")
	var col_toko: Color = npc._get_role_badge_color("[Toko]")
	_assert(col_misi != col_jurus and col_misi != col_toko and col_jurus != col_toko, "role badge colors are distinct")
	_assert(col_misi.r > 0.9 and col_misi.g > 0.85, "[Misi] badge color is bright gold")
	_assert(col_jurus.b > 0.9 and col_jurus.r < 0.7, "[Jurus] badge color is sky blue")
	_assert(col_toko.r > 0.9 and col_toko.g > 0.7 and col_toko.b < 0.5, "[Toko] badge color is warm amber")

	# Verifikasi met_<npc_name_key> & name_label.text berubah dari "???" menjadi tr(npc_name_key) saat _on_interacted()
	gs.reset()
	var met_nl: Label = Label.new()
	met_nl.text = "???"
	npc.name_label = met_nl
	npc.npc_name_key = "npc_farmer_name"
	npc.shop_id = &""
	npc.teach_skill_id = &""
	npc.dialogue = null
	var p_inter: Node2D = Node2D.new()
	npc._on_interacted(p_inter)
	_assert(bool(gs.flags.get("met_npc_farmer_name", false)), "_on_interacted sets met_npc_farmer_name flag")
	_assert(met_nl.text == tr("npc_farmer_name") and met_nl.text != "???", "_on_interacted reveals NPC name on name_label")
	p_inter.free()
	met_nl.free()
	npc.name_label = null

	# Verifikasi alur _on_interacted() guru jurus (gold kurang vs gold cukup)
	gs.reset()
	npc.npc_name_key = "npc_acad_guru"
	npc.shop_id = &""
	npc.teach_skill_id = &"holy"
	npc.teach_cost = 100
	npc.dialogue = null
	npc.visible = true
	gs.gold = 50
	var p_teach: Node2D = Node2D.new()
	npc._on_interacted(p_teach)
	_assert(not gs.learned_skills.has(&"holy"), "_on_interacted does not teach skill when gold < teach_cost")
	_assert(npc._get_role_badge_text() == "[Jurus]", "teacher keeps [Jurus] badge when gold insufficient")
	gs.gold = 150
	npc._on_interacted(p_teach)
	_assert(gs.learned_skills.has(&"holy") and gs.gold == 50, "_on_interacted teaches skill and deducts gold")
	_assert(npc._get_role_badge_text() == "", "teacher clears [Jurus] badge immediately after teaching")
	p_teach.free()

	npc.free()
	gs.reset()
	_sections_done += 1


func _test_npc_scene_integration() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore active for NPC scene integration")
	if gs == null:
		return
	gs.reset()
	gs.world_hour = 9.0

	var valid_profs: Array[StringName] = [
		&"farmer", &"blacksmith", &"merchant", &"guard",
		&"elder", &"scholar", &"innkeeper", &"courier", &"villager"
	]
	var integration_scenes: Array[String] = [
		"res://maps/village.tscn",
		"res://maps/kpasar.tscn",
		"res://maps/kgate.tscn",
		"res://maps/kakademi.tscn",
		"res://maps/kpermukiman.tscn",
		"res://maps/kbawah.tscn",
		"res://maps/forest.tscn",
		"res://maps/meadow.tscn",
		"res://maps/lake.tscn",
		"res://maps/river.tscn",
		"res://maps/road.tscn",
		"res://maps/swamp.tscn",
		"res://maps/deepwood.tscn",
		"res://maps/snow.tscn",
		"res://maps/interiors/inn.tscn",
		"res://maps/interiors/kinn.tscn",
		"res://maps/interiors/arsip.tscn",
		"res://maps/interiors/temple.tscn",
		"res://maps/interiors/linahome.tscn",
	]
	var tested_sim_villager: bool = false
	var tested_sim_guard: bool = false
	var tested_social_pair: bool = false
	var tested_interact_activity: bool = false
	for spath: String in integration_scenes:
		var packed: PackedScene = _load_res(spath) as PackedScene
		_assert(packed != null, "integration scene loadable: %s" % spath)
		if packed == null:
			continue
		var inst: Node = packed.instantiate()
		root.add_child(inst)
		var ysorted: Node = inst.get_node_or_null(^"YSorted")
		var npc_count: int = 0
		var scene_npcs: Array[NpcActor] = []
		if ysorted != null:
			for ch: Node in ysorted.get_children():
				if ch is NpcActor:
					var npc: NpcActor = ch as NpcActor
					npc_count += 1
					scene_npcs.append(npc)
					_assert(npc._has_schedule, "%s in %s initialized _has_schedule" % [String(npc.name), spath])
					_assert(valid_profs.has(npc._get_profession_id()), "%s in %s has valid profession" % [String(npc.name), spath])
					npc._hour_offset = 0.0
					gs.world_hour = 9.0
					npc._refresh_schedule()
					var morning_act: String = npc.get_current_activity()
					_assert(not morning_act.is_empty(), "%s in %s has morning activity" % [String(npc.name), spath])
					gs.world_hour = 22.0
					npc._refresh_schedule()
					var night_act: String = npc.get_current_activity()
					_assert(not night_act.is_empty() and night_act != morning_act, "%s in %s changes activity at night" % [String(npc.name), spath])

					if not tested_interact_activity and npc.dialogue != null and npc.shop_id == &"" and npc.visible:
						gs.story_stage = 0
						gs.world_hour = 9.0
						npc._hour_offset = 0.0
						npc._refresh_schedule()
						var expected_act: String = npc.get_current_activity()
						var fake_p: Node2D = Node2D.new()
						fake_p.global_position = npc.global_position + Vector2(0.0, 16.0)
						DialogueBox.pending_activity = ""
						npc._on_interacted(fake_p)
						_assert(DialogueBox.pending_activity == expected_act and not expected_act.is_empty(), "%s _on_interacted populates DialogueBox.pending_activity" % String(npc.name))
						npc._on_dialogue_finished(&"")
						DialogueBox.pending_activity = ""
						DialogueBox.pending_sheet = null
						fake_p.free()
						tested_interact_activity = true

					if (not tested_sim_villager and not npc._is_guard()) or (not tested_sim_guard and npc._is_guard()):
						gs.world_hour = 9.0
						npc._refresh_schedule()
						npc._is_raining = false
						for _step: int in range(3):
							npc._process_schedule(0.1)
						npc._is_raining = true
						for _step: int in range(3):
							npc._process_schedule(0.1)
						npc._is_raining = false
						npc._has_danger = true
						npc._danger_pos = npc.global_position + Vector2(32.0, 0.0)
						for _step: int in range(3):
							npc._react_to_danger(0.1)
						npc._has_danger = false
						_assert(is_instance_valid(npc), "%s simulation steps completed cleanly" % String(npc.name))
						if npc._is_guard():
							tested_sim_guard = true
						else:
							tested_sim_villager = true
		_assert(npc_count > 0, "%s has at least 1 NpcActor" % spath)
		if not tested_social_pair and scene_npcs.size() >= 2:
			var npc_a: NpcActor = scene_npcs[0]
			var npc_b: NpcActor = scene_npcs[1]
			npc_a.visible = true
			npc_b.visible = true
			npc_a._is_talking = false
			npc_b._is_talking = false
			npc_a._social_cooldown = 0.0
			npc_b._social_cooldown = 0.0
			npc_a._social_pause = 0.0
			npc_b._social_pause = 0.0
			npc_a._social_check_timer = 0.0
			npc_b.global_position = npc_a.global_position + Vector2(24.0, 0.0)
			npc_a._try_social_chatter(0.1)
			_assert(npc_a._social_pause > 0.0 and npc_a._social_cooldown > 0.0, "social chatter activates pause & cooldown on initiator")
			_assert(npc_b._social_pause > 0.0 and npc_b._social_cooldown > 0.0, "social chatter activates pause & cooldown on peer")
			tested_social_pair = true
		root.remove_child(inst)
		inst.free()

	_assert(tested_sim_villager and tested_sim_guard and tested_social_pair and tested_interact_activity, "simulated villager, guard, social chatter, and interact activity")
	gs.reset()
	_sections_done += 1

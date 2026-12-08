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
	_test_npc_crowd_performance()
	_test_npc_life()
	_test_pixel_kit_rig_and_world_landmarks()
	_test_story_and_lore_integrity()
	_test_jalur_a_cozy_life()
	_test_jalur_b_exploration_and_cave()
	_test_wave2_features()
	_test_combat_attack_vfx()
	_test_wave3_pillars()
	_test_t09_assets_and_t16_outdoor_tiles()
	_test_r06_combat_feel_and_t27_enemy_vfx()
	_test_tahap1_witchbrook_atmosphere()
	_test_tahap2_weekly_rhythm()
	_test_tahap3_npc_world_sim()
	_test_wave4_homestead_and_exploration()
	_test_r04_home_gallery_and_collection()
	_test_t21_t25_r05_r06b_batch()
	_test_r3_and_t6_biome_audio_footsteps()
	_test_tahap4_witchbrook_academy()
	print_rich("[b]Test Summary: %d sections, %d passed, %d failed[/b]" % [_sections_done, _passed, _failed])
	var ok: bool = _failed == 0 and _sections_done == 32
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

	_assert(QuestDatabase.QUESTS.size() >= 8, "at least 8 quests defined")
	_assert(QuestDatabase.ACHIEVEMENTS.size() == 6, "6 achievements defined")
	var q_forest: Dictionary = QuestDatabase.get_quest(&"q_forest_bandits")
	_assert(not QuestDatabase.is_completed(q_forest, {"flags": {}}), "q_forest_bandits incomplete initially")
	for flag: String in ["boss_slaver_captain", "boss_gchief", "boss_gking", "mb_goblin", "boss_goblin_king"]:
		_assert(QuestDatabase.is_completed(q_forest, {"flags": {flag: true}}), "Misi hutan mengenali penanda baru/lama " + flag)
	var q_bandit: Dictionary = QuestDatabase.get_quest(&"sq_bandit_hutan")
	for captain_flag: String in ["boss_slaver_captain", "boss_gking", "boss_goblin_king"]:
		_assert(not QuestDatabase.is_completed(q_bandit, {"flags": {captain_flag: true}}), "Misi dua bos menunggu Ratu Jamur")
		_assert(QuestDatabase.is_completed(q_bandit, {"flags": {captain_flag: true, "boss_squeen": true}}), "Misi dua bos mengenali " + captain_flag)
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
	gs.advance_to_morning()
	_assert(gs.world_hour == 7.0 and gs.flask_charges == gs.flask_max, "advance_to_morning restores and sets 07:00")

	_assert(not gs.learn_skill(&"holy", 150), "learn_skill rejects when gold insufficient")
	gs.grant_rewards(0, 200)
	_assert(gs.learn_skill(&"holy", 150) and gs.learned_skills.has(&"holy"), "learn_skill learns skill and deducts gold")
	_assert(gs.cycle_active_skill() == &"holy" and gs.active_skill_id == &"holy", "cycle_active_skill cycles to holy")

	gs.add_item(&"jelly", 3)
	var before_pot: int = InventoryLogic.count_item(gs.inventory, &"potion")
	_assert(gs.craft_recipe(&"potion") and InventoryLogic.count_item(gs.inventory, &"potion") == before_pot + 1 and gs.craft_count == 1, "craft_recipe creates potion")

	gs.set_flag(&"boss_slaver_captain", true)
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
	_assert(is_equal_approx(GameStateStore.DEFAULT_MUSIC_VOLUME, 0.75), "default music volume is 0.75")
	_assert(au.region_bgm_id_for_map("res://maps/village.tscn") == &"village", "village bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/interiors/home.tscn") == &"indoor", "home bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/meadow.tscn") == &"meadow", "meadow bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/road.tscn") == &"meadow", "road bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/forest.tscn") == &"forest", "forest bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/deepwood.tscn") == &"deepwood", "deepwood bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/cave.tscn") == &"deepwood", "cave bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/swamp.tscn") == &"swamp", "swamp bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/snow.tscn") == &"snow", "snow bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/lake.tscn") == &"lake_temple", "lake bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/interiors/temple.tscn") == &"lake_temple", "temple bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/interiors/cathedral_hall.tscn") == &"lake_temple", "cathedral bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/interiors/clinic_kitchen.tscn") == &"indoor", "clinic bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/interiors/garnisun_hall.tscn") == &"city", "garnisun bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/interiors/balai_dewan.tscn") == &"academy", "balai_dewan bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/kpasar.tscn") == &"city", "kpasar bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/kakademi.tscn") == &"academy", "kakademi bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/interiors/arsip.tscn") == &"academy", "arsip bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/interiors/arena.tscn") == &"battle", "arena bgm id")
	_assert(au.region_bgm_id_for_map("res://maps/training_glade.tscn") == &"battle", "training_glade bgm id")
	for track_id: StringName in [&"title", &"village", &"indoor", &"meadow", &"forest", &"deepwood", &"city", &"battle", &"boss"]:
		var st: AudioStream = au.get_bgm_stream(track_id)
		_assert(st != null, "BGM stream loads for %s" % track_id)
		if st is AudioStreamMP3:
			_assert((st as AudioStreamMP3).loop, "BGM loop enabled for %s" % track_id)
	_assert(au.region_bgm_for_map("res://maps/village.tscn") == AudioService.BGM_VILLAGE, "village resolves BGM stream")
	_assert(au.region_bgm_for_map("res://maps/kpasar.tscn") == au.get_bgm_stream(&"city"), "kpasar resolves city BGM")
	_assert(au.region_bgm_for_map("res://maps/kakademi.tscn") == au.get_bgm_stream(&"academy"), "kakademi resolves academy BGM or fallback")
	_assert(au.region_bgm_for_map("res://maps/swamp.tscn") == au.get_bgm_stream(&"swamp"), "swamp resolves swamp BGM or fallback")
	_assert(au.region_bgm_for_map("res://maps/lake.tscn") == au.get_bgm_stream(&"lake_temple"), "lake resolves lake_temple BGM or fallback")
	_assert(au.region_bgm_for_map("res://maps/forest.tscn") == au.get_bgm_stream(&"forest"), "forest resolves forest BGM")
	_assert(au.region_bgm_for_map("res://maps/interiors/arena.tscn") == AudioService.BGM_BATTLE, "arena maps to BGM_BATTLE")
	au.set_title_mode(true)
	_assert(au._title_bgm_active, "title mode activates")
	au.set_title_mode(false)
	_assert(not au._title_bgm_active, "title mode deactivates cleanly")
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
				_assert(ed.sprite_sheet != null or not ed.rig_skin.is_empty(), "enemy punya sprite sheet atau rig: %s" % ed.id)
				if ed.sprite_sheet != null:
					var exp_cols: int = 6 if (ed.id == &"ember_slime" or ed.id == &"golem") else 4
					var exp_rows: int = 11 if ed.id == &"ember_slime" else (14 if ed.id == &"golem" else 6)
					_assert(ed.sprite_sheet.get_width() == ed.frame_size.x * exp_cols, "enemy width matches %d cols: %s" % [exp_cols, ed.id])
					_assert(ed.sprite_sheet.get_height() == ed.frame_size.y * exp_rows, "enemy height matches %d rows: %s" % [exp_rows, ed.id])
			elif res is WeaponData:
				_assert(ItemDatabase.has_weapon(id_val), "ItemDatabase knows weapon %s" % id_val)
			elif res is ArmorData:
				_assert(ItemDatabase.has_armor(id_val), "ItemDatabase knows armor %s" % id_val)
			elif res is ItemData:
				_assert(ItemDatabase.get_item(id_val) != null, "ItemDatabase knows item %s" % id_val)
			elif res is DialogueData:
				var dd: DialogueData = res as DialogueData
				_assert(not dd.line_keys.is_empty(), "dialogue has lines: %s" % dd.id)
	_assert(int(counts["weapons"]) == 7, "7 WeaponData .tres present including wood_axe (found %d)" % counts["weapons"])
	_assert(int(counts["armors"]) == 4, "4 ArmorData .tres present (found %d)" % counts["armors"])
	_assert(int(counts["items"]) == 17, "17 ItemData .tres present including ember slime loot & wood (found %d)" % counts["items"])
	_assert(int(counts["enemies"]) == 17, "17 EnemyData .tres present (found %d)" % counts["enemies"])
	_assert(int(counts["dialogues"]) == 47, "47 DialogueData .tres present (found %d)" % counts["dialogues"])
	_sections_done += 1


func _test_all_24_maps() -> void:
	var maps_info: Dictionary = {
		"res://maps/village.tscn": {"size": Vector2i(64, 63), "indoor": false, "spawns": [&"default", &"from_glade", &"from_forest", &"from_meadow", &"from_lake", &"from_home", &"from_inn", &"from_elderhome", &"from_linahome"]},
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
		"res://maps/kgate.tscn": {"size": Vector2i(118, 56), "indoor": false, "spawns": [&"default", &"from_road", &"from_kpasar", &"from_garrison"]},
		"res://maps/kpasar.tscn": {"size": Vector2i(100, 75), "indoor": false, "spawns": [&"default", &"from_kgate", &"from_kakademi", &"from_kbawah", &"from_kpermukiman", &"from_kinn"]},
		"res://maps/kpermukiman.tscn": {"size": Vector2i(88, 62), "indoor": false, "spawns": [&"default", &"from_kpasar", &"from_cathedral", &"from_balai_dewan", &"from_clinic"]},
		"res://maps/kakademi.tscn": {"size": Vector2i(88, 62), "indoor": false, "spawns": [&"default", &"from_kpasar", &"from_arsip"]},
		"res://maps/kbawah.tscn": {"size": Vector2i(75, 62), "indoor": false, "spawns": [&"default", &"from_kpasar", &"from_arena"]},
		"res://maps/interiors/home.tscn": {"size": Vector2i.ZERO, "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/inn.tscn": {"size": Vector2i.ZERO, "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/elderhome.tscn": {"size": Vector2i.ZERO, "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/linahome.tscn": {"size": Vector2i.ZERO, "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/temple.tscn": {"size": Vector2i(20, 16), "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/kinn.tscn": {"size": Vector2i(20, 16), "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/arsip.tscn": {"size": Vector2i(20, 16), "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/cathedral_hall.tscn": {"size": Vector2i(20, 16), "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/garnisun_hall.tscn": {"size": Vector2i(20, 16), "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/balai_dewan.tscn": {"size": Vector2i(20, 16), "indoor": true, "spawns": [&"default"]},
		"res://maps/interiors/clinic_kitchen.tscn": {"size": Vector2i(20, 16), "indoor": true, "spawns": [&"default"]},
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

	# Verifikasi seluruh varian pohon SproutTree dan aset baru yang dipulihkan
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

	# Regresi: seam_ground pernah salah menganggap ubin krem Akademi sebagai
	# rumput dan menimpa seluruh koridor kampus. Sampel ini mewakili jalan
	# tengah, koridor barat, dan jalan masuk selatan.
	var academy_ground: Texture2D = _load_res("res://assets/art/ground/gnd_kakademi_custom.png") as Texture2D
	if academy_ground != null:
		var academy_img: Image = academy_ground.get_image()
		for paving_point: Vector2i in [Vector2i(704, 500), Vector2i(100, 300), Vector2i(700, 900)]:
			var paving_color: Color = academy_img.get_pixelv(paving_point)
			_assert(paving_color.r > paving_color.g, "academy paving remains cream at %s" % paving_point)

	for rp: String in [
		"res://assets/art/ground/gnd_sand_sprout.png",
		"res://assets/art/ground/gnd_grass_dark.png",
		"res://assets/art/ground/gnd_tree_understory.png",
		"res://assets/art/ground/lumina_tileset.png",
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
	var pose_anim: Dictionary = {
		"farm": "work_farm", "forge": "work_forge", "sell": "work_sell", "water": "water",
		"sit": "sit", "idle": "idle", "wave": "wave", "nod": "nod", "point": "point",
		"carry": "carry", "sweep": "sweep", "talk_gesture": "talk_gesture", "read": "read",
		"write": "write", "eat": "eat", "drink": "drink", "give": "give", "receive": "receive",
		"handshake": "handshake", "lean": "lean", "stretch": "stretch", "yawn": "yawn",
		"clap": "clap", "cheer": "cheer", "kneel": "kneel", "pray": "pray", "fish": "fish",
		"cook": "cook", "pound_herbs": "pound_herbs", "chop_wood": "chop_wood",
		"lift_crate": "lift_crate", "repair": "repair", "brush_horse": "brush_horse", "bow": "bow",
		"salute": "salute", "laugh": "laugh", "cry": "cry", "cough": "cough", "sneeze": "sneeze",
		"sleep": "sleep", "wake": "wake", "argue": "argue", "hug": "hug", "dance": "dance",
	}
	var rig_ps: PackedScene = _load_res("res://systems/player/player_rig.tscn") as PackedScene
	var rig: Node2D = rig_ps.instantiate() as Node2D
	var rig_ap: AnimationPlayer = rig.get_node("AnimationPlayer") as AnimationPlayer
	var weapon_socket: RigWeapon = rig.get_node_or_null(^"PixelViewport/Rig/Torso/ArmFront/Forearm/Weapon") as RigWeapon
	_assert(weapon_socket != null and not weapon_socket.visible, "rig keeps a hidden weapon socket for slash animation tracks")
	var animation_root: Node = rig_ap.get_node(rig_ap.root_node)
	for slash_name: StringName in rig_ap.get_animation_list():
		if not String(slash_name).begins_with("slash") and slash_name != &"charge_spin":
			continue
		var slash_anim: Animation = rig_ap.get_animation(slash_name)
		for track_idx: int in slash_anim.get_track_count():
			var track_path: NodePath = slash_anim.track_get_path(track_idx)
			var track_node: Node = animation_root.get_node_or_null(NodePath(track_path.get_concatenated_names()))
			_assert(track_node != null, "%s track resolves: %s" % [slash_name, track_path])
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
	# Gestur baru harus berulang mulus dan varian membelakangi kamera menutup kepalan depan dengan badan.
	for gesture_name: String in ["wave", "nod", "point", "carry", "sweep", "water", "talk_gesture", "read", "write", "eat", "drink", "give", "receive", "handshake", "fear", "shelter", "lean", "stretch", "yawn", "clap", "cheer", "kneel", "pray", "fish", "cook", "pound_herbs", "chop_wood", "lift_crate", "repair", "brush_horse", "bow", "salute", "laugh", "cry", "cough", "sneeze", "sleep", "wake", "argue", "hug", "dance"]:
		var gesture_anim: Animation = rig_ap.get_animation(gesture_name)
		_assert(gesture_anim.loop_mode == Animation.LOOP_LINEAR, "%s loops smoothly" % gesture_name)
		for back_suffix: String in ["_up", "_back"]:
			var back_name: String = gesture_name + back_suffix
			var back_anim: Animation = rig_ap.get_animation(back_name)
			var hides_front_hand: bool = false
			for track_idx: int in back_anim.get_track_count():
				if String(back_anim.track_get_path(track_idx)).ends_with("Torso/ArmFront:show_behind_parent"):
					hides_front_hand = back_anim.track_get_key_count(track_idx) > 0 and bool(back_anim.track_get_key_value(track_idx, 0))
					break
			_assert(hides_front_hand, "%s hides front hand behind torso" % back_name)
	rig.set("weapon", "sword")
	root.add_child(rig)
	var equipped_socket: RigWeapon = rig.get("_weapon_node") as RigWeapon
	_assert(equipped_socket == weapon_socket and equipped_socket.texture != null, "equipping sword reuses the permanent weapon socket")
	rig.call("set_weapon", "")
	var unequipped_socket: RigWeapon = rig.get_node_or_null(^"PixelViewport/Rig/Torso/ArmFront/Forearm/Weapon") as RigWeapon
	_assert(unequipped_socket == weapon_socket and unequipped_socket.texture == null and not unequipped_socket.visible, "unequipping keeps an empty hidden socket so tracks stay valid")
	root.remove_child(rig)
	rig.free()

	# Pagi (06:00 - 11:00)
	var darto_morning: Dictionary = NpcScheduleDatabase.get_slot_for_hour("PakDarto", 8.0)
	_assert(str(darto_morning.get("pose", "")) == "farm", "PakDarto morning pose is farm")
	var lina_morning: Dictionary = NpcScheduleDatabase.get_slot_for_hour("Lina", 7.5)
	_assert(str(lina_morning.get("pose", "")) == "idle", "Lina morning pose is idle")
	var besi_morning: Dictionary = NpcScheduleDatabase.get_slot_for_hour("PakBesi", 9.0)
	_assert(str(besi_morning.get("pose", "")) == "forge", "PakBesi morning pose is forge")

	# Siang (11:00 - 14:00)
	var darto_noon: Dictionary = NpcScheduleDatabase.get_slot_for_hour("PakDarto", 12.5)
	_assert(str(darto_noon.get("pose", "")) == "idle", "PakDarto noon pose is idle")
	_assert(str(darto_noon.get("activity", "")).contains("alun-alun"), "PakDarto noon rests at plaza")
	var bram_noon: Dictionary = NpcScheduleDatabase.get_slot_for_hour("TetuaBram", 13.0)
	_assert(str(bram_noon.get("activity", "")).contains("alun-alun"), "TetuaBram noon monitors plaza")

	# Sore (14:00 - 18:00)
	var darto_afternoon: Dictionary = NpcScheduleDatabase.get_slot_for_hour("PakDarto", 16.0)
	_assert(str(darto_afternoon.get("pose", "")) == "water", "PakDarto afternoon pose is water")
	var lina_afternoon: Dictionary = NpcScheduleDatabase.get_slot_for_hour("Lina", 16.5)
	_assert(str(lina_afternoon.get("pose", "")) == "sit", "Lina afternoon pose is sit")

	# Malam & lintas tengah malam (18:00/20:00 - 06:00)
	for night_hour: float in [22.0, 0.0, 3.5, 5.9, -2.0, 26.0]:
		var darto_night: Dictionary = NpcScheduleDatabase.get_slot_for_hour("PakDarto", night_hour)
		_assert(str(darto_night.get("pose", "")) == "idle", "PakDarto night pose at %.1f" % night_hour)
		_assert(str(darto_night.get("activity", "")).contains("rumah"), "PakDarto night home at %.1f" % night_hour)
	var sari_night: Dictionary = NpcScheduleDatabase.get_slot_for_hour("BuSari", 21.5)
	_assert(str(sari_night.get("activity", "")).contains("Membereskan"), "BuSari closes stall at night")
	_assert(str(sari_night.get("pose", "")) == "sweep", "BuSari sweeps while closing stall")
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
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("MuridAkademi", 14.0).get("pose", "")) == "read", "MuridAkademi afternoon pose is read")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("GuruTuaAkademi", 9.0).get("pose", "")) == "point", "GuruTuaAkademi points while teaching")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("MuridAkademi2", 9.0).get("pose", "")) == "talk_gesture", "MuridAkademi2 gestures while discussing")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("MuridAkademi9", 9.0).get("pose", "")) == "carry", "MuridAkademi9 carries library books")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("MuridAkademi11", 14.0).get("pose", "")) == "water", "MuridAkademi11 tends fountain water")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("MuridAkademi3", 14.0).get("pose", "")) == "eat", "MuridAkademi3 eats lunch")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("MuridAkademi13", 14.0).get("pose", "")) == "write", "MuridAkademi13 writes journal")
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
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("Arsiparis", 10.0).get("pose", "")) == "read", "Arsiparis reads archives by day")
	_assert(str(NpcScheduleDatabase.get_slot_for_hour("Arsiparis", 22.0).get("pose", "")) == "write", "Arsiparis writes records at night")

	# Pastikan semua NPC di NpcScheduleDatabase.SCHEDULES punya slot valid di 00:00, 08:00, 14:00, 22:00
	# serta seluruh pose & facing memakai nilai yang didukung
	var valid_poses: Array[String] = ["idle", "farm", "forge", "sell", "water", "sit", "patrol", "wave", "nod", "point", "carry", "sweep", "talk_gesture", "read", "write", "eat", "drink", "give", "receive", "handshake", "lean", "stretch", "yawn", "clap", "cheer", "kneel", "pray", "fish", "cook", "pound_herbs", "chop_wood", "lift_crate", "repair", "brush_horse", "bow", "salute", "laugh", "cry", "cough", "sneeze", "sleep", "wake", "argue", "hug", "dance"]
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
	for int_name: String in ["arena", "arsip", "cathedral_hall", "elderhome", "home", "inn", "kinn", "linahome", "temple"]:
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
	npc.name = "BuLastri"
	_assert(npc._get_profession_id() == &"farmer", "BuLastri profession is farmer")
	npc.name = "PakTarma"
	_assert(npc._get_profession_id() == &"lumberjack", "PakTarma profession is lumberjack")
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
	_assert(morning_pool.has("Kabarnya bandit mendirikan markas di dalam hutan."), "pool reflects story_stage 0")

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
	_assert(afternoon_pool.has("Hutan jauh lebih aman setelah Kapten Bandit tumbang!"), "pool reflects legacy defeated forest boss")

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
	_assert(npc.get_current_activity() == "Istirahat siang di alun-alun desa", "get_current_activity updates to noon slot")

	# Verifikasi _is_sitting_now()
	npc.name = "Lina"
	npc._has_schedule = true
	npc._is_raining = false
	npc._has_danger = false
	gs.world_hour = 16.0
	npc._refresh_schedule()
	npc.global_position = Vector2(696, 578)
	_assert(npc._is_sitting_now(), "Lina is sitting when at bench slot")
	npc.global_position = Vector2(500, 578)
	_assert(not npc._is_sitting_now(), "Lina not sitting when far from bench")
	npc.global_position = Vector2(696, 578)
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
	npc.visible = true
	npc._is_talking = false
	npc._social_pause = 0.0
	npc.receive_social_greeting(Vector2.ZERO, "receive")
	_assert(npc._social_pause == 2.2 and npc._social_pose == "receive", "paired NPC can receive an item gesture")
	npc.receive_social_greeting(Vector2.ZERO, "handshake")
	_assert(npc._social_pose == "handshake", "paired NPC can mirror handshake gesture")
	npc.receive_social_greeting(Vector2.ZERO, "hug")
	_assert(npc._social_pose == "hug", "paired NPC can mirror hug gesture")
	npc.receive_social_greeting(Vector2.ZERO, "argue")
	_assert(npc._social_pose == "argue", "paired NPC can mirror argument gesture")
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
	_assert(npc._get_ambient_pool().has("Kelompok bandit masih berkeliaran di dalam hutan."), "PemburuRaka pool reflects active bandit quest")
	gs.set_flag("boss_slaver_captain", true)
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
	gs.set_flag("boss_slaver_captain", true)
	gs.set_flag("boss_goblin_king", true)
	_assert(npc._count_defeated_bosses() == 1, "penanda kapten baru dan bos hutan lama dihitung sekali")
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
		&"farmer", &"lumberjack", &"blacksmith", &"merchant", &"guard",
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
		"res://maps/interiors/cathedral_hall.tscn",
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
		_schedule_points_clear_of_collision(inst, spath)
		_life_spots_clear_of_collision(inst, spath)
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



func _owning_collision_object(n: Node) -> CollisionObject2D:
	var p: Node = n.get_parent()
	while p != null and not (p is CollisionObject2D):
		p = p.get_parent()
	return p as CollisionObject2D


## Poligon collision layer 1 milik StaticBody2D di peta (tanpa Area2D bersarang seperti kanopi pohon).
func _collect_solids(map_root: Node) -> Array[PackedVector2Array]:
	var solids: Array[PackedVector2Array] = []
	for body_node: Node in map_root.find_children("*", "StaticBody2D", true, false):
		var body: StaticBody2D = body_node as StaticBody2D
		if (body.collision_layer & 1) == 0:
			continue
		for cs_node: Node in body.find_children("*", "CollisionShape2D", true, false):
			var cs: CollisionShape2D = cs_node as CollisionShape2D
			# Hanya bentuk milik body ini sendiri — bukan Area2D bersarang (mis. area kanopi pohon, tidak menghalangi).
			if cs.disabled or cs.shape == null or _owning_collision_object(cs) != body:
				continue
			var r: Rect2 = cs.shape.get_rect()
			var xf: Transform2D = cs.global_transform
			solids.append(PackedVector2Array([xf * r.position, xf * Vector2(r.end.x, r.position.y), xf * r.end, xf * Vector2(r.position.x, r.end.y)]))
		for cp_node: Node in body.find_children("*", "CollisionPolygon2D", true, false):
			var cp: CollisionPolygon2D = cp_node as CollisionPolygon2D
			if cp.disabled or cp.polygon.size() < 3 or _owning_collision_object(cp) != body:
				continue
			solids.append(cp.global_transform * cp.polygon)
	return solids


func _body_clear(solids: Array[PackedVector2Array], feet: Vector2, margin: float) -> bool:
	var c: Vector2 = feet + Vector2(0.0, -3.0)
	var hx: float = 6.0 + margin
	var hy: float = 3.0 + margin
	var body_poly: PackedVector2Array = PackedVector2Array([c + Vector2(-hx, -hy), c + Vector2(hx, -hy), c + Vector2(hx, hy), c + Vector2(-hx, hy)])
	for solid: PackedVector2Array in solids:
		if not Geometry2D.intersect_polygons(body_poly, solid).is_empty():
			return false
	return true


## Regresi data kehidupan NPC: semua titik berdiri/pintu/jalan-jalan benda aktif muat untuk badan NPC (+2 px),
## dan setiap bangku menunjuk SeatInteractable yang ada.
func _life_spots_clear_of_collision(map_root: Node, spath: String) -> void:
	var map_id: String = spath.get_file().get_basename()
	var spots: Array = NpcLifeSpotDatabase.get_spots(map_id)
	if spots.is_empty():
		return
	var solids: Array[PackedVector2Array] = _collect_solids(map_root)
	var origin: Vector2 = (map_root as Node2D).global_position
	for sv: Variant in spots:
		var spot: Dictionary = sv as Dictionary
		var sid: String = str(spot.get("id", ""))
		var pts: Array = []
		for key: String in ["slots", "approach", "points"]:
			pts.append_array(spot.get(key, []) as Array)
		if spot.has("door"):
			pts.append(spot["door"])
		_assert(not pts.is_empty(), "npc life: spot %s punya titik berdiri" % sid)
		for p: Variant in pts:
			_assert(_body_clear(solids, origin + (p as Vector2), 2.0), "npc life: titik %s %s di %s bebas properti" % [sid, str(p), spath])
		if spot.has("seat_node"):
			var seat: SeatInteractable = map_root.get_node_or_null(NodePath(str(spot["seat_node"]))) as SeatInteractable
			_assert(seat != null, "npc life: %s menunjuk SeatInteractable yang ada" % sid)


## Regresi data: setiap titik jadwal/waypoint NPC harus muat untuk badan NPC (12×6), tidak menimpa collision properti.
func _schedule_points_clear_of_collision(map_root: Node, spath: String) -> void:
	var ysorted: Node = map_root.get_node_or_null(^"YSorted")
	if ysorted == null:
		return
	var solids: Array[PackedVector2Array] = _collect_solids(map_root)
	for ch: Node in ysorted.get_children():
		var npc: NpcActor = ch as NpcActor
		if npc == null or not NpcScheduleDatabase.SCHEDULES.has(String(npc.name)):
			continue
		var origin: Vector2 = npc._map_origin
		for raw: Variant in NpcScheduleDatabase.SCHEDULES[String(npc.name)] as Array:
			var slot: Dictionary = raw as Dictionary
			var pts: Array[Vector2] = [slot.get("pos", npc._home_local) as Vector2]
			for w: Variant in slot.get("waypoints", []) as Array:
				pts.append(w as Vector2)
			for lp: Vector2 in pts:
				var c: Vector2 = origin + lp + Vector2(0.0, -3.0)
				var body_poly: PackedVector2Array = PackedVector2Array([c + Vector2(-6, -3), c + Vector2(6, -3), c + Vector2(6, 3), c + Vector2(-6, 3)])
				var clear: bool = true
				for solid: PackedVector2Array in solids:
					if not Geometry2D.intersect_polygons(body_poly, solid).is_empty():
						clear = false
						break
				_assert(clear, "npc nabrak: titik jadwal %s %s di %s tidak menimpa properti" % [String(npc.name), str(lp), spath])


## Regresi optimasi kerumunan NPC: steering lewat grid tetangga, A* hemat (cache/jatah/retry), jeda rig di luar layar.
func _test_npc_crowd_performance() -> void:
	var npc_ps: PackedScene = _load_res("res://systems/npc/npc.tscn") as PackedScene
	_assert(npc_ps != null, "crowd perf: npc.tscn loadable")
	if npc_ps == null:
		return
	var holder: Node2D = Node2D.new()
	root.add_child(holder)
	var a: NpcActor = npc_ps.instantiate() as NpcActor
	var b: NpcActor = npc_ps.instantiate() as NpcActor
	var c: NpcActor = npc_ps.instantiate() as NpcActor
	a.name = "CrowdTestA"
	b.name = "CrowdTestB"
	c.name = "CrowdTestC"
	for n: NpcActor in [a, b, c]:
		holder.add_child(n)
	a.global_position = Vector2(0.0, 0.0)
	c.global_position = Vector2(500.0, 0.0)

	# Steering: tetangga dekat di depan membelokkan arah; yang jauh/tersembunyi diabaikan.
	b.global_position = Vector2(12.0, 0.0)
	NpcActor._crowd_frame = -1
	var steer_near: Vector2 = a._steer_around_characters(Vector2.RIGHT)
	_assert(absf(steer_near.y) > 0.05, "crowd perf: NPC menghindar dari tetangga dekat (%s)" % str(steer_near))
	_assert(steer_near.x > 0.0, "crowd perf: NPC tetap maju saat menghindar")
	b.global_position = Vector2(600.0, 0.0)
	NpcActor._crowd_frame = -1
	_assert(a._steer_around_characters(Vector2.RIGHT).is_equal_approx(Vector2.RIGHT), "crowd perf: tetangga jauh diabaikan")
	b.global_position = Vector2(12.0, 0.0)
	b.visible = false
	NpcActor._crowd_frame = -1
	_assert(a._steer_around_characters(Vector2.RIGHT).is_equal_approx(Vector2.RIGHT), "crowd perf: NPC tersembunyi diabaikan")
	b.visible = true
	b.global_position = Vector2(600.0, 0.0)
	NpcActor._crowd_frame = -1
	_assert(a._steer_around_characters(Vector2.ZERO) == Vector2.ZERO, "crowd perf: arah nol tetap nol")

	# A*: jatah per frame.
	NpcActor._astar_budget_frame = -1
	_assert(NpcActor._take_astar_budget() and NpcActor._take_astar_budget(), "crowd perf: 2 hitung A* per frame diizinkan")
	_assert(not NpcActor._take_astar_budget(), "crowd perf: hitung A* ke-3 di frame yang sama ditolak")

	# A*: jalur gagal tidak dihitung ulang tiap frame selama masa retry.
	var tgt: Vector2 = Vector2(120.0, 40.0)
	a._astar_target = tgt
	a._astar_path = PackedVector2Array()
	a._astar_idx = 77
	a._astar_retry = 1.0
	NpcActor._astar_budget_frame = -1
	_assert(a._next_astar_waypoint(tgt) == tgt and a._astar_idx == 77, "crowd perf: masa retry → jalan lurus tanpa hitung ulang A*")
	a._astar_retry = 0.0
	NpcActor._astar_budget_frame = -1
	NpcActor._astar_solid.clear()
	a._next_astar_waypoint(tgt)
	_assert(a._astar_idx != 77, "crowd perf: setelah retry habis A* dihitung ulang")
	_assert(not NpcActor._astar_solid.is_empty(), "crowd perf: hasil query tembok A* di-cache bersama")
	# Jatah habis + tujuan berubah → jalur lama dibuang, belum dihitung (dicoba frame berikutnya).
	NpcActor._astar_budget_frame = Engine.get_physics_frames()
	NpcActor._astar_budget_used = NpcActor.ASTAR_BUDGET_PER_FRAME
	var tgt2: Vector2 = Vector2(-200.0, 80.0)
	_assert(a._next_astar_waypoint(tgt2) == tgt2 and a._astar_path.is_empty(), "crowd perf: jatah habis → jalan lurus ke tujuan baru")
	_assert(a._astar_target == tgt, "crowd perf: tujuan A* lama dipertahankan agar dicoba lagi")

	# Jeda rig: NPC jauh di luar kamera → rig dinonaktifkan; dekat → aktif lagi.
	var r: NpcActor = npc_ps.instantiate() as NpcActor
	r.name = "CrowdTestRig"
	r.rig_skin = "villager_male"
	holder.add_child(r)
	var cam: Camera2D = Camera2D.new()
	holder.add_child(cam)
	cam.global_position = Vector2.ZERO
	cam.make_current()
	_assert(r._rig != null, "crowd perf: NPC uji punya rig")
	if r._rig != null:
		r.global_position = Vector2(5000.0, 5000.0)
		r._update_rig_culling()
		_assert(r._rig.process_mode == Node.PROCESS_MODE_DISABLED, "crowd perf: rig di luar layar dijeda")
		r.global_position = Vector2(10.0, 10.0)
		r._update_rig_culling()
		_assert(r._rig.process_mode == Node.PROCESS_MODE_INHERIT, "crowd perf: rig di layar aktif kembali")
		# Animasi NPC 30 fps: AnimationPlayer manual, viewport hanya digambar saat langkah 1/30 dtk tercapai.
		_assert(r._rig_anim != null and r._rig_anim.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL, "crowd perf: animasi rig NPC dimajukan manual")
		if r._rig_anim != null and r._rig_viewport != null:
			r._rig_anim.play(&"idle")
			r._rig_anim_accum = 0.0
			r._rig_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
			var pos0: float = r._rig_anim.current_animation_position
			r._tick_rig_animation(1.0 / 60.0)
			_assert(is_equal_approx(r._rig_anim.current_animation_position, pos0), "crowd perf: frame ke-1 (1/60 dtk) belum memajukan animasi")
			_assert(r._rig_viewport.render_target_update_mode == SubViewport.UPDATE_DISABLED, "crowd perf: frame ke-1 tidak menggambar ulang viewport")
			r._tick_rig_animation(1.0 / 60.0)
			_assert(r._rig_anim.current_animation_position > pos0, "crowd perf: frame ke-2 memajukan animasi 1/30 dtk")
			_assert(r._rig_viewport.render_target_update_mode == SubViewport.UPDATE_ONCE, "crowd perf: frame ke-2 menggambar ulang viewport sekali")
			r._rig_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
			r._rig.process_mode = Node.PROCESS_MODE_DISABLED
			var pos1: float = r._rig_anim.current_animation_position
			r._tick_rig_animation(0.1)
			_assert(is_equal_approx(r._rig_anim.current_animation_position, pos1) and r._rig_viewport.render_target_update_mode == SubViewport.UPDATE_DISABLED, "crowd perf: rig di luar layar tidak dianimasikan/digambar")
	# A*: titik jalur di TENGAH sel (dulu di pojok sel → jalur menyusuri tepi properti).
	NpcActor._astar_budget_frame = -1
	a._recompute_astar(a.global_position + Vector2(150.0, 90.0))
	var centered: bool = not a._astar_path.is_empty()
	for wp: Vector2 in a._astar_path:
		if not is_zero_approx(fposmod(wp.x - NpcActor.ASTAR_CELL * 0.5, NpcActor.ASTAR_CELL)) or not is_zero_approx(fposmod(wp.y - NpcActor.ASTAR_CELL * 0.5, NpcActor.ASTAR_CELL)):
			centered = false
	_assert(centered, "npc nabrak: titik jalur A* berada di tengah sel")
	# Sel kosong terdekat untuk tujuan di dalam properti.
	var g: AStarGrid2D = AStarGrid2D.new()
	g.region = Rect2i(0, 0, 6, 6)
	g.cell_size = Vector2(NpcActor.ASTAR_CELL, NpcActor.ASTAR_CELL)
	g.update()
	g.set_point_solid(Vector2i(3, 3), true)
	g.set_point_solid(Vector2i(4, 3), true)
	var nf: Vector2i = NpcActor._nearest_free_cell(g, Vector2i(3, 3), Vector2(3.5, 3.5) * NpcActor.ASTAR_CELL + Vector2(-8.0, 0.0), Vector2.ZERO)
	_assert(nf == Vector2i(2, 3), "npc nabrak: tujuan terblokir → sel kosong terdekat (%s)" % str(nf))
	# Ujung jalur menuju tujuan terblokir → berhenti di sana & tujuan dianggap tercapai.
	var blocked_t: Vector2 = a.global_position + Vector2(40.0, 0.0)
	a._astar_target = blocked_t
	a._astar_path = PackedVector2Array([a.global_position])
	a._astar_idx = 1
	a._astar_end_blocked = true
	a._gave_up_target = Vector2(INF, INF)
	_assert(a._next_astar_waypoint(blocked_t) == a.global_position, "npc nabrak: ujung jalur ke tujuan terblokir → tidak mendorong")
	_assert(a._arrival_override(blocked_t), "npc nabrak: tujuan terblokir dianggap tercapai")
	a._astar_end_blocked = false
	# Kemajuan: diam tanpa mendekat → hitung ulang jalur; dekat tujuan → berhenti (bukan menggesek terus).
	a._gave_up_target = Vector2(INF, INF)
	a._progress_final = Vector2(INF, INF)
	var far_t: Vector2 = a.global_position + Vector2(200.0, 0.0)
	a._track_progress(far_t, far_t, 0.016)
	a._astar_target = far_t
	for i: int in 80:
		a._track_progress(far_t, far_t, 0.016)
	_assert(a._progress_fails == 1 and a._astar_target == Vector2(INF, INF), "npc nabrak: tanpa kemajuan 1,2 dtk → jalur dihitung ulang")
	_assert(a._gave_up_target == Vector2(INF, INF), "npc nabrak: masih jauh → belum menyerah")
	var near_t: Vector2 = a.global_position + Vector2(18.0, 0.0)
	a._track_progress(near_t, near_t, 0.016)
	for i: int in 80:
		a._track_progress(near_t, near_t, 0.016)
	_assert(a._gave_up_target == near_t, "npc nabrak: macet dekat tujuan → dianggap sampai")
	a._gave_up_target = Vector2(INF, INF)
	# Tujuan sudah ditempati NPC lain → berhenti di sebelahnya.
	b.global_position = a.global_position + Vector2(20.0, 0.0)
	NpcActor._crowd_frame = -1
	_assert(a._arrival_override(b.global_position + Vector2(3.0, 0.0)), "npc nabrak: tujuan ditempati NPC lain → antre di sebelah")
	# Orang tepat di depan → perlambat, jangan menembus.
	b.global_position = a.global_position + Vector2(10.0, 0.0)
	NpcActor._crowd_frame = -1
	a._steer_around_characters(Vector2.RIGHT)
	_assert(a._crowd_slow < 1.0, "npc nabrak: ada orang di depan → melambat (%.2f)" % a._crowd_slow)
	# Dua NPC berdiri menumpuk → hanya yang ber-ID lebih besar bergeser.
	b.global_position = a.global_position + Vector2(3.0, 0.0)
	b.velocity = Vector2.ZERO
	a.velocity = Vector2.ZERO
	a._room_nudges = 0
	b._room_nudges = 0
	a._target_jitter = Vector2.ZERO
	b._target_jitter = Vector2.ZERO
	NpcActor._crowd_frame = -1
	var hi: NpcActor = a if a.get_instance_id() > b.get_instance_id() else b
	var lo: NpcActor = b if hi == a else a
	_assert(hi._try_make_room() and hi._target_jitter.length() > 1.0, "npc nabrak: NPC menumpuk → bergeser memberi ruang")
	_assert(not lo._try_make_room() and lo._target_jitter == Vector2.ZERO, "npc nabrak: NPC prioritas tetap di tempat")
	hi._room_nudges = NpcActor.MAKE_ROOM_MAX
	_assert(not hi._try_make_room(), "npc nabrak: geser dibatasi MAKE_ROOM_MAX kali")
	holder.free()
	NpcActor._crowd_frame = -1
	NpcActor._astar_budget_frame = -1
	_sections_done += 1


## Kehidupan NPC ala Sims: kebutuhan, pemilihan benda aktif, pemesanan tempat, malam/hujan, duduk & masuk rumah.
func _test_npc_life() -> void:
	NpcLife.clear_all()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	const VALID_POSES: Array[String] = ["idle", "farm", "forge", "sell", "water", "sit", "patrol", "wave", "nod", "point",
		"carry", "sweep", "talk_gesture", "read", "write", "eat", "drink", "give", "receive", "handshake", "lean", "stretch",
		"yawn", "clap", "cheer", "kneel", "pray", "fish", "cook", "pound_herbs", "chop_wood", "lift_crate", "repair",
		"brush_horse", "bow", "salute", "laugh", "cry", "cough", "sneeze", "sleep", "wake", "argue", "hug", "dance"]
	const KINDS: Array[String] = ["bench", "well", "stall", "inn", "watch", "shelter", "home", "stroll"]

	# --- Data benda aktif ---
	for map_id: String in NpcLifeSpotDatabase.SPOTS:
		var ids: Dictionary = {}
		for sv: Variant in NpcLifeSpotDatabase.get_spots(map_id):
			var spot: Dictionary = sv as Dictionary
			var sid: String = str(spot.get("id", ""))
			_assert(not sid.is_empty() and not ids.has(sid), "npc life: id spot unik (%s/%s)" % [map_id, sid])
			ids[sid] = true
			_assert(str(spot.get("kind", "")) in KINDS, "npc life: kind %s valid" % sid)
			for n: String in (spot.get("needs", {}) as Dictionary):
				_assert(n in NpcLife.NEEDS, "npc life: need %s di %s valid" % [n, sid])
			for pose: Variant in spot.get("poses", []) as Array:
				_assert(str(pose) in VALID_POSES, "npc life: pose %s di %s valid" % [pose, sid])
			if spot.has("seats"):
				_assert((spot["seats"] as Array).size() == (spot["approach"] as Array).size(), "npc life: %s seats = approach" % sid)
			if spot.has("facing"):
				_assert((spot["facing"] as Array).size() == NpcLifeSpotDatabase.slot_count(spot), "npc life: %s facing per slot" % sid)
			_assert(NpcLifeSpotDatabase.slot_count(spot) >= 1, "npc life: %s punya kapasitas" % sid)
	for npc_id: String in NpcLifeSpotDatabase.HOME_OVERRIDES:
		if NpcScheduleDatabase.SCHEDULES.has(npc_id):
			var target_home: String = str(NpcLifeSpotDatabase.HOME_OVERRIDES[npc_id])
			var found_home: bool = false
			for mid: String in NpcLifeSpotDatabase.SPOTS:
				if not NpcLifeSpotDatabase.find_spot(mid, target_home).is_empty():
					found_home = true
					break
			_assert(found_home, "npc life: rumah override %s (%s) ada" % [npc_id, target_home])
	for expected_map: String in ["village", "kgate", "kpasar", "kakademi", "kpermukiman", "kbawah", "meadow", "lake", "river", "forest", "deepwood", "road", "swamp"]:
		_assert(not NpcLifeSpotDatabase.get_spots(expected_map).is_empty(), "npc life: peta %s punya spot kehidupan" % expected_map)

	# --- Kebutuhan ---
	var life: NpcLife = NpcLife.new(rng)
	for n: String in NpcLife.NEEDS:
		life.needs[n] = 0.2
	life.rise(2.0)
	_assert(float(life.needs["social"]) > 0.2 and float(life.needs["hunger"]) > 0.2, "npc life: kebutuhan naik seiring jam")
	life.rise(100.0)
	_assert(is_equal_approx(float(life.needs["fun"]), 1.0), "npc life: kebutuhan dibatasi 1")
	life.satisfy({"hunger": 1.0}, 0.5, false)
	_assert(is_equal_approx(float(life.needs["hunger"]), 0.5), "npc life: aktivitas memenuhi kebutuhan")
	life.needs["social"] = 1.0
	life.satisfy({"social": 1.0}, 0.5, false)
	var alone: float = float(life.needs["social"])
	life.needs["social"] = 1.0
	life.satisfy({"social": 1.0}, 0.5, true)
	_assert(float(life.needs["social"]) < alone, "npc life: ngobrol lebih memuaskan bila ada teman")

	# --- Pemilihan benda ---
	var spots: Array = NpcLifeSpotDatabase.get_spots("village")
	var key: String = "test#1"
	var here: Vector2 = Vector2(512, 620)
	for n: String in NpcLife.NEEDS:
		life.needs[n] = 0.0
	life.needs["hunger"] = 1.0
	var pick: Dictionary = life.choose(key, spots, here, 12.0, "home_d", "", null)
	_assert(not pick.is_empty() and str((pick["spot"] as Dictionary)["kind"]) in ["inn", "stall", "well"], "npc life: lapar → makan/belanja (%s)" % str((pick.get("spot", {}) as Dictionary).get("id", "")))
	life.needs["hunger"] = 0.0
	life.needs["fun"] = 1.0
	pick = life.choose(key, spots, Vector2(856, 868), 12.0, "home_d", "", null)
	_assert(not pick.is_empty() and str((pick["spot"] as Dictionary)["id"]) == "smith_watch", "npc life: bosan dekat pandai besi → menonton")
	pick = life.choose(key, spots, Vector2(856, 868), 21.0, "home_d", "", null)
	_assert(pick.is_empty() or str((pick["spot"] as Dictionary)["id"]) != "smith_watch", "npc life: tontonan tutup di luar jam buka")
	life.needs["fun"] = 0.0
	life.needs["energy"] = 0.6
	pick = life.choose(key, spots, Vector2(343, 592), 12.0, "home_d", "", null)
	_assert(pick.is_empty() or str((pick["spot"] as Dictionary)["kind"]) != "home", "npc life: siang hari tidak masuk rumah bila belum capek")
	life.needs["energy"] = 1.0
	pick = life.choose(key, spots, Vector2(343, 592), 12.0, "home_d", "", null)
	_assert(not pick.is_empty() and str((pick["spot"] as Dictionary)["id"]) == "home_d", "npc life: capek → pulang ke rumah sendiri")
	pick = life.choose(key, spots, Vector2(176, 304), 12.0, "home_d", "", null)
	_assert(pick.is_empty() or str((pick["spot"] as Dictionary)["id"]) != "home_a", "npc life: tidak masuk rumah orang lain")
	for n: String in NpcLife.NEEDS:
		life.needs[n] = 0.0
	_assert(life.choose(key, spots, here, 12.0, "home_d", "", null).is_empty(), "npc life: tanpa kebutuhan → tetap di jadwal")

	# --- Pemesanan tempat ---
	var bench: Dictionary = NpcLifeSpotDatabase.find_spot("village", "bench_market")
	_assert(NpcLife.reserve(key, bench, 0, 101) and NpcLife.reserve(key, bench, 1, 102), "npc life: 2 kursi bisa dipesan")
	_assert(NpcLife.free_slot(key, bench) == -1 and not NpcLife.reserve(key, bench, 0, 103), "npc life: bangku penuh menolak pesanan baru")
	_assert(NpcLife.occupants(key, bench, 101) == 1, "npc life: hitung teman di benda yang sama")
	life.needs["social"] = 1.0
	life.needs["energy"] = 0.7
	pick = life.choose(key, spots, Vector2(704, 578), 12.0, "home_d", "", null)
	_assert(pick.is_empty() or str((pick["spot"] as Dictionary)["id"]) != "bench_market", "npc life: benda penuh tidak dipilih")
	NpcLife.release(key, bench, 101)
	_assert(NpcLife.free_slot(key, bench) == 0, "npc life: lepas pesanan mengosongkan slot")
	pick = life.choose(key, spots, Vector2(704, 578), 12.0, "home_d", "bench_market", null, ["bench_market"] as Array[String])
	_assert(pick.is_empty() or str((pick["spot"] as Dictionary)["id"]) != "bench_market", "npc life: bangku diduduki pemain dilewati")
	NpcLife.clear_all()

	# --- Hujan & rumah ---
	var home_d: Dictionary = NpcLifeSpotDatabase.find_spot("village", "home_d")
	var home_b: Dictionary = NpcLifeSpotDatabase.find_spot("village", "home_b")
	var sh: Dictionary = NpcLife.choose_shelter(key, spots, Vector2(343, 592), home_d, 320.0)
	_assert(str((sh.get("spot", {}) as Dictionary).get("id", "")) == "home_d", "npc life: hujan & rumah dekat → pulang")
	sh = NpcLife.choose_shelter(key, spots, Vector2(240, 520), NpcLifeSpotDatabase.find_spot("village", "home_smith"), 100.0)
	_assert(bool((sh.get("spot", {}) as Dictionary).get("shelter", false)), "npc life: hujan & rumah jauh → berteduh terdekat")
	_assert(str(NpcLife.resolve_home("village", "TetuaBram", Vector2.ZERO).get("id", "")) == "home_elder", "npc life: rumah override")
	_assert(str(NpcLife.resolve_home("village", "Lina", Vector2(343, 304)).get("id", "")) == "home_b", "npc life: rumah = pintu terdekat slot malam")
	_assert(NpcLifeSpotDatabase.is_open(NpcLifeSpotDatabase.find_spot("village", "stall"), 12.0) and not NpcLifeSpotDatabase.is_open(NpcLifeSpotDatabase.find_spot("village", "stall"), 22.0), "npc life: jam buka lapak")

	# --- Integrasi NpcActor di desa ---
	var gs: GameState = GameStateStore.ref
	var saved_hour: float = gs.world_hour if gs != null else 9.0
	if gs != null:
		gs.world_hour = 12.0
	var village: Node2D = (_load_res("res://maps/village.tscn") as PackedScene).instantiate() as Node2D
	root.add_child(village)
	var lina: NpcActor = village.get_node_or_null(^"YSorted/Lina") as NpcActor
	var darto: NpcActor = village.get_node_or_null(^"YSorted/PakDarto") as NpcActor
	var guard: NpcActor = village.get_node_or_null(^"YSorted/Penjaga") as NpcActor
	_assert(lina != null and lina._life != null, "npc life: Lina hidup di desa (spot tersedia)")
	_assert(guard != null and guard._life == null, "npc life: penjaga tetap patroli (tanpa kehidupan bebas)")
	if lina != null and lina._life != null and darto != null:
		lina._hour_offset = 0.0
		darto._hour_offset = 0.0
		_assert(str(lina._life_home.get("id", "")) == "home_b", "npc life: rumah Lina ditemukan")
		_assert(lina._life_mode_for(23.0) == "night" and lina._life_mode_for(3.0) == "night", "npc life: jam tidur")
		darto._cur_slot = NpcScheduleDatabase.get_slot_for_hour("PakDarto", 8.0)
		_assert(darto._life_mode_for(8.0) == "", "npc life: jam kerja (tani) tetap ikut jadwal")
		lina._cur_slot = NpcScheduleDatabase.get_slot_for_hour("Lina", 16.0)
		_assert(lina._life_mode_for(16.0) == "free", "npc life: slot santai = waktu bebas")
		lina._is_raining = true
		_assert(lina._life_mode_for(16.0) == "rain", "npc life: hujan mengambil alih")
		lina._is_raining = false

		# Malam: pulang → masuk rumah (hilang, tidak bertabrakan), lalu keluar lagi.
		lina._life_stop()
		lina._life_mode = "night"
		lina._life_pick("night", 23.0)
		_assert(lina._life_state == NpcActor.LifeState.GOING and str(lina._life_spot.get("id", "")) == "home_b", "npc life: malam → menuju rumah")
		lina.global_position = lina._life_target()
		lina._life_arrive(true)
		_assert(lina._life_state == NpcActor.LifeState.INSIDE and not lina.visible and lina.collision_layer == 0, "npc life: masuk rumah = tersembunyi & tanpa collision")
		_assert(lina.get_current_activity() == "Tidur di rumah", "npc life: aktivitas malam terbaca")
		lina._life_stop()
		_assert(lina.visible and lina.collision_layer == 8 and lina._life_state == NpcActor.LifeState.NONE, "npc life: keluar rumah memulihkan NPC")
		_assert(NpcLife.free_slot(lina._life_map_key, home_b) == 0, "npc life: keluar rumah melepas pesanan")

		# Bangku: duduk di kursi (collision mati, pemain tidak bisa ikut duduk), berdiri ke titik depan.
		var seat: SeatInteractable = village.get_node_or_null(^"YSorted/BenchMarket/SeatInteractable") as SeatInteractable
		lina._life_mode = "free"
		_assert(NpcLife.reserve(lina._life_map_key, bench, 0, lina.get_instance_id()), "npc life: Lina pesan bangku")
		lina._life_spot = bench
		lina._life_slot = 0
		lina._life_state = NpcActor.LifeState.GOING
		lina._life_arrive(false)
		_assert(lina._life_seated and lina._is_sitting_now() and lina.collision_layer == 0, "npc life: duduk di bangku")
		_assert(lina.global_position.distance_to(village.global_position + Vector2(697, 555)) < 0.5, "npc life: posisi duduk tepat di kursi")
		_assert(seat != null and seat.npc_seated_count() == 1, "npc life: bangku tahu ada NPC duduk")
		lina._life_stop()
		_assert(not lina._life_seated and lina.collision_layer == 8 and seat.npc_seated_count() == 0, "npc life: berdiri memulihkan collision & bangku")
		_assert(lina.global_position.distance_to(village.global_position + Vector2(697, 578)) < 0.5, "npc life: berdiri di titik depan bangku")

		# Bahaya saat duduk → berdiri dulu; jam kerja → kehidupan berhenti & kembali ke jadwal.
		darto._cur_slot = NpcScheduleDatabase.get_slot_for_hour("PakDarto", 8.0)
		darto._life_state = NpcActor.LifeState.NONE
		if gs != null:
			gs.world_hour = 8.0
		_assert(not darto._process_life(0.016), "npc life: jam kerja diserahkan ke jadwal")
		var other_key: String = lina._life_map_key
		NpcLife.reserve(other_key, bench, 1, lina.get_instance_id())
		lina._life_spot = bench
		lina._exit_tree()
		_assert(NpcLife.free_slot(other_key, bench) == 0, "npc life: NPC dibuang (wilayah di-unload) melepas pesanan")
		lina._life_spot = {}

		# Gerak lebih natural: kaki diperlambat sesuai kecepatan, gestur jarang, kerja diselingi istirahat.
		_assert(NpcActor.walk_anim_scale(34.0) < 0.7 and NpcActor.walk_anim_scale(34.0) >= NpcActor.WALK_ANIM_MIN_SCALE, "npc gerak: animasi kaki NPC pelan diperlambat (%.2f)" % NpcActor.walk_anim_scale(34.0))
		_assert(is_equal_approx(NpcActor.walk_anim_scale(92.0), 1.0), "npc gerak: kecepatan rancangan → animasi normal")
		_assert(darto._walk_speed >= 30.0, "npc gerak: kecepatan jalan NPC wajar (%.1f)" % darto._walk_speed)
		darto._work_active = true
		darto._work_timer = 0.0
		darto._run_timed_work("work_sell", "down", 0.016, Color.TRANSPARENT, Vector2.ZERO)
		_assert(not darto._work_active and darto._work_timer >= 6.0, "npc gerak: gestur menawarkan jarang (jeda %.1f dtk)" % darto._work_timer)
		darto._work_active = true
		darto._work_timer = 0.0
		darto._run_timed_work("work_forge", "down", 0.016, Color.TRANSPARENT, Vector2.ZERO)
		_assert(not darto._work_active and darto._work_timer >= 2.2 and darto._work_timer <= 4.5, "npc gerak: kerja berirama punya jeda wajar")
		darto._work_active = false
		darto._work_timer = 0.0
		darto._run_timed_work("work_sell", "down", 0.016, Color.TRANSPARENT, Vector2.ZERO)
		_assert(darto._work_active and darto._work_played, "npc gerak: gestur diputar sekali per jendela kerja")
		darto._work_active = false
		darto._work_timer = 5.0
		darto._run_timed_work("read", "down", 0.016, Color.TRANSPARENT, Vector2.ZERO)
		_assert(not darto._work_active and is_equal_approx(darto._work_timer, 5.0), "npc gerak: pose tahan (membaca) tidak dinyalakan-matikan")
		darto._on_break = false
		darto._work_break_in = 0.01
		_assert(darto._life_apply_work_break("", 0.02) == "free" and darto._on_break, "npc gerak: jam kerja diselingi istirahat")
		darto._break_left = 0.01
		_assert(darto._life_apply_work_break("", 0.02) == "" and not darto._on_break and darto._work_break_in > 0.0, "npc gerak: istirahat selesai → kembali kerja")
		_assert(darto._life_apply_work_break("night", 0.02) == "night", "npc gerak: istirahat tidak mengganggu jam tidur")
		darto._cur_slot = NpcScheduleDatabase.get_slot_for_hour("PakDarto", 8.0)
		darto._target_jitter = Vector2(20, 0)
		darto._shuffle_timer = 0.0
		_assert(darto._try_work_shuffle("sell", 0.016) and darto._target_jitter == Vector2.ZERO, "npc gerak: mondar-mandir kembali ke pos kerja")
		_assert(not darto._try_work_shuffle("farm", 0.016), "npc gerak: kerja berpindah-titik tidak ikut mondar-mandir")
		var dir_seen: Dictionary = {}
		darto._glance_timer = 0.0
		darto._glance_dir = ""
		for i: int in 40:
			dir_seen[darto._idle_glance("down", 0.6)] = true
		_assert(dir_seen.has("down") and dir_seen.size() >= 2, "npc gerak: diam sambil sesekali menoleh")

		# Desa Lumina ringkas: 6 NPC inti (1 orang per bangunan/peran) aktif dengan rig & jadwal.
		var core_npcs: Array[String] = ["TetuaBram", "Lina", "Penjaga", "BuSari", "PakDarto", "PakBesi"]
		for wn: String in core_npcs:
			var w: NpcActor = village.get_node_or_null(NodePath("YSorted/" + wn)) as NpcActor
			_assert(w != null and w._rig != null, "npc desa inti: %s ada & memakai rig" % wn)

		# Waypoints untuk pose non-patrol/non-farm (mis. water) tetap bergerak menelusuri rute.
		if gs != null:
			gs.world_hour = 16.0
		darto._life_stop()
		darto._on_break = false
		darto._work_break_in = 999.0
		darto._cur_slot = NpcScheduleDatabase.get_slot_for_hour("PakDarto", 16.0)
		darto._patrol_idx = 0
		darto._patrol_wait = 0.0
		darto.global_position = village.global_position + Vector2(592, 760)
		darto._last_pos = darto.global_position
		darto._process_schedule(0.05)
		_assert(darto._patrol_idx == 1, "npc gerak: pose water dengan waypoints melanjut ke titik berikutnya")

		# Petani kincir & ladang gandum (PakDarto) + pandai besi (PakBesi) memakai alat kerja nyata (NpcWorkActionFx)
		var besi_n: NpcActor = village.get_node_or_null(^"YSorted/PakBesi") as NpcActor
		_assert(darto._pixel_rig != null, "desa: PakDarto terpasang dengan PixelKitRig")
		_assert(besi_n != null and besi_n._pixel_rig != null, "desa: PakBesi terpasang dengan PixelKitRig")
		if besi_n != null:
			darto._hour_offset = 0.0
			besi_n._hour_offset = 0.0
			if gs != null:
				gs.world_hour = 8.5
			darto._life_stop()
			darto._cur_slot = NpcScheduleDatabase.get_slot_for_hour("PakDarto", 8.5)
			darto._sync_work_fx()
			_assert(darto._work_fx != null and darto._work_fx.tool_kind == &"hoe", "PakDarto pagi memegang cangkul (hoe) saat bertani")
			darto._cur_slot = NpcScheduleDatabase.get_slot_for_hour("PakDarto", 15.0)
			darto._sync_work_fx()
			_assert(darto._work_fx != null and darto._work_fx.tool_kind == &"watering_can", "PakDarto sore memegang gembor (watering_can) saat menyiram")
			besi_n._life_stop()
			besi_n._cur_slot = NpcScheduleDatabase.get_slot_for_hour("PakBesi", 10.0)
			besi_n._sync_work_fx()
			_assert(besi_n._work_fx != null and besi_n._work_fx.tool_kind == &"forge_hammer", "PakBesi memegang palu tempa (forge_hammer) saat menempa")
	village.free()

	# Ekspansi kehidupan NPC di kota & permukiman luar + stroll di peta besar.
	var kpasar_spots: Array = NpcLifeSpotDatabase.get_spots("kpasar")
	for n: String in NpcLife.NEEDS:
		life.needs[n] = 0.0
	life.needs["fun"] = 1.0
	var city_stroll_pick: Dictionary = life.choose("kpasar_test#1", kpasar_spots, Vector2(1240, 620), 22.0, "kpasar_home_ne", "", null)
	_assert(not city_stroll_pick.is_empty() and str((city_stroll_pick["spot"] as Dictionary).get("kind", "")) == "stroll", "npc life: stroll di ujung peta kota besar tetap bisa dipilih")
	var sample_city_npcs: Dictionary = {
		"res://maps/kgate.tscn": "WargaGerbang",
		"res://maps/kpasar.tscn": "WargaPasar",
		"res://maps/kakademi.tscn": "MuridAkademi2",
		"res://maps/kpermukiman.tscn": "WargaPermukiman",
		"res://maps/kbawah.tscn": "WargaBawah",
		"res://maps/meadow.tscn": "PakJoko",
		"res://maps/lake.tscn": "NenekRatih",
	}
	for mpath: String in sample_city_npcs:
		var m_inst: Node2D = (_load_res(mpath) as PackedScene).instantiate() as Node2D
		root.add_child(m_inst)
		var sample_npc: NpcActor = m_inst.get_node_or_null(NodePath("YSorted/" + str(sample_city_npcs[mpath]))) as NpcActor
		_assert(sample_npc != null and sample_npc._life != null, "npc life: %s di %s aktif hidup bebas" % [str(sample_city_npcs[mpath]), mpath.get_file()])
		root.remove_child(m_inst)
		m_inst.free()
	if gs != null:
		gs.world_hour = saved_hour
	NpcLife.clear_all()
	_sections_done += 1


## Bagian ke-16: validasi komponen PixelKitRig (3 skin, 8 arah, loop & non-loop), NatureProp, dan landmark dunia.
func _test_pixel_kit_rig_and_world_landmarks() -> void:
	var pkr_scene: PackedScene = _load_res("res://systems/player/pixel_kit_rig.tscn") as PackedScene
	_assert(pkr_scene != null, "pixel_kit_rig.tscn loadable")
	if pkr_scene != null:
		var pkr: PixelKitRig = pkr_scene.instantiate() as PixelKitRig
		root.add_child(pkr)
		for skin_id: String in [
			"pengelana_v7", "knight_v7_2", "mage_v7",
			"bandit2_v7", "brawler_hulking_v7",
			"brute_knight_v7", "smith_heavy_v7", "merchant_stout_v7",
			"farmer_v7", "noble_tall_v7", "ranger_v7", "villager_petite_v7",
		]:
			pkr.set_skin(skin_id)
			_assert(pkr._ready_ok and pkr._sprite.texture != null, "PixelKitRig loads skin %s" % skin_id)
		for dname: String in PixelKitRig.DIRS:
			pkr.face_dir(dname)
			_assert(pkr.current_dir == dname, "PixelKitRig switches to dir %s" % dname)
		for loop_act: String in ["idle", "walk", "run"]:
			pkr.play(loop_act)
			_assert(pkr.current_action == loop_act and pkr.is_action_looping(loop_act), "PixelKitRig plays looping action %s" % loop_act)
		var finished_box: Array[String] = []
		pkr.action_finished.connect(func(act: String) -> void: finished_box.append(act))
		pkr.play("chop")
		_assert(pkr.current_action == "chop" and not pkr.is_action_looping("chop"), "PixelKitRig starts non-looping chop")
		for _step: int in range(25):
			pkr._process(0.05)
		_assert(finished_box.has("chop") and pkr.current_action == "idle", "PixelKitRig finishes chop and returns to idle")
		root.remove_child(pkr)
		pkr.free()

	# Integrasi 33 skin PixelKitRig (Desa eksklusif, Kota eksklusif, Tempat Khusus & Tokoh Tunggal 1-ke-1 tanpa duplikat).
	var valid_pkr_skins: Array[String] = [
		"knight_v7_2", "mage_v7", "pengelana_v7",
		"bandit2_v7", "brawler_hulking_v7",
		"brute_knight_v7", "smith_heavy_v7", "merchant_stout_v7",
		"farmer_v7", "noble_tall_v7", "ranger_v7", "villager_petite_v7",
		"elder_bram_v7", "village_matron_v7", "village_folk_m_v7", "village_folk_f_v7", "village_guard_v7",
		"city_citizen_m_v7", "city_citizen_f_v7", "acad_student_m_v7", "acad_student_f_v7",
		"city_worker_v7", "city_smith_v7", "auctioneer_v7", "mercenary_capt_v7", "healer_sage_v7",
		"priest_light_v7", "archbishop_v7", "archivist_v7", "hermit_swamp_v7", "frost_warden_v7",
		"outlander_m_v7", "outlander_f_v7",
	]
	if pkr_scene != null:
		var pkr_p: PixelKitRig = pkr_scene.instantiate() as PixelKitRig
		root.add_child(pkr_p)
		for skin_id: String in valid_pkr_skins:
			pkr_p.set_skin(skin_id)
			_assert(pkr_p._ready_ok and pkr_p._sprite.texture != null, "PixelKitRig loads regional/unique skin %s" % skin_id)
			var sheet_tex: Texture2D = _load_res("res://assets/rig/%s/sheet.png" % skin_id) as Texture2D
			var portrait_tex: Texture2D = DialogueBox.portrait_from_sheet(sheet_tex, pkr_p.get_portrait_rect())
			_assert(portrait_tex != null, "DialogueBox portrait_from_sheet supports PixelKitRig %s" % skin_id)
		root.remove_child(pkr_p)
		pkr_p.free()
	var v_scene: PackedScene = _load_res("res://maps/village.tscn") as PackedScene
	if v_scene != null:
		var v_inst: Node2D = v_scene.instantiate() as Node2D
		root.add_child(v_inst)
		var seen_skins: Dictionary = {}
		var seen_builds: Dictionary = {}
		var ysorted_v: Node = v_inst.get_node_or_null(^"YSorted")
		if ysorted_v != null:
			for ch: Node in ysorted_v.get_children():
				if ch is NpcActor:
					var vn: NpcActor = ch as NpcActor
					_assert(vn._pixel_rig != null and vn.rig_skin in valid_pkr_skins, "NPC village %s pakai PixelKitRig (%s)" % [String(vn.name), vn.rig_skin])
					seen_skins[vn.rig_skin] = true
					if vn._pixel_rig != null:
						seen_builds[vn._pixel_rig.get_build_id()] = true
		_assert(seen_skins.size() >= 6, "village menampilkan beragam skin PixelKitRig khusus Desa (%d skin)" % seen_skins.size())
		_assert(seen_builds.has("hulking") and seen_builds.has("stout") and seen_builds.has("tall_slim") and seen_builds.has("petite"), "village memiliki variasi ukuran tubuh (hulking, stout, tall_slim, petite)")
		var sample_guard: NpcActor = v_inst.get_node_or_null(^"YSorted/Penjaga") as NpcActor
		if sample_guard != null and sample_guard._pixel_rig != null:
			sample_guard._face_vector(Vector2(1.0, 1.0), true)
			_assert(sample_guard._pixel_rig.current_dir == "SE" and sample_guard._pixel_rig.current_action == "walk", "NPC PixelKitRig mendukung gerak diagonal 8 arah")
		root.remove_child(v_inst)
		v_inst.free()

	# Cek distrik kbawah memiliki brawler_hulking_v7, healer_sage_v7, & city_worker_v7, serta audit ketat 0 kebocoran zona Desa/Kota & 0 duplikasi tokoh tunggal!
	var kb_scene: PackedScene = _load_res("res://maps/kbawah.tscn") as PackedScene
	if kb_scene != null:
		var kb_inst: Node2D = kb_scene.instantiate() as Node2D
		root.add_child(kb_inst)
		var kb_skins: Dictionary = {}
		var ysorted_kb: Node = kb_inst.get_node_or_null(^"YSorted")
		if ysorted_kb != null:
			for ch: Node in ysorted_kb.get_children():
				if ch is NpcActor:
					kb_skins[(ch as NpcActor).rig_skin] = true
		_assert(kb_skins.has("brawler_hulking_v7") and kb_skins.has("healer_sage_v7") and kb_skins.has("city_worker_v7"), "kbawah menampilkan brawler_hulking_v7, healer_sage_v7 & city_worker_v7")
		root.remove_child(kb_inst)
		kb_inst.free()

	var village_only_skins: Array[String] = [
		"elder_bram_v7", "villager_petite_v7", "smith_heavy_v7", "farmer_v7",
		"village_guard_v7", "village_matron_v7", "village_folk_m_v7", "village_folk_f_v7",
	]
	var city_only_skins: Array[String] = [
		"brute_knight_v7", "mercenary_capt_v7", "city_smith_v7", "auctioneer_v7",
		"mage_v7", "healer_sage_v7", "brawler_hulking_v7", "knight_v7_2",
		"acad_student_m_v7", "acad_student_f_v7", "noble_tall_v7", "merchant_stout_v7",
		"city_citizen_m_v7", "city_citizen_f_v7", "city_worker_v7",
	]
	var unique_singleton_skins: Array[String] = [
		"elder_bram_v7", "villager_petite_v7", "smith_heavy_v7", "farmer_v7", "village_guard_v7",
		"priest_light_v7", "archbishop_v7", "archivist_v7", "hermit_swamp_v7", "frost_warden_v7", "ranger_v7",
		"brute_knight_v7", "mercenary_capt_v7", "city_smith_v7", "auctioneer_v7", "mage_v7",
		"healer_sage_v7", "brawler_hulking_v7",
	]
	var village_maps: Array[String] = ["village", "inn", "linahome", "elderhome", "home"]
	var city_maps: Array[String] = ["kgate", "kpasar", "kpermukiman", "kakademi", "kbawah", "kinn"]
	var all_npc_scenes: Array[String] = [
		"res://maps/village.tscn", "res://maps/interiors/inn.tscn", "res://maps/interiors/linahome.tscn",
		"res://maps/kgate.tscn", "res://maps/kpasar.tscn", "res://maps/kpermukiman.tscn",
		"res://maps/kakademi.tscn", "res://maps/kbawah.tscn", "res://maps/interiors/kinn.tscn",
		"res://maps/interiors/temple.tscn", "res://maps/interiors/cathedral_hall.tscn", "res://maps/interiors/arsip.tscn",
		"res://maps/forest.tscn", "res://maps/deepwood.tscn", "res://maps/swamp.tscn", "res://maps/snow.tscn",
		"res://maps/lake.tscn", "res://maps/meadow.tscn", "res://maps/river.tscn", "res://maps/road.tscn",
	]
	var skin_usage_counts: Dictionary = {}
	for sc_path: String in all_npc_scenes:
		var sc_pk: PackedScene = _load_res(sc_path) as PackedScene
		if sc_pk == null:
			continue
		var sc_inst: Node = sc_pk.instantiate()
		root.add_child(sc_inst)
		var m_base: String = sc_path.get_file().get_basename()
		var ys_n: Node = sc_inst.get_node_or_null(^"YSorted")
		if ys_n != null:
			for ch_n: Node in ys_n.get_children():
				if ch_n is NpcActor:
					var na: NpcActor = ch_n as NpcActor
					var sk: String = na.rig_skin
					skin_usage_counts[sk] = int(skin_usage_counts.get(sk, 0)) + 1
					if sk in village_only_skins:
						_assert(m_base in village_maps, "Skin Desa %s tidak boleh bocor ke %s (%s)" % [sk, m_base, String(na.name)])
					if sk in city_only_skins:
						_assert(m_base in city_maps, "Skin Kota %s tidak boleh bocor ke %s (%s)" % [sk, m_base, String(na.name)])
		root.remove_child(sc_inst)
		sc_inst.free()
	for u_sk: String in unique_singleton_skins:
		var cnt: int = int(skin_usage_counts.get(u_sk, 0))
		_assert(cnt == 1, "Skin tokoh tunggal/khusus %s wajib muncul tepat 1 kali (ditemukan %d)" % [u_sk, cnt])

	var enemy_scene: PackedScene = _load_res("res://systems/enemies/enemy_base.tscn") as PackedScene
	var cap_data: EnemyData = _load_res("res://data/enemies/slaver_captain.tres") as EnemyData
	if enemy_scene != null and cap_data != null:
		var prev_boss_flag: bool = bool(GameStateStore.ref.get_flag(&"boss_slaver_captain", false))
		GameStateStore.ref.set_flag(&"boss_slaver_captain", false)
		var cap_inst: EnemyBase = enemy_scene.instantiate() as EnemyBase
		cap_inst.data = cap_data
		root.add_child(cap_inst)
		_assert(cap_inst._pixel_rig != null and cap_inst._pixel_rig.skin == "bandit2_v7", "slaver_captain memakai PixelKitRig bandit2_v7")
		_assert(cap_inst._pixel_rig != null and cap_inst._pixel_rig.get_build_id() == "hulking", "slaver_captain berproporsi hulking")
		cap_inst.face_toward(Vector2(-1.0, 1.0))
		cap_inst.play_anim(&"atk")
		_assert(cap_inst._pixel_rig != null and cap_inst._pixel_rig.current_dir == "SW" and cap_inst._pixel_rig.current_action == "jab", "slaver_captain mendukung arah & serangan PixelKitRig")
		root.remove_child(cap_inst)
		cap_inst.free()
		GameStateStore.ref.set_flag(&"boss_slaver_captain", prev_boss_flag)

	for solid_kind: String in ["rock_moss_big", "rock_snow", "rock_big"]:
		var np_solid: NatureProp = NatureProp.new()
		np_solid.prop_kind = solid_kind
		root.add_child(np_solid)
		_assert(np_solid.get_node_or_null("Sprite") != null and np_solid.get_node_or_null("Col") != null and np_solid.collision_layer == 1, "NatureProp %s builds solid collision" % solid_kind)
		root.remove_child(np_solid)
		np_solid.free()

	for pass_kind: String in ["bush_snow", "rock_river", "pebbles"]:
		var np_pass: NatureProp = NatureProp.new()
		np_pass.prop_kind = pass_kind
		root.add_child(np_pass)
		_assert(np_pass.get_node_or_null("Sprite") != null and np_pass.get_node_or_null("Col") == null and np_pass.collision_layer == 0, "NatureProp %s stays walkable without solid Col" % pass_kind)
		root.remove_child(np_pass)
		np_pass.free()

	var river_ps: PackedScene = _load_res("res://maps/river.tscn") as PackedScene
	if river_ps != null:
		var rv: Node2D = river_ps.instantiate() as Node2D
		for lm: String in ["RiverBenchWest", "RiverOldWell", "RiverStarPond", "RiverBenchEast"]:
			_assert(rv.get_node_or_null(NodePath("YSorted/" + lm)) != null, "river.tscn contains landmark %s" % lm)
		var rv_def: Marker2D = rv.get_node_or_null(^"SpawnPoints/Default") as Marker2D
		var expected_rv_spawn: Vector2 = WorldLayout.REGIONS[&"river"]["spawn_default"] as Vector2
		_assert(rv_def != null and rv_def.position.is_equal_approx(expected_rv_spawn), "river.tscn SpawnPoints/Default matches WorldLayout.spawn_default")
		rv.free()

	var snow_ps: PackedScene = _load_res("res://maps/snow.tscn") as PackedScene
	if snow_ps != null:
		var sn: Node2D = snow_ps.instantiate() as Node2D
		for lm_s: String in ["SnowBenchRest", "SnowLampClimb", "OwlSnow1"]:
			_assert(sn.get_node_or_null(NodePath("YSorted/" + lm_s)) != null, "snow.tscn contains landmark %s" % lm_s)
		sn.free()

	# Deteksi permukaan bioma Player & sintesis audio langkah baru (snow, wood, swamp)
	_assert(Player.classify_terrain_atlas(Vector2i(0, 0)) == &"grass", "classify_terrain_atlas grass")
	_assert(Player.classify_terrain_atlas(Vector2i(5, 0)) == &"dirt", "classify_terrain_atlas dirt")
	_assert(Player.classify_terrain_atlas(Vector2i(9, 0)) == &"sand", "classify_terrain_atlas sand")
	_assert(Player.classify_terrain_atlas(Vector2i(13, 0)) == &"water" and Player.classify_terrain_atlas(Vector2i(14, 1)) == &"water", "classify_terrain_atlas water")
	_assert(Player.classify_terrain_atlas(Vector2i(1, 1)) == &"stone" and Player.classify_terrain_atlas(Vector2i(2, 9)) == &"stone", "classify_terrain_atlas stone")
	_assert(Player.classify_terrain_atlas(Vector2i(5, 1)) == &"snow", "classify_terrain_atlas snow")
	_assert(Player.classify_terrain_atlas(Vector2i(9, 1)) == &"swamp", "classify_terrain_atlas swamp")

	var probe_player: Player = Player.new()
	if river_ps != null:
		var rv_s: Node2D = river_ps.instantiate() as Node2D
		_assert(probe_player.detect_surface_at(Vector2(1288.0, 632.0), rv_s) == &"wood", "Player detects wood over horizontal Bridge_0 in river.tscn")
		rv_s.free()
	if snow_ps != null:
		var sn_s: Node2D = snow_ps.instantiate() as Node2D
		_assert(probe_player.detect_surface_at(Vector2(640.0, 1080.0), sn_s) == &"snow", "Player detects snow in snow.tscn")
		sn_s.free()
	var kpasar_ps: PackedScene = _load_res("res://maps/kpasar.tscn") as PackedScene
	if kpasar_ps != null:
		var kp_s: Node2D = kpasar_ps.instantiate() as Node2D
		_assert(probe_player.detect_surface_at(Vector2(800.0, 730.0), kp_s) == &"stone", "Player detects stone in kpasar.tscn")
		kp_s.free()
	var kakad_ps: PackedScene = _load_res("res://maps/kakademi.tscn") as PackedScene
	if kakad_ps != null:
		var ka_s: Node2D = kakad_ps.instantiate() as Node2D
		ka_s.set_meta("region_id", "kakademi")
		_assert(probe_player.detect_surface_at(Vector2(704.0, 880.0), ka_s) == &"stone", "Player detects stone on Academy paving")
		ka_s.free()
	probe_player.free()

	var au_s: AudioService = AudioService.ref
	if au_s != null:
		for step_s: StringName in [&"snow", &"wood", &"swamp"]:
			_assert(au_s._sfx_bank.has(StringName("step_%s" % step_s)), "SFX bank contains step_%s" % step_s)
			var wav_s: AudioStreamWAV = au_s._synth_footstep(step_s)
			_assert(wav_s != null and not wav_s.data.is_empty(), "_synth_footstep generates PCM for %s" % step_s)

	# Kompas misi aktif & info layanan wilayah Peta Benua
	_assert(QuestDatabase.target_regions_for_quest(&"q_forest_bandits") == [&"deepwood"], "q_forest_bandits targets deepwood")
	_assert(QuestDatabase.target_regions_for_quest(&"q_stone_cave") == [&"cave"], "q_stone_cave targets cave")
	_assert(QuestDatabase.target_regions_for_quest(&"q_swamp_shadow") == [&"swamp"], "q_swamp_shadow targets swamp")
	_assert(QuestDatabase.target_regions_for_quest(&"q_frozen_peak") == [&"snow"], "q_frozen_peak targets snow")
	_assert(QuestDatabase.target_regions_for_quest(&"q_city_lumina") == [&"kgate", &"kpasar"], "q_city_lumina targets kgate & kpasar")
	_assert(QuestDatabase.target_regions_for_quest(&"sq_bandit_hutan") == [&"deepwood"], "sq_bandit_hutan targets deepwood")
	var dyn_skills: Array[StringName] = QuestDatabase.target_regions_for_quest(&"sq_master_skills", {"learned_skills": [&"venom", &"nova"]})
	_assert(dyn_skills == [&"kbawah", &"kakademi"], "sq_master_skills filters out already learned teacher regions")
	_assert(QuestDatabase.active_quest_for({}, [], 2).is_empty(), "active_quest_for suppressed during intro stages 1..3")
	var aq0: Dictionary = QuestDatabase.active_quest_for({"flags": {}}, [], 0)
	_assert(aq0.get("id", &"") == &"q_forest_bandits", "initial active quest is q_forest_bandits")
	_assert(WorldLayout.services_for(&"village").contains("Penginapan"), "village services tag present")

	var gs_wm: GameStateStore = GameStateStore.ref
	var wm_ps: PackedScene = _load_res("res://ui/world_map.tscn") as PackedScene
	if gs_wm != null and wm_ps != null:
		gs_wm.reset()
		gs_wm.story_stage = 0
		var wm_i: WorldMapMenu = wm_ps.instantiate() as WorldMapMenu
		root.add_child(wm_i)
		wm_i._on_region_selected(&"village")
		_assert(wm_i.info_label.text.contains("Penginapan"), "WorldMap footer shows village services")
		wm_i._on_region_selected(&"deepwood")
		_assert(wm_i.info_label.text.contains("* Misi:"), "WorldMap footer highlights active quest target region")
		root.remove_child(wm_i)
		wm_i.free()
		gs_wm.reset()

	# --- Tes Peningkatan: Atlas Packed <1024px, Variasi 6 Senjata & Zirah, Telegraph Bos, NPC Tint, Cahaya Kota, Minigame Pancing & Wayfinder ---
	for pkr_skin_chk: String in valid_pkr_skins:
		var sh_chk: Texture2D = _load_res("res://assets/rig/%s/sheet.png" % pkr_skin_chk) as Texture2D
		_assert(sh_chk != null and sh_chk.get_width() <= 1024 and sh_chk.get_height() <= 1024, "PixelKitRig %s sheet.png <= 1024px (safe for mobile GL)" % pkr_skin_chk)
		var cm_path_chk: String = "res://assets/rig/%s/combat.png" % pkr_skin_chk
		if ResourceLoader.exists(cm_path_chk):
			var cm_chk: Texture2D = _load_res(cm_path_chk) as Texture2D
			_assert(cm_chk != null and cm_chk.get_width() <= 1024 and cm_chk.get_height() <= 1024, "PixelKitRig %s combat.png <= 1024px (safe for mobile GL)" % pkr_skin_chk)

	var rig_ps_chk: PackedScene = _load_res("res://systems/player/player_rig.tscn") as PackedScene
	if rig_ps_chk != null:
		var rig_chk: Node2D = rig_ps_chk.instantiate() as Node2D
		rig_chk.set("controlled", false)
		root.add_child(rig_chk)
		for wname_chk: String in ["starter_sword", "iron_sword", "steel_sword", "crystal_sword", "iron_spear", "battle_axe"]:
			rig_chk.call("set_weapon", wname_chk)
			var wnode: RigWeapon = rig_chk.get("_weapon_node") as RigWeapon
			_assert(wnode != null and wnode.texture != null, "player_rig equips unique weapon %s" % wname_chk)
		rig_chk.call("set_weapon", "iron_spear")
		var spear_anim: String = str(rig_chk.call("get_punch_anim_for_dir", "west", 0))
		_assert(spear_anim == "thrust_side", "iron_spear uses thrust_side animation")
		for aname_chk: String in ["leather_vest", "iron_chainmail", "stone_armor", "cloth_tunic"]:
			rig_chk.call("set_armor", aname_chk)
			var torso_spr: Sprite2D = rig_chk.get("torso") as Sprite2D
			_assert(torso_spr != null and torso_spr.texture != null, "player_rig switches torso armor %s" % aname_chk)
		root.remove_child(rig_chk)
		rig_chk.free()

	if enemy_scene != null and cap_data != null:
		var prev_bf2: bool = bool(GameStateStore.ref.get_flag(&"boss_slaver_captain", false))
		GameStateStore.ref.set_flag(&"boss_slaver_captain", false)
		var cap_w: EnemyBase = enemy_scene.instantiate() as EnemyBase
		cap_w.data = cap_data
		root.add_child(cap_w)
		cap_w.play_anim(&"wind")
		if cap_w._pixel_rig != null:
			cap_w._pixel_rig._process(0.5)
		_assert(cap_w._pixel_rig != null and cap_w._pixel_rig._frozen and cap_w._pixel_rig.current_action == "jab" and cap_w._pixel_rig.current_frame >= 2, "slaver_captain holds jab windup telegraph frame")
		cap_w.play_anim(&"atk")
		_assert(cap_w._pixel_rig != null and not cap_w._pixel_rig._frozen and cap_w._pixel_rig.current_action == "jab", "slaver_captain releases from windup into jab")
		root.remove_child(cap_w)
		cap_w.free()
		GameStateStore.ref.set_flag(&"boss_slaver_captain", prev_bf2)

	_assert(NightLightFx.is_lit_building_path("res://maps/buildings/cathedral.tscn"), "NightLightFx lights Cathedral")
	_assert(NightLightFx.is_lit_building_path("res://maps/buildings/balai_dewan.tscn"), "NightLightFx lights Balai Dewan")
	_assert(NightLightFx.is_lit_building_path("res://maps/buildings/city_service_bakery.tscn"), "NightLightFx lights City Bakery")

	var fish_spot: FishingSpot = FishingSpot.new()
	root.add_child(fish_spot)
	if gs_wm != null:
		gs_wm.reset()
		fish_spot.start_cast(null)
		_assert(fish_spot.is_fishing_active() and fish_spot.prompt_key == "prompt_reel", "FishingSpot enters timing bar cast mode")
		var center_f: float = fish_spot._sweet_center
		var miss_res: int = fish_spot.resolve_reel_at(fmod(center_f + 0.48, 1.0))
		_assert(miss_res == 0, "FishingSpot misses outside green zone in normal mode")
		var perf_res: int = fish_spot.resolve_reel_at(center_f)
		_assert(perf_res == 2 and int(gs_wm.inventory.get("fish", 0)) == 2, "FishingSpot gold zone awards 2 fish")
		gs_wm.reset()
	root.remove_child(fish_spot)
	fish_spot.free()

	var hud_ps: PackedScene = _load_res("res://ui/hud.tscn") as PackedScene
	if hud_ps != null and gs_wm != null:
		gs_wm.reset()
		gs_wm.story_stage = 0
		var hud_chk: HudOverlay = hud_ps.instantiate() as HudOverlay
		root.add_child(hud_chk)
		var wf_info: Dictionary = hud_chk.compute_quest_wayfinder_for(Vector2(3512.0, 3428.0))
		_assert(not wf_info.is_empty() and str(wf_info.get("label", "")) == "Hutan Dalam", "HudOverlay wayfinder points from village to Hutan Dalam")
		gs_wm.toggle_quest_compass()
		_assert(hud_chk.compute_quest_wayfinder_for(Vector2(3512.0, 3428.0)).is_empty(), "HudOverlay wayfinder respects quest_compass toggle")
		root.remove_child(hud_chk)
		hud_chk.free()
		gs_wm.reset()

	_sections_done += 1


func _test_story_and_lore_integrity() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	var errs: Array[String] = StoryDatabase.validate_integrity()
	_assert(errs.is_empty(), "StoryDatabase canonical integrity 0 errors")
	_assert(StoryDatabase.STAGES.size() == 19 and StoryDatabase.LORE_ENTRIES.size() == 11, "StoryDatabase defines 19 stages and 11 lore entries")
	_assert(tr("sign_village_1").contains("Timur: Padang Angin") and tr("sign_village_1").contains("Selatan: Hutan Lumina"), "Village signpost directions align with WorldLayout")
	_assert(tr("sq_bandit_hutan_desc").contains("Ratu Jamur"), "sq_bandit_hutan_desc aligns with Ratu Jamur")
	_assert(AudioService.ref != null and AudioService.ref.has_method(&"play_bgm_id") and AudioService.ref._sfx_bank.has(&"pickup"), "AudioService supports story BGM/SFX")
	if gs != null and sv != null:
		var tdir: String = "user://test_saves_story_reg"
		sv.delete_slot(88, tdir)
		gs.reset()
		gs.player_name = "Damar"
		gs.set_story_stage(16)
		gs.flags["ch4_bram_choice"] = "gentle"
		_assert(sv.save_slot(88, tdir), "story save_slot succeeds")
		gs.reset()
		_assert(gs.story_stage == 0 and gs.player_name == "Arka", "reset restores default story_stage and player_name")
		_assert(sv.load_slot(88, tdir), "story load_slot succeeds")
		_assert(gs.story_stage == 16 and gs.player_name == "Damar" and str(gs.flags.get("ch4_bram_choice", "")) == "gentle", "story state persists cleanly across save/load")
		sv.delete_slot(88, tdir)
		gs.reset()
	_sections_done += 1



func _test_jalur_a_cozy_life() -> void:
	var gs: GameStateStore = GameStateStore.ref
	# 1. CookingDatabase & meal buff multipliers
	_assert(CookingDatabase.MEALS.size() == 4, "CookingDatabase defines 4 cozy recipes")
	var tea: Dictionary = CookingDatabase.get_meal(&"camp_tea")
	var fish_meal: Dictionary = CookingDatabase.get_meal(&"honey_fish")
	var stew: Dictionary = CookingDatabase.get_meal(&"hearty_stew")
	var broth: Dictionary = CookingDatabase.get_meal(&"lake_broth")
	_assert(not tea.is_empty() and CookingDatabase.can_cook({}, tea), "camp_tea is always free to cook")
	_assert(not CookingDatabase.can_cook({}, fish_meal), "honey_fish requires fish + honey")
	var test_inv: Dictionary = {"fish": 1, "honey": 1}
	_assert(CookingDatabase.can_cook(test_inv, fish_meal), "honey_fish cookable when ingredients exist")
	_assert(CookingDatabase.consume_ingredients(test_inv, fish_meal) and test_inv.is_empty(), "consume_ingredients deducts cleanly")
	_assert(CookingDatabase.format_timer(185.0) == "3:05", "CookingDatabase.format_timer formats M:SS")

	if gs != null:
		gs.reset()
		var base_atk: int = gs.total_attack()
		var base_def: int = gs.total_defense()
		gs.hp = 40
		gs.apply_meal_buff(&"honey_fish")
		_assert(gs.active_meal_id == &"honey_fish" and gs.meal_buff_timer == 240.0, "apply_meal_buff sets active meal & timer")
		_assert(is_equal_approx(gs.meal_speed_mult(), 1.15) and is_equal_approx(gs.meal_stamina_regen_mult(), 1.30), "honey_fish grants speed & stamina regen buffs")
		_assert(gs.hp == 85, "honey_fish restores +45 HP")
		gs.apply_meal_buff(&"hearty_stew")
		_assert(gs.total_attack() == base_atk + 3 and gs.total_defense() == base_def + 2, "hearty_stew adds attack & defense bonus")
		gs.apply_meal_buff(&"lake_broth")
		_assert(is_equal_approx(gs.meal_fish_focus_mult(), 1.45), "lake_broth widens fishing focus zone")
		gs.reset()
		_assert(gs.active_meal_id == &"" and gs.meal_buff_timer == 0.0 and is_equal_approx(gs.meal_speed_mult(), 1.0), "reset clears active meal buff")

	# 2. Malam Hangat di Penginapan hours
	_assert(InnEveningGathering.is_gathering_hour(19.5) and InnEveningGathering.is_gathering_hour(23.0) and InnEveningGathering.is_gathering_hour(2.0), "InnEveningGathering active 19:00-04:30")
	_assert(not InnEveningGathering.is_gathering_hour(10.0) and not InnEveningGathering.is_gathering_hour(17.5), "InnEveningGathering inactive during day")

	# 3. AudioService organic ambience routing & cozy SFX
	if AudioService.ref != null and gs != null:
		_assert(AudioService.ref._sfx_bank.has(&"pet_happy") and AudioService.ref._sfx_bank.has(&"cook_sizzle"), "AudioService has pet_happy and cook_sizzle SFX")
		gs.reset()
		gs.is_indoor = true
		gs.is_dark_cave = false
		gs.current_map = "res://maps/interiors/home.tscn"
		_assert(AudioService.ref._ambience_id_for_world() == &"indoor_hearth", "home interior uses indoor_hearth ambience")
		gs.is_indoor = false
		gs.current_map = "res://maps/village.tscn"
		gs.world_hour = 21.5
		_assert(AudioService.ref._ambience_id_for_world() == &"night", "outdoor night uses night cricket ambience")
		var wav_ir: AudioStreamWAV = AudioService.ref._synth_ambience(&"indoor_rain")
		_assert(wav_ir != null and wav_ir.data.size() > 1000, "indoor_rain procedural ambience synthesizes cleanly")
		gs.reset()

	# 4. Paired NPC banter & AmbientAnimal petting
	var npc_ps: PackedScene = _load_res("res://systems/npc/npc.tscn") as PackedScene
	if npc_ps != null:
		var na: NpcActor = npc_ps.instantiate() as NpcActor
		var nb: NpcActor = npc_ps.instantiate() as NpcActor
		na.is_tavern_guest = true
		nb.is_tavern_guest = true
		var pair: Dictionary = na._pick_social_banter_pair(nb)
		_assert(not str(pair.get("ask", "")).is_empty() and not str(pair.get("reply", "")).is_empty(), "paired tavern banter produces ask & reply")
		na.free()
		nb.free()

	var an_ps: PackedScene = _load_res("res://systems/world/ambient_animal.tscn") as PackedScene
	if an_ps != null and gs != null:
		gs.reset()
		gs.stamina = 100.0
		var an: AmbientAnimal = an_ps.instantiate() as AmbientAnimal
		an.species = "rabbit"
		root.add_child(an)
		_assert(an.get_node_or_null("PetInteractable") != null, "AmbientAnimal builds PetInteractable")
		an.pet_animal(null)
		_assert(gs.stamina > 100.0, "Petting AmbientAnimal restores cozy stamina")
		root.remove_child(an)
		an.free()
		gs.reset()

	_sections_done += 1


func _test_jalur_b_exploration_and_cave() -> void:
	var gs: GameStateStore = GameStateStore.ref
	# 1. DestructibleProp (pot, crate, bush) smash + idempotency + micro-drops
	if gs != null:
		gs.reset()
		var gold0: int = gs.gold
		var dp_pot: DestructibleProp = DestructibleProp.new()
		dp_pot.configure("pot", false)
		root.add_child(dp_pot)
		_assert(dp_pot.get_node_or_null("Hurtbox") != null and dp_pot.get_node_or_null("SolidBody") != null, "DestructibleProp pot creates Hurtbox and SolidBody")
		var res_gold: StringName = dp_pot.break_prop(0.10)
		_assert(res_gold == &"gold" and gs.gold > gold0 and dp_pot.is_broken(), "DestructibleProp pot drops gold and marks broken")
		_assert(dp_pot.break_prop(0.10) == &"none", "DestructibleProp break is idempotent")
		root.remove_child(dp_pot)
		dp_pot.free()

		var dp_bush: DestructibleProp = DestructibleProp.new()
		dp_bush.configure("bush", false)
		root.add_child(dp_bush)
		_assert(dp_bush.get_node_or_null("SolidBody") == null, "DestructibleProp bush does not block walking")
		var honey0: int = InventoryLogic.count_item(gs.inventory, &"honey")
		var res_item: StringName = dp_bush.break_prop(0.72)
		_assert(res_item == &"item" and InventoryLogic.count_item(gs.inventory, &"honey") == honey0 + 1, "DestructibleProp bush can drop honey")
		root.remove_child(dp_bush)
		dp_bush.free()

		# 2. FishingSpot rare curio catches (bottle, ancient_coin, water_shard)
		var fspot: FishingSpot = FishingSpot.new()
		root.add_child(fspot)
		var exp0: int = gs.exp
		var c_bottle: StringName = fspot.roll_curio_bonus(true, 0.02)
		_assert(c_bottle == &"bottle" and bool(gs.flags.get("curio_bottle_1", false)) and gs.exp > exp0, "FishingSpot curio bottle unlocks lore flag & grants EXP")
		var g_before: int = gs.gold
		var c_coin: StringName = fspot.roll_curio_bonus(true, 0.14)
		_assert(c_coin == &"ancient_coin" and gs.gold == g_before + 18, "FishingSpot curio ancient_coin grants +18 G")
		var sh_before: int = InventoryLogic.count_item(gs.inventory, &"shard")
		var c_shard: StringName = fspot.roll_curio_bonus(true, 0.21)
		_assert(c_shard == &"water_shard" and InventoryLogic.count_item(gs.inventory, &"shard") == sh_before + 1, "FishingSpot curio water_shard grants +1 shard")
		_assert(fspot.roll_curio_bonus(false, 0.50) == &"none", "FishingSpot high roll returns no curio")
		root.remove_child(fspot)
		fspot.free()

		# 3. WorldSecretsSpawner runestones & ReadableProp discovery EXP
		gs.reset()
		var dummy_chunk: Node2D = Node2D.new()
		var dummy_ys: Node2D = Node2D.new()
		dummy_ys.name = "YSorted"
		dummy_chunk.add_child(dummy_ys)
		root.add_child(dummy_chunk)
		WorldSecretsSpawner.attach_to_region(dummy_chunk, &"meadow")
		var stone: Node = dummy_ys.get_node_or_null("AncientRunestone_runestone_meadow")
		_assert(stone != null, "WorldSecretsSpawner places meadow AncientRunestone")
		if stone != null:
			var rp: ReadableProp = stone.get_node_or_null("ReadableProp") as ReadableProp
			_assert(rp != null and rp.prompt_key == "prompt_read_runestone", "Runestone ReadableProp uses prompt_read_runestone")
			if rp != null:
				var exp_before: int = gs.exp
				rp._on_interacted(null)
				_assert(bool(gs.flags.get("runestone_meadow_read", false)) and gs.exp == exp_before + 15, "First runestone read sets flag and grants +15 EXP")
				rp._on_interacted(null)
				_assert(gs.exp == exp_before + 15, "Second runestone read does not re-grant EXP")
		root.remove_child(dummy_chunk)
		dummy_chunk.free()

		# 4. CaveAtmosphereFx & AudioService break SFX
		_assert(CaveAtmosphereFx.CRYSTAL_CLUSTERS.size() == 7 and CaveAtmosphereFx.DRIP_PUDDLES.size() == 5 and CaveAtmosphereFx.CAVE_DESTRUCTIBLES.size() == 6, "CaveAtmosphereFx defines crystal clusters, drip puddles, and cave destructibles")
		if AudioService.ref != null:
			_assert(AudioService.ref._sfx_bank.has(&"pot_break") and AudioService.ref._sfx_bank.has(&"bush_cut"), "AudioService includes pot_break and bush_cut SFX")
		gs.reset()

	_sections_done += 1


func _test_wave2_features() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref

	# 1. Kostum Tunik Merah mc2, animasi cast_*, & VFX 5 jurus
	var tunic_tex: Texture2D = _load_res("res://assets/char_parts_armor_tunic_red.png") as Texture2D
	_assert(tunic_tex != null and tunic_tex.get_width() == 160 and tunic_tex.get_height() == 192, "char_parts_armor_tunic_red.png exists with 160x192 size")
	var rig_ps: PackedScene = _load_res("res://systems/player/player_rig.tscn") as PackedScene
	if rig_ps != null:
		var rig_inst: Node2D = rig_ps.instantiate() as Node2D
		rig_inst.set("controlled", false)
		root.add_child(rig_inst)
		var ap: AnimationPlayer = rig_inst.get_node_or_null(^"AnimationPlayer") as AnimationPlayer
		_assert(ap != null and ap.has_animation(&"cast") and ap.has_animation(&"cast_front") and ap.has_animation(&"cast_back") and ap.has_animation(&"cast_up"), "player_rig contains directional cast animations")
		rig_inst.call("set_armor", "tunic_red")
		var torso_s: Sprite2D = rig_inst.get("torso") as Sprite2D
		_assert(torso_s != null and torso_s.texture == tunic_tex, "player_rig applies tunic_red torso texture")
		root.remove_child(rig_inst)
		rig_inst.free()

	var pl_ps: PackedScene = _load_res("res://systems/player/player.tscn") as PackedScene
	if pl_ps != null and gs != null:
		gs.reset()
		var pl_i: Player = pl_ps.instantiate() as Player
		root.add_child(pl_i)
		_assert(pl_i._rig_armor_for_equipped() == "", "mc2_slave with cloth_tunic uses default slave tunic")
		gs.skin_id = &"mc2"
		_assert(pl_i._rig_armor_for_equipped() == "tunic_red", "mc2 with cloth_tunic uses tunic_red")
		root.remove_child(pl_i)
		pl_i.free()
		gs.reset()

	var vfx_box: Node2D = Node2D.new()
	root.add_child(vfx_box)
	for sk_vfx: StringName in [&"fire", &"venom", &"nova", &"heal", &"holy"]:
		var before_c: int = vfx_box.get_child_count()
		SlashVfx.spawn_skill_vfx(vfx_box, Vector2.ZERO, sk_vfx, 48.0, Color.WHITE)
		_assert(vfx_box.get_child_count() > before_c, "SlashVfx.spawn_skill_vfx spawns node for %s" % sk_vfx)
	root.remove_child(vfx_box)
	vfx_box.free()

	# 2. Sprite asli Kryos & pola serangan khas bos
	var kryos_res: EnemyData = _load_res("res://data/enemies/kryos.tres") as EnemyData
	_assert(kryos_res != null and kryos_res.frame_size == Vector2i(92, 74) and kryos_res.projectile_kind == &"ice_shard", "kryos.tres uses 92x74 custom sprite and ice_shard")
	if kryos_res != null:
		_assert(kryos_res.sprite_sheet != null and kryos_res.sprite_sheet.resource_path.ends_with("esh_kryos.png"), "kryos.tres points to esh_kryos.png")
	var en_ps: PackedScene = _load_res("res://systems/enemies/enemy_base.tscn") as PackedScene
	if en_ps != null and kryos_res != null and gs != null:
		gs.reset()
		var arena_box: Node2D = Node2D.new()
		root.add_child(arena_box)
		var kr: EnemyBase = en_ps.instantiate() as EnemyBase
		kr.data = kryos_res
		arena_box.add_child(kr)
		kr.spawn_boss_telegraph(0.2)
		_assert(arena_box.get_node_or_null("BossTelegraph") != null, "Boss Kryos spawns ground BossTelegraph")
		kr.fire_ranged_projectile()
		var p1_cnt: int = 0
		for ch_a: Node in arena_box.get_children():
			if ch_a is Projectile:
				p1_cnt += 1
		_assert(p1_cnt == 3, "Kryos Phase 1 fires 3-shard fan")
		for ch_b: Node in arena_box.get_children():
			if ch_b is Projectile:
				ch_b.free()
		kr.phase2 = true
		kr.fire_ranged_projectile()
		var p2_cnt: int = 0
		for ch_c: Node in arena_box.get_children():
			if ch_c is Projectile:
				p2_cnt += 1
		_assert(p2_cnt == 5, "Kryos Phase 2 fires 5-shard fan")
		var gk_res: EnemyData = _load_res("res://data/enemies/golemk.tres") as EnemyData
		if gk_res != null:
			for ch_d: Node in arena_box.get_children():
				if ch_d is Projectile:
					ch_d.free()
			var gk: EnemyBase = en_ps.instantiate() as EnemyBase
			gk.data = gk_res
			gk.phase2 = true
			arena_box.add_child(gk)
			gk.trigger_melee_boss_special(false)
			var rock_cnt: int = 0
			for ch_e: Node in arena_box.get_children():
				if ch_e is Projectile and (ch_e as Projectile).kind == &"rock":
					rock_cnt += 1
			_assert(rock_cnt == 4, "Golem Raja Phase 2 slam spawns 4 radial rock projectiles")
		root.remove_child(arena_box)
		arena_box.free()

	# 3. Balai Lelang Bastian, Kontrak Bayaran, & Gelanggang Berulang
	var shop_ps: PackedScene = _load_res("res://ui/shop_menu.tscn") as PackedScene
	if shop_ps != null and gs != null:
		gs.reset()
		gs.gold = 900
		var sm: ShopMenu = shop_ps.instantiate() as ShopMenu
		root.add_child(sm)
		sm._on_shop_requested(&"city_auction", "ui_shop_auction", [&"shard"])
		_assert(sm.list_box.get_child_count() == 4, "Auction menu builds 4 rotating lots")
		sm._close()
		sm._on_shop_requested(&"mercenary_bounty", "ui_shop_bounty", [&"hi_potion"])
		var spec0: Dictionary = ShopMenu.BOUNTY_SPECS[0]
		sm._on_bounty_accept(spec0)
		_assert(int(gs.get_flag(&"bounty_start_patrol", -1)) == 0, "Bounty patrol contract activates cleanly")
		for _i: int in 5:
			gs.record_enemy_kill(&"slaver")
		var gold_b0: int = gs.gold
		sm._on_bounty_claim(spec0)
		_assert(gs.gold == gold_b0 + 95 and int(gs.get_flag(&"bounty_start_patrol", -1)) == -1, "Bounty patrol claim grants gold and resets repeatable contract")
		sm._close()
		root.remove_child(sm)
		sm.free()
		paused = false
		gs.reset()

	var arena_ps: PackedScene = _load_res("res://maps/interiors/arena.tscn") as PackedScene
	if arena_ps != null and gs != null:
		gs.reset()
		gs.set_flag(&"arena_trial_pending", 2)
		var ar_inst: Node2D = arena_ps.instantiate() as Node2D
		root.add_child(ar_inst)
		var atc: ArenaTrialController = ar_inst.get_node_or_null(^"ArenaTrialController") as ArenaTrialController
		_assert(atc != null, "arena.tscn has ArenaTrialController")
		if atc != null:
			atc.start_trial(2)
			_assert(atc._trial_active and atc._spawned_enemies.size() == 3, "ArenaTrialController spawns 3 challengers for Tier 2")
			var g_pre: int = gs.gold
			for sp_e: EnemyBase in atc._spawned_enemies:
				sp_e.hp = 0
			atc._check_delay = 0.0
			atc._physics_process(0.1)
			_assert(not atc._trial_active and gs.gold == g_pre + 220 and int(gs.get_flag(&"arena_wins", 0)) == 1, "ArenaTrialController awards victory gold and increments arena_wins")
		root.remove_child(ar_inst)
		ar_inst.free()
		gs.reset()

	# 4. Multi-slot Save (Slot 1-3) & TitleScreen
	if sv != null and gs != null:
		var mdir: String = "user://test_saves_multislot"
		for s_del: int in [1, 2, 3]:
			sv.delete_slot(s_del, mdir)
		gs.reset()
		gs.player_name = "RakaSlot2"
		gs.level = 7
		gs.gold = 345
		gs.current_map = "res://maps/kpasar.tscn"
		_assert(sv.save_slot(2, mdir), "Multi-slot saves slot 2")
		gs.reset()
		var sum2: Dictionary = sv.get_slot_summary(2, mdir)
		_assert(bool(sum2.get("exists", false)) and int(sum2.get("level", 0)) == 7 and str(sum2.get("player_name", "")) == "RakaSlot2" and gs.level == 1, "get_slot_summary reads metadata without mutating active GameStateStore")
		_assert(sv.latest_used_slot(mdir) == 2, "latest_used_slot identifies populated slot 2")
		for s_del2: int in [1, 2, 3]:
			sv.delete_slot(s_del2, mdir)
		gs.reset()

	var ts_ps: PackedScene = _load_res("res://ui/title_screen.tscn") as PackedScene
	_assert(ts_ps != null, "title_screen.tscn loads cleanly")
	if ts_ps != null:
		var ts_i: TitleScreen = ts_ps.instantiate() as TitleScreen
		root.add_child(ts_i)
		ts_i.open_title()
		_assert(ts_i.is_open() and SaveService.ref.auto_save_suppressed, "TitleScreen opens and suppresses background auto-save")
		ts_i._show_slots("manage")
		_assert(ts_i.slots_box.get_child_count() == 3, "TitleScreen builds 3 save slot cards")
		ts_i.close_title()
		_assert(not ts_i.is_open() and not SaveService.ref.auto_save_suppressed, "TitleScreen closes and restores auto-save")
		root.remove_child(ts_i)
		ts_i.free()

	# 5. Bestiarium di JournalMenu
	_assert(BestiaryDatabase.ENTRIES.size() == 17, "BestiaryDatabase tracks all 17 canonical enemies & bosses")
	var jrn_ps: PackedScene = _load_res("res://ui/journal_menu.tscn") as PackedScene
	if jrn_ps != null and gs != null:
		gs.reset()
		gs.record_enemy_kill(&"ghost")
		gs.set_flag(&"boss_kryos", true)
		_assert(BestiaryDatabase.discovered_count(gs) == 2, "BestiaryDatabase discovers killed enemies and defeated boss flags")
		var jm: JournalMenu = jrn_ps.instantiate() as JournalMenu
		root.add_child(jm)
		jm._switch_tab("bestiary")
		_assert(jm.list_box.get_child_count() >= 25, "JournalMenu bestiary tab populates headers and all 23 entries")
		jm._close()
		root.remove_child(jm)
		jm.free()
		paused = false
		gs.reset()

	_sections_done += 1


func _test_combat_attack_vfx() -> void:
	# 1. Validasi dimensi 4 lembar spritesheet VFX pixel-art tajam
	_assert(SlashVfx.SWING_TEX.get_size() == Vector2(192.0, 180.0), "vfx_swing_combo.png is 192x180 (5x4 @ 48x36)")
	_assert(SlashVfx.IMPACT_TEX.get_size() == Vector2(240.0, 72.0), "vfx_hit_impact.png is 240x72 (2x5 @ 48x36)")
	_assert(SlashVfx.SPIN_TEX.get_size() == Vector2(588.0, 96.0), "vfx_charge_spin.png is 588x96 (2x7 @ 84x48)")
	_assert(SlashVfx.FIRE_BURST_TEX.get_size() == Vector2(216.0, 36.0), "vfx_fire_burst.png is 216x36 (1x6 @ 36x36)")

	var sf_sw: SpriteFrames = SlashVfx._get_swing_frames()
	var sf_im: SpriteFrames = SlashVfx._get_impact_frames()
	var sf_sp: SpriteFrames = SlashVfx._get_spin_frames()
	var sf_fb: SpriteFrames = SlashVfx._get_fire_burst_frames()
	_assert(sf_sw.get_frame_count(&"swing_3") == 4 and sf_sw.get_frame_count(&"swing_4") == 4, "SlashVfx swing animations have 4 frames")
	_assert(sf_im.get_frame_count(&"hit_0") == 5 and sf_im.get_frame_count(&"hit_1") == 5, "SlashVfx impact animations have 5 frames")
	_assert(sf_sp.get_frame_count(&"spin_front") == 7 and sf_sp.get_frame_count(&"spin_back") == 7, "SlashVfx 3D charge spin has 7 front & back frames")
	_assert(sf_fb.get_frame_count(&"burst") == 6, "SlashVfx fire explosion has 6 frames")

	var box: Node2D = Node2D.new()
	root.add_child(box)

	# 2. Directional impact burst berputar searah vektor serangan & memakai kanvas piksel (tanpa Polygon2D)
	SlashVfx.spawn_impact(box, Vector2(20.0, 30.0), false, Vector2.DOWN)
	var imp_spr: SlashVfx = null
	var has_poly_imp: bool = false
	for ch: Node in box.get_children():
		if ch is SlashVfx:
			imp_spr = ch as SlashVfx
		if ch is Polygon2D:
			has_poly_imp = true
	_assert(imp_spr != null and is_equal_approx(imp_spr.rotation, Vector2.DOWN.angle()), "SlashVfx.spawn_impact rotates burst along hit_dir")
	_assert(not has_poly_imp and box.get_child_count() >= 2, "SlashVfx.spawn_impact spawns crisp sprite + pixel motes without Polygon2D")
	for ch_c: Node in box.get_children():
		ch_c.free()

	# 3. Weapon accents & spear Mach-cone thrust
	SlashVfx.spawn_thrust(box, Vector2.ZERO, Vector2.LEFT, 3)
	_assert(box.get_child_count() >= 2, "SlashVfx.spawn_thrust spawns spear Mach-cone + wind motes")
	for ch_t: Node in box.get_children():
		ch_t.free()

	for wt: String in ["sword", "axe", "spear", "unarmed"]:
		var b_pre: int = box.get_child_count()
		SlashVfx.spawn_weapon_accent(box, Vector2.ZERO, Vector2.RIGHT, 3, wt)
		_assert(box.get_child_count() > b_pre, "SlashVfx.spawn_weapon_accent spawns finisher VFX for %s" % wt)
	for ch_w: Node in box.get_children():
		ch_w.free()

	# 4. 3D Saint11 Charge Spin 2 lapisan (belakang & depan) pada host Sprite2D
	var host_spr: Sprite2D = Sprite2D.new()
	box.add_child(host_spr)
	SlashVfx.spawn_charge_spin(box, Vector2.ZERO, host_spr)
	var found_back: bool = false
	var found_front: bool = false
	for ch_s: Node in host_spr.get_children():
		if ch_s is SlashVfx:
			var sv_n: SlashVfx = ch_s as SlashVfx
			if sv_n.animation == &"spin_back" and sv_n.show_behind_parent:
				found_back = true
			elif sv_n.animation == &"spin_front" and not sv_n.show_behind_parent:
				found_front = true
	_assert(found_back and found_front, "SlashVfx.spawn_charge_spin layers spin_back behind & spin_front ahead of rig DisplaySprite")
	for ch_s2: Node in box.get_children():
		ch_s2.free()

	# 5. Semua 5 skill sihir & AoE ring bebas Polygon2D halus (100% pixel-art)
	for sk_id: StringName in [&"fire", &"venom", &"nova", &"heal", &"holy"]:
		SlashVfx.spawn_skill_vfx(box, Vector2.ZERO, sk_id, 52.0, Color(0.5, 0.85, 1.0))
	var poly_count: int = 0
	for ch_sk: Node in box.get_children():
		if ch_sk is Polygon2D:
			poly_count += 1
	_assert(poly_count == 0 and box.get_child_count() >= 9, "All 5 magic skills + AoE rings render via crisp pixel nodes (0 Polygon2D)")
	for ch_sk2: Node in box.get_children():
		ch_sk2.free()

	# 6. ChargeAuraNode & Projectile Fireball 4-layer explosion
	var aura: SlashVfx.ChargeAuraNode = SlashVfx.create_charge_aura()
	box.add_child(aura)
	aura.hold_ratio = 0.95
	aura._process(0.05)
	_assert(aura.visible, "ChargeAuraNode becomes visible when hold_ratio > 0.01")
	aura.hold_ratio = 0.0
	aura._process(0.05)
	_assert(not aura.visible, "ChargeAuraNode hides cleanly when released")

	var proj_ps: PackedScene = _load_res("res://systems/combat/projectile.tscn") as PackedScene
	if proj_ps != null:
		var pr: Projectile = proj_ps.instantiate() as Projectile
		pr.kind = &"orb"
		pr.direction = Vector2.RIGHT
		box.add_child(pr)
		_assert(pr.orb_poly != null and not pr.orb_poly.visible, "Projectile hides legacy vector Polygon2D and uses crisp pixel _draw")
		var before_exp: int = box.get_child_count()
		pr._trigger_impact_vfx()
		var after_exp1: int = box.get_child_count()
		pr._trigger_impact_vfx()
		_assert(after_exp1 >= before_exp + 2 and box.get_child_count() == after_exp1, "Fireball triggers 4-layer pixel explosion once without duplicate firing")

	root.remove_child(box)
	box.free()
	_sections_done += 1


func _test_wave3_pillars() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	if gs == null:
		return

	# 1. Jejak Cahaya (LightTrace) & Patung Cahaya (LightShrine)
	gs.reset()
	gs.gold = 200
	var dropped_g: int = gs.record_defeat_at("res://maps/deepwood.tscn", Vector2(180.0, 220.0))
	gs.respawn_after_defeat()
	_assert(dropped_g == 60 and gs.gold == 140 and gs.lost_gold_amount == 60 and gs.lost_gold_map == "res://maps/deepwood.tscn", "record_defeat_at stores 30% lost gold in LightTrace state")
	var chunk_dw: Node2D = Node2D.new()
	var ys_dw: Node2D = Node2D.new()
	ys_dw.name = "YSorted"
	chunk_dw.add_child(ys_dw)
	root.add_child(chunk_dw)
	WorldSecretsSpawner.attach_to_region(chunk_dw, &"deepwood")
	var shrine_dw: LightShrine = ys_dw.get_node_or_null("LightShrine_shrine_deepwood") as LightShrine
	var trace_dw: LightTrace = ys_dw.get_node_or_null("LightTrace") as LightTrace
	_assert(shrine_dw != null and trace_dw != null, "WorldSecretsSpawner places LightShrine and active LightTrace in deepwood")
	if trace_dw != null:
		var rec_g: int = trace_dw.collect_trace()
		_assert(rec_g == 60 and gs.gold == 200 and gs.lost_gold_amount == 0, "LightTrace.collect_trace restores all lost gold")
	if shrine_dw != null:
		if sv != null:
			sv.auto_save_suppressed = true
		gs.hp = 25
		gs.flask_charges = 0
		shrine_dw.pray_at_shrine()
		_assert(gs.hp == gs.total_max_hp() and gs.flask_charges == gs.flask_max, "LightShrine.pray_at_shrine refills HP and Light Flask")
		if sv != null:
			sv.auto_save_suppressed = false
	root.remove_child(chunk_dw)
	chunk_dw.free()

	# 2. Peningkatan Kapasitas Botol Cahaya (flask_max 3 -> 6 dengan shard)
	gs.reset()
	_assert(gs.flask_max == 3 and gs.next_flask_upgrade_shards() == 1, "Initial flask_max is 3 requiring 1 shard for +1")
	_assert(not gs.upgrade_flask_capacity(), "upgrade_flask_capacity rejects when no shards")
	gs.add_item(&"shard", 6)
	_assert(gs.upgrade_flask_capacity() and gs.flask_max == 4 and gs.flask_charges == 4, "First flask upgrade reaches 4 capacity (1 shard)")
	_assert(gs.upgrade_flask_capacity() and gs.flask_max == 5, "Second flask upgrade reaches 5 capacity (2 shards)")
	_assert(gs.upgrade_flask_capacity() and gs.flask_max == 6 and gs.next_flask_upgrade_shards() == 0, "Third flask upgrade reaches max 6 capacity (3 shards)")
	_assert(not gs.upgrade_flask_capacity(), "upgrade_flask_capacity stops at cap 6")

	# 3. Sistem Ikatan 8 Sekutu Kunci (BondDatabase)
	gs.reset()
	_assert(BondDatabase.ALLIES.size() == 8, "BondDatabase defines 8 key allies")
	var talk_r1: Dictionary = gs.record_daily_bond_talk("Lina")
	var talk_dup: Dictionary = gs.record_daily_bond_talk("Lina")
	_assert(int(talk_r1.get("points", 0)) == 5 and talk_dup.is_empty(), "record_daily_bond_talk grants +5 once per time window")
	gs.add_item(&"bread_mila", 2)
	var gift_r1: Dictionary = gs.give_bond_gift(&"Lina")
	_assert(bool(gift_r1.get("ok", false)) and gs.get_bond_points(&"Lina") == 25 and gs.get_bond_rank(&"Lina") == 1, "Favorite gift raises Lina bond to Kenalan (Rank 1)")
	var gift_r2: Dictionary = gs.give_bond_gift(&"Lina")
	_assert(bool(gift_r2.get("ok", false)) and gs.get_bond_points(&"Lina") == 45 and gs.get_bond_rank(&"Lina") == 2 and InventoryLogic.count_item(gs.inventory, &"hi_potion") >= 1, "Reaching Sahabat (Rank 2) awards keepsake item")

	# 4. Sistem Aliran Sinergi Tempur (ArchetypeDatabase) & Save Persistence
	gs.reset()
	_assert(not gs.set_active_archetype(&"holy_warden"), "holy_warden locked before learning heal or holy")
	gs.learned_skills.append(&"holy")
	var def_before: int = gs.total_defense()
	_assert(gs.set_active_archetype(&"holy_warden") and gs.total_defense() == def_before + 2, "holy_warden unlocks with holy and grants +2 defense")
	if sv != null:
		var w3dir: String = "user://test_saves_wave3"
		sv.delete_slot(1, w3dir)
		gs.lost_gold_amount = 42
		gs.lost_gold_map = "res://maps/cave.tscn"
		gs.lost_gold_pos = Vector2(120.0, 340.0)
		gs.add_bond_points(&"PakBesi", 50)
		_assert(sv.save_slot(1, w3dir), "Wave 3 save_slot succeeds")
		gs.reset()
		_assert(sv.load_slot(1, w3dir), "Wave 3 load_slot succeeds")
		_assert(gs.active_archetype_id == &"holy_warden" and gs.get_bond_points(&"PakBesi") == 50 and gs.lost_gold_amount == 42 and gs.lost_gold_map == "res://maps/cave.tscn", "Archetype, bonds, and LightTrace persist across save/load")
		sv.delete_slot(1, w3dir)
	gs.reset()

	# 5. Reaksi atmosfer Hutan Dalam pasca-bos
	var atmo: AtmosphereController = AtmosphereController.new()
	root.add_child(atmo)
	gs.current_map = "res://maps/deepwood.tscn"
	gs.world_hour = 8.5
	var t_dark: Dictionary = atmo._compute_target()
	gs.set_flag(&"boss_slaver_captain", true)
	gs.set_flag(&"boss_squeen", true)
	var t_clear: Dictionary = atmo._compute_target()
	_assert(float(t_clear["vig"]) < float(t_dark["vig"]) and float(t_clear["beam_a"]) > 0.0, "Deepwood lifts vignette and enables morning sunbeams after bosses defeated")
	root.remove_child(atmo)
	atmo.free()
	gs.reset()

	_sections_done += 1


func _test_t09_assets_and_t16_outdoor_tiles() -> void:
	# 1. Validasi jembatan kayu horizontal saja (0 jembatan vertikal) & bebas piksel hitam pekat (#000000)
	for br_rid: Variant in BridgesData.LIST.keys():
		for br_rect: Rect2i in BridgesData.LIST[br_rid] as Array:
			_assert(br_rect.size.x > br_rect.size.y, "BridgesData[%s] hanya berisi jembatan horizontal (%s)" % [String(br_rid), str(br_rect)])
	var bridge_sizes: Dictionary = {
		"river_2.png": Vector2i(160, 48),
		"snow_0.png": Vector2i(192, 48),
	}
	for bn: String in bridge_sizes:
		var btex: Texture2D = _load_res("res://assets/art/bridges/%s" % bn) as Texture2D
		_assert(btex != null and Vector2i(btex.get_size()) == (bridge_sizes[bn] as Vector2i), "Bridge %s loads with exact size" % bn)
		if btex != null:
			var bimg: Image = btex.get_image()
			var black_px: int = 0
			for by: int in range(0, bimg.get_height(), 2):
				for bx: int in range(0, bimg.get_width(), 2):
					var c: Color = bimg.get_pixel(bx, by)
					if c.a > 0.5 and c.r < 0.05 and c.g < 0.05 and c.b < 0.05:
						black_px += 1
			_assert(black_px == 0, "Bridge %s uses ART_BIBLE colored wood outline (0 pure black)" % bn)

	# 2. Validasi tembok akademi & kota seragam (tanpa outline hitam pekat)
	for wn: String in ["sp_b_acad_wall.png", "sp_b_acad_gate.png", "sp_b_citywall_v.png", "sp_b_citywall_tower.png"]:
		var wtex: Texture2D = _load_res("res://assets/art/buildings/%s" % wn) as Texture2D
		_assert(wtex != null, "Wall/gate texture %s loads cleanly" % wn)
		if wtex != null and wn.begins_with("sp_b_acad_"):
			var wimg: Image = wtex.get_image()
			var blk: int = 0
			for wy: int in wimg.get_height():
				for wx: int in wimg.get_width():
					var wc: Color = wimg.get_pixel(wx, wy)
					if wc.a > 0.5 and wc.r < 0.08 and wc.g < 0.08 and wc.b < 0.08:
						blk += 1
			_assert(blk == 0, "Unified %s has 0 harsh black outline pixels" % wn)

	# 3. Validasi 7 ikon senjata (24x24), 16 ikon zirah/barang (14x14), & 5 ikon jurus (12x12) standar ART_BIBLE
	var ic24_wpn: Array[String] = [
		"wpn_starter_sword", "wpn_wood_axe", "wpn_iron_sword", "wpn_iron_spear",
		"wpn_steel_sword", "wpn_battle_axe", "wpn_crystal_sword",
	]
	var bad_wpn_ic: int = 0
	for wic: String in ic24_wpn:
		var wtex: Texture2D = _load_res("res://assets/art/ui/ic_%s.png" % wic) as Texture2D
		if wtex == null or Vector2i(wtex.get_size()) != Vector2i(24, 24):
			bad_wpn_ic += 1
			continue
		var wimg: Image = wtex.get_image()
		for wy: int in 24:
			for wx: int in 24:
				var wc: Color = wimg.get_pixel(wx, wy)
				if wc.a > 0.5 and wc.r < 0.05 and wc.g < 0.05 and wc.b < 0.05:
					bad_wpn_ic += 1
	_assert(bad_wpn_ic == 0, "All 7 weapon icons are 24x24 ART_BIBLE colored-outline sprites")

	var ic14: Array[String] = [
		"arm_cloth_tunic", "arm_leather_vest", "arm_iron_chainmail", "arm_stone_armor",
		"item_potion", "item_hi_potion", "item_ether",
		"item_bread_mila", "item_fish", "item_grilled_fish", "item_jelly", "item_pelt",
		"item_shard", "item_honey", "item_ore", "item_tusk",
	]
	var bad_ic: int = 0
	for icn: String in ic14:
		var itex: Texture2D = _load_res("res://assets/art/ui/ic_%s.png" % icn) as Texture2D
		if itex == null or Vector2i(itex.get_size()) != Vector2i(14, 14):
			bad_ic += 1
			continue
		var iimg: Image = itex.get_image()
		for iy: int in 14:
			for ix: int in 14:
				var ic: Color = iimg.get_pixel(ix, iy)
				if ic.a > 0.5 and ic.r < 0.05 and ic.g < 0.05 and ic.b < 0.05:
					bad_ic += 1
	_assert(bad_ic == 0, "All 16 armor/item icons are 14x14 ART_BIBLE colored-outline sprites")

	var bad_sk: int = 0
	for skn: String in ["fire", "venom", "nova", "heal", "holy"]:
		var stex: Texture2D = _load_res("res://assets/art/ui/ic_%s.png" % skn) as Texture2D
		if stex == null or Vector2i(stex.get_size()) != Vector2i(12, 12):
			bad_sk += 1
	_assert(bad_sk == 0, "All 5 skill icons are crisp 12x12 ART_BIBLE sprites")

	# 4. Validasi T-16: 0 mismatch perbatasan pada seluruh 12 sambungan antar-wilayah luar kota!
	var out_ids: Array[String] = ["village", "lake", "river", "forest", "deepwood", "snow", "meadow", "swamp", "road"]
	var out_grids: Dictionary = {}
	var bad_deco_total: int = 0
	for rid: String in out_ids:
		var mps: PackedScene = _load_res("res://maps/%s.tscn" % rid) as PackedScene
		if mps == null:
			continue
		var mr: Node2D = mps.instantiate() as Node2D
		var gt: TileMapLayer = mr.get_node_or_null("GroundTerrain") as TileMapLayer
		var gd: TileMapLayer = mr.get_node_or_null("GroundDeco") as TileMapLayer
		var gmap: Dictionary = {}
		if gt != null:
			for cell: Vector2i in gt.get_used_cells():
				var ac: Vector2i = gt.get_cell_atlas_coords(cell)
				var k: int = 0
				if ac.y == 0:
					k = 0 if ac.x < 4 else (1 if ac.x < 8 else (2 if ac.x < 12 else 3))
				elif ac.y == 1:
					k = 4 if ac.x < 4 else (5 if ac.x < 8 else (6 if ac.x < 12 else 3))
				elif ac.y == 9:
					k = 4
				gmap[cell] = k
		out_grids[rid] = gmap
		if gd != null:
			for dc: Vector2i in gd.get_used_cells():
				var dk: int = int(gmap.get(dc, -1))
				var dac: Vector2i = gd.get_cell_atlas_coords(dc)
				if dk == 3 or dk == 2 or dk == 5 or (dk == 6 and rid != "swamp"):
					bad_deco_total += 1
				elif (dk == 1 or dk == 4) and ((dac.y == 7 and (dac.x < 9 or dac.x >= 13)) or (dac.y == 8 and dac.x < 4)):
					bad_deco_total += 1
		mr.free()
	_assert(bad_deco_total == 0, "All 9 outdoor maps have 0 stray GroundDeco tiles on water/sand/snow/swamp/roads")

	var border_mismatches: int = 0
	for i: int in out_ids.size():
		var a: String = out_ids[i]
		var ra: Rect2i = (WorldLayout.REGIONS[StringName(a)] as Dictionary)["rect"] as Rect2i
		for j: int in range(i + 1, out_ids.size()):
			var b: String = out_ids[j]
			var rb: Rect2i = (WorldLayout.REGIONS[StringName(b)] as Dictionary)["rect"] as Rect2i
			var ox0: int = maxi(ra.position.x, rb.position.x)
			var ox1: int = mini(ra.end.x, rb.end.x)
			var oy0: int = maxi(ra.position.y, rb.position.y)
			var oy1: int = mini(ra.end.y, rb.end.y)
			if ox1 - ox0 >= 32 and (ra.end.y == rb.position.y or rb.end.y == ra.position.y):
				var t_id: String = a if ra.end.y == rb.position.y else b
				var b_id: String = b if ra.end.y == rb.position.y else a
				var rt: Rect2i = (WorldLayout.REGIONS[StringName(t_id)] as Dictionary)["rect"] as Rect2i
				var rbt: Rect2i = (WorldLayout.REGIONS[StringName(b_id)] as Dictionary)["rect"] as Rect2i
				var g1: Dictionary = out_grids[t_id] as Dictionary
				var g2: Dictionary = out_grids[b_id] as Dictionary
				var th: int = rt.size.y / 16
				for gx: int in range(ox0, ox1, 16):
					if int(g1.get(Vector2i((gx - rt.position.x) / 16, th - 1), -1)) != int(g2.get(Vector2i((gx - rbt.position.x) / 16, 0), -1)):
						border_mismatches += 1
			elif oy1 - oy0 >= 32 and (ra.end.x == rb.position.x or rb.end.x == ra.position.x):
				var l_id: String = a if ra.end.x == rb.position.x else b
				var r_id: String = b if ra.end.x == rb.position.x else a
				var rl: Rect2i = (WorldLayout.REGIONS[StringName(l_id)] as Dictionary)["rect"] as Rect2i
				var rr: Rect2i = (WorldLayout.REGIONS[StringName(r_id)] as Dictionary)["rect"] as Rect2i
				var gl: Dictionary = out_grids[l_id] as Dictionary
				var gr: Dictionary = out_grids[r_id] as Dictionary
				var lw: int = rl.size.x / 16
				for gy: int in range(oy0, oy1, 16):
					if int(gl.get(Vector2i(lw - 1, (gy - rl.position.y) / 16), -1)) != int(gr.get(Vector2i(0, (gy - rr.position.y) / 16), -1)):
						border_mismatches += 1
	_assert(border_mismatches == 0, "All 12 shared outdoor region borders align with 0 tile seam mismatches")

	_sections_done += 1


func _test_r06_combat_feel_and_t27_enemy_vfx() -> void:
	# 1. R-06: Perhitungan "Pedang Isi MP"
	_assert(CombatMath.compute_melee_mp_gain(1, false, false) == 2, "Hit 1 melee restores +2 MP")
	_assert(CombatMath.compute_melee_mp_gain(1, true, false) == 3, "Hit 1 crit melee restores +3 MP")
	_assert(CombatMath.compute_melee_mp_gain(3, false, false) == 3, "Combo 3 finisher restores +3 MP")
	_assert(CombatMath.compute_melee_mp_gain(3, true, false) == 4, "Combo 3 crit finisher restores +4 MP")
	_assert(CombatMath.compute_melee_mp_gain(1, false, true) == 3, "Charge Spin hit restores +3 MP")
	_assert(is_equal_approx(CombatMath.INPUT_BUFFER_WINDOW, 0.14), "Input buffer window is 0.14s")

	var gs: GameStateStore = GameStateStore.ref
	var arena_box: Node2D = Node2D.new()
	root.add_child(arena_box)

	# 2. R-06: Player Input Buffer 0.14s & Pedang Isi MP live hook + MpSiphonNode
	var pl_ps: PackedScene = _load_res("res://systems/player/player.tscn") as PackedScene
	if pl_ps != null and gs != null:
		gs.reset()
		gs.mp = 10
		var pl: Player = pl_ps.instantiate() as Player
		arena_box.add_child(pl)
		pl.combo_step = 3
		var gained: int = pl.grant_melee_mp_on_hit(false, Vector2(36.0, 0.0))
		_assert(gained == 3 and gs.mp == 13, "Player.grant_melee_mp_on_hit restores +3 MP for finisher")
		var has_siphon: bool = false
		for ch_s: Node in arena_box.get_children():
			if ch_s is SlashVfx.MpSiphonNode:
				has_siphon = true
		_assert(has_siphon, "grant_melee_mp_on_hit spawns sapphire pixel MpSiphonNode")

		# Buffer aktif dalam 0.14 dtk & kedaluwarsa setelah 0.14 dtk
		pl.buffer_action(&"attack", 0.14)
		_assert(pl.has_buffered_action(&"attack"), "Player buffers attack action")
		pl._buffer_timer = 0.0
		_assert(not pl.has_buffered_action(&"attack"), "Buffered action expires cleanly when timer hits 0")
		pl.buffer_action(&"attack", 0.14)
		var exec_ok: bool = pl.try_execute_buffered_action()
		_assert(exec_ok and not pl.has_buffered_action(), "try_execute_buffered_action runs and consumes buffered attack")
		pl.free()
		for ch_c: Node in arena_box.get_children():
			ch_c.free()

	# 3. T-27: BossTelegraph pixel-art (circle, cone, line) bebas Polygon2D & Line2D!
	var en_ps: PackedScene = _load_res("res://systems/enemies/enemy_base.tscn") as PackedScene
	if en_ps != null:
		var boss_specs: Array[Array] = [
			["res://data/enemies/golemk.tres", &"circle", false],
			["res://data/enemies/kryos.tres", &"cone", true],
			["res://data/enemies/slaver_captain.tres", &"line", false],
		]
		for spec: Array in boss_specs:
			var ed: EnemyData = _load_res(String(spec[0])) as EnemyData
			var eb: EnemyBase = en_ps.instantiate() as EnemyBase
			eb.data = ed
			eb.phase2 = bool(spec[2])
			arena_box.add_child(eb)
			eb.spawn_boss_telegraph(0.45)
			var tel: Node = arena_box.get_node_or_null("BossTelegraph")
			var is_px_tel: bool = tel is SlashVfx.BossTelegraphNode
			var has_vec: bool = false
			if tel != null:
				for sub: Node in tel.get_children():
					if sub is Polygon2D or sub is Line2D:
						has_vec = true
			_assert(is_px_tel and not has_vec and (tel as SlashVfx.BossTelegraphNode).shape_kind == (spec[1] as StringName),
				"Boss %s spawns pixel BossTelegraph (%s, 0 Polygon2D/Line2D)" % [String(ed.id), String(spec[1])])
			if ed.id == &"kryos":
				_assert((tel as SlashVfx.BossTelegraphNode).inner_ring_rad > 40.0, "Kryos phase 2 telegraph includes inner frost ring")
			# Uji trigger_aoe_burst bebas Line2D
			eb.trigger_aoe_burst(52.0, 10, Color(0.86, 0.72, 0.48))
			var line_in_slam: bool = false
			for ch_sl: Node in arena_box.get_children():
				if ch_sl is Line2D:
					line_in_slam = true
				for sub_sl: Node in ch_sl.get_children():
					if sub_sl is Line2D:
						line_in_slam = true
			_assert(not line_in_slam, "Boss %s trigger_aoe_burst uses pixel slam VFX (0 Line2D)" % String(ed.id))
			eb.free()
			for ch_cl: Node in arena_box.get_children():
				ch_cl.free()

	# 4. T-27: Archetype kematian unik untuk 16 musuh & 0 Polygon2D
	_assert(EnemyBase.death_vfx_archetype(&"shroom") == &"slime", "Shroom maps to slime death VFX")
	_assert(EnemyBase.death_vfx_archetype(&"skel") == &"bone", "Skeleton maps to bone death VFX")
	_assert(EnemyBase.death_vfx_archetype(&"ghost") == &"spirit", "Ghost maps to spirit death VFX")
	_assert(EnemyBase.death_vfx_archetype(&"golemk") == &"stone", "Golem King maps to stone death VFX")
	_assert(EnemyBase.death_vfx_archetype(&"golemi") == &"ice_stone", "Ice Golem maps to ice_stone death VFX")
	_assert(EnemyBase.death_vfx_archetype(&"kryos") == &"frost", "Kryos maps to frost death VFX")
	_assert(EnemyBase.death_vfx_archetype(&"wisp") == &"ember", "Wisp maps to ember death VFX")
	_assert(EnemyBase.death_vfx_archetype(&"samurai") == &"beast", "Samurai maps to comic-poof beast death VFX")

	for arch: StringName in [&"slime", &"bone", &"spirit", &"stone", &"ice_stone", &"frost", &"ember", &"beast"]:
		var c0: int = arena_box.get_child_count()
		SlashVfx.spawn_enemy_death_vfx(arena_box, Vector2.ZERO, arch, arch == &"frost")
		_assert(arena_box.get_child_count() > c0, "spawn_enemy_death_vfx spawns crisp node for %s" % String(arch))
	var poly_d: int = 0
	for ch_d: Node in arena_box.get_children():
		if ch_d is Polygon2D or ch_d is Line2D:
			poly_d += 1
	_assert(poly_d == 0, "All 8 enemy death VFX archetypes render cleanly with 0 Polygon2D/Line2D")

	root.remove_child(arena_box)
	arena_box.free()
	if gs != null:
		gs.reset()
	_sections_done += 1



func _test_tahap1_witchbrook_atmosphere() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		gs.reset()
		gs.current_map = "res://maps/village.tscn"
		gs.is_indoor = false
		gs.is_dark_cave = false
		gs.world_hour = 8.5

	# 1. Transisi hujan bertahap + puddle_wetness mengering perlahan
	var wo: WeatherOverlay = WeatherOverlay.new()
	root.add_child(wo)
	var signal_modes: Array[StringName] = []
	var on_wc: Callable = func(m: StringName) -> void:
		signal_modes.append(m)
	if EventsBus.ref != null:
		EventsBus.ref.weather_changed.connect(on_wc)
	wo.set_weather(&"rain", true)
	_assert(signal_modes.size() == 1 and signal_modes[0] == &"rain", "Tahap 1: weather_changed emitted on rain start")
	_assert(wo.rain_intensity < 0.05, "Tahap 1: rain starts smoothly from 0 instead of snapping to 1")
	for _i: int in 80:
		wo._process(0.05)
	_assert(wo.rain_intensity > 0.35 and wo.rain_intensity < 0.65, "Tahap 1: rain_intensity ramps mid-way at 4s (%.2f)" % wo.rain_intensity)
	_assert(wo.puddle_wetness > 0.10, "Tahap 1: puddle_wetness accumulates during rain (%.2f)" % wo.puddle_wetness)
	for _i: int in 140:
		wo._process(0.05)
	_assert(wo.rain_intensity >= 0.98 and wo.puddle_wetness >= 0.60, "Tahap 1: rain reaches full downpour and builds puddles")

	# Integrasi AtmosphereController & CloudShadows terhadap intensitas hujan bertahap
	var atmo: AtmosphereController = AtmosphereController.new()
	root.add_child(atmo)
	var clouds: CloudShadows = CloudShadows.new()
	root.add_child(clouds)
	wo.rain_intensity = 0.0
	var t_clear: Dictionary = atmo._compute_target()
	wo.rain_intensity = 0.25
	var c_gather: float = clouds._target_level()
	var t_mid: Dictionary = atmo._compute_target()
	wo.rain_intensity = 1.0
	var c_full: float = clouds._target_level()
	var t_full: Dictionary = atmo._compute_target()
	_assert(float(t_clear["sat"]) > float(t_mid["sat"]) and float(t_mid["sat"]) > float(t_full["sat"]), "Tahap 1: AtmosphereController desaturates smoothly with rain_intensity")
	_assert(float(t_clear["beam_a"]) > float(t_mid["beam_a"]) and float(t_full["beam_a"]) <= 0.01, "Tahap 1: sunbeams fade smoothly as rain intensifies")
	_assert(c_gather > c_full and c_full > 0.15, "Tahap 1: CloudShadows thickens during storm gathering then softens to overcast")

	# Hujan reda bertahap, genangan bertahan sejenak lalu mengering
	wo.set_weather(&"clear", true)
	for _i: int in 140:
		wo._process(0.05)
	_assert(wo.rain_intensity <= 0.01 and wo.puddle_wetness > 0.15, "Tahap 1: puddles linger briefly after rain stops (%.2f)" % wo.puddle_wetness)

	# RainPuddles bereaksi terhadap puddle_wetness
	var puddles: RainPuddles = RainPuddles.new()
	root.add_child(puddles)
	puddles._process(0.05)
	_assert(puddles.visible, "Tahap 1: RainPuddles visible while ground is wet")
	wo.puddle_wetness = 0.0
	puddles._process(0.05)
	_assert(not puddles.visible, "Tahap 1: RainPuddles hides once ground dries")
	root.remove_child(puddles)
	puddles.free()
	root.remove_child(clouds)
	clouds.free()
	root.remove_child(atmo)
	atmo.free()
	if EventsBus.ref != null and EventsBus.ref.weather_changed.is_connected(on_wc):
		EventsBus.ref.weather_changed.disconnect(on_wc)
	root.remove_child(wo)
	wo.free()
	WeatherOverlay.ref = null

	# 2. Pencahayaan jendela bertahap & profil bangunan (NightLightFx)
	_assert(NightLightFx.classify_building_light_profile("res://assets/art/buildings/city_service_inn.png") == "all_night", "Tahap 1: inn classified all_night")
	_assert(NightLightFx.classify_building_light_profile("res://assets/art/buildings/city_service_bakery.png") == "shop", "Tahap 1: bakery classified shop")
	_assert(NightLightFx.classify_building_light_profile("res://assets/art/buildings/sp_houseA.png") == "home", "Tahap 1: cottage classified home")
	var dusk_vals: Array[float] = []
	for hi: int in 8:
		dusk_vals.append(NightLightFx.building_light_factor(17.85, "House_%d|%d|12" % [hi, hi * 7], "home", 0.0))
	var min_dusk: float = dusk_vals[0]
	var max_dusk: float = dusk_vals[0]
	for dv: float in dusk_vals:
		min_dusk = minf(min_dusk, dv)
		max_dusk = maxf(max_dusk, dv)
	_assert(max_dusk - min_dusk > 0.25, "Tahap 1: dusk window lights stagger across different houses (min=%.2f, max=%.2f)" % [min_dusk, max_dusk])
	_assert(NightLightFx.building_light_factor(2.0, "Inn|10|10", "all_night", 0.0) >= 0.99, "Tahap 1: all_night building stays warmly lit at 02:00")
	_assert(NightLightFx.building_light_factor(2.0, "Bakery|10|10", "shop", 0.0) <= 0.25, "Tahap 1: shop dims late at night")
	_assert(NightLightFx.building_light_factor(13.0, "House_A|4|8", "home", 0.0) == 0.0, "Tahap 1: house windows off on clear sunny afternoon")
	_assert(NightLightFx.building_light_factor(13.0, "House_A|4|8", "home", 0.9) >= 0.35, "Tahap 1: house windows glow warmly during heavy daytime rain")

	# 3. Reaksi hujan NPC 3-tingkat (berpayung vs berteduh beranda vs pulang)
	NpcLife.clear_all()
	var v_spots: Array = NpcLifeSpotDatabase.get_spots("village")
	var home_d: Dictionary = NpcLifeSpotDatabase.find_spot("village", "home_d")
	var comm_pick: Dictionary = NpcLife.choose_rain_spot("village_t1", v_spots, Vector2(512, 620), 14.0, home_d, 320.0, &"umbrella_commuter", 0.3)
	var comm_spot: Dictionary = comm_pick.get("spot", {}) as Dictionary
	var comm_kind: String = str(comm_spot.get("kind", ""))
	_assert(not comm_spot.is_empty() and comm_kind != "bench" and comm_kind != "home" and comm_kind != "inn" and not comm_spot.has("door"),
		"Tahap 1: umbrella_commuter stays active outdoors (picked kind=%s)" % comm_kind)
	var porch_pick: Dictionary = NpcLife.choose_rain_spot("village_t1", v_spots, Vector2(701, 470), 14.0, home_d, 320.0, &"porch_shelter", 0.3)
	var porch_spot: Dictionary = porch_pick.get("spot", {}) as Dictionary
	_assert(bool(porch_spot.get("shelter", false)) and not porch_spot.has("door"),
		"Tahap 1: porch_shelter prefers open visible shelter (picked id=%s)" % str(porch_spot.get("id", "")))
	var tired_pick: Dictionary = NpcLife.choose_rain_spot("village_t1", v_spots, Vector2(343, 592), 14.0, home_d, 320.0, &"porch_shelter", 0.85)
	_assert(str((tired_pick.get("spot", {}) as Dictionary).get("id", "")) == "home_d",
		"Tahap 1: tired NPC during rain returns home")
	NpcLife.clear_all()

	# Verifikasi payung tertutup otomatis saat berteduh di bawah atap terbuka
	var wo2: WeatherOverlay = WeatherOverlay.new()
	root.add_child(wo2)
	wo2.set_weather(&"rain", true, true)
	var village: Node2D = (_load_res("res://maps/village.tscn") as PackedScene).instantiate() as Node2D
	root.add_child(village)
	var lina: NpcActor = village.get_node_or_null(^"YSorted/Lina") as NpcActor
	if lina != null:
		lina.visible = true
		lina._life_state = NpcActor.LifeState.GOING
		lina._life_spot = NpcLifeSpotDatabase.find_spot("village", "inn_porch")
		lina._sync_umbrella(false)
		_assert(lina._umbrella != null and lina._umbrella._target_open, "Tahap 1: NPC opens umbrella while walking in rain")
		lina._life_state = NpcActor.LifeState.DOING
		lina._sync_umbrella(false)
		_assert(lina._is_under_open_shelter() and not lina._umbrella._target_open, "Tahap 1: NPC closes umbrella once sheltered under open porch roof")
	root.remove_child(village)
	village.free()
	root.remove_child(wo2)
	wo2.free()
	WeatherOverlay.ref = null
	if gs != null:
		gs.reset()
	_sections_done += 1



func _test_wave4_homestead_and_exploration() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	if gs == null:
		return

	# 1. Markas Rumah Arka (HomesteadDatabase) & bonus pasif permanen
	gs.reset()
	_assert(HomesteadDatabase.UPGRADES.size() == 4, "HomesteadDatabase defines 4 homestead upgrades including gallery_wing")
	var atk0: int = gs.total_attack()
	var mp0: int = gs.total_max_mp()
	var mag0: int = gs.total_magic()
	_assert(not gs.build_homestead_upgrade(&"workshop"), "build_homestead_upgrade rejects without gold/materials")
	gs.gold = 300
	gs.add_item(&"ore", 3)
	gs.add_item(&"fish", 3)
	gs.add_item(&"honey", 2)
	gs.add_item(&"shard", 4)
	gs.add_item(&"jelly", 3)
	_assert(gs.build_homestead_upgrade(&"workshop") and gs.total_attack() == atk0 + 1, "Homestead workshop grants +1 permanent attack")
	_assert(gs.build_homestead_upgrade(&"kitchen"), "Homestead kitchen builds cleanly")
	gs.stamina = 40.0
	gs.apply_meal_buff(&"camp_tea")
	var tea_base_dur: float = float(CookingDatabase.get_meal(&"camp_tea").get("duration_sec", 180.0))
	_assert(is_equal_approx(gs.meal_buff_timer, tea_base_dur * 1.5) and is_equal_approx(gs.stamina, gs.max_stamina), "Homestead kitchen extends meal duration by 50% and refills full stamina")
	_assert(gs.build_homestead_upgrade(&"arcane_study") and gs.total_max_mp() == mp0 + 6 and gs.total_magic() == mag0 + 1, "Homestead arcane_study grants +6 max MP and +1 magic")

	# 2. Studi Kitab Mantra (Pilar 2 GAME_DESIGN.md)
	gs.reset()
	gs.inventory["ether"] = 0
	gs.add_item(&"shard", 2)
	_assert(not gs.can_study_skill_tome(&"fire"), "Without arcane_study, tome requires 1 shard + 1 ether")
	gs.add_item(&"ether", 1)
	var st1: Dictionary = gs.study_skill_tome(&"fire")
	_assert(bool(st1.get("ok", false)) and int(st1.get("uses", 0)) == 9, "First tome study grants +9 skill mastery uses")
	gs.homestead_upgrades.append(&"arcane_study")
	_assert(gs.tome_ether_cost() == 0 and gs.can_study_skill_tome(&"fire"), "Arcane study removes ether requirement for tome study")
	var st2: Dictionary = gs.study_skill_tome(&"fire")
	_assert(bool(st2.get("ok", false)) and gs.skill_tier(&"fire") == 2, "Second tome study advances fire to Tier 2")

	# 3. Restu Pasif Sekutu Setia & Kunjungan Rumah Arka (HomesteadController)
	gs.reset()
	var base_hp_b: int = gs.total_max_hp()
	var base_def_b: int = gs.total_defense()
	gs.add_bond_points(&"Lina", 45)
	gs.add_bond_points(&"PenjagaNila", 85)
	_assert(gs.total_max_hp() == base_hp_b + 10 and gs.total_defense() == base_def_b + 2, "Sahabat Lina (+10 HP) and Sekutu Setia Nila (+2 DEF) grant passive bond blessings")
	var best_vis: Dictionary = BondDatabase.best_visiting_ally(gs.npc_bonds)
	_assert((best_vis.get("id", &"") as StringName) == &"PenjagaNila", "best_visiting_ally picks highest Rank >= 2 ally")
	gs.homestead_upgrades = [&"workshop", &"kitchen", &"arcane_study"]
	var home_ps: PackedScene = _load_res("res://maps/interiors/home.tscn") as PackedScene
	if home_ps != null:
		var home_inst: Node2D = home_ps.instantiate() as Node2D
		root.add_child(home_inst)
		WorldSecretsSpawner.attach_standalone_map(home_inst, "res://maps/interiors/home.tscn")
		var hc: HomesteadController = home_inst.get_node_or_null(^"YSorted/HomesteadController") as HomesteadController
		_assert(hc != null and hc.get_node_or_null("HomeWorkshopSpot") != null and hc.get_node_or_null("HomeArcaneStudySpot") != null and hc.get_node_or_null("HomeAllyVisitor") != null,
			"HomesteadController spawns workshop, arcane study, and visiting ally inside home.tscn")
		root.remove_child(home_inst)
		home_inst.free()

	# 4. Peta Benua (Pin Tujuan & posisi Jejak Cahaya) + Catatan Pemancing (AnglerDatabase) + Save/Load
	gs.reset()
	_assert(AnglerDatabase.SPECIES.size() == 6, "AnglerDatabase defines 6 regional & legendary fish species")
	var rng_f: RandomNumberGenerator = RandomNumberGenerator.new()
	rng_f.seed = 123
	var snow_roll: Dictionary = AnglerDatabase.roll_species_for_region(&"snow", false, rng_f)
	_assert(((snow_roll["species"] as Dictionary)["id"] as StringName) == &"trout_snow", "Snow biome rolls Salmon Es Puncak")
	_assert(gs.record_species_catch(&"trout_snow", 41, 7) and not gs.record_species_catch(&"trout_snow", 35, 7), "record_species_catch tracks count and flags new size records")
	gs.set_map_pin(Vector2(1850.0, 920.0))
	gs.homestead_upgrades = [&"workshop", &"kitchen"]
	gs.lost_gold_amount = 55
	gs.lost_gold_map = "res://maps/swamp.tscn"
	gs.lost_gold_pos = Vector2(300.0, 240.0)
	var wmc: WorldMapCanvas = WorldMapCanvas.new()
	var tr_world: Vector2 = wmc._lost_gold_world_position(gs)
	_assert(tr_world.x > 0.0 and gs.map_pin_active, "WorldMapCanvas resolves lost gold world marker and active pin")
	wmc.free()

	if sv != null:
		var w4dir: String = "user://test_saves_wave4"
		sv.delete_slot(2, w4dir)
		_assert(sv.save_slot(2, w4dir), "Wave 4 save_slot succeeds")
		gs.reset()
		_assert(sv.load_slot(2, w4dir), "Wave 4 load_slot succeeds")
		_assert(gs.has_homestead_upgrade(&"workshop") and gs.has_homestead_upgrade(&"kitchen") and gs.caught_fish_species.has("trout_snow") and gs.map_pin_active,
			"Homestead upgrades, angler log, and map pin persist across save/load")
		sv.delete_slot(2, w4dir)
	gs.reset()
	_sections_done += 1



func _test_tahap2_weekly_rhythm() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	if gs == null:
		return

	# 1. Kalender 7 hari Lumina, rollover tengah malam, tidur, & save/load
	gs.reset()
	_assert(gs.world_day == 1 and gs.day_of_week() == 0 and gs.day_name() == "Hari Cahaya", "Tahap 2: default day 1 = Hari Cahaya")
	_assert(gs.is_academy_study_day() and not gs.is_market_day(), "Tahap 2: day 1 is study day and not market day")
	var day_events: Array[int] = []
	var on_dc: Callable = func(d: int, _dow: int) -> void:
		day_events.append(d)
	if EventsBus.ref != null:
		EventsBus.ref.day_changed.connect(on_dc)
	gs.advance_to_morning()
	_assert(gs.world_day == 2 and gs.world_hour == 7.0 and day_events.has(2), "Tahap 2: advance_to_morning advances world_day and emits day_changed")
	gs.world_hour = 23.98
	gs.is_indoor = false
	gs.is_dark_cave = false
	gs._process(2.0)
	_assert(gs.world_day == 3 and gs.world_hour < 1.0 and day_events.has(3), "Tahap 2: midnight rollover increments world_day cleanly")
	gs.set_world_day(7)
	_assert(gs.day_of_week() == 6 and gs.day_name() == "Hari Pasar" and gs.is_market_day() and not gs.is_academy_study_day(), "Tahap 2: day 7 = Hari Pasar")
	if sv != null:
		var t2dir: String = "user://test_saves_tahap2"
		sv.delete_slot(3, t2dir)
		_assert(sv.save_slot(3, t2dir), "Tahap 2: save_slot persists world_day")
		gs.reset()
		_assert(sv.load_slot(3, t2dir) and gs.world_day == 7 and gs.is_market_day(), "Tahap 2: load_slot restores world_day=7")
		sv.delete_slot(3, t2dir)
	if EventsBus.ref != null and EventsBus.ref.day_changed.is_connected(on_dc):
		EventsBus.ref.day_changed.disconnect(on_dc)

	# 2. Jadwal mingguan NPC (Hari Pasar & akhir pekan Akademi)
	var lina_reg: Dictionary = NpcScheduleDatabase.get_slot_for_hour("Lina", 10.0, 0)
	var lina_mkt: Dictionary = NpcScheduleDatabase.get_slot_for_hour("Lina", 10.0, 6)
	_assert(str(lina_mkt.get("activity", "")).contains("Hari Pasar") and str(lina_mkt.get("activity", "")) != str(lina_reg.get("activity", "")),
		"Tahap 2: Lina switches to Market Day activity on day_of_week 6")
	var m2_study: Dictionary = NpcScheduleDatabase.get_slot_for_hour("MuridAkademi2", 9.0, 1)
	var m2_wknd: Dictionary = NpcScheduleDatabase.get_slot_for_hour("MuridAkademi2", 9.0, 5)
	_assert(str(m2_wknd.get("activity", "")).contains("akhir pekan") and str(m2_wknd.get("activity", "")) != str(m2_study.get("activity", "")),
		"Tahap 2: Academy students switch to relaxed weekend schedule on day 5/6")
	var bastian_mkt: Dictionary = NpcScheduleDatabase.get_slot_for_hour("JuruLelangBastian", 19.0, 6)
	_assert(str(bastian_mkt.get("pose", "")) == "sell", "Tahap 2: Bastian extends auction hours on Market Day")

	# 3. Warta Lumina dinamis (edisi harian, Hari Pasar, cuaca, bos kalah)
	gs.reset()
	gs.set_world_day(7)
	var w_mkt: Dictionary = WartaLuminaDatabase.headline_for(&"board_market", gs, &"rain")
	_assert(str(w_mkt.get("edition", "")).contains("Hari Pasar") and str(w_mkt.get("headline", "")).contains("HARI PASAR"), "Tahap 2: Warta Lumina publishes Market Day special edition")
	_assert(str(w_mkt.get("weather_note", "")).contains("Hujan"), "Tahap 2: Warta Lumina reflects rain forecast")
	gs.set_world_day(6)
	var w_acad: Dictionary = WartaLuminaDatabase.headline_for(&"board_academy", gs, &"clear")
	_assert(str(w_acad.get("headline", "")).contains("Akhir Pekan Akademi"), "Tahap 2: Academy board notes weekend campus break")
	gs.set_world_day(1)
	gs.set_flag(&"boss_witch", true)
	var found_boss_news: bool = false
	for d_i: int in range(1, 6):
		gs.set_world_day(d_i)
		if str(WartaLuminaDatabase.headline_for(&"board_village", gs, &"clear").get("headline", "")).contains("Rawa Senja"):
			found_boss_news = true
			break
	_assert(found_boss_news, "Tahap 2: Warta Lumina reports defeated boss world news")

	# 4. Properti sadar-jam: MarketStallRig & ChimneySmokeRig
	_assert(MarketStallRig.is_open_at(10.0, false) and not MarketStallRig.is_open_at(22.0, false), "Tahap 2: daytime market stall closes at night")
	_assert(not MarketStallRig.is_open_at(10.0, true) and MarketStallRig.is_open_at(22.0, true), "Tahap 2: night stall opens at night and closes daytime")
	var kpasar: Node2D = (_load_res("res://maps/kpasar.tscn") as PackedScene).instantiate() as Node2D
	root.add_child(kpasar)
	WorldEnvBinder.attach_to_region(kpasar, &"kpasar")
	var mstall: Node = kpasar.get_node_or_null(^"YSorted/StallNW1")
	var srig: MarketStallRig = mstall.get_node_or_null("MarketStallRig") as MarketStallRig if mstall != null else null
	_assert(srig != null, "Tahap 2: WorldEnvBinder attaches MarketStallRig to kpasar StallNW1")
	if srig != null:
		gs.set_world_day(7)
		gs.world_hour = 11.0
		srig._refresh_state()
		_assert(srig.is_stall_open() and srig.is_market_banner_active(), "Tahap 2: MarketStallRig shows festive banners on Market Day daytime")
		gs.world_hour = 22.0
		srig._refresh_state()
		_assert(not srig.is_stall_open() and not srig.is_market_banner_active(), "Tahap 2: MarketStallRig switches to tarpaulin cover at night")
	root.remove_child(kpasar)
	kpasar.free()

	_assert(ChimneySmokeRig.activity_for_hour(7.5, false, false) > ChimneySmokeRig.activity_for_hour(13.0, false, false), "Tahap 2: house chimney smoke peaks during morning cooking vs midday")
	_assert(ChimneySmokeRig.activity_for_hour(13.0, false, true) > ChimneySmokeRig.activity_for_hour(13.0, false, false), "Tahap 2: house chimney warms up during daytime rain")
	_assert(ChimneySmokeRig.activity_for_hour(10.0, true, false) > ChimneySmokeRig.activity_for_hour(23.0, true, false), "Tahap 2: blacksmith chimney dims after forge closing hours")

	# 5. Lonceng jam kampus & ambien distrik sadar-jam (AudioService)
	var aud: AudioService = AudioService.ref
	if aud != null:
		var bell_wav: AudioStreamWAV = aud._synth_academy_bell()
		_assert(bell_wav != null and bell_wav.data.size() > 1000, "Tahap 2: academy_bell synthesizes clean WAV")
		var mkt_wav: AudioStreamWAV = aud._synth_ambience(&"market")
		var acd_wav: AudioStreamWAV = aud._synth_ambience(&"academy")
		_assert(mkt_wav != null and mkt_wav.data.size() > 1000 and acd_wav != null and acd_wav.data.size() > 1000, "Tahap 2: market and academy procedural ambience synthesize cleanly")
		gs.reset()
		gs.current_map = "res://maps/kpasar.tscn"
		gs.world_hour = 11.0
		_assert(aud._ambience_id_for_world() == &"market", "Tahap 2: kpasar daytime uses market ambience")
		gs.world_hour = 21.0
		_assert(aud._ambience_id_for_world() == &"night", "Tahap 2: kpasar night transitions to quiet night ambience")
		gs.current_map = "res://maps/kakademi.tscn"
		gs.world_hour = 10.0
		_assert(aud._ambience_id_for_world() == &"academy", "Tahap 2: kakademi daytime uses academy ambience")
		aud._last_academy_bell_slot = -1
		gs.set_world_day(2)
		_assert(aud.check_academy_bell(8.05), "Tahap 2: academy bell chimes at 08:00 on study day")
		_assert(not aud.check_academy_bell(8.10), "Tahap 2: academy bell does not duplicate within same hour")
		gs.set_world_day(7)
		_assert(not aud.check_academy_bell(12.05), "Tahap 2: academy bell stays silent on weekend/Market Day")

	gs.reset()
	_sections_done += 1



func _test_r04_home_gallery_and_collection() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	if gs == null:
		return

	# 1. Katalog CollectionDatabase R-04 (17 pajangan: 6 Bos + 6 Curio/Ikan + 5 Prasasti)
	gs.reset()
	_assert(CollectionDatabase.ENTRIES.size() == 17, "CollectionDatabase defines 17 display entries")
	var c0: Dictionary = CollectionDatabase.counts_by_category(gs)
	_assert(int(c0["boss_total"]) == 6 and int(c0["angler_total"]) == 6 and int(c0["relic_total"]) == 5,
		"CollectionDatabase covers 6 bosses, 6 angler/curios, and 5 runestones")

	# 2. Bonus pasif belum aktif sebelum Sayap Loteng (&"gallery_wing") dibangun
	gs.set_flag(&"boss_squeen", true)
	gs.set_flag(&"boss_witch", true)
	gs.set_flag(&"boss_golemk", true)
	gs.set_flag(&"boss_kryos", true)
	gs.set_flag(&"curio_bottle_1", true)
	gs.record_species_catch(&"carp_village", 28, 2)
	gs.record_species_catch(&"gourami_lake", 35, 4)
	gs.record_species_catch(&"arowana_lumina", 74, 12)
	for rk: StringName in [&"runestone_lake_read", &"runestone_meadow_read", &"runestone_road_read", &"runestone_snow_read", &"runestone_aurel_read"]:
		gs.set_flag(rk, true)

	var hp_pre: int = gs.total_max_hp()
	var mp_pre: int = gs.total_max_mp()
	var atk_pre: int = gs.total_attack()
	var def_pre: int = gs.total_defense()
	var mag_pre: int = gs.total_magic()
	var crit_pre: float = gs.total_crit_bonus()
	var b_locked: Dictionary = gs.collection_bonuses()
	_assert(int(b_locked["max_hp"]) == 0 and int(b_locked["max_mp"]) == 0,
		"Collection passive bonuses remain inactive before building gallery_wing")

	# 3. Bangun &"gallery_wing" lewat HomesteadDatabase -> restu pasif langsung aktif!
	gs.gold = 200
	gs.add_item(&"ore", 3)
	gs.add_item(&"pelt", 3)
	_assert(gs.build_homestead_upgrade(&"gallery_wing"), "gallery_wing builds cleanly with 100 G + 2 ore + 2 pelt")
	_assert(gs.total_max_hp() == hp_pre + 8, "4 boss trophies grant +8 Max HP once gallery_wing is built")
	_assert(gs.total_attack() == atk_pre + 1, ">= 4 boss trophies grant +1 ATK bonus")
	_assert(gs.total_max_mp() == mp_pre + 3, "3 angler/curio displays grant +3 Max MP")
	_assert(is_equal_approx(gs.total_crit_bonus(), crit_pre + 0.02), "Arowana Lumina plaque grants +2% crit bonus")
	_assert(gs.total_defense() == def_pre + 2 and gs.total_magic() == mag_pre + 1, "5/5 ancient runestones grant +2 DEF and +1 MAG")

	# 4. Tangga Loteng muncul di home.tscn & spawn balik FromGallery siap
	var home_ps: PackedScene = _load_res("res://maps/interiors/home.tscn") as PackedScene
	if home_ps != null:
		var home_i: Node2D = home_ps.instantiate() as Node2D
		root.add_child(home_i)
		var sp_back: SpawnPoint = home_i.get_node_or_null(^"SpawnPoints/FromGallery") as SpawnPoint
		_assert(sp_back != null and sp_back.spawn_id == &"from_gallery", "home.tscn includes FromGallery return spawn point")
		WorldSecretsSpawner.attach_standalone_map(home_i, "res://maps/interiors/home.tscn")
		var hc: HomesteadController = home_i.get_node_or_null(^"YSorted/HomesteadController") as HomesteadController
		var to_gal: Portal = hc.get_node_or_null("ToGallery") as Portal if hc != null else null
		_assert(hc != null and hc.get_node_or_null("HomeLoftLadder") != null and to_gal != null and to_gal.target_map == "res://maps/interiors/home_gallery.tscn",
			"HomesteadController spawns HomeLoftLadder and ToGallery portal when gallery_wing is built")
		root.remove_child(home_i)
		home_i.free()

	# 5. Scene home_gallery.tscn & GalleryController merender seluruh 17 slot + 3 zona interaktif + meja kurator
	var gal_ps: PackedScene = _load_res("res://maps/interiors/home_gallery.tscn") as PackedScene
	_assert(gal_ps != null, "home_gallery.tscn loads cleanly")
	if gal_ps != null:
		var gal_i: Node2D = gal_ps.instantiate() as Node2D
		root.add_child(gal_i)
		_assert(bool(gal_i.get_meta("is_indoor", false)) and (gal_i.get_meta("map_bounds") as Rect2i) == Rect2i(0, 0, 240, 176),
			"home_gallery.tscn configures indoor metadata and 240x176 bounds")
		var to_home: Portal = gal_i.get_node_or_null("ToHome") as Portal
		_assert(to_home != null and to_home.target_map == "res://maps/interiors/home.tscn" and to_home.target_spawn_id == &"from_gallery",
			"home_gallery.tscn ToHome stair portal returns to home.tscn from_gallery")
		WorldSecretsSpawner.attach_standalone_map(gal_i, "res://maps/interiors/home_gallery.tscn")
		var gc: GalleryController = gal_i.get_node_or_null(^"YSorted/GalleryController") as GalleryController
		var slot_cnt: int = 0
		if gc != null:
			for ch_g: Node in gc.get_children():
				if String(ch_g.name).begins_with("Slot_"):
					slot_cnt += 1
		_assert(gc != null and slot_cnt == 17 and gc.get_node_or_null("GalleryCuratorDesk") != null and gc.get_node_or_null("GalleryAnglerCabinet") != null and gc.get_node_or_null("GalleryRelicCabinet") != null,
			"GalleryController spawns all 17 visual trophy slots, cabinets, and curator desk")
		root.remove_child(gal_i)
		gal_i.free()

	# 6. Persistensi Save/Load & lokalisasi Bahasa Indonesia
	if sv != null:
		var gdir: String = "user://test_saves_gallery"
		sv.delete_slot(3, gdir)
		_assert(sv.save_slot(3, gdir), "Gallery save_slot succeeds")
		gs.reset()
		_assert(sv.load_slot(3, gdir) and gs.has_homestead_upgrade(&"gallery_wing"),
			"gallery_wing upgrade persists across save/load")
		sv.delete_slot(3, gdir)
	_assert(tr("map_home_gallery") == "Loteng Koleksi Markas", "map_home_gallery localized in Indonesian")
	_assert(tr("home_upg_gallery_name") == "Sayap Loteng & Rak Koleksi", "home_upg_gallery_name localized in Indonesian")
	gs.reset()
	_sections_done += 1



func _test_tahap3_npc_world_sim() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		gs.reset()

	# 1. Validasi graf jalan lintas 5 distrik Kota Lumina
	var city_rids: Array[StringName] = [&"kgate", &"kpasar", &"kakademi", &"kpermukiman", &"kbawah"]
	var all_nodes_in_city: bool = true
	for nid_v: Variant in NpcWorldSim.CITY_ROAD_NODES.keys():
		var wp: Vector2 = NpcWorldSim.CITY_ROAD_NODES[nid_v] as Vector2
		if not (WorldLayout.region_at(wp) in city_rids):
			all_nodes_in_city = false
			break
	_assert(all_nodes_in_city, "Tahap 3: all 32 CITY_ROAD_NODES sit inside valid Kota Lumina districts")

	var path_ac_pm: Array[Vector2] = NpcWorldSim.find_road_path(&"acad_main_plaza", &"perm_plaza")
	_assert(path_ac_pm.size() >= 8 and WorldLayout.region_at(path_ac_pm[0]) == &"kakademi" and WorldLayout.region_at(path_ac_pm[path_ac_pm.size() - 1]) == &"kpermukiman",
		"Tahap 3: road graph routes cleanly from kakademi across kpasar to kpermukiman (%d steps)" % path_ac_pm.size())
	var path_gt_bw: Array[Vector2] = NpcWorldSim.find_road_path(&"kgate_south", &"kbw_arena")
	_assert(path_gt_bw.size() >= 8 and WorldLayout.region_at(path_gt_bw[0]) == &"kgate" and WorldLayout.region_at(path_gt_bw[path_gt_bw.size() - 1]) == &"kbawah",
		"Tahap 3: road graph routes cleanly from kgate across kpasar to kbawah (%d steps)" % path_gt_bw.size())

	# 2. Simulasi latar belakang Low-Fidelity (gerak kontinu tanpa teleportasi saat chunk off-screen)
	var sim: NpcWorldSim = NpcWorldSim.new()
	var vil_origin: Vector2 = Vector2(WorldLayout.get_rect(&"village").position)
	var lina_start: Vector2 = vil_origin + Vector2(534.0, 680.0)
	var lina_goal: Vector2 = vil_origin + Vector2(676.0, 560.0)
	sim.restore_or_register_chunk_npc(&"village", "Lina", lina_start, "left", 34.0, 0.0, {"hunger": 0.4, "energy": 0.2, "social": 0.3, "fun": 0.3})
	sim.snapshot_chunk_npc(&"village", "Lina", lina_start, "left", {"hunger": 0.4, "energy": 0.2, "social": 0.3, "fun": 0.3}, true)
	var d0: float = lina_start.distance_to(lina_goal)
	sim.step_background(2.5, 10.0, 0, false)
	var rec_after: Dictionary = sim.get_chunk_record(&"village", "Lina")
	var pos_after: Vector2 = rec_after["world_pos"] as Vector2
	var d1: float = pos_after.distance_to(lina_goal)
	_assert(d1 < d0 - 40.0 and d1 > 10.0, "Tahap 3: unloaded NPC walks gradually off-screen without teleporting (d0=%.1f -> d1=%.1f)" % [d0, d1])

	# 3. Komuter lintas distrik benar-benar menyeberangi batas kakademi -> kpasar
	_assert(sim.all_commuter_ids().size() == 5, "Tahap 3: 5 cross-district city commuters initialized")
	sim._init_commuters(9.0, 0)
	var nadia_9: Vector2 = sim.get_commuter_state(&"KomuterPelajarNadia")["world_pos"] as Vector2
	_assert(WorldLayout.region_at(nadia_9) == &"kakademi", "Tahap 3: Nadia starts morning classes in kakademi")
	for _s: int in 45:
		sim.step_background(1.0, 12.5, 0, false)
	var nadia_12: Vector2 = sim.get_commuter_state(&"KomuterPelajarNadia")["world_pos"] as Vector2
	_assert(WorldLayout.region_at(nadia_12) == &"kpasar", "Tahap 3: Nadia physically walks across district border into kpasar for lunch")

	# 4. Integrasi penuh BenuaWorld: persistensi chunk load/unload & spawn/despawn 2-lapisan komuter
	if gs != null:
		gs.world_hour = 12.5
		gs.set_world_day(2)
	var bw: BenuaWorld = BenuaWorld.new()
	root.add_child(bw)
	bw.start_at(&"village", &"default")
	var vil_chunk: Node2D = bw._loaded_chunks.get(&"village", null) as Node2D
	var lina_node: NpcActor = vil_chunk.get_node_or_null(^"YSorted/Lina") as NpcActor if vil_chunk != null else null
	_assert(lina_node != null and bw.get_npc_world_sim() != null, "Tahap 3: BenuaWorld attaches NpcWorldSim and tracks village NPCs")
	if lina_node != null and lina_node._life != null:
		var custom_pos: Vector2 = vil_origin + Vector2(520.0, 350.0)
		lina_node.global_position = custom_pos
		lina_node._life.needs["hunger"] = 0.77
		# Pindah jauh ke Pasar Lumina (membongkar village & memuat kpasar)
		bw.teleport_player_to(&"kpasar", &"default")
		_assert(not bw._loaded_chunks.has(&"village"), "Tahap 3: village chunk unloads when player moves to kpasar")
		var saved_rec: Dictionary = bw.get_npc_world_sim().get_chunk_record(&"village", "Lina")
		_assert(not saved_rec.is_empty() and not bool(saved_rec.get("is_high_fi", true)), "Tahap 3: unloaded Lina transitions to low-fi background record")
		_assert(absf(float((saved_rec.get("needs", {}) as Dictionary).get("hunger", 0.0)) - 0.77) < 0.05, "Tahap 3: Lina's needs snapshot persists on chunk unload")

		# Di kpasar jam 12:30, komuter yang sedang berada di kpasar otomatis spawn menjadi NpcActor aktif
		bw._update_npc_world_sim(0.6, bw.get_player().global_position)
		var spawned_commuters: Dictionary = bw.get_active_commuters()
		_assert(spawned_commuters.size() >= 2, "Tahap 3: nearby cross-district commuters spawn live in kpasar (count=%d)" % spawned_commuters.size())
		for cid_k: Variant in spawned_commuters.keys():
			var ca: NpcActor = spawned_commuters[cid_k] as NpcActor
			_assert(ca != null and ca.is_commuter() and ca.dialogue != null and not ca.get_current_activity().is_empty(),
				"Tahap 3: live commuter %s has route activity and dialogue" % String(cid_k))

		# Kembali ke desa: komuter kota despawn ke low-fi, dan Lina dipulihkan ke posisi persistennya (bukan reset)
		bw.teleport_player_to(&"village", &"default")
		bw._update_npc_world_sim(0.6, bw.get_player().global_position)
		_assert(bw.get_active_commuters().is_empty(), "Tahap 3: city commuters despawn cleanly to low-fi when player returns to village")
		var vil_chunk2: Node2D = bw._loaded_chunks.get(&"village", null) as Node2D
		var lina_node2: NpcActor = vil_chunk2.get_node_or_null(^"YSorted/Lina") as NpcActor if vil_chunk2 != null else null
		_assert(lina_node2 != null and lina_node2.global_position.distance_to(custom_pos) < 40.0,
			"Tahap 3: reloaded Lina restores persisted position without snapping back to spawn")
		_assert(lina_node2 != null and lina_node2._life != null and float(lina_node2._life.needs.get("hunger", 0.0)) >= 0.70,
			"Tahap 3: reloaded Lina keeps persisted needs across chunk reload")

	bw.cleanup()
	root.remove_child(bw)
	bw.free()
	if gs != null:
		gs.reset()
	_sections_done += 1



func _test_t21_t25_r05_r06b_batch() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	if gs == null:
		return

	# 1. T-21: Pintu & titik kembalian Desa Lumina, Danau, & Gerbang Kota selaras persis
	var v_ps: PackedScene = _load_res("res://maps/village.tscn") as PackedScene
	if v_ps != null:
		var v_i: Node2D = v_ps.instantiate() as Node2D
		var dh: Node2D = v_i.get_node_or_null("DoorHome") as Node2D
		var fh: Node2D = v_i.get_node_or_null(^"SpawnPoints/FromHome") as Node2D
		var dl: Node2D = v_i.get_node_or_null("DoorLinaHome") as Node2D
		var fl: Node2D = v_i.get_node_or_null(^"SpawnPoints/FromLinaHome") as Node2D
		_assert(dh != null and fh != null and absf(dh.position.x - fh.position.x) <= 2.0 and dh.position.y < fh.position.y,
			"T-21: DoorHome aligns with FromHome on HouseArka doorway")
		_assert(dl != null and fl != null and dl.position.y >= 178.0 and absf(dl.position.x - fl.position.x) <= 2.0,
			"T-21: DoorLinaHome sits outside HouseDarto collider and aligns with FromLinaHome")
		v_i.free()

	# 2. T-25: Rahasia Balik Kanopi (forest/deepwood) & Batu Retak 2-Hit Gua Batu
	gs.reset()
	var fc: Node2D = Node2D.new()
	var fy: Node2D = Node2D.new()
	fy.name = "YSorted"
	fc.add_child(fy)
	root.add_child(fc)
	WorldSecretsSpawner.attach_to_region(fc, &"forest")
	WorldSecretsSpawner.attach_to_region(fc, &"deepwood")
	_assert(fy.get_node_or_null("ForestCanopyChest") != null and fy.get_node_or_null("DeepwoodCanopyChest") != null,
		"T-25: WorldSecretsSpawner spawns hidden canopy chests in forest and deepwood")
	root.remove_child(fc)
	fc.free()

	var cave_box: Node2D = Node2D.new()
	var cave_y: Node2D = Node2D.new()
	cave_y.name = "YSorted"
	cave_box.add_child(cave_y)
	root.add_child(cave_box)
	WorldSecretsSpawner.attach_standalone_map(cave_box, "res://maps/cave.tscn")
	var cw: DestructibleProp = cave_y.get_node_or_null("CaveCrackedWall") as DestructibleProp
	var c_ch: ChestProp = cave_y.get_node_or_null("CaveCrackedSecretChest") as ChestProp
	_assert(cw != null and c_ch != null and not cw.is_broken() and not c_ch.visible,
		"T-25: CaveCrackedWall starts intact and conceals CaveCrackedSecretChest")
	if cw != null:
		cw._on_hurt(null)
		_assert(not cw.is_broken() and not c_ch.visible, "T-25: Cracked boulder requires 2 hits before shattering")
		cw._on_hurt(null)
		_assert(cw.is_broken() and c_ch.visible and bool(gs.get_flag(&"cave_cracked_wall_broken", false)),
			"T-25: Second hit shatters CaveCrackedWall, sets flag, and reveals hidden chest")
	root.remove_child(cave_box)
	cave_box.free()

	# 3. R-05: Pin Lokasi NPC Real-Time di Peta Benua + Toggle + Save/Load
	gs.reset()
	gs.world_hour = 10.0
	gs.mark_map_visited("res://maps/forest.tscn")
	gs.mark_map_visited("res://maps/lake.tscn")
	var wmc: WorldMapCanvas = WorldMapCanvas.new()
	root.add_child(wmc)
	var m_on: Array[Dictionary] = wmc.get_live_npc_markers()
	_assert(m_on.size() >= 5, "R-05: WorldMapCanvas resolves live NPC markers for village + visited regions (%d)" % m_on.size())
	var has_lina: bool = false
	for mk: Dictionary in m_on:
		if (mk["id"] as StringName) == &"Lina" and not str(mk.get("activity", "")).is_empty():
			has_lina = true
	_assert(has_lina, "R-05: Lina live marker carries real-time schedule activity")
	gs.show_map_npcs = false
	_assert(wmc.get_live_npc_markers().is_empty(), "R-05: Toggling show_map_npcs OFF hides all NPC map pins")
	if sv != null:
		var r5dir: String = "user://test_saves_r05"
		sv.delete_slot(3, r5dir)
		_assert(sv.save_slot(3, r5dir), "R-05: save_slot persists show_map_npcs")
		gs.reset()
		_assert(sv.load_slot(3, r5dir) and not gs.show_map_npcs, "R-05: show_map_npcs=false restores across save/load")
		sv.delete_slot(3, r5dir)
	root.remove_child(wmc)
	wmc.free()

	# 4. R-06b: Jurnal 3 Lapis Misteri & Misi Non-Bos Baru (19 total misi)
	gs.reset()
	_assert(QuestDatabase.QUESTS.size() == 19, "R-06b: QuestDatabase defines 19 total quests")
	var nb_q: Array[Dictionary] = QuestDatabase.quests_for_layer(&"non_boss")
	var bn_q: Array[Dictionary] = QuestDatabase.quests_for_layer(&"bounty")
	_assert(nb_q.size() + bn_q.size() == QuestDatabase.QUESTS.size() and nb_q.size() >= 12,
		"R-06b: Non-boss and bounty layers cleanly partition all quests")
	gs.set_flag(&"curio_bottle_2", true)
	gs.set_flag(&"cave_cracked_wall_broken", true)
	gs.set_flag(&"forest_canopy_secret", true)
	var snap_q: Dictionary = gs.quest_snapshot()
	_assert(QuestDatabase.is_completed(QuestDatabase.get_quest(&"sq_botol_danau"), snap_q),
		"R-06b: sq_botol_danau completes when a curio lore bottle is fished")
	_assert(QuestDatabase.is_completed(QuestDatabase.get_quest(&"sq_retakan_gua"), snap_q),
		"R-06b: sq_retakan_gua completes when CaveCrackedWall is shattered")
	var mt: Dictionary = QuestDatabase.mystery_tracker(gs)
	_assert(int(mt["bottles"]) == 1 and int(mt["secrets"]) == 2,
		"R-06b: mystery_tracker tracks lore bottles and canopy/cave secrets")

	var jrn_ps: PackedScene = _load_res("res://ui/journal_menu.tscn") as PackedScene
	if jrn_ps != null:
		var jm: JournalMenu = jrn_ps.instantiate() as JournalMenu
		root.add_child(jm)
		jm._switch_tab("quests")
		var fb: Node = jm.list_box.get_node_or_null("QuestFilterBar")
		_assert(fb != null and fb.get_child_count() == 4, "R-06b: JournalMenu Quests tab renders 4-button 3-layer filter bar")
		jm._set_quest_filter(&"mystery")
		_assert(jm.list_box.get_child_count() >= 5, "R-06b: Mystery filter displays Layer 1 immediate + Layer 3 continent mystery tracker")
		jm._close()
		root.remove_child(jm)
		jm.free()
		paused = false

	gs.reset()
	_sections_done += 1



func _test_r3_and_t6_biome_audio_footsteps() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var aud: AudioService = AudioService.ref
	if gs == null or aud == null:
		return

	# 1. R3: clear_map_pin() TIDAK boleh mengubah kembali show_map_npcs
	gs.reset()
	gs.show_map_npcs = false
	gs.set_map_pin(Vector2(1800.0, 1200.0))
	gs.clear_map_pin()
	_assert(not gs.map_pin_active and not gs.show_map_npcs, "R3: clear_map_pin keeps show_map_npcs=false untouched")

	# 2. T6: Seluruh profil ambience bioma tersintesis mulus (termasuk snow, lake, river, deepwood, village, indoor_temple)
	for prof: StringName in [
		&"snow", &"lake", &"river", &"deepwood", &"forest", &"meadow", &"village",
		&"city", &"market", &"academy", &"swamp", &"cave", &"indoor_hearth",
		&"indoor_temple", &"indoor_rain", &"night",
	]:
		var wav: AudioStreamWAV = aud._synth_ambience(prof)
		_assert(wav != null and wav.data.size() > 1000 and wav.loop_mode == AudioStreamWAV.LOOP_FORWARD,
			"T6: ambience '%s' synthesizes valid looping WAV" % String(prof))

	# Routing ambience deterministik untuk bioma utama siang & malam
	_assert(AudioService.ambience_id_for_map("res://maps/snow.tscn", 11.0, false) == &"snow", "T6: snow daytime uses snow ambience")
	_assert(AudioService.ambience_id_for_map("res://maps/snow.tscn", 22.0, false) == &"snow", "T6: snow night keeps snow ambience (no summer crickets)")
	_assert(AudioService.ambience_id_for_map("res://maps/lake.tscn", 11.0, false) == &"lake", "T6: lake uses calm lakeside ambience")
	_assert(AudioService.ambience_id_for_map("res://maps/river.tscn", 11.0, false) == &"river", "T6: river uses flowing stream ambience")
	_assert(AudioService.ambience_id_for_map("res://maps/deepwood.tscn", 11.0, false) == &"deepwood", "T6: deepwood uses hush deep-forest ambience")
	_assert(AudioService.ambience_id_for_map("res://maps/village.tscn", 11.0, false, false) == &"village", "T6: village regular day uses village ambience")
	_assert(AudioService.ambience_id_for_map("res://maps/village.tscn", 11.0, false, true) == &"market", "T6: village Market Day uses market ambience")
	_assert(AudioService.ambience_id_for_map("res://maps/meadow.tscn", 11.0, false) == &"meadow", "T6: meadow uses breezy meadow ambience")
	_assert(AudioService.ambience_id_for_map("res://maps/kgate.tscn", 11.0, false) == &"city", "T6: kgate uses city ambience")
	_assert(AudioService.ambience_id_for_map("res://maps/interiors/temple.tscn", 11.0, false, false, true) == &"indoor_temple", "T6: temple uses indoor_temple hum")
	_assert(AudioService.ambience_id_for_map("res://maps/interiors/clinic_kitchen.tscn", 11.0, false, false, true) == &"indoor_hearth", "T6: clinic_kitchen uses indoor_hearth")
	_assert(AudioService.ambience_id_for_map("res://maps/interiors/home_gallery.tscn", 11.0, true, false, true) == &"indoor_rain", "T6: home_gallery raining uses indoor_rain")

	# 3. T6: Semua 8 bank langkah permukaan punya 3 variasi WAV di AudioStreamRandomizer
	for surf: StringName in [&"dirt", &"grass", &"stone", &"water", &"sand", &"snow", &"wood", &"swamp"]:
		var rnd: AudioStreamRandomizer = aud._sfx_bank.get(StringName("step_%s" % surf), null) as AudioStreamRandomizer
		_assert(rnd != null and rnd.streams_count == 3, "T6: step_%s has 3 acoustic variants" % String(surf))

	# 4. T6: Deteksi permukaan adaptif (jembatan, dermaga, genangan gua, genangan hujan, interior batu/pasir/kayu)
	var pl_ps: PackedScene = _load_res("res://systems/player/player.tscn") as PackedScene
	if pl_ps != null:
		var pl: Player = pl_ps.instantiate() as Player
		root.add_child(pl)
		# Jembatan kayu resmi (BridgesData) di snow -> &"wood"
		var snow_stub: Node2D = Node2D.new()
		snow_stub.set_meta("region_id", "snow")
		_assert(pl.detect_surface_at(Vector2(700.0, 850.0), snow_stub) == &"wood", "T6: BridgesData wooden bridge returns wood surface")
		# Dermaga kayu DockBoatRig -> &"wood"
		var dock_rig: DockBoatRig = DockBoatRig.new()
		dock_rig.position = Vector2(300.0, 300.0)
		dock_rig.configure(Vector2(24.0, 20.0), false, 0.0, true)
		snow_stub.add_child(dock_rig)
		_assert(pl.detect_surface_at(Vector2(324.0, 320.0), snow_stub) == &"wood", "T6: DockBoatRig wooden pier returns wood surface")
		snow_stub.free()

		# Genangan gua CaveAtmosphereFx.DRIP_PUDDLES -> &"water", lantai gua lain -> &"stone"
		gs.is_indoor = false
		gs.is_dark_cave = true
		gs.current_map = "res://maps/cave.tscn"
		var cave_pd: Vector2 = (CaveAtmosphereFx.DRIP_PUDDLES[0] as Dictionary)["pos"] as Vector2
		_assert(pl.detect_surface_at(cave_pd) == &"water", "T6: Cave drip puddle returns water surface")
		_assert(pl.detect_surface_at(Vector2(500.0, 500.0)) == &"stone", "T6: Dry cave floor returns stone surface")
		var cave_stub: Node2D = Node2D.new()
		cave_stub.set_meta("is_dark_cave", true)
		_assert(pl.detect_surface_at(cave_pd, cave_stub) == &"water", "T6: Cave drip puddle with explicit map_context returns water surface")
		cave_stub.free()

		# Interior batu/pasir/kayu
		gs.is_dark_cave = false
		gs.is_indoor = true
		gs.current_map = "res://maps/interiors/arena.tscn"
		_assert(pl.detect_surface_at(Vector2(220.0, 170.0)) == &"sand", "T6: Arena sand duel ring returns sand surface")
		_assert(pl.detect_surface_at(Vector2(40.0, 170.0)) == &"stone", "T6: Arena outer stone ring returns stone surface")
		gs.current_map = "res://maps/interiors/balai_dewan.tscn"
		_assert(pl.detect_surface_at(Vector2(160.0, 160.0)) == &"stone", "T6: Balai Dewan stone hall returns stone surface")
		gs.current_map = "res://maps/interiors/home_gallery.tscn"
		_assert(pl.detect_surface_at(Vector2(120.0, 120.0)) == &"wood", "T6: Home Gallery wooden loft returns wood surface")

		# Genangan hujan aktif RainPuddles.is_puddle_at
		var found_puddle: bool = false
		for cx_i: int in 20:
			var h_c: int = RainPuddles._cell_hash(cx_i, 0)
			if (h_c % 100) < 34:
				var px_c: float = float(cx_i) * RainPuddles.CELL_SIZE + 18.0 + float((h_c / 7) % 60)
				var py_c: float = 18.0 + float((h_c / 61) % 60)
				_assert(RainPuddles.is_puddle_at(Vector2(px_c, py_c), 0.8), "T6: RainPuddles.is_puddle_at detects active rain puddle center")
				_assert(not RainPuddles.is_puddle_at(Vector2(px_c, py_c), 0.0), "T6: RainPuddles.is_puddle_at returns false when dry")
				found_puddle = true
				break
		_assert(found_puddle, "T6: Deterministic rain puddle test cell located")

		root.remove_child(pl)
		pl.free()

	# 5. Aturan 6 AGENTS.md: nol playback aktif di audio driver Dummy (bebas playback leak)
	aud.play_footstep(&"snow", true)
	aud.play_footstep(&"water", false)
	aud._refresh_ambience()
	if AudioServer.get_driver_name() == "Dummy":
		var any_playing: bool = aud._active.playing or aud._ambience_a.playing or aud._ambience_b.playing
		for sp_p: AudioStreamPlayer in aud._sfx_pool:
			if sp_p.playing:
				any_playing = true
		_assert(not any_playing, "T6: AudioService triggers 0 active playback leaks on Dummy headless driver")

	gs.reset()
	_sections_done += 1


func _test_tahap4_witchbrook_academy() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()
	NpcLife.clear_all()

	# 1. LivedInPropsRig: sepatu depan pintu ikut NpcLife/jam/hujan, kafe & jemuran reaktif cuaca
	var dorm_w: Dictionary = NpcLifeSpotDatabase.find_spot("kakademi", "acad_dorm_w")
	_assert(not dorm_w.is_empty(), "Tahap4: acad_dorm_w spot exists")
	_assert(LivedInPropsRig.compute_door_boots("kakademi", dorm_w, 11.0, 0.0) == 0,
		"Tahap4: doorstep boots disappear midday when nobody is inside")
	NpcLife.reserve("kakademi", dorm_w, 0, 9001)
	NpcLife.reserve("kakademi", dorm_w, 1, 9002)
	_assert(LivedInPropsRig.compute_door_boots("kakademi", dorm_w, 11.0, 0.0) == 2,
		"Tahap4: doorstep boots reflect actual NpcLife occupants inside dorm")
	NpcLife.clear_all()
	_assert(LivedInPropsRig.compute_door_boots("kakademi", dorm_w, 23.0, 0.0) == 2,
		"Tahap4: dorm doorstep shows sleeping boots at night")
	_assert(LivedInPropsRig.compute_door_boots("kakademi", dorm_w, 14.0, 0.6) == 1,
		"Tahap4: doorstep shows rain wellies during heavy rain")
	_assert(LivedInPropsRig.is_cafe_served(12.5, 0.0) and not LivedInPropsRig.is_cafe_served(12.5, 0.6),
		"Tahap4: academy cafe tea service pauses during heavy rain")
	_assert(LivedInPropsRig.is_cafe_candle_lit(18.5, 0.0) and not LivedInPropsRig.is_cafe_candle_lit(10.0, 0.0),
		"Tahap4: cafe table candles light at dusk/evening")
	_assert(LivedInPropsRig.is_clothesline_hung(11.0, 0.0, 0.0) and not LivedInPropsRig.is_clothesline_hung(11.0, 0.25, 0.1),
		"Tahap4: villager clothesline is pulled in once rain begins")

	# 2. AcademyAtmosphereRig: rune praktikum, fairy lights, kunang-kunang, & burung bertengger
	_assert(AcademyAtmosphereRig.practice_rune_alpha(10.5, true, 0.0) > 0.5,
		"Tahap4: practice runes glow brightly on sunny study day")
	_assert(AcademyAtmosphereRig.practice_rune_alpha(10.5, false, 0.0) <= 0.15,
		"Tahap4: practice runes dim on weekend/holiday")
	_assert(AcademyAtmosphereRig.practice_rune_alpha(22.0, true, 0.0) <= 0.15,
		"Tahap4: practice runes dim at night")
	_assert(AcademyAtmosphereRig.practice_rune_alpha(10.5, true, 0.6) <= 0.15,
		"Tahap4: practice runes dim in heavy rain")
	_assert(AcademyAtmosphereRig.fairy_light_strength(12.0, 0.0, false) == 0.0,
		"Tahap4: fairy lights stay off on sunny noon")
	_assert(AcademyAtmosphereRig.fairy_light_strength(20.0, 0.0, false) >= 0.95,
		"Tahap4: fairy lights glow brightly at night")
	_assert(AcademyAtmosphereRig.fairy_light_strength(17.3, 0.0, true) > AcademyAtmosphereRig.fairy_light_strength(17.3, 0.0, false),
		"Tahap4: fairy lights get warm boost on special/weekend days")
	_assert(AcademyAtmosphereRig.firefly_visibility(21.0, 0.0) == 1.0 and AcademyAtmosphereRig.firefly_visibility(21.0, 0.5) == 0.0,
		"Tahap4: academy fireflies appear on clear nights and hide in rain")

	# Integrasi WorldEnvBinder ke kakademi.tscn (idempoten + burung kaget)
	var acad_ps: PackedScene = _load_res("res://maps/kakademi.tscn") as PackedScene
	if acad_ps != null:
		var acad: Node2D = acad_ps.instantiate() as Node2D
		root.add_child(acad)
		WorldEnvBinder.attach_to_region(acad, &"kakademi")
		WorldEnvBinder.attach_to_region(acad, &"kakademi")
		var lrig: LivedInPropsRig = acad.get_node_or_null(^"LivedInPropsRig") as LivedInPropsRig
		var arig: AcademyAtmosphereRig = acad.get_node_or_null(^"AcademyAtmosphereRig") as AcademyAtmosphereRig
		_assert(lrig != null and lrig.get_door_count() >= 2 and lrig.get_cafe_count() >= 2 and lrig.get_garden_count() >= 1,
			"Tahap4: LivedInPropsRig attaches cleanly to kakademi with dorms, cafes, and herb garden")
		_assert(arig != null and arig.get_perched_bird_count() == AcademyAtmosphereRig.BIRD_PERCHES.size(),
			"Tahap4: AcademyAtmosphereRig spawns perched campus birds")
		if arig != null:
			var before_b: int = arig.get_perched_bird_count()
			var startled: int = arig.trigger_bird_startle_near(Vector2(535.0, 598.0))
			_assert(startled >= 1 and arig.get_perched_bird_count() == before_b - startled,
				"Tahap4: perched terrace bird startles and flies away when player approaches")
		root.remove_child(acad)
		acad.free()

	# 3. Gelembung emosi kompak & aktivitas belajar murid
	var bub: NpcChatBubble = NpcChatBubble.new()
	root.add_child(bub)
	bub.show_emote_only(&"constellation", 2.0)
	_assert(bub.is_emote_only() and bub.get_current_emote() == &"constellation",
		"Tahap4: NpcChatBubble supports compact emote-only mode")
	bub.hide_bubble()
	_assert(not bub.is_emote_only(), "Tahap4: hide_bubble resets emote-only state")
	root.remove_child(bub)
	bub.free()

	var c_pond: Dictionary = NpcActor.pick_academy_study_cue("acad_star_pond", "idle", 1)
	var c_herb: Dictionary = NpcActor.pick_academy_study_cue("acad_herb_garden", "water", 2)
	var c_lib: Dictionary = NpcActor.pick_academy_study_cue("acad_library", "read", 0)
	var c_rune: Dictionary = NpcActor.pick_academy_study_cue("acad_main_plaza", "idle", 0)
	_assert(c_pond["emote"] == &"constellation" and c_herb["emote"] == &"herb" and c_lib["emote"] == &"book" and c_rune["emote"] == &"magic",
		"Tahap4: academy study cues map spots/poses to Witchbrook-style emotes")

	# 4. ArchiveLibraryDatabase & ArchiveInteriorRig (log peminjam terakhir & bebas en-dash U+2013)
	for aid: StringName in ArchiveLibraryDatabase.ARCHIVE_IDS:
		_assert(ArchiveLibraryDatabase.is_archive_id(aid), "Tahap4: archive id %s recognized" % String(aid))
		for ri: int in 3:
			var pgs: PackedStringArray = ArchiveLibraryDatabase.build_pages(aid, gs, &"clear", ri)
			_assert(pgs.size() >= 2, "Tahap4: archive %s produces multi-page content" % String(aid))
			for ln: String in pgs:
				_assert(not ln.contains("\u2013"), "Tahap4: archive text free of unsupported en-dash U+2013")
	var rain_desk: PackedStringArray = ArchiveLibraryDatabase.build_pages(&"archive_loan_desk", gs, &"rain", 0)
	_assert(rain_desk.size() >= 3 and rain_desk[2].to_lower().contains("hujan"),
		"Tahap4: archive loan desk reflects rain weather note")

	var ar_rig: ArchiveInteriorRig = ArchiveInteriorRig.new()
	ar_rig.configure(true)
	root.add_child(ar_rig)
	for spec: Dictionary in ArchiveInteriorRig.INTERACT_SPECS:
		var rp: ReadableProp = ar_rig.get_node_or_null(NodePath(str(spec["name"]))) as ReadableProp
		_assert(rp != null and ArchiveLibraryDatabase.is_archive_id(rp.board_id),
			"Tahap4: ArchiveInteriorRig mounts interactive shelf/desk %s" % str(spec["name"]))
	root.remove_child(ar_rig)
	ar_rig.free()

	gs.reset()
	NpcLife.clear_all()
	_sections_done += 1

extends SceneTree

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL: %s[/color]" % msg)


func _process(_d: float) -> bool:
	if _ran:
		return true
	_ran = true
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref

	# 1. Validasi lokalisasi baru & bebas U+2013
	var loc_keys: Array[String] = [
		"guild_rank_1", "guild_rank_2", "guild_rank_3", "guild_rank_4",
		"ui_board_commissions_header", "ui_comm_deliver_btn",
		"comm_village_ore_name", "comm_daily_angler_name", "comm_daily_patrol_name",
		"ui_caravan_tab_travel", "ui_caravan_tab_trade", "barter_market_special_name",
		"ui_forge_rune_header", "rune_keen_name", "rune_arcane_name", "rune_gale_name",
		"rune_bastion_name", "rune_vitality_name", "rune_ward_name",
		"ui_codex_filter_all", "ui_codex_filter_atlas", "ui_atlas_header",
		"atlas_ms_4_name", "atlas_ms_10_name", "atlas_ms_16_name",
		"atlas_village_lore", "atlas_meadow_lore", "atlas_cave_lore", "atlas_kbawah_lore",
	]
	for lk: String in loc_keys:
		var tr_val: String = TranslationServer.translate(lk)
		_assert(tr_val != lk and not tr_val.contains(char(0x2013)), "Valid localization & 0 U+2013: %s" % lk)

	# 2. Asersi ukuran koleksi lama tetap utuh
	_assert(QuestDatabase.QUESTS.size() == 19, "QuestDatabase.QUESTS stays 19")
	_assert(CaravanDatabase.STOPS.size() == 5, "CaravanDatabase.STOPS stays 5")
	_assert(CookingDatabase.MEALS.size() == 4, "CookingDatabase.MEALS stays 4")

	# 3. Uji GuildCommissionDatabase & QuestOfferModal + WartaLuminaDatabase
	if gs != null:
		gs.reset()
		gs.world_day = 2
		var c_day2_a: Array[Dictionary] = GuildCommissionDatabase.daily_commissions_for(&"board_village", gs)
		var c_day2_b: Array[Dictionary] = GuildCommissionDatabase.daily_commissions_for(&"board_village", gs)
		_assert(c_day2_a.size() == 2 and (c_day2_a[0]["id"] as StringName) == (c_day2_b[0]["id"] as StringName) and (c_day2_a[0]["id"] as StringName) != (c_day2_a[1]["id"] as StringName),
			"GuildCommissionDatabase deterministically selects 2 distinct daily commissions")

		# Uji deliver_item (comm_village_ore: 2 ore) + bonus Hari Pasar (+25% emas)
		var tmpl_ore: Dictionary = GuildCommissionDatabase.get_template(&"comm_village_ore")
		_assert(GuildCommissionDatabase.effective_gold(tmpl_ore, false) == 48 and GuildCommissionDatabase.effective_gold(tmpl_ore, true) == 60,
			"GuildCommissionDatabase applies +25% Market Day gold bonus (48G -> 60G)")
		gs.world_day = 7  # Hari Pasar
		gs.add_item(&"ore", 3)
		var gold_0: int = gs.gold
		var cl_ore: Dictionary = GuildCommissionDatabase.claim_commission(gs, &"comm_village_ore")
		_assert(bool(cl_ore.get("ok", false)) and InventoryLogic.count_item(gs.inventory, &"ore") == 1 and gs.gold == gold_0 + 60,
			"Claiming deliver_item commission consumes 2 ore and grants Market Day 60 G")
		var cl_ore_dup: Dictionary = GuildCommissionDatabase.claim_commission(gs, &"comm_village_ore")
		_assert(not bool(cl_ore_dup.get("ok", false)), "Same commission cannot be claimed twice on same day")

		# Uji daily_stat (comm_daily_angler: +2 fish_count sejak accept)
		gs.fish_count = 5
		_assert(GuildCommissionDatabase.accept_commission(gs, &"comm_daily_angler"), "Accepts daily_stat commission")
		_assert(not bool(GuildCommissionDatabase.claim_commission(gs, &"comm_daily_angler").get("ok", false)),
			"Cannot claim daily_stat before catching 2 new fish")
		gs.fish_count = 7
		var cl_fish: Dictionary = GuildCommissionDatabase.claim_commission(gs, &"comm_daily_angler")
		_assert(bool(cl_fish.get("ok", false)) and GuildCommissionDatabase.completed_total(gs) == 2,
			"Claims daily_stat commission after +2 fish_count")

		# Naikkan ke >= 3 untuk cek gelar Perintis Jalur & berita WartaLuminaDatabase
		gs.add_item(&"fish", 2)
		var cl_vfish: Dictionary = GuildCommissionDatabase.claim_commission(gs, &"comm_village_fish")
		_assert(bool(cl_vfish.get("ok", false)) and GuildCommissionDatabase.rank_title_for(GuildCommissionDatabase.completed_total(gs)) == TranslationServer.translate("guild_rank_2"),
			"3 completed commissions promote player to Perintis Jalur")
		var news_w7: Array[String] = WartaLuminaDatabase._world_progress_news(gs)
		var has_guild_news: bool = false
		for nw: String in news_w7:
			if nw.contains("Kabar Serikat"):
				has_guild_news = true
		_assert(has_guild_news, "WartaLuminaDatabase publishes guild commission news at >= 3 completions")

	# 4. Uji CaravanTradeDatabase & CaravanModal (default tab travel + switch ke trade)
	if gs != null:
		gs.reset()
		gs.gold = 150
		gs.world_day = 7  # Hari Pasar (membuka Lot Ekspedisi Hari Pasar)
		gs.add_item(&"fish", 2)
		gs.add_item(&"ore", 1)
		var cvm: CaravanModal = CaravanModal.new()
		root.add_child(cvm)
		cvm._on_caravan_requested(&"meadow", "Kusir")
		_assert(cvm.get_active_tab() == &"travel", "CaravanModal defaults to travel tab for backward compatibility")
		cvm.switch_tab(&"trade")
		_assert(cvm.get_active_tab() == &"trade", "CaravanModal switches cleanly to trade tab")
		var bread_0: int = InventoryLogic.count_item(gs.inventory, &"bread_mila")
		_assert(cvm.trade_offer(&"barter_mdw_fish_bread"), "Executes meadow fish-for-bread caravan barter")
		_assert(InventoryLogic.count_item(gs.inventory, &"fish") == 0 and InventoryLogic.count_item(gs.inventory, &"bread_mila") == bread_0 + 2,
			"Caravan barter deducts 2 fish and grants +2 bread_mila")
		_assert(not cvm.trade_offer(&"barter_mdw_fish_bread"), "Daily caravan barter quota prevents duplicate trade on same day")
		_assert(cvm.trade_offer(&"barter_market_special_name") == false and cvm.trade_offer(&"barter_market_day_special"),
			"Executes Market Day special caravan lot")
		cvm.close_modal()
		root.remove_child(cvm)
		cvm.free()

	# 5. Uji ForgeRuneDatabase + CraftLogic + InventoryMenu.compute_equip_deltas + Persistensi Save v4
	if gs != null:
		gs.reset()
		gs.gold = 400
		gs.owned_weapons.append(&"iron_sword")
		gs.owned_weapons.append(&"steel_sword")
		gs.equipped_weapon_id = &"iron_sword"
		gs.owned_armors.append(&"iron_chainmail")
		gs.equipped_armor_id = &"iron_chainmail"
		gs.add_item(&"shard", 5)
		gs.add_item(&"jelly", 3)
		gs.add_item(&"honey", 4)
		gs.add_item(&"ore", 5)
		gs.add_item(&"tusk", 3)

		var atk_base: int = gs.total_attack()
		var mag_base: int = gs.total_magic()
		var def_base: int = gs.total_defense()
		var hp_base: int = gs.total_max_hp()

		# Bangun workshop untuk menguji diskon -20% emas ukiran rune (75G -> 60G)
		gs.homestead_upgrades.append(&"workshop")
		var spec_arc: Dictionary = ForgeRuneDatabase.get_weapon_rune_spec(&"rune_arcane")
		_assert(ForgeRuneDatabase.effective_gold_cost(gs, spec_arc) == 60, "Workshop upgrade grants -20% gold discount on rune inscription (75G -> 60G)")

		var atk_ws: int = gs.total_attack()
		_assert(ForgeRuneDatabase.inscribe_rune(gs, "weapon", &"iron_sword", &"rune_arcane"), "Inscribes rune_arcane on iron_sword")
		_assert(gs.total_attack() == atk_ws + 1 and gs.total_magic() == mag_base + 3,
			"rune_arcane adds +1 ATK and +3 MAG to non-magic iron_sword via CraftLogic")
		_assert(ForgeRuneDatabase.inscribe_rune(gs, "armor", &"iron_chainmail", &"rune_vitality"), "Inscribes rune_vitality on iron_chainmail")
		_assert(gs.total_defense() == def_base + 1 and gs.total_max_hp() == hp_base + 20,
			"rune_vitality adds +1 DEF and +20 Max HP via CraftLogic")

		# Uji akurasi delta per-ID di InventoryMenu (iron_sword punya +1 ATK/+3 MAG rune, steel_sword belum ber-rune)
		var deltas_w: Dictionary = InventoryMenu.compute_equip_deltas(gs, &"steel_sword", "weapon")
		var w_iron: WeaponData = ItemDatabase.get_weapon(&"iron_sword")
		var w_steel: WeaponData = ItemDatabase.get_weapon(&"steel_sword")
		_assert(int(deltas_w["atk"]) == w_steel.damage_bonus - (w_iron.damage_bonus + 1) and int(deltas_w["mag"]) == -3,
			"InventoryMenu.compute_equip_deltas accurately accounts for per-weapon rune bonuses")

		# Uji persistensi Save/Load v4
		if sv != null:
			var test_dir: String = "user://test_saves_w7"
			DirAccess.make_dir_recursive_absolute(test_dir)
			_assert(sv.save_slot(91, test_dir), "Saves slot with inscribed runes")
			gs.reset()
			_assert(gs.total_attack() == atk_base - ItemDatabase.get_weapon(&"iron_sword").damage_bonus, "Reset clears rune bonuses cleanly")
			_assert(sv.load_slot(91, test_dir), "Loads slot with inscribed runes")
			_assert(ForgeRuneDatabase.get_weapon_rune_id(gs, &"iron_sword") == &"rune_arcane" and ForgeRuneDatabase.get_armor_rune_id(gs, &"iron_chainmail") == &"rune_vitality",
				"Weapon and armor runes persist across Save v4 round-trip")
			sv.delete_slot(91, test_dir)

	# 6. Uji RegionCodexDatabase & CodexFilterBar JournalMenu + Throttle 15 FPS WorldMapCanvas
	if gs != null:
		gs.reset()
		_assert(RegionCodexDatabase.ENTRIES.size() == 16, "RegionCodexDatabase catalogs all 16 continent & special locations")
		_assert(RegionCodexDatabase.visited_count(gs) == 1, "Fresh save starts with 1 visited region (village)")
		for pth: String in ["res://maps/forest.tscn", "res://maps/lake.tscn", "res://maps/meadow.tscn"]:
			gs.mark_map_visited(pth)
		_assert(RegionCodexDatabase.visited_count(gs) == 4 and RegionCodexDatabase.can_claim_milestone(gs, 4),
			"Visiting 4 regions unlocks first Cartographer milestone")
		var g_before_ms: int = gs.gold
		var ms_res: Dictionary = RegionCodexDatabase.claim_milestone(gs, 4)
		_assert(bool(ms_res.get("ok", false)) and gs.gold == g_before_ms + 60 and not RegionCodexDatabase.can_claim_milestone(gs, 4),
			"Cartographer milestone 4 awards +60G once")

		var jm_ps: PackedScene = ResourceLoader.load("res://ui/journal_menu.tscn") as PackedScene
		if jm_ps != null:
			var jm: JournalMenu = jm_ps.instantiate() as JournalMenu
			root.add_child(jm)
			jm._tab = "bestiary"
			jm.set_codex_filter(&"atlas")
			_assert(jm._codex_filter == &"atlas" and jm.list_box.get_child_count() >= 18,
				"JournalMenu CodexFilterBar renders filter bar + progress + 3 milestones + 16 region cards in Atlas view")
			root.remove_child(jm)
			jm.free()

		var wmc: WorldMapCanvas = WorldMapCanvas.new()
		wmc.visible = true
		root.add_child(wmc)
		wmc._ensure_marker_cache()
		var init_pois: int = wmc._cached_poi_markers.size()
		wmc.show_poi_markers = false
		wmc._ensure_marker_cache()
		_assert(init_pois > 0 and wmc._cached_poi_markers.is_empty(),
			"WorldMapCanvas marker cache invalidates immediately when show_poi_markers toggles")
		wmc._pulse_redraw_accum = 0.0
		wmc._process(0.016)
		_assert(wmc._pulse_redraw_accum > 0.015 and wmc._pulse_redraw_accum < WorldMapCanvas.PULSE_STEP,
			"WorldMapCanvas throttles pulse redraw accumulator to 15 FPS step")
		root.remove_child(wmc)
		wmc.free()
		gs.reset()

	print_rich("[b]Wave 7 Test Summary: %d passed, %d failed[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true

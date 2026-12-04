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


func _is_water_cell(root_node: Node2D, p: Vector2) -> bool:
	var wl: TileMapLayer = root_node.get_node_or_null("GroundWater") as TileMapLayer
	var gt: TileMapLayer = root_node.get_node_or_null("GroundTerrain") as TileMapLayer
	if wl != null and wl.get_cell_source_id(wl.local_to_map(wl.to_local(p))) != -1:
		return true
	if gt != null:
		var tc: Vector2i = Vector2i(floori(p.x / 16.0), floori(p.y / 16.0))
		if gt.get_cell_source_id(tc) != -1:
			var ac: Vector2i = gt.get_cell_atlas_coords(tc)
			if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
				return true
	return false


func _process(_d: float) -> bool:
	if _ran:
		return true
	_ran = true
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref

	# 1. Validasi 5 tekstur PNG baru (ukuran tepat & 0 piksel hitam #000000)
	var expected_tex: Array[Array] = [
		["res://assets/art/props/lake_mirror_lantern.png", Vector2i(22, 36)],
		["res://assets/art/props/river_fish_trap.png", Vector2i(28, 22)],
		["res://assets/art/props/river_drying_rack.png", Vector2i(34, 30)],
		["res://assets/art/props/swamp_ward_totem.png", Vector2i(24, 38)],
		["res://assets/art/props/road_aurel_pillar.png", Vector2i(26, 40)],
	]
	for item: Array in expected_tex:
		var pth: String = str(item[0])
		var exp_sz: Vector2i = item[1] as Vector2i
		var tex: Texture2D = ResourceLoader.load(pth) as Texture2D
		_assert(tex != null, "Wave 8 prop texture loads: %s" % pth)
		if tex != null:
			var img: Image = tex.get_image()
			_assert(Vector2i(img.get_width(), img.get_height()) == exp_sz, "Wave 8 prop size matches %s: %s" % [str(exp_sz), pth])
			var has_black: bool = false
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x, y)
					if c.a > 0.01 and c.r == 0.0 and c.g == 0.0 and c.b == 0.0:
						has_black = true
						break
			_assert(not has_black, "Wave 8 prop has 0 pure black pixels: %s" % pth)

	# 2. Validasi seluruh key lokalisasi baru bebas U+2013 & bintang
	var loc_keys: Array[String] = [
		"prompt_env_mirror_lantern", "prompt_env_fish_trap", "prompt_env_swamp_ward",
		"lake_poi_lantern_title", "dlg_lake_lantern_1", "msg_lake_lantern_all_blessed",
		"river_poi_trap_title", "dlg_river_trap_murky_1", "msg_river_trap_harvested",
		"swamp_poi_ward_title", "dlg_swamp_ward_1", "msg_swamp_ward_all_purified",
		"swamp_poi_sunken_title", "road_poi_edict_title", "road_poi_pillar_title",
		"angler_rank_1", "angler_rank_2", "angler_rank_3", "angler_rank_4",
		"angler_order_muara_name", "angler_ms_2_name", "angler_ms_4_name", "angler_ms_6_name",
	]
	for lk: String in loc_keys:
		var txt: String = TranslationServer.translate(lk)
		var clean: bool = txt != lk and (not txt.contains(char(0x2013))) and (not txt.contains(char(0x2605))) and (not txt.contains(char(0x2606)))
		_assert(clean, "Valid localization & glyph-safe: %s" % lk)

	# 3. Asersi ukuran koleksi statis tetap utuh
	_assert(StoryDatabase.STAGES.size() == 19 and StoryDatabase.LORE_ENTRIES.size() == 11, "StoryDatabase STAGES (19) & LORE_ENTRIES (11) untouched")
	_assert(AnglerDatabase.SPECIES.size() == 6 and RegionCodexDatabase.ENTRIES.size() == 16, "AnglerDatabase (6) & RegionCodexDatabase (16) untouched")

	# 4. Uji pemasangan idempoten WaterwaysBiomeKitSpawner & 0 petak air di lake, river, swamp, road
	for r_pair: Array in [
		[&"lake", "res://maps/lake.tscn", 5],
		[&"river", "res://maps/river.tscn", 5],
		[&"swamp", "res://maps/swamp.tscn", 5],
		[&"road", "res://maps/road.tscn", 4],
	]:
		var rid: StringName = r_pair[0] as StringName
		var rpth: String = str(r_pair[1])
		var exp_cnt: int = int(r_pair[2])
		var ps: PackedScene = ResourceLoader.load(rpth) as PackedScene
		var r_root: Node2D = ps.instantiate() as Node2D
		root.add_child(r_root)
		WorldSecretsSpawner.attach_to_region(r_root, rid)
		var ys: Node2D = r_root.get_node("YSorted") as Node2D
		var dup_cnt: int = WaterwaysBiomeKitSpawner.attach_to_region(ys, rid)
		_assert(dup_cnt == 0, "WaterwaysBiomeKitSpawner idempotent on %s" % String(rid))
		var entries: Array = WaterwaysBiomeKitSpawner.REGION_ENTRIES[rid] as Array
		_assert(entries.size() == exp_cnt, "WaterwaysBiomeKitSpawner entry count matches on %s" % String(rid))
		var water_hit: bool = false
		for spec_v: Variant in entries:
			var sp_d: Dictionary = spec_v as Dictionary
			if _is_water_cell(r_root, sp_d["pos"] as Vector2):
				water_hit = true
		_assert(not water_hit, "All WaterwaysBiomeKitSpawner props on dry land in %s" % String(rid))
		root.remove_child(r_root)
		r_root.free()

	# 5. Uji disiplin R14 WaterwayRitualAura (15 FPS, VisNotifier, disconnect di _exit_tree)
	var aura_test: WaterwaysBiomeKitSpawner.WaterwayRitualAura = WaterwaysBiomeKitSpawner.WaterwayRitualAura.new()
	root.add_child(aura_test)
	_assert(is_equal_approx(WaterwaysBiomeKitSpawner.WaterwayRitualAura.REDRAW_STEP, 0.066) and aura_test.get_node_or_null("VisNotifier") != null,
		"WaterwayRitualAura obeys R14 15 FPS step & VisibleOnScreenNotifier2D")
	root.remove_child(aura_test)
	_assert(not EventsBus.ref.visual_quality_changed.is_connected(aura_test._on_quality_changed),
		"WaterwayRitualAura disconnects visual_quality_changed in _exit_tree")
	aura_test.free()

	# 6. Uji reaksi dunia fish_trap (sebelum/sesudah boss_witch + persistensi R13 world_cooldowns lintas Save v4)
	if gs != null and sv != null:
		gs.reset()
		var river_ps: PackedScene = ResourceLoader.load("res://maps/river.tscn") as PackedScene
		var rv_root: Node2D = river_ps.instantiate() as Node2D
		root.add_child(rv_root)
		WorldSecretsSpawner.attach_to_region(rv_root, &"river")
		var trap_ia: WorldPropInteractable = rv_root.get_node_or_null("YSorted/WaterKit_river_trap_west/EnvInteractable") as WorldPropInteractable
		_assert(trap_ia != null, "Fish trap interactable attached on river")
		if trap_ia != null:
			var res_murky: StringName = trap_ia._do_fish_trap(gs)
			_assert(res_murky == &"trap_murky" and InventoryLogic.count_item(gs.inventory, &"fish") == 0 and trap_ia.get_cooldown_remaining() == 0.0,
				"Before boss_witch, fish_trap returns trap_murky with 0 fish & 0 long cooldown")
			gs.set_flag(&"boss_witch", true)
			var gold_b: int = gs.gold
			var res_harv: StringName = trap_ia._do_fish_trap(gs)
			_assert(res_harv == &"trap_harvested" and InventoryLogic.count_item(gs.inventory, &"fish") == 1 and gs.gold == gold_b + 8 and trap_ia.get_cooldown_remaining() > 50.0,
				"After boss_witch, fish_trap grants +1 fish, +8G, and 60s R13 cooldown")
			var test_dir: String = "user://test_saves_w8"
			DirAccess.make_dir_recursive_absolute(test_dir)
			_assert(sv.save_slot(92, test_dir), "Saves R13 fish_trap cooldown to Save v4")
			gs.reset()
			_assert(sv.load_slot(92, test_dir), "Loads Save v4 with fish_trap cooldown")
			_assert(gs.get_world_cooldown_remaining("river_trap_west") > 50.0, "fish_trap cooldown persists across Save/Load v4")
			sv.delete_slot(92, test_dir)
		root.remove_child(rv_root)
		rv_root.free()

	# 7. Uji ritual Lentera Cermin, Totem Segel Rawa (hapus poison), 2 clue baru, Lore, Atlas Badges, & Map Ritual Bitmask
	if gs != null:
		gs.reset()
		gs.active_statuses[&"poison"] = 8.0
		var lk_root: Node2D = (ResourceLoader.load("res://maps/lake.tscn") as PackedScene).instantiate() as Node2D
		root.add_child(lk_root)
		WorldSecretsSpawner.attach_to_region(lk_root, &"lake")
		var ln_e: WorldPropInteractable = lk_root.get_node("YSorted/WaterKit_lake_lantern_east/EnvInteractable") as WorldPropInteractable
		var ln_n: WorldPropInteractable = lk_root.get_node("YSorted/WaterKit_lake_lantern_north/EnvInteractable") as WorldPropInteractable
		var eth_0: int = InventoryLogic.count_item(gs.inventory, &"ether")
		ln_e._do_mirror_lantern(gs)
		ln_n._do_mirror_lantern(gs)
		_assert(bool(gs.flags.get("lake_lanterns_blessed", false)) and InventoryLogic.count_item(gs.inventory, &"ether") == eth_0 + 1,
			"Lighting both Lake Mirror Lanterns grants lake_lanterns_blessed and +1 ether")
		root.remove_child(lk_root)
		lk_root.free()

		gs.active_statuses[&"poison"] = 8.0
		var sw_root: Node2D = (ResourceLoader.load("res://maps/swamp.tscn") as PackedScene).instantiate() as Node2D
		root.add_child(sw_root)
		WorldSecretsSpawner.attach_to_region(sw_root, &"swamp")
		var sw_w: WorldPropInteractable = sw_root.get_node("YSorted/WaterKit_swamp_ward_west/EnvInteractable") as WorldPropInteractable
		var sw_e: WorldPropInteractable = sw_root.get_node("YSorted/WaterKit_swamp_ward_east/EnvInteractable") as WorldPropInteractable
		var sw_cl: WorldPropInteractable = sw_root.get_node("YSorted/WaterKit_swamp_sunken_arch/EnvInteractable") as WorldPropInteractable
		var sh_0: int = InventoryLogic.count_item(gs.inventory, &"shard")
		sw_w._do_swamp_ward(gs)
		_assert(not gs.active_statuses.has(&"poison"), "Swamp Ward purges poison status")
		sw_e._do_swamp_ward(gs)
		sw_cl._do_clue(gs)
		_assert(bool(gs.flags.get("swamp_wards_purified", false)) and InventoryLogic.count_item(gs.inventory, &"shard") == sh_0 + 1 and bool(gs.flags.get("clue_swamp_sunken_aurel", false)),
			"Purifying both Swamp Wards grants +1 shard and sunken arch sets clue_swamp_sunken_aurel")
		root.remove_child(sw_root)
		sw_root.free()

		var rd_root: Node2D = (ResourceLoader.load("res://maps/road.tscn") as PackedScene).instantiate() as Node2D
		root.add_child(rd_root)
		WorldSecretsSpawner.attach_to_region(rd_root, &"road")
		var rd_cl: WorldPropInteractable = rd_root.get_node("YSorted/WaterKit_road_imperial_edict/EnvInteractable") as WorldPropInteractable
		rd_cl._do_clue(gs)
		_assert(bool(gs.flags.get("clue_road_imperial_edict", false)), "Road Imperial Edict sets clue_road_imperial_edict")
		root.remove_child(rd_root)
		rd_root.free()

		var disc_all: Array[Dictionary] = StoryDatabase.unlocked_discovery_lore(gs.flags, "Arka")
		var disc_ids: Array[StringName] = []
		for d: Dictionary in disc_all:
			disc_ids.append(d["id"] as StringName)
		_assert(disc_ids.has(&"disc_lake_mirror_lanterns") and disc_ids.has(&"disc_swamp_wards") and disc_ids.has(&"disc_swamp_sunken_aurel") and disc_ids.has(&"disc_road_imperial_edict"),
			"All 4 new discovery lore entries unlock in StoryDatabase")

		var b_lake: String = RegionCodexDatabase.region_badges_summary(gs, RegionCodexDatabase.ENTRIES[5])
		var b_swamp: String = RegionCodexDatabase.region_badges_summary(gs, RegionCodexDatabase.ENTRIES[8])
		var b_road: String = RegionCodexDatabase.region_badges_summary(gs, RegionCodexDatabase.ENTRIES[10])
		_assert(b_lake.contains("Lentera Cermin [OK]") and b_swamp.contains("Segel Rawa [OK]") and b_road.contains("Piagam Aurel [OK]"),
			"RegionCodexDatabase displays [OK] badges for Lake, Swamp, and Road landmarks")

		gs.mark_map_visited("res://maps/lake.tscn")
		gs.mark_map_visited("res://maps/swamp.tscn")
		var wmc: WorldMapCanvas = WorldMapCanvas.new()
		root.add_child(wmc)
		gs.flags["lake_lantern_east_lit"] = false
		wmc._ensure_marker_cache()
		var mask_before: int = wmc._cached_ritual_mask
		gs.flags["lake_lantern_east_lit"] = true
		wmc._ensure_marker_cache()
		_assert(wmc._cached_ritual_mask != mask_before and wmc._cached_poi_markers.size() >= 4,
			"WorldMapCanvas ritual bitmask refreshes POI cache immediately when ritual state changes")
		root.remove_child(wmc)
		wmc.free()

	# 8. Uji AnglerGuildDatabase (4 pangkat, pesanan harian +25% Hari Pasar, 3 tonggak, & UI JournalMenu)
	if gs != null:
		gs.reset()
		_assert(AnglerGuildDatabase.rank_title_for(gs) == TranslationServer.translate("angler_rank_1"), "Fresh angler rank is Pemancing Tepian")
		gs.caught_fish_species["carp_village"] = {"count": 2, "max_cm": 32}
		gs.caught_fish_species["barbel_river"] = {"count": 1, "max_cm": 38}
		_assert(AnglerGuildDatabase.rank_title_for(gs) == TranslationServer.translate("angler_rank_2"), "2 species promotes to Penjala Arus Senja")
		_assert(AnglerGuildDatabase.effective_order_gold(false) == 52 and AnglerGuildDatabase.effective_order_gold(true) == 65,
			"Angler daily order grants +25% gold on Market Day (52G -> 65G)")
		gs.world_day = 7
		gs.add_item(&"fish", 2)
		var g_ang: int = gs.gold
		var ord_res: Dictionary = AnglerGuildDatabase.deliver_daily_order(gs)
		_assert(bool(ord_res.get("ok", false)) and gs.gold == g_ang + 65 and InventoryLogic.count_item(gs.inventory, &"fish") == 0,
			"Delivering daily angler order consumes 2 fish and awards 65G on Market Day")
		_assert(not bool(AnglerGuildDatabase.deliver_daily_order(gs).get("ok", false)), "Daily angler order enforces 1x/day quota")
		var ms2_res: Dictionary = AnglerGuildDatabase.claim_milestone(gs, 2)
		_assert(bool(ms2_res.get("ok", false)) and InventoryLogic.count_item(gs.inventory, &"honey") >= 1 and not AnglerGuildDatabase.can_claim_milestone(gs, 2),
			"Angler milestone 2/6 awards +55G and +1 honey once")

		var jm: JournalMenu = (ResourceLoader.load("res://ui/journal_menu.tscn") as PackedScene).instantiate() as JournalMenu
		root.add_child(jm)
		jm._tab = "bestiary"
		jm.set_codex_filter(&"fish")
		_assert(jm.list_box.get_child_count() >= 11, "JournalMenu fish filter renders progress + daily order + 3 milestones + 6 species cards")
		root.remove_child(jm)
		jm.free()
		gs.reset()

	print_rich("[b]Wave 8 Test Summary: %d passed, %d failed[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true

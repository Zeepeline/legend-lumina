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

	# 1. Verifikasi 5 aset PNG baru (0 piksel hitam #000000 sesuai ART_BIBLE.md)
	var prop_paths: Array[String] = [
		"res://assets/art/props/meadow_hay_bale.png",
		"res://assets/art/props/meadow_scarecrow.png",
		"res://assets/art/props/meadow_grain_cart.png",
		"res://assets/art/props/meadow_wind_chime.png",
		"res://assets/art/props/cave_sealed_gate.png",
	]
	for tp: String in prop_paths:
		var tex: Texture2D = ResourceLoader.load(tp) as Texture2D
		_assert(tex != null, "Wave 6 prop asset loads: %s" % tp)
		if tex != null:
			var img: Image = tex.get_image()
			var has_pure_black: bool = false
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x, y)
					if c.a > 0.01 and c.r == 0.0 and c.g == 0.0 and c.b == 0.0:
						has_pure_black = true
						break
			_assert(not has_pure_black, "Wave 6 prop asset has 0 pure black pixels: %s" % tp)

	# 2. Verifikasi bebas en-dash U+2013 & terjemahan valid
	var loc_keys: Array[String] = [
		"prompt_env_wind_chime",
		"meadow_poi_chime_title",
		"dlg_meadow_chime_1",
		"dlg_meadow_chime_2",
		"msg_chime_all_harmonized",
		"cave_poi_iron_gate_title",
		"dlg_cave_iron_gate_1",
		"dlg_cave_iron_gate_2",
		"meal_windmill_toast_name",
		"meal_windmill_toast_desc",
		"buff_windmill_breeze",
		"ui_caravan_market_day_tag",
		"ui_arena_tier_4",
		"ui_arena_tier_4_desc",
		"ui_arena_tier_4_locked",
	]
	for lk: String in loc_keys:
		var txt: String = TranslationServer.translate(lk)
		_assert(txt != lk and not txt.contains(char(0x2013)), "Localization key valid & free of U+2013: %s" % lk)

	# 3. Verifikasi MeadowBiomeKitSpawner di meadow.tscn & cave.tscn + Ritual Lonceng & Clue Lembah Besi
	var meadow_ps: PackedScene = ResourceLoader.load("res://maps/meadow.tscn") as PackedScene
	var cave_ps: PackedScene = ResourceLoader.load("res://maps/cave.tscn") as PackedScene
	if meadow_ps != null and cave_ps != null and gs != null:
		gs.reset()
		var m_root: Node2D = meadow_ps.instantiate() as Node2D
		root.add_child(m_root)
		WorldSecretsSpawner.attach_to_region(m_root, &"meadow")
		var second_spawn: int = MeadowBiomeKitSpawner.attach_to_meadow(m_root.get_node("YSorted") as Node2D)
		_assert(second_spawn == 0, "MeadowBiomeKitSpawner is idempotent on meadow")
		var m_ys: Node2D = m_root.get_node_or_null("YSorted") as Node2D
		var wl_m: TileMapLayer = m_root.get_node_or_null("GroundWater") as TileMapLayer
		var gt_m: TileMapLayer = m_root.get_node_or_null("GroundTerrain") as TileMapLayer
		var any_in_water: bool = false
		for spec_m: Dictionary in MeadowBiomeKitSpawner.MEADOW_ENTRIES:
			var pm: Vector2 = spec_m["pos"] as Vector2
			if wl_m != null and wl_m.get_cell_source_id(wl_m.local_to_map(wl_m.to_local(pm))) != -1:
				any_in_water = true
			if gt_m != null:
				var tcm: Vector2i = Vector2i(floori(pm.x / 16.0), floori(pm.y / 16.0))
				if gt_m.get_cell_source_id(tcm) != -1:
					var acm: Vector2i = gt_m.get_cell_atlas_coords(tcm)
					if acm.x >= 12 and (acm.y == 0 or acm.y == 1):
						any_in_water = true
		_assert(not any_in_water, "All 23 MeadowBiomeKitSpawner props stand on dry land (0 water cells)")
		var ch_w: WorldPropInteractable = m_ys.get_node_or_null("MeadowKit_meadow_chime_west/EnvInteractable") as WorldPropInteractable
		var ch_e: WorldPropInteractable = m_ys.get_node_or_null("MeadowKit_meadow_chime_east/EnvInteractable") as WorldPropInteractable
		_assert(ch_w != null and ch_e != null and m_ys.get_node_or_null("MeadowKit_scarecrow_west") != null,
			"MeadowBiomeKitSpawner attaches wind chimes and scarecrow to meadow")
		var honey_before: int = InventoryLogic.count_item(gs.inventory, &"honey")
		var gold_before: int = gs.gold
		if ch_w != null and ch_e != null:
			ch_w._do_wind_shrine_chime(gs)
			_assert(bool(gs.flags.get("meadow_chime_west_tuned", false)) and not bool(gs.flags.get("meadow_chimes_harmonized", false)),
				"First wind chime tunes west without premature full harmony")
			ch_e._do_wind_shrine_chime(gs)
			_assert(bool(gs.flags.get("meadow_chimes_harmonized", false)) and InventoryLogic.count_item(gs.inventory, &"honey") == honey_before + 1 and gs.gold == gold_before + 45,
				"Harmonizing both wind chimes grants meadow_chimes_harmonized, +1 honey, and +45 G")
		root.remove_child(m_root)
		m_root.free()

		var c_root: Node2D = cave_ps.instantiate() as Node2D
		root.add_child(c_root)
		WorldSecretsSpawner.attach_standalone_map(c_root, "res://maps/cave.tscn")
		var c_ys: Node2D = c_root.get_node_or_null("YSorted") as Node2D
		var gate_ia: WorldPropInteractable = c_ys.get_node_or_null("CaveKit_iron_valley_gate/EnvInteractable") as WorldPropInteractable
		_assert(gate_ia != null, "MeadowBiomeKitSpawner attaches CaveKit_iron_valley_gate to cave")
		if gate_ia != null:
			gate_ia._do_clue(gs)
			_assert(bool(gs.flags.get("clue_iron_valley_gate", false)), "Inspecting cave gate sets clue_iron_valley_gate")
		root.remove_child(c_root)
		c_root.free()

		var lore_list: Array[Dictionary] = StoryDatabase.unlocked_discovery_lore(gs.flags, "Arka")
		var has_chime_lore: bool = false
		var has_gate_lore: bool = false
		for entry: Dictionary in lore_list:
			if (entry["id"] as StringName) == &"disc_meadow_wind_chimes":
				has_chime_lore = true
			elif (entry["id"] as StringName) == &"disc_iron_valley_gate":
				has_gate_lore = true
		_assert(has_chime_lore and has_gate_lore, "StoryDatabase unlocks both meadow chimes and Iron Valley gate discovery lore")

		var news: Array[String] = WartaLuminaDatabase._world_progress_news(gs)
		var has_chime_news: bool = false
		for n_str: String in news:
			if n_str.contains("Lonceng Angin Desa Kincir"):
				has_chime_news = true
		_assert(has_chime_news, "WartaLuminaDatabase broadcasts harmonized wind chimes news")

	# 4. Verifikasi Resep Roti Panggang Madu Kincir & Stok Reaktif meadow_shop + Marker Ritual Peta
	_assert(CookingDatabase.MEALS.size() == 4, "Base CookingDatabase.MEALS remains 4")
	var flag_meals: Array[Dictionary] = CookingDatabase.unlocked_meals({}, {"meadow_chimes_harmonized": true})
	var has_toast: bool = false
	for m: Dictionary in flag_meals:
		if (m["id"] as StringName) == &"windmill_honey_toast":
			has_toast = true
	_assert(has_toast, "windmill_honey_toast unlocks via meadow_chimes_harmonized flag")

	if gs != null:
		gs.reset()
		gs.set_flag(&"meadow_chimes_harmonized", true)
		gs.mark_map_visited("res://maps/meadow.tscn")
		gs.mark_map_visited("res://maps/snow.tscn")
		var wmc: WorldMapCanvas = WorldMapCanvas.new()
		var pois: Array[Dictionary] = wmc.get_discovered_poi_markers()
		var ritual_cnt: int = 0
		for p: Dictionary in pois:
			if str(p.get("kind", "")) == "ritual":
				ritual_cnt += 1
		_assert(ritual_cnt == 4, "WorldMapCanvas exposes 4 ritual markers across snow and meadow")
		wmc.free()

		var sm_ps: PackedScene = ResourceLoader.load("res://ui/shop_menu.tscn") as PackedScene
		if sm_ps != null:
			var sm: ShopMenu = sm_ps.instantiate() as ShopMenu
			root.add_child(sm)
			sm._on_shop_requested(&"meadow_shop", "ui_shop_meadow", [&"bread_mila", &"honey"])
			sm._close()
			_assert(sm._shop_items.has(&"wind_ring") and sm._shop_items.has(&"grilled_fish"),
				"Meadow shop stocks wind_ring & grilled_fish after harmonizing wind chimes")
			root.remove_child(sm)
			sm.free()

	# 5. Verifikasi Subsidi Hari Pasar (-50%) Kereta Kafilah
	_assert(CaravanDatabase.STOPS.size() == 5, "CaravanDatabase.STOPS remains 5")
	var normal_kpasar: int = CaravanDatabase.compute_fare(&"village", &"kpasar", false, false)
	var market_kpasar: int = CaravanDatabase.compute_fare(&"village", &"kpasar", false, true)
	_assert(normal_kpasar == 25 and market_kpasar == 12, "CaravanDatabase applies -50% Market Day subsidy (25G -> 12G)")

	# 6. Verifikasi Endgame Gelanggang Tingkat 4 ("Ujian Jawara Abadi")
	if gs != null:
		gs.reset()
		_assert(not ArenaTrialController.is_tier4_unlocked(gs), "Arena Tier 4 starts locked on fresh save")
		var qm: QuestOfferModal = QuestOfferModal.new()
		root.add_child(qm)
		_assert(not qm.start_arena_tier(4), "QuestOfferModal refuses starting locked Tier 4")
		gs.set_flag(&"arena_best_tier", 3)
		_assert(ArenaTrialController.is_tier4_unlocked(gs), "Arena Tier 4 unlocks once Tier 3 is cleared")
		root.remove_child(qm)
		qm.free()

		var arena_ps: PackedScene = ResourceLoader.load("res://maps/interiors/arena.tscn") as PackedScene
		if arena_ps != null:
			var ar_root: Node2D = arena_ps.instantiate() as Node2D
			root.add_child(ar_root)
			var atc: ArenaTrialController = ar_root.get_node_or_null("ArenaTrialController") as ArenaTrialController
			if atc == null:
				atc = ArenaTrialController.new()
				ar_root.add_child(atc)
			atc.start_trial(4)
			_assert(atc.get_trial_tier() == 4 and atc._spawned_enemies.size() == 4, "Arena Tier 4 spawns 4 elite challengers")
			var shards_b: int = InventoryLogic.count_item(gs.inventory, &"shard")
			var gold_b: int = gs.gold
			gs.set_flag(&"arena_wins", 3)
			atc._elapsed_sec = 42.5
			atc._complete_trial()
			_assert(InventoryLogic.count_item(gs.inventory, &"shard") == shards_b + 2 and gs.gold == gold_b + 550,
				"Arena Tier 4 awards +2 shard and +550 G")
			var best_t4: float = float(gs.get_flag(&"arena_best_time_t4", 0.0))
			var rank_t4: String = ArenaTrialController.rank_title_for(int(gs.get_flag(&"arena_wins", 0)), int(gs.get_flag(&"arena_best_tier", 0)))
			_assert(best_t4 > 0.0 and rank_t4 == "Mahajawara Lumina", "Arena Tier 4 records time and grants Mahajawara Lumina title")
			root.remove_child(ar_root)
			ar_root.free()
		gs.reset()

	print_rich("[b]Wave 6 Test Summary: %d passed, %d failed[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true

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

	# 1. Verifikasi 5 aset PNG salju T5 (0 piksel hitam #000000 sesuai ART_BIBLE.md)
	var snow_tex_paths: Array[String] = [
		"res://assets/art/props/snow_ancient_brazier.png",
		"res://assets/art/props/snow_dragon_rib_arch.png",
		"res://assets/art/props/snow_tapal_sled.png",
		"res://assets/art/props/snow_wayfinder_cairn.png",
		"res://assets/art/props/snow_ice_cluster.png",
	]
	for tp: String in snow_tex_paths:
		var tex: Texture2D = ResourceLoader.load(tp) as Texture2D
		_assert(tex != null, "Snow asset loads: %s" % tp)
		if tex != null:
			var img: Image = tex.get_image()
			var has_pure_black: bool = false
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x, y)
					if c.a > 0.01 and c.r == 0.0 and c.g == 0.0 and c.b == 0.0:
						has_pure_black = true
						break
			_assert(not has_pure_black, "Snow asset obeys ART_BIBLE colored outline (0 pure black): %s" % tp)

	# 2. Verifikasi SnowBiomeKitSpawner di snow.tscn
	var snow_ps: PackedScene = ResourceLoader.load("res://maps/snow.tscn") as PackedScene
	if snow_ps != null and gs != null:
		gs.reset()
		var snow_root: Node2D = snow_ps.instantiate() as Node2D
		root.add_child(snow_root)
		WorldSecretsSpawner.attach_to_region(snow_root, &"snow")
		var ys: Node2D = snow_root.get_node_or_null("YSorted") as Node2D
		_assert(ys != null and ys.get_node_or_null("SnowKit_rib_gate_south") != null and ys.get_node_or_null("SnowKit_snow_south") != null and ys.get_node_or_null("SnowKit_tapal_sled") != null,
			"SnowBiomeKitSpawner attaches dragon rib arch, ancient brazier, and Tapal sled to snow")

		# 3. Uji Ritual Tungku Obor Penjaga Cahaya & Petunjuk Kereta Luncur Tapal Salju
		var br_s: WorldPropInteractable = ys.get_node_or_null("SnowKit_snow_south/EnvInteractable") as WorldPropInteractable
		var br_n: WorldPropInteractable = ys.get_node_or_null("SnowKit_snow_north/EnvInteractable") as WorldPropInteractable
		var sled_ia: WorldPropInteractable = ys.get_node_or_null("SnowKit_tapal_sled/EnvInteractable") as WorldPropInteractable
		var shards_0: int = InventoryLogic.count_item(gs.inventory, &"shard")
		if br_s != null and br_n != null and sled_ia != null:
			br_s._do_ancient_brazier(gs)
			_assert(bool(gs.flags.get("snow_brazier_south_lit", false)) and not bool(gs.flags.get("snow_braziers_blessed", false)),
				"First ancient brazier lights south flag without premature blessing")
			br_n._do_ancient_brazier(gs)
			_assert(bool(gs.flags.get("snow_braziers_blessed", false)) and InventoryLogic.count_item(gs.inventory, &"shard") == shards_0 + 1,
				"Lighting both ancient braziers awards snow_braziers_blessed and +1 shard")
			sled_ia._do_clue(gs)
			_assert(bool(gs.flags.get("clue_tapal_sled", false)), "Inspecting Tapal sled sets clue_tapal_sled")

		var disc_unlocked: Array[Dictionary] = StoryDatabase.unlocked_discovery_lore(gs.flags, "Arka")
		var found_br_lore: bool = false
		var found_sled_lore: bool = false
		for d: Dictionary in disc_unlocked:
			if (d["id"] as StringName) == &"disc_snow_braziers":
				found_br_lore = true
			elif (d["id"] as StringName) == &"disc_tapal_sled":
				found_sled_lore = true
		_assert(found_br_lore and found_sled_lore, "StoryDatabase unlocks both snow discovery lore entries")

		var news: Array[String] = WartaLuminaDatabase._world_progress_news(gs)
		var has_brazier_news: bool = false
		for n_txt: String in news:
			if n_txt.contains("Celah Tulang Naga"):
				has_brazier_news = true
		_assert(has_brazier_news, "WartaLuminaDatabase broadcasts ancient brazier headline")

		root.remove_child(snow_root)
		snow_root.free()

	# 4. Uji Resep Sup Hangat Salmon Puncak di CookingDatabase
	_assert(CookingDatabase.MEALS.size() == 4, "Base CookingDatabase.MEALS stays 4 for backward compatibility")
	var unlocked_m: Array[Dictionary] = CookingDatabase.unlocked_meals({"trout_snow": {"count": 1, "max_cm": 40}})
	var found_alpine: bool = false
	for m: Dictionary in unlocked_m:
		if (m["id"] as StringName) == &"alpine_trout_soup":
			found_alpine = true
	_assert(found_alpine, "Catching trout_snow unlocks alpine_trout_soup")

	# 5. Uji Lensa POI Peta Benua & Diskon Hari Pasar / Stok Reaktif Toko
	if gs != null:
		gs.reset()
		gs.mark_map_visited("res://maps/snow.tscn")
		gs.mark_map_visited("res://maps/lake.tscn")
		var wmc: WorldMapCanvas = WorldMapCanvas.new()
		var pois_on: Array[Dictionary] = wmc.get_discovered_poi_markers()
		wmc.show_poi_markers = false
		var pois_off: Array[Dictionary] = wmc.get_discovered_poi_markers()
		_assert(pois_on.size() >= 4 and pois_off.is_empty(), "WorldMapCanvas POI lens returns shrine/camp/runestone markers and toggles off cleanly")
		wmc.free()

		var sm_ps: PackedScene = ResourceLoader.load("res://ui/shop_menu.tscn") as PackedScene
		if sm_ps != null:
			var sm: ShopMenu = sm_ps.instantiate() as ShopMenu
			root.add_child(sm)
			gs.set_flag(&"boss_slaver_captain", true)
			sm._on_shop_requested(&"village_shop", "ui_shop_village", [&"potion"])
			sm._close()
			_assert(sm._shop_items.has(&"hi_potion") and sm._shop_items.has(&"ether"), "Village shop stocks hi_potion & ether once southern route is safe")
			var normal_p: int = sm.effective_buy_price(gs, &"potion")
			gs.world_day = 7
			var market_p: int = sm.effective_buy_price(gs, &"potion")
			_assert(gs.is_market_day() and market_p < normal_p, "ShopMenu applies -15% Market Day discount on day 7")
			root.remove_child(sm)
			sm.free()
		gs.reset()

	print_rich("[b]Wave 5 Test Summary: %d passed, %d failed[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true

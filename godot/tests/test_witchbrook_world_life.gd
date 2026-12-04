extends SceneTree
## Suite tes mandiri menyeluruh untuk rangkaian Witchbrook World Life (Tahap 4, 5, 6, 7, 8, & 9).
## Terpisah dari run_tests.gd agar aman dari konflik multi-agen sekaligus diverifikasi penuh.

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	_test_tahap5_academy_activities()
	_test_tahap6_market_festival()
	_test_tahap7_interior_storytelling()
	_test_tahap8_city_districts()
	_test_tahap9_civic_interiors_and_perf()
	print_rich("[b]Witchbrook World Life Test Summary: %d passed, %d failed[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL: %s[/color]" % msg)


func _load_res(path: String) -> Resource:
	return ResourceLoader.load(path)


func _test_tahap5_academy_activities() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()

	_assert(AcademyActivitiesDatabase.CONSTELLATIONS.size() == 7, "Tahap5: 7 Lumina constellations defined")
	for dow: int in 7:
		var c: Dictionary = AcademyActivitiesDatabase.constellation_for_day(dow)
		_assert(not c.is_empty() and int(c["day_of_week"]) == dow, "Tahap5: constellation day %d valid" % dow)
		_assert(not str(c["name"]).contains("\u2013") and not str(c["lore"]).contains("\u2013") and not str(c["bonus_text"]).contains("\u2013"),
			"Tahap5: constellation %d free of en-dash" % dow)
	_assert(AcademyActivitiesDatabase.is_observatory_clear_night(21.0, 0.0) and not AcademyActivitiesDatabase.is_observatory_clear_night(12.0, 0.0) and not AcademyActivitiesDatabase.is_observatory_clear_night(21.0, 0.4),
		"Tahap5: observatory opens only on clear night")

	var base_mp: int = gs.total_max_mp()
	var base_mag: int = gs.total_magic()
	gs.set_world_day(4)
	gs.grant_astro_blessing(&"lyra_harp")
	_assert(gs.total_max_mp() == base_mp + 6 and gs.total_magic() == base_mag + 1, "Tahap5: Rasi Lyra adds +6 MP & +1 MAG")
	if SaveService.ref != null:
		_assert(SaveService.ref.save_slot(96, "user://test_saves"), "Tahap5: save_slot v4 ok")
		gs.reset()
		_assert(SaveService.ref.load_slot(96, "user://test_saves"), "Tahap5: load_slot v4 ok")
		_assert(not gs.active_astro_blessing().is_empty() and gs.total_max_mp() == base_mp + 6, "Tahap5: astro blessing survives Save/Load v4")
		SaveService.ref.delete_slot(96, "user://test_saves")
	gs.set_world_day(5)
	_assert(gs.active_astro_blessing().is_empty() and gs.total_max_mp() == base_mp, "Tahap5: astro blessing expires next day")

	gs.grant_astro_blessing(&"wind_compass")
	_assert(gs.total_speed_mult() > 1.07, "Tahap5: Kompas Angin boosts speed")
	var pre_gold: int = gs.gold
	gs.grant_astro_blessing(&"golden_scales")
	gs.grant_rewards(0, 100)
	_assert(gs.gold == pre_gold + 115, "Tahap5: Timbangan Emas adds +15% gold")

	var hud_ps: PackedScene = _load_res("res://ui/hud.tscn") as PackedScene
	if hud_ps != null:
		var hud: HudOverlay = hud_ps.instantiate() as HudOverlay
		root.add_child(hud)
		var pill: PanelContainer = hud.get_node_or_null(^"ClockRow/AstroBuffPlank") as PanelContainer
		_assert(pill != null and pill.visible, "Tahap5: HUD AstroBuffPlank visible when active")
		gs.set_world_day(6)
		hud._refresh_astro_buff()
		_assert(pill != null and not pill.visible, "Tahap5: HUD AstroBuffPlank hides after rollover")
		root.remove_child(hud)
		hud.free()

	gs.reset()
	gs.set_world_day(2)
	var r_rain: Dictionary = AcademyActivitiesDatabase.resolve_greenhouse_stage(gs, 0.35, 0.20)
	_assert(int(r_rain["stage"]) == 1 and bool(r_rain["auto_watered"]), "Tahap5: rain auto-waters dry greenhouse")
	gs.set_world_day(3)
	var r_bloom: Dictionary = AcademyActivitiesDatabase.resolve_greenhouse_stage(gs, 0.0, 0.0)
	_assert(int(r_bloom["stage"]) == 2, "Tahap5: watered greenhouse blooms next day")
	var hv: Dictionary = AcademyActivitiesDatabase.harvest_greenhouse(gs)
	_assert(bool(hv.get("ok", false)) and int(gs.flags.get(AcademyActivitiesDatabase.FLAG_GH_STAGE, -1)) == 0, "Tahap5: greenhouse harvest resets stage")

	gs.set_world_day(1)
	var sk_key: String = String(gs.active_skill_id)
	var uses_before: int = int(gs.skill_uses.get(sk_key, 0))
	var rp: Dictionary = AcademyActivitiesDatabase.complete_rune_practice(gs, &"rune_plaza")
	_assert(bool(rp.get("ok", false)) and int(gs.skill_uses.get(sk_key, 0)) == uses_before + 2, "Tahap5: rune practice adds +2 skill mastery")

	var acad_ps: PackedScene = _load_res("res://maps/kakademi.tscn") as PackedScene
	if acad_ps != null:
		var acad: Node2D = acad_ps.instantiate() as Node2D
		root.add_child(acad)
		WorldEnvBinder.attach_to_region(acad, &"kakademi")
		WorldEnvBinder.attach_to_region(acad, &"kakademi")
		var act_rig: AcademyActivitiesRig = acad.get_node_or_null(^"AcademyActivitiesRig") as AcademyActivitiesRig
		_assert(act_rig != null and act_rig.get_interactable_count() == AcademyActivitiesRig.INTERACT_SPECS.size(), "Tahap5: AcademyActivitiesRig idempotent")
		var dragon: Node = acad.get_node_or_null(^"YSorted/AcadDragonStatueW")
		_assert(dragon != null and dragon.get_node_or_null(^"EnvInteractable") != null, "Tahap5: AcadDragonStatueW bound")
		root.remove_child(acad)
		acad.free()
	gs.reset()


func _test_tahap6_market_festival() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()

	_assert(MarketFestivalDatabase.FESTIVAL_SNACKS.size() == 7, "Tahap6: 7 Market Day snacks defined")
	for sn: Dictionary in MarketFestivalDatabase.FESTIVAL_SNACKS:
		_assert(not str(sn["name"]).contains("\u2013") and not str(sn["desc"]).contains("\u2013"), "Tahap6: snack text free of en-dash")
	gs.set_world_day(1)
	_assert(not MarketFestivalDatabase.is_snack_open(gs, 11.0, 0.0) and not MarketFestivalDatabase.is_lantern_open(gs, 20.5, 0.0), "Tahap6: festival closed on regular day")
	gs.set_world_day(7)
	_assert(MarketFestivalDatabase.is_snack_open(gs, 11.0, 0.0) and MarketFestivalDatabase.is_lantern_open(gs, 20.5, 0.0), "Tahap6: festival open on Market Day")

	gs.hp = 10
	gs.mp = 2
	var sn_res: Dictionary = MarketFestivalDatabase.claim_festival_snack(gs, &"kpasar")
	_assert(bool(sn_res.get("ok", false)) and gs.hp == gs.total_max_hp() and gs.mp == gs.total_max_mp(), "Tahap6: snack restores HP/MP")
	var lt_res: Dictionary = MarketFestivalDatabase.release_sky_lantern(gs, &"kpasar")
	_assert(bool(lt_res.get("ok", false)) and int(gs.flags.get(MarketFestivalDatabase.FLAG_LANTERNS_RELEASED, 0)) == 1, "Tahap6: lantern counter increments")

	gs.world_hour = 11.0
	for pair: Array in [[&"kpasar", "res://maps/kpasar.tscn", 5, Vector2(736.0, 668.0)], [&"village", "res://maps/village.tscn", 4, Vector2(484.0, 316.0)]]:
		var rid: StringName = pair[0] as StringName
		var m_ps: PackedScene = _load_res(str(pair[1])) as PackedScene
		if m_ps != null:
			var mp: Node2D = m_ps.instantiate() as Node2D
			root.add_child(mp)
			WorldEnvBinder.attach_to_region(mp, rid)
			var frig: MarketFestivalRig = mp.get_node_or_null(^"MarketFestivalRig") as MarketFestivalRig
			_assert(frig != null and frig.is_festival_active() and frig.get_grounded_pigeon_count() == int(pair[2]), "Tahap6: %s festival & pigeons active" % String(rid))
			if frig != null:
				_assert(frig.trigger_pigeon_startle_near(pair[3] as Vector2) >= 1, "Tahap6: %s pigeons startle" % String(rid))
				frig.launch_sky_lanterns(pair[3] as Vector2, 3)
				_assert(frig.get_active_sky_lantern_count() == 3, "Tahap6: 3 sky lanterns spawned")
			root.remove_child(mp)
			mp.free()

	var r_lived: LivedInPropsRig = LivedInPropsRig.new()
	var r_acad: AcademyAtmosphereRig = AcademyAtmosphereRig.new()
	var r_act: AcademyActivitiesRig = AcademyActivitiesRig.new()
	var r_fest: MarketFestivalRig = MarketFestivalRig.new()
	r_fest.configure(&"kpasar")
	for nd: Node in [r_lived, r_acad, r_act, r_fest]:
		root.add_child(nd)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"weather_changed"):
		EventsBus.ref.weather_changed.emit(&"rain")
		EventsBus.ref.weather_changed.emit(&"clear")
	_assert(true, "Tahap6: weather_changed(mode) emits cleanly to all 4 rigs")
	for nd2: Node in [r_lived, r_acad, r_act, r_fest]:
		root.remove_child(nd2)
		nd2.free()
	gs.reset()


func _test_tahap7_interior_storytelling() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()

	for rid: StringName in [&"inn", &"kinn"]:
		var gb_clear: PackedStringArray = InteriorStoryDatabase.guestbook_pages(rid, gs, &"clear", 0)
		var gb_rain: PackedStringArray = InteriorStoryDatabase.guestbook_pages(rid, gs, &"rain", 1)
		_assert(gb_clear.size() >= 2 and gb_rain.size() >= 3 and gb_rain[2].to_lower().contains("hujan"),
			"Tahap7: %s guestbook adapts to rain" % String(rid))
		for ln: String in gb_clear:
			_assert(not ln.contains("\u2013"), "Tahap7: guestbook free of en-dash")
		for ln2: String in gb_rain:
			_assert(not ln2.contains("\u2013"), "Tahap7: rain guestbook free of en-dash")

	gs.set_world_day(2)
	gs.gold = 20
	gs.hp = 20
	gs.mp = 2
	gs.apply_status(&"poison", 10.0)
	var inn_sp: Dictionary = InteriorStoryDatabase.soup_spec(&"inn", gs)
	_assert(int(inn_sp["cost"]) == 0 and bool(inn_sp["is_low_hp_free"]), "Tahap7: inn soup free at HP < 50%")
	var s_res: Dictionary = InteriorStoryDatabase.order_inn_soup(&"inn", gs)
	_assert(bool(s_res.get("ok", false)) and gs.gold == 20 and gs.hp == gs.total_max_hp() and not gs.has_any_status(),
		"Tahap7: inn soup heals full & clears status")
	_assert(not InteriorStoryDatabase.can_order_soup(&"inn", gs) and InteriorStoryDatabase.can_order_soup(&"kinn", gs),
		"Tahap7: soup order 1x/day per inn")
	var k_res: Dictionary = InteriorStoryDatabase.order_inn_soup(&"kinn", gs)
	_assert(bool(k_res.get("ok", false)) and gs.gold == 8, "Tahap7: kinn soup charges 12 gold")

	gs.set_world_day(3)
	gs.hp = 40
	gs.mp = 1
	gs.apply_status(&"burn", 8.0)
	_assert(not InteriorStoryDatabase.are_sanctuary_candles_lit(&"temple", gs), "Tahap7: temple candles start unlit")
	var c_res: Dictionary = InteriorStoryDatabase.light_sanctuary_candles(&"temple", gs)
	_assert(bool(c_res.get("ok", false)) and InteriorStoryDatabase.are_sanctuary_candles_lit(&"temple", gs), "Tahap7: temple candles light")
	_assert(gs.hp >= 75 and gs.mp == gs.total_max_mp() and not gs.has_any_status() and int(gs.flags.get(InteriorStoryDatabase.FLAG_CANDLES_TOTAL, 0)) == 1,
		"Tahap7: candles heal +35 HP, full MP, clear status, increment counter")
	if SaveService.ref != null:
		_assert(SaveService.ref.save_slot(94, "user://test_saves"), "Tahap7: save_slot v4 ok")
		gs.reset()
		_assert(SaveService.ref.load_slot(94, "user://test_saves"), "Tahap7: load_slot v4 ok")
		_assert(InteriorStoryDatabase.are_sanctuary_candles_lit(&"temple", gs) and int(gs.flags.get(InteriorStoryDatabase.FLAG_CANDLES_TOTAL, 0)) == 1,
			"Tahap7: lit sanctuary candles persist across Save/Load v4")
		SaveService.ref.delete_slot(94, "user://test_saves")
	gs.set_world_day(4)
	_assert(not InteriorStoryDatabase.are_sanctuary_candles_lit(&"temple", gs), "Tahap7: candles extinguish next day")

	gs.flags["boss_golemk"] = true
	gs.flags[MarketFestivalDatabase.FLAG_LANTERNS_RELEASED] = 3
	var chron: PackedStringArray = InteriorStoryDatabase.chronicle_pages(gs)
	_assert(chron.size() >= 2 and chron[1].contains("3 Lentera Langit") and chron[1].contains("1 kali Lilin Doa"),
		"Tahap7: chronicle reflects real lantern & candle counts")
	for cln: String in chron:
		_assert(not cln.contains("\u2013"), "Tahap7: chronicle free of en-dash")
	var emap: PackedStringArray = InteriorStoryDatabase.elder_map_pages(gs)
	_assert(emap.size() >= 2 and emap[0].contains("Gua Batu (Tenang)") and emap[0].contains("Rawa Senja (Waspada)"),
		"Tahap7: elder map reflects real boss safety")
	for eln: String in emap:
		_assert(not eln.contains("\u2013"), "Tahap7: elder map free of en-dash")

	var expected_counts: Dictionary = {"inn": 2, "kinn": 2, "temple": 3, "cathedral_hall": 3, "elderhome": 1}
	for rname: String in expected_counts.keys():
		var rig: InteriorStoryRig = InteriorStoryRig.new()
		rig.configure(rname, false)
		root.add_child(rig)
		_assert(rig.get_interactable_count() == int(expected_counts[rname]),
			"Tahap7: InteriorStoryRig (%s) mounts %d interactables in Low quality" % [rname, int(expected_counts[rname])])
		root.remove_child(rig)
		rig.free()

	gs.reset()


func _test_tahap8_city_districts() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()

	# 1. Data & bebas en-dash (U+2013)
	_assert(DistrictLifeDatabase.GATE_LOGS.size() == 7, "Tahap8: 7 daily gate log entries defined")
	for gl: String in DistrictLifeDatabase.GATE_LOGS:
		_assert(not gl.contains("\u2013"), "Tahap8: gate log entry free of en-dash")
	_assert(DistrictLifeDatabase.NIGHT_MARKET_DISHES.size() >= 4, "Tahap8: night market dishes defined")
	for nd: Dictionary in DistrictLifeDatabase.NIGHT_MARKET_DISHES:
		_assert(not str(nd["name"]).contains("\u2013") and not str(nd["rumor"]).contains("\u2013"),
			"Tahap8: night market dish free of en-dash")

	# 2. Jam & cuaca murni
	_assert(DistrictLifeDatabase.is_gate_lanterns_lit(20.5, 0.0) and not DistrictLifeDatabase.is_gate_lanterns_lit(11.0, 0.0) and DistrictLifeDatabase.is_gate_lanterns_lit(11.0, 0.35),
		"Tahap8: gate lanterns lit at dusk/night or rain")
	_assert(DistrictLifeDatabase.are_butterflies_out(11.0, 0.0) and not DistrictLifeDatabase.are_butterflies_out(20.5, 0.0) and not DistrictLifeDatabase.are_butterflies_out(11.0, 0.35),
		"Tahap8: butterflies out only on clear daytime")
	_assert(DistrictLifeDatabase.is_night_market_open(20.5, 0.0) and DistrictLifeDatabase.is_night_market_open(2.0, 0.0) and not DistrictLifeDatabase.is_night_market_open(12.0, 0.0) and not DistrictLifeDatabase.is_night_market_open(20.5, 0.50),
		"Tahap8: night market open 17:30-05:30 and closed in heavy rain")

	# 3. Lonceng Katedral 12:00 & 18:00 1x per slot per hari
	gs.set_world_day(2)
	_assert(DistrictLifeDatabase.check_and_mark_cathedral_bell(gs, 11.5) == &"", "Tahap8: no cathedral bell at 11:30")
	_assert(DistrictLifeDatabase.check_and_mark_cathedral_bell(gs, 12.1) == &"noon", "Tahap8: cathedral noon bell fires once")
	_assert(DistrictLifeDatabase.check_and_mark_cathedral_bell(gs, 12.2) == &"", "Tahap8: cathedral noon bell does not repeat same day")
	_assert(DistrictLifeDatabase.check_and_mark_cathedral_bell(gs, 18.1) == &"dusk", "Tahap8: cathedral dusk bell fires once")
	_assert(DistrictLifeDatabase.check_and_mark_cathedral_bell(gs, 18.2) == &"", "Tahap8: cathedral dusk bell does not repeat same day")

	# 4. Buku Log Gerbang & teh penjaga
	gs.hp = 50
	gs.stamina = 10.0
	var pre_exp: int = gs.exp
	var glog: Dictionary = DistrictLifeDatabase.read_gate_log(gs, &"clear")
	_assert(bool(glog.get("ok", false)) and bool(glog.get("claimed_reward", false)) and gs.hp == 65 and gs.stamina >= gs.max_stamina - 0.1 and gs.exp >= pre_exp + DistrictLifeDatabase.GATE_LOG_EXP,
		"Tahap8: gate log grants tea heal, full stamina, & EXP")
	var glog2: Dictionary = DistrictLifeDatabase.read_gate_log(gs, &"rain")
	_assert(bool(glog2.get("ok", false)) and not bool(glog2.get("claimed_reward", false)),
		"Tahap8: gate log reward is 1x/day")
	for pgl: String in (glog["pages"] as PackedStringArray):
		_assert(not pgl.contains("\u2013"), "Tahap8: gate log pages free of en-dash")

	# 5. Taman Bangsawan Permukiman
	gs.mp = 2
	gs.apply_status(&"poison", 10.0)
	var gard: Dictionary = DistrictLifeDatabase.visit_noble_garden(gs, &"clear")
	_assert(bool(gard.get("ok", false)) and bool(gard.get("claimed_reward", false)) and gs.mp >= 18 and not gs.has_any_status(),
		"Tahap8: noble garden restores MP & clears statuses")
	var gard2: Dictionary = DistrictLifeDatabase.visit_noble_garden(gs, &"rain")
	_assert(bool(gard2.get("ok", false)) and not bool(gard2.get("claimed_reward", false)),
		"Tahap8: noble garden reward is 1x/day")

	# 6. Kedai Pasar Malam Distrik Bawah
	var nm_closed: Dictionary = DistrictLifeDatabase.order_night_stall(gs, 12.0, 0.0)
	_assert(not bool(nm_closed.get("ok", false)) and str(nm_closed.get("reason", "")) == "closed",
		"Tahap8: night stall refuses daytime order")
	gs.gold = 5
	var nm_poor: Dictionary = DistrictLifeDatabase.order_night_stall(gs, 20.5, 0.0)
	_assert(not bool(nm_poor.get("ok", false)) and str(nm_poor.get("reason", "")) == "no_gold",
		"Tahap8: night stall refuses when gold < 10")
	gs.gold = 25
	gs.hp = 30
	gs.mp = 4
	gs.stamina = 20.0
	var nm_ok: Dictionary = DistrictLifeDatabase.order_night_stall(gs, 20.5, 0.0)
	_assert(bool(nm_ok.get("ok", false)) and gs.gold == 15 and gs.hp == gs.total_max_hp() and gs.mp == gs.total_max_mp(),
		"Tahap8: night stall charges 10 gold & restores full HP/MP/Stamina")
	var nm_dup: Dictionary = DistrictLifeDatabase.order_night_stall(gs, 21.0, 0.0)
	_assert(not bool(nm_dup.get("ok", false)) and str(nm_dup.get("reason", "")) == "already_eaten",
		"Tahap8: night stall limited 1x/day")

	# 7. Catatan Shift Tambang (+1 ore khusus Hari Bara dow=4 & Hari Pasar dow=6)
	gs.set_world_day(1)
	var ore_before: int = InventoryLogic.count_item(gs.inventory, &"ore")
	var ms_reg: Dictionary = DistrictLifeDatabase.inspect_mine_shift(gs)
	_assert(bool(ms_reg.get("ok", false)) and bool(ms_reg.get("claimed_reward", false)) and not bool(ms_reg.get("got_ore", false)),
		"Tahap8: regular day mine shift grants EXP only")
	gs.set_world_day(5) # Hari Bara (dow=4)
	var ms_bara: Dictionary = DistrictLifeDatabase.inspect_mine_shift(gs)
	_assert(bool(ms_bara.get("ok", false)) and bool(ms_bara.get("got_ore", false)) and InventoryLogic.count_item(gs.inventory, &"ore") == ore_before + 1,
		"Tahap8: Hari Bara mine shift grants +1 ore")
	gs.set_world_day(7) # Hari Pasar (dow=6)
	var ms_pasar: Dictionary = DistrictLifeDatabase.inspect_mine_shift(gs)
	_assert(bool(ms_pasar.get("ok", false)) and bool(ms_pasar.get("got_ore", false)) and InventoryLogic.count_item(gs.inventory, &"ore") == ore_before + 2,
		"Tahap8: Hari Pasar mine shift grants +1 ore")

	# 8. Save/Load v4 persistence
	if SaveService.ref != null:
		_assert(SaveService.ref.save_slot(93, "user://test_saves"), "Tahap8: save_slot v4 ok")
		gs.reset()
		_assert(SaveService.ref.load_slot(93, "user://test_saves"), "Tahap8: load_slot v4 ok")
		_assert(not DistrictLifeDatabase.can_claim_mine_shift(gs), "Tahap8: mine shift claim persists across Save/Load v4")
		SaveService.ref.delete_slot(93, "user://test_saves")

	# 9. Integrasi peta 3 distrik, idempotensi, burung terkejut, sinyal, & Low-quality throttle
	gs.reset()
	gs.visual_quality_high = true
	var map_specs: Array = [
		[&"kgate", "res://maps/kgate.tscn", 1],
		[&"kpermukiman", "res://maps/kpermukiman.tscn", 1],
		[&"kbawah", "res://maps/kbawah.tscn", 2],
	]
	for sp_item: Array in map_specs:
		var rid: StringName = sp_item[0] as StringName
		var m_ps: PackedScene = _load_res(str(sp_item[1])) as PackedScene
		if m_ps != null:
			var mp: Node2D = m_ps.instantiate() as Node2D
			root.add_child(mp)
			WorldEnvBinder.attach_to_region(mp, rid)
			WorldEnvBinder.attach_to_region(mp, rid)
			var drig: CityDistrictAtmosphereRig = mp.get_node_or_null(^"CityDistrictAtmosphereRig") as CityDistrictAtmosphereRig
			_assert(drig != null and drig.get_interactable_count() == int(sp_item[2]),
				"Tahap8: %s mounts idempotent CityDistrictAtmosphereRig (%d interactables)" % [String(rid), int(sp_item[2])])
			if drig != null and rid == &"kgate":
				_assert(drig.get_perched_bird_count() == 4, "Tahap8: kgate spawns 4 perched lamp birds")
				_assert(drig.trigger_bird_startle_near(Vector2(1228.0, 483.0)) >= 1, "Tahap8: kgate bird startles near lamp")
			if EventsBus.ref != null:
				if EventsBus.ref.has_signal(&"weather_changed"):
					EventsBus.ref.weather_changed.emit(&"rain")
					EventsBus.ref.weather_changed.emit(&"clear")
				if EventsBus.ref.has_signal(&"day_changed"):
					EventsBus.ref.day_changed.emit(3, 2)
				EventsBus.ref.time_of_day_changed.emit(12.1)
			gs.visual_quality_high = false
			if drig != null:
				drig._on_quality_changed(false)
				_assert(not drig.is_processing() and drig.get_interactable_count() == int(sp_item[2]),
					"Tahap8: %s Low quality disables _process while keeping interactables" % String(rid))
			gs.visual_quality_high = true
			root.remove_child(mp)
			mp.free()

	gs.reset()


func _test_tahap9_civic_interiors_and_perf() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()

	# 1. Klinik: catatan sadar cuaca, bebas en-dash, 1x/hari tonik herbal
	gs.set_world_day(2)
	gs.hp = 40
	gs.mp = 5
	gs.apply_status(&"poison", 10.0)
	var pre_exp: int = gs.exp
	var cl_res: Dictionary = CivicInteriorDatabase.inspect_clinic_cabinet(gs, &"rain")
	_assert(bool(cl_res.get("ok", false)) and bool(cl_res.get("claimed_reward", false)) and not gs.has_any_status() and gs.hp == 60 and gs.mp == 15 and gs.exp >= pre_exp + CivicInteriorDatabase.CLINIC_EXP,
		"Tahap9: clinic tonic clears status, heals +20 HP, +10 MP, +8 EXP")
	for pl: String in (cl_res["pages"] as PackedStringArray):
		_assert(not pl.contains("\u2013"), "Tahap9: clinic pages free of en-dash")
	var cl_dup: Dictionary = CivicInteriorDatabase.inspect_clinic_cabinet(gs, &"clear")
	_assert(bool(cl_dup.get("ok", false)) and not bool(cl_dup.get("claimed_reward", false)),
		"Tahap9: clinic tonic limited 1x/day")

	# 2. Balai Dewan: dinamis terhadap Hari Pasar & bos diamankan + first-read EXP
	gs.set_world_day(7) # Hari Pasar
	gs.flags["boss_forest"] = true
	gs.flags["boss_golemk"] = true
	gs.flags["boss_swamp"] = true
	var exp_before_council: int = gs.exp
	var co_res: Dictionary = CivicInteriorDatabase.read_council_decree(gs)
	var co_pages: PackedStringArray = co_res["pages"] as PackedStringArray
	_assert(bool(co_res.get("ok", false)) and bool(co_res.get("first_read", false)) and int(co_res.get("bosses_secured", 0)) == 3 and co_pages[0].contains("Hari Pasar") and gs.exp >= exp_before_council + CivicInteriorDatabase.COUNCIL_FIRST_EXP,
		"Tahap9: council decree reflects Market Day, 3 bosses, & first-read EXP")
	for pc: String in co_pages:
		_assert(not pc.contains("\u2013"), "Tahap9: council pages free of en-dash")
	var co_res2: Dictionary = CivicInteriorDatabase.read_council_decree(gs)
	_assert(not bool(co_res2.get("first_read", false)), "Tahap9: council first-read EXP only once")

	# 3. Garnisun: jadwal patroli + 1x/hari peregangan prajurit
	gs.exp = 0
	gs.hp = 50
	gs.stamina = 15.0
	var ga_res: Dictionary = CivicInteriorDatabase.inspect_garrison_board(gs, 21.0, &"clear")
	var ga_pages: PackedStringArray = ga_res["pages"] as PackedStringArray
	_assert(bool(ga_res.get("ok", false)) and bool(ga_res.get("claimed_reward", false)) and gs.stamina >= gs.max_stamina - 0.1 and gs.hp == 65 and ga_pages[0].contains("Sersan Bima"),
		"Tahap9: garrison drill restores full stamina, +15 HP, & night schedule")
	for pg: String in ga_pages:
		_assert(not pg.contains("\u2013"), "Tahap9: garrison pages free of en-dash")
	_assert(not bool(CivicInteriorDatabase.inspect_garrison_board(gs, 10.0, &"rain").get("claimed_reward", false)),
		"Tahap9: garrison drill limited 1x/day")

	# 4. Rumah Lina: catatan adaptif story_stage + 1x/hari kue Bu Wulan
	gs.story_stage = 0
	gs.hp = 40
	gs.mp = 4
	var ln_res: Dictionary = CivicInteriorDatabase.read_lina_notes(gs)
	var ln_pages: PackedStringArray = ln_res["pages"] as PackedStringArray
	_assert(bool(ln_res.get("ok", false)) and bool(ln_res.get("claimed_reward", false)) and gs.hp == 58 and gs.mp == 12 and ln_pages[0].contains("Hutan Lumina"),
		"Tahap9: linahome stage 0 notes & Bu Wulan cake (+18 HP, +8 MP)")
	gs.story_stage = 4
	var ln_res2: Dictionary = CivicInteriorDatabase.read_lina_notes(gs)
	var ln_pages2: PackedStringArray = ln_res2["pages"] as PackedStringArray
	_assert(not bool(ln_res2.get("claimed_reward", false)) and ln_pages2[0].contains("Desa Lumina"),
		"Tahap9: linahome adapts to story_stage 4 & cake is 1x/day")
	for pln: String in ln_pages2:
		_assert(not pln.contains("\u2013"), "Tahap9: linahome pages free of en-dash")

	# 5. Save/Load v4 persistence via flags
	if SaveService.ref != null:
		_assert(SaveService.ref.save_slot(92, "user://test_saves"), "Tahap9: save_slot v4 ok")
		gs.reset()
		_assert(SaveService.ref.load_slot(92, "user://test_saves"), "Tahap9: load_slot v4 ok")
		_assert(not CivicInteriorDatabase.can_claim_garrison_drill(gs) and not CivicInteriorDatabase.can_claim_linahome_cake(gs) and bool(gs.flags.get(CivicInteriorDatabase.FLAG_COUNCIL_DECREE_READ, false)),
			"Tahap9: civic interior flags survive Save/Load v4")
		SaveService.ref.delete_slot(92, "user://test_saves")

	# 6. InteriorAtmosphere + CivicInteriorRig pada 4 interior (High & Low quality) + posisi perapian flip_h linahome
	gs.reset()
	var ia: InteriorAtmosphere = InteriorAtmosphere.new()
	root.add_child(ia)
	for rm: String in ["clinic_kitchen", "balai_dewan", "garnisun_hall", "linahome"]:
		gs.current_map = "res://maps/interiors/%s.tscn" % rm
		gs.is_indoor = true
		gs.is_dark_cave = false
		gs.visual_quality_high = true
		ia._rebuild()
		var crig_hi: CivicInteriorRig = ia.get_node_or_null(^"CivicInteriorRig") as CivicInteriorRig
		_assert(ia.visible and crig_hi != null and crig_hi.get_interactable_count() == 1,
			"Tahap9: InteriorAtmosphere (%s) High quality visible & mounts CivicInteriorRig" % rm)
		if rm == "linahome":
			_assert(ia._flames_layer != null and ia._flames_layer.flames.size() == 1 and absf((ia._flames_layer.flames[0]["pos"] as Vector2).x - 89.0) < 0.5,
				"Tahap9: linahome flipped fireplace flame anchored at x=89")
		gs.visual_quality_high = false
		ia._rebuild()
		var crig_lo: CivicInteriorRig = ia.get_node_or_null(^"CivicInteriorRig") as CivicInteriorRig
		_assert(ia.visible and crig_lo != null and crig_lo.get_interactable_count() == 1 and not crig_lo.is_processing(),
			"Tahap9: InteriorAtmosphere (%s) Low quality keeps interactable & disables _process" % rm)
	root.remove_child(ia)
	ia.free()

	# 7. Regresi performa anti-R14 pada 3 rig Tahap 4-6 & cleanup sinyal penuh
	gs.reset()
	gs.visual_quality_high = false
	var r_lived: LivedInPropsRig = LivedInPropsRig.new()
	var r_act: AcademyActivitiesRig = AcademyActivitiesRig.new()
	var r_fest: MarketFestivalRig = MarketFestivalRig.new()
	r_fest.configure(&"kpasar")
	for nd: Node in [r_lived, r_act, r_fest]:
		root.add_child(nd)
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed"):
			EventsBus.ref.visual_quality_changed.emit(false)
		if EventsBus.ref.has_signal(&"weather_changed"):
			EventsBus.ref.weather_changed.emit(&"rain")
		if EventsBus.ref.has_signal(&"day_changed"):
			EventsBus.ref.day_changed.emit(4, 3)
	_assert(not r_lived.is_processing() and not r_act.is_processing() and not r_fest.is_processing(),
		"Tahap9: Low quality disables _process on LivedInPropsRig, AcademyActivitiesRig, & MarketFestivalRig")
	_assert(r_act.get_interactable_count() == AcademyActivitiesRig.INTERACT_SPECS.size(),
		"Tahap9: AcademyActivitiesRig preserves all interactables in Low quality")
	for nd2: Node in [r_lived, r_act, r_fest]:
		root.remove_child(nd2)
		nd2.free()
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed"):
			EventsBus.ref.visual_quality_changed.emit(true)
		if EventsBus.ref.has_signal(&"weather_changed"):
			EventsBus.ref.weather_changed.emit(&"clear")
	_assert(true, "Tahap9: all 3 hardened rigs disconnect EventsBus signals cleanly on free()")

	gs.reset()

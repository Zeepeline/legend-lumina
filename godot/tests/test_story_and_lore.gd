extends SceneTree
## Suite pengujian otomatis headless khusus alur cerita, integritas lore, 3 lapis tujuan,
## reaksi NPC/UI, save/load, dan simulasi end-to-end Prolog hingga Bab 5 Legenda Lumina.

var _passed: int = 0
var _failed: int = 0
var _sections: int = 0
var _started: bool = false
var _finished: bool = false


func _process(_delta: float) -> bool:
	if _finished:
		return true
	if not _started:
		_started = true
		call_deferred(&"_run_all")
	return false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]STORY FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	_test_canon_and_lore_integrity()
	_test_geography_signs_and_localization()
	_test_npc_reactivity_and_badges()
	_test_ui_story_integration()
	await _test_end_to_end_story_playthrough()
	_test_save_load_story_persistence()

	print_rich("[b]Story & Lore Test Summary: %d sections, %d passed, %d failed[/b]" % [_sections, _passed, _failed])
	_finished = true
	quit(0 if (_failed == 0 and _sections == 6) else 1)


func _test_canon_and_lore_integrity() -> void:
	var errors: Array[String] = StoryDatabase.validate_integrity()
	_assert(errors.is_empty(), "StoryDatabase.validate_integrity() 0 errors (got: %s)" % ", ".join(errors))
	_assert(StoryDatabase.STAGES.size() == 19, "19 story stages (0..18) defined")
	_assert(StoryDatabase.LORE_ENTRIES.size() == 11, "11 canonical lore entries defined")

	# Pastikan semua NPC objektif ada di lokalisasi dan benar-benar muncul di minimal satu peta game
	var map_npc_keys: Dictionary = {}
	var map_paths: Array[String] = [
		"res://maps/village.tscn", "res://maps/forest.tscn", "res://maps/deepwood.tscn",
		"res://maps/river.tscn", "res://maps/meadow.tscn", "res://maps/lake.tscn",
		"res://maps/swamp.tscn", "res://maps/snow.tscn", "res://maps/road.tscn",
		"res://maps/kgate.tscn", "res://maps/kpasar.tscn", "res://maps/kpermukiman.tscn",
		"res://maps/kakademi.tscn", "res://maps/kbawah.tscn",
		"res://maps/interiors/temple.tscn", "res://maps/interiors/arsip.tscn",
	]
	for mp: String in map_paths:
		var ps: PackedScene = ResourceLoader.load(mp) as PackedScene
		if ps == null:
			continue
		var inst: Node = ps.instantiate()
		var ys: Node = inst.get_node_or_null("YSorted")
		if ys != null:
			for ch: Node in ys.get_children():
				if ch is NpcActor:
					var key: String = (ch as NpcActor).npc_name_key
					if not key.is_empty():
						map_npc_keys[key] = true
		inst.free()

	for st: Dictionary in StoryDatabase.STAGES:
		var nkey: String = str(st.get("target_npc_key", ""))
		if not nkey.is_empty():
			_assert(map_npc_keys.has(nkey), "Stage %d target_npc_key '%s' exists on an actual map" % [int(st["stage"]), nkey])
			var tr_name: String = TranslationServer.translate(nkey)
			_assert(tr_name != nkey and not tr_name.is_empty(), "Stage %d target_npc_key '%s' localized (%s)" % [int(st["stage"]), nkey, tr_name])

	# Verifikasi variasi pacing: ada non-boss, investigasi, pilihan, perjalanan; Bab 4 & Bab 5 tanpa boss
	var pacing_kinds: Dictionary = {}
	for st: Dictionary in StoryDatabase.STAGES:
		pacing_kinds[st.get("pacing_kind", &"")] = true
	for req_kind: StringName in [&"survival", &"slice_of_life", &"emotional", &"tracking", &"boss", &"investigation", &"choice", &"journey"]:
		_assert(pacing_kinds.has(req_kind), "Story includes pacing variety: %s" % req_kind)

	# Verifikasi batas koordinat lokal StoryManager berada di dalam dimensi masing-masing peta
	var v_size: Vector2 = Vector2(WorldLayout.get_rect(&"village").size)
	for wp: Vector2 in StoryManager.VILLAGE_WOOD_SPOTS:
		_assert(Rect2(Vector2.ZERO, v_size).has_point(wp), "Wood spot %s inside village bounds" % wp)
	_assert(Rect2(Vector2.ZERO, v_size).has_point(StoryManager.VILLAGE_REST_POS), "Rest spot inside village bounds")
	_assert(Rect2(Vector2.ZERO, v_size).has_point(StoryManager.VILLAGE_MILA_GRAVE_POS), "Mila grave spot inside village bounds")
	var f_size: Vector2 = Vector2(WorldLayout.get_rect(&"forest").size)
	for fp: Vector2 in StoryManager.FOREST_TRACK_SPOTS:
		_assert(Rect2(Vector2.ZERO, f_size).has_point(fp), "Forest track spot %s inside forest bounds" % fp)
	var dw_size: Vector2 = Vector2(WorldLayout.get_rect(&"deepwood").size)
	_assert(Rect2(Vector2.ZERO, dw_size).has_point(StoryManager.DEEPWOOD_CONTRACT_POS), "Deepwood contract spot inside deepwood bounds")
	var sn_size: Vector2 = Vector2(WorldLayout.get_rect(&"snow").size)
	_assert(Rect2(Vector2.ZERO, sn_size).has_point(StoryManager.SNOW_RELIEF_POS), "Snow relief spot inside snow bounds")

	_sections += 1


func _test_geography_signs_and_localization() -> void:
	# Verifikasi konsistensi papan penunjuk arah terhadap WorldLayout
	var sv: String = tr("sign_village_1")
	_assert(sv.contains("Barat: Danau Cermin") and sv.contains("Timur: Padang Angin") and sv.contains("Selatan: Hutan Lumina"), "sign_village_1 matches WorldLayout cardinal directions")
	var sr: String = tr("sign_road_1")
	_assert(sr.contains("Utara: Gerbang Kota Lumina") and sr.contains("Selatan: Danau Cermin"), "sign_road_1 matches WorldLayout")
	var sl: String = tr("sign_lake_1")
	_assert(sl.contains("Timur: Desa Lumina") and sl.contains("Utara: Jalan Raya Lama"), "sign_lake_1 matches WorldLayout")
	var srv: String = tr("sign_river_1")
	_assert(srv.contains("Barat: Hutan Lumina") and srv.contains("Timur: Rawa Senja"), "sign_river_1 matches WorldLayout")

	# Verifikasi keselarasan nama bos Ratu Jamur pada quest sq_bandit_hutan_desc
	_assert(tr("enemy_squeen_name") == "Ratu Jamur", "enemy_squeen_name is Ratu Jamur")
	_assert(tr("sq_bandit_hutan_desc").contains("Ratu Jamur"), "sq_bandit_hutan_desc matches enemy_squeen_name (Ratu Jamur)")

	# Verifikasi seluruh key UI cerita baru terlokalisasi
	for k: String in ["ui_story_header", "ui_story_immediate", "ui_story_midterm", "ui_story_longterm", "ui_lore_header", "ui_story_card_title", "ui_start_prolog"]:
		_assert(tr(k) != k and not tr(k).is_empty(), "story localization key '%s' translates cleanly" % k)

	# Verifikasi AudioService menyediakan play_bgm_id & SFX pickup tanpa error
	_assert(AudioService.ref != null and AudioService.ref.has_method(&"play_bgm_id"), "AudioService exposes play_bgm_id")
	if AudioService.ref != null:
		AudioService.ref.play_bgm_id(&"battle")
		AudioService.ref.play_bgm_id(&"village")
		_assert(AudioService.ref._sfx_bank.has(&"pickup"), "AudioService SFX bank defines pickup")

	_sections += 1


func _test_npc_reactivity_and_badges() -> void:
	# Uji badge [Misi] di seluruh tahapan cerita
	_assert(StoryDatabase.is_stage_npc_objective("npc_teguh_name", 0, {}), "Pak Teguh objective at stage 0")
	_assert(StoryDatabase.is_stage_npc_objective("npc_elder_name", 3, {}), "Tetua Bram objective at stage 3")
	_assert(StoryDatabase.is_stage_npc_objective("npc_elder_name", 4, {}), "Tetua Bram objective at stage 4")
	_assert(not StoryDatabase.is_stage_npc_objective("npc_elder_name", 5, {}), "Tetua Bram not objective at stage 5")
	_assert(StoryDatabase.is_stage_npc_objective("npc_guard_name", 5, {"ch1a_day": 2, "ch1a_patrol_state": 0}), "Penjaga Desa objective on Bab 1A Day 2 before patrol")
	_assert(not StoryDatabase.is_stage_npc_objective("npc_guard_name", 5, {"ch1a_day": 2, "ch1a_patrol_state": 1}), "Penjaga Desa clears badge once patrol starts")
	_assert(StoryDatabase.is_stage_npc_objective("npc_elder_name", 6, {"ch1a_day": 3, "ch1a_day3_bram_done": false}), "Tetua Bram objective on Bab 1A Day 3 morning")
	_assert(not StoryDatabase.is_stage_npc_objective("npc_elder_name", 6, {"ch1a_day": 3, "ch1a_day3_bram_done": true}), "Tetua Bram clears Day 3 badge after welcome")
	_assert(StoryDatabase.is_stage_npc_objective("npc_hunter_name", 9, {}), "Pemburu Raka objective at stage 9")
	_assert(not StoryDatabase.is_stage_npc_objective("npc_hunter_name", 9, {"ch1d_raka_met": true}), "Pemburu Raka clears badge after met")
	_assert(StoryDatabase.is_stage_npc_objective("npc_elder_name", 11, {}), "Tetua Bram objective at stage 11")
	_assert(StoryDatabase.is_stage_npc_objective("npc_hermit_name", 13, {}), "Pertapa Sura objective at stage 13")
	_assert(StoryDatabase.is_stage_npc_objective("npc_nila_name", 14, {}), "Penjaga Nila objective at stage 14")
	_assert(StoryDatabase.is_stage_npc_objective("npc_priest_name", 15, {}), "Pendeta Elian objective at stage 15")
	_assert(StoryDatabase.is_stage_npc_objective("npc_ratih_name", 15, {}), "Nenek Ratih objective at stage 15")
	_assert(StoryDatabase.is_stage_npc_objective("npc_elder_name", 16, {}), "Tetua Bram objective at stage 16")
	_assert(StoryDatabase.is_stage_npc_objective("npc_archivist", 17, {}), "Arsiparis objective at stage 17")

	# Uji dialog reaksi NPC berubah mengikuti stage, nama pemain, dan pilihan Bab 4
	# Uji kurva kepercayaan 4 tingkat NPC desa (Hari 1 curiga -> Hari 2 mulai berguna -> Hari 3 diterima -> Stage 11+ orang kepercayaan)
	var guard_d1: Dictionary = StoryDatabase.get_npc_story_override("npc_guard_name", 3, {"ch1a_day": 1}, "Nadia")
	var guard_d3: Dictionary = StoryDatabase.get_npc_story_override("npc_guard_name", 6, {"ch1a_day": 3}, "Nadia")
	var guard_hero: Dictionary = StoryDatabase.get_npc_story_override("npc_guard_name", 11, {}, "Nadia")
	_assert(not guard_d1.is_empty() and str((guard_d1["lines"] as Array)[0]).contains("pendatang"), "Penjaga Desa wary of newcomer on Day 1")
	_assert(not guard_d3.is_empty() and str((guard_d3["lines"] as Array)[0]).contains("Nadia"), "Penjaga Desa softens on Day 3")
	_assert(not guard_hero.is_empty() and str((guard_hero["lines"] as Array)[0]).contains("Hormatku"), "Penjaga Desa gives full respect only after Bab 1D rescue")

	var bram_s9: Dictionary = StoryDatabase.get_npc_story_override("npc_elder_name", 9, {}, "Nadia")
	_assert(not bram_s9.is_empty() and str((bram_s9["lines"] as Array)[0]).contains("Jangan nekat"), "Tetua Bram hesitates/warns newcomer at start of Bab 1D (stage 9)")

	var st_d2_patrol: Dictionary = StoryDatabase.get_stage_for(5, {"ch1a_day": 2, "ch1a_patrol_state": 0})
	_assert(str(st_d2_patrol.get("stage_title", "")).contains("Hari 2"), "get_stage_for(5) reports Hari 2 Penjaga Desa objective")
	var st_d3_bram: Dictionary = StoryDatabase.get_stage_for(6, {"ch1a_day": 3, "ch1a_day3_bram_done": false})
	_assert(str(st_d3_bram.get("stage_title", "")).contains("Hari 3"), "get_stage_for(6) reports Hari 3 Tetua Bram objective")

	var lina_pre: Dictionary = StoryDatabase.get_npc_story_override("npc_lina_name", 5, {"ch1a_day": 1}, "Nadia")
	var lina_raid: Dictionary = StoryDatabase.get_npc_story_override("npc_lina_name", 9, {}, "Nadia")
	var lina_after: Dictionary = StoryDatabase.get_npc_story_override("npc_lina_name", 11, {}, "Nadia")
	_assert(not lina_pre.is_empty() and str((lina_pre["lines"] as Array)[0]).contains("Nadia"), "Lina reacts with custom player_name at stage 5")
	_assert(not lina_raid.is_empty() and str((lina_raid["lines"] as Array)[0]).contains("Mila"), "Lina mourns Mila after raid")
	var lina_after_text: String = str((lina_after["lines"] as Array)[0])
	_assert(not lina_after.is_empty() and (lina_after_text.contains("pulang") or lina_after_text.contains("kembali")), "Lina reacts to rescued villagers at stage 11+")

	var bram_c: Dictionary = StoryDatabase.get_npc_story_override("npc_elder_name", 17, {"ch4_bram_choice": "confront"}, "Nadia")
	var bram_g: Dictionary = StoryDatabase.get_npc_story_override("npc_elder_name", 17, {"ch4_bram_choice": "gentle"}, "Nadia")
	_assert(str((bram_c["lines"] as Array)[0]) != str((bram_g["lines"] as Array)[0]), "Tetua Bram reaction at stage 17 reflects player choice (confront vs gentle)")

	var lore_c: Array[Dictionary] = StoryDatabase.unlocked_lore(17, {"ch4_bram_confessed": true, "ch4_bram_choice": "confront"}, "Nadia")
	var lore_g: Array[Dictionary] = StoryDatabase.unlocked_lore(17, {"ch4_bram_confessed": true, "ch4_bram_choice": "gentle"}, "Nadia")
	var body_c: String = ""
	var body_g: String = ""
	for e: Dictionary in lore_c:
		if (e["id"] as StringName) == &"lore_pengakuan_bram":
			body_c = str(e["body"])
	for e: Dictionary in lore_g:
		if (e["id"] as StringName) == &"lore_pengakuan_bram":
			body_g = str(e["body"])
	_assert(not body_c.is_empty() and not body_g.is_empty() and body_c != body_g, "Lore entry IX adapts to Bab 4 choice")
	_assert(body_c.contains("Nadia") and body_g.contains("Nadia"), "Lore entries format custom player name")

	_sections += 1


func _test_ui_story_integration() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore active for UI story integration")
	if gs == null:
		return
	gs.reset()
	gs.player_name = "Bima"
	gs.set_story_stage(10)

	# 1) HUD menampilkan tujuan cerita aktif + wayfinder mengarah ke Hutan Dalam dari Desa Lumina
	var hud_ps: PackedScene = ResourceLoader.load("res://ui/hud.tscn") as PackedScene
	var hud: HudOverlay = hud_ps.instantiate() as HudOverlay
	root.add_child(hud)
	_assert(hud.quest_title_label.text.contains("Bab 1D"), "HUD QuestCard displays active chapter title at stage 10")
	_assert(hud.quest_desc_label.text.contains("Kapten Pemburu Budak"), "HUD QuestCard displays immediate story objective")
	var wf_10: Dictionary = hud.compute_quest_wayfinder_for(Vector2(3512.0, 3428.0))
	_assert(str(wf_10.get("label", "")) == "Hutan Dalam", "HUD story wayfinder points from village to Hutan Dalam at stage 10")
	gs.set_story_stage(4)
	var wf_4: Dictionary = hud.compute_quest_wayfinder_for(Vector2(3512.0, 3428.0))
	_assert(wf_4.is_empty(), "HUD story wayfinder stays local when player already in target region (stage 4 village)")
	# Verifikasi gerbang quest Kapten Bandit: tersembunyi di Bab 1A (stage 4), terbuka di sandbox (0) & Bab 1D (9)
	_assert(not QuestDatabase.is_quest_unlocked_for_story(&"q_forest_bandits", 4), "q_forest_bandits locked during Bab 1A (stage 4)")
	_assert(not QuestDatabase.is_quest_unlocked_for_story(&"sq_bandit_hutan", 4), "sq_bandit_hutan locked during Bab 1A (stage 4)")
	_assert(QuestDatabase.is_quest_unlocked_for_story(&"q_forest_bandits", 0) and QuestDatabase.is_quest_unlocked_for_story(&"sq_bandit_hutan", 0), "Bandit captain quests remain available in sandbox (stage 0)")
	_assert(QuestDatabase.is_quest_unlocked_for_story(&"q_forest_bandits", 9) and QuestDatabase.is_quest_unlocked_for_story(&"sq_bandit_hutan", 9), "Bandit captain quests unlock at Bab 1D (stage 9)")
	var aq_ch1a: Dictionary = QuestDatabase.active_quest_for(gs.quest_snapshot(), [], 4, [])
	var aq_ch1a_id: StringName = aq_ch1a.get("id", &"") as StringName
	_assert(aq_ch1a_id != &"q_forest_bandits" and aq_ch1a_id != &"sq_bandit_hutan", "active_quest_for at stage 4 does not spoil bandit captain quests (got '%s')" % String(aq_ch1a_id))
	var b_ch1a: Array[Dictionary] = QuestDatabase.quests_for_layer(&"bounty", 4)
	var has_bandit_bounty_ch1a: bool = false
	for bq: Dictionary in b_ch1a:
		var bqid: StringName = bq.get("id", &"") as StringName
		if bqid == &"q_forest_bandits" or bqid == &"sq_bandit_hutan":
			has_bandit_bounty_ch1a = true
	_assert(not has_bandit_bounty_ch1a, "Journal bounty layer hides bandit captain quests during Bab 1A (stage 4)")
	gs.set_story_stage(12)
	var wf_12: Dictionary = hud.compute_quest_wayfinder_for(Vector2(3512.0, 3428.0))
	_assert(str(wf_12.get("label", "")) == "Gua Batu", "HUD story wayfinder supports special marker Gua Batu at stage 12")
	root.remove_child(hud)
	hud.free()

	# 2) JournalMenu menampilkan 3 Lapis Tujuan & Catatan Lore Terungkap
	gs.set_story_stage(15)
	gs.flags["mila_buried"] = true
	gs.flags["ch1d_contract_found"] = true
	gs.flags["ch2_cave_stele_read"] = true
	gs.flags["boss_witch"] = true
	gs.flags["ch3_snow_relief_read"] = true
	var jrn_ps: PackedScene = ResourceLoader.load("res://ui/journal_menu.tscn") as PackedScene
	var jrn: JournalMenu = jrn_ps.instantiate() as JournalMenu
	root.add_child(jrn)
	jrn._rebuild()
	var texts: Array[String] = []
	_collect_label_texts(jrn.list_box, texts)
	var joined: String = "\n".join(texts)
	_assert(joined.contains("Alur Cerita Utama"), "JournalMenu renders main story header")
	_assert(joined.contains("Tujuan Sekarang:") and joined.contains("Misteri Tengah:") and joined.contains("Misteri Benua:"), "JournalMenu renders all 3 narrative goal layers")
	_assert(joined.contains("Catatan Lore Terungkap (6/11)"), "JournalMenu renders unlocked lore counter (6/11)")
	_assert(joined.contains("Bima"), "JournalMenu formats player name inside lore entries")
	root.remove_child(jrn)
	jrn.free()

	# 3) WorldMapMenu menandai wilayah target cerita
	var wm_ps: PackedScene = ResourceLoader.load("res://ui/world_map.tscn") as PackedScene
	var wm: WorldMapMenu = wm_ps.instantiate() as WorldMapMenu
	root.add_child(wm)
	wm._on_region_selected(&"lake")
	_assert(wm.info_label.text.contains("* Cerita:"), "WorldMap footer highlights active story region (lake at stage 15)")
	root.remove_child(wm)
	wm.free()

	# 4) ReadableProp menyisipkan tujuan cerita aktif pada Papan Pengumuman
	var rp: ReadableProp = ReadableProp.new()
	rp.configure(&"board_test", "ui_board_village", true, PackedStringArray(["board_vil_1"]))
	var notice: String = rp._build_active_quest_notice()
	_assert(notice.contains("Bab 4") and notice.contains("Pendeta Elian"), "ReadableProp notice board reflects active story stage 15")
	rp.free()

	# 5) PauseMenu menampilkan tombol Mulai Cerita (Prolog) saat stage 0 & menyembunyikannya saat cerita aktif
	var pm_ps: PackedScene = ResourceLoader.load("res://ui/pause_menu.tscn") as PackedScene
	var pm: PauseMenu = pm_ps.instantiate() as PauseMenu
	gs.set_story_stage(0)
	root.add_child(pm)
	var start_btn: Button = pm.find_child("StartStoryBtn", true, false) as Button
	_assert(start_btn != null and start_btn.visible, "PauseMenu shows StartStoryBtn at story_stage 0")
	gs.set_story_stage(5)
	pm._refresh_labels()
	_assert(start_btn != null and not start_btn.visible, "PauseMenu hides StartStoryBtn once story started")
	root.remove_child(pm)
	pm.free()

	# 6) NpcActor memancarkan dialog reaksi cerita kontekstual saat berbicara di luar cutscene
	var npc_ps: PackedScene = ResourceLoader.load("res://systems/npc/npc.tscn") as PackedScene
	var lina_npc: NpcActor = npc_ps.instantiate() as NpcActor
	lina_npc.name = "LinaTest"
	lina_npc.npc_name_key = "npc_lina_name"
	lina_npc.dialogue = ResourceLoader.load("res://data/dialogues/villager_greet.tres") as DialogueData
	gs.player_name = "Bima"
	gs.set_story_stage(9)
	var captured: Array[String] = []
	var on_dlg: Callable = func(d: DialogueData) -> void:
		if d != null:
			for ln: String in d.line_keys:
				captured.append(ln)
	EventsBus.ref.dialogue_requested.connect(on_dlg)
	root.add_child(lina_npc)
	lina_npc._on_interacted(null)
	EventsBus.ref.dialogue_requested.disconnect(on_dlg)
	var cap_joined: String = "\n".join(captured)
	_assert(cap_joined.contains("Mila") and cap_joined.contains("Bima"), "NpcActor emits contextual story reaction dialogue at stage 9")
	root.remove_child(lina_npc)
	lina_npc.free()

	gs.reset()
	_sections += 1


func _collect_label_texts(node: Node, out: Array[String]) -> void:
	if node is Label:
		out.append((node as Label).text)
	for ch: Node in node.get_children():
		_collect_label_texts(ch, out)


func _test_end_to_end_story_playthrough() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sc: SceneService = SceneService.ref
	_assert(gs != null and sc != null, "Autoloads ready for E2E story playthrough")
	if gs == null or sc == null:
		return

	var world_root: Node2D = Node2D.new()
	world_root.name = "TestWorldRoot"
	root.add_child(world_root)
	sc.setup(world_root, null)

	var sm: StoryManager = StoryManager.new()
	sm.headless_fast_mode = true
	sm.pending_test_name = "Surya"
	sm.pending_test_choice = "gentle"
	root.add_child(sm)

	gs.reset()

	# --- PROLOG (Stage 0 -> 1 -> 2 -> 3) ---
	await sm.start_prolog()
	_assert(gs.story_stage == 1, "E2E Prolog reaches stage 1 at riverbank")
	_assert(gs.skin_id == &"mc2_slave", "E2E Prolog starts with mc2_slave skin")
	_assert(sm._spring_node != null and is_instance_valid(sm._spring_node), "E2E ReflectionSpring spawned")
	var expected_spring: Vector2 = sm.region_to_parent_pos(&"river", StoryManager.RIVER_PROLOG_SPRING_POS)
	_assert(sm._spring_node.global_position.distance_to(expected_spring) < 2.0, "E2E ReflectionSpring anchored at fixed safe riverbank pos (never flees)")

	var pl: Node2D = sc.get_current_player()
	# Verifikasi cuci muka bebas di sembarang tepi sungai (jauh dari ReflectionSpring) & mati di daratan kering
	pl.global_position = sm.region_to_parent_pos(&"river", Vector2(92.0, 736.0))
	sm._update_riverbank_wash_spot()
	_assert(sm._river_wash_node == null or not sm._river_wash_node.monitorable, "E2E RiverbankWashSpot stays inactive far inland")
	pl.global_position = sm.region_to_parent_pos(&"river", Vector2(248.0, 664.0))
	sm._update_riverbank_wash_spot()
	_assert(sm._river_wash_node != null and is_instance_valid(sm._river_wash_node) and sm._river_wash_node.monitorable, "E2E RiverbankWashSpot activates on any distant riverbank edge")

	(sm._river_wash_node as Interactable).interact(pl)
	await process_frame
	_assert(gs.story_stage == 2 and gs.player_name == "Surya", "E2E Arbitrary riverbank wash sets custom player_name & stage 2")
	_assert(sm._spring_node == null and sm._river_wash_node == null, "E2E Both ReflectionSpring and RiverbankWashSpot cleaned up after wash")

	var p_parent: Node = pl.get_parent()
	var berry: Interactable = p_parent.get_node_or_null("PrologBerry") as Interactable
	var branch: Interactable = p_parent.get_node_or_null("PrologBranch") as Interactable
	_assert(berry != null and branch != null, "E2E Prolog survival items spawned")
	_assert(berry != null and not sm._is_world_pos_water(berry.global_position), "E2E PrologBerry spawned safely on dry land")
	_assert(branch != null and not sm._is_world_pos_water(branch.global_position), "E2E PrologBranch spawned safely on dry land")
	if berry != null:
		berry.interact(pl)
	if branch != null:
		branch.interact(pl)
	await process_frame
	_assert(gs.owned_weapons.has(&"starter_sword") and gs.equipped_weapon_id == &"starter_sword", "E2E PrologBranch grants and equips emergency starter_sword into bag")
	_assert(int(gs.flags.get("prolog_step", 0)) == 2, "E2E Prolog transitions to bandit combat tutorial (step 2)")

	EventsBus.ref.enemy_defeated.emit(&"slaver", 10, 5)
	await process_frame
	await process_frame
	_assert(int(gs.flags.get("prolog_step", 0)) == 3, "E2E Prolog finishes combat tutorial (step 3)")

	# Anti-zombie Step 6: bila pemain sudah di luar river (mis. forest), _finish_prolog_combat_tutorial tidak membalikkan waypoint ke ToForest
	await sc.change_map("res://maps/forest.tscn", &"from_river", false)
	await process_frame
	sm._clear_waypoint()
	await sm._finish_prolog_combat_tutorial()
	_assert(not sm._has_waypoint, "E2E Anti-zombie Step 6 does not set ToForest waypoint after player left river")

	# Anti-soft-lock kedatangan Desa: meski pemain masuk village saat _busy==true (map_changed terlewat),
	# cek throttled _process wajib memicu _play_village_arrival begitu _busy==false!
	sm._busy = true
	await sc.change_map("res://maps/village.tscn", &"from_forest", false)
	await process_frame
	_assert(gs.story_stage == 2, "E2E Precondition: map_changed skipped village arrival while _busy == true")
	sm._busy = false
	sm._process(0.30)
	await process_frame
	await process_frame
	_assert(gs.story_stage == 3, "E2E Anti-soft-lock _process triggers village arrival and advances to stage 3")

	# --- BAB 1A (Stage 3 -> 4 -> 5 -> 6) ---
	_assert(sm.try_handle_npc_interaction("npc_elder_name", null), "E2E Tetua Bram handles stage 3 intro")
	await process_frame
	await process_frame
	_assert(gs.story_stage == 4, "E2E Tetua Bram intro advances to stage 4")

	# Verifikasi BUG FIX koordinat global + highlight & panah kompas kayu bakar Bab 1A!
	var v_rect: Rect2 = Rect2(WorldLayout.get_rect(&"village"))
	_assert(sm._house_highlight_node == null, "E2E House highlight cleaned up cleanly after Bram intro cutscene")
	_assert(sm._has_waypoint and v_rect.has_point(sm._waypoint_pos), "E2E Golden compass points to firewood inside village at stage 4")
	_assert(sm._wood_nodes.size() == 3, "E2E 3 firewood bundles spawned")
	for wn: Area2D in sm._wood_nodes:
		_assert(v_rect.has_point(wn.global_position), "E2E Firewood %s inside global village rect (%s)" % [wn.name, wn.global_position])
		_assert(wn.get_node_or_null("GroundGlow") != null and wn.get_node_or_null("Beacon") != null, "E2E Firewood %s has ground glow & beacon" % wn.name)

	var wood_copy: Array[Area2D] = sm._wood_nodes.duplicate()
	for wn: Area2D in wood_copy:
		(wn as Interactable).interact(sc.get_current_player())
	_assert(int(gs.flags.get("ch1a_wood_count", 0)) == 3, "E2E Collected 3/3 firewood")
	_assert(sm._wood_nodes.is_empty() and sm._has_waypoint and v_rect.has_point(sm._waypoint_pos), "E2E Compass redirects back to Tetua Bram after 3/3 firewood")

	_assert(sm.try_handle_npc_interaction("npc_elder_name", null), "E2E Tetua Bram handles wood check at stage 4")
	await process_frame
	await process_frame
	_assert(gs.story_stage == 5 and gs.skin_id == &"mc2" and int(gs.flags.get("ch1a_day", 0)) == 1, "E2E Bram grants village clothes (mc2) & advances to stage 5 Day 1")
	_assert(sm._mila_node != null and v_rect.has_point(sm._mila_node.global_position), "E2E Mila #1 spawned inside global village rect")
	_assert(sm._has_waypoint and sm._waypoint_pos.distance_to(sm._mila_node.global_position) < 4.0, "E2E Compass points to Mila #1 on Day 1")

	# --- BAB 1A HARI 1: Mila #1 malu-malu -> Tidur Malam Hari 1 TENANG (TIDAK langsung diserbu!) ---
	var mila_ia: Interactable = sm._mila_node.get_node_or_null("Interactable") as Interactable
	_assert(mila_ia != null, "E2E Mila #1 interactable present")
	var bread_before: int = InventoryLogic.count_item(gs.inventory, &"bread_mila")
	if mila_ia != null:
		mila_ia.interact(sc.get_current_player())
	await process_frame
	await process_frame
	_assert(gs.story_stage == 5 and int(gs.flags.get("ch1a_mila_meetings", 0)) == 1, "E2E Mila #1 shy greeting stays at stage 5 Day 1 (mila_meetings=1)")
	_assert(InventoryLogic.count_item(gs.inventory, &"bread_mila") == bread_before + 1, "E2E Mila #1 gives bread_mila item to inventory")
	_assert(sm._rest_node != null and v_rect.has_point(sm._rest_node.global_position), "E2E Day 1 calm rest spot spawned inside village")
	var day_before_n1: int = gs.world_day
	(sm._rest_node as Interactable).interact(sc.get_current_player())
	await process_frame
	await process_frame
	_assert(gs.story_stage == 5 and int(gs.flags.get("ch1a_day", 0)) == 2 and gs.world_day == day_before_n1 + 1, "E2E Night 1 is CALM (no raid!): advances to Day 2 morning")

	# --- BAB 1A HARI 2: Penjaga Desa -> Boneka Latihan -> 2 Jejak Asing + Debrief Raka -> Mila #2 (Pita Merah) -> Tidur Malam Hari 2 TENANG ---
	_assert(sm.try_handle_npc_interaction("npc_guard_name", null), "E2E Penjaga Desa handles Day 2 patrol briefing")
	await process_frame
	await process_frame
	_assert(int(gs.flags.get("ch1a_patrol_state", 0)) == 1 and sm._practice_node != null and v_rect.has_point(sm._practice_node.global_position), "E2E Practice dummy spawned inside village on Day 2")
	(sm._practice_node as Interactable).interact(sc.get_current_player())
	await process_frame
	await process_frame
	_assert(bool(gs.flags.get("ch1a_practice_done", false)) and sm._patrol_nodes.size() == 2, "E2E Practice drill spawns 2 southern border patrol clues")
	var patrol_copy: Array[Area2D] = sm._patrol_nodes.duplicate()
	var gold_before_patrol: int = gs.gold
	for pn: Area2D in patrol_copy:
		_assert(v_rect.has_point(pn.global_position), "E2E Patrol clue %s inside village rect" % pn.name)
		(pn as Interactable).interact(sc.get_current_player())
		await process_frame
	await process_frame
	await process_frame
	_assert(int(gs.flags.get("ch1a_patrol_state", 0)) == 2 and gs.gold == gold_before_patrol + 15, "E2E Both patrol clues complete Raka debrief & pay +15G")
	_assert(sm._mila_node != null, "E2E Mila #2 spawned after Day 2 patrol debrief")
	var mila2_ia: Interactable = sm._mila_node.get_node_or_null("Interactable") as Interactable if sm._mila_node != null else null
	if mila2_ia != null:
		mila2_ia.interact(sc.get_current_player())
	await process_frame
	await process_frame
	_assert(int(gs.flags.get("ch1a_mila_meetings", 0)) == 2 and sm._rest_node != null, "E2E Mila #2 red-ribbon talk completes & spawns Day 2 calm rest spot")
	var day_before_n2: int = gs.world_day
	if sm._rest_node != null:
		(sm._rest_node as Interactable).interact(sc.get_current_player())
	await process_frame
	await process_frame
	_assert(gs.story_stage == 6 and int(gs.flags.get("ch1a_day", 0)) == 3 and gs.world_day == day_before_n2 + 1, "E2E Night 2 is CALM (no raid!): advances to Day 3 morning (stage 6)")

	# --- BAB 1A HARI 3: Tetua Bram menerima sebagai tetangga -> Mila #3 -> Malam Hari 3 Badai (Bab 1B) ---
	_assert(sm.try_handle_npc_interaction("npc_elder_name", null), "E2E Tetua Bram handles Day 3 acceptance welcome")
	await process_frame
	await process_frame
	_assert(bool(gs.flags.get("ch1a_day3_bram_done", false)) and sm._mila_node != null, "E2E Day 3 Bram welcome sets flag & spawns Mila #3")
	var mila3_ia: Interactable = sm._mila_node.get_node_or_null("Interactable") as Interactable if sm._mila_node != null else null
	if mila3_ia != null:
		mila3_ia.interact(sc.get_current_player())
	await process_frame
	await process_frame
	_assert(int(gs.flags.get("ch1a_mila_meetings", 0)) == 3 and sm._rest_node != null and v_rect.has_point(sm._rest_node.global_position), "E2E Mila #3 completes & spawns Day 3 rest spot")
	_assert(sm._house_highlight_node == null and sm._has_waypoint and sm._waypoint_pos.distance_to(sm._rest_node.global_position) < 4.0, "E2E Compass points to Day 3 rest spot & house highlight cleared")

	# --- BAB 1B (Stage 6 -> 7 -> 8) ---
	(sm._rest_node as Interactable).interact(sc.get_current_player())
	await process_frame
	await process_frame
	_assert(gs.story_stage == 7 and gs.world_hour >= 22.49 and gs.world_hour < 23.0, "E2E Storm raid triggers on Night 3 (stage 7, ~22:30)")
	_assert(not sm._has_waypoint, "E2E Waypoint cleared cleanly when storm raid begins")

	EventsBus.ref.enemy_defeated.emit(&"slaver", 25, 10)
	_assert(int(gs.flags.get("ch1b_slavers_left", 0)) == 1, "E2E 1 slaver left after first kill")
	EventsBus.ref.enemy_defeated.emit(&"slaver", 25, 10)
	await process_frame
	await process_frame
	_assert(gs.story_stage == 8, "E2E Defeating 2 slavers advances to stage 8")
	_assert(gs.owned_weapons.has(&"iron_sword") and gs.equipped_weapon_id == &"iron_sword", "E2E Iron sword acquired and equipped")

	# --- BAB 1C (Stage 8 -> 9): Pemakaman Mila ---
	var grave: Interactable = sc.get_current_player().get_parent().get_node_or_null("MilaGraveSpot") as Interactable
	_assert(grave != null and v_rect.has_point(grave.global_position), "E2E MilaGraveSpot spawned inside global village rect")
	if grave != null:
		grave.interact(sc.get_current_player())
	await process_frame
	await process_frame
	_assert(gs.story_stage == 9 and bool(gs.flags.get("mila_buried", false)), "E2E Burying Mila sets mila_buried and advances to stage 9")

	# --- BAB 1D (Stage 9 -> 10 -> 11 -> 12): Pelacakan Hutan & Markas Bandit ---
	await sc.change_map("res://maps/forest.tscn", &"from_village", false)
	await process_frame
	await process_frame
	_assert(sm.try_handle_npc_interaction("npc_hunter_name", null), "E2E Pemburu Raka briefing at stage 9")
	await process_frame
	var f_parent: Node = sc.get_current_player().get_parent()
	var tr1: Interactable = f_parent.get_node_or_null("SlaverTrackMud") as Interactable
	var tr2: Interactable = f_parent.get_node_or_null("SlaverTrackCloth") as Interactable
	_assert(tr1 != null and tr2 != null, "E2E 2 forest tracking clues spawned")
	if tr1 != null:
		tr1.interact(sc.get_current_player())
	await process_frame
	if tr2 != null:
		tr2.interact(sc.get_current_player())
	await process_frame
	_assert(gs.story_stage == 10, "E2E Inspecting both forest tracks advances to stage 10")

	# Uji negatif Arena: mengalahkan slaver_captain di Arena TIDAK boleh memajukan Bab 1D!
	await sc.change_map("res://maps/interiors/arena.tscn", &"default", false)
	await process_frame
	EventsBus.ref.enemy_defeated.emit(&"slaver_captain", 160, 100)
	await process_frame
	_assert(gs.story_stage == 10 and not bool(gs.flags.get("ch1d_captain_defeated_in_deepwood", false)), "E2E Arena slaver_captain does NOT prematurely trigger Deepwood Bab 1D")

	# Masuk Hutan Dalam (dengan boss_slaver_captain seolah sudah true dari Arena -> cek anti-softlock StoryBanditCaptain!)
	gs.set_flag(&"boss_slaver_captain", true)
	await sc.change_map("res://maps/deepwood.tscn", &"from_forest", false)
	await process_frame
	await process_frame
	var dw_parent: Node = sc.get_current_player().get_parent()
	_assert(dw_parent.get_node_or_null("StoryBanditCaptain") != null, "E2E Anti-softlock spawns StoryBanditCaptain in deepwood if Arena beat captain first")
	_assert(sm.try_handle_npc_interaction("npc_sambo_name", null), "E2E Sambo provides camp & Aurel hint at stage 10")
	await process_frame

	EventsBus.ref.enemy_defeated.emit(&"slaver_captain", 160, 100)
	await process_frame
	await process_frame
	var contract: Interactable = dw_parent.get_node_or_null("SlaverContractSpot") as Interactable
	_assert(contract != null, "E2E SlaverContractSpot spawned after defeating captain in deepwood")
	if contract != null:
		contract.interact(sc.get_current_player())
	await process_frame
	await process_frame
	_assert(gs.story_stage == 11 and bool(gs.flags.get("ch1d_contract_found", false)), "E2E Inspecting contract & freeing villagers advances to stage 11")

	await sc.change_map("res://maps/village.tscn", &"from_forest", false)
	await process_frame
	_assert(sm.try_handle_npc_interaction("npc_elder_name", null), "E2E Reporting contract to Tetua Bram at stage 11")
	await process_frame
	await process_frame
	_assert(gs.story_stage == 12, "E2E Bram report advances to Bab 2 (stage 12)")

	# --- BAB 2 (Stage 12 -> 13 -> 14): Gua Batu & Rawa Senja ---
	await sc.change_map("res://maps/cave.tscn", &"default", false)
	await process_frame
	gs.set_flag(&"boss_golemk", true)
	EventsBus.ref.enemy_defeated.emit(&"golemk", 120, 80)
	await process_frame
	await process_frame
	var cave_stele: Interactable = sc.get_current_player().get_parent().get_node_or_null("CaveSealStele") as Interactable
	_assert(cave_stele != null, "E2E CaveSealStele spawned after Golem Purba defeated")
	if cave_stele != null:
		cave_stele.interact(sc.get_current_player())
	await process_frame
	await process_frame
	_assert(gs.story_stage == 13 and bool(gs.flags.get("ch2_cave_stele_read", false)), "E2E Reading CaveSealStele advances to stage 13")

	await sc.change_map("res://maps/swamp.tscn", &"from_meadow", false)
	await process_frame
	_assert(sm.try_handle_npc_interaction("npc_hermit_name", null), "E2E Pertapa Sura introduces Morgath at stage 13")
	await process_frame
	gs.set_flag(&"boss_witch", true)
	EventsBus.ref.enemy_defeated.emit(&"witch", 180, 120)
	await process_frame
	await process_frame
	_assert(gs.story_stage == 14 and bool(gs.flags.get("ch2_morgath_resolved", false)), "E2E Defeating Morgath reveals Selene & advances to Bab 3 (stage 14)")

	# --- BAB 3 (Stage 14 -> 15): Puncak Beku & Kryos ---
	await sc.change_map("res://maps/snow.tscn", &"from_meadow", false)
	await process_frame
	_assert(sm.try_handle_npc_interaction("npc_nila_name", null), "E2E Penjaga Nila briefing at stage 14")
	await process_frame
	gs.set_flag(&"boss_kryos", true)
	EventsBus.ref.enemy_defeated.emit(&"kryos", 240, 180)
	await process_frame
	await process_frame
	var snow_stele: Interactable = sc.get_current_player().get_parent().get_node_or_null("SnowReliefStele") as Interactable
	_assert(snow_stele != null, "E2E SnowReliefStele spawned after Kryos calmed")
	if snow_stele != null:
		snow_stele.interact(sc.get_current_player())
	await process_frame
	await process_frame
	_assert(gs.story_stage == 15 and bool(gs.flags.get("ch3_snow_relief_read", false)), "E2E Reading SnowReliefStele advances to Bab 4 (stage 15)")

	# --- BAB 4 (Stage 15 -> 16 -> 17): Investigasi Tanpa Boss & Pilihan Pemain ---
	await sc.change_map("res://maps/interiors/temple.tscn", &"default", false)
	await process_frame
	_assert(sm.try_handle_npc_interaction("npc_priest_name", null), "E2E Pendeta Elian temple resonance clue at stage 15")
	await process_frame
	_assert(gs.story_stage == 15 and bool(gs.flags.get("ch4_clue_temple", false)), "E2E Temple clue alone keeps stage 15 until Ratih clue gathered")

	await sc.change_map("res://maps/lake.tscn", &"from_temple", false)
	await process_frame
	_assert(sm.try_handle_npc_interaction("npc_ratih_name", null), "E2E Nenek Ratih 16-years-ago clue at stage 15")
	await process_frame
	_assert(gs.story_stage == 16 and bool(gs.flags.get("ch4_clue_ratih", false)), "E2E Gathering both Bab 4 clues advances to stage 16")

	await sc.change_map("res://maps/village.tscn", &"from_lake", false)
	await process_frame
	sm.pending_test_choice = "gentle"
	_assert(sm.try_handle_npc_interaction("npc_elder_name", null), "E2E Tetua Bram confrontation & choice at stage 16")
	await process_frame
	await process_frame
	_assert(gs.story_stage == 17 and str(gs.flags.get("ch4_bram_choice", "")) == "gentle" and bool(gs.flags.get("ch4_bram_confessed", false)), "E2E Bab 4 choice 'gentle' recorded and advances to Bab 5 (stage 17)")

	# Verifikasi cabang alternatif Bab 4 ('confront') secara langsung juga menghasilkan reaksi penyesalan Bram
	var scenes_before_alt: int = sm.recorded_dialogues.size()
	gs.set_story_stage(16)
	gs.flags["ch4_bram_confessed"] = false
	sm.recorded_dialogues.clear()
	sm.pending_test_choice = "confront"
	_assert(sm.try_handle_npc_interaction("npc_elder_name", null), "E2E Tetua Bram handles alternate choice 'confront'")
	await process_frame
	await process_frame
	var confront_text: String = ""
	for rec: Dictionary in sm.recorded_dialogues:
		confront_text += "\n" + "\n".join(rec.get("lines", []) as Array)
	_assert(gs.story_stage == 17 and str(gs.flags.get("ch4_bram_choice", "")) == "confront" and confront_text.contains("pengecut"), "E2E Bab 4 choice 'confront' triggers distinct Bram apology dialogue")

	# Kembalikan ke state gentle untuk lanjut ke Bab 5
	gs.flags["ch4_bram_choice"] = "gentle"

	# --- BAB 5 (Stage 17 -> 18): Kota Lumina & Arsip Akademi ---
	await sc.change_map("res://maps/kgate.tscn", &"from_road", false)
	await process_frame
	_assert(sm.try_handle_npc_interaction("npc_bratasena", null), "E2E Kapten Bratasena welcomes player at stage 17")
	await process_frame
	_assert(bool(gs.flags.get("ch5_gate_met", false)), "E2E ch5_gate_met set")

	var gold_pre_arc: int = gs.gold
	await sc.change_map("res://maps/interiors/arsip.tscn", &"default", false)
	await process_frame
	_assert(sm.try_handle_npc_interaction("npc_archivist", null), "E2E Arsiparis reveals archives at stage 17")
	await process_frame
	await process_frame
	_assert(gs.story_stage == 18 and bool(gs.flags.get("ch5_archive_read", false)), "E2E Arsip Akademi completes Bab 5 (stage 18)")
	_assert(gs.gold >= gold_pre_arc + 150, "E2E Bab 5 completion grants 150 Gold reward")

	# Pastikan SEMUA 11 catatan lore kini terbuka!
	var all_lore: Array[Dictionary] = StoryDatabase.unlocked_lore(gs.story_stage, gs.flags, gs.player_name)
	_assert(all_lore.size() == StoryDatabase.LORE_ENTRIES.size(), "E2E All 11/11 canonical lore entries unlocked by stage 18 (got %d)" % all_lore.size())
	_assert(scenes_before_alt + sm.recorded_dialogues.size() >= 18, "E2E Substantial story narration recorded (%d scenes)" % (scenes_before_alt + sm.recorded_dialogues.size()))

	# Cleanup scene tree cleanly
	if sc._current_map != null:
		if sc._current_map is BenuaWorld:
			(sc._current_map as BenuaWorld).cleanup()
		sc._current_map.queue_free()
		sc._current_map = null
		sc._current_player = null
		sc._benua_world = null
	sc.setup(null, null)
	root.remove_child(sm)
	sm.free()
	root.remove_child(world_root)
	world_root.free()
	await process_frame

	_sections += 1


func _test_save_load_story_persistence() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	_assert(gs != null and sv != null, "SaveService & GameStateStore ready for story persistence test")
	if gs == null or sv == null:
		return

	var test_dir: String = "user://test_story_saves"
	sv.delete_slot(77, test_dir)

	# Simpan progres pada stage 17 dengan nama custom dan pilihan 'confront'
	gs.reset()
	gs.player_name = "Rendra"
	gs.set_story_stage(17)
	gs.flags["mila_buried"] = true
	gs.flags["ch4_bram_choice"] = "confront"
	gs.flags["ch4_bram_confessed"] = true
	gs.skin_id = &"mc2"
	_assert(sv.save_slot(77, test_dir), "Story save slot writes cleanly")

	# Verifikasi reset() mengembalikan ke default
	gs.reset()
	_assert(gs.player_name == "Arka" and gs.story_stage == 0, "GameStateStore.reset() resets player_name and story_stage")

	# Verifikasi load_slot() memulihkan player_name, story_stage, dan pilihan Bab 4!
	_assert(sv.load_slot(77, test_dir), "Story save slot loads cleanly")
	_assert(gs.player_name == "Rendra", "Loaded player_name matches 'Rendra'")
	_assert(gs.story_stage == 17, "Loaded story_stage matches 17")
	_assert(str(gs.flags.get("ch4_bram_choice", "")) == "confront", "Loaded Bab 4 choice matches 'confront'")
	_assert(gs.skin_id == &"mc2", "Loaded skin_id matches mc2")

	sv.delete_slot(77, test_dir)
	gs.reset()
	_sections += 1

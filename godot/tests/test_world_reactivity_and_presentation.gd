extends SceneTree
## Suite pengujian otomatis headless untuk:
## 1) Reaktivitas cuaca & atmosfer pasca-bos (Rawa Senja / Morgath & Puncak Beku / Kryos)
## 2) Altar Kristal Lumina asli di Kuil Danau + Prasasti Akar Purba Reruntuhan Aurel
## 3) Makam Mila permanen di Desa Lumina + konversi sprite piksel properti cerita
## 4) Resolusi potret pembicara cutscene di StoryManager
## 5) Tab Cerita terpisah di Jurnal + perbaikan bug DebugMenu (+Gold & Level Up)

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
		print_rich("[color=red]REACTIVITY FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await _test_weather_and_atmosphere_boss_reactivity()
	await _test_temple_crystal_altar_and_aurel_runestone()
	await _test_permanent_mila_grave_and_story_pixel_props()
	await _test_cutscene_portraits_resolution()
	await _test_journal_separate_story_tab_and_debug_menu_fix()

	print_rich("[b]World Reactivity & Presentation Test Summary: %d sections, %d passed, %d failed[/b]" % [_sections, _passed, _failed])
	_finished = true
	quit(0 if (_failed == 0 and _sections == 5) else 1)


func _test_weather_and_atmosphere_boss_reactivity() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var ev: EventsBus = EventsBus.ref
	_assert(gs != null and ev != null, "Autoloads ready for weather/atmosphere test")
	if gs == null or ev == null:
		_sections += 1
		return

	gs.reset()
	gs.is_indoor = false
	gs.is_dark_cave = false
	gs.world_hour = 8.5

	var host: Node = Node.new()
	root.add_child(host)
	var wo: WeatherOverlay = WeatherOverlay.new()
	var ac: AtmosphereController = AtmosphereController.new()
	host.add_child(wo)
	host.add_child(ac)
	await process_frame

	# 1) Rawa Senja sebelum Morgath kalah -> otomatis hujan, atmosfer gelap tanpa sunbeam
	gs.current_map = "res://maps/swamp.tscn"
	wo.auto_weather = true
	ev.map_changed.emit("res://maps/swamp.tscn", &"default")
	_assert(wo.weather_mode == &"rain", "Swamp triggers rain before Morgath defeated")
	var atmo_swamp_dark: Dictionary = ac.call("_compute_target") as Dictionary
	_assert(float(atmo_swamp_dark["vig"]) >= 0.19, "Swamp vignette dark before Morgath defeated (%.2f)" % float(atmo_swamp_dark["vig"]))
	_assert(float(atmo_swamp_dark["beam_a"]) <= 0.01, "Swamp has no sunbeam while raining")

	# Morgath kalah -> hujan langsung reda & atmosfer membaik + sunbeam pagi menembus
	gs.flags["boss_witch"] = true
	ev.enemy_defeated.emit(&"witch", Vector2.ZERO)
	_assert(wo.weather_mode == &"clear", "Defeating Morgath clears swamp rain immediately")
	# Biarkan transisi reda hujan tuntas agar sinar pagi menembus penuh
	for _step: int in 10:
		wo._process(0.5)
	var atmo_swamp_clear: Dictionary = ac.call("_compute_target") as Dictionary
	_assert(float(atmo_swamp_clear["vig"]) < float(atmo_swamp_dark["vig"]), "Swamp vignette lightens after Morgath defeated")
	_assert(float(atmo_swamp_clear["beam_a"]) > 0.05, "Swamp allows morning sunbeams after Morgath defeated")

	# Masuk ulang Rawa Senja setelah Morgath kalah -> tetap cerah
	ev.map_changed.emit("res://maps/swamp.tscn", &"default")
	_assert(wo.weather_mode == &"clear", "Re-entering swamp stays clear once Morgath defeated")

	# 2) Puncak Beku sebelum Kryos tenang -> badai salju penuh, tanpa sunbeam
	gs.current_map = "res://maps/snow.tscn"
	ev.map_changed.emit("res://maps/snow.tscn", &"default")
	_assert(wo.weather_mode == &"snow" and not wo.is_snow_calm(), "Frozen Peak starts with full snowstorm before Kryos calmed")
	var atmo_snow_storm: Dictionary = ac.call("_compute_target") as Dictionary
	_assert(float(atmo_snow_storm["beam_a"]) <= 0.01, "Frozen Peak has no sunbeam during full snowstorm")

	# Kryos tenang -> badai salju melunak & sinar pagi lembut menembus
	gs.flags["boss_kryos"] = true
	ev.enemy_defeated.emit(&"kryos", Vector2.ZERO)
	_assert(wo.weather_mode == &"snow" and wo.is_snow_calm(), "Calming Kryos softens Frozen Peak snowstorm")
	var atmo_snow_calm: Dictionary = ac.call("_compute_target") as Dictionary
	_assert(float(atmo_snow_calm["beam_a"]) > 0.05, "Calmed Frozen Peak receives gentle sunbeams")

	host.queue_free()
	await process_frame
	_sections += 1


func _test_temple_crystal_altar_and_aurel_runestone() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var ev: EventsBus = EventsBus.ref
	gs.reset()

	# 1) Altar Kristal di temple.tscn
	var t_ps: PackedScene = ResourceLoader.load("res://maps/interiors/temple.tscn") as PackedScene
	_assert(t_ps != null, "temple.tscn loads cleanly")
	var temple: Node2D = t_ps.instantiate() as Node2D
	root.add_child(temple)
	await process_frame

	var ys_t: Node = temple.get_node_or_null("YSorted")
	var altar: LuminaCrystalRig = ys_t.get_node_or_null("LuminaCrystalAltar") as LuminaCrystalRig if ys_t != null else null
	_assert(altar != null, "Temple contains LuminaCrystalAltar under YSorted")
	if altar != null:
		_assert(altar.interactive_altar, "LuminaCrystalAltar has interactive_altar enabled")
		_assert(altar.position == Vector2(160.0, 96.0), "LuminaCrystalAltar placed at sanctuary center (160, 96)")
		var priest: Node2D = ys_t.get_node_or_null("PendetaElian") as Node2D
		var chest: Node2D = ys_t.get_node_or_null("TempleChest") as Node2D
		if priest != null:
			_assert(altar.position.distance_to(priest.position) >= 48.0, "Altar clear of PendetaElian")
		if chest != null:
			_assert(altar.position.distance_to(chest.position) >= 48.0, "Altar clear of TempleChest")

		# Sebelum Bab 4 -> tidak resonan
		gs.story_stage = 5
		altar.call("_refresh_resonance")
		_assert(not altar.is_resonant(), "Altar is calm before Chapter 4 (stage < 15)")

		var cap_altar: Array[String] = []
		var cb_alt: Callable = func(d: DialogueData) -> void:
			if d != null:
				cap_altar.append("\n".join(d.line_keys))
		ev.dialogue_requested.connect(cb_alt)

		var ia: Interactable = altar.get_node_or_null("AltarInteractable") as Interactable
		_assert(ia != null, "Altar mounts AltarInteractable")
		var exp_pre: int = gs.exp
		ia.interact(null)
		_assert(bool(gs.flags.get("temple_altar_inspected", false)), "Inspecting altar sets temple_altar_inspected")
		_assert(gs.exp >= exp_pre + 10, "First altar inspection awards +10 EXP")
		_assert(not cap_altar.is_empty() and cap_altar[0].contains("melayang tenang"), "Pre-Ch4 altar dialogue reflects calm crystal")

		# Saat Bab 4 (stage 15+) -> resonan & dialog berubah
		gs.set_story_stage(15)
		await process_frame
		_assert(altar.is_resonant(), "Altar resonates brightly at stage 15+")
		ia.interact(null)
		_assert(cap_altar.size() >= 2 and cap_altar[1].contains("beresonansi"), "Ch4+ altar dialogue reflects glowing resonance")
		ev.dialogue_requested.disconnect(cb_alt)

	temple.queue_free()
	await process_frame

	# 2) Prasasti Akar Purba Reruntuhan Aurel di deepwood.tscn
	var dw_ps: PackedScene = ResourceLoader.load("res://maps/deepwood.tscn") as PackedScene
	_assert(dw_ps != null, "deepwood.tscn loads cleanly")
	var dw: Node2D = dw_ps.instantiate() as Node2D
	WorldSecretsSpawner.attach_to_region(dw, &"deepwood")
	root.add_child(dw)
	await process_frame

	var ys_dw: Node = dw.get_node_or_null("YSorted")
	var aurel_stone: Node2D = ys_dw.get_node_or_null("AncientRunestone_runestone_aurel") as Node2D if ys_dw != null else null
	_assert(aurel_stone != null, "WorldSecretsSpawner attaches Aurel Ruins runestone in deepwood")
	if aurel_stone != null:
		var secret_chest: Node2D = ys_dw.get_node_or_null("DwSecretChest") as Node2D
		if secret_chest != null:
			_assert(aurel_stone.position.distance_to(secret_chest.position) >= 40.0, "Aurel runestone clear of DwSecretChest")
		var rp_a: ReadableProp = aurel_stone.get_node_or_null("ReadableProp") as ReadableProp
		_assert(rp_a != null, "Aurel runestone mounts ReadableProp")
		if rp_a != null:
			rp_a.call("_on_interacted", null)
			_assert(bool(gs.flags.get("runestone_aurel_read", false)), "Reading Aurel runestone sets runestone_aurel_read")
			var disc: Array[Dictionary] = StoryDatabase.unlocked_discovery_lore(gs.flags, gs.player_name)
			var found_aurel: bool = false
			for de: Dictionary in disc:
				if (de["id"] as StringName) == &"disc_aurel_ruins":
					found_aurel = true
			_assert(found_aurel, "Reading Aurel runestone unlocks disc_aurel_ruins discovery lore")
			var q_pr: Dictionary = QuestDatabase.get_quest(&"sq_jejak_prasasti")
			_assert(QuestDatabase.progress_pair(q_pr, gs.quest_snapshot()).x >= 1, "Aurel runestone counts toward sq_jejak_prasasti")

	dw.queue_free()
	await process_frame
	_sections += 1


func _has_non_beacon_polygon(node: Node) -> bool:
	for ch: Node in node.get_children():
		if ch is Polygon2D and String(ch.name) != "Beacon":
			return true
	return false


func _test_permanent_mila_grave_and_story_pixel_props() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sm: StoryManager = StoryManager.new()
	sm.headless_fast_mode = true
	root.add_child(sm)
	await process_frame

	var host: Node2D = Node2D.new()
	root.add_child(host)
	var dummy_player: Node2D = Node2D.new()
	dummy_player.position = Vector2(512.0, 400.0)
	host.add_child(dummy_player)
	SceneService.ref._current_player = dummy_player

	gs.reset()
	gs.player_name = "Arka"

	# 1) Verifikasi seluruh properti cerita memakai Sprite2D bertekstur (0 placeholder Polygon2D)
	sm.call("_spawn_reflection_spring")
	var spring_n: Node = host.get_node_or_null("ReflectionSpring")
	_assert(spring_n != null and spring_n.get_node_or_null("Sprite2D") != null and not _has_non_beacon_polygon(spring_n), "ReflectionSpring uses pixel Sprite2D (no Polygon2D placeholder)")

	gs.flags["ch1a_wood_taken"] = []
	sm.call("_spawn_ch1a_firewood")
	var wood_n: Node = host.get_node_or_null("FirewoodBundle_0")
	_assert(wood_n != null and wood_n.get_node_or_null("Sprite2D") != null and not _has_non_beacon_polygon(wood_n), "FirewoodBundle uses pixel Sprite2D")

	sm.call("_spawn_ch1b_rest_spot")
	var rest_n: Node = host.get_node_or_null("Ch1BRestSpot")
	_assert(rest_n != null and rest_n.get_node_or_null("Sprite2D") != null and not _has_non_beacon_polygon(rest_n), "Ch1BRestSpot uses pixel Sprite2D")

	sm.call("_spawn_ch1c_mila_grave")
	var grave_n: Node = host.get_node_or_null("MilaGraveSpot")
	_assert(grave_n != null and grave_n.get_node_or_null("Sprite2D") != null and grave_n.get_node_or_null("RedRibbon") != null and not _has_non_beacon_polygon(grave_n), "MilaGraveSpot uses pixel tombstone + red ribbon Sprite2D")

	gs.flags["ch1d_tracks_found"] = []
	sm.call("_spawn_ch1d_forest_tracks")
	var trk_n: Node = host.get_node_or_null("SlaverTrackMud")
	_assert(trk_n != null and trk_n.get_node_or_null("Sprite2D") != null and not _has_non_beacon_polygon(trk_n), "SlaverTrackMud uses pixel Sprite2D")

	sm.call("_spawn_ch1d_contract_spot")
	var cnt_n: Node = host.get_node_or_null("SlaverContractSpot")
	_assert(cnt_n != null and cnt_n.get_node_or_null("Sprite2D") != null and not _has_non_beacon_polygon(cnt_n), "SlaverContractSpot uses pixel scroll Sprite2D")

	sm.call("_spawn_ch2_cave_stele")
	var cst_n: Node = host.get_node_or_null("CaveSealStele")
	_assert(cst_n != null and cst_n.get_node_or_null("Sprite2D") != null and not _has_non_beacon_polygon(cst_n), "CaveSealStele uses pixel runestone + crystal Sprite2D")

	sm.call("_spawn_ch3_snow_relief")
	var sst_n: Node = host.get_node_or_null("SnowReliefStele")
	_assert(sst_n != null and sst_n.get_node_or_null("Sprite2D") != null and not _has_non_beacon_polygon(sst_n), "SnowReliefStele uses pixel runestone Sprite2D")

	# 2) Makam Mila Permanen muncul setelah pemakaman & teks renungan berevolusi per bab
	gs.flags["mila_buried"] = true
	gs.story_stage = 9
	sm.call("_spawn_permanent_mila_grave")
	var perm_grave: Interactable = host.get_node_or_null("MilaGravePermanent") as Interactable
	_assert(perm_grave != null and perm_grave.get_node_or_null("Sprite2D") != null and perm_grave.get_node_or_null("RedRibbon") != null, "Permanent Mila grave spawns with tombstone + red ribbon")

	sm.recorded_dialogues.clear()
	await sm.call("_on_permanent_mila_grave_interacted", dummy_player)
	var d_st9: String = "\n".join(sm.recorded_dialogues.back()["lines"] as Array)
	_assert(d_st9.contains("Hutan Lumina"), "Permanent grave stage 9 reflection mentions pursuing slavers to Hutan Lumina")
	_assert(bool(gs.flags.get("mila_grave_visited", false)), "Visiting permanent grave records mila_grave_visited")

	gs.story_stage = 18
	await sm.call("_on_permanent_mila_grave_interacted", dummy_player)
	var d_st18: String = "\n".join(sm.recorded_dialogues.back()["lines"] as Array)
	_assert(d_st18.contains("Arsip Akademi") and d_st18 != d_st9, "Permanent grave stage 18 reflection evolves after Arsip Akademi")

	SceneService.ref._current_player = null
	host.queue_free()
	sm.queue_free()
	await process_frame
	_sections += 1


func _test_cutscene_portraits_resolution() -> void:
	var gs: GameStateStore = GameStateStore.ref
	gs.reset()
	gs.player_name = "Arka"

	var sm: StoryManager = StoryManager.new()
	sm.headless_fast_mode = true
	root.add_child(sm)
	await process_frame

	# Narator kosong -> tanpa potret
	var nar_p: Dictionary = sm.call("_resolve_cutscene_portrait", "") as Dictionary
	_assert(nar_p.get("sheet", null) == null, "Empty narrator speaker has no portrait")

	# Semua pembicara kunci cutscene harus punya lembar potret yang valid untuk DialogueBox
	var speakers: Array[String] = [
		"Arka", "Mila", "Tetua Bram", "Pemburu Raka", "Pertapa Sura",
		"Penjaga Nila", "Pendeta Elian", "Arsiparis Akademi", "Kapten Bratasena", "Sambo",
	]
	for spk: String in speakers:
		var info: Dictionary = sm.call("_resolve_cutscene_portrait", spk) as Dictionary
		var sh: Texture2D = info.get("sheet", null) as Texture2D
		var rc: Rect2 = info.get("rect", Rect2()) as Rect2
		var portrait_tex: Texture2D = DialogueBox.portrait_from_sheet(sh, rc)
		_assert(sh != null and portrait_tex != null, "Cutscene speaker '%s' resolves valid DialogueBox portrait" % spk)

	# Verifikasi play_narration mencatat has_portrait = true
	sm.recorded_dialogues.clear()
	await sm.play_narration(["Uji dialog cutscene berpotret."], "Tetua Bram")
	_assert(not sm.recorded_dialogues.is_empty() and bool(sm.recorded_dialogues.back().get("has_portrait", false)), "play_narration populates portrait metadata for named speakers")

	sm.queue_free()
	await process_frame
	_sections += 1


func _collect_labels(node: Node, out: Array[String]) -> void:
	if node is Label:
		out.append((node as Label).text)
	for ch: Node in node.get_children():
		_collect_labels(ch, out)


func _test_journal_separate_story_tab_and_debug_menu_fix() -> void:
	var gs: GameStateStore = GameStateStore.ref
	gs.reset()
	gs.set_story_stage(15)
	gs.flags["runestone_aurel_read"] = true
	gs.flags["temple_altar_inspected"] = true

	# 1) JournalMenu: tab Cerita terpisah dari tab Misi
	var jrn_ps: PackedScene = ResourceLoader.load("res://ui/journal_menu.tscn") as PackedScene
	var jrn: JournalMenu = jrn_ps.instantiate() as JournalMenu
	root.add_child(jrn)
	await process_frame
	_assert(jrn.tab_story != null, "JournalMenu has dedicated StoryTab button")
	jrn._rebuild()

	var story_texts: Array[String] = []
	_collect_labels(jrn.list_box, story_texts)
	var story_joined: String = "\n".join(story_texts)
	_assert(story_joined.contains("Alur Cerita Utama"), "Story tab displays Alur Cerita Utama")
	_assert(story_joined.contains("Temuan Eksplorasi & Prasasti (2/10)"), "Story tab displays unlocked Discovery Lore section (2/10)")
	_assert(story_joined.contains("Reruntuhan Aurel"), "Story tab renders Aurel Ruins discovery entry")
	_assert(not story_joined.contains("Panen & Sumur Desa"), "Story tab does not clutter with side quests")

	jrn.call("_switch_tab", "quests")
	await process_frame
	var quest_texts: Array[String] = []
	_collect_labels(jrn.list_box, quest_texts)
	var quest_joined: String = "\n".join(quest_texts)
	_assert(quest_joined.contains("Panen & Sumur Desa"), "Quests tab lists quests cleanly")
	_assert(not quest_joined.contains("Alur Cerita Utama"), "Quests tab is cleanly separated from Story tab")

	jrn.queue_free()
	await process_frame

	# 2) DebugMenu: tombol +1000 Gold & Level Up tidak lagi crash (pakai grant_rewards)
	gs.reset()
	var dm: DebugMenu = DebugMenu.new()
	root.add_child(dm)
	await process_frame
	var g0: int = gs.gold
	var lv0: int = gs.level
	dm.call("_on_add_gold")
	_assert(gs.gold == g0 + 1000, "DebugMenu _on_add_gold grants +1000 gold safely")
	dm.call("_on_level_up")
	_assert(gs.level == lv0 + 1, "DebugMenu _on_level_up advances level safely (Lv %d -> %d)" % [lv0, gs.level])

	dm.queue_free()
	await process_frame
	_sections += 1

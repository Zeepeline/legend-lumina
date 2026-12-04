extends SceneTree
## Suite pengujian otomatis headless untuk:
## 1) Sistem pemberian misi NPC, Papan Misi & Warta, modal tawaran misi, & persistensi save/load
## 2) Seluruh 8 jenis interaksi lingkungan (WorldPropInteractable) & integrasi misi sampingan
## 3) Pengikatan otomatis properti lingkungan (WorldEnvBinder) di seluruh pemukiman & audit tabrakan
## 4) Prioritas target interaksi berbasis arah hadap & prompt dinamis Player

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
		print_rich("[color=red]QUEST_ENV FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	_test_quest_database_and_givers()
	await _test_npc_quest_lifecycle_and_modal()
	_test_save_load_quest_and_env_persistence()
	_test_world_prop_interactable_all_8_kinds()
	_test_world_env_binder_across_all_settlements()
	await _test_player_dynamic_prompt_and_facing_priority()

	print_rich("[b]Quest & Env Interaction Test Summary: %d sections, %d passed, %d failed[/b]" % [_sections, _passed, _failed])
	_finished = true
	quit(0 if (_failed == 0 and _sections == 6) else 1)


func _collect_map_npc_keys() -> Dictionary:
	var map_npc_keys: Dictionary = {}
	var map_paths: Array[String] = [
		"res://maps/village.tscn", "res://maps/forest.tscn", "res://maps/deepwood.tscn",
		"res://maps/river.tscn", "res://maps/meadow.tscn", "res://maps/lake.tscn",
		"res://maps/swamp.tscn", "res://maps/snow.tscn", "res://maps/road.tscn",
		"res://maps/kgate.tscn", "res://maps/kpasar.tscn", "res://maps/kpermukiman.tscn",
		"res://maps/kakademi.tscn", "res://maps/kbawah.tscn",
		"res://maps/interiors/temple.tscn", "res://maps/interiors/arsip.tscn",
		"res://maps/interiors/arena.tscn", "res://maps/interiors/inn.tscn",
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
	return map_npc_keys


func _test_quest_database_and_givers() -> void:
	_assert(QuestDatabase.QUESTS.size() == 20, "20 quests defined (got %d)" % QuestDatabase.QUESTS.size())
	var seen_ids: Dictionary = {}
	var map_npc_keys: Dictionary = _collect_map_npc_keys()

	for q: Dictionary in QuestDatabase.QUESTS:
		var qid: StringName = q.get("id", &"") as StringName
		_assert(qid != &"" and not seen_ids.has(qid), "Unique non-empty quest id: %s" % qid)
		seen_ids[qid] = true

		var nkey: String = str(q.get("name_key", ""))
		var dkey: String = str(q.get("desc_key", ""))
		var ntr: String = TranslationServer.translate(nkey)
		var dtr: String = TranslationServer.translate(dkey)
		_assert(ntr != nkey and not ntr.is_empty(), "Quest '%s' name_key localized (%s)" % [qid, ntr])
		_assert(dtr != dkey and not dtr.is_empty(), "Quest '%s' desc_key localized" % qid)

		var giver: String = str(q.get("giver_npc", ""))
		_assert(not giver.is_empty(), "Quest '%s' has giver_npc" % qid)
		var gtr: String = TranslationServer.translate(giver)
		_assert(gtr != giver and not gtr.is_empty(), "Quest '%s' giver '%s' localized (%s)" % [qid, giver, gtr])
		_assert(map_npc_keys.has(giver), "Quest '%s' giver '%s' exists on an actual map" % [qid, giver])

		var offer_lines: Array = q.get("offer_lines", []) as Array
		var turnin_lines: Array = q.get("turnin_lines", []) as Array
		_assert(offer_lines.size() >= 1, "Quest '%s' has offer_lines" % qid)
		_assert(turnin_lines.size() >= 1, "Quest '%s' has turnin_lines" % qid)

		var ritems: Dictionary = q.get("reward_items", {}) as Dictionary
		for item_k: Variant in ritems.keys():
			var iid: StringName = StringName(str(item_k))
			var qty: int = int(ritems[item_k])
			_assert(ItemDatabase.get_item(iid) != null and qty > 0, "Quest '%s' reward item '%s' x%d valid" % [qid, iid, qty])

		var targets: Array[StringName] = QuestDatabase.target_regions_for_quest(qid)
		_assert(not targets.is_empty(), "Quest '%s' has target regions for wayfinder" % qid)

	# 4 Papan Misi wilayah harus memiliki kontrak
	var empty_acc: Array[StringName] = []
	var empty_clm: Array[StringName] = []
	for bid: StringName in [&"board_village", &"board_city", &"board_market", &"board_dewan"]:
		_assert(QuestDatabase.has_board_quests(bid), "Notice board '%s' has quests" % bid)
		var bq: Array[Dictionary] = QuestDatabase.quests_for_board(bid, {"flags": {}}, empty_acc, empty_clm)
		_assert(bq.size() >= 2, "Notice board '%s' has >= 2 quests (got %d)" % [bid, bq.size()])

	# Uji progress_pair & progress_text lintas jenis syarat
	var q_herbal: Dictionary = QuestDatabase.get_quest(&"sq_herbal_klinik")
	_assert(QuestDatabase.progress_pair(q_herbal, {"env_herbs_picked": 2}) == Vector2i(2, 3), "sq_herbal_klinik progress 2/3")
	_assert(QuestDatabase.progress_text(q_herbal, {"env_herbs_picked": 2}) == "2/3", "sq_herbal_klinik progress text '2/3'")

	var q_prasasti: Dictionary = QuestDatabase.get_quest(&"sq_jejak_prasasti")
	_assert(QuestDatabase.progress_pair(q_prasasti, {"flags": {"runestone_lake_read": true}}) == Vector2i(1, 2), "sq_jejak_prasasti flag_count 1/2")
	_assert(QuestDatabase.is_completed(q_prasasti, {"flags": {
		"runestone_lake_read": true, "runestone_meadow_read": true,
	}}), "sq_jejak_prasasti completes at 2 runestones")

	var q_arena: Dictionary = QuestDatabase.get_quest(&"sq_uji_gelanggang")
	_assert(not QuestDatabase.is_completed(q_arena, {"env_training_hits": 2, "visited_maps": []}), "sq_uji_gelanggang needs 3 hits or arena visit")
	_assert(QuestDatabase.is_completed(q_arena, {"env_training_hits": 3, "visited_maps": []}), "sq_uji_gelanggang completes with 3 training hits")
	_assert(QuestDatabase.is_completed(q_arena, {"env_training_hits": 0, "visited_maps": ["res://maps/interiors/arena.tscn"]}), "sq_uji_gelanggang completes on arena visit")

	# Uji prioritas active_quest_for: misi accepted & selesai > misi accepted berjalan > misi belum diambil
	var snap_pri: Dictionary = {"flags": {}, "env_herbs_picked": 1, "env_lanterns_tended": 4}
	var claimed_empty: Array[StringName] = []
	var acc_running: Array[StringName] = [&"sq_herbal_klinik"]
	var chosen_run: Dictionary = QuestDatabase.active_quest_for(snap_pri, claimed_empty, 18, acc_running)
	_assert((chosen_run.get("id", &"") as StringName) == &"sq_herbal_klinik", "active_quest_for prioritizes accepted in-progress quest")

	var acc_ready: Array[StringName] = [&"sq_herbal_klinik", &"sq_patroli_lentera"]
	var chosen_ready: Dictionary = QuestDatabase.active_quest_for(snap_pri, claimed_empty, 18, acc_ready)
	_assert((chosen_ready.get("id", &"") as StringName) == &"sq_patroli_lentera", "active_quest_for prioritizes accepted ready-to-turn-in quest")

	_sections += 1


func _test_npc_quest_lifecycle_and_modal() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var ev: EventsBus = EventsBus.ref
	_assert(gs != null and ev != null, "Autoloads ready for NPC quest lifecycle")
	if gs == null or ev == null:
		_sections += 1
		return

	gs.reset()
	gs.story_stage = StoryDatabase.MAX_STAGE # Pastikan side quest tidak tertimpa stage cerita aktif

	var host: Node2D = Node2D.new()
	root.add_child(host)

	# Pasang QuestOfferModal ke tree sementara
	var modal: QuestOfferModal = QuestOfferModal.new()
	host.add_child(modal)
	await process_frame
	_assert(QuestOfferModal.ref == modal, "QuestOfferModal.ref registered")

	# Instansiasi NPC Guru Lestari (pemberi misi sq_herbal_klinik)
	var npc_ps: PackedScene = ResourceLoader.load("res://systems/npc/npc.tscn") as PackedScene
	_assert(npc_ps != null, "npc.tscn loads cleanly")
	var npc: NpcActor = npc_ps.instantiate() as NpcActor
	npc.name = "GuruLestari"
	npc.npc_name_key = "npc_lestari"
	host.add_child(npc)
	await process_frame

	# 1) Sebelum diambil: badge harus [! Misi] dan prompt mencantumkan Misi
	var b_before: String = str(npc.call("_get_role_badge_text"))
	_assert(b_before == "[! Misi]", "Quest giver badge shows '[! Misi]' initially (got '%s')" % b_before)
	var p_before: String = npc.interactable.get_prompt_text()
	_assert(p_before.contains("Misi"), "Quest giver prompt mentions Misi (got '%s')" % p_before)

	# Pantau sinyal dialogue & quest_offer
	var captured: Dictionary = {"dlg_count": 0, "last_dlg_id": &"", "offer_qid": &"", "toasts": []}
	var cb_dlg: Callable = func(d: DialogueData) -> void:
		captured["dlg_count"] = int(captured["dlg_count"]) + 1
		captured["last_dlg_id"] = d.id if d != null else &""
	var cb_offer: Callable = func(qid: StringName, _gn: String) -> void:
		captured["offer_qid"] = qid
	var cb_toast: Callable = func(msg: String) -> void:
		(captured["toasts"] as Array).append(msg)
	ev.dialogue_requested.connect(cb_dlg)
	ev.quest_offer_requested.connect(cb_offer)
	ev.notification_requested.connect(cb_toast)

	# 2) Interaksi pertama -> dialog tawaran misi, lalu dialogue_finished membuka QuestOfferModal
	npc.call("_on_interacted", null)
	_assert(int(captured["dlg_count"]) == 1, "First interaction emits offer dialogue")
	_assert(String(captured["last_dlg_id"]) == "q_offer_sq_herbal_klinik", "Offer dialogue id matches q_offer_sq_herbal_klinik (got '%s')" % captured["last_dlg_id"])
	ev.dialogue_finished.emit(captured["last_dlg_id"] as StringName)
	await process_frame
	_assert((captured["offer_qid"] as StringName) == &"sq_herbal_klinik", "dialogue_finished triggers quest_offer_requested")
	_assert(modal.is_open(), "QuestOfferModal opened for sq_herbal_klinik")

	# 3) Pemain menekan tombol Terima Misi di modal
	modal.call("_on_accept_offer")
	await process_frame
	_assert(gs.is_quest_accepted(&"sq_herbal_klinik"), "Accepting in modal marks sq_herbal_klinik accepted")
	_assert(not modal.is_open(), "QuestOfferModal closes after accepting")

	# 4) Interaksi saat sedang berjalan (belum selesai) -> pengingat progres, tidak buka modal lagi
	captured["offer_qid"] = &""
	npc.call("_on_interacted", null)
	_assert(int(captured["dlg_count"]) == 2, "In-progress interaction emits progress reminder dialogue")
	ev.dialogue_finished.emit(captured["last_dlg_id"] as StringName)
	await process_frame
	_assert((captured["offer_qid"] as StringName) == &"" and not modal.is_open(), "In-progress dialogue does not reopen offer modal")

	# 5) Selesaikan syarat lingkungan: petik 3 herbal
	(captured["toasts"] as Array).clear()
	gs.record_env_action("env_herbs_picked", 3)
	await process_frame
	var saw_ready_toast: bool = false
	for tm: Variant in captured["toasts"] as Array:
		if str(tm).to_lower().contains("siap diserahkan"):
			saw_ready_toast = true
	_assert(saw_ready_toast, "Completing accepted env quest emits 'siap diserahkan' toast")
	var b_ready: String = str(npc.call("_get_role_badge_text"))
	_assert(b_ready == "[? Selesai]", "Quest giver badge switches to '[? Selesai]' when ready (got '%s')" % b_ready)
	var p_ready: String = npc.interactable.get_prompt_text()
	_assert(p_ready.contains("Serahkan Misi"), "Quest giver prompt switches to 'Serahkan Misi' (got '%s')" % p_ready)

	# 6) Serahkan misi ke Guru Lestari -> dapat emas, EXP, & bonus 2 potion!
	var gold_before: int = gs.gold
	var pot_before: int = InventoryLogic.count_item(gs.inventory, &"potion")
	npc.call("_on_interacted", null)
	await process_frame
	_assert(gs.claimed_quests.has(&"sq_herbal_klinik"), "Turn-in claims sq_herbal_klinik")
	_assert(gs.gold == gold_before + 75, "Turn-in awards 75 gold (got +%d)" % (gs.gold - gold_before))
	_assert(InventoryLogic.count_item(gs.inventory, &"potion") == pot_before + 2, "Turn-in awards +2 bonus potion")
	var b_done: String = str(npc.call("_get_role_badge_text"))
	_assert(b_done == "", "Quest giver badge clears after turn-in (got '%s')" % b_done)

	# 7) Uji Papan Misi (ReadableProp -> notice_board_requested -> QuestOfferModal.open_board)
	var board_sig: Dictionary = {"board_id": &""}
	var cb_board: Callable = func(bid: StringName, _tk: String, _rl: PackedStringArray) -> void:
		board_sig["board_id"] = bid
	ev.notice_board_requested.connect(cb_board)

	var rp: ReadableProp = ReadableProp.new()
	rp.configure(&"board_dewan", "ui_board_dewan", true, PackedStringArray(["board_dewan_1", "board_dewan_2"]))
	host.add_child(rp)
	await process_frame
	_assert(rp.prompt_key == "prompt_read_quest_board", "Quest-enabled notice board uses prompt_read_quest_board")
	rp.call("_on_interacted", null)
	await process_frame
	_assert((board_sig["board_id"] as StringName) == &"board_dewan", "ReadableProp board emits notice_board_requested")
	_assert(modal.is_open(), "Notice board opens QuestOfferModal in board mode")

	# Ambil sq_jejak_prasasti lewat papan misi, selesaikan 2 prasasti, lalu klaim lewat papan misi
	modal.call("_on_board_accept", &"sq_jejak_prasasti")
	_assert(gs.is_quest_accepted(&"sq_jejak_prasasti"), "Board accept button accepts sq_jejak_prasasti")
	gs.flags["runestone_lake_read"] = true
	gs.flags["runestone_meadow_read"] = true
	var gold_pre_board: int = gs.gold
	modal.call("_on_board_claim", &"sq_jejak_prasasti")
	_assert(gs.claimed_quests.has(&"sq_jejak_prasasti"), "Board claim button claims completed quest")
	_assert(gs.gold == gold_pre_board + 120, "Board claim grants 120 gold")
	modal.close_modal()

	# Bersihkan koneksi & node sementara
	ev.dialogue_requested.disconnect(cb_dlg)
	ev.quest_offer_requested.disconnect(cb_offer)
	ev.notification_requested.disconnect(cb_toast)
	ev.notice_board_requested.disconnect(cb_board)
	host.queue_free()
	await process_frame
	_sections += 1


func _test_save_load_quest_and_env_persistence() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	_assert(gs != null and sv != null, "Autoloads ready for save/load quest persistence")
	if gs == null or sv == null:
		_sections += 1
		return

	var test_dir: String = "user://test_quest_env_saves"
	sv.delete_slot(97, test_dir)
	gs.reset()
	gs.accept_quest(&"sq_panen_desa")
	gs.accept_quest(&"sq_patroli_lentera")
	gs.record_env_action("env_wells_used", 1)
	gs.record_env_action("env_herbs_picked", 2)
	gs.record_env_action("env_lanterns_tended", 3)

	_assert(sv.save_slot(97, test_dir), "Save slot 97 succeeds with accepted_quests & env stats")
	gs.reset()
	_assert(gs.accepted_quests.is_empty(), "Reset clears accepted_quests")
	_assert(sv.load_slot(97, test_dir), "Load slot 97 succeeds")
	_assert(gs.is_quest_accepted(&"sq_panen_desa"), "sq_panen_desa persists across save/load")
	_assert(gs.is_quest_accepted(&"sq_patroli_lentera"), "sq_patroli_lentera persists across save/load")
	var snap: Dictionary = gs.quest_snapshot()
	_assert(int(snap.get("env_wells_used", 0)) == 1, "env_wells_used persists across save/load")
	_assert(int(snap.get("env_herbs_picked", 0)) == 2, "env_herbs_picked persists across save/load")
	_assert(int(snap.get("env_lanterns_tended", 0)) == 3, "env_lanterns_tended persists across save/load")
	_assert(bool(gs.flags.get("env_well_used", false)) and bool(gs.flags.get("env_harvest_2", false)), "Derived env flags persist for sq_panen_desa")
	_assert(QuestDatabase.is_completed(QuestDatabase.get_quest(&"sq_panen_desa"), snap), "sq_panen_desa remains completed after reload")

	# Uji migrasi v3 -> v4 menyediakan accepted_quests
	var v3: Dictionary = {"version": 3, "state": {"level": 2, "flags": {}, "claimed_quests": []}}
	var v4: Dictionary = sv.call("_migrate_3_to_4", v3) as Dictionary
	var st_v4: Dictionary = v4.get("state", {}) as Dictionary
	_assert(st_v4.has("accepted_quests"), "Save migration v3->v4 initializes accepted_quests")

	sv.delete_slot(97, test_dir)
	_sections += 1


func _test_world_prop_interactable_all_8_kinds() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var ev: EventsBus = EventsBus.ref
	_assert(gs != null and ev != null, "Autoloads ready for WorldPropInteractable tests")
	if gs == null or ev == null:
		_sections += 1
		return

	gs.reset()
	gs.hp = 40
	gs.mp = 5
	gs.stamina = 10.0
	gs.gold = 20

	var host: Node2D = Node2D.new()
	root.add_child(host)

	# 1) Well
	var w_well: WorldPropInteractable = WorldPropInteractable.new()
	w_well.configure("well", "test_well_1", "Sumur")
	host.add_child(w_well)
	_assert(w_well.trigger_env_action(null) == &"well_refreshed", "Well interaction refreshes player")
	_assert(gs.hp > 40 and gs.mp > 5 and gs.stamina >= gs.max_stamina, "Well restores HP, MP, and full stamina")
	_assert(bool(gs.flags.get("env_well_used", false)), "Well sets env_well_used flag")
	_assert(w_well.trigger_env_action(null) == &"cooldown", "Well respects cooldown immediately after use")

	# 2) Fountain
	var w_fount: WorldPropInteractable = WorldPropInteractable.new()
	w_fount.configure("fountain", "test_fountain_1", "Air Mancur")
	host.add_child(w_fount)
	var g_pre_f: int = gs.gold
	var exp_pre_f: int = gs.exp
	_assert(w_fount.trigger_env_action(null) == &"fountain_wish", "Fountain tosses coin for wish")
	_assert(gs.gold == g_pre_f - 1 and gs.exp >= exp_pre_f + 6, "Fountain spends 1 gold & gives first-wish EXP")
	_assert(w_fount.trigger_env_action(null) == &"cooldown", "Fountain respects cooldown")

	# 3) Herb (2 petikan melengkapi sq_panen_desa bersama well!)
	var w_herb1: WorldPropInteractable = WorldPropInteractable.new()
	w_herb1.configure("herb", "test_herb_1", "Kebun Herbal")
	var w_herb2: WorldPropInteractable = WorldPropInteractable.new()
	w_herb2.configure("herb", "test_herb_2", "Kebun Herbal")
	host.add_child(w_herb1)
	host.add_child(w_herb2)
	_assert(w_herb1.trigger_env_action(null) == &"herb_picked", "Herb 1 picked successfully")
	_assert(w_herb1.get_prompt_text().contains("Tumbuh"), "Herb prompt updates during cooldown")
	_assert(w_herb1.trigger_env_action(null) == &"cooldown", "Herb 1 enters cooldown")
	_assert(w_herb2.trigger_env_action(null) == &"herb_picked", "Herb 2 picked successfully")
	_assert(bool(gs.flags.get("env_harvest_2", false)), "2 herb picks set env_harvest_2")
	_assert(QuestDatabase.is_completed(QuestDatabase.get_quest(&"sq_panen_desa"), gs.quest_snapshot()), "Well + 2 Herbs completes sq_panen_desa")

	# 4) Lantern (4 lentera unik menyelesaikan sq_patroli_lentera; lentera sama tidak double count)
	for li: int in range(4):
		var w_lamp: WorldPropInteractable = WorldPropInteractable.new()
		w_lamp.configure("lantern", "test_lamp_%d" % li, "Lentera Jalan")
		host.add_child(w_lamp)
		_assert(w_lamp.trigger_env_action(null) == &"lantern_tended", "Lantern %d tended first time" % li)
		if li == 0:
			_assert(w_lamp.trigger_env_action(null) == &"lantern_already", "Same lantern does not double-count")
			_assert(w_lamp.get_prompt_text().contains("Menyala"), "Tended lantern updates dynamic prompt")
	_assert(int(gs.quest_snapshot().get("env_lanterns_tended", 0)) == 4, "4 distinct lanterns counted accurately")
	_assert(QuestDatabase.is_completed(QuestDatabase.get_quest(&"sq_patroli_lentera"), gs.quest_snapshot()), "4 tended lanterns complete sq_patroli_lentera")

	# 5) Training dummy (interact + melee Hurtbox!)
	var w_dummy: WorldPropInteractable = WorldPropInteractable.new()
	w_dummy.configure("training_dummy", "test_dummy_1", "Sasaran Latih")
	host.add_child(w_dummy)
	var dummy_hb: Hurtbox = w_dummy.get_node_or_null("TrainingHurtbox") as Hurtbox
	_assert(dummy_hb != null and dummy_hb.collision_layer == 4 and dummy_hb.collision_mask == 16, "Training dummy mounts player-melee Hurtbox (layer 4, mask 16)")
	_assert(w_dummy.trigger_env_action(null) == &"dummy_struck", "Training dummy responds to interact")
	w_dummy._cooldown = 0.0
	dummy_hb.hurt.emit(null) # Simulasi tebasan melee!
	w_dummy._cooldown = 0.0
	dummy_hb.hurt.emit(null)
	_assert(int(gs.quest_snapshot().get("env_training_hits", 0)) == 3, "Training dummy counts both interact and melee strikes (3)")
	_assert(QuestDatabase.is_completed(QuestDatabase.get_quest(&"sq_uji_gelanggang"), gs.quest_snapshot()), "3 training dummy hits complete sq_uji_gelanggang")

	# 6) Forge (emit forge_craft_requested)
	var forge_fired: Dictionary = {"fired": false}
	var cb_forge: Callable = func() -> void:
		forge_fired["fired"] = true
	ev.forge_craft_requested.connect(cb_forge)
	var w_forge: WorldPropInteractable = WorldPropInteractable.new()
	w_forge.configure("forge", "test_forge_1", "Tungku Pandai Besi")
	host.add_child(w_forge)
	_assert(w_forge.trigger_env_action(null) == &"forge_opened", "Forge triggers forge_opened")
	_assert(bool(forge_fired["fired"]), "Forge emits forge_craft_requested signal")
	ev.forge_craft_requested.disconnect(cb_forge)

	# 7) Wood chop
	var w_chop: WorldPropInteractable = WorldPropInteractable.new()
	w_chop.configure("wood_chop", "test_chop_1", "Tunggul Kayu")
	host.add_child(w_chop)
	var g_pre_c: int = gs.gold
	_assert(w_chop.trigger_env_action(null) == &"wood_chopped", "Wood chop succeeds")
	_assert(gs.gold == g_pre_c + 3 and int(gs.quest_snapshot().get("env_wood_chopped", 0)) == 1, "Wood chop gives +3 gold & tracks count")
	_assert(w_chop.trigger_env_action(null) == &"cooldown", "Wood chop respects cooldown")

	# 8) Inspect landmark
	var w_insp: WorldPropInteractable = WorldPropInteractable.new()
	w_insp.configure("inspect", "test_monument_1", "Balai Dewan Lumina", "Balai tempat keputusan kota.")
	host.add_child(w_insp)
	_assert(w_insp.get_prompt_text() == "[E] Amati · Balai Dewan Lumina", "Inspect dynamic prompt shows landmark name")
	_assert(w_insp.trigger_env_action(null) == &"inspected_new", "First landmark inspection returns inspected_new")
	_assert(w_insp.trigger_env_action(null) == &"inspected", "Repeat landmark inspection does not double-count")
	_assert(int(gs.quest_snapshot().get("env_landmarks_inspected", 0)) == 1, "Landmark inspection tracked once")

	host.free()
	_sections += 1


func _collect_solid_rects_in_chunk(ysorted: Node) -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for ch: Node in ysorted.get_children():
		if not (ch is Node2D):
			continue
		if String(ch.name).begins_with("CityDestructible_"):
			continue
		var sb: StaticBody2D = ch as StaticBody2D
		if sb == null:
			sb = ch.get_node_or_null("StaticBody2D") as StaticBody2D
		if sb == null:
			continue
		var base_pos: Vector2 = (ch as Node2D).position + (sb.position if sb != ch else Vector2.ZERO)
		for sub: Node in sb.get_children():
			if not (sub is CollisionShape2D):
				continue
			var cs: CollisionShape2D = sub as CollisionShape2D
			if cs.disabled or cs.shape == null:
				continue
			var cpos: Vector2 = base_pos + cs.position
			if cs.shape is RectangleShape2D:
				var sz: Vector2 = (cs.shape as RectangleShape2D).size
				rects.append(Rect2(cpos - sz * 0.5, sz))
			elif cs.shape is CircleShape2D:
				var r: float = (cs.shape as CircleShape2D).radius
				rects.append(Rect2(cpos - Vector2(r, r), Vector2(r * 2.0, r * 2.0)))
	return rects


func _test_world_env_binder_across_all_settlements() -> void:
	var settlement_ids: Array[StringName] = [&"village", &"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah"]
	var total_kinds: Dictionary = {}
	var dewan_board_bound: bool = false

	for rid: StringName in settlement_ids:
		var reg: Dictionary = WorldLayout.get_region(rid)
		var mpath: String = str(reg.get("path", ""))
		var ps: PackedScene = ResourceLoader.load(mpath) as PackedScene
		_assert(ps != null, "Settlement map loads: %s" % mpath)
		if ps == null:
			continue
		var chunk: Node2D = ps.instantiate() as Node2D
		var count_1: int = WorldEnvBinder.attach_to_region(chunk, rid)
		var count_2: int = WorldEnvBinder.attach_to_region(chunk, rid)
		_assert(count_1 > 0, "WorldEnvBinder binds >= 1 interactive prop in %s (got %d)" % [rid, count_1])
		_assert(count_2 == 0, "WorldEnvBinder is idempotent on second call in %s (got %d)" % [rid, count_2])

		var ysorted: Node = chunk.get_node_or_null("YSorted")
		if ysorted == null:
			ysorted = chunk

		var npcs: Array[Vector2] = []
		var portals: Array[Vector2] = []
		var spawns: Array[Vector2] = []
		var destructibles: Array[Node2D] = []
		for ch: Node in ysorted.get_children():
			if ch is NpcActor:
				npcs.append((ch as Node2D).position)
			elif String(ch.name).begins_with("CityDestructible_"):
				destructibles.append(ch as Node2D)
			var env_node: WorldPropInteractable = ch.get_node_or_null("EnvInteractable") as WorldPropInteractable
			if env_node != null:
				var k: String = env_node.env_kind
				total_kinds[k] = int(total_kinds.get(k, 0)) + 1
			if rid == &"kpermukiman" and String(ch.name) == "DewanNoticeBoard":
				var rp_d: ReadableProp = ch.get_node_or_null("ReadableProp") as ReadableProp
				if rp_d != null and rp_d.board_id == &"board_dewan":
					dewan_board_bound = true
		for ch_top: Node in chunk.get_children():
			if ch_top is Portal:
				portals.append((ch_top as Node2D).position)
			elif ch_top is Marker2D:
				spawns.append((ch_top as Node2D).position)

		# Audit tabrakan CityDestructibles agar tidak menempel ke bangunan/NPC/pintu/spawn
		if not destructibles.is_empty():
			var reg_size: Vector2 = Vector2((reg["rect"] as Rect2i).size)
			var solid_rects: Array[Rect2] = _collect_solid_rects_in_chunk(ysorted)
			for dp: Node2D in destructibles:
				var p: Vector2 = dp.position
				var in_bounds: bool = p.x >= 24.0 and p.y >= 24.0 and p.x <= reg_size.x - 24.0 and p.y <= reg_size.y - 24.0
				_assert(in_bounds, "%s %s within bounds %s" % [rid, dp.name, p])
				var dp_rect: Rect2 = Rect2(p - Vector2(7.0, 7.0), Vector2(14.0, 14.0))
				var hit_solid: bool = false
				for sr: Rect2 in solid_rects:
					if sr.intersects(dp_rect):
						hit_solid = true
						break
				_assert(not hit_solid, "%s %s at %s does not overlap solid building/prop" % [rid, dp.name, p])
				for np: Vector2 in npcs:
					_assert(p.distance_to(np) >= 26.0, "%s %s clear of NPC at %s (d=%.1f)" % [rid, dp.name, np, p.distance_to(np)])
				for pp: Vector2 in portals:
					_assert(p.distance_to(pp) >= 32.0, "%s %s clear of Portal at %s (d=%.1f)" % [rid, dp.name, pp, p.distance_to(pp)])
				for sp: Vector2 in spawns:
					_assert(p.distance_to(sp) >= 32.0, "%s %s clear of Spawn at %s (d=%.1f)" % [rid, dp.name, sp, p.distance_to(sp)])

		chunk.free()

	print_rich("[color=cyan]EnvBinder totals across 6 settlements: %s[/color]" % str(total_kinds))
	_assert(dewan_board_bound, "DewanNoticeBoard in kpermukiman bound as board_dewan ReadableProp")
	_assert(int(total_kinds.get("well", 0)) >= 2, "At least 2 interactive wells across settlements (got %d)" % int(total_kinds.get("well", 0)))
	_assert(int(total_kinds.get("fountain", 0)) >= 1, "At least 1 interactive fountain across settlements (got %d)" % int(total_kinds.get("fountain", 0)))
	_assert(int(total_kinds.get("herb", 0)) >= 4, "At least 4 interactive herb spots for sq_herbal_klinik (got %d)" % int(total_kinds.get("herb", 0)))
	_assert(int(total_kinds.get("lantern", 0)) >= 6, "At least 6 interactive lanterns for sq_patroli_lentera (got %d)" % int(total_kinds.get("lantern", 0)))
	_assert(int(total_kinds.get("training_dummy", 0)) >= 2, "At least 2 interactive training dummies (got %d)" % int(total_kinds.get("training_dummy", 0)))
	_assert(int(total_kinds.get("forge", 0)) >= 2, "At least 2 interactive blacksmith forges (got %d)" % int(total_kinds.get("forge", 0)))
	_assert(int(total_kinds.get("wood_chop", 0)) >= 2, "At least 2 interactive wood chop stumps (got %d)" % int(total_kinds.get("wood_chop", 0)))
	_assert(int(total_kinds.get("inspect", 0)) >= 5, "At least 5 inspectable city landmarks (got %d)" % int(total_kinds.get("inspect", 0)))

	_sections += 1


func _test_player_dynamic_prompt_and_facing_priority() -> void:
	var ev: EventsBus = EventsBus.ref
	var ps_player: PackedScene = ResourceLoader.load("res://systems/player/player.tscn") as PackedScene
	_assert(ps_player != null and ev != null, "player.tscn loads for dynamic prompt test")
	if ps_player == null or ev == null:
		_sections += 1
		return

	var prompt_log: Array[Dictionary] = []
	var cb_p: Callable = func(txt: String, vis: bool) -> void:
		prompt_log.append({"txt": txt, "vis": vis})
	ev.interact_prompt_changed.connect(cb_p)

	var host: Node2D = Node2D.new()
	root.add_child(host)

	var player: Player = ps_player.instantiate() as Player
	player.position = Vector2(200.0, 200.0)
	host.add_child(player)

	var left_prop: WorldPropInteractable = WorldPropInteractable.new()
	left_prop.configure("well", "p_left", "Sumur")
	left_prop.position = Vector2(182.0, 200.0)
	host.add_child(left_prop)

	var right_prop: WorldPropInteractable = WorldPropInteractable.new()
	right_prop.configure("herb", "p_right", "Kebun Herbal")
	right_prop.position = Vector2(218.0, 200.0)
	host.add_child(right_prop)

	await process_frame

	# Masukkan keduanya ke jangkauan interaksi (idempoten bila physics sudah mendeteksi)
	player.call("_on_interact_area_entered", left_prop)
	player.call("_on_interact_area_entered", right_prop)

	# Hadap kanan -> harus memilih right_prop (herb)
	player.facing = Vector2.RIGHT
	player.call("_refresh_interact_prompt")
	_assert(player.get_focused_interactable() == right_prop, "Facing RIGHT focuses equidistant right interactable")
	_assert(not prompt_log.is_empty() and str(prompt_log.back()["txt"]) == right_prop.get_prompt_text(), "Prompt emits right_prop dynamic text (got '%s' vs '%s')" % [str(prompt_log.back()["txt"]) if not prompt_log.is_empty() else "", right_prop.get_prompt_text()])

	# Panggil ulang tanpa perubahan -> tidak spam sinyal
	var cnt_before: int = prompt_log.size()
	player.call("_refresh_interact_prompt")
	_assert(prompt_log.size() == cnt_before, "Identical prompt does not spam interact_prompt_changed")

	# Petik herbal kanan -> dynamic_prompt berubah -> refresh memancarkan teks baru!
	right_prop.trigger_env_action(player)
	player.call("_refresh_interact_prompt")
	_assert(prompt_log.size() == cnt_before + 1 and str(prompt_log.back()["txt"]).contains("Tumbuh"), "Changed dynamic_prompt emits updated prompt immediately")

	# Hadap kiri -> harus beralih fokus ke left_prop (well)
	player.facing = Vector2.LEFT
	player.call("_refresh_interact_prompt")
	_assert(player.get_focused_interactable() == left_prop, "Facing LEFT switches focus to equidistant left interactable")
	_assert(str(prompt_log.back()["txt"]) == left_prop.get_prompt_text(), "Prompt switches to left_prop well text")

	# Uji device_prompt untuk prompt dinamis baru
	_assert(HudOverlay.device_prompt("[E] Timba Air Sumur", "pad") == "[A] Timba Air Sumur", "device_prompt maps [E]->[A] on gamepad")
	_assert(HudOverlay.device_prompt("[E] Timba Air Sumur", "touch") == "Timba Air Sumur", "device_prompt strips [E] on touch")

	ev.interact_prompt_changed.disconnect(cb_p)
	host.queue_free()
	await process_frame
	_sections += 1

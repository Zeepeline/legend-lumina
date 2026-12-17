extends SceneTree
## Suite tes regresi QA Wave 2:
## Memverifikasi seluruh 19 bug fungsional/UI/data + 3 peningkatan UX (#2, #3, #4).

const INV_SCENE: PackedScene = preload("res://ui/inventory_menu.tscn")
const JRN_SCENE: PackedScene = preload("res://ui/journal_menu.tscn")
const SHOP_SCENE: PackedScene = preload("res://ui/shop_menu.tscn")
const WMAP_SCENE: PackedScene = preload("res://ui/world_map.tscn")
const DLG_SCENE: PackedScene = preload("res://systems/dialogue/dialogue_box.tscn")
const TOUCH_SCENE: PackedScene = preload("res://ui/touch_controls.tscn")
const HUD_SCENE: PackedScene = preload("res://ui/hud.tscn")

var _passed: int = 0
var _failed: int = 0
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
		print_rich("[color=red]QA_W2 FAIL: %s[/color]" % msg)


func _make_action_event(action_name: StringName) -> InputEventAction:
	var ev: InputEventAction = InputEventAction.new()
	ev.action = action_name
	ev.pressed = true
	return ev


func _make_key_event(kc: Key) -> InputEventKey:
	var ev: InputEventKey = InputEventKey.new()
	ev.keycode = kc
	ev.pressed = true
	return ev


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await process_frame

	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "Autoload GameStateStore & EventsBus tersedia")
	if gs != null and EventsBus.ref != null:
		_test_tres_vs_csv_descriptions()
		_test_csv_duplicates_and_ember_prompts()
		await _test_economy_shop_and_equipped_vs_owned(gs)
		await _test_modal_input_guards(gs)
		await _test_world_map_teleport_blocks_and_identity(gs)
		await _test_bab1b_village_guard_and_stat_mp_clamp(gs)
		await _test_arena_unification_and_no_ambush(gs)
		await _test_dialogue_dm_plate_and_ws_choices()
		await _test_touch_cutscene_anti_flash(gs)
		await _test_spellbar_minimap_civic_wardrobe_and_ux(gs)

	paused = false
	print_rich("[color=cyan]TEST_QA_WAVE2_FIXES: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_tres_vs_csv_descriptions() -> void:
	# 1. Validasi seluruh senjata .tres terhadap lumina.csv
	var w_dir: DirAccess = DirAccess.open("res://data/weapons")
	_assert(w_dir != null, "Folder data/weapons tersedia")
	if w_dir != null:
		for fname: String in w_dir.get_files():
			var clean: String = fname.trim_suffix(".remap")
			if not clean.ends_with(".tres"):
				continue
			var w: WeaponData = ResourceLoader.load("res://data/weapons/%s" % clean) as WeaponData
			if w == null:
				continue
			var desc: String = TranslationServer.translate(w.description_key)
			if w.id != &"starter_sword":
				_assert(desc.contains("ATK +%d" % w.damage_bonus), "Senjata %s deskripsi cocok ATK +%d (%s)" % [String(w.id), w.damage_bonus, desc])
			if w.magic_bonus > 0:
				_assert(desc.contains("MAG +%d" % w.magic_bonus), "Senjata %s deskripsi cocok MAG +%d (%s)" % [String(w.id), w.magic_bonus, desc])

	# 2. Validasi seluruh zirah .tres terhadap lumina.csv
	var a_dir: DirAccess = DirAccess.open("res://data/armors")
	_assert(a_dir != null, "Folder data/armors tersedia")
	if a_dir != null:
		for fname: String in a_dir.get_files():
			var clean: String = fname.trim_suffix(".remap")
			if not clean.ends_with(".tres"):
				continue
			var a: ArmorData = ResourceLoader.load("res://data/armors/%s" % clean) as ArmorData
			if a == null:
				continue
			var desc: String = TranslationServer.translate(a.description_key)
			if a.defense_bonus > 0:
				_assert(desc.contains("DEF +%d" % a.defense_bonus), "Zirah %s deskripsi cocok DEF +%d (%s)" % [String(a.id), a.defense_bonus, desc])
			if a.max_hp_bonus > 0:
				_assert(desc.contains("HP +%d" % a.max_hp_bonus), "Zirah %s deskripsi cocok HP +%d (%s)" % [String(a.id), a.max_hp_bonus, desc])

	# 3. Validasi seluruh konsumsi .tres terhadap lumina.csv
	var i_dir: DirAccess = DirAccess.open("res://data/items")
	_assert(i_dir != null, "Folder data/items tersedia")
	if i_dir != null:
		for fname: String in i_dir.get_files():
			var clean: String = fname.trim_suffix(".remap")
			if not clean.ends_with(".tres"):
				continue
			var it: ItemData = ResourceLoader.load("res://data/items/%s" % clean) as ItemData
			if it == null or it.category != "consumable":
				continue
			var desc: String = TranslationServer.translate(it.description_key)
			if it.heal_amount > 0:
				_assert(desc.contains("%d HP" % it.heal_amount), "Item %s deskripsi cocok %d HP (%s)" % [String(it.id), it.heal_amount, desc])
			if it.mp_amount > 0:
				_assert(desc.contains("%d MP" % it.mp_amount), "Item %s deskripsi cocok %d MP (%s)" % [String(it.id), it.mp_amount, desc])


func _test_csv_duplicates_and_ember_prompts() -> void:
	var p1: String = TranslationServer.translate("prompt_home_ember_lamp")
	var p2: String = TranslationServer.translate("prompt_home_ember_lamp_lit")
	_assert(p1.begins_with("[E] "), "prompt_home_ember_lamp berawalan '[E] ' (%s)" % p1)
	_assert(p2.begins_with("[E] "), "prompt_home_ember_lamp_lit berawalan '[E] ' (%s)" % p2)
	_assert(TranslationServer.translate("ui_owned") == "Dimiliki", "Kunci ui_owned = 'Dimiliki'")
	_assert(TranslationServer.translate("ui_shop_city") == "Toko Kota Lumina", "Kunci ui_shop_city terlokalisasi")
	_assert(not TranslationServer.translate("map_home").contains("Arka"), "map_home bebas hardcode 'Arka'")
	_assert(not TranslationServer.translate("msg_defeated_trace").contains("Arka"), "msg_defeated_trace bebas hardcode 'Arka'")

	var f: FileAccess = FileAccess.open("res://localization/lumina.csv", FileAccess.READ)
	_assert(f != null, "lumina.csv dapat dibaca")
	if f != null:
		var seen: Dictionary = {}
		var dup_cnt: int = 0
		while not f.eof_reached():
			var line: String = f.get_line()
			if line.is_empty():
				continue
			var k: String = line.split(",", true, 1)[0]
			if seen.has(k):
				dup_cnt += 1
			seen[k] = true
		f.close()
		_assert(dup_cnt == 0, "lumina.csv memiliki 0 kunci duplikat (%d)" % dup_cnt)


func _test_economy_shop_and_equipped_vs_owned(gs: GameStateStore) -> void:
	gs.reset()
	gs.gold = 400
	gs.world_day = 7  # Hari Pasar
	gs.owned_weapons = [&"iron_sword", &"steel_sword"]
	gs.equipped_weapon_id = &"iron_sword"

	var sm: ShopMenu = SHOP_SCENE.instantiate() as ShopMenu
	root.add_child(sm)
	await process_frame

	# Harga efektif ore/shard pada Hari Pasar selalu > sell_price
	sm._shop_id = &"city_market"
	var ore_mkt: int = sm.effective_buy_price(gs, &"ore")
	var shard_mkt: int = sm.effective_buy_price(gs, &"shard")
	_assert(ore_mkt > ItemDatabase.sell_price(&"ore"), "Harga ore Hari Pasar (%d) > jual (%d)" % [ore_mkt, ItemDatabase.sell_price(&"ore")])
	_assert(shard_mkt > ItemDatabase.sell_price(&"shard"), "Harga shard Hari Pasar (%d) > jual (%d)" % [shard_mkt, ItemDatabase.sell_price(&"shard")])
	_assert(sm.effective_buy_price(gs, &"jelly") == 0, "effective_buy_price item price=0 tetap 0")
	_assert(ShopMenu.format_price_summary("buy", 0, 0, false, false) == "Tidak Dijual", "Item 0 G di mode buy tampil 'Tidak Dijual'")
	_assert(not gs.buy_entry_discounted(&"jelly", 1, 1), "buy_entry_discounted menolak jelly (price=0)")

	# Terpasang vs Dimiliki di ShopMenu
	sm._on_shop_requested(&"city_smith", "ui_shop_city_smith", [&"iron_sword", &"steel_sword", &"iron_spear"])
	await process_frame
	_assert(sm._row_entries.size() >= 3, "ShopMenu memuat baris senjata")
	_assert(str(sm._row_entries[0]["btn_text"]) == "Terpasang", "iron_sword yang dipakai bertombol 'Terpasang'")
	_assert(str(sm._row_entries[1]["btn_text"]) == "Dimiliki", "steel_sword di tas tidak dipakai bertombol 'Dimiliki'")

	# Balai Lelang: % kartu == % inspektor dan harga lelang > nilai jual total
	sm._on_shop_requested(&"city_auction", "ui_shop_auction", [])
	await process_frame
	for rec: Dictionary in sm._row_entries:
		var title_s: String = str(rec["title"])
		var eff_p: int = int(rec["eff_price"])
		var base_p: int = int(rec["base_price"])
		var sum_s: String = ShopMenu.format_price_summary("buy", eff_p, base_p, true, true)
		var pct: int = clampi(roundi((1.0 - float(eff_p) / float(base_p)) * 100.0), 1, 99)
		_assert(title_s.contains("-%d%%" % pct) and sum_s.contains("-%d%%" % pct),
			"Diskon Lelang konsisten kartu (%s) vs inspektor (%s)" % [title_s, sum_s])
	sm._close()

	# Terpasang vs Dimiliki di JournalMenu tab Kerajinan
	var jm: JournalMenu = JRN_SCENE.instantiate() as JournalMenu
	root.add_child(jm)
	await process_frame
	jm._tab = "craft"
	jm._rebuild()
	var found_owned_btn: bool = false
	var found_eq_btn: bool = false
	var stack: Array[Node] = [jm.list_box]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is Button:
			var bt: String = (cur as Button).text
			if bt == "Dimiliki":
				found_owned_btn = true
			elif bt == "Terpasang":
				found_eq_btn = true
		for ch: Node in cur.get_children():
			stack.append(ch)
	_assert(found_eq_btn and found_owned_btn, "JournalMenu tab Kerajinan membedakan 'Terpasang' vs 'Dimiliki'")
	jm.queue_free()
	sm.queue_free()
	await process_frame


func _test_modal_input_guards(gs: GameStateStore) -> void:
	gs.reset()
	paused = false
	var layer: CanvasLayer = CanvasLayer.new()
	root.add_child(layer)

	var fake_ts: Control = Control.new()
	fake_ts.name = "TitleScreen"
	fake_ts.visible = true
	layer.add_child(fake_ts)

	var im: InventoryMenu = INV_SCENE.instantiate() as InventoryMenu
	var jm: JournalMenu = JRN_SCENE.instantiate() as JournalMenu
	var sm: ShopMenu = SHOP_SCENE.instantiate() as ShopMenu
	var dlg: DialogueBox = DLG_SCENE.instantiate() as DialogueBox
	layer.add_child(im)
	layer.add_child(jm)
	layer.add_child(sm)
	layer.add_child(dlg)
	await process_frame

	# Saat TitleScreen visible: [I], [L], dan shop_requested WAJIB ditolak
	im._unhandled_input(_make_action_event(&"inventory"))
	jm._unhandled_input(_make_action_event(&"journal"))
	sm._on_shop_requested(&"village_shop", "ui_shop_village", [&"potion"])
	_assert(not im.visible, "InventoryMenu [I] ditolak saat TitleScreen terbuka")
	_assert(not jm.visible, "JournalMenu [L] ditolak saat TitleScreen terbuka")
	_assert(not sm.visible, "ShopMenu ditolak saat TitleScreen terbuka")

	# Tutup TitleScreen, buka DialogueBox -> [I], [L], & ShopMenu WAJIB ditolak
	fake_ts.visible = false
	var dd: DialogueData = DialogueData.new()
	dd.id = &"test_guard"
	dd.speaker_key = "Lina"
	dd.line_keys = PackedStringArray(["Halo!"])
	EventsBus.ref.dialogue_requested.emit(dd)
	await process_frame
	_assert(dlg.is_open(), "DialogueBox terbuka")
	im._unhandled_input(_make_action_event(&"inventory"))
	jm._unhandled_input(_make_action_event(&"journal"))
	sm._on_shop_requested(&"village_shop", "ui_shop_village", [&"potion"])
	_assert(not im.visible, "InventoryMenu [I] ditolak saat DialogueBox terbuka")
	_assert(not jm.visible, "JournalMenu [L] ditolak saat DialogueBox terbuka")
	_assert(not sm.visible, "ShopMenu ditolak saat DialogueBox terbuka")

	dlg._close()
	await process_frame
	layer.queue_free()
	await process_frame


func _test_world_map_teleport_blocks_and_identity(gs: GameStateStore) -> void:
	gs.reset()
	gs.set_hero_preset(&"ksatria_perak")
	gs.player_name = "Nara"
	gs.visited_maps = ["res://maps/river.tscn", "res://maps/village.tscn"]
	gs.current_map = "res://maps/river.tscn"

	var wm: WorldMapMenu = WMAP_SCENE.instantiate() as WorldMapMenu
	root.add_child(wm)
	await process_frame

	# 1. Identitas hero dinamis (Nara, bukan Arka)
	wm._open()
	_assert(wm.focus_btn.text == "• Nara", "WorldMap FocusBtn menampilkan '• Nara' (%s)" % wm.focus_btn.text)
	_assert(wm._legend_player_lbl.text == "Nara", "WorldMap legenda menampilkan 'Nara' (%s)" % wm._legend_player_lbl.text)

	# 2. Blokir Teleport saat Prolog (story_stage = 1)
	gs.story_stage = 1
	wm._on_region_selected(&"village")
	_assert(wm.teleport_btn.disabled and wm.info_label.text.contains("Prolog"), "Teleport diblokir saat Prolog (%s)" % wm.info_label.text)

	# 3. Blokir Teleport saat Serbuan Bab 1B (story_stage = 7)
	gs.story_stage = 7
	wm._on_region_selected(&"village")
	_assert(wm.teleport_btn.disabled and wm.info_label.text.contains("serbuan"), "Teleport diblokir saat Bab 1B (%s)" % wm.info_label.text)

	# 4. Blokir Teleport saat ArenaTrialController aktif
	gs.story_stage = 12
	var atc: ArenaTrialController = ArenaTrialController.new()
	root.add_child(atc)
	atc._trial_active = true
	wm._on_region_selected(&"village")
	_assert(wm.teleport_btn.disabled and wm.info_label.text.contains("Gelanggang"), "Teleport diblokir saat Gelanggang aktif (%s)" % wm.info_label.text)
	atc._trial_active = false
	wm._on_region_selected(&"village")
	_assert(not wm.teleport_btn.disabled, "Teleport kembali aktif di luar Prolog/Bab 1B/Gelanggang")

	wm._close()
	atc.queue_free()
	wm.queue_free()
	await process_frame


func _test_bab1b_village_guard_and_stat_mp_clamp(gs: GameStateStore) -> void:
	# 1. spend_stat_point(&"mp") menjaga total_max_mp() (bukan clamp ke max_mp mentah)
	gs.reset()
	gs.homestead_upgrades.append(&"arcane_study")  # +6 Max MP
	gs.stat_points = 2
	gs.mp = gs.total_max_mp()  # 36
	var ok_mp: bool = gs.spend_stat_point(&"mp")
	_assert(ok_mp and gs.mp == gs.total_max_mp() and gs.mp == 44,
		"spend_stat_point(&'mp') clamp ke total_max_mp()=44 bukan max_mp=38 (actual=%d)" % gs.mp)

	# 2. Bab 1B (stage 7) tidak selesai jika slaver mati di luar village (mis. forest)
	gs.reset()
	gs.story_stage = 7
	gs.flags["ch1b_slavers_left"] = 1
	gs.current_map = "res://maps/forest.tscn"
	var sm: StoryManager = StoryManager.ref
	if sm != null:
		sm.headless_fast_mode = true
		sm._on_enemy_defeated(&"slaver", 20, 10)
		await process_frame
		_assert(int(gs.flags.get("ch1b_slavers_left", -1)) == 1 and gs.story_stage == 7,
			"Kill slaver di forest TIDAK memicu selesai Bab 1B (left=%d, stage=%d)" % [int(gs.flags.get("ch1b_slavers_left", -1)), gs.story_stage])

		# 3. NameModal default preset mengikuti hero_preset_id
		gs.set_hero_preset(&"ksatria_perak")
		gs.player_name = "Arka"
		sm.prepare_name_modal("")
		_assert(sm._name_default_btn.text == "Bawaan (Ksatria)", "NameModal tombol default mengikuti preset (%s)" % sm._name_default_btn.text)
		sm._name_input.text = "Budi"
		sm._on_name_default_pressed()
		_assert(sm._name_input.text == "Ksatria", "Klik Bawaan (Ksatria) mengisi 'Ksatria' bukan 'Arka' (%s)" % sm._name_input.text)
		sm._set_name_modal_open(false)


func _test_arena_unification_and_no_ambush(gs: GameStateStore) -> void:
	gs.reset()
	gs.set_flag(&"boss_slaver_captain", true)
	gs.set_flag(&"arena_trial_pending", 0)

	# Masuk arena.tscn tanpa memilih tingkat -> tidak langsung auto-ambush Kelas Perunggu
	var arena_ps: PackedScene = ResourceLoader.load("res://maps/interiors/arena.tscn") as PackedScene
	_assert(arena_ps != null, "arena.tscn termuat")
	if arena_ps != null:
		var ar: Node2D = arena_ps.instantiate() as Node2D
		root.add_child(ar)
		await process_frame
		await process_frame
		var atc: ArenaTrialController = ar.get_node_or_null(^"ArenaTrialController") as ArenaTrialController
		_assert(atc != null and not atc.is_trial_active(), "Masuk arena.tscn langsung tidak auto-ambush Kelas Perunggu")
		var ys: Node = ar.get_node_or_null(^"YSorted")
		var static_enemy_alive: int = 0
		if ys != null:
			for ch: Node in ys.get_children():
				if ch is EnemyBase and not ch.is_queued_for_deletion():
					static_enemy_alive += 1
		_assert(static_enemy_alive == 0, "Musuh statis arena dibersihkan saat masuk tanpa pending trial (%d)" % static_enemy_alive)
		ar.queue_free()
		await process_frame

	# Typo Pecahan Kristal di QuestOfferModal mode arena + 4 tingkat gratis di ShopMenu arena_master
	var qm: QuestOfferModal = QuestOfferModal.new()
	root.add_child(qm)
	await process_frame
	EventsBus.ref.arena_board_requested.emit()
	await process_frame
	var found_pecahan: bool = false
	var found_typo: bool = false
	var q_stack: Array[Node] = [qm._list_box]
	while not q_stack.is_empty():
		var cur: Node = q_stack.pop_back() as Node
		if cur is Label:
			var t: String = (cur as Label).text
			if t.contains("Pecahan Kristal"):
				found_pecahan = true
			if t.contains("Serpihan Kristal"):
				found_typo = true
		for ch: Node in cur.get_children():
			q_stack.append(ch)
	_assert(found_pecahan and not found_typo, "QuestOfferModal arena memakai 'Pecahan Kristal' tanpa typo 'Serpihan Kristal'")
	qm.close_modal()
	qm.queue_free()

	var sm: ShopMenu = SHOP_SCENE.instantiate() as ShopMenu
	root.add_child(sm)
	await process_frame
	sm._on_shop_requested(&"arena_master", "ui_shop_arena", [])
	await process_frame
	_assert(sm._row_entries.size() == 4, "ShopMenu arena_master kini seragam 4 tingkat (%d)" % sm._row_entries.size())
	var all_free: bool = true
	for r: Dictionary in sm._row_entries:
		if int(r.get("eff_price", -1)) != 0:
			all_free = false
	_assert(all_free, "Seluruh 4 tingkat arena_master gratis (0 G) seragam dengan Papan Gelanggang")
	sm._close()
	sm.queue_free()
	await process_frame


func _test_dialogue_dm_plate_and_ws_choices() -> void:
	var dlg: DialogueBox = DLG_SCENE.instantiate() as DialogueBox
	root.add_child(dlg)
	await process_frame
	var dd: DialogueData = DialogueData.new()
	dd.id = &"test_dm_plate"
	dd.speaker_key = "Lina"
	dd.line_keys = PackedStringArray(["Halo!"])
	EventsBus.ref.dialogue_requested.emit(dd)
	await process_frame
	var w_short: float = dlg.name_plate.size.x
	var v_short: StringName = dlg.get_active_voice_profile()
	dlg._apply_speaker_plate("Penjaga Gerbang Lumina", "", &"test_dm_plate")
	_assert(dlg.name_plate.size.x > w_short, "NamePlate melebar saat pembicara berganti ke nama lebih panjang (%.1f -> %.1f)" % [w_short, dlg.name_plate.size.x])
	_assert(dlg.get_active_voice_profile() == &"talk_guard" and dlg.get_active_voice_profile() != v_short,
		"Voice profile diperbarui saat pembicara berganti (%s -> %s)" % [String(v_short), String(dlg.get_active_voice_profile())])

	# ChoicePanel navigasi W/S
	var b1: Button = Button.new()
	b1.text = "Pilihan 1"
	b1.focus_mode = Control.FOCUS_ALL
	var b2: Button = Button.new()
	b2.text = "Pilihan 2"
	b2.focus_mode = Control.FOCUS_ALL
	dlg._choice_box.add_child(b1)
	dlg._choice_box.add_child(b2)
	dlg._awaiting_choice = true
	dlg._choice_panel.visible = true
	b1.grab_focus()
	await process_frame
	dlg._unhandled_input(_make_key_event(KEY_S))
	_assert(b2.has_focus(), "ChoicePanel mendukung KEY_S untuk pindah pilihan ke bawah")
	dlg._unhandled_input(_make_key_event(KEY_W))
	_assert(b1.has_focus(), "ChoicePanel mendukung KEY_W untuk pindah pilihan ke atas")
	dlg._close()
	dlg.queue_free()
	await process_frame


func _test_touch_cutscene_anti_flash(gs: GameStateStore) -> void:
	gs.reset()
	gs.touch_controls_override = 1
	var tc: TouchControls = TOUCH_SCENE.instantiate() as TouchControls
	root.add_child(tc)
	await process_frame
	var sm: StoryManager = StoryManager.ref
	if sm != null:
		sm._in_cutscene = true
		tc.visible = false
		EventsBus.ref.dialogue_finished.emit(&"cutscene_line")
		_assert(not tc.visible, "TouchControls tetap tersembunyi saat dialogue_finished di tengah cutscene")
		sm.headless_fast_mode = true
		await sm.end_cutscene()
		_assert(tc.visible, "TouchControls pulih otomatis begitu end_cutscene() selesai")
	gs.touch_controls_override = -1
	tc.queue_free()
	await process_frame


func _test_spellbar_minimap_civic_wardrobe_and_ux(gs: GameStateStore) -> void:
	# 1. SpellBar MP diskon (lumina_talisman -1 MP & mist_stalker -1 MP venom/nova)
	gs.reset()
	gs.owned_charms.append(&"lumina_talisman")
	gs.equip_charm(&"lumina_talisman")
	var sk_fire: Dictionary = SkillDatabase.get_skill(&"fire")
	var sk_venom: Dictionary = SkillDatabase.get_skill(&"venom")
	_assert(SpellBar.effective_mp_cost(gs, sk_fire) == 2, "SpellBar fire dengan lumina_talisman = 2 MP (3-1)")
	_assert(SpellBar.effective_mp_cost(gs, sk_venom) == 5, "SpellBar venom dengan lumina_talisman = 5 MP (6-1)")
	gs.active_archetype_id = &"mist_stalker"
	gs.learned_skills.append(&"venom")
	gs.active_skill_id = &"venom"
	_assert(SpellBar.effective_mp_cost(gs, sk_venom) == 4, "SpellBar venom + mist_stalker + lumina_talisman = 4 MP")
	_assert(SpellBar.effective_mp_cost(gs, sk_venom) == TouchControls.effective_skill_mp_cost(gs), "SpellBar & TouchControls sepakat 100% pada biaya MP diskon")

	# 2. MinimapHud singkatan judul rapi
	_assert(MinimapHud.short_title_for(&"kpasar", "Distrik Pasar Kota") == "Pasar Kota", "MinimapHud kpasar -> 'Pasar Kota'")
	_assert(MinimapHud.short_title_for(&"kakademi", "Akademi Sihir Lumina") == "Akademi Sihir", "MinimapHud kakademi -> 'Akademi Sihir'")

	# 3. DayNightController 4 interior civic + HUD subjudul
	gs.reset()
	gs.is_indoor = true
	gs.visual_quality_high = true
	var dn: DayNightController = DayNightController.new()
	root.add_child(dn)
	for civic_id: String in ["cathedral_hall", "balai_dewan", "clinic_kitchen", "garnisun_hall"]:
		gs.current_map = "res://maps/interiors/%s.tscn" % civic_id
		var c: Color = dn._compute_target_color(12.0)
		_assert(is_equal_approx(c.r, 0.78) and is_equal_approx(c.g, 0.74), "DayNight tint hangat aktif di %s" % civic_id)
	dn.queue_free()

	var hud: HudOverlay = HUD_SCENE.instantiate() as HudOverlay
	root.add_child(hud)
	await process_frame
	hud._on_map_changed("res://maps/interiors/cathedral_hall.tscn", &"default")
	_assert(hud.region_subtitle_label.text == "Balai & Bangunan Kota", "HUD subjudul cathedral_hall = 'Balai & Bangunan Kota' (%s)" % hud.region_subtitle_label.text)
	hud._on_map_changed("res://maps/interiors/kinn.tscn", &"default")
	_assert(hud.region_subtitle_label.text == "Distrik Pasar Kota", "HUD subjudul kinn = 'Distrik Pasar Kota' (%s)" % hud.region_subtitle_label.text)
	hud._on_map_changed("res://maps/interiors/arsip.tscn", &"default")
	_assert(hud.region_subtitle_label.text == "Akademi Sihir Lumina", "HUD subjudul arsip = 'Akademi Sihir Lumina' (%s)" % hud.region_subtitle_label.text)
	hud.queue_free()

	# 4. HomeWardrobeSpot mengganti preset 5-Hero secara live
	gs.reset()
	_assert(gs.hero_preset_id == &"arka_asli", "Preset awal arka_asli")
	var hc: HomesteadController = HomesteadController.new()
	root.add_child(hc)
	await process_frame
	hc._on_toggle_outfit(null)
	_assert(gs.hero_preset_id == &"ksatria_perak", "HomeWardrobeSpot mengganti hero_preset_id ke ksatria_perak (%s)" % String(gs.hero_preset_id))
	hc.queue_free()

	# 5. UX #3: Urutan Tab Jurus di JournalMenu (Jurus paling atas)
	gs.reset()
	var jm: JournalMenu = JRN_SCENE.instantiate() as JournalMenu
	root.add_child(jm)
	await process_frame
	jm._tab = "skills"
	jm._rebuild()
	var first_hdr: String = ""
	for ch: Node in jm.list_box.get_children():
		if ch is Label:
			first_hdr = (ch as Label).text
			break
	_assert(first_hdr.contains("Jurus"), "Tab Jurus menampilkan seksi Jurus di paling atas (%s)" % first_hdr)
	jm.queue_free()

	# 6. UX #4: CookingMenu catatan timpa buff aktif
	gs.reset()
	gs.apply_meal_buff(&"camp_tea")
	gs.meal_buff_timer = 120.0
	var cook: CookingMenu = CookingMenu.new()
	root.add_child(cook)
	await process_frame
	EventsBus.ref.cooking_requested.emit("ui_cook_campfire_title")
	await process_frame
	_assert(cook._detail_overwrite_label != null and cook._detail_overwrite_label.visible and cook._detail_overwrite_label.text.contains("Mengganti buff aktif"),
		"CookingMenu menampilkan catatan 'Mengganti buff aktif' saat buff aktif")
	cook.close_modal()
	cook.queue_free()
	await process_frame

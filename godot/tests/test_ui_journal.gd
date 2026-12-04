extends SceneTree
## Suite pengujian otomatis headless untuk UI JournalMenu (Task UI-2):
## 1) Dimensi Root & Panel <= (444, 256) di 480x270 pada 5 tab tanpa overflow
## 2) Rasio skill_mastery_ratio & bond_progress_ratio + potret 8 sekutu BondDatabase
## 3) Kartu perkamen, ikon, HudGradientBar, kompatibilitas Tempa Senjata & QuestFilterBar
## 4) Siklus 5 tab (Q/E), scroll vertikal, & larangan karakter di luar lumina_pixel.fnt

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
		print_rich("[color=red]UI_JRN FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await process_frame

	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "Autoload GameStateStore & EventsBus tersedia")
	if gs != null:
		_test_math_and_portraits()
		await _test_tabs_layout_and_navigation(gs)

	paused = false
	print_rich("[color=cyan]TEST_UI_JOURNAL: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_math_and_portraits() -> void:
	_assert(is_equal_approx(JournalMenu.skill_mastery_ratio(0), 0.0), "skill_mastery_ratio(0) == 0.0")
	_assert(is_equal_approx(JournalMenu.skill_mastery_ratio(5), 0.2), "skill_mastery_ratio(5) == 0.2")
	_assert(is_equal_approx(JournalMenu.skill_mastery_ratio(10), 0.4), "skill_mastery_ratio(10) == 0.4")
	_assert(is_equal_approx(JournalMenu.skill_mastery_ratio(17), 0.68), "skill_mastery_ratio(17) == 0.68")
	_assert(is_equal_approx(JournalMenu.skill_mastery_ratio(25), 1.0), "skill_mastery_ratio(25) == 1.0")
	_assert(is_equal_approx(JournalMenu.skill_mastery_ratio(40), 1.0), "skill_mastery_ratio(40) == 1.0")

	_assert(is_equal_approx(JournalMenu.bond_progress_ratio(0), 0.0), "bond_progress_ratio(0) == 0.0")
	_assert(is_equal_approx(JournalMenu.bond_progress_ratio(40), 0.4), "bond_progress_ratio(40) == 0.4")
	_assert(is_equal_approx(JournalMenu.bond_progress_ratio(100), 1.0), "bond_progress_ratio(100) == 1.0")

	_assert(BondDatabase.ALLIES.size() == 8, "BondDatabase memiliki 8 sekutu")
	for ally: Dictionary in BondDatabase.ALLIES:
		var aid: String = String(ally.get("id", &""))
		var p_tex: Texture2D = JournalMenu.ally_portrait(ally)
		_assert(p_tex != null, "ally_portrait(%s) mengembalikan tekstur non-null" % aid)


func _test_tabs_layout_and_navigation(gs: GameStateStore) -> void:
	gs.reset()
	gs.gold = 320
	gs.add_item(&"starter_sword", 1)
	gs.equip_weapon(&"starter_sword")
	gs.add_item(&"ore", 5)
	gs.add_item(&"shard", 4)
	gs.add_item(&"bread_mila", 2)
	gs.add_bond_points(&"Lina", 45)
	gs.learned_skills = [&"fire", &"venom", &"heal"]
	gs.skill_uses["fire"] = 14
	gs.skill_uses["venom"] = 28
	gs.record_enemy_kill(&"slime")

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(vp)

	var jrn_path: String = "res://ui/journal_menu.tscn"
	var jrn_ps: PackedScene = ResourceLoader.load(jrn_path) as PackedScene
	_assert(jrn_ps != null, "Scene journal_menu.tscn termuat")
	if jrn_ps == null:
		vp.queue_free()
		return

	var jm: JournalMenu = jrn_ps.instantiate() as JournalMenu
	vp.add_child(jm)
	await process_frame
	jm.call("_open")
	await process_frame
	_assert(jm.visible, "JournalMenu terlihat setelah _open()")

	var tabs_expected: Array[String] = ["story", "quests", "skills", "craft", "bestiary"]
	for t: String in tabs_expected:
		jm.call("_switch_tab", t)
		await process_frame
		var root_min: Vector2 = jm.root_panel.get_combined_minimum_size()
		var pnl_min: Vector2 = jm.panel_box.get_combined_minimum_size()
		_assert(root_min.x <= 444.0 and root_min.y <= 256.0, "Tab %s Root min size <= (444,256) (%s)" % [t, str(root_min)])
		_assert(pnl_min.x <= 444.0 and pnl_min.y <= 256.0, "Tab %s Panel min size <= (444,256) (%s)" % [t, str(pnl_min)])

		var stats: Dictionary = _inspect_tree(jm)
		_assert(int(stats["cards"]) >= 1, "Tab %s merender >= 1 kartu PanelContainer" % t)
		_assert(int(stats["icons"]) >= 1, "Tab %s merender >= 1 ikon TextureRect" % t)
		if t in ["story", "quests", "skills", "craft", "bestiary"]:
			_assert(int(stats["bars"]) >= 1, "Tab %s merender >= 1 HudGradientBar" % t)
		_assert(not bool(stats["bad_glyph"]), "Tab %s bebas karakter terlarang (star/en-dash)" % t)

	# Verifikasi kontrak QuestFilterBar & filter Misteri
	jm.call("_switch_tab", "quests")
	await process_frame
	var fb: Node = jm.list_box.get_node_or_null("QuestFilterBar")
	_assert(fb != null and fb.get_child_count() == 4, "QuestFilterBar memiliki tepat 4 tombol anak")
	jm.call("_set_quest_filter", &"mystery")
	await process_frame
	_assert(jm.list_box.get_child_count() >= 5, "Filter mystery menampilkan >= 5 node")

	# Verifikasi scroll vertikal
	jm.call("_scroll_by", 36)
	var sc_after_down: int = jm.scroll_box.scroll_vertical
	_assert(sc_after_down > 0, "_scroll_by(36) menggulir ScrollContainer ke bawah (%d)" % sc_after_down)
	jm.call("_scroll_by", -36)
	_assert(jm.scroll_box.scroll_vertical < sc_after_down, "_scroll_by(-36) menggulir kembali ke atas")

	# Verifikasi kontrak header Tempa Senjata & ikon emas di tab craft
	jm.call("_switch_tab", "craft")
	await process_frame
	_assert(jm.summary_icon.visible, "SummaryIcon koin tampil di tab craft")
	var found_forge: bool = false
	for ch: Node in jm.list_box.get_children():
		if ch is Label and (ch as Label).text.contains("Tempa Senjata"):
			found_forge = true
			break
	_assert(found_forge, "Tab craft mempertahankan Label header langsung 'Tempa Senjata'")

	# Verifikasi siklus tab Q/E penuh
	jm.call("_switch_tab", "story")
	var cycled: Array[String] = []
	for _k: int in 5:
		jm.call("_cycle_tab", 1)
		cycled.append(jm._tab)
	_assert(cycled == ["quests", "skills", "craft", "bestiary", "story"], "Siklus _cycle_tab(1) melewati 5 tab melingkar penuh: %s" % str(cycled))

	jm.call("_close")
	_assert(not jm.visible, "JournalMenu tertutup setelah _close()")
	vp.queue_free()
	await process_frame


func _inspect_tree(root_n: Node) -> Dictionary:
	var res: Dictionary = {"cards": 0, "icons": 0, "bars": 0, "bad_glyph": false}
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is PanelContainer and cur.get_parent() is VBoxContainer:
			if (cur.get_parent() as Node).name == "ListBox":
				res["cards"] = int(res["cards"]) + 1
		if cur is TextureRect and (cur as TextureRect).visible and (cur as TextureRect).texture != null:
			res["icons"] = int(res["icons"]) + 1
		if cur is HudGradientBar:
			res["bars"] = int(res["bars"]) + 1
		if cur is Label or cur is Button:
			var txt: String = (cur as Label).text if cur is Label else (cur as Button).text
			if txt.contains("\u2605") or txt.contains("\u2606") or txt.contains("\u2013"):
				res["bad_glyph"] = true
		for ch: Node in cur.get_children():
			stack.append(ch)
	return res

extends SceneTree
## Suite pengujian otomatis headless untuk overhaul QuestOfferModal (Task UI-10):
## 1) Helper statis murni: format_rewards_text, icon_for_commission, icon_for_arena_tier, status_color_for, quest_category_label
## 2) Mode offer (356x196): pemberi, kategori, tujuan wilayah, chip hadiah, navigasi A/D, & terima misi
## 3) Mode board (436x250): 2 kolom Warta + Kontrak/Komisi, putar Rumor Lain, Hari Pasar +25%, progres bar, & klaim
## 4) Mode arena (424x244): lencana 3/4 vs 4/4, IC_LOCK vs IC_HOLY Tier 4, start_arena_tier, & navigasi W/S
## 5) Guard double-_close(), ui_cancel, 0 glyph terlarang, 0 #000000, & cleanup 3 sinyal EventsBus di _exit_tree()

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
		print_rich("[color=red]UI_QMODAL FAIL: %s[/color]" % msg)


func _make_key_event(kc: Key) -> InputEventKey:
	var ev: InputEventKey = InputEventKey.new()
	ev.keycode = kc
	ev.pressed = true
	return ev


func _make_action_event(action_name: StringName) -> InputEventAction:
	var ev: InputEventAction = InputEventAction.new()
	ev.action = action_name
	ev.pressed = true
	return ev


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await process_frame

	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "Autoload GameStateStore & EventsBus tersedia")
	if gs != null and EventsBus.ref != null:
		_test_pure_helpers()
		await _test_modal_runtime(gs)

	paused = false
	print_rich("[color=cyan]TEST_UI_QUEST_OFFER: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_pure_helpers() -> void:
	var q_herbal: Dictionary = QuestDatabase.get_quest(&"sq_herbal_klinik")
	var rew_txt: String = QuestOfferModal.format_rewards_text(q_herbal)
	_assert(rew_txt.contains("75") and rew_txt.contains("55") and rew_txt.contains("+2"),
		"format_rewards_text memuat emas, EXP, & item hadiah (%s)" % rew_txt)
	_assert(QuestOfferModal.quest_category_label(q_herbal) == "Misi Wilayah",
		"quest_category_label(errand) = Misi Wilayah")
	_assert(QuestOfferModal.quest_category_label({"category": &"bounty"}) == "Buruan",
		"quest_category_label(bounty) = Buruan")
	_assert(QuestOfferModal.quest_category_label({"category": &"explore"}) == "Misi Eksplorasi",
		"quest_category_label(explore) = Misi Eksplorasi")
	_assert(QuestOfferModal.quest_category_label({"category": &"story_side"}) == "Kisah Lokal",
		"quest_category_label(story_side) = Kisah Lokal")

	var all_comms_non_null: bool = true
	for tmpl: Dictionary in GuildCommissionDatabase.TEMPLATES:
		if QuestOfferModal.icon_for_commission(tmpl) == null:
			all_comms_non_null = false
	_assert(all_comms_non_null, "icon_for_commission mengembalikan ikon non-null untuk semua template komisi")
	_assert(QuestOfferModal.icon_for_commission({"kind": "daily_stat", "stat_key": "fish_count"}) == QuestOfferModal.IC_FISH,
		"icon_for_commission(fish_count) memakai IC_FISH")
	_assert(QuestOfferModal.icon_for_commission({"kind": "daily_stat", "stat_key": "craft_count"}) == QuestOfferModal.IC_ORE,
		"icon_for_commission(craft_count) memakai IC_ORE")
	_assert(QuestOfferModal.icon_for_commission({"kind": "daily_stat", "stat_key": "kill_count"}) == QuestOfferModal.IC_SWORD_BIG,
		"icon_for_commission(kill_count) memakai IC_SWORD_BIG")

	_assert(QuestOfferModal.icon_for_arena_tier(1, true) != null and QuestOfferModal.icon_for_arena_tier(2, true) != null and QuestOfferModal.icon_for_arena_tier(3, true) != null,
		"icon_for_arena_tier(1..3, true) mengembalikan tekstur senjata non-null")
	_assert(QuestOfferModal.icon_for_arena_tier(4, true) == QuestOfferModal.IC_HOLY,
		"icon_for_arena_tier(4, true) memakai IC_HOLY")
	_assert(QuestOfferModal.icon_for_arena_tier(4, false) == QuestOfferModal.IC_LOCK,
		"icon_for_arena_tier(4, false) memakai IC_LOCK")

	_assert(QuestOfferModal.status_color_for("ready").is_equal_approx(QuestOfferModal.COL_GAIN), "status_color_for('ready') = COL_GAIN")
	_assert(QuestOfferModal.status_color_for("locked").is_equal_approx(QuestOfferModal.COL_LOSS), "status_color_for('locked') = COL_LOSS")
	_assert(QuestOfferModal.status_color_for("active").is_equal_approx(QuestOfferModal.COL_EXP_INK), "status_color_for('active') = COL_EXP_INK")
	_assert(QuestOfferModal.status_color_for("available").is_equal_approx(QuestOfferModal.COL_GOLD_INK), "status_color_for('available') = COL_GOLD_INK")
	_assert(QuestOfferModal.status_color_for("done").is_equal_approx(QuestOfferModal.COL_MUTED), "status_color_for('done') = COL_MUTED")


func _test_modal_runtime(gs: GameStateStore) -> void:
	gs.reset()
	paused = false

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(vp)

	var ev: EventsBus = EventsBus.ref
	var pre_offer: int = ev.quest_offer_requested.get_connections().size()
	var pre_board: int = ev.notice_board_requested.get_connections().size()
	var pre_arena: int = ev.arena_board_requested.get_connections().size()

	var qmodal: QuestOfferModal = QuestOfferModal.new()
	vp.add_child(qmodal)
	await process_frame

	_assert(QuestOfferModal.ref == qmodal, "QuestOfferModal.ref terdaftar saat masuk tree")

	# 1. Mode OFFER (sq_herbal_klinik)
	ev.quest_offer_requested.emit(&"sq_herbal_klinik", "Guru Lestari")
	await process_frame
	_assert(qmodal.is_open() and paused, "Mode offer membuka modal & menjeda game")
	_assert(qmodal._root.custom_minimum_size == QuestOfferModal.SIZE_OFFER, "Ukuran mode offer = 356x196")
	_assert(not qmodal._warta_col.visible, "Kolom Warta tersembunyi pada mode offer")
	_assert(qmodal._title_label.text == "Tawaran Misi", "Judul mode offer = Tawaran Misi")
	_assert(qmodal._badge_label.text == "Misi Wilayah", "Lencana kategori mode offer terisi benar")
	_assert(qmodal._subtitle_label.text.contains("Guru Lestari"), "SubStrip offer menampilkan pemberi misi")
	_assert(_has_label_containing(qmodal._list_box, "Tujuan:") and _has_label_containing(qmodal._list_box, "+75G") and _has_label_containing(qmodal._list_box, "+55 EXP"),
		"Kartu offer menampilkan tujuan wilayah & chip hadiah berikon")
	_assert(_has_no_forbidden_glyphs(qmodal) and _has_no_pure_black(qmodal), "Mode offer bebas glyph terlarang & hitam #000000")

	qmodal._unhandled_input(_make_key_event(KEY_A))
	_assert(qmodal._nav_idx == 0, "KEY_A memindahkan fokus ke tombol Nanti Saja di mode offer")
	qmodal._unhandled_input(_make_key_event(KEY_D))
	_assert(qmodal._nav_idx == 1, "KEY_D mengembalikan fokus ke tombol Terima Misi di mode offer")

	qmodal._on_accept_offer()
	await process_frame
	_assert(gs.is_quest_accepted(&"sq_herbal_klinik") and not qmodal.is_open() and not paused,
		"Menerima offer menandai sq_herbal_klinik aktif & menutup modal dengan bersih")

	# 2. Mode BOARD (Hari Pasar + 2 rumor + Kontrak + Komisi Serikat)
	gs.reset()
	gs.world_day = 7
	gs.flags["guild_commissions_done"] = 4
	gs.add_item(&"ore", 4)
	gs.add_item(&"fish", 4)
	gs.add_item(&"honey", 3)
	gs.add_item(&"jelly", 4)
	gs.add_item(&"tusk", 3)
	gs.add_item(&"pelt", 3)
	gs.add_item(&"shard", 2)

	var rumors: PackedStringArray = PackedStringArray(["board_dewan_1", "board_dewan_2"])
	ev.notice_board_requested.emit(&"board_village", "ui_board_village", rumors)
	await process_frame
	_assert(qmodal._root.custom_minimum_size == QuestOfferModal.SIZE_BOARD, "Ukuran mode board = 436x250")
	_assert(qmodal._warta_col.visible, "Kolom Warta tampil pada mode board")
	_assert(qmodal._badge_plate.position.x + qmodal._badge_plate.size.x <= qmodal._close_btn.position.x,
		"Mode board: BadgePlate tidak menabrak CloseBtn")
	_assert(qmodal._badge_label.text.contains("+25%") and qmodal._sub_right_label.text.contains("+25%"),
		"Bonus Hari Pasar +25% tampil di BadgePlate & SubStrip mode board")
	_assert(_has_label_containing(qmodal._warta_box, "Warta Lumina") and _has_label_containing(qmodal._warta_box, "Catatan Warga"),
		"Kolom Warta menampilkan kepala Warta Lumina & Catatan Warga")
	var r0: String = qmodal._rumor_text_lbl.text if qmodal._rumor_text_lbl != null else ""
	var rumor_btn: Button = _find_button_text(qmodal._warta_box, "Rumor Lain")
	_assert(rumor_btn != null, "Tombol 'Rumor Lain' muncul saat rumor >= 2")
	if rumor_btn != null:
		rumor_btn.pressed.emit()
	var r1: String = qmodal._rumor_text_lbl.text if qmodal._rumor_text_lbl != null else ""
	_assert(r1 != r0 and qmodal._rumor_count_lbl != null and qmodal._rumor_count_lbl.text == "2/2",
		"Menekan Rumor Lain memutar Catatan Warga 1/2 -> 2/2")
	_assert(_count_type(qmodal._list_box, "HudGradientBar") >= 2,
		"Mode board menyertakan bilah progres HudGradientBar di kartu kontrak/komisi")
	_assert(_has_no_forbidden_glyphs(qmodal) and _has_no_pure_black(qmodal), "Mode board bebas glyph terlarang & hitam #000000")

	# Navigasi W/S di board bila ada >= 2 tombol aksi
	if qmodal._nav_entries.size() >= 2:
		var nav0: int = qmodal._nav_idx
		qmodal._unhandled_input(_make_key_event(KEY_S))
		_assert(qmodal._nav_idx == nav0 + 1, "KEY_S memindah fokus kartu ke bawah di mode board")
		qmodal._unhandled_input(_make_key_event(KEY_W))
		_assert(qmodal._nav_idx == nav0, "KEY_W mengembalikan fokus kartu ke atas di mode board")

	# Terima & klaim kontrak + komisi deliver_item & daily_stat
	qmodal._on_board_accept(&"sq_jejak_prasasti")
	_assert(gs.is_quest_accepted(&"sq_jejak_prasasti"), "Kontrak wilayah diterima lewat board")
	gs.flags["runestone_lake_read"] = true
	gs.flags["runestone_meadow_read"] = true
	qmodal._on_board_claim(&"sq_jejak_prasasti")
	_assert(gs.claimed_quests.has(&"sq_jejak_prasasti"), "Kontrak wilayah diklaim lewat board")

	var gold_before_comm: int = gs.gold
	qmodal._on_commission_claim(&"comm_village_ore")
	_assert(gs.gold == gold_before_comm + 60, "Klaim komisi deliver_item di board memberi +60G Hari Pasar")
	gs.fish_count = 3
	qmodal._on_commission_accept(&"comm_daily_angler")
	gs.fish_count = 5
	var done_before_angler: int = GuildCommissionDatabase.completed_total(gs)
	qmodal._on_commission_claim(&"comm_daily_angler")
	_assert(GuildCommissionDatabase.completed_total(gs) == done_before_angler + 1,
		"Komisi daily_stat dapat diambil & diklaim lewat board")
	qmodal.close_modal()

	# 3. Mode ARENA (Tier 4 terkunci -> terbuka)
	gs.reset()
	gs.set_flag(&"arena_wins", 1)
	gs.set_flag(&"arena_best_tier", 1)
	gs.set_flag(&"arena_best_time_t1", 28.4)
	ev.arena_board_requested.emit()
	await process_frame
	_assert(qmodal._root.custom_minimum_size == QuestOfferModal.SIZE_ARENA, "Ukuran mode arena = 424x244")
	_assert(not qmodal._warta_col.visible, "Kolom Warta tersembunyi pada mode arena")
	_assert(qmodal._badge_label.text == "Terbuka 3/4", "Badge arena menampilkan Terbuka 3/4 saat Tier 4 terkunci")
	_assert(qmodal._badge_plate.size.x <= 97.0 and qmodal._badge_plate.position.x + qmodal._badge_plate.size.x <= qmodal._close_btn.position.x,
		"Mode arena setelah board: BadgePlate menyusut ke <=96 px dan tidak menabrak CloseBtn (w=%.1f, end=%.1f, close_x=%.1f)" % [qmodal._badge_plate.size.x, qmodal._badge_plate.position.x + qmodal._badge_plate.size.x, qmodal._close_btn.position.x])
	_assert(qmodal._title_plate.position.x + qmodal._title_plate.size.x < qmodal._badge_plate.position.x,
		"Mode arena: TitlePlate tidak bertabrakan dengan BadgePlate")
	_assert(_has_texture_in(qmodal._list_box, QuestOfferModal.IC_LOCK), "Kartu Tier 4 terkunci memakai ikon IC_LOCK")
	_assert(not qmodal.start_arena_tier(4) and qmodal.is_open(), "start_arena_tier(4) menolak saat Tier 4 terkunci")
	_assert(_has_no_forbidden_glyphs(qmodal) and _has_no_pure_black(qmodal), "Mode arena bebas glyph terlarang & hitam #000000")

	qmodal._unhandled_input(_make_key_event(KEY_S))
	_assert(qmodal._nav_idx == 1, "KEY_S memindah fokus ke Tier 2 di mode arena")
	qmodal._unhandled_input(_make_key_event(KEY_W))
	_assert(qmodal._nav_idx == 0, "KEY_W mengembalikan fokus ke Tier 1 di mode arena")

	# Guard ui_cancel & double-_close()
	qmodal._unhandled_input(_make_action_event(&"ui_cancel"))
	_assert(not qmodal.is_open() and not paused, "ui_cancel menutup modal arena & melepas pause")
	paused = true
	qmodal.close_modal()
	_assert(paused, "Guard _close() kedua tidak melepas pause aktif")
	paused = false

	# Buka Tier 4
	gs.set_flag(&"arena_best_tier", 3)
	ev.arena_board_requested.emit()
	await process_frame
	_assert(qmodal._badge_label.text == "Terbuka 4/4", "Badge arena berubah menjadi Terbuka 4/4 setelah Tier 3")
	_assert(_has_texture_in(qmodal._list_box, QuestOfferModal.IC_HOLY), "Kartu Tier 4 terbuka memakai ikon IC_HOLY")
	_assert(qmodal.start_arena_tier(4) and not qmodal.is_open() and not paused,
		"start_arena_tier(4) menerima saat terbuka & menutup modal")

	# 4. Cleanup sinyal _exit_tree()
	vp.queue_free()
	await process_frame
	_assert(QuestOfferModal.ref == null, "QuestOfferModal.ref bersih setelah keluar tree")
	_assert(ev.quest_offer_requested.get_connections().size() == pre_offer, "Sinyal quest_offer_requested terputus bersih di _exit_tree()")
	_assert(ev.notice_board_requested.get_connections().size() == pre_board, "Sinyal notice_board_requested terputus bersih di _exit_tree()")
	_assert(ev.arena_board_requested.get_connections().size() == pre_arena, "Sinyal arena_board_requested terputus bersih di _exit_tree()")


func _has_label_containing(root_n: Node, needle: String) -> bool:
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is Label and (cur as Label).text.contains(needle):
			return true
		for ch: Node in cur.get_children():
			stack.append(ch)
	return false


func _find_button_text(root_n: Node, text_val: String) -> Button:
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is Button and (cur as Button).text == text_val:
			return cur as Button
		for ch: Node in cur.get_children():
			stack.append(ch)
	return null


func _count_type(root_n: Node, cls_name: String) -> int:
	var cnt: int = 0
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur.get_script() != null and (cur.get_script() as Script).get_global_name() == StringName(cls_name):
			cnt += 1
		for ch: Node in cur.get_children():
			stack.append(ch)
	return cnt


func _has_texture_in(root_n: Node, tex: Texture2D) -> bool:
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is TextureRect and (cur as TextureRect).texture == tex:
			return true
		for ch: Node in cur.get_children():
			stack.append(ch)
	return false


func _has_no_forbidden_glyphs(root_n: Node) -> bool:
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is Label or cur is Button:
			var txt: String = (cur as Label).text if cur is Label else (cur as Button).text
			if txt.contains("\u2605") or txt.contains("\u2606") or txt.contains("\u25ce") or txt.contains("\u2192") or txt.contains("\u2013"):
				return false
		for ch: Node in cur.get_children():
			stack.append(ch)
	return true


func _has_no_pure_black(root_n: Node) -> bool:
	var pure_black: Color = Color(0.0, 0.0, 0.0, 1.0)
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is ColorRect:
			var col: Color = (cur as ColorRect).color
			if col.is_equal_approx(pure_black):
				return false
		elif cur is Label and (cur as Label).has_theme_color_override(&"font_color"):
			var fcol: Color = (cur as Label).get_theme_color(&"font_color")
			if fcol.is_equal_approx(pure_black):
				return false
		for ch: Node in cur.get_children():
			stack.append(ch)
	return true

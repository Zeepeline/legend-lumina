extends SceneTree
## Suite pengujian otomatis headless untuk overhaul CaravanModal (Task UI-11):
## 1) Helper statis: format_arrival_preview (+30 mnt & lintas hari), stop_display_name, icon_for_stop, trade_status_color
## 2) Sasis 436x250 & jarak mahkota (TitlePlate < TabsRow < GoldPlate < CloseBtn) + 0 overlap
## 3) Tab default &"travel", switch_tab(&"trade"), pintasan Q/E/W/S/LB/RB/ui_cancel, & guard double close_modal()
## 4) Hari Pasar (-50% tarif & Lot Ekspedisi), Mode Santai (5/5 pos & Gratis), & bug-fix nama kusir di trade_offer()
## 5) 0 glyph terlarang, 0 warna #000000, & cleanup sinyal EventsBus.ref.caravan_requested di _exit_tree()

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
		print_rich("[color=red]UI_CARAVAN FAIL: %s[/color]" % msg)


func _make_key_event(kc: Key) -> InputEventKey:
	var ev: InputEventKey = InputEventKey.new()
	ev.keycode = kc
	ev.pressed = true
	return ev


func _make_joy_event(btn: JoyButton) -> InputEventJoypadButton:
	var ev: InputEventJoypadButton = InputEventJoypadButton.new()
	ev.button_index = btn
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
	print_rich("[color=cyan]TEST_UI_CARAVAN: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_pure_helpers() -> void:
	_assert(CaravanModal.format_arrival_preview(12.0) == "12:00 -> 12:30",
		"format_arrival_preview(12.0) = 12:00 -> 12:30 (got '%s')" % CaravanModal.format_arrival_preview(12.0))
	_assert(CaravanModal.format_arrival_preview(23.75) == "23:45 -> 00:15 (Hari +1)",
		"format_arrival_preview(23.75) menandai (Hari +1)")
	_assert(CaravanModal.format_arrival_preview(23.5) == "23:30 -> 00:00 (Hari +1)",
		"format_arrival_preview(23.5) menandai tepat tengah malam 00:00 (Hari +1)")

	for st: Dictionary in CaravanDatabase.STOPS:
		var sid: StringName = st["id"] as StringName
		var sname: String = CaravanModal.stop_display_name(sid)
		_assert(not sname.is_empty() and sname != String(st["name_key"]),
			"stop_display_name(%s) diterjemahkan rapi (%s)" % [String(sid), sname])
		_assert(CaravanModal.icon_for_stop(sid, false, true) != null,
			"icon_for_stop(%s, unlocked) non-null" % String(sid))

	_assert(CaravanModal.icon_for_stop(&"kgate", false, false) == CaravanModal.IC_LOCK,
		"icon_for_stop terkunci memakai IC_LOCK")
	_assert(CaravanModal.icon_for_stop(&"village", true, true) == CaravanModal.IC_HOLY,
		"icon_for_stop pos aktif memakai IC_HOLY")

	_assert(CaravanModal.trade_status_color(true, false).is_equal_approx(CaravanModal.COL_MUTED),
		"trade_status_color(used=true) = COL_MUTED")
	_assert(CaravanModal.trade_status_color(false, true).is_equal_approx(CaravanModal.COL_GAIN),
		"trade_status_color(used=false, can=true) = COL_GAIN")
	_assert(CaravanModal.trade_status_color(false, false).is_equal_approx(CaravanModal.COL_LOSS),
		"trade_status_color(used=false, can=false) = COL_LOSS")


func _test_modal_runtime(gs: GameStateStore) -> void:
	gs.reset()
	paused = false

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(vp)

	var ev: EventsBus = EventsBus.ref
	var pre_conns: int = ev.caravan_requested.get_connections().size()

	var cm: CaravanModal = CaravanModal.new()
	vp.add_child(cm)
	await process_frame

	_assert(CaravanModal.ref == cm, "CaravanModal.ref terdaftar saat masuk tree")

	# 1. Mode Hari Pasar (world_day=7) + lintas tengah malam (23:45) + 3/5 pos terbuka
	gs.world_day = 7
	gs.world_hour = 23.75
	gs.gold = 120
	gs.mark_map_visited("res://maps/village.tscn")
	gs.mark_map_visited("res://maps/meadow.tscn")
	gs.mark_map_visited("res://maps/kgate.tscn")

	ev.caravan_requested.emit(&"village", "Kusir")
	await process_frame
	_assert(cm.is_open() and paused, "CaravanModal terbuka & menjeda game")
	_assert(cm._root.custom_minimum_size == CaravanModal.MODAL_SIZE, "Ukuran sasis CaravanModal = 436x250")
	_assert(cm.get_active_tab() == &"travel", "Tab bawaan saat buka = &'travel'")
	_assert(cm._gold_label.text == "120 G", "GoldPlate menampilkan 120 G")

	var tabs_end_x: float = cm._tabs_row.position.x + cm._tabs_row.size.x
	var title_end_x: float = cm._title_plate.position.x + cm._title_plate.size.x
	var gold_end_x: float = cm._gold_plate.position.x + cm._gold_plate.size.x
	_assert(title_end_x <= cm._tabs_row.position.x and tabs_end_x <= cm._gold_plate.position.x and gold_end_x <= cm._close_btn.position.x,
		"Pelat mahkota tidak bertabrakan (title=%.1f <= tabs=%.1f..%.1f <= gold=%.1f..%.1f <= close=%.1f)" % [title_end_x, cm._tabs_row.position.x, tabs_end_x, cm._gold_plate.position.x, gold_end_x, cm._close_btn.position.x])

	_assert(cm._promo_label.text.contains("-50%") and _has_label_containing(cm._list_box, "[-50%]"),
		"Hari Pasar menampilkan tag -50%% pada Pita & kartu rute")
	_assert(_has_label_containing(cm._side_box, "Pos Terbuka: 3/5") and _has_label_containing(cm._side_box, "23:45 -> 00:15 (Hari +1)"),
		"Kolom kiri menampilkan progres 3/5 & estimasi tiba lintas hari")
	_assert(_count_type(cm._side_box, "HudGradientBar") == 1, "HudGradientBar tampil di kolom kiri")
	_assert(_has_no_forbidden_glyphs(cm) and _has_no_pure_black(cm), "Tab travel bebas glyph terlarang & #000000")

	if cm._nav_entries.size() >= 2:
		var nav0: int = cm._nav_idx
		cm._unhandled_input(_make_key_event(KEY_S))
		_assert(cm._nav_idx == nav0 + 1, "KEY_S memindah fokus rute ke bawah")
		cm._unhandled_input(_make_key_event(KEY_W))
		_assert(cm._nav_idx == nav0, "KEY_W mengembalikan fokus rute ke atas")

	# 2. Pintasan Q/E + LB/RB ganti tab ke Barter Kafilah
	cm._unhandled_input(_make_key_event(KEY_E))
	await process_frame
	_assert(cm.get_active_tab() == &"trade", "KEY_E memindahkan ke tab trade")
	cm._unhandled_input(_make_key_event(KEY_Q))
	await process_frame
	_assert(cm.get_active_tab() == &"travel", "KEY_Q mengembalikan ke tab travel")
	cm._unhandled_input(_make_joy_event(JOY_BUTTON_RIGHT_SHOULDER))
	await process_frame
	_assert(cm.get_active_tab() == &"trade", "RB gamepad memindahkan ke tab trade")
	cm._unhandled_input(_make_joy_event(JOY_BUTTON_LEFT_SHOULDER))
	await process_frame
	_assert(cm.get_active_tab() == &"travel", "LB gamepad mengembalikan ke tab travel")
	cm.close_modal()

	# 3. Bug-fix nama kusir di trade_offer() + Lot Ekspedisi Hari Pasar
	gs.reset()
	gs.world_day = 7
	gs.gold = 150
	gs.add_item(&"fish", 2)
	gs.add_item(&"ore", 1)
	ev.caravan_requested.emit(&"meadow", "Kusir Istimewa")
	cm.switch_tab(&"trade")
	await process_frame
	_assert(_has_label_containing(cm._list_box, "[Hari Pasar]"),
		"Tab trade Hari Pasar menampilkan tag [Hari Pasar] pada Lot Ekspedisi")
	_assert(_has_label_containing(cm._list_box, "Beri:") and _has_label_containing(cm._list_box, "Dapat:"),
		"Kartu barter memisahkan baris Beri dan Dapat")
	_assert(_has_no_forbidden_glyphs(cm) and _has_no_pure_black(cm), "Tab trade bebas glyph terlarang & #000000")

	var ok_trade: bool = cm.trade_offer(&"barter_mdw_fish_bread")
	await process_frame
	_assert(ok_trade and cm._subtitle_label.text.contains("Kusir Istimewa"),
		"trade_offer() tetap menjaga nama kusir kustom pada SubStrip (got '%s')" % cm._subtitle_label.text)
	_assert(cm._gold_label.text == "%d G" % gs.gold, "GoldPlate memperbarui saldo pascabarter")
	_assert(_has_label_containing(cm._list_box, "Habis"), "Paket yang sudah ditukar berubah status Habis")

	# Navigasi W/S di tab trade
	if cm._nav_entries.size() >= 1:
		cm._unhandled_input(_make_key_event(KEY_S))
		_assert(cm._nav_idx >= 0, "KEY_S bekerja aman di tab trade")
	cm.close_modal()

	# 4. Mode Santai: 5/5 pos terbuka & tarif Gratis
	gs.reset()
	gs.relaxed_mode = true
	gs.world_hour = 12.0
	for st2: Dictionary in CaravanDatabase.STOPS:
		gs.mark_map_visited(str(st2["path"]))
	ev.caravan_requested.emit(&"village", "Kusir Santai")
	await process_frame
	_assert(cm._promo_label.text.contains("Gratis"), "SubStrip Mode Santai menampilkan label Gratis")
	_assert(_has_label_containing(cm._side_box, "Pos Terbuka: 5/5"), "Mode Santai menampilkan Pos Terbuka: 5/5")
	_assert(_has_label_containing(cm._list_box, "[Gratis]"), "Kartu rute Mode Santai menampilkan tag [Gratis]")

	# Guard ui_cancel & double close_modal()
	cm._unhandled_input(_make_action_event(&"ui_cancel"))
	_assert(not cm.is_open() and not paused, "ui_cancel menutup CaravanModal & melepas pause")
	paused = true
	cm.close_modal()
	_assert(paused, "Guard close_modal() kedua tidak melepas pause aktif")
	paused = false

	# 5. Cleanup sinyal _exit_tree()
	vp.queue_free()
	await process_frame
	_assert(CaravanModal.ref == null, "CaravanModal.ref bersih setelah keluar tree")
	_assert(ev.caravan_requested.get_connections().size() == pre_conns,
		"Sinyal caravan_requested terputus bersih di _exit_tree()")


func _has_label_containing(root_n: Node, needle: String) -> bool:
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is Label and (cur as Label).text.contains(needle):
			return true
		for ch: Node in cur.get_children():
			stack.append(ch)
	return false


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

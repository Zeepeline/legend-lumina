extends SceneTree
## Tes regresi & verifikasi Next Task #3:
## 1) TouchControls: anti-stuck input saat dialog/toggle/pause/map_changed/focus-out, & anti-overlap TitleScreen
## 2) CaravanModal: rollover world_day + sinyal day_changed saat lewat tengah malam, & anti-stacking
## 3) CookingMenu & QuestOfferModal: anti-stacking, CookingMenu.ref/is_open/close_modal, & info Dapur Rempah
## 4) HomesteadController: hadiah harian tamu sekutu lintas hari (world_day) & _process mati saat 0 upgrade
## 5) MinimapHud: blokir KEY_N saat dialog/TitleScreen & invalidasi _cached_static_rid saat map_changed
## 6) DebugMenu: hapus KEY_TAB, Esc menutup, blokir di TitleScreen, total_max_mp() di Full Heal & God Mode, home_gallery

const TOUCH_SCENE: PackedScene = preload("res://ui/touch_controls.tscn")
const DIALOGUE_SCENE: PackedScene = preload("res://systems/dialogue/dialogue_box.tscn")
const TITLE_SCENE: PackedScene = preload("res://ui/title_screen.tscn")

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	_test_touch_controls_anti_stuck_and_title_guard()
	_test_caravan_midnight_rollover_and_anti_stacking()
	_test_cooking_and_quest_modal_guards()
	_test_homestead_daily_gift_and_idle_process()
	_test_minimap_input_guards_and_cache_reset()
	_test_debug_menu_shortcuts_mp_cap_and_gallery()

	print_rich("[b]=== test_touch_modals_and_world_qol: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _make_action_event(action_name: StringName) -> InputEventAction:
	var ev: InputEventAction = InputEventAction.new()
	ev.action = action_name
	ev.pressed = true
	ev.strength = 1.0
	return ev


func _make_key_event(kc: Key) -> InputEventKey:
	var ev: InputEventKey = InputEventKey.new()
	ev.keycode = kc
	ev.physical_keycode = kc
	ev.pressed = true
	ev.echo = false
	return ev


func _make_dialogue(id_name: StringName) -> DialogueData:
	var dd: DialogueData = DialogueData.new()
	dd.id = id_name
	dd.speaker_key = "npc_elder"
	dd.line_keys = PackedStringArray(["ui_close"])
	return dd


func _test_touch_controls_anti_stuck_and_title_guard() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()
	paused = false
	if not gs.is_touch_enabled():
		gs.toggle_touch_controls()

	var ui_layer: CanvasLayer = CanvasLayer.new()
	ui_layer.name = "TestTouchUILayer"
	var tc: TouchControls = TOUCH_SCENE.instantiate() as TouchControls
	tc.name = "TouchControls"
	var dlg: DialogueBox = DIALOGUE_SCENE.instantiate() as DialogueBox
	dlg.name = "DialogueBox"
	var ts: TitleScreen = TITLE_SCENE.instantiate() as TitleScreen
	ts.name = "TitleScreen"

	ui_layer.add_child(tc)
	ui_layer.add_child(dlg)
	ui_layer.add_child(ts)
	root.add_child(ui_layer)

	_check(tc.visible, "TouchControls tampil saat touch aktif & TitleScreen tertutup")

	# 1) Tahan tombol Serang lalu dialog mulai -> aksi attack wajib dilepas (anti-stuck)
	tc.btn_attack.button_down.emit()
	_check(Input.is_action_pressed(&"attack"), "button_down menekan action attack")
	EventsBus.ref.dialogue_requested.emit(_make_dialogue(&"t_tc_dlg"))
	_check(not tc.visible, "TouchControls tersembunyi saat dialog dimulai")
	_check(not Input.is_action_pressed(&"attack"), "Dialog mulai melepaskan action attack yang sedang ditahan")

	# 2) Input tombol diabaikan saat dialog aktif
	tc.btn_attack.button_down.emit()
	_check(not Input.is_action_pressed(&"attack"), "button_down diabaikan saat dialog aktif")

	# 3) Jika TitleScreen terbuka saat dialog berakhir, TouchControls TIDAK boleh muncul di atas TitleScreen
	ts.visible = true
	dlg._advance()
	dlg._advance()
	_check(not tc.visible, "dialogue_finished saat TitleScreen terbuka tidak memunculkan TouchControls")
	ts.visible = false
	EventsBus.ref.dialogue_finished.emit(&"t_tc_dlg2")
	_check(tc.visible, "dialogue_finished saat TitleScreen tertutup memunculkan TouchControls kembali")

	# 4) map_changed melepaskan action skill yang ditahan
	tc.btn_skill.button_down.emit()
	_check(Input.is_action_pressed(&"skill"), "button_down menekan action skill")
	EventsBus.ref.map_changed.emit("res://maps/village.tscn", &"default")
	_check(not Input.is_action_pressed(&"skill"), "map_changed melepaskan action skill")

	# 5) Toggle off melepaskan action roll
	tc.btn_roll.button_down.emit()
	_check(Input.is_action_pressed(&"roll"), "button_down menekan action roll")
	EventsBus.ref.touch_controls_toggled.emit(false)
	_check(not tc.visible and not Input.is_action_pressed(&"roll"), "touch_controls_toggled(false) melepaskan action roll")

	# 6) NOTIFICATION_PAUSED melepaskan action heal
	EventsBus.ref.touch_controls_toggled.emit(true)
	tc.btn_heal.button_down.emit()
	_check(Input.is_action_pressed(&"heal"), "button_down menekan action heal")
	tc.notification(Node.NOTIFICATION_PAUSED)
	_check(not Input.is_action_pressed(&"heal"), "NOTIFICATION_PAUSED melepaskan action heal")

	# 7) Input diabaikan saat tree paused atau TitleScreen terbuka
	paused = true
	tc.btn_attack.button_down.emit()
	_check(not Input.is_action_pressed(&"attack"), "button_down diabaikan saat game paused")
	paused = false
	ts.visible = true
	tc.btn_attack.button_down.emit()
	_check(not Input.is_action_pressed(&"attack"), "button_down diabaikan saat TitleScreen terbuka")
	ts.visible = false

	tc.release_all_inputs()
	root.remove_child(ui_layer)
	ui_layer.free()
	gs.reset()


func _test_caravan_midnight_rollover_and_anti_stacking() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()
	paused = false

	var ui_layer: CanvasLayer = CanvasLayer.new()
	ui_layer.name = "TestCaravanUILayer"
	var dlg: DialogueBox = DIALOGUE_SCENE.instantiate() as DialogueBox
	dlg.name = "DialogueBox"
	var ts: TitleScreen = TITLE_SCENE.instantiate() as TitleScreen
	ts.name = "TitleScreen"
	var caravan: CaravanModal = CaravanModal.new()

	ui_layer.add_child(dlg)
	ui_layer.add_child(caravan)
	ui_layer.add_child(ts)
	root.add_child(ui_layer)

	# 1) Anti-stacking: ditolak saat paused, DialogueBox aktif, atau TitleScreen aktif
	paused = true
	EventsBus.ref.caravan_requested.emit(&"village", "Supir")
	_check(not caravan.is_open(), "CaravanModal menolak buka saat game sedang paused")
	paused = false

	EventsBus.ref.dialogue_requested.emit(_make_dialogue(&"t_car_dlg"))
	EventsBus.ref.caravan_requested.emit(&"village", "Supir")
	_check(not caravan.is_open(), "CaravanModal menolak buka saat DialogueBox terbuka")
	dlg._advance()
	dlg._advance()

	ts.visible = true
	EventsBus.ref.caravan_requested.emit(&"village", "Supir")
	_check(not caravan.is_open(), "CaravanModal menolak buka saat TitleScreen terbuka")
	ts.visible = false

	# 2) Rollover hari tengah malam: 23:45 + 0.5 jam -> 00:15, world_day 1 -> 2, emit day_changed
	gs.mark_map_visited("res://maps/village.tscn")
	gs.mark_map_visited("res://maps/kgate.tscn")
	gs.gold = 200
	gs.world_day = 1
	gs.world_hour = 23.75

	var day_events: Array[Array] = []
	var on_day: Callable = func(d: int, dow: int) -> void:
		day_events.append([d, dow])
	EventsBus.ref.day_changed.connect(on_day)

	EventsBus.ref.caravan_requested.emit(&"village", "Supir")
	_check(caravan.is_open(), "CaravanModal terbuka normal saat tidak ada penghalang")
	var ok_midnight: bool = caravan.travel_to(&"kgate")
	_check(ok_midnight, "Perjalanan kafilah tengah malam berhasil")
	_check(gs.world_day == 2, "Perjalanan 23:45 -> 00:15 menaikkan world_day dari 1 ke 2 (got %d)" % gs.world_day)
	_check(is_equal_approx(gs.world_hour, 0.25), "world_hour menjadi 00:15 (got %.2f)" % gs.world_hour)
	_check(day_events.size() == 1 and int(day_events[0][0]) == 2 and int(day_events[0][1]) == gs.day_of_week(), "day_changed dipancarkan dengan (2, day_of_week)")

	# 3) Perjalanan siang (12:00 -> 12:30) tidak menaikkan hari & tidak memancarkan day_changed
	gs.world_hour = 12.0
	day_events.clear()
	EventsBus.ref.caravan_requested.emit(&"kgate", "Supir")
	var ok_day: bool = caravan.travel_to(&"village")
	_check(ok_day and gs.world_day == 2 and is_equal_approx(gs.world_hour, 12.5), "Perjalanan siang 12:00 -> 12:30 menjaga world_day=2")
	_check(day_events.is_empty(), "Perjalanan siang tidak memancarkan day_changed")

	EventsBus.ref.day_changed.disconnect(on_day)
	root.remove_child(ui_layer)
	ui_layer.free()
	paused = false
	gs.reset()


func _test_cooking_and_quest_modal_guards() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()
	paused = false

	var ui_layer: CanvasLayer = CanvasLayer.new()
	ui_layer.name = "TestSecondaryModalUILayer"
	var dlg: DialogueBox = DIALOGUE_SCENE.instantiate() as DialogueBox
	dlg.name = "DialogueBox"
	var cook: CookingMenu = CookingMenu.new()
	var qoffer: QuestOfferModal = QuestOfferModal.new()
	var ts: TitleScreen = TITLE_SCENE.instantiate() as TitleScreen
	ts.name = "TitleScreen"

	ui_layer.add_child(dlg)
	ui_layer.add_child(cook)
	ui_layer.add_child(qoffer)
	ui_layer.add_child(ts)
	root.add_child(ui_layer)

	_check(CookingMenu.ref == cook, "CookingMenu.ref terdaftar saat masuk tree")

	# Anti-stacking saat paused
	paused = true
	EventsBus.ref.cooking_requested.emit("ui_cook_campfire_title")
	EventsBus.ref.quest_offer_requested.emit(&"sq_bandit_hutan", "Warga")
	EventsBus.ref.notice_board_requested.emit(&"board_village", "ui_board_village", PackedStringArray())
	EventsBus.ref.arena_board_requested.emit()
	_check(not cook.is_open() and not qoffer.is_open(), "CookingMenu & QuestOfferModal menolak buka saat paused")
	paused = false

	# Anti-stacking saat DialogueBox aktif
	EventsBus.ref.dialogue_requested.emit(_make_dialogue(&"t_sec_dlg"))
	EventsBus.ref.cooking_requested.emit("ui_cook_campfire_title")
	EventsBus.ref.quest_offer_requested.emit(&"sq_bandit_hutan", "Warga")
	_check(not cook.is_open() and not qoffer.is_open(), "CookingMenu & QuestOfferModal menolak buka saat dialog aktif")
	dlg._advance()
	dlg._advance()

	# Anti-stacking saat TitleScreen aktif
	ts.visible = true
	EventsBus.ref.cooking_requested.emit("ui_cook_campfire_title")
	EventsBus.ref.arena_board_requested.emit()
	_check(not cook.is_open() and not qoffer.is_open(), "CookingMenu & QuestOfferModal menolak buka saat TitleScreen terbuka")
	ts.visible = false

	# CookingMenu info bonus Dapur Rempah (tanpa upgrade vs dengan upgrade kitchen)
	EventsBus.ref.cooking_requested.emit("ui_cook_home_title")
	_check(cook.is_open() and paused, "CookingMenu terbuka normal")
	_check(not cook._active_buff_label.text.contains("Dapur Rempah"), "Tanpa upgrade kitchen, teks Dapur Rempah belum tampil")
	cook.close_modal()
	_check(not cook.is_open() and not paused, "CookingMenu.close_modal() menutup dan melepas pause")

	gs.homestead_upgrades.append(&"kitchen")
	EventsBus.ref.cooking_requested.emit("ui_cook_home_title")
	_check(cook.is_open() and cook._active_buff_label.text.contains("Dapur Rempah"), "Dengan upgrade kitchen, teks bonus Dapur Rempah tampil")
	cook.close_modal()

	# QuestOfferModal tetap terbuka normal saat bebas
	EventsBus.ref.quest_offer_requested.emit(&"sq_bandit_hutan", "Warga")
	_check(qoffer.is_open() and paused, "QuestOfferModal terbuka normal saat tidak ada penghalang")
	qoffer.close_modal()
	_check(not qoffer.is_open() and not paused, "QuestOfferModal.close_modal() menutup dengan bersih")

	root.remove_child(ui_layer)
	ui_layer.free()
	_check(CookingMenu.ref == null, "CookingMenu.ref bersih setelah keluar tree")
	paused = false
	gs.reset()


func _test_homestead_daily_gift_and_idle_process() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()

	# 1) Uji formula window harian tanpa tabrakan antar hari
	var w_d1_morn: int = HomesteadController.compute_care_pack_window(1, 7.0, 40.0)
	var w_d1_morn2: int = HomesteadController.compute_care_pack_window(1, 7.5, 80.0)
	var w_d2_morn: int = HomesteadController.compute_care_pack_window(2, 7.0, 90.0)
	var w_d1_eve: int = HomesteadController.compute_care_pack_window(1, 17.0, 40.0)
	_check(w_d1_morn == w_d1_morn2, "Window hari+blok+sesi yang sama identik")
	_check(w_d1_morn != w_d2_morn, "Hari 1 pagi vs Hari 2 pagi (<300 dtk) menghasilkan window berbeda")
	_check(w_d1_eve != w_d2_morn, "Hari 1 sore vs Hari 2 pagi tidak bertabrakan")

	# 2) Uji _process() mati saat 0 upgrade & aktif saat ada upgrade + pemberian hadiah harian lintas hari
	var hc: HomesteadController = HomesteadController.new()
	root.add_child(hc)
	_check(not hc.is_processing(), "HomesteadController menonaktifkan _process() saat 0 upgrade")

	gs.world_day = 1
	gs.world_hour = 7.0
	gs.play_time_sec = 40.0
	var before_cnt: int = int(gs.inventory.get(&"potion", 0))
	hc._try_grant_visitor_care_pack("lina", "npc_lina", &"potion")
	_check(int(gs.inventory.get(&"potion", 0)) == before_cnt + 1, "Hadiah tamu Hari 1 pagi diberikan")

	# Klaim ulang di Hari 1 pagi yang sama ditolak
	gs.play_time_sec = 80.0
	hc._try_grant_visitor_care_pack("lina", "npc_lina", &"potion")
	_check(int(gs.inventory.get(&"potion", 0)) == before_cnt + 1, "Klaim ganda pada Hari 1 pagi yang sama ditolak")

	# Tidur ke Hari 2 pagi (play_time_sec masih < 300 dtk) -> hadiah baru wajib diberikan!
	gs.world_day = 2
	gs.world_hour = 7.0
	gs.play_time_sec = 95.0
	hc._try_grant_visitor_care_pack("lina", "npc_lina", &"potion")
	_check(int(gs.inventory.get(&"potion", 0)) == before_cnt + 2, "Hadiah tamu Hari 2 pagi diberikan meski play_time_sec < 300 dtk")

	gs.homestead_upgrades.append(&"kitchen")
	hc._rebuild_homestead()
	_check(hc.is_processing(), "HomesteadController mengaktifkan _process() saat upgrade kitchen terpasang")

	root.remove_child(hc)
	hc.free()
	gs.reset()


func _test_minimap_input_guards_and_cache_reset() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()
	paused = false
	gs.current_map = "res://maps/village.tscn"
	gs.is_indoor = false
	gs.show_minimap = true

	var ui_layer: CanvasLayer = CanvasLayer.new()
	ui_layer.name = "TestMinimapUILayer"
	var hud_stub: Control = Control.new()
	hud_stub.name = "HUD"
	var minimap: MinimapHud = MinimapHud.new()
	hud_stub.add_child(minimap)
	var dlg: DialogueBox = DIALOGUE_SCENE.instantiate() as DialogueBox
	dlg.name = "DialogueBox"
	var ts: TitleScreen = TITLE_SCENE.instantiate() as TitleScreen
	ts.name = "TitleScreen"

	ui_layer.add_child(hud_stub)
	ui_layer.add_child(dlg)
	ui_layer.add_child(ts)
	root.add_child(ui_layer)

	# 1) KEY_N bekerja saat gameplay bebas
	root.push_input(_make_key_event(KEY_N))
	_check(not gs.show_minimap, "KEY_N menonaktifkan minimap saat gameplay bebas")
	root.push_input(_make_key_event(KEY_N))
	_check(gs.show_minimap, "KEY_N mengaktifkan kembali minimap saat gameplay bebas")

	# 2) KEY_N diblokir saat DialogueBox terbuka (meski paused=false)
	EventsBus.ref.dialogue_requested.emit(_make_dialogue(&"t_mm_dlg"))
	root.push_input(_make_key_event(KEY_N))
	_check(gs.show_minimap, "KEY_N diblokir saat DialogueBox terbuka")
	dlg._advance()
	dlg._advance()

	# 3) KEY_N diblokir saat TitleScreen terbuka
	ts.visible = true
	root.push_input(_make_key_event(KEY_N))
	_check(gs.show_minimap, "KEY_N diblokir saat TitleScreen terbuka")
	ts.visible = false

	# 4) map_changed menginvalidasi _cached_static_rid
	minimap._cached_static_rid = &"village"
	EventsBus.ref.map_changed.emit("res://maps/village.tscn", &"default")
	_check(minimap._cached_static_rid == &"", "map_changed mereset _cached_static_rid agar chunk baru disegarkan")

	root.remove_child(ui_layer)
	ui_layer.free()
	gs.reset()


func _test_debug_menu_shortcuts_mp_cap_and_gallery() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()
	paused = false

	var ui_layer: CanvasLayer = CanvasLayer.new()
	ui_layer.name = "TestDebugUILayer"
	var dbg: DebugMenu = DebugMenu.new()
	var ts: TitleScreen = TITLE_SCENE.instantiate() as TitleScreen
	ts.name = "TitleScreen"
	ui_layer.add_child(dbg)
	ui_layer.add_child(ts)
	root.add_child(ui_layer)

	# 1) KEY_TAB TIDAK membuka DebugMenu
	root.push_input(_make_key_event(KEY_TAB))
	_check(not dbg.visible, "KEY_TAB tidak lagi membuka DebugMenu")

	# 2) F3 diblokir saat TitleScreen terbuka
	ts.visible = true
	root.push_input(_make_key_event(KEY_F3))
	_check(not dbg.visible, "F3 diblokir saat TitleScreen terbuka")
	ts.visible = false

	# 3) F3 membuka dan Esc (pause) menutup DebugMenu
	root.push_input(_make_key_event(KEY_F3))
	_check(dbg.visible, "F3 membuka DebugMenu saat gameplay")
	root.push_input(_make_action_event(&"pause"))
	_check(not dbg.visible, "Esc menutup DebugMenu saat terbuka")

	# 4) Full Heal & God Mode mengisi sampai gs.total_max_mp() (bukan terpotong ke gs.max_mp)
	gs.homestead_upgrades.append(&"arcane_study")
	var expected_mp: int = gs.total_max_mp()
	_check(expected_mp > gs.max_mp, "Upgrade arcane_study menaikkan total_max_mp() di atas max_mp dasar")
	gs.mp = 1
	dbg._on_full_heal()
	_check(gs.mp == expected_mp, "DebugMenu._on_full_heal() mengisi MP sampai total_max_mp() (%d == %d)" % [gs.mp, expected_mp])

	gs.mp = 2
	dbg._god_mode = true
	dbg._process(0.016)
	_check(gs.mp == expected_mp, "DebugMenu God Mode mengisi MP sampai total_max_mp() (%d == %d)" % [gs.mp, expected_mp])
	dbg._god_mode = false

	# 5) EXTRA_MAPS memuat home_gallery.tscn
	var has_gallery: bool = false
	for entry: Array in DebugMenu.EXTRA_MAPS:
		if str(entry[1]) == "res://maps/interiors/home_gallery.tscn":
			has_gallery = true
			break
	_check(has_gallery, "DebugMenu.EXTRA_MAPS memuat home_gallery.tscn")

	root.remove_child(ui_layer)
	ui_layer.free()
	gs.reset()

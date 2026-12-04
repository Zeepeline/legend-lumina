extends SceneTree
## Suite pengujian otomatis headless untuk UI TitleScreen (Task UI-5):
## 1) BannerPlank memakai PlankPanel gelap kontras tinggi & anti-overflow 480x270 (MainPanel & SlotsPanel)
## 2) Helper murni format_playtime(), format_slot_header(), format_slot_details(), format_continue_subtext()
## 3) JourneyPill tampil/sembunyi sesuai simpanan, alpha potret kartu slot terisi/kosong
## 4) Sorotan konfirmasi 2-klik (Delete/Overwrite), ui_cancel kembali ke MainPanel, close_title hemat CPU, & bebas glyph terlarang

const TEST_DIR: String = "user://test_ui_title_saves"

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
		print_rich("[color=red]UI_TITLE FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await process_frame

	_test_pure_helpers()
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	_assert(gs != null and sv != null, "Autoload GameStateStore & SaveService tersedia")
	if gs != null and sv != null:
		await _test_layout_slots_and_lifecycle(gs, sv)

	_clean_dir(TEST_DIR)
	paused = false
	print_rich("[color=cyan]TEST_UI_TITLE: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_pure_helpers() -> void:
	_assert(TitleScreen.format_playtime(0.0) == "<1m", "format_playtime(0) == '<1m'")
	_assert(TitleScreen.format_playtime(45.0) == "<1m", "format_playtime(45) == '<1m'")
	_assert(TitleScreen.format_playtime(60.0) == "1m", "format_playtime(60) == '1m'")
	_assert(TitleScreen.format_playtime(840.0) == "14m", "format_playtime(840) == '14m'")
	_assert(TitleScreen.format_playtime(3660.0) == "1j 01m", "format_playtime(3660) == '1j 01m'")

	var empty_h: String = TitleScreen.format_slot_header(3, {"exists": false})
	_assert(empty_h.contains("Slot 3") and empty_h.contains(TranslationServer.translate("ui_slot_empty")), "format_slot_header kosong (%s)" % empty_h)

	var bak_h: String = TitleScreen.format_slot_header(2, {
		"exists": true,
		"player_name": "Arka",
		"level": 9,
		"from_backup": true,
	})
	_assert(bak_h == "Slot 2 · Arka · Lv.9 [Cadangan]", "format_slot_header cadangan (%s)" % bak_h)

	var det: String = TitleScreen.format_slot_details({
		"exists": true,
		"location_name": "Puncak Beku",
		"world_day": 4,
		"world_hour": 14.5,
		"gold": 310,
		"play_time_sec": 840.0,
	})
	_assert(det == "Puncak Beku · H4 14:30 · 310G · 14m", "format_slot_details sesuai (%s)" % det)

	var sub: String = TitleScreen.format_continue_subtext(1, {
		"exists": true,
		"location_name": "Desa Lumina",
		"world_day": 2,
		"world_hour": 9.0,
	})
	_assert(sub == "Slot 1 · Desa Lumina · H2 09:00", "format_continue_subtext sesuai (%s)" % sub)


func _test_layout_slots_and_lifecycle(gs: GameStateStore, sv: SaveService) -> void:
	_clean_dir(TEST_DIR)
	DirAccess.make_dir_recursive_absolute(TEST_DIR)

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(vp)

	var ts_path: String = "res://ui/title_screen.tscn"
	var ts_ps: PackedScene = ResourceLoader.load(ts_path) as PackedScene
	_assert(ts_ps != null, "title_screen.tscn termuat")
	if ts_ps == null:
		vp.queue_free()
		return

	var ts: TitleScreen = ts_ps.instantiate() as TitleScreen
	ts.save_dir_override = TEST_DIR
	vp.add_child(ts)
	await process_frame

	_assert(ts.banner_plank.theme_type_variation == &"PlankPanel", "BannerPlank memakai PlankPanel gelap kontras tinggi")

	# Kasus 1: Kosong -> JourneyPill tersembunyi
	ts.open_title()
	await process_frame
	_assert(ts.is_open() and not ts.journey_pill.visible and ts.continue_btn.disabled, "JourneyPill & Lanjutkan nonaktif saat tanpa simpanan")

	# Siapkan Slot 1 normal & Slot 2 cadangan (korupsi primer + .bak valid)
	gs.reset()
	gs.level = 6
	gs.gold = 250
	gs.world_day = 3
	gs.world_hour = 11.25
	gs.current_map = "res://maps/snow.tscn"
	sv.save_slot(1, TEST_DIR)

	gs.level = 11
	gs.gold = 777
	gs.world_day = 8
	gs.current_map = "res://maps/crystal_temple.tscn"
	sv.save_slot(2, TEST_DIR)
	var bak_ok: bool = DirAccess.copy_absolute("%s/slot_2.json" % TEST_DIR, "%s/slot_2.json.bak" % TEST_DIR) == OK
	_assert(bak_ok, "Berhasil menyiapkan cadangan slot 2")
	var f_bad: FileAccess = FileAccess.open("%s/slot_2.json" % TEST_DIR, FileAccess.WRITE)
	if f_bad != null:
		f_bad.store_string("{corrupt")
		f_bad.close()

	# Kasus 2: MainPanel dengan simpanan aktif
	ts._show_main()
	await process_frame
	_assert(ts.journey_pill.visible and not ts.continue_btn.disabled, "JourneyPill tampil saat ada simpanan aktif")
	var vbox: Control = ts.get_node("Center/VBox") as Control
	var min_main: Vector2 = vbox.get_combined_minimum_size()
	_assert(min_main.x <= 440.0 and min_main.y <= 254.0, "MainPanel + BannerPlank pas di 480x270 (%s)" % str(min_main))

	# Kasus 3: SlotsPanel manage -> 3 slot, alpha potret, konfirmasi DeleteBtn_1 warna peringatan
	ts._show_slots("manage")
	await process_frame
	_assert(ts.slots_box.get_child_count() == 3, "SlotsPanel menampilkan tepat 3 kartu slot")
	var min_slots: Vector2 = vbox.get_combined_minimum_size()
	_assert(min_slots.x <= 440.0 and min_slots.y <= 254.0, "SlotsPanel (3 slot penuh + cadangan) + BannerPlank pas di 480x270 (%s)" % str(min_slots))

	var p1: TextureRect = ts.slots_box.find_child("Portrait_1", true, false) as TextureRect
	var p3: TextureRect = ts.slots_box.find_child("Portrait_3", true, false) as TextureRect
	_assert(p1 != null and is_equal_approx(p1.modulate.a, 1.0), "Potret slot terisi alpha == 1.0")
	_assert(p3 != null and p3.modulate.a < 0.5, "Potret slot kosong redup alpha < 0.5")

	var del1: Button = ts.slots_box.find_child("DeleteBtn_1", true, false) as Button
	_assert(del1 != null, "DeleteBtn_1 ditemukan")
	if del1 != null:
		del1.pressed.emit()
		var del1_c: Button = ts.slots_box.find_child("DeleteBtn_1", true, false) as Button
		_assert(del1_c != null and del1_c.text == "Yakin?", "Klik Hapus ke-1 mengubah teks menjadi 'Yakin?'")
		_assert(del1_c != null and del1_c.get_theme_color("font_color").is_equal_approx(TitleScreen.COL_WARN_CONFIRM), "Tombol konfirmasi 'Yakin?' menyorot warna peringatan")

	# Kasus 4: ui_cancel kembali dari SlotsPanel ke MainPanel
	var ev_cancel: InputEventAction = InputEventAction.new()
	ev_cancel.action = &"ui_cancel"
	ev_cancel.pressed = true
	vp.push_input(ev_cancel)
	await process_frame
	_assert(ts.main_panel.visible and not ts.slots_panel.visible, "ui_cancel mengembalikan SlotsPanel ke MainPanel")

	# Kasus 5: Mode new -> OverwriteBtn_2 sorotan konfirmasi 2-klik
	ts._show_slots("new")
	await process_frame
	var ow2: Button = ts.slots_box.find_child("OverwriteBtn_2", true, false) as Button
	_assert(ow2 != null, "OverwriteBtn_2 ditemukan pada slot terisi")
	if ow2 != null:
		ow2.pressed.emit()
		var ow2_c: Button = ts.slots_box.find_child("OverwriteBtn_2", true, false) as Button
		_assert(ow2_c != null and ow2_c.text == "Yakin Timpa?", "Klik Timpa ke-1 menjadi 'Yakin Timpa?'")
		_assert(ow2_c != null and ow2_c.get_theme_color("font_color").is_equal_approx(TitleScreen.COL_WARN_CONFIRM), "Tombol 'Yakin Timpa?' menyorot warna peringatan")

	_assert(_has_no_forbidden_glyphs(ts), "Tidak ada glyph terlarang di seluruh TitleScreen")

	ts.close_title()
	_assert(not ts.is_open() and not ts.is_processing(), "close_title() menutup & mematikan _process agar hemat CPU")

	vp.queue_free()
	await process_frame


func _has_no_forbidden_glyphs(root_n: Node) -> bool:
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is Label or cur is Button:
			var txt: String = (cur as Label).text if cur is Label else (cur as Button).text
			if txt.contains("\u2605") or txt.contains("\u2606") or txt.contains("\u2013"):
				return false
		for ch: Node in cur.get_children():
			stack.append(ch)
	return true


func _clean_dir(dir_path: String) -> void:
	if not DirAccess.dir_exists_absolute(dir_path):
		return
	for fn: String in DirAccess.get_files_at(dir_path):
		DirAccess.remove_absolute("%s/%s" % [dir_path, fn])
	DirAccess.remove_absolute(dir_path)

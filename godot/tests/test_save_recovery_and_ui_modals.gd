extends SceneTree
## Tes regresi & verifikasi Next Task #2:
## 1) SaveService: pemulihan otomatis .bak saat slot korup/hilang, proteksi .bak, null-safety, & map_display_name
## 2) TitleScreen: blokir semua action gameplay aktual + KEY_N, dan konfirmasi 2-klik Hapus/Timpa
## 3) Modal/PauseMenu/DialogueBox: urutan main.tscn anti tumpang-tindih, anti unpause ganda, & DialogueBox hemat proses
## 4) WorldMapMenu & WorldMapCanvas: sinkronisasi misi aktif dengan gs.accepted_quests

const TITLE_SCENE: PackedScene = preload("res://ui/title_screen.tscn")
const DIALOGUE_SCENE: PackedScene = preload("res://systems/dialogue/dialogue_box.tscn")
const INV_SCENE: PackedScene = preload("res://ui/inventory_menu.tscn")
const SHOP_SCENE: PackedScene = preload("res://ui/shop_menu.tscn")
const WMAP_SCENE: PackedScene = preload("res://ui/world_map.tscn")
const JRN_SCENE: PackedScene = preload("res://ui/journal_menu.tscn")
const PAUSE_SCENE: PackedScene = preload("res://ui/pause_menu.tscn")

const TEST_SAVE_DIR: String = "user://test_saves_nt2_recovery"
const TEST_TITLE_DIR: String = "user://test_saves_nt2_title"

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	_test_save_backup_recovery_and_safety()
	_test_title_screen_input_blocking_and_confirm()
	_test_modal_pause_dialogue_overlap()
	_test_world_map_accepted_quest_sync()

	print_rich("[b]=== test_save_recovery_and_ui_modals: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _clean_dir(save_dir: String) -> void:
	var sv: SaveService = SaveService.ref
	if sv == null:
		return
	for s: int in [1, 2, 3]:
		sv.delete_slot(s, save_dir)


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


func _find_button_named(node: Node, target_name: String) -> Button:
	if node is Button and String(node.name) == target_name:
		return node as Button
	for ch: Node in node.get_children():
		var found: Button = _find_button_named(ch, target_name)
		if found != null:
			return found
	return null


func _test_save_backup_recovery_and_safety() -> void:
	var sv: SaveService = SaveService.ref
	var gs: GameStateStore = GameStateStore.ref
	_check(sv != null and gs != null, "Autoload SaveService & GameStateStore tersedia")
	if sv == null or gs == null:
		return

	_clean_dir(TEST_SAVE_DIR)
	gs.reset()
	gs.player_name = "ArkaBak"
	gs.level = 6
	gs.gold = 250
	gs.story_stage = 4
	gs.current_map = "res://maps/snow.tscn"
	_check(sv.save_slot(1, TEST_SAVE_DIR), "Save awal slot 1 berhasil")

	# Simpan kedua agar slot_1.json.bak berisi state ArkaBak (Lv.6, stage 4)
	gs.player_name = "ArkaLatest"
	gs.level = 9
	gs.gold = 777
	gs.story_stage = 5
	gs.current_map = "res://maps/kpasar.tscn"
	_check(sv.save_slot(1, TEST_SAVE_DIR), "Save kedua slot 1 menghasilkan .bak")
	var p1: String = "%s/slot_1.json" % TEST_SAVE_DIR
	var b1: String = "%s.bak" % p1
	_check(FileAccess.file_exists(b1), "Berkas slot_1.json.bak terbentuk")

	# 1) Rusakkan slot_1.json -> has_slot, get_slot_summary, dan load_slot wajib pulih dari .bak
	var cf: FileAccess = FileAccess.open(p1, FileAccess.WRITE)
	cf.store_string("{corrupted_json!!!")
	cf.close()

	_check(sv.has_slot(1, TEST_SAVE_DIR), "has_slot mengenali .bak valid saat berkas utama korup")
	var sum_bak: Dictionary = sv.get_slot_summary(1, TEST_SAVE_DIR)
	_check(bool(sum_bak.get("exists", false)), "get_slot_summary menandai exists=true dari .bak")
	_check(bool(sum_bak.get("from_backup", false)), "get_slot_summary menandai from_backup=true")
	_check(int(sum_bak.get("level", 0)) == 6 and int(sum_bak.get("story_stage", -1)) == 4, "get_slot_summary membaca level & story_stage dari .bak")

	gs.reset()
	_check(sv.load_slot(1, TEST_SAVE_DIR), "load_slot memulihkan data dari .bak")
	_check(sv.last_load_recovered_from_backup, "last_load_recovered_from_backup bernilai true setelah pulih")
	_check(gs.player_name == "ArkaBak" and gs.level == 6 and gs.gold == 250 and gs.story_stage == 4, "State pulih persis dari .bak")

	# Setelah pulih, berkas utama slot_1.json telah diperbaiki atomik
	var sum_fixed: Dictionary = sv.get_slot_summary(1, TEST_SAVE_DIR)
	_check(bool(sum_fixed.get("exists", false)) and not bool(sum_fixed.get("from_backup", true)), "Berkas utama terpulihkan sehingga from_backup kembali false")
	_check(sv.load_slot(1, TEST_SAVE_DIR) and not sv.last_load_recovered_from_backup, "Load berikutnya membaca berkas utama sehat (from_backup=false)")

	# 2) Hapus berkas utama (hanya .bak tersisa) -> tetap pulih
	DirAccess.remove_absolute(p1)
	_check(not FileAccess.file_exists(p1) and FileAccess.file_exists(b1), "Hanya .bak tersisa di disk")
	_check(sv.has_slot(1, TEST_SAVE_DIR), "has_slot true saat hanya .bak tersisa")
	gs.reset()
	_check(sv.load_slot(1, TEST_SAVE_DIR) and sv.last_load_recovered_from_backup and gs.level == 6, "load_slot pulih saat berkas utama hilang")
	_check(FileAccess.file_exists(p1), "Berkas utama dibuat ulang setelah pulih dari .bak")

	# 3) Proteksi .bak dari racun berkas korup saat save_slot
	var cf2: FileAccess = FileAccess.open(p1, FileAccess.WRITE)
	cf2.store_string("not-json-at-all")
	cf2.close()
	gs.level = 12
	_check(sv.save_slot(1, TEST_SAVE_DIR), "save_slot sukses menimpa berkas utama korup")
	var bak_raw: String = FileAccess.get_file_as_string(b1)
	var bak_parsed: Variant = JSON.parse_string(bak_raw)
	_check(bak_parsed is Dictionary, "save_slot TIDAK menimpa .bak sehat dengan berkas utama korup")

	# 4) Berkas korup tanpa .bak -> tetap gagal aman (kompatibel run_tests.gd:205)
	var p2: String = "%s/slot_2.json" % TEST_SAVE_DIR
	var cf3: FileAccess = FileAccess.open(p2, FileAccess.WRITE)
	cf3.store_string("{broken")
	cf3.close()
	_check(not sv.has_slot(2, TEST_SAVE_DIR), "Slot korup tanpa .bak melaporkan has_slot=false")
	_check(not bool(sv.get_slot_summary(2, TEST_SAVE_DIR).get("exists", true)), "Slot korup tanpa .bak melaporkan summary exists=false")
	_check(not sv.load_slot(2, TEST_SAVE_DIR) and not sv.last_load_recovered_from_backup, "Slot korup tanpa .bak gagal aman")

	# 5) Fallback map_display_name ke WorldLayout
	_check(SaveService.map_display_name("res://maps/cave.tscn") == "Gua Batu", "map_display_name mengenali Gua Batu")
	_check(SaveService.map_display_name("res://maps/snow.tscn") == "Puncak Beku", "map_display_name mengenali Puncak Beku")
	_check(SaveService.map_display_name("res://maps/custom_ruin_hall.tscn") == "Custom Ruin Hall", "map_display_name fallback bersih untuk nama asing")

	# 6) Null-safety saat GameStateStore.ref == null
	var saved_gs_ref: GameStateStore = GameStateStore.ref
	GameStateStore.ref = null
	_check(not sv.save_slot(3, TEST_SAVE_DIR), "save_slot aman saat GameStateStore.ref == null")
	_check(not sv.load_slot(1, TEST_SAVE_DIR), "load_slot aman saat GameStateStore.ref == null")
	GameStateStore.ref = saved_gs_ref

	_clean_dir(TEST_SAVE_DIR)
	gs.reset()


func _test_title_screen_input_blocking_and_confirm() -> void:
	var sv: SaveService = SaveService.ref
	var gs: GameStateStore = GameStateStore.ref
	if sv == null or gs == null:
		return

	_clean_dir(TEST_TITLE_DIR)
	gs.reset()
	gs.player_name = "ArkaS1"
	gs.level = 5
	gs.gold = 111
	sv.save_slot(1, TEST_TITLE_DIR)
	gs.player_name = "ArkaS2"
	gs.level = 8
	gs.gold = 444
	sv.save_slot(2, TEST_TITLE_DIR)
	gs.reset()

	# Susun UILayer mini sesuai urutan main.tscn (bawah = diproses dulu)
	var ui_layer: CanvasLayer = CanvasLayer.new()
	ui_layer.name = "TestTitleUILayer"
	var inv: InventoryMenu = INV_SCENE.instantiate() as InventoryMenu
	inv.name = "InventoryMenu"
	var wmap: WorldMapMenu = WMAP_SCENE.instantiate() as WorldMapMenu
	wmap.name = "WorldMapMenu"
	var jrn: JournalMenu = JRN_SCENE.instantiate() as JournalMenu
	jrn.name = "JournalMenu"
	var pause_m: PauseMenu = PAUSE_SCENE.instantiate() as PauseMenu
	pause_m.name = "PauseMenu"
	var minimap: MinimapHud = MinimapHud.new()
	var ts: TitleScreen = TITLE_SCENE.instantiate() as TitleScreen
	ts.name = "TitleScreen"
	ts.save_dir_override = TEST_TITLE_DIR

	ui_layer.add_child(minimap)
	ui_layer.add_child(inv)
	ui_layer.add_child(wmap)
	ui_layer.add_child(jrn)
	ui_layer.add_child(pause_m)
	ui_layer.add_child(ts)
	root.add_child(ui_layer)

	ts.open_title()
	_check(ts.is_open(), "TitleScreen terbuka")

	# Cek blokir semua action gameplay aktual + KEY_N
	for req_act: StringName in [&"inventory", &"journal", &"world_map", &"attack", &"roll", &"skill", &"cycle_skill", &"interact", &"heal"]:
		_check(TitleScreen.BLOCKED_GAMEPLAY_ACTIONS.has(req_act), "TitleScreen memblokir aksi '%s'" % String(req_act))
		_check(InputMap.has_action(req_act), "InputMap memiliki aksi '%s'" % String(req_act))

	var minimap_before: bool = gs.show_minimap
	for act_ev: StringName in [&"world_map", &"inventory", &"journal", &"skill", &"heal", &"cycle_skill", &"pause"]:
		root.push_input(_make_action_event(act_ev))
	root.push_input(_make_key_event(KEY_N))

	_check(not inv.visible, "TitleScreen mencegah InventoryMenu terbuka")
	_check(not wmap.visible, "TitleScreen mencegah WorldMapMenu terbuka (world_map)")
	_check(not jrn.visible, "TitleScreen mencegah JournalMenu terbuka")
	_check(not pause_m.visible, "TitleScreen mencegah PauseMenu terbuka")
	_check(gs.show_minimap == minimap_before, "TitleScreen memblokir KEY_N agar MinimapHud tidak toggle")

	# Uji konfirmasi 2-klik Hapus (mode manage)
	ts._show_slots("manage")
	_check(ts.slots_box.get_child_count() == 3, "TitleScreen mode manage memiliki tepat 3 kartu slot")
	var del1: Button = _find_button_named(ts.slots_box, "DeleteBtn_1")
	_check(del1 != null, "Tombol DeleteBtn_1 ditemukan")
	if del1 != null:
		del1.pressed.emit()
		_check(sv.has_slot(1, TEST_TITLE_DIR), "Klik Hapus ke-1 TIDAK langsung menghapus slot 1")
		_check(ts.slots_box.get_child_count() == 3, "Jumlah kartu slot tetap 3 setelah klik Hapus ke-1")
		var del1_confirm: Button = _find_button_named(ts.slots_box, "DeleteBtn_1")
		_check(del1_confirm != null and del1_confirm.text == "Yakin?", "Klik Hapus ke-1 mengubah teks menjadi 'Yakin?'")
		if del1_confirm != null:
			del1_confirm.pressed.emit()
			_check(not sv.has_slot(1, TEST_TITLE_DIR), "Klik Hapus ke-2 mengeksekusi penghapusan slot 1")
			_check(ts.slots_box.get_child_count() == 3, "Jumlah kartu slot tetap 3 setelah hapus")

	# Uji konfirmasi 2-klik Timpa (mode new) & reset saat kembali ke menu utama
	ts._show_slots("new")
	_check(ts.slots_box.get_child_count() == 3, "TitleScreen mode new memiliki tepat 3 kartu slot")
	var ow2: Button = _find_button_named(ts.slots_box, "OverwriteBtn_2")
	_check(ow2 != null, "Tombol OverwriteBtn_2 ditemukan untuk slot terisi")
	if ow2 != null:
		ow2.pressed.emit()
		var sum_after_1: Dictionary = sv.get_slot_summary(2, TEST_TITLE_DIR)
		_check(int(sum_after_1.get("level", 0)) == 8 and ts.visible, "Klik Timpa ke-1 TIDAK menimpa slot 2")
		var ow2_confirm: Button = _find_button_named(ts.slots_box, "OverwriteBtn_2")
		_check(ow2_confirm != null and ow2_confirm.text == "Yakin Timpa?", "Klik Timpa ke-1 mengubah teks menjadi 'Yakin Timpa?'")
		# Kembali ke menu utama harus mereset state konfirmasi
		ts._show_main()
		ts._show_slots("new")
		var ow2_reset: Button = _find_button_named(ts.slots_box, "OverwriteBtn_2")
		_check(ow2_reset != null and ow2_reset.text != "Yakin Timpa?", "Kembali ke menu utama mereset konfirmasi Timpa")
		if ow2_reset != null:
			ow2_reset.pressed.emit()
			var ow2_go: Button = _find_button_named(ts.slots_box, "OverwriteBtn_2")
			if ow2_go != null:
				ow2_go.pressed.emit()
				var sum_after_2: Dictionary = sv.get_slot_summary(2, TEST_TITLE_DIR)
				_check(int(sum_after_2.get("level", 0)) == 1 and not ts.visible, "Klik Timpa ke-2 menimpa slot 2 & menutup TitleScreen")

	ts.close_title()
	root.remove_child(ui_layer)
	ui_layer.free()
	paused = false
	_clean_dir(TEST_TITLE_DIR)
	gs.reset()


func _test_modal_pause_dialogue_overlap() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()
	paused = false

	# Susun urutan anak UILayer PERSIS seperti main.tscn:
	# DialogueBox -> InventoryMenu -> ShopMenu -> WorldMapMenu -> JournalMenu -> PauseMenu
	var ui_layer: CanvasLayer = CanvasLayer.new()
	ui_layer.name = "TestModalUILayer"
	var dlg: DialogueBox = DIALOGUE_SCENE.instantiate() as DialogueBox
	dlg.name = "DialogueBox"
	var inv: InventoryMenu = INV_SCENE.instantiate() as InventoryMenu
	inv.name = "InventoryMenu"
	var shop: ShopMenu = SHOP_SCENE.instantiate() as ShopMenu
	shop.name = "ShopMenu"
	var wmap: WorldMapMenu = WMAP_SCENE.instantiate() as WorldMapMenu
	wmap.name = "WorldMapMenu"
	var jrn: JournalMenu = JRN_SCENE.instantiate() as JournalMenu
	jrn.name = "JournalMenu"
	var pause_m: PauseMenu = PAUSE_SCENE.instantiate() as PauseMenu
	pause_m.name = "PauseMenu"

	ui_layer.add_child(dlg)
	ui_layer.add_child(inv)
	ui_layer.add_child(shop)
	ui_layer.add_child(wmap)
	ui_layer.add_child(jrn)
	ui_layer.add_child(pause_m)
	root.add_child(ui_layer)

	# 1) DialogueBox.ref terdaftar dan tidak memproses saat tertutup
	_check(DialogueBox.ref == dlg, "DialogueBox.ref menunjuk ke instance aktif")
	_check(not dlg.is_open() and not dlg.is_processing(), "DialogueBox tidak memproses saat tertutup")

	# 2) Esc saat masing-masing modal terbuka menutup modal TANPA membuka PauseMenu
	inv._open()
	_check(inv.visible and paused, "InventoryMenu terbuka & pause=true")
	root.push_input(_make_action_event(&"pause"))
	_check(not inv.visible and not pause_m.visible and not paused, "Esc saat InventoryMenu menutup Tas tanpa menumpuk PauseMenu")

	jrn._open()
	_check(jrn.visible and paused, "JournalMenu terbuka & pause=true")
	root.push_input(_make_action_event(&"pause"))
	_check(not jrn.visible and not pause_m.visible and not paused, "Esc saat JournalMenu menutup Jurnal tanpa menumpuk PauseMenu")

	wmap._open()
	_check(wmap.visible and paused, "WorldMapMenu terbuka & pause=true")
	root.push_input(_make_action_event(&"pause"))
	_check(not wmap.visible and not pause_m.visible and not paused, "Esc saat WorldMapMenu menutup Peta tanpa menumpuk PauseMenu")

	shop._on_shop_requested(&"village_shop", "ui_shop_village", [&"potion"])
	_check(shop.visible and paused, "ShopMenu terbuka & pause=true")
	root.push_input(_make_action_event(&"pause"))
	_check(not shop.visible and not pause_m.visible and not paused, "Esc saat ShopMenu menutup Toko tanpa menumpuk PauseMenu")

	# 3) Guard unpause ganda pada _close()
	pause_m._open()
	_check(pause_m.visible and paused, "PauseMenu terbuka normal saat tidak ada modal lain")
	jrn._close()
	wmap._close()
	shop._close()
	_check(paused and pause_m.visible, "Memanggil _close() pada modal yang sudah tertutup TIDAK melepas pause")
	root.push_input(_make_action_event(&"pause"))
	_check(not pause_m.visible and not paused, "Esc menutup PauseMenu dengan bersih")

	# 4) Saat DialogueBox aktif, shortcut I/L/M/Esc tidak menumpuk modal maupun PauseMenu
	var dd: DialogueData = DialogueData.new()
	dd.id = &"test_modal_dlg"
	dd.speaker_key = "npc_elder"
	dd.line_keys = PackedStringArray(["ui_close"])
	EventsBus.ref.dialogue_requested.emit(dd)
	_check(dlg.is_open() and dlg.is_processing(), "DialogueBox terbuka & mulai memproses")

	for blocked_ev: StringName in [&"pause", &"inventory", &"journal", &"world_map"]:
		root.push_input(_make_action_event(blocked_ev))
	_check(not pause_m.visible, "Esc saat dialog tidak membuka PauseMenu")
	_check(not inv.visible, "I saat dialog tidak membuka InventoryMenu")
	_check(not jrn.visible, "L saat dialog tidak membuka JournalMenu")
	_check(not wmap.visible, "M saat dialog tidak membuka WorldMapMenu")

	# Selesaikan dialog (ketuk 1 = tampil penuh, ketuk 2 = tutup)
	dlg._advance()
	dlg._advance()
	_check(not dlg.is_open() and not dlg.is_processing(), "DialogueBox berhenti memproses setelah selesai")

	# 5) Esc saat tidak ada modal/dialog tetap membuka PauseMenu dengan normal
	root.push_input(_make_action_event(&"pause"))
	_check(pause_m.visible and paused, "Esc kembali membuka PauseMenu setelah dialog berakhir")
	pause_m._close()

	root.remove_child(ui_layer)
	ui_layer.free()
	_check(DialogueBox.ref == null, "DialogueBox.ref bersih setelah keluar tree")
	paused = false
	gs.reset()


func _test_world_map_accepted_quest_sync() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()
	gs.story_stage = 0
	# Tanpa accepted_quests, active_quest_for memilih q_forest_bandits (-> deepwood).
	# Setelah menerima sq_botol_danau (-> lake & river), WorldMapCanvas & WorldMapMenu wajib menyinkronkan ke river!
	gs.accept_quest(&"sq_botol_danau")

	var wmap: WorldMapMenu = WMAP_SCENE.instantiate() as WorldMapMenu
	root.add_child(wmap)

	var targets: Array[StringName] = wmap.map_canvas.get_active_quest_targets(gs)
	_check(targets.has(&"river") and not targets.has(&"deepwood"), "WorldMapCanvas menyorot wilayah misi yang diterima (river, bukan deepwood)")

	wmap._selected_id = &"river"
	wmap._refresh_footer()
	_check(wmap.info_label.text.contains("* Misi:"), "Footer WorldMapMenu menampilkan tag misi aktif pada wilayah target (river)")

	wmap._selected_id = &"deepwood"
	wmap._refresh_footer()
	_check(not wmap.info_label.text.contains("* Misi:"), "Footer WorldMapMenu tidak salah menandai wilayah misi lain (deepwood)")

	# Terima misi kedua -> footer menampilkan jumlah misi aktif
	gs.accept_quest(&"sq_ikan_pasar")
	wmap._selected_id = &"river"
	wmap._refresh_footer()
	_check(wmap.info_label.text.contains("(2 aktif)"), "Footer WorldMapMenu menampilkan jumlah misi aktif saat > 1 diterima")

	root.remove_child(wmap)
	wmap.free()
	paused = false
	gs.reset()

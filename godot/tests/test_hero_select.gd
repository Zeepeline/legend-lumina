extends SceneTree
## Tes E2E pemilihan 1 dari 6 karakter playable saat memulai game baru,
## integrasi Save v4, Player PixelKitRig, dan seluruh potret UI.

const TITLE_SCENE: PackedScene = preload("res://ui/title_screen.tscn")
const HUD_SCENE: PackedScene = preload("res://ui/hud.tscn")
const INV_SCENE: PackedScene = preload("res://ui/inventory_menu.tscn")
const PAUSE_SCENE: PackedScene = preload("res://ui/pause_menu.tscn")
const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")
const PIXEL_KIT_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")

const TEST_SAVE_DIR: String = "user://test_saves_hero_select"

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	TranslationServer.set_locale("id")
	_test_hero_presets_and_rigs()
	_test_save_load_preset_persistence()
	_test_title_screen_char_select_flow()
	_test_player_and_ui_portrait_sync()

	print_rich("[b]=== test_hero_select: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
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
	for s: int in range(1, SaveService.MAX_SLOTS + 1):
		sv.delete_slot(s, save_dir)


func _make_key_event(kc: Key) -> InputEventKey:
	var ev: InputEventKey = InputEventKey.new()
	ev.keycode = kc
	ev.physical_keycode = kc
	ev.pressed = true
	ev.echo = false
	return ev


func _make_action_event(action_name: StringName) -> InputEventAction:
	var ev: InputEventAction = InputEventAction.new()
	ev.action = action_name
	ev.pressed = true
	ev.strength = 1.0
	return ev


func _find_button_named(node: Node, target_name: String) -> Button:
	if node is Button and String(node.name) == target_name:
		return node as Button
	for ch: Node in node.get_children():
		var found: Button = _find_button_named(ch, target_name)
		if found != null:
			return found
	return null


func _test_hero_presets_and_rigs() -> void:
	_check(GameStateStore.HERO_PRESETS.size() == 6, "HERO_PRESETS berisi tepat 6 karakter playable")
	var expected_ids: Array[StringName] = [
		&"arka_asli",
		&"ksatria_perak",
		&"akademi_pangeran",
		&"penjelajah_wolf",
		&"beku_ronin",
		&"ksatria_helm",
	]
	var rig: PixelKitRig = PIXEL_KIT_SCENE.instantiate() as PixelKitRig
	root.add_child(rig)
	for i: int in expected_ids.size():
		var pid: StringName = expected_ids[i]
		_check(GameStateStore.is_valid_hero_preset(pid), "Preset '%s' valid" % String(pid))
		var skin_name: String = GameStateStore.get_hero_skin_for_preset(pid)
		var sheet_tex: Texture2D = GameStateStore.get_hero_sheet_for_skin(skin_name)
		_check(sheet_tex != null, "Sheet '%s' berhasil dimuat" % skin_name)
		rig.set_skin(skin_name)
		_check(rig._ready_ok, "PixelKitRig '%s' siap" % skin_name)
		for dir_name: String in PixelKitRig.DIRS:
			rig.face_dir(dir_name)
			for act_name: String in ["idle", "walk", "run", "jab", "cross", "uppercut", "kick", "chop", "windup"]:
				_check(rig.has_action(act_name), "%s mendukung aksi %s (%s)" % [skin_name, act_name, dir_name])
		var pr: Rect2 = PixelKitRig.get_skin_portrait_rect(skin_name)
		var ir: Rect2 = PixelKitRig.get_skin_idle_rect(skin_name)
		_check(pr.size == Vector2(22.0, 22.0), "%s portrait_rect berukuran 22x22" % skin_name)
		_check(ir.size.x >= 16.0 and ir.size.y >= 34.0, "%s idle_rect valid (%s)" % [skin_name, str(ir.size)])
		var pt_tex: Texture2D = DialogueBox.portrait_from_sheet(sheet_tex)
		_check(pt_tex is AtlasTexture and (pt_tex as AtlasTexture).region == pr, "%s didukung DialogueBox.portrait_from_sheet" % skin_name)
	root.remove_child(rig)
	rig.free()


func _test_save_load_preset_persistence() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	_check(gs != null and sv != null, "Autoload GameStateStore & SaveService aktif")
	if gs == null or sv == null:
		return

	_clean_dir(TEST_SAVE_DIR)
	gs.reset()
	_check(gs.hero_preset_id == &"arka_asli", "Default reset() menggunakan &" + "arka_asli")

	gs.set_hero_preset(&"akademi_pangeran")
	_check(gs.hero_preset_id == &"akademi_pangeran", "set_hero_preset mengubah preset")
	_check(gs.get_player_rig_skin() == "hero_academy_v7", "get_player_rig_skin() mengarah ke hero_academy_v7")
	_check(sv.save_slot(1, TEST_SAVE_DIR), "save_slot menyimpan hero_preset_id")

	var summ: Dictionary = sv.get_slot_summary(1, TEST_SAVE_DIR)
	_check(str(summ.get("hero_preset_id", "")) == "akademi_pangeran", "get_slot_summary mengembalikan hero_preset_id")

	gs.reset()
	_check(gs.hero_preset_id == &"arka_asli", "reset() mengembalikan default hero_preset_id")
	_check(sv.load_slot(1, TEST_SAVE_DIR), "load_slot memuat ulang slot 1")
	_check(gs.hero_preset_id == &"akademi_pangeran", "load_slot memulihkan hero_preset_id akademi_pangeran")

	# Save lama tanpa hero_preset_id -> fallback aman ke arka_asli
	var legacy_d: Dictionary = gs.to_dict()
	legacy_d.erase("hero_preset_id")
	gs.from_dict(legacy_d)
	_check(gs.hero_preset_id == &"arka_asli", "Save lama tanpa hero_preset_id fallback aman ke arka_asli")

	# Preset tidak dikenal -> fallback aman ke arka_asli
	gs.set_hero_preset(&"tidak_ada")
	_check(gs.hero_preset_id == &"arka_asli", "Preset asing fallback aman ke arka_asli")

	_clean_dir(TEST_SAVE_DIR)
	gs.reset()


func _test_title_screen_char_select_flow() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	if gs == null or sv == null:
		return

	_clean_dir(TEST_SAVE_DIR)
	gs.reset()

	var ts: TitleScreen = TITLE_SCENE.instantiate() as TitleScreen
	ts.save_dir_override = TEST_SAVE_DIR
	root.add_child(ts)
	ts.open_title()

	_check(ts.main_panel.visible and ts.banner_plank.visible, "Menu utama TitleScreen & BannerPlank tampil awal")
	_check(not ts.char_select_panel.visible, "CharSelectPanel tertutup di awal")

	# 1) Klik Petualangan Baru -> masuk CharSelectPanel
	ts.new_game_btn.pressed.emit()
	_check(ts.char_select_panel.visible, "NewGameBtn membuka CharSelectPanel")
	_check(ts.char_title.text == "Pilih Karakter", "Judul CharSelectPanel terterjemah ('Pilih Karakter', got '%s')" % ts.char_title.text)
	_check(ts.char_confirm_btn.text == "Pilih Slot", "Tombol konfirmasi terterjemah ('Pilih Slot', got '%s')" % ts.char_confirm_btn.text)
	_check(not ts.main_panel.visible and not ts.slots_panel.visible, "MainPanel & SlotsPanel tersembunyi saat pilih karakter")
	_check(not ts.banner_plank.visible, "BannerPlank disembunyikan agar kartu karakter lega di 480x270")
	var n_cards: int = GameStateStore.HERO_PRESETS.size()
	_check(ts.char_cards_box.get_child_count() == n_cards, "CharCardsBox berisi tepat %d kartu karakter" % n_cards)
	var row_min_w: float = ts.char_cards_box.get_combined_minimum_size().x
	_check(row_min_w <= ts.CHAR_ROW_INNER_W, "Baris %d kartu muat di panel 480px (min %.0f <= %.0f)" % [n_cards, row_min_w, ts.CHAR_ROW_INNER_W])

	# Pastikan tiap kartu memakai TEXTURE_FILTER_NEAREST dan skala 2.0x integer
	for i: int in range(n_cards):
		var sp_node: TextureRect = ts.char_cards_box.find_child("Sprite_%d" % i, true, false) as TextureRect
		_check(sp_node != null and sp_node.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "Kartu %d pakai Nearest filter" % i)
		if sp_node != null and sp_node.texture is AtlasTexture:
			var reg: Rect2 = (sp_node.texture as AtlasTexture).region
			_check(sp_node.custom_minimum_size.is_equal_approx(reg.size * 2.0), "Kartu %d skala tepat 2.0x integer" % i)

	# 2) Uji navigasi keyboard D/A + wrap-around
	_check(ts._selected_hero_preset == &"arka_asli", "Pilihan awal adalah Arka Asli")
	ts._unhandled_input(_make_key_event(KEY_D))
	_check(ts._selected_hero_preset == &"ksatria_perak", "KEY_D memilih Ksatria Perak")
	ts._unhandled_input(_make_key_event(KEY_D))
	_check(ts._selected_hero_preset == &"akademi_pangeran", "KEY_D memilih Akademi Pangeran")
	ts._unhandled_input(_make_key_event(KEY_A))
	_check(ts._selected_hero_preset == &"ksatria_perak", "KEY_A kembali ke Ksatria Perak")
	ts._unhandled_input(_make_key_event(KEY_LEFT))
	_check(ts._selected_hero_preset == &"arka_asli", "KEY_LEFT kembali ke Arka Asli")
	ts._unhandled_input(_make_key_event(KEY_LEFT))
	_check(ts._selected_hero_preset == &"ksatria_helm", "KEY_LEFT melingkar ke Ksatria Helm (kartu terakhir)")
	ts._unhandled_input(_make_key_event(KEY_LEFT))
	_check(ts._selected_hero_preset == &"beku_ronin", "KEY_LEFT berikutnya memilih Beku Ronin")
	_check(ts.char_selected_name.text == "Beku Ronin", "Label nama menampilkan 'Beku Ronin'")

	# 3) Konfirmasi -> SlotsPanel mode new + kembali ke CharSelect via Esc
	ts.char_confirm_btn.pressed.emit()
	_check(ts.slots_panel.visible and not ts.char_select_panel.visible, "CharConfirmBtn membuka SlotsPanel")
	_check(ts.banner_plank.visible, "BannerPlank kembali tampil di SlotsPanel")
	_check(ts.slots_title.text.contains("Beku Ronin"), "Judul SlotsPanel menyebut 'Beku Ronin'")

	ts._unhandled_input(_make_action_event(&"ui_cancel"))
	_check(ts.char_select_panel.visible and ts._selected_hero_preset == &"beku_ronin", "Esc dari SlotsPanel kembali ke CharSelectPanel & menjaga pilihan Beku Ronin")

	# Lanjut lagi -> mulai di slot 1
	ts.char_confirm_btn.pressed.emit()
	var start1: Button = _find_button_named(ts.slots_box, "StartBtn_1")
	_check(start1 != null, "StartBtn_1 ditemukan")
	if start1 != null:
		start1.pressed.emit()
	_check(not ts.visible, "TitleScreen tertutup setelah memilih slot 1")
	_check(gs.hero_preset_id == &"beku_ronin", "GameStateStore menyimpan Beku Ronin pasca-mulai baru")
	_check(gs.get_player_rig_skin() == "hero_frost_v7", "Skin rig mengarah ke hero_frost_v7")
	var sum1: Dictionary = sv.get_slot_summary(1, TEST_SAVE_DIR)
	_check(str(sum1.get("hero_preset_id", "")) == "beku_ronin", "Slot 1 tersimpan di disk dengan Beku Ronin")

	# 4) Buka kembali TitleScreen -> JourneyPill & Kartu Slot menampilkan potret Beku Ronin
	ts.open_title()
	_check(ts.journey_pill.visible and ts.mini_face != null, "JourneyPill terbuka untuk slot 1")
	if ts.mini_face != null and ts.mini_face.texture is AtlasTexture:
		var mf_at: AtlasTexture = ts.mini_face.texture as AtlasTexture
		_check(mf_at.region == PixelKitRig.get_skin_portrait_rect("hero_frost_v7"), "JourneyPill MiniFace menampilkan region Beku Ronin")
		_check(mf_at.atlas.resource_path.contains("hero_frost_v7"), "JourneyPill MiniFace memuat sheet hero_frost_v7")

	# 5) Mode manage -> NewBtn_3 pada slot kosong -> langsung ke CharSelectPanel -> pilih Ksatria Perak -> mulai di slot 3
	ts._show_slots("manage")
	var port1: TextureRect = ts.slots_box.find_child("Portrait_1", true, false) as TextureRect
	_check(port1 != null and (port1.texture as AtlasTexture).atlas.resource_path.contains("hero_frost_v7"), "Kartu Slot 1 menampilkan potret Beku Ronin")
	var new3: Button = _find_button_named(ts.slots_box, "NewBtn_3")
	_check(new3 != null, "NewBtn_3 ditemukan untuk slot 3 kosong")
	if new3 != null:
		new3.pressed.emit()
	_check(ts.char_select_panel.visible and ts._pending_new_slot == 3, "NewBtn_3 membuka CharSelectPanel untuk slot 3")
	_check(ts.char_confirm_btn.text == "Mulai Petualangan", "Tombol konfirmasi slot langsung terterjemah ('Mulai Petualangan', got '%s')" % ts.char_confirm_btn.text)
	var card1: Button = _find_button_named(ts.char_cards_box, "CharCard_1")
	_check(card1 != null, "CharCard_1 (Ksatria Perak) ditemukan")
	if card1 != null:
		card1.pressed.emit()
	_check(ts._selected_hero_preset == &"ksatria_perak", "Klik CharCard_1 memilih Ksatria Perak")
	ts.char_confirm_btn.pressed.emit()
	_check(not ts.visible and gs.hero_preset_id == &"ksatria_perak", "Konfirmasi slot kosong 3 langsung mulai game sebagai Ksatria Perak")
	var sum3: Dictionary = sv.get_slot_summary(3, TEST_SAVE_DIR)
	_check(str(sum3.get("hero_preset_id", "")) == "ksatria_perak", "Slot 3 tersimpan di disk dengan Ksatria Perak")

	ts.close_title()
	root.remove_child(ts)
	ts.free()
	_clean_dir(TEST_SAVE_DIR)
	gs.reset()


func _test_player_and_ui_portrait_sync() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()
	gs.set_hero_preset(&"penjelajah_wolf")

	var player: Player = PLAYER_SCENE.instantiate() as Player
	var hud: HudOverlay = HUD_SCENE.instantiate() as HudOverlay
	var inv: InventoryMenu = INV_SCENE.instantiate() as InventoryMenu
	var pause_m: PauseMenu = PAUSE_SCENE.instantiate() as PauseMenu
	root.add_child(player)
	root.add_child(hud)
	root.add_child(inv)
	root.add_child(pause_m)

	_check(player._pixel_rig != null and player._pixel_rig.skin == "hero_ranger_v7", "Player spawn memakai skin hero_ranger_v7")
	var hud_at: AtlasTexture = hud.portrait_rect.texture as AtlasTexture
	_check(hud_at != null and hud_at.atlas.resource_path.contains("hero_ranger_v7") and hud_at.region == PixelKitRig.get_skin_portrait_rect("hero_ranger_v7"), "HUD portrait sinkron ke hero_ranger_v7")
	var inv_at: AtlasTexture = inv._fig_atlas
	_check(inv_at != null and inv_at.atlas.resource_path.contains("hero_ranger_v7") and inv_at.region == PixelKitRig.get_skin_idle_rect("hero_ranger_v7"), "InventoryMenu figur sinkron ke hero_ranger_v7")
	var pause_at: AtlasTexture = pause_m._portrait_atlas
	_check(pause_at != null and pause_at.atlas.resource_path.contains("hero_ranger_v7") and pause_at.region == PixelKitRig.get_skin_portrait_rect("hero_ranger_v7"), "PauseMenu portrait sinkron ke hero_ranger_v7")

	# Live switch via set_hero_preset -> sinyal skin_changed memperbarui Player & HUD
	gs.set_hero_preset(&"beku_ronin")
	_check(player._pixel_rig.skin == "hero_frost_v7", "Live skin_changed memperbarui Player ke hero_frost_v7")
	_check(hud_at.atlas.resource_path.contains("hero_frost_v7") and hud_at.region == PixelKitRig.get_skin_portrait_rect("hero_frost_v7"), "Live skin_changed memperbarui HUD portrait ke hero_frost_v7")

	for n: Node in [pause_m, inv, hud, player]:
		root.remove_child(n)
		n.free()
	paused = false
	gs.reset()

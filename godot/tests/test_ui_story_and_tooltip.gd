extends SceneTree
## Suite pengujian otomatis headless untuk Task UI-12:
## 1) FeatureTooltip: spanduk 216 px simetris anti-tabrakan HUD, COL_INK (0 #000000), format_status_color,
##    PixelTargetBracket 15 FPS & auto-sleep saat 0 target, update_action, complete_action headless, hide_tooltip.
## 2) StoryManager Modal Nama: kayu-perkamen bebas StyleBoxFlat biru-gelap, potret Arka ikut skin_id,
##    counter live, tombol Bawaan (Arka), LineEdit slot textures, tutup sinkron.
## 3) StoryManager Modal Pilihan: kayu-perkamen bebas StyleBoxFlat, kartu pertanyaan & opsi bernomor 1./2.,
##    tinggi >= 26 & root >= 364x148+, navigasi W/S & pintasan KEY_1/KEY_2, blokir pause/ui_cancel, letterbox hangat.
## 4) Kebersihan visual (0 glif terlarang, 0 #000000) & cleanup sinyal _exit_tree() pada EventsBus.ref.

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
		print_rich("[color=red]UI12 FAIL: %s[/color]" % msg)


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
		await _test_feature_tooltip()
		await _test_story_modals_and_cleanup(gs)

	paused = false
	print_rich("[color=cyan]TEST_UI_STORY_AND_TOOLTIP: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_feature_tooltip() -> void:
	var span: Vector2 = FeatureTooltip.panel_span_x(480.0)
	_assert(is_equal_approx(span.x, 132.0) and is_equal_approx(span.y, 348.0),
		"FeatureTooltip.panel_span_x(480) = (132, 348), didapat %s" % span)
	_assert(FeatureTooltip.format_status_color(false).is_equal_approx(FeatureTooltip.COL_GOLD_BRIGHT),
		"format_status_color(false) memakai COL_GOLD_BRIGHT")
	_assert(FeatureTooltip.format_status_color(true).is_equal_approx(FeatureTooltip.COL_DONE_BRIGHT),
		"format_status_color(true) memakai COL_DONE_BRIGHT")
	_assert(is_equal_approx(FeatureTooltip.REDRAW_STEP, 1.0 / 15.0),
		"FeatureTooltip.REDRAW_STEP diset ke 15 FPS")

	var mock_hud: Control = Control.new()
	mock_hud.name = "HUD"
	mock_hud.position = Vector2.ZERO
	mock_hud.size = Vector2(480.0, 270.0)
	var mock_stats: Control = Control.new()
	mock_stats.name = "StatsPanel"
	mock_stats.position = Vector2(4.0, 4.0)
	mock_stats.size = Vector2(98.0, 38.0)
	mock_hud.add_child(mock_stats)
	root.add_child(mock_hud)

	var ft: FeatureTooltip = FeatureTooltip.new()
	root.add_child(ft)
	await process_frame

	_assert(is_equal_approx(ft._panel.offset_left, -108.0) and is_equal_approx(ft._panel.offset_right, 108.0),
		"FeatureTooltip._panel simetris -108..+108 (216 px)")
	_assert(ft._panel.offset_top >= 26.0,
		"FeatureTooltip._panel offset_top >= 26.0 agar bebas tabrakan TopRightCapsule (got %.1f)" % ft._panel.offset_top)
	_assert(not ft._panel.has_theme_stylebox_override(&"panel"),
		"FeatureTooltip._panel memakai panel kayu default tema")

	var body_col: Color = ft._body_lbl.get_theme_color(&"font_color")
	_assert(body_col.is_equal_approx(FeatureTooltip.COL_INK),
		"FeatureTooltip._body_lbl memakai COL_INK maroon")
	_assert(not body_col.is_equal_approx(Color(0.0, 0.0, 0.0, 1.0)),
		"FeatureTooltip._body_lbl bebas hitam pekat #000000")

	ft.show_action("1. Gerakkan Tubuh", "Jalan di tepi sungai", [])
	_assert(ft.visible and ft._active, "show_action mengaktifkan FeatureTooltip")
	_assert(ft._highlights.is_empty(), "show_action([]) tidak membuat sorotan")
	_assert(not ft.is_processing(), "FeatureTooltip auto-sleep _process mati saat 0 highlight")
	_assert(ft._status_lbl.text == "Lakukan", "Status awal FeatureTooltip = 'Lakukan'")
	_assert(ft._status_lbl.get_theme_color(&"font_color").is_equal_approx(FeatureTooltip.COL_GOLD_BRIGHT),
		"Warna status aktif = COL_GOLD_BRIGHT")
	_assert(ft._icon_rect.texture == FeatureTooltip.IC_SCROLL, "Ikon aktif = IC_SCROLL")

	ft.update_action("Ambil buah liar (1/2)")
	_assert(ft._body_lbl.text == "Ambil buah liar (1/2)", "update_action memperbarui teks isi")

	ft.show_action("4. Menghindar!", "Tekan [Shift] untuk dash", ["StatsPanel"])
	_assert(ft._highlights.size() == 1, "show_action(['StatsPanel']) membuat 1 siku sorotan")
	if ft._highlights.size() == 1:
		var br: Control = ft._highlights[0]
		_assert(br is FeatureTooltip.PixelTargetBracket, "Sorotan memakai PixelTargetBracket (bukan ReferenceRect)")
		_assert(not (br is ReferenceRect), "Sorotan bukan ReferenceRect mentah")
	_assert(ft.is_processing(), "FeatureTooltip _process aktif (15 FPS) saat ada highlight")

	ft._highlights.clear()
	await process_frame
	_assert(not ft.is_processing(), "_process auto-sleep saat _highlights kosong")

	ft.show_action("4. Menghindar!", "Tekan [Shift] untuk dash", ["StatsPanel"])
	await ft.complete_action("SELESAI!")
	_assert(not ft.visible and not ft._active, "complete_action menyembunyikan tooltip di headless")
	_assert(ft._highlights.is_empty(), "complete_action membersihkan seluruh highlights")
	_assert(not ft.is_processing(), "complete_action mematikan _process")

	ft.show_action("Uji Tutup", "Isi uji", ["StatsPanel"])
	_assert(ft._highlights.size() == 1 and ft.is_processing(), "Tooltip kembali aktif sebelum hide_tooltip")
	ft.hide_tooltip()
	_assert(not ft.visible and ft._highlights.is_empty() and not ft.is_processing(),
		"hide_tooltip membersihkan highlights dan mematikan _process")

	_assert(_has_no_forbidden_glyphs(ft), "FeatureTooltip bersih dari glif terlarang")
	_assert(_has_no_pure_black(ft), "FeatureTooltip bersih dari warna #000000")

	root.remove_child(ft)
	ft.free()
	root.remove_child(mock_hud)
	mock_hud.free()


func _test_story_modals_and_cleanup(gs: GameStateStore) -> void:
	_assert(StoryManager.format_name_counter("Arka") == "4/16 huruf",
		"format_name_counter('Arka') = '4/16 huruf'")
	_assert(StoryManager.format_choice_label(0, "Uji") == "1. Uji",
		"format_choice_label(0, 'Uji') = '1. Uji'")

	var prev_ref: StoryManager = StoryManager.ref
	var conn_map_before: int = EventsBus.ref.map_changed.get_connections().size()
	var conn_enemy_before: int = EventsBus.ref.enemy_defeated.get_connections().size()

	var sm: StoryManager = StoryManager.new()
	root.add_child(sm)
	await process_frame

	_assert(EventsBus.ref.map_changed.get_connections().size() == conn_map_before + 1,
		"StoryManager menghubungkan EventsBus.map_changed saat _ready")
	_assert(EventsBus.ref.enemy_defeated.get_connections().size() == conn_enemy_before + 1,
		"StoryManager menghubungkan EventsBus.enemy_defeated saat _ready")

	# Letterbox hangat
	_assert(sm._bar_top.color.is_equal_approx(StoryManager.COL_BAR_WARM),
		"_bar_top memakai COL_BAR_WARM")
	_assert(sm._bar_bottom.color.is_equal_approx(StoryManager.COL_BAR_WARM),
		"_bar_bottom memakai COL_BAR_WARM")

	# Bebas StyleBoxFlat biru-gelap pada modal Nama & Pilihan
	var name_sb: StyleBox = sm._name_modal.get_theme_stylebox(&"panel") if sm._name_modal.has_theme_stylebox_override(&"panel") else null
	_assert(not (name_sb is StyleBoxFlat), "_name_modal bebas StyleBoxFlat override biru-gelap")
	var choice_sb: StyleBox = sm._choice_modal.get_theme_stylebox(&"panel") if sm._choice_modal.has_theme_stylebox_override(&"panel") else null
	_assert(not (choice_sb is StyleBoxFlat), "_choice_modal bebas StyleBoxFlat override biru-gelap")

	# --- Uji Modal Nama ---
	gs.skin_id = &"mc2_slave"
	sm.prepare_name_modal("Arka")
	_assert(sm.is_modal_open(), "prepare_name_modal membuka is_modal_open()")
	_assert(sm._name_overlay.visible and sm._name_modal.visible,
		"_name_overlay & _name_modal sinkron visible = true")
	_assert(sm._name_root.size.x >= 276.0 and sm._name_root.size.y >= 146.0,
		"Ukuran _name_root minimal 276x146")
	_assert(sm._name_portrait_atlas.atlas == StoryManager.UI_HERO_SLAVE,
		"Potret Nama memakai UI_HERO_SLAVE saat skin_id = mc2_slave")
	_assert(sm._name_portrait_atlas.region == PixelKitRig.get_skin_portrait_rect(StoryManager.MC_PIXEL_SKIN),
		"Region potret kepala Arka mengikuti PixelKitRig %s" % StoryManager.MC_PIXEL_SKIN)

	gs.skin_id = &"mc2"
	sm.prepare_name_modal("Surya")
	_assert(sm._name_portrait_atlas.atlas == StoryManager.UI_HERO_MC2,
		"Potret Nama berganti ke UI_HERO_MC2 saat skin_id = mc2")
	_assert(sm._name_count_lbl.text == "5/16 huruf",
		"Counter nama awalnya '5/16 huruf' untuk 'Surya'")

	sm._name_input.text = "LuminaHero"
	sm._name_input.text_changed.emit("LuminaHero")
	_assert(sm._name_count_lbl.text == "10/16 huruf",
		"Counter nama live update saat text_changed -> '10/16 huruf'")

	sm._name_default_btn.emit_signal(&"pressed")
	_assert(sm._name_input.text == "Arka", "Tombol Bawaan (Arka) mereset teks ke 'Arka'")
	_assert(sm._name_count_lbl.text == "4/16 huruf", "Tombol Bawaan mereset counter ke '4/16 huruf'")

	_assert(sm._name_input.get_theme_stylebox(&"normal") is StyleBoxTexture,
		"_name_input normal memakai StyleBoxTexture")
	_assert(sm._name_input.get_theme_stylebox(&"focus") is StyleBoxTexture,
		"_name_input focus memakai StyleBoxTexture")
	var input_col: Color = sm._name_input.get_theme_color(&"font_color")
	_assert(input_col.is_equal_approx(StoryManager.COL_MODAL_INK),
		"_name_input font_color = COL_MODAL_INK")

	_assert(_has_no_forbidden_glyphs(sm._name_overlay), "Modal Nama bebas glif terlarang")
	_assert(_has_no_pure_black(sm._name_overlay), "Modal Nama bebas warna #000000")

	sm._set_name_modal_open(false)
	_assert(not sm._name_overlay.visible and not sm._name_modal.visible and not sm.is_modal_open(),
		"_set_name_modal_open(false) menutup modal Nama")

	# --- Uji Modal Pilihan ---
	var bram_opts: Array[Dictionary] = [
		{"id": "confront", "label": "Desak langsung: Kenapa kau menyembunyikan kisah Selene & segel ini?"},
		{"id": "gentle", "label": "Tanya tenang: Aku tidak menyalahkanmu, tapi aku berhak tahu kebenarannya."},
	]
	sm.prepare_choice_modal("Bagaimana sikapmu menghadapi Tetua Bram?", bram_opts)
	await process_frame

	_assert(sm.is_modal_open() and sm._choice_overlay.visible and sm._choice_modal.visible,
		"prepare_choice_modal membuka modal Pilihan dengan sinkron")
	_assert(sm._choice_root.size.x >= 364.0 and sm._choice_root.size.y >= 148.0,
		"Ukuran _choice_root >= 364x148 (got %s)" % sm._choice_root.size)
	_assert(sm._choice_title_lbl.get_theme_color(&"font_color").is_equal_approx(StoryManager.COL_MODAL_INK),
		"_choice_title_lbl memakai tinta hangat kontras tinggi COL_MODAL_INK")
	_assert(sm._choice_buttons.size() == 2, "Modal Pilihan Bab 4 membuat 2 tombol opsi")
	if sm._choice_buttons.size() == 2:
		var b0: Button = sm._choice_buttons[0]
		var b1: Button = sm._choice_buttons[1]
		_assert(b0.text.begins_with("1. ") and b1.text.begins_with("2. "),
			"Tombol opsi diberi nomor 1. dan 2.")
		_assert(b0.custom_minimum_size.y >= 26.0 and b1.custom_minimum_size.y >= 26.0,
			"Tinggi minimum tombol pilihan >= 26 px")
		_assert(b0.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART and b1.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART,
			"Tombol opsi mengaktifkan AUTOWRAP_WORD_SMART")

	# Uji blokir pause/ui_cancel
	sm._unhandled_input(_make_action_event(&"ui_cancel"))
	_assert(root.is_input_handled(), "ui_cancel di-handle oleh StoryManager saat modal terbuka")
	_assert(sm.is_modal_open(), "ui_cancel tidak menutup modal cerita")
	sm._unhandled_input(_make_action_event(&"pause"))
	_assert(sm.is_modal_open(), "pause tidak menutup modal cerita")

	# Uji navigasi W/S & pintasan KEY_2
	_assert(sm._choice_focus_idx == 0, "Fokus awal pilihan = 0")
	sm._unhandled_input(_make_key_event(KEY_S))
	_assert(sm._choice_focus_idx == 1, "KEY_S memindah fokus ke indeks 1")
	sm._unhandled_input(_make_key_event(KEY_S))
	_assert(sm._choice_focus_idx == 0, "KEY_S melingkar kembali ke indeks 0")
	sm._unhandled_input(_make_key_event(KEY_W))
	_assert(sm._choice_focus_idx == 1, "KEY_W memindah fokus melingkar ke indeks 1")
	sm._unhandled_input(_make_key_event(KEY_2))
	_assert(sm._choice_confirmed and sm._choice_result == "gentle",
		"Pintasan KEY_2 memilih opsi ke-2 ('gentle')")

	_assert(_has_no_forbidden_glyphs(sm._choice_overlay), "Modal Pilihan bebas glif terlarang")
	_assert(_has_no_pure_black(sm._choice_overlay), "Modal Pilihan bebas warna #000000")

	sm._set_choice_modal_open(false)
	_assert(not sm.is_modal_open(), "_set_choice_modal_open(false) menutup modal Pilihan")

	# --- Uji Cleanup Sinyal _exit_tree() ---
	sm.queue_free()
	await process_frame
	await process_frame
	StoryManager.ref = prev_ref

	_assert(EventsBus.ref.map_changed.get_connections().size() == conn_map_before,
		"Cleanup _exit_tree memutuskan map_changed tanpa sisa (%d vs %d)" % [EventsBus.ref.map_changed.get_connections().size(), conn_map_before])
	_assert(EventsBus.ref.enemy_defeated.get_connections().size() == conn_enemy_before,
		"Cleanup _exit_tree memutuskan enemy_defeated tanpa sisa (%d vs %d)" % [EventsBus.ref.enemy_defeated.get_connections().size(), conn_enemy_before])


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

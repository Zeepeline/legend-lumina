extends SceneTree
## Suite pengujian otomatis headless untuk UI DialogueBox (Task UI-3):
## 1) Tinta BodyLabel memakai maroon hangat Art Bible (bukan hitam pekat #000000)
## 2) Mode berpotret + aktivitas vs mode prasasti/lore 3 halaman tanpa potret vs nama pendek:
##    auto-fit NamePlate & ActivityPlate tanpa tabrakan, Panel 428x68 bebas overflow di 480x270
## 3) Helper statis char_pause_for(), format_page_badge(), device_advance_hint()
## 4) Siklus _advance() (ketik penuh -> halaman berikutnya -> tutup & dialogue_finished) & portrait_from_sheet()

var _passed: int = 0
var _failed: int = 0
var _started: bool = false
var _finished: bool = false
var _finished_ids: Array[StringName] = []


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
		print_rich("[color=red]UI_DLG FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await process_frame

	_test_pure_helpers()
	await _test_dialogue_modes_and_lifecycle()

	paused = false
	print_rich("[color=cyan]TEST_UI_DIALOGUE: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_pure_helpers() -> void:
	_assert(is_equal_approx(DialogueBox.char_pause_for("."), 0.16), "char_pause_for('.') == 0.16")
	_assert(is_equal_approx(DialogueBox.char_pause_for("!"), 0.16), "char_pause_for('!') == 0.16")
	_assert(is_equal_approx(DialogueBox.char_pause_for("?"), 0.16), "char_pause_for('?') == 0.16")
	_assert(is_equal_approx(DialogueBox.char_pause_for("…"), 0.16), "char_pause_for('…') == 0.16")
	_assert(is_equal_approx(DialogueBox.char_pause_for(","), 0.08), "char_pause_for(',') == 0.08")
	_assert(is_equal_approx(DialogueBox.char_pause_for("—"), 0.08), "char_pause_for('—') == 0.08")
	_assert(is_equal_approx(DialogueBox.char_pause_for("a"), 0.0), "char_pause_for('a') == 0.0")

	_assert(DialogueBox.format_page_badge(0, 1) == "", "format_page_badge(0, 1) == ''")
	_assert(DialogueBox.format_page_badge(0, 3) == "1/3", "format_page_badge(0, 3) == '1/3'")
	_assert(DialogueBox.format_page_badge(1, 3) == "2/3", "format_page_badge(1, 3) == '2/3'")
	_assert(DialogueBox.format_page_badge(2, 3) == "3/3", "format_page_badge(2, 3) == '3/3'")

	var h_kb: String = DialogueBox.device_advance_hint("kb", false)
	var h_kb_end: String = DialogueBox.device_advance_hint("kb", true)
	var h_pad: String = DialogueBox.device_advance_hint("pad", false)
	var h_pad_end: String = DialogueBox.device_advance_hint("pad", true)
	var h_tch: String = DialogueBox.device_advance_hint("touch", false)
	_assert(h_kb == "[E] Lanjut" and h_kb_end == "[E] Tutup", "device_advance_hint('kb') sesuai (%s / %s)" % [h_kb, h_kb_end])
	_assert(h_pad == "[A] Lanjut" and h_pad_end == "[A] Tutup", "device_advance_hint('pad') sesuai (%s / %s)" % [h_pad, h_pad_end])
	_assert(h_tch == "Ketuk", "device_advance_hint('touch') == 'Ketuk'")
	for s: String in [h_kb, h_kb_end, h_pad, h_pad_end, h_tch]:
		_assert(not s.contains("\u2605") and not s.contains("\u2606") and not s.contains("\u2013"), "Hint bebas glyph terlarang: %s" % s)


func _test_dialogue_modes_and_lifecycle() -> void:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(vp)

	var dlg_path: String = "res://systems/dialogue/dialogue_box.tscn"
	var dlg_ps: PackedScene = ResourceLoader.load(dlg_path) as PackedScene
	_assert(dlg_ps != null, "dialogue_box.tscn termuat")
	if dlg_ps == null:
		vp.queue_free()
		return

	var dlg: DialogueBox = dlg_ps.instantiate() as DialogueBox
	vp.add_child(dlg)
	await process_frame

	_assert(DialogueBox.ref == dlg, "DialogueBox.ref menunjuk instance aktif")
	_assert(not dlg.is_open() and not dlg.is_processing(), "DialogueBox awal tertutup dan tidak memproses")
	var body_col: Color = dlg.body_label.get_theme_color("font_color")
	_assert(not body_col.is_equal_approx(Color(0, 0, 0, 1)), "BodyLabel tidak memakai hitam murni #000000 (%s)" % str(body_col))

	if EventsBus.ref != null:
		EventsBus.ref.dialogue_finished.connect(func(fid: StringName) -> void: _finished_ids.append(fid))

	# Test portrait_from_sheet
	var ratih_path: String = "res://assets/art/npc/npc_mc_ratih.png"
	var ratih_tex: Texture2D = ResourceLoader.load(ratih_path) as Texture2D
	_assert(DialogueBox.portrait_from_sheet(ratih_tex) != null, "portrait_from_sheet mendukung sheet 512x224")
	_assert(DialogueBox.portrait_from_sheet(DialogueBox.HERO_SHEET) != null, "portrait_from_sheet mendukung HERO_SHEET")
	_assert(DialogueBox.portrait_from_sheet(ratih_tex, Rect2(0, 0, 22, 22)) != null, "portrait_from_sheet mendukung custom_rect")

	# Mode A: Berpotret + aktivitas
	DialogueBox.pending_sheet = ratih_tex
	DialogueBox.pending_activity = "Merawat kebun"
	var d_npc: DialogueData = DialogueData.new()
	d_npc.id = &"test_npc_act"
	d_npc.speaker_key = "Nenek Ratih"
	d_npc.line_keys = PackedStringArray([
		"Halo Arka! Pagi ini embun di kebun lumayan sejuk, jangan lupa bawa bekal.",
		"Kalau kamu lewat Padang Angin, salamkan ke penjaga gerbang ya.",
	])
	EventsBus.ref.dialogue_requested.emit(d_npc)
	await process_frame

	_assert(dlg.is_open() and dlg.is_processing(), "Mode NPC terbuka dan memproses")
	_assert(dlg.portrait_frame.visible and dlg.portrait.texture != null, "PortraitFrame terlihat pada dialog berpotret")
	_assert(dlg.activity_plate.visible and dlg.hint_label.visible and dlg.hint_label.text == "Merawat kebun", "ActivityPlate & HintLabel tampil untuk pending_activity")
	_assert(dlg.name_plate.visible and dlg.name_plate.offset_right > dlg.name_plate.offset_left + 30.0, "NamePlate berpotret auto-fit lebar (%s..%s)" % [dlg.name_plate.offset_left, dlg.name_plate.offset_right])
	_assert(not dlg.name_plate.get_rect().intersects(dlg.activity_plate.get_rect()), "NamePlate dan ActivityPlate tidak bertabrakan")
	_assert(is_equal_approx(dlg.panel.size.y, 68.0) and dlg.panel.offset_left >= 20.0 and dlg.panel.size.x <= 440.0, "Panel pas di 480x270 (%s)" % str(dlg.panel.size))
	_assert(dlg.page_label.text == "1/2", "PageLabel menunjukkan '1/2' (%s)" % dlg.page_label.text)

	# Mode B: Tanpa potret + nama pembicara panjang + 3 halaman lore
	DialogueBox.pending_sheet = null
	DialogueBox.pending_activity = ""
	var d_lore: DialogueData = DialogueData.new()
	d_lore.id = &"test_lore_long"
	d_lore.speaker_key = "Prasasti Penjaga Puncak Beku"
	d_lore.line_keys = PackedStringArray([
		"Ketika langit utara membeku oleh kabut tua, para pendahulu menyalakan lentera kristal di sepanjang lereng batu agar pengelana tidak tersesat saat malam turun di pegunungan.",
		"Halaman kedua dari prasasti kuno mencatat rute rahasia di balik air terjun beku.",
		"Siapa pun yang menjaga nyala cahaya tetap tenang di hatinya akan menemukan jalan pulang.",
	])
	EventsBus.ref.dialogue_requested.emit(d_lore)
	await process_frame

	_assert(not dlg.portrait_frame.visible, "PortraitFrame tersembunyi pada mode tanpa potret")
	_assert(not dlg.activity_plate.visible and not dlg.hint_label.visible, "ActivityPlate tersembunyi saat tanpa aktivitas")
	_assert(is_equal_approx(dlg.name_plate.offset_left, 34.0), "NamePlate geser ke x=34 saat tanpa potret")
	var w_long: float = dlg.name_plate.offset_right - dlg.name_plate.offset_left
	_assert(w_long > 90.0, "NamePlate melebar untuk nama panjang (%s)" % w_long)
	_assert(is_equal_approx(dlg.panel.size.y, 68.0), "Tinggi Panel konsisten 68px untuk teks panjang")

	# Mode C: Switch ke nama pendek -> lebar NamePlate harus menyusut kembali rapi
	var d_short: DialogueData = DialogueData.new()
	d_short.id = &"test_short_name"
	d_short.speaker_key = "Lina"
	d_short.line_keys = PackedStringArray(["Hai Arka!", "Ini halaman dua.", "Sampai jumpa!"])
	EventsBus.ref.dialogue_requested.emit(d_short)
	await process_frame
	var w_short: float = dlg.name_plate.offset_right - dlg.name_plate.offset_left
	_assert(w_short < w_long - 25.0 and w_short >= 44.0, "NamePlate menyusut rapi saat ganti ke 'Lina' (%.1f vs %.1f)" % [w_short, w_long])

	# Siklus _advance(): ketik penuh -> halaman 2 -> halaman 3 -> tutup & dialogue_finished
	_finished_ids.clear()
	dlg._is_typing = true
	dlg.portrait.position.y = -2.0
	dlg._advance()
	_assert(not dlg._is_typing and is_equal_approx(dlg.portrait.position.y, 0.0) and dlg.arrow.visible, "Ketuk 1 menyelesaikan ketikan & mereset bob potret")
	_assert(dlg.advance_hint_label.text == "[E] Lanjut" and dlg.page_label.text == "1/3", "Footer halaman 1/3 menampilkan '[E] Lanjut'")

	dlg._advance()
	_assert(dlg.page_label.text == "2/3", "Ketuk 2 maju ke halaman '2/3'")
	dlg._advance() # selesaikan halaman 2
	dlg._advance() # maju ke halaman 3
	_assert(dlg.page_label.text == "3/3", "Maju ke halaman '3/3'")
	dlg._advance() # selesaikan halaman 3
	_assert(dlg.advance_hint_label.text == "[E] Tutup", "Halaman terakhir menampilkan '[E] Tutup'")
	dlg._advance() # tutup
	_assert(not dlg.is_open() and not dlg.is_processing(), "Dialog tertutup & berhenti memproses setelah halaman akhir")
	_assert(not dlg.hint_label.visible and dlg.hint_label.text.is_empty() and not dlg.activity_plate.visible, "HintLabel & ActivityPlate bersih saat tutup")
	_assert(_finished_ids.has(&"test_short_name"), "Sinyal dialogue_finished dipancarkan dengan ID tepat")

	# Mode D: Satu baris sangat panjang (mis. prasasti kuil 4+ baris) otomatis terpecah multi-halaman tanpa terpotong vertikal
	DialogueBox.pending_sheet = ratih_tex
	var d_clip: DialogueData = DialogueData.new()
	d_clip.id = &"test_autopage_long"
	d_clip.speaker_key = "Arsiparis Kuil"
	d_clip.line_keys = PackedStringArray([
		"Ketika kristal pertama bergetar di bawah puncak gunung utara, para penjaga menyalakan tujuh lentera abadi sepanjang jembatan batu agar seluruh peziarah tidak kehilangan arah saat badai salju menelan cakrawala lembah sunyi.",
	])
	EventsBus.ref.dialogue_requested.emit(d_clip)
	await process_frame
	_assert(dlg._pages.size() >= 2, "Teks panjang dipecah otomatis menjadi >= 2 halaman (%d)" % dlg._pages.size())
	_assert(dlg.page_label.text == "1/%d" % dlg._pages.size(), "PageLabel menampilkan badge halaman pertama (%s)" % dlg.page_label.text)
	_assert(dlg.body_label.get_line_count() <= 3, "Halaman 1 tidak melebihi batas baris kotak dialog (%d)" % dlg.body_label.get_line_count())
	var safety_steps: int = 0
	while dlg.is_open() and safety_steps < 10:
		dlg._advance()
		await process_frame
		safety_steps += 1
	_assert(not dlg.is_open() and _finished_ids.has(&"test_autopage_long"), "Seluruh halaman hasil auto-paginasi selesai dilewati dengan bersih")

	vp.queue_free()
	await process_frame

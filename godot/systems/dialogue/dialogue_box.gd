class_name DialogueBox
extends Control
## Kotak dialog bergaya kayu & perkamen: potret pembicara berbingkai di kiri dengan bob bicara halus,
## papan nama kayu auto-fit & pil aktivitas mengambang di sudut kanan-atas panel, teks maroon hangat
## bertipe berirama, penghitung halaman, petunjuk perangkat adaptif, serta panah merah memantul.

static var ref: DialogueBox = null
## Lembar sprite NPC yang baru saja memulai dialog; diisi npc.gd sebelum memancarkan dialogue_requested.
static var pending_sheet: Texture2D = null
## Area potong potret khusus (opsional, mis. untuk skin PixelKitRig bertubuh tinggi/besar/mungil).
static var pending_portrait_rect: Rect2 = Rect2()
## Aktivitas jadwal NPC saat ini; diisi npc.gd sebelum memancarkan dialogue_requested.
static var pending_activity: String = ""

## Saat true, kotak dialog tetap terbuka antar giliran pembicara (tanpa kedip buka-tutup).
static var keep_open_chain: bool = false
## Menandai pemain menekan Lewati/Skip untuk melompati sisa obrolan dalam satu rangkaian.
static var skip_chain_requested: bool = false

const HERO_SHEET: Texture2D = preload("res://assets/art/hero/arka_idle_ref64.png")
const TYPE_CPS: float = 48.0
const BLIP_INTERVAL: float = 0.09
const ENTER_DUR: float = 0.13
const BASE_VIEWPORT_W: float = 480.0
const PANEL_TOP_OFFSET: float = -74.0
const PLATE_GAP: float = 6.0
## Panel pilihan jawaban: lebar min/maks (layar dasar 480 px) & ruang bilah gulir.
const CHOICE_MIN_W: float = 160.0
const CHOICE_MAX_W: float = 300.0
const CHOICE_SCROLLBAR_W: float = 8.0

@onready var visual_root: Control = %VisualRoot
@onready var speaker_label: Label = %SpeakerLabel
@onready var name_plate: PanelContainer = %NamePlate
@onready var activity_plate: PanelContainer = %ActivityPlate
@onready var panel: PanelContainer = %Panel
@onready var body_label: RichTextLabel = %BodyLabel
@onready var hint_label: Label = %HintLabel
@onready var page_label: Label = %PageLabel
@onready var advance_hint_label: Label = %AdvanceHintLabel
@onready var skip_button: Button = %SkipButton
@onready var portrait_frame: PanelContainer = %PortraitFrame
@onready var portrait: TextureRect = %Portrait
@onready var arrow: Control = %Arrow

var _current_data: DialogueData = null
var _pages: PackedStringArray = PackedStringArray()
var _line_index: int = 0
var _line_text: String = ""
var _line_plain: String = ""
var _char_accum: float = 0.0
var _char_shown: int = 0
var _char_pause: float = 0.0
var _blip_cooldown: float = 0.0
var _non_space_counter: int = 0
var _is_typing: bool = false
var _t: float = 0.0
var _device: String = "kb"
var _enter_tween: Tween = null
var _portrait_tween: Tween = null
var _voice_profile: StringName = &"talk_adult"
var _last_arrow_dy: int = -999
var _last_wave_state: int = -1

## Dialogue Manager mode (data.dm_resource set): the active script, the line being shown,
## and a token that invalidates stale async fetches when a new dialogue starts or closes.
var _dm_resource: Resource = null
var _dm_line: Object = null
var _dm_subpages: PackedStringArray = PackedStringArray()
var _dm_sub_idx: int = 0
var _dm_token: int = 0
var _finished_id: StringName = &""
var _tail_keys: PackedStringArray = PackedStringArray()
var _awaiting_choice: bool = false
var _choice_panel: PanelContainer = null
var _choice_scroll: ScrollContainer = null
var _choice_box: VBoxContainer = null
var _last_act_w: float = 0.0
var _last_speaker_who: String = ""
var _last_speaker_key: String = ""
var _last_layout_vp_w: float = BASE_VIEWPORT_W


## Memetakan pembicara (kunci/nama/id dialog) ke 6 arketipe suara JRPG secara deterministik.
static func voice_profile_for_speaker(speaker_key: String, speaker_name: String, dlg_id: StringName = &"") -> StringName:
	var k: String = speaker_key.to_lower()
	var n: String = speaker_name.to_lower()
	var d: String = String(dlg_id).to_lower()
	var hay: String = "%s %s %s" % [k, n, d]
	if speaker_key.strip_edges().is_empty() and speaker_name.strip_edges().is_empty():
		return &"talk_mystic"
	for kw: String in [
		"altar", "kristal", "prasasti", "runestone", "botol", "curio", "papan",
		"board", "buku", "arsip", "kurator", "catatan", "clue", "patung",
		"monumen", "lonceng", "tungku obor", "brazier", "chime", "penyelidikan",
		"rambu", "gerbang terowongan", "kereta luncur", "rak pajangan", "manekin",
	]:
		if hay.contains(kw):
			return &"talk_mystic"
	for kw: String in [
		"tetua", "bram", "elder", "pertapa", "sura", "hermit", "guru tua",
		"pendeta", "priest", "arsiparis", "nenek", "kakek", "sesepuh",
		"mahaguru", "petugas dewan", "balai dewan",
	]:
		if hay.contains(kw):
			return &"talk_elder"
	for kw: String in [
		"kapten", "bratasena", "penjaga", "guard", "raka", "pak besi",
		"pandai besi", "smith", "tentara", "bayaran", "petarung", "jawara",
		"pelatih", "garnisun", "komandan", "gladiator", "darma",
	]:
		if hay.contains(kw):
			return &"talk_guard"
	for kw: String in [
		"arka", "lina", "girl", "anak", "murid", "pemuda", "adik",
		"bayu", "budi", "kurir", "student", "youth",
	]:
		if hay.contains(kw):
			return &"talk_youth"
	for kw: String in [
		"ibu", "bu ", "mila", "wati", "ratih", "rina", "lestari",
		"perawat", "tabib", "klinik", "roti", "penginapan", "inn",
		"healer", "sari", "dewi",
	]:
		if hay.contains(kw):
			return &"talk_warm"
	return &"talk_adult"


## Warna aksen kontras tinggi (di atas perkamen krem) untuk indikator gelombang bicara 3-batang.
static func voice_accent_color(profile: StringName) -> Color:
	match profile:
		&"talk_youth":
			return Color(0.18, 0.54, 0.34, 1.0)
		&"talk_warm":
			return Color(0.74, 0.28, 0.26, 1.0)
		&"talk_elder":
			return Color(0.42, 0.24, 0.52, 1.0)
		&"talk_guard":
			return Color(0.56, 0.18, 0.16, 1.0)
		&"talk_mystic":
			return Color(0.14, 0.48, 0.66, 1.0)
		_:
			return Color(0.64, 0.38, 0.16, 1.0)


func get_active_voice_profile() -> StringName:
	return _voice_profile


## Menghitung jeda ekstra typewriter pada tanda baca alami (bukan karakter terakhir).
static func char_pause_for(ch: String) -> float:
	if ch == "." or ch == "!" or ch == "?" or ch == "…":
		return 0.16
	if ch == "," or ch == ";" or ch == ":" or ch == "—":
		return 0.08
	return 0.0


## Memecah teks dialog panjang menjadi beberapa halaman agar tidak terpotong vertikal di BodyLabel.
static func paginate_text(text: String, font: Font, font_size: int, max_width: float, max_lines: int = 3) -> PackedStringArray:
	var trimmed: String = text.strip_edges()
	var out: PackedStringArray = PackedStringArray()
	if trimmed.is_empty():
		out.append("")
		return out
	if font == null or max_width <= 32.0 or max_lines <= 0:
		out.append(trimmed)
		return out
	var para: TextParagraph = TextParagraph.new()
	para.width = max_width
	para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
	para.add_string(trimmed, font, font_size)
	var line_count: int = para.get_line_count()
	if line_count <= max_lines:
		out.append(trimmed)
		return out
	var start_line: int = 0
	while start_line < line_count:
		var end_line: int = mini(start_line + max_lines, line_count)
		var r_start: Vector2i = para.get_line_range(start_line)
		var r_end: Vector2i = para.get_line_range(end_line - 1)
		var chunk: String = trimmed.substr(r_start.x, maxi(0, r_end.y - r_start.x)).strip_edges()
		if not chunk.is_empty():
			out.append(chunk)
		start_line = end_line
	if out.is_empty():
		out.append(trimmed)
	return out


func _effective_viewport_w() -> float:
	if is_inside_tree():
		return maxf(BASE_VIEWPORT_W, get_viewport_rect().size.x)
	return maxf(BASE_VIEWPORT_W, size.x)


func _body_wrap_width(has_portrait: bool) -> float:
	var panel_w: float = _effective_viewport_w() - 52.0
	var sb: StyleBox = panel.get_theme_stylebox("panel") if panel != null else null
	var panel_pad_x: float = (sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT)) if sb != null else 16.0
	var tm: Control = body_label.get_parent().get_parent() as Control if (body_label != null and body_label.get_parent() != null) else null
	var tm_pad_x: float = float(tm.get_theme_constant("margin_left") + tm.get_theme_constant("margin_right")) if tm != null else 10.0
	var hbox: Control = tm.get_parent() as Control if tm != null else null
	var portrait_occ: float = 0.0
	if has_portrait and portrait_frame != null:
		var sep: float = float(hbox.get_theme_constant("separation")) if hbox != null else 8.0
		portrait_occ = maxf(portrait_frame.custom_minimum_size.x, portrait_frame.size.x) + sep
	return maxf(120.0, panel_w - panel_pad_x - tm_pad_x - portrait_occ - 4.0)


func _body_max_lines() -> int:
	if body_label == null:
		return 3
	var font: Font = body_label.get_theme_font("normal_font")
	if font == null:
		font = body_label.get_theme_font("font")
	if font == null:
		return 3
	var fsz: int = body_label.get_theme_font_size("normal_font_size")
	if fsz <= 0:
		fsz = body_label.get_theme_font_size("font_size")
	if fsz <= 0:
		fsz = 9
	var line_h: float = maxf(8.0, font.get_height(fsz))
	var line_sep: float = float(body_label.get_theme_constant("line_separation"))
	var sb: StyleBox = panel.get_theme_stylebox("panel") if panel != null else null
	var panel_pad_y: float = (sb.get_margin(SIDE_TOP) + sb.get_margin(SIDE_BOTTOM)) if sb != null else 14.0
	var tm: Control = body_label.get_parent().get_parent() as Control if body_label.get_parent() != null else null
	var tm_pad_y: float = float(tm.get_theme_constant("margin_top") + tm.get_theme_constant("margin_bottom")) if tm != null else 5.0
	var vbox: Control = body_label.get_parent() as Control
	var v_sep: float = float(vbox.get_theme_constant("separation")) if vbox != null else 2.0
	var avail_h: float = absf(PANEL_TOP_OFFSET + 6.0) - panel_pad_y - tm_pad_y - v_sep - 11.0
	var fit: int = int(floorf((avail_h + line_sep) / (line_h + line_sep)))
	return clampi(fit, 2, 3)


## Menghapus tag BBCode sederhana agar pengukuran lebar & jeda tanda baca tetap akurat.
static func strip_bbcode(raw: String) -> String:
	if not raw.contains("["):
		return raw
	var out: String = ""
	var in_tag: bool = false
	for i: int in raw.length():
		var c: String = raw.substr(i, 1)
		if c == "[":
			in_tag = true
		elif c == "]" and in_tag:
			in_tag = false
		elif not in_tag:
			out += c
	return out


func _paginate_line(raw_text: String) -> PackedStringArray:
	var has_p: bool = portrait_frame != null and portrait_frame.visible
	var font: Font = body_label.get_theme_font("normal_font") if body_label != null else null
	var fsz: int = body_label.get_theme_font_size("normal_font_size") if body_label != null else 9
	if fsz <= 0:
		fsz = 9
	var plain: String = strip_bbcode(raw_text)
	var chunks: PackedStringArray = paginate_text(plain, font, fsz, _body_wrap_width(has_p), _body_max_lines())
	if raw_text.contains("[") and chunks.size() <= 1:
		return PackedStringArray([raw_text.strip_edges()])
	return chunks


func _build_pages_from_keys(keys: PackedStringArray) -> PackedStringArray:
	var pages: PackedStringArray = PackedStringArray()
	for k: String in keys:
		var chunk_list: PackedStringArray = _paginate_line(tr(k))
		pages.append_array(chunk_list)
	if pages.is_empty():
		pages.append("")
	return pages


## Memformat penanda halaman dialog ("1/3"), kosong bila hanya 1 halaman.
static func format_page_badge(line_index: int, total_lines: int) -> String:
	if total_lines <= 1:
		return ""
	return "%d/%d" % [clampi(line_index + 1, 1, total_lines), total_lines]


## Mengembalikan teks petunjuk lanjut adaptif perangkat memakai hanya glyph valid lumina_pixel.fnt.
static func device_advance_hint(device: String, is_last_line: bool) -> String:
	if device == "touch":
		return "Ketuk"
	var act_word: String = "Tutup" if is_last_line else "Lanjut"
	if device == "pad":
		return "[A] %s" % act_word
	return "[E] %s" % act_word


func _enter_tree() -> void:
	ref = self


func _exit_tree() -> void:
	if visible and AudioService.ref != null:
		AudioService.ref.set_music_duck(false)
	if EventsBus.ref != null:
		if EventsBus.ref.dialogue_requested.is_connected(_on_dialogue_requested):
			EventsBus.ref.dialogue_requested.disconnect(_on_dialogue_requested)
		if EventsBus.ref.touch_controls_toggled.is_connected(_on_touch_toggled):
			EventsBus.ref.touch_controls_toggled.disconnect(_on_touch_toggled)
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
	if resized.is_connected(_on_box_resized):
		resized.disconnect(_on_box_resized)
	if panel != null and panel.resized.is_connected(_on_box_resized):
		panel.resized.disconnect(_on_box_resized)
	if ref == self:
		ref = null


func is_open() -> bool:
	return visible


func _ready() -> void:
	visible = false
	set_process(false)
	hint_label.text = ""
	hint_label.visible = false
	activity_plate.visible = false
	page_label.text = ""
	advance_hint_label.text = ""
	_device = "touch" if (GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled()) else "kb"
	GrimoireOrnaments.attach_panel_vines(visual_root, panel, false)
	_build_choice_panel()
	arrow.draw.connect(_draw_arrow)
	if not resized.is_connected(_on_box_resized):
		resized.connect(_on_box_resized)
	if panel != null and not panel.resized.is_connected(_on_box_resized):
		panel.resized.connect(_on_box_resized)
	if skip_button != null and not skip_button.pressed.is_connected(_skip_dialogue):
		skip_button.pressed.connect(_skip_dialogue)
	if EventsBus.ref != null:
		if not EventsBus.ref.dialogue_requested.is_connected(_on_dialogue_requested):
			EventsBus.ref.dialogue_requested.connect(_on_dialogue_requested)
		if not EventsBus.ref.touch_controls_toggled.is_connected(_on_touch_toggled):
			EventsBus.ref.touch_controls_toggled.connect(_on_touch_toggled)
		if not EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.connect(_on_map_changed)


func _on_map_changed(_map_path: String, _spawn_id: StringName) -> void:
	if visible:
		keep_open_chain = false
		skip_chain_requested = false
		_close(true)


func _on_touch_toggled(enabled: bool) -> void:
	_device = "touch" if enabled else "kb"
	if visible:
		_refresh_footer()


func _input(event: InputEvent) -> void:
	var prev: String = _device
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_device = "touch"
	elif event is InputEventJoypadButton:
		var jb: InputEventJoypadButton = event as InputEventJoypadButton
		if jb.pressed:
			_device = "pad"
	elif event is InputEventJoypadMotion:
		var jm: InputEventJoypadMotion = event as InputEventJoypadMotion
		if absf(jm.axis_value) > 0.35:
			_device = "pad"
	elif event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo:
			_device = "kb"
	if _device != prev and visible:
		_refresh_footer()


func _on_box_resized() -> void:
	var cur_w: float = _effective_viewport_w()
	if is_equal_approx(cur_w, _last_layout_vp_w):
		return
	_last_layout_vp_w = cur_w
	if not visible:
		return
	_apply_speaker_plate(_last_speaker_who, _last_speaker_key, _finished_id)
	if _dm_resource != null and _dm_line != null:
		_dm_subpages = _paginate_line(str(_dm_line.get("text")))
		_dm_sub_idx = clampi(_dm_sub_idx, 0, maxi(0, _dm_subpages.size() - 1))
		if not _dm_subpages.is_empty():
			_line_text = _dm_subpages[_dm_sub_idx]
			_line_plain = strip_bbcode(_line_text)
			body_label.text = _line_text
			if not _is_typing:
				body_label.visible_characters = -1
				_char_shown = body_label.get_total_character_count()
			_refresh_footer()
	elif _current_data != null and not _current_data.line_keys.is_empty():
		_pages = _build_pages_from_keys(_current_data.line_keys)
		_line_index = clampi(_line_index, 0, maxi(0, _pages.size() - 1))
		if not _pages.is_empty():
			_line_text = _pages[_line_index]
			_line_plain = strip_bbcode(_line_text)
			body_label.text = _line_text
			if not _is_typing:
				body_label.visible_characters = -1
				_char_shown = body_label.get_total_character_count()
			_refresh_footer()


func _process(delta: float) -> void:
	_t = fmod(_t + delta, 3600.0)
	_blip_cooldown = maxf(0.0, _blip_cooldown - delta)
	if _is_typing:
		_step_typewriter(delta)
		if _is_typing and portrait_frame.visible:
			portrait.position.y = -floorf(absf(sin(_t * 14.0)) * 2.0)
	arrow.visible = true
	if _is_typing:
		var h0: int = 2 + int(floorf((0.5 + 0.5 * sin(_t * 16.0)) * 4.99))
		var h1: int = 2 + int(floorf((0.5 + 0.5 * sin(_t * 16.0 + 2.1)) * 4.99))
		var h2: int = 2 + int(floorf((0.5 + 0.5 * sin(_t * 16.0 + 4.2)) * 4.99))
		var wave_state: int = h0 + h1 * 8 + h2 * 64
		if wave_state != _last_wave_state:
			_last_wave_state = wave_state
			arrow.queue_redraw()
	else:
		var dy: int = int(floorf(absf(sin(_t * 5.2)) * 2.0))
		if dy != _last_arrow_dy:
			_last_arrow_dy = dy
			arrow.queue_redraw()


func _step_typewriter(delta: float) -> void:
	var total: int = body_label.get_total_character_count()
	if total <= 0:
		_finish_typing_now()
		return
	if _char_pause > 0.0:
		_char_pause = maxf(0.0, _char_pause - delta)
		if _char_pause > 0.0:
			return

	_char_accum += delta * TYPE_CPS
	var target: int = mini(total, int(_char_accum))
	while _char_shown < target:
		_char_shown += 1
		body_label.visible_characters = _char_shown
		if _char_shown <= _line_plain.length():
			var ch: String = _line_plain.substr(_char_shown - 1, 1)
			if ch != " " and ch != "\n" and ch != "\t":
				_non_space_counter += 1
				if _non_space_counter % 4 == 1 and _blip_cooldown <= 0.0 and AudioService.ref != null:
					AudioService.ref.play_talk_blip(_voice_profile, -13.0)
					_blip_cooldown = BLIP_INTERVAL
			if _char_shown < total:
				var pause_sec: float = char_pause_for(ch)
				if pause_sec > 0.0:
					_char_pause = pause_sec
					_char_accum = float(_char_shown)
					return

	if _char_shown >= total:
		_finish_typing_now()


func _finish_typing_now() -> void:
	_is_typing = false
	_char_pause = 0.0
	body_label.visible_characters = -1
	_char_shown = body_label.get_total_character_count()
	portrait.position.y = 0.0
	var on_last_dm_sub: bool = _dm_resource != null and (_dm_sub_idx + 1 >= _dm_subpages.size())
	if _dm_line != null and on_last_dm_sub and not _dm_responses().is_empty():
		_show_choices(_dm_responses())
	_refresh_footer()
	_last_arrow_dy = int(floorf(absf(sin(_t * 5.2)) * 2.0))
	_last_wave_state = -1
	arrow.visible = true
	arrow.queue_redraw()


func _draw_arrow() -> void:
	if _is_typing:
		# Indikator 3-batang gelombang bicara piksel tajam (pas dalam 7x8 px tanpa keluar bingkai)
		var bar_col: Color = voice_accent_color(_voice_profile)
		var hi_c: Color = bar_col.lightened(0.32)
		var base_c: Color = Color(0.15, 0.11, 0.17, 0.72)
		for i: int in 3:
			var bx: float = 1.0 + float(i * 2)
			var h_px: float = 2.0 + floorf((0.5 + 0.5 * sin(_t * 16.0 + float(i) * 2.1)) * 4.99)
			var by: float = 7.0 - h_px
			arrow.draw_rect(Rect2(bx, 7.0, 1.0, 1.0), base_c)
			arrow.draw_rect(Rect2(bx, by, 1.0, h_px), bar_col)
			arrow.draw_rect(Rect2(bx, by, 1.0, 1.0), hi_c)
		return
	var dy: float = floorf(absf(sin(_t * 5.2)) * 2.0)
	var border_col: Color = Color(0.18, 0.08, 0.06, 1.0)
	var fill_col: Color = Color(0.86, 0.24, 0.18, 1.0)
	var hi_col: Color = Color(1.0, 0.76, 0.34, 1.0)
	arrow.draw_rect(Rect2(0, dy, 9, 1), border_col)
	arrow.draw_rect(Rect2(0, dy + 1, 9, 1), border_col)
	arrow.draw_rect(Rect2(1, dy + 2, 7, 1), border_col)
	arrow.draw_rect(Rect2(2, dy + 3, 5, 1), border_col)
	arrow.draw_rect(Rect2(3, dy + 4, 3, 1), border_col)
	arrow.draw_rect(Rect2(4, dy + 5, 1, 1), border_col)
	arrow.draw_rect(Rect2(1, dy + 1, 7, 1), hi_col)
	arrow.draw_rect(Rect2(2, dy + 2, 5, 1), fill_col)
	arrow.draw_rect(Rect2(3, dy + 3, 3, 1), fill_col)
	arrow.draw_rect(Rect2(4, dy + 4, 1, 1), fill_col)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if _awaiting_choice:
		var kev: InputEventKey = event as InputEventKey
		var up_pressed: bool = (
			event.is_action_pressed(&"ui_up")
			or event.is_action_pressed(&"move_up")
			or (kev != null and kev.pressed and not kev.echo and kev.keycode == KEY_W)
		)
		var down_pressed: bool = not up_pressed and (
			event.is_action_pressed(&"ui_down")
			or event.is_action_pressed(&"move_down")
			or (kev != null and kev.pressed and not kev.echo and kev.keycode == KEY_S)
		)
		if up_pressed:
			get_viewport().set_input_as_handled()
			_move_choice_focus(-1)
			return
		if down_pressed:
			get_viewport().set_input_as_handled()
			_move_choice_focus(1)
			return
		if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
			get_viewport().set_input_as_handled()
			if _choice_box != null and _choice_box.get_child_count() > 0:
				var last_btn: Button = _choice_box.get_child(_choice_box.get_child_count() - 1) as Button
				if last_btn != null:
					last_btn.pressed.emit()
			return
	if not _awaiting_choice:
		var skev: InputEventKey = event as InputEventKey
		var is_skip_key: bool = (
			event.is_action_pressed(&"ui_cancel")
			or (skev != null and skev.pressed and not skev.echo and skev.keycode == KEY_TAB)
		)
		if is_skip_key:
			get_viewport().set_input_as_handled()
			_skip_dialogue()
			return
	if event.is_action_pressed(&"interact") or event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		if _awaiting_choice:
			_press_focused_choice()
			return
		_advance()
		return
	if event.is_action(&"attack") or event.is_action(&"roll") or event.is_action(&"skill") or event.is_action(&"cycle_skill") or event.is_action(&"heal") or event.is_action(&"inventory") or event.is_action(&"journal") or event.is_action(&"world_map") or event.is_action(&"pause"):
		get_viewport().set_input_as_handled()
		if event.is_action_pressed(&"attack") and not _awaiting_choice:
			_advance()


func _gui_input(event: InputEvent) -> void:
	if not visible or _awaiting_choice:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			_advance()
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			accept_event()
			_advance()


## Potret kepala 22x22 dari sel diam-bawah sebuah lembar sprite (format NPC 512x224, PixelKitRig 1584x5632, V2Portrait 22x22, atau tokoh utama).
static func portrait_from_sheet(sheet: Texture2D, custom_rect: Rect2 = Rect2()) -> Texture2D:
	if sheet == null:
		return null
	var sz: Vector2 = sheet.get_size()
	if sz.x <= 0.0 or sz.y <= 0.0:
		return null
	var at: AtlasTexture = AtlasTexture.new()
	at.atlas = sheet
	if custom_rect.size.x > 0.0 and custom_rect.size.y > 0.0:
		at.region = custom_rect
		return at
	if int(sz.x) == 160 and int(sz.y) == 64:
		at.region = Rect2(5, 9, 22, 22)
	elif int(sz.x) == 512 and int(sz.y) == 224:
		at.region = Rect2(21, 173, 22, 22)
	elif int(sz.x) == 1584 and int(sz.y) == 5632:
		at.region = Rect2(33, 22, 22, 22)
	elif sheet.resource_path.contains("/assets/rig/") and sheet.resource_path.ends_with("/sheet.png"):
		var skin_dir_name: String = sheet.resource_path.get_base_dir().get_file()
		at.region = PixelKitRig.get_skin_portrait_rect(skin_dir_name)
	elif sheet == HERO_SHEET:
		at.region = PixelKitRig.get_skin_portrait_rect("hero_arka_v7")
	elif sz.x <= 32.0 and sz.y <= 32.0 and sheet.resource_path.is_empty():
		at.region = Rect2(Vector2.ZERO, sz)
	else:
		return null
	return at


static func _clear_pending_state() -> void:
	pending_sheet = null
	pending_portrait_rect = Rect2()
	pending_activity = ""


## Memetakan nama tampil pembicara (termasuk gelar di skrip DM multi-pembicara) ke kunci NPC di outfits.json.
static func _v2_npc_key_for_speaker(who: String) -> String:
	var clean: String = who.strip_edges()
	if clean.is_empty():
		return ""
	const SPEAKER_ALIASES: Dictionary = {
		"Panglima Agung Gandewa": "PanglimaGandewa",
		"Bendahara Utama Dananjaya": "BendaharaDananjaya",
		"Dirga \"Bilah Abu\"": "PemburuDirga",
		"Lintang": "PengintaiLintang",
		"Yuda": "PemburuYuda",
		"Pemanah Guntur": "PemanahRaka",
		"Penjaga Desa": "Penjaga",
		"Penduduk Desa": "PendudukPenebang",
		"Arsiparis Akademi": "Arsiparis",
		"Uskup Vaelen": "PendetaKatedral",
		"Perawat Kenanga": "PerawatSari",
		"Sersan Logistik Bima": "SersanBima",
		"Ratu Nirmala": "RatuWaliNirmala",
		"Nadia (Pelajar Akademi)": "KomuterPelajarNadia",
		"Bima (Kurir Lintas Distrik)": "KomuterKurirBima",
		"Sinta (Pemasok Rempah)": "KomuterPedagangSinta",
		"Reno (Asisten Arsip)": "KomuterSarjanaReno",
		"Taro (Pelintas Kafilah)": "KomuterPengelanaTaro",
		"npc_city_merchant": "PedagangKota",
		"Pedagang Kota": "PedagangKota",
		"pedagang_kota": "PedagangKota",
	}
	var aliased: String = str(SPEAKER_ALIASES.get(clean, ""))
	if not aliased.is_empty() and V2ItemCatalog.has_npc_outfit(aliased):
		return aliased
	if V2ItemCatalog.has_npc_outfit(clean):
		return clean
	var compact: String = clean.replace(" ", "")
	if V2ItemCatalog.has_npc_outfit(compact):
		return compact
	return ""


func _refresh_v2_portrait_for_speaker(who: String) -> void:
	if portrait == null or portrait_frame == null:
		return
	var npc_key: String = _v2_npc_key_for_speaker(who)
	if npc_key.is_empty():
		return
	var v2_tex: Texture2D = V2Portrait.for_npc(npc_key)
	if v2_tex == null:
		return
	var tex: Texture2D = portrait_from_sheet(v2_tex, Rect2(Vector2.ZERO, v2_tex.get_size()))
	if tex == null:
		return
	portrait.texture = tex
	portrait.position = Vector2.ZERO
	portrait_frame.visible = true
	_play_portrait_bounce()


func _on_dialogue_requested(data: DialogueData) -> void:
	if data == null:
		_clear_pending_state()
		return
	var dm_ok: bool = data.uses_dialogue_manager() and _dialogue_manager() != null
	if data.line_keys.is_empty() and not dm_ok:
		_clear_pending_state()
		return
	HitStop.cancel()
	_dm_token += 1
	_hide_choices()
	_dm_line = null
	_dm_subpages = PackedStringArray()
	_dm_sub_idx = 0
	_dm_resource = data.dm_resource if dm_ok else null
	_tail_keys = data.tail_keys.duplicate() if dm_ok else PackedStringArray()
	_finished_id = data.id
	_current_data = data
	_pages = PackedStringArray()
	_line_index = 0
	var who_preview: String = tr(data.speaker_key).strip_edges() if not data.speaker_key.is_empty() else ""
	if who_preview == "Mila" and (pending_sheet == null or pending_sheet.resource_path.ends_with("npc_mc_girl.png")):
		var mila_v2: Texture2D = V2Portrait.for_npc("Mila")
		if mila_v2 != null:
			pending_sheet = mila_v2
			pending_portrait_rect = Rect2(Vector2.ZERO, mila_v2.get_size())
		else:
			var mila_rig_sheet: String = "res://assets/rig/villager_petite_v7/sheet.png"
			if ResourceLoader.exists(mila_rig_sheet):
				pending_sheet = ResourceLoader.load(mila_rig_sheet) as Texture2D
				pending_portrait_rect = PixelKitRig.get_skin_portrait_rect("villager_petite_v7")
	if pending_sheet == null and not who_preview.is_empty():
		var npc_key_preview: String = _v2_npc_key_for_speaker(who_preview)
		if not npc_key_preview.is_empty():
			var v2_preview: Texture2D = V2Portrait.for_npc(npc_key_preview)
			if v2_preview != null:
				pending_sheet = v2_preview
				pending_portrait_rect = Rect2(Vector2.ZERO, v2_preview.get_size())
	var tex: Texture2D = portrait_from_sheet(pending_sheet, pending_portrait_rect)
	pending_sheet = null
	pending_portrait_rect = Rect2()
	var act: String = pending_activity.strip_edges()
	pending_activity = ""

	portrait.texture = tex
	portrait.position = Vector2.ZERO
	portrait_frame.visible = tex != null

	panel.offset_left = 26.0
	panel.offset_right = -26.0
	panel.offset_top = PANEL_TOP_OFFSET
	panel.offset_bottom = -6.0

	var has_act: bool = not act.is_empty()
	hint_label.text = act
	hint_label.visible = has_act
	activity_plate.visible = has_act
	var act_w: float = 0.0
	if has_act:
		act_w = clampf(ceilf(_measure_label_width(hint_label, act)) + 16.0, 44.0, 165.0)
		activity_plate.custom_minimum_size = Vector2(act_w, 18.0)
		activity_plate.offset_right = -34.0
		activity_plate.offset_left = -34.0 - act_w
		activity_plate.offset_top = -89.0
		activity_plate.offset_bottom = -71.0
		activity_plate.size = Vector2(act_w, 18.0)

	_last_act_w = act_w
	_last_layout_vp_w = _effective_viewport_w()
	var who: String = tr(data.speaker_key).strip_edges() if not data.speaker_key.is_empty() else ""
	_apply_speaker_plate(who, data.speaker_key, data.id)

	var was_open: bool = visible
	var prev_speaker: String = speaker_label.text
	visible = true
	set_process(true)
	if AudioService.ref != null and not was_open:
		AudioService.ref.set_music_duck(true)
	if _dm_resource != null:
		_set_body_text("", false)
		var start_key: String = data.dm_title
		if start_key.is_empty():
			start_key = str(_dm_resource.get("first_cue"))
		_dm_fetch(start_key)
	else:
		_pages = _build_pages_from_keys(data.line_keys)
		_show_line(_line_index)
	if not was_open:
		_play_enter_tween()
	elif who != prev_speaker or portrait_frame.visible:
		_play_portrait_bounce()


func _measure_label_width(lbl: Label, txt: String) -> float:
	if txt.is_empty():
		return 0.0
	var f: Font = lbl.get_theme_font("font")
	if f == null:
		f = ThemeDB.fallback_font
	var fsz: int = lbl.get_theme_font_size("font_size")
	if fsz <= 0:
		fsz = 10
	if f != null:
		return f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	return float(txt.length() * 6)


func _play_enter_tween() -> void:
	if _enter_tween != null and _enter_tween.is_valid():
		_enter_tween.kill()
	if visual_root == null:
		return
	if DisplayServer.get_name() == "headless":
		visual_root.position = Vector2.ZERO
		visual_root.modulate.a = 1.0
		return
	visual_root.position = Vector2(0.0, 8.0)
	visual_root.modulate.a = 0.0
	_enter_tween = create_tween()
	_enter_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_enter_tween.set_ignore_time_scale(true)
	_enter_tween.set_parallel(true)
	_enter_tween.tween_property(visual_root, "position:y", 0.0, ENTER_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_enter_tween.tween_property(visual_root, "modulate:a", 1.0, ENTER_DUR).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _play_portrait_bounce() -> void:
	if _portrait_tween != null and _portrait_tween.is_valid():
		_portrait_tween.kill()
	if portrait == null or not portrait_frame.visible or DisplayServer.get_name() == "headless":
		return
	portrait.position.y = -4.0
	_portrait_tween = create_tween()
	_portrait_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_portrait_tween.set_ignore_time_scale(true)
	_portrait_tween.tween_property(portrait, "position:y", 0.0, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _show_line(idx: int) -> void:
	if idx >= 0 and idx < _pages.size():
		_set_body_text(_pages[idx])
	else:
		_set_body_text("")


func _set_body_text(text: String, typed: bool = true) -> void:
	_line_text = text
	_line_plain = strip_bbcode(text)
	body_label.text = _line_text
	body_label.visible_characters = 0 if typed else -1
	_char_accum = 0.0
	_char_shown = 0
	_char_pause = 0.0
	_non_space_counter = 0
	_is_typing = typed
	portrait.position = Vector2.ZERO
	_refresh_footer()
	_last_arrow_dy = -999
	_last_wave_state = -1
	arrow.visible = true
	arrow.queue_redraw()
	if typed and AudioService.ref != null:
		AudioService.ref.play_talk_blip(_voice_profile, -9.0)


func _refresh_footer() -> void:
	var total_lines: int = 0
	var active_idx: int = _line_index
	if _dm_resource != null:
		total_lines = _dm_subpages.size()
		active_idx = _dm_sub_idx
	elif _current_data != null:
		total_lines = _pages.size()
	var badge: String = format_page_badge(active_idx, total_lines)
	page_label.text = badge
	page_label.visible = not badge.is_empty()
	if skip_button != null:
		var show_skip: bool = (not _awaiting_choice) and (keep_open_chain or total_lines > 1)
		skip_button.visible = show_skip
		skip_button.text = "Lewati" if _device == "touch" else ("[B] Lewati" if _device == "pad" else "[Tab] Lewati")
	var is_last: bool
	if _dm_resource != null:
		var dm_last_sub: bool = _dm_sub_idx + 1 >= _dm_subpages.size()
		is_last = _dm_line == null or (dm_last_sub and _dm_is_end_id(String(_dm_line.get("next_id"))) and _tail_keys.is_empty())
	else:
		is_last = (not keep_open_chain) and (_current_data == null or (_line_index + 1 >= _pages.size()))
	if _awaiting_choice:
		advance_hint_label.text = ""
		advance_hint_label.visible = false
	elif _is_typing:
		advance_hint_label.text = "Ketuk" if _device == "touch" else ("[A] Cepat" if _device == "pad" else "[E] Cepat")
		advance_hint_label.modulate = Color(0.55, 0.42, 0.36, 0.78)
		advance_hint_label.visible = true
	else:
		advance_hint_label.text = device_advance_hint(_device, is_last)
		advance_hint_label.modulate = Color(0.45, 0.14, 0.14, 1.0)
		advance_hint_label.visible = true


func _skip_dialogue() -> void:
	if not visible or _awaiting_choice:
		return
	if keep_open_chain:
		skip_chain_requested = true
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_ui_id(&"ui_click")
	_close(true)


func _advance() -> void:
	if _is_typing:
		_finish_typing_now()
		return
	if _awaiting_choice:
		return
	if _dm_resource != null:
		if _dm_line == null:
			return # still fetching the first line
		if _dm_sub_idx + 1 < _dm_subpages.size():
			_dm_sub_idx += 1
			_set_body_text(_dm_subpages[_dm_sub_idx])
			return
		_dm_fetch(String(_dm_line.get("next_id")))
		return
	_line_index += 1
	if _current_data != null and _line_index < _pages.size():
		_show_line(_line_index)
		return
	_close()


# --- Dialogue Manager bridge -------------------------------------------------

## The DialogueManager autoload, or null when the addon is not installed/enabled.
func _dialogue_manager() -> Node:
	if not is_inside_tree():
		return null
	return get_tree().root.get_node_or_null(^"DialogueManager")


static func _dm_is_end_id(next_id: String) -> bool:
	return next_id.is_empty() or next_id == "end" or next_id == "end!"


func _dm_responses() -> Array:
	if _dm_line == null:
		return []
	var r: Variant = _dm_line.get("responses")
	return r as Array if r is Array else []


## Fetches the next Dialogue Manager line for `key` and shows it, or ends the DM part.
func _apply_speaker_plate(who: String, speaker_key: String = "", dlg_id: StringName = &"") -> void:
	var clean_who: String = who.strip_edges()
	_last_speaker_who = clean_who
	_last_speaker_key = speaker_key
	_voice_profile = voice_profile_for_speaker(speaker_key, clean_who, dlg_id)
	speaker_label.text = clean_who
	name_plate.visible = not clean_who.is_empty()
	if not name_plate.visible:
		return
	var has_portrait: bool = portrait_frame != null and portrait_frame.visible
	var has_act: bool = activity_plate != null and activity_plate.visible and _last_act_w > 0.0
	var left_x: float = 86.0 if has_portrait else 34.0
	var vp_w: float = _effective_viewport_w()
	var right_limit: float = (vp_w - 34.0 - _last_act_w - PLATE_GAP) if has_act else (vp_w - 34.0)
	var max_name_w: float = clampf(right_limit - left_x, 44.0, 210.0 + maxf(0.0, vp_w - BASE_VIEWPORT_W))
	var fit_w: float = clampf(ceilf(_measure_label_width(speaker_label, clean_who)) + 20.0, 44.0, max_name_w)
	name_plate.custom_minimum_size = Vector2(fit_w, 18.0)
	name_plate.offset_left = left_x
	name_plate.offset_right = left_x + fit_w
	name_plate.offset_top = -89.0
	name_plate.offset_bottom = -71.0
	name_plate.size = Vector2(fit_w, 18.0)


func _dm_fetch(key: String) -> void:
	var dm: Node = _dialogue_manager()
	if dm == null or _dm_resource == null:
		_dm_finished()
		return
	_dm_token += 1
	var token: int = _dm_token
	_dm_line = null
	var line: Object = null
	if not _dm_is_end_id(key):
		line = await dm.get_next_dialogue_line(_dm_resource, key)
	if token != _dm_token or not visible:
		return # a newer dialogue started or the box closed while waiting
	if line == null:
		_dm_finished()
		return
	_dm_line = line
	var who: String = str(line.get("character")).strip_edges()
	if not who.is_empty() and who != speaker_label.text:
		_refresh_v2_portrait_for_speaker(who)
		_apply_speaker_plate(who, "", _finished_id)
	_dm_subpages = _paginate_line(str(line.get("text")))
	_dm_sub_idx = 0
	_set_body_text(_dm_subpages[0])


## DM conversation ended: show appended tail lines (quest/weather) or close.
func _dm_finished() -> void:
	_dm_resource = null
	_dm_line = null
	_dm_subpages = PackedStringArray()
	_dm_sub_idx = 0
	if not _tail_keys.is_empty() and _current_data != null:
		var tail: DialogueData = DialogueData.new()
		tail.id = _current_data.id
		tail.speaker_key = _current_data.speaker_key
		tail.line_keys = _tail_keys
		_tail_keys = PackedStringArray()
		_current_data = tail
		_pages = _build_pages_from_keys(tail.line_keys)
		_line_index = 0
		_show_line(0)
		return
	_close()


func _build_choice_panel() -> void:
	_choice_panel = PanelContainer.new()
	_choice_panel.name = "ChoicePanel"
	_choice_panel.theme_type_variation = &"ParchmentPanel"
	_choice_panel.visible = false
	_choice_panel.anchor_left = 1.0
	_choice_panel.anchor_right = 1.0
	_choice_panel.anchor_top = 1.0
	_choice_panel.anchor_bottom = 1.0
	_choice_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_choice_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_choice_panel.offset_right = -34.0
	_choice_panel.offset_left = -34.0
	_choice_panel.offset_bottom = PANEL_TOP_OFFSET - 18.0
	_choice_panel.offset_top = PANEL_TOP_OFFSET - 18.0
	_choice_scroll = ScrollContainer.new()
	_choice_scroll.name = "ChoiceScroll"
	_choice_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_choice_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_choice_scroll.follow_focus = true
	_choice_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choice_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_choice_panel.add_child(_choice_scroll)
	_choice_box = VBoxContainer.new()
	_choice_box.name = "ChoiceBox"
	_choice_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choice_box.add_theme_constant_override(&"separation", 2)
	_choice_scroll.add_child(_choice_box)
	visual_root.add_child(_choice_panel)


func _show_choices(responses: Array) -> void:
	for c: Node in _choice_box.get_children():
		_choice_box.remove_child(c)
		c.queue_free()
	var first: Button = null
	var count: int = 0
	var btn_font: Font = _choice_box.get_theme_font("font", "Button")
	var btn_fsz: int = _choice_box.get_theme_font_size("font_size", "Button")
	if btn_fsz <= 0:
		btn_fsz = 10
	var btn_sb: StyleBox = _choice_box.get_theme_stylebox("normal", "Button")
	var pad_x: float = (btn_sb.get_margin(SIDE_LEFT) + btn_sb.get_margin(SIDE_RIGHT)) if btn_sb != null else 20.0
	var pad_y: float = (btn_sb.get_margin(SIDE_TOP) + btn_sb.get_margin(SIDE_BOTTOM)) if btn_sb != null else 8.0
	var max_w: float = CHOICE_MIN_W
	var labels: Array[String] = []
	var buttons: Array[Button] = []
	for resp: Variant in responses:
		var ro: Object = resp as Object
		if ro == null or ro.get("is_allowed") == false:
			continue # Dialogue Manager returns [if ...]-blocked responses too; hide them
		var b: Button = Button.new()
		var base_label: String = str(ro.get("text"))
		b.text = base_label
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(CHOICE_MIN_W - 10.0, 15.0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_ALL
		var one_line_w: float = btn_font.get_string_size("▸ " + base_label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, btn_fsz).x if btn_font != null else _measure_label_width(speaker_label, base_label)
		max_w = maxf(max_w, minf(CHOICE_MAX_W, one_line_w + pad_x + CHOICE_SCROLLBAR_W))
		b.focus_entered.connect(func() -> void:
			b.text = "▸ " + base_label
			b.modulate = Color(1.0, 0.94, 0.72, 1.0)
		)
		b.focus_exited.connect(func() -> void:
			b.text = base_label
			b.modulate = Color.WHITE
		)
		b.pressed.connect(_on_choice_pressed.bind(String(ro.get("next_id"))))
		_choice_box.add_child(b)
		labels.append(base_label)
		buttons.append(b)
		count += 1
		if first == null:
			first = b
	if first == null:
		return
	# Tinggi tiap tombol mengikuti jumlah baris hasil bungkus agar pilihan panjang tidak keluar layar.
	var text_w: float = maxf(40.0, max_w - pad_x - CHOICE_SCROLLBAR_W)
	var content_h: float = 4.0 + float(maxi(0, count - 1)) * 2.0
	for i: int in buttons.size():
		var btn_h: float = maxf(15.0, ceilf(_choice_text_height("▸ " + labels[i], btn_font, btn_fsz, text_w)) + pad_y)
		buttons[i].custom_minimum_size = Vector2(max_w - CHOICE_SCROLLBAR_W, btn_h)
		content_h += btn_h
	var scroll_h: float = clampf(content_h, 24.0, 134.0)
	if _choice_scroll != null:
		_choice_scroll.custom_minimum_size = Vector2(max_w, scroll_h)
		_choice_scroll.scroll_vertical = 0
	# Tempel panel ke tepi kanan (34 px) di atas kotak dialog dengan offset eksplisit, bukan reset_size():
	# reset_size() mengunci sudut kiri-atas sehingga panel melebar ke kanan melewati layar 480 px.
	var panel_sb: StyleBox = _choice_panel.get_theme_stylebox("panel")
	var panel_pad_x: float = (panel_sb.get_margin(SIDE_LEFT) + panel_sb.get_margin(SIDE_RIGHT)) if panel_sb != null else 20.0
	var panel_pad_y: float = (panel_sb.get_margin(SIDE_TOP) + panel_sb.get_margin(SIDE_BOTTOM)) if panel_sb != null else 14.0
	_choice_panel.offset_right = -34.0
	_choice_panel.offset_left = -34.0 - (max_w + panel_pad_x)
	_choice_panel.offset_bottom = PANEL_TOP_OFFSET - 18.0
	_choice_panel.offset_top = PANEL_TOP_OFFSET - 18.0 - (scroll_h + panel_pad_y)
	_awaiting_choice = true
	_choice_panel.visible = true
	if is_inside_tree():
		first.grab_focus()


## Tinggi isi (px) sebuah teks pilihan setelah dibungkus kata pada lebar tertentu.
## Memakai TextParagraph pada teks berpenanda "▸ " agar tinggi baris (glyph cadangan) ikut terhitung.
func _choice_text_height(txt: String, font: Font, fsz: int, width: float) -> float:
	if font == null or width <= 8.0:
		return 11.0
	var para: TextParagraph = TextParagraph.new()
	para.width = width
	para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	para.add_string(txt, font, fsz)
	return maxf(para.get_size().y, font.get_height(fsz))


func _hide_choices() -> void:
	_awaiting_choice = false
	if _choice_panel == null:
		return
	_choice_panel.visible = false
	for c: Node in _choice_box.get_children():
		_choice_box.remove_child(c)
		c.queue_free()


func _move_choice_focus(delta: int) -> void:
	if _choice_box == null or _choice_box.get_child_count() <= 0:
		return
	var btns: Array[Button] = []
	for c: Node in _choice_box.get_children():
		if c is Button:
			btns.append(c as Button)
	if btns.is_empty():
		return
	var cur_idx: int = -1
	var focused: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	for i: int in btns.size():
		if btns[i] == focused:
			cur_idx = i
			break
	var next_idx: int = 0 if cur_idx < 0 else posmod(cur_idx + delta, btns.size())
	btns[next_idx].grab_focus()
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_ui_id(&"ui_click")


func _press_focused_choice() -> void:
	var focused: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if focused is Button and _choice_box.is_ancestor_of(focused):
		(focused as Button).pressed.emit()
	elif _choice_box.get_child_count() > 0:
		(_choice_box.get_child(0) as Button).pressed.emit()


## Number of choices currently offered (for tests/UI hints).
func get_choice_count() -> int:
	return _choice_box.get_child_count() if (_choice_box != null and _awaiting_choice) else 0


## Picks choice `index` (0-based), as if the player clicked it.
func choose(index: int) -> void:
	if not _awaiting_choice or index < 0 or index >= _choice_box.get_child_count():
		return
	(_choice_box.get_child(index) as Button).pressed.emit()


func _on_choice_pressed(next_id: String) -> void:
	if not _awaiting_choice:
		return
	_hide_choices()
	var player: Player = SceneService.ref.get_current_player() as Player if SceneService.ref != null else null
	if player != null:
		player.reply_in_dialogue()
	if AudioService.ref != null:
		AudioService.ref.play_talk_blip(_voice_profile, -11.0)
	_dm_fetch(next_id)


static func close_chain() -> void:
	keep_open_chain = false
	skip_chain_requested = false
	if ref != null and is_instance_valid(ref) and ref.visible:
		ref._close(true)


func _close(force_hide: bool = false) -> void:
	_dm_token += 1
	_hide_choices()
	_dm_resource = null
	_dm_line = null
	_dm_subpages = PackedStringArray()
	_dm_sub_idx = 0
	_tail_keys = PackedStringArray()
	if _enter_tween != null and _enter_tween.is_valid():
		_enter_tween.kill()
	if _portrait_tween != null and _portrait_tween.is_valid():
		_portrait_tween.kill()
	var finished_id: StringName = _current_data.id if _current_data != null else _finished_id
	_current_data = null
	_pages = PackedStringArray()
	_line_text = ""
	_line_plain = ""
	var stay_open: bool = keep_open_chain and not force_hide and not skip_chain_requested
	if not stay_open:
		hint_label.text = ""
		hint_label.visible = false
		activity_plate.visible = false
		page_label.text = ""
		advance_hint_label.text = ""
		if skip_button != null:
			skip_button.visible = false
		portrait.position = Vector2.ZERO
		visible = false
		set_process(false)
		if AudioService.ref != null:
			AudioService.ref.set_music_duck(false)
	if EventsBus.ref != null:
		EventsBus.ref.dialogue_finished.emit(finished_id)

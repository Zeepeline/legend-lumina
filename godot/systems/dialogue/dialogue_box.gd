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

const HERO_SHEET: Texture2D = preload("res://assets/art/hero/hero_mc2.png")
const TYPE_CPS: float = 44.0
const BLIP_INTERVAL: float = 0.09
const ENTER_DUR: float = 0.13
const BASE_VIEWPORT_W: float = 480.0
const PANEL_TOP_OFFSET: float = -74.0
const PLATE_GAP: float = 6.0

@onready var visual_root: Control = %VisualRoot
@onready var speaker_label: Label = %SpeakerLabel
@onready var name_plate: PanelContainer = %NamePlate
@onready var activity_plate: PanelContainer = %ActivityPlate
@onready var panel: PanelContainer = %Panel
@onready var body_label: Label = %BodyLabel
@onready var hint_label: Label = %HintLabel
@onready var page_label: Label = %PageLabel
@onready var advance_hint_label: Label = %AdvanceHintLabel
@onready var portrait_frame: PanelContainer = %PortraitFrame
@onready var portrait: TextureRect = %Portrait
@onready var arrow: Control = %Arrow

var _current_data: DialogueData = null
var _line_index: int = 0
var _line_text: String = ""
var _char_accum: float = 0.0
var _char_shown: int = 0
var _char_pause: float = 0.0
var _blip_cooldown: float = 0.0
var _non_space_counter: int = 0
var _is_typing: bool = false
var _t: float = 0.0
var _device: String = "kb"
var _enter_tween: Tween = null
var _voice_profile: StringName = &"talk_adult"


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
	arrow.draw.connect(_draw_arrow)
	if EventsBus.ref != null:
		if not EventsBus.ref.dialogue_requested.is_connected(_on_dialogue_requested):
			EventsBus.ref.dialogue_requested.connect(_on_dialogue_requested)
		if not EventsBus.ref.touch_controls_toggled.is_connected(_on_touch_toggled):
			EventsBus.ref.touch_controls_toggled.connect(_on_touch_toggled)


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


func _process(delta: float) -> void:
	_t += delta
	_blip_cooldown = maxf(0.0, _blip_cooldown - delta)
	if _is_typing:
		_step_typewriter(delta)
		if _is_typing and portrait_frame.visible:
			portrait.position.y = -floorf(absf(sin(_t * 14.0)) * 2.0)
	arrow.visible = true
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
		if _char_shown <= _line_text.length():
			var ch: String = _line_text.substr(_char_shown - 1, 1)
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
	_refresh_footer()
	arrow.visible = true
	arrow.queue_redraw()


func _draw_arrow() -> void:
	if _is_typing:
		# Indikator 3-batang gelombang bicara piksel tajam (pas dalam 7x8 px tanpa keluar bingkai)
		var bar_col: Color = voice_accent_color(_voice_profile)
		var hi_c: Color = bar_col.lightened(0.32)
		var base_c: Color = Color(0.20, 0.12, 0.08, 0.72)
		for i: int in 3:
			var bx: float = 1.0 + float(i * 2)
			var h_px: float = 2.0 + floorf((0.5 + 0.5 * sin(_t * 16.0 + float(i) * 2.1)) * 4.99)
			var by: float = 7.0 - h_px
			arrow.draw_rect(Rect2(bx, 7.0, 1.0, 1.0), base_c)
			arrow.draw_rect(Rect2(bx, by, 1.0, h_px), bar_col)
			arrow.draw_rect(Rect2(bx, by, 1.0, 1.0), hi_c)
		return
	var dy: float = floorf(absf(sin(_t * 5.0)) * 2.0)
	var border_col: Color = Color(0.18, 0.06, 0.05, 1.0)
	var fill_col: Color = Color(0.639, 0.161, 0.11, 1.0)
	var hi_col: Color = Color(0.92, 0.44, 0.36, 1.0)
	arrow.draw_rect(Rect2(0, dy, 7, 1), border_col)
	arrow.draw_rect(Rect2(0, dy + 1, 7, 1), border_col)
	arrow.draw_rect(Rect2(1, dy + 2, 5, 1), border_col)
	arrow.draw_rect(Rect2(2, dy + 3, 3, 1), border_col)
	arrow.draw_rect(Rect2(3, dy + 4, 1, 1), border_col)
	arrow.draw_rect(Rect2(1, dy + 1, 5, 1), hi_col)
	arrow.draw_rect(Rect2(2, dy + 2, 3, 1), fill_col)
	arrow.draw_rect(Rect2(3, dy + 3, 1, 1), fill_col)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"interact") or event.is_action_pressed(&"attack") or event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		_advance()


func _gui_input(event: InputEvent) -> void:
	if not visible:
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


## Potret kepala 22x22 dari sel diam-bawah sebuah lembar sprite (format NPC 512x224, PixelKitRig 1584x5632, atau tokoh utama).
static func portrait_from_sheet(sheet: Texture2D, custom_rect: Rect2 = Rect2()) -> Texture2D:
	if sheet == null:
		return null
	var at: AtlasTexture = AtlasTexture.new()
	at.atlas = sheet
	if custom_rect.size.x > 0.0 and custom_rect.size.y > 0.0:
		at.region = custom_rect
		return at
	var sz: Vector2 = sheet.get_size()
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
		at.region = Rect2(21, 5, 22, 22)
	else:
		return null
	return at


func _on_dialogue_requested(data: DialogueData) -> void:
	if data == null or data.line_keys.is_empty():
		return
	_current_data = data
	_line_index = 0
	var tex: Texture2D = portrait_from_sheet(pending_sheet, pending_portrait_rect)
	pending_sheet = null
	pending_portrait_rect = Rect2()
	var act: String = pending_activity.strip_edges()
	pending_activity = ""

	portrait.texture = tex
	portrait.position = Vector2.ZERO
	portrait_frame.visible = tex != null
	var has_portrait: bool = portrait_frame.visible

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

	var who: String = tr(data.speaker_key).strip_edges() if not data.speaker_key.is_empty() else ""
	_voice_profile = voice_profile_for_speaker(data.speaker_key, who, data.id)
	speaker_label.text = who
	name_plate.visible = not who.is_empty()
	if name_plate.visible:
		var left_x: float = 86.0 if has_portrait else 34.0
		var right_limit: float = (BASE_VIEWPORT_W - 34.0 - act_w - PLATE_GAP) if has_act else (BASE_VIEWPORT_W - 34.0)
		var max_name_w: float = clampf(right_limit - left_x, 44.0, 210.0)
		var fit_w: float = clampf(ceilf(_measure_label_width(speaker_label, who)) + 20.0, 44.0, max_name_w)
		name_plate.custom_minimum_size = Vector2(fit_w, 18.0)
		name_plate.offset_left = left_x
		name_plate.offset_right = left_x + fit_w
		name_plate.offset_top = -89.0
		name_plate.offset_bottom = -71.0
		name_plate.size = Vector2(fit_w, 18.0)

	visible = true
	set_process(true)
	if AudioService.ref != null:
		AudioService.ref.set_music_duck(true)
	_show_line(_line_index)
	_play_enter_tween()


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
	_enter_tween.set_parallel(true)
	_enter_tween.tween_property(visual_root, "position:y", 0.0, ENTER_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_enter_tween.tween_property(visual_root, "modulate:a", 1.0, ENTER_DUR).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _show_line(idx: int) -> void:
	_line_text = tr(_current_data.line_keys[idx])
	body_label.text = _line_text
	body_label.visible_characters = 0
	_char_accum = 0.0
	_char_shown = 0
	_char_pause = 0.0
	_non_space_counter = 0
	_is_typing = true
	portrait.position = Vector2.ZERO
	_refresh_footer()
	arrow.visible = true
	arrow.queue_redraw()
	if AudioService.ref != null:
		AudioService.ref.play_talk_blip(_voice_profile, -9.0)


func _refresh_footer() -> void:
	var total_lines: int = _current_data.line_keys.size() if _current_data != null else 0
	var badge: String = format_page_badge(_line_index, total_lines)
	page_label.text = badge
	page_label.visible = not badge.is_empty()
	var is_last: bool = _current_data == null or (_line_index + 1 >= total_lines)
	if _is_typing:
		advance_hint_label.text = ""
		advance_hint_label.visible = false
	else:
		advance_hint_label.text = device_advance_hint(_device, is_last)
		advance_hint_label.visible = true


func _advance() -> void:
	if _is_typing:
		_finish_typing_now()
		return
	_line_index += 1
	if _current_data != null and _line_index < _current_data.line_keys.size():
		_show_line(_line_index)
		return
	if _enter_tween != null and _enter_tween.is_valid():
		_enter_tween.kill()
	var finished_id: StringName = _current_data.id if _current_data != null else &""
	_current_data = null
	_line_text = ""
	hint_label.text = ""
	hint_label.visible = false
	activity_plate.visible = false
	page_label.text = ""
	advance_hint_label.text = ""
	portrait.position = Vector2.ZERO
	visible = false
	set_process(false)
	if AudioService.ref != null:
		AudioService.ref.set_music_duck(false)
	if EventsBus.ref != null:
		EventsBus.ref.dialogue_finished.emit(finished_id)

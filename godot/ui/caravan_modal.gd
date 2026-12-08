class_name CaravanModal
extends Control
## Pos Kereta & Barter Kafilah bergaya Moonlighter + Fields of Mistria (UI-11):
## - Sasis kayu-perkamen 436×250 dengan tab pita mahkota Rute Kafilah / Barter Kafilah
## - Kolom kiri: Diagram vertikal 5 pos benua, bilah progres buka, jadwal tiba (+30 mnt), & catatan barter
## - Kolom kanan: Kartu pos tujuan & paket barter berikon 1:1 tajam serta navigasi penuh

const SEAL_CLOSE_TEX: Texture2D = preload("res://assets/art/ui/seal_close.png")
const IC_MAP: Texture2D = preload("res://assets/art/ui/ic_map.png")
const IC_COMPASS: Texture2D = preload("res://assets/art/ui/ic_compass.png")
const IC_COIN: Texture2D = preload("res://assets/art/ui/ic_coin.png")
const IC_LOCK: Texture2D = preload("res://assets/art/ui/ic_lock.png")
const IC_SUN: Texture2D = preload("res://assets/art/ui/ic_sun.png")
const IC_HOLY: Texture2D = preload("res://assets/art/ui/ic_holy.png")
const IC_BOOK: Texture2D = preload("res://assets/art/ui/ic_book.png")

const COL_DIM: Color = Color(0.08, 0.06, 0.11, 0.56)
const COL_INK: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_MUTED: Color = Color(0.353, 0.302, 0.361, 1.0)
const COL_GOLD_INK: Color = Color(0.478, 0.322, 0.098, 1.0)
const COL_ACTIVE_DOT: Color = Color(0.706, 0.325, 0.035, 1.0)
const COL_GOLD_BRIGHT: Color = Color(1.0, 0.87, 0.44, 1.0)
const COL_GAIN: Color = Color(0.122, 0.302, 0.361, 1.0)
const COL_LOSS: Color = Color(0.686, 0.212, 0.184, 1.0)
const COL_DIVIDER: Color = Color(0.318, 0.259, 0.333, 0.55)
const COL_BAR_BG: Color = Color(0.227, 0.180, 0.251, 0.94)
const COL_BAR_BORDER: Color = Color(0.137, 0.110, 0.102, 1.0)

const MODAL_SIZE: Vector2 = Vector2(436.0, 250.0)

static var ref: CaravanModal = null

var _root: Control = null
var _panel: PanelContainer = null
var _title_plate: PanelContainer = null
var _title_label: Label = null
var _tabs_row: HBoxContainer = null
var _tab_travel_btn: Button = null
var _tab_trade_btn: Button = null
var _gold_plate: PanelContainer = null
var _gold_label: Label = null
var _close_btn: BaseButton = null

var _subtitle_label: Label = null
var _promo_label: Label = null
var _side_col: PanelContainer = null
var _side_scroll: ScrollContainer = null
var _side_box: VBoxContainer = null
var _list_scroll: ScrollContainer = null
var _list_box: VBoxContainer = null
var _hint_label: Label = null

var _origin_id: StringName = &"village"
var _active_tab: StringName = &"travel"
var _driver_name: String = ""

var _open_tween: Tween = null
var _nav_entries: Array[Dictionary] = []
var _nav_idx: int = -1

var _compact_btn_styles: Dictionary = {}
var _sb_plank_compact: StyleBox = null
var _sb_parch_compact: StyleBox = null
var _sb_slot_compact: StyleBox = null
var _sb_icon_frame: StyleBox = null


## Memformat estimasi keberangkatan & waktu tiba (+30 mnt) termasuk penanda lintas hari.
static func format_arrival_preview(world_hour: float) -> String:
	var cur_min: int = posmod(int(roundf(world_hour * 60.0)), 1440)
	var arr_raw: int = cur_min + 30
	var next_day: bool = arr_raw >= 1440
	var arr_min: int = arr_raw % 1440
	var suffix: String = " (Hari +1)" if next_day else ""
	return "%02d:%02d -> %02d:%02d%s" % [cur_min / 60, cur_min % 60, arr_min / 60, arr_min % 60, suffix]


## Mengembalikan nama tampilan untuk ID pos kafilah atau wilayah asal.
static func stop_display_name(stop_id: StringName) -> String:
	var st: Dictionary = CaravanDatabase.get_stop(stop_id)
	if not st.is_empty():
		return TranslationServer.translate(String(st["name_key"]))
	if WorldLayout.REGIONS.has(stop_id):
		var reg: Dictionary = WorldLayout.REGIONS[stop_id] as Dictionary
		return str(reg.get("name", String(stop_id)))
	var map_key: String = "map_%s" % String(stop_id)
	var tr_map: String = TranslationServer.translate(map_key)
	return tr_map if tr_map != map_key else String(stop_id)


## Mengembalikan ikon representatif untuk pos kafilah (gembok bila terkunci, suci bila pos aktif).
static func icon_for_stop(stop_id: StringName, is_current: bool, unlocked: bool) -> Texture2D:
	if not unlocked:
		return IC_LOCK
	if is_current:
		return IC_HOLY
	match stop_id:
		&"village":
			var ic_vil: Texture2D = InventoryMenu.icon_for(&"bread_mila")
			return ic_vil if ic_vil != null else IC_MAP
		&"meadow":
			var ic_mdw: Texture2D = InventoryMenu.icon_for(&"honey")
			return ic_mdw if ic_mdw != null else IC_SUN
		&"road":
			return IC_MAP
		&"kgate":
			var ic_kg: Texture2D = InventoryMenu.icon_for(&"iron_sword")
			return ic_kg if ic_kg != null else IC_BOOK
		&"kpasar":
			return IC_COIN
		_:
			return IC_MAP


## Mengembalikan warna semantik baris biaya barter berdasarkan status pakai & kecukupan bahan.
static func trade_status_color(used: bool, can_trade: bool) -> Color:
	if used:
		return COL_MUTED
	return COL_GAIN if can_trade else COL_LOSS


func _enter_tree() -> void:
	ref = self


func _exit_tree() -> void:
	if ref == self:
		ref = null
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if _close_btn != null and _close_btn.pressed.is_connected(close_modal):
		_close_btn.pressed.disconnect(close_modal)
	if _tab_travel_btn != null and _tab_travel_btn.pressed.is_connected(_on_tab_travel_pressed):
		_tab_travel_btn.pressed.disconnect(_on_tab_travel_pressed)
	if _tab_trade_btn != null and _tab_trade_btn.pressed.is_connected(_on_tab_trade_pressed):
		_tab_trade_btn.pressed.disconnect(_on_tab_trade_pressed)
	if EventsBus.ref != null and EventsBus.ref.caravan_requested.is_connected(_on_caravan_requested):
		EventsBus.ref.caravan_requested.disconnect(_on_caravan_requested)


func _ready() -> void:
	name = "CaravanModal"
	process_mode = Node.PROCESS_MODE_ALWAYS
	anchors_preset = PRESET_FULL_RECT
	anchor_right = 1.0
	anchor_bottom = 1.0
	visible = false
	_cache_compact_styles()
	_build_ui()
	if EventsBus.ref != null:
		EventsBus.ref.caravan_requested.connect(_on_caravan_requested)


func _cache_compact_styles() -> void:
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		var base_sb: StyleBox = get_theme_stylebox(st, "Button")
		if base_sb != null:
			var dup_sb: StyleBox = base_sb.duplicate()
			dup_sb.content_margin_left = 4.0
			dup_sb.content_margin_right = 4.0
			dup_sb.content_margin_top = 3.0 if st == "pressed" else 2.0
			dup_sb.content_margin_bottom = 1.0 if st == "pressed" else 2.0
			_compact_btn_styles[st] = dup_sb
	_sb_plank_compact = _make_compact_sb("PlankPanel", 4.0, 2.0)
	_sb_parch_compact = _make_compact_sb("ParchmentPanel", 4.0, 3.0)
	_sb_slot_compact = _make_compact_sb("SlotPanel", 4.0, 2.0)
	_sb_icon_frame = _make_compact_sb("SlotPanel", 2.0, 2.0)


func _make_compact_sb(variation: String, pad_x: float, pad_y: float) -> StyleBox:
	var base_sb: StyleBox = get_theme_stylebox("panel", variation)
	if base_sb == null:
		return null
	var dup_sb: StyleBox = base_sb.duplicate()
	dup_sb.content_margin_left = pad_x
	dup_sb.content_margin_right = pad_x
	dup_sb.content_margin_top = pad_y
	dup_sb.content_margin_bottom = pad_y
	return dup_sb


func _apply_btn_styles(btn: Button) -> void:
	if btn == null or _compact_btn_styles.is_empty():
		return
	for st: String in _compact_btn_styles.keys():
		btn.add_theme_stylebox_override(st, _compact_btn_styles[st] as StyleBox)


func _make_card_panel(variation: StringName) -> PanelContainer:
	if variation == &"ParchmentPanel" or variation == &"SlotPanel":
		var gcard: GrimoireCard = GrimoireCard.new()
		gcard.highlighted = (variation == &"SlotPanel")
		gcard.ink_seed = absi(variation.hash()) % 500 + (_list_box.get_child_count() if _list_box != null else 0) * 19
		gcard.set_card_padding(7.0, 4.5)
		return gcard
	var card: PanelContainer = PanelContainer.new()
	card.theme_type_variation = variation
	var sb: StyleBox = _sb_slot_compact if variation == &"SlotPanel" else _sb_parch_compact
	if sb != null:
		card.add_theme_stylebox_override(&"panel", sb)
	return card


func _make_icon_box(icon_tex: Texture2D, box_px: float, icon_px: float) -> PanelContainer:
	var frame: PanelContainer = PanelContainer.new()
	frame.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	frame.custom_minimum_size = Vector2(box_px, box_px)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var rect: TextureRect = TextureRect.new()
	rect.texture = icon_tex
	rect.custom_minimum_size = Vector2(icon_px, icon_px)
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame.add_child(rect)
	return frame


func _make_plank_header(icon_tex: Texture2D, text_val: String) -> PanelContainer:
	var hdr: PanelContainer = PanelContainer.new()
	hdr.theme_type_variation = &"PlankPanel"
	hdr.custom_minimum_size = Vector2(0.0, 16.0)
	if _sb_plank_compact != null:
		hdr.add_theme_stylebox_override(&"panel", _sb_plank_compact)
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override(&"separation", 4)
	hdr.add_child(hb)

	var ic: TextureRect = TextureRect.new()
	ic.texture = icon_tex
	ic.custom_minimum_size = Vector2(10.0, 10.0)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	hb.add_child(ic)

	var lbl: Label = Label.new()
	lbl.theme_type_variation = &"LightLabel"
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.clip_text = true
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl.text = text_val
	hb.add_child(lbl)
	return hdr


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.name = "Dim"
	dim.anchors_preset = PRESET_FULL_RECT
	dim.anchor_right = 1.0
	dim.anchor_bottom = 1.0
	dim.color = COL_DIM
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.name = "Center"
	center.anchors_preset = PRESET_FULL_RECT
	center.anchor_right = 1.0
	center.anchor_bottom = 1.0
	add_child(center)

	_root = Control.new()
	_root.name = "Root"
	_root.custom_minimum_size = MODAL_SIZE
	_root.size = MODAL_SIZE
	center.add_child(_root)

	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.position = Vector2(0.0, 18.0)
	_panel.custom_minimum_size = Vector2(436.0, 232.0)
	_panel.size = Vector2(436.0, 232.0)
	_root.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 0)
	margin.add_theme_constant_override(&"margin_right", 0)
	margin.add_theme_constant_override(&"margin_top", 2)
	margin.add_theme_constant_override(&"margin_bottom", 0)
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 4)
	margin.add_child(vbox)

	# SubStrip: Kusir + saldo emas + status Hari Pasar / Mode Santai / Durasi
	var sub_strip: PanelContainer = _make_card_panel(&"SlotPanel")
	sub_strip.name = "SubStrip"
	vbox.add_child(sub_strip)

	var sub_hb: HBoxContainer = HBoxContainer.new()
	sub_hb.add_theme_constant_override(&"separation", 4)
	sub_strip.add_child(sub_hb)

	var sub_ic: TextureRect = TextureRect.new()
	sub_ic.texture = IC_MAP
	sub_ic.custom_minimum_size = Vector2(14.0, 12.0)
	sub_ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sub_ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	sub_hb.add_child(sub_ic)

	_subtitle_label = Label.new()
	_subtitle_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_subtitle_label.clip_text = true
	_subtitle_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_subtitle_label.add_theme_color_override(&"font_color", COL_INK)
	sub_hb.add_child(_subtitle_label)

	_promo_label = Label.new()
	_promo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_promo_label.add_theme_color_override(&"font_color", COL_MUTED)
	sub_hb.add_child(_promo_label)

	# BodyRow 2-kolom: Peta Pos Kiri (138 px) + Daftar Rute/Barter Kanan (~276 px)
	var body_row: HBoxContainer = HBoxContainer.new()
	body_row.name = "BodyRow"
	body_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_row.add_theme_constant_override(&"separation", 6)
	vbox.add_child(body_row)

	_side_col = _make_card_panel(&"ParchmentPanel")
	_side_col.name = "SideCol"
	if _side_col is GrimoireCard:
		(_side_col as GrimoireCard).set_card_padding(5.0, 3.5)
	_side_col.custom_minimum_size = Vector2(138.0, 0.0)
	_side_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_row.add_child(_side_col)

	_side_scroll = ScrollContainer.new()
	_side_scroll.name = "SideScroll"
	_side_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_side_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_side_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_side_col.add_child(_side_scroll)

	_side_box = VBoxContainer.new()
	_side_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_side_box.add_theme_constant_override(&"separation", 1)
	_side_scroll.add_child(_side_box)

	_list_scroll = ScrollContainer.new()
	_list_scroll.name = "ListScroll"
	_list_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body_row.add_child(_list_scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override(&"separation", 4)
	_list_scroll.add_child(_list_box)

	_hint_label = Label.new()
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.clip_text = true
	_hint_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_hint_label.add_theme_color_override(&"font_color", COL_MUTED)
	vbox.add_child(_hint_label)

	# Mahkota Mengambang: TitlePlate + Tab Pita + GoldPlate + Segel Tutup
	_title_plate = PanelContainer.new()
	_title_plate.name = "TitlePlate"
	_title_plate.theme_type_variation = &"PlankPanel"
	if _sb_plank_compact != null:
		_title_plate.add_theme_stylebox_override(&"panel", _sb_plank_compact)
	_title_plate.position = Vector2(8.0, 0.0)
	_title_plate.custom_minimum_size = Vector2(136.0, 19.0)
	_title_plate.size = Vector2(136.0, 19.0)
	_root.add_child(_title_plate)

	var tp_hb: HBoxContainer = HBoxContainer.new()
	tp_hb.add_theme_constant_override(&"separation", 4)
	_title_plate.add_child(tp_hb)

	var tp_ic: TextureRect = TextureRect.new()
	tp_ic.texture = IC_MAP
	tp_ic.custom_minimum_size = Vector2(14.0, 12.0)
	tp_ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tp_ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	tp_hb.add_child(tp_ic)

	_title_label = Label.new()
	_title_label.theme_type_variation = &"LightLabel"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.clip_text = true
	_title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title_label.text = tr("ui_caravan_title")
	tp_hb.add_child(_title_label)

	_tabs_row = HBoxContainer.new()
	_tabs_row.name = "TabsRow"
	_tabs_row.position = Vector2(147.0, 1.0)
	_tabs_row.add_theme_constant_override(&"separation", 3)
	_root.add_child(_tabs_row)

	_tab_travel_btn = Button.new()
	_tab_travel_btn.custom_minimum_size = Vector2(80.0, 19.0)
	_tab_travel_btn.focus_mode = Control.FOCUS_NONE
	_tab_travel_btn.clip_text = true
	_tab_travel_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_tab_travel_btn.text = tr("ui_caravan_tab_travel")
	_tab_travel_btn.pressed.connect(_on_tab_travel_pressed)
	_tabs_row.add_child(_tab_travel_btn)

	_tab_trade_btn = Button.new()
	_tab_trade_btn.custom_minimum_size = Vector2(88.0, 19.0)
	_tab_trade_btn.focus_mode = Control.FOCUS_NONE
	_tab_trade_btn.clip_text = true
	_tab_trade_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_tab_trade_btn.text = tr("ui_caravan_tab_trade")
	_tab_trade_btn.pressed.connect(_on_tab_trade_pressed)
	_tabs_row.add_child(_tab_trade_btn)

	_gold_plate = PanelContainer.new()
	_gold_plate.name = "GoldPlate"
	_gold_plate.theme_type_variation = &"PlankPanel"
	if _sb_plank_compact != null:
		_gold_plate.add_theme_stylebox_override(&"panel", _sb_plank_compact)
	_gold_plate.position = Vector2(325.0, 0.0)
	_gold_plate.custom_minimum_size = Vector2(78.0, 19.0)
	_gold_plate.size = Vector2(78.0, 19.0)
	_root.add_child(_gold_plate)

	var gp_hb: HBoxContainer = HBoxContainer.new()
	gp_hb.add_theme_constant_override(&"separation", 3)
	_gold_plate.add_child(gp_hb)

	var gp_ic: TextureRect = TextureRect.new()
	gp_ic.texture = IC_COIN
	gp_ic.custom_minimum_size = Vector2(8.0, 8.0)
	gp_ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gp_ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	gp_hb.add_child(gp_ic)

	_gold_label = Label.new()
	_gold_label.theme_type_variation = &"LightLabel"
	_gold_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_gold_label.clip_text = true
	_gold_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_gold_label.add_theme_color_override(&"font_color", COL_GOLD_BRIGHT)
	_gold_label.text = "0 G"
	gp_hb.add_child(_gold_label)

	var seal_btn: TextureButton = TextureButton.new()
	seal_btn.name = "CloseBtn"
	seal_btn.position = Vector2(414.0, 0.0)
	seal_btn.custom_minimum_size = Vector2(20.0, 20.0)
	seal_btn.size = Vector2(20.0, 20.0)
	seal_btn.focus_mode = Control.FOCUS_ALL
	seal_btn.texture_normal = SEAL_CLOSE_TEX
	seal_btn.ignore_texture_size = true
	seal_btn.stretch_mode = TextureButton.STRETCH_KEEP_CENTERED
	seal_btn.tooltip_text = tr("ui_close")
	seal_btn.pressed.connect(close_modal)
	_root.add_child(seal_btn)
	_close_btn = seal_btn
	GrimoireOrnaments.attach_panel_vines(_root, _panel, true)


func _on_tab_travel_pressed() -> void:
	switch_tab(&"travel")


func _on_tab_trade_pressed() -> void:
	switch_tab(&"trade")


func _play_audio(id: StringName, is_ui: bool = true) -> void:
	if AudioService.ref == null or AudioServer.get_driver_name() == "Dummy":
		return
	if is_ui:
		AudioService.ref.play_ui_id(id)
	else:
		AudioService.ref.play_sfx_id(id)


func _update_hint_text() -> void:
	if _hint_label == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var is_touch: bool = gs != null and gs.is_touch_enabled()
	_hint_label.text = "Ketuk tab Rute/Barter · Ketuk pos atau X" if is_touch else "[Q/E] Tab · [W/S] Pilih · [Enter] Aksi · [Esc] Tutup"


func is_open() -> bool:
	return visible


func close_modal() -> void:
	if not visible:
		return
	_play_audio(&"ui_click", true)
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if _root != null:
		_root.scale = Vector2.ONE
		_root.modulate = Color.WHITE
	visible = false
	if get_tree() != null:
		get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close_modal()
		return
	if event.is_action_pressed(&"ui_up") or _is_key_just_pressed(event, KEY_W):
		get_viewport().set_input_as_handled()
		_move_nav(-1)
		return
	if event.is_action_pressed(&"ui_down") or _is_key_just_pressed(event, KEY_S):
		get_viewport().set_input_as_handled()
		_move_nav(1)
		return
	if _is_key_just_pressed(event, KEY_Q):
		get_viewport().set_input_as_handled()
		switch_tab(&"travel")
		return
	if _is_key_just_pressed(event, KEY_E):
		get_viewport().set_input_as_handled()
		switch_tab(&"trade")
		return
	if event is InputEventJoypadButton:
		var jb: InputEventJoypadButton = event as InputEventJoypadButton
		if jb.pressed:
			if jb.button_index == JOY_BUTTON_LEFT_SHOULDER:
				get_viewport().set_input_as_handled()
				switch_tab(&"travel")
			elif jb.button_index == JOY_BUTTON_RIGHT_SHOULDER:
				get_viewport().set_input_as_handled()
				switch_tab(&"trade")


func _is_key_just_pressed(event: InputEvent, kc: Key) -> bool:
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		return kev.pressed and not kev.echo and kev.keycode == kc
	return false


func _move_nav(delta: int) -> void:
	if _nav_entries.is_empty():
		if _list_scroll != null:
			_list_scroll.scroll_vertical = maxi(0, _list_scroll.scroll_vertical + delta * 32)
		return
	var cur: int = _nav_idx
	if cur < 0:
		for i: int in _nav_entries.size():
			var b: Button = _nav_entries[i].get("btn", null) as Button
			if b != null and is_instance_valid(b) and b.has_focus():
				cur = i
				break
	var next_idx: int = clampi((0 if cur < 0 else cur) + delta, 0, _nav_entries.size() - 1)
	if next_idx != _nav_idx:
		_nav_idx = next_idx
		_play_audio(&"ui_click", true)
	var target_btn: Button = _nav_entries[_nav_idx].get("btn", null) as Button
	if target_btn != null and is_instance_valid(target_btn):
		target_btn.grab_focus()
	var card: Control = _nav_entries[_nav_idx].get("card", null) as Control
	if card != null:
		_scroll_list_to_card(card)


func _wire_nav_neighbors() -> void:
	if _nav_entries.size() < 2:
		return
	for i: int in _nav_entries.size():
		var b: Button = _nav_entries[i].get("btn", null) as Button
		if b == null:
			continue
		var prev_b: Button = _nav_entries[i - 1].get("btn", null) as Button if i > 0 else b
		var next_b: Button = _nav_entries[i + 1].get("btn", null) as Button if i + 1 < _nav_entries.size() else b
		b.focus_neighbor_top = b.get_path_to(prev_b)
		b.focus_neighbor_bottom = b.get_path_to(next_b)


func _scroll_list_to_card(card: Control) -> void:
	if _list_scroll == null or card == null or not is_instance_valid(card) or not card.is_inside_tree():
		return
	if card.size.y <= 0.0 or _list_scroll.size.y <= 0.0:
		return
	var top_y: float = card.position.y
	var bot_y: float = top_y + card.size.y
	var cur_y: float = float(_list_scroll.scroll_vertical)
	if top_y < cur_y:
		_list_scroll.scroll_vertical = int(floorf(top_y))
	elif bot_y > cur_y + _list_scroll.size.y:
		_list_scroll.scroll_vertical = int(ceilf(bot_y - _list_scroll.size.y))


func _can_open_modal() -> bool:
	if visible:
		return false
	if get_tree() != null and get_tree().paused:
		return false
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return false
	if SceneService.ref != null and SceneService.ref.is_busy():
		return false
	var ui_layer: Node = get_parent()
	if ui_layer != null:
		var ts: CanvasItem = ui_layer.get_node_or_null(^"TitleScreen") as CanvasItem
		if ts != null and ts.visible:
			return false
	return true


func _on_caravan_requested(origin_region_id: StringName, driver_name: String) -> void:
	if not _can_open_modal():
		return
	var gs: GameStateStore = GameStateStore.ref
	_origin_id = origin_region_id
	if _origin_id == &"" and gs != null:
		_origin_id = WorldLayout.id_from_path(gs.current_map)
	_driver_name = driver_name
	_active_tab = &"travel"
	_refresh_subtitle(_driver_name)
	_update_hint_text()
	visible = true
	if get_tree() != null:
		get_tree().paused = true
	_play_audio(&"ui_click", true)
	_rebuild()
	_play_open_tween()


func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if _root == null:
		return
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		_root.scale = Vector2.ONE
		_root.modulate = Color.WHITE
		return
	_root.pivot_offset = MODAL_SIZE * 0.5
	_root.scale = Vector2(0.94, 0.94)
	_root.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_parallel(true)
	_open_tween.tween_property(_root, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(_root, "modulate:a", 1.0, 0.12)


func _refresh_subtitle(driver_name: String = "") -> void:
	if not driver_name.is_empty():
		_driver_name = driver_name
	var gs: GameStateStore = GameStateStore.ref
	var gold_amt: int = gs.gold if gs != null else 0
	var driver_txt: String = _driver_name if not _driver_name.is_empty() else tr("npc_kafilah_name")
	_title_label.text = tr("ui_caravan_title")
	_subtitle_label.text = "%s · Emasmu: %d G" % [driver_txt, gold_amt]
	if _gold_label != null:
		_gold_label.text = "%d G" % gold_amt
	if _promo_label != null:
		if gs != null and gs.is_market_day():
			_promo_label.text = "Hari Pasar: -50% & Lot Spesial"
			_promo_label.add_theme_color_override(&"font_color", COL_GOLD_INK)
		elif gs != null and gs.relaxed_mode:
			_promo_label.text = "Mode Santai: Gratis"
			_promo_label.add_theme_color_override(&"font_color", COL_GAIN)
		else:
			_promo_label.text = "Durasi: +30 mnt/Rute"
			_promo_label.add_theme_color_override(&"font_color", COL_MUTED)


func switch_tab(tab_id: StringName) -> void:
	var tgt: StringName = &"trade" if tab_id == &"trade" else &"travel"
	if _active_tab == tgt:
		return
	_active_tab = tgt
	_play_audio(&"ui_click", true)
	_rebuild()


func get_active_tab() -> StringName:
	return _active_tab


func _clear_children(container: Node) -> void:
	if container == null:
		return
	for ch: Node in container.get_children():
		container.remove_child(ch)
		ch.queue_free()


func _rebuild() -> void:
	_nav_entries.clear()
	_nav_idx = -1
	_clear_children(_side_box)
	_clear_children(_list_box)
	if _list_scroll != null:
		_list_scroll.scroll_vertical = 0

	if _tab_travel_btn != null:
		_tab_travel_btn.theme_type_variation = &"TabOn" if _active_tab == &"travel" else &"TabOff"
	if _tab_trade_btn != null:
		_tab_trade_btn.theme_type_variation = &"TabOn" if _active_tab == &"trade" else &"TabOff"

	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return

	var stop_entries: Array[Dictionary] = CaravanDatabase.stops_for(_origin_id, gs.visited_maps, gs.relaxed_mode, gs.is_market_day())
	_rebuild_side_panel(gs, stop_entries)

	if _active_tab == &"trade":
		_rebuild_trade_list(gs)
	else:
		_rebuild_travel_list(gs, stop_entries)

	_wire_nav_neighbors()
	if not _nav_entries.is_empty():
		_nav_idx = 0
		(_nav_entries[0]["btn"] as Button).grab_focus()
	elif _close_btn != null:
		_close_btn.grab_focus()


func _rebuild_side_panel(gs: GameStateStore, stop_entries: Array[Dictionary]) -> void:
	_side_box.add_child(_make_plank_header(IC_COMPASS, "Pos: %s" % stop_display_name(_origin_id)))

	var route_list: VBoxContainer = VBoxContainer.new()
	route_list.add_theme_constant_override(&"separation", 0)
	_side_box.add_child(route_list)

	var unlocked_cnt: int = 0
	for entry: Dictionary in stop_entries:
		var sid: StringName = entry["id"] as StringName
		var is_cur: bool = bool(entry["is_current"])
		var unlocked: bool = bool(entry["unlocked"])
		if unlocked:
			unlocked_cnt += 1

		var r_hb: HBoxContainer = HBoxContainer.new()
		r_hb.add_theme_constant_override(&"separation", 4)
		var dot_wrap: ColorRect = ColorRect.new()
		dot_wrap.custom_minimum_size = Vector2(7.0, 7.0)
		dot_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot_wrap.color = COL_INK if is_cur else Color(COL_INK.r, COL_INK.g, COL_INK.b, 0.0)
		var dot: ColorRect = ColorRect.new()
		dot.position = Vector2(1.0, 1.0)
		dot.size = Vector2(5.0, 5.0)
		dot.color = COL_ACTIVE_DOT if is_cur else (COL_GAIN if unlocked else COL_MUTED)
		dot_wrap.add_child(dot)
		r_hb.add_child(dot_wrap)

		var r_lbl: Label = Label.new()
		r_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r_lbl.clip_text = true
		r_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		r_lbl.text = stop_display_name(sid)
		r_lbl.add_theme_color_override(&"font_color", COL_ACTIVE_DOT if is_cur else (COL_INK if unlocked else COL_MUTED))
		r_hb.add_child(r_lbl)
		route_list.add_child(r_hb)

	var cnt_lbl: Label = Label.new()
	cnt_lbl.text = "Pos Terbuka: %d/%d" % [unlocked_cnt, stop_entries.size()]
	cnt_lbl.add_theme_color_override(&"font_color", COL_MUTED)
	_side_box.add_child(cnt_lbl)

	var bar: HudGradientBar = HudGradientBar.new()
	bar.custom_minimum_size = Vector2(0.0, 4.0)
	bar.bg_color = COL_BAR_BG
	bar.border_color = COL_BAR_BORDER
	bar.show_ghost = false
	if unlocked_cnt >= stop_entries.size():
		bar.fill_top = Color(0.24, 0.66, 0.30, 1.0)
		bar.fill_bottom = Color(0.14, 0.44, 0.19, 1.0)
		bar.highlight = Color(0.54, 0.88, 0.56, 1.0)
	else:
		bar.fill_top = Color(0.84, 0.60, 0.20, 1.0)
		bar.fill_bottom = Color(0.62, 0.40, 0.11, 1.0)
		bar.highlight = Color(0.98, 0.84, 0.46, 1.0)
	var ratio: float = float(unlocked_cnt) / maxf(1.0, float(stop_entries.size()))
	bar.set_ratios(ratio, ratio)
	_side_box.add_child(bar)

	var info_card: PanelContainer = _make_card_panel(&"SlotPanel")
	if info_card is GrimoireCard:
		(info_card as GrimoireCard).set_card_padding(4.5, 2.5)
	_side_box.add_child(info_card)

	var info_vb: VBoxContainer = VBoxContainer.new()
	info_vb.add_theme_constant_override(&"separation", 0)
	info_card.add_child(info_vb)

	if _active_tab == &"trade":
		var head_l: Label = Label.new()
		head_l.text = "Catatan Barter"
		head_l.add_theme_color_override(&"font_color", COL_GOLD_INK)
		info_vb.add_child(head_l)

		var done_tr: int = int(gs.flags.get("caravan_trades_done", 0))
		var body_l: Label = Label.new()
		body_l.clip_text = true
		body_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		body_l.add_theme_color_override(&"font_color", COL_INK)
		body_l.text = "1x/hari · Total: %d" % done_tr
		info_vb.add_child(body_l)

		var sp_l: Label = Label.new()
		sp_l.clip_text = true
		sp_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		if gs.is_market_day():
			sp_l.text = "Lot Spesial hari ini!"
			sp_l.add_theme_color_override(&"font_color", COL_GAIN)
		else:
			sp_l.text = "Lot tiap Hari Pasar"
			sp_l.add_theme_color_override(&"font_color", COL_MUTED)
		info_vb.add_child(sp_l)
	else:
		var head_t: Label = Label.new()
		head_t.text = "Jadwal Kereta"
		head_t.add_theme_color_override(&"font_color", COL_GOLD_INK)
		info_vb.add_child(head_t)

		var eta_l: Label = Label.new()
		eta_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		eta_l.add_theme_constant_override(&"line_spacing", 0)
		eta_l.add_theme_color_override(&"font_color", COL_INK)
		eta_l.text = format_arrival_preview(gs.world_hour)
		info_vb.add_child(eta_l)

		var note_l: Label = Label.new()
		note_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note_l.add_theme_constant_override(&"line_spacing", 0)
		if gs.is_market_day():
			note_l.text = "Subsidi Hari Pasar (-50%)."
			note_l.add_theme_color_override(&"font_color", COL_GOLD_INK)
		elif gs.relaxed_mode:
			note_l.text = "Perjalanan gratis aktif."
			note_l.add_theme_color_override(&"font_color", COL_GAIN)
		else:
			note_l.text = "Kunjungi wilayah buka pos."
			note_l.add_theme_color_override(&"font_color", COL_MUTED)
		info_vb.add_child(note_l)


func _rebuild_travel_list(gs: GameStateStore, entries: Array[Dictionary]) -> void:
	var is_mkt: bool = gs.is_market_day()
	for entry: Dictionary in entries:
		var st: Dictionary = entry["stop"] as Dictionary
		var sid: StringName = entry["id"] as StringName
		var is_cur: bool = bool(entry["is_current"])
		var unlocked: bool = bool(entry["unlocked"])
		var fare: int = int(entry["fare"])

		var card: PanelContainer = _make_card_panel(&"SlotPanel" if (is_cur or not unlocked) else &"ParchmentPanel")
		if not unlocked:
			card.modulate.a = 0.78
		_list_box.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 5)
		card.add_child(row)

		row.add_child(_make_icon_box(icon_for_stop(sid, is_cur, unlocked), 22.0, 16.0))

		var col: VBoxContainer = VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override(&"separation", 1)
		row.add_child(col)

		var top_hb: HBoxContainer = HBoxContainer.new()
		top_hb.add_theme_constant_override(&"separation", 4)
		col.add_child(top_hb)

		var lbl_t: Label = Label.new()
		lbl_t.theme_type_variation = &"HeadLabel"
		lbl_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_t.text = tr(String(st["name_key"]))
		top_hb.add_child(lbl_t)

		var pill_txt: String = ""
		var pill_col: Color = COL_MUTED
		if is_cur:
			pill_txt = "[Di Sini]"
			pill_col = COL_GOLD_INK
		elif not unlocked:
			pill_txt = "[Terkunci]"
			pill_col = COL_LOSS
		elif fare == 0:
			pill_txt = "[Gratis]"
			pill_col = COL_GAIN
		elif is_mkt:
			pill_txt = "[-50%]"
			pill_col = COL_GOLD_INK
		if not pill_txt.is_empty():
			var pill_l: Label = Label.new()
			pill_l.text = pill_txt
			pill_l.add_theme_color_override(&"font_color", pill_col)
			top_hb.add_child(pill_l)

		var lbl_d: Label = Label.new()
		lbl_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_d.add_theme_color_override(&"font_color", COL_INK if unlocked else COL_MUTED)
		lbl_d.text = str(st.get("subtitle", "")) if unlocked else "Kunjungi wilayah ini lebih dulu untuk membuka pos kafilah."
		col.add_child(lbl_d)

		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(74.0, 22.0)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_apply_btn_styles(btn)
		if is_cur:
			btn.text = "Pos Ini"
			btn.disabled = true
			btn.focus_mode = Control.FOCUS_NONE
		elif not unlocked:
			btn.text = "Terkunci"
			btn.disabled = true
			btn.focus_mode = Control.FOCUS_NONE
		else:
			var can_pay: bool = gs.gold >= fare
			btn.text = "Gratis" if fare == 0 else ("Naik (%dG)" % fare)
			btn.disabled = not can_pay
			btn.focus_mode = Control.FOCUS_ALL if can_pay else Control.FOCUS_NONE
			if can_pay:
				btn.pressed.connect(func() -> void: travel_to(sid))
				btn.focus_entered.connect(func() -> void: _scroll_list_to_card(card))
				_nav_entries.append({"btn": btn, "card": card})
		row.add_child(btn)


func _rebuild_trade_list(gs: GameStateStore) -> void:
	var offers: Array[Dictionary] = CaravanTradeDatabase.offers_for(_origin_id, gs)
	for entry: Dictionary in offers:
		var offer: Dictionary = entry["offer"] as Dictionary
		var oid: StringName = entry["id"] as StringName
		var used: bool = bool(entry["used"])
		var can_tr: bool = bool(entry["can_trade"])
		var icon_id: StringName = offer.get("icon_id", &"shard") as StringName
		var is_special: bool = oid == &"barter_market_day_special"

		var card: PanelContainer = _make_card_panel(&"SlotPanel" if used else &"ParchmentPanel")
		if used:
			card.modulate.a = 0.78
		_list_box.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 5)
		card.add_child(row)

		var o_ic: Texture2D = InventoryMenu.icon_for(icon_id)
		row.add_child(_make_icon_box(o_ic if o_ic != null else IC_COIN, 22.0, 16.0))

		var col: VBoxContainer = VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override(&"separation", 1)
		row.add_child(col)

		var top_hb: HBoxContainer = HBoxContainer.new()
		top_hb.add_theme_constant_override(&"separation", 4)
		col.add_child(top_hb)

		var lbl_t: Label = Label.new()
		lbl_t.theme_type_variation = &"HeadLabel"
		lbl_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var base_n: String = tr(String(offer["name_key"]))
		lbl_t.text = ("%s [Hari Pasar]" % base_n) if is_special else base_n
		top_hb.add_child(lbl_t)

		var lbl_st: Label = Label.new()
		lbl_st.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		lbl_st.text = "Habis" if used else ("Siap" if can_tr else "Kurang")
		lbl_st.add_theme_color_override(&"font_color", trade_status_color(used, can_tr))
		top_hb.add_child(lbl_st)

		var lbl_give: Label = Label.new()
		lbl_give.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_give.add_theme_color_override(&"font_color", trade_status_color(used, can_tr))
		lbl_give.text = "Beri: %s" % str(entry["cost_text"])
		col.add_child(lbl_give)

		var lbl_get: Label = Label.new()
		lbl_get.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_get.add_theme_color_override(&"font_color", COL_MUTED if used else COL_GOLD_INK)
		lbl_get.text = "Dapat: %s" % str(entry["reward_text"])
		col.add_child(lbl_get)

		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(68.0, 22.0)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_apply_btn_styles(btn)
		btn.text = tr("ui_caravan_trade_done") if used else tr("ui_caravan_trade_btn")
		btn.disabled = not can_tr
		btn.focus_mode = Control.FOCUS_ALL if can_tr else Control.FOCUS_NONE
		if can_tr:
			btn.pressed.connect(func() -> void: trade_offer(oid))
			btn.focus_entered.connect(func() -> void: _scroll_list_to_card(card))
			_nav_entries.append({"btn": btn, "card": card})
		row.add_child(btn)


func trade_offer(offer_id: StringName) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return false
	var res: Dictionary = CaravanTradeDatabase.execute_trade(gs, offer_id)
	if not bool(res.get("ok", false)):
		return false
	_play_audio(&"heal", false)
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_caravan_traded") % str(res["reward_text"]))
	_refresh_subtitle()
	_rebuild()
	return true


## Memproses perjalanan cepat Kereta Kafilah (dipanggil tombol UI maupun suite uji headless).
func travel_to(dest_id: StringName) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return false
	var st: Dictionary = CaravanDatabase.get_stop(dest_id)
	if st.is_empty():
		return false
	if dest_id == _origin_id or not CaravanDatabase.is_stop_unlocked(dest_id, gs.visited_maps):
		return false
	var fare: int = CaravanDatabase.compute_fare(_origin_id, dest_id, gs.relaxed_mode, gs.is_market_day())
	if gs.gold < fare:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_not_enough_gold") % fare)
		return false
	gs.gold -= fare
	var next_hour: float = gs.world_hour + 0.5
	var day_delta: int = int(floor(next_hour / 24.0))
	if day_delta > 0:
		gs.world_day += day_delta
	gs.world_hour = fposmod(next_hour, 24.0)
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.time_of_day_changed.emit(gs.world_hour)
		if day_delta > 0:
			EventsBus.ref.day_changed.emit(gs.world_day, gs.day_of_week())
		EventsBus.ref.notification_requested.emit(tr("msg_caravan_travel") % tr(String(st["name_key"])))
	close_modal()
	if SceneService.ref != null and not SceneService.ref.is_busy():
		var dest_path: String = str(st.get("path", ""))
		var dest_spawn: StringName = st.get("spawn_id", &"default") as StringName
		SceneService.ref.change_map(dest_path, dest_spawn, DisplayServer.get_name() != "headless")
	return true

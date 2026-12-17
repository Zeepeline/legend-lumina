class_name CaravanModal
extends Control
## Pos Kereta & Barter Kafilah bergaya Moonlighter + Fields of Mistria (UI-11):
## - Sasis kayu-perkamen 436×250 dengan tab pita mahkota Rute Kafilah / Barter Kafilah
## - Kolom kiri: Diagram vertikal 5 pos benua, bilah progres buka, jadwal tiba (+30 mnt), & catatan barter
## - Kolom kanan: Kartu pos tujuan & paket barter berikon 1:1 tajam serta navigasi penuh

const SEAL_CLOSE_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_close.png")
const IC_MAP: Texture2D = preload("res://assets/art/ui/ic_map.png")
const IC_COMPASS: Texture2D = preload("res://assets/art/ui/ic_compass.png")
const IC_COIN: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_hud_coin.png")
const IC_LOCK: Texture2D = preload("res://assets/art/ui/ic_lock.png")
const IC_SUN: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_hud_sun.png")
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

const MODAL_SIZE: Vector2 = Vector2(452.0, 260.0)
const TWEEN_DUR: float = 0.14
const FEEDER_VILLAGE_IDS: Array[StringName] = [
	&"desa_pertanian",
	&"desa_rempah",
	&"desa_ternak",
	&"desa_pesisir",
]
const FLEET_CORRIDOR_STOPS: Dictionary = {
	&"kafilah_poros_barat": [&"village", &"road", &"kgate", &"kpasar"],
	&"kafilah_lumbung_barat": [&"desa_pertanian", &"village", &"road", &"kgate", &"kpasar"],
	&"kafilah_kebun_rempah": [&"desa_rempah", &"road", &"kgate", &"kpasar"],
	&"kafilah_timur_mahesa": [&"desa_pesisir", &"desa_ternak", &"meadow", &"ibu_kota"],
	&"kafilah_kerajaan": [&"kpasar", &"kgate", &"ibu_kota"],
	&"tongkang_sungai_senja": [&"village", &"road"],
	&"perahu_teluk_pesisir": [&"desa_pesisir", &"road"],
}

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
var _sb_side_inset: StyleBoxFlat = null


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
		&"desa_pertanian":
			var ic_tan: Texture2D = InventoryMenu.icon_for(&"wheat_sack")
			return ic_tan if ic_tan != null else IC_MAP
		&"desa_rempah":
			var ic_rem: Texture2D = InventoryMenu.icon_for(&"herb")
			return ic_rem if ic_rem != null else IC_MAP
		&"desa_ternak":
			var ic_ter: Texture2D = InventoryMenu.icon_for(&"wool_fleece")
			return ic_ter if ic_ter != null else IC_MAP
		&"desa_pesisir":
			var ic_pes: Texture2D = InventoryMenu.icon_for(&"sea_salt")
			return ic_pes if ic_pes != null else IC_MAP
		&"ibu_kota":
			return IC_COIN
		_:
			return IC_MAP


## Mengembalikan warna semantik baris biaya barter berdasarkan status pakai & kecukupan bahan.
static func trade_status_color(used: bool, can_trade: bool) -> Color:
	if used:
		return COL_MUTED
	return COL_GAIN if can_trade else COL_LOSS


## Menyusun lencana permintaan pasar live untuk kartu pos kafilah ({"text": String, "color": Color}).
static func stop_market_demand_badge(gs: GameStateStore, stop_id: StringName) -> Dictionary:
	if gs == null or gs.economy_sim == null or stop_id == &"":
		return {"text": "", "color": COL_MUTED}
	var econ: WorldEconomySim = gs.economy_sim
	var flags: Dictionary = gs.flags
	var inv: Dictionary = gs.inventory
	var bag_urgent: Array[String] = []
	var bag_deficit: Array[String] = []
	var urgent_only: Array[String] = []
	var deficit_only: Array[String] = []
	var surplus_list: Array[String] = []
	for item_id: StringName in WorldEconomySim.TRADE_COMMODITIES:
		var tag: Dictionary = econ.get_supply_tag(stop_id, item_id, flags)
		var lvl: int = int(tag.get("level", 0))
		var is_disr: bool = bool(tag.get("is_disrupted", false))
		var iname: String = ItemDatabase.display_name(item_id).replace("\u2013", "-").replace("\u2014", "-")
		if lvl <= -1 or is_disr:
			var have: int = InventoryLogic.count_item(inv, item_id)
			var is_urg: bool = lvl <= -2 or is_disr
			if have > 0:
				if is_urg:
					bag_urgent.append("%s! [Tas]" % iname)
				else:
					bag_deficit.append("%s [Tas]" % iname)
			elif is_urg:
				urgent_only.append("%s!" % iname)
			else:
				deficit_only.append(iname)
		elif lvl >= 1:
			surplus_list.append(iname)

	var picked: PackedStringArray = PackedStringArray()
	var has_bag: bool = false
	var has_urgent: bool = false
	for s: String in bag_urgent:
		if picked.size() >= 2:
			break
		picked.append(s)
		has_bag = true
		has_urgent = true
	for s: String in bag_deficit:
		if picked.size() >= 2:
			break
		picked.append(s)
		has_bag = true
	for s: String in urgent_only:
		if picked.size() >= 2:
			break
		picked.append(s)
		has_urgent = true
	for s: String in deficit_only:
		if picked.size() >= 2:
			break
		picked.append(s)

	var mkt_suffix: String = " · Pasar -15%" if gs.is_market_day() else ""
	if not picked.is_empty():
		var prefix: String = "Mendesak! Dicari: " if has_urgent else "Dicari: "
		var badge_col: Color = COL_GAIN if has_bag else (COL_LOSS if has_urgent else COL_GOLD_INK)
		return {
			"text": "%s%s%s" % [prefix, ", ".join(picked), mkt_suffix],
			"color": badge_col,
		}
	if not surplus_list.is_empty():
		var surp_pick: PackedStringArray = PackedStringArray()
		for sp: String in surplus_list:
			if surp_pick.size() >= 2:
				break
			surp_pick.append(sp)
		return {
			"text": "Surplus: %s%s" % [", ".join(surp_pick), mkt_suffix],
			"color": COL_GOLD_INK if gs.is_market_day() else COL_MUTED,
		}
	if gs.is_market_day():
		return {
			"text": "Pasar transit stabil · Pasar -15%",
			"color": COL_GOLD_INK,
		}
	return {
		"text": "Pasar: Pasokan transit stabil",
		"color": COL_MUTED,
	}


## Mengembalikan daftar jalur cabang desa pemasok yang bermuara ke pos kafilah tertentu.
static func _feeder_routes_for_hub(hub_stop_id: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for fid: StringName in FEEDER_VILLAGE_IDS:
		var fr: Dictionary = CaravanDatabase.feeder_route_for(fid)
		if not fr.is_empty() and (fr.get("hub_stop_id", &"") as StringName) == hub_stop_id:
			out.append(fr)
	return out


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
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
			dup_sb.content_margin_left = 8.0
			dup_sb.content_margin_right = 8.0
			dup_sb.content_margin_top = 5.0 if st == "pressed" else 4.0
			dup_sb.content_margin_bottom = 4.0 if st == "pressed" else 5.0
			_compact_btn_styles[st] = dup_sb
	_sb_plank_compact = _make_compact_sb("PlankPanel", 10.0, 5.0)
	_sb_parch_compact = _make_compact_sb("ParchmentPanel", 16.0, 11.0)
	_sb_slot_compact = _make_compact_sb("SlotPanel", 14.0, 10.0)
	var icon_sb: StorybookStyleBox = StorybookStyleBox.create(&"slot_inset", 143)
	icon_sb.draw_shadow = false
	icon_sb.content_margin_left = 4.0
	icon_sb.content_margin_right = 4.0
	icon_sb.content_margin_top = 4.0
	icon_sb.content_margin_bottom = 4.0
	_sb_icon_frame = icon_sb
	var inset_sb: StyleBoxFlat = StyleBoxFlat.new()
	inset_sb.bg_color = Color(0.890, 0.845, 0.745, 0.72)
	inset_sb.border_color = Color(0.490, 0.410, 0.340, 0.55)
	inset_sb.set_border_width_all(1)
	inset_sb.set_corner_radius_all(2)
	inset_sb.corner_detail = 1
	inset_sb.anti_aliasing = false
	inset_sb.content_margin_left = 10.0
	inset_sb.content_margin_top = 7.0
	inset_sb.content_margin_right = 10.0
	inset_sb.content_margin_bottom = 7.0
	_sb_side_inset = inset_sb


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
		gcard.set_card_padding(16.0, 11.0)
		return gcard
	var card: PanelContainer = PanelContainer.new()
	card.theme_type_variation = variation
	var sb: StyleBox = _sb_slot_compact if variation == &"SlotPanel" else _sb_parch_compact
	if sb != null:
		card.add_theme_stylebox_override(&"panel", sb)
	return card


func _make_side_inset_card() -> PanelContainer:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if _sb_side_inset != null:
		card.add_theme_stylebox_override(&"panel", _sb_side_inset)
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
	dim.color = COL_DIM
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center: CenterContainer = CenterContainer.new()
	center.name = "Center"
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_root = Control.new()
	_root.name = "Root"
	_root.custom_minimum_size = MODAL_SIZE
	_root.size = MODAL_SIZE
	center.add_child(_root)

	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.position = Vector2(0.0, 18.0)
	_panel.custom_minimum_size = Vector2(MODAL_SIZE.x, MODAL_SIZE.y - 18.0)
	_panel.size = Vector2(MODAL_SIZE.x, MODAL_SIZE.y - 18.0)
	_root.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 2)
	margin.add_theme_constant_override(&"margin_right", 2)
	margin.add_theme_constant_override(&"margin_top", 5)
	margin.add_theme_constant_override(&"margin_bottom", 2)
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 5)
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
		(_side_col as GrimoireCard).set_card_padding(16.0, 11.0)
	_side_col.custom_minimum_size = Vector2(162.0, 0.0)
	_side_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_row.add_child(_side_col)

	_side_scroll = ScrollContainer.new()
	_side_scroll.name = "SideScroll"
	_side_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_side_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_side_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_side_col.add_child(_side_scroll)

	var side_pad: MarginContainer = MarginContainer.new()
	side_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side_pad.add_theme_constant_override(&"margin_left", 2)
	side_pad.add_theme_constant_override(&"margin_right", 6)
	side_pad.add_theme_constant_override(&"margin_top", 2)
	side_pad.add_theme_constant_override(&"margin_bottom", 4)
	_side_scroll.add_child(side_pad)

	_side_box = VBoxContainer.new()
	_side_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_side_box.add_theme_constant_override(&"separation", 3)
	side_pad.add_child(_side_box)

	_list_scroll = ScrollContainer.new()
	_list_scroll.name = "ListScroll"
	_list_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body_row.add_child(_list_scroll)

	var list_pad: MarginContainer = MarginContainer.new()
	list_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_pad.add_theme_constant_override(&"margin_left", 0)
	list_pad.add_theme_constant_override(&"margin_right", 6)
	list_pad.add_theme_constant_override(&"margin_top", 0)
	list_pad.add_theme_constant_override(&"margin_bottom", 4)
	_list_scroll.add_child(list_pad)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override(&"separation", 5)
	list_pad.add_child(_list_box)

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
	_tab_travel_btn.focus_mode = Control.FOCUS_ALL
	_tab_travel_btn.clip_text = true
	_tab_travel_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_tab_travel_btn.text = tr("ui_caravan_tab_travel")
	_tab_travel_btn.pressed.connect(_on_tab_travel_pressed)
	_tabs_row.add_child(_tab_travel_btn)

	_tab_trade_btn = Button.new()
	_tab_trade_btn.custom_minimum_size = Vector2(88.0, 19.0)
	_tab_trade_btn.focus_mode = Control.FOCUS_ALL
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
	_gold_plate.position = Vector2(MODAL_SIZE.x - 111.0, 0.0)
	_gold_plate.custom_minimum_size = Vector2(82.0, 19.0)
	_gold_plate.size = Vector2(82.0, 19.0)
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
	seal_btn.position = Vector2(MODAL_SIZE.x - 22.0, 0.0)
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
	_setup_close_button_feedback()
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


func _play_reject_sfx() -> void:
	if AudioService.ref == null or AudioServer.get_driver_name() == "Dummy":
		return
	AudioService.ref.play_sfx_id(&"ui_click", &"UI", -7.0, 0.72)


func _update_hint_text() -> void:
	if _hint_label == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var is_touch: bool = gs != null and gs.is_touch_enabled()
	_hint_label.text = "Ketuk tab Rute/Barter · Ketuk pos atau X" if is_touch else "[Q/E] Tab · [W/S] Pilih · [Enter] Aksi · [Esc] Tutup"


func is_open() -> bool:
	return visible


func close_modal() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if _root != null:
		_root.scale = Vector2.ONE
		_root.modulate = Color.WHITE
	_refresh_close_btn_visual()
	if not visible:
		return
	_play_audio(&"ui_click", true)
	visible = false
	if get_tree() != null:
		get_tree().paused = false


func _setup_close_button_feedback() -> void:
	if _close_btn == null:
		return
	_close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_close_btn.mouse_entered.connect(_refresh_close_btn_visual)
	_close_btn.mouse_exited.connect(_refresh_close_btn_visual)
	_close_btn.focus_entered.connect(_refresh_close_btn_visual)
	_close_btn.focus_exited.connect(_refresh_close_btn_visual)
	_close_btn.button_down.connect(_refresh_close_btn_visual)
	_close_btn.button_up.connect(_refresh_close_btn_visual)
	_refresh_close_btn_visual()


func _refresh_close_btn_visual() -> void:
	if _close_btn == null:
		return
	_close_btn.pivot_offset = Vector2.ZERO
	_close_btn.pivot_offset_ratio = Vector2(0.5, 0.5)
	if _close_btn.button_pressed:
		_close_btn.modulate = Color(0.86, 0.82, 0.78, 1.0)
		_close_btn.scale = Vector2(0.92, 0.92)
	elif _close_btn.is_hovered() or _close_btn.has_focus():
		_close_btn.modulate = Color(1.14, 1.10, 1.04, 1.0)
		_close_btn.scale = Vector2(1.06, 1.06)
	else:
		_close_btn.modulate = Color.WHITE
		_close_btn.scale = Vector2.ONE


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close_modal()
		return
	if event.is_action_pressed(&"ui_accept"):
		if _nav_idx >= 0 and _nav_idx < _nav_entries.size():
			var cur_entry: Dictionary = _nav_entries[_nav_idx]
			var cur_btn: Button = cur_entry.get("btn", null) as Button
			var focused_ctrl: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
			if bool(cur_entry.get("locked", false)) and (focused_ctrl == null or focused_ctrl == cur_btn):
				get_viewport().set_input_as_handled()
				_play_reject_sfx()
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
	if target_btn != null and is_instance_valid(target_btn) and is_visible_in_tree():
		target_btn.grab_focus()
	var card: Control = _nav_entries[_nav_idx].get("card", null) as Control
	if card != null:
		_scroll_list_to_card(card)


func _bind_locked_button_feedback(btn: Button) -> void:
	if btn == null:
		return
	btn.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_play_reject_sfx()
		elif ev is InputEventScreenTouch:
			var st: InputEventScreenTouch = ev as InputEventScreenTouch
			if st.pressed:
				_play_reject_sfx()
	)


func _register_nav_card(btn: Button, card: Control, is_locked: bool) -> void:
	if btn == null or card == null:
		return
	var entry_idx: int = _nav_entries.size()
	btn.focus_mode = Control.FOCUS_ALL
	btn.focus_entered.connect(func() -> void:
		_nav_idx = entry_idx
		_scroll_list_to_card(card)
	)
	if is_locked:
		_bind_locked_button_feedback(btn)
	_nav_entries.append({"btn": btn, "card": card, "locked": is_locked})


func _wire_nav_neighbors() -> void:
	var active_tab_btn: Button = _tab_trade_btn if _active_tab == &"trade" else _tab_travel_btn
	var first_card_btn: Button = (_nav_entries[0].get("btn", null) as Button) if not _nav_entries.is_empty() else null
	if _tab_travel_btn != null and _tab_trade_btn != null and _close_btn != null:
		var down_target: Control = first_card_btn if first_card_btn != null else _close_btn
		_tab_travel_btn.focus_neighbor_left = _tab_travel_btn.get_path_to(_tab_travel_btn)
		_tab_travel_btn.focus_neighbor_right = _tab_travel_btn.get_path_to(_tab_trade_btn)
		_tab_travel_btn.focus_neighbor_top = _tab_travel_btn.get_path_to(_tab_travel_btn)
		_tab_travel_btn.focus_neighbor_bottom = _tab_travel_btn.get_path_to(down_target)

		_tab_trade_btn.focus_neighbor_left = _tab_trade_btn.get_path_to(_tab_travel_btn)
		_tab_trade_btn.focus_neighbor_right = _tab_trade_btn.get_path_to(_close_btn)
		_tab_trade_btn.focus_neighbor_top = _tab_trade_btn.get_path_to(_tab_trade_btn)
		_tab_trade_btn.focus_neighbor_bottom = _tab_trade_btn.get_path_to(down_target)

		_close_btn.focus_neighbor_left = _close_btn.get_path_to(_tab_trade_btn)
		_close_btn.focus_neighbor_right = _close_btn.get_path_to(_close_btn)
		_close_btn.focus_neighbor_top = _close_btn.get_path_to(_close_btn)
		_close_btn.focus_neighbor_bottom = _close_btn.get_path_to(first_card_btn if first_card_btn != null else _tab_trade_btn)
	for i: int in _nav_entries.size():
		var b: Button = _nav_entries[i].get("btn", null) as Button
		if b == null:
			continue
		var prev_b: Control = (_nav_entries[i - 1].get("btn", null) as Control) if i > 0 else (active_tab_btn if active_tab_btn != null else b)
		var next_b: Control = (_nav_entries[i + 1].get("btn", null) as Control) if i + 1 < _nav_entries.size() else b
		b.focus_neighbor_top = b.get_path_to(prev_b)
		b.focus_neighbor_bottom = b.get_path_to(next_b)
		if _close_btn != null:
			b.focus_neighbor_right = b.get_path_to(_close_btn)
		if active_tab_btn != null:
			b.focus_neighbor_left = b.get_path_to(active_tab_btn)


func _scroll_list_to_card(card: Control) -> void:
	if _list_scroll == null or card == null or not is_instance_valid(card) or not card.is_inside_tree():
		return
	if card.size.y <= 0.0 or _list_scroll.size.y <= 0.0:
		_list_scroll.ensure_control_visible(card)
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
	if StoryManager.ref != null and (StoryManager.ref.is_modal_open() or StoryManager.ref.is_in_cutscene()):
		return false
	var ui_layer: Node = get_parent()
	if ui_layer != null:
		var ts: CanvasItem = ui_layer.get_node_or_null(^"TitleScreen") as CanvasItem
		if ts != null and ts.visible:
			return false
		var sm: Node = ui_layer.get_node_or_null(^"StoryManager")
		if sm != null:
			var cm: CanvasItem = sm.get(&"_choice_modal") as CanvasItem
			if cm != null and cm.visible:
				return false
	return true


func open_for_origin(origin_region_id: StringName, driver_name: String = "") -> void:
	_on_caravan_requested(origin_region_id, driver_name)


func open_for_stop(stop_id: StringName, driver_name: String = "") -> void:
	open_for_origin(stop_id, driver_name)


func _transport_sim(gs: GameStateStore) -> Object:
	if gs == null:
		return null
	return gs.get(&"transport_sim") as Object


func _economy_sim(gs: GameStateStore) -> Object:
	if gs == null:
		return null
	return gs.get(&"economy_sim") as Object


func _on_caravan_requested(origin_region_id: StringName, driver_name: String) -> void:
	if not _can_open_modal():
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and not CaravanDatabase.is_caravan_service_available(gs):
		_play_reject_sfx()
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(CaravanDatabase.caravan_unavailable_reason(gs))
		return
	_origin_id = origin_region_id
	if _origin_id == &"" and gs != null:
		_origin_id = WorldLayout.id_from_path(gs.current_map)
	_driver_name = driver_name
	_active_tab = &"travel"
	_refresh_subtitle(_driver_name)
	_update_hint_text()
	HitStop.cancel()
	visible = true
	if get_tree() != null:
		get_tree().paused = true
	_play_audio(&"ui_click", true)
	_refresh_close_btn_visual()
	_rebuild()
	_play_open_tween()


func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if _root == null:
		return
	_root.pivot_offset = Vector2.ZERO
	_root.pivot_offset_ratio = Vector2(0.5, 0.5)
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		_root.scale = Vector2.ONE
		_root.modulate.a = 1.0
		return
	_root.scale = Vector2(0.95, 0.95)
	_root.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_ignore_time_scale(true)
	_open_tween.set_parallel(true)
	_open_tween.tween_property(_root, "scale", Vector2.ONE, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(_root, "modulate:a", 1.0, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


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
	if _side_scroll != null:
		_side_scroll.scroll_vertical = 0
	if _list_scroll != null:
		_list_scroll.scroll_vertical = 0

	if _tab_travel_btn != null:
		_tab_travel_btn.theme_type_variation = &"TabOn" if _active_tab == &"travel" else &"TabOff"
	if _tab_trade_btn != null:
		_tab_trade_btn.theme_type_variation = &"TabOn" if _active_tab == &"trade" else &"TabOff"

	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		if _close_btn != null:
			_close_btn.grab_focus()
		return

	var stop_entries: Array[Dictionary] = CaravanDatabase.stops_for(_origin_id, gs.visited_maps, gs.relaxed_mode, gs.is_market_day())
	_rebuild_side_panel(gs, stop_entries)

	if _active_tab == &"trade":
		_rebuild_trade_list(gs)
	else:
		_rebuild_travel_list(gs, stop_entries)

	_wire_nav_neighbors()
	var first_active_idx: int = -1
	for i: int in _nav_entries.size():
		var cand_btn: Button = _nav_entries[i].get("btn", null) as Button
		if cand_btn != null and not cand_btn.disabled:
			first_active_idx = i
			break
	if first_active_idx >= 0:
		_nav_idx = first_active_idx
		if is_visible_in_tree():
			var act_btn: Button = _nav_entries[first_active_idx]["btn"] as Button
			act_btn.grab_focus()
			var act_card: Control = _nav_entries[first_active_idx].get("card", null) as Control
			if act_card != null:
				call_deferred(&"_scroll_list_to_card", act_card)
	else:
		_nav_idx = 0 if not _nav_entries.is_empty() else -1
		var active_tab_btn: Button = _tab_trade_btn if _active_tab == &"trade" else _tab_travel_btn
		if active_tab_btn != null and not active_tab_btn.disabled and is_visible_in_tree():
			active_tab_btn.grab_focus()
		elif _close_btn != null and not _close_btn.disabled and is_visible_in_tree():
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
		r_lbl.add_theme_font_size_override(&"font_size", 8)
		r_lbl.text = stop_display_name(sid)
		r_lbl.add_theme_color_override(&"font_color", COL_ACTIVE_DOT if is_cur else (COL_INK if unlocked else COL_MUTED))
		r_hb.add_child(r_lbl)
		route_list.add_child(r_hb)

	var cnt_lbl: Label = Label.new()
	cnt_lbl.add_theme_font_size_override(&"font_size", 8)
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

	var info_card: PanelContainer = _make_side_inset_card()
	_side_box.add_child(info_card)

	var info_vb: VBoxContainer = VBoxContainer.new()
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.add_theme_constant_override(&"separation", 0)
	info_card.add_child(info_vb)

	if _active_tab == &"trade":
		var head_l: Label = Label.new()
		head_l.text = "Catatan Barter"
		head_l.clip_text = true
		head_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		head_l.add_theme_font_size_override(&"font_size", 8)
		head_l.add_theme_constant_override(&"line_spacing", 0)
		head_l.add_theme_color_override(&"font_color", COL_GOLD_INK)
		info_vb.add_child(head_l)

		var done_tr: int = int(gs.flags.get("caravan_trades_done", 0))
		var body_l: Label = Label.new()
		body_l.clip_text = true
		body_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		body_l.add_theme_font_size_override(&"font_size", 8)
		body_l.add_theme_constant_override(&"line_spacing", 0)
		body_l.add_theme_color_override(&"font_color", COL_INK)
		body_l.text = "1x/hari · Total: %d" % done_tr
		info_vb.add_child(body_l)

		var sp_l: Label = Label.new()
		sp_l.clip_text = true
		sp_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		sp_l.add_theme_font_size_override(&"font_size", 8)
		sp_l.add_theme_constant_override(&"line_spacing", 0)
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
		head_t.clip_text = true
		head_t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		head_t.add_theme_font_size_override(&"font_size", 8)
		head_t.add_theme_constant_override(&"line_spacing", 0)
		head_t.add_theme_color_override(&"font_color", COL_GOLD_INK)
		info_vb.add_child(head_t)

		var eta_l: Label = Label.new()
		eta_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		eta_l.add_theme_font_size_override(&"font_size", 8)
		eta_l.add_theme_constant_override(&"line_spacing", 0)
		eta_l.add_theme_color_override(&"font_color", COL_INK)
		eta_l.text = format_arrival_preview(gs.world_hour)
		info_vb.add_child(eta_l)

		var note_l: Label = Label.new()
		note_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note_l.add_theme_font_size_override(&"font_size", 8)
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

	var origin_feeder: Dictionary = CaravanDatabase.feeder_route_for(_origin_id)
	var origin_spec: String = CaravanDatabase.route_specialty(_origin_id)
	var origin_summary: String = CaravanTradeDatabase.region_trade_summary(_origin_id)
	var econ_body: String = origin_spec if not origin_spec.is_empty() else origin_summary
	var fleet_summary: String = ""
	var tsim: Object = _transport_sim(gs)
	if tsim != null and tsim.has_method(&"get_summary_line_for_region"):
		fleet_summary = str(tsim.call(&"get_summary_line_for_region", _origin_id))
	if not econ_body.is_empty() or not origin_feeder.is_empty() or not fleet_summary.is_empty():
		var econ_card: PanelContainer = _make_side_inset_card()
		_side_box.add_child(econ_card)

		var econ_vb: VBoxContainer = VBoxContainer.new()
		econ_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		econ_vb.add_theme_constant_override(&"separation", 1)
		econ_card.add_child(econ_vb)

		var econ_h: Label = Label.new()
		econ_h.text = "Denyut Niaga"
		econ_h.clip_text = true
		econ_h.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		econ_h.add_theme_font_size_override(&"font_size", 8)
		econ_h.add_theme_constant_override(&"line_spacing", 0)
		econ_h.add_theme_color_override(&"font_color", COL_GOLD_INK)
		econ_vb.add_child(econ_h)

		if not fleet_summary.is_empty():
			var fl_l: Label = Label.new()
			fl_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			fl_l.add_theme_font_size_override(&"font_size", 8)
			fl_l.add_theme_constant_override(&"line_spacing", 0)
			fl_l.add_theme_color_override(&"font_color", COL_LOSS if fleet_summary.find("terhambat") >= 0 or fleet_summary.find("Terhambat") >= 0 or fleet_summary.find("terhadang") >= 0 else COL_GAIN)
			fl_l.text = fleet_summary
			econ_vb.add_child(fl_l)

		if not origin_feeder.is_empty():
			var feed_l: Label = Label.new()
			feed_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			feed_l.add_theme_font_size_override(&"font_size", 8)
			feed_l.add_theme_constant_override(&"line_spacing", 0)
			feed_l.add_theme_color_override(&"font_color", COL_GAIN)
			feed_l.text = "%s: %s" % [str(origin_feeder.get("steward", "")), str(origin_feeder.get("commodity", ""))]
			econ_vb.add_child(feed_l)

		if not econ_body.is_empty():
			var econ_l: Label = Label.new()
			econ_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			econ_l.add_theme_font_size_override(&"font_size", 8)
			econ_l.add_theme_constant_override(&"line_spacing", 0)
			econ_l.add_theme_color_override(&"font_color", COL_INK)
			econ_l.text = econ_body
			econ_vb.add_child(econ_l)

	if _active_tab != &"trade":
		var side_bulletin: String = CaravanTradeDatabase.branch_trade_bulletin(_origin_id, gs).strip_edges()
		if not side_bulletin.is_empty():
			var sbul_card: PanelContainer = _make_side_inset_card()
			sbul_card.name = "BranchTradeBulletinCard"
			_side_box.add_child(sbul_card)

			var sbul_vb: VBoxContainer = VBoxContainer.new()
			sbul_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sbul_vb.add_theme_constant_override(&"separation", 1)
			sbul_card.add_child(sbul_vb)

			var sbul_hd: Label = Label.new()
			sbul_hd.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sbul_hd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sbul_hd.add_theme_font_size_override(&"font_size", 8)
			sbul_hd.add_theme_constant_override(&"line_spacing", 0)
			sbul_hd.add_theme_color_override(&"font_color", COL_GOLD_INK)
			sbul_hd.text = "Buletin Jalur Kafilah"
			sbul_vb.add_child(sbul_hd)

			var sbul_lbl: Label = Label.new()
			sbul_lbl.name = "BranchTradeBulletinLabel"
			sbul_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sbul_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sbul_lbl.add_theme_font_size_override(&"font_size", 8)
			sbul_lbl.add_theme_constant_override(&"line_spacing", 0)
			sbul_lbl.add_theme_color_override(&"font_color", COL_INK)
			sbul_lbl.text = side_bulletin
			sbul_vb.add_child(sbul_lbl)


static func _fleet_connects_to_stop(fleet: Dictionary, stop_id: StringName) -> bool:
	if stop_id == &"" or fleet.is_empty():
		return false
	var orig: StringName = fleet.get("origin", &"") as StringName
	var dst: StringName = fleet.get("dest", &"") as StringName
	if stop_id == orig or stop_id == dst:
		return true
	var stops_v: Variant = fleet.get("stops", null)
	if stops_v is Array:
		for s_v: Variant in (stops_v as Array):
			if StringName(str(s_v)) == stop_id:
				return true
	var fid: StringName = fleet.get("id", &"") as StringName
	if FLEET_CORRIDOR_STOPS.has(fid):
		for c_v: Variant in (FLEET_CORRIDOR_STOPS[fid] as Array):
			if (c_v as StringName) == stop_id:
				return true
	var feeder_orig: Dictionary = CaravanDatabase.feeder_route_for(orig)
	if not feeder_orig.is_empty() and (feeder_orig.get("hub_stop_id", &"") as StringName) == stop_id:
		return true
	var feeder_dst: Dictionary = CaravanDatabase.feeder_route_for(dst)
	if not feeder_dst.is_empty() and (feeder_dst.get("hub_stop_id", &"") as StringName) == stop_id:
		return true
	return false


static func _fleet_escort_hub_hint(fleet: Dictionary) -> String:
	var fid: StringName = fleet.get("id", &"") as StringName
	var orig: StringName = fleet.get("origin", &"") as StringName
	var dst: StringName = fleet.get("dest", &"") as StringName
	var labels: PackedStringArray = PackedStringArray()
	if not CaravanDatabase.get_stop(orig).is_empty():
		labels.append(stop_display_name(orig))
	if dst != orig and not CaravanDatabase.get_stop(dst).is_empty():
		labels.append(stop_display_name(dst))
	if labels.is_empty() and FLEET_CORRIDOR_STOPS.has(fid):
		for c_v: Variant in (FLEET_CORRIDOR_STOPS[fid] as Array):
			var cid: StringName = c_v as StringName
			var cname: String = stop_display_name(cid)
			if not labels.has(cname):
				labels.append(cname)
			if labels.size() >= 2:
				break
	if labels.is_empty() and orig != &"":
		labels.append(stop_display_name(orig))
	return " / ".join(labels) if not labels.is_empty() else "Pos Terkait"


func _add_disrupted_fleet_card(fleet: Dictionary, can_escort_here: bool = true) -> void:
	var fleet_id: StringName = fleet.get("id", &"") as StringName
	if fleet_id == &"":
		return
	var fleet_name: String = str(fleet.get("name", String(fleet_id))).replace("\u2013", "-")
	var origin_reg: StringName = fleet.get("origin", &"") as StringName
	var dest_reg: StringName = fleet.get("dest", &"") as StringName
	var preview_gold: int = int(fleet.get("reward_gold", 30))

	var card: PanelContainer = _make_card_panel(&"SlotPanel")
	if not can_escort_here:
		card.modulate.a = 0.86
	_list_box.add_child(card)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 5)
	card.add_child(row)

	row.add_child(_make_icon_box(IC_COMPASS if can_escort_here else IC_LOCK, 22.0, 16.0))

	var col: VBoxContainer = VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override(&"separation", 1)
	row.add_child(col)

	var lbl_t: Label = Label.new()
	lbl_t.theme_type_variation = &"HeadLabel"
	lbl_t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_t.add_theme_color_override(&"font_color", COL_LOSS if can_escort_here else COL_GOLD_INK)
	if can_escort_here:
		lbl_t.text = "Kawal & Lepas Hambatan: %s (+30 mnt · +%dG)" % [fleet_name, preview_gold]
	else:
		lbl_t.text = "Kabar Jalur Terhambat: %s" % fleet_name
	col.add_child(lbl_t)

	var lbl_d: Label = Label.new()
	lbl_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_d.add_theme_constant_override(&"line_spacing", 0)
	lbl_d.add_theme_color_override(&"font_color", COL_INK if can_escort_here else COL_MUTED)
	if can_escort_here:
		if origin_reg != &"" and dest_reg != &"":
			lbl_d.text = "Armada tertahan di jalur %s -> %s. Kawal untuk memulihkan pasokan & bonus muatan." % [
				stop_display_name(origin_reg),
				stop_display_name(dest_reg),
			]
		else:
			lbl_d.text = "Armada dagang tertahan di jalur ini. Kawal untuk memulihkan pasokan & bonus muatan."
	else:
		var hub_hint: String = _fleet_escort_hub_hint(fleet)
		if origin_reg != &"" and dest_reg != &"":
			lbl_d.text = "Tertahan di jalur %s -> %s. Datangi Pos %s untuk mengawal langsung." % [
				stop_display_name(origin_reg),
				stop_display_name(dest_reg),
				hub_hint,
			]
		else:
			lbl_d.text = "Armada sedang terhambat di koridor lain. Datangi Pos %s untuk mengawal." % hub_hint
	col.add_child(lbl_d)

	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(74.0, 22.0)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_apply_btn_styles(btn)
	if can_escort_here:
		btn.text = "Kawal (+%dG)" % preview_gold
		btn.disabled = false
		btn.pressed.connect(func() -> void: _on_resolve_disruption(fleet_id, fleet_name))
		_register_nav_card(btn, card, false)
	else:
		btn.text = "Pos Lain"
		btn.disabled = true
		_register_nav_card(btn, card, true)
	row.add_child(btn)


func _on_resolve_disruption(fleet_id: StringName, fleet_name: String) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var tsim: Object = _transport_sim(gs)
	if tsim == null or not tsim.has_method(&"resolve_disruption"):
		return
	if tsim.has_method(&"get_fleet_state"):
		var st_var: Variant = tsim.call(&"get_fleet_state", fleet_id)
		if st_var is Dictionary and not (st_var as Dictionary).is_empty():
			if not _fleet_connects_to_stop(st_var as Dictionary, _origin_id):
				_play_reject_sfx()
				return
	var econ: Object = _economy_sim(gs)
	var res_var: Variant = tsim.call(&"resolve_disruption", fleet_id, econ)
	var res: Dictionary = res_var as Dictionary if res_var is Dictionary else {}
	if (res.has("ok") and not bool(res.get("ok", false))) or (res.has("resolved") and not bool(res.get("resolved", false))):
		_rebuild()
		return
	_advance_hours_safe(gs, 0.5)
	var reward_gold: int = int(res.get("reward_gold", 30))
	if reward_gold > 0:
		gs.gold += reward_gold
	var reward_item_raw: String = String(res.get("reward_item", "")).strip_edges()
	var reward_item: StringName = StringName(reward_item_raw) if not reward_item_raw.is_empty() else &""
	var reward_qty: int = maxi(1, int(res.get("reward_qty", 1)))
	var bonus_item_text: String = ""
	if reward_item != &"":
		gs.add_item(reward_item, reward_qty)
		var item_disp: String = ItemDatabase.display_name(reward_item).replace("\u2013", "-")
		bonus_item_text = " + %s x%d" % [item_disp, reward_qty]
	_play_audio(&"coin", false)
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
		var msg: String = str(res.get("message", "")).replace("\u2013", "-")
		if msg.is_empty():
			msg = "Hambatan %s berhasil dilepas! Upah kawal +%d G%s." % [fleet_name, reward_gold, bonus_item_text]
		EventsBus.ref.notification_requested.emit(msg)
	_refresh_subtitle()
	_rebuild()


func _rebuild_travel_list(gs: GameStateStore, entries: Array[Dictionary]) -> void:
	var is_mkt: bool = gs.is_market_day()
	var tsim: Object = _transport_sim(gs)
	if tsim != null and tsim.has_method(&"get_disrupted_fleets"):
		var raw_disr: Variant = tsim.call(&"get_disrupted_fleets")
		if raw_disr is Array:
			var disr_list: Array = raw_disr as Array
			var local_fleets: Array[Dictionary] = []
			var remote_fleets: Array[Dictionary] = []
			for fl_v: Variant in disr_list:
				if not (fl_v is Dictionary):
					continue
				var fl_d: Dictionary = fl_v as Dictionary
				if _fleet_connects_to_stop(fl_d, _origin_id):
					local_fleets.append(fl_d)
				else:
					remote_fleets.append(fl_d)
			if not local_fleets.is_empty():
				for lfl: Dictionary in local_fleets:
					_add_disrupted_fleet_card(lfl, true)
			elif not remote_fleets.is_empty():
				_add_disrupted_fleet_card(remote_fleets[0], false)
	var origin_feeder: Dictionary = CaravanDatabase.feeder_route_for(_origin_id)
	if not origin_feeder.is_empty():
		var feed_card: PanelContainer = _make_card_panel(&"SlotPanel")
		_list_box.add_child(feed_card)
		var f_vb: VBoxContainer = VBoxContainer.new()
		f_vb.add_theme_constant_override(&"separation", 1)
		feed_card.add_child(f_vb)
		var hub_id: StringName = origin_feeder.get("hub_stop_id", &"village") as StringName
		var f_head: Label = Label.new()
		f_head.theme_type_variation = &"HeadLabel"
		f_head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		f_head.text = "Jalur Cabang %s -> %s" % [stop_display_name(_origin_id), stop_display_name(hub_id)]
		f_vb.add_child(f_head)
		var f_comm: Label = Label.new()
		f_comm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		f_comm.add_theme_constant_override(&"line_spacing", 0)
		f_comm.add_theme_color_override(&"font_color", COL_GAIN)
		f_comm.text = "%s · %s" % [str(origin_feeder.get("steward", "")), str(origin_feeder.get("commodity", ""))]
		f_vb.add_child(f_comm)
		var f_note: Label = Label.new()
		f_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		f_note.add_theme_constant_override(&"line_spacing", 0)
		f_note.add_theme_color_override(&"font_color", COL_MUTED)
		f_note.text = CaravanDatabase.route_specialty(_origin_id)
		f_vb.add_child(f_note)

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

		var card_vb: VBoxContainer = VBoxContainer.new()
		card_vb.add_theme_constant_override(&"separation", 4)
		card.add_child(card_vb)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 6)
		card_vb.add_child(row)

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
		lbl_t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_t.add_theme_font_size_override(&"font_size", 10)
		lbl_t.add_theme_constant_override(&"line_spacing", 0)
		lbl_t.text = tr(String(st["name_key"]))
		top_hb.add_child(lbl_t)

		var pill_txt: String = ""
		var pill_col: Color = COL_MUTED
		if unlocked and not is_cur and fare > 0 and is_mkt:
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
			_register_nav_card(btn, card, true)
		elif not unlocked:
			btn.text = "Terkunci"
			btn.disabled = true
			_register_nav_card(btn, card, true)
		else:
			var can_pay: bool = gs.gold >= fare
			btn.text = "Gratis" if fare == 0 else ("Naik (%dG)" % fare)
			btn.disabled = not can_pay
			if can_pay:
				btn.pressed.connect(func() -> void: travel_to(sid))
				_register_nav_card(btn, card, false)
			else:
				_register_nav_card(btn, card, true)
		row.add_child(btn)

		var spec_txt: String = CaravanDatabase.route_specialty(sid)
		var hub_feeders: Array[Dictionary] = _feeder_routes_for_hub(sid)
		var demand_badge: Dictionary = stop_market_demand_badge(gs, sid) if unlocked else {}
		var badge_txt: String = str(demand_badge.get("text", ""))
		if (unlocked and (not badge_txt.is_empty() or not spec_txt.is_empty())) or not hub_feeders.is_empty():
			var s_div: GrimoireDottedRule = GrimoireDottedRule.new()
			s_div.custom_minimum_size = Vector2(0.0, 2.0)
			s_div.dot_seed = absi(sid.hash()) % 200 + 29
			card_vb.add_child(s_div)

			var meta_vb: VBoxContainer = VBoxContainer.new()
			meta_vb.add_theme_constant_override(&"separation", 1)
			card_vb.add_child(meta_vb)

			if unlocked and not badge_txt.is_empty():
				var badge_lbl: Label = Label.new()
				badge_lbl.name = "StopMarketBadge_%s" % String(sid)
				badge_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				badge_lbl.max_lines_visible = 2
				badge_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				badge_lbl.add_theme_font_size_override(&"font_size", 8)
				badge_lbl.add_theme_constant_override(&"line_spacing", 0)
				badge_lbl.add_theme_color_override(&"font_color", demand_badge.get("color", COL_GOLD_INK) as Color)
				badge_lbl.text = badge_txt
				meta_vb.add_child(badge_lbl)

			if unlocked and not spec_txt.is_empty():
				var spec_lbl: Label = Label.new()
				spec_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				spec_lbl.add_theme_constant_override(&"line_spacing", 0)
				spec_lbl.add_theme_color_override(&"font_color", COL_MUTED)
				spec_lbl.text = spec_txt
				meta_vb.add_child(spec_lbl)

			for fr: Dictionary in hub_feeders:
				var f_rid: StringName = fr.get("region_id", &"") as StringName
				var f_lbl: Label = Label.new()
				f_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				f_lbl.add_theme_constant_override(&"line_spacing", 0)
				f_lbl.add_theme_color_override(&"font_color", COL_GAIN if unlocked else COL_MUTED)
				f_lbl.text = "Cabang %s (%s): %s" % [stop_display_name(f_rid), str(fr.get("steward", "")), str(fr.get("commodity", ""))]
				meta_vb.add_child(f_lbl)


func _rebuild_trade_list(gs: GameStateStore) -> void:
	var reg_summary: String = CaravanTradeDatabase.region_trade_summary(_origin_id)
	if not reg_summary.is_empty():
		var sum_card: PanelContainer = _make_card_panel(&"SlotPanel")
		_list_box.add_child(sum_card)

		var sum_hb: HBoxContainer = HBoxContainer.new()
		sum_hb.add_theme_constant_override(&"separation", 5)
		sum_card.add_child(sum_hb)

		var sum_ic: TextureRect = TextureRect.new()
		sum_ic.texture = IC_BOOK
		sum_ic.custom_minimum_size = Vector2(12.0, 12.0)
		sum_ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		sum_ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		sum_hb.add_child(sum_ic)

		var sum_vb: VBoxContainer = VBoxContainer.new()
		sum_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sum_vb.add_theme_constant_override(&"separation", 1)
		sum_hb.add_child(sum_vb)

		var sum_hd: Label = Label.new()
		sum_hd.theme_type_variation = &"HeadLabel"
		sum_hd.text = "Arus Ekonomi: %s" % stop_display_name(_origin_id)
		sum_vb.add_child(sum_hd)

		var sum_lbl: Label = Label.new()
		sum_lbl.name = "RegionTradeSummary"
		sum_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sum_lbl.add_theme_constant_override(&"line_spacing", 0)
		sum_lbl.add_theme_color_override(&"font_color", COL_INK)
		sum_lbl.text = reg_summary
		sum_vb.add_child(sum_lbl)

	var branch_bulletin: String = CaravanTradeDatabase.branch_trade_bulletin(_origin_id, gs).strip_edges()
	if not branch_bulletin.is_empty():
		var bul_card: PanelContainer = _make_card_panel(&"SlotPanel")
		bul_card.name = "BranchTradeBulletinCard"
		if bul_card is GrimoireCard:
			(bul_card as GrimoireCard).set_card_padding(14.0, 9.0)
		_list_box.add_child(bul_card)

		var bul_hb: HBoxContainer = HBoxContainer.new()
		bul_hb.add_theme_constant_override(&"separation", 5)
		bul_card.add_child(bul_hb)

		var bul_ic: TextureRect = TextureRect.new()
		bul_ic.texture = IC_COMPASS
		bul_ic.custom_minimum_size = Vector2(12.0, 12.0)
		bul_ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		bul_ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		bul_hb.add_child(bul_ic)

		var bul_vb: VBoxContainer = VBoxContainer.new()
		bul_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bul_vb.add_theme_constant_override(&"separation", 1)
		bul_hb.add_child(bul_vb)

		var bul_hd: Label = Label.new()
		bul_hd.theme_type_variation = &"HeadLabel"
		bul_hd.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bul_hd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bul_hd.add_theme_color_override(&"font_color", COL_GOLD_INK)
		bul_hd.text = "Buletin Jalur Kafilah"
		bul_vb.add_child(bul_hd)

		var bul_lbl: Label = Label.new()
		bul_lbl.name = "BranchTradeBulletinLabel"
		bul_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bul_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bul_lbl.add_theme_constant_override(&"line_spacing", 0)
		bul_lbl.add_theme_color_override(&"font_color", COL_INK)
		bul_lbl.text = branch_bulletin
		bul_vb.add_child(bul_lbl)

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

		var card_vb: VBoxContainer = VBoxContainer.new()
		card_vb.add_theme_constant_override(&"separation", 4)
		card.add_child(card_vb)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 6)
		card_vb.add_child(row)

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
		var active_trade: bool = (not used) and can_tr
		btn.disabled = not active_trade
		if active_trade:
			btn.pressed.connect(func() -> void: trade_offer(oid))
			_register_nav_card(btn, card, false)
		else:
			_register_nav_card(btn, card, true)
		row.add_child(btn)

		var offer_desc: String = CaravanTradeDatabase.offer_description(oid)
		if not offer_desc.is_empty():
			var o_div: GrimoireDottedRule = GrimoireDottedRule.new()
			o_div.custom_minimum_size = Vector2(0.0, 2.0)
			o_div.dot_seed = absi(oid.hash()) % 200 + 71
			card_vb.add_child(o_div)

			var desc_lbl: Label = Label.new()
			desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc_lbl.add_theme_constant_override(&"line_spacing", 0)
			desc_lbl.add_theme_color_override(&"font_color", COL_MUTED)
			desc_lbl.text = offer_desc
			card_vb.add_child(desc_lbl)


func trade_offer(offer_id: StringName) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		if _close_btn != null:
			_close_btn.grab_focus()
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


func _advance_hours_safe(gs: GameStateStore, dh: float) -> void:
	if gs == null or dh <= 0.0:
		return
	if gs.has_method(&"advance_world_hours"):
		gs.call(&"advance_world_hours", dh)
	else:
		var next_hour: float = gs.world_hour + dh
		var day_delta: int = int(floor(next_hour / 24.0))
		gs.world_hour = fposmod(next_hour, 24.0)
		if day_delta > 0:
			gs.world_day += day_delta
			if gs.has_method(&"_on_world_day_advanced"):
				gs.call(&"_on_world_day_advanced")
		if gs.has_method(&"advance_world_sim_hours"):
			gs.call(&"advance_world_sim_hours", dh)
		if EventsBus.ref != null:
			if day_delta > 0:
				EventsBus.ref.day_changed.emit(gs.world_day, gs.day_of_week())
			EventsBus.ref.time_of_day_changed.emit(gs.world_hour)


## Memproses perjalanan cepat Kereta Kafilah (dipanggil tombol UI maupun suite uji headless).
func travel_to(dest_id: StringName) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		if _close_btn != null and is_visible_in_tree():
			_close_btn.grab_focus()
		return false
	if not CaravanDatabase.is_caravan_service_available(gs):
		return false
	var st: Dictionary = CaravanDatabase.get_stop(dest_id)
	if st.is_empty():
		return false
	if dest_id == _origin_id or not CaravanDatabase.is_stop_unlocked(dest_id, gs.visited_maps, gs, _origin_id):
		return false
	var fare: int = CaravanDatabase.compute_fare(_origin_id, dest_id, gs.relaxed_mode, gs.is_market_day())
	if gs.gold < fare:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_not_enough_gold") % fare)
		return false
	gs.gold -= fare
	_advance_hours_safe(gs, 0.5)
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.notification_requested.emit(tr("msg_caravan_travel") % tr(String(st["name_key"])))
	close_modal()
	if SceneService.ref != null and not SceneService.ref.is_busy():
		var dest_path: String = str(st.get("path", ""))
		var dest_spawn: StringName = st.get("spawn_id", &"default") as StringName
		SceneService.ref.change_map(dest_path, dest_spawn, DisplayServer.get_name() != "headless")
	return true

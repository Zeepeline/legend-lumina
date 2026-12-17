class_name QuestOfferModal
extends Control
## Panel kayu & perkamen terpadu bergaya Fields of Mistria + Sea of Stars (UI-10) untuk:
## 1) Tawaran misi NPC (`offer`: gulungan kontrak berikon kompas & chip hadiah)
## 2) Papan Warta & Komisi (`board`: 2 kolom - Lembar Warta Lumina + Kontrak/Komisi Balai Pemburu)
## 3) Papan Gelanggang (`arena`: 4 kartu tingkat uji tempur berikon senjata, gembok & rekor)

const SEAL_CLOSE_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_close.png")
const IC_SCROLL: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_hud_scroll.png")
const IC_BOOK: Texture2D = preload("res://assets/art/ui/ic_book.png")
const IC_COIN: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_hud_coin.png")
const IC_HOLY: Texture2D = preload("res://assets/art/ui/ic_holy.png")
const IC_LOCK: Texture2D = preload("res://assets/art/ui/ic_lock.png")
const IC_COMPASS: Texture2D = preload("res://assets/art/ui/ic_map.png")
const IC_SUN: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_hud_sun.png")
const IC_MOON: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_hud_moon.png")
const IC_SWORD_BIG: Texture2D = preload("res://assets/art/ui/ic_sword_big.png")
const IC_FISH: Texture2D = preload("res://assets/art/ui/ic_item_fish.png")
const IC_ORE: Texture2D = preload("res://assets/art/ui/ic_item_ore.png")

const COL_DIM: Color = Color(0.08, 0.06, 0.11, 0.56)
const COL_INK: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_MUTED: Color = Color(0.353, 0.302, 0.361, 1.0)
const COL_GOLD_INK: Color = Color(0.478, 0.322, 0.098, 1.0)
const COL_GOLD_BRIGHT: Color = Color(1.0, 0.87, 0.44, 1.0)
const COL_GAIN: Color = Color(0.122, 0.302, 0.361, 1.0)
const COL_LOSS: Color = Color(0.686, 0.212, 0.184, 1.0)
const COL_EXP_INK: Color = Color(0.18, 0.38, 0.62, 1.0)
const COL_DIVIDER: Color = Color(0.318, 0.259, 0.333, 0.55)
const COL_BAR_BG: Color = Color(0.227, 0.180, 0.251, 0.94)
const COL_BAR_BORDER: Color = Color(0.137, 0.110, 0.102, 1.0)

const SIZE_BOARD: Vector2 = Vector2(454.0, 262.0)
const SIZE_ARENA: Vector2 = Vector2(448.0, 258.0)
const SIZE_OFFER: Vector2 = Vector2(448.0, 266.0)

static var ref: QuestOfferModal = null

var _root: Control = null
var _panel: PanelContainer = null
var _body_margin: MarginContainer = null
var _title_plate: PanelContainer = null
var _title_icon: TextureRect = null
var _title_label: Label = null
var _badge_plate: PanelContainer = null
var _badge_label: Label = null
var _close_btn: BaseButton = null

var _sub_strip: PanelContainer = null
var _sub_icon: TextureRect = null
var _subtitle_label: Label = null
var _sub_right_label: Label = null

var _warta_col: PanelContainer = null
var _warta_scroll: ScrollContainer = null
var _warta_box: VBoxContainer = null
var _warta_article_box: VBoxContainer = null
var _rumor_text_lbl: Label = null
var _rumor_count_lbl: Label = null
var _next_rumor_btn: Button = null

var _list_scroll: ScrollContainer = null
var _list_box: VBoxContainer = null
var _offer_reward_host: VBoxContainer = null
var _footer_box: HBoxContainer = null
var _hint_label: Label = null

var _mode: StringName = &""
var _offer_quest_id: StringName = &""
var _board_id: StringName = &""
var _board_title_key: String = ""
var _board_rumors: PackedStringArray = PackedStringArray()
var _rumor_idx: int = 0

var _open_tween: Tween = null
var _nav_entries: Array[Dictionary] = []
var _nav_idx: int = -1

var _compact_btn_styles: Dictionary = {}
var _sb_plank_compact: StyleBox = null
var _sb_parch_compact: StyleBox = null
var _sb_slot_compact: StyleBox = null
var _sb_icon_frame: StyleBox = null


## Memformat ringkasan hadiah misi (emas, EXP, & item) menjadi string satu baris.
static func format_rewards_text(q: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	parts.append(TranslationServer.translate("ui_quest_reward_fmt") % [int(q.get("reward_gold", 0)), int(q.get("reward_exp", 0))])
	var r_items: Dictionary = q.get("reward_items", {}) as Dictionary
	for k: Variant in r_items.keys():
		var item_sn: StringName = StringName(str(k))
		var qty: int = int(r_items[k])
		if qty > 0:
			parts.append("+%d %s" % [qty, ItemDatabase.display_name(item_sn)])
	return " · ".join(parts)


## Mengembalikan ikon representatif untuk Komisi Harian Serikat berdasarkan jenis/item/statistiknya.
static func icon_for_commission(tmpl: Dictionary) -> Texture2D:
	if str(tmpl.get("kind", "")) == "deliver_item":
		var iid: StringName = tmpl.get("item_id", &"") as StringName
		var ic: Texture2D = InventoryMenu.icon_for(iid)
		return ic if ic != null else IC_ORE
	match str(tmpl.get("stat_key", "")):
		"fish_count":
			return IC_FISH
		"craft_count":
			return IC_ORE
		"kill_count":
			return IC_SWORD_BIG
		_:
			return IC_SCROLL


## Mengembalikan ikon kelas uji tempur Gelanggang (gembok bila terkunci, senjata bertingkat/suci bila terbuka).
static func icon_for_arena_tier(tier: int, unlocked: bool) -> Texture2D:
	if not unlocked:
		return IC_LOCK
	var ic: Texture2D = null
	match tier:
		1:
			ic = InventoryMenu.icon_for(&"iron_sword")
		2:
			ic = InventoryMenu.icon_for(&"steel_sword")
		3:
			ic = InventoryMenu.icon_for(&"crystal_sword")
		4:
			return IC_HOLY
		_:
			return IC_SWORD_BIG
	return ic if ic != null else IC_SWORD_BIG


## Mengembalikan warna semantik status kontrak/komisi/kelas arena.
static func status_color_for(status: String) -> Color:
	match status:
		"ready":
			return COL_GAIN
		"available":
			return COL_GOLD_INK
		"active":
			return COL_EXP_INK
		"insufficient", "locked":
			return COL_LOSS
		"claimed", "done":
			return COL_MUTED
		_:
			return COL_INK


## Mengembalikan label kategori misi yang rapi untuk lencana tawaran misi.
static func quest_category_label(q: Dictionary) -> String:
	var cat: StringName = q.get("category", &"explore") as StringName
	match cat:
		&"bounty":
			return "Buruan"
		&"explore":
			return "Misi Eksplorasi"
		&"story_side":
			return "Kisah Lokal"
		_:
			return "Misi Wilayah"


static func _region_display_name(reg_id: StringName) -> String:
	if WorldLayout.REGIONS.has(reg_id):
		var reg_dict: Dictionary = WorldLayout.REGIONS[reg_id] as Dictionary
		return str(reg_dict.get("name", ""))
	for sm: Dictionary in WorldLayout.SPECIAL_MARKERS:
		if (sm.get("id", &"") as StringName) == reg_id:
			return str(sm.get("name", ""))
	var key: String = "map_%s" % String(reg_id)
	var tr_txt: String = TranslationServer.translate(key)
	return tr_txt if tr_txt != key else String(reg_id)


static func _looks_like_raw_key(raw: String) -> bool:
	var s: String = raw.strip_edges()
	if s.is_empty() or not s.contains("_") or s.contains(" "):
		return false
	for i: int in s.length():
		var code: int = s.unicode_at(i)
		var is_low: bool = code >= 97 and code <= 122
		var is_num: bool = code >= 48 and code <= 57
		var is_und: bool = code == 95
		if not (is_low or is_num or is_und):
			return false
	return true


static func board_default_title(board_id: StringName) -> String:
	match board_id:
		&"board_village":
			return TranslationServer.translate("ui_board_village")
		&"board_city", &"board_guild", &"board_kgate":
			return TranslationServer.translate("ui_board_city")
		&"board_market":
			return TranslationServer.translate("ui_board_market")
		&"board_dewan":
			return TranslationServer.translate("ui_board_dewan")
		&"board_kbawah":
			return "Papan Kabar Kota Bawah"
		&"board_academy":
			return "Warta Akademi Cahaya"
		&"board_ibukota", &"board_ibu_kota":
			return "Papan Maklumat Ibu Kota"
		&"board_pertanian":
			return "Papan Kabar Desa Pertanian"
		&"board_rempah":
			return "Papan Kabar Desa Rempah"
		&"board_ternak":
			return "Papan Kabar Desa Ternak"
		&"board_pesisir":
			return "Papan Dermaga Desa Pesisir"
		&"board_meadow":
			return "Papan Kabar Padang Angin"
		&"board_river":
			return "Papan Tepian Sungai Senja"
		&"board_road":
			return "Papan Persinggahan Jalan Raya"
		_:
			return TranslationServer.translate("ui_board_village")


static func _quest_icon_for(q: Dictionary) -> Texture2D:
	var r_items: Dictionary = q.get("reward_items", {}) as Dictionary
	for k: Variant in r_items.keys():
		if int(r_items[k]) > 0:
			var ic: Texture2D = InventoryMenu.icon_for(StringName(str(k)))
			if ic != null:
				return ic
	var cat: StringName = q.get("category", &"explore") as StringName
	match cat:
		&"bounty":
			return IC_SWORD_BIG
		&"explore":
			return IC_COMPASS
		&"story_side":
			return IC_BOOK
		_:
			return IC_SCROLL


func _enter_tree() -> void:
	ref = self


func _exit_tree() -> void:
	if ref == self:
		ref = null
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if _close_btn != null and _close_btn.pressed.is_connected(_close):
		_close_btn.pressed.disconnect(_close)
	if EventsBus.ref != null:
		if EventsBus.ref.quest_offer_requested.is_connected(_on_quest_offer_requested):
			EventsBus.ref.quest_offer_requested.disconnect(_on_quest_offer_requested)
		if EventsBus.ref.notice_board_requested.is_connected(_on_notice_board_requested):
			EventsBus.ref.notice_board_requested.disconnect(_on_notice_board_requested)
		if EventsBus.ref.arena_board_requested.is_connected(_on_arena_board_requested):
			EventsBus.ref.arena_board_requested.disconnect(_on_arena_board_requested)


func _ready() -> void:
	name = "QuestOfferModal"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_cache_compact_styles()
	_build_ui()
	_apply_mode_size(&"offer")
	if EventsBus.ref != null:
		EventsBus.ref.quest_offer_requested.connect(_on_quest_offer_requested)
		EventsBus.ref.notice_board_requested.connect(_on_notice_board_requested)
		EventsBus.ref.arena_board_requested.connect(_on_arena_board_requested)


func _cache_compact_styles() -> void:
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var base_sb: StyleBox = get_theme_stylebox(st, "Button")
		if base_sb != null:
			var dup_sb: StyleBox = base_sb.duplicate()
			var is_down: bool = st == "pressed" or st == "hover_pressed"
			dup_sb.content_margin_left = 8.0
			dup_sb.content_margin_right = 8.0
			dup_sb.content_margin_top = 5.0 if is_down else 4.0
			dup_sb.content_margin_bottom = 4.0 if is_down else 5.0
			_compact_btn_styles[st] = dup_sb
	_sb_plank_compact = _make_compact_sb("PlankPanel", 10.0, 5.0)
	_sb_parch_compact = _make_compact_sb("ParchmentPanel", 16.0, 11.0)
	_sb_slot_compact = _make_compact_sb("SlotPanel", 14.0, 10.0)
	var icon_sb: StorybookStyleBox = StorybookStyleBox.create(&"slot_inset", 145)
	icon_sb.draw_shadow = false
	icon_sb.content_margin_left = 4.0
	icon_sb.content_margin_right = 4.0
	icon_sb.content_margin_top = 4.0
	icon_sb.content_margin_bottom = 4.0
	_sb_icon_frame = icon_sb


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


func _make_plank_header(icon_tex: Texture2D, text_val: String, right_val: String = "") -> PanelContainer:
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
	ic.custom_minimum_size = Vector2(12.0, 12.0)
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

	if not right_val.is_empty():
		var rlbl: Label = Label.new()
		rlbl.theme_type_variation = &"LightLabel"
		rlbl.add_theme_color_override(&"font_color", COL_GOLD_BRIGHT)
		rlbl.text = right_val
		hb.add_child(rlbl)
	return hdr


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


func _make_progress_bar(ratio: float, is_ready: bool) -> HudGradientBar:
	var bar: HudGradientBar = HudGradientBar.new()
	bar.custom_minimum_size = Vector2(0.0, 4.0)
	bar.bg_color = COL_BAR_BG
	bar.border_color = COL_BAR_BORDER
	bar.show_ghost = false
	if is_ready:
		bar.fill_top = Color(0.24, 0.66, 0.30, 1.0)
		bar.fill_bottom = Color(0.14, 0.44, 0.19, 1.0)
		bar.highlight = Color(0.54, 0.88, 0.56, 1.0)
	else:
		bar.fill_top = Color(0.84, 0.60, 0.20, 1.0)
		bar.fill_bottom = Color(0.62, 0.40, 0.11, 1.0)
		bar.highlight = Color(0.98, 0.84, 0.46, 1.0)
	var clamped: float = clampf(ratio, 0.0, 1.0)
	bar.set_ratios(clamped, clamped)
	return bar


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
	_root.custom_minimum_size = SIZE_OFFER
	_root.size = SIZE_OFFER
	_root.pivot_offset = Vector2.ZERO
	_root.pivot_offset_ratio = Vector2(0.5, 0.5)
	center.add_child(_root)

	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_root.add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.name = "BodyMargin"
	margin.add_theme_constant_override(&"margin_left", 0)
	margin.add_theme_constant_override(&"margin_right", 0)
	margin.add_theme_constant_override(&"margin_top", 6)
	margin.add_theme_constant_override(&"margin_bottom", 0)
	_panel.add_child(margin)
	_body_margin = margin

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 3)
	margin.add_child(vbox)

	# SubStrip: baris ringkasan mode (Pemberi Misi / Pangkat Serikat / Gelar Gelanggang)
	_sub_strip = _make_card_panel(&"SlotPanel")
	_sub_strip.name = "SubStrip"
	vbox.add_child(_sub_strip)

	var sub_hb: HBoxContainer = HBoxContainer.new()
	sub_hb.add_theme_constant_override(&"separation", 4)
	_sub_strip.add_child(sub_hb)

	_sub_icon = TextureRect.new()
	_sub_icon.texture = IC_SCROLL
	_sub_icon.custom_minimum_size = Vector2(16.0, 16.0)
	_sub_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_sub_icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	sub_hb.add_child(_sub_icon)

	_subtitle_label = Label.new()
	_subtitle_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_subtitle_label.clip_text = true
	_subtitle_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_subtitle_label.add_theme_color_override(&"font_color", COL_INK)
	sub_hb.add_child(_subtitle_label)

	_sub_right_label = Label.new()
	_sub_right_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_sub_right_label.add_theme_color_override(&"font_color", COL_GOLD_INK)
	_sub_right_label.visible = false
	sub_hb.add_child(_sub_right_label)

	# BodyRow: 2 kolom untuk board (_warta_col + _list_scroll), 1 kolom penuh untuk offer/arena
	var body_row: HBoxContainer = HBoxContainer.new()
	body_row.name = "BodyRow"
	body_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_row.add_theme_constant_override(&"separation", 6)
	vbox.add_child(body_row)

	_warta_col = _make_card_panel(&"ParchmentPanel")
	_warta_col.name = "WartaCol"
	if _warta_col is GrimoireCard:
		(_warta_col as GrimoireCard).set_card_padding(14.0, 9.0)
	_warta_col.custom_minimum_size = Vector2(168.0, 0.0)
	_warta_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_warta_col.visible = false
	body_row.add_child(_warta_col)

	_warta_box = VBoxContainer.new()
	_warta_box.name = "WartaBox"
	_warta_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_warta_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_warta_box.add_theme_constant_override(&"separation", 3)
	_warta_col.add_child(_warta_box)

	_warta_scroll = ScrollContainer.new()
	_warta_scroll.name = "WartaScroll"
	_warta_scroll.custom_minimum_size = Vector2.ZERO
	_warta_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_warta_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_warta_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_warta_scroll.follow_focus = true
	_warta_box.add_child(_warta_scroll)

	var warta_art_pad: MarginContainer = MarginContainer.new()
	warta_art_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	warta_art_pad.add_theme_constant_override(&"margin_right", 3)
	_warta_scroll.add_child(warta_art_pad)

	_warta_article_box = VBoxContainer.new()
	_warta_article_box.name = "WartaArticleBox"
	_warta_article_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_warta_article_box.add_theme_constant_override(&"separation", 1)
	warta_art_pad.add_child(_warta_article_box)

	_list_scroll = ScrollContainer.new()
	_list_scroll.name = "ListScroll"
	_list_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_list_scroll.follow_focus = true
	body_row.add_child(_list_scroll)

	var list_pad: MarginContainer = MarginContainer.new()
	list_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_pad.add_theme_constant_override(&"margin_right", 6)
	list_pad.add_theme_constant_override(&"margin_bottom", 4)
	_list_scroll.add_child(list_pad)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override(&"separation", 4)
	list_pad.add_child(_list_box)

	_offer_reward_host = VBoxContainer.new()
	_offer_reward_host.name = "OfferRewardHost"
	_offer_reward_host.visible = false
	vbox.add_child(_offer_reward_host)

	_footer_box = HBoxContainer.new()
	_footer_box.alignment = BoxContainer.ALIGNMENT_END
	_footer_box.add_theme_constant_override(&"separation", 8)
	_footer_box.visible = false
	vbox.add_child(_footer_box)

	_hint_label = Label.new()
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.clip_text = true
	_hint_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_hint_label.add_theme_color_override(&"font_color", COL_MUTED)
	vbox.add_child(_hint_label)

	# Floating Header: TitlePlate + BadgePlate + Segel Tutup (z-order di atas tepi Panel)
	_title_plate = PanelContainer.new()
	_title_plate.name = "TitlePlate"
	_title_plate.theme_type_variation = &"PlankPanel"
	if _sb_plank_compact != null:
		_title_plate.add_theme_stylebox_override(&"panel", _sb_plank_compact)
	_root.add_child(_title_plate)

	var tp_hb: HBoxContainer = HBoxContainer.new()
	tp_hb.add_theme_constant_override(&"separation", 4)
	_title_plate.add_child(tp_hb)

	_title_icon = TextureRect.new()
	_title_icon.texture = IC_SCROLL
	_title_icon.custom_minimum_size = Vector2(12.0, 12.0)
	_title_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_title_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_title_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tp_hb.add_child(_title_icon)

	_title_label = Label.new()
	_title_label.theme_type_variation = &"LightLabel"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.clip_text = true
	_title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title_label.text = tr("ui_quest_offer_title")
	tp_hb.add_child(_title_label)

	_badge_plate = PanelContainer.new()
	_badge_plate.name = "BadgePlate"
	_badge_plate.theme_type_variation = &"PlankPanel"
	if _sb_plank_compact != null:
		_badge_plate.add_theme_stylebox_override(&"panel", _sb_plank_compact)
	_root.add_child(_badge_plate)

	_badge_label = Label.new()
	_badge_label.theme_type_variation = &"LightLabel"
	_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge_label.clip_text = true
	_badge_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_badge_label.add_theme_color_override(&"font_color", COL_GOLD_BRIGHT)
	_badge_plate.add_child(_badge_label)

	var seal_btn: TextureButton = TextureButton.new()
	seal_btn.name = "CloseBtn"
	seal_btn.size = Vector2(20.0, 20.0)
	seal_btn.custom_minimum_size = Vector2(20.0, 20.0)
	seal_btn.focus_mode = Control.FOCUS_ALL
	seal_btn.texture_normal = SEAL_CLOSE_TEX
	seal_btn.ignore_texture_size = true
	seal_btn.stretch_mode = TextureButton.STRETCH_KEEP_CENTERED
	seal_btn.tooltip_text = tr("ui_close")
	seal_btn.pressed.connect(_close)
	_root.add_child(seal_btn)
	_close_btn = seal_btn


func _apply_mode_size(mode_name: StringName) -> void:
	var sz: Vector2 = SIZE_OFFER
	var badge_w: float = 116.0
	var pad_h: int = 0
	var pad_bot: int = 0
	if mode_name == &"board":
		sz = SIZE_BOARD
		badge_w = 156.0
		_title_icon.texture = IC_BOOK
		_warta_col.visible = true
	elif mode_name == &"arena":
		sz = SIZE_ARENA
		badge_w = 96.0
		_title_icon.texture = IC_SWORD_BIG
		_warta_col.visible = false
	else:
		sz = SIZE_OFFER
		badge_w = 116.0
		pad_h = 4
		pad_bot = 0
		_title_icon.texture = IC_SCROLL
		_warta_col.visible = false

	if _body_margin != null:
		_body_margin.add_theme_constant_override(&"margin_left", pad_h + 2)
		_body_margin.add_theme_constant_override(&"margin_right", pad_h + 2)
		_body_margin.add_theme_constant_override(&"margin_top", 4)
		_body_margin.add_theme_constant_override(&"margin_bottom", pad_bot + 2)
	if _sub_strip is GrimoireCard:
		(_sub_strip as GrimoireCard).set_card_padding(10.0 if mode_name == &"offer" else 7.0, 4.0)

	_root.custom_minimum_size = sz
	_root.size = sz
	_root.pivot_offset = Vector2.ZERO
	_root.pivot_offset_ratio = Vector2(0.5, 0.5)
	_panel.position = Vector2(0.0, 15.0)
	_panel.custom_minimum_size = Vector2(sz.x, sz.y - 15.0)
	_panel.size = Vector2(sz.x, sz.y - 15.0)
	_close_btn.position = Vector2(sz.x - 22.0, 1.0)
	_badge_plate.position = Vector2(sz.x - 26.0 - badge_w, 0.0)
	_badge_plate.custom_minimum_size = Vector2(badge_w, 20.0)
	_badge_plate.size = Vector2(badge_w, 20.0)
	var title_w: float = sz.x - 26.0 - badge_w - 6.0 - 8.0
	_title_plate.position = Vector2(8.0, 0.0)
	_title_plate.custom_minimum_size = Vector2(title_w, 20.0)
	_title_plate.size = Vector2(title_w, 20.0)
	var old_vines: Node = _root.get_node_or_null("GrimoireVineOverlay")
	if old_vines != null:
		_root.remove_child(old_vines)
		old_vines.queue_free()
	GrimoireOrnaments.attach_panel_vines(_root, _panel, true)


func _update_hint_text() -> void:
	if _hint_label == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var is_touch: bool = gs != null and gs.is_touch_enabled()
	if _mode == &"offer":
		_hint_label.text = "Ketuk tombol untuk menerima atau menutup" if is_touch else "[A/D] Pilih · [Enter] Konfirmasi · [Esc] Tutup"
	else:
		_hint_label.text = "Geser daftar · Ketuk tombol aksi atau X" if is_touch else "[W/S] Pilih · [Enter] Aksi · [Esc] Tutup"


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
		return
	if _mode == &"offer":
		if event.is_action_pressed(&"ui_left") or _is_key_just_pressed(event, KEY_A):
			get_viewport().set_input_as_handled()
			_move_nav(-1)
			return
		if event.is_action_pressed(&"ui_right") or _is_key_just_pressed(event, KEY_D):
			get_viewport().set_input_as_handled()
			_move_nav(1)
			return
	else:
		if event.is_action_pressed(&"ui_up") or _is_key_just_pressed(event, KEY_W):
			get_viewport().set_input_as_handled()
			_move_nav(-1)
			return
		if event.is_action_pressed(&"ui_down") or _is_key_just_pressed(event, KEY_S):
			get_viewport().set_input_as_handled()
			_move_nav(1)
			return


func _is_key_just_pressed(event: InputEvent, kc: Key) -> bool:
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		return kev.pressed and not kev.echo and kev.keycode == kc
	return false


func _move_nav(delta: int) -> void:
	if _nav_entries.is_empty():
		if _list_scroll != null and _mode != &"offer":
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
	var first_btn: Button = (_nav_entries[0].get("btn", null) as Button) if not _nav_entries.is_empty() else null
	var vertical: bool = _mode != &"offer"
	if _close_btn != null:
		var back_target: Control = first_btn if first_btn != null else (_next_rumor_btn if _next_rumor_btn != null else _close_btn)
		_close_btn.focus_neighbor_left = _close_btn.get_path_to(back_target)
		_close_btn.focus_neighbor_bottom = _close_btn.get_path_to(back_target)
		_close_btn.focus_neighbor_right = _close_btn.get_path_to(_close_btn)
		_close_btn.focus_neighbor_top = _close_btn.get_path_to(_close_btn)
	if _next_rumor_btn != null:
		var right_target: Control = first_btn if first_btn != null else (_close_btn if _close_btn != null else _next_rumor_btn)
		_next_rumor_btn.focus_neighbor_right = _next_rumor_btn.get_path_to(right_target)
		_next_rumor_btn.focus_neighbor_left = _next_rumor_btn.get_path_to(_next_rumor_btn)
		_next_rumor_btn.focus_neighbor_bottom = _next_rumor_btn.get_path_to(_next_rumor_btn)
		if _close_btn != null:
			_next_rumor_btn.focus_neighbor_top = _next_rumor_btn.get_path_to(_close_btn)
	for i: int in _nav_entries.size():
		var b: Button = _nav_entries[i].get("btn", null) as Button
		if b == null:
			continue
		var prev_b: Control = (_nav_entries[i - 1].get("btn", null) as Control) if i > 0 else (_close_btn if (_close_btn != null and vertical) else b)
		var next_b: Control = (_nav_entries[i + 1].get("btn", null) as Control) if i + 1 < _nav_entries.size() else b
		if vertical:
			b.focus_neighbor_top = b.get_path_to(prev_b)
			b.focus_neighbor_bottom = b.get_path_to(next_b)
			if _close_btn != null:
				b.focus_neighbor_right = b.get_path_to(_close_btn)
			if _next_rumor_btn != null:
				b.focus_neighbor_left = b.get_path_to(_next_rumor_btn)
		else:
			b.focus_neighbor_left = b.get_path_to(prev_b)
			b.focus_neighbor_right = b.get_path_to(next_b)
			if _close_btn != null:
				b.focus_neighbor_top = b.get_path_to(_close_btn)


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
	if StoryManager.ref != null and (StoryManager.ref.is_modal_open() or StoryManager.ref.is_in_cutscene()):
		return false
	var ui_layer: Node = get_parent()
	if ui_layer != null:
		var ts: CanvasItem = ui_layer.get_node_or_null(^"TitleScreen") as CanvasItem
		if ts != null and ts.visible:
			return false
	return true


func _play_audio(id: StringName, is_ui: bool = true) -> void:
	if AudioService.ref == null or AudioServer.get_driver_name() == "Dummy":
		return
	if is_ui:
		AudioService.ref.play_ui_id(id)
	else:
		AudioService.ref.play_sfx_id(id)


func open_offer(quest_id: StringName, giver_name: String = "") -> void:
	_on_quest_offer_requested(quest_id, giver_name)


func _on_quest_offer_requested(quest_id: StringName, giver_name: String) -> void:
	if not _can_open_modal():
		return
	var q: Dictionary = QuestDatabase.get_quest(quest_id)
	if q.is_empty():
		return
	_mode = &"offer"
	_offer_quest_id = quest_id
	_title_label.text = tr("ui_quest_offer_title")
	_subtitle_label.text = tr("ui_quest_giver_fmt") % giver_name if not giver_name.is_empty() else ""
	_rebuild_offer(q)
	_open_modal()


func open_board(board_id: StringName, title_key: String = "", rumor_line_keys: PackedStringArray = PackedStringArray()) -> void:
	_on_notice_board_requested(board_id, title_key, rumor_line_keys)


func open_notice_board(board_id: StringName, title_key: String = "", rumor_line_keys: PackedStringArray = PackedStringArray()) -> void:
	_on_notice_board_requested(board_id, title_key, rumor_line_keys)


func _on_notice_board_requested(board_id: StringName, title_key: String, rumor_line_keys: PackedStringArray) -> void:
	if not _can_open_modal():
		return
	_mode = &"board"
	_board_id = board_id
	_board_title_key = title_key
	_board_rumors = rumor_line_keys.duplicate()
	_rumor_idx = 0
	var resolved_title: String = tr(title_key) if not title_key.is_empty() else ""
	if resolved_title.is_empty() or _looks_like_raw_key(resolved_title):
		resolved_title = board_default_title(board_id)
	_title_label.text = resolved_title
	_rebuild_board()
	_open_modal()


func open_arena_board() -> void:
	_on_arena_board_requested()


func _on_arena_board_requested() -> void:
	if not _can_open_modal():
		return
	_mode = &"arena"
	_title_label.text = tr("ui_arena_board_title")
	_rebuild_arena_board()
	_open_modal()


func _focus_initial_control() -> void:
	if not is_visible_in_tree():
		return
	if not _nav_entries.is_empty():
		var idx: int = clampi(_nav_idx, 0, _nav_entries.size() - 1)
		var target_btn: Button = _nav_entries[idx].get("btn", null) as Button
		if target_btn != null and is_instance_valid(target_btn) and not target_btn.disabled and target_btn.focus_mode != Control.FOCUS_NONE:
			target_btn.grab_focus()
			return
	if _next_rumor_btn != null and is_instance_valid(_next_rumor_btn) and not _next_rumor_btn.disabled and _next_rumor_btn.focus_mode != Control.FOCUS_NONE:
		_next_rumor_btn.grab_focus()
		return
	if _close_btn != null and is_instance_valid(_close_btn) and _close_btn.focus_mode != Control.FOCUS_NONE:
		_close_btn.grab_focus()


func _open_modal() -> void:
	visible = true
	HitStop.cancel()
	if get_tree() != null:
		get_tree().paused = true
	_play_audio(&"ui_click", true)
	_update_hint_text()
	_focus_initial_control()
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
		_root.modulate = Color.WHITE
		return
	_root.scale = Vector2(0.94, 0.94)
	_root.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_ignore_time_scale(true)
	_open_tween.set_parallel(true)
	_open_tween.tween_property(_root, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(_root, "modulate:a", 1.0, 0.12)


func is_open() -> bool:
	return visible


func close_modal() -> void:
	_close()


func _close() -> void:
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
	_mode = &""
	_offer_quest_id = &""
	if get_tree() != null:
		get_tree().paused = false


func _clear_containers() -> void:
	_nav_entries.clear()
	_nav_idx = -1
	_rumor_text_lbl = null
	_rumor_count_lbl = null
	_next_rumor_btn = null
	for c: Node in _list_box.get_children():
		_list_box.remove_child(c)
		c.queue_free()
	for f: Node in _footer_box.get_children():
		_footer_box.remove_child(f)
		f.queue_free()
	if _offer_reward_host != null:
		for r: Node in _offer_reward_host.get_children():
			_offer_reward_host.remove_child(r)
			r.queue_free()
		_offer_reward_host.visible = false
	if _warta_article_box != null:
		for a: Node in _warta_article_box.get_children():
			_warta_article_box.remove_child(a)
			a.queue_free()
	for w: Node in _warta_box.get_children():
		if w == _warta_scroll:
			continue
		_warta_box.remove_child(w)
		w.queue_free()
	if _list_scroll != null:
		_list_scroll.scroll_vertical = 0
	if _warta_scroll != null:
		_warta_scroll.scroll_vertical = 0


func _format_rewards(q: Dictionary) -> String:
	return format_rewards_text(q)


func _make_reward_chip(icon_tex: Texture2D, txt: String, col: Color) -> HBoxContainer:
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override(&"separation", 3)
	var ic: TextureRect = TextureRect.new()
	ic.texture = icon_tex
	ic.custom_minimum_size = Vector2(14.0, 14.0)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	hb.add_child(ic)
	var lbl: Label = Label.new()
	lbl.text = txt
	lbl.add_theme_color_override(&"font_color", col)
	hb.add_child(lbl)
	return hb


func _rebuild_offer(q: Dictionary) -> void:
	_clear_containers()
	_apply_mode_size(&"offer")
	_badge_label.text = quest_category_label(q)
	_sub_icon.texture = IC_SCROLL
	_sub_right_label.text = ""
	_sub_right_label.visible = false
	_sub_strip.visible = not _subtitle_label.text.is_empty()

	var contract_card: PanelContainer = _make_card_panel(&"ParchmentPanel")
	contract_card.name = "OfferContractCard"
	if contract_card is GrimoireCard:
		(contract_card as GrimoireCard).set_card_padding(14.0, 9.0)
	else:
		var sb_offer_card: StyleBox = _make_compact_sb("ParchmentPanel", 10.0, 6.0)
		if sb_offer_card != null:
			contract_card.add_theme_stylebox_override(&"panel", sb_offer_card)
	_list_box.add_child(contract_card)

	var c_vb: VBoxContainer = VBoxContainer.new()
	c_vb.add_theme_constant_override(&"separation", 1)
	contract_card.add_child(c_vb)

	var name_lbl: Label = Label.new()
	name_lbl.theme_type_variation = &"HeadLabel"
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.text = tr(String(q.get("name_key", "")))
	c_vb.add_child(name_lbl)

	var c_div: GrimoireDottedRule = GrimoireDottedRule.new()
	c_div.custom_minimum_size = Vector2(0.0, 3.0)
	c_div.dot_seed = 23
	c_vb.add_child(c_div)

	var desc_lbl: Label = Label.new()
	desc_lbl.name = "OfferDescLabel"
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.add_theme_constant_override(&"line_spacing", 0)
	desc_lbl.add_theme_color_override(&"font_color", COL_INK)
	desc_lbl.text = tr(String(q.get("desc_key", "")))
	c_vb.add_child(desc_lbl)

	var gs: GameStateStore = GameStateStore.ref
	var snap: Dictionary = gs.quest_snapshot() if gs != null else {}
	var reg_ids: Array[StringName] = QuestDatabase.target_regions_for_quest(_offer_quest_id, snap)
	if not reg_ids.is_empty():
		var reg_names: PackedStringArray = PackedStringArray()
		for rid: StringName in reg_ids:
			var rname: String = _region_display_name(rid)
			if not rname.is_empty() and not reg_names.has(rname):
				reg_names.append(rname)
		if not reg_names.is_empty():
			var loc_hb: HBoxContainer = HBoxContainer.new()
			loc_hb.add_theme_constant_override(&"separation", 4)
			var comp_ic: TextureRect = TextureRect.new()
			comp_ic.texture = IC_COMPASS
			comp_ic.custom_minimum_size = Vector2(14.0, 12.0)
			comp_ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			comp_ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			loc_hb.add_child(comp_ic)
			var loc_lbl: Label = Label.new()
			loc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			loc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			loc_lbl.add_theme_color_override(&"font_color", COL_MUTED)
			loc_lbl.text = "Tujuan: %s" % ", ".join(reg_names)
			loc_hb.add_child(loc_lbl)
			c_vb.add_child(loc_hb)

	var lore_note: String = QuestDatabase.lore_note_for(_offer_quest_id)
	if not lore_note.is_empty():
		var l_div: GrimoireDottedRule = GrimoireDottedRule.new()
		l_div.custom_minimum_size = Vector2(0.0, 3.0)
		l_div.dot_seed = 41
		c_vb.add_child(l_div)

		var lore_hb: HBoxContainer = HBoxContainer.new()
		lore_hb.add_theme_constant_override(&"separation", 4)
		var lore_ic: TextureRect = TextureRect.new()
		lore_ic.texture = IC_BOOK
		lore_ic.custom_minimum_size = Vector2(12.0, 12.0)
		lore_ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		lore_ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		lore_hb.add_child(lore_ic)

		var lore_lbl: Label = Label.new()
		lore_lbl.name = "QuestLoreNote"
		lore_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lore_lbl.add_theme_font_size_override(&"font_size", 8)
		lore_lbl.add_theme_constant_override(&"line_spacing", 0)
		lore_lbl.add_theme_color_override(&"font_color", COL_MUTED)
		lore_lbl.text = lore_note
		lore_hb.add_child(lore_lbl)
		c_vb.add_child(lore_hb)

	# Kartu imbalan berikon (Emas, EXP, item bonus) — dipin tepat di atas tombol agar selalu terlihat penuh
	var rew_card: PanelContainer = _make_card_panel(&"SlotPanel")
	rew_card.name = "OfferRewardCard"
	if rew_card is GrimoireCard:
		(rew_card as GrimoireCard).set_card_padding(11.0, 5.5)
	else:
		var sb_offer_rew: StyleBox = _make_compact_sb("SlotPanel", 11.0, 5.5)
		if sb_offer_rew != null:
			rew_card.add_theme_stylebox_override(&"panel", sb_offer_rew)
	if _offer_reward_host != null:
		_offer_reward_host.add_child(rew_card)
		_offer_reward_host.visible = true
	else:
		_list_box.add_child(rew_card)

	var rew_flow: HFlowContainer = HFlowContainer.new()
	rew_flow.add_theme_constant_override(&"h_separation", 8)
	rew_flow.add_theme_constant_override(&"v_separation", 2)
	rew_card.add_child(rew_flow)

	var rew_cap: Label = Label.new()
	rew_cap.text = "Hadiah:"
	rew_cap.add_theme_color_override(&"font_color", COL_MUTED)
	rew_flow.add_child(rew_cap)

	var rg: int = int(q.get("reward_gold", 0))
	var re: int = int(q.get("reward_exp", 0))
	if rg > 0:
		rew_flow.add_child(_make_reward_chip(IC_COIN, "+%dG" % rg, COL_GOLD_INK))
	if re > 0:
		rew_flow.add_child(_make_reward_chip(IC_HOLY, "+%d EXP" % re, COL_EXP_INK))
	var r_items: Dictionary = q.get("reward_items", {}) as Dictionary
	for k: Variant in r_items.keys():
		var item_sn: StringName = StringName(str(k))
		var qty: int = int(r_items[k])
		if qty > 0:
			var i_ic: Texture2D = InventoryMenu.icon_for(item_sn)
			rew_flow.add_child(_make_reward_chip(i_ic if i_ic != null else IC_SCROLL, "+%d %s" % [qty, ItemDatabase.display_name(item_sn)], COL_GAIN))

	_footer_box.visible = true
	var btn_decline: Button = Button.new()
	btn_decline.text = tr("ui_quest_decline")
	btn_decline.custom_minimum_size = Vector2(76.0, 22.0)
	btn_decline.focus_mode = Control.FOCUS_ALL
	_apply_btn_styles(btn_decline)
	btn_decline.pressed.connect(_close)
	_footer_box.add_child(btn_decline)

	var btn_accept: Button = Button.new()
	btn_accept.theme_type_variation = &"PrimaryButton"
	btn_accept.text = tr("ui_quest_accept")
	btn_accept.custom_minimum_size = Vector2(96.0, 22.0)
	btn_accept.focus_mode = Control.FOCUS_ALL
	btn_accept.pressed.connect(_on_accept_offer)
	_footer_box.add_child(btn_accept)

	_nav_entries.append({"btn": btn_decline, "card": contract_card})
	_nav_entries.append({"btn": btn_accept, "card": rew_card})
	_nav_idx = 1
	_wire_nav_neighbors()
	if is_visible_in_tree():
		btn_accept.grab_focus()


func _on_accept_offer() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and _offer_quest_id != &"":
		if gs.accept_quest(_offer_quest_id):
			_play_audio(&"heal", false)
	_close()


func _rebuild_arena_board() -> void:
	_clear_containers()
	_apply_mode_size(&"arena")
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return

	var wins: int = int(gs.get_flag(&"arena_wins", 0))
	var best_tier: int = int(gs.get_flag(&"arena_best_tier", 0))
	var t4_open: bool = ArenaTrialController.is_tier4_unlocked(gs)
	_badge_label.text = "Terbuka %d/4" % (4 if t4_open else 3)
	_sub_icon.texture = IC_HOLY if best_tier >= 4 else IC_SWORD_BIG
	_subtitle_label.add_theme_color_override(&"font_color", COL_INK)
	_subtitle_label.text = "Gelar: %s · Total Kemenangan: %d" % [ArenaTrialController.rank_title_for(wins, best_tier), wins]
	_sub_right_label.text = ""
	_sub_right_label.visible = false
	_sub_strip.visible = true
	_footer_box.visible = false

	var tiers: Array[Dictionary] = [
		{"tier": 1, "name": tr("ui_arena_tier_1"), "desc": "2 Bandit Penjarah & 1 Pemanah Bandit\nHadiah: 110G · 90 EXP", "unlocked": true},
		{"tier": 2, "name": tr("ui_arena_tier_2"), "desc": "Pemanah, Golem, & Bandit Penjarah\nHadiah: 220G · 180 EXP · +1 Ramuan Besar", "unlocked": true},
		{"tier": 3, "name": tr("ui_arena_tier_3"), "desc": "Golem Es, Tengkorak, & Kapten Bandit\nHadiah: 380G · 300 EXP · +1 Pecahan Kristal", "unlocked": true},
		{
			"tier": 4,
			"name": tr("ui_arena_tier_4"),
			"desc": tr("ui_arena_tier_4_desc") if t4_open else tr("ui_arena_tier_4_locked"),
			"unlocked": t4_open,
		},
	]

	for item: Dictionary in tiers:
		var t_num: int = int(item["tier"])
		var is_unlocked: bool = bool(item.get("unlocked", true))
		var best_t: float = float(gs.get_flag(StringName("arena_best_time_t%d" % t_num), 0.0))

		var card: PanelContainer = _make_card_panel(&"ParchmentPanel" if is_unlocked else &"SlotPanel")
		if not is_unlocked:
			card.modulate.a = 0.80
		_list_box.add_child(card)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 5)
		card.add_child(row)

		row.add_child(_make_icon_box(icon_for_arena_tier(t_num, is_unlocked), 24.0, 18.0))

		var col: VBoxContainer = VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override(&"separation", 1)
		row.add_child(col)

		var top_hb: HBoxContainer = HBoxContainer.new()
		top_hb.add_theme_constant_override(&"separation", 4)
		col.add_child(top_hb)

		var lt: Label = Label.new()
		lt.theme_type_variation = &"HeadLabel"
		lt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lt.text = str(item["name"])
		top_hb.add_child(lt)

		var rec_lbl: Label = Label.new()
		rec_lbl.text = "Rekor: %s" % ArenaTrialController.format_best_time(best_t)
		rec_lbl.add_theme_color_override(&"font_color", COL_GAIN if best_t > 0.0 else COL_MUTED)
		top_hb.add_child(rec_lbl)

		var ld: Label = Label.new()
		ld.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ld.add_theme_font_size_override(&"font_size", 8)
		ld.add_theme_constant_override(&"line_spacing", 1)
		ld.add_theme_color_override(&"font_color", COL_INK if is_unlocked else COL_LOSS)
		ld.text = str(item["desc"])
		col.add_child(ld)

		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(68.0, 22.0)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.text = "Tantang" if is_unlocked else "Terkunci"
		btn.disabled = not is_unlocked
		btn.focus_mode = Control.FOCUS_ALL if is_unlocked else Control.FOCUS_NONE
		_apply_btn_styles(btn)
		if is_unlocked:
			btn.pressed.connect(func() -> void: start_arena_tier(t_num))
			btn.focus_entered.connect(func() -> void: _scroll_list_to_card(card))
			_nav_entries.append({"btn": btn, "card": card})
		row.add_child(btn)

	_wire_nav_neighbors()
	if not _nav_entries.is_empty():
		_nav_idx = 0
		if is_visible_in_tree():
			(_nav_entries[0]["btn"] as Button).grab_focus()
	elif _close_btn != null and is_visible_in_tree():
		_close_btn.grab_focus()


func start_arena_tier(tier: int) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return false
	var clamped: int = clampi(tier, 1, 4)
	if clamped == 4 and not ArenaTrialController.is_tier4_unlocked(gs):
		return false
	gs.set_flag(&"arena_trial_pending", clamped)
	_close()
	if SceneService.ref != null and not SceneService.ref.is_busy():
		SceneService.ref.change_map("res://maps/interiors/arena.tscn", &"default", DisplayServer.get_name() != "headless")
	return true


func _rebuild_board() -> void:
	_clear_containers()
	_apply_mode_size(&"board")
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	_refresh_board_subtitle()
	_footer_box.visible = false

	# Kolom Kiri: Kepala tetap + area artikel fleksibel (_warta_scroll) + Catatan Warga tetap di bawah
	var warta_hdr: PanelContainer = _make_plank_header(IC_BOOK, "Warta Lumina")
	_warta_box.add_child(warta_hdr)
	_warta_box.move_child(warta_hdr, 0)
	var article_host: VBoxContainer = _warta_article_box if _warta_article_box != null else _warta_box
	var w_mode: StringName = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else &"clear"
	var warta: Dictionary = WartaLuminaDatabase.headline_for(_board_id, gs, w_mode)
	if not warta.is_empty():
		var ed_txt: String = str(warta.get("edition", "Warta Lumina"))
		var ed_short: String = ed_txt.trim_prefix("Warta Lumina · ")
		var ed_lbl: Label = Label.new()
		ed_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ed_lbl.add_theme_font_size_override(&"font_size", 8)
		ed_lbl.add_theme_constant_override(&"line_spacing", 0)
		ed_lbl.add_theme_color_override(&"font_color", COL_GOLD_INK)
		ed_lbl.text = ed_short if not ed_short.is_empty() else ed_txt
		article_host.add_child(ed_lbl)

		var hl_lbl: Label = Label.new()
		hl_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hl_lbl.max_lines_visible = 8
		hl_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		hl_lbl.add_theme_font_size_override(&"font_size", 8)
		hl_lbl.add_theme_constant_override(&"line_spacing", 0)
		hl_lbl.add_theme_color_override(&"font_color", COL_INK)
		hl_lbl.text = str(warta.get("headline", ""))
		article_host.add_child(hl_lbl)

		var w_div: GrimoireDottedRule = GrimoireDottedRule.new()
		w_div.custom_minimum_size = Vector2(0.0, 2.0)
		w_div.dot_seed = 47
		article_host.add_child(w_div)

		var w_row: HBoxContainer = HBoxContainer.new()
		w_row.add_theme_constant_override(&"separation", 3)
		var is_night: bool = gs.world_hour >= 18.0 or gs.world_hour < 6.0
		var w_ic: TextureRect = TextureRect.new()
		w_ic.texture = IC_MOON if is_night else IC_SUN
		w_ic.custom_minimum_size = Vector2(10.0, 10.0)
		w_ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		w_ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		w_row.add_child(w_ic)

		var w_lbl: Label = Label.new()
		w_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		w_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		w_lbl.add_theme_font_size_override(&"font_size", 8)
		w_lbl.add_theme_constant_override(&"line_spacing", 0)
		w_lbl.add_theme_color_override(&"font_color", COL_MUTED)
		var w_note: String = str(warta.get("weather_note", ""))
		if w_note.begins_with("Prakiraan Cuaca: "):
			w_note = w_note.trim_prefix("Prakiraan Cuaca: ")
		w_lbl.text = w_note
		w_row.add_child(w_lbl)
		article_host.add_child(w_row)

		var trade_note: String = str(warta.get("trade_note", "")).strip_edges()
		if not trade_note.is_empty():
			var tn_lbl: Label = Label.new()
			tn_lbl.name = "WartaTradeNote"
			tn_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tn_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			tn_lbl.max_lines_visible = 4
			tn_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			tn_lbl.add_theme_font_size_override(&"font_size", 8)
			tn_lbl.add_theme_constant_override(&"line_spacing", 0)
			var is_disr_note: bool = trade_note.begins_with("Jalur Rawan:") or trade_note.begins_with("DARURAT")
			tn_lbl.add_theme_color_override(&"font_color", COL_LOSS if is_disr_note else COL_GAIN)
			tn_lbl.text = trade_note
			article_host.add_child(tn_lbl)

	if not _board_rumors.is_empty():
		var rum_card: PanelContainer = PanelContainer.new()
		rum_card.name = "RumorCard"
		var rum_sb: StyleBoxFlat = StyleBoxFlat.new()
		rum_sb.bg_color = Color(0.892, 0.844, 0.742, 0.82)
		rum_sb.border_color = Color(0.545, 0.430, 0.250, 0.72)
		rum_sb.set_border_width_all(1)
		rum_sb.set_corner_radius_all(2)
		rum_sb.corner_detail = 1
		rum_sb.anti_aliasing = false
		rum_sb.content_margin_left = 10.0
		rum_sb.content_margin_right = 10.0
		rum_sb.content_margin_top = 7.0
		rum_sb.content_margin_bottom = 7.0
		rum_card.add_theme_stylebox_override(&"panel", rum_sb)
		_warta_box.add_child(rum_card)
		var rum_vb: VBoxContainer = VBoxContainer.new()
		rum_vb.add_theme_constant_override(&"separation", 1)
		rum_card.add_child(rum_vb)

		var rum_hd: HBoxContainer = HBoxContainer.new()
		rum_hd.add_theme_constant_override(&"separation", 4)
		var rum_title: Label = Label.new()
		rum_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rum_title.add_theme_font_size_override(&"font_size", 8)
		rum_title.text = "Catatan Warga"
		rum_title.add_theme_color_override(&"font_color", COL_GOLD_INK)
		rum_hd.add_child(rum_title)

		_rumor_count_lbl = Label.new()
		_rumor_count_lbl.add_theme_font_size_override(&"font_size", 8)
		_rumor_count_lbl.add_theme_color_override(&"font_color", COL_MUTED)
		_rumor_count_lbl.visible = _board_rumors.size() > 1
		rum_hd.add_child(_rumor_count_lbl)
		rum_vb.add_child(rum_hd)

		_rumor_text_lbl = Label.new()
		_rumor_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_rumor_text_lbl.max_lines_visible = 2
		_rumor_text_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_rumor_text_lbl.add_theme_font_size_override(&"font_size", 8)
		_rumor_text_lbl.add_theme_constant_override(&"line_spacing", 0)
		_rumor_text_lbl.add_theme_color_override(&"font_color", COL_INK)
		rum_vb.add_child(_rumor_text_lbl)
		_update_rumor_display()

		if _board_rumors.size() > 1:
			var next_rumor_btn: Button = Button.new()
			next_rumor_btn.name = "NextRumorBtn"
			next_rumor_btn.text = "Rumor Lain"
			next_rumor_btn.custom_minimum_size = Vector2(0.0, 18.0)
			next_rumor_btn.add_theme_font_size_override(&"font_size", 8)
			next_rumor_btn.focus_mode = Control.FOCUS_ALL
			_apply_btn_styles(next_rumor_btn)
			next_rumor_btn.pressed.connect(_cycle_rumor)
			rum_vb.add_child(next_rumor_btn)
			_next_rumor_btn = next_rumor_btn

	# Kolom Kanan - Seksi 1: Kontrak & Misi Wilayah
	var snap: Dictionary = gs.quest_snapshot()
	var entries: Array[Dictionary] = QuestDatabase.quests_for_board(_board_id, snap, gs.accepted_quests, gs.claimed_quests)
	var done_q_cnt: int = 0
	for it_cnt: Dictionary in entries:
		if String(it_cnt["status"]) == "claimed":
			done_q_cnt += 1
	if not entries.is_empty():
		_list_box.add_child(_make_plank_header(IC_SCROLL, "%s (%d/%d)" % [tr("ui_board_contracts_header"), done_q_cnt, entries.size()]))

	for item: Dictionary in entries:
		var q: Dictionary = item["quest"] as Dictionary
		var qid: StringName = q["id"] as StringName
		var status: String = String(item["status"])
		var prog: String = String(item["progress"])
		var giver_key: String = String(q.get("giver_npc", ""))
		var giver_txt: String = tr(giver_key) if not giver_key.is_empty() else ""

		var card: PanelContainer = _make_card_panel(&"SlotPanel" if status == "claimed" else &"ParchmentPanel")
		if status == "claimed":
			card.modulate.a = 0.80
		_list_box.add_child(card)

		var card_vb: VBoxContainer = VBoxContainer.new()
		card_vb.add_theme_constant_override(&"separation", 2)
		card.add_child(card_vb)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 4)
		card_vb.add_child(row)

		row.add_child(_make_icon_box(_quest_icon_for(q), 20.0, 16.0))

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
		lbl_t.text = tr(String(q.get("name_key", "")))
		top_hb.add_child(lbl_t)

		var status_txt: String = _quest_status_label(status, prog)
		var lbl_st: Label = Label.new()
		lbl_st.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		lbl_st.text = status_txt
		lbl_st.add_theme_color_override(&"font_color", status_color_for(status))
		top_hb.add_child(lbl_st)

		var lbl_d: Label = Label.new()
		lbl_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_d.add_theme_color_override(&"font_color", COL_INK)
		lbl_d.text = tr(String(q.get("desc_key", "")))
		col.add_child(lbl_d)

		var meta: String = format_rewards_text(q)
		if not giver_txt.is_empty():
			meta = "%s · %s" % [tr("ui_quest_giver_fmt") % giver_txt, meta]
		var lbl_m: Label = Label.new()
		lbl_m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_m.add_theme_color_override(&"font_color", COL_GOLD_INK if status != "claimed" else COL_MUTED)
		lbl_m.text = meta
		col.add_child(lbl_m)

		if status == "active" or status == "ready":
			var pair: Vector2i = QuestDatabase.progress_pair(q, snap)
			if pair.y > 0:
				var p_ratio: float = clampf(float(pair.x) / float(pair.y), 0.0, 1.0)
				col.add_child(_make_progress_bar(p_ratio, status == "ready"))

		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(64.0, 20.0)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_apply_btn_styles(btn)
		if status == "available":
			btn.text = tr("ui_quest_take")
			btn.focus_mode = Control.FOCUS_ALL
			btn.pressed.connect(func() -> void: _on_board_accept(qid))
			btn.focus_entered.connect(func() -> void: _scroll_list_to_card(card))
			_nav_entries.append({"btn": btn, "card": card})
		elif status == "ready":
			btn.text = tr("ui_claim")
			btn.focus_mode = Control.FOCUS_ALL
			btn.pressed.connect(func() -> void: _on_board_claim(qid))
			btn.focus_entered.connect(func() -> void: _scroll_list_to_card(card))
			_nav_entries.append({"btn": btn, "card": card})
		elif status == "active":
			btn.text = prog
			btn.disabled = true
			btn.focus_mode = Control.FOCUS_NONE
		else:
			btn.text = tr("ui_claimed")
			btn.disabled = true
			btn.focus_mode = Control.FOCUS_NONE
		row.add_child(btn)

		var q_lore: String = QuestDatabase.lore_note_for(qid)
		if not q_lore.is_empty():
			var q_div: GrimoireDottedRule = GrimoireDottedRule.new()
			q_div.custom_minimum_size = Vector2(0.0, 2.0)
			q_div.dot_seed = absi(qid.hash()) % 200 + 13
			card_vb.add_child(q_div)

			var qlbl_lore: Label = Label.new()
			qlbl_lore.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			qlbl_lore.add_theme_constant_override(&"line_spacing", 0)
			qlbl_lore.add_theme_color_override(&"font_color", COL_MUTED)
			qlbl_lore.text = q_lore
			card_vb.add_child(qlbl_lore)

	# Kolom Kanan - Seksi 2: Komisi Harian Balai Pemburu & Serikat
	var is_mkt: bool = gs.is_market_day()
	_list_box.add_child(_make_plank_header(IC_COIN, tr("ui_board_commissions_header"), "+25% Hari Pasar" if is_mkt else ""))

	var branch_advisory: String = GuildCommissionDatabase.branch_advisory_summary(gs).strip_edges()
	if not branch_advisory.is_empty():
		var adv_card: PanelContainer = _make_card_panel(&"SlotPanel")
		adv_card.name = "GuildBranchAdvisoryCard"
		if adv_card is GrimoireCard:
			(adv_card as GrimoireCard).set_card_padding(14.0, 9.0)
		_list_box.add_child(adv_card)

		var adv_hb: HBoxContainer = HBoxContainer.new()
		adv_hb.add_theme_constant_override(&"separation", 4)
		adv_card.add_child(adv_hb)

		var adv_ic: TextureRect = TextureRect.new()
		adv_ic.texture = IC_SCROLL
		adv_ic.custom_minimum_size = Vector2(12.0, 12.0)
		adv_ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		adv_ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		adv_hb.add_child(adv_ic)

		var adv_vb: VBoxContainer = VBoxContainer.new()
		adv_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		adv_vb.add_theme_constant_override(&"separation", 1)
		adv_hb.add_child(adv_vb)

		var adv_hd: Label = Label.new()
		adv_hd.theme_type_variation = &"HeadLabel"
		adv_hd.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		adv_hd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		adv_hd.add_theme_color_override(&"font_color", COL_GOLD_INK)
		adv_hd.text = "Nota Lapangan Balai"
		adv_vb.add_child(adv_hd)

		var adv_lbl: Label = Label.new()
		adv_lbl.name = "GuildBranchAdvisoryLabel"
		adv_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		adv_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		adv_lbl.add_theme_constant_override(&"line_spacing", 0)
		adv_lbl.add_theme_color_override(&"font_color", COL_INK)
		adv_lbl.text = branch_advisory
		adv_vb.add_child(adv_lbl)

	var comms: Array[Dictionary] = GuildCommissionDatabase.daily_commissions_for(_board_id, gs)
	for ce: Dictionary in comms:
		var tmpl: Dictionary = ce["template"] as Dictionary
		var cid: StringName = ce["id"] as StringName
		var ckind: String = str(ce["kind"])
		var cstatus: String = str(ce["status"])
		var cprog: String = str(ce["progress"])
		var cgold: int = int(ce["gold"])
		var cexp: int = int(ce["exp"])
		var crew_items: Dictionary = ce.get("reward_items", {}) as Dictionary

		var card_c: PanelContainer = _make_card_panel(&"SlotPanel" if cstatus == "done" else &"ParchmentPanel")
		if card_c is GrimoireCard:
			(card_c as GrimoireCard).set_card_padding(14.0, 9.0)
		if cstatus == "done":
			card_c.modulate.a = 0.80
		_list_box.add_child(card_c)

		var card_c_vb: VBoxContainer = VBoxContainer.new()
		card_c_vb.add_theme_constant_override(&"separation", 1)
		card_c.add_child(card_c_vb)

		var crow: HBoxContainer = HBoxContainer.new()
		crow.add_theme_constant_override(&"separation", 4)
		card_c_vb.add_child(crow)

		crow.add_child(_make_icon_box(icon_for_commission(tmpl), 20.0, 16.0))

		var ccol: VBoxContainer = VBoxContainer.new()
		ccol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ccol.add_theme_constant_override(&"separation", 1)
		crow.add_child(ccol)

		var ctop: HBoxContainer = HBoxContainer.new()
		ctop.add_theme_constant_override(&"separation", 4)
		ccol.add_child(ctop)

		var clbl_t: Label = Label.new()
		clbl_t.theme_type_variation = &"HeadLabel"
		clbl_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		clbl_t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		clbl_t.add_theme_font_size_override(&"font_size", 10)
		clbl_t.add_theme_constant_override(&"line_spacing", 0)
		clbl_t.text = tr(String(tmpl["name_key"]))
		ctop.add_child(clbl_t)

		var clbl_st: Label = Label.new()
		clbl_st.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		clbl_st.add_theme_font_size_override(&"font_size", 8)
		clbl_st.text = _comm_status_label(cstatus, cprog)
		clbl_st.add_theme_color_override(&"font_color", status_color_for(cstatus))
		ctop.add_child(clbl_st)

		var clbl_d: Label = Label.new()
		clbl_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		clbl_d.add_theme_font_size_override(&"font_size", 8)
		clbl_d.add_theme_constant_override(&"line_spacing", 0)
		clbl_d.add_theme_color_override(&"font_color", COL_INK)
		clbl_d.text = tr(String(tmpl["desc_key"]))
		ccol.add_child(clbl_d)

		var ctax_exempt: bool = bool(ce.get("grants_tax_exempt", tmpl.get("grants_tax_exempt", false)))
		var rew_parts: PackedStringArray = PackedStringArray([cprog, "+%dG" % cgold, "+%d EXP" % cexp])
		for rk: Variant in crew_items.keys():
			var rqty: int = int(crew_items[rk])
			if rqty > 0:
				rew_parts.append("+%d %s" % [rqty, ItemDatabase.display_name(StringName(str(rk)))])
		if ctax_exempt:
			rew_parts.append("Bebas Pungutan 24j")
		var clbl_r: Label = Label.new()
		clbl_r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		clbl_r.add_theme_font_size_override(&"font_size", 8)
		clbl_r.add_theme_constant_override(&"line_spacing", 0)
		clbl_r.text = " · ".join(rew_parts)
		var r_col: Color = COL_GOLD_INK
		if cstatus == "ready":
			r_col = COL_GAIN
		elif cstatus == "insufficient":
			r_col = COL_LOSS
		elif cstatus == "done":
			r_col = COL_MUTED
		clbl_r.add_theme_color_override(&"font_color", r_col)
		ccol.add_child(clbl_r)

		var c_ratio: float = _commission_progress_ratio(tmpl, cstatus, cprog, gs)
		ccol.add_child(_make_progress_bar(c_ratio, cstatus == "ready" or cstatus == "done"))

		var cbtn: Button = Button.new()
		cbtn.custom_minimum_size = Vector2(58.0, 20.0)
		cbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_apply_btn_styles(cbtn)
		if cstatus == "done":
			cbtn.text = tr("ui_claimed")
			cbtn.disabled = true
			cbtn.focus_mode = Control.FOCUS_NONE
		elif cstatus == "ready":
			cbtn.text = tr("ui_comm_deliver_btn") if ckind == "deliver_item" else tr("ui_claim")
			cbtn.focus_mode = Control.FOCUS_ALL
			cbtn.pressed.connect(func() -> void: _on_commission_claim(cid))
			cbtn.focus_entered.connect(func() -> void: _scroll_list_to_card(card_c))
			_nav_entries.append({"btn": cbtn, "card": card_c})
		elif ckind == "daily_stat" and cstatus == "available":
			cbtn.text = tr("ui_quest_take")
			cbtn.focus_mode = Control.FOCUS_ALL
			cbtn.pressed.connect(func() -> void: _on_commission_accept(cid))
			cbtn.focus_entered.connect(func() -> void: _scroll_list_to_card(card_c))
			_nav_entries.append({"btn": cbtn, "card": card_c})
		else:
			cbtn.text = tr("ui_comm_deliver_btn") if ckind == "deliver_item" else cprog
			cbtn.disabled = true
			cbtn.focus_mode = Control.FOCUS_NONE
		crow.add_child(cbtn)

		var field_brief: String = GuildCommissionDatabase.field_brief_for(cid)
		var eco_reason: String = GuildCommissionDatabase.eco_reason_for(cid)
		var risk_note: String = GuildCommissionDatabase.risk_note_for(cid)
		if not field_brief.is_empty() or not eco_reason.is_empty() or not risk_note.is_empty():
			var c_div: GrimoireDottedRule = GrimoireDottedRule.new()
			c_div.custom_minimum_size = Vector2(0.0, 2.0)
			c_div.dot_seed = absi(cid.hash()) % 200 + 53
			card_c_vb.add_child(c_div)

			var brief_vb: VBoxContainer = VBoxContainer.new()
			brief_vb.add_theme_constant_override(&"separation", 1)
			card_c_vb.add_child(brief_vb)

			if not field_brief.is_empty():
				var fb_lbl: Label = Label.new()
				fb_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				fb_lbl.add_theme_font_size_override(&"font_size", 8)
				fb_lbl.add_theme_constant_override(&"line_spacing", 0)
				fb_lbl.add_theme_color_override(&"font_color", COL_INK)
				fb_lbl.text = "Lapangan: %s" % field_brief
				brief_vb.add_child(fb_lbl)

			if not eco_reason.is_empty():
				var eco_lbl: Label = Label.new()
				eco_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				eco_lbl.add_theme_font_size_override(&"font_size", 8)
				eco_lbl.add_theme_constant_override(&"line_spacing", 0)
				eco_lbl.add_theme_color_override(&"font_color", COL_GAIN)
				eco_lbl.text = "Ekologi: %s" % eco_reason
				brief_vb.add_child(eco_lbl)

			if not risk_note.is_empty():
				var risk_lbl: Label = Label.new()
				risk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				risk_lbl.add_theme_font_size_override(&"font_size", 8)
				risk_lbl.add_theme_constant_override(&"line_spacing", 0)
				risk_lbl.add_theme_color_override(&"font_color", COL_LOSS)
				risk_lbl.text = "Risiko: %s" % risk_note
				brief_vb.add_child(risk_lbl)

	_wire_nav_neighbors()
	if not _nav_entries.is_empty():
		_nav_idx = 0
		if is_visible_in_tree():
			(_nav_entries[0]["btn"] as Button).grab_focus()
	elif _next_rumor_btn != null and not _next_rumor_btn.disabled and is_visible_in_tree():
		_next_rumor_btn.grab_focus()
	elif _close_btn != null and is_visible_in_tree():
		_close_btn.grab_focus()


func _quest_status_label(status: String, prog: String) -> String:
	match status:
		"claimed":
			return tr("ui_quest_status_claimed")
		"ready":
			return tr("ui_quest_status_ready")
		"active":
			return "%s · %s" % [tr("ui_quest_status_active"), prog]
		_:
			return tr("ui_quest_status_available")


func _comm_status_label(cstatus: String, cprog: String) -> String:
	match cstatus:
		"done":
			return tr("ui_quest_status_claimed")
		"ready":
			return tr("ui_quest_status_ready")
		"active":
			return "%s · %s" % [tr("ui_quest_status_active"), cprog]
		"insufficient":
			return "Kurang"
		_:
			return tr("ui_quest_status_available")


func _commission_progress_ratio(tmpl: Dictionary, cstatus: String, cprog: String, gs: GameStateStore) -> float:
	if cstatus == "ready" or cstatus == "done":
		return 1.0
	var need: int = maxi(1, int(tmpl.get("need", 1)))
	if str(tmpl.get("kind", "")) == "deliver_item" and gs != null:
		var have: int = InventoryLogic.count_item(gs.inventory, tmpl.get("item_id", &"") as StringName)
		return clampf(float(have) / float(need), 0.0, 1.0)
	var slash_pos: int = cprog.rfind("/")
	if slash_pos > 0:
		var cur_num: int = int(cprog.substr(0, slash_pos).get_slice(" ", cprog.substr(0, slash_pos).get_slice_count(" ") - 1))
		var req_num: int = maxi(1, int(cprog.substr(slash_pos + 1)))
		return clampf(float(cur_num) / float(req_num), 0.0, 1.0)
	return 0.0


func _cycle_rumor() -> void:
	if _board_rumors.size() <= 1:
		return
	_rumor_idx = (_rumor_idx + 1) % _board_rumors.size()
	_play_audio(&"ui_click", true)
	_update_rumor_display()


func _update_rumor_display() -> void:
	if _board_rumors.is_empty():
		return
	var idx: int = posmod(_rumor_idx, _board_rumors.size())
	if _rumor_text_lbl != null:
		var rtxt: String = tr(_board_rumors[idx])
		if _looks_like_raw_key(rtxt):
			var reg_list_v: Variant = ReadableProp.BOARD_REGIONAL_NOTICES.get(_board_id, [])
			if reg_list_v is Array and not (reg_list_v as Array).is_empty():
				var fb_arr: Array = reg_list_v as Array
				rtxt = str(fb_arr[posmod(idx, fb_arr.size())])
			else:
				rtxt = board_default_title(_board_id)
		_rumor_text_lbl.text = rtxt
	if _rumor_count_lbl != null:
		_rumor_count_lbl.text = "%d/%d" % [idx + 1, _board_rumors.size()]


func _refresh_board_subtitle() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if _subtitle_label == null or gs == null:
		return
	var done_cnt: int = GuildCommissionDatabase.completed_total(gs)
	var rank_str: String = GuildCommissionDatabase.rank_title_for(done_cnt)
	_sub_icon.texture = IC_SCROLL
	_subtitle_label.add_theme_color_override(&"font_color", COL_INK)
	_subtitle_label.text = "Serikat: %s · Komisi Tuntas: %d" % [rank_str, done_cnt]
	_sub_strip.visible = true
	if _sub_right_label != null:
		if gs.is_market_day():
			_sub_right_label.text = "Hari Pasar: +25% Emas"
			_sub_right_label.add_theme_color_override(&"font_color", COL_GOLD_INK)
		else:
			_sub_right_label.text = "Hari %d" % gs.world_day
			_sub_right_label.add_theme_color_override(&"font_color", COL_MUTED)
		_sub_right_label.visible = true
	if _badge_label != null:
		_badge_label.text = "%s · %d%s" % [rank_str, done_cnt, " +25%" if gs.is_market_day() else ""]


func _on_commission_accept(cid: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and GuildCommissionDatabase.accept_commission(gs, cid):
		_play_audio(&"heal", false)
		var tmpl: Dictionary = GuildCommissionDatabase.get_template(cid)
		if EventsBus.ref != null and not tmpl.is_empty():
			EventsBus.ref.notification_requested.emit(tr("msg_comm_accepted") % tr(String(tmpl["name_key"])))
	_rebuild_board()


func _on_commission_claim(cid: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var res: Dictionary = GuildCommissionDatabase.claim_commission(gs, cid)
	if bool(res.get("ok", false)):
		_play_audio(&"level_up", false)
		if EventsBus.ref != null:
			var reward_txt: String = String(res.get("reward_text", "")).strip_edges()
			var rank_txt: String = str(res.get("rank_title", ""))
			if not reward_txt.is_empty():
				EventsBus.ref.notification_requested.emit(
					"Komisi Serikat tuntas! %s (%s)" % [reward_txt, rank_txt]
				)
			else:
				EventsBus.ref.notification_requested.emit(
					tr("msg_comm_claimed") % [int(res["gold"]), int(res["exp"]), rank_txt]
				)
	_rebuild_board()


func _on_board_accept(qid: StringName) -> void:
	if GameStateStore.ref != null and GameStateStore.ref.accept_quest(qid):
		_play_audio(&"heal", false)
	_rebuild_board()


func _on_board_claim(qid: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and gs.turn_in_quest(qid):
		_play_audio(&"level_up", false)
		var q: Dictionary = QuestDatabase.get_quest(qid)
		if EventsBus.ref != null and not q.is_empty():
			EventsBus.ref.notification_requested.emit(
				tr("msg_quest_turned_in") % [tr(String(q.get("name_key", ""))), format_rewards_text(q)]
			)
	_rebuild_board()

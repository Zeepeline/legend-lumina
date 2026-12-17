class_name CookingMenu
extends Control
## Buku resep & dapur memasak hangat 2-kolom bergaya kayu-perkamen Fields of Mistria + Eastward.
## Terbuka saat berinteraksi dengan perapian Rumah Arka, api unggun perjalanan, atau Dapur Herbal Klinik.

const SEAL_CLOSE_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_close.png")
const TWEEN_DUR: float = 0.14
const DETAIL_SCROLL_STEP: int = 24
const IC_MEAL_STEW: Texture2D = preload("res://assets/art/ui/ic_meal_hearty_stew.png")
const MEAL_ICONS: Dictionary = {
	&"camp_tea": preload("res://assets/art/ui/ic_meal_camp_tea.png"),
	&"honey_fish": preload("res://assets/art/ui/ic_meal_honey_fish.png"),
	&"hearty_stew": IC_MEAL_STEW,
	&"lake_broth": preload("res://assets/art/ui/ic_meal_lake_broth.png"),
	&"mirror_gourami_soup": preload("res://assets/art/ui/ic_meal_mirror_gourami_soup.png"),
	&"twilight_barbel_roast": preload("res://assets/art/ui/ic_meal_twilight_barbel_roast.png"),
	&"swamp_catfish_broth": preload("res://assets/art/ui/ic_meal_swamp_catfish_broth.png"),
	&"alpine_trout_soup": preload("res://assets/art/ui/ic_meal_alpine_trout_soup.png"),
	&"windmill_honey_toast": preload("res://assets/art/ui/ic_meal_windmill_honey_toast.png"),
	&"ember_spice_broth": preload("res://assets/art/ui/ic_meal_ember_spice_broth.png"),
}
const IC_MEAL_FALLBACK: Texture2D = IC_MEAL_STEW

const COL_INK: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_MUTED: Color = Color(0.353, 0.302, 0.361, 1.0)
const COL_GOLD_INK: Color = Color(0.478, 0.322, 0.098, 1.0)
const COL_GAIN: Color = Color(0.122, 0.302, 0.361, 1.0)
const COL_LOSS: Color = Color(0.686, 0.212, 0.184, 1.0)
const COL_COUNT_GOLD: Color = Color(1.0, 0.92, 0.64, 1.0)

static var ref: CookingMenu = null

var _root_panel: Control = null
var _panel: PanelContainer = null
var _title_label: Label = null
var _recipe_count_label: Label = null
var _close_btn: BaseButton = null
var _active_buff_label: Label = null
var _buff_bar: HudGradientBar = null
var _scroll_box: ScrollContainer = null
var _list_box: VBoxContainer = null
var _detail_card: PanelContainer = null
var _detail_icon: TextureRect = null
var _detail_name: Label = null
var _detail_buff_name: Label = null
var _detail_scroll: ScrollContainer = null
var _detail_effects: Label = null
var _detail_lore_box: PanelContainer = null
var _detail_origin: Label = null
var _detail_flavor_note: Label = null
var _detail_ingredients_box: VBoxContainer = null
var _detail_overwrite_label: Label = null
var _detail_cook_btn: Button = null

var _meal_entries: Array[Dictionary] = []
var _selected_idx: int = 0
var _open_tween: Tween = null
var _compact_btn_styles: Dictionary = {}
var _card_style_normal: StyleBox = null
var _card_style_sel: StyleBox = null
var _banner_style: StyleBox = null
var _pending_scroll: bool = false
var _list_layout_ready: bool = false


## Mengembalikan ikon hidangan non-null untuk seluruh 16 resep di CookingDatabase melalui IconRegistry.
static func meal_icon_for(meal_id: StringName) -> Texture2D:
	var tex: Texture2D = IconRegistry.for_meal(meal_id)
	if tex != null:
		return tex
	if MEAL_ICONS.has(meal_id):
		return MEAL_ICONS[meal_id] as Texture2D
	return IC_MEAL_FALLBACK


## Mengembalikan tint warna netral karena tiap resep kini memiliki ikon khusus 24x24.
static func meal_icon_tint(_meal_id: StringName) -> Color:
	return Color.WHITE


## Mengembalikan true bila meal_id termasuk resep regional CookingDatabase.REGIONAL_MEALS.
static func is_regional_meal(meal_id: StringName) -> bool:
	for rm: Dictionary in CookingDatabase.REGIONAL_MEALS:
		if (rm.get("id", &"") as StringName) == meal_id:
			return true
	return false


## Memformat rincian pemulihan instan & buff perjalanan (termasuk bonus Dapur Rempah +15 HP & 1.5x durasi).
static func format_meal_effects(meal: Dictionary, has_kitchen: bool) -> String:
	if meal.is_empty():
		return ""
	var rec_parts: PackedStringArray = PackedStringArray()
	var hp_amt: int = int(meal.get("heal_hp", 0)) + (15 if has_kitchen else 0)
	var mp_amt: int = int(meal.get("restore_mp", 0))
	var sta_amt: float = float(meal.get("restore_stamina", 0.0))
	if hp_amt > 0:
		rec_parts.append("+%d HP" % hp_amt)
	if mp_amt > 0:
		rec_parts.append("+%d MP" % mp_amt)
	if has_kitchen or sta_amt >= 180.0:
		rec_parts.append("Stamina Penuh")
	elif sta_amt > 0.0:
		rec_parts.append("+%d Sta" % int(roundf(sta_amt)))

	var buff_parts: PackedStringArray = PackedStringArray()
	var atk_b: int = int(meal.get("attack_bonus", 0))
	var def_b: int = int(meal.get("defense_bonus", 0))
	var spd_m: float = float(meal.get("speed_mult", 1.0))
	var reg_m: float = float(meal.get("stamina_regen_mult", 1.0))
	var fish_m: float = float(meal.get("fish_focus_mult", 1.0))
	if atk_b > 0:
		buff_parts.append("+%d ATK" % atk_b)
	if def_b > 0:
		buff_parts.append("+%d DEF" % def_b)
	if spd_m > 1.001:
		buff_parts.append("+%d%% Lari" % roundi((spd_m - 1.0) * 100.0))
	if reg_m > 1.001:
		buff_parts.append("+%d%% Regen" % roundi((reg_m - 1.0) * 100.0))
	if fish_m > 1.001:
		buff_parts.append("Pancing %d%%" % roundi(fish_m * 100.0))
	if bool(meal.get("immune_freeze", false)):
		buff_parts.append("Kebal Beku")
	var dur_sec: float = float(meal.get("duration_sec", 180.0)) * (1.5 if has_kitchen else 1.0)
	buff_parts.append(CookingDatabase.format_timer(dur_sec))

	var line1: String = "Pulih: %s" % (" · ".join(rec_parts)) if not rec_parts.is_empty() else ""
	var line2: String = "Buff: %s" % (" · ".join(buff_parts))
	if line1.is_empty():
		return line2
	return "%s\n%s" % [line1, line2]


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
	if _close_btn != null and _close_btn.gui_input.is_connected(_on_focus_ctrl_gui_input):
		_close_btn.gui_input.disconnect(_on_focus_ctrl_gui_input)
	if _detail_cook_btn != null and _detail_cook_btn.pressed.is_connected(_cook_selected):
		_detail_cook_btn.pressed.disconnect(_cook_selected)
	if _detail_cook_btn != null and _detail_cook_btn.gui_input.is_connected(_on_focus_ctrl_gui_input):
		_detail_cook_btn.gui_input.disconnect(_on_focus_ctrl_gui_input)
	if _list_box != null and _list_box.sort_children.is_connected(_on_list_sorted):
		_list_box.sort_children.disconnect(_on_list_sorted)
	if _scroll_box != null and _scroll_box.sort_children.is_connected(_on_scroll_sorted):
		_scroll_box.sort_children.disconnect(_on_scroll_sorted)
	if EventsBus.ref != null and EventsBus.ref.cooking_requested.is_connected(_on_cooking_requested):
		EventsBus.ref.cooking_requested.disconnect(_on_cooking_requested)


func is_open() -> bool:
	return visible


func close_modal() -> void:
	_close()


func _ready() -> void:
	name = "CookingMenu"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_cache_compact_styles()
	_build_ui()
	if EventsBus.ref != null:
		EventsBus.ref.cooking_requested.connect(_on_cooking_requested)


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
	_card_style_normal = _make_compact_panel_sb("ParchmentPanel", 16.0, 11.0)
	_card_style_sel = _make_compact_panel_sb("SlotPanel", 16.0, 11.0)
	_banner_style = _make_compact_panel_sb("ParchmentPanel", 16.0, 11.0)


func _make_compact_panel_sb(variation: String, pad_x: float, pad_y: float) -> StyleBox:
	var base_sb: StyleBox = get_theme_stylebox("panel", variation)
	if base_sb == null:
		return null
	var dup_sb: StyleBox = base_sb.duplicate()
	dup_sb.content_margin_left = maxf(pad_x, 16.0)
	dup_sb.content_margin_right = maxf(pad_x - 2.0, 14.0)
	dup_sb.content_margin_top = maxf(pad_y, 11.0)
	dup_sb.content_margin_bottom = maxf(pad_y + 1.0, 12.0)
	return dup_sb


func _make_inset_detail_sb() -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.890, 0.845, 0.745, 0.72)
	sb.border_color = Color(0.490, 0.410, 0.340, 0.55)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(2)
	sb.corner_detail = 1
	sb.anti_aliasing = false
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 7.0
	sb.content_margin_bottom = 7.0
	return sb


func _apply_btn_styles(btn: Button) -> void:
	if btn == null or _compact_btn_styles.is_empty():
		return
	for st: String in _compact_btn_styles.keys():
		btn.add_theme_stylebox_override(st, _compact_btn_styles[st] as StyleBox)


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0.08, 0.06, 0.11, 0.56)
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center: CenterContainer = CenterContainer.new()
	center.name = "Center"
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_root_panel = Control.new()
	_root_panel.name = "Root"
	_root_panel.custom_minimum_size = Vector2(454.0, 254.0)
	_root_panel.size = Vector2(454.0, 254.0)
	_root_panel.pivot_offset = Vector2.ZERO
	_root_panel.pivot_offset_ratio = Vector2(0.5, 0.5)
	center.add_child(_root_panel)

	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.position = Vector2(0.0, 16.0)
	_panel.size = Vector2(454.0, 238.0)
	_panel.custom_minimum_size = Vector2(454.0, 238.0)
	_root_panel.add_child(_panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 4)
	_panel.add_child(vbox)

	# Banner buff aktif + bonus Dapur Rempah + bilah timer
	var buff_banner: PanelContainer = PanelContainer.new()
	buff_banner.name = "BuffBanner"
	buff_banner.theme_type_variation = &"ParchmentPanel"
	if _banner_style != null:
		buff_banner.add_theme_stylebox_override(&"panel", _banner_style)
	vbox.add_child(buff_banner)

	var banner_vb: VBoxContainer = VBoxContainer.new()
	banner_vb.add_theme_constant_override(&"separation", 2)
	buff_banner.add_child(banner_vb)

	_active_buff_label = Label.new()
	_active_buff_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_active_buff_label.max_lines_visible = 2
	_active_buff_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_active_buff_label.add_theme_color_override(&"font_color", COL_GOLD_INK)
	banner_vb.add_child(_active_buff_label)

	_buff_bar = HudGradientBar.new()
	_buff_bar.name = "BuffBar"
	_buff_bar.custom_minimum_size = Vector2(0.0, 4.0)
	_buff_bar.bg_color = Color(0.227, 0.180, 0.251, 0.94)
	_buff_bar.border_color = Color(0.137, 0.110, 0.102, 1.0)
	_buff_bar.fill_top = Color(0.84, 0.60, 0.20, 1.0)
	_buff_bar.fill_bottom = Color(0.62, 0.40, 0.11, 1.0)
	_buff_bar.highlight = Color(0.98, 0.84, 0.46, 1.0)
	_buff_bar.show_ghost = false
	_buff_bar.visible = false
	banner_vb.add_child(_buff_bar)

	var sub_div: GrimoireDottedRule = GrimoireDottedRule.new()
	sub_div.custom_minimum_size = Vector2(0.0, 4.0)
	sub_div.dot_seed = 31
	vbox.add_child(sub_div)

	var body_hb: HBoxContainer = HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override(&"separation", 6)
	vbox.add_child(body_hb)

	# Kolom Kiri: Daftar Resep Berikon
	_scroll_box = ScrollContainer.new()
	_scroll_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll_box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_box.sort_children.connect(_on_scroll_sorted)
	body_hb.add_child(_scroll_box)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override(&"separation", 3)
	_list_box.sort_children.connect(_on_list_sorted)
	_scroll_box.add_child(_list_box)

	# Kolom Kanan: Kartu Resep & Khasiat
	var d_card: GrimoireCard = GrimoireCard.new()
	d_card.ink_seed = 73
	d_card.set_card_padding(14.0, 10.0)
	_detail_card = d_card
	_detail_card.name = "DetailCard"
	_detail_card.custom_minimum_size = Vector2(174.0, 0.0)
	_detail_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_child(_detail_card)

	var det_vb: VBoxContainer = VBoxContainer.new()
	det_vb.add_theme_constant_override(&"separation", 3)
	_detail_card.add_child(det_vb)

	var det_hd: HBoxContainer = HBoxContainer.new()
	det_hd.add_theme_constant_override(&"separation", 5)
	det_vb.add_child(det_hd)

	var det_ic_frame: PanelContainer = PanelContainer.new()
	det_ic_frame.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	det_ic_frame.custom_minimum_size = Vector2(24.0, 24.0)
	det_ic_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	det_hd.add_child(det_ic_frame)

	_detail_icon = TextureRect.new()
	_detail_icon.custom_minimum_size = Vector2(24.0, 24.0)
	_detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	det_ic_frame.add_child(_detail_icon)

	var det_tcol: VBoxContainer = VBoxContainer.new()
	det_tcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det_tcol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	det_tcol.add_theme_constant_override(&"separation", 1)
	det_hd.add_child(det_tcol)

	_detail_name = Label.new()
	_detail_name.theme_type_variation = &"HeadLabel"
	_detail_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_name.max_lines_visible = 2
	_detail_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	det_tcol.add_child(_detail_name)

	_detail_buff_name = Label.new()
	_detail_buff_name.clip_text = true
	_detail_buff_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_detail_buff_name.add_theme_color_override(&"font_color", COL_GOLD_INK)
	det_tcol.add_child(_detail_buff_name)

	var det_div: GrimoireDottedRule = GrimoireDottedRule.new()
	det_div.custom_minimum_size = Vector2(0.0, 4.0)
	det_div.dot_seed = 73
	det_vb.add_child(det_div)

	_detail_scroll = ScrollContainer.new()
	_detail_scroll.name = "DetailScroll"
	_detail_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	det_vb.add_child(_detail_scroll)

	var det_body_margin: MarginContainer = MarginContainer.new()
	det_body_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det_body_margin.add_theme_constant_override(&"margin_right", 3)
	_detail_scroll.add_child(det_body_margin)

	var det_body_vb: VBoxContainer = VBoxContainer.new()
	det_body_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det_body_vb.add_theme_constant_override(&"separation", 3)
	det_body_margin.add_child(det_body_vb)

	var inset_sb: StyleBoxFlat = _make_inset_detail_sb()

	var eff_box: PanelContainer = PanelContainer.new()
	eff_box.add_theme_stylebox_override(&"panel", inset_sb)
	det_body_vb.add_child(eff_box)

	_detail_effects = Label.new()
	_detail_effects.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_effects.max_lines_visible = 5
	_detail_effects.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_detail_effects.add_theme_font_size_override(&"font_size", 8)
	_detail_effects.add_theme_color_override(&"font_color", COL_INK)
	_detail_effects.add_theme_constant_override(&"line_spacing", 0)
	eff_box.add_child(_detail_effects)

	var ing_box: PanelContainer = PanelContainer.new()
	ing_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ing_box.add_theme_stylebox_override(&"panel", inset_sb)
	det_body_vb.add_child(ing_box)

	_detail_ingredients_box = VBoxContainer.new()
	_detail_ingredients_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_ingredients_box.add_theme_constant_override(&"separation", 2)
	ing_box.add_child(_detail_ingredients_box)

	_detail_lore_box = PanelContainer.new()
	_detail_lore_box.name = "CulinaryLoreBox"
	_detail_lore_box.add_theme_stylebox_override(&"panel", inset_sb)
	det_body_vb.add_child(_detail_lore_box)

	var lore_vb: VBoxContainer = VBoxContainer.new()
	lore_vb.add_theme_constant_override(&"separation", 1)
	_detail_lore_box.add_child(lore_vb)

	_detail_origin = Label.new()
	_detail_origin.name = "MealOriginLabel"
	_detail_origin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_origin.add_theme_font_size_override(&"font_size", 8)
	_detail_origin.add_theme_constant_override(&"line_spacing", 0)
	_detail_origin.add_theme_color_override(&"font_color", COL_GOLD_INK)
	lore_vb.add_child(_detail_origin)

	_detail_flavor_note = Label.new()
	_detail_flavor_note.name = "MealFlavorNote"
	_detail_flavor_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_flavor_note.add_theme_font_size_override(&"font_size", 8)
	_detail_flavor_note.add_theme_constant_override(&"line_spacing", 0)
	_detail_flavor_note.add_theme_color_override(&"font_color", COL_MUTED)
	lore_vb.add_child(_detail_flavor_note)

	_detail_overwrite_label = Label.new()
	_detail_overwrite_label.name = "OverwriteBuffNote"
	_detail_overwrite_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_overwrite_label.clip_text = true
	_detail_overwrite_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_detail_overwrite_label.add_theme_color_override(&"font_color", COL_GOLD_INK)
	_detail_overwrite_label.text = "Mengganti buff aktif"
	_detail_overwrite_label.visible = false
	det_vb.add_child(_detail_overwrite_label)

	_detail_cook_btn = Button.new()
	_detail_cook_btn.custom_minimum_size = Vector2(0.0, 21.0)
	_detail_cook_btn.focus_mode = Control.FOCUS_ALL
	_detail_cook_btn.text = tr("ui_cook_action")
	_detail_cook_btn.clip_text = true
	_detail_cook_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_apply_btn_styles(_detail_cook_btn)
	_detail_cook_btn.pressed.connect(_cook_selected)
	_detail_cook_btn.gui_input.connect(_on_focus_ctrl_gui_input)
	det_vb.add_child(_detail_cook_btn)

	# TitlePlate menonjol di kiri-atas + CountPlate di kanan + segel lilin tutup
	var title_plate: PanelContainer = PanelContainer.new()
	title_plate.name = "TitlePlate"
	title_plate.theme_type_variation = &"PlankPanel"
	title_plate.position = Vector2(8.0, 0.0)
	title_plate.size = Vector2(228.0, 19.0)
	_root_panel.add_child(title_plate)

	_title_label = Label.new()
	_title_label.theme_type_variation = &"LightLabel"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.clip_text = true
	_title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title_label.text = tr("ui_cook_campfire_title")
	title_plate.add_child(_title_label)

	var count_plate: PanelContainer = PanelContainer.new()
	count_plate.name = "CountPlate"
	count_plate.theme_type_variation = &"PlankPanel"
	count_plate.position = Vector2(252.0, 0.0)
	count_plate.size = Vector2(178.0, 19.0)
	_root_panel.add_child(count_plate)

	_recipe_count_label = Label.new()
	_recipe_count_label.theme_type_variation = &"LightLabel"
	_recipe_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_recipe_count_label.clip_text = true
	_recipe_count_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_recipe_count_label.add_theme_color_override(&"font_color", COL_COUNT_GOLD)
	_recipe_count_label.text = "Resep 0/0 · Siap 0"
	count_plate.add_child(_recipe_count_label)

	var seal_btn: TextureButton = TextureButton.new()
	seal_btn.name = "CloseBtn"
	seal_btn.position = Vector2(436.0, 5.0)
	seal_btn.size = Vector2(20.0, 20.0)
	seal_btn.focus_mode = Control.FOCUS_ALL
	seal_btn.texture_normal = SEAL_CLOSE_TEX
	seal_btn.stretch_mode = TextureButton.STRETCH_KEEP_CENTERED
	seal_btn.tooltip_text = tr("ui_close")
	seal_btn.pressed.connect(_close)
	seal_btn.gui_input.connect(_on_focus_ctrl_gui_input)
	_root_panel.add_child(seal_btn)
	_close_btn = seal_btn
	_detail_cook_btn.focus_neighbor_right = _detail_cook_btn.get_path_to(seal_btn)
	seal_btn.focus_neighbor_left = seal_btn.get_path_to(_detail_cook_btn)
	_setup_close_button_feedback()
	GrimoireOrnaments.attach_panel_vines(_root_panel, _panel, true)


func _on_focus_ctrl_gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"ui_up"):
		get_viewport().set_input_as_handled()
		_move_selection(-1)
	elif event.is_action_pressed(&"ui_down"):
		get_viewport().set_input_as_handled()
		_move_selection(1)
	elif event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and (kev.keycode == KEY_PAGEUP or kev.keycode == KEY_PAGEDOWN):
			get_viewport().set_input_as_handled()
			_scroll_detail(-DETAIL_SCROLL_STEP if kev.keycode == KEY_PAGEUP else DETAIL_SCROLL_STEP)


func _scroll_detail(step: int) -> void:
	if _detail_scroll == null:
		return
	_detail_scroll.scroll_vertical = maxi(0, _detail_scroll.scroll_vertical + step)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
		return
	if event.is_action_pressed(&"ui_up"):
		get_viewport().set_input_as_handled()
		_move_selection(-1)
		return
	if event.is_action_pressed(&"ui_down"):
		get_viewport().set_input_as_handled()
		_move_selection(1)
		return
	if event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		_cook_selected()
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and (kev.keycode == KEY_PAGEUP or kev.keycode == KEY_PAGEDOWN):
			get_viewport().set_input_as_handled()
			_scroll_detail(-DETAIL_SCROLL_STEP if kev.keycode == KEY_PAGEUP else DETAIL_SCROLL_STEP)
			return
		if kev.pressed and not kev.echo:
			if kev.keycode == KEY_W:
				get_viewport().set_input_as_handled()
				_move_selection(-1)
			elif kev.keycode == KEY_S:
				get_viewport().set_input_as_handled()
				_move_selection(1)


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
		var sm: Node = ui_layer.get_node_or_null(^"StoryManager")
		if sm != null:
			var cm: CanvasItem = sm.get(&"_choice_modal") as CanvasItem
			if cm != null and cm.visible:
				return false
	return true


func _on_cooking_requested(station_title_key: String) -> void:
	if not _can_open_modal():
		return
	var title_txt: String = tr(station_title_key) if not station_title_key.is_empty() else ""
	if title_txt.is_empty() or (title_txt == station_title_key and not station_title_key.contains(" ")):
		title_txt = tr("ui_cook_campfire_title")
	_title_label.text = title_txt
	_selected_idx = 0
	visible = true
	HitStop.cancel()
	if get_tree() != null:
		get_tree().paused = true
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_ui_id(&"ui_click")
	_rebuild()
	_refresh_close_btn_visual()
	_focus_primary_control()
	_play_open_tween()


func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if _root_panel == null:
		return
	_root_panel.pivot_offset = Vector2.ZERO
	_root_panel.pivot_offset_ratio = Vector2(0.5, 0.5)
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		_root_panel.scale = Vector2.ONE
		_root_panel.modulate.a = 1.0
		return
	_root_panel.scale = Vector2(0.95, 0.95)
	_root_panel.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_ignore_time_scale(true)
	_open_tween.set_parallel(true)
	_open_tween.tween_property(_root_panel, "scale", Vector2.ONE, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(_root_panel, "modulate:a", 1.0, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _close() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if _root_panel != null:
		_root_panel.scale = Vector2.ONE
		_root_panel.modulate = Color.WHITE
	_refresh_close_btn_visual()
	if not visible:
		return
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_ui_id(&"ui_click")
	_list_layout_ready = false
	_pending_scroll = false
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
	var sz: Vector2 = _close_btn.size if (_close_btn.size.x > 0.0 and _close_btn.size.y > 0.0) else Vector2(20.0, 20.0)
	_close_btn.pivot_offset = sz * 0.5
	if _close_btn.button_pressed:
		_close_btn.modulate = Color(0.86, 0.82, 0.78, 1.0)
		_close_btn.scale = Vector2(0.92, 0.92)
	elif _close_btn.is_hovered() or _close_btn.has_focus():
		_close_btn.modulate = Color(1.14, 1.10, 1.04, 1.0)
		_close_btn.scale = Vector2(1.06, 1.06)
	else:
		_close_btn.modulate = Color.WHITE
		_close_btn.scale = Vector2.ONE


func _focus_primary_control() -> void:
	_sync_cook_focus()


func _sync_cook_focus() -> void:
	if not is_visible_in_tree():
		return
	var vp: Viewport = get_viewport()
	var cur_focus: Control = vp.gui_get_focus_owner() if vp != null else null
	var focus_inside: bool = cur_focus != null and (cur_focus == self or is_ancestor_of(cur_focus))
	if _detail_cook_btn != null and not _detail_cook_btn.disabled and _detail_cook_btn.focus_mode != Control.FOCUS_NONE:
		if cur_focus != _detail_cook_btn:
			_detail_cook_btn.grab_focus()
		return
	if _close_btn != null and _close_btn.focus_mode != Control.FOCUS_NONE:
		var focus_invalid: bool = (
			not focus_inside
			or not cur_focus.is_visible_in_tree()
			or cur_focus.focus_mode == Control.FOCUS_NONE
			or (cur_focus is BaseButton and (cur_focus as BaseButton).disabled)
		)
		if focus_invalid and cur_focus != _close_btn:
			_close_btn.grab_focus()


func _rebuild() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var has_kitchen: bool = gs.has_homestead_upgrade(&"kitchen")
	var has_active_buff: bool = gs.active_meal_id != &"" and gs.meal_buff_timer > 0.0
	var header_txt: String = ""
	if has_active_buff:
		var active_meal: Dictionary = CookingDatabase.get_meal(gs.active_meal_id)
		var bname: String = tr(str(active_meal.get("buff_name_key", "")))
		header_txt = "%s: %s (%s)" % [tr("ui_cook_active_buff"), bname, CookingDatabase.format_timer(gs.meal_buff_timer)]
		var max_dur: float = float(active_meal.get("duration_sec", 180.0)) * (1.5 if has_kitchen else 1.0)
		var ratio: float = clampf(gs.meal_buff_timer / maxf(1.0, max_dur), 0.0, 1.0)
		_buff_bar.visible = true
		_buff_bar.set_ratios(ratio, ratio)
	else:
		header_txt = tr("ui_cook_subtitle")
		_buff_bar.visible = false
		_buff_bar.set_ratios(0.0, 0.0)
	if has_kitchen:
		header_txt += " · Bonus Dapur Rempah: +50% durasi, +15 HP, Stamina penuh"
	_active_buff_label.text = header_txt

	_list_layout_ready = false
	if _scroll_box != null:
		_scroll_box.scroll_vertical = 0
	for ch: Node in _list_box.get_children():
		_list_box.remove_child(ch)
		ch.queue_free()
	_meal_entries.clear()

	var meals_to_show: Array[Dictionary] = CookingDatabase.unlocked_meals(gs.caught_fish_species, gs.flags)
	var ready_cnt: int = 0
	for meal: Dictionary in meals_to_show:
		var mid: StringName = meal["id"] as StringName
		var can_make: bool = CookingDatabase.can_cook(gs.inventory, meal)
		if can_make:
			ready_cnt += 1
		var idx: int = _meal_entries.size()
		var regional: bool = is_regional_meal(mid)

		var card: GrimoireCard = GrimoireCard.new()
		card.ink_seed = idx * 19 + 11
		card.set_card_padding(6.0, 4.0)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.gui_input.connect(func(ev: InputEvent) -> void: _on_row_card_input(ev, idx))
		_list_box.add_child(card)

		var hbox: HBoxContainer = HBoxContainer.new()
		hbox.add_theme_constant_override(&"separation", 5)
		card.add_child(hbox)

		hbox.add_child(GrimoireCard.make_floating_icon(meal_icon_for(mid), Vector2(24, 24), meal_icon_tint(mid)))

		var txt_col: VBoxContainer = VBoxContainer.new()
		txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		txt_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		txt_col.add_theme_constant_override(&"separation", 0)
		hbox.add_child(txt_col)

		var base_name: String = tr(str(meal["name_key"]))
		var title: Label = Label.new()
		title.theme_type_variation = &"HeadLabel"
		title.text = ("%s [Khas]" % base_name) if regional else base_name
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title.max_lines_visible = 2
		title.add_theme_constant_override(&"line_spacing", 0)
		title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		txt_col.add_child(title)

		var need: Dictionary = meal.get("ingredients", {}) as Dictionary
		var status_lbl: Label = Label.new()
		if need.is_empty():
			status_lbl.text = "Gratis"
			status_lbl.add_theme_color_override(&"font_color", COL_GAIN)
		elif can_make:
			status_lbl.text = "Siap Masak"
			status_lbl.add_theme_color_override(&"font_color", COL_GAIN)
		else:
			status_lbl.text = "Bahan Kurang"
			status_lbl.add_theme_color_override(&"font_color", COL_LOSS)
		status_lbl.clip_text = true
		status_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		txt_col.add_child(status_lbl)

		var btn: Button = Button.new()
		btn.text = tr("ui_cook_action")
		btn.disabled = not can_make
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(46.0, 20.0)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_apply_btn_styles(btn)
		btn.mouse_entered.connect(func() -> void: _select_meal(idx, false))
		btn.pressed.connect(func() -> void:
			_select_meal(idx, false)
			_cook_meal(mid)
		)
		hbox.add_child(btn)

		_meal_entries.append({
			"id": mid,
			"meal": meal,
			"can_make": can_make,
			"card": card,
		})

	var total_meals: int = CookingDatabase.all_meals().size()
	_recipe_count_label.text = "Resep %d/%d · Siap %d" % [meals_to_show.size(), total_meals, ready_cnt]

	if _meal_entries.is_empty():
		_detail_cook_btn.disabled = true
	else:
		_selected_idx = clampi(_selected_idx, 0, _meal_entries.size() - 1)
		_select_meal(_selected_idx, false)


func _on_row_card_input(event: InputEvent, idx: int) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_select_meal(idx, true)
			accept_event()
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_select_meal(idx, true)
			accept_event()


func _select_meal(idx: int, play_sfx: bool = false) -> void:
	if _meal_entries.is_empty():
		return
	var clamped: int = clampi(idx, 0, _meal_entries.size() - 1)
	if play_sfx and clamped != _selected_idx and AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_ui_id(&"ui_click")
	_selected_idx = clamped

	for i: int in _meal_entries.size():
		var card: PanelContainer = _meal_entries[i].get("card", null) as PanelContainer
		if card == null or not is_instance_valid(card):
			continue
		var is_sel: bool = i == _selected_idx
		if card is GrimoireCard:
			(card as GrimoireCard).set_highlighted(is_sel)
		else:
			card.theme_type_variation = &"SlotPanel" if is_sel else &"ParchmentPanel"
			var sb: StyleBox = _card_style_sel if is_sel else _card_style_normal
			if sb != null:
				card.add_theme_stylebox_override(&"panel", sb)

	var gs: GameStateStore = GameStateStore.ref
	var has_kitchen: bool = gs != null and gs.has_homestead_upgrade(&"kitchen")
	var rec: Dictionary = _meal_entries[_selected_idx]
	var mid: StringName = rec["id"] as StringName
	var meal: Dictionary = rec["meal"] as Dictionary
	var can_make: bool = bool(rec["can_make"])

	_detail_icon.texture = meal_icon_for(mid)
	_detail_icon.modulate = meal_icon_tint(mid)
	_detail_name.text = tr(str(meal.get("name_key", "")))
	var reg_tag: String = " · Khas" if is_regional_meal(mid) else ""
	_detail_buff_name.text = "%s%s" % [tr(str(meal.get("buff_name_key", ""))), reg_tag]
	_detail_effects.text = format_meal_effects(meal, has_kitchen)

	var origin_txt: String = CookingDatabase.origin_for(meal)
	var flavor_txt: String = CookingDatabase.flavor_note_for(meal)
	if _detail_origin != null:
		_detail_origin.visible = not origin_txt.is_empty()
		_detail_origin.text = "Asal: %s" % origin_txt
	if _detail_flavor_note != null:
		_detail_flavor_note.visible = not flavor_txt.is_empty()
		_detail_flavor_note.text = flavor_txt
	if _detail_lore_box != null:
		_detail_lore_box.visible = (not origin_txt.is_empty()) or (not flavor_txt.is_empty())
	if _detail_scroll != null:
		_detail_scroll.scroll_vertical = 0

	for ch: Node in _detail_ingredients_box.get_children():
		_detail_ingredients_box.remove_child(ch)
		ch.queue_free()

	var need: Dictionary = meal.get("ingredients", {}) as Dictionary
	if need.is_empty():
		var free_lbl: Label = Label.new()
		free_lbl.text = "Gratis · Selalu tersedia"
		free_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		free_lbl.add_theme_color_override(&"font_color", COL_GAIN)
		_detail_ingredients_box.add_child(free_lbl)
	else:
		var inv: Dictionary = gs.inventory if gs != null else {}
		for k: Variant in need.keys():
			var iid: StringName = StringName(str(k))
			var req: int = int(need[k])
			var have: int = InventoryLogic.count_item(inv, iid)
			var ok_ing: bool = have >= req

			var ing_row: HBoxContainer = HBoxContainer.new()
			ing_row.add_theme_constant_override(&"separation", 4)
			var ing_ic: TextureRect = TextureRect.new()
			ing_ic.custom_minimum_size = Vector2(16.0, 16.0)
			ing_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ing_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ing_ic.texture = InventoryMenu.icon_for(iid)
			ing_row.add_child(ing_ic)

			var ing_lbl: Label = Label.new()
			ing_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ing_lbl.text = "%s %d/%d" % [ItemDatabase.display_name(iid), have, req]
			ing_lbl.clip_text = true
			ing_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			ing_lbl.add_theme_color_override(&"font_color", COL_GAIN if ok_ing else COL_LOSS)
			ing_row.add_child(ing_lbl)
			_detail_ingredients_box.add_child(ing_row)

		if not can_make:
			var miss_hint: String = ItemDatabase.missing_ingredients_hint(inv, need, 2)
			if not miss_hint.is_empty():
				var hint_lbl: Label = Label.new()
				hint_lbl.name = "MissingIngredientHint"
				hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				hint_lbl.add_theme_font_size_override(&"font_size", 8)
				hint_lbl.add_theme_constant_override(&"line_spacing", 0)
				hint_lbl.add_theme_color_override(&"font_color", COL_GOLD_INK)
				hint_lbl.text = miss_hint
				_detail_ingredients_box.add_child(hint_lbl)

	var has_active_buff: bool = gs != null and gs.active_meal_id != &"" and gs.meal_buff_timer > 0.0
	if _detail_overwrite_label != null:
		_detail_overwrite_label.visible = has_active_buff and can_make
		if _detail_overwrite_label.visible:
			_detail_overwrite_label.text = "Mengganti buff aktif"
	_detail_cook_btn.text = "Masak Sekarang" if can_make else "Bahan Kurang"
	_detail_cook_btn.disabled = not can_make

	var sel_card: PanelContainer = rec.get("card", null) as PanelContainer
	if _scroll_box != null and sel_card != null and is_instance_valid(sel_card) and sel_card.is_inside_tree():
		if _can_scroll_to_card(sel_card):
			_pending_scroll = false
			_scroll_to_card(sel_card)
		else:
			_pending_scroll = true
	_sync_cook_focus()


func _can_scroll_to_card(sel_card: PanelContainer) -> bool:
	if not _list_layout_ready:
		return false
	if _scroll_box == null or _list_box == null or sel_card == null or not is_instance_valid(sel_card):
		return false
	if sel_card.size.y <= 0.0 or _scroll_box.size.y <= 0.0:
		return false
	if _selected_idx > 0 and sel_card.position.y <= 0.0:
		return false
	var vbar: VScrollBar = _scroll_box.get_v_scroll_bar()
	if vbar == null:
		return false
	return vbar.max_value >= _list_box.get_combined_minimum_size().y - 1.0


func _scroll_to_card(sel_card: PanelContainer) -> void:
	if _scroll_box == null or sel_card == null or not is_instance_valid(sel_card) or not sel_card.is_inside_tree():
		return
	var view_h: float = _scroll_box.size.y
	if view_h <= 0.0 or sel_card.size.y <= 0.0:
		return
	var top_y: float = sel_card.position.y
	var bot_y: float = top_y + sel_card.size.y
	var cur_y: float = float(_scroll_box.scroll_vertical)
	if top_y < cur_y:
		_scroll_box.scroll_vertical = int(floorf(top_y))
	elif bot_y > cur_y + view_h:
		_scroll_box.scroll_vertical = int(ceilf(bot_y - view_h))


func _on_list_sorted() -> void:
	_list_layout_ready = true
	if _pending_scroll:
		call_deferred(&"_flush_pending_scroll")


func _on_scroll_sorted() -> void:
	if _pending_scroll and _list_layout_ready:
		call_deferred(&"_flush_pending_scroll")


func _flush_pending_scroll() -> void:
	if not _pending_scroll or not visible or _scroll_box == null:
		_pending_scroll = false
		return
	if _selected_idx < 0 or _selected_idx >= _meal_entries.size():
		_pending_scroll = false
		return
	var sel_card: PanelContainer = _meal_entries[_selected_idx].get("card", null) as PanelContainer
	if sel_card == null or not is_instance_valid(sel_card) or not sel_card.is_inside_tree():
		_pending_scroll = false
		return
	if not _can_scroll_to_card(sel_card):
		return
	_pending_scroll = false
	_scroll_to_card(sel_card)


func _move_selection(delta: int) -> void:
	if _meal_entries.is_empty():
		return
	var next_idx: int = clampi(_selected_idx + delta, 0, _meal_entries.size() - 1)
	if next_idx != _selected_idx:
		_select_meal(next_idx, true)


func _cook_selected() -> void:
	if _meal_entries.is_empty() or _selected_idx < 0 or _selected_idx >= _meal_entries.size():
		return
	var rec: Dictionary = _meal_entries[_selected_idx]
	if not bool(rec.get("can_make", false)):
		return
	_cook_meal(rec["id"] as StringName)


func _cook_meal(meal_id: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var meal: Dictionary = CookingDatabase.get_meal(meal_id)
	if meal.is_empty() or not CookingDatabase.consume_ingredients(gs.inventory, meal):
		return
	gs.apply_meal_buff(meal_id)
	var player: Player = SceneService.ref.get_current_player() as Player if SceneService.ref != null else null
	if player != null:
		player.activities.start(player, "kerja2_masak", false, 1.3)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"cook_sizzle")
	if EventsBus.ref != null:
		var mname: String = tr(str(meal["name_key"]))
		var bname: String = tr(str(meal["buff_name_key"]))
		EventsBus.ref.notification_requested.emit(tr("msg_meal_cooked") % [mname, bname])
	_close()

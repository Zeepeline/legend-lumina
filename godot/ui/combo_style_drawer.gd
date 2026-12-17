class_name ComboStyleDrawer
extends PanelContainer
## Kartu grimoire perkamen ringkas di HUD untuk ganti cepat Basic Atk & Ulti + pratinjau animasi live.
## Selaras penuh dengan gaya Storybook Grimoire native (480x270 Nearest).

const DRAWER_POS: Vector2 = Vector2(8.0, 74.0)
const DRAWER_SIZE: Vector2 = Vector2(308.0, 190.0)
const OPEN_TWEEN_DUR: float = 0.13
const PREVIEW_SIZE: Vector2 = Vector2(106.0, 82.0)
const PREVIEW_SIZE_RANGED: Vector2 = Vector2(106.0, 62.0)
const MEDAL_SIZE: Vector2 = Vector2(26.0, 26.0)

const STAR4_TEX: Texture2D = preload("res://assets/art/ui/grimoire_star4.png")
const CLOSE_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_close.png")
const COL_INK: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_MUTED: Color = Color(0.353, 0.302, 0.361, 1.0)
const COL_TEAL_INK: Color = Color(0.122, 0.365, 0.388, 1.0)
const COL_GOLD_INK: Color = Color(0.545, 0.355, 0.105, 1.0)

const StyleTab = ComboDatabase.StyleTab
var _show_basics: bool = true
var _full_combo_preview: bool = false
var _hovered_id: StringName = &""

var _sb_slot: StorybookStyleBox = null
var _sb_slot_hover: StorybookStyleBox = null
var _sb_slot_active: StorybookStyleBox = null

var _tab_basic: Button = null
var _tab_finisher: Button = null
var _ranged_banner: PanelContainer = null
var _ranged_label: Label = null
var _grid_scroll: ScrollContainer = null
var _grid_box: GridContainer = null
var _pair_label: Label = null
var _stage_wrap: Control = null
var _preview: ComboMovePreview = null
var _btn_full: Button = null
var _btn_speed: Button = null
var _btn_dir: Button = null
var _name_label: Label = null
var _meta_label: Label = null
var _desc_label: Label = null
var _open_tween: Tween = null


func _ready() -> void:
	name = "ComboStyleDrawer"
	theme_type_variation = &"ParchmentPanel"
	visible = false
	position = DRAWER_POS
	custom_minimum_size = DRAWER_SIZE
	size = DRAWER_SIZE
	pivot_offset = Vector2.ZERO
	pivot_offset_ratio = Vector2(0.5, 0.5)
	_init_slot_styles()
	_build_ui()
	if EventsBus.ref != null:
		EventsBus.ref.combo_chain_changed.connect(_on_combo_changed)
		if not EventsBus.ref.inventory_changed.is_connected(_on_inventory_changed):
			EventsBus.ref.inventory_changed.connect(_on_inventory_changed)


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null
	if EventsBus.ref != null:
		if EventsBus.ref.combo_chain_changed.is_connected(_on_combo_changed):
			EventsBus.ref.combo_chain_changed.disconnect(_on_combo_changed)
		if EventsBus.ref.inventory_changed.is_connected(_on_inventory_changed):
			EventsBus.ref.inventory_changed.disconnect(_on_inventory_changed)


func _init_slot_styles() -> void:
	_sb_slot = StorybookStyleBox.create(&"slot", 81)
	_sb_slot.draw_shadow = false

	_sb_slot_hover = StorybookStyleBox.create(&"slot_sel", 82)
	_sb_slot_hover.draw_shadow = false

	_sb_slot_active = StorybookStyleBox.create(&"slot_sel", 83)
	_sb_slot_active.draw_shadow = false


## Nama kelas senjata untuk gaya ragam_* dan pamungkasnya; "" untuk gaya tanpa senjata khusus.
static func weapon_tag(id: StringName) -> String:
	if not String(id).begins_with("ragam_"):
		return ""
	return String(TranslationServer.translate("hud_style_wpn_" + String(id).get_slice("_", 1)))


func toggle_drawer() -> void:
	if visible:
		close_drawer()
	else:
		open_drawer()


func open_drawer() -> void:
	HitStop.cancel()
	pivot_offset = Vector2.ZERO
	pivot_offset_ratio = Vector2(0.5, 0.5)
	if visible:
		return
	visible = true
	_hovered_id = &""
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_refresh_ranged_banner()
	_rebuild_grid()
	_sync_preview()
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null
	if not is_inside_tree() or DisplayServer.get_name() == "headless":
		scale = Vector2.ONE
		modulate.a = 1.0
	else:
		scale = Vector2(0.96, 0.96)
		modulate.a = 0.0
		_open_tween = create_tween()
		_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_open_tween.set_ignore_time_scale(true)
		_open_tween.set_parallel(true)
		_open_tween.tween_property(self, "scale", Vector2.ONE, OPEN_TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_open_tween.tween_property(self, "modulate:a", 1.0, OPEN_TWEEN_DUR).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func close_drawer() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null
	scale = Vector2.ONE
	modulate.a = 1.0
	if not visible:
		return
	visible = false
	_hovered_id = &""
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")


func _on_combo_changed() -> void:
	if visible:
		_refresh_ranged_banner()
		_rebuild_grid()
		_sync_preview()


func _on_inventory_changed() -> void:
	_refresh_ranged_banner()
	if visible:
		_sync_preview()


func _refresh_ranged_banner() -> void:
	if _ranged_banner == null or _ranged_label == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var wtype: String = ""
	if gs != null and gs.equipped_weapon_id != &"":
		var wpn: WeaponData = ItemDatabase.get_weapon(gs.equipped_weapon_id)
		if wpn != null:
			wtype = wpn.weapon_type
	var is_ranged: bool = wtype == "bow" or wtype == "staff"
	_ranged_banner.visible = is_ranged
	if is_ranged:
		var kind_lbl: String = "Busur" if wtype == "bow" else "Tongkat"
		_ranged_label.text = "%s: tembakan 3-hit kipas & tahan Serang untuk jurus kelas. Gaya kombo di bawah berlaku untuk senjata jarak dekat." % kind_lbl
	if _stage_wrap != null:
		_stage_wrap.custom_minimum_size = PREVIEW_SIZE_RANGED if is_ranged else PREVIEW_SIZE
	if _desc_label != null:
		_desc_label.custom_minimum_size.y = 33.0 if is_ranged else 39.0
	size = DRAWER_SIZE


func _build_ui() -> void:
	var pad := MarginContainer.new()
	pad.add_theme_constant_override(&"margin_left", 2)
	pad.add_theme_constant_override(&"margin_right", 2)
	pad.add_theme_constant_override(&"margin_top", 2)
	pad.add_theme_constant_override(&"margin_bottom", 2)
	add_child(pad)

	var root := VBoxContainer.new()
	root.add_theme_constant_override(&"separation", 3)
	pad.add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override(&"separation", 3)
	root.add_child(header)

	_tab_basic = _make_tab_btn(tr("hud_style_basic_tab"))
	_tab_basic.pressed.connect(func() -> void: _switch_tab(true))
	header.add_child(_tab_basic)

	_tab_finisher = _make_tab_btn(tr("hud_style_finisher_tab"))
	_tab_finisher.pressed.connect(func() -> void: _switch_tab(false))
	header.add_child(_tab_finisher)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	var overlay_ctrls := HBoxContainer.new()
	overlay_ctrls.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	overlay_ctrls.add_theme_constant_override(&"separation", 2)
	header.add_child(overlay_ctrls)

	_btn_full = _make_pill_btn("4H")
	_btn_full.tooltip_text = "Putar 4-Hit penuh"
	_btn_full.pressed.connect(_toggle_full_preview)
	overlay_ctrls.add_child(_btn_full)

	_btn_speed = _make_pill_btn("1x")
	_btn_speed.tooltip_text = "Kecepatan pratinjau"
	_btn_speed.pressed.connect(_toggle_speed)
	overlay_ctrls.add_child(_btn_speed)

	_btn_dir = _make_pill_btn("TG")
	_btn_dir.tooltip_text = "Putar arah hadap"
	_btn_dir.pressed.connect(_cycle_dir)
	overlay_ctrls.add_child(_btn_dir)

	var key_lbl := Label.new()
	key_lbl.text = "[G]"
	key_lbl.add_theme_color_override(&"font_color", COL_MUTED)
	header.add_child(key_lbl)

	var close_btn := TextureButton.new()
	close_btn.texture_normal = CLOSE_TEX
	close_btn.ignore_texture_size = true
	close_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.custom_minimum_size = Vector2(14.0, 14.0)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_drawer)
	header.add_child(close_btn)

	var divider := GrimoireDottedRule.new()
	divider.custom_minimum_size = Vector2(0.0, 4.0)
	divider.dot_seed = 91
	root.add_child(divider)

	_ranged_banner = PanelContainer.new()
	_ranged_banner.name = "RangedInfoBanner"
	_ranged_banner.visible = false
	_ranged_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var banner_sb := StyleBoxFlat.new()
	banner_sb.bg_color = Color(0.92, 0.86, 0.74, 0.92)
	banner_sb.border_color = Color(0.545, 0.355, 0.105, 0.65)
	banner_sb.set_border_width_all(1)
	banner_sb.set_corner_radius_all(2)
	banner_sb.content_margin_left = 5.0
	banner_sb.content_margin_right = 5.0
	banner_sb.content_margin_top = 2.0
	banner_sb.content_margin_bottom = 2.0
	_ranged_banner.add_theme_stylebox_override(&"panel", banner_sb)
	root.add_child(_ranged_banner)

	_ranged_label = Label.new()
	_ranged_label.name = "RangedInfoLabel"
	_ranged_label.add_theme_color_override(&"font_color", COL_TEAL_INK)
	_ranged_label.add_theme_font_size_override(&"font_size", 7)
	_ranged_label.add_theme_constant_override(&"line_spacing", 0)
	_ranged_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ranged_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ranged_banner.add_child(_ranged_label)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override(&"separation", 6)
	root.add_child(body)

	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(128.0, 0.0)
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override(&"separation", 4)
	body.add_child(left_col)

	_grid_scroll = ScrollContainer.new()
	_grid_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_grid_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_col.add_child(_grid_scroll)

	_grid_box = GridContainer.new()
	_grid_box.columns = 4
	_grid_box.add_theme_constant_override(&"h_separation", 4)
	_grid_box.add_theme_constant_override(&"v_separation", 4)
	_grid_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid_scroll.add_child(_grid_box)

	_pair_label = Label.new()
	_pair_label.add_theme_color_override(&"font_color", COL_GOLD_INK)
	_pair_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left_col.add_child(_pair_label)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override(&"separation", 2)
	body.add_child(right_col)

	_stage_wrap = Control.new()
	_stage_wrap.custom_minimum_size = PREVIEW_SIZE
	_stage_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_child(_stage_wrap)

	_preview = ComboMovePreview.new()
	_preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage_wrap.add_child(_preview)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override(&"separation", 3)
	right_col.add_child(title_row)

	_name_label = Label.new()
	_name_label.theme_type_variation = &"HeadLabel"
	_name_label.add_theme_color_override(&"font_color", COL_INK)
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_row.add_child(_name_label)

	_meta_label = Label.new()
	_meta_label.add_theme_color_override(&"font_color", COL_TEAL_INK)
	title_row.add_child(_meta_label)

	_desc_label = Label.new()
	_desc_label.add_theme_color_override(&"font_color", COL_MUTED)
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.max_lines_visible = 3
	# Tiga baris 13 px. Spasi bawaan memotong baris ketiga.
	_desc_label.add_theme_constant_override(&"line_spacing", 0)
	_desc_label.custom_minimum_size.y = 39.0
	_desc_label.clip_text = true
	right_col.add_child(_desc_label)
	_refresh_ranged_banner()


func _make_tab_btn(label: String) -> Button:
	var b := Button.new()
	b.text = label
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0.0, 16.0)
	return b


func _make_pill_btn(label: String) -> Button:
	var b := Button.new()
	b.text = label
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(22.0, 16.0)
	b.add_theme_color_override(&"font_color", Color(0.95, 0.90, 0.78, 0.95))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.12, 0.18, 0.88)
	sb.border_color = Color(0.84, 0.74, 0.56, 0.65)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(2)
	sb.content_margin_left = 6.0
	sb.content_margin_right = 6.0
	sb.content_margin_top = 2.0
	sb.content_margin_bottom = 4.0
	b.add_theme_stylebox_override(&"normal", sb)
	b.add_theme_stylebox_override(&"hover", sb)
	b.add_theme_stylebox_override(&"pressed", sb)
	return b


func _switch_tab(basic: bool) -> void:
	if _show_basics == basic:
		return
	_show_basics = basic
	_hovered_id = &""
	if _grid_scroll != null:
		_grid_scroll.scroll_vertical = 0
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_rebuild_grid()
	_sync_preview()


func _select_style(id: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if _show_basics:
		gs.select_basic_style(id)
	else:
		gs.select_finisher(id)
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_hovered_id = &""
	_rebuild_grid()
	_sync_preview()


func _toggle_full_preview() -> void:
	_full_combo_preview = not _full_combo_preview
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_sync_preview()


func _toggle_speed() -> void:
	if _preview == null:
		return
	var spd: float = _preview.toggle_speed()
	_btn_speed.text = ".5x" if spd < 0.75 else "1x"


func _cycle_dir() -> void:
	if _preview == null:
		return
	_preview.cycle_direction()
	_btn_dir.text = _preview.direction_label()


func _rebuild_grid() -> void:
	if _grid_box == null:
		return
	_tab_basic.theme_type_variation = &"TabOn" if _show_basics else &"TabOff"
	_tab_finisher.theme_type_variation = &"TabOn" if not _show_basics else &"TabOff"
	_grid_box.columns = 4

	for ch: Node in _grid_box.get_children():
		_grid_box.remove_child(ch)
		ch.queue_free()

	var gs: GameStateStore = GameStateStore.ref
	var active_basic: StringName = gs.basic_style_id if gs != null else ComboDatabase.DEFAULT_BASIC
	var active_fin: StringName = gs.finisher_id if gs != null else ComboDatabase.DEFAULT_FINISHER
	var selected: StringName = active_basic if _show_basics else active_fin
	var styles: Array[StringName] = ComboDatabase.BASIC_STYLES if _show_basics else ComboDatabase.FINISHERS

	for id: StringName in styles:
		var is_active: bool = id == selected
		var name_key: String = ("base_" if _show_basics else "combo_") + String(id)
		var icon_tab: ComboDatabase.StyleTab = ComboDatabase.basic_tab(id) if _show_basics else StyleTab.FINISHER
		var btn := Button.new()
		btn.name = "QuickStyle_" + String(id)
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = MEDAL_SIZE
		var weapon: String = weapon_tag(id)
		btn.tooltip_text = tr(name_key) if weapon.is_empty() else "%s · %s" % [tr(name_key), weapon]
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.expand_icon = true
		var base_sb: StyleBox = _sb_slot_active if is_active else _sb_slot
		btn.add_theme_stylebox_override(&"normal", base_sb)
		btn.add_theme_stylebox_override(&"hover", _sb_slot_active if is_active else _sb_slot_hover)
		btn.add_theme_stylebox_override(&"pressed", _sb_slot_active)
		btn.icon = ComboDatabase.style_icon(id, icon_tab)

		if not _show_basics and ComboDatabase.area_radius(id) > 0.0:
			var star := TextureRect.new()
			star.texture = STAR4_TEX
			star.mouse_filter = Control.MOUSE_FILTER_IGNORE
			star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			star.position = Vector2(MEDAL_SIZE.x - 8.0, 1.0)
			star.size = Vector2(7.0, 7.0)
			btn.add_child(star)

		btn.pressed.connect(_select_style.bind(id))
		btn.mouse_entered.connect(_on_item_hover.bind(id))
		btn.mouse_exited.connect(_on_item_unhover.bind(id))
		_grid_box.add_child(btn)

	if _pair_label != null:
		_pair_label.text = "%s + %s" % [tr("base_" + String(active_basic)), tr("combo_" + String(active_fin))]


func _on_item_hover(id: StringName) -> void:
	_hovered_id = id
	_sync_preview()


func _on_item_unhover(id: StringName) -> void:
	if _hovered_id == id:
		_hovered_id = &""
		_sync_preview()


func _sync_preview() -> void:
	if _preview == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var active_basic: StringName = gs.basic_style_id if gs != null else ComboDatabase.DEFAULT_BASIC
	var active_fin: StringName = gs.finisher_id if gs != null else ComboDatabase.DEFAULT_FINISHER

	var prev_basic: StringName = _hovered_id if (_show_basics and _hovered_id != &"") else active_basic
	var prev_fin: StringName = _hovered_id if ((not _show_basics) and _hovered_id != &"") else active_fin
	var mode: StringName = &"full" if _full_combo_preview else (&"basic" if _show_basics else &"finisher")
	_preview.set_preview(prev_basic, prev_fin, mode)

	_btn_full.add_theme_color_override(&"font_color", Color(0.56, 0.96, 0.86, 1.0) if _full_combo_preview else Color(0.95, 0.90, 0.78, 0.85))
	_btn_dir.text = _preview.direction_label()

	var focus_id: StringName = prev_basic if _show_basics else prev_fin
	var name_key: String = ("base_" if _show_basics else "combo_") + String(focus_id)
	var desc_key: String = (name_key + "_desc") if _show_basics else ("finisher_" + String(focus_id))
	_name_label.text = tr(name_key)
	if _show_basics:
		_meta_label.text = tr("base_step_count") % ComboDatabase.FINISHER_SLOT
	else:
		var rad: int = int(ComboDatabase.area_radius(focus_id))
		_meta_label.text = ("AoE %dpx" % rad) if rad > 0 else tr("hud_style_direct_short")
	var weapon: String = weapon_tag(focus_id)
	_desc_label.text = tr(desc_key) if weapon.is_empty() else "%s · %s" % [weapon, tr(desc_key)]

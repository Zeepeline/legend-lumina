class_name InventoryMenu
extends Control

const Wardrobe = preload("res://ui/wardrobe.gd")
var _wardrobe: Wardrobe

const GRID_SLOTS: int = 36
const GRID_COLS: int = 9
const SLOT_SIZE: Vector2 = Vector2(26, 26)
const DOUBLE_TAP_MS: int = 400
const TWEEN_DUR: float = 0.14
const MODAL_OPEN_SCALE: Vector2 = Vector2(0.95, 0.95)
const BACKDROP_COLOR: Color = Color(0.08, 0.06, 0.11, 0.56)
const TAB_ORDER: Array[String] = ["items", "weapons", "armors", "charms"]
const TRADE_HINT_REGIONS: Array[StringName] = [
	&"kpasar",
	&"ibu_kota",
	&"village",
	&"desa_pertanian",
	&"desa_rempah",
	&"desa_ternak",
	&"desa_pesisir",
	&"snow",
	&"kbawah",
	&"kgate",
	&"kakademi",
	&"kpermukiman",
	&"meadow",
	&"road",
]

const MC_PIXEL_SKIN: String = "hero_arka_v7"
const HERO_TEX_MC2: Texture2D = preload("res://assets/rig/hero_arka_v7/sheet.png")
const HERO_TEX_SLAVE: Texture2D = HERO_TEX_MC2

const COL_INK: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_MUTED: Color = Color(0.353, 0.302, 0.361, 1.0)
const COL_GAIN: Color = Color(0.122, 0.302, 0.361, 1.0)
const COL_LOSS: Color = Color(0.686, 0.212, 0.184, 1.0)
const COL_EQ_BADGE: Color = Color(0.949, 0.792, 0.455, 1.0)
const COL_FORGE_BADGE: Color = Color(1.000, 0.651, 0.431, 1.0)
const COL_QTY_LIGHT: Color = Color(0.969, 0.933, 0.847, 1.0)
const COL_BADGE_SHADOW: Color = Color(0.078, 0.051, 0.067, 0.92)
const COL_STAT_BTN_NORMAL: Color = Color(0.169, 0.129, 0.157, 1.0)      # #2b2128
const COL_STAT_BTN_HOVER: Color = Color(0.231, 0.176, 0.212, 1.0)       # #3b2d36
const COL_STAT_BTN_PRESSED: Color = Color(0.129, 0.098, 0.122, 1.0)     # #21191f
const COL_STAT_BTN_DISABLED: Color = Color(0.169, 0.129, 0.157, 0.72)
const COL_STAT_BTN_TEXT: Color = Color(0.969, 0.933, 0.847, 1.0)        # #f7eed8
const COL_STAT_BTN_TEXT_HOVER: Color = Color(1.000, 0.969, 0.886, 1.0)
const COL_STAT_BTN_TEXT_PRESSED: Color = Color(0.949, 0.792, 0.455, 1.0)
const COL_STAT_BTN_TEXT_DISABLED: Color = Color(0.720, 0.670, 0.640, 0.75)

static var _icon_cache: Dictionary = {}

@onready var backdrop: ColorRect = get_node_or_null("Backdrop") as ColorRect
@onready var root_panel: Control = %Root
@onready var left_panel: PanelContainer = %Left
@onready var left_vbox: VBoxContainer = %VBox
@onready var title_label: Label = %TitleLabel
@onready var close_btn: TextureButton = %CloseBtn
@onready var tab_items: Button = %TabItems
@onready var tab_weapons: Button = %TabWeapons
@onready var tab_armors: Button = %TabArmors
@onready var _tab_charms: Button = %TabCharms
@onready var figure_tex: TextureRect = %Figure
@onready var player_name_lbl: Label = %PlayerNameLabel
@onready var gold_label: Label = %GoldLabel
@onready var archetype_label: Label = %ArchetypeLabel
@onready var weapon_icon: TextureRect = %WeaponIcon
@onready var weapon_name: Label = %WeaponName
@onready var armor_icon: TextureRect = %ArmorIcon
@onready var armor_name: Label = %ArmorName
@onready var _charm_icon: TextureRect = %CharmIcon
@onready var _charm_name_lbl: Label = %CharmName
@onready var stats_grid: GridContainer = %StatsGrid
@onready var stat_divider: Control = %StatDivider
@onready var stat_pts_label: Label = %StatPtsLabel
@onready var stat_upgrade_box: HBoxContainer = %StatUpgradeBox
@onready var count_label: Label = %CountLabel
@onready var hint_label: Label = %HintLabel
@onready var _hint_glyph_row: HBoxContainer = get_node_or_null("%HintGlyphRow") as HBoxContainer
@onready var grid: GridContainer = %Grid
@onready var detail_icon: TextureRect = %DetailIcon
@onready var detail_name: Label = %DetailName
@onready var detail_kind: Label = %DetailKind
@onready var action_btn: Button = %ActionBtn
@onready var delta_label: Label = %DeltaLabel
@onready var detail_desc: Label = %DetailDesc

var _tab: String = "items"
var _selected: int = 0
var _entries: Array[Dictionary] = []
var _slot_btns: Array[Button] = []
var _slot_eq_badges: Array[Label] = []
var _slot_qty_labels: Array[Label] = []
var _stat_val_labels: Dictionary = {}
var _upgrade_btns: Dictionary = {}
var _fig_atlas: AtlasTexture = null
var _portrait_look: CharacterAppearance = null
var _portrait_skin: String = ""
var _portrait_v2_tex: Texture2D = null
var _sb: StorybookStyleBox = null
var _sb_sel: StorybookStyleBox = null
var _slot_sbs: Array[StorybookStyleBox] = []
var _open_tween: Tween = null
var _last_click_idx: int = -1
var _last_click_ms: int = 0
var _desc_scroll: ScrollContainer = null
var _btn_style_cache: Dictionary = {}

const DESC_SCROLL_STEP: int = 20


## Mengambil tekstur ikon untuk ID senjata/zirah/jimat/barang secara aman dan ter-cache via IconRegistry.
static func icon_for(id: StringName) -> Texture2D:
	if id == &"":
		return null
	if _icon_cache.has(id):
		return _icon_cache[id] as Texture2D
	var tex: Texture2D = IconRegistry.for_item(id)
	_icon_cache[id] = tex
	return tex


## Menghitung selisih stat bila pemain memasang atau melepas perlengkapan target.
static func compute_equip_deltas(gs: GameStateStore, entry_id: StringName, kind: String) -> Dictionary:
	var res: Dictionary = {
		"hp": 0,
		"mp": 0,
		"atk": 0,
		"def": 0,
		"mag": 0,
		"crit": 0.0,
		"speed_pct": 0,
		"is_unequip": false,
	}
	if gs == null:
		return res
	match kind:
		"weapon":
			var is_unequip: bool = (entry_id == gs.equipped_weapon_id and entry_id != &"") or (entry_id == &"" and gs.equipped_weapon_id != &"")
			var cur_wpn: WeaponData = ItemDatabase.get_weapon(gs.equipped_weapon_id)
			var cur_lv: int = gs.get_weapon_upgrade_level(gs.equipped_weapon_id) if gs.equipped_weapon_id != &"" else 0
			var cur_rb: Dictionary = ForgeRuneDatabase.weapon_bonuses_for_id(gs, gs.equipped_weapon_id)
			var cur_atk: int = cur_wpn.damage_bonus + CraftLogic.weapon_base_upgrade_atk(cur_lv) + int(cur_rb["atk"])
			var cur_mag: int = cur_wpn.magic_bonus + CraftLogic.weapon_base_upgrade_mag(cur_wpn, cur_lv) + int(cur_rb["mag"])
			var cur_crit: float = cur_wpn.crit_chance + CraftLogic.weapon_base_upgrade_crit(cur_lv) + float(cur_rb["crit"])
			var tgt_id: StringName = &"" if is_unequip else entry_id
			var nxt_wpn: WeaponData = ItemDatabase.get_weapon(tgt_id)
			var nxt_lv: int = gs.get_weapon_upgrade_level(tgt_id) if tgt_id != &"" else 0
			var nxt_rb: Dictionary = ForgeRuneDatabase.weapon_bonuses_for_id(gs, tgt_id)
			var nxt_atk: int = nxt_wpn.damage_bonus + CraftLogic.weapon_base_upgrade_atk(nxt_lv) + int(nxt_rb["atk"])
			var nxt_mag: int = nxt_wpn.magic_bonus + CraftLogic.weapon_base_upgrade_mag(nxt_wpn, nxt_lv) + int(nxt_rb["mag"])
			var nxt_crit: float = nxt_wpn.crit_chance + CraftLogic.weapon_base_upgrade_crit(nxt_lv) + float(nxt_rb["crit"])
			res["atk"] = nxt_atk - cur_atk
			res["mag"] = nxt_mag - cur_mag
			res["mp"] = int(nxt_rb.get("max_mp", 0)) - int(cur_rb.get("max_mp", 0))
			res["crit"] = nxt_crit - cur_crit
			res["is_unequip"] = is_unequip
		"armor":
			if entry_id == &"" or entry_id == gs.equipped_armor_id:
				return res
			var cur_arm: ArmorData = ItemDatabase.get_armor(gs.equipped_armor_id)
			var cur_alv: int = gs.get_armor_upgrade_level(gs.equipped_armor_id)
			var cur_arb: Dictionary = ForgeRuneDatabase.armor_bonuses_for_id(gs, gs.equipped_armor_id)
			var cur_def: int = cur_arm.defense_bonus + CraftLogic.armor_base_upgrade_def(cur_alv) + int(cur_arb["def"])
			var cur_hp: int = cur_arm.max_hp_bonus + CraftLogic.armor_base_upgrade_hp(cur_alv) + int(cur_arb["max_hp"])
			var nxt_arm: ArmorData = ItemDatabase.get_armor(entry_id)
			var nxt_alv: int = gs.get_armor_upgrade_level(entry_id)
			var nxt_arb: Dictionary = ForgeRuneDatabase.armor_bonuses_for_id(gs, entry_id)
			var nxt_def: int = nxt_arm.defense_bonus + CraftLogic.armor_base_upgrade_def(nxt_alv) + int(nxt_arb["def"])
			var nxt_hp: int = nxt_arm.max_hp_bonus + CraftLogic.armor_base_upgrade_hp(nxt_alv) + int(nxt_arb["max_hp"])
			res["def"] = nxt_def - cur_def
			res["hp"] = nxt_hp - cur_hp
			res["mag"] = nxt_arm.magic_bonus - cur_arm.magic_bonus
			res["mp"] = int(nxt_arb.get("max_mp", 0)) - int(cur_arb.get("max_mp", 0))
		"charm":
			var is_ch_unequip: bool = (entry_id == gs.equipped_charm_id and entry_id != &"") or (entry_id == &"" and gs.equipped_charm_id != &"")
			var cur_b: Dictionary = CharmDatabase.bonuses_for(gs.equipped_charm_id)
			var nxt_b: Dictionary = CharmDatabase.bonuses_for(&"" if is_ch_unequip else entry_id)
			res["hp"] = int(nxt_b.get("max_hp", 0)) - int(cur_b.get("max_hp", 0))
			res["mp"] = int(nxt_b.get("max_mp", 0)) - int(cur_b.get("max_mp", 0))
			res["atk"] = int(nxt_b.get("atk", 0)) - int(cur_b.get("atk", 0))
			res["def"] = int(nxt_b.get("def", 0)) - int(cur_b.get("def", 0))
			res["mag"] = int(nxt_b.get("mag", 0)) - int(cur_b.get("mag", 0))
			res["crit"] = float(nxt_b.get("crit_bonus", 0.0)) - float(cur_b.get("crit_bonus", 0.0))
			var sp_cur: int = roundi((float(cur_b.get("speed_mult", 1.0)) - 1.0) * 100.0)
			var sp_nxt: int = roundi((float(nxt_b.get("speed_mult", 1.0)) - 1.0) * 100.0)
			res["speed_pct"] = sp_nxt - sp_cur
			res["is_unequip"] = is_ch_unequip
	return res


## Memformat ringkasan perubahan stat untuk baris detail item/perlengkapan.
static func format_delta_summary(gs: GameStateStore, entry_id: StringName, kind: String) -> String:
	if entry_id == &"":
		return ""
	if kind == "item":
		var it: ItemData = ItemDatabase.get_item(entry_id)
		if it == null:
			return ""
		var restore_parts: PackedStringArray = PackedStringArray()
		if it.heal_amount > 0:
			restore_parts.append("+%d HP" % it.heal_amount)
		if it.mp_amount > 0:
			restore_parts.append("+%d MP" % it.mp_amount)
		if it.cures_status:
			restore_parts.append("Pulih Status")
		if not restore_parts.is_empty():
			return "Efek: " + " · ".join(restore_parts)
		if it.sell_price > 0:
			return "Bahan tempa/craft · Jual %dG" % it.sell_price
		return "Bahan kerajinan"

	var d: Dictionary = compute_equip_deltas(gs, entry_id, kind)
	var parts: PackedStringArray = PackedStringArray()
	for spec: Array in [
		["atk", "ATK"],
		["def", "DEF"],
		["mag", "MAG"],
		["hp", "HP"],
		["mp", "MP"],
	]:
		var val: int = int(d.get(spec[0] as String, 0))
		if val != 0:
			parts.append("%s%d %s" % ["+" if val > 0 else "", val, spec[1] as String])
	var crit_d: float = float(d.get("crit", 0.0))
	if absf(crit_d) >= 0.005:
		var cp: int = roundi(crit_d * 100.0)
		if cp != 0:
			parts.append("%s%d%% Kritis" % ["+" if cp > 0 else "", cp])
	var spd_d: int = int(d.get("speed_pct", 0))
	if spd_d != 0:
		parts.append("%s%d%% Laju" % ["+" if spd_d > 0 else "", spd_d])

	var is_unequip: bool = bool(d.get("is_unequip", false))
	if parts.is_empty():
		if kind == "charm":
			var trait_txt: String = CharmDatabase.summary_text(entry_id)
			return ("Lepas: " + trait_txt) if is_unequip else trait_txt
		return "Lepas perlengkapan" if is_unequip else "Sedang terpasang"
	var body: String = " · ".join(parts)
	return ("Lepas: " + body) if is_unequip else ("Pasang: " + body)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if backdrop != null:
		backdrop.color = BACKDROP_COLOR
	_slot_sbs.clear()
	for s_i: int in 4:
		var slot_sb: StorybookStyleBox = StorybookStyleBox.create(&"slot_inset", 101 + s_i * 7)
		slot_sb.draw_shadow = false
		slot_sb.content_margin_left = 2.0
		slot_sb.content_margin_right = 2.0
		slot_sb.content_margin_top = 2.0
		slot_sb.content_margin_bottom = 2.0
		_slot_sbs.append(slot_sb)
	_sb = _slot_sbs[0]
	_sb_sel = StorybookStyleBox.create(&"slot_reticle", 129)
	_sb_sel.draw_shadow = false
	_sb_sel.content_margin_left = 2.0
	_sb_sel.content_margin_right = 2.0
	_sb_sel.content_margin_top = 2.0
	_sb_sel.content_margin_bottom = 2.0

	var fig_at: AtlasTexture = AtlasTexture.new()
	var init_skin: String = GameStateStore.ref.get_player_rig_skin() if GameStateStore.ref != null else MC_PIXEL_SKIN
	var init_tex: Texture2D = GameStateStore.get_hero_sheet_for_skin(init_skin)
	fig_at.atlas = init_tex if init_tex != null else HERO_TEX_SLAVE
	fig_at.region = PixelKitRig.get_skin_idle_rect(init_skin)
	_fig_atlas = fig_at
	figure_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	figure_tex.texture = _fig_atlas
	_update_skin_portrait()

	title_label.text = tr("ui_bag")
	var wardrobe_btn_init: Button = get_node_or_null("%WardrobeBtn") as Button
	if wardrobe_btn_init != null:
		wardrobe_btn_init.text = tr("wardrobe_title")
		wardrobe_btn_init.focus_mode = Control.FOCUS_ALL
		wardrobe_btn_init.pressed.connect(_open_wardrobe)
	tab_items.text = tr("ui_tab_items")
	tab_weapons.text = tr("ui_tab_weapons")
	tab_armors.text = tr("ui_tab_armors")
	_tab_charms.text = tr("ui_tab_charms")
	close_btn.tooltip_text = tr("ui_close")

	tab_items.focus_mode = Control.FOCUS_ALL
	tab_weapons.focus_mode = Control.FOCUS_ALL
	tab_armors.focus_mode = Control.FOCUS_ALL
	_tab_charms.focus_mode = Control.FOCUS_ALL
	close_btn.focus_mode = Control.FOCUS_ALL
	action_btn.focus_mode = Control.FOCUS_ALL

	close_btn.pressed.connect(_close)
	tab_items.pressed.connect(func() -> void: _switch_tab("items"))
	tab_weapons.pressed.connect(func() -> void: _switch_tab("weapons"))
	tab_armors.pressed.connect(func() -> void: _switch_tab("armors"))
	_tab_charms.pressed.connect(func() -> void: _switch_tab("charms"))
	action_btn.pressed.connect(_on_action)

	_build_slot_grid()
	_build_stats_rows()
	_build_stat_upgrade_buttons()
	_compact_left_column_layout()
	_polish_detail_and_button_padding()
	_wrap_detail_desc_in_scroll()
	if archetype_label != null:
		archetype_label.mouse_filter = Control.MOUSE_FILTER_PASS

	if EventsBus.ref != null:
		EventsBus.ref.inventory_changed.connect(_rebuild_if_open)
		EventsBus.ref.player_stats_changed.connect(_rebuild_if_open)
		EventsBus.ref.skin_changed.connect(_on_skin_changed)
		EventsBus.ref.touch_controls_toggled.connect(_on_touch_toggled)
	GrimoireOrnaments.attach_panel_vines(root_panel, get_node_or_null("Center/Root/Panel") as Control, true)
	_update_hint()


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if EventsBus.ref != null:
		if EventsBus.ref.inventory_changed.is_connected(_rebuild_if_open):
			EventsBus.ref.inventory_changed.disconnect(_rebuild_if_open)
		if EventsBus.ref.player_stats_changed.is_connected(_rebuild_if_open):
			EventsBus.ref.player_stats_changed.disconnect(_rebuild_if_open)
		if EventsBus.ref.skin_changed.is_connected(_on_skin_changed):
			EventsBus.ref.skin_changed.disconnect(_on_skin_changed)
		if EventsBus.ref.touch_controls_toggled.is_connected(_on_touch_toggled):
			EventsBus.ref.touch_controls_toggled.disconnect(_on_touch_toggled)


func _on_touch_toggled(_on: bool) -> void:
	_update_hint()


func _build_slot_grid() -> void:
	for c: Node in grid.get_children():
		c.queue_free()
	_slot_btns.clear()
	_slot_eq_badges.clear()
	_slot_qty_labels.clear()

	for i: int in GRID_SLOTS:
		var b: Button = Button.new()
		b.custom_minimum_size = SLOT_SIZE
		b.focus_mode = Control.FOCUS_NONE
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.expand_icon = false
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var base_sb: StorybookStyleBox = _slot_sbs[i % _slot_sbs.size()]
		for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			b.add_theme_stylebox_override(st, base_sb)

		var eq_lbl: Label = Label.new()
		eq_lbl.name = "EqBadge"
		eq_lbl.position = Vector2(4, 3)
		eq_lbl.size = Vector2(10, 10)
		eq_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		eq_lbl.text = "E"
		eq_lbl.add_theme_color_override(&"font_color", COL_EQ_BADGE)
		eq_lbl.add_theme_color_override(&"font_shadow_color", COL_BADGE_SHADOW)
		eq_lbl.add_theme_constant_override(&"shadow_offset_x", 1)
		eq_lbl.add_theme_constant_override(&"shadow_offset_y", 1)
		eq_lbl.visible = false
		b.add_child(eq_lbl)

		var qty_lbl: Label = Label.new()
		qty_lbl.name = "Qty"
		qty_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		qty_lbl.offset_left = -24.0
		qty_lbl.offset_top = -12.0
		qty_lbl.offset_right = -4.0
		qty_lbl.offset_bottom = -3.0
		qty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		qty_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		qty_lbl.add_theme_color_override(&"font_color", COL_QTY_LIGHT)
		qty_lbl.add_theme_color_override(&"font_shadow_color", COL_BADGE_SHADOW)
		qty_lbl.add_theme_constant_override(&"shadow_offset_x", 1)
		qty_lbl.add_theme_constant_override(&"shadow_offset_y", 1)
		qty_lbl.visible = false
		b.add_child(qty_lbl)

		var idx: int = i
		b.pressed.connect(func() -> void: _on_slot_pressed(idx))
		b.focus_entered.connect(func() -> void:
			if idx < _entries.size() and idx != _selected:
				_select_slot(idx)
		)
		b.gui_input.connect(func(ev: InputEvent) -> void:
			if not (ev is InputEventMouseButton) and not (ev is InputEventScreenTouch) and ev.is_action_pressed(&"ui_accept"):
				b.accept_event()
				if idx < _entries.size() and not action_btn.disabled:
					_on_action()
		)
		grid.add_child(b)
		_slot_btns.append(b)
		_slot_eq_badges.append(eq_lbl)
		_slot_qty_labels.append(qty_lbl)


func _build_stats_rows() -> void:
	for c: Node in stats_grid.get_children():
		c.queue_free()
	_stat_val_labels.clear()
	for spec: Array in [
		["hp", tr("ui_hp")],
		["mp", tr("ui_mp")],
		["atk", tr("ui_atk")],
		["def", tr("ui_def")],
		["mag", tr("ui_mag")],
	]:
		var key_lbl: Label = Label.new()
		key_lbl.text = spec[1] as String
		key_lbl.add_theme_color_override("font_color", COL_MUTED)
		stats_grid.add_child(key_lbl)

		var val_lbl: Label = Label.new()
		val_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		val_lbl.clip_text = true
		val_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		stats_grid.add_child(val_lbl)
		_stat_val_labels[spec[0] as String] = val_lbl


func _compact_left_column_layout() -> void:
	if left_vbox != null:
		left_vbox.add_theme_constant_override(&"separation", 1)
		var eq_inset_sb: StyleBoxFlat = StyleBoxFlat.new()
		eq_inset_sb.bg_color = Color(0.180, 0.135, 0.160, 0.92)
		eq_inset_sb.border_color = Color(0.471, 0.412, 0.431, 0.90)
		eq_inset_sb.set_border_width_all(1)
		eq_inset_sb.set_corner_radius_all(2)
		eq_inset_sb.corner_detail = 1
		eq_inset_sb.anti_aliasing = false
		eq_inset_sb.content_margin_left = 2.0
		eq_inset_sb.content_margin_right = 2.0
		eq_inset_sb.content_margin_top = 1.0
		eq_inset_sb.content_margin_bottom = 1.0
		var box_inset_sb: StorybookStyleBox = StorybookStyleBox.create(&"slot_inset", 141)
		box_inset_sb.draw_shadow = false
		box_inset_sb.content_margin_left = 4.0
		box_inset_sb.content_margin_right = 4.0
		box_inset_sb.content_margin_top = 4.0
		box_inset_sb.content_margin_bottom = 4.0
		var prof_row: Control = left_vbox.get_node_or_null(^"ProfileRow") as Control
		if prof_row != null:
			prof_row.custom_minimum_size.y = 32.0
			var fig_frame: PanelContainer = prof_row.get_node_or_null(^"FigureFrame") as PanelContainer
			if fig_frame != null:
				fig_frame.custom_minimum_size = Vector2(26.0, 32.0)
				fig_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				fig_frame.add_theme_stylebox_override(&"panel", box_inset_sb)
			var meta_col: VBoxContainer = prof_row.get_node_or_null(^"ProfileMeta") as VBoxContainer
			if meta_col != null:
				meta_col.add_theme_constant_override(&"separation", 0)
		for row_name: StringName in [&"WeaponRow", &"ArmorRow", &"CharmRow"]:
			var eq_row: Control = left_vbox.get_node_or_null(NodePath(row_name)) as Control
			if eq_row != null:
				eq_row.custom_minimum_size.y = 16.0
				var sl: PanelContainer = eq_row.get_node_or_null(^"Slot") as PanelContainer
				if sl != null:
					sl.custom_minimum_size = Vector2(18.0, 16.0)
					sl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					sl.add_theme_stylebox_override(&"panel", eq_inset_sb)
		for eq_ic: TextureRect in [weapon_icon, armor_icon, _charm_icon]:
			if eq_ic != null:
				eq_ic.custom_minimum_size = Vector2(14.0, 14.0)
				eq_ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				eq_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				eq_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var detail_icon_box: PanelContainer = get_node_or_null("Center/Root/Panel/MainHBox/Right/Detail/VBox/Top/IconBox") as PanelContainer
		if detail_icon_box != null:
			detail_icon_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			detail_icon_box.add_theme_stylebox_override(&"panel", box_inset_sb)
		for div_name: StringName in [&"Divider", &"StatDivider"]:
			var dv: Control = left_vbox.get_node_or_null(NodePath(div_name)) as Control
			if dv != null:
				dv.custom_minimum_size.y = 2.0
	if stats_grid != null:
		stats_grid.add_theme_constant_override(&"v_separation", 0)


func _apply_integer_button_padding(btn: Button, pad_x: float = 8.0, top_y: float = 3.0, bot_y: float = 5.0, pressed_y: float = 4.0) -> void:
	if btn == null:
		return
	var base_type: String = String(btn.theme_type_variation) if btn.theme_type_variation != &"" else "Button"
	var cache_key: String = "%s_%d_%d_%d_%d" % [base_type, int(pad_x), int(top_y), int(bot_y), int(pressed_y)]
	var styles: Dictionary = _btn_style_cache.get(cache_key, {}) as Dictionary
	if styles.is_empty():
		for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			var base_sb: StyleBox = get_theme_stylebox(st, base_type)
			if base_sb == null and st == "hover_pressed":
				base_sb = get_theme_stylebox("pressed", base_type)
			if base_sb == null:
				base_sb = get_theme_stylebox(st, "Button")
			if base_sb != null:
				var dup_sb: StyleBox = base_sb.duplicate()
				var is_pressed: bool = st == "pressed" or st == "hover_pressed"
				dup_sb.content_margin_left = pad_x
				dup_sb.content_margin_right = pad_x
				dup_sb.content_margin_top = pressed_y if is_pressed else top_y
				dup_sb.content_margin_bottom = pressed_y if is_pressed else bot_y
				styles[st] = dup_sb
		_btn_style_cache[cache_key] = styles
	for st: String in styles.keys():
		btn.add_theme_stylebox_override(st, styles[st] as StyleBox)


func _polish_detail_and_button_padding() -> void:
	if left_panel != null:
		var base_parch: StyleBox = get_theme_stylebox(&"panel", &"ParchmentPanel")
		if base_parch != null:
			var left_sb: StyleBox = base_parch.duplicate()
			left_sb.content_margin_left = 15.0
			left_sb.content_margin_right = 13.0
			left_sb.content_margin_top = 10.0
			left_sb.content_margin_bottom = 11.0
			left_panel.add_theme_stylebox_override(&"panel", left_sb)
	var detail_card: GrimoireCard = get_node_or_null("Center/Root/Panel/MainHBox/Right/Detail") as GrimoireCard
	if detail_card != null:
		detail_card.set_card_padding(11.0, 6.5)
	if action_btn != null:
		action_btn.custom_minimum_size = Vector2(72.0, 19.0)
		_apply_integer_button_padding(action_btn, 13.0, 3.0, 5.0, 4.0)
	var wardrobe_btn: Button = get_node_or_null("%WardrobeBtn") as Button
	if wardrobe_btn != null:
		_apply_integer_button_padding(wardrobe_btn, 8.0, 3.0, 5.0, 4.0)
	_update_tab_styles()


## Membungkus DetailDesc dalam ScrollContainer agar kisah jimat/rune yang panjang tetap
## terbaca utuh (roda tetikus, seret sentuh, PageUp/PageDown) tanpa memperbesar panel 480x270.
func _wrap_detail_desc_in_scroll() -> void:
	if detail_desc == null or _desc_scroll != null:
		return
	var parent_box: Node = detail_desc.get_parent()
	if parent_box == null or parent_box is ScrollContainer:
		return
	var idx: int = detail_desc.get_index()
	var sc: ScrollContainer = ScrollContainer.new()
	sc.name = "DetailDescScroll"
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.follow_focus = false
	var desc_pad: MarginContainer = MarginContainer.new()
	desc_pad.name = "DetailDescPad"
	desc_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desc_pad.add_theme_constant_override(&"margin_left", 0)
	desc_pad.add_theme_constant_override(&"margin_right", 4)
	desc_pad.add_theme_constant_override(&"margin_top", 1)
	desc_pad.add_theme_constant_override(&"margin_bottom", 1)
	parent_box.remove_child(detail_desc)
	parent_box.add_child(sc)
	parent_box.move_child(sc, idx)
	sc.add_child(desc_pad)
	desc_pad.add_child(detail_desc)
	detail_desc.owner = self
	detail_desc.unique_name_in_owner = true
	detail_desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_desc.size_flags_vertical = Control.SIZE_FILL
	detail_desc.clip_text = false
	detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_desc.add_theme_font_size_override(&"font_size", 8)
	detail_desc.add_theme_constant_override(&"line_spacing", 0)
	detail_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_desc_scroll = sc


func _scroll_detail_desc(step: int) -> void:
	if _desc_scroll == null:
		return
	_desc_scroll.scroll_vertical = maxi(0, _desc_scroll.scroll_vertical + step)


func _apply_quiet_stat_button_style(btn: Button, pad_x: float = 8.0, top_y: float = 3.0, bot_y: float = 5.0, pressed_y: float = 4.0) -> void:
	if btn == null:
		return
	var cache_key: String = "quiet_stat_plum_%d_%d_%d_%d" % [int(pad_x), int(top_y), int(bot_y), int(pressed_y)]
	var styles: Dictionary = _btn_style_cache.get(cache_key, {}) as Dictionary
	if styles.is_empty():
		var sb_normal: StorybookStyleBox = StorybookStyleBox.create(&"button", 71, COL_STAT_BTN_NORMAL)
		sb_normal.content_margin_left = pad_x
		sb_normal.content_margin_right = pad_x
		sb_normal.content_margin_top = top_y
		sb_normal.content_margin_bottom = bot_y

		var sb_hover: StorybookStyleBox = StorybookStyleBox.create(&"button", 72, COL_STAT_BTN_HOVER)
		sb_hover.content_margin_left = pad_x
		sb_hover.content_margin_right = pad_x
		sb_hover.content_margin_top = top_y
		sb_hover.content_margin_bottom = bot_y

		var sb_pressed: StorybookStyleBox = StorybookStyleBox.create(&"button_pressed", 73, COL_STAT_BTN_PRESSED)
		sb_pressed.draw_shadow = false
		sb_pressed.content_margin_left = pad_x
		sb_pressed.content_margin_right = pad_x
		sb_pressed.content_margin_top = pressed_y
		sb_pressed.content_margin_bottom = pressed_y

		var sb_disabled: StorybookStyleBox = StorybookStyleBox.create(&"button_disabled", 74, COL_STAT_BTN_DISABLED)
		sb_disabled.draw_shadow = false
		sb_disabled.content_margin_left = pad_x
		sb_disabled.content_margin_right = pad_x
		sb_disabled.content_margin_top = top_y
		sb_disabled.content_margin_bottom = bot_y

		styles = {
			"normal": sb_normal,
			"hover": sb_hover,
			"pressed": sb_pressed,
			"hover_pressed": sb_pressed,
			"disabled": sb_disabled,
			"focus": StyleBoxEmpty.new(),
		}
		_btn_style_cache[cache_key] = styles
	for st: String in styles.keys():
		btn.add_theme_stylebox_override(st, styles[st] as StyleBox)
	btn.add_theme_color_override(&"font_color", COL_STAT_BTN_TEXT)
	btn.add_theme_color_override(&"font_hover_color", COL_STAT_BTN_TEXT_HOVER)
	btn.add_theme_color_override(&"font_focus_color", COL_STAT_BTN_TEXT_HOVER)
	btn.add_theme_color_override(&"font_pressed_color", COL_STAT_BTN_TEXT_PRESSED)
	btn.add_theme_color_override(&"font_hover_pressed_color", COL_STAT_BTN_TEXT_PRESSED)
	btn.add_theme_color_override(&"font_disabled_color", COL_STAT_BTN_TEXT_DISABLED)


func _build_stat_upgrade_buttons() -> void:
	for c: Node in stat_upgrade_box.get_children():
		c.queue_free()
	_upgrade_btns.clear()
	stat_upgrade_box.add_theme_constant_override(&"separation", 0)

	var rows_col: VBoxContainer = VBoxContainer.new()
	rows_col.name = "StatRows"
	rows_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows_col.add_theme_constant_override(&"separation", 3)
	stat_upgrade_box.add_child(rows_col)

	var row_specs: Array[Array] = [
		[
			[&"hp", "HP", "+15 HP Maks"],
			[&"mp", "MP", "+8 MP Maks"],
			[&"atk", "ATK", "+3 Serang (ATK)"],
		],
		[
			[&"def", "DEF", "+2 Tahan (DEF)"],
			[&"mag", "MAG", "+3 Sihir (MAG)"],
		],
	]
	for group_list: Array in row_specs:
		var row_box: HBoxContainer = HBoxContainer.new()
		row_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_box.add_theme_constant_override(&"separation", 3)
		rows_col.add_child(row_box)
		for spec_v: Variant in group_list:
			var spec: Array = spec_v as Array
			var btn: Button = Button.new()
			btn.text = spec[1] as String
			btn.tooltip_text = spec[2] as String
			btn.focus_mode = Control.FOCUS_ALL
			btn.custom_minimum_size = Vector2(0.0, 18.0)
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.add_theme_font_size_override(&"font_size", 8)
			_apply_quiet_stat_button_style(btn, 8.0, 3.0, 5.0, 4.0)
			var stat_id: StringName = spec[0] as StringName
			btn.pressed.connect(func() -> void: _on_spend_stat(stat_id))
			row_box.add_child(btn)
			_upgrade_btns[stat_id] = btn


func _is_title_screen_open() -> bool:
	var ui_layer: Node = get_parent()
	if ui_layer == null:
		return false
	var ts: CanvasItem = ui_layer.get_node_or_null(^"TitleScreen") as CanvasItem
	return ts != null and ts.visible


func _can_open_inventory() -> bool:
	if get_tree() != null and get_tree().paused:
		return false
	if _is_title_screen_open():
		return false
	var ui_layer: Node = get_parent()
	if ui_layer != null:
		for other_name: StringName in [&"PauseMenu", &"JournalMenu", &"WorldMapMenu", &"ShopMenu", &"CookingMenu", &"CaravanModal"]:
			var other: CanvasItem = ui_layer.get_node_or_null(NodePath(other_name)) as CanvasItem
			if other != null and other.visible:
				return false
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return false
	if StoryManager.ref != null and (StoryManager.ref.is_modal_open() or StoryManager.ref.is_in_cutscene()):
		return false
	return true


func _open_wardrobe() -> void:
	if _wardrobe == null:
		_wardrobe = Wardrobe.new()
		$Center.add_child(_wardrobe)
		_wardrobe.closed.connect(_close_wardrobe)
	root_panel.hide()
	_wardrobe.open()


func _close_wardrobe() -> void:
	_wardrobe.close()
	root_panel.show()
	_update_skin_portrait()
	%WardrobeBtn.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and _wardrobe != null and _wardrobe.visible:
		if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"inventory"):
			_close_wardrobe()
		get_viewport().set_input_as_handled()
		return
	var busy: bool = SceneService.ref != null and SceneService.ref.is_busy()
	if event.is_action_pressed(&"inventory") and not busy:
		if _is_title_screen_open():
			return
		if visible:
			get_viewport().set_input_as_handled()
			_close()
		elif _can_open_inventory():
			get_viewport().set_input_as_handled()
			_open()
		return
	if not visible:
		return

	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
		return

	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo:
			if kev.keycode == KEY_Q:
				get_viewport().set_input_as_handled()
				_cycle_tab(-1)
				return
			if kev.keycode == KEY_E or kev.keycode == KEY_TAB:
				get_viewport().set_input_as_handled()
				_cycle_tab(1)
				return
		if kev.pressed and (kev.keycode == KEY_PAGEUP or kev.keycode == KEY_PAGEDOWN):
			get_viewport().set_input_as_handled()
			_scroll_detail_desc(-DESC_SCROLL_STEP if kev.keycode == KEY_PAGEUP else DESC_SCROLL_STEP)
			return
	elif event is InputEventJoypadButton:
		var jev: InputEventJoypadButton = event as InputEventJoypadButton
		if jev.pressed:
			if jev.button_index == JOY_BUTTON_LEFT_SHOULDER:
				get_viewport().set_input_as_handled()
				_cycle_tab(-1)
				return
			if jev.button_index == JOY_BUTTON_RIGHT_SHOULDER:
				get_viewport().set_input_as_handled()
				_cycle_tab(1)
				return

	if event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"move_left"):
		get_viewport().set_input_as_handled()
		_move_selection(-1)
	elif event.is_action_pressed(&"ui_right") or event.is_action_pressed(&"move_right"):
		get_viewport().set_input_as_handled()
		_move_selection(1)
	elif event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"move_up"):
		get_viewport().set_input_as_handled()
		_move_selection(-GRID_COLS)
	elif event.is_action_pressed(&"ui_down") or event.is_action_pressed(&"move_down"):
		get_viewport().set_input_as_handled()
		_move_selection(GRID_COLS)
	elif event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		if not action_btn.disabled:
			_on_action()


func _open() -> void:
	HitStop.cancel()
	visible = true
	if get_tree() != null:
		get_tree().paused = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_selected = 0
	_last_click_idx = -1
	_last_click_ms = 0
	_update_hint()
	_rebuild()
	_play_open_tween()


func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if root_panel == null:
		return
	root_panel.pivot_offset = Vector2.ZERO
	root_panel.pivot_offset_ratio = Vector2(0.5, 0.5)
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		root_panel.scale = Vector2.ONE
		root_panel.modulate.a = 1.0
		if backdrop != null:
			backdrop.modulate.a = 1.0
		return
	root_panel.scale = MODAL_OPEN_SCALE
	root_panel.modulate.a = 0.0
	if backdrop != null:
		backdrop.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_ignore_time_scale(true)
	_open_tween.set_parallel(true)
	_open_tween.tween_property(root_panel, "scale", Vector2.ONE, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(root_panel, "modulate:a", 1.0, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if backdrop != null:
		_open_tween.tween_property(backdrop, "modulate:a", 1.0, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _close() -> void:
	if _wardrobe != null and _wardrobe.visible:
		_close_wardrobe()
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if root_panel != null:
		root_panel.scale = Vector2.ONE
		root_panel.modulate = Color.WHITE
	if backdrop != null:
		backdrop.modulate = Color.WHITE
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	visible = false
	if get_tree() != null:
		get_tree().paused = false


func _switch_tab(t: String) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_tab = t
	_selected = 0
	_last_click_idx = -1
	_rebuild()


func _cycle_tab(step: int) -> void:
	var cur: int = TAB_ORDER.find(_tab)
	if cur < 0:
		cur = 0
	var nxt: int = (cur + step + TAB_ORDER.size()) % TAB_ORDER.size()
	_switch_tab(TAB_ORDER[nxt])


func _move_selection(delta_idx: int) -> void:
	if _entries.is_empty():
		return
	var target: int = _selected + delta_idx
	if target < 0 or target >= _entries.size():
		return
	_select_slot(target)
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_hover")


func _on_slot_pressed(idx: int) -> void:
	if idx < 0 or idx >= _entries.size():
		return
	var now: int = Time.get_ticks_msec()
	var is_double: bool = (idx == _last_click_idx and (now - _last_click_ms) <= DOUBLE_TAP_MS)
	_select_slot(idx)
	if is_double:
		_last_click_idx = -1
		_last_click_ms = 0
		if not action_btn.disabled:
			_on_action()
	else:
		_last_click_idx = idx
		_last_click_ms = now
		if AudioService.ref != null:
			AudioService.ref.play_ui_id(&"ui_hover")


func _on_skin_changed(_skin_id: StringName) -> void:
	if visible:
		_update_skin_portrait()


func _update_skin_portrait() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if figure_tex == null or gs == null:
		return
	var skin_name: String = gs.get_player_rig_skin()
	var look: CharacterAppearance = gs.visible_appearance()
	figure_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if skin_name == _portrait_skin and _portrait_look != null and look != null and look.same_as(_portrait_look) and _portrait_v2_tex != null:
		figure_tex.texture = _portrait_v2_tex
		return
	var v2_tex: Texture2D = V2Portrait.for_player(look, skin_name == MC_PIXEL_SKIN) if look != null else null
	if v2_tex != null:
		_portrait_look = look
		_portrait_skin = skin_name
		_portrait_v2_tex = v2_tex
		figure_tex.texture = v2_tex
		return
	_portrait_look = null
	_portrait_skin = ""
	_portrait_v2_tex = null
	if _fig_atlas == null:
		_fig_atlas = AtlasTexture.new()
	var tex: Texture2D = GameStateStore.get_hero_sheet_for_skin(skin_name)
	_fig_atlas.atlas = tex if tex != null else (HERO_TEX_MC2 if gs.skin_id == &"mc2" else HERO_TEX_SLAVE)
	_fig_atlas.region = PixelKitRig.get_skin_idle_rect(skin_name)
	figure_tex.texture = _fig_atlas


func _update_hint() -> void:
	if hint_label == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var touch_on: bool = gs != null and gs.is_touch_enabled()
	if touch_on:
		hint_label.text = "Ketuk 2x pakai"
		hint_label.visible = true
		if _hint_glyph_row != null:
			_hint_glyph_row.visible = false
	else:
		hint_label.text = "[Q/E] Tab  [Enter] Aksi  [Esc] Tutup"
		if _hint_glyph_row != null:
			_hint_glyph_row.visible = true
			hint_label.visible = false
		else:
			hint_label.visible = true


func _rebuild_if_open() -> void:
	if visible:
		_rebuild()


func _update_tab_styles() -> void:
	tab_items.theme_type_variation = &"TabOn" if _tab == "items" else &"TabOff"
	tab_weapons.theme_type_variation = &"TabOn" if _tab == "weapons" else &"TabOff"
	tab_armors.theme_type_variation = &"TabOn" if _tab == "armors" else &"TabOff"
	_tab_charms.theme_type_variation = &"TabOn" if _tab == "charms" else &"TabOff"
	for tb: Button in [tab_items, tab_weapons, tab_armors, _tab_charms]:
		_apply_integer_button_padding(tb, 8.0, 3.0, 5.0, 4.0)


func _rebuild() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	_update_tab_styles()
	_update_skin_portrait()

	var p_name: String = gs.player_name if not gs.player_name.is_empty() else "Arka"
	player_name_lbl.text = "%s · %s%d" % [p_name, tr("ui_level"), gs.level]
	gold_label.text = "%d %s" % [gs.gold, tr("ui_gold")]
	var arch: Dictionary = ArchetypeDatabase.get_archetype(gs.active_archetype_id)
	archetype_label.text = tr(str(arch.get("name_key", "arch_wanderer_name")))
	archetype_label.tooltip_text = archetype_tooltip_for(gs.active_archetype_id)

	weapon_icon.texture = icon_for(gs.equipped_weapon_id)
	var w_lv: int = gs.get_weapon_upgrade_level(gs.equipped_weapon_id)
	var w_disp: String = CraftLogic.format_name_with_level(ItemDatabase.display_name(gs.equipped_weapon_id), w_lv) if gs.equipped_weapon_id != &"" else "- (Kosong)"
	weapon_name.text = ForgeRuneDatabase.format_gear_name_with_rune(gs, w_disp, gs.equipped_weapon_id, "weapon") if gs.equipped_weapon_id != &"" else w_disp

	armor_icon.texture = icon_for(gs.equipped_armor_id)
	var a_lv: int = gs.get_armor_upgrade_level(gs.equipped_armor_id)
	var a_disp: String = CraftLogic.format_name_with_level(ItemDatabase.display_name(gs.equipped_armor_id), a_lv)
	armor_name.text = ForgeRuneDatabase.format_gear_name_with_rune(gs, a_disp, gs.equipped_armor_id, "armor")

	_charm_icon.texture = icon_for(gs.equipped_charm_id)
	_charm_name_lbl.text = ItemDatabase.display_name(gs.equipped_charm_id) if gs.equipped_charm_id != &"" else "- (Kosong)"

	_entries.clear()
	match _tab:
		"items":
			for k: Variant in gs.inventory.keys():
				var qty: int = int(gs.inventory[k])
				if qty > 0:
					_entries.append({"id": k as StringName, "qty": qty, "kind": "item"})
			_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				var ia: ItemData = ItemDatabase.get_item(a["id"] as StringName)
				var ib: ItemData = ItemDatabase.get_item(b["id"] as StringName)
				var ca: int = 0 if (ia != null and ia.category == "consumable") else 1
				var cb: int = 0 if (ib != null and ib.category == "consumable") else 1
				if ca != cb:
					return ca < cb
				return ItemDatabase.display_name(a["id"] as StringName) < ItemDatabase.display_name(b["id"] as StringName)
			)
		"weapons":
			for w: StringName in gs.owned_weapons:
				_entries.append({"id": w, "qty": 1, "kind": "weapon"})
		"armors":
			for a: StringName in gs.owned_armors:
				_entries.append({"id": a, "qty": 1, "kind": "armor"})
		"charms":
			for c: StringName in gs.owned_charms:
				_entries.append({"id": c, "qty": 1, "kind": "charm"})

	var kind_noun: String = "barang"
	match _tab:
		"weapons":
			kind_noun = "senjata"
		"armors":
			kind_noun = "zirah"
		"charms":
			kind_noun = "jimat"
	count_label.text = "%d %s" % [_entries.size(), kind_noun]

	if _selected >= _entries.size():
		_selected = maxi(0, _entries.size() - 1)

	_refresh_stat_upgrade_panel(gs)
	_refresh_grid_slots(gs)
	_select_slot(_selected)
	_ensure_inventory_focus()


func _refresh_stat_upgrade_panel(gs: GameStateStore) -> void:
	var has_pts: bool = gs.stat_points > 0
	stat_divider.visible = has_pts
	stat_pts_label.visible = has_pts
	stat_upgrade_box.visible = has_pts
	if has_pts:
		stat_pts_label.text = "Poin Stat: %d" % gs.stat_points


func _on_spend_stat(stat_id: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if gs.spend_stat_point(stat_id):
		if AudioService.ref != null:
			AudioService.ref.play_ui_id(&"ui_buy")
		_rebuild()


func _refresh_grid_slots(gs: GameStateStore) -> void:
	for i: int in _slot_btns.size():
		var b: Button = _slot_btns[i]
		var eq_lbl: Label = _slot_eq_badges[i]
		var qty_lbl: Label = _slot_qty_labels[i]
		if i < _entries.size():
			var e: Dictionary = _entries[i]
			var eid: StringName = e["id"] as StringName
			var kind: String = e["kind"] as String
			var qty: int = int(e.get("qty", 1))
			b.focus_mode = Control.FOCUS_ALL
			b.icon = icon_for(eid)
			b.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
			var is_eq: bool = (
				(kind == "weapon" and eid == gs.equipped_weapon_id)
				or (kind == "armor" and eid == gs.equipped_armor_id)
				or (kind == "charm" and eid == gs.equipped_charm_id)
			)
			eq_lbl.visible = is_eq
			if kind == "item" and qty > 1:
				qty_lbl.text = "x%d" % qty
				qty_lbl.add_theme_color_override(&"font_color", COL_QTY_LIGHT)
				qty_lbl.visible = true
			elif kind == "weapon":
				var lv: int = gs.get_weapon_upgrade_level(eid)
				qty_lbl.visible = lv > 0
				if lv > 0:
					qty_lbl.text = "+%d" % lv
					qty_lbl.add_theme_color_override(&"font_color", COL_FORGE_BADGE)
			elif kind == "armor":
				var alv: int = gs.get_armor_upgrade_level(eid)
				qty_lbl.visible = alv > 0
				if alv > 0:
					qty_lbl.text = "+%d" % alv
					qty_lbl.add_theme_color_override(&"font_color", COL_FORGE_BADGE)
			else:
				qty_lbl.visible = false
		else:
			b.focus_mode = Control.FOCUS_NONE
			b.icon = null
			b.self_modulate = Color(1.0, 1.0, 1.0, 0.62)
			eq_lbl.visible = false
			qty_lbl.visible = false


func _ensure_inventory_focus() -> void:
	if not is_visible_in_tree():
		return
	if _wardrobe != null and _wardrobe.visible:
		return
	var vp: Viewport = get_viewport()
	if vp != null:
		var cur_f: Control = vp.gui_get_focus_owner()
		if cur_f != null and is_ancestor_of(cur_f) and cur_f.is_visible_in_tree() and cur_f.focus_mode == Control.FOCUS_ALL:
			if not (cur_f is BaseButton and (cur_f as BaseButton).disabled):
				return
	if not _entries.is_empty() and _selected >= 0 and _selected < _slot_btns.size():
		var sb_btn: Button = _slot_btns[_selected]
		if sb_btn != null and sb_btn.is_visible_in_tree() and sb_btn.focus_mode == Control.FOCUS_ALL:
			sb_btn.grab_focus()
			return
	var tab_btn: Button = tab_items
	match _tab:
		"weapons":
			tab_btn = tab_weapons
		"armors":
			tab_btn = tab_armors
		"charms":
			tab_btn = _tab_charms
	if tab_btn != null and tab_btn.is_visible_in_tree() and not tab_btn.disabled:
		tab_btn.grab_focus()
		return
	if close_btn != null and close_btn.is_visible_in_tree() and not close_btn.disabled:
		close_btn.grab_focus()


func _select_slot(idx: int) -> void:
	_selected = idx
	for i: int in _slot_btns.size():
		var b: Button = _slot_btns[i]
		var sb: StyleBox = _sb_sel if (i == _selected and i < _entries.size()) else _slot_sbs[i % _slot_sbs.size()]
		for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			b.add_theme_stylebox_override(st, sb)
	var entry: Dictionary = _entries[_selected] if _selected >= 0 and _selected < _entries.size() else {}
	_fill_stats(entry)
	_show_detail(entry)


func _fill_stats(entry: Dictionary) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var deltas: Dictionary = {}
	if not entry.is_empty():
		var kind: String = entry.get("kind", "") as String
		if kind in ["weapon", "armor", "charm"]:
			deltas = compute_equip_deltas(gs, entry["id"] as StringName, kind)

	_apply_stat_row("hp", gs.total_max_hp(), int(deltas.get("hp", 0)), "%d/%d" % [gs.hp, gs.total_max_hp()])
	_apply_stat_row("mp", gs.total_max_mp(), int(deltas.get("mp", 0)), "%d/%d" % [gs.mp, gs.total_max_mp()])
	_apply_stat_row("atk", gs.total_attack(), int(deltas.get("atk", 0)), "%d" % gs.total_attack())
	_apply_stat_row("def", gs.total_defense(), int(deltas.get("def", 0)), "%d" % gs.total_defense())
	_apply_stat_row("mag", gs.total_magic(), int(deltas.get("mag", 0)), "%d" % gs.total_magic())


func _apply_stat_row(stat_key: String, cur_val: int, delta_val: int, base_txt: String) -> void:
	var lbl: Label = _stat_val_labels.get(stat_key) as Label
	if lbl == null:
		return
	if delta_val == 0:
		lbl.text = base_txt
		lbl.add_theme_color_override("font_color", COL_INK)
	else:
		var sign_s: String = "+" if delta_val > 0 else ""
		lbl.text = "%d -> %d (%s%d)" % [cur_val, cur_val + delta_val, sign_s, delta_val]
		lbl.add_theme_color_override("font_color", COL_GAIN if delta_val > 0 else COL_LOSS)


func _show_detail(entry: Dictionary) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or entry.is_empty():
		detail_icon.texture = null
		detail_name.text = "-"
		detail_kind.text = ""
		delta_label.text = ""
		detail_desc.text = _empty_tab_message()
		if _desc_scroll != null:
			_desc_scroll.scroll_vertical = 0
		action_btn.text = tr("ui_use")
		action_btn.disabled = true
		return

	var eid: StringName = entry["id"] as StringName
	var kind: String = entry["kind"] as String
	detail_icon.texture = icon_for(eid)
	if _desc_scroll != null:
		_desc_scroll.scroll_vertical = 0

	var display: String = ItemDatabase.display_name(eid)
	if kind == "weapon":
		display = CraftLogic.format_name_with_level(display, gs.get_weapon_upgrade_level(eid))
		display = ForgeRuneDatabase.format_gear_name_with_rune(gs, display, eid, "weapon")
	elif kind == "armor":
		display = CraftLogic.format_name_with_level(display, gs.get_armor_upgrade_level(eid))
		display = ForgeRuneDatabase.format_gear_name_with_rune(gs, display, eid, "armor")
	detail_name.text = display
	detail_kind.text = _kind_label_for(eid, kind)

	var d_txt: String = format_delta_summary(gs, eid, kind)
	delta_label.text = d_txt
	var d_info: Dictionary = compute_equip_deltas(gs, eid, kind)
	var net: int = int(d_info.get("atk", 0)) + int(d_info.get("def", 0)) + int(d_info.get("mag", 0)) + int(d_info.get("hp", 0)) + int(d_info.get("mp", 0))
	if kind == "item":
		var it: ItemData = ItemDatabase.get_item(eid)
		var is_heal: bool = it != null and (it.heal_amount > 0 or it.mp_amount > 0 or it.cures_status)
		delta_label.add_theme_color_override("font_color", COL_GAIN if is_heal else COL_MUTED)
	elif bool(d_info.get("is_unequip", false)) or net < 0:
		delta_label.add_theme_color_override("font_color", COL_LOSS if net < 0 else COL_MUTED)
	elif net > 0:
		delta_label.add_theme_color_override("font_color", COL_GAIN)
	else:
		delta_label.add_theme_color_override("font_color", COL_MUTED)

	match kind:
		"item":
			var it_desc: ItemData = ItemDatabase.get_item(eid)
			var base_item_desc: String = tr(it_desc.description_key) if it_desc != null else ""
			var item_blocks: Array[String] = [item_lore_text(eid, base_item_desc)]
			var trade_hint: String = commodity_trade_hint(gs, eid)
			if not trade_hint.is_empty():
				item_blocks.append(trade_hint)
			detail_desc.text = _join_desc_blocks(item_blocks)
			var usable: bool = it_desc != null and it_desc.category == "consumable"
			action_btn.text = tr("ui_use") if usable else "Bahan"
			action_btn.disabled = not usable
		"weapon":
			var w: WeaponData = ItemDatabase.get_weapon(eid)
			detail_desc.text = _join_desc_blocks([tr(w.description_key), rune_lore_block(ForgeRuneDatabase.get_weapon_rune_id(gs, eid))])
			var is_w_eq: bool = eid == gs.equipped_weapon_id
			action_btn.text = "Lepas" if is_w_eq else tr("ui_equip")
			action_btn.disabled = false
		"armor":
			var a: ArmorData = ItemDatabase.get_armor(eid)
			detail_desc.text = _join_desc_blocks([tr(a.description_key), rune_lore_block(ForgeRuneDatabase.get_armor_rune_id(gs, eid))])
			var is_a_eq: bool = eid == gs.equipped_armor_id
			action_btn.text = tr("ui_equipped") if is_a_eq else tr("ui_equip")
			action_btn.disabled = is_a_eq
		"charm":
			detail_desc.text = charm_lore_text(eid)
			var is_c_eq: bool = eid == gs.equipped_charm_id
			action_btn.text = "Lepas" if is_c_eq else tr("ui_equip")
			action_btn.disabled = false


## Keterangan barang tas, dilengkapi asal & catatan kuliner dari CookingDatabase bila cocok.
static func item_lore_text(item_id: StringName, base_desc: String) -> String:
	var meal: Dictionary = CookingDatabase.get_meal(item_id)
	if meal.is_empty() and item_id == &"grilled_fish":
		meal = CookingDatabase.get_meal(&"honey_fish")
	var blocks: Array[String] = [base_desc]
	if not meal.is_empty():
		var origin: String = CookingDatabase.origin_for(meal)
		if not origin.is_empty():
			blocks.append("Asal: %s" % origin)
		var note: String = CookingDatabase.flavor_note_for(meal)
		if not note.is_empty():
			blocks.append(note)
	return _join_desc_blocks(blocks)


## Menyusun petunjuk niaga regional live (1-2 baris) untuk komoditas perdagangan di panel keterangan Tas.
static func commodity_trade_hint(gs: GameStateStore, item_id: StringName) -> String:
	if gs == null or gs.economy_sim == null or item_id == &"":
		return ""
	var econ: WorldEconomySim = gs.economy_sim
	if not econ.is_trade_commodity(item_id):
		return ""
	var flags: Dictionary = gs.flags
	var surplus_high: Array[String] = []
	var surplus_low: Array[String] = []
	var urgent_list: Array[String] = []
	var deficit_list: Array[String] = []
	for reg: StringName in TRADE_HINT_REGIONS:
		var lvl: int = econ.get_supply_level(reg, item_id, flags)
		if lvl == 0:
			continue
		var rname: String = ContinentGeography.canonical_region_name(String(reg)).replace("\u2013", "-").replace("\u2014", "-")
		if lvl >= 2:
			surplus_high.append(rname)
		elif lvl == 1:
			surplus_low.append(rname)
		elif lvl <= -2:
			urgent_list.append("%s (Mendesak)" % rname)
		elif lvl == -1:
			deficit_list.append(rname)
	var surplus_pick: PackedStringArray = PackedStringArray()
	for s_hi: String in surplus_high:
		if surplus_pick.size() >= 2:
			break
		surplus_pick.append(s_hi)
	for s_lo: String in surplus_low:
		if surplus_pick.size() >= 2:
			break
		surplus_pick.append(s_lo)
	var demand_pick: PackedStringArray = PackedStringArray()
	for d_urg: String in urgent_list:
		if demand_pick.size() >= 2:
			break
		demand_pick.append(d_urg)
	for d_def: String in deficit_list:
		if demand_pick.size() >= 2:
			break
		demand_pick.append(d_def)
	if not surplus_pick.is_empty() and not demand_pick.is_empty():
		return "Niaga: Surplus di %s • Dicari di %s" % [", ".join(surplus_pick), ", ".join(demand_pick)]
	if not surplus_pick.is_empty():
		return "Niaga: Surplus di %s • Harga normal di pasar kota" % ", ".join(surplus_pick)
	if not demand_pick.is_empty():
		return "Niaga: Dicari di %s" % ", ".join(demand_pick)
	return "Niaga: Pasokan komoditas stabil di pasar benua"


## Teks keterangan jimat lengkap: ringkasan efek, deskripsi, asal-usul, lalu kisahnya.
static func charm_lore_text(charm_id: StringName) -> String:
	var sum_txt: String = CharmDatabase.summary_text(charm_id)
	var desc_txt: String = CharmDatabase.desc_text(charm_id)
	var origin: String = CharmDatabase.origin_text(charm_id)
	var lore: String = CharmDatabase.lore_text(charm_id)
	var blocks: Array[String] = [sum_txt, desc_txt]
	if not origin.is_empty():
		blocks.append("Asal: %s" % origin)
	if not lore.is_empty() and lore != desc_txt:
		blocks.append(lore)
	return _join_desc_blocks(blocks)


## Catatan rune yang terpasang pada senjata/zirah (nama, bengkel asal, kisah tempa).
static func rune_lore_block(rune_id: StringName) -> String:
	if rune_id == &"":
		return ""
	var spec: Dictionary = ForgeRuneDatabase.get_any_rune_spec(rune_id)
	if spec.is_empty():
		return ""
	var name_key: String = str(spec.get("name_key", ""))
	var rune_name: String = String(TranslationServer.translate(name_key)) if not name_key.is_empty() else String(rune_id)
	var blocks: Array[String] = ["Rune terpasang: %s" % rune_name]
	var origin: String = ForgeRuneDatabase.origin_text(rune_id)
	if not origin.is_empty():
		blocks.append("Asal: %s" % origin)
	blocks.append(ForgeRuneDatabase.lore_text(rune_id))
	return _join_desc_blocks(blocks)


## Tooltip aliran aktif: nama, tradisi asal, dan kisah singkatnya.
static func archetype_tooltip_for(arch_id: StringName) -> String:
	var arch: Dictionary = ArchetypeDatabase.get_archetype(arch_id)
	var blocks: Array[String] = [String(TranslationServer.translate(str(arch.get("name_key", "arch_wanderer_name"))))]
	var tradition: String = ArchetypeDatabase.tradition_text(arch_id)
	if not tradition.is_empty():
		blocks.append("Tradisi: %s" % tradition)
	blocks.append(ArchetypeDatabase.lore_text(arch_id))
	return _join_desc_blocks(blocks)


static func _join_desc_blocks(blocks: Array[String]) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for b: String in blocks:
		var t: String = b.strip_edges()
		if not t.is_empty():
			parts.append(t.replace("\u2013", "-"))
	return "\n".join(parts)


func _kind_label_for(eid: StringName, kind: String) -> String:
	match kind:
		"weapon":
			var w: WeaponData = ItemDatabase.get_weapon(eid)
			if w.weapon_type == "spear":
				return "Senjata · Tombak"
			if w.weapon_type == "axe":
				return "Senjata · Kapak"
			return "Senjata · Pedang"
		"armor":
			return "Zirah Pelindung"
		"charm":
			return "Jimat Pasif"
		"item":
			var it: ItemData = ItemDatabase.get_item(eid)
			if it != null and it.category == "consumable":
				return "Konsumsi"
			return "Bahan"
	return ""


func _empty_tab_message() -> String:
	if _tab == "charms":
		return "Belum ada Jimat. Kalahkan bos atau beli di Toko!"
	var fallback: String = tr("ui_inventory_empty")
	if fallback != "ui_inventory_empty":
		return fallback
	return "Tas kosong di bagian ini."


func _on_action() -> void:
	if _selected < 0 or _selected >= _entries.size():
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var e: Dictionary = _entries[_selected]
	var eid: StringName = e["id"] as StringName
	var kind: String = e["kind"] as String
	match kind:
		"item":
			if gs.use_item(eid):
				if AudioService.ref != null:
					AudioService.ref.play_ui_id(&"heal")
				var player: Player = SceneService.ref.get_current_player() as Player if SceneService.ref != null else null
				if player != null and eid != &"fire_blade_oil":
					var food: bool = eid in [&"bread_mila", &"grilled_fish", &"cabbage", &"carrot", &"jelly", &"honey"]
					player.activities.start(player, "kerja2_makan" if food else "kerja2_minum")
		"weapon":
			var w_target: StringName = &"" if eid == gs.equipped_weapon_id else eid
			if gs.equip_weapon(w_target):
				if AudioService.ref != null:
					AudioService.ref.play_ui_id(&"equip")
				if w_target == &"" and EventsBus.ref != null:
					EventsBus.ref.notification_requested.emit("Senjata dilepas (Tangan Kosong).")
		"armor":
			if gs.equip_armor(eid) and AudioService.ref != null:
				AudioService.ref.play_ui_id(&"equip")
		"charm":
			var ch_target: StringName = &"" if eid == gs.equipped_charm_id else eid
			if gs.equip_charm(ch_target):
				if AudioService.ref != null:
					AudioService.ref.play_ui_id(&"equip")
				if ch_target == &"" and EventsBus.ref != null:
					EventsBus.ref.notification_requested.emit(tr("msg_charm_unequipped"))
	_rebuild()

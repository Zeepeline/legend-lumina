extends Control
## Draf terpisah supaya menutup ruang ganti tidak mengubah pemain atau perlengkapan.
signal closed

const MOVES: Array[String] = ["idle", "walk", "run"]
const SLOTS: Array[String] = CharacterAppearance.SLOTS
const OPEN_TWEEN_DUR: float = 0.13
const ITEM_FALLBACK_NAMES: Dictionary = {
	&"hair_tophat": "Topi Tinggi Viktorian",
	&"hair_punk_goggles": "Kacamata Punk",
	&"top_victorian_coat": "Mantel Viktorian",
	&"top_victorian_corset": "Korset Viktorian",
}
const VIC_PALETTE_NAMES: Dictionary = {
	"vic_velvet_noir": "Viktorian Beludru Hitam",
	"vic_plum_brass": "Viktorian Ungu Prem Kuningan",
	"vic_burgundy_copper": "Viktorian Merah Anggur Tembaga",
	"vic_emerald_brass": "Viktorian Zamrud Kuningan",
	"vic_prussian_brass": "Viktorian Biru Prusia Kuningan",
	"vic_royal_maroon": "Viktorian Marun Kerajaan",
	"vic_soot_crimson": "Viktorian Jelaga Merah Tua",
	"vic_leather_brass": "Viktorian Kulit Kuningan",
	"vic_ivory_gold": "Viktorian Gading Emas",
	"vic_goth_silver": "Viktorian Gotik Perak",
	"vic_steam_steel": "Viktorian Uap Baja",
	"vic_ochre_brass": "Viktorian Kuning Oker Kuningan",
	"vic_teal_copper": "Viktorian Toska Tembaga",
	"vic_slate_crimson": "Viktorian Batu Sabak Merah Tua",
	"vic_silver_pewter": "Viktorian Perak Timah",
}
const PALETTE_WORD_ID: Dictionary = {
	"vic": "Viktorian",
	"velvet": "Beludru",
	"wine": "Anggur",
	"crimson": "Merah Tua",
	"burgundy": "Merah Anggur",
	"maroon": "Marun",
	"royal": "Kerajaan",
	"prussian": "Biru Prusia",
	"plum": "Ungu Prem",
	"violet": "Ungu",
	"amethyst": "Kecubung",
	"brass": "Kuningan",
	"copper": "Tembaga",
	"bronze": "Perunggu",
	"gold": "Emas",
	"silver": "Perak",
	"steel": "Baja",
	"iron": "Besi",
	"pewter": "Timah",
	"obsidian": "Obsidian",
	"charcoal": "Arang",
	"soot": "Jelaga",
	"coal": "Batu Bara",
	"ink": "Tinta",
	"noir": "Hitam Pekat",
	"midnight": "Tengah Malam",
	"night": "Malam",
	"ivory": "Gading",
	"cream": "Krem",
	"parchment": "Perkamen",
	"lace": "Renda",
	"emerald": "Zamrud",
	"forest": "Hutan",
	"moss": "Lumut",
	"jade": "Giok",
	"teal": "Toska",
	"navy": "Biru Dongker",
	"cobalt": "Kobalt",
	"sapphire": "Safir",
	"indigo": "Nila",
	"slate": "Batu Sabak",
	"rust": "Karat",
	"mahogany": "Mahoni",
	"leather": "Kulit",
	"brown": "Cokelat",
	"dark": "Gelap",
	"rose": "Mawar",
	"garnet": "Delima",
	"amber": "Kuning Madu",
	"ochre": "Kuning Oker",
	"ash": "Abu",
	"smoke": "Asap",
	"fog": "Kabut",
	"steam": "Uap",
	"punk": "Punk",
	"goth": "Gotik",
	"clockwork": "Roda Gigi",
	"gaslight": "Lampu Gas",
	"corset": "Korset",
	"coat": "Mantel",
	"tophat": "Topi Tinggi",
	"goggles": "Kacamata",
}

var _draft: CharacterAppearance
var _show_armor: bool
var _active: String = "top"
var _motion: int = 0
var _actor: ModularCharacterV2
var _armor: Button
var _motion_btn: Button
var _palette_title: Label
var _styles: Dictionary = {}
var _rows: Dictionary = {}
var _samples: Dictionary = {}
var _swatches: Dictionary = {}
var _open_tween: Tween = null


func _ready() -> void:
	custom_minimum_size = Vector2(436, 250)
	pivot_offset = Vector2.ZERO
	pivot_offset_ratio = Vector2(0.5, 0.5)
	_panel(&"GrimoireDarkPanel", Rect2(0, 0, 436, 250))
	_panel(&"ParchmentPanel", Rect2(10, 10, 132, 193))
	_panel(&"ParchmentPanel", Rect2(149, 10, 277, 193))
	_label(tr("wardrobe_title"), Rect2(22, 18, 110, 20), &"TitleLabel")
	_actor = ModularCharacterV2.new()
	_actor.position = Vector2(76, 127)
	_actor.scale = Vector2(2, 2)
	_actor.z_index = 4
	_actor.weapon_style = "none"
	add_child(_actor)
	_button("<", Rect2(22, 143, 24, 21), _turn.bind(-1))
	_motion_btn = _button("", Rect2(48, 143, 56, 21), _change_motion)
	_button(">", Rect2(106, 143, 24, 21), _turn.bind(1))
	_armor = _button("", Rect2(22, 169, 108, 22), _toggle_armor)
	_armor.tooltip_text = tr("wardrobe_armor_tip")

	for i: int in SLOTS.size():
		var slot: String = SLOTS[i]
		var choices: Array[String] = []
		for item: V2ItemDef in V2ItemCatalog.defs_for_slot(slot):
			if _supports_player(item):
				choices.append(String(item.id))
		_styles[slot] = choices
		var y: int = 19 + i * 23
		_label(tr("wardrobe_" + slot), Rect2(163, y, 48, 20))
		_button("<", Rect2(213, y, 22, 20), _cycle.bind(slot, -1))
		var row: Button = _button("", Rect2(237, y, 152, 20), _select.bind(slot))
		row.add_theme_color_override(&"font_focus_color", Color(0.114, 0.082, 0.098, 1.0))
		_rows[slot] = row
		_button(">", Rect2(391, y, 22, 20), _cycle.bind(slot, 1))
		var sample := ColorRect.new()
		sample.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sample.position = Vector2(16, 5)
		sample.size = Vector2(10, 10)
		row.add_child(sample)
		_samples[slot] = sample
	_palette_title = _label("", Rect2(163, 113, 250, 16), &"HeadLabel")
	_palette_title.clip_text = true
	_palette_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_place(scroll, Rect2(163, 130, 250, 62))
	var grid: GridContainer = GridContainer.new()
	grid.columns = 10
	grid.add_theme_constant_override(&"h_separation", 3)
	grid.add_theme_constant_override(&"v_separation", 3)
	scroll.add_child(grid)
	var colors: PackedStringArray = V2ItemCatalog.palette_ids()
	for i: int in colors.size():
		var id: String = colors[i]
		var pal: Array = V2ItemCatalog.palette(id)
		var swatch: Button = Button.new()
		swatch.custom_minimum_size = Vector2(21, 21)
		swatch.tooltip_text = _palette_display_name(id)
		swatch.pressed.connect(_dye.bind(id))
		grid.add_child(swatch)
		var style: StyleBoxFlat = StyleBoxFlat.new()
		style.bg_color = (pal[1] as Color) if pal.size() >= 2 else Color.TRANSPARENT
		style.set_corner_radius_all(3)
		style.set_border_width_all(1)
		style.border_color = Color("523c38")
		swatch.add_theme_stylebox_override(&"normal", style)
		var hover: StyleBoxFlat = style.duplicate() as StyleBoxFlat
		hover.border_color = Color("fff7d4")
		hover.set_border_width_all(2)
		for state: StringName in [&"hover", &"pressed", &"focus"]:
			swatch.add_theme_stylebox_override(state, hover)
		_swatches[id] = style

	_button(tr("wardrobe_reset"), Rect2(15, 211, 122, 26), _reset)
	_button(tr("wardrobe_cancel"), Rect2(215, 211, 96, 26), closed.emit)
	_button(tr("wardrobe_apply"), Rect2(319, 211, 102, 26), _apply).theme_type_variation = &"PrimaryButton"


# Batasi pada busana yang lengkap sampai pose terakhir setiap jurus.
func _supports_player(item: V2ItemDef) -> bool:
	var parts: PackedStringArray = PackedStringArray(["front", "back"]) if item.split_back else PackedStringArray([""])
	for part: String in parts:
		for spec_var: Variant in ModularCharacterV2.ActionMotion.COMBO_SPECS:
			var spec: Array = spec_var as Array
			if spec.is_empty():
				continue
			if not ResourceLoader.exists(item.layer_path(ModularCharacterV2.LAYERS_DIR, str(spec[0]), part)):
				return false
	return true


static func _item_display_name(item: V2ItemDef) -> String:
	if item == null:
		return "-"
	var label: String = item.display_name.strip_edges()
	if not label.is_empty():
		return label
	if ITEM_FALLBACK_NAMES.has(item.id):
		return str(ITEM_FALLBACK_NAMES[item.id])
	return item.style.replace("_", " ").capitalize()


static func _palette_display_name(palette_id: String) -> String:
	var clean: String = palette_id.strip_edges()
	if clean.is_empty():
		return "-"
	var low_clean: String = clean.to_lower()
	if VIC_PALETTE_NAMES.has(low_clean):
		return str(VIC_PALETTE_NAMES[low_clean])
	var raw_parts: PackedStringArray = clean.split("_", false)
	var words: PackedStringArray = PackedStringArray()
	for part: String in raw_parts:
		var low: String = part.to_lower()
		if PALETTE_WORD_ID.has(low):
			words.append(str(PALETTE_WORD_ID[low]))
		else:
			words.append(part.capitalize())
	return " ".join(words)


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null


func open() -> void:
	HitStop.cancel()
	pivot_offset = Vector2.ZERO
	pivot_offset_ratio = Vector2(0.5, 0.5)
	var gs: GameStateStore = GameStateStore.ref
	_draft = gs.appearance.copy() if gs != null else CharacterAppearance.new()
	_show_armor = gs.show_armor if gs != null else true
	_actor.face_variant = "arka_ref" if (gs == null or gs.get_player_rig_skin() == "hero_arka_v7") else ""
	_actor.set_process(true)
	_actor.current_dir = 0
	_motion = 0
	show()
	_select("top")
	if _rows.has("top"):
		var top_btn: Button = _rows["top"] as Button
		if top_btn != null and is_inside_tree() and top_btn.is_visible_in_tree():
			top_btn.grab_focus()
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


func close() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null
	scale = Vector2.ONE
	modulate.a = 1.0
	_actor.set_process(false)
	hide()


func _refresh() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var look: CharacterAppearance = gs.outfit_preview(_draft, _show_armor) if gs != null else _draft
	if not look.same_as(_actor.current_appearance()):
		_actor.apply_appearance(look)
	_actor.play_anim(MOVES[_motion], _actor.current_dir)
	_motion_btn.text = tr("wardrobe_" + MOVES[_motion])
	var arm: ArmorData = ItemDatabase.get_armor(gs.equipped_armor_id) if gs != null else null
	_armor.disabled = arm == null or (arm.visual_item == &"" and arm.visual_extras.is_empty())
	_armor.text = tr("wardrobe_no_armor") if _armor.disabled else tr("wardrobe_armor_on" if _show_armor else "wardrobe_armor_off")
	for slot: String in SLOTS:
		var item: V2ItemDef = V2ItemCatalog.get_def(_draft.item_in(slot))
		var row: Button = _rows[slot] as Button
		if row != null:
			row.text = _item_display_name(item)
			row.theme_type_variation = &"PrimaryButton" if slot == _active else &"Button"
		var palette: Array = V2ItemCatalog.palette(_draft.color_in(slot))
		var sample: ColorRect = _samples[slot] as ColorRect
		if sample != null:
			sample.color = (palette[1] as Color) if palette.size() >= 2 else Color.TRANSPARENT
	var active_pal_label: String = _palette_display_name(_draft.color_in(_active))
	_palette_title.text = "%s · %s" % [tr("wardrobe_palette") % tr("wardrobe_" + _active).to_lower(), active_pal_label]
	for id_var: Variant in _swatches:
		var id: String = str(id_var)
		var style: StyleBoxFlat = _swatches[id] as StyleBoxFlat
		if style == null:
			continue
		var selected: bool = id == _draft.color_in(_active)
		style.set_border_width_all(3 if selected else 1)
		style.border_color = Color("fff7d4") if selected else Color("523c38")


func _armor_overrides_slot(slot: String) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	var arm: ArmorData = ItemDatabase.get_armor(gs.equipped_armor_id) if gs != null else null
	if arm == null:
		return slot == "top"
	if slot == "top" and arm.visual_item != &"":
		return true
	return arm.visual_extras.has(slot) or arm.visual_extras.has(StringName(slot))


func _select(slot: String) -> void:
	_active = slot
	_refresh()


func _cycle(slot: String, direction: int) -> void:
	var choices: Array[String] = _styles[slot] as Array[String]
	if choices.is_empty():
		return
	var idx: int = choices.find(_draft.item_in(slot))
	_draft.wear(choices[posmod(idx + direction, choices.size())], _draft.color_in(slot))
	if _armor_overrides_slot(slot):
		_show_armor = false
	_select(slot)


func _dye(color_id: String) -> void:
	_draft.wear(_draft.item_in(_active), color_id)
	if _armor_overrides_slot(_active):
		_show_armor = false
	_refresh()


func _turn(step: int) -> void:
	_actor.current_dir = posmod(_actor.current_dir + step, 8)


func _change_motion() -> void:
	_motion = (_motion + 1) % MOVES.size()
	_actor.play_anim(MOVES[_motion], _actor.current_dir)
	_motion_btn.text = tr("wardrobe_" + MOVES[_motion])


func _toggle_armor() -> void:
	_show_armor = not _show_armor
	_refresh()


func _reset() -> void:
	_draft = GameStateStore.default_appearance_for(GameStateStore.ref.hero_preset_id)
	_show_armor = true
	_refresh()


func _apply() -> void:
	GameStateStore.ref.set_outfit(_draft, _show_armor)
	closed.emit()


func _place(control: Control, rect: Rect2) -> void:
	add_child(control)
	control.position = rect.position
	control.size = rect.size


func _panel(variation: StringName, rect: Rect2) -> void:
	var panel := PanelContainer.new()
	panel.theme_type_variation = variation
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(panel, rect)


func _label(caption: String, rect: Rect2, variation: StringName = &"Label") -> Label:
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.theme_type_variation = variation
	_place(label, rect)
	return label


func _button(caption: String, rect: Rect2, callback: Callable) -> Button:
	var btn := Button.new()
	btn.text = caption
	btn.pressed.connect(callback)
	_place(btn, rect)
	return btn

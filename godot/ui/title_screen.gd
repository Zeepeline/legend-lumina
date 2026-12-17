class_name TitleScreen
extends Control

const MC_PIXEL_SKIN: String = "hero_arka_v7"
const HERO_TEX: Texture2D = preload("res://assets/art/hero/arka_idle_ref64.png")
const CURSOR_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_cursor.png")
const IVORY_BTN_NORM_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_parchment.png")
const IVORY_BTN_HOVER_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_parchment_hover.png")
const IVORY_BTN_PRESS_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_parchment_pressed.png")
const TITLE_CORNER_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/title_corner_ivory.png")
const LEAF_COUNT: int = 6
const DOUBLE_CLICK_MS: int = 420
## Hero select card row: CharSelectPanel min width 440 minus its 4+4 margin.
const CHAR_ROW_INNER_W: float = 432.0
const CHAR_CARD_GAP: float = 5.0
const CHAR_CARD_MAX_W: float = 76.0
const CHAR_STAGE_MAX_W: float = 62.0
const COL_MUTED: Color = Color(0.32, 0.24, 0.22, 1.0)
const COL_BTN_GOLD: Color = Color(0.145, 0.102, 0.086, 1.0)
const COL_BTN_NORMAL: Color = Color(0.196, 0.145, 0.129, 1.0)
const COL_BTN_DISABLED: Color = Color(0.490, 0.445, 0.415, 0.85)
const COL_WARN_CONFIRM: Color = Color(0.665, 0.165, 0.140, 1.0)
const TWEEN_DUR: float = 0.13
const FIREFLY_COUNT: int = 18
const AMBIENT_REDRAW_STEP: float = 1.0 / 20.0

const BLOCKED_GAMEPLAY_ACTIONS: Array[StringName] = [
	&"inventory",
	&"journal",
	&"world_map",
	&"attack",
	&"roll",
	&"skill",
	&"cycle_skill",
	&"interact",
	&"heal",
]

const SUBTITLE_TEXT: String = "Kisah Pengelana Benua Lumina"

## Pemetaan nama resmi seluruh 21 wilayah aktif Benua Lumina + interior (selaras kanon).
const LOCATION_NAMES: Dictionary = {
	&"village": "Desa Lumina",
	&"desa_pertanian": "Desa Pertanian",
	&"desa_rempah": "Desa Rempah",
	&"desa_ternak": "Desa Ternak",
	&"desa_pesisir": "Desa Pesisir",
	&"kgate": "Gerbang Kota Lumina",
	&"kpasar": "Distrik Pasar",
	&"kpermukiman": "Distrik Permukiman",
	&"kakademi": "Distrik Akademi",
	&"kbawah": "Kota Bawah",
	&"ibu_kota": "Ibu Kota Kerajaan",
	&"training_glade": "Arena Latihan Desa",
	&"forest": "Hutan Lumina",
	&"deepwood": "Hutan Dalam",
	&"river": "Jalur Sungai Senja",
	&"lake": "Danau Cermin",
	&"meadow": "Padang Angin",
	&"cave": "Gua Batu",
	&"swamp": "Rawa Senja",
	&"snow": "Puncak Beku",
	&"road": "Jalan Raya Lama",
	&"home": "Rumah Markas",
	&"home_gallery": "Loteng Koleksi Markas",
	&"inn": "Penginapan Daun Emas",
	&"elderhome": "Rumah Pohon Tetua",
	&"linahome": "Rumah Lina",
	&"temple": "Kuil Penjaga Cahaya",
	&"kinn": "Penginapan Seribu Lentera",
	&"arsip": "Arsip Akademi Cahaya",
	&"cathedral_hall": "Aula Katedral Lumina",
	&"arena": "Gelanggang Uji Tempur",
	&"balai_dewan": "Balai Dewan Kota Lumina",
	&"garnisun_hall": "Markas Garnisun Gerbang",
	&"clinic_kitchen": "Klinik & Dapur Herbal Kota",
}

@onready var banner_plank: PanelContainer = %BannerPlank
@onready var banner_box: VBoxContainer = %BannerBox
@onready var sub_label: Label = get_node_or_null("%SubLabel") as Label
@onready var ambient_fx: Control = %AmbientFx
@onready var journey_pill: PanelContainer = %JourneyPill
@onready var journey_label: Label = %JourneyLabel
@onready var main_panel: PanelContainer = %MainPanel
@onready var slots_panel: PanelContainer = %SlotsPanel
@onready var char_select_panel: PanelContainer = %CharSelectPanel
@onready var char_title: Label = %CharTitle
@onready var char_back_btn: Button = %CharBackBtn
@onready var char_cards_box: HBoxContainer = %CharCardsBox
@onready var char_selected_name: Label = %CharSelectedName
@onready var char_selected_desc: Label = %CharSelectedDesc
@onready var char_confirm_btn: Button = %CharConfirmBtn
@onready var mini_face: TextureRect = %MiniFace
@onready var continue_btn: Button = %ContinueBtn
@onready var new_game_btn: Button = %NewGameBtn
@onready var slots_btn: Button = %SlotsBtn
@onready var quit_btn: Button = %QuitBtn
@onready var slots_title: Label = %SlotsTitle
@onready var slots_back_btn: Button = %BackBtn
@onready var slots_box: VBoxContainer = %SlotsBox
@onready var footer_bar: PanelContainer = %FooterBar
@onready var footer_label: Label = %FooterLabel

var _slot_mode: String = "manage" # "manage" | "new"
var _confirm_delete_slot: int = 0
var _confirm_overwrite_slot: int = 0
var _selected_hero_idx: int = 0
var _selected_hero_preset: StringName = GameStateStore.DEFAULT_HERO_PRESET
var _pending_new_slot: int = 0
var _came_from_char_select: bool = false
var _last_card_click_idx: int = -1
var _last_card_click_ms: int = 0
var save_dir_override: String = ""
var _t: float = 0.0
var _redraw_accum: float = 0.0
var _parallax_off: Vector2 = Vector2.ZERO
var _face_atlas: Texture2D = null
var _panel_tween: Tween = null
var _menu_cursors: Dictionary = {}
var _char_cards: Array[Button] = []
var _char_cursors: Array[TextureRect] = []
var _char_names: Array[Label] = []
var _char_card_sbs_norm: Array[StyleBox] = []
var _char_card_sbs_sel: Array[StyleBox] = []


func _make_ivory_btn_sb(tex: Texture2D, mod: Color = Color.WHITE, top_pad: float = 4.0, bot_pad: float = 4.0) -> StyleBoxTexture:
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 6.0
	sb.texture_margin_top = 5.0
	sb.texture_margin_right = 6.0
	sb.texture_margin_bottom = 6.0
	sb.content_margin_left = 18.0
	sb.content_margin_top = top_pad
	sb.content_margin_right = 8.0
	sb.content_margin_bottom = bot_pad
	sb.modulate_color = mod
	return sb


func _setup_modern_menu_buttons() -> void:
	var sb_norm: StyleBoxTexture = _make_ivory_btn_sb(IVORY_BTN_NORM_TEX, Color.WHITE, 4.0, 4.0)
	var sb_dis: StyleBoxTexture = _make_ivory_btn_sb(IVORY_BTN_NORM_TEX, Color(0.68, 0.65, 0.70, 0.78), 4.0, 4.0)
	var sb_focus: StyleBoxTexture = _make_ivory_btn_sb(IVORY_BTN_HOVER_TEX, Color.WHITE, 4.0, 4.0)
	var sb_press: StyleBoxTexture = _make_ivory_btn_sb(IVORY_BTN_PRESS_TEX, Color.WHITE, 5.0, 3.0)

	var btns: Array[Button] = [continue_btn, new_game_btn, slots_btn, quit_btn]
	for b: Button in btns:
		if b == null:
			continue
		b.add_theme_stylebox_override("normal", sb_norm)
		b.add_theme_stylebox_override("disabled", sb_dis)
		b.add_theme_stylebox_override("hover", sb_focus)
		b.add_theme_stylebox_override("focus", sb_focus)
		b.add_theme_stylebox_override("pressed", sb_press)
		b.add_theme_stylebox_override("hover_pressed", sb_press)
		b.add_theme_color_override("font_color", COL_BTN_NORMAL)
		b.add_theme_color_override("font_hover_color", COL_BTN_GOLD)
		b.add_theme_color_override("font_focus_color", COL_BTN_GOLD)
		b.add_theme_color_override("font_pressed_color", COL_BTN_GOLD)
		b.add_theme_color_override("font_hover_pressed_color", COL_BTN_GOLD)
		b.add_theme_color_override("font_disabled_color", COL_BTN_DISABLED)
		b.add_theme_font_size_override("font_size", 11)

		var cur: TextureRect = TextureRect.new()
		cur.name = "CursorIcon"
		cur.texture = CURSOR_TEX
		cur.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cur.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cur.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cur.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cur.set_anchors_preset(Control.PRESET_CENTER_LEFT)
		cur.offset_left = 5.0
		cur.offset_top = -4.5
		cur.offset_right = 14.0
		cur.offset_bottom = 4.5
		cur.visible = false
		b.add_child(cur)
		_menu_cursors[b] = cur

		b.focus_entered.connect(_sync_menu_cursors)
		b.focus_exited.connect(_sync_menu_cursors)
		b.mouse_entered.connect(func() -> void: _on_menu_hover(b))
		b.mouse_exited.connect(_sync_menu_cursors)


func _on_menu_hover(btn: Button) -> void:
	if btn != null and not btn.disabled and btn.visible:
		btn.grab_focus()
	_sync_menu_cursors()


func _sync_menu_cursors() -> void:
	for b_var: Variant in _menu_cursors.keys():
		var b: Button = b_var as Button
		var cur: TextureRect = _menu_cursors[b] as TextureRect
		if b != null and cur != null:
			cur.visible = b.visible and not b.disabled and b.has_focus()


## Memformat durasi bermain dalam detik menjadi teks ringkas (<1m / Xm / Xj YYm).
static func format_playtime(sec: float) -> String:
	var s: int = maxi(0, int(floorf(sec)))
	if s < 60:
		return "<1m"
	var mins: int = s / 60
	if mins < 60:
		return "%dm" % mins
	var hrs: int = mins / 60
	var rem_m: int = mins % 60
	return "%dj %02dm" % [hrs, rem_m]


## Memformat baris judul kartu slot simpanan.
static func format_slot_header(slot: int, info: Dictionary) -> String:
	if not bool(info.get("exists", false)):
		return "Slot %d · %s" % [slot, TranslationServer.translate("ui_slot_empty")]
	var p_name: String = str(info.get("player_name", "Arka"))
	if p_name.is_empty():
		p_name = "Arka"
	var lv: int = maxi(1, int(info.get("level", 1)))
	var bak_tag: String = " [Cadangan]" if bool(info.get("from_backup", false)) else ""
	return "Slot %d · %s · Lv.%d%s" % [slot, p_name, lv, bak_tag]


## Mengembalikan nama tampilan lokasi kanonik untuk 21 wilayah aktif & interior tanpa en-dash.
static func location_display_name(map_path: String) -> String:
	var stem: String = map_path.get_file().get_basename().strip_edges()
	if stem.is_empty():
		return "Desa Lumina"
	var sid: StringName = StringName(stem)
	if LOCATION_NAMES.has(sid):
		return str(LOCATION_NAMES[sid])
	var raw_name: String = SaveService.map_display_name(map_path)
	if raw_name == "Desa Peternakan":
		return "Desa Ternak"
	return raw_name.replace("\u2013", "-")


static func _resolve_slot_location(info: Dictionary) -> String:
	var loc_path: String = str(info.get("location", ""))
	if not loc_path.is_empty():
		var stem_id: StringName = StringName(loc_path.get_file().get_basename().strip_edges())
		if LOCATION_NAMES.has(stem_id):
			return str(LOCATION_NAMES[stem_id])
	var loc: String = str(info.get("location_name", "")).replace("\u2013", "-")
	if loc == "Desa Peternakan":
		return "Desa Ternak"
	if not loc.is_empty():
		return loc
	return location_display_name(loc_path if not loc_path.is_empty() else GameStateStore.DEFAULT_MAP)


## Memformat baris detail lokasi, waktu dunia, emas, dan durasi main kartu slot simpanan.
static func format_slot_details(info: Dictionary) -> String:
	if not bool(info.get("exists", false)):
		return "Siap memulai perjalanan baru"
	var loc: String = _resolve_slot_location(info)
	var w_day: int = maxi(1, int(info.get("world_day", 1)))
	var w_hour: float = float(info.get("world_hour", 9.0))
	var hr: int = clampi(int(floorf(w_hour)), 0, 23)
	var mn: int = clampi(int(floorf((w_hour - floorf(w_hour)) * 60.0)), 0, 59)
	var gold: int = maxi(0, int(info.get("gold", 0)))
	var ptime: String = format_playtime(float(info.get("play_time_sec", 0.0)))
	return "%s · H%d %02d:%02d · %dG · %s" % [loc, w_day, hr, mn, gold, ptime]


## Memformat ringkasan singkat petualangan terakhir pada JourneyPill.
static func format_continue_subtext(slot: int, info: Dictionary) -> String:
	if slot <= 0 or not bool(info.get("exists", false)):
		return ""
	var loc: String = _resolve_slot_location(info)
	var w_day: int = maxi(1, int(info.get("world_day", 1)))
	var w_hour: float = float(info.get("world_hour", 9.0))
	var hr: int = clampi(int(floorf(w_hour)), 0, 23)
	var mn: int = clampi(int(floorf((w_hour - floorf(w_hour)) * 60.0)), 0, 59)
	return "Slot %d · %s · H%d %02d:%02d" % [slot, loc, w_day, hr, mn]


func _make_portrait_atlas_for_preset(preset_id: StringName) -> Texture2D:
	var skin_name: String = GameStateStore.get_hero_skin_for_preset(preset_id)
	var v2_tex: Texture2D = V2Portrait.for_skin(skin_name)
	if v2_tex == null:
		var app: CharacterAppearance = GameStateStore.default_appearance_for(preset_id)
		if app != null:
			v2_tex = V2Portrait.for_player(app, skin_name == MC_PIXEL_SKIN)
	if v2_tex != null:
		return v2_tex
	var sheet_tex: Texture2D = GameStateStore.get_hero_sheet_for_skin(skin_name)
	var at: AtlasTexture = AtlasTexture.new()
	at.atlas = sheet_tex if sheet_tex != null else HERO_TEX
	at.region = PixelKitRig.get_skin_portrait_rect(skin_name)
	return at


func _build_char_select_cards() -> void:
	if char_cards_box == null:
		return
	for ch: Node in char_cards_box.get_children():
		char_cards_box.remove_child(ch)
		ch.queue_free()
	_char_cards.clear()
	_char_cursors.clear()
	_char_names.clear()
	_char_card_sbs_norm.clear()
	_char_card_sbs_sel.clear()

	# Shrink cards when more presets than fit at full width (6 cards overflow the 480px viewport).
	var n_cards: int = maxi(1, GameStateStore.HERO_PRESETS.size())
	var card_w: float = minf(CHAR_CARD_MAX_W, floorf((CHAR_ROW_INNER_W - CHAR_CARD_GAP * float(n_cards - 1)) / float(n_cards)))
	var stage_w: float = card_w - (CHAR_CARD_MAX_W - CHAR_STAGE_MAX_W)

	for i: int in GameStateStore.HERO_PRESETS.size():
		var preset: Dictionary = GameStateStore.HERO_PRESETS[i]
		var preset_id: StringName = preset.get("id", GameStateStore.DEFAULT_HERO_PRESET) as StringName
		var skin_name: String = str(preset.get("skin", MC_PIXEL_SKIN))
		var short_nm: String = str(preset.get("short_name", preset.get("name", "Arka")))
		var v2_card_tex: Texture2D = V2Portrait.for_skin(skin_name)
		if v2_card_tex == null:
			var preset_app: CharacterAppearance = GameStateStore.default_appearance_for(preset_id)
			if preset_app != null:
				v2_card_tex = V2Portrait.for_player(preset_app, skin_name == MC_PIXEL_SKIN)

		var sb_norm: StorybookStyleBox = StorybookStyleBox.create(&"slot", 141 + i * 7)
		sb_norm.draw_shadow = false
		sb_norm.corner_radius = 3.5
		sb_norm.wobble_amp = 0.36
		sb_norm.content_margin_left = 3.0
		sb_norm.content_margin_top = 3.0
		sb_norm.content_margin_right = 3.0
		sb_norm.content_margin_bottom = 3.0

		var sb_sel: StorybookStyleBox = StorybookStyleBox.create(&"slot_sel", 149 + i * 7)
		sb_sel.draw_shadow = false
		sb_sel.corner_radius = 3.8
		sb_sel.wobble_amp = 0.38
		sb_sel.ink_color = Color(0.84, 0.56, 0.14, 0.98)
		sb_sel.content_margin_left = 3.0
		sb_sel.content_margin_top = 3.0
		sb_sel.content_margin_right = 3.0
		sb_sel.content_margin_bottom = 3.0

		_char_card_sbs_norm.append(sb_norm)
		_char_card_sbs_sel.append(sb_sel)

		var btn: Button = Button.new()
		btn.name = "CharCard_%d" % i
		btn.custom_minimum_size = Vector2(card_w, 118.0)
		btn.focus_mode = Control.FOCUS_ALL
		btn.add_theme_stylebox_override(&"normal", sb_norm)
		btn.add_theme_stylebox_override(&"hover", sb_sel)
		btn.add_theme_stylebox_override(&"focus", sb_norm)
		btn.add_theme_stylebox_override(&"pressed", sb_sel)
		btn.add_theme_stylebox_override(&"hover_pressed", sb_sel)

		var margin: MarginContainer = MarginContainer.new()
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override(&"margin_left", 4)
		margin.add_theme_constant_override(&"margin_top", 3)
		margin.add_theme_constant_override(&"margin_right", 4)
		margin.add_theme_constant_override(&"margin_bottom", 3)
		btn.add_child(margin)

		var vbox: VBoxContainer = VBoxContainer.new()
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_theme_constant_override(&"separation", 2)
		margin.add_child(vbox)

		var top_row: HBoxContainer = HBoxContainer.new()
		top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_row.alignment = BoxContainer.ALIGNMENT_CENTER
		top_row.custom_minimum_size = Vector2(0.0, 9.0)
		vbox.add_child(top_row)

		var cur: TextureRect = TextureRect.new()
		cur.name = "Cursor_%d" % i
		cur.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cur.texture = CURSOR_TEX
		cur.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cur.custom_minimum_size = Vector2(9.0, 9.0)
		cur.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cur.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cur.modulate.a = 0.0
		top_row.add_child(cur)
		_char_cursors.append(cur)

		var stage: PanelContainer = PanelContainer.new()
		stage.name = "Stage_%d" % i
		stage.theme_type_variation = &"SlotPanel"
		stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.custom_minimum_size = Vector2(stage_w, 85.0)
		stage.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var stage_base_sb: StyleBox = get_theme_stylebox(&"panel", &"SlotPanel")
		if stage_base_sb != null:
			var stage_sb: StyleBox = stage_base_sb.duplicate()
			stage_sb.content_margin_left = 4.0
			stage_sb.content_margin_right = 4.0
			stage_sb.content_margin_top = 4.0
			stage_sb.content_margin_bottom = 4.0
			stage.add_theme_stylebox_override(&"panel", stage_sb)
		vbox.add_child(stage)

		var stage_pad: MarginContainer = MarginContainer.new()
		stage_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage_pad.add_theme_constant_override(&"margin_bottom", 2)
		stage.add_child(stage_pad)

		var sp_tex: TextureRect = TextureRect.new()
		sp_tex.name = "Sprite_%d" % i
		sp_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sp_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sp_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sp_tex.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if v2_card_tex != null:
			var max_port_w: float = maxf(22.0, floorf(stage_w - 8.0))
			var port_side: float = minf(44.0, max_port_w)
			sp_tex.custom_minimum_size = Vector2(port_side, port_side)
			sp_tex.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			sp_tex.texture = v2_card_tex
		else:
			var sheet_tex: Texture2D = GameStateStore.get_hero_sheet_for_skin(skin_name)
			var idle_rect: Rect2 = PixelKitRig.get_skin_idle_rect(skin_name)
			var fig_at: AtlasTexture = AtlasTexture.new()
			fig_at.atlas = sheet_tex if sheet_tex != null else HERO_TEX
			fig_at.region = idle_rect
			var leg_w: float = minf(idle_rect.size.x * 2.0, maxf(22.0, stage_w - 8.0))
			var leg_h: float = minf(idle_rect.size.y * 2.0, 74.0)
			sp_tex.custom_minimum_size = Vector2(leg_w, leg_h)
			sp_tex.size_flags_vertical = Control.SIZE_SHRINK_END
			sp_tex.texture = fig_at
		stage_pad.add_child(sp_tex)

		var nm_lbl: Label = Label.new()
		nm_lbl.name = "Name_%d" % i
		nm_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nm_lbl.theme_type_variation = &"HeadLabel"
		nm_lbl.add_theme_font_size_override(&"font_size", 9)
		nm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm_lbl.clip_text = true
		nm_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		nm_lbl.text = short_nm
		vbox.add_child(nm_lbl)
		_char_names.append(nm_lbl)

		var card_idx: int = i
		btn.pressed.connect(func() -> void: _on_char_card_pressed(card_idx))
		btn.focus_entered.connect(func() -> void:
			if _selected_hero_idx != card_idx:
				select_hero_index(card_idx)
		)
		char_cards_box.add_child(btn)
		_char_cards.append(btn)

	_refresh_char_select_visuals()


func select_hero_index(idx: int) -> void:
	if GameStateStore.HERO_PRESETS.is_empty():
		return
	_selected_hero_idx = posmod(idx, GameStateStore.HERO_PRESETS.size())
	var preset: Dictionary = GameStateStore.HERO_PRESETS[_selected_hero_idx]
	_selected_hero_preset = preset["id"] as StringName
	_refresh_char_select_visuals()
	if char_select_panel != null and char_select_panel.visible and _selected_hero_idx < _char_cards.size():
		var target_btn: Button = _char_cards[_selected_hero_idx]
		if is_inside_tree() and target_btn.is_visible_in_tree() and not target_btn.has_focus():
			target_btn.grab_focus()


func _refresh_char_select_visuals() -> void:
	if _char_cards.is_empty():
		return
	var preset: Dictionary = GameStateStore.HERO_PRESETS[_selected_hero_idx]
	if char_selected_name != null:
		char_selected_name.add_theme_font_size_override(&"font_size", 10)
		char_selected_name.text = str(preset.get("name", "Arka Asli"))
	if char_selected_desc != null:
		char_selected_desc.add_theme_font_size_override(&"font_size", 8)
		char_selected_desc.clip_text = true
		char_selected_desc.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		char_selected_desc.text = "%s · Tampilan petualangan baru (stat setara)" % str(preset.get("subtitle", ""))
		char_selected_desc.add_theme_color_override(&"font_color", COL_MUTED)
	for i: int in _char_cards.size():
		var is_sel: bool = i == _selected_hero_idx
		var btn: Button = _char_cards[i]
		if i < _char_card_sbs_sel.size() and i < _char_card_sbs_norm.size():
			var active_sb: StyleBox = _char_card_sbs_sel[i] if is_sel else _char_card_sbs_norm[i]
			btn.add_theme_stylebox_override(&"normal", active_sb)
			btn.add_theme_stylebox_override(&"focus", active_sb)
		if i < _char_cursors.size():
			_char_cursors[i].modulate.a = 1.0 if is_sel else 0.0
		if i < _char_names.size():
			_char_names[i].add_theme_color_override(
				&"font_color",
				COL_WARN_CONFIRM if is_sel else Color(0.184, 0.129, 0.204, 1.0)
			)


func _on_char_card_pressed(idx: int) -> void:
	var now: int = Time.get_ticks_msec()
	var is_double: bool = _selected_hero_idx == idx and _last_card_click_idx == idx and (now - _last_card_click_ms) <= DOUBLE_CLICK_MS
	_last_card_click_idx = idx
	_last_card_click_ms = now
	if _selected_hero_idx != idx:
		if AudioService.ref != null:
			AudioService.ref.play_ui_id(&"ui_hover")
		select_hero_index(idx)
	elif is_double:
		_on_char_confirm_pressed()


func _show_char_select(pending_slot: int = 0) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_pending_new_slot = pending_slot
	_confirm_delete_slot = 0
	_confirm_overwrite_slot = 0
	if banner_plank != null:
		banner_plank.visible = false
	main_panel.visible = false
	slots_panel.visible = false
	if char_select_panel != null:
		char_select_panel.visible = true
	if char_title != null:
		char_title.text = tr("ui_title_choose_hero")
	if char_back_btn != null:
		char_back_btn.text = tr("ui_back")
	if char_confirm_btn != null:
		var conf_key: String = "ui_title_choose_hero_start" if pending_slot > 0 else "ui_title_choose_hero_next"
		char_confirm_btn.text = tr(conf_key)
	_last_card_click_idx = -1
	_refresh_char_select_visuals()
	_update_footer_hint()
	_tween_panel_in(char_select_panel)
	if _selected_hero_idx >= 0 and _selected_hero_idx < _char_cards.size():
		_char_cards[_selected_hero_idx].grab_focus()


func _on_char_back_pressed() -> void:
	if _pending_new_slot > 0:
		_pending_new_slot = 0
		_show_slots("manage")
	else:
		_show_main()


func _on_char_confirm_pressed() -> void:
	if _pending_new_slot > 0:
		var target_slot: int = _pending_new_slot
		_pending_new_slot = 0
		start_new_game_in_slot(target_slot, _selected_hero_preset)
		return
	_came_from_char_select = true
	_show_slots("new")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	set_process(false)

	_face_atlas = _make_portrait_atlas_for_preset(GameStateStore.DEFAULT_HERO_PRESET)
	if mini_face != null:
		mini_face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mini_face.texture = _face_atlas

	if ambient_fx != null:
		ambient_fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ambient_fx.draw.connect(_draw_ambient_fx)
		if not ambient_fx.resized.is_connected(ambient_fx.queue_redraw):
			ambient_fx.resized.connect(ambient_fx.queue_redraw)
	continue_btn.pressed.connect(_on_continue_pressed)
	new_game_btn.pressed.connect(func() -> void: _show_slots("new"))
	slots_btn.pressed.connect(func() -> void: _show_slots("manage"))
	quit_btn.pressed.connect(_on_quit_pressed)
	slots_back_btn.pressed.connect(_on_slots_back_pressed)
	if char_select_panel != null:
		char_select_panel.visible = false
	_setup_modern_menu_buttons()
	if OS.has_feature("web") or OS.has_feature("mobile"):
		quit_btn.visible = false
	if EventsBus.ref != null:
		EventsBus.ref.touch_controls_toggled.connect(_on_touch_toggled)


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.touch_controls_toggled.is_connected(_on_touch_toggled):
		EventsBus.ref.touch_controls_toggled.disconnect(_on_touch_toggled)
	if ambient_fx != null and ambient_fx.resized.is_connected(ambient_fx.queue_redraw):
		ambient_fx.resized.disconnect(ambient_fx.queue_redraw)
	if _panel_tween != null and _panel_tween.is_valid():
		_panel_tween.kill()
	_panel_tween = null


func _on_touch_toggled(_on: bool) -> void:
	_update_footer_hint()


func is_open() -> bool:
	return visible


func _process(delta: float) -> void:
	_t = fmod(_t + delta, 3600.0)
	_redraw_accum += delta
	if _redraw_accum < AMBIENT_REDRAW_STEP:
		return
	var step_dt: float = _redraw_accum
	_redraw_accum = 0.0
	if ambient_fx != null:
		var vp: Viewport = get_viewport()
		if vp != null and ambient_fx.size.x > 1.0 and ambient_fx.size.y > 1.0:
			var mp: Vector2 = vp.get_mouse_position()
			var nx: float = clampf((mp.x / ambient_fx.size.x) - 0.5, -0.5, 0.5)
			var ny: float = clampf((mp.y / ambient_fx.size.y) - 0.5, -0.5, 0.5)
			_parallax_off = _parallax_off.lerp(Vector2(nx * 5.0, ny * 3.0), minf(1.0, step_dt * 4.0))
		ambient_fx.queue_redraw()
	if banner_box != null:
		banner_box.position.y = 4.0 + roundf(sin(_t * 1.6) * 1.0)


func _halo_base_center() -> Vector2:
	if banner_plank != null and ambient_fx != null and banner_plank.is_inside_tree() and banner_plank.size.x > 1.0 and banner_plank.size.y > 1.0:
		return banner_plank.get_global_rect().position + Vector2(30.0, 32.0) - ambient_fx.global_position
	return Vector2(124.0, 52.0)


func _draw_ambient_fx() -> void:
	if ambient_fx == null:
		return
	var w: float = ambient_fx.size.x
	var h: float = ambient_fx.size.y
	if w <= 0.0 or h <= 0.0:
		return
	var px_off: float = _parallax_off.x
	var py_off: float = _parallax_off.y

	# 1. Tirai gradien gelap-plum kiri ke kanan agar menu kiri terbaca tegas & sisi kanan dunia tetap cerah.
	var grad_w: float = minf(w * 0.56, 260.0)
	var strips: int = 20
	var strip_w: float = grad_w / float(strips)
	for s_i: int in strips:
		var t_g: float = 1.0 - float(s_i) / float(strips)
		var g_alpha: float = 0.78 * t_g * t_g
		ambient_fx.draw_rect(Rect2(float(s_i) * strip_w, 0.0, ceilf(strip_w) + 1.0, h), Color(0.10, 0.075, 0.135, g_alpha))

	# 2. Vignette tepi atas, bawah & kanan tipis untuk kedalaman sinematik.
	for band: int in 4:
		var alpha_v: float = 0.22 - float(band) * 0.048
		var band_col: Color = Color(0.09, 0.07, 0.12, alpha_v)
		ambient_fx.draw_rect(Rect2(0.0, float(band) * 7.0, w, 7.0), band_col)
		ambient_fx.draw_rect(Rect2(0.0, h - float(band + 1) * 7.0, w, 7.0), band_col)
		ambient_fx.draw_rect(Rect2(w - float(band + 1) * 6.0, 0.0, 6.0, h), Color(0.09, 0.07, 0.12, alpha_v * 0.65))

	# 3. Berkas sinar hangat miring (Golden Hour God Rays) dari kanan atas.
	for r_i: int in 3:
		var ray_phase: float = sin(_t * 0.45 + float(r_i) * 1.9)
		var rx: float = w * (0.58 + float(r_i) * 0.15) + ray_phase * 8.0 + px_off * 1.4
		var rw: float = 22.0 + float(r_i) * 8.0
		var r_alpha: float = (0.048 + 0.018 * absf(ray_phase))
		var ray_pts: PackedVector2Array = PackedVector2Array([
			Vector2(rx, 0.0),
			Vector2(rx + rw, 0.0),
			Vector2(rx - 54.0 + rw * 1.35, h),
			Vector2(rx - 54.0, h),
		])
		ambient_fx.draw_colored_polygon(ray_pts, Color(1.0, 0.91, 0.68, r_alpha))

	# 4. Pendar halus biru-emas di balik emblem Kristal Lumina (kiri atas).
	if not (banner_plank != null and not banner_plank.visible):
		var halo_pulse: float = 0.72 + 0.28 * sin(_t * 1.7)
		var halo_c: Vector2 = _halo_base_center() + Vector2(px_off * 0.4, py_off * 0.4)
		ambient_fx.draw_circle(halo_c, 36.0, Color(0.43, 0.83, 1.0, 0.055 * halo_pulse))
		ambient_fx.draw_circle(halo_c, 18.0, Color(0.96, 0.85, 0.56, 0.075 * halo_pulse))

	# 5. Partikel kunang-kunang emas & serpihan cahaya Kristal Lumina melayang pelan.
	for i: int in FIREFLY_COUNT:
		var seed_f: float = float(i) * 1.37 + 0.5
		var spd_y: float = 5.5 + fmod(seed_f * 3.1, 6.5)
		var px: float = fmod(seed_f * 97.0, w) + sin(_t * 0.9 + seed_f) * 8.0 + px_off * (0.6 + float(i % 3) * 0.35)
		var py: float = h - fmod(seed_f * 53.0 + _t * spd_y, h) + py_off * 0.5
		var twinkle: float = 0.35 + 0.65 * absf(sin(_t * 1.8 + seed_f * 2.3))
		var core_sz: float = 2.0 if (i % 3 == 0) else 1.0
		var is_crystal: bool = (i % 4 == 0)
		var glow_col: Color = Color(0.43, 0.83, 1.0, twinkle * 0.30) if is_crystal else Color(1.0, 0.78, 0.36, twinkle * 0.28)
		var core_col: Color = Color(0.84, 0.98, 1.0, twinkle * 0.92) if is_crystal else Color(1.0, 0.92, 0.62, twinkle * 0.90)
		ambient_fx.draw_rect(Rect2(floorf(px) - 1.0, floorf(py) - 1.0, core_sz + 2.0, core_sz + 2.0), glow_col)
		ambient_fx.draw_rect(Rect2(floorf(px), floorf(py), core_sz, core_sz), core_col)

	# 6. Daun / kelopak hangat melayang mengikuti angin dari kanan atas ke kiri bawah.
	for l_i: int in LEAF_COUNT:
		var lf: float = float(l_i) * 2.13 + 1.1
		var lx: float = w - fmod(lf * 73.0 + _t * (14.0 + float(l_i % 3) * 4.0), w + 24.0) + 12.0 + px_off
		var ly: float = fmod(lf * 41.0 + _t * (7.0 + float(l_i % 2) * 3.0), h + 16.0) - 8.0 + sin(_t * 2.2 + lf) * 4.0
		var lcol: Color = Color(0.76, 0.84, 0.44, 0.78) if (l_i % 2 == 0) else Color(0.95, 0.78, 0.46, 0.74)
		ambient_fx.draw_rect(Rect2(floorf(lx), floorf(ly), 2.0, 1.0), lcol)
		ambient_fx.draw_rect(Rect2(floorf(lx) + 1.0, floorf(ly) + 1.0, 2.0, 1.0), lcol.darkened(0.22))

	# 7. Bingkai sudut batu gading & filigri emas di 4 pojok layar (diegetic RPG cover frame).
	var m: float = 5.0
	var line_col: Color = Color(0.87, 0.77, 0.56, 0.42)
	var line_sh: Color = Color(0.114, 0.082, 0.098, 0.48)
	var c_sz: float = 26.0
	# Garis rambut tipis penghubung antar sudut
	ambient_fx.draw_line(Vector2(m + c_sz - 2.0, m + 1.5), Vector2(w - m - c_sz + 2.0, m + 1.5), line_sh, 1.0)
	ambient_fx.draw_line(Vector2(m + c_sz - 2.0, m + 0.5), Vector2(w - m - c_sz + 2.0, m + 0.5), line_col, 1.0)
	ambient_fx.draw_line(Vector2(m + c_sz - 2.0, h - m - 0.5), Vector2(w - m - c_sz + 2.0, h - m - 0.5), line_sh, 1.0)
	ambient_fx.draw_line(Vector2(m + c_sz - 2.0, h - m - 1.5), Vector2(w - m - c_sz + 2.0, h - m - 1.5), line_col, 1.0)
	ambient_fx.draw_line(Vector2(m + 0.5, m + c_sz - 2.0), Vector2(m + 0.5, h - m - c_sz + 2.0), line_col, 1.0)
	ambient_fx.draw_line(Vector2(w - m - 0.5, m + c_sz - 2.0), Vector2(w - m - 0.5, h - m - c_sz + 2.0), line_col, 1.0)

	if TITLE_CORNER_TEX != null:
		# Kiri Atas (TL)
		ambient_fx.draw_texture_rect(TITLE_CORNER_TEX, Rect2(m, m, c_sz, c_sz), false)
		# Kanan Atas (TR — mirror X)
		ambient_fx.draw_set_transform(Vector2(w - m, m), 0.0, Vector2(-1.0, 1.0))
		ambient_fx.draw_texture_rect(TITLE_CORNER_TEX, Rect2(0.0, 0.0, c_sz, c_sz), false)
		# Kiri Bawah (BL — mirror Y)
		ambient_fx.draw_set_transform(Vector2(m, h - m), 0.0, Vector2(1.0, -1.0))
		ambient_fx.draw_texture_rect(TITLE_CORNER_TEX, Rect2(0.0, 0.0, c_sz, c_sz), false)
		# Kanan Bawah (BR — mirror X+Y)
		ambient_fx.draw_set_transform(Vector2(w - m, h - m), 0.0, Vector2(-1.0, -1.0))
		ambient_fx.draw_texture_rect(TITLE_CORNER_TEX, Rect2(0.0, 0.0, c_sz, c_sz), false)
		ambient_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		if char_select_panel != null and char_select_panel.visible:
			if AudioService.ref != null:
				AudioService.ref.play_ui_id(&"ui_click")
			_on_char_back_pressed()
		elif slots_panel.visible:
			if AudioService.ref != null:
				AudioService.ref.play_ui_id(&"ui_click")
			_on_slots_back_pressed()
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_N:
			get_viewport().set_input_as_handled()
			return
		if char_select_panel != null and char_select_panel.visible and kev.pressed and not kev.echo:
			if kev.keycode == KEY_A or kev.keycode == KEY_LEFT:
				get_viewport().set_input_as_handled()
				var prev_idx: int = posmod(_selected_hero_idx - 1, GameStateStore.HERO_PRESETS.size())
				select_hero_index(prev_idx)
				if prev_idx >= 0 and prev_idx < _char_cards.size():
					_char_cards[prev_idx].grab_focus()
				return
			if kev.keycode == KEY_D or kev.keycode == KEY_RIGHT:
				get_viewport().set_input_as_handled()
				var next_idx: int = posmod(_selected_hero_idx + 1, GameStateStore.HERO_PRESETS.size())
				select_hero_index(next_idx)
				if next_idx >= 0 and next_idx < _char_cards.size():
					_char_cards[next_idx].grab_focus()
				return
			if kev.keycode == KEY_ENTER or kev.keycode == KEY_KP_ENTER or kev.keycode == KEY_SPACE:
				var f_owner: Control = get_viewport().gui_get_focus_owner()
				if f_owner != char_back_btn:
					get_viewport().set_input_as_handled()
					_on_char_confirm_pressed()
					return
		# Footer promises "[W/S] Pilih": ui_up/ui_down only cover the arrow keys, so translate
		# W/S (and arrows when nothing has focus yet) into focus navigation here.
		var nav_dir: int = 0
		if kev.keycode == KEY_W or kev.keycode == KEY_UP:
			nav_dir = -1
		elif kev.keycode == KEY_S or kev.keycode == KEY_DOWN:
			nav_dir = 1
		if nav_dir != 0 and kev.pressed:
			get_viewport().set_input_as_handled()
			_navigate_focus(nav_dir)
			return
	for act: StringName in BLOCKED_GAMEPLAY_ACTIONS:
		if event.is_action_pressed(act):
			get_viewport().set_input_as_handled()
			return


func _navigate_focus(dir: int) -> void:
	var owner_c: Control = get_viewport().gui_get_focus_owner()
	if owner_c == null or not owner_c.is_visible_in_tree() or not is_ancestor_of(owner_c):
		_focus_default_button()
		return
	var ev: InputEventAction = InputEventAction.new()
	ev.action = &"ui_up" if dir < 0 else &"ui_down"
	ev.pressed = true
	Input.parse_input_event(ev)
	var ev_up: InputEventAction = InputEventAction.new()
	ev_up.action = ev.action
	ev_up.pressed = false
	Input.parse_input_event(ev_up)


func _focus_default_button() -> void:
	if char_select_panel != null and char_select_panel.visible:
		if _selected_hero_idx >= 0 and _selected_hero_idx < _char_cards.size():
			_char_cards[_selected_hero_idx].grab_focus()
		elif char_confirm_btn != null:
			char_confirm_btn.grab_focus()
	elif slots_panel.visible:
		_focus_slot_button()
	elif not continue_btn.disabled:
		continue_btn.grab_focus()
	else:
		new_game_btn.grab_focus()


## Keyboard focus for the slot list (it is rebuilt after every confirm/delete, dropping focus).
func _focus_slot_button() -> void:
	var prefer: Array[String] = []
	if _confirm_overwrite_slot > 0:
		prefer.append("OverwriteBtn_%d" % _confirm_overwrite_slot)
	if _confirm_delete_slot > 0:
		prefer.append("DeleteBtn_%d" % _confirm_delete_slot)
	var btns: Array[Node] = slots_box.find_children("*", "Button", true, false)
	for want: String in prefer:
		for b: Node in btns:
			if b.name == want:
				(b as Button).grab_focus()
				return
	# New game: first empty slot; manage: first slot's main action.
	for b: Node in btns:
		var nm: String = String(b.name)
		if nm.begins_with("StartBtn_") or (_slot_mode != "new" and (nm.begins_with("LoadBtn_") or nm.begins_with("NewBtn_"))):
			(b as Button).grab_focus()
			return
	for b: Node in btns:
		if (b as Button).focus_mode != Control.FOCUS_NONE:
			(b as Button).grab_focus()
			return
	slots_back_btn.grab_focus()


func open_title() -> void:
	HitStop.cancel()
	visible = true
	if get_tree() != null:
		get_tree().paused = false
	set_process(DisplayServer.get_name() != "headless")
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	if AudioService.ref != null:
		AudioService.ref.set_title_mode(true)
	_set_gameplay_ui_visible(false)
	_lock_background_player(true)
	select_hero_index(0)
	_show_main()


func close_title(resume_music: bool = true, show_gameplay_ui: bool = true) -> void:
	if _panel_tween != null and _panel_tween.is_valid():
		_panel_tween.kill()
	visible = false
	set_process(false)
	_confirm_delete_slot = 0
	_confirm_overwrite_slot = 0
	_came_from_char_select = false
	_pending_new_slot = 0
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = false
	if AudioService.ref != null:
		if resume_music:
			AudioService.ref.set_title_mode(false)
		else:
			AudioService.ref.clear_title_mode_flag()
	if show_gameplay_ui:
		_set_gameplay_ui_visible(true)
	_lock_background_player(false)


func _set_gameplay_ui_visible(show_ui: bool) -> void:
	var ui_layer: Node = get_parent()
	if ui_layer == null:
		return
	var hud: CanvasItem = ui_layer.get_node_or_null(^"HUD") as CanvasItem
	if hud != null:
		hud.visible = show_ui
	var tc: CanvasItem = ui_layer.get_node_or_null(^"TouchControls") as CanvasItem
	if tc != null:
		tc.visible = show_ui and (GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled())


func _lock_background_player(locked: bool) -> void:
	if SceneService.ref == null:
		return
	var pl: Player = SceneService.ref.get_current_player() as Player
	if pl == null or not is_instance_valid(pl) or pl.state_machine == null:
		return
	if locked:
		pl.velocity = Vector2.ZERO
		pl.state_machine.transition_to(&"Locked")
	elif pl.state_machine.is_in(&"Locked"):
		pl.state_machine.transition_to(&"Idle")


func _active_save_dir() -> String:
	return save_dir_override if not save_dir_override.is_empty() else SaveService.DEFAULT_SAVE_DIR


func _update_footer_hint() -> void:
	if footer_label == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and gs.is_touch_enabled():
		footer_label.text = "Ketuk karakter lalu Lanjut" if (char_select_panel != null and char_select_panel.visible) else "Ketuk untuk memulai"
	elif char_select_panel != null and char_select_panel.visible:
		footer_label.text = "[A/D] Karakter · [Enter] Lanjut · [Esc] Kembali"
	elif slots_panel.visible:
		footer_label.text = "[W/S] Pilih · [Esc] Kembali"
	else:
		footer_label.text = "[W/S] Pilih · [Enter] Masuk"


func _tween_panel_in(ctrl: Control) -> void:
	if _panel_tween != null and _panel_tween.is_valid():
		_panel_tween.kill()
	if ctrl == null:
		return
	if DisplayServer.get_name() == "headless":
		ctrl.modulate.a = 1.0
		return
	ctrl.modulate.a = 0.0
	_panel_tween = create_tween()
	_panel_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_panel_tween.set_ignore_time_scale(true)
	_panel_tween.tween_property(ctrl, "modulate:a", 1.0, TWEEN_DUR).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _show_main() -> void:
	_confirm_delete_slot = 0
	_confirm_overwrite_slot = 0
	_came_from_char_select = false
	_pending_new_slot = 0
	if banner_plank != null:
		banner_plank.visible = true
	if sub_label != null:
		sub_label.text = SUBTITLE_TEXT
	if char_select_panel != null:
		char_select_panel.visible = false
	main_panel.visible = true
	slots_panel.visible = false
	var sdir: String = _active_save_dir()
	var latest: int = SaveService.ref.latest_used_slot(sdir) if SaveService.ref != null else 0
	if latest > 0:
		var info: Dictionary = SaveService.ref.get_slot_summary(latest, sdir)
		continue_btn.disabled = false
		continue_btn.text = "%s (Slot %d · Lv.%d)" % [tr("ui_title_continue"), latest, int(info.get("level", 1))]
		continue_btn.add_theme_color_override("font_color", COL_BTN_GOLD)
		journey_pill.visible = false
		journey_label.text = ""
		if mini_face != null:
			var p_id: StringName = StringName(str(info.get("hero_preset_id", String(GameStateStore.DEFAULT_HERO_PRESET))))
			mini_face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			mini_face.texture = _make_portrait_atlas_for_preset(p_id)
	else:
		continue_btn.disabled = true
		continue_btn.text = tr("ui_title_continue")
		continue_btn.add_theme_color_override("font_color", COL_BTN_NORMAL)
		journey_pill.visible = false
		journey_label.text = ""
	new_game_btn.text = tr("ui_title_new_game")
	slots_btn.text = tr("ui_title_slots")
	quit_btn.text = tr("ui_title_quit")
	_update_footer_hint()
	_tween_panel_in(main_panel)
	if not continue_btn.disabled:
		continue_btn.grab_focus()
	else:
		new_game_btn.grab_focus()
	_sync_menu_cursors()


func _on_slots_back_pressed() -> void:
	_show_main()


func _show_slots(mode: String) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_slot_mode = mode
	_confirm_delete_slot = 0
	_confirm_overwrite_slot = 0
	if banner_plank != null:
		banner_plank.visible = false
	if sub_label != null:
		sub_label.text = SUBTITLE_TEXT
	if char_select_panel != null:
		char_select_panel.visible = false
	main_panel.visible = false
	slots_panel.visible = true
	if mode == "new":
		slots_title.text = tr("ui_title_pick_new_slot")
	else:
		slots_title.text = tr("ui_title_slots")
	slots_back_btn.text = tr("ui_back")
	_rebuild_slots()
	_update_footer_hint()
	_tween_panel_in(slots_panel)


func _rebuild_slots() -> void:
	for ch: Node in slots_box.get_children():
		slots_box.remove_child(ch)
		ch.queue_free()
	var sdir: String = _active_save_dir()
	for slot_num: int in range(1, SaveService.MAX_SLOTS + 1):
		var info: Dictionary = SaveService.ref.get_slot_summary(slot_num, sdir) if SaveService.ref != null else {"exists": false}
		var exists: bool = bool(info.get("exists", false))
		var card: GrimoireCard = GrimoireCard.new()
		card.ink_seed = slot_num * 37 + 13
		card.set_card_padding(8.5, 5.0)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 7)
		card.add_child(row)

		var p_frame: PanelContainer = PanelContainer.new()
		p_frame.name = "PortraitFrame_%d" % slot_num
		p_frame.theme_type_variation = &"SlotPanel"
		p_frame.custom_minimum_size = Vector2(26, 26)
		p_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var p_tex: TextureRect = TextureRect.new()
		p_tex.name = "Portrait_%d" % slot_num
		if exists:
			var slot_preset: StringName = StringName(str(info.get("hero_preset_id", String(GameStateStore.DEFAULT_HERO_PRESET))))
			p_tex.texture = _make_portrait_atlas_for_preset(slot_preset)
		elif _slot_mode == "new":
			p_tex.texture = _make_portrait_atlas_for_preset(_selected_hero_preset)
		else:
			p_tex.texture = _face_atlas
		p_tex.custom_minimum_size = Vector2(17, 17)
		p_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p_tex.modulate.a = 1.0 if exists else 0.25
		p_frame.add_child(p_tex)
		row.add_child(p_frame)

		var col: VBoxContainer = VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		col.add_theme_constant_override("separation", 1)

		var hdr_lbl: Label = Label.new()
		hdr_lbl.theme_type_variation = &"HeadLabel"
		hdr_lbl.text = format_slot_header(slot_num, info)
		hdr_lbl.clip_text = true
		hdr_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		if not exists:
			hdr_lbl.add_theme_color_override("font_color", COL_MUTED)
		col.add_child(hdr_lbl)

		var det_lbl: Label = Label.new()
		det_lbl.add_theme_color_override("font_color", COL_MUTED)
		det_lbl.text = format_slot_details(info)
		det_lbl.clip_text = true
		det_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		col.add_child(det_lbl)
		row.add_child(col)

		if _slot_mode == "new":
			var start_btn: Button = Button.new()
			start_btn.name = "OverwriteBtn_%d" % slot_num if exists else "StartBtn_%d" % slot_num
			if exists:
				var ow_confirm: bool = _confirm_overwrite_slot == slot_num
				start_btn.text = "Yakin Timpa?" if ow_confirm else tr("ui_slot_overwrite")
				if ow_confirm:
					start_btn.add_theme_color_override("font_color", COL_WARN_CONFIRM)
				else:
					start_btn.theme_type_variation = &"PrimaryButton"
				start_btn.pressed.connect(func() -> void: _on_overwrite_slot_pressed(slot_num))
			else:
				start_btn.theme_type_variation = &"PrimaryButton"
				start_btn.text = tr("ui_slot_start_here")
				start_btn.pressed.connect(func() -> void: start_new_game_in_slot(slot_num))
			start_btn.custom_minimum_size = Vector2(78, 20)
			start_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(start_btn)
		else:
			if exists:
				var load_b: Button = Button.new()
				load_b.name = "LoadBtn_%d" % slot_num
				load_b.theme_type_variation = &"PrimaryButton"
				load_b.text = tr("ui_slot_play")
				load_b.custom_minimum_size = Vector2(54, 20)
				load_b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				load_b.pressed.connect(func() -> void: load_game_from_slot(slot_num))
				row.add_child(load_b)

				var del_b: Button = Button.new()
				del_b.name = "DeleteBtn_%d" % slot_num
				var del_confirm: bool = _confirm_delete_slot == slot_num
				del_b.text = "Yakin?" if del_confirm else tr("ui_slot_delete")
				if del_confirm:
					del_b.add_theme_color_override("font_color", COL_WARN_CONFIRM)
				del_b.custom_minimum_size = Vector2(44, 20)
				del_b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				del_b.pressed.connect(func() -> void: _on_delete_slot(slot_num))
				row.add_child(del_b)
			else:
				var new_b: Button = Button.new()
				new_b.name = "NewBtn_%d" % slot_num
				new_b.theme_type_variation = &"PrimaryButton"
				new_b.text = tr("ui_slot_start_here")
				new_b.custom_minimum_size = Vector2(76, 20)
				new_b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				new_b.pressed.connect(func() -> void: start_new_game_in_slot(slot_num))
				row.add_child(new_b)

		slots_box.add_child(card)
	call_deferred(&"_focus_slot_button")


func _on_continue_pressed() -> void:
	if SaveService.ref == null:
		return
	var latest: int = SaveService.ref.latest_used_slot(_active_save_dir())
	if latest > 0:
		load_game_from_slot(latest)


func load_game_from_slot(slot: int) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if SaveService.ref == null or not SaveService.ref.load_slot(slot, _active_save_dir()):
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_load_failed"))
		return
	close_title(false)
	if EventsBus.ref != null:
		if SaveService.ref.last_load_recovered_from_backup:
			EventsBus.ref.notification_requested.emit("Data dipulihkan dari cadangan (Slot %d)" % slot)
		else:
			EventsBus.ref.notification_requested.emit("%s (Slot %d)" % [tr("msg_loaded"), slot])
	if SceneService.ref != null and GameStateStore.ref != null:
		SceneService.ref.change_map(GameStateStore.ref.current_map, GameStateStore.ref.spawn_id, true)


func _on_overwrite_slot_pressed(slot: int) -> void:
	if _confirm_overwrite_slot != slot:
		if AudioService.ref != null:
			AudioService.ref.play_ui_id(&"ui_click")
		_confirm_overwrite_slot = slot
		_confirm_delete_slot = 0
		_rebuild_slots()
		return
	_confirm_overwrite_slot = 0
	start_new_game_in_slot(slot)


func start_new_game_in_slot(slot: int, hero_preset: StringName = &"") -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	var chosen_preset: StringName = hero_preset if GameStateStore.is_valid_hero_preset(hero_preset) else _selected_hero_preset
	if not GameStateStore.is_valid_hero_preset(chosen_preset):
		chosen_preset = GameStateStore.DEFAULT_HERO_PRESET
	var will_start_prolog: bool = StoryManager.ref != null and SceneService.ref != null
	if GameStateStore.ref != null:
		GameStateStore.ref.reset()
		GameStateStore.ref.set_hero_preset(chosen_preset)
		GameStateStore.ref.flags["prolog_started"] = true
		GameStateStore.ref.current_map = "res://maps/village.tscn"
	var sdir: String = _active_save_dir()
	if SaveService.ref != null:
		if sdir == SaveService.DEFAULT_SAVE_DIR:
			SaveService.ref.active_slot = clampi(slot, 1, SaveService.MAX_SLOTS)
	close_title(false, not will_start_prolog)
	if SaveService.ref != null:
		SaveService.ref.save_slot(slot, sdir)
	# A new adventure opens with the prologue (stranded at the riverbank), not the village sandbox.
	if will_start_prolog:
		StoryManager.ref.start_prolog()
	elif SceneService.ref != null:
		SceneService.ref.change_map(GameStateStore.DEFAULT_MAP, GameStateStore.DEFAULT_SPAWN, true)


func _on_delete_slot(slot: int) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if _confirm_delete_slot != slot:
		_confirm_delete_slot = slot
		_confirm_overwrite_slot = 0
		_rebuild_slots()
		return
	_confirm_delete_slot = 0
	if SaveService.ref != null:
		SaveService.ref.delete_slot(slot, _active_save_dir())
	_rebuild_slots()


func _on_quit_pressed() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	get_tree().quit()

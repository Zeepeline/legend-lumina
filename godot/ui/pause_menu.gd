class_name PauseMenu
extends Control

const MC_PIXEL_SKIN: String = "hero_arka_v7"
const HERO_TEX_MC2: Texture2D = preload("res://assets/rig/hero_arka_v7/sheet.png")
const HERO_TEX_SLAVE: Texture2D = HERO_TEX_MC2
const TEX_TOGGLE_ON: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_toggle_on.png")
const TEX_TOGGLE_OFF: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_toggle_off.png")
const TEX_DIVIDER: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_divider.png")
const TWEEN_DUR: float = 0.14

# Permukaan Dark Plum-Slate tenang untuk tombol pengaturan & sekunder (Single-Accent CTA: hanya Lanjutkan yang emas)
const COL_DARK_BG_NORMAL: Color = Color(0.169, 0.129, 0.157, 1.0)       # #2b2128
const COL_DARK_BG_HOVER: Color = Color(0.231, 0.176, 0.212, 1.0)        # #3b2d36
const COL_DARK_BG_PRESSED: Color = Color(0.133, 0.098, 0.125, 1.0)      # #221920
const COL_DARK_BG_DISABLED: Color = Color(0.169, 0.129, 0.157, 0.65)
const COL_DARK_BORDER_NORMAL: Color = Color(0.431, 0.369, 0.404, 1.0)   # #6e5e67
const COL_DARK_BORDER_HOVER: Color = Color(0.620, 0.545, 0.525, 1.0)    # #9e8b86
const COL_DARK_BORDER_PRESSED: Color = Color(0.353, 0.294, 0.329, 1.0)  # #5a4b54
const COL_DARK_BORDER_DISABLED: Color = Color(0.431, 0.369, 0.404, 0.50)
const COL_DARK_FOCUS_RING: Color = Color(0.949, 0.792, 0.455, 0.90)     # #f2ca74
const COL_DARK_SHADOW: Color = Color(0.078, 0.051, 0.067, 0.45)

const COL_TOGGLE_ON: Color = Color(0.969, 0.933, 0.847, 1.0)            # #f7eed8 (kontras >13:1 di #2b2128)
const COL_TOGGLE_OFF: Color = Color(0.855, 0.816, 0.753, 1.0)           # #dad0c0 (kontras >10:1 di #2b2128)
const COL_DARK_FONT_HOVER: Color = Color(1.000, 0.969, 0.882, 1.0)      # #fff7e1
const COL_DARK_FONT_FOCUS: Color = Color(1.000, 0.953, 0.812, 1.0)      # #fff3cf
const COL_DARK_FONT_PRESSED: Color = Color(0.925, 0.886, 0.800, 1.0)    # #ece2cc
const COL_DARK_FONT_DISABLED: Color = Color(0.675, 0.620, 0.600, 0.85)

const BLOCKING_MODAL_NAMES: Array[StringName] = [
	&"InventoryMenu",
	&"ShopMenu",
	&"WorldMapMenu",
	&"JournalMenu",
	&"CookingMenu",
	&"QuestOfferModal",
	&"CaravanModal",
	&"TitleScreen",
]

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

@onready var root_panel: Control = %Root
@onready var panel_box: PanelContainer = %Panel
@onready var title_label: Label = %TitleLabel
@onready var close_btn: BaseButton = %CloseBtn
@onready var session_portrait: TextureRect = %SessionPortrait
@onready var session_name_label: Label = %SessionNameLabel
@onready var session_loc_label: Label = %SessionLocLabel
@onready var session_meta_label: Label = %SessionMetaLabel
@onready var slot_preview_label: Label = %SlotPreviewLabel
@onready var to_title_btn: Button = %ToTitleBtn
@onready var resume_btn: Button = %ResumeBtn
@onready var slot_btn: Button = %SlotBtn
@onready var save_btn: Button = %SaveBtn
@onready var load_btn: Button = %LoadBtn
@onready var skin_btn: Button = %SkinBtn
@onready var relaxed_btn: Button = %RelaxedBtn
@onready var touch_btn: Button = %TouchBtn
@onready var aim_btn: Button = %AimBtn
@onready var quest_compass_btn: Button = %QuestCompassBtn
@onready var _minimap_btn: Button = %MinimapBtn
@onready var visual_quality_btn: Button = %VisualQualityBtn
@onready var camera_zoom_btn: Button = %CameraZoomBtn
@onready var camera_feel_btn: Button = %CameraFeelBtn
@onready var fullscreen_btn: Button = %FullscreenBtn
@onready var music_vol_btn: Button = %MusicVolBtn
@onready var sfx_vol_btn: Button = %SfxVolBtn
@onready var music_bar: HudGradientBar = %MusicBar
@onready var sfx_bar: HudGradientBar = %SfxBar
@onready var _start_story_btn: Button = %StartStoryBtn

var _portrait_atlas: AtlasTexture = null
var _portrait_look: CharacterAppearance = null
var _portrait_skin: String = ""
var _portrait_v2_tex: Texture2D = null
var _open_tween: Tween = null
var _toggle_switches: Dictionary = {}
var _dragging_music: bool = false
var _dragging_sfx: bool = false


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


## Memformat teks pratinjau ringkas slot simpanan dari SaveService.get_slot_summary().
static func format_slot_preview(slot: int, info: Dictionary) -> String:
	if not bool(info.get("exists", false)):
		return "Slot %d · %s" % [slot, TranslationServer.translate("ui_slot_empty")]
	var lv: int = maxi(1, int(info.get("level", 1)))
	var loc_path: String = str(info.get("location", ""))
	var loc: String = ""
	if not loc_path.is_empty():
		var stem_id: StringName = StringName(loc_path.get_file().get_basename().strip_edges())
		if LOCATION_NAMES.has(stem_id):
			loc = str(LOCATION_NAMES[stem_id])
	if loc.is_empty():
		loc = str(info.get("location_name", "")).replace("\u2013", "-")
		if loc == "Desa Peternakan":
			loc = "Desa Ternak"
	if loc.is_empty():
		loc = location_display_name(loc_path if not loc_path.is_empty() else GameStateStore.DEFAULT_MAP)
	var bak: String = " [Cadangan]" if bool(info.get("from_backup", false)) else ""
	return "Slot %d · Lv.%d %s%s" % [slot, lv, loc, bak]


## Memformat baris meta sesi (emas, hari, dan jam) dengan glyph aman lumina_pixel.fnt.
static func format_session_meta(gold: int, world_day: int, world_hour: float) -> String:
	var h: int = clampi(int(floorf(world_hour)), 0, 23)
	var m: int = clampi(int(floorf((world_hour - floorf(world_hour)) * 60.0)), 0, 59)
	return "%d G · H%d %02d:%02d" % [maxi(0, gold), maxi(1, world_day), h, m]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	_refresh_session_portrait()

	var portrait_frame: PanelContainer = session_portrait.get_parent() as PanelContainer
	if portrait_frame != null:
		var pf_sb: StorybookStyleBox = StorybookStyleBox.create(&"portrait_ivory", 71)
		pf_sb.draw_shadow = false
		pf_sb.content_margin_left = 4.0
		pf_sb.content_margin_right = 4.0
		pf_sb.content_margin_top = 4.0
		pf_sb.content_margin_bottom = 4.0
		portrait_frame.add_theme_stylebox_override("panel", pf_sb)
	if panel_box != null:
		var pb_base: StyleBox = panel_box.get_theme_stylebox("panel", "PanelContainer")
		if pb_base != null:
			var pb_sb: StyleBox = pb_base.duplicate()
			pb_sb.content_margin_left = 15.0
			pb_sb.content_margin_right = 13.0
			pb_sb.content_margin_top = 9.0
			pb_sb.content_margin_bottom = 10.0
			panel_box.add_theme_stylebox_override("panel", pb_sb)
	var card_base: StyleBox = get_theme_stylebox("panel", "ParchmentPanel")
	if card_base != null:
		var card_sb: StyleBox = card_base.duplicate()
		card_sb.content_margin_left = 14.0
		card_sb.content_margin_right = 12.0
		card_sb.content_margin_top = 8.0
		card_sb.content_margin_bottom = 9.0
		for cname: String in [
			"Center/Root/Panel/MainHBox/Left",
			"Center/Root/Panel/MainHBox/Left/VBox/SessionCard",
			"Center/Root/Panel/MainHBox/Left/VBox/SaveCard",
			"Center/Root/Panel/MainHBox/Right/GameplayCard",
			"Center/Root/Panel/MainHBox/Right/DisplayCard",
			"Center/Root/Panel/MainHBox/Right/AudioCard",
		]:
			var pc: PanelContainer = get_node_or_null(cname) as PanelContainer
			if pc != null:
				pc.add_theme_stylebox_override("panel", card_sb)

	_apply_compact_button_styles()
	_setup_toggle_switches()
	_setup_interactive_audio_bars()
	GrimoireOrnaments.attach_panel_vines(root_panel, panel_box, true)

	close_btn.focus_mode = Control.FOCUS_ALL
	_setup_close_button_feedback()
	_wire_audio_focus_neighbors()

	resume_btn.pressed.connect(_close)
	close_btn.pressed.connect(_close)
	slot_btn.pressed.connect(_on_cycle_slot)
	to_title_btn.pressed.connect(_on_return_to_title)
	save_btn.pressed.connect(_on_save)
	load_btn.pressed.connect(_on_load)
	skin_btn.pressed.connect(_on_switch_skin)
	relaxed_btn.pressed.connect(_on_toggle_relaxed)
	touch_btn.pressed.connect(_on_toggle_touch)
	aim_btn.pressed.connect(_on_toggle_aim)
	quest_compass_btn.pressed.connect(_on_toggle_quest_compass)
	_minimap_btn.pressed.connect(_on_toggle_minimap)
	visual_quality_btn.pressed.connect(_on_toggle_visual_quality)
	camera_zoom_btn.pressed.connect(_on_toggle_camera_zoom)
	camera_feel_btn.pressed.connect(_on_cycle_camera_feel)
	fullscreen_btn.pressed.connect(_on_toggle_fullscreen)
	music_vol_btn.pressed.connect(_on_cycle_music_vol)
	sfx_vol_btn.pressed.connect(_on_cycle_sfx_vol)
	_start_story_btn.pressed.connect(_on_start_story)

	if not resized.is_connected(_sync_responsive_layout):
		resized.connect(_sync_responsive_layout)
	if root_panel != null and not root_panel.resized.is_connected(_sync_root_pivot):
		root_panel.resized.connect(_sync_root_pivot)
	if EventsBus.ref != null and not EventsBus.ref.skin_changed.is_connected(_on_skin_changed):
		EventsBus.ref.skin_changed.connect(_on_skin_changed)
	_sync_responsive_layout()
	_refresh_labels()


func _exit_tree() -> void:
	_dragging_music = false
	_dragging_sfx = false
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null
	if resized.is_connected(_sync_responsive_layout):
		resized.disconnect(_sync_responsive_layout)
	if root_panel != null and is_instance_valid(root_panel) and root_panel.resized.is_connected(_sync_root_pivot):
		root_panel.resized.disconnect(_sync_root_pivot)
	if EventsBus.ref != null and EventsBus.ref.skin_changed.is_connected(_on_skin_changed):
		EventsBus.ref.skin_changed.disconnect(_on_skin_changed)


func _sync_root_pivot() -> void:
	if root_panel == null:
		return
	root_panel.pivot_offset_ratio = Vector2.ZERO
	var eff_sz: Vector2 = root_panel.size if (root_panel.size.x > 0.0 and root_panel.size.y > 0.0) else root_panel.custom_minimum_size
	root_panel.pivot_offset = (eff_sz * 0.5).floor()


func _sync_responsive_layout() -> void:
	if root_panel == null:
		return
	var eff_w: float = size.x
	if is_inside_tree():
		var vp_w: float = get_viewport_rect().size.x
		if vp_w > 0.0:
			eff_w = vp_w
	if eff_w <= 0.0:
		eff_w = 480.0
	var target_w: float = 462.0
	if eff_w > 484.0:
		target_w = float(int(clampf(eff_w - 76.0, 462.0, 496.0)) & ~1)
	var target_min: Vector2 = Vector2(target_w, 252.0)
	if not root_panel.custom_minimum_size.is_equal_approx(target_min):
		root_panel.custom_minimum_size = target_min
	_sync_root_pivot()


func _on_skin_changed(_id: StringName) -> void:
	if visible:
		_refresh_labels()


func _make_dark_plum_box(
	bg_col: Color,
	border_col: Color,
	pad_l: float,
	pad_r: float,
	pad_t: float,
	pad_b: float,
	with_shadow: bool
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(1)
	sb.corner_detail = 1
	sb.anti_aliasing = false
	sb.content_margin_left = pad_l
	sb.content_margin_right = pad_r
	sb.content_margin_top = pad_t
	sb.content_margin_bottom = pad_b
	if with_shadow:
		sb.shadow_color = COL_DARK_SHADOW
		sb.shadow_size = 1
		sb.shadow_offset = Vector2(0.0, 1.0)
	return sb


func _build_dark_plum_styles(pad_l: float, pad_r: float, top_y: float, bot_y: float, pressed_y: float) -> Dictionary:
	var focus_sb: StyleBoxFlat = StyleBoxFlat.new()
	focus_sb.draw_center = false
	focus_sb.border_color = COL_DARK_FOCUS_RING
	focus_sb.set_border_width_all(1)
	focus_sb.set_corner_radius_all(1)
	focus_sb.corner_detail = 1
	focus_sb.anti_aliasing = false
	return {
		"normal": _make_dark_plum_box(COL_DARK_BG_NORMAL, COL_DARK_BORDER_NORMAL, pad_l, pad_r, top_y, bot_y, true),
		"hover": _make_dark_plum_box(COL_DARK_BG_HOVER, COL_DARK_BORDER_HOVER, pad_l, pad_r, top_y, bot_y, true),
		"pressed": _make_dark_plum_box(COL_DARK_BG_PRESSED, COL_DARK_BORDER_PRESSED, pad_l, pad_r, pressed_y, pressed_y, false),
		"hover_pressed": _make_dark_plum_box(COL_DARK_BG_PRESSED, COL_DARK_BORDER_PRESSED, pad_l, pad_r, pressed_y, pressed_y, false),
		"disabled": _make_dark_plum_box(COL_DARK_BG_DISABLED, COL_DARK_BORDER_DISABLED, pad_l, pad_r, top_y, bot_y, false),
		"focus": focus_sb,
	}


func _apply_dark_font_colors(btn: Button) -> void:
	if btn == null:
		return
	btn.add_theme_color_override("font_color", COL_TOGGLE_ON)
	btn.add_theme_color_override("font_hover_color", COL_DARK_FONT_HOVER)
	btn.add_theme_color_override("font_focus_color", COL_DARK_FONT_FOCUS)
	btn.add_theme_color_override("font_pressed_color", COL_DARK_FONT_PRESSED)
	btn.add_theme_color_override("font_hover_pressed_color", COL_DARK_FONT_PRESSED)
	btn.add_theme_color_override("font_disabled_color", COL_DARK_FONT_DISABLED)


func _build_button_styles(pad_x: float, top_y: float, bot_y: float, pressed_y: float, theme_type: String = "Button") -> Dictionary:
	var out: Dictionary = {}
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var base_sb: StyleBox = get_theme_stylebox(st, theme_type)
		if base_sb == null and st == "hover_pressed":
			base_sb = get_theme_stylebox("pressed", theme_type)
		if base_sb != null:
			var dup_sb: StyleBox = base_sb.duplicate()
			var is_pressed: bool = st == "pressed" or st == "hover_pressed"
			dup_sb.content_margin_left = pad_x
			dup_sb.content_margin_right = pad_x
			dup_sb.content_margin_top = pressed_y if is_pressed else top_y
			dup_sb.content_margin_bottom = pressed_y if is_pressed else bot_y
			out[st] = dup_sb
	return out


func _apply_styles_to_buttons(buttons: Array[Button], styles: Dictionary, min_h: float = 18.0, dark_text: bool = false) -> void:
	if styles.is_empty():
		return
	for btn: Button in buttons:
		if btn == null:
			continue
		btn.custom_minimum_size.y = maxf(floorf(btn.custom_minimum_size.y), min_h)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for st: String in styles.keys():
			btn.add_theme_stylebox_override(st, styles[st] as StyleBox)
		if dark_text:
			_apply_dark_font_colors(btn)


func _apply_compact_button_styles() -> void:
	var dark_wide_styles: Dictionary = _build_dark_plum_styles(5.0, 5.0, 2.0, 3.0, 2.5)
	var dark_toggle_styles: Dictionary = _build_dark_plum_styles(6.0, 28.0, 2.0, 3.0, 2.5)
	var dark_compact_styles: Dictionary = _build_dark_plum_styles(5.0, 5.0, 2.0, 3.0, 2.5)
	var primary_styles: Dictionary = _build_button_styles(12.0, 3.0, 5.0, 4.0, "PrimaryButton")

	var secondary_targets: Array[Button] = [
		_start_story_btn, to_title_btn,
		skin_btn, visual_quality_btn, camera_zoom_btn, camera_feel_btn, music_vol_btn, sfx_vol_btn,
	]
	_apply_styles_to_buttons(secondary_targets, dark_wide_styles, 16.0, true)

	var toggle_targets: Array[Button] = [
		relaxed_btn, touch_btn, aim_btn, quest_compass_btn, _minimap_btn, fullscreen_btn,
	]
	_apply_styles_to_buttons(toggle_targets, dark_toggle_styles, 16.0, true)

	var save_row_targets: Array[Button] = [slot_btn, save_btn, load_btn]
	_apply_styles_to_buttons(save_row_targets, dark_compact_styles, 16.0, true)
	if slot_btn != null:
		slot_btn.custom_minimum_size = Vector2(43.0, 16.0)

	# Single-Accent CTA: hanya Lanjutkan (resume_btn) yang memakai tombol terang emas PrimaryButton
	if resume_btn != null:
		_apply_styles_to_buttons([resume_btn], primary_styles, 21.0, false)


func _setup_toggle_switches() -> void:
	_toggle_switches.clear()
	var toggle_btns: Array[Button] = [
		relaxed_btn, touch_btn, aim_btn, quest_compass_btn, _minimap_btn, fullscreen_btn,
	]
	for btn: Button in toggle_btns:
		if btn == null:
			continue
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.clip_text = true
		btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var existing: TextureRect = btn.get_node_or_null("ToggleSwitch") as TextureRect
		var sw: TextureRect = existing if existing != null else TextureRect.new()
		if existing == null:
			sw.name = "ToggleSwitch"
			btn.add_child(sw)
		sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sw.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sw.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sw.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		sw.anchor_left = 1.0
		sw.anchor_right = 1.0
		sw.anchor_top = 0.5
		sw.anchor_bottom = 0.5
		sw.offset_left = -30.0
		sw.offset_right = -4.0
		sw.offset_top = -6.0
		sw.offset_bottom = 6.0
		sw.texture = TEX_TOGGLE_OFF
		_toggle_switches[btn] = sw
		if not btn.button_down.is_connected(_on_toggle_btn_press_visual):
			btn.button_down.connect(_on_toggle_btn_press_visual.bind(btn, true))
		if not btn.button_up.is_connected(_on_toggle_btn_press_visual):
			btn.button_up.connect(_on_toggle_btn_press_visual.bind(btn, false))
		if not btn.mouse_exited.is_connected(_on_toggle_btn_press_visual):
			btn.mouse_exited.connect(_on_toggle_btn_press_visual.bind(btn, false))


func _on_toggle_btn_press_visual(btn: Button, is_down: bool) -> void:
	if btn == null or not _toggle_switches.has(btn):
		return
	var sw: TextureRect = _toggle_switches[btn] as TextureRect
	if sw == null:
		return
	var dy: float = 1.0 if is_down else 0.0
	sw.offset_top = -6.0 + dy
	sw.offset_bottom = 6.0 + dy


func _setup_interactive_audio_bars() -> void:
	if music_bar != null:
		music_bar.custom_minimum_size.y = maxf(7.0, floorf(music_bar.custom_minimum_size.y))
		music_bar.mouse_filter = Control.MOUSE_FILTER_STOP
		music_bar.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		music_bar.tooltip_text = "Klik atau geser untuk mengatur volume musik (0-100%)"
		if not music_bar.gui_input.is_connected(_on_audio_bar_gui_input):
			music_bar.gui_input.connect(_on_audio_bar_gui_input.bind(true))
	if sfx_bar != null:
		sfx_bar.custom_minimum_size.y = maxf(7.0, floorf(sfx_bar.custom_minimum_size.y))
		sfx_bar.mouse_filter = Control.MOUSE_FILTER_STOP
		sfx_bar.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		sfx_bar.tooltip_text = "Klik atau geser untuk mengatur volume SFX (0-100%)"
		if not sfx_bar.gui_input.is_connected(_on_audio_bar_gui_input):
			sfx_bar.gui_input.connect(_on_audio_bar_gui_input.bind(false))


func _on_audio_bar_gui_input(event: InputEvent, is_music: bool) -> void:
	var bar: HudGradientBar = music_bar if is_music else sfx_bar
	if bar == null or GameStateStore.ref == null:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if is_music:
					_dragging_music = true
				else:
					_dragging_sfx = true
				_apply_audio_bar_x(is_music, mb.position.x, true)
			else:
				var was_dragging: bool = _dragging_music if is_music else _dragging_sfx
				if is_music:
					_dragging_music = false
				else:
					_dragging_sfx = false
				if was_dragging and not is_music and AudioService.ref != null:
					AudioService.ref.play_ui_id(&"ui_click")
			bar.accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_step_audio_bar(is_music, 0.05)
			bar.accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_step_audio_bar(is_music, -0.05)
			bar.accept_event()
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var is_dragging: bool = _dragging_music if is_music else _dragging_sfx
		if is_dragging:
			if (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
				_apply_audio_bar_x(is_music, mm.position.x, false)
				bar.accept_event()
			else:
				if is_music:
					_dragging_music = false
				else:
					_dragging_sfx = false
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			if is_music:
				_dragging_music = true
			else:
				_dragging_sfx = true
			_apply_audio_bar_x(is_music, st.position.x, true)
		else:
			if is_music:
				_dragging_music = false
			else:
				_dragging_sfx = false
		bar.accept_event()
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		_apply_audio_bar_x(is_music, sd.position.x, false)
		bar.accept_event()


func _apply_audio_bar_x(is_music: bool, local_x: float, play_sfx: bool) -> void:
	var bar: HudGradientBar = music_bar if is_music else sfx_bar
	var gs: GameStateStore = GameStateStore.ref
	if bar == null or gs == null:
		return
	var inner_w: float = maxf(1.0, bar.size.x - 6.0)
	var raw_ratio: float = clampf((local_x - 2.0) / inner_w, 0.0, 1.0)
	var snapped_pct: int = clampi(roundi(raw_ratio * 20.0) * 5, 0, 100)
	var next_vol: float = float(snapped_pct) / 100.0
	var cur_vol: float = gs.music_volume if is_music else gs.sfx_volume
	if not is_equal_approx(next_vol, cur_vol):
		if is_music:
			gs.set_music_volume(next_vol)
			if AudioService.ref != null:
				AudioService.ref.set_bus_volume(&"Music", next_vol)
		else:
			gs.set_sfx_volume(next_vol)
			if AudioService.ref != null:
				AudioService.ref.set_sfx_volume(next_vol)
		_refresh_labels()
	if play_sfx and AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")


func _step_audio_bar(is_music: bool, delta_vol: float) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var cur_vol: float = gs.music_volume if is_music else gs.sfx_volume
	var next_pct: int = clampi(roundi(clampf(cur_vol + delta_vol, 0.0, 1.0) * 20.0) * 5, 0, 100)
	var next_vol: float = clampf(float(next_pct) / 100.0, 0.0, 1.0)
	if is_music:
		gs.set_music_volume(next_vol)
		if AudioService.ref != null:
			AudioService.ref.set_bus_volume(&"Music", next_vol)
	else:
		gs.set_sfx_volume(next_vol)
		if AudioService.ref != null:
			AudioService.ref.set_sfx_volume(next_vol)
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_refresh_labels()


func _wire_audio_focus_neighbors() -> void:
	if music_vol_btn == null or sfx_vol_btn == null:
		return
	if camera_feel_btn != null:
		camera_feel_btn.focus_neighbor_bottom = camera_feel_btn.get_path_to(music_vol_btn)
		music_vol_btn.focus_neighbor_top = music_vol_btn.get_path_to(camera_feel_btn)
	music_vol_btn.focus_neighbor_bottom = music_vol_btn.get_path_to(sfx_vol_btn)
	sfx_vol_btn.focus_neighbor_top = sfx_vol_btn.get_path_to(music_vol_btn)
	if to_title_btn != null:
		sfx_vol_btn.focus_neighbor_bottom = sfx_vol_btn.get_path_to(to_title_btn)


func _is_music_volume_focused(focused: Control) -> bool:
	return focused != null and (focused == music_vol_btn or focused == music_bar)


func _is_sfx_volume_focused(focused: Control) -> bool:
	return focused != null and (focused == sfx_vol_btn or focused == sfx_bar)


func _try_handle_volume_gamepad_step(event: InputEvent) -> bool:
	if not visible or not is_inside_tree():
		return false
	var focused: Control = get_viewport().gui_get_focus_owner()
	var on_music: bool = _is_music_volume_focused(focused)
	var on_sfx: bool = _is_sfx_volume_focused(focused)
	if not on_music and not on_sfx:
		return false
	if event.is_action_pressed(&"ui_left", true):
		get_viewport().set_input_as_handled()
		_step_audio_bar(on_music, -0.05)
		return true
	if event.is_action_pressed(&"ui_right", true):
		get_viewport().set_input_as_handled()
		_step_audio_bar(on_music, 0.05)
		return true
	return false


func _input(event: InputEvent) -> void:
	if visible:
		_try_handle_volume_gamepad_step(event)


func _has_blocking_ui_open() -> bool:
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return true
	if StoryManager.ref != null and StoryManager.ref.is_modal_open():
		return true
	var ui_layer: Node = get_parent()
	if ui_layer != null:
		for modal_name: StringName in BLOCKING_MODAL_NAMES:
			var modal_node: CanvasItem = ui_layer.get_node_or_null(NodePath(modal_name)) as CanvasItem
			if modal_node != null and modal_node.visible:
				return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if visible and _try_handle_volume_gamepad_step(event):
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo:
			var is_f11: bool = kev.keycode == KEY_F11
			var is_alt_enter: bool = (kev.keycode == KEY_ENTER or kev.keycode == KEY_KP_ENTER) and kev.alt_pressed
			var is_mac_fs: bool = kev.keycode == KEY_F and kev.meta_pressed and kev.ctrl_pressed
			if is_f11 or is_alt_enter or is_mac_fs:
				get_viewport().set_input_as_handled()
				_on_toggle_fullscreen()
				return
	var scene_busy: bool = SceneService.ref != null and SceneService.ref.is_busy()
	# Saat DialogueBox aktif, tahan pintasan modal/jeda agar tidak menumpuk di atas dialog.
	if not visible and DialogueBox.ref != null and DialogueBox.ref.is_open():
		if (
			event.is_action_pressed(&"pause")
			or event.is_action_pressed(&"inventory")
			or event.is_action_pressed(&"journal")
			or event.is_action_pressed(&"world_map")
		):
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed(&"pause") and not scene_busy:
		if visible:
			get_viewport().set_input_as_handled()
			_close()
		elif not get_tree().paused and not _has_blocking_ui_open():
			get_viewport().set_input_as_handled()
			_open()
	elif visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _open() -> void:
	HitStop.cancel()
	_sync_responsive_layout()
	_refresh_labels()
	visible = true
	if get_tree() != null:
		get_tree().paused = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_refresh_close_btn_visual()
	_play_open_tween()
	if resume_btn != null and is_visible_in_tree():
		resume_btn.grab_focus()


func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if root_panel == null:
		return
	_sync_root_pivot()
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		root_panel.scale = Vector2.ONE
		root_panel.modulate.a = 1.0
		return
	root_panel.scale = Vector2(0.95, 0.95)
	root_panel.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_ignore_time_scale(true)
	_open_tween.set_parallel(true)
	_open_tween.tween_property(root_panel, "scale", Vector2.ONE, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(root_panel, "modulate:a", 1.0, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _close() -> void:
	_dragging_music = false
	_dragging_sfx = false
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if root_panel != null:
		root_panel.scale = Vector2.ONE
		root_panel.modulate.a = 1.0
	_refresh_close_btn_visual()
	if not visible:
		return
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	visible = false
	if get_tree() != null:
		get_tree().paused = false


func _setup_close_button_feedback() -> void:
	if close_btn == null:
		return
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.mouse_entered.connect(_refresh_close_btn_visual)
	close_btn.mouse_exited.connect(_refresh_close_btn_visual)
	close_btn.focus_entered.connect(_refresh_close_btn_visual)
	close_btn.focus_exited.connect(_refresh_close_btn_visual)
	close_btn.button_down.connect(_refresh_close_btn_visual)
	close_btn.button_up.connect(_refresh_close_btn_visual)
	_refresh_close_btn_visual()


func _refresh_close_btn_visual() -> void:
	if close_btn == null:
		return
	close_btn.pivot_offset = Vector2.ZERO
	close_btn.pivot_offset_ratio = Vector2(0.5, 0.5)
	if close_btn.button_pressed:
		close_btn.modulate = Color(0.86, 0.82, 0.78, 1.0)
		close_btn.scale = Vector2(0.92, 0.92)
	elif close_btn.is_hovered() or close_btn.has_focus():
		close_btn.modulate = Color(1.14, 1.10, 1.04, 1.0)
		close_btn.scale = Vector2(1.06, 1.06)
	else:
		close_btn.modulate = Color.WHITE
		close_btn.scale = Vector2.ONE


func _apply_toggle_tint(btn: Button, is_on: bool) -> void:
	if btn == null:
		return
	btn.add_theme_color_override("font_color", COL_TOGGLE_ON if is_on else COL_TOGGLE_OFF)


func _clean_toggle_label(raw_template: String, fallback: String) -> String:
	var cleaned: String = raw_template.replace("%s", "").strip_edges()
	var colon_idx: int = cleaned.find(":")
	if colon_idx > 0:
		cleaned = cleaned.substr(0, colon_idx).strip_edges()
	cleaned = cleaned.replace("\u2013", "-")
	return cleaned if not cleaned.is_empty() else fallback


func _set_toggle_state(btn: Button, label: String, is_on: bool) -> void:
	if btn == null:
		return
	btn.text = label
	_apply_toggle_tint(btn, is_on)
	btn.tooltip_text = "%s: %s" % [label, tr("ui_on" if is_on else "ui_off")]
	if _toggle_switches.has(btn):
		var sw: TextureRect = _toggle_switches[btn] as TextureRect
		if sw != null:
			sw.texture = TEX_TOGGLE_ON if is_on else TEX_TOGGLE_OFF


func _refresh_session_portrait() -> void:
	if session_portrait == null:
		return
	session_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var gs: GameStateStore = GameStateStore.ref
	var skin_name: String = gs.get_player_rig_skin() if gs != null else MC_PIXEL_SKIN
	var look: CharacterAppearance = gs.visible_appearance() if gs != null else GameStateStore.default_appearance_for(GameStateStore.DEFAULT_HERO_PRESET)
	if skin_name == _portrait_skin and _portrait_look != null and look != null and look.same_as(_portrait_look) and _portrait_v2_tex != null:
		session_portrait.texture = _portrait_v2_tex
		return
	var v2_tex: Texture2D = V2Portrait.for_player(look, skin_name == MC_PIXEL_SKIN) if look != null else null
	if v2_tex != null:
		_portrait_look = look.copy()
		_portrait_skin = skin_name
		_portrait_v2_tex = v2_tex
		session_portrait.texture = v2_tex
		return
	_portrait_look = null
	_portrait_skin = ""
	_portrait_v2_tex = null
	if _portrait_atlas == null:
		_portrait_atlas = AtlasTexture.new()
	var tex: Texture2D = GameStateStore.get_hero_sheet_for_skin(skin_name)
	var fallback_tex: Texture2D = HERO_TEX_MC2 if (gs != null and gs.skin_id == &"mc2") else HERO_TEX_SLAVE
	_portrait_atlas.atlas = tex if tex != null else fallback_tex
	_portrait_atlas.region = PixelKitRig.get_skin_portrait_rect(skin_name)
	session_portrait.texture = _portrait_atlas


func _refresh_labels() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	title_label.text = tr("ui_pause_title")
	to_title_btn.text = tr("ui_to_title")
	resume_btn.text = tr("ui_resume")

	_refresh_session_portrait()
	var p_name: String = gs.player_name if not gs.player_name.is_empty() else "Arka"
	session_name_label.text = "%s · %s%d" % [p_name, tr("ui_level"), gs.level]
	session_loc_label.text = "Tepi Sungai (Prolog)" if gs.is_prolog_in_progress() else location_display_name(gs.current_map)
	session_meta_label.text = format_session_meta(gs.gold, gs.world_day, gs.world_hour)

	var cur_slot: int = SaveService.ref.active_slot if SaveService.ref != null else 1
	var slot_info: Dictionary = SaveService.ref.get_slot_summary(cur_slot) if SaveService.ref != null else {"exists": false}
	var has_cur: bool = bool(slot_info.get("exists", false))
	slot_btn.text = "Slot %d%s" % [cur_slot, "*" if has_cur else ""]
	slot_preview_label.text = format_slot_preview(cur_slot, slot_info)
	save_btn.text = tr("ui_save_short")
	load_btn.text = tr("ui_load_short")

	var preset: Dictionary = GameStateStore.get_hero_preset(gs.hero_preset_id)
	var hero_label: String = str(preset.get("name", "Arka Asli"))
	if gs.hero_preset_id == GameStateStore.DEFAULT_HERO_PRESET and gs.skin_id == &"mc2_slave":
		var worn_lbl: String = tr("ui_skin_mc2_slave")
		hero_label = worn_lbl if (not worn_lbl.is_empty() and worn_lbl != "ui_skin_mc2_slave") else "Pakaian Lusuh"
	skin_btn.text = (tr("ui_switch_skin") % hero_label).replace("\u2013", "-")

	var touch_on: bool = gs.is_touch_enabled()
	var is_fs: bool = _is_fullscreen()
	_set_toggle_state(relaxed_btn, _clean_toggle_label(tr("ui_relaxed_mode"), "Mode Santai"), gs.relaxed_mode)
	_set_toggle_state(touch_btn, _clean_toggle_label(tr("ui_touch_controls"), "Kontrol Sentuh"), touch_on)
	_set_toggle_state(aim_btn, _clean_toggle_label(tr("ui_aim_assist"), "Bidik Bantu"), gs.aim_assist)
	_set_toggle_state(quest_compass_btn, _clean_toggle_label(tr("ui_quest_compass"), "Arah Misi"), gs.quest_compass)
	_set_toggle_state(_minimap_btn, _clean_toggle_label(tr("ui_minimap_toggle"), "Minimap"), gs.show_minimap)
	_set_toggle_state(fullscreen_btn, "Layar Penuh", is_fs)

	visual_quality_btn.text = tr("ui_visual_quality") % tr("ui_quality_high" if gs.visual_quality_high else "ui_quality_low")
	camera_zoom_btn.text = tr("ui_camera_zoom") % tr("ui_cam_wide" if gs.camera_wide else "ui_cam_close")
	camera_feel_btn.text = tr("ui_camera_feel") % tr(gs.camera_feel_preset_key())

	music_vol_btn.text = tr("ui_music_vol") % ("%d%%" % roundi(gs.music_volume * 100.0))
	sfx_vol_btn.text = tr("ui_sfx_vol") % ("%d%%" % roundi(gs.sfx_volume * 100.0))
	music_bar.set_ratios(gs.music_volume, gs.music_volume)
	sfx_bar.set_ratios(gs.sfx_volume, gs.sfx_volume)

	_apply_toggle_tint(visual_quality_btn, gs.visual_quality_high)
	_apply_toggle_tint(camera_zoom_btn, gs.camera_wide)
	_apply_toggle_tint(camera_feel_btn, gs.camera_shake_strength > 0.01)
	_apply_toggle_tint(music_vol_btn, gs.music_volume > 0.01)
	_apply_toggle_tint(sfx_vol_btn, gs.sfx_volume > 0.01)

	_start_story_btn.text = tr("ui_start_prolog")
	_start_story_btn.visible = gs.story_stage == 0


func _on_cycle_slot() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if SaveService.ref != null:
		SaveService.ref.active_slot = (SaveService.ref.active_slot % SaveService.MAX_SLOTS) + 1
	_refresh_labels()


func _on_return_to_title() -> void:
	HitStop.cancel()
	_close()
	var ui_layer: Node = get_parent()
	if ui_layer != null:
		var ts: TitleScreen = ui_layer.get_node_or_null(^"TitleScreen") as TitleScreen
		if ts != null:
			ts.open_title()


func _on_save() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	var slot: int = SaveService.ref.active_slot if SaveService.ref != null else 1
	if SaveService.ref != null and SaveService.ref.save_slot(slot):
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("%s (Slot %d)" % [tr("msg_saved"), slot])
	elif EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_save_failed"))
	_refresh_labels()


func _on_load() -> void:
	HitStop.cancel()
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if SaveService.ref == null:
		return
	var slot: int = SaveService.ref.active_slot
	if not SaveService.ref.has_slot(slot):
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_no_save"))
		return
	if not SaveService.ref.load_slot(slot):
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_load_failed"))
		return
	_close()
	if EventsBus.ref != null:
		if SaveService.ref.last_load_recovered_from_backup:
			EventsBus.ref.notification_requested.emit("Data dipulihkan dari cadangan (Slot %d)" % slot)
		else:
			EventsBus.ref.notification_requested.emit("%s (Slot %d)" % [tr("msg_loaded"), slot])
	if SceneService.ref != null and GameStateStore.ref != null:
		SceneService.ref.change_map(GameStateStore.ref.current_map, GameStateStore.ref.spawn_id, true)


func _on_switch_skin() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if gs.hero_preset_id == GameStateStore.DEFAULT_HERO_PRESET and gs.skin_id == &"mc2":
		gs.toggle_skin()
	else:
		var presets: Array[Dictionary] = GameStateStore.HERO_PRESETS
		var cur_idx: int = 0
		for i: int in presets.size():
			if (presets[i]["id"] as StringName) == gs.hero_preset_id:
				cur_idx = i
				break
		var next_idx: int = (cur_idx + 1) % maxi(1, presets.size())
		var next_id: StringName = presets[next_idx]["id"] as StringName
		if next_id == GameStateStore.DEFAULT_HERO_PRESET:
			gs.skin_id = &"mc2"
		gs.set_hero_preset(next_id)
	_refresh_labels()


func _on_toggle_relaxed() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_relaxed_mode()
	_refresh_labels()


func _on_toggle_aim() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_aim_assist()
	_refresh_labels()


func _on_toggle_quest_compass() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_quest_compass()
	_refresh_labels()


func _on_toggle_minimap() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_minimap()
	_refresh_labels()


func _on_toggle_visual_quality() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_visual_quality()
	_refresh_labels()


func _on_toggle_camera_zoom() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_camera_wide()
	_refresh_labels()


func _on_cycle_camera_feel() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.cycle_camera_feel_preset()
	_refresh_labels()


func _on_toggle_touch() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.toggle_touch_controls()
	_refresh_labels()


func _is_fullscreen() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func _on_toggle_fullscreen() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if _is_fullscreen():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_refresh_labels()


func _next_vol_step(cur: float) -> float:
	if cur >= 0.9:
		return 0.0
	if cur >= 0.4:
		return 1.0
	return 0.5


func _on_cycle_music_vol() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.set_music_volume(_next_vol_step(GameStateStore.ref.music_volume))
	_refresh_labels()


func _on_cycle_sfx_vol() -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	GameStateStore.ref.set_sfx_volume(_next_vol_step(GameStateStore.ref.sfx_volume))
	_refresh_labels()


func _on_start_story() -> void:
	_close()
	if StoryManager.ref != null:
		StoryManager.ref.start_prolog()

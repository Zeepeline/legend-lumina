class_name TitleScreen
extends Control

const MC_PIXEL_SKIN: String = "outlander_m_v7"
const HERO_TEX: Texture2D = preload("res://assets/rig/outlander_m_v7/sheet.png")
const CURSOR_TEX: Texture2D = preload("res://assets/art/ui/grimoire_cursor.png")
const COL_MUTED: Color = Color(0.32, 0.24, 0.22, 1.0)
const COL_BTN_GOLD: Color = Color(0.98, 0.91, 0.66, 1.0)
const COL_BTN_NORMAL: Color = Color(0.96, 0.92, 0.84, 1.0)
const COL_BTN_DISABLED: Color = Color(0.66, 0.62, 0.70, 0.55)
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

@onready var banner_plank: PanelContainer = %BannerPlank
@onready var banner_box: VBoxContainer = %BannerBox
@onready var ambient_fx: Control = %AmbientFx
@onready var journey_pill: PanelContainer = %JourneyPill
@onready var journey_label: Label = %JourneyLabel
@onready var main_panel: PanelContainer = %MainPanel
@onready var slots_panel: PanelContainer = %SlotsPanel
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
var save_dir_override: String = ""
var _t: float = 0.0
var _redraw_accum: float = 0.0
var _face_atlas: AtlasTexture = null
var _panel_tween: Tween = null
var _menu_cursors: Dictionary = {}


func _setup_modern_menu_buttons() -> void:
	var sb_norm: StyleBoxEmpty = StyleBoxEmpty.new()
	sb_norm.content_margin_left = 18.0
	sb_norm.content_margin_top = 4.0
	sb_norm.content_margin_right = 8.0
	sb_norm.content_margin_bottom = 4.0

	var sb_focus: StorybookStyleBox = StorybookStyleBox.create(&"hud_dark", 91, Color(0.165, 0.262, 0.294, 0.94))
	sb_focus.ink_color = Color(0.925, 0.780, 0.431, 0.96)
	sb_focus.inner_ink_color = Color(0.945, 0.875, 0.735, 0.46)
	sb_focus.edge_color = Color(0.075, 0.130, 0.155, 0.30)
	sb_focus.rim_color = Color(0.118, 0.196, 0.224, 0.94)
	sb_focus.corner_radius = 3.4
	sb_focus.wobble_amp = 0.36
	sb_focus.content_margin_left = 18.0
	sb_focus.content_margin_top = 4.0
	sb_focus.content_margin_right = 8.0
	sb_focus.content_margin_bottom = 4.0

	var sb_press: StorybookStyleBox = StorybookStyleBox.create(&"hud_dark", 92, Color(0.224, 0.341, 0.376, 0.96))
	sb_press.ink_color = Color(0.980, 0.902, 0.659, 1.0)
	sb_press.inner_ink_color = Color(0.965, 0.910, 0.760, 0.60)
	sb_press.edge_color = Color(0.100, 0.175, 0.200, 0.32)
	sb_press.rim_color = Color(0.160, 0.255, 0.285, 0.96)
	sb_press.draw_shadow = false
	sb_press.corner_radius = 3.4
	sb_press.wobble_amp = 0.36
	sb_press.content_margin_left = 18.0
	sb_press.content_margin_top = 5.0
	sb_press.content_margin_right = 8.0
	sb_press.content_margin_bottom = 3.0

	var btns: Array[Button] = [continue_btn, new_game_btn, slots_btn, quit_btn]
	for b: Button in btns:
		if b == null:
			continue
		b.add_theme_stylebox_override("normal", sb_norm)
		b.add_theme_stylebox_override("disabled", sb_norm)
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
		b.add_theme_font_size_override("font_size", 9)

		var cur: TextureRect = TextureRect.new()
		cur.name = "CursorIcon"
		cur.texture = CURSOR_TEX
		cur.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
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


## Memformat baris detail lokasi, waktu dunia, emas, dan durasi main kartu slot simpanan.
static func format_slot_details(info: Dictionary) -> String:
	if not bool(info.get("exists", false)):
		return "Siap memulai petualangan baru"
	var loc: String = str(info.get("location_name", ""))
	if loc.is_empty():
		loc = SaveService.map_display_name(str(info.get("location", GameStateStore.DEFAULT_MAP)))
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
	var loc: String = str(info.get("location_name", ""))
	if loc.is_empty():
		loc = SaveService.map_display_name(str(info.get("location", GameStateStore.DEFAULT_MAP)))
	var w_day: int = maxi(1, int(info.get("world_day", 1)))
	var w_hour: float = float(info.get("world_hour", 9.0))
	var hr: int = clampi(int(floorf(w_hour)), 0, 23)
	var mn: int = clampi(int(floorf((w_hour - floorf(w_hour)) * 60.0)), 0, 59)
	return "Slot %d · %s · H%d %02d:%02d" % [slot, loc, w_day, hr, mn]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	set_process(false)

	var face_at: AtlasTexture = AtlasTexture.new()
	face_at.atlas = HERO_TEX
	face_at.region = PixelKitRig.get_skin_portrait_rect(MC_PIXEL_SKIN)
	_face_atlas = face_at

	if ambient_fx != null:
		ambient_fx.draw.connect(_draw_ambient_fx)
	continue_btn.pressed.connect(_on_continue_pressed)
	new_game_btn.pressed.connect(func() -> void: _show_slots("new"))
	slots_btn.pressed.connect(func() -> void: _show_slots("manage"))
	quit_btn.pressed.connect(_on_quit_pressed)
	slots_back_btn.pressed.connect(_show_main)
	_setup_modern_menu_buttons()
	if OS.has_feature("web") or OS.has_feature("mobile"):
		quit_btn.visible = false
	if EventsBus.ref != null:
		EventsBus.ref.touch_controls_toggled.connect(_on_touch_toggled)


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.touch_controls_toggled.is_connected(_on_touch_toggled):
		EventsBus.ref.touch_controls_toggled.disconnect(_on_touch_toggled)
	if _panel_tween != null and _panel_tween.is_valid():
		_panel_tween.kill()
	_panel_tween = null


func _on_touch_toggled(_on: bool) -> void:
	_update_footer_hint()


func is_open() -> bool:
	return visible


func _process(delta: float) -> void:
	_t += delta
	_redraw_accum += delta
	if _redraw_accum < AMBIENT_REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if ambient_fx != null:
		ambient_fx.queue_redraw()
	if banner_box != null:
		banner_box.position.y = 4.0 + roundf(sin(_t * 1.6) * 1.0)


func _draw_ambient_fx() -> void:
	if ambient_fx == null:
		return
	var w: float = ambient_fx.size.x
	var h: float = ambient_fx.size.y
	if w <= 0.0 or h <= 0.0:
		return
	# Tirai gradien gelap-plum kiri ke kanan (20 strip) agar menu kiri terbaca tegas & sisi kanan dunia tetap cerah.
	var grad_w: float = minf(w * 0.56, 260.0)
	var strips: int = 20
	var strip_w: float = grad_w / float(strips)
	for s_i: int in strips:
		var t_g: float = 1.0 - float(s_i) / float(strips)
		var g_alpha: float = 0.78 * t_g * t_g
		ambient_fx.draw_rect(Rect2(float(s_i) * strip_w, 0.0, ceilf(strip_w) + 1.0, h), Color(0.10, 0.075, 0.135, g_alpha))

	# Vignette tepi atas & bawah tipis untuk kedalaman sinematik.
	for band: int in 4:
		var alpha_v: float = 0.20 - float(band) * 0.045
		var band_col: Color = Color(0.09, 0.07, 0.12, alpha_v)
		ambient_fx.draw_rect(Rect2(0.0, float(band) * 8.0, w, 8.0), band_col)
		ambient_fx.draw_rect(Rect2(0.0, h - float(band + 1) * 8.0, w, 8.0), band_col)

	# 18 partikel kunang-kunang cahaya Lumina melayang pelan ke atas secara deterministik.
	for i: int in FIREFLY_COUNT:
		var seed_f: float = float(i) * 1.37 + 0.5
		var spd_y: float = 6.0 + fmod(seed_f * 3.1, 7.0)
		var px: float = fmod(seed_f * 97.0, w) + sin(_t * 0.9 + seed_f) * 8.0
		var py: float = h - fmod(seed_f * 53.0 + _t * spd_y, h)
		var twinkle: float = 0.35 + 0.65 * absf(sin(_t * 1.8 + seed_f * 2.3))
		var core_sz: float = 2.0 if (i % 3 == 0) else 1.0
		ambient_fx.draw_rect(Rect2(floorf(px) - 1.0, floorf(py) - 1.0, core_sz + 2.0, core_sz + 2.0), Color(1.0, 0.78, 0.36, twinkle * 0.28))
		ambient_fx.draw_rect(Rect2(floorf(px), floorf(py), core_sz, core_sz), Color(1.0, 0.92, 0.62, twinkle * 0.90))


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		if slots_panel.visible:
			if AudioService.ref != null:
				AudioService.ref.play_ui_id(&"ui_click")
			_show_main()
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_N:
			get_viewport().set_input_as_handled()
			return
	for act: StringName in BLOCKED_GAMEPLAY_ACTIONS:
		if event.is_action_pressed(act):
			get_viewport().set_input_as_handled()
			return


func open_title() -> void:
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
	_show_main()


func close_title(resume_music: bool = true) -> void:
	if _panel_tween != null and _panel_tween.is_valid():
		_panel_tween.kill()
	visible = false
	set_process(false)
	_confirm_delete_slot = 0
	_confirm_overwrite_slot = 0
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = false
	if AudioService.ref != null:
		if resume_music:
			AudioService.ref.set_title_mode(false)
		else:
			AudioService.ref.clear_title_mode_flag()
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
		footer_label.text = "Ketuk untuk memulai"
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
	_panel_tween.tween_property(ctrl, "modulate:a", 1.0, TWEEN_DUR).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _show_main() -> void:
	_confirm_delete_slot = 0
	_confirm_overwrite_slot = 0
	main_panel.visible = true
	slots_panel.visible = false
	var sdir: String = _active_save_dir()
	var latest: int = SaveService.ref.latest_used_slot(sdir) if SaveService.ref != null else 0
	if latest > 0:
		var info: Dictionary = SaveService.ref.get_slot_summary(latest, sdir)
		continue_btn.disabled = false
		continue_btn.text = "%s (Slot %d · Lv.%d)" % [tr("ui_title_continue"), latest, int(info.get("level", 1))]
		continue_btn.add_theme_color_override("font_color", COL_BTN_GOLD)
		journey_pill.visible = true
		journey_label.text = format_continue_subtext(latest, info)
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


func _show_slots(mode: String) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_slot_mode = mode
	_confirm_delete_slot = 0
	_confirm_overwrite_slot = 0
	main_panel.visible = false
	slots_panel.visible = true
	slots_title.text = tr("ui_title_pick_new_slot") if mode == "new" else tr("ui_title_slots")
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
		p_tex.texture = _face_atlas
		p_tex.custom_minimum_size = Vector2(17, 17)
		p_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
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


func start_new_game_in_slot(slot: int) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if GameStateStore.ref != null:
		GameStateStore.ref.reset()
	var sdir: String = _active_save_dir()
	if SaveService.ref != null:
		if sdir == SaveService.DEFAULT_SAVE_DIR:
			SaveService.ref.active_slot = clampi(slot, 1, SaveService.MAX_SLOTS)
	close_title(false)
	if SaveService.ref != null:
		SaveService.ref.save_slot(slot, sdir)
	if SceneService.ref != null:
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

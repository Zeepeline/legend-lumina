class_name FeatureTooltip
extends Control
## Tooltip aksi interaktif non-blocking di HUD: menampilkan instruksi singkat fitur saat pemain harus melakukannya langsung.

const PANEL_WIDTH: float = 206.0
const PANEL_TOP_Y: float = 6.0
const PANEL_ANCHOR_X: float = 0.50
const REDRAW_STEP: float = 1.0 / 15.0
const FULL_MENU_NAMES: Array[StringName] = [
	&"InventoryMenu",
	&"JournalMenu",
	&"PauseMenu",
	&"WorldMapMenu",
	&"ShopMenu",
	&"CookingMenu",
	&"QuestOfferModal",
	&"CaravanModal",
	&"DialogueBox",
	&"TitleScreen",
	&"QuestCard",
	&"ComboStyleDrawer",
	&"QuickBar",
]

const COL_INK: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_GOLD_BRIGHT: Color = Color(1.0, 0.87, 0.44, 1.0)
const COL_DONE_BRIGHT: Color = Color(0.56, 0.95, 0.56, 1.0)
const COL_RETICLE_OUTLINE: Color = Color(0.137, 0.110, 0.102, 0.92)

const IC_SCROLL: Texture2D = preload("res://assets/art/ui/ic_scroll.png")
const IC_HOLY: Texture2D = preload("res://assets/art/ui/ic_holy.png")
const LessonDialog: GDScript = preload("res://ui/tutorial_dialog.gd")
const Lessons: GDScript = preload("res://ui/tutorial_lessons.gd")
var _lesson_dialog: Control = null
var _current_lesson: StringName = &""
var _help_button: Button = null
var _dismiss_button: Button = null


class PixelTargetBracket extends Control:
	var bracket_color: Color = COL_GOLD_BRIGHT
	var outline_color: Color = COL_RETICLE_OUTLINE
	var arm_len: float = 5.0
	var thickness: float = 2.0

	func set_bracket_alpha(a: float) -> void:
		var clamped: float = clampf(a, 0.0, 1.0)
		if is_equal_approx(bracket_color.a, clamped):
			return
		bracket_color.a = clamped
		queue_redraw()

	func _draw() -> void:
		var w: float = floorf(size.x)
		var h: float = floorf(size.y)
		if w < 6.0 or h < 6.0:
			return
		var t: float = thickness
		var lx: float = minf(arm_len, maxf(2.0, floorf((w - 2.0) * 0.35)))
		var ly: float = minf(arm_len, maxf(2.0, floorf((h - 2.0) * 0.35)))
		var x0: float = 1.0
		var y0: float = 1.0
		var x1: float = w - 1.0
		var y1: float = h - 1.0

		var out_col: Color = Color(
			outline_color.r,
			outline_color.g,
			outline_color.b,
			outline_color.a * clampf(bracket_color.a + 0.18, 0.35, 1.0)
		)

		# Gambar seluruh outline piksel dulu agar garis siku vertikal tidak menimpa isi horizontal.
		draw_rect(Rect2(x0 - 1.0, y0 - 1.0, lx + 2.0, t + 2.0), out_col)
		draw_rect(Rect2(x0 - 1.0, y0 - 1.0, t + 2.0, ly + 2.0), out_col)

		draw_rect(Rect2(x1 - lx - 1.0, y0 - 1.0, lx + 2.0, t + 2.0), out_col)
		draw_rect(Rect2(x1 - t - 1.0, y0 - 1.0, t + 2.0, ly + 2.0), out_col)

		draw_rect(Rect2(x0 - 1.0, y1 - t - 1.0, lx + 2.0, t + 2.0), out_col)
		draw_rect(Rect2(x0 - 1.0, y1 - ly - 1.0, t + 2.0, ly + 2.0), out_col)

		draw_rect(Rect2(x1 - lx - 1.0, y1 - t - 1.0, lx + 2.0, t + 2.0), out_col)
		draw_rect(Rect2(x1 - t - 1.0, y1 - ly - 1.0, t + 2.0, ly + 2.0), out_col)

		# Isi siku L emas cerah tajam 1:1.
		draw_rect(Rect2(x0, y0, lx, t), bracket_color)
		draw_rect(Rect2(x0, y0, t, ly), bracket_color)

		draw_rect(Rect2(x1 - lx, y0, lx, t), bracket_color)
		draw_rect(Rect2(x1 - t, y0, t, ly), bracket_color)

		draw_rect(Rect2(x0, y1 - t, lx, t), bracket_color)
		draw_rect(Rect2(x0, y1 - ly, t, ly), bracket_color)

		draw_rect(Rect2(x1 - lx, y1 - t, lx, t), bracket_color)
		draw_rect(Rect2(x1 - t, y1 - ly, t, ly), bracket_color)


var _highlight_layer: Control = null
var _highlights: Array[Control] = []
var _panel: PanelContainer = null
var _icon_rect: TextureRect = null
var _title_lbl: Label = null
var _body_lbl: Label = null
var _status_lbl: Label = null

var _active: bool = false
var _active_action_id: StringName = &""
var _active_target_paths: Array = []
var _pulse_t: float = 0.0
var _redraw_accum: float = 0.0
var _action_seq: int = 0
var _show_tween: Tween = null
var _watched_menus: Array[CanvasItem] = []
var _combat_hide_t: float = 0.0


static func format_status_color(is_done: bool) -> Color:
	return COL_DONE_BRIGHT if is_done else COL_GOLD_BRIGHT


static func panel_span_x(viewport_w: float = 480.0) -> Vector2:
	var left_x: float = floorf((viewport_w - PANEL_WIDTH) * 0.5)
	return Vector2(left_x, left_x + PANEL_WIDTH)


func _snap_panel_position() -> void:
	if _panel == null:
		return
	var vw: float = size.x
	if vw < 1.0 and is_inside_tree():
		vw = get_viewport_rect().size.x
	if vw < 1.0:
		vw = 480.0
	var left_x: float = floorf((vw - PANEL_WIDTH) * 0.5)
	_panel.anchor_left = 0.0
	_panel.anchor_right = 0.0
	_panel.offset_left = left_x
	_panel.offset_right = left_x + PANEL_WIDTH


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_snap_panel_position()


func _ready() -> void:
	name = "FeatureTooltip"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	set_process(false)
	_build_ui()
	_snap_panel_position()
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "TutorialLayer"
	layer.layer = 18
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	_lesson_dialog = LessonDialog.new()
	layer.add_child(_lesson_dialog)
	_lesson_dialog.connect(&"closed", _refresh_lesson_reminder)
	if EventsBus.ref != null:
		EventsBus.ref.combo_progress.connect(_on_combat_combo_progress)
		EventsBus.ref.enemy_defeated.connect(_on_combat_enemy_defeated)
	call_deferred(&"_bind_menu_visibility_watchers")


func _exit_tree() -> void:
	_current_lesson = &""
	_active_action_id = &""
	_active_target_paths.clear()
	if _highlight_layer != null and _highlight_layer.resized.is_connected(_on_highlight_layer_resized):
		_highlight_layer.resized.disconnect(_on_highlight_layer_resized)
	if _help_button != null and _help_button.pressed.is_connected(_reopen_lesson):
		_help_button.pressed.disconnect(_reopen_lesson)
	if _dismiss_button != null and _dismiss_button.pressed.is_connected(hide_tooltip):
		_dismiss_button.pressed.disconnect(hide_tooltip)
	if EventsBus.ref != null:
		if EventsBus.ref.combo_progress.is_connected(_on_combat_combo_progress):
			EventsBus.ref.combo_progress.disconnect(_on_combat_combo_progress)
		if EventsBus.ref.enemy_defeated.is_connected(_on_combat_enemy_defeated):
			EventsBus.ref.enemy_defeated.disconnect(_on_combat_enemy_defeated)
	if is_instance_valid(_lesson_dialog):
		if _lesson_dialog.is_connected(&"closed", _refresh_lesson_reminder):
			_lesson_dialog.disconnect(&"closed", _refresh_lesson_reminder)
		_lesson_dialog.call("close_lesson")
	if _show_tween != null and _show_tween.is_valid():
		_show_tween.kill()
	_show_tween = null
	_unbind_menu_visibility_watchers()
	_clear_highlights()


func _on_combat_combo_progress(index: int, _length: int) -> void:
	if index >= 0 and _active:
		_combat_hide_t = 4.0
		_sync_menu_occlusion()
		set_process(true)


func _on_combat_enemy_defeated(_enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	if _active:
		_combat_hide_t = 4.0
		_sync_menu_occlusion()
		set_process(true)


func _process(delta: float) -> void:
	if _combat_hide_t > 0.0:
		_combat_hide_t = maxf(0.0, _combat_hide_t - delta)
		if _combat_hide_t <= 0.0:
			_sync_menu_occlusion()
	if not _active or (_highlights.is_empty() and _combat_hide_t <= 0.0):
		set_process(false)
		return
	if _highlights.is_empty():
		return
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_pulse_t = fmod(_pulse_t + _redraw_accum * 4.5, TAU)
	_redraw_accum = 0.0
	var alpha: float = 0.58 + 0.42 * sin(_pulse_t)
	for br: Control in _highlights:
		if is_instance_valid(br) and br is PixelTargetBracket:
			(br as PixelTargetBracket).set_bracket_alpha(alpha)


func show_action(title_text: String, body_text: String, target_paths: Array = [], lesson_id: StringName = &"") -> void:
	_action_seq += 1
	_current_lesson = &""
	if is_lesson_open():
		_lesson_dialog.call("close_lesson")
	_active = true
	_pulse_t = 0.0
	_redraw_accum = 0.0
	visible = true

	if _show_tween != null and _show_tween.is_valid():
		_show_tween.kill()
	_show_tween = null

	_title_lbl.text = title_text
	_body_lbl.text = body_text
	_current_lesson = lesson_id
	_active_action_id = lesson_id if lesson_id != &"" else StringName(title_text)
	_active_target_paths = target_paths.duplicate()
	_help_button.visible = not Lessons.lesson(lesson_id).is_empty()
	if _help_button.visible:
		_title_lbl.text = "%d. %s" % [int(Lessons.lesson(lesson_id)["number"]), Lessons.text("tutorial_" + String(lesson_id) + "_title")]
	_status_lbl.text = "Lakukan"
	_status_lbl.add_theme_color_override(&"font_color", format_status_color(false))
	_status_lbl.modulate = Color(1.0, 1.0, 1.0, 1.0)
	if _icon_rect != null:
		_icon_rect.texture = IC_SCROLL

	_snap_panel_position()
	_update_highlights(target_paths)
	set_process(not _highlights.is_empty())
	_bind_menu_visibility_watchers()
	_sync_menu_occlusion()

	if is_inside_tree() and DisplayServer.get_name() != "headless":
		_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
		_panel.offset_top = PANEL_TOP_Y - 10.0
		_panel.offset_bottom = PANEL_TOP_Y - 10.0
		_show_tween = create_tween()
		_show_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_show_tween.set_ignore_time_scale(true)
		_show_tween.set_parallel(true)
		_show_tween.tween_property(_panel, "offset_top", PANEL_TOP_Y, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_show_tween.tween_property(_panel, "offset_bottom", PANEL_TOP_Y, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_show_tween.tween_property(_panel, "modulate:a", 1.0, 0.14)
	else:
		_panel.offset_top = PANEL_TOP_Y
		_panel.offset_bottom = PANEL_TOP_Y
		_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
	if _help_button.visible:
		_reopen_lesson()


func _reopen_lesson() -> void:
	if _lesson_dialog != null and _current_lesson != &"":
		_panel.visible = false
		_highlight_layer.visible = false
		_lesson_dialog.call("open_lesson", _current_lesson)


func is_lesson_open() -> bool:
	return is_instance_valid(_lesson_dialog) and _lesson_dialog.visible


func wait_for_lesson_close() -> void:
	if is_lesson_open():
		await Signal(_lesson_dialog, &"closed")


func explain_lesson(lesson_id: StringName) -> void:
	if _lesson_dialog == null or Lessons.lesson(lesson_id).is_empty():
		return
	hide_tooltip()
	var seq: int = _action_seq
	visible = true
	_panel.visible = false
	_highlight_layer.visible = false
	_lesson_dialog.call("open_lesson", lesson_id)
	await Signal(_lesson_dialog, &"closed")
	if is_inside_tree() and _action_seq == seq:
		hide_tooltip()


func _refresh_lesson_reminder() -> void:
	if _current_lesson == &"" or _lesson_dialog == null:
		return
	if not is_lesson_open():
		_sync_menu_occlusion()
	var input_device: String = str(_lesson_dialog.get("device"))
	var action_map: Dictionary = {&"move": "move", &"interact": "interact", &"roll": "roll", &"attack": "attack", &"map": "world_map"}
	var action: String = str(action_map.get(_current_lesson, ""))
	if action.is_empty():
		return
	var binding: String = Lessons.binding(action, input_device)
	if _current_lesson == &"interact":
		var count: int = 0
		if GameStateStore.ref != null:
			count = int(bool(GameStateStore.ref.flags.get("prolog_berry", false))) + int(bool(GameStateStore.ref.flags.get("prolog_branch", false)))
		_body_lbl.text = Lessons.sanitize_text(tr("tutorial_interact_objective") % [binding, count])
	else:
		_body_lbl.text = Lessons.sanitize_text(tr("tutorial_" + String(_current_lesson) + "_objective") % binding)


func update_action(body_text: String) -> void:
	if _body_lbl != null:
		_body_lbl.text = body_text
		_refresh_lesson_reminder()


func complete_action(done_text: String = "SELESAI!") -> void:
	if not _active:
		return
	var seq: int = _action_seq
	await wait_for_lesson_close()
	if seq != _action_seq or not _active:
		return
	_status_lbl.text = done_text
	_status_lbl.add_theme_color_override(&"font_color", format_status_color(true))
	_status_lbl.modulate = Color(1.0, 1.0, 1.0, 1.0)
	if _icon_rect != null:
		_icon_rect.texture = IC_HOLY
	_active_action_id = &""
	_active_target_paths.clear()
	_clear_highlights()
	set_process(false)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_ui_id(&"ui_click")
	if is_inside_tree() and DisplayServer.get_name() != "headless":
		await get_tree().create_timer(0.65, true, false, true).timeout
	if _action_seq == seq:
		hide_tooltip()


func hide_tooltip() -> void:
	_action_seq += 1
	_active = false
	_current_lesson = &""
	_active_action_id = &""
	_active_target_paths.clear()
	if is_instance_valid(_lesson_dialog):
		_lesson_dialog.call("close_lesson")
	if _show_tween != null and _show_tween.is_valid():
		_show_tween.kill()
	_show_tween = null
	_active = false
	visible = false
	set_process(false)
	_clear_highlights()


func _build_ui() -> void:
	_highlight_layer = Control.new()
	_highlight_layer.name = "HighlightLayer"
	_highlight_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_highlight_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_highlight_layer.resized.connect(_on_highlight_layer_resized)
	add_child(_highlight_layer)

	_panel = PanelContainer.new()
	_panel.name = "TooltipPanel"
	_panel.anchor_left = 0.0
	_panel.anchor_right = 0.0
	_panel.anchor_top = 0.0
	_panel.anchor_bottom = 0.0
	_panel.offset_left = floorf((480.0 - PANEL_WIDTH) * 0.5)
	_panel.offset_right = floorf((480.0 - PANEL_WIDTH) * 0.5) + PANEL_WIDTH
	_panel.offset_top = PANEL_TOP_Y
	_panel.offset_bottom = PANEL_TOP_Y
	_panel.grow_vertical = Control.GROW_DIRECTION_END
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 4)
	margin.add_theme_constant_override(&"margin_right", 4)
	margin.add_theme_constant_override(&"margin_top", 2)
	margin.add_theme_constant_override(&"margin_bottom", 3)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 3)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vbox)

	var header_plank: PanelContainer = PanelContainer.new()
	header_plank.name = "HeaderPlank"
	header_plank.theme_type_variation = &"PlankPanel"
	header_plank.custom_minimum_size = Vector2(0.0, 16.0)
	header_plank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(header_plank)

	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override(&"separation", 4)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header_plank.add_child(header)

	_icon_rect = TextureRect.new()
	_icon_rect.name = "HeaderIcon"
	_icon_rect.custom_minimum_size = Vector2(12.0, 12.0)
	_icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon_rect.texture = IC_SCROLL
	_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_icon_rect)

	_title_lbl = Label.new()
	_title_lbl.name = "TitleLabel"
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_title_lbl.theme_type_variation = &"LightLabel"
	_title_lbl.add_theme_font_size_override(&"font_size", 9)
	_title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_title_lbl)

	_status_lbl = Label.new()
	_status_lbl.name = "StatusLabel"
	_status_lbl.theme_type_variation = &"LightLabel"
	_status_lbl.add_theme_font_size_override(&"font_size", 9)
	_status_lbl.add_theme_color_override(&"font_color", format_status_color(false))
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_lbl.size_flags_horizontal = Control.SIZE_SHRINK_END
	_status_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_status_lbl)
	_help_button = Button.new()
	_help_button.name = "ReopenTutorial"
	_help_button.text = "?"
	_help_button.focus_mode = Control.FOCUS_NONE
	_help_button.custom_minimum_size = Vector2(16, 16)
	_help_button.add_theme_font_size_override(&"font_size", 8)
	_help_button.tooltip_text = tr("tutorial_reopen")
	_help_button.visible = false
	_help_button.pressed.connect(_reopen_lesson)
	header.add_child(_help_button)

	_dismiss_button = Button.new()
	_dismiss_button.name = "DismissTooltip"
	_dismiss_button.text = "X"
	_dismiss_button.focus_mode = Control.FOCUS_NONE
	_dismiss_button.custom_minimum_size = Vector2(15, 15)
	_dismiss_button.tooltip_text = tr("ui_close")
	_dismiss_button.add_theme_font_size_override(&"font_size", 8)
	_dismiss_button.add_theme_color_override(&"font_color", Color(0.95, 0.90, 0.80, 0.92))
	_dismiss_button.add_theme_color_override(&"font_hover_color", Color(1.0, 0.72, 0.65, 1.0))
	_dismiss_button.add_theme_stylebox_override(&"normal", StyleBoxEmpty.new())
	_dismiss_button.add_theme_stylebox_override(&"hover", StyleBoxEmpty.new())
	_dismiss_button.add_theme_stylebox_override(&"pressed", StyleBoxEmpty.new())
	_dismiss_button.pressed.connect(hide_tooltip)
	header.add_child(_dismiss_button)

	_body_lbl = Label.new()
	_body_lbl.name = "BodyLabel"
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.add_theme_font_size_override(&"font_size", 8)
	_body_lbl.add_theme_color_override(&"font_color", COL_INK)
	_body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_body_lbl)


func _on_highlight_layer_resized() -> void:
	if visible and _active and _active_action_id != &"":
		_update_highlights(_active_action_id)
		call_deferred(&"_refresh_active_highlights")


func _refresh_active_highlights() -> void:
	if visible and _active and _active_action_id != &"":
		_update_highlights(_active_action_id)


func _update_highlights(target_paths: Variant) -> void:
	var resolved_paths: Array = target_paths as Array if target_paths is Array else _active_target_paths
	if target_paths is Array:
		_active_target_paths = (target_paths as Array).duplicate()
	_clear_highlights()
	if resolved_paths.is_empty() or not is_inside_tree() or get_tree() == null:
		return
	var hud: Node = get_tree().root.find_child("HUD", true, false)
	if hud == null or not (hud is Control) or not (hud as Control).visible:
		return
	var layer_origin: Vector2 = _highlight_layer.global_position if _highlight_layer != null else Vector2.ZERO
	for p_var: Variant in resolved_paths:
		var node_path: String = str(p_var)
		var target: Control = hud.get_node_or_null(node_path) as Control
		if target == null or not target.visible:
			continue
		var r: Rect2 = target.get_global_rect()
		var br: PixelTargetBracket = PixelTargetBracket.new()
		br.position = (r.position - layer_origin - Vector2(3.0, 3.0)).floor()
		br.size = (Vector2(maxf(8.0, r.size.x), maxf(8.0, r.size.y)) + Vector2(6.0, 6.0)).floor()
		br.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_highlight_layer.add_child(br)
		_highlights.append(br)


func _clear_highlights() -> void:
	for br: Control in _highlights:
		if is_instance_valid(br):
			br.queue_free()
	_highlights.clear()


func _bind_menu_visibility_watchers() -> void:
	if not is_inside_tree() or get_tree() == null:
		return
	var ui_root: Node = get_parent()
	if ui_root != null and ui_root.get_parent() != null:
		ui_root = ui_root.get_parent()
	for mname: StringName in FULL_MENU_NAMES:
		var menu_node: CanvasItem = null
		if ui_root != null:
			menu_node = ui_root.get_node_or_null(NodePath(mname)) as CanvasItem
		if menu_node == null:
			menu_node = get_tree().root.find_child(String(mname), true, false) as CanvasItem
		if menu_node == null or _watched_menus.has(menu_node):
			continue
		if not menu_node.visibility_changed.is_connected(_sync_menu_occlusion):
			menu_node.visibility_changed.connect(_sync_menu_occlusion)
		_watched_menus.append(menu_node)
	_sync_menu_occlusion()


func _unbind_menu_visibility_watchers() -> void:
	for m: CanvasItem in _watched_menus:
		if is_instance_valid(m) and m.visibility_changed.is_connected(_sync_menu_occlusion):
			m.visibility_changed.disconnect(_sync_menu_occlusion)
	_watched_menus.clear()


func _sync_menu_occlusion() -> void:
	if not _active or is_lesson_open():
		if _panel != null:
			_panel.visible = false
		if _highlight_layer != null:
			_highlight_layer.visible = false
		return
	var any_menu_open: bool = false
	for m: CanvasItem in _watched_menus:
		if is_instance_valid(m) and m.visible:
			any_menu_open = true
			break
	if _panel != null:
		_panel.visible = not any_menu_open and _combat_hide_t <= 0.0
	if _highlight_layer != null:
		_highlight_layer.visible = not any_menu_open and _combat_hide_t <= 0.0

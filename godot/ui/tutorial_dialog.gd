extends Control
## Dialog pengantar; progres latihan tetap ditentukan oleh aksi di dunia.
signal closed
const Lessons: GDScript = preload("res://ui/tutorial_lessons.gd")
const Snapshot: GDScript = preload("res://ui/tutorial_snapshot.gd")
const THEME: Theme = preload("res://ui/theme/lumina_theme.tres")
const TEX_CLOSE: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_btn_close.png")
const TWEEN_DUR: float = 0.14
var lesson_id: StringName = &""
var device: String = "kb"
var _owns_pause: bool = false
var _panel: PanelContainer
var _title: Label
var _step: Label
var _body: Label
var _tip: Label
var _caption: Label
var _footer: Label
var _close: Button
var _snapshot: Control
var _grid: GridContainer
var _controls: VBoxContainer
var _scroll: ScrollContainer
var _open_seq: int = 0
var _pending_capture_cb: Callable = Callable()
var _scroll_axis: float = 0.0
var _capture_ui: Array[Dictionary] = []
var _open_tween: Tween = null
var _badge_sb: StyleBox = null

class CrossButton extends Button:
	func _draw() -> void:
		if TEX_CLOSE != null:
			var draw_size: Vector2 = Vector2(18.0, 18.0)
			var pos: Vector2 = ((size - draw_size) * 0.5).floor()
			var tint: Color = Color.WHITE
			if button_pressed:
				tint = Color(0.86, 0.82, 0.78, 1.0)
				pos.y += 1.0
			elif is_hovered() or has_focus():
				tint = Color(1.14, 1.10, 1.04, 1.0)
			draw_texture_rect(TEX_CLOSE, Rect2(pos, draw_size), false, tint)
			return
		var center: Vector2 = (size * 0.5).round()
		var color: Color = Color("2b1e16")
		draw_line(center - Vector2(4, 4), center + Vector2(4, 4), color, 2.0, false)
		draw_line(center + Vector2(-4, 4), center + Vector2(4, -4), color, 2.0, false)

func _enter_tree() -> void:
	if _panel != null and not _panel.minimum_size_changed.is_connected(_on_panel_minimum_size_changed):
		_panel.minimum_size_changed.connect(_on_panel_minimum_size_changed)
	if _panel != null and not resized.is_connected(_layout):
		resized.connect(_layout)


func _ready() -> void:
	name = "TutorialDialog"
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = THEME
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build()
	if not _panel.minimum_size_changed.is_connected(_on_panel_minimum_size_changed):
		_panel.minimum_size_changed.connect(_on_panel_minimum_size_changed)
	if not resized.is_connected(_layout):
		resized.connect(_layout)


func _on_panel_minimum_size_changed() -> void:
	_layout.call_deferred()


func open_lesson(id: StringName, device_override: String = "") -> bool:
	if Lessons.lesson(id).is_empty():
		return false
	var was_open: bool = visible
	var screenshot: Texture2D = _snapshot.get("capture") as Texture2D if was_open else null
	modulate.a = 1.0
	lesson_id = id
	_open_seq += 1
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	_scroll_axis = 0.0
	_panel.scale = Vector2.ONE
	_panel.modulate.a = 0.0
	device = device_override if not device_override.is_empty() else _current_device()
	_title.text = Lessons.text("tutorial_" + String(id) + "_title")
	_step.text = Lessons.text("tutorial_step") % int(Lessons.lesson(id)["number"])
	_body.text = Lessons.text("tutorial_" + String(id) + "_body")
	_tip.text = Lessons.text("tutorial_" + String(id) + "_tip")
	var will_capture_live: bool = (
		screenshot == null
		and DisplayServer.get_name() != "headless"
		and get_tree() != null
		and get_tree().get_first_node_in_group(&"player") != null
	)
	_snapshot.call("configure", id, screenshot, will_capture_live)
	_caption.text = Lessons.text("tutorial_capture") if screenshot != null else Lessons.text("tutorial_illustration")
	_refresh_controls()
	visible = true
	var touch: Node = get_tree().root.find_child("TouchControls", true, false) if get_tree() != null else null
	if touch != null and touch.has_method(&"release_all_inputs"):
		touch.call(&"release_all_inputs")
	HitStop.cancel()
	if get_tree() != null and not get_tree().paused:
		_owns_pause = true
		get_tree().paused = true
	_layout()
	_settle_layout(_open_seq)
	if will_capture_live:
		# Render satu frame dunia yang bersih, sebelum lapisan panduan ikut tergambar.
		_disconnect_pending_capture()
		modulate.a = 0.0
		_hide_capture_ui()
		_pending_capture_cb = _capture_ready.bind(_open_seq)
		if not RenderingServer.frame_post_draw.is_connected(_pending_capture_cb):
			RenderingServer.frame_post_draw.connect(_pending_capture_cb, CONNECT_ONE_SHOT)
	_refresh_close_btn_visual()
	_close.grab_focus()
	return true


func _disconnect_pending_capture() -> void:
	if _pending_capture_cb.is_valid() and RenderingServer.frame_post_draw.is_connected(_pending_capture_cb):
		RenderingServer.frame_post_draw.disconnect(_pending_capture_cb)
	_pending_capture_cb = Callable()


func close_lesson() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if _panel != null:
		_panel.scale = Vector2.ONE
		_panel.modulate.a = 1.0
	_refresh_close_btn_visual()
	if not visible:
		return
	_disconnect_pending_capture()
	visible = false
	_restore_capture_ui()
	_open_seq += 1
	_scroll_axis = 0.0
	_release_pause()
	closed.emit()

func _exit_tree() -> void:
	HitStop.cancel()
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if resized.is_connected(_layout):
		resized.disconnect(_layout)
	if _panel != null and _panel.minimum_size_changed.is_connected(_on_panel_minimum_size_changed):
		_panel.minimum_size_changed.disconnect(_on_panel_minimum_size_changed)
	_disconnect_pending_capture()
	_restore_capture_ui()
	_open_seq += 1
	_release_pause()

func _release_pause() -> void:
	if _owns_pause and get_tree() != null:
		get_tree().paused = false
	_owns_pause = false

func _current_device() -> String:
	if GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled():
		return "touch"
	var hud: Node = get_tree().root.find_child("HUD", true, false)
	if hud != null:
		return str(hud.get("_device"))
	return "pad" if not Input.get_connected_joypads().is_empty() else "kb"

func _input(event: InputEvent) -> void:
	if not visible:
		return
	var next_device: String = device
	if event is InputEventScreenTouch:
		next_device = "touch"
	elif event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.5):
		next_device = "pad"
	elif event is InputEventKey or (event is InputEventMouseButton and event.device >= 0):
		next_device = "kb"
	if next_device != device:
		device = next_device
		_refresh_controls()
	if event is InputEventJoypadMotion and (event as InputEventJoypadMotion).axis == JOY_AXIS_LEFT_Y:
		_scroll_axis = (event as InputEventJoypadMotion).axis_value
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		var button: int = (event as InputEventJoypadButton).button_index
		if button == JOY_BUTTON_DPAD_UP or button == JOY_BUTTON_DPAD_DOWN:
			_scroll.scroll_vertical += -24 if button == JOY_BUTTON_DPAD_UP else 24
	if event is InputEventJoypadButton and ((event as InputEventJoypadButton).button_index in [JOY_BUTTON_A, JOY_BUTTON_B] or event.is_action(&"pause")):
		# B juga terikat ke Guling: tutup saat dilepas agar bukan dianggap aksi latihan.
		get_viewport().set_input_as_handled()
		if not (event as InputEventJoypadButton).pressed:
			close_lesson()
	elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		close_lesson()
	elif event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if not (event.is_action(&"ui_accept") or event.is_action(&"ui_select") or event.is_action(&"ui_up") or event.is_action(&"ui_down") or event.is_action(&"ui_left") or event.is_action(&"ui_right")):
			get_viewport().set_input_as_handled()

func _capture_world() -> Texture2D:
	if DisplayServer.get_name() == "headless" or get_viewport() == null:
		return null
	var vp_tex: ViewportTexture = get_viewport().get_texture()
	if vp_tex == null:
		return null
	var image: Image = vp_tex.get_image()
	if image == null or image.is_empty():
		return null
	var img_w: int = image.get_width()
	var img_h: int = image.get_height()
	if img_w < 2 or img_h < 2:
		return null
	var viewport_size: Vector2 = get_viewport_rect().size
	if viewport_size.x < 1.0 or viewport_size.y < 1.0:
		return null
	var ratio: Vector2 = Vector2(float(img_w) / viewport_size.x, float(img_h) / viewport_size.y)
	var point: Vector2 = viewport_size * 0.5
	var player: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if not is_instance_valid(player) and get_tree() != null:
		player = get_tree().get_first_node_in_group(&"player") as Node2D
	if is_instance_valid(player):
		var candidate: Vector2 = player.get_global_transform_with_canvas().origin - Vector2(0.0, 22.0)
		if candidate.is_finite():
			point = candidate
	var ext_w: int = clampi(roundi(208.0 * ratio.x), 1, img_w)
	var ext_h: int = clampi(roundi(128.0 * ratio.y), 1, img_h)
	var top_left: Vector2i = Vector2i(roundi(point.x * ratio.x) - ext_w / 2, roundi(point.y * ratio.y) - ext_h / 2)
	top_left.x = clampi(top_left.x, 0, maxi(0, img_w - ext_w))
	top_left.y = clampi(top_left.y, 0, maxi(0, img_h - ext_h))
	var extent: Vector2i = Vector2i(clampi(ext_w, 1, img_w - top_left.x), clampi(ext_h, 1, img_h - top_left.y))
	if extent.x <= 0 or extent.y <= 0:
		return null
	var sub: Image = image.get_region(Rect2i(top_left, extent))
	if sub == null or sub.is_empty():
		return null
	return ImageTexture.create_from_image(sub)

func _capture_ready(sequence: int) -> void:
	_pending_capture_cb = Callable()
	if sequence != _open_seq or not visible:
		return
	var screenshot: Texture2D = _capture_world()
	_restore_capture_ui()
	if screenshot != null:
		_snapshot.call("configure", lesson_id, screenshot, false)
	else:
		_snapshot.call("configure", lesson_id, null, false)
	_caption.text = Lessons.text("tutorial_capture") if screenshot != null else Lessons.text("tutorial_illustration")
	modulate.a = 1.0

func _hide_capture_ui() -> void:
	_restore_capture_ui()
	for ui_name: String in ["HUD", "TouchControls"]:
		var item: CanvasItem = get_tree().root.find_child(ui_name, true, false) as CanvasItem
		if item != null:
			_capture_ui.append({"node": item, "color": item.modulate})
			item.modulate.a = 0.0

func _restore_capture_ui() -> void:
	for entry: Dictionary in _capture_ui:
		var item: CanvasItem = entry["node"] as CanvasItem
		if is_instance_valid(item):
			item.modulate = entry["color"] as Color
	_capture_ui.clear()

func _label(text: String, font_size: int = 10) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override(&"font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _build() -> void:
	var shade: ColorRect = ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.035, 0.025, 0.045, 0.75)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)
	_panel = PanelContainer.new()
	_panel.name = "TutorialPanel"
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var base_panel_sb: StyleBox = THEME.get_stylebox(&"panel", &"PanelContainer") if THEME != null else null
	if base_panel_sb != null:
		var panel_sb: StyleBox = base_panel_sb.duplicate()
		panel_sb.content_margin_left = 16.0
		panel_sb.content_margin_right = 14.0
		panel_sb.content_margin_top = 12.0
		panel_sb.content_margin_bottom = 13.0
		_panel.add_theme_stylebox_override(&"panel", panel_sb)
	add_child(_panel)
	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 0)
	margin.add_theme_constant_override(&"margin_right", 0)
	margin.add_theme_constant_override(&"margin_top", 0)
	margin.add_theme_constant_override(&"margin_bottom", 0)
	_panel.add_child(margin)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 6)
	margin.add_child(column)
	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override(&"separation", 10)
	column.add_child(header)
	var titles: VBoxContainer = VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_theme_constant_override(&"separation", 1)
	header.add_child(titles)
	_step = _label("", 8)
	_step.add_theme_color_override(&"font_color", Color("78593d"))
	titles.add_child(_step)
	_title = _label("", 14)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titles.add_child(_title)
	_close = CrossButton.new()
	_close.name = "CloseTutorial"
	_close.custom_minimum_size = Vector2(20, 20)
	_close.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_close.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_close.tooltip_text = Lessons.text("tutorial_close")
	var empty_sb: StyleBoxEmpty = StyleBoxEmpty.new()
	_close.add_theme_stylebox_override(&"normal", empty_sb)
	_close.add_theme_stylebox_override(&"hover", empty_sb)
	_close.add_theme_stylebox_override(&"pressed", empty_sb)
	var focus: StyleBoxFlat = StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.border_color = Color("ffe09b")
	focus.set_border_width_all(1)
	_close.add_theme_stylebox_override(&"focus", focus)
	_close.pressed.connect(close_lesson)
	_setup_close_button_feedback()
	header.add_child(_close)
	_scroll = ScrollContainer.new()
	_scroll.name = "TutorialContent"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.custom_minimum_size = Vector2(0.0, 120.0)
	column.add_child(_scroll)
	var scroll_pad: MarginContainer = MarginContainer.new()
	scroll_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_pad.add_theme_constant_override(&"margin_left", 0)
	scroll_pad.add_theme_constant_override(&"margin_right", 4)
	scroll_pad.add_theme_constant_override(&"margin_top", 1)
	scroll_pad.add_theme_constant_override(&"margin_bottom", 1)
	_scroll.add_child(scroll_pad)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override(&"h_separation", 10)
	_grid.add_theme_constant_override(&"v_separation", 7)
	scroll_pad.add_child(_grid)
	var picture: VBoxContainer = VBoxContainer.new()
	picture.size_flags_horizontal = Control.SIZE_FILL
	_grid.add_child(picture)
	_snapshot = Snapshot.new()
	_snapshot.name = "GameSnapshot"
	_snapshot.custom_minimum_size = Vector2(176, 106)
	picture.add_child(_snapshot)
	_caption = _label("", 8)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	picture.add_child(_caption)
	var details: VBoxContainer = VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override(&"separation", 4)
	_grid.add_child(details)
	_body = _label("", 10)
	_body.custom_minimum_size.x = 156.0
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(_body)
	_controls = VBoxContainer.new()
	_controls.name = "InputBindings"
	_controls.add_theme_constant_override(&"separation", 3)
	details.add_child(_controls)
	_tip = _label("", 9)
	_tip.custom_minimum_size.x = 156.0
	_tip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip.add_theme_color_override(&"font_color", Color("725333"))
	details.add_child(_tip)
	var footer_pad: MarginContainer = MarginContainer.new()
	footer_pad.add_theme_constant_override(&"margin_left", 0)
	footer_pad.add_theme_constant_override(&"margin_right", 0)
	footer_pad.add_theme_constant_override(&"margin_top", 2)
	footer_pad.add_theme_constant_override(&"margin_bottom", 2)
	column.add_child(footer_pad)
	_footer = _label("", 9)
	_footer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	footer_pad.add_child(_footer)

func _refresh_controls() -> void:
	for child: Node in _controls.get_children():
		_controls.remove_child(child)
		child.queue_free()
	for action: String in Lessons.lesson(lesson_id).get("actions", []) as Array:
		if action == "sprint" and device == "touch":
			continue # Kontrol sentuh saat ini tidak menyediakan tombol lari.
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 6)
		_controls.add_child(row)
		var badge: PanelContainer = PanelContainer.new()
		badge.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		if _badge_sb == null:
			var keycap_sb: StorybookStyleBox = StorybookStyleBox.create(&"button", 91)
			keycap_sb.draw_shadow = false
			keycap_sb.content_margin_left = 8.0
			keycap_sb.content_margin_right = 8.0
			keycap_sb.content_margin_top = 5.0
			keycap_sb.content_margin_bottom = 7.0
			_badge_sb = keycap_sb
		if _badge_sb != null:
			badge.add_theme_stylebox_override(&"panel", _badge_sb)
		row.add_child(badge)
		var binding: Label = _label(Lessons.binding(action, device), 9)
		binding.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		binding.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		binding.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		binding.custom_minimum_size = Vector2(64.0, 0.0)
		badge.add_child(binding)
		var explanation: Label = _label(Lessons.text("tutorial_action_" + action), 9)
		explanation.custom_minimum_size.x = 76.0
		explanation.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		explanation.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(explanation)
	var footer_key: String = "pad" if (device == "pad" or device == "xbox" or device == "ps") else device
	var norm_key: String = "kb" if footer_key == "keyboard" else footer_key
	var footer_txt: String = Lessons.text("tutorial_footer_" + norm_key)
	if footer_key == "pad" and footer_txt.contains("%s"):
		var pad_fam: String = device if (device == "xbox" or device == "ps") else ""
		footer_txt = footer_txt % [Lessons.pad_button(JOY_BUTTON_A, pad_fam), Lessons.pad_button(JOY_BUTTON_B, pad_fam)]
	_footer.text = footer_txt
	_tip.text = Lessons.text("tutorial_" + String(lesson_id) + "_tip")
	if lesson_id == &"move" and device == "touch":
		_tip.text = Lessons.text("tutorial_move_tip_touch")

func _layout() -> void:
	if _panel == null:
		return
	var viewport_size: Vector2 = get_viewport_rect().size
	var panel_size: Vector2 = Vector2(
		floorf(minf(440.0, viewport_size.x - 16.0)),
		floorf(minf(248.0, viewport_size.y - 12.0))
	)
	_grid.columns = 1 if panel_size.x < 400.0 else 2
	_scroll.custom_minimum_size.y = floorf(maxf(128.0, panel_size.y - 84.0))
	_panel.size = panel_size
	_panel.position = ((viewport_size - panel_size) * 0.5).floor()
	if _close != null:
		_close.position = _close.position.floor()

func _settle_layout(sequence: int) -> void:
	for iteration: int in range(3):
		await get_tree().process_frame
		if sequence != _open_seq or not visible:
			return
		_layout()
	_play_open_tween()

func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if _panel == null:
		return
	_panel.pivot_offset = Vector2.ZERO
	_panel.pivot_offset_ratio = Vector2(0.5, 0.5)
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		_panel.scale = Vector2.ONE
		_panel.modulate.a = 1.0
		return
	_panel.scale = Vector2(0.95, 0.95)
	_panel.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_ignore_time_scale(true)
	_open_tween.set_parallel(true)
	_open_tween.tween_property(_panel, "scale", Vector2.ONE, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(_panel, "modulate:a", 1.0, TWEEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _setup_close_button_feedback() -> void:
	if _close == null:
		return
	_close.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_close.mouse_entered.connect(_refresh_close_btn_visual)
	_close.mouse_exited.connect(_refresh_close_btn_visual)
	_close.focus_entered.connect(_refresh_close_btn_visual)
	_close.focus_exited.connect(_refresh_close_btn_visual)
	_close.button_down.connect(_refresh_close_btn_visual)
	_close.button_up.connect(_refresh_close_btn_visual)
	_refresh_close_btn_visual()

func _refresh_close_btn_visual() -> void:
	if _close == null:
		return
	_close.pivot_offset = Vector2.ZERO
	_close.pivot_offset_ratio = Vector2(0.5, 0.5)
	_close.scale = Vector2.ONE
	_close.queue_redraw()

func _process(delta: float) -> void:
	if visible and device == "pad" and absf(_scroll_axis) > 0.55:
		_scroll.scroll_vertical += roundi(_scroll_axis * 140.0 * delta)

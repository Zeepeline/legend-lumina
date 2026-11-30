class_name FeatureTooltip
extends Control
## Tooltip aksi interaktif non-blocking di HUD: menampilkan instruksi singkat fitur saat pemain harus melakukannya langsung.

var _highlight_layer: Control = null
var _highlights: Array[ReferenceRect] = []
var _panel: PanelContainer = null
var _title_lbl: Label = null
var _body_lbl: Label = null
var _status_lbl: Label = null

var _active: bool = false
var _pulse_t: float = 0.0


func _ready() -> void:
	name = "FeatureTooltip"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build_ui()


func _process(delta: float) -> void:
	if not _active:
		return
	_pulse_t += delta * 4.5
	var alpha: float = 0.55 + 0.45 * sin(_pulse_t)
	for rr: ReferenceRect in _highlights:
		if is_instance_valid(rr):
			rr.border_color = Color(1.0, 0.85, 0.25, alpha)


func show_action(title_text: String, body_text: String, target_paths: Array = []) -> void:
	_active = true
	_pulse_t = 0.0
	visible = true
	_title_lbl.text = title_text
	_body_lbl.text = body_text
	_status_lbl.text = "Lakukan"
	_status_lbl.modulate = Color(0.95, 0.78, 0.28, 1.0)
	_panel.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_update_highlights(target_paths)


func update_action(body_text: String) -> void:
	if _body_lbl != null:
		_body_lbl.text = body_text


func complete_action(done_text: String = "SELESAI!") -> void:
	if not _active:
		return
	_status_lbl.text = done_text
	_status_lbl.modulate = Color(0.45, 0.92, 0.48, 1.0)
	_clear_highlights()
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if is_inside_tree():
		await get_tree().create_timer(0.65).timeout
	hide_tooltip()


func hide_tooltip() -> void:
	_active = false
	visible = false
	_clear_highlights()


func _build_ui() -> void:
	_highlight_layer = Control.new()
	_highlight_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_highlight_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_highlight_layer)

	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.0
	_panel.anchor_bottom = 0.0
	_panel.offset_left = -122.0
	_panel.offset_right = 78.0
	_panel.offset_top = 4.0
	_panel.offset_bottom = 36.0
	_panel.grow_vertical = Control.GROW_DIRECTION_END
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 5)
	margin.add_theme_constant_override("margin_right", 5)
	margin.add_theme_constant_override("margin_top", 2)
	margin.add_theme_constant_override("margin_bottom", 2)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 1)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vbox)

	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 4)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(header)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.theme_type_variation = &"HeadLabel"
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_title_lbl)

	_status_lbl = Label.new()
	_status_lbl.theme_type_variation = &"HeadLabel"
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_status_lbl)

	_body_lbl = Label.new()
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0, 1.0))
	_body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_body_lbl)


func _update_highlights(target_paths: Array) -> void:
	_clear_highlights()
	var hud: Node = get_tree().root.find_child("HUD", true, false)
	if hud == null or not (hud is Control) or not (hud as Control).visible:
		return
	for p_var: Variant in target_paths:
		var node_path: String = str(p_var)
		var target: Control = hud.get_node_or_null(node_path) as Control
		if target == null or not target.visible:
			continue
		var r: Rect2 = target.get_global_rect()
		var rr: ReferenceRect = ReferenceRect.new()
		rr.editor_only = false
		rr.border_color = Color(1.0, 0.85, 0.25, 1.0)
		rr.border_width = 2.0
		rr.position = r.position - Vector2(2.0, 2.0)
		rr.size = r.size + Vector2(4.0, 4.0)
		rr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_highlight_layer.add_child(rr)
		_highlights.append(rr)


func _clear_highlights() -> void:
	for rr: ReferenceRect in _highlights:
		if is_instance_valid(rr):
			rr.queue_free()
	_highlights.clear()

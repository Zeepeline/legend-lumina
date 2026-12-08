@tool
extends EditorPlugin
## EditorPlugin Audit Peta & Gizmo NPC non-eksklusif untuk Viewport 2D.

const AUDIT_DEBOUNCE_SEC: float = 0.25

var _dock: LuminaMapAuditDock = null
var _dock_scroll: ScrollContainer = null
var _toolbar_btn: Button = null
var _active_root: Node2D = null
var _overlay_enabled: bool = true
var _last_result: Dictionary = {}
var _selected_issue: Dictionary = {}
var _audit_dirty: bool = false
var _debounce_accum: float = 0.0


func _enter_tree() -> void:
	_dock = LuminaMapAuditDock.new()
	_dock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dock.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dock.audit_requested.connect(_run_audit_now)
	_dock.overlay_toggled.connect(_on_overlay_toggled)
	_dock.layers_changed.connect(_on_layers_changed)
	_dock.issue_selected.connect(_on_issue_selected)
	_dock_scroll = ScrollContainer.new()
	_dock_scroll.name = "AuditPetaDock"
	_dock_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_dock_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dock_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dock_scroll.add_child(_dock)
	add_control_to_dock(EditorPlugin.DOCK_SLOT_RIGHT_BL, _dock_scroll)

	_toolbar_btn = Button.new()
	_toolbar_btn.text = "Audit Peta"
	_toolbar_btn.toggle_mode = true
	_toolbar_btn.button_pressed = _overlay_enabled
	_toolbar_btn.tooltip_text = "Tampilkan/sembunyikan overlay rute NPC, life spot, & bentrok"
	_toolbar_btn.visible = false
	_toolbar_btn.toggled.connect(_on_toolbar_toggled)
	add_control_to_container(EditorPlugin.CONTAINER_CANVAS_EDITOR_MENU, _toolbar_btn)

	scene_changed.connect(_on_scene_changed)
	var ur: EditorUndoRedoManager = get_undo_redo()
	if ur != null:
		if ur.has_signal(&"version_changed"):
			ur.connect(&"version_changed", _mark_audit_dirty)
		elif ur.has_signal(&"history_changed"):
			ur.connect(&"history_changed", _mark_audit_dirty)

	var sel: EditorSelection = EditorInterface.get_selection()
	if sel != null and not sel.selection_changed.is_connected(_on_editor_selection_changed):
		sel.selection_changed.connect(_on_editor_selection_changed)

	call_deferred(&"_bind_current_scene")


func _exit_tree() -> void:
	if scene_changed.is_connected(_on_scene_changed):
		scene_changed.disconnect(_on_scene_changed)
	var ur: EditorUndoRedoManager = get_undo_redo()
	if ur != null:
		if ur.has_signal(&"version_changed") and ur.is_connected(&"version_changed", _mark_audit_dirty):
			ur.disconnect(&"version_changed", _mark_audit_dirty)
		elif ur.has_signal(&"history_changed") and ur.is_connected(&"history_changed", _mark_audit_dirty):
			ur.disconnect(&"history_changed", _mark_audit_dirty)
	var sel: EditorSelection = EditorInterface.get_selection()
	if sel != null and sel.selection_changed.is_connected(_on_editor_selection_changed):
		sel.selection_changed.disconnect(_on_editor_selection_changed)
	if _dock_scroll != null:
		remove_control_from_docks(_dock_scroll)
		_dock_scroll.queue_free()
		_dock_scroll = null
		_dock = null
	elif _dock != null:
		remove_control_from_docks(_dock)
		_dock.queue_free()
		_dock = null
	if _toolbar_btn != null:
		remove_control_from_container(EditorPlugin.CONTAINER_CANVAS_EDITOR_MENU, _toolbar_btn)
		_toolbar_btn.queue_free()
		_toolbar_btn = null


func _handles(object: Object) -> bool:
	return object is Node


func _process(delta: float) -> void:
	if not _audit_dirty:
		return
	if _active_root == null or not is_instance_valid(_active_root):
		_audit_dirty = false
		return
	_debounce_accum += delta
	if _debounce_accum >= AUDIT_DEBOUNCE_SEC:
		_audit_dirty = false
		_debounce_accum = 0.0
		_run_audit_now()


func _forward_canvas_draw_over_viewport(overlay: Control) -> void:
	if not _overlay_enabled or _active_root == null or not is_instance_valid(_active_root):
		return
	if _last_result.is_empty() or _dock == null:
		return

	var flags: Dictionary = _dock.get_layer_flags()
	var xform: Transform2D = _active_root.get_viewport_transform() * _active_root.global_transform
	var zoom_scale: float = maxf(0.15, xform.x.length())
	var font: Font = overlay.get_theme_default_font()
	var fsz: int = clampi(overlay.get_theme_default_font_size(), 10, 14)

	if bool(flags.get("routes", true)):
		_draw_npc_routes(overlay, xform, font, fsz)
	if bool(flags.get("life_spots", true)):
		_draw_life_spots(overlay, xform, font, fsz)
	if bool(flags.get("doors", true)):
		_draw_door_links(overlay, xform, zoom_scale, font, fsz)
	if bool(flags.get("conflicts", true)):
		_draw_conflicts(overlay, xform, zoom_scale, font, fsz)
	_draw_selected_highlight(overlay, xform)


func _draw_npc_routes(
	overlay: Control,
	xform: Transform2D,
	font: Font,
	fsz: int
) -> void:
	var route_col: Color = Color(1.0, 0.86, 0.25, 0.78)
	var bad_col: Color = Color(1.0, 0.22, 0.22, 0.95)
	for rv: Variant in _last_result.get("npc_routes", []) as Array:
		var route: Dictionary = rv as Dictionary
		var pts: Array = route.get("points", []) as Array
		if pts.is_empty():
			continue
		var bad_indices: Array = route.get("bad_indices", []) as Array
		var spts: PackedVector2Array = PackedVector2Array()
		for pv: Variant in pts:
			spts.append(xform * (pv as Vector2))

		if spts.size() >= 2:
			for i: int in range(spts.size() - 1):
				overlay.draw_line(spts[i], spts[i + 1], route_col, 1.5)
			if spts.size() >= 3:
				overlay.draw_line(spts[spts.size() - 1], spts[0], Color(1.0, 0.86, 0.25, 0.35), 1.0)

		for i: int in spts.size():
			var sp: Vector2 = spts[i]
			if i in bad_indices:
				overlay.draw_circle(sp, 5.0, bad_col)
				overlay.draw_line(sp - Vector2(5, 5), sp + Vector2(5, 5), Color.WHITE, 1.5)
				overlay.draw_line(sp + Vector2(-5, 5), sp + Vector2(5, -5), Color.WHITE, 1.5)
			else:
				overlay.draw_circle(sp, 3.5, route_col)

		if font != null:
			_draw_label(overlay, font, fsz, spts[0] + Vector2(6, -4), str(route["npc_name"]), route_col)


func _draw_life_spots(
	overlay: Control,
	xform: Transform2D,
	font: Font,
	fsz: int
) -> void:
	var spot_col: Color = Color(0.22, 0.9, 0.84, 0.85)
	var seat_col: Color = Color(0.84, 0.5, 1.0, 0.9)
	var bad_col: Color = Color(1.0, 0.22, 0.22, 0.95)

	for sv: Variant in _last_result.get("life_spots", []) as Array:
		var spot: Dictionary = sv as Dictionary
		var pts: Array = spot.get("points", []) as Array
		var seats: Array = spot.get("seat_points", []) as Array
		var bads: Array = spot.get("bad_points", []) as Array

		for pv: Variant in pts:
			var p: Vector2 = pv as Vector2
			var sp: Vector2 = xform * p
			if p in bads:
				overlay.draw_rect(Rect2(sp - Vector2(5, 5), Vector2(10, 10)), bad_col, false, 2.0)
			else:
				overlay.draw_arc(sp, 4.0, 0.0, TAU, 16, spot_col, 1.5)

		for sev: Variant in seats:
			var ssp: Vector2 = xform * (sev as Vector2)
			var diam: PackedVector2Array = PackedVector2Array([
				ssp + Vector2(0, -5), ssp + Vector2(5, 0), ssp + Vector2(0, 5), ssp + Vector2(-5, 0),
			])
			overlay.draw_colored_polygon(diam, seat_col)

		if font != null and not pts.is_empty():
			_draw_label(
				overlay, font, fsz, (xform * (pts[0] as Vector2)) + Vector2(6, 10), str(spot["id"]), spot_col
			)


func _draw_door_links(
	overlay: Control,
	xform: Transform2D,
	zoom_scale: float,
	font: Font,
	fsz: int
) -> void:
	for dv: Variant in _last_result.get("door_links", []) as Array:
		var link: Dictionary = dv as Dictionary
		var ok: bool = bool(link.get("ok", true))
		var col: Color = Color(0.32, 0.85, 1.0, 0.9) if ok else Color(1.0, 0.25, 0.25, 0.95)
		var rect: Rect2 = link["portal_rect"] as Rect2
		var srect: Rect2 = Rect2(xform * rect.position, rect.size * zoom_scale)
		overlay.draw_rect(srect, Color(col.r, col.g, col.b, 0.16), true)
		overlay.draw_rect(srect, col, false, 1.5)

		var p_sc: Vector2 = xform * (link["portal_pos"] as Vector2)
		if bool(link.get("has_return", false)):
			var r_sc: Vector2 = xform * (link["return_pos"] as Vector2)
			overlay.draw_line(p_sc, r_sc, col, 1.5)
			overlay.draw_circle(r_sc, 4.0, col)

		if font != null:
			var txt: String = "%s->%s" % [str(link["name"]), str(link["target_label"])]
			_draw_label(overlay, font, fsz, srect.position + Vector2(0, -4), txt, col)


func _draw_conflicts(
	overlay: Control,
	xform: Transform2D,
	zoom_scale: float,
	font: Font,
	fsz: int
) -> void:
	for iv: Variant in _last_result.get("issues", []) as Array:
		var iss: Dictionary = iv as Dictionary
		var cat: String = str(iss.get("category", ""))
		if cat != "stuck" and cat != "tree":
			continue
		var sev: String = str(iss.get("severity", "warning"))
		var col: Color = Color(1.0, 0.22, 0.22, 0.95) if sev == "error" else Color(1.0, 0.65, 0.18, 0.9)
		var rect: Rect2 = iss.get("highlight_rect", Rect2()) as Rect2
		if rect.size.x > 0.0 and rect.size.y > 0.0:
			var srect: Rect2 = Rect2(xform * rect.position, rect.size * zoom_scale)
			overlay.draw_rect(srect, Color(col.r, col.g, col.b, 0.18), true)
			overlay.draw_rect(srect, col, false, 2.0)
			if font != null:
				_draw_label(overlay, font, fsz, srect.position + Vector2(2, -4), str(iss["title"]), col)


func _draw_selected_highlight(overlay: Control, xform: Transform2D) -> void:
	if _selected_issue.is_empty():
		return
	var pos: Vector2 = _selected_issue.get("pos", Vector2.ZERO) as Vector2
	var sc: Vector2 = xform * pos
	overlay.draw_arc(sc, 14.0, 0.0, TAU, 28, Color.WHITE, 2.5)
	overlay.draw_arc(sc, 16.0, 0.0, TAU, 28, Color(1.0, 0.25, 0.25, 0.95), 1.5)


func _draw_label(
	overlay: Control,
	font: Font,
	fsz: int,
	pos: Vector2,
	txt: String,
	col: Color
) -> void:
	overlay.draw_string_outline(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, 3, Color.BLACK)
	overlay.draw_string(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, col)


func _bind_current_scene() -> void:
	_on_scene_changed(EditorInterface.get_edited_scene_root())


func _on_scene_changed(scene_root: Node) -> void:
	_active_root = scene_root as Node2D
	_selected_issue = {}
	_audit_dirty = false
	var valid: bool = _active_root != null and is_instance_valid(_active_root)
	if _toolbar_btn != null:
		_toolbar_btn.visible = valid
	if valid:
		_run_audit_now()
	else:
		_last_result = {}
		if _dock != null:
			_dock.set_audit_result({"region_id": "-", "summary": {"total_issues": 0}, "issues": []})
			_dock.clear_selected_coord()
	update_overlays()


func _mark_audit_dirty() -> void:
	_audit_dirty = true
	_debounce_accum = 0.0


func _run_audit_now() -> void:
	if _active_root == null or not is_instance_valid(_active_root):
		return
	_last_result = LuminaMapAuditEngine.run_audit(_active_root)
	var total: int = int((_last_result.get("summary", {}) as Dictionary).get("total_issues", 0))
	if _toolbar_btn != null:
		_toolbar_btn.text = "Audit Peta" if total == 0 else ("Audit Peta (%d)" % total)
	if _dock != null:
		_dock.set_audit_result(_last_result)
	update_overlays()


func _on_toolbar_toggled(pressed: bool) -> void:
	_overlay_enabled = pressed
	if _dock != null:
		_dock.set_overlay_enabled(pressed)
	update_overlays()


func _on_overlay_toggled(enabled: bool) -> void:
	_overlay_enabled = enabled
	if _toolbar_btn != null and _toolbar_btn.button_pressed != enabled:
		_toolbar_btn.set_pressed_no_signal(enabled)
	update_overlays()


func _on_layers_changed() -> void:
	update_overlays()


func _on_issue_selected(issue: Dictionary) -> void:
	_selected_issue = issue
	var npath: NodePath = issue.get("node_path", NodePath("")) as NodePath
	if _active_root != null and is_instance_valid(_active_root) and not npath.is_empty():
		var target: Node = _active_root.get_node_or_null(npath)
		if target != null:
			var sel: EditorSelection = EditorInterface.get_selection()
			if sel != null:
				sel.clear()
				sel.add_node(target)
	update_overlays()


func _on_editor_selection_changed() -> void:
	if _dock == null:
		return
	var sel: EditorSelection = EditorInterface.get_selection()
	if sel == null:
		return
	var nodes: Array[Node] = sel.get_selected_nodes()
	if nodes.is_empty():
		_dock.clear_selected_coord()
		return
	var first: Node = nodes[0]
	if first is Node2D and _active_root != null and is_instance_valid(_active_root):
		var local_pos: Vector2 = (first as Node2D).position
		if first != _active_root and _active_root.is_ancestor_of(first):
			local_pos = _active_root.to_local((first as Node2D).global_position)
		_dock.set_selected_coord(local_pos, str(first.name))
	else:
		_dock.clear_selected_coord()

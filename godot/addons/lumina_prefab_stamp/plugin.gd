@tool
extends EditorPlugin
## EditorPlugin Cap Prefab: menampilkan ghost preview multi-layer & menanam prefab ke YSorted.

const TOOL_META: StringName = &"lumina_active_canvas_tool"
const TOOL_ID: String = "prefab_stamp"

var _dock: LuminaPrefabStampDock = null
var _dock_scroll: ScrollContainer = null
var _toolbar_btn: Button = null
var _active_root: Node2D = null
var _stamp_active: bool = false
var _has_hover: bool = false
var _hover_world_pos: Vector2 = Vector2.ZERO


func _enter_tree() -> void:
	_dock = LuminaPrefabStampDock.new()
	_dock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dock.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dock.stamp_toggled.connect(_on_dock_stamp_toggled)
	_dock.prefab_selected.connect(_on_prefab_selected)
	_dock.settings_changed.connect(_on_settings_changed)
	_dock_scroll = ScrollContainer.new()
	_dock_scroll.name = "CapPrefabDock"
	_dock_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_dock_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dock_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dock_scroll.add_child(_dock)
	add_control_to_dock(EditorPlugin.DOCK_SLOT_RIGHT_BL, _dock_scroll)

	_toolbar_btn = Button.new()
	_toolbar_btn.text = "Cap Prefab"
	_toolbar_btn.toggle_mode = true
	_toolbar_btn.tooltip_text = "Aktifkan Mode Cap Prefab 2D (LMB Pasang / F Flip / Esc Batal)"
	_toolbar_btn.visible = false
	_toolbar_btn.toggled.connect(_on_toolbar_toggled)
	add_control_to_container(EditorPlugin.CONTAINER_CANVAS_EDITOR_MENU, _toolbar_btn)

	scene_changed.connect(_on_scene_changed)
	call_deferred(&"_bind_current_scene")


func _exit_tree() -> void:
	_set_stamp_active(false)
	if scene_changed.is_connected(_on_scene_changed):
		scene_changed.disconnect(_on_scene_changed)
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


func _process(_delta: float) -> void:
	if not _stamp_active:
		return
	var base: Control = EditorInterface.get_base_control()
	if base != null and str(base.get_meta(TOOL_META, "")) != TOOL_ID:
		_set_stamp_active(false)


func _forward_canvas_gui_input(event: InputEvent) -> bool:
	if not _stamp_active or _active_root == null or not is_instance_valid(_active_root):
		return false
	if not _is_owning_canvas_tool() or _dock == null:
		return false

	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed:
			if kev.keycode == KEY_ESCAPE:
				_set_stamp_active(false)
				return true
			if kev.keycode == KEY_F:
				if _dock.swap_to_flip_variant():
					update_overlays()
				return true
		return false

	if event is InputEventMouseMotion:
		var mev: InputEventMouseMotion = event as InputEventMouseMotion
		_hover_world_pos = _screen_to_world(mev.position)
		_has_hover = true
		update_overlays()
		return false

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		_hover_world_pos = _screen_to_world(mb.position)
		_has_hover = true
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_stamp_at_world_pos(_hover_world_pos)
			return true
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				_set_stamp_active(false)
			return true

	return false


func _forward_canvas_draw_over_viewport(overlay: Control) -> void:
	if not _stamp_active or not _has_hover or _active_root == null or not is_instance_valid(_active_root):
		return
	if not _is_owning_canvas_tool() or _dock == null:
		return

	var entry: Dictionary = _dock.get_selected_entry()
	if entry.is_empty():
		return

	var snap_px: int = _dock.get_snap_px()
	var snap_pos: Vector2 = LuminaPrefabCatalog.snap_position(_hover_world_pos, snap_px)
	var xform: Transform2D = _active_root.get_viewport_transform() * _active_root.global_transform
	var zoom_scale: float = maxf(0.15, xform.x.length())
	var layers: Array[Dictionary] = LuminaPrefabCatalog.extract_preview_layers(str(entry["path"]))

	var ghost_col: Color = Color(1.0, 1.0, 1.0, 0.65)
	for layer: Dictionary in layers:
		var tex: Texture2D = layer["texture"] as Texture2D
		if tex == null:
			continue
		var src_rect: Rect2 = layer["src_rect"] as Rect2
		var lrect: Rect2 = layer["local_rect"] as Rect2
		var dst_pos: Vector2 = xform * (snap_pos + lrect.position)
		var dst_sz: Vector2 = lrect.size * zoom_scale
		if bool(layer["flip_h"]):
			overlay.draw_set_transform(dst_pos + Vector2(dst_sz.x, 0.0), 0.0, Vector2(-1.0, 1.0))
			overlay.draw_texture_rect_region(tex, Rect2(Vector2.ZERO, dst_sz), src_rect, ghost_col)
			overlay.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			overlay.draw_texture_rect_region(tex, Rect2(dst_pos, dst_sz), src_rect, ghost_col)

	var origin_sc: Vector2 = xform * snap_pos
	var accent: Color = Color(0.32, 0.92, 1.0, 0.95)
	overlay.draw_line(origin_sc - Vector2(8.0, 0.0), origin_sc + Vector2(8.0, 0.0), accent, 1.5)
	overlay.draw_line(origin_sc - Vector2(0.0, 8.0), origin_sc + Vector2(0.0, 8.0), accent, 1.5)
	overlay.draw_arc(origin_sc, 4.0, 0.0, TAU, 16, accent, 1.5)

	var font: Font = overlay.get_theme_default_font()
	var fsz: int = overlay.get_theme_default_font_size()
	if font != null:
		var lbl: String = "%s (%d, %d)" % [
			str(entry["display_name"]), int(snap_pos.x), int(snap_pos.y)
		]
		var tpos: Vector2 = origin_sc + Vector2(10.0, 16.0)
		overlay.draw_string_outline(font, tpos, lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, 3, Color.BLACK)
		overlay.draw_string(font, tpos, lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, accent)


func _stamp_at_world_pos(world_pos: Vector2) -> void:
	if _dock == null or _active_root == null or not is_instance_valid(_active_root):
		return
	var entry: Dictionary = _dock.get_selected_entry()
	if entry.is_empty():
		return
	var parent: Node = _resolve_target_parent()
	if parent == null:
		return

	var snap_px: int = _dock.get_snap_px()
	var inst: Node2D = LuminaPrefabCatalog.instantiate_prefab(
		str(entry["path"]), parent, world_pos, snap_px
	)
	if inst == null:
		return

	var ur: EditorUndoRedoManager = get_undo_redo()
	if ur != null:
		ur.create_action("Lumina Cap Prefab: %s" % str(entry["display_name"]))
		ur.add_do_method(parent, &"add_child", inst)
		ur.add_do_property(inst, &"owner", _active_root)
		ur.add_do_reference(inst)
		ur.add_undo_method(parent, &"remove_child", inst)
		ur.commit_action(true)
	else:
		parent.add_child(inst)
		inst.owner = _active_root

	if not _dock.get_keep_stamp_mode():
		_set_stamp_active(false)
		var sel: EditorSelection = EditorInterface.get_selection()
		if sel != null:
			sel.clear()
			sel.add_node(inst)


func _resolve_target_parent() -> Node:
	if _active_root == null:
		return null
	if _dock != null and _dock.get_place_under_selected():
		var sel: EditorSelection = EditorInterface.get_selection()
		if sel != null:
			var nodes: Array[Node] = sel.get_selected_nodes()
			if not nodes.is_empty() and _active_root.is_ancestor_of(nodes[0]):
				return nodes[0]
	var ysorted: Node = _active_root.get_node_or_null(^"YSorted")
	return ysorted if ysorted != null else _active_root


func _bind_current_scene() -> void:
	_on_scene_changed(EditorInterface.get_edited_scene_root())


func _on_scene_changed(scene_root: Node) -> void:
	_active_root = scene_root as Node2D
	var valid: bool = _active_root != null and is_instance_valid(_active_root)
	if _toolbar_btn != null:
		_toolbar_btn.visible = valid
	if not valid:
		_set_stamp_active(false)
	update_overlays()


func _on_dock_stamp_toggled(active: bool) -> void:
	_set_stamp_active(active)


func _on_toolbar_toggled(pressed: bool) -> void:
	_set_stamp_active(pressed)


func _on_prefab_selected(_entry: Dictionary) -> void:
	if not _stamp_active and _active_root != null and is_instance_valid(_active_root):
		_set_stamp_active(true)
	update_overlays()


func _on_settings_changed() -> void:
	update_overlays()


func _set_stamp_active(active: bool) -> void:
	if _active_root == null or not is_instance_valid(_active_root):
		active = false
	_stamp_active = active
	var base: Control = EditorInterface.get_base_control()
	if base != null:
		if active:
			base.set_meta(TOOL_META, TOOL_ID)
			_ensure_canvas_selection()
		elif str(base.get_meta(TOOL_META, "")) == TOOL_ID:
			base.set_meta(TOOL_META, "")
	if _dock != null:
		_dock.set_stamp_active(active)
	if _toolbar_btn != null and _toolbar_btn.button_pressed != active:
		_toolbar_btn.set_pressed_no_signal(active)
	update_overlays()


func _ensure_canvas_selection() -> void:
	if _active_root == null or not is_instance_valid(_active_root):
		return
	var sel: EditorSelection = EditorInterface.get_selection()
	if sel == null:
		return
	if sel.get_selected_nodes().is_empty():
		var target: Node = _active_root.get_node_or_null(^"YSorted")
		if target == null:
			target = _active_root
		sel.add_node(target)


func _is_owning_canvas_tool() -> bool:
	var base: Control = EditorInterface.get_base_control()
	return base == null or str(base.get_meta(TOOL_META, "")) == TOOL_ID


func _screen_to_world(screen_pos: Vector2) -> Vector2:
	if _active_root == null:
		return screen_pos
	var xform: Transform2D = _active_root.get_viewport_transform() * _active_root.global_transform
	return xform.affine_inverse() * screen_pos

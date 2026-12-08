@tool
extends EditorPlugin
## EditorPlugin Kuas Alam: menyemprotkan & menghapus vegetasi/prop langsung di Viewport 2D.

const TOOL_META: StringName = &"lumina_active_canvas_tool"
const TOOL_ID: String = "scatter_brush"

var _dock: LuminaScatterDock = null
var _dock_scroll: ScrollContainer = null
var _toolbar_btn: Button = null
var _active_root: Node2D = null
var _brush_active: bool = false

var _has_hover: bool = false
var _hover_world_pos: Vector2 = Vector2.ZERO
var _is_stroking: bool = false
var _stroke_mode: String = ""
var _last_stroke_pos: Vector2 = Vector2.ZERO

var _stroke_ctx: Dictionary = {}
var _reserved_names: Dictionary = {}
var _planted_entries: Array[Dictionary] = []
var _erased_nodes: Array[Dictionary] = []
var _deco_changes: Dictionary = {}


func _enter_tree() -> void:
	_dock = LuminaScatterDock.new()
	_dock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dock.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dock.brush_toggled.connect(_on_dock_brush_toggled)
	_dock.settings_changed.connect(_on_dock_settings_changed)
	_dock_scroll = ScrollContainer.new()
	_dock_scroll.name = "KuasAlamDock"
	_dock_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_dock_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dock_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dock_scroll.add_child(_dock)
	add_control_to_dock(EditorPlugin.DOCK_SLOT_RIGHT_BL, _dock_scroll)

	_toolbar_btn = Button.new()
	_toolbar_btn.text = "Kuas Alam"
	_toolbar_btn.toggle_mode = true
	_toolbar_btn.tooltip_text = "Aktifkan Kuas Alam 2D (LMB Tanam / RMB Hapus)"
	_toolbar_btn.visible = false
	_toolbar_btn.toggled.connect(_on_toolbar_toggled)
	add_control_to_container(EditorPlugin.CONTAINER_CANVAS_EDITOR_MENU, _toolbar_btn)

	scene_changed.connect(_on_scene_changed)
	call_deferred(&"_bind_current_scene")


func _exit_tree() -> void:
	_cancel_active_stroke()
	_set_brush_active(false)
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
	if not _brush_active:
		return
	var base: Control = EditorInterface.get_base_control()
	if base != null and str(base.get_meta(TOOL_META, "")) != TOOL_ID:
		_cancel_active_stroke()
		_set_brush_active(false)


func _forward_canvas_gui_input(event: InputEvent) -> bool:
	if not _brush_active or _active_root == null or not is_instance_valid(_active_root):
		return false
	if not _is_owning_canvas_tool():
		return false

	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and kev.keycode == KEY_ESCAPE:
			_cancel_active_stroke()
			_set_brush_active(false)
			return true
		return false

	if event is InputEventMouseMotion:
		var mev: InputEventMouseMotion = event as InputEventMouseMotion
		_hover_world_pos = _screen_to_world(mev.position)
		_has_hover = true
		if _is_stroking:
			var step_dist: float = maxf(10.0, _dock.get_radius() * 0.35)
			if _hover_world_pos.distance_to(_last_stroke_pos) >= step_dist:
				_last_stroke_pos = _hover_world_pos
				_apply_stroke_step(_hover_world_pos)
			update_overlays()
			return true
		update_overlays()
		return false

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.shift_pressed:
			if mb.pressed and _dock != null:
				_dock.set_radius(_dock.get_radius() + 8.0)
				update_overlays()
			return true
		if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.shift_pressed:
			if mb.pressed and _dock != null:
				_dock.set_radius(_dock.get_radius() - 8.0)
				update_overlays()
			return true

		_hover_world_pos = _screen_to_world(mb.position)
		_has_hover = true
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_begin_stroke("plant", _hover_world_pos)
			elif _is_stroking and _stroke_mode == "plant":
				_commit_stroke()
			update_overlays()
			return true
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				_begin_stroke("erase", _hover_world_pos)
			elif _is_stroking and _stroke_mode == "erase":
				_commit_stroke()
			update_overlays()
			return true

	return false


func _forward_canvas_draw_over_viewport(overlay: Control) -> void:
	if not _brush_active or not _has_hover or _active_root == null or not is_instance_valid(_active_root):
		return
	if not _is_owning_canvas_tool() or _dock == null:
		return

	var xform: Transform2D = _active_root.get_viewport_transform() * _active_root.global_transform
	var screen_pos: Vector2 = xform * _hover_world_pos
	var zoom_scale: float = maxf(0.1, xform.x.length())
	var radius: float = _dock.get_radius()
	var screen_r: float = radius * zoom_scale

	var erasing: bool = _is_stroking and _stroke_mode == "erase"
	var ring_col: Color = Color(0.95, 0.32, 0.28, 0.92) if erasing else Color(0.28, 0.92, 0.48, 0.92)
	var fill_col: Color = Color(ring_col.r, ring_col.g, ring_col.b, 0.12)
	overlay.draw_circle(screen_pos, screen_r, fill_col)
	overlay.draw_arc(screen_pos, screen_r, 0.0, TAU, 48, ring_col, 1.5)
	overlay.draw_line(
		screen_pos - Vector2(5.0, 0.0),
		screen_pos + Vector2(5.0, 0.0),
		ring_col,
		1.5
	)
	overlay.draw_line(
		screen_pos - Vector2(0.0, 5.0),
		screen_pos + Vector2(0.0, 5.0),
		ring_col,
		1.5
	)

	var pdef: Dictionary = LuminaScatterEngine.get_preset_def(_dock.get_selected_preset())
	var label_txt: String = "%s (r=%d)" % [str(pdef["label"]), int(roundf(radius))]
	var font: Font = overlay.get_theme_default_font()
	var fsz: int = overlay.get_theme_default_font_size()
	if font != null:
		var tpos: Vector2 = screen_pos + Vector2(-screen_r * 0.6, -screen_r - 8.0)
		overlay.draw_string_outline(font, tpos, label_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, 3, Color.BLACK)
		overlay.draw_string(font, tpos, label_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, ring_col)


func _bind_current_scene() -> void:
	_on_scene_changed(EditorInterface.get_edited_scene_root())


func _on_scene_changed(scene_root: Node) -> void:
	_cancel_active_stroke()
	_active_root = scene_root as Node2D
	var valid: bool = _active_root != null and is_instance_valid(_active_root)
	if _toolbar_btn != null:
		_toolbar_btn.visible = valid
	if _dock != null:
		if valid:
			var rid: String = LuminaScatterEngine.detect_region_id(_active_root)
			var biome: String = LuminaScatterEngine.resolve_biome(_active_root, _dock.get_selected_biome())
			_dock.set_detected_region_hint(rid, biome)
		else:
			_dock.set_detected_region_hint("", "")
			_set_brush_active(false)
	update_overlays()


func _on_dock_brush_toggled(active: bool) -> void:
	_set_brush_active(active)


func _on_toolbar_toggled(pressed: bool) -> void:
	_set_brush_active(pressed)


func _on_dock_settings_changed() -> void:
	if _dock != null and _active_root != null and is_instance_valid(_active_root):
		var rid: String = LuminaScatterEngine.detect_region_id(_active_root)
		var biome: String = LuminaScatterEngine.resolve_biome(_active_root, _dock.get_selected_biome())
		_dock.set_detected_region_hint(rid, biome)
	update_overlays()


func _set_brush_active(active: bool) -> void:
	if _active_root == null or not is_instance_valid(_active_root):
		active = false
	_brush_active = active
	var base: Control = EditorInterface.get_base_control()
	if base != null:
		if active:
			base.set_meta(TOOL_META, TOOL_ID)
			_ensure_canvas_selection()
		elif str(base.get_meta(TOOL_META, "")) == TOOL_ID:
			base.set_meta(TOOL_META, "")
	if _dock != null:
		_dock.set_brush_active(active)
	if _toolbar_btn != null and _toolbar_btn.button_pressed != active:
		_toolbar_btn.set_pressed_no_signal(active)
	if not active:
		_cancel_active_stroke()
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


func _begin_stroke(mode: String, world_pos: Vector2) -> void:
	_cancel_active_stroke()
	_is_stroking = true
	_stroke_mode = mode
	_last_stroke_pos = world_pos
	_stroke_ctx = LuminaScatterEngine.build_context(_active_root)
	_reserved_names.clear()
	_planted_entries.clear()
	_erased_nodes.clear()
	_deco_changes.clear()
	_apply_stroke_step(world_pos)


func _apply_stroke_step(world_pos: Vector2) -> void:
	if _dock == null or _active_root == null or _stroke_ctx.is_empty():
		return
	var opts: Dictionary = _dock.get_scatter_options()
	var preset: String = str(opts["preset"])
	var radius: float = float(opts["radius"])

	if _stroke_mode == "plant":
		if preset == "ground_deco":
			var deco: TileMapLayer = _stroke_ctx.get("deco", null) as TileMapLayer
			if deco == null:
				return
			var cells: Array[Dictionary] = LuminaScatterEngine.plan_deco_cells(
				_stroke_ctx, world_pos, opts
			)
			for item: Dictionary in cells:
				var c: Vector2i = item["cell"] as Vector2i
				deco.set_cell(
					c,
					int(item["source_id"]),
					item["atlas"] as Vector2i,
					int(item["alt"])
				)
				if not _deco_changes.has(c):
					_deco_changes[c] = item
		else:
			var ysorted: Node = _stroke_ctx.get("ysorted", _active_root) as Node
			var planned: Array[Dictionary] = LuminaScatterEngine.plan_scatter_nodes(
				_stroke_ctx, world_pos, opts
			)
			if planned.is_empty():
				return
			LuminaScatterEngine.register_planted_in_context(_stroke_ctx, planned)
			for entry: Dictionary in planned:
				var node: Node2D = LuminaScatterEngine.instantiate_planned_node(
					entry, ysorted, _reserved_names
				)
				if node != null:
					ysorted.add_child(node)
					node.owner = _active_root
					_planted_entries.append({"parent": ysorted, "node": node})
		return

	if _stroke_mode == "erase":
		if preset == "ground_deco":
			var deco: TileMapLayer = _stroke_ctx.get("deco", null) as TileMapLayer
			if deco == null:
				return
			var hits: Array[Dictionary] = LuminaScatterEngine.find_erasable_deco_cells(
				_active_root, world_pos, radius
			)
			for item: Dictionary in hits:
				var c: Vector2i = item["cell"] as Vector2i
				deco.erase_cell(c)
				if not _deco_changes.has(c):
					_deco_changes[c] = item
		else:
			var nodes: Array[Node2D] = LuminaScatterEngine.find_erasable_nodes(
				_active_root,
				world_pos,
				radius,
				preset,
				_dock.get_erase_matching_only()
			)
			for n2: Node2D in nodes:
				n2.visible = false
				_erased_nodes.append({"parent": n2.get_parent(), "node": n2})


func _commit_stroke() -> void:
	if not _is_stroking:
		return
	var ur: EditorUndoRedoManager = get_undo_redo()
	var mode: String = _stroke_mode
	_is_stroking = false
	_stroke_mode = ""

	if mode == "plant":
		if not _planted_entries.is_empty() and ur != null:
			ur.create_action("Lumina Kuas Alam: Tanam (%d)" % _planted_entries.size())
			for item: Dictionary in _planted_entries:
				var parent: Node = item["parent"] as Node
				var node: Node2D = item["node"] as Node2D
				parent.remove_child(node)
				ur.add_do_method(parent, &"add_child", node)
				ur.add_do_property(node, &"owner", _active_root)
				ur.add_do_reference(node)
				ur.add_undo_method(parent, &"remove_child", node)
			ur.commit_action(true)
		elif not _deco_changes.is_empty() and ur != null:
			var deco: TileMapLayer = _stroke_ctx.get("deco", null) as TileMapLayer
			if deco != null:
				ur.create_action("Lumina Kuas Alam: Tanam Bunga Lantai")
				for item_v: Variant in _deco_changes.values():
					var item: Dictionary = item_v as Dictionary
					var c: Vector2i = item["cell"] as Vector2i
					_restore_deco_cell(deco, item)
					ur.add_do_method(
						deco, &"set_cell", c, int(item["source_id"]), item["atlas"], int(item["alt"])
					)
					_add_undo_deco_method(ur, deco, item)
				ur.commit_action(true)
	elif mode == "erase":
		if not _erased_nodes.is_empty() and ur != null:
			ur.create_action("Lumina Kuas Alam: Hapus (%d)" % _erased_nodes.size())
			for item: Dictionary in _erased_nodes:
				var parent: Node = item["parent"] as Node
				var node: Node2D = item["node"] as Node2D
				node.visible = true
				ur.add_do_method(parent, &"remove_child", node)
				ur.add_undo_method(parent, &"add_child", node)
				ur.add_undo_property(node, &"owner", _active_root)
				ur.add_undo_reference(node)
			ur.commit_action(true)
		elif not _deco_changes.is_empty() and ur != null:
			var deco: TileMapLayer = _stroke_ctx.get("deco", null) as TileMapLayer
			if deco != null:
				ur.create_action("Lumina Kuas Alam: Hapus Bunga Lantai")
				for item_v: Variant in _deco_changes.values():
					var item: Dictionary = item_v as Dictionary
					var c: Vector2i = item["cell"] as Vector2i
					_restore_deco_cell(deco, item)
					ur.add_do_method(deco, &"erase_cell", c)
					_add_undo_deco_method(ur, deco, item)
				ur.commit_action(true)

	_planted_entries.clear()
	_erased_nodes.clear()
	_deco_changes.clear()
	_stroke_ctx.clear()


func _cancel_active_stroke() -> void:
	if not _is_stroking:
		return
	for item: Dictionary in _planted_entries:
		var parent: Node = item["parent"] as Node
		var node: Node2D = item["node"] as Node2D
		if is_instance_valid(parent) and is_instance_valid(node) and node.get_parent() == parent:
			parent.remove_child(node)
			node.queue_free()
	for item: Dictionary in _erased_nodes:
		var node: Node2D = item["node"] as Node2D
		if is_instance_valid(node):
			node.visible = true
	var deco: TileMapLayer = _stroke_ctx.get("deco", null) as TileMapLayer
	if deco != null and is_instance_valid(deco):
		for item_v: Variant in _deco_changes.values():
			_restore_deco_cell(deco, item_v as Dictionary)
	_is_stroking = false
	_stroke_mode = ""
	_planted_entries.clear()
	_erased_nodes.clear()
	_deco_changes.clear()
	_stroke_ctx.clear()


func _restore_deco_cell(deco: TileMapLayer, item: Dictionary) -> void:
	var c: Vector2i = item["cell"] as Vector2i
	var old_src: int = int(item["old_src"])
	if old_src == -1:
		deco.erase_cell(c)
	else:
		deco.set_cell(c, old_src, item["old_atlas"] as Vector2i, int(item["old_alt"]))


func _add_undo_deco_method(
	ur: EditorUndoRedoManager,
	deco: TileMapLayer,
	item: Dictionary
) -> void:
	var c: Vector2i = item["cell"] as Vector2i
	var old_src: int = int(item["old_src"])
	if old_src == -1:
		ur.add_undo_method(deco, &"erase_cell", c)
	else:
		ur.add_undo_method(
			deco, &"set_cell", c, old_src, item["old_atlas"] as Vector2i, int(item["old_alt"])
		)

@tool
extends EditorPlugin
## EditorPlugin Lumina Pixel Cleaner: bersihkan noise, shading, & warna berlebih di Editor.

var _editor_dock: EditorDock = null
var _dock_scroll: ScrollContainer = null
var _dock: LuminaPixelCleanerDock = null
var _toolbar_btn: Button = null
var _file_dialog: EditorFileDialog = null
var _ref_dialog: EditorFileDialog = null


func _enter_tree() -> void:
	_dock = LuminaPixelCleanerDock.new()
	_dock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dock.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dock.pick_from_node_requested.connect(_on_pick_from_node)
	_dock.pick_from_filesystem_requested.connect(_on_pick_from_filesystem)
	_dock.browse_png_requested.connect(_on_browse_png)
	_dock.browse_ref_png_requested.connect(_on_browse_ref_png)
	_dock.apply_paths_requested.connect(_on_apply_paths)
	_dock.restore_paths_requested.connect(_on_restore_paths)

	_dock_scroll = ScrollContainer.new()
	_dock_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_dock_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dock_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dock_scroll.add_child(_dock)

	_editor_dock = EditorDock.new()
	_editor_dock.title = "Pixel Cleaner"
	_editor_dock.layout_key = "lumina_pixel_cleaner"
	_editor_dock.default_slot = EditorDock.DOCK_SLOT_RIGHT_BL
	_editor_dock.available_layouts = EditorDock.DOCK_LAYOUT_ALL
	_editor_dock.add_child(_dock_scroll)
	add_dock(_editor_dock)

	_toolbar_btn = Button.new()
	_toolbar_btn.text = "Pixel Cleaner"
	_toolbar_btn.tooltip_text = "Muat sprite dari node terpilih ke Lumina Pixel Cleaner"
	_toolbar_btn.pressed.connect(_on_toolbar_pressed)
	add_control_to_container(EditorPlugin.CONTAINER_CANVAS_EDITOR_MENU, _toolbar_btn)

	_file_dialog = _make_png_dialog(EditorFileDialog.FILE_MODE_OPEN_FILES)
	_file_dialog.files_selected.connect(_on_files_chosen)
	EditorInterface.get_base_control().add_child(_file_dialog)

	_ref_dialog = _make_png_dialog(EditorFileDialog.FILE_MODE_OPEN_FILE)
	_ref_dialog.file_selected.connect(_on_ref_file_chosen)
	EditorInterface.get_base_control().add_child(_ref_dialog)


func _exit_tree() -> void:
	for dlg: EditorFileDialog in [_file_dialog, _ref_dialog]:
		if dlg != null:
			if dlg.get_parent() != null:
				dlg.get_parent().remove_child(dlg)
			dlg.queue_free()
	_file_dialog = null
	_ref_dialog = null
	if _editor_dock != null:
		remove_dock(_editor_dock)
		_editor_dock.queue_free()
		_editor_dock = null
	elif _dock != null:
		remove_control_from_docks(_dock)
		_dock.queue_free()
	_dock_scroll = null
	_dock = null
	if _toolbar_btn != null:
		remove_control_from_container(EditorPlugin.CONTAINER_CANVAS_EDITOR_MENU, _toolbar_btn)
		_toolbar_btn.queue_free()
		_toolbar_btn = null


func _make_png_dialog(mode: EditorFileDialog.FileMode) -> EditorFileDialog:
	var dlg: EditorFileDialog = EditorFileDialog.new()
	dlg.file_mode = mode
	dlg.access = EditorFileDialog.ACCESS_RESOURCES
	dlg.current_dir = "res://assets/art"
	dlg.add_filter("*.png", "Gambar PNG")
	return dlg


func _focus_dock() -> void:
	if _editor_dock != null:
		_editor_dock.open()
		_editor_dock.make_visible()
	if _dock_scroll != null:
		_activate_parent_tab(_dock_scroll)
	elif _dock != null:
		_activate_parent_tab(_dock)


func _activate_parent_tab(ctrl: Control) -> void:
	var p: Node = ctrl.get_parent()
	var cur: Control = ctrl
	while p != null:
		if p is TabContainer:
			var tc: TabContainer = p as TabContainer
			var idx: int = tc.get_tab_idx_from_control(cur)
			if idx >= 0:
				tc.current_tab = idx
			return
		if p is Control:
			cur = p as Control
		p = p.get_parent()


func _on_toolbar_pressed() -> void:
	_focus_dock()
	_on_pick_from_node()


func _on_pick_from_node() -> void:
	if _dock == null:
		return
	var sel: EditorSelection = EditorInterface.get_selection()
	var paths: Array[String] = []
	if sel != null:
		var seen: Dictionary = {}
		for node: Node in sel.get_selected_nodes():
			for p: String in LuminaPixelCleanerEngine.collect_png_paths_from_node(node):
				if not seen.has(p):
					seen[p] = true
					paths.append(p)
	if paths.is_empty():
		var root_node: Node = EditorInterface.get_edited_scene_root()
		if root_node != null:
			paths = LuminaPixelCleanerEngine.collect_png_paths_from_node(root_node)
	paths.sort()
	_dock.set_targets(paths)
	if paths.is_empty():
		_dock.set_status_message("Tidak ditemukan Sprite2D bertekstur PNG pada node terpilih.")


func _on_pick_from_filesystem() -> void:
	if _dock == null:
		return
	var sel_paths: PackedStringArray = EditorInterface.get_selected_paths()
	var pngs: Array[String] = LuminaPixelCleanerEngine.collect_png_paths_from_selection(sel_paths)
	_dock.set_targets(pngs)
	if pngs.is_empty():
		_dock.set_status_message("Pilih file .png atau folder di dock FileSystem lalu klik lagi.")


func _on_browse_png() -> void:
	if _file_dialog != null:
		_file_dialog.popup_centered_ratio(0.65)


func _on_browse_ref_png() -> void:
	if _ref_dialog != null:
		_ref_dialog.popup_centered_ratio(0.65)


func _on_files_chosen(files: PackedStringArray) -> void:
	if _dock == null:
		return
	var pngs: Array[String] = LuminaPixelCleanerEngine.collect_png_paths_from_selection(files)
	_dock.set_targets(pngs)
	_focus_dock()


func _on_ref_file_chosen(file_path: String) -> void:
	if _dock != null and file_path.to_lower().ends_with(".png"):
		_dock.set_reference_png(file_path)


func _on_apply_paths(paths: Array[String], opts: Dictionary) -> void:
	var updated: PackedStringArray = PackedStringArray()
	var errs: int = 0
	for p: String in paths:
		var res: Dictionary = LuminaPixelCleanerEngine.apply_clean_to_file(p, opts)
		if bool(res.get("ok", false)):
			updated.append(p)
		else:
			errs += 1
	if not updated.is_empty():
		EditorInterface.get_resource_filesystem().reimport_files(updated)
	if _dock != null:
		_dock.refresh_preview()
		_dock.set_status_message(
			"Selesai: %d PNG dibersihkan (%d gagal). Cadangan aman di user://." % [
				updated.size(), errs
			]
		)


func _on_restore_paths(paths: Array[String]) -> void:
	var restored: PackedStringArray = PackedStringArray()
	for p: String in paths:
		if LuminaPixelCleanerEngine.restore_from_backup(p):
			restored.append(p)
	if not restored.is_empty():
		EditorInterface.get_resource_filesystem().reimport_files(restored)
	if _dock != null:
		_dock.refresh_preview()
		_dock.set_status_message("Dipulihkan: %d PNG kembali ke versi asli." % restored.size())

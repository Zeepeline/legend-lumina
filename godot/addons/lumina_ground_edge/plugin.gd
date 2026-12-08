@tool
extends EditorPlugin
## EditorPlugin untuk menyinkronkan GroundEdge & GroundDeco secara real-time saat mengedit GroundTerrain.

const POLL_INTERVAL: float = 0.10
const LEGACY_TRAP_LAYERS: Array[String] = ["GroundDirt", "GroundSand", "GroundGrass", "GroundWater"]

var _auto_enabled: bool = true
var _sync_queued: bool = false
var _is_syncing: bool = false
var _poll_accum: float = 0.0

var _active_root: Node = null
var _active_terrain: TileMapLayer = null
var _active_water: TileMapLayer = null
var _snapshot: Dictionary = {}
var _last_terrain_bytes: PackedByteArray = PackedByteArray()
var _last_water_bytes: PackedByteArray = PackedByteArray()
var _deco_cache: Dictionary = {}

var _toolbar_box: HBoxContainer = null
var _auto_toggle: CheckButton = null
var _refresh_btn: Button = null
var _select_terrain_btn: Button = null


func _enter_tree() -> void:
	_toolbar_box = HBoxContainer.new()
	_toolbar_box.visible = false

	_auto_toggle = CheckButton.new()
	_auto_toggle.text = "Auto Tepian"
	_auto_toggle.tooltip_text = "Otomatis perbarui gerigi GroundEdge 8-arah saat melukis di GroundTerrain"
	_auto_toggle.button_pressed = _auto_enabled
	_auto_toggle.toggled.connect(_on_auto_toggled)
	_toolbar_box.add_child(_auto_toggle)

	_refresh_btn = Button.new()
	_refresh_btn.text = "Segarkan Tepian"
	_refresh_btn.tooltip_text = "Hitung ulang seluruh tepian GroundEdge pada peta yang sedang dibuka"
	_refresh_btn.pressed.connect(_on_refresh_pressed)
	_toolbar_box.add_child(_refresh_btn)

	_select_terrain_btn = Button.new()
	_select_terrain_btn.text = "Pilih GroundTerrain"
	_select_terrain_btn.tooltip_text = "Pilih layer GroundTerrain agar panel TileMap di bawah langsung terbuka dan Auto Tepian aktif"
	_select_terrain_btn.pressed.connect(_on_select_terrain_pressed)
	_toolbar_box.add_child(_select_terrain_btn)

	add_control_to_container(EditorPlugin.CONTAINER_CANVAS_EDITOR_MENU, _toolbar_box)
	scene_changed.connect(_on_scene_changed)

	var sel: EditorSelection = EditorInterface.get_selection()
	if sel != null and not sel.selection_changed.is_connected(_on_selection_changed):
		sel.selection_changed.connect(_on_selection_changed)

	var ur: EditorUndoRedoManager = get_undo_redo()
	if ur != null:
		if ur.has_signal(&"version_changed"):
			ur.connect(&"version_changed", _on_undo_redo_changed)
		elif ur.has_signal(&"history_changed"):
			ur.connect(&"history_changed", _on_undo_redo_changed)

	call_deferred(&"_bind_current_scene")


func _exit_tree() -> void:
	_unbind_terrain()
	if scene_changed.is_connected(_on_scene_changed):
		scene_changed.disconnect(_on_scene_changed)

	var sel: EditorSelection = EditorInterface.get_selection()
	if sel != null and sel.selection_changed.is_connected(_on_selection_changed):
		sel.selection_changed.disconnect(_on_selection_changed)

	var ur: EditorUndoRedoManager = get_undo_redo()
	if ur != null:
		if ur.has_signal(&"version_changed") and ur.is_connected(&"version_changed", _on_undo_redo_changed):
			ur.disconnect(&"version_changed", _on_undo_redo_changed)
		elif ur.has_signal(&"history_changed") and ur.is_connected(&"history_changed", _on_undo_redo_changed):
			ur.disconnect(&"history_changed", _on_undo_redo_changed)

	if _toolbar_box != null:
		remove_control_from_container(EditorPlugin.CONTAINER_CANVAS_EDITOR_MENU, _toolbar_box)
		_toolbar_box.queue_free()
		_toolbar_box = null


func _bind_current_scene() -> void:
	var root: Node = EditorInterface.get_edited_scene_root()
	_on_scene_changed(root)


func _on_scene_changed(scene_root: Node) -> void:
	_unbind_terrain()
	_active_root = scene_root
	_deco_cache.clear()
	_snapshot.clear()

	var valid: bool = false
	if scene_root != null and is_instance_valid(scene_root):
		var terrain: TileMapLayer = scene_root.get_node_or_null(^"GroundTerrain") as TileMapLayer
		var edge: TileMapLayer = scene_root.get_node_or_null(^"GroundEdge") as TileMapLayer
		if terrain != null and edge != null:
			_active_terrain = terrain
			_active_water = scene_root.get_node_or_null(^"GroundWater") as TileMapLayer
			_snapshot = LuminaGroundEdgeSync.snapshot_terrain(terrain)
			_last_terrain_bytes = terrain.tile_map_data
			_last_water_bytes = _active_water.tile_map_data if _active_water != null else PackedByteArray()
			if not terrain.changed.is_connected(_on_terrain_changed):
				terrain.changed.connect(_on_terrain_changed)
			if not terrain.tree_exiting.is_connected(_unbind_terrain):
				terrain.tree_exiting.connect(_unbind_terrain)
			if _active_water != null and not _active_water.changed.is_connected(_on_terrain_changed):
				_active_water.changed.connect(_on_terrain_changed)
			valid = true

	if _toolbar_box != null:
		_toolbar_box.visible = valid
	_update_selection_hint()


func _process(delta: float) -> void:
	if not _auto_enabled or _is_syncing or _sync_queued:
		return
	if _active_terrain == null or not is_instance_valid(_active_terrain):
		return
	_poll_accum += delta
	if _poll_accum < POLL_INTERVAL:
		return
	_poll_accum = 0.0
	var water_dirty: bool = (
		_active_water != null
		and is_instance_valid(_active_water)
		and _active_water.tile_map_data != _last_water_bytes
	)
	if _active_terrain.tile_map_data != _last_terrain_bytes or water_dirty:
		_queue_sync()


func _unbind_terrain() -> void:
	if _active_terrain != null and is_instance_valid(_active_terrain):
		if _active_terrain.changed.is_connected(_on_terrain_changed):
			_active_terrain.changed.disconnect(_on_terrain_changed)
		if _active_terrain.tree_exiting.is_connected(_unbind_terrain):
			_active_terrain.tree_exiting.disconnect(_unbind_terrain)
	if _active_water != null and is_instance_valid(_active_water):
		if _active_water.changed.is_connected(_on_terrain_changed):
			_active_water.changed.disconnect(_on_terrain_changed)
	_active_terrain = null
	_active_water = null
	_active_root = null
	_snapshot.clear()
	_last_terrain_bytes = PackedByteArray()
	_last_water_bytes = PackedByteArray()
	_poll_accum = 0.0
	_sync_queued = false


func _on_terrain_changed() -> void:
	_queue_sync()


func _on_undo_redo_changed() -> void:
	_queue_sync()


func _queue_sync() -> void:
	if not _auto_enabled or _is_syncing or _sync_queued:
		return
	if _active_root == null or _active_terrain == null:
		return
	_sync_queued = true
	call_deferred(&"_flush_sync")


func _flush_sync() -> void:
	_sync_queued = false
	if not _auto_enabled or _is_syncing:
		return
	if _active_root == null or not is_instance_valid(_active_root):
		_unbind_terrain()
		return
	if _active_terrain == null or not is_instance_valid(_active_terrain):
		_unbind_terrain()
		return
	if EditorInterface.get_edited_scene_root() != _active_root:
		_on_scene_changed(EditorInterface.get_edited_scene_root())
		return

	_is_syncing = true
	LuminaGroundEdgeSync.migrate_water_layer_to_terrain(_active_root)
	var changed: Array[Vector2i] = LuminaGroundEdgeSync.diff_and_update_snapshot(
		_active_terrain, _snapshot
	)
	_last_terrain_bytes = _active_terrain.tile_map_data
	if _active_water != null and is_instance_valid(_active_water):
		_last_water_bytes = _active_water.tile_map_data
	if not changed.is_empty():
		var stats: Dictionary = LuminaGroundEdgeSync.sync_cells_and_neighbors(
			_active_root, changed, true, _deco_cache
		)
		print_verbose(
			"LuminaGroundEdgeSync: %d sel terrain -> %d edge, %d deco bersih, %d deco pulih" % [
				changed.size(),
				int(stats["edges_updated"]),
				int(stats["deco_cleaned"]),
				int(stats["deco_restored"]),
			]
		)
	_is_syncing = false


func _on_auto_toggled(pressed: bool) -> void:
	_auto_enabled = pressed
	if pressed and _active_terrain != null and is_instance_valid(_active_terrain):
		_queue_sync()


func _on_selection_changed() -> void:
	_update_selection_hint()


func _update_selection_hint() -> void:
	if _select_terrain_btn == null:
		return
	var sel: EditorSelection = EditorInterface.get_selection()
	var on_legacy: bool = false
	var legacy_name: String = ""
	if sel != null and _active_terrain != null and is_instance_valid(_active_terrain):
		for n: Node in sel.get_selected_nodes():
			if n != null and LEGACY_TRAP_LAYERS.has(n.name):
				on_legacy = true
				legacy_name = n.name
				break
	if on_legacy:
		_select_terrain_btn.text = "⚠ %s (Lama) -> GroundTerrain" % legacy_name
		_select_terrain_btn.modulate = Color(1.0, 0.82, 0.36, 1.0)
	else:
		_select_terrain_btn.text = "Pilih GroundTerrain"
		_select_terrain_btn.modulate = Color(1.0, 1.0, 1.0, 1.0)


func _on_select_terrain_pressed() -> void:
	if _active_terrain == null or not is_instance_valid(_active_terrain):
		return
	var sel: EditorSelection = EditorInterface.get_selection()
	if sel == null:
		return
	sel.clear()
	sel.add_node(_active_terrain)
	EditorInterface.edit_node(_active_terrain)
	_update_selection_hint()


func _on_refresh_pressed() -> void:
	if _active_root == null or not is_instance_valid(_active_root):
		return
	if _is_syncing:
		return
	_is_syncing = true
	LuminaGroundEdgeSync.migrate_water_layer_to_terrain(_active_root)
	var stats: Dictionary = LuminaGroundEdgeSync.sync_all(_active_root, true)
	if _active_terrain != null and is_instance_valid(_active_terrain):
		_snapshot = LuminaGroundEdgeSync.snapshot_terrain(_active_terrain)
		_last_terrain_bytes = _active_terrain.tile_map_data
	if _active_water != null and is_instance_valid(_active_water):
		_last_water_bytes = _active_water.tile_map_data
	_is_syncing = false
	if int(stats["edges_updated"]) > 0 or int(stats["deco_cleaned"]) > 0:
		EditorInterface.mark_scene_as_unsaved()
	print_verbose(
		"LuminaGroundEdgeSync (manual): %d edge, %d deco bersih" % [
			int(stats["edges_updated"]),
			int(stats["deco_cleaned"]),
		]
	)

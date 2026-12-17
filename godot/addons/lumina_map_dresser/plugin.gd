@tool
extends EditorPlugin
## EditorPlugin Rias Peta. Pratinjau memakai node tanpa owner, jadi tidak pernah ikut tersimpan.

var _dock: LuminaDresserDock = null
var _dock_scroll: ScrollContainer = null
var _preview_nodes: Array[Node] = []
var _hidden_nodes: Array[CanvasItem] = []


func _enter_tree() -> void:
	_dock = LuminaDresserDock.new()
	_dock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dock.preview_pressed.connect(_on_preview_pressed)
	_dock.apply_pressed.connect(_on_apply_pressed)
	_dock.clear_pressed.connect(_on_clear_pressed)
	_dock.options_changed.connect(_on_options_changed)
	_dock_scroll = ScrollContainer.new()
	_dock_scroll.name = "Rias Peta"
	_dock_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_dock_scroll.add_child(_dock)
	add_control_to_dock(EditorPlugin.DOCK_SLOT_RIGHT_BL, _dock_scroll)
	scene_changed.connect(_on_scene_changed)


func _exit_tree() -> void:
	_close_preview()
	if scene_changed.is_connected(_on_scene_changed):
		scene_changed.disconnect(_on_scene_changed)
	if _dock_scroll != null:
		remove_control_from_docks(_dock_scroll)
		_dock_scroll.queue_free()
		_dock_scroll = null
		_dock = null


## Dipanggil editor tepat sebelum menyimpan: riasan asli harus tampil lagi.
func _apply_changes() -> void:
	_close_preview()


func _on_scene_changed(_root: Node) -> void:
	_close_preview()
	_dock.set_status("")


func _on_options_changed() -> void:
	if not _preview_nodes.is_empty():
		_show_preview()


func _on_preview_pressed() -> void:
	if _preview_nodes.is_empty():
		_show_preview()
	else:
		_close_preview()
		_dock.set_status("Pratinjau ditutup. Peta tidak berubah.")


func _show_preview() -> void:
	_close_preview()
	var root: Node = _valid_root()
	if root == null:
		return
	var opts: Dictionary = _dock.get_options()
	var made: Array[Dictionary] = build_nodes(root, opts)
	for old: Node in LuminaDresserEngine.find_existing(
		root, opts["tone"], opts["plants"], opts["paving"], opts["depth"]
	):
		var item: CanvasItem = old as CanvasItem
		if item.visible:
			item.visible = false
			_hidden_nodes.append(item)
	for entry: Dictionary in made:
		var node: Node = entry["node"]
		if not bool(entry["is_plant"]):
			node.name = "Pratinjau" + str(node.name)
		_attach(entry["parent"], node, int(entry["index"]))
		_preview_nodes.append(node)
	_dock.set_previewing(not _preview_nodes.is_empty())
	_dock.set_status("PRATINJAU, belum disimpan.\n" + _summary(made))


func _close_preview() -> void:
	for node: Node in _preview_nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.queue_free()
	_preview_nodes.clear()
	for item: CanvasItem in _hidden_nodes:
		if is_instance_valid(item):
			item.visible = true
	_hidden_nodes.clear()
	if _dock != null:
		_dock.set_previewing(false)


func _on_apply_pressed() -> void:
	_close_preview()
	var root: Node = _valid_root()
	if root == null:
		return
	var opts: Dictionary = _dock.get_options()
	var made: Array[Dictionary] = build_nodes(root, opts)
	if made.is_empty():
		_dock.set_status("Tidak ada yang bisa dirias dengan pilihan ini.")
		return
	_commit(root, opts, made, "Rias Peta: Terapkan")
	_dock.set_status(_summary(made) + "\nSimpan scene untuk menetapkan. Ctrl/Cmd+Z untuk batal.")


func _on_clear_pressed() -> void:
	_close_preview()
	var root: Node = _valid_root()
	if root == null:
		return
	var none: Array[Dictionary] = []
	_commit(root, _dock.get_options(), none, "Rias Peta: Hapus")
	_dock.set_status("Riasan yang dicentang dihapus. Ctrl/Cmd+Z untuk batal.")


func _valid_root() -> Node:
	var root: Node = EditorInterface.get_edited_scene_root()
	if LuminaDresserEngine.get_terrain(root) == null or root.scene_file_path.is_empty():
		_dock.set_status("Buka dulu peta luar ruangan yang punya GroundTerrain.")
		return null
	return root


## Node baru untuk riasan terpilih, belum masuk scene: {node, parent, index, is_plant}.
static func build_nodes(root: Node, opts: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var slot: int = LuminaDresserEngine.get_terrain(root).get_index() + 1
	if opts["paving"]:
		var paving: TileMapLayer = LuminaDresserEngine.make_paving_node(root)
		if paving != null:
			out.append({"node": paving, "parent": root, "index": slot, "is_plant": false})
	# Semua di slot yang sama: yang dipasang belakangan berakhir paling bawah.
	if opts["depth"]:
		var deep: Image = LuminaDresserEngine.build_depth_image(root, opts["seed"])
		if deep != null:
			var depth: Sprite2D = LuminaDresserEngine.make_depth_node(
				root, LuminaDresserEngine.make_tone_texture(deep)
			)
			out.append({"node": depth, "parent": root, "index": slot, "is_plant": false})
	if opts["tone"]:
		var img: Image = LuminaDresserEngine.build_tone_image(root, opts["strength"], opts["seed"])
		if img != null:
			var tone: Sprite2D = LuminaDresserEngine.make_tone_node(
				root, LuminaDresserEngine.make_tone_texture(img)
			)
			out.append({"node": tone, "parent": root, "index": slot, "is_plant": false})
	if opts["plants"]:
		var biome: String = LuminaScatterEngine.resolve_biome(root, opts["biome"])
		var parent: Node = LuminaDresserEngine.plant_parent(root)
		var names: Dictionary = {}
		for plan: Dictionary in LuminaDresserEngine.plan_plants(
			root, biome, opts["density"], opts["seed"]
		):
			var plant: Node2D = LuminaScatterEngine.instantiate_planned_node(plan, parent, names)
			if plant != null:
				plant.set_meta(LuminaDresserEngine.DRESS_META, true)
				out.append({"node": plant, "parent": parent, "index": -1, "is_plant": true})
	return out


func _commit(root: Node, opts: Dictionary, made: Array[Dictionary], title: String) -> void:
	var ur: EditorUndoRedoManager = get_undo_redo()
	var old_nodes: Array[Node] = LuminaDresserEngine.find_existing(
		root, opts["tone"], opts["plants"], opts["paving"], opts["depth"]
	)
	ur.create_action(title, UndoRedo.MERGE_DISABLE, root)
	for node: Node in old_nodes:
		ur.add_do_method(node.get_parent(), &"remove_child", node)
	for entry: Dictionary in made:
		var node: Node = entry["node"]
		if node is Sprite2D:
			var path: String = LuminaDresserEngine.tone_path(root)
			if node.name == LuminaDresserEngine.DEPTH_NAME:
				path = LuminaDresserEngine.depth_path(root)
			var tex: Texture2D = (node as Sprite2D).texture
			var old_tex: Texture2D = null
			if ResourceLoader.exists(path):
				old_tex = load(path) as Texture2D
			ur.add_do_method(self, &"_store_tone", path, tex)
			ur.add_undo_method(self, &"_store_tone", path, old_tex)
		ur.add_do_method(self, &"_attach_owned", entry["parent"], node, int(entry["index"]), root)
		ur.add_do_reference(node)
		ur.add_undo_method(entry["parent"], &"remove_child", node)
	# Urut naik supaya setiap node lama kembali ke posisi pohon semula.
	for node: Node in old_nodes:
		ur.add_undo_method(
			self, &"_attach_owned", node.get_parent(), node, node.get_index(), root
		)
		ur.add_undo_reference(node)
	ur.commit_action()


func _attach_owned(parent: Node, node: Node, index: int, root: Node) -> void:
	_attach(parent, node, index)
	node.owner = root


func _attach(parent: Node, node: Node, index: int) -> void:
	parent.add_child(node)
	if index >= 0:
		parent.move_child(node, mini(index, parent.get_child_count() - 1))


func _store_tone(path: String, tex: Texture2D) -> void:
	if tex == null:
		return
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	tex.take_over_path(path)
	var err: Error = ResourceSaver.save(tex, path)
	if err != OK:
		push_error("Rias Peta: gagal menyimpan %s (%s)" % [path, error_string(err)])


func _summary(made: Array[Dictionary]) -> String:
	var plants: int = 0
	var parts: PackedStringArray = []
	for entry: Dictionary in made:
		if entry["is_plant"]:
			plants += 1
		elif entry["node"] is Sprite2D:
			var is_depth: bool = str(entry["node"].name).ends_with(LuminaDresserEngine.DEPTH_NAME)
			parts.append("air dalam" if is_depth else "gradasi")
		else:
			parts.append("paving %d sel" % (entry["node"] as TileMapLayer).get_used_cells().size())
	if plants > 0:
		parts.append("%d rumpun" % plants)
	return "Hasil: " + (", ".join(parts) if not parts.is_empty() else "kosong")

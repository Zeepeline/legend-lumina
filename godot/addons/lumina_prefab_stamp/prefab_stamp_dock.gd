@tool
class_name LuminaPrefabStampDock
extends VBoxContainer
## Panel katalog visual prefab bangunan & properti untuk Lumina Cap Prefab.

signal stamp_toggled(active: bool)
signal prefab_selected(entry: Dictionary)
signal settings_changed

const SNAP_OPTIONS: Array[int] = [1, 8, 16]
const ICON_PX: int = 48
const HYDRATE_PER_FRAME: int = 16

var _stamp_check: CheckButton = null
var _refresh_btn: Button = null
var _search_edit: LineEdit = null
var _cat_opt: OptionButton = null
var _snap_opt: OptionButton = null
var _keep_check: CheckBox = null
var _parent_sel_check: CheckBox = null
var _flip_btn: Button = null
var _list: ItemList = null
var _status_label: Label = null

var _all_entries: Array[Dictionary] = []
var _filtered_entries: Array[Dictionary] = []
var _selected_path: String = ""
var _pending_hydrate_idx: int = 0


func _init() -> void:
	name = "CapPrefabDock"
	_build_ui()
	refresh_catalog()


func _process(_delta: float) -> void:
	if _list == null or _pending_hydrate_idx >= _filtered_entries.size():
		set_process(false)
		return
	var end_idx: int = mini(_filtered_entries.size(), _pending_hydrate_idx + HYDRATE_PER_FRAME)
	for i: int in range(_pending_hydrate_idx, end_idx):
		var path: String = str(_filtered_entries[i]["path"])
		var icon: Texture2D = LuminaPrefabCatalog.get_thumbnail_icon(path, ICON_PX)
		if icon != null and i < _list.item_count:
			_list.set_item_icon(i, icon)
	_pending_hydrate_idx = end_idx
	if _pending_hydrate_idx >= _filtered_entries.size():
		set_process(false)


func refresh_catalog() -> void:
	_all_entries = LuminaPrefabCatalog.scan_catalog()
	_apply_filter()


func hydrate_all_icons_now() -> void:
	if _list == null:
		return
	for i: int in _filtered_entries.size():
		var path: String = str(_filtered_entries[i]["path"])
		var icon: Texture2D = LuminaPrefabCatalog.get_thumbnail_icon(path, ICON_PX)
		if icon != null and i < _list.item_count:
			_list.set_item_icon(i, icon)
	_pending_hydrate_idx = _filtered_entries.size()
	set_process(false)


func set_stamp_active(active: bool) -> void:
	if _stamp_check != null and _stamp_check.button_pressed != active:
		_stamp_check.set_pressed_no_signal(active)
	_update_status()


func is_stamp_active() -> bool:
	return _stamp_check != null and _stamp_check.button_pressed


func get_selected_entry() -> Dictionary:
	for entry: Dictionary in _filtered_entries:
		if str(entry["path"]) == _selected_path:
			return entry
	for entry: Dictionary in _all_entries:
		if str(entry["path"]) == _selected_path:
			return entry
	return {}


func select_by_path(scene_path: String) -> bool:
	if scene_path.is_empty():
		return false
	for i: int in _filtered_entries.size():
		if str(_filtered_entries[i]["path"]) == scene_path:
			_selected_path = scene_path
			if _list != null:
				_list.select(i)
				_list.ensure_current_is_visible()
			_update_flip_button()
			_update_status()
			prefab_selected.emit(_filtered_entries[i])
			return true
	for entry: Dictionary in _all_entries:
		if str(entry["path"]) == scene_path:
			_selected_path = scene_path
			_update_flip_button()
			_update_status()
			prefab_selected.emit(entry)
			return true
	return false


func swap_to_flip_variant() -> bool:
	var cur: Dictionary = get_selected_entry()
	var fpath: String = str(cur.get("flip_path", ""))
	if fpath.is_empty():
		return false
	return select_by_path(fpath)


func get_snap_px() -> int:
	if _snap_opt == null:
		return 8
	var idx: int = clampi(_snap_opt.selected, 0, SNAP_OPTIONS.size() - 1)
	return SNAP_OPTIONS[idx]


func get_keep_stamp_mode() -> bool:
	return _keep_check == null or _keep_check.button_pressed


func get_place_under_selected() -> bool:
	return _parent_sel_check != null and _parent_sel_check.button_pressed


func get_filtered_count() -> int:
	return _filtered_entries.size()


func get_total_count() -> int:
	return _all_entries.size()


func _build_ui() -> void:
	add_theme_constant_override(&"separation", 5)

	var top_row: HBoxContainer = HBoxContainer.new()
	_stamp_check = CheckButton.new()
	_stamp_check.text = "Mode Cap (LMB)"
	_stamp_check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stamp_check.toggled.connect(_on_stamp_toggled)
	top_row.add_child(_stamp_check)

	_refresh_btn = Button.new()
	_refresh_btn.text = "Segarkan"
	_refresh_btn.pressed.connect(refresh_catalog)
	top_row.add_child(_refresh_btn)
	add_child(top_row)

	_search_edit = LineEdit.new()
	_search_edit.placeholder_text = "Cari prefab (rumah, kios, sumur...)"
	_search_edit.clear_button_enabled = true
	_search_edit.text_changed.connect(_on_search_changed)
	add_child(_search_edit)

	var cat_row: HBoxContainer = HBoxContainer.new()
	_cat_opt = OptionButton.new()
	_cat_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for cat: String in LuminaPrefabCatalog.CATEGORIES:
		_cat_opt.add_item(cat)
	_cat_opt.item_selected.connect(_on_category_selected)
	cat_row.add_child(_cat_opt)

	_snap_opt = OptionButton.new()
	_snap_opt.add_item("Bebas 1px")
	_snap_opt.add_item("Grid 8px")
	_snap_opt.add_item("Grid 16px")
	_snap_opt.select(1)
	_snap_opt.item_selected.connect(_on_snap_selected)
	cat_row.add_child(_snap_opt)
	add_child(cat_row)

	var opt_row: HBoxContainer = HBoxContainer.new()
	_keep_check = CheckBox.new()
	_keep_check.text = "Tetap Mode Cap"
	_keep_check.button_pressed = true
	_keep_check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_keep_check.toggled.connect(_on_option_toggled)
	opt_row.add_child(_keep_check)

	_flip_btn = Button.new()
	_flip_btn.text = "Varian Flip (F)"
	_flip_btn.disabled = true
	_flip_btn.pressed.connect(_on_flip_pressed)
	opt_row.add_child(_flip_btn)
	add_child(opt_row)

	_parent_sel_check = CheckBox.new()
	_parent_sel_check.text = "Taruh ke Node Terpilih (bawaan: YSorted)"
	_parent_sel_check.button_pressed = false
	_parent_sel_check.toggled.connect(_on_option_toggled)
	add_child(_parent_sel_check)

	_list = ItemList.new()
	_list.custom_minimum_size = Vector2(0.0, 200.0)
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.icon_mode = ItemList.ICON_MODE_LEFT
	_list.fixed_icon_size = Vector2i(ICON_PX, ICON_PX)
	_list.max_columns = 1
	_list.add_theme_constant_override(&"v_separation", 4)
	_list.item_selected.connect(_on_list_item_selected)
	_list.item_activated.connect(_on_list_item_activated)
	add_child(_list)

	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_status_label)


func _apply_filter() -> void:
	var cat: String = "Semua"
	if _cat_opt != null and _cat_opt.selected >= 0:
		cat = LuminaPrefabCatalog.CATEGORIES[_cat_opt.selected]
	var query: String = _search_edit.text if _search_edit != null else ""
	_filtered_entries = LuminaPrefabCatalog.filter_entries(_all_entries, cat, query)

	if _list != null:
		_list.clear()
		var sel_idx: int = -1
		for i: int in _filtered_entries.size():
			var entry: Dictionary = _filtered_entries[i]
			var cats: Array = entry.get("categories", []) as Array
			var tag: String = ", ".join(PackedStringArray(cats))
			var label_txt: String = "%s (%s)" % [str(entry["display_name"]), tag]
			var idx: int = _list.add_item(label_txt)
			_list.set_item_tooltip(idx, str(entry["path"]))
			if str(entry["path"]) == _selected_path:
				sel_idx = idx
		if sel_idx >= 0:
			_list.select(sel_idx)
		elif not _filtered_entries.is_empty():
			_selected_path = str(_filtered_entries[0]["path"])
			_list.select(0)

	_pending_hydrate_idx = 0
	set_process(not _filtered_entries.is_empty())
	_update_flip_button()
	_update_status()


func _update_flip_button() -> void:
	if _flip_btn == null:
		return
	var cur: Dictionary = get_selected_entry()
	_flip_btn.disabled = str(cur.get("flip_path", "")).is_empty()


func _update_status() -> void:
	if _status_label == null:
		return
	var cur: Dictionary = get_selected_entry()
	var sel_name: String = str(cur.get("display_name", "-"))
	var mode_txt: String = "CAP AKTIF (LMB)" if is_stamp_active() else "Siap"
	_status_label.text = "%d/%d prefab | %s | Terpilih: %s\nF: Flip | RMB / Esc: Keluar" % [
		_filtered_entries.size(),
		_all_entries.size(),
		mode_txt,
		sel_name,
	]


func _on_stamp_toggled(pressed: bool) -> void:
	_update_status()
	stamp_toggled.emit(pressed)


func _on_search_changed(_text: String) -> void:
	_apply_filter()
	settings_changed.emit()


func _on_category_selected(_idx: int) -> void:
	_apply_filter()
	settings_changed.emit()


func _on_snap_selected(_idx: int) -> void:
	settings_changed.emit()


func _on_option_toggled(_pressed: bool) -> void:
	settings_changed.emit()


func _on_flip_pressed() -> void:
	if swap_to_flip_variant():
		settings_changed.emit()


func _on_list_item_selected(idx: int) -> void:
	if idx < 0 or idx >= _filtered_entries.size():
		return
	var entry: Dictionary = _filtered_entries[idx]
	_selected_path = str(entry["path"])
	_update_flip_button()
	_update_status()
	prefab_selected.emit(entry)
	settings_changed.emit()


func _on_list_item_activated(idx: int) -> void:
	_on_list_item_selected(idx)
	if not is_stamp_active():
		set_stamp_active(true)
		stamp_toggled.emit(true)

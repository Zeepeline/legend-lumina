@tool
class_name LuminaMapAuditDock
extends VBoxContainer
## Panel UI untuk Lumina Audit Peta & Gizmo NPC.

signal audit_requested
signal overlay_toggled(enabled: bool)
signal layers_changed
signal issue_selected(issue: Dictionary)

var _summary_label: Label = null
var _overlay_check: CheckButton = null
var _reaudit_btn: Button = null
var _routes_check: CheckBox = null
var _spots_check: CheckBox = null
var _doors_check: CheckBox = null
var _conflicts_check: CheckBox = null
var _issue_list: ItemList = null
var _detail_label: Label = null
var _coord_label: Label = null
var _copy_btn: Button = null

var _issues: Array[Dictionary] = []
var _selected_coord: Vector2 = Vector2.ZERO
var _has_coord: bool = false


func _init() -> void:
	name = "AuditPetaDock"
	_build_ui()


func set_overlay_enabled(enabled: bool) -> void:
	if _overlay_check != null and _overlay_check.button_pressed != enabled:
		_overlay_check.set_pressed_no_signal(enabled)


func is_overlay_enabled() -> bool:
	return _overlay_check == null or _overlay_check.button_pressed


func get_layer_flags() -> Dictionary:
	return {
		"routes": _routes_check == null or _routes_check.button_pressed,
		"life_spots": _spots_check == null or _spots_check.button_pressed,
		"doors": _doors_check == null or _doors_check.button_pressed,
		"conflicts": _conflicts_check == null or _conflicts_check.button_pressed,
	}


func set_audit_result(result: Dictionary) -> void:
	_issues.clear()
	if _issue_list != null:
		_issue_list.clear()

	var rid: String = str(result.get("region_id", "-"))
	var summary: Dictionary = result.get("summary", {}) as Dictionary
	var total: int = int(summary.get("total_issues", 0))
	var raw_issues: Array = result.get("issues", []) as Array

	if _summary_label != null:
		if total == 0:
			_summary_label.text = "Peta: %s | 0 Masalah (Bersih)" % rid
			_summary_label.modulate = Color(0.45, 0.95, 0.55)
		else:
			_summary_label.text = (
				"Peta: %s | %d Temuan (Stuck:%d Pohon:%d Pintu:%d Jadwal:%d Spot:%d)"
				% [
					rid,
					total,
					int(summary.get("stuck", 0)),
					int(summary.get("tree", 0)),
					int(summary.get("door", 0)),
					int(summary.get("schedule", 0)),
					int(summary.get("life_spot", 0)),
				]
			)
			_summary_label.modulate = Color(1.0, 0.55, 0.45)

	for iv: Variant in raw_issues:
		var iss: Dictionary = iv as Dictionary
		_issues.append(iss)
		if _issue_list != null:
			var sev: String = str(iss.get("severity", "warning"))
			var prefix: String = "[!]" if sev == "error" else "[?]"
			var idx: int = _issue_list.add_item("%s %s" % [prefix, str(iss.get("title", ""))])
			var item_col: Color = Color(1.0, 0.45, 0.45) if sev == "error" else Color(1.0, 0.85, 0.4)
			_issue_list.set_item_custom_fg_color(idx, item_col)

	if _detail_label != null:
		if _issues.is_empty():
			_detail_label.text = "Semua entitas, jadwal, & pintu aman."
		else:
			_detail_label.text = "Klik temuan di daftar untuk menyorot lokasi di peta."


func set_selected_coord(pos: Vector2, node_name: String) -> void:
	_has_coord = true
	_selected_coord = pos.round()
	if _coord_label != null:
		_coord_label.text = "%s: Vector2(%d, %d)" % [
			node_name, int(_selected_coord.x), int(_selected_coord.y)
		]
	if _copy_btn != null:
		_copy_btn.disabled = false


func clear_selected_coord() -> void:
	_has_coord = false
	if _coord_label != null:
		_coord_label.text = "Pilih node di scene untuk menyalin Vector2"
	if _copy_btn != null:
		_copy_btn.disabled = true


func _build_ui() -> void:
	add_theme_constant_override(&"separation", 5)

	_summary_label = Label.new()
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_label.text = "Lumina Audit Peta"
	add_child(_summary_label)

	var top_row: HBoxContainer = HBoxContainer.new()
	_reaudit_btn = Button.new()
	_reaudit_btn.text = "Audit Ulang"
	_reaudit_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reaudit_btn.pressed.connect(_on_reaudit_pressed)
	top_row.add_child(_reaudit_btn)

	_overlay_check = CheckButton.new()
	_overlay_check.text = "Overlay 2D"
	_overlay_check.button_pressed = true
	_overlay_check.toggled.connect(_on_overlay_toggled)
	top_row.add_child(_overlay_check)
	add_child(top_row)

	var layer_box: GridContainer = GridContainer.new()
	layer_box.columns = 2
	_routes_check = _make_layer_check("Rute NPC")
	_spots_check = _make_layer_check("Life Spot")
	_doors_check = _make_layer_check("Pintu/Portal")
	_conflicts_check = _make_layer_check("Bentrok/Pohon")
	layer_box.add_child(_routes_check)
	layer_box.add_child(_spots_check)
	layer_box.add_child(_doors_check)
	layer_box.add_child(_conflicts_check)
	add_child(layer_box)

	_issue_list = ItemList.new()
	_issue_list.custom_minimum_size = Vector2(0.0, 150.0)
	_issue_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_issue_list.item_selected.connect(_on_issue_item_selected)
	add_child(_issue_list)

	_detail_label = Label.new()
	_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_label.text = "Belum ada audit dijalankan."
	add_child(_detail_label)

	var sep: HSeparator = HSeparator.new()
	add_child(sep)

	var coord_row: HBoxContainer = HBoxContainer.new()
	_coord_label = Label.new()
	_coord_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_coord_label.clip_text = true
	_coord_label.text = "Pilih node untuk salin Vector2"
	coord_row.add_child(_coord_label)

	_copy_btn = Button.new()
	_copy_btn.text = "Salin Vector2"
	_copy_btn.disabled = true
	_copy_btn.pressed.connect(_on_copy_pressed)
	coord_row.add_child(_copy_btn)
	add_child(coord_row)


func _make_layer_check(title: String) -> CheckBox:
	var cb: CheckBox = CheckBox.new()
	cb.text = title
	cb.button_pressed = true
	cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cb.toggled.connect(_on_layer_toggled)
	return cb


func _on_reaudit_pressed() -> void:
	audit_requested.emit()


func _on_overlay_toggled(pressed: bool) -> void:
	overlay_toggled.emit(pressed)


func _on_layer_toggled(_pressed: bool) -> void:
	layers_changed.emit()


func _on_issue_item_selected(index: int) -> void:
	if index < 0 or index >= _issues.size():
		return
	var iss: Dictionary = _issues[index]
	if _detail_label != null:
		_detail_label.text = "%s\n%s" % [str(iss.get("title", "")), str(iss.get("detail", ""))]
	var pos: Vector2 = iss.get("pos", Vector2.ZERO) as Vector2
	set_selected_coord(pos, str(iss.get("category", "pos")))
	issue_selected.emit(iss)


func _on_copy_pressed() -> void:
	if not _has_coord:
		return
	var vec_str: String = "Vector2(%d, %d)" % [int(_selected_coord.x), int(_selected_coord.y)]
	DisplayServer.clipboard_set(vec_str)
	if _detail_label != null:
		_detail_label.text = "Disalin ke clipboard: %s" % vec_str

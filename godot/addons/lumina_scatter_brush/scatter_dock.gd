@tool
class_name LuminaScatterDock
extends VBoxContainer
## Panel kontrol untuk Lumina Kuas Alam (Scatter Brush).

signal brush_toggled(active: bool)
signal settings_changed

const DEFAULT_RADIUS: float = 56.0
const DEFAULT_COUNT: int = 3

var _active_check: CheckButton = null
var _preset_opt: OptionButton = null
var _biome_opt: OptionButton = null
var _radius_spin: SpinBox = null
var _count_spin: SpinBox = null
var _gap_spin: SpinBox = null
var _young_spin: SpinBox = null
var _young_row: HBoxContainer = null
var _rules_check: CheckBox = null
var _match_erase_check: CheckBox = null
var _status_label: Label = null

var _preset_ids: Array[String] = []
var _biome_ids: Array[String] = []


func _init() -> void:
	name = "KuasAlamDock"
	_build_ui()


func set_brush_active(active: bool) -> void:
	if _active_check != null and _active_check.button_pressed != active:
		_active_check.set_pressed_no_signal(active)
	_update_status_text(active)


func is_brush_active() -> bool:
	return _active_check != null and _active_check.button_pressed


func set_radius(val: float) -> void:
	if _radius_spin != null:
		_radius_spin.value = clampf(val, _radius_spin.min_value, _radius_spin.max_value)


func get_radius() -> float:
	return _radius_spin.value if _radius_spin != null else DEFAULT_RADIUS


func get_selected_preset() -> String:
	if _preset_opt == null or _preset_ids.is_empty():
		return "grass_tuft"
	var idx: int = clampi(_preset_opt.selected, 0, _preset_ids.size() - 1)
	return _preset_ids[idx]


func get_selected_biome() -> String:
	if _biome_opt == null or _biome_ids.is_empty():
		return "auto"
	var idx: int = clampi(_biome_opt.selected, 0, _biome_ids.size() - 1)
	return _biome_ids[idx]


func get_erase_matching_only() -> bool:
	return _match_erase_check == null or _match_erase_check.button_pressed


func get_scatter_options() -> Dictionary:
	return {
		"preset": get_selected_preset(),
		"biome": get_selected_biome(),
		"radius": get_radius(),
		"count": int(_count_spin.value) if _count_spin != null else DEFAULT_COUNT,
		"min_gap": _gap_spin.value if _gap_spin != null else 12.0,
		"young_ratio": (_young_spin.value / 100.0) if _young_spin != null else 0.35,
		"respect_rules": _rules_check == null or _rules_check.button_pressed,
	}


func set_detected_region_hint(region_id: String, biome: String) -> void:
	if _status_label == null:
		return
	if region_id.is_empty():
		_status_label.text = "Buka peta (Node2D) untuk mulai menyapu vegetasi."
	else:
		_status_label.text = (
			"Peta: %s | Bioma: %s\nLMB: Tanam | RMB: Hapus | Shift+Scroll: Radius | Esc: Keluar"
			% [region_id, biome]
		)


func _build_ui() -> void:
	add_theme_constant_override(&"separation", 6)

	var header: Label = Label.new()
	header.text = "Lumina Kuas Alam"
	add_child(header)

	_active_check = CheckButton.new()
	_active_check.text = "Aktifkan Kuas 2D"
	_active_check.tooltip_text = "Klik-kiri sapu untuk menanam, klik-kanan untuk menghapus"
	_active_check.toggled.connect(_on_active_toggled)
	add_child(_active_check)

	_preset_opt = OptionButton.new()
	for p: Dictionary in LuminaScatterEngine.get_preset_list():
		_preset_ids.append(str(p["id"]))
		_preset_opt.add_item(str(p["label"]))
	_preset_opt.item_selected.connect(_on_preset_selected)
	add_child(_make_labeled_row("Jenis", _preset_opt))

	_biome_opt = OptionButton.new()
	for b: Dictionary in LuminaScatterEngine.get_biome_list():
		_biome_ids.append(str(b["id"]))
		_biome_opt.add_item(str(b["label"]))
	_biome_opt.item_selected.connect(_on_any_changed_int)
	add_child(_make_labeled_row("Bioma", _biome_opt))

	_radius_spin = _make_spin(16.0, 160.0, 4.0, DEFAULT_RADIUS, " px")
	add_child(_make_labeled_row("Radius", _radius_spin))

	_count_spin = _make_spin(1.0, 12.0, 1.0, float(DEFAULT_COUNT), "")
	add_child(_make_labeled_row("Jumlah", _count_spin))

	_gap_spin = _make_spin(6.0, 96.0, 2.0, 12.0, " px")
	add_child(_make_labeled_row("Jarak Min", _gap_spin))

	_young_spin = _make_spin(0.0, 100.0, 5.0, 35.0, " %")
	_young_row = _make_labeled_row("Pohon Muda", _young_spin)
	_young_row.visible = false
	add_child(_young_row)

	_rules_check = CheckBox.new()
	_rules_check.text = "Patuhi Aturan Terrain, Jalan & Bangunan"
	_rules_check.button_pressed = true
	_rules_check.toggled.connect(_on_any_changed_bool)
	add_child(_rules_check)

	_match_erase_check = CheckBox.new()
	_match_erase_check.text = "Klik-Kanan Hapus Jenis Terpilih Saja"
	_match_erase_check.button_pressed = true
	_match_erase_check.toggled.connect(_on_any_changed_bool)
	add_child(_match_erase_check)

	var sep: HSeparator = HSeparator.new()
	add_child(sep)

	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.text = "LMB: Tanam | RMB: Hapus | Shift+Scroll: Radius | Esc: Keluar"
	add_child(_status_label)


func _make_labeled_row(title: String, ctrl: Control) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	var lbl: Label = Label.new()
	lbl.text = title
	lbl.custom_minimum_size = Vector2(82.0, 0.0)
	ctrl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(lbl)
	row.add_child(ctrl)
	return row


func _make_spin(
	min_v: float,
	max_v: float,
	step_v: float,
	init_v: float,
	suffix_str: String
) -> SpinBox:
	var sb: SpinBox = SpinBox.new()
	sb.min_value = min_v
	sb.max_value = max_v
	sb.step = step_v
	sb.value = init_v
	sb.suffix = suffix_str
	sb.value_changed.connect(_on_any_changed_float)
	return sb


func _on_active_toggled(pressed: bool) -> void:
	_update_status_text(pressed)
	brush_toggled.emit(pressed)


func _on_preset_selected(_idx: int) -> void:
	var pdef: Dictionary = LuminaScatterEngine.get_preset_def(get_selected_preset())
	if _gap_spin != null:
		_gap_spin.set_value_no_signal(float(pdef.get("default_gap", 14.0)))
	if _young_row != null:
		_young_row.visible = bool(pdef.get("is_tree", false))
	settings_changed.emit()


func _on_any_changed_int(_idx: int) -> void:
	settings_changed.emit()


func _on_any_changed_float(_val: float) -> void:
	settings_changed.emit()


func _on_any_changed_bool(_pressed: bool) -> void:
	settings_changed.emit()


func _update_status_text(active: bool) -> void:
	if _active_check != null:
		_active_check.text = "Kuas AKTIF (LMB/RMB)" if active else "Aktifkan Kuas 2D"

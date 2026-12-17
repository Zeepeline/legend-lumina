@tool
class_name LuminaDresserDock
extends VBoxContainer
## Panel "Rias Peta": pilih riasan, atur kekuatan, pratinjau, lalu terapkan.

signal preview_pressed
signal apply_pressed
signal clear_pressed
signal options_changed

const DEFAULT_STRENGTH: float = 24.0

var _biome: OptionButton = null
var _tone: CheckBox = null
var _plants: CheckBox = null
var _paving: CheckBox = null
var _depth: CheckBox = null
var _strength: HSlider = null
var _density: HSlider = null
var _seed: SpinBox = null
var _preview_btn: Button = null
var _status: Label = null


func _init() -> void:
	name = "Rias Peta"
	_biome = OptionButton.new()
	for item: Dictionary in LuminaScatterEngine.get_biome_list():
		_biome.add_item(str(item["label"]))
		_biome.set_item_metadata(_biome.item_count - 1, str(item["id"]))
	_biome.item_selected.connect(func(_i: int) -> void: options_changed.emit())
	_add_labeled("Jenis tanaman", _biome)

	_tone = _add_check("Gradasi warna rumput", true)
	_strength = _add_slider("Kekuatan gradasi (%)", 5.0, 50.0, DEFAULT_STRENGTH)
	_plants = _add_check("Rumpun & bunga", true)
	_density = _add_slider("Kepadatan rumpun (%)", 25.0, 200.0, 100.0)
	_depth = _add_check("Warna air dalam", true)
	_paving = _add_check("Batu paving di jalan tanah", false)

	_seed = SpinBox.new()
	_seed.max_value = 9999.0
	_seed.value = 34.0
	_seed.value_changed.connect(func(_v: float) -> void: options_changed.emit())
	_add_labeled("Nomor pola", _seed)
	_add_button("Acak Pola", func() -> void: _seed.value = float(randi_range(0, 9999)))

	_preview_btn = _add_button("Lihat Pratinjau", func() -> void: preview_pressed.emit())
	_add_button("Terapkan ke Peta Ini", func() -> void: apply_pressed.emit())
	_add_button("Hapus Riasan yang Dicentang", func() -> void: clear_pressed.emit())

	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size = Vector2(0.0, 60.0)
	add_child(_status)


func get_options() -> Dictionary:
	return {
		"biome": str(_biome.get_item_metadata(maxi(0, _biome.selected))),
		"tone": _tone.button_pressed,
		"plants": _plants.button_pressed,
		"paving": _paving.button_pressed,
		"depth": _depth.button_pressed,
		"strength": _strength.value / 100.0,
		"density": _density.value / 100.0,
		"seed": int(_seed.value),
	}


func set_status(text: String) -> void:
	_status.text = text


func set_previewing(on: bool) -> void:
	_preview_btn.text = "Tutup Pratinjau" if on else "Lihat Pratinjau"


func _add_labeled(text: String, control: Control) -> void:
	var label: Label = Label.new()
	label.text = text
	add_child(label)
	add_child(control)


func _add_check(text: String, on: bool) -> CheckBox:
	var box: CheckBox = CheckBox.new()
	box.text = text
	box.button_pressed = on
	box.toggled.connect(func(_on: bool) -> void: options_changed.emit())
	add_child(box)
	return box


func _add_slider(text: String, low: float, high: float, value: float) -> HSlider:
	var label: Label = Label.new()
	label.text = "%s: %d" % [text, int(value)]
	add_child(label)
	var slider: HSlider = HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = 1.0
	slider.value = value
	slider.value_changed.connect(func(v: float) -> void: label.text = "%s: %d" % [text, int(v)])
	slider.drag_ended.connect(func(_changed: bool) -> void: options_changed.emit())
	add_child(slider)
	return slider


func _add_button(text: String, action: Callable) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	btn.pressed.connect(action)
	add_child(btn)
	return btn

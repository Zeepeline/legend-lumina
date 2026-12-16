extends PanelContainer
## Lima kelompok memakai daftar klip yang sama dengan rig pemain.
signal selected(id: String)
const Clips: GDScript = preload("res://assets/rig_3d_v2/gerak/klip.gd")
const TABS: Array[String] = ["santai", "harian", "kerja", "kerja2", "jelajah"]

const TAB_HINTS: Dictionary = {
	"santai": "Pose istirahat ringan yang bisa kamu coba kapan saja di desa atau alam.",
	"harian": "Gerak keseharian Arka. Semua pose ini murni latihan tanpa memakai barang.",
	"kerja": "Peragakan gerak menebang, menambang, memancing, atau berkebun tanpa memakai barang.",
	"kerja2": "Coba kegiatan ladang, memasak, dan membawa peti sesukamu tanpa memengaruhi tas.",
	"jelajah": "Pilih Mengendap atau Meniti, lalu gerakkan Arka ke arah yang kamu inginkan.",
}

const FALLBACK_LABELS: Dictionary = {
	"motion_tab_santai": "Santai",
	"motion_tab_harian": "Harian",
	"motion_tab_kerja": "Kerja",
	"motion_tab_kerja2": "Kegiatan",
	"motion_tab_jelajah": "Jelajah",
	"motion_stop": "Berhenti",
	"motion_close": "Tutup",
}

var _tabs: HBoxContainer = null
var _choices: GridContainer = null
var _choices_scroll: ScrollContainer = null
var _page: String = "santai"
var _hint: Label = null


static func _clean_tr(key: String, fallback: String = "") -> String:
	var localized: String = TranslationServer.translate(key)
	if localized.is_empty() or localized == key:
		if not fallback.is_empty():
			localized = fallback
		elif FALLBACK_LABELS.has(key):
			localized = str(FALLBACK_LABELS[key])
		else:
			localized = key.trim_prefix("motion_").replace("_", " ").capitalize()
	return localized.replace("\u2013", "-")


func _button(key: String, parent: Container, callback: Callable) -> Button:
	var button: Button = Button.new()
	button.text = _clean_tr(key)
	button.custom_minimum_size.y = 21
	button.focus_mode = Control.FOCUS_NONE
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _ready() -> void:
	name = "ActivityMenu"
	hide()
	z_index = 24
	mouse_filter = Control.MOUSE_FILTER_STOP
	var pad: MarginContainer = MarginContainer.new()
	pad.add_theme_constant_override(&"margin_left", 8)
	pad.add_theme_constant_override(&"margin_right", 8)
	pad.add_theme_constant_override(&"margin_top", 6)
	pad.add_theme_constant_override(&"margin_bottom", 6)
	add_child(pad)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 4)
	pad.add_child(box)
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override(&"separation", 2)
	box.add_child(_tabs)
	for id: String in TABS:
		var tab: Button = _button("motion_tab_" + id, _tabs, _show_tab.bind(id))
		tab.toggle_mode = true
	_choices_scroll = ScrollContainer.new()
	_choices_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_choices_scroll.custom_minimum_size = Vector2(288.0, 96.0)
	_choices_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(_choices_scroll)
	_choices = GridContainer.new()
	_choices.columns = 2
	_choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choices.add_theme_constant_override(&"h_separation", 4)
	_choices.add_theme_constant_override(&"v_separation", 3)
	_choices_scroll.add_child(_choices)
	_hint = Label.new()
	_hint.custom_minimum_size = Vector2(288.0, 0.0)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.add_theme_font_size_override(&"font_size", 8)
	box.add_child(_hint)
	var footer: HBoxContainer = HBoxContainer.new()
	footer.add_theme_constant_override(&"separation", 4)
	box.add_child(footer)
	_button("motion_stop", footer, _select.bind(""))
	_button("motion_close", footer, hide)


func open() -> void:
	_show_tab(_page)
	show()
	call_deferred(&"_recenter")


func _recenter() -> void:
	var area: Vector2 = get_parent_area_size()
	if area.x < 10.0 or area.y < 10.0:
		area = Vector2(480.0, 270.0)
	var min_sz: Vector2 = get_combined_minimum_size()
	size = Vector2(maxf(308.0, min_sz.x), minf(min_sz.y, area.y - 16.0))
	var target_pos: Vector2 = ((area - size) * 0.5).round()
	position = Vector2(
		clampf(target_pos.x, 8.0, maxf(8.0, area.x - size.x - 8.0)),
		clampf(target_pos.y, 8.0, maxf(8.0, area.y - size.y - 8.0))
	)


func _show_tab(page: String) -> void:
	_page = page
	for i: int in TABS.size():
		var tab_btn: Button = _tabs.get_child(i) as Button
		var is_cur: bool = TABS[i] == page
		tab_btn.set_pressed_no_signal(is_cur)
		tab_btn.theme_type_variation = &"PrimaryButton" if is_cur else &"Button"
	for child: Node in _choices.get_children():
		_choices.remove_child(child)
		child.queue_free()
	var btn_count: int = 0
	for id: String in Clips.CLIPS:
		if id.begins_with(page + "_"):
			_button("motion_" + id, _choices, _select.bind(id))
			btn_count += 1
	var rows: int = maxi(1, int(ceili(float(btn_count) * 0.5)))
	if _choices_scroll != null:
		_choices_scroll.custom_minimum_size = Vector2(288.0, minf(116.0, float(rows) * 24.0 + 4.0))
		_choices_scroll.scroll_vertical = 0
	var fallback_hint: String = str(TAB_HINTS.get(page, "Coba gerakan harian tanpa memakai atau mendapat barang."))
	_hint.text = fallback_hint.replace("\u2013", "-")
	custom_minimum_size = Vector2(308.0, 0.0)
	_recenter()
	call_deferred(&"_recenter")


func _select(id: String) -> void:
	hide()
	selected.emit(id)

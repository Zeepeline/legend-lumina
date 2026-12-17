extends PanelContainer
## Lima kelompok memakai daftar klip yang sama dengan rig pemain.
signal selected(id: String)
const Clips: GDScript = preload("res://assets/rig_3d_v2/gerak/klip.gd")
const TABS: Array[String] = ["santai", "harian", "kerja", "kerja2", "jelajah"]
const OPEN_TWEEN_DUR: float = 0.14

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
var _open_tween: Tween = null
var _bound_viewport: Viewport = null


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
	button.focus_mode = Control.FOCUS_ALL
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _ready() -> void:
	name = "ActivityMenu"
	hide()
	z_index = 24
	mouse_filter = Control.MOUSE_FILTER_STOP
	pivot_offset = Vector2.ZERO
	pivot_offset_ratio = Vector2(0.5, 0.5)
	_bind_viewport_resize()
	var pad: MarginContainer = MarginContainer.new()
	pad.add_theme_constant_override(&"margin_left", 6)
	pad.add_theme_constant_override(&"margin_right", 6)
	pad.add_theme_constant_override(&"margin_top", 5)
	pad.add_theme_constant_override(&"margin_bottom", 5)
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
	_choices_scroll.follow_focus = true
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


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null
	_unbind_viewport_resize()


func _bind_viewport_resize() -> void:
	var vp: Viewport = get_viewport() if is_inside_tree() else null
	if vp == _bound_viewport:
		return
	_unbind_viewport_resize()
	if vp != null:
		if not vp.size_changed.is_connected(_recenter):
			vp.size_changed.connect(_recenter)
		_bound_viewport = vp


func _unbind_viewport_resize() -> void:
	if _bound_viewport != null and is_instance_valid(_bound_viewport):
		if _bound_viewport.size_changed.is_connected(_recenter):
			_bound_viewport.size_changed.disconnect(_recenter)
	_bound_viewport = null


func open() -> void:
	HitStop.cancel()
	_bind_viewport_resize()
	pivot_offset = Vector2.ZERO
	pivot_offset_ratio = Vector2(0.5, 0.5)
	_show_tab(_page)
	show()
	_recenter()
	call_deferred(&"_recenter")
	_focus_first_active_button()
	_play_open_tween()


func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null
	pivot_offset = Vector2.ZERO
	pivot_offset_ratio = Vector2(0.5, 0.5)
	if not is_inside_tree() or DisplayServer.get_name() == "headless":
		scale = Vector2.ONE
		modulate.a = 1.0
		return
	scale = Vector2(0.95, 0.95)
	modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_ignore_time_scale(true)
	_open_tween.set_parallel(true)
	_open_tween.tween_property(self, "scale", Vector2.ONE, OPEN_TWEEN_DUR).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(self, "modulate:a", 1.0, OPEN_TWEEN_DUR).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _focus_first_active_button() -> void:
	if not is_inside_tree() or not is_visible_in_tree():
		return
	if _choices != null:
		for child: Node in _choices.get_children():
			var btn: Button = child as Button
			if btn != null and btn.visible and not btn.disabled:
				btn.grab_focus()
				return
	if _tabs != null:
		for i: int in _tabs.get_child_count():
			var tab_btn: Button = _tabs.get_child(i) as Button
			if tab_btn != null and tab_btn.visible and not tab_btn.disabled and tab_btn.button_pressed:
				tab_btn.grab_focus()
				return


func _recenter() -> void:
	var area: Vector2 = get_viewport_rect().size if is_inside_tree() else get_parent_area_size()
	if area.x < 10.0 or area.y < 10.0:
		area = Vector2(480.0, 270.0)
	var min_sz: Vector2 = get_combined_minimum_size()
	size = Vector2(maxf(308.0, min_sz.x), minf(min_sz.y, area.y - 16.0))
	var target_pos: Vector2 = ((area - size) * 0.5).round()
	position = Vector2(
		clampf(target_pos.x, 8.0, maxf(8.0, area.x - size.x - 8.0)),
		clampf(target_pos.y, 8.0, maxf(8.0, area.y - size.y - 8.0))
	)


func _apply_tab_style(tab_btn: Button, is_cur: bool) -> void:
	if tab_btn == null:
		return
	if is_cur:
		tab_btn.theme_type_variation = &""
		var sb_act: StorybookStyleBox = StorybookStyleBox.create(&"slot_sel", 95)
		sb_act.draw_shadow = false
		sb_act.content_margin_left = 8.0
		sb_act.content_margin_right = 8.0
		sb_act.content_margin_top = 3.0
		sb_act.content_margin_bottom = 5.0
		for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			tab_btn.add_theme_stylebox_override(st, sb_act)
		tab_btn.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
		var ink: Color = Color(0.137, 0.110, 0.102, 1.0)
		tab_btn.add_theme_color_override(&"font_color", ink)
		tab_btn.add_theme_color_override(&"font_hover_color", ink)
		tab_btn.add_theme_color_override(&"font_focus_color", ink)
		tab_btn.add_theme_color_override(&"font_pressed_color", ink)
		tab_btn.add_theme_color_override(&"font_hover_pressed_color", ink)
	else:
		for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			tab_btn.remove_theme_stylebox_override(st)
		for col_k: StringName in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color", &"font_hover_pressed_color"]:
			tab_btn.remove_theme_color_override(col_k)
		tab_btn.theme_type_variation = &"Button"


func _show_tab(page: String) -> void:
	_page = page
	for i: int in TABS.size():
		var tab_btn: Button = _tabs.get_child(i) as Button
		var is_cur: bool = TABS[i] == page
		tab_btn.set_pressed_no_signal(is_cur)
		_apply_tab_style(tab_btn, is_cur)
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
	if is_inside_tree() and is_visible_in_tree() and get_viewport().gui_get_focus_owner() == null:
		_focus_first_active_button()


func _select(id: String) -> void:
	hide()
	selected.emit(id)

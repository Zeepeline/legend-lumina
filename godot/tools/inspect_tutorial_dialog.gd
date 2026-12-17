extends SceneTree
## Inspeksi UI dan alur penutupan yang relevan; tidak menjalankan suite test.
const Dialog = preload("res://ui/tutorial_dialog.gd")
const Lessons = preload("res://ui/tutorial_lessons.gd")
var _issues: Array[String] = []
var _layouts: Array = []

func _init() -> void:
	_run.call_deferred()

func _require(ok: bool, message: String) -> void:
	if not ok:
		_issues.append(message)
		push_error(message)

func _rect(control: Control) -> Array:
	var rect: Rect2 = control.get_global_rect()
	return [rect.position.x, rect.position.y, rect.size.x, rect.size.y]

func _labels(node: Node, result: Array) -> void:
	if node is Label:
		var label: Label = node as Label
		result.append({"text": label.text, "rect": _rect(label), "font_size": label.get_theme_font_size(&"font_size"), "lines": label.get_line_count(), "color": label.get_theme_color(&"font_color").to_html()})
	for child: Node in node.get_children():
		_labels(child, result)

func _styles(node: Node, result: Array) -> void:
	if node is PanelContainer or node is Button:
		var control: Control = node as Control
		var box: StyleBox = control.get_theme_stylebox(&"normal" if node is Button else &"panel")
		if box.has_method(&"_resolve_colors"):
			var rect: Rect2 = control.get_global_rect()
			var variant: String = str(box.get("variant"))
			var seed: int = absi(int(box.get("ink_seed")) * 31 + int(rect.size.x) * 7 + int(rect.size.y) * 13)
			var colors: Dictionary = box.call("_resolve_colors") as Dictionary
			var color_data: Dictionary = {}
			for key: String in colors:
				color_data[key] = (colors[key] as Color).to_html()
			var button: bool = node is Button
			var outer: Rect2 = Rect2(rect.position + Vector2(0.7, 0.7) if button else rect.position + Vector2(0.8, 0.8), rect.size - Vector2(1.8, 2) if button else rect.size - Vector2(2.2, 2.4))
			var radius: float = float(box.get("corner_radius")) + (1.0 if variant == "main_frame" else 0.0)
			var amplitude: float = float(box.get("wobble_amp"))
			var inset: float = 2.4 if variant == "main_frame" else (1.2 if button else (2.05 if rect.size.y >= 22 else 0.85))
			var outline: PackedVector2Array = box.call("_build_organic_contour", outer, radius, radius, amplitude, seed, bool(box.get("use_notches")) and not button) as PackedVector2Array
			var inner_rect: Rect2 = outer.grow(-inset)
			var inner: PackedVector2Array = box.call("_build_organic_contour", inner_rect, maxf(1.0, radius - inset * 0.8), maxf(1.0, radius - inset * 0.8), amplitude * 0.92, seed + 97, false) as PackedVector2Array
			var points: Array = []
			var inner_points: Array = []
			for point: Vector2 in outline:
				points.append([point.x, point.y])
			for point: Vector2 in inner:
				inner_points.append([point.x, point.y])
			result.append({"rect": _rect(control), "variant": variant, "colors": color_data, "outline": points, "inner": inner_points, "button": button})
	for child: Node in node.get_children():
		_styles(child, result)

func _run() -> void:
	TranslationServer.set_locale("id")
	var host: Control = Control.new()
	root.add_child(host)
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dialog: Control = Dialog.new()
	host.add_child(dialog)
	var before_flags: Dictionary = GameStateStore.ref.flags.duplicate(true)
	var cases: int = 0
	for viewport_size: Vector2i in [Vector2i(480, 270), Vector2i(640, 360), Vector2i(360, 270), Vector2i(320, 270)]:
		root.size = viewport_size
		await process_frame
		for lesson_id: StringName in Lessons.LESSONS.keys():
			for device: String in ["kb", "pad", "touch"]:
				dialog.call("open_lesson", lesson_id, device)
				await process_frame
				await process_frame
				await process_frame
				await process_frame
				var panel: Control = dialog.get("_panel") as Control
				var close: Button = dialog.get("_close") as Button
				var content: ScrollContainer = dialog.get("_scroll") as ScrollContainer
				var viewport: Rect2 = dialog.get_viewport_rect()
				_require(viewport.encloses(panel.get_global_rect()), "Panel melewati viewport: %s/%s %s (%s)" % [lesson_id, device, viewport_size, panel.get_global_rect()])
				_require(panel.get_global_rect().encloses(close.get_global_rect()), "Tombol silang keluar panel")
				_require(not content.get_h_scroll_bar().visible, "Konten tutorial membutuhkan scroll horizontal")
				_require(paused, "Dunia tidak dijeda saat panduan terbuka")
				var labels: Array = []
				_labels(dialog, labels)
				for value: Dictionary in labels:
					_require(not str(value["text"]).begins_with("tutorial_"), "Teks tutorial belum dilokalkan")
				if viewport_size == Vector2i(480, 270) or viewport_size == Vector2i(320, 270):
					var snapshot: Control = dialog.get("_snapshot") as Control
					var styles: Array = []
					_styles(dialog, styles)
					_layouts.append({"lesson": lesson_id, "device": device, "viewport": [viewport.size.x, viewport.size.y], "physical_size": [root.size.x, root.size.y], "panel": _rect(panel), "close": _rect(close), "snapshot": _rect(snapshot), "scroll": _rect(content), "vertical_scroll": content.get_v_scroll_bar().visible, "hero_region": snapshot.get("_hero_region"), "labels": labels, "styles": styles})
				close.pressed.emit()
				_require(not dialog.visible and not paused, "Silang tidak menutup/mengembalikan permainan")
				_require(GameStateStore.ref.flags == before_flags, "Menutup panduan mengubah progres cerita")
				cases += 1
	paused = true
	dialog.call("open_lesson", &"move", "kb")
	dialog.call("close_lesson")
	_require(paused, "Panduan membatalkan jeda milik modal lain")
	paused = false
	dialog.call("open_lesson", &"roll", "pad")
	var pad: InputEventJoypadButton = InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_B
	pad.pressed = true
	dialog.call("_input", pad)
	_require(dialog.visible and paused, "B menutup saat ditekan dan dapat memicu Guling")
	pad.pressed = false
	dialog.call("_input", pad)
	_require(not dialog.visible and not paused, "B tidak menutup setelah dilepas")
	dialog.call("open_lesson", &"attack", "kb")
	var escape: InputEventKey = InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	dialog.call("_input", escape)
	_require(not dialog.visible and not paused, "Esc tidak menutup panduan")
	var tip: FeatureTooltip = FeatureTooltip.new()
	host.add_child(tip)
	tip.show_action("", "", [], &"move")
	_require(tip.is_lesson_open(), "Tutorial awal tidak menampilkan dialog")
	(tip.get("_lesson_dialog") as Control).call("close_lesson")
	_require(tip.visible and bool(tip.get("_active")), "Menutup dialog menghilangkan pengingat latihan")
	(tip.get("_help_button") as Button).pressed.emit()
	_require(tip.is_lesson_open() and paused, "Tombol ? tidak membuka kembali panduan")
	tip.hide_tooltip()
	_require(not paused and not tip.is_lesson_open(), "Mengganti tahap meninggalkan game terjeda")
	tip.show_action("", "", [], &"move")
	tip.show_action("Petunjuk fitur", "Petunjuk biasa tetap tidak memblokir.")
	_require(not paused and not tip.is_lesson_open(), "Petunjuk biasa mewarisi dialog tutorial/jeda lama")
	tip.hide_tooltip()
	tip.explain_lesson(&"inventory")
	_require(tip.is_lesson_open(), "Penjelasan tas tidak terbuka")
	(tip.get("_lesson_dialog") as Control).call("close_lesson")
	await process_frame
	_require(not tip.visible and not paused, "Penjelasan tas menghalangi kelanjutan tutorial")
	_require(Lessons.binding("attack", "kb").contains("J"), "Petunjuk serang tidak mengikuti InputMap")
	_require(Lessons.binding("world_map", "pad") == "RT", "Petunjuk peta controller salah")
	var file: FileAccess = FileAccess.open("res://../docs/previews/tutorial_layout.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"layouts": _layouts, "issues": _issues}))
	file.close()
	print_rich("Inspeksi tutorial: %d kombinasi materi/perangkat/viewport; %d masalah." % [cases, _issues.size()])
	host.queue_free()
	await process_frame
	quit(0 if _issues.is_empty() else 1)

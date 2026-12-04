extends SceneTree
## Suite pengujian otomatis headless untuk overhaul WorldMapMenu (Task UI-7):
## 1) Helper murni count_visited_regions() & format_explore_summary()
## 2) Jalur kritis run_tests.gd: Center/Panel/Margin/VBox/MapCanvas & batas layar 480x270
## 3) TitlePlate, CloseBtn segel 15x15, LegendRow 5 item, & footer 2-baris tanpa kliping
## 4) Interaksi tombol filter/zoom/FitBtn/Pin, pewarnaan toggle, pintasan + / - / F / R / ui_cancel
## 5) Guard double-unpause pada _close() & bebas glyph terlarang

const WMAP_SCENE: PackedScene = preload("res://ui/world_map.tscn")

var _passed: int = 0
var _failed: int = 0
var _started: bool = false
var _finished: bool = false


func _process(_delta: float) -> bool:
	if _finished:
		return true
	if not _started:
		_started = true
		call_deferred(&"_run_all")
	return false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]UI_WMAP FAIL: %s[/color]" % msg)


func _make_key_event(kc: Key) -> InputEventKey:
	var ev: InputEventKey = InputEventKey.new()
	ev.keycode = kc
	ev.pressed = true
	return ev


func _make_action_event(action_name: StringName) -> InputEventAction:
	var ev: InputEventAction = InputEventAction.new()
	ev.action = action_name
	ev.pressed = true
	return ev


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await process_frame

	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "Autoload GameStateStore tersedia")
	if gs != null:
		_test_pure_helpers(gs)
		await _test_world_map_runtime(gs)

	paused = false
	print_rich("[color=cyan]TEST_UI_WORLD_MAP: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_pure_helpers(gs: GameStateStore) -> void:
	var c_null: Vector2i = WorldMapMenu.count_visited_regions(null)
	_assert(c_null.x == 0 and c_null.y == 14, "count_visited_regions(null) == (0, 14)")

	gs.reset()
	gs.visited_maps.clear()
	var c_zero: Vector2i = WorldMapMenu.count_visited_regions(gs)
	_assert(c_zero == Vector2i(0, 14), "count_visited_regions kosong == (0, 14)")

	_visit(gs, &"village")
	var c_one: Vector2i = WorldMapMenu.count_visited_regions(gs)
	_assert(c_one == Vector2i(1, 14), "count_visited_regions 1 wilayah == (1, 14)")

	for rid: StringName in [&"lake", &"forest", &"river"]:
		_visit(gs, rid)
	var c_four: Vector2i = WorldMapMenu.count_visited_regions(gs)
	_assert(c_four == Vector2i(4, 14), "count_visited_regions 4 wilayah == (4, 14)")

	_assert(WorldMapMenu.format_explore_summary(4, 14, true) == "Wilayah 4/14 · Seret", "format_explore_summary mode sentuh sesuai")
	_assert(WorldMapMenu.format_explore_summary(4, 14, false) == "Wilayah 4/14 · Seret/Zoom", "format_explore_summary mode PC sesuai")


func _test_world_map_runtime(gs: GameStateStore) -> void:
	gs.reset()
	gs.story_stage = 0
	paused = false

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(vp)

	var wm: WorldMapMenu = WMAP_SCENE.instantiate() as WorldMapMenu
	vp.add_child(wm)
	await process_frame

	# 1. Jalur kritis run_tests.gd:647
	var canvas_node: Node = wm.get_node_or_null("Center/Panel/Margin/VBox/MapCanvas")
	_assert(canvas_node is WorldMapCanvas, "Jalur node Center/Panel/Margin/VBox/MapCanvas tetap valid")

	# 2. Aset ikon CloseBtn & TeleportBtn + LegendRow 5 item
	_assert(wm.close_btn is TextureButton, "CloseBtn memakai TextureButton segel")
	var close_tb: TextureButton = wm.close_btn as TextureButton
	_assert(close_tb != null and close_tb.texture_normal != null and close_tb.texture_normal.get_size() == Vector2(15, 15), "CloseBtn memakai seal_close.png 15x15")
	_assert(wm.teleport_btn.icon != null and wm.teleport_btn.icon.get_size() == Vector2(12, 12), "TeleportBtn memakai ikon ic_holy.png 12x12")
	var legend_row: HBoxContainer = wm.get_node_or_null("%LegendRow") as HBoxContainer
	_assert(legend_row != null and legend_row.get_child_count() == 5, "LegendRow memiliki 5 penanda kartografi")

	# 3. Buka peta + isi state ramai (pin aktif -> "Hapus Pin", 2 misi aktif, prasasti, jejak)
	for rid: StringName in [&"village", &"forest", &"river", &"lake"]:
		_visit(gs, rid)
	gs.accept_quest(&"sq_snake_river")
	gs.accept_quest(&"sq_ikan_pasar")
	gs.lost_gold_map = WorldLayout.path_from_id(&"river")
	gs.lost_gold_amount = 140
	var r_river: Rect2i = WorldLayout.get_rect(&"river")
	gs.set_map_pin(Vector2(r_river.position) + Vector2(r_river.size) * 0.5)

	wm._open()
	wm._on_region_selected(&"river")
	await process_frame

	var min_sz: Vector2 = wm.panel.get_combined_minimum_size()
	_assert(min_sz.x <= 452.0 and min_sz.y <= 240.0, "Panel WorldMap muat di 480x270 saat semua tombol terpanjang (%.1fx%.1f)" % [min_sz.x, min_sz.y])
	var hdr: HBoxContainer = wm.get_node_or_null("Center/Panel/Margin/VBox/Header") as HBoxContainer
	_assert(hdr != null and hdr.size.x <= wm.panel.size.x, "Header tidak melampaui lebar Panel (hdr=%.1f <= panel=%.1f)" % [hdr.size.x if hdr != null else 0.0, wm.panel.size.x])
	var screen_rect: Rect2 = Rect2(Vector2.ZERO, Vector2(480.0, 270.0))
	_assert(screen_rect.encloses(wm.title_plate.get_rect()), "TitlePlate berada di dalam layar 480x270 (%s)" % str(wm.title_plate.get_rect()))
	_assert(screen_rect.encloses(wm.close_btn.get_rect()), "CloseBtn berada di dalam layar 480x270 (%s)" % str(wm.close_btn.get_rect()))
	_assert(wm.explore_label.text.contains("Wilayah 4/14"), "ExploreLabel menampilkan jumlah wilayah dikunjungi (%s)" % wm.explore_label.text)

	# 4. Footer 2-baris tanpa kliping & tag misi tetap kompatibel
	_assert(wm.info_label.autowrap_mode != TextServer.AUTOWRAP_OFF and wm.info_label.max_lines_visible >= 2 and not wm.info_label.clip_text, "InfoLabel memakai pembungkus 2 baris tanpa clip_text")
	_assert(wm.info_label.text.contains("* Misi:") or wm.info_label.text.contains("* Misi (2 aktif):"), "InfoLabel memuat tag misi aktif pada teks panjang (%s)" % wm.info_label.text)

	# 5. Toggle & tint PoiToggleBtn, NpcToggleBtn, PinBtn
	var poi_on_col: Color = wm._poi_btn.get_theme_color("font_color")
	_assert(poi_on_col.is_equal_approx(WorldMapMenu.COL_TOGGLE_ON), "PoiToggleBtn memakai COL_TOGGLE_ON saat aktif")
	wm._poi_btn.pressed.emit()
	_assert(not wm.map_canvas.show_poi_markers and wm._poi_btn.get_theme_color("font_color").is_equal_approx(WorldMapMenu.COL_TOGGLE_OFF), "PoiToggleBtn mematikan POI & memakai COL_TOGGLE_OFF")
	wm._poi_btn.pressed.emit()
	_assert(wm.map_canvas.show_poi_markers and wm._poi_btn.get_theme_color("font_color").is_equal_approx(WorldMapMenu.COL_TOGGLE_ON), "PoiToggleBtn menyalakan kembali POI")

	var npc_on_col: Color = wm._npc_btn.get_theme_color("font_color")
	_assert(npc_on_col.is_equal_approx(WorldMapMenu.COL_TOGGLE_ON), "NpcToggleBtn memakai COL_TOGGLE_ON saat aktif")
	wm._npc_btn.pressed.emit()
	_assert(not gs.show_map_npcs and wm._npc_btn.get_theme_color("font_color").is_equal_approx(WorldMapMenu.COL_TOGGLE_OFF), "NpcToggleBtn mematikan pin NPC & memakai COL_TOGGLE_OFF")
	wm._npc_btn.pressed.emit()
	_assert(gs.show_map_npcs, "NpcToggleBtn menyalakan kembali pin NPC")

	_assert(wm._pin_btn.get_theme_color("font_color").is_equal_approx(WorldMapMenu.COL_TOGGLE_ON), "PinBtn memakai COL_TOGGLE_ON saat pin aktif")
	wm._pin_btn.pressed.emit()
	_assert(not gs.map_pin_active and wm._pin_btn.get_theme_color("font_color").is_equal_approx(WorldMapMenu.COL_TOGGLE_OFF), "PinBtn menghapus pin & memakai COL_TOGGLE_OFF")
	wm._pin_btn.pressed.emit()
	_assert(gs.map_pin_active, "PinBtn memasang kembali pin pada wilayah terpilih")

	# 6. FitBtn, ZoomInBtn, ZoomOutBtn, FocusBtn & pintasan keyboard
	var z_fit: float = wm.map_canvas._zoom
	wm.zoom_in_btn.pressed.emit()
	_assert(wm.map_canvas._zoom > z_fit, "ZoomInBtn memperbesar zoom")
	var z_in: float = wm.map_canvas._zoom
	wm.zoom_out_btn.pressed.emit()
	_assert(wm.map_canvas._zoom < z_in, "ZoomOutBtn memperkecil zoom")

	wm.fit_btn.pressed.emit()
	var z_after_fit: float = wm.map_canvas._zoom
	wm._unhandled_input(_make_key_event(KEY_EQUAL))
	var z_after_eq: float = wm.map_canvas._zoom
	_assert(z_after_eq > z_after_fit, "Pintasan '=' / '+' memperbesar zoom")
	wm._unhandled_input(_make_key_event(KEY_MINUS))
	_assert(wm.map_canvas._zoom < z_after_eq, "Pintasan '-' memperkecil zoom")
	wm._unhandled_input(_make_key_event(KEY_F))
	_assert(wm.map_canvas._zoom >= 0.048, "Pintasan F memfokuskan kamera ke Arka")
	wm._unhandled_input(_make_key_event(KEY_R))
	_assert(absf(wm.map_canvas._zoom - z_after_fit) < 0.0005, "Pintasan R mengembalikan tampilan penuh benua")

	# 7. Tutup lewat ui_cancel + guard double-unpause
	wm._unhandled_input(_make_action_event(&"ui_cancel"))
	_assert(not wm.visible and not paused, "ui_cancel menutup WorldMapMenu dan melepas pause")
	paused = true
	wm._close()
	_assert(paused, "Memanggil _close() saat sudah tertutup tidak melepas pause aktif")
	paused = false

	_assert(_has_no_forbidden_glyphs(wm), "Tidak ada glyph terlarang (◎, ★, ☆, en-dash) di WorldMapMenu")

	vp.queue_free()
	await process_frame


func _visit(gs: GameStateStore, rid: StringName) -> void:
	var p: String = WorldLayout.path_from_id(rid)
	if not p.is_empty() and not gs.visited_maps.has(p):
		gs.visited_maps.append(p)


func _has_no_forbidden_glyphs(root_n: Node) -> bool:
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is Label or cur is Button:
			var txt: String = (cur as Label).text if cur is Label else (cur as Button).text
			if txt.contains("\u25ce") or txt.contains("\u2605") or txt.contains("\u2606") or txt.contains("\u2013"):
				return false
		for ch: Node in cur.get_children():
			stack.append(ch)
	return true

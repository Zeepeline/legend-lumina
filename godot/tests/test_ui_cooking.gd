extends SceneTree
## Suite pengujian otomatis headless untuk overhaul CookingMenu (Task UI-9):
## 1) meal_icon_for() non-null untuk seluruh 9 resep, is_regional_meal(), & format_meal_effects() + Dapur Rempah
## 2) Anti-overflow 480x270 (4 resep dasar maupun 9 resep penuh + "Dapur Herbal Klinik Timur" + buff aktif)
## 3) _buff_bar, label "Dapur Rempah", CountPlate "Resep 9/9", ceklis bahan hijau vs merah, & aksi masak
## 4) Navigasi KEY_S/KEY_W, ui_cancel tutup + double-_close() guard, pemutusan sinyal _exit_tree(), & 0 glyph terlarang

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
		print_rich("[color=red]UI_COOK FAIL: %s[/color]" % msg)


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
	_assert(gs != null and EventsBus.ref != null, "Autoload GameStateStore & EventsBus tersedia")
	if gs != null and EventsBus.ref != null:
		_test_pure_helpers()
		await _test_cooking_ui_runtime(gs)

	paused = false
	print_rich("[color=cyan]TEST_UI_COOKING: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_pure_helpers() -> void:
	var all_m: Array[Dictionary] = CookingDatabase.all_meals()
	_assert(all_m.size() == 10, "CookingDatabase memiliki tepat 10 resep total")
	for meal: Dictionary in all_m:
		var mid: StringName = meal["id"] as StringName
		_assert(CookingMenu.meal_icon_for(mid) != null, "meal_icon_for(%s) non-null" % String(mid))

	_assert(not CookingMenu.is_regional_meal(&"camp_tea"), "camp_tea bukan resep regional")
	_assert(CookingMenu.is_regional_meal(&"mirror_gourami_soup"), "mirror_gourami_soup termasuk resep regional")
	_assert(CookingMenu.is_regional_meal(&"windmill_honey_toast"), "windmill_honey_toast termasuk resep regional")

	var hf: Dictionary = CookingDatabase.get_meal(&"honey_fish")
	var eff_base: String = CookingMenu.format_meal_effects(hf, false)
	var eff_kitchen: String = CookingMenu.format_meal_effects(hf, true)
	_assert(eff_base.contains("+45 HP") and eff_base.contains("4:00"), "format_meal_effects(honey_fish, false) menampilkan +45 HP & 4:00 (%s)" % eff_base)
	_assert(eff_kitchen.contains("+60 HP") and eff_kitchen.contains("Stamina Penuh") and eff_kitchen.contains("6:00"), "format_meal_effects(honey_fish, true) menerapkan +15 HP & 1.5x durasi (%s)" % eff_kitchen)

	var tea: Dictionary = CookingDatabase.get_meal(&"camp_tea")
	_assert(CookingMenu.format_meal_effects(tea, false).contains("3:00"), "camp_tea tanpa Dapur Rempah = 3:00")
	_assert(CookingMenu.format_meal_effects(tea, true).contains("4:30") and CookingMenu.format_meal_effects(tea, true).contains("+30 HP"), "camp_tea + Dapur Rempah = +30 HP & 4:30")


func _unlock_all_regional(gs: GameStateStore) -> void:
	gs.set_flag(&"meadow_chimes_harmonized", true)
	gs.set_flag(&"ember_broth_known", true)
	for sp: StringName in [&"gourami_lake", &"barbel_river", &"catfish_swamp", &"trout_snow", &"carp_village"]:
		gs.record_species_catch(sp, 30, 10)


func _test_cooking_ui_runtime(gs: GameStateStore) -> void:
	gs.reset()
	paused = false

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(vp)

	var pre_conns: int = EventsBus.ref.cooking_requested.get_connections().size()
	var cook: CookingMenu = CookingMenu.new()
	vp.add_child(cook)
	await process_frame

	_assert(CookingMenu.ref == cook, "CookingMenu.ref terdaftar saat masuk tree")

	# 1. State dasar (4 resep, tanpa Dapur Rempah, tanpa buff aktif)
	gs.inventory.clear()
	EventsBus.ref.cooking_requested.emit("ui_cook_campfire_title")
	await process_frame
	var r_min: Vector2 = cook._root_panel.get_combined_minimum_size()
	var p_min: Vector2 = cook._panel.get_combined_minimum_size()
	_assert(r_min.x <= 444.0 and r_min.y <= 256.0, "Root fit 480x270 state dasar (%.1fx%.1f)" % [r_min.x, r_min.y])
	_assert(p_min.x <= 444.0 and p_min.y <= 256.0, "Panel fit 480x270 state dasar (%.1fx%.1f)" % [p_min.x, p_min.y])
	_assert(not cook._buff_bar.visible, "BuffBar tersembunyi saat belum ada buff aktif")
	_assert(not cook._active_buff_label.text.contains("Dapur Rempah"), "Teks Dapur Rempah tidak muncul sebelum upgrade kitchen")
	_assert(cook._recipe_count_label.text.contains("Resep 4/10"), "CountPlate menampilkan Resep 4/10 (%s)" % cook._recipe_count_label.text)

	# 2. Pindah ke honey_fish dengan bahan kurang -> warna merah & tombol disabled
	cook._unhandled_input(_make_key_event(KEY_S))
	_assert(cook._selected_idx == 1 and cook._detail_cook_btn.disabled, "KEY_S memilih honey_fish & _detail_cook_btn disabled saat bahan kurang")
	var ing_lbls_red: bool = false
	for ch: Node in cook._detail_ingredients_box.get_children():
		for sub: Node in ch.get_children():
			if sub is Label and (sub as Label).get_theme_color("font_color").is_equal_approx(CookingMenu.COL_LOSS):
				ing_lbls_red = true
	_assert(ing_lbls_red, "Ceklis bahan memakai warna merah COL_LOSS saat bahan kurang")

	# 3. Buka semua 9 resep + upgrade kitchen + buff aktif + judul panjang Klinik Timur + isi bahan
	cook.close_modal()
	_unlock_all_regional(gs)
	gs.homestead_upgrades.append(&"kitchen")
	gs.apply_meal_buff(&"camp_tea")
	gs.meal_buff_timer = 135.0
	gs.add_item(&"fish", 2)
	gs.add_item(&"honey", 2)
	EventsBus.ref.cooking_requested.emit("ui_cook_clinic_title")
	await process_frame

	var r_min9: Vector2 = cook._root_panel.get_combined_minimum_size()
	var p_min9: Vector2 = cook._panel.get_combined_minimum_size()
	_assert(r_min9.x <= 444.0 and r_min9.y <= 256.0, "Root fit 480x270 saat 9 resep & judul panjang (%.1fx%.1f)" % [r_min9.x, r_min9.y])
	_assert(p_min9.x <= 444.0 and p_min9.y <= 256.0, "Panel fit 480x270 saat 9 resep & judul panjang (%.1fx%.1f)" % [p_min9.x, p_min9.y])
	_assert(cook._title_label.text == "Dapur Herbal Klinik Timur", "Judul Klinik Timur diset benar")
	_assert(cook._active_buff_label.text.contains("Dapur Rempah"), "Bonus Dapur Rempah tampil setelah upgrade kitchen")
	_assert(cook._buff_bar.visible and cook._buff_bar._ratio > 0.0 and cook._buff_bar._ratio <= 1.0, "BuffBar tampil dengan rasio valid (%.2f)" % cook._buff_bar._ratio)
	_assert(cook._recipe_count_label.text.contains("Resep 10/10"), "CountPlate menampilkan Resep 10/10 (%s)" % cook._recipe_count_label.text)

	# Pilih mirror_gourami_soup (efek terpanjang) & pastikan tidak terpotong baris, lalu uji honey_fish -> warna hijau & masak via _cook_meal()
	cook._select_meal(4, false)
	await process_frame
	_assert(cook._detail_effects.get_line_count() <= cook._detail_effects.max_lines_visible, "Detail khasiat mirror_gourami_soup tidak terpotong max_lines_visible (%d/%d)" % [cook._detail_effects.get_line_count(), cook._detail_effects.max_lines_visible])
	cook._select_meal(1, false)
	_assert(not cook._detail_cook_btn.disabled, "_detail_cook_btn aktif saat bahan honey_fish cukup")
	var ing_lbls_green: bool = false
	for ch2: Node in cook._detail_ingredients_box.get_children():
		for sub2: Node in ch2.get_children():
			if sub2 is Label and (sub2 as Label).get_theme_color("font_color").is_equal_approx(CookingMenu.COL_GAIN):
				ing_lbls_green = true
	_assert(ing_lbls_green, "Ceklis bahan memakai warna hijau COL_GAIN saat bahan cukup")

	cook._cook_meal(&"honey_fish")
	_assert(not cook.visible and not paused, "_cook_meal() menutup menu & melepas pause")
	_assert(gs.active_meal_id == &"honey_fish" and InventoryLogic.count_item(gs.inventory, &"fish") == 1, "_cook_meal() mengonsumsi bahan & memasang buff honey_fish")

	# 4. Scroll otomatis baris bawah saat baru dibuka + navigasi W/S + ui_cancel + guard double-_close()
	EventsBus.ref.cooking_requested.emit("ui_cook_hearth_title")
	cook._select_meal(9, false)
	await process_frame
	await process_frame
	_assert(cook._scroll_box.scroll_vertical > 0, "ScrollContainer menggulir otomatis saat memilih indeks terbawah di frame buka (%d)" % cook._scroll_box.scroll_vertical)
	cook._select_meal(1, false)
	cook._unhandled_input(_make_key_event(KEY_W))
	_assert(cook._selected_idx == 0, "KEY_W memindahkan seleksi ke indeks 0")
	_assert(_has_no_forbidden_glyphs(cook), "Tidak ada glyph terlarang pada CookingMenu")

	cook._unhandled_input(_make_action_event(&"ui_cancel"))
	_assert(not cook.visible and not paused, "ui_cancel menutup CookingMenu & melepas pause")
	paused = true
	cook._close()
	_assert(paused, "Guard _close() kedua tidak melepas pause aktif")
	paused = false

	# 5. Cleanup sinyal _exit_tree()
	vp.queue_free()
	await process_frame
	_assert(CookingMenu.ref == null, "CookingMenu.ref bersih setelah keluar tree")
	_assert(EventsBus.ref.cooking_requested.get_connections().size() == pre_conns, "Sinyal cooking_requested terputus bersih di _exit_tree()")


func _has_no_forbidden_glyphs(root_n: Node) -> bool:
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is Label or cur is Button:
			var txt: String = (cur as Label).text if cur is Label else (cur as Button).text
			if txt.contains("\u2605") or txt.contains("\u2606") or txt.contains("\u25ce") or txt.contains("\u2013"):
				return false
		for ch: Node in cur.get_children():
			stack.append(ch)
	return true

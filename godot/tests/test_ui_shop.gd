extends SceneTree
## Suite pengujian otomatis headless untuk overhaul ShopMenu (Task UI-8):
## 1) inspect_info_for_entry() — delta senjata (+ dan -), zirah, jimat, serta item/penawar
## 2) format_price_summary() — harga normal, diskon Hari Pasar -15%, emas kurang, gratis, & jual
## 3) Anti-overflow 480x270 di seluruh 5 mode toko + tab Jual (terisi & kosong)
## 4) Navigasi _select_row(), W/S ubah inspeksi, Q/E pindah tab, ui_cancel, double-_close() guard
## 5) Pemutusan sinyal EventsBus.ref.shop_requested pada _exit_tree() & 0 glyph terlarang

const SHOP_SCENE: PackedScene = preload("res://ui/shop_menu.tscn")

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
		print_rich("[color=red]UI_SHOP FAIL: %s[/color]" % msg)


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
		_test_pure_helpers(gs)
		await _test_shop_ui_runtime(gs)

	paused = false
	print_rich("[color=cyan]TEST_UI_SHOP: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_pure_helpers(gs: GameStateStore) -> void:
	gs.reset()

	# 1a. Perbandingan senjata positif (crystal_sword vs starter_sword)
	gs.owned_weapons.append(&"starter_sword")
	gs.equipped_weapon_id = &"starter_sword"
	var w_up: Dictionary = ShopMenu.inspect_info_for_entry(&"crystal_sword", gs)
	_assert(int(w_up["delta_sign"]) == 1 and str(w_up["delta_text"]).contains("+") and str(w_up["delta_text"]).contains("ATK"), "crystal_sword vs starter_sword memberi delta ATK positif (%s)" % str(w_up["delta_text"]))

	# 1b. Perbandingan senjata negatif (starter_sword vs crystal_sword +2)
	gs.owned_weapons.append(&"crystal_sword")
	gs.weapon_upgrades["crystal_sword"] = 2
	gs.equipped_weapon_id = &"crystal_sword"
	var w_down: Dictionary = ShopMenu.inspect_info_for_entry(&"starter_sword", gs)
	_assert(int(w_down["delta_sign"]) == -1 and str(w_down["delta_text"]).contains("-"), "starter_sword vs crystal_sword +2 memberi delta negatif (%s)" % str(w_down["delta_text"]))

	# 1c. Perbandingan zirah (iron_chainmail vs cloth_tunic)
	gs.equipped_armor_id = &"cloth_tunic"
	var a_up: Dictionary = ShopMenu.inspect_info_for_entry(&"iron_chainmail", gs)
	_assert(int(a_up["delta_sign"]) == 1 and str(a_up["delta_text"]).contains("DEF"), "iron_chainmail vs cloth_tunic memberi delta DEF positif (%s)" % str(a_up["delta_text"]))

	# 1d. Jimat (kosong -> delta_sign == 1, terpasang -> delta_sign == 0)
	gs.equipped_charm_id = &""
	var c_free: Dictionary = ShopMenu.inspect_info_for_entry(&"mila_ribbon", gs)
	_assert(int(c_free["delta_sign"]) == 1 and str(c_free["delta_text"]).contains("+15 HP") and str(c_free["delta_text"]).contains("+1 DEF"), "mila_ribbon kosong menampilkan +15 HP & +1 DEF (%s)" % str(c_free["delta_text"]))
	gs.add_item(&"mila_ribbon", 1)
	gs.owned_charms.append(&"mila_ribbon")
	gs.equip_charm(&"mila_ribbon")
	var c_eq: Dictionary = ShopMenu.inspect_info_for_entry(&"mila_ribbon", gs)
	_assert(int(c_eq["delta_sign"]) == 0 and bool(c_eq["owned_gear"]) and str(c_eq["delta_text"]).contains("Terpasang"), "mila_ribbon terpasang menandai 'Terpasang' (%s)" % str(c_eq["delta_text"]))

	# 1e. Item habis pakai (potion & antidote)
	gs.inventory.clear()
	gs.add_item(&"potion", 3)
	var p_info: Dictionary = ShopMenu.inspect_info_for_entry(&"potion", gs)
	_assert(int(p_info["owned_count"]) == 3 and str(p_info["kind_label"]).contains("Tas: 3") and str(p_info["delta_text"]).contains("+") and str(p_info["delta_text"]).contains("HP"), "potion menampilkan stok tas & efek +HP (%s)" % str(p_info["kind_label"]))
	var anti_info: Dictionary = ShopMenu.inspect_info_for_entry(&"antidote", gs)
	_assert(str(anti_info["delta_text"]).contains("Sembuhkan Racun/Beku/Bakar"), "antidote menampilkan keterangan penyembuhan status")

	# 2. format_price_summary()
	_assert(ShopMenu.format_price_summary("buy", 40, 40, true, false) == "Harga: 40 G", "format_price_summary harga normal sesuai")
	var disc_s: String = ShopMenu.format_price_summary("buy", 34, 40, true, true)
	_assert(disc_s.contains("34 G") and disc_s.contains("Asli 40 G") and disc_s.contains("-15%"), "format_price_summary diskon Hari Pasar sesuai (%s)" % disc_s)
	_assert(ShopMenu.format_price_summary("buy", 80, 80, false, false).contains("Emas kurang"), "format_price_summary emas kurang sesuai")
	_assert(ShopMenu.format_price_summary("free", 0, 0, true, false) == "Gratis", "format_price_summary gratis sesuai")
	_assert(ShopMenu.format_price_summary("sell", 15, 15, true, false) == "Jual: +15 G", "format_price_summary mode jual sesuai")


func _check_fits_480x270(sm: ShopMenu, label: String) -> void:
	var r_min: Vector2 = sm.root_panel.get_combined_minimum_size()
	var p_min: Vector2 = sm.panel.get_combined_minimum_size()
	_assert(r_min.x <= 444.0 and r_min.y <= 256.0, "Root fit 480x270 saat %s (%.1fx%.1f)" % [label, r_min.x, r_min.y])
	_assert(p_min.x <= 444.0 and p_min.y <= 256.0, "Panel fit 480x270 saat %s (%.1fx%.1f)" % [label, p_min.x, p_min.y])


func _test_shop_ui_runtime(gs: GameStateStore) -> void:
	gs.reset()
	paused = false

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(vp)

	var pre_conns: int = EventsBus.ref.shop_requested.get_connections().size()
	var sm: ShopMenu = SHOP_SCENE.instantiate() as ShopMenu
	vp.add_child(sm)
	await process_frame

	# 1. Mode village_shop pada Hari Pasar (world_day = 7)
	gs.world_day = 7
	gs.gold = 300
	gs.add_item(&"potion", 2)
	gs.add_item(&"ore", 4)
	var v_items: Array[StringName] = [&"potion", &"iron_sword", &"leather_vest"]
	EventsBus.ref.shop_requested.emit(&"village_shop", "ui_shop_village", v_items)
	await process_frame
	_check_fits_480x270(sm, "village_shop")
	_assert(sm.gold_label.text.contains("Hari Pasar"), "GoldLabel menampilkan tag Hari Pasar pada hari ke-7")
	_assert(sm.inspect_price.text.contains("Asli") and sm.inspect_price.text.contains("-"), "InspectPrice menyorot harga asli & potongan Hari Pasar (%s)" % sm.inspect_price.text)
	var first_name: String = sm.inspect_name.text
	sm._unhandled_input(_make_key_event(KEY_S))
	_assert(sm._selected_idx == 1 and sm.inspect_name.text != first_name, "Navigasi KEY_S memindah seleksi & memperbarui Panel Inspeksi")
	sm._unhandled_input(_make_key_event(KEY_W))
	_assert(sm._selected_idx == 0 and sm.inspect_name.text == first_name, "Navigasi KEY_W mengembalikan seleksi")

	# 2. Tab Jual terisi & Q/E pindah tab
	sm._unhandled_input(_make_key_event(KEY_E))
	await process_frame
	_check_fits_480x270(sm, "sell_populated")
	_assert(sm._mode == "sell" and sm.inspect_price.text.contains("Jual: +"), "KEY_E memindah ke tab Jual dengan harga jual (%s)" % sm.inspect_price.text)

	# 3. Tab Jual kosong
	gs.inventory.clear()
	sm._rebuild()
	await process_frame
	_check_fits_480x270(sm, "sell_empty")
	_assert(sm._row_entries.is_empty() and not sm.inspect_action_btn.visible, "Tab Jual kosong menyembunyikan InspectActionBtn")
	sm._unhandled_input(_make_key_event(KEY_Q))
	_assert(sm._mode == "buy", "KEY_Q mengembalikan ke tab Beli")

	# 4. Cek 4 mode spesial lain (city_auction, mercenary_bounty, arena_master, caravan)
	gs.gold = 500
	sm._on_shop_requested(&"city_auction", "ui_shop_auction", [&"shard"])
	await process_frame
	_check_fits_480x270(sm, "city_auction")
	_assert(sm.list_box.get_child_count() == 4, "city_auction tetap menghasilkan tepat 4 lot di ListBox")

	sm._on_shop_requested(&"mercenary_bounty", "ui_shop_bounty", [&"hi_potion"])
	await process_frame
	_check_fits_480x270(sm, "mercenary_bounty")

	sm._on_shop_requested(&"arena_master", "ui_shop_arena", [])
	await process_frame
	_check_fits_480x270(sm, "arena_master")

	sm._on_shop_requested(&"caravan", "ui_shop_caravan", [&"bread_mila"])
	await process_frame
	_check_fits_480x270(sm, "caravan")

	_assert(_has_no_forbidden_glyphs(sm), "Tidak ada glyph terlarang pada ShopMenu")

	# 5. ui_cancel menutup toko + guard double-_close()
	sm._unhandled_input(_make_action_event(&"ui_cancel"))
	_assert(not sm.visible and not paused, "ui_cancel menutup ShopMenu & melepas pause")
	paused = true
	sm._close()
	_assert(paused, "Guard _close() kedua tidak melepas pause aktif")
	paused = false

	# 6. Pemutusan sinyal saat keluar tree
	vp.queue_free()
	await process_frame
	_assert(EventsBus.ref.shop_requested.get_connections().size() == pre_conns, "Sinyal shop_requested terputus bersih di _exit_tree()")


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

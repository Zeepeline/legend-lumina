extends SceneTree
## Suite pengujian otomatis headless untuk UI InventoryMenu (Task UI-1):
## 1) Bebas overflow vertikal & horizontal pada resolusi dasar 480x270 (termasuk stat_points > 0 & nama terpanjang)
## 2) Kalkulasi live stat delta (compute_equip_deltas & format_delta_summary) untuk senjata, zirah, jimat, & konsumsi
## 3) Potret skin dinamis (mc2_slave vs mc2), slot alpha kosong/isi, lencana E/Qty non-tabrakan, navigasi tab/slot/action, & icon_for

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
		print_rich("[color=red]UI_INV FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await process_frame

	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "Autoload GameStateStore & EventsBus tersedia")
	if gs != null:
		await _test_compute_equip_deltas(gs)
		await _test_layout_no_overflow(gs)
		await _test_ui_interactions_and_portrait(gs)
		_test_icon_for_regression()

	paused = false
	print_rich("[color=cyan]TEST_UI_INVENTORY: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_compute_equip_deltas(gs: GameStateStore) -> void:
	gs.reset()
	gs.add_item(&"starter_sword", 1)
	gs.equip_weapon(&"starter_sword")
	gs.add_item(&"crystal_sword", 1)
	gs.weapon_upgrades["crystal_sword"] = 2
	gs.add_item(&"stone_armor", 1)
	gs.add_item(&"mila_ribbon", 1)
	gs.add_item(&"lumina_talisman", 1)

	# 1. Weapon swap: starter_sword -> crystal_sword +2
	var w_st: WeaponData = ItemDatabase.get_weapon(&"starter_sword")
	var w_cr: WeaponData = ItemDatabase.get_weapon(&"crystal_sword")
	var d_wpn: Dictionary = InventoryMenu.compute_equip_deltas(gs, &"crystal_sword", "weapon")
	var exp_atk: int = (w_cr.damage_bonus + CraftLogic.weapon_upgrade_atk(2)) - w_st.damage_bonus
	var exp_mag: int = (w_cr.magic_bonus + CraftLogic.weapon_upgrade_mag(w_cr, 2)) - w_st.magic_bonus
	_assert(int(d_wpn["atk"]) == exp_atk, "Delta ATK senjata crystal_sword+2 = %d (diharapkan %d)" % [int(d_wpn["atk"]), exp_atk])
	_assert(int(d_wpn["mag"]) == exp_mag, "Delta MAG senjata crystal_sword+2 = %d (diharapkan %d)" % [int(d_wpn["mag"]), exp_mag])
	_assert(not bool(d_wpn["is_unequip"]), "Memilih senjata belum terpasang bukan unequip")

	# 2. Weapon unequip: saat crystal_sword +2 terpasang -> delta negatif menuju unarmed
	gs.equip_weapon(&"crystal_sword")
	var d_un: Dictionary = InventoryMenu.compute_equip_deltas(gs, &"crystal_sword", "weapon")
	_assert(bool(d_un["is_unequip"]), "Memilih senjata terpasang menandai is_unequip")
	_assert(int(d_un["atk"]) < 0 and int(d_un["mag"]) < 0, "Delta lepas senjata menghasilkan ATK/MAG negatif")

	# 3. Armor swap: cloth_tunic -> stone_armor (+8 DEF, +35 HP)
	var d_arm: Dictionary = InventoryMenu.compute_equip_deltas(gs, &"stone_armor", "armor")
	_assert(int(d_arm["def"]) == 8 and int(d_arm["hp"]) == 35, "Delta zirah stone_armor +8 DEF / +35 HP (%s)" % str(d_arm))

	# 4. Charm equip & unequip: empty -> lumina_talisman -> mila_ribbon -> unequip
	var d_ch: Dictionary = InventoryMenu.compute_equip_deltas(gs, &"lumina_talisman", "charm")
	_assert(int(d_ch["mag"]) > 0 or int(d_ch["mp"]) > 0, "Delta pasang lumina_talisman menambah MAG/MP")
	gs.equip_charm(&"mila_ribbon")
	var d_ch_un: Dictionary = InventoryMenu.compute_equip_deltas(gs, &"mila_ribbon", "charm")
	_assert(bool(d_ch_un["is_unequip"]), "Memilih jimat terpasang menandai is_unequip")
	_assert(int(d_ch_un["hp"]) < 0, "Lepas mila_ribbon memberi delta HP negatif")

	# 5. Consumable summary text
	var s_pot: String = InventoryMenu.format_delta_summary(gs, &"potion", "item")
	var s_hon: String = InventoryMenu.format_delta_summary(gs, &"honey", "item")
	_assert(s_pot.contains("+40 HP"), "Ringkasan potion memuat '+40 HP' (%s)" % s_pot)
	_assert(s_hon.contains("+30 HP") and s_hon.contains("+12 MP"), "Ringkasan honey memuat HP & MP (%s)" % s_hon)
	await process_frame


func _test_layout_no_overflow(gs: GameStateStore) -> void:
	gs.reset()
	gs.add_item(&"crystal_sword", 1)
	gs.weapon_upgrades["crystal_sword"] = 3
	gs.equip_weapon(&"crystal_sword")
	gs.add_item(&"stone_armor", 1)
	gs.armor_upgrades["stone_armor"] = 3
	gs.equip_armor(&"stone_armor")
	gs.add_item(&"frost_brooch", 1)
	gs.equip_charm(&"frost_brooch")
	gs.add_item(&"potion", 12)
	gs.add_item(&"grilled_fish", 5)

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(vp)

	var inv_path: String = "res://ui/inventory_menu.tscn"
	var inv_ps: PackedScene = ResourceLoader.load(inv_path) as PackedScene
	_assert(inv_ps != null, "Scene inventory_menu.tscn termuat")
	if inv_ps == null:
		vp.queue_free()
		return

	var im: InventoryMenu = inv_ps.instantiate() as InventoryMenu
	vp.add_child(im)
	await process_frame

	# Kasus A: stat_points == 0 (panel upgrade tersembunyi)
	gs.stat_points = 0
	im.call("_open")
	await process_frame
	_assert(im.visible, "InventoryMenu terlihat setelah _open()")
	_assert(not im.stat_upgrade_box.visible, "StatUpgradeBox tersembunyi saat stat_points == 0")
	var min_root_a: Vector2 = im.root_panel.get_combined_minimum_size()
	_assert(min_root_a.x <= 480.0 and min_root_a.y <= 270.0, "Ukuran Root muat di 480x270 saat stat_points=0 (%s)" % str(min_root_a))
	_assert(im.left_vbox.get_combined_minimum_size().y <= 214.0, "Tinggi minimum Left VBox <= 214 saat stat_points=0 (%.1f)" % im.left_vbox.get_combined_minimum_size().y)

	# Kasus B: stat_points == 3 + tab senjata + preview delta panjang
	gs.stat_points = 3
	im.call("_switch_tab", "weapons")
	await process_frame
	_assert(im.stat_upgrade_box.visible, "StatUpgradeBox tampil saat stat_points > 0")
	var min_vbox_b: Vector2 = im.left_vbox.get_combined_minimum_size()
	var min_up_b: Vector2 = im.stat_upgrade_box.get_combined_minimum_size()
	var min_root_b: Vector2 = im.root_panel.get_combined_minimum_size()
	_assert(min_root_b.x <= 480.0 and min_root_b.y <= 270.0, "Ukuran Root muat di 480x270 saat stat_points=3 (%s)" % str(min_root_b))
	_assert(min_vbox_b.y <= 214.0, "Tinggi minimum Left VBox <= 214 saat stat_points=3 (%.1f)" % min_vbox_b.y)
	_assert(min_up_b.x <= 134.0, "Lebar StatUpgradeBox muat di kolom Left <= 134 (%.1f)" % min_up_b.x)
	_assert(im.weapon_name.text.contains("+3"), "WeaponName menampilkan +3 (%s)" % im.weapon_name.text)
	_assert(im.armor_name.text.contains("+3"), "ArmorName menampilkan +3 (%s)" % im.armor_name.text)

	im.call("_close")
	vp.queue_free()
	await process_frame


func _test_ui_interactions_and_portrait(gs: GameStateStore) -> void:
	gs.reset()
	gs.add_item(&"starter_sword", 1)
	gs.equip_weapon(&"starter_sword")
	gs.add_item(&"iron_sword", 1)
	gs.add_item(&"potion", 3)
	gs.add_item(&"mila_ribbon", 1)

	var inv_path: String = "res://ui/inventory_menu.tscn"
	var inv_ps: PackedScene = ResourceLoader.load(inv_path) as PackedScene
	var im: InventoryMenu = inv_ps.instantiate() as InventoryMenu
	root.add_child(im)
	await process_frame

	gs.skin_id = &"mc2_slave"
	im.call("_open")
	await process_frame

	# Potret dinamis mengikuti skin_id
	_assert(im._fig_atlas != null and im._fig_atlas.atlas == InventoryMenu.HERO_TEX_SLAVE, "Potret awal memakai hero_mc2_slave")
	gs.skin_id = &"mc2"
	EventsBus.ref.skin_changed.emit(&"mc2")
	await process_frame
	_assert(im._fig_atlas.atlas == InventoryMenu.HERO_TEX_MC2, "Potret berubah ke hero_mc2 saat skin_changed dipancarkan")

	# Slot alpha kosong = 0.48 vs terisi = 1.0, dan lencana E tidak bertabrakan dengan Qty
	im.call("_switch_tab", "items")
	await process_frame
	_assert(is_equal_approx(im._slot_btns[0].self_modulate.a, 1.0), "Slot terisi memiliki alpha 1.0")
	_assert(is_equal_approx(im._slot_btns[10].self_modulate.a, 0.48), "Slot kosong memiliki alpha 0.48")

	# Cycle tab Q/E & navigasi slot senjata
	im.call("_cycle_tab", 1)
	_assert(im._tab == "weapons", "_cycle_tab(1) berpindah ke tab weapons")
	var eq_btn: Button = im._slot_btns[0]
	var eq_badge: Label = eq_btn.get_node("EqBadge") as Label
	var qty_badge: Label = eq_btn.get_node("Qty") as Label
	_assert(eq_badge != null and qty_badge != null, "Slot memiliki node EqBadge & Qty")
	_assert(not eq_badge.get_rect().intersects(qty_badge.get_rect()), "Area EqBadge dan Qty tidak tumpang tindih")
	_assert(eq_badge.visible, "Slot senjata terpasang menyalakan EqBadge")

	# Pilih slot ke-2 (iron_sword), verifikasi preview delta positif ATK, lalu pasang & lepas
	im.call("_move_selection", 1)
	_assert(im._selected == 1, "_move_selection(1) memilih slot 1")
	var atk_lbl: Label = im._stat_val_labels["atk"] as Label
	_assert(atk_lbl.text.contains("->"), "StatsGrid ATK menampilkan pratinjau delta ('->'): %s" % atk_lbl.text)
	_assert(im.delta_label.text.contains("ATK"), "DeltaLabel menampilkan detail ATK (%s)" % im.delta_label.text)

	im.call("_on_action")
	_assert(gs.equipped_weapon_id == &"iron_sword", "Aksi pada slot iron_sword memasangnya")
	# Klik aksi lagi saat iron_sword sudah terpasang -> lepas ke Tangan Kosong
	im.call("_on_action")
	_assert(gs.equipped_weapon_id == &"", "Aksi kedua pada senjata terpasang melepas senjata ke tangan kosong")

	# Alokasi stat point dari UI
	var pts_before: int = gs.stat_points
	var atk_before: int = gs.attack
	im.call("_on_spend_stat", &"atk")
	_assert(gs.stat_points == pts_before - 1 and gs.attack == atk_before + 3, "Tombol +ATK menghabiskan stat_points & menambah ATK")

	im.call("_close")
	_assert(not im.visible, "InventoryMenu tertutup setelah _close()")
	im.queue_free()
	await process_frame


func _test_icon_for_regression() -> void:
	for iid: StringName in [&"starter_sword", &"cloth_tunic", &"potion", &"antidote", &"mila_ribbon"]:
		_assert(InventoryMenu.icon_for(iid) != null, "InventoryMenu.icon_for(%s) mengembalikan tekstur non-null" % String(iid))
	_assert(InventoryMenu.icon_for(&"") == null, "InventoryMenu.icon_for(&\"\") mengembalikan null")

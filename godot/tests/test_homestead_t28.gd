extends SceneTree
## Suite tes otomatis T-28: Fasad Luar Progresif Rumah Arka (`HomesteadExteriorRig`)
## & Sudut Pajangan Senjata/Zirah di Loteng (`GalleryController` + `CollectionDatabase.armory_summary`).

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL: %s[/color]" % msg)


func _load_res(path: String) -> Resource:
	return ResourceLoader.load(path)


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true

	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore aktif")
	if gs == null:
		quit(1)
		return true

	# 1. CollectionDatabase.armory_summary (0% -> parsial -> 100%) + R-04 tetap 17 entri & bonus utuh
	gs.reset()
	_assert(CollectionDatabase.ENTRIES.size() == 17, "R-04 invariant: CollectionDatabase tetap 17 entri")
	var s0: Dictionary = CollectionDatabase.armory_summary(gs)
	_assert(int(s0["weapons_owned"]) == 0 and int(s0["weapons_total"]) == 6, "Awal: 0/6 senjata dimiliki")
	_assert(int(s0["armors_owned"]) == 1 and int(s0["armors_total"]) == 4, "Awal: 1/4 zirah (cloth_tunic)")
	_assert(int(s0["total_forge_levels"]) == 0, "Awal: total tempa 0")
	_assert((s0["next_weapon_id"] as StringName) == &"starter_sword", "Saran senjata pertama = starter_sword")
	_assert((s0["next_armor_id"] as StringName) == &"leather_vest", "Saran zirah berikutnya = leather_vest")

	gs.owned_weapons = [&"starter_sword", &"iron_spear", &"battle_axe"]
	gs.equipped_weapon_id = &"battle_axe"
	gs.weapon_upgrades[&"battle_axe"] = 2
	gs.owned_armors = [&"cloth_tunic", &"leather_vest", &"iron_chainmail"]
	gs.equipped_armor_id = &"iron_chainmail"
	gs.armor_upgrades[&"iron_chainmail"] = 1
	var s_mid: Dictionary = CollectionDatabase.armory_summary(gs)
	_assert(int(s_mid["weapons_owned"]) == 3 and int(s_mid["armors_owned"]) == 3, "Parsial: 3 senjata & 3 zirah")
	_assert(int(s_mid["total_forge_levels"]) == 3, "Parsial: total tempa = 2 + 1 = 3")
	_assert((s_mid["best_weapon_id"] as StringName) == &"battle_axe", "Senjata terkuat = battle_axe +2")
	_assert((s_mid["best_armor_id"] as StringName) == &"iron_chainmail", "Zirah terkuat = iron_chainmail +1")

	gs.owned_weapons = CollectionDatabase.ARMORY_WEAPON_ORDER.duplicate()
	gs.owned_armors = CollectionDatabase.ARMORY_ARMOR_ORDER.duplicate()
	var s_full: Dictionary = CollectionDatabase.armory_summary(gs)
	_assert(int(s_full["weapons_owned"]) == 6 and int(s_full["armors_owned"]) == 4, "Penuh: 6/6 senjata & 4/4 zirah")
	_assert((s_full["next_weapon_id"] as StringName) == &"" and (s_full["next_armor_id"] as StringName) == &"", "Penuh: saran berikutnya kosong")

	# 2. GalleryController di home_gallery.tscn: 17 Slot_* tetap utuh + ArmoryWeaponRack & ArmoryArmorRack
	gs.reset()
	gs.owned_weapons = [&"starter_sword", &"iron_sword", &"crystal_sword"]
	gs.equipped_weapon_id = &"crystal_sword"
	gs.weapon_upgrades[&"crystal_sword"] = 3
	gs.owned_armors = [&"cloth_tunic", &"stone_armor"]
	gs.equipped_armor_id = &"stone_armor"
	gs.armor_upgrades[&"stone_armor"] = 2

	var gal_ps: PackedScene = _load_res("res://maps/interiors/home_gallery.tscn") as PackedScene
	_assert(gal_ps != null, "home_gallery.tscn termuat")
	if gal_ps != null:
		var gal_room: Node2D = gal_ps.instantiate() as Node2D
		root.add_child(gal_room)
		var gc: GalleryController = GalleryController.new()
		gal_room.add_child(gc)

		var slot_cnt: int = 0
		var wpn_cnt: int = 0
		var arm_cnt: int = 0
		for ch: Node in gc.get_children():
			if ch.name.begins_with("Slot_"):
				slot_cnt += 1
			elif ch.name.begins_with("ArmoryWpn_"):
				wpn_cnt += 1
			elif ch.name.begins_with("ArmoryArm_"):
				arm_cnt += 1
		_assert(slot_cnt == 17, "R-04 invariant: tepat 17 node Slot_* (found %d)" % slot_cnt)
		_assert(wpn_cnt == 6, "T-28: tepat 6 ikon ArmoryWpn_* (found %d)" % wpn_cnt)
		_assert(arm_cnt == 4, "T-28: tepat 4 ikon ArmoryArm_* (found %d)" % arm_cnt)
		_assert(gc.get_node_or_null("ArmoryWeaponRack") != null, "T-28: ArmoryWeaponRack terpasang")
		_assert(gc.get_node_or_null("ArmoryArmorRack") != null, "T-28: ArmoryArmorRack terpasang")

		var sp_owned: Sprite2D = gc.get_node_or_null("ArmoryWpn_crystal_sword") as Sprite2D
		var sp_locked: Sprite2D = gc.get_node_or_null("ArmoryWpn_battle_axe") as Sprite2D
		_assert(sp_owned != null and sp_owned.modulate.a > 0.95 and sp_owned.material != null, "Senjata aktif & ditempa tampil penuh + shimmer")
		_assert(sp_locked != null and sp_locked.modulate.a < 0.35, "Senjata belum dimiliki tampil sebagai siluet")

		var sp_a_own: Sprite2D = gc.get_node_or_null("ArmoryArm_stone_armor") as Sprite2D
		var sp_a_lock: Sprite2D = gc.get_node_or_null("ArmoryArm_leather_vest") as Sprite2D
		_assert(sp_a_own != null and sp_a_own.modulate.a > 0.95 and sp_a_own.material != null, "Zirah aktif & ditempa tampil penuh + shimmer")
		_assert(sp_a_lock != null and sp_a_lock.modulate.a < 0.35, "Zirah belum dimiliki tampil sebagai siluet")

		# Verifikasi interaksi dialog rak senjata, manekin zirah, & meja kurator
		var captured_dlgs: Array[DialogueData] = []
		var on_dlg: Callable = func(d: DialogueData) -> void:
			captured_dlgs.append(d)
		EventsBus.ref.dialogue_requested.connect(on_dlg)
		var ia_w: Interactable = gc.get_node_or_null("InspectArmoryWeapons") as Interactable
		var ia_a: Interactable = gc.get_node_or_null("InspectArmoryArmors") as Interactable
		_assert(ia_w != null and ia_w.get_prompt_text() == "[E] Rak Pajangan Senjata", "Prompt dinamis Rak Senjata benar")
		_assert(ia_a != null and ia_a.get_prompt_text() == "[E] Manekin Pajangan Zirah", "Prompt dinamis Manekin Zirah benar")
		if ia_w != null:
			ia_w.interact(null)
		if ia_a != null:
			ia_a.interact(null)
		gc._open_curator_summary_dialogue()
		EventsBus.ref.dialogue_requested.disconnect(on_dlg)
		_assert(captured_dlgs.size() == 3, "Dialog rak senjata, zirah, & kurator semua terkirim (%d)" % captured_dlgs.size())
		if captured_dlgs.size() == 3:
			_assert(captured_dlgs[0].line_keys[0].contains("3/6"), "Dialog rak senjata melaporkan 3/6")
			_assert(captured_dlgs[1].line_keys[0].contains("2/4"), "Dialog manekin zirah melaporkan 2/4")
			_assert(captured_dlgs[2].line_keys.size() == 3 and captured_dlgs[2].line_keys[2].contains("+5"), "Ringkasan kurator menyertakan Galeri Persenjataan (+5 tempa)")

		root.remove_child(gal_room)
		gal_room.free()

	# 3. HomesteadExteriorRig di HouseArka (village.tscn)
	gs.reset()
	gs.world_hour = 11.0
	_assert(HomesteadExteriorRig.active_exterior_stages(gs).is_empty(), "0 upgrade -> 0 ornamen fasad luar")

	var vil_ps: PackedScene = _load_res("res://maps/village.tscn") as PackedScene
	_assert(vil_ps != null, "village.tscn termuat")
	if vil_ps != null:
		var vil: Node2D = vil_ps.instantiate() as Node2D
		root.add_child(vil)
		var house: Node2D = vil.get_node_or_null("YSorted/HouseArka") as Node2D
		var door_home: Node2D = vil.get_node_or_null("DoorHome") as Node2D
		_assert(house != null and door_home != null, "HouseArka & DoorHome ditemukan di village.tscn")
		if house != null and door_home != null:
			var rig: HomesteadExteriorRig = HomesteadExteriorRig.new()
			house.add_child(rig)
			_assert(rig.get_child_count() == 0, "Saat 0 upgrade, HomesteadExteriorRig memiliki 0 child visual")

			# Aktifkan 4 pemugaran satu per satu lewat sinyal homestead_changed
			gs.homestead_upgrades = [&"workshop", &"kitchen", &"arcane_study", &"gallery_wing"]
			EventsBus.ref.homestead_changed.emit()
			_assert(rig.get_node_or_null("ExtWorkshopAnvil") != null, "Upgrade workshop memunculkan paron & rak perkakas")
			_assert(rig.get_node_or_null("ExtKitchenFlowerL") != null and rig.get_node_or_null("ExtKitchenFlowerR") != null and rig.get_node_or_null("ExtKitchenBasket") != null,
				"Upgrade kitchen memunculkan 2 kotak bunga jendela & keranjang bumbu")
			_assert(rig.get_node_or_null("ExtArcaneLantern") != null, "Upgrade arcane_study memunculkan tiang lentera kristal safir")
			_assert(rig.get_node_or_null("ExtGalleryDormer") != null and rig.get_node_or_null("ExtGalleryBanner") != null,
				"Upgrade gallery_wing memunculkan jendela loteng & panji Lumina")
			_assert(rig.get_node_or_null("ExtHeroBunting") == null, "Umbul-umbul prestasi belum muncul saat koleksi < 10/17")
			_assert(not rig.is_night_lit(), "Jam 11:00 siang -> jendela loteng mode siang")

			# Aktifkan 10 koleksi Loteng -> umbul-umbul pahlawan muncul
			for bflg: StringName in [
				&"boss_squeen", &"boss_slaver_captain", &"boss_golemk",
				&"boss_samurai", &"boss_witch", &"boss_kryos",
				&"curio_bottle_1", &"curio_bottle_2", &"curio_bottle_3", &"runestone_lake_read",
			]:
				gs.set_flag(bflg, true)
			EventsBus.ref.homestead_changed.emit()
			_assert(rig.get_node_or_null("ExtHeroBunting") != null, "Koleksi >= 10/17 memunculkan umbul-umbul perayaan di bawah atap")

			# Reaksi malam hari (21:00)
			gs.world_hour = 21.0
			EventsBus.ref.time_of_day_changed.emit(21.0)
			_assert(rig.is_night_lit(), "Jam 21:00 malam -> is_night_lit() aktif")
			var dorm_sp: Sprite2D = rig.get_node_or_null("ExtGalleryDormer") as Sprite2D
			var dorm_at: AtlasTexture = dorm_sp.texture as AtlasTexture if dorm_sp != null else null
			_assert(dorm_at != null and dorm_at.region == HomesteadExteriorRig.REGION_DORMER_NIGHT,
				"Jendela loteng berganti ke kaca menyala emas saat malam")

			# Verifikasi keamanan posisi: tidak ada ornamen yang menutup koordinat DoorHome (-1, -51)
			var door_local: Vector2 = door_home.position - house.position
			for ch_ext: Node in rig.get_children():
				if ch_ext is Sprite2D:
					var sp_ext: Sprite2D = ch_ext as Sprite2D
					var sz: Vector2 = sp_ext.texture.get_size()
					var r_ext: Rect2 = Rect2(sp_ext.position - sz * 0.5, sz)
					_assert(not r_ext.has_point(door_local), "Ornamen %s tidak menghalangi DoorHome (%s)" % [String(sp_ext.name), str(door_local)])
					_assert(r_ext.position.x >= -152.0 and r_ext.end.x <= 152.0 and r_ext.position.y >= -280.0 and r_ext.end.y <= 8.0,
						"Ornamen %s berada rapi dalam bingkai HouseArka" % String(sp_ext.name))

		root.remove_child(vil)
		vil.free()

	gs.reset()
	print_rich("[b]Homestead T-28 Test: %d passed, %d failed[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true

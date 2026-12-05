extends SceneTree
## Suite pengujian otomatis 7 sistem kegunaan drop Slime Bara (Ember Slime):
## 1) 3 ItemData baru & ikon 14x14 bebas #000000 + lokalisasi Bahasa Indonesia
## 2) Undian drop multi-tier Slime Bara (Jeli 42% + Gel Bara 28% + Inti Bara 8%)
## 3) Alkimia & olesan Minyak Bilah Api (+3 ATK, cairkan Beku, tebasan api Burn 60 dtk, Save v4)
## 4) Ukiran Rune Bara (kombo ke-3 Burn) & Rune Hangat (kebal Beku)
## 5) Masakan Kaldu Bara Puncak (buka otomatis dari Gel Bara, +3 DEF, Pancing 135%, Kebal Beku)
## 6) Lampu Toples Bara di Rumah Arka (+25 Stamina) & Upgrade Lentera Gua/Malam Player
## 7) Barter Kafilah Jalan Raya & Kota Lumina

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]EMBER_LOOT FAIL: %s[/color]" % msg)


func _load_res(path: String) -> Resource:
	return ResourceLoader.load(path)


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	TranslationServer.set_locale("id")
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore tersedia")
	if gs == null:
		quit(1)
		return true

	# 1. ItemData, lokalisasi, & audit piksel ikon 14x14 bebas #000000
	for iid: StringName in [&"ember_gel", &"ember_core", &"fire_blade_oil"]:
		var it: ItemData = ItemDatabase.get_item(iid)
		_assert(it != null, "ItemDatabase memuat %s" % String(iid))
		if it != null:
			var nm: String = TranslationServer.translate(it.name_key)
			var ds: String = TranslationServer.translate(it.description_key)
			_assert(nm != it.name_key and not nm.is_empty(), "Nama lokalisasi %s valid (%s)" % [String(iid), nm])
			_assert(ds != it.description_key and not ds.contains(char(0x2013)), "Deskripsi %s valid & bebas en-dash" % String(iid))
		var ic: Texture2D = InventoryMenu.icon_for(iid)
		_assert(ic != null and ic.get_width() == 14 and ic.get_height() == 14, "Ikon %s berukuran tepat 14x14" % String(iid))
		if ic != null:
			var img: Image = ic.get_image()
			var has_pure_black: bool = false
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x, y)
					if c.a > 0.01 and c.r8 == 0 and c.g8 == 0 and c.b8 == 0:
						has_pure_black = true
			_assert(not has_pure_black, "Ikon %s 100%% bebas piksel #000000" % String(iid))

	# 2. Undian drop sekunder & langka khusus ember_slime
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 20261205
	var cnt_core: int = 0
	var cnt_gel: int = 0
	var cnt_other: int = 0
	for _i: int in 1000:
		var drop: StringName = ItemDatabase.roll_extra_slime_loot(&"ember_slime", rng)
		if drop == &"ember_core":
			cnt_core += 1
		elif drop == &"ember_gel":
			cnt_gel += 1
		if ItemDatabase.roll_extra_slime_loot(&"slime", rng) != &"":
			cnt_other += 1
	_assert(cnt_core >= 45 and cnt_core <= 120, "Inti Bara jatuh ~8%% dari ember_slime (%d/1000)" % cnt_core)
	_assert(cnt_gel >= 220 and cnt_gel <= 340, "Gel Bara jatuh ~28%% dari ember_slime (%d/1000)" % cnt_gel)
	_assert(cnt_other == 0, "Mob selain ember_slime tidak menjatuhkan loot bara (%d)" % cnt_other)

	# 3. Alkimia & pemakaian Minyak Bilah Api + persistensi Save v4
	gs.reset()
	gs.add_item(&"ember_gel", 2)
	gs.add_item(&"jelly", 1)
	_assert(bool(gs.flags.get("ember_broth_known", false)), "Memperoleh Gel Bara otomatis membuka resep Kaldu Bara Puncak")
	_assert(gs.craft_recipe(&"fire_blade_oil"), "Racik fire_blade_oil berhasil dengan 2 Gel Bara + 1 Jeli")
	_assert(InventoryLogic.count_item(gs.inventory, &"fire_blade_oil") == 1, "Inventaris menerima 1 Minyak Bilah Api")

	var atk_before_oil: int = gs.total_attack()
	gs.apply_status(&"freeze", 4.0)
	_assert(gs.has_status(&"freeze"), "Pemain terkena status Beku sebelum memakai minyak")
	_assert(gs.use_item(&"fire_blade_oil"), "Minyak Bilah Api bisa dipakai saat HP/MP penuh")
	_assert(not gs.has_status(&"freeze"), "Minyak Bilah Api langsung mencairkan status Beku")
	_assert(is_equal_approx(gs.fire_blade_timer, GameStateStore.FIRE_BLADE_DURATION), "Timer Minyak Bilah Api aktif 60 dtk")
	_assert(gs.total_attack() == atk_before_oil + GameStateStore.FIRE_BLADE_ATK_BONUS, "Minyak Bilah Api menambah +3 ATK")

	var saved_dict: Dictionary = gs.to_dict()
	gs.reset()
	_assert(is_zero_approx(gs.fire_blade_timer), "Reset membersihkan fire_blade_timer")
	gs.from_dict(saved_dict)
	_assert(gs.fire_blade_timer > 59.0, "fire_blade_timer tersimpan & dipulihkan di Save v4")

	# 4. Ukiran Rune Bara & Rune Hangat + interaksi dengan Player hitbox & lentera
	gs.reset()
	gs.gold = 300
	gs.owned_weapons = [&"iron_sword"]
	gs.equipped_weapon_id = &"iron_sword"
	gs.owned_armors = [&"cloth_tunic", &"iron_chainmail"]
	gs.equipped_armor_id = &"iron_chainmail"
	gs.add_item(&"ember_core", 1)
	gs.add_item(&"ore", 2)
	gs.add_item(&"ember_gel", 2)
	gs.add_item(&"pelt", 1)

	var atk_w0: int = gs.total_attack()
	var mag_w0: int = gs.total_magic()
	_assert(ForgeRuneDatabase.inscribe_rune(gs, "weapon", &"iron_sword", &"rune_ember"), "Ukiran Rune Bara pada iron_sword berhasil")
	_assert(gs.total_attack() == atk_w0 + 2 and gs.total_magic() == mag_w0 + 1, "Rune Bara memberi +2 ATK & +1 MAG")

	gs.apply_status(&"freeze", 4.0)
	_assert(gs.has_status(&"freeze"), "Sebelum Rune Hangat, pemain bisa terkena Beku")
	var def_a0: int = gs.total_defense()
	var hp_a0: int = gs.total_max_hp()
	_assert(ForgeRuneDatabase.inscribe_rune(gs, "armor", &"iron_chainmail", &"rune_hearth"), "Ukiran Rune Hangat pada iron_chainmail berhasil")
	_assert(gs.total_defense() == def_a0 + 2 and gs.total_max_hp() == hp_a0 + 14, "Rune Hangat memberi +2 DEF & +14 Max HP")
	_assert(not gs.has_status(&"freeze") and gs.is_immune_to_status(&"freeze"), "Rune Hangat mencairkan & memberi kekebalan penuh Beku")
	_assert(not gs.apply_status(&"freeze", 4.0), "Serangan Beku ditolak saat mengenakan zirah ber-Rune Hangat")

	var player_ps: PackedScene = _load_res("res://systems/player/player.tscn") as PackedScene
	_assert(player_ps != null, "player.tscn termuat")
	if player_ps != null:
		var pl: Player = player_ps.instantiate() as Player
		root.add_child(pl)
		pl.activate_melee_hitbox(1)
		_assert(pl.melee_hitbox.status_effect == &"", "Kombo ke-1 tanpa minyak belum menyulut Burn")
		pl.activate_melee_hitbox(3)
		_assert(pl.melee_hitbox.element_id == &"fire" and pl.melee_hitbox.status_effect == &"burn",
			"Kombo ke-3 dengan Rune Bara menyulut elemen api & status Burn")
		pl.deactivate_melee_hitbox()

		gs.fire_blade_timer = 30.0
		pl.activate_melee_hitbox(1)
		_assert(pl.melee_hitbox.element_id == &"fire" and pl.melee_hitbox.status_effect == &"burn",
			"Saat Minyak Bilah Api aktif, tebasan biasa langsung menyulut Burn")
		pl.deactivate_melee_hitbox()

		gs.is_dark_cave = true
		gs.set_flag(&"ember_lantern_crafted", false)
		pl._refresh_torch_visibility(21.0)
		var base_scale: float = pl.torch_light.texture_scale
		var base_cave_e: float = pl.torch_light.energy
		gs.set_flag(&"ember_lantern_crafted", true)
		pl._refresh_torch_visibility(21.0)
		_assert(pl.torch_light.texture_scale > base_scale and pl.torch_light.energy > base_cave_e,
			"Upgrade Lentera Bara meningkatkan radius (%.2f->%.2f) & energi cahaya gua (%.2f->%.2f)" % [
				base_scale, pl.torch_light.texture_scale, base_cave_e, pl.torch_light.energy
			])
		root.remove_child(pl)
		pl.free()

	# 5. Masakan Kaldu Bara Puncak (anti-beku + umpan pancing)
	gs.reset()
	gs.add_item(&"ember_gel", 1)
	gs.add_item(&"fish", 1)
	var unlocked_m: Array[Dictionary] = CookingDatabase.unlocked_meals(gs.caught_fish_species, gs.flags)
	var found_broth: bool = false
	for m_entry: Dictionary in unlocked_m:
		if (m_entry["id"] as StringName) == &"ember_spice_broth":
			found_broth = true
	_assert(found_broth, "Kaldu Bara Puncak terbuka di daftar masakan setelah memperoleh Gel Bara")
	var broth_spec: Dictionary = CookingDatabase.get_meal(&"ember_spice_broth")
	_assert(CookingDatabase.consume_ingredients(gs.inventory, broth_spec), "Bahan Kaldu Bara Puncak terkonsumsi bersih")
	gs.apply_status(&"freeze", 4.0)
	gs.apply_meal_buff(&"ember_spice_broth")
	_assert(not gs.has_status(&"freeze") and gs.is_immune_to_status(&"freeze"), "Kaldu Bara Puncak mencairkan & memberi Kebal Beku")
	_assert(is_equal_approx(gs.meal_fish_focus_mult(), 1.35) and gs.meal_defense_bonus() == 3, "Kaldu Bara Puncak memberi Pancing 135%% & +3 DEF")
	_assert(CookingMenu.format_meal_effects(broth_spec, false).contains("Kebal Beku"), "CookingMenu menampilkan label Kebal Beku")

	# 6. Lampu Toples Bara di Rumah Arka (tanpa mengubah HomesteadDatabase.UPGRADES == 4)
	gs.reset()
	_assert(HomesteadDatabase.UPGRADES.size() == 4, "HomesteadDatabase.UPGRADES tetap tepat 4 entri")
	var home_ps: PackedScene = _load_res("res://maps/interiors/home.tscn") as PackedScene
	if home_ps != null:
		var home_node: Node2D = home_ps.instantiate() as Node2D
		root.add_child(home_node)
		WorldSecretsSpawner.attach_standalone_map(home_node, "res://maps/interiors/home.tscn")
		var hc: HomesteadController = home_node.get_node_or_null("YSorted/HomesteadController") as HomesteadController
		_assert(hc != null, "HomesteadController terpasang di home.tscn")
		if hc != null:
			var spot_unlit: Interactable = hc.get_node_or_null("HomeEmberLampSpot") as Interactable
			_assert(spot_unlit != null and hc.get_node_or_null("EmberJarLamp") == null, "Sebelum dirakit, HomeEmberLampSpot ada & lampu belum menyala")
			if spot_unlit != null:
				spot_unlit.interact(null)
			_assert(not bool(gs.flags.get("ember_lantern_crafted", false)), "Tanpa Inti Bara, lampu belum menyala")

			gs.add_item(&"ember_core", 1)
			spot_unlit = hc.get_node_or_null("HomeEmberLampSpot") as Interactable
			if spot_unlit != null:
				spot_unlit.interact(null)
			_assert(bool(gs.flags.get("ember_lantern_crafted", false)) and InventoryLogic.count_item(gs.inventory, &"ember_core") == 0,
				"Interaksi dengan 1 Inti Bara menyalakan Lampu Toples Bara & mengonsumsi bahan")
			_assert(hc.get_node_or_null("EmberJarLamp") != null, "Sprite EmberJarLamp muncul di meja Rumah Arka")

			gs.stamina = 100.0
			var spot_lit: Interactable = hc.get_node_or_null("HomeEmberLampSpot") as Interactable
			if spot_lit != null:
				spot_lit.interact(null)
			_assert(is_equal_approx(gs.stamina, 125.0), "Menghangatkan tangan di Lampu Bara memulihkan +25 Stamina")
		root.remove_child(home_node)
		home_node.free()

	# 7. Barter Kafilah Jalan Raya & Gerbang Kota
	gs.reset()
	gs.add_item(&"jelly", 2)
	gs.add_item(&"ore", 1)
	var g0: int = gs.gold
	var tr_rd: Dictionary = CaravanTradeDatabase.execute_trade(gs, &"barter_rd_ember_extract")
	_assert(bool(tr_rd.get("ok", false)) and InventoryLogic.count_item(gs.inventory, &"ember_gel") == 1 and gs.gold == g0 + 12,
		"Barter Jalan Raya menukar 2 Jeli + 1 Bijih menjadi 1 Gel Bara + 12G")
	gs.add_item(&"ember_gel", 1)
	var hp_cnt0: int = InventoryLogic.count_item(gs.inventory, &"hi_potion")
	var tr_city: Dictionary = CaravanTradeDatabase.execute_trade(gs, &"barter_city_ember_bounty")
	_assert(bool(tr_city.get("ok", false)) and InventoryLogic.count_item(gs.inventory, &"hi_potion") == hp_cnt0 + 1,
		"Barter Kota Lumina menukar 2 Gel Bara menjadi 1 Ramuan Besar + 20G")

	gs.reset()
	print_rich("[b]Ember Slime Loot & Systems Test: %d passed, %d failed[/b]" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
	return true

extends SceneTree
## Suite pengujian otomatis headless untuk Kedalaman Progresi Tempur & Perlengkapan:
## 1) Resep baru (antidote, iron_spear, battle_axe, 4 Jimat) & Upgrade Tempa Senjata/Zirah (+1 s/d +3)
## 2) Slot Jimat (CharmDatabase, auto-unlock bos, Toko, InventoryMenu, bonus pasif nyata)
## 3) Efek Status Tempur pada Pemain (Racun, Beku, Terbakar), Ramuan Penawar, & indikator HUD
## 4) Efek Status Tempur pada Musuh (EnemyBase DoT/slow), serangan bos, & sihir pemain (fire/nova/venom/heal)
## 5) Persistensi Save v4 & migrasi v3->v4 untuk upgrade tempa & jimat

var _passed: int = 0
var _failed: int = 0
var _sections: int = 0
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
		print_rich("[color=red]COMBAT_PROG FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await _test_recipes_and_forge_upgrades()
	await _test_charms_shops_and_inventory_ui()
	await _test_player_status_effects_antidote_and_hud()
	await _test_enemy_status_effects_and_skills()
	await _test_save_v4_persistence_and_migration()

	print_rich("[b]Combat Progression & Status Test Summary: %d sections, %d passed, %d failed[/b]" % [_sections, _passed, _failed])
	_finished = true
	quit(0 if (_failed == 0 and _sections == 5) else 1)


# =========================================================================
# 1. RESEP BARU & UPGRADE TEMPA SENJATA/ZIRAH (+1 s/d +3)
# =========================================================================
func _test_recipes_and_forge_upgrades() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore siap untuk tes penempaan")
	if gs == null:
		return

	# Cek resep baru & lama tersedia
	for rid: StringName in [&"potion", &"antidote", &"iron_sword", &"iron_spear", &"battle_axe", &"wind_ring", &"swamp_amulet", &"lumina_talisman", &"frost_brooch"]:
		_assert(not CraftLogic.get_recipe(rid).is_empty(), "CraftLogic memiliki resep %s" % rid)

	gs.reset()
	gs.inventory = {"ore": 30, "tusk": 10, "pelt": 10, "shard": 10, "jelly": 10, "honey": 10}
	gs.gold = 500

	_assert(gs.craft_recipe(&"antidote") and InventoryLogic.count_item(gs.inventory, &"antidote") == 1, "Racik Ramuan Penawar berhasil")
	_assert(gs.craft_recipe(&"iron_spear") and gs.owned_weapons.has(&"iron_spear"), "Tempa Tombak Besi berhasil")
	_assert(gs.craft_recipe(&"battle_axe") and gs.owned_weapons.has(&"battle_axe"), "Tempa Kapak Perang berhasil")
	_assert(not gs.craft_recipe(&"iron_spear"), "Menempa ulang senjata yang sudah dimiliki ditolak")

	# Tes upgrade Crystal Sword (+0 -> +1 -> +2 -> +3 -> tolak +4)
	gs.add_item(&"crystal_sword", 1)
	gs.equip_weapon(&"crystal_sword")
	var atk0: int = gs.total_attack()
	var mag0: int = gs.total_magic()
	var crit0: float = gs.total_crit_bonus()
	_assert(gs.get_weapon_upgrade_level(&"crystal_sword") == 0, "Level awal crystal_sword = 0")

	_assert(gs.upgrade_weapon(&"crystal_sword"), "Upgrade crystal_sword ke +1 berhasil")
	_assert(gs.get_weapon_upgrade_level(&"crystal_sword") == 1, "Level crystal_sword = 1")
	_assert(gs.total_attack() == atk0 + 3, "ATK naik +3 di +1 (%d -> %d)" % [atk0, gs.total_attack()])
	_assert(gs.total_magic() == mag0 + 1, "MAG naik +1 pada senjata sihir di +1 (%d -> %d)" % [mag0, gs.total_magic()])
	_assert(is_equal_approx(gs.total_crit_bonus(), crit0 + 0.02), "Crit naik +2% di +1")

	_assert(gs.upgrade_weapon(&"crystal_sword"), "Upgrade crystal_sword ke +2 berhasil")
	_assert(gs.upgrade_weapon(&"crystal_sword"), "Upgrade crystal_sword ke +3 berhasil")
	_assert(gs.get_weapon_upgrade_level(&"crystal_sword") == 3, "Level crystal_sword = 3")
	_assert(gs.total_attack() == atk0 + 9 and gs.total_magic() == mag0 + 3, "Bonus +3 = +9 ATK & +3 MAG")
	_assert(not gs.upgrade_weapon(&"crystal_sword"), "Upgrade melebihi +3 ditolak")
	_assert(CraftLogic.format_name_with_level("Pedang Kristal", 3) == "Pedang Kristal +3", "Format nama +3 benar")

	# Tes upgrade Iron Chainmail (+0 -> +1 -> +2 -> +3 -> tolak +4)
	gs.add_item(&"iron_chainmail", 1)
	gs.equip_armor(&"iron_chainmail")
	var def0: int = gs.total_defense()
	var hp0: int = gs.total_max_hp()
	_assert(gs.upgrade_armor(&"iron_chainmail"), "Upgrade iron_chainmail ke +1 berhasil")
	_assert(gs.total_defense() == def0 + 2 and gs.total_max_hp() == hp0 + 10, "Zirah +1 memberi +2 DEF & +10 Max HP")
	_assert(gs.upgrade_armor(&"iron_chainmail") and gs.upgrade_armor(&"iron_chainmail"), "Upgrade zirah ke +2 dan +3 berhasil")
	_assert(gs.total_defense() == def0 + 6 and gs.total_max_hp() == hp0 + 30, "Zirah +3 memberi +6 DEF & +30 Max HP")
	_assert(not gs.upgrade_armor(&"iron_chainmail"), "Upgrade zirah melebihi +3 ditolak")

	# Tolak saat emas kurang
	gs.gold = 10
	_assert(not gs.upgrade_weapon(&"iron_spear"), "Upgrade ditolak saat emas kurang")

	# Cek JournalMenu tab craft merender bagian Tempa Senjata & Zirah
	var j_ps: PackedScene = ResourceLoader.load("res://ui/journal_menu.tscn") as PackedScene
	_assert(j_ps != null, "journal_menu.tscn termuat")
	if j_ps != null:
		var jm: JournalMenu = j_ps.instantiate() as JournalMenu
		root.add_child(jm)
		await process_frame
		jm.call("_switch_tab", "craft")
		var found_forge_hdr: bool = false
		for ch: Node in jm.list_box.get_children():
			if ch is Label and (ch as Label).text.contains("Tempa Senjata"):
				found_forge_hdr = true
				break
		_assert(found_forge_hdr, "JournalMenu tab Kerajinan menampilkan bagian Tempa Senjata & Zirah")
		jm.queue_free()
		await process_frame

	_sections += 1


# =========================================================================
# 2. SLOT JIMAT, AUTO-UNLOCK BOS, TOKO, & UI TAS
# =========================================================================
func _test_charms_shops_and_inventory_ui() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "Autoload siap untuk tes Jimat")
	if gs == null or EventsBus.ref == null:
		return

	_assert(CharmDatabase.CHARMS.size() == 6, "CharmDatabase memiliki 6 Jimat")
	for ch: Dictionary in CharmDatabase.CHARMS:
		var cid: StringName = ch["id"] as StringName
		_assert(ItemDatabase.entry_kind(cid) == "charm", "ItemDatabase mengenali %s sebagai charm" % cid)
		_assert(ItemDatabase.buy_price(cid) > 0, "Jimat %s memiliki harga beli > 0" % cid)
		_assert(not CharmDatabase.summary_text(cid).is_empty(), "Jimat %s memiliki ringkasan efek" % cid)

	gs.reset()
	gs.gold = 300

	# Auto-unlock Jimat hadiah bos lewat set_flag
	gs.set_flag(&"boss_slaver_captain", true)
	_assert(gs.owned_charms.has(&"garrison_crest"), "Mengalahkan Kapten Pemburu otomatis memberi Lencana Garnisun")
	gs.set_flag(&"boss_golemk", true)
	_assert(gs.owned_charms.has(&"lumina_talisman"), "Mengalahkan Golem Purba otomatis memberi Jimat Kristal Lumina")
	gs.set_flag(&"boss_witch", true)
	_assert(gs.owned_charms.has(&"swamp_amulet"), "Mengalahkan Morgath otomatis memberi Kalung Penangkal Rawa")
	gs.set_flag(&"boss_kryos", true)
	_assert(gs.owned_charms.has(&"frost_brooch"), "Menenangkan Kryos otomatis memberi Bros Embun Abadi")

	# Tes Toko otomatis menyediakan antidote & jimat kontekstual
	var shop_ps: PackedScene = ResourceLoader.load("res://ui/shop_menu.tscn") as PackedScene
	_assert(shop_ps != null, "shop_menu.tscn termuat")
	if shop_ps != null:
		var sm: ShopMenu = shop_ps.instantiate() as ShopMenu
		root.add_child(sm)
		await process_frame
		var village_stock: Array[StringName] = [&"potion", &"ether"]
		EventsBus.ref.shop_requested.emit(&"village_shop", "ui_shop_village", village_stock)
		_assert(sm._shop_items.has(&"antidote") and sm._shop_items.has(&"mila_ribbon"), "Toko Desa menyediakan Ramuan Penawar & Pita Merah Mila")
		sm.call("_close")

		var city_stock: Array[StringName] = [&"potion", &"hi_potion"]
		EventsBus.ref.shop_requested.emit(&"city_shop", "ui_shop_city", city_stock)
		_assert(sm._shop_items.has(&"wind_ring") and sm._shop_items.has(&"swamp_amulet"), "Toko Kota menyediakan Cincin Angin & Kalung Penangkal Rawa")
		sm.call("_close")
		sm.queue_free()
		await process_frame

	# Beli Pita Merah Mila & Cincin Angin, tolak beli duplikat
	_assert(gs.buy_entry(&"mila_ribbon") and gs.owned_charms.has(&"mila_ribbon"), "Membeli Pita Merah Mila berhasil")
	_assert(not gs.buy_entry(&"mila_ribbon"), "Membeli duplikat Jimat ditolak")
	_assert(gs.buy_entry(&"wind_ring") and gs.owned_charms.has(&"wind_ring"), "Membeli Cincin Angin berhasil")

	# Uji bonus pasif setiap Jimat saat dipasang
	var base_hp: int = gs.total_max_hp()
	var base_mp: int = gs.total_max_mp()
	var base_atk: int = gs.total_attack()
	var base_def: int = gs.total_defense()
	var base_mag: int = gs.total_magic()

	_assert(gs.equip_charm(&"mila_ribbon"), "Memasang Pita Merah Mila berhasil")
	_assert(gs.total_max_hp() == base_hp + 15 and gs.total_defense() == base_def + 1, "Pita Merah Mila memberi +15 HP & +1 DEF")
	_assert(is_equal_approx(gs.charm_stamina_regen_mult(), 1.25), "Pita Merah Mila memberi +25% regen stamina")

	_assert(gs.equip_charm(&"wind_ring"), "Memasang Cincin Angin berhasil")
	_assert(is_equal_approx(gs.charm_speed_mult(), 1.12), "Cincin Angin memberi +12% kecepatan gerak")

	_assert(gs.equip_charm(&"lumina_talisman"), "Memasang Jimat Kristal Lumina berhasil")
	_assert(gs.total_magic() == base_mag + 4 and gs.total_max_mp() == base_mp + 12 and gs.charm_mp_discount() == 1, "Jimat Kristal Lumina memberi +4 MAG, +12 MP, -1 biaya MP")

	_assert(gs.equip_charm(&"garrison_crest"), "Memasang Lencana Garnisun berhasil")
	_assert(gs.total_attack() == base_atk + 2 and gs.total_defense() == base_def + 3 and is_equal_approx(gs.charm_status_duration_mult(), 0.70), "Lencana Garnisun memberi +2 ATK, +3 DEF, -30% durasi status")

	_assert(gs.equip_charm(&""), "Melepas Jimat mengembalikan stat ke dasar")
	_assert(gs.total_max_hp() == base_hp and gs.total_attack() == base_atk and gs.total_defense() == base_def, "Stat kembali utuh setelah Jimat dilepas")

	# Uji UI InventoryMenu: tab ke-4 Jimat, ringkasan Jimat, & label tempa +N
	var inv_ps: PackedScene = ResourceLoader.load("res://ui/inventory_menu.tscn") as PackedScene
	_assert(inv_ps != null, "inventory_menu.tscn termuat")
	if inv_ps != null:
		gs.add_item(&"iron_sword", 1)
		gs.equip_weapon(&"iron_sword")
		gs.weapon_upgrades["iron_sword"] = 2
		var im: InventoryMenu = inv_ps.instantiate() as InventoryMenu
		root.add_child(im)
		await process_frame
		im.call("_open")
		_assert(im._tab_charms != null and im._charm_name_lbl != null, "InventoryMenu membangun tab Jimat & ringkasan Jimat")
		_assert(im.weapon_name.text.contains("+2"), "InventoryMenu menampilkan level tempa senjata (+2): %s" % im.weapon_name.text)
		im.call("_switch_tab", "charms")
		_assert(im._entries.size() == gs.owned_charms.size(), "Tab Jimat menampilkan seluruh jimat yang dimiliki (%d)" % im._entries.size())
		im.call("_on_action")
		_assert(gs.equipped_charm_id != &"", "Tombol aksi tab Jimat memasang Jimat yang dipilih")
		_assert(im._charm_name_lbl.text.contains(ItemDatabase.display_name(gs.equipped_charm_id)), "Label ringkasan Jimat terpasang diperbarui")
		im.call("_close")
		im.queue_free()
		await process_frame

	_sections += 1


# =========================================================================
# 3. EFEK STATUS PEMAIN (RACUN, BEKU, TERBAKAR), PENAWAR, & HUD
# =========================================================================
func _test_player_status_effects_antidote_and_hud() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "Autoload siap untuk tes status pemain")
	if gs == null or EventsBus.ref == null:
		return

	gs.reset()
	gs.hp = gs.total_max_hp()

	# Tes Racun (DoT -4 HP tiap 1.5s, berhenti di 1 HP)
	_assert(gs.apply_status(&"poison", 4.0) and gs.has_status(&"poison"), "Pemain terkena status Racun")
	var hp_pre: int = gs.hp
	var t_pois: Array[Dictionary] = gs.tick_statuses(1.6)
	_assert(t_pois.size() == 1 and gs.hp == hp_pre - 4, "Tick Racun mengurangi 4 HP (%d -> %d)" % [hp_pre, gs.hp])
	gs.hp = 2
	gs.tick_statuses(1.6)
	_assert(gs.hp == 1, "DoT Racun pada pemain tidak menurunkan HP di bawah 1")
	gs.tick_statuses(2.0)
	_assert(not gs.has_status(&"poison"), "Status Racun berakhir otomatis saat durasi habis")

	# Tes Terbakar (DoT -5 HP tiap 1.2s)
	gs.hp = gs.total_max_hp()
	_assert(gs.apply_status(&"burn", 3.0) and gs.has_status(&"burn"), "Pemain terkena status Terbakar")
	var hp_b0: int = gs.hp
	gs.tick_statuses(1.3)
	_assert(gs.hp == hp_b0 - 5, "Tick Terbakar mengurangi 5 HP (%d -> %d)" % [hp_b0, gs.hp])

	# Tes Beku (-35% kecepatan)
	_assert(gs.apply_status(&"freeze", 4.0) and gs.has_status(&"freeze"), "Pemain terkena status Beku")
	_assert(is_equal_approx(gs.status_speed_mult(), 0.65), "Status Beku memperlambat gerak menjadi 0.65x")

	# Tes Ramuan Penawar dapat dipakai walau HP penuh bila ada status, & tolak bila sehat sepenuhnya
	gs.hp = gs.total_max_hp()
	gs.add_item(&"antidote", 2)
	_assert(gs.use_item(&"antidote"), "Ramuan Penawar dapat diminum saat HP penuh untuk menyembuhkan status")
	_assert(not gs.has_any_status(), "Ramuan Penawar membersihkan semua status negatif")
	_assert(is_equal_approx(gs.status_speed_mult(), 1.0), "Kecepatan kembali normal 1.0x setelah sembuh")
	_assert(not gs.use_item(&"antidote"), "Ramuan Penawar ditolak bila HP penuh dan tanpa status negatif")

	# Tes Kekebalan Jimat: Kalung Penangkal Rawa kebal Racun, Bros Embun Abadi kebal Beku & Bakar
	gs.grant_charm(&"swamp_amulet")
	gs.equip_charm(&"swamp_amulet")
	_assert(not gs.apply_status(&"poison", 5.0) and not gs.has_status(&"poison"), "Kalung Penangkal Rawa menolak Racun")

	gs.grant_charm(&"frost_brooch")
	gs.apply_status(&"freeze", 5.0)
	_assert(gs.has_status(&"freeze"), "Pemain terkena Beku sebelum memakai Bros Embun Abadi")
	gs.equip_charm(&"frost_brooch")
	_assert(not gs.has_status(&"freeze"), "Memasang Bros Embun Abadi langsung membersihkan Beku aktif")
	_assert(not gs.apply_status(&"freeze", 5.0) and not gs.apply_status(&"burn", 5.0), "Bros Embun Abadi kebal terhadap Beku & Terbakar")
	gs.equip_charm(&"")

	# Tes istirahat (refill_flask) membersihkan status
	gs.apply_status(&"poison", 5.0)
	gs.refill_flask()
	_assert(not gs.has_any_status(), "Istirahat / refill_flask membersihkan status negatif")

	# Tes indikator HUD StatusEffectPlank
	var hud_ps: PackedScene = ResourceLoader.load("res://ui/hud.tscn") as PackedScene
	_assert(hud_ps != null, "hud.tscn termuat untuk tes pill status")
	if hud_ps != null:
		var hud: HudOverlay = hud_ps.instantiate() as HudOverlay
		root.add_child(hud)
		await process_frame
		var splank: PanelContainer = hud.find_child("StatusEffectPlank", true, false) as PanelContainer
		var slbl: Label = hud.find_child("StatusEffectLabel", true, false) as Label
		_assert(splank != null and slbl != null and not splank.visible, "HUD memiliki StatusEffectPlank yang tersembunyi saat sehat")
		gs.apply_status(&"poison", 5.0)
		gs.apply_status(&"freeze", 4.0)
		_assert(splank.visible and slbl.text.contains("RACUN") and slbl.text.contains("BEKU"), "HUD menampilkan RACUN & BEKU saat aktif: %s" % slbl.text)
		gs.clear_all_statuses()
		_assert(not splank.visible, "HUD menyembunyikan StatusEffectPlank saat status dibersihkan")
		hud.queue_free()
		await process_frame

	_sections += 1


# =========================================================================
# 4. EFEK STATUS PADA MUSUH, SERANGAN BOS, & SIHIR PEMAIN
# =========================================================================
func _test_enemy_status_effects_and_skills() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore siap untuk tes musuh & sihir")
	if gs == null:
		return

	_assert(StatusEffects.enemy_attack_status(&"witch").get("id", &"") == &"poison", "Serangan Morgath bermuatan Racun")
	_assert(StatusEffects.enemy_attack_status(&"kryos").get("id", &"") == &"freeze", "Serangan Kryos bermuatan Beku")
	_assert(StatusEffects.enemy_attack_status(&"salam").get("id", &"") == &"burn", "Serangan Salamander bermuatan Terbakar")
	_assert(StatusEffects.enemy_attack_status(&"boar", &"ice_shard").get("id", &"") == &"freeze", "Proyektil ice_shard bermuatan Beku")

	gs.reset()
	var arena_host: Node2D = Node2D.new()
	root.add_child(arena_host)

	var enemy_ps: PackedScene = ResourceLoader.load("res://systems/enemies/enemy_base.tscn") as PackedScene
	var witch_res: EnemyData = ResourceLoader.load("res://data/enemies/witch.tres") as EnemyData
	var boar_res: EnemyData = ResourceLoader.load("res://data/enemies/boar.tres") as EnemyData
	_assert(enemy_ps != null and witch_res != null and boar_res != null, "Aset EnemyBase & EnemyData termuat")
	if enemy_ps != null and witch_res != null and boar_res != null:
		# Cek hitbox musuh beracun (witch)
		var en_w: EnemyBase = enemy_ps.instantiate() as EnemyBase
		var w_dup: EnemyData = witch_res.duplicate() as EnemyData
		w_dup.is_boss = false
		w_dup.boss_flag = &""
		en_w.data = w_dup
		en_w.position = Vector2(200.0, 200.0)
		arena_host.add_child(en_w)
		await process_frame
		en_w.set_attack_hitbox(true)
		_assert(en_w.hitbox.status_effect == &"poison", "Hitbox Morgath menyematkan status poison")
		en_w.set_attack_hitbox(false)

		# Cek efek Beku melambatkan musuh & Terbakar DoT mengurangi HP
		var en_b: EnemyBase = enemy_ps.instantiate() as EnemyBase
		en_b.data = boar_res.duplicate() as EnemyData
		en_b.position = Vector2(120.0, 120.0)
		arena_host.add_child(en_b)
		await process_frame
		var spd_norm: float = en_b.effective_speed()
		_assert(en_b.apply_status(&"freeze", 4.0) and en_b.has_status(&"freeze"), "Musuh menerima status Beku")
		_assert(is_equal_approx(en_b.effective_speed(), spd_norm * 0.65), "Musuh Beku melambat 35%% (%.1f -> %.1f)" % [spd_norm, en_b.effective_speed()])

		var hp_e0: int = en_b.hp
		_assert(en_b.apply_status(&"burn", 4.5), "Musuh menerima status Terbakar")
		en_b.tick_statuses(2.5)
		_assert(en_b.hp == hp_e0 - 12, "DoT Terbakar mengurangi 12 HP dalam 2.5 detik (%d -> %d)" % [hp_e0, en_b.hp])

		# Cek jurus pemain: fire (proyektil burn), nova (freeze AoE), venom (poison AoE), heal (bersihkan status) & diskon MP Jimat
		var player_ps: PackedScene = ResourceLoader.load("res://systems/player/player.tscn") as PackedScene
		_assert(player_ps != null, "player.tscn termuat")
		if player_ps != null:
			var pl: Player = player_ps.instantiate() as Player
			pl.position = Vector2(100.0, 120.0)
			arena_host.add_child(pl)
			await process_frame

			gs.learned_skills = [&"fire", &"nova", &"venom", &"heal"]
			gs.grant_charm(&"lumina_talisman")
			gs.equip_charm(&"lumina_talisman")
			gs.mp = gs.total_max_mp()
			var mp_before_fire: int = gs.mp
			gs.active_skill_id = &"fire"
			_assert(pl.try_cast_skill(), "Pemain meluncurkan Bola Api")
			var base_fire_cost: int = int(SkillDatabase.get_skill(&"fire")["mp_cost"])
			_assert(gs.mp == mp_before_fire - maxi(3, base_fire_cost - 1), "Jimat Kristal Lumina mendiskon MP Bola Api sebesar 1")
			var found_burn_proj: bool = false
			for ch_p: Node in arena_host.get_children():
				if ch_p is Projectile and (ch_p as Projectile).status_effect == &"burn":
					found_burn_proj = true
					ch_p.queue_free()
			_assert(found_burn_proj, "Proyektil Bola Api membawa status burn")

			# Jurus venom menerapkan poison pada musuh dekat (en_b @ 120,120 jarak 20 px)
			pl.fireball_cooldown = 0.0
			en_b.active_statuses.clear()
			gs.active_skill_id = &"venom"
			gs.mp = gs.total_max_mp()
			_assert(pl.try_cast_skill(), "Pemain meluncurkan Awan Racun")
			_assert(en_b.has_status(&"poison"), "Awan Racun menerapkan status poison ke musuh sekitar")

			# Jurus nova menerapkan freeze pada musuh dekat
			pl.fireball_cooldown = 0.0
			en_b.active_statuses.clear()
			gs.active_skill_id = &"nova"
			gs.mp = gs.total_max_mp()
			_assert(pl.try_cast_skill(), "Pemain meluncurkan Ledakan Es")
			_assert(en_b.has_status(&"freeze"), "Ledakan Es menerapkan status freeze ke musuh sekitar")

			# Jurus heal membersihkan status negatif pemain
			pl.fireball_cooldown = 0.0
			gs.equip_charm(&"")
			gs.apply_status(&"poison", 5.0)
			gs.active_skill_id = &"heal"
			gs.mp = gs.total_max_mp()
			_assert(pl.try_cast_skill() and not gs.has_any_status(), "Jurus Cahaya Penyembuh membersihkan status negatif pemain")

			# DoT Racun dapat menumbangkan musuh ber-HP rendah
			en_b.hp = 4
			en_b.apply_status(&"poison", 6.0)
			en_b.tick_statuses(1.8)
			_assert(en_b.hp == 0 and en_b.state_machine.is_in(&"Dead"), "DoT Racun menumbangkan musuh hingga Dead")

	arena_host.queue_free()
	await process_frame
	_sections += 1


# =========================================================================
# 5. PERSISTENSI SAVE V4 & MIGRASI V3 -> V4
# =========================================================================
func _test_save_v4_persistence_and_migration() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sm: SaveManager = SaveService.ref
	_assert(gs != null and sm != null, "GameStateStore & SaveService siap untuk tes persistensi")
	if gs == null or sm == null:
		return

	gs.reset()
	gs.add_item(&"crystal_sword", 1)
	gs.equip_weapon(&"crystal_sword")
	gs.weapon_upgrades["crystal_sword"] = 3
	gs.add_item(&"stone_armor", 1)
	gs.equip_armor(&"stone_armor")
	gs.armor_upgrades["stone_armor"] = 2
	gs.grant_charm(&"lumina_talisman")
	gs.grant_charm(&"swamp_amulet")
	gs.equip_charm(&"lumina_talisman")
	gs.add_item(&"antidote", 3)
	gs.apply_status(&"poison", 5.0)

	var exp_atk: int = gs.total_attack()
	var exp_def: int = gs.total_defense()
	var exp_mag: int = gs.total_magic()
	var exp_hp: int = gs.total_max_hp()
	var saved: Dictionary = gs.to_dict()

	gs.reset()
	gs.from_dict(saved)
	_assert(gs.get_weapon_upgrade_level(&"crystal_sword") == 3, "Save v4 memulihkan weapon_upgrades crystal_sword = +3")
	_assert(gs.get_armor_upgrade_level(&"stone_armor") == 2, "Save v4 memulihkan armor_upgrades stone_armor = +2")
	_assert(gs.equipped_charm_id == &"lumina_talisman", "Save v4 memulihkan equipped_charm_id = lumina_talisman")
	_assert(gs.owned_charms.has(&"lumina_talisman") and gs.owned_charms.has(&"swamp_amulet"), "Save v4 memulihkan owned_charms")
	_assert(InventoryLogic.count_item(gs.inventory, &"antidote") == 3, "Save v4 memulihkan jumlah Ramuan Penawar")
	_assert(not gs.has_any_status(), "Status sementara dibersihkan saat memuat save")
	_assert(gs.total_attack() == exp_atk and gs.total_defense() == exp_def and gs.total_magic() == exp_mag and gs.total_max_hp() == exp_hp,
		"Total stat (ATK/DEF/MAG/HP) identik setelah roundtrip save/load")

	var legacy_v3: Dictionary = {"version": 3, "state": {"hp": 100, "flags": {}}}
	var migrated: Dictionary = sm.migrate(legacy_v3)
	var mst: Dictionary = migrated.get("state", {}) as Dictionary
	_assert(mst.has("equipped_charm_id") and mst.has("owned_charms") and mst.has("weapon_upgrades") and mst.has("armor_upgrades"),
		"Migrasi v3->v4 mengisi seluruh field baru upgrade & jimat")

	_sections += 1

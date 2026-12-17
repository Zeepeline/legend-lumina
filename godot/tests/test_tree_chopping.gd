extends SceneTree
## Suite pengujian otomatis E2E untuk fitur Tebang Pohon dengan Kapak:
## 1) Katalog senjata/item (wood_axe, wood), resep tempa, toko Pak Besi, ekonomi, & SFX
## 2) Validasi aset piksel ART_BIBLE (ic_wpn_wood_axe, ic_item_wood, tree_stump_sheet)
## 3) Aturan pohon dapat-ditebang vs dilindungi (BorderTree/VoidBorderTree/giant/deco/export)
## 4) Gating senjata via Hitbox/Hurtbox nyata, Projectile bypass, & hasil panen per varian
## 5) Transformasi tunggul, kolisi terbuka, persistensi Save v4, & regrowth aman jarak pemain
## 6) Lifecycle & 0 kebocoran sinyal

const TREE_SCENE: PackedScene = preload("res://systems/world/sprout_tree.tscn")
const VILLAGE_SCENE: PackedScene = preload("res://maps/village.tscn")
const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")
const PROJ_SCENE: PackedScene = preload("res://systems/combat/projectile.tscn")

var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	create_timer(90.0, true, false, true).timeout.connect(func() -> void:
		print_rich("[color=red]FAIL: watchdog timeout pada test_tree_chopping.gd[/color]")
		quit(1)
	)
	_run_suite.call_deferred()


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _run_suite() -> void:
	TranslationServer.set_locale("id")
	var eb: EventsBus = EventsBus.ref
	var gs: GameStateStore = GameStateStore.ref
	_check(eb != null and gs != null, "Autoload EventsBus.ref & GameStateStore.ref tersedia")
	if eb == null or gs == null:
		quit(1)
		return

	var base_vq_conns: int = eb.visual_quality_changed.get_connections().size()
	var base_trees_cnt: int = SproutTree._sway_driver._trees.size() if (SproutTree._sway_driver != null and is_instance_valid(SproutTree._sway_driver)) else 0

	_test_catalog_economy_shop_and_sfx(gs)
	_test_pixel_assets()
	await _test_protected_vs_choppable_trees()
	await _test_chopping_gameplay_persistence_and_regrowth(gs)

	await process_frame
	var end_vq_conns: int = eb.visual_quality_changed.get_connections().size()
	var end_trees_cnt: int = SproutTree._sway_driver._trees.size() if (SproutTree._sway_driver != null and is_instance_valid(SproutTree._sway_driver)) else 0
	_check(end_vq_conns == base_vq_conns, "0 kebocoran koneksi visual_quality_changed (%d vs %d)" % [end_vq_conns, base_vq_conns])
	_check(end_trees_cnt == base_trees_cnt, "0 pohon uji tertinggal di SproutTree._sway_driver (%d vs %d)" % [end_trees_cnt, base_trees_cnt])

	print_rich("[b]=== test_tree_chopping: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_catalog_economy_shop_and_sfx(gs: GameStateStore) -> void:
	gs.reset()
	var axe: WeaponData = ItemDatabase.get_weapon(&"wood_axe")
	_check(axe != null and axe.id == &"wood_axe" and axe.weapon_type == "axe", "wood_axe valid & bertipe 'axe'")
	_check(axe.price == 35 and axe.sell_price == 15, "Harga wood_axe = 35G / jual 15G (terjangkau modal awal 40G)")
	_check(maxi(1, roundi(float(axe.price) * 0.85)) > axe.sell_price and maxi(5, roundi(float(axe.price) * 0.72)) > axe.sell_price,
		"wood_axe lolos anti-arbitrase Hari Pasar & Lelang")
	_check(ItemDatabase.display_name(&"wood_axe") == "Kapak Tebang", "Lokalisasi wood_axe == 'Kapak Tebang'")

	var wood: ItemData = ItemDatabase.get_item(&"wood")
	_check(wood != null and wood.id == &"wood" and wood.category == "material", "Item 'wood' valid & berkategori material")
	_check(wood.price == 14 and wood.sell_price == 6, "Harga wood = 14G / jual 6G")
	_check(maxi(1, roundi(float(wood.price) * 0.85)) > wood.sell_price and maxi(5, roundi(float(wood.price) * 0.72)) > wood.sell_price,
		"wood lolos anti-arbitrase Hari Pasar & Lelang")
	_check(ItemDatabase.display_name(&"wood") == "Kayu", "Lokalisasi wood == 'Kayu'")

	var rec: Dictionary = CraftLogic.get_recipe(&"wood_axe")
	_check(not rec.is_empty() and (rec.get("ingredients", {}) as Dictionary).get("ore", 0) == 2, "Resep tempa wood_axe tersedia (2 ore)")
	gs.add_item(&"ore", 2)
	_check(gs.craft_recipe(&"wood_axe") and gs.owned_weapons.has(&"wood_axe"), "Tempa wood_axe berhasil")

	var v_root: Node2D = VILLAGE_SCENE.instantiate() as Node2D
	var pak_besi: Node = v_root.get_node_or_null("YSorted/PakBesi")
	_check(pak_besi != null, "PakBesi ada di village.tscn")
	if pak_besi != null:
		var shop_ids: Variant = pak_besi.get("shop_item_ids")
		_check(shop_ids is Array and (shop_ids as Array).has(&"wood_axe"), "PakBesi menjual wood_axe di village.tscn")
	v_root.free()

	_check(AudioService.ref != null and AudioService.ref._sfx_bank.has(&"tree_chop") and AudioService.ref._sfx_bank.has(&"tree_fall"),
		"AudioService.ref mendaftarkan SFX tree_chop & tree_fall")


func _test_pixel_assets() -> void:
	var icon_expectations: Array[Array] = [
		["res://assets/art/ui/ic_wpn_wood_axe.png", Vector2i(24, 24)],
		["res://assets/art/ui/ic_item_wood.png", Vector2i(14, 14)],
	]
	for spec: Array in icon_expectations:
		var icon_path: String = String(spec[0])
		var expect_sz: Vector2i = spec[1] as Vector2i
		var tex: Texture2D = ResourceLoader.load(icon_path) as Texture2D
		_check(tex != null and Vector2i(tex.get_size()) == expect_sz, "%s berukuran %dx%d" % [icon_path, expect_sz.x, expect_sz.y])
		if tex != null:
			var img: Image = tex.get_image()
			var blk: int = 0
			var semi: int = 0
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x, y)
					if c.a > 0.01 and c.a < 0.99:
						semi += 1
					if c.a > 0.5 and c.r < 0.05 and c.g < 0.05 and c.b < 0.05:
						blk += 1
			_check(blk == 0 and semi == 0, "%s lolos ART_BIBLE (blk=%d, semi=%d)" % [icon_path, blk, semi])

	var stump_tex: Texture2D = ResourceLoader.load("res://assets/art/nature/tree_stump_sheet.png") as Texture2D
	_check(stump_tex != null and Vector2i(stump_tex.get_size()) == Vector2i(192, 48), "tree_stump_sheet.png berukuran 192x48 (6 bioma x 2)")


func _test_protected_vs_choppable_trees() -> void:
	var stage: Node2D = Node2D.new()
	stage.name = "TestProtectedStage"
	stage.set_meta("region_id", "test_prot")
	root.add_child(stage)

	for cname: String in ["Tree_0", "NatTree_12", "SwampRedesign_3"]:
		var t: SproutTree = TREE_SCENE.instantiate() as SproutTree
		t.name = cname
		t.variant = "big"
		stage.add_child(t)
		var hb: Hurtbox = t.get_node_or_null("ChopHurtbox") as Hurtbox
		_check(t.is_choppable() and hb != null and hb.collision_layer == 4 and hb.collision_mask == 16,
			"Pohon '%s' dapat ditebang & memiliki ChopHurtbox (layer 4, mask 16)" % cname)

	var prot_specs: Array[Dictionary] = [
		{"name": "BorderTree_0", "variant": "big", "choppable": true},
		{"name": "VoidBorderTree_2", "variant": "big", "choppable": true},
		{"name": "RingTree_4", "variant": "big", "choppable": true},
		{"name": "DwChokeTree_1", "variant": "tall_dark", "choppable": true},
		{"name": "AcadTree_7", "variant": "sakura_tall", "choppable": true},
		{"name": "GateDecoTree_1", "variant": "big", "choppable": true},
		{"name": "PasarDecoTree_5", "variant": "big", "choppable": true},
		{"name": "PermDecoTree_3", "variant": "big", "choppable": true},
		{"name": "BawahMedTree_2", "variant": "big", "choppable": true},
		{"name": "NatTree_Giant", "variant": "giant", "choppable": true},
		{"name": "Tree_DisabledFlag", "variant": "big", "choppable": false},
	]
	for spec: Dictionary in prot_specs:
		var pt: SproutTree = TREE_SCENE.instantiate() as SproutTree
		pt.name = str(spec["name"])
		pt.variant = str(spec["variant"])
		pt.choppable = bool(spec["choppable"])
		stage.add_child(pt)
		var phb: Node = pt.get_node_or_null("ChopHurtbox")
		_check(not pt.is_choppable() and phb == null, "Pohon dilindungi '%s' menolak penebangan & 0 ChopHurtbox" % pt.name)

	root.remove_child(stage)
	stage.free()


func _pick_logs(tree_node: SproutTree) -> void:
	_check(tree_node._log_pile != null and is_instance_valid(tree_node._log_pile), "%s menjatuhkan kayu" % tree_node.name)
	tree_node._log_pile.interact(null)


func _hit_tree_via_hurtbox(tree: SproutTree, hb: Hitbox) -> void:
	var chop_hb: Hurtbox = tree.get_node_or_null("ChopHurtbox") as Hurtbox
	_check(chop_hb != null, "%s punya ChopHurtbox untuk simulasi hantaman" % tree.name)
	if chop_hb == null:
		return
	hb.reset_swing()
	chop_hb._on_area_entered(hb)


func _test_chopping_gameplay_persistence_and_regrowth(gs: GameStateStore) -> void:
	gs.reset()
	var stage: Node2D = Node2D.new()
	stage.name = "TestChopWorld"
	stage.set_meta("region_id", "test_village")
	root.add_child(stage)

	var player: Player = PLAYER_SCENE.instantiate() as Player
	player.position = Vector2(80.0, 120.0)
	stage.add_child(player)

	var t_young: SproutTree = TREE_SCENE.instantiate() as SproutTree
	t_young.name = "NatTree_Young"
	t_young.variant = "big"
	t_young.young = true
	t_young.position = Vector2(104.0, 120.0)
	stage.add_child(t_young)

	var t_adult: SproutTree = TREE_SCENE.instantiate() as SproutTree
	t_adult.name = "NatTree_Adult"
	t_adult.variant = "snow_tall"
	t_adult.young = false
	t_adult.position = Vector2(180.0, 120.0)
	stage.add_child(t_adult)

	var t_dark: SproutTree = TREE_SCENE.instantiate() as SproutTree
	t_dark.name = "NatTree_DarkHardwood"
	t_dark.variant = "tall_dark"
	t_dark.young = false
	t_dark.position = Vector2(260.0, 120.0)
	stage.add_child(t_dark)

	await process_frame

	# 1) Non-axe melee (pedang, tombak, tangan kosong) & Projectile TIDAK merusak pohon
	var test_hb: Hitbox = Hitbox.new()
	test_hb.source = player
	stage.add_child(test_hb)
	for non_axe: Array in [["sword", &"starter_sword"], ["spear", &"iron_spear"], ["unarmed", &""]]:
		test_hb.weapon_type = str(non_axe[0])
		test_hb.weapon_id = non_axe[1] as StringName
		_hit_tree_via_hurtbox(t_adult, test_hb)
		_check(t_adult.chop_hits_remaining() == 4 and not t_adult.is_felled(),
			"Senjata non-kapak (%s) tidak menebang pohon" % test_hb.weapon_type)

	var proj: Projectile = PROJ_SCENE.instantiate() as Projectile
	proj.source = player
	proj.weapon_type = "axe"
	stage.add_child(proj)
	_hit_tree_via_hurtbox(t_adult, proj)
	_check(t_adult.chop_hits_remaining() == 4 and not t_adult.is_felled(), "Projectile diabaikan oleh ChopHurtbox")
	proj.queue_free()

	# 2) Player melee_hitbox wiring saat wood_axe terpasang
	gs.owned_weapons = [&"wood_axe", &"battle_axe"]
	gs.equipped_weapon_id = &"wood_axe"
	player.activate_melee_hitbox(1)
	_check(player.melee_hitbox.weapon_type == "axe" and player.melee_hitbox.weapon_id == &"wood_axe",
		"activate_melee_hitbox menyetel weapon_type='axe' & weapon_id='wood_axe'")
	player.deactivate_melee_hitbox()
	player.activate_spin_hitbox()
	_check(player.melee_hitbox.weapon_type == "axe" and player.melee_hitbox.weapon_id == &"wood_axe",
		"activate_spin_hitbox menyetel weapon_type='axe' & weapon_id='wood_axe'")
	player.deactivate_melee_hitbox()

	# 3) wood_axe menumbangkan young dalam 2 hit (+1 Kayu, +3 EXP)
	test_hb.weapon_type = "axe"
	test_hb.weapon_id = &"wood_axe"
	test_hb.is_crit = false
	var exp_before: int = gs.exp
	_hit_tree_via_hurtbox(t_young, test_hb)
	_check(t_young.chop_hits_remaining() == 1 and not t_young.is_felled(), "Pohon muda butuh 2 hit dengan wood_axe (sisa 1)")
	_hit_tree_via_hurtbox(t_young, test_hb)
	_check(InventoryLogic.count_item(gs.inventory, &"wood") == 0, "Kayu jatuh ke tanah dulu, belum masuk tas")
	await process_frame
	_pick_logs(t_young)
	_check(t_young.is_felled() and InventoryLogic.count_item(gs.inventory, &"wood") == 1 and gs.exp - exp_before == 3,
		"Pohon muda tumbang -> +1 Kayu, +3 EXP")

	# 4) wood_axe menumbangkan adult (snow_tall) dalam 4 hit (+2 Kayu, +5 EXP)
	var exp_adult0: int = gs.exp
	for step: int in 3:
		_hit_tree_via_hurtbox(t_adult, test_hb)
		_check(not t_adult.is_felled() and t_adult.chop_hits_remaining() == 3 - step,
			"Pohon dewasa hit %d/4 -> sisa %d" % [step + 1, 3 - step])
	_hit_tree_via_hurtbox(t_adult, test_hb)
	await process_frame
	_pick_logs(t_adult)
	_check(t_adult.is_felled() and InventoryLogic.count_item(gs.inventory, &"wood") == 3 and gs.exp - exp_adult0 == 5,
		"Pohon dewasa tumbang pada hit ke-4 -> total +2 Kayu (total 3), +5 EXP")

	# Verifikasi tunggul, kolisi terbuka, & sway driver dilepas
	await process_frame
	var adult_spr: Sprite2D = t_adult.get_node("Sprite2D") as Sprite2D
	var adult_col: CollisionShape2D = t_adult.get_node("CollisionShape2D") as CollisionShape2D
	var adult_hb: Hurtbox = t_adult.get_node("ChopHurtbox") as Hurtbox
	_check(adult_spr.texture == SproutTree.STUMP_SHEET and adult_spr.frame == 4,
		"Tunggul snow_tall memakai frame kolom 4 baris 0 di STUMP_SHEET (got frame %d)" % adult_spr.frame)
	_check(t_adult.collision_layer == 0 and adult_col.disabled, "Kolisi batang dinonaktifkan saat menjadi tunggul")
	_check(adult_hb.is_invulnerable(), "ChopHurtbox menjadi kebal saat menjadi tunggul")
	_check(t_adult._sil_shadow != null and not t_adult._sil_shadow.visible, "SilhouetteShadow disembunyikan pada tunggul")
	_check(SproutTree._sway_driver == null or not SproutTree._sway_driver._trees.has(t_adult),
		"Tunggul dilepas dari _SwayDriver agar tidak bergoyang angin")

	# 5) battle_axe menumbangkan tall_dark dewasa dalam 2 hit (+3 Kayu, +6 EXP)
	test_hb.weapon_id = &"battle_axe"
	var exp_dark0: int = gs.exp
	_hit_tree_via_hurtbox(t_dark, test_hb)
	_check(t_dark.chop_hits_remaining() == 2 and not t_dark.is_felled(), "battle_axe mengurangi 2 HP per ayunan")
	_hit_tree_via_hurtbox(t_dark, test_hb)
	await process_frame
	_pick_logs(t_dark)
	_check(t_dark.is_felled() and InventoryLogic.count_item(gs.inventory, &"wood") == 6 and gs.exp - exp_dark0 == 6,
		"tall_dark dewasa tumbang dalam 2 ayunan battle_axe -> +3 Kayu (total 6), +6 EXP")
	_check(int(gs.flags.get("env_wood_chopped", 0)) == 3, "Statistik env_wood_chopped tercatat == 3")

	# 6) Save v4 roundtrip & restore saat scene pohon diinstansiasi ulang
	var cd_id: String = t_adult.get_chop_cooldown_id()
	_check(gs.get_world_cooldown_remaining(cd_id) > 0.0, "World cooldown pohon tumbang tersimpan di GameStateStore")
	var save_dict: Dictionary = gs.to_dict()
	gs.reset()
	gs.from_dict(save_dict)
	_check(gs.get_world_cooldown_remaining(cd_id) > 0.0, "Save v4 memulihkan world_cooldown pohon tumbang")
	_check(gs.owned_weapons.has(&"wood_axe") and InventoryLogic.count_item(gs.inventory, &"wood") == 6,
		"Save v4 memulihkan kepemilikan wood_axe & 6 Kayu")

	var t_adult_reload: SproutTree = TREE_SCENE.instantiate() as SproutTree
	t_adult_reload.name = "NatTree_Adult"
	t_adult_reload.variant = "snow_tall"
	t_adult_reload.young = false
	t_adult_reload.position = Vector2(180.0, 120.0)
	t_adult.queue_free()
	await process_frame
	stage.add_child(t_adult_reload)
	await process_frame
	_check(t_adult_reload.is_felled(), "Pohon diinstansiasi ulang otomatis memuat keadaan tunggul dari cooldown")

	# 7) Safe regrowth: tertahan jika pemain dekat (<24 px), tumbuh jika pemain menjauh
	gs.play_time_sec += 400.0
	player.global_position = t_adult_reload.global_position + Vector2(6.0, 0.0)
	t_adult_reload._process(1.1)
	_check(t_adult_reload.is_felled(), "Regrowth tertahan saat pemain berada tepat di atas tunggul (<24 px)")

	player.global_position = t_adult_reload.global_position + Vector2(64.0, 0.0)
	t_adult_reload._process(1.1)
	await process_frame
	var r_spr: Sprite2D = t_adult_reload.get_node("Sprite2D") as Sprite2D
	var r_col: CollisionShape2D = t_adult_reload.get_node("CollisionShape2D") as CollisionShape2D
	_check(not t_adult_reload.is_felled() and t_adult_reload.collision_layer == 1 and not r_col.disabled,
		"Regrowth memulihkan pohon utuh & kolisi batang setelah pemain menjauh")
	_check(r_spr.texture != SproutTree.STUMP_SHEET and t_adult_reload.chop_hits_remaining() == 4,
		"Regrowth mengembalikan tekstur pohon & 4 HP tebang")

	root.remove_child(stage)
	stage.free()

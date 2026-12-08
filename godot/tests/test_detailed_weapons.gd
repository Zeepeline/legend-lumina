extends SceneTree
## Pengujian otomatis penuh sistem 7 Senjata Detail Tinggi (ikon 24x24, PixelKitRig live, anchor 3D, UI, & Galeri).

const WEAPON_IDS: Array[String] = [
	"starter_sword",
	"wood_axe",
	"iron_sword",
	"iron_spear",
	"steel_sword",
	"battle_axe",
	"crystal_sword",
]
const HERO_SKINS: Array[String] = [
	"hero_arka_v7",
	"hero_knight_v7",
	"hero_academy_v7",
	"hero_ranger_v7",
	"hero_frost_v7",
	"hero_knight_helm_v7",
]
const DIRS: Array[String] = ["S", "SW", "W", "NW", "N", "NE", "E", "SE"]
const BACK_ANIMS: Array[String] = ["idle", "walk", "run", "sit"]
const HAND_ANIMS: Array[String] = ["jab", "cross", "uppercut", "chop", "windup"]
const HIDDEN_ANIMS: Array[String] = ["swim_idle", "swim_move", "climb_bank"]

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("GAGAL: %s" % msg)


func _audit_image(img: Image, label: String, expect_w: int, expect_h: int) -> Dictionary:
	var w: int = img.get_width()
	var h: int = img.get_height()
	_assert(w == expect_w and h == expect_h, "%s ukuran %dx%d != %dx%d" % [label, w, h, expect_w, expect_h])
	var blk: int = 0
	var semi: int = 0
	var opq: int = 0
	var uniq: Dictionary = {}
	for y: int in h:
		for x: int in w:
			var px: Color = img.get_pixel(x, y)
			if px.a > 0.01 and px.a < 0.99:
				semi += 1
			if px.a > 0.5:
				opq += 1
				if px.r < 0.05 and px.g < 0.05 and px.b < 0.05:
					blk += 1
				var key: String = "%d,%d,%d" % [roundi(px.r * 255.0), roundi(px.g * 255.0), roundi(px.b * 255.0)]
				uniq[key] = true
	_assert(blk == 0, "%s bebas piksel hitam pekat (blk=%d)" % [label, blk])
	_assert(semi == 0, "%s bebas semi-alpha (semi=%d)" % [label, semi])
	return {"opaque": opq, "colors": uniq.size()}


func _initialize() -> void:
	create_timer(60.0, true, false, true).timeout.connect(func() -> void:
		print_rich("[color=red]FAIL: timeout pada test_detailed_weapons.gd[/color]")
		quit(1)
	)
	_run_suite.call_deferred()


func _run_suite() -> void:
	await process_frame
	_test_weapon_icons_24()
	_test_weapon_atlases()
	_test_anchors_json()
	_test_pixel_kit_rig_live()
	await _test_player_sync_and_signals()
	_test_ui_containers_24()
	print_rich("[b]test_detailed_weapons: %d lolos, %d gagal[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_weapon_icons_24() -> void:
	for wid: String in WEAPON_IDS:
		var path: String = "res://assets/art/ui/ic_wpn_%s.png" % wid
		var tex: Texture2D = ResourceLoader.load(path) as Texture2D
		_assert(tex != null, "ikon %s ada" % path)
		if tex == null:
			continue
		var stats: Dictionary = _audit_image(tex.get_image(), "ic_wpn_%s" % wid, 24, 24)
		_assert(int(stats["opaque"]) >= 110, "ic_wpn_%s isi opak >= 110 px (%d)" % [wid, int(stats["opaque"])])
		_assert(int(stats["colors"]) >= 7, "ic_wpn_%s palet kaya >= 7 warna (%d)" % [wid, int(stats["colors"])])


func _test_weapon_atlases() -> void:
	for wid: String in WEAPON_IDS:
		var h_path: String = "res://assets/rig/weapons/%s_hand_rot.png" % wid
		var h_tex: Texture2D = ResourceLoader.load(h_path) as Texture2D
		_assert(h_tex != null, "atlas hand %s ada" % h_path)
		if h_tex != null:
			_audit_image(h_tex.get_image(), "%s_hand_rot" % wid, 384, 256)

		var b_path: String = "res://assets/rig/weapons/%s_back.png" % wid
		var b_tex: Texture2D = ResourceLoader.load(b_path) as Texture2D
		_assert(b_tex != null, "atlas back %s ada" % b_path)
		if b_tex != null:
			_audit_image(b_tex.get_image(), "%s_back" % wid, 240, 48)

		var r_path: String = "res://assets/rig/weapons/%s_rot.png" % wid
		var r_tex: Texture2D = ResourceLoader.load(r_path) as Texture2D
		_assert(r_tex != null, "atlas legacy %s ada" % r_path)
		if r_tex != null:
			_audit_image(r_tex.get_image(), "%s_rot" % wid, 1152, 48)

	var sw_tex: Texture2D = ResourceLoader.load("res://assets/rig/weapons/sword_rot.png") as Texture2D
	_assert(sw_tex != null, "alias legacy sword_rot.png ada")


func _test_anchors_json() -> void:
	var path: String = PixelKitRig.WEAPON_ANCHORS_PATH
	_assert(FileAccess.file_exists(path), "hero_weapon_anchors.json ada")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	_assert(parsed is Dictionary, "hero_weapon_anchors.json valid Dictionary")
	if not (parsed is Dictionary):
		return
	var root_d: Dictionary = parsed as Dictionary
	var dirs_d: Dictionary = root_d.get("dirs", {}) as Dictionary
	for d: String in DIRS:
		_assert(dirs_d.has(d), "anchors memuat arah %s" % d)
		if not dirs_d.has(d):
			continue
		var dd: Dictionary = dirs_d[d] as Dictionary
		for a: String in BACK_ANIMS + HAND_ANIMS:
			_assert(dd.has(a), "anchors %s memuat aksi %s" % [d, a])
			if dd.has(a):
				var arr: Array = dd[a] as Array
				_assert(not arr.is_empty(), "anchors %s.%s tidak kosong" % [d, a])
				if not arr.is_empty():
					var f0: Array = arr[0] as Array
					_assert(f0.size() >= 8, "anchors %s.%s[0] punya 8 elemen" % [d, a])


func _test_pixel_kit_rig_live() -> void:
	var rig_ps: PackedScene = ResourceLoader.load("res://systems/player/pixel_kit_rig.tscn") as PackedScene
	_assert(rig_ps != null, "pixel_kit_rig.tscn dimuat")
	if rig_ps == null:
		return

	var host: Node2D = Node2D.new()
	root.add_child(host)
	var rig: PixelKitRig = rig_ps.instantiate() as PixelKitRig
	rig.skin = "hero_arka_v7"
	host.add_child(rig)

	_assert(not rig.is_weapon_visible() and rig.get_weapon_mode() == "none", "bawaan tanpa senjata tersembunyi")

	for sk: String in HERO_SKINS:
		rig.set_skin(sk)
		rig.set_weapon("crystal_sword")
		rig.face_dir("S")
		rig.hold_frame("idle", 0)
		_assert(rig.is_weapon_visible() and rig.get_weapon_mode() == "back", "%s idle back visible" % sk)
		_assert(not rig.is_weapon_in_front(), "%s S idle back di belakang badan" % sk)

		rig.face_dir("N")
		rig.hold_frame("idle", 0)
		_assert(rig.is_weapon_in_front(), "%s N idle back di depan punggung" % sk)

	rig.set_skin("hero_arka_v7")
	for wid: String in WEAPON_IDS:
		rig.set_weapon(wid)
		for ba: String in BACK_ANIMS:
			rig.hold_frame(ba, 0)
			_assert(rig.get_weapon_mode() == "back" and rig.is_weapon_visible(), "%s %s mode=back" % [wid, ba])
		for ha: String in HAND_ANIMS:
			rig.hold_frame(ha, 4 if ha == "windup" else 5)
			_assert(rig.get_weapon_mode() == "hand" and rig.is_weapon_visible(), "%s %s mode=hand" % [wid, ha])
		for hda: String in HIDDEN_ANIMS:
			rig.hold_frame(hda, 0)
			_assert(not rig.is_weapon_visible() and rig.get_weapon_mode() == "none", "%s %s tersembunyi di air" % [wid, hda])

	rig.hold_frame("idle", 0)
	rig.set_weapon("sword")
	_assert(rig.get_weapon_id() == "iron_sword", "alias sword dinormalisasi -> iron_sword")
	rig.set_weapon("")
	_assert(not rig.is_weapon_visible() and rig.get_weapon_mode() == "none", "set_weapon('') menyembunyikan senjata")

	var ws: Sprite2D = rig.get_node_or_null(^"WeaponSprite") as Sprite2D
	_assert(ws != null and ws.z_index == 0, "WeaponSprite menjaga z_index=0 aman dari lantai peta")
	host.free()


func _test_player_sync_and_signals() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore.ref aktif")
	if gs == null:
		return
	var ev: EventsBus = EventsBus.ref
	var conns_before: int = ev.inventory_changed.get_connections().size() if ev != null else 0

	gs.reset()
	var p_ps: PackedScene = ResourceLoader.load("res://systems/player/player.tscn") as PackedScene
	var p: Player = p_ps.instantiate() as Player
	p.set_physics_process(false)
	root.add_child(p)
	await process_frame
	var rig: PixelKitRig = p.get("_pixel_rig") as PixelKitRig
	_assert(rig != null, "Player memakai _pixel_rig")
	if rig != null:
		for wid: String in WEAPON_IDS:
			var wsn: StringName = StringName(wid)
			if not (wsn in gs.owned_weapons):
				gs.owned_weapons.append(wsn)
			gs.equipped_weapon_id = wsn
			p.call("_sync_rig_weapon")
			_assert(rig.get_weapon_id() == wid and rig.is_weapon_visible(), "Player sync %s ke PixelKitRig" % wid)
		gs.equipped_weapon_id = &""
		p.call("_sync_rig_weapon")
		_assert(rig.get_weapon_id() == "" and not rig.is_weapon_visible(), "Player unequip menyembunyikan senjata")

	p.queue_free()
	await process_frame
	if ev != null:
		_assert(ev.inventory_changed.get_connections().size() == conns_before, "0 kebocoran sinyal EventsBus")


func _test_ui_containers_24() -> void:
	var inv_ps: PackedScene = ResourceLoader.load("res://ui/inventory_menu.tscn") as PackedScene
	var inv: InventoryMenu = inv_ps.instantiate() as InventoryMenu
	root.add_child(inv)
	_assert(inv.detail_icon.custom_minimum_size == Vector2(24, 24), "InventoryMenu DetailIcon 24x24")
	_assert(inv.weapon_icon.expand_mode == TextureRect.EXPAND_IGNORE_SIZE, "InventoryMenu WeaponIcon EXPAND_IGNORE_SIZE")
	_assert(inv.detail_icon.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED, "InventoryMenu DetailIcon KEEP_ASPECT")
	inv.free()

	var shop_ps: PackedScene = ResourceLoader.load("res://ui/shop_menu.tscn") as PackedScene
	var shop: ShopMenu = shop_ps.instantiate() as ShopMenu
	root.add_child(shop)
	var ii: TextureRect = shop.get_node_or_null(^"%InspectIcon") as TextureRect
	_assert(ii != null and ii.custom_minimum_size == Vector2(24, 24), "ShopMenu InspectIcon 24x24")
	_assert(ii != null and ii.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and ii.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED, "ShopMenu InspectIcon scale mode aman")
	shop.free()

	var qm: QuestOfferModal = QuestOfferModal.new()
	root.add_child(qm)
	var qbox: PanelContainer = qm.call("_make_icon_box", InventoryMenu.icon_for(&"crystal_sword"), 18.0, 16.0) as PanelContainer
	var qrect: TextureRect = qbox.get_child(0) as TextureRect
	_assert(qrect.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and qrect.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED, "QuestOfferModal icon box aman 24x24")
	qbox.free()
	qm.free()

	var cm: CaravanModal = CaravanModal.new()
	root.add_child(cm)
	var cbox: PanelContainer = cm.call("_make_icon_box", InventoryMenu.icon_for(&"wood_axe"), 18.0, 16.0) as PanelContainer
	var crect: TextureRect = cbox.get_child(0) as TextureRect
	_assert(crect.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and crect.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED, "CaravanModal icon box aman 24x24")
	cbox.free()
	cm.free()

	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		gs.reset()
		for w: String in WEAPON_IDS:
			if w != "wood_axe":
				gs.owned_weapons.append(StringName(w))
		var gc: GalleryController = GalleryController.new()
		root.add_child(gc)
		var wsp: Sprite2D = gc.get_node_or_null(^"ArmoryWpn_crystal_sword") as Sprite2D
		_assert(wsp != null and wsp.scale.x <= 0.55, "GalleryController rak menskalakan ikon 24x24 (scale=%.2f)" % (wsp.scale.x if wsp != null else -1.0))
		gc.free()

extends SceneTree

const OUT_DIR: String = "/Users/herlambang/.gemini/antigravity/brain/e90f49ae-e5a1-4796-8865-498b22512094/scratch/wave7_shots"

var _frame: int = 0
var _vp: SubViewport = null
var _main: Node = null


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	_vp = SubViewport.new()
	_vp.size = Vector2i(480, 270)
	_vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_vp.snap_2d_transforms_to_pixel = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_vp)
	var ps: PackedScene = ResourceLoader.load("res://main.tscn") as PackedScene
	_main = ps.instantiate()
	_vp.add_child(_main)


func _snap(fname: String) -> void:
	RenderingServer.force_draw(false)
	var img: Image = _vp.get_texture().get_image()
	img.save_png("%s/%s" % [OUT_DIR, fname])


func _process(_d: float) -> bool:
	_frame += 1
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	var qom: QuestOfferModal = _main.get_node_or_null(^"UILayer/QuestOfferModal") as QuestOfferModal
	var cvm: CaravanModal = _main.get_node_or_null(^"UILayer/CaravanModal") as CaravanModal
	var jm: JournalMenu = _main.get_node_or_null(^"UILayer/JournalMenu") as JournalMenu
	var inv: InventoryMenu = _main.get_node_or_null(^"UILayer/InventoryMenu") as InventoryMenu

	if _frame == 30:
		if sv != null:
			sv.auto_save_suppressed = true
		var ts: CanvasItem = _main.get_node_or_null(^"UILayer/TitleScreen") as CanvasItem
		if ts != null:
			ts.visible = false
		var rb: CanvasItem = _main.get_node_or_null(^"UILayer/HUD/RegionBanner") as CanvasItem
		if rb != null:
			rb.visible = false
		gs.skin_id = &"mc2"
		gs.gold = 340
		gs.world_day = 7
		gs.flags["guild_commissions_done"] = 4
		gs.flags["meadow_chimes_harmonized"] = true
		gs.flags["snow_braziers_blessed"] = true
		gs.flags["runestone_meadow_read"] = true
		gs.homestead_upgrades.append(&"workshop")
		gs.owned_weapons = [&"iron_sword", &"steel_sword"]
		gs.equipped_weapon_id = &"iron_sword"
		gs.weapon_upgrades["iron_sword"] = 2
		gs.owned_armors = [&"cloth_tunic", &"iron_chainmail"]
		gs.equipped_armor_id = &"iron_chainmail"
		gs.armor_upgrades["iron_chainmail"] = 1
		gs.add_item(&"ore", 4)
		gs.add_item(&"shard", 4)
		gs.add_item(&"jelly", 3)
		gs.add_item(&"honey", 3)
		gs.add_item(&"tusk", 2)
		gs.add_item(&"fish", 3)
		ForgeRuneDatabase.inscribe_rune(gs, "weapon", &"iron_sword", &"rune_arcane")
		ForgeRuneDatabase.inscribe_rune(gs, "armor", &"iron_chainmail", &"rune_vitality")
		for pth: String in [
			"res://maps/village.tscn",
			"res://maps/forest.tscn",
			"res://maps/lake.tscn",
			"res://maps/meadow.tscn",
			"res://maps/cave.tscn",
			"res://maps/snow.tscn",
		]:
			gs.mark_map_visited(pth)

	# Panel 1: Papan Warta Desa menampilkan Pangkat Serikat & Komisi Harian Serikat
	if _frame == 36 and qom != null:
		qom._on_notice_board_requested(&"board_village", "ui_board_village", PackedStringArray())
	if _frame == 40 and qom != null:
		for c_n: Node in qom.find_children("*", "ScrollContainer", true, false):
			var sc: ScrollContainer = c_n as ScrollContainer
			sc.get_v_scroll_bar().value = sc.get_v_scroll_bar().max_value
	if _frame == 43:
		_snap("01_board_guild_commissions.png")
		if qom != null:
			qom.close_modal()

	# Panel 2: Kereta Kafilah tab Barter Kafilah (+ Lot Ekspedisi Hari Pasar)
	if _frame == 47 and cvm != null:
		cvm._on_caravan_requested(&"meadow", "Kusir Kafilah")
		cvm.switch_tab(&"trade")
	if _frame == 52:
		_snap("02_caravan_barter_tab.png")
		if cvm != null:
			cvm.close_modal()

	# Panel 3: Jurnal tab Kerajinan - Ukiran Rune Kristal Perlengkapan
	if _frame == 56 and jm != null:
		jm._tab = "craft"
		jm._open()
	if _frame == 60 and jm != null:
		jm.scroll_box.get_v_scroll_bar().value = 175.0
	if _frame == 64:
		_snap("03_journal_forge_runes.png")
		if jm != null:
			jm._close()

	# Panel 4: Menu Tas menampilkan perlengkapan ber-rune & peningkatan stat nyata
	if _frame == 68 and inv != null:
		inv._tab = "weapons"
		inv._open()
	if _frame == 74:
		_snap("04_inventory_inscribed_gear.png")
		if inv != null:
			inv._close()

	# Panel 5: Jurnal tab Bestiary dengan filter Atlas Wilayah Benua
	if _frame == 78 and jm != null:
		jm._tab = "bestiary"
		jm._open()
		jm.set_codex_filter(&"atlas")
	if _frame == 84:
		_snap("05_journal_atlas_codex.png")
		if jm != null:
			jm._close()
		return true

	return false

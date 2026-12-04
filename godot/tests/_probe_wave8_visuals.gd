extends SceneTree

const OUT_DIR: String = "/Users/herlambang/.gemini/antigravity/brain/e90f49ae-e5a1-4796-8865-498b22512094/scratch/wave8_shots"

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


func _hide_banner_and_clear_nearby_enemies(pl: Player) -> void:
	var rb: CanvasItem = _main.get_node_or_null(^"UILayer/HUD/RegionBanner") as CanvasItem
	if rb != null:
		rb.visible = false
	if pl != null and pl.get_parent() != null:
		for ch: Node in pl.get_parent().get_children():
			if ch is EnemyBase and (ch as Node2D).global_position.distance_to(pl.global_position) < 180.0:
				ch.queue_free()


func _process(_d: float) -> bool:
	_frame += 1
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	var jm: JournalMenu = _main.get_node_or_null(^"UILayer/JournalMenu") as JournalMenu

	if _frame == 30:
		if sv != null:
			sv.auto_save_suppressed = true
		var ts: CanvasItem = _main.get_node_or_null(^"UILayer/TitleScreen") as CanvasItem
		if ts != null:
			ts.visible = false
		gs.skin_id = &"mc2"
		gs.gold = 280
		gs.world_day = 7
		gs.world_hour = 10.5
		gs.fish_count = 9
		gs.add_item(&"fish", 3)
		gs.caught_fish_species["carp_village"] = {"count": 4, "max_cm": 34}
		gs.caught_fish_species["barbel_river"] = {"count": 3, "max_cm": 41}
		gs.caught_fish_species["gourami_lake"] = {"count": 2, "max_cm": 39}
		gs.set_flag(&"boss_witch", true)
		gs.set_flag(&"lake_lantern_east_lit", true)
		gs.set_flag(&"lake_lantern_north_lit", true)
		gs.set_flag(&"swamp_ward_west_purified", true)
		gs.set_flag(&"swamp_ward_east_purified", true)
		EventsBus.ref.skin_changed.emit(gs.skin_id)
		SceneService.ref.change_map("res://maps/lake.tscn", &"default", false)

	# Panel 1: Danau Cermin - Lentera Cermin Suci menyala
	if _frame == 46:
		var pl1: Player = SceneService.ref.get_current_player() as Player
		if pl1 != null:
			var r_lk: Rect2i = WorldLayout.get_rect(&"lake")
			pl1.global_position = Vector2(r_lk.position) + Vector2(1072.0, 538.0)
			pl1.snap_camera()
			_hide_banner_and_clear_nearby_enemies(pl1)
	if _frame == 52:
		_snap("01_lake_mirror_lantern.png")
		SceneService.ref.change_map("res://maps/river.tscn", &"default", false)

	# Panel 2: Jalur Sungai Senja - Bubu Bambu & Rak Jemuran Ikan Desa Muara
	if _frame == 68:
		var pl2: Player = SceneService.ref.get_current_player() as Player
		if pl2 != null:
			var r_rv: Rect2i = WorldLayout.get_rect(&"river")
			pl2.global_position = Vector2(r_rv.position) + Vector2(492.0, 650.0)
			pl2.snap_camera()
			_hide_banner_and_clear_nearby_enemies(pl2)
	if _frame == 74:
		_snap("02_river_muara_trap_and_rack.png")
		SceneService.ref.change_map("res://maps/swamp.tscn", &"default", false)

	# Panel 3: Rawa Senja - Totem Segel Pemurnian Rawa
	if _frame == 90:
		var pl3: Player = SceneService.ref.get_current_player() as Player
		if pl3 != null:
			var r_sw: Rect2i = WorldLayout.get_rect(&"swamp")
			pl3.global_position = Vector2(r_sw.position) + Vector2(328.0, 438.0)
			pl3.snap_camera()
			_hide_banner_and_clear_nearby_enemies(pl3)
	if _frame == 96:
		_snap("03_swamp_ward_and_aurel_ruin.png")
		SceneService.ref.change_map("res://maps/road.tscn", &"default", false)

	# Panel 4: Jalan Raya Lama - Prasasti Piagam Niaga & Pilar Kerajaan Aurel
	if _frame == 112:
		var pl4: Player = SceneService.ref.get_current_player() as Player
		if pl4 != null:
			var r_rd: Rect2i = WorldLayout.get_rect(&"road")
			pl4.global_position = Vector2(r_rd.position) + Vector2(360.0, 1360.0)
			pl4.snap_camera()
			_hide_banner_and_clear_nearby_enemies(pl4)
	if _frame == 118:
		_snap("04_road_aurel_pillar.png")
		if jm != null:
			jm._tab = "bestiary"
			jm._open()
			jm.set_codex_filter(&"fish")

	# Panel 5: Jurnal sub-tab Ikan - Serikat Pemancing Desa Muara & Tonggak Rekor
	if _frame == 125:
		_snap("05_journal_angler_guild.png")
		if jm != null:
			jm._close()
		return true

	return false

extends SceneTree
## Suite tes regresi khusus Redesign Rawa Senja (`swamp.tscn`), pohon `tree_tall_swamp`, & `SwampAtmosphereRig`.

var _pass: int = 0
var _fail: int = 0
var _done: bool = false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_pass += 1
	else:
		_fail += 1
		push_error("FAIL [test_swamp_redesign]: " + msg)


func _check_crisp_tex(path: String, expected_size: Vector2i) -> void:
	var tex: Texture2D = ResourceLoader.load(path) as Texture2D
	_assert(tex != null, "Texture loads: " + path)
	if tex == null:
		return
	var img: Image = tex.get_image()
	_assert(Vector2i(img.get_width(), img.get_height()) == expected_size, "Exact size %s == %s" % [path, str(expected_size)])
	var bad_blk: int = 0
	var bad_semi: int = 0
	for y: int in range(0, img.get_height(), 2):
		for x: int in range(0, img.get_width(), 2):
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.01:
				continue
			if c.a < 0.99:
				bad_semi += 1
			if c.r < 0.01 and c.g < 0.01 and c.b < 0.01:
				bad_blk += 1
	_assert(bad_blk == 0 and bad_semi == 0, "Crisp RGBA (0 #000000, 0 semi-alpha): %s (blk=%d semi=%d)" % [path, bad_blk, bad_semi])


func _process(_delta: float) -> bool:
	if _done:
		return false
	_done = true
	_run_suite()
	return false


func _run_suite() -> void:
	# 1. Validasi 5 sprite sheet pohon rawa gaya tree_tall + wiring SproutTree
	for p: String in [
		"res://assets/art/nature/tree_tall_swamp_sheet.png",
		"res://assets/art/nature/tree_tall_swamp_v2_sheet.png",
		"res://assets/art/nature/tree_tall_swamp_v3_sheet.png",
		"res://assets/art/nature/tree_tall_swamp_v4_sheet.png",
	]:
		_check_crisp_tex(p, Vector2i(512, 124))
	_check_crisp_tex("res://assets/art/nature/tree_tall_swamp_young_sheet.png", Vector2i(384, 92))

	_assert(SproutTree.SHEET_MAP["swamp"] == SproutTree.TEX_TALL_SWAMP_SHEET, "SproutTree swamp uses TEX_TALL_SWAMP_SHEET")
	_assert(SproutTree.SHEET_MAP["swamp_tall"] == SproutTree.TEX_TALL_SWAMP_SHEET, "SproutTree swamp_tall uses TEX_TALL_SWAMP_SHEET")
	_assert((SproutTree.SHEET_VARIANTS["swamp"] as Array).size() == 4, "SproutTree swamp has 4 tree_tall shape variants")
	_assert(SproutTree.YOUNG_SHEET_MAP["swamp"] == SproutTree.TEX_TALL_SWAMP_YOUNG_SHEET, "SproutTree swamp young uses TEX_TALL_SWAMP_YOUNG_SHEET")

	# 2. Validasi seluruh aset 3D Ortho-50° berlayer Rawa Senja (crisp RGBA, 0 #000000, 0 semi-alpha)
	var assets: Dictionary = {
		"swamp_hermit_hut.png": Vector2i(204, 236),
		"swamp_hermit_hut_porch_floor.png": Vector2i(204, 236),
		"swamp_hermit_hut_body.png": Vector2i(204, 236),
		"swamp_hermit_hut_front_railing.png": Vector2i(204, 236),
		"swamp_hermit_hut_roof.png": Vector2i(204, 236),
		"swamp_ruin_arch.png": Vector2i(204, 156),
		"swamp_ruin_arch_base.png": Vector2i(204, 156),
		"swamp_ruin_arch_body.png": Vector2i(204, 156),
		"swamp_ruin_arch_top_fade.png": Vector2i(204, 156),
		"swamp_sunken_roof.png": Vector2i(104, 78),
		"swamp_sunken_roof_base.png": Vector2i(104, 78),
		"swamp_sunken_roof_body.png": Vector2i(104, 78),
		"swamp_sunken_pillar.png": Vector2i(52, 80),
		"swamp_sunken_pillar_base.png": Vector2i(52, 80),
		"swamp_sunken_pillar_body.png": Vector2i(52, 80),
		"swamp_cauldron_camp.png": Vector2i(62, 82),
		"swamp_cauldron_camp_base.png": Vector2i(62, 82),
		"swamp_cauldron_camp_body.png": Vector2i(62, 82),
		"swamp_pier_dock.png": Vector2i(68, 58),
		"swamp_pier_dock_posts.png": Vector2i(68, 58),
		"swamp_pier_dock_deck.png": Vector2i(68, 58),
		"swamp_giant_mushroom_a.png": Vector2i(22, 20),
		"swamp_giant_mushroom_b.png": Vector2i(20, 18),
		"swamp_ruin_wall_h.png": Vector2i(92, 62),
		"swamp_ruin_wall_h_base.png": Vector2i(92, 62),
		"swamp_ruin_wall_h_body.png": Vector2i(92, 62),
		"swamp_ruin_pillar_broken.png": Vector2i(46, 72),
		"swamp_ruin_pillar_broken_base.png": Vector2i(46, 72),
		"swamp_ruin_pillar_broken_body.png": Vector2i(46, 72),
		"swamp_ruin_obelisk.png": Vector2i(44, 76),
		"swamp_ruin_obelisk_base.png": Vector2i(44, 76),
		"swamp_ruin_obelisk_body.png": Vector2i(44, 76),
		"swamp_ruin_rubble.png": Vector2i(54, 42),
		"swamp_ruin_flagstone.png": Vector2i(70, 42),
		"swamp_crystal_cluster.png": Vector2i(52, 56),
		"swamp_crystal_cluster_base.png": Vector2i(52, 56),
		"swamp_crystal_cluster_body.png": Vector2i(52, 56),
		"swamp_lantern_post.png": Vector2i(40, 58),
		"swamp_lantern_post_base.png": Vector2i(40, 58),
		"swamp_lantern_post_body.png": Vector2i(40, 58),
		"swamp_boardwalk_h.png": Vector2i(60, 38),
		"swamp_boardwalk_v.png": Vector2i(32, 62),
		"swamp_hollow_log.png": Vector2i(68, 42),
		"swamp_mossy_stump.png": Vector2i(46, 40),
		"swamp_lilypad_a.png": Vector2i(30, 20),
		"swamp_lilypad_lotus.png": Vector2i(32, 22),
	}
	for fname: String in assets.keys():
		_check_crisp_tex("res://assets/art/swamp/" + fname, assets[fname] as Vector2i)

	# 2b. Validasi tileset khusus Rawa Senja (swamp_tileset.png 256x304 & swamp_overworld.tres)
	var sts_tex: Texture2D = ResourceLoader.load("res://assets/art/ground/swamp_tileset.png") as Texture2D
	_assert(sts_tex != null, "swamp_tileset.png loads cleanly")
	if sts_tex != null:
		var simg: Image = sts_tex.get_image()
		_assert(simg.get_width() == 256 and simg.get_height() == 304, "swamp_tileset.png is 256x304 (16x19 tiles)")
		var sblk: int = 0
		for sy: int in range(0, simg.get_height(), 2):
			for sx: int in range(0, simg.get_width(), 2):
				var sc: Color = simg.get_pixel(sx, sy)
				if sc.a > 0.05 and sc.r < 0.01 and sc.g < 0.01 and sc.b < 0.01:
					sblk += 1
		_assert(sblk == 0, "swamp_tileset.png has 0 pure #000000 pixels (got %d)" % sblk)
	var sts_res: TileSet = ResourceLoader.load("res://maps/tilesets/swamp_overworld.tres") as TileSet
	_assert(sts_res != null and sts_res.get_physics_layers_count() >= 2, "swamp_overworld.tres loads with 2 physics layers (world=1, water=128)")

	# 3. Validasi scene godot/maps/swamp.tscn
	var ps: PackedScene = ResourceLoader.load("res://maps/swamp.tscn") as PackedScene
	_assert(ps != null, "swamp.tscn loads cleanly")
	if ps == null:
		_finish()
		return
	var swamp: Node2D = ps.instantiate() as Node2D
	root.add_child(swamp)
	var terrain: TileMapLayer = swamp.get_node_or_null("GroundTerrain") as TileMapLayer
	var edge: TileMapLayer = swamp.get_node_or_null("GroundEdge") as TileMapLayer
	var deco: TileMapLayer = swamp.get_node_or_null("GroundDeco") as TileMapLayer
	var ysorted: Node2D = swamp.get_node_or_null("YSorted") as Node2D
	_assert(terrain != null and edge != null and deco != null and ysorted != null, "swamp has GroundTerrain, GroundEdge, GroundDeco, and YSorted")
	_assert(terrain.tile_set != null and terrain.tile_set.resource_path == "res://maps/tilesets/swamp_overworld.tres", "swamp GroundTerrain uses dedicated swamp_overworld.tres")

	var edge_moss_8dir: int = 0
	var edge_bank_r5: int = 0
	var edge_dither_r18: int = 0
	var edge_green_leak: int = 0
	for ec: Vector2i in edge.get_used_cells():
		var eac: Vector2i = edge.get_cell_atlas_coords(ec)
		if eac.y == 4 or (eac.y >= 11 and eac.y <= 13):
			edge_moss_8dir += 1
		elif eac.y == 5:
			edge_bank_r5 += 1
		elif eac.y == 18:
			edge_dither_r18 += 1
		elif eac.y >= 14 and eac.y <= 17:
			edge_green_leak += 1
	_assert(edge_moss_8dir >= 100, "Swamp roads smoothed with 8-dir organic moss edges (%d cells)" % edge_moss_8dir)
	_assert(edge_bank_r5 >= 100, "Swamp ponds framed by Row-5 mossy peat banks (%d cells)" % edge_bank_r5)
	_assert(edge_dither_r18 >= 40, "Swamp deep water uses Row-18 Bayer dither transitions (%d cells)" % edge_dither_r18)
	_assert(edge_green_leak == 0, "0 legacy bright-green Row 14..17 leaks in swamp GroundEdge (got %d)" % edge_green_leak)
	_assert(deco.get_used_cells().size() >= 100, "Swamp GroundDeco populated calmly with moss/puddle/pebble detail (%d cells)" % deco.get_used_cells().size())

	var neon_grass: int = 0
	var dirt_cells: int = 0
	for cell: Vector2i in terrain.get_used_cells():
		var ac: Vector2i = terrain.get_cell_atlas_coords(cell)
		# Kolom batas c == 0 mengikuti river.tscn demi seam perbatasan 0-mismatch; di swamp_tileset.png (0..3,0) adalah lumut zaitun rawa (non-neon).
		if cell.x > 0 and ac.y == 0 and ac.x >= 0 and ac.x < 4:
			neon_grass += 1
		elif ac.y == 0 and ac.x >= 4 and ac.x < 8:
			dirt_cells += 1
	_assert(neon_grass == 0, "0 stray interior grass cells on swamp.tscn (got %d)" % neon_grass)
	if sts_tex != null:
		var timg: Image = sts_tex.get_image()
		var bright_neon_px: int = 0
		for ty: int in range(0, 16):
			for tx: int in range(0, 64):
				var tc: Color = timg.get_pixel(tx, ty)
				if tc.g - tc.r > 0.22:
					bright_neon_px += 1
		_assert(bright_neon_px == 0, "swamp_tileset.png row-0 transition tiles (0..3,0) are calm swamp moss, not neon grass (got %d px)" % bright_neon_px)
	_assert(dirt_cells >= 120, "Organic muddy bog trail carved in swamp.tscn (%d cells)" % dirt_cells)

	# Cek entitas inti, kompleks reruntuhan Aurel baru, & properti proporsional
	for req_root: String in [
		"SwampAtmosphereRig", "SwampRedesign_PierDock", "SwampFish", "ToMeadow", "ToRiver", "SpawnPoints",
		"SwampRedesign_RuinFlagstone_N1", "SwampRedesign_RuinFlagstone_W",
		"SwampRedesign_RuinFlagstone_E", "SwampRedesign_RuinFlagstone_S",
	]:
		_assert(swamp.get_node_or_null(req_root) != null, "Root node present: " + req_root)
	for req_ys: String in [
		"PertapaSura", "BossMorgath", "SwampChest1", "SwampChest2", "SwampChest3",
		"SwampRedesign_HermitHut", "SwampRedesign_Cauldron", "SwampRedesign_RuinArch",
		"SwampRedesign_RuinWall_W", "SwampRedesign_RuinWall_E",
		"SwampRedesign_RuinPillar_NW", "SwampRedesign_RuinPillar_NE",
		"SwampRedesign_RuinPillar_SW", "SwampRedesign_RuinPillar_SE",
		"SwampRedesign_RuinObelisk_W", "SwampRedesign_RuinObelisk_E",
		"SwampRedesign_RuinRubble_W", "SwampRedesign_RuinRubble_E", "SwampRedesign_RuinRubble_NW",
		"SwampRedesign_SunkenRoof_NE", "SwampRedesign_SunkenRoof_SW",
		"SwampRedesign_SunkenPillar_NW", "SwampRedesign_SunkenPillar_Mid", "SwampRedesign_SunkenPillar_SE",
	]:
		_assert(ysorted.get_node_or_null(req_ys) != null, "YSorted node present: " + req_ys)

	# Cek struktur 4-layer Pondok Pertapa (LayeredBuilding), 3-layer Gapura Aurel (SwampRuinArchRig), & properti 2-layer
	var hut: LayeredBuilding = ysorted.get_node_or_null("SwampRedesign_HermitHut") as LayeredBuilding
	_assert(hut != null, "SwampRedesign_HermitHut uses LayeredBuilding 4-layer prefab")
	if hut != null:
		for ch_h: String in ["PorchFloor", "Body", "FrontRailing", "Roof", "RoofFadeArea"]:
			_assert(hut.get_node_or_null(ch_h) != null, "HermitHut layer present: " + ch_h)
		_assert(hut.get_node_or_null("Body/Sprite2D") != null, "HermitHut Body Sprite2D present")

	var arch: SwampRuinArchRig = ysorted.get_node_or_null("SwampRedesign_RuinArch") as SwampRuinArchRig
	_assert(arch != null, "SwampRedesign_RuinArch uses SwampRuinArchRig 3-layer prefab")
	if arch != null:
		for ch_a: String in ["BaseSprite", "Body", "Body/ColPillarL", "Body/ColPillarR", "TopFade", "TopFadeArea", "ArchNightGlow"]:
			_assert(arch.get_node_or_null(ch_a) != null, "RuinArch layer present: " + ch_a)

	var pier: Node = swamp.get_node_or_null("SwampRedesign_PierDock")
	_assert(pier != null and pier.get_node_or_null("Posts") != null and pier.get_node_or_null("Deck") != null, "PierDock uses 2-layer Posts + Deck")
	var cauldron: Node = ysorted.get_node_or_null("SwampRedesign_Cauldron")
	_assert(cauldron != null and cauldron.get_node_or_null("BaseLayer") != null, "Cauldron uses 2-layer BaseLayer + Body")
	var mush0: StaticBody2D = ysorted.get_node_or_null("SwampRedesign_MushTeal_0") as StaticBody2D
	_assert(mush0 != null and mush0.get_node_or_null("TopLayer") == null and mush0.collision_layer == 0, "Grass-sized Mushroom uses clean 1-layer walkable Y-Sorted sprite")
	var rwall: Node = ysorted.get_node_or_null("SwampRedesign_RuinWall_W")
	_assert(rwall != null and rwall.get_node_or_null("BaseLayer") != null, "RuinWall uses 2-layer BaseLayer + Body")
	var rpil: Node = ysorted.get_node_or_null("SwampRedesign_RuinPillar_NW")
	_assert(rpil != null and rpil.get_node_or_null("BaseLayer") != null, "RuinPillar uses 2-layer BaseLayer + Body")
	var rob: Node = ysorted.get_node_or_null("SwampRedesign_RuinObelisk_W")
	_assert(rob != null and rob.get_node_or_null("BaseLayer") != null, "RuinObelisk uses 2-layer BaseLayer + Body")

	# Pastikan pohon mati seperlunya (<=4 log+stump), 0 ranting mati lama, & 0 duplikat @StaticBody2D@
	var dead_wood_cnt: int = 0
	var dead_branch_cnt: int = 0
	var dup_static_cnt: int = 0
	for ch_c: Node in ysorted.get_children():
		if ch_c.name.begins_with("SwampRedesign_Log_") or ch_c.name.begins_with("SwampRedesign_Stump_"):
			dead_wood_cnt += 1
		elif ch_c.name.begins_with("@StaticBody2D@"):
			dup_static_cnt += 1
		elif ch_c is NatureProp and (ch_c as NatureProp).prop_kind == "branch":
			dead_branch_cnt += 1
		elif ch_c is Sprite2D and (ch_c as Sprite2D).texture != null and (ch_c as Sprite2D).texture.resource_path.contains("clutter_branch"):
			dead_branch_cnt += 1
	_assert(dead_wood_cnt <= 4, "Dead wood (logs + stumps) kept restrained & purposeful (%d <= 4)" % dead_wood_cnt)
	_assert(dead_branch_cnt == 0, "0 cluttered legacy dead branches on swamp.tscn (got %d)" % dead_branch_cnt)
	_assert(dup_static_cnt == 0, "0 duplicate @StaticBody2D@ nodes on swamp.tscn (got %d)" % dup_static_cnt)

	# Cek seluruh pohon memakai tree_tall_swamp, bebas air & jalan
	var tree_cnt: int = 0
	var young_cnt: int = 0
	var bad_trees: int = 0
	for ch: Node in ysorted.get_children():
		if ch is SproutTree:
			var st: SproutTree = ch as SproutTree
			tree_cnt += 1
			if st.young:
				young_cnt += 1
			if st.variant != "swamp":
				bad_trees += 1
			var c: Vector2i = Vector2i(int(floor(st.position.x / 16.0)), int(floor(st.position.y / 16.0)))
			var ac: Vector2i = terrain.get_cell_atlas_coords(c)
			if (ac.x >= 12 and ac.y <= 1) or (ac.y == 0 and ac.x >= 4 and ac.x < 8):
				bad_trees += 1
	_assert(tree_cnt >= 42, "Swamp has well-paced clustered tree_tall_swamp coverage (%d trees)" % tree_cnt)
	_assert(young_cnt >= 10, "Swamp has healthy young tree mix (%d/%d)" % [young_cnt, tree_cnt])
	_assert(bad_trees == 0, "0 swamp trees in water/road or wrong variant (got %d)" % bad_trees)

	# 4. Validasi SwampAtmosphereRig + GlowOverlay + story reactivity + 0 signal leak
	var atmo: SwampAtmosphereRig = swamp.get_node_or_null("SwampAtmosphereRig") as SwampAtmosphereRig
	_assert(atmo != null, "SwampAtmosphereRig mounted")
	if atmo != null:
		var g_ov: Node = atmo.get_node_or_null("SwampGroundAtmosphere")
		var glow_ov: CanvasItem = atmo.get_node_or_null("SwampGlowAtmosphere") as CanvasItem
		_assert(g_ov != null, "SwampGroundAtmosphere child created synchronously")
		_assert(g_ov != null and (g_ov.get("water_spans") as Array).size() >= 20, "Water tint spans populated from GroundTerrain")
		_assert(glow_ov != null and glow_ov.material is CanvasItemMaterial, "SwampGlowAtmosphere uses unshaded additive material")
		if GameStateStore.ref != null and g_ov != null and glow_ov != null:
			var prev_flag: bool = bool(GameStateStore.ref.get_flag(&"boss_morgath", false))
			var prev_witch: bool = bool(GameStateStore.ref.get_flag(&"boss_witch", false))
			GameStateStore.ref.set_flag(&"boss_morgath", false)
			GameStateStore.ref.set_flag(&"boss_witch", false)
			atmo._sync_overlay_state()
			_assert(not bool(g_ov.get("morgath_cleared")), "Atmosphere starts corrupted before Morgath defeated")
			GameStateStore.ref.set_flag(&"boss_morgath", true)
			atmo._sync_overlay_state()
			_assert(bool(g_ov.get("morgath_cleared")) and bool(glow_ov.get("morgath_cleared")), "Atmosphere clears reactively after Morgath defeated")
			GameStateStore.ref.set_flag(&"boss_morgath", false)
			GameStateStore.ref.set_flag(&"boss_witch", true)
			atmo._sync_overlay_state()
			_assert(bool(g_ov.get("morgath_cleared")) and bool(glow_ov.get("morgath_cleared")), "Atmosphere also clears reactively from gameplay flag boss_witch")
			GameStateStore.ref.set_flag(&"boss_morgath", prev_flag)
			GameStateStore.ref.set_flag(&"boss_witch", prev_witch)

	var sig_q_before: int = EventsBus.ref.visual_quality_changed.get_connections().size() if EventsBus.ref != null else 0
	var sig_t_before: int = EventsBus.ref.time_of_day_changed.get_connections().size() if EventsBus.ref != null else 0
	root.remove_child(swamp)
	swamp.free()
	var sig_q_after: int = EventsBus.ref.visual_quality_changed.get_connections().size() if EventsBus.ref != null else 0
	var sig_t_after: int = EventsBus.ref.time_of_day_changed.get_connections().size() if EventsBus.ref != null else 0
	_assert(sig_q_after <= sig_q_before, "Swamp teardown leaves 0 quality signal leaks (%d -> %d)" % [sig_q_before, sig_q_after])
	_assert(sig_t_after <= sig_t_before, "Swamp teardown leaves 0 time_of_day signal leaks (%d -> %d)" % [sig_t_before, sig_t_after])

	_finish()


func _finish() -> void:
	print_rich("=== test_swamp_redesign: %d lulus, %d gagal ===" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)

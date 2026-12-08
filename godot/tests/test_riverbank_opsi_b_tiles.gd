extends SceneTree
## Tes regresi implementasi Opsi B (Bantaran Sungai Curam 3/4 + Tebing Bertingkat + Dither Kedalaman Air):
## 1) Validasi dimensi lumina_tileset.png (256x304) & 0 piksel #000000 pada Baris 2 (kol 0..7) & Baris 14..18.
## 2) Validasi registrasi penuh Baris 14..18 pada lumina_overworld.tres.
## 3) Audit 9 peta luar: GroundTerrain/GroundEdge/GroundDeco utuh (R4/R19), 0 sabuk pasir datar tersisa di 7 wilayah hijau,
##    100% sel tepi air hijau memakai Baris 14..17 dengan alt=0 (0 FLIP_V), Baris 18 dither aktif, & salju/rawa tetap harmonis.
## 4) Validasi WaterShimmerLayer menyelaraskan buih tepat di kaki tebing curam (bukan di atas rumput/batu).

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("FAIL: " + msg)


func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	_test_tileset_png_and_atlas()
	_test_outdoor_maps_riverbank_opsi_b()
	_test_outdoor_border_alignment()
	_test_water_shimmer_steep_alignment()
	await _test_water_physics_layer_and_continuous_river()
	print_rich(
		"[color=%s]test_riverbank_opsi_b_tiles: %d passed, %d failed[/color]"
		% ["green" if _failed == 0 else "red", _passed, _failed]
	)
	quit(0 if _failed == 0 else 1)


func _test_tileset_png_and_atlas() -> void:
	var tex: Texture2D = ResourceLoader.load("res://assets/art/ground/lumina_tileset.png") as Texture2D
	_assert(tex != null, "lumina_tileset.png loads cleanly")
	if tex != null:
		var img: Image = tex.get_image()
		_assert(img.get_width() == 256 and img.get_height() == 304, "lumina_tileset.png is 256x304 (16x19 tiles)")
		var black_px: int = 0
		for y: int in range(32, 48):
			for x: int in range(0, 128):
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.05 and c.r8 == 0 and c.g8 == 0 and c.b8 == 0:
					black_px += 1
		for y: int in range(14 * 16, 19 * 16):
			for x: int in range(0, 256):
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.05 and c.r8 == 0 and c.g8 == 0 and c.b8 == 0:
					black_px += 1
		_assert(black_px == 0, "0 pure-black (#000000) pixels in Row 2 cliff & Rows 14..18 (got %d)" % black_px)

	var ts: TileSet = ResourceLoader.load("res://maps/tilesets/lumina_overworld.tres") as TileSet
	_assert(ts != null, "lumina_overworld.tres loads cleanly")
	if ts != null:
		var atlas: TileSetAtlasSource = ts.get_source(0) as TileSetAtlasSource
		_assert(atlas != null, "TileSetAtlasSource 0 present")
		if atlas != null:
			var missing: int = 0
			for x: int in range(1, 16):
				if not atlas.has_tile(Vector2i(x, 14)): missing += 1
				if not atlas.has_tile(Vector2i(x, 15)): missing += 1
				if not atlas.has_tile(Vector2i(x, 18)): missing += 1
			for x: int in range(0, 16):
				if not atlas.has_tile(Vector2i(x, 16)): missing += 1
			for x: int in range(0, 4):
				if not atlas.has_tile(Vector2i(x, 17)): missing += 1
			_assert(missing == 0, "All 65 Opsi B riverbank & water-depth atlas tiles registered (missing=%d)" % missing)


func _test_outdoor_maps_riverbank_opsi_b() -> void:
	var temperate: Array[String] = ["village", "lake", "meadow", "forest", "deepwood", "river", "road"]
	var special: Array[String] = ["snow", "swamp"]
	var total_steep: int = 0
	var total_dither: int = 0

	for rid: String in temperate:
		var ps: PackedScene = ResourceLoader.load("res://maps/%s.tscn" % rid) as PackedScene
		_assert(ps != null, "Map loads: " + rid)
		if ps == null:
			continue
		var mroot: Node2D = ps.instantiate() as Node2D
		var gt: TileMapLayer = mroot.get_node_or_null("GroundTerrain") as TileMapLayer
		var ge: TileMapLayer = mroot.get_node_or_null("GroundEdge") as TileMapLayer
		var gd: TileMapLayer = mroot.get_node_or_null("GroundDeco") as TileMapLayer
		_assert(gt != null and ge != null and gd != null, "%s keeps GroundTerrain/GroundEdge/GroundDeco (R4/R19)" % rid)
		if gt == null or ge == null:
			mroot.free()
			continue

		var sand_left: int = 0
		var bad_flip: int = 0
		var legacy_row5: int = 0
		var steep_cnt: int = 0
		var dither_cnt: int = 0
		for c: Vector2i in gt.get_used_cells():
			var ac: Vector2i = gt.get_cell_atlas_coords(c)
			if ac.y == 0 and ac.x >= 8 and ac.x < 12:
				sand_left += 1
			if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
				var eac: Vector2i = ge.get_cell_atlas_coords(c)
				if eac.y == 5:
					legacy_row5 += 1
				elif eac.y >= 14 and eac.y <= 17:
					steep_cnt += 1
					if ge.get_cell_alternative_tile(c) != 0:
						bad_flip += 1
				elif eac.y == 18:
					dither_cnt += 1

		total_steep += steep_cnt
		total_dither += dither_cnt
		_assert(sand_left == 0, "%s: 0 flat sand collar left on GroundTerrain (got %d)" % [rid, sand_left])
		_assert(legacy_row5 == 0, "%s: 0 legacy Row 5 water edges left (got %d)" % [rid, legacy_row5])
		_assert(bad_flip == 0, "%s: 0 flipped steep riverbank tiles (got %d)" % [rid, bad_flip])
		if rid == "river" or rid == "lake" or rid == "forest":
			_assert(steep_cnt > 20, "%s has steep Opsi B riverbank tiles (got %d)" % [rid, steep_cnt])
		mroot.free()

	_assert(total_steep > 200, "Temperate world has rich steep Opsi B riverbanks (total=%d)" % total_steep)
	_assert(total_dither > 40, "Deep-water Bayer dither transitions active across rivers/lakes (total=%d)" % total_dither)

	for srid: String in special:
		var sps: PackedScene = ResourceLoader.load("res://maps/%s.tscn" % srid) as PackedScene
		_assert(sps != null, "Special biome loads: " + srid)
		if sps == null:
			continue
		var sroot: Node2D = sps.instantiate() as Node2D
		var sgt: TileMapLayer = sroot.get_node_or_null("GroundTerrain") as TileMapLayer
		var sge: TileMapLayer = sroot.get_node_or_null("GroundEdge") as TileMapLayer
		_assert(sgt != null and sge != null, "%s keeps GroundTerrain/GroundEdge" % srid)
		var green_leak: int = 0
		if sge != null:
			for c: Vector2i in sge.get_used_cells():
				var eac: Vector2i = sge.get_cell_atlas_coords(c)
				if eac.y >= 14 and eac.y <= 17:
					green_leak += 1
		_assert(green_leak == 0, "%s: 0 bright-green steep grass banks leaking onto snow/swamp (got %d)" % [srid, green_leak])
		sroot.free()


func _test_outdoor_border_alignment() -> void:
	var out_ids: Array[String] = ["village", "lake", "river", "forest", "deepwood", "snow", "meadow", "swamp", "road"]
	var out_grids: Dictionary = {}
	for rid: String in out_ids:
		var mps: PackedScene = ResourceLoader.load("res://maps/%s.tscn" % rid) as PackedScene
		if mps == null:
			continue
		var mr: Node2D = mps.instantiate() as Node2D
		var gt: TileMapLayer = mr.get_node_or_null("GroundTerrain") as TileMapLayer
		var gmap: Dictionary = {}
		if gt != null:
			for cell: Vector2i in gt.get_used_cells():
				var ac: Vector2i = gt.get_cell_atlas_coords(cell)
				var k: int = 0
				if ac.y == 0:
					k = 0 if ac.x < 4 else (1 if ac.x < 8 else (2 if ac.x < 12 else 3))
				elif ac.y == 1:
					k = 4 if ac.x < 4 else (5 if ac.x < 8 else (6 if ac.x < 12 else 3))
				elif ac.y == 9:
					k = 4
				gmap[cell] = k
		out_grids[rid] = gmap
		mr.free()

	var mismatches: int = 0
	for i: int in out_ids.size():
		var a: String = out_ids[i]
		var ra: Rect2i = (WorldLayout.REGIONS[StringName(a)] as Dictionary)["rect"] as Rect2i
		for j: int in range(i + 1, out_ids.size()):
			var b: String = out_ids[j]
			var rb: Rect2i = (WorldLayout.REGIONS[StringName(b)] as Dictionary)["rect"] as Rect2i
			var ox0: int = maxi(ra.position.x, rb.position.x)
			var ox1: int = mini(ra.end.x, rb.end.x)
			var oy0: int = maxi(ra.position.y, rb.position.y)
			var oy1: int = mini(ra.end.y, rb.end.y)
			if ox1 - ox0 >= 32 and (ra.end.y == rb.position.y or rb.end.y == ra.position.y):
				var t_id: String = a if ra.end.y == rb.position.y else b
				var b_id: String = b if ra.end.y == rb.position.y else a
				var rt: Rect2i = (WorldLayout.REGIONS[StringName(t_id)] as Dictionary)["rect"] as Rect2i
				var rbt: Rect2i = (WorldLayout.REGIONS[StringName(b_id)] as Dictionary)["rect"] as Rect2i
				var g1: Dictionary = out_grids[t_id] as Dictionary
				var g2: Dictionary = out_grids[b_id] as Dictionary
				var th: int = rt.size.y / 16
				for gx: int in range(ox0, ox1, 16):
					if int(g1.get(Vector2i((gx - rt.position.x) / 16, th - 1), -1)) != int(g2.get(Vector2i((gx - rbt.position.x) / 16, 0), -1)):
						mismatches += 1
			elif oy1 - oy0 >= 32 and (ra.end.x == rb.position.x or rb.end.x == ra.position.x):
				var l_id: String = a if ra.end.x == rb.position.x else b
				var r_id: String = b if ra.end.x == rb.position.x else a
				var rl: Rect2i = (WorldLayout.REGIONS[StringName(l_id)] as Dictionary)["rect"] as Rect2i
				var rr: Rect2i = (WorldLayout.REGIONS[StringName(r_id)] as Dictionary)["rect"] as Rect2i
				var gl: Dictionary = out_grids[l_id] as Dictionary
				var gr: Dictionary = out_grids[r_id] as Dictionary
				var lw: int = rl.size.x / 16
				for gy: int in range(oy0, oy1, 16):
					if int(gl.get(Vector2i(lw - 1, (gy - rl.position.y) / 16), -1)) != int(gr.get(Vector2i(0, (gy - rr.position.y) / 16), -1)):
						mismatches += 1
	_assert(mismatches == 0, "All 12 shared outdoor region borders align with 0 tile seam mismatches (got %d)" % mismatches)


func _test_water_shimmer_steep_alignment() -> void:
	var ps: PackedScene = ResourceLoader.load("res://maps/river.tscn") as PackedScene
	_assert(ps != null, "river.tscn loads for WaterShimmerLayer check")
	if ps == null:
		return
	var rroot: Node2D = ps.instantiate() as Node2D
	var gt: TileMapLayer = rroot.get_node_or_null("GroundTerrain") as TileMapLayer
	var ge: TileMapLayer = rroot.get_node_or_null("GroundEdge") as TileMapLayer
	var shimmer: WaterShimmerLayer = WaterShimmerLayer.new()
	rroot.add_child(shimmer)
	shimmer.setup_from_terrain_layer(gt)

	_assert(shimmer._shore_p0.size() > 0, "WaterShimmerLayer builds shore foam on river.tscn")
	var bad_north_foam: int = 0
	for i: int in shimmer._shore_p0.size():
		var n: Vector2 = shimmer._shore_n[i]
		if n.y > 0.5:
			# North bank foam (facing South into water): must sit at cliff foot (local y >= 9.0), NEVER at y=2.5!
			var local_y: float = fposmod(shimmer._shore_p0[i].y, 16.0)
			if local_y < 8.5:
				bad_north_foam += 1
	_assert(bad_north_foam == 0, "0 north shore foam lines overlapping dry steep cliff face (got %d)" % bad_north_foam)

	var bad_sparkle_on_cliff: int = 0
	if ge != null:
		for sp: Vector2 in shimmer._sparkle_pos:
			var c: Vector2i = Vector2i(floori(sp.x / 16.0), floori(sp.y / 16.0))
			var eac: Vector2i = ge.get_cell_atlas_coords(c)
			if eac.y >= 14 and eac.y <= 17:
				bad_sparkle_on_cliff += 1
	_assert(bad_sparkle_on_cliff == 0, "0 water sparkles blinking on top of steep riverbank tiles (got %d)" % bad_sparkle_on_cliff)

	rroot.free()


func _test_water_physics_layer_and_continuous_river() -> void:
	# 1) Verifikasi pemisahan Physics Layer Air (Layer 8 = bit 128) pada lumina_overworld.tres
	var ts: TileSet = ResourceLoader.load("res://maps/tilesets/lumina_overworld.tres") as TileSet
	_assert(ts != null and ts.get_physics_layers_count() >= 2, "lumina_overworld.tres exposes 2 physics layers (world=1, water=128)")
	if ts != null and ts.get_physics_layers_count() >= 2:
		_assert(ts.get_physics_layer_collision_layer(0) == 1, "Physics layer 0 is world (bit 1)")
		_assert(ts.get_physics_layer_collision_layer(1) == 128, "Physics layer 1 is water (bit 128)")
		var atlas: TileSetAtlasSource = ts.get_source(0) as TileSetAtlasSource
		var bad_water_phys: int = 0
		for y: int in 2:
			for x: int in range(12, 16):
				var td: TileData = atlas.get_tile_data(Vector2i(x, y), 0)
				if td.get_collision_polygons_count(0) != 0 or td.get_collision_polygons_count(1) != 1:
					bad_water_phys += 1
		_assert(bad_water_phys == 0, "All 8 water tiles use ONLY physics_layer 1 (water=128) (bad=%d)" % bad_water_phys)
		var cliff_td: TileData = atlas.get_tile_data(Vector2i(0, 2), 0)
		_assert(cliff_td.get_collision_polygons_count(0) == 1 and cliff_td.get_collision_polygons_count(1) == 0, "Cliff tiles stay on physics_layer 0 (world=1) to block projectiles")

	# 2) Verifikasi mask kolisi karakter darat (memuat bit 128) vs proyektil (bebas bit 128)
	var pl_ps: PackedScene = ResourceLoader.load("res://systems/player/player.tscn") as PackedScene
	var en_ps: PackedScene = ResourceLoader.load("res://systems/enemies/enemy_base.tscn") as PackedScene
	var npc_ps: PackedScene = ResourceLoader.load("res://systems/npc/npc.tscn") as PackedScene
	var ani_ps: PackedScene = ResourceLoader.load("res://systems/world/ambient_animal.tscn") as PackedScene
	var proj_ps: PackedScene = ResourceLoader.load("res://systems/combat/projectile.tscn") as PackedScene
	var pl_n: CharacterBody2D = pl_ps.instantiate() as CharacterBody2D
	var en_n: CharacterBody2D = en_ps.instantiate() as CharacterBody2D
	var npc_n: CharacterBody2D = npc_ps.instantiate() as CharacterBody2D
	var ani_n: CharacterBody2D = ani_ps.instantiate() as CharacterBody2D
	var pr_n: Area2D = proj_ps.instantiate() as Area2D
	_assert((pl_n.collision_mask & 128) != 0 and (pl_n.collision_mask & 1) != 0, "Player collides with both world(1) and water(128)")
	_assert((en_n.collision_mask & 128) != 0 and (en_n.collision_mask & 1) != 0, "EnemyBase collides with both world(1) and water(128)")
	_assert((npc_n.collision_mask & 128) != 0 and (npc_n.collision_mask & 1) != 0, "NpcActor collides with both world(1) and water(128)")
	_assert((ani_n.collision_mask & 128) != 0 and (ani_n.collision_mask & 1) != 0, "AmbientAnimal collides with both world(1) and water(128)")
	_assert((pr_n.collision_mask & 128) == 0 and (pr_n.collision_mask & 1) != 0, "Projectile flies over water(128) while colliding with world(1)")
	pl_n.free()
	en_n.free()
	npc_n.free()
	ani_n.free()
	pr_n.free()

	# 3) Verifikasi saluran sungai forest <-> river menyambung mulus + proyektil nyata melintasi air sungai!
	var f_ps: PackedScene = ResourceLoader.load("res://maps/forest.tscn") as PackedScene
	var froot: Node2D = f_ps.instantiate() as Node2D
	root.add_child(froot)
	var fgt: TileMapLayer = froot.get_node("GroundTerrain") as TileMapLayer
	var broken_cells: int = 0
	for ty: int in [36, 37]:
		for tx: int in range(66, 80):
			var ac: Vector2i = fgt.get_cell_atlas_coords(Vector2i(tx, ty))
			if not (ac.x >= 12 and (ac.y == 0 or ac.y == 1)):
				broken_cells += 1
	_assert(broken_cells == 0, "Forest <-> River channel ty=36..37 tx=66..79 is 100%% continuous water (broken=%d)" % broken_cells)
	var orphan_ac: Vector2i = fgt.get_cell_atlas_coords(Vector2i(79, 54))
	_assert(orphan_ac.x < 12, "Forest orphan water dot (79,54) cleaned to grass")

	var archer: Node2D = froot.get_node_or_null("YSorted/ArcherF2") as Node2D
	_assert(archer != null, "ArcherF2 exists in forest.tscn")
	if archer != null:
		var a_cell: Vector2i = fgt.local_to_map(fgt.to_local(archer.position))
		var a_ac: Vector2i = fgt.get_cell_atlas_coords(a_cell)
		_assert(a_ac.x < 12, "ArcherF2 stands cleanly on dry ground (not inside connected river)")

	# Simulasi fisika nyata: panah musuh (mask=3) meluncur melintasi saluran air (y=584, tx=66..76)
	var arrow: Projectile = proj_ps.instantiate() as Projectile
	arrow.position = Vector2(1072.0, 584.0)
	arrow.direction = Vector2.RIGHT
	arrow.speed = 180.0
	arrow.kind = &"arrow"
	arrow.collision_layer = 32
	arrow.collision_mask = 3
	froot.add_child(arrow)
	for _f: int in 16:
		await physics_frame
	_assert(is_instance_valid(arrow) and not arrow._exploded and arrow.position.x > 1110.0, "Live physics: enemy arrow flies uninterrupted over river water")
	if is_instance_valid(arrow):
		arrow.queue_free()
	froot.queue_free()
	await process_frame

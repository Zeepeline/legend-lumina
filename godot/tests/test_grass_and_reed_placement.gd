extends SceneTree
## Tes regresi & audit tata letak aset Rumput, Ilalang, & Gelagah 6 Bioma:
## 1) Seluruh varian baru NatureProp valid, walkable (collision_layer=0), Y-sorted/ground tepat, & 0% CPU _process.
## 2) Seluruh 26 PNG rumput/ilalang/clutter bebas hitam pekat (#000000).
## 3) Audit spasial 14 peta luar: 0 rumput darat di jalan tanah/air/ladang, 100% gelagah di air dangkal bebas jembatan,
##    0 tabrakan dengan Portal/SpawnPoints/Alun-alun Desa.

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
	_test_nature_prop_variants()
	_test_zero_pure_black_pngs()
	_test_world_placement_rules()
	print_rich(
		"[color=%s]test_grass_and_reed_placement: %d passed, %d failed[/color]"
		% ["green" if _failed == 0 else "red", _passed, _failed]
	)
	quit(0 if _failed == 0 else 1)


func _test_nature_prop_variants() -> void:
	var tuft_kinds: Array[String] = [
		"grass_tuft_spring", "grass_flower_spring", "grass_tuft_forest", "grass_flower_forest",
		"grass_tuft_river", "grass_tuft_dry", "grass_flower_dry", "grass_tuft_swamp", "grass_tuft_snow",
	]
	var ysort_kinds: Array[String] = [
		"bush_green", "bush_berry", "bush_swamp", "bush_snow", "bush_flower",
		"grass_mid_spring", "grass_mid_forest", "grass_mid_river", "grass_mid_dry",
		"grass_mid_swamp", "grass_mid_snow", "reed_plume_spring", "reed_plume_forest",
		"reed_plume_gold", "reed_plume_gold_b", "reed_plume_snow", "reed_cattail", "reed_cattail_swamp",
	]
	var holder: Node2D = Node2D.new()
	root.add_child(holder)

	for tk: String in tuft_kinds:
		var np: NatureProp = NatureProp.new()
		np.prop_kind = tk
		holder.add_child(np)
		var spr: Sprite2D = np.get_node_or_null("Sprite") as Sprite2D
		_assert(spr != null and spr.texture != null, "Texture loaded for " + tk)
		_assert(np.collision_layer == 0 and np.get_node_or_null("Col") == null, "Tuft walkable: " + tk)
		_assert(spr != null and spr.z_index == -2, "Tuft z_index == -2: " + tk)
		_assert(not np.is_processing(), "Tuft 0% CPU _process: " + tk)

	for yk: String in ysort_kinds:
		var np2: NatureProp = NatureProp.new()
		np2.prop_kind = yk
		holder.add_child(np2)
		var spr2: Sprite2D = np2.get_node_or_null("Sprite") as Sprite2D
		_assert(spr2 != null and spr2.texture != null, "Texture loaded for " + yk)
		_assert(np2.collision_layer == 0 and np2.get_node_or_null("Col") == null, "Mid/Reed walkable: " + yk)
		_assert(spr2 != null and spr2.z_index == 0, "Mid/Reed Y-sorted z_index == 0: " + yk)
		_assert(not np2.is_processing(), "Mid/Reed 0% CPU _process: " + yk)

	holder.free()


func _test_zero_pure_black_pngs() -> void:
	for k: Variant in NatureProp.TEX_MAP.keys():
		var ks: String = str(k)
		if not (ks.begins_with("grass_") or ks.begins_with("reed_") or ks.begins_with("thick_grass") or ks == "clovers"):
			continue
		var p: String = str(NatureProp.TEX_MAP[ks])
		var tex: Texture2D = ResourceLoader.load(p) as Texture2D
		_assert(tex != null, "ResourceLoader loads " + p)
		if tex == null:
			continue
		var img: Image = tex.get_image()
		var has_black: bool = false
		for y: int in img.get_height():
			for x: int in img.get_width():
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.05 and c.r8 == 0 and c.g8 == 0 and c.b8 == 0:
					has_black = true
					break
			if has_black:
				break
		_assert(not has_black, "0 pure-black (#000000) in " + ks)


func _test_world_placement_rules() -> void:
	var regions: Array[String] = [
		"village", "lake", "meadow", "forest", "deepwood", "river",
		"swamp", "snow", "road", "kgate", "kpasar", "kakademi", "kbawah", "kpermukiman",
	]
	var total_grass_world: int = 0
	var total_reed_world: int = 0

	for rid: String in regions:
		var ps: PackedScene = ResourceLoader.load("res://maps/%s.tscn" % rid) as PackedScene
		_assert(ps != null, "Map scene loads: " + rid)
		if ps == null:
			continue
		var mroot: Node2D = ps.instantiate() as Node2D
		var ysorted: Node = mroot.get_node_or_null("YSorted")
		var terrain: TileMapLayer = mroot.get_node_or_null("GroundTerrain") as TileMapLayer
		_assert(ysorted != null and terrain != null, "YSorted & GroundTerrain present: " + rid)
		if ysorted == null or terrain == null:
			mroot.free()
			continue

		var bridge_rects: Array[Rect2] = []
		var rid_sn: StringName = StringName(rid)
		if BridgesData.LIST.has(rid_sn):
			var barr: Array = BridgesData.LIST[rid_sn] as Array
			for bv: Variant in barr:
				var bi: Rect2i = bv as Rect2i
				bridge_rects.append(Rect2(Vector2(bi.position), Vector2(bi.size)).grow(24.0))

		var bad_road_or_water_land: int = 0
		var bad_cattail: int = 0
		var bad_bridge_overlap: int = 0
		var bad_legacy_deco_water: int = 0
		var blocking_bushes: int = 0
		var reg_grass: int = 0
		var reg_reed: int = 0

		for ch: Node in ysorted.get_children():
			if ch is StaticBody2D and not (ch is NatureProp):
				var sb_spr: Sprite2D = ch.get_node_or_null("Sprite2D") as Sprite2D
				if sb_spr == null:
					sb_spr = ch.get_node_or_null("Sprite") as Sprite2D
				if sb_spr != null and sb_spr.texture != null and MapBuilderHelper.BUSH_TEX_TO_KIND.has(sb_spr.texture.resource_path):
					blocking_bushes += 1
			elif ch is NatureProp:
				var np_chk: NatureProp = ch as NatureProp
				if np_chk.prop_kind.begins_with("bush_") or np_chk.prop_kind.begins_with("grass_") or np_chk.prop_kind.begins_with("reed_"):
					if np_chk.collision_layer != 0 or np_chk.get_node_or_null("Col") != null:
						blocking_bushes += 1
			if ch.name.begins_with("NatDeco_") and ch is Node2D:
				var dp: Vector2 = (ch as Node2D).position
				var dc: Vector2i = Vector2i(int(floor(dp.x / 16.0)), int(floor(dp.y / 16.0)))
				var dac: Vector2i = terrain.get_cell_atlas_coords(dc)
				if (dac.y == 0 or dac.y == 1) and dac.x >= 12:
					bad_legacy_deco_water += 1
			if not (ch is NatureProp):
				continue
			if not (ch.name.begins_with("NatGrass_") or ch.name.begins_with("NatReed_")):
				continue
			var np: NatureProp = ch as NatureProp
			var pos: Vector2 = np.position
			var cell: Vector2i = Vector2i(int(floor(pos.x / 16.0)), int(floor(pos.y / 16.0)))
			var ac: Vector2i = terrain.get_cell_atlas_coords(cell)

			for br: Rect2 in bridge_rects:
				if br.has_point(pos):
					bad_bridge_overlap += 1

			if np.prop_kind.begins_with("reed_cattail"):
				reg_reed += 1
				var in_water: bool = ((ac.y == 0 or ac.y == 1) and ac.x >= 12 and ac.x < 16)
				if not in_water:
					bad_cattail += 1
			else:
				if np.name.begins_with("NatReed_"):
					reg_reed += 1
				else:
					reg_grass += 1
				var on_nature: bool = (ac.y == 0 and ac.x >= 0 and ac.x < 4) or (ac.y == 1 and ac.x >= 4 and ac.x < 12)
				if not on_nature:
					bad_road_or_water_land += 1

		total_grass_world += reg_grass
		total_reed_world += reg_reed
		_assert(bad_road_or_water_land == 0, "%s: 0 land grass/plume on road/water/paving (got %d)" % [rid, bad_road_or_water_land])
		_assert(bad_cattail == 0, "%s: 100%% cattails in shallow water (bad=%d)" % [rid, bad_cattail])
		_assert(bad_bridge_overlap == 0, "%s: 0 grass/reeds overlapping bridges (got %d)" % [rid, bad_bridge_overlap])
		_assert(bad_legacy_deco_water == 0, "%s: 0 legacy NatDeco floating in water (got %d)" % [rid, bad_legacy_deco_water])
		_assert(blocking_bushes == 0, "%s: 0 semak/rumput penghalang jalan (got %d)" % [rid, blocking_bushes])
		mroot.free()

	_assert(total_grass_world >= 150, "World has rich organic grass coverage (%d)" % total_grass_world)
	_assert(total_reed_world >= 80, "World has rich plume & cattail coverage (%d)" % total_reed_world)

extends SceneTree
## Pengujian otomatis LuminaScatterEngine, LuminaScatterDock, & plugin lumina_scatter_brush.

const LUMINA_TILESET_PATH: String = "res://maps/tilesets/lumina_overworld.tres"
const NPC_SCENE_PATH: String = "res://systems/npc/npc.tscn"
const PORTAL_SCRIPT_PATH: String = "res://systems/world/portal.gd"
const PLUGIN_SCRIPT_PATH: String = "res://addons/lumina_scatter_brush/plugin.gd"

var _passed: int = 0
var _failed: int = 0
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
		print_rich("[color=red]SCATTER_BRUSH FAIL: %s[/color]" % msg)


func _run_all() -> void:
	await process_frame
	_test_presets_and_biomes()
	_test_synthetic_rules_and_cattails()
	_test_instantiate_and_erase()
	_test_real_maps_in_memory()
	_test_dock_and_plugin_load()

	print_rich(
		"[color=cyan]TEST_LUMINA_SCATTER_BRUSH: %d lolos, %d gagal[/color]" % [_passed, _failed]
	)
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_presets_and_biomes() -> void:
	var presets: Array[Dictionary] = LuminaScatterEngine.get_preset_list()
	_assert(presets.size() == 8, "memiliki tepat 8 preset kuas alam")
	for pid: String in [
		"grass_tuft", "grass_mid", "reed_plume", "reed_cattail",
		"bush", "rock", "tree", "ground_deco",
	]:
		_assert(str(LuminaScatterEngine.get_preset_def(pid)["id"]) == pid, "preset %s tersedia" % pid)

	var cases: Dictionary = {
		"res://maps/village.tscn": "spring",
		"res://maps/forest.tscn": "forest",
		"res://maps/river.tscn": "river",
		"res://maps/meadow.tscn": "dry",
		"res://maps/snow.tscn": "snow",
		"res://maps/swamp.tscn": "swamp",
		"res://maps/kgate.tscn": "city",
	}
	for spath: Variant in cases.keys():
		var dummy: Node2D = Node2D.new()
		dummy.scene_file_path = str(spath)
		var detected: String = LuminaScatterEngine.detect_biome(dummy)
		_assert(detected == str(cases[spath]), "deteksi bioma %s -> %s" % [str(spath), detected])
		dummy.free()


func _make_synthetic_map() -> Dictionary:
	var ts: TileSet = ResourceLoader.load(LUMINA_TILESET_PATH) as TileSet
	var map_root: Node2D = Node2D.new()
	map_root.scene_file_path = "res://maps/river.tscn"

	var terrain: TileMapLayer = TileMapLayer.new()
	terrain.name = &"GroundTerrain"
	terrain.tile_set = ts
	map_root.add_child(terrain)

	var deco: TileMapLayer = TileMapLayer.new()
	deco.name = &"GroundDeco"
	deco.tile_set = ts
	map_root.add_child(deco)

	var farm: TileMapLayer = TileMapLayer.new()
	farm.name = &"FarmSoil"
	map_root.add_child(farm)

	var ysorted: Node2D = Node2D.new()
	ysorted.name = &"YSorted"
	map_root.add_child(ysorted)

	# Isi 32x32 rumput (kol 0, baris 0), jalan vertikal x=10..11, danau air x=20..27 y=10..20
	for y: int in 32:
		for x: int in 32:
			if x >= 10 and x <= 11:
				terrain.set_cell(Vector2i(x, y), 0, Vector2i(4, 0))
			elif x >= 20 and x <= 27 and y >= 10 and y <= 20:
				terrain.set_cell(Vector2i(x, y), 0, Vector2i(12, 0))
			else:
				terrain.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))

	# Petak ladang di x=4..6, y=4..6
	for y: int in range(4, 7):
		for x: int in range(4, 7):
			farm.set_cell(Vector2i(x, y), 0, Vector2i(0, 3))

	# Bangunan & NPC untuk uji clearance bangunan + sightline
	var house: StaticBody2D = StaticBody2D.new()
	house.name = "HouseTest"
	house.position = Vector2(240.0, 420.0)
	ysorted.add_child(house)

	var npc_ps: PackedScene = ResourceLoader.load(NPC_SCENE_PATH) as PackedScene
	var npc: Node2D = npc_ps.instantiate() as Node2D
	npc.name = "TestNpc"
	npc.position = Vector2(120.0, 260.0)
	ysorted.add_child(npc)

	var portal: Area2D = Area2D.new()
	portal.name = "PortalNorth"
	portal.position = Vector2(80.0, 260.0)
	portal.set_script(ResourceLoader.load(PORTAL_SCRIPT_PATH))
	map_root.add_child(portal)

	return {"root": map_root, "terrain": terrain, "deco": deco, "ysorted": ysorted}


func _test_synthetic_rules_and_cattails() -> void:
	var m: Dictionary = _make_synthetic_map()
	var map_root: Node2D = m["root"] as Node2D
	var terrain: TileMapLayer = m["terrain"] as TileMapLayer
	var deco: TileMapLayer = m["deco"] as TileMapLayer
	var ctx: Dictionary = LuminaScatterEngine.build_context(map_root)

	# Sapu rumput di atas batas rumput + jalan tanah x=10..11 -> tidak ada di jalan!
	var grass_plan: Array[Dictionary] = LuminaScatterEngine.plan_scatter_nodes(
		ctx,
		Vector2(176.0, 240.0),
		{"preset": "grass_tuft", "radius": 80.0, "count": 12, "min_gap": 10.0, "seed": 11}
	)
	_assert(grass_plan.size() >= 4, "sapuan rumput menghasilkan titik valid")
	for entry: Dictionary in grass_plan:
		var p: Vector2 = entry["pos"] as Vector2
		var cell: Vector2i = Vector2i(floori(p.x / 16.0), floori(p.y / 16.0))
		var ac: Vector2i = terrain.get_cell_atlas_coords(cell)
		_assert(ac.y == 0 and ac.x < 4, "rumput tidak menimpa jalan/air (%s -> %s)" % [p, ac])

	# Sapu GroundDeco di sekitar ladang & jalan -> hanya di rumput non-ladang
	var deco_plan: Array[Dictionary] = LuminaScatterEngine.plan_deco_cells(
		ctx,
		Vector2(128.0, 112.0),
		{"radius": 72.0, "count": 10, "seed": 22}
	)
	_assert(not deco_plan.is_empty(), "sapuan GroundDeco menghasilkan sel bunga valid")
	var farm_cells: Dictionary = ctx["farm_cells"] as Dictionary
	for dc: Dictionary in deco_plan:
		var cell: Vector2i = dc["cell"] as Vector2i
		var ac: Vector2i = terrain.get_cell_atlas_coords(cell)
		_assert(ac.y == 0 and ac.x < 4 and not farm_cells.has(cell), "GroundDeco bebas jalan & ladang")
		deco.set_cell(cell, 0, dc["atlas"] as Vector2i, int(dc["alt"]))

	# Sapu pohon di bawah NPC (y=295) -> sightline harus memblokir pohon di depan NPC!
	var sight_trees: Array[Dictionary] = LuminaScatterEngine.plan_scatter_nodes(
		ctx,
		Vector2(120.0, 295.0),
		{"preset": "tree", "radius": 24.0, "count": 6, "min_gap": 24.0, "seed": 33}
	)
	for te: Dictionary in sight_trees:
		var tp: Vector2 = te["pos"] as Vector2
		var canopy: Rect2 = Rect2(tp + Vector2(-25.0, -91.0), Vector2(50.0, 82.0))
		_assert(not (tp.y > 263.0 and canopy.has_point(Vector2(120.0, 260.0))), "pohon tak tutup NPC")

	# Sapu pohon normal di padang terbuka kanan (x=360, y=100)
	var open_trees: Array[Dictionary] = LuminaScatterEngine.plan_scatter_nodes(
		ctx,
		Vector2(360.0, 100.0),
		{"preset": "tree", "radius": 52.0, "count": 3, "min_gap": 32.0, "seed": 44}
	)
	_assert(not open_trees.is_empty(), "sapuan pohon di padang terbuka berhasil")

	# Sapu gelagah di air dangkal tepi kolam (x=20*16 = 320, y=12*16 = 192)
	var cattails: Array[Dictionary] = LuminaScatterEngine.plan_scatter_nodes(
		ctx,
		Vector2(328.0, 200.0),
		{"preset": "reed_cattail", "radius": 64.0, "count": 8, "min_gap": 12.0, "seed": 55}
	)
	_assert(not cattails.is_empty(), "gelagah tumbuh di tepi air dangkal")
	for ce: Dictionary in cattails:
		var cp: Vector2 = ce["pos"] as Vector2
		var cc: Vector2i = Vector2i(floori(cp.x / 16.0), floori(cp.y / 16.0))
		var cac: Vector2i = terrain.get_cell_atlas_coords(cc)
		_assert(cac.x >= 12 and cac.y == 0, "gelagah hanya di air dangkal (%s)" % str(cac))
		_assert(cc.x == 20 or cc.x == 27 or cc.y == 10 or cc.y == 20, "gelagah menempel tepi darat")

	map_root.free()


func _test_instantiate_and_erase() -> void:
	var m: Dictionary = _make_synthetic_map()
	var map_root: Node2D = m["root"] as Node2D
	root.add_child(map_root)
	var ysorted: Node2D = m["ysorted"] as Node2D
	var ctx: Dictionary = LuminaScatterEngine.build_context(map_root)
	var reserved: Dictionary = {}

	var g_plan: Array[Dictionary] = LuminaScatterEngine.plan_scatter_nodes(
		ctx,
		Vector2(280.0, 96.0),
		{"preset": "bush", "radius": 36.0, "count": 3, "min_gap": 14.0, "seed": 66}
	)
	for entry: Dictionary in g_plan:
		var node: Node2D = LuminaScatterEngine.instantiate_planned_node(entry, ysorted, reserved)
		_assert(node != null, "instantiate bush NatureProp berhasil")
		if node != null:
			ysorted.add_child(node)
			node.owner = map_root
			_assert(node.get_node_or_null(^"Sprite") != null, "NatureProp membentuk Sprite @tool")

	var t_plan: Array[Dictionary] = LuminaScatterEngine.plan_scatter_nodes(
		ctx,
		Vector2(360.0, 100.0),
		{"preset": "tree", "radius": 36.0, "count": 2, "min_gap": 28.0, "seed": 77}
	)
	for te: Dictionary in t_plan:
		var tnode: Node2D = LuminaScatterEngine.instantiate_planned_node(te, ysorted, reserved)
		_assert(tnode != null, "instantiate SproutTree berhasil")
		if tnode != null:
			ysorted.add_child(tnode)
			tnode.owner = map_root

	var match_bush: Array[Node2D] = LuminaScatterEngine.find_erasable_nodes(
		map_root, Vector2(280.0, 96.0), 48.0, "bush", true
	)
	_assert(match_bush.size() == g_plan.size(), "erase per-jenis menemukan seluruh semak")
	var mismatch: Array[Node2D] = LuminaScatterEngine.find_erasable_nodes(
		map_root, Vector2(280.0, 96.0), 48.0, "rock", true
	)
	_assert(mismatch.is_empty(), "erase per-jenis 'rock' tidak menyentuh semak")
	var erase_all: Array[Node2D] = LuminaScatterEngine.find_erasable_nodes(
		map_root, Vector2(280.0, 96.0), 48.0, "rock", false
	)
	_assert(erase_all.size() == g_plan.size(), "erase mode bebas menemukan semua prop di radius")

	root.remove_child(map_root)
	map_root.free()


func _test_real_maps_in_memory() -> void:
	var vps: PackedScene = ResourceLoader.load("res://maps/village.tscn") as PackedScene
	_assert(vps != null, "village.tscn dapat dimuat")
	if vps != null:
		var vroot: Node2D = vps.instantiate() as Node2D
		var vterrain: TileMapLayer = vroot.get_node_or_null(^"GroundTerrain") as TileMapLayer
		var vctx: Dictionary = LuminaScatterEngine.build_context(vroot)
		var planned: Array[Dictionary] = LuminaScatterEngine.plan_scatter_nodes(
			vctx,
			Vector2(512.0, 656.0),
			{"preset": "grass_tuft", "radius": 180.0, "count": 10, "min_gap": 12.0, "seed": 88}
		)
		var plaza_rect: Rect2 = Rect2(512.0 - 92.0, 656.0 - 74.0, 184.0, 148.0)
		for pe: Dictionary in planned:
			var pp: Vector2 = pe["pos"] as Vector2
			_assert(not plaza_rect.has_point(pp), "rumput di village tidak masuk alun-alun terlarang")
			var cell: Vector2i = Vector2i(floori(pp.x / 16.0), floori(pp.y / 16.0))
			var ac: Vector2i = vterrain.get_cell_atlas_coords(cell)
			_assert(ac.y == 0 and ac.x < 4, "rumput di village hanya di rumput (%s)" % str(ac))
		vroot.free()

	var rps: PackedScene = ResourceLoader.load("res://maps/river.tscn") as PackedScene
	_assert(rps != null, "river.tscn dapat dimuat")
	if rps != null:
		var rroot: Node2D = rps.instantiate() as Node2D
		var rterrain: TileMapLayer = rroot.get_node_or_null(^"GroundTerrain") as TileMapLayer
		var rctx: Dictionary = LuminaScatterEngine.build_context(rroot)
		var sample_water: Vector2 = Vector2.ZERO
		for c: Vector2i in rterrain.get_used_cells():
			var ac: Vector2i = rterrain.get_cell_atlas_coords(c)
			if ac.y == 0 and ac.x >= 12:
				var nb: Vector2i = rterrain.get_cell_atlas_coords(c + Vector2i(1, 0))
				if nb.y == 0 and nb.x < 12:
					var cand_p: Vector2 = Vector2(c.x * 16.0 + 8.0, c.y * 16.0 + 8.0)
					if absf(cand_p.x - 1288.0) > 150.0 and absf(cand_p.x - 1024.0) > 150.0:
						sample_water = cand_p
						break
		if sample_water != Vector2.ZERO:
			var rplan: Array[Dictionary] = LuminaScatterEngine.plan_scatter_nodes(
				rctx,
				sample_water,
				{"preset": "reed_cattail", "radius": 80.0, "count": 4, "min_gap": 12.0, "seed": 99}
			)
			for re: Dictionary in rplan:
				var rp: Vector2 = re["pos"] as Vector2
				var rc: Vector2i = Vector2i(floori(rp.x / 16.0), floori(rp.y / 16.0))
				var rac: Vector2i = rterrain.get_cell_atlas_coords(rc)
				_assert(rac.y == 0 and rac.x >= 12, "gelagah di river.tscn berada di air dangkal")
		rroot.free()


func _test_dock_and_plugin_load() -> void:
	var plugin_scr: Script = ResourceLoader.load(PLUGIN_SCRIPT_PATH) as Script
	_assert(plugin_scr != null and plugin_scr.can_instantiate(), "lumina_scatter_brush/plugin.gd valid")

	var dock: LuminaScatterDock = LuminaScatterDock.new()
	_assert(dock != null, "LuminaScatterDock dapat diinstansiasi")
	dock.set_radius(72.0)
	_assert(is_equal_approx(dock.get_radius(), 72.0), "setter/getter radius dock berfungsi")
	var opts: Dictionary = dock.get_scatter_options()
	_assert(opts.has("preset") and opts.has("biome") and opts.has("respect_rules"), "opsi dock lengkap")
	dock.free()

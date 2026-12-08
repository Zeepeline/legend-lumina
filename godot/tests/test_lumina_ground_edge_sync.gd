extends SceneTree
## Pengujian otomatis untuk LuminaGroundEdgeSync & addon lumina_ground_edge:
## 1) Sinyal TileMapLayer.changed pada set_cell, erase_cell, & set_cells_terrain_connect
## 2) Rumput -> jalan tanah -> perluas jalan (gerigi lama hilang) -> pulihkan (Undo + deco restore)
## 3) Proteksi FarmSoil, tepian sungai 8-arah (baris 14..18), pantai salju/rawa (baris 5), & kota
## 4) Simulasi edit & undo in-memory pada peta produksi nyata tanpa mengubah file .tscn

const LUMINA_TILESET_PATH: String = "res://maps/tilesets/lumina_overworld.tres"
const PLUGIN_SCRIPT_PATH: String = "res://addons/lumina_ground_edge/plugin.gd"

var _passed: int = 0
var _failed: int = 0
var _started: bool = false
var _finished: bool = false
var _changed_count: int = 0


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
		print_rich("[color=red]GROUND_EDGE_SYNC FAIL: %s[/color]" % msg)


func _load_res(path: String) -> Resource:
	return ResourceLoader.load(path)


func _on_test_layer_changed() -> void:
	_changed_count += 1


func _run_all() -> void:
	await process_frame
	await _test_tilemap_changed_signal()
	_test_synthetic_grass_road_and_undo_deco()
	_test_biomes_water_and_sand()
	await _test_real_maps_in_memory()
	_test_swamp_grass_and_water_migration()

	var plugin_script: Script = _load_res(PLUGIN_SCRIPT_PATH) as Script
	_assert(plugin_script != null and plugin_script.can_instantiate(), "plugin.gd dapat dimuat & diinstansiasi")

	print_rich(
		"[color=cyan]TEST_LUMINA_GROUND_EDGE_SYNC: %d lolos, %d gagal[/color]" % [_passed, _failed]
	)
	_finished = true
	quit(1 if _failed > 0 else 0)


func _make_synthetic_map(scene_path: String = "") -> Dictionary:
	var ts: TileSet = _load_res(LUMINA_TILESET_PATH) as TileSet
	var map_root: Node2D = Node2D.new()
	if not scene_path.is_empty():
		map_root.scene_file_path = scene_path
	var terrain: TileMapLayer = TileMapLayer.new()
	terrain.name = &"GroundTerrain"
	terrain.tile_set = ts
	var edge: TileMapLayer = TileMapLayer.new()
	edge.name = &"GroundEdge"
	edge.tile_set = ts
	var deco: TileMapLayer = TileMapLayer.new()
	deco.name = &"GroundDeco"
	deco.tile_set = ts
	var farm: TileMapLayer = TileMapLayer.new()
	farm.name = &"FarmSoil"
	map_root.add_child(terrain)
	map_root.add_child(edge)
	map_root.add_child(deco)
	map_root.add_child(farm)
	return {
		"root": map_root,
		"terrain": terrain,
		"edge": edge,
		"deco": deco,
		"farm": farm,
	}


func _test_tilemap_changed_signal() -> void:
	var ts: TileSet = _load_res(LUMINA_TILESET_PATH) as TileSet
	_assert(ts != null, "lumina_overworld.tres dapat dimuat")
	var tml: TileMapLayer = TileMapLayer.new()
	tml.tile_set = ts
	root.add_child(tml)
	for gy: int in range(5):
		for gx: int in range(5):
			tml.set_cell(Vector2i(gx, gy), 0, Vector2i(0, 0))
	await process_frame
	tml.changed.connect(_on_test_layer_changed)

	var d0: PackedByteArray = tml.tile_map_data
	_changed_count = 0
	tml.set_cell(Vector2i(10, 10), 0, Vector2i(0, 0))
	var d_new: PackedByteArray = tml.tile_map_data
	_assert(d_new != d0, "tile_map_data berubah saat menambah sel baru (10,10)")
	tml.notify_runtime_tile_data_update()
	await process_frame
	_assert(_changed_count > 0, "TileMapLayer.changed memancar saat notify_runtime_tile_data_update")

	tml.set_cell(Vector2i(1, 1), 0, Vector2i(4, 0))
	var d1: PackedByteArray = tml.tile_map_data
	_assert(d1 != d_new, "tile_map_data langsung berubah saat set_cell menimpa ubin yang ada")

	tml.set_cells_terrain_connect([Vector2i(2, 2)], 0, 1)
	var d2: PackedByteArray = tml.tile_map_data
	_assert(
		LuminaGroundEdgeSync.cell_kind_at(tml, Vector2i(2, 2)) == 1,
		"set_cells_terrain_connect di tengah rumput melukis Jalan Tanah"
	)
	_assert(d2 != d1, "tile_map_data langsung berubah saat set_cells_terrain_connect")

	tml.erase_cell(Vector2i(1, 1))
	var d3: PackedByteArray = tml.tile_map_data
	_assert(tml.get_cell_source_id(Vector2i(1, 1)) == -1, "erase_cell mengosongkan sel (1,1)")
	_assert(d3 != d2, "tile_map_data fallback mendeteksi erase_cell meski changed tidak memancar")

	tml.changed.disconnect(_on_test_layer_changed)
	root.remove_child(tml)
	tml.free()


func _test_synthetic_grass_road_and_undo_deco() -> void:
	var bundle: Dictionary = _make_synthetic_map("res://maps/village.tscn")
	var mroot: Node2D = bundle["root"] as Node2D
	var terrain: TileMapLayer = bundle["terrain"] as TileMapLayer
	var edge: TileMapLayer = bundle["edge"] as TileMapLayer
	var deco: TileMapLayer = bundle["deco"] as TileMapLayer
	var farm: TileMapLayer = bundle["farm"] as TileMapLayer

	for y: int in range(10):
		for x: int in range(10):
			terrain.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	farm.set_cell(Vector2i(8, 8), 0, Vector2i(0, 0))
	deco.set_cell(Vector2i(2, 2), 0, Vector2i(1, 7))  # bunga rumput (harus terhapus saat jadi jalan)
	deco.set_cell(Vector2i(3, 2), 0, Vector2i(9, 7))  # kerikil jalan (tetap aman di jalan)

	var snap: Dictionary = LuminaGroundEdgeSync.snapshot_terrain(terrain)
	var deco_cache: Dictionary = {}

	# Lukis jalan tanah 2x2 di (2,2)..(3,3)
	for y: int in range(2, 4):
		for x: int in range(2, 4):
			terrain.set_cell(Vector2i(x, y), 0, Vector2i(4, 0))
	var ch1: Array[Vector2i] = LuminaGroundEdgeSync.diff_and_update_snapshot(terrain, snap)
	_assert(ch1.size() == 4, "Diff lukis jalan 2x2 mendeteksi 4 sel (dapat %d)" % ch1.size())
	var st1: Dictionary = LuminaGroundEdgeSync.sync_cells_and_neighbors(mroot, ch1, true, deco_cache)
	_assert(int(st1["edges_updated"]) == 4, "4 sudut tepian jalan mendapat GroundEdge")
	_assert(int(st1["deco_cleaned"]) == 1, "1 bunga GroundDeco dibersihkan saat tertimpa jalan")
	_assert(deco.get_cell_source_id(Vector2i(2, 2)) == -1, "Sel bunga (2,2) kini kosong")
	_assert(deco.get_cell_source_id(Vector2i(3, 2)) == 0, "Sel kerikil (3,2) tetap aman di atas jalan")
	_assert(edge.get_cell_source_id(Vector2i(2, 2)) == 0, "Sudut jalan (2,2) bergerigi rumput")

	# Perluas jalan menjadi 4x4 di (1,1)..(4,4) -> seluruh sel dalam (2..3, 2..3) WAJIB bersih dari gerigi lama!
	for y: int in range(1, 5):
		for x: int in range(1, 5):
			terrain.set_cell(Vector2i(x, y), 0, Vector2i(4, 0))
	var ch2: Array[Vector2i] = LuminaGroundEdgeSync.diff_and_update_snapshot(terrain, snap)
	LuminaGroundEdgeSync.sync_cells_and_neighbors(mroot, ch2, true, deco_cache)
	for iy: int in range(2, 4):
		for ix: int in range(2, 4):
			_assert(
				edge.get_cell_source_id(Vector2i(ix, iy)) == -1,
				"Sel tengah jalan (%d,%d) bebas dari gerigi lama setelah perluasan" % [ix, iy]
			)
	_assert(edge.get_cell_source_id(Vector2i(1, 1)) == 0, "Tepi baru (1,1) mendapat gerigi")
	_assert(edge.get_cell_source_id(Vector2i(4, 4)) == 0, "Tepi baru (4,4) mendapat gerigi")

	# Undo / lukis balik seluruh 4x4 ke rumput -> 0 gerigi tersisa & bunga (2,2) pulih!
	for y: int in range(1, 5):
		for x: int in range(1, 5):
			terrain.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	var ch3: Array[Vector2i] = LuminaGroundEdgeSync.diff_and_update_snapshot(terrain, snap)
	var st3: Dictionary = LuminaGroundEdgeSync.sync_cells_and_neighbors(mroot, ch3, true, deco_cache)
	_assert(edge.get_used_cells().is_empty(), "Setelah balik ke rumput semua GroundEdge terhapus bersih")
	_assert(int(st3["deco_restored"]) == 1, "Bunga (2,2) otomatis dipulihkan dari cache saat Undo")
	_assert(deco.get_cell_atlas_coords(Vector2i(2, 2)) == Vector2i(1, 7), "Atlas bunga (1,7) utuh")

	# FarmSoil terlindung
	terrain.set_cell(Vector2i(8, 8), 0, Vector2i(4, 0))
	var ch4: Array[Vector2i] = LuminaGroundEdgeSync.diff_and_update_snapshot(terrain, snap)
	LuminaGroundEdgeSync.sync_cells_and_neighbors(mroot, ch4, true, deco_cache)
	_assert(edge.get_cell_source_id(Vector2i(8, 8)) == -1, "Sel FarmSoil (8,8) bebas dari GroundEdge")

	mroot.free()


func _test_biomes_water_and_sand() -> void:
	# 1. Sungai outdoor (use_steep = true) + air dalam + pasir
	var ob: Dictionary = _make_synthetic_map("res://maps/river.tscn")
	var oroot: Node2D = ob["root"] as Node2D
	var ot: TileMapLayer = ob["terrain"] as TileMapLayer
	var oe: TileMapLayer = ob["edge"] as TileMapLayer
	for y: int in range(8):
		for x: int in range(8):
			ot.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	for y: int in range(2, 5):
		for x: int in range(2, 5):
			ot.set_cell(Vector2i(x, y), 0, Vector2i(12, 0))
	ot.set_cell(Vector2i(3, 3), 0, Vector2i(12, 1))  # air dalam tengah kolam
	LuminaGroundEdgeSync.sync_all(oroot, false)
	var shore_ac: Vector2i = oe.get_cell_atlas_coords(Vector2i(2, 2))
	_assert(shore_ac.y in [14, 15, 16, 17], "Tepi sungai outdoor memakai tebing 8-arah (%s)" % str(shore_ac))
	var deep_ac: Vector2i = oe.get_cell_atlas_coords(Vector2i(3, 3))
	_assert(deep_ac.y == 18, "Transisi air dalam->dangkal memakai baris 18 (%s)" % str(deep_ac))
	oroot.free()

	# 2. Salju (use_steep = false) -> tepian pantai datar Baris 5
	var sb: Dictionary = _make_synthetic_map("res://maps/snow.tscn")
	var sroot: Node2D = sb["root"] as Node2D
	var st_tml: TileMapLayer = sb["terrain"] as TileMapLayer
	var se: TileMapLayer = sb["edge"] as TileMapLayer
	for y: int in range(5):
		for x: int in range(5):
			st_tml.set_cell(Vector2i(x, y), 0, Vector2i(4, 1))
	st_tml.set_cell(Vector2i(2, 2), 0, Vector2i(12, 0))
	LuminaGroundEdgeSync.sync_all(sroot, false)
	_assert(se.get_cell_atlas_coords(Vector2i(2, 2)).y == 5, "Tepi air salju memakai pantai datar baris 5")
	sroot.free()

	# 3. Kota (is_city = true) -> jalan di samping rumput TIDAK diberi gerigi liar
	var cb: Dictionary = _make_synthetic_map("res://maps/kpasar.tscn")
	var croot: Node2D = cb["root"] as Node2D
	var ct: TileMapLayer = cb["terrain"] as TileMapLayer
	var ce: TileMapLayer = cb["edge"] as TileMapLayer
	ct.set_cell(Vector2i(1, 1), 0, Vector2i(0, 0))
	ct.set_cell(Vector2i(2, 1), 0, Vector2i(0, 1))
	LuminaGroundEdgeSync.sync_all(croot, false)
	_assert(ce.get_cell_source_id(Vector2i(2, 1)) == -1, "Paving kota di samping rumput bebas gerigi liar")
	croot.free()


func _test_real_maps_in_memory() -> void:
	for map_path: String in ["res://maps/village.tscn", "res://maps/river.tscn"]:
		var packed: PackedScene = _load_res(map_path) as PackedScene
		_assert(packed != null, "%s dapat dimuat untuk uji in-memory" % map_path)
		if packed == null:
			continue
		var inst: Node2D = packed.instantiate() as Node2D
		var terrain: TileMapLayer = inst.get_node_or_null(^"GroundTerrain") as TileMapLayer
		var edge: TileMapLayer = inst.get_node_or_null(^"GroundEdge") as TileMapLayer
		_assert(terrain != null and edge != null, "%s punya GroundTerrain & GroundEdge" % map_path)
		if terrain == null or edge == null:
			inst.free()
			continue

		var farm_cells: Dictionary = LuminaGroundEdgeSync.collect_farm_cells(inst)
		var patch: Array[Vector2i] = _find_grass_patch_2x2(terrain, farm_cells)
		_assert(patch.size() == 4, "%s: ditemukan petak rumput 2x2 untuk uji edit" % map_path)
		if patch.size() == 4:
			var orig_terrain: Dictionary = {}
			var orig_edge: Dictionary = {}
			var box: Array[Vector2i] = []
			for c: Vector2i in patch:
				orig_terrain[c] = terrain.get_cell_atlas_coords(c)
				for dy: int in range(-1, 2):
					for dx: int in range(-1, 2):
						var nc: Vector2i = Vector2i(c.x + dx, c.y + dy)
						if not orig_edge.has(nc):
							box.append(nc)
							orig_edge[nc] = [
								edge.get_cell_source_id(nc),
								edge.get_cell_atlas_coords(nc),
								edge.get_cell_alternative_tile(nc),
							]
			var snap: Dictionary = LuminaGroundEdgeSync.snapshot_terrain(terrain)
			var cache: Dictionary = {}
			for c: Vector2i in patch:
				terrain.set_cell(c, 0, Vector2i(4, 0))
			var d1: Array[Vector2i] = LuminaGroundEdgeSync.diff_and_update_snapshot(terrain, snap)
			LuminaGroundEdgeSync.sync_cells_and_neighbors(inst, d1, true, cache)
			for c: Vector2i in patch:
				_assert(edge.get_cell_source_id(c) == 0, "%s: sudut jalan baru (%s) bergerigi" % [map_path, str(c)])
			for c: Vector2i in patch:
				terrain.set_cell(c, 0, orig_terrain[c] as Vector2i)
			var d2: Array[Vector2i] = LuminaGroundEdgeSync.diff_and_update_snapshot(terrain, snap)
			LuminaGroundEdgeSync.sync_cells_and_neighbors(inst, d2, true, cache)
			var exact_restored: bool = true
			for nc: Vector2i in box:
				var prev: Array = orig_edge[nc] as Array
				if (
					edge.get_cell_source_id(nc) != int(prev[0])
					or edge.get_cell_atlas_coords(nc) != (prev[1] as Vector2i)
					or edge.get_cell_alternative_tile(nc) != int(prev[2])
				):
					exact_restored = false
					break
			_assert(exact_restored, "%s: Undo mengembalikan GroundEdge 100%% identik" % map_path)

		inst.free()


func _test_swamp_grass_and_water_migration() -> void:
	# 1) Di peta rawa (swamp.tscn), ubin rumput rawa (y=1, x=8..11) menghasilkan tepian ke jalan tanah
	var sw: Dictionary = _make_synthetic_map("res://maps/swamp.tscn")
	var sw_root: Node2D = sw["root"] as Node2D
	var sw_t: TileMapLayer = sw["terrain"] as TileMapLayer
	var sw_e: TileMapLayer = sw["edge"] as TileMapLayer
	for y: int in range(3):
		for x: int in range(3):
			sw_t.set_cell(Vector2i(x, y), 0, Vector2i(8, 1), 0)
	sw_t.set_cell(Vector2i(1, 1), 0, Vector2i(5, 0), 0)
	LuminaGroundEdgeSync.sync_all(sw_root, false)
	_assert(
		sw_e.get_cell_source_id(Vector2i(1, 1)) == 0,
		"Rawa: rumput rawa (8,1) membentuk GroundEdge di atas jalan tanah (5,0)"
	)
	sw_root.free()

	# 2) Migrasi otomatis lukisan dari GroundWater -> GroundTerrain + sinkronisasi tepian air
	var rv: Dictionary = _make_synthetic_map("res://maps/river.tscn")
	var rv_root: Node2D = rv["root"] as Node2D
	var rv_t: TileMapLayer = rv["terrain"] as TileMapLayer
	var rv_e: TileMapLayer = rv["edge"] as TileMapLayer
	var rv_w: TileMapLayer = TileMapLayer.new()
	rv_w.name = "GroundWater"
	rv_w.tile_set = rv_t.tile_set
	rv_root.add_child(rv_w)
	for y: int in range(3):
		for x: int in range(3):
			rv_t.set_cell(Vector2i(x, y), 0, Vector2i(0, 0), 0)
	rv_w.set_cell(Vector2i(1, 1), 0, Vector2i(12, 0), 0)
	var moved: Array[Vector2i] = LuminaGroundEdgeSync.migrate_water_layer_to_terrain(rv_root)
	LuminaGroundEdgeSync.sync_cells_and_neighbors(rv_root, moved, false)
	_assert(moved.size() == 1 and moved[0] == Vector2i(1, 1), "migrate_water_layer_to_terrain memindahkan 1 sel air")
	_assert(rv_w.get_used_cells().is_empty(), "GroundWater dikosongkan setelah migrasi")
	_assert(rv_t.get_cell_atlas_coords(Vector2i(1, 1)) == Vector2i(12, 0), "Air berpindah ke GroundTerrain")
	_assert(rv_e.get_cell_source_id(Vector2i(1, 1)) == 0, "GroundEdge sungai langsung terbentuk setelah migrasi")
	rv_root.free()


func _find_grass_patch_2x2(terrain: TileMapLayer, farm_cells: Dictionary) -> Array[Vector2i]:
	for c: Vector2i in terrain.get_used_cells():
		var ok: bool = true
		var out: Array[Vector2i] = []
		for dy: int in range(2):
			for dx: int in range(2):
				var p: Vector2i = Vector2i(c.x + dx, c.y + dy)
				if farm_cells.has(p) or LuminaGroundEdgeSync.cell_kind_at(terrain, p) != 0:
					ok = false
					break
				out.append(p)
			if not ok:
				break
		if ok:
			var border_ok: bool = true
			for dy: int in range(-1, 3):
				for dx: int in range(-1, 3):
					if dx >= 0 and dx <= 1 and dy >= 0 and dy <= 1:
						continue
					if LuminaGroundEdgeSync.cell_kind_at(terrain, Vector2i(c.x + dx, c.y + dy)) != 0:
						border_ok = false
						break
				if not border_ok:
					break
			if border_ok:
				return out
	return []

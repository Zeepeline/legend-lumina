extends SceneTree
## Pelebaran seluruh jalan tanah di Desa Lumina (`godot/maps/village.tscn`)
## agar lebar tanah bersih yang tampak in-game mencapai ~2 kotak tile penuh
## (`~34-36 px`, yakni 3 tile pada grid `GroundTerrain`, dan 4 tile simetris
## `cols 30..33` di poros utama utara-selatan sejajar tangga & sumur).
## Mempertahankan tepi perbatasan luar (`x=0`, `x=63`, `y=62`) agar tetap 0 seam mismatch.

const VILLAGE_PATH: String = "res://maps/village.tscn"

const PROP_SHIFTS: Dictionary = {
	"LampSouth": Vector2(476.0, 922.0),
	"VillageBush6": Vector2(474.0, 954.0),
	"VillageFlowerBush_0": Vector2(552.0, 212.0),
	"BenchPlazaN": Vector2(590.0, 476.0),
	"LampCenter": Vector2(460.0, 586.0),
	"VillageFlowerBush_6": Vector2(214.0, 916.0),
}


static func _hash2(x: int, y: int) -> int:
	return absi(x * 37 + y * 73 + x * y * 11)


static func _classify(ac: Vector2i) -> int:
	# 0=grass, 1=dirt, 2=sand, 3=water
	if ac.x < 0:
		return 0
	if ac.y == 0:
		if ac.x < 4:
			return 0
		if ac.x < 8:
			return 1
		if ac.x < 12:
			return 2
		return 3
	if ac.y == 1:
		if ac.x >= 12:
			return 3
	return 0


static func _atlas_for_kind(k: int, cell_x: int, cell_y: int) -> Vector2i:
	var hv: int = _hash2(cell_x, cell_y)
	if k == 1:
		return Vector2i(4 + (hv % 4), 0)
	if k == 2:
		return Vector2i(8 + (hv % 4), 0)
	if k == 3:
		return Vector2i(12 + (hv % 4), 0)
	var gx: int = 3 if (hv % 8 == 0) else (hv % 3)
	return Vector2i(gx, 0)


static func _is_grass_only_deco(ac: Vector2i) -> bool:
	if ac.y == 7:
		return ac.x < 9 or ac.x >= 13
	if ac.y == 8:
		return ac.x < 4
	return false


static func _paint_dirt_rect(
	grid: Array[int],
	w: int,
	h: int,
	x0: int,
	y0: int,
	x1: int,
	y1: int
) -> void:
	for y: int in range(maxi(0, y0), mini(h - 1, y1 + 1)):
		for x: int in range(maxi(1, x0), mini(w - 1, x1 + 1)):
			var idx: int = y * w + x
			if grid[idx] != 3:
				grid[idx] = 1


func _init() -> void:
	var ps: PackedScene = ResourceLoader.load(VILLAGE_PATH) as PackedScene
	if ps == null:
		push_error("widen_village_roads: gagal memuat village.tscn")
		quit(1)
		return

	var root: Node2D = ps.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
	var gt: TileMapLayer = root.get_node_or_null("GroundTerrain") as TileMapLayer
	var ge: TileMapLayer = root.get_node_or_null("GroundEdge") as TileMapLayer
	var gd: TileMapLayer = root.get_node_or_null("GroundDeco") as TileMapLayer
	var ysorted: Node2D = root.get_node_or_null("YSorted") as Node2D
	if gt == null or ysorted == null:
		push_error("widen_village_roads: GroundTerrain / YSorted tidak ditemukan")
		root.free()
		quit(1)
		return

	var rect: Rect2i = gt.get_used_rect()
	var w: int = rect.size.x
	var h: int = rect.size.y
	var grid: Array[int] = []
	grid.resize(w * h)
	for y: int in h:
		for x: int in w:
			var cell: Vector2i = Vector2i(rect.position.x + x, rect.position.y + y)
			grid[y * w + x] = _classify(gt.get_cell_atlas_coords(cell))

	var orig: Array[int] = grid.duplicate()

	# 1. Poros Utama Utara-Selatan (4 tile simetris x=30..33, taper bersih ke y=62 [31, 32])
	_paint_dirt_rect(grid, w, h, 30, 0, 33, 60)
	_paint_dirt_rect(grid, w, h, 31, 61, 32, 61)
	# Pertahankan north/south map borders asli (y=0..62 sudah sesuai: y=0 hanya col 31..32? Tunggu: cek!)
	# Tunggu: y=0 di village tidak berbatasan dengan wilayah lain di WorldLayout, namun y=62 berbatasan dengan forest [31, 32, 39, 40].
	# Kembalikan y=0 ke 31..32 atau biarkan 30..33? Uji perbatasan di test_riverbank_opsi_b_tiles memeriksa y=0 hanya jika ada tetangga utara (village tidak punya tetangga utara).
	for x: int in w:
		grid[0 * w + x] = orig[0 * w + x] if (x == 0 or x == w - 1) else grid[0 * w + x]
		grid[(h - 1) * w + x] = orig[(h - 1) * w + x]
	for y: int in h:
		grid[y * w + 0] = orig[y * w + 0]
		grid[y * w + (w - 1)] = orig[y * w + (w - 1)]

	# 2. Plaza Sumur Desa (VillageWell 512,656)
	_paint_dirt_rect(grid, w, h, 29, 38, 34, 42)

	# 3. Gang Barat Laut (HouseJoko/Darto -> Poros Utama, 3 tile y=20..22)
	_paint_dirt_rect(grid, w, h, 8, 20, 30, 22)

	# 4. Gang Barat Tengah (HouseSouth/Lastri -> Ladang Barat -> ToLake)
	_paint_dirt_rect(grid, w, h, 1, 37, 30, 39)
	_paint_dirt_rect(grid, w, h, 1, 40, 2, 45)
	_paint_dirt_rect(grid, w, h, 1, 46, 3, 53)
	_paint_dirt_rect(grid, w, h, 3, 47, 9, 49)

	# 5. Jalan Timur (Inn -> MarketStall -> ToMeadow 3 tile)
	_paint_dirt_rect(grid, w, h, 33, 30, 55, 32)
	_paint_dirt_rect(grid, w, h, 56, 31, 57, 33)
	_paint_dirt_rect(grid, w, h, 58, 32, 60, 34)
	_paint_dirt_rect(grid, w, h, 61, 31, 62, 34)

	# 6. Jalan Timur Laut (Kamp Penebang & Tangga Teras Pohon Keramat NE -> 3 tile)
	_paint_dirt_rect(grid, w, h, 53, 12, 55, 30)
	_paint_dirt_rect(grid, w, h, 52, 10, 54, 12)

	# 7. Jalan Selatan-Barat (Depan Rumah Arka -> 3 tile y=57..59)
	_paint_dirt_rect(grid, w, h, 10, 57, 29, 59)

	# 8. Jalan Tenggara (HouseEast -> Tangga Tenggara & Pak Besi -> 3 tile)
	_paint_dirt_rect(grid, w, h, 34, 55, 51, 57)
	_paint_dirt_rect(grid, w, h, 50, 54, 52, 56)

	# Terapkan perubahan ke GroundTerrain
	var changed_tiles: int = 0
	for y: int in h:
		for x: int in w:
			var k: int = grid[y * w + x]
			if k != orig[y * w + x]:
				var cell: Vector2i = Vector2i(rect.position.x + x, rect.position.y + y)
				gt.set_cell(cell, 0, _atlas_for_kind(k, cell.x, cell.y))
				changed_tiles += 1

	# Bersihkan GroundDeco rumput di atas sel jalan baru
	var cleaned_deco: int = 0
	if gd != null:
		for dc: Vector2i in gd.get_used_cells():
			var lx: int = dc.x - rect.position.x
			var ly: int = dc.y - rect.position.y
			if lx < 0 or lx >= w or ly < 0 or ly >= h:
				continue
			if grid[ly * w + lx] == 1 and _is_grass_only_deco(gd.get_cell_atlas_coords(dc)):
				gd.erase_cell(dc)
				cleaned_deco += 1

	# Bangun ulang seluruh GroundEdge (skip sel FarmSoil)
	var farm_cells: Dictionary = {}
	var farm_tml: TileMapLayer = root.get_node_or_null("FarmSoil") as TileMapLayer
	if farm_tml != null:
		for fc: Vector2i in farm_tml.get_used_cells():
			farm_cells[fc] = true
	if ge != null:
		_rebuild_ground_edge(ge, grid, rect, farm_cells)

	# Geser 10 prop bahu jalan
	var shifted_props: int = 0
	for pname: String in PROP_SHIFTS.keys():
		var pnode: Node2D = ysorted.get_node_or_null(NodePath(pname)) as Node2D
		if pnode != null:
			pnode.position = PROP_SHIFTS[pname] as Vector2
			shifted_props += 1

	# Audit & pindahkan NatGrass_* / NatReed_* / VillageGrass* / NatClutter_* yang kini tertabrak jalan
	var fixed_grass: int = _relocate_road_grass(ysorted, grid, rect, farm_cells)

	MapBuilderHelper.save_scene(root, VILLAGE_PATH)
	print_rich(
		"[color=green]widen_village_roads:[/color] %d tile diubah | %d GroundDeco dibersihkan | %d prop digeser | %d rumput direlokasi" % [
			changed_tiles, cleaned_deco, shifted_props, fixed_grass
		]
	)
	quit(0)


static func _rebuild_ground_edge(
	ge: TileMapLayer,
	grid: Array[int],
	rect: Rect2i,
	farm_cells: Dictionary
) -> void:
	ge.clear()
	var w: int = rect.size.x
	var h: int = rect.size.y
	for y: int in h:
		for x: int in w:
			var cell: Vector2i = Vector2i(rect.position.x + x, rect.position.y + y)
			if farm_cells.has(cell):
				continue
			var k: int = grid[y * w + x]
			if k == 3:
				var bn: bool = y > 0 and grid[(y - 1) * w + x] != 3
				var be: bool = x < w - 1 and grid[y * w + (x + 1)] != 3
				var bs: bool = y < h - 1 and grid[(y + 1) * w + x] != 3
				var bw: bool = x > 0 and grid[y * w + (x - 1)] != 3
				var bnw: bool = y > 0 and x > 0 and grid[(y - 1) * w + (x - 1)] != 3
				var bne: bool = y > 0 and x < w - 1 and grid[(y - 1) * w + (x + 1)] != 3
				var bse: bool = y < h - 1 and x < w - 1 and grid[(y + 1) * w + (x + 1)] != 3
				var bsw: bool = y < h - 1 and x > 0 and grid[(y + 1) * w + (x - 1)] != 3
				var ba: Vector2i = MapBuilderHelper.bank_edge_8dir(bn, be, bs, bw, bnw, bne, bse, bsw, ((cell.x + cell.y) & 1) == 1)
				if ba.x >= 0:
					ge.set_cell(cell, 0, ba, 0)
			elif k == 1 or k == 2:
				var gn: bool = y > 0 and grid[(y - 1) * w + x] == 0
				var ge_b: bool = x < w - 1 and grid[y * w + (x + 1)] == 0
				var gs_b: bool = y < h - 1 and grid[(y + 1) * w + x] == 0
				var gw_b: bool = x > 0 and grid[y * w + (x - 1)] == 0
				var gnw: bool = y > 0 and x > 0 and grid[(y - 1) * w + (x - 1)] == 0
				var gne: bool = y > 0 and x < w - 1 and grid[(y - 1) * w + (x + 1)] == 0
				var gse: bool = y < h - 1 and x < w - 1 and grid[(y + 1) * w + (x + 1)] == 0
				var gsw: bool = y < h - 1 and x > 0 and grid[(y + 1) * w + (x - 1)] == 0
				var ga: Vector2i = MapBuilderHelper.grass_edge_8dir(gn, ge_b, gs_b, gw_b, gnw, gne, gse, gsw, ((cell.x + cell.y) & 1) == 1)
				if ga.x >= 0:
					ge.set_cell(cell, 0, ga, 0)


static func _relocate_road_grass(
	ysorted: Node2D,
	grid: Array[int],
	rect: Rect2i,
	farm_cells: Dictionary
) -> int:
	var moved: int = 0
	var w: int = rect.size.x
	var h: int = rect.size.y
	var to_free: Array[Node] = []

	for ch: Node in ysorted.get_children():
		if not (ch is Node2D):
			continue
		var nm: String = String(ch.name)
		var is_flora: bool = (
			nm.begins_with("NatGrass_") or nm.begins_with("NatReed_")
			or nm.begins_with("VillageGrass") or nm.begins_with("NatClutter_")
		)
		if not is_flora:
			continue
		if ch is NatureProp and (ch as NatureProp).prop_kind.begins_with("reed_cattail"):
			continue
		var n2: Node2D = ch as Node2D
		var cell: Vector2i = Vector2i(floori(n2.position.x / 16.0), floori(n2.position.y / 16.0))
		var lx: int = cell.x - rect.position.x
		var ly: int = cell.y - rect.position.y
		if lx < 0 or lx >= w or ly < 0 or ly >= h:
			continue
		if grid[ly * w + lx] == 0 and not farm_cells.has(cell):
			continue

		var found: bool = false
		for radius: int in [1, 2]:
			for oy: int in range(-radius, radius + 1):
				for ox: int in range(-radius, radius + 1):
					var nx: int = lx + ox
					var ny: int = ly + oy
					if nx < 1 or nx >= w - 1 or ny < 1 or ny >= h - 1:
						continue
					var nc: Vector2i = Vector2i(rect.position.x + nx, rect.position.y + ny)
					if grid[ny * w + nx] == 0 and not farm_cells.has(nc):
						n2.position = Vector2(float(nc.x) * 16.0 + 8.0, float(nc.y) * 16.0 + 10.0)
						found = true
						moved += 1
						break
				if found:
					break
			if found:
				break
		if not found:
			to_free.append(ch)
			moved += 1

	for fn: Node in to_free:
		ysorted.remove_child(fn)
		fn.free()
	return moved

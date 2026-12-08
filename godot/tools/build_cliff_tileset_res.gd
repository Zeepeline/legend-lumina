extends SceneTree
## Membangun TileSet Godot 4.7.2 ber-collision & TileMapPattern untuk tebing modular 16 warna.

const CLIFF_PNG: String = "res://assets/art/ground/lumina_cliff_tileset.png"
const CLIFF_TRES: String = "res://maps/tilesets/lumina_cliffs.tres"
const COLS: int = 12
const ROWS: int = 7


func _init() -> void:
	var ts: TileSet = _build_cliff_tileset()
	if ts == null:
		quit(1)
		return
	var err: Error = ResourceSaver.save(ts, CLIFF_TRES)
	if err != OK:
		push_error("Gagal menyimpan %s (kode %d)" % [CLIFF_TRES, err])
		quit(1)
		return
	print_rich("[color=green]TileSet tebing tersimpan: %s (%d patterns)[/color]" % [
		CLIFF_TRES, ts.get_patterns_count()
	])
	quit(0)


func _build_cliff_tileset() -> TileSet:
	var tex: Texture2D = ResourceLoader.load(CLIFF_PNG) as Texture2D
	if tex == null:
		push_error("Gagal memuat %s; jalankan --import --quit dahulu." % CLIFF_PNG)
		return null

	var ts: TileSet = TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	ts.add_physics_layer(0)
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)

	ts.add_terrain_set(0)
	ts.set_terrain_set_mode(0, TileSet.TERRAIN_MODE_MATCH_CORNERS_AND_SIDES)
	ts.add_terrain(0, 0)
	ts.set_terrain_name(0, 0, "Dataran Rumput Tinggi")
	ts.set_terrain_color(0, 0, Color("#7ca845"))

	var atlas: TileSetAtlasSource = TileSetAtlasSource.new()
	atlas.texture = tex
	atlas.texture_region_size = Vector2i(16, 16)
	ts.add_source(atlas, 0)

	for y: int in ROWS:
		for x: int in COLS:
			var coords: Vector2i = Vector2i(x, y)
			atlas.create_tile(coords)
			var td: TileData = atlas.get_tile_data(coords, 0)
			if _is_plateau_grass_tile(x, y):
				_setup_plateau_terrain(td)
			var poly: PackedVector2Array = _collision_poly_for(x, y)
			if not poly.is_empty():
				td.add_collision_polygon(0)
				td.set_collision_polygon_points(0, 0, poly)

	_add_patterns(ts)
	return ts


func _is_plateau_grass_tile(x: int, y: int) -> bool:
	return (y == 1 and (x == 1 or x == 2)) or (y == 2 and x == 1)


func _setup_plateau_terrain(td: TileData) -> void:
	td.terrain_set = 0
	td.terrain = 0
	for peer: int in [
		TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
		TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER,
		TileSet.CELL_NEIGHBOR_BOTTOM_SIDE,
		TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER,
		TileSet.CELL_NEIGHBOR_LEFT_SIDE,
		TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER,
		TileSet.CELL_NEIGHBOR_TOP_SIDE,
		TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER,
	]:
		td.set_terrain_peering_bit(peer as TileSet.CellNeighbor, 0)


func _collision_poly_for(x: int, y: int) -> PackedVector2Array:
	if _is_walkable_tile(x, y):
		return PackedVector2Array()

	# Bibir Utara y=0 (cols 0..5)
	if y == 0 and x <= 5:
		if x == 0:
			return PackedVector2Array([
				Vector2(-4, -4), Vector2(8, -4), Vector2(8, 0),
				Vector2(1, 0), Vector2(1, 8), Vector2(-4, 8),
			])
		if x == 3:
			return PackedVector2Array([
				Vector2(-8, -4), Vector2(4, -4), Vector2(4, 8),
				Vector2(-1, 8), Vector2(-1, 0), Vector2(-8, 0),
			])
		if x == 4:
			return PackedVector2Array([
				Vector2(-8, -8), Vector2(1, -8), Vector2(1, 0), Vector2(-8, 0),
			])
		if x == 5:
			return PackedVector2Array([
				Vector2(-1, -8), Vector2(8, -8), Vector2(8, 0), Vector2(-1, 0),
			])
		return PackedVector2Array([
			Vector2(-8, -4), Vector2(8, -4), Vector2(8, 0), Vector2(-8, 0),
		])

	# Tepi Samping Barat / Timur & Batu Samping
	if (x == 0 and (y == 1 or y == 2)) or (x == 6 and y == 6):
		return PackedVector2Array([
			Vector2(-4, -8), Vector2(1, -8), Vector2(1, 8), Vector2(-4, 8),
		])
	if (x == 3 and (y == 1 or y == 2)) or (x == 7 and y == 6):
		return PackedVector2Array([
			Vector2(-1, -8), Vector2(4, -8), Vector2(4, 8), Vector2(-1, 8),
		])

	# Sudut Dalam SW (x=4, y=1..2) & SE (x=5, y=1..2)
	if x == 4 and (y == 1 or y == 2):
		var bot_y: float = 8.0 if y == 1 else 6.0
		return PackedVector2Array([
			Vector2(-8, -8), Vector2(1, -8), Vector2(1, bot_y), Vector2(-8, bot_y),
		])
	if x == 5 and (y == 1 or y == 2):
		var bot_y2: float = 8.0 if y == 1 else 6.0
		return PackedVector2Array([
			Vector2(-1, -8), Vector2(8, -8), Vector2(8, bot_y2), Vector2(-1, bot_y2),
		])

	# Pembatas tangga samping (lorong tengah y=0..8 pada row 2 & y=-8..0 pada row 3 bebas jalan)
	if (y == 2 or y == 3) and x >= 6 and x <= 9:
		if y == 2:
			return PackedVector2Array([
				Vector2(-8, -6), Vector2(8, -6), Vector2(8, 0), Vector2(-8, 0),
			])
		return PackedVector2Array([
			Vector2(-8, 0), Vector2(8, 0), Vector2(8, 6), Vector2(-8, 6),
		])

	# Puncak batu Utara (4,6)
	if x == 4 and y == 6:
		return PackedVector2Array([
			Vector2(-8, -4), Vector2(8, -4), Vector2(8, 0), Vector2(-8, 0),
		])

	# Baris kaki tebing & teras rendah (sisakan 2 px di bawah agar pemain bisa merapat)
	if _is_cliff_foot_tile(x, y):
		if x == 0 and y == 4:
			return PackedVector2Array([
				Vector2(-4, -8), Vector2(8, -8), Vector2(8, 6), Vector2(-4, 6),
			])
		if x == 4 and y == 4:
			return PackedVector2Array([
				Vector2(-8, -8), Vector2(4, -8), Vector2(4, 6), Vector2(-8, 6),
			])
		return PackedVector2Array([
			Vector2(-8, -8), Vector2(8, -8), Vector2(8, 6), Vector2(-8, 6),
		])

	if x == 0 and y == 3:
		return PackedVector2Array([
			Vector2(-4, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-4, 8),
		])
	if x == 4 and y == 3:
		return PackedVector2Array([
			Vector2(-8, -8), Vector2(4, -8), Vector2(4, 8), Vector2(-8, 8),
		])

	return PackedVector2Array([
		Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8),
	])


func _is_walkable_tile(x: int, y: int) -> bool:
	if _is_plateau_grass_tile(x, y) or (x == 2 and y == 2):
		return true
	if (x == 7 or x == 10) and (y == 0 or y == 1):
		return true
	if y == 5 and (x == 6 or x == 9 or x == 11):
		return true
	if y == 6 and (x == 5 or x >= 8):
		return true
	return false


func _is_cliff_foot_tile(x: int, y: int) -> bool:
	if y == 4 and x <= 4:
		return true
	if y == 1 and (x == 6 or x == 8 or x == 9 or x == 11):
		return true
	if y == 3 and (x == 10 or x == 11):
		return true
	if y == 4 and (x == 7 or x >= 9):
		return true
	if y == 5 and (x <= 5 or x == 7 or x == 8 or x == 10):
		return true
	return false


func _add_patterns(ts: TileSet) -> void:
	# 1) Bukit Dataran Tinggi 32px + Tangga Batu (7x5)
	var p1: TileMapPattern = TileMapPattern.new()
	p1.set_cell(Vector2i(0, 0), 0, Vector2i(0, 0), 0)
	for x: int in range(1, 6):
		p1.set_cell(Vector2i(x, 0), 0, Vector2i(1 + (x % 2), 0), 0)
	p1.set_cell(Vector2i(6, 0), 0, Vector2i(3, 0), 0)
	for y: int in range(1, 3):
		p1.set_cell(Vector2i(0, y), 0, Vector2i(0, y), 0)
		for x: int in range(1, 6):
			p1.set_cell(Vector2i(x, y), 0, Vector2i(1 + ((x + y) % 2), 1), 0)
		p1.set_cell(Vector2i(6, y), 0, Vector2i(3, y), 0)
	var bot_cols_p1: Array[Vector2i] = [
		Vector2i(0, 3), Vector2i(1, 3), Vector2i(6, 0), Vector2i(7, 0),
		Vector2i(8, 0), Vector2i(2, 3), Vector2i(4, 3),
	]
	var bot_low_p1: Array[Vector2i] = [
		Vector2i(0, 4), Vector2i(1, 4), Vector2i(6, 1), Vector2i(7, 1),
		Vector2i(8, 1), Vector2i(2, 4), Vector2i(4, 4),
	]
	for x: int in 7:
		p1.set_cell(Vector2i(x, 3), 0, bot_cols_p1[x], 0)
		p1.set_cell(Vector2i(x, 4), 0, bot_low_p1[x], 0)
	ts.add_pattern(p1)

	# 2) Tebing 32px + Tangga Batu (5x2)
	var p2: TileMapPattern = TileMapPattern.new()
	var s_top: Array[Vector2i] = [
		Vector2i(1, 3), Vector2i(6, 0), Vector2i(7, 0), Vector2i(8, 0), Vector2i(2, 3),
	]
	var s_bot: Array[Vector2i] = [
		Vector2i(1, 4), Vector2i(6, 1), Vector2i(7, 1), Vector2i(8, 1), Vector2i(2, 4),
	]
	for x: int in 5:
		p2.set_cell(Vector2i(x, 0), 0, s_top[x], 0)
		p2.set_cell(Vector2i(x, 1), 0, s_bot[x], 0)
	ts.add_pattern(p2)

	# 3) Tebing 32px + Tangga Kayu (5x2)
	var p3: TileMapPattern = TileMapPattern.new()
	var w_top: Array[Vector2i] = [
		Vector2i(1, 3), Vector2i(9, 0), Vector2i(10, 0), Vector2i(11, 0), Vector2i(3, 3),
	]
	var w_bot: Array[Vector2i] = [
		Vector2i(1, 4), Vector2i(9, 1), Vector2i(10, 1), Vector2i(11, 1), Vector2i(3, 4),
	]
	for x: int in 5:
		p3.set_cell(Vector2i(x, 0), 0, w_top[x], 0)
		p3.set_cell(Vector2i(x, 1), 0, w_bot[x], 0)
	ts.add_pattern(p3)

	# 4) Dinding Tebing Lurus 32px (4x2)
	var p4: TileMapPattern = TileMapPattern.new()
	for x: int in 4:
		var src_x: int = 1 + (x % 3)
		p4.set_cell(Vector2i(x, 0), 0, Vector2i(src_x, 3), 0)
		p4.set_cell(Vector2i(x, 1), 0, Vector2i(src_x, 4), 0)
	ts.add_pattern(p4)

	# 5) Teras Rendah 16px + Tangga Batu (5x1)
	var p5: TileMapPattern = TileMapPattern.new()
	var low_cols: Array[int] = [0, 5, 6, 7, 4]
	for x: int in 5:
		p5.set_cell(Vector2i(x, 0), 0, Vector2i(low_cols[x], 5), 0)
	ts.add_pattern(p5)

@tool
class_name LuminaDresserEngine
extends RefCounted
## Mesin Rias Peta: menghitung gradasi rumput, rumpun berkelompok, dan paving satu peta sekaligus.
## Tidak mengubah scene; pemanggil yang memasang hasilnya. Aturan tanam memakai LuminaScatterEngine.

const DRESS_META: StringName = &"lumina_dress"
const TONE_NAME: String = "GroundTone"
const DEPTH_NAME: String = "GroundDepth"
const PAVING_NAME: String = "GroundPaving"
const TONE_DIR: String = "res://assets/art/ground/tone/"
const PAVING_TILESET: String = "res://maps/tilesets/village_paving.tres"
const GROUND_Z: int = -8
const CELL: int = 16
const PAVING_SPAN: int = 8

## Piksel sedekat ini dari jalan/air/tepi peta memudar agar gerigi tepi tetap bersih.
const FADE_PX: float = 9.0
const FADE_WEIGHT: float = 0.3
## Porsi rumput yang kena tiap tingkat warna (gelap & terang, masing-masing pinggir lalu inti).
const COVER_OUTER: float = 0.27
const COVER_INNER: float = 0.12
const INNER_ALPHA: float = 1.0
const OUTER_ALPHA: float = 0.6
const DARK_MUL: Vector3 = Vector3(0.56, 0.76, 0.83)
const LIGHT_MUL: Vector3 = Vector3(1.48, 1.24, 1.37)

const CLUSTERS_PER_MPX: float = 33.0
const CLUSTER_RADIUS: float = 24.0
const CLUSTER_GAP: float = 88.0
const PLANT_GAP: float = 11.0
const MID_GRASS_CHANCE: float = 0.14

## Jarak dari darat (px) tempat tiap tingkat air dalam mulai, beserta warnanya.
const DEPTH_FROM: Array[float] = [36.0, 54.0, 76.0]
const DEPTH_COLORS: Array[Color] = [
	Color8(36, 98, 132, 52), Color8(30, 84, 124, 86), Color8(26, 74, 118, 120),
]
const DEPTH_STREAK: Color = Color8(122, 190, 200, 70)
const DEPTH_STREAK_LEN: int = 7
## Peta tetangga tidak tahu kedalaman peta ini, jadi warna dalam memudar ke tepi peta.
const DEPTH_EDGE_FADE: float = 56.0
const DEPTH_STEP: int = 4
const DEPTH_FAR: float = 250.0

const NEIGHBORS_8: Array[Vector2i] = [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0),
	Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
]
const NEIGHBORS_4: Array[Vector2i] = [
	Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1),
]


static func get_terrain(root: Node) -> TileMapLayer:
	if root == null:
		return null
	return root.get_node_or_null(^"GroundTerrain") as TileMapLayer


static func is_grass(atlas: Vector2i) -> bool:
	if atlas.y == 0:
		return atlas.x >= 0 and atlas.x < 4
	return atlas.y == 1 and atlas.x >= 4 and atlas.x < 12


static func is_water(atlas: Vector2i) -> bool:
	return atlas.x >= 12 and atlas.x < 16 and (atlas.y == 0 or atlas.y == 1)


static func is_dirt_road(atlas: Vector2i) -> bool:
	return atlas.y == 0 and atlas.x >= 4 and atlas.x < 8


static func tone_path(root: Node) -> String:
	return TONE_DIR + LuminaScatterEngine.detect_region_id(root) + ".res"


# --- Gradasi ---------------------------------------------------------------------------------


## Gambar transparan seukuran peta; piksel (0,0) = pojok kiri atas GroundTerrain.
static func build_tone_image(root: Node, strength: float, seed_value: int) -> Image:
	var terrain: TileMapLayer = get_terrain(root)
	if terrain == null:
		return null
	var used: Rect2i = terrain.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return null
	var w: int = used.size.x * CELL
	var h: int = used.size.y * CELL
	var dark: PackedByteArray = _blend_noise(w, h, seed_value)
	var light: PackedByteArray = _blend_noise(w, h, seed_value + 7919)

	var grass_cells: Array[Vector2i] = []
	for cell: Vector2i in terrain.get_used_cells():
		if is_grass(terrain.get_cell_atlas_coords(cell)):
			grass_cells.append(cell)
	for cell: Vector2i in grass_cells:
		_fade_cell(terrain, used, cell, w, dark, light)
	var d_cut: Vector2i = _cover_thresholds(dark, grass_cells, used, w)
	var l_cut: Vector2i = _cover_thresholds(light, grass_cells, used, w)

	var out: PackedByteArray = PackedByteArray()
	out.resize(w * h * 4)
	var inner_a: int = roundi(clampf(strength * INNER_ALPHA, 0.0, 1.0) * 255.0)
	var outer_a: int = roundi(clampf(strength * OUTER_ALPHA, 0.0, 1.0) * 255.0)
	var colors: Dictionary = {}
	for cell: Vector2i in grass_cells:
		var pair: Array[Color] = _tone_colors(terrain, cell, colors)
		var ox: int = (cell.x - used.position.x) * CELL
		var oy: int = (cell.y - used.position.y) * CELL
		for y: int in range(oy, oy + CELL):
			for i: int in range(y * w + ox, y * w + ox + CELL):
				var col: Color
				var alpha: int
				if dark[i] > d_cut.x:
					col = pair[0]
					alpha = inner_a if dark[i] > d_cut.y else outer_a
				elif light[i] > l_cut.x:
					col = pair[1]
					alpha = inner_a if light[i] > l_cut.y else outer_a
				else:
					continue
				out[i * 4] = col.r8
				out[i * 4 + 1] = col.g8
				out[i * 4 + 2] = col.b8
				out[i * 4 + 3] = alpha
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, out)


static func make_tone_texture(img: Image) -> PortableCompressedTexture2D:
	var tex: PortableCompressedTexture2D = PortableCompressedTexture2D.new()
	tex.keep_compressed_buffer = true
	tex.create_from_image(img, PortableCompressedTexture2D.COMPRESSION_MODE_LOSSLESS)
	return tex


static func make_tone_node(root: Node, tex: Texture2D) -> Sprite2D:
	var node: Sprite2D = Sprite2D.new()
	node.name = TONE_NAME
	node.centered = false
	node.z_index = GROUND_Z
	node.texture = tex
	node.position = Vector2(get_terrain(root).get_used_rect().position * CELL)
	node.set_meta(DRESS_META, true)
	return node


## Bercak lebar + gerigi sedang + gerigi halus, hasil 0..255 per piksel.
static func _blend_noise(w: int, h: int, seed_value: int) -> PackedByteArray:
	var big: PackedByteArray = _noise_layer(w, h, 13, 10, 0.25, seed_value)
	var mid: PackedByteArray = _noise_layer(w, h, 4, 3, 0.25, seed_value + 1)
	var fine: PackedByteArray = _noise_layer(w, h, 1, 1, 0.28, seed_value + 2)
	var out: PackedByteArray = PackedByteArray()
	out.resize(w * h)
	for i: int in range(out.size()):
		out[i] = (big[i] * 179 + mid[i] * 48 + fine[i] * 28) >> 8
	return out


static func _noise_layer(
	w: int, h: int, step_x: int, step_y: int, freq: float, seed_value: int
) -> PackedByteArray:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_VALUE_CUBIC
	noise.fractal_type = FastNoiseLite.FRACTAL_NONE
	noise.frequency = freq
	noise.seed = seed_value
	var img: Image = noise.get_image(ceili(float(w) / step_x) + 1, ceili(float(h) / step_y) + 1)
	if step_x > 1 or step_y > 1:
		img.resize(
			img.get_width() * step_x, img.get_height() * step_y, Image.INTERPOLATE_CUBIC
		)
	img.crop(w, h)
	img.convert(Image.FORMAT_L8)
	return img.get_data()


static func _fade_cell(
	terrain: TileMapLayer,
	used: Rect2i,
	cell: Vector2i,
	w: int,
	dark: PackedByteArray,
	light: PackedByteArray
) -> void:
	var blocked: Array[Vector2i] = []
	for off: Vector2i in NEIGHBORS_8:
		if not is_grass(terrain.get_cell_atlas_coords(cell + off)):
			blocked.append(off)
	if blocked.is_empty():
		return
	var ox: int = (cell.x - used.position.x) * CELL
	var oy: int = (cell.y - used.position.y) * CELL
	for y: int in range(CELL):
		for x: int in range(CELL):
			var near_sq: int = 1000
			for off: Vector2i in blocked:
				var dx: int = 0 if off.x == 0 else (x + 1 if off.x < 0 else CELL - x)
				var dy: int = 0 if off.y == 0 else (y + 1 if off.y < 0 else CELL - y)
				near_sq = mini(near_sq, dx * dx + dy * dy)
			var dist: float = sqrt(float(near_sq))
			if dist >= FADE_PX:
				continue
			var cut: int = roundi((FADE_PX - dist) / FADE_PX * FADE_WEIGHT * 255.0)
			var i: int = (oy + y) * w + ox + x
			dark[i] = maxi(0, dark[i] - cut)
			light[i] = maxi(0, light[i] - cut)


## Ambang dipilih dari histogram supaya luas bercak selalu sama di peta mana pun.
static func _cover_thresholds(
	data: PackedByteArray, cells: Array[Vector2i], used: Rect2i, w: int
) -> Vector2i:
	var hist: PackedInt32Array = PackedInt32Array()
	hist.resize(256)
	for cell: Vector2i in cells:
		var start: int = (
			(cell.y - used.position.y) * CELL * w + (cell.x - used.position.x) * CELL
		)
		for y: int in range(0, CELL, 2):
			for x: int in range(0, CELL, 2):
				hist[data[start + y * w + x]] += 1
	var total: int = cells.size() * 64
	var seen: int = 0
	var cut: Vector2i = Vector2i(255, 255)
	for v: int in range(255, -1, -1):
		seen += hist[v]
		if cut.y == 255 and seen >= int(total * COVER_INNER):
			cut.y = v
		if seen >= int(total * COVER_OUTER):
			cut.x = v
			break
	return cut


## Warna gelap & terang diturunkan dari warna ubin aslinya, jadi salju tetap salju.
static func _tone_colors(terrain: TileMapLayer, cell: Vector2i, cache: Dictionary) -> Array[Color]:
	var atlas: Vector2i = terrain.get_cell_atlas_coords(cell)
	var key: Vector2i = Vector2i(floori(atlas.x / 4.0), atlas.y)
	if cache.has(key):
		return cache[key]
	var base: Color = Color8(126, 168, 70)
	var source: TileSetAtlasSource = (
		terrain.tile_set.get_source(terrain.get_cell_source_id(cell)) as TileSetAtlasSource
	)
	if source != null and source.texture != null:
		var img: Image = source.texture.get_image()
		if img != null:
			if img.is_compressed():
				img.decompress()
			var tile: Image = img.get_region(Rect2i(key.x * 4 * CELL, key.y * CELL, CELL, CELL))
			tile.convert(Image.FORMAT_RGBA8)
			var sum: Vector3 = Vector3.ZERO
			for y: int in range(CELL):
				for x: int in range(CELL):
					var px: Color = tile.get_pixel(x, y)
					sum += Vector3(px.r, px.g, px.b)
			sum /= float(CELL * CELL)
			base = Color(sum.x, sum.y, sum.z)
	var pair: Array[Color] = [_mul(base, DARK_MUL), _mul(base, LIGHT_MUL)]
	cache[key] = pair
	return pair


static func _mul(c: Color, m: Vector3) -> Color:
	return Color(minf(c.r * m.x, 1.0), minf(c.g * m.y, 1.0), minf(c.b * m.z, 1.0))


# --- Air dalam -------------------------------------------------------------------------------


static func depth_path(root: Node) -> String:
	return tone_path(root).trim_suffix(".res") + "_depth.res"


## Makin jauh dari darat makin biru; null kalau airnya terlalu sempit untuk punya bagian dalam.
static func build_depth_image(root: Node, seed_value: int) -> Image:
	var terrain: TileMapLayer = get_terrain(root)
	if terrain == null:
		return null
	var used: Rect2i = terrain.get_used_rect()
	var water: Array[Vector2i] = []
	for cell: Vector2i in terrain.get_used_cells():
		if is_water(terrain.get_cell_atlas_coords(cell)):
			water.append(cell - used.position)
	if water.is_empty():
		return null
	var w: int = used.size.x * CELL
	var h: int = used.size.y * CELL
	var dist: PackedByteArray = _shore_distance(used.size, water)
	var big: PackedByteArray = _noise_layer(w, h, 13, 10, 0.35, seed_value + 101)
	var fine: PackedByteArray = _noise_layer(w, h, 3, 2, 0.35, seed_value + 102)
	var out: PackedByteArray = PackedByteArray()
	out.resize(w * h * 4)
	var painted: bool = false
	for cell: Vector2i in water:
		for y: int in range(cell.y * CELL, cell.y * CELL + CELL):
			for x: int in range(cell.x * CELL, cell.x * CELL + CELL):
				var i: int = y * w + x
				if dist[i] < DEPTH_FROM[0] * 0.5:
					continue
				var d: float = dist[i] + (big[i] - 128) * 0.1 + (fine[i] - 128) * 0.035
				var rim: int = mini(mini(x, w - 1 - x), mini(y, h - 1 - y))
				d -= maxf(0.0, DEPTH_EDGE_FADE - rim) * 1.4
				if d <= DEPTH_FROM[0]:
					continue
				var level: int = 2 if d > DEPTH_FROM[2] else (1 if d > DEPTH_FROM[1] else 0)
				var col: Color = DEPTH_COLORS[level]
				var dash: Vector3i = Vector3i(floori(float(x) / DEPTH_STREAK_LEN), y, seed_value)
				if posmod(hash(dash), 1000) < (18 if level == 0 else 30):
					col = DEPTH_STREAK
				out[i * 4] = col.r8
				out[i * 4 + 1] = col.g8
				out[i * 4 + 2] = col.b8
				out[i * 4 + 3] = col.a8
				painted = true
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, out) if painted else null


static func make_depth_node(root: Node, tex: Texture2D) -> Sprite2D:
	var node: Sprite2D = make_tone_node(root, tex)
	node.name = DEPTH_NAME
	return node


## Jarak tiap piksel ke darat terdekat (0..250), dihitung di kisi 4 px lalu dihaluskan.
static func _shore_distance(size: Vector2i, water: Array[Vector2i]) -> PackedByteArray:
	var per: int = floori(float(CELL) / DEPTH_STEP)
	var gw: int = size.x * per + 2
	var gh: int = size.y * per + 2
	var grid: PackedFloat32Array = PackedFloat32Array()
	grid.resize(gw * gh)
	for cell: Vector2i in water:
		for y: int in range(per):
			for x: int in range(per):
				grid[(cell.y * per + y + 1) * gw + cell.x * per + x + 1] = DEPTH_FAR
	# Bingkai luar dianggap air supaya tepi peta tidak dikira pantai.
	for x: int in range(gw):
		grid[x] = DEPTH_FAR
		grid[(gh - 1) * gw + x] = DEPTH_FAR
	for y: int in range(gh):
		grid[y * gw] = DEPTH_FAR
		grid[y * gw + gw - 1] = DEPTH_FAR
	var side: float = float(DEPTH_STEP)
	var diag: float = side * sqrt(2.0)
	for y: int in range(1, gh - 1):
		for i: int in range(y * gw + 1, y * gw + gw - 1):
			var near: float = minf(grid[i - 1], grid[i - gw]) + side
			near = minf(near, minf(grid[i - gw - 1], grid[i - gw + 1]) + diag)
			grid[i] = minf(grid[i], near)
	for y: int in range(gh - 2, 0, -1):
		for i: int in range(y * gw + gw - 2, y * gw, -1):
			var near: float = minf(grid[i + 1], grid[i + gw]) + side
			near = minf(near, minf(grid[i + gw + 1], grid[i + gw - 1]) + diag)
			grid[i] = minf(grid[i], near)
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(size.x * per * size.y * per)
	var k: int = 0
	for y: int in range(1, gh - 1):
		for i: int in range(y * gw + 1, y * gw + gw - 1):
			bytes[k] = int(minf(grid[i], DEPTH_FAR))
			k += 1
	var img: Image = Image.create_from_data(
		size.x * per, size.y * per, false, Image.FORMAT_L8, bytes
	)
	img.resize(size.x * CELL, size.y * CELL, Image.INTERPOLATE_BILINEAR)
	return img.get_data()


# --- Rumpun ----------------------------------------------------------------------------------


## Daftar entri untuk LuminaScatterEngine.instantiate_planned_node().
static func plan_plants(
	root: Node, biome: String, density: float, seed_value: int
) -> Array[Dictionary]:
	var planned: Array[Dictionary] = []
	var terrain: TileMapLayer = get_terrain(root)
	if terrain == null or density <= 0.0:
		return planned
	var ctx: Dictionary = _context_without_dress(root)
	var rects: Array[Rect2] = ctx["forbidden_rects"] as Array[Rect2]
	_collect_building_rects(root, Transform2D.IDENTITY, false, rects)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var spots: Array[Vector2] = _cluster_candidates(terrain, ctx["forbidden_pts"], rects)
	_shuffle(spots, rng)
	var area_mpx: float = float(terrain.get_used_rect().get_area()) * CELL * CELL / 1000000.0
	var want: int = maxi(1, roundi(CLUSTERS_PER_MPX * density * area_mpx))
	var gap: float = CLUSTER_GAP / sqrt(maxf(density, 0.25))
	var centers: Array[Vector2] = []
	for spot: Vector2 in spots:
		if centers.size() >= want:
			break
		if _near_any(spot, centers, gap):
			continue
		var group: Array[Dictionary] = _plan_cluster(ctx, spot, biome, rng)
		if group.size() < 2:
			continue
		centers.append(spot)
		LuminaScatterEngine.register_planted_in_context(ctx, group)
		planned.append_array(group)
	return planned


static func _plan_cluster(
	ctx: Dictionary, center: Vector2, biome: String, rng: RandomNumberGenerator
) -> Array[Dictionary]:
	var opts: Dictionary = {
		"preset": "grass_tuft",
		"biome": biome,
		"radius": CLUSTER_RADIUS,
		"count": rng.randi_range(2, 4),
		"min_gap": PLANT_GAP,
		"seed": rng.randi(),
	}
	var group: Array[Dictionary] = LuminaScatterEngine.plan_scatter_nodes(ctx, center, opts)
	if not group.is_empty() and rng.randf() < MID_GRASS_CHANCE * 3.0:
		var mid_opts: Dictionary = opts.duplicate()
		mid_opts["preset"] = "grass_mid"
		mid_opts["count"] = 1
		# Seed yang sama akan memilih titik yang sudah terisi rumpun pertama.
		mid_opts["seed"] = rng.randi()
		var first: Dictionary = group.pop_back()
		var mid: Array[Dictionary] = LuminaScatterEngine.plan_scatter_nodes(ctx, center, mid_opts)
		var clear: bool = not mid.is_empty()
		for other: Dictionary in group:
			if clear and (other["pos"] as Vector2).distance_to(mid[0]["pos"]) < PLANT_GAP:
				clear = false
		group.append(mid[0] if clear else first)
	return group


## Riasan lama diabaikan supaya hasil "terapkan ulang" tidak terhalang rumpunnya sendiri.
static func _context_without_dress(root: Node) -> Dictionary:
	var ctx: Dictionary = LuminaScatterEngine.build_context(root)
	var old: Dictionary = {}
	for node: Node in find_dress_plants(root):
		old[(node as Node2D).position] = true
	if not old.is_empty():
		var kept: Array[Vector2] = []
		for pos: Vector2 in ctx["placed_nature"] as Array[Vector2]:
			if not old.has(pos):
				kept.append(pos)
		ctx["placed_nature"] = kept
	return ctx


## Rumpun tumbuh di pinggir jalan/air dan di kaki benda, bukan di tengah lapangan kosong.
static func _cluster_candidates(
	terrain: TileMapLayer, props: Array[Vector2], rects: Array[Rect2]
) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for cell: Vector2i in terrain.get_used_cells():
		if not is_grass(terrain.get_cell_atlas_coords(cell)):
			continue
		var pos: Vector2 = Vector2(cell * CELL) + Vector2(8.0, 8.0)
		var near: bool = _near_any(pos, props, 60.0)
		if not near:
			for off: Vector2i in NEIGHBORS_4:
				var atlas: Vector2i = terrain.get_cell_atlas_coords(cell + off * 2)
				if atlas.x >= 0 and not is_grass(atlas):
					near = true
					break
		if not near:
			for rect: Rect2 in rects:
				if rect.grow(24.0).has_point(pos):
					near = true
					break
		if near:
			out.append(pos)
	return out


static func _collect_building_rects(
	node: Node, xform: Transform2D, inside: bool, out: Array[Rect2]
) -> void:
	var cur: Transform2D = xform
	if node is Node2D:
		if not (node as Node2D).visible:
			return
		cur = xform * (node as Node2D).transform
	var here: bool = inside or node.scene_file_path.begins_with("res://maps/buildings/")
	if here and node is Sprite2D and (node as Sprite2D).texture != null:
		out.append(cur * (node as Sprite2D).get_rect())
	for child: Node in node.get_children():
		_collect_building_rects(child, cur, here, out)


static func _near_any(pos: Vector2, pts: Array[Vector2], dist: float) -> bool:
	var sq: float = dist * dist
	for p: Vector2 in pts:
		if pos.distance_squared_to(p) < sq:
			return true
	return false


static func _shuffle(items: Array[Vector2], rng: RandomNumberGenerator) -> void:
	for i: int in range(items.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Vector2 = items[i]
		items[i] = items[j]
		items[j] = tmp


# --- Paving ----------------------------------------------------------------------------------


## Sel jalan tanah yang tersambung ke tepi peta (atau jaringan terbesar); kebun terpisah dilewati.
static func find_road_cells(terrain: TileMapLayer) -> Array[Vector2i]:
	var dirt: Dictionary = {}
	for cell: Vector2i in terrain.get_used_cells():
		if is_dirt_road(terrain.get_cell_atlas_coords(cell)):
			dirt[cell] = true
	var used: Rect2i = terrain.get_used_rect()
	var inner: Rect2i = used.grow(-1)
	var roads: Array[Vector2i] = []
	var largest: Array[Vector2i] = []
	while not dirt.is_empty():
		var start: Vector2i = dirt.keys()[0]
		dirt.erase(start)
		var group: Array[Vector2i] = [start]
		var at_edge: bool = false
		var idx: int = 0
		while idx < group.size():
			var cur: Vector2i = group[idx]
			idx += 1
			at_edge = at_edge or not inner.has_point(cur)
			for off: Vector2i in NEIGHBORS_4:
				if dirt.erase(cur + off):
					group.append(cur + off)
		if at_edge:
			roads.append_array(group)
		if group.size() > largest.size():
			largest = group
	return largest if roads.is_empty() else roads


static func make_paving_node(root: Node) -> TileMapLayer:
	var terrain: TileMapLayer = get_terrain(root)
	var tiles: TileSet = load(PAVING_TILESET) as TileSet
	if terrain == null or tiles == null:
		return null
	var source: TileSetAtlasSource = tiles.get_source(0) as TileSetAtlasSource
	var node: TileMapLayer = TileMapLayer.new()
	node.name = PAVING_NAME
	node.z_index = GROUND_Z
	node.tile_set = tiles
	for cell: Vector2i in find_road_cells(terrain):
		var atlas: Vector2i = Vector2i(posmod(cell.x, PAVING_SPAN), posmod(cell.y, PAVING_SPAN))
		if source.has_tile(atlas):
			node.set_cell(cell, 0, atlas)
	if node.get_used_cells().is_empty():
		node.free()
		return null
	return node


# --- Riasan terpasang ------------------------------------------------------------------------


static func plant_parent(root: Node) -> Node:
	var ysorted: Node = root.get_node_or_null(^"YSorted")
	return ysorted if ysorted != null else root


static func find_dress_plants(root: Node) -> Array[Node]:
	var out: Array[Node] = []
	for child: Node in plant_parent(root).get_children():
		if child.has_meta(DRESS_META) and child is NatureProp:
			out.append(child)
	return out


static func find_existing(
	root: Node, tone: bool, plants: bool, paving: bool, depth: bool
) -> Array[Node]:
	var out: Array[Node] = []
	if tone and root.has_node(TONE_NAME):
		out.append(root.get_node(TONE_NAME))
	if depth and root.has_node(DEPTH_NAME):
		out.append(root.get_node(DEPTH_NAME))
	if plants:
		out.append_array(find_dress_plants(root))
	if paving and root.has_node(PAVING_NAME):
		out.append(root.get_node(PAVING_NAME))
	return out

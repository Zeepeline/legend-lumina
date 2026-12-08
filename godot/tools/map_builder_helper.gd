class_name MapBuilderHelper
extends RefCounted

const SPROUT_TREE_SCENE: PackedScene = preload("res://systems/world/sprout_tree.tscn")
const NPC_SCENE: PackedScene = preload("res://systems/npc/npc.tscn")
const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const PORTAL_SCENE: PackedScene = preload("res://systems/world/portal.tscn")
const CHEST_SCENE: PackedScene = preload("res://systems/world/chest.tscn")
const ANIMAL_SCENE: PackedScene = preload("res://systems/world/ambient_animal.tscn")
const FISHING_SPOT_SCENE: PackedScene = preload("res://systems/world/fishing_spot.tscn")
const BUILDING_SCRIPT: Script = preload("res://systems/world/building_prop.gd")
const SPAWN_SCRIPT: Script = preload("res://systems/world/spawn_point.gd")
const BED_SCRIPT: Script = preload("res://systems/world/bed_interactable.gd")
const SEAT_SCRIPT: Script = preload("res://systems/world/seat_interactable.gd")
const STAIR_ZONE_SCRIPT: Script = preload("res://systems/world/stair_zone.gd")

## Pemetaan 47 signature bitmask (N,E,S,W,NE,SE,SW,NW) ke koordinat atlas gnd_edge_sprout.png (Source 1).
const EDGE_SIG_MAP: Dictionary = {
	"11111111": [[0, 0], [1, 0], [2, 0], [3, 0]],
	"00100000": [[0, 2]], "00000000": [[1, 2]], "11110100": [[6, 2]], "11110010": [[7, 2]],
	"10110000": [[8, 2]], "11010000": [[9, 2]], "10100000": [[0, 3], [0, 4]], "01100100": [[1, 3]],
	"01110110": [[2, 3]], "00110010": [[3, 3]], "11111000": [[6, 3]], "11110001": [[7, 3]],
	"01110000": [[8, 3]], "11100000": [[9, 3]], "11101100": [[1, 4]], "10110011": [[3, 4]],
	"11111011": [[4, 4]], "11111101": [[5, 4]], "11100100": [[6, 4]], "01110010": [[7, 4]],
	"01110100": [[8, 4]], "10110010": [[9, 4]], "10000000": [[0, 5]], "11001000": [[1, 5]],
	"11011001": [[2, 5]], "10010001": [[3, 5]], "11110111": [[4, 5]], "11111110": [[5, 5]],
	"11011000": [[6, 5]], "10110001": [[7, 5]], "11101000": [[8, 5]], "11010001": [[9, 5]],
	"01000000": [[0, 6]], "01010000": [[1, 6], [2, 6]], "00010000": [[3, 6]], "01100000": [[4, 6]],
	"00110000": [[5, 6]], "11111100": [[6, 6]], "11110110": [[7, 6]], "11110000": [[0, 7], [1, 7]],
	"11110101": [[2, 7]], "11111010": [[3, 7]], "11000000": [[4, 7]], "10010000": [[5, 7]],
	"11111001": [[6, 7]], "11110011": [[7, 7]],
}


static func load_res(path: String) -> Resource:
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path)


static func create_outdoor_base(map_name: String, ts: TileSet, cols: int, rows: int) -> Dictionary:
	var root: Node2D = Node2D.new()
	root.name = map_name
	root.y_sort_enabled = true
	root.set_meta("is_indoor", false)
	root.set_meta("camera_zoom", 1.25)
	root.set_meta("is_dark_cave", false)

	var dirt: TileMapLayer = TileMapLayer.new()
	dirt.name = "GroundDirt"
	dirt.z_index = -12
	dirt.tile_set = ts
	root.add_child(dirt)
	dirt.owner = root
	fill_dirt_layer(dirt, cols, rows)

	var sand: TileMapLayer = TileMapLayer.new()
	sand.name = "GroundSand"
	sand.z_index = -11
	sand.tile_set = ts
	root.add_child(sand)
	sand.owner = root

	var grass: TileMapLayer = TileMapLayer.new()
	grass.name = "GroundGrass"
	grass.z_index = -10
	grass.tile_set = ts
	root.add_child(grass)
	grass.owner = root

	var ground_spr: Sprite2D = Sprite2D.new()
	ground_spr.name = "GroundSprite"
	ground_spr.z_index = -8
	ground_spr.centered = false
	ground_spr.position = Vector2.ZERO
	root.add_child(ground_spr)
	ground_spr.owner = root

	var water: TileMapLayer = TileMapLayer.new()
	water.name = "GroundWater"
	water.z_index = -7
	water.tile_set = ts
	root.add_child(water)
	water.owner = root

	var ysorted: Node2D = Node2D.new()
	ysorted.name = "YSorted"
	ysorted.y_sort_enabled = true
	root.add_child(ysorted)
	ysorted.owner = root

	var spawns: Node2D = Node2D.new()
	spawns.name = "SpawnPoints"
	root.add_child(spawns)
	spawns.owner = root

	var grid: Array[bool] = []
	grid.resize(cols * rows)
	grid.fill(true)

	var water_grid: Array[bool] = []
	water_grid.resize(cols * rows)
	water_grid.fill(false)

	return {
		"root": root,
		"ground_spr": ground_spr,
		"dirt": dirt,
		"sand": sand,
		"grass": grass,
		"water": water,
		"ysorted": ysorted,
		"spawns": spawns,
		"grid": grid,
		"water_grid": water_grid,
		"cols": cols,
		"rows": rows,
	}


static func fill_dirt_layer(layer: TileMapLayer, cols: int, rows: int) -> void:
	for r: int in rows:
		for c: int in cols:
			var tx: int = (c * 7 + r * 13) % 4
			var ty: int = (c * 3 + r * 5) % 4
			layer.set_cell(Vector2i(c, r), 0, Vector2i(tx, ty))


static func fill_cobble_rect(layer: TileMapLayer, c0: int, r0: int, c1: int, r1: int) -> void:
	for r: int in range(r0, r1 + 1):
		for c: int in range(c0, c1 + 1):
			var tx: int = (c * 5 + r * 11) % 4
			var ty: int = (c * 7 + r * 3) % 4
			layer.set_cell(Vector2i(c, r), 3, Vector2i(tx, ty))


static func carve_cobble_road(
	dirt_layer: TileMapLayer,
	grass_grid: Array[bool],
	cols: int,
	rows: int,
	p0: Vector2,
	p1: Vector2,
	radius: float
) -> void:
	var steps: int = maxi(4, int(p0.distance_to(p1) * 2.0))
	for s: int in steps + 1:
		var t: float = float(s) / float(steps)
		var pt: Vector2 = p0.lerp(p1, t)
		for r: int in rows:
			for c: int in cols:
				var dx: float = (float(c) - pt.x) / radius
				var dy: float = (float(r) - pt.y) / radius
				if dx * dx + dy * dy <= 1.0:
					grass_grid[r * cols + c] = false
					var tx: int = (c * 5 + r * 11) % 4
					var ty: int = (c * 7 + r * 3) % 4
					dirt_layer.set_cell(Vector2i(c, r), 3, Vector2i(tx, ty))


static func carve_ellipse(grid: Array[bool], cols: int, rows: int, center: Vector2, rx: float, ry: float) -> void:
	for r: int in rows:
		for c: int in cols:
			var dx: float = (float(c) - center.x) / rx
			var dy: float = (float(r) - center.y) / ry
			if dx * dx + dy * dy <= 1.0:
				grid[r * cols + c] = false


static func carve_road(grid: Array[bool], cols: int, rows: int, p0: Vector2, p1: Vector2, radius: float) -> void:
	var steps: int = maxi(4, int(p0.distance_to(p1) * 2.0))
	for s: int in steps + 1:
		var t: float = float(s) / float(steps)
		carve_ellipse(grid, cols, rows, p0.lerp(p1, t), radius, radius)


## Pemetaan 47-tile autotile rumput secara deterministik tanpa kecacatan tepi atau lubang sudut.
static func apply_grass_autotile(layer: TileMapLayer, grid: Array[bool], cols: int, rows: int) -> void:
	for _pass: int in 2:
		var snap: Array[bool] = grid.duplicate()
		for r: int in range(1, rows - 1):
			for c: int in range(1, cols - 1):
				var idx: int = r * cols + c
				var n: int = 0
				for oy: int in range(-1, 2):
					for ox: int in range(-1, 2):
						if ox == 0 and oy == 0:
							continue
						if snap[(r + oy) * cols + (c + ox)]:
							n += 1
				if snap[idx] and n <= 2:
					grid[idx] = false
				elif not snap[idx] and n >= 6:
					grid[idx] = true

	for r: int in rows:
		for c: int in cols:
			if not grid[r * cols + c]:
				continue
			var n_on: bool = grid[maxi(0, r - 1) * cols + c]
			var e_on: bool = grid[r * cols + mini(cols - 1, c + 1)]
			var s_on: bool = grid[mini(rows - 1, r + 1) * cols + c]
			var w_on: bool = grid[r * cols + maxi(0, c - 1)]
			var ne_on: bool = n_on and e_on and grid[maxi(0, r - 1) * cols + mini(cols - 1, c + 1)]
			var se_on: bool = s_on and e_on and grid[mini(rows - 1, r + 1) * cols + mini(cols - 1, c + 1)]
			var sw_on: bool = s_on and w_on and grid[mini(rows - 1, r + 1) * cols + maxi(0, c - 1)]
			var nw_on: bool = n_on and w_on and grid[maxi(0, r - 1) * cols + maxi(0, c - 1)]
			var sig: String = "%d%d%d%d%d%d%d%d" % [
				1 if n_on else 0, 1 if e_on else 0, 1 if s_on else 0, 1 if w_on else 0,
				1 if ne_on else 0, 1 if se_on else 0, 1 if sw_on else 0, 1 if nw_on else 0
			]
			var coords_list: Array = EDGE_SIG_MAP.get(sig, [[0, 0]])
			var pick: int = 0
			if sig == "11111111" and coords_list.size() == 4:
				var hv: int = _hash_int(c, r, 107) % 16
				pick = 0 if hv < 12 else hv - 12
			elif coords_list.size() > 1:
				pick = _hash_int(c, r, 109) % coords_list.size()
			var cr: Array = coords_list[pick]
			layer.set_cell(Vector2i(c, r), 1, Vector2i(int(cr[0]), int(cr[1])))


static func _classify_pixel(col: Color, grey_road: bool) -> int:
	var r: float = col.r * 255.0
	var g: float = col.g * 255.0
	var b: float = col.b * 255.0
	var l: float = r + g + b
	if l >= 600.0 and b >= r and b >= g - 4.0:
		return 5
	if b > r + 25.0 and b > g + 4.0:
		return 4
	if (g > r + 10.0 and g > b + 8.0) or (g > r + 25.0 and b < g + 45.0 and b > r) or (g >= r - 6.0 and g > b + 60.0):
		return 1
	if grey_road and (maxf(r, maxf(g, b)) - minf(r, minf(g, b))) < 40.0 and l > 200.0:
		return 2
	if l < 120.0:
		return 2
	if r > b + 30.0 and r >= g:
		return 2
	return 1


## Membaca peta tanah kustom gnd_<id>_custom.png dan membangun TileMapLayer 47-tile + air + pasir + jalan.
static func build_ground_from_custom_png(
	m: Dictionary,
	region_id: StringName,
	biome: StringName,
	use_cobble: bool,
	extra_roads: Array[Array] = [],
	bridges: Array[Rect2i] = []
) -> void:
	var dirt: TileMapLayer = m["dirt"]
	var sand: TileMapLayer = m["sand"]
	var grass: TileMapLayer = m["grass"]
	var water: TileMapLayer = m["water"]
	var grid: Array[bool] = m["grid"]
	var water_grid: Array[bool] = m["water_grid"]
	var cols: int = int(m["cols"])
	var rows: int = int(m["rows"])

	var ground_spr: Sprite2D = m.get("ground_spr") as Sprite2D
	var rel_path: String = "res://assets/art/ground/gnd_%s_custom.png" % str(region_id)
	var abs_path: String = ProjectSettings.globalize_path(rel_path)
	var img: Image = Image.load_from_file(abs_path)
	if img == null or img.is_empty():
		push_warning("MapBuilderHelper: custom ground tidak ditemukan: %s" % rel_path)
		fill_dirt_layer(dirt, cols, rows)
		apply_grass_autotile(grass, grid, cols, rows)
		return

	if ground_spr != null:
		ground_spr.texture = load_res(rel_path) as Texture2D

	var iw: int = img.get_width()
	var ih: int = img.get_height()
	var foam_grid: Array[bool] = []
	foam_grid.resize(cols * rows)
	foam_grid.fill(false)

	for r: int in rows:
		for c: int in cols:
			var cg: int = 0
			var cr: int = 0
			var cw: int = 0
			var cf: int = 0
			for dy: int in [3, 7, 11, 14]:
				for dx: int in [3, 7, 11, 14]:
					var sx: int = clampi(c * 16 + dx, 0, iw - 1)
					var sy: int = clampi(r * 16 + dy, 0, ih - 1)
					var cls: int = _classify_pixel(img.get_pixel(sx, sy), use_cobble)
					if cls == 5:
						cf += 1
					elif cls == 4:
						cw += 1
					elif cls == 2:
						cr += 1
					else:
						cg += 1
			var idx: int = r * cols + c
			if cw >= 8:
				water_grid[idx] = true
				grid[idx] = false
			elif cf >= 8:
				foam_grid[idx] = true
				grid[idx] = false
			elif cr > cg:
				grid[idx] = false
			else:
				grid[idx] = true

	# Buih (5) hanya dianggap air bila menempel langsung ke sel air sejati (4)
	for r: int in rows:
		for c: int in cols:
			var idx: int = r * cols + c
			if not foam_grid[idx]:
				continue
			var adj_water: bool = false
			for oy: int in range(-1, 2):
				for ox: int in range(-1, 2):
					var nr: int = r + oy
					var nc: int = c + ox
					if nr >= 0 and nr < rows and nc >= 0 and nc < cols and water_grid[nr * cols + nc]:
						adj_water = true
						break
				if adj_water:
					break
			if adj_water:
				water_grid[idx] = true
			else:
				grid[idx] = true

	# Bersihkan air terisolasi agar genangan/bintik toska kecil menjadi rumput normal
	var wsnap: Array[bool] = water_grid.duplicate()
	for r: int in rows:
		for c: int in cols:
			var idx: int = r * cols + c
			if not wsnap[idx]:
				continue
			var n: int = 0
			for oy: int in range(-1, 2):
				for ox: int in range(-1, 2):
					if ox == 0 and oy == 0:
						continue
					var nr: int = clampi(r + oy, 0, rows - 1)
					var nc: int = clampi(c + ox, 0, cols - 1)
					if wsnap[nr * cols + nc]:
						n += 1
			if n <= 3:
				water_grid[idx] = false
				grid[idx] = true

	for seg: Array in extra_roads:
		carve_road(grid, cols, rows, seg[0], seg[1], float(seg[2]))
		var steps: int = maxi(4, int((seg[0] as Vector2).distance_to(seg[1] as Vector2) * 2.0))
		for s: int in steps + 1:
			var pt: Vector2 = (seg[0] as Vector2).lerp(seg[1] as Vector2, float(s) / float(steps))
			var rad: int = ceili(float(seg[2]))
			for r2: int in range(maxi(0, int(pt.y) - rad), mini(rows, int(pt.y) + rad + 1)):
				for c2: int in range(maxi(0, int(pt.x) - rad), mini(cols, int(pt.x) + rad + 1)):
					water_grid[r2 * cols + c2] = false

	for br: Rect2i in bridges:
		for r2: int in range(maxi(0, br.position.y), mini(rows, br.end.y)):
			for c2: int in range(maxi(0, br.position.x), mini(cols, br.end.x)):
				water_grid[r2 * cols + c2] = false
				grid[r2 * cols + c2] = false

	# Gambar pasir pantai di daratan yang berbatasan air + cat air
	for r: int in rows:
		for c: int in cols:
			var idx: int = r * cols + c
			if water_grid[idx]:
				water.set_cell(Vector2i(c, r), 2, Vector2i(0, 0))
				sand.set_cell(Vector2i(c, r), 4, Vector2i((c * 3 + r) % 4, (r * 5) % 4))
				continue
			var near_water: bool = false
			for oy: int in range(-1, 2):
				for ox: int in range(-1, 2):
					var nr: int = r + oy
					var nc: int = c + ox
					if nr >= 0 and nr < rows and nc >= 0 and nc < cols and water_grid[nr * cols + nc]:
						near_water = true
						break
				if near_water:
					break
			if near_water:
				sand.set_cell(Vector2i(c, r), 4, Vector2i((c * 5 + r) % 4, (c + r * 3) % 4))
				if grid[idx]:
					grid[idx] = false
			if use_cobble and not grid[idx] and not water_grid[idx]:
				var tx: int = (c * 5 + r * 11) % 4
				var ty: int = (c * 7 + r * 3) % 4
				dirt.set_cell(Vector2i(c, r), 3, Vector2i(tx, ty))

	apply_grass_autotile(grass, grid, cols, rows)
	_apply_biome_modulation(dirt, sand, grass, water, biome)


static func _apply_biome_modulation(
	dirt: TileMapLayer,
	sand: TileMapLayer,
	grass: TileMapLayer,
	water: TileMapLayer,
	biome: StringName
) -> void:
	match biome:
		&"forest":
			grass.modulate = Color(0.84, 0.92, 0.84)
			dirt.modulate = Color(0.86, 0.78, 0.72)
		&"deepwood":
			grass.modulate = Color(0.72, 0.84, 0.76)
			dirt.modulate = Color(0.76, 0.70, 0.66)
		&"meadow":
			grass.modulate = Color(1.04, 1.04, 0.94)
		&"swamp":
			grass.modulate = Color(0.70, 0.80, 0.62)
			dirt.modulate = Color(0.76, 0.72, 0.60)
			sand.modulate = Color(0.78, 0.76, 0.66)
			water.modulate = Color(0.72, 0.84, 0.72)
		&"snow":
			grass.modulate = Color(1.32, 1.44, 1.56)
			dirt.modulate = Color(0.86, 0.90, 0.96)
			sand.modulate = Color(1.04, 1.08, 1.14)
			water.modulate = Color(0.82, 0.96, 1.10)
		&"city":
			grass.modulate = Color(0.95, 0.98, 0.92)


static func paint_water_ellipse(water: TileMapLayer, grid: Array[bool], cols: int, rows: int, center: Vector2, rx: float, ry: float) -> void:
	for r: int in rows:
		for c: int in cols:
			var dx: float = (float(c) - center.x) / rx
			var dy: float = (float(r) - center.y) / ry
			if dx * dx + dy * dy <= 1.0:
				water.set_cell(Vector2i(c, r), 2, Vector2i(0, 0))
				grid[r * cols + c] = false


static func clear_water_rect(water: TileMapLayer, c0: int, r0: int, c1: int, r1: int) -> void:
	for r: int in range(r0, r1 + 1):
		for c: int in range(c0, c1 + 1):
			water.erase_cell(Vector2i(c, r))


static var _ground_img_cache: Dictionary = {}


static func _is_on_visual_water(root: Node, pos: Vector2) -> bool:
	var region_key: String = String(root.name).to_lower()
	if region_key in ["kgate", "kpasar", "kbawah", "kpermukiman", "kakademi", "village", "road", "cave", "trainingglade"]:
		return false
	if not _ground_img_cache.has(region_key):
		var rel: String = "res://assets/art/ground/gnd_%s_custom.png" % region_key
		var abs_path: String = ProjectSettings.globalize_path(rel)
		if FileAccess.file_exists(abs_path):
			_ground_img_cache[region_key] = Image.load_from_file(abs_path)
		else:
			_ground_img_cache[region_key] = null
	var img: Image = _ground_img_cache[region_key] as Image
	if img == null or img.is_empty():
		return false
	var w: int = img.get_width()
	var h: int = img.get_height()
	var cx: int = int(round(pos.x))
	var cy: int = int(round(pos.y))
	var is_snow: bool = region_key == "snow"
	for dy: int in range(-12, 13, 2):
		var py: int = cy + dy
		if py < 0 or py >= h:
			continue
		for dx: int in range(-12, 13, 2):
			var px: int = cx + dx
			if px < 0 or px >= w:
				continue
			var c: Color = img.get_pixel(px, py)
			var r: float = c.r * 255.0
			var b: float = c.b * 255.0
			if is_snow:
				if b > r + 35.0 and r < 150.0 and b > 110.0:
					return true
			else:
				if b > r + 18.0 and b > 120.0:
					return true
	return false


static func add_tree(
	ysorted: Node2D,
	root: Node,
	node_name: String,
	pos: Vector2,
	variant: String,
	is_young: bool = false
) -> void:
	if _is_on_visual_water(root, pos):
		return
	var t_inst: SproutTree = SPROUT_TREE_SCENE.instantiate() as SproutTree
	t_inst.name = node_name
	t_inst.position = pos
	t_inst.variant = variant
	t_inst.young = is_young
	ysorted.add_child(t_inst)
	t_inst.owner = root


static func add_tree_ring(
	ysorted: Node2D,
	root: Node,
	w: int,
	h: int,
	step: int,
	variant_a: String,
	variant_b: String,
	skip_rects: Array[Rect2]
) -> void:
	var idx: int = 0
	var pts: Array[Vector2] = []
	for x: int in range(56, w - 40, step):
		pts.append(Vector2(x, 62 + ((x * 7) % 24)))
		pts.append(Vector2(x + 16, h - 42 - ((x * 5) % 22)))
	for y: int in range(110, h - 90, step):
		pts.append(Vector2(52 + ((y * 5) % 22), y))
		pts.append(Vector2(w - 52 - ((y * 7) % 22), y + 14))
	for p: Vector2 in pts:
		var blocked: bool = false
		for sr: Rect2 in skip_rects:
			if sr.has_point(p):
				blocked = true
				break
		if not blocked:
			add_tree(ysorted, root, "RingTree_%d" % idx, p, variant_a if idx % 2 == 0 else variant_b)
			idx += 1


## Memasang deretan pohon HANYA di tepi luar kontinen (tepi yang menyentuh wilayah lain dibiarkan terbuka).
static func add_open_tree_border(
	ysorted: Node2D,
	root: Node,
	region_id: StringName,
	w: int,
	h: int,
	step: int,
	variant_a: String,
	variant_b: String,
	skip_rects: Array[Rect2] = [],
	organic: bool = false
) -> void:
	if organic:
		var placed: Array[Vector2] = []
		var idx_organic: int = 0
		for side: String in ["N", "S", "W", "E"]:
			idx_organic = _add_organic_border_side(
				ysorted, root, region_id, w, h, step, variant_a, variant_b,
				skip_rects, side, placed, idx_organic
			)
		return

	var idx: int = 0
	var x: int = 44
	while x < w - 36:
		if not WorldLayout.is_point_on_shared_edge(region_id, "N", float(x), 24.0):
			var p_n: Vector2 = Vector2(float(x), 46.0 + float((x * 7) % 18))
			if not _in_any_rect(p_n, skip_rects):
				add_tree(ysorted, root, "BorderTree_%d" % idx, p_n, variant_a if idx % 2 == 0 else variant_b, _should_be_young(region_id, p_n))
				idx += 1
		if not WorldLayout.is_point_on_shared_edge(region_id, "S", float(x), 24.0):
			var p_s: Vector2 = Vector2(float(x + 12), float(h) - 24.0 - float((x * 5) % 18))
			if not _in_any_rect(p_s, skip_rects):
				add_tree(ysorted, root, "BorderTree_%d" % idx, p_s, variant_b if idx % 2 == 0 else variant_a, _should_be_young(region_id, p_s))
				idx += 1
		x += step

	var y: int = 96
	while y < h - 72:
		if not WorldLayout.is_point_on_shared_edge(region_id, "W", float(y), 24.0):
			var p_w: Vector2 = Vector2(36.0 + float((y * 5) % 18), float(y))
			if not _in_any_rect(p_w, skip_rects):
				add_tree(ysorted, root, "BorderTree_%d" % idx, p_w, variant_a if idx % 2 == 0 else variant_b, _should_be_young(region_id, p_w))
				idx += 1
		if not WorldLayout.is_point_on_shared_edge(region_id, "E", float(y), 24.0):
			var p_e: Vector2 = Vector2(float(w) - 36.0 - float((y * 7) % 18), float(y + 10))
			if not _in_any_rect(p_e, skip_rects):
				add_tree(ysorted, root, "BorderTree_%d" % idx, p_e, variant_b if idx % 2 == 0 else variant_a, _should_be_young(region_id, p_e))
				idx += 1
		y += step


## Membentuk rumpun asimetris di tepi wilayah liar. Jarak antarrumpun sengaja lebih besar
## daripada jarak antarbatang di dalam rumpun supaya siluet hutan tidak menjadi pagar lurus.
static func _add_organic_border_side(
	ysorted: Node2D,
	root: Node,
	region_id: StringName,
	w: int,
	h: int,
	step: int,
	variant_a: String,
	variant_b: String,
	skip_rects: Array[Rect2],
	side: String,
	placed: Array[Vector2],
	start_idx: int
) -> int:
	var idx: int = start_idx
	var side_seed: int = String(region_id).hash() + side.hash()
	var length: int = w if side == "N" or side == "S" else h
	var along: int = 46 + (_hash_int(length, step, side_seed) % 31)
	var cluster_idx: int = 0
	while along < length - 44:
		var cluster_hash: int = _hash_int(along, cluster_idx, side_seed)
		var member_count: int = 2 + (cluster_hash % 3)
		for member: int in member_count:
			var member_hash: int = _hash_int(along, member, cluster_hash + 17)
			var along_offset: float = float((member_hash % 61) - 30)
			var inward: float = 30.0 + float(_hash_int(member, along, member_hash + 23) % 49)
			var edge_pos: float = float(along) + along_offset
			var pos: Vector2
			match side:
				"N":
					pos = Vector2(edge_pos, inward)
				"S":
					pos = Vector2(edge_pos, float(h) - inward)
				"W":
					pos = Vector2(inward, edge_pos)
				_:
					pos = Vector2(float(w) - inward, edge_pos)
			if pos.x < 28.0 or pos.x > float(w) - 28.0 or pos.y < 28.0 or pos.y > float(h) - 28.0:
				continue
			if WorldLayout.is_point_on_shared_edge(region_id, side, edge_pos, 28.0):
				continue
			if _in_any_rect(pos, skip_rects) or _too_close(pos, placed, 36.0):
				continue
			var variant: String = variant_a if (member_hash % 10) < 6 else variant_b
			add_tree(ysorted, root, "BorderTree_%d" % idx, pos, variant, _should_be_young(region_id, pos))
			placed.append(pos)
			idx += 1
		cluster_idx += 1
		var gap_hash: int = _hash_int(along, cluster_idx, side_seed + 31)
		along += maxi(step, 72) + 38 + (gap_hash % 67)
	return idx


## Membentuk batas collider tepi peta HANYA di sisi yang mengarah keluar Benua Lumina.
static func add_open_borders(root: Node2D, region_id: StringName) -> void:
	var rects: Array[Rect2] = WorldLayout.outer_boundary_rects(region_id, 12.0)
	if not rects.is_empty():
		add_borders(root, rects)


const FARM_TILESET: String = "res://maps/tilesets/lumina_overworld.tres"
const FARM_CROPS: Dictionary = {
	&"cabbage": "res://assets/art/props/crop_cabbage.png",
	&"carrot": "res://assets/art/props/crop_carrot.png",
	&"wheat": "res://assets/art/props/crop_wheat.png",
	&"pumpkin": "res://assets/art/props/crop_pumpkin.png",
}


## Petak ladang dari tile: tanah garap (baris 3 kol 0..1), baris paling bawah tunas (kol 2..3),
## tepi tanggul (baris 10, mask atas=1 kanan=2 bawah=4 kiri=8), dan sprite tanaman Y-sort
## (satu jenis per baris, sesekali kosong). `rect` dalam koordinat tile 16 px.
static func add_farm_plot(root: Node2D, ysorted: Node2D, plot_name: String, rect: Rect2i, crop_rows: Array[StringName], seed_val: int) -> void:
	var soil: TileMapLayer = _farm_layer(root, "GroundFarm")
	var edge: TileMapLayer = _farm_layer(root, "GroundFarmEdge")
	var last_row: int = rect.end.y - 1
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var c: Vector2i = Vector2i(x, y)
			var col: int = (2 if y == last_row else 0) + (x & 1)
			soil.set_cell(c, 0, Vector2i(col, 3))
			var mask: int = 0
			if y == rect.position.y:
				mask |= 1
			if x == rect.end.x - 1:
				mask |= 2
			if y == last_row:
				mask |= 4
			if x == rect.position.x:
				mask |= 8
			if mask > 0:
				edge.set_cell(c, 0, Vector2i(mask, 10))
			else:
				edge.erase_cell(c)
			# Bunga/tepian rumput lama di bawah petak tidak boleh menembus tanah
			for ln: String in ["GroundDeco", "GroundEdge"]:
				var l: TileMapLayer = root.get_node_or_null(ln) as TileMapLayer
				if l != null:
					l.erase_cell(c)
	if crop_rows.is_empty():
		return
	var idx: int = 0
	for y: int in range(rect.position.y, last_row):
		var kind: StringName = crop_rows[(y - rect.position.y) % crop_rows.size()]
		var tex: Texture2D = load_res(String(FARM_CROPS[kind])) as Texture2D
		if tex == null:
			continue
		for x: int in range(rect.position.x, rect.end.x):
			var h: int = _hash_int(x, y, seed_val)
			if (h >> 5) % 100 < 8:
				continue  # petak kosong sesekali supaya tidak terlalu seragam
			var spr: Sprite2D = Sprite2D.new()
			spr.name = "%s_%s_%d" % [plot_name, String(kind).capitalize(), idx]
			spr.texture = tex
			spr.offset = Vector2(0.0, -float(tex.get_height()) * 0.5)
			spr.position = Vector2(float(x * 16 + 8 + (h >> 13) % 3 - 1), float(y * 16 + 16))
			ysorted.add_child(spr)
			spr.owner = root
			idx += 1


## Kebun desa (di dalam pagar yang sudah ada). Rect dalam tile; baris tanaman berulang.
static func add_village_farms(root: Node2D, ysorted: Node2D) -> void:
	# Kebun Lastri (pagar x 88..224, y 358..474)
	add_farm_plot(root, ysorted, "FarmLastri", Rect2i(7, 23, 6, 6),
		[&"cabbage", &"carrot", &"wheat", &"pumpkin", &"carrot"] as Array[StringName], 11)
	# Kebun Arka (pagar x 586..738, y 482..598)
	add_farm_plot(root, ysorted, "FarmArka", Rect2i(38, 31, 7, 5),
		[&"pumpkin", &"cabbage", &"wheat", &"carrot"] as Array[StringName], 23)
	# Kebun timur dekat Pandai Besi (pagar x 828..952, y 328..398)
	add_farm_plot(root, ysorted, "FarmEast", Rect2i(53, 21, 6, 3),
		[&"wheat", &"cabbage"] as Array[StringName], 37)


static func _farm_layer(root: Node2D, layer_name: String) -> TileMapLayer:
	var l: TileMapLayer = root.get_node_or_null(layer_name) as TileMapLayer
	if l != null:
		return l
	l = TileMapLayer.new()
	l.name = layer_name
	l.z_index = -7
	l.tile_set = load_res(FARM_TILESET) as TileSet
	root.add_child(l)
	l.owner = root
	# Tepat di atas GroundEdge (urutan pohon menentukan gambar di z yang sama)
	var anchor: Node = root.get_node_or_null("GroundFarm") if layer_name == "GroundFarmEdge" else root.get_node_or_null("GroundEdge")
	if anchor != null:
		root.move_child(l, anchor.get_index() + 1)
	return l


static func add_prop(
	parent: Node,
	scene_root: Node,
	prop_name: String,
	tex_path: String,
	pos: Vector2,
	col_sz: Vector2,
	walkable_z: int = 0
) -> void:
	add_scaled_prop(parent, scene_root, prop_name, tex_path, pos, 1.0, col_sz, walkable_z)


const BUSH_TEX_TO_KIND: Dictionary = {
	"res://assets/art/nature/bush_green.png": "bush_green",
	"res://assets/art/nature/bush_berry.png": "bush_berry",
	"res://assets/art/nature/bush_swamp.png": "bush_swamp",
	"res://assets/art/nature/bush_snow.png": "bush_snow",
	"res://assets/art/props/acad_bush_flower.png": "bush_flower",
}


static func add_scaled_prop(
	parent: Node,
	scene_root: Node,
	prop_name: String,
	tex_path: String,
	pos: Vector2,
	scale_val: float,
	col_sz: Vector2,
	walkable_z: int = 0
) -> void:
	if parent is Node2D and BUSH_TEX_TO_KIND.has(tex_path) and is_equal_approx(scale_val, 1.0):
		add_nature_prop(parent as Node2D, scene_root, prop_name, String(BUSH_TEX_TO_KIND[tex_path]), pos)
		return
	var tex: Texture2D = load_res(tex_path) as Texture2D
	if tex == null:
		return
	if col_sz == Vector2.ZERO:
		var spr: Sprite2D = Sprite2D.new()
		spr.name = prop_name
		spr.position = pos
		spr.texture = tex
		spr.scale = Vector2(scale_val, scale_val)
		spr.offset = Vector2(0.0, -float(tex.get_height()) * 0.5)
		spr.z_index = walkable_z
		parent.add_child(spr)
		spr.owner = scene_root
		return

	var body: StaticBody2D = StaticBody2D.new()
	body.name = prop_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0
	parent.add_child(body)
	body.owner = scene_root

	var spr_b: Sprite2D = Sprite2D.new()
	spr_b.name = "Sprite2D"
	spr_b.texture = tex
	spr_b.scale = Vector2(scale_val, scale_val)
	spr_b.offset = Vector2(0.0, -float(tex.get_height()) * 0.5)
	body.add_child(spr_b)
	spr_b.owner = scene_root

	var col: CollisionShape2D = CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = col_sz
	col.shape = rect
	col.position = Vector2(0.0, -col_sz.y * 0.5)
	body.add_child(col)
	col.owner = scene_root

	var lower_path: String = tex_path.to_lower()
	if lower_path.contains("bench") or lower_path.contains("chair") or lower_path.contains("stool"):
		var seat: Area2D = Area2D.new()
		seat.name = "SeatInteractable"
		seat.collision_layer = 64
		seat.collision_mask = 0
		seat.position = Vector2.ZERO
		seat.set_script(SEAT_SCRIPT)
		body.add_child(seat)
		seat.owner = scene_root
		var seat_shape: CollisionShape2D = CollisionShape2D.new()
		seat_shape.name = "CollisionShape2D"
		var seat_circle: CircleShape2D = CircleShape2D.new()
		seat_circle.radius = maxf(18.0, col_sz.x * 0.55)
		seat_shape.shape = seat_circle
		seat.add_child(seat_shape)
		seat_shape.owner = scene_root


static func add_atlas_prop(
	parent: Node,
	scene_root: Node,
	prefix: String,
	atlas_tex: Texture2D,
	region: Rect2,
	scale_f: float,
	pos: Vector2,
	col_sz: Vector2
) -> void:
	var at: AtlasTexture = AtlasTexture.new()
	at.atlas = atlas_tex
	at.region = region
	if col_sz != Vector2.ZERO:
		var body: StaticBody2D = StaticBody2D.new()
		body.name = "%s_%d_%d" % [prefix, int(pos.x), int(pos.y)]
		body.position = pos
		body.collision_layer = 1
		body.collision_mask = 0
		parent.add_child(body)
		body.owner = scene_root

		var spr: Sprite2D = Sprite2D.new()
		spr.name = "Sprite2D"
		spr.texture = at
		spr.scale = Vector2(scale_f, scale_f)
		spr.offset = Vector2(0.0, -region.size.y * 0.5)
		body.add_child(spr)
		spr.owner = scene_root

		var col: CollisionShape2D = CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var rect: RectangleShape2D = RectangleShape2D.new()
		rect.size = col_sz
		col.shape = rect
		col.position = Vector2(0.0, -col_sz.y * 0.5)
		body.add_child(col)
		col.owner = scene_root
	else:
		var spr: Sprite2D = Sprite2D.new()
		spr.name = "%s_%d_%d" % [prefix, int(pos.x), int(pos.y)]
		spr.position = pos
		spr.texture = at
		spr.scale = Vector2(scale_f, scale_f)
		spr.offset = Vector2(0.0, -region.size.y * 0.5)
		spr.z_index = -5
		parent.add_child(spr)
		spr.owner = scene_root


## Menyebarkan rumpun pohon bioma, semak, batu, kayu, lumut, jamur, bunga, dan hiasan air secara organik & deterministik.
static func populate_nature_and_deco(
	m: Dictionary,
	region_id: StringName,
	biome: StringName,
	avoid_pts: Array[Vector2] = [],
	extra_skips: Array[Rect2] = []
) -> void:
	var root: Node2D = m["root"]
	var ysorted: Node2D = m["ysorted"]
	var grid: Array[bool] = m["grid"]
	var water_grid: Array[bool] = m["water_grid"]
	var cols: int = int(m["cols"])
	var rows: int = int(m["rows"])

	var keep_pts: Array[Vector2] = avoid_pts.duplicate()
	var placed_trees: Array[Vector2] = []
	for ch: Node in ysorted.get_children():
		if ch is SproutTree:
			placed_trees.append((ch as Node2D).position)
		elif ch is Node2D:
			var n2: Node2D = ch as Node2D
			keep_pts.append(n2.position)
	var spawns_node: Node = root.get_node_or_null("SpawnPoints")
	if spawns_node != null:
		for s: Node in spawns_node.get_children():
			if s is Node2D:
				keep_pts.append((s as Node2D).position)
	for ch: Node in root.get_children():
		if ch is Portal:
			keep_pts.append((ch as Node2D).position)

	var seed_val: int = _hash_int(cols, rows, String(region_id).hash())
	var step_cells: int = 3
	var min_tree_dist: float = 56.0
	var tree_threshold: int = 58
	var max_trees: int = 120
	if biome == &"deepwood":
		step_cells = 2
		min_tree_dist = 46.0
		tree_threshold = 30
		max_trees = 260
	elif biome == &"forest":
		step_cells = 2
		min_tree_dist = 48.0
		tree_threshold = 36
		max_trees = 130
	elif biome == &"snow" or biome == &"swamp":
		step_cells = 3
		min_tree_dist = 58.0
		tree_threshold = 52
		max_trees = 70
	elif biome == &"city":
		step_cells = 4
		min_tree_dist = 78.0
		tree_threshold = 72
		max_trees = 24
	elif biome == &"village":
		step_cells = 4
		min_tree_dist = 76.0
		tree_threshold = 76
		max_trees = 14

	var added_trees: int = 0
	if biome == &"city":
		# Kota besar tetap memakai ritme teratur seperti pohon jalan dan taman terencana.
		for r: int in range(3, rows - 3, step_cells):
			for c: int in range(3, cols - 3, step_cells):
				if added_trees >= max_trees:
					break
				if not _is_clear_grass_block(grid, water_grid, cols, rows, c, r, 1):
					continue
				var score: int = _hash_int(c, r, seed_val) % 100
				if score < tree_threshold:
					continue
				var ox: float = float((_hash_int(c, r, seed_val + 3) % 18) - 9)
				var oy: float = float((_hash_int(c, r, seed_val + 7) % 18) - 9)
				var pos: Vector2 = Vector2(float(c) * 16.0 + 8.0 + ox, float(r) * 16.0 + 8.0 + oy)
				if _in_any_rect(pos, extra_skips) or _tree_canopy_blocks_any(pos, keep_pts) or _too_close(pos, placed_trees, min_tree_dist):
					continue
				var variant: String = _pick_biome_tree(biome, _hash_int(c, r, seed_val + 11))
				add_tree(ysorted, root, "NatTree_%d" % added_trees, pos, variant)
				placed_trees.append(pos)
				added_trees += 1
	else:
		# Desa dan alam liar memakai rumpun 2-4 pohon dengan ruang kosong lebar antarrumpun.
		var cluster_step: int = 9 if biome == &"village" else (6 if biome == &"deepwood" else (7 if biome == &"forest" else 8))
		var cluster_threshold: int = 73 if biome == &"village" else (34 if biome == &"deepwood" else (48 if biome == &"forest" else 58))
		var cluster_gap: float = 138.0 if biome == &"village" else (94.0 if biome == &"deepwood" else (108.0 if biome == &"forest" else 118.0))
		var cluster_centers: Array[Vector2] = []
		for r: int in range(4, rows - 4, cluster_step):
			for c: int in range(4, cols - 4, cluster_step):
				if added_trees >= max_trees:
					break
				var cluster_hash: int = _hash_int(c, r, seed_val + 83)
				if (cluster_hash % 100) < cluster_threshold:
					continue
				var center: Vector2 = Vector2(
					float(c) * 16.0 + 8.0 + float((_hash_int(c, r, seed_val + 89) % 31) - 15),
					float(r) * 16.0 + 8.0 + float((_hash_int(c, r, seed_val + 97) % 31) - 15)
				)
				if _in_any_rect(center, extra_skips) or _tree_canopy_blocks_any(center, keep_pts) or _too_close(center, cluster_centers, cluster_gap):
					continue
				var member_count: int = 2 + (cluster_hash % 3)
				var cluster_points: Array[Vector2] = []
				for member: int in member_count:
					if added_trees >= max_trees:
						break
					var member_hash: int = _hash_int(c + member, r - member, cluster_hash + 101)
					var angle: float = float(member_hash % 628) / 100.0 + float(member) * 2.399963
					var radius: float = 8.0 if member == 0 else 38.0 + float(member_hash % 29)
					var pos: Vector2 = center + Vector2(cos(angle) * radius, sin(angle) * radius * 0.72)
					var cell: Vector2i = Vector2i(int(pos.x / 16.0), int(pos.y / 16.0))
					if cell.x < 2 or cell.x >= cols - 2 or cell.y < 2 or cell.y >= rows - 2:
						continue
					if not _is_clear_grass_block(grid, water_grid, cols, rows, cell.x, cell.y, 1):
						continue
					if _in_any_rect(pos, extra_skips) or _tree_canopy_blocks_any(pos, keep_pts):
						continue
					if _too_close(pos, placed_trees, 36.0) or _too_close(pos, cluster_points, 36.0):
						continue
					var variant: String = _pick_biome_tree(biome, member_hash + 109)
					var is_young: bool = biome != &"village" and (member_hash % 100) < 18
					add_tree(ysorted, root, "NatTree_%d" % added_trees, pos, variant, is_young)
					placed_trees.append(pos)
					cluster_points.append(pos)
					added_trees += 1
				if not cluster_points.is_empty():
					cluster_centers.append(center)

	# Dekorasi berikutnya perlu menjaga jarak dari seluruh pohon, termasuk anggota rumpun baru.
	keep_pts.append_array(placed_trees)

	# Semak, batu, bunga, dan clutter organik di tanah rumput
	var max_deco: int = 280 if biome == &"deepwood" else (160 if biome == &"forest" else (110 if biome == &"river" else (42 if biome == &"city" else 76)))
	var added_deco: int = 0
	var placed_deco: Array[Vector2] = []
	for r: int in range(2, rows - 2, 2):
		for c: int in range(2, cols - 2, 2):
			if added_deco >= max_deco:
				break
			var idx: int = r * cols + c
			if not grid[idx] or water_grid[idx]:
				continue
			var hv: int = _hash_int(c, r, seed_val + 29) % 100
			if hv < 82:
				continue
			var pos: Vector2 = Vector2(float(c) * 16.0 + float((_hash_int(c, r, 41) % 12) + 2), float(r) * 16.0 + float((_hash_int(c, r, 43) % 12) + 2))
			if _in_any_rect(pos, extra_skips) or _too_close(pos, keep_pts, 36.0) or _too_close(pos, placed_deco, 32.0):
				continue
			var kind: int = _hash_int(c, r, seed_val + 53) % 10
			_spawn_biome_deco(ysorted, root, biome, kind, added_deco, pos)
			placed_deco.append(pos)
			added_deco += 1

	# Hiasan air di sungai/danau/rawa
	var max_wdeco: int = 38
	var added_w: int = 0
	var placed_w: Array[Vector2] = []
	for r: int in range(1, rows - 1, 2):
		for c: int in range(1, cols - 1, 2):
			if added_w >= max_wdeco:
				break
			var idx: int = r * cols + c
			if not water_grid[idx]:
				continue
			var near_land: bool = (not water_grid[r * cols + maxi(0, c - 1)]) or (not water_grid[r * cols + mini(cols - 1, c + 1)]) or (not water_grid[maxi(0, r - 1) * cols + c]) or (not water_grid[mini(rows - 1, r + 1) * cols + c])
			if not near_land and (_hash_int(c, r, 71) % 10) > 2:
				continue
			if (_hash_int(c, r, seed_val + 67) % 100) < 74:
				continue
			var pos: Vector2 = Vector2(float(c) * 16.0 + 8.0, float(r) * 16.0 + 8.0)
			if _too_close(pos, placed_w, 48.0) or _too_close(pos, keep_pts, 32.0):
				continue
			_spawn_water_deco(root, biome, added_w, pos)
			placed_w.append(pos)
			added_w += 1


static func _pick_biome_tree(biome: StringName, h: int) -> String:
	var k: int = h % 10
	match biome:
		&"village":
			if k < 3:
				return "apple"
			if k < 5:
				return "orange"
			return "big"
		&"meadow":
			return "big" if k < 8 else "tall"
		&"forest":
			return "big_dark" if k < 6 else "tall_dark"
		&"deepwood":
			return "giant" if k < 4 else "tall_dark"
		&"lake", &"river":
			return "river_big" if k < 7 else "river_tall"
		&"road":
			return "dry_big" if k < 7 else "dry_tall"
		&"snow":
			return "snow" if k < 7 else "snow_tall"
		&"swamp":
			return "swamp"
		&"city":
			return "big" if k < 5 else "tall"
		_:
			return "big" if k < 6 else "tall"


static func _spawn_biome_deco(ysorted: Node2D, root: Node, biome: StringName, kind: int, idx: int, pos: Vector2) -> void:
	var tex_path: String = "res://assets/art/nature/clutter_thick_grass.png"
	var sc: float = 1.0
	var col_sz: Vector2 = Vector2.ZERO
	var z_off: int = -5
	if biome == &"snow":
		if kind < 3:
			add_nature_prop(ysorted, root, "NatDeco_%d" % idx, "bush_snow", pos)
			return
		elif kind < 6:
			tex_path = "res://assets/art/nature/rock_snow.png"
			col_sz = Vector2(18, 8)
		else:
			tex_path = "res://assets/art/nature/clutter_pebbles.png"
	elif biome == &"deepwood":
		if kind == 0:
			add_nature_prop(ysorted, root, "NatDeco_%d" % idx, "bush_berry", pos)
			return
		elif kind < 3:
			add_nature_prop(ysorted, root, "NatDeco_%d" % idx, "bush_green", pos)
			return
		elif kind < 5:
			tex_path = "res://assets/art/nature/clutter_thick_grass_dark.png"
		elif kind < 7:
			tex_path = "res://assets/art/nature/clutter_fallen_leaves.png"
		elif kind < 9:
			tex_path = "res://assets/art/nature/clutter_fallen_leaves.png"
		else:
			tex_path = "res://assets/art/nature/clutter_branch.png"
	elif biome == &"swamp":
		if kind < 3:
			add_nature_prop(ysorted, root, "NatDeco_%d" % idx, "bush_swamp", pos)
			return
		elif kind < 8:
			tex_path = "res://assets/art/nature/clutter_thick_grass_dark.png"
		else:
			tex_path = "res://assets/art/nature/clutter_branch.png"
	else:
		if kind < 2:
			add_nature_prop(ysorted, root, "NatDeco_%d" % idx, "bush_green", pos)
			return
		elif kind == 2:
			add_nature_prop(ysorted, root, "NatDeco_%d" % idx, "bush_berry", pos)
			return
		elif kind == 3:
			tex_path = "res://assets/art/nature/clutter_clovers.png"
		elif kind == 4:
			tex_path = "res://assets/art/nature/clutter_thick_grass.png"
		elif kind == 5:
			tex_path = "res://assets/art/nature/clutter_fallen_leaves.png"
		elif kind == 6:
			tex_path = "res://assets/art/nature/clutter_branch.png"
		elif kind == 7:
			tex_path = "res://assets/art/nature/clutter_thick_grass_dry.png" if biome == &"road" else "res://assets/art/nature/clutter_thick_grass.png"
		elif kind == 8:
			tex_path = "res://assets/art/nature/rock_small.png"
			col_sz = Vector2(18, 8)
		else:
			tex_path = "res://assets/art/nature/clutter_clovers.png"
	if col_sz != Vector2.ZERO:
		z_off = 0
	add_scaled_prop(ysorted, root, "NatDeco_%d" % idx, tex_path, pos, sc, col_sz, z_off)


static func _spawn_water_deco(root: Node2D, biome: StringName, idx: int, pos: Vector2) -> void:
	var tex_path: String = ""
	var prop_scale: float = 0.5
	if biome == &"snow":
		tex_path = "res://assets/art/ground/deco_water_rock_small.png"
		prop_scale = 0.55
	elif idx % 4 == 0:
		tex_path = "res://assets/art/ground/deco_water_reeds_lush.png"
		prop_scale = 0.55
	elif idx % 4 == 1:
		tex_path = "res://assets/art/ground/deco_water_lilypad.png"
		prop_scale = 0.48
	elif idx % 4 == 2:
		tex_path = "res://assets/art/ground/deco_water_lotus.png"
		prop_scale = 0.50
	else:
		tex_path = "res://assets/art/ground/deco_water_rock_med.png"
		prop_scale = 0.45
	# Beberapa peta lama tidak menyertakan paket dekorasi air opsional. Jangan
	# membuat build dunia menghasilkan resource error; air tetap valid tanpa prop.
	if not ResourceLoader.exists(tex_path):
		return
	add_scaled_prop(root, root, "WaterDeco_%d" % idx, tex_path, pos, prop_scale, Vector2.ZERO, -8)


static func _is_clear_grass_block(grid: Array[bool], water_grid: Array[bool], cols: int, rows: int, cx: int, cy: int, rad: int) -> bool:
	for oy: int in range(-rad, rad + 1):
		for ox: int in range(-rad, rad + 1):
			var nx: int = clampi(cx + ox, 0, cols - 1)
			var ny: int = clampi(cy + oy, 0, rows - 1)
			var idx: int = ny * cols + nx
			if not grid[idx] or water_grid[idx]:
				return false
	return true


static func _in_any_rect(p: Vector2, rects: Array[Rect2]) -> bool:
	for r: Rect2 in rects:
		if r.has_point(p):
			return true
	return false


static func _too_close(p: Vector2, pts: Array[Vector2], min_d: float) -> bool:
	var min_sq: float = min_d * min_d
	for q: Vector2 in pts:
		if p.distance_squared_to(q) < min_sq:
			return true
	return false


## Bentuk konservatif kanopi besar: hanya pohon di depan target yang dapat menutup target lewat YSort.
static func _tree_canopy_blocks_any(tree_pos: Vector2, protected_pts: Array[Vector2]) -> bool:
	for point: Vector2 in protected_pts:
		var delta: Vector2 = tree_pos - point
		if delta.y > 3.0 and delta.y < 132.0 and absf(delta.x) < 58.0:
			return true
	return false


static func _should_be_young(region_id: StringName, tree_pos: Vector2) -> bool:
	var rid: String = String(region_id)
	if rid == "village" or rid.begins_with("k"):
		return false
	var px: int = int(round(tree_pos.x))
	var py: int = int(round(tree_pos.y))
	return (_hash_int(px, py, rid.hash() + 431) % 100) < 18


static func _hash_int(a: int, b: int, seed_val: int) -> int:
	var h: int = (a * 374761393 + b * 668265263 + seed_val * 2147483647) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return h ^ (h >> 16)


static func add_npc(
	ysorted: Node2D,
	root: Node,
	node_name: String,
	name_key: String,
	tex_path: String,
	dlg_path: String,
	pos: Vector2,
	facing: String = "down",
	wander: float = 0.0,
	shop_id: StringName = &"",
	shop_title_key: String = "",
	shop_items: Array[StringName] = [],
	teach_skill_id: StringName = &"",
	teach_cost: int = 0
) -> void:
	var npc_inst: NpcActor = NPC_SCENE.instantiate() as NpcActor
	npc_inst.name = node_name
	npc_inst.npc_name_key = name_key
	npc_inst.sprite_sheet = load_res(tex_path) as Texture2D
	if not dlg_path.is_empty():
		npc_inst.dialogue = load_res(dlg_path) as DialogueData
	npc_inst.position = pos
	npc_inst.facing_dir = facing
	npc_inst.wander_radius = wander
	npc_inst.shop_id = shop_id
	npc_inst.shop_title_key = shop_title_key
	npc_inst.shop_item_ids = shop_items
	npc_inst.teach_skill_id = teach_skill_id
	npc_inst.teach_cost = teach_cost
	ysorted.add_child(npc_inst)
	npc_inst.owner = root


static func add_enemy(ysorted: Node2D, root: Node, node_name: String, enemy_id: String, pos: Vector2) -> void:
	var enemy: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	enemy.name = node_name
	enemy.data = load_res("res://data/enemies/%s.tres" % enemy_id) as EnemyData
	enemy.position = pos
	ysorted.add_child(enemy)
	enemy.owner = root


static func add_chest(
	ysorted: Node2D,
	root: Node,
	node_name: String,
	cid: StringName,
	item_id: StringName,
	qty: int,
	gold: int,
	pos: Vector2
) -> void:
	var c: ChestProp = CHEST_SCENE.instantiate() as ChestProp
	c.name = node_name
	c.chest_id = cid
	c.reward_item_id = item_id
	c.reward_qty = qty
	c.reward_gold = gold
	c.position = pos
	ysorted.add_child(c)
	c.owner = root


static func add_animal(ysorted: Node2D, root: Node, node_name: String, species: String, pos: Vector2) -> void:
	var a: AmbientAnimal = ANIMAL_SCENE.instantiate() as AmbientAnimal
	a.name = node_name
	a.species = species
	a.position = pos
	ysorted.add_child(a)
	a.owner = root


static func add_nature_prop(
	ysorted: Node2D,
	root: Node,
	node_name: String,
	kind: String,
	pos: Vector2
) -> void:
	var np: NatureProp = NatureProp.new()
	np.name = node_name
	np.prop_kind = kind
	np.position = pos
	var is_rock_solid: bool = kind in ["rock_boulder", "rock_moss_big", "rock_big", "rock_moss", "rock_snow", "rock_dry"]
	np.collision_layer = 1 if is_rock_solid else 0
	np.collision_mask = 0
	ysorted.add_child(np)
	np.owner = root


static func add_fishing_spot(root: Node, node_name: String, pos: Vector2) -> void:
	var fs: FishingSpot = FISHING_SPOT_SCENE.instantiate() as FishingSpot
	fs.name = node_name
	fs.position = pos
	root.add_child(fs)
	fs.owner = root


static func add_spawn(spawns_parent: Node, root: Node, node_name: String, id: StringName, pos: Vector2) -> void:
	var marker: Marker2D = Marker2D.new()
	marker.name = node_name
	marker.position = pos
	marker.set_script(SPAWN_SCRIPT)
	marker.set("spawn_id", id)
	spawns_parent.add_child(marker)
	marker.owner = root


static func add_portal(
	root: Node,
	node_name: String,
	pos: Vector2,
	target_map: String,
	target_spawn: StringName,
	box_size: Vector2 = Vector2(48, 22)
) -> void:
	var p: Portal = PORTAL_SCENE.instantiate() as Portal
	p.name = node_name
	p.position = pos
	p.target_map = target_map
	p.target_spawn_id = target_spawn
	if box_size != Vector2(48, 20):
		var col: CollisionShape2D = p.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if col != null:
			var rect: RectangleShape2D = RectangleShape2D.new()
			rect.size = box_size
			col.shape = rect
	root.add_child(p)
	p.owner = root


static func add_borders(root: Node, rects: Array[Rect2]) -> void:
	var borders: StaticBody2D = StaticBody2D.new()
	borders.name = "Borders"
	borders.collision_layer = 1
	borders.collision_mask = 0
	root.add_child(borders)
	borders.owner = root
	for idx: int in rects.size():
		var r: Rect2 = rects[idx]
		var col: CollisionShape2D = CollisionShape2D.new()
		col.name = "Wall_%d" % idx
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = r.size
		col.shape = shape
		col.position = r.position + r.size * 0.5
		borders.add_child(col)
		col.owner = root


static func add_bed(root: Node, node_name: String, pos: Vector2) -> void:
	var area: Area2D = Area2D.new()
	area.name = node_name
	area.position = pos
	area.collision_layer = 64
	area.collision_mask = 0
	area.set_script(BED_SCRIPT)
	root.add_child(area)
	area.owner = root

	var col: CollisionShape2D = CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 20.0
	col.shape = shape
	area.add_child(col)
	col.owner = root


static func add_stair_zone(
	parent: Node,
	root: Node,
	node_name: String,
	center_pos: Vector2,
	tread_size: Vector2,
	rungs: int,
	surface: StringName = &"wood",
	hop_px: float = 2.0
) -> void:
	var area: Area2D = Area2D.new()
	area.name = node_name
	area.position = center_pos
	area.collision_layer = 0
	area.collision_mask = 10
	area.monitoring = true
	area.monitorable = false
	area.z_index = -1
	area.set_script(STAIR_ZONE_SCRIPT)
	area.set(&"tread_size", tread_size)
	area.set(&"rung_count", maxi(2, rungs))
	area.set(&"surface_type", surface)
	area.set(&"hop_pixels", hop_px)
	parent.add_child(area)
	area.owner = root

	var col: CollisionShape2D = area.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col == null:
		col = CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var rs: RectangleShape2D = RectangleShape2D.new()
		rs.size = tread_size
		col.shape = rs
		area.add_child(col)
	col.owner = root


static func save_scene(root: Node, path: String) -> void:
	var packed: PackedScene = PackedScene.new()
	var pack_error: Error = packed.pack(root)
	assert(pack_error == OK, "Gagal mengemas scene generator: %s" % path)
	var save_error: Error = ResourceSaver.save(packed, path)
	assert(save_error == OK, "Gagal menyimpan scene generator: %s" % path)
	root.free()
	_strip_generated_node_ids(path)


## Godot memberi setiap Node baru `unique_id` acak saat PackedScene disimpan. ID editor ini
## tidak dipakai runtime, tetapi membuat seluruh hasil generator berubah pada setiap proses.
## Hapus hanya atribut tersebut setelah penyimpanan agar keluaran generator deterministik.
static func _strip_generated_node_ids(path: String) -> void:
	var input: FileAccess = FileAccess.open(path, FileAccess.READ)
	assert(input != null, "Gagal membaca ulang scene generator: %s" % path)
	var source: String = input.get_as_text()
	input.close()
	var node_id_pattern: RegEx = RegEx.create_from_string(" unique_id=\\d+")
	var stable_source: String = node_id_pattern.sub(source, "", true)
	var output: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	assert(output != null, "Gagal menulis scene generator deterministik: %s" % path)
	output.store_string(stable_source)
	output.close()


static func _edge_8dir(
	n: bool, e: bool, s: bool, w: bool,
	nw: bool, ne: bool, se: bool, sw: bool,
	alt_variant: bool,
	base_row: int, corner_row: int, sub_row: int, diag_row: int
) -> Vector2i:
	var card: int = (1 if n else 0) | (2 if e else 0) | (4 if s else 0) | (8 if w else 0)
	var c_nw: bool = nw and not n and not w
	var c_ne: bool = ne and not n and not e
	var c_se: bool = se and not s and not e
	var c_sw: bool = sw and not s and not w
	var om: int = (1 if c_nw else 0) | (2 if c_ne else 0) | (4 if c_se else 0) | (8 if c_sw else 0)
	if card == 0:
		return Vector2i(om, corner_row) if om > 0 else Vector2i(-1, -1)
	if om == 0:
		if alt_variant:
			match card:
				1: return Vector2i(12, sub_row)
				2: return Vector2i(13, sub_row)
				4: return Vector2i(14, sub_row)
				8: return Vector2i(15, sub_row)
		return Vector2i(card, base_row)
	match card:
		1:
			var sub: int = (1 if c_se else 0) | (2 if c_sw else 0)
			return Vector2i(sub - 1, sub_row)
		2:
			var sub: int = (1 if c_nw else 0) | (2 if c_sw else 0)
			return Vector2i(3 + sub - 1, sub_row)
		4:
			var sub: int = (1 if c_nw else 0) | (2 if c_ne else 0)
			return Vector2i(6 + sub - 1, sub_row)
		8:
			var sub: int = (1 if c_ne else 0) | (2 if c_se else 0)
			return Vector2i(9 + sub - 1, sub_row)
		3:
			return Vector2i(0, diag_row)
		6:
			return Vector2i(1, diag_row)
		12:
			return Vector2i(2, diag_row)
		9:
			return Vector2i(3, diag_row)
	return Vector2i(card, base_row)


static func grass_edge_8dir(
	n: bool, e: bool, s: bool, w: bool,
	nw: bool, ne: bool, se: bool, sw: bool,
	alt_variant: bool
) -> Vector2i:
	return _edge_8dir(n, e, s, w, nw, ne, se, sw, alt_variant, 4, 11, 12, 13)


static func bank_edge_8dir(
	n: bool, e: bool, s: bool, w: bool,
	nw: bool, ne: bool, se: bool, sw: bool,
	alt_variant: bool
) -> Vector2i:
	return _edge_8dir(n, e, s, w, nw, ne, se, sw, alt_variant, 14, 15, 16, 17)

class_name ContinentTerrain
extends Node2D
## Medan penghubung mengikuti siluet desain; hanya petak sekitar pemain yang hidup.

const LINKS_PATH: String = "res://data/world/region_road_links.json"
const CHUNK: int = 512
const CHUNK_PX: float = float(CHUNK)
const TILE: int = 16
const RADIUS: int = 2
const FLORA_CANOPY_MARGIN_PX: float = 160.0
## Batas kooperatif: satu langkah kecil terakhir bisa melewati anggaran ini.
const STREAM_BUDGET_USEC: int = 2500
const STREAM_MAX_STEPS: int = 256
const DEEP_SEA: float = 130.0
## Pantai pasir Desa Pesisir menipis sampai jarak ini dari batas scene.
const BEACH_REACH: float = 2200.0
const BEACH_WIDTH: float = 176.0
## Lebar minimal pantai pasir alami di seluruh garis pesisir laut benua.
const COAST_BEACH_WIDTH: float = 96.0
const BEACH_OFFSETS: PackedVector2Array = [
	Vector2.DOWN, Vector2.RIGHT, Vector2.LEFT, Vector2.UP,
]
const DEEP_SEA_OFFSETS: PackedVector2Array = [
	Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT,
]
const GROUND: TileSet = preload("res://maps/tilesets/lumina_overworld.tres")
const BRIDGE: Texture2D = preload("res://assets/art/bridges/river_2.png")
const BIOME_GRASS_ATLAS: Texture2D = preload("res://assets/art/ground/continent_biome_grass.png")
const BIOME_ROAD_ATLAS: Texture2D = preload("res://assets/art/ground/continent_biome_roads.png")
const GROUND_BIOME_SHADER: Shader = preload("res://systems/world/continent_ground_biome.gdshader")
const BIOME_ROAD_DECO_SOURCE_ID: int = 97
const BIOME_DECO_SOURCE_ID: int = 98
const REGION_TINT_BLEND_DIST: float = 160.0

var _tileset: TileSet
var _chunks: Dictionary = {}
var _pending: Array[Vector2i] = []
var _desired_chunks_buf: Array[Vector2i] = []
var _stale_chunks_buf: Array[Vector2i] = []
var _center: Vector2i = Vector2i(2147483647, 2147483647)
var _joins: Array[PackedVector2Array] = []
var _water_joins: Array[Dictionary] = []
var _local_decks: Dictionary = {}
var _links: Dictionary = {}
var _region_border: Dictionary = {}
var _job: Node2D = null
var _job_ground: TileMapLayer = null
var _job_edge: TileMapLayer = null
var _job_deco: TileMapLayer = null
var _job_kinds: TileMapLayer = null
var _job_biome_img: Image = null
var _job_effective_biome: Dictionary = {}
var _job_key: Vector2i = Vector2i.ZERO
var _job_row: int = 0
var _job_border_index: int = 0
var _job_column: int = 0
var _job_flora: ContinentFlora = null
var _job_water_count: int = 0
var _job_water_swamp: int = 0
var _job_water_sea: int = 0
var _last_point: Vector2 = Vector2.INF
var _priority_point: Vector2 = Vector2.INF
var _move_direction: Vector2 = Vector2.ZERO


func _ready() -> void:
	name = "ContinentTerrain"
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tileset = GROUND.duplicate() as TileSet
	var deck: TileSetAtlasSource = TileSetAtlasSource.new()
	deck.texture = BRIDGE
	deck.texture_region_size = Vector2i(16, 16)
	deck.create_tile(Vector2i(4, 1))
	_tileset.add_source(deck, 99)
	var grass_deco: TileSetAtlasSource = TileSetAtlasSource.new()
	grass_deco.texture = BIOME_GRASS_ATLAS
	grass_deco.texture_region_size = Vector2i(16, 16)
	for row: int in ContinentGeography.LAND_BIOME_ORDER.size():
		for col: int in range(4, 12):
			grass_deco.create_tile(Vector2i(col, row))
	_tileset.add_source(grass_deco, BIOME_DECO_SOURCE_ID)
	var road_deco: TileSetAtlasSource = TileSetAtlasSource.new()
	road_deco.texture = BIOME_ROAD_ATLAS
	road_deco.texture_region_size = Vector2i(16, 16)
	for row: int in ContinentGeography.LAND_BIOME_ORDER.size():
		for col: int in range(4, 8):
			road_deco.create_tile(Vector2i(col, row))
	_tileset.add_source(road_deco, BIOME_ROAD_DECO_SOURCE_ID)
	_build_joins()
	_read_links()
	_build_water_joins()
	ContinentFlora.warm_textures()


## Sambungan jalan di dalam scene dan air di tepinya, hasil tools/build_region_road_links.gd.
func _read_links() -> void:
	if not FileAccess.file_exists(LINKS_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LINKS_PATH))
	if not parsed is Dictionary:
		return
	_links = parsed
	for rid: Variant in _links:
		var origin: Vector2i = WorldLayout.get_rect(StringName(str(rid))).position / TILE
		for raw: Array in (_links[rid] as Dictionary).get("border", []):
			_region_border[origin + Vector2i(int(raw[0]), int(raw[1]))] = Vector2i(int(raw[2]), int(raw[3]))


## Laut scene pesisir harus menerus ke luar batasnya, tanpa jalur daratan di antaranya.
func _touches_scene_water(point: Vector2, rect: Rect2i) -> bool:
	var near: Vector2 = point.clamp(Vector2(rect.position), Vector2(rect.end) - Vector2.ONE)
	return (_region_border.get(_tile_key(near), Vector2i.ZERO) as Vector2i).x >= 12


func _beach_at(point: Vector2) -> bool:
	var wave: float = 16.0 * sin(point.x / 83.0 + point.y / 113.0)
	var gap: float = WorldLayout.distance_to_rect(point, WorldLayout.get_rect(&"desa_pesisir"))
	var width: float = COAST_BEACH_WIDTH + wave
	if gap <= BEACH_REACH:
		var t: float = 1.0 - gap / BEACH_REACH
		width = maxf(width, lerpf(COAST_BEACH_WIDTH, BEACH_WIDTH, t) + wave)
	for side: Vector2 in BEACH_OFFSETS:
		if not ContinentGeography.is_land(point + side * width):
			return true
	return false


func resolved_wild_biome_at(point: Vector2) -> StringName:
	var land: StringName = ContinentGeography.land_biome_at(point)
	if land == &"wetland":
		return &"wetland"
	if _beach_at(point):
		return &"coastal"
	return land


func biome_at(point: Vector2) -> StringName:
	return resolved_wild_biome_at(point)


func is_beach_at(point: Vector2) -> bool:
	return ContinentGeography.land_biome_at(point) != &"wetland" and _beach_at(point)


func has_loaded_chunk(key: Vector2i) -> bool:
	return _chunks.has(key)


func get_loaded_chunk(key: Vector2i) -> Node2D:
	return _chunks.get(key, null) as Node2D


func get_local_decks() -> Dictionary:
	return _local_decks


func _is_deep_sea(point: Vector2) -> bool:
	for side: Vector2 in DEEP_SEA_OFFSETS:
		if ContinentGeography.is_land(point + side * DEEP_SEA):
			return false
	return not ContinentGeography.is_land(point)


func road_links(rid: StringName) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for raw: Array in (_links.get(String(rid), {}) as Dictionary).get("road", []):
		cells.append(Vector2i(int(raw[0]), int(raw[1])))
	return cells


func water_links(rid: StringName) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for raw: Array in (_links.get(String(rid), {}) as Dictionary).get("water", []):
		cells.append(Vector2i(int(raw[0]), int(raw[1])))
	return cells


## Air benua hanya berlaku di luar scene; peta detail memakai airnya sendiri.
func water_at(point: Vector2) -> bool:
	if WorldLayout.region_at(point) != &"":
		return false
	if _in_water_joins(point):
		return true
	if not ContinentGeography.water_at(point):
		return false
	# Aliran sungai tidak boleh diputus menjadi daratan oleh margin pantai sekitar scene.
	if ContinentGeography.river_at(point):
		return true
	# Pantai berkelok di sekitar scene supaya batas perseginya tidak terlihat sebagai tebing lurus.
	var shore: float = 72.0 + 34.0 * sin(point.x / 61.0 + point.y / 97.0) + 22.0 * sin(point.y / 37.0 - point.x / 53.0)
	for rid: Variant in WorldLayout.REGIONS:
		var rect: Rect2i = WorldLayout.REGIONS[rid]["rect"]
		if WorldLayout.distance_to_rect(point, rect) < shore and not _touches_scene_water(point, rect):
			return false
	return true


## Estimasi kedalaman perairan terbuka benua pada koordinat dunia (0.0 = daratan/jembatan/dalam kotak scene,
## 0.5 = sungai/danau/pesisir dangkal, 1.0 = laut dalam).
func water_depth(point: Vector2) -> float:
	if not water_at(point) or is_bridge_at(point):
		return 0.0
	return 1.0 if _is_deep_sea(point) else 0.5


## Menghubungkan setiap mulut sungai di tepi scene wilayah (selain laut pesisir) ke sungai utama benua terdekat.
func _build_water_joins() -> void:
	_water_joins.clear()
	for rid_var: Variant in _links:
		var rid_str: String = str(rid_var)
		var rid: StringName = StringName(rid_str)
		if rid == &"desa_pesisir" or not WorldLayout.REGIONS.has(rid):
			continue
		var rect: Rect2i = WorldLayout.get_rect(rid)
		var size: Vector2i = rect.size / TILE
		var border_raw: Array = (_links[rid_var] as Dictionary).get("border", []) as Array
		if border_raw.is_empty():
			continue
		# Kelompokkan sel air di masing-masing 4 tepi wilayah
		var side_cells: Array[Array] = [[], [], [], []] # 0:barat, 1:timur, 2:utara, 3:selatan
		var side_dirs: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
		for raw: Array in border_raw:
			if int(raw[2]) < 12:
				continue
			var cx: int = int(raw[0])
			var cy: int = int(raw[1])
			if cx == 0:
				(side_cells[0] as Array).append(cy)
			if cx == size.x - 1:
				(side_cells[1] as Array).append(cy)
			if cy == 0:
				(side_cells[2] as Array).append(cx)
			if cy == size.y - 1:
				(side_cells[3] as Array).append(cx)
		for s_idx: int in 4:
			var coords: Array = side_cells[s_idx] as Array
			if coords.is_empty():
				continue
			coords.sort()
			var runs: Array[Array] = []
			var cur: Array[int] = [int(coords[0])]
			for i: int in range(1, coords.size()):
				var v: int = int(coords[i])
				if v - cur[cur.size() - 1] <= 2:
					cur.append(v)
				else:
					runs.append(cur)
					cur = [v]
			runs.append(cur)
			var out_dir: Vector2i = side_dirs[s_idx]
			for run: Array in runs:
				var span: int = int(run[run.size() - 1]) - int(run[0]) + 1
				var mid_v: int = (int(run[0]) + int(run[run.size() - 1])) / 2
				var mid_cell: Vector2i
				match s_idx:
					0: mid_cell = Vector2i(0, mid_v)
					1: mid_cell = Vector2i(size.x - 1, mid_v)
					2: mid_cell = Vector2i(mid_v, 0)
					_: mid_cell = Vector2i(mid_v, size.y - 1)
				var edge_world: Vector2 = Vector2(rect.position + mid_cell * TILE) + Vector2(8.0, 8.0) + Vector2(out_dir) * 8.0
				var out_probe: Vector2 = edge_world + Vector2(out_dir) * 24.0
				if WorldLayout.region_at(out_probe) != &"":
					continue
				if ContinentGeography.river_at(out_probe):
					continue
				var target: Vector2 = ContinentGeography.nearest_river_point(edge_world + Vector2(out_dir) * 48.0)
				if edge_world.distance_to(target) < 16.0:
					continue
				var radius: float = clampf(float(span) * 8.0, 22.0, 56.0)
				_append_water_join(edge_world, Vector2(out_dir), target, radius, Rect2(rect))


func _append_water_join(start: Vector2, out_dir: Vector2, target: Vector2, radius: float, src_rect: Rect2) -> void:
	var pad: float = radius + 72.0
	var p0: Vector2 = start - out_dir * 8.0
	var p1: Vector2 = start + out_dir * pad
	var control: Array[Vector2] = [p1]
	var guard: Rect2 = src_rect.grow(pad - 8.0)
	if _segment_hits_rect(p1, target, guard):
		var outer: Rect2 = src_rect.grow(pad + 24.0)
		var corner: Vector2
		if absf(out_dir.y) > 0.5:
			corner = Vector2(outer.end.x if target.x >= p1.x else outer.position.x, p1.y)
		else:
			corner = Vector2(p1.x, outer.end.y if target.y >= p1.y else outer.position.y)
		control.append(corner)
		if _segment_hits_rect(corner, target, guard):
			var corner2: Vector2
			if absf(out_dir.y) > 0.5:
				corner2 = Vector2(corner.x, outer.end.y if target.y >= corner.y else outer.position.y)
			else:
				corner2 = Vector2(outer.end.x if target.x >= corner.x else outer.position.x, corner.y)
			control.append(corner2)
	control.append(target)
	var pts: PackedVector2Array = PackedVector2Array([p0])
	var seed_phase: float = fmod((start.x * 0.013 + start.y * 0.019), TAU)
	for ci: int in range(control.size() - 1):
		var a: Vector2 = control[ci]
		var b: Vector2 = control[ci + 1]
		var seg_dist: float = a.distance_to(b)
		var steps: int = clampi(int(ceilf(seg_dist / 130.0)), 2, 16)
		var perp: Vector2 = (b - a).normalized().orthogonal()
		var amp: float = clampf(seg_dist * 0.035, 0.0, 48.0)
		pts.append(a)
		for i: int in range(1, steps):
			var t: float = float(i) / float(steps)
			var base_p: Vector2 = a.lerp(b, t)
			var sway: float = sin(t * PI) * sin(t * PI * 2.0 + seed_phase) * amp
			var cand: Vector2 = base_p + perp * sway
			pts.append(base_p if _hits_any_region(cand, pad - 12.0) else cand)
	pts.append(target)
	var min_p: Vector2 = pts[0]
	var max_p: Vector2 = pts[0]
	for p: Vector2 in pts:
		min_p = min_p.min(p)
		max_p = max_p.max(p)
	var bounds: Rect2 = Rect2(min_p, max_p - min_p).grow(radius + 4.0)
	_water_joins.append({"points": pts, "radius_sq": radius * radius, "bounds": bounds})


func _segment_hits_rect(a: Vector2, b: Vector2, rect: Rect2) -> bool:
	var samples: int = maxi(4, int(ceilf(a.distance_to(b) / 32.0)))
	for i: int in range(1, samples):
		if rect.has_point(a.lerp(b, float(i) / float(samples))):
			return true
	return false


func _hits_any_region(point: Vector2, pad: float) -> bool:
	for rid: Variant in WorldLayout.REGIONS:
		if Rect2(WorldLayout.REGIONS[rid]["rect"] as Rect2i).grow(pad).has_point(point):
			return true
	return false


func _in_water_joins(point: Vector2) -> bool:
	for entry: Dictionary in _water_joins:
		if not (entry["bounds"] as Rect2).has_point(point):
			continue
		var pts: PackedVector2Array = entry["points"] as PackedVector2Array
		var r_sq: float = float(entry["radius_sq"])
		for i: int in range(pts.size() - 1):
			if point.distance_squared_to(Geometry2D.get_closest_point_to_segment(point, pts[i], pts[i + 1])) <= r_sq:
				return true
	return false


func _build_joins() -> void:
	# Sambungkan ujung jalan lama di batas scene ke kurva benua terdekat.
	for key: Variant in WorldLayout.REGIONS:
		var reg: Dictionary = WorldLayout.REGIONS[key]
		var rect: Rect2i = reg.rect
		var local: Vector2 = reg.spawn_default
		var side: Vector2 = Vector2(rect.position) + local
		if key == &"desa_pertanian":
			side = Vector2(rect.position) + Vector2(1792, 777)
		else:
			var candidates: Array[Vector2] = [Vector2(rect.position.x, side.y), Vector2(rect.end.x, side.y),
				Vector2(side.x, rect.position.y), Vector2(side.x, rect.end.y)]
			var best: float = INF
			for point: Vector2 in candidates:
				var closest: Vector2 = ContinentGeography.nearest_road_point(point)
				var dist: float = point.distance_squared_to(closest)
				if dist < best:
					best = dist
					side = point
		var target: Vector2 = ContinentGeography.nearest_road_point(side)
		if key == &"desa_pertanian":
			var margin: Rect2 = Rect2(rect).grow(128.0)
			var best_external: float = INF
			for route: Dictionary in ContinentGeography.roads():
				if str(route.id) != "new-west":
					continue
				for candidate: Vector2 in route.points:
					if not margin.has_point(candidate) and side.distance_squared_to(candidate) < best_external:
						best_external = side.distance_squared_to(candidate)
						target = candidate
			_joins.append(PackedVector2Array([side, side + Vector2(64, 0)]))
			side += Vector2(64, 0)
		_joins.append(PackedVector2Array([side, target]))
	for edge: Array in NpcWorldSim.CITY_ROAD_EDGES:
		_joins.append(PackedVector2Array([NpcWorldSim.CITY_ROAD_NODES[edge[0]], NpcWorldSim.CITY_ROAD_NODES[edge[1]]]))
	# Jalur setapak tanah alami dari tepi utara sungai asli `outlet` menuju Gerbang Selatan Desa Lumina (~23-25 dtk jalan kaki).
	var south_trail: Array[Vector2] = [
		Vector2(12944.0, 25344.0),
		Vector2(12960.0, 24960.0),
		Vector2(12924.0, 24520.0),
		Vector2(12956.0, 24060.0),
		Vector2(12944.0, 23620.0),
		Vector2(12944.0, 23272.0),
	]
	for si: int in range(south_trail.size() - 1):
		_joins.append(PackedVector2Array([south_trail[si], south_trail[si + 1]]))


func road_at(point: Vector2) -> bool:
	if ContinentGeography.road_at(point):
		return true
	for segment: PackedVector2Array in _joins:
		if point.distance_squared_to(Geometry2D.get_closest_point_to_segment(point, segment[0], segment[1])) < 256.0:
			return true
	return false


func connect_exit(point: Vector2) -> void:
	var target: Vector2 = ContinentGeography.nearest_road_point(point)
	if point.distance_squared_to(target) < 16.0:
		return
	_joins.append(PackedVector2Array([point, target]))
	# Petak yang sudah dibuat diperbarui ketika sambungan baru menyentuhnya.
	var low: Vector2i = Vector2i(floori(minf(point.x, target.x) / CHUNK), floori(minf(point.y, target.y) / CHUNK))
	var high: Vector2i = Vector2i(floori(maxf(point.x, target.x) / CHUNK), floori(maxf(point.y, target.y) / CHUNK))
	for y: int in range(low.y, high.y + 1):
		for x: int in range(low.x, high.x + 1):
			var key: Vector2i = Vector2i(x, y)
			if _job != null and _job_key == key:
				_cancel_job()
				if not _pending.has(key):
					_pending.append(key)
			if _chunks.has(key):
				(_chunks[key] as Node).queue_free()
				_chunks.erase(key)
				if not _pending.has(key):
					_pending.append(key)


func _cancel_job() -> void:
	if _job != null:
		_job.queue_free()
		_job = null
	_job_ground = null
	_job_edge = null
	_job_deco = null
	if _job_kinds != null:
		_job_kinds.free()
		_job_kinds = null
	_job_biome_img = null
	_job_effective_biome.clear()
	_job_flora = null
	_job_water_count = 0
	_job_water_swamp = 0
	_job_water_sea = 0


func _exit_tree() -> void:
	if _job_kinds != null:
		_job_kinds.free()
		_job_kinds = null
	_job_ground = null
	_job_edge = null
	_job_deco = null
	_job_biome_img = null
	_job_effective_biome.clear()
	_job_flora = null
	_job_water_count = 0
	_job_water_swamp = 0
	_job_water_sea = 0


func update_at(point: Vector2, immediate: bool = false) -> void:
	var cell: Vector2i = Vector2i(floori(point.x / CHUNK), floori(point.y / CHUNK))
	var center_changed: bool = cell != _center
	var old_direction: Vector2 = _move_direction
	if _last_point.is_finite() and point.distance_squared_to(_last_point) > 0.01:
		_move_direction = (point - _last_point).normalized()
	_last_point = point
	if center_changed:
		_center = cell
		_pending.clear()
		_desired_chunks_buf.clear()
		for y: int in range(cell.y - RADIUS, cell.y + RADIUS + 1):
			for x: int in range(cell.x - RADIUS, cell.x + RADIUS + 1):
				var key: Vector2i = Vector2i(x, y)
				_desired_chunks_buf.append(key)
				if not _chunks.has(key) and not (_job != null and _job_key == key):
					_pending.append(key)
		_stale_chunks_buf.clear()
		for key_v: Variant in _chunks:
			var old: Vector2i = key_v as Vector2i
			if absi(old.x - cell.x) > RADIUS + 1 or absi(old.y - cell.y) > RADIUS + 1:
				_stale_chunks_buf.append(old)
		for stale_key: Vector2i in _stale_chunks_buf:
			(_chunks[stale_key] as Node).queue_free()
			_chunks.erase(stale_key)
		if _job != null and (absi(_job_key.x - cell.x) > RADIUS + 1 or absi(_job_key.y - cell.y) > RADIUS + 1):
			_cancel_job()
	if center_changed or not _priority_point.is_finite() or point.distance_squared_to(_priority_point) >= 32.0 * 32.0 or _move_direction.distance_squared_to(old_direction) > 0.1:
		for key_f: Variant in _chunks:
			var flora_node: Node2D = (_chunks[key_f] as Node).get_node_or_null("Flora") as Node2D
			if flora_node != null:
				flora_node.visible = _flora_in_view(key_f as Vector2i)
		_priority_point = point
		_prioritize_walking(point)
	if immediate:
		while _job != null or not _pending.is_empty():
			_work(32)
	else:
		var deadline: int = Time.get_ticks_usec() + STREAM_BUDGET_USEC
		for step: int in STREAM_MAX_STEPS:
			if _job == null and _pending.is_empty():
				break
			_work(1)
			if Time.get_ticks_usec() >= deadline:
				break


## Saat datang/teleport, siapkan seluruh area kamera + cadangan gerak terlebih
## dahulu. Petak lain tetap dibangun bertahap oleh update_at, bukan memblokir pintu.
func warm_up(point: Vector2) -> void:
	var required: Dictionary = _prepare_warm_up(point)
	while not _warm_up_complete(required) and (_job != null or not _pending.is_empty()):
		_work(32)


func _warm_up_complete(required: Dictionary) -> bool:
	for key: Vector2i in required:
		if not _chunks.has(key):
			return false
	return true


func _prepare_warm_up(point: Vector2) -> Dictionary:
	update_at(point)
	var required: Dictionary = _camera_chunks(point)
	for key: Vector2i in required:
		if not _chunks.has(key) and not _pending.has(key) and not (_job != null and _job_key == key):
			_pending.append(key)
	_pending.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		if required.has(a) != required.has(b):
			return required.has(a)
		return Vector2(a).distance_squared_to(Vector2(_center)) < Vector2(b).distance_squared_to(Vector2(_center)))
	return required


func _camera_chunks(point: Vector2) -> Dictionary:
	var size: Vector2 = Vector2(
		float(ProjectSettings.get_setting("display/window/size/viewport_width", 480)),
		float(ProjectSettings.get_setting("display/window/size/viewport_height", 270)))
	var aspect: float = get_viewport_rect().size.aspect()
	if aspect > size.aspect():
		size.x = size.y * aspect
	elif aspect > 0.0:
		size.y = size.x / aspect
	var zoom: float = GameStateStore.ref.get_outdoor_camera_zoom() if GameStateStore.ref != null else 0.75
	var half: Vector2 = size / maxf(0.5, zoom) * 0.5 + Vector2(96, 96)
	var center: Vector2 = point + Vector2(0, -14)
	var first: Vector2i = Vector2i(((center - half) / CHUNK).floor())
	var last: Vector2i = Vector2i(((center + half) / CHUNK).floor())
	var required: Dictionary = {}
	for y: int in range(first.y, last.y + 1):
		for x: int in range(first.x, last.x + 1):
			var key: Vector2i = Vector2i(x, y)
			required[key] = true
	return required


## Kamera saat ini dan satu petak ke arah gerak didahulukan dari tepi radius.
func _prioritize_walking(point: Vector2) -> void:
	var visible_area: Dictionary = _camera_chunks(point)
	var ahead_point: Vector2 = point + _move_direction * CHUNK
	var ahead: Dictionary = _camera_chunks(ahead_point)
	_pending.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var rank_a: int = 0 if visible_area.has(a) else (1 if ahead.has(a) else 2)
		var rank_b: int = 0 if visible_area.has(b) else (1 if ahead.has(b) else 2)
		if rank_a != rank_b:
			return rank_a < rank_b
		return (Vector2(a) * CHUNK + Vector2.ONE * CHUNK * 0.5).distance_squared_to(ahead_point) < (Vector2(b) * CHUNK + Vector2.ONE * CHUNK * 0.5).distance_squared_to(ahead_point))


func _work(rows: int) -> void:
	if _job == null:
		if _pending.is_empty():
			return
		var next: Vector2i = _pending.pop_front()
		if _chunks.has(next):
			return
		_begin_chunk(next)
	if _job_border_index < (CHUNK / TILE + 2) * 4:
		_seed_border(maxi(1, rows) * 4)
		return
	_paint_rows(rows)


func _begin_chunk(key: Vector2i) -> void:
	var chunk: Node2D = Node2D.new()
	chunk.name = "Medan_%d_%d" % [key.x, key.y]
	chunk.position = Vector2(key * CHUNK)
	chunk.y_sort_enabled = true
	var ground: TileMapLayer = TileMapLayer.new()
	ground.name = "GroundTerrain"
	ground.z_index = -16
	ground.tile_set = _tileset
	ground.collision_enabled = false
	chunk.add_child(ground)
	var edge: TileMapLayer = TileMapLayer.new()
	edge.name = "GroundEdge"
	edge.z_index = -14
	edge.tile_set = _tileset
	edge.collision_enabled = false
	chunk.add_child(edge)
	var deco: TileMapLayer = TileMapLayer.new()
	deco.name = "GroundDeco"
	deco.z_index = -14
	deco.tile_set = _tileset
	deco.collision_enabled = false
	chunk.add_child(deco)
	_job = chunk
	_job_ground = ground
	_job_edge = edge
	_job_deco = deco
	_job_kinds = TileMapLayer.new()
	_job_kinds.tile_set = _tileset
	var side_pad: int = CHUNK / TILE + 2
	_job_biome_img = Image.create(side_pad, side_pad, false, Image.FORMAT_RGBA8)
	_job_biome_img.fill(Color(0.5 / 8.0, 1.0, 0.0, 1.0))
	_job_effective_biome.clear()
	_job_key = key
	_job_row = 0
	_job_border_index = 0
	_job_column = 0
	_job_water_count = 0
	_job_water_swamp = 0
	_job_water_sea = 0
	chunk.visible = false
	add_child(chunk)


func _region_blend_factor(point: Vector2) -> float:
	# Luruhkan mulus menuju rumput desa asli (0.0) di sekitar scene wilayah non-rawa agar 0 seam.
	var near_dist: float = REGION_TINT_BLEND_DIST
	for rid: Variant in WorldLayout.REGIONS:
		if rid == &"swamp":
			continue
		var d: float = WorldLayout.distance_to_rect(point, WorldLayout.REGIONS[rid]["rect"] as Rect2i)
		if d < near_dist:
			near_dist = d
			if near_dist <= 0.0:
				return 0.0
	if near_dist < REGION_TINT_BLEND_DIST:
		var t: float = clampf(near_dist / REGION_TINT_BLEND_DIST, 0.0, 1.0)
		return t * t * (3.0 - 2.0 * t)
	return 1.0


func _biome_cell_encoded(point: Vector2, cached_biome: StringName = &"") -> Color:
	var b: StringName = cached_biome if cached_biome != &"" else ContinentGeography.land_biome_at(point)
	var b_idx: int = ContinentGeography.biome_index(b)
	var blend: float = _region_blend_factor(point)
	var is_road_soil: float = 1.0 if (WorldLayout.region_at(point) == &"" and road_at(point) and not water_at(point)) else 0.0
	return Color(
		(float(b_idx) + 0.5) / 8.0,
		blend,
		is_road_soil,
		1.0
	)


func _effective_biome_index(point: Vector2, cached_biome: StringName = &"") -> int:
	if _region_blend_factor(point) < 0.45:
		return 0
	var b: StringName = cached_biome if cached_biome != &"" else ContinentGeography.land_biome_at(point)
	return ContinentGeography.biome_index(b)


func _write_biome_pixel(cell: Vector2i, cached_biome: StringName = &"") -> void:
	if _job_biome_img == null:
		return
	var px: int = cell.x + 1
	var py: int = cell.y + 1
	if px < 0 or py < 0 or px >= _job_biome_img.get_width() or py >= _job_biome_img.get_height():
		return
	var world_p: Vector2 = _job.position + Vector2(cell * TILE) + Vector2(8.0, 8.0)
	var b: StringName = cached_biome if cached_biome != &"" else ContinentGeography.land_biome_at(world_p)
	var b_idx: int = ContinentGeography.biome_index(b)
	var blend: float = _region_blend_factor(world_p)
	var is_road_soil: float = 1.0 if (WorldLayout.region_at(world_p) == &"" and road_at(world_p) and not water_at(world_p)) else 0.0
	_job_biome_img.set_pixel(px, py, Color((float(b_idx) + 0.5) / 8.0, blend, is_road_soil, 1.0))
	_job_effective_biome[cell] = 0 if blend < 0.45 else b_idx


## Pinggir tetangga disemai bertahap; tadinya 136 kueri geografi sekaligus.
func _seed_border(count: int) -> void:
	var side: int = CHUNK / TILE
	var last: int = mini((side + 2) * 4, _job_border_index + count)
	while _job_border_index < last:
		var along: int = _job_border_index / 4 - 1
		var options: Array[Vector2i] = [Vector2i(along, -1), Vector2i(along, side), Vector2i(-1, along), Vector2i(side, along)]
		var cell: Vector2i = options[_job_border_index % 4]
		var world_p: Vector2 = _job.position + Vector2(cell * TILE) + Vector2(8.0, 8.0)
		var land_biome: StringName = ContinentGeography.land_biome_at(world_p)
		_job_kinds.set_cell(cell, 0, _atlas_for(_job_key * side + cell, land_biome))
		_write_biome_pixel(cell, land_biome)
		_job_border_index += 1


## Jenis petak sebagai ubin; petak berdek tetap dihitung air agar tepinya menyambung.
func _atlas_for(tile: Vector2i, cached_biome: StringName = &"") -> Vector2i:
	var point: Vector2 = Vector2(tile * TILE) + Vector2(8, 8)
	var variation: int = posmod(tile.x * 7 + tile.y * 3 + tile.x * tile.y * 11, 4)
	if WorldLayout.region_at(point) != &"":
		if _region_border.has(tile):
			return _region_border[tile]
		return Vector2i((4 if road_at(point) else 0) + variation, 0)
	if water_at(point):
		return Vector2i(12 + variation, 1 if _is_deep_sea(point) else 0)
	if road_at(point):
		return Vector2i(4 + variation, 0)
	var land_biome: StringName = cached_biome if cached_biome != &"" else ContinentGeography.land_biome_at(point)
	if land_biome == &"wetland":
		return Vector2i(8 + variation, 1)
	if _beach_at(point):
		return Vector2i(8 + variation, 0)
	return Vector2i(variation, 0)


func _paint_rows(count: int) -> void:
	var key: Vector2i = _job_key
	var side: int = CHUNK / TILE
	if _job_row >= side * 2:
		if _job_flora == null:
			_job_flora = ContinentFlora.new(self, _job, key, _job_ground)
		var complete: bool = _job_flora.grow_step() if count == 1 else _job_flora.grow(count)
		if complete:
			_finish_chunk(key)
		return
	if _job_row >= side:
		for cell_index: int in (8 if count == 1 else count * side):
			if _job_row >= side * 2:
				break
			_paint_edge_cell(Vector2i(_job_column, _job_row - side))
			_job_column += 1
			if _job_column == side:
				_job_column = 0
				_job_row += 1
		return
	for cell_index: int in (8 if count == 1 else count * side):
		if _job_row >= side:
			break
		var cell: Vector2i = Vector2i(_job_column, _job_row)
		var point: Vector2 = _job.position + Vector2(cell * TILE) + Vector2(8, 8)
		var land_biome: StringName = ContinentGeography.land_biome_at(point)
		var atlas: Vector2i = _atlas_for(key * side + cell, land_biome)
		_job_kinds.set_cell(cell, 0, atlas)
		_write_biome_pixel(cell, land_biome)
		if WorldLayout.region_at(point) != &"":
			# Scene wilayah menggambar tanah dan airnya sendiri di atas alas ini.
			_job_ground.set_cell(cell, 0, Vector2i(atlas.x % 4, 0))
		elif atlas.x >= 12 and road_at(point):
			_job_ground.set_cell(cell, 99, Vector2i(4, 1))
		else:
			_job_ground.set_cell(cell, 0, atlas)
			if atlas.x >= 12 and (atlas.y == 0 or atlas.y == 1):
				_job_water_count += 1
				if land_biome == &"wetland":
					_job_water_swamp += 1
				elif atlas.y == 1:
					_job_water_sea += 1
		_job_column += 1
		if _job_column == side:
			_job_column = 0
			_job_row += 1


## Petak di luar jangkauan kamera tidak perlu ikut diurutkan tiap frame.
func _flora_in_view(key: Vector2i) -> bool:
	var dx: int = key.x - _center.x
	var dy: int = key.y - _center.y
	if is_inside_tree():
		var vp: Viewport = get_viewport()
		var cam: Camera2D = vp.get_camera_2d() if vp != null else null
		if cam != null and is_instance_valid(cam):
			var vis_size: Vector2 = vp.get_visible_rect().size
			if vis_size.x > 1.0 and vis_size.y > 1.0:
				var zx: float = maxf(cam.zoom.x, 0.05)
				var zy: float = maxf(cam.zoom.y, 0.05)
				var half_world: Vector2 = Vector2(vis_size.x / zx, vis_size.y / zy) * 0.5 + Vector2(FLORA_CANOPY_MARGIN_PX, FLORA_CANOPY_MARGIN_PX)
				var cam_center: Vector2 = cam.get_screen_center_position()
				if cam_center == Vector2.ZERO and cam.global_position != Vector2.ZERO:
					cam_center = cam.global_position
				var view_rect: Rect2 = Rect2(cam_center - half_world, half_world * 2.0)
				var chunk_rect: Rect2 = Rect2(Vector2(key) * CHUNK_PX, Vector2(CHUNK_PX, CHUNK_PX))
				return view_rect.intersects(chunk_rect)
	return absi(dx) <= 1 and absi(dy) <= 1


func _finish_chunk(key: Vector2i) -> void:
	_job_kinds.free()
	_job_kinds = null
	if _job_biome_img != null:
		var side: int = CHUNK / TILE
		_write_biome_pixel(Vector2i(-1, -1))
		_write_biome_pixel(Vector2i(side, -1))
		_write_biome_pixel(Vector2i(-1, side))
		_write_biome_pixel(Vector2i(side, side))
		var biome_tex: ImageTexture = ImageTexture.create_from_image(_job_biome_img)
		var mat_ground: ShaderMaterial = ShaderMaterial.new()
		mat_ground.shader = GROUND_BIOME_SHADER
		mat_ground.set_shader_parameter(&"biome_map", biome_tex)
		mat_ground.set_shader_parameter(&"biome_grass_atlas", BIOME_GRASS_ATLAS)
		mat_ground.set_shader_parameter(&"biome_road_atlas", BIOME_ROAD_ATLAS)
		mat_ground.set_shader_parameter(&"chunk_origin", _job.position)
		mat_ground.set_shader_parameter(&"is_edge_layer", false)
		_job_ground.material = mat_ground
		var mat_edge: ShaderMaterial = ShaderMaterial.new()
		mat_edge.shader = GROUND_BIOME_SHADER
		mat_edge.set_shader_parameter(&"biome_map", biome_tex)
		mat_edge.set_shader_parameter(&"biome_grass_atlas", BIOME_GRASS_ATLAS)
		mat_edge.set_shader_parameter(&"biome_road_atlas", BIOME_ROAD_ATLAS)
		mat_edge.set_shader_parameter(&"chunk_origin", _job.position)
		mat_edge.set_shader_parameter(&"is_edge_layer", true)
		_job_edge.material = mat_edge
		_job_biome_img = null
	if _job_water_count > 0:
		var water_biome: StringName = _resolve_chunk_water_biome(_job.position + Vector2.ONE * (CHUNK_PX * 0.5))
		var wsurf: WaterSurfaceLayer = WaterSurfaceLayer.new()
		wsurf.setup_from_terrain(_job_ground, water_biome)
		# Di atas GroundTerrain (-16) dan tepat di bawah GroundEdge/GroundDeco (-14), CoastalShore (-7), WaterReflection (-6), & jembatan (-5).
		wsurf.z_index = -15
		_job.add_child(wsurf)
		_job.move_child(wsurf, _job_ground.get_index() + 1)
	_job_flora.node.visible = _flora_in_view(key)
	_job_flora = null
	# Collider hidup bersama gambarnya agar air tak terlihat tidak menahan pemain.
	_job_ground.collision_enabled = true
	_job.visible = true
	_chunks[key] = _job
	_job = null
	_job_ground = null
	_job_edge = null
	_job_deco = null
	_job_effective_biome.clear()
	_job_water_count = 0
	_job_water_swamp = 0
	_job_water_sea = 0


func _resolve_chunk_water_biome(chunk_center: Vector2) -> StringName:
	if _job_water_swamp * 2 >= _job_water_count:
		return &"swamp"
	if WorldLayout.is_benua_id(&"lake") and WorldLayout.distance_to_rect(chunk_center, WorldLayout.get_rect(&"lake")) <= 700.0:
		return &"lake"
	if _job_water_sea * 2 >= _job_water_count:
		return &"coastal"
	return &"river"


func _paint_edge_cell(cell: Vector2i) -> void:
	var point: Vector2 = _job.position + Vector2(cell * TILE) + Vector2(8, 8)
	if _job_ground.get_cell_source_id(cell) != 0 or WorldLayout.region_at(point) != &"":
		return
	var ground_atlas: Vector2i = _job_ground.get_cell_atlas_coords(cell)
	var is_road_cell: bool = (ground_atlas.x >= 4 and ground_atlas.x < 8 and ground_atlas.y == 0)
	var found: Dictionary = LuminaGroundEdgeSync.compute_edge_for_cell(_job_kinds, cell, false, not _beside_sand(cell), {}, true)
	if bool(found["has_edge"]):
		_job_edge.set_cell(cell, 0, found["atlas"] as Vector2i, int(found["alt"]))
	else:
		var is_grass_cell: bool = (ground_atlas.x < 4 and ground_atlas.y == 0)
		var is_wetland_cell: bool = (ground_atlas.x >= 8 and ground_atlas.x < 12 and ground_atlas.y == 1)
		if is_grass_cell or is_wetland_cell:
			var b_idx: int = int(_job_effective_biome[cell]) if _job_effective_biome.has(cell) else _effective_biome_index(point)
			var fleck: Vector2i = ContinentFlora.biome_fleck_at(_job_key * (CHUNK / TILE) + cell, b_idx)
			if fleck.x >= 0:
				_job_deco.set_cell(cell, BIOME_DECO_SOURCE_ID, fleck)
		elif is_road_cell:
			var b_idx_r: int = int(_job_effective_biome[cell]) if _job_effective_biome.has(cell) else _effective_biome_index(point)
			var road_fleck: Vector2i = ContinentFlora.biome_road_fleck_at(_job_key * (CHUNK / TILE) + cell, b_idx_r)
			if road_fleck.x >= 0:
				_job_deco.set_cell(cell, BIOME_ROAD_DECO_SOURCE_ID, road_fleck)


## Air yang bertemu pasir memakai buih pantai, bukan tebing tanah.
func _beside_sand(cell: Vector2i) -> bool:
	for y: int in range(-1, 2):
		for x: int in range(-1, 2):
			if LuminaGroundEdgeSync.cell_kind_at(_job_kinds, cell + Vector2i(x, y)) == 3:
				return true
	return false


## Dek papan di atas air lama milik scene wilayah yang dilintasi jalan benua.
func build_local_deck(cells: Array[Vector2i], origin: Vector2) -> TileMapLayer:
	var layer: TileMapLayer = TileMapLayer.new()
	layer.name = "ContinentDeck"
	layer.z_index = -6
	layer.tile_set = _tileset
	for cell: Vector2i in cells:
		layer.set_cell(cell, 99, Vector2i(4, 1))
		_local_decks[_tile_key(origin + Vector2(cell * TILE) + Vector2(8, 8))] = true
	return layer


static func _tile_key(point: Vector2) -> Vector2i:
	return Vector2i(floori(point.x / TILE), floori(point.y / TILE))


func is_bridge_at(point: Vector2) -> bool:
	if _local_decks.has(_tile_key(point)):
		return true
	return water_at(point) and road_at(point)


func surface_at(point: Vector2) -> StringName:
	if is_bridge_at(point):
		return &"wood"
	if water_at(point):
		return &"water"
	if road_at(point):
		return &"dirt"
	if ContinentGeography.land_biome_at(point) == &"wetland":
		return &"swamp"
	if _beach_at(point):
		return &"sand"
	return &"grass"

class_name ContinentGeography
extends RefCounted
## Geografi benua dari desain yang disetujui. Semua koordinat tersimpan dalam piksel dunia.
## is_land menguji siluet daratan; water_at juga mencakup danau dan aliran sungai.

const WORLD_SCALE: float = 32.0
## Setapak lebih sempit dari ini tergambar putus-putus pada petak 16 px.
const MIN_PATH_WIDTH: float = 30.0
const BUCKET_SIZE: float = 1024.0
const DATA_PATH: String = "res://data/world/benua_design.json"
const _LAKE_PROBE_DIRS: Array[Vector2] = [
	Vector2.UP,
	Vector2.DOWN,
	Vector2.LEFT,
	Vector2.RIGHT,
	Vector2(0.70710678, 0.70710678),
	Vector2(-0.70710678, 0.70710678),
	Vector2(0.70710678, -0.70710678),
	Vector2(-0.70710678, -0.70710678),
]

## Nama wilayah kanonik sesuai kontrak Benua Lumina (21 wilayah + alias peta benua).
const CANONICAL_REGION_NAMES: Dictionary = {
	"village": "Desa Lumina",
	"training": "Arena Latihan Desa",
	"training_glade": "Arena Latihan Desa",
	"forest": "Hutan Lumina",
	"deepwood": "Hutan Dalam",
	"river": "Jalur Sungai Senja",
	"lake": "Danau Cermin",
	"meadow": "Padang Angin",
	"cave": "Gua Batu",
	"swamp": "Rawa Senja",
	"snow": "Puncak Beku",
	"road": "Jalan Raya Lama",
	"kgate": "Gerbang Kota Lumina",
	"kpasar": "Distrik Pasar",
	"kpermukiman": "Distrik Permukiman",
	"kakademi": "Distrik Akademi",
	"kbawah": "Kota Bawah",
	"new-west": "Desa Pertanian",
	"desa_pertanian": "Desa Pertanian",
	"new-central": "Desa Rempah",
	"desa_rempah": "Desa Rempah",
	"new-east": "Desa Ternak",
	"desa_ternak": "Desa Ternak",
	"new-south": "Desa Pesisir",
	"desa_pesisir": "Desa Pesisir",
	"capital": "Ibu Kota Kerajaan",
	"ibu_kota": "Ibu Kota Kerajaan",
}

const CANONICAL_LANDMARK_NAMES: Dictionary = {
	"ruins": "Reruntuhan Kota Kuno Aurel",
	"tower": "Menara Pengawas Runtuh",
	"stones": "Lingkar Batu Rimba",
	"fort": "Benteng Sendaru Terbengkalai",
	"lighthouse": "Mercusuar Tua Tanjung Timur",
	"tree": "Pohon Raksasa Peralihan",
}

const CANONICAL_LANDMARK_DESCRIPTIONS: Dictionary = {
	"ruins": "Reruntuhan pualam Kerajaan Aurel di pedalaman yang dibelah akar purba, menyimpan jejak ukiran obor Ordo Penjaga Cahaya.",
	"tower": "Bekas pos jaga kayu dan batu di ambang Hutan Dalam dengan sisa jelaga obor bandit penjarah dan cakaran satwa gelisah.",
	"stones": "Cincin sembilan batu purba di inti rimba tempat lumut lumen mulai meredup di sisi luarnya akibat pengerukan kristal.",
	"fort": "Benteng batu tua peninggalan Perang Akar di tepian rawa tenggara yang kini kerap dipakai pengintai resimen Panglima Gandewa.",
	"lighthouse": "Menara mercusuar tua di tanjung timur yang menyimpan buku catatan minyak lentera dan sandi sekoci malam menuju Benua Timur.",
	"tree": "Pohon raksasa tua di batas peralihan hutan dan Padang Angin tempat pengelana serta pemburu mengikat kain penanda arah.",
}

const CANONICAL_ACTIVITY_NAMES: Dictionary = {
	"activity-1": "Ladang & Penggilingan Lumina",
	"activity-2": "Kebun & Lumbung Barat",
	"activity-3": "Kebun Rempah Berundak",
	"activity-4": "Padang Ternak Timur",
	"activity-5": "Tambatan & Pengasapan Pesisir",
	"activity-6": "Penginapan Jalan Raya",
	"activity-7": "Kemah Pemburu Tepian Rimba",
	"activity-8": "Dermaga & Pancing Danau Cermin",
	"activity-9": "Pos Kafilah Koridor Timur",
	"activity-10": "Gerobak Rusak Tepi Jalan",
	"activity-11": "Makam Tua Rimba",
	"activity-12": "Bekas Perkemahan Tergesa",
	"activity-13": "Undakan Air Terjun Padang",
	"activity-14": "Tebing Pandang Dataran Timur",
	"activity-15": "Padang Bunga Liar",
	"activity-16": "Jejak Satwa Peralihan",
}

const CANONICAL_ACTIVITY_DESCRIPTIONS: Dictionary = {
	"activity-1": "Lahan gandum, lumbung, dan penggilingan pinggiran Desa Lumina yang menyokong dapur warga dan kedai Bu Rina.",
	"activity-2": "Kebun pangan dan lumbung luar Desa Pertanian binaan Bu Prapti di sisi barat benua.",
	"activity-3": "Kotak kebun herba berundak pinggiran Desa Rempah tempat Nimas memantau pertumbuhan bunga lentera.",
	"activity-4": "Padang penggembalaan dan kandang hewan beban di pinggiran Desa Ternak di jalur kafilah Juragan Mahesa.",
	"activity-5": "Tambatan kayu, rak pengasapan ikan, dan gudang jala nelayan di pesisir luar Desa Pesisir.",
	"activity-6": "Penginapan singgah di tepi Jalan Raya Lama antara Kota Lumina dan wilayah desa selatan.",
	"activity-7": "Kemah pemburu di ambang Hutan Dalam tempat warga desa dan anggota Balai Pemburu Tapak Senja bertukar kabar jalur.",
	"activity-8": "Dermaga kayu sunyi di tepi barat Danau Cermin yang menghadap pulau Kuil Penjaga Cahaya.",
	"activity-9": "Pos persinggahan kafilah di koridor dagang utama antara Kota Lumina dan Ibu Kota Kerajaan.",
	"activity-10": "Gerobak dagang patah poros di bahu jalan antara Jalan Raya Lama dan Danau Cermin dengan sisa nota pangan.",
	"activity-11": "Makam batu berlumut di jalur samping Hutan Dalam yang masih sesekali diziarahi warga desa sekitar.",
	"activity-12": "Bekas perkemahan yang ditinggalkan tergesa-gesa di jalur menuju Reruntuhan Kota Kuno Aurel.",
	"activity-13": "Undakan batu anak sungai di sisi Padang Angin tempat gembala dan pengintai beristirahat.",
	"activity-14": "Tebing rendah di dataran timur yang menyajikan pandangan luas menuju Desa Ternak dan tanjung pesisir.",
	"activity-15": "Kantong padang bunga liar di sisi Padang Angin tempat warga Desa Lumina memetik kelopak herba.",
	"activity-16": "Jalur peralihan hutan dan lembah sungai yang dipenuhi jejak rusa serta kelinci dari pedalaman.",
}

## Indeks tetap 8 bioma darat alami (0..7) untuk shader medan & peta benua.
const LAND_BIOME_ORDER: Array[StringName] = [
	&"grassland",
	&"flower_meadow",
	&"woodland",
	&"autumn_woods",
	&"pine_highlands",
	&"golden_steppe",
	&"river_valley",
	&"wetland",
]

## Identitas bioma alami Benua Lumina (tanpa gurun, salju, maupun bioma fantasi).
const BIOME_META: Dictionary = {
	&"grassland": {
		"name": "Padang Rumput Subur",
		"subtitle": "Hamparan Hijau & Semanggi",
		"map_color": Color("#9db86e"),
	},
	&"flower_meadow": {
		"name": "Padang Bunga & Herba",
		"subtitle": "Lereng Wangi & Kelopak Liar",
		"map_color": Color("#a9ca7a"),
	},
	&"woodland": {
		"name": "Rimba Hutan Lebat",
		"subtitle": "Tajuk Teduh & Pakis Lumut",
		"map_color": Color("#4a7349"),
	},
	&"autumn_woods": {
		"name": "Hutan Gugur Keemasan",
		"subtitle": "Daun Amber & Rimbun Tembaga",
		"map_color": Color("#c88649"),
	},
	&"pine_highlands": {
		"name": "Dataran Tinggi Pinus",
		"subtitle": "Cemara Sejuk & Bukit Granit",
		"map_color": Color("#5b826d"),
	},
	&"golden_steppe": {
		"name": "Sabana Keemasan",
		"subtitle": "Alang-Alang Emas & Angin Lapang",
		"map_color": Color("#c9b667"),
	},
	&"river_valley": {
		"name": "Lembah Sungai Subur",
		"subtitle": "Willow Rindang & Gelagah Air",
		"map_color": Color("#6da66b"),
	},
	&"wetland": {
		"name": "Rawa & Lahan Basah",
		"subtitle": "Lumut Lembap & Muara Tenang",
		"map_color": Color("#577b68"),
	},
	&"coastal": {
		"name": "Pesisir Teluk Kelapa",
		"subtitle": "Pasir Hangat & Angin Laut",
		"map_color": Color("#d8cc98"),
	},
}

static var _data: Dictionary = {}
static var _loaded: bool = false
static var _geometry_ready: bool = false
static var _land: PackedVector2Array = PackedVector2Array()
static var _lake: PackedVector2Array = PackedVector2Array()
static var _lake_bounds: Rect2 = Rect2()
static var _mouths: Array[PackedVector2Array] = []
static var _mouth_bounds: Array[Rect2] = []
static var _roads: Array[Dictionary] = []
static var _rivers: Array[Dictionary] = []
static var _centers: Dictionary = {}
static var _bounds: Rect2i = Rect2i()
static var _coast_rows: Dictionary = {}
static var _coast_boundary_cells: Dictionary = {}
static var _land_cells: Dictionary = {}
static var _road_segments: Array[Dictionary] = []
static var _river_segments: Array[Dictionary] = []
static var _road_buckets: Dictionary = {}
static var _river_buckets: Dictionary = {}
static var _relief: Array[Dictionary] = []
static var _biomes_cache: Array[Dictionary] = []


static func sanitize_text(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


static func canonical_region_name(id: String) -> String:
	if CANONICAL_REGION_NAMES.has(id):
		return str(CANONICAL_REGION_NAMES[id])
	return sanitize_text(id)


static func canonical_landmark_name(id: String) -> String:
	if CANONICAL_LANDMARK_NAMES.has(id):
		return str(CANONICAL_LANDMARK_NAMES[id])
	return sanitize_text(id)


static func canonical_activity_name(id: String) -> String:
	if CANONICAL_ACTIVITY_NAMES.has(id):
		return str(CANONICAL_ACTIVITY_NAMES[id])
	return sanitize_text(id)


static func landmark_description(id: String) -> String:
	if CANONICAL_LANDMARK_DESCRIPTIONS.has(id):
		return str(CANONICAL_LANDMARK_DESCRIPTIONS[id])
	return ""


static func _normalize_canonical_texts(design: Dictionary) -> void:
	for marker_v: Variant in design.get("region_markers", []):
		if not (marker_v is Dictionary):
			continue
		var marker: Dictionary = marker_v as Dictionary
		var mid: String = str(marker.get("id", ""))
		if CANONICAL_REGION_NAMES.has(mid):
			marker["name"] = str(CANONICAL_REGION_NAMES[mid])
		elif marker.has("name"):
			marker["name"] = sanitize_text(str(marker["name"]))
		if marker.has("description"):
			marker["description"] = sanitize_text(str(marker["description"]))

	for lm_v: Variant in design.get("landmarks", []):
		if not (lm_v is Dictionary):
			continue
		var lm: Dictionary = lm_v as Dictionary
		var lid: String = str(lm.get("id", ""))
		if CANONICAL_LANDMARK_NAMES.has(lid):
			lm["name"] = str(CANONICAL_LANDMARK_NAMES[lid])
		elif lm.has("name"):
			lm["name"] = sanitize_text(str(lm["name"]))
		if CANONICAL_LANDMARK_DESCRIPTIONS.has(lid):
			lm["description"] = str(CANONICAL_LANDMARK_DESCRIPTIONS[lid])
		elif lm.has("description"):
			lm["description"] = sanitize_text(str(lm["description"]))

	for act_v: Variant in design.get("activities", []):
		if not (act_v is Dictionary):
			continue
		var act: Dictionary = act_v as Dictionary
		var aid: String = str(act.get("id", ""))
		if CANONICAL_ACTIVITY_NAMES.has(aid):
			act["name"] = str(CANONICAL_ACTIVITY_NAMES[aid])
		elif act.has("name"):
			act["name"] = sanitize_text(str(act["name"]))
		if CANONICAL_ACTIVITY_DESCRIPTIONS.has(aid):
			act["description"] = str(CANONICAL_ACTIVITY_DESCRIPTIONS[aid])
		elif act.has("description"):
			act["description"] = sanitize_text(str(act["description"]))

	for rel_v: Variant in design.get("relief", []):
		if rel_v is Dictionary and (rel_v as Dictionary).has("name"):
			var rel: Dictionary = rel_v as Dictionary
			rel["name"] = sanitize_text(str(rel["name"]))

	for note_i: int in range((design.get("notes", []) as Array).size()):
		var notes: Array = design.get("notes", []) as Array
		notes[note_i] = sanitize_text(str(notes[note_i]))


static func data() -> Dictionary:
	if not _loaded:
		_loaded = true
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if parsed is Dictionary:
			_data = parsed
			_normalize_canonical_texts(_data)
		else:
			push_error("Data geografi Benua Lumina tidak dapat dibaca.")
	return _data


static func map_to_world(point: Vector2) -> Vector2:
	return point * WORLD_SCALE


static func land_polygon() -> PackedVector2Array:
	_ensure_geometry()
	return _land


static func lake_polygon() -> PackedVector2Array:
	_ensure_geometry()
	return _lake


static func roads() -> Array[Dictionary]:
	_ensure_geometry()
	return _roads


static func rivers() -> Array[Dictionary]:
	_ensure_geometry()
	return _rivers


static func relief() -> Array[Dictionary]:
	_ensure_geometry()
	return _relief


static func relief_at(point: Vector2) -> String:
	_ensure_geometry()
	for ridge: Dictionary in _relief:
		if (ridge.bounds as Rect2).has_point(point) and Geometry2D.is_point_in_polygon(point, ridge.points):
			return str(ridge.name)
	return ""


static func bounds() -> Rect2i:
	_ensure_geometry()
	return _bounds


static func region_center(id: String) -> Vector2:
	_ensure_geometry()
	return _centers.get(id, Vector2.ZERO)


static func is_land(point: Vector2) -> bool:
	_ensure_geometry()
	if not Rect2(_bounds).has_point(point):
		return false
	var cell: Vector2i = _bucket(point)
	if not _coast_boundary_cells.has(cell):
		if not _land_cells.has(cell):
			_land_cells[cell] = _inside_coast((Vector2(cell) + Vector2(0.5, 0.5)) * BUCKET_SIZE, false)
		return bool(_land_cells[cell])
	return _inside_coast(point, true)


static func _inside_coast(point: Vector2, check_boundary: bool) -> bool:
	var inside: bool = false
	var row: int = floori(point.y / BUCKET_SIZE)
	# Hanya ruas pesisir yang melintasi baris ini diperlukan oleh ray casting.
	var candidates: Array = _coast_rows.get(row, [])
	for index: int in candidates:
		var a: Vector2 = _land[index]
		var b: Vector2 = _land[(index + 1) % _land.size()]
		if check_boundary and point.distance_squared_to(Geometry2D.get_closest_point_to_segment(point, a, b)) < 0.0001:
			return true
		if (a.y > point.y) != (b.y > point.y):
			var cross_x: float = a.x + (point.y - a.y) * (b.x - a.x) / (b.y - a.y)
			if point.x < cross_x:
				inside = not inside
	return inside


static func water_at(point: Vector2) -> bool:
	_ensure_geometry()
	if not is_land(point):
		return true
	if _lake_bounds.has_point(point) and Geometry2D.is_point_in_polygon(point, _lake):
		return true
	for index: int in range(_mouths.size()):
		if _mouth_bounds[index].has_point(point) and Geometry2D.is_point_in_polygon(point, _mouths[index]):
			return true
	return _on_segments(point, _river_buckets, _river_segments)


static func river_at(point: Vector2) -> bool:
	_ensure_geometry()
	return _on_segments(point, _river_buckets, _river_segments)


static func road_at(point: Vector2) -> bool:
	_ensure_geometry()
	return _on_segments(point, _road_buckets, _road_segments)


static func nearest_road_point(point: Vector2) -> Vector2:
	_ensure_geometry()
	if _road_segments.is_empty():
		return point
	var center: Vector2i = _bucket(point)
	var best: Vector2 = point
	var best_squared: float = INF
	var visited: Dictionary = {}
	# Perluas kotak sampai jarak terbaik lebih kecil daripada jarak ke luar kotak.
	var max_ring: int = ceili((Vector2(_bounds.size).length() + point.distance_to(Rect2(_bounds).get_center())) / BUCKET_SIZE) + 2
	for ring: int in range(max_ring):
		for y: int in range(center.y - ring, center.y + ring + 1):
			for x: int in range(center.x - ring, center.x + ring + 1):
				if ring > 0 and abs(x - center.x) != ring and abs(y - center.y) != ring:
					continue
				var candidates: Array = _road_buckets.get(Vector2i(x, y), [])
				for index: int in candidates:
					if visited.has(index):
						continue
					visited[index] = true
					var segment: Dictionary = _road_segments[index]
					var candidate: Vector2 = Geometry2D.get_closest_point_to_segment(point, segment.a, segment.b)
					var squared: float = point.distance_squared_to(candidate)
					if squared < best_squared:
						best_squared = squared
						best = candidate
		var low: Vector2 = Vector2(center - Vector2i(ring, ring)) * BUCKET_SIZE
		var high: Vector2 = Vector2(center + Vector2i(ring + 1, ring + 1)) * BUCKET_SIZE
		var outside_distance: float = minf(minf(point.x - low.x, high.x - point.x), minf(point.y - low.y, high.y - point.y))
		if best_squared <= outside_distance * outside_distance:
			break
	return best


static func nearest_river_point(point: Vector2) -> Vector2:
	_ensure_geometry()
	if _river_segments.is_empty():
		return point
	var best: Vector2 = point
	var best_squared: float = INF
	for segment: Dictionary in _river_segments:
		var candidate: Vector2 = Geometry2D.get_closest_point_to_segment(point, segment.a, segment.b)
		var squared: float = point.distance_squared_to(candidate)
		if squared < best_squared:
			best_squared = squared
			best = candidate
	return best


static func biome_meta(kind: StringName) -> Dictionary:
	return BIOME_META.get(kind, BIOME_META[&"grassland"]) as Dictionary


static func biome_index(kind: StringName) -> int:
	var idx: int = LAND_BIOME_ORDER.find(kind)
	return idx if idx >= 0 else 0


static func biomes() -> Array[Dictionary]:
	_ensure_geometry()
	return _biomes_cache


## Perturbasi organik deterministik agar garis batas antarbioma meliuk alami, tidak bulat kaku.
static func _warp_biome_point(point: Vector2) -> Vector2:
	var wx: float = sin(point.y * 0.00145 + point.x * 0.00042) * 260.0 + cos(point.y * 0.0037 - point.x * 0.0019) * 95.0
	var wy: float = cos(point.x * 0.00138 - point.y * 0.00051) * 260.0 + sin(point.x * 0.0034 + point.y * 0.0021) * 95.0
	return point + Vector2(wx, wy)


## Mengukur kedekatan titik terhadap koridor air tawar sungai/danau secara cepat via bucket.
static func _near_river_corridor(point: Vector2, margin: float) -> bool:
	if _lake_bounds.grow(margin).has_point(point):
		var step_dist: float = margin * 0.85
		for dir: Vector2 in _LAKE_PROBE_DIRS:
			if Geometry2D.is_point_in_polygon(point + dir * step_dist, _lake):
				return true
	var center: Vector2i = _bucket(point)
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var candidates: Array = _river_buckets.get(center + Vector2i(dx, dy), [])
			for index: int in candidates:
				var segment: Dictionary = _river_segments[index]
				var closest: Vector2 = Geometry2D.get_closest_point_to_segment(point, segment.a, segment.b)
				var reach: float = float(segment.radius) + margin
				if point.distance_squared_to(closest) <= reach * reach:
					return true
	return false


static func land_biome_at(point: Vector2) -> StringName:
	_ensure_geometry()
	var warped: Vector2 = _warp_biome_point(point)
	var result: StringName = &"grassland"
	var strongest: float = 0.0
	for biome: Dictionary in _biomes_cache:
		var center: Vector2 = biome["center"] as Vector2
		var inv_radii: Vector2 = biome["inv_radii"] as Vector2
		var unit: Vector2 = (warped - center) * inv_radii
		var weight: float = (1.0 - unit.length_squared()) * float(biome["opacity"])
		if weight > strongest:
			strongest = weight
			result = biome["kind"] as StringName
	# Koridor hijau subur di sepanjang bantaran sungai tawar non-rawa (tepian willow & gelagah).
	if result != &"wetland" and result != &"river_valley":
		var margin: float = 196.0 + sin(point.x * 0.011 + point.y * 0.009) * 32.0
		if _near_river_corridor(point, margin):
			return &"river_valley"
	return result


static func biome_at(point: Vector2) -> StringName:
	_ensure_geometry()
	if water_at(point):
		return &"water"
	return land_biome_at(point)


static func _vector(raw: Array) -> Vector2:
	return Vector2(float(raw[0]), float(raw[1]))


static func _polygon(raw: Array) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	result.resize(raw.size())
	for index: int in range(raw.size()):
		result[index] = _vector(raw[index])
	return result


static func _polygon_bounds(points: PackedVector2Array) -> Rect2:
	if points.is_empty():
		return Rect2()
	var result: Rect2 = Rect2(points[0], Vector2.ZERO)
	for point: Vector2 in points:
		result = result.expand(point)
	return result


static func _bucket(point: Vector2) -> Vector2i:
	return Vector2i(floori(point.x / BUCKET_SIZE), floori(point.y / BUCKET_SIZE))


static func _on_segments(point: Vector2, buckets: Dictionary, segments: Array[Dictionary]) -> bool:
	var candidates: Array = buckets.get(_bucket(point), [])
	for index: int in candidates:
		var segment: Dictionary = segments[index]
		var closest: Vector2 = Geometry2D.get_closest_point_to_segment(point, segment.a, segment.b)
		if point.distance_squared_to(closest) <= float(segment.radius_squared):
			return true
	return false


static func _index_paths(raw_paths: Array, converted: Array[Dictionary], buckets: Dictionary, segments: Array[Dictionary]) -> void:
	for raw: Dictionary in raw_paths:
		var entry: Dictionary = raw.duplicate()
		var points: PackedVector2Array = _polygon(raw.points)
		entry.points = points
		converted.append(entry)
		var radius: float = maxf(float(raw.width), MIN_PATH_WIDTH) * 0.5
		for index: int in range(points.size() - 1):
			var a: Vector2 = points[index]
			var b: Vector2 = points[index + 1]
			var segment_index: int = segments.size()
			segments.append({"a": a, "b": b, "radius": radius, "radius_squared": radius * radius})
			var low: Vector2i = _bucket(Vector2(minf(a.x, b.x) - radius, minf(a.y, b.y) - radius))
			var high: Vector2i = _bucket(Vector2(maxf(a.x, b.x) + radius, maxf(a.y, b.y) + radius))
			for y: int in range(low.y, high.y + 1):
				for x: int in range(low.x, high.x + 1):
					var key: Vector2i = Vector2i(x, y)
					if not buckets.has(key):
						buckets[key] = []
					buckets[key].append(segment_index)


static func _ensure_geometry() -> void:
	if _geometry_ready:
		return
	_geometry_ready = true
	var design: Dictionary = data()
	_land = _polygon(design.get("coast", []))
	_lake = _polygon(design.get("lake", []))
	_lake_bounds = _polygon_bounds(_lake).grow(0.01)
	var raw_bounds: Rect2 = _polygon_bounds(_land).grow(384.0)
	var begin: Vector2i = Vector2i(floori(raw_bounds.position.x), floori(raw_bounds.position.y))
	var end: Vector2i = Vector2i(ceili(raw_bounds.end.x), ceili(raw_bounds.end.y))
	_bounds = Rect2i(begin, end - begin)
	for index: int in range(_land.size()):
		var a: Vector2 = _land[index]
		var b: Vector2 = _land[(index + 1) % _land.size()]
		var low: Vector2i = _bucket(Vector2(minf(a.x, b.x) - 0.01, minf(a.y, b.y) - 0.01))
		var high: Vector2i = _bucket(Vector2(maxf(a.x, b.x) + 0.01, maxf(a.y, b.y) + 0.01))
		for y: int in range(low.y, high.y + 1):
			for x: int in range(low.x, high.x + 1):
				_coast_boundary_cells[Vector2i(x, y)] = true
		for row: int in range(floori(minf(a.y, b.y) / BUCKET_SIZE), floori(maxf(a.y, b.y) / BUCKET_SIZE) + 1):
			if not _coast_rows.has(row):
				_coast_rows[row] = []
			_coast_rows[row].append(index)
	for raw: Dictionary in design.get("water_polygons", []):
		var points: PackedVector2Array = _polygon(raw.points)
		_mouths.append(points)
		_mouth_bounds.append(_polygon_bounds(points).grow(0.01))
	_index_paths(design.get("roads", []), _roads, _road_buckets, _road_segments)
	_index_paths(design.get("rivers", []), _rivers, _river_buckets, _river_segments)
	for raw: Dictionary in design.get("relief", []):
		var ridge: Dictionary = raw.duplicate()
		ridge.points = _polygon(raw.points)
		ridge.bounds = _polygon_bounds(ridge.points)
		_relief.append(ridge)
	for marker: Dictionary in design.get("region_markers", []):
		_centers[String(marker.id)] = _vector(marker.position)
	for marker: Dictionary in design.get("landmarks", []):
		_centers[String(marker.id)] = _vector(marker.position)
	_biomes_cache.clear()
	for raw_b: Dictionary in design.get("biomes", []):
		var b_center: Vector2 = _vector(raw_b.center)
		var b_radii: Vector2 = _vector(raw_b.radii)
		var b_inv: Vector2 = Vector2(
			1.0 / maxf(1.0, b_radii.x),
			1.0 / maxf(1.0, b_radii.y)
		)
		_biomes_cache.append({
			"id": str(raw_b.get("id", "")),
			"kind": StringName(str(raw_b.get("kind", "grassland"))),
			"center": b_center,
			"radii": b_radii,
			"inv_radii": b_inv,
			"opacity": float(raw_b.get("opacity", 1.0)),
		})

class_name ContinentFlora
extends RefCounted
## Tumbuhan dan penghias lahan di antara wilayah untuk satu petak medan.
## Semua letak berasal dari hash koordinat dunia, jadi petak selalu tumbuh sama.

const STEP: int = 32
const SLOTS: int = ContinentTerrain.CHUNK / STEP
const TILE: int = ContinentTerrain.TILE
const SIDE: int = ContinentTerrain.CHUNK / ContinentTerrain.TILE
const TREE_FRAMES: int = 8
const MASK: int = 0xffffffff
const NATURE: String = "res://assets/art/nature/"
const TREE_SHADER: Shader = preload("res://systems/world/continent_tree.gdshader")
const ROADSIDE: Array[Texture2D] = [
	preload("res://assets/art/props/prop_signpost.png"),
	preload("res://assets/art/props/village_week/fence_broken.png"),
	preload("res://assets/art/nature/rock_moss.png"),
	preload("res://assets/art/props/farm/wood_log.png"),
]
const COCONUT_TREE: String = "tree_coconut_sheet"
const BEACH_CARPETS: Array[String] = ["clutter_pebbles", "clutter_branch"]
const BEACH_DUNE_GRASS: Array[String] = [
	"grass_tuft_dry", "grass_mid_dry", "reed_plume_gold_b", "grass_dry_windswept", "grass_dry_thistle", "bush_dry_scrub",
]
const BEACH_ROCKS: Array[String] = [
	"rock_small", "rock_big", "rock_dry", "rock_river", "rock_flat_slab", "rock_cluster_pebbles", "rock_dry_layered",
]
const SOLID_ROCKS: Array[String] = [
	"rock_big", "rock_moss_big", "rock_boulder", "rock_grassy_crag", "rock_moss_split",
	"rock_dry_layered", "rock_swamp_sunken", "rock_highland_granite",
]
const BAY_PALM_REACH: float = 1800.0
const REGIONAL_ZONE_SPECS: Array[Dictionary] = [
	{"region": &"desa_pertanian", "set_key": &"farmland_fringe", "reach": 1600.0},
	{"region": &"desa_rempah", "set_key": &"herb_slopes", "reach": 1600.0},
	{"region": &"desa_ternak", "set_key": &"ranch_plains", "reach": 1800.0},
	{"region": &"ibu_kota", "set_key": &"royal_approach", "reach": 1700.0},
]
const CLEAR: int = 0
const ROAD: int = 1
const WATER: int = 2
const SAND: int = 3
const REGION: int = 4
const SETS: Dictionary = {
	&"grassland": {
		"trees": ["tree_tall_sheet", "tree_tall_v2_sheet", "tree_tall_v3_sheet", "tree_tall_v4_sheet"],
		"young": "tree_tall_young_sheet",
		"tufts": ["grass_tuft_spring", "grass_fern_spring", "grass_broadleaf", "grass_tuft_river", "clutter_clovers"],
		"mids": ["grass_mid_spring", "grass_tall_lean", "grass_mid_river"],
		"flowers": ["grass_flower_spring", "grass_wildflower_gold", "grass_flower_forest"],
		"bushes": ["bush_green", "bush_tiered", "bush_berry", "bush_flower_spring", "bush_low_wide", "bush_fern_cluster"],
		"thick": "clutter_thick_grass",
		"rocks": ["rock_small", "rock_moss", "rock_big", "rock_boulder", "rock_flat_slab", "rock_cluster_pebbles", "rock_grassy_crag"],
		"reeds": ["reed_plume_spring", "reed_plume_gold", "reed_plume_gold_b"],
		"shores": ["reed_cattail", "reed_plume_spring", "rock_river"],
		"litter": "clutter_fallen_leaves", "litter_at": 0.93, "grove": 0.71,
		"flower_q": 0.28, "reed_patch": 0.72, "rock_chance": 0.05,
	},
	&"flower_meadow": {
		"trees": ["tree_tall_sheet", "tree_tall_v2_sheet", "tree_tall_sakura_sheet", "tree_tall_river_sheet"],
		"young": "tree_tall_sakura_young_sheet",
		"tufts": ["clutter_clovers", "grass_tuft_spring", "grass_fern_spring", "grass_broadleaf"],
		"mids": ["grass_mid_spring", "grass_tall_lean", "grass_mid_river"],
		"flowers": ["grass_flower_meadow_blue", "grass_flower_meadow_pink", "grass_flower_spring", "grass_wildflower_gold", "grass_flower_forest"],
		"bushes": ["bush_flower_spring", "bush_berry", "bush_green", "bush_tiered", "bush_fern_cluster"],
		"thick": "clutter_thick_grass",
		"rocks": ["rock_small", "rock_flat_slab", "rock_cluster_pebbles", "rock_grassy_crag"],
		"reeds": ["reed_plume_spring", "reed_plume_gold"],
		"shores": ["reed_plume_spring", "reed_cattail", "rock_river"],
		"litter": "clutter_clovers", "litter_at": 0.84, "grove": 0.74,
		"flower_q": 0.56, "reed_patch": 0.74, "rock_chance": 0.04,
	},
	&"woodland": {
		"trees": ["tree_tall_dark_sheet", "tree_tall_dark_v2_sheet", "tree_tall_dark_v3_sheet", "tree_tall_dark_v4_sheet"],
		"young": "tree_tall_dark_young_sheet",
		"tufts": ["grass_tuft_forest", "grass_fern_spring", "grass_broadleaf", "clutter_clovers"],
		"mids": ["grass_mid_forest", "grass_tall_lean", "grass_mid_spring"],
		"flowers": ["grass_flower_forest", "grass_wildflower_gold"],
		"bushes": ["bush_green", "bush_tiered", "bush_berry", "bush_fern_cluster", "bush_low_wide"],
		"thick": "clutter_thick_grass_dark",
		"rocks": ["rock_moss", "rock_moss_big", "rock_moss_split", "rock_small", "rock_boulder", "rock_grassy_crag", "rock_flat_slab", "rock_cluster_pebbles"],
		"reeds": ["reed_plume_forest", "reed_plume_spring"],
		"shores": ["reed_plume_forest", "rock_river", "reed_cattail"],
		"litter": "clutter_fallen_leaves", "litter_at": 0.86, "grove": 0.39,
		"flower_q": 0.16, "reed_patch": 0.74, "rock_chance": 0.07,
	},
	&"autumn_woods": {
		"trees": ["tree_autumn_amber_sheet", "tree_autumn_crimson_sheet", "tree_autumn_gold_sheet", "tree_autumn_amber_sheet"],
		"young": "tree_autumn_young_sheet",
		"tufts": ["grass_tuft_dry", "grass_broadleaf", "grass_fern_spring", "grass_tuft_forest"],
		"mids": ["grass_mid_dry", "grass_tall_lean", "grass_mid_forest"],
		"flowers": ["grass_wildflower_gold", "grass_flower_dry"],
		"bushes": ["bush_autumn", "bush_autumn", "bush_berry", "bush_dry_scrub", "bush_fern_cluster"],
		"thick": "clutter_thick_grass_dry",
		"rocks": ["rock_moss", "rock_moss_big", "rock_boulder", "rock_flat_slab", "rock_dry", "rock_cluster_pebbles"],
		"reeds": ["reed_plume_gold", "reed_plume_gold_b"],
		"shores": ["reed_plume_gold", "reed_cattail", "rock_river"],
		"litter": "clutter_autumn_leaves", "litter_at": 0.68, "grove": 0.48,
		"flower_q": 0.22, "reed_patch": 0.74, "rock_chance": 0.06,
	},
	&"pine_highlands": {
		"trees": ["tree_pine_sheet", "tree_pine_v2_sheet", "tree_pine_sheet", "tree_tall_dark_sheet"],
		"young": "tree_pine_young_sheet",
		"tufts": ["grass_tuft_forest", "grass_fern_spring", "grass_broadleaf", "grass_tuft_spring"],
		"mids": ["grass_mid_forest", "grass_tall_lean"],
		"flowers": ["grass_flower_meadow_blue", "grass_flower_forest"],
		"bushes": ["bush_pine_shrub", "bush_pine_shrub", "bush_fern_cluster", "bush_low_wide", "bush_berry"],
		"thick": "clutter_thick_grass_dark",
		"rocks": ["rock_highland_granite", "rock_highland_granite", "rock_grassy_crag", "rock_boulder", "rock_moss_big", "rock_flat_slab", "rock_small"],
		"reeds": ["reed_plume_forest", "reed_plume_spring"],
		"shores": ["rock_river", "rock_highland_granite", "reed_plume_forest"],
		"litter": "clutter_branch", "litter_at": 0.90, "grove": 0.50,
		"flower_q": 0.16, "reed_patch": 0.76, "rock_chance": 0.11,
	},
	&"golden_steppe": {
		"trees": ["tree_savanna_oak_sheet", "tree_savanna_oak_v2_sheet", "tree_savanna_oak_sheet", "tree_tall_dry_sheet"],
		"young": "tree_savanna_young_sheet",
		"tufts": ["grass_tuft_dry", "grass_dry_windswept", "grass_dry_thistle", "grass_tuft_spring"],
		"mids": ["grass_mid_dry", "grass_tall_lean"],
		"flowers": ["grass_wildflower_gold", "grass_flower_dry"],
		"bushes": ["bush_dry_scrub", "bush_low_wide", "bush_berry"],
		"thick": "clutter_thick_grass_dry",
		"rocks": ["rock_dry_layered", "rock_dry", "rock_flat_slab", "rock_boulder", "rock_small", "rock_cluster_pebbles"],
		"reeds": ["reed_plume_gold", "reed_plume_gold_b", "grass_tall_steppe_gold"],
		"shores": ["reed_plume_gold", "reed_cattail", "rock_river"],
		"litter": "clutter_branch", "litter_at": 0.94, "grove": 0.75,
		"flower_q": 0.20, "reed_patch": 0.62, "rock_chance": 0.08,
	},
	&"river_valley": {
		"trees": ["tree_willow_sheet", "tree_willow_sheet", "tree_tall_river_sheet", "tree_tall_river_v2_sheet"],
		"young": "tree_willow_young_sheet",
		"tufts": ["grass_tuft_river", "grass_fern_spring", "grass_broadleaf", "clutter_clovers", "grass_tuft_spring"],
		"mids": ["grass_mid_river", "grass_mid_spring", "grass_tall_lean"],
		"flowers": ["grass_flower_meadow_blue", "grass_flower_spring", "grass_wildflower_gold"],
		"bushes": ["bush_fern_cluster", "bush_flower_spring", "bush_green", "bush_tiered"],
		"thick": "clutter_thick_grass",
		"rocks": ["rock_river", "rock_moss", "rock_moss_split", "rock_flat_slab", "rock_cluster_pebbles"],
		"reeds": ["reed_cattail", "reed_plume_spring", "reed_plume_forest"],
		"shores": ["reed_cattail", "reed_plume_spring", "rock_river"],
		"litter": "clutter_clovers", "litter_at": 0.90, "grove": 0.58,
		"flower_q": 0.34, "reed_patch": 0.64, "rock_chance": 0.06,
	},
	&"wetland": {
		"trees": ["tree_tall_swamp_sheet", "tree_tall_swamp_v2_sheet", "tree_tall_swamp_v3_sheet", "tree_tall_swamp_v4_sheet"],
		"young": "tree_tall_swamp_young_sheet",
		"tufts": ["grass_tuft_swamp", "grass_swamp_fern", "grass_fern_spring", "grass_broadleaf"],
		"mids": ["grass_mid_swamp", "grass_mid_river"],
		"flowers": ["grass_tuft_swamp", "grass_wildflower_gold"],
		"bushes": ["bush_swamp", "bush_swamp_moss", "bush_fern_cluster", "bush_low_wide"],
		"thick": "grass_mid_swamp",
		"rocks": ["rock_moss", "rock_moss_big", "rock_moss_split", "rock_river", "rock_flat_slab", "rock_cluster_pebbles", "rock_swamp_sunken"],
		"reeds": ["reed_cattail_swamp", "reed_plume_forest", "bush_swamp_reeds"],
		"shores": ["reed_cattail_swamp", "rock_river", "bush_swamp_reeds"],
		"litter": "clutter_branch", "litter_at": 0.95, "grove": 0.58,
		"flower_q": 0.14, "reed_patch": 0.65, "rock_chance": 0.06,
	},
	&"farmland_fringe": {
		"trees": ["tree_tall_sheet", "tree_tall_v2_sheet", "tree_tall_v3_sheet", "tree_tall_sakura_sheet"],
		"young": "tree_tall_young_sheet",
		"tufts": ["grass_tuft_spring", "clutter_clovers", "grass_broadleaf", "grass_tuft_river"],
		"mids": ["grass_mid_spring", "grass_tall_lean", "grass_mid_river"],
		"flowers": ["grass_wildflower_gold", "grass_flower_spring", "grass_flower_meadow_pink"],
		"bushes": ["bush_berry", "bush_flower_spring", "bush_green", "bush_low_wide"],
		"thick": "clutter_thick_grass",
		"rocks": ["rock_small", "rock_flat_slab", "rock_cluster_pebbles", "rock_grassy_crag"],
		"reeds": ["reed_plume_gold", "reed_plume_gold_b", "reed_plume_spring"],
		"shores": ["reed_cattail", "reed_plume_gold", "rock_river"],
		"litter": "clutter_fallen_leaves", "litter_at": 0.95, "grove": 0.72,
		"flower_q": 0.34, "reed_patch": 0.72, "rock_chance": 0.05,
	},
	&"herb_slopes": {
		"trees": ["tree_tall_river_sheet", "tree_tall_river_v2_sheet", "tree_tall_sakura_sheet", "tree_willow_sheet"],
		"young": "tree_tall_river_young_sheet",
		"tufts": ["grass_fern_spring", "grass_broadleaf", "grass_tuft_river", "clutter_clovers", "grass_tuft_spring"],
		"mids": ["grass_mid_river", "grass_mid_spring", "grass_mid_forest"],
		"flowers": ["grass_flower_meadow_blue", "grass_flower_meadow_pink", "grass_flower_spring", "grass_wildflower_gold"],
		"bushes": ["bush_flower_spring", "bush_fern_cluster", "bush_berry", "bush_tiered", "bush_green"],
		"thick": "clutter_thick_grass",
		"rocks": ["rock_moss", "rock_moss_split", "rock_small", "rock_flat_slab", "rock_grassy_crag"],
		"reeds": ["reed_plume_spring", "reed_plume_forest", "reed_plume_gold"],
		"shores": ["reed_cattail", "reed_plume_spring", "rock_river"],
		"litter": "clutter_fallen_leaves", "litter_at": 0.93, "grove": 0.60,
		"flower_q": 0.48, "reed_patch": 0.70, "rock_chance": 0.05,
	},
	&"ranch_plains": {
		"trees": ["tree_savanna_oak_sheet", "tree_savanna_oak_v2_sheet", "tree_tall_dry_sheet", "tree_tall_dry_v2_sheet"],
		"young": "tree_savanna_young_sheet",
		"tufts": ["grass_tuft_dry", "grass_dry_windswept", "grass_dry_thistle", "grass_tuft_spring", "clutter_clovers"],
		"mids": ["grass_mid_dry", "grass_tall_lean"],
		"flowers": ["grass_wildflower_gold", "grass_flower_dry", "grass_flower_spring"],
		"bushes": ["bush_dry_scrub", "bush_green", "bush_low_wide", "bush_berry"],
		"thick": "clutter_thick_grass_dry",
		"rocks": ["rock_dry", "rock_dry_layered", "rock_small", "rock_flat_slab", "rock_cluster_pebbles", "rock_boulder"],
		"reeds": ["reed_plume_gold", "reed_plume_gold_b", "grass_tall_steppe_gold"],
		"shores": ["reed_plume_gold", "reed_cattail", "rock_river"],
		"litter": "clutter_branch", "litter_at": 0.95, "grove": 0.74,
		"flower_q": 0.22, "reed_patch": 0.64, "rock_chance": 0.07,
	},
	&"royal_approach": {
		"trees": ["tree_tall_sakura_sheet", "tree_tall_sakura_v2_sheet", "tree_tall_sheet", "tree_pine_sheet"],
		"young": "tree_tall_sakura_young_sheet",
		"tufts": ["grass_tuft_spring", "clutter_clovers", "grass_broadleaf", "grass_fern_spring"],
		"mids": ["grass_mid_spring", "grass_tall_lean"],
		"flowers": ["grass_flower_meadow_pink", "grass_flower_spring", "grass_wildflower_gold", "grass_flower_meadow_blue"],
		"bushes": ["bush_flower_spring", "bush_tiered", "bush_green", "bush_low_wide"],
		"thick": "clutter_thick_grass",
		"rocks": ["rock_flat_slab", "rock_cluster_pebbles", "rock_small", "rock_grassy_crag"],
		"reeds": ["reed_plume_spring", "reed_plume_gold"],
		"shores": ["reed_plume_spring", "rock_river"],
		"litter": "clutter_fallen_leaves", "litter_at": 0.94, "grove": 0.68,
		"flower_q": 0.42, "reed_patch": 0.72, "rock_chance": 0.05,
	},
}

static var _textures: Dictionary = {}
static var _tree_material: ShaderMaterial = null
static var _shadow_material: ShaderMaterial = null
static var _last_shadow_sig: int = -1


## Wadah bayangan pohon per petak (0% CPU: sudut/skala/alpha matahari dikendalikan uniform shader).
class TreeShadows extends Node2D:
	var sprites: Array[Sprite2D] = []

	func add_shadow(shadow: Sprite2D) -> void:
		add_child(shadow)
		sprites.append(shadow)
		var sc: float = float(shadow.get_meta(&"base_scale", 1.0))
		shadow.scale = Vector2(sc, sc)
		shadow.skew = 0.0
		ContinentFlora.sync_sun_shadow_uniforms()


## Tumbuhan rendah digambar sekaligus agar tidak menjadi ratusan node.
class Carpet extends Node2D:
	var items: Array[Array] = []

	func _draw() -> void:
		for item: Array in items:
			draw_texture_rect(item[0] as Texture2D, item[1] as Rect2, false)


var node: Node2D = null
var rustle_spots: Array[Dictionary] = []
var _sway_sprites: Array[Sprite2D] = []
var _sway_kinds: PackedStringArray = PackedStringArray()
var _terrain: ContinentTerrain = null
var _ground: TileMapLayer = null
var _body: StaticBody2D = null
var _carpet: Carpet = null
var _shadows: TreeShadows = null
var _origin: Vector2 = Vector2.ZERO
var _key: Vector2i = Vector2i.ZERO
var _kinds: Dictionary = {}
var _sites: Array[Vector3] = []
var _chunk_regional_set: StringName = &""
var _near_bay_coast: bool = false
var _row: int = 0
var _column: int = 0


func _init(terrain: ContinentTerrain, chunk: Node2D, key: Vector2i, ground: TileMapLayer) -> void:
	_terrain = terrain
	_ground = ground
	_key = key
	_origin = chunk.position
	node = Node2D.new()
	node.name = "Flora"
	node.y_sort_enabled = true
	_carpet = Carpet.new()
	_carpet.name = "Carpet"
	_carpet.z_index = -13
	node.add_child(_carpet)
	_shadows = TreeShadows.new()
	_shadows.name = "TreeShadows"
	_shadows.z_index = -1
	node.add_child(_shadows)
	_body = StaticBody2D.new()
	_body.name = "Batang"
	# Layer menyala saat petak tampil, supaya batang tak terlihat tidak menahan pemain.
	_body.collision_layer = 0
	_body.collision_mask = 0
	node.add_child(_body)
	chunk.add_child(node)
	node.set_meta(&"_flora_ref", self)
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_visual_quality_changed)
		if EventsBus.ref.has_signal(&"time_of_day_changed") and not EventsBus.ref.time_of_day_changed.is_connected(_on_time_of_day_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_of_day_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
	node.tree_exiting.connect(_on_node_tree_exiting)
	sync_sun_shadow_uniforms()
	var center: Vector2 = _origin + Vector2.ONE * ContinentTerrain.CHUNK * 0.5
	for spec: Dictionary in REGIONAL_ZONE_SPECS:
		var reg_id: StringName = spec["region"] as StringName
		if WorldLayout.is_benua_id(reg_id):
			var reach: float = float(spec["reach"])
			if WorldLayout.distance_to_rect(center, WorldLayout.get_rect(reg_id)) <= reach:
				_chunk_regional_set = spec["set_key"] as StringName
				break
	if WorldLayout.is_benua_id(&"desa_pesisir"):
		_near_bay_coast = WorldLayout.distance_to_rect(center, WorldLayout.get_rect(&"desa_pesisir")) <= BAY_PALM_REACH
	for group: String in ["landmarks", "activities"]:
		for site: Dictionary in ContinentGeography.data().get(group, []):
			var at: Vector2 = Vector2(float(site.position[0]), float(site.position[1]))
			var radius: float = 450.0 if str(site.id) in ["ruins", "fort"] else 230.0
			if at.distance_to(center) < radius + ContinentTerrain.CHUNK:
				_sites.append(Vector3(at.x, at.y, radius))
	for micro_poi: Dictionary in ContinentBiomeWildlife.BIOME_MICRO_POIS:
		var poi_pos: Vector2 = micro_poi["pos"] as Vector2
		var poi_radius: float = 120.0
		if poi_pos.distance_to(center) < poi_radius + ContinentTerrain.CHUNK:
			_sites.append(Vector3(poi_pos.x, poi_pos.y, poi_radius))


## Menumbuhkan beberapa baris; benar saat petak selesai.
func grow(rows: int) -> bool:
	var last: int = mini(SLOTS, _row + rows)
	while _row < last:
		if grow_step():
			return true
	return _row >= SLOTS


## Satu slot atau satu penghias jalan, dengan urutan hash/letak yang tetap.
func grow_step() -> bool:
	if _row >= SLOTS:
		return true
	if _column < SLOTS:
		_grow_slot(_key * SLOTS + Vector2i(_column, _row))
	else:
		var index: int = _column - SLOTS
		_decorate_road(_key * SIDE + Vector2i(index % SIDE, _row * STEP / TILE + index / SIDE))
	_column += 1
	if _column >= SLOTS + SIDE * (STEP / TILE):
		_column = 0
		_row += 1
	if _row == SLOTS:
		_finish()
		return true
	return false


func _finish() -> void:
	if _carpet != null and _carpet.items.size() > 1:
		_carpet.items.sort_custom(func(a: Array, b: Array) -> bool:
			return (a[0] as Texture2D).get_rid().get_id() < (b[0] as Texture2D).get_rid().get_id()
		)
		_carpet.queue_redraw()
	_body.collision_layer = 1


static func rnd(x: int, y: int, k: int) -> float:
	var h: int = (x * 374761393 + y * 668265263 + k * 2147483647) & MASK
	h = ((h ^ (h >> 13)) * 1274126177) & MASK
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


static func noise(point: Vector2, scale: float, k: int) -> float:
	var at: Vector2 = point / scale
	var i: int = floori(at.x)
	var j: int = floori(at.y)
	var f: float = at.x - i
	var g: float = at.y - j
	f = f * f * (3.0 - 2.0 * f)
	g = g * g * (3.0 - 2.0 * g)
	return lerpf(lerpf(rnd(i, j, k), rnd(i + 1, j, k), f), lerpf(rnd(i, j + 1, k), rnd(i + 1, j + 1, k), f), g)


## Bintik rumput di lantai (atlas lumina_tileset.png lama); (-1, -1) berarti petak dibiarkan polos.
static func fleck_at(tile: Vector2i) -> Vector2i:
	var chance: float = rnd(tile.x, tile.y, 2)
	if chance >= 0.28:
		return Vector2i(-1, -1)
	var meadow: float = noise(Vector2(tile * TILE), 150.0, 1)
	if chance >= (0.05 + 0.30 * maxf(0.0, meadow - 0.45)) * 1.3:
		return Vector2i(-1, -1)
	var r: float = rnd(tile.x, tile.y, 3)
	return Vector2i(int(5.0 + r * 4.0) % 9 if meadow < 0.62 else int(r * 9.0) % 9, 7)


## Kepadatan overlay bintik dekorasi per bioma darat (indeks 0..7 sesuai ContinentGeography.LAND_BIOME_ORDER).
const BIOME_FLECK_DENSITY: Array[float] = [
	0.22, # 0: grassland
	0.42, # 1: flower_meadow (padang bunga liar meriah)
	0.24, # 2: woodland (lumut, pakis mini, ranting, jamur kayu)
	0.40, # 3: autumn_woods (daun gugur maple/birch alami)
	0.26, # 4: pine_highlands (kerikil granit & jarum pinus)
	0.32, # 5: golden_steppe (helai angin sabana & bunga emas)
	0.28, # 6: river_valley (semanggi subur & kerikil sungai)
	0.26, # 7: wetland (genangan mikro, lumut basah, alang-alang)
]


## Bintik dekorasi lantai khusus bioma pada atlas continent_biome_grass.png (kolom 4..11, baris biome_idx).
static func biome_fleck_at(tile: Vector2i, biome_idx: int) -> Vector2i:
	var b_idx: int = clampi(biome_idx, 0, BIOME_FLECK_DENSITY.size() - 1)
	var base_density: float = BIOME_FLECK_DENSITY[b_idx]
	var chance: float = rnd(tile.x, tile.y, 2)
	if chance >= base_density * 1.45:
		return Vector2i(-1, -1)
	var cluster: float = noise(Vector2(tile * TILE), 150.0, 1)
	var threshold: float = base_density * (0.55 + 0.90 * cluster)
	if chance >= threshold:
		return Vector2i(-1, -1)
	var r: float = rnd(tile.x, tile.y, 3)
	return Vector2i(4 + int(r * 8.0) % 8, b_idx)


## Kepadatan overlay serpih jalan tanah per bioma (daun gugur, kerikil granit, kelopak, batu sungai, genangan).
const BIOME_ROAD_FLECK_DENSITY: Array[float] = [
	0.14, # 0: grassland
	0.20, # 1: flower_meadow
	0.18, # 2: woodland
	0.28, # 3: autumn_woods (daun gugur di permukaan jalan)
	0.24, # 4: pine_highlands (kerikil granit & jarum pinus)
	0.18, # 5: golden_steppe
	0.22, # 6: river_valley (kerikil sungai licin)
	0.22, # 7: wetland (genangan mikro & lumut tepi)
]


## Serpih dekorasi permukaan jalan khusus bioma pada continent_biome_roads.png (kolom 4..7, baris biome_idx).
static func biome_road_fleck_at(tile: Vector2i, biome_idx: int) -> Vector2i:
	var b_idx: int = clampi(biome_idx, 0, BIOME_ROAD_FLECK_DENSITY.size() - 1)
	var base_density: float = BIOME_ROAD_FLECK_DENSITY[b_idx]
	var chance: float = rnd(tile.x, tile.y, 43)
	if chance >= base_density:
		return Vector2i(-1, -1)
	var r: float = rnd(tile.x, tile.y, 47)
	return Vector2i(4 + int(r * 4.0) % 4, b_idx)


func _kind(tile: Vector2i) -> int:
	if _kinds.has(tile):
		return int(_kinds[tile])
	var cell: Vector2i = tile - _key * SIDE
	var kind: int = CLEAR
	if WorldLayout.region_at(Vector2(tile * TILE) + Vector2(8, 8)) != &"":
		kind = REGION
	else:
		var inside: bool = Rect2i(0, 0, SIDE, SIDE).has_point(cell)
		var atlas: Vector2i = _ground.get_cell_atlas_coords(cell) if inside else _terrain._atlas_for(tile)
		if inside and _ground.get_cell_source_id(cell) != 0:
			kind = ROAD
		elif atlas.x >= 12:
			kind = WATER
		elif atlas.y == 0 and atlas.x >= 8:
			kind = SAND
		elif atlas.y == 0 and atlas.x >= 4:
			kind = ROAD
	_kinds[tile] = kind
	return kind


func _near(tile: Vector2i, reach: int, only: int = -1) -> bool:
	for y: int in range(-reach, reach + 1):
		for x: int in range(-reach, reach + 1):
			var kind: int = _kind(tile + Vector2i(x, y))
			if kind != CLEAR and (only < 0 or kind == only):
				return true
	return false


## Tajuk setinggi tujuh petak tidak boleh menutupi jalan di belakang pohon.
func _covers_road(tile: Vector2i) -> bool:
	for y: int in range(0, 8):
		for x: int in range(-1, 2):
			if _kind(tile + Vector2i(x, -y)) == ROAD:
				return true
	return false


func _near_site(point: Vector2, factor: float = 1.0) -> bool:
	for site: Vector3 in _sites:
		if point.distance_to(Vector2(site.x, site.y)) < site.z * factor:
			return true
	return false


func _grow_slot(slot: Vector2i) -> void:
	var x: int = slot.x
	var y: int = slot.y
	var point: Vector2 = Vector2(x * STEP + rnd(x, y, 4) * 26.0, y * STEP + rnd(x, y, 5) * 26.0)
	var tile: Vector2i = Vector2i((point / TILE).floor())
	var cell_kind: int = _kind(tile)
	if cell_kind == SAND:
		_grow_beach(slot, point, tile)
		return
	if cell_kind != CLEAR or _near(tile, 1) or _near_site(point, 0.5):
		return
	var biome: StringName = ContinentGeography.land_biome_at(point)
	var flora_key: StringName = _chunk_regional_set if (_chunk_regional_set != &"" and biome == &"grassland") else biome
	var flora: Dictionary = SETS.get(flora_key, SETS[&"grassland"]) as Dictionary
	var open: bool = _near_site(point)
	var grove: float = noise(point, 310.0, 7) * 0.75 + noise(point, 120.0, 8) * 0.25
	var limit: float = float(flora["grove"])
	var r: float = rnd(x, y, 10)
	var flip: bool = rnd(x, y, 11) < 0.5
	var sand_reach: int = 5 if _near_bay_coast else 4
	var rock_chance: float = float(flora.get("rock_chance", 0.06))
	if not open and (x + y) % 2 == 0 and grove > limit and r < 0.62 and not _near(tile, 2) and not _covers_road(tile):
		if _near(tile, sand_reach, SAND):
			_add_tree(COCONUT_TREE, point, flip)
		else:
			var trees: Array = flora["trees"] as Array
			var tree_asset: String = str(flora["young"]) if rnd(x, y, 12) < 0.2 else str(trees[int(rnd(x, y, 13) * float(trees.size())) % trees.size()])
			_add_tree(tree_asset, point, flip)
	elif not open and absf(grove - limit) < 0.075 and r < 0.24:
		_add_sprite(_pick(flora["bushes"] as Array, rnd(x, y, 14)), point, flip, "bush")
	elif not open and grove > limit - 0.08 and r > float(flora["litter_at"]):
		_add_carpet(str(flora["litter"]), point, flip)
	elif not open and r < rock_chance and (r < rock_chance * 0.32 or ContinentGeography.relief_at(point) != "" or biome == &"pine_highlands") and not _near(tile, 2):
		var rock: String = _pick(flora["rocks"] as Array, rnd(x, y, 15))
		_add_sprite(rock, point, flip)
		if rock in SOLID_ROCKS:
			_add_solid(point + Vector2(0, -6), 9.0)
	else:
		_grow_grass(flora, point, tile, r, rnd(x, y, 16), rnd(x, y, 17), flip)


func _grow_beach(slot: Vector2i, point: Vector2, tile: Vector2i) -> void:
	var x: int = slot.x
	var y: int = slot.y
	if _near_site(point, 0.5) or _near(tile, 1, ROAD) or _near(tile, 1, REGION):
		return
	var r: float = rnd(x, y, 10)
	var q: float = rnd(x, y, 16)
	var flip: bool = rnd(x, y, 11) < 0.5
	var dry_sand: bool = not _near(tile, 2, WATER)
	var palm_chance: float = 0.34 if _near_bay_coast else 0.28
	var dune_chance: float = 0.62 if _near_bay_coast else 0.56
	if dry_sand and (x + y) % 2 == 0 and r < palm_chance and not _near(tile, 2, ROAD) and not _near(tile, 2, REGION) and not _covers_road(tile):
		_add_tree(COCONUT_TREE, point, flip)
	elif dry_sand and r < 0.36 and not _near(tile, 2, ROAD):
		var rock: String = _pick(BEACH_ROCKS, q)
		_add_sprite(rock, point, flip)
		if rock in SOLID_ROCKS:
			_add_solid(point + Vector2(0, -6), 9.0)
	elif dry_sand and _near(tile, 3, CLEAR) and r < dune_chance:
		var dune: String = _pick(BEACH_DUNE_GRASS, q)
		if dune == "reed_plume_gold_b":
			_add_sprite(dune, point, flip, "reed")
		elif dune == "bush_dry_scrub":
			_add_sprite(dune, point, flip, "bush")
		else:
			_add_carpet(dune, point, flip)
	elif r > (0.74 if _near_bay_coast else 0.78):
		_add_carpet(BEACH_CARPETS[0] if q < 0.72 else BEACH_CARPETS[1], point, flip)


func _grow_grass(flora: Dictionary, point: Vector2, tile: Vector2i, r: float, q: float, v: float, flip: bool) -> void:
	var patch: float = noise(point, 130.0, 9)
	var flower_q: float = float(flora.get("flower_q", 0.28))
	var reed_patch: float = float(flora.get("reed_patch", 0.72))
	if patch > 0.54 and r < 0.56:
		var chosen: String = _pick(flora["flowers"] as Array, v) if q < flower_q else _pick(flora["mids"] as Array, v) if q < maxf(flower_q + 0.22, 0.54) else str(flora["thick"]) if q < maxf(flower_q + 0.30, 0.64) else _pick(flora["tufts"] as Array, v)
		_add_carpet(chosen, point, flip)
	elif patch > reed_patch and r > 0.74:
		_add_sprite(_pick(flora["reeds"] as Array, v), point, flip, "reed")
	elif r < 0.38 and _near(tile, 2, WATER):
		var shore_item: String = _pick(flora["shores"] as Array, v)
		_add_sprite(shore_item, point, flip, "" if shore_item.begins_with("rock_") else "reed")
	elif r < 0.09:
		_add_carpet(_pick(flora["tufts"] as Array, v), point, flip)


## Papan penunjuk, pagar rusak, batu, dan kayu sesekali di sisi utara jalan.
func _decorate_road(tile: Vector2i) -> void:
	var r: float = rnd(tile.x, tile.y, 21)
	if r > 0.03 or _kind(tile) != ROAD or _kind(tile + Vector2i.UP) != CLEAR:
		return
	for back: int in range(1, 6):
		if rnd(tile.x - back, tile.y, 21) <= 0.03:
			return
	var point: Vector2 = Vector2(tile * TILE) + Vector2(8, -6)
	if _near(tile, 1, WATER) or _near(tile, 2, REGION) or _near_site(point):
		return
	var pick: float = rnd(tile.x, tile.y, 22)
	_place(ROADSIDE[0 if pick < 0.2 else 1 if pick < 0.5 else 2 if pick < 0.75 else 3], point)


func _pick(names: Array, r: float) -> String:
	return str(names[int(r * float(names.size())) % names.size()])


## Semua gambar dimuat saat dunia dibuka, bukan saat pemain berjalan memasuki bioma baru.
static func warm_textures() -> void:
	_texture(COCONUT_TREE)
	for asset: String in BEACH_CARPETS + BEACH_DUNE_GRASS + BEACH_ROCKS:
		_texture(asset)
	for flora: Dictionary in SETS.values():
		for value: Variant in flora.values():
			if value is String:
				_texture(value as String)
			elif value is Array:
				for asset_v: Variant in value as Array:
					_texture(str(asset_v))


static func _texture(asset: String) -> Texture2D:
	if not _textures.has(asset):
		var path: String = NATURE + asset + ".png"
		var tex: Texture2D = ResourceLoader.load(path) as Texture2D if ResourceLoader.exists(path) else null
		if tex == null:
			push_warning("ContinentFlora: tekstur tidak ditemukan '%s'" % path)
		_textures[asset] = tex
	return _textures[asset] as Texture2D


func _place(texture: Texture2D, point: Vector2, frames: int = 1) -> Sprite2D:
	if texture == null:
		return null
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = texture
	sprite.hframes = frames
	sprite.position = (point - _origin).round()
	sprite.offset.y = -float(texture.get_height()) * 0.5
	node.add_child(sprite)
	return sprite


func _add_sprite(asset: String, point: Vector2, flip: bool, sway: String = "") -> void:
	var sprite: Sprite2D = _place(_texture(asset), point)
	if sprite == null:
		return
	sprite.flip_h = flip
	if not sway.is_empty():
		_sway_sprites.append(sprite)
		_sway_kinds.append(sway)
		if _high_quality():
			sprite.material = NatureProp._get_shared_mat(sway)
	var rustle_kind: StringName = FoliageRustleSystem.classify_asset_kind(asset)
	if rustle_kind != &"":
		FoliageRustleSystem.register_global(node.get_instance_id(), point, rustle_kind, sprite)


func _on_visual_quality_changed(high: bool) -> void:
	if node == null or not is_instance_valid(node):
		_disconnect_events()
		return
	var count: int = mini(_sway_sprites.size(), _sway_kinds.size())
	for i: int in count:
		var spr: Sprite2D = _sway_sprites[i]
		if spr != null and is_instance_valid(spr):
			spr.material = NatureProp._get_shared_mat(_sway_kinds[i]) if high else null
	sync_sun_shadow_uniforms(-1.0, -1.0, true)


func _on_time_of_day_changed(hour: float) -> void:
	if node == null or not is_instance_valid(node):
		_disconnect_events()
		return
	sync_sun_shadow_uniforms(hour)


func _on_weather_changed(_mode: StringName) -> void:
	if node == null or not is_instance_valid(node):
		_disconnect_events()
		return
	sync_sun_shadow_uniforms(-1.0, -1.0, true)


func _disconnect_events() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_visual_quality_changed)
		if EventsBus.ref.has_signal(&"time_of_day_changed") and EventsBus.ref.time_of_day_changed.is_connected(_on_time_of_day_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_of_day_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)


func _on_node_tree_exiting() -> void:
	_disconnect_events()
	if node != null and is_instance_valid(node):
		FoliageRustleSystem.unregister_global(node.get_instance_id())
		if node.has_meta(&"_flora_ref"):
			node.remove_meta(&"_flora_ref")
	_sway_sprites.clear()
	_sway_kinds.clear()
	_terrain = null
	_ground = null
	_body = null
	_carpet = null
	_shadows = null
	node = null


static func tree_scale_for(asset: String) -> float:
	if asset == COCONUT_TREE:
		return 1.65
	if asset.contains("_young_"):
		return 1.25
	if asset.begins_with("tree_savanna_"):
		return 1.38
	if asset.begins_with("tree_willow_"):
		return 1.42
	if asset.begins_with("tree_pine_"):
		return 1.48
	return 1.45


static func tree_bottom_pad_for(asset: String) -> float:
	if asset.ends_with("_sheet"):
		return 2.0
	return 0.0


static func tree_canopy_radius_for(asset: String) -> float:
	if asset == COCONUT_TREE:
		return 50.0
	if asset.contains("_young_"):
		return 33.0
	if asset.begins_with("tree_savanna_"):
		return 53.0
	if asset.begins_with("tree_willow_"):
		return 50.0
	if asset.begins_with("tree_pine_"):
		return 42.0
	return 43.0


static func tree_canopy_offset_for(asset: String) -> Vector2:
	if asset == COCONUT_TREE:
		return Vector2(0.0, -38.0)
	if asset.contains("_young_"):
		return Vector2(0.0, -18.0)
	if asset.begins_with("tree_savanna_") or asset.begins_with("tree_willow_"):
		return Vector2(0.0, -27.0)
	return Vector2(0.0, -28.0)


func _add_tree(asset: String, point: Vector2, flip: bool) -> void:
	var tex: Texture2D = _texture(asset)
	if tex == null:
		return
	if _tree_material == null:
		_tree_material = ShaderMaterial.new()
		_tree_material.shader = TREE_SHADER
	var sc: float = tree_scale_for(asset)
	var sprite: Sprite2D = _place(tex, point, TREE_FRAMES)
	if sprite == null:
		return
	sprite.offset.y = -float(tex.get_height()) * 0.5 + tree_bottom_pad_for(asset)
	sprite.flip_h = flip
	sprite.scale = Vector2(sc, sc)
	sprite.add_to_group(&"rain_canopy_tree")
	sprite.set_meta(&"canopy_radius", tree_canopy_radius_for(asset))
	sprite.set_meta(&"canopy_offset", tree_canopy_offset_for(asset))
	_tree_material.set_shader_parameter(&"fps", 4.5 if _high_quality() else 0.0)
	sprite.material = _tree_material
	if _shadow_material == null:
		_shadow_material = ShaderMaterial.new()
		_shadow_material.shader = TREE_SHADER
		_shadow_material.set_shader_parameter(&"shadow_pass", true)
		_last_shadow_sig = -1
		sync_sun_shadow_uniforms(-1.0, -1.0, true)
	var shadow: Sprite2D = Sprite2D.new()
	shadow.texture = sprite.texture
	shadow.hframes = TREE_FRAMES
	shadow.position = sprite.position
	shadow.offset = sprite.offset
	shadow.flip_h = sprite.flip_h
	shadow.set_meta(&"base_scale", sc)
	shadow.material = _shadow_material
	_shadows.add_shadow(shadow)
	_add_solid(point + Vector2(0, -4), 5.0)


## Sama dengan bayangan SproutTree pada wilayah detail, melembut saat hujan/mendung.
static func shadow_profile(hour_override: float = -1.0, rain_override: float = -1.0) -> Vector3:
	var hour: float = hour_override if hour_override >= 0.0 else (GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0)
	var rain_w: float = rain_override
	if rain_w < 0.0:
		if WeatherOverlay.ref != null:
			rain_w = clampf(WeatherOverlay.ref.get_rain_intensity(), 0.0, 1.0)
			if WeatherOverlay.ref.weather_mode == &"rain":
				rain_w = maxf(rain_w, 0.35)
		else:
			rain_w = 0.0
	var skew_v: float = 0.0
	var scale_y: float = 0.24
	var alpha: float = 0.06
	if hour >= 5.5 and hour <= 18.5:
		var sun: float = clampf((hour - 6.0) / 12.0, 0.0, 1.0)
		skew_v = lerpf(-0.95, 0.95, sun)
		scale_y = lerpf(0.28, 0.56, absf(sun - 0.5) * 2.0)
		alpha = 0.08 + 0.24 * sin(sun * PI)
	if rain_w > 0.01:
		alpha = maxf(0.04, alpha * lerpf(1.0, 0.38, clampf(rain_w, 0.0, 1.0)))
	return Vector3(skew_v, scale_y, alpha)


static func sync_sun_shadow_uniforms(hour_override: float = -1.0, rain_override: float = -1.0, force: bool = false) -> void:
	var high: bool = _high_quality()
	var fps: float = 4.5 if high else 0.0
	var profile: Vector3 = shadow_profile(hour_override, rain_override)
	var sig: int = (
		(int(roundf(profile.x * 100.0)) & 0x3FF)
		| ((int(roundf(profile.y * 100.0)) & 0xFF) << 10)
		| ((int(roundf(profile.z * 200.0)) & 0xFF) << 18)
		| ((1 if high else 0) << 26)
	)
	if not force and sig == _last_shadow_sig and _shadow_material != null:
		return
	_last_shadow_sig = sig
	if _shadow_material != null:
		_shadow_material.set_shader_parameter(&"sun_skew", profile.x)
		_shadow_material.set_shader_parameter(&"sun_scale_y", profile.y)
		_shadow_material.set_shader_parameter(&"sun_shadow_alpha", profile.z)
		_shadow_material.set_shader_parameter(&"shadow_alpha", profile.z)
		_shadow_material.set_shader_parameter(&"fps", fps)
	if _tree_material != null and _tree_material.get_shader_parameter(&"fps") != fps:
		_tree_material.set_shader_parameter(&"fps", fps)


static func sync_shadow_material(alpha: float = -1.0) -> void:
	sync_sun_shadow_uniforms(-1.0, -1.0, true)
	if alpha >= 0.0 and _shadow_material != null:
		_shadow_material.set_shader_parameter(&"sun_shadow_alpha", alpha)
		_shadow_material.set_shader_parameter(&"shadow_alpha", alpha)


func _add_carpet(asset: String, point: Vector2, flip: bool) -> void:
	var texture: Texture2D = _texture(asset)
	if texture == null:
		return
	var size: Vector2 = texture.get_size()
	var corner: Vector2 = (point - _origin - Vector2(size.x * 0.5, size.y)).round()
	_carpet.items.append([texture, Rect2(corner, Vector2(-size.x if flip else size.x, size.y))])
	var rustle_kind: StringName = FoliageRustleSystem.classify_asset_kind(asset)
	if rustle_kind != &"":
		FoliageRustleSystem.register_global(node.get_instance_id(), point, rustle_kind, null, _carpet)


func _add_solid(point: Vector2, radius: float) -> void:
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = radius
	var solid: int = _body.create_shape_owner(node)
	_body.shape_owner_set_transform(solid, Transform2D(0.0, point - _origin))
	_body.shape_owner_add_shape(solid, circle)


static func _high_quality() -> bool:
	return GameStateStore.ref == null or GameStateStore.ref.visual_quality_high

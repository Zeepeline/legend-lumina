class_name MinimapHud
extends PanelContainer
## Minimap sudut kanan-atas lingkaran batu gading (56x68 px, ring 56x56 + label wilayah 11 px):
## Merasterisasi peta terrain nyata (jalan, sungai, danau, jembatan, paving kota, labirin Gua Batu),
## menampilkan panah pemain berbingkai kontras, bos (wajik emas-merah), musuh dekat, NPC kunci,
## portal/pintu, peti belum dibuka (filter otomatis saat dibuka), pin peta kustom, wayfinder misi,
## serta mendukung ketuk/klik untuk membuka Peta Benua dan toggle [N] / Menu Jeda.

const MAP_W: int = 56
const MAP_H: int = 56
const TOTAL_W: int = 56
const TOTAL_H: int = 68
const LABEL_H: int = 11
const DEFAULT_TOP_Y: float = 6.0
const RIGHT_MARGIN: float = 8.0
const REFRESH_INTERVAL: float = 0.14
const TERRAIN_CACHE: Script = preload("res://ui/map_terrain_cache.gd")
const RING_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_minimap_ring.png")

const COL_OUTLINE: Color = Color(0.137, 0.110, 0.102, 0.96)
const COL_LABEL_OUTLINE: Color = Color(0.114, 0.082, 0.098, 1.0)
const COL_LABEL_TEXT: Color = Color(0.969, 0.933, 0.847, 1.0)
const COL_BORDER_GOLD: Color = Color(0.925, 0.855, 0.710, 0.88)
const COL_BRIDGE_WOOD: Color = Color(0.82, 0.58, 0.34, 1.0)
const COL_BRIDGE_EDGE: Color = Color(0.36, 0.22, 0.14, 1.0)

const FLOURISH_TEX: Texture2D = preload("res://assets/art/ui/grimoire_flourish.png")
const MAX_GROUND_TEX_CACHE: int = 24
const MAX_NPC_BADGE_CACHE: int = 128
const ENEMY_RADAR_RANGE_SQ: float = 360.0 * 360.0
const NPC_AMBIENT_RADAR_RANGE_SQ: float = 720.0 * 720.0
const FLEET_RADAR_RANGE_SQ: float = 1150.0 * 1150.0
const ALERT_RADAR_RANGE_SQ: float = 950.0 * 950.0
const MINIMAP_DISC_RADIUS: float = 23.5
const MINIMAP_DISC_RADIUS_SQ: float = MINIMAP_DISC_RADIUS * MINIMAP_DISC_RADIUS
const MINIMAP_CORNER_PROX_SQ: float = 280.0 * 280.0
const ALERT_RING_DEDUP_RAD: float = 0.22
const ALERT_WAYFINDER_SEP_RAD: float = 0.25
const ALERT_WAYFINDER_SHIFT_RAD: float = 0.28
const RADAR_KIND_CART: int = 1
const RADAR_KIND_BOAT: int = 2
const RADAR_KIND_PEDDLER: int = 3
const RADAR_KIND_ALERT: int = 4

const COL_RADAR_CART_FILL: Color = Color(0.98, 0.68, 0.18, 1.0)
const COL_RADAR_CART_CORE: Color = Color(1.0, 0.94, 0.68, 1.0)
const COL_RADAR_BOAT_FILL: Color = Color(0.30, 0.84, 0.96, 1.0)
const COL_RADAR_BOAT_CORE: Color = Color(0.88, 0.99, 1.0, 1.0)
const COL_RADAR_PEDDLER_FILL: Color = Color(0.32, 0.92, 0.68, 1.0)
const COL_RADAR_PEDDLER_CORE: Color = Color(1.0, 0.92, 0.42, 1.0)
const COL_RADAR_ALERT_RED: Color = Color(0.98, 0.20, 0.18, 1.0)
const COL_RADAR_ALERT_GOLD: Color = Color(1.0, 0.84, 0.22, 1.0)
const COL_RADAR_ALERT_CORE: Color = Color(1.0, 0.97, 0.86, 1.0)

static var _ground_tex_img_cache: Dictionary = {}
static var _npc_role_badge_cache: Dictionary = {}

const SHORT_REGION_NAMES: Dictionary = {
	&"kpasar": "Pasar Kota",
	&"kakademi": "Akademi",
	&"kpermukiman": "Permukiman",
	&"kbawah": "Kota Bawah",
	&"kgate": "Gerbang Kota",
	&"ibu_kota": "Ibu Kota",
	&"desa_pertanian": "Desa Tani",
	&"desa_rempah": "Desa Rempah",
	&"desa_ternak": "Desa Ternak",
	&"desa_pesisir": "Desa Pesisir",
	&"river": "Sungai Senja",
	&"road": "Jalan Raya",
	&"training_glade": "Arena Latih",
}


static func short_title_for(rid: StringName, fallback: String) -> String:
	if SHORT_REGION_NAMES.has(rid):
		return str(SHORT_REGION_NAMES[rid])
	return fallback

var _title_lbl: Label = null
var _canvas: Control = null
var _accum: float = 0.0
var _pulse_t: float = 0.0
var _cur_rid: StringName = &""
var _cached_static_rid: StringName = &""
var _cached_static_rect: Rect2i = Rect2i()
var _cached_chunk_id: int = 0
var _cached_world_revision: int = -1
var _cur_rect: Rect2i = Rect2i()
var _cur_terrain_tex: ImageTexture = null
var _cached_src_tex: Texture2D = null
var _player_local: Vector2 = Vector2.ZERO
var _player_facing: Vector2 = Vector2.DOWN
var _npc_pts: Array[Dictionary] = []
var _portal_pts: Array[Vector2] = []
var _enemy_pts: Array[Dictionary] = []
var _poi_pts: Array[Dictionary] = []
var _pin_local: Vector2 = Vector2(-9999.0, -9999.0)
var _wayfinder_dir: Vector2 = Vector2.ZERO
var _radar_pts: PackedVector2Array = PackedVector2Array()
var _radar_kinds: PackedInt32Array = PackedInt32Array()
var _alert_ring_dirs: PackedVector2Array = PackedVector2Array()
var _has_active_alert_blip: bool = false


static func clear_terrain_cache() -> void:
	_ground_tex_img_cache.clear()
	_npc_role_badge_cache.clear()
	TERRAIN_CACHE.clear()


static func _get_cached_texture_image(tex: Texture2D) -> Image:
	if tex == null:
		return null
	var cache_key: Variant = tex.resource_path
	if String(cache_key).is_empty():
		var rid_id: int = tex.get_rid().get_id()
		cache_key = "%d:%d" % [rid_id, tex.get_instance_id()]
	if _ground_tex_img_cache.has(cache_key):
		var cached_img: Image = _ground_tex_img_cache[cache_key] as Image
		if cached_img != null and not cached_img.is_empty():
			return cached_img
		_ground_tex_img_cache.erase(cache_key)
	var img: Image = tex.get_image()
	if img != null and not img.is_empty():
		if _ground_tex_img_cache.size() >= MAX_GROUND_TEX_CACHE:
			var oldest_key: Variant = _ground_tex_img_cache.keys()[0]
			_ground_tex_img_cache.erase(oldest_key)
		_ground_tex_img_cache[cache_key] = img
	return img


static func _surface_carto_color(surf: StringName, rid: StringName) -> Color:
	match surf:
		&"water":
			if rid == &"swamp":
				return Color(0.18, 0.36, 0.44, 1.0)
			if rid == &"snow":
				return Color(0.28, 0.56, 0.72, 1.0)
			return Color(0.24, 0.58, 0.74, 1.0)
		&"dirt":
			return Color(0.76, 0.62, 0.42, 1.0)
		&"sand":
			return Color(0.84, 0.74, 0.50, 1.0)
		&"stone":
			if rid == &"cave":
				return Color(0.42, 0.38, 0.40, 1.0)
			return Color(0.68, 0.65, 0.60, 1.0)
		&"snow":
			return Color(0.76, 0.85, 0.94, 1.0)
		&"swamp":
			return Color(0.26, 0.38, 0.30, 1.0)
		_:
			# grass
			if rid == &"deepwood":
				return Color(0.20, 0.38, 0.26, 1.0)
			if rid == &"forest":
				return Color(0.26, 0.46, 0.28, 1.0)
			return Color(0.36, 0.58, 0.32, 1.0)


## Merasterisasi peta terrain nyata 68x48 piksel dari chunk aktif (GroundTerrain / GroundSprite / TileMap lama + Jembatan).
static func build_terrain_image(chunk_node: Node, region_rect: Rect2i, rid: StringName, resolution: Vector2i = Vector2i(MAP_W, MAP_H), local_origin: Vector2 = Vector2.ZERO) -> Image:
	var width: int = resolution.x
	var height: int = resolution.y
	var img: Image = Image.create(width, height, false, Image.FORMAT_RGBA8)
	var reg: Dictionary = WorldLayout.get_region(rid)
	var fallback_col: Color = Color(0.24, 0.22, 0.26, 1.0) if rid == &"cave" else (reg.get("color", Color("#4e7a3a")) as Color).darkened(0.32)
	fallback_col.a = 1.0
	img.fill(fallback_col)

	var rw: float = maxf(16.0, float(region_rect.size.x))
	var rh: float = maxf(16.0, float(region_rect.size.y))
	if chunk_node == null:
		return img

	var gter: TileMapLayer = chunk_node.get_node_or_null("GroundTerrain") as TileMapLayer
	var farm_tml: TileMapLayer = chunk_node.get_node_or_null("FarmSoil") as TileMapLayer
	if farm_tml == null:
		farm_tml = chunk_node.get_node_or_null("GroundFarm") as TileMapLayer
	var gspr: Sprite2D = chunk_node.get_node_or_null("GroundSprite") as Sprite2D
	var gspr_img: Image = null
	var gspr_rect: Rect2 = Rect2()
	if gspr != null and gspr.visible and gspr.texture != null and (gter == null or gspr.z_index > gter.z_index):
		gter = null
		gspr_img = _get_cached_texture_image(gspr.texture)
		if gspr_img != null and not gspr_img.is_empty():
			var bsz: Vector2 = gspr.texture.get_size() * gspr.scale
			var bpos: Vector2 = gspr.position - (bsz * 0.5 if gspr.centered else Vector2.ZERO)
			gspr_rect = Rect2(bpos, bsz)

	var g_water: TileMapLayer = chunk_node.get_node_or_null("GroundWater") as TileMapLayer
	var g_sand: TileMapLayer = chunk_node.get_node_or_null("GroundSand") as TileMapLayer
	var g_grass: TileMapLayer = chunk_node.get_node_or_null("GroundGrass") as TileMapLayer
	var g_dirt: TileMapLayer = chunk_node.get_node_or_null("GroundDirt") as TileMapLayer
	var paths: TileMapLayer = chunk_node.get_node_or_null("GroundPaths") as TileMapLayer
	var paving: TileMapLayer = chunk_node.get_node_or_null("GroundPaving") as TileMapLayer
	var cell_colors: Dictionary = {}

	for py: int in height:
		var wy: float = local_origin.y + (float(py) + 0.5) / float(height) * rh
		var cy: int = floori(wy / 16.0)
		for px: int in width:
			var wx: float = local_origin.x + (float(px) + 0.5) / float(width) * rw
			var cx: int = floori(wx / 16.0)
			var cell: Vector2i = Vector2i(cx, cy)
			if gspr_img == null and cell_colors.has(cell):
				img.set_pixel(px, py, cell_colors[cell] as Color)
				continue
			var col: Color = fallback_col

			if gter != null and gter.get_cell_source_id(cell) != -1:
				var ac: Vector2i = gter.get_cell_atlas_coords(cell)
				var surf: StringName = Player.classify_terrain_atlas(ac)
				if rid == &"kakademi" and not (ac.y == 0 and ac.x < 4):
					surf = &"stone"
				if farm_tml != null and farm_tml.get_cell_source_id(cell) != -1:
					col = Color(0.54, 0.38, 0.24, 1.0)
				else:
					col = _surface_carto_color(surf, rid)
			elif gspr_img != null and gspr_rect.size.x > 0.0 and gspr_rect.size.y > 0.0:
				var u: float = clampf((wx - gspr_rect.position.x) / gspr_rect.size.x, 0.0, 0.999)
				var v: float = clampf((wy - gspr_rect.position.y) / gspr_rect.size.y, 0.0, 0.999)
				var sx: int = clampi(int(u * float(gspr_img.get_width())), 0, gspr_img.get_width() - 1)
				var sy: int = clampi(int(v * float(gspr_img.get_height())), 0, gspr_img.get_height() - 1)
				var sc: Color = gspr_img.get_pixel(sx, sy)
				if sc.a > 0.15:
					if rid == &"cave":
						# Gua Batu: bedakan tegas dinding batu ungu-kelabu vs lorong tanah-batu hangat
						var is_floor: bool = (sc.r - sc.g) > 0.04 or (sc.r > 0.44 and sc.b > 0.30)
						col = Color(0.60, 0.52, 0.46, 1.0) if is_floor else Color(0.22, 0.20, 0.26, 1.0)
					else:
						col = Color(sc.r * 0.92, sc.g * 0.92, sc.b * 0.92, 1.0)
				if g_water != null and g_water.get_cell_source_id(cell) != -1:
					col = _surface_carto_color(&"water", rid)
			else:
				if g_water != null and g_water.get_cell_source_id(cell) != -1:
					col = _surface_carto_color(&"water", rid)
				elif g_sand != null and g_sand.get_cell_source_id(cell) != -1:
					col = _surface_carto_color(&"sand", rid)
				elif g_grass != null and g_grass.get_cell_source_id(cell) != -1:
					col = _surface_carto_color(&"grass", rid)
				elif g_dirt != null and g_dirt.get_cell_source_id(cell) != -1:
					col = _surface_carto_color(&"dirt", rid)

			# Cermin urutan gambar: jalan/farm berada di atas tanah dasar.
			if g_water != null and g_water.visible and g_water.get_cell_source_id(cell) != -1 and (gspr_img == null or gspr == null or g_water.z_index >= gspr.z_index):
				col = _surface_carto_color(&"water", rid)
			if paths != null and paths.visible and paths.get_cell_source_id(cell) != -1:
				var surface: StringName = &"stone" if gter != null and paths.tile_set != gter.tile_set else Player.classify_terrain_atlas(paths.get_cell_atlas_coords(cell))
				col = _surface_carto_color(surface, rid)
			if farm_tml != null and farm_tml.visible and farm_tml.get_cell_source_id(cell) != -1:
				col = Color(0.54, 0.38, 0.24, 1.0)
			if paving != null and paving.visible and paving.get_cell_source_id(paving.local_to_map(Vector2(wx, wy) - paving.position)) != -1:
				col = _surface_carto_color(&"stone", rid)
			img.set_pixel(px, py, col)
			if gspr_img == null:
				cell_colors[cell] = col

	# Khusus Gua Batu: pertegas dinding kolisi Borders/Wall_* agar labirin gua langsung terbaca tajam
	if rid == &"cave":
		var borders: Node = chunk_node.get_node_or_null("Borders")
		if borders != null:
			var wall_col: Color = Color(0.15, 0.12, 0.17, 1.0)
			for ch_w: Node in borders.get_children():
				var cs: CollisionShape2D = ch_w as CollisionShape2D
				if cs == null or cs.disabled or cs.shape == null:
					continue
				var sr: Rect2 = cs.shape.get_rect()
				var wr: Rect2 = Rect2(cs.position + sr.position, sr.size)
				var x0: int = clampi(floori(wr.position.x / rw * float(width)), 0, width - 1)
				var y0: int = clampi(floori(wr.position.y / rh * float(height)), 0, height - 1)
				var x1: int = clampi(ceili(wr.end.x / rw * float(width)) - 1, 0, width - 1)
				var y1: int = clampi(ceili(wr.end.y / rh * float(height)) - 1, 0, height - 1)
				for py2: int in range(y0, y1 + 1):
					for px2: int in range(x0, x1 + 1):
						img.set_pixel(px2, py2, wall_col)
		# Tandai kolam genangan gua dengan titik air sian gelap
		for pd_v: Dictionary in CaveAtmosphereFx.DRIP_PUDDLES:
			var pc: Vector2 = pd_v["pos"] as Vector2
			var px_p: int = clampi(int(pc.x / rw * float(width)), 0, width - 1)
			var py_p: int = clampi(int(pc.y / rh * float(height)), 0, height - 1)
			img.set_pixel(px_p, py_p, Color(0.32, 0.68, 0.86, 1.0))

	# Rasterisasi jembatan kayu resmi (BridgesData) & node Bridge* agar jalur menyeberang sungai/danau terlihat jelas
	var bridge_rects: Array[Rect2] = []
	if BridgesData.LIST.has(rid):
		for br_v: Variant in BridgesData.LIST[rid] as Array:
			bridge_rects.append(Rect2(br_v as Rect2i))
	var ys_node: Node = chunk_node.get_node_or_null("YSorted")
	for cont: Node in [chunk_node, ys_node]:
		if cont == null:
			continue
		for ch_b: Node in cont.get_children():
			if ch_b is Sprite2D and ch_b.name.begins_with("Bridge"):
				var bspr: Sprite2D = ch_b as Sprite2D
				if bspr.texture != null:
					var bsz2: Vector2 = bspr.texture.get_size() * bspr.scale
					var bpos2: Vector2 = bspr.position - (bsz2 * 0.5 if bspr.centered else Vector2.ZERO)
					bridge_rects.append(Rect2(bpos2, bsz2))

	for br: Rect2 in bridge_rects:
		var bx0: int = clampi(floori(br.position.x / rw * float(width)), 0, width - 1)
		var by0: int = clampi(floori(br.position.y / rh * float(height)), 0, height - 1)
		var bx1: int = clampi(maxi(bx0 + 1, ceili(br.end.x / rw * float(width)) - 1), 0, width - 1)
		var by1: int = clampi(maxi(by0 + 1, ceili(br.end.y / rh * float(height)) - 1), 0, height - 1)
		var horiz: bool = (bx1 - bx0) >= (by1 - by0)
		var thick: int = (by1 - by0 + 1) if horiz else (bx1 - bx0 + 1)
		for py_b: int in range(by0, by1 + 1):
			for px_b: int in range(bx0, bx1 + 1):
				var is_edge: bool = false
				if thick >= 3:
					is_edge = (py_b == by0 or py_b == by1) if horiz else (px_b == bx0 or px_b == bx1)
				img.set_pixel(px_b, py_b, COL_BRIDGE_EDGE if is_edge else COL_BRIDGE_WOOD)

	return img


static func region_terrain_texture(chunk: Node, rect: Rect2i, rid: StringName) -> ImageTexture:
	if chunk != null and TERRAIN_CACHE.needs_capture(rid, chunk):
		var image: Image = build_terrain_image(chunk, rect, rid, TERRAIN_CACHE.PREVIEW_SIZE)
		return TERRAIN_CACHE.store_live(rid, chunk, image)
	return TERRAIN_CACHE.get_texture(rid)


## Medan penghubung memakai jendela dunia yang juga menjadi acuan semua marker.
static func build_world_terrain_image(world: BenuaWorld, rect: Rect2i) -> Image:
	var image: Image = Image.create(MAP_W, MAP_H, false, Image.FORMAT_RGBA8)
	var terrain: ContinentTerrain = world.get_continent_terrain()
	var previews: Dictionary = {}
	var ground_layers: Dictionary = {}
	for y: int in MAP_H:
		for x: int in MAP_W:
			var point: Vector2 = Vector2(rect.position) + (Vector2(x, y) + Vector2(0.5, 0.5)) / Vector2(MAP_W, MAP_H) * Vector2(rect.size)
			var rid: StringName = WorldLayout.region_at(point)
			var color: Color
			if rid != &"":
				if not previews.has(rid):
					var texture: ImageTexture = region_terrain_texture(world._loaded_chunks.get(rid, null) as Node, WorldLayout.get_rect(rid), rid)
					previews[rid] = _get_cached_texture_image(texture) if texture != null else null
				var preview: Image = previews[rid] as Image
				if preview != null:
					var region: Rect2i = WorldLayout.get_rect(rid)
					var uv: Vector2 = (point - Vector2(region.position)) / Vector2(region.size)
					color = preview.get_pixel(clampi(int(uv.x * preview.get_width()), 0, preview.get_width() - 1), clampi(int(uv.y * preview.get_height()), 0, preview.get_height() - 1))
				else:
					color = _surface_carto_color(&"grass", rid)
			else:
				var surface: StringName
				if terrain != null:
					var key: Vector2i = Vector2i((point / float(ContinentTerrain.CHUNK)).floor())
					if not ground_layers.has(key):
						var ground_chunk: Node2D = terrain._chunks.get(key, null) as Node2D
						ground_layers[key] = ground_chunk.get_node_or_null("GroundTerrain") if ground_chunk != null else null
					var layer: TileMapLayer = ground_layers[key] as TileMapLayer
					if layer != null:
						var cell: Vector2i = Vector2i((point / 16.0).floor()) - key * (ContinentTerrain.CHUNK / 16)
						surface = &"wood" if layer.get_cell_source_id(cell) == 99 else Player.classify_terrain_atlas(layer.get_cell_atlas_coords(cell))
					else:
						var atlas: Vector2i = terrain._atlas_for(Vector2i((point / 16.0).floor()))
						surface = Player.classify_terrain_atlas(atlas)
						if surface == &"water" and terrain.road_at(point):
							surface = &"wood"
				else:
					surface = &"water" if ContinentGeography.water_at(point) else (&"dirt" if ContinentGeography.road_at(point) else &"grass")
				color = COL_BRIDGE_WOOD if surface == &"wood" else _surface_carto_color(surface, rid)
			image.set_pixel(x, y, color)
	_apply_circle_mask(image)
	return image


static func _apply_circle_mask(img: Image) -> void:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var cx: float = float(w) * 0.5
	var cy: float = float(h) * 0.5
	var r: float = minf(cx, cy) - 4.5
	var r2: float = r * r
	for y: int in h:
		for x: int in w:
			var dx: float = (float(x) + 0.5) - cx
			var dy: float = (float(y) + 0.5) - cy
			if dx * dx + dy * dy > r2:
				img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))


static func _mask_texture_circle(src_tex: Texture2D) -> ImageTexture:
	if src_tex == null:
		return null
	var raw: Image = _get_cached_texture_image(src_tex)
	if raw == null or raw.is_empty():
		return null
	var img: Image = raw.duplicate() as Image
	if img.get_width() != MAP_W or img.get_height() != MAP_H:
		img.resize(MAP_W, MAP_H, Image.INTERPOLATE_NEAREST)
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	_apply_circle_mask(img)
	return ImageTexture.create_from_image(img)


func _ready() -> void:
	name = "MinimapHud"
	var empty_sb: StyleBoxEmpty = StyleBoxEmpty.new()
	empty_sb.set_content_margin_all(0.0)
	add_theme_stylebox_override(&"panel", empty_sb)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(float(TOTAL_W), float(TOTAL_H))
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	anchor_left = 1.0
	anchor_right = 1.0
	anchor_top = 0.0
	anchor_bottom = 0.0
	offset_right = -RIGHT_MARGIN
	offset_left = -(RIGHT_MARGIN + float(TOTAL_W))
	offset_top = DEFAULT_TOP_Y
	offset_bottom = DEFAULT_TOP_Y + float(TOTAL_H)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 2)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(vbox)

	_canvas = Control.new()
	_canvas.name = "MinimapCanvas"
	_canvas.clip_contents = true
	_canvas.custom_minimum_size = Vector2(float(MAP_W), float(MAP_H))
	_canvas.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	_canvas.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_canvas.draw.connect(_on_canvas_draw)
	_canvas.gui_input.connect(_on_canvas_gui_input)
	vbox.add_child(_canvas)

	_title_lbl = Label.new()
	_title_lbl.name = "RegionMiniLabel"
	_title_lbl.theme_type_variation = &"LightLabel"
	_title_lbl.custom_minimum_size = Vector2(float(TOTAL_W), float(LABEL_H))
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_lbl.clip_text = true
	_title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_title_lbl.add_theme_font_size_override(&"font_size", 8)
	_title_lbl.add_theme_color_override(&"font_color", COL_LABEL_TEXT)
	_title_lbl.add_theme_color_override(&"font_outline_color", COL_LABEL_OUTLINE)
	_title_lbl.add_theme_constant_override(&"outline_size", 1)
	_title_lbl.add_theme_color_override(&"font_shadow_color", Color(0.114, 0.082, 0.098, 0.85))
	_title_lbl.add_theme_constant_override(&"shadow_offset_x", 1)
	_title_lbl.add_theme_constant_override(&"shadow_offset_y", 1)
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_lbl.text = "Desa Lumina"
	vbox.add_child(_title_lbl)

	if EventsBus.ref != null:
		if not EventsBus.ref.minimap_toggled.is_connected(_on_minimap_toggled):
			EventsBus.ref.minimap_toggled.connect(_on_minimap_toggled)
		if not EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.connect(_on_map_changed)
		if not EventsBus.ref.quest_updated.is_connected(_on_quest_updated):
			EventsBus.ref.quest_updated.connect(_on_quest_updated)
	refresh_now()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.minimap_toggled.is_connected(_on_minimap_toggled):
			EventsBus.ref.minimap_toggled.disconnect(_on_minimap_toggled)
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
		if EventsBus.ref.quest_updated.is_connected(_on_quest_updated):
			EventsBus.ref.quest_updated.disconnect(_on_quest_updated)


func _on_map_changed(_map_path: String, _spawn_id: StringName) -> void:
	_cached_static_rid = &""
	_cached_src_tex = null
	_cur_terrain_tex = null
	_npc_role_badge_cache.clear()
	refresh_now()


func _on_quest_updated() -> void:
	_npc_role_badge_cache.clear()
	refresh_now()


static func _get_cached_npc_role_badge(npc: NpcActor) -> String:
	var nid: int = npc.get_instance_id()
	if _npc_role_badge_cache.has(nid):
		return str(_npc_role_badge_cache[nid])
	if _npc_role_badge_cache.size() >= MAX_NPC_BADGE_CACHE:
		_npc_role_badge_cache.clear()
	var badge: String = str(npc.call(&"_get_role_badge_text")) if npc.has_method(&"_get_role_badge_text") else ""
	_npc_role_badge_cache[nid] = badge
	return badge


func _gui_input(event: InputEvent) -> void:
	_handle_click_open_map(event)


func _on_canvas_gui_input(event: InputEvent) -> void:
	_handle_click_open_map(event)


func _handle_click_open_map(event: InputEvent) -> void:
	if not visible or _is_input_blocked():
		return
	var clicked: bool = false
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		clicked = mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		clicked = st.pressed
	if not clicked:
		return
	if _open_world_map_menu():
		accept_event()


func _open_world_map_menu() -> bool:
	var ancestor: Node = get_parent()
	while ancestor != null:
		var wm: Node = ancestor.get_node_or_null(^"WorldMapMenu")
		if wm == null:
			for ch: Node in ancestor.get_children():
				if ch is WorldMapMenu:
					wm = ch
					break
		if wm is WorldMapMenu:
			var wmm: WorldMapMenu = wm as WorldMapMenu
			if not wmm.visible:
				wmm._open()
			return true
		if ancestor is CanvasLayer:
			break
		ancestor = ancestor.get_parent()
	return false


func _is_input_blocked() -> bool:
	if get_tree() != null and get_tree().paused:
		return true
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return true
	if SceneService.ref != null and SceneService.ref.is_busy():
		return true
	var parent_ci: CanvasItem = get_parent() as CanvasItem
	if parent_ci != null and not parent_ci.visible:
		return true
	var ancestor: Node = get_parent()
	while ancestor != null:
		var ts: CanvasItem = ancestor.get_node_or_null(^"TitleScreen") as CanvasItem
		if ts != null and ts.visible:
			return true
		if ancestor is CanvasLayer:
			break
		ancestor = ancestor.get_parent()
	return false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_N:
			if _is_input_blocked():
				return
			if GameStateStore.ref != null:
				var next_state: bool = GameStateStore.ref.toggle_minimap()
				if EventsBus.ref != null:
					EventsBus.ref.notification_requested.emit(
						tr("msg_minimap_on") if next_state else tr("msg_minimap_off")
					)
				get_viewport().set_input_as_handled()


func set_vertical_offset(top_y: float) -> void:
	var snapped_y: float = floorf(top_y)
	offset_top = snapped_y
	offset_bottom = snapped_y + float(TOTAL_H)


func get_active_region_id() -> StringName:
	return _cur_rid


func _on_minimap_toggled(_enabled: bool) -> void:
	refresh_now()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_pulse_t = fmod(_pulse_t + delta, 3600.0)
	var need_pulse_redraw: bool = visible and (_has_active_alert_blip or not _alert_ring_dirs.is_empty())
	if visible and SceneService.ref != null:
		var player: Node2D = SceneService.ref.get_current_player()
		if player != null and is_instance_valid(player):
			var before: Vector2 = _to_canvas(_player_local, Vector2(MAP_W, MAP_H))
			var old_facing: Vector2 = _player_facing
			_player_local = _marker_local_position(player)
			var facing: Variant = player.get("facing")
			if facing is Vector2 and (facing as Vector2).length_squared() > 0.01:
				_player_facing = (facing as Vector2).normalized()
			if _canvas != null and (need_pulse_redraw or before != _to_canvas(_player_local, Vector2(MAP_W, MAP_H)) or old_facing != _player_facing):
				_canvas.queue_redraw()
				need_pulse_redraw = false
	if need_pulse_redraw and _canvas != null:
		_canvas.queue_redraw()
	_accum += delta
	if _accum < REFRESH_INTERVAL:
		return
	_accum = 0.0
	refresh_now()


func _marker_local_position(actor: Node2D) -> Vector2:
	var current: Node = SceneService.ref.get_current_map() if SceneService.ref != null else null
	if current is BenuaWorld:
		return actor.global_position - Vector2(_cur_rect.position)
	var local_pos: Vector2 = (current as Node2D).to_local(actor.global_position) if current is Node2D else actor.position
	return local_pos - Vector2(_cur_rect.position)


func _resolve_standalone_rect(chunk_node: Node, rid: StringName) -> Rect2i:
	if chunk_node != null:
		var mb: Variant = chunk_node.get_meta("map_bounds", Rect2i())
		if mb is Rect2i and (mb as Rect2i).size.x > 0 and (mb as Rect2i).size.y > 0:
			return mb as Rect2i
		var gspr: Sprite2D = chunk_node.get_node_or_null("GroundSprite") as Sprite2D
		if gspr != null and gspr.texture != null:
			var sz: Vector2 = gspr.texture.get_size() * gspr.scale
			return Rect2i(0, 0, int(sz.x), int(sz.y))
		for lname: String in ["GroundTerrain", "GroundDirt", "GroundGrass"]:
			var tml: TileMapLayer = chunk_node.get_node_or_null(lname) as TileMapLayer
			if tml != null:
				var ur: Rect2i = tml.get_used_rect()
				if ur.size.x > 0 and ur.size.y > 0:
					return Rect2i(0, 0, ur.end.x * 16, ur.end.y * 16)
	if rid == &"cave":
		return Rect2i(0, 0, 1120, 928)
	if rid == &"training_glade":
		return Rect2i(0, 0, 640, 480)
	return Rect2i(0, 0, 1024, 720)


func refresh_now() -> void:
	_radar_pts.clear()
	_radar_kinds.clear()
	_alert_ring_dirs.clear()
	_has_active_alert_blip = false
	var gs: GameStateStore = GameStateStore.ref
	var in_narrative: bool = (
		(DialogueBox.ref != null and DialogueBox.ref.visible)
		or (StoryManager.ref != null and bool(StoryManager.ref.get("_in_cutscene")))
	)
	if gs == null or not gs.show_minimap or gs.is_indoor or gs.story_stage == 1 or in_narrative:
		visible = false
		return

	var rid: StringName = WorldLayout.id_from_path(gs.current_map)
	var player: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	var bw: BenuaWorld = SceneService.ref.get_benua_world() if SceneService.ref != null else null
	var is_benua: bool = bw != null and SceneService.ref.get_current_map() == bw
	if player != null and is_instance_valid(player) and is_benua:
		rid = WorldLayout.region_at(player.global_position)
		if rid == &"":
			rid = &"continent"

	var reg: Dictionary = WorldLayout.get_region(rid)
	var chunk_node: Node = _find_active_chunk(rid)
	var title_txt: String = ""
	if rid == &"continent" and player != null:
		var center: Vector2i = Vector2i((player.global_position / 512.0).floor()) * 512 + Vector2i(256, 256)
		_cur_rect = Rect2i(center - Vector2i(1024, 768), Vector2i(2048, 1536))
		title_txt = "Benua Lumina"
	elif not reg.is_empty():
		_cur_rect = reg["rect"] as Rect2i if is_benua else Rect2i(Vector2i.ZERO, (reg["rect"] as Rect2i).size)
		title_txt = str(reg.get("name", String(rid)))
	elif rid == &"cave" or rid == &"training_glade" or not gs.is_indoor:
		# T-33: Dukungan penuh peta non-benua (Gua Batu, Arena Latihan, dsb.)
		_cur_rect = _resolve_standalone_rect(chunk_node, rid)
		title_txt = SaveService.map_display_name(gs.current_map)
	else:
		visible = false
		return

	visible = true
	_cur_rid = rid
	if _title_lbl != null:
		_title_lbl.text = short_title_for(rid, title_txt)

	var origin: Vector2 = Vector2(_cur_rect.position)
	var reg_sz: Vector2 = Vector2(_cur_rect.size)

	if player != null and is_instance_valid(player):
		_player_local = _marker_local_position(player)
		var f_var: Variant = player.get("facing")
		if f_var is Vector2 and (f_var as Vector2).length_squared() > 0.01:
			_player_facing = (f_var as Vector2).normalized()
	else:
		_player_local = reg.get("spawn_default", reg_sz * 0.5) as Vector2

	_npc_pts.clear()
	_enemy_pts.clear()
	var chunk_id: int = chunk_node.get_instance_id() if chunk_node != null else 0
	var static_dirty: bool = _cached_static_rid != rid or _cached_static_rect != _cur_rect or _cached_chunk_id != chunk_id
	if rid == &"continent" and _cached_world_revision != TERRAIN_CACHE.revision:
		static_dirty = true
	if chunk_node != null and not reg.is_empty():
		var src_tex: ImageTexture = region_terrain_texture(chunk_node, _cur_rect, rid)
		if src_tex != _cached_src_tex or _cur_terrain_tex == null:
			_cached_src_tex = src_tex
			_cur_terrain_tex = _mask_texture_circle(src_tex)
	if static_dirty:
		_portal_pts.clear()
		_poi_pts.clear()
		_npc_role_badge_cache.clear()
		_cached_static_rid = rid
		_cached_static_rect = _cur_rect
		_cached_chunk_id = chunk_id
		if rid == &"continent":
			_cached_src_tex = null
			_cur_terrain_tex = ImageTexture.create_from_image(build_world_terrain_image(bw, _cur_rect))
			_cached_world_revision = TERRAIN_CACHE.revision
		elif reg.is_empty():
			_cached_src_tex = null
			var standalone_img: Image = build_terrain_image(chunk_node, _cur_rect, rid, Vector2i(MAP_W, MAP_H), Vector2(_cur_rect.position))
			_apply_circle_mask(standalone_img)
			_cur_terrain_tex = ImageTexture.create_from_image(standalone_img)

	if is_inside_tree():
		var current_map: Node = SceneService.ref.get_current_map() if SceneService.ref != null else null
		var use_global_coords: bool = current_map is BenuaWorld
		var map_2d: Node2D = null if use_global_coords else (current_map as Node2D)
		for n: Node in get_tree().get_nodes_in_group(&"npcs"):
			if not (n is NpcActor) or not is_instance_valid(n):
				continue
			var npc: NpcActor = n as NpcActor
			if npc.name == &"MusafirKelana":
				continue
			if not npc.is_visible_in_tree():
				continue
			var lp: Vector2
			if use_global_coords:
				lp = npc.global_position - origin
			elif map_2d != null:
				lp = map_2d.to_local(npc.global_position) - origin
			else:
				lp = npc.position - origin
			if lp.x < 0.0 or lp.y < 0.0 or lp.x > reg_sz.x or lp.y > reg_sz.y:
				continue
			var badge: String = _get_cached_npc_role_badge(npc)
			var is_key: bool = not badge.is_empty() or npc.shop_id != &"" or npc.npc_name_key == "npc_kafilah_name"
			if not is_key and lp.distance_squared_to(_player_local) > NPC_AMBIENT_RADAR_RANGE_SQ:
				continue
			_npc_pts.append({"pos": lp, "key": is_key})

		for e: Node in get_tree().get_nodes_in_group(&"enemies"):
			if not (e is EnemyBase) or not is_instance_valid(e):
				continue
			var en: EnemyBase = e as EnemyBase
			if en.hp <= 0 or not en.is_visible_in_tree():
				continue
			var ep: Vector2
			if use_global_coords:
				ep = en.global_position - origin
			elif map_2d != null:
				ep = map_2d.to_local(en.global_position) - origin
			else:
				ep = en.position - origin
			if ep.x < 0.0 or ep.y < 0.0 or ep.x > reg_sz.x or ep.y > reg_sz.y:
				continue
			var is_boss: bool = en.data != null and en.data.is_boss
			if not is_boss and ep.distance_squared_to(_player_local) > ENEMY_RADAR_RANGE_SQ:
				continue
			_enemy_pts.append({"pos": ep, "boss": is_boss})

		if static_dirty:
			if chunk_node != null:
				for ch: Node in chunk_node.get_children():
					if ch is Portal and is_instance_valid(ch):
						_portal_pts.append(ch.global_position - origin if is_benua else (chunk_node as Node2D).to_local(ch.global_position) - origin)
				var ys: Node = chunk_node.get_node_or_null("YSorted")
				if ys != null:
					for ych: Node in ys.get_children():
						if not (ych is Node2D):
							continue
						var yname: String = String(ych.name)
						var raw_cid: Variant = ych.get("chest_id")
						var cid: StringName = StringName(str(raw_cid)) if raw_cid != null and not str(raw_cid).is_empty() else &""
						if cid != &"" or ych is MiningNode or yname.begins_with("AncientRunestone_") or yname.begins_with("CaravanPost_") or yname.begins_with("TravelCamp_") or ych.get_node_or_null("ReadableProp") != null:
							_poi_pts.append({"pos": (ych as Node2D).global_position - origin if is_benua else (chunk_node as Node2D).to_local((ych as Node2D).global_position) - origin, "chest_id": cid})

	var in_open_world: bool = is_benua or not reg.is_empty()
	if in_open_world and gs.transport_sim != null and CaravanDatabase.is_caravan_service_available(gs):
		var tsim: WorldTransportSim = gs.transport_sim
		var radar_origin: Vector2 = origin if is_benua else (Vector2((reg["rect"] as Rect2i).position) if not reg.is_empty() else origin)
		var p_world: Vector2 = radar_origin + _player_local
		if is_benua and player != null and is_instance_valid(player):
			p_world = player.global_position
		elif SceneService.ref != null:
			p_world = SceneService.ref.get_player_map_position()
		var tc: BenuaTrafficController = BenuaTrafficController.active_instance
		if (tc == null or not is_instance_valid(tc)) and bw != null:
			tc = bw.get("_traffic_controller") as BenuaTrafficController
		if tc != null and not is_instance_valid(tc):
			tc = null

		for fid: StringName in WorldTransportSim.FLEET_ORDER:
			var st_sn: StringName = tsim.get_fleet_status(fid)
			var is_boat: bool = tsim.is_fleet_boat(fid)
			var wpos: Vector2
			if fid == &"kafilah_poros_barat" and st_sn != &"disrupted" and bw != null and bw.has_method(&"get_caravan_position"):
				wpos = bw.call(&"get_caravan_position") as Vector2
			else:
				wpos = tsim.sample_fleet_world_pos(fid)
			if tc != null and (fid != &"kafilah_poros_barat" or st_sn == &"disrupted"):
				wpos = tc.get_live_fleet_world_pos(fid, wpos)

			if st_sn != &"disrupted":
				if wpos.distance_squared_to(p_world) <= FLEET_RADAR_RANGE_SQ:
					var fleet_local: Vector2 = wpos - radar_origin
					if _is_inside_minimap_disc(fleet_local):
						_radar_pts.append(fleet_local)
						_radar_kinds.append(RADAR_KIND_BOAT if is_boat else RADAR_KIND_CART)
			else:
				var target_pos: Vector2 = wpos
				if is_boat:
					if tc != null:
						target_pos = tc.get_boat_rescue_beacon_world_pos(fid, wpos)
					elif BenuaTrafficController.CURATED_BOAT_SHORE_SPOTS.has(fid):
						target_pos = BenuaTrafficController.CURATED_BOAT_SHORE_SPOTS[fid] as Vector2
				if target_pos.distance_squared_to(p_world) <= ALERT_RADAR_RANGE_SQ:
					var alert_local: Vector2 = target_pos - radar_origin
					if _is_inside_minimap_disc(alert_local):
						_radar_pts.append(alert_local)
						_radar_kinds.append(RADAR_KIND_ALERT)
						_has_active_alert_blip = true
					else:
						var diff_alert: Vector2 = target_pos - p_world
						var alert_dir: Vector2 = diff_alert.normalized() if diff_alert.length_squared() > 0.0001 else Vector2.DOWN
						_append_alert_ring_dir(alert_dir)

		if tc != null:
			var ped_pos: Vector2 = tc.get_roving_peddler_world_pos(gs)
			if ped_pos.x > -90000.0 and ped_pos.distance_squared_to(p_world) <= FLEET_RADAR_RANGE_SQ:
				var ped_local: Vector2 = ped_pos - radar_origin
				if _is_inside_minimap_disc(ped_local):
					_radar_pts.append(ped_local)
					_radar_kinds.append(RADAR_KIND_PEDDLER)

	if gs.map_pin_active:
		var atlas_origin: Vector2 = Vector2(WorldLayout.get_rect(rid).position) if not reg.is_empty() else origin
		var ploc: Vector2 = gs.map_pin_world_pos - atlas_origin
		_pin_local = ploc if (ploc.x >= 0.0 and ploc.y >= 0.0 and ploc.x <= reg_sz.x and ploc.y <= reg_sz.y) else Vector2(-9999.0, -9999.0)
	else:
		_pin_local = Vector2(-9999.0, -9999.0)

	_wayfinder_dir = Vector2.ZERO
	var hud_owner: HudOverlay = get_parent() as HudOverlay
	if gs.quest_compass and hud_owner != null and player != null and is_instance_valid(player):
		var p_world: Vector2 = SceneService.ref.get_player_map_position()
		var wf: Dictionary = hud_owner.compute_quest_wayfinder_for(p_world)
		if not wf.is_empty():
			var tpos: Vector2 = wf["target_pos"] as Vector2
			var diff: Vector2 = tpos - p_world
			if diff.length() > 48.0:
				_wayfinder_dir = diff.normalized()

	if _canvas != null:
		_canvas.queue_redraw()


func _find_active_chunk(rid: StringName) -> Node:
	if SceneService.ref == null:
		return null
	var bw: BenuaWorld = SceneService.ref.get_benua_world()
	if bw != null and is_instance_valid(bw) and SceneService.ref.get_current_map() == bw:
		return bw._loaded_chunks.get(rid, null) as Node
	return SceneService.ref.get_current_map()


func _is_inside_minimap_disc(local_pos: Vector2) -> bool:
	var rw: float = float(_cur_rect.size.x)
	var rh: float = float(_cur_rect.size.y)
	if rw <= 1.0 or rh <= 1.0:
		return false
	if local_pos.x < 0.0 or local_pos.y < 0.0 or local_pos.x > rw or local_pos.y > rh:
		return false
	var dx: float = (local_pos.x / rw) * float(MAP_W) - float(MAP_W) * 0.5
	var dy: float = (local_pos.y / rh) * float(MAP_H) - float(MAP_H) * 0.5
	if (dx * dx + dy * dy) <= MINIMAP_DISC_RADIUS_SQ:
		return true
	return local_pos.distance_squared_to(_player_local) <= MINIMAP_CORNER_PROX_SQ


func _append_alert_ring_dir(alert_dir: Vector2) -> void:
	for i: int in range(_alert_ring_dirs.size()):
		if absf(_alert_ring_dirs[i].angle_to(alert_dir)) < ALERT_RING_DEDUP_RAD:
			return
	_alert_ring_dirs.append(alert_dir)


func _to_canvas(local_pos: Vector2, csize: Vector2) -> Vector2:
	var rw: float = maxf(1.0, float(_cur_rect.size.x))
	var rh: float = maxf(1.0, float(_cur_rect.size.y))
	var sx: float = clampf(local_pos.x / rw, 0.0, 1.0)
	var sy: float = clampf(local_pos.y / rh, 0.0, 1.0)
	var pt: Vector2 = Vector2(sx * csize.x, sy * csize.y)
	var center: Vector2 = csize * 0.5
	var max_r: float = maxf(4.0, minf(center.x, center.y) - 6.0)
	var delta: Vector2 = pt - center
	if delta.length_squared() > max_r * max_r:
		pt = center + delta.normalized() * max_r
	return Vector2(clampf(floorf(pt.x), 0.0, csize.x - 1.0), clampf(floorf(pt.y), 0.0, csize.y - 1.0))


func _draw_framed_px(pos: Vector2, sz_px: int, fill_col: Color) -> void:
	var x0: float = floorf(pos.x - float(sz_px) * 0.5)
	var y0: float = floorf(pos.y - float(sz_px) * 0.5)
	_canvas.draw_rect(Rect2(x0 - 1.0, y0 - 1.0, float(sz_px) + 2.0, float(sz_px) + 2.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(x0, y0, float(sz_px), float(sz_px)), fill_col)


## Tanda '+' 5x5 berbingkai gelap (POI/peti — beda bentuk dari titik warga/musuh untuk aksesibilitas buta warna).
func _draw_minimap_plus(pos: Vector2, fill_col: Color, core_col: Color) -> void:
	var cx: float = floorf(pos.x)
	var cy: float = floorf(pos.y)
	_canvas.draw_rect(Rect2(cx - 1.0, cy - 2.0, 3.0, 5.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx - 2.0, cy - 1.0, 5.0, 3.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx, cy - 1.0, 1.0, 3.0), fill_col)
	_canvas.draw_rect(Rect2(cx - 1.0, cy, 3.0, 1.0), fill_col)
	_canvas.draw_rect(Rect2(cx, cy, 1.0, 1.0), core_col)


## Gerbang lengkung 5x4 berbingkai gelap (Portal / pintu bangunan — bentuk '∩' mudah dibedakan tanpa warna).
func _draw_minimap_gate(pos: Vector2, fill_col: Color) -> void:
	var cx: float = floorf(pos.x)
	var cy: float = floorf(pos.y)
	_canvas.draw_rect(Rect2(cx - 2.0, cy - 2.0, 5.0, 4.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 1.0), fill_col)
	_canvas.draw_rect(Rect2(cx - 1.0, cy, 1.0, 1.0), fill_col)
	_canvas.draw_rect(Rect2(cx + 1.0, cy, 1.0, 1.0), fill_col)
	_canvas.draw_rect(Rect2(cx, cy, 1.0, 1.0), Color(0.08, 0.14, 0.22, 1.0))


## Tanda musuh 3x3 berbingkai gelap dengan inti merah terang agar kontras tajam dari titik NPC hijau.
func _draw_minimap_enemy_pip(pos: Vector2) -> void:
	var cx: float = floorf(pos.x)
	var cy: float = floorf(pos.y)
	_canvas.draw_rect(Rect2(cx - 2.0, cy - 2.0, 5.0, 5.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), Color(0.86, 0.20, 0.18, 1.0))
	_canvas.draw_rect(Rect2(cx, cy, 1.0, 1.0), Color(1.0, 0.72, 0.56, 1.0))


func _draw_radar_pip_box(pos: Vector2, fill_col: Color, core_col: Color) -> void:
	var cx: float = floorf(pos.x)
	var cy: float = floorf(pos.y)
	_canvas.draw_rect(Rect2(cx - 2.0, cy - 2.0, 5.0, 5.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), fill_col)
	_canvas.draw_rect(Rect2(cx, cy, 1.0, 1.0), core_col)


func _draw_radar_pip_gem(pos: Vector2, fill_col: Color, core_col: Color) -> void:
	var cx: float = floorf(pos.x)
	var cy: float = floorf(pos.y)
	_canvas.draw_rect(Rect2(cx - 1.0, cy - 2.0, 3.0, 5.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx - 2.0, cy - 1.0, 5.0, 3.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx, cy - 1.0, 1.0, 3.0), fill_col)
	_canvas.draw_rect(Rect2(cx - 1.0, cy, 3.0, 1.0), fill_col)
	_canvas.draw_rect(Rect2(cx, cy, 1.0, 1.0), core_col)


func _draw_pixel_diamond(pos: Vector2, fill_col: Color, core_col: Color) -> void:
	var cx: float = floorf(pos.x)
	var cy: float = floorf(pos.y)
	# Outline gelap 1-px berbentuk wajik
	_canvas.draw_rect(Rect2(cx - 1.0, cy - 3.0, 3.0, 7.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx - 3.0, cy - 1.0, 7.0, 3.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx - 2.0, cy - 2.0, 5.0, 5.0), COL_OUTLINE)
	# Isi wajik 5x5
	_canvas.draw_rect(Rect2(cx, cy - 2.0, 1.0, 5.0), fill_col)
	_canvas.draw_rect(Rect2(cx - 2.0, cy, 5.0, 1.0), fill_col)
	_canvas.draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), fill_col)
	_canvas.draw_rect(Rect2(cx, cy, 1.0, 1.0), core_col)


func _draw_player_marker(pc: Vector2) -> void:
	var cx: float = floorf(pc.x)
	var cy: float = floorf(pc.y)
	var fx: int = roundi(clampf(_player_facing.x, -1.0, 1.0))
	var fy: int = roundi(clampf(_player_facing.y, -1.0, 1.0))
	if fx == 0 and fy == 0:
		fy = 1
	# Dasar panah 3x3 + hidung arah hadap 2 px dengan bingkai #1f1410 kontras di salju & hutan
	var nose_x: float = cx + float(fx) * 2.0
	var nose_y: float = cy + float(fy) * 2.0
	_canvas.draw_rect(Rect2(cx - 2.0, cy - 2.0, 5.0, 5.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(nose_x - 1.0, nose_y - 1.0, 3.0, 3.0), COL_OUTLINE)
	_canvas.draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), Color(1.0, 0.98, 0.90, 1.0))
	_canvas.draw_rect(Rect2(nose_x, nose_y, 1.0, 1.0), Color(1.0, 0.86, 0.34, 1.0))


func get_visible_pois() -> Array[Dictionary]:
	var gs: GameStateStore = GameStateStore.ref
	var out: Array[Dictionary] = []
	for pp_d: Dictionary in _poi_pts:
		var cid: StringName = pp_d.get("chest_id", &"") as StringName
		if cid != &"" and gs != null and bool(gs.get_flag(cid, false)):
			continue
		out.append(pp_d)
	return out


func _on_canvas_draw() -> void:
	if _canvas == null or _cur_rect.size == Vector2i.ZERO:
		return
	var sz: Vector2 = _canvas.size
	if sz.x < 10.0 or sz.y < 10.0:
		sz = Vector2(float(MAP_W), float(MAP_H))

	# 1. Latar Real-Terrain Pixel-Art (cached per wilayah) atau fallback warna bioma
	if _cur_terrain_tex != null:
		_canvas.draw_texture_rect(_cur_terrain_tex, Rect2(Vector2.ZERO, sz), false)
	else:
		var reg: Dictionary = WorldLayout.get_region(_cur_rid)
		var base_col: Color = Color(0.24, 0.22, 0.26, 1.0) if _cur_rid == &"cave" else (reg.get("color", Color("#558b3e")) as Color).darkened(0.36)
		base_col.a = 0.95
		_canvas.draw_circle(sz * 0.5, minf(sz.x, sz.y) * 0.5 - 4.0, base_col)

	# 2. Peti belum dibuka, papan misi, pos kafilah, & prasasti (tanda '+' sian berbingkai)
	for pp_d: Dictionary in get_visible_pois():
		var cp: Vector2 = _to_canvas(pp_d["pos"] as Vector2, sz)
		_draw_minimap_plus(cp, Color(0.42, 0.92, 1.0, 1.0), Color(0.94, 1.0, 1.0, 1.0))

	# 3. Portal / Pintu bangunan (ikon gerbang lengkung '∩' biru terang)
	for ptl: Vector2 in _portal_pts:
		var cp2: Vector2 = _to_canvas(ptl, sz)
		_draw_minimap_gate(cp2, Color(0.42, 0.78, 1.0, 1.0))

	# 4. NPC (permata emas ◆ untuk pemberi misi/toko/kafilah, titik hijau 2x2 untuk warga)
	for np: Dictionary in _npc_pts:
		var cnp: Vector2 = _to_canvas(np["pos"] as Vector2, sz)
		if bool(np["key"]):
			_draw_radar_pip_gem(cnp, Color(1.0, 0.84, 0.28, 1.0), Color(1.0, 0.98, 0.84, 1.0))
		else:
			_draw_framed_px(cnp, 2, Color(0.68, 0.96, 0.56, 1.0))

	# 5. Musuh (kotak 3x3 merah berinti terang) & Bos (wajik merah-emas 5x5 berdenyut)
	var boss_pulse: float = 0.5 + 0.5 * sin(_pulse_t * 5.0)
	for ep_d: Dictionary in _enemy_pts:
		var cep: Vector2 = _to_canvas(ep_d["pos"] as Vector2, sz)
		if bool(ep_d.get("boss", false)):
			var bcol: Color = Color(0.96, 0.24, 0.22, 1.0).lerp(Color(1.0, 0.72, 0.24, 1.0), boss_pulse * 0.45)
			_draw_pixel_diamond(cep, bcol, Color(1.0, 0.94, 0.62, 1.0))
		else:
			_draw_minimap_enemy_pip(cep)

	# 5b. Radar Armada (Gerobak & Perahu), Musafir Kelana, & Suar Darurat dalam disc kompas
	var alert_pulse: float = 0.5 + 0.5 * sin(_pulse_t * 6.5)
	var alert_col: Color = COL_RADAR_ALERT_RED.lerp(COL_RADAR_ALERT_GOLD, alert_pulse)
	var radar_count: int = mini(_radar_pts.size(), _radar_kinds.size())
	for i_r: int in range(radar_count):
		var kind: int = _radar_kinds[i_r]
		if kind == RADAR_KIND_ALERT:
			continue
		var crp: Vector2 = _to_canvas(_radar_pts[i_r], sz)
		if kind == RADAR_KIND_BOAT:
			_draw_radar_pip_box(crp, COL_RADAR_BOAT_FILL, COL_RADAR_BOAT_CORE)
		elif kind == RADAR_KIND_PEDDLER:
			_draw_radar_pip_gem(crp, COL_RADAR_PEDDLER_FILL, COL_RADAR_PEDDLER_CORE)
		else:
			_draw_radar_pip_box(crp, COL_RADAR_CART_FILL, COL_RADAR_CART_CORE)
	if _has_active_alert_blip:
		for i_a: int in range(radar_count):
			if _radar_kinds[i_a] == RADAR_KIND_ALERT:
				var cap: Vector2 = _to_canvas(_radar_pts[i_a], sz)
				_draw_pixel_diamond(cap, alert_col, COL_RADAR_ALERT_CORE)

	# 6. Pin peta kustom (wajik piksel magenta-putih berbingkai gelap)
	if _pin_local.x > -1000.0:
		var cpin: Vector2 = _to_canvas(_pin_local, sz)
		_draw_pixel_diamond(cpin, Color(1.0, 0.42, 0.82, 1.0), Color(1.0, 1.0, 1.0, 1.0))

	# 7. Penunjuk arah target misi di tepi minimap (wajik piksel emas berbingkai)
	if _wayfinder_dir.length_squared() > 0.01:
		var center: Vector2 = sz * 0.5
		var edge_pt: Vector2 = center + _wayfinder_dir * (minf(sz.x, sz.y) * 0.44)
		edge_pt.x = clampf(edge_pt.x, 4.0, sz.x - 4.0)
		edge_pt.y = clampf(edge_pt.y, 4.0, sz.y - 4.0)
		_draw_pixel_diamond(edge_pt, Color(1.0, 0.86, 0.24, 1.0), Color(1.0, 0.98, 0.82, 1.0))

	# 8. Penunjuk posisi & arah Pemain (kontras tajam berbingkai #1f1410)
	var pc: Vector2 = _to_canvas(_player_local, sz)
	_draw_player_marker(pc)

	# 9. Bingkai lingkaran kompas batu gading Ivory HUD
	if RING_TEX != null:
		_canvas.draw_texture_rect(RING_TEX, Rect2(Vector2.ZERO, sz), false)

	# 10. Suar Darurat di bibir cincin kompas (~24.0 px, anti-tumpuk terhadap panah misi _wayfinder_dir)
	if not _alert_ring_dirs.is_empty():
		var ring_center: Vector2 = sz * 0.5
		var ring_r: float = minf(sz.x, sz.y) * (24.0 / 56.0)
		var has_wf: bool = _wayfinder_dir.length_squared() > 0.01
		for i_ad: int in range(_alert_ring_dirs.size()):
			var adir: Vector2 = _alert_ring_dirs[i_ad]
			if has_wf and absf(adir.angle_to(_wayfinder_dir)) < ALERT_WAYFINDER_SEP_RAD:
				adir = adir.rotated(ALERT_WAYFINDER_SHIFT_RAD)
			var rpt: Vector2 = ring_center + adir * ring_r
			rpt.x = clampf(rpt.x, 4.0, sz.x - 4.0)
			rpt.y = clampf(rpt.y, 4.0, sz.y - 4.0)
			_draw_pixel_diamond(rpt, alert_col, COL_RADAR_ALERT_CORE)

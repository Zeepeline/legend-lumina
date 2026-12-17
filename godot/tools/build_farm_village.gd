extends SceneTree
## Bangun hanya Desa Pertanian dari koordinat pratinjau yang disetujui.
## Tidak mengubah peta lain, data benua, atau menghasilkan bitmap baru.

const LAYOUT_PATH: String = "res://data/maps/desa_pertanian_layout.json"
const OUTPUT_PATH: String = "res://maps/desa_pertanian.tscn"
const GROUND_SET: TileSet = preload("res://maps/tilesets/lumina_overworld.tres")
const TREE_SCENE: PackedScene = preload("res://systems/world/sprout_tree.tscn")
const SPAWN_SCRIPT: Script = preload("res://systems/world/spawn_point.gd")
const SOIL: Texture2D = preload("res://assets/art/ground/farm_soil_tiles.png")
const PROPS: Dictionary = {
	"wood": "res://assets/art/props/prop_woodpile.png",
	"barrel": "res://assets/art/props/prop_house_arka_barrel.png",
	"crate": "res://assets/art/props/prop_crate_small.png",
	"hay": "res://assets/art/props/meadow_hay_bale.png",
}

var _map: Node2D
var _sorted: Node2D
var _width: int
var _height: int
var _roads: Dictionary = {}


func _init() -> void:
	call_deferred(&"_inspect" if "--inspect" in OS.get_cmdline_user_args() else &"_build")


func _inspect() -> void:
	# Pemeriksaan resource ringan; bukan suite uji atau pratinjau berjendela.
	var scene: PackedScene = ResourceLoader.load(OUTPUT_PATH) as PackedScene
	if scene == null:
		push_error("Scene Desa Pertanian tidak dapat dimuat.")
		quit(1)
		return
	var map: Node2D = scene.instantiate() as Node2D
	root.add_child(map)
	var valid: bool = map.get_node_or_null("GroundTerrain") is TileMapLayer
	valid = valid and map.get_node_or_null("YSorted") != null
	valid = valid and (map.get_node("SpawnPoints/default") as Marker2D).position == Vector2(1680, 777)
	var well: LayeredBuilding = map.get_node("YSorted/Bangunan_7") as LayeredBuilding
	for part: String in ["PorchFloor", "Body/Sprite2D", "FrontRailing/Sprite2D", "Roof"]:
		var sprite: Sprite2D = well.get_node(part) as Sprite2D
		valid = valid and sprite.texture.get_size() == Vector2(128, 176)
		valid = valid and sprite.position + (sprite.get_parent() as Node2D).position * (
			1.0 if sprite.get_parent() != well else 0.0) + sprite.offset == Vector2(-64, -146)
	well.call(&"_set_roof_faded", true)
	valid = valid and is_equal_approx(well.get_roof_sprite().modulate.a, 0.32)
	valid = valid and is_equal_approx(well.get_body_sprite().modulate.a, 1.0)
	for id: int in [7, 8, 9]:
		var utility: Node = map.get_node("YSorted/Bangunan_%d" % id)
		valid = valid and utility.get_node_or_null("BuildingMicroAnimRig") == null
		valid = valid and utility.get_node_or_null("PorchLight") == null
		valid = valid and utility.get_node_or_null("GroundContactShadow") == null
	var barn: Node = map.get_node("YSorted/Bangunan_9/FrontRailing")
	var left: CollisionShape2D = barn.get_node("RailLeft") as CollisionShape2D
	var right: CollisionShape2D = barn.get_node("RailRight") as CollisionShape2D
	var gap: float = right.position.x - (right.shape as RectangleShape2D).size.x * 0.5 - (
		left.position.x + (left.shape as RectangleShape2D).size.x * 0.5)
	valid = valid and is_equal_approx(gap, 82.0)
	var ground: TileMapLayer = map.get_node("GroundTerrain") as TileMapLayer
	for at: Vector2 in [Vector2(1680, 777), Vector2(1784, 777)]:
		var atlas: Vector2i = ground.get_cell_atlas_coords(ground.local_to_map(at))
		valid = valid and atlas.y == 0 and atlas.x >= 4 and atlas.x < 8
	print_rich("Inspeksi Desa Pertanian: %s; celah lumbung %.0f px; %d sel tanah; %d tanaman." % [
		"lulus" if valid else "GAGAL", gap, ground.get_used_cells().size(),
		map.find_children("Tanaman_*", "Sprite2D", true, false).size()])
	map.free()
	quit(0 if valid else 1)


func _build() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT_PATH))
	if not parsed is Dictionary:
		push_error("Data tata letak Desa Pertanian tidak dapat dibaca.")
		quit(1)
		return
	var data: Dictionary = parsed as Dictionary
	_width = int(data.canvas.width)
	_height = int(data.canvas.height)
	_map = Node2D.new()
	_map.name = "DesaPertanian"
	_map.y_sort_enabled = true
	_map.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_map.set_meta("is_indoor", false)
	_map.set_meta("camera_zoom", 1.25)
	_map.set_meta("map_size", Vector2(_width, _height))
	_map.set_meta("east_entry", Vector2(1792, 777))
	_map.set_meta("east_entry_width", 32)
	_sorted = Node2D.new()
	_sorted.name = "YSorted"
	_sorted.y_sort_enabled = true
	_add(_sorted, _map)
	for road: Dictionary in data.paths:
		var samples: PackedVector2Array = _svg_points(str(road.d))
		for point: Vector2 in samples:
			_stamp(point, float(road.width) * 0.5)
	for plaza: Dictionary in data.plazas:
		var points: PackedVector2Array = _svg_points(str(plaza.d))
		for i: int in points.size():
			points[i] *= float(plaza.scale)
		for y: int in range(0, _height, 16):
			for x: int in range(0, _width, 16):
				if Geometry2D.is_point_in_polygon(Vector2(x + 8, y + 8), points):
					_roads[Vector2i(x / 16, y / 16)] = true
	_build_ground()
	for building: Dictionary in data.buildings:
		var path: String = str(building.scene).replace("godot/", "res://")
		var scene: PackedScene = ResourceLoader.load(path) as PackedScene
		if scene == null:
			push_error("Bangunan tidak ditemukan: %s" % path)
			_map.free()
			quit(1)
			return
		var instance: Node2D = scene.instantiate() as Node2D
		instance.name = "Bangunan_%d" % int(building.id)
		instance.position = Vector2(float(building.x), float(building.y))
		_add(instance, _sorted)
	for field: Dictionary in data.fields:
		_build_field(field)
	for i: int in data.trees.size():
		var coords: Array = data.trees[i]
		var tree: Node2D = TREE_SCENE.instantiate() as Node2D
		tree.name = "Pohon_%02d" % i
		tree.position = Vector2(float(coords[0]), float(coords[1]))
		_add(tree, _sorted)
	for i: int in data.props.size():
		var prop: Dictionary = data.props[i]
		var texture: Texture2D = ResourceLoader.load(str(PROPS[prop.asset])) as Texture2D
		_add_sprite("Properti_%02d" % i, texture, Vector2(float(prop.x), float(prop.y)), false)
	var spawns: Node2D = Node2D.new()
	spawns.name = "SpawnPoints"
	_add(spawns, _map)
	for spawn_id: String in ["default", "east"]:
		var marker: Marker2D = Marker2D.new()
		marker.name = spawn_id
		marker.set_script(SPAWN_SCRIPT)
		marker.set("spawn_id", StringName(spawn_id))
		marker.position = Vector2(1680, 777)
		_add(marker, spawns)
	var packed: PackedScene = PackedScene.new()
	var err: Error = packed.pack(_map)
	if err == OK:
		err = ResourceSaver.save(packed, OUTPUT_PATH)
	_map.free()
	if err != OK:
		push_error("Gagal menyimpan Desa Pertanian: %s" % error_string(err))
		quit(1)
		return
	print_rich("Desa Pertanian tersimpan: 9 bangunan, 7 ladang, 19 pohon, 15 jalur, 8 properti.")
	quit()


func _add(node: Node, parent: Node) -> void:
	parent.add_child(node)
	node.owner = _map


func _build_ground() -> void:
	var terrain: TileMapLayer = TileMapLayer.new()
	terrain.name = "GroundTerrain"
	terrain.z_index = -8
	terrain.tile_set = GROUND_SET
	_add(terrain, _map)
	var edges: TileMapLayer = TileMapLayer.new()
	edges.name = "GroundEdge"
	edges.z_index = -7
	edges.tile_set = GROUND_SET
	_add(edges, _map)
	var neighbors: Array[Vector2i] = [
		Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT,
		Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1),
	]
	for y: int in _height / 16:
		for x: int in _width / 16:
			var cell: Vector2i = Vector2i(x, y)
			var variation: int = absi(x * 37 + y * 73 + x * y * 11) % 4
			var road: bool = _roads.has(cell)
			terrain.set_cell(cell, 0, Vector2i((4 if road else 0) + variation, 0))
			if not road:
				continue
			var grass: Array[bool] = []
			for delta: Vector2i in neighbors:
				grass.append(not _roads.has(cell + delta))
			var atlas: Vector2i = MapBuilderHelper.grass_edge_8dir(
				grass[0], grass[1], grass[2], grass[3], grass[4], grass[5], grass[6], grass[7],
				((x + y) & 1) == 1)
			if atlas.x >= 0:
				edges.set_cell(cell, 0, atlas)


func _stamp(point: Vector2, radius: float) -> void:
	# Irisan kurva dengan sel menjaga sambungan jalur diagonal tetap terbuka.
	for y: int in range(floori((point.y - radius) / 16.0), ceili((point.y + radius) / 16.0)):
		for x: int in range(floori((point.x - radius) / 16.0), ceili((point.x + radius) / 16.0)):
			if x < 0 or y < 0 or x * 16 >= _width or y * 16 >= _height:
				continue
			var nearest: Vector2 = point.clamp(Vector2(x * 16, y * 16), Vector2(x * 16 + 16, y * 16 + 16))
			if nearest.distance_squared_to(point) <= radius * radius:
				_roads[Vector2i(x, y)] = true


func _svg_points(path: String) -> PackedVector2Array:
	var regex: RegEx = RegEx.new()
	regex.compile("[MCQLZ]|-?[0-9]+(?:\\.[0-9]+)?")
	var tokens: Array[String] = []
	for found: RegExMatch in regex.search_all(path):
		tokens.append(found.get_string())
	var points: PackedVector2Array = PackedVector2Array()
	var current: Vector2 = Vector2.ZERO
	var command: String = ""
	var i: int = 0
	while i < tokens.size():
		if tokens[i] in ["M", "C", "Q", "L", "Z"]:
			command = tokens[i]
			i += 1
			if command == "Z":
				break
		var count: int = 6 if command == "C" else (4 if command == "Q" else 2)
		if i + count > tokens.size():
			break
		var a: Vector2 = Vector2(float(tokens[i]), float(tokens[i + 1]))
		if command in ["M", "L"]:
			current = a
			points.append(a)
		else:
			var b: Vector2 = Vector2(float(tokens[i + 2]), float(tokens[i + 3]))
			var end: Vector2 = Vector2(float(tokens[i + 4]), float(tokens[i + 5])) if command == "C" else b
			var steps: int = maxi(8, ceili((current.distance_to(a) + a.distance_to(b) + b.distance_to(end)) / 3.0))
			for step: int in range(1, steps + 1):
				var t: float = float(step) / float(steps)
				var u: float = 1.0 - t
				var p: Vector2 = current.bezier_interpolate(a, b, end, t) if command == "C" else (
					current * u * u + a * 2.0 * u * t + end * t * t)
				points.append(p)
			current = end
		i += count
	return points


func _build_field(field: Dictionary) -> void:
	var soil: NinePatchRect = NinePatchRect.new()
	soil.name = "Tanah_" + str(field.id)
	soil.position = Vector2(float(field.x), float(field.y))
	soil.size = Vector2(float(field.width), float(field.height))
	soil.texture = SOIL
	soil.patch_margin_left = 16
	soil.patch_margin_top = 16
	soil.patch_margin_right = 16
	soil.patch_margin_bottom = 16
	soil.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	soil.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE
	soil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	soil.z_index = -4
	_add(soil, _map)
	var crop_path: String = "res://assets/art/props/crop_%s.png" % str(field.crop)
	var crop_texture: Texture2D = ResourceLoader.load(crop_path) as Texture2D
	for y: int in range(int(field.y) + 12, int(field.y) + int(field.height) - 4, 16):
		for x: int in range(int(field.x) + 10, int(field.x) + int(field.width) - 6, 16):
			_add_sprite("Tanaman_%s_%d_%d" % [str(field.id), x, y], crop_texture, Vector2(x, y + 4), true)
	# Pagar membingkai utara dan barat; sisi timur/selatan tetap terbuka seperti pratinjau.
	var htex: Texture2D = preload("res://assets/art/props/gpt_city_fence.png")
	var vtex: Texture2D = preload("res://assets/art/props/prop_wood_fence_v.png")
	var fence_end: int = int(field.x) + int(field.width) - 14
	for x: int in range(int(field.x) - 6, fence_end, 40):
		var segment: Sprite2D = Sprite2D.new()
		segment.name = "PagarUtara_%s_%d" % [str(field.id), x]
		segment.texture = htex
		segment.centered = false
		segment.region_enabled = true
		segment.region_rect = Rect2(0, 0, mini(46, fence_end - x), 18)
		segment.position = Vector2(x, int(field.y) - 5)
		segment.offset = Vector2(0, -18)
		_add(segment, _sorted)
	for y: int in range(int(field.y) + 10, int(field.y) + int(field.height) - 16, 24):
		_add_sprite("PagarBarat_%s_%d" % [str(field.id), y], vtex, Vector2(int(field.x) - 6, y), true)


func _add_sprite(label: String, texture: Texture2D, at: Vector2, centered_x: bool) -> void:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.name = label
	sprite.texture = texture
	sprite.position = at
	sprite.centered = false
	sprite.offset = Vector2(-texture.get_width() * 0.5 if centered_x else 0.0, -texture.get_height())
	_add(sprite, _sorted)

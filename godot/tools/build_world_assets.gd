extends SceneTree

const TILESET_PATH: String = "res://maps/tilesets/sprout_overworld.tres"
const DECO_OBJS_PATH: String = "res://assets/art/ground/deco_sprout_objs.png"


func _init() -> void:
	var ts: TileSet = _build_tileset()
	ResourceSaver.save(ts, TILESET_PATH)
	ts = MapBuilderHelper.load_res(TILESET_PATH) as TileSet
	var buildings: Dictionary = _load_existing_buildings() if OS.get_environment("SKIP_BUILDINGS") == "1" else _build_all_buildings()
	var only_map: String = OS.get_environment("ONLY_MAP")
	if only_map != "":
		var parts: PackedStringArray = only_map.split(",", false)
		var wild_parts: PackedStringArray = PackedStringArray()
		var has_outdoor: bool = false
		var has_city: bool = false
		for raw_p: String in parts:
			var p: String = raw_p.strip_edges()
			if p == "village":
				_build_village_map(ts, buildings)
				has_outdoor = true
			elif p == "kakademi":
				CityMapsBuilder._build_kakademi(ts, buildings)
				has_city = true
			elif p.begins_with("k"):
				CityMapsBuilder.build_all(ts, buildings)
				has_city = true
			else:
				wild_parts.append(p)
				has_outdoor = true
		if not wild_parts.is_empty():
			WildMapsBuilder.build_selected(ts, buildings, wild_parts)
		_run_post_generator("res://tools/generate_tilemaps.gd")
		if has_outdoor:
			_run_post_generator("res://tools/fix_outdoor_tiles.gd")
		if has_city:
			_run_post_generator("res://tools/fix_city_tiles.gd")
		_run_post_generator("res://tools/scatter_bushes_rocks.gd")
		print_rich("[color=green]Selected maps (%s) generated successfully.[/color]" % only_map)
		quit(0)
		return
	if OS.get_environment("ONLY_CITY") == "1":
		CityMapsBuilder.build_all(ts, buildings)
		_run_post_generator("res://tools/generate_tilemaps.gd")
		_run_post_generator("res://tools/fix_city_tiles.gd")
		_run_post_generator("res://tools/scatter_bushes_rocks.gd")
		print_rich("[color=green]City maps generated successfully.[/color]")
		quit(0)
		return
	_build_interiors(ts)
	_build_village_map(ts, buildings)
	WildMapsBuilder.build_all(ts, buildings)
	CityMapsBuilder.build_all(ts, buildings)
	_run_post_generator("res://tools/generate_tilemaps.gd")
	_run_post_generator("res://tools/fix_outdoor_tiles.gd")
	_run_post_generator("res://tools/fix_city_tiles.gd")
	_run_post_generator("res://tools/scatter_bushes_rocks.gd")
	print_rich("[color=green]All 24 worlds & interiors generated successfully.[/color]")
	quit(0)


func _run_post_generator(script_path: String) -> void:
	var args: PackedStringArray = PackedStringArray([
		"--headless",
		"--audio-driver",
		"Dummy",
		"--path",
		ProjectSettings.globalize_path("res://"),
		"--script",
		script_path,
	])
	var output: Array = []
	var exit_code: int = OS.execute(OS.get_executable_path(), args, output, true)
	for line: Variant in output:
		print_rich(String(line).strip_edges())
	assert(exit_code == 0, "Pascaproses generator gagal (%s): kode %d" % [script_path, exit_code])


func _build_tileset() -> TileSet:
	var ts: TileSet = TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)

	ts.add_terrain_set()
	ts.set_terrain_set_mode(0, TileSet.TERRAIN_MODE_MATCH_CORNERS_AND_SIDES)
	ts.add_terrain(0)
	ts.set_terrain_name(0, 0, "Grass")
	ts.set_terrain_color(0, 0, Color(0.45, 0.78, 0.35))

	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "walkable")
	ts.set_custom_data_layer_type(0, TYPE_BOOL)

	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(1, "footstep")
	ts.set_custom_data_layer_type(1, TYPE_STRING_NAME)

	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(2, "terrain_type")
	ts.set_custom_data_layer_type(2, TYPE_STRING_NAME)

	var dirt_src: TileSetAtlasSource = TileSetAtlasSource.new()
	dirt_src.texture = MapBuilderHelper.load_res("res://assets/art/ground/gnd_dirt.png") as Texture2D
	dirt_src.texture_region_size = Vector2i(16, 16)
	ts.add_source(dirt_src, 0)
	for r: int in 8:
		for c: int in 8:
			var coords: Vector2i = Vector2i(c, r)
			dirt_src.create_tile(coords)
			var td: TileData = dirt_src.get_tile_data(coords, 0)
			td.set_custom_data("walkable", true)
			td.set_custom_data("footstep", &"dirt")
			td.set_custom_data("terrain_type", &"dirt")

	var edge_src: TileSetAtlasSource = TileSetAtlasSource.new()
	edge_src.texture = MapBuilderHelper.load_res("res://assets/art/ground/gnd_wild_sprout.png") as Texture2D
	edge_src.texture_region_size = Vector2i(16, 16)
	ts.add_source(edge_src, 1)

	var edge_sigs: Dictionary = {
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
	var bits: Array[int] = [
		TileSet.CELL_NEIGHBOR_TOP_SIDE, TileSet.CELL_NEIGHBOR_RIGHT_SIDE,
		TileSet.CELL_NEIGHBOR_BOTTOM_SIDE, TileSet.CELL_NEIGHBOR_LEFT_SIDE,
		TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER, TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER,
		TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER, TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER,
	]
	for sig: String in edge_sigs:
		var coords_list: Array = edge_sigs[sig]
		for idx: int in coords_list.size():
			var cr: Array = coords_list[idx]
			var coords: Vector2i = Vector2i(cr[0], cr[1])
			edge_src.create_tile(coords)
			var td: TileData = edge_src.get_tile_data(coords, 0)
			td.terrain_set = 0
			td.terrain = 0
			if sig == "11111111":
				td.probability = 1.0 if idx == 0 else 0.3
			for b_idx: int in 8:
				td.set_terrain_peering_bit(bits[b_idx], 0 if sig[b_idx] == "1" else -1)
			td.set_custom_data("walkable", true)
			td.set_custom_data("footstep", &"grass")
			td.set_custom_data("terrain_type", &"grass")

	var water_src: TileSetAtlasSource = TileSetAtlasSource.new()
	water_src.texture = MapBuilderHelper.load_res("res://assets/art/ground/gnd_water_sprout.png") as Texture2D
	water_src.texture_region_size = Vector2i(16, 16)
	ts.add_source(water_src, 2)
	water_src.create_tile(Vector2i(0, 0))
	water_src.set_tile_animation_columns(Vector2i(0, 0), 4)
	water_src.set_tile_animation_frames_count(Vector2i(0, 0), 4)
	water_src.set_tile_animation_speed(Vector2i(0, 0), 4.0)
	var w_td: TileData = water_src.get_tile_data(Vector2i(0, 0), 0)
	w_td.add_collision_polygon(0)
	w_td.set_collision_polygon_points(0, 0, PackedVector2Array([
		Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)
	]))
	w_td.set_custom_data("walkable", false)
	w_td.set_custom_data("footstep", &"water")
	w_td.set_custom_data("terrain_type", &"water")

	var cobble_src: TileSetAtlasSource = TileSetAtlasSource.new()
	cobble_src.texture = MapBuilderHelper.load_res("res://assets/art/ground/gnd_city_cobble.png") as Texture2D
	cobble_src.texture_region_size = Vector2i(16, 16)
	ts.add_source(cobble_src, 3)
	for r: int in 4:
		for c: int in 4:
			var c_coords: Vector2i = Vector2i(c, r)
			cobble_src.create_tile(c_coords)
			var c_td: TileData = cobble_src.get_tile_data(c_coords, 0)
			c_td.set_custom_data("walkable", true)
			c_td.set_custom_data("footstep", &"stone")
			c_td.set_custom_data("terrain_type", &"cobble")

	var sand_src: TileSetAtlasSource = TileSetAtlasSource.new()
	sand_src.texture = MapBuilderHelper.load_res("res://assets/art/ground/gnd_sand_sprout.png") as Texture2D
	sand_src.texture_region_size = Vector2i(16, 16)
	ts.add_source(sand_src, 4)
	for r: int in 4:
		for c: int in 4:
			var s_coords: Vector2i = Vector2i(c, r)
			sand_src.create_tile(s_coords)
			var s_td: TileData = sand_src.get_tile_data(s_coords, 0)
			s_td.set_custom_data("walkable", true)
			s_td.set_custom_data("footstep", &"dirt")
			s_td.set_custom_data("terrain_type", &"sand")

	return ts


func _build_all_buildings() -> Dictionary:
	var specs: Array[Array] = [
		["house_a", "res://assets/art/buildings/sp_houseA.png", Vector2(88, 42), true],
		["house_b", "res://assets/art/buildings/sp_houseB.png", Vector2(86, 42), true],
		["house_c", "res://assets/art/buildings/sp_houseC.png", Vector2(92, 42), true],
		["house_brown", "res://assets/art/buildings/sp_house_brown_cottage.png", Vector2(102, 44), true],
		["house_red", "res://assets/art/buildings/sp_house_red_cottage.png", Vector2(102, 44), true],
		["house_proto", "res://assets/art/buildings/sp_house_proto.png", Vector2(118, 46), true],
		["house_thatch", "res://assets/art/buildings/sp_house_thatch.png", Vector2(92, 42), true],
		["house_thatch_flip", "res://assets/art/buildings/sp_house_thatch.png", Vector2(92, 42), true, true],
		["house_thatch_l", "res://assets/art/buildings/sp_house_thatch_l.png", Vector2(130, 48), true],
		["house_thatch_l_flip", "res://assets/art/buildings/sp_house_thatch_l.png", Vector2(130, 48), true, true],
		["blacksmith", "res://assets/art/buildings/sp_blacksmith_forge.png", Vector2(138, 46), true],
		["blacksmith_thatch", "res://assets/art/buildings/sp_blacksmith_thatch.png", Vector2(106, 44), true],
		["well", "res://assets/art/buildings/sp_b_well.png", Vector2(32, 18), false],
		["market_stall", "res://assets/art/buildings/sp_b_i_market.png", Vector2(54, 22), false],
		["windmill", "res://assets/art/buildings/sp_b_windmill.png", Vector2(70, 32), true],
		["fountain", "res://assets/art/buildings/fountain.png", Vector2(62, 26), false],
		["gatehouse", "res://assets/art/buildings/sp_b_gatehouse.png", Vector2.ZERO, true],
		["citywall_l", "res://assets/art/buildings/sp_b_citywall_l.png", Vector2(480, 26), false],
		["citywall_r", "res://assets/art/buildings/sp_b_citywall_r.png", Vector2(480, 26), false],
		["barak_bayaran", "res://assets/art/buildings/sp_b_barakBayaran.png", Vector2(104, 42), true],
		["balai_dewan", "res://assets/art/buildings/sp_b_balaiDewan.png", Vector2(100, 56), true],
		["academy", "res://assets/art/buildings/sp_b_academy.png", Vector2(220, 44), true],
		["blades", "res://assets/art/buildings/sp_b_blades.png", Vector2(70, 32), true],
		["city_house_1", "res://assets/art/buildings/sp_b_cityHouse1.png", Vector2(66, 42), true],
		["city_house_2", "res://assets/art/buildings/sp_b_cityHouse2.png", Vector2(66, 42), true],
		["city_house_3", "res://assets/art/buildings/sp_b_cityHouse3.png", Vector2(66, 42), true],
		["city_house_4", "res://assets/art/buildings/sp_b_cityHouse4.png", Vector2(68, 42), true],
		["city_house_5", "res://assets/art/buildings/sp_b_cityHouse5.png", Vector2(68, 42), true],
		["stall_butcher", "res://assets/art/buildings/sp_b_stall_butcher.png", Vector2(96, 36), false],
		["stall_food", "res://assets/art/buildings/sp_b_stall_food.png", Vector2(96, 36), false],
		["stall_potion", "res://assets/art/buildings/sp_b_stall_potion.png", Vector2(96, 36), false],
		["stall_scroll", "res://assets/art/buildings/sp_b_stall_scroll.png", Vector2(96, 36), false],
		["stall_weapon", "res://assets/art/buildings/sp_b_stall_weapon.png", Vector2(96, 36), false],
		["gar_hall", "res://assets/art/buildings/sp_b_gar_hall.png", Vector2(196, 52), true],
		["gar_barracks", "res://assets/art/buildings/sp_b_gar_barracks.png", Vector2(184, 48), true],
		["gar_barracks2", "res://assets/art/buildings/sp_b_gar_barracks2.png", Vector2(184, 48), true],
		["gar_stable", "res://assets/art/buildings/sp_b_gar_stable.png", Vector2(174, 48), true],
		["gar_pen", "res://assets/art/buildings/sp_b_gar_pen.png", Vector2(92, 34), false],
		["acad_dorm", "res://assets/art/buildings/sp_b_acad_dorm.png", Vector2(168, 46), true],
		["acad_greenhouse", "res://assets/art/buildings/sp_b_acad_greenhouse.png", Vector2(110, 48), true],
		["acad_gate", "res://assets/art/buildings/sp_b_acad_gate.png", Vector2.ZERO, true],
		["acad_fountain", "res://assets/art/buildings/sp_b_acad_fountain.png", Vector2(52, 24), false],
		["tavern", "res://assets/art/buildings/sp_b_tavern.png", Vector2(168, 52), true],
		["noble_manor", "res://assets/art/buildings/sp_b_noble_manor.png", Vector2(164, 52), true],
		["cathedral", "res://assets/art/buildings/sp_b_cathedral.png", Vector2(108, 56), true],
		["mausoleum", "res://assets/art/buildings/sp_b_mausoleum.png", Vector2(64, 34), false],
		["mine_entrance", "res://assets/art/buildings/sp_b_mine_entrance.png", Vector2(124, 44), true],
		["prison_block", "res://assets/art/buildings/sp_b_prison_block.png", Vector2(146, 52), true],
		["camp_tent", "res://assets/art/buildings/sp_b_camp_tent.png", Vector2(66, 28), false],
		["star_pond", "res://assets/art/buildings/sp_b_star_pond.png", Vector2(110, 52), false],
		["wide_townhouse", "res://assets/art/buildings/sp_b_wide_townhouse.png", Vector2(124, 46), true],
		["wide_townhouse_flip", "res://assets/art/buildings/sp_b_wide_townhouse.png", Vector2(124, 46), true, true],
		["corner_l_house", "res://assets/art/buildings/sp_b_corner_l_house.png", Vector2(114, 46), true],
		["corner_l_house_flip", "res://assets/art/buildings/sp_b_corner_l_house.png", Vector2(114, 46), true, true],
		["industrial_row", "res://assets/art/buildings/sp_b_industrial_row.png", Vector2(132, 46), true],
		["industrial_row_flip", "res://assets/art/buildings/sp_b_industrial_row.png", Vector2(132, 46), true, true],
		["arena_hall", "res://assets/art/buildings/sp_b_arena_hall.png", Vector2(130, 44), true],
		["garden_shed", "res://assets/art/buildings/sp_b_garden_shed.png", Vector2(76, 30), true],
		["market_pavilion", "res://assets/art/buildings/sp_b_market_pavilion.png", Vector2(88, 32), false],
		["yard_pergola", "res://assets/art/buildings/sp_b_yard_pergola.png", Vector2(92, 32), false],
		["covered_well", "res://assets/art/buildings/sp_b_covered_well.png", Vector2(54, 28), true],
	]
	var scenes: Dictionary = {}
	for spec: Array in specs:
		var id: String = spec[0]
		var scene_path: String = "res://maps/buildings/%s.tscn" % id
		var do_flip: bool = bool(spec[4]) if spec.size() > 4 else false
		_save_building_scene(scene_path, id.capitalize(), spec[1], spec[2], spec[3], do_flip)
		scenes[id] = MapBuilderHelper.load_res(scene_path) as PackedScene

	var atlas_specs: Array[Array] = [
		["city_basic_townhouse", "res://assets/art/buildings/sp_city_buildings_basic.png", Rect2(0, 0, 192, 192), Vector2(100, 40), true],
		["city_basic_shop", "res://assets/art/buildings/sp_city_buildings_basic.png", Rect2(192, 0, 192, 192), Vector2(112, 40), true],
		["city_basic_warehouse", "res://assets/art/buildings/sp_city_buildings_basic.png", Rect2(0, 192, 192, 192), Vector2(140, 46), true],
		["city_basic_stable", "res://assets/art/buildings/sp_city_buildings_basic.png", Rect2(192, 192, 192, 192), Vector2(148, 46), true],
		["city_service_inn", "res://assets/art/buildings/sp_city_buildings_services.png", Rect2(0, 0, 192, 192), Vector2(130, 44), true],
		["city_service_bakery", "res://assets/art/buildings/sp_city_buildings_services.png", Rect2(192, 0, 192, 192), Vector2(126, 42), true],
		["city_service_apothecary", "res://assets/art/buildings/sp_city_buildings_services.png", Rect2(0, 192, 192, 192), Vector2(116, 42), true],
		["city_service_carpenter", "res://assets/art/buildings/sp_city_buildings_services.png", Rect2(192, 192, 192, 192), Vector2(138, 46), true],
		["city_academy_main", "res://assets/art/buildings/sp_city_academy_kit.png", Rect2(0, 0, 288, 288), Vector2(230, 48), true],
		["city_academy_library", "res://assets/art/buildings/sp_city_academy_kit.png", Rect2(288, 0, 288, 288), Vector2(244, 46), true],
		["city_academy_dorm", "res://assets/art/buildings/sp_city_academy_kit.png", Rect2(0, 288, 288, 288), Vector2(204, 44), true],
		["city_academy_gate", "res://assets/art/buildings/sp_city_academy_kit.png", Rect2(288, 288, 288, 288), Vector2.ZERO, true],
	]
	for spec: Array in atlas_specs:
		var id: String = spec[0]
		var scene_path: String = "res://maps/buildings/%s.tscn" % id
		_save_atlas_building_scene(scene_path, id.capitalize(), spec[1], spec[2], spec[3], spec[4])
		scenes[id] = MapBuilderHelper.load_res(scene_path) as PackedScene

	var fountain_id: String = "city_fountain_landmark"
	var fountain_path: String = "res://maps/buildings/%s.tscn" % fountain_id
	_save_animated_fountain_scene(fountain_path)
	scenes[fountain_id] = MapBuilderHelper.load_res(fountain_path) as PackedScene
	scenes["city_founder_statue"] = MapBuilderHelper.load_res("res://maps/buildings/city_founder_statue.tscn") as PackedScene
	for layered_key: String in [
		"layered_stall_food", "layered_stall_weapon", "layered_stall_butcher",
		"layered_stall_scroll", "layered_stall_potion", "layered_market_pavilion", "layered_village_ranch",
	]:
		var layered_ps: PackedScene = MapBuilderHelper.load_res("res://maps/buildings/%s.tscn" % layered_key) as PackedScene
		if layered_ps != null:
			scenes[layered_key] = layered_ps
	return scenes


func _load_existing_buildings() -> Dictionary:
	var scenes: Dictionary = {}
	var dir: DirAccess = DirAccess.open("res://maps/buildings")
	if dir == null:
		return scenes
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while fname != "":
		if not dir.current_is_dir() and fname.ends_with(".tscn"):
			var key: String = fname.get_basename()
			var ps: PackedScene = MapBuilderHelper.load_res("res://maps/buildings/" + fname) as PackedScene
			if ps != null:
				scenes[key] = ps
		fname = dir.get_next()
	dir.list_dir_end()
	return scenes


func _save_building_scene(
	save_path: String,
	node_name: String,
	tex_path: String,
	col_sz: Vector2,
	has_fade: bool,
	flip_h: bool = false
) -> void:
	var root: StaticBody2D = StaticBody2D.new()
	root.name = node_name
	root.collision_layer = 1
	root.collision_mask = 0
	root.set_script(MapBuilderHelper.BUILDING_SCRIPT)

	var tex: Texture2D = MapBuilderHelper.load_res(tex_path) as Texture2D
	var h: float = float(tex.get_height())
	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = tex
	spr.flip_h = flip_h
	spr.offset = Vector2(0.0, -h * 0.5)
	root.add_child(spr)
	spr.owner = root

	if col_sz != Vector2.ZERO:
		var col: CollisionShape2D = CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var rect: RectangleShape2D = RectangleShape2D.new()
		rect.size = col_sz
		col.shape = rect
		col.position = Vector2(0.0, -col_sz.y * 0.5 - 2.0)
		root.add_child(col)
		col.owner = root

	if has_fade:
		var fade_area: Area2D = Area2D.new()
		fade_area.name = "FadeArea"
		fade_area.collision_layer = 0
		fade_area.collision_mask = 2
		root.add_child(fade_area)
		fade_area.owner = root

		var fcol: CollisionShape2D = CollisionShape2D.new()
		fcol.name = "CollisionShape2D"
		var frect: RectangleShape2D = RectangleShape2D.new()
		var fw: float = maxf(64.0, col_sz.x + 12.0) if col_sz != Vector2.ZERO else float(tex.get_width()) * 0.8
		var fh: float = maxf(36.0, h - col_sz.y - 8.0)
		frect.size = Vector2(fw, fh)
		fcol.shape = frect
		fcol.position = Vector2(0.0, -col_sz.y - frect.size.y * 0.5 - 4.0)
		fade_area.add_child(fcol)
		fcol.owner = root

	MapBuilderHelper.save_scene(root, save_path)


func _save_atlas_building_scene(
	save_path: String,
	node_name: String,
	atlas_path: String,
	region: Rect2,
	col_sz: Vector2,
	has_fade: bool
) -> void:
	var atlas: Texture2D = MapBuilderHelper.load_res(atlas_path) as Texture2D
	var tex: AtlasTexture = AtlasTexture.new()
	tex.atlas = atlas
	tex.region = region

	var root: StaticBody2D = StaticBody2D.new()
	root.name = node_name
	root.collision_layer = 1
	root.collision_mask = 0
	root.set_script(MapBuilderHelper.BUILDING_SCRIPT)

	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = tex
	spr.offset = Vector2(0.0, -region.size.y * 0.5)
	root.add_child(spr)
	spr.owner = root

	if col_sz != Vector2.ZERO:
		var col: CollisionShape2D = CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var rect: RectangleShape2D = RectangleShape2D.new()
		rect.size = col_sz
		col.shape = rect
		col.position = Vector2(0.0, -col_sz.y * 0.5 - 2.0)
		root.add_child(col)
		col.owner = root

	if has_fade:
		var fade_area: Area2D = Area2D.new()
		fade_area.name = "FadeArea"
		fade_area.collision_layer = 0
		fade_area.collision_mask = 2
		root.add_child(fade_area)
		fade_area.owner = root

		var fcol: CollisionShape2D = CollisionShape2D.new()
		fcol.name = "CollisionShape2D"
		var frect: RectangleShape2D = RectangleShape2D.new()
		var fw: float = maxf(64.0, col_sz.x + 12.0) if col_sz != Vector2.ZERO else region.size.x * 0.8
		var fh: float = maxf(36.0, region.size.y - col_sz.y - 8.0)
		frect.size = Vector2(fw, fh)
		fcol.shape = frect
		fcol.position = Vector2(0.0, -col_sz.y - frect.size.y * 0.5 - 4.0)
		fade_area.add_child(fcol)
		fcol.owner = root

	MapBuilderHelper.save_scene(root, save_path)


func _save_animated_fountain_scene(save_path: String) -> void:
	var atlas: Texture2D = MapBuilderHelper.load_res(
		"res://assets/art/buildings/sp_city_landmark_fountain_flowers_anim.png"
	) as Texture2D
	var frames: SpriteFrames = SpriteFrames.new()
	frames.set_animation_loop(&"default", true)
	frames.set_animation_speed(&"default", 8.0)
	for frame_index: int in 4:
		var tex: AtlasTexture = AtlasTexture.new()
		tex.atlas = atlas
		tex.region = Rect2(frame_index * 192, 0, 192, 192)
		frames.add_frame(&"default", tex)

	var root: StaticBody2D = StaticBody2D.new()
	root.name = "City Fountain Landmark"
	root.collision_layer = 1
	root.collision_mask = 0

	var spr: AnimatedSprite2D = AnimatedSprite2D.new()
	spr.name = "AnimatedSprite2D"
	spr.sprite_frames = frames
	spr.animation = &"default"
	spr.autoplay = &"default"
	spr.offset = Vector2(0.0, -96.0)
	root.add_child(spr)
	spr.owner = root

	var col: CollisionShape2D = CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(154.0, 58.0)
	col.shape = rect
	col.position = Vector2(0.0, -33.0)
	root.add_child(col)
	col.owner = root

	MapBuilderHelper.save_scene(root, save_path)


func _build_interiors(ts: TileSet) -> void:
	build_village_interiors(ts)


static func build_village_interiors(ts: TileSet) -> void:
	# 1. Home (home_bg.png: 320x224 ber-3-layer Floor/Walls/Props)
	_build_image_room("res://maps/interiors/home.tscn", "Home", "res://assets/art/interior/layered/home_bg.png", false,
		320, 224, Vector2(160, 188), Vector2(160, 214), &"from_home",
		[
			Rect2(28, 56, 38, 16), Rect2(124, 56, 38, 16),
			Rect2(244, 78, 22, 22), Rect2(268, 72, 32, 44),
			Rect2(34, 104, 76, 46), Rect2(24, 182, 38, 22),
			Rect2(124, 184, 16, 20), Rect2(280, 180, 16, 22),
		],
		143, 177, 206, Vector2(260, 104), Vector2(86, 78), &"home_c1", &"bread_mila", 1, 15, "", "", "")

	# 2. Inn — Aula Kedai & Penginapan Daun Emas (480x320 ber-3-layer)
	build_village_inn_scene()

	# 3. Elder Home (elderhome_bg.png: 320x224 ber-3-layer Floor/Walls/Props)
	_build_image_room("res://maps/interiors/elderhome.tscn", "ElderHome", "res://assets/art/interior/layered/elderhome_bg.png", false,
		320, 224, Vector2(160, 188), Vector2(160, 214), &"from_elderhome",
		[
			Rect2(26, 56, 38, 16), Rect2(74, 56, 36, 16), Rect2(212, 56, 36, 16),
			Rect2(268, 74, 32, 44), Rect2(106, 100, 104, 48),
			Rect2(34, 142, 36, 28), Rect2(26, 182, 16, 22), Rect2(258, 182, 36, 22),
		],
		143, 177, 206, Vector2.ZERO, Vector2(160, 78), &"elder_c1", &"ether", 2, 45, "", "", "")

	# 4. Lina Home (linahome_bg.png: 320x224 ber-3-layer Floor/Walls/Props)
	_build_image_room("res://maps/interiors/linahome.tscn", "LinaHome", "res://assets/art/interior/layered/linahome_bg.png", false,
		320, 224, Vector2(160, 188), Vector2(160, 214), &"from_linahome",
		[
			Rect2(24, 56, 72, 30), Rect2(224, 56, 34, 16), Rect2(268, 70, 32, 44),
			Rect2(114, 116, 92, 44), Rect2(24, 146, 16, 18), Rect2(24, 178, 36, 24),
			Rect2(278, 180, 16, 22),
		],
		143, 177, 206, Vector2.ZERO, Vector2.ZERO, &"", &"", 0, 0,
		"BuWulan", "npc_mom_name", "res://assets/art/npc/npc_mom.png", Vector2(160, 96), "res://data/dialogues/mom_greet.tres")

	# 5. Kuil Penjaga Cahaya (temple_bg.png: 320x256 ber-3-layer Floor/Walls/Props)
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("Temple", ts, 20, 16)
	var root: Node2D = m["root"]
	var dirt: TileMapLayer = m["dirt"]
	var grass: TileMapLayer = m["grass"]
	var sand: TileMapLayer = m["sand"]
	var water: TileMapLayer = m["water"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.5)
	dirt.queue_free()
	grass.queue_free()
	sand.queue_free()
	water.queue_free()
	if root.has_node("GroundSprite"):
		root.get_node("GroundSprite").queue_free()

	var t_bg_dark: ColorRect = ColorRect.new()
	t_bg_dark.name = "Backdrop"
	t_bg_dark.color = Color(0.094, 0.059, 0.055, 1.0)
	t_bg_dark.position = Vector2(-240, -160)
	t_bg_dark.size = Vector2(800, 576)
	t_bg_dark.z_index = -5
	root.add_child(t_bg_dark)
	t_bg_dark.owner = root

	var t_bg: Sprite2D = Sprite2D.new()
	t_bg.name = "RoomBg"
	t_bg.texture = MapBuilderHelper.load_res("res://assets/art/interior/layered/temple_bg.png") as Texture2D
	t_bg.centered = false
	t_bg.z_index = -2
	root.add_child(t_bg)
	t_bg.owner = root

	var altar: LuminaCrystalRig = LuminaCrystalRig.new()
	altar.name = "LuminaCrystalAltar"
	altar.position = Vector2(160, 96)
	altar.show_pedestal = true
	altar.interactive_altar = true
	ysorted.add_child(altar)
	altar.owner = root

	MapBuilderHelper.add_npc(ysorted, root, "PendetaElian", "npc_priest_name", "res://assets/art/npc/npc_sheet_tp1.png", "res://data/dialogues/priest_greet.tres", Vector2(215, 130), "left")
	MapBuilderHelper.add_chest(ysorted, root, "TempleChest", &"temple_c1", &"crystal_sword", 1, 80, Vector2(96, 135))
	MapBuilderHelper.add_borders(root, [
		Rect2(0, 0, 320, 62), Rect2(0, 0, 16, 256), Rect2(304, 0, 16, 256),
		Rect2(0, 240, 140, 20), Rect2(180, 240, 140, 20),
		Rect2(24, 58, 30, 18), Rect2(266, 58, 30, 18),
		Rect2(104, 72, 14, 24), Rect2(202, 72, 14, 24),
		Rect2(44, 164, 62, 12), Rect2(44, 190, 62, 12),
		Rect2(214, 164, 62, 12), Rect2(214, 190, 62, 12),
		Rect2(114, 208, 14, 24), Rect2(192, 208, 14, 24),
	])
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(160, 206))
	MapBuilderHelper.add_portal(root, "ToLake", Vector2(160, 244), "res://maps/lake.tscn", &"from_temple", Vector2(44, 18))
	MapBuilderHelper.save_scene(root, "res://maps/interiors/temple.tscn")


func _build_village_inn() -> void:
	build_village_inn_scene()


static func build_village_inn_scene() -> void:
	var root: Node2D = Node2D.new()
	root.name = "Inn"
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.25)
	root.set_meta("map_bounds", Rect2i(0, 0, 480, 320))

	var backdrop: ColorRect = ColorRect.new()
	backdrop.name = "Backdrop"
	backdrop.color = Color(0.094, 0.059, 0.055, 1.0)
	backdrop.position = Vector2(-240.0, -160.0)
	backdrop.size = Vector2(960.0, 640.0)
	backdrop.z_index = -5
	root.add_child(backdrop)
	backdrop.owner = root

	# Layer 1: Latar Interior Kedai Makan Desa Imagen Pixel-Clean (480x320, 0 #000000, 0 semi-alpha)
	var bg: Sprite2D = Sprite2D.new()
	bg.name = "RoomShell"
	var shell_path: String = "res://assets/art/interior/tavern/tavern_imagen_bg.png"
	bg.texture = ResourceLoader.load(shell_path) as Texture2D
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.centered = false
	bg.z_index = -2
	root.add_child(bg)
	bg.owner = root

	# Layer 2: NPC & Irisan Y-Sort Konter Saji + Titik Duduk SeatInteractable
	var ysorted: Node2D = Node2D.new()
	ysorted.name = "YSorted"
	ysorted.y_sort_enabled = true
	root.add_child(ysorted)
	ysorted.owner = root

	# Pemilik kedai (Bu Rina / Penduduk Desa) berdiri alami di balik konter saji
	MapBuilderHelper.add_npc(
		ysorted, root, "BuRina", "npc_inn_name",
		"res://assets/art/npc/npc_inn.png",
		"res://data/dialogues/inn_greet.tres",
		Vector2(232, 86), "down"
	)

	# Irisan Y-Sort bagian depan konter saji (y=118) agar kaki BuRina (y=86) tertutup alami di balik konter
	var bar_ov: Sprite2D = Sprite2D.new()
	bar_ov.name = "BarFrontOverlay"
	var ov_path: String = "res://assets/art/interior/tavern/tavern_imagen_counter_overlay.png"
	bar_ov.texture = ResourceLoader.load(ov_path) as Texture2D
	bar_ov.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bar_ov.position = Vector2(231.0, 118.0)
	bar_ov.offset = Vector2(0.0, -19.0)
	ysorted.add_child(bar_ov)
	bar_ov.owner = root

	# Titik duduk SeatInteractable di 2 stool konter & bangku/kursi utama ruang makan
	var seat_script: Script = ResourceLoader.load("res://systems/world/seat_interactable.gd") as Script
	var inn_seats: Array[Dictionary] = [
		{"name": "CounterStool_1", "pos": Vector2(211.0, 124.0), "dir": "up"},
		{"name": "CounterStool_2", "pos": Vector2(279.0, 124.0), "dir": "up"},
		{"name": "SeatLeftBenchS", "pos": Vector2(50.0, 222.0), "dir": "up"},
		{"name": "SeatCenterLW", "pos": Vector2(133.0, 198.0), "dir": "right"},
		{"name": "SeatCenterLE", "pos": Vector2(184.0, 198.0), "dir": "left"},
		{"name": "SeatCenterLE2", "pos": Vector2(184.0, 270.0), "dir": "left"},
		{"name": "SeatCenterRW", "pos": Vector2(313.0, 198.0), "dir": "right"},
		{"name": "SeatCenterRE", "pos": Vector2(364.0, 198.0), "dir": "left"},
		{"name": "SeatCenterRW2", "pos": Vector2(313.0, 270.0), "dir": "right"},
		{"name": "SeatRoundNE", "pos": Vector2(402.0, 200.0), "dir": "right"},
	]
	for s_cfg: Dictionary in inn_seats:
		var seat: Area2D = Area2D.new()
		seat.name = str(s_cfg["name"])
		seat.collision_layer = 64
		seat.collision_mask = 0
		seat.position = s_cfg["pos"] as Vector2
		seat.set_script(seat_script)
		var dir_str: String = str(s_cfg["dir"])
		var face_v: Vector2 = Vector2.DOWN
		match dir_str:
			"up":
				face_v = Vector2.UP
			"left":
				face_v = Vector2.LEFT
			"right":
				face_v = Vector2.RIGHT
		seat.set(&"seat_facing", face_v)
		ysorted.add_child(seat)
		seat.owner = root
		var sc: CollisionShape2D = CollisionShape2D.new()
		sc.name = "CollisionShape2D"
		var csh: CircleShape2D = CircleShape2D.new()
		csh.radius = 14.0
		sc.shape = csh
		seat.add_child(sc)
		sc.owner = root

	# Tabrakan dinding, dapur terbuka (x=68..108), konter, tangga/balkon, meja, & prop sudut sesuai grid 480x320
	MapBuilderHelper.add_borders(root, [
		# Dinding luar keliling
		Rect2(0, 0, 480, 18),
		Rect2(0, 0, 18, 304),
		Rect2(462, 0, 18, 304),
		Rect2(0, 294, 223, 26),
		Rect2(257, 294, 223, 26),
		# Dapur kiri atas (bukaan pintu di x=68..108)
		Rect2(16, 16, 134, 64),
		Rect2(16, 98, 52, 22),
		Rect2(108, 98, 52, 22),
		Rect2(18, 136, 44, 24),
		Rect2(114, 134, 34, 26),
		# Belakang konter (lemari & tong tepi) + Konter Saji utama + 2 tong kiri konter
		Rect2(158, 16, 162, 58),
		Rect2(159, 92, 144, 24),
		Rect2(160, 116, 18, 30),
		# Zona tangga, balkon, papan tempelan, & prop kanan atas
		Rect2(322, 16, 142, 134),
		# Meja-meja ruang makan & prop sudut
		Rect2(22, 180, 57, 36),
		Rect2(42, 246, 34, 32),
		Rect2(142, 174, 34, 48),
		Rect2(142, 246, 34, 48),
		Rect2(322, 174, 34, 48),
		Rect2(322, 246, 34, 48),
		Rect2(410, 184, 34, 30),
		Rect2(406, 246, 34, 30),
		Rect2(20, 274, 20, 20),
		Rect2(188, 274, 18, 20),
		Rect2(278, 268, 22, 26),
		Rect2(438, 212, 22, 24),
		Rect2(438, 272, 22, 22),
	])

	var spawns: Node2D = Node2D.new()
	spawns.name = "SpawnPoints"
	root.add_child(spawns)
	spawns.owner = root
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(240, 274))
	MapBuilderHelper.add_portal(root, "ToVillage", Vector2(240, 304), "res://maps/village.tscn", &"from_inn", Vector2(36, 18))
	MapBuilderHelper.save_scene(root, "res://maps/interiors/inn.tscn")


static func _build_image_room(
	save_path: String,
	node_name: String,
	bg_path: String,
	flip_h: bool,
	w: int,
	h: int,
	entry_pos: Vector2,
	exit_pos: Vector2,
	village_spawn: StringName,
	solid_rects: Array[Rect2],
	dl: int,
	dr: int,
	fb: int,
	bed_pos: Vector2,
	chest_pos: Vector2,
	chest_id: StringName,
	chest_item: StringName,
	chest_qty: int,
	chest_gold: int,
	npc_node: String,
	npc_key: String,
	npc_tex: String,
	npc_pos: Vector2 = Vector2.ZERO,
	npc_dlg: String = ""
) -> void:
	var root: Node2D = Node2D.new()
	root.name = node_name
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.45 if w >= 280 else 2.0)
	root.set_meta("map_bounds", Rect2i(0, 0, w, h))

	var bg_dark: ColorRect = ColorRect.new()
	bg_dark.name = "Backdrop"
	bg_dark.color = Color(0.05, 0.03, 0.03, 1.0)
	bg_dark.position = Vector2(-240, -160)
	bg_dark.size = Vector2(w + 480, h + 320)
	bg_dark.z_index = -5
	root.add_child(bg_dark)
	bg_dark.owner = root

	var bg: Sprite2D = Sprite2D.new()
	bg.name = "RoomBg"
	bg.texture = MapBuilderHelper.load_res(bg_path) as Texture2D
	bg.centered = false
	bg.flip_h = flip_h
	bg.z_index = -2
	root.add_child(bg)
	bg.owner = root

	var ysorted: Node2D = Node2D.new()
	ysorted.name = "YSorted"
	ysorted.y_sort_enabled = true
	root.add_child(ysorted)
	ysorted.owner = root

	if bed_pos != Vector2.ZERO:
		MapBuilderHelper.add_bed(root, "BedInteract", bed_pos)
	if chest_pos != Vector2.ZERO and not String(chest_id).is_empty():
		MapBuilderHelper.add_chest(ysorted, root, "RoomChest", chest_id, chest_item, chest_qty, chest_gold, chest_pos)
	if not npc_node.is_empty():
		MapBuilderHelper.add_npc(ysorted, root, npc_node, npc_key, npc_tex, npc_dlg, npc_pos, "down")

	var top_wall_h: int = 62 if w >= 280 else 42
	var side_wall_w: int = 16 if w >= 280 else 10
	var walls: Array[Rect2] = [
		Rect2(0, 0, w, top_wall_h), Rect2(0, 0, side_wall_w, h), Rect2(w - side_wall_w, 0, side_wall_w, h),
		Rect2(0, fb, dl, h - fb), Rect2(dr, fb, w - dr, h - fb),
	]
	walls.append_array(solid_rects)
	MapBuilderHelper.add_borders(root, walls)

	var spawns: Node2D = Node2D.new()
	spawns.name = "SpawnPoints"
	root.add_child(spawns)
	spawns.owner = root
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", entry_pos)
	if save_path.ends_with("/home.tscn"):
		MapBuilderHelper.add_spawn(spawns, root, "FromGallery", &"from_gallery", Vector2(254, 72))

	MapBuilderHelper.add_portal(root, "ToVillage", exit_pos, "res://maps/village.tscn", village_spawn, Vector2(dr - dl, 16))
	MapBuilderHelper.save_scene(root, save_path)


func _add_fence_h(ysorted: Node2D, root: Node, prefix: String, x_start: float, x_end: float, y: float) -> void:
	var x: float = x_start
	var idx: int = 0
	while x <= x_end:
		MapBuilderHelper.add_prop(ysorted, root, "%sH_%d" % [prefix, idx], "res://assets/art/props/gpt_city_fence.png", Vector2(x, y), Vector2(40, 10))
		x += 40.0
		idx += 1
	if x - 40.0 < x_end - 8.0:
		MapBuilderHelper.add_prop(ysorted, root, "%sH_%d" % [prefix, idx], "res://assets/art/props/gpt_city_fence.png", Vector2(x_end, y), Vector2(40, 10))


func _add_fence_v(ysorted: Node2D, root: Node, prefix: String, x: float, y_start: float, y_end: float) -> void:
	var y: float = y_start
	var idx: int = 0
	while y <= y_end:
		MapBuilderHelper.add_prop(ysorted, root, "%sV_%d" % [prefix, idx], "res://assets/art/props/prop_wood_fence_v.png", Vector2(x, y), Vector2(10, 24))
		y += 24.0
		idx += 1
	if y - 24.0 < y_end - 6.0:
		MapBuilderHelper.add_prop(ysorted, root, "%sV_%d" % [prefix, idx], "res://assets/art/props/prop_wood_fence_v.png", Vector2(x, y_end), Vector2(10, 24))


func _build_village_map(ts: TileSet, buildings: Dictionary) -> void:
	var cols: int = 64
	var rows: int = 63
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("Village", ts, cols, rows)
	var root: Node2D = m["root"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]

	MapBuilderHelper.build_ground_from_custom_png(m, &"village", &"village", false)

	# Pagar kayu mengelilingi 3 petak ladang (1 di Timur Laut menghadap barat ke jalan NE, 2 kanan terbuka)
	_add_fence_h(ysorted, root, "FarmFenceW_N", 926.0, 980.0, 250.0)
	_add_fence_h(ysorted, root, "FarmFenceW_S", 926.0, 980.0, 374.0)
	_add_fence_v(ysorted, root, "FarmFenceW_R", 998.0, 256.0, 368.0)
	# Sisi kiri ladang timur laut dibuka di tengah (y=276..348) sebagai gerbang masuk Pak Darto & pemain
	MapBuilderHelper.add_prop(ysorted, root, "FarmFenceW_LV_0", "res://assets/art/props/prop_wood_fence_v.png", Vector2(904.0, 260.0), Vector2(10, 24))
	MapBuilderHelper.add_prop(ysorted, root, "FarmFenceW_LV_4", "res://assets/art/props/prop_wood_fence_v.png", Vector2(904.0, 364.0), Vector2(10, 24))
	_add_fence_h(ysorted, root, "FarmFenceE1_N", 796.0, 948.0, 586.0)
	_add_fence_h(ysorted, root, "FarmFenceE1_S", 796.0, 948.0, 678.0)
	_add_fence_h(ysorted, root, "FarmFenceE2_N", 796.0, 948.0, 698.0)
	_add_fence_h(ysorted, root, "FarmFenceE2_S", 796.0, 948.0, 790.0)

	# Layer tanah garap modular (FarmSoil TileMapLayer 16x16) + tanaman sayur/gandum terpisah per petak
	var farm_ts: TileSet = TileSet.new()
	farm_ts.tile_size = Vector2i(16, 16)
	var farm_src: TileSetAtlasSource = TileSetAtlasSource.new()
	farm_src.texture = MapBuilderHelper.load_res("res://assets/art/ground/farm_soil_tiles.png") as Texture2D
	farm_src.texture_region_size = Vector2i(16, 16)
	for fy: int in 3:
		for fx: int in 3:
			farm_src.create_tile(Vector2i(fx, fy))
	farm_ts.add_source(farm_src, 0)
	var farm_layer: TileMapLayer = TileMapLayer.new()
	farm_layer.name = "FarmSoil"
	farm_layer.tile_set = farm_ts
	farm_layer.z_index = -4
	root.add_child(farm_layer)
	farm_layer.owner = root
	var farm_beds: Array[Array] = [
		[57, 16, 61, 22, "west"],
		[50, 37, 58, 41, "east1"],
		[50, 44, 58, 48, "east2"],
	]
	for bed: Array in farm_beds:
		var bx0: int = int(bed[0])
		var by0: int = int(bed[1])
		var bx1: int = int(bed[2])
		var by1: int = int(bed[3])
		var btag: String = str(bed[4])
		for cy: int in range(by0, by1 + 1):
			for cx: int in range(bx0, bx1 + 1):
				var ax: int = 0 if cx == bx0 else (2 if cx == bx1 else 1)
				var ay: int = 0 if cy == by0 else (2 if cy == by1 else 1)
				farm_layer.set_cell(Vector2i(cx, cy), 0, Vector2i(ax, ay))
				var crop_tex: String = "res://assets/art/props/crop_cabbage.png"
				if btag == "west":
					crop_tex = "res://assets/art/props/crop_carrot.png" if (cy % 2 == 0) else "res://assets/art/props/crop_cabbage.png"
				elif btag == "east1":
					crop_tex = "res://assets/art/props/crop_wheat.png" if cx >= bx0 + 5 else "res://assets/art/props/crop_cabbage.png"
				else:
					crop_tex = "res://assets/art/props/crop_wheat.png" if cx >= bx0 + 5 else "res://assets/art/props/crop_carrot.png"
				MapBuilderHelper.add_scaled_prop(ysorted, root, "Crop_%s_%d_%d" % [btag, cx, cy], crop_tex, Vector2(cx * 16 + 8, cy * 16 + 15), 1.0, Vector2.ZERO, -1)

	# Tangga kayu-batu 1:1 (48x28, scale 1.0) di 4 batas elevasi nyata, sejajar tinggi 100% dengan tembok batu (28 px)
	var st_pos: Array[Vector2] = [
		Vector2(512, 68), Vector2(846, 178), Vector2(512, 966), Vector2(824, 876),
	]
	for st_i: int in 4:
		MapBuilderHelper.add_prop(ysorted, root, "VillageStairs_%d" % st_i, "res://assets/art/props/village_stairs.png", st_pos[st_i], Vector2.ZERO, -1)
		MapBuilderHelper.add_stair_zone(ysorted, root, "VillageStairZone_%d" % st_i, st_pos[st_i] + Vector2(0.0, -14.0), Vector2(28.0, 26.0), 4, &"wood", 2.0)

	# Tebing batu rendah berlumut menyambung rapat mengapit kiri-kanan tangga tanpa celah (overlap 3 px ke pipi batu tangga)
	var sw_pos: Array[Vector2] = [
		# Tebing Utara (mengapit tangga x=512, y=68)
		Vector2(159, 68), Vector2(219, 68), Vector2(279, 68), Vector2(339, 68), Vector2(399, 68), Vector2(459, 68),
		Vector2(565, 68), Vector2(625, 68), Vector2(685, 68),
		# Teras Pohon Keramat NE (mengapit tangga x=846, y=178; ujung memakai sudut siku 90 derajat)
		Vector2(760, 178), Vector2(793, 178), Vector2(899, 178), Vector2(959, 178),
		# Tebing Selatan (mengapit tangga x=512, y=966 lalu berbelok siku naik ke Tebing Tenggara)
		Vector2(119, 966), Vector2(179, 966), Vector2(239, 966), Vector2(299, 966), Vector2(359, 966), Vector2(399, 966), Vector2(459, 966),
		Vector2(565, 966), Vector2(625, 966), Vector2(685, 966), Vector2(735, 966),
		# Tebing Tenggara (kanan tangga x=824, y=876)
		Vector2(877, 876), Vector2(937, 876), Vector2(997, 876),
	]
	for sw_i: int in sw_pos.size():
		MapBuilderHelper.add_prop(ysorted, root, "VillageStoneWall_%d" % sw_i, "res://assets/art/props/village_stone_wall_h.png", sw_pos[sw_i], Vector2(62, 14))
	# Pengapit kiri tangga Tenggara (40x28 px) menyatu tepat dari sudut belokan vertikal x=777 ke pipi tangga x=800..809
	MapBuilderHelper.add_prop(ysorted, root, "VillageStoneWallSE_L", "res://assets/art/props/village_stone_wall_short.png", Vector2(789, 876), Vector2(38, 14))

	# Sudut siku 90 derajat (24x28) + sisi tebing vertikal rapat (16x60) di Teras Timur Laut & sambungan Selatan->Tenggara
	MapBuilderHelper.add_prop(ysorted, root, "VillageCliffCornerL", "res://assets/art/props/village_stone_wall_corner.png", Vector2(722, 178), Vector2(22, 22))
	var cl_n: Node = ysorted.get_node_or_null("VillageCliffCornerL")
	if cl_n != null:
		var sp_cl: Sprite2D = cl_n.get_node_or_null("Sprite2D") as Sprite2D
		if sp_cl != null:
			sp_cl.flip_h = true
	MapBuilderHelper.add_prop(ysorted, root, "VillageCliffCornerR", "res://assets/art/props/village_stone_wall_corner.png", Vector2(997, 178), Vector2(22, 22))
	MapBuilderHelper.add_prop(ysorted, root, "VillageCliffCornerSE", "res://assets/art/props/village_stone_wall_corner.png", Vector2(773, 966), Vector2(22, 22))

	var sv_pos: Array[Vector2] = [
		Vector2(718, 152), Vector2(718, 96), Vector2(718, 40),
		Vector2(1001, 152), Vector2(1001, 96), Vector2(1001, 40),
		Vector2(777, 942), Vector2(777, 934),
	]
	for sv_i: int in sv_pos.size():
		var sv_z: int = -1 if sv_i >= 6 else 0
		MapBuilderHelper.add_prop(ysorted, root, "VillageCliffSide_%d" % sv_i, "res://assets/art/props/village_stone_wall_v.png", sv_pos[sv_i], Vector2(14, 58), sv_z)
		if sv_i >= 3:
			var sv_n: Node = ysorted.get_node_or_null("VillageCliffSide_%d" % sv_i)
			if sv_n != null:
				var sp_v: Sprite2D = sv_n.get_node_or_null("Sprite2D") as Sprite2D
				if sp_v != null:
					sp_v.flip_h = true

	# 6 Bangunan 4-Layer Skala Full Arch (`LayeredBuilding`) di peta 1024x1008
	var b_placements: Array[Array] = [
		["VillageRanch", "layered_village_ranch", Vector2(260, 318)],
		["HouseSouth", "layered_house_cottage", Vector2(146, 580)],
		["HouseLastri", "layered_house_cottage_flip", Vector2(374, 580)],
		["Inn", "layered_house_arka_flip", Vector2(700, 468)],
		["HouseArka", "layered_house_arka", Vector2(324, 916)],
		["HouseEast", "layered_house_cottage_flip", Vector2(652, 856)],
	]
	for bp: Array in b_placements:
		var b_inst: Node2D = (buildings[bp[1]] as PackedScene).instantiate() as Node2D
		b_inst.name = bp[0]
		b_inst.position = bp[2]
		ysorted.add_child(b_inst)
		b_inst.owner = root

	# Pepohonan klaster organik (bebas dari jalan, teras, & seluruh atap/teras 7 rumah Full Arch)
	var tree_placements: Array[Array] = [
		# Teras Pohon Keramat Timur Laut (klaster rimbun)
		[Vector2(822, 114), "big"], [Vector2(860, 108), "big"], [Vector2(898, 114), "big"],
		[Vector2(972, 82), "tall"], [Vector2(978, 160), "big"],
		# Tepi Utara (di luar tebing & bebas VillageRanch)
		[Vector2(22, 96), "big"], [Vector2(116, 48), "big"], [Vector2(236, 48), "big"],
		[Vector2(594, 72), "big"], [Vector2(652, 46), "big"], [Vector2(708, 116), "tall"],
		# Tepi Barat & Barat Daya
		[Vector2(22, 320), "big"], [Vector2(22, 566), "big"], [Vector2(72, 940), "big"],
		[Vector2(136, 920), "big"], [Vector2(206, 994), "tall"], [Vector2(660, 994), "big"],
		# Tepi Timur & Tenggara
		[Vector2(984, 486), "big"], [Vector2(984, 624), "tall"],
		[Vector2(984, 796), "big"], [Vector2(898, 956), "big"], [Vector2(968, 944), "big"],
	]
	for idx: int in tree_placements.size():
		var tp: Array = tree_placements[idx]
		MapBuilderHelper.add_tree(ysorted, root, "Tree_%d" % idx, tp[0], tp[1])

	# Semak berbunga (acad_bush_flower.png) di sekitar plaza & tepi jalan
	for b_idx: int in 10:
		var bp_list: Array[Vector2] = [
			Vector2(552, 212), Vector2(900, 216), Vector2(332, 162), Vector2(258, 464),
			Vector2(556, 550), Vector2(674, 590), Vector2(214, 916), Vector2(746, 878),
			Vector2(112, 866), Vector2(556, 942),
		]
		MapBuilderHelper.add_nature_prop(ysorted, root, "VillageFlowerBush_%d" % b_idx, "bush_flower", bp_list[b_idx])

	MapBuilderHelper.add_prop(ysorted, root, "BenchPlazaN", "res://assets/art/props/benchWood.png", Vector2(590, 476), Vector2(26, 8))
	MapBuilderHelper.add_prop(ysorted, root, "BenchPlazaE", "res://assets/art/props/benchWood.png", Vector2(576, 878), Vector2(26, 8))
	MapBuilderHelper.add_prop(ysorted, root, "BenchMarket", "res://assets/art/props/benchWood.png", Vector2(704, 562), Vector2(26, 8))
	MapBuilderHelper.add_prop(ysorted, root, "LampCenter", "res://assets/art/props/lampPost.png", Vector2(460, 586), Vector2(10, 6))
	MapBuilderHelper.add_prop(ysorted, root, "LampSouth", "res://assets/art/props/lampPost.png", Vector2(476, 922), Vector2(10, 6))

	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush1", "bush_green", Vector2(20, 180))
	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush2", "bush_berry", Vector2(16, 424))
	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush3", "bush_green", Vector2(642, 104))
	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush4", "bush_berry", Vector2(804, 132))
	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush5", "bush_green", Vector2(778, 844))
	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush6", "bush_berry", Vector2(474, 954))
	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush7", "bush_green", Vector2(772, 536))
	MapBuilderHelper.add_scaled_prop(ysorted, root, "VillageGrass1", "res://assets/art/nature/clutter_thick_grass.png", Vector2(214, 882), 1.0, Vector2.ZERO, -4)
	MapBuilderHelper.add_scaled_prop(ysorted, root, "VillageGrass2", "res://assets/art/nature/clutter_thick_grass.png", Vector2(824, 594), 1.0, Vector2.ZERO, -4)

	var market_items: Array[StringName] = [&"potion", &"hi_potion", &"ether", &"bread_mila", &"honey"]
	var smith_items: Array[StringName] = [&"wood_axe", &"iron_sword", &"steel_sword", &"iron_spear", &"battle_axe", &"leather_vest", &"iron_chainmail"]
	MapBuilderHelper.add_npc(ysorted, root, "TetuaBram", "npc_elder_name", "res://assets/art/npc/npc_mc_elder.png", "res://data/dialogues/elder_intro.tres", Vector2(486, 145), "down")
	MapBuilderHelper.add_npc(ysorted, root, "PakDarto", "npc_farmer_name", "res://assets/art/npc/npc_sheet_farmer.png", "res://data/dialogues/farmer_greet.tres", Vector2(936, 312), "right", 16.0)
	MapBuilderHelper.add_npc(ysorted, root, "Lina", "npc_lina_name", "res://assets/art/npc/npc_mc_girl.png", "res://data/dialogues/villager_greet.tres", Vector2(232, 274), "down", 16.0)
	MapBuilderHelper.add_npc(ysorted, root, "PakKarta", "npc_karta_name", "res://assets/art/npc/npc_sheet_ps2.png", "res://data/dialogues/karta_greet.tres", Vector2(524, 526), "left")
	MapBuilderHelper.add_npc(ysorted, root, "KakekWiryo", "npc_wiryo_name", "res://assets/art/npc/npc_sheet_pm2.png", "res://data/dialogues/wiryo_greet.tres", Vector2(528, 718), "down")
	MapBuilderHelper.add_npc(ysorted, root, "Sekar", "npc_sekar_name", "res://assets/art/npc/npc_sheet_ps1.png", "res://data/dialogues/sekar_greet.tres", Vector2(204, 616), "down")
	MapBuilderHelper.add_npc(ysorted, root, "MbakAyu", "npc_ayu_name", "res://assets/art/npc/npc_sheet_in1.png", "res://data/dialogues/ayu_greet.tres", Vector2(492, 688), "right")
	MapBuilderHelper.add_npc(ysorted, root, "BuSari", "npc_merchant_name", "res://assets/art/npc/npc_mc_merchant.png", "res://data/dialogues/merchant_greet.tres", Vector2(636, 492), "down", 0.0, &"village_market", "ui_shop_village", market_items)
	MapBuilderHelper.add_npc(ysorted, root, "PakBesi", "npc_smith_name", "res://assets/art/npc/npc_sheet_smith.png", "res://data/dialogues/smith_greet.tres", Vector2(876, 846), "left", 0.0, &"village_smith", "ui_shop_smith", smith_items)
	MapBuilderHelper.add_npc(ysorted, root, "Penjaga", "npc_guard_name", "res://assets/art/npc/npc_sheet_guard.png", "res://data/dialogues/guard_greet.tres", Vector2(468, 938), "right")
	MapBuilderHelper.add_npc(ysorted, root, "BuLastri", "npc_lastri_name", "res://assets/art/npc/npc_sheet_ps1.png", "res://data/dialogues/lastri_greet.tres", Vector2(828, 624), "right")
	MapBuilderHelper.add_npc(ysorted, root, "PakTarma", "npc_lumberjack_name", "res://assets/art/npc/npc_sheet_ps2.png", "res://data/dialogues/lumberjack_greet.tres", Vector2(934, 434), "right")

	MapBuilderHelper.add_chest(ysorted, root, "VillageChest", &"village_c1", &"potion", 2, 25, Vector2(88, 792))
	MapBuilderHelper.add_animal(ysorted, root, "RabbitV", "rabbit", Vector2(216, 626))
	MapBuilderHelper.add_animal(ysorted, root, "SquirrelV", "squirrel", Vector2(736, 514))
	MapBuilderHelper.add_animal(ysorted, root, "DuckV", "duck", Vector2(830, 620))
	MapBuilderHelper.add_animal(ysorted, root, "RanchDuck1", "duck", Vector2(318, 254))
	MapBuilderHelper.add_animal(ysorted, root, "RanchRabbit1", "rabbit", Vector2(375, 257))

	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(512, 716))
	MapBuilderHelper.add_spawn(spawns, root, "FromGlade", &"from_glade", Vector2(156, 768))
	MapBuilderHelper.add_spawn(spawns, root, "FromForest", &"from_forest", Vector2(512, 954))
	MapBuilderHelper.add_spawn(spawns, root, "FromMeadow", &"from_meadow", Vector2(972, 554))
	MapBuilderHelper.add_spawn(spawns, root, "FromLake", &"from_lake", Vector2(48, 844))
	MapBuilderHelper.add_spawn(spawns, root, "FromHome", &"from_home", Vector2(323, 892))
	MapBuilderHelper.add_spawn(spawns, root, "FromInn", &"from_inn", Vector2(701, 444))
	MapBuilderHelper.add_spawn(spawns, root, "FromElderHome", &"from_elderhome", Vector2(512, 104))
	MapBuilderHelper.add_spawn(spawns, root, "FromLinaHome", &"from_linahome", Vector2(200, 259))

	MapBuilderHelper.add_portal(root, "ToForest", Vector2(504, 998), "res://maps/forest.tscn", &"from_village")
	MapBuilderHelper.add_portal(root, "ToMeadow", Vector2(1012, 554), "res://maps/meadow.tscn", &"from_village", Vector2(22, 60))
	MapBuilderHelper.add_portal(root, "ToLake", Vector2(12, 844), "res://maps/lake.tscn", &"from_village", Vector2(22, 60))
	MapBuilderHelper.add_portal(root, "ToTrainingGlade", Vector2(112, 760), "res://maps/training_glade.tscn", &"from_village", Vector2(24, 24))
	MapBuilderHelper.add_portal(root, "DoorHome", Vector2(323, 865), "res://maps/interiors/home.tscn", &"default", Vector2(22, 12))
	MapBuilderHelper.add_portal(root, "DoorInn", Vector2(701, 417), "res://maps/interiors/inn.tscn", &"default", Vector2(22, 12))
	MapBuilderHelper.add_portal(root, "DoorElderHome", Vector2(512, 74), "res://maps/interiors/elderhome.tscn", &"default", Vector2(28, 14))
	MapBuilderHelper.add_portal(root, "DoorLinaHome", Vector2(200, 237), "res://maps/interiors/linahome.tscn", &"default", Vector2(22, 12))

	MapBuilderHelper.populate_nature_and_deco(
		m,
		&"village",
		&"village",
		[Vector2(104, 710), Vector2(512, 656)],
		[
			Rect2(40, 632, 128, 114),
			Rect2(44, 74, 434, 512),
			Rect2(550, 188, 300, 286),
			Rect2(174, 636, 582, 284),
			Rect2(450, 520, 320, 190),
		]
	)
	MapBuilderHelper.add_open_borders(root, &"village")
	MapBuilderHelper.save_scene(root, "res://maps/village.tscn")

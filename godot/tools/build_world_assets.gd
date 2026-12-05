extends SceneTree

const TILESET_PATH: String = "res://maps/tilesets/sprout_overworld.tres"
const DECO_OBJS_PATH: String = "res://assets/art/ground/deco_sprout_objs.png"


func _init() -> void:
	var ts: TileSet = _build_tileset()
	ResourceSaver.save(ts, TILESET_PATH)
	ts = MapBuilderHelper.load_res(TILESET_PATH) as TileSet
	var buildings: Dictionary = _build_all_buildings()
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
		["house_a", "res://assets/art/buildings/sp_houseA.png", Vector2(98, 44), true],
		["house_b", "res://assets/art/buildings/sp_houseB.png", Vector2(96, 44), true],
		["house_c", "res://assets/art/buildings/sp_houseC.png", Vector2(98, 44), true],
		["house_brown", "res://assets/art/buildings/sp_house_brown_cottage.png", Vector2(102, 44), true],
		["house_red", "res://assets/art/buildings/sp_house_red_cottage.png", Vector2(102, 44), true],
		["house_proto", "res://assets/art/buildings/sp_house_proto.png", Vector2(118, 46), true],
		["house_thatch", "res://assets/art/buildings/sp_house_thatch.png", Vector2(102, 44), true],
		["house_thatch_flip", "res://assets/art/buildings/sp_house_thatch.png", Vector2(102, 44), true, true],
		["house_thatch_l", "res://assets/art/buildings/sp_house_thatch_l.png", Vector2(140, 48), true],
		["house_thatch_l_flip", "res://assets/art/buildings/sp_house_thatch_l.png", Vector2(140, 48), true, true],
		["blacksmith", "res://assets/art/buildings/sp_blacksmith_forge.png", Vector2(104, 46), true],
		["blacksmith_thatch", "res://assets/art/buildings/sp_blacksmith_thatch.png", Vector2(108, 46), true],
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
		["city_house_1", "res://assets/art/buildings/sp_b_cityHouse1.png", Vector2(90, 42), true],
		["city_house_2", "res://assets/art/buildings/sp_b_cityHouse2.png", Vector2(90, 42), true],
		["city_house_3", "res://assets/art/buildings/sp_b_cityHouse3.png", Vector2(90, 42), true],
		["city_house_4", "res://assets/art/buildings/sp_b_cityHouse4.png", Vector2(90, 42), true],
		["city_house_5", "res://assets/art/buildings/sp_b_cityHouse5.png", Vector2(90, 42), true],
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
	# 1. Home (int_room1.png: 127x111)
	_build_image_room("res://maps/interiors/home.tscn", "Home", "res://assets/art/interior/int_room1.png", false,
		127, 111, Vector2(58, 86), Vector2(58, 102), &"from_home",
		[Rect2(93, 42, 24, 14), Rect2(95, 56, 22, 11), Rect2(33, 56, 42, 22), Rect2(10, 64, 14, 28), Rect2(103, 72, 14, 20)],
		44, 72, 92, Vector2(92, 52), Vector2(24, 52), &"home_c1", &"bread_mila", 1, 15, "", "", "")

	# 2. Inn (int_room2.png: 136x112)
	_build_image_room("res://maps/interiors/inn.tscn", "Inn", "res://assets/art/interior/int_room2.png", false,
		136, 112, Vector2(68, 86), Vector2(68, 102), &"from_inn",
		[Rect2(92, 42, 34, 6), Rect2(11, 42, 13, 9), Rect2(111, 48, 15, 16), Rect2(10, 60, 26, 32), Rect2(100, 65, 26, 27)],
		54, 83, 92, Vector2(22, 68), Vector2.ZERO, &"", &"", 0, 0,
		"BuRina", "npc_inn_name", "res://assets/art/npc/npc_inn.png", Vector2(66, 54), "res://data/dialogues/inn_greet.tres")

	# 3. Elder Home (int_room3.png: 127x109)
	_build_image_room("res://maps/interiors/elderhome.tscn", "ElderHome", "res://assets/art/interior/int_room3.png", false,
		127, 109, Vector2(62, 82), Vector2(62, 98), &"from_elderhome",
		[Rect2(10, 42, 14, 23), Rect2(93, 42, 23, 14), Rect2(50, 52, 23, 24), Rect2(73, 52, 13, 22), Rect2(103, 53, 11, 12), Rect2(103, 68, 14, 20), Rect2(10, 72, 26, 16)],
		48, 77, 88, Vector2.ZERO, Vector2(78, 48), &"elder_c1", &"ether", 2, 45, "", "", "")

	# 4. Lina Home (int_room1.png flipped: 127x111)
	_build_image_room("res://maps/interiors/linahome.tscn", "LinaHome", "res://assets/art/interior/int_room1.png", true,
		127, 111, Vector2(69, 86), Vector2(69, 102), &"from_linahome",
		[Rect2(10, 42, 24, 14), Rect2(10, 56, 22, 11), Rect2(52, 56, 42, 22), Rect2(103, 64, 14, 28), Rect2(10, 72, 14, 20)],
		55, 83, 92, Vector2.ZERO, Vector2.ZERO, &"", &"", 0, 0,
		"BuWulan", "npc_mom_name", "res://assets/art/npc/npc_mom.png", Vector2(88, 54), "res://data/dialogues/mom_greet.tres")

	# 5. Kuil Penjaga Cahaya (interior kuil batu 20x16 = 320x256)
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("Temple", ts, 20, 16)
	var root: Node2D = m["root"]
	var dirt: TileMapLayer = m["dirt"]
	var grass: TileMapLayer = m["grass"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]
	root.set_meta("is_indoor", true)
	root.set_meta("camera_zoom", 1.5)
	dirt.modulate = Color(0.62, 0.66, 0.78)
	grass.queue_free()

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
		Rect2(0, 0, 320, 44), Rect2(0, 0, 24, 256), Rect2(296, 0, 24, 256),
		Rect2(0, 240, 132, 24), Rect2(188, 240, 132, 24),
	])
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(160, 206))
	MapBuilderHelper.add_portal(root, "ToLake", Vector2(160, 244), "res://maps/lake.tscn", &"from_temple", Vector2(44, 18))
	MapBuilderHelper.save_scene(root, "res://maps/interiors/temple.tscn")


func _build_image_room(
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
	root.set_meta("camera_zoom", 2.0)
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

	var walls: Array[Rect2] = [
		Rect2(0, 0, w, 42), Rect2(0, 0, 10, h), Rect2(w - 10, 0, 10, h),
		Rect2(0, fb, dl, h - fb), Rect2(dr, fb, w - dr, h - fb),
	]
	walls.append_array(solid_rects)
	MapBuilderHelper.add_borders(root, walls)

	var spawns: Node2D = Node2D.new()
	spawns.name = "SpawnPoints"
	root.add_child(spawns)
	spawns.owner = root
	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", entry_pos)
	if save_path.ends_with("home.tscn"):
		MapBuilderHelper.add_spawn(spawns, root, "FromGallery", &"from_gallery", Vector2(82, 56))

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
	var rows: int = 45
	var m: Dictionary = MapBuilderHelper.create_outdoor_base("Village", ts, cols, rows)
	var root: Node2D = m["root"]
	var ysorted: Node2D = m["ysorted"]
	var spawns: Node2D = m["spawns"]

	MapBuilderHelper.build_ground_from_custom_png(m, &"village", &"village", false)

	# Pagar kayu mengelilingi 3 petak ladang (1 kiri tengah berpintu timur agar petani bisa masuk, 2 kanan tengah terbuka)
	_add_fence_h(ysorted, root, "FarmFenceW_N", 84.0, 218.0, 260.0)
	_add_fence_h(ysorted, root, "FarmFenceW_S", 84.0, 218.0, 362.0)
	_add_fence_v(ysorted, root, "FarmFenceW_L", 74.0, 266.0, 360.0)
	# Sisi kanan ladang barat dibuka di tengah (y=302..348) sebagai gerbang masuk Pak Darto & pemain
	MapBuilderHelper.add_prop(ysorted, root, "FarmFenceW_RV_0", "res://assets/art/props/prop_wood_fence_v.png", Vector2(228.0, 266.0), Vector2(10, 24))
	MapBuilderHelper.add_prop(ysorted, root, "FarmFenceW_RV_1", "res://assets/art/props/prop_wood_fence_v.png", Vector2(228.0, 290.0), Vector2(10, 24))
	MapBuilderHelper.add_prop(ysorted, root, "FarmFenceW_RV_4", "res://assets/art/props/prop_wood_fence_v.png", Vector2(228.0, 360.0), Vector2(10, 24))
	_add_fence_h(ysorted, root, "FarmFenceE1_N", 794.0, 948.0, 260.0)
	_add_fence_h(ysorted, root, "FarmFenceE1_S", 794.0, 948.0, 346.0)
	_add_fence_h(ysorted, root, "FarmFenceE2_N", 798.0, 948.0, 392.0)
	_add_fence_h(ysorted, root, "FarmFenceE2_S", 798.0, 948.0, 488.0)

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
		[5, 17, 13, 21, "west"],
		[50, 17, 58, 20, "east1"],
		[50, 25, 58, 29, "east2"],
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
		Vector2(512, 68), Vector2(846, 178), Vector2(512, 678), Vector2(824, 588),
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
		# Tebing Selatan (mengapit tangga x=512, y=678 lalu berbelok siku naik ke Tebing Tenggara)
		Vector2(119, 678), Vector2(179, 678), Vector2(239, 678), Vector2(299, 678), Vector2(359, 678), Vector2(399, 678), Vector2(459, 678),
		Vector2(565, 678), Vector2(625, 678), Vector2(685, 678), Vector2(735, 678),
		# Tebing Tenggara (kanan tangga x=824, y=588)
		Vector2(877, 588), Vector2(937, 588), Vector2(997, 588),
	]
	for sw_i: int in sw_pos.size():
		MapBuilderHelper.add_prop(ysorted, root, "VillageStoneWall_%d" % sw_i, "res://assets/art/props/village_stone_wall_h.png", sw_pos[sw_i], Vector2(62, 14))
	# Pengapit kiri tangga Tenggara (40x28 px) menyatu tepat dari sudut belokan vertikal x=777 ke pipi tangga x=800..809
	MapBuilderHelper.add_prop(ysorted, root, "VillageStoneWallSE_L", "res://assets/art/props/village_stone_wall_short.png", Vector2(789, 588), Vector2(38, 14))

	# Sudut siku 90 derajat (24x28) + sisi tebing vertikal rapat (16x60) di Teras Timur Laut & sambungan Selatan->Tenggara
	MapBuilderHelper.add_prop(ysorted, root, "VillageCliffCornerL", "res://assets/art/props/village_stone_wall_corner.png", Vector2(722, 178), Vector2(22, 22))
	var cl_n: Node = ysorted.get_node_or_null("VillageCliffCornerL")
	if cl_n != null:
		var sp_cl: Sprite2D = cl_n.get_node_or_null("Sprite2D") as Sprite2D
		if sp_cl != null:
			sp_cl.flip_h = true
	MapBuilderHelper.add_prop(ysorted, root, "VillageCliffCornerR", "res://assets/art/props/village_stone_wall_corner.png", Vector2(997, 178), Vector2(22, 22))
	MapBuilderHelper.add_prop(ysorted, root, "VillageCliffCornerSE", "res://assets/art/props/village_stone_wall_corner.png", Vector2(773, 678), Vector2(22, 22))

	var sv_pos: Array[Vector2] = [
		Vector2(718, 152), Vector2(718, 96), Vector2(718, 40),
		Vector2(1001, 152), Vector2(1001, 96), Vector2(1001, 40),
		Vector2(777, 654), Vector2(777, 646),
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

	# Tata letak bangunan desa mengikuti 10 kavling hijau pada referensi pemilik
	var b_placements: Array[Array] = [
		["HouseJoko", "house_thatch", Vector2(296, 166)],
		["HouseDarto", "house_thatch_flip", Vector2(426, 178)],
		["Inn", "house_thatch_l", Vector2(614, 174)],
		["HouseLastri", "house_thatch_flip", Vector2(380, 308)],
		["MarketStall", "market_stall", Vector2(640, 298)],
		["HouseArka", "house_thatch_l_flip", Vector2(372, 456)],
		["Blacksmith", "blacksmith_thatch", Vector2(640, 456)],
		["HouseEast", "house_thatch_flip", Vector2(174, 598)],
		["HouseSouth", "house_thatch", Vector2(376, 602)],
		["VillageWell", "well", Vector2(512, 368)],
	]
	for bp: Array in b_placements:
		var b_inst: Node2D = (buildings[bp[1]] as PackedScene).instantiate() as Node2D
		b_inst.name = bp[0]
		b_inst.position = bp[2]
		ysorted.add_child(b_inst)
		b_inst.owner = root

	# Pepohonan klaster organik (bebas dari jalan & kavling rumah, mengikuti referensi pemilik)
	var tree_placements: Array[Array] = [
		# Teras Pohon Keramat Timur Laut (klaster rimbun)
		[Vector2(822, 114), "big"], [Vector2(860, 108), "big"], [Vector2(898, 114), "big"],
		[Vector2(972, 82), "tall"], [Vector2(978, 160), "big"],
		# Tepi Utara (di luar tebing & kavling)
		[Vector2(52, 68), "big"], [Vector2(116, 48), "big"], [Vector2(236, 48), "big"],
		[Vector2(594, 72), "big"], [Vector2(652, 46), "big"], [Vector2(708, 116), "tall"],
		# Tepi Barat & Barat Daya
		[Vector2(38, 344), "big"], [Vector2(52, 590), "big"], [Vector2(246, 488), "big"],
		[Vector2(276, 678), "tall"],
		# Tepi Timur & Tenggara
		[Vector2(984, 272), "big"], [Vector2(984, 434), "tall"],
		[Vector2(936, 542), "big"], [Vector2(898, 668), "big"], [Vector2(968, 656), "big"],
	]
	for idx: int in tree_placements.size():
		var tp: Array = tree_placements[idx]
		MapBuilderHelper.add_tree(ysorted, root, "Tree_%d" % idx, tp[0], tp[1])

	# Semak berbunga (acad_bush_flower.png) di sekitar plaza & tepi jalan
	for b_idx: int in 10:
		var bp_list: Array[Vector2] = [
			Vector2(468, 306), Vector2(552, 306), Vector2(456, 376), Vector2(552, 376),
			Vector2(352, 326), Vector2(646, 326), Vector2(316, 400), Vector2(664, 394),
			Vector2(142, 152), Vector2(780, 146),
		]
		MapBuilderHelper.add_nature_prop(ysorted, root, "VillageFlowerBush_%d" % b_idx, "bush_flower", bp_list[b_idx])

	MapBuilderHelper.add_prop(ysorted, root, "CrateCart", "res://assets/art/props/crateCart.png", Vector2(564, 224), Vector2(34, 14))
	MapBuilderHelper.add_prop(ysorted, root, "BenchPlazaN", "res://assets/art/props/benchWood.png", Vector2(498, 202), Vector2(26, 8))
	MapBuilderHelper.add_prop(ysorted, root, "BenchPlazaE", "res://assets/art/props/benchWood.png", Vector2(692, 416), Vector2(26, 8))
	MapBuilderHelper.add_prop(ysorted, root, "BenchMarket", "res://assets/art/props/benchWood.png", Vector2(704, 274), Vector2(26, 8))
	MapBuilderHelper.add_prop(ysorted, root, "LampCenter", "res://assets/art/props/lampPost.png", Vector2(440, 305), Vector2(10, 6))
	MapBuilderHelper.add_prop(ysorted, root, "LampSouth", "res://assets/art/props/lampPost.png", Vector2(425, 490), Vector2(10, 6))
	MapBuilderHelper.add_prop(ysorted, root, "Planter1", "res://assets/art/props/planter.png", Vector2(318, 212), Vector2(28, 8))
	MapBuilderHelper.add_prop(ysorted, root, "Planter2", "res://assets/art/props/planter.png", Vector2(578, 565), Vector2(28, 8))
	MapBuilderHelper.add_prop(ysorted, root, "Pot1", "res://assets/art/props/pot.png", Vector2(396, 220), Vector2(14, 6))
	MapBuilderHelper.add_prop(ysorted, root, "Pot2", "res://assets/art/props/pot.png", Vector2(550, 566), Vector2(14, 6))

	# Perlengkapan ladang barat & timur (tong air, peti panen sayur, karung gandum, gembor)
	MapBuilderHelper.add_prop(ysorted, root, "FarmWaterBarrelW", "res://assets/art/props/city/city_water_barrel.png", Vector2(246, 368), Vector2(18, 10))
	MapBuilderHelper.add_prop(ysorted, root, "FarmCrateW", "res://assets/art/props/city/city_crate_veggies.png", Vector2(244, 268), Vector2(18, 10))
	MapBuilderHelper.add_prop(ysorted, root, "FarmWaterBarrelE", "res://assets/art/props/city/city_water_barrel.png", Vector2(776, 368), Vector2(18, 10))
	MapBuilderHelper.add_scaled_prop(ysorted, root, "FarmWateringCanE", "res://assets/art/props/city/city_watering_can.png", Vector2(796, 372), 0.72, Vector2.ZERO)
	MapBuilderHelper.add_prop(ysorted, root, "FarmCrateE", "res://assets/art/props/city/city_crate_veggies.png", Vector2(778, 256), Vector2(18, 10))
	MapBuilderHelper.add_prop(ysorted, root, "FarmSackE", "res://assets/art/props/city/city_sack_grain.png", Vector2(778, 492), Vector2(16, 10))

	# Kamp Penebang Kayu Desa di tepi hutan barat laut (gudang kayu, gerobak angkut, balok tebang, tunggul cadangan)
	MapBuilderHelper.add_prop(ysorted, root, "LumberWoodShed", "res://assets/art/props/city/city_wood_shed.png", Vector2(100, 170), Vector2(34, 14))
	MapBuilderHelper.add_prop(ysorted, root, "LumberHandcart", "res://assets/art/props/city/city_handcart.png", Vector2(174, 174), Vector2(26, 12))
	MapBuilderHelper.add_prop(ysorted, root, "LumberChopBlock", "res://assets/art/props/village_chop_block.png", Vector2(138, 212), Vector2(18, 10))
	MapBuilderHelper.add_prop(ysorted, root, "LumberSpareStump", "res://assets/art/props/city/city_chop_stump.png", Vector2(62, 192), Vector2(16, 10))

	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush1", "bush_green", Vector2(166, 104))
	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush2", "bush_berry", Vector2(274, 202))
	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush3", "bush_green", Vector2(642, 104))
	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush4", "bush_berry", Vector2(788, 124))
	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush5", "bush_green", Vector2(306, 434))
	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush6", "bush_berry", Vector2(412, 518))
	MapBuilderHelper.add_nature_prop(ysorted, root, "VillageBush7", "bush_green", Vector2(732, 556))
	MapBuilderHelper.add_scaled_prop(ysorted, root, "VillageGrass1", "res://assets/art/nature/clutter_thick_grass.png", Vector2(215, 600), 1.0, Vector2.ZERO, -4)
	MapBuilderHelper.add_scaled_prop(ysorted, root, "VillageGrass2", "res://assets/art/nature/clutter_thick_grass.png", Vector2(824, 306), 1.0, Vector2.ZERO, -4)

	var market_items: Array[StringName] = [&"potion", &"hi_potion", &"ether", &"bread_mila", &"honey"]
	var smith_items: Array[StringName] = [&"iron_sword", &"steel_sword", &"iron_spear", &"battle_axe", &"leather_vest", &"iron_chainmail"]
	MapBuilderHelper.add_npc(ysorted, root, "TetuaBram", "npc_elder_name", "res://assets/art/npc/npc_mc_elder.png", "res://data/dialogues/elder_intro.tres", Vector2(486, 145), "down")
	MapBuilderHelper.add_npc(ysorted, root, "PakDarto", "npc_farmer_name", "res://assets/art/npc/npc_sheet_farmer.png", "res://data/dialogues/farmer_greet.tres", Vector2(315, 250), "right", 16.0)
	MapBuilderHelper.add_npc(ysorted, root, "Lina", "npc_lina_name", "res://assets/art/npc/npc_mc_girl.png", "res://data/dialogues/villager_greet.tres", Vector2(398, 250), "left", 16.0)
	MapBuilderHelper.add_npc(ysorted, root, "PakKarta", "npc_karta_name", "res://assets/art/npc/npc_sheet_ps2.png", "res://data/dialogues/karta_greet.tres", Vector2(470, 236), "left")
	MapBuilderHelper.add_npc(ysorted, root, "KakekWiryo", "npc_wiryo_name", "res://assets/art/npc/npc_sheet_pm2.png", "res://data/dialogues/wiryo_greet.tres", Vector2(600, 380), "down")
	MapBuilderHelper.add_npc(ysorted, root, "Sekar", "npc_sekar_name", "res://assets/art/npc/npc_sheet_ps1.png", "res://data/dialogues/sekar_greet.tres", Vector2(210, 622), "down")
	MapBuilderHelper.add_npc(ysorted, root, "MbakAyu", "npc_ayu_name", "res://assets/art/npc/npc_sheet_in1.png", "res://data/dialogues/ayu_greet.tres", Vector2(470, 404), "right")
	MapBuilderHelper.add_npc(ysorted, root, "BuSari", "npc_merchant_name", "res://assets/art/npc/npc_mc_merchant.png", "res://data/dialogues/merchant_greet.tres", Vector2(730, 245), "down", 0.0, &"village_market", "ui_shop_village", market_items)
	MapBuilderHelper.add_npc(ysorted, root, "PakBesi", "npc_smith_name", "res://assets/art/npc/npc_sheet_smith.png", "res://data/dialogues/smith_greet.tres", Vector2(876, 558), "left", 0.0, &"village_smith", "ui_shop_smith", smith_items)
	MapBuilderHelper.add_npc(ysorted, root, "Penjaga", "npc_guard_name", "res://assets/art/npc/npc_sheet_guard.png", "res://data/dialogues/guard_greet.tres", Vector2(468, 650), "right")
	MapBuilderHelper.add_npc(ysorted, root, "BuLastri", "npc_lastri_name", "res://assets/art/npc/npc_sheet_ps1.png", "res://data/dialogues/lastri_greet.tres", Vector2(828, 302), "right")
	MapBuilderHelper.add_npc(ysorted, root, "PakTarma", "npc_lumberjack_name", "res://assets/art/npc/npc_sheet_ps2.png", "res://data/dialogues/lumberjack_greet.tres", Vector2(114, 214), "right")

	MapBuilderHelper.add_chest(ysorted, root, "VillageChest", &"village_c1", &"potion", 2, 25, Vector2(144, 512))
	MapBuilderHelper.add_animal(ysorted, root, "RabbitV", "rabbit", Vector2(240, 290))
	MapBuilderHelper.add_animal(ysorted, root, "SquirrelV", "squirrel", Vector2(695, 445))
	MapBuilderHelper.add_animal(ysorted, root, "DuckV", "duck", Vector2(830, 315))

	MapBuilderHelper.add_spawn(spawns, root, "Default", &"default", Vector2(512, 428))
	MapBuilderHelper.add_spawn(spawns, root, "FromGlade", &"from_glade", Vector2(215, 470))
	MapBuilderHelper.add_spawn(spawns, root, "FromForest", &"from_forest", Vector2(512, 666))
	MapBuilderHelper.add_spawn(spawns, root, "FromMeadow", &"from_meadow", Vector2(972, 266))
	MapBuilderHelper.add_spawn(spawns, root, "FromLake", &"from_lake", Vector2(48, 556))
	MapBuilderHelper.add_spawn(spawns, root, "FromHome", &"from_home", Vector2(414, 478))
	MapBuilderHelper.add_spawn(spawns, root, "FromInn", &"from_inn", Vector2(573, 196))
	MapBuilderHelper.add_spawn(spawns, root, "FromElderHome", &"from_elderhome", Vector2(512, 104))
	MapBuilderHelper.add_spawn(spawns, root, "FromLinaHome", &"from_linahome", Vector2(449, 200))

	MapBuilderHelper.add_portal(root, "ToForest", Vector2(504, 710), "res://maps/forest.tscn", &"from_village")
	MapBuilderHelper.add_portal(root, "ToMeadow", Vector2(1012, 266), "res://maps/meadow.tscn", &"from_village", Vector2(22, 60))
	MapBuilderHelper.add_portal(root, "ToLake", Vector2(12, 556), "res://maps/lake.tscn", &"from_village", Vector2(22, 60))
	MapBuilderHelper.add_portal(root, "ToTrainingGlade", Vector2(112, 372), "res://maps/training_glade.tscn", &"from_village", Vector2(24, 24))
	MapBuilderHelper.add_portal(root, "DoorHome", Vector2(414, 457), "res://maps/interiors/home.tscn", &"default", Vector2(22, 12))
	MapBuilderHelper.add_portal(root, "DoorInn", Vector2(573, 175), "res://maps/interiors/inn.tscn", &"default", Vector2(22, 12))
	MapBuilderHelper.add_portal(root, "DoorElderHome", Vector2(512, 74), "res://maps/interiors/elderhome.tscn", &"default", Vector2(28, 14))
	MapBuilderHelper.add_portal(root, "DoorLinaHome", Vector2(449, 179), "res://maps/interiors/linahome.tscn", &"default", Vector2(22, 12))

	MapBuilderHelper.populate_nature_and_deco(m, &"village", &"village", [Vector2(146, 420), Vector2(506, 375)], [Rect2(96, 350, 108, 140), Rect2(320, 190, 380, 420)])
	MapBuilderHelper.add_open_borders(root, &"village")
	MapBuilderHelper.save_scene(root, "res://maps/village.tscn")

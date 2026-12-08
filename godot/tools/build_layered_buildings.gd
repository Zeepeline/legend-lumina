extends SceneTree
## Pembangun deterministik 6 prefab bangunan 4-layer bottom-center (`LayeredBuilding`)
## di `res://maps/buildings/layered_*.tscn`. Tidak menyentuh prefab tembok kota maupun `windmill.tscn`.


func _init() -> void:
	var specs: Array[Dictionary] = [
		{
			"path": "res://maps/buildings/layered_house_arka.tscn",
			"name": "LayeredHouseArka",
			"prefix": "res://assets/art/buildings/layered/house_arka",
			"w": 294, "h": 277, "flip": false,
			"body_y": -76.0, "rail_y": -28.0,
			"body_cols": [
				["WallAnnexCol", Vector2(36.0, 52.0), Vector2(-119.0, -31.0)],
				["WallMainCol", Vector2(227.0, 60.0), Vector2(12.5, -23.0)],
				["WallDoorRecessCol", Vector2(115.0, 11.0), Vector2(-1.5, 12.5)],
			],
			"rail_cols": [
				["FrontRailLeftCol", Vector2(68.0, 8.0), Vector2(-73.0, -3.0)],
				["FrontRailRightCol", Vector2(90.0, 8.0), Vector2(82.0, -3.0)],
				["SideRailLeftCol", Vector2(6.0, 42.0), Vector2(-104.0, -20.0)],
				["SideRailRightCol", Vector2(6.0, 42.0), Vector2(124.0, -20.0)],
			],
			"fade_sz": Vector2(286.0, 114.0), "fade_pos": Vector2(0.0, -186.0),
			"polish_bounds": Rect2(40.0, 219.0, 234.0, 39.0),
			"stairs_gap_x": Vector2(107.0, 185.0),
			"porch_light_pos": Vector2(-1.0, -56.0),
			"porch_light_scale": Vector2(0.82, 0.54),
			"chimneys": PackedVector2Array([Vector2(-70.0, -269.0), Vector2(102.0, -269.0)]),
			"lantern_pos": Vector2(-40.0, -108.0),
			"has_dirt_apron": true,
		},
		{
			"path": "res://maps/buildings/layered_house_arka_flip.tscn",
			"name": "LayeredHouseArkaFlip",
			"prefix": "res://assets/art/buildings/layered/house_arka",
			"w": 294, "h": 277, "flip": true,
			"body_y": -76.0, "rail_y": -28.0,
			"body_cols": [
				["WallAnnexCol", Vector2(36.0, 52.0), Vector2(119.0, -31.0)],
				["WallMainCol", Vector2(227.0, 60.0), Vector2(-12.5, -23.0)],
				["WallDoorRecessCol", Vector2(115.0, 11.0), Vector2(1.5, 12.5)],
			],
			"rail_cols": [
				["FrontRailLeftCol", Vector2(90.0, 8.0), Vector2(-82.0, -3.0)],
				["FrontRailRightCol", Vector2(68.0, 8.0), Vector2(73.0, -3.0)],
				["SideRailLeftCol", Vector2(6.0, 42.0), Vector2(-124.0, -20.0)],
				["SideRailRightCol", Vector2(6.0, 42.0), Vector2(104.0, -20.0)],
			],
			"fade_sz": Vector2(286.0, 114.0), "fade_pos": Vector2(0.0, -186.0),
			"polish_bounds": Rect2(40.0, 219.0, 234.0, 39.0),
			"stairs_gap_x": Vector2(107.0, 185.0),
			"porch_light_pos": Vector2(1.0, -56.0),
			"porch_light_scale": Vector2(0.82, 0.54),
			"chimneys": PackedVector2Array([Vector2(70.0, -269.0), Vector2(-102.0, -269.0)]),
			"lantern_pos": Vector2(40.0, -108.0),
			"has_dirt_apron": true,
		},
		{
			"path": "res://maps/buildings/layered_house_cottage.tscn",
			"name": "LayeredHouseCottage",
			"prefix": "res://assets/art/buildings/layered/house_cottage",
			"w": 200, "h": 235, "flip": false,
			"body_y": -45.0, "rail_y": -19.0,
			"body_cols": [
				["WallMainCol", Vector2(170.0, 50.0), Vector2(1.0, -25.0)],
			],
			"rail_cols": [
				["FrontRailLeftCol", Vector2(85.0, 7.0), Vector2(-37.5, -1.5)],
				["FrontRailRightCol", Vector2(33.0, 7.0), Vector2(72.5, -1.5)],
				["SideRailLeftCol", Vector2(6.0, 28.0), Vector2(-77.0, -12.0)],
				["SideRailRightCol", Vector2(6.0, 28.0), Vector2(87.0, -12.0)],
			],
			"fade_sz": Vector2(192.0, 112.0), "fade_pos": Vector2(0.0, -151.0),
			"polish_bounds": Rect2(20.0, 190.0, 169.0, 32.0),
			"stairs_gap_x": Vector2(105.0, 156.0),
			"porch_light_pos": Vector2(31.0, -46.0),
			"porch_light_scale": Vector2(0.68, 0.46),
			"chimneys": PackedVector2Array([Vector2(43.0, -227.0)]),
			"lantern_pos": Vector2(61.0, -85.0),
			"has_dirt_apron": true,
		},
		{
			"path": "res://maps/buildings/layered_house_cottage_flip.tscn",
			"name": "LayeredHouseCottageFlip",
			"prefix": "res://assets/art/buildings/layered/house_cottage",
			"w": 200, "h": 235, "flip": true,
			"body_y": -45.0, "rail_y": -19.0,
			"body_cols": [
				["WallMainCol", Vector2(170.0, 50.0), Vector2(-1.0, -25.0)],
			],
			"rail_cols": [
				["FrontRailLeftCol", Vector2(33.0, 7.0), Vector2(-72.5, -1.5)],
				["FrontRailRightCol", Vector2(85.0, 7.0), Vector2(37.5, -1.5)],
				["SideRailLeftCol", Vector2(6.0, 28.0), Vector2(-87.0, -12.0)],
				["SideRailRightCol", Vector2(6.0, 28.0), Vector2(77.0, -12.0)],
			],
			"fade_sz": Vector2(192.0, 112.0), "fade_pos": Vector2(0.0, -151.0),
			"polish_bounds": Rect2(20.0, 190.0, 169.0, 32.0),
			"stairs_gap_x": Vector2(105.0, 156.0),
			"porch_light_pos": Vector2(-31.0, -46.0),
			"porch_light_scale": Vector2(0.68, 0.46),
			"chimneys": PackedVector2Array([Vector2(-43.0, -227.0)]),
			"lantern_pos": Vector2(-61.0, -85.0),
			"has_dirt_apron": true,
		},
		{
			"path": "res://maps/buildings/layered_city_inn.tscn",
			"name": "LayeredCityInn",
			"prefix": "res://assets/art/buildings/layered/inn",
			"w": 277, "h": 279, "flip": false,
			"body_y": -55.0, "rail_y": -20.0,
			"body_cols": [
				["WallMainCol", Vector2(244.0, 88.0), Vector2(0.0, -44.0)],
				["WallVestibuleCol", Vector2(100.0, 13.0), Vector2(0.0, 6.5)],
			],
			"rail_cols": [
				["FrontRailLeftCol", Vector2(87.0, 8.0), Vector2(-73.5, -4.0)],
				["FrontRailRightCol", Vector2(87.0, 8.0), Vector2(73.5, -4.0)],
				["SideRailLeftCol", Vector2(6.0, 35.0), Vector2(-114.0, -17.5)],
				["SideRailRightCol", Vector2(6.0, 35.0), Vector2(114.0, -17.5)],
			],
			"fade_sz": Vector2(269.0, 93.0), "fade_pos": Vector2(0.0, -190.5),
			"polish_bounds": Rect2(19.0, 224.0, 238.0, 46.0),
			"stairs_gap_x": Vector2(108.0, 168.0),
			"porch_light_pos": Vector2(0.0, -48.0),
			"porch_light_scale": Vector2(0.95, 0.58),
			"chimneys": PackedVector2Array([Vector2(-94.0, -264.0), Vector2(92.0, -264.0)]),
			"lantern_pos": Vector2(-58.0, -94.0),
			"has_dirt_apron": false,
		},
		{
			"path": "res://maps/buildings/layered_acad_main_hall.tscn",
			"name": "LayeredAcadMainHall",
			"prefix": "res://assets/art/buildings/layered/acad_main",
			"w": 325, "h": 315, "flip": false,
			"body_y": -55.0, "rail_y": -21.0,
			"body_cols": [
				["WallMainCol", Vector2(292.0, 100.0), Vector2(0.0, -50.0)],
				["WallVestibuleCol", Vector2(100.0, 13.0), Vector2(0.0, 6.5)],
			],
			"rail_cols": [
				["FrontRailLeftCol", Vector2(111.0, 8.0), Vector2(-85.5, -4.0)],
				["FrontRailRightCol", Vector2(111.0, 8.0), Vector2(85.5, -4.0)],
				["SideRailLeftCol", Vector2(6.0, 34.0), Vector2(-138.0, -17.0)],
				["SideRailRightCol", Vector2(6.0, 34.0), Vector2(138.0, -17.0)],
			],
			"fade_sz": Vector2(317.0, 104.0), "fade_pos": Vector2(0.0, -207.0),
			"polish_bounds": Rect2(19.0, 260.0, 286.0, 46.0),
			"stairs_gap_x": Vector2(132.0, 192.0),
			"porch_light_pos": Vector2(0.0, -50.0),
			"porch_light_scale": Vector2(1.05, 0.62),
			"chimneys": PackedVector2Array(),
			"lantern_pos": Vector2(-9999.0, -9999.0),
			"has_dirt_apron": false,
		},
	]
	for spec: Dictionary in specs:
		_build_prefab(spec)
	print_rich("[color=green]Selesai membangun %d prefab LayeredBuilding 4-layer.[/color]" % specs.size())
	quit(0)


func _build_prefab(spec: Dictionary) -> void:
	var layered_script: Script = MapBuilderHelper.load_res("res://systems/world/layered_building.gd") as Script
	assert(layered_script != null, "Gagal memuat layered_building.gd")
	var w: int = int(spec["w"])
	var h: int = int(spec["h"])
	var do_flip: bool = bool(spec["flip"])
	var body_y: float = float(spec["body_y"])
	var rail_y: float = float(spec["rail_y"])
	var prefix: String = String(spec["prefix"])
	@warning_ignore("integer_division")
	var tl_x: float = -float(w / 2)
	var tl_y: float = -float(h)

	var root: Node2D = Node2D.new()
	root.name = String(spec["name"])
	root.y_sort_enabled = true
	root.set_script(layered_script)
	root.set(&"roof_fade_alpha", 0.32)
	root.set(&"polish_bounds", spec["polish_bounds"] as Rect2)
	root.set(&"stairs_gap_x", spec["stairs_gap_x"] as Vector2)
	root.set(&"porch_light_pos", spec["porch_light_pos"] as Vector2)
	root.set(&"porch_light_scale", spec["porch_light_scale"] as Vector2)
	root.set(&"chimney_positions", spec["chimneys"] as PackedVector2Array)
	root.set(&"lantern_pos", spec["lantern_pos"] as Vector2)
	root.set(&"has_dirt_apron", bool(spec["has_dirt_apron"]))
	root.set(&"is_flipped_h", do_flip)

	var porch_sp: Sprite2D = Sprite2D.new()
	porch_sp.name = "PorchFloor"
	porch_sp.z_index = -1
	porch_sp.centered = false
	porch_sp.flip_h = do_flip
	porch_sp.offset = Vector2(tl_x, tl_y)
	porch_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	porch_sp.texture = MapBuilderHelper.load_res(prefix + "_porch_floor.png") as Texture2D
	root.add_child(porch_sp)
	porch_sp.owner = root

	var body: StaticBody2D = StaticBody2D.new()
	body.name = "Body"
	body.position = Vector2(0.0, body_y)
	body.collision_layer = 1
	body.collision_mask = 0
	root.add_child(body)
	body.owner = root

	var body_sp: Sprite2D = Sprite2D.new()
	body_sp.name = "Sprite2D"
	body_sp.centered = false
	body_sp.flip_h = do_flip
	body_sp.offset = Vector2(tl_x, tl_y - body_y)
	body_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	body_sp.texture = MapBuilderHelper.load_res(prefix + "_body.png") as Texture2D
	body.add_child(body_sp)
	body_sp.owner = root

	for cdef: Array in (spec["body_cols"] as Array):
		_add_rect_col(body, root, String(cdef[0]), cdef[1] as Vector2, cdef[2] as Vector2)

	var rail: StaticBody2D = StaticBody2D.new()
	rail.name = "FrontRailing"
	rail.position = Vector2(0.0, rail_y)
	rail.collision_layer = 1
	rail.collision_mask = 0
	root.add_child(rail)
	rail.owner = root

	var rail_sp: Sprite2D = Sprite2D.new()
	rail_sp.name = "Sprite2D"
	rail_sp.centered = false
	rail_sp.flip_h = do_flip
	rail_sp.offset = Vector2(tl_x, tl_y - rail_y)
	rail_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rail_sp.texture = MapBuilderHelper.load_res(prefix + "_front_railing.png") as Texture2D
	rail.add_child(rail_sp)
	rail_sp.owner = root

	for rdef: Array in (spec["rail_cols"] as Array):
		_add_rect_col(rail, root, String(rdef[0]), rdef[1] as Vector2, rdef[2] as Vector2)

	var roof_sp: Sprite2D = Sprite2D.new()
	roof_sp.name = "Roof"
	roof_sp.z_index = 5
	roof_sp.centered = false
	roof_sp.flip_h = do_flip
	roof_sp.offset = Vector2(tl_x, tl_y)
	roof_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	roof_sp.texture = MapBuilderHelper.load_res(prefix + "_roof.png") as Texture2D
	root.add_child(roof_sp)
	roof_sp.owner = root

	var fade_area: Area2D = Area2D.new()
	fade_area.name = "RoofFadeArea"
	fade_area.collision_layer = 0
	fade_area.collision_mask = 2
	root.add_child(fade_area)
	fade_area.owner = root
	_add_rect_col(fade_area, root, "CollisionShape2D", spec["fade_sz"] as Vector2, spec["fade_pos"] as Vector2)

	MapBuilderHelper.save_scene(root, String(spec["path"]))


func _add_rect_col(parent: Node, owner_root: Node, col_name: String, sz: Vector2, pos: Vector2) -> void:
	var cs: CollisionShape2D = CollisionShape2D.new()
	cs.name = col_name
	cs.position = pos
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = sz
	cs.shape = rect
	parent.add_child(cs)
	cs.owner = owner_root

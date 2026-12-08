extends SceneTree
## Pembangun deterministik 6 prefab bangunan pasar 4-layer bottom-center (`LayeredBuilding`)
## di `res://maps/buildings/layered_stall_*.tscn` dan `layered_market_pavilion.tscn`.
## Tidak menyentuh prefab legacy `stall_*.tscn` maupun `market_pavilion.tscn`.


func _init() -> void:
	var specs: Array[Dictionary] = [
		_stall_spec(
			"layered_stall_food",
			"LayeredStallFood",
			"res://assets/art/buildings/layered/stall_food",
			Vector2(-43.0, -62.0)
		),
		_stall_spec(
			"layered_stall_weapon",
			"LayeredStallWeapon",
			"res://assets/art/buildings/layered/stall_weapon",
			Vector2(-43.0, -62.0)
		),
		_stall_spec(
			"layered_stall_butcher",
			"LayeredStallButcher",
			"res://assets/art/buildings/layered/stall_butcher",
			Vector2(-41.0, -49.0)
		),
		_stall_spec(
			"layered_stall_scroll",
			"LayeredStallScroll",
			"res://assets/art/buildings/layered/stall_scroll",
			Vector2(-41.0, -55.0)
		),
		_stall_spec(
			"layered_stall_potion",
			"LayeredStallPotion",
			"res://assets/art/buildings/layered/stall_potion",
			Vector2(-40.0, -56.0)
		),
		{
			"path": "res://maps/buildings/layered_market_pavilion.tscn",
			"name": "LayeredMarketPavilion",
			"prefix": "res://assets/art/buildings/layered/market_pavilion",
			"w": 128,
			"h": 112,
			"anchor": Vector2(64.0, 104.0),
			"body_y": -30.0,
			"rail_y": -6.0,
			"body_cols": [
				["RearPillarLCol", Vector2(10.0, 10.0), Vector2(-31.0, -6.0)],
				["RearPillarRCol", Vector2(10.0, 10.0), Vector2(31.0, -6.0)],
			],
			"rail_cols": [
				["FrontTableCol", Vector2(80.0, 15.0), Vector2(0.0, -7.5)],
			],
			"fade_sz": Vector2(100.0, 76.0),
			"fade_pos": Vector2(0.0, -60.0),
			"polish_bounds": Rect2(16.0, 67.0, 96.0, 37.0),
			"porch_light_pos": Vector2(0.0, -45.0),
			"porch_light_scale": Vector2(0.85, 0.50),
		},
	]
	for spec: Dictionary in specs:
		_build_prefab(spec)
	print_rich("[color=green]Selesai membangun %d prefab pasar LayeredBuilding 4-layer.[/color]" % specs.size())
	quit(0)


func _stall_spec(
	file_stem: String,
	node_name: String,
	prefix: String,
	porch_light_pos: Vector2
) -> Dictionary:
	return {
		"path": "res://maps/buildings/%s.tscn" % file_stem,
		"name": node_name,
		"prefix": prefix,
		"w": 128,
		"h": 128,
		"anchor": Vector2(64.0, 118.0),
		"body_y": -32.0,
		"rail_y": -4.0,
		"body_cols": [
			["BackWallCol", Vector2(80.0, 9.0), Vector2(0.0, -7.5)],
		],
		"rail_cols": [
			["CounterCol", Vector2(84.0, 16.0), Vector2(0.0, -7.0)],
		],
		"fade_sz": Vector2(96.0, 84.0),
		"fade_pos": Vector2(0.0, -64.0),
		"polish_bounds": Rect2(18.0, 84.0, 92.0, 34.0),
		"porch_light_pos": porch_light_pos,
		"porch_light_scale": Vector2(0.42, 0.34),
	}


func _build_prefab(spec: Dictionary) -> void:
	var layered_script: Script = MapBuilderHelper.load_res("res://systems/world/layered_building.gd") as Script
	assert(layered_script != null, "Gagal memuat layered_building.gd")
	var anchor: Vector2 = spec["anchor"] as Vector2
	var body_y: float = float(spec["body_y"])
	var rail_y: float = float(spec["rail_y"])
	var prefix: String = String(spec["prefix"])
	var tl_x: float = -anchor.x
	var tl_y: float = -anchor.y

	var root: Node2D = Node2D.new()
	root.name = String(spec["name"])
	root.y_sort_enabled = true
	root.set_script(layered_script)
	root.set(&"roof_fade_alpha", 0.32)
	root.set(&"enable_window_glow", false)
	root.set(&"has_dirt_apron", false)
	root.set(&"polish_bounds", spec["polish_bounds"] as Rect2)
	root.set(&"stairs_gap_x", Vector2.ZERO)
	root.set(&"porch_light_pos", spec["porch_light_pos"] as Vector2)
	root.set(&"porch_light_scale", spec["porch_light_scale"] as Vector2)
	root.set(&"chimney_positions", PackedVector2Array())
	root.set(&"lantern_pos", Vector2(-9999.0, -9999.0))
	root.set(&"is_flipped_h", false)

	var porch_sp: Sprite2D = Sprite2D.new()
	porch_sp.name = "PorchFloor"
	porch_sp.z_index = -1
	porch_sp.centered = false
	porch_sp.offset = Vector2(tl_x, tl_y)
	porch_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	porch_sp.texture = MapBuilderHelper.load_res(prefix + "_floor.png") as Texture2D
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
	body_sp.offset = Vector2(tl_x, tl_y - body_y)
	body_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	body_sp.texture = MapBuilderHelper.load_res(prefix + "_back_body.png") as Texture2D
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
	rail_sp.offset = Vector2(tl_x, tl_y - rail_y)
	rail_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rail_sp.texture = MapBuilderHelper.load_res(prefix + "_front_counter.png") as Texture2D
	rail.add_child(rail_sp)
	rail_sp.owner = root

	for rdef: Array in (spec["rail_cols"] as Array):
		_add_rect_col(rail, root, String(rdef[0]), rdef[1] as Vector2, rdef[2] as Vector2)

	var roof_sp: Sprite2D = Sprite2D.new()
	roof_sp.name = "Roof"
	roof_sp.z_index = 5
	roof_sp.centered = false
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

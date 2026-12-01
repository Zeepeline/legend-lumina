extends SceneTree
## Regresi: jalan putih dan trotoar abu-abu KPasar wajib memakai baris atlas berbeda.


func _init() -> void:
	var packed: PackedScene = ResourceLoader.load("res://maps/kpasar.tscn") as PackedScene
	if packed == null:
		push_error("Tidak dapat memuat KPasar")
		quit(1)
		return
	var map: Node2D = packed.instantiate() as Node2D
	var terrain: TileMapLayer = map.get_node_or_null("GroundTerrain") as TileMapLayer
	if terrain == null:
		push_error("KPasar tidak memakai GroundTerrain")
		map.free()
		quit(1)
		return

	var road_cells: Array[Vector2i] = [Vector2i(50, 10), Vector2i(50, 38), Vector2i(25, 19)]
	var sidewalk_cells: Array[Vector2i] = [Vector2i(12, 18), Vector2i(31, 31), Vector2i(68, 18)]
	for cell: Vector2i in road_cells:
		var atlas: Vector2i = terrain.get_cell_atlas_coords(cell)
		if atlas.y != 9:
			push_error("Jalan KPasar %s masih memakai atlas %s, seharusnya baris 9" % [cell, atlas])
			map.free()
			quit(1)
			return
	for cell: Vector2i in sidewalk_cells:
		var atlas: Vector2i = terrain.get_cell_atlas_coords(cell)
		if atlas.y != 1:
			push_error("Trotoar KPasar %s memakai atlas %s, seharusnya baris 1" % [cell, atlas])
			map.free()
			quit(1)
			return

	print_rich("[color=green]PASS: jalan putih dan trotoar abu-abu memakai atlas berbeda.[/color]")
	map.free()
	quit(0)

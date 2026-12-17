extends SceneTree
## Regresi: paving desa hanya menempel di jalan tanah, di atas GroundTerrain dan di bawah GroundEdge.


func _init() -> void:
	var map: Node2D = (load("res://maps/village.tscn") as PackedScene).instantiate() as Node2D
	var terrain: TileMapLayer = map.get_node_or_null(^"GroundTerrain") as TileMapLayer
	var paving: TileMapLayer = map.get_node_or_null(^"GroundPaving") as TileMapLayer
	var edge: TileMapLayer = map.get_node_or_null(^"GroundEdge") as TileMapLayer
	var fails: Array[String] = []
	if paving == null or paving.get_used_cells().is_empty():
		fails.append("layer GroundPaving hilang atau kosong")
	else:
		if paving.z_index != terrain.z_index or paving.get_index() <= terrain.get_index():
			fails.append("GroundPaving harus tepat di atas GroundTerrain")
		if paving.z_index >= edge.z_index:
			fails.append("GroundPaving harus di bawah GroundEdge")
		var source: TileSetAtlasSource = paving.tile_set.get_source(0) as TileSetAtlasSource
		if source == null or source.texture == null:
			fails.append("tekstur paving tidak termuat")
		for cell: Vector2i in paving.get_used_cells():
			var ground: Vector2i = terrain.get_cell_atlas_coords(cell)
			if ground.y != 0 or ground.x < 4 or ground.x > 7:
				fails.append("paving di luar jalan tanah: %s" % cell)
			if source != null and not source.has_tile(paving.get_cell_atlas_coords(cell)):
				fails.append("ubin paving tidak ada di atlas: %s" % cell)
		# Kebun timur dan kandang barat harus tetap tanah.
		for cell: Vector2i in [Vector2i(54, 39), Vector2i(54, 46), Vector2i(6, 43)]:
			if paving.get_cell_source_id(cell) != -1:
				fails.append("kebun/kandang ikut dipaving: %s" % cell)
	for msg: String in fails:
		push_error(msg)
	if fails.is_empty():
		print("PASS: paving jalan desa, %d sel" % paving.get_used_cells().size())
	map.free()
	quit(0 if fails.is_empty() else 1)

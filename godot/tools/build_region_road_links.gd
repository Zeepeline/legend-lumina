extends SceneTree
## Menghitung sambungan jalan benua di dalam scene wilayah dan petak air di tepinya.
## Jalankan ulang setelah mengubah peta wilayah atau data/world/benua_design.json:
## Godot --headless --path godot --script res://tools/build_region_road_links.gd

const TILE: int = 16
const AVOID_COST: int = 12
const DIRS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ContinentTerrain.LINKS_PATH))
	var world: BenuaWorld = BenuaWorld.new()
	root.add_child(world)
	world.set_physics_process(false)
	var result: Dictionary = {}
	for key: Variant in WorldLayout.REGIONS:
		var rid: StringName = key
		world._load_region(rid)
		var links: Dictionary = _links_for(world, rid)
		result[String(rid)] = links
		print_rich("%s: %d petak jalan, %d petak tepi" % [rid, (links.road as Array).size(), (links.border as Array).size()])
		world._unload_region(rid)
		await process_frame
	var file: FileAccess = FileAccess.open(ContinentTerrain.LINKS_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(result))
	file.close()
	world.cleanup()
	world.queue_free()
	await process_frame
	quit(0)


func _links_for(world: BenuaWorld, rid: StringName) -> Dictionary:
	var chunk: Node2D = world._loaded_chunks[rid]
	var rect: Rect2i = WorldLayout.get_rect(rid)
	var size: Vector2i = rect.size / TILE
	var terrain: TileMapLayer = chunk.get_node("GroundTerrain")
	var paths: Dictionary = {}
	var water_cells: Dictionary = {}
	var blocked: Dictionary = {}
	var obstacles: Dictionary = {}
	var border: Array[Array] = []
	for cell: Vector2i in terrain.get_used_cells():
		var kind: int = LuminaGroundEdgeSync.cell_kind_at(terrain, cell)
		if kind == 1:
			paths[cell] = true
		elif kind == 2:
			water_cells[cell] = true
			blocked[cell] = true
		if kind >= 2 and (cell.x == 0 or cell.y == 0 or cell.x == size.x - 1 or cell.y == size.y - 1):
			var atlas: Vector2i = terrain.get_cell_atlas_coords(cell)
			border.append([cell.x, cell.y, atlas.x, atlas.y])
	for layer_name: String in ["GroundPaths", "GroundPaving"]:
		var layer: TileMapLayer = chunk.get_node_or_null(layer_name) as TileMapLayer
		if layer != null:
			for cell: Vector2i in layer.get_used_cells():
				paths[cell] = true
	for b_var: Variant in (BridgesData.LIST.get(rid, []) as Array):
		var b_rect: Rect2i = b_var as Rect2i
		if b_rect.size.x > 0 and b_rect.size.y > 0:
			for by: int in range(floori(float(b_rect.position.y) / TILE), ceili(float(b_rect.end.y) / TILE)):
				for bx: int in range(floori(float(b_rect.position.x) / TILE), ceili(float(b_rect.end.x) / TILE)):
					var bc: Vector2i = Vector2i(bx, by).clamp(Vector2i.ZERO, size - Vector2i.ONE)
					paths[bc] = true
					blocked.erase(bc)
	_mark_obstacles(chunk, chunk, obstacles)
	for obs_k: Variant in obstacles:
		blocked[obs_k] = true
	var road: Dictionary = {}
	var water_link: Dictionary = {}
	var entries: Array[Vector2i] = _entries(world.get_continent_terrain(), rect, size)
	for entry: Vector2i in entries:
		if paths.has(entry) or road.has(entry):
			continue
		for cell: Vector2i in _route(entry, size, paths, blocked):
			_stamp_road(cell, size, terrain, road, paths)
	# Pastikan seluruh pintu masuk jalan benua saling terhubung dalam satu jaringan internal wilayah.
	if entries.size() >= 2:
		for _iter: int in range(entries.size() + 2):
			var comps: Array[Dictionary] = _road_components(paths)
			var entry_comp_idx: Dictionary = {}
			var best_ci: int = -1
			var best_size: int = -1
			for e: Vector2i in entries:
				var ci: int = _component_of(comps, e)
				entry_comp_idx[e] = ci
				if ci >= 0 and (comps[ci] as Dictionary).size() > best_size:
					best_size = (comps[ci] as Dictionary).size()
					best_ci = ci
			if best_ci < 0:
				break
			var target_comp: Dictionary = comps[best_ci]
			var merged_any: bool = false
			for e: Vector2i in entries:
				if int(entry_comp_idx.get(e, -1)) != best_ci:
					var bridge_path: Array[Vector2i] = _route(e, size, target_comp, blocked)
					if not bridge_path.is_empty():
						for cell: Vector2i in bridge_path:
							_stamp_road(cell, size, terrain, road, paths)
						merged_any = true
						break
			if not merged_any:
				break
	# Sambungkan sungai benua yang masuk dari tepi luar wilayah ke perairan internal (mis. lake & river).
	if not water_cells.is_empty():
		var water_avoid: Dictionary = obstacles.duplicate()
		for pk: Variant in paths:
			water_avoid[pk] = true
		var w_entries: Array[Vector2i] = _water_entries(world.get_continent_terrain(), rect, size)
		for we: Vector2i in w_entries:
			if _has_near(water_cells, we, 3):
				continue
			for cell: Vector2i in _route(we, size, water_cells, water_avoid):
				_stamp_water(cell, size, water_link, water_cells)
	var cells: Array[Array] = []
	for cell: Vector2i in road:
		cells.append([cell.x, cell.y])
	var water_out: Array[Array] = []
	for cell: Vector2i in water_link:
		water_out.append([cell.x, cell.y])
		if cell.x == 0 or cell.y == 0 or cell.x == size.x - 1 or cell.y == size.y - 1:
			border.append([cell.x, cell.y, 12, 0])
	return {"road": cells, "water": water_out, "border": border}


func _stamp_water(cell: Vector2i, size: Vector2i, water_link: Dictionary, water_cells: Dictionary) -> void:
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var wide: Vector2i = (cell + Vector2i(dx, dy)).clamp(Vector2i.ZERO, size - Vector2i.ONE)
			water_link[wide] = true
			water_cells[wide] = true


func _has_near(cells: Dictionary, center: Vector2i, radius: int) -> bool:
	for dy: int in range(-radius, radius + 1):
		for dx: int in range(-radius, radius + 1):
			if cells.has(center + Vector2i(dx, dy)):
				return true
	return false


func _water_entries(terrain: ContinentTerrain, rect: Rect2i, size: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for side: Array in [[Vector2i(0, 0), Vector2i(0, 1), Vector2i.LEFT, size.y], [Vector2i(size.x - 1, 0), Vector2i(0, 1), Vector2i.RIGHT, size.y],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i.UP, size.x], [Vector2i(0, size.y - 1), Vector2i(1, 0), Vector2i.DOWN, size.x]]:
		var run: Array[Vector2i] = []
		for n: int in int(side[3]) + 1:
			var cell: Vector2i = (side[0] as Vector2i) + (side[1] as Vector2i) * n
			var out: Vector2 = Vector2(rect.position + (cell + (side[2] as Vector2i)) * TILE) + Vector2(8, 8)
			if n < int(side[3]) and WorldLayout.region_at(out) == &"" and terrain.water_at(out) and ContinentGeography.is_land(out):
				run.append(cell)
			elif not run.is_empty():
				result.append(run[run.size() / 2])
				run.clear()
	return result


func _stamp_road(cell: Vector2i, size: Vector2i, terrain: TileMapLayer, road: Dictionary, paths: Dictionary) -> void:
	for dy: int in 2:
		for dx: int in 2:
			var wide: Vector2i = (cell + Vector2i(dx, dy)).clamp(Vector2i.ZERO, size - Vector2i.ONE)
			if LuminaGroundEdgeSync.cell_kind_at(terrain, wide) != 2:
				road[wide] = true
				paths[wide] = true


func _road_components(paths: Dictionary) -> Array[Dictionary]:
	var visited: Dictionary = {}
	var out: Array[Dictionary] = []
	var dirs8: Array[Vector2i] = [
		Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
		Vector2i(-1, 0), Vector2i(1, 0),
		Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
	]
	for k: Variant in paths:
		var start: Vector2i = k as Vector2i
		if visited.has(start):
			continue
		var comp: Dictionary = {}
		var q: Array[Vector2i] = [start]
		visited[start] = true
		comp[start] = true
		while not q.is_empty():
			var cur: Vector2i = q.pop_front()
			for d: Vector2i in dirs8:
				var nxt: Vector2i = cur + d
				if paths.has(nxt) and not visited.has(nxt):
					visited[nxt] = true
					comp[nxt] = true
					q.append(nxt)
		out.append(comp)
	return out


func _component_of(comps: Array[Dictionary], target: Vector2i) -> int:
	for ci: int in comps.size():
		var comp: Dictionary = comps[ci]
		for dy: int in range(-2, 3):
			for dx: int in range(-2, 3):
				if comp.has(target + Vector2i(dx, dy)):
					return ci
	return -1


## Satu titik tengah untuk tiap kelompok petak jalan yang menyentuh batas dari luar.
func _entries(terrain: ContinentTerrain, rect: Rect2i, size: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for side: Array in [[Vector2i(0, 0), Vector2i(0, 1), Vector2i.LEFT, size.y], [Vector2i(size.x - 1, 0), Vector2i(0, 1), Vector2i.RIGHT, size.y],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i.UP, size.x], [Vector2i(0, size.y - 1), Vector2i(1, 0), Vector2i.DOWN, size.x]]:
		var run: Array[Vector2i] = []
		for n: int in int(side[3]) + 1:
			var cell: Vector2i = (side[0] as Vector2i) + (side[1] as Vector2i) * n
			# Dua petak ke luar: jalan yang hanya menyusuri batas tidak dihitung pintu masuk; abaikan batas rapat antardistrik.
			var out: Vector2 = Vector2(rect.position + (cell + (side[2] as Vector2i)) * TILE) + Vector2(8, 8)
			if n < int(side[3]) and WorldLayout.region_at(out) == &"" and terrain.road_at(out) and terrain.road_at(out + Vector2(side[2] as Vector2i) * 32.0):
				run.append(cell)
			elif not run.is_empty():
				result.append(run[run.size() / 2])
				run.clear()
	return result


func _mark_obstacles(node: Node, chunk: Node2D, blocked: Dictionary) -> void:
	for child: Node in node.get_children():
		var sprite: Sprite2D = child as Sprite2D
		if sprite != null and sprite.visible and sprite.texture != null:
			var at: Vector2 = sprite.global_position - chunk.global_position
			var box: Rect2 = Rect2(at + sprite.offset - (sprite.get_rect().size * 0.5 if sprite.centered else Vector2.ZERO), sprite.get_rect().size)
			# Tajuk pohon boleh dilewati di belakangnya; hanya kaki gambar yang dihindari.
			if box.size.y > 64.0:
				var foot: float = box.size.y * (0.75 if box.size.x > 120.0 else 0.15)
				box = Rect2(box.position.x, box.end.y - foot, box.size.x, foot)
			if not String(sprite.name).begins_with("Shadow"):
				_mark_box(box.grow(6.0), blocked)
		_mark_obstacles(child, chunk, blocked)


func _mark_box(box: Rect2, blocked: Dictionary) -> void:
	if box.size.x > 480.0:
		return
	for y: int in range(floori(box.position.y / TILE), ceili(box.end.y / TILE)):
		for x: int in range(floori(box.position.x / TILE), ceili(box.end.x / TILE)):
			blocked[Vector2i(x, y)] = true


func _route(start: Vector2i, size: Vector2i, goals: Dictionary, blocked: Dictionary) -> Array[Vector2i]:
	var cost: Dictionary = {start: 0}
	var from: Dictionary = {}
	var buckets: Dictionary = {0: [start]}
	var level: int = 0
	var area: Rect2i = Rect2i(Vector2i.ZERO, size)
	while not buckets.is_empty():
		while not buckets.has(level):
			level += 1
		var row: Array = buckets[level]
		buckets.erase(level)
		for cell: Vector2i in row:
			if int(cost[cell]) < level:
				continue
			if goals.has(cell):
				var path: Array[Vector2i] = [cell]
				while from.has(path[-1]):
					path.append(from[path[-1]])
				return path
			for step: Vector2i in DIRS:
				var next: Vector2i = cell + step
				if not area.has_point(next):
					continue
				var total: int = level + 1 + (AVOID_COST if blocked.has(next) or blocked.has(next + Vector2i.ONE) else 0)
				if total < int(cost.get(next, 1 << 30)):
					cost[next] = total
					from[next] = cell
					if not buckets.has(total):
						buckets[total] = []
					buckets[total].append(next)
	return []

extends SceneTree
## Segarkan layer GroundEdge (tepian rumput bergerigi, pantai pasir-sungai, & transisi tanah-pasir)
## berdasarkan GroundTerrain yang SUDAH ada di tiap .tscn — TIDAK mengubah editan manual GroundTerrain!

const OUTDOOR_REGIONS: Array[String] = [
	"village", "lake", "meadow", "forest", "deepwood", "river",
	"swamp", "snow", "road",
]

const REGIONS: Array[String] = [
	"village", "lake", "meadow", "forest", "deepwood", "river",
	"swamp", "snow", "road", "kgate", "kpasar", "kakademi", "kbawah", "kpermukiman",
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var only_env: String = OS.get_environment("ONLY_REGIONS").strip_edges()
	var list: Array[String] = []
	if not only_env.is_empty():
		for item: String in only_env.split(",", false):
			list.append(item.strip_edges())
	else:
		list = OUTDOOR_REGIONS if OS.get_environment("ONLY_OUTDOOR") == "1" else REGIONS
	for rid: String in list:
		_refresh_region(rid)
	print_rich("[color=green]Selesai! Semua GroundEdge telah disegarkan sesuai GroundTerrain saat ini.[/color]")
	quit(0)


func _refresh_region(rid: String) -> void:
	var scene_path: String = "res://maps/%s.tscn" % rid
	var packed: PackedScene = ResourceLoader.load(scene_path) as PackedScene
	if packed == null:
		return
	var root: Node2D = packed.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
	var terrain: TileMapLayer = root.get_node_or_null("GroundTerrain") as TileMapLayer
	var edge_layer: TileMapLayer = root.get_node_or_null("GroundEdge") as TileMapLayer
	if terrain == null or edge_layer == null:
		root.free()
		return

	var is_city: bool = rid.begins_with("k")
	var farm_cells: Dictionary = {}
	for fname: String in ["FarmSoil", "GroundFarm"]:
		var ftml: TileMapLayer = root.get_node_or_null(fname) as TileMapLayer
		if ftml != null:
			for fc: Vector2i in ftml.get_used_cells():
				farm_cells[fc] = true

	# Baca klasifikasi langsung dari ubin GroundTerrain yang ada:
	# 0=rumput, 1=jalan/paving, 2=air, 3=pasir, 4=salju/rawa/lainnya
	var cell_kind: Dictionary = {}
	var used: Array[Vector2i] = terrain.get_used_cells()
	for c: Vector2i in used:
		var ac: Vector2i = terrain.get_cell_atlas_coords(c)
		if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
			cell_kind[c] = 2  # air
		elif ac.y == 0 and ac.x >= 8 and ac.x < 12:
			cell_kind[c] = 3  # pasir
		elif (ac.y == 0 and ac.x >= 4 and ac.x < 8) or (ac.y == 1 and ac.x < 4) or (ac.y == 9 and ac.x < 8):
			cell_kind[c] = 1  # jalan tanah / paving
		elif ac.y == 0 and ac.x < 4:
			cell_kind[c] = 0  # rumput hijau
		else:
			cell_kind[c] = 4  # salju/rawa/lainnya

	var use_steep: bool = not is_city and rid != "snow" and rid != "swamp"
	edge_layer.clear()
	for c: Vector2i in used:
		if farm_cells.has(c):
			continue
		var k: int = int(cell_kind.get(c, 4))
		var h: int = absi(c.x * 37 + c.y * 73 + c.x * c.y * 11)
		if k == 2:
			if use_steep:
				var bn: bool = cell_kind.has(c + Vector2i(0, -1)) and int(cell_kind[c + Vector2i(0, -1)]) != 2
				var be: bool = cell_kind.has(c + Vector2i(1, 0)) and int(cell_kind[c + Vector2i(1, 0)]) != 2
				var bs: bool = cell_kind.has(c + Vector2i(0, 1)) and int(cell_kind[c + Vector2i(0, 1)]) != 2
				var bw: bool = cell_kind.has(c + Vector2i(-1, 0)) and int(cell_kind[c + Vector2i(-1, 0)]) != 2
				var bnw: bool = cell_kind.has(c + Vector2i(-1, -1)) and int(cell_kind[c + Vector2i(-1, -1)]) != 2
				var bne: bool = cell_kind.has(c + Vector2i(1, -1)) and int(cell_kind[c + Vector2i(1, -1)]) != 2
				var bse: bool = cell_kind.has(c + Vector2i(1, 1)) and int(cell_kind[c + Vector2i(1, 1)]) != 2
				var bsw: bool = cell_kind.has(c + Vector2i(-1, 1)) and int(cell_kind[c + Vector2i(-1, 1)]) != 2
				var b_atlas: Vector2i = MapBuilderHelper.bank_edge_8dir(bn, be, bs, bw, bnw, bne, bse, bsw, ((c.x + c.y) & 1) == 1)
				if b_atlas.x >= 0:
					edge_layer.set_cell(c, 0, b_atlas, 0)
				elif terrain.get_cell_atlas_coords(c).y == 1:
					var wd: int = 0
					if int(cell_kind.get(c + Vector2i(0, -1), -1)) == 2 and terrain.get_cell_atlas_coords(c + Vector2i(0, -1)).y == 0:
						wd |= 1
					if int(cell_kind.get(c + Vector2i(1, 0), -1)) == 2 and terrain.get_cell_atlas_coords(c + Vector2i(1, 0)).y == 0:
						wd |= 2
					if int(cell_kind.get(c + Vector2i(0, 1), -1)) == 2 and terrain.get_cell_atlas_coords(c + Vector2i(0, 1)).y == 0:
						wd |= 4
					if int(cell_kind.get(c + Vector2i(-1, 0), -1)) == 2 and terrain.get_cell_atlas_coords(c + Vector2i(-1, 0)).y == 0:
						wd |= 8
					if wd > 0:
						edge_layer.set_cell(c, 0, Vector2i(wd, 18), 0)
			else:
				# Air menyentuh daratan -> tepian pantai datar (Baris 5)
				var smask: int = 0
				if cell_kind.has(c + Vector2i(0, -1)) and int(cell_kind[c + Vector2i(0, -1)]) != 2:
					smask |= 1
				if cell_kind.has(c + Vector2i(1, 0)) and int(cell_kind[c + Vector2i(1, 0)]) != 2:
					smask |= 2
				if cell_kind.has(c + Vector2i(0, 1)) and int(cell_kind[c + Vector2i(0, 1)]) != 2:
					smask |= 4
				if cell_kind.has(c + Vector2i(-1, 0)) and int(cell_kind[c + Vector2i(-1, 0)]) != 2:
					smask |= 8
				if smask > 0:
					var alt_s: int = 0
					if (smask == 1 or smask == 4) and (h % 2 == 1):
						alt_s = TileSetAtlasSource.TRANSFORM_FLIP_H
					elif (smask == 2 or smask == 8) and (h % 2 == 1):
						alt_s = TileSetAtlasSource.TRANSFORM_FLIP_V
					edge_layer.set_cell(c, 0, Vector2i(smask, 5), alt_s)
		elif not is_city and (k == 1 or k == 3 or k == 4):
			# Jalan / pasir / salju / rawa menyentuh rumput hijau -> tepian rumput organik 8-arah penuh (Baris 4 & 11..13)
			var gn: bool = int(cell_kind.get(c + Vector2i(0, -1), -1)) == 0
			var ge_b: bool = int(cell_kind.get(c + Vector2i(1, 0), -1)) == 0
			var gs_b: bool = int(cell_kind.get(c + Vector2i(0, 1), -1)) == 0
			var gw_b: bool = int(cell_kind.get(c + Vector2i(-1, 0), -1)) == 0
			var gnw: bool = int(cell_kind.get(c + Vector2i(-1, -1), -1)) == 0
			var gne: bool = int(cell_kind.get(c + Vector2i(1, -1), -1)) == 0
			var gse: bool = int(cell_kind.get(c + Vector2i(1, 1), -1)) == 0
			var gsw: bool = int(cell_kind.get(c + Vector2i(-1, 1), -1)) == 0
			var g_atlas: Vector2i = MapBuilderHelper.grass_edge_8dir(gn, ge_b, gs_b, gw_b, gnw, gne, gse, gsw, ((c.x + c.y) & 1) == 1)
			if g_atlas.x >= 0:
				edge_layer.set_cell(c, 0, g_atlas, 0)
			elif k == 3:
				# Pasir menyentuh jalan tanah -> transisi tanah-pasir (Baris 6)
				var dmask: int = 0
				if cell_kind.has(c + Vector2i(0, -1)) and int(cell_kind[c + Vector2i(0, -1)]) == 1:
					dmask |= 1
				if cell_kind.has(c + Vector2i(1, 0)) and int(cell_kind[c + Vector2i(1, 0)]) == 1:
					dmask |= 2
				if cell_kind.has(c + Vector2i(0, 1)) and int(cell_kind[c + Vector2i(0, 1)]) == 1:
					dmask |= 4
				if cell_kind.has(c + Vector2i(-1, 0)) and int(cell_kind[c + Vector2i(-1, 0)]) == 1:
					dmask |= 8
				if dmask > 0:
					var alt_d: int = 0
					if (dmask == 1 or dmask == 4) and (h % 2 == 1):
						alt_d = TileSetAtlasSource.TRANSFORM_FLIP_H
					elif (dmask == 2 or dmask == 8) and (h % 2 == 1):
						alt_d = TileSetAtlasSource.TRANSFORM_FLIP_V
					edge_layer.set_cell(c, 0, Vector2i(dmask, 6), alt_d)

	MapBuilderHelper.save_scene(root, scene_path)

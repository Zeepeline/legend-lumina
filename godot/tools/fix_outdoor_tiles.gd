extends SceneTree
## T-16 — Rapikan ubin GroundTerrain, GroundEdge, GroundDeco, & perbatasan antar-wilayah
## untuk seluruh 9 wilayah luar kota:
##   village, lake, river, forest, deepwood, snow, meadow, swamp, road.
##
## Yang dikerjakan secara deterministik & aman terhadap entitas/jembatan:
##   1) Hapus titik ubin terisolasi (1 sel nyasar di rumput/air) & serpihan pasir lepas.
##   2) Ratakan gerigi/tonjolan tajam 1-ubin di jalan tanah, tepi pasir, dan tepi sungai
##      tanpa memutus jalan setapak sempit atau mengubah kolisi entitas/jembatan.
##   3) Selaraskan sambungan jalan, sungai, & pantai pasir di perbatasan bersama WorldLayout.
##   4) Ubah batas lurus keras snow<->meadow dan river<->swamp menjadi transisi bioma bergelombang organik.
##   5) Bersihkan GroundDeco yang tidak sesuai & segarkan ulang seluruh GroundEdge (0 mismatch).
##
## Jalankan: Godot --headless --audio-driver Dummy --path godot --script res://tools/fix_outdoor_tiles.gd

const OUTDOOR_MAPS: Array[String] = [
	"village", "lake", "river", "forest", "deepwood", "snow", "meadow", "swamp", "road"
]


static func _hash(x: int, y: int) -> int:
	return absi(x * 37 + y * 73 + x * y * 11)


static func _classify(ac: Vector2i) -> int:
	# 0=grass, 1=dirt, 2=sand, 3=water, 4=paving, 5=snow, 6=swamp, 7=other
	if ac.x < 0:
		return -1
	if ac.y == 0:
		if ac.x < 4: return 0
		if ac.x < 8: return 1
		if ac.x < 12: return 2
		return 3
	if ac.y == 1:
		if ac.x < 4: return 4
		if ac.x < 8: return 5
		if ac.x < 12: return 6
		return 3
	if ac.y == 9 and ac.x < 4:
		return 4
	return 7


static func _atlas_for_kind(k: int, x: int, y: int, rid: String) -> Vector2i:
	var h: int = _hash(x, y)
	match k:
		0:
			var gx: int = 3 if (h % 8 == 0) else (h % 3)
			return Vector2i(gx, 0)
		1:
			return Vector2i(4 + (h % 4), 0)
		2:
			return Vector2i(8 + (h % 4), 0)
		3:
			var wy: int = 1 if (rid == "snow" or rid == "swamp") else 0
			return Vector2i(12 + (h % 4), wy)
		4:
			return Vector2i(h % 4, 1)
		5:
			return Vector2i(4 + (h % 4), 1)
		6:
			return Vector2i(8 + (h % 4), 1)
		_:
			return Vector2i(0, 0)


static func _is_grass_only_deco(ac: Vector2i) -> bool:
	if ac.y == 7:
		return ac.x < 9 or ac.x >= 13
	if ac.y == 8:
		return ac.x < 4
	return false


func _init() -> void:
	var roots: Dictionary = {}
	var grids: Dictionary = {}
	var dims: Dictionary = {}
	var origs: Dictionary = {}
	var protected_land: Dictionary = {}  # sel yang tidak boleh diubah jadi air (ada entitas/spawn/portal/prop)
	var protected_any: Dictionary = {}   # sel jembatan/pintu yang tidak boleh disentuh

	# 1. Muat semua 9 peta & bangun peta grid + masker proteksi
	for rid: String in OUTDOOR_MAPS:
		var path: String = "res://maps/%s.tscn" % rid
		var packed: PackedScene = ResourceLoader.load(path) as PackedScene
		if packed == null:
			push_warning("fix_outdoor_tiles: gagal memuat %s" % path)
			continue
		var r: Node2D = packed.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
		var gt: TileMapLayer = r.get_node_or_null("GroundTerrain") as TileMapLayer
		if gt == null:
			r.free()
			continue
		var rect: Rect2i = gt.get_used_rect()
		var w: int = rect.size.x
		var h: int = rect.size.y
		var grid: Array[int] = []
		grid.resize(w * h)
		for y: int in h:
			for x: int in w:
				var cell: Vector2i = Vector2i(rect.position.x + x, rect.position.y + y)
				grid[y * w + x] = _classify(gt.get_cell_atlas_coords(cell))

		roots[rid] = r
		grids[rid] = grid
		origs[rid] = grid.duplicate()
		dims[rid] = rect

		var p_land: Dictionary = {}
		var p_any: Dictionary = {}
		_collect_protected(r, rid, rect, p_land, p_any)
		protected_land[rid] = p_land
		protected_any[rid] = p_any

	# 2. Pembersihan morfologis intra-peta (titik nyasar, konversi sabuk pasir datar ke rumput v4, gerigi 1-ubin)
	for rid: String in OUTDOOR_MAPS:
		if not grids.has(rid):
			continue
		var grid: Array[int] = grids[rid] as Array[int]
		var rect: Rect2i = dims[rid] as Rect2i
		var p_land: Dictionary = protected_land[rid] as Dictionary
		var p_any: Dictionary = protected_any[rid] as Dictionary
		if rid == "snow":
			for gi: int in grid.size():
				if grid[gi] == 2:
					grid[gi] = 5
		elif rid == "swamp":
			for gi: int in grid.size():
				if grid[gi] == 2:
					grid[gi] = 6
		else:
			for gi: int in grid.size():
				if grid[gi] == 2:
					grid[gi] = 0
		_clean_intra_map(rid, grid, rect.size.x, rect.size.y, p_land, p_any)

	# 3. Penyelarasan tepi bersama antar-wilayah & transisi bioma organik (snow<->meadow, river<->swamp)
	_harmonize_borders(grids, dims, protected_land, protected_any)

	# 4. Pemulusan ulang ringan khusus tepi setelah penyelarasan perbatasan (agar tidak ada gigi baru)
	for rid: String in OUTDOOR_MAPS:
		if not grids.has(rid):
			continue
		var grid: Array[int] = grids[rid] as Array[int]
		var rect: Rect2i = dims[rid] as Rect2i
		var p_land: Dictionary = protected_land[rid] as Dictionary
		var p_any: Dictionary = protected_any[rid] as Dictionary
		_remove_isolated_1tile(grid, rect.size.x, rect.size.y, p_land, p_any)

	# 5. Terapkan ke GroundTerrain, bersihkan GroundDeco, & segarkan GroundEdge, lalu simpan .tscn
	var only_env: String = OS.get_environment("ONLY_MAP").strip_edges()
	var only_list: Array[String] = []
	if not only_env.is_empty():
		for part: String in only_env.split(",", false):
			var p_clean: String = part.strip_edges()
			if not p_clean.is_empty():
				only_list.append(p_clean)
	var total_changed: int = 0
	for rid: String in OUTDOOR_MAPS:
		if not roots.has(rid):
			continue
		var r: Node2D = roots[rid] as Node2D
		if not only_list.is_empty() and not only_list.has(rid):
			r.free()
			continue
		var gt: TileMapLayer = r.get_node_or_null("GroundTerrain") as TileMapLayer
		var ge: TileMapLayer = r.get_node_or_null("GroundEdge") as TileMapLayer
		var gd: TileMapLayer = r.get_node_or_null("GroundDeco") as TileMapLayer
		var rect: Rect2i = dims[rid] as Rect2i
		var w: int = rect.size.x
		var h: int = rect.size.y
		var grid: Array[int] = grids[rid] as Array[int]
		var orig: Array[int] = origs[rid] as Array[int]

		var changed: int = 0
		for y: int in h:
			for x: int in w:
				var k: int = grid[y * w + x]
				if k != orig[y * w + x]:
					var cell: Vector2i = Vector2i(rect.position.x + x, rect.position.y + y)
					gt.set_cell(cell, 0, _atlas_for_kind(k, cell.x, cell.y, rid))
					changed += 1

		var deco_cleaned: int = 0
		if gd != null:
			for dc: Vector2i in gd.get_used_cells():
				var lx: int = dc.x - rect.position.x
				var ly: int = dc.y - rect.position.y
				if lx < 0 or lx >= w or ly < 0 or ly >= h:
					continue
				var kd: int = grid[ly * w + lx]
				var dac: Vector2i = gd.get_cell_atlas_coords(dc)
				if kd == 3 or kd == 2 or kd == 5 or kd == 6:
					gd.erase_cell(dc)
					deco_cleaned += 1
				elif (kd == 1 or kd == 4) and _is_grass_only_deco(dac):
					gd.erase_cell(dc)
					deco_cleaned += 1

		if ge != null:
			var farm_cells: Dictionary = {}
			for fname: String in ["FarmSoil", "GroundFarm"]:
				var ftml: TileMapLayer = r.get_node_or_null(fname) as TileMapLayer
				if ftml != null:
					for fc: Vector2i in ftml.get_used_cells():
						farm_cells[fc] = true
			_rebuild_ground_edge(ge, gt, rid, grid, rect, farm_cells)

		total_changed += changed
		MapBuilderHelper.save_scene(r, "res://maps/%s.tscn" % rid)
		print_rich("[b]%-9s[/b]: %3d sel GroundTerrain dirapikan | %2d GroundDeco dibersihkan | GroundEdge disegarkan" % [
			rid, changed, deco_cleaned
		])

	roots.clear()
	print_rich("[color=green]fix_outdoor_tiles: selesai merapikan 9 wilayah luar kota (total %d sel diubah).[/color]" % total_changed)
	quit(0)


func _collect_protected(
	root: Node2D,
	rid: String,
	rect: Rect2i,
	p_land: Dictionary,
	p_any: Dictionary
) -> void:
	# Lindungi semua area jembatan (+1 ubin tepi)
	var b_rects: Array[Rect2i] = []
	if BridgesData.LIST.has(StringName(rid)):
		for br_v: Variant in BridgesData.LIST[StringName(rid)] as Array:
			b_rects.append(br_v as Rect2i)
	for ch: Node in root.get_children():
		if ch is Sprite2D and ch.name.begins_with("Bridge"):
			var bs: Sprite2D = ch as Sprite2D
			if bs.texture != null:
				var sz: Vector2 = bs.texture.get_size() * bs.scale
				var bp: Vector2 = bs.position - (sz * 0.5 if bs.centered else Vector2.ZERO)
				b_rects.append(Rect2i(int(bp.x), int(bp.y), int(sz.x), int(sz.y)))
	for br: Rect2i in b_rects:
		for ty: int in range(floori(br.position.y / 16.0) - 1, ceili(br.end.y / 16.0) + 1):
			for tx: int in range(floori(br.position.x / 16.0) - 1, ceili(br.end.x / 16.0) + 1):
				var lx: int = tx - rect.position.x
				var ly: int = ty - rect.position.y
				if lx >= 0 and lx < rect.size.x and ly >= 0 and ly < rect.size.y:
					p_any[Vector2i(lx, ly)] = true
					p_land[Vector2i(lx, ly)] = true

	# Lindungi sel di sekitar semua aktor, peti, spawn, portal, dan bangunan agar tidak terendam air
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for c: Node in cur.get_children():
			stack.append(c)
		if not (cur is Node2D):
			continue
		var n2: Node2D = cur as Node2D
		var nm: String = n2.name
		var is_actor_or_marker: bool = (
			cur is NpcActor or cur is EnemyBase or cur is Portal
			or cur is SpawnPoint or cur is FishingSpot or cur is SeatInteractable
			or cur is ReadableProp or nm.contains("Chest") or nm.begins_with("Door") or nm.begins_with("From")
			or nm.begins_with("Bld") or nm.begins_with("House") or nm.begins_with("Well")
			or nm.begins_with("Campfire") or nm.begins_with("Farm")
		)
		if not is_actor_or_marker:
			continue
		var gp: Vector2 = n2.position
		var p: Node = n2.get_parent()
		while p != null and p != root:
			if p is Node2D:
				gp += (p as Node2D).position
			p = p.get_parent()
		var cx: int = floori(gp.x / 16.0) - rect.position.x
		var cy: int = floori(gp.y / 16.0) - rect.position.y
		for oy: int in range(-1, 2):
			for ox: int in range(-1, 2):
				var lx: int = cx + ox
				var ly: int = cy + oy
				if lx >= 0 and lx < rect.size.x and ly >= 0 and ly < rect.size.y:
					p_land[Vector2i(lx, ly)] = true


func _clean_intra_map(
	rid: String,
	grid: Array[int],
	w: int,
	h: int,
	p_land: Dictionary,
	p_any: Dictionary
) -> void:
	# A) Hapus titik 1-sel terisolasi penuh (confetti di rumput & titik pasir/rumput di tengah kolam/sungai)
	_remove_isolated_1tile(grid, w, h, p_land, p_any)

	# B) Hapus serpihan kecil pasir/tanah lepas (<= 3 sel) yang tidak menyentuh air dan tidak di bawah prop
	var vis: Array[bool] = []
	vis.resize(w * h)
	vis.fill(false)
	for sy: int in range(1, h - 1):
		for sx: int in range(1, w - 1):
			var idx: int = sy * w + sx
			var k: int = grid[idx]
			if vis[idx] or (k != 1 and k != 2):
				continue
			var comp: Array[Vector2i] = []
			var q: Array[Vector2i] = [Vector2i(sx, sy)]
			vis[idx] = true
			var touches_water: bool = false
			var touches_border: bool = false
			var is_prot: bool = false
			var nbr_counts: Dictionary = {}
			while not q.is_empty():
				var cur: Vector2i = q.pop_back()
				comp.append(cur)
				if p_any.has(cur) or p_land.has(cur):
					is_prot = true
				if cur.x == 0 or cur.x == w - 1 or cur.y == 0 or cur.y == h - 1:
					touches_border = true
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nx: int = cur.x + d.x
					var ny: int = cur.y + d.y
					if nx < 0 or nx >= w or ny < 0 or ny >= h:
						continue
					var nk: int = grid[ny * w + nx]
					if nk == k:
						if not vis[ny * w + nx]:
							vis[ny * w + nx] = true
							q.append(Vector2i(nx, ny))
					else:
						if nk == 3:
							touches_water = true
						nbr_counts[nk] = int(nbr_counts.get(nk, 0)) + 1
			if is_prot or touches_border:
				continue
			# Serpihan 1-2 sel di tengah air (mis. deepwood/meadow) -> serap ke air
			if comp.size() <= 2 and nbr_counts.size() == 1 and nbr_counts.has(3):
				for cc: Vector2i in comp:
					grid[cc.y * w + cc.x] = 3
				continue
			# Serpihan pasir lepas (<= 3 sel) yang tidak menyentuh air & dikelilingi rumput -> serap ke rumput
			if k == 2 and comp.size() <= 3 and not touches_water and int(nbr_counts.get(0, 0)) >= comp.size() * 2:
				for cc: Vector2i in comp:
					grid[cc.y * w + cc.x] = 0
				continue
			# Serpihan tanah nyasar (<= 2 sel) yang jauh dari jalan/bangunan & 100% dikelilingi rumput -> serap ke rumput
			if k == 1 and comp.size() <= 2 and nbr_counts.size() == 1 and nbr_counts.has(0):
				for cc: Vector2i in comp:
					grid[cc.y * w + cc.x] = 0

	# C) Ratakan gerigi 1-ubin tajam (>= 3 tetangga kardinal sama) pada jalan, pantai, & tepi sungai (2 pass)
	for _pass: int in 2:
		var snap: Array[int] = grid.duplicate()
		for y: int in range(1, h - 1):
			for x: int in range(1, w - 1):
				var cell_v: Vector2i = Vector2i(x, y)
				if p_any.has(cell_v):
					continue
				var cur: int = snap[y * w + x]
				var n: int = snap[(y - 1) * w + x]
				var s: int = snap[(y + 1) * w + x]
				var e: int = snap[y * w + (x + 1)]
				var we: int = snap[y * w + (x - 1)]
				var cnt: Dictionary = {}
				for nb: int in [n, s, e, we]:
					cnt[nb] = int(cnt.get(nb, 0)) + 1
				var best_k: int = -1
				var best_c: int = 0
				for cand: int in cnt:
					if cand != cur and int(cnt[cand]) >= 3 and int(cnt[cand]) > best_c:
						best_c = int(cnt[cand])
						best_k = cand
				if best_k < 0:
					continue
				# Jangan ubah sel terproteksi menjadi air!
				if best_k == 3 and p_land.has(cell_v):
					continue
				# Jangan pernah memutus jalan setapak sempit 1-ubin:
				# hanya pangkas gigi jalan tanah (cur==1 -> grass 0) jika tetangga tanah satu-satunya
				# punya >= 2 tetangga tanah lain (artinya ini gigi samping jalan lebar, bukan ujung setapak!).
				if cur == 1 and best_k == 0:
					var single_nb: Vector2i = Vector2i(-1, -1)
					for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						if snap[(y + d.y) * w + (x + d.x)] == 1:
							single_nb = Vector2i(x + d.x, y + d.y)
							break
					if single_nb.x >= 0:
						var nb_dirt: int = 0
						for d2: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
							var tx: int = single_nb.x + d2.x
							var ty: int = single_nb.y + d2.y
							if tx >= 0 and tx < w and ty >= 0 and ty < h and snap[ty * w + tx] == 1:
								nb_dirt += 1
						if nb_dirt < 3:
							continue
					if rid == "village" and p_land.has(cell_v):
						continue
				# Jangan hilangkan sabuk pasir tunggal di antara air & rumput (cur==2, menyentuh air)
				if cur == 2 and best_k == 0:
					if n == 3 or s == 3 or e == 3 or we == 3:
						continue
				grid[y * w + x] = best_k


func _remove_isolated_1tile(
	grid: Array[int],
	w: int,
	h: int,
	p_land: Dictionary,
	p_any: Dictionary
) -> void:
	var snap: Array[int] = grid.duplicate()
	for y: int in range(1, h - 1):
		for x: int in range(1, w - 1):
			var cell_v: Vector2i = Vector2i(x, y)
			if p_any.has(cell_v):
				continue
			var cur: int = snap[y * w + x]
			var nbs: Array[int] = [
				snap[(y - 1) * w + x],
				snap[(y + 1) * w + x],
				snap[y * w + (x + 1)],
				snap[y * w + (x - 1)],
			]
			if nbs.has(cur):
				continue
			# Pilih tetangga dominan
			var cnt: Dictionary = {}
			var best_k: int = nbs[0]
			var best_c: int = 0
			for nb: int in nbs:
				var c: int = int(cnt.get(nb, 0)) + 1
				cnt[nb] = c
				if c > best_c:
					best_c = c
					best_k = nb
			if best_k == 3 and p_land.has(cell_v):
				continue
			grid[y * w + x] = best_k


func _harmonize_borders(
	grids: Dictionary,
	dims: Dictionary,
	protected_land: Dictionary,
	protected_any: Dictionary
) -> void:
	# A) Transisi bioma organik bergelombang untuk snow<->meadow dan river<->swamp
	_feather_snow_meadow(grids, dims, protected_land, protected_any)
	_feather_river_swamp(grids, dims, protected_land, protected_any)

	# B) Selaraskan semua tepi bersama antar-wilayah berbioma senada (jalan, sungai, & pantai)
	var ids: Array[String] = []
	for rid: String in OUTDOOR_MAPS:
		if grids.has(rid):
			ids.append(rid)

	for i: int in ids.size():
		var a: String = ids[i]
		var ra: Rect2i = (WorldLayout.REGIONS[StringName(a)] as Dictionary)["rect"] as Rect2i
		for j: int in range(i + 1, ids.size()):
			var b: String = ids[j]
			if (a == "snow" and b == "meadow") or (a == "meadow" and b == "snow"):
				continue
			if (a == "river" and b == "swamp") or (a == "swamp" and b == "river"):
				continue
			var rb: Rect2i = (WorldLayout.REGIONS[StringName(b)] as Dictionary)["rect"] as Rect2i
			var ox0: int = maxi(ra.position.x, rb.position.x)
			var ox1: int = mini(ra.end.x, rb.end.x)
			var oy0: int = maxi(ra.position.y, rb.position.y)
			var oy1: int = mini(ra.end.y, rb.end.y)

			if ox1 - ox0 >= 32 and (ra.end.y == rb.position.y or rb.end.y == ra.position.y):
				var top_id: String = a if ra.end.y == rb.position.y else b
				var bot_id: String = b if ra.end.y == rb.position.y else a
				var rt: Rect2i = (WorldLayout.REGIONS[StringName(top_id)] as Dictionary)["rect"] as Rect2i
				var rbt: Rect2i = (WorldLayout.REGIONS[StringName(bot_id)] as Dictionary)["rect"] as Rect2i
				var g1: Array[int] = grids[top_id] as Array[int]
				var g2: Array[int] = grids[bot_id] as Array[int]
				var d1: Rect2i = dims[top_id] as Rect2i
				var d2: Rect2i = dims[bot_id] as Rect2i
				var w1: int = d1.size.x
				var h1: int = d1.size.y
				var w2: int = d2.size.x
				var pl1: Dictionary = protected_land[top_id] as Dictionary
				var pl2: Dictionary = protected_land[bot_id] as Dictionary
				var pa1: Dictionary = protected_any[top_id] as Dictionary
				var pa2: Dictionary = protected_any[bot_id] as Dictionary
				for gx: int in range(ox0, ox1, 16):
					var x1: int = (gx - rt.position.x) / 16 - d1.position.x
					var y1: int = h1 - 1
					var x2: int = (gx - rbt.position.x) / 16 - d2.position.x
					var y2: int = 0
					if x1 < 0 or x1 >= w1 or x2 < 0 or x2 >= w2:
						continue
					var k1: int = g1[y1 * w1 + x1]
					var k2: int = g2[y2 * w2 + x2]
					if k1 == k2:
						continue
					_resolve_border_pair(g1, w1, h1, x1, y1, Vector2i(0, -1), pl1, pa1,
						g2, w2, d2.size.y, x2, y2, Vector2i(0, 1), pl2, pa2)

			elif oy1 - oy0 >= 32 and (ra.end.x == rb.position.x or rb.end.x == ra.position.x):
				var left_id: String = a if ra.end.x == rb.position.x else b
				var right_id: String = b if ra.end.x == rb.position.x else a
				var rl: Rect2i = (WorldLayout.REGIONS[StringName(left_id)] as Dictionary)["rect"] as Rect2i
				var rr: Rect2i = (WorldLayout.REGIONS[StringName(right_id)] as Dictionary)["rect"] as Rect2i
				var g1: Array[int] = grids[left_id] as Array[int]
				var g2: Array[int] = grids[right_id] as Array[int]
				var d1: Rect2i = dims[left_id] as Rect2i
				var d2: Rect2i = dims[right_id] as Rect2i
				var w1: int = d1.size.x
				var h1: int = d1.size.y
				var w2: int = d2.size.x
				var h2: int = d2.size.y
				var pl1: Dictionary = protected_land[left_id] as Dictionary
				var pl2: Dictionary = protected_land[right_id] as Dictionary
				var pa1: Dictionary = protected_any[left_id] as Dictionary
				var pa2: Dictionary = protected_any[right_id] as Dictionary
				for gy: int in range(oy0, oy1, 16):
					var x1: int = w1 - 1
					var y1: int = (gy - rl.position.y) / 16 - d1.position.y
					var x2: int = 0
					var y2: int = (gy - rr.position.y) / 16 - d2.position.y
					if y1 < 0 or y1 >= h1 or y2 < 0 or y2 >= h2:
						continue
					var k1: int = g1[y1 * w1 + x1]
					var k2: int = g2[y2 * w2 + x2]
					if k1 == k2:
						continue
					_resolve_border_pair(g1, w1, h1, x1, y1, Vector2i(-1, 0), pl1, pa1,
						g2, w2, h2, x2, y2, Vector2i(1, 0), pl2, pa2)


func _resolve_border_pair(
	g1: Array[int], w1: int, h1: int, x1: int, y1: int, in1: Vector2i, pl1: Dictionary, pa1: Dictionary,
	g2: Array[int], w2: int, h2: int, x2: int, y2: int, in2: Vector2i, pl2: Dictionary, pa2: Dictionary
) -> void:
	var k1: int = g1[y1 * w1 + x1]
	var k2: int = g2[y2 * w2 + x2]
	var v1: Vector2i = Vector2i(x1, y1)
	var v2: Vector2i = Vector2i(x2, y2)
	# Prioritas 1: Sambungkan air bila aman (tidak ada entitas/jembatan); bila ada entitas, pakai pasir/rumput
	if k1 == 3 or k2 == 3:
		if k1 == 3 and not pl2.has(v2) and not pa2.has(v2):
			g2[y2 * w2 + x2] = 3
		elif k2 == 3 and not pl1.has(v1) and not pa1.has(v1):
			g1[y1 * w1 + x1] = 3
		else:
			# Bila sisi seberang tidak boleh jadi air, ubah tepi air tunggal menjadi rumput bantaran Opsi B
			if k1 == 3 and not pa1.has(v1):
				g1[y1 * w1 + x1] = 0
			elif k2 == 3 and not pa2.has(v2):
				g2[y2 * w2 + x2] = 0
		return
	# Prioritas 2: Sambungkan jalan tanah mulus menyeberang batas (1..2 sel ke dalam bila rumput)
	if k1 == 1 and k2 == 0 and not pa2.has(v2):
		g2[y2 * w2 + x2] = 1
		var n2: Vector2i = v2 + in2
		if n2.x >= 0 and n2.x < w2 and n2.y >= 0 and n2.y < h2 and g2[n2.y * w2 + n2.x] == 0:
			# Perpanjang 1 sel ekstra hanya jika jalan ada di dekatnya
			var near_road: bool = false
			for s_off: int in range(-2, 3):
				var probe: Vector2i = n2 + in2 + Vector2i(in2.y * s_off, in2.x * s_off)
				if probe.x >= 0 and probe.x < w2 and probe.y >= 0 and probe.y < h2 and g2[probe.y * w2 + probe.x] == 1:
					near_road = true
					break
			if near_road:
				g2[n2.y * w2 + n2.x] = 1
		return
	if k2 == 1 and k1 == 0 and not pa1.has(v1):
		g1[y1 * w1 + x1] = 1
		var n1: Vector2i = v1 + in1
		if n1.x >= 0 and n1.x < w1 and n1.y >= 0 and n1.y < h1 and g1[n1.y * w1 + n1.x] == 0:
			var near_road1: bool = false
			for s_off: int in range(-2, 3):
				var probe1: Vector2i = n1 + in1 + Vector2i(in1.y * s_off, in1.x * s_off)
				if probe1.x >= 0 and probe1.x < w1 and probe1.y >= 0 and probe1.y < h1 and g1[probe1.y * w1 + probe1.x] == 1:
					near_road1 = true
					break
			if near_road1:
				g1[n1.y * w1 + n1.x] = 1
		return
	# Prioritas 3: Pantai pasir menyambung mulus
	if k1 == 2 and (k2 == 0 or k2 == 1) and not pa2.has(v2):
		g2[y2 * w2 + x2] = 2
	elif k2 == 2 and (k1 == 0 or k1 == 1) and not pa1.has(v1):
		g1[y1 * w1 + x1] = 2


func _feather_snow_meadow(
	grids: Dictionary,
	dims: Dictionary,
	protected_land: Dictionary,
	protected_any: Dictionary
) -> void:
	if not grids.has("snow") or not grids.has("meadow"):
		return
	var r_sn: Rect2i = (WorldLayout.REGIONS[&"snow"] as Dictionary)["rect"] as Rect2i
	var r_md: Rect2i = (WorldLayout.REGIONS[&"meadow"] as Dictionary)["rect"] as Rect2i
	var ox0: int = maxi(r_sn.position.x, r_md.position.x)
	var ox1: int = mini(r_sn.end.x, r_md.end.x)
	var g_sn: Array[int] = grids["snow"] as Array[int]
	var g_md: Array[int] = grids["meadow"] as Array[int]
	var d_sn: Rect2i = dims["snow"] as Rect2i
	var d_md: Rect2i = dims["meadow"] as Rect2i
	var w_sn: int = d_sn.size.x
	var h_sn: int = d_sn.size.y
	var w_md: int = d_md.size.x
	var h_md: int = d_md.size.y
	var pa_sn: Dictionary = protected_any["snow"] as Dictionary
	var pa_md: Dictionary = protected_any["meadow"] as Dictionary

	for gx: int in range(ox0, ox1, 16):
		var xs: int = (gx - r_sn.position.x) / 16 - d_sn.position.x
		var xm: int = (gx - r_md.position.x) / 16 - d_md.position.x
		if xs < 0 or xs >= w_sn or xm < 0 or xm >= w_md:
			continue
		var ks: int = g_sn[(h_sn - 1) * w_sn + xs]
		var km: int = g_md[0 * w_md + xm]
		# Biarkan koridor sungai & pantai pasir tetap menyambung mulus!
		if ks == 3 or km == 3:
			if ks == 3 and km != 3 and not (protected_land["meadow"] as Dictionary).has(Vector2i(xm, 0)):
				g_md[0 * w_md + xm] = 3
			elif km == 3 and ks != 3 and not (protected_land["snow"] as Dictionary).has(Vector2i(xs, h_sn - 1)):
				g_sn[(h_sn - 1) * w_sn + xs] = 3
			continue
		if km == 2 and ks != 2 and not pa_sn.has(Vector2i(xs, h_sn - 1)):
			g_sn[(h_sn - 1) * w_sn + xs] = 2
			continue
		# Gelombang transisi alami salju <-> padang rumput (4..5 ubin bergelombang halus)
		var wave: float = sin(float(xs) * 0.28) * 2.2 + cos(float(xs) * 0.71 + 0.9) * 1.1
		if wave >= -0.35:
			# Salju menjalar masuk lembut ke utara meadow (1..4 ubin)
			var depth: int = clampi(int(roundf(wave + 1.4)), 1, 4)
			for dy: int in range(0, mini(depth, h_md)):
				var vm: Vector2i = Vector2i(xm, dy)
				if not pa_md.has(vm) and g_md[dy * w_md + xm] == 0:
					g_md[dy * w_md + xm] = 5
		else:
			# Rumput padang naik lembut ke tepi selatan snow (1..3 ubin)
			var depth_n: int = clampi(int(roundf(-wave + 0.6)), 1, 3)
			for dy: int in range(0, mini(depth_n, h_sn)):
				var ys: int = h_sn - 1 - dy
				var vs: Vector2i = Vector2i(xs, ys)
				if not pa_sn.has(vs) and g_sn[ys * w_sn + xs] == 5:
					g_sn[ys * w_sn + xs] = 0


func _feather_river_swamp(
	grids: Dictionary,
	dims: Dictionary,
	protected_land: Dictionary,
	protected_any: Dictionary
) -> void:
	if not grids.has("river") or not grids.has("swamp"):
		return
	var r_rv: Rect2i = (WorldLayout.REGIONS[&"river"] as Dictionary)["rect"] as Rect2i
	var r_sw: Rect2i = (WorldLayout.REGIONS[&"swamp"] as Dictionary)["rect"] as Rect2i
	var oy0: int = maxi(r_rv.position.y, r_sw.position.y)
	var oy1: int = mini(r_rv.end.y, r_sw.end.y)
	var g_rv: Array[int] = grids["river"] as Array[int]
	var g_sw: Array[int] = grids["swamp"] as Array[int]
	var d_rv: Rect2i = dims["river"] as Rect2i
	var d_sw: Rect2i = dims["swamp"] as Rect2i
	var w_rv: int = d_rv.size.x
	var h_rv: int = d_rv.size.y
	var w_sw: int = d_sw.size.x
	var h_sw: int = d_sw.size.y
	var pa_rv: Dictionary = protected_any["river"] as Dictionary
	var pa_sw: Dictionary = protected_any["swamp"] as Dictionary

	for gy: int in range(oy0, oy1, 16):
		var yr: int = (gy - r_rv.position.y) / 16 - d_rv.position.y
		var ys: int = (gy - r_sw.position.y) / 16 - d_sw.position.y
		if yr < 0 or yr >= h_rv or ys < 0 or ys >= h_sw:
			continue
		var kr: int = g_rv[yr * w_rv + (w_rv - 1)]
		var ks: int = g_sw[ys * w_sw + 0]
		if kr == 3 or ks == 3:
			if kr == 3 and ks != 3 and not (protected_land["swamp"] as Dictionary).has(Vector2i(0, ys)):
				g_sw[ys * w_sw + 0] = 3
			elif ks == 3 and kr != 3 and not (protected_land["river"] as Dictionary).has(Vector2i(w_rv - 1, yr)):
				g_rv[yr * w_rv + (w_rv - 1)] = 3
			continue
		if kr == 2 and ks != 2 and not pa_sw.has(Vector2i(0, ys)):
			g_sw[ys * w_sw + 0] = 2
			continue
		# Gelombang organik rawa lumut <-> rumput sungai (1..4 ubin)
		var wave: float = sin(float(ys) * 0.30 + 0.5) * 2.1 + cos(float(ys) * 0.77) * 1.1
		if wave >= -0.35:
			var depth_w: int = clampi(int(roundf(wave + 1.4)), 1, 4)
			for dx: int in range(0, mini(depth_w, w_rv)):
				var xr: int = w_rv - 1 - dx
				var vr: Vector2i = Vector2i(xr, yr)
				if not pa_rv.has(vr) and g_rv[yr * w_rv + xr] == 0:
					g_rv[yr * w_rv + xr] = 6
		else:
			var depth_e: int = clampi(int(roundf(-wave + 0.6)), 1, 3)
			for dx: int in range(0, mini(depth_e, w_sw)):
				var vs: Vector2i = Vector2i(dx, ys)
				if not pa_sw.has(vs) and g_sw[ys * w_sw + dx] == 6:
					g_sw[ys * w_sw + dx] = 0


func _rebuild_ground_edge(
	ge: TileMapLayer,
	gt: TileMapLayer,
	rid: String,
	grid: Array[int],
	rect: Rect2i,
	farm_cells: Dictionary = {}
) -> void:
	ge.clear()
	var w: int = rect.size.x
	var h: int = rect.size.y
	var use_steep: bool = rid != "snow" and rid != "swamp"
	for y: int in h:
		for x: int in w:
			var cell: Vector2i = Vector2i(rect.position.x + x, rect.position.y + y)
			if farm_cells.has(cell):
				continue
			var k: int = grid[y * w + x]
			var hv: int = _hash(cell.x, cell.y)
			if k == 3:
				if use_steep:
					# Bantaran sungai curam 3/4 Opsi B (autotile 8-arah penuh Baris 14..17, 0 FLIP_V!)
					var bn: bool = y > 0 and grid[(y - 1) * w + x] != 3
					var be: bool = x < w - 1 and grid[y * w + (x + 1)] != 3
					var bs: bool = y < h - 1 and grid[(y + 1) * w + x] != 3
					var bw: bool = x > 0 and grid[y * w + (x - 1)] != 3
					var bnw: bool = y > 0 and x > 0 and grid[(y - 1) * w + (x - 1)] != 3
					var bne: bool = y > 0 and x < w - 1 and grid[(y - 1) * w + (x + 1)] != 3
					var bse: bool = y < h - 1 and x < w - 1 and grid[(y + 1) * w + (x + 1)] != 3
					var bsw: bool = y < h - 1 and x > 0 and grid[(y + 1) * w + (x - 1)] != 3
					var b_atlas: Vector2i = MapBuilderHelper.bank_edge_8dir(bn, be, bs, bw, bnw, bne, bse, bsw, ((cell.x + cell.y) & 1) == 1)
					if b_atlas.x >= 0:
						ge.set_cell(cell, 0, b_atlas, 0)
					elif gt != null and gt.get_cell_atlas_coords(cell).y == 1:
						# Air dalam menyentuh air dangkal -> transisi dither mulus (Baris 18)
						var wd: int = 0
						if y > 0 and grid[(y - 1) * w + x] == 3 and gt.get_cell_atlas_coords(cell + Vector2i(0, -1)).y == 0:
							wd |= 1
						if x < w - 1 and grid[y * w + (x + 1)] == 3 and gt.get_cell_atlas_coords(cell + Vector2i(1, 0)).y == 0:
							wd |= 2
						if y < h - 1 and grid[(y + 1) * w + x] == 3 and gt.get_cell_atlas_coords(cell + Vector2i(0, 1)).y == 0:
							wd |= 4
						if x > 0 and grid[y * w + (x - 1)] == 3 and gt.get_cell_atlas_coords(cell + Vector2i(-1, 0)).y == 0:
							wd |= 8
						if wd > 0:
							ge.set_cell(cell, 0, Vector2i(wd, 18), 0)
				else:
					# Bioma salju/rawa -> tepian pantai datar (Baris 5)
					var sm: int = 0
					if y > 0 and grid[(y - 1) * w + x] != 3: sm |= 1
					if x < w - 1 and grid[y * w + (x + 1)] != 3: sm |= 2
					if y < h - 1 and grid[(y + 1) * w + x] != 3: sm |= 4
					if x > 0 and grid[y * w + (x - 1)] != 3: sm |= 8
					if sm > 0:
						var alt_s: int = 0
						if (sm == 1 or sm == 4) and (hv % 2 == 1):
							alt_s = TileSetAtlasSource.TRANSFORM_FLIP_H
						elif (sm == 2 or sm == 8) and (hv % 2 == 1):
							alt_s = TileSetAtlasSource.TRANSFORM_FLIP_V
						ge.set_cell(cell, 0, Vector2i(sm, 5), alt_s)
			elif k == 1 or k == 2 or k == 4 or k == 5 or k == 6:
				# Jalan / pasir / salju / rawa menyentuh rumput hijau -> tepian rumput organik 8-arah penuh (Baris 4 & 11..13)!
				var gn: bool = y > 0 and grid[(y - 1) * w + x] == 0
				var ge_b: bool = x < w - 1 and grid[y * w + (x + 1)] == 0
				var gs_b: bool = y < h - 1 and grid[(y + 1) * w + x] == 0
				var gw_b: bool = x > 0 and grid[y * w + (x - 1)] == 0
				var gnw: bool = y > 0 and x > 0 and grid[(y - 1) * w + (x - 1)] == 0
				var gne: bool = y > 0 and x < w - 1 and grid[(y - 1) * w + (x + 1)] == 0
				var gse: bool = y < h - 1 and x < w - 1 and grid[(y + 1) * w + (x + 1)] == 0
				var gsw: bool = y < h - 1 and x > 0 and grid[(y + 1) * w + (x - 1)] == 0
				var g_atlas: Vector2i = MapBuilderHelper.grass_edge_8dir(gn, ge_b, gs_b, gw_b, gnw, gne, gse, gsw, ((cell.x + cell.y) & 1) == 1)
				if g_atlas.x >= 0:
					ge.set_cell(cell, 0, g_atlas, 0)
				elif k == 2:
					# Pasir menyentuh jalan tanah -> transisi tanah-pasir (Baris 6)
					var dm: int = 0
					if y > 0 and grid[(y - 1) * w + x] == 1: dm |= 1
					if x < w - 1 and grid[y * w + (x + 1)] == 1: dm |= 2
					if y < h - 1 and grid[(y + 1) * w + x] == 1: dm |= 4
					if x > 0 and grid[y * w + (x - 1)] == 1: dm |= 8
					if dm > 0:
						var alt_d: int = 0
						if (dm == 1 or dm == 4) and (hv % 2 == 1):
							alt_d = TileSetAtlasSource.TRANSFORM_FLIP_H
						elif (dm == 2 or dm == 8) and (hv % 2 == 1):
							alt_d = TileSetAtlasSource.TRANSFORM_FLIP_V
						ge.set_cell(cell, 0, Vector2i(dm, 6), alt_d)

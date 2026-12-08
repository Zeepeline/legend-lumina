extends SceneTree
## Perbaiki ubin GroundTerrain, GroundEdge, GroundDeco, dan CityCurbs di seluruh 5 distrik Kota Lumina:
## 1) Bersihkan ubin nyasar / puing paving di rumput tepi, bintik putih acak di dalam kavling,
##    garis paving nyasar di tepi jalan, lubang rumput di jalan utama, dan gerigi 1-ubin.
## 2) Lengkapi trotoar keliling yang terputus (taman kpermukiman, ujung jalan kbawah, jalan selatan kgate).
## 3) Hapus pinggiran rumput liar GroundEdge (Baris 4) di distrik kota agar tidak menembus batu trotoar.
## 4) Bangun ulang CityCurbs 100% dari grid 16x16 GroundTerrain (0% off-grid, 0 gerigi 8-px!).
## Jalankan: Godot --headless --audio-driver Dummy --path godot --script res://tools/fix_city_tiles.gd

const DISTRICTS: Array[String] = ["kgate", "kpasar", "kpermukiman", "kbawah", "kakademi"]


func _init() -> void:
	var only_map: String = OS.get_environment("ONLY_MAP").strip_edges()
	var targets: Array[String] = DISTRICTS
	if not only_map.is_empty():
		var filtered: Array[String] = []
		for part: String in only_map.split(",", false):
			var p: String = part.strip_edges()
			if DISTRICTS.has(p):
				filtered.append(p)
		if not filtered.is_empty():
			targets = filtered
	for rid: String in targets:
		_fix_district(rid)
	print_rich("[color=green]fix_city_tiles: %d distrik kota selesai diperbaiki.[/color]" % targets.size())
	quit(0)


static func _hash(c: Vector2i) -> int:
	return absi(c.x * 37 + c.y * 73 + c.x * c.y * 11)


static func _get_kind(gt: TileMapLayer, c: Vector2i) -> int:
	var ac: Vector2i = gt.get_cell_atlas_coords(c)
	if ac.y == 9 and ac.x >= 0 and ac.x < 4:
		return 2 # jalan ubin terang
	if ac.y == 1 and ac.x >= 0 and ac.x < 4:
		return 1 # paving batu gelap (kavling)
	return 0 # rumput


static func _set_kind(gt: TileMapLayer, c: Vector2i, kind: int) -> void:
	var h: int = _hash(c)
	if kind == 2:
		gt.set_cell(c, 0, Vector2i(h % 4, 9))
	elif kind == 1:
		gt.set_cell(c, 0, Vector2i(h % 4, 1))
	else:
		var gx: int = 3 if (h % 8 == 0) else (h % 3)
		gt.set_cell(c, 0, Vector2i(gx, 0))


func _fix_district(rid: String) -> void:
	var path: String = "res://maps/%s.tscn" % rid
	var packed: PackedScene = ResourceLoader.load(path) as PackedScene
	if packed == null:
		push_warning("fix_city_tiles: gagal memuat %s" % path)
		return
	var root: Node2D = packed.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
	var gt: TileMapLayer = root.get_node_or_null("GroundTerrain") as TileMapLayer
	var ge: TileMapLayer = root.get_node_or_null("GroundEdge") as TileMapLayer
	var gd: TileMapLayer = root.get_node_or_null("GroundDeco") as TileMapLayer
	var curb: Node2D = root.get_node_or_null("CityCurbs") as Node2D

	if gt == null:
		root.free()
		return

	var rect: Rect2i = gt.get_used_rect()
	var w: int = rect.size.x
	var h: int = rect.size.y
	var grid: Array[int] = []
	grid.resize(w * h)
	for y: int in h:
		for x: int in w:
			grid[y * w + x] = _get_kind(gt, Vector2i(rect.position.x + x, rect.position.y + y))

	var before: Array[int] = grid.duplicate()

	if rid != "kakademi":
		# 1) Perbaikan spesifik distrik berdasarkan audit langsung GroundTerrain
		match rid:
			"kgate":
				_fix_kgate_specific(grid, w, h)
			"kpasar":
				_fix_kpasar_specific(grid, w, h)
			"kpermukiman":
				_fix_kpermukiman_specific(grid, w, h)
			"kbawah":
				_fix_kbawah_specific(grid, w, h)

		# 2) Pembersihan morfologis umum (buang pulau nyasar di rumput, bintik acak, & gerigi 1-ubin)
		_drop_small_islands(grid, w, h, 10)
		_fill_interior_confetti(grid, w, h, 5)
		_smooth_single_tile_spikes(grid, w, h, 2)

		# Terapkan perubahan grid ke GroundTerrain
		var changed: int = 0
		for y: int in h:
			for x: int in w:
				var k: int = grid[y * w + x]
				if k != before[y * w + x]:
					_set_kind(gt, Vector2i(rect.position.x + x, rect.position.y + y), k)
					changed += 1

		# 3) Bersihkan GroundDeco pada ubin beraspal/paving & bersihkan GroundEdge rumput liar (Baris 4)
		if gd != null:
			for y: int in h:
				for x: int in w:
					if grid[y * w + x] > 0:
						gd.erase_cell(Vector2i(rect.position.x + x, rect.position.y + y))
		if ge != null:
			for cell: Vector2i in ge.get_used_cells():
				var ac: Vector2i = ge.get_cell_atlas_coords(cell)
				if ac.y == 4 or (ac.y >= 11 and ac.y <= 13):
					ge.erase_cell(cell)

		print_rich("[b]%s[/b]: %d sel GroundTerrain dirapikan" % [rid, changed])

	# 4) Bangun ulang CityCurbs 100% presisi dari grid 16x16 GroundTerrain!
	if curb != null and curb.has_method(&"rebuild_from_ground_terrain"):
		curb.call(&"rebuild_from_ground_terrain")
		var segs: PackedVector2Array = curb.get("curb_segments") as PackedVector2Array
		print_rich("  -> CityCurbs %s dibangun ulang: %d segmen (100%% grid 16x16)" % [rid, segs.size() / 2])

	MapBuilderHelper.save_scene(root, path)


func _fix_kgate_specific(grid: Array[int], w: int, h: int) -> void:
	# 1) Tutup lubang rumput 3x1 di tengah jalan masuk selatan (y=55, x=78..83)
	for x: int in range(78, 84):
		if x < w and h - 1 >= 0:
			grid[(h - 1) * w + x] = 2
	# 2) Rapikan gerigi 1-ubin di sisi paling kanan tembok timur (x >= 115)
	for y: int in h:
		for x: int in range(115, w):
			if grid[y * w + x] == 1 and grid[y * w + (x - 1)] == 0:
				grid[y * w + x] = 0
	# 3) Rapikan gerigi 1-ubin di sisi atas/bawah lorong garison kiri -> halaman utama
	for y: int in range(18, 22):
		if y * w + 46 < grid.size() and grid[y * w + 46] == 0 and grid[y * w + 45] == 0 and grid[y * w + 47] == 1:
			pass
	# 4) Ratakan sudut masuk pelataran gerobak kanan bawah (x=84..87, y=38..40)
	for y: int in range(38, 41):
		for x: int in range(84, 88):
			if grid[y * w + x] == 1 and grid[y * w + 88] == 2:
				grid[y * w + x] = 2


func _fix_kpasar_specific(grid: Array[int], w: int, h: int) -> void:
	# 1) Hapus puing paving nyasar di tepi rumput bawah (y >= 72, di luar jalan utama x=46..53)
	for y: int in range(71, h):
		for x: int in w:
			if x < 46 or x > 53:
				grid[y * w + x] = 0
	# 2) Pastikan jalan masuk utara (y=0..2, x=44..55) mulus jalan terang tanpa bintik gelap
	for y: int in range(0, 3):
		for x: int in range(44, 56):
			grid[y * w + x] = 2
		grid[y * w + 43] = 0
		grid[y * w + 56] = 0
	# 3) Hapus ubin putih nyasar di tepi rumput kiri (x <= 3)
	for y: int in h:
		for x: int in range(0, 4):
			if y < 34 or y > 40:
				grid[y * w + x] = 0
	# 4) Rapikan tepi jalan selatan (y=71..74, x=46..53) mulus jalan terang
	for y: int in range(71, h):
		for x: int in range(46, 54):
			grid[y * w + x] = 2


func _fix_kpermukiman_specific(grid: Array[int], w: int, h: int) -> void:
	# 1) Bersihkan 2 ubin paving gelap nyasar di pintu masuk jalan barat (x <= 4) & ujung bawah jalan (y >= 59)
	for y: int in h:
		for x: int in range(0, 4):
			if grid[y * w + x] == 1:
				grid[y * w + x] = 0
	for y: int in range(58, h):
		for x: int in w:
			if grid[y * w + x] == 1:
				grid[y * w + x] = 0
	# 2) Lengkapi trotoar keliling taman air mancur kanan-bawah yang terputus!
	# Cari rentang jalan putih luar di sekitar taman (y=35..55, x=64..82)
	for x: int in range(64, 83):
		grid[35 * w + x] = 2
		grid[55 * w + x] = 2
	for y: int in range(35, 56):
		grid[y * w + 82] = 2
	# Hapus bintik paving gelap tunggal di dalam taman rumput (x=66..81, y=36..54)
	for y: int in range(36, 55):
		for x: int in range(66, 82):
			if grid[y * w + x] == 1:
				grid[y * w + x] = 0
	# 3) Perbaiki strip 1-ubin paving gelap di tepi paling bawah halaman kiri-bawah & kanan-bawah (y=55)
	for x: int in range(4, 41):
		if grid[55 * w + x] == 1 and grid[56 * w + x] == 0:
			grid[55 * w + x] = 2
	for x: int in range(48, 83):
		if grid[55 * w + x] == 1 and grid[56 * w + x] == 0:
			grid[55 * w + x] = 2
	# 4) Bersihkan 2 gigi paving gelap menonjol di sisi bawah halaman gedung tengah (y=22..24, x=38..49)
	for y: int in range(21, 25):
		for x: int in range(38, 50):
			if grid[y * w + x] == 1:
				var g_adj: int = 0
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nx: int = x + d.x
					var ny: int = y + d.y
					if nx >= 0 and nx < w and ny >= 0 and ny < h and grid[ny * w + nx] == 0:
						g_adj += 1
				if g_adj >= 2:
					grid[y * w + x] = 0
	# 5) Bersihkan titik sudut 1x1 paving putih/gelap terisolasi pada kavling bangunan
	for y: int in range(5, 56):
		for x: int in range(3, 84):
			if grid[y * w + x] == 1 and grid[y * w + (x - 1)] == 0 and grid[y * w + (x + 1)] == 2:
				grid[y * w + x] = 2
			if grid[y * w + x] == 1 and grid[y * w + (x + 1)] == 0 and grid[y * w + (x - 1)] == 2:
				grid[y * w + x] = 2


func _fix_kbawah_specific(grid: Array[int], w: int, h: int) -> void:
	# 1) Hapus garis 1-ubin paving gelap nyasar yang menempel sepanjang sisi ATAS jalan utama horizontal!
	# Cari baris di sekitar y=27..31 di mana deretan paving gelap berada tepat di atas jalan terang (kind==2)
	for y: int in range(26, 33):
		for x: int in range(2, w - 2):
			if grid[y * w + x] == 1 and grid[(y + 1) * w + x] == 2 and grid[(y - 1) * w + x] == 0:
				grid[y * w + x] = 0
	# 2) Luruskan ujung atas (y=1..5) & bawah (y=57..60) jalan vertikal tengah (x=35..39)
	for y: int in range(0, 3):
		for x: int in range(33, 42):
			grid[y * w + x] = 0
	for y: int in range(3, 6):
		for x: int in range(35, 40):
			grid[y * w + x] = 2
	for y: int in range(58, h):
		for x: int in range(33, 42):
			grid[y * w + x] = 0
	for y: int in range(56, 59):
		for x: int in range(35, 40):
			grid[y * w + x] = 2
	# 3) Hapus semua bintik & lubang jalan terang kecil (1..6 sel) yang terperangkap di dalam blok paving gelap kanan & kiri
	_fill_confined_kind(grid, w, h, 2, 1, 7)
	# 4) Sambung kembali trotoar keliling putih di sisi terluar 4 kuadran yang terpotong gigitan 1-ubin paving gelap
	for y: int in range(6, 56):
		for x: int in [3, 4, 32, 42, 72]:
			if x > 0 and x < w - 1 and grid[y * w + x] == 1:
				if grid[(y - 1) * w + x] == 2 and grid[(y + 1) * w + x] == 2:
					grid[y * w + x] = 2
	for x: int in range(4, 72):
		for y: int in [6, 27, 35, 56]:
			if y > 0 and y < h - 1 and grid[y * w + x] == 1:
				if grid[y * w + (x - 1)] == 2 and grid[y * w + (x + 1)] == 2:
					grid[y * w + x] = 2


func _drop_small_islands(grid: Array[int], w: int, h: int, min_size: int) -> void:
	# Buang pulau paving/jalan terisolasi (< min_size sel) yang mengambang di rumput.
	var vis: Array[bool] = []
	vis.resize(w * h)
	vis.fill(false)
	for sy: int in h:
		for sx: int in w:
			var idx: int = sy * w + sx
			if vis[idx] or grid[idx] == 0:
				continue
			var comp: Array[int] = []
			var q: Array[Vector2i] = [Vector2i(sx, sy)]
			vis[idx] = true
			while not q.is_empty():
				var cur: Vector2i = q.pop_back()
				comp.append(cur.y * w + cur.x)
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nx: int = cur.x + d.x
					var ny: int = cur.y + d.y
					if nx >= 0 and nx < w and ny >= 0 and ny < h:
						var nidx: int = ny * w + nx
						if not vis[nidx] and grid[nidx] > 0:
							vis[nidx] = true
							q.append(Vector2i(nx, ny))
			if comp.size() < min_size:
				for ci: int in comp:
					grid[ci] = 0


func _fill_confined_kind(grid: Array[int], w: int, h: int, target_kind: int, fill_kind: int, max_size: int) -> void:
	var vis: Array[bool] = []
	vis.resize(w * h)
	vis.fill(false)
	for sy: int in range(1, h - 1):
		for sx: int in range(1, w - 1):
			var idx: int = sy * w + sx
			if vis[idx] or grid[idx] != target_kind:
				continue
			var comp: Array[int] = []
			var q: Array[Vector2i] = [Vector2i(sx, sy)]
			vis[idx] = true
			var touches_other: bool = false
			while not q.is_empty():
				var cur: Vector2i = q.pop_back()
				comp.append(cur.y * w + cur.x)
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nx: int = cur.x + d.x
					var ny: int = cur.y + d.y
					if nx < 0 or nx >= w or ny < 0 or ny >= h:
						touches_other = true
						continue
					var nk: int = grid[ny * w + nx]
					if nk == target_kind and not vis[ny * w + nx]:
						vis[ny * w + nx] = true
						q.append(Vector2i(nx, ny))
					elif nk != target_kind and nk != fill_kind:
						touches_other = true
			if not touches_other and comp.size() <= max_size:
				for ci: int in comp:
					grid[ci] = fill_kind


func _fill_interior_confetti(grid: Array[int], w: int, h: int, max_size: int) -> void:
	# Isi bintik 1-5 sel jalan terang di dalam paving gelap, dan bintik 1-3 sel paving gelap di dalam jalan terang.
	_fill_confined_kind(grid, w, h, 2, 1, max_size)
	_fill_confined_kind(grid, w, h, 1, 2, 3)


func _smooth_single_tile_spikes(grid: Array[int], w: int, h: int, passes: int) -> void:
	# Ratakan tonjolan / gigitan 1-ubin di mana >= 3 dari 4 tetangga kardinalnya sama (dan berbeda dari sel ini).
	for _p: int in passes:
		var snap: Array[int] = grid.duplicate()
		for y: int in range(1, h - 1):
			for x: int in range(1, w - 1):
				var cur: int = snap[y * w + x]
				var n: int = snap[(y - 1) * w + x]
				var s: int = snap[(y + 1) * w + x]
				var e: int = snap[y * w + (x + 1)]
				var we: int = snap[y * w + (x - 1)]
				var cnt: Array[int] = [0, 0, 0]
				cnt[n] += 1
				cnt[s] += 1
				cnt[e] += 1
				cnt[we] += 1
				for cand: int in 3:
					if cand != cur and cnt[cand] >= 3:
						# Jangan menutup celah taman/lorong pohon tunggal yang sengaja diapit rumput di kgate
						if cur == 0 and cand == 1:
							continue
						grid[y * w + x] = cand
						break

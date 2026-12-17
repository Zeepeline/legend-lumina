extends SceneTree
## QA Audit Konektivitas Seluruh Aliran Sungai & Jalan Benua Lumina.
## Jalankan: /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/qa_roads_rivers.gd

const TILE: int = 16
const DIRS4: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const DIRS8: Array[Vector2i] = [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
	Vector2i(-1, 0), Vector2i(1, 0),
	Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
]

var _findings: Array[Dictionary] = []
var _world: BenuaWorld = null
var _terrain: ContinentTerrain = null


func _initialize() -> void:
	call_deferred(&"_run")


func _add_finding(severity: String, kind: String, target: String, detail: String) -> void:
	_findings.append({
		"severity": severity,
		"kind": kind,
		"target": target,
		"detail": detail,
	})
	var col: String = "red" if severity == "HIGH" else ("yellow" if severity == "MEDIUM" else "gray")
	print_rich("[color=%s][%s][%s][/color] %s — %s" % [col, severity, kind, target, detail])


func _run() -> void:
	print_rich("[b]=== QA AUDIT KONEKTIVITAS SUNGAI & JALAN BENUA LUMINA ===[/b]")
	_world = BenuaWorld.new()
	root.add_child(_world)
	_world.set_physics_process(false)
	await process_frame
	_terrain = _world.get_continent_terrain()

	print_rich("\n[b]--- 1. AUDIT ALIRAN SUNGAI MAKRO & RASTER BENUA ---[/b]")
	_audit_continent_rivers()

	print_rich("\n[b]--- 2. AUDIT JARINGAN JALAN MAKRO & RASTER BENUA ---[/b]")
	_audit_continent_roads()

	print_rich("\n[b]--- 3. AUDIT SAMBUNGAN BATAS & INTERNAL 18 WILAYAH ---[/b]")
	await _audit_all_regions()

	print_rich("\n[b]=== RINGKASAN QA SUNGAI & JALAN ===[/b]")
	var high_n: int = 0
	var med_n: int = 0
	var low_n: int = 0
	for f: Dictionary in _findings:
		match str(f["severity"]):
			"HIGH": high_n += 1
			"MEDIUM": med_n += 1
			_: low_n += 1
	print_rich("Total temuan: %d (HIGH=%d, MEDIUM=%d, LOW=%d)" % [_findings.size(), high_n, med_n, low_n])

	_world.cleanup()
	_world.queue_free()
	await process_frame
	quit(0)


# ==============================================================================
# 1. AUDIT SUNGAI MAKRO
# ==============================================================================
func _audit_continent_rivers() -> void:
	var rivers: Array[Dictionary] = ContinentGeography.rivers()
	print_rich("Jumlah kurva sungai di benua_design.json: %d" % rivers.size())
	for r_idx: int in rivers.size():
		var rv: Dictionary = rivers[r_idx]
		var rid_name: String = str(rv.get("id", rv.get("name", "river_%d" % r_idx)))
		var pts: PackedVector2Array = rv.get("points", PackedVector2Array()) as PackedVector2Array
		var width: float = float(rv.get("width", 0.0))
		if pts.size() < 2:
			_add_finding("HIGH", "SUNGAI-DATA", rid_name, "Kurva sungai hanya punya %d titik." % pts.size())
			continue
		if width < 28.0:
			_add_finding("MEDIUM", "SUNGAI-LEBAR", rid_name, "Lebar sungai %.1f px < 28 px (rawan putus-putus di petak 16px)." % width)

		# Cek hulu (pts[0]) dan muara (pts[-1])
		var start_p: Vector2 = pts[0]
		var end_p: Vector2 = pts[pts.size() - 1]
		var start_conn: String = _classify_water_endpoint(start_p, r_idx, rivers)
		var end_conn: String = _classify_water_endpoint(end_p, r_idx, rivers)
		print_rich("  Sungai '%s' (w=%.0f, %d titik): awal=%s (%s) -> akhir=%s (%s)" % [
			rid_name, width, pts.size(), str(start_p.round()), start_conn, str(end_p.round()), end_conn
		])
		if start_conn == "darat_mengambang" and end_conn == "darat_mengambang":
			_add_finding("HIGH", "SUNGAI-UJUNG", rid_name, "Kedua ujung sungai berhenti di tengah daratan (awal=%s, akhir=%s) tanpa menyambung laut/danau/sungai lain." % [str(start_p.round()), str(end_p.round())])
		elif end_conn == "darat_mengambang":
			_add_finding("MEDIUM", "SUNGAI-MUARA", rid_name, "Ujung akhir sungai di %s berhenti di daratan tanpa menyambung laut/danau/sungai lain." % str(end_p.round()))

		# Sample sepanjang sungai setiap 8 px dan cek kontinuitas raster petak 16px di luar wilayah scene
		var gaps: Array[Dictionary] = []
		var in_gap: bool = false
		var gap_start: Vector2 = Vector2.ZERO
		var gap_len: float = 0.0
		var gap_reason: String = ""
		var regions_crossed: Dictionary = {}

		for i: int in range(pts.size() - 1):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var seg_len: float = a.distance_to(b)
			var steps: int = maxi(1, int(ceilf(seg_len / 8.0)))
			for s: int in range(steps + 1):
				var t: float = float(s) / float(steps)
				var p: Vector2 = a.lerp(b, t)
				var reg: StringName = WorldLayout.region_at(p)
				if reg != &"":
					regions_crossed[String(reg)] = true
					if in_gap:
						gaps.append({"start": gap_start, "end": p, "len": gap_len, "reason": gap_reason})
						in_gap = false
					continue
				# Di luar scene wilayah: cek apakah petak 16px benar-benar air di ContinentTerrain!
				var tile_center: Vector2 = Vector2(floori(p.x / TILE) * TILE + 8, floori(p.y / TILE) * TILE + 8)
				var is_w: bool = _terrain.water_at(tile_center)
				if not is_w:
					# Cek apakah 4 tetangga langsung ada air (karena offset 8px)
					var near_w: bool = false
					for d: Vector2i in DIRS4:
						if _terrain.water_at(tile_center + Vector2(d * TILE)):
							near_w = true
							break
					if not near_w:
						if not in_gap:
							in_gap = true
							gap_start = p
							gap_len = 0.0
							gap_reason = "terpotong_shore_scene" if ContinentGeography.water_at(tile_center) else "tidak_teraster"
						gap_len += 8.0
					elif in_gap:
						gaps.append({"start": gap_start, "end": p, "len": gap_len, "reason": gap_reason})
						in_gap = false
				elif in_gap:
					gaps.append({"start": gap_start, "end": p, "len": gap_len, "reason": gap_reason})
					in_gap = false
		if in_gap:
			gaps.append({"start": gap_start, "end": end_p, "len": gap_len, "reason": gap_reason})

		if not regions_crossed.is_empty():
			print_rich("    Melintasi wilayah: %s" % ", ".join(regions_crossed.keys()))
		for g: Dictionary in gaps:
			if float(g["len"]) >= 16.0:
				_add_finding("HIGH", "SUNGAI-PUTUS", rid_name, "Aliran sungai putus ~%.0f px di %s -> %s (alasan: %s)" % [
					float(g["len"]), str((g["start"] as Vector2).round()), str((g["end"] as Vector2).round()), str(g["reason"])
				])


func _classify_water_endpoint(pt: Vector2, self_idx: int, rivers: Array[Dictionary]) -> String:
	if not ContinentGeography.is_land(pt):
		return "laut"
	var reg: StringName = WorldLayout.region_at(pt)
	if reg != &"":
		return "wilayah:%s" % String(reg)
	var lake: PackedVector2Array = ContinentGeography.lake_polygon()
	if not lake.is_empty() and Geometry2D.is_point_in_polygon(pt, lake):
		return "danau"
	# Cek jarak ke laut (radius 96px)
	for d: Vector2i in DIRS8:
		if not ContinentGeography.is_land(pt + Vector2(d) * 64.0):
			return "dekat_laut"
	# Cek apakah menyambung ke sungai lain (radius 80px)
	for j: int in rivers.size():
		if j == self_idx:
			continue
		var other_pts: PackedVector2Array = rivers[j].get("points", PackedVector2Array()) as PackedVector2Array
		for k: int in range(other_pts.size() - 1):
			var cl: Vector2 = Geometry2D.get_closest_point_to_segment(pt, other_pts[k], other_pts[k + 1])
			if pt.distance_to(cl) <= 80.0:
				return "cabang_ke:%s" % str(rivers[j].get("id", j))
	# Cek apakah dekat dengan pegunungan/relief (hulu wajar!)
	var rel: String = ContinentGeography.relief_at(pt)
	if not rel.is_empty():
		return "hulu_gunung:%s" % rel
	return "darat_mengambang"


# ==============================================================================
# 2. AUDIT JALAN MAKRO
# ==============================================================================
func _audit_continent_roads() -> void:
	var roads: Array[Dictionary] = ContinentGeography.roads()
	print_rich("Jumlah kurva jalan di benua_design.json: %d" % roads.size())
	var adj: Dictionary = {}
	for i: int in roads.size():
		adj[i] = []

	for i: int in roads.size():
		var rd: Dictionary = roads[i]
		var rname: String = str(rd.get("id", rd.get("name", "road_%d" % i)))
		var pts: PackedVector2Array = rd.get("points", PackedVector2Array()) as PackedVector2Array
		var width: float = float(rd.get("width", 0.0))
		if pts.size() < 2:
			_add_finding("HIGH", "JALAN-DATA", rname, "Kurva jalan hanya punya %d titik." % pts.size())
			continue
		if width > 0.0 and width < ContinentGeography.MIN_PATH_WIDTH:
			_add_finding("MEDIUM", "JALAN-LEBAR", rname, "Lebar jalan %.1f px < MIN_PATH_WIDTH (%.0f px), rawan putus-putus." % [width, ContinentGeography.MIN_PATH_WIDTH])

		# Sample setiap 8 px di luar wilayah untuk cek jalan putus di raster atau terendam air
		var water_crossings: int = 0
		var in_water: bool = false
		var water_start: Vector2 = Vector2.ZERO
		var raster_gaps: int = 0

		for k: int in range(pts.size() - 1):
			var a: Vector2 = pts[k]
			var b: Vector2 = pts[k + 1]
			var seg_len: float = a.distance_to(b)
			var steps: int = maxi(1, int(ceilf(seg_len / 8.0)))
			for s: int in range(steps + 1):
				var p: Vector2 = a.lerp(b, float(s) / float(steps))
				if WorldLayout.region_at(p) != &"":
					in_water = false
					continue
				var tc: Vector2 = Vector2(floori(p.x / TILE) * TILE + 8, floori(p.y / TILE) * TILE + 8)
				if not _terrain.road_at(tc):
					var near_r: bool = false
					for d: Vector2i in DIRS4:
						if _terrain.road_at(tc + Vector2(d * TILE)):
							near_r = true
							break
					if not near_r:
						raster_gaps += 1
				var w: bool = _terrain.water_at(tc)
				if w and not in_water:
					in_water = true
					water_start = p
					water_crossings += 1
				elif not w and in_water:
					in_water = false
					var cross_len: float = water_start.distance_to(p)
					if cross_len > 220.0:
						_add_finding("MEDIUM", "JALAN-AIR-PANJANG", rname, "Jalan melintasi perairan sangat lebar (%.0f px) di %s -> %s." % [cross_len, str(water_start.round()), str(p.round())])
		if raster_gaps > 0:
			_add_finding("HIGH", "JALAN-PUTUS-RASTER", rname, "Terdeteksi %d sampel jalan tidak ter-raster di petak 16px!" % raster_gaps)

		# Bangun graf konektivitas antar-kurva jalan (jarak <= 96px)
		for j: int in range(i + 1, roads.size()):
			var pts_b: PackedVector2Array = roads[j].get("points", PackedVector2Array()) as PackedVector2Array
			if _polylines_close(pts, pts_b, 96.0):
				(adj[i] as Array).append(j)
				(adj[j] as Array).append(i)

		print_rich("  Jalan '%s' (w=%.0f, %d titik): lintasan_air=%d, raster_gap=%d" % [rname, width, pts.size(), water_crossings, raster_gaps])

	# Cek komponen terkoneksi graf jalan benua
	var visited: Dictionary = {}
	var comps: Array[Array] = []
	for i: int in roads.size():
		if visited.has(i):
			continue
		var comp: Array[String] = []
		var q: Array[int] = [i]
		visited[i] = true
		while not q.is_empty():
			var cur: int = q.pop_front()
			comp.append(str(roads[cur].get("id", cur)))
			for nxt: int in adj[cur]:
				if not visited.has(nxt):
					visited[nxt] = true
					q.append(nxt)
		comps.append(comp)
	print_rich("  Komponen terkoneksi jaringan jalan benua: %d" % comps.size())
	if comps.size() > 1:
		for ci: int in comps.size():
			_add_finding("HIGH", "JALAN-TERISOLASI", "Komponen_%d" % ci, "Jaringan jalan terpecah (%d komponen); grup %d berisi: %s" % [comps.size(), ci, ", ".join(comps[ci])])


func _polylines_close(a: PackedVector2Array, b: PackedVector2Array, max_dist: float) -> bool:
	var max_sq: float = max_dist * max_dist
	for ia: int in range(a.size()):
		var pa: Vector2 = a[ia]
		for ib: int in range(b.size() - 1):
			var cl: Vector2 = Geometry2D.get_closest_point_to_segment(pa, b[ib], b[ib + 1])
			if pa.distance_squared_to(cl) <= max_sq:
				return true
	return false


# ==============================================================================
# 3. AUDIT 18 WILAYAH (BATAS JALAN, BATAS SUNGAI, & KONEKTIVITAS INTERNAL)
# ==============================================================================
func _audit_all_regions() -> void:
	for key: Variant in WorldLayout.REGIONS:
		var rid: StringName = key
		_world._load_region(rid)
		await process_frame
		_audit_single_region(rid)
		_world._unload_region(rid)
		await process_frame


func _audit_single_region(rid: StringName) -> void:
	var chunk: Node2D = _world._loaded_chunks.get(rid) as Node2D
	if chunk == null:
		_add_finding("HIGH", "WILAYAH", String(rid), "Gagal memuat chunk wilayah!")
		return
	var rect: Rect2i = WorldLayout.get_rect(rid)
	var size: Vector2i = rect.size / TILE
	var gt: TileMapLayer = chunk.get_node_or_null("GroundTerrain") as TileMapLayer
	if gt == null:
		_add_finding("HIGH", "WILAYAH", String(rid), "Tidak memiliki GroundTerrain!")
		return

	var road_cells: Dictionary = {}
	var water_cells: Dictionary = {}
	for cell: Vector2i in gt.get_used_cells():
		var kind: int = LuminaGroundEdgeSync.cell_kind_at(gt, cell)
		if kind == 1:
			road_cells[cell] = true
		elif kind == 2:
			water_cells[cell] = true
	for lname: String in ["GroundPaths", "GroundPaving"]:
		var lyr: TileMapLayer = chunk.get_node_or_null(lname) as TileMapLayer
		if lyr != null:
			for cell: Vector2i in lyr.get_used_cells():
				road_cells[cell] = true
	# Sertakan sambungan jalan & sungai dari region_road_links.json
	for lc: Vector2i in _terrain.road_links(rid):
		road_cells[lc] = true
	for wc: Vector2i in _terrain.water_links(rid):
		water_cells[wc] = true
	# Sertakan petak jembatan (BridgesData.LIST) sebagai jalan yang bisa dilewati di atas air
	var bridges: Array = BridgesData.LIST.get(rid, []) as Array
	for b_var: Variant in bridges:
		var b_rect: Rect2i = b_var as Rect2i
		if b_rect.size.x > 0 and b_rect.size.y > 0:
			for by: int in range(floori(float(b_rect.position.y) / TILE), ceili(float(b_rect.end.y) / TILE)):
				for bx: int in range(floori(float(b_rect.position.x) / TILE), ceili(float(b_rect.end.x) / TILE)):
					road_cells[Vector2i(bx, by)] = true

	# A. Cek pintu masuk jalan benua dari luar -> apakah nyambung di tepi dalam?
	var outside_road_entries: Array[Vector2i] = []
	var broken_road_entries: int = 0
	var sides: Array[Array] = [
		[Vector2i(0, 0), Vector2i(0, 1), Vector2i.LEFT, size.y, "barat"],
		[Vector2i(size.x - 1, 0), Vector2i(0, 1), Vector2i.RIGHT, size.y, "timur"],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i.UP, size.x, "utara"],
		[Vector2i(0, size.y - 1), Vector2i(1, 0), Vector2i.DOWN, size.x, "selatan"],
	]
	for side: Array in sides:
		var run: Array[Vector2i] = []
		var w_run: Array[Vector2i] = []
		var in_w_run: Array[Vector2i] = []
		var side_name: String = str(side[4])
		for n: int in int(side[3]) + 1:
			var cell: Vector2i = (side[0] as Vector2i) + (side[1] as Vector2i) * n
			var out_w: Vector2 = Vector2(rect.position + (cell + (side[2] as Vector2i)) * TILE) + Vector2(8, 8)
			var out_reg: StringName = WorldLayout.region_at(out_w)
			# Hanya cek sambungan ke medan benua (bukan batas rapat antar distrik kota)
			var is_out_road: bool = n < int(side[3]) and out_reg == &"" and _terrain.road_at(out_w) and _terrain.road_at(out_w + Vector2(side[2] as Vector2i) * 32.0)
			if is_out_road:
				run.append(cell)
			elif not run.is_empty():
				var mid: Vector2i = run[run.size() / 2]
				outside_road_entries.append(mid)
				if not _has_cell_near(road_cells, mid, 2):
					broken_road_entries += 1
					_add_finding("HIGH", "JALAN-BATAS-PUTUS", "%s (%s)" % [String(rid), side_name], "Jalan benua masuk di sel %s (world %s) tidak tersambung ke jalan dalam wilayah!" % [str(mid), str(rect.position + mid * TILE)])
				run.clear()

			# Cek sungai benua aktual yang menyentuh batas luar wilayah (LUAR -> DALAM)
			var is_out_water: bool = n < int(side[3]) and out_reg == &"" and _terrain.water_at(out_w) and ContinentGeography.is_land(out_w)
			if is_out_water:
				w_run.append(cell)
			elif not w_run.is_empty():
				var wmid: Vector2i = w_run[w_run.size() / 2]
				var w_out_pos: Vector2 = Vector2(rect.position + (wmid + (side[2] as Vector2i)) * TILE) + Vector2(8, 8)
				var has_in_water: bool = _has_cell_near(water_cells, wmid, 3)
				var terrain_w_here: bool = _terrain.water_at(w_out_pos)
				if not has_in_water:
					_add_finding("HIGH", "SUNGAI-BATAS-PUTUS", "%s (%s)" % [String(rid), side_name], "Sungai/air benua menyentuh tepi luar wilayah di sel %s (world %s, lebar=%d sel), tapi sisi dalam wilayah tidak punya air (terrain_water_luar=%s)." % [
						str(wmid), str(rect.position + wmid * TILE), w_run.size(), str(terrain_w_here)
					])
				elif not terrain_w_here:
					_add_finding("HIGH", "SUNGAI-SHORE-POTONG", "%s (%s)" % [String(rid), side_name], "Air ada di dalam wilayah & desain benua di sel %s, tetapi ContinentTerrain.water_at() memutusnya di tepi luar (terkena margin shore)!" % str(wmid))
				w_run.clear()

			# Cek sungai dalam scene yang menyentuh tepi wilayah (DALAM -> LUAR)
			var is_in_water: bool = n < int(side[3]) and out_reg == &"" and water_cells.has(cell)
			if is_in_water:
				in_w_run.append(cell)
			elif not in_w_run.is_empty():
				var imid: Vector2i = in_w_run[in_w_run.size() / 2]
				var i_out_pos: Vector2 = Vector2(rect.position + (imid + (side[2] as Vector2i)) * TILE) + Vector2(8, 8)
				var has_out_water: bool = _terrain.water_at(i_out_pos) or _terrain.water_at(i_out_pos + Vector2(side[2] as Vector2i) * 16.0)
				if not has_out_water:
					_add_finding("HIGH", "SUNGAI-DALAM-PUTUS", "%s (%s)" % [String(rid), side_name], "Sungai/air dalam scene menyentuh tepi di sel %s (world %s, lebar=%d sel), tapi di luar batas tidak ada air benua (terpotong lurus!)." % [
						str(imid), str(rect.position + imid * TILE), in_w_run.size()
					])
				in_w_run.clear()

	# B. Cek konektivitas internal: apakah semua pintu masuk jalan di tepi wilayah saling terhubung via grid jalan?
	var road_comps: Array[Dictionary] = _connected_components(road_cells, true)
	if outside_road_entries.size() >= 2:
		var comp_of_entry: Dictionary = {}
		for entry: Vector2i in outside_road_entries:
			var found_c: int = -1
			for ci: int in road_comps.size():
				if _has_cell_near(road_comps[ci], entry, 2):
					found_c = ci
					break
			comp_of_entry[entry] = found_c
		var uniq_comps: Dictionary = {}
		for e: Vector2i in comp_of_entry:
			uniq_comps[comp_of_entry[e]] = true
		if uniq_comps.size() > 1:
			_add_finding("HIGH", "JALAN-INTERNAL-PUTUS", String(rid), "Pintu masuk jalan benua (%d pintu) terpecah ke %d jaringan jalan internal yang tidak saling terhubung!" % [outside_road_entries.size(), uniq_comps.size()])

	# C. Cek komponen air terisolasi/kecil (indikasi potongan sungai terputus di dalam scene)
	var water_comps: Array[Dictionary] = _connected_components(water_cells, false)
	var tiny_water: int = 0
	for wc: Dictionary in water_comps:
		if wc.size() >= 2 and wc.size() <= 12:
			tiny_water += 1
	if tiny_water > 0 and rid in [&"river", &"lake", &"swamp", &"forest", &"village"]:
		_add_finding("LOW", "SUNGAI-FRAGMEN", String(rid), "Ditemukan %d fragmen petak air kecil (2–12 sel) terpisah dari aliran utama (total %d komponen air)." % [tiny_water, water_comps.size()])

	print_rich("  [%s] jalan=%d sel (%d komp), pintu_benua=%d (putus=%d), air=%d sel (%d komp)" % [
		String(rid), road_cells.size(), road_comps.size(), outside_road_entries.size(), broken_road_entries, water_cells.size(), water_comps.size()
	])


func _has_cell_near(cells: Dictionary, center: Vector2i, radius: int) -> bool:
	for dy: int in range(-radius, radius + 1):
		for dx: int in range(-radius, radius + 1):
			if cells.has(center + Vector2i(dx, dy)):
				return true
	return false


func _connected_components(cells: Dictionary, diag: bool) -> Array[Dictionary]:
	var visited: Dictionary = {}
	var out: Array[Dictionary] = []
	var dirs: Array[Vector2i] = DIRS8 if diag else DIRS4
	for c_var: Variant in cells:
		var start: Vector2i = c_var as Vector2i
		if visited.has(start):
			continue
		var comp: Dictionary = {}
		var q: Array[Vector2i] = [start]
		visited[start] = true
		comp[start] = true
		while not q.is_empty():
			var cur: Vector2i = q.pop_front()
			for d: Vector2i in dirs:
				var nxt: Vector2i = cur + d
				if cells.has(nxt) and not visited.has(nxt):
					visited[nxt] = true
					comp[nxt] = true
					q.append(nxt)
		out.append(comp)
	return out

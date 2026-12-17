extends SceneTree
## Sebar ekologis deterministik untuk Semak, Batu, Rumput Pendek, Rumput Sedang (Y-sorted),
## Ilalang Tinggi Berbulir, dan Gelagah Air di layer YSorted seluruh 14 peta luar:
## 1) Kaki Pohon (Understory Skirt): semak + rumpun rumput sedang & pendek mengelilingi akar pohon.
## 2) Bahu Jalan Tanah (Roadside Verge): rumput pendek & bunga liar membingkai luar jalan (0 di badan jalan).
## 3) Pulau Hamparan Padang (Drift Meadow Clusters): inti ilalang tinggi -> cincin rumput sedang -> tepi pendek.
## 4) Tepian Air Dangkal (Riparian Cattails): gelagah ekor kucing berkelompok di air dangkal jauh dari jembatan.
## 5) Batu tepi sungai & klaster batu alam (Rule of 3 / Big-Small).

const REGIONS: Array[String] = [
	"village", "lake", "meadow", "forest", "deepwood", "river",
	"swamp", "snow", "road", "kgate", "kpasar", "kakademi", "kbawah", "kpermukiman",
]

var _total_clutter: int = 0
var _total_grass: int = 0
var _total_reeds: int = 0


func _init() -> void:
	var total_bushes: int = 0
	var total_rocks: int = 0
	var only_map: String = OS.get_environment("ONLY_MAP")
	var target_regions: Array[String] = REGIONS
	if only_map != "":
		target_regions = []
		for p: String in only_map.split(",", false):
			var s: String = p.strip_edges()
			if s in REGIONS:
				target_regions.append(s)
	for rid: String in target_regions:
		var res: Vector2i = _scatter_region(rid)
		total_bushes += res.x
		total_rocks += res.y
	print_rich(
		"[color=green]Selesai! %d semak, %d clutter pohon, %d rumput organik, %d ilalang/gelagah, & %d batu disebar di %d peta luar.[/color]"
		% [total_bushes, _total_clutter, _total_grass, _total_reeds, total_rocks, target_regions.size()]
	)
	quit(0)


func _scatter_region(rid: String) -> Vector2i:
	var path: String = "res://maps/%s.tscn" % rid
	var ps: PackedScene = ResourceLoader.load(path) as PackedScene
	if ps == null:
		return Vector2i.ZERO
	var root: Node2D = ps.instantiate() as Node2D
	var ysorted: Node = root.get_node_or_null("YSorted")
	var terrain: TileMapLayer = root.get_node_or_null("GroundTerrain") as TileMapLayer
	if ysorted == null or terrain == null:
		root.free()
		return Vector2i.ZERO

	# Hapus hasil sebar lama + bersihkan NatDeco_* warisan yang nyasar ke air / pasir / jalan tanah / ladang!
	var to_remove: Array[Node] = []
	for ch: Node in ysorted.get_children():
		if (
			ch.name.begins_with("NatBush_")
			or ch.name.begins_with("NatRock_")
			or ch.name.begins_with("NatClutter_")
			or ch.name.begins_with("NatGrass_")
			or ch.name.begins_with("NatReed_")
		):
			to_remove.append(ch)
		elif ch.name.begins_with("NatDeco_") and ch is Node2D:
			var dpos: Vector2 = (ch as Node2D).position
			var bad_deco: bool = false
			for off_d: Vector2 in [Vector2.ZERO, Vector2(-6.0, 0.0), Vector2(6.0, 0.0)]:
				var dc: Vector2i = Vector2i(int(floor((dpos.x + off_d.x) / 16.0)), int(floor((dpos.y + off_d.y) / 16.0)))
				if not _is_walkable_nature(terrain, dc):
					bad_deco = true
					break
			if bad_deco:
				to_remove.append(ch)
	for n: Node in to_remove:
		ysorted.remove_child(n)
		n.free()

	var is_city: bool = rid.begins_with("k")
	var is_settlement: bool = is_city or rid == "village"
	var used: Rect2i = terrain.get_used_rect()
	var cols: int = used.size.x
	var rows: int = used.size.y
	var map_px_w: float = float((used.position.x + cols) * 16)
	var map_px_h: float = float((used.position.y + rows) * 16)

	# Kumpulkan petak ladang agar tidak ditumbuhi rumput liar
	var farm_cells: Dictionary = {}
	for farm_name: String in ["FarmSoil", "GroundFarm"]:
		var farm_tml: TileMapLayer = root.get_node_or_null(farm_name) as TileMapLayer
		if farm_tml != null:
			for fc: Vector2i in farm_tml.get_used_cells():
				for dy: int in [-1, 0, 1]:
					for dx: int in [-1, 0, 1]:
						farm_cells[fc + Vector2i(dx, dy)] = true

	# Kumpulkan kotak terlarang (bangunan + teras pintu, jembatan, portal, alun-alun desa) & titik terlarang
	var forbidden_rects: Array[Rect2] = []
	var forbidden_pts: Array[Vector2] = []
	var deco_pts: Array[Vector2] = []
	var trees: Array[Vector2] = []

	if rid == "village":
		# Alun-alun Sumur Desa tetap lapang sesuai village-organic-layout
		forbidden_rects.append(Rect2(512.0 - 92.0, 656.0 - 74.0, 184.0, 148.0))

	for ch: Node in ysorted.get_children():
		if not (ch is Node2D):
			continue
		var n2: Node2D = ch as Node2D
		if ch is SproutTree:
			trees.append(n2.position)
		elif ch is BuildingProp or ch is LayeredBuilding or ch is ModularHouse or _looks_like_structure(ch.name):
			forbidden_rects.append(_estimate_structure_rect(n2).grow(12.0))
		elif ch.name.begins_with("NatDeco_"):
			deco_pts.append(n2.position)
		else:
			forbidden_pts.append(n2.position)

	for ch: Node in root.get_children():
		if ch is Sprite2D and ch.name.begins_with("Bridge"):
			var bspr: Sprite2D = ch as Sprite2D
			var bsz: Vector2 = Vector2(80.0, 80.0)
			if bspr.texture != null:
				bsz = bspr.texture.get_size() * bspr.scale
			var origin: Vector2 = bspr.position - (bsz * 0.5 if bspr.centered else Vector2.ZERO)
			forbidden_rects.append(Rect2(origin, bsz).grow(30.0))
		elif ch is Node2D and ch.name.begins_with("Portal"):
			var ppos: Vector2 = (ch as Node2D).position
			forbidden_rects.append(Rect2(ppos - Vector2(38.0, 38.0), Vector2(76.0, 76.0)))

	var rid_sn: StringName = StringName(rid)
	if BridgesData.LIST.has(rid_sn):
		var br_arr: Array = BridgesData.LIST[rid_sn] as Array
		for br_v: Variant in br_arr:
			var br_i: Rect2i = br_v as Rect2i
			forbidden_rects.append(Rect2(Vector2(br_i.position), Vector2(br_i.size)).grow(30.0))

	var spawns: Node = root.get_node_or_null("SpawnPoints")
	if spawns != null:
		for sp: Node in spawns.get_children():
			if sp is Node2D:
				var spos: Vector2 = (sp as Node2D).position
				forbidden_rects.append(Rect2(spos - Vector2(36.0, 36.0), Vector2(72.0, 72.0)))

	# Hormati prop kit bioma runtime agar tidak bertumpuk
	if rid == "meadow":
		for spec: Dictionary in MeadowBiomeKitSpawner.MEADOW_ENTRIES:
			forbidden_pts.append(spec["pos"] as Vector2)
	elif rid == "snow":
		for spec: Dictionary in SnowBiomeKitSpawner.ENTRIES:
			forbidden_pts.append(spec["pos"] as Vector2)
	elif WaterwaysBiomeKitSpawner.REGION_ENTRIES.has(rid_sn):
		var w_entries: Array = WaterwaysBiomeKitSpawner.REGION_ENTRIES[rid_sn] as Array
		for spec_v: Variant in w_entries:
			var spec_w: Dictionary = spec_v as Dictionary
			forbidden_pts.append(spec_w["pos"] as Vector2)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(rid + "_bushes_rocks_v2")

	var placed: Array[Vector2] = []
	var bush_count: int = 0
	var clutter_count: int = 0
	var grass_count: int = 0
	var reed_count: int = 0
	var rock_count: int = 0

	# -----------------------------------------------------------------------
	# 1) Semak di kaki pohon (~32% pohon luar, ~15% pohon taman kota)
	# -----------------------------------------------------------------------
	var bush_chance: float = 0.15 if is_city else 0.32
	for tpos: Vector2 in trees:
		if rng.randf() > bush_chance:
			continue
		var count: int = 1 if rng.randf() < 0.74 else 2
		for _i: int in count:
			var ang: float = rng.randf_range(0.0, TAU)
			var dist: float = rng.randf_range(15.0, 25.0)
			var pos: Vector2 = tpos + Vector2(cos(ang) * dist, sin(ang) * dist * 0.72 + 4.0)
			if _is_safe_nature_spot(terrain, farm_cells, pos, map_px_w, map_px_h, forbidden_rects, forbidden_pts, deco_pts, placed, 15.0, 9.0):
				var kind: String = _pick_bush_kind(rid, rng)
				_spawn_prop(ysorted, root, "NatBush_%d" % bush_count, kind, pos)
				placed.append(pos)
				bush_count += 1

	# -----------------------------------------------------------------------
	# 2) Rok Akar Pohon (Understory Skirt): rumput sedang, tuft, bunga, & daun gugur
	# -----------------------------------------------------------------------
	var skirt_chance: float = 0.36 if is_city else 0.64
	for tpos: Vector2 in trees:
		if rng.randf() > skirt_chance:
			continue
		var count: int = 1 if is_city else rng.randi_range(1, 3)
		for idx_s: int in count:
			var ang: float = rng.randf_range(0.0, TAU)
			var dist: float = rng.randf_range(11.0, 26.0)
			var pos: Vector2 = tpos + Vector2(cos(ang) * dist, sin(ang) * dist * 0.62 + 3.0)
			if not _is_safe_nature_spot(terrain, farm_cells, pos, map_px_w, map_px_h, forbidden_rects, forbidden_pts, deco_pts, placed, 10.0, 7.0):
				continue
			if is_city:
				var ckind: String = "grass_flower_spring" if rng.randf() < 0.42 else "grass_tuft_spring"
				_spawn_prop(ysorted, root, "NatGrass_%d" % grass_count, ckind, pos)
				placed.append(pos)
				grass_count += 1
			elif idx_s == 0 and rng.randf() < 0.48:
				var mkind: String = _pick_mid_grass_kind(rid, rng)
				_spawn_prop(ysorted, root, "NatGrass_%d" % grass_count, mkind, pos)
				placed.append(pos)
				grass_count += 1
			else:
				var ukind: String = _pick_clutter_kind(rid, rng)
				_spawn_prop(ysorted, root, "NatClutter_%d" % clutter_count, ukind, pos)
				placed.append(pos)
				clutter_count += 1

	# -----------------------------------------------------------------------
	# 3) Bahu Jalan Tanah (Roadside Verge): rumput pendek & bunga membingkai luar jalan
	# -----------------------------------------------------------------------
	if not is_city and rid != "snow":
		var verge_cells: Array[Vector2i] = []
		for r: int in range(used.position.y + 3, used.position.y + rows - 3):
			for c: int in range(used.position.x + 3, used.position.x + cols - 3):
				var cell: Vector2i = Vector2i(c, r)
				if not _is_walkable_nature(terrain, cell) or farm_cells.has(cell):
					continue
				if _adjacent_to_dirt_road(terrain, cell):
					verge_cells.append(cell)
		var verge_target: int = _verge_budget(rid)
		var verge_placed: int = 0
		var step_v: int = maxi(1, verge_cells.size() / maxi(1, verge_target * 3))
		for vi: int in range(0, verge_cells.size(), step_v):
			if verge_placed >= verge_target:
				break
			var vc: Vector2i = verge_cells[(vi * 7 + 3) % verge_cells.size()]
			var vpos: Vector2 = Vector2(vc.x * 16.0 + rng.randf_range(4.0, 12.0), vc.y * 16.0 + rng.randf_range(4.0, 12.0))
			if not _is_safe_nature_spot(terrain, farm_cells, vpos, map_px_w, map_px_h, forbidden_rects, forbidden_pts, deco_pts, placed, 38.0, 8.0):
				continue
			var tk: String = _pick_tuft_or_flower_kind(rid, rng, 0.45)
			_spawn_prop(ysorted, root, "NatGrass_%d" % grass_count, tk, vpos)
			placed.append(vpos)
			grass_count += 1
			verge_placed += 1
			# Pendamping rumpun kecil kedua agar tampak alami (bukan titik tunggal kaku)
			if rng.randf() < 0.65:
				var vpos2: Vector2 = vpos + Vector2(rng.randf_range(-13.0, 13.0), rng.randf_range(-8.0, 8.0))
				if _is_safe_nature_spot(terrain, farm_cells, vpos2, map_px_w, map_px_h, forbidden_rects, forbidden_pts, deco_pts, placed, 11.0, 7.0):
					var tk2: String = _pick_tuft_or_flower_kind(rid, rng, 0.28)
					_spawn_prop(ysorted, root, "NatGrass_%d" % grass_count, tk2, vpos2)
					placed.append(vpos2)
					grass_count += 1

	# -----------------------------------------------------------------------
	# 4) Pulau Hamparan Ilalang & Rumput Sedang (Drift Meadow Patches)
	# -----------------------------------------------------------------------
	if not is_city:
		var patch_target: int = _meadow_patch_budget(rid)
		var patch_centers: Array[Vector2] = []
		var attempts_p: int = patch_target * 28
		var patches_built: int = 0
		while patches_built < patch_target and attempts_p > 0:
			attempts_p -= 1
			var cx_p: float = float(used.position.x * 16) + rng.randf_range(48.0, maxf(64.0, map_px_w - 48.0))
			var cy_p: float = float(used.position.y * 16) + rng.randf_range(54.0, maxf(72.0, map_px_h - 42.0))
			var cpos: Vector2 = Vector2(cx_p, cy_p)
			var too_close_patch: bool = false
			for prev_c: Vector2 in patch_centers:
				if cpos.distance_to(prev_c) < 108.0:
					too_close_patch = true
					break
			if too_close_patch:
				continue
			if not _is_safe_nature_spot(terrain, farm_cells, cpos, map_px_w, map_px_h, forbidden_rects, forbidden_pts, deco_pts, placed, 28.0, 16.0, 50.0):
				continue
			# Jangan menaruh inti ilalang tinggi tepat di belakang batang pohon dekat
			var near_tree: bool = false
			for tp: Vector2 in trees:
				if cpos.distance_to(tp) < 34.0:
					near_tree = true
					break
			if near_tree:
				continue

			patch_centers.append(cpos)
			patches_built += 1

			# Inti Pulau: 2-3 Ilalang Tinggi Berbulir (kecuali swamp darat yang memakai rumput sedang lebat)
			var core_n: int = rng.randi_range(2, 3)
			for ci: int in core_n:
				var off_c: Vector2 = Vector2.ZERO if ci == 0 else Vector2(rng.randf_range(-16.0, 16.0), rng.randf_range(-10.0, 10.0))
				var p_core: Vector2 = cpos + off_c
				if _is_safe_nature_spot(terrain, farm_cells, p_core, map_px_w, map_px_h, forbidden_rects, forbidden_pts, deco_pts, placed, 12.0, 10.0, 46.0):
					var rkind: String = _pick_tall_plume_kind(rid, rng)
					if rkind.begins_with("reed_"):
						_spawn_prop(ysorted, root, "NatReed_%d" % reed_count, rkind, p_core)
						reed_count += 1
					else:
						_spawn_prop(ysorted, root, "NatGrass_%d" % grass_count, rkind, p_core)
						grass_count += 1
					placed.append(p_core)

			# Cincin Tengah Pulau: 2-3 Rumput Liar Sedang (Y-sorted)
			var mid_n: int = rng.randi_range(2, 3)
			for mi: int in mid_n:
				var mang: float = (float(mi) / float(mid_n)) * TAU + rng.randf_range(-0.45, 0.45)
				var mdist: float = rng.randf_range(14.0, 24.0)
				var p_mid: Vector2 = cpos + Vector2(cos(mang) * mdist, sin(mang) * mdist * 0.72)
				if _is_safe_nature_spot(terrain, farm_cells, p_mid, map_px_w, map_px_h, forbidden_rects, forbidden_pts, deco_pts, placed, 11.0, 9.0):
					_spawn_prop(ysorted, root, "NatGrass_%d" % grass_count, _pick_mid_grass_kind(rid, rng), p_mid)
					placed.append(p_mid)
					grass_count += 1

			# Tepi Luar Pulau: 2 Rumput Pendek / Bunga menyatu ke lantai rumput
			for oi: int in 2:
				var oang: float = rng.randf_range(0.0, TAU)
				var odist: float = rng.randf_range(21.0, 32.0)
				var p_out: Vector2 = cpos + Vector2(cos(oang) * odist, sin(oang) * odist * 0.72)
				if _is_safe_nature_spot(terrain, farm_cells, p_out, map_px_w, map_px_h, forbidden_rects, forbidden_pts, deco_pts, placed, 10.0, 7.0):
					var okind: String = _pick_tuft_or_flower_kind(rid, rng, 0.36)
					_spawn_prop(ysorted, root, "NatGrass_%d" % grass_count, okind, p_out)
					placed.append(p_out)
					grass_count += 1

	# -----------------------------------------------------------------------
	# 5) Gelagah Air Tepi Pantai & Sungai (Riparian Cattails di Air Dangkal)
	# -----------------------------------------------------------------------
	var cattail_budget: int = _cattail_cluster_budget(rid)
	if cattail_budget > 0:
		var shallow_cells: Array[Vector2i] = []
		for r: int in range(used.position.y + 3, used.position.y + rows - 3):
			for c: int in range(used.position.x + 3, used.position.x + cols - 3):
				var wc: Vector2i = Vector2i(c, r)
				if _is_shallow_riparian_water(terrain, wc, rid == "swamp"):
					shallow_cells.append(wc)
		var reed_clusters: Array[Vector2] = []
		var step_w: int = maxi(1, shallow_cells.size() / maxi(1, cattail_budget * 4))
		for wi: int in range(0, shallow_cells.size(), step_w):
			if reed_clusters.size() >= cattail_budget:
				break
			var scell: Vector2i = shallow_cells[(wi * 11 + 5) % shallow_cells.size()]
			var wpos: Vector2 = Vector2(scell.x * 16.0 + 8.0, scell.y * 16.0 + 10.0)
			if not _is_safe_water_reed_spot(terrain, wpos, rid == "swamp", map_px_w, map_px_h, forbidden_rects, forbidden_pts, placed, 14.0):
				continue
			var near_other_reed: bool = false
			for rc_prev: Vector2 in reed_clusters:
				if wpos.distance_to(rc_prev) < 76.0:
					near_other_reed = true
					break
			if near_other_reed:
				continue

			reed_clusters.append(wpos)
			var ckind_reed: String = "reed_cattail_swamp" if rid == "swamp" else "reed_cattail"
			_spawn_prop(ysorted, root, "NatReed_%d" % reed_count, ckind_reed, wpos)
			placed.append(wpos)
			reed_count += 1

			# 1-2 gelagah pendamping di ubin air dangkal sebelahnya
			for off_w: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if rng.randf() > 0.62:
					continue
				var ncell: Vector2i = scell + off_w
				if not _is_shallow_riparian_water(terrain, ncell, rid == "swamp"):
					continue
				var wpos2: Vector2 = Vector2(ncell.x * 16.0 + rng.randf_range(5.0, 11.0), ncell.y * 16.0 + rng.randf_range(6.0, 12.0))
				if _is_safe_water_reed_spot(terrain, wpos2, rid == "swamp", map_px_w, map_px_h, forbidden_rects, forbidden_pts, placed, 13.0):
					_spawn_prop(ysorted, root, "NatReed_%d" % reed_count, ckind_reed, wpos2)
					placed.append(wpos2)
					reed_count += 1
					break

	# -----------------------------------------------------------------------
	# 6) Batu tepi sungai/danau & klaster batu alam (khusus open-world non-permukiman)
	# -----------------------------------------------------------------------
	if not is_settlement:
		var bank_candidates: Array[Vector2i] = []
		for r: int in range(used.position.y + 2, used.position.y + rows - 2, 2):
			for c: int in range(used.position.x + 2, used.position.x + cols - 2, 2):
				var cell: Vector2i = Vector2i(c, r)
				if not _is_walkable_nature(terrain, cell):
					continue
				if _adjacent_to_water(terrain, cell):
					bank_candidates.append(cell)
		for cell: Vector2i in bank_candidates:
			if rng.randf() > 0.07:
				continue
			var pos: Vector2 = Vector2(cell.x * 16.0 + rng.randf_range(4.0, 12.0), cell.y * 16.0 + rng.randf_range(4.0, 12.0))
			if not _is_safe_nature_spot(terrain, farm_cells, pos, map_px_w, map_px_h, forbidden_rects, forbidden_pts, deco_pts, placed, 26.0, 9.0):
				continue
			var main_kind: String = "rock_snow" if rid == "snow" else "rock_river"
			_spawn_prop(ysorted, root, "NatRock_%d" % rock_count, main_kind, pos)
			placed.append(pos)
			rock_count += 1
			var sub_pos: Vector2 = pos + Vector2(rng.randf_range(-14.0, 14.0), rng.randf_range(4.0, 10.0))
			if _is_safe_nature_spot(terrain, farm_cells, sub_pos, map_px_w, map_px_h, forbidden_rects, forbidden_pts, deco_pts, placed, 11.0, 6.0):
				_spawn_prop(ysorted, root, "NatRock_%d" % rock_count, "rock_small", sub_pos)
				placed.append(sub_pos)
				rock_count += 1

		var rock_target: int = maxi(2, int(trees.size() * 0.05))
		var attempts: int = rock_target * 6
		var clusters: int = 0
		while clusters < rock_target and attempts > 0:
			attempts -= 1
			if trees.is_empty():
				break
			var base_t: Vector2 = trees[rng.randi() % trees.size()]
			var pos: Vector2 = base_t + Vector2(rng.randf_range(-34.0, 34.0), rng.randf_range(-20.0, 26.0))
			if not _is_safe_nature_spot(terrain, farm_cells, pos, map_px_w, map_px_h, forbidden_rects, forbidden_pts, deco_pts, placed, 32.0, 10.0):
				continue
			var main_kind: String = _pick_rock_kind(rid, rng)
			_spawn_prop(ysorted, root, "NatRock_%d" % rock_count, main_kind, pos)
			placed.append(pos)
			rock_count += 1
			clusters += 1
			var subs: int = 1 if rng.randf() < 0.65 else 2
			for _s: int in subs:
				var sp: Vector2 = pos + Vector2(rng.randf_range(-16.0, 16.0), rng.randf_range(5.0, 12.0))
				if _is_safe_nature_spot(terrain, farm_cells, sp, map_px_w, map_px_h, forbidden_rects, forbidden_pts, deco_pts, placed, 11.0, 6.0):
					_spawn_prop(ysorted, root, "NatRock_%d" % rock_count, "rock_small", sp)
					placed.append(sp)
					rock_count += 1

	MapBuilderHelper.save_scene(root, path)
	_total_clutter += clutter_count
	_total_grass += grass_count
	_total_reeds += reed_count
	print_rich(
		"  [color=cyan]%s.tscn[/color] -> %d semak, %d clutter, %d rumput, %d ilalang/gelagah, %d batu"
		% [rid, bush_count, clutter_count, grass_count, reed_count, rock_count]
	)
	return Vector2i(bush_count, rock_count)


func _spawn_prop(parent: Node, owner_root: Node, node_name: String, kind: String, pos: Vector2) -> void:
	var prop: NatureProp = NatureProp.new()
	prop.name = node_name
	prop.prop_kind = kind
	prop.position = pos.round()
	parent.add_child(prop)
	prop.owner = owner_root


func _looks_like_structure(node_name: String) -> bool:
	for kw: String in ["House", "Inn", "Shop", "Smith", "Temple", "Windmill", "Arch", "Tower", "Gate", "Stall", "Terrace", "Shrine", "CaveEntrance"]:
		if node_name.contains(kw):
			return true
	return false


func _estimate_structure_rect(n2: Node2D) -> Rect2:
	if n2 is LayeredBuilding:
		var psp: Sprite2D = n2.get_node_or_null(^"PorchFloor") as Sprite2D
		if psp != null and psp.texture != null:
			var psz: Vector2 = psp.texture.get_size() * psp.scale.abs()
			var ptl: Vector2 = n2.position + psp.position + psp.offset - (psz * 0.5 if psp.centered else Vector2.ZERO)
			return Rect2(ptl, Vector2(psz.x, psz.y + 34.0))
	for ch: Node in n2.get_children():
		if ch is Sprite2D:
			var spr: Sprite2D = ch as Sprite2D
			if spr.texture != null:
				var sz: Vector2 = spr.texture.get_size() * spr.scale
				var top_left: Vector2 = n2.position + spr.position + spr.offset - (sz * 0.5 if spr.centered else Vector2.ZERO)
				# Tambah 34 px ke bawah untuk area pintu masuk & teras depan bangunan
				return Rect2(top_left, Vector2(sz.x, sz.y + 34.0))
	return Rect2(n2.position - Vector2(64.0, 88.0), Vector2(128.0, 122.0))


func _verge_budget(rid: String) -> int:
	match rid:
		"village":
			return 18
		"road":
			return 22
		"meadow":
			return 16
		"river":
			return 18
		"forest":
			return 14
		"deepwood":
			return 16
		"lake":
			return 12
		"swamp":
			return 10
		_:
			return 8


func _meadow_patch_budget(rid: String) -> int:
	match rid:
		"meadow":
			return 14
		"road":
			return 11
		"deepwood":
			return 11
		"river":
			return 10
		"lake":
			return 8
		"swamp":
			return 8
		"forest":
			return 7
		"village":
			return 6
		"snow":
			return 7
		_:
			return 0


func _cattail_cluster_budget(rid: String) -> int:
	match rid:
		"river":
			return 10
		"lake":
			return 9
		"swamp":
			return 8
		"meadow":
			return 6
		"forest":
			return 4
		"village":
			return 3
		_:
			return 0


func _pick_bush_kind(rid: String, rng: RandomNumberGenerator) -> String:
	if rid == "snow":
		return "bush_snow_low" if rng.randf() < 0.45 else "bush_snow"
	if rid == "swamp":
		var roll: float = rng.randf()
		if roll < 0.25:
			return "bush_swamp_reeds"
		return "bush_swamp_moss" if roll < 0.60 else "bush_swamp"
	if rid == "meadow" and rng.randf() < 0.55:
		return "bush_dry_scrub"
	if rng.randf() < 0.22:
		return "bush_berry"
	return "bush_green"


func _pick_mid_grass_kind(rid: String, rng: RandomNumberGenerator) -> String:
	match rid:
		"snow":
			return "grass_mid_snow"
		"swamp":
			return "grass_mid_swamp"
		"meadow":
			return "grass_dry_windswept" if rng.randf() < 0.45 else "grass_mid_dry"
		"road":
			return "grass_mid_dry"
		"forest", "deepwood":
			return "grass_mid_forest"
		"river":
			return "grass_mid_river"
		_:
			return "grass_mid_spring"


func _pick_tall_plume_kind(rid: String, rng: RandomNumberGenerator) -> String:
	match rid:
		"meadow", "road":
			return "reed_plume_gold" if rng.randf() < 0.65 else "reed_plume_gold_b"
		"forest", "deepwood":
			return "reed_plume_forest"
		"snow":
			return "reed_plume_snow"
		"swamp":
			return "grass_mid_swamp"
		_:
			return "reed_plume_spring"


func _pick_tuft_or_flower_kind(rid: String, rng: RandomNumberGenerator, flower_chance: float) -> String:
	var want_flower: bool = rng.randf() < flower_chance
	match rid:
		"snow":
			return "grass_snow_frost" if want_flower else "grass_tuft_snow"
		"swamp":
			return "grass_swamp_fern" if want_flower else "grass_tuft_swamp"
		"meadow", "road":
			if rid == "meadow" and want_flower and rng.randf() < 0.5:
				return "grass_dry_thistle"
			return "grass_flower_dry" if want_flower else "grass_tuft_dry"
		"forest", "deepwood":
			return "grass_flower_forest" if want_flower else "grass_tuft_forest"
		"river":
			return "grass_flower_spring" if (want_flower and rng.randf() < 0.5) else "grass_tuft_river"
		_:
			return "grass_flower_spring" if want_flower else "grass_tuft_spring"


func _pick_rock_kind(rid: String, rng: RandomNumberGenerator) -> String:
	var roll: float = rng.randf()
	if rid == "snow":
		if roll < 0.22:
			return "rock_snow_cluster"
		if roll < 0.48:
			return "rock_snow_crag"
		return "rock_snow" if roll < 0.78 else "rock_boulder"
	if rid == "swamp" and roll >= 0.45 and roll < 0.75:
		return "rock_swamp_sunken"
	if rid == "meadow" and roll >= 0.60 and roll < 0.90:
		return "rock_dry_layered"
	if rid == "forest" or rid == "deepwood" or rid == "swamp" or rid == "lake":
		if roll < 0.25:
			return "rock_moss_big"
		return "rock_moss" if roll < 0.75 else "rock_big"
	if rid == "road" or rid == "meadow":
		if roll < 0.22:
			return "rock_boulder"
		return "rock_dry" if roll < 0.60 else "rock_big"
	if roll < 0.20:
		return "rock_boulder"
	return "rock_big" if roll < 0.70 else "rock_river"


func _pick_clutter_kind(rid: String, rng: RandomNumberGenerator) -> String:
	var roll: float = rng.randf()
	if rid == "snow":
		if roll < 0.52:
			return "grass_tuft_snow"
		return "branch" if roll < 0.80 else "pebbles"
	if rid == "swamp":
		if roll < 0.58:
			return "grass_tuft_swamp"
		return "thick_grass_dark" if roll < 0.82 else "branch"
	if rid == "deepwood" or rid == "forest":
		if roll < 0.34:
			return "fallen_leaves"
		if roll < 0.66:
			return "grass_tuft_forest"
		if roll < 0.84:
			return "grass_flower_forest"
		return "branch"
	if rid == "meadow" or rid == "road":
		if roll < 0.45:
			return "grass_tuft_dry"
		if roll < 0.72:
			return "grass_flower_dry"
		return "fallen_leaves" if roll < 0.88 else "branch"
	if rid == "river":
		if roll < 0.52:
			return "grass_tuft_river"
		if roll < 0.76:
			return "grass_flower_spring"
		return "fallen_leaves"
	if roll < 0.42:
		return "grass_tuft_spring"
	if roll < 0.72:
		return "grass_flower_spring"
	return "fallen_leaves" if roll < 0.90 else "clovers"


func _is_walkable_nature(terrain: TileMapLayer, cell: Vector2i) -> bool:
	var atlas: Vector2i = terrain.get_cell_atlas_coords(cell)
	if atlas == Vector2i(-1, -1):
		return false
	# Rumput murni (0..3, row 0), Salju (4..7, row 1), Rawa (8..11, row 1)
	if atlas.y == 0 and atlas.x >= 0 and atlas.x < 4:
		return true
	if atlas.y == 1 and atlas.x >= 4 and atlas.x < 12:
		return true
	return false


func _adjacent_to_dirt_road(terrain: TileMapLayer, cell: Vector2i) -> bool:
	for off: Vector2i in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
		var a: Vector2i = terrain.get_cell_atlas_coords(cell + off)
		if a.y == 0 and a.x >= 4 and a.x < 8:
			return true
	return false


func _adjacent_to_water(terrain: TileMapLayer, cell: Vector2i) -> bool:
	for off: Vector2i in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
		var a: Vector2i = terrain.get_cell_atlas_coords(cell + off)
		if (a.y == 0 or a.y == 1) and a.x >= 12:
			return true
	return false


func _is_shallow_riparian_water(terrain: TileMapLayer, cell: Vector2i, is_swamp: bool) -> bool:
	var a: Vector2i = terrain.get_cell_atlas_coords(cell)
	var is_valid_water: bool = false
	if is_swamp:
		is_valid_water = (a.y == 1 and a.x >= 12 and a.x < 16) or (a.y == 0 and a.x >= 12 and a.x < 16)
	else:
		is_valid_water = (a.y == 0 and a.x >= 12 and a.x < 16)
	if not is_valid_water:
		return false

	var touches_land: bool = false
	var water_neighbors: int = 0
	for off: Vector2i in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
		var na: Vector2i = terrain.get_cell_atlas_coords(cell + off)
		if na == Vector2i(-1, -1):
			continue
		if (na.y == 0 or na.y == 1) and na.x >= 12:
			water_neighbors += 1
		elif (na.y == 0 and na.x < 12) or (na.y == 1 and na.x >= 4 and na.x < 12):
			touches_land = true
	return touches_land and water_neighbors >= 1


func _is_safe_nature_spot(
	terrain: TileMapLayer,
	farm_cells: Dictionary,
	pos: Vector2,
	map_w: float,
	map_h: float,
	forbidden_rects: Array[Rect2],
	forbidden_pts: Array[Vector2],
	deco_pts: Array[Vector2],
	placed: Array[Vector2],
	min_gap: float,
	pad_px: float,
	forbidden_pt_gap: float = 36.0
) -> bool:
	if pos.x < 28.0 or pos.x > map_w - 28.0 or pos.y < 40.0 or pos.y > map_h - 24.0:
		return false
	# Cek seluruh tapak (kiri, tengah, kanan, atas-sedikit) agar 0 piksel menginjak jalan tanah, pasir sempit, atau air!
	for sample_off: Vector2 in [
		Vector2.ZERO,
		Vector2(-pad_px, 0.0),
		Vector2(pad_px, 0.0),
		Vector2(0.0, -pad_px * 0.5),
		Vector2(0.0, pad_px * 0.4),
	]:
		var sp: Vector2 = pos + sample_off
		var scell: Vector2i = Vector2i(int(floor(sp.x / 16.0)), int(floor(sp.y / 16.0)))
		if farm_cells.has(scell) or not _is_walkable_nature(terrain, scell):
			return false

	for rect: Rect2 in forbidden_rects:
		if rect.has_point(pos):
			return false
	for fp: Vector2 in forbidden_pts:
		if pos.distance_to(fp) < forbidden_pt_gap:
			return false
	for dp: Vector2 in deco_pts:
		if pos.distance_to(dp) < 14.0:
			return false
	for pp: Vector2 in placed:
		if pos.distance_to(pp) < min_gap:
			return false
	return true


func _is_safe_water_reed_spot(
	terrain: TileMapLayer,
	pos: Vector2,
	is_swamp: bool,
	map_w: float,
	map_h: float,
	forbidden_rects: Array[Rect2],
	forbidden_pts: Array[Vector2],
	placed: Array[Vector2],
	min_gap: float
) -> bool:
	if pos.x < 28.0 or pos.x > map_w - 28.0 or pos.y < 44.0 or pos.y > map_h - 24.0:
		return false
	var cell: Vector2i = Vector2i(int(floor(pos.x / 16.0)), int(floor(pos.y / 16.0)))
	if not _is_shallow_riparian_water(terrain, cell, is_swamp):
		return false
	for rect: Rect2 in forbidden_rects:
		if rect.has_point(pos):
			return false
	for fp: Vector2 in forbidden_pts:
		if pos.distance_to(fp) < 38.0:
			return false
	for pp: Vector2 in placed:
		if pos.distance_to(pp) < min_gap:
			return false
	return true

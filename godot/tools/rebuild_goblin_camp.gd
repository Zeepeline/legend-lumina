extends SceneTree
## Redesign & tata ulang Markas Goblin di Hutan Dalam (deepwood.tscn) menjadi 3 zona lega:
## 1) Gerbang Palisade & 2 Menara Jaga di selatan
## 2) Halaman Tengah (Courtyard) tanah terinjak dengan api unggun & 2 gubuk di pinggir
## 3) Tenda Besar Raja Goblin di utara sebagai arena boss.

const DEEPWOOD_PATH: String = "res://maps/deepwood.tscn"
const OLD_CENTER: Vector2 = Vector2(1820.0, 1340.0)
const CAMP_CENTER: Vector2 = Vector2(1020.0, 1340.0)


func _init() -> void:
	var ps: PackedScene = ResourceLoader.load(DEEPWOOD_PATH) as PackedScene
	if ps == null:
		push_error("Gagal memuat deepwood.tscn")
		quit(1)
		return
	var root: Node2D = ps.instantiate() as Node2D
	var ys: Node = root.get_node_or_null("YSorted")
	var terrain: TileMapLayer = root.get_node_or_null("GroundTerrain") as TileMapLayer
	if ys == null or terrain == null:
		root.free()
		quit(1)
		return

	# 1) Hapus semua bangunan/properti markas goblin lama & gerbang batu lama (DwOrcGate, DwPalisadeBanner, DwCampTorch)
	var to_remove: Array[Node] = []
	for ch: Node in ys.get_children():
		var nm: String = ch.name
		if (
			nm.begins_with("DwGoblin")
			or nm.begins_with("Goblin")
			or nm.begins_with("ForestPalisade")
			or nm.begins_with("CampGoblin_")
			or nm.begins_with("CampTree_")
			or nm == "DwOrcGate"
			or nm == "DwPalisadeBanner"
			or nm == "DwCampTorch"
		):
			to_remove.append(ch)
	for n: Node in to_remove:
		ys.remove_child(n)
		n.free()

	# 2) Bersihkan pohon/semak/batu (termasuk DwChokeTree_*) di dalam area courtyard (~420x340 px) agar arena tempur bersih
	var clear_rect: Rect2 = Rect2(CAMP_CENTER - Vector2(210.0, 170.0), Vector2(420.0, 340.0))
	var nat_remove: Array[Node] = []
	for ch: Node in ys.get_children():
		if not (ch is Node2D):
			continue
		var nm: String = ch.name
		if nm.begins_with("NatTree") or nm.begins_with("NatBush") or nm.begins_with("NatRock") or nm.begins_with("DwChokeTree"):
			if clear_rect.has_point((ch as Node2D).position):
				nat_remove.append(ch)
	for n: Node in nat_remove:
		ys.remove_child(n)
		n.free()

	# 3) Cat lantai courtyard baru sebagai tanah (dirt) tanpa menyentuh danau kanan-bawah
	var c0: int = int((CAMP_CENTER.x - 165.0) / 16.0)
	var c1: int = int((CAMP_CENTER.x + 165.0) / 16.0)
	var r0: int = int((CAMP_CENTER.y - 125.0) / 16.0)
	var r1: int = int((CAMP_CENTER.y + 125.0) / 16.0)
	for r: int in range(r0, r1 + 1):
		for c: int in range(c0, c1 + 1):
			var v: int = abs((c * 31 + r * 57)) % 4
			terrain.set_cell(Vector2i(c, r), 0, Vector2i(4 + v, 0))

	# 4) Bangun Markas Goblin 3 Zona yang bersih & lega
	var tex_chief: Texture2D = ResourceLoader.load("res://assets/art/buildings/goblin_camp/goblin_chief_tent.png") as Texture2D
	var tex_hut: Texture2D = ResourceLoader.load("res://assets/art/buildings/goblin_camp/goblin_hut.png") as Texture2D
	var tex_tower: Texture2D = ResourceLoader.load("res://assets/art/buildings/goblin_camp/goblin_tower.png") as Texture2D
	var tex_pal_h: Texture2D = ResourceLoader.load("res://assets/art/buildings/goblin_camp/goblin_palisade_h.png") as Texture2D
	var tex_pal_v: Texture2D = ResourceLoader.load("res://assets/art/buildings/goblin_camp/goblin_palisade_v.png") as Texture2D
	var tex_fire: Texture2D = ResourceLoader.load("res://assets/art/buildings/goblin_camp/goblin_campfire.png") as Texture2D

	# Zona 3 (Utara): Tenda Besar Raja Goblin
	_add_prop(ys, root, "CampGoblin_ChiefTent", tex_chief, CAMP_CENTER + Vector2(0.0, -92.0), Vector2(76.0, 28.0))

	# Zona 2 (Halaman Tengah): Api unggun pusat + 2 gubuk di sisi kiri & kanan
	_add_prop(ys, root, "CampGoblin_Campfire", tex_fire, CAMP_CENTER + Vector2(0.0, 8.0), Vector2(18.0, 12.0))
	_add_prop(ys, root, "CampGoblin_HutW", tex_hut, CAMP_CENTER + Vector2(-118.0, -18.0), Vector2(36.0, 18.0))
	_add_prop(ys, root, "CampGoblin_HutE", tex_hut, CAMP_CENTER + Vector2(118.0, -18.0), Vector2(36.0, 18.0))

	# Zona 1 (Selatan): Gerbang terbuka diapit 2 Menara Jaga
	_add_prop(ys, root, "CampGoblin_TowerW", tex_tower, CAMP_CENTER + Vector2(-56.0, 108.0), Vector2(24.0, 16.0))
	_add_prop(ys, root, "CampGoblin_TowerE", tex_tower, CAMP_CENTER + Vector2(56.0, 108.0), Vector2(24.0, 16.0))

	# Pagar Palisade keliling (Utara, Selatan kiri/kanan, Barat, Timur)
	for dx: float in [-128.0, -64.0, 64.0, 128.0]:
		_add_prop(ys, root, "CampGoblin_PalN_%d" % int(dx), tex_pal_h, CAMP_CENTER + Vector2(dx, -126.0), Vector2(60.0, 10.0))
	for dx: float in [-124.0, 124.0]:
		_add_prop(ys, root, "CampGoblin_PalS_%d" % int(dx), tex_pal_h, CAMP_CENTER + Vector2(dx, 118.0), Vector2(60.0, 10.0))
	for dy: float in [-76.0, -20.0, 36.0, 88.0]:
		_add_prop(ys, root, "CampGoblin_PalW_%d" % int(dy), tex_pal_v, CAMP_CENTER + Vector2(-162.0, dy), Vector2(12.0, 50.0))
		_add_prop(ys, root, "CampGoblin_PalE_%d" % int(dy), tex_pal_v, CAMP_CENTER + Vector2(162.0, dy), Vector2(12.0, 50.0))

	# Posisikan ulang BossGKing (depan tenda utama) & BossGoblinChief (di courtyard)
	var b_king: Node2D = ys.get_node_or_null("BossGKing") as Node2D
	if b_king != null:
		b_king.position = CAMP_CENTER + Vector2(0.0, -42.0)
	var b_chief: Node2D = ys.get_node_or_null("BossGoblinChief") as Node2D
	if b_chief != null:
		b_chief.position = CAMP_CENTER + Vector2(0.0, 56.0)

	# 5) Tambahkan pepohonan rimbun mengelilingi luar pagar Markas Goblin (tetap buka jalur gerbang selatan)
	var tree_ps: PackedScene = ResourceLoader.load("res://systems/world/sprout_tree.tscn") as PackedScene
	if tree_ps != null:
		var ring_offsets: Array[Vector2] = [
			# Sisi utara
			Vector2(-190, -175), Vector2(-115, -185), Vector2(-35, -180), Vector2(45, -188), Vector2(125, -178), Vector2(195, -172),
			# Sisi barat (termasuk bekas area DwOrcGate)
			Vector2(-235, -110), Vector2(-220, -35), Vector2(-245, 35), Vector2(-215, 115),
			Vector2(-310, -40), Vector2(-330, 50), Vector2(-290, 130),
			# Sisi timur
			Vector2(220, -105), Vector2(238, -25), Vector2(225, 55), Vector2(242, 125),
			Vector2(295, -60), Vector2(315, 30), Vector2(290, 110),
			# Sisi selatan kiri & kanan (gerbang tengah x=-80..80 tetap lega)
			Vector2(-175, 175), Vector2(-115, 185), Vector2(115, 185), Vector2(175, 175),
		]
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = 4242
		var tex_tall: Texture2D = ResourceLoader.load("res://assets/art/nature/tree_tall.png") as Texture2D
		for i: int in ring_offsets.size():
			var pos: Vector2 = CAMP_CENTER + ring_offsets[i] + Vector2(rng.randf_range(-14.0, 14.0), rng.randf_range(-12.0, 12.0))
			var cell: Vector2i = Vector2i(int(pos.x / 16.0), int(pos.y / 16.0))
			var atlas: Vector2i = terrain.get_cell_atlas_coords(cell)
			if atlas.y == 0 and atlas.x >= 0 and atlas.x < 4:
				var tr_node: Node2D = tree_ps.instantiate() as Node2D
				tr_node.name = "CampTree_%d" % i
				tr_node.position = pos.round()
				tr_node.set("variant", "giant")
				ys.add_child(tr_node)
				tr_node.owner = root

		# 6) Isi kantong rumput kosong lainnya di deepwood.tscn dengan pohon giant secara organik
		var existing_pts: Array[Vector2] = []
		for ch: Node in ys.get_children():
			if ch is Node2D:
				existing_pts.append((ch as Node2D).position)
		var used_r: Rect2i = terrain.get_used_rect()
		var fill_idx: int = 0
		for gy: int in range(used_r.position.y + 5, used_r.position.y + used_r.size.y - 6, 5):
			for gx: int in range(used_r.position.x + 5, used_r.position.x + used_r.size.x - 5, 5):
				var pos: Vector2 = Vector2(gx * 16.0 + rng.randf_range(-20.0, 20.0), gy * 16.0 + rng.randf_range(-20.0, 20.0))
				if clear_rect.has_point(pos):
					continue
				# Jangan tutup jalur masuk gerbang selatan Markas Goblin
				if Rect2(CAMP_CENTER + Vector2(-75.0, 120.0), Vector2(150.0, 110.0)).has_point(pos):
					continue
				var cell: Vector2i = Vector2i(int(pos.x / 16.0), int(pos.y / 16.0))
				var atlas: Vector2i = terrain.get_cell_atlas_coords(cell)
				if not (atlas.y == 0 and atlas.x >= 0 and atlas.x < 4):
					continue
				var too_close: bool = false
				for ep: Vector2 in existing_pts:
					if pos.distance_to(ep) < 76.0:
						too_close = true
						break
				if too_close:
					continue
				var tr_fill: Node2D = tree_ps.instantiate() as Node2D
				tr_fill.name = "CampTree_Fill_%d" % fill_idx
				tr_fill.position = pos.round()
				tr_fill.set("variant", "giant")
				ys.add_child(tr_fill)
				tr_fill.owner = root
				existing_pts.append(pos)
				fill_idx += 1

	var out_ps: PackedScene = PackedScene.new()
	out_ps.pack(root)
	ResourceSaver.save(out_ps, DEEPWOOD_PATH)
	root.free()
	print_rich("[color=green]Selesai! Markas Goblin di deepwood.tscn berhasil di-redesign menjadi 3 zona lega.[/color]")
	quit(0)


func _add_prop(parent: Node, owner_root: Node, nm: String, tex: Texture2D, pos: Vector2, col_size: Vector2) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.name = nm
	body.position = pos.round()
	body.collision_layer = 1
	body.collision_mask = 0

	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if tex != null:
		spr.offset = Vector2(0.0, -tex.get_height() * 0.42)
	body.add_child(spr)

	var cs: CollisionShape2D = CollisionShape2D.new()
	cs.name = "CollisionShape2D"
	var sh: RectangleShape2D = RectangleShape2D.new()
	sh.size = col_size
	cs.shape = sh
	cs.position = Vector2(0.0, -col_size.y * 0.25)
	body.add_child(cs)

	parent.add_child(body)
	body.owner = owner_root
	spr.owner = owner_root
	cs.owner = owner_root

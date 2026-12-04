extends SceneTree
## Semantic TileMap Auto-Generator untuk seluruh 14 peta luar Benua Lumina.
## Mengonversi semua peta luar dari GroundSprite PNG menjadi 100% TileMapLayer murni
## menggunakan lumina_overworld.tres dengan aturan logika ketat:
##   1. Air dilarang muncul di bawah/dekat bangunan, NPC, peti, kuil, atau SpawnPoints.
##   2. Piksel air terisolasi (1x1) dibersihkan agar tidak ada genangan nyasar.
##   3. Pasir hanya muncul tepat di 1 ubin yang langsung berbatasan dengan air.
##   4. Tiap bioma memakai ubin yang sesuai (Kota=Paving, Salju=Salju, Rawa=Rawa, Alam=Rumput+Bunga V2).

const TILESET_PATH: String = "res://maps/tilesets/lumina_overworld.tres"

const REGIONS: Array[String] = [
	"village", "lake", "meadow", "forest", "deepwood", "river",
	"swamp", "snow", "road", "kgate", "kpasar", "kakademi", "kbawah", "kpermukiman",
]


func _init() -> void:
	var ts: TileSet = ResourceLoader.load(TILESET_PATH) as TileSet
	if ts == null:
		push_error("Gagal memuat %s" % TILESET_PATH)
		quit(1)
		return

	var target_regions: Array[String] = REGIONS
	var only_map_env: String = OS.get_environment("ONLY_MAP").strip_edges()
	if not only_map_env.is_empty():
		var filtered: Array[String] = []
		for part: String in only_map_env.split(",", false):
			var p: String = part.strip_edges()
			if REGIONS.has(p):
				filtered.append(p)
		if not filtered.is_empty():
			target_regions = filtered
	elif OS.get_environment("ONLY_CITY") == "1":
		target_regions = ["kgate", "kpasar", "kakademi", "kbawah", "kpermukiman"]
	for rid: String in target_regions:
		_convert_region(rid, ts)

	print_rich("[color=green]Selesai! Semua 14 peta luar kini 100%% TileMapLayer murni.[/color]")
	quit(0)


func _convert_region(rid: String, ts: TileSet) -> void:
	var scene_path: String = "res://maps/%s.tscn" % rid
	var png_path: String = "res://assets/art/ground/gnd_%s_custom.png" % rid
	var packed: PackedScene = ResourceLoader.load(scene_path) as PackedScene
	if packed == null:
		push_error("Gagal memuat %s" % scene_path)
		return
	var abs_png: String = ProjectSettings.globalize_path(png_path)
	var img: Image = Image.load_from_file(abs_png)
	if img == null:
		push_error("Gagal memuat %s" % abs_png)
		return

	var root: Node2D = packed.instantiate() as Node2D
	var cols: int = img.get_width() / 16
	var rows: int = img.get_height() / 16

	# 1) Kumpulkan zona aman (bangunan, NPC, jadwal NPC, peti, kuil, portal, spawn) — DILARANG ADA AIR
	var protected: Array[bool] = []
	protected.resize(cols * rows)
	protected.fill(false)
	_mark_protected_nodes(root, protected, cols, rows, rid)

	# Jika peta memiliki sumber asli sebelum seam_ground (khusus swamp yang airnya ditimpa hijau), muat sebagai referensi air.
	var swamp_src_img: Image = null
	if rid == "swamp":
		var swamp_src_abs: String = ProjectSettings.globalize_path("res://../tools/ground_src/gnd_swamp_custom.png")
		if FileAccess.file_exists(swamp_src_abs):
			swamp_src_img = Image.load_from_file(swamp_src_abs)

	# 2) Klasifikasi awal: 0=grass/background, 1=cobble biasa,
	# 2=water, 3=paving jalan kota terang.
	var is_city: bool = rid.begins_with("k")
	var kind: Array[int] = []
	kind.resize(cols * rows)
	kind.fill(0)

	for r: int in rows:
		for c: int in cols:
			var mean_rgb: Vector3 = _cell_mean_rgb(img, c, r)
			var rv: float = mean_rgb.x
			var gv: float = mean_rgb.y
			var bv: float = mean_rgb.z
			var is_w: bool = bv > rv + 15.0 and bv > 130.0 and gv > 110.0 and rv < 175.0
			if rid == "snow":
				is_w = bv > rv + 22.0 and bv > 140.0 and rv < 195.0
			elif rid == "swamp" and swamp_src_img != null:
				var sw_rgb: Vector3 = _cell_mean_rgb(swamp_src_img, c, r)
				is_w = is_w or (sw_rgb.z > sw_rgb.x and sw_rgb.z > 112.0)
			var is_dirt: bool = rv > 120.0 and rv > gv + 18.0 and gv > 80.0 and bv < 120.0 and rv - bv > 60.0
			var is_cobble: bool = absf(rv - gv) < 16.0 and (rv - bv) > 2.0 and (rv - bv) < 30.0 and rv > 115.0 and rv < 220.0
			var chroma: float = maxf(rv, maxf(gv, bv)) - minf(rv, minf(gv, bv))
			var lightness: float = (rv + gv + bv) / 3.0
			var is_light_city_road: bool = is_city and chroma < 34.0 and lightness >= 180.0 and rv > bv + 4.0
			if rid == "kakademi":
				# Jalan batu krem Akademi (rv > gv > bv) & kavling batu abu (gv <= rv + 6) adalah batu, bukan rumput
				if rv > gv + 2.0 and lightness >= 155.0:
					is_light_city_road = true
				elif gv <= rv + 6.0 and lightness >= 95.0:
					is_cobble = true
			if is_w and not protected[r * cols + c] and not is_city:
				kind[r * cols + c] = 2
			elif is_light_city_road:
				kind[r * cols + c] = 3
			elif is_dirt or (is_city and is_cobble):
				kind[r * cols + c] = 1
			else:
				kind[r * cols + c] = 0

	# 3) Bersihkan genangan air terisolasi (sel air yang punya <= 1 tetangga air diubah jadi rumput)
	var clean_w: Array[int] = kind.duplicate()
	for r: int in range(1, rows - 1):
		for c: int in range(1, cols - 1):
			if kind[r * cols + c] != 2:
				continue
			var wn: int = 0
			if kind[(r - 1) * cols + c] == 2: wn += 1
			if kind[(r + 1) * cols + c] == 2: wn += 1
			if kind[r * cols + (c - 1)] == 2: wn += 1
			if kind[r * cols + (c + 1)] == 2: wn += 1
			if wn <= 1:
				clean_w[r * cols + c] = 0
	kind = clean_w

	# 3b) Sambungkan 5 mulut sungai lintas wilayah sesuai koordinat ubin global WorldLayout
	# (lake<->forest, forest<->river, snow<->meadow, meadow<->river, river<->swamp)
	if rid == "lake":
		for r: int in range(maxi(0, rows - 22), mini(rows, rows - 16)):
			for c: int in range(maxi(0, cols - 6), cols):
				if not protected[r * cols + c]:
					kind[r * cols + c] = 2
	elif rid == "forest":
		for r: int in range(0, mini(rows, 6)):
			for c: int in range(0, mini(cols, 6)):
				if not protected[r * cols + c]:
					kind[r * cols + c] = 2
		# Sambungkan sungai Hutan Lumina ke tepi kanan (row 31..34) agar bertemu tepat dengan sungai di Region_river
		for c: int in range(maxi(0, cols - 20), cols):
			var t_f: float = float(c - (cols - 20)) / 19.0
			var mid_r: int = int(round(lerpf(39.0, 32.0, t_f)))
			for dr: int in [-1, 0, 1, 2]:
				var rr: int = clampi(mid_r + dr, 0, rows - 1)
				if not protected[rr * cols + c]:
					kind[rr * cols + c] = 2
	elif rid == "snow":
		# Mulut selatan sungai es Puncak Beku (gx=249+47..51=296..300) bertemu utara Padang Angin
		for r: int in range(maxi(0, rows - 5), rows):
			for c: int in range(47, mini(cols, 52)):
				if not protected[r * cols + c]:
					kind[r * cols + c] = 2
	elif rid == "meadow":
		# Mulut utara Padang Angin (gx=251+45..49=296..300) bertemu selatan Puncak Beku
		for r: int in range(0, mini(rows, 5)):
			for c: int in range(45, mini(cols, 50)):
				if not protected[r * cols + c]:
					kind[r * cols + c] = 2
		# Mulut tenggara Padang Angin (c=72..81 -> gx=329..332 di r=rows-1) bertemu utara Jalur Sungai Senja
		for r: int in range(maxi(0, rows - 5), rows):
			var t_m: float = float(r - (rows - 5)) / 4.0
			var mid_c: int = int(round(lerpf(74.0, 79.0, t_m)))
			for dc: int in [-1, 0, 1, 2]:
				var cc: int = clampi(mid_c + dc, 0, cols - 1)
				if not protected[r * cols + cc]:
					kind[r * cols + cc] = 2
	elif rid == "river":
		# Mulut kiri Region_river (col 0..5, row 31..34) menyambung tepat ke tepi kanan Region_forest
		for r: int in range(31, mini(rows, 35)):
			for c: int in range(0, mini(cols, 6)):
				if not protected[r * cols + c]:
					kind[r * cols + c] = 2
		# Mulut utara anak sungai (col 62..66 -> gx=329..333) menyambung ke tenggara Padang Angin
		for r: int in range(0, mini(rows, 5)):
			for c: int in range(62, mini(cols, 67)):
				if not protected[r * cols + c]:
					kind[r * cols + c] = 2
		# Sambungkan aliran sungai utama yang terputus di antara tikungan barat & jembatan timur (col 68..91, row 39..41)
		for r: int in range(mini(rows - 1, 39), mini(rows, 42)):
			for c: int in range(mini(cols - 1, 68), mini(cols, 91)):
				if not protected[r * cols + c]:
					kind[r * cols + c] = 2
		# Mulut kanan Region_river (col cols-6..cols-1, row 35..39) menyambung ke barat Rawa Senja
		for r: int in range(35, mini(rows, 40)):
			for c: int in range(maxi(0, cols - 6), cols):
				if not protected[r * cols + c]:
					kind[r * cols + c] = 2
	elif rid == "swamp":
		# Mulut barat Rawa Senja (col 0..5, row 35..39) menyambung ke timur Jalur Sungai Senja
		for r: int in range(35, mini(rows, 40)):
			for c: int in range(0, mini(cols, 6)):
				if not protected[r * cols + c]:
					kind[r * cols + c] = 2

	# 3b-jembatan) Tanam node Bridge_* dari BridgesData jika belum ada di scene
	var rid_sn: StringName = StringName(rid)
	if BridgesData.LIST.has(rid_sn):
		var br_list: Array = BridgesData.LIST[rid_sn] as Array
		var tex_list: Array = BridgesData.TEXTURES.get(rid_sn, []) as Array
		for bi: int in br_list.size():
			var bname: String = "Bridge_%d" % bi
			var bnode: Sprite2D = root.get_node_or_null(bname) as Sprite2D
			var br_rect: Rect2i = br_list[bi] as Rect2i
			if bi < tex_list.size():
				var btex: Texture2D = ResourceLoader.load("res://assets/art/bridges/%s" % str(tex_list[bi])) as Texture2D
				if btex != null:
					if bnode == null:
						bnode = Sprite2D.new()
						bnode.name = bname
						root.add_child(bnode)
						bnode.owner = root
					bnode.texture = btex
					bnode.centered = false
					bnode.position = Vector2(br_rect.position)
					bnode.scale = Vector2(br_rect.size) / btex.get_size()
					bnode.z_index = -5

	# 3c) Pastikan aliran sungai menyambung mulus di bawah setiap jembatan kayu (Bridge_*)
	for ch: Node in root.get_children():
		if ch is Sprite2D and ch.name.begins_with("Bridge"):
			var bspr: Sprite2D = ch as Sprite2D
			if bspr.texture != null:
				var bsz: Vector2 = bspr.texture.get_size() * bspr.scale
				var bx0: int = int(bspr.position.x / 16.0)
				var by0: int = int(bspr.position.y / 16.0)
				var bx1: int = int((bspr.position.x + bsz.x) / 16.0)
				var by1: int = int((bspr.position.y + bsz.y) / 16.0)
				# Isi bagian tengah jembatan (sisakan 1 ubin ujung pangkal jembatan untuk daratan)
				# dan sambungkan otomatis celah pasir/rumput hingga 8 ubin (dengan toleransi belokan +-2 ubin)
				# ke aliran sungai utama di kiri/kanan (atau atas/bawah) jembatan.
				if bsz.y > bsz.x:
					var mid_r: int = int((by0 + by1) * 0.5)
					for r: int in range(maxi(0, by0 + 1), mini(rows, by1 - 1)):
						for c: int in range(maxi(0, bx0), mini(cols, bx1 + 1)):
							kind[r * cols + c] = 2
					# Cari air terdekat di kiri (hingga 8 ubin, toleransi +-2 baris) lalu sambungkan selebar 3 ubin
					var found_l: Vector2i = Vector2i(-1, -1)
					for step: int in range(1, 9):
						var cc: int = bx0 - step
						if cc < 0:
							break
						for dr: int in [0, -1, 1, -2, 2]:
							var rr: int = mid_r + dr
							if rr >= 0 and rr < rows and kind[rr * cols + cc] == 2:
								found_l = Vector2i(cc, rr)
								break
						if found_l.x >= 0:
							break
					if found_l.x >= 0:
						for cc: int in range(found_l.x, bx0 + 1):
							var t_lerp: float = float(cc - found_l.x) / maxf(1.0, float(bx0 - found_l.x))
							var cr: int = int(round(lerpf(float(found_l.y), float(mid_r), t_lerp)))
							for dr: int in [-1, 0, 1]:
								var rr: int = clampi(cr + dr, 0, rows - 1)
								kind[rr * cols + cc] = 2
					# Cari air terdekat di kanan (hingga 8 ubin, toleransi +-2 baris)
					var found_r: Vector2i = Vector2i(-1, -1)
					for step: int in range(1, 9):
						var cc: int = bx1 + step
						if cc >= cols:
							break
						for dr: int in [0, -1, 1, -2, 2]:
							var rr: int = mid_r + dr
							if rr >= 0 and rr < rows and kind[rr * cols + cc] == 2:
								found_r = Vector2i(cc, rr)
								break
						if found_r.x >= 0:
							break
					if found_r.x >= 0:
						for cc: int in range(bx1, found_r.x + 1):
							var t_lerp: float = float(cc - bx1) / maxf(1.0, float(found_r.x - bx1))
							var cr: int = int(round(lerpf(float(mid_r), float(found_r.y), t_lerp)))
							for dr: int in [-1, 0, 1]:
								var rr: int = clampi(cr + dr, 0, rows - 1)
								kind[rr * cols + cc] = 2
				else:
					var mid_c: int = int((bx0 + bx1) * 0.5)
					for r: int in range(maxi(0, by0), mini(rows, by1 + 1)):
						for c: int in range(maxi(0, bx0 + 1), mini(cols, bx1 - 1)):
							kind[r * cols + c] = 2
					# Cari air terdekat di atas & bawah (hingga 8 ubin, toleransi +-2 kolom)
					var found_t: Vector2i = Vector2i(-1, -1)
					for step: int in range(1, 9):
						var rr: int = by0 - step
						if rr < 0:
							break
						for dc: int in [0, -1, 1, -2, 2]:
							var cc: int = mid_c + dc
							if cc >= 0 and cc < cols and kind[rr * cols + cc] == 2:
								found_t = Vector2i(cc, rr)
								break
						if found_t.y >= 0:
							break
					if found_t.y >= 0:
						for rr: int in range(found_t.y, by0 + 1):
							var t_lerp: float = float(rr - found_t.y) / maxf(1.0, float(by0 - found_t.y))
							var cc_mid: int = int(round(lerpf(float(found_t.x), float(mid_c), t_lerp)))
							for dc: int in [-1, 0, 1]:
								var cc: int = clampi(cc_mid + dc, 0, cols - 1)
								kind[rr * cols + cc] = 2
					var found_b: Vector2i = Vector2i(-1, -1)
					for step: int in range(1, 9):
						var rr: int = by1 + step
						if rr >= rows:
							break
						for dc: int in [0, -1, 1, -2, 2]:
							var cc: int = mid_c + dc
							if cc >= 0 and cc < cols and kind[rr * cols + cc] == 2:
								found_b = Vector2i(cc, rr)
								break
						if found_b.y >= 0:
							break
					if found_b.y >= 0:
						for rr: int in range(by1, found_b.y + 1):
							var t_lerp: float = float(rr - by1) / maxf(1.0, float(found_b.y - by1))
							var cc_mid: int = int(round(lerpf(float(mid_c), float(found_b.x), t_lerp)))
							for dc: int in [-1, 0, 1]:
								var cc: int = clampi(cc_mid + dc, 0, cols - 1)
								kind[rr * cols + cc] = 2

	# 3d) Tanah terbuka kontekstual: aktivitas desa dan kondisi lingkungan alam liar.
	# Hanya mengganti rumput, sehingga jalan dan air selalu memiliki prioritas lebih tinggi.
	var bare_ground: Array[bool] = _apply_bare_ground_triggers(
		root, kind, protected, cols, rows, rid, is_city
	)
	var removed_road_trees: int = _remove_trees_on_roads(root, kind, bare_ground, cols, rows, is_city or rid == "village")
	root.set_meta(&"trees_removed_from_roads", removed_road_trees)
	var bare_count: int = 0
	for is_bare: bool in bare_ground:
		if is_bare:
			bare_count += 1
	root.set_meta(&"bare_ground_patch_count", bare_count)

	# 4) Sembunyikan layer lama & hapus GroundSprite PNG lama (kecuali kakademi yang memakai peta batu krem & curbs 3D khusus)
	for legacy_layer_name: String in ["GroundDirt", "GroundSand", "GroundGrass"]:
		var legacy_tml: CanvasItem = root.get_node_or_null(legacy_layer_name) as CanvasItem
		if legacy_tml != null:
			legacy_tml.visible = false
	var old_spr: Sprite2D = root.get_node_or_null("GroundSprite") as Sprite2D
	if rid == "kakademi":
		if old_spr == null:
			old_spr = Sprite2D.new()
			old_spr.name = "GroundSprite"
			old_spr.centered = false
			old_spr.position = Vector2.ZERO
			root.add_child(old_spr)
			old_spr.owner = root
		old_spr.texture = ResourceLoader.load("res://assets/art/ground/gnd_%s_custom.png" % rid) as Texture2D
		old_spr.z_index = -5
	elif old_spr != null:
		root.remove_child(old_spr)
		old_spr.free()
	var old_water: TileMapLayer = root.get_node_or_null("GroundWater") as TileMapLayer
	if old_water != null:
		old_water.clear()
		old_water.tile_set = ts

	# 5) Siapkan GroundTerrain (1 layer utama untuk semua permukaan + Physics air otomatis)
	var terrain: TileMapLayer = root.get_node_or_null("GroundTerrain") as TileMapLayer
	if terrain == null:
		terrain = TileMapLayer.new()
		terrain.name = "GroundTerrain"
		root.add_child(terrain)
		root.move_child(terrain, 0)
		terrain.owner = root
	terrain.tile_set = ts
	terrain.z_index = -8
	terrain.visible = true
	terrain.modulate = Color.WHITE
	terrain.self_modulate = Color.WHITE
	terrain.clear()

	# 5b) Siapkan GroundEdge (tepian rumput bergerigi transparan di atas jalan tanah & pasir)
	var edge_layer: TileMapLayer = root.get_node_or_null("GroundEdge") as TileMapLayer
	if edge_layer == null:
		edge_layer = TileMapLayer.new()
		edge_layer.name = "GroundEdge"
		root.add_child(edge_layer)
		root.move_child(edge_layer, 1)
		edge_layer.owner = root
	edge_layer.tile_set = ts
	edge_layer.z_index = -7
	edge_layer.visible = true
	edge_layer.modulate = Color(1.05, 1.18, 1.52, 1.0) if rid == "snow" else Color.WHITE
	edge_layer.clear()

	# Tandai ubin mana yang rumput hijau (untuk menyalakan tepian bergerigi di jalan/pasir tetangganya)
	var is_grass_cell: Array[bool] = []
	is_grass_cell.resize(cols * rows)
	is_grass_cell.fill(false)

	for r: int in rows:
		for c: int in cols:
			var k: int = kind[r * cols + c]
			var h: int = abs((c * 37 + r * 73 + c * r * 11))
			var v: int = h % 4
			if k == 2:
				# Air Dalam di tengah sungai/danau (jika 4 sisi N,E,S,W semuanya air), Air Dangkal di tepian
				var all_w: bool = (
					r > 0 and kind[(r - 1) * cols + c] == 2
					and r < rows - 1 and kind[(r + 1) * cols + c] == 2
					and c > 0 and kind[r * cols + (c - 1)] == 2
					and c < cols - 1 and kind[r * cols + (c + 1)] == 2
				)
				if rid == "swamp" or all_w:
					terrain.set_cell(Vector2i(c, r), 0, Vector2i(12 + v, 1))
				else:
					terrain.set_cell(Vector2i(c, r), 0, Vector2i(12 + v, 0))
			elif k == 3:
				# Baris 9 kolom 0..3 = paving batu putih untuk badan jalan kota.
				terrain.set_cell(Vector2i(c, r), 0, Vector2i(v, 9))
			elif k == 1:
				if is_city:
					# Baris 1 kolom 0..3 = paving abu-abu untuk trotoar/kapling.
					terrain.set_cell(Vector2i(c, r), 0, Vector2i(v, 1))
				else:
					terrain.set_cell(Vector2i(c, r), 0, Vector2i(4 + v, 0))
			else:
				var near_water: bool = false
				if rid != "snow" and rid != "swamp" and not is_city:
					for oy: int in [-1, 0, 1]:
						for ox: int in [-1, 0, 1]:
							var rr: int = r + oy
							var cc: int = c + ox
							if rr >= 0 and rr < rows and cc >= 0 and cc < cols and kind[rr * cols + cc] == 2:
								near_water = true
								break
						if near_water:
							break
				if near_water:
					terrain.set_cell(Vector2i(c, r), 0, Vector2i(8 + v, 0))
				elif rid == "snow":
					terrain.set_cell(Vector2i(c, r), 0, Vector2i(4 + v, 1))
				elif rid == "swamp":
					terrain.set_cell(Vector2i(c, r), 0, Vector2i(8 + v, 1))
				else:
					var gv_idx: int = 3 if (h % 8 == 0) else (h % 3)
					terrain.set_cell(Vector2i(c, r), 0, Vector2i(gv_idx, 0))
					is_grass_cell[r * cols + c] = true

	# Kumpulkan petak ladang (FarmSoil / GroundFarm) agar tidak ditimpa GroundEdge / GroundDeco
	var is_farm_cell: Dictionary = {}
	for farm_name: String in ["FarmSoil", "GroundFarm"]:
		var farm_tml: TileMapLayer = root.get_node_or_null(farm_name) as TileMapLayer
		if farm_tml != null:
			for fc: Vector2i in farm_tml.get_used_cells():
				is_farm_cell[fc] = true

	# Lukis pinggiran rumput bergerigi (Baris 4) & tepian pantai pasir-sungai (Baris 5) dengan variasi flip acak
	for r: int in rows:
		for c: int in cols:
			if is_farm_cell.has(Vector2i(c, r)):
				continue
			var h: int = abs((c * 37 + r * 73 + c * r * 11))
			if kind[r * cols + c] == 2:
				# Tepian pantai (Baris 5) pada ubin air yang menyentuh daratan/pasir
				var smask: int = 0
				if r > 0 and kind[(r - 1) * cols + c] != 2:
					smask |= 1
				if c < cols - 1 and kind[r * cols + (c + 1)] != 2:
					smask |= 2
				if r < rows - 1 and kind[(r + 1) * cols + c] != 2:
					smask |= 4
				if c > 0 and kind[r * cols + (c - 1)] != 2:
					smask |= 8
				if smask > 0:
					var alt_s: int = 0
					if (smask == 1 or smask == 4) and (h % 2 == 1):
						alt_s = TileSetAtlasSource.TRANSFORM_FLIP_H
					elif (smask == 2 or smask == 8) and (h % 2 == 1):
						alt_s = TileSetAtlasSource.TRANSFORM_FLIP_V
					edge_layer.set_cell(Vector2i(c, r), 0, Vector2i(smask, 5), alt_s)
			elif rid != "snow" and rid != "swamp" and not is_grass_cell[r * cols + c]:
				# Pinggiran rumput bergerigi (Baris 4) pada ubin jalan/pasir yang menyentuh rumput
				var gmask: int = 0
				if r > 0 and is_grass_cell[(r - 1) * cols + c]:
					gmask |= 1
				if c < cols - 1 and is_grass_cell[r * cols + (c + 1)]:
					gmask |= 2
				if r < rows - 1 and is_grass_cell[(r + 1) * cols + c]:
					gmask |= 4
				if c > 0 and is_grass_cell[r * cols + (c - 1)]:
					gmask |= 8
				if gmask > 0:
					var alt_g: int = 0
					if (gmask == 1 or gmask == 4) and (h % 2 == 1):
						alt_g = TileSetAtlasSource.TRANSFORM_FLIP_H
					elif (gmask == 2 or gmask == 8) and (h % 2 == 1):
						alt_g = TileSetAtlasSource.TRANSFORM_FLIP_V
					edge_layer.set_cell(Vector2i(c, r), 0, Vector2i(gmask, 4), alt_g)
				elif kind[r * cols + c] == 0:
					# Ubin pasir yang menyentuh jalan tanah -> transisi lembut tanah-pasir (Baris 6)
					var dmask: int = 0
					if r > 0 and kind[(r - 1) * cols + c] == 1:
						dmask |= 1
					if c < cols - 1 and kind[r * cols + (c + 1)] == 1:
						dmask |= 2
					if r < rows - 1 and kind[(r + 1) * cols + c] == 1:
						dmask |= 4
					if c > 0 and kind[r * cols + (c - 1)] == 1:
						dmask |= 8
					if dmask > 0:
						var alt_d: int = 0
						if (dmask == 1 or dmask == 4) and (h % 2 == 1):
							alt_d = TileSetAtlasSource.TRANSFORM_FLIP_H
						elif (dmask == 2 or dmask == 8) and (h % 2 == 1):
							alt_d = TileSetAtlasSource.TRANSFORM_FLIP_V
						edge_layer.set_cell(Vector2i(c, r), 0, Vector2i(dmask, 6), alt_d)

	# 5c) Siapkan GroundDeco (bunga, rumput liar, kerikil, Grass Patches, Worn Paths, & Ground Decals)
	var deco_layer: TileMapLayer = root.get_node_or_null("GroundDeco") as TileMapLayer
	if deco_layer == null:
		deco_layer = TileMapLayer.new()
		deco_layer.name = "GroundDeco"
		root.add_child(deco_layer)
		root.move_child(deco_layer, 2)
		deco_layer.owner = root
	deco_layer.tile_set = ts
	deco_layer.z_index = -6
	deco_layer.visible = true
	deco_layer.modulate = Color.WHITE
	deco_layer.clear()

	# Kumpulkan posisi pohon & bangunan untuk penempatan Fallen Leaves dan Worn Paths secara kontekstual
	var near_tree: Array[bool] = []
	near_tree.resize(cols * rows)
	near_tree.fill(false)
	var worn_spot: Array[bool] = []
	worn_spot.resize(cols * rows)
	worn_spot.fill(false)

	var ysorted_deco: Node = root.get_node_or_null("YSorted")
	if ysorted_deco != null:
		for ch: Node in ysorted_deco.get_children():
			if not (ch is Node2D):
				continue
			var n2: Node2D = ch as Node2D
			var nm: String = n2.name
			var cx: int = int(n2.position.x / 16.0)
			var cy: int = int(n2.position.y / 16.0)
			if nm.begins_with("NatTree") or nm.begins_with("BorderTree"):
				for dy: int in range(-1, 2):
					for dx: int in range(-1, 2):
						var rr: int = cy + dy
						var cc: int = cx + dx
						if rr >= 0 and rr < rows and cc >= 0 and cc < cols:
							near_tree[rr * cols + cc] = true
			elif nm.contains("House") or nm.contains("Inn") or nm.contains("Temple") or nm.contains("Well") or nm.contains("Shop"):
				# Area terinjak tepat di depan pintu bangunan / sekitar sumur (baris cy+1..cy+2)
				for dy: int in range(1, 3):
					for dx: int in range(-1, 2):
						var rr: int = cy + dy
						var cc: int = cx + dx
						if rr >= 0 and rr < rows and cc >= 0 and cc < cols:
							worn_spot[rr * cols + cc] = true

	# Klaster organik Grass Patches (blok 2x2 / 3x2 di ~12% padang rumput terbuka)
	var grass_patch: Array[bool] = []
	grass_patch.resize(cols * rows)
	grass_patch.fill(false)
	for r: int in range(1, rows - 2):
		for c: int in range(1, cols - 2):
			if not is_grass_cell[r * cols + c] or protected[r * cols + c]:
				continue
			var seed_h: int = abs((c * 71 + r * 131 + c * r * 29)) % 100
			if seed_h < 3:
				var pw: int = 2 + (seed_h % 2)
				var ph: int = 2
				for dy: int in ph:
					for dx: int in pw:
						var rr: int = r + dy
						var cc: int = c + dx
						if rr < rows and cc < cols and is_grass_cell[rr * cols + cc] and not protected[rr * cols + cc]:
							grass_patch[rr * cols + cc] = true

	for r: int in rows:
		for c: int in cols:
			if is_farm_cell.has(Vector2i(c, r)):
				continue
			var idx: int = r * cols + c
			var h: int = abs((c * 53 + r * 97 + c * r * 17))
			# 1) Worn Paths di depan pintu rumah / sumur (boleh di zona protected bangunan)
			if worn_spot[idx] and is_grass_cell[idx]:
				deco_layer.set_cell(Vector2i(c, r), 0, Vector2i(4 + (h % 4), 8))
				continue
			if protected[idx]:
				continue
			if is_grass_cell[idx]:
				# 2) Fallen Leaves di sekitar kaki pohon (hutan, desa, padang)
				if near_tree[idx] and (h % 100) < 38:
					deco_layer.set_cell(Vector2i(c, r), 0, Vector2i(11 + (h % 3), 8))
				# 3) Grass Patches klaster organik (~10-15% padang terbuka)
				elif grass_patch[idx]:
					deco_layer.set_cell(Vector2i(c, r), 0, Vector2i(h % 4, 8))
				else:
					# 4) Taburan tipis alami: ~4% bunga, ~5% rumput liar, ~2% semanggi
					var mod_v: int = h % 100
					if mod_v < 4:
						deco_layer.set_cell(Vector2i(c, r), 0, Vector2i(h % 5, 7))
					elif mod_v < 9:
						deco_layer.set_cell(Vector2i(c, r), 0, Vector2i(5 + (h % 4), 7))
					elif mod_v < 11:
						deco_layer.set_cell(Vector2i(c, r), 0, Vector2i(13 + (h % 3), 7))
			elif kind[idx] == 1:
				if bare_ground[idx]:
					# Tanah terbuka berbeda dari jalan: detail jarang, tanpa jejak roda.
					if (h % 100) < 22:
						deco_layer.set_cell(Vector2i(c, r), 0, Vector2i(9 + (h % 4), 7))
				elif is_city:
					# 5) City Cobble Cracks & Moss (~7% di paving batu kota)
					if (h % 100) < 7:
						deco_layer.set_cell(Vector2i(c, r), 0, Vector2i(8 + (h % 3), 8))
				else:
					# 6) Wheel Tracks di jalan utama (road/village) atau kerikil halus (~6%)
					var is_main_road: bool = (rid == "road" or rid == "village")
					var horiz_road: bool = (c > 0 and c < cols - 1 and kind[r * cols + c - 1] == 1 and kind[r * cols + c + 1] == 1)
					var vert_road: bool = (r > 0 and r < rows - 1 and kind[(r - 1) * cols + c] == 1 and kind[(r + 1) * cols + c] == 1)
					if is_main_road and (h % 100) < 10 and (horiz_road or vert_road):
						deco_layer.set_cell(Vector2i(c, r), 0, Vector2i(14 if horiz_road else 15, 8))
					elif (h % 100) < 6:
						deco_layer.set_cell(Vector2i(c, r), 0, Vector2i(9 + (h % 4), 7))

	MapBuilderHelper.save_scene(root, scene_path)
	print_rich("  [color=cyan]%s.tscn[/color] -> TileMapLayer (%dx%d ubin)" % [rid, cols, rows])


func _cell_mean_rgb(img: Image, cell_x: int, cell_y: int) -> Vector3:
	var total: Vector3 = Vector3.ZERO
	var samples: int = 0
	for offset_y: int in [2, 5, 8, 11, 14]:
		for offset_x: int in [2, 5, 8, 11, 14]:
			var color: Color = img.get_pixel(cell_x * 16 + offset_x, cell_y * 16 + offset_y)
			total += Vector3(color.r, color.g, color.b) * 255.0
			samples += 1
	return total / float(samples)


## Jalan memiliki prioritas navigasi. Hanya pohon non-kota yang pangkal/collider-nya
## tepat berada pada sel jalan yang dibuang; kanopi dari sisi jalan tetap boleh menaungi.
func _remove_trees_on_roads(
	root: Node2D,
	kind: Array[int],
	bare_ground: Array[bool],
	cols: int,
	rows: int,
	skip_removal: bool
) -> int:
	if skip_removal:
		return 0
	var ysorted: Node = root.get_node_or_null("YSorted")
	if ysorted == null:
		return 0
	var remove_list: Array[Node] = []
	for child: Node in ysorted.get_children():
		if not (child is SproutTree):
			continue
		var pos: Vector2 = (child as Node2D).position
		var cell: Vector2i = Vector2i(int(floor(pos.x / 16.0)), int(floor(pos.y / 16.0)))
		if cell.x < 0 or cell.x >= cols or cell.y < 0 or cell.y >= rows:
			continue
		var idx: int = cell.y * cols + cell.x
		if kind[idx] == 1 and not bare_ground[idx]:
			remove_list.append(child)
	for child: Node in remove_list:
		ysorted.remove_child(child)
		child.free()
	return remove_list.size()


## Membuat pulau tanah terbuka dari objek pemicu dan dry spot deterministik.
## Urutan permukaan: air/jalan > tanah terbuka > rumput tebal pohon > rumput biasa.
func _apply_bare_ground_triggers(
	root: Node2D,
	kind: Array[int],
	protected: Array[bool],
	cols: int,
	rows: int,
	rid: String,
	is_city: bool
) -> Array[bool]:
	var bare: Array[bool] = []
	bare.resize(cols * rows)
	bare.fill(false)
	if is_city or rid == "snow" or rid == "swamp":
		return bare

	var ysorted: Node = root.get_node_or_null("YSorted")
	if ysorted != null:
		for ch: Node in ysorted.get_children():
			if not (ch is Node2D) or ch is SproutTree:
				continue
			var n2: Node2D = ch as Node2D
			var lower_name: String = String(n2.name).to_lower()
			if lower_name.begins_with("natdeco") or lower_name.begins_with("border"):
				continue
			var center: Vector2i = Vector2i(int(n2.position.x / 16.0), int(n2.position.y / 16.0))
			var radius: Vector2i = Vector2i.ZERO
			var offset: Vector2i = Vector2i.ZERO

			# Aktivitas warga: tanah aus di depan bangunan, sumur, pasar, dan kandang.
			if _name_has_any(lower_name, ["house", "inn", "temple", "shop", "stall", "blacksmith", "smith"]):
				radius = Vector2i(1, 1)
				offset = Vector2i(0, 1)
			elif _name_has_any(lower_name, ["well", "market", "garden", "stable", "pen"]):
				radius = Vector2i(2, 1)
			# Pagar panjang tidak boleh mengubah seluruh pekarangan menjadi tanah.
			# Hanya sebagian tiang mendapat bekas injakan kecil yang stabil.
			elif lower_name.contains("fence"):
				var fence_seed: int = _ground_hash(center.x, center.y, String(n2.name).hash())
				if (fence_seed % 4) == 0:
					radius = Vector2i(1, 0)
			# Aktivitas kamp dan area kerja di alam liar.
			elif _name_has_any(lower_name, ["camp", "tent", "fire", "forge", "cage", "palisade", "wagon", "fortress", "hut"]):
				radius = Vector2i(2, 2)
			# Kondisi tanah di sekitar benda berat atau titik yang sering didatangi.
			elif _name_has_any(lower_name, ["rock", "log", "stump", "chest"]):
				radius = Vector2i(2, 1)

			if radius != Vector2i.ZERO:
				var object_seed: int = _ground_hash(center.x, center.y, String(n2.name).hash())
				_paint_bare_patch(kind, bare, cols, rows, center + offset, radius, object_seed)

	# Area terbuka memperoleh sedikit dry spot yang stabil antargenerasi.
	# Desa mengandalkan aktivitas warga agar pekarangannya tetap terawat.
	if rid != "village":
		var region_seed: int = rid.hash()
		for r: int in range(6, rows - 6, 10):
			for c: int in range(6, cols - 6, 10):
				var dry_hash: int = _ground_hash(c, r, region_seed)
				if (dry_hash % 100) >= 18:
					continue
				var center: Vector2i = Vector2i(
					c + (_ground_hash(c, r, dry_hash + 11) % 7) - 3,
					r + (_ground_hash(c, r, dry_hash + 17) % 7) - 3
				)
				if not _has_open_grass(kind, protected, cols, rows, center, 2):
					continue
				var radius: Vector2i = Vector2i(1 + (dry_hash % 2), 1 + (int(dry_hash / 3) % 2))
				_paint_bare_patch(kind, bare, cols, rows, center, radius, dry_hash)

	return bare


func _paint_bare_patch(
	kind: Array[int],
	bare: Array[bool],
	cols: int,
	rows: int,
	center: Vector2i,
	radius: Vector2i,
	seed_value: int
) -> void:
	for dy: int in range(-radius.y, radius.y + 1):
		for dx: int in range(-radius.x, radius.x + 1):
			var rr: int = center.y + dy
			var cc: int = center.x + dx
			if rr < 1 or rr >= rows - 1 or cc < 1 or cc >= cols - 1:
				continue
			var nx: float = float(dx) / maxf(1.0, float(radius.x) + 0.35)
			var ny: float = float(dy) / maxf(1.0, float(radius.y) + 0.35)
			var edge_noise: float = float((_ground_hash(cc, rr, seed_value) % 21) - 10) / 100.0
			if nx * nx + ny * ny > 1.0 + edge_noise:
				continue
			var idx: int = rr * cols + cc
			if kind[idx] != 0:
				continue
			kind[idx] = 1
			bare[idx] = true


func _has_open_grass(
	kind: Array[int],
	protected: Array[bool],
	cols: int,
	rows: int,
	center: Vector2i,
	radius: int
) -> bool:
	for dy: int in range(-radius, radius + 1):
		for dx: int in range(-radius, radius + 1):
			var rr: int = center.y + dy
			var cc: int = center.x + dx
			if rr < 1 or rr >= rows - 1 or cc < 1 or cc >= cols - 1:
				return false
			var idx: int = rr * cols + cc
			if kind[idx] != 0 or protected[idx]:
				return false
	return true


func _name_has_any(lower_name: String, needles: Array[String]) -> bool:
	for needle: String in needles:
		if lower_name.contains(needle):
			return true
	return false


func _ground_hash(a: int, b: int, seed_value: int) -> int:
	var value: int = (a * 374761393 + b * 668265263 + seed_value * 1274126177) & 0x7fffffff
	value = ((value ^ (value >> 13)) * 1274126177) & 0x7fffffff
	return value ^ (value >> 16)


func _mark_protected_nodes(root: Node2D, protected: Array[bool], cols: int, rows: int, rid: String) -> void:
	var ysorted: Node = root.get_node_or_null("YSorted")
	if ysorted != null:
		for ch: Node in ysorted.get_children():
			if not (ch is Node2D):
				continue
			var n2: Node2D = ch as Node2D
			var nm: String = n2.name
			# Abaikan pohon/dekorasi alam, lindungi bangunan, NPC, peti, kuil, gerbang
			if nm.begins_with("NatTree") or nm.begins_with("BorderTree") or nm.begins_with("NatDeco"):
				continue
			var rad: int = 3 if (nm.contains("House") or nm.contains("Inn") or nm.contains("Temple") or nm.contains("Gate") or nm.contains("Fort") or nm.contains("Academy")) else 1
			_protect_cell(protected, cols, rows, n2.position, rad)
			if ch is NpcActor and NpcScheduleDatabase.SCHEDULES.has(nm):
				for raw_slot: Variant in NpcScheduleDatabase.SCHEDULES[nm] as Array:
					var slot: Dictionary = raw_slot as Dictionary
					if slot.has("pos"):
						_protect_cell(protected, cols, rows, slot["pos"] as Vector2, 1)
					for wp: Variant in slot.get("waypoints", []) as Array:
						_protect_cell(protected, cols, rows, wp as Vector2, 1)

	for spot_var: Variant in NpcLifeSpotDatabase.get_spots(rid):
		var spot: Dictionary = spot_var as Dictionary
		for key: String in ["slots", "approach", "points"]:
			for pt_var: Variant in spot.get(key, []) as Array:
				_protect_cell(protected, cols, rows, pt_var as Vector2, 1)
		if spot.has("door"):
			_protect_cell(protected, cols, rows, spot["door"] as Vector2, 1)

	for ch_root: Node in root.get_children():
		if ch_root is Portal:
			_protect_cell(protected, cols, rows, (ch_root as Node2D).position, 2)

	var spawns: Node = root.get_node_or_null("SpawnPoints")
	if spawns != null:
		for sp: Node in spawns.get_children():
			if sp is Node2D:
				_protect_cell(protected, cols, rows, (sp as Node2D).position, 2)


func _protect_cell(protected: Array[bool], cols: int, rows: int, pos: Vector2, rad: int) -> void:
	var cx: int = int(pos.x / 16.0)
	var cy: int = int(pos.y / 16.0)
	for dy: int in range(-rad, rad + 1):
		for dx: int in range(-rad, rad + 1):
			var rr: int = cy + dy
			var cc: int = cx + dx
			if rr >= 0 and rr < rows and cc >= 0 and cc < cols:
				protected[rr * cols + cc] = true

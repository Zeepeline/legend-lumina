extends SceneTree
## Rapikan tata letak distrik kota yang berumah (kpasar, kpermukiman, kbawah, kgate) langsung pada .tscn
## yang sudah ada (editan manual tetap dipertahankan):
##   1. Paving: buang gumpalan batu terisolasi, pangkas cabang buntu pendek, haluskan tepi bergerigi.
##   2. Tiap rumah mendapat teras + jalan setapak paving 2 ubin dari pintu ke jalan terdekat di bawahnya.
##   3. Pohon/semak liar (NatTree_/NatBush_) yang menutup paving atau depan/samping rumah dibuang.
##   4. Pot bunga kecil di samping pintu rumah supaya kota terasa dihuni.
##   5. GroundEdge disegarkan untuk sel yang berubah.
## Jalankan: Godot --headless --path godot --script res://tools/refine_city_layout.gd

const CITY_IDS: Array[String] = ["kpasar", "kpermukiman", "kbawah", "kgate"]
const TILE: int = 16
const MIN_COMPONENT: int = 14
const PRUNE_PASSES: int = 6
const CLOSE_PASSES: int = 2
const DOOR_SEARCH_ROWS: int = 22
const FLOWER_TEX: Array[String] = [
	"res://assets/art/props/gpt_city_flower_p.png",
	"res://assets/art/props/gpt_city_flower_w.png",
]


func _init() -> void:
	for rid: String in CITY_IDS:
		_refine(rid)
	print_rich("[color=green]refine_city_layout: selesai.[/color]")
	quit(0)


func _refine(rid: String) -> void:
	var path: String = "res://maps/%s.tscn" % rid
	var packed: PackedScene = ResourceLoader.load(path) as PackedScene
	if packed == null:
		push_warning("refine_city_layout: gagal memuat %s" % path)
		return
	var root: Node2D = packed.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
	var terrain: TileMapLayer = root.get_node("GroundTerrain") as TileMapLayer
	var edge: TileMapLayer = root.get_node("GroundEdge") as TileMapLayer
	var deco: TileMapLayer = root.get_node_or_null("GroundDeco") as TileMapLayer
	var ysorted: Node2D = root.get_node("YSorted") as Node2D

	var used: Rect2i = terrain.get_used_rect()
	var houses: Array[Node2D] = _collect_houses(ysorted)
	var foot: Array[Rect2] = _collect_footprints(ysorted)

	# --- 1. Bersihkan paving ---
	var cob: Dictionary = {}
	for c: Vector2i in terrain.get_used_cells():
		if _is_cobble(terrain.get_cell_atlas_coords(c)):
			cob[c] = true
	var before: Dictionary = cob.duplicate()

	_drop_small_components(cob)
	for i: int in PRUNE_PASSES:
		_prune_tips(cob, used)
	for i: int in CLOSE_PASSES:
		_close_notches(cob, used, foot)
	_drop_small_components(cob)

	# --- 2. Teras & jalan setapak dari pintu rumah ---
	var paths_added: int = 0
	for h: Node2D in houses:
		if _carve_door_path(cob, used, foot, h):
			paths_added += 1

	# --- Tulis ulang GroundTerrain untuk sel yang berubah ---
	var changed: Array[Vector2i] = []
	for c: Vector2i in terrain.get_used_cells():
		var was: bool = before.has(c)
		var now: bool = cob.has(c)
		if was == now:
			continue
		var v: int = _hash(c) % 4
		if now:
			terrain.set_cell(c, 0, Vector2i(v, 1))
		else:
			var g: int = 3 if (_hash(c) % 8 == 0) else (_hash(c) % 3)
			terrain.set_cell(c, 0, Vector2i(g, 0))
		if deco != null:
			deco.erase_cell(c)
		changed.append(c)

	# --- 3. Buang pohon/semak liar yang menutupi paving / rumah ---
	var removed: int = 0
	for n: Node in ysorted.get_children():
		var nm: String = String(n.name)
		if not (nm.begins_with("NatTree_") or nm.begins_with("NatBush_")):
			continue
		var p: Vector2 = (n as Node2D).position
		if _near_cobble(cob, p) or _crowds_house(houses, p):
			ysorted.remove_child(n)
			n.free()
			removed += 1

	# --- 4. Pot bunga di samping pintu ---
	var pots: int = 0
	for h: Node2D in houses:
		var side: float = -1.0 if (_hash(Vector2i(int(h.position.x), int(h.position.y))) % 2 == 0) else 1.0
		var pp: Vector2 = h.position + Vector2(side * 30.0, 6.0)
		var nm2: String = "CityPot_%s" % String(h.name)
		if ysorted.has_node(nm2) or cob.has(_cell(pp)) == false:
			continue
		var tex: String = FLOWER_TEX[pots % FLOWER_TEX.size()]
		MapBuilderHelper.add_prop(ysorted, root, nm2, tex, pp, Vector2.ZERO)
		pots += 1

	# --- 5. Segarkan GroundEdge di sekitar sel yang berubah ---
	var dirty: Dictionary = {}
	for c: Vector2i in changed:
		for oy: int in range(-1, 2):
			for ox: int in range(-1, 2):
				dirty[c + Vector2i(ox, oy)] = true
	for c: Vector2i in dirty.keys():
		_refresh_edge_cell(terrain, edge, c)

	var out: PackedScene = PackedScene.new()
	out.pack(root)
	ResourceSaver.save(out, path)
	root.free()
	print_rich("%s: %d sel paving berubah, %d jalan pintu, %d pohon/semak dibuang, %d pot bunga" % [rid, changed.size(), paths_added, removed, pots])


# ---------------------------------------------------------------- helpers

static func _is_cobble(ac: Vector2i) -> bool:
	return ac.y == 1 and ac.x < 4


static func _hash(c: Vector2i) -> int:
	return absi(c.x * 37 + c.y * 73 + c.x * c.y * 11)


static func _cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.y / TILE))


static func _collect_houses(ysorted: Node2D) -> Array[Node2D]:
	var out: Array[Node2D] = []
	for n: Node in ysorted.get_children():
		var sp: String = n.scene_file_path
		if sp.begins_with("res://maps/buildings/") and sp.find("house") >= 0:
			out.append(n as Node2D)
	return out


## Jejak dasar semua bangunan (scene di maps/buildings) — paving tidak boleh menembus bangunan.
static func _collect_footprints(ysorted: Node2D) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for n: Node in ysorted.get_children():
		if not n.scene_file_path.begins_with("res://maps/buildings/"):
			continue
		var cs: CollisionShape2D = n.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if cs == null or not (cs.shape is RectangleShape2D):
			continue
		var sz: Vector2 = (cs.shape as RectangleShape2D).size
		var ctr: Vector2 = (n as Node2D).position + cs.position
		out.append(Rect2(ctr - sz * 0.5, sz))
	return out


static func _in_footprint(foot: Array[Rect2], c: Vector2i) -> bool:
	var r: Rect2 = Rect2(Vector2(c * TILE), Vector2(TILE, TILE))
	for f: Rect2 in foot:
		if f.intersects(r):
			return true
	return false


static func _count8(cob: Dictionary, used: Rect2i, c: Vector2i) -> int:
	var n: int = 0
	for oy: int in range(-1, 2):
		for ox: int in range(-1, 2):
			if ox == 0 and oy == 0:
				continue
			var q: Vector2i = c + Vector2i(ox, oy)
			# Di luar peta dianggap paving supaya jalan menuju portal di tepi tidak terpangkas.
			if not used.has_point(q) or cob.has(q):
				n += 1
	return n


## Ujung cabang (≤3 tetangga paving dari 8) dibuang; diulang beberapa kali memangkas taji pendek.
static func _prune_tips(cob: Dictionary, used: Rect2i) -> void:
	var kill: Array[Vector2i] = []
	for c: Vector2i in cob.keys():
		if _count8(cob, used, c) <= 3:
			kill.append(c)
	for c: Vector2i in kill:
		cob.erase(c)


## Takik rumput yang dikepung paving (≥5 dari 8 tetangga) diisi paving → tepi lebih lurus.
static func _close_notches(cob: Dictionary, used: Rect2i, foot: Array[Rect2]) -> void:
	var add: Array[Vector2i] = []
	var seen: Dictionary = {}
	for c: Vector2i in cob.keys():
		for oy: int in range(-1, 2):
			for ox: int in range(-1, 2):
				var q: Vector2i = c + Vector2i(ox, oy)
				if cob.has(q) or seen.has(q) or not used.has_point(q):
					continue
				seen[q] = true
				if _count8(cob, used, q) >= 5 and not _in_footprint(foot, q):
					add.append(q)
	for q: Vector2i in add:
		cob[q] = true


static func _drop_small_components(cob: Dictionary) -> void:
	var seen: Dictionary = {}
	for start: Vector2i in cob.keys():
		if seen.has(start):
			continue
		var comp: Array[Vector2i] = [start]
		seen[start] = true
		var i: int = 0
		while i < comp.size():
			var c: Vector2i = comp[i]
			i += 1
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = c + d
				if cob.has(q) and not seen.has(q):
					seen[q] = true
					comp.append(q)
		if comp.size() < MIN_COMPONENT:
			for c: Vector2i in comp:
				cob.erase(c)


## Teras 3×1 di depan pintu + jalan 2 ubin lurus ke bawah sampai menyentuh paving.
static func _carve_door_path(cob: Dictionary, used: Rect2i, foot: Array[Rect2], h: Node2D) -> bool:
	var door: Vector2i = _cell(h.position + Vector2(0, 2))
	var cols: Array[int] = [door.x - 1, door.x]
	var hit_row: int = -1
	for dy: int in range(0, DOOR_SEARCH_ROWS + 1):
		var r: int = door.y + dy
		var touching: bool = false
		for cx: int in cols:
			var q: Vector2i = Vector2i(cx, r)
			if not used.has_point(q):
				return false
			if cob.has(q):
				touching = true
			elif _in_footprint(foot, q):
				return false
		if touching:
			hit_row = r
			break
	if hit_row < 0:
		return false
	for r: int in range(door.y, hit_row + 1):
		for cx: int in cols:
			cob[Vector2i(cx, r)] = true
	for cx: int in [door.x - 2, door.x + 1]:
		var q2: Vector2i = Vector2i(cx, door.y)
		if used.has_point(q2) and not _in_footprint(foot, q2):
			cob[q2] = true
	return true


static func _near_cobble(cob: Dictionary, p: Vector2) -> bool:
	var c: Vector2i = _cell(p)
	for d: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if cob.has(c + d):
			return true
	return false


static func _crowds_house(houses: Array[Node2D], p: Vector2) -> bool:
	for h: Node2D in houses:
		var d: Vector2 = p - h.position
		# Depan pintu
		if absf(d.x) < 56.0 and d.y > -4.0 and d.y < 60.0:
			return true
		# Menempel ke samping / menutupi badan rumah
		if absf(d.x) < 70.0 and d.y > -110.0 and d.y <= -4.0:
			return true
	return false


## Logika GroundEdge sama seperti tools/refresh_edges.gd, tetapi per sel.
static func _kind(terrain: TileMapLayer, c: Vector2i) -> int:
	if terrain.get_cell_source_id(c) < 0:
		return -1
	var ac: Vector2i = terrain.get_cell_atlas_coords(c)
	if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
		return 2
	if ac.y == 0 and ac.x >= 8 and ac.x < 12:
		return 3
	if (ac.y == 0 and ac.x >= 4 and ac.x < 8) or (ac.y == 1 and ac.x < 4):
		return 1
	if ac.y == 0 and ac.x < 4:
		return 0
	return 4


static func _refresh_edge_cell(terrain: TileMapLayer, edge: TileMapLayer, c: Vector2i) -> void:
	var k: int = _kind(terrain, c)
	if k < 0:
		return
	edge.erase_cell(c)
	var h: int = _hash(c)
	var dirs: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
	if k == 2:
		var smask: int = 0
		for i: int in 4:
			var nk: int = _kind(terrain, c + dirs[i])
			if nk >= 0 and nk != 2:
				smask |= 1 << i
		if smask > 0:
			edge.set_cell(c, 0, Vector2i(smask, 5), _alt(smask, h))
	elif k == 1 or k == 3:
		var gmask: int = 0
		for i: int in 4:
			if _kind(terrain, c + dirs[i]) == 0:
				gmask |= 1 << i
		if gmask > 0:
			edge.set_cell(c, 0, Vector2i(gmask, 4), _alt(gmask, h))
		elif k == 3:
			var dmask: int = 0
			for i: int in 4:
				if _kind(terrain, c + dirs[i]) == 1:
					dmask |= 1 << i
			if dmask > 0:
				edge.set_cell(c, 0, Vector2i(dmask, 6), _alt(dmask, h))


static func _alt(mask: int, h: int) -> int:
	if (mask == 1 or mask == 4) and h % 2 == 1:
		return TileSetAtlasSource.TRANSFORM_FLIP_H
	if (mask == 2 or mask == 8) and h % 2 == 1:
		return TileSetAtlasSource.TRANSFORM_FLIP_V
	return 0

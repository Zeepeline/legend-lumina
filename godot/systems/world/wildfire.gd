extends Node2D
## Api liar di medan terbuka: rumput terbakar lalu hangus dan tumbuh lagi, pohon terbakar
## menjatuhkan dahan, pemain yang basah tahan api. Dibuat saat slime bara pertama membutuhkannya.
## Permukiman, situs cerita, dan scene wilayah tidak pernah hangus.

enum Kind { NONE, POOL, GRASS, WATER }

const ART: String = "res://assets/art/vfx/wildfire/"
const TREE_SHADER: Shader = preload("res://systems/world/continent_tree.gdshader")
const YOUNG_TREE_TEX: Texture2D = preload("res://assets/art/nature/tree_tall_young_sheet.png")
const YOUNG_TREE_DARK_TEX: Texture2D = preload("res://assets/art/nature/tree_tall_dark_young_sheet.png")
const CELL: float = 16.0
const SMOLDER: float = 0.6
const BURN: float = 4.2
const POOL_BURN: float = 1.6
const REGROW: float = 40.0
const FADE: float = 1.5
const WET_SEC: float = 9.0
const MAX_FIRE: int = 32
const LOW_FIRE: int = 18
const FIRE_DAMAGE: int = 14
const FIRE_STEP: float = 0.5
const SAFE_SETTLEMENT: float = 160.0
const SAFE_SITE: float = 150.0
const TIME_ROLLOVER_SECONDS: float = 3600.0
const SETTLEMENTS: Array[StringName] = [&"village", &"arena", &"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah", &"desa_pertanian", &"desa_rempah", &"desa_ternak", &"desa_pesisir", &"ibu_kota"]
const CARDINAL_SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const CHUNK_CORNERS: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]
const SLASH_TURNS: Array[float] = [-1.0, -0.5, 0.0, 0.5, 1.0]
const SLASH_GAPS: Array[float] = [14.0, 28.0]
const LIMB_IGNITE_XS: Array[float] = [0.0, 16.0, -16.0]
const LIMB_IGNITE_DELAYS: Array[float] = [0.0, 0.2, 0.3]

const TREE_BURN: float = 9.0
const TREE_CHAR: float = 150.0
const TREE_YOUNG: float = 30.0
const TREE_MAX: int = 3
const DROPS: Array[float] = [2.6, 4.8, 7.0]
const LIMB_WARN: float = 0.95
const LIMB_RADIUS: float = 21.0
const LIMB_DAMAGE: int = 22
const LIMB_REST: float = 0.5
const CANOPY: float = 62.0
## [geser x, tinggi, mulai, selesai]: nyala merambat dari akar ke pucuk (untuk pohon setinggi 124 px).
const CLIMB: Array[Array] = [[0, 0, 0.0, 8.6], [-5, 14, 0.5, 7.6], [4, 28, 1.0, 7.8], [-14, 44, 1.5, 6.2], [11, 48, 1.9, 6.6], [-3, 58, 2.2, 7.2], [15, 68, 2.6, 7.2], [-13, 74, 2.9, 7.6], [4, 84, 3.2, 8.2]]

static var ref: Node2D = null


## Satu lapisan gambar lantai; isinya digambar oleh Wildfire.
class Layer extends Node2D:
	var painter: Callable

	func _draw() -> void:
		if painter.is_valid():
			painter.call(self)


## Pohon terbakar: badan ikut cahaya malam, nyalanya tidak.
class Burner extends Node2D:
	var tree: Dictionary
	var field: Node2D
	var body: Sprite2D = Sprite2D.new()
	var flames: Layer = Layer.new()


var fire: Dictionary = {} # Vector2i -> {t, life, pool}
var burnt: Dictionary = {} # Vector2i -> sisa detik
var cut: Dictionary = {}
var limbs: Array[Dictionary] = []
var trees: Dictionary = {} # Vector2i letak batang -> keadaan
var lobs: Array[Dictionary] = []
var marks: Array[Dictionary] = []
var steam: Dictionary = {} # instance id -> {host, left}: slime yang sedang padam
var wet: float = 0.0:
	set(value):
		wet = value
		if wet > 0.0 and _ready_done:
			_wake()
var engaged: float = 0.0:
	set(value):
		engaged = value
		if engaged > 0.0 and _ready_done:
			_wake()
var head: Vector2 = Vector2.ZERO # gerak pemain yang sudah dihaluskan
var stats: Dictionary = {"burn": 0, "tree": 0, "steam": 0, "hurt": 0}

var _world: Node = null
var _terrain: Node2D = null
var _sites: Array[Vector2] = []
var _kinds: Dictionary = {}
var _kind_age: float = 0.0
var _groves: Dictionary = {} # petak -> [[letak, Sprite2D], ...]
var _scorch: Layer = null
var _overlay: Layer = null
var _air: Layer = null
var _dirty: bool = true
var _pool: Array[Sprite2D] = []
var _glow: CanvasItemMaterial = null
var _char_mat: ShaderMaterial = ShaderMaterial.new()
var _tex: Dictionary = {}
var _hurt_wait: float = 0.0
var _scan: float = 0.0
var _was_swinging: bool = false
var _last_player: Vector2 = Vector2.INF
var _t: float = 0.0
var _high_quality: bool = true
var _last_gs_quality: bool = true
var _ready_done: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## Api dunia tempat `host` berada; null di luar Benua (interior, arena uji, menu).
static func find_for(host: Node) -> Node2D:
	if is_instance_valid(ref) and ref.is_inside_tree() and not ref.is_queued_for_deletion() and ref.get_parent().is_ancestor_of(host):
		return ref
	var node: Node = host.get_parent()
	while node != null:
		var world: Node = node.get_parent()
		if node.name == &"Chunks" and world != null and world.has_method(&"get_continent_terrain"):
			var field: Node2D = new()
			field.call(&"configure", world)
			node.add_child(field)
			return field
		node = world
	return null


func configure(world: Node) -> void:
	_world = world
	_terrain = world.call(&"get_continent_terrain") as Node2D
	_sites.clear()
	var geo_data: Dictionary = ContinentGeography.data()
	for group: String in ["landmarks", "activities"]:
		var group_list: Array = geo_data.get(group, []) as Array
		for item_v: Variant in group_list:
			var site: Dictionary = item_v as Dictionary
			var pos_arr: Array = site["position"] as Array
			_sites.append(Vector2(float(pos_arr[0]), float(pos_arr[1])))


func _enter_tree() -> void:
	if _ready_done:
		_connect_events()


func _ready() -> void:
	name = "Wildfire"
	ref = self
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rng.randomize()
	_glow = NightLightFx.unshaded_material()
	_char_mat.shader = TREE_SHADER
	_char_mat.set_shader_parameter(&"frames", 1.0)
	_char_mat.set_shader_parameter(&"fps", 0.0)
	for key: String in ["hangus", "tebas", "semak_gosong", "api_rumput", "api_pohon"]:
		var tex_path: String = ART + key + ".png"
		_tex[key] = ResourceLoader.load(tex_path)
	for base: String in ["tree_tall", "tree_tall_dark"]: # muat di latar supaya pohon pertama tidak menyendatkan game
		for kind: String in ["", "_v2", "_v3", "_v4", "_young"]:
			ResourceLoader.load_threaded_request(ART + "pohon_%s%s_sheet.png" % [base, kind])
	_scorch = _layer(_draw_scorch, -12, null)
	_overlay = _layer(_draw_marks, -11, _glow)
	_air = _layer(_draw_air, 7, _glow)
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_last_gs_quality = _high_quality
	_connect_events()
	_ready_done = true
	_dirty = false
	_update_sleep_state()


func _exit_tree() -> void:
	if ref == self:
		ref = null
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_visual_quality_changed)


func _connect_events() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_visual_quality_changed)


func _on_visual_quality_changed(high: bool) -> void:
	_high_quality = high
	if GameStateStore.ref != null:
		_last_gs_quality = GameStateStore.ref.visual_quality_high
	_dirty = true
	if _scorch != null:
		_scorch.queue_redraw()
	for t_key: Vector2i in trees:
		var t_entry: Dictionary = trees[t_key] as Dictionary
		var bnode: Burner = t_entry.get("node") as Burner
		if bnode != null and bnode.flames.visible:
			bnode.flames.queue_redraw()
	if not fire.is_empty():
		_wake()


func _has_active_work() -> bool:
	if not fire.is_empty() or not burnt.is_empty() or not cut.is_empty():
		return true
	if not limbs.is_empty() or not trees.is_empty() or not lobs.is_empty():
		return true
	if not marks.is_empty() or not steam.is_empty():
		return true
	if wet > 0.0 or engaged > 0.0 or _dirty:
		return true
	if _overlay != null and _overlay.has_meta(&"busy"):
		return true
	if _air != null and _air.has_meta(&"busy"):
		return true
	return false


func _wake() -> void:
	set_process(true)
	set_physics_process(true)


func _update_sleep_state() -> void:
	var active: bool = _has_active_work()
	set_process(active)
	set_physics_process(active)


func _layer(painter: Callable, depth: int, mat: Material) -> Layer:
	var layer: Layer = Layer.new()
	layer.painter = painter
	layer.z_index = depth
	layer.material = mat
	add_child(layer)
	return layer


# ---------- MEDAN ----------

static func cell_of(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL).floor())


static func center_of(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * CELL


func kind_at(point: Vector2) -> Kind:
	var cell: Vector2i = cell_of(point)
	if not _kinds.has(cell):
		var kind: Kind = _read_kind(center_of(cell))
		if kind == Kind.NONE: # bisa jadi petaknya belum dimuat, jangan diingat
			return kind
		_kinds[cell] = kind
	return _kinds[cell] as Kind


func _read_kind(point: Vector2) -> Kind:
	for rid: StringName in SETTLEMENTS:
		if WorldLayout.REGIONS.has(rid) and Rect2(WorldLayout.get_rect(rid)).grow(SAFE_SETTLEMENT).has_point(point):
			return Kind.NONE
	if WorldLayout.region_at(point) != &"":
		return Kind.POOL
	if _terrain == null:
		return Kind.NONE
	var key: Vector2i = Vector2i((point / float(ContinentTerrain.CHUNK)).floor())
	var chunks: Dictionary = _terrain.get("_chunks") as Dictionary
	var chunk: Node2D = chunks.get(key) as Node2D
	if not is_instance_valid(chunk):
		return Kind.NONE
	var ground: TileMapLayer = chunk.get_node_or_null(^"GroundTerrain") as TileMapLayer
	var tile: Vector2i = cell_of(point)
	var local: Vector2i = tile - key * (ContinentTerrain.CHUNK / ContinentTerrain.TILE)
	if ground == null or ground.get_cell_source_id(local) != 0 or (_terrain.get("_local_decks") as Dictionary).has(tile):
		return Kind.POOL
	var atlas: Vector2i = ground.get_cell_atlas_coords(local)
	if atlas.x >= 12:
		return Kind.WATER
	for site: Vector2 in _sites:
		if site.distance_squared_to(point) < SAFE_SITE * SAFE_SITE:
			return Kind.POOL
	if (atlas.y == 0 and atlas.x >= 4) or ContinentGeography.biome_at(point) == &"wetland":
		return Kind.POOL
	return Kind.GRASS


## Arah ke air terdekat dalam jangkauan; nol bila tidak ada.
func water_near(point: Vector2, reach: float) -> Vector2:
	var step_dist: float = 12.0 if reach < 40.0 else 48.0
	var gap: float = step_dist
	while gap <= reach:
		for i: int in 8:
			var offset: Vector2 = Vector2.from_angle(TAU * float(i) / 8.0) * gap
			if kind_at(point + offset) == Kind.WATER:
				return offset
		gap += step_dist
	return Vector2.ZERO


func is_raining() -> bool:
	return WeatherOverlay.ref != null and is_instance_valid(WeatherOverlay.ref) and WeatherOverlay.ref.is_raining_active()


func _high() -> bool:
	if GameStateStore.ref != null and GameStateStore.ref.visual_quality_high != _last_gs_quality:
		_last_gs_quality = GameStateStore.ref.visual_quality_high
		_high_quality = _last_gs_quality
	return _high_quality


# ---------- API RUMPUT ----------

func can_burn(cell: Vector2i) -> bool:
	if is_raining() or fire.has(cell) or burnt.has(cell) or cut.has(cell):
		return false
	var kind: Kind = kind_at(center_of(cell))
	return kind == Kind.GRASS or kind == Kind.POOL


func ignite(cell: Vector2i, delay: float = 0.0) -> bool:
	if fire.size() >= (MAX_FIRE if _high() else LOW_FIRE) or not can_burn(cell):
		return false
	var pool: bool = kind_at(center_of(cell)) == Kind.POOL
	fire[cell] = {"t": -delay, "life": SMOLDER + (POOL_BURN if pool else BURN), "pool": pool}
	stats["burn"] = int(stats["burn"]) + 1
	_dirty = true
	_wake()
	return true


func burning(point: Vector2) -> bool:
	var f: Dictionary = fire.get(cell_of(point), {}) as Dictionary
	return not f.is_empty() and float(f["t"]) >= SMOLDER


## Titik tengah semua petak yang sudah menyala.
func flames() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for cell_v: Variant in fire.keys():
		var cell: Vector2i = cell_v as Vector2i
		var f: Dictionary = fire[cell] as Dictionary
		if float(f["t"]) >= SMOLDER:
			out.append(center_of(cell))
	return out


## Slime memakan api: petaknya langsung hangus.
func eat(point: Vector2) -> bool:
	var cell: Vector2i = cell_of(point)
	if not fire.has(cell):
		return false
	_burn_out(cell)
	_wake()
	return true


func _burn_out(cell: Vector2i) -> void:
	var f: Dictionary = fire[cell] as Dictionary
	if not bool(f["pool"]):
		burnt[cell] = REGROW
	fire.erase(cell)
	_dirty = true


## Petak tegak lurus arah `dir`, melengkung seperti bulan sabit.
func fence(aim: Vector2, dir: Vector2, half: float = 4.0) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var i: float = -half
	while i <= half:
		var bow: float = absf(i) * 2.2
		var cell: Vector2i = cell_of(aim + Vector2(-dir.y, dir.x) * i * CELL - dir * bow)
		if not out.has(cell) and can_burn(cell):
			out.append(cell)
		i += 0.5
	return out


func slash(from: Vector2, facing: Vector2) -> void:
	var mutated: bool = false
	for turn: float in SLASH_TURNS:
		for gap: float in SLASH_GAPS:
			var cell: Vector2i = cell_of(from + facing.rotated(turn) * gap)
			var lit: bool = fire.has(cell) and float((fire[cell] as Dictionary)["t"]) >= SMOLDER
			if lit or burnt.has(cell) or kind_at(center_of(cell)) != Kind.GRASS:
				continue
			fire.erase(cell)
			cut[cell] = REGROW
			_dirty = true
			mutated = true
	if mutated:
		_wake()


## Bara dilempar melengkung, lalu menyalakan `cells` berurutan dari tengah.
func lob(from: Vector2, to: Vector2, cells: Array[Vector2i]) -> void:
	lobs.append({"from": from, "to": to, "cells": cells, "t": 0.0, "life": 0.35})
	_wake()


func add_mark(shape: StringName, at: Vector2, life: float, extra: Dictionary = {}) -> void:
	var mark: Dictionary = {"shape": shape, "at": at, "t": 0.0, "life": life}
	mark.merge(extra)
	marks.append(mark)
	_wake()


func drop_marks(owner_id: int) -> void:
	for idx: int in range(marks.size() - 1, -1, -1):
		if int(marks[idx].get("owner", 0)) == owner_id:
			marks.remove_at(idx)


# ---------- POHON ----------

## Pohon medan terbuka yang masih hijau dalam `radius`; kosong bila tidak ada.
func tree_near(point: Vector2, radius: float) -> Dictionary:
	var best: Dictionary = {}
	var gap: float = radius
	if _terrain == null or is_raining():
		return best
	for key: Vector2i in _chunk_keys(point, radius):
		for item_v: Variant in _grove(key):
			var item: Array = item_v as Array
			var spot: Vector2 = item[0] as Vector2
			var dist: float = spot.distance_to(point)
			var spr: Sprite2D = item[1] as Sprite2D
			if dist >= gap or not is_instance_valid(spr) or trees.has(Vector2i(spot)):
				continue
			if _char_sheet(spr) != null and kind_at(spot + Vector2(0, 8)) == Kind.GRASS:
				gap = dist
				best = {"at": spot, "sprite": spr}
	return best


func _grove(key: Vector2i) -> Array:
	if not _groves.has(key):
		var list: Array = []
		var flora: Node2D = _flora_of(_terrain.get("_chunks") as Dictionary, key)
		if flora == null:
			return list
		for child: Node in flora.get_children():
			var sprite: Sprite2D = child as Sprite2D
			if sprite != null and sprite.hframes == ContinentFlora.TREE_FRAMES:
				list.append([sprite.global_position, sprite])
		_groves[key] = list
	return _groves[key] as Array


func _chunk_keys(point: Vector2, radius: float) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for corner: Vector2 in CHUNK_CORNERS:
		var key: Vector2i = Vector2i(((point + corner * radius) / float(ContinentTerrain.CHUNK)).floor())
		if not out.has(key):
			out.append(key)
	return out


func _flora_of(chunks: Dictionary, key: Vector2i) -> Node2D:
	var chunk: Node2D = chunks.get(key) as Node2D
	return chunk.get_node_or_null(^"Flora") as Node2D if is_instance_valid(chunk) else null


func _char_sheet(sprite: Sprite2D) -> Texture2D:
	var id: String = sprite.texture.resource_path.get_file().get_basename() if sprite.texture != null else ""
	if not _tex.has(id):
		var path: String = ART + "pohon_" + id + ".png"
		if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_tex[id] = ResourceLoader.load_threaded_get(path)
		else:
			_tex[id] = ResourceLoader.load(path) if ResourceLoader.exists(path) else null
	return _tex[id] as Texture2D


func light_tree(found: Dictionary) -> bool:
	if found.is_empty() or is_raining() or trees.has(Vector2i(found["at"] as Vector2)) or not is_instance_valid(found["sprite"]):
		return false
	var burning_count: int = 0
	for t_key_v: Variant in trees.keys():
		var t_entry: Dictionary = trees[t_key_v] as Dictionary
		if (t_entry["state"] as StringName) == &"burn":
			burning_count += 1
	if burning_count >= TREE_MAX:
		return false
	var sprite: Sprite2D = found["sprite"] as Sprite2D
	var sheet: Texture2D = _char_sheet(sprite)
	if sheet == null:
		return false
	if _glow == null:
		_glow = NightLightFx.unshaded_material()
	var at_pos: Vector2 = found["at"] as Vector2
	var node: Burner = Burner.new()
	node.position = at_pos
	node.field = self
	node.body.texture = sheet
	node.body.hframes = 9
	node.body.flip_h = sprite.flip_h
	node.body.offset.y = -float(sheet.get_height()) * 0.5
	node.body.material = _char_mat
	node.add_child(node.body)
	var tall: float = float(sheet.get_height()) / 124.0
	var tree: Dictionary = {"at": at_pos, "sprite": sprite, "shadow": null, "sheet": sheet, "young": _young_sheet(sprite), "state": &"burn", "t": 0.0, "drops": 0, "node": node, "tall": tall}
	node.flames.painter = _draw_tree_fire.bind(tree)
	node.flames.material = _glow
	node.add_child(node.flames)
	add_child(node)
	trees[Vector2i(at_pos)] = tree
	_cover(tree)
	stats["tree"] = int(stats["tree"]) + 1
	_sound(&"fireball", 0.7)
	_wake()
	return true


func _young_sheet(sprite: Sprite2D) -> Texture2D:
	var id: String = sprite.texture.resource_path.get_file()
	return YOUNG_TREE_DARK_TEX if id.contains("_dark") else YOUNG_TREE_TEX


## Sembunyikan pohon asli dan bayangannya selama versi terbakar tampil.
func _cover(tree: Dictionary) -> void:
	var sprite: Sprite2D = tree["sprite"] as Sprite2D
	sprite.visible = false
	var shadows: Node = sprite.get_parent().get_node_or_null(^"TreeShadows")
	tree["shadow"] = null
	if shadows != null:
		var shadow_list: Array = shadows.get("sprites") as Array
		for sh_v: Variant in shadow_list:
			var shadow: Sprite2D = sh_v as Sprite2D
			if shadow != null and shadow.position == sprite.position:
				shadow.visible = false
				tree["shadow"] = shadow
				break


func _uncover(tree: Dictionary) -> void:
	for key: String in ["sprite", "shadow"]:
		if tree[key] != null and is_instance_valid(tree[key]):
			(tree[key] as Sprite2D).visible = true


## Petak medan dimuat ulang saat pemain kembali: tutup lagi pohon aslinya.
func _refresh_tree(tree: Dictionary) -> void:
	if tree["sprite"] != null and is_instance_valid(tree["sprite"]):
		(tree["node"] as Node2D).visible = (tree["sprite"] as Node2D).get_parent().visible
		return
	tree["sprite"] = null
	(tree["node"] as Node2D).visible = false
	var at_pos: Vector2 = tree["at"] as Vector2
	var key: Vector2i = Vector2i((at_pos / float(ContinentTerrain.CHUNK)).floor())
	var flora: Node2D = _flora_of(_terrain.get("_chunks") as Dictionary, key) if _terrain != null else null
	if flora == null:
		return
	for child: Node in flora.get_children():
		var sprite: Sprite2D = child as Sprite2D
		if sprite != null and sprite.hframes == ContinentFlora.TREE_FRAMES and sprite.global_position.distance_to(at_pos) < 1.0:
			tree["sprite"] = sprite
			_cover(tree)
			return


func _step_trees(delta: float, player: Node2D) -> void:
	var tree_keys: Array[Vector2i] = []
	tree_keys.assign(trees.keys())
	for key: Vector2i in tree_keys:
		var tree: Dictionary = trees[key] as Dictionary
		var node: Burner = tree["node"] as Burner
		var state: StringName = tree["state"] as StringName
		tree["t"] = float(tree["t"]) + delta * (4.0 if state == &"burn" and is_raining() else 1.0)
		var t: float = float(tree["t"])
		match state:
			&"burn":
				node.body.frame = mini(7, int(t / TREE_BURN * 8.0))
				var drops: int = int(tree["drops"])
				if not is_raining() and drops < DROPS.size() and t > DROPS[drops]:
					tree["drops"] = drops + 1
					_drop_limb(tree, drops, player)
				if t > TREE_BURN:
					tree["state"] = &"char"
					tree["t"] = 0.0
			&"char":
				node.body.frame = 7 if t < 5.0 else 8
				if t > TREE_CHAR:
					tree["state"] = &"young"
					tree["t"] = 0.0
					var young: Texture2D = tree["young"] as Texture2D
					node.body.texture = young
					node.body.frame = 0
					node.body.hframes = ContinentFlora.TREE_FRAMES
					node.body.offset.y = -float(young.get_height()) * 0.5
					node.body.material = (tree["sprite"] as Sprite2D).material if is_instance_valid(tree["sprite"]) else null
			&"young":
				if t > TREE_YOUNG:
					_uncover(tree)
					node.queue_free()
					trees.erase(key)
					continue
		var cur_state: StringName = tree["state"] as StringName
		var cur_t: float = float(tree["t"])
		node.flames.visible = cur_state == &"burn" or (cur_state == &"char" and cur_t < 6.0)
		if node.flames.visible:
			node.flames.queue_redraw()


func _drop_limb(tree: Dictionary, index: int, player: Node2D) -> void:
	var at: Vector2 = tree["at"] as Vector2
	var turn: float = at.x * 0.7 + float(index) * 2.1
	var spot: Vector2 = at + Vector2(cos(turn) * 34.0, sin(turn) * 24.0)
	if player != null and player.global_position.distance_to(at) < CANOPY:
		spot = player.global_position + head * 0.25
	limbs.append({"at": spot, "t": 0.0, "hit": false})


func _step_limbs(delta: float, player: Node2D) -> void:
	var max_limb_t: float = LIMB_WARN + LIMB_REST
	for idx: int in range(limbs.size() - 1, -1, -1):
		var limb: Dictionary = limbs[idx]
		var lt: float = float(limb["t"]) + delta
		limb["t"] = lt
		if not bool(limb["hit"]) and lt >= LIMB_WARN:
			limb["hit"] = true
			var at: Vector2 = limb["at"] as Vector2
			if player != null and ((player.global_position - at) * Vector2(1.0, 1.25)).length() < LIMB_RADIUS:
				_strike_player(player, at, LIMB_DAMAGE, 130.0)
			for i: int in 3:
				ignite(cell_of(at + Vector2(LIMB_IGNITE_XS[i], 0.0)), LIMB_IGNITE_DELAYS[i])
			_sound(&"tree_chop", 0.8)
		if lt >= max_limb_t:
			limbs.remove_at(idx)


# ---------- PEMAIN ----------

func _strike_player(player: Node2D, from: Vector2, dmg: int, push: float) -> void:
	var hurtbox: Hurtbox = player.get("hurtbox") as Hurtbox
	if hurtbox == null or hurtbox.is_invulnerable():
		return
	var hit: Hitbox = Hitbox.new()
	hit.source = self
	hit.damage = dmg
	hit.knockback = push
	hit.position = from
	hurtbox.hurt.emit(hit)
	hit.free()


## Api melukai tanpa menghentikan langkah, supaya pemain selalu bisa keluar.
func _scorch_player(player: Node2D) -> void:
	if wet > 0.0:
		wet = maxf(0.0, wet - 3.0)
		stats["steam"] = int(stats["steam"]) + 1
		return
	var pl: Player = player as Player
	var gs: GameStateStore = GameStateStore.ref
	if pl == null or gs == null or gs.hp <= 0:
		return
	stats["hurt"] = int(stats["hurt"]) + 1
	var dmg: int = CombatMath.compute_enemy_damage(FIRE_DAMAGE, gs.total_defense(), gs.relaxed_mode, _rng)
	gs.damage_player(dmg)
	DamageNumber.spawn_styled(pl.get_parent(), pl.global_position, "-%d" % dmg, &"player_hit")
	pl.trigger_hurt_flash(0.13)
	_sound(&"hit", 1.2)
	if gs.hp <= 0:
		pl.state_machine.transition_to(&"Dead")


func _step_player(delta: float, player: Node2D) -> void:
	if player == null:
		return
	var at: Vector2 = player.global_position
	var pl: Player = player as Player
	var state: StateMachine = pl.state_machine if pl != null else null
	if _last_player.is_finite() and delta > 0.0 and (state == null or not state.is_in(&"Hurt")):
		var pace: Vector2 = (at - _last_player) / delta
		if pace.length() > 600.0: # pindah wilayah, bukan berjalan
			pace = Vector2.ZERO
		head = head.lerp(pace, minf(1.0, delta * 5.0))
	_last_player = at
	if pl != null and pl.is_swimming():
		wet = WET_SEC
	elif is_raining():
		wet = maxf(wet, 1.0)
	else:
		wet = maxf(0.0, wet - delta)
	_hurt_wait = maxf(0.0, _hurt_wait - delta)
	if _hurt_wait <= 0.0 and burning(at) and (state == null or not (state.is_in(&"Roll") or state.is_in(&"Dead") or state.is_in(&"Locked"))):
		_hurt_wait = FIRE_STEP
		_scorch_player(player)
	if pl != null and pl.melee_hitbox != null:
		var swinging: bool = pl.melee_hitbox.monitorable
		if swinging and not _was_swinging and engaged > 0.0:
			slash(at, pl.facing.normalized())
		_was_swinging = swinging


# ---------- LANGKAH ----------

func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return


func _physics_process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var tree_ref: SceneTree = get_tree()
	var player: Node2D = tree_ref.get_first_node_in_group(&"player") as Node2D if tree_ref != null else null
	step(delta, player)


func _step_regrow_table(table: Dictionary, delta: float) -> void:
	if table.is_empty():
		return
	var cells: Array[Vector2i] = []
	cells.assign(table.keys())
	for cell: Vector2i in cells:
		var left: float = float(table[cell])
		var next_left: float = left - delta
		table[cell] = next_left
		if _stage(left) != _stage(next_left):
			_dirty = true
		if next_left <= 0.0:
			table.erase(cell)
			_dirty = true


func step(delta: float, player: Node2D) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_t = fmod(_t + delta, TIME_ROLLOVER_SECONDS)
	engaged = maxf(0.0, engaged - delta)
	_kind_age += delta
	if _kind_age > 3.0:
		_kind_age = 0.0
		_groves.clear() # petak medan datang dan pergi; daftar pohonnya dibaca ulang berkala
		if _kinds.size() > 6000:
			_kinds.clear()
	_step_player(delta, player)
	var speed: float = delta * (4.0 if is_raining() else 1.0)
	if not fire.is_empty():
		var fire_cells: Array[Vector2i] = []
		fire_cells.assign(fire.keys())
		for cell: Vector2i in fire_cells:
			var f: Dictionary = fire[cell] as Dictionary
			var before: float = float(f["t"])
			var after_t: float = before + speed
			f["t"] = after_t
			if before < SMOLDER and after_t >= SMOLDER:
				_dirty = true
			if after_t > float(f["life"]):
				_burn_out(cell)
	_step_regrow_table(burnt, delta)
	_step_regrow_table(cut, delta)
	_step_trees(delta, player)
	_step_limbs(delta, player)
	for lob_idx: int in range(lobs.size() - 1, -1, -1):
		var lobbed: Dictionary = lobs[lob_idx]
		var lob_t: float = float(lobbed["t"]) + delta
		lobbed["t"] = lob_t
		if lob_t >= float(lobbed["life"]):
			var cells: Array[Vector2i] = lobbed["cells"] as Array[Vector2i]
			var to_pos: Vector2 = lobbed["to"] as Vector2
			for cell: Vector2i in cells:
				ignite(cell, center_of(cell).distance_to(to_pos) / CELL * 0.09)
			lobs.remove_at(lob_idx)
	if not steam.is_empty():
		var steam_ids: Array = steam.keys()
		for id_v: Variant in steam_ids:
			var id: int = int(id_v)
			var entry: Dictionary = steam[id] as Dictionary
			var rem: float = float(entry["left"]) - delta
			entry["left"] = rem
			if rem <= 0.0 or not is_instance_valid(entry["host"]):
				steam.erase(id)
	for mark_idx: int in range(marks.size() - 1, -1, -1):
		var mark: Dictionary = marks[mark_idx]
		var mt: float = float(mark["t"]) + delta
		mark["t"] = mt
		if mt >= float(mark["life"]):
			marks.remove_at(mark_idx)
	_scan -= delta
	if _scan <= 0.0:
		_scan = 0.25
		for key_v: Variant in trees.keys():
			_refresh_tree(trees[key_v] as Dictionary)
		_heat_trees(player)
	_paint(player)
	_update_sleep_state()


## Rumput yang menyala di kaki pohon membakar batangnya.
func _heat_trees(player: Node2D) -> void:
	if fire.is_empty() or player == null or engaged <= 0.0:
		return
	var found: Dictionary = tree_near(player.global_position, 150.0)
	if found.is_empty():
		return
	var tree_pos: Vector2 = found["at"] as Vector2
	var near_flame: bool = false
	for cell_v: Variant in fire.keys():
		var cell: Vector2i = cell_v as Vector2i
		var f: Dictionary = fire[cell] as Dictionary
		if float(f["t"]) >= SMOLDER and center_of(cell).distance_squared_to(tree_pos) < 22.0 * 22.0:
			near_flame = true
			break
	if near_flame and _rng.randf() < 0.3: # kira-kira 0,8 detik bersentuhan
		light_tree(found)


func _sound(id: StringName, pitch: float) -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(id, &"SFX", -9.0, pitch)


# ---------- GAMBAR ----------

static func _hash(cell: Vector2i) -> int:
	var h: int = (cell.x * 374761393 + cell.y * 668265263) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
	return h ^ (h >> 16)


## 0 bara, 1 abu, 2 tunas baru, 3-6 memudar.
static func _stage(left: float) -> int:
	if left < FADE:
		return 3 + int((FADE - left) / FADE * 4.0)
	return 0 if left > REGROW - 7.0 else 1 if left > 12.0 else 2


func _paint(player: Node2D) -> void:
	if _scorch == null or _overlay == null or _air == null:
		return
	if _dirty:
		_dirty = false
		_scorch.queue_redraw()
	if not marks.is_empty() or not limbs.is_empty() or _overlay.has_meta(&"busy"):
		_overlay.queue_redraw()
	if marks.is_empty() and limbs.is_empty():
		_overlay.remove_meta(&"busy")
	else:
		_overlay.set_meta(&"busy", true)
	var airy: bool = not lobs.is_empty() or not limbs.is_empty() or not fire.is_empty() or not steam.is_empty() or (wet > 0.0 and engaged > 0.0)
	if airy or _air.has_meta(&"busy"):
		_air.queue_redraw()
	if airy:
		_air.set_meta(&"busy", true)
	else:
		_air.remove_meta(&"busy")
	_air.set_meta(&"player", player.global_position if player != null else Vector2.INF)
	var used: int = 0
	var sprites_per_cell: int = 2 if _high() else 1
	for cell_v: Variant in fire.keys():
		var cell: Vector2i = cell_v as Vector2i
		var f: Dictionary = fire[cell] as Dictionary
		var t: float = float(f["t"])
		if t < SMOLDER:
			continue
		var q: int = _hash(cell)
		var small: bool = t - SMOLDER < 0.3 or float(f["life"]) - t < 0.9
		for i: int in sprites_per_cell:
			var s: Sprite2D = _flame(used)
			used += 1
			s.position = Vector2(cell) * CELL + Vector2(4 + i * 6 + q % 3, 9 + i * 7)
			s.frame_coords = Vector2i(int(_t * 11.0 + float(q % 7 + i * 3)) % 8, 2 if small else (q + i) % 2)
			s.visible = true
	for i: int in range(used, _pool.size()):
		_pool[i].visible = false


func _flame(index: int) -> Sprite2D:
	if _glow == null:
		_glow = NightLightFx.unshaded_material()
	while _pool.size() <= index:
		var s: Sprite2D = Sprite2D.new()
		s.texture = _tex["api_rumput"] as Texture2D
		s.hframes = 8
		s.vframes = 3
		s.offset = Vector2(0.0, -12.0)
		s.material = _glow
		add_child(s)
		_pool.append(s)
	return _pool[index]


func _is_black(cell: Vector2i) -> bool:
	return burnt.has(cell) or (fire.has(cell) and not bool((fire[cell] as Dictionary)["pool"]) and float((fire[cell] as Dictionary)["t"]) >= SMOLDER)


func _mask(cell: Vector2i, same: Callable) -> int:
	var mask: int = 0
	for i: int in 4:
		if bool(same.call(cell + CARDINAL_SIDES[i])):
			mask |= 1 << i
	return mask


func _tile(layer: Node2D, sheet: String, column: int, row: int, cell: Vector2i, alpha: float = 1.0) -> void:
	layer.draw_texture_rect_region(_tex[sheet] as Texture2D, Rect2(Vector2(cell) * CELL, Vector2(16, 16)), Rect2(column * 16, row * 16, 16, 16), Color(1, 1, 1, alpha))


func _draw_scorch(layer: Node2D) -> void:
	var high: bool = _high()
	var speck: Dictionary = {}
	var black: Array[Vector2i] = []
	black.assign(burnt.keys())
	for cell_v: Variant in fire.keys():
		var cell: Vector2i = cell_v as Vector2i
		if _is_black(cell):
			black.append(cell)
	for cell: Vector2i in black:
		var q: int = _hash(cell)
		var left: float = float(burnt.get(cell, REGROW))
		var stage: int = _stage(left)
		_tile(layer, "hangus", _mask(cell, _is_black), mini(stage, 2) * 3 + q % 3, cell, 1.0 if stage < 3 else 1.0 - float(stage - 2) * 0.22)
		if q % 5 == 0 and left > 12.0:
			layer.draw_texture(_tex["semak_gosong"] as Texture2D, Vector2(cell) * CELL + Vector2(-6, -1))
		if high:
			for side: Vector2i in CARDINAL_SIDES:
				speck[cell + side] = true
	if high:
		for cell_v: Variant in speck.keys():
			var cell: Vector2i = cell_v as Vector2i
			if _hash(cell) % 3 != 0 and not _is_black(cell) and kind_at(center_of(cell)) == Kind.GRASS:
				_tile(layer, "hangus", _hash(cell) % 16, 9, cell)
	for cut_v: Variant in cut.keys():
		var cell: Vector2i = cut_v as Vector2i
		_tile(layer, "tebas", _mask(cell, func(c: Vector2i) -> bool: return cut.has(c)), _hash(cell) % 3, cell)


func _ellipse(layer: Node2D, at: Vector2, radius: Vector2, color: Color, filled: bool) -> void:
	# Elips dari baris piksel supaya tetap keras tanpa anti-alias.
	var y: float = -floorf(radius.y)
	while y <= radius.y:
		var half: float = floorf(radius.x * sqrt(maxf(0.0, 1.0 - (y * y) / (radius.y * radius.y))))
		var left: Vector2 = (at + Vector2(-half, y)).round()
		if filled:
			layer.draw_rect(Rect2(left, Vector2(half * 2.0, 1.0)), color)
		else:
			layer.draw_rect(Rect2(left, Vector2(2.0, 1.0)), color)
			layer.draw_rect(Rect2(left + Vector2(half * 2.0 - 2.0, 0.0), Vector2(2.0, 1.0)), color)
		y += 1.0


func _draw_marks(layer: Node2D) -> void:
	for mark: Dictionary in marks:
		var k: float = clampf(float(mark["t"]) / float(mark["life"]), 0.0, 1.0)
		if (mark["shape"] as StringName) == &"cells":
			var cell_list: Array = mark["cells"] as Array
			for cell_v: Variant in cell_list:
				var cell: Vector2i = cell_v as Vector2i
				layer.draw_rect(Rect2(Vector2(cell) * CELL + Vector2(1, 1), Vector2(14, 14)), Color(1.0, 0.46, 0.13, 0.16 + 0.30 * k))
		else:
			_warn(layer, mark["at"] as Vector2, Vector2(1.0, 0.86) * float(mark["radius"]), k)
	for limb: Dictionary in limbs:
		if not bool(limb["hit"]):
			_warn(layer, limb["at"] as Vector2, Vector2(1.0, 0.8) * LIMB_RADIUS, clampf(float(limb["t"]) / LIMB_WARN, 0.0, 1.0))


func _warn(layer: Node2D, at: Vector2, radius: Vector2, k: float) -> void:
	_ellipse(layer, at, radius, Color(0.89, 0.28, 0.18, 0.25 + 0.3 * k), true)
	_ellipse(layer, at, radius, Color(1.0, 0.46, 0.20, 0.9), false)
	_ellipse(layer, at, radius * maxf(k, 0.1), Color(0.48, 0.11, 0.04, 0.9), false)


func _draw_air(layer: Node2D) -> void:
	var high: bool = _high()
	if high:
		for cell_v: Variant in fire.keys(): # asap tipis sebelum menyala
			var cell: Vector2i = cell_v as Vector2i
			var t: float = float((fire[cell] as Dictionary)["t"])
			if t > 0.0 and t < SMOLDER:
				var q: int = _hash(cell)
				var rise: float = fmod(_t * 1.4 + float(q % 10) / 10.0, 1.0)
				layer.draw_rect(Rect2((Vector2(cell) * CELL + Vector2(6 + q % 4, 8.0 - rise * 14.0)).round(), Vector2(3, 3)), Color(0.35, 0.31, 0.30, 1.0 - rise))
	for lobbed: Dictionary in lobs:
		var u: float = clampf(float(lobbed["t"]) / float(lobbed["life"]), 0.0, 1.0)
		var at: Vector2 = (lobbed["from"] as Vector2).lerp(lobbed["to"] as Vector2, u) - Vector2(0.0, sin(u * PI) * 46.0)
		layer.draw_texture_rect_region(Projectile.EMBER_SLIME_ATLAS, Rect2((at - Vector2(17, 17)).round(), Vector2(34, 34)), Rect2(float(int(_t * 12.0) % 4) * 24.0, 216.0, 24.0, 24.0))
	for limb: Dictionary in limbs:
		var k: float = clampf(float(limb["t"]) / LIMB_WARN, 0.0, 1.0)
		if k < 0.6:
			continue
		var up: float = 0.0 if bool(limb["hit"]) else (1.0 - (k - 0.6) / 0.4) * 96.0
		var base: Vector2 = ((limb["at"] as Vector2) - Vector2(0.0, up)).round()
		layer.draw_rect(Rect2(base + Vector2(-11, -3), Vector2(22, 4)), Color("#2c1f26"))
		layer.draw_rect(Rect2(base + Vector2(-10, -2), Vector2(20, 2)), Color("#5f4a46"))
		layer.draw_rect(Rect2(base + Vector2(3, -7), Vector2(2, 5)), Color("#2c1f26"))
		_lick(layer, base + Vector2(-4, -1), 1, 1)
		if high:
			_lick(layer, base + Vector2(5, -1), 2, 3)
	var puff_n: int = 3 if high else 1
	for item_v: Variant in steam.values():
		var item: Dictionary = item_v as Dictionary
		if not is_instance_valid(item["host"]):
			continue
		for i: int in puff_n:
			var up: float = fmod(_t * 0.9 + float(i) / 3.0, 1.0)
			var at: Vector2 = (item["host"] as Node2D).global_position + Vector2(-7 + i * 6, -18.0 - up * 16.0)
			layer.draw_rect(Rect2(at.round(), Vector2(3, 3)), Color(0.92, 0.94, 0.96, 1.0 - up))
	var player_pos: Vector2 = layer.get_meta(&"player", Vector2.INF) as Vector2
	if wet > 0.0 and engaged > 0.0 and player_pos.is_finite():
		var drop_n: int = 3 if high else 1
		for i: int in drop_n:
			var fall: float = fmod(_t * 1.6 + float(i) / 3.0, 1.0)
			layer.draw_rect(Rect2((player_pos + Vector2(-8 + i * 7, -26.0 + fall * 24.0)).round(), Vector2(1, 3)), Color(0.18, 0.56, 0.82))


func _lick(layer: Node2D, at: Vector2, row: int, seed_value: int) -> void:
	var frame: int = int(_t * 11.0 + float(seed_value * 3)) % 8
	layer.draw_texture_rect_region(_tex["api_rumput"] as Texture2D, Rect2((at - Vector2(8, 24)).round(), Vector2(16, 24)), Rect2(frame * 16, row * 24, 16, 24))


func _draw_tree_fire(layer: Node2D, tree: Dictionary) -> void:
	var high: bool = _high()
	var t: float = float(tree["t"])
	var tall: float = float(tree["tall"])
	var top: float = 92.0 * tall
	var smoke_count: int = 5 if high else 2
	for n: int in smoke_count:
		var u: float = fmod(_t * 0.35 + float(n) / float(smoke_count), 1.0)
		var size: float = 3.0 + floorf(u * 4.0)
		layer.draw_rect(Rect2(Vector2(-8.0 + float(n * 7 % 17) + sin(u * 5.0 + float(n)) * 5.0, -top - u * 46.0).round(), Vector2(size, size)), Color(0.36, 0.31, 0.32, 0.6 * (1.0 - u)))
	if (tree["state"] as StringName) != &"burn":
		return
	for n: int in CLIMB.size():
		if not high and (n % 2 == 1):
			continue
		var spot: Array = CLIMB[n]
		if t < float(spot[2]) or t > float(spot[3]):
			continue
		var at: Vector2 = Vector2(float(spot[0]), -1.0 - float(spot[1])) * tall
		if t < float(spot[2]) + 0.35 or t > float(spot[3]) - 0.6:
			_lick(layer, at, 2, n)
			continue
		var frame: int = int(_t * 10.0 + float(n * 3)) % 8
		layer.draw_texture_rect_region(_tex["api_pohon"] as Texture2D, Rect2((at - Vector2(12, 32)).round(), Vector2(24, 32)), Rect2(frame * 24, (n & 1) * 32, 24, 32))
	var ember_count: int = 7 if high else 2
	for n: int in ember_count:
		var u: float = fmod(_t * 0.55 + float(n) / float(ember_count), 1.0)
		layer.draw_rect(Rect2(Vector2(-20.0 + float(n * 17 % 40) + sin(_t * 3.0 + float(n)) * 3.0, (-88.0 + u * 88.0) * tall).round(), Vector2(2 if (n & 1) != 0 else 1, 1)), Color("#ff8c22") if u < 0.6 else Color("#8e2a1c"))

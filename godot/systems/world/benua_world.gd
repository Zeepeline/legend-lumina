class_name BenuaWorld
extends Node2D
## Pengelola dunia terbuka Benua Lumina: menjahit 14 wilayah luar ruangan dengan chunk streaming & y-sort lintas wilayah.

const PLAYER_SCENE_PATH: String = "res://systems/player/player.tscn"
const NPC_SCENE_PATH: String = "res://systems/npc/npc.tscn"
const SPROUT_TREE_SCENE: PackedScene = preload("res://systems/world/sprout_tree.tscn")
const PROP_SWAY_SHADER: Shader = preload("res://systems/world/prop_sway.gdshader")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")
const NOTICE_BOARD_TEX: Texture2D = preload("res://assets/art/props/gpt_city_board.png")
const SIGNPOST_TEX: Texture2D = preload("res://assets/art/props/prop_signpost.png")
const OUTDOOR_CAMERA_ZOOM: float = 0.75
const STREAM_LOAD_DIST: float = 620.0
const STREAM_UNLOAD_DIST: float = 920.0
const STREAM_CHECK_INTERVAL: float = 0.25
## Regions inside this distance are read from disk on a background thread ahead of time,
## so crossing STREAM_LOAD_DIST only instantiates (no 75-280 ms disk read on the main thread).
const STREAM_PRELOAD_DIST: float = 1100.0
## Below this distance a region still loading in the background is finished synchronously.
const STREAM_FORCE_SYNC_DIST: float = 240.0

static var _shimmer_pond_mat: ShaderMaterial = null
static var _shimmer_lab_mat: ShaderMaterial = null
static var _laundry_mat_pool: Array[ShaderMaterial] = []
static var _banner_mat_pool: Array[ShaderMaterial] = []
const CARAVAN_SPAWN_DIST: float = 680.0
const CARAVAN_DESPAWN_DIST: float = 850.0
const CARAVAN_SPEED: float = 34.0
const CARAVAN_ROUTE: Array[Vector2] = [
	Vector2(3512.0, 3385.0),
	Vector2(3000.0, 3556.0),
	Vector2(2412.0, 3556.0),
	Vector2(2412.0, 3070.0),
	Vector2(2412.0, 2000.0),
	Vector2(2412.0, 1056.0),
	Vector2(2412.0, 880.0),
]


class WildFillerLayer extends Node2D:
	func _draw() -> void:
		# Luar wilayah (daerah yang belum ada petanya): warna hitam pekat.
		var bounds: Rect2i = WorldLayout.continent_bounds().grow(900)
		draw_rect(Rect2(bounds), Color(0.0, 0.0, 0.0, 1.0), true)


var _wild_filler: WildFillerLayer = null
var _chunks_root: Node2D = null
var _loaded_chunks: Dictionary = {}
var _active_region: StringName = &""
var _player: Node2D = null
var _stream_timer: float = 0.0
var _preload_paths: Dictionary = {}
var _initialized: bool = false
var _caravan_pos: Vector2 = CARAVAN_ROUTE[0]
var _caravan_dir: Vector2 = Vector2.LEFT
var _caravan_idx: int = 1
var _caravan_step: int = 1
var _caravan_wait: float = 0.0
var _caravan_node: HorseCart = null
var _caravan_last_dir: Vector2 = Vector2.ZERO
var _caravan_was_walking: bool = false
var _caravan_greet_cd: float = 0.0
var _caravan_greet_timer: float = 0.0
var _caravan_greet_label: Label = null
var _caravan_bubble: NpcChatBubble = null
var _cached_title_screen: Control = null
var _npc_sim: NpcWorldSim = null
var _commuter_nodes: Dictionary = {}


func _ready() -> void:
	name = "BenuaWorld"
	y_sort_enabled = true
	set_meta("is_indoor", false)
	set_meta("is_dark_cave", false)
	var init_zoom: float = GameStateStore.ref.get_outdoor_camera_zoom() if GameStateStore.ref != null else OUTDOOR_CAMERA_ZOOM
	set_meta("camera_zoom", init_zoom)
	_ensure_structure()
	if EventsBus.ref != null and not EventsBus.ref.camera_zoom_changed.is_connected(_on_camera_zoom_changed):
		EventsBus.ref.camera_zoom_changed.connect(_on_camera_zoom_changed)


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.camera_zoom_changed.is_connected(_on_camera_zoom_changed):
		EventsBus.ref.camera_zoom_changed.disconnect(_on_camera_zoom_changed)
	_drain_preloads()


func _drain_preloads() -> void:
	for pk: Variant in _preload_paths.keys().duplicate():
		var p_path: String = str(_preload_paths[pk])
		if not p_path.is_empty():
			var p_st: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(p_path)
			if p_st == ResourceLoader.THREAD_LOAD_IN_PROGRESS or p_st == ResourceLoader.THREAD_LOAD_LOADED:
				ResourceLoader.load_threaded_get(p_path)
		_preload_paths.erase(pk)
	_preload_paths.clear()


func _ensure_structure() -> void:
	if _initialized:
		return
	_initialized = true
	_wild_filler = WildFillerLayer.new()
	_wild_filler.name = "WildFiller"
	_wild_filler.z_index = -18
	add_child(_wild_filler)
	_chunks_root = Node2D.new()
	_chunks_root.name = "Chunks"
	_chunks_root.y_sort_enabled = true
	add_child(_chunks_root)
	_npc_sim = NpcWorldSim.new()
	if GameStateStore.ref != null:
		_npc_sim._init_commuters(GameStateStore.ref.world_hour, GameStateStore.ref.day_of_week())
	NpcWorldSim.active = _npc_sim


func start_at(region_id: StringName, spawn_id: StringName = &"default") -> Node2D:
	_ensure_structure()
	var rid: StringName = region_id if WorldLayout.is_benua_id(region_id) else &"village"
	_active_region = rid
	_load_region(rid)
	var chunk: Node2D = _loaded_chunks.get(rid, null)
	if chunk == null:
		return null

	var local_pos: Vector2 = _find_local_spawn(chunk, rid, spawn_id)
	var region_rect: Rect2i = WorldLayout.get_rect(rid)
	var world_pos: Vector2 = Vector2(region_rect.position) + local_pos
	update_streaming_at(world_pos)

	var player_ps: PackedScene = ResourceLoader.load(PLAYER_SCENE_PATH) as PackedScene
	_player = player_ps.instantiate() as Node2D
	_player.position = world_pos
	_chunks_root.add_child(_player)
	if _player.has_method("reset_physics_interpolation"):
		_player.call("reset_physics_interpolation")
	_apply_continent_camera()
	return _player


func teleport_player_to(region_id: StringName, spawn_id: StringName = &"default") -> void:
	_ensure_structure()
	var rid: StringName = region_id if WorldLayout.is_benua_id(region_id) else &"village"
	_active_region = rid
	_load_region(rid)
	var chunk: Node2D = _loaded_chunks.get(rid, null)
	if chunk == null or _player == null or not is_instance_valid(_player):
		return

	var local_pos: Vector2 = _find_local_spawn(chunk, rid, spawn_id)
	var region_rect: Rect2i = WorldLayout.get_rect(rid)
	var world_pos: Vector2 = Vector2(region_rect.position) + local_pos
	update_streaming_at(world_pos)

	if _player.get_parent() != _chunks_root:
		_player.reparent(_chunks_root, false)
	_player.position = world_pos
	if _player.has_method("reset_physics_interpolation"):
		_player.call("reset_physics_interpolation")
	for c_key: Variant in _loaded_chunks.keys():
		var c_rid: StringName = c_key as StringName
		var c_node: Node2D = _loaded_chunks[c_key] as Node2D
		if c_node != null and is_instance_valid(c_node):
			WorldSecretsSpawner.attach_to_region(c_node, c_rid)
	_apply_continent_camera()


func get_player() -> Node2D:
	return _player


func get_active_region() -> StringName:
	return _active_region


func get_loaded_region_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for k: Variant in _loaded_chunks.keys():
		ids.append(k as StringName)
	return ids


func update_streaming_at(world_pos: Vector2, max_loads: int = -1) -> void:
	_ensure_structure()
	var pending: Array[Array] = []
	var streaming: bool = max_loads > 0
	for k: Variant in WorldLayout.REGIONS.keys():
		var rid: StringName = k
		var r: Rect2i = WorldLayout.REGIONS[rid]["rect"]
		var d: float = WorldLayout.distance_to_rect(world_pos, r)
		if d <= STREAM_LOAD_DIST:
			if not _loaded_chunks.has(rid):
				# While walking, wait for the background read unless the player is already close.
				if not streaming or d <= STREAM_FORCE_SYNC_DIST or _preload_ready(rid):
					pending.append([d, rid])
				else:
					_request_preload(rid)
		elif d > STREAM_UNLOAD_DIST and rid != _active_region:
			_unload_region(rid)
		if streaming and not _loaded_chunks.has(rid):
			if d <= STREAM_PRELOAD_DIST:
				_request_preload(rid)
			else:
				_drop_preload(rid)
	if pending.is_empty():
		return
	if max_loads > 0 and pending.size() > max_loads:
		pending.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var loaded_now: int = 0
	for item: Array in pending:
		_load_region(item[1] as StringName)
		loaded_now += 1
		if max_loads > 0 and loaded_now >= max_loads:
			break


func cleanup() -> void:
	if EventsBus.ref != null and EventsBus.ref.camera_zoom_changed.is_connected(_on_camera_zoom_changed):
		EventsBus.ref.camera_zoom_changed.disconnect(_on_camera_zoom_changed)
	for k: Variant in _loaded_chunks.keys().duplicate():
		_unload_region(k as StringName)
	_loaded_chunks.clear()
	_drain_preloads()
	for cid: Variant in _commuter_nodes.keys().duplicate():
		var cnode: NpcActor = _commuter_nodes[cid] as NpcActor
		if cnode != null and is_instance_valid(cnode):
			cnode.queue_free()
	_commuter_nodes.clear()
	if NpcWorldSim.active == _npc_sim:
		NpcWorldSim.active = null
	_active_region = &""
	PixelKitRig.clear_unused_cache({})


func get_npc_world_sim() -> NpcWorldSim:
	return _npc_sim


func get_active_commuters() -> Dictionary:
	return _commuter_nodes


func _physics_process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		return
	var world_pos: Vector2 = _player.global_position
	var new_rid: StringName = WorldLayout.region_at(world_pos)
	if new_rid != &"" and new_rid != _active_region:
		_on_region_crossed(new_rid)

	_stream_timer += delta
	if _stream_timer >= STREAM_CHECK_INTERVAL:
		_stream_timer = 0.0
		update_streaming_at(world_pos, 1)
	_update_caravan(delta, world_pos)
	_update_npc_world_sim(delta, world_pos)


func get_caravan_position() -> Vector2:
	return _caravan_pos


func get_caravan_greeting() -> String:
	if _caravan_step >= 0:
		return "Permisi, karavan menuju kota!"
	return "Permisi, karavan kembali ke desa!"


func _is_title_screen_open() -> bool:
	if _cached_title_screen == null or not is_instance_valid(_cached_title_screen):
		if is_inside_tree() and get_tree() != null:
			_cached_title_screen = get_tree().root.find_child("TitleScreen", true, false) as Control
	return _cached_title_screen != null and _cached_title_screen.visible


func _show_caravan_greeting(txt: String) -> void:
	if DisplayServer.get_name() == "headless" or _caravan_node == null:
		return
	if _is_title_screen_open():
		if _caravan_bubble != null and is_instance_valid(_caravan_bubble):
			_caravan_bubble.hide_bubble()
		return
	if _caravan_bubble == null or not is_instance_valid(_caravan_bubble):
		_caravan_bubble = NpcChatBubble.new()
		_caravan_bubble.position = Vector2(0.0, -56.0)
		_caravan_node.add_child(_caravan_bubble)
	_caravan_bubble.show_message(txt, &"wave", 2.5)
	_caravan_greet_timer = 2.5


func _update_caravan(delta: float, player_pos: Vector2) -> void:
	if _caravan_greet_cd > 0.0:
		_caravan_greet_cd = maxf(0.0, _caravan_greet_cd - delta)
	if _caravan_greet_timer > 0.0:
		_caravan_greet_timer -= delta
		if (_caravan_greet_timer <= 0.0 or _is_title_screen_open()) and _caravan_bubble != null and is_instance_valid(_caravan_bubble):
			_caravan_bubble.hide_bubble()
	var walking: bool = false
	var dist: float = _caravan_pos.distance_to(player_pos)
	if dist <= 52.0:
		walking = false
	elif _caravan_wait > 0.0:
		_caravan_wait -= delta
	else:
		var target: Vector2 = CARAVAN_ROUTE[_caravan_idx]
		var diff: Vector2 = target - _caravan_pos
		if diff.length() <= 4.0:
			_caravan_pos = target
			var next_idx: int = _caravan_idx + _caravan_step
			if next_idx >= CARAVAN_ROUTE.size() or next_idx < 0:
				_caravan_step = -_caravan_step
				_caravan_idx += _caravan_step
				_caravan_wait = 4.0
			else:
				_caravan_idx = next_idx
		else:
			_caravan_dir = diff.normalized()
			_caravan_pos += _caravan_dir * CARAVAN_SPEED * delta
			walking = true

	dist = _caravan_pos.distance_to(player_pos)
	if _caravan_node == null and dist <= CARAVAN_SPAWN_DIST and _chunks_root != null:
		_caravan_node = HorseCart.new()
		_caravan_node.name = "ContinentCaravan"
		_caravan_node.cart = "cart_covered"
		_caravan_node.driver = "courier"
		_caravan_node.initial_dir = _caravan_dir
		_caravan_node.initial_pose = "walk" if walking else "idle"
		_caravan_node.position = _caravan_pos
		var c_inter: Interactable = Interactable.new()
		c_inter.name = "Interactable"
		c_inter.position = Vector2(0.0, -14.0)
		c_inter.collision_layer = 64
		c_inter.collision_mask = 0
		c_inter.prompt_key = "prompt_caravan"
		var c_shape: CollisionShape2D = CollisionShape2D.new()
		var c_circle: CircleShape2D = CircleShape2D.new()
		c_circle.radius = 42.0
		c_shape.shape = c_circle
		c_inter.add_child(c_shape)
		c_inter.interacted.connect(_on_caravan_interacted)
		_caravan_node.add_child(c_inter)
		_chunks_root.add_child(_caravan_node)
		_caravan_last_dir = _caravan_dir
		_caravan_was_walking = walking
	elif _caravan_node != null:
		if dist > CARAVAN_DESPAWN_DIST:
			_caravan_node.queue_free()
			_caravan_node = null
			_caravan_greet_label = null
			_caravan_greet_timer = 0.0
			return
		_caravan_node.position = _caravan_pos
		if _caravan_last_dir.distance_to(_caravan_dir) > 0.15:
			_caravan_last_dir = _caravan_dir
			_caravan_node.face(_caravan_dir)
		if walking != _caravan_was_walking:
			_caravan_was_walking = walking
			_caravan_node.play_pose("walk" if walking else "idle")
	if dist <= 52.0 and _caravan_greet_cd <= 0.0:
		_caravan_greet_cd = 16.0
		_show_caravan_greeting(get_caravan_greeting())


func _on_caravan_interacted(_by: Node) -> void:
	_show_caravan_greeting("Silakan pilih rute atau barter kafilah!")
	if EventsBus.ref != null:
		var origin_rid: StringName = WorldLayout.region_at(_caravan_pos)
		if origin_rid == &"" and GameStateStore.ref != null:
			origin_rid = WorldLayout.id_from_path(GameStateStore.ref.current_map)
		if origin_rid == &"":
			origin_rid = &"road"
		EventsBus.ref.caravan_requested.emit(origin_rid, tr("npc_kafilah_name"))


func _on_region_crossed(new_rid: StringName) -> void:
	if not _loaded_chunks.has(new_rid):
		_load_region(new_rid)
	_active_region = new_rid

	var new_path: String = WorldLayout.path_from_id(new_rid)
	if GameStateStore.ref != null:
		GameStateStore.ref.current_map = new_path
		GameStateStore.ref.is_indoor = false
		GameStateStore.ref.is_dark_cave = false
		GameStateStore.ref.mark_map_visited(new_path)
	if EventsBus.ref != null:
		EventsBus.ref.map_changed.emit(new_path, &"seamless")


func _on_camera_zoom_changed(_zoom_val: float) -> void:
	_apply_continent_camera()


func _apply_continent_camera() -> void:
	var z: float = GameStateStore.ref.get_outdoor_camera_zoom() if GameStateStore.ref != null else OUTDOOR_CAMERA_ZOOM
	set_meta("camera_zoom", z)
	if _player == null or not is_instance_valid(_player):
		return
	if _player.has_method("set_camera_zoom"):
		_player.call("set_camera_zoom", Vector2(z, z))
	if _player.has_method("set_camera_limits"):
		_player.call("set_camera_limits", WorldLayout.continent_bounds(), z)


func _load_region(rid: StringName) -> void:
	if _loaded_chunks.has(rid):
		return
	var reg: Dictionary = WorldLayout.get_region(rid)
	if reg.is_empty():
		return
	var map_path: String = str(reg.get("path", ""))
	if map_path.is_empty():
		return
	var res: Resource = null
	if _preload_paths.has(rid):
		# Blocks only if the background read has not finished yet (close-range fallback).
		res = ResourceLoader.load_threaded_get(map_path)
		_preload_paths.erase(rid)
	if res == null:
		res = ResourceLoader.load(map_path)
	if res == null or not res is PackedScene:
		push_error("BenuaWorld: gagal memuat wilayah '%s'" % map_path)
		return
	var chunk: Node2D = (res as PackedScene).instantiate() as Node2D
	var rect: Rect2i = reg["rect"]
	chunk.position = Vector2(rect.position)
	chunk.y_sort_enabled = true
	chunk.set_meta("region_id", str(rid))
	_enforce_ground_z_order(chunk)
	_attach_prop_wind_rigs(chunk)
	_attach_region_fireflies(chunk, rid, Vector2(rect.size))
	_attach_region_foliage_fx(chunk, rid, Vector2(rect.size))
	_attach_region_boats(chunk, rid)
	_attach_readable_props(chunk, rid)
	_attach_homestead_exterior(chunk, rid)
	WorldSecretsSpawner.attach_to_region(chunk, rid)
	WorldEnvBinder.attach_to_region(chunk, rid)
	_strip_seamless_portals(chunk, rid)
	_add_void_border_trees(chunk, rid)
	_chunks_root.add_child(chunk)
	_loaded_chunks[rid] = chunk
	_restore_chunk_npcs(chunk, rid)


func _region_path(rid: StringName) -> String:
	return str(WorldLayout.get_region(rid).get("path", ""))


func _request_preload(rid: StringName) -> void:
	if _preload_paths.has(rid) or _loaded_chunks.has(rid):
		return
	var path: String = _region_path(rid)
	if path.is_empty():
		return
	if ResourceLoader.load_threaded_request(path) == OK:
		_preload_paths[rid] = path


func _preload_ready(rid: StringName) -> bool:
	if not _preload_paths.has(rid):
		return false
	return ResourceLoader.load_threaded_get_status(str(_preload_paths[rid])) != ResourceLoader.THREAD_LOAD_IN_PROGRESS


func _drop_preload(rid: StringName) -> void:
	if not _preload_paths.has(rid):
		return
	var path: String = str(_preload_paths[rid])
	# Only collect finished reads; an in-progress one is collected on a later tick.
	if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		ResourceLoader.load_threaded_get(path)
		_preload_paths.erase(rid)


func _void_tree_variant(rid: StringName) -> String:
	match rid:
		&"forest", &"deepwood":
			return "tall_dark"
		&"lake", &"river":
			return "river_tall"
		&"road":
			return "dry_tall"
		&"snow":
			return "snow_tall"
		&"swamp":
			return "swamp"
		_:
			return "tall"


func _add_void_border_trees(chunk: Node2D, rid: StringName) -> void:
	var ysorted: Node2D = _get_ysorted_parent(chunk) as Node2D
	if ysorted == null:
		return
	var outer_rects: Array[Rect2] = WorldLayout.outer_boundary_rects(rid, 12.0)
	if outer_rects.is_empty():
		return
	var reg_rect: Rect2i = WorldLayout.get_rect(rid)
	var rw: float = float(reg_rect.size.x)
	var rh: float = float(reg_rect.size.y)
	var tree_pts: Array[Vector2] = []
	var prop_pts: Array[Vector2] = []
	for ch: Node in ysorted.get_children():
		if ch is SproutTree:
			tree_pts.append((ch as Node2D).position)
		elif ch is Node2D:
			prop_pts.append((ch as Node2D).position)
	var portal_pts: Array[Vector2] = []
	for ch: Node in chunk.get_children():
		if ch is Portal:
			portal_pts.append((ch as Node2D).position)

	var variant: String = _void_tree_variant(rid)
	var seed_base: int = absi(int(rid.hash()))
	var added: int = 0
	var step: float = 54.0
	for si: int in range(outer_rects.size()):
		var seg: Rect2 = outer_rects[si]
		var horiz: bool = seg.size.x >= seg.size.y
		var seg_len: float = seg.size.x if horiz else seg.size.y
		if seg_len < 48.0:
			continue
		var count: int = maxi(1, int(floor((seg_len - 24.0) / step)))
		for i: int in range(count + 1):
			var h: int = absi((seed_base * 31 + si * 977 + i * 7919) ^ 0x5A3C)
			var frac: float = float(i) / float(maxi(1, count))
			var along_jit: float = float(posmod(h, 17) - 8)
			var inward: float = 8.0 + float(posmod(h / 17, 11))
			var pos: Vector2
			if horiz:
				var px: float = clampf(seg.position.x + 20.0 + frac * (seg_len - 40.0) + along_jit, 16.0, rw - 16.0)
				var is_north: bool = seg.position.y < rh * 0.5
				var py: float = inward if is_north else (rh - inward)
				pos = Vector2(px, py)
			else:
				var py2: float = clampf(seg.position.y + 20.0 + frac * (seg_len - 40.0) + along_jit, 16.0, rh - 16.0)
				var is_west: bool = seg.position.x < rw * 0.5
				var px2: float = inward if is_west else (rw - inward)
				pos = Vector2(px2, py2)

			var blocked: bool = false
			for tp: Vector2 in tree_pts:
				if pos.distance_to(tp) < 42.0:
					blocked = true
					break
			if not blocked:
				for pp: Vector2 in prop_pts:
					if pos.distance_to(pp) < 46.0:
						blocked = true
						break
			if not blocked:
				for ptl: Vector2 in portal_pts:
					if pos.distance_to(ptl) < 64.0:
						blocked = true
						break
			if blocked:
				continue

			var tree: SproutTree = SPROUT_TREE_SCENE.instantiate() as SproutTree
			tree.name = "VoidBorderTree_%d" % added
			tree.position = pos
			tree.variant = variant
			tree.young = posmod(h / 289, 10) < 3
			tree.show_understory = false
			ysorted.add_child(tree)
			tree_pts.append(pos)
			added += 1


func _enforce_ground_z_order(chunk: Node2D) -> void:
	var rid: StringName = StringName(str(chunk.get_meta("region_id", "")))
	var z_map: Dictionary = {
		"GroundDirt": -12,
		"GroundSand": -11,
		"GroundGrass": -10,
		"GroundSprite": -5 if rid == &"kakademi" else -8,
		"GroundWater": -7,
	}
	for lname: Variant in z_map.keys():
		var layer: CanvasItem = chunk.get_node_or_null(str(lname)) as CanvasItem
		if layer != null:
			layer.z_index = int(z_map[lname])
	# Nuansa rumput & tanah per bioma sudah dipanggang mulus ke gnd_*_custom.png oleh tools/seam_ground.py
	# (tanpa modulate kotak kaku di sini agar perbatasan antar wilayah tidak pernah bergaris lurus).
	# Jika peta sudah memakai GroundTerrain (100% TileMapLayer murni), biarkan GroundWater tetap terlihat!
	# Untuk peta lama yang masih memakai GroundSprite PNG, GroundWater dibuat transparan (tabrakan saja).
	var has_terrain: bool = chunk.get_node_or_null("GroundTerrain") != null
	if has_terrain:
		for legacy_name: String in ["GroundDirt", "GroundSand", "GroundGrass", "GroundSprite"]:
			if legacy_name == "GroundSprite" and rid == &"kakademi":
				continue
			var legacy_node: CanvasItem = chunk.get_node_or_null(legacy_name) as CanvasItem
			if legacy_node != null:
				legacy_node.visible = false
	var water: CanvasItem = chunk.get_node_or_null("GroundWater") as CanvasItem
	if water != null and not has_terrain:
		water.self_modulate = Color(1.0, 1.0, 1.0, 0.0)
	# Jembatan (node Sprite2D terpisah yang bisa digeser di editor, plus fallback BridgesData):
	# hapus/ganti tabrakan air di bawah jembatan agar pemain bisa menyeberang dengan mulus.
	var tml: TileMapLayer = water as TileMapLayer
	var gter: TileMapLayer = chunk.get_node_or_null("GroundTerrain") as TileMapLayer
	var bridge_rects: Array[Rect2i] = []
	for ch: Node in chunk.get_children():
		if ch is Sprite2D and ch.name.begins_with("Bridge"):
			var bspr: Sprite2D = ch as Sprite2D
			if bspr.texture != null:
				var bsz: Vector2 = bspr.texture.get_size() * bspr.scale
				var bpos: Vector2 = bspr.position - (bsz * 0.5 if bspr.centered else Vector2.ZERO)
				bridge_rects.append(Rect2i(int(bpos.x), int(bpos.y), int(bsz.x), int(bsz.y)))
	if bridge_rects.is_empty() and BridgesData.LIST.has(rid):
		var br_list: Array = BridgesData.LIST[rid] as Array
		var tex_list: Array = BridgesData.TEXTURES.get(rid, []) as Array
		for bi: int in range(br_list.size()):
			var br_data: Rect2i = br_list[bi] as Rect2i
			bridge_rects.append(br_data)
			if bi < tex_list.size():
				var tex_path: String = "res://assets/art/bridges/%s" % str(tex_list[bi])
				var btex: Texture2D = ResourceLoader.load(tex_path) as Texture2D
				if btex != null:
					var bnode: Sprite2D = Sprite2D.new()
					bnode.name = "Bridge_%d" % bi
					bnode.texture = btex
					bnode.centered = false
					bnode.position = Vector2(br_data.position)
					bnode.z_index = -5
					chunk.add_child(bnode)
	# Bangun WaterSurfaceLayer & WaterShimmer SEBELUM tabrakan air di bawah jembatan dihapus,
	# sehingga air mengalir alami di bawah sandaran & tiang pancang jembatan 3/4-view tanpa tabrakan!
	if gter != null and chunk.get_node_or_null("WaterSurfaceLayer") == null:
		var wsurf: WaterSurfaceLayer = WaterSurfaceLayer.new()
		wsurf.setup_from_terrain(gter, rid)
		chunk.add_child(wsurf)
		chunk.move_child(wsurf, gter.get_index() + 1)
	if chunk.get_node_or_null("WaterShimmer") == null:
		var shimmer: WaterShimmerLayer = WaterShimmerLayer.new()
		shimmer.name = "WaterShimmer"
		if gter != null:
			shimmer.setup_from_terrain_layer(gter)
		elif tml != null:
			shimmer.setup_from_water_layer(tml)
		chunk.add_child(shimmer)

	var bridge_fallback: Vector2i = Vector2i(4, 1) if rid == &"snow" else (Vector2i(8, 1) if rid == &"swamp" else Vector2i(11, 0))
	for br: Rect2i in bridge_rects:
		for cy: int in range(floori(br.position.y / 16.0), ceili(br.end.y / 16.0)):
			for cx: int in range(floori((br.position.x + 4) / 16.0), ceili((br.end.x - 4) / 16.0)):
				var c_br: Vector2i = Vector2i(cx, cy)
				if tml != null:
					tml.erase_cell(c_br)
				if gter != null:
					# Hanya ganti ubin AIR bertabrakan di bawah jembatan (jangan timpa ujung tanah/salju/rawa dengan pasir!)
					var ac_br: Vector2i = gter.get_cell_atlas_coords(c_br)
					if ac_br.x >= 12 and (ac_br.y == 0 or ac_br.y == 1):
						gter.set_cell(c_br, 0, bridge_fallback)


func _attach_prop_wind_rigs(chunk: Node2D) -> void:
	var queue: Array[Node] = [chunk]
	while not queue.is_empty():
		var cur: Node = queue.pop_back()
		for ch: Node in cur.get_children():
			queue.append(ch)
		if cur is Sprite2D:
			var spr: Sprite2D = cur as Sprite2D
			if spr.texture == null:
				continue
			var lp: String = spr.texture.resource_path.to_lower()
			if lp.contains("bandit_campfire"):
				var parent_node: Node = spr.get_parent()
				if parent_node != null and parent_node.get_node_or_null("CampfireRig") == null:
					var cf: CampfireRig = CampfireRig.new()
					cf.position = spr.position + spr.offset + Vector2(1.0, 6.0)
					parent_node.add_child(cf)
				continue
			if spr.material != null:
				continue
			if lp.contains("sp_b_star_pond") or lp.contains("bld_lab_glass"):
				var is_pond: bool = lp.contains("sp_b_star_pond")
				spr.material = _get_shared_shimmer_mat(is_pond)
				continue
			var is_laundry: bool = lp.contains("laundry_line")
			var is_banner: bool = lp.contains("city_banner") or lp.contains("big_banner") or lp.contains("pole_banner") or lp.contains("lamp_banner")
			if not is_laundry and not is_banner:
				continue
			var ph: float = fmod(absf(spr.global_position.x * 0.11 + spr.global_position.y * 0.07), TAU)
			spr.material = _get_shared_prop_sway_mat(is_laundry, ph)


static func _get_shared_shimmer_mat(is_pond: bool) -> ShaderMaterial:
	if is_pond:
		if _shimmer_pond_mat == null:
			_shimmer_pond_mat = ShaderMaterial.new()
			_shimmer_pond_mat.shader = SHIMMER_SHADER
			_shimmer_pond_mat.set_shader_parameter(&"shine_color", Color(0.76, 0.96, 1.0, 1.0))
			_shimmer_pond_mat.set_shader_parameter(&"shine_strength", 0.36)
			_shimmer_pond_mat.set_shader_parameter(&"cycle_seconds", 4.2)
			_shimmer_pond_mat.set_shader_parameter(&"pulse_strength", 0.10)
		return _shimmer_pond_mat
	if _shimmer_lab_mat == null:
		_shimmer_lab_mat = ShaderMaterial.new()
		_shimmer_lab_mat.shader = SHIMMER_SHADER
		_shimmer_lab_mat.set_shader_parameter(&"shine_color", Color(0.92, 0.72, 1.0, 1.0))
		_shimmer_lab_mat.set_shader_parameter(&"shine_strength", 0.24)
		_shimmer_lab_mat.set_shader_parameter(&"cycle_seconds", 5.2)
		_shimmer_lab_mat.set_shader_parameter(&"pulse_strength", 0.06)
	return _shimmer_lab_mat


static func _get_shared_prop_sway_mat(is_laundry: bool, phase: float) -> ShaderMaterial:
	if is_laundry:
		if _laundry_mat_pool.is_empty():
			for bi: int in 4:
				var m: ShaderMaterial = ShaderMaterial.new()
				m.shader = PROP_SWAY_SHADER
				m.set_shader_parameter(&"mode", 1)
				m.set_shader_parameter(&"sway_speed", 2.0)
				m.set_shader_parameter(&"sway_pixels", 1.5)
				m.set_shader_parameter(&"cloth_top", 0.24)
				m.set_shader_parameter(&"post_margin", 0.17)
				m.set_shader_parameter(&"phase_offset", TAU * float(bi) / 4.0)
				_laundry_mat_pool.append(m)
		var l_idx: int = posmod(int(roundf((phase / TAU) * 4.0)), 4)
		return _laundry_mat_pool[l_idx]
	if _banner_mat_pool.is_empty():
		for bi: int in 6:
			var m2: ShaderMaterial = ShaderMaterial.new()
			m2.shader = PROP_SWAY_SHADER
			m2.set_shader_parameter(&"mode", 0)
			m2.set_shader_parameter(&"sway_speed", 2.3)
			m2.set_shader_parameter(&"sway_pixels", 1.3)
			m2.set_shader_parameter(&"cloth_top", 0.26)
			m2.set_shader_parameter(&"cloth_bottom", 0.78)
			m2.set_shader_parameter(&"phase_offset", TAU * float(bi) / 6.0)
			_banner_mat_pool.append(m2)
	var b_idx: int = posmod(int(roundf((phase / TAU) * 6.0)), 6)
	return _banner_mat_pool[b_idx]


func _attach_region_fireflies(chunk: Node2D, region_id: StringName, area_size: Vector2) -> void:
	if not (region_id in [&"village", &"lake", &"forest", &"river", &"meadow"]):
		return
	if chunk.get_node_or_null("FireflySwarm") != null:
		return
	var swarm: FireflySwarm = FireflySwarm.new()
	var cnt: int = 34 if (region_id == &"lake" or region_id == &"forest") else 24
	swarm.configure(area_size, cnt, abs(String(region_id).hash()) + 17)
	chunk.add_child(swarm)


func _attach_region_foliage_fx(chunk: Node2D, region_id: StringName, area_size: Vector2) -> void:
	if not (region_id in [&"village", &"meadow", &"forest", &"deepwood", &"lake", &"river", &"road"]):
		return
	if chunk.get_node_or_null("AmbientFoliageFx") != null:
		return
	var fx: AmbientFoliageFx = AmbientFoliageFx.new()
	fx.configure(region_id, area_size)
	chunk.add_child(fx)


func _attach_region_boats(chunk: Node2D, region_id: StringName) -> void:
	if chunk.get_node_or_null("DockBoatRig") != null:
		return
	if region_id == &"lake":
		var boat: DockBoatRig = DockBoatRig.new()
		boat.position = Vector2(740.0, 584.0)
		boat.configure(Vector2(22.0, 26.0), false, 0.4, true)
		chunk.add_child(boat)
	elif region_id == &"river":
		var boat_r: DockBoatRig = DockBoatRig.new()
		boat_r.position = Vector2(740.0, 666.0)
		boat_r.configure(Vector2(-28.0, 40.0), true, 1.9, false)
		chunk.add_child(boat_r)


func _attach_homestead_exterior(chunk: Node2D, region_id: StringName) -> void:
	if region_id != &"village":
		return
	var ysorted: Node = _get_ysorted_parent(chunk)
	if ysorted == null:
		return
	var house: Node2D = ysorted.get_node_or_null("HouseArka") as Node2D
	if house == null or house.get_node_or_null("HomesteadExteriorRig") != null:
		return
	var rig: HomesteadExteriorRig = HomesteadExteriorRig.new()
	house.add_child(rig)


func _attach_readable_props(chunk: Node2D, region_id: StringName) -> void:
	var ysorted: Node = _get_ysorted_parent(chunk)
	if ysorted == null:
		return
	match region_id:
		&"kgate":
			var gate_board: Node = ysorted.get_node_or_null("GateBoard")
			if gate_board != null and gate_board.get_node_or_null("ReadableProp") == null:
				_add_readable_area(gate_board, &"board_city", "ui_board_city", true, PackedStringArray(["board_city_1", "board_city_2", "board_city_3"]))
		&"village":
			_spawn_readable_prop(ysorted, "VillageNoticeBoard", NOTICE_BOARD_TEX, Vector2(562.0, 586.0), Vector2(28.0, 10.0), &"board_village", "ui_board_village", true, PackedStringArray(["board_vil_1", "board_vil_2", "board_vil_3"]))
			_spawn_readable_prop(ysorted, "VillageSignpost", SIGNPOST_TEX, Vector2(548.0, 910.0), Vector2(14.0, 8.0), &"sign_village", "ui_signpost_title", false, PackedStringArray(["sign_village_1"]))
		&"kpasar":
			_spawn_readable_prop(ysorted, "MarketNoticeBoard", NOTICE_BOARD_TEX, Vector2(792.0, 618.0), Vector2(28.0, 10.0), &"board_market", "ui_board_market", true, PackedStringArray(["board_mkt_1", "board_mkt_2", "board_mkt_3"]))
		&"kakademi":
			_spawn_readable_prop(ysorted, "AcademyNoticeBoard", NOTICE_BOARD_TEX, Vector2(620.0, 856.0), Vector2(28.0, 10.0), &"board_academy", "Warta Akademi Lumina", true, PackedStringArray(["Perpustakaan Arsip Cahaya terbuka bagi setiap pencari ilmu.", "Patung Naga di halaman barat menyimpan catatan pendirian Akademi."]))
		&"road":
			_spawn_readable_prop(ysorted, "RoadSignpost", SIGNPOST_TEX, Vector2(496.0, 540.0), Vector2(14.0, 8.0), &"sign_road", "ui_signpost_title", false, PackedStringArray(["sign_road_1"]))
		&"lake":
			_spawn_readable_prop(ysorted, "LakeSignpost", SIGNPOST_TEX, Vector2(812.0, 668.0), Vector2(14.0, 8.0), &"sign_lake", "ui_signpost_title", false, PackedStringArray(["sign_lake_1"]))
		&"river":
			_spawn_readable_prop(ysorted, "RiverSignpost", SIGNPOST_TEX, Vector2(804.0, 728.0), Vector2(14.0, 8.0), &"sign_river", "ui_signpost_title", false, PackedStringArray(["sign_river_1"]))


func _spawn_readable_prop(
	parent: Node,
	node_name: String,
	tex: Texture2D,
	pos: Vector2,
	col_sz: Vector2,
	rid: StringName,
	title_k: String,
	is_board: bool,
	keys: PackedStringArray
) -> void:
	if parent.get_node_or_null(node_name) != null or tex == null:
		return
	var body: StaticBody2D = StaticBody2D.new()
	body.name = node_name
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0
	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = tex
	spr.offset = Vector2(0.0, -float(tex.get_height()) * 0.5)
	body.add_child(spr)
	var cs: CollisionShape2D = CollisionShape2D.new()
	var rs: RectangleShape2D = RectangleShape2D.new()
	rs.size = col_sz
	cs.shape = rs
	cs.position = Vector2(0.0, -col_sz.y * 0.5)
	body.add_child(cs)
	_add_readable_area(body, rid, title_k, is_board, keys)
	parent.add_child(body)


func _add_readable_area(parent: Node, rid: StringName, title_k: String, is_board: bool, keys: PackedStringArray) -> void:
	var rp: ReadableProp = ReadableProp.new()
	rp.name = "ReadableProp"
	rp.collision_layer = 64
	rp.collision_mask = 0
	rp.configure(rid, title_k, is_board, keys)
	var cs: CollisionShape2D = CollisionShape2D.new()
	var cc: CircleShape2D = CircleShape2D.new()
	cc.radius = 24.0
	cs.shape = cc
	rp.add_child(cs)
	parent.add_child(rp)


func _unload_region(rid: StringName) -> void:
	if not _loaded_chunks.has(rid):
		return
	var chunk: Node2D = _loaded_chunks[rid]
	if is_instance_valid(chunk):
		_snapshot_chunk_npcs(chunk, rid, true)
	_loaded_chunks.erase(rid)
	if is_instance_valid(chunk):
		chunk.queue_free()
	_prune_pixel_kit_cache()


func _restore_chunk_npcs(chunk: Node2D, rid: StringName) -> void:
	if _npc_sim == null or chunk == null or not is_instance_valid(chunk):
		return
	var ys: Node = _get_ysorted_parent(chunk)
	if ys == null:
		return
	for ch: Node in ys.get_children():
		if not (ch is NpcActor):
			continue
		var actor: NpcActor = ch as NpcActor
		if not actor._has_schedule or actor.is_tavern_guest or actor.is_commuter():
			continue
		var had_prev: bool = _npc_sim.has_chunk_record(rid, String(actor.name))
		var rec: Dictionary = _npc_sim.restore_or_register_chunk_npc(
			rid,
			String(actor.name),
			actor.global_position,
			actor.facing_dir,
			actor._walk_speed,
			actor._hour_offset,
			actor.export_sim_needs()
		)
		if had_prev:
			actor.apply_sim_restore(
				rec["world_pos"] as Vector2,
				str(rec.get("facing", actor.facing_dir)),
				rec.get("needs", {}) as Dictionary
			)


func _snapshot_chunk_npcs(chunk: Node2D, rid: StringName, mark_unloaded: bool) -> void:
	if _npc_sim == null or chunk == null or not is_instance_valid(chunk):
		return
	var ys: Node = _get_ysorted_parent(chunk)
	if ys == null:
		return
	for ch: Node in ys.get_children():
		if not (ch is NpcActor):
			continue
		var actor: NpcActor = ch as NpcActor
		if not actor._has_schedule or actor.is_tavern_guest or actor.is_commuter():
			continue
		_npc_sim.snapshot_chunk_npc(
			rid,
			String(actor.name),
			actor.global_position,
			actor.facing_dir,
			actor.export_sim_needs(),
			mark_unloaded
		)


func _update_npc_world_sim(delta: float, player_pos: Vector2) -> void:
	if _npc_sim == null or _chunks_root == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var hour: float = gs.world_hour if gs != null else 9.0
	var dow: int = gs.day_of_week() if gs != null else 0
	var is_raining: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.is_raining_active()
	if not _npc_sim.tick_throttled(delta, hour, dow, is_raining):
		return

	# 1) Segarkan snapshot posisi & kebutuhan seluruh NPC di chunk yang sedang aktif
	for rid_var: Variant in _loaded_chunks.keys():
		var rid: StringName = rid_var as StringName
		var ch: Node2D = _loaded_chunks[rid_var] as Node2D
		if ch != null and is_instance_valid(ch):
			_snapshot_chunk_npcs(ch, rid, false)

	# 2) Kelola 2-lapisan 5 komuter lintas distrik Kota Lumina
	for cid: StringName in _npc_sim.all_commuter_ids():
		var st: Dictionary = _npc_sim.get_commuter_state(cid)
		if st.is_empty():
			continue
		var goal_changed: bool = _npc_sim.refresh_commuter_goal(cid, hour, dow)
		var existing: NpcActor = _commuter_nodes.get(cid, null) as NpcActor
		if existing != null and not is_instance_valid(existing):
			_commuter_nodes.erase(cid)
			existing = null
		var cur_pos: Vector2 = existing.global_position if existing != null else (st["world_pos"] as Vector2)
		var dist: float = cur_pos.distance_to(player_pos)

		if existing == null and dist <= NpcWorldSim.COMMUTER_SPAWN_DIST:
			var spawned: NpcActor = _spawn_commuter_actor(cid, st)
			if spawned != null:
				_commuter_nodes[cid] = spawned
				_npc_sim.sync_commuter_from_actor(cid, spawned.global_position, spawned.facing_dir, true)
		elif existing != null:
			if dist > NpcWorldSim.COMMUTER_DESPAWN_DIST:
				_npc_sim.sync_commuter_from_actor(cid, existing.global_position, existing.facing_dir, false)
				if existing._commuter_wp_idx >= existing._commuter_waypoints.size():
					st["path_idx"] = (st.get("path", []) as Array).size()
				existing.queue_free()
				_commuter_nodes.erase(cid)
			else:
				_npc_sim.sync_commuter_from_actor(cid, existing.global_position, existing.facing_dir, true)
				if goal_changed:
					var new_path: Array[Vector2] = _remaining_path_vec(st)
					existing.set_commuter_route(new_path, str(st.get("activity", "")))


func _remaining_path_vec(st: Dictionary) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var raw_path: Array = st.get("path", []) as Array
	var start_i: int = maxi(0, int(st.get("path_idx", 0)))
	for i: int in range(start_i, raw_path.size()):
		out.append(raw_path[i] as Vector2)
	return out


func _spawn_commuter_actor(cid: StringName, st: Dictionary) -> NpcActor:
	var ps: PackedScene = ResourceLoader.load(NPC_SCENE_PATH) as PackedScene
	if ps == null:
		return null
	var actor: NpcActor = ps.instantiate() as NpcActor
	if actor == null:
		return null
	var def: Dictionary = st["def"] as Dictionary
	actor.name = String(cid)
	actor.position = st["world_pos"] as Vector2
	actor.facing_dir = str(st.get("facing", "down"))
	var raw_lines: Array = def.get("lines", []) as Array
	var packed_lines: PackedStringArray = PackedStringArray()
	for lv: Variant in raw_lines:
		packed_lines.append(str(lv))
	actor.configure_commuter(
		str(def.get("display_name", String(cid))),
		str(def.get("skin", "city_citizen_m_v7")),
		float(def.get("speed", 35.0)),
		packed_lines
	)
	_chunks_root.add_child(actor)
	var rem_path: Array[Vector2] = _remaining_path_vec(st)
	actor.set_commuter_route(rem_path, str(st.get("activity", "")))
	return actor


func _prune_pixel_kit_cache() -> void:
	var keep: Dictionary = {}
	for k: Variant in _loaded_chunks.keys():
		var ch: Node2D = _loaded_chunks[k] as Node2D
		if ch == null or not is_instance_valid(ch):
			continue
		var ys: Node = _get_ysorted_parent(ch)
		if ys == null:
			continue
		for node: Node in ys.get_children():
			if node is NpcActor:
				var rs: String = (node as NpcActor).rig_skin
				if not rs.is_empty():
					keep[rs] = true
			elif node is EnemyBase:
				var ed: EnemyData = (node as EnemyBase).data
				if ed != null and not ed.rig_skin.is_empty():
					keep[ed.rig_skin] = true
	for cid_k: Variant in _commuter_nodes.keys():
		var c_actor: NpcActor = _commuter_nodes[cid_k] as NpcActor
		if c_actor != null and is_instance_valid(c_actor) and not c_actor.rig_skin.is_empty():
			keep[c_actor.rig_skin] = true
	PixelKitRig.clear_unused_cache(keep)


func _strip_seamless_portals(chunk: Node2D, region_id: StringName) -> void:
	for child: Node in chunk.get_children():
		if child is Portal:
			var p: Portal = child as Portal
			var target_id: StringName = WorldLayout.id_from_path(p.target_map)
			if WorldLayout.is_seamless_link(region_id, target_id):
				p.monitoring = false
				p.monitorable = false
				p.queue_free()


func _get_ysorted_parent(chunk: Node2D) -> Node:
	var ysorted: Node = chunk.get_node_or_null("YSorted")
	return ysorted if ysorted != null else chunk


func _find_local_spawn(chunk: Node2D, region_id: StringName, spawn_id: StringName) -> Vector2:
	var reg: Dictionary = WorldLayout.get_region(region_id)
	var fallback: Vector2 = reg.get("spawn_default", Vector2(256.0, 200.0))
	var spawns_container: Node = chunk.get_node_or_null("SpawnPoints")
	var search_root: Node = spawns_container if spawns_container != null else chunk
	var found_any: bool = false
	for child: Node in search_root.get_children():
		if child is Marker2D:
			var marker: Marker2D = child as Marker2D
			if not found_any:
				fallback = marker.position
				found_any = true
			if marker.get("spawn_id") == spawn_id:
				return marker.position
	return fallback

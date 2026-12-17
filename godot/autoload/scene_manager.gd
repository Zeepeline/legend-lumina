class_name SceneService
extends Node

static var ref: SceneService = null

const PLAYER_SCENE_PATH: String = "res://systems/player/player.tscn"
const TRANSITION_SHADER: Shader = preload("res://systems/world/map_transition.gdshader")
const MAP_TERRAIN_CACHE: Script = preload("res://ui/map_terrain_cache.gd")

var _player_scene: PackedScene = null

var _world_root: Node = null
var _fade_rect: ColorRect = null
var _fade_mat: ShaderMaterial = null
var _fade_tween: Tween = null
var _current_map: Node = null
var _current_player: Node2D = null
var _benua_world: BenuaWorld = null
var _busy: bool = false
var _transition_mode: int = 0
var _transition_progress: float = 0.0
var _last_outdoor_map_position: Vector2 = Vector2.INF


func _enter_tree() -> void:
	ref = self


func _exit_tree() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null
	if ref == self:
		ref = null
	if EventsBus.ref != null:
		if EventsBus.ref.player_died.is_connected(_on_player_died):
			EventsBus.ref.player_died.disconnect(_on_player_died)
		if EventsBus.ref.camera_zoom_changed.is_connected(_on_camera_zoom_changed):
			EventsBus.ref.camera_zoom_changed.disconnect(_on_camera_zoom_changed)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if EventsBus.ref != null:
		EventsBus.ref.player_died.connect(_on_player_died)
		EventsBus.ref.camera_zoom_changed.connect(_on_camera_zoom_changed)


func setup(world_root: Node, fade_rect: ColorRect) -> void:
	_world_root = world_root
	_fade_rect = fade_rect
	if _fade_rect != null:
		_fade_rect.process_mode = Node.PROCESS_MODE_ALWAYS
		_fade_mat = ShaderMaterial.new()
		_fade_mat.shader = TRANSITION_SHADER
		_fade_mat.set_shader_parameter(&"progress", 0.0)
		_fade_mat.set_shader_parameter(&"mode", 0)
		_fade_rect.material = _fade_mat
		_fade_rect.color = Color.WHITE
		_fade_rect.visible = false
		_transition_progress = 0.0


func is_busy() -> bool:
	return _busy


func get_current_player() -> Node2D:
	return _current_player


func get_current_map() -> Node:
	if _current_map != null and is_instance_valid(_current_map):
		return _current_map
	return null


func get_benua_world() -> BenuaWorld:
	if _benua_world != null and is_instance_valid(_benua_world):
		return _benua_world
	return null


## Satu acuan atlas untuk pemain benua, scene lokal/F6, dan pintu interior.
func get_player_map_position() -> Vector2:
	var gs: GameStateStore = GameStateStore.ref
	var rid: StringName = WorldLayout.id_from_path(gs.current_map) if gs != null else &""
	var player: Node2D = get_current_player()
	if player != null and is_instance_valid(player):
		if get_benua_world() != null and get_current_map() == get_benua_world():
			return player.global_position
		if WorldLayout.is_benua_id(rid):
			var map_node: Node2D = get_current_map() as Node2D
			var local_pos: Vector2 = map_node.to_local(player.global_position) if map_node != null else player.position
			return Vector2(WorldLayout.get_rect(rid).position) + local_pos
	if gs != null and gs.is_indoor:
		var current: Node = get_current_map()
		if current != null:
			for child: Node in current.get_children():
				if not child is Portal:
					continue
				var exit: Portal = child as Portal
				var exterior: StringName = WorldLayout.id_from_path(exit.target_map)
				if WorldLayout.is_benua_id(exterior):
					var rect: Rect2i = WorldLayout.get_rect(exterior)
					if _last_outdoor_map_position.is_finite() and Rect2(rect).has_point(_last_outdoor_map_position):
						return _last_outdoor_map_position
					return Vector2(rect.position) + MAP_TERRAIN_CACHE.spawn_local(exterior, exit.target_spawn_id)
		if _last_outdoor_map_position.is_finite():
			return _last_outdoor_map_position
	for marker: Dictionary in WorldLayout.SPECIAL_MARKERS:
		if marker["id"] == rid:
			return marker["world_pos"] as Vector2
	var gateway: StringName = WorldLayout.gateway_region(rid)
	if gateway != rid:
		return Vector2(WorldLayout.get_rect(gateway).position) + MAP_TERRAIN_CACHE.spawn_local(gateway, StringName("from_" + String(rid)))
	var fallback: StringName = rid if WorldLayout.is_benua_id(rid) else &"village"
	return Vector2(WorldLayout.get_rect(fallback).position) + (WorldLayout.get_region(fallback)["spawn_default"] as Vector2)


func change_map(path: String, spawn_id: StringName = &"default", use_fade: bool = true) -> void:
	if _busy or _world_root == null:
		return
	HitStop.cancel()
	if StoryManager.ref != null and StoryManager.ref.has_method(&"abort_cutscene_on_map_change"):
		StoryManager.ref.call(&"abort_cutscene_on_map_change")
	if DialogueBox.ref != null and DialogueBox.ref.visible:
		DialogueBox.close_chain()
	if GameStateStore.ref != null and not GameStateStore.ref.is_indoor:
		_last_outdoor_map_position = get_player_map_position()
	_busy = true
	var tree: SceneTree = get_tree()
	tree.paused = true
	if EventsBus.ref != null:
		EventsBus.ref.boss_hp_changed.emit("", 0, 1, false)

	var gs: GameStateStore = GameStateStore.ref
	var was_indoor: bool = gs != null and gs.is_indoor
	var will_be_indoor: bool = path.contains("/interiors/")
	_transition_mode = 0 if (was_indoor or will_be_indoor) else 1
	if WorldLayout.is_benua_map(path):
		var target_id: StringName = WorldLayout.id_from_path(path)
		if _benua_world != null and is_instance_valid(_benua_world) and _current_map == _benua_world:
			if use_fade:
				await _fade_to(1.0, 0.18)
			_benua_world.teleport_player_to(target_id, spawn_id)
			_current_player = _benua_world.get_player()
			if _current_player is CharacterBody2D:
				(_current_player as CharacterBody2D).velocity = Vector2.ZERO
			if _current_player != null and _current_player.has_method("snap_camera"):
				_current_player.call("snap_camera")
			if gs != null:
				gs.is_indoor = false
				gs.is_dark_cave = false
				gs.current_map = path
				gs.spawn_id = spawn_id
				gs.mark_map_visited(path)
			if EventsBus.ref != null:
				EventsBus.ref.map_changed.emit(path, spawn_id)
			if use_fade:
				await _fade_to(0.0, 0.2)
			HitStop.cancel()
			tree.paused = false
			_busy = false
			return

		if use_fade:
			await _fade_to(1.0, 0.2)
		if _current_map != null:
			if _current_map is BenuaWorld:
				(_current_map as BenuaWorld).cleanup()
			_current_map.queue_free()
			_current_map = null
			_current_player = null
			await tree.process_frame

		var bw: BenuaWorld = BenuaWorld.new()
		_benua_world = bw
		_current_map = bw
		_world_root.add_child(bw)
		_current_player = bw.start_at(target_id, spawn_id)
		if _current_player is CharacterBody2D:
			(_current_player as CharacterBody2D).velocity = Vector2.ZERO
		if _current_player != null and _current_player.has_method("snap_camera"):
			_current_player.call("snap_camera")
		if gs != null:
			gs.is_indoor = false
			gs.is_dark_cave = false
			gs.current_map = path
			gs.spawn_id = spawn_id
			gs.mark_map_visited(path)
		if EventsBus.ref != null:
			EventsBus.ref.map_changed.emit(path, spawn_id)
		if use_fade:
			await _fade_to(0.0, 0.22)
		HitStop.cancel()
		tree.paused = false
		_busy = false
		return

	# Baca tujuan selagi fade-out berjalan, agar disk/dekompresi tidak baru
	# dimulai setelah layar tertutup. Scene tetap dipasang pada thread utama.
	if use_fade:
		ResourceLoader.load_threaded_request(path)
		await _fade_to(1.0, 0.2)

	var loaded: Resource = null
	if use_fade:
		while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await tree.process_frame
		loaded = ResourceLoader.load_threaded_get(path)
	else:
		loaded = ResourceLoader.load(path)
	if loaded == null or not loaded is PackedScene:
		push_error("SceneService: failed to load map '%s'" % path)
		if use_fade:
			await _fade_to(0.0, 0.2)
		HitStop.cancel()
		tree.paused = false
		_busy = false
		return

	_benua_world = null
	if _current_map != null:
		if _current_map is BenuaWorld:
			(_current_map as BenuaWorld).cleanup()
		_current_map.queue_free()
		_current_map = null
		_current_player = null
		await tree.process_frame

	var packed: PackedScene = loaded as PackedScene
	_current_map = packed.instantiate()
	var map_rid: StringName = WorldLayout.id_from_path(path)
	if _current_map is Node2D and map_rid != &"":
		WorldEnvBinder.attach_to_region(_current_map as Node2D, map_rid)
	_world_root.add_child(_current_map)

	if gs != null:
		gs.is_indoor = bool(_current_map.get_meta("is_indoor", false))
		gs.is_dark_cave = bool(_current_map.get_meta("is_dark_cave", false))
		gs.current_map = path
		gs.spawn_id = spawn_id
		gs.mark_map_visited(path)

	WorldSecretsSpawner.attach_standalone_map(_current_map as Node2D, path)
	_spawn_player(_current_map, spawn_id)
	if EventsBus.ref != null:
		EventsBus.ref.map_changed.emit(path, spawn_id)

	if use_fade:
		await _fade_to(0.0, 0.22)
	HitStop.cancel()
	tree.paused = false
	_busy = false


func _spawn_player(map_node: Node, spawn_id: StringName) -> void:
	var target_parent: Node = map_node.get_node_or_null("YSorted")
	if target_parent == null:
		target_parent = map_node
	var spawn_pos: Vector2 = _find_spawn_position(map_node, spawn_id)
	if _player_scene == null:
		_player_scene = ResourceLoader.load(PLAYER_SCENE_PATH) as PackedScene
	var player_inst: Node2D = _player_scene.instantiate() as Node2D
	player_inst.position = spawn_pos
	target_parent.add_child(player_inst)
	_current_player = player_inst

	var zoom_val: float = _resolve_map_camera_zoom(map_node)
	if player_inst.has_method("set_camera_zoom"):
		player_inst.call("set_camera_zoom", Vector2(zoom_val, zoom_val))

	var bounds: Rect2i = _compute_map_bounds(map_node)
	if bounds.size != Vector2i.ZERO and player_inst.has_method("set_camera_limits"):
		player_inst.call("set_camera_limits", bounds, zoom_val)
	if player_inst.has_method("reset_physics_interpolation"):
		player_inst.call("reset_physics_interpolation")
	if player_inst.has_method("snap_camera"):
		player_inst.call("snap_camera")


func _resolve_map_camera_zoom(map_node: Node) -> float:
	if map_node == null:
		return 1.0
	if bool(map_node.get_meta("is_indoor", false)) or bool(map_node.get_meta("is_dark_cave", false)):
		return float(map_node.get_meta("camera_zoom", 1.5))
	if GameStateStore.ref != null:
		return GameStateStore.ref.get_outdoor_camera_zoom()
	return float(map_node.get_meta("camera_zoom", 1.0))


func _on_camera_zoom_changed(_zoom_val: float) -> void:
	if _current_map == null or not is_instance_valid(_current_map) or _current_map is BenuaWorld:
		return
	if _current_player == null or not is_instance_valid(_current_player):
		return
	var z: float = _resolve_map_camera_zoom(_current_map)
	if _current_player.has_method("set_camera_zoom"):
		_current_player.call("set_camera_zoom", Vector2(z, z))
	var bounds: Rect2i = _compute_map_bounds(_current_map)
	if bounds.size != Vector2i.ZERO and _current_player.has_method("set_camera_limits"):
		_current_player.call("set_camera_limits", bounds, z)


func _find_spawn_position(map_node: Node, spawn_id: StringName) -> Vector2:
	var fallback: Vector2 = Vector2(256.0, 200.0)
	var found_any: bool = false
	for node: Node in get_tree().get_nodes_in_group(&"spawn_points"):
		if not map_node.is_ancestor_of(node):
			continue
		if node is Marker2D:
			var marker: Marker2D = node as Marker2D
			if not found_any:
				fallback = marker.position
				found_any = true
			if marker.get("spawn_id") == spawn_id:
				return marker.position
	return fallback


func _compute_map_bounds(map_node: Node) -> Rect2i:
	var combined: Rect2i = Rect2i()
	var has_rect: bool = false
	for child: Node in map_node.get_children():
		if child is TileMapLayer:
			var layer: TileMapLayer = child as TileMapLayer
			var used: Rect2i = layer.get_used_rect()
			if used.size == Vector2i.ZERO or layer.tile_set == null:
				continue
			var tile_sz: Vector2i = layer.tile_set.tile_size
			var px_rect: Rect2i = Rect2i(used.position * tile_sz, used.size * tile_sz)
			if not has_rect:
				combined = px_rect
				has_rect = true
			else:
				combined = combined.merge(px_rect)
	if not has_rect and map_node.has_meta("map_bounds"):
		var meta_rect: Variant = map_node.get_meta("map_bounds")
		if meta_rect is Rect2i:
			return meta_rect as Rect2i
	return combined


func _player_screen_uv() -> Vector2:
	if _current_player == null or not is_instance_valid(_current_player):
		return Vector2(0.5, 0.5)
	var vp: Viewport = _current_player.get_viewport()
	if vp == null:
		return Vector2(0.5, 0.5)
	var vis_sz: Vector2 = vp.get_visible_rect().size
	if vis_sz.x <= 1.0 or vis_sz.y <= 1.0:
		return Vector2(0.5, 0.5)
	var screen_pt: Vector2 = vp.get_canvas_transform() * (_current_player.global_position + Vector2(0.0, -12.0))
	return Vector2(clampf(screen_pt.x / vis_sz.x, 0.12, 0.88), clampf(screen_pt.y / vis_sz.y, 0.12, 0.88))


func _set_transition_progress(val: float) -> void:
	_transition_progress = val
	if _fade_mat != null:
		_fade_mat.set_shader_parameter(&"progress", val)


func _fade_to(target_alpha: float, duration: float) -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null
	if _fade_rect == null:
		return
	var dur: float = duration if (is_finite(duration) and duration >= 0.0) else 0.0
	var safe_target: float = clampf(target_alpha, 0.0, 1.0) if is_finite(target_alpha) else 0.0
	_fade_rect.visible = true
	if _fade_mat != null:
		_fade_mat.set_shader_parameter(&"mode", _transition_mode)
		_fade_mat.set_shader_parameter(&"center_uv", _player_screen_uv())
		var shader_dur: float = maxf(dur, 0.24) if dur > 0.0 else 0.0
		var tw: Tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale(true)
		_fade_tween = tw
		tw.tween_method(_set_transition_progress, _transition_progress, safe_target, shader_dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		await tw.finished
		if _fade_tween == tw:
			_fade_tween = null
	else:
		var tw2: Tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale(true)
		_fade_tween = tw2
		tw2.tween_property(_fade_rect, "color:a", safe_target, dur)
		await tw2.finished
		if _fade_tween == tw2:
			_fade_tween = null
	if safe_target <= 0.01:
		_fade_rect.visible = false


func _on_player_died() -> void:
	if _busy:
		return
	var gs: GameStateStore = GameStateStore.ref
	var dropped: int = 0
	if gs != null:
		var death_map: String = gs.current_map
		var death_local_pos: Vector2 = Vector2(256.0, 200.0)
		if _current_player != null and is_instance_valid(_current_player):
			var wpos: Vector2 = _current_player.global_position
			if _benua_world != null and is_instance_valid(_benua_world) and _current_map == _benua_world:
				var rid: StringName = WorldLayout.region_at(wpos)
				if rid == &"":
					rid = WorldLayout.id_from_path(gs.current_map)
				var rrect: Rect2i = WorldLayout.get_rect(rid)
				death_map = WorldLayout.path_from_id(rid)
				death_local_pos = wpos - Vector2(rrect.position)
			else:
				death_local_pos = _current_player.position
		dropped = gs.record_defeat_at(death_map, death_local_pos)
		gs.respawn_after_defeat()
	if EventsBus.ref != null:
		if dropped > 0:
			EventsBus.ref.notification_requested.emit(tr("msg_defeated_trace") % dropped)
		else:
			EventsBus.ref.notification_requested.emit(tr("msg_defeated"))
	var respawn_map: String = gs.current_map if gs != null else GameStateStore.DEFAULT_MAP
	var respawn_spawn: StringName = gs.spawn_id if gs != null else GameStateStore.DEFAULT_SPAWN
	await change_map(respawn_map, respawn_spawn, DisplayServer.get_name() != "headless")
	# Benua respawn teleports the same player instance, which is still in Dead.
	if _current_player != null and is_instance_valid(_current_player) and _current_player.has_method(&"revive_after_respawn"):
		_current_player.call(&"revive_after_respawn")

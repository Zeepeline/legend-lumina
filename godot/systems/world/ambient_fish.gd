extends Node2D
## Ikan ambient dekat kamera: satu pengendali/draw untuk semua ikan, tanpa physics body.

const TEXTURES: Array[Texture2D] = [
	preload("res://assets/art/animals/ikan_perak.png"),
	preload("res://assets/art/animals/ikan_pasir.png"),
]
const CELL: Vector2i = Vector2i(16, 12)
const TICK: float = 0.1
const MAX_FISH: int = 24
const LOW_FISH: int = 12
const SPAWN_INTERVAL_WET: float = 0.5
const SPAWN_INTERVAL_DRY: float = 1.5
const CLOCK_ROLLOVER_SECONDS: float = 3600.0
const FOOTPRINT: Array[Vector2] = [Vector2.ZERO, Vector2(-7, 0), Vector2(7, 0), Vector2(0, -5), Vector2(0, 5), Vector2(-7, -5), Vector2(7, -5), Vector2(-7, 5), Vector2(7, 5)]
const DRY_PROBE_UVS: Array[Vector2] = [Vector2(0.5, 0.5), Vector2(0.25, 0.25), Vector2(0.75, 0.25), Vector2(0.25, 0.75), Vector2(0.75, 0.75)]
const TINT_DEFAULT: Color = Color(1.0, 1.0, 1.0, 0.78)
const TINT_SWAMP_MURKY: Color = Color(0.76, 0.86, 0.74, 0.50)
const TINT_SWAMP_CLEAR: Color = Color(0.95, 1.0, 0.98, 0.88)
const TINT_RIVER_BASE: Color = Color(0.92, 0.96, 0.98, 0.74)
const TINT_RIVER_CLEAR: Color = Color(1.0, 1.0, 1.0, 0.92)

var _world: Node2D = null
var _terrain: ContinentTerrain = null
var _fish: Array[Dictionary] = []
var _contexts: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _elapsed: float = 0.0
var _clock: float = 0.0
var _spawn_elapsed: float = SPAWN_INTERVAL_WET
var _spawn_interval: float = SPAWN_INTERVAL_WET
var _view: Rect2 = Rect2()
var _morgath_cleared: bool = false
var _high_quality: bool = true
var _last_gs_quality: bool = true
var _was_non_empty: bool = false
var _redraw_count: int = 0


static func _is_morgath_cleared() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return false
	return bool(gs.flags.get("boss_witch", false)) or bool(gs.flags.get("boss_morgath", false))


## Mengembalikan faktor keaktifan renang ikan di wilayah perairan tertentu (reaktif pasca Morgath).
func get_water_activity_mult(rid: StringName) -> float:
	if rid == &"swamp":
		return 1.16 if _morgath_cleared else 0.74
	if rid == &"river":
		return 1.18 if _morgath_cleared else 0.94
	return 1.0


func get_redraw_count() -> int:
	return _redraw_count


func _request_redraw() -> void:
	_redraw_count += 1
	queue_redraw()


func _ready() -> void:
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_last_gs_quality = _high_quality
	_connect_events()


func _enter_tree() -> void:
	_connect_events()


func _exit_tree() -> void:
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
	var lim: int = _limit()
	if _fish.size() > lim:
		_fish.resize(lim)
		if not _fish.is_empty():
			_was_non_empty = true
			_request_redraw()
		elif _was_non_empty:
			_was_non_empty = false
			_request_redraw()


func configure(world: Node2D) -> void:
	_world = world
	_terrain = world.get("_continent_terrain") as ContinentTerrain if world != null else null
	_rng.seed = 771923
	name = "IkanPerairan"
	z_index = -6
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if not is_instance_valid(_world):
		return
	var player: Node2D = _world.get("_player") as Node2D
	if not is_instance_valid(player):
		return
	_elapsed += delta
	_clock = fmod(_clock + delta, CLOCK_ROLLOVER_SECONDS)
	if _elapsed < TICK:
		return
	var step: float = minf(_elapsed, 0.2)
	_elapsed = 0.0
	_update_view(player)
	_simulate(step, player.global_position)
	_spawn_elapsed += step
	if _spawn_elapsed >= _spawn_interval:
		_spawn_elapsed = 0.0
		_contexts.clear()
		var found_water: bool = _spawn_school()
		_spawn_interval = SPAWN_INTERVAL_WET if (found_water or not _fish.is_empty()) else SPAWN_INTERVAL_DRY
	if not _fish.is_empty():
		_was_non_empty = true
		_request_redraw()
	elif _was_non_empty:
		_was_non_empty = false
		_request_redraw()


func _update_view(player: Node2D) -> void:
	var base: Vector2 = Vector2(480, 270)
	var vp: Viewport = get_viewport()
	var aspect: float = get_viewport_rect().size.aspect() if vp != null else 0.0
	if aspect > base.aspect():
		base.x = base.y * aspect
	elif aspect > 0.0:
		base.y = base.x / aspect
	var zoom: float = GameStateStore.ref.get_outdoor_camera_zoom() if GameStateStore.ref != null else 0.75
	var center: Vector2 = player.global_position + Vector2(0, -14)
	var camera: Camera2D = vp.get_camera_2d() if vp != null else null
	if camera != null:
		center = camera.get_screen_center_position()
		zoom = camera.zoom.x
	var half: Vector2 = base / maxf(zoom, 0.5) * 0.5 + Vector2(48, 48)
	_view = Rect2(center - half, half * 2.0)


func _limit() -> int:
	if GameStateStore.ref != null and GameStateStore.ref.visual_quality_high != _last_gs_quality:
		_last_gs_quality = GameStateStore.ref.visual_quality_high
		_high_quality = _last_gs_quality
	return MAX_FISH if _high_quality else LOW_FISH


func _simulate(delta: float, player_point: Vector2) -> void:
	_morgath_cleared = _is_morgath_cleared()
	var live_bounds: Rect2 = _view.grow(48.0)
	for idx: int in range(_fish.size() - 1, -1, -1):
		var fish: Dictionary = _fish[idx]
		var point: Vector2 = fish["position"] as Vector2
		if not live_bounds.has_point(point) or not can_swim(point.round()):
			_fish.remove_at(idx)
			continue
		var rid: StringName = fish.get("region", &"") as StringName
		var activity: float = get_water_activity_mult(rid)
		fish["turn_in"] = float(fish["turn_in"]) - delta * activity
		var velocity: Vector2 = fish["velocity"] as Vector2
		if float(fish["turn_in"]) <= 0.0:
			velocity = velocity.rotated(_rng.randf_range(-0.65, 0.65))
			var home: Vector2 = fish["home"] as Vector2
			if point.distance_squared_to(home) > 80.0 * 80.0:
				velocity = (home - point).normalized() * float(fish["speed"])
			var min_turn: float = 1.2 if (activity > 1.05) else 1.5
			var max_turn: float = 3.1 if (activity > 1.05) else 4.0
			fish["turn_in"] = _rng.randf_range(min_turn, max_turn)
		if point.distance_squared_to(player_point) < 24.0 * 24.0:
			var away: Vector2 = point - player_point
			if away.length_squared() > 0.1:
				velocity = velocity.lerp(away.normalized() * 26.0, 0.3)
		var step_vel: Vector2 = velocity * activity
		var next: Vector2 = point + step_vel * delta
		if not can_swim(next.round()):
			var turn: float = PI * 0.5 * (-1.0 if _rng.randf() < 0.5 else 1.0)
			velocity = velocity.rotated(turn)
			next = point + velocity * activity * delta
			if not can_swim(next.round()):
				velocity = -velocity
				next = point + velocity * activity * delta
			if not can_swim(next.round()):
				next = point
		fish["position"] = next
		fish["velocity"] = velocity
	var lim: int = _limit()
	if _fish.size() > lim:
		_fish.resize(lim)


func _spawn_school() -> bool:
	var lim: int = _limit()
	if _fish.size() >= lim:
		return true
	var any_water: bool = not _fish.is_empty()
	var cleared: bool = _is_morgath_cleared()
	_morgath_cleared = cleared
	for attempt: int in 12:
		var center: Vector2 = _view.position + Vector2(_rng.randf() * _view.size.x, _rng.randf() * _view.size.y)
		var center_r: Vector2 = center.round()
		if _water_at(center_r):
			any_water = true
		else:
			continue
		if not can_swim(center_r):
			continue
		var rid: StringName = WorldLayout.region_at(center)
		var angle: float = _rng.randf_range(-PI, PI)
		var spd_lo: float = 12.0
		var spd_hi: float = 20.0
		var school_size: int = 3
		if rid == &"swamp":
			spd_lo = 13.5 if cleared else 9.0
			spd_hi = 21.0 if cleared else 14.0
			school_size = 3 if cleared else 2
		elif rid == &"river" and cleared:
			spd_lo = 14.5
			spd_hi = 22.5
			school_size = 4
		var velocity: Vector2 = Vector2.from_angle(angle) * _rng.randf_range(spd_lo, spd_hi)
		var variant: int = _rng.randi_range(0, TEXTURES.size() - 1)
		for member: int in school_size:
			var point: Vector2 = center + Vector2(_rng.randf_range(-16, 16), _rng.randf_range(-10, 10))
			if not can_swim(point.round()) or _crowded(point):
				continue
			_fish.append({"position": point, "velocity": velocity, "home": center, "region": rid,
				"variant": variant, "speed": velocity.length(), "phase": _rng.randf_range(0, 4), "turn_in": _rng.randf_range(1.5, 4.0)})
			if _fish.size() >= lim:
				return true
		return true
	if not any_water and _view.has_area():
		for uv: Vector2 in DRY_PROBE_UVS:
			var probe: Vector2 = (_view.position + _view.size * uv).round()
			if _water_at(probe):
				any_water = true
				break
	return any_water


func _crowded(point: Vector2) -> bool:
	for fish: Dictionary in _fish:
		if (fish["position"] as Vector2).distance_squared_to(point) < 10.0 * 10.0:
			return true
	return false


func can_swim(point: Vector2) -> bool:
	for offset: Vector2 in FOOTPRINT:
		if not _water_at(point + offset):
			return false
	return true


func _water_at(point: Vector2) -> bool:
	var rid: StringName = WorldLayout.region_at(point)
	if rid == &"":
		if not is_instance_valid(_terrain):
			return false
		var key: Vector2i = Vector2i((point / float(ContinentTerrain.CHUNK)).floor())
		var chunk: Node2D = _terrain._chunks.get(key, null) as Node2D
		if not is_instance_valid(chunk) or not chunk.visible:
			return false
		var ground: TileMapLayer = chunk.get_node_or_null("GroundTerrain") as TileMapLayer
		var cell: Vector2i = Vector2i((point / 16.0).floor()) - key * (ContinentTerrain.CHUNK / 16)
		if ground == null or ground.get_cell_source_id(cell) != 0:
			return false
		var atlas: Vector2i = ground.get_cell_atlas_coords(cell)
		return atlas.x >= 12 and atlas.y <= 1 and atlas.y >= 0
	var loaded_v: Variant = _world.get("_loaded_chunks") if is_instance_valid(_world) else null
	if not (loaded_v is Dictionary):
		return false
	var loaded: Dictionary = loaded_v as Dictionary
	var root: Node2D = loaded.get(rid, null) as Node2D
	if not is_instance_valid(root):
		return false
	var context: Dictionary = _contexts.get(rid, {}) as Dictionary
	if context.is_empty() or int(context["source"]) != root.get_instance_id():
		context = _make_context(root, rid)
		_contexts[rid] = context
	var local: Vector2 = root.to_local(point)
	for rect: Rect2 in context["bridges"] as Array[Rect2]:
		if rect.has_point(local):
			return false
	if is_instance_valid(_terrain) and _terrain._local_decks.has(Vector2i((point / 16.0).floor())):
		return false
	var terrain: TileMapLayer = context["terrain"] as TileMapLayer
	var cell: Vector2i = Vector2i((local / 16.0).floor())
	if terrain != null and terrain.get_cell_source_id(cell) != -1:
		var atlas: Vector2i = terrain.get_cell_atlas_coords(cell)
		return atlas.x >= 12 and atlas.y <= 1 and atlas.y >= 0
	var water: TileMapLayer = context["water"] as TileMapLayer
	return water != null and water.get_cell_source_id(cell) != -1


func _make_context(root: Node2D, rid: StringName) -> Dictionary:
	var bridges: Array[Rect2] = []
	var bd_list: Array = BridgesData.LIST.get(rid, []) as Array
	for rect_v: Variant in bd_list:
		var rect: Rect2i = rect_v as Rect2i
		bridges.append(Rect2(rect).grow(2))
	for parent: Node in [root, root.get_node_or_null("YSorted")]:
		if parent == null:
			continue
		for child: Node in parent.get_children():
			if child is DockBoatRig:
				var dock: DockBoatRig = child as DockBoatRig
				var area: Rect2 = dock.get_pier_local_rect()
				if area.has_area():
					bridges.append(Rect2(root.to_local(dock.global_position) + area.position, area.size).grow(2))
			elif child is Sprite2D and child.name.begins_with("Bridge"):
				var sprite: Sprite2D = child as Sprite2D
				if sprite.texture != null:
					bridges.append((root.global_transform.affine_inverse() * sprite.global_transform) * sprite.get_rect())
	return {"source": root.get_instance_id(), "terrain": root.get_node_or_null("GroundTerrain"),
		"water": root.get_node_or_null("GroundWater"), "bridges": bridges}


func _draw() -> void:
	for fish: Dictionary in _fish:
		var velocity: Vector2 = fish["velocity"] as Vector2
		var rid: StringName = fish.get("region", &"") as StringName
		var direction: int = posmod(roundi(velocity.angle() / TAU * 8.0), 8)
		var swim_hz: float = 6.0
		var tint: Color = TINT_DEFAULT
		if rid == &"swamp":
			swim_hz = 7.2 if _morgath_cleared else 4.4
			tint = TINT_SWAMP_CLEAR if _morgath_cleared else TINT_SWAMP_MURKY
		elif rid == &"river":
			swim_hz = 7.6 if _morgath_cleared else 5.8
			tint = TINT_RIVER_CLEAR if _morgath_cleared else TINT_RIVER_BASE
		var phase: int = posmod(int(_clock * swim_hz + float(fish["phase"])), 4)
		var frame: int = 2 if phase == 2 else (0 if phase == 0 else 1)
		var at: Vector2 = to_local(fish["position"] as Vector2).round() - Vector2(CELL) * 0.5
		draw_texture_rect_region(TEXTURES[int(fish["variant"])], Rect2(at, Vector2(CELL)),
			Rect2(Vector2(frame * CELL.x, direction * CELL.y), Vector2(CELL)), tint)

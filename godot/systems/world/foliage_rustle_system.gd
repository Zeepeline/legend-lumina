class_name FoliageRustleSystem
extends Node2D
## Sistem semak, rumput tinggi, alang-alang, & hamparan daun tersibak saat pemain melintas/berguling.
## Arsitektur ringan tanpa Area2D dan tanpa _process pada tiap NatureProp:
## - Spatial hash grid 64×64 (query O(1) hanya 3×3 sel di sekitar pemain).
## - Ring-buffer maks 48 partikel pixel-snapped dalam 1 draw call _draw().
## - Goyang lembut sprite.skew berakar di pangkal (maks 12 sprite aktif bersamaan, 0 Tween leak).
## - Tidur 0% CPU otomatis saat Mode Hemat aktif.

static var ref: FoliageRustleSystem = null

const CELL_SIZE: float = 64.0
const POLL_STEP: float = 0.055
const WALK_RADIUS_SQ: float = 16.0 * 16.0
const ROLL_RADIUS_SQ: float = 23.0 * 23.0
const WALK_COOLDOWN_MS: int = 820
const ROLL_COOLDOWN_MS: int = 460
const SFX_COOLDOWN_MS: int = 230
const MAX_PARTICLES: int = 48
const MAX_WOBBLES: int = 12
const WOBBLE_DURATION: float = 0.38

const PALETTE_FLOWER: Array[Color] = [
	Color(0.50, 0.78, 1.0, 0.95),
	Color(0.96, 0.62, 0.78, 0.95),
	Color(1.0, 0.93, 0.54, 0.95),
	Color(0.98, 0.98, 1.0, 0.92),
]
const PALETTE_DRY: Array[Color] = [
	Color(0.86, 0.45, 0.16, 0.95),
	Color(0.95, 0.72, 0.24, 0.95),
	Color(0.74, 0.28, 0.16, 0.92),
]
const PALETTE_PINE: Array[Color] = [
	Color(0.24, 0.44, 0.30, 0.95),
	Color(0.38, 0.58, 0.40, 0.92),
	Color(0.50, 0.36, 0.22, 0.88),
]
const PALETTE_WET: Array[Color] = [
	Color(0.42, 0.64, 0.44, 0.92),
	Color(0.76, 0.94, 0.96, 0.88),
	Color(0.30, 0.48, 0.34, 0.90),
]
const PALETTE_FRESH: Array[Color] = [
	Color(0.46, 0.74, 0.28, 0.95),
	Color(0.68, 0.86, 0.36, 0.95),
	Color(0.30, 0.52, 0.22, 0.92),
]

var _grid: Dictionary = {} # Vector2i -> Array[Dictionary]
var _owner_cells: Dictionary = {} # int (owner_id) -> Array[Vector2i]
var _particles: Array[Dictionary] = []
var _particle_cursor: int = 0
var _active_particle_count: int = 0
var _wobbles: Array[Dictionary] = []
var _poll_acc: float = 0.0
var _last_player_pos: Vector2 = Vector2.INF
var _last_sfx_ms: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _enter_tree() -> void:
	ref = self


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
	_restore_all_wobbles()
	_grid.clear()
	_owner_cells.clear()
	_clear_active_particles()
	if ref == self:
		ref = null


func _ready() -> void:
	name = "FoliageRustleSystem"
	top_level = true
	position = Vector2.ZERO
	z_index = 2
	_rng.randomize()
	_ensure_particle_pool()
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_refresh_quality()
	if _grid.is_empty() and get_parent() != null:
		_sweep_parent_nature_props(get_parent())


func _ensure_particle_pool() -> void:
	if _particles.size() == MAX_PARTICLES:
		return
	_particles.clear()
	for i: int in MAX_PARTICLES:
		_particles.append({
			"active": false,
			"x": 0.0,
			"y": 0.0,
			"vx": 0.0,
			"vy": 0.0,
			"age": 0.0,
			"life": 0.5,
			"ph": 0.0,
			"col": Color.WHITE,
			"sz": 1.0,
			"kind": &"",
		})
	_particle_cursor = 0
	_active_particle_count = 0


func _clear_active_particles() -> void:
	for pt: Dictionary in _particles:
		pt["active"] = false
	_particle_cursor = 0
	_active_particle_count = 0


func _sweep_parent_nature_props(parent_node: Node) -> void:
	var found: Array[Node] = parent_node.find_children("*", "NatureProp", true, false)
	if found.is_empty():
		found = parent_node.find_children("*", "StaticBody2D", true, false)
	for node_n: Node in found:
		if not (node_n is NatureProp):
			continue
		var np: NatureProp = node_n as NatureProp
		var r_kind: StringName = classify_asset_kind(np.prop_kind)
		if r_kind == &"":
			continue
		var spr: Sprite2D = np.get_node_or_null("Sprite") as Sprite2D
		if spr == null:
			spr = np.get_node_or_null("Sprite2D") as Sprite2D
		if spr == null:
			continue
		var wpos: Vector2 = np.global_position if np.is_inside_tree() else np.position
		register_spot(np.get_instance_id(), wpos, r_kind, spr)


func _is_high_quality() -> bool:
	return GameStateStore.ref == null or GameStateStore.ref.visual_quality_high


func _on_quality_changed(_high: bool) -> void:
	_refresh_quality()


func _refresh_quality() -> void:
	var high: bool = _is_high_quality()
	visible = high
	set_process(high)
	if not high:
		_restore_all_wobbles()
		_clear_active_particles()
		queue_redraw()


func _restore_all_wobbles() -> void:
	for w: Dictionary in _wobbles:
		var spr: Sprite2D = w["spr"] as Sprite2D
		if spr != null and is_instance_valid(spr):
			spr.skew = 0.0
	_wobbles.clear()


static func classify_asset_kind(asset: String) -> StringName:
	if asset.is_empty():
		return &""
	if asset.begins_with("rock_") or asset == "pebbles" or asset == "branch":
		return &""
	if asset.contains("flower"):
		return &"flower"
	if asset.contains("autumn") or asset.contains("fallen_leaves") or asset.contains("steppe") or asset.contains("dry") or asset == "reed_plume_gold" or asset == "reed_plume_gold_b":
		return &"dry"
	if asset.contains("pine"):
		return &"pine"
	if asset.contains("swamp") or asset.contains("reed_cattail") or asset.contains("river"):
		return &"wet"
	if asset.begins_with("bush_") or asset.begins_with("reed_") or asset.begins_with("grass_mid_") or asset.begins_with("grass_tall_") or asset.begins_with("thick_grass"):
		return &"fresh"
	return &""


static func register_global(owner_id: int, world_pos: Vector2, kind: StringName, sprite: Sprite2D = null, vis_item: CanvasItem = null) -> void:
	if ref != null and is_instance_valid(ref) and kind != &"":
		ref.register_spot(owner_id, world_pos, kind, sprite, vis_item)


static func unregister_global(owner_id: int) -> void:
	if ref != null and is_instance_valid(ref):
		ref.unregister_owner(owner_id)


func register_spot(owner_id: int, world_pos: Vector2, kind: StringName, sprite: Sprite2D = null, vis_item: CanvasItem = null) -> void:
	if kind == &"":
		return
	var cell: Vector2i = _cell_of(world_pos)
	var bucket: Array = _grid.get(cell, []) as Array
	bucket.append({
		"owner": owner_id,
		"pos": world_pos,
		"kind": kind,
		"spr": sprite,
		"vis": vis_item if vis_item != null else sprite,
		"cd_ms": 0,
	})
	_grid[cell] = bucket
	var owned: Array = _owner_cells.get(owner_id, []) as Array
	if cell not in owned:
		owned.append(cell)
		_owner_cells[owner_id] = owned


func unregister_owner(owner_id: int) -> void:
	if not _owner_cells.has(owner_id):
		return
	var owned: Array = _owner_cells[owner_id] as Array
	for cell_v: Variant in owned:
		var cell: Vector2i = cell_v as Vector2i
		if not _grid.has(cell):
			continue
		var bucket: Array = _grid[cell] as Array
		for i: int in range(bucket.size() - 1, -1, -1):
			var rec: Dictionary = bucket[i] as Dictionary
			if int(rec["owner"]) == owner_id:
				bucket.remove_at(i)
		if bucket.is_empty():
			_grid.erase(cell)
	_owner_cells.erase(owner_id)


func get_registered_spot_count() -> int:
	var total: int = 0
	for bucket_v: Variant in _grid.values():
		total += (bucket_v as Array).size()
	return total


func get_active_particle_count() -> int:
	return _active_particle_count


func _cell_of(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x / CELL_SIZE), floori(pos.y / CELL_SIZE))


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var dt: float = minf(delta, 0.05)
	_update_wobbles(dt)
	var had_particles: bool = _active_particle_count > 0
	_update_particles(dt)
	if had_particles or _active_particle_count > 0:
		queue_redraw()

	_poll_acc = fmod(_poll_acc + dt, 60.0)
	if _poll_acc < POLL_STEP:
		return
	var step_dt: float = _poll_acc
	_poll_acc = 0.0
	if _grid.is_empty():
		return

	var player: Node2D = _find_player()
	if player == null:
		return
	var ppos: Vector2 = player.global_position
	if _last_player_pos == Vector2.INF:
		_last_player_pos = ppos
		return
	var move_vec: Vector2 = ppos - _last_player_pos
	_last_player_pos = ppos
	var speed: float = move_vec.length() / maxf(0.01, step_dt)
	if speed < 18.0:
		return

	var is_rolling: bool = false
	var sm: Variant = player.get("state_machine")
	if sm != null and sm is Object and (sm as Object).has_method("is_in"):
		is_rolling = bool((sm as Object).call("is_in", &"Roll"))
	var move_dir: Vector2 = move_vec.normalized()
	check_motion_at(ppos, move_dir, is_rolling, true)


func check_motion_at(world_pos: Vector2, move_dir: Vector2, is_rolling: bool = false, play_sfx: bool = true) -> int:
	if not _is_high_quality():
		return 0
	var dir_n: Vector2 = move_dir.normalized() if move_dir.length_squared() > 0.0001 else Vector2.RIGHT
	var now_ms: int = Time.get_ticks_msec()
	var rad_sq: float = ROLL_RADIUS_SQ if is_rolling else WALK_RADIUS_SQ
	var cd_ms: int = ROLL_COOLDOWN_MS if is_rolling else WALK_COOLDOWN_MS
	var c0: Vector2i = _cell_of(world_pos)
	var triggered: int = 0
	var sfx_kind: StringName = &""

	for cy: int in range(c0.y - 1, c0.y + 2):
		for cx: int in range(c0.x - 1, c0.x + 2):
			var key: Vector2i = Vector2i(cx, cy)
			if not _grid.has(key):
				continue
			var bucket: Array = _grid[key] as Array
			for rec_v: Variant in bucket:
				var rec: Dictionary = rec_v as Dictionary
				if now_ms < int(rec["cd_ms"]):
					continue
				var vis_v: Variant = rec["vis"]
				if vis_v != null:
					if not is_instance_valid(vis_v):
						continue
					var vis_ci: CanvasItem = vis_v as CanvasItem
					if vis_ci == null or not vis_ci.visible or (vis_ci.is_inside_tree() and not vis_ci.is_visible_in_tree()):
						continue
				var spr_v: Variant = rec["spr"]
				var spr: Sprite2D = null
				if spr_v != null:
					if not is_instance_valid(spr_v):
						continue
					spr = spr_v as Sprite2D
					if spr == null or not spr.visible or (spr.is_inside_tree() and not spr.is_visible_in_tree()):
						continue
				var spos: Vector2 = rec["pos"] as Vector2
				if spos.distance_squared_to(world_pos) > rad_sq:
					continue
				rec["cd_ms"] = now_ms + cd_ms
				triggered += 1
				var kind: StringName = rec["kind"] as StringName
				if sfx_kind == &"":
					sfx_kind = kind
				if spr != null:
					_start_wobble(spr, dir_n, is_rolling)
				_spawn_rustle_particles(spos, dir_n, kind, is_rolling)
				if triggered >= 3:
					break
			if triggered >= 3:
				break

	if play_sfx and triggered > 0 and now_ms - _last_sfx_ms >= SFX_COOLDOWN_MS:
		_last_sfx_ms = now_ms
		_play_rustle_sfx(sfx_kind, is_rolling)
	if triggered > 0:
		queue_redraw()
	return triggered


func _start_wobble(spr: Sprite2D, move_dir: Vector2, is_rolling: bool) -> void:
	var push_sign: float = 1.0 if move_dir.x >= 0.0 else -1.0
	var amp: float = (0.24 if is_rolling else 0.14) * push_sign
	for w: Dictionary in _wobbles:
		if w["spr"] == spr:
			w["t"] = 0.0
			w["amp"] = amp
			return
	if _wobbles.size() >= MAX_WOBBLES:
		var oldest: Dictionary = _wobbles.pop_front() as Dictionary
		var ospr_v: Variant = oldest["spr"]
		if ospr_v != null and is_instance_valid(ospr_v):
			(ospr_v as Sprite2D).skew = 0.0
	_wobbles.append({"spr": spr, "t": 0.0, "amp": amp})


func _update_wobbles(dt: float) -> void:
	for i: int in range(_wobbles.size() - 1, -1, -1):
		var w: Dictionary = _wobbles[i]
		var spr_v: Variant = w["spr"]
		if spr_v == null or not is_instance_valid(spr_v):
			_wobbles.remove_at(i)
			continue
		var spr: Sprite2D = spr_v as Sprite2D
		var t: float = float(w["t"]) + dt
		w["t"] = t
		if t >= WOBBLE_DURATION:
			spr.skew = 0.0
			_wobbles.remove_at(i)
		else:
			var p: float = t / WOBBLE_DURATION
			spr.skew = float(w["amp"]) * sin(p * PI * 2.5) * (1.0 - p)


func _spawn_rustle_particles(origin: Vector2, move_dir: Vector2, kind: StringName, is_rolling: bool) -> void:
	_ensure_particle_pool()
	var colors: Array[Color] = _palette_for_kind(kind)
	var cnt: int = 5 if is_rolling else 3
	var boost: float = 1.35 if is_rolling else 1.0
	var sz_val: float = 2.0 if (kind == &"dry" or kind == &"flower") else 1.0
	for i: int in cnt:
		var pt: Dictionary = _particles[_particle_cursor]
		_particle_cursor = (_particle_cursor + 1) % MAX_PARTICLES
		if not bool(pt["active"]):
			_active_particle_count += 1
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		pt["active"] = true
		pt["x"] = origin.x + _rng.randf_range(-5.0, 5.0)
		pt["y"] = origin.y - _rng.randf_range(3.0, 9.0)
		pt["vx"] = (move_dir.x * _rng.randf_range(6.0, 14.0) + side * _rng.randf_range(8.0, 18.0)) * boost
		pt["vy"] = -_rng.randf_range(14.0, 26.0) * boost
		pt["age"] = 0.0
		pt["life"] = _rng.randf_range(0.38, 0.62)
		pt["ph"] = _rng.randf_range(0.0, TAU)
		pt["col"] = colors[i % colors.size()]
		pt["sz"] = sz_val
		pt["kind"] = kind


func _palette_for_kind(kind: StringName) -> Array[Color]:
	match kind:
		&"flower":
			return PALETTE_FLOWER
		&"dry":
			return PALETTE_DRY
		&"pine":
			return PALETTE_PINE
		&"wet":
			return PALETTE_WET
		_:
			return PALETTE_FRESH


func _play_rustle_sfx(kind: StringName, is_rolling: bool) -> void:
	if AudioService.ref == null or AudioServer.get_driver_name() == "Dummy":
		return
	var sfx_id: StringName = &"foliage_rustle_fresh"
	if kind == &"dry" or kind == &"pine":
		sfx_id = &"foliage_rustle_dry"
	elif kind == &"wet":
		sfx_id = &"foliage_rustle_wet"
	AudioService.ref.play_sfx_id(sfx_id, &"SFX", -11.5 if is_rolling else -15.5, _rng.randf_range(0.92, 1.10))


func _update_particles(dt: float) -> void:
	if _active_particle_count <= 0:
		return
	for i: int in _particles.size():
		var pt: Dictionary = _particles[i]
		if not bool(pt["active"]):
			continue
		var age: float = float(pt["age"]) + dt
		if age >= float(pt["life"]):
			pt["active"] = false
			_active_particle_count = maxi(0, _active_particle_count - 1)
			continue
		pt["age"] = age
		var kind: StringName = pt["kind"] as StringName
		var is_light: bool = (kind == &"dry" or kind == &"flower")
		var grav: float = 34.0 if is_light else 52.0
		var base_drag: float = 0.92 if is_light else 0.95
		var drag: float = pow(base_drag, dt * 60.0)
		var flutter: float = sin(age * 11.0 + float(pt["ph"])) * (14.0 if is_light else 4.0)
		var vx: float = float(pt["vx"]) * drag
		var vy: float = float(pt["vy"]) + grav * dt
		pt["vx"] = vx
		pt["vy"] = vy
		pt["x"] = float(pt["x"]) + (vx + flutter) * dt
		pt["y"] = float(pt["y"]) + vy * dt


func _draw() -> void:
	if _active_particle_count <= 0:
		return
	for pt: Dictionary in _particles:
		if not bool(pt["active"]):
			continue
		var p: float = clampf(float(pt["age"]) / maxf(0.01, float(pt["life"])), 0.0, 1.0)
		var c: Color = pt["col"] as Color
		var a: float = (1.0 - p * p) * c.a
		var sz: float = float(pt["sz"])
		var px: float = roundf(float(pt["x"]))
		var py: float = roundf(float(pt["y"]))
		draw_rect(Rect2(px, py, sz, 1.0), Color(c.r, c.g, c.b, a))


func _find_player() -> Node2D:
	if SceneService.ref != null:
		var p: Node2D = SceneService.ref.get_current_player()
		if p != null and is_instance_valid(p):
			return p
	if is_inside_tree():
		return get_tree().get_first_node_in_group(&"player") as Node2D
	return null

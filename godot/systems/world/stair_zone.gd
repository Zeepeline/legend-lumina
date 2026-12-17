class_name StairZone
extends Area2D
## Zona interaktif anak tangga 2D top-down untuk Arka & NPC:
## 1) Pixel Step-Hop (-1..-2 px bulat pada visual karakter + bayangan kaki mengecil, kamera tetap mulus).
## 2) Asymmetric Stair Pace (mendaki lebih berat ~0.78x dengan ayunan kaki aktif 1.15x; turun ringan ~0.96x).
## 3) Per-Rung Footstep Audio ber-pitch naik saat mendaki & turun saat menuruni tangga + debu pijakan piksel.
## 4) Ambient Depth Shadow di kaki tangga & garis kilau bibir anak tangga teratas (statis 0 redraw/frame).

## Peta aktor aktif: instance_id (int) -> Array[StairZone]
static var _active_zones_by_actor: Dictionary = {}

@export var tread_size: Vector2 = Vector2(30.0, 28.0):
	set(v):
		tread_size = Vector2(maxf(8.0, v.x), maxf(8.0, v.y))
		_sync_collision_shape()
		queue_redraw()

@export var rung_count: int = 4:
	set(v):
		rung_count = maxi(2, v)
		queue_redraw()

@export var surface_type: StringName = &"wood"
@export var up_direction: Vector2 = Vector2.UP
@export var climb_speed_mult: float = 0.78
@export var descend_speed_mult: float = 0.96
@export var hop_pixels: float = 2.0

## Data pelacakan per aktor di dalam zona ini: instance_id (int) -> Dictionary
var _tracked: Dictionary = {}
var _stale_ids: Array[int] = []
var _step_alt: bool = false
var _last_step_pitch: float = 1.0
var _step_trigger_count: int = 0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2 | 8
	monitoring = true
	monitorable = false
	z_index = -1
	process_physics_priority = 12
	_ensure_collision_node()
	_sync_collision_shape()
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)
	set_physics_process(false)
	queue_redraw()


func _exit_tree() -> void:
	for aid_v: Variant in _tracked.keys().duplicate():
		var aid: int = int(aid_v)
		var entry: Dictionary = _tracked[aid] as Dictionary
		var actor_v: Variant = entry.get("actor", null)
		if actor_v != null and is_instance_valid(actor_v):
			var actor: Node2D = actor_v as Node2D
			if actor != null:
				_reset_actor_visuals(actor)
		_unregister_actor_zone(aid, self)
	_tracked.clear()
	_stale_ids.clear()
	if body_entered.is_connected(_on_body_entered):
		body_entered.disconnect(_on_body_entered)
	if body_exited.is_connected(_on_body_exited):
		body_exited.disconnect(_on_body_exited)


func configure(p_tread_size: Vector2, p_rungs: int, p_surface: StringName = &"wood", p_hop_px: float = 2.0) -> void:
	tread_size = p_tread_size
	rung_count = maxi(2, p_rungs)
	surface_type = p_surface
	hop_pixels = p_hop_px
	_ensure_collision_node()
	_sync_collision_shape()
	queue_redraw()


static func is_actor_on_stairs(actor: Node2D) -> bool:
	if actor == null or not is_instance_valid(actor):
		return false
	var aid: int = actor.get_instance_id()
	if not _active_zones_by_actor.has(aid):
		return false
	var arr: Array = _active_zones_by_actor[aid] as Array
	return not arr.is_empty()


static func active_zone_for(actor: Node2D) -> StairZone:
	if actor == null or not is_instance_valid(actor):
		return null
	var aid: int = actor.get_instance_id()
	if not _active_zones_by_actor.has(aid):
		return null
	var arr: Array = _active_zones_by_actor[aid] as Array
	for i: int in range(arr.size() - 1, -1, -1):
		var z_v: Variant = arr[i]
		if z_v == null or not is_instance_valid(z_v):
			continue
		var z: StairZone = z_v as StairZone
		if z != null and z.is_inside_tree():
			return z
	return null


static func get_pace_multiplier(actor: Node2D, move_dir: Vector2) -> float:
	var zone: StairZone = active_zone_for(actor)
	if zone == null or move_dir.length_squared() <= 0.001:
		return 1.0
	return zone.compute_pace_multiplier(move_dir)


func compute_pace_multiplier(move_dir: Vector2) -> float:
	if move_dir.length_squared() <= 0.001:
		return 1.0
	var dir_n: Vector2 = move_dir.normalized()
	var up_n: Vector2 = up_direction.normalized() if up_direction.length_squared() > 0.001 else Vector2.UP
	var align: float = dir_n.dot(up_n)
	if align > 0.20:
		return lerpf(1.0, climb_speed_mult, clampf((align - 0.20) / 0.80, 0.0, 1.0))
	if align < -0.20:
		return lerpf(1.0, descend_speed_mult, clampf((-align - 0.20) / 0.80, 0.0, 1.0))
	return 1.0


func compute_rung_index(local_y: float) -> int:
	var half_h: float = maxf(4.0, tread_size.y * 0.5)
	var u: float = clampf((local_y + half_h) / (half_h * 2.0), 0.0, 0.9999)
	return clampi(int(floorf(u * float(rung_count))), 0, rung_count - 1)


func compute_hop_offset_px(local_y: float, moving_speed: float) -> float:
	if moving_speed <= 4.0:
		return 0.0
	var half_h: float = maxf(4.0, tread_size.y * 0.5)
	if local_y < -half_h or local_y > half_h:
		return 0.0
	var u: float = clampf((local_y + half_h) / (half_h * 2.0), 0.0, 1.0) * float(rung_count)
	var frac: float = u - floorf(u)
	var arch: float = sin(frac * PI)
	var weight: float = clampf((moving_speed - 4.0) / 28.0, 0.35, 1.0)
	return -roundf(arch * hop_pixels * weight)


func get_last_step_pitch() -> float:
	return _last_step_pitch


func get_step_trigger_count() -> int:
	return _step_trigger_count


func _ensure_collision_node() -> void:
	var cs: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs == null:
		cs = CollisionShape2D.new()
		cs.name = "CollisionShape2D"
		var rs: RectangleShape2D = RectangleShape2D.new()
		rs.size = tread_size
		cs.shape = rs
		add_child(cs)


func _sync_collision_shape() -> void:
	var cs: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs == null:
		return
	var rs: RectangleShape2D = cs.shape as RectangleShape2D
	if rs == null:
		rs = RectangleShape2D.new()
		cs.shape = rs
	rs.size = tread_size


func _on_body_entered(body: Node2D) -> void:
	if body == null or not (body is CharacterBody2D):
		return
	var aid: int = body.get_instance_id()
	var local_pos: Vector2 = to_local(body.global_position)
	_tracked[aid] = {
		"actor": body,
		"last_pos": body.global_position,
		"last_rung": compute_rung_index(local_pos.y),
		"hop_y": 0.0,
	}
	_register_actor_zone(aid, self)
	set_physics_process(true)


func _on_body_exited(body: Node2D) -> void:
	if body == null:
		return
	var aid: int = body.get_instance_id()
	if _tracked.has(aid):
		_tracked.erase(aid)
	_unregister_actor_zone(aid, self)
	if is_instance_valid(body) and not is_actor_on_stairs(body):
		_reset_actor_visuals(body)
	if _tracked.is_empty():
		set_physics_process(false)


static func _register_actor_zone(aid: int, zone: StairZone) -> void:
	var arr: Array = _active_zones_by_actor.get(aid, []) as Array
	if not arr.has(zone):
		arr.append(zone)
	_active_zones_by_actor[aid] = arr


static func _unregister_actor_zone(aid: int, zone: StairZone) -> void:
	if not _active_zones_by_actor.has(aid):
		return
	var arr: Array = _active_zones_by_actor[aid] as Array
	arr.erase(zone)
	if arr.is_empty():
		_active_zones_by_actor.erase(aid)
	else:
		_active_zones_by_actor[aid] = arr


func _physics_process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if _tracked.is_empty():
		set_physics_process(false)
		return
	var safe_dt: float = maxf(0.001, delta)
	_stale_ids.clear()
	for aid_v: Variant in _tracked.keys():
		var aid: int = int(aid_v)
		var entry: Dictionary = _tracked[aid] as Dictionary
		var actor_v: Variant = entry.get("actor", null)
		if actor_v == null or not is_instance_valid(actor_v):
			_stale_ids.append(aid)
			continue
		var actor: CharacterBody2D = actor_v as CharacterBody2D
		if actor == null or not actor.is_inside_tree():
			_stale_ids.append(aid)
			continue
		if active_zone_for(actor) != self:
			continue

		var prev_pos: Vector2 = entry["last_pos"] as Vector2
		var cur_pos: Vector2 = actor.global_position
		var frame_delta: Vector2 = cur_pos - prev_pos
		entry["last_pos"] = cur_pos

		var move_vec: Vector2 = frame_delta / safe_dt
		if actor.velocity.length_squared() > move_vec.length_squared():
			move_vec = actor.velocity

		var up_n: Vector2 = up_direction.normalized() if up_direction.length_squared() > 0.001 else Vector2.UP
		var stair_speed: float = absf(move_vec.dot(up_n))
		var total_speed: float = move_vec.length()
		var local_pos: Vector2 = to_local(cur_pos)

		# Tahan penghitung langkah tanah biasa agar hanya bunyi per-anak-tangga yang aktif
		if stair_speed > 6.0 and actor.is_in_group(&"player"):
			actor.set(&"_footstep_distance", 0.0)

		var target_hop: float = compute_hop_offset_px(local_pos.y, stair_speed)
		var prev_hop: float = float(entry.get("hop_y", 0.0))
		var cur_hop: float = target_hop
		if stair_speed <= 4.0 and absf(prev_hop) > 0.01:
			cur_hop = move_toward(prev_hop, 0.0, 24.0 * safe_dt)
			if absf(cur_hop) < 0.45:
				cur_hop = 0.0
			else:
				cur_hop = roundf(cur_hop)
		entry["hop_y"] = cur_hop

		var climbing_up: bool = move_vec.dot(up_n) > 4.0
		var descending: bool = move_vec.dot(up_n) < -4.0
		var anim_rate: float = 1.0
		if total_speed > 6.0:
			if climbing_up:
				anim_rate = 1.16
			elif descending:
				anim_rate = 1.06

		_apply_actor_visuals(actor, cur_hop, anim_rate, total_speed > 6.0)

		var cur_rung: int = compute_rung_index(local_pos.y)
		var prev_rung: int = int(entry.get("last_rung", cur_rung))
		if cur_rung != prev_rung:
			entry["last_rung"] = cur_rung
			if stair_speed > 4.0:
				_trigger_rung_step(actor, cur_rung, cur_rung < prev_rung)

	for sid: int in _stale_ids:
		_tracked.erase(sid)
		_unregister_actor_zone(sid, self)
	_stale_ids.clear()
	if _tracked.is_empty():
		set_physics_process(false)


func _trigger_rung_step(actor: CharacterBody2D, rung_idx: int, is_going_up: bool) -> void:
	_step_trigger_count += 1
	_step_alt = not _step_alt
	var denom: float = float(maxi(1, rung_count - 1))
	var pitch: float = 1.0
	if is_going_up:
		var prog_up: float = 1.0 - (float(rung_idx) / denom)
		pitch = lerpf(0.93, 1.11, clampf(prog_up, 0.0, 1.0))
	else:
		var prog_dn: float = float(rung_idx) / denom
		pitch = lerpf(1.08, 0.92, clampf(prog_dn, 0.0, 1.0))
	_last_step_pitch = pitch

	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		if actor.is_in_group(&"player"):
			AudioService.ref.play_footstep_pitched(surface_type, pitch, -11.5)
		else:
			var vp: Viewport = get_viewport()
			var cam: Camera2D = vp.get_camera_2d() if vp != null else null
			if cam != null and cam.global_position.distance_squared_to(actor.global_position) <= 19600.0:
				AudioService.ref.play_footstep_pitched(surface_type, pitch, -21.0)

	_spawn_rung_dust(actor, is_going_up)


func _spawn_rung_dust(actor: Node2D, is_going_up: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if GameStateStore.ref != null and not GameStateStore.ref.visual_quality_high:
		return
	var parent_n: Node = actor.get_parent()
	if parent_n == null:
		return
	var dust: _StairRungDust = _StairRungDust.new()
	var side_x: float = 2.5 if _step_alt else -2.5
	dust.position = actor.global_position + Vector2(side_x, -1.0)
	dust.setup(surface_type, is_going_up, _step_alt)
	parent_n.add_child(dust)


func _apply_actor_visuals(actor: Node2D, hop_y: float, anim_rate: float, is_moving: bool) -> void:
	var hop_abs: float = absf(hop_y)
	var shd: Polygon2D = actor.get_node_or_null("Shadow") as Polygon2D
	if shd != null:
		var sc: float = clampf(1.0 - hop_abs * 0.08, 0.78, 1.0)
		shd.scale = Vector2(sc, sc)

	var spr: AnimatedSprite2D = actor.get_node_or_null("Sprite") as AnimatedSprite2D
	if spr != null:
		spr.position = Vector2(0.0, hop_y)
		if is_moving and spr.visible:
			spr.speed_scale = anim_rate
		elif not is_moving and spr.visible:
			spr.speed_scale = 1.0

	for ch: Node in actor.get_children():
		if ch is PixelKitRig:
			var pkr: PixelKitRig = ch as PixelKitRig
			if pkr.get_child_count() > 0:
				var inner_spr: Sprite2D = pkr.get_child(0) as Sprite2D
				if inner_spr != null:
					inner_spr.offset = Vector2(0.0, hop_y)
			if is_moving and (pkr.current_action == "walk" or pkr.current_action == "run"):
				pkr.playback_speed = anim_rate
			elif not is_moving and pkr.current_action == "idle":
				pkr.playback_speed = 1.0
		elif ch.get_script() != null and ch.name == "PlayerRig":
			ch.set(&"position", Vector2(0.0, hop_y))


func _reset_actor_visuals(actor: Node2D) -> void:
	var shd: Polygon2D = actor.get_node_or_null("Shadow") as Polygon2D
	if shd != null:
		shd.scale = Vector2.ONE
	var spr: AnimatedSprite2D = actor.get_node_or_null("Sprite") as AnimatedSprite2D
	if spr != null:
		spr.position = Vector2.ZERO
		spr.speed_scale = 1.0
	for ch: Node in actor.get_children():
		if ch is PixelKitRig:
			var pkr: PixelKitRig = ch as PixelKitRig
			if pkr.get_child_count() > 0:
				var inner_spr: Sprite2D = pkr.get_child(0) as Sprite2D
				if inner_spr != null:
					inner_spr.offset = Vector2.ZERO
			pkr.playback_speed = 1.0


func _draw() -> void:
	var half_w: float = roundf(tread_size.x * 0.5)
	var half_h: float = roundf(tread_size.y * 0.5)
	# 1) Garis kilau terang tipis di bibir anak tangga paling atas (penanda batas elevasi atas)
	var top_hi: Color = Color(1.0, 0.96, 0.84, 0.30) if surface_type == &"wood" else Color(1.0, 0.98, 0.90, 0.34)
	draw_rect(Rect2(-half_w + 1.0, -half_h, tread_size.x - 2.0, 1.0), top_hi, true)

	# 2) Bayangan samping tipis di dekat pipi kiri & kanan anak tangga (ambient occlusion)
	var side_ao: Color = Color(0.14, 0.09, 0.11, 0.16)
	draw_rect(Rect2(-half_w, -half_h + 1.0, 2.0, tread_size.y - 1.0), side_ao, true)
	draw_rect(Rect2(half_w - 2.0, -half_h + 1.0, 2.0, tread_size.y - 1.0), side_ao, true)

	# 3) Bayangan kedalaman bertingkat di kaki anak tangga terbawah (menancap ke tanah bawah)
	draw_rect(Rect2(-half_w, half_h, tread_size.x, 2.0), Color(0.12, 0.08, 0.10, 0.28), true)
	draw_rect(Rect2(-half_w + 1.0, half_h + 2.0, tread_size.x - 2.0, 2.0), Color(0.12, 0.08, 0.10, 0.15), true)
	draw_rect(Rect2(-half_w + 2.0, half_h + 4.0, tread_size.x - 4.0, 1.0), Color(0.12, 0.08, 0.10, 0.07), true)


class _StairRungDust extends Node2D:
	var _age: float = 0.0
	var _life: float = 0.24
	var _col_main: Color = Color(0.92, 0.84, 0.68, 0.72)
	var _col_dim: Color = Color(0.76, 0.66, 0.50, 0.54)
	var _vx_a: float = -7.0
	var _vx_b: float = 6.0
	var _vy: float = 4.0

	func setup(surface: StringName, going_up: bool, alt: bool) -> void:
		z_index = 1
		if surface == &"stone":
			_col_main = Color(0.95, 0.93, 0.86, 0.72)
			_col_dim = Color(0.80, 0.77, 0.70, 0.52)
		else:
			_col_main = Color(0.93, 0.83, 0.64, 0.76)
			_col_dim = Color(0.76, 0.63, 0.45, 0.56)
		var dir_sign: float = 1.0 if alt else -1.0
		_vx_a = -8.0 * dir_sign
		_vx_b = 5.0 * dir_sign
		_vy = 5.0 if going_up else -4.0

	func _process(delta: float) -> void:
		if not is_finite(delta) or delta <= 0.0:
			return
		_age += delta
		if _age >= _life:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var t: float = clampf(_age / _life, 0.0, 1.0)
		var fade: float = 1.0 - t
		var p1: Vector2 = Vector2(roundf(_vx_a * t), roundf(_vy * t - 2.0 * sin(t * PI)))
		var p2: Vector2 = Vector2(roundf(_vx_b * t), roundf(_vy * 0.6 * t - 1.0))
		draw_rect(Rect2(p1, Vector2(2.0 if t < 0.55 else 1.0, 1.0)), Color(_col_main.r, _col_main.g, _col_main.b, _col_main.a * fade), true)
		draw_rect(Rect2(p2, Vector2(1.0, 1.0)), Color(_col_dim.r, _col_dim.g, _col_dim.b, _col_dim.a * fade), true)

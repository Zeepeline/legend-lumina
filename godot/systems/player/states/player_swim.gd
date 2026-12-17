class_name PlayerSwimState
extends State
## State berenang bebas di sungai/danau/rawa/danau es setelah menonaktifkan kolisi air (layer 8).

const SWIM_SPEED_MULT: float = 0.62
const SPRINT_SWIM_MULT: float = 0.86
const STAMINA_SWIM_DRAIN: float = 1.8
const STAMINA_SPRINT_SWIM_DRAIN: float = 9.0
const RIPPLE_INTERVAL: float = 0.36
const ENTRY_GLIDE_TIME: float = 0.16

var _entry_t: float = 0.0
var _entry_start: Vector2 = Vector2.ZERO
var _entry_target: Vector2 = Vector2.ZERO
var _ripple_t: float = 0.0
var _sprint_exhausted: bool = false


func enter(msg: Dictionary) -> void:
	var p: Player = actor as Player
	if p == null:
		return
	p.mark_safe_land_pos()
	p.set_collision_mask_value(8, false)
	p.velocity = Vector2.ZERO
	_ripple_t = 0.0
	var gs: GameStateStore = GameStateStore.ref
	_sprint_exhausted = gs != null and gs.stamina < 14.0

	var has_target: bool = msg.has("target") and msg["target"] is Vector2
	_entry_start = p.global_position
	_entry_target = msg["target"] as Vector2 if has_target else p.global_position
	_entry_t = ENTRY_GLIDE_TIME if (has_target and _entry_start.distance_to(_entry_target) > 1.0) else 0.0
	if msg.has("dir") and msg["dir"] is Vector2:
		p.update_facing(msg["dir"] as Vector2)

	var swim_y: float = p._pixel_rig.get_swim_water_y() if (p._pixel_rig != null and is_instance_valid(p._pixel_rig)) else 61.0
	p.set_water_visuals(true, swim_y, false)
	p.play_directional_anim("swim_idle", true)
	if not bool(msg.get("silent", false)):
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"swim_splash", &"SFX", -5.0)
		if p.get_parent() != null and DisplayServer.get_name() != "headless":
			FootstepFx.spawn_dash_burst(p.get_parent(), p.global_position + Vector2(0.0, -5.0), p.facing, &"water")


func exit() -> void:
	_entry_t = 0.0
	var p: Player = actor as Player
	if p != null:
		p.velocity = Vector2.ZERO


func physics_update(delta: float) -> void:
	var p: Player = actor as Player
	if p == null:
		return
	var gs: GameStateStore = GameStateStore.ref

	if _entry_t > 0.0:
		_entry_t = maxf(0.0, _entry_t - delta)
		var u: float = 1.0 - (_entry_t / ENTRY_GLIDE_TIME)
		var ease_u: float = 1.0 - pow(1.0 - u, 2.0)
		var next_pos: Vector2 = _entry_start.lerp(_entry_target, ease_u)
		var step_vec: Vector2 = next_pos - p.global_position
		if step_vec.length_squared() > 0.0001:
			if not p.test_move(p.global_transform, step_vec):
				p.global_position = next_pos
			else:
				_entry_t = 0.0
		p.velocity = Vector2.ZERO
		p.set_water_moving(true)
		p.play_directional_anim("swim_move", true)
		return

	if Input.is_action_just_pressed(&"heal") and p.try_heal():
		return
	if Input.is_action_just_pressed(&"interact"):
		if p.try_interact():
			return
		var exit_try: Dictionary = PlayerWaterNav.find_bank_mantle_target(p, p.facing)
		if bool(exit_try.get("ok", false)):
			finished.emit(&"Mantle", {"target": exit_try["target"], "dir": exit_try["dir"]})
			return
	if Input.is_action_just_pressed(&"roll"):
		var roll_exit: Dictionary = PlayerWaterNav.find_bank_mantle_target(p, p.facing)
		if bool(roll_exit.get("ok", false)):
			finished.emit(&"Mantle", {"target": roll_exit["target"], "dir": roll_exit["dir"]})
			return

	var dir: Vector2 = p.get_move_input()
	if dir.length_squared() <= 0.01:
		p.velocity = p.velocity.move_toward(Vector2.ZERO, 240.0 * delta)
		if gs != null and p.stamina_delay <= 0.0:
			gs.regen_stamina(delta, 0.45)
		p.set_water_moving(false)
		p.play_directional_anim("swim_idle", true)
		return

	var dir_n: Vector2 = dir.normalized()
	p.update_facing(dir_n)
	if gs != null:
		if gs.stamina <= 0.5:
			_sprint_exhausted = true
		elif gs.stamina >= 14.0:
			_sprint_exhausted = false
	var wants_sprint: bool = Input.is_action_pressed(&"sprint") and gs != null and not _sprint_exhausted
	if gs != null:
		gs.drain_stamina(delta * (STAMINA_SPRINT_SWIM_DRAIN if wants_sprint else STAMINA_SWIM_DRAIN))
		p.stamina_delay = 0.25

	var spd_mult: float = gs.total_speed_mult() if gs != null else 1.0
	var max_spd: float = p.move_speed * spd_mult * (SPRINT_SWIM_MULT if wants_sprint else SWIM_SPEED_MULT)
	var lookahead: Vector2 = p.global_position + PlayerWaterNav.FOOT_OFFSET + dir_n * 10.0

	if not PlayerWaterNav.is_point_in_water(p, lookahead):
		var mantle: Dictionary = PlayerWaterNav.find_bank_mantle_target(p, dir_n)
		if bool(mantle.get("ok", false)):
			finished.emit(&"Mantle", {"target": mantle["target"], "dir": mantle["dir"]})
			return
		# Geser paralel sepanjang tepi air bila tepian terhalang tebing/pohon/jembatan
		var slide_dir: Vector2 = _find_water_tangent(p, dir_n)
		if slide_dir.length_squared() < 0.01:
			p.velocity = Vector2.ZERO
			p.set_water_moving(false)
			p.play_directional_anim("swim_idle", true)
			return
		dir_n = slide_dir

	var target_vel: Vector2 = dir_n * max_spd
	p.velocity = p.velocity.move_toward(target_vel, 360.0 * delta)
	p.move_and_slide()
	# Cegah merambat keluar ubin air tanpa Mantle
	if not PlayerWaterNav.is_point_in_water(p, p.global_position + PlayerWaterNav.FOOT_OFFSET):
		var safety_mantle: Dictionary = PlayerWaterNav.find_bank_mantle_target(p, dir_n)
		if bool(safety_mantle.get("ok", false)):
			finished.emit(&"Mantle", {"target": safety_mantle["target"], "dir": safety_mantle["dir"]})
			return

	p.set_water_moving(true)
	p.play_directional_anim("swim_move", true)
	_ripple_t += delta
	if _ripple_t >= RIPPLE_INTERVAL:
		_ripple_t = 0.0
		if AudioService.ref != null:
			AudioService.ref.play_footstep(&"water", wants_sprint)


func _find_water_tangent(p: Player, dir_n: Vector2) -> Vector2:
	var cands: Array[Vector2] = []
	if absf(dir_n.x) >= absf(dir_n.y):
		if absf(dir_n.y) > 0.1:
			cands.append(Vector2(0.0, signf(dir_n.y)))
		cands.append(Vector2(0.0, 1.0))
		cands.append(Vector2(0.0, -1.0))
	else:
		if absf(dir_n.x) > 0.1:
			cands.append(Vector2(signf(dir_n.x), 0.0))
		cands.append(Vector2(1.0, 0.0))
		cands.append(Vector2(-1.0, 0.0))
	for c: Vector2 in cands:
		if c.length_squared() < 0.01:
			continue
		var probe: Vector2 = p.global_position + PlayerWaterNav.FOOT_OFFSET + c * 9.0
		if PlayerWaterNav.is_point_in_water(p, probe):
			return c.normalized()
	return Vector2.ZERO

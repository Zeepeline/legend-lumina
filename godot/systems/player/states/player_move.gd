class_name PlayerMoveState
extends State

var _sprint_exhausted: bool = false
var _water_push_t: float = 0.0
var _was_sprinting: bool = false
var _prev_dir: Vector2 = Vector2.ZERO
var _wisp_cd: float = 0.0
var _skid_cd: float = 0.0


func enter(_msg: Dictionary) -> void:
	_water_push_t = 0.0
	_was_sprinting = false
	_prev_dir = Vector2.ZERO
	_wisp_cd = 0.0
	_skid_cd = 0.0
	var p: Player = actor as Player
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and gs.stamina >= 14.0:
		_sprint_exhausted = false
	if p.attack_hold_time >= 0.12 and p._pixel_rig != null and is_instance_valid(p._pixel_rig) and p._pixel_rig.has_action("windup"):
		p._pixel_rig.face_vec(p.facing)
		p._pixel_rig.playback_speed = 1.0
		p._pixel_rig.play_until("windup", 9, 6)
	else:
		p.play_directional_anim("walk", true)


func physics_update(delta: float) -> void:
	var p: Player = actor as Player
	if DialogueBox.ref != null and DialogueBox.ref.visible:
		finished.emit(&"Locked", {})
		return
	var gs: GameStateStore = GameStateStore.ref
	if Input.is_action_just_pressed(&"interact"):
		if p.try_interact() or p.try_enter_water(p.facing):
			return
	if Input.is_action_just_pressed(&"heal") and p.try_heal():
		return
	if Input.is_action_just_pressed(&"cycle_skill"):
		p.try_cycle_skill()
	if Input.is_action_just_pressed(&"skill") and p.try_cast_skill():
		return
	if (Input.is_action_just_pressed(&"roll") or (Input.is_action_just_pressed(&"sprint") and p.can_sprint_tap_roll())) and p.try_start_roll():
		return
	if Input.is_action_just_pressed(&"attack") and p.try_start_attack():
		return
	var dir: Vector2 = p.get_move_input()
	_wisp_cd = maxf(0.0, _wisp_cd - delta)
	_skid_cd = maxf(0.0, _skid_cd - delta)
	var dir_len_sq: float = dir.length_squared()
	if dir_len_sq <= 0.01:
		if _was_sprinting and _skid_cd <= 0.0 and p.get_parent() != null and _prev_dir.length_squared() > 0.01:
			PlayerFeedbackFx.spawn_skid_dust(p.get_parent(), p.global_position, _prev_dir)
			EnvImpactVfx.spawn_ground_reaction(p.get_parent(), p.global_position, _prev_dir, false)
		_was_sprinting = false
		if gs != null and p.stamina_delay <= 0.0:
			gs.regen_stamina(delta, 0.85)
		finished.emit(&"Idle", {})
		return
	var wants_sprint: bool = Input.is_action_pressed(&"sprint")
	if gs != null:
		if gs.stamina <= 0.5:
			_sprint_exhausted = true
		elif gs.stamina >= 14.0:
			_sprint_exhausted = false
	var sprinting: bool = wants_sprint and gs != null and not _sprint_exhausted and not p.activities.is_careful()
	var dir_len: float = sqrt(dir_len_sq)
	var dir_unit: Vector2 = dir / dir_len
	p.update_facing(dir)
	var is_charging: bool = p.attack_hold_time >= 0.12 and p._pixel_rig != null and is_instance_valid(p._pixel_rig) and p._pixel_rig.has_action("windup")
	var spd_mult: float = gs.total_speed_mult() if gs != null else 1.0
	var stair_mult: float = StairZone.get_pace_multiplier(p, dir)
	var move_factor: float = 0.58 if is_charging else (1.5 if sprinting else 1.0)
	if p.activities.is_careful():
		move_factor *= 0.48
	var target_speed: float = p.move_speed * spd_mult * stair_mult * move_factor
	p.velocity = dir * target_speed
	p.move_and_slide()
	var real_v: Vector2 = p.get_real_velocity()
	var actually_sprinting: bool = sprinting and real_v.length_squared() >= 9.0
	var parent_node: Node = p.get_parent()
	if actually_sprinting and not _was_sprinting and parent_node != null:
		PlayerFeedbackFx.spawn_sprint_burst(parent_node, p.global_position, dir_unit)
		_wisp_cd = 0.12
	elif actually_sprinting and _was_sprinting and _prev_dir.length_squared() > 0.01 and _prev_dir.dot(dir_unit) < -0.35 and _skid_cd <= 0.0 and parent_node != null:
		PlayerFeedbackFx.spawn_skid_dust(parent_node, p.global_position, _prev_dir)
		EnvImpactVfx.spawn_ground_reaction(parent_node, p.global_position, _prev_dir, false)
		_skid_cd = 0.24
	if actually_sprinting and _wisp_cd <= 0.0 and parent_node != null:
		PlayerFeedbackFx.spawn_sprint_wisp(parent_node, p.global_position, dir_unit)
		_wisp_cd = 0.14
	_was_sprinting = actually_sprinting
	_prev_dir = dir_unit
	if actually_sprinting:
		gs.drain_stamina(delta * 7.5)
		p.stamina_delay = 0.30
	elif gs != null and p.stamina_delay <= 0.0:
		gs.regen_stamina(delta, 0.85)
	var desired_fwd_speed: float = target_speed * dir_len
	var blocked_fwd: bool = desired_fwd_speed > 1.0 and real_v.dot(dir_unit) < desired_fwd_speed * 0.42
	if (
		not is_charging
		and blocked_fwd
		and PlayerWaterNav.can_player_start_swim(p)
		and PlayerWaterNav.is_point_in_water(p, p.global_position + PlayerWaterNav.FOOT_OFFSET + dir_unit * 9.0)
	):
		_water_push_t += delta
		if _water_push_t >= 0.22 and p.try_enter_water(dir_unit):
			_water_push_t = 0.0
			return
	else:
		_water_push_t = 0.0
	if is_charging:
		p._pixel_rig.face_vec(p.facing)
		p._pixel_rig.playback_speed = 1.0
		p._pixel_rig.play_until("windup", 9, 6)
	else:
		p.activities.locomotion(p, true, actually_sprinting, delta)

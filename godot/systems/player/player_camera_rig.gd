class_name PlayerCameraRig
extends RefCounted
## Rig kamera 2D untuk pemain: trauma-based screen shake real-time (tahan HitStop),
## directional recoil punch, dan look-ahead independen frame-rate (1 - exp(-rate * dt)).

const PAUSE_GAP_USEC: int = 250_000

var trauma: float = 0.0
var trauma_decay: float = 2.8
var max_shake_offset: Vector2 = Vector2(7.0, 5.5)
var look_ahead_offset: Vector2 = Vector2.ZERO
var punch_offset: Vector2 = Vector2.ZERO

var _punch_decay: float = 16.0
var _phase_t: float = 0.0
var _last_usec: int = 0
var _was_paused: bool = false
var _last_shake_offset: Vector2 = Vector2.ZERO


func add_trauma(amount: float, decay_rate: float = 2.8) -> void:
	if not is_finite(amount):
		return
	var add_val: float = maxf(0.0, amount)
	if add_val <= 0.0:
		return
	var was_active: bool = trauma > 0.0
	if not was_active and _last_usec == 0:
		_last_usec = Time.get_ticks_usec()
	trauma = minf(trauma + add_val, 1.0)
	if is_finite(decay_rate) and decay_rate > 0.0:
		if was_active:
			trauma_decay = minf(trauma_decay, decay_rate)
		else:
			trauma_decay = decay_rate


func apply_legacy_shake(intensity: float, duration: float) -> void:
	if not is_finite(intensity) or not is_finite(duration) or intensity <= 0.0 or duration <= 0.0:
		return
	var target_trauma: float = clampf(intensity / 5.5, 0.14, 1.0)
	var target_dur: float = maxf(duration * 1.45, 0.12)
	var decay: float = target_trauma / target_dur
	add_trauma(target_trauma, decay)


func punch(dir: Vector2, amount: float = 3.0, decay_rate: float = 16.0) -> void:
	if not dir.is_finite() or not is_finite(amount) or dir.length_squared() < 0.0001:
		return
	var clamped_amt: float = clampf(amount, 0.0, 8.0)
	if clamped_amt <= 0.0:
		return
	if not punch_offset.is_finite():
		punch_offset = Vector2.ZERO
	punch_offset = (punch_offset + dir.normalized() * clamped_amt).limit_length(9.0)
	if is_finite(decay_rate) and decay_rate > 0.0:
		_punch_decay = decay_rate


func sync_pause_clock(is_paused: bool = true) -> void:
	_last_usec = Time.get_ticks_usec()
	_was_paused = is_paused


func clear_impulse(reset_look_ahead: bool = false) -> void:
	trauma = 0.0
	trauma_decay = 2.8
	punch_offset = Vector2.ZERO
	_punch_decay = 16.0
	_phase_t = 0.0
	_last_shake_offset = Vector2.ZERO
	_last_usec = Time.get_ticks_usec()
	if reset_look_ahead:
		look_ahead_offset = Vector2.ZERO


func step(
	dt: float,
	velocity: Vector2,
	facing: Vector2,
	aim_mode: StringName,
	is_indoor: bool,
	shake_strength: float,
	look_ahead_enabled: bool,
	real_dt_override: float = -1.0,
	is_paused: bool = false
) -> Vector2:
	var safe_dt: float = maxf(0.0, dt) if is_finite(dt) else 0.0
	var safe_vel: Vector2 = velocity if velocity.is_finite() else Vector2.ZERO
	var safe_facing: Vector2 = facing if facing.is_finite() else Vector2.ZERO
	var safe_shake_str: float = shake_strength if is_finite(shake_strength) else 1.0
	var safe_override: float = real_dt_override if is_finite(real_dt_override) else -1.0
	if not look_ahead_offset.is_finite():
		look_ahead_offset = Vector2.ZERO
	if not punch_offset.is_finite():
		punch_offset = Vector2.ZERO
	if not is_finite(trauma):
		trauma = 0.0

	var real_dt: float = 0.0
	if safe_override >= 0.0:
		real_dt = safe_override
		_was_paused = is_paused
	else:
		var now_usec: int = Time.get_ticks_usec()
		var elapsed_usec: int = (now_usec - _last_usec) if _last_usec > 0 else -1
		if is_paused or _was_paused or _last_usec <= 0 or elapsed_usec < 0 or elapsed_usec > PAUSE_GAP_USEC:
			real_dt = 0.0
		else:
			real_dt = minf(float(elapsed_usec) / 1_000_000.0, 0.05)
		_last_usec = now_usec
		_was_paused = is_paused

	var goal: Vector2 = Vector2.ZERO
	if look_ahead_enabled and aim_mode != &"locked":
		var indoor_mult: float = 0.45 if is_indoor else 1.0
		var face_dir: Vector2 = safe_facing.normalized() if safe_facing.length_squared() > 0.0001 else Vector2.ZERO
		if aim_mode == &"ranged_aim":
			goal = face_dir * (24.0 * indoor_mult)
		elif aim_mode == &"melee_charge":
			goal = face_dir * (14.0 * indoor_mult)
		else:
			var speed: float = safe_vel.length()
			if speed > 14.0:
				var speed_ratio: float = clampf(speed / 145.0, 0.35, 1.0)
				goal = (safe_vel / speed) * (18.0 * speed_ratio) * indoor_mult

	var rate: float = 5.2 if goal.length_squared() > 0.5 else 3.0
	var t_la: float = 1.0 - exp(-rate * safe_dt)
	look_ahead_offset = look_ahead_offset.lerp(goal, t_la)
	if goal == Vector2.ZERO and look_ahead_offset.length_squared() < 0.1225:
		look_ahead_offset = Vector2.ZERO

	if punch_offset.length_squared() > 0.0:
		var t_p: float = 1.0 - exp(-_punch_decay * maxf(0.0, real_dt))
		punch_offset = punch_offset.lerp(Vector2.ZERO, t_p)
		if punch_offset.length_squared() < 0.04:
			punch_offset = Vector2.ZERO

	var str_clamped: float = clampf(safe_shake_str, 0.0, 1.0)
	var shake_vec: Vector2 = Vector2.ZERO
	if trauma > 0.0:
		trauma = maxf(0.0, trauma - trauma_decay * maxf(0.0, real_dt))
		_phase_t = fmod(_phase_t + maxf(0.0, real_dt) * 34.0, TAU * 100.0)
		var s: float = trauma * trauma * str_clamped
		if s > 0.0:
			shake_vec = Vector2(
				sin(_phase_t * 1.7 + 0.3),
				sin(_phase_t * 2.3 + 1.1)
			) * max_shake_offset * s
	_last_shake_offset = shake_vec

	var total: Vector2 = look_ahead_offset + punch_offset * str_clamped + shake_vec
	if (trauma * str_clamped) <= 0.001 and (punch_offset.length_squared() * str_clamped * str_clamped) < 0.05:
		return Vector2(roundf(total.x), roundf(total.y))
	return total


func reset() -> void:
	trauma = 0.0
	trauma_decay = 2.8
	look_ahead_offset = Vector2.ZERO
	punch_offset = Vector2.ZERO
	_punch_decay = 16.0
	_phase_t = 0.0
	_last_usec = 0
	_was_paused = false
	_last_shake_offset = Vector2.ZERO


func get_shake_offset_only() -> Vector2:
	return _last_shake_offset


func get_look_ahead_offset() -> Vector2:
	return look_ahead_offset

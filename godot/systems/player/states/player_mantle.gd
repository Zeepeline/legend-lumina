class_name PlayerMantleState
extends State
## State menggapai & memanjat naik ke tepi sungai dari posisi berenang (`climb_bank`).

const MANTLE_DURATION: float = 0.50

var _elapsed: float = 0.0
var _start_pos: Vector2 = Vector2.ZERO
var _target_pos: Vector2 = Vector2.ZERO
var _climb_dir: Vector2 = Vector2.DOWN
var _base_water_y: float = 61.0
var _finished_climb: bool = false


func enter(msg: Dictionary) -> void:
	var p: Player = actor as Player
	if p == null:
		return
	_elapsed = 0.0
	_finished_climb = false
	_start_pos = p.global_position
	_target_pos = msg.get("target", p.global_position) as Vector2
	_climb_dir = (msg.get("dir", p.facing) as Vector2).normalized()
	if _climb_dir.length_squared() < 0.01:
		_climb_dir = Vector2.DOWN
	p.update_facing(_climb_dir)
	p.velocity = Vector2.ZERO
	p.hurtbox.set_invulnerable(true)
	_base_water_y = p._pixel_rig.get_swim_water_y() if (p._pixel_rig != null and is_instance_valid(p._pixel_rig)) else 61.0
	p.set_water_visuals(true, _base_water_y, false)
	if p.get_pixel_rig() != null and p.get_pixel_rig().get_v2_visual() != null:
		p.get_pixel_rig().playback_speed = 0.0
		p.get_pixel_rig().face_vec(_climb_dir)
		p.get_pixel_rig().restart("jelajah_tepi")
	else:
		p.play_directional_anim("climb_bank", true)
	if p.get_parent() != null and DisplayServer.get_name() != "headless":
		FootstepFx.spawn_dash_burst(p.get_parent(), p.global_position + Vector2(0.0, -4.0), _climb_dir, &"water")
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"mantle_climb", &"SFX", -5.0)


func exit() -> void:
	var p: Player = actor as Player
	if p == null:
		return
	p.set_water_rig_lift(0.0)
	if p.get_pixel_rig() != null:
		p.get_pixel_rig().playback_speed = 1.0
	if p.invuln_timer <= 0.0 and p.hurtbox != null:
		p.hurtbox.set_invulnerable(false)
	if not _finished_climb and p.state_machine != null:
		# Jika diinterupsi (mis. mati saat naik), kembalikan collision mask & posisi rig
		p.exit_water_state_safely()


func physics_update(delta: float) -> void:
	var p: Player = actor as Player
	if p == null:
		return
	_elapsed += delta
	var u: float = clampf(_elapsed / MANTLE_DURATION, 0.0, 1.0)

	if p.get_pixel_rig() != null and p.get_pixel_rig().get_v2_visual() != null:
		p.get_pixel_rig().get_v2_visual().seek_activity(int(u * 44.0))
	var move_u: float = 0.0
	var lift_y: float = 0.0
	if u < 0.25:
		move_u = (u / 0.25) * 0.18
		p.set_water_visuals(true, _base_water_y, false)
	elif u < 0.65:
		var m_u: float = (u - 0.25) / 0.40
		var smooth_m: float = m_u * m_u * (3.0 - 2.0 * m_u)
		move_u = lerpf(0.18, 0.82, smooth_m)
		lift_y = -3.0 * sin(m_u * PI)
		var clip_y: float = lerpf(_base_water_y, 88.0, smooth_m)
		p.set_water_visuals(true, clip_y, false)
	else:
		var s_u: float = (u - 0.65) / 0.35
		move_u = lerpf(0.82, 1.0, s_u)
		p.set_water_visuals(false, 88.0, false)

	p.global_position = _start_pos.lerp(_target_pos, move_u)
	p.set_water_rig_lift(lift_y)

	if u >= 1.0:
		_finished_climb = true
		p.global_position = _target_pos
		p.set_water_rig_lift(0.0)
		p.exit_water_state_safely()
		p.mark_safe_land_pos()
		if AudioService.ref != null:
			AudioService.ref.play_footstep(p._surface_underfoot(), false)
		var dir_in: Vector2 = p.get_move_input()
		if dir_in.length_squared() > 0.01:
			finished.emit(&"Move", {})
		else:
			finished.emit(&"Idle", {})
			p.activities.land_on_bank(p)

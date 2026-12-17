class_name PlayerRollState
extends State

const ROLL_DURATION: float = 0.28
const PERFECT_DODGE_GRACE: float = 0.22
const PERFECT_DODGE_COUNTER_CANCEL_TIME: float = 0.12
const AFTERIMAGE_TIMES: Array[float] = [0.03, 0.10, 0.18]

var _elapsed: float = 0.0
var _afterimage_idx: int = 0
var _dir: Vector2 = Vector2.DOWN


func _is_agile_dash_archetype() -> bool:
	if GameStateStore.ref == null:
		return false
	var arch_id: StringName = GameStateStore.ref.active_archetype_id
	return arch_id == &"mist_stalker" or arch_id == &"wind_ranger"


func enter(_msg: Dictionary) -> void:
	var p: Player = actor as Player
	_elapsed = 0.0
	_afterimage_idx = 0
	p._perfect_dodge_used_in_roll = false
	var dir_in: Vector2 = p.get_move_input()
	if dir_in.length_squared() > 0.01:
		p.update_facing(dir_in)
	_dir = p.facing.normalized() if p.facing.length_squared() > 0.001 else Vector2.DOWN
	p.hurtbox.set_invulnerable(true)
	p.sprite.modulate.a = 0.76
	var gs: GameStateStore = GameStateStore.ref
	var spd_mult: float = clampf(gs.total_speed_mult(), 0.9, 1.25) if gs != null else 1.0
	p.velocity = _dir * (p.roll_speed * spd_mult)
	p.play_directional_anim("roll", false)
	if p.has_method(&"punch_camera"):
		p.call(&"punch_camera", _dir, 1.4, 14.0)
	p.spawn_roll_dust()
	p.try_trigger_perfect_dodge()
	if p.get_parent() != null:
		var is_agile_start: bool = _is_agile_dash_archetype()
		PlayerFeedbackFx.spawn_dash_shockwave(p.get_parent(), p.global_position, p.facing, is_agile_start)
		EnvImpactVfx.spawn_dodge_streak(p.get_parent(), p.global_position, p.facing)
		EnvImpactVfx.spawn_ground_reaction(p.get_parent(), p.global_position, -p.facing, false)
		SlashVfx._spawn_combat_light_flash(
			p.get_parent(),
			p.global_position,
			Color(0.75, 0.90, 1.0, 1.0) if is_agile_start else Color(0.45, 0.84, 1.0, 1.0),
			0.52,
			0.82,
			0.10
		)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"roll")
		AudioService.ref.play_footstep(p._surface_underfoot(), true)


func exit() -> void:
	var p: Player = actor as Player
	p.roll_cooldown = 0.22
	if p.get_parent() != null:
		PlayerFeedbackFx.spawn_roll_land_dust(p.get_parent(), p.global_position, p.facing)
		EnvImpactVfx.spawn_ground_reaction(p.get_parent(), p.global_position, p.facing, false)
	if p._perfect_dodge_used_in_roll:
		p.invuln_timer = maxf(p.invuln_timer, PERFECT_DODGE_GRACE)
		if p.hurtbox != null:
			p.hurtbox.grant_grace(PERFECT_DODGE_GRACE)
	if p.invuln_timer <= 0.0:
		p.hurtbox.set_invulnerable(false)
		p.sprite.modulate.a = 1.0
	p.velocity = Vector2.ZERO


func physics_update(delta: float) -> void:
	var p: Player = actor as Player
	_elapsed += delta
	if _elapsed <= 0.14:
		p.try_trigger_perfect_dodge()
	if _afterimage_idx < AFTERIMAGE_TIMES.size() and _elapsed >= AFTERIMAGE_TIMES[_afterimage_idx]:
		var is_agile: bool = _is_agile_dash_archetype()
		PlayerFeedbackFx.spawn_roll_afterimage(p.get_parent(), p.global_position, p.facing, _afterimage_idx, is_agile)
		_afterimage_idx += 1
	p.move_and_slide()
	if p._perfect_dodge_used_in_roll and _elapsed >= PERFECT_DODGE_COUNTER_CANCEL_TIME:
		if p.has_buffered_action(&"attack") or Input.is_action_just_pressed(&"attack"):
			p.consume_buffered_action()
			if p.try_start_attack():
				return
	if _elapsed >= ROLL_DURATION:
		if p.try_execute_buffered_action():
			return
		var dir: Vector2 = p.get_move_input()
		if dir.length_squared() > 0.01:
			finished.emit(&"Move", {})
		else:
			finished.emit(&"Idle", {})

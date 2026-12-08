class_name PlayerRollState
extends State

const ROLL_DURATION: float = 0.28
const AFTERIMAGE_TIMES: Array[float] = [0.03, 0.10, 0.18]

var _elapsed: float = 0.0
var _afterimage_idx: int = 0


func enter(_msg: Dictionary) -> void:
	var p: Player = actor as Player
	_elapsed = 0.0
	_afterimage_idx = 0
	var dir_in: Vector2 = p.get_move_input()
	if dir_in.length_squared() > 0.01:
		p.update_facing(dir_in)
	p.hurtbox.set_invulnerable(true)
	p.sprite.modulate.a = 0.76
	p.velocity = p.facing * p.roll_speed
	p.play_directional_anim("roll", false)
	p.spawn_roll_dust()
	if p.get_parent() != null:
		var is_mist_start: bool = GameStateStore.ref != null and GameStateStore.ref.active_archetype_id == &"mist_stalker"
		PlayerFeedbackFx.spawn_dash_shockwave(p.get_parent(), p.global_position, p.facing, is_mist_start)
		SlashVfx._spawn_combat_light_flash(
			p.get_parent(),
			p.global_position,
			Color(0.75, 0.90, 1.0, 1.0) if is_mist_start else Color(0.45, 0.84, 1.0, 1.0),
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
	if p.invuln_timer <= 0.0:
		p.hurtbox.set_invulnerable(false)
		p.sprite.modulate.a = 1.0
	p.velocity = Vector2.ZERO


func physics_update(delta: float) -> void:
	var p: Player = actor as Player
	_elapsed += delta
	if _afterimage_idx < AFTERIMAGE_TIMES.size() and _elapsed >= AFTERIMAGE_TIMES[_afterimage_idx]:
		var is_mist: bool = GameStateStore.ref != null and GameStateStore.ref.active_archetype_id == &"mist_stalker"
		PlayerFeedbackFx.spawn_roll_afterimage(p.get_parent(), p.global_position, p.facing, _afterimage_idx, is_mist)
		_afterimage_idx += 1
	p.move_and_slide()
	if _elapsed >= ROLL_DURATION:
		if p.try_execute_buffered_action():
			return
		var dir: Vector2 = p.get_move_input()
		if dir.length_squared() > 0.01:
			finished.emit(&"Move", {})
		else:
			finished.emit(&"Idle", {})

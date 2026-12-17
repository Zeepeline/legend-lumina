class_name PlayerDeadState
extends State

var _elapsed: float = 0.0
var _emitted: bool = false


func enter(_msg: Dictionary) -> void:
	var p: Player = actor as Player
	HitStop.cancel()
	p.clear_camera_impulse(true)
	_elapsed = 0.0
	_emitted = false
	p.velocity = Vector2.ZERO
	p.hurtbox.set_invulnerable(true)
	p.deactivate_melee_hitbox()
	p.trigger_hurt_flash(0.0)
	p.sprite.modulate = Color.WHITE
	if p.get_parent() != null:
		PlayerFeedbackFx.spawn_defeat_soul(p.get_parent(), p.global_position + Vector2(0.0, -4.0))
	p.play_directional_anim("dead", false)


func physics_update(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= 1.35 and not _emitted:
		_emitted = true
		if EventsBus.ref != null:
			EventsBus.ref.player_died.emit()

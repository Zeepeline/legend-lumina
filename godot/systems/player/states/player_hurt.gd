class_name PlayerHurtState
extends State

var _elapsed: float = 0.0
const HURT_DURATION: float = 0.24


func enter(_msg: Dictionary) -> void:
	var p: Player = actor as Player
	_elapsed = 0.0
	p.invuln_timer = 0.55
	p.hurtbox.set_invulnerable(true)
	p.velocity = p.pending_knockback
	p.pending_knockback = Vector2.ZERO
	p.trigger_hurt_flash(0.13)
	if p.get_parent() != null:
		PlayerFeedbackFx.spawn_hurt_burst(p.get_parent(), p.global_position + Vector2(0.0, -10.0), p.velocity.normalized())
	p.play_directional_anim("hurt", false)
	p.shake_camera(3.0, 0.12)


func exit() -> void:
	var p: Player = actor as Player
	p.velocity = Vector2.ZERO


func physics_update(delta: float) -> void:
	var p: Player = actor as Player
	_elapsed += delta
	p.velocity = p.velocity.move_toward(Vector2.ZERO, 600.0 * delta)
	p.move_and_slide()
	if _elapsed >= HURT_DURATION:
		if DialogueBox.ref != null and DialogueBox.ref.visible:
			finished.emit(&"Locked", {})
			return
		if p.try_execute_buffered_action():
			return
		finished.emit(&"Idle", {})

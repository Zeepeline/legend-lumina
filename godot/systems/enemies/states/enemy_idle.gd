class_name EnemyIdleState
extends State

var _wander_dir: Vector2 = Vector2.ZERO
var _timer: float = 0.0


func enter(_msg: Dictionary) -> void:
	var e: EnemyBase = actor as EnemyBase
	e.velocity = Vector2.ZERO
	e.set_attack_hitbox(false)
	e.play_anim(&"idle")
	_timer = e.rng.randf_range(2.6, 5.4) if e.has_v2_idle_personality() else e.rng.randf_range(0.6, 1.6)
	_wander_dir = Vector2.ZERO


func exit() -> void:
	var e: EnemyBase = actor as EnemyBase
	if e != null:
		e.cancel_v2_idle_personality()


func physics_update(delta: float) -> void:
	var e: EnemyBase = actor as EnemyBase
	if e.is_waking_golem():
		e.velocity = Vector2.ZERO
		if e.tick_golem_awaken(delta):
			e.trigger_aggro_alert()
			finished.emit(&"Chase", {})
		return

	var player: Node2D = e.find_player()
	if player != null and e.data != null:
		var dist_to_player: float = e.global_position.distance_to(player.global_position)
		if dist_to_player <= e.data.aggro_radius:
			if e.is_sleeping_golem():
				e.face_toward(player.global_position - e.global_position)
				e.start_golem_awaken()
				return
			e.cancel_v2_idle_personality()
			e.trigger_aggro_alert()
			finished.emit(&"Chase", {})
			return

	if e.is_sleeping_golem():
		e.velocity = Vector2.ZERO
		return

	if not (_wander_dir == Vector2.ZERO and e.is_playing_v2_idle_clip()):
		_timer -= delta
	if _timer <= 0.0:
		if _wander_dir == Vector2.ZERO and e.global_position.distance_to(e.home_pos) < 40.0:
			var ang: float = e.rng.randf_range(0.0, TAU)
			_wander_dir = Vector2.from_angle(ang)
			_timer = e.rng.randf_range(0.6, 1.1)
			e.cancel_v2_idle_personality()
			e.face_toward(_wander_dir)
			e.play_anim(&"move")
		else:
			_wander_dir = Vector2.ZERO
			_timer = e.rng.randf_range(2.8, 5.8) if e.has_v2_idle_personality() else e.rng.randf_range(1.0, 2.0)
			e.play_anim(&"idle")

	var spd: float = (e.effective_speed() * 0.45) if e.data != null else 20.0
	if _wander_dir != Vector2.ZERO and spd > 0.0:
		e.velocity = _wander_dir * spd
		e.move_and_slide()
	else:
		e.velocity = Vector2.ZERO
		e.tick_v2_idle_personality(delta)

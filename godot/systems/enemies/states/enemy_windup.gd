class_name EnemyWindupState
extends State

var _timer: float = 0.45


func enter(_msg: Dictionary) -> void:
	var e: EnemyBase = actor as EnemyBase
	if not CombatDirector.request_token(e):
		finished.emit(&"Chase", {})
		return
	e.velocity = Vector2.ZERO
	e.set_attack_hitbox(false)
	e.prepare_attack_pattern()
	_timer = float(e.strike.get("windup", e.data.windup_sec if e.data != null else 0.45))
	var player: Node2D = e.find_player()
	if player != null:
		e.face_toward(e.strike_aim if e.strike_aim != Vector2.ZERO else player.global_position - e.global_position)
	e.strike_aim = Vector2.ZERO
	e.set_telegraph_glow(true)
	e.spawn_attack_telegraph(_timer)
	e.trigger_shroom_water_vfx(&"windup")
	e.play_anim(&"wind")


func exit() -> void:
	var e: EnemyBase = actor as EnemyBase
	e.clear_active_telegraph()
	e.set_telegraph_glow(false)
	e._apply_visual_tint(e.base_tint())


func physics_update(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		finished.emit(&"Chase" if (actor as EnemyBase).strike.has("fake") else &"Attack", {})

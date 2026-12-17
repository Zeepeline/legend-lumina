class_name EnemyAttackState
extends State

const CHAIN_GAP_SEC: float = 0.22

var _elapsed: float = 0.0
var _atk_sec: float = 0.25
var _rec_sec: float = 0.55
var _hit_disabled: bool = false
var _in_recovery: bool = false
var _in_chain_gap: bool = false
var _chain_gap_t: float = 0.0
var _chain_total: int = 1
var _strike_idx: int = 0
var _projectile_fired: bool = false
var _melee_impact_triggered: bool = false


func enter(_msg: Dictionary) -> void:
	var e: EnemyBase = actor as EnemyBase
	_atk_sec = e.get_attack_phase_duration()
	_rec_sec = float(e.strike.get("recover", e.data.recover_sec if e.data != null else 0.55))
	_chain_total = 2 if e.supports_chain_attack() else 1
	_strike_idx = 0
	_in_recovery = false
	_in_chain_gap = false
	_chain_gap_t = 0.0
	_start_strike(e)


func _start_strike(e: EnemyBase) -> void:
	_elapsed = 0.0
	_atk_sec = e.get_attack_phase_duration()
	_hit_disabled = false
	_projectile_fired = false
	_melee_impact_triggered = false
	var is_ranged: bool = e.uses_ranged_attack()
	if is_ranged:
		e.velocity = Vector2.ZERO
		_hit_disabled = true
	else:
		var spd: float = float(e.strike.get("lunge", e.data.lunge_speed if e.data != null else 150.0))
		e.velocity = e.facing * spd
		e.set_attack_hitbox(true)
		e.trigger_melee_boss_special(true)
	e.play_anim(&"atk")


func exit() -> void:
	var e: EnemyBase = actor as EnemyBase
	CombatDirector.release_token(e)
	if e.stagger_broken_timer <= 0.0:
		e.set_punishable(false)
	e.clear_active_telegraph()
	e.set_telegraph_glow(false)
	e.set_attack_hitbox(false)
	var is_ranged: bool = e.uses_ranged_attack()
	if not is_ranged and not _hit_disabled:
		e.trigger_melee_boss_special(false)
	e.strike = {}
	e.velocity = Vector2.ZERO


func physics_update(delta: float) -> void:
	var e: EnemyBase = actor as EnemyBase
	var is_ranged: bool = e.uses_ranged_attack()

	# Jeda singkat antar-hantaman pada serangan berantai 2-hit (Bos Fase 2 & elit)
	if _in_chain_gap:
		_chain_gap_t -= delta
		if _chain_gap_t <= 0.0:
			_in_chain_gap = false
			_strike_idx += 1
			e.clear_active_telegraph()
			e.set_telegraph_glow(false)
			var pl_re: Node2D = e.find_player()
			if pl_re != null:
				e.face_toward(pl_re.global_position - e.global_position)
			_start_strike(e)
		return

	# Fase recovery (+ jendela hukuman "BALAS!" setelah chain atau serangan bos)
	if _in_recovery:
		_elapsed += delta
		var rec_dur: float = _rec_sec * 1.25 if _chain_total >= 2 else _rec_sec
		if _elapsed >= rec_dur:
			e.set_punishable(false)
			finished.emit(&"Chase", {})
		return

	_elapsed += delta
	var rel_delay: float = e.get_ranged_release_delay()
	if is_ranged and not _projectile_fired and _elapsed >= rel_delay and e.hp > 0:
		_projectile_fired = true
		e.fire_ranged_projectile()
	if not is_ranged and not _melee_impact_triggered and _elapsed >= _atk_sec * 0.50 and e.hp > 0:
		_melee_impact_triggered = true
		e.trigger_melee_ground_impact()
	if _elapsed < _atk_sec:
		if e.velocity != Vector2.ZERO:
			e.move_and_slide()
		return

	# Hantaman saat ini tuntas
	if not _hit_disabled:
		_hit_disabled = true
		e.set_attack_hitbox(false)
		e.velocity = Vector2.ZERO
		e.trigger_melee_boss_special(false)

	if _strike_idx + 1 < _chain_total and e.hp > 0:
		_in_chain_gap = true
		_chain_gap_t = CHAIN_GAP_SEC
		var pl_next: Node2D = e.find_player()
		if pl_next != null:
			e.face_toward(pl_next.global_position - e.global_position)
		e.set_telegraph_glow(true)
		e.spawn_attack_telegraph(CHAIN_GAP_SEC, true)
		e.play_anim(&"wind")
		return

	_in_recovery = true
	_elapsed = 0.0
	CombatDirector.release_token(e)
	if _chain_total >= 2 or (e.data != null and e.data.is_boss):
		e.set_punishable(true)
	e.play_anim(&"idle")

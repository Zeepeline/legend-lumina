class_name EnemyHurtState
extends State

var _timer: float = 0.22
var _hurt_elapsed: float = 0.0
var _stagger_pose_held: bool = false
var _weapon_type: String = ""
var _is_heavy: bool = false
var _decel: float = 620.0


func enter(msg: Dictionary) -> void:
	var e: EnemyBase = actor as EnemyBase
	_timer = float(msg.get("duration", 0.22))
	_hurt_elapsed = 0.0
	_stagger_pose_held = false
	if e.stagger_broken_timer > 0.0:
		# Tahan musuh sepanjang durasi GOYAH! agar jendela eksekusi 2.2 dtk utuh.
		_timer = maxf(_timer, clampf(e.stagger_broken_timer, 0.95, 2.2))
	_weapon_type = str(msg.get("weapon_type", ""))
	_is_heavy = bool(msg.get("is_heavy", false))
	_decel = _decel_for_weapon(_weapon_type, _is_heavy)
	CombatDirector.release_token(e)
	e.strike = {}
	e.set_attack_hitbox(false)
	e.velocity = e.pending_knockback
	e.pending_knockback = Vector2.ZERO
	e.play_anim(&"hurt", true)
	e.start_hit_pose(int(msg.get("combo_stage", 1)))


func apply_stagger_break(stagger_dur: float, knockback: Vector2) -> void:
	var e: EnemyBase = actor as EnemyBase
	_timer = maxf(_timer, clampf(stagger_dur, 0.95, 2.2))
	_hurt_elapsed = 0.0
	_stagger_pose_held = false
	_is_heavy = true
	_decel = maxf(_decel, 760.0)
	if knockback.length_squared() > 0.01:
		e.velocity = knockback
	e.play_anim(&"hurt", true)


func exit() -> void:
	var e: EnemyBase = actor as EnemyBase
	if _stagger_pose_held and e._pixel_rig != null and is_instance_valid(e._pixel_rig):
		e._pixel_rig.playback_speed = 1.0
		if e.hp > 0:
			e._pixel_rig.play("idle")
	_stagger_pose_held = false
	e.reset_hit_reaction_visuals()
	e._apply_visual_tint(e.base_tint())
	e.velocity = Vector2.ZERO


func physics_update(delta: float) -> void:
	var e: EnemyBase = actor as EnemyBase
	_timer -= delta
	_hurt_elapsed += delta
	if e.stagger_broken_timer > 0.0:
		# Redam cepat kecepatan ke nol agar musuh terguncang mantap di tempat.
		e.velocity = e.velocity.move_toward(Vector2.ZERO, maxf(_decel, 760.0) * delta)
		if not _stagger_pose_held and e._pixel_rig != null and is_instance_valid(e._pixel_rig) and e._pixel_rig.use_v2_visual:
			var cur_f: int = e._pixel_rig.get_v2_current_frame()
			if _hurt_elapsed >= 0.16 and (cur_f >= 2 or e._pixel_rig.is_v2_action_finished()):
				# Tahan di pose puncak terhuyung/membungkuk (frame 2 V2, bukan frame 0) selama GOYAH!
				var info: Dictionary = e._pixel_rig.get_action_info("hurt")
				var legacy_total: int = maxi(6, int(info.get("frames", 6)))
				var peak_idx: int = maxi(1, roundi(float(legacy_total) * (2.0 / 6.0)))
				e._pixel_rig.hold_frame("hurt", peak_idx)
				_stagger_pose_held = true
	else:
		e.velocity = e.velocity.move_toward(Vector2.ZERO, _decel * delta)
		if _stagger_pose_held:
			_timer = minf(_timer, 0.08)
	e.move_and_slide()
	if _timer <= 0.0:
		finished.emit(&"Chase", {})


static func _decel_for_weapon(weapon_type: String, is_heavy: bool) -> float:
	match weapon_type:
		"hammer":
			return 410.0 if is_heavy else 465.0
		"greatsword":
			return 440.0 if is_heavy else 495.0
		"axe":
			return 470.0 if is_heavy else 525.0
		"spear":
			return 670.0
		"unarmed":
			return 740.0
		_:
			return 580.0 if is_heavy else 620.0

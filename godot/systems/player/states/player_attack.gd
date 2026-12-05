class_name PlayerAttackState
extends State

var _elapsed: float = 0.0
var _duration: float = 0.28
var _hit_start: float = 0.055
var _hit_end: float = 0.17
var _lunge_spd: float = 110.0
var _lunged: bool = false
var _hitbox_on: bool = false
var _vfx_spawned: bool = false


func enter(_msg: Dictionary) -> void:
	var p: Player = actor as Player
	if p.combo_window > 0.0:
		p.combo_step = (p.combo_step % 3) + 1
	else:
		p.combo_step = 1
	p.attack_buffered = false
	_elapsed = 0.0
	_lunged = false
	_hitbox_on = false
	_vfx_spawned = false

	var wpn: WeaponData = p.current_weapon()
	if p.melee_hitbox != null:
		var equipped_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
		p.melee_hitbox.weapon_type = "unarmed" if equipped_empty else wpn.weapon_type
		p.melee_hitbox.weapon_id = &"" if equipped_empty else wpn.id
		p.melee_hitbox.element_id = &"holy" if (not equipped_empty and wpn.id == &"crystal_sword") else &""
	var is_finisher: bool = p.combo_step >= 3
	if wpn.weapon_type == "axe":
		_duration = 0.50 if is_finisher else 0.36
		_hit_start = 0.155 if is_finisher else 0.110
		_hit_end = 0.32 if is_finisher else 0.23
	elif wpn.weapon_type == "spear":
		_duration = 0.38 if is_finisher else 0.27
		_hit_start = 0.090 if is_finisher else 0.068
		_hit_end = 0.23 if is_finisher else 0.17
	else:
		_duration = 0.40 if is_finisher else 0.28
		_hit_start = 0.110 if is_finisher else 0.080
		_hit_end = 0.24 if is_finisher else 0.17

	var dir_in: Vector2 = p.get_move_input()
	if dir_in.length_squared() > 0.01:
		p.update_facing(dir_in)
	var assist: Vector2 = p.aim_assist_dir(dir_in)
	if assist != Vector2.ZERO:
		p.update_facing(assist)

	_lunge_spd = 165.0 if is_finisher else 110.0
	if wpn.weapon_type == "spear":
		_lunge_spd = 175.0 if is_finisher else 138.0
	elif wpn.weapon_type == "axe":
		_lunge_spd = 180.0 if is_finisher else 95.0
	# Tahan langkah selama fase ancang-ancang (_elapsed < _hit_start), lalu melesat maju tepat saat tebasan meledak!
	p.velocity = p.facing * (_lunge_spd * 0.18)
	p.play_directional_anim("atk%d" % p.combo_step, false)
	if p.combat_anim != null and p.combat_anim.has_animation(StringName("atk%d" % p.combo_step)):
		p.combat_anim.play(StringName("atk%d" % p.combo_step))


func exit() -> void:
	var p: Player = actor as Player
	if p.combat_anim != null and p.combat_anim.is_playing():
		p.combat_anim.stop()
	p.deactivate_melee_hitbox()
	p.combo_window = 0.55
	p.velocity = Vector2.ZERO


func physics_update(delta: float) -> void:
	var p: Player = actor as Player
	_elapsed += delta

	if (Input.is_action_just_pressed(&"roll") or Input.is_action_just_pressed(&"sprint")) and p.try_start_roll():
		p.consume_buffered_action()
		return
	if p.has_buffered_action(&"roll") and p.roll_cooldown <= 0.0 and p.try_start_roll():
		p.consume_buffered_action()
		return
	if Input.is_action_just_pressed(&"attack"):
		p.buffer_action(&"attack")
		if _elapsed >= _duration * 0.45:
			p.attack_buffered = true

	if p.combat_anim == null:
		if _elapsed >= _hit_start and not _vfx_spawned:
			_vfx_spawned = true
			p.spawn_slash_fx(p.combo_step)

		if _elapsed >= _hit_start and _elapsed <= _hit_end and not _hitbox_on:
			_hitbox_on = true
			p.activate_melee_hitbox(p.combo_step)
		elif _elapsed > _hit_end and _hitbox_on:
			_hitbox_on = false
			p.deactivate_melee_hitbox()

	if not _lunged and _elapsed >= _hit_start:
		_lunged = true
		p.velocity = p.facing * _lunge_spd

	if _elapsed > _hit_start + 0.075:
		p.velocity = p.velocity.move_toward(Vector2.ZERO, 650.0 * delta)
	p.move_and_slide()

	if _elapsed >= _duration:
		if p.try_execute_buffered_action():
			return
		if p.attack_buffered and p.try_start_attack():
			return
		var dir: Vector2 = p.get_move_input()
		if dir.length_squared() > 0.01:
			finished.emit(&"Move", {})
		else:
			finished.emit(&"Idle", {})

class_name EnemyChaseState
extends State

var _returning: bool = false
var _orbit_flip_timer: float = 0.0


func enter(_msg: Dictionary) -> void:
	var e: EnemyBase = actor as EnemyBase
	_returning = false
	e.strike = {}
	_orbit_flip_timer = e.rng.randf_range(2.2, 4.2)
	e.set_attack_hitbox(false)
	e.play_anim(&"move")
	e.notify_boss_hp(true)
	e.propagate_group_alert()


func physics_update(delta: float) -> void:
	var e: EnemyBase = actor as EnemyBase
	if e.data == null:
		CombatDirector.release_all(e)
		finished.emit(&"Idle", {})
		return
	var player: Node2D = e.find_player()
	var dist_home: float = e.global_position.distance_to(e.home_pos)
	var spd: float = e.effective_speed()

	if _returning or player == null or (dist_home > e.data.leash_radius and not (e.pack_brain != null and e.pack_brain.ignores_leash(e))):
		if not _returning:
			CombatDirector.release_all(e)
		_returning = true
		var to_home: Vector2 = e.home_pos - e.global_position
		if to_home.length() <= 10.0 or spd <= 0.0:
			CombatDirector.release_all(e)
			e.notify_boss_hp(false)
			if e.data != null and e.data.id == &"golem":
				e.return_golem_to_sleep()
			finished.emit(&"Idle", {})
			return
		var dir_home: Vector2 = e.steer_direction(to_home.normalized(), delta, Vector2.ZERO, 0.0, 22.0)
		if dir_home.length_squared() < 0.01:
			dir_home = to_home.normalized()
		e.face_toward(dir_home)
		e.velocity = dir_home * spd
		e.move_and_slide()
		e.play_anim(&"move")
		e.tick_walk_step_fx()
		return

	var to_player: Vector2 = player.global_position - e.global_position
	var dist_player: float = to_player.length()
	if dist_player > e.data.aggro_radius * 1.45 and not (e.pack_brain != null and e.pack_brain.ignores_leash(e)):
		CombatDirector.release_all(e)
		_returning = true
		return

	if e.pack_brain != null and e.pack_brain.steer_member(e, player, delta):
		return

	var dir_to_player: Vector2 = to_player / maxf(dist_player, 0.01)
	_orbit_flip_timer -= delta
	if _orbit_flip_timer <= 0.0:
		_orbit_flip_timer = e.rng.randf_range(2.4, 4.4)
		e.flip_orbit_sign()

	var role: StringName = e.get_ai_role()
	var can_attack_now: bool = CombatDirector.can_request_token(e)

	# 1. Musuh diam (mis. Plant)
	if role == &"stationary" or spd <= 0.0:
		e.face_toward(dir_to_player)
		e.velocity = Vector2.ZERO
		if dist_player <= e.data.attack_range and can_attack_now and AIContextSteering.has_clear_shot(e, player.global_position):
			finished.emit(&"Windup", {})
			return
		e.play_anim(&"idle")
		return

	# 2. Musuh jarak jauh / Kiter (Archer, Witch, Skel, Ember Slime, Kryos, Squeen)
	if role == &"ranged":
		var kite_min: float = maxf(34.0, e.data.attack_range * 0.46)
		var ideal_r: float = maxf(kite_min + 14.0, e.data.attack_range * 0.84)
		var tangent: Vector2 = Vector2(-dir_to_player.y, dir_to_player.x) * e.orbit_sign()

		if dist_player < kite_min:
			# Terlalu dekat: mundur sambil sedikit bergeser menyamping agar tidak terpojok
			var retreat_dir: Vector2 = e.steer_direction(-dir_to_player, delta, tangent, 0.45, 26.0)
			e.face_toward(dir_to_player)
			if retreat_dir.length_squared() > 0.01:
				e.velocity = retreat_dir * spd * 0.92
				e.move_and_slide()
				e.play_anim(&"move")
				e.tick_walk_step_fx()
			else:
				e.velocity = Vector2.ZERO
				e.play_anim(&"idle")
			return

		if dist_player <= e.data.attack_range:
			var clear_shot: bool = AIContextSteering.has_clear_shot(e, player.global_position)
			if can_attack_now and clear_shot:
				finished.emit(&"Windup", {})
				return
			# Menunggu token tembak atau mencari celah tembak di sekitar rintangan
			var slot_pos: Vector2 = CombatDirector.get_slot_world_pos(e, player, ideal_r)
			var to_slot: Vector2 = slot_pos - e.global_position
			var want_dir: Vector2 = to_slot.normalized() if to_slot.length() > 14.0 else Vector2.ZERO
			var strafe_w: float = 0.85 if not clear_shot else 0.58
			var move_dir: Vector2 = e.steer_direction(want_dir, delta, tangent, strafe_w, 28.0)
			e.face_toward(dir_to_player)
			if move_dir.length_squared() > 0.01:
				e.velocity = move_dir * spd * (0.78 if not clear_shot else 0.56)
				e.move_and_slide()
				e.play_anim(&"move")
				e.tick_walk_step_fx()
			else:
				e.velocity = Vector2.ZERO
				e.play_anim(&"idle")
			return

		# Di luar jarak tembak: dekati slot cincin luar dengan Context Steering
		var approach_slot: Vector2 = CombatDirector.get_slot_world_pos(e, player, ideal_r)
		var to_approach: Vector2 = approach_slot - e.global_position
		var app_dir: Vector2 = e.steer_direction(to_approach.normalized() if to_approach.length() > 8.0 else dir_to_player, delta, Vector2.ZERO, 0.0, 26.0)
		if app_dir.length_squared() < 0.01:
			app_dir = dir_to_player
		e.face_toward(app_dir)
		e.velocity = app_dir * spd
		e.move_and_slide()
		e.play_anim(&"move")
		e.tick_walk_step_fx()
		return

	# 3. Musuh Melee (Frontline & Flanker)
	var tangent_m: Vector2 = Vector2(-dir_to_player.y, dir_to_player.x) * e.orbit_sign()
	if can_attack_now:
		if dist_player <= e.data.attack_range:
			finished.emit(&"Windup", {})
			return
		var goal_dir: Vector2 = dir_to_player
		# Flanker melengkung lewat slot samping/belakang sebelum masuk menyergap
		if role == &"flanker" and dist_player > e.data.attack_range * 1.45:
			var flank_slot: Vector2 = CombatDirector.get_slot_world_pos(e, player, maxf(e.data.attack_range * 1.05, 30.0))
			var to_flank: Vector2 = flank_slot - e.global_position
			if to_flank.length() > 10.0:
				goal_dir = to_flank.normalized()
		var pursue_dir: Vector2 = e.steer_direction(goal_dir, delta, Vector2.ZERO, 0.0, 24.0)
		if pursue_dir.length_squared() < 0.01:
			pursue_dir = dir_to_player
		e.face_toward(pursue_dir)
		e.velocity = pursue_dir * spd
		e.move_and_slide()
		e.play_anim(&"move")
		e.tick_walk_step_fx()
		return

	# Menunggu Attack Token: klaim slot cincin luar & mengitari pemain dengan siaga
	var wait_radius: float = maxf(e.data.attack_range * 1.35 + 14.0, 48.0)
	var wait_slot: Vector2 = CombatDirector.get_slot_world_pos(e, player, wait_radius)
	var to_wait: Vector2 = wait_slot - e.global_position
	var desired_wait: Vector2 = Vector2.ZERO
	if dist_player < wait_radius - 10.0:
		desired_wait = -dir_to_player * 0.75
	elif to_wait.length() > 12.0:
		desired_wait = to_wait.normalized()
	var wait_dir: Vector2 = e.steer_direction(desired_wait, delta, tangent_m, 0.65, 28.0)
	e.face_toward(dir_to_player)
	if wait_dir.length_squared() > 0.01:
		e.velocity = wait_dir * spd * 0.64
		e.move_and_slide()
		e.play_anim(&"move")
		e.tick_walk_step_fx()
	else:
		e.velocity = Vector2.ZERO
		e.play_anim(&"idle")

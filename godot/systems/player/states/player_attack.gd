class_name PlayerAttackState
extends State
const ComboProfile = preload("res://systems/combat/weapon_combo_profile.gd")
var _weapon_combo: bool = false
var _is_bow: bool = false
var _is_staff: bool = false
var _chain_at: float = 0.0
var _swing_start: float = 0.0
var _uses_combat_tracks: bool = false
var _chain_len: int = 1
var _lunge_mult: float = 1.0
var _combo_time_scale: float = 1.0
const Mesin = preload("res://systems/combat/mesin_kombo.gd")
var _mesin: Mesin
## Satu jendela benturan per masukan, termasuk saat berganti atlas.
var _v3: bool = false
var _area_center: Vector2
var _prev_floor: Vector2 = Vector2.ZERO
var _struck: bool = false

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
	if DialogueBox.ref != null and DialogueBox.ref.visible:
		finished.emit(&"Locked", {})
		return
	var chain: Array[StringName] = p.combo_chain_ids()
	_chain_len = chain.size()
	if _chain_len <= 0:
		finished.emit(&"Idle", {})
		return
	var raw_slot: int = int(_msg.slot) if _msg.has("slot") else p.next_chain_index()
	p.chain_index = clampi(raw_slot, 0, _chain_len - 1)
	p.chain_move_id = chain[p.chain_index]
	_weapon_combo = p.uses_weapon_combo()
	p.chain_weapon_id = GameStateStore.ref.equipped_weapon_id if GameStateStore.ref != null else &""
	var move: Dictionary = ComboDatabase.get_move(p.chain_move_id)
	p.combo_step = 5 if p.chain_index == ComboDatabase.FINISHER_SLOT else p.chain_index + 1
	var raw_lunge_mult: float = float(move.get("lunge_mult", 1.0))
	_lunge_mult = raw_lunge_mult if is_finite(raw_lunge_mult) else 1.0
	var stage: int = clampi(p.combo_step, 1, 3)
	p.consume_buffered_action()
	p.attack_buffered = false
	_elapsed = 0.0
	_lunged = false
	_hitbox_on = false
	_vfx_spawned = false

	var wpn: WeaponData = p.current_weapon()
	var equipped_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
	_is_bow = (not equipped_empty) and wpn.weapon_type == "bow"
	_is_staff = (not equipped_empty) and wpn.weapon_type == "staff"
	var is_ranged: bool = _is_bow or _is_staff
	var is_greatsword: bool = _is_greatsword(p)
	if EventsBus.ref != null:
		if is_ranged:
			EventsBus.ref.combo_progress.emit(clampi(p.combo_step - 1, 0, 2), 3)
		else:
			EventsBus.ref.combo_progress.emit(p.chain_index, _chain_len)
	if p.melee_hitbox != null:
		p.melee_hitbox.weapon_type = "unarmed" if equipped_empty else wpn.weapon_type
		p.melee_hitbox.weapon_id = &"" if equipped_empty else wpn.id
		p.melee_hitbox.element_id = &"holy" if (not equipped_empty and wpn.id == &"crystal_sword") else &""
	var is_finisher: bool = (p.combo_step >= 3) if is_ranged else (p.combo_step >= 5)
	if _is_bow:
		_duration = 0.34 if is_finisher else 0.27
		_hit_start = 0.095
		_hit_end = 0.14
	elif _is_staff:
		_duration = 0.34 if is_finisher else 0.28
		_hit_start = 0.10
		_hit_end = 0.15
	elif wpn.weapon_type == "hammer":
		_duration = 0.58 if is_finisher else 0.42
		_hit_start = 0.185 if is_finisher else 0.135
		_hit_end = 0.37 if is_finisher else 0.27
	elif wpn.weapon_type == "axe":
		_duration = 0.50 if is_finisher else 0.36
		_hit_start = 0.155 if is_finisher else 0.110
		_hit_end = 0.32 if is_finisher else 0.23
	elif wpn.weapon_type == "spear":
		_duration = 0.38 if is_finisher else 0.27
		_hit_start = 0.090 if is_finisher else 0.068
		_hit_end = 0.23 if is_finisher else 0.17
	elif is_greatsword:
		_duration = 0.46 if is_finisher else 0.33
		_hit_start = 0.130 if is_finisher else 0.095
		_hit_end = 0.28 if is_finisher else 0.20
	else:
		_duration = 0.40 if is_finisher else 0.28
		_hit_start = 0.110 if is_finisher else 0.080
		_hit_end = 0.24 if is_finisher else 0.17
	_swing_start = _hit_start
	_combo_time_scale = 1.10 if is_greatsword else 1.0
	if _weapon_combo:
		is_finisher = stage == 3
		_duration = ComboProfile.time_before(wpn.weapon_type, stage, 8) * _combo_time_scale
		_swing_start = ComboProfile.time_before(wpn.weapon_type, stage, 3) * _combo_time_scale
		_hit_start = ComboProfile.time_before(wpn.weapon_type, stage, 4) * _combo_time_scale
		_hit_end = ComboProfile.time_before(wpn.weapon_type, stage, 5) * _combo_time_scale
		_chain_at = ComboProfile.time_before(wpn.weapon_type, stage, 6) * _combo_time_scale

	var dir_in: Vector2 = p.get_move_input()
	if dir_in.length_squared() > 0.01:
		p.update_facing(dir_in)
	var assist: Vector2 = p.aim_assist_dir(dir_in)
	if assist != Vector2.ZERO:
		p.update_facing(assist)

	if _is_bow:
		_lunge_spd = -55.0
		p.velocity = Vector2.ZERO
		p.play_directional_anim("cast", false)
	elif _is_staff:
		_lunge_spd = -35.0
		p.velocity = Vector2.ZERO
		p.play_directional_anim("cast", false)
	else:
		_lunge_spd = 165.0 if is_finisher else 110.0
		if wpn.weapon_type == "hammer":
			_lunge_spd = 190.0 if is_finisher else 82.0
		elif wpn.weapon_type == "spear":
			_lunge_spd = 175.0 if is_finisher else 138.0
		elif wpn.weapon_type == "axe":
			_lunge_spd = 180.0 if is_finisher else 95.0
		elif is_greatsword:
			_lunge_spd = 182.0 if is_finisher else 102.0
		_lunge_spd *= _lunge_mult
		# Tahan langkah selama fase ancang-ancang (_elapsed < _hit_start), lalu melesat maju tepat saat tebasan meledak!
		p.velocity = p.facing * (_lunge_spd * 0.18)
		p.play_directional_anim("atk%d" % p.combo_step, false)
	_v3 = not is_ranged and not _weapon_combo and p.uses_v3_combo_anim()
	_uses_combat_tracks = not is_ranged and not _weapon_combo and not _v3 and p.combat_anim != null and p.combat_anim.has_animation(StringName("atk%d" % p.combo_step))
	if _v3:
		_enter_v3(p, bool(_msg.get("sambung", false)))
	if (is_ranged or _weapon_combo or _v3) and p.combat_anim != null:
		p.combat_anim.stop()
	elif _uses_combat_tracks:
		p.combat_anim.play(StringName("atk%d" % p.combo_step))


func _enter_v3(p: Player, sambung: bool) -> void:
	var visual: ModularCharacterV2 = p.get_pixel_rig().get_v2_visual()
	_mesin = Mesin.new(p.chain_index, p.chain_move_id, visual.current_dir, GameStateStore.ref.basic_style_id, sambung)
	_struck = false
	_prev_floor = Vector2.ZERO
	if visual.original_v31:
		var safe_f0: Vector2 = p.facing if (p.facing.is_finite() and p.facing.length_squared() > 0.0001) else Vector2.DOWN
		var init_pos: Vector3 = _mesin.posisi(safe_f0)
		p.set_combo_lift(init_pos.z if is_finite(init_pos.z) else 0.0)
	visual.seek_jurus(_mesin.bingkai(), _mesin.akar_atlas())
	p.velocity = Vector2.ZERO


func _advance_jurus(p: Player, delta: float) -> void:
	if Input.is_action_just_pressed(&"attack") or p.has_buffered_action(&"attack"):
		p.consume_buffered_action()
		if _elapsed > delta and not _mesin.pamungkas:
			p.attack_buffered = true
	_mesin.majukan(delta * 1000.0)
	# Selesaikan perpindahan ke batas ketukan sebelum mesin berikutnya mengambil alih.
	if _mesin.selesai and p.get_pixel_rig().get_v2_visual().original_v31:
		_move_jurus(p, delta)
	if p.attack_buffered and _mesin.bisa_lanjut():
		p.attack_buffered = false
		var carry_ms: float = _mesin.sisa_ms()
		if p.try_start_attack():
			# Teruskan sisa waktu tick agar jeda antarketukan tidak menumpuk.
			if carry_ms > 0.0 and _mesin != null and not _mesin.pamungkas:
				_mesin.majukan(carry_ms)
			return
	if _mesin.selesai:
		if p.has_buffered_action(&"skill") and p.try_execute_buffered_action():
			return
		finished.emit(&"Move" if p.get_move_input().length_squared() > 0.01 else &"Idle", {})
		return
	_move_jurus(p, delta)
	var rig: PixelKitRig = p.get_pixel_rig()
	var anim: String = "combo_" + _mesin.klip
	if rig.current_action != anim:
		rig.restart(anim)
	rig.get_v2_visual().seek_jurus(_mesin.bingkai(), _mesin.akar_atlas())
	if _hitbox_on and _mesin.radius > 0.0:
		p.melee_hitbox.global_position = _area_center
	if not _struck and _mesin.kena():
		_struck = true
		_hitbox_on = true
		var had_counter_boost: bool = p.counter_ready_timer > 0.0
		p.spawn_slash_fx(p.combo_step)
		p.activate_melee_hitbox(p.combo_step, _mesin.radius)
		_trigger_melee_swing_camera_kick(p, had_counter_boost, _mesin.radius > 0.0)
		_area_center = p.melee_hitbox.global_position
		if _mesin.radius > 0.0:
			var color: Color = Color(ComboDatabase.RULES.data.pamungkas[String(p.chain_move_id)].warna)
			SlashVfx.spawn_aoe_ring(p.get_parent(), p.position, _mesin.radius, color)
		var is_heavy_slam_finisher: bool = p.chain_move_id in [&"ragam_palu_4", &"ragam_kapak_4", &"ragam_tombak_4"]
		var is_hammer_heavy_step: bool = (p.current_weapon().weapon_type == "hammer" or p.chain_move_id == &"ragam_palu_3") and p.combo_step >= 3
		var is_greatsword_heavy_step: bool = _is_greatsword(p) and (p.combo_step >= 2 or _mesin.pamungkas)
		if is_greatsword_heavy_step and p.melee_hitbox != null:
			p.melee_hitbox.is_heavy_hit = true
		var is_heavy_hit: bool = _mesin.radius > 0.0 or p.combo_step >= 4 or is_heavy_slam_finisher or is_hammer_heavy_step or is_greatsword_heavy_step
		var elem_id: StringName = p.melee_hitbox.element_id if p.melee_hitbox != null else &""
		var ground_pos: Vector2 = p.global_position + p.facing.normalized() * 8.0 if is_heavy_slam_finisher else _area_center
		EnvImpactVfx.spawn_ground_reaction(p.get_parent(), ground_pos, p.facing, is_heavy_hit, elem_id)
		if p.chain_move_id == &"ragam_palu_4":
			p.shake_camera(5.8, 0.24)
			EnvImpactVfx.spawn_ground_reaction(p.get_parent(), ground_pos + p.facing.normalized() * 14.0, p.facing, true, elem_id)
		elif p.chain_move_id == &"ragam_kapak_4":
			p.shake_camera(4.4, 0.18)
		elif p.chain_move_id == &"ragam_tombak_4":
			p.shake_camera(3.8, 0.16)
		elif is_greatsword_heavy_step and (p.combo_step >= 3 or _mesin.pamungkas):
			p.shake_camera(3.6 if _mesin.pamungkas else 2.6, 0.15 if _mesin.pamungkas else 0.10)
	elif _hitbox_on and _mesin.lewat_kena():
		_hitbox_on = false
		p.deactivate_melee_hitbox()


func _move_jurus(p: Player, delta: float) -> void:
	if not is_finite(delta):
		return
	var safe_facing: Vector2 = p.facing.normalized() if (p.facing.is_finite() and p.facing.length_squared() > 0.0001) else Vector2.DOWN
	var pos: Vector3 = _mesin.posisi(safe_facing, p.attack_buffered)
	if not pos.is_finite():
		p.velocity = Vector2.ZERO
		return
	var floor_pos: Vector2 = Vector2(pos.x, pos.y)
	if not _prev_floor.is_finite():
		_prev_floor = floor_pos
	var next_vel: Vector2 = (floor_pos - _prev_floor) / maxf(delta, 0.0001)
	p.velocity = next_vel if next_vel.is_finite() else Vector2.ZERO
	_prev_floor = floor_pos
	p.move_and_slide()
	p.velocity = Vector2.ZERO
	p.set_combo_lift(pos.z if is_finite(pos.z) else 0.0)


func exit() -> void:
	var p: Player = actor as Player
	if _v3:
		# Gerakan yang dibatalkan sebelum benturan tidak memajukan urutan.
		if not _struck:
			p.reset_combo_chain()
		_mesin = null
		p.get_pixel_rig().get_v2_visual().jurus_controlled = false
		p.get_pixel_rig().get_v2_visual().original_v31 = false
		p.set_combo_lift(0.0)
		_v3 = false
	if p.combat_anim != null and p.combat_anim.is_playing():
		p.combat_anim.stop()
	if p.melee_hitbox != null:
		p.deactivate_melee_hitbox()
	if _weapon_combo and p.get_pixel_rig() != null:
		p.get_pixel_rig().get_v2_visual().call("stop_weapon_combo")
	p.combo_window = 0.55
	p.velocity = Vector2.ZERO
	_is_bow = false
	_is_staff = false


func physics_update(delta: float) -> void:
	if not is_finite(delta):
		return
	var p: Player = actor as Player
	_elapsed += delta

	if (Input.is_action_just_pressed(&"roll") or Input.is_action_just_pressed(&"sprint")) and p.try_start_roll():
		p.consume_buffered_action()
		return
	if p.has_buffered_action(&"roll") and p.roll_cooldown <= 0.0 and p.try_start_roll():
		p.consume_buffered_action()
		return
	if _mesin != null:
		_advance_jurus(p, delta)
		return
	if Input.is_action_just_pressed(&"attack"):
		p.buffer_action(&"attack")
		if _elapsed >= (0.06 if _weapon_combo else _duration * 0.45):
			p.attack_buffered = true

	if _weapon_combo:
		p.get_pixel_rig().get_v2_visual().call("seek_weapon_combo", _elapsed / maxf(0.01, _combo_time_scale))
	if not _uses_combat_tracks:
		if _is_bow:
			if _elapsed >= _hit_start and not _hitbox_on:
				_hitbox_on = true
				_vfx_spawned = true
				p.fire_bow_arrow(p.combo_step)
		elif _is_staff:
			if _elapsed >= _hit_start and not _hitbox_on:
				_hitbox_on = true
				_vfx_spawned = true
				p.fire_staff_bolt(p.combo_step)
		else:
			if _elapsed >= _swing_start and not _vfx_spawned:
				_vfx_spawned = true
				p.spawn_slash_fx(p.combo_step)

			if _elapsed >= _hit_start and _elapsed <= _hit_end and not _hitbox_on:
				_hitbox_on = true
				var had_counter_boost_std: bool = p.counter_ready_timer > 0.0
				p.activate_melee_hitbox(p.combo_step)
				var is_greatsword_heavy_std: bool = _is_greatsword(p) and (p.combo_step >= 2 or p.chain_index == ComboDatabase.FINISHER_SLOT)
				if is_greatsword_heavy_std and p.melee_hitbox != null:
					p.melee_hitbox.is_heavy_hit = true
				_trigger_melee_swing_camera_kick(p, had_counter_boost_std, false)
				if p.current_weapon().weapon_type == "hammer" or is_greatsword_heavy_std:
					var impact_elem: StringName = p.melee_hitbox.element_id if p.melee_hitbox != null else &""
					var impact_ground: Vector2 = p.global_position + p.facing.normalized() * 14.0
					EnvImpactVfx.spawn_ground_reaction(p.get_parent(), impact_ground, p.facing, is_greatsword_heavy_std or p.combo_step >= 3, impact_elem)
			elif _elapsed > _hit_end and _hitbox_on:
				_hitbox_on = false
				p.deactivate_melee_hitbox()

	if not _lunged and _elapsed >= _swing_start:
		_lunged = true
		var lunge_dir: Vector2 = p.facing if p.facing.is_finite() else Vector2.DOWN
		p.velocity = lunge_dir * (_lunge_spd if is_finite(_lunge_spd) else 0.0)

	if _elapsed > _swing_start + 0.075:
		p.velocity = p.velocity.move_toward(Vector2.ZERO, 650.0 * delta)
	p.move_and_slide()

	if _weapon_combo and p.chain_index < _chain_len - 1 and _elapsed >= _chain_at and p.attack_buffered:
		p.attack_buffered = false
		p.consume_buffered_action()
		if p.try_start_attack():
			return
	_finish_if_done(p)


func _is_greatsword(p: Player) -> bool:
	if p == null or GameStateStore.ref == null or GameStateStore.ref.equipped_weapon_id == &"":
		return false
	var wpn: WeaponData = p.current_weapon()
	var w_id: StringName = wpn.id if wpn != null else GameStateStore.ref.equipped_weapon_id
	return (
		w_id in [&"knight_greatsword", &"royal_greatsword"]
		or String(w_id).contains("greatsword")
		or (wpn != null and wpn.weapon_type == "greatsword")
	)


func _trigger_melee_swing_camera_kick(p: Player, had_counter_boost: bool, is_area_finisher: bool = false) -> void:
	if _is_bow or _is_staff or not p.has_method(&"punch_camera"):
		return
	var wpn: WeaponData = p.current_weapon()
	var equipped_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
	var wtype: String = "unarmed" if equipped_empty else wpn.weapon_type
	var move_str: String = String(p.chain_move_id)
	var is_hammer: bool = wtype == "hammer" or move_str.begins_with("ragam_palu")
	var is_axe: bool = wtype == "axe" or move_str.begins_with("ragam_kapak")
	var is_greatsword: bool = _is_greatsword(p)
	var is_finisher_step: bool = p.combo_step >= 3 or is_area_finisher
	if not (is_finisher_step or is_hammer or is_axe or is_greatsword or had_counter_boost):
		return
	var amount: float = 2.6
	if is_hammer:
		amount = 3.8 if (p.combo_step >= 4 or is_area_finisher) else 3.4
	elif is_axe:
		amount = 3.5 if (p.combo_step >= 4 or is_area_finisher) else 3.1
	elif is_greatsword:
		amount = 3.4 if (p.combo_step >= 4 or is_area_finisher) else 3.0
	elif p.combo_step >= 4 or is_area_finisher:
		amount = 3.1
	elif p.combo_step >= 3:
		amount = 2.8
	if had_counter_boost:
		amount = minf(3.8, maxf(amount, 3.0) + 0.35)
	p.call(&"punch_camera", p.facing, clampf(amount, 2.6, 3.8))


func _finish_if_done(p: Player) -> void:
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

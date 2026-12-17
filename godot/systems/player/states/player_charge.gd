class_name PlayerChargeState
extends State

var _elapsed: float = 0.0
var _hit_done: bool = false
var _hitbox_closed: bool = false
var _cleave_vfx_spawned: bool = false
var _charge_kind: StringName = &"spin"
var _charge_wtype: String = "sword"
var _charge_wid: StringName = &""
const DURATION: float = 0.34
const HEAVY_CLEAVE_DURATION: float = 0.42
const HEAVY_CLEAVE_HIT_START: float = 0.16
const HEAVY_CLEAVE_HIT_END: float = 0.34
const HEAVY_CLEAVE_PLAYBACK_SPEED: float = 1.45
const HEAVY_CLEAVE_AXE_PLAYBACK_SPEED: float = 1.68
const ROLL_CANCEL_TAIL: float = 0.08


func enter(_msg: Dictionary) -> void:
	var p: Player = actor as Player
	p.clear_charge_aura()
	_elapsed = 0.0
	_hit_done = false
	_hitbox_closed = false
	_cleave_vfx_spawned = false
	p.velocity = Vector2.ZERO
	var dir_in: Vector2 = p.get_move_input()
	if dir_in.length_squared() > 0.01:
		p.update_facing(dir_in)
	var assist: Vector2 = p.aim_assist_dir(p.facing)
	if assist != Vector2.ZERO:
		p.update_facing(assist)
	var wpn: WeaponData = p.current_weapon()
	var equipped_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
	var wtype: String = "unarmed" if equipped_empty else wpn.weapon_type
	var wid: StringName = &"" if equipped_empty else wpn.id
	_charge_wtype = wtype
	_charge_wid = wid
	if wtype == "bow":
		_charge_kind = &"bow"
		p.play_directional_anim("cast", false)
		return
	if wtype == "staff":
		_charge_kind = &"staff"
		p.play_directional_anim("cast", false)
		return
	var is_greatsword: bool = (
		wid == &"knight_greatsword"
		or wid == &"royal_greatsword"
		or String(wid).contains("greatsword")
		or wtype == "greatsword"
	)
	var is_heavy_cleave: bool = wtype == "hammer" or wtype == "axe" or is_greatsword
	_charge_kind = &"heavy_cleave" if is_heavy_cleave else &"spin"
	if p.melee_hitbox != null:
		p.melee_hitbox.weapon_type = wtype
		p.melee_hitbox.weapon_id = wid
		p.melee_hitbox.element_id = &"holy" if wid == &"crystal_sword" else &""
	if is_heavy_cleave:
		if p._pixel_rig != null and is_instance_valid(p._pixel_rig):
			p._charge_spin_t = 0.0
			p._charge_spin_step_accum = 0.0
			var visual: Node2D = p._pixel_rig.get_v2_visual()
			if visual != null:
				var use_clip: bool = wtype == "axe" or is_greatsword
				visual.set("use_weapon_attack_clips", use_clip)
				visual.set("use_weapon_attack_vfx", false)
			p._pixel_rig.face_vec(p.facing)
			p._pixel_rig.playback_speed = HEAVY_CLEAVE_AXE_PLAYBACK_SPEED if wtype == "axe" else HEAVY_CLEAVE_PLAYBACK_SPEED
			p._pixel_rig.restart("finisher")
		else:
			p.play_directional_anim("atk3", false)
	else:
		if not p.play_charge_spin_fx():
			p.play_directional_anim("atk3", false)
			SlashVfx.spawn_charge_spin(p.get_parent(), p.global_position + Vector2(0.0, -10.0), null, wtype, wid)
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"spin")
		p.shake_camera(3.2, 0.14)
		DamageNumber.spawn(p.get_parent(), p.global_position + Vector2(0.0, -14.0), tr("msg_spin"), Color(1.0, 0.9, 0.42))


func exit() -> void:
	var p: Player = actor as Player
	if p != null and p._pixel_rig != null and is_instance_valid(p._pixel_rig):
		p._pixel_rig.playback_speed = 1.0
		var visual: Node2D = p._pixel_rig.get_v2_visual()
		if visual != null:
			visual.set("use_weapon_attack_clips", false)
			visual.set("use_weapon_attack_vfx", false)
	if p != null and p.melee_hitbox != null:
		p.melee_hitbox.set("poise_damage", 0.0)
		p.deactivate_melee_hitbox()


func physics_update(delta: float) -> void:
	var p: Player = actor as Player
	_elapsed += delta
	var is_cleave: bool = _charge_kind == &"heavy_cleave"
	var dur: float = HEAVY_CLEAVE_DURATION if is_cleave else DURATION
	var hit_start: float = HEAVY_CLEAVE_HIT_START if is_cleave else 0.04
	var hit_end: float = HEAVY_CLEAVE_HIT_END if is_cleave else 0.22
	if _elapsed >= hit_start and not _hit_done:
		_hit_done = true
		match _charge_kind:
			&"bow":
				p.fire_piercing_gale_arrow()
			&"staff":
				p.fire_arcane_nova_burst()
			&"heavy_cleave":
				if not _cleave_vfx_spawned:
					_cleave_vfx_spawned = true
					var cleave_host: CanvasItem = p if (p._pixel_rig != null and is_instance_valid(p._pixel_rig)) else null
					SlashVfx.spawn_charge_spin(p.get_parent(), p.global_position + Vector2(0.0, -10.0), cleave_host, _charge_wtype, _charge_wid)
				p.activate_heavy_cleave_hitbox()
				if p.has_method(&"punch_camera"):
					p.call(&"punch_camera", p.facing, 3.6)
			_:
				p.activate_spin_hitbox()
				if p.has_method(&"punch_camera"):
					p.call(&"punch_camera", p.facing, 3.6)
				if p.melee_hitbox != null:
					p.melee_hitbox.combo_stage = 4
					p.melee_hitbox.is_heavy_hit = true
					p.melee_hitbox.set("poise_damage", 42.0)
	if not _hitbox_closed and _elapsed >= hit_end and (_charge_kind == &"spin" or is_cleave):
		_hitbox_closed = true
		p.deactivate_melee_hitbox()
	if _elapsed >= dur - ROLL_CANCEL_TAIL:
		var pressed_roll: bool = Input.is_action_just_pressed(&"roll") or (Input.is_action_just_pressed(&"sprint") and p.can_sprint_tap_roll())
		if pressed_roll and p.try_start_roll():
			p.consume_buffered_action()
			return
		var has_stamina: bool = GameStateStore.ref == null or GameStateStore.ref.stamina > 0.0
		if p.has_buffered_action(&"roll") and p.roll_cooldown <= 0.0 and has_stamina and p.try_start_roll():
			p.consume_buffered_action()
			return
	if _elapsed >= dur:
		if p.try_execute_buffered_action():
			return
		var dir: Vector2 = p.get_move_input()
		if dir.length_squared() > 0.01:
			finished.emit(&"Move", {})
		else:
			finished.emit(&"Idle", {})

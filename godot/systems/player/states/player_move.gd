class_name PlayerMoveState
extends State

var _sprint_exhausted: bool = false
## Waktu dari diam ke kecepatan penuh (detik).
const ACCEL_TIME: float = 0.09


func enter(_msg: Dictionary) -> void:
	var p: Player = actor as Player
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and gs.stamina >= 14.0:
		_sprint_exhausted = false
	if p.attack_hold_time >= 0.12 and p._pixel_rig != null and is_instance_valid(p._pixel_rig) and p._pixel_rig.has_action("windup"):
		p._pixel_rig.face_vec(p.facing)
		p._pixel_rig.playback_speed = 1.0
		p._pixel_rig.play_until("windup", 9, 6)
	else:
		p.play_directional_anim("walk", true)


func physics_update(delta: float) -> void:
	var p: Player = actor as Player
	var gs: GameStateStore = GameStateStore.ref
	if Input.is_action_just_pressed(&"interact") and p.try_interact():
		return
	if Input.is_action_just_pressed(&"heal") and p.try_heal():
		return
	if Input.is_action_just_pressed(&"cycle_skill"):
		p.try_cycle_skill()
	if Input.is_action_just_pressed(&"skill") and p.try_cast_skill():
		return
	if (Input.is_action_just_pressed(&"roll") or (Input.is_action_just_pressed(&"sprint") and p.is_in_combat())) and p.try_start_roll():
		return
	if Input.is_action_just_pressed(&"attack") and p.try_start_attack():
		return
	var dir: Vector2 = p.get_move_input()
	if dir.length_squared() <= 0.01:
		if gs != null and p.stamina_delay <= 0.0:
			gs.regen_stamina(delta, 0.85)
		finished.emit(&"Idle", {})
		return
	var wants_sprint: bool = Input.is_action_pressed(&"sprint")
	if gs != null:
		if gs.stamina <= 0.5:
			_sprint_exhausted = true
		elif gs.stamina >= 14.0:
			_sprint_exhausted = false
	var sprinting: bool = wants_sprint and gs != null and not _sprint_exhausted
	if sprinting:
		gs.drain_stamina(delta * 7.5)
		p.stamina_delay = 0.30
	elif gs != null and p.stamina_delay <= 0.0:
		gs.regen_stamina(delta, 0.85)
	p.update_facing(dir)
	var is_charging: bool = p.attack_hold_time >= 0.12 and p._pixel_rig != null and is_instance_valid(p._pixel_rig) and p._pixel_rig.has_action("windup")
	var spd_mult: float = gs.total_speed_mult() if gs != null else 1.0
	var stair_mult: float = StairZone.get_pace_multiplier(p, dir)
	var move_factor: float = 0.58 if is_charging else (1.5 if sprinting else 1.0)
	# rasa berat ala Souls: kecepatan dicapai dalam ACCEL_TIME (bukan seketika), dan kaki diputar sesuai kecepatan
	# nyata (mulai jalan, tangga, belok) supaya telapak tidak meluncur di tanah
	var full: float = p.move_speed * spd_mult * move_factor
	var target: Vector2 = dir * (full * stair_mult)
	p.velocity = p.velocity.move_toward(target, full / ACCEL_TIME * delta)
	p.move_and_slide()
	if is_charging:
		p._pixel_rig.face_vec(p.facing)
		p._pixel_rig.playback_speed = 1.0
		p._pixel_rig.play_until("windup", 9, 6)
	else:
		p.play_directional_anim("run" if sprinting else "walk", true)
		if p._pixel_rig != null and is_instance_valid(p._pixel_rig) and full > 0.0:
			var ratio: float = clampf(p.velocity.length() / full, 0.55, 1.0)
			p._pixel_rig.playback_speed *= ratio

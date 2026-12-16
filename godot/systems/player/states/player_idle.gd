class_name PlayerIdleState
extends State


var _was_charging: bool = false


func enter(_msg: Dictionary) -> void:
	var p: Player = actor as Player
	p.velocity = Vector2.ZERO
	if p.attack_hold_time >= 0.12 and p._pixel_rig != null and is_instance_valid(p._pixel_rig) and p._pixel_rig.has_action("windup"):
		_was_charging = true
		p._pixel_rig.face_vec(p.facing)
		p._pixel_rig.playback_speed = 1.0
		p._pixel_rig.play_until("windup", 9, 6)
	else:
		_was_charging = false
		p.play_directional_anim("idle", false)


func physics_update(delta: float) -> void:
	var p: Player = actor as Player
	if DialogueBox.ref != null and DialogueBox.ref.visible:
		finished.emit(&"Locked", {})
		return
	if p.stamina_delay <= 0.0 and GameStateStore.ref != null:
		GameStateStore.ref.regen_stamina(delta, 1.0)
	if p.activities.crossing():
		return
	if Input.is_action_just_pressed(&"interact"):
		if p.try_interact() or p.try_enter_water(p.facing):
			return
	if Input.is_action_just_pressed(&"heal") and p.try_heal():
		return
	if Input.is_action_just_pressed(&"cycle_skill"):
		p.try_cycle_skill()
	if Input.is_action_just_pressed(&"skill") and p.try_cast_skill():
		return
	if (Input.is_action_just_pressed(&"roll") or (Input.is_action_just_pressed(&"sprint") and p.can_sprint_tap_roll())) and p.try_start_roll():
		return
	if Input.is_action_just_pressed(&"attack") and p.try_start_attack():
		return
	var is_charging: bool = p.attack_hold_time >= 0.12 and p._pixel_rig != null and is_instance_valid(p._pixel_rig) and p._pixel_rig.has_action("windup")
	if is_charging:
		_was_charging = true
		p._pixel_rig.face_vec(p.facing)
		p._pixel_rig.playback_speed = 1.0
		p._pixel_rig.play_until("windup", 9, 6)
	elif _was_charging:
		_was_charging = false
		p.play_directional_anim("idle", false)
	var dir: Vector2 = p.get_move_input()
	if dir.length_squared() > 0.01:
		p.update_facing(dir)
		finished.emit(&"Move", {})
	elif not is_charging:
		p.activities.locomotion(p, false, false, delta)

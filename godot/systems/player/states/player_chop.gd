class_name PlayerChopState
extends State
## Gerak menebang mengikuti waktu benturan dan pemulihan gameplay yang sudah ada.
## Dipilih Player.try_start_attack() hanya bila ada pohon di depan dan tidak sedang bertarung.

const POSE: String = "farm_hoe"
const START_FRAME: int = 1
const IMPACT_FRAME: int = 5
const WINDUP_SPEED: float = 1.4
const HIT_TIME: float = 0.08
const DURATION: float = 0.52

const CONTACT: int = 13
var _elapsed: float = 0.0
var _impact_at: float = 0.0
var _hitbox_on: bool = false
var _hit_done: bool = false


func enter(msg: Dictionary) -> void:
	var p: Player = actor as Player
	p.velocity = Vector2.ZERO
	p.attack_buffered = false
	_elapsed = 0.0
	_hitbox_on = false
	_hit_done = false
	_impact_at = 0.0
	for f: int in range(START_FRAME, IMPACT_FRAME):
		_impact_at += float(ModularCharacterV2.ActionMotion.frame_duration(POSE, f)) / WINDUP_SPEED
	var target: Variant = msg.get("target", null)
	if target is Vector2 and (target as Vector2).distance_squared_to(p.global_position) > 1.0:
		p.update_facing((target as Vector2) - p.global_position)
	var rig: PixelKitRig = p.get_pixel_rig()
	if rig != null:
		rig.rotation = 0.0
		rig.scale = Vector2.ONE
		rig.playback_speed = WINDUP_SPEED
		rig.face_vec(p.facing)
		if rig.get_v2_visual() != null:
			rig.playback_speed = 0.0
			rig.restart("kerja_tebang")
		else:
			rig.swing_tool(POSE, String(p.current_weapon().id), START_FRAME)


func exit() -> void:
	var p: Player = actor as Player
	p.deactivate_melee_hitbox()
	var rig: PixelKitRig = p.get_pixel_rig()
	if rig != null:
		rig.playback_speed = 1.0
		rig.v2_tool_weapon = ""


func physics_update(delta: float) -> void:
	var p: Player = actor as Player
	_elapsed += delta
	var actor_rig: PixelKitRig = p.get_pixel_rig()
	if actor_rig != null and actor_rig.get_v2_visual() != null:
		var f: float = lerpf(0, CONTACT, clampf(_elapsed / _impact_at, 0, 1))
		if _elapsed > _impact_at + HIT_TIME:
			f = lerpf(CONTACT, 23, inverse_lerp(_impact_at + HIT_TIME, DURATION, _elapsed))
		actor_rig.get_v2_visual().seek_activity(roundi(f))
	if Input.is_action_just_pressed(&"roll") and p.try_start_roll():
		p.consume_buffered_action()
		return
	if p.has_buffered_action(&"roll") and p.roll_cooldown <= 0.0 and p.try_start_roll():
		p.consume_buffered_action()
		return
	if _elapsed >= _impact_at and not _hit_done:
		_hit_done = true
		_hitbox_on = true
		# Tahan mata kapak di batang sampai ayunan selesai.
		var rig: PixelKitRig = p.get_pixel_rig()
		if rig != null:
			rig.playback_speed = 0.0
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"swing")
		p.activate_melee_hitbox(1)
	elif _hitbox_on and _elapsed >= _impact_at + HIT_TIME:
		_hitbox_on = false
		p.deactivate_melee_hitbox()
	if _elapsed < DURATION:
		return
	if p.try_execute_buffered_action():
		return
	finished.emit(&"Move" if p.get_move_input().length_squared() > 0.01 else &"Idle", {})

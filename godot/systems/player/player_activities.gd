extends RefCounted
## Jam gerak milik pemain. Pemutaran ini tidak memberi item atau mengubah progres.
const Clips = preload("res://assets/rig_3d_v2/gerak/klip.gd")
const ActionMotion = preload("res://assets/rig_3d_v2/v2_action_motion.gd")
const IDLE: Array[String] = ["harian_napas", "harian_tengok", "harian_napas", "harian_regang", "harian_napas", "harian_garuk"]
const IDLE_KNIGHT: Array[String] = ["harian_napas", "harian_tengok", "harian_napas", "harian_regang", "harian_napas", "point"]
const IDLE_KNIGHT_LAYERS: Array[String] = ["harian_napas", "look_around", "harian_napas", "stretch", "harian_napas", "point"]
const IDLE_ARCHER: Array[String] = ["harian_napas", "harian_tengok", "harian_napas", "think", "harian_napas", "harian_regang"]
const IDLE_ARCHER_LAYERS: Array[String] = ["harian_napas", "look_around", "harian_napas", "think", "harian_napas", "stretch"]
const IDLE_MAGE: Array[String] = ["harian_napas", "think", "harian_napas", "pray", "harian_napas", "nod"]
const SEATED: Array[String] = ["santai_bangku", "santai_baca", "santai_regang", "santai_dermaga"]
const Traversal = preload("res://systems/player/player_traversal.gd")
var _landing: Vector2 = Vector2.INF
var _obstacle: StaticBody2D
var active: String = ""
var serial: int = 0
var _casting: bool = false
var _time: float = 0.0
var _speed: float = 1.0
var _leaving: bool = false
var _loop: bool = false
var _idle_i: int = 0
var _idle_weapon_class: String = ""
var _loco: String = ""
var _loco_t: float = 0.0
var _mode: String = ""
var _look: Vector2 = Vector2.ZERO
var _bridge_timer: float = 0.0
var _bridge: bool = false
var _combat_timer: float = 0.0
var _combat: bool = false
var _desk: bool = false
var _origin: Vector2
var _was_running: bool = false
var _step_mode: String = ""


func _play(p: Player, id: String, speed: float, portable: bool = false, existing: bool = false) -> void:
	var rig: PixelKitRig = p.get_pixel_rig()
	if rig == null:
		return
	var visual: ModularCharacterV2 = rig.get_v2_visual()
	if visual == null:
		return
	rig.face_vec(p.facing)
	visual.portable_seat = portable
	visual.scene_has_prop = existing
	rig.playback_speed = speed
	rig.position.y = p._compute_pixel_rig_y()
	rig.rotation = 0.0
	rig.scale = Vector2.ONE
	rig.restart(id)


func crossing() -> bool:
	return _landing.is_finite()


func obstacle_prompt(p: Player) -> String:
	if not active.is_empty() or not p.state_machine.current_state_name() in [&"Idle", &"Move"]:
		return ""
	var body: StaticBody2D = Traversal.obstacle(p)
	if body == null:
		return ""
	if String(body.name).contains("Cliff"):
		return "motion_wall_prompt"
	return "motion_vault_prompt" if Traversal.landing(p, body).is_finite() else ""


func try_obstacle(p: Player, requested: String = "") -> bool:
	if not active.is_empty() or not p.state_machine.current_state_name() in [&"Idle", &"Move"]:
		return false
	var body: StaticBody2D = Traversal.obstacle(p)
	if body == null:
		return false
	if String(body.name).contains("Cliff") and requested in ["", "jelajah_dinding"]:
		return start(p, "jelajah_dinding", false, 1.35)
	if requested not in ["", "jelajah_pagar"]:
		return false
	var destination: Vector2 = Traversal.landing(p, body)
	if not destination.is_finite():
		return false
	p.update_facing(destination - p.global_position)
	if not start(p, "jelajah_pagar", false, 1.95):
		return false
	_landing = destination
	_obstacle = body
	return true


func choose(p: Player, id: String) -> bool:
	if not Clips.CLIPS.has(id) or p.get_tree().paused or p.cast_anim_t > 0.0 or p.attack_hold_time > 0.0:
		return false
	if p._is_sitting:
		if not SEATED.has(id) or _leaving:
			return false
		return start(p, id, true)
	if not p.state_machine.is_in(&"Idle") and not p.state_machine.is_in(&"Move"):
		return false
	if id in ["jelajah_pagar", "jelajah_dinding"] and try_obstacle(p, id):
		return true
	if id == "santai_bangku":
		var target: Area2D = p.get_focused_interactable()
		if target is SeatInteractable:
			target.interact(p)
			return p._is_sitting
	if id == "santai_dermaga":
		var water: Vector2 = _nearby_water(p)
		if water != Vector2.ZERO:
			p.update_facing(water)
	return start(p, id, id.begins_with("santai_") or id in ["harian_napas", "harian_jalan", "harian_lari", "jelajah_senyap", "jelajah_titi"])


func _nearby_water(p: Player) -> Vector2:
	for i: int in [0, 1, -1, 2, -2, 3, -3, 4]:
		var dir: Vector2 = p.facing.rotated(i * PI / 4.0)
		if PlayerWaterNav.is_point_in_water(p, p.global_position + PlayerWaterNav.FOOT_OFFSET + dir * 13.0):
			return dir
	return Vector2.ZERO


func _clip_duration(visual: ModularCharacterV2, id: String, leaving: bool = false) -> float:
	if visual == null or visual.supports_activity_clip(id):
		return Clips.duration(id)
	if leaving or crossing():
		return Clips.duration(id)
	var fallback_dur: float = visual.activity_clip_duration(id)
	return fallback_dur if fallback_dur > 0.0 else Clips.duration(id)


func _weapon_class_for(p: Player) -> String:
	var rig: PixelKitRig = p.get_pixel_rig()
	var visual: ModularCharacterV2 = rig.get_v2_visual() if rig != null else null
	var style: String = visual.weapon_style if visual != null else ""
	if style == "greatsword":
		return "greatsword"
	if style == "bow":
		return "bow"
	if style == "archstaff" or style == "staff":
		return "staff"
	var wid: String = rig.get_weapon_id() if rig != null else ""
	if wid.is_empty() and GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id != &"":
		wid = String(GameStateStore.ref.equipped_weapon_id)
	if wid.contains("greatsword"):
		return "greatsword"
	if wid.contains("bow"):
		return "bow"
	if wid.contains("staff"):
		return "staff"
	return "default"


func _idle_sequence_for(p: Player) -> Array[String]:
	var rig: PixelKitRig = p.get_pixel_rig()
	var visual: ModularCharacterV2 = rig.get_v2_visual() if rig != null else null
	var has_gerak: bool = visual != null and visual.supports_activity_clip("harian_napas")
	match _weapon_class_for(p):
		"greatsword":
			return IDLE_KNIGHT if has_gerak else IDLE_KNIGHT_LAYERS
		"bow":
			return IDLE_ARCHER if has_gerak else IDLE_ARCHER_LAYERS
		"staff":
			return IDLE_MAGE
		_:
			return IDLE


func _action_motion_duration(id: String) -> float:
	if not ActionMotion.is_pose(id):
		return Clips.duration("harian_napas")
	var count: int = ActionMotion.frame_count(id)
	var total: float = 0.0
	for i: int in range(count):
		total += ActionMotion.frame_duration(id, i)
	if total <= 0.0:
		return Clips.duration("harian_napas")
	if ActionMotion.is_loop(id) and total < 1.6:
		return total * 2.0
	return total


func _loco_duration(visual: ModularCharacterV2, id: String) -> float:
	if not Clips.CLIPS.has(id):
		return _action_motion_duration(id)
	if visual == null or visual.supports_activity_clip(id):
		return Clips.duration(id)
	if id == "harian_napas":
		return Clips.duration(id)
	return visual.activity_clip_duration(id)


func start(p: Player, id: String, loop: bool = false, speed: float = 1.0, existing: bool = false) -> bool:
	if not Clips.CLIPS.has(id) or p.get_pixel_rig() == null or p.get_pixel_rig().get_v2_visual() == null:
		return false
	var visual: ModularCharacterV2 = p.get_pixel_rig().get_v2_visual()
	var supported: bool = visual.supports_activity_clip(id)
	# Sesi pancing memakai joran prosedural FishingSpot bila atlas gerak/ tidak lengkap.
	if id == "kerja_pancing" and existing and not supported:
		return false
	if not p._is_sitting and not p.state_machine.current_state_name() in [&"Idle", &"Move"]:
		return false
	if p.state_machine.is_in(&"Move"):
		p.state_machine.transition_to(&"Idle")
	var already_seated: bool = p._is_sitting and SEATED.has(active)
	clear(p)
	active = id
	_casting = supported and id == "kerja_pancing" and existing
	_step_mode = id if id in ["jelajah_senyap", "jelajah_titi"] else ""
	_speed = speed
	_time = 1.24 if (supported and already_seated and id == "santai_bangku") else 0.0
	_loop = loop
	_origin = p.global_position
	_desk = supported and not p._is_sitting and SEATED.has(id)
	if id == "santai_dermaga" and _nearby_water(p) != Vector2.ZERO:
		_desk = false
	p.velocity = Vector2.ZERO
	_play(p, id, 0.0, _desk, existing)
	if loop:
		p._refresh_interact_prompt()
	return true


func end_cast(p: Player, reel: bool) -> void:
	_casting = false
	if reel:
		_time = 2.58
		_speed = 1.8
	else:
		stop(p)


func land_on_bank(p: Player) -> void:
	# Pendakian sudah berakhir di tanah. Mainkan bagian menekuk lutut dan bangkit saja.
	var rig: PixelKitRig = p.get_pixel_rig()
	var visual: ModularCharacterV2 = rig.get_v2_visual() if rig != null else null
	if visual != null and not visual.supports_activity_clip("jelajah_darat"):
		return
	if start(p, "jelajah_darat", false, 1.5):
		_time = Clips.duration(active) * .58
		p.get_pixel_rig().get_v2_visual().seek_activity(int(.58 * Clips.count(active)))


func begin_stand() -> bool:
	if active.is_empty() or not SEATED.has(active) or _leaving:
		return false
	_leaving = true
	_time = 2.51
	return true


func clear(p: Player) -> void:
	serial += 1
	if crossing() and p.get_pixel_rig() != null:
		p.get_pixel_rig().position = Vector2(0, p._compute_pixel_rig_y())
	_landing = Vector2.INF
	_obstacle = null
	_casting = false
	_step_mode = ""
	if not active.is_empty() and p.get_pixel_rig() != null:
		var rig: PixelKitRig = p.get_pixel_rig()
		var v: ModularCharacterV2 = rig.get_v2_visual()
		if v != null:
			v.portable_seat = false
			v.scene_has_prop = false
		if rig.current_action == active:
			rig.playback_speed = 1.0
		rig.set_v2_lift(0.0)
	active = ""
	_loop = false
	_leaving = false
	_loco = ""
	_loco_t = 0.0
	_mode = ""
	_was_running = false
	_idle_i = 0
	_idle_weapon_class = ""
	_combat_timer = 0.0


func stop(p: Player) -> void:
	_step_mode = ""
	if active.is_empty() or p._is_sitting:
		p._refresh_interact_prompt()
		return
	clear(p)
	p.play_directional_anim("idle", false)
	p._refresh_interact_prompt()


func shows_stop() -> bool:
	return (_loop and not active.is_empty()) or is_careful()


func tick(p: Player, delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if active.is_empty():
		return
	if p.get_pixel_rig() == null or p.global_position.distance_squared_to(_origin) > 784.0:
		stop(p)
		return
	if not p._is_sitting and ((not crossing() and p.get_move_input().length_squared() > .01) or Input.is_action_just_pressed(&"attack") or Input.is_action_just_pressed(&"roll") or Input.is_action_just_pressed(&"skill")):
		var keep_step: String = _step_mode if p.get_move_input().length_squared() > .01 else ""
		stop(p)
		_step_mode = keep_step
		if not keep_step.is_empty():
			p._refresh_interact_prompt()
		return
	var rig: PixelKitRig = p.get_pixel_rig()
	var visual: ModularCharacterV2 = rig.get_v2_visual()
	if _leaving and active != "santai_bangku":
		active = "santai_bangku"
		_play(p, active, 0, _desk)
	var supported: bool = visual != null and visual.supports_activity_clip(active)
	_time += delta * (4.0 if _leaving else _speed)
	if supported and _casting and _time >= 2.36:
		_time = 1.48 + fmod(_time - 1.48, .88)
	var duration: float = _clip_duration(visual, active, _leaving)
	var safe_duration: float = maxf(duration, 0.001)
	if supported and active == "santai_bangku" and not _leaving and _time >= 2.51:
		_time = 1.24 + fmod(_time - 1.24, 1.27)
	if crossing():
		rig.position = Vector2(0, p._compute_pixel_rig_y()) + (_landing - _origin) * smoothstep(.06, .94, _time / safe_duration)
	if _time >= duration:
		if crossing() and is_instance_valid(_obstacle) and Traversal.landing(p, _obstacle).is_equal_approx(_landing):
			p.global_position = _landing
			p.mark_safe_land_pos()
			PlayerFeedbackFx.spawn_skid_dust(p.get_parent(), p.global_position, p.facing)
		if _leaving and p._is_sitting:
			p.finish_seat_exit()
			return
		if not _loop or _leaving:
			stop(p)
			return
		_time = fmod(_time, safe_duration)
	if visual != null:
		var frame: int = mini(int(_time / safe_duration * float(Clips.count(active))), Clips.count(active) - 1)
		visual.seek_activity(frame)
		if supported and Clips.Props.HEIGHTS.has(active):
			var h: float = float(Clips.Props.HEIGHTS[active][frame])
			if active == "jelajah_tepi":
				h -= 26.0 * smoothstep(.70, 1.0, _time / safe_duration)
			if active in ["jelajah_dinding", "jelajah_darat"]:
				h *= smoothstep(0.0, .16, _time / safe_duration)
			rig.set_v2_lift(h * .934)


func is_careful() -> bool:
	return not _step_mode.is_empty()


func locomotion(p: Player, moving: bool, sprinting: bool, delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if not active.is_empty():
		return
	if p.cast_anim_t > 0.0 or p.attack_hold_time >= .12:
		_loco = ""
		_loco_t = 0.0
		_mode = ""
		_idle_i = 0
		_idle_weapon_class = ""
		return
	var rig: PixelKitRig = p.get_pixel_rig()
	var visual: ModularCharacterV2 = rig.get_v2_visual() if rig != null else null
	if rig == null or visual == null:
		p.play_directional_anim(("run" if sprinting else "walk") if moving else "idle", moving)
		return
	_loco_t = fmod(_loco_t + delta, 3600.0)
	var next: String = _loco
	var mode: String = ("run" if sprinting else "walk") if moving else "idle"
	_combat_timer -= delta
	if _combat_timer <= 0.0:
		_combat_timer = .2
		_combat = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id != &"" and p.is_in_combat()
	if _combat and not is_careful():
		_loco = ""
		_mode = ""
		_was_running = false
		p.play_directional_anim(mode, moving)
		return
	if moving:
		_bridge_timer -= delta
		if _bridge_timer <= 0.0:
			_bridge_timer = .16
			_bridge = PlayerWaterNav.is_point_on_bridge(p, p.global_position)
		if not _step_mode.is_empty():
			mode = _step_mode
		elif _bridge and not sprinting:
			mode = "jelajah_titi"
	var turn: bool = moving and sprinting and _was_running and _look.dot(p.facing) < -.6
	var pose_finished: bool = (
		not next.is_empty()
		and not Clips.CLIPS.has(next)
		and ActionMotion.is_pose(next)
		and not ActionMotion.is_loop(next)
		and rig.current_action == next
		and rig.is_v2_action_finished()
	)
	var done: bool = next.is_empty() or pose_finished or _loco_t >= _loco_duration(visual, next) / maxf(rig.playback_speed, .01)
	if mode.begins_with("jelajah_"):
		next = mode
	elif moving:
		if not visual.supports_activity_clip("harian_jalan"):
			next = "harian_lari" if sprinting else "harian_jalan"
		elif turn:
			next = "jelajah_putar"
		elif mode != _mode:
			next = "harian_pacu" if sprinting else ("harian_rem" if _was_running else "harian_mulai")
		elif done:
			next = "harian_lari" if sprinting else "harian_jalan"
	elif _mode != "idle":
		if not visual.supports_activity_clip("harian_napas"):
			next = "harian_napas"
		else:
			next = ("jelajah_rem" if _was_running else "harian_henti") if _mode != "" else "harian_napas"
		_idle_i = 0
		_idle_weapon_class = _weapon_class_for(p)
	elif done:
		var wclass: String = _weapon_class_for(p)
		var seq: Array[String] = _idle_sequence_for(p)
		if wclass != _idle_weapon_class:
			_idle_weapon_class = wclass
			_idle_i = 0
		elif _idle_i >= 0 and _idle_i < seq.size() and seq[_idle_i] == next:
			_idle_i = (_idle_i + 1) % seq.size()
		else:
			_idle_i = 0
		next = seq[_idle_i]
	if next != _loco or rig.current_action != next:
		var speed: float = 1.0
		if next in ["jelajah_rem", "jelajah_putar"] and visual.supports_activity_clip(next):
			speed = 3.4
		_play(p, next, speed)
		if turn and visual.supports_activity_clip(next):
			rig.face_vec(_look)
		_loco_t = 0.0
		_loco = next
	elif moving and (next != "jelajah_putar" or not visual.supports_activity_clip(next)):
		rig.face_vec(p.facing)
	if next in ["harian_jalan", "harian_lari"]:
		rig.playback_speed = float(p.locomotion_gait(p.velocity.length(), sprinting)["playback"])
	_look = p.facing
	_was_running = moving and sprinting
	_mode = mode

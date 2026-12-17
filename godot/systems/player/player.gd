class_name Player
extends CharacterBody2D

const V3_COMBO_MOTION = preload("res://assets/rig_3d_v2/v2_combo_motion.gd")
const V3_COMBO_SHEET: String = "res://assets/rig_3d_v2/human_doll_2d_v2_%s_8dir.png"
const PROJECTILE_SCENE: PackedScene = preload("res://systems/combat/projectile.tscn")
const PIXEL_KIT_RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const MC_PIXEL_SKIN: String = "hero_arka_v7"
const PIXEL_KIT_FEET_Y: float = -28.0
const PIXEL_KIT_SIT_Y: float = -24.0
## Ground speed (px/s) of a planted foot at playback 1.0, from the V2 sheets
## (leg swing in tools/v2_items/v2_bake_rig.gd, 8 frames at 10 fps walk / 14 fps run).
const GAIT_FOOT_SPEED_WALK: float = 40.6
const GAIT_FOOT_SPEED_RUN: float = 91.0
const GAIT_CYCLE_WALK: float = 0.8
const GAIT_CYCLE_RUN: float = 8.0 / 14.0
const GAIT_MIN_PLAYBACK: float = 0.6
## Faster than this the legs look frantic; a small slide reads better.
const GAIT_MAX_PLAYBACK_WALK: float = 1.7
const GAIT_MAX_PLAYBACK_RUN: float = 1.35
const CHARGE_TRIGGER_TIME: float = 0.42
const CHARGE_TYPE2_AURA_START: float = 0.10
const CHARGE_TYPE1_AURA_START: float = 0.14

@export var move_speed: float = 92.0
@export var roll_speed: float = 195.0
@export var charge_vfx_type: int = 2

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var camera: Camera2D = $Camera2D
@onready var state_machine: StateMachine = $StateMachine
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var melee_hitbox: Hitbox = $MeleeHitbox
@onready var melee_shape: CollisionShape2D = $MeleeHitbox/CollisionShape2D
@onready var interact_finder: Area2D = $InteractFinder
@onready var torch_light: PointLight2D = $TorchLight
@onready var combat_anim: AnimationPlayer = get_node_or_null("CombatAnim") as AnimationPlayer

var facing: Vector2 = Vector2.DOWN
var combo_step: int = 0
var combo_window: float = 0.0
## Rantai Jurus: index jurus yang sedang/terakhir dimainkan (-1 = rantai belum mulai/putus).
var chain_index: int = -1
var chain_move_id: StringName = &""
## Alat pratinjau dapat menampilkan animasi dasar senjata secara terpisah.
var use_weapon_clips: bool = false
var chain_weapon_id: StringName = &""
var attack_buffered: bool = false
var _buffered_action: StringName = &""
var _buffer_timer: float = 0.0
var attack_hold_time: float = 0.0
var roll_cooldown: float = 0.0
var fireball_cooldown: float = 0.0
var cast_anim_t: float = 0.0 ## sisa waktu pose merapal (anim cast_*), menahan anim diam/jalan
var stamina_delay: float = 0.0
var counter_ready_timer: float = 0.0 ## jendela aktif Serangan Balik pasca Elak Sempurna
var _perfect_dodge_used_in_roll: bool = false
var combo_momentum: int = 0 ## tumpukan momentum kombo tempur (0..99)
var combo_momentum_timer: float = 0.0 ## sisa waktu sebelum momentum kombo hangus
const AIM_RANGE: float = 60.0
const AIM_RANGE_RANGED: float = 145.0

var invuln_timer: float = 0.0
var pending_knockback: Vector2 = Vector2.ZERO
var _hurt_flash_t: float = 0.0
var _last_seen_level: int = 1
var _status_fx: PlayerFeedbackFx = null

const CameraRig = preload("res://systems/player/player_camera_rig.gd")
var _cam_rig: CameraRig = CameraRig.new()
var _smoothing_restore_frames: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _interactables: Array[Area2D] = []
var _rig: Node2D = null
var _pixel_rig: PixelKitRig = null
var _charge_aura: SlashVfx.ChargeAuraNode = null
var _charge_spin_t: float = 0.0
var _charge_spin_step_accum: float = 0.0
var _hurt_recoil_tw: Tween = null
var _footstep_distance: float = 0.0
var _last_footstep_position: Vector2 = Vector2.ZERO
var _step_side_alt: bool = false
const Activities = preload("res://systems/player/player_activities.gd")
var activities: Activities = Activities.new()
var _seat_exit: Vector2
var _seat_anchor: Vector2
var _obstacle_prompt: String = ""
var _is_sitting: bool = false
var _seat_cushion_y: float = 0.0
var _last_shader_pos: Vector2 = Vector2(-9999.0, -9999.0)
var _interact_poll_t: float = 0.0
var _interact_lock_t: float = 0.0
var _last_prompt_text: String = ""
var _last_prompt_visible: bool = false
var _focused_interactable: Area2D = null
var _focus_marker: Polygon2D = null
var _focus_bob_phase: float = 0.0
var _torch_flicker_phase: float = 0.0
var _water_fx: SwimWaterFx = null
var _water_lift_y: float = 0.0
var _water_visual_on: bool = false
var _water_moving: bool = false
var _safe_land_pos: Vector2 = Vector2.ZERO
var _chop_query_shape: CircleShape2D = null
var _chop_query_params: PhysicsShapeQueryParameters2D = null


func _ready() -> void:
	_rng.randomize()
	_last_footstep_position = global_position
	_safe_land_pos = global_position
	_sync_player_shader_pos(true)
	_setup_rig()
	_setup_focus_marker()
	_apply_skin(GameStateStore.ref.skin_id)
	_setup_torch_light()
	_refresh_torch_visibility(GameStateStore.ref.world_hour)
	melee_hitbox.source = self
	melee_shape.shape = melee_shape.shape.duplicate() as Shape2D
	hurtbox.hurt.connect(_on_hurtbox_hurt)
	interact_finder.area_entered.connect(_on_interact_area_entered)
	interact_finder.area_exited.connect(_on_interact_area_exited)
	EventsBus.ref.skin_changed.connect(_apply_skin)
	EventsBus.ref.dialogue_requested.connect(_on_dialogue_requested)
	EventsBus.ref.dialogue_finished.connect(_on_dialogue_finished)
	EventsBus.ref.quest_updated.connect(_refresh_interact_prompt)
	EventsBus.ref.time_of_day_changed.connect(_refresh_torch_visibility)
	_last_seen_level = GameStateStore.ref.level if GameStateStore.ref != null else 1
	EventsBus.ref.inventory_changed.connect(_sync_rig_weapon)
	EventsBus.ref.player_stats_changed.connect(_on_player_stats_changed)
	if state_machine != null and not state_machine.transitioned.is_connected(_on_state_transitioned):
		state_machine.transitioned.connect(_on_state_transitioned)


func _exit_tree() -> void:
	if _hurt_recoil_tw != null and _hurt_recoil_tw.is_valid():
		_hurt_recoil_tw.kill()
	_hurt_recoil_tw = null
	_chop_query_params = null
	_chop_query_shape = null
	if _cam_rig != null:
		_cam_rig.reset()
	if camera != null:
		camera.offset = Vector2.ZERO
	HitStop.cancel()
	RenderingServer.global_shader_parameter_set(&"player_world_pos", Vector2(-9999.0, -9999.0))
	if EventsBus.ref != null:
		if EventsBus.ref.skin_changed.is_connected(_apply_skin):
			EventsBus.ref.skin_changed.disconnect(_apply_skin)
		if EventsBus.ref.dialogue_requested.is_connected(_on_dialogue_requested):
			EventsBus.ref.dialogue_requested.disconnect(_on_dialogue_requested)
		if EventsBus.ref.dialogue_finished.is_connected(_on_dialogue_finished):
			EventsBus.ref.dialogue_finished.disconnect(_on_dialogue_finished)
		if EventsBus.ref.quest_updated.is_connected(_refresh_interact_prompt):
			EventsBus.ref.quest_updated.disconnect(_refresh_interact_prompt)
		if EventsBus.ref.time_of_day_changed.is_connected(_refresh_torch_visibility):
			EventsBus.ref.time_of_day_changed.disconnect(_refresh_torch_visibility)
		if EventsBus.ref.inventory_changed.is_connected(_sync_rig_weapon):
			EventsBus.ref.inventory_changed.disconnect(_sync_rig_weapon)
		if EventsBus.ref.player_stats_changed.is_connected(_on_player_stats_changed):
			EventsBus.ref.player_stats_changed.disconnect(_on_player_stats_changed)


func trigger_hurt_flash(dur: float = 0.13) -> void:
	_hurt_flash_t = maxf(0.0, dur)
	if _hurt_flash_t > 0.0:
		var flash_col: Color = Color(2.2, 0.72, 0.72, 0.96)
		if sprite != null:
			sprite.modulate = flash_col
		if _rig != null:
			_rig.modulate = flash_col


func _on_player_stats_changed() -> void:
	_sync_rig_weapon()
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if gs.stamina <= 0.0:
		_update_charge_aura(0.0)
	if gs.level > _last_seen_level:
		_last_seen_level = gs.level
		if get_parent() != null and is_inside_tree():
			PlayerFeedbackFx.spawn_level_up(get_parent(), self)
			DamageNumber.spawn_styled(get_parent(), global_position + Vector2(0.0, -10.0), "LV.%d!" % gs.level, &"level_up")
	elif gs.level < _last_seen_level:
		_last_seen_level = gs.level


func _sync_player_shader_pos(force: bool = false) -> void:
	var target: Vector2 = global_position + Vector2(0.0, -10.0)
	if force or target.distance_squared_to(_last_shader_pos) > 0.25:
		_last_shader_pos = target
		RenderingServer.global_shader_parameter_set(&"player_world_pos", target)


func _physics_process(delta: float) -> void:
	if is_finite(delta) and delta > 0.0:
		_focus_bob_phase = fmod(_focus_bob_phase + delta * 8.0, TAU)
	activities.tick(self, delta)
	_sync_player_shader_pos()
	_update_footsteps()
	if _interact_lock_t > 0.0:
		_interact_lock_t = maxf(0.0, _interact_lock_t - delta)
	var smoothing_restoring: bool = _smoothing_restore_frames > 0
	if _smoothing_restore_frames > 0:
		_smoothing_restore_frames -= 1
		if camera != null:
			camera.reset_smoothing()
			camera.force_update_scroll()
			if _smoothing_restore_frames == 0:
				camera.position_smoothing_enabled = true
	if combo_window > 0.0:
		combo_window = maxf(0.0, combo_window - delta)
		if combo_window <= 0.0 and not state_machine.is_in(&"Attack"):
			combo_step = 0
			reset_combo_chain()
	if roll_cooldown > 0.0:
		roll_cooldown = maxf(0.0, roll_cooldown - delta)
	if fireball_cooldown > 0.0:
		fireball_cooldown = maxf(0.0, fireball_cooldown - delta)
		cast_anim_t = maxf(0.0, cast_anim_t - delta)
	if torch_light != null and torch_light.enabled:
		if is_finite(delta) and delta > 0.0:
			_torch_flicker_phase = fmod(_torch_flicker_phase + delta * 8.0, TAU)
		var base_e: float = float(torch_light.get_meta(&"base_energy", 0.85))
		torch_light.energy = base_e + 0.04 * sin(_torch_flicker_phase)
	if stamina_delay > 0.0:
		stamina_delay = maxf(0.0, stamina_delay - delta)
	if counter_ready_timer > 0.0:
		counter_ready_timer = maxf(0.0, counter_ready_timer - delta)
	if combo_momentum_timer > 0.0:
		combo_momentum_timer = maxf(0.0, combo_momentum_timer - delta)
		if combo_momentum_timer <= 0.0:
			combo_momentum = 0
	if _hurt_flash_t > 0.0:
		_hurt_flash_t = maxf(0.0, _hurt_flash_t - delta)
	if invuln_timer > 0.0:
		invuln_timer = maxf(0.0, invuln_timer - delta)
		if invuln_timer <= 0.0 and not state_machine.is_in(&"Roll") and not state_machine.is_in(&"Dead"):
			hurtbox.set_invulnerable(false)
	var gs_mod: GameStateStore = GameStateStore.ref
	if sprite != null:
		var target_mod: Color = Color.WHITE
		if _hurt_flash_t > 0.0:
			# Kilat kena pukul merah-putih tegas — tidak pernah ditimpa status tint!
			target_mod = Color(2.2, 0.72, 0.72, 0.96)
		elif state_machine.is_in(&"Roll"):
			target_mod = Color(0.88, 0.96, 1.08, 0.76)
		else:
			var st_tint: Color = StatusEffects.dominant_tint(gs_mod.active_statuses) if (gs_mod != null and gs_mod.has_any_status()) else Color.WHITE
			var alpha_val: float = 1.0
			if invuln_timer > 0.0 and not state_machine.is_in(&"Dead"):
				# Kedipan kebal (i-frame blink) berirama tiap 0,075 dtk agar jendela aman terbaca seketika
				alpha_val = 0.48 if (int(floorf(invuln_timer / 0.075)) % 2 == 0) else 0.96
			target_mod = Color(st_tint.r, st_tint.g, st_tint.b, alpha_val)
		sprite.modulate = target_mod
	# Sinkronisasi lazy aura status elemental di tubuh Arka (0 beban saat sehat)
	if gs_mod != null and gs_mod.has_any_status():
		if _status_fx == null:
			_status_fx = PlayerFeedbackFx.create_status_aura()
			add_child(_status_fx)
		_status_fx.sync_statuses(gs_mod.active_statuses)
	elif _status_fx != null and _status_fx.has_active_status_vfx():
		_status_fx.sync_statuses({})
	if camera != null and _cam_rig != null and not smoothing_restoring:
		var cutscene_cam_active: bool = StoryManager.ref != null and (
			StoryManager.ref.is_in_cutscene() or StoryManager.ref.is_controlling_camera()
		)
		if cutscene_cam_active:
			_cam_rig.sync_pause_clock(true)
		else:
			var shake_str: float = float(gs_mod.get("camera_shake_strength")) if (gs_mod != null and "camera_shake_strength" in gs_mod) else 1.0
			var la_on: bool = bool(gs_mod.get("camera_look_ahead")) if (gs_mod != null and "camera_look_ahead" in gs_mod) else true
			var aim_mode: StringName = &"move"
			if state_machine != null:
				if state_machine.is_in(&"Locked") or state_machine.is_in(&"Dead"):
					aim_mode = &"locked"
				elif state_machine.is_in(&"Attack") or state_machine.is_in(&"Charge"):
					var wpn_cam: WeaponData = current_weapon() if (gs_mod != null and gs_mod.equipped_weapon_id != &"") else null
					var is_ranged_wpn: bool = wpn_cam != null and (wpn_cam.weapon_type == "bow" or wpn_cam.weapon_type == "staff")
					if is_ranged_wpn:
						aim_mode = &"ranged_aim"
					elif state_machine.is_in(&"Charge"):
						aim_mode = &"melee_charge"
			var is_indoor: bool = (
				(gs_mod != null and gs_mod.is_indoor)
				or (get_parent() != null and (bool(get_parent().get_meta("is_interior", false)) or bool(get_parent().get_meta("is_indoor", false))))
				or camera.zoom.x >= 1.35
			)
			var tree_paused: bool = get_tree() != null and get_tree().paused
			camera.offset = _cam_rig.step(delta, velocity, facing, aim_mode, is_indoor, shake_str, la_on, -1.0, tree_paused)

	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		_pixel_rig.modulate = sprite.modulate
		if _charge_spin_t > 0.0:
			if state_machine != null and not state_machine.is_in(&"Charge"):
				_charge_spin_t = 0.0
				_charge_spin_step_accum = 0.0
				_pixel_rig.face_vec(facing)
			else:
				_charge_spin_t = maxf(0.0, _charge_spin_t - delta)
				_charge_spin_step_accum += delta
				while _charge_spin_step_accum >= 0.036:
					_charge_spin_step_accum -= 0.036
					_pixel_rig.rotate_step(1)
				if _charge_spin_t <= 0.0:
					_pixel_rig.face_vec(facing)
	elif _rig != null:
		_rig.modulate = sprite.modulate
		var is_atk: bool = state_machine.is_in(&"Attack") or state_machine.is_in(&"Charge")
		var is_run: bool = state_machine.is_in(&"Roll") or (state_machine.is_in(&"Move") and velocity.length() > move_speed * 1.1)
		var is_lunge: bool = state_machine.is_in(&"Attack") and velocity.length() > 80.0
		_rig.call("sync_external", delta, is_atk, is_run, is_lunge)

	if _buffer_timer > 0.0:
		_buffer_timer = maxf(0.0, _buffer_timer - delta)
		if _buffer_timer <= 0.0:
			_buffered_action = &""
	if state_machine.current_state_name() in [&"Attack", &"Chop", &"Roll", &"Charge", &"Hurt"]:
		if Input.is_action_just_pressed(&"roll") or (Input.is_action_just_pressed(&"sprint") and can_sprint_tap_roll()):
			buffer_action(&"roll")
		elif Input.is_action_just_pressed(&"attack"):
			buffer_action(&"attack")
		elif Input.is_action_just_pressed(&"skill"):
			buffer_action(&"skill")

	if _can_hold_charge(state_machine.current_state_name()) and Input.is_action_pressed(&"attack"):
		attack_hold_time += delta
		if attack_hold_time >= CHARGE_TRIGGER_TIME:
			try_start_charge_spin()
	else:
		attack_hold_time = 0.0
	var aura_start: float = CHARGE_TYPE2_AURA_START if charge_vfx_type == 2 else CHARGE_TYPE1_AURA_START
	var hold_ratio: float = clampf(inverse_lerp(aura_start, CHARGE_TRIGGER_TIME, attack_hold_time), 0.0, 1.0)
	_update_charge_aura(hold_ratio if gs_mod != null and gs_mod.stamina > 0.0 else 0.0)

	if not _interactables.is_empty() or _last_prompt_visible or state_machine.is_in(&"Move"):
		_interact_poll_t += delta
		if _interact_poll_t >= 0.08:
			_interact_poll_t = 0.0
			_obstacle_prompt = activities.obstacle_prompt(self) if _interactables.is_empty() else ""
			_refresh_interact_prompt()
		_update_focus_marker()


func current_weapon() -> WeaponData:
	return ItemDatabase.get_weapon(GameStateStore.ref.equipped_weapon_id)


func _update_footsteps() -> void:
	var traveled: float = global_position.distance_to(_last_footstep_position)
	_last_footstep_position = global_position
	if not state_machine.is_in(&"Move") or traveled <= 0.05:
		_footstep_distance = 0.0
		return
	_footstep_distance += traveled
	var is_run: bool = velocity.length() > move_speed * 1.05
	var stride: float = locomotion_step_length(velocity.length(), is_run)
	if _footstep_distance < stride:
		return
	_footstep_distance = fmod(_footstep_distance, stride)
	var surf: StringName = _surface_underfoot()
	var biome: StringName = detect_biome_at(global_position)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_footstep(surf, is_run, biome)
	_spawn_surface_step_fx(surf, biome)


## Playback that keeps the planted foot moving at `speed` px/s. Only sprinting uses the run cycle,
## so walking and running always look different.
## A speed of ~0 (the first frame of Move) is treated as normal speed.
func locomotion_gait(speed: float, sprinting: bool = false) -> Dictionary:
	var spd: float = speed if speed > 1.0 else (move_speed * 1.5 if sprinting else move_speed)
	if sprinting:
		return {"action": "run", "playback": clampf(spd / GAIT_FOOT_SPEED_RUN, 1.0, GAIT_MAX_PLAYBACK_RUN)}
	return {"action": "walk", "playback": clampf(spd / GAIT_FOOT_SPEED_WALK, GAIT_MIN_PLAYBACK, GAIT_MAX_PLAYBACK_WALK)}


## Distance travelled between two visible foot contacts at `speed` (2 contacts per cycle).
func locomotion_step_length(speed: float, sprinting: bool = false) -> float:
	var spd: float = speed if speed > 1.0 else move_speed
	var cycle: float = GAIT_CYCLE_RUN if sprinting else GAIT_CYCLE_WALK
	return spd * cycle / (2.0 * float(locomotion_gait(speed, sprinting)["playback"]))


static func classify_terrain_atlas(ac: Vector2i) -> StringName:
	if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
		return &"water"
	if ac.y == 0 and ac.x >= 0 and ac.x < 4:
		return &"grass"
	if ac.y == 0 and ac.x >= 4 and ac.x < 8:
		return &"dirt"
	if ac.y == 0 and ac.x >= 8 and ac.x < 12:
		return &"sand"
	if (ac.y == 1 and ac.x >= 0 and ac.x < 4) or (ac.y == 9 and ac.x >= 0 and ac.x < 8):
		return &"stone"
	if ac.y == 1 and ac.x >= 4 and ac.x < 8:
		return &"snow"
	if ac.y == 1 and ac.x >= 8 and ac.x < 12:
		return &"swamp"
	return &"dirt"


func _surface_underfoot() -> StringName:
	return detect_surface_at(global_position)


static func _is_cave_drip_puddle(local_pos: Vector2) -> bool:
	for pd_v: Dictionary in CaveAtmosphereFx.DRIP_PUDDLES:
		var pc: Vector2 = pd_v["pos"] as Vector2
		var prx: float = float(pd_v["rx"]) + 3.0
		var pry: float = float(pd_v["ry"]) + 3.0
		var pdx: float = (local_pos.x - pc.x) / maxf(1.0, prx)
		var pdy: float = (local_pos.y - pc.y) / maxf(1.0, pry)
		if (pdx * pdx + pdy * pdy) <= 1.0:
			return true
	return false


func detect_surface_at(world_pos: Vector2, map_context: Node = null) -> StringName:
	var search_root: Node = map_context
	if search_root == null:
		var gs: GameStateStore = GameStateStore.ref
		if gs != null and gs.is_indoor:
			var base_in: String = gs.current_map.get_file().get_basename().to_lower()
			if base_in == "arena":
				return &"sand" if Rect2(96.0, 86.0, 256.0, 178.0).has_point(world_pos) else &"stone"
			if base_in == "inn":
				if Rect2(18.0, 24.0, 134.0, 128.0).has_point(world_pos) or Rect2(218.0, 268.0, 44.0, 52.0).has_point(world_pos):
					return &"stone"
				return &"wood"
			if base_in == "home":
				if Rect2(24.0, 56.0, 44.0, 36.0).has_point(world_pos):
					return &"stone"
				return &"wood"
			if base_in in ["temple", "arsip", "cathedral_hall", "balai_dewan", "garnisun_hall"]:
				return &"stone"
			return &"wood"
		if gs != null and gs.is_dark_cave:
			return &"water" if _is_cave_drip_puddle(world_pos) else &"stone"
		var parent_node: Node = get_parent()
		if parent_node == null:
			return &"dirt"
		if parent_node.name == &"Chunks":
			var target_rid: StringName = WorldLayout.region_at(world_pos)
			for ch: Node in parent_node.get_children():
				if ch is Node2D and str(ch.get_meta("region_id", "")) == str(target_rid) and target_rid != &"":
					search_root = ch
					break
			if search_root == null:
				for ch2: Node in parent_node.get_children():
					var rid2: StringName = StringName(str(ch2.get_meta("region_id", "")))
					if WorldLayout.is_benua_id(rid2) and WorldLayout.get_rect(rid2).has_point(Vector2i(world_pos)):
						search_root = ch2
						break
		elif parent_node.name == &"YSorted" and parent_node.get_parent() != null:
			search_root = parent_node.get_parent()
		else:
			search_root = parent_node
	if search_root == null:
		var world: BenuaWorld = get_parent().get_parent() as BenuaWorld if get_parent() != null and get_parent().get_parent() is BenuaWorld else null
		if world != null and world.get_continent_terrain() != null:
			return world.get_continent_terrain().surface_at(world_pos)
		return &"dirt"

	var root_2d: Node2D = search_root as Node2D
	var local_pos: Vector2 = world_pos
	if root_2d != null:
		local_pos = root_2d.to_local(world_pos) if root_2d.is_inside_tree() else (world_pos - root_2d.position)

	# 1) Jembatan kayu resmi (BridgesData), dermaga DockBoatRig, & sprite Bridge* -> suara papan kayu
	var rid_cur: StringName = StringName(str(search_root.get_meta("region_id", search_root.name)).to_lower())
	if BridgesData.LIST.has(rid_cur):
		var br_list: Array = BridgesData.LIST[rid_cur] as Array
		for br_v: Variant in br_list:
			if Rect2(br_v as Rect2i).has_point(local_pos):
				return &"wood"
	var ys_node: Node = search_root.get_node_or_null("YSorted")
	for container_b: Node in [search_root, ys_node]:
		if container_b == null:
			continue
		for ch_b: Node in container_b.get_children():
			if ch_b is DockBoatRig:
				var dbr: DockBoatRig = ch_b as DockBoatRig
				var pr: Rect2 = dbr.get_pier_local_rect()
				if pr.size.x > 0.0 and pr.has_point(local_pos - dbr.position):
					return &"wood"
			elif ch_b is Sprite2D and ch_b.name.begins_with("Bridge"):
				var bspr: Sprite2D = ch_b as Sprite2D
				if bspr.texture != null:
					var bsz: Vector2 = bspr.texture.get_size() * bspr.scale
					var bpos: Vector2 = bspr.position - (bsz * 0.5 if bspr.centered else Vector2.ZERO)
					if Rect2(bpos, bsz).has_point(local_pos):
						return &"wood"

	# 1b) Genangan air hujan aktif di luar ruangan (kecuali salju) -> percikan air dangkal
	if rid_cur != &"snow" and WeatherOverlay.ref != null:
		var wet_now: float = WeatherOverlay.ref.get_wetness()
		if RainPuddles.is_puddle_at(world_pos, wet_now):
			return &"water"

	var cell: Vector2i = Vector2i(floori(local_pos.x / 16.0), floori(local_pos.y / 16.0))

	# 2) Petak ladang kebun warga -> tanah gembur
	for farm_name: String in ["FarmSoil", "GroundFarm"]:
		var farm_tml: TileMapLayer = search_root.get_node_or_null(farm_name) as TileMapLayer
		if farm_tml != null and farm_tml.get_cell_source_id(cell) != -1:
			return &"dirt"

	# 3) GroundTerrain (TileSet lumina_overworld.tres)
	var gter: TileMapLayer = search_root.get_node_or_null("GroundTerrain") as TileMapLayer
	if gter != null and gter.get_cell_source_id(cell) != -1:
		var ac: Vector2i = gter.get_cell_atlas_coords(cell)
		var chunk_id: String = str(search_root.get_meta("region_id", search_root.name)).to_lower()
		if chunk_id == "kakademi" and not (ac.y == 0 and ac.x < 4):
			return &"stone"
		return classify_terrain_atlas(ac)

	# 4) Fallback layer lama (cave, training_glade, dsb.)
	if bool(search_root.get_meta("is_dark_cave", false)):
		return &"water" if _is_cave_drip_puddle(local_pos) else &"stone"
	for wanted_name: String in ["GroundWater", "GroundSand", "GroundGrass", "GroundDirt"]:
		var layer: TileMapLayer = search_root.get_node_or_null(wanted_name) as TileMapLayer
		if layer == null or not layer.visible:
			continue
		var tile_data: TileData = layer.get_cell_tile_data(cell)
		if tile_data == null:
			continue
		if layer.tile_set != null and layer.tile_set.get_custom_data_layer_by_name("footstep") >= 0:
			var custom_surface: Variant = tile_data.get_custom_data("footstep")
			if custom_surface is StringName and custom_surface != &"":
				return custom_surface as StringName
			if custom_surface is String and not String(custom_surface).is_empty():
				return StringName(custom_surface)
		match wanted_name:
			"GroundWater":
				return &"water"
			"GroundSand":
				return &"sand"
			"GroundGrass":
				return &"grass"
			_:
				return &"dirt"
	return &"dirt"


func detect_biome_at(world_pos: Vector2 = global_position) -> StringName:
	var world: BenuaWorld = SceneService.ref.get_benua_world() if SceneService.ref != null else null
	if world == null and get_parent() != null and get_parent().get_parent() is BenuaWorld:
		world = get_parent().get_parent() as BenuaWorld
	var rid: StringName = &""
	if world != null and (world.get_continent_terrain() != null or world.get("_terrain") != null):
		rid = WorldLayout.region_at(world_pos)
		if rid == &"" and world.get_continent_terrain() != null:
			return world.get_continent_terrain().resolved_wild_biome_at(world_pos)
	if rid == &"" and GameStateStore.ref != null and not GameStateStore.ref.current_map.is_empty():
		rid = WorldLayout.id_from_path(GameStateStore.ref.current_map)
	if rid == &"":
		rid = WorldLayout.region_at(world_pos)
	match rid:
		&"snow":
			return &"pine_highlands"
		&"deepwood", &"forest", &"training", &"training_glade":
			return &"woodland"
		&"swamp":
			return &"wetland"
		&"river", &"lake":
			return &"river_valley"
		&"meadow", &"desa_ternak", &"desa_pertanian", &"new-west", &"new-east":
			return &"golden_steppe"
		&"desa_pesisir", &"new-south":
			return &"coastal"
		&"desa_rempah", &"new-central":
			return &"flower_meadow"
		_:
			return &"grassland"


func _spawn_surface_step_fx(surface: StringName, biome: StringName = &"") -> void:
	if DisplayServer.get_name() == "headless" or get_parent() == null:
		return
	_step_side_alt = not _step_side_alt
	var is_run: bool = velocity.length() > move_speed * 1.05
	var move_dir: Vector2 = velocity.normalized() if velocity.length_squared() > 1.0 else facing
	var resolved_biome: StringName = biome if biome != &"" else detect_biome_at(global_position)
	FootstepFx.spawn_step(get_parent(), global_position, move_dir, surface, is_run, _step_side_alt, resolved_biome)


func spawn_roll_dust() -> void:
	if DisplayServer.get_name() == "headless" or get_parent() == null:
		return
	FootstepFx.spawn_dash_burst(get_parent(), global_position, facing, _surface_underfoot(), detect_biome_at(global_position))


func is_in_combat() -> bool:
	if state_machine.is_in(&"Attack") or state_machine.is_in(&"Charge"):
		return true
	if not is_inside_tree():
		return false
	for en: Node in get_tree().get_nodes_in_group(&"enemies"):
		if en is Node2D and is_instance_valid(en):
			if (en as Node2D).global_position.distance_to(global_position) <= 130.0:
				return true
	return false


func can_sprint_tap_roll() -> bool:
	if is_in_combat():
		return true
	var gs: GameStateStore = GameStateStore.ref
	return gs != null and gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) == 2


func _is_desktop_attack_blocked() -> bool:
	if get_tree() == null or get_tree().paused or _is_sitting:
		return true
	if state_machine == null or state_machine.is_in(&"Locked") or state_machine.is_in(&"Dead"):
		return true
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return true
	if StoryManager.ref != null and (StoryManager.ref.is_modal_open() or StoryManager.ref.is_in_cutscene()):
		return true
	if GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled():
		return true
	var ts: CanvasItem = get_tree().root.find_child("TitleScreen", true, false) as CanvasItem
	if ts != null and ts.visible:
		return true
	if get_viewport().gui_get_hovered_control() != null:
		return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	if _is_desktop_attack_blocked():
		return
	if state_machine.is_in(&"Idle") or state_machine.is_in(&"Move"):
		if try_start_attack():
			get_viewport().set_input_as_handled()
	elif state_machine.current_state_name() in [&"Attack", &"Chop", &"Roll", &"Charge", &"Hurt"]:
		buffer_action(&"attack")
		get_viewport().set_input_as_handled()


func get_move_input() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")


func update_facing(dir: Vector2) -> void:
	if dir.length_squared() < 0.01:
		return
	facing = dir.normalized()


func dir_suffix_4() -> String:
	if absf(facing.x) >= absf(facing.y):
		return "side"
	return "up" if facing.y < 0.0 else "down"


func uses_weapon_combo() -> bool:
	if uses_v3_combo_anim():
		return false
	return GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id != &"" and current_weapon().weapon_type in ["sword", "axe", "spear"] and _pixel_rig != null and _pixel_rig.use_v2_visual and _pixel_rig.get_v2_visual() != null


func play_directional_anim(prefix: String, use_8_dir: bool = false) -> void:
	if cast_anim_t > 0.0 and not prefix.begins_with("cast") and not prefix.begins_with("atk"):
		return
	var suffix: String = dir_suffix_4()
	var flip: bool = facing.x < -0.1
	if use_8_dir:
		var ang: float = facing.angle()
		var sector: int = posmod(roundi(ang / (PI / 4.0)), 8)
		match sector:
			0:
				suffix = "side"
				flip = false
			1:
				suffix = "down_side"
				flip = false
			2:
				suffix = "down"
				flip = false
			3:
				suffix = "down_side"
				flip = true
			4:
				suffix = "side"
				flip = true
			5:
				suffix = "up_side"
				flip = true
			6:
				suffix = "up"
				flip = false
			7:
				suffix = "up_side"
				flip = false
	if sprite != null:
		sprite.flip_h = flip
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		if _hurt_recoil_tw != null and _hurt_recoil_tw.is_valid():
			_hurt_recoil_tw.kill()
			_hurt_recoil_tw = null
		if _charge_spin_t > 0.0 and not prefix.begins_with("atk"):
			_charge_spin_t = 0.0
			_charge_spin_step_accum = 0.0
		_pixel_rig.face_vec(facing)
		_pixel_rig.rotation = 0.0
		_pixel_rig.scale = Vector2.ONE
		var seat_y: float = _compute_pixel_rig_y()
		_pixel_rig.position = Vector2(0.0, seat_y)
		var combo_visual: Node2D = _pixel_rig.get_v2_visual()
		if combo_visual != null:
			combo_visual.set("use_weapon_attack_clips", prefix.begins_with("atk") and uses_weapon_combo())
			combo_visual.set("use_weapon_attack_vfx", prefix.begins_with("atk") and uses_weapon_combo())
		if prefix.begins_with("atk"):
			if uses_v3_combo_anim():
				# Satu klip dapat dipakai dua kali berturut-turut dengan efek berbeda.
				var visual: ModularCharacterV2 = _pixel_rig.get_v2_visual()
				var basic: StringName = GameStateStore.ref.basic_style_id
				visual.original_v31 = chain_index < ComboDatabase.FINISHER_SLOT and basic in ComboDatabase.V31_STYLES
				visual.classic_combo_fx = chain_index < ComboDatabase.FINISHER_SLOT and basic in ComboDatabase.CLASSIC_STYLES
				visual.basic_combo_fx = chain_index < ComboDatabase.FINISHER_SLOT
				_pixel_rig.playback_speed = 1.0
				_pixel_rig.restart(ComboDatabase.anim_for(chain_move_id))
				return
			if uses_weapon_combo():
				var combo_sequence: Array[String] = ["jab", "cross", "hook"]
				_pixel_rig.playback_speed = 1.0
				_pixel_rig.restart(combo_sequence[clampi(combo_step - 1, 0, 2)])
				return
			var step_idx: int = clampi(combo_step - 1, 0, 4)
			var wpn_cur: WeaponData = current_weapon()
			var equipped_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
			var wtype: String = "unarmed" if equipped_empty else wpn_cur.weapon_type
			var atk_act: String = "jab"
			var spd: float = 1.18 if step_idx >= 2 else 1.28
			match wtype:
				"hammer":
					var hammer_seq: Array[String] = ["chop", "cross", "chop", "chop", "finisher"]
					atk_act = hammer_seq[step_idx]
					spd = 0.88 if step_idx >= 2 else 0.96
				"axe":
					var axe_seq: Array[String] = ["chop", "cross", "chop", "cross", "chop"]
					atk_act = axe_seq[step_idx]
					spd = 1.00 if step_idx >= 2 else 1.12
				"spear":
					var spear_seq: Array[String] = ["jab", "cross", "jab", "cross", "jab"]
					atk_act = spear_seq[step_idx]
					spd = 1.28 if step_idx >= 2 else 1.38
				"sword":
					var sword_seq: Array[String] = ["jab", "cross", "hook", "chop", "finisher"]
					atk_act = sword_seq[step_idx]
					spd = 1.18 if step_idx >= 2 else 1.30
				"bow":
					atk_act = "cast"
					spd = 1.45 if step_idx >= 2 else 1.65
				"staff":
					atk_act = "cast"
					spd = 1.40 if step_idx >= 2 else 1.55
				_:
					var unarmed_seq: Array[String] = ["jab", "cross", "hook", "uppercut", "finisher"]
					atk_act = unarmed_seq[step_idx]
					spd = 1.18 if step_idx >= 2 else 1.28
			_pixel_rig.playback_speed = spd
			_pixel_rig.restart(atk_act)
		elif prefix == "walk" or prefix == "run":
			var gait: Dictionary = locomotion_gait(velocity.length(), prefix == "run")
			_pixel_rig.playback_speed = float(gait["playback"])
			_pixel_rig.play(str(gait["action"]))
		elif prefix == "roll":
			_pixel_rig.playback_speed = 1.6
			_pixel_rig.scale = Vector2(1.06, 0.90)
			_pixel_rig.restart("run")
		elif prefix == "hurt":
			_pixel_rig.playback_speed = 1.0
			_pixel_rig.play("idle")
			var base_pos: Vector2 = Vector2(0.0, PIXEL_KIT_FEET_Y)
			var push_dir: Vector2 = facing.normalized() if facing.length_squared() > 0.01 else Vector2.DOWN
			_pixel_rig.position = base_pos - push_dir * 2.5
			if is_inside_tree():
				_hurt_recoil_tw = _pixel_rig.create_tween()
				_hurt_recoil_tw.set_ignore_time_scale(true)
				_hurt_recoil_tw.tween_property(_pixel_rig, "position", base_pos, 0.14)
		elif prefix == "dead" or prefix == "die":
			_pixel_rig.playback_speed = 1.0
			if _pixel_rig.has_action("die"):
				_pixel_rig.play("die")
			else:
				_pixel_rig.hold_frame("idle", 0)
				_pixel_rig.position = Vector2(0.0, PIXEL_KIT_FEET_Y + 6.0)
				_pixel_rig.scale = Vector2(1.05, 0.82)
		elif prefix == "chop":
			_pixel_rig.playback_speed = 1.25
			if _pixel_rig.has_action("chop"):
				_pixel_rig.restart("chop")
			else:
				_pixel_rig.restart("jab")
		elif prefix.begins_with("cast"):
			if _pixel_rig.use_v2_visual and _pixel_rig.has_action("cast"):
				_pixel_rig.playback_speed = 1.45
				_pixel_rig.restart("cast")
			else:
				_pixel_rig.playback_speed = 1.25
				_pixel_rig.restart("uppercut")
		elif prefix == "sit" or (_is_sitting and prefix == "idle"):
			_pixel_rig.playback_speed = 1.0
			_pixel_rig.position = Vector2(0.0, _compute_pixel_rig_y())
			if _pixel_rig.has_action("sit"):
				_pixel_rig.play("sit")
			else:
				_pixel_rig.play("idle")
		elif prefix == "swim_idle":
			_pixel_rig.playback_speed = 1.0
			_pixel_rig.play("swim_idle" if _pixel_rig.has_action("swim_idle") else "idle")
		elif prefix == "swim_move":
			_pixel_rig.playback_speed = 1.0
			_pixel_rig.play("swim_move" if _pixel_rig.has_action("swim_move") else "walk")
		elif prefix == "climb_bank":
			_pixel_rig.playback_speed = 1.0
			if _pixel_rig.has_action("climb_bank"):
				_pixel_rig.restart("climb_bank")
			else:
				_pixel_rig.play("walk")
		else:
			_pixel_rig.playback_speed = 1.0
			_pixel_rig.play("idle")
		return
	if _rig != null:
		_rig.call("face", facing)
		if prefix.begins_with("atk"):
			var step_idx: int = clampi(combo_step - 1, 0, 2)
			var wpn_cur: WeaponData = current_weapon()
			var spd: float = 1.45 if step_idx >= 2 else 1.54
			if wpn_cur.weapon_type == "hammer":
				spd = 0.98 if step_idx >= 2 else 1.06
			elif wpn_cur.weapon_type == "axe":
				spd = 1.14 if step_idx >= 2 else 1.20
			elif wpn_cur.weapon_type == "spear":
				spd = 1.48 if step_idx >= 2 else 1.62
			_rig.call("play_attack_step", step_idx, spd)
		elif prefix == "dead" or prefix == "die":
			_rig.call("play_pose", "die")
		elif prefix == "chop":
			_rig.call("play_attack_step", 0, 1.25)
		elif prefix.begins_with("cast"):
			_rig.call("play_pose", "cast")
		elif prefix in ["idle", "walk", "run", "roll", "hurt", "talk"]:
			_rig.call("play_pose", prefix)
		return
	var anim_name: StringName = StringName("%s_%s" % [prefix, suffix])
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim_name):
		if sprite.animation != anim_name or not sprite.is_playing():
			sprite.play(anim_name)


func try_start_attack() -> bool:
	var wpn: WeaponData = current_weapon()
	var tree_target: SproutTree = find_chop_target()
	var cost: float = wpn.stamina_cost
	var slot: int = 0
	if tree_target == null:
		slot = next_chain_index()
		cost *= float(ComboDatabase.STEP_COSTS[slot]) / ComboDatabase.BASE_COST
	if not GameStateStore.ref.spend_stamina(cost):
		EventsBus.ref.notification_requested.emit(tr("msg_tired"))
		return false
	stamina_delay = CombatMath.STAMINA_REGEN_DELAY
	if tree_target != null:
		state_machine.transition_to(&"Chop", {"target": tree_target.global_position})
	else:
		state_machine.transition_to(&"Attack", {"slot": slot, "sambung": state_machine.is_in(&"Attack")})
	return true


func combo_chain_ids() -> Array[StringName]:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return ComboDatabase.attack_chain(ComboDatabase.DEFAULT_FINISHER)
	return ComboDatabase.attack_chain(gs.finisher_id, gs.basic_style_id)


## Index jurus berikutnya bila pemain menyerang sekarang: lanjut selama jendela kombo terbuka
## dan senjata sama, kembali ke awal setelah jurus terakhir.
func next_chain_index() -> int:
	var n: int = combo_chain_ids().size()
	var window_open: bool = combo_window > 0.0 or (state_machine != null and state_machine.is_in(&"Attack"))
	var same_weapon: bool = GameStateStore.ref == null or GameStateStore.ref.equipped_weapon_id == chain_weapon_id
	if window_open and same_weapon and chain_index >= 0 and chain_index < n - 1:
		if GameStateStore.ref != null and (current_weapon().weapon_type == "bow" or current_weapon().weapon_type == "staff") and chain_index >= 2:
			return 0
		return chain_index + 1
	return 0


## Setiap jurus Rantai Jurus memutar koreografi Arka V3 (bila atlasnya sudah dibake).
func uses_v3_combo_anim() -> bool:
	if GameStateStore.ref != null and (current_weapon().weapon_type == "bow" or current_weapon().weapon_type == "staff"):
		return false
	if use_weapon_clips and GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id != &"":
		return false
	if chain_move_id == &"" or GameStateStore.ref == null:
		return false
	if _pixel_rig == null or not is_instance_valid(_pixel_rig) or not _pixel_rig.use_v2_visual or _pixel_rig.get_v2_visual() == null:
		return false
	var anim: String = ComboDatabase.anim_for(chain_move_id)
	if chain_index < ComboDatabase.FINISHER_SLOT and GameStateStore.ref.basic_style_id in ComboDatabase.V31_STYLES:
		return V3_COMBO_MOTION.has(anim) and ResourceLoader.exists(ModularCharacterV2.V3_JURUS_DIR + "arka_%s.png" % chain_move_id)
	return V3_COMBO_MOTION.has(anim) and ResourceLoader.exists(V3_COMBO_SHEET % anim)


## Naikkan sprite (px) selama lompatan jurus; bayangan tetap di tanah.
func set_combo_lift(px: float) -> void:
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		_pixel_rig.set_v2_lift(px)


func reset_combo_chain() -> void:
	if chain_index < 0:
		return
	chain_index = -1
	chain_move_id = &""
	if EventsBus.ref != null:
		EventsBus.ref.combo_progress.emit(-1, combo_chain_ids().size())


## Pohon yang bisa ditebang tepat di depan pemain; null bila bukan kapak atau sedang ada musuh dekat.
func find_chop_target() -> SproutTree:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.equipped_weapon_id == &"" or not is_inside_tree() or not state_machine.has_state(&"Chop"):
		return null
	var wpn: WeaponData = current_weapon()
	if wpn.weapon_type != "axe" or is_in_combat():
		return null
	if _chop_query_shape == null:
		_chop_query_shape = CircleShape2D.new()
	if not is_equal_approx(_chop_query_shape.radius, wpn.hitbox_radius):
		_chop_query_shape.radius = wpn.hitbox_radius
	if _chop_query_params == null:
		_chop_query_params = PhysicsShapeQueryParameters2D.new()
		_chop_query_params.collide_with_areas = true
		_chop_query_params.collide_with_bodies = false
	_chop_query_params.shape = _chop_query_shape
	_chop_query_params.transform = Transform2D(0.0, global_position + Vector2(0.0, -10.0) + facing * wpn.hitbox_reach)
	_chop_query_params.collision_mask = melee_hitbox.collision_mask
	var best: SproutTree = null
	for hit: Dictionary in get_world_2d().direct_space_state.intersect_shape(_chop_query_params, 16):
		var col_node: Node = hit.get("collider") as Node
		if col_node == null:
			continue
		var tree_node: SproutTree = col_node.get_parent() as SproutTree
		if tree_node == null or not tree_node.is_choppable() or tree_node.is_felled():
			continue
		if best == null or tree_node.global_position.distance_squared_to(global_position) < best.global_position.distance_squared_to(global_position):
			best = tree_node
	return best


func try_start_charge_spin() -> bool:
	clear_charge_aura()
	if not GameStateStore.ref.spend_stamina(CombatMath.STAMINA_SPIN):
		EventsBus.ref.notification_requested.emit(tr("msg_tired"))
		return false
	stamina_delay = CombatMath.STAMINA_REGEN_DELAY
	state_machine.transition_to(&"Charge")
	return true


func clear_charge_aura() -> void:
	attack_hold_time = 0.0
	_update_charge_aura(0.0)


func _update_charge_aura(hold_ratio: float) -> void:
	if is_instance_valid(_rig) and _rig != _pixel_rig:
		_rig.set(&"charge_vfx_type", charge_vfx_type)
		_rig.call(&"update_charge_hold", hold_ratio)
		hold_ratio = 0.0
	if is_instance_valid(_charge_aura):
		_charge_aura.set_charge_type(charge_vfx_type)
		_charge_aura.hold_ratio = hold_ratio


func _can_hold_charge(state_name: StringName) -> bool:
	if state_name == &"Attack" and chain_index == ComboDatabase.FINISHER_SLOT:
		return false
	return state_name == &"Idle" or state_name == &"Move" or state_name == &"Attack"


func try_fireball() -> bool:
	return try_cast_skill()


func try_cycle_skill() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs.learned_skills.size() <= 1:
		EventsBus.ref.notification_requested.emit(tr("msg_no_other_skill"))
		return
	var next_id: StringName = gs.cycle_active_skill()
	var sk: Dictionary = SkillDatabase.get_skill(next_id)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_ui_id(&"ui_click")
	if not sk.is_empty():
		EventsBus.ref.notification_requested.emit(tr("msg_active_skill") % tr(String(sk["name_key"])))


func try_cast_skill() -> bool:
	if fireball_cooldown > 0.0:
		return false
	var gs: GameStateStore = GameStateStore.ref
	var sk_id: StringName = gs.active_skill_id
	var sk: Dictionary = SkillDatabase.get_skill(sk_id)
	if sk.is_empty():
		sk_id = &"fire"
		sk = SkillDatabase.get_skill(sk_id)
	var mp_cost: int = gs.effective_skill_mp_cost(sk_id)
	if not gs.spend_mp(mp_cost):
		EventsBus.ref.notification_requested.emit(tr("msg_no_mp"))
		return false
	fireball_cooldown = 0.50
	cast_anim_t = 0.34
	play_directional_anim("cast", false)
	var tier: int = gs.record_skill_use(sk_id)
	var t_mult: float = SkillDatabase.tier_multiplier(tier)
	var power: float = float(sk.get("base_power", 1.9))
	var col: Color = sk.get("color", Color(1.0, 0.56, 0.16)) as Color
	var is_offensive_spell: bool = sk_id != &"heal"
	var wpn_cast: WeaponData = current_weapon()
	var wpn_crit: float = wpn_cast.crit_chance if wpn_cast != null else 0.0
	var spell_crit: float = clampf(gs.total_crit_bonus() + wpn_crit + momentum_crit_bonus(), 0.0, 0.75)
	var is_counter: bool = is_offensive_spell and consume_counter_ready()
	if is_counter:
		spell_crit = 1.0

	if sk_id == &"fire":
		SlashVfx.spawn_skill_vfx(get_parent(), global_position + Vector2(0.0, -10.0) + facing * 10.0, sk_id, 18.0, col)
		var fire_hit: Dictionary = CombatMath.compute_magic_hit(gs.total_magic(), 0, power * t_mult, _rng, spell_crit)
		var fire_dmg: int = int(fire_hit["amount"])
		if gs.active_archetype_id == &"ember_blade":
			fire_dmg = roundi(float(fire_dmg) * 1.15)
		if is_counter:
			fire_dmg = roundi(float(fire_dmg) * CombatMath.counter_ready_multiplier())
		var proj: Projectile = PROJECTILE_SCENE.instantiate() as Projectile
		proj.source = self
		proj.direction = facing.normalized()
		proj.speed = 165.0
		proj.lifetime = 1.15
		proj.damage = fire_dmg
		proj.is_crit = bool(fire_hit["is_crit"])
		proj.is_heavy_hit = is_counter
		proj.grants_mp_on_hit = false
		proj.knockback = 95.0
		proj.orb_color = col
		var fire_st: Dictionary = StatusEffects.skill_inflicted_status(&"fire")
		if not fire_st.is_empty():
			proj.status_effect = fire_st["id"] as StringName
			proj.status_duration = float(fire_st["duration"])
		proj.collision_layer = 16
		proj.collision_mask = 5
		proj.position = global_position + Vector2(0.0, -10.0) + facing * 12.0
		get_parent().add_child(proj)
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"fireball")
		return true

	var rad: float = float(sk.get("radius", 60.0)) * (1.0 + 0.1 * float(tier - 1))
	SlashVfx.spawn_skill_vfx(get_parent(), global_position + Vector2(0.0, -8.0), sk_id, rad, col)

	if sk_id == &"heal":
		var heal_amt: int = maxi(15, roundi(float(gs.total_max_hp()) * 0.24 * t_mult) + roundi(float(gs.total_magic()) * 1.2))
		var gained: int = gs.heal_player(heal_amt)
		gs.clear_all_statuses()
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"heal")
		if get_parent() != null:
			PlayerFeedbackFx.spawn_flask_heal(get_parent(), self)
		if gained > 0:
			DamageNumber.spawn_styled(get_parent(), global_position, "+%d HP" % gained, &"heal")
		return true

	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"fireball")
	var sk_elem: StringName = &"freeze" if sk_id == &"nova" else (&"poison" if sk_id == &"venom" else (&"holy" if sk_id == &"holy" else &""))
	var hit_any_enemy: bool = false
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		if not (node is EnemyBase):
			continue
		var en: EnemyBase = node as EnemyBase
		if en.hp <= 0:
			continue
		var extra_r: float = en.data.collision_radius if en.data != null else 10.0
		var d: float = global_position.distance_to(en.global_position)
		if d > rad + extra_r:
			continue
		var def_val: int = en.data.defense if en.data != null else 0
		var hit: Dictionary = CombatMath.compute_magic_hit(gs.total_magic(), def_val, power * t_mult, _rng, spell_crit)
		var dmg: int = int(hit["amount"])
		var is_spirit_bonus: bool = sk_id == &"holy" and en.data != null and (en.data.id == &"ghost" or en.data.id == &"wisp")
		if is_spirit_bonus:
			dmg = roundi(float(dmg) * 2.5)
		if is_counter:
			dmg = roundi(float(dmg) * CombatMath.counter_ready_multiplier())
		var hit_crit: bool = bool(hit["is_crit"]) or is_spirit_bonus
		var push_dir: Vector2 = (en.global_position - global_position).normalized()
		if push_dir.length_squared() < 0.01:
			push_dir = facing
		var prev_hp: int = en.hp
		en.apply_direct_damage(dmg, hit_crit, push_dir * 90.0, "", sk_elem)
		if en.hp < prev_hp:
			hit_any_enemy = true
		var sk_st: Dictionary = StatusEffects.skill_inflicted_status(sk_id)
		if not sk_st.is_empty() and en.hp > 0:
			en.apply_status(sk_st["id"] as StringName, float(sk_st["duration"]))
	if hit_any_enemy:
		register_combat_hit()
	return true


func try_start_roll() -> bool:
	if roll_cooldown > 0.0:
		return false
	var roll_cost: float = CombatMath.STAMINA_ROLL
	if GameStateStore.ref != null and GameStateStore.ref.active_archetype_id == &"mist_stalker":
		roll_cost *= 0.80
	if not GameStateStore.ref.spend_stamina(roll_cost):
		EventsBus.ref.notification_requested.emit(tr("msg_tired"))
		return false
	stamina_delay = CombatMath.STAMINA_REGEN_DELAY
	state_machine.transition_to(&"Roll")
	return true


func try_heal() -> bool:
	if GameStateStore.ref.flask_charges <= 0:
		EventsBus.ref.notification_requested.emit(tr("msg_flask_empty"))
		return false
	if GameStateStore.ref.hp >= GameStateStore.ref.total_max_hp():
		EventsBus.ref.notification_requested.emit(tr("msg_hp_full"))
		return false
	var gained: int = GameStateStore.ref.use_flask()
	if gained > 0:
		activities.start(self, "kerja2_minum", false, 1.45)
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"heal")
		if get_parent() != null:
			PlayerFeedbackFx.spawn_flask_heal(get_parent(), self)
		DamageNumber.spawn_styled(get_parent(), global_position, "+%d HP" % gained, &"heal")
		return true
	return false


func play_open_chest(target: Vector2) -> void:
	update_facing(target - global_position)
	activities.start(self, "kerja2_buka", false, 1.7, true)


func try_interact() -> bool:
	if activities.shows_stop() and not _is_sitting:
		if not activities.begin_stand():
			activities.stop(self)
		return true
	if _interact_lock_t > 0.0 or (DialogueBox.ref != null and DialogueBox.ref.is_open()):
		return false
	var target: Area2D = _nearest_interactable()
	if target == null:
		return activities.try_obstacle(self)
	if target.has_method("interact"):
		target.call("interact", self)
		return true
	return false


func _compute_pixel_rig_y() -> float:
	if not _is_sitting:
		return PIXEL_KIT_FEET_Y + _water_lift_y
	if not is_zero_approx(_seat_cushion_y) and _pixel_rig != null and _pixel_rig.get_v2_visual() != null:
		return _seat_cushion_y + 8.0 - PixelKitRig.V2_GROUND_Y
	if not is_zero_approx(_seat_cushion_y) and _pixel_rig != null and _pixel_rig.has_action("sit"):
		return _seat_cushion_y - (_pixel_rig.get_sit_seat_y() - float(_pixel_rig.get_cell_size()) * 0.5)
	return PIXEL_KIT_SIT_Y


func is_swimming() -> bool:
	return state_machine != null and state_machine.is_in(&"Swim")


func is_in_water_action() -> bool:
	return state_machine != null and (state_machine.is_in(&"Swim") or state_machine.is_in(&"Mantle"))


func mark_safe_land_pos() -> void:
	if not PlayerWaterNav.is_point_in_water(self, global_position + PlayerWaterNav.FOOT_OFFSET):
		_safe_land_pos = global_position


func try_enter_water(dir: Vector2) -> bool:
	if state_machine == null or is_in_water_action():
		return false
	var target_dir: Vector2 = dir if dir.length_squared() > 0.01 else facing
	var entry: Dictionary = PlayerWaterNav.find_water_entry_target(self, target_dir)
	if not bool(entry.get("ok", false)):
		return false
	state_machine.transition_to(&"Swim", entry)
	return true


func set_water_visuals(enabled: bool, clip_cell_y: float = 61.0, moving: bool = false) -> void:
	_water_visual_on = enabled
	_water_moving = moving
	var sh_node: CanvasItem = get_node_or_null(^"Shadow") as CanvasItem
	if sh_node != null:
		sh_node.visible = not enabled
	var cols: Dictionary = PlayerWaterNav.get_biome_water_colors(self, global_position)
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		_pixel_rig.set_water_clip(enabled, clip_cell_y, cols["foam"] as Color, cols["tint"] as Color)
	if _water_fx != null and is_instance_valid(_water_fx):
		_water_fx.set_water_state(enabled, moving, cols["ring"] as Color, cols["foam"] as Color)


func set_water_moving(moving: bool) -> void:
	if not _water_visual_on or _water_moving == moving:
		return
	_water_moving = moving
	var cols: Dictionary = PlayerWaterNav.get_biome_water_colors(self, global_position)
	if _water_fx != null and is_instance_valid(_water_fx):
		_water_fx.set_water_state(true, moving, cols["ring"] as Color, cols["foam"] as Color)


func set_water_rig_lift(lift_y: float) -> void:
	_water_lift_y = lift_y
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		_pixel_rig.position = Vector2(0.0, _compute_pixel_rig_y())


func exit_water_state_safely() -> void:
	set_collision_mask_value(8, true)
	_water_lift_y = 0.0
	if _water_visual_on:
		set_water_visuals(false)
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		_pixel_rig.position = Vector2(0.0, _compute_pixel_rig_y())


func _on_state_transitioned(_from: StringName, to: StringName) -> void:
	if not (to in [&"Idle", &"Move"] and _from in [&"Idle", &"Move"]):
		var refresh_prompt: bool = activities.shows_stop()
		activities.clear(self)
		if refresh_prompt:
			_refresh_interact_prompt()
	if _is_sitting and to != &"Locked":
		if global_position.distance_to(_seat_anchor) <= 28.0:
			global_position = _seat_exit
		_is_sitting = false
		_seat_cushion_y = 0.0
		var shape: CollisionShape2D = get_node_or_null(^"CollisionShape2D") as CollisionShape2D
		if shape != null:
			shape.set_deferred(&"disabled", false)
		_refresh_interact_prompt()
	if not _can_hold_charge(to):
		clear_charge_aura()
	if to == &"Swim" or to == &"Mantle":
		return
	if to == &"Locked" and PlayerWaterNav.is_point_in_water(self, global_position + PlayerWaterNav.FOOT_OFFSET):
		return
	exit_water_state_safely()


func begin_sitting(seat_position: Vector2, direction: Vector2 = Vector2.DOWN, seat_cushion_y: float = 0.0, exit_position: Vector2 = Vector2.INF) -> void:
	if _is_sitting:
		return
	_seat_exit = exit_position if exit_position.is_finite() else global_position
	_seat_anchor = seat_position
	_is_sitting = true
	_seat_cushion_y = seat_cushion_y
	velocity = Vector2.ZERO
	global_position = seat_position
	update_facing(direction)
	state_machine.transition_to(&"Locked")
	var body_shape: CollisionShape2D = get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	if body_shape != null:
		body_shape.set_deferred(&"disabled", true)
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		play_directional_anim("sit", false)
		activities.start(self, "santai_bangku", true)
	elif _rig != null:
		_rig.call("face", facing)
		_rig.call("play_pose", "sit")


func request_seat_exit(exit_position: Vector2) -> bool:
	_seat_exit = exit_position
	return activities.begin_stand()


func finish_seat_exit() -> void:
	end_sitting(_seat_exit)


func end_sitting(exit_position: Vector2) -> void:
	if not _is_sitting:
		return
	activities.clear(self)
	_is_sitting = false
	_seat_cushion_y = 0.0
	global_position = exit_position
	_interact_lock_t = .18
	var body_shape: CollisionShape2D = get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	if body_shape != null:
		body_shape.set_deferred(&"disabled", false)
	state_machine.transition_to(&"Idle")
	_refresh_interact_prompt()


## Mengonsumsi jendela Serangan Balik bila masih aktif dan memunculkan kilatan emas.
func consume_counter_ready() -> bool:
	if counter_ready_timer > 0.0:
		counter_ready_timer = 0.0
		if get_parent() != null:
			PlayerFeedbackFx.spawn_counter_ready_spark(get_parent(), global_position + Vector2(0.0, -10.0))
		return true
	return false


## Mencatat pukulan tempur yang mengenai musuh untuk menumpuk momentum kombo.
func register_combat_hit() -> void:
	combo_momentum = mini(combo_momentum + 1, 99)
	combo_momentum_timer = 4.5


## Bonus peluang kritis dari tumpukan momentum kombo saat ini.
func momentum_crit_bonus() -> float:
	if combo_momentum >= 10:
		return 0.10
	if combo_momentum >= 5:
		return 0.05
	return 0.0


## Memicu Elak Sempurna bila pemain berguling tepat di dekat serangan musuh atau proyektil berbahaya.
func try_trigger_perfect_dodge(force_trigger: bool = false) -> bool:
	if _perfect_dodge_used_in_roll:
		return false
	var danger: bool = force_trigger
	if not danger and is_inside_tree():
		for en_node: Node in get_tree().get_nodes_in_group(&"enemies"):
			if not (en_node is Node2D) or not is_instance_valid(en_node) or en_node.is_queued_for_deletion():
				continue
			if en_node is EnemyBase and (en_node as EnemyBase).hp <= 0:
				continue
			var en_2d: Node2D = en_node as Node2D
			if en_2d.global_position.distance_to(global_position) > 48.0:
				continue
			var hb: Hitbox = en_node.get("hitbox") as Hitbox
			if hb != null and hb.monitorable:
				danger = true
				break
			var sm: StateMachine = en_node.get("state_machine") as StateMachine
			if sm != null and (sm.is_in(&"Attack") or sm.is_in(&"Windup")):
				danger = true
				break
	if not danger:
		var checked_proj_ids: Dictionary = {}
		if is_inside_tree():
			for p_node: Node in get_tree().get_nodes_in_group(&"enemy_projectiles"):
				if not (p_node is Projectile) or not is_instance_valid(p_node) or p_node.is_queued_for_deletion():
					continue
				var proj_g: Projectile = p_node as Projectile
				checked_proj_ids[proj_g.get_instance_id()] = true
				if proj_g.source != self and proj_g.global_position.distance_to(global_position) <= 36.0:
					danger = true
					break
		if not danger and get_parent() != null:
			for ch: Node in get_parent().get_children():
				if not (ch is Projectile) or not is_instance_valid(ch) or ch.is_queued_for_deletion():
					continue
				var proj: Projectile = ch as Projectile
				if checked_proj_ids.has(proj.get_instance_id()):
					continue
				if proj.source != self and proj.global_position.distance_to(global_position) <= 36.0:
					danger = true
					break
	if not danger:
		return false
	_perfect_dodge_used_in_roll = true
	counter_ready_timer = 2.5
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		gs.stamina = minf(gs.max_stamina, gs.stamina + 18.0)
		gs.mp = mini(gs.total_max_mp(), gs.mp + 6)
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
	HitStop.apply(get_tree(), 0.055)
	shake_camera(2.0, 0.08)
	if get_parent() != null:
		PlayerFeedbackFx.spawn_perfect_dodge_fx(get_parent(), global_position, facing)
		DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -18.0), "ELAK SEMPURNA!", Color(0.58, 0.94, 1.0))
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"perfect_dodge")
	return true


func fire_bow_arrow(step: int) -> void:
	if get_parent() == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var wpn: WeaponData = current_weapon()
	var base_dir: Vector2 = facing.normalized() if facing.length_squared() > 0.01 else Vector2.DOWN
	var is_volley: bool = step >= 3
	var angles_deg: PackedFloat32Array = PackedFloat32Array([-12.0, 0.0, 12.0]) if is_volley else PackedFloat32Array([0.0])
	var arrow_speed: float = 315.0 if is_volley else 295.0
	var arrow_life: float = 1.25 if is_volley else 1.2
	var is_wind_bow: bool = wpn.id == &"wind_longbow"
	var arrow_col: Color = Color(0.55, 0.95, 0.90) if is_wind_bow else Color(0.95, 0.88, 0.65)
	var crit_total: float = clampf(wpn.crit_chance + (gs.total_crit_bonus() if gs != null else 0.0) + momentum_crit_bonus(), 0.0, 0.85)
	var atk_total: int = gs.total_attack() if gs != null else 10
	var base_elem: StringName = &"wind" if is_wind_bow else &""
	var status_id: StringName = &""
	var status_dur: float = 0.0
	var counter_boost: bool = consume_counter_ready()
	if gs != null:
		if gs.fire_blade_timer > 0.0:
			base_elem = &"fire"
			status_id = &"burn"
			status_dur = 2.8
		elif is_volley and ForgeRuneDatabase.equipped_weapon_rune_id(gs) == &"rune_ember":
			base_elem = &"fire"
			status_id = &"burn"
			status_dur = 3.2
	for ang_deg: float in angles_deg:
		var shot_dir: Vector2 = base_dir.rotated(deg_to_rad(ang_deg)).normalized()
		var dmg_res: Dictionary = CombatMath.compute_damage(
			atk_total,
			0,
			step,
			wpn.damage_mult,
			1.0 if counter_boost else crit_total,
			_rng
		)
		var dmg_amt: int = int(dmg_res["amount"])
		if is_volley:
			dmg_amt = roundi(float(dmg_amt) * 1.22)
		if is_volley and gs != null and gs.active_archetype_id == &"ember_blade":
			dmg_amt = roundi(float(dmg_amt) * 1.15)
		var is_crit_shot: bool = bool(dmg_res["is_crit"])
		if counter_boost:
			is_crit_shot = true
			dmg_amt = roundi(float(dmg_amt) * CombatMath.counter_ready_multiplier())
		var proj: Projectile = PROJECTILE_SCENE.instantiate() as Projectile
		proj.source = self
		proj.kind = &"arrow"
		proj.direction = shot_dir
		proj.push_direction = shot_dir
		proj.speed = arrow_speed
		proj.lifetime = arrow_life
		proj.damage = dmg_amt
		proj.is_crit = is_crit_shot
		proj.grants_mp_on_hit = true
		proj.knockback = wpn.knockback * CombatMath.combo_knockback_multiplier(step)
		proj.weapon_type = "bow"
		proj.weapon_id = wpn.id
		proj.combo_stage = clampi(step, 1, 3)
		proj.is_heavy_hit = is_volley or counter_boost
		proj.orb_color = arrow_col
		proj.element_id = base_elem
		proj.status_effect = status_id
		proj.status_duration = status_dur
		proj.collision_layer = 16
		proj.collision_mask = 5
		proj.position = position + Vector2(0.0, -10.0) + shot_dir * 12.0
		get_parent().add_child(proj)
		proj.global_position = global_position + Vector2(0.0, -10.0) + shot_dir * 12.0
	punch_camera(-base_dir, 3.0 if is_volley else 1.5)
	if is_volley:
		shake_camera(2.2, 0.09)
	else:
		shake_camera(0.85, 0.05)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"bow_shoot")


func fire_staff_bolt(step: int) -> void:
	if get_parent() == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var wpn: WeaponData = current_weapon()
	var base_dir: Vector2 = facing.normalized() if facing.length_squared() > 0.01 else Vector2.DOWN
	var is_tri: bool = step >= 3
	var angles_deg: PackedFloat32Array = PackedFloat32Array([-16.0, 0.0, 16.0]) if is_tri else PackedFloat32Array([0.0])
	var is_archmage: bool = wpn.id == &"archmage_staff"
	var bolt_kind: StringName = &"arcane_orb" if is_archmage else &"ice_shard"
	var bolt_col: Color = Color(0.78, 0.52, 1.0) if is_archmage else Color(0.45, 0.88, 1.0)
	var base_elem: StringName = &"holy" if is_archmage else &"ice"
	var bolt_speed: float = (295.0 if is_tri else 275.0) if is_archmage else (285.0 if is_tri else 265.0)
	var bolt_life: float = 1.30 if is_tri else 1.20
	var crit_total: float = clampf(wpn.crit_chance + (gs.total_crit_bonus() if gs != null else 0.0) + momentum_crit_bonus(), 0.0, 0.85)
	var atk_plus_mag: int = int(roundf(float(gs.total_attack()) * 0.55 + float(gs.total_magic()) * 1.15)) if gs != null else 14
	var status_id: StringName = &""
	var status_dur: float = 0.0
	var counter_boost: bool = consume_counter_ready()
	if gs != null:
		if gs.fire_blade_timer > 0.0:
			base_elem = &"fire"
			status_id = &"burn"
			status_dur = 2.8
		elif is_tri and ForgeRuneDatabase.equipped_weapon_rune_id(gs) == &"rune_ember":
			base_elem = &"fire"
			status_id = &"burn"
			status_dur = 3.2
	for ang_deg: float in angles_deg:
		var shot_dir: Vector2 = base_dir.rotated(deg_to_rad(ang_deg)).normalized()
		var dmg_res: Dictionary = CombatMath.compute_damage(
			atk_plus_mag,
			0,
			step,
			wpn.damage_mult,
			1.0 if counter_boost else crit_total,
			_rng
		)
		var dmg_amt: int = int(dmg_res["amount"])
		if is_tri:
			dmg_amt = roundi(float(dmg_amt) * 1.25)
		if is_tri and gs != null and gs.active_archetype_id == &"ember_blade":
			dmg_amt = roundi(float(dmg_amt) * 1.15)
		var is_crit_bolt: bool = bool(dmg_res["is_crit"])
		if counter_boost:
			is_crit_bolt = true
			dmg_amt = roundi(float(dmg_amt) * CombatMath.counter_ready_multiplier())
		var proj: Projectile = PROJECTILE_SCENE.instantiate() as Projectile
		proj.source = self
		proj.kind = bolt_kind
		proj.direction = shot_dir
		proj.push_direction = shot_dir
		proj.speed = bolt_speed
		proj.lifetime = bolt_life
		proj.damage = dmg_amt
		proj.is_crit = is_crit_bolt
		proj.grants_mp_on_hit = true
		proj.knockback = wpn.knockback * CombatMath.combo_knockback_multiplier(step)
		proj.weapon_type = "staff"
		proj.weapon_id = wpn.id
		proj.combo_stage = clampi(step, 1, 3)
		proj.is_heavy_hit = is_tri or counter_boost
		proj.orb_color = bolt_col
		proj.element_id = base_elem
		proj.status_effect = status_id
		proj.status_duration = status_dur
		proj.set("homing_strength", 2.6 if is_archmage else 1.8)
		proj.set("poise_damage", 18.0 if is_tri else 12.0)
		proj.collision_layer = 16
		proj.collision_mask = 5
		proj.position = position + Vector2(0.0, -10.0) + shot_dir * 12.0
		get_parent().add_child(proj)
		proj.global_position = global_position + Vector2(0.0, -10.0) + shot_dir * 12.0
	punch_camera(-base_dir, 2.8 if is_tri else 1.3)
	if is_tri:
		shake_camera(2.6, 0.10)
	else:
		shake_camera(0.80, 0.05)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"staff_cast")


## Jurus Charge Pemanah (bow): menembakkan Panah Badai penembus berkecepatan tinggi.
func fire_piercing_gale_arrow() -> void:
	if get_parent() == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var wpn: WeaponData = current_weapon()
	var shot_dir: Vector2 = facing.normalized() if facing.length_squared() > 0.01 else Vector2.DOWN
	var atk: int = gs.total_attack() if gs != null else 10
	var crit_bonus: float = gs.total_crit_bonus() if gs != null else 0.0
	var counter_boost: bool = consume_counter_ready()
	var charge_crit: float = 1.0 if counter_boost else clampf(0.12 + wpn.crit_chance + crit_bonus + momentum_crit_bonus(), 0.22, 0.90)
	var dmg_res: Dictionary = CombatMath.compute_charge_damage(atk, 0, wpn.damage_mult, _rng, charge_crit)
	var dmg_amt: int = roundi(float(dmg_res["amount"]) * 1.05)
	if gs != null and gs.active_archetype_id == &"ember_blade":
		dmg_amt = roundi(float(dmg_amt) * 1.15)
	var is_crit_hit: bool = bool(dmg_res["is_crit"])
	if counter_boost:
		is_crit_hit = true
		dmg_amt = roundi(float(dmg_amt) * CombatMath.counter_ready_multiplier())
	var spin_host: CanvasItem = self if (_pixel_rig != null and is_instance_valid(_pixel_rig)) else null
	SlashVfx.spawn_charge_spin(get_parent(), global_position + Vector2(0.0, -10.0), spin_host, "bow", wpn.id)
	var status_id: StringName = &""
	var status_dur: float = 0.0
	if gs != null:
		if gs.fire_blade_timer > 0.0:
			status_id = &"burn"
			status_dur = 3.0
		elif ForgeRuneDatabase.equipped_weapon_rune_id(gs) == &"rune_ember":
			status_id = &"burn"
			status_dur = 3.2
	var proj: Projectile = PROJECTILE_SCENE.instantiate() as Projectile
	proj.source = self
	proj.kind = &"piercing_arrow"
	proj.direction = shot_dir
	proj.push_direction = shot_dir
	proj.speed = 385.0
	proj.lifetime = 1.35
	proj.damage = dmg_amt
	proj.is_crit = is_crit_hit
	proj.element_id = &"wind"
	proj.status_effect = status_id
	proj.status_duration = status_dur
	proj.weapon_type = "bow"
	proj.weapon_id = wpn.id
	proj.combo_stage = 4
	proj.is_heavy_hit = true
	proj.knockback = 185.0
	proj.orb_color = Color(0.50, 0.98, 0.94)
	proj.set("pierce_count", 3)
	proj.set("poise_damage", 38.0)
	proj.collision_layer = 16
	proj.collision_mask = 5
	proj.position = position + Vector2(0.0, -10.0) + shot_dir * 12.0
	get_parent().add_child(proj)
	proj.global_position = global_position + Vector2(0.0, -10.0) + shot_dir * 12.0
	punch_camera(-shot_dir, 4.2)
	shake_camera(2.8, 0.12)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -16.0), "PANAH BADAI!", Color(0.55, 0.98, 0.92))
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"piercing_shot")


## Jurus Charge Penyihir (staff): melepaskan 6 bola arkaik radial pelacak musuh.
func fire_arcane_nova_burst() -> void:
	if get_parent() == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var wpn: WeaponData = current_weapon()
	var base_dir: Vector2 = facing.normalized() if facing.length_squared() > 0.01 else Vector2.DOWN
	var base_dmg: int = roundi(float(gs.total_magic()) * 1.45 + float(gs.total_attack()) * 0.45) if gs != null else 18
	if gs != null and gs.active_archetype_id == &"ember_blade":
		base_dmg = roundi(float(base_dmg) * 1.15)
	var crit_total: float = clampf(wpn.crit_chance + (gs.total_crit_bonus() if gs != null else 0.0) + momentum_crit_bonus(), 0.0, 0.85)
	var counter_boost: bool = consume_counter_ready()
	var spin_host: CanvasItem = self if (_pixel_rig != null and is_instance_valid(_pixel_rig)) else null
	SlashVfx.spawn_charge_spin(get_parent(), global_position + Vector2(0.0, -10.0), spin_host, "staff", wpn.id)
	var status_id: StringName = &""
	var status_dur: float = 0.0
	if gs != null:
		if gs.fire_blade_timer > 0.0:
			status_id = &"burn"
			status_dur = 3.0
		elif ForgeRuneDatabase.equipped_weapon_rune_id(gs) == &"rune_ember":
			status_id = &"burn"
			status_dur = 3.2
	var angles_deg: PackedFloat32Array = PackedFloat32Array([0.0, 60.0, 120.0, 180.0, 240.0, 300.0])
	for ang_deg: float in angles_deg:
		var shot_dir: Vector2 = base_dir.rotated(deg_to_rad(ang_deg)).normalized()
		var variance: float = 1.0 + _rng.randf_range(-0.06, 0.06)
		var is_crit_hit: bool = counter_boost or _rng.randf() < crit_total
		var dmg_amt: int = maxi(2, roundi(float(base_dmg) * variance * (1.5 if is_crit_hit else 1.0)))
		if counter_boost:
			dmg_amt = roundi(float(dmg_amt) * CombatMath.counter_ready_multiplier())
		var proj: Projectile = PROJECTILE_SCENE.instantiate() as Projectile
		proj.source = self
		proj.kind = &"arcane_orb"
		proj.direction = shot_dir
		proj.push_direction = shot_dir
		proj.speed = 235.0
		proj.lifetime = 1.15
		proj.damage = dmg_amt
		proj.is_crit = is_crit_hit
		proj.element_id = &"holy"
		proj.status_effect = status_id
		proj.status_duration = status_dur
		proj.weapon_type = "staff"
		proj.weapon_id = wpn.id
		proj.combo_stage = 4
		proj.is_heavy_hit = true
		proj.knockback = 140.0
		proj.orb_color = Color(0.84, 0.62, 1.0)
		proj.set("homing_strength", 3.2)
		proj.set("poise_damage", 24.0)
		proj.collision_layer = 16
		proj.collision_mask = 5
		proj.position = position + Vector2(0.0, -10.0) + shot_dir * 12.0
		get_parent().add_child(proj)
		proj.global_position = global_position + Vector2(0.0, -10.0) + shot_dir * 12.0
	add_camera_trauma(0.55, 2.4)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -16.0), "NOVA CAHAYA!", Color(0.95, 0.86, 1.0))
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"arcane_nova")


## Jurus Charge Ksatria (greatsword/axe/hammer): hantaman berat peruntuh kuda-kuda dan retakan tanah.
func activate_heavy_cleave_hitbox() -> void:
	activate_spin_hitbox()
	melee_hitbox.damage = roundi(float(melee_hitbox.damage) * 1.25)
	melee_hitbox.knockback = maxf(melee_hitbox.knockback, 210.0)
	melee_hitbox.combo_stage = 4
	melee_hitbox.is_heavy_hit = true
	melee_hitbox.set("poise_damage", 56.0)
	if get_parent() != null:
		EnvImpactVfx.spawn_ground_reaction(get_parent(), global_position + facing * 14.0, facing, true)
		DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -16.0), "HANTAMAN GEMPA!", Color(1.0, 0.78, 0.32))
	shake_camera(4.0, 0.16)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"heavy_cleave")


func activate_melee_hitbox(step: int, area_radius: float = 0.0) -> void:
	melee_hitbox.combo_stage = clampi(step, 1, 3) if state_machine.is_in(&"Attack") else (3 if step >= 5 else 0)
	melee_hitbox.push_direction = facing.normalized()
	var wpn: WeaponData = current_weapon()
	var equipped_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
	var resolved_wtype: String = "unarmed" if equipped_empty else wpn.weapon_type
	var move_str: String = String(chain_move_id)
	if move_str.begins_with("ragam_palu"):
		resolved_wtype = "hammer"
	elif move_str.begins_with("ragam_kapak"):
		resolved_wtype = "axe"
	elif move_str.begins_with("ragam_tombak"):
		resolved_wtype = "spear"
	elif move_str.begins_with("ragam_pedang"):
		resolved_wtype = "sword"
	elif move_str.begins_with("ragam_petinju"):
		resolved_wtype = "unarmed"
	melee_hitbox.weapon_type = resolved_wtype
	melee_hitbox.weapon_id = &"" if equipped_empty else wpn.id
	var is_heavy_slam_finisher: bool = chain_move_id in [&"ragam_palu_4", &"ragam_kapak_4", &"ragam_tombak_4"]
	var is_heavy_weapon_step: bool = (resolved_wtype == "hammer" or resolved_wtype == "axe") and step >= 3
	melee_hitbox.is_heavy_hit = area_radius > 0.0 or step >= 4 or is_heavy_slam_finisher or is_heavy_weapon_step
	var counter_boost: bool = consume_counter_ready()
	var crit_total: float = 1.0 if counter_boost else clampf(wpn.crit_chance + (GameStateStore.ref.total_crit_bonus() if GameStateStore.ref != null else 0.0) + momentum_crit_bonus(), 0.0, 0.85)
	var dmg_res: Dictionary = CombatMath.compute_damage(
		GameStateStore.ref.total_attack(),
		0,
		step,
		wpn.damage_mult,
		crit_total,
		_rng
	)
	melee_hitbox.damage = int(dmg_res["amount"])
	if step >= 3 and GameStateStore.ref != null and GameStateStore.ref.active_archetype_id == &"ember_blade":
		melee_hitbox.damage = roundi(float(melee_hitbox.damage) * 1.15)
	melee_hitbox.is_crit = bool(dmg_res["is_crit"])
	if counter_boost:
		melee_hitbox.is_crit = true
		melee_hitbox.damage = roundi(float(melee_hitbox.damage) * CombatMath.counter_ready_multiplier())
		melee_hitbox.is_heavy_hit = true
	melee_hitbox.knockback = wpn.knockback * CombatMath.combo_knockback_multiplier(step)
	melee_hitbox.element_id = &"holy" if (not equipped_empty and wpn.id == &"crystal_sword") else &""
	melee_hitbox.status_effect = &""
	melee_hitbox.status_duration = 0.0
	if GameStateStore.ref != null:
		if GameStateStore.ref.fire_blade_timer > 0.0:
			melee_hitbox.element_id = &"fire"
			melee_hitbox.status_effect = &"burn"
			melee_hitbox.status_duration = 2.8
		elif step >= 3 and ForgeRuneDatabase.equipped_weapon_rune_id(GameStateStore.ref) == &"rune_ember":
			melee_hitbox.element_id = &"fire"
			melee_hitbox.status_effect = &"burn"
			melee_hitbox.status_duration = 3.2
	var shape_circle: CircleShape2D = melee_shape.shape as CircleShape2D
	if shape_circle != null:
		shape_circle.radius = area_radius if area_radius > 0.0 else wpn.hitbox_radius * (1.2 if step >= 3 else 1.0)
	if area_radius > 0.0 and shape_circle != null:
		# Pusat di lantai, arah dorong radial dihitung oleh penerima benturan.
		melee_hitbox.position = Vector2(0.0, -10.0)
		melee_hitbox.push_direction = Vector2.ZERO
	else:
		melee_hitbox.position = Vector2(0.0, -10.0) + facing * wpn.hitbox_reach
	melee_hitbox.contact_vfx = Callable()
	if uses_weapon_combo() and state_machine.is_in(&"Attack"):
		var visual: Node2D = _pixel_rig.get_v2_visual()
		melee_hitbox.position = to_local(visual.to_global(visual.call("weapon_contact_local") as Vector2))
		melee_hitbox.contact_vfx = visual.call("weapon_impact_callback") as Callable
	melee_hitbox.set_active(true)


func activate_spin_hitbox() -> void:
	melee_hitbox.contact_vfx = Callable()
	melee_hitbox.combo_stage = 3
	melee_hitbox.is_heavy_hit = true
	melee_hitbox.push_direction = Vector2.ZERO # Putaran mendorong secara radial dari pemain.
	var gs: GameStateStore = GameStateStore.ref
	var wpn: WeaponData = current_weapon()
	var equipped_empty: bool = gs != null and gs.equipped_weapon_id == &""
	melee_hitbox.weapon_type = "unarmed" if equipped_empty else wpn.weapon_type
	melee_hitbox.weapon_id = &"" if equipped_empty else wpn.id
	var atk: int = gs.total_attack() if gs != null else 10
	var crit_bonus: float = gs.total_crit_bonus() if gs != null else 0.0
	var counter_boost: bool = consume_counter_ready()
	var charge_crit: float = 1.0 if counter_boost else clampf(0.12 + wpn.crit_chance + crit_bonus + momentum_crit_bonus(), 0.22, 0.90)
	var dmg_res: Dictionary = CombatMath.compute_charge_damage(
		atk,
		0,
		wpn.damage_mult,
		_rng,
		charge_crit
	)
	melee_hitbox.damage = int(dmg_res["amount"])
	if gs != null and gs.active_archetype_id == &"ember_blade":
		melee_hitbox.damage = roundi(float(melee_hitbox.damage) * 1.15)
	melee_hitbox.is_crit = bool(dmg_res["is_crit"])
	if counter_boost:
		melee_hitbox.is_crit = true
		melee_hitbox.damage = roundi(float(melee_hitbox.damage) * CombatMath.counter_ready_multiplier())
		melee_hitbox.is_heavy_hit = true
	melee_hitbox.knockback = wpn.knockback * 2.0
	melee_hitbox.element_id = &"holy" if (not equipped_empty and wpn.id == &"crystal_sword") else &""
	melee_hitbox.status_effect = &""
	melee_hitbox.status_duration = 0.0
	if GameStateStore.ref != null:
		if GameStateStore.ref.fire_blade_timer > 0.0:
			melee_hitbox.element_id = &"fire"
			melee_hitbox.status_effect = &"burn"
			melee_hitbox.status_duration = 3.0
		elif ForgeRuneDatabase.equipped_weapon_rune_id(GameStateStore.ref) == &"rune_ember":
			melee_hitbox.element_id = &"fire"
			melee_hitbox.status_effect = &"burn"
			melee_hitbox.status_duration = 3.2
	var shape_circle: CircleShape2D = melee_shape.shape as CircleShape2D
	if shape_circle != null:
		shape_circle.radius = 36.0
	melee_hitbox.position = Vector2(0.0, -10.0)
	melee_hitbox.set_active(true)


func deactivate_melee_hitbox() -> void:
	melee_hitbox.set_active(false)


## R-06: Input buffer 0,14 dtk lintas state agar klik serang/guling/jurus tepat sebelum animasi selesai tidak hilang.
func buffer_action(action_name: StringName, window: float = CombatMath.INPUT_BUFFER_WINDOW) -> void:
	if action_name == &"":
		return
	_buffered_action = action_name
	_buffer_timer = maxf(0.01, window)


func has_buffered_action(action_name: StringName = &"") -> bool:
	if _buffer_timer <= 0.0 or _buffered_action == &"":
		return false
	if action_name == &"":
		return true
	return _buffered_action == action_name


func consume_buffered_action() -> StringName:
	if _buffer_timer <= 0.0:
		_buffered_action = &""
		return &""
	var act: StringName = _buffered_action
	_buffered_action = &""
	_buffer_timer = 0.0
	return act


func try_execute_buffered_action() -> bool:
	if not has_buffered_action():
		return false
	var act: StringName = _buffered_action
	if act == &"roll":
		if try_start_roll():
			consume_buffered_action()
			return true
		return false
	if act == &"attack":
		consume_buffered_action()
		return try_start_attack()
	if act == &"skill":
		consume_buffered_action()
		return try_cast_skill()
	consume_buffered_action()
	return false


## R-06: Ritme "Pedang Isi MP" — pukulan melee yang mengenai musuh memulihkan MP + memunculkan partikel serap MP.
func grant_melee_mp_on_hit(is_crit_hit: bool, target_pos: Vector2) -> int:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return 0
	var is_spin: bool = state_machine != null and state_machine.is_in(&"Charge")
	var want: int = CombatMath.compute_melee_mp_gain(combo_step, is_crit_hit, is_spin)
	var gained: int = gs.restore_mp(want)
	if gained > 0 and get_parent() != null:
		SlashVfx.spawn_mp_siphon(get_parent(), target_pos, self, gained)
		if gained >= 3 or gs.mp <= int(float(gs.total_max_mp()) * 0.65):
			DamageNumber.spawn_styled(get_parent(), global_position + Vector2(0.0, -14.0), "+%d MP" % gained, &"mp")
	return gained


func spawn_slash_fx(step: int) -> void:
	var wpn_fx: WeaponData = current_weapon()
	var fx_pos: Vector2 = global_position + Vector2(0.0, -12.0)
	if (uses_v3_combo_anim() or uses_weapon_combo()) and state_machine.is_in(&"Attack"):
		pass # Jejak mengikuti frame dan genggaman di ModularCharacterV2.
	elif _pixel_rig != null and is_instance_valid(_pixel_rig):
		var equipped_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
		var wtype_pkr: String = "unarmed" if equipped_empty else wpn_fx.weapon_type
		if wtype_pkr == "spear":
			SlashVfx.spawn_thrust(get_parent(), fx_pos, facing)
		elif wtype_pkr != "unarmed":
			SlashVfx.spawn_swing(get_parent(), fx_pos + facing * 10.0, facing, step)
		SlashVfx.spawn_weapon_accent(get_parent(), fx_pos, facing, step, wtype_pkr)
	elif _rig == null:
		SlashVfx.spawn_swing(get_parent(), fx_pos + facing * 12.0, facing, step)
	else:
		var wtype: String = wpn_fx.weapon_type if (GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id != &"") else "unarmed"
		SlashVfx.spawn_weapon_accent(get_parent(), fx_pos, facing, step, wtype)
	_play_combo_step_sfx(step)
	var style_fam: StringName = _resolve_combo_style_family()
	var is_hammer_feel: bool = wpn_fx.weapon_type == "hammer" or style_fam == &"ragam_palu" or chain_move_id == &"ragam_palu_4"
	var is_axe_feel: bool = wpn_fx.weapon_type == "axe" or style_fam == &"ragam_kapak" or chain_move_id == &"ragam_kapak_4"
	if is_hammer_feel:
		if step >= 4:
			shake_camera(2.9, 0.15)
		elif step == 3:
			shake_camera(2.0, 0.11)
		else:
			shake_camera(0.95, 0.06)
	elif is_axe_feel:
		if step >= 4:
			shake_camera(2.3, 0.12)
		elif step == 3:
			shake_camera(1.7, 0.09)
		else:
			shake_camera(0.65, 0.05)
	elif step >= 4 and chain_move_id == &"ragam_tombak_4":
		shake_camera(2.0, 0.11)
	elif step >= 4:
		shake_camera(1.6, 0.09)
	elif step >= 3:
		shake_camera(1.3, 0.07)
	if step >= 3:
		DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -12.0), tr("msg_combo"), Color(1.0, 0.88, 0.4))


func _resolve_combo_style_family() -> StringName:
	var move_str: String = String(chain_move_id)
	if move_str.begins_with("ragam_pedang"):
		return &"ragam_pedang"
	if move_str.begins_with("ragam_kapak"):
		return &"ragam_kapak"
	if move_str.begins_with("ragam_palu"):
		return &"ragam_palu"
	if move_str.begins_with("ragam_tombak"):
		return &"ragam_tombak"
	if move_str.begins_with("ragam_petinju"):
		return &"ragam_petinju"
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		if gs.basic_style_id in [&"ragam_pedang", &"ragam_kapak", &"ragam_palu", &"ragam_tombak", &"ragam_petinju"]:
			return gs.basic_style_id
		if gs.equipped_weapon_id != &"":
			match current_weapon().weapon_type:
				"hammer":
					return &"ragam_palu"
				"axe":
					return &"ragam_kapak"
				"spear":
					return &"ragam_tombak"
				"sword":
					return &"ragam_pedang"
	return &""


func _play_combo_step_sfx(step: int) -> void:
	if AudioService.ref == null or AudioServer.get_driver_name() == "Dummy":
		return
	var style_fam: StringName = _resolve_combo_style_family()
	if step >= 4:
		var fin_id: StringName = chain_move_id
		if fin_id == &"" and GameStateStore.ref != null:
			fin_id = GameStateStore.ref.finisher_id
		match fin_id:
			&"ragam_palu_4":
				AudioService.ref.play_sfx_id(&"ulti_hammer", &"SFX", -3.0, 0.98)
				AudioService.ref.play_sfx_id(&"swing_hammer", &"SFX", -7.5, 0.86)
				return
			&"ragam_kapak_4":
				AudioService.ref.play_sfx_id(&"swing_axe", &"SFX", -3.5, 0.88)
				AudioService.ref.play_sfx_id(&"combo_hit3", &"SFX", -5.0, 0.84)
				AudioService.ref.play_sfx_id(&"ulti_wind", &"SFX", -9.5, 0.90)
				return
			&"ragam_tombak_4":
				AudioService.ref.play_sfx_id(&"ulti_spear", &"SFX", -3.5, 1.00)
				AudioService.ref.play_sfx_id(&"swing_spear", &"SFX", -7.0, 1.08)
				return
			&"ragam_pedang_4":
				AudioService.ref.play_sfx_id(&"ulti_light", &"SFX", -4.5, 1.06)
				AudioService.ref.play_sfx_id(&"swing_sword", &"SFX", -4.5, 1.12)
				return
			&"ragam_petinju_4":
				AudioService.ref.play_sfx_id(&"combo_hit3", &"SFX", -3.5, 1.10)
				AudioService.ref.play_sfx_id(&"swing_fist", &"SFX", -4.5, 1.15)
				return
		var sfx_id: StringName = &"ulti_light"
		match fin_id:
			&"komet", &"naga", &"meteor":
				sfx_id = &"ulti_fire"
			&"topan", &"langit":
				sfx_id = &"ulti_wind"
			&"pasang":
				sfx_id = &"ulti_water"
			&"kilat":
				sfx_id = &"ulti_lightning"
			&"gerhana", &"gema":
				sfx_id = &"ulti_shadow"
			_:
				if style_fam == &"ragam_palu":
					sfx_id = &"ulti_hammer"
				elif style_fam == &"ragam_tombak":
					sfx_id = &"ulti_spear"
				else:
					sfx_id = &"ulti_light"
		AudioService.ref.play_sfx_id(sfx_id, &"SFX", -4.0)
		return
	match style_fam:
		&"ragam_pedang":
			if step == 3:
				AudioService.ref.play_sfx_id(&"swing_sword", &"SFX", -4.8, 0.94)
				AudioService.ref.play_sfx_id(&"slash", &"SFX", -8.5, 1.10)
			else:
				AudioService.ref.play_sfx_id(&"swing_sword", &"SFX", -5.5 if step == 2 else -6.0, 1.09 if step == 2 else 1.00)
		&"ragam_kapak":
			if step == 3:
				AudioService.ref.play_sfx_id(&"swing_axe", &"SFX", -4.2, 0.91)
				AudioService.ref.play_sfx_id(&"combo_hit3", &"SFX", -7.5, 0.88)
			else:
				AudioService.ref.play_sfx_id(&"swing_axe", &"SFX", -5.0 if step == 2 else -5.5, 1.06 if step == 2 else 1.00)
		&"ragam_palu":
			if step == 3:
				AudioService.ref.play_sfx_id(&"swing_hammer", &"SFX", -3.8, 0.88)
				AudioService.ref.play_sfx_id(&"combo_hit3", &"SFX", -6.5, 0.78)
			else:
				AudioService.ref.play_sfx_id(&"swing_hammer", &"SFX", -4.5 if step == 2 else -5.0, 0.95 if step == 2 else 1.00)
		&"ragam_tombak":
			if step == 3:
				AudioService.ref.play_sfx_id(&"swing_spear", &"SFX", -4.6, 1.18)
				AudioService.ref.play_sfx_id(&"combo_hit3", &"SFX", -8.5, 1.14)
			else:
				AudioService.ref.play_sfx_id(&"swing_spear", &"SFX", -5.4 if step == 2 else -5.8, 1.10 if step == 2 else 1.00)
		&"ragam_petinju":
			if step == 3:
				AudioService.ref.play_sfx_id(&"swing_fist", &"SFX", -4.8, 1.14)
				AudioService.ref.play_sfx_id(&"combo_hit3", &"SFX", -6.5, 1.06)
			else:
				AudioService.ref.play_sfx_id(&"swing_fist", &"SFX", -5.4 if step == 2 else -5.8, 1.08 if step == 2 else 1.00)
		_:
			if step == 3:
				AudioService.ref.play_sfx_id(&"combo_hit3", &"SFX", -5.0)
			else:
				AudioService.ref.play_sfx_id(&"swing", &"SFX", -6.0, 1.09 if step == 2 else 1.0)


func play_charge_spin_fx() -> bool:
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		var visual: Node2D = _pixel_rig.get_v2_visual()
		if visual != null:
			visual.set("use_weapon_attack_clips", false)
			visual.set("use_weapon_attack_vfx", false)
		_charge_spin_t = 0.30
		_charge_spin_step_accum = 0.0
		_pixel_rig.face_vec(facing)
		_pixel_rig.playback_speed = 1.4
		_pixel_rig.restart("chop")
		var wpn_sp: WeaponData = current_weapon()
		var eq_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
		var wtype_sp: String = "unarmed" if eq_empty else wpn_sp.weapon_type
		var wid_sp: StringName = &"" if eq_empty else wpn_sp.id
		SlashVfx.spawn_charge_spin(get_parent(), global_position + Vector2(0.0, -10.0), self, wtype_sp, wid_sp)
		return true
	if _rig == null:
		return false
	_rig.call("face", facing)
	_rig.call("play_charge_spin")
	return true


func set_camera_zoom(z: Vector2) -> void:
	camera.zoom = z


func set_camera_limits(bounds: Rect2i, zoom_val: float = 1.0) -> void:
	var vp_size: Vector2 = get_viewport_rect().size if is_inside_tree() else Vector2(480.0, 270.0)
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		vp_size = Vector2(480.0, 270.0)
	var safe_zoom: float = maxf(0.5, zoom_val)
	var view_w: float = vp_size.x / safe_zoom
	var view_h: float = vp_size.y / safe_zoom
	var pad_x: int = maxi(0, int((view_w - float(bounds.size.x)) * 0.5))
	var pad_y: int = maxi(0, int((view_h - float(bounds.size.y)) * 0.5))
	camera.limit_left = bounds.position.x - pad_x
	camera.limit_top = bounds.position.y - pad_y
	camera.limit_right = bounds.position.x + bounds.size.x + pad_x
	camera.limit_bottom = bounds.position.y + bounds.size.y + pad_y
	snap_camera()


func snap_camera() -> void:
	if _cam_rig != null:
		_cam_rig.reset()
	if camera == null:
		return
	camera.offset = Vector2.ZERO
	camera.position_smoothing_enabled = false
	camera.make_current()
	camera.reset_smoothing()
	camera.force_update_scroll()
	_smoothing_restore_frames = 2


## Bidik bantu: arah ke musuh hidup terdekat dalam AIM_RANGE (atau AIM_RANGE_RANGED untuk busur/tongkat).
## Bila ada arah masukan, hanya musuh dalam ±70° dari arah itu yang dipertimbangkan (pemain tetap bisa memilih sasaran).
## Mengembalikan Vector2.ZERO bila tidak ada.
func aim_assist_dir(input_dir: Vector2) -> Vector2:
	if GameStateStore.ref == null or not GameStateStore.ref.aim_assist:
		return Vector2.ZERO
	var best: Vector2 = Vector2.ZERO
	var best_d: float = AIM_RANGE
	if GameStateStore.ref.equipped_weapon_id != &"":
		var wpn: WeaponData = current_weapon()
		if wpn != null and (wpn.weapon_type == "bow" or wpn.weapon_type == "staff"):
			best_d = AIM_RANGE_RANGED
	var from: Vector2 = global_position + Vector2(0.0, -8.0)
	for n: Node in get_tree().get_nodes_in_group(&"enemies"):
		var e: Node2D = n as Node2D
		if e == null or not is_instance_valid(e) or not e.is_visible_in_tree():
			continue
		var sm: Variant = e.get("state_machine")
		if sm != null and (sm as StateMachine).is_in(&"Dead"):
			continue
		var to: Vector2 = (e.global_position + Vector2(0.0, -8.0)) - from
		var d: float = to.length()
		if d < 1.0 or d >= best_d:
			continue
		if input_dir.length_squared() > 0.01 and input_dir.normalized().dot(to / d) < 0.34:
			continue
		best_d = d
		best = to / d
	return best


func shake_camera(intensity: float, duration: float) -> void:
	if _cam_rig != null:
		_cam_rig.apply_legacy_shake(intensity, duration)


func punch_camera(dir: Vector2, amount: float = 3.0, decay_rate: float = 16.0) -> void:
	if _cam_rig != null:
		_cam_rig.punch(dir, amount, decay_rate)


func add_camera_trauma(amount: float, decay_rate: float = 2.8) -> void:
	if _cam_rig != null:
		_cam_rig.add_trauma(amount, decay_rate)


func clear_camera_impulse(reset_look_ahead: bool = false) -> void:
	if _cam_rig != null:
		_cam_rig.clear_impulse(reset_look_ahead)


func _setup_torch_light() -> void:
	if torch_light == null:
		return
	var grad: Gradient = Gradient.new()
	grad.colors = PackedColorArray([Color(1.0, 0.85, 0.62, 1.0), Color(1.0, 0.72, 0.42, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	var gtex: GradientTexture2D = GradientTexture2D.new()
	gtex.width = 128
	gtex.height = 128
	gtex.fill = GradientTexture2D.FILL_RADIAL
	gtex.fill_from = Vector2(0.5, 0.5)
	gtex.fill_to = Vector2(1.0, 0.5)
	gtex.gradient = grad
	torch_light.texture = gtex


func _refresh_torch_visibility(hour: float) -> void:
	if torch_light == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var has_ember_lantern: bool = gs != null and bool(gs.flags.get("ember_lantern_crafted", false))
	var e_mult: float = 1.30 if has_ember_lantern else 1.0
	torch_light.texture_scale = 2.65 if has_ember_lantern else 2.0
	if gs.is_dark_cave:
		torch_light.enabled = true
		var cave_e: float = 0.90 * e_mult
		torch_light.set_meta(&"base_energy", cave_e)
		torch_light.energy = cave_e
		return
	if gs.is_indoor:
		torch_light.enabled = false
		return
	var factor: float = 0.0
	if hour >= 19.0 or hour < 5.0:
		factor = 1.0
	elif hour >= 17.5 and hour < 19.0:
		factor = (hour - 17.5) / 1.5
	elif hour >= 5.0 and hour < 6.5:
		factor = 1.0 - (hour - 5.0) / 1.5
	torch_light.enabled = factor > 0.02
	var base_e: float = 0.62 * factor * e_mult
	torch_light.set_meta(&"base_energy", base_e)
	torch_light.energy = base_e


func _rig_weapon_for_equipped() -> String:
	if GameStateStore.ref == null or GameStateStore.ref.equipped_weapon_id == &"":
		return ""
	return String(GameStateStore.ref.equipped_weapon_id)


func _rig_armor_for_equipped() -> String:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return ""
	var aid: String = String(gs.equipped_armor_id)
	# Jika memakai zirah berat/kulit/rantai, tampilkan zirah tersebut;
	# jika memakai cloth_tunic atau kosong, ikuti skin_id: mc2 = Tunik Merah pengelana, mc2_slave = Pakaian Tawanan!
	if aid in ["leather_vest", "iron_chainmail", "stone_armor"]:
		return aid
	if gs.skin_id == &"mc2":
		return "tunic_red"
	return ""


func _sync_rig_weapon() -> void:
	if _charge_aura != null:
		_charge_aura.set_weapon_style(_rig_weapon_for_equipped())
	if _pixel_rig != null:
		_pixel_rig.set_weapon(_rig_weapon_for_equipped())
		if GameStateStore.ref != null:
			_pixel_rig.set_appearance(GameStateStore.ref.visible_appearance())
		return
	if _rig != null:
		_rig.call("set_weapon", _rig_weapon_for_equipped())
		if _rig.has_method("set_armor"):
			_rig.call("set_armor", _rig_armor_for_equipped())


func _resolve_pixel_skin() -> String:
	if GameStateStore.ref != null:
		return GameStateStore.ref.get_player_rig_skin()
	return MC_PIXEL_SKIN


func _setup_rig() -> void:
	if _water_fx == null:
		_water_fx = SwimWaterFx.new()
		_water_fx.name = "SwimWaterFx"
		add_child(_water_fx)
		move_child(_water_fx, 1)
	var pkr: PixelKitRig = PIXEL_KIT_RIG_SCENE.instantiate() as PixelKitRig
	if pkr != null:
		pkr.skin = _resolve_pixel_skin()
		pkr.use_v2_visual = true
		pkr.position = Vector2(0.0, PIXEL_KIT_FEET_Y)
		add_child(pkr)
		_pixel_rig = pkr
		_rig = pkr
		sprite.hide()
	if _charge_aura == null:
		_charge_aura = SlashVfx.create_charge_aura(charge_vfx_type)
		add_child(_charge_aura)
	var renderer: Node2D = _pixel_rig if _pixel_rig != null else sprite
	_charge_aura.attach_to_actor(self, renderer, Vector2.ZERO)
	_sync_rig_weapon()


func _apply_skin(skin_id: StringName) -> void:
	if sprite != null:
		sprite.sprite_frames = HeroSprites.get_frames(skin_id)
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		var target_skin: String = _resolve_pixel_skin()
		if _pixel_rig.skin == target_skin:
			_sync_rig_weapon()
			return
		_pixel_rig.set_skin(target_skin)
	_sync_rig_weapon()
	play_directional_anim("idle", false)


func _setup_focus_marker() -> void:
	_ensure_focus_marker()


func _ensure_focus_marker() -> Polygon2D:
	if _focus_marker != null and is_instance_valid(_focus_marker):
		return _focus_marker
	_focus_marker = Polygon2D.new()
	_focus_marker.name = "InteractFocusMarker"
	_focus_marker.top_level = true
	_focus_marker.z_index = 90
	_focus_marker.color = Color(1.0, 0.90, 0.42, 0.92)
	_focus_marker.material = NightLightFx.unshaded_material()
	_focus_marker.polygon = PackedVector2Array([
		Vector2(-3.5, -5.0),
		Vector2(3.5, -5.0),
		Vector2(0.0, 0.0),
	])
	_focus_marker.visible = false
	add_child(_focus_marker)
	return _focus_marker


func _update_focus_marker() -> void:
	if _is_sitting or _focused_interactable == null or not is_instance_valid(_focused_interactable) or not _focused_interactable.is_visible_in_tree():
		if _focus_marker != null:
			_focus_marker.visible = false
		return
	_ensure_focus_marker()
	var y_off: float = -22.0
	var p: Node = _focused_interactable.get_parent()
	if p is NpcActor:
		y_off = -38.0
	_focus_marker.global_position = (_focused_interactable.global_position + Vector2(0.0, y_off + sin(_focus_bob_phase) * 1.8)).round()
	_focus_marker.visible = true


func get_pixel_rig() -> PixelKitRig:
	return _pixel_rig if is_instance_valid(_pixel_rig) else null


func get_focused_interactable() -> Area2D:
	return _nearest_interactable()


func _interactable_priority(area: Area2D) -> int:
	if area == null:
		return 3
	var area_node: Node = area
	var p: Node = area.get_parent()
	for cand: Node in [area_node, p]:
		if cand == null:
			continue
		if cand is NpcActor:
			var npc: NpcActor = cand as NpcActor
			var has_story: bool = npc.has_method(&"_has_active_story_mission") and bool(npc.call(&"_has_active_story_mission"))
			var badge: String = str(npc.call(&"_get_role_badge_text")) if npc.has_method(&"_get_role_badge_text") else ""
			if has_story or badge.begins_with("[?"):
				return 0
			return 1
		if cand is LuminaCrystalRig:
			return 0
		var nm: String = String(cand.name)
		for kw: String in [
			"Story", "Prolog", "Ch1", "ReflectionSpring", "RiverbankWashSpot",
			"FirewoodBundle", "MilaGrave", "Slaver", "CaveSealStele",
			"SnowReliefStele", "Cathedral", "Archive",
		]:
			if nm.contains(kw):
				return 0
	for cand: Node in [area_node, p]:
		if cand == null:
			continue
		if (
			cand is ChestProp
			or (cand is BiomeForageNode and not (cand as BiomeForageNode).is_harvested())
			or (not (cand is BiomeForageNode) and cand.is_in_group(&"biome_forage_nodes"))
			or cand is FishingSpot
			or cand is LightShrine
			or cand is LightTrace
			or cand is CampfireRig
			or cand is CookingSpot
			or cand is MiningNode
			or cand is Portal
			or cand is StudentCenterDoor
			or cand is BedInteractable
			or cand is CaravanStationCounter
			or cand is InteriorStoryInteractable
		):
			return 2
	for cand: Node in [area_node, p]:
		if cand == null:
			continue
		if (
			cand is WorldPropInteractable
			or cand is SeatInteractable
			or cand is ReadableProp
			or cand is DistrictLifeInteractable
			or cand is AcademyActivityInteractable
			or cand is FestivalInteractable
			or cand is CivicInteriorInteractable
		):
			return 3
	return 3


func _nearest_interactable() -> Area2D:
	var best: Area2D = null
	var best_score: float = INF
	var clean_idx: int = _interactables.size() - 1
	while clean_idx >= 0:
		if not is_instance_valid(_interactables[clean_idx]):
			_interactables.remove_at(clean_idx)
		clean_idx -= 1
	var in_combat: bool = is_in_combat()
	var face_dir: Vector2 = facing.normalized() if facing.length_squared() > 0.001 else Vector2.DOWN
	for area: Area2D in _interactables:
		if not is_instance_valid(area) or not area.monitorable or not area.is_visible_in_tree():
			continue
		var prio: int = _interactable_priority(area)
		if in_combat and prio >= 3:
			continue
		var diff: Vector2 = area.global_position - global_position
		var dist: float = diff.length()
		var align: float = face_dir.dot(diff / dist) if dist > 1.0 else 1.0
		var score: float = float(prio) * 24.0 + dist - align * 10.0
		if score < best_score:
			best_score = score
			best = area
	return best


func _refresh_interact_prompt() -> void:
	if activities.shows_stop() or _is_sitting:
		_focused_interactable = null
		var key: String = "prompt_stand" if _is_sitting else "motion_stop_prompt"
		if EventsBus.ref != null and (_last_prompt_text != key or not _last_prompt_visible):
			_last_prompt_visible = true
			_last_prompt_text = key
			EventsBus.ref.interact_prompt_changed.emit(key, true)
		_update_focus_marker()
		return
	var nearest: Area2D = _nearest_interactable() if not _interactables.is_empty() else null
	_focused_interactable = nearest
	if nearest == null:
		if not _obstacle_prompt.is_empty() and activities.active.is_empty() and state_machine.current_state_name() in [&"Idle", &"Move"]:
			if _last_prompt_text != _obstacle_prompt or not _last_prompt_visible:
				_last_prompt_visible = true
				_last_prompt_text = _obstacle_prompt
				EventsBus.ref.interact_prompt_changed.emit(_obstacle_prompt, true)
			_update_focus_marker()
			return
		if _last_prompt_visible or not _last_prompt_text.is_empty():
			_last_prompt_visible = false
			_last_prompt_text = ""
			EventsBus.ref.interact_prompt_changed.emit("", false)
		_update_focus_marker()
		return
	var prompt_text: String = ""
	if nearest.has_method("get_prompt_text"):
		prompt_text = str(nearest.call("get_prompt_text"))
	else:
		prompt_text = str(nearest.get("prompt_key"))
	if prompt_text != _last_prompt_text or not _last_prompt_visible:
		_last_prompt_text = prompt_text
		_last_prompt_visible = true
		EventsBus.ref.interact_prompt_changed.emit(prompt_text, true)
	_update_focus_marker()


func _on_interact_area_entered(area: Area2D) -> void:
	if not _interactables.has(area):
		_interactables.append(area)
	_refresh_interact_prompt()


func _on_interact_area_exited(area: Area2D) -> void:
	_interactables.erase(area)
	_refresh_interact_prompt()


## Respawn in the open world reuses this instance: leave Dead, grant a short spawn grace.
func revive_after_respawn(grace: float = 1.5) -> void:
	if not state_machine.is_in(&"Dead"):
		return
	exit_water_state_safely()
	velocity = Vector2.ZERO
	pending_knockback = Vector2.ZERO
	invuln_timer = grace
	hurtbox.set_invulnerable(true)
	sprite.modulate = Color.WHITE
	state_machine.transition_to(&"Idle")


func _on_hurtbox_hurt(hitbox: Hitbox) -> void:
	if state_machine.is_in(&"Dead") or state_machine.is_in(&"Roll") or invuln_timer > 0.0:
		return
	if (DialogueBox.ref != null and DialogueBox.ref.visible) or (StoryManager.ref != null and StoryManager.ref.is_in_cutscene()):
		return
	var dmg: int = CombatMath.compute_enemy_damage(
		hitbox.damage,
		GameStateStore.ref.total_defense(),
		GameStateStore.ref.relaxed_mode,
		_rng
	)
	GameStateStore.ref.damage_player(dmg)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"hit")
	DamageNumber.spawn_styled(get_parent(), global_position, "-%d" % dmg, &"player_hit")
	if GameStateStore.ref.hp > 0 and hitbox.status_effect != &"":
		GameStateStore.ref.apply_status(hitbox.status_effect, hitbox.status_duration)
	var push_dir: Vector2 = (global_position - hitbox.global_position).normalized()
	if push_dir.length_squared() < 0.01:
		push_dir = -facing
	pending_knockback = push_dir * hitbox.knockback
	if is_in_water_action():
		if GameStateStore.ref.hp <= 0:
			exit_water_state_safely()
			state_machine.transition_to(&"Dead")
		else:
			invuln_timer = maxf(invuln_timer, 0.55)
			hurtbox.set_invulnerable(true)
			trigger_hurt_flash(0.13)
			shake_camera(2.5, 0.10)
		return
	if GameStateStore.ref.hp <= 0:
		state_machine.transition_to(&"Dead")
	else:
		state_machine.transition_to(&"Hurt")


func _on_dialogue_requested(data: DialogueData) -> void:
	state_machine.transition_to(&"Locked")
	if data != null and GameStateStore.ref != null and data.speaker_key == GameStateStore.ref.player_name:
		reply_in_dialogue()


func reply_in_dialogue() -> void:
	if not state_machine.is_in(&"Locked") or _is_sitting:
		return
	if PlayerWaterNav.is_point_in_water(self, global_position + PlayerWaterNav.FOOT_OFFSET):
		play_directional_anim("swim_idle", false)
	elif _pixel_rig != null and _pixel_rig.get_v2_visual() != null:
		activities.serial += 1
		var token: int = activities.serial
		_pixel_rig.playback_speed = 1.35
		_pixel_rig.restart("kerja_bicara")
		await get_tree().create_timer(Activities.Clips.duration("kerja_bicara") / 1.35, false, false, true).timeout
		if is_inside_tree() and activities.serial == token and state_machine.is_in(&"Locked") and _pixel_rig.current_action == "kerja_bicara":
			play_directional_anim("idle", false)
	else:
		play_directional_anim("talk", false)


func _on_dialogue_finished(_id: StringName) -> void:
	_interact_lock_t = 0.18
	if state_machine.is_in(&"Locked"):
		if PlayerWaterNav.is_point_in_water(self, global_position + PlayerWaterNav.FOOT_OFFSET):
			state_machine.transition_to(&"Swim", {"silent": true})
		else:
			state_machine.transition_to(&"Idle")
	_refresh_interact_prompt()

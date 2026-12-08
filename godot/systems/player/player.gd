class_name Player
extends CharacterBody2D

const PROJECTILE_SCENE: PackedScene = preload("res://systems/combat/projectile.tscn")
const RIG_SCENE: PackedScene = preload("res://systems/player/player_rig.tscn")
const PIXEL_KIT_RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const MC_PIXEL_SKIN: String = "hero_arka_v7"
const PIXEL_KIT_FEET_Y: float = -28.0
const PIXEL_KIT_SIT_Y: float = -24.0
## Ground speed (px/s) of a planted foot at playback 1.0, measured from the shared rig gait
## (tools/rig generate.py GAIT, world scale 0.80). Locomotion playback is scaled from the real
## velocity so feet stay planted instead of skating (walk at 92 px/s used to slide 4.8x).
const GAIT_FOOT_SPEED_WALK: float = 19.2
const GAIT_FOOT_SPEED_RUN: float = 60.4
## Below this speed the walk cycle is used; above it the jog/run cycle.
const GAIT_WALK_MAX_SPEED: float = 30.0
const GAIT_MIN_PLAYBACK: float = 0.6
## Sprint (138 px/s) would need 2.3x = 7 steps/s to stay synced, which reads as frantic;
## cap it and accept ~1.2x slide until a longer sprint stride exists.
const GAIT_MAX_PLAYBACK: float = 1.9

@export var move_speed: float = 92.0
@export var roll_speed: float = 195.0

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
var attack_buffered: bool = false
var _buffered_action: StringName = &""
var _buffer_timer: float = 0.0
var attack_hold_time: float = 0.0
var roll_cooldown: float = 0.0
var fireball_cooldown: float = 0.0
var cast_anim_t: float = 0.0 ## sisa waktu pose merapal (anim cast_*), menahan anim diam/jalan
var stamina_delay: float = 0.0
const AIM_RANGE: float = 60.0

var invuln_timer: float = 0.0
var pending_knockback: Vector2 = Vector2.ZERO
var _hurt_flash_t: float = 0.0
var _last_seen_level: int = 1
var _status_fx: PlayerFeedbackFx = null

var _shake_amp: float = 0.0
var _shake_time: float = 0.0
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
var _is_sitting: bool = false
var _seat_cushion_y: float = 0.0
var _last_shader_pos: Vector2 = Vector2(-9999.0, -9999.0)
var _interact_poll_t: float = 0.0
var _interact_lock_t: float = 0.0
var _last_prompt_text: String = ""
var _last_prompt_visible: bool = false
var _focused_interactable: Area2D = null
var _focus_marker: Polygon2D = null
var _water_fx: SwimWaterFx = null
var _water_lift_y: float = 0.0
var _water_visual_on: bool = false
var _water_moving: bool = false
var _safe_land_pos: Vector2 = Vector2.ZERO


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
	_sync_player_shader_pos()
	_update_footsteps()
	if _interact_lock_t > 0.0:
		_interact_lock_t = maxf(0.0, _interact_lock_t - delta)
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
	if roll_cooldown > 0.0:
		roll_cooldown = maxf(0.0, roll_cooldown - delta)
	if fireball_cooldown > 0.0:
		fireball_cooldown = maxf(0.0, fireball_cooldown - delta)
		cast_anim_t = maxf(0.0, cast_anim_t - delta)
	if torch_light != null and torch_light.enabled:
		var base_e: float = float(torch_light.get_meta(&"base_energy", 0.85))
		torch_light.energy = base_e + 0.04 * sin(Time.get_ticks_msec() * 0.008)
	if stamina_delay > 0.0:
		stamina_delay = maxf(0.0, stamina_delay - delta)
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
	if _shake_time > 0.0:
		_shake_time = maxf(0.0, _shake_time - delta)
		camera.offset = Vector2(
			_rng.randf_range(-_shake_amp, _shake_amp),
			_rng.randf_range(-_shake_amp, _shake_amp)
		)
		if _shake_time <= 0.0:
			camera.offset = Vector2.ZERO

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
		var hold_ratio: float = clampf((attack_hold_time - 0.14) / 0.28, 0.0, 1.0) if attack_hold_time >= 0.14 else 0.0
		if _charge_aura != null:
			_charge_aura.hold_ratio = hold_ratio
	elif _rig != null:
		_rig.modulate = sprite.modulate
		var is_atk: bool = state_machine.is_in(&"Attack") or state_machine.is_in(&"Charge")
		var is_run: bool = state_machine.is_in(&"Roll") or (state_machine.is_in(&"Move") and velocity.length() > move_speed * 1.1)
		var is_lunge: bool = state_machine.is_in(&"Attack") and velocity.length() > 80.0
		_rig.call("sync_external", delta, is_atk, is_run, is_lunge)
		var hold_ratio: float = clampf((attack_hold_time - 0.14) / 0.28, 0.0, 1.0) if attack_hold_time >= 0.14 else 0.0
		_rig.call("update_charge_hold", hold_ratio)

	if _buffer_timer > 0.0:
		_buffer_timer = maxf(0.0, _buffer_timer - delta)
		if _buffer_timer <= 0.0:
			_buffered_action = &""
	if state_machine.is_in(&"Attack") or state_machine.is_in(&"Roll") or state_machine.is_in(&"Charge") or state_machine.is_in(&"Hurt"):
		if Input.is_action_just_pressed(&"roll") or (Input.is_action_just_pressed(&"sprint") and can_sprint_tap_roll()):
			buffer_action(&"roll")
		elif Input.is_action_just_pressed(&"attack"):
			buffer_action(&"attack")
		elif Input.is_action_just_pressed(&"skill"):
			buffer_action(&"skill")

	if state_machine.is_in(&"Idle") or state_machine.is_in(&"Move") or state_machine.is_in(&"Attack"):
		if Input.is_action_pressed(&"attack"):
			attack_hold_time += delta
			if attack_hold_time >= 0.42 and not state_machine.is_in(&"Charge"):
				attack_hold_time = 0.0
				try_start_charge_spin()
		else:
			attack_hold_time = 0.0
	else:
		attack_hold_time = 0.0

	if not _interactables.is_empty() or _last_prompt_visible:
		_interact_poll_t += delta
		if _interact_poll_t >= 0.08:
			_interact_poll_t = 0.0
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
	var stride: float = locomotion_step_length(velocity.length())
	if _footstep_distance < stride:
		return
	_footstep_distance = fmod(_footstep_distance, stride)
	var surf: StringName = _surface_underfoot()
	if AudioService.ref != null:
		AudioService.ref.play_footstep(surf, is_run)
	_spawn_surface_step_fx(surf)


## Pick the locomotion cycle and playback so the planted foot moves at `speed` px/s.
## A speed of ~0 (the first frame of Move) is treated as normal walking speed.
func locomotion_gait(speed: float) -> Dictionary:
	var spd: float = speed if speed > 1.0 else move_speed
	if spd <= GAIT_WALK_MAX_SPEED:
		return {"action": "walk", "playback": clampf(spd / GAIT_FOOT_SPEED_WALK, GAIT_MIN_PLAYBACK, GAIT_MAX_PLAYBACK)}
	return {"action": "run", "playback": clampf(spd / GAIT_FOOT_SPEED_RUN, GAIT_MIN_PLAYBACK, GAIT_MAX_PLAYBACK)}


## Distance travelled between two visible foot contacts at `speed` (2 contacts per cycle).
func locomotion_step_length(speed: float) -> float:
	var spd: float = speed if speed > 1.0 else move_speed
	var gait: Dictionary = locomotion_gait(spd)
	var is_walk: bool = str(gait["action"]) == "walk"
	var frames: float = 16.0
	var fps: float = 24.0 if is_walk else 25.0
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		var info: Dictionary = _pixel_rig.get_action_info(str(gait["action"]))
		if not info.is_empty():
			frames = float(info.get("frames", frames))
			fps = float(info.get("fps", fps))
	var steps_per_sec: float = 2.0 * fps * float(gait["playback"]) / maxf(frames, 1.0)
	return spd / maxf(steps_per_sec, 0.1)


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


func _spawn_surface_step_fx(surface: StringName) -> void:
	if DisplayServer.get_name() == "headless" or get_parent() == null:
		return
	_step_side_alt = not _step_side_alt
	var is_run: bool = velocity.length() > move_speed * 1.05
	var move_dir: Vector2 = velocity.normalized() if velocity.length_squared() > 1.0 else facing
	FootstepFx.spawn_step(get_parent(), global_position, move_dir, surface, is_run, _step_side_alt)


func spawn_roll_dust() -> void:
	if DisplayServer.get_name() == "headless" or get_parent() == null:
		return
	FootstepFx.spawn_dash_burst(get_parent(), global_position, facing, _surface_underfoot())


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
	elif state_machine.is_in(&"Attack") or state_machine.is_in(&"Roll") or state_machine.is_in(&"Charge") or state_machine.is_in(&"Hurt"):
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
		if prefix.begins_with("atk"):
			var step_idx: int = clampi(combo_step - 1, 0, 2)
			var wpn_cur: WeaponData = current_weapon()
			var equipped_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
			var wtype: String = "unarmed" if equipped_empty else wpn_cur.weapon_type
			var atk_act: String = "jab"
			var spd: float = 1.18 if step_idx >= 2 else 1.28
			match wtype:
				"axe":
					var axe_seq: Array[String] = ["chop", "cross", "chop"]
					atk_act = axe_seq[step_idx]
					spd = 1.00 if step_idx >= 2 else 1.12
				"spear":
					var spear_seq: Array[String] = ["jab", "cross", "jab"]
					atk_act = spear_seq[step_idx]
					spd = 1.28 if step_idx >= 2 else 1.38
				"sword":
					var sword_seq: Array[String] = ["jab", "cross", "chop"]
					atk_act = sword_seq[step_idx]
					spd = 1.18 if step_idx >= 2 else 1.30
				_:
					var unarmed_seq: Array[String] = ["jab", "cross", "uppercut"]
					atk_act = unarmed_seq[step_idx]
					spd = 1.18 if step_idx >= 2 else 1.28
			_pixel_rig.playback_speed = spd
			_pixel_rig.restart(atk_act)
		elif prefix == "walk" or prefix == "run":
			var gait: Dictionary = locomotion_gait(velocity.length())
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
			if wpn_cur.weapon_type == "axe":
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
	if not GameStateStore.ref.spend_stamina(wpn.stamina_cost):
		EventsBus.ref.notification_requested.emit(tr("msg_tired"))
		return false
	stamina_delay = CombatMath.STAMINA_REGEN_DELAY
	state_machine.transition_to(&"Attack")
	return true


func try_start_charge_spin() -> bool:
	if not GameStateStore.ref.spend_stamina(CombatMath.STAMINA_SPIN):
		EventsBus.ref.notification_requested.emit(tr("msg_tired"))
		return false
	stamina_delay = CombatMath.STAMINA_REGEN_DELAY
	state_machine.transition_to(&"Charge")
	return true


func try_fireball() -> bool:
	return try_cast_skill()


func try_cycle_skill() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs.learned_skills.size() <= 1:
		EventsBus.ref.notification_requested.emit(tr("msg_no_other_skill"))
		return
	var next_id: StringName = gs.cycle_active_skill()
	var sk: Dictionary = SkillDatabase.get_skill(next_id)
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
	var cost_mp: int = int(sk.get("mp_cost", CombatMath.MP_FIREBALL))
	if gs.active_archetype_id == &"mist_stalker" and (sk_id == &"venom" or sk_id == &"nova"):
		cost_mp = maxi(3, cost_mp - 1)
	var charm_disc: int = gs.charm_mp_discount()
	if charm_disc > 0:
		cost_mp = maxi(3, cost_mp - charm_disc)
	if not gs.spend_mp(cost_mp):
		EventsBus.ref.notification_requested.emit(tr("msg_no_mp"))
		return false
	fireball_cooldown = 0.50
	cast_anim_t = 0.34
	play_directional_anim("cast", false)
	var tier: int = gs.record_skill_use(sk_id)
	var t_mult: float = SkillDatabase.tier_multiplier(tier)
	var power: float = float(sk.get("base_power", 1.9))
	var col: Color = sk.get("color", Color(1.0, 0.56, 0.16)) as Color

	if sk_id == &"fire":
		SlashVfx.spawn_skill_vfx(get_parent(), global_position + Vector2(0.0, -10.0) + facing * 10.0, sk_id, 18.0, col)
		var proj: Projectile = PROJECTILE_SCENE.instantiate() as Projectile
		proj.source = self
		proj.direction = facing.normalized()
		proj.speed = 165.0
		proj.lifetime = 1.15
		proj.damage = CombatMath.compute_magic_damage(gs.total_magic(), 0, power * t_mult, _rng)
		if gs.active_archetype_id == &"ember_blade":
			proj.damage = roundi(float(proj.damage) * 1.15)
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
		AudioService.ref.play_sfx_id(&"fireball")
		return true

	var rad: float = float(sk.get("radius", 60.0)) * (1.0 + 0.1 * float(tier - 1))
	SlashVfx.spawn_skill_vfx(get_parent(), global_position + Vector2(0.0, -8.0), sk_id, rad, col)

	if sk_id == &"heal":
		var heal_amt: int = maxi(15, roundi(float(gs.total_max_hp()) * 0.24 * t_mult) + roundi(float(gs.total_magic()) * 1.2))
		var gained: int = gs.heal_player(heal_amt)
		gs.clear_all_statuses()
		AudioService.ref.play_sfx_id(&"heal")
		if get_parent() != null:
			PlayerFeedbackFx.spawn_flask_heal(get_parent(), self)
		if gained > 0:
			DamageNumber.spawn_styled(get_parent(), global_position, "+%d HP" % gained, &"heal")
		return true

	AudioService.ref.play_sfx_id(&"fireball")
	var sk_elem: StringName = &"freeze" if sk_id == &"nova" else (&"poison" if sk_id == &"venom" else (&"holy" if sk_id == &"holy" else &""))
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
		var dmg: int = CombatMath.compute_magic_damage(gs.total_magic(), def_val, power * t_mult, _rng)
		var is_spirit_bonus: bool = sk_id == &"holy" and en.data != null and (en.data.id == &"ghost" or en.data.id == &"wisp")
		if is_spirit_bonus:
			dmg = roundi(float(dmg) * 2.5)
		var push_dir: Vector2 = (en.global_position - global_position).normalized()
		if push_dir.length_squared() < 0.01:
			push_dir = facing
		en.apply_direct_damage(dmg, is_spirit_bonus, push_dir * 90.0, "", sk_elem)
		var sk_st: Dictionary = StatusEffects.skill_inflicted_status(sk_id)
		if not sk_st.is_empty() and en.hp > 0:
			en.apply_status(sk_st["id"] as StringName, float(sk_st["duration"]))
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
		AudioService.ref.play_sfx_id(&"heal")
		if get_parent() != null:
			PlayerFeedbackFx.spawn_flask_heal(get_parent(), self)
		DamageNumber.spawn_styled(get_parent(), global_position, "+%d HP" % gained, &"heal")
		return true
	return false


func try_interact() -> bool:
	if _interact_lock_t > 0.0 or (DialogueBox.ref != null and DialogueBox.ref.is_open()):
		return false
	var target: Area2D = _nearest_interactable()
	if target == null:
		return false
	if target.has_method("interact"):
		target.call("interact", self)
		return true
	return false


func _compute_pixel_rig_y() -> float:
	if not _is_sitting:
		return PIXEL_KIT_FEET_Y + _water_lift_y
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
	if to == &"Swim" or to == &"Mantle":
		return
	if to == &"Locked" and PlayerWaterNav.is_point_in_water(self, global_position + PlayerWaterNav.FOOT_OFFSET):
		return
	exit_water_state_safely()


func begin_sitting(seat_position: Vector2, direction: Vector2 = Vector2.DOWN, seat_cushion_y: float = 0.0) -> void:
	if _is_sitting:
		return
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
	elif _rig != null:
		_rig.call("face", facing)
		_rig.call("play_pose", "sit")


func end_sitting(exit_position: Vector2) -> void:
	if not _is_sitting:
		return
	_is_sitting = false
	_seat_cushion_y = 0.0
	global_position = exit_position
	var body_shape: CollisionShape2D = get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	if body_shape != null:
		body_shape.set_deferred(&"disabled", false)
	state_machine.transition_to(&"Idle")


func activate_melee_hitbox(step: int) -> void:
	var wpn: WeaponData = current_weapon()
	var equipped_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
	melee_hitbox.weapon_type = "unarmed" if equipped_empty else wpn.weapon_type
	melee_hitbox.weapon_id = &"" if equipped_empty else wpn.id
	var crit_total: float = clampf(wpn.crit_chance + (GameStateStore.ref.total_crit_bonus() if GameStateStore.ref != null else 0.0), 0.0, 0.85)
	var dmg_res: Dictionary = CombatMath.compute_damage(
		GameStateStore.ref.total_attack(),
		0,
		step,
		wpn.damage_mult,
		crit_total,
		_rng
	)
	melee_hitbox.damage = dmg_res["amount"]
	if step >= 3 and GameStateStore.ref != null and GameStateStore.ref.active_archetype_id == &"ember_blade":
		melee_hitbox.damage = roundi(float(melee_hitbox.damage) * 1.15)
	melee_hitbox.is_crit = dmg_res["is_crit"]
	melee_hitbox.knockback = wpn.knockback * CombatMath.combo_knockback_multiplier(step)
	melee_hitbox.element_id = &""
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
		shape_circle.radius = wpn.hitbox_radius * (1.2 if step >= 3 else 1.0)
	melee_hitbox.position = Vector2(0.0, -10.0) + facing * wpn.hitbox_reach
	melee_hitbox.set_active(true)


func activate_spin_hitbox() -> void:
	var wpn: WeaponData = current_weapon()
	var equipped_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
	melee_hitbox.weapon_type = "unarmed" if equipped_empty else wpn.weapon_type
	melee_hitbox.weapon_id = &"" if equipped_empty else wpn.id
	var dmg_res: Dictionary = CombatMath.compute_charge_damage(
		GameStateStore.ref.total_attack(),
		0,
		wpn.damage_mult,
		_rng
	)
	melee_hitbox.damage = dmg_res["amount"]
	if GameStateStore.ref != null and GameStateStore.ref.active_archetype_id == &"ember_blade":
		melee_hitbox.damage = roundi(float(melee_hitbox.damage) * 1.15)
	melee_hitbox.is_crit = dmg_res["is_crit"]
	melee_hitbox.knockback = wpn.knockback * 2.0
	melee_hitbox.element_id = &""
	melee_hitbox.status_effect = &""
	melee_hitbox.status_duration = 0.0
	if GameStateStore.ref != null and GameStateStore.ref.fire_blade_timer > 0.0:
		melee_hitbox.element_id = &"fire"
		melee_hitbox.status_effect = &"burn"
		melee_hitbox.status_duration = 3.0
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
		if gained >= 3 or gs.mp <= int(float(gs.max_mp) * 0.65):
			DamageNumber.spawn_styled(get_parent(), global_position + Vector2(0.0, -14.0), "+%d MP" % gained, &"mp")
	return gained


func spawn_slash_fx(step: int) -> void:
	var wpn_fx: WeaponData = current_weapon()
	var fx_pos: Vector2 = global_position + Vector2(0.0, -12.0)
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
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
	AudioService.ref.play_sfx_id(&"swing")
	if wpn_fx.weapon_type == "axe":
		shake_camera(3.2 if step >= 3 else 1.2, 0.12 if step >= 3 else 0.06)
	if step >= 3:
		if wpn_fx.weapon_type != "axe":
			shake_camera(2.5, 0.10)
		DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -12.0), tr("msg_combo"), Color(1.0, 0.88, 0.4))


func play_charge_spin_fx() -> bool:
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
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
	var view_w: float = 480.0 / maxf(0.5, zoom_val)
	var view_h: float = 270.0 / maxf(0.5, zoom_val)
	var pad_x: int = maxi(0, int((view_w - float(bounds.size.x)) * 0.5))
	var pad_y: int = maxi(0, int((view_h - float(bounds.size.y)) * 0.5))
	camera.limit_left = bounds.position.x - pad_x
	camera.limit_top = bounds.position.y - pad_y
	camera.limit_right = bounds.position.x + bounds.size.x + pad_x
	camera.limit_bottom = bounds.position.y + bounds.size.y + pad_y
	snap_camera()


func snap_camera() -> void:
	if camera == null:
		return
	camera.position_smoothing_enabled = false
	camera.make_current()
	camera.reset_smoothing()
	camera.force_update_scroll()
	_smoothing_restore_frames = 2


## Bidik bantu: arah ke musuh hidup terdekat dalam AIM_RANGE. Bila ada arah masukan, hanya musuh dalam ±70° dari
## arah itu yang dipertimbangkan (pemain tetap bisa memilih sasaran). Mengembalikan Vector2.ZERO bila tidak ada.
func aim_assist_dir(input_dir: Vector2) -> Vector2:
	if GameStateStore.ref == null or not GameStateStore.ref.aim_assist:
		return Vector2.ZERO
	var best: Vector2 = Vector2.ZERO
	var best_d: float = AIM_RANGE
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
	_shake_amp = maxf(_shake_amp, intensity)
	_shake_time = maxf(_shake_time, duration)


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
	if pkr == null:
		return
	pkr.skin = _resolve_pixel_skin()
	pkr.position = Vector2(0.0, PIXEL_KIT_FEET_Y)
	add_child(pkr)
	_pixel_rig = pkr
	_rig = pkr
	_sync_rig_weapon()
	if _charge_aura == null:
		_charge_aura = SlashVfx.create_charge_aura()
		_charge_aura.set_weapon_style(_rig_weapon_for_equipped())
		add_child(_charge_aura)
	sprite.visible = false


func _apply_skin(skin_id: StringName) -> void:
	if sprite != null:
		sprite.sprite_frames = HeroSprites.get_frames(skin_id)
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		var target_skin: String = _resolve_pixel_skin()
		if _pixel_rig.skin != target_skin:
			_pixel_rig.set_skin(target_skin)
	_sync_rig_weapon()
	play_directional_anim("idle", false)


func _setup_focus_marker() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_focus_marker = Polygon2D.new()
	_focus_marker.name = "InteractFocusMarker"
	_focus_marker.top_level = true
	_focus_marker.z_index = 90
	_focus_marker.color = Color(1.0, 0.90, 0.42, 0.92)
	_focus_marker.polygon = PackedVector2Array([
		Vector2(-3.5, -5.0),
		Vector2(3.5, -5.0),
		Vector2(0.0, 0.0),
	])
	_focus_marker.visible = false
	add_child(_focus_marker)


func _update_focus_marker() -> void:
	if _focus_marker == null:
		return
	if _is_sitting or _focused_interactable == null or not is_instance_valid(_focused_interactable) or not _focused_interactable.is_visible_in_tree():
		_focus_marker.visible = false
		return
	var bob: float = sin(Time.get_ticks_msec() * 0.008) * 1.8
	var y_off: float = -22.0
	var p: Node = _focused_interactable.get_parent()
	if p is NpcActor:
		y_off = -38.0
	_focus_marker.global_position = _focused_interactable.global_position + Vector2(0.0, y_off + bob)
	_focus_marker.visible = true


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
	var nearest: Area2D = _nearest_interactable()
	_focused_interactable = nearest
	if nearest == null:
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
	var dmg: int = CombatMath.compute_enemy_damage(
		hitbox.damage,
		GameStateStore.ref.total_defense(),
		GameStateStore.ref.relaxed_mode,
		_rng
	)
	GameStateStore.ref.damage_player(dmg)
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
		play_directional_anim("swim_idle" if PlayerWaterNav.is_point_in_water(self, global_position + PlayerWaterNav.FOOT_OFFSET) else "talk", false)


func _on_dialogue_finished(_id: StringName) -> void:
	_interact_lock_t = 0.18
	if state_machine.is_in(&"Locked"):
		if PlayerWaterNav.is_point_in_water(self, global_position + PlayerWaterNav.FOOT_OFFSET):
			state_machine.transition_to(&"Swim", {"silent": true})
		else:
			state_machine.transition_to(&"Idle")
	_refresh_interact_prompt()

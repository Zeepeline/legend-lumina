class_name EnemyBase
extends CharacterBody2D

const PROJECTILE_SCENE: PackedScene = preload("res://systems/combat/projectile.tscn")
const PLAYER_RIG_SCENE_PATH: String = "res://systems/player/player_rig.tscn"
const PIXEL_KIT_RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const COMBAT_SHADER: Shader = preload("res://systems/combat/combat_sprite.gdshader")
const NpcIdleDb = preload("res://core/npc_idle_database.gd")
const HitReaction = preload("res://systems/combat/enemy_hit_reaction.gd")
const BanditHurtPose = preload("res://systems/combat/bandit_hurt_pose.gd")
var _hurt_pose: Sprite2D = null
const PackBrain = preload("res://systems/enemies/pack_brain.gd")
const EMBER_BRAIN_PATH: String = "res://systems/enemies/ember_brain.gd"
const BANDIT_BRAIN_PATH: String = "res://systems/enemies/bandit_brain.gd"
const BANDIT_POSE_PATH: String = "res://systems/enemies/bandit_pose.gd"
const BANDIT_IDS: Array[StringName] = [&"slaver", &"bandit_archer", &"slaver_captain", &"bandit_brute"]
const HEAVY_POISE_IDS: Array[StringName] = [&"golem", &"golemi", &"golemk", &"samurai", &"slaver_captain", &"kryos", &"bandit_brute", &"brute_knight"]
const WILDFIRE_PATH: String = "res://systems/world/wildfire.gd"
static var _legacy_rig_scene: PackedScene = null
const PIXEL_KIT_FEET_Y: float = -28.0
const PIXEL_KIT_COMBO: Array[String] = ["jab", "cross", "uppercut", "chop"]
const PIXEL_KIT_WEAPON_COMBO: Array[String] = ["chop", "cross", "jab"]
const PIXEL_KIT_SKIN_UPGRADES: Dictionary = {
	"slaver": "bandit_melee_v7",
	"bandit_archer": "bandit_archer_v7",
	"bandit_brute": "brawler_hulking_v7",
}
## Daftar skin musuh humanoid yang memakai Rig V2 Modular.
## Catatan: "skel_archer_v7" sengaja dikecualikan agar tetap memakai sprite tengkorak V7
## dan tidak berubah menjadi boneka manusia berdaging V2.
const V2_ENEMY_SKINS: PackedStringArray = [
	"bandit_melee_v7",
	"bandit_archer_v7",
	"bandit2_v7",
	"brawler_hulking_v7",
	"brute_knight_v7",
	"ronin_boss_v7",
	"morgath_boss_v7",
]

@export var data: EnemyData

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var state_machine: StateMachine = $StateMachine
@onready var hp_bar_bg: ColorRect = $HpBarBg
@onready var hp_bar_fill: ColorRect = $HpBarBg/HpBarFill

var hp: int = 50
var max_hp: int = 50
var poise: float = 0.0
var max_poise: float = 45.0
var stagger_broken_timer: float = 0.0
var _poise_regen_delay: float = 0.0
var _poise_bar_bg: ColorRect = null
var _poise_bar_fill: ColorRect = null
var phase2: bool = false
var is_punishable: bool = false
var home_pos: Vector2 = Vector2.ZERO
var facing: Vector2 = Vector2.RIGHT
var pending_knockback: Vector2 = Vector2.ZERO
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _rig: Node2D = null
var _pixel_rig: PixelKitRig = null
var _v2_idle_profile: Dictionary = {}
var _v2_idle_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _v2_idle_clip: String = ""
var _v2_idle_is_loop: bool = false
var _v2_idle_timer: float = 0.0
var _v2_idle_next_timer: float = 0.0
var _v2_idle_last_clip: String = ""
var _v2_idle_initialized: bool = false
var _rig_combo_step: int = 0
var _rig_windup_act: String = ""
var _rig_windup_peak: int = -1
var _combat_mat: ShaderMaterial = null
var _flash_tween: Tween = null
var _telegraph_glow_active: bool = false
var _v2_telegraph_tween: Tween = null
var _recoil_tween: Tween = null
var _recoil_target: Node2D = null
var _recoil_rest: Vector2 = Vector2.ZERO
var _recoil_rest_scale: Vector2 = Vector2.ONE
var _recoil_rest_rot: float = 0.0
var _recoil_offset: Vector2 = Vector2.ZERO
var _recoil_bounce_y: float = 0.0
var _recoil_scale_mult: Vector2 = Vector2.ONE
var _stagger_guard: float = 0.0
var _hp_trail_fill: ColorRect = null
var _hp_trail_tween: Tween = null
var _combat_fx: EnemyCombatFx = null
var _active_telegraph: Node2D = null
var _entered_hurt_this_hit: bool = false
var _last_aggro_alert_ms: int = -10000
var _ember_attack_step: int = 0
var _ember_pattern: StringName = &"shoot"
var _golem_attack_step: int = 0
var _golem_pattern: StringName = &"punch"
var _golem_asleep: bool = false
var _golem_waking_t: float = 0.0
var _last_walk_dust_frame: int = -1
const AI_CULL_DIST_SQ: float = 560.0 * 560.0
const AI_CULL_CHECK_STEP: float = 0.35

var active_statuses: Dictionary = {}
var _status_tick_accum: Dictionary = {}
var _status_vfx: EnemyStatusVfx = null
var _ai_culled: bool = false
var _ai_cull_timer: float = 0.0
## Otak bersama kawanan; null = mob soliter dengan AI biasa.
var pack_brain: PackBrain = null
var is_pack_minion: bool = false
## Batas jumlah kawanan dari pemunculnya (0 = pakai data.pack_size).
var pack_limit: int = 0
## Arah serang yang dipilih kawanan untuk Windup berikutnya (nol = ke pemain).
var strike_aim: Vector2 = Vector2.ZERO
## Serangan pilihan otak kawanan; kosong = pola bawaan. Kunci: windup, active, recover, lunge,
## ranged, pattern, power, push, fake, rig, peak.
var strike: Dictionary = {}
## Cara bandit mengakhiri pertarungan: &"" = berlutut, &"flee" = langsung kabur.
var yield_mode: StringName = &""
var yield_hold: Callable = Callable()
var _pose: Sprite2D = null
var _steer_dir: Vector2 = Vector2.ZERO
var _orbit_sign: float = 1.0
var _dialogue_frozen: bool = false
var _last_safe_land_pos: Vector2 = Vector2.ZERO
var _has_safe_land_pos: bool = false
var _water_check_acc: float = 0.0


static func is_dialogue_blocking() -> bool:
	return DialogueBox.ref != null and is_instance_valid(DialogueBox.ref) and DialogueBox.ref.visible


func _update_dialogue_freeze() -> bool:
	var should_freeze: bool = is_dialogue_blocking()
	if should_freeze != _dialogue_frozen:
		_dialogue_frozen = should_freeze
		if should_freeze:
			velocity = Vector2.ZERO
			set_attack_hitbox(false)
			clear_active_telegraph()
			if state_machine != null:
				state_machine.process_mode = PROCESS_MODE_DISABLED
		else:
			if state_machine != null:
				state_machine.process_mode = PROCESS_MODE_DISABLED if _ai_culled else PROCESS_MODE_INHERIT
	return should_freeze


func _enforce_dry_land(delta: float) -> void:
	if data == null or data.ai_type == "fly" or hp <= 0:
		return
	_water_check_acc += delta
	if _water_check_acc < 0.10:
		return
	_water_check_acc = 0.0
	var foot_pt: Vector2 = global_position + Vector2(0.0, -4.0)
	if not PlayerWaterNav.is_point_in_water(self, foot_pt):
		_last_safe_land_pos = global_position
		_has_safe_land_pos = true
	elif _has_safe_land_pos:
		global_position = _last_safe_land_pos
		velocity = Vector2.ZERO


func _physics_process(delta: float) -> void:
	if _update_dialogue_freeze():
		velocity = Vector2.ZERO
		return
	_enforce_dry_land(delta)
	_stagger_guard = maxf(0.0, _stagger_guard - delta)
	if state_machine == null or not state_machine.is_in(&"Dead"):
		if stagger_broken_timer > 0.0:
			stagger_broken_timer = maxf(0.0, stagger_broken_timer - delta)
			if stagger_broken_timer <= 0.0:
				poise = 0.0
				set_punishable(false)
				_sync_status_vfx()
			_update_poise_bar()
		elif poise > 0.0:
			_poise_regen_delay = maxf(0.0, _poise_regen_delay - delta)
			if _poise_regen_delay <= 0.0:
				poise = maxf(0.0, poise - 10.0 * delta)
				_update_poise_bar()
	if not active_statuses.is_empty() and state_machine != null and not state_machine.is_in(&"Dead"):
		tick_statuses(delta)
	_ai_cull_timer -= delta
	if _ai_cull_timer <= 0.0:
		_ai_cull_timer = AI_CULL_CHECK_STEP
		_update_distance_culling()
	if _ai_culled:
		return
	if pack_brain != null:
		pack_brain.tick(delta)
	if _rig != null and _rig.has_method(&"tick_external_vfx"):
		_rig.call(&"tick_external_vfx", delta, velocity.length() > 14.0, false)


func _update_distance_culling() -> void:
	var is_boss_enemy: bool = data != null and data.is_boss
	if is_boss_enemy or not active_statuses.is_empty() or stagger_broken_timer > 0.0:
		_set_ai_culled(false)
		return
	var player: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if player == null or not is_instance_valid(player):
		_set_ai_culled(false)
		return
	var far: bool = global_position.distance_squared_to(player.global_position) > AI_CULL_DIST_SQ
	var can_sleep: bool = far and state_machine != null and (state_machine.is_in(&"Idle") or state_machine.is_in(&"Patrol"))
	_set_ai_culled(can_sleep)


func _set_ai_culled(culled: bool) -> void:
	if _ai_culled == culled:
		return
	_ai_culled = culled
	if culled:
		velocity = Vector2.ZERO
	var mode: ProcessMode = PROCESS_MODE_DISABLED if (culled or _dialogue_frozen) else PROCESS_MODE_INHERIT
	if state_machine != null:
		state_machine.process_mode = mode
	if _rig != null:
		_rig.process_mode = mode
	if _status_vfx != null and is_instance_valid(_status_vfx):
		_status_vfx.process_mode = mode
	if _combat_fx != null and is_instance_valid(_combat_fx):
		_combat_fx.process_mode = mode


func _ready() -> void:
	rng.randomize()
	_v2_idle_rng.randomize()
	_orbit_sign = 1.0 if rng.randf() < 0.5 else -1.0
	add_to_group(&"enemies")
	home_pos = global_position
	hitbox.source = self
	hurtbox.hurt.connect(_on_hurtbox_hurt)
	if data != null and data.is_boss and not String(data.boss_flag).is_empty():
		if bool(GameStateStore.ref.get_flag(data.boss_flag, false)):
			queue_free()
			return
	_setup_hp_trail()
	_setup_from_data()
	_setup_poise_bar()
	_update_hp_bar()
	_update_poise_bar()
	if not is_pack_minion and (pack_size() > 1 or (data != null and (data.id == &"ember_slime" or data.id in BANDIT_IDS))):
		call_deferred(&"_gather_pack")


func _exit_tree() -> void:
	_reset_hit_recoil()
	CombatDirector.release_all(self)
	if pack_brain != null:
		pack_brain.remove(self, false)
	clear_active_telegraph()
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	if _v2_telegraph_tween != null and _v2_telegraph_tween.is_valid():
		_v2_telegraph_tween.kill()
	if _hp_trail_tween != null and _hp_trail_tween.is_valid():
		_hp_trail_tween.kill()


func _setup_hp_trail() -> void:
	if hp_bar_bg == null or _hp_trail_fill != null:
		return
	_hp_trail_fill = ColorRect.new()
	_hp_trail_fill.name = "HpBarTrail"
	_hp_trail_fill.position = Vector2(1.0, 1.0)
	_hp_trail_fill.size = Vector2(22.0, 2.0)
	_hp_trail_fill.color = Color(1.0, 0.94, 0.72, 0.92)
	hp_bar_bg.add_child(_hp_trail_fill)
	hp_bar_bg.move_child(_hp_trail_fill, 0)


func _setup_poise_bar() -> void:
	if hp_bar_bg == null or _poise_bar_bg != null:
		return
	_poise_bar_bg = ColorRect.new()
	_poise_bar_bg.name = "PoiseBarBg"
	_poise_bar_bg.offset_left = hp_bar_bg.offset_left
	_poise_bar_bg.offset_right = hp_bar_bg.offset_right
	_poise_bar_bg.offset_top = hp_bar_bg.offset_bottom + 1.0
	_poise_bar_bg.offset_bottom = hp_bar_bg.offset_bottom + 3.0
	_poise_bar_bg.color = Color("#1a1418")
	_poise_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_poise_bar_bg.visible = false
	add_child(_poise_bar_bg)
	_poise_bar_fill = ColorRect.new()
	_poise_bar_fill.name = "PoiseBarFill"
	_poise_bar_fill.position = Vector2(1.0, 0.0)
	_poise_bar_fill.size = Vector2(0.0, 2.0)
	_poise_bar_fill.color = Color("#f2c641")
	_poise_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_poise_bar_bg.add_child(_poise_bar_fill)


func is_stagger_broken() -> bool:
	return stagger_broken_timer > 0.0


func _update_poise_bar() -> void:
	if _poise_bar_bg == null or _poise_bar_fill == null:
		return
	if hp <= 0 or (poise <= 0.01 and stagger_broken_timer <= 0.0):
		_poise_bar_bg.visible = false
		return
	_poise_bar_bg.visible = true
	if hp_bar_bg != null:
		_poise_bar_bg.offset_left = hp_bar_bg.offset_left
		_poise_bar_bg.offset_right = hp_bar_bg.offset_right
		_poise_bar_bg.offset_top = hp_bar_bg.offset_bottom + 1.0
		_poise_bar_bg.offset_bottom = hp_bar_bg.offset_bottom + 3.0
	var ratio: float = clampf(stagger_broken_timer / 2.2, 0.0, 1.0) if stagger_broken_timer > 0.0 else clampf(poise / maxf(1.0, max_poise), 0.0, 1.0)
	_poise_bar_fill.size.x = 22.0 * ratio
	if stagger_broken_timer > 0.0:
		var blink: bool = int(Time.get_ticks_msec() / 90) % 2 == 0
		_poise_bar_fill.color = Color(1.0, 0.36, 0.16, 1.0) if blink else Color(1.0, 0.72, 0.22, 1.0)
	else:
		_poise_bar_fill.color = Color("#f2c641")


func apply_poise_damage(amount: float, hit_dir: Vector2 = Vector2.ZERO) -> bool:
	if amount <= 0.0 or hp <= 0 or stagger_broken_timer > 0.0:
		return false
	poise = minf(max_poise, poise + amount)
	_poise_regen_delay = 2.8
	_update_poise_bar()
	if poise >= max_poise:
		poise = max_poise
		stagger_broken_timer = 2.2
		set_punishable(true)
		set_attack_hitbox(false)
		clear_active_telegraph()
		set_telegraph_glow(false)
		if get_parent() != null:
			var vfx_off_y: float = _v2_large_body_vfx_offset_y()
			EnemyCombatFx.spawn_stagger_break_fx(get_parent(), global_position + Vector2(0.0, -10.0 + vfx_off_y))
			DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -24.0 + vfx_off_y), "GOYAH!", Color(1.0, 0.88, 0.30))
		HitStop.apply(get_tree(), 0.095, 0.04)
		var pl_stagger: Player = find_player() as Player
		if pl_stagger != null and is_instance_valid(pl_stagger) and pl_stagger.has_method(&"punch_camera"):
			var kick_dir: Vector2 = hit_dir.normalized() if hit_dir.length_squared() > 0.01 else (global_position - pl_stagger.global_position).normalized()
			if kick_dir.length_squared() < 0.01:
				kick_dir = -facing
			pl_stagger.call(&"punch_camera", kick_dir, 4.4, 12.0)
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"stagger_break")
		_update_poise_bar()
		_sync_status_vfx()
		return true
	return false


func _v2_large_body_type() -> String:
	if _pixel_rig == null or not is_instance_valid(_pixel_rig) or not _pixel_rig.use_v2_visual:
		return ""
	var bt: String = _pixel_rig.get_build_id()
	if bt == "heavy" or bt == "hulking":
		return bt
	return ""


func _v2_large_body_vfx_offset_y() -> float:
	match _v2_large_body_type():
		"hulking":
			return -7.0
		"heavy":
			return -4.0
		_:
			return 0.0


func _v2_large_body_bar_lift(pkr: PixelKitRig, sc: float) -> float:
	if pkr == null or not pkr.use_v2_visual:
		return 0.0
	match pkr.get_build_id():
		"hulking":
			return 11.0 * sc
		"heavy":
			return 6.0 * sc
		_:
			return 0.0


func get_body_visual_height() -> float:
	var sc: float = data.sprite_scale if data != null else 1.0
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		return _pixel_rig.get_visual_height() * sc + _v2_large_body_bar_lift(_pixel_rig, sc)
	if _rig != null and is_instance_valid(_rig):
		return 38.0 * sc
	if data != null and data.id == &"golem":
		if _golem_asleep:
			return 44.0 * sc
		return 104.0 * sc
	if data != null:
		return float(data.frame_size.y) * sc
	return 24.0


func set_punishable(active: bool) -> void:
	var want: bool = active and hp > 0 and (state_machine == null or not state_machine.is_in(&"Dead"))
	if is_punishable == want:
		return
	is_punishable = want
	_sync_combat_fx()


func _sync_combat_fx() -> void:
	var alive: bool = hp > 0 and (state_machine == null or not state_machine.is_in(&"Dead"))
	var show_p2: bool = alive and phase2 and data != null and data.is_boss
	var show_punish: bool = alive and is_punishable
	if not show_p2 and not show_punish:
		if _combat_fx != null and is_instance_valid(_combat_fx):
			_combat_fx.sync_combat_state(false, false)
		return
	if _combat_fx == null or not is_instance_valid(_combat_fx):
		var bid: StringName = data.id if data != null else &""
		_combat_fx = EnemyCombatFx.create_aura_node(bid, get_body_visual_height())
		add_child(_combat_fx)
	_combat_fx.sync_combat_state(show_p2, show_punish, get_body_visual_height())


func trigger_aggro_alert() -> void:
	if get_parent() == null or hp <= 0:
		return
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _last_aggro_alert_ms < 3200:
		return
	_last_aggro_alert_ms = now_ms
	EnemyCombatFx.spawn_aggro_alert(get_parent(), self, get_body_visual_height())


func clear_active_telegraph() -> void:
	if _active_telegraph != null and is_instance_valid(_active_telegraph):
		if _active_telegraph.has_method(&"cancel"):
			_active_telegraph.call(&"cancel")
		elif not _active_telegraph.is_queued_for_deletion():
			_active_telegraph.queue_free()
	_active_telegraph = null
	if pack_brain != null:
		pack_brain.telegraph_over(self)


func spawn_attack_telegraph(duration: float, is_chain: bool = false) -> void:
	clear_active_telegraph()
	if data == null or get_parent() == null:
		return
	if not strike.is_empty() and pack_brain != null and pack_brain.telegraph(self, duration):
		return
	if data.is_boss:
		spawn_boss_telegraph(duration)
		return
	var is_ranged: bool = uses_ranged_attack()
	_active_telegraph = EnemyCombatFx.spawn_enemy_telegraph(
		get_parent(),
		self,
		facing,
		duration,
		is_ranged,
		is_chain,
		get_body_visual_height()
	)


func supports_chain_attack() -> bool:
	if data == null:
		return false
	if not strike.is_empty() or (GameStateStore.ref != null and GameStateStore.ref.relaxed_mode):
		return false
	if data.is_boss and phase2:
		return true
	if data.id == &"golem":
		return _golem_pattern == &"punch"
	return data.id == &"slaver" or data.id == &"golemi"


func prepare_attack_pattern() -> void:
	if data == null:
		return
	if not strike.is_empty():
		_ember_pattern = strike.get("pattern", _ember_pattern)
		return
	if data.id == &"ember_slime":
		const PATTERNS: Array[StringName] = [&"shoot", &"tackle", &"shoot", &"burst"]
		_ember_pattern = PATTERNS[_ember_attack_step % PATTERNS.size()]
		_ember_attack_step = (_ember_attack_step + 1) % PATTERNS.size()
		return
	if data.id == &"golem":
		const GOLEM_PATTERNS: Array[StringName] = [&"punch", &"throw", &"punch", &"slam"]
		var chosen: StringName = GOLEM_PATTERNS[_golem_attack_step % GOLEM_PATTERNS.size()]
		_golem_attack_step = (_golem_attack_step + 1) % GOLEM_PATTERNS.size()
		var pl_g: Node2D = find_player()
		if pl_g != null and is_instance_valid(pl_g):
			var dist_g: float = global_position.distance_to(pl_g.global_position)
			if dist_g > 76.0 and chosen == &"slam":
				chosen = &"throw"
			elif dist_g <= 56.0 and chosen == &"throw":
				chosen = &"slam"
		_golem_pattern = chosen


func uses_ranged_attack() -> bool:
	if strike.has("ranged"):
		return strike["ranged"]
	if data == null or data.ai_type != "ranged":
		return false
	if data.id == &"ember_slime":
		return _ember_pattern != &"tackle"
	if data.id == &"golem":
		return _golem_pattern != &"punch"
	return true


func get_attack_phase_duration() -> float:
	if strike.has("active"):
		return strike["active"]
	if data != null and data.id == &"golem":
		match _golem_pattern:
			&"slam":
				return 0.56
			&"throw":
				return 0.48
			&"punch":
				return 0.50
	return data.attack_sec if data != null else 0.25


func get_ranged_release_delay() -> float:
	if data != null and data.id == &"golem":
		if _golem_pattern == &"slam" or _golem_pattern == &"throw":
			return 0.27
	return 0.08


func is_sleeping_golem() -> bool:
	return data != null and data.id == &"golem" and _golem_asleep


func is_waking_golem() -> bool:
	return data != null and data.id == &"golem" and _golem_waking_t > 0.0


func start_golem_awaken() -> float:
	if data == null or data.id != &"golem":
		return 0.0
	_golem_asleep = false
	_golem_waking_t = 1.02
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(&"awaken"):
		sprite.play(&"awaken")
	_spawn_golem_effect(10, 0, 3, 10.0, Vector2(0.0, 2.0))
	_spawn_golem_effect(11, 0, 4, 10.0, Vector2(0.0, -2.0))
	var pl_awk: Player = find_player() as Player
	if pl_awk != null and is_instance_valid(pl_awk) and pl_awk.global_position.distance_to(global_position) <= 220.0:
		pl_awk.shake_camera(1.6, 0.22)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"boss_roar", &"SFX", -7.5, 0.74)
	return _golem_waking_t


func tick_golem_awaken(delta: float) -> bool:
	if not is_waking_golem():
		return false
	_golem_waking_t -= delta
	if _golem_waking_t <= 0.0:
		_golem_waking_t = 0.0
		_spawn_golem_effect(10, 0, 3, 12.0, Vector2(0.0, 2.0))
		return true
	return false


func return_golem_to_sleep() -> void:
	if data == null or data.id != &"golem":
		return
	_golem_asleep = true
	_golem_waking_t = 0.0
	_last_walk_dust_frame = -1
	_spawn_golem_effect(10, 0, 3, 10.0, Vector2(0.0, 2.0))
	play_anim(&"dormant")


func tick_walk_step_fx() -> void:
	if data == null or sprite == null or get_parent() == null:
		return
	if data.id == &"shroom":
		if sprite.animation != &"move" or not sprite.is_playing():
			_last_walk_dust_frame = -1
			return
		var cur_sf: int = sprite.frame
		if cur_sf == _last_walk_dust_frame:
			return
		_last_walk_dust_frame = cur_sf
		if cur_sf == 2:
			SlashVfx.spawn_water_shroom_vfx(get_parent(), position, &"step", facing)
		return
	if data.id != &"golem":
		return
	if sprite.animation != &"move" or not sprite.is_playing():
		_last_walk_dust_frame = -1
		return
	var cur_f: int = sprite.frame
	if cur_f == _last_walk_dust_frame:
		return
	_last_walk_dust_frame = cur_f
	if cur_f == 1 or cur_f == 3:
		_spawn_golem_effect(10, 0, 2, 13.0, Vector2(facing.x * 16.0, 2.0))
		var pl_st: Player = find_player() as Player
		if pl_st != null and is_instance_valid(pl_st) and pl_st.global_position.distance_to(global_position) <= 96.0:
			pl_st.shake_camera(0.40, 0.045)


func trigger_melee_ground_impact() -> void:
	if data == null or get_parent() == null:
		return
	if data.id == &"shroom":
		var sh_dir: Vector2 = facing.normalized() if facing.length_squared() > 0.01 else Vector2.RIGHT
		SlashVfx.spawn_water_shroom_vfx(get_parent(), position + sh_dir * 8.0, &"impact", sh_dir)
		return
	if data.id == &"golem" and _golem_pattern == &"punch":
		var fist_dir: Vector2 = facing.normalized() if facing.length_squared() > 0.01 else Vector2.RIGHT
		var fist_pos: Vector2 = position + Vector2(fist_dir.x * 42.0, -2.0)
		SlashVfx.spawn_ground_fissure(get_parent(), fist_pos, 42.0, fist_dir, true, false)
		_spawn_golem_effect(10, 0, 3, 12.0, Vector2(fist_dir.x * 36.0, 2.0))
		_spawn_golem_effect(11, 0, 4, 11.0, Vector2(fist_dir.x * 40.0, 0.0))
		var pl_hit: Player = find_player() as Player
		if pl_hit != null and is_instance_valid(pl_hit) and pl_hit.global_position.distance_to(global_position) <= 220.0:
			pl_hit.shake_camera(1.8, 0.12)
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"hit", &"SFX", -4.0, 0.72)
	elif data.id == &"golemi":
		var ice_dir: Vector2 = facing.normalized() if facing.length_squared() > 0.01 else Vector2.RIGHT
		SlashVfx.spawn_ground_fissure(get_parent(), position + ice_dir * 18.0 + Vector2(0.0, 3.0), 28.0, ice_dir, true, true)


func _setup_from_data() -> void:
	if data == null:
		return
	max_hp = data.max_hp
	hp = max_hp
	if data.is_boss:
		max_poise = 120.0
	elif data.id in HEAVY_POISE_IDS:
		max_poise = 85.0 if data.id == &"brute_knight" else 75.0
	else:
		max_poise = 45.0
	poise = 0.0
	stagger_broken_timer = 0.0
	_poise_regen_delay = 0.0
	if data.ai_type == "fly":
		collision_mask = 0
	if body_shape != null and body_shape.shape is CircleShape2D:
		var dup_body: CircleShape2D = (body_shape.shape as CircleShape2D).duplicate() as CircleShape2D
		dup_body.radius = data.collision_radius
		body_shape.shape = dup_body
	sprite.scale = Vector2(data.sprite_scale, data.sprite_scale)
	sprite.modulate = data.sprite_tint
	sprite.offset = Vector2(0.0, -float(data.frame_size.y) * 0.5)
	if not data.rig_skin.is_empty():
		sprite.visible = false
		_setup_rig(data.rig_skin, data.rig_weapon, data.sprite_scale)
		play_anim(&"idle")
	elif data.sprite_sheet != null:
		sprite.sprite_frames = _build_sprite_frames(data.sprite_sheet, data.frame_size)
		if data.id == &"golem":
			_golem_asleep = true
			_golem_waking_t = 0.0
			sprite.offset = Vector2(0.0, -float(data.frame_size.y) * 0.5 + 8.0)
			if hp_bar_bg != null:
				hp_bar_bg.offset_top = -112.0
				hp_bar_bg.offset_bottom = -108.0
			var g_shadow: Node2D = get_node_or_null(^"Shadow") as Node2D
			if g_shadow != null:
				g_shadow.scale = Vector2(5.2, 2.4) * data.sprite_scale
			if hurtbox != null:
				hurtbox.position = Vector2(0.0, -32.0)
				var hurt_cs: CollisionShape2D = hurtbox.get_node_or_null(^"CollisionShape2D") as CollisionShape2D
				if hurt_cs != null and hurt_cs.shape is CircleShape2D:
					var dup_hurt: CircleShape2D = (hurt_cs.shape as CircleShape2D).duplicate() as CircleShape2D
					dup_hurt.radius = 36.0
					hurt_cs.shape = dup_hurt
			if hitbox != null:
				var hit_cs: CollisionShape2D = hitbox.get_node_or_null(^"CollisionShape2D") as CollisionShape2D
				if hit_cs != null and hit_cs.shape is CircleShape2D:
					var dup_hit: CircleShape2D = (hit_cs.shape as CircleShape2D).duplicate() as CircleShape2D
					dup_hit.radius = 26.0
					hit_cs.shape = dup_hit
		play_anim(&"idle")
	_ensure_combat_material()


func _setup_rig(skin_name: String, weapon_name: String, sc: float) -> void:
	if _rig != null and is_instance_valid(_rig):
		_rig.queue_free()
	_rig = null
	_pixel_rig = null
	_v2_idle_profile.clear()
	_v2_idle_clip = ""
	_v2_idle_is_loop = false
	_v2_idle_timer = 0.0
	_v2_idle_next_timer = 0.0
	_v2_idle_last_clip = ""
	_v2_idle_initialized = false
	var resolved_skin: String = str(PIXEL_KIT_SKIN_UPGRADES.get(skin_name, skin_name))
	var use_v2_enemy: bool = V2_ENEMY_SKINS.has(resolved_skin)
	var meta_path: String = "res://assets/rig/%s/anim_meta.json" % resolved_skin
	if FileAccess.file_exists(meta_path) or use_v2_enemy:
		var pkr: PixelKitRig = PIXEL_KIT_RIG_SCENE.instantiate() as PixelKitRig
		if pkr != null:
			pkr.skin = resolved_skin
			if use_v2_enemy:
				pkr.use_v2_visual = true
				# Terapkan senjata V2 sebelum add_child() agar _ready() langsung memakai tampilan final.
				# Morgath, Kapten Bandit, & Ksatria Raksasa Gelanggang memakai held + weapon_color asli dari outfits.json.
				if resolved_skin == "morgath_boss_v7" or resolved_skin == "bandit2_v7" or resolved_skin == "brute_knight_v7":
					pkr.weapon_id = ""
				elif not weapon_name.is_empty():
					pkr.weapon_id = weapon_name
			pkr.scale = Vector2(sc, sc)
			pkr.position = Vector2(0.0, PIXEL_KIT_FEET_Y * sc)
			pkr.modulate = base_tint()
			add_child(pkr)
			_pixel_rig = pkr
			_rig = pkr
			var v2_large: String = _v2_large_body_type()
			if not v2_large.is_empty():
				if hurtbox != null:
					hurtbox.position = Vector2(0.0, -14.0 if v2_large == "hulking" else -12.0)
					var hurt_cs_v2: CollisionShape2D = hurtbox.get_node_or_null(^"CollisionShape2D") as CollisionShape2D
					if hurt_cs_v2 != null and hurt_cs_v2.shape is CircleShape2D:
						var dup_hurt_v2: CircleShape2D = (hurt_cs_v2.shape as CircleShape2D).duplicate() as CircleShape2D
						dup_hurt_v2.radius = 16.0 if v2_large == "hulking" else 14.0
						hurt_cs_v2.shape = dup_hurt_v2
				if hitbox != null:
					var hit_cs_v2: CollisionShape2D = hitbox.get_node_or_null(^"CollisionShape2D") as CollisionShape2D
					if hit_cs_v2 != null and hit_cs_v2.shape is CircleShape2D:
						var dup_hit_v2: CircleShape2D = (hit_cs_v2.shape as CircleShape2D).duplicate() as CircleShape2D
						dup_hit_v2.radius = 16.0 if v2_large == "hulking" else 15.0
						hit_cs_v2.shape = dup_hit_v2
			var vh: float = pkr.get_visual_height() * sc
			var bar_lift: float = _v2_large_body_bar_lift(pkr, sc)
			if hp_bar_bg != null:
				hp_bar_bg.offset_top = -(vh + 10.0 + bar_lift)
				hp_bar_bg.offset_bottom = -(vh + 6.0 + bar_lift)
			if _poise_bar_bg != null and hp_bar_bg != null:
				_poise_bar_bg.offset_left = hp_bar_bg.offset_left
				_poise_bar_bg.offset_right = hp_bar_bg.offset_right
				_poise_bar_bg.offset_top = hp_bar_bg.offset_bottom + 1.0
				_poise_bar_bg.offset_bottom = hp_bar_bg.offset_bottom + 3.0
			var shadow: Node2D = get_node_or_null(^"Shadow") as Node2D
			if shadow != null:
				var build_id: String = pkr.get_build_id()
				if pkr.use_v2_visual:
					match build_id:
						"hulking":
							shadow.scale = Vector2(1.48, 1.24) * sc
						"heavy":
							shadow.scale = Vector2(1.36, 1.18) * sc
						"stout":
							shadow.scale = Vector2(1.26, 1.16) * sc
						"petite":
							shadow.scale = Vector2(0.84, 0.90) * sc
						_:
							shadow.scale = Vector2(sc, sc)
				else:
					match build_id:
						"hulking":
							shadow.scale = Vector2(1.58, 1.26) * sc
						"heavy":
							shadow.scale = Vector2(1.48, 1.22) * sc
						"stout":
							shadow.scale = Vector2(1.26, 1.16) * sc
						"petite":
							shadow.scale = Vector2(0.84, 0.90) * sc
						_:
							shadow.scale = Vector2(sc, sc)
			return
	if _legacy_rig_scene == null:
		_legacy_rig_scene = ResourceLoader.load(PLAYER_RIG_SCENE_PATH) as PackedScene
		if _legacy_rig_scene == null:
			return
	var inst: Node2D = _legacy_rig_scene.instantiate() as Node2D
	if inst == null:
		return
	inst.set(&"controlled", false)
	inst.set(&"skin", skin_name)
	inst.set(&"weapon", weapon_name)
	inst.scale = Vector2(sc, sc)
	if inst is CharacterBody2D:
		(inst as CharacterBody2D).collision_layer = 0
		(inst as CharacterBody2D).collision_mask = 0
	var cam: Camera2D = inst.get_node_or_null(^"Camera2D") as Camera2D
	if cam != null:
		cam.enabled = false
	add_child(inst)
	_rig = inst
	var rig_vh: float = 38.0 * sc
	if hp_bar_bg != null:
		hp_bar_bg.offset_top = -(rig_vh + 8.0)
		hp_bar_bg.offset_bottom = -(rig_vh + 4.0)


func _build_sprite_frames(tex: Texture2D, fsize: Vector2i) -> SpriteFrames:
	var sf: SpriteFrames = SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var specs: Array[Array] = [
		[&"idle", 0, 5.0, true, 4],
		[&"move", 1, 7.0, true, 4],
		[&"wind", 2, 7.0, false, 4],
		[&"atk", 3, 11.0, false, 4],
		[&"hurt", 4, 10.0, false, 2],
		[&"alert", 5, 8.0, false, 4],
	]
	if data != null and data.id == &"ember_slime":
		specs = [
			[&"idle", 0, 6.0, true, 4],
			[&"move", 1, 9.0, true, 4],
			[&"alert", 2, 8.0, false, 2],
			[&"hurt", 3, 12.0, false, 2],
			[&"wind", 4, 9.0, true, 4],
			[&"tackle", 5, 14.0, false, 6],
			[&"shoot", 6, 12.0, false, 5],
			[&"burst", 7, 12.0, false, 6],
			[&"dead", 8, 10.0, false, 5],
		]
	elif data != null and data.id == &"golem":
		specs = [
			[&"idle", 0, 5.5, true, 4],
			[&"move", 1, 8.8, true, 6],
			[&"alert", 2, 7.0, false, 2],
			[&"hurt", 3, 10.0, false, 2],
			[&"wind", 4, 8.0, false, 4],
			[&"atk", 5, 12.0, false, 6],
			[&"punch", 5, 12.0, false, 6],
			[&"slam", 6, 11.0, false, 6],
			[&"throw", 7, 10.5, false, 5],
			[&"dead", 8, 9.5, false, 6],
			[&"dormant", 13, 1.0, false, 1],
			[&"awaken", 13, 6.2, false, 6],
		]
	for spec: Array in specs:
		var anim_name: StringName = spec[0]
		var row: int = spec[1]
		var fps: float = spec[2]
		var loop: bool = spec[3]
		var frames_count: int = spec[4]
		var direction_count: int = 5 if data != null and data.directional_sheet else 1
		for direction: int in direction_count:
			var direction_name: StringName = StringName("%s_%d" % [anim_name, direction]) if direction_count == 5 else anim_name
			sf.add_animation(direction_name)
			sf.set_animation_speed(direction_name, fps)
			sf.set_animation_loop(direction_name, loop)
			for col: int in frames_count:
				var at: AtlasTexture = AtlasTexture.new()
				at.atlas = tex
				at.region = Rect2(col * fsize.x, (row + direction * 6) * fsize.y, fsize.x, fsize.y)
				sf.add_frame(direction_name, at)
	return sf


func _directional_index() -> int:
	var ax: float = absf(facing.x)
	var ay: float = absf(facing.y)
	if ay > ax * 2.414:
		return 0 if facing.y >= 0.0 else 4
	if ax > ay * 2.414:
		return 2
	return 1 if facing.y >= 0.0 else 3


func _directional_name(base_name: StringName) -> StringName:
	return StringName("%s_%d" % [base_name, _directional_index()])


func _rig_windup_peak_frame(act_name: String) -> int:
	match act_name:
		"jab":
			return 3
		"cross":
			return 4
		"uppercut", "chop":
			return 5
		"bow_shoot", "staff_cast":
			return 7
		_:
			return 3


func has_v2_idle_personality() -> bool:
	return _pixel_rig != null and is_instance_valid(_pixel_rig) and _pixel_rig.use_v2_visual


func is_playing_v2_idle_clip() -> bool:
	return not _v2_idle_clip.is_empty()


func _sample_v2_idle_interval() -> float:
	var raw_interval: Variant = _v2_idle_profile.get("interval", null)
	if raw_interval is Array:
		var arr: Array = raw_interval as Array
		if arr.size() >= 2:
			var lo: float = maxf(0.5, float(arr[0]))
			var hi: float = maxf(lo, float(arr[1]))
			return _v2_idle_rng.randf_range(lo, hi)
	elif raw_interval is Vector2:
		var vec: Vector2 = raw_interval as Vector2
		var lo_v: float = maxf(0.5, vec.x)
		var hi_v: float = maxf(lo_v, vec.y)
		return _v2_idle_rng.randf_range(lo_v, hi_v)
	elif raw_interval is float or raw_interval is int:
		var base_t: float = maxf(0.8, float(raw_interval))
		return _v2_idle_rng.randf_range(base_t * 0.75, base_t * 1.25)
	if _v2_idle_profile.has("interval_min") or _v2_idle_profile.has("interval_max"):
		var lo_k: float = maxf(0.5, float(_v2_idle_profile.get("interval_min", 2.8)))
		var hi_k: float = maxf(lo_k, float(_v2_idle_profile.get("interval_max", 6.0)))
		return _v2_idle_rng.randf_range(lo_k, hi_k)
	return _v2_idle_rng.randf_range(2.8, 6.0)


func cancel_v2_idle_personality() -> void:
	if not _v2_idle_clip.is_empty():
		_v2_idle_clip = ""
		if _pixel_rig != null and is_instance_valid(_pixel_rig) and _pixel_rig.use_v2_visual:
			_pixel_rig.v2_work_tool = ""
	_v2_idle_is_loop = false
	_v2_idle_timer = 0.0
	if _v2_idle_initialized:
		_v2_idle_next_timer = _sample_v2_idle_interval()
	else:
		_v2_idle_next_timer = 0.0


func tick_v2_idle_personality(delta: float) -> void:
	if _pixel_rig == null or not is_instance_valid(_pixel_rig) or not _pixel_rig.use_v2_visual:
		return
	var is_dead: bool = hp <= 0 or (state_machine != null and state_machine.is_in(&"Dead"))
	var is_staggered: bool = is_stagger_broken() or (state_machine != null and state_machine.is_in(&"Hurt"))
	if is_dead or is_staggered or is_kneeling():
		return
	if not _v2_idle_initialized:
		_v2_idle_initialized = true
		var eid: StringName = data.id if data != null else &""
		_v2_idle_profile = NpcIdleDb.profile_for_enemy(eid, _pixel_rig.skin)
		_v2_idle_next_timer = _v2_idle_rng.randf_range(1.8, 5.2)
	if _v2_idle_profile.is_empty():
		return
	if not _v2_idle_clip.is_empty():
		_v2_idle_timer -= delta
		var one_shot_done: bool = (
			not _v2_idle_is_loop
			and _pixel_rig.has_method(&"is_v2_action_finished")
			and bool(_pixel_rig.call(&"is_v2_action_finished"))
		)
		if _v2_idle_timer <= 0.0 or one_shot_done:
			_v2_idle_clip = ""
			_v2_idle_is_loop = false
			_v2_idle_timer = 0.0
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig.play("idle")
			_v2_idle_next_timer = _sample_v2_idle_interval()
		return
	_v2_idle_next_timer -= delta
	if _v2_idle_next_timer > 0.0:
		return
	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
	var pick: Dictionary = NpcIdleDb.pick_next_idle_clip(_v2_idle_profile, _v2_idle_rng, hour, _v2_idle_last_clip)
	var next_clip: String = str(pick.get("clip", ""))
	if next_clip.is_empty() or next_clip == "idle" or not _pixel_rig.has_action(next_clip):
		_v2_idle_next_timer = _sample_v2_idle_interval()
		return
	_v2_idle_clip = next_clip
	_v2_idle_last_clip = next_clip
	_v2_idle_is_loop = bool(pick.get("is_loop", false))
	_v2_idle_timer = maxf(0.4, float(pick.get("duration", 2.2)))
	_pixel_rig.v2_work_tool = str(pick.get("work_tool", ""))
	_pixel_rig.playback_speed = 1.0
	_pixel_rig.play(_v2_idle_clip)


func play_anim(anim_name: StringName, force_restart: bool = false) -> void:
	if anim_name != &"idle":
		cancel_v2_idle_personality()
	if anim_name not in [&"hurt", &"move", &"idle"]:
		stop_hit_pose()
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		_pixel_rig.face_vec(facing)
		var has_v2_wpn: bool = _pixel_rig.use_v2_visual and _pixel_rig.get_v2_visual() != null and _pixel_rig.get_v2_visual().weapon_style != "none"
		var has_melee_wpn: bool = data != null and data.ai_type != "ranged" and (not data.rig_weapon.is_empty() or has_v2_wpn)
		match anim_name:
			&"wind":
				_pixel_rig.playback_speed = 1.10 if phase2 else 1.0
				if data != null and data.ai_type == "ranged" and not strike.has("rig"):
					var prefer_staff: bool = data.rig_weapon.contains("staff") or _pixel_rig.weapon_id.contains("staff")
					if prefer_staff and _pixel_rig.has_action("staff_cast"):
						_rig_windup_act = "staff_cast"
						_rig_windup_peak = 7
						_pixel_rig.play_until("staff_cast", 7)
					elif _pixel_rig.has_action("bow_shoot"):
						_rig_windup_act = "bow_shoot"
						_rig_windup_peak = 7
						_pixel_rig.play_until("bow_shoot", 7)
					elif _pixel_rig.has_action("staff_cast"):
						_rig_windup_act = "staff_cast"
						_rig_windup_peak = 7
						_pixel_rig.play_until("staff_cast", 7)
					else:
						_rig_windup_act = "cross"
						_rig_windup_peak = 4
						_pixel_rig.play_until("cross", 4)
				else:
					var combo_arr: Array[String] = PIXEL_KIT_WEAPON_COMBO if has_melee_wpn else PIXEL_KIT_COMBO
					var next_act: String = combo_arr[_rig_combo_step % combo_arr.size()]
					if strike.has("rig") and _pixel_rig.has_action(strike["rig"]):
						next_act = strike["rig"]
					var wind_f: int = strike.get("peak", _rig_windup_peak_frame(next_act))
					_rig_windup_act = next_act
					_rig_windup_peak = wind_f
					_pixel_rig.play_until(next_act, wind_f)
			&"atk":
				var prev_wind_act: String = _rig_windup_act
				var prev_wind_peak: int = _rig_windup_peak
				_rig_windup_act = ""
				_rig_windup_peak = -1
				if data != null and data.ai_type == "ranged" and not strike.has("rig"):
					_pixel_rig.playback_speed = 1.15 if phase2 else 1.0
					var prefer_staff_atk: bool = data.rig_weapon.contains("staff") or _pixel_rig.weapon_id.contains("staff")
					if prefer_staff_atk and _pixel_rig.has_action("staff_cast"):
						_pixel_rig.play_from_frame("staff_cast", 8)
					elif _pixel_rig.has_action("bow_shoot"):
						_pixel_rig.play_from_frame("bow_shoot", 8)
					elif _pixel_rig.has_action("staff_cast"):
						_pixel_rig.play_from_frame("staff_cast", 8)
					else:
						_pixel_rig.restart("cross")
				else:
					var combo_arr: Array[String] = PIXEL_KIT_WEAPON_COMBO if has_melee_wpn else PIXEL_KIT_COMBO
					var step_idx: int = _rig_combo_step % combo_arr.size()
					var atk_act: String = combo_arr[step_idx]
					if strike.has("rig") and _pixel_rig.has_action(strike["rig"]):
						atk_act = strike["rig"]
					else:
						_rig_combo_step = (_rig_combo_step + 1) % combo_arr.size()
					_pixel_rig.playback_speed = 1.15 if phase2 else 1.0
					if prev_wind_act == atk_act and prev_wind_peak >= 0:
						# Lanjutkan mulus tepat dari puncak ancang-ancang tanpa balik ke frame 0!
						_pixel_rig.play_from_frame(atk_act, prev_wind_peak + 1)
					else:
						_pixel_rig.restart(atk_act)
					var is_non_swing_clip: bool = atk_act in ["angry_stomp", "cast"]
					if has_melee_wpn and not is_non_swing_clip and get_parent() != null and DisplayServer.get_name() != "headless":
						var accent_type: String = _enemy_weapon_accent_type()
						var accent_id: StringName = &"crystal_sword" if (data != null and data.id == &"samurai") else (&"steel_sword" if accent_type == "greatsword" else &"iron_sword")
						SlashVfx.spawn_weapon_accent(get_parent(), global_position + Vector2(0.0, -12.0 + _v2_large_body_vfx_offset_y()), facing, step_idx + 1, accent_type, accent_id)
			&"hurt":
				_rig_windup_act = ""
				_rig_windup_peak = -1
				_pixel_rig.playback_speed = 1.0
				var hurt_act: String = "hurt" if _pixel_rig.has_action("hurt") else "idle"
				if not force_restart and _pixel_rig.current_action == hurt_act:
					_pixel_rig.play(hurt_act)
				else:
					_pixel_rig.restart(hurt_act)
			&"move":
				_rig_windup_act = ""
				_rig_windup_peak = -1
				var freeze_mult: float = 0.65 if has_status(&"freeze") else 1.0
				_pixel_rig.playback_speed = (1.15 if phase2 else 1.0) * freeze_mult
				_pixel_rig.play("run" if phase2 else "walk")
			&"run":
				_rig_windup_act = ""
				_rig_windup_peak = -1
				var freeze_mult_r: float = 0.65 if has_status(&"freeze") else 1.0
				_pixel_rig.playback_speed = 1.0 * freeze_mult_r
				_pixel_rig.play("run" if _pixel_rig.has_action("run") else "walk")
			&"idle":
				_rig_windup_act = ""
				_rig_windup_peak = -1
				_pixel_rig.playback_speed = 1.0
				var in_idle_state: bool = state_machine == null or state_machine.is_in(&"Idle")
				if _pixel_rig.use_v2_visual and not _v2_idle_clip.is_empty() and in_idle_state:
					return
				if not _v2_idle_clip.is_empty() and not in_idle_state:
					cancel_v2_idle_personality()
				_pixel_rig.play("idle")
			_:
				_rig_windup_act = ""
				_rig_windup_peak = -1
				_pixel_rig.playback_speed = 1.0
				_pixel_rig.play("idle")
		return
	if _rig != null and is_instance_valid(_rig):
		if data != null and data.ai_type == "ranged":
			var ranged_side_dir: Vector2 = Vector2(1.0 if facing.x >= 0.0 else -1.0, 0.0)
			if _rig.has_method(&"face"):
				_rig.call(&"face", ranged_side_dir)
			if anim_name == &"wind" and _rig.has_method(&"play_ranged_windup"):
				_rig.call(&"play_ranged_windup")
				return
			if anim_name == &"atk" and _rig.has_method(&"play_ranged_attack"):
				_rig.call(&"play_ranged_attack")
				return
		if anim_name == &"atk":
			# Selalu hadapkan mob ke samping (kiri/kanan) saat menyerang agar memakai animasi side yang paling tegas
			var side_dir: Vector2 = Vector2(1.0 if facing.x >= 0.0 else -1.0, 0.0)
			if _rig.has_method(&"face"):
				_rig.call(&"face", side_dir)
			var is_wpn: bool = data != null and not data.rig_weapon.is_empty()
			var is_heavy: bool = _rig_combo_step == 2
			var pose: String = "slash" if is_wpn else "punch"
			if _rig_combo_step == 1:
				pose += "2"
			elif is_heavy:
				pose += "3"
			_rig_combo_step = (_rig_combo_step + 1) % 3
			if _rig.has_method(&"play_pose"):
				_rig.call(&"play_pose", pose)
			if not is_wpn and _rig.has_method(&"_spawn_punch_fx"):
				_rig.call(&"_spawn_punch_fx", is_heavy)
			return
		var target_pose: String = "idle"
		match anim_name:
			&"move":
				target_pose = "walk"
			&"hurt":
				target_pose = "hurt"
			&"wind":
				if data != null and not data.rig_weapon.is_empty() and _rig.has_method(&"hold_weapon_windup"):
					var w_side: Vector2 = Vector2(1.0 if facing.x >= 0.0 else -1.0, 0.0)
					if _rig.has_method(&"face"):
						_rig.call(&"face", w_side)
					_rig.call(&"hold_weapon_windup")
					return
				target_pose = "boxing_idle" if (data != null and data.rig_weapon.is_empty()) else "idle"
			&"idle", &"alert":
				target_pose = "boxing_idle" if (data != null and data.rig_weapon.is_empty()) else "idle"
		if _rig.has_method(&"play_pose"):
			_rig.call(&"play_pose", target_pose)
		return
	var resolved_anim: StringName = anim_name
	if data != null and data.id == &"ember_slime" and anim_name == &"atk":
		resolved_anim = _ember_pattern
	elif data != null and data.id == &"golem":
		if anim_name == &"atk":
			resolved_anim = _golem_pattern
		elif anim_name == &"idle":
			if _golem_waking_t > 0.0:
				return
			if _golem_asleep:
				resolved_anim = &"dormant"
	if data != null and data.directional_sheet:
		var sprite_direction: int = _directional_index()
		resolved_anim = StringName("%s_%d" % [resolved_anim, sprite_direction])
		sprite.flip_h = facing.x > 0.0 and sprite_direction > 0 and sprite_direction < 4
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(resolved_anim):
		if sprite.animation != resolved_anim or not sprite.is_playing():
			sprite.play(resolved_anim)


func face_toward(dir: Vector2) -> void:
	if dir.length_squared() < 0.01:
		return
	facing = dir.normalized()
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		_pixel_rig.face_vec(facing)
	elif _rig != null and is_instance_valid(_rig) and _rig.has_method(&"face"):
		_rig.call(&"face", facing)
	elif data != null and data.directional_sheet:
		var sprite_direction: int = _directional_index()
		sprite.flip_h = facing.x > 0.0 and sprite_direction > 0 and sprite_direction < 4
		var current_anim: String = String(sprite.animation)
		var suffix_at: int = current_anim.rfind("_")
		if suffix_at > 0 and sprite.sprite_frames != null:
			var next_anim: StringName = _directional_name(StringName(current_anim.substr(0, suffix_at)))
			if sprite.sprite_frames.has_animation(next_anim) and sprite.animation != next_anim:
				sprite.play(next_anim)
	elif absf(facing.x) > 0.05:
		sprite.flip_h = facing.x < 0.0


func find_player() -> Node2D:
	return get_tree().get_first_node_in_group(&"player") as Node2D


func effective_speed() -> float:
	if data == null:
		return 40.0
	var st_mult: float = StatusEffects.speed_multiplier_for(active_statuses)
	return data.move_speed * (1.25 if phase2 else 1.0) * st_mult


func effective_attack() -> int:
	if data == null:
		return 10
	return roundi(float(data.attack) * (1.25 if phase2 else 1.0))


func base_tint() -> Color:
	var c: Color = Color.WHITE
	if data != null:
		c = data.sprite_tint * Color(1.18, 0.78, 0.78) if phase2 else data.sprite_tint
	if not active_statuses.is_empty():
		c = c * StatusEffects.dominant_tint(active_statuses)
	if pack_brain != null:
		c = c * pack_brain.tint(self)
	return c


func apply_status(status_id: StringName, duration: float = -1.0) -> bool:
	if state_machine != null and state_machine.is_in(&"Dead"):
		return false
	if not StatusEffects.is_valid_status(status_id):
		return false
	var dur: float = duration if duration > 0.0 else StatusEffects.default_duration(status_id)
	if data != null and data.is_boss:
		dur *= 0.75
	var was_active: bool = float(active_statuses.get(status_id, 0.0)) > 0.0
	active_statuses[status_id] = maxf(float(active_statuses.get(status_id, 0.0)), dur)
	if not was_active:
		_status_tick_accum[status_id] = 0.0
		var sp: Dictionary = StatusEffects.get_spec(status_id)
		if get_parent() != null:
			var stack_off: float = float(maxi(0, active_statuses.size() - 1)) * 9.0
			var label_y: float = (hp_bar_bg.offset_top - 16.0 - stack_off) if hp_bar_bg != null else (-26.0 - stack_off)
			DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, label_y), String(sp["short_label"]), sp["color"] as Color)
	_apply_visual_tint(base_tint())
	_sync_status_vfx()
	return true


func _sync_status_vfx() -> void:
	var is_staggered: bool = stagger_broken_timer > 0.0
	if (active_statuses.is_empty() and not is_staggered) or hp <= 0 or (state_machine != null and state_machine.is_in(&"Dead")):
		if _status_vfx != null and is_instance_valid(_status_vfx):
			_status_vfx.clear_all()
		return
	if _status_vfx == null or not is_instance_valid(_status_vfx):
		_status_vfx = EnemyStatusVfx.new()
		add_child(_status_vfx)
	var body_h: float = 24.0
	var badge_y: float = -36.0
	var sc: float = data.sprite_scale if data != null else 1.0
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		body_h = get_body_visual_height()
	elif _rig != null and is_instance_valid(_rig):
		body_h = 38.0 * sc
	elif data != null and data.id == &"golem":
		body_h = 104.0 * sc
	elif data != null:
		body_h = float(data.frame_size.y) * sc
	if hp_bar_bg != null:
		badge_y = minf(hp_bar_bg.offset_top - 9.0, -(body_h + 11.0))
	else:
		badge_y = -(body_h + 15.0)
	_status_vfx.sync_statuses(active_statuses, badge_y, body_h, is_staggered)


func has_status(status_id: StringName) -> bool:
	return float(active_statuses.get(status_id, 0.0)) > 0.0


func tick_statuses(delta: float) -> Array[Dictionary]:
	var ticks: Array[Dictionary] = []
	if active_statuses.is_empty() or delta <= 0.0 or hp <= 0:
		return ticks
	var expired: Array[StringName] = []
	var visual_dirty: bool = false
	for k: Variant in active_statuses.keys():
		var sid: StringName = k as StringName
		var rem: float = float(active_statuses[sid]) - delta
		var sp: Dictionary = StatusEffects.get_spec(sid)
		var interval: float = float(sp.get("tick_interval", 0.0))
		var tdmg: int = int(sp.get("enemy_tick_dmg", 0))
		if interval > 0.0 and tdmg > 0:
			var acc: float = float(_status_tick_accum.get(sid, 0.0)) + delta
			while acc >= interval and hp > 0:
				acc -= interval
				hp = maxi(0, hp - tdmg)
				_update_hp_bar()
				if data != null and data.is_boss:
					_check_boss_phase2()
					notify_boss_hp(hp > 0)
				if get_parent() != null:
					DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -8.0), str(tdmg), sp["color"] as Color)
				ticks.append({"id": sid, "damage": tdmg})
				if hp <= 0 and state_machine != null and not state_machine.is_in(&"Dead"):
					poise = 0.0
					stagger_broken_timer = 0.0
					_poise_regen_delay = 0.0
					_update_poise_bar()
					active_statuses.clear()
					_status_tick_accum.clear()
					_sync_status_vfx()
					if _pixel_rig != null and is_instance_valid(_pixel_rig):
						_pixel_rig.modulate = Color.WHITE
					state_machine.transition_to(&"Dead")
					return ticks
			_status_tick_accum[sid] = acc
		if rem <= 0.0:
			expired.append(sid)
			visual_dirty = true
		else:
			active_statuses[sid] = rem
	for ex: StringName in expired:
		active_statuses.erase(ex)
		_status_tick_accum.erase(ex)
	if visual_dirty:
		_apply_visual_tint(base_tint())
		_sync_status_vfx()
	return ticks


func set_attack_hitbox(enabled: bool) -> void:
	if data == null:
		return
	hitbox.damage = effective_attack()
	hitbox.knockback = 175.0 if data.id == &"golem" else 135.0
	if not strike.is_empty():
		hitbox.damage = maxi(1, roundi(float(hitbox.damage) * float(strike.get("power", 1.0))))
		hitbox.knockback = strike.get("push", hitbox.knockback)
	var atk_st: Dictionary = StatusEffects.enemy_attack_status(data.id)
	hitbox.status_effect = atk_st.get("id", &"") as StringName if not atk_st.is_empty() else &""
	hitbox.status_duration = float(atk_st.get("duration", 0.0)) if not atk_st.is_empty() else 0.0
	if data.id == &"golem":
		hitbox.position = Vector2(0.0, -22.0) + facing * 38.0
	else:
		var v2_large: String = _v2_large_body_type()
		var reach_bonus: float = 5.0 if v2_large == "hulking" else (3.0 if v2_large == "heavy" else 0.0)
		var hit_y: float = -12.0 if v2_large == "hulking" else (-10.0 if v2_large == "heavy" else -8.0)
		hitbox.position = Vector2(0.0, hit_y) + facing * (14.0 + reach_bonus)
	hitbox.set_active(enabled)


func _projectile_spawn_y(p_kind: StringName) -> float:
	var spawn_y: float = -44.0 if p_kind == &"golem_rock" else -12.0
	if _pixel_rig != null:
		if data != null and data.id == &"witch":
			spawn_y = -20.0
		elif p_kind == &"arrow":
			spawn_y = -16.0
	return spawn_y


func aim_projectile_dir(base_dir: Vector2, p_kind: StringName) -> Vector2:
	var dir_n: Vector2 = base_dir.normalized() if base_dir.length_squared() > 0.01 else Vector2.RIGHT
	var pl: Node2D = find_player()
	if pl == null or not is_instance_valid(pl):
		return dir_n
	var spawn_pos: Vector2 = global_position + Vector2(0.0, _projectile_spawn_y(p_kind))
	var to_pl_raw: Vector2 = pl.global_position - global_position
	var target_pos: Vector2 = pl.global_position + Vector2(0.0, -10.0)
	if to_pl_raw.length_squared() > 1.0 and to_pl_raw.normalized().dot(dir_n) < 0.75:
		target_pos = global_position + dir_n * maxf(to_pl_raw.length(), 32.0) + Vector2(0.0, -10.0)
	var aimed: Vector2 = target_pos - spawn_pos
	return aimed.normalized() if aimed.length_squared() > 1.0 else dir_n


func fire_ranged_projectile() -> void:
	if data == null or get_parent() == null:
		return
	if not strike.is_empty() and pack_brain != null and pack_brain.release(self):
		return
	var base_dir: Vector2 = facing.normalized()
	if base_dir.length_squared() < 0.01:
		base_dir = Vector2.RIGHT
	if data.id == &"ember_slime":
		if _ember_pattern == &"burst":
			_spawn_ember_effect(3, 2, 9.0)
			trigger_aoe_burst(62.0, effective_attack(), Color(1.0, 0.42, 0.10, 0.90))
			for burst_index: int in 8:
				var burst_dir: Vector2 = Vector2.RIGHT.rotated(TAU * float(burst_index) / 8.0)
				_spawn_single_projectile(
					burst_dir, 92.0, roundi(float(effective_attack()) * 0.55),
					&"ember_orb", data.projectile_color, 0.72
				)
		else:
			_spawn_single_projectile(base_dir, 138.0, effective_attack(), &"ember_orb", data.projectile_color, 1.55)
		return
	if data.id == &"golem":
		if _golem_pattern == &"slam":
			SlashVfx.spawn_ground_fissure(get_parent(), position + Vector2(0.0, -2.0), 74.0, Vector2.ZERO, false, false)
			_spawn_golem_effect(12, 0, 4, 11.0, Vector2(0.0, 2.0))
			_spawn_golem_effect(11, 0, 4, 11.0, Vector2(0.0, 0.0))
			trigger_aoe_burst(82.0, effective_attack(), Color(0.87, 0.75, 0.64, 0.88))
			if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
				AudioService.ref.play_sfx_id(&"crit", &"SFX", -3.0, 0.68)
		else:
			_spawn_golem_effect(10, 0, 3, 11.0, Vector2(base_dir.x * 26.0, 0.0))
			_spawn_single_projectile(base_dir, 148.0, effective_attack(), &"golem_rock", data.projectile_color, 1.75)
		return
	if data.is_boss and data.id == &"witch":
		var witch_dir: Vector2 = aim_projectile_dir(base_dir, data.projectile_kind)
		var angles_w: PackedFloat32Array = PackedFloat32Array([-18.0, 0.0, 18.0]) if not phase2 else PackedFloat32Array([-32.0, -16.0, 0.0, 16.0, 32.0])
		for deg: float in angles_w:
			_spawn_single_projectile(
				witch_dir.rotated(deg_to_rad(deg)),
				122.0 if phase2 else 112.0,
				effective_attack(),
				data.projectile_kind,
				data.projectile_color,
				1.75
			)
		return
	if data.is_boss and data.id == &"kryos":
		var k_kind: StringName = &"ice_shard" if data.projectile_kind == &"orb" else data.projectile_kind
		var kryos_dir: Vector2 = aim_projectile_dir(base_dir, k_kind)
		var angles_k: PackedFloat32Array = PackedFloat32Array([-16.0, 0.0, 16.0]) if not phase2 else PackedFloat32Array([-28.0, -14.0, 0.0, 14.0, 28.0])
		for deg_k: float in angles_k:
			_spawn_single_projectile(
				kryos_dir.rotated(deg_to_rad(deg_k)),
				156.0 if phase2 else 142.0,
				effective_attack(),
				k_kind,
				data.projectile_color,
				1.80
			)
		if phase2:
			trigger_aoe_burst(58.0, roundi(float(effective_attack()) * 0.85), Color(0.62, 0.92, 1.0, 0.85))
		return
	var aimed_dir: Vector2 = aim_projectile_dir(base_dir, data.projectile_kind)
	_spawn_single_projectile(
		aimed_dir,
		115.0,
		effective_attack(),
		data.projectile_kind,
		data.projectile_color,
		1.65
	)


func _spawn_single_projectile(
	dir: Vector2,
	spd: float,
	dmg: int,
	p_kind: StringName,
	p_col: Color,
	life: float = 1.65
) -> Projectile:
	if get_parent() == null:
		return null
	var proj: Projectile = PROJECTILE_SCENE.instantiate() as Projectile
	proj.source = self
	proj.direction = dir.normalized()
	proj.speed = spd
	proj.lifetime = life
	proj.damage = dmg
	proj.knockback = 145.0 if p_kind == &"golem_rock" else 85.0
	proj.orb_color = p_col
	proj.kind = p_kind
	var p_st: Dictionary = StatusEffects.enemy_attack_status(data.id if data != null else &"", p_kind)
	if not p_st.is_empty():
		proj.status_effect = p_st["id"] as StringName
		proj.status_duration = float(p_st["duration"])
	proj.collision_layer = 32
	proj.collision_mask = 3
	var spawn_y: float = _projectile_spawn_y(p_kind)
	var forward_off: float = 30.0 if p_kind == &"golem_rock" else 10.0
	proj.position = position + Vector2(0.0, spawn_y) + proj.direction * forward_off
	get_parent().add_child(proj)
	return proj


func spawn_boss_telegraph(duration: float) -> void:
	clear_active_telegraph()
	if data == null or not data.is_boss or get_parent() == null:
		return
	var dir: Vector2 = facing.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.RIGHT

	if data.id == &"golemk":
		_active_telegraph = SlashVfx.spawn_boss_telegraph(get_parent(), position, &"circle", dir, duration, {
			"radius": 66.0 if phase2 else 52.0,
			"fill_col": Color(0.95, 0.28, 0.16, 0.45),
			"border_col": Color(1.0, 0.46, 0.20, 0.95),
			"flash_col": Color(1.0, 0.96, 0.72, 1.0),
		})
	elif data.id == &"witch" or data.id == &"kryos":
		var is_ice: bool = data.id == &"kryos"
		var cone_deg: float = (30.0 if phase2 else 20.0) if is_ice else (32.0 if phase2 else 20.0)
		var cone_reach: float = 135.0 if (not is_ice and phase2) else 115.0
		_active_telegraph = SlashVfx.spawn_boss_telegraph(get_parent(), position, &"cone", dir, duration, {
			"half_rad": deg_to_rad(cone_deg),
			"reach": cone_reach,
			"inner_ring_rad": 58.0 if (is_ice and phase2) else 0.0,
			"fill_col": Color(0.16, 0.58, 0.96, 0.48) if is_ice else Color(0.80, 0.28, 0.96, 0.45),
			"border_col": Color(0.32, 0.80, 1.0, 0.96) if is_ice else Color(0.96, 0.56, 1.0, 0.95),
			"flash_col": Color(0.92, 0.98, 1.0, 1.0) if is_ice else Color(1.0, 0.94, 0.82, 1.0),
		})
	else:
		# Koridor terjang lurus piksel dengan panah >>> untuk bos melee (samurai, slaver_captain, golemk, squeen)
		var dash_len: float = maxf(48.0, data.lunge_speed * data.attack_sec + 18.0)
		var line_params: Dictionary = {
			"dash_len": dash_len,
			"half_width": 14.0,
			"fill_col": Color(0.95, 0.24, 0.18, 0.44),
			"border_col": Color(1.0, 0.40, 0.22, 0.95),
			"flash_col": Color(1.0, 0.95, 0.72, 1.0),
		}
		if data.id == &"samurai" and phase2:
			line_params["fan_half_rad"] = deg_to_rad(14.0)
			line_params["fan_reach"] = 130.0
			line_params["fan_col"] = Color(0.56, 0.94, 1.0, 0.90)
		_active_telegraph = SlashVfx.spawn_boss_telegraph(get_parent(), position, &"line", dir, duration, line_params)


func trigger_melee_boss_special(at_start: bool) -> void:
	if data == null or get_parent() == null:
		return
	if data.id == &"ember_slime" and _ember_pattern == &"tackle":
		if not at_start:
			_spawn_ember_effect(0, 3, 12.0)
		return
	if data.id == &"shroom":
		var sh_d: Vector2 = facing.normalized() if facing.length_squared() > 0.01 else Vector2.RIGHT
		if at_start:
			SlashVfx.spawn_water_shroom_vfx(get_parent(), position, &"dash", sh_d)
		else:
			SlashVfx.spawn_water_shroom_vfx(get_parent(), position, &"impact", sh_d)
		return
	if data.id == &"golem" and _golem_pattern == &"punch":
		return
	if not data.is_boss:
		return
	var dir: Vector2 = facing.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.RIGHT
	if at_start:
		SlashVfx.spawn_boss_dash_dust(get_parent(), position, dir, false)
	elif data.id != &"golemk":
		SlashVfx.spawn_boss_dash_dust(get_parent(), position, dir, true)
	if at_start and data.id == &"samurai":
		var blade_angles: PackedFloat32Array = PackedFloat32Array([0.0]) if not phase2 else PackedFloat32Array([-14.0, 0.0, 14.0])
		for deg_s: float in blade_angles:
			_spawn_single_projectile(
				dir.rotated(deg_to_rad(deg_s)),
				165.0 if phase2 else 150.0,
				roundi(float(effective_attack()) * 0.85),
				&"wind_blade",
				Color(0.76, 0.98, 1.0, 0.95),
				1.15
			)
	elif not at_start and data.id == &"golemk":
		var quake_rad: float = 66.0 if phase2 else 52.0
		SlashVfx.spawn_ground_fissure(get_parent(), position + Vector2(0.0, 4.0), quake_rad * 0.92, Vector2.ZERO, false, false)
		trigger_aoe_burst(quake_rad, effective_attack(), Color(0.86, 0.72, 0.48, 0.88))
		if phase2:
			for i_r: int in 4:
				var r_dir: Vector2 = Vector2.RIGHT.rotated(TAU * float(i_r) / 4.0 + PI * 0.25)
				_spawn_single_projectile(
					r_dir,
					118.0,
					roundi(float(effective_attack()) * 0.80),
					&"rock",
					Color(0.62, 0.52, 0.40, 1.0),
					1.35
				)


func trigger_aoe_burst(radius: float, dmg: int, fx_color: Color) -> void:
	var parent: Node = get_parent()
	if parent == null:
		return
	# T-27: Cincin kejut piksel ganda + asap pendaratan & kerikil memantul (0 Line2D!)
	SlashVfx.spawn_boss_slam_vfx(parent, position, radius, fx_color)

	var pl: Player = find_player() as Player
	if pl != null and is_instance_valid(pl):
		var dist: float = pl.global_position.distance_to(global_position)
		if dist <= radius and pl.hurtbox != null and pl.hurtbox.monitoring:
			var aoe_hb: Hitbox = Hitbox.new()
			aoe_hb.source = self
			aoe_hb.damage = maxi(1, dmg)
			aoe_hb.knockback = 155.0
			aoe_hb.global_position = global_position
			pl.hurtbox.hurt.emit(aoe_hb)
			aoe_hb.free()
		pl.shake_camera(2.2, 0.14)


func _spawn_ember_effect(first_column: int, frame_count: int, fps: float) -> void:
	if data == null or data.sprite_sheet == null or get_parent() == null:
		return
	var frames: SpriteFrames = SpriteFrames.new()
	frames.remove_animation(&"default")
	frames.add_animation(&"effect")
	frames.set_animation_speed(&"effect", fps)
	frames.set_animation_loop(&"effect", false)
	for local_index: int in frame_count:
		var atlas_frame: AtlasTexture = AtlasTexture.new()
		atlas_frame.atlas = data.sprite_sheet
		atlas_frame.region = Rect2(
			float(first_column + local_index) * 24.0,
			10.0 * 24.0,
			24.0,
			24.0
		)
		frames.add_frame(&"effect", atlas_frame)
	var effect: AnimatedSprite2D = AnimatedSprite2D.new()
	effect.sprite_frames = frames
	effect.animation = &"effect"
	effect.offset = Vector2(0.0, -12.0)
	effect.scale = Vector2(data.sprite_scale, data.sprite_scale)
	effect.z_index = 3
	get_parent().add_child(effect)
	effect.global_position = global_position
	effect.animation_finished.connect(effect.queue_free)
	effect.play()


func _spawn_golem_effect(
	row_idx: int,
	first_column: int,
	frame_count: int,
	fps: float,
	pos_offset: Vector2 = Vector2.ZERO
) -> void:
	if data == null or data.sprite_sheet == null or get_parent() == null:
		return
	var cw: float = float(data.frame_size.x)
	var ch: float = float(data.frame_size.y)
	var frames: SpriteFrames = SpriteFrames.new()
	frames.remove_animation(&"default")
	frames.add_animation(&"effect")
	frames.set_animation_speed(&"effect", fps)
	frames.set_animation_loop(&"effect", false)
	for local_index: int in frame_count:
		var atlas_frame: AtlasTexture = AtlasTexture.new()
		atlas_frame.atlas = data.sprite_sheet
		atlas_frame.region = Rect2(
			float(first_column + local_index) * cw,
			float(row_idx) * ch,
			cw,
			ch
		)
		frames.add_frame(&"effect", atlas_frame)
	var effect: AnimatedSprite2D = AnimatedSprite2D.new()
	effect.sprite_frames = frames
	effect.animation = &"effect"
	effect.offset = Vector2.ZERO if row_idx == 12 else Vector2(0.0, -ch * 0.5 + 8.0)
	effect.scale = Vector2(data.sprite_scale, data.sprite_scale)
	effect.z_index = -1 if row_idx == 12 else 3
	get_parent().add_child(effect)
	effect.global_position = global_position + pos_offset
	effect.animation_finished.connect(effect.queue_free)
	effect.play()


func notify_boss_hp(active: bool) -> void:
	if data != null and data.is_boss and EventsBus.ref != null:
		EventsBus.ref.boss_hp_changed.emit(tr(data.name_key), hp, max_hp, active)


func _update_hp_bar() -> void:
	if hp <= 0 or hp >= max_hp or (data != null and data.is_boss):
		hp_bar_bg.visible = false
		if _hp_trail_fill != null and hp >= max_hp:
			_hp_trail_fill.size.x = 22.0
		return
	hp_bar_bg.visible = true
	var ratio: float = clampf(float(hp) / float(maxi(1, max_hp)), 0.0, 1.0)
	var target_w: float = 22.0 * ratio
	hp_bar_fill.size.x = target_w
	if _hp_trail_fill != null:
		if _hp_trail_tween != null and _hp_trail_tween.is_valid():
			_hp_trail_tween.kill()
		if _hp_trail_fill.size.x > target_w and is_inside_tree():
			_hp_trail_tween = create_tween()
			_hp_trail_tween.tween_interval(0.08)
			_hp_trail_tween.tween_property(_hp_trail_fill, "size:x", target_w, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		else:
			_hp_trail_fill.size.x = target_w


static func _script_has_method(scr: Script, method_name: StringName) -> bool:
	if scr == null:
		return false
	if scr.has_method(method_name):
		return true
	for m: Dictionary in scr.get_script_method_list():
		if StringName(m.get("name", "")) == method_name:
			return true
	return false


static func _fallback_poise_damage(hb: Hitbox, resolved_wtype: String) -> float:
	var wkey: String = resolved_wtype if not resolved_wtype.is_empty() else hb.weapon_type.strip_edges().to_lower()
	var base: float = 16.0
	match wkey:
		"hammer":
			base = 34.0
		"greatsword":
			base = 30.0
		"axe":
			base = 26.0
		"spear":
			base = 20.0
		"sword":
			base = 18.0
		"bow":
			base = 14.0
		"staff":
			base = 12.0
		_:
			base = 16.0
	if hb.is_heavy():
		base *= 1.45
	return base


static func _fallback_check_elemental_reaction(statuses: Dictionary, elem_id: StringName, incoming_status: StringName) -> Dictionary:
	if statuses.is_empty():
		return {}
	var trig: StringName = elem_id if elem_id != &"" else incoming_status
	if trig == &"":
		return {}
	var is_fire: bool = trig in [&"fire", &"burn", &"ember"] or incoming_status == &"burn"
	var is_ice: bool = trig in [&"ice", &"freeze", &"frost", &"nova"] or incoming_status == &"freeze"
	var is_poison: bool = trig in [&"poison", &"venom"] or incoming_status == &"poison"
	var is_holy: bool = trig in [&"holy", &"lumina", &"light"]
	var is_wind: bool = trig in [&"wind", &"gale"]
	if is_fire and float(statuses.get(&"freeze", 0.0)) > 0.0:
		return {
			"id": &"shatter_steam",
			"consume_status": &"freeze",
			"label": "UAP PECAH!",
			"color": Color(0.68, 0.94, 1.0, 1.0),
			"aoe_radius": 44.0,
		}
	if is_ice and float(statuses.get(&"burn", 0.0)) > 0.0:
		return {
			"id": &"shatter_steam",
			"consume_status": &"burn",
			"label": "UAP PECAH!",
			"color": Color(0.68, 0.94, 1.0, 1.0),
			"aoe_radius": 44.0,
		}
	if is_fire and float(statuses.get(&"poison", 0.0)) > 0.0:
		return {
			"id": &"toxin_ignite",
			"consume_status": &"poison",
			"label": "RACUN MELEDAK!",
			"color": Color(0.76, 1.0, 0.28, 1.0),
			"aoe_radius": 64.0,
		}
	if is_poison and float(statuses.get(&"burn", 0.0)) > 0.0:
		return {
			"id": &"toxin_ignite",
			"consume_status": &"burn",
			"label": "RACUN MELEDAK!",
			"color": Color(0.76, 1.0, 0.28, 1.0),
			"aoe_radius": 64.0,
		}
	if is_holy:
		for sid: StringName in [&"poison", &"burn", &"freeze"]:
			if float(statuses.get(sid, 0.0)) > 0.0:
				return {
					"id": &"lumina_purify",
					"consume_status": sid,
					"label": "PENYUCIAN!",
					"color": Color(1.0, 0.94, 0.48, 1.0),
					"aoe_radius": 52.0,
					"mp_restore": 8,
				}
	if is_wind:
		for sid: StringName in [&"burn", &"poison", &"freeze"]:
			if float(statuses.get(sid, 0.0)) > 0.0:
				return {
					"id": &"gale_swirl",
					"consume_status": &"",
					"spread_status": sid,
					"label": "PUSARAN ANGIN!",
					"color": Color(0.55, 0.98, 0.85, 1.0),
					"aoe_radius": 56.0,
					"bonus_mult": 0.40,
					"mp_restore": 0,
				}
	return {}


func _try_trigger_elemental_reaction(base_dmg: int, incoming_elem: StringName, incoming_status: StringName) -> void:
	if active_statuses.is_empty():
		return
	if incoming_elem == &"" and incoming_status == &"":
		return
	var react: Dictionary = {}
	var status_scr: Script = StatusEffects
	if _script_has_method(status_scr, &"check_elemental_reaction"):
		var res: Variant = status_scr.call(&"check_elemental_reaction", active_statuses, incoming_elem, incoming_status)
		if res is Dictionary:
			react = res as Dictionary
	else:
		react = _fallback_check_elemental_reaction(active_statuses, incoming_elem, incoming_status)
	if react.is_empty():
		return
	var react_id: StringName = StringName(react.get("id", &""))
	var consume_st: StringName = StringName(react.get("consume_status", &""))
	if consume_st != &"":
		active_statuses.erase(consume_st)
		_status_tick_accum.erase(consume_st)
		_apply_visual_tint(base_tint())
		_sync_status_vfx()
	var react_dmg: int = maxi(8, roundi(float(base_dmg) * 0.55) + 10)
	var math_scr: Script = CombatMath
	if _script_has_method(math_scr, &"elemental_reaction_damage"):
		react_dmg = int(math_scr.call(&"elemental_reaction_damage", base_dmg, react_id))
	hp = maxi(0, hp - react_dmg)
	var react_label: String = str(react.get("label", "REAKSI!"))
	var react_col: Color = react.get("color", Color(1.0, 0.90, 0.45, 1.0)) as Color
	if get_parent() != null:
		EnemyCombatFx.spawn_elemental_reaction_fx(get_parent(), global_position + Vector2(0.0, -10.0), react_id, react_col)
		DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -28.0), "%s +%d" % [react_label, react_dmg], react_col)
	var splash_rad: float = float(react.get("aoe_radius", 0.0))
	var spread_st: StringName = StringName(react.get("spread_status", &""))
	if splash_rad > 0.0 and get_tree() != null:
		var splash_mult: float = 0.65 if react_id == &"toxin_ignite" else (0.55 if react_id == &"gale_swirl" else 0.50)
		var splash_dmg: int = maxi(1, roundi(float(react_dmg) * splash_mult))
		var splash_elem: StringName = &"burn"
		match react_id:
			&"shatter_steam":
				splash_elem = &"ice"
			&"lumina_purify":
				splash_elem = &"holy"
			&"gale_swirl":
				splash_elem = &"wind"
			_:
				splash_elem = &"burn"
		var spread_dur: float = StatusEffects.default_duration(spread_st) if spread_st != &"" else 0.0
		for node: Node in get_tree().get_nodes_in_group(&"enemies"):
			if not (node is EnemyBase) or node == self:
				continue
			var other: EnemyBase = node as EnemyBase
			if other.hp <= 0 or (other.state_machine != null and other.state_machine.is_in(&"Dead")):
				continue
			if global_position.distance_to(other.global_position) <= splash_rad:
				var s_dir: Vector2 = (other.global_position - global_position).normalized()
				if s_dir.length_squared() < 0.01:
					s_dir = Vector2.RIGHT
				other.apply_direct_damage(splash_dmg, false, s_dir * 65.0, "", splash_elem, Callable(), 0, false, &"", false)
				if spread_st != &"" and other.hp > 0:
					other.apply_status(spread_st, spread_dur)
	var mp_restore: int = int(react.get("mp_restore", 0))
	if mp_restore > 0 and GameStateStore.ref != null:
		GameStateStore.ref.mp = mini(GameStateStore.ref.total_max_mp(), GameStateStore.ref.mp + mp_restore)
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"elemental_react")


func _on_hurtbox_hurt(incoming: Hitbox) -> void:
	if state_machine.is_in(&"Dead"):
		return
	var def_val: int = data.defense if data != null else 0
	var dmg: int = maxi(1, incoming.damage - int(float(def_val) * 0.5))
	var push_dir: Vector2 = (global_position - incoming.global_position).normalized()
	if incoming.push_direction.length_squared() > 0.01:
		push_dir = incoming.push_direction.normalized()
	if push_dir.length_squared() < 0.01:
		push_dir = -facing
	var pl: Player = incoming.source as Player
	var fallback_wtype: String = ""
	var elem_id: StringName = incoming.element_id
	if elem_id == &"" and incoming.status_effect != &"":
		elem_id = incoming.status_effect
	if incoming.weapon_type.strip_edges().is_empty() and pl != null and incoming == pl.melee_hitbox:
		var wpn: WeaponData = pl.current_weapon()
		var eq_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
		fallback_wtype = "unarmed" if eq_empty else wpn.weapon_type
		if elem_id == &"" and not eq_empty and wpn.id == &"crystal_sword":
			elem_id = &"holy"
	var hit_ctx: Dictionary = incoming.build_hit_context(fallback_wtype)
	var w_type: String = str(incoming.call(&"effective_feedback_weapon_type", fallback_wtype)) if incoming.has_method(&"effective_feedback_weapon_type") else str(hit_ctx.get("weapon_type", ""))
	if w_type.is_empty():
		w_type = str(hit_ctx.get("weapon_type", ""))
	var stage: int = int(hit_ctx.get("combo_stage", incoming.combo_stage))
	var hit_is_heavy: bool = bool(hit_ctx.get("is_heavy", false))
	var prev_hp: int = hp
	_entered_hurt_this_hit = false
	apply_direct_damage(
		dmg,
		incoming.is_crit,
		push_dir * incoming.knockback,
		w_type,
		elem_id,
		incoming.contact_vfx,
		stage,
		hit_is_heavy,
		incoming.status_effect,
		true
	)
	if hp == prev_hp and prev_hp > 0:
		return
	if hp > 0:
		var p_dmg: float = float(incoming.call(&"resolved_poise_damage", fallback_wtype)) if incoming.has_method(&"resolved_poise_damage") else _fallback_poise_damage(incoming, w_type)
		var did_stagger_break: bool = apply_poise_damage(p_dmg, push_dir)
		if did_stagger_break and state_machine != null and not state_machine.is_in(&"Dead"):
			_stagger_guard = 0.0
			CombatDirector.release_token(self)
			var stagger_kb: Vector2 = push_dir * minf(incoming.knockback * 0.65, 95.0)
			var stagger_dur: float = clampf(stagger_broken_timer, 0.95, 2.2)
			if (_entered_hurt_this_hit or state_machine.is_in(&"Hurt")) and state_machine.current is EnemyHurtState:
				# Hindari double-transition Hurt -> Hurt di frame yang sama agar _recoil_tween tidak dibunuh oleh Hurt.exit().
				(state_machine.current as EnemyHurtState).apply_stagger_break(stagger_dur, stagger_kb)
			else:
				pending_knockback = stagger_kb
				state_machine.transition_to(&"Hurt", {
					"duration": stagger_dur,
					"combo_stage": stage,
					"weapon_type": w_type,
					"hit_dir": push_dir,
					"is_heavy": true,
				})
		if incoming.status_effect != &"":
			apply_status(incoming.status_effect, incoming.status_duration)
	if incoming.source != null and incoming.source.has_method(&"register_combat_hit"):
		incoming.source.call(&"register_combat_hit")
	if pl != null:
		var hs_weapon: String = w_type if not w_type.is_empty() else "sword"
		var fb_scale: float = float(incoming.call(&"get_hit_feedback_scale")) if incoming.has_method(&"get_hit_feedback_scale") else 1.0
		if fb_scale >= 0.99:
			HitStop.apply_for_weapon(get_tree(), hs_weapon, hit_is_heavy, incoming.is_crit)
		var shake_pair: Vector2 = _camera_shake_for_weapon(hs_weapon, hit_is_heavy, stage)
		if fb_scale >= 0.99:
			pl.shake_camera(shake_pair.x, shake_pair.y)
		elif fb_scale > 0.0:
			pl.shake_camera(shake_pair.x * fb_scale, shake_pair.y * 0.65)
		if pl.has_method(&"punch_camera"):
			var punch_amt: float = _camera_punch_for_weapon(hs_weapon, hit_is_heavy, incoming.is_crit, stage)
			if fb_scale < 0.99:
				punch_amt *= fb_scale
			if punch_amt > 0.25:
				pl.call(&"punch_camera", push_dir, punch_amt)
		if incoming == pl.melee_hitbox or (incoming != null and bool(incoming.get(&"grants_mp_on_hit"))):
			pl.grant_melee_mp_on_hit(incoming.is_crit, global_position + Vector2(0.0, -10.0 + _v2_large_body_vfx_offset_y()))


static func _feedback_weapon_class(weapon_type: String, default_type: String = "") -> String:
	var raw_clean: String = weapon_type.strip_edges().to_lower()
	if raw_clean.is_empty():
		return default_type
	if raw_clean == "greatsword" or raw_clean == "knight_greatsword" or raw_clean == "royal_greatsword":
		return "greatsword"
	return Hitbox.normalize_weapon_type(raw_clean)


func _camera_shake_for_weapon(weapon_type: String, is_heavy: bool, stage: int) -> Vector2:
	match weapon_type:
		"unarmed":
			return Vector2(1.45 if is_heavy else (1.05 if stage == 2 else 0.70), 0.065)
		"bow":
			return Vector2(2.6, 0.11) if is_heavy else Vector2(1.4, 0.06)
		"staff":
			return Vector2(2.9, 0.12) if is_heavy else Vector2(1.6, 0.07)
		"sword":
			return Vector2(1.85 if is_heavy else (1.30 if stage == 2 else 0.90), 0.08)
		"spear":
			return Vector2(1.95 if is_heavy else (1.35 if stage == 2 else 0.95), 0.08)
		"axe":
			return Vector2(2.45 if is_heavy else (1.75 if stage == 2 else 1.25), 0.10)
		"greatsword":
			return Vector2(2.75 if is_heavy else (2.00 if stage == 2 else 1.48), 0.11 if is_heavy else 0.10)
		"hammer":
			return Vector2(3.05 if is_heavy else (2.25 if stage == 2 else 1.70), 0.12 if is_heavy else 0.10)
		_:
			return Vector2(2.0 if is_heavy else (1.4 if stage == 2 else 0.8), 0.08)


func _camera_punch_for_weapon(weapon_type: String, is_heavy: bool, is_crit_hit: bool, stage: int) -> float:
	var base: float = 2.0
	match weapon_type:
		"unarmed":
			base = 2.4 if is_heavy else (1.9 if stage == 2 else 1.6)
		"bow":
			base = 2.7 if is_heavy else 1.7
		"staff":
			base = 2.9 if is_heavy else 1.8
		"sword":
			base = 2.8 if is_heavy else (2.2 if stage == 2 else 1.8)
		"spear":
			base = 3.0 if is_heavy else (2.3 if stage == 2 else 1.9)
		"axe":
			base = 3.5 if is_heavy else (2.8 if stage == 2 else 2.4)
		"greatsword":
			base = 3.7 if is_heavy else (3.0 if stage == 2 else 2.55)
		"hammer":
			base = 3.9 if is_heavy else (3.2 if stage == 2 else 2.7)
		_:
			base = 2.6 if is_heavy else (2.1 if stage == 2 else 1.7)
	if is_crit_hit:
		base += 0.35
	return clampf(base, 1.6, 4.0)


func _check_boss_phase2(hit_dir: Vector2 = Vector2.ZERO) -> void:
	if data == null or not data.is_boss:
		return
	if phase2 or hp <= 0 or hp > int(float(max_hp) * 0.5):
		return
	phase2 = true
	_apply_visual_tint(base_tint())
	_sync_combat_fx()
	if get_parent() != null:
		EnemyCombatFx.spawn_phase2_enrage(get_parent(), global_position, data.id)
	var pl_boss: Player = find_player() as Player
	if pl_boss != null and is_instance_valid(pl_boss) and pl_boss.global_position.distance_to(global_position) <= 260.0:
		pl_boss.shake_camera(2.8, 0.16)
		if pl_boss.has_method(&"punch_camera"):
			var k_dir: Vector2 = hit_dir.normalized() if hit_dir.length_squared() > 0.01 else -facing
			pl_boss.call(&"punch_camera", k_dir, 4.4, 12.0)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"boss_roar")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_boss_phase2") % tr(data.name_key))


func apply_direct_damage(
	dmg: int,
	is_crit_hit: bool,
	knockback_vec: Vector2,
	weapon_type: String = "",
	element_id: StringName = &"",
	contact_fx: Callable = Callable(),
	combo_stage: int = 0,
	is_heavy_hit: bool = false,
	incoming_status: StringName = &"",
	allow_reaction: bool = true
) -> void:
	if state_machine.is_in(&"Dead"):
		return
	if pack_brain != null and pack_brain.evades(self, knockback_vec):
		return
	if _golem_asleep or _golem_waking_t > 0.0:
		_golem_asleep = false
		_golem_waking_t = 0.0
	var effective_dmg: int = maxi(1, dmg)
	var was_stagger_exec: bool = stagger_broken_timer > 0.0
	var was_punish: bool = is_punishable and not was_stagger_exec
	if was_stagger_exec:
		effective_dmg = maxi(effective_dmg + 1, roundi(float(effective_dmg) * 1.5))
	elif was_punish:
		effective_dmg = maxi(effective_dmg + 1, roundi(float(effective_dmg) * 1.25))
		set_punishable(false)
	if pack_brain != null:
		effective_dmg = pack_brain.incoming(self, effective_dmg)
	hp = maxi(0, hp - effective_dmg)
	if allow_reaction:
		_try_trigger_elemental_reaction(effective_dmg, element_id, incoming_status)
	_update_hp_bar()

	var hit_dir: Vector2 = knockback_vec.normalized() if knockback_vec.length_squared() > 0.01 else -facing
	if data != null and data.is_boss:
		_check_boss_phase2(hit_dir)
		notify_boss_hp(hp > 0)

	var show_crit: bool = is_crit_hit or was_punish or was_stagger_exec
	var w_class: String = _feedback_weapon_class(weapon_type)
	var is_heavy: bool = is_heavy_hit or show_crit or combo_stage >= 3
	var imp_y: float = -32.0 if (data != null and data.id == &"golem") else (-10.0 + _v2_large_body_vfx_offset_y())
	var imp_pos: Vector2 = global_position + Vector2(0.0, imp_y)
	if contact_fx.is_valid():
		contact_fx.call(get_parent(), imp_pos)
	else:
		SlashVfx.spawn_impact(get_parent(), imp_pos, show_crit, hit_dir, w_class, element_id)
	var eid_vfx: StringName = data.id if data != null else &""
	EnvImpactVfx.spawn_hit_reaction(get_parent(), imp_pos, hit_dir, eid_vfx, is_heavy)
	if not w_class.is_empty():
		EnvImpactVfx.spawn_weapon_hit_burst(get_parent(), imp_pos, hit_dir, w_class, is_heavy)
	_flash_white(is_heavy)
	var boss: bool = data != null and data.is_boss
	var weighty: bool = data != null and data.id in [&"golem", &"golemi", &"golemk", &"mimic", &"bandit_brute", &"brute_knight", &"slaver_captain"]
	var reaction: Dictionary = HitReaction.profile(combo_stage, show_crit, weighty, boss)
	if was_punish:
		var punish_y: float = (hp_bar_bg.offset_top + 10.0) if (hp_bar_bg != null and hp_bar_bg.visible) else -28.0
		DamageNumber.spawn_styled(get_parent(), global_position + Vector2(0.0, punish_y), "BALAS! %d" % effective_dmg, &"crit")
	elif is_crit_hit or was_stagger_exec:
		DamageNumber.spawn_styled(get_parent(), global_position, str(effective_dmg), &"crit")
	else:
		DamageNumber.spawn(get_parent(), global_position, str(effective_dmg), Color.WHITE)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"crit" if show_crit else &"hit")

	if hp <= 0:
		poise = 0.0
		stagger_broken_timer = 0.0
		_poise_regen_delay = 0.0
		_update_poise_bar()
		stop_hit_pose()
		reset_hit_reaction_visuals()
		CombatDirector.release_all(self)
		if pack_brain != null:
			pack_brain.remove(self, true)
		clear_active_telegraph()
		set_punishable(false)
		active_statuses.clear()
		_status_tick_accum.clear()
		_sync_status_vfx()
		_sync_combat_fx()
		if _pixel_rig != null and is_instance_valid(_pixel_rig):
			_pixel_rig.modulate = Color.WHITE
		state_machine.transition_to(&"Dead")
	else:
		if pack_brain != null:
			pack_brain.end_open(self)
			pack_brain.on_hit(self, effective_dmg)
		propagate_group_alert()
		var protected_attack: bool = state_machine.is_in(&"Windup") or state_machine.is_in(&"Attack")
		var interrupt: bool = HitReaction.can_interrupt(combo_stage, weighty, boss, protected_attack, was_punish, _stagger_guard > 0.0)
		var recoil_strength: float = float(reaction["recoil"])
		if interrupt:
			var impulse_mult: float = 1.0
			var dur_bonus: float = 0.0
			if not boss:
				match w_class:
					"hammer":
						impulse_mult = 1.22
						dur_bonus = 0.045
					"greatsword":
						impulse_mult = 1.17
						dur_bonus = 0.032
					"axe":
						impulse_mult = 1.12
						dur_bonus = 0.02
					"spear":
						impulse_mult = 1.06
					"unarmed":
						impulse_mult = 0.90
			var hurt_dur: float = float(reaction["duration"]) + dur_bonus
			pending_knockback = knockback_vec * float(reaction["impulse"]) * impulse_mult
			_stagger_guard = hurt_dur + float(reaction["guard"])
			CombatDirector.release_token(self)
			if (combo_stage >= 3 or w_class == "hammer" or (w_class == "greatsword" and is_heavy)) and knockback_vec.length_squared() > 0.01:
				SlashVfx.spawn_boss_dash_dust(get_parent(), global_position, hit_dir, false)
			_entered_hurt_this_hit = true
			state_machine.transition_to(&"Hurt", {
				"duration": hurt_dur,
				"combo_stage": combo_stage,
				"weapon_type": w_class,
				"hit_dir": hit_dir,
				"is_heavy": is_heavy,
			})
		var super_armor_only: bool = boss or not interrupt
		_play_hit_recoil_post_motion(hit_dir, recoil_strength, w_class, is_heavy, super_armor_only)


func start_hit_pose(stage: int) -> void:
	set_pose(&"")
	if not is_instance_valid(_pixel_rig) or _pixel_rig.use_v2_visual or _pixel_rig.skin != "bandit_melee_v7":
		return
	if not is_instance_valid(_hurt_pose):
		_hurt_pose = BanditHurtPose.new()
		_hurt_pose.name = "HitReactionPose"
		_pixel_rig.add_child(_hurt_pose)
	_hurt_pose.call("start", _pixel_rig, clampi(stage, 1, 3))


func stop_hit_pose() -> void:
	if is_instance_valid(_hurt_pose):
		_hurt_pose.call("stop")


func _ensure_combat_material() -> ShaderMaterial:
	if _combat_mat == null:
		_combat_mat = ShaderMaterial.new()
		_combat_mat.shader = COMBAT_SHADER
	if sprite != null and is_instance_valid(sprite):
		sprite.material = _combat_mat
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		_pixel_rig.set_sprite_material(_combat_mat)
	return _combat_mat


func _enemy_weapon_accent_type() -> String:
	var w_style: String = ""
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		if _pixel_rig.use_v2_visual and _pixel_rig.get_v2_visual() != null:
			w_style = _pixel_rig.get_v2_visual().weapon_style
		if w_style.is_empty() or w_style == "none":
			w_style = _pixel_rig.weapon_id
	var rig_wpn: String = data.rig_weapon if data != null else ""
	if (data != null and data.id == &"bandit_brute") or w_style.contains("hammer") or rig_wpn.contains("hammer"):
		return "hammer"
	if (data != null and (data.id == &"slaver_captain" or data.id == &"brute_knight")) or (_pixel_rig != null and _pixel_rig.skin in ["bandit2_v7", "brute_knight_v7"]) or w_style.contains("greatsword") or rig_wpn.contains("greatsword"):
		return "greatsword"
	if w_style.contains("axe") or rig_wpn.contains("axe"):
		return "axe"
	if w_style.contains("spear") or rig_wpn.contains("spear"):
		return "spear"
	return "sword"


func _v2_visual_node() -> ModularCharacterV2:
	if _pixel_rig != null and is_instance_valid(_pixel_rig) and _pixel_rig.use_v2_visual:
		var vis: ModularCharacterV2 = _pixel_rig.get_v2_visual()
		if vis != null and is_instance_valid(vis):
			return vis
	return null


func _v2_rest_modulate(alpha: float = 1.0) -> Color:
	if _telegraph_glow_active:
		return Color(1.45, 0.92, 0.78, alpha)
	return Color(1.0, 1.0, 1.0, alpha)


func _start_v2_telegraph_pulse(v2_vis: ModularCharacterV2) -> void:
	if _v2_telegraph_tween != null and _v2_telegraph_tween.is_valid():
		_v2_telegraph_tween.kill()
	_v2_telegraph_tween = null
	if not _telegraph_glow_active or v2_vis == null or not is_instance_valid(v2_vis):
		return
	var a: float = v2_vis.modulate.a
	v2_vis.modulate = Color(1.45, 0.92, 0.78, a)
	if is_inside_tree():
		_v2_telegraph_tween = create_tween()
		_v2_telegraph_tween.set_loops()
		_v2_telegraph_tween.tween_property(v2_vis, ^"modulate", Color(1.56, 0.96, 0.80, a), 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_v2_telegraph_tween.tween_property(v2_vis, ^"modulate", Color(1.26, 0.85, 0.74, a), 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _finish_v2_flash() -> void:
	var v2_vis: ModularCharacterV2 = _v2_visual_node()
	if v2_vis == null:
		return
	if _telegraph_glow_active and hp > 0:
		_start_v2_telegraph_pulse(v2_vis)
	else:
		v2_vis.modulate = Color(1.0, 1.0, 1.0, v2_vis.modulate.a)


func set_telegraph_glow(active: bool) -> void:
	_telegraph_glow_active = active
	var mat: ShaderMaterial = _ensure_combat_material()
	mat.set_shader_parameter(&"rim_amount", 0.95 if active else 0.0)
	if active:
		var is_water_shroom: bool = data != null and data.id == &"shroom" and not data.is_boss
		mat.set_shader_parameter(&"rim_color", Color(0.38, 0.90, 1.0, 1.0) if is_water_shroom else Color(1.0, 0.40, 0.18, 1.0))
	var v2_vis: ModularCharacterV2 = _v2_visual_node()
	if v2_vis != null:
		if _v2_telegraph_tween != null and _v2_telegraph_tween.is_valid():
			_v2_telegraph_tween.kill()
		_v2_telegraph_tween = null
		var is_flashing: bool = _flash_tween != null and _flash_tween.is_valid()
		if active:
			if not is_flashing:
				_start_v2_telegraph_pulse(v2_vis)
		elif not is_flashing:
			v2_vis.modulate = Color(1.0, 1.0, 1.0, v2_vis.modulate.a)
	if _rig != null and _pixel_rig == null and is_instance_valid(_rig):
		_rig.modulate = Color(1.35, 0.72, 0.65, 1.0) if active else base_tint()


static func death_vfx_archetype(enemy_id: StringName) -> StringName:
	match enemy_id:
		&"cloud_pudding":
			return &"cloud"
		&"water_drop":
			return &"water"
		&"shroom", &"plant", &"squeen", &"moss_ball":
			return &"slime"
		&"skel":
			return &"bone"
		&"ghost", &"witch":
			return &"spirit"
		&"golem", &"golemk", &"mimic", &"living_pebble":
			return &"stone"
		&"golemi":
			return &"ice_stone"
		&"kryos":
			return &"frost"
		&"wisp", &"ember_slime":
			return &"ember"
		_:
			return &"beast"


func play_death_dissolve(duration: float = 0.38) -> Tween:
	reset_hit_reaction_visuals()
	_telegraph_glow_active = false
	if _v2_telegraph_tween != null and _v2_telegraph_tween.is_valid():
		_v2_telegraph_tween.kill()
	_v2_telegraph_tween = null
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_flash_tween = null
	var v2_vis: ModularCharacterV2 = _v2_visual_node()
	if v2_vis != null:
		cancel_v2_idle_personality()
		_pixel_rig.modulate = Color.WHITE
		_pixel_rig.playback_speed = 1.0
		_pixel_rig.play("die")
		v2_vis.modulate = Color(2.2, 2.2, 2.2, 1.0)
		_spawn_current_death_vfx()
		var fade_dur: float = maxf(duration, 0.38)
		var tw_v2: Tween = create_tween()
		tw_v2.tween_property(v2_vis, ^"modulate", Color.WHITE, 0.07)
		tw_v2.tween_interval(0.42)
		tw_v2.tween_property(v2_vis, ^"modulate:a", 0.0, fade_dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		var shadow_v2: CanvasItem = get_node_or_null(^"Shadow") as CanvasItem
		if shadow_v2 != null:
			tw_v2.parallel().tween_property(shadow_v2, ^"modulate:a", 0.0, fade_dur)
		return tw_v2
	var mat: ShaderMaterial = _ensure_combat_material()
	var is_ember: bool = data != null and data.id == &"ember_slime"
	var is_golem_dead: bool = data != null and data.id == &"golem"
	var has_custom_dead: bool = is_ember or is_golem_dead
	if has_custom_dead:
		play_anim(&"dead")
	if is_golem_dead:
		_spawn_golem_effect(10, 0, 3, 10.0, Vector2(0.0, 2.0))
	mat.set_shader_parameter(&"rim_amount", 0.0)
	mat.set_shader_parameter(&"flash_amount", 0.0 if has_custom_dead else 0.85)
	mat.set_shader_parameter(&"dissolve_t", 0.0)
	var tw: Tween = create_tween()
	if has_custom_dead:
		tw.tween_interval(0.56 if is_golem_dead else 0.42)
		tw.tween_callback(_spawn_current_death_vfx)
	else:
		_spawn_current_death_vfx()
		tw.tween_method(_set_shader_flash, 0.85, 0.0, 0.08)
	tw.tween_method(_set_shader_dissolve, 0.0, 1.0, duration)
	return tw


func _spawn_current_death_vfx() -> void:
	if get_parent() == null:
		return
	var enemy_id: StringName = data.id if data != null else &"slaver"
	var is_boss_enemy: bool = data != null and data.is_boss
	SlashVfx.spawn_enemy_death_vfx(
		get_parent(), position + Vector2(0.0, -10.0), death_vfx_archetype(enemy_id), is_boss_enemy
	)
	if enemy_id == &"shroom":
		SlashVfx.spawn_water_shroom_vfx(get_parent(), position, &"impact", facing)


## --- Kawanan mob kecil ---

func trigger_shroom_water_vfx(phase: StringName) -> void:
	if data == null or data.id != &"shroom" or get_parent() == null:
		return
	var d: Vector2 = facing.normalized() if facing.length_squared() > 0.01 else Vector2.RIGHT
	SlashVfx.spawn_water_shroom_vfx(get_parent(), position, phase, d)


func pack_size() -> int:
	if data == null or data.is_boss:
		return 1
	if data.id == &"ember_slime": # bertiga hanya di medan terbuka; yang ditaruh di peta tetap seekor
		return clampi(pack_limit, 1, 3)
	return mini(data.pack_size, pack_limit) if pack_limit > 0 else data.pack_size


func _gather_pack() -> void:
	if pack_brain != null or not is_inside_tree() or hp <= 0:
		return
	if data.id == &"ember_slime":
		# Tanpa medan api (desa, interior, arena uji) slime memakai pola lamanya, seekor saja.
		var field: Node2D = (ResourceLoader.load(WILDFIRE_PATH) as GDScript).call(&"find_for", self) as Node2D
		if field != null and int(field.call(&"kind_at", global_position)) != 0:
			PackBrain.gather(self, pack_size(), (ResourceLoader.load(EMBER_BRAIN_PATH) as GDScript).new(field) as RefCounted)
		return
	if data.id in BANDIT_IDS:
		(ResourceLoader.load(BANDIT_BRAIN_PATH) as GDScript).call(&"muster", self)
		return
	pack_brain = PackBrain.gather(self, pack_size()) as PackBrain


## --- Pose dan akhir pertarungan bandit ---

func _ensure_pose() -> Sprite2D:
	var script: GDScript = ResourceLoader.load(BANDIT_POSE_PATH) as GDScript
	if not is_instance_valid(_pose) and is_instance_valid(_pixel_rig) and script.call(&"has_atlas", _pixel_rig):
		_pose = script.new() as Sprite2D
		_pose.name = "BanditPose"
		_pose.call(&"setup", self, _pixel_rig)
		_pixel_rig.add_child(_pose)
	return _pose


func set_pose(mode: StringName) -> void:
	if mode == &"" and not is_instance_valid(_pose):
		return
	if mode != &"":
		stop_hit_pose()
	if _ensure_pose() != null:
		_pose.call(&"set_mode", mode)


func is_kneeling() -> bool:
	return is_instance_valid(_pose) and bool(_pose.call(&"is_kneeling"))


## Bandit tidak mati: ia berlutut atau kabur, lalu pergi. false = pakai larut biasa.
func begin_yield() -> bool:
	if data == null or data.id not in BANDIT_IDS or has_meta(&"ch1b_raid_slaver") or _ensure_pose() == null:
		return false
	stop_hit_pose()
	_pose.call(&"finish", &"flee" if yield_mode == &"flee" else &"kneel", yield_hold)
	return true


func get_pack_members() -> Array[EnemyBase]:
	var none: Array[EnemyBase] = []
	return pack_brain.living() if pack_brain != null else none


func _set_shader_flash(v: float) -> void:
	if _combat_mat != null:
		_combat_mat.set_shader_parameter(&"flash_amount", v)


func _set_shader_dissolve(v: float) -> void:
	if _combat_mat != null:
		_combat_mat.set_shader_parameter(&"dissolve_t", v)


func _apply_visual_tint(col: Color) -> void:
	if sprite != null and is_instance_valid(sprite):
		sprite.modulate = col
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		_pixel_rig.modulate = col
	elif _rig != null and is_instance_valid(_rig):
		_rig.modulate = col


func get_ai_role() -> StringName:
	if data == null:
		return &"frontline"
	if not data.ai_role.is_empty() and data.ai_role != "auto":
		return StringName(data.ai_role)
	if data.move_speed <= 0.0:
		return &"stationary"
	if data.ai_type == "ranged":
		return &"ranged"
	if data.ai_type == "fly":
		return &"flanker"
	return &"frontline"


func get_alert_radius() -> float:
	if data == null:
		return 95.0
	return maxf(0.0, data.alert_radius)


func propagate_group_alert() -> void:
	if pack_brain != null:
		pack_brain.alert(self)
	CombatDirector.propagate_alert(self, get_alert_radius())


func orbit_sign() -> float:
	return _orbit_sign


func flip_orbit_sign() -> void:
	_orbit_sign = -_orbit_sign


func steer_direction(
	desired_dir: Vector2,
	delta: float,
	strafe_dir: Vector2 = Vector2.ZERO,
	strafe_weight: float = 0.0,
	sep_radius: float = 26.0
) -> Vector2:
	var target_dir: Vector2 = AIContextSteering.compute_direction(
		self,
		desired_dir,
		strafe_dir,
		strafe_weight,
		sep_radius,
		true
	)
	if target_dir.length_squared() < 0.001:
		_steer_dir = Vector2.ZERO
		return Vector2.ZERO
	if _steer_dir.length_squared() < 0.001:
		_steer_dir = target_dir
	else:
		var blend: float = clampf(delta * 11.0, 0.12, 1.0)
		_steer_dir = _steer_dir.lerp(target_dir, blend).normalized()
	return _steer_dir


## 2-frame white flash kontras tinggi tepat di frame kontak (solid 1.0 lalu padam tegas).
func _flash_white(is_heavy: bool = false) -> void:
	if get_tree() == null:
		return
	var mat: ShaderMaterial = _ensure_combat_material()
	mat.set_shader_parameter(&"flash_color", Color(1.0, 0.99, 0.92, 1.0) if is_heavy else Color(1.0, 1.0, 1.0, 1.0))
	mat.set_shader_parameter(&"flash_amount", 1.0)
	if _rig != null and _pixel_rig == null and is_instance_valid(_rig) and _rig.has_method(&"flash_white"):
		_rig.call(&"flash_white", _rig)
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	# Tahan putih murni 2 frame (60fps = ~0.034 dtk; heavy ~0.044 dtk), lalu turun tajam tanpa lembek.
	var hold_sec: float = 0.044 if is_heavy else 0.034
	var v2_vis: ModularCharacterV2 = _v2_visual_node()
	if v2_vis != null:
		if _v2_telegraph_tween != null and _v2_telegraph_tween.is_valid():
			_v2_telegraph_tween.kill()
		_v2_telegraph_tween = null
		var cur_a: float = v2_vis.modulate.a
		v2_vis.modulate = Color(2.55, 2.50, 2.35, cur_a) if is_heavy else Color(2.4, 2.4, 2.4, cur_a)
		_flash_tween = create_tween()
		_flash_tween.tween_interval(hold_sec)
		_flash_tween.tween_property(v2_vis, ^"modulate", _v2_rest_modulate(cur_a), 0.055).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_flash_tween.parallel().tween_method(_set_shader_flash, 1.0, 0.0, 0.024)
		_flash_tween.tween_callback(_finish_v2_flash)
		return
	_flash_tween = create_tween()
	_flash_tween.tween_interval(hold_sec)
	_flash_tween.tween_method(_set_shader_flash, 1.0, 0.0, 0.024)


## Reset bersih transform visual reaksi kena (posisi, skala, rotasi) agar tidak pernah nyangkut miring.
func reset_hit_reaction_visuals() -> void:
	if _recoil_tween != null and _recoil_tween.is_valid():
		_recoil_tween.kill()
	_recoil_tween = null
	if is_instance_valid(_recoil_target):
		_recoil_target.position = _recoil_rest
		_recoil_target.scale = _recoil_rest_scale
		_recoil_target.rotation = _recoil_rest_rot
	_recoil_target = null
	_recoil_offset = Vector2.ZERO
	_recoil_bounce_y = 0.0
	_recoil_scale_mult = Vector2.ONE


func _reset_hit_recoil() -> void:
	reset_hit_reaction_visuals()


func _apply_hit_reaction_transform() -> void:
	if not is_instance_valid(_recoil_target):
		return
	var foot_comp_y: float = 0.0
	if _recoil_target == _pixel_rig:
		foot_comp_y = (1.0 - _recoil_scale_mult.y) * 14.0 * absf(_recoil_rest_scale.y)
	var total_off: Vector2 = _recoil_offset + Vector2(0.0, -_recoil_bounce_y + foot_comp_y)
	_recoil_target.position = _recoil_rest + total_off.round()
	_recoil_target.scale = Vector2(
		_recoil_rest_scale.x * _recoil_scale_mult.x,
		_recoil_rest_scale.y * _recoil_scale_mult.y
	)


func _set_hit_recoil(offset: Vector2) -> void:
	_recoil_offset = offset
	_apply_hit_reaction_transform()


func _set_hit_scale_mult(mult: Vector2) -> void:
	_recoil_scale_mult = mult
	_apply_hit_reaction_transform()


func _set_hit_bounce_y(lift_px: float) -> void:
	_recoil_bounce_y = lift_px
	_apply_hit_reaction_transform()


func _play_hit_recoil_post_motion(
	hit_dir: Vector2,
	strength: float,
	weapon_type: String = "",
	is_heavy: bool = false,
	super_armor_only: bool = false
) -> void:
	if get_tree() == null:
		return
	reset_hit_reaction_visuals()
	_recoil_target = _pixel_rig if is_instance_valid(_pixel_rig) else (_rig if is_instance_valid(_rig) else sprite)
	if not is_instance_valid(_recoil_target):
		return
	_recoil_rest = _recoil_target.position
	_recoil_rest_scale = _recoil_target.scale
	_recoil_rest_rot = _recoil_target.rotation

	var dir_n: Vector2 = hit_dir.normalized() if hit_dir.length_squared() > 0.001 else Vector2.RIGHT
	var w_class: String = _feedback_weapon_class(weapon_type, "sword")
	var tilt_sign: float = 1.0 if dir_n.x > 0.1 else (-1.0 if dir_n.x < -0.1 else (1.0 if facing.x < 0.0 else -1.0))

	# Profil squash & stretch, micro-tilt, mini-bounce vertikal, dan bobot recoil per kelas senjata.
	var squash_peak: Vector2 = Vector2(1.12, 0.90)
	var rebound_scale: Vector2 = Vector2(0.95, 1.05)
	var tilt_peak: float = 0.11 * tilt_sign
	var bounce_h: float = 0.0
	var recoil_mult: float = 1.0
	var t1: float = 0.065
	var t2: float = 0.075

	match w_class:
		"unarmed":
			squash_peak = Vector2(0.82, 1.18) if is_heavy else Vector2(0.88, 1.13)
			rebound_scale = Vector2(1.06, 0.95)
			tilt_peak = (0.13 if is_heavy else 0.085) * tilt_sign
			bounce_h = 3.5 if is_heavy else 0.0
			recoil_mult = 0.92
			t1 = 0.052
			t2 = 0.058
		"sword":
			squash_peak = Vector2(1.18, 0.85) if is_heavy else Vector2(1.12, 0.90)
			rebound_scale = Vector2(0.94, 1.06)
			tilt_peak = (0.16 if is_heavy else 0.105) * tilt_sign
			bounce_h = 4.0 if is_heavy else 0.0
			recoil_mult = 1.0
			t1 = 0.062
			t2 = 0.070
		"spear":
			var horiz_thrust: bool = absf(dir_n.x) >= absf(dir_n.y)
			if horiz_thrust:
				squash_peak = Vector2(1.24, 0.82) if is_heavy else Vector2(1.17, 0.86)
				rebound_scale = Vector2(0.93, 1.06)
			else:
				squash_peak = Vector2(0.82, 1.22) if is_heavy else Vector2(0.87, 1.15)
				rebound_scale = Vector2(1.06, 0.94)
			tilt_peak = (0.12 if is_heavy else 0.08) * tilt_sign
			bounce_h = 3.5 if is_heavy else 0.0
			recoil_mult = 1.18
			t1 = 0.058
			t2 = 0.064
		"axe":
			squash_peak = Vector2(1.28, 0.76) if is_heavy else Vector2(1.21, 0.82)
			rebound_scale = Vector2(0.92, 1.09)
			tilt_peak = (0.20 if is_heavy else 0.145) * tilt_sign
			bounce_h = 5.5 if is_heavy else 2.5
			recoil_mult = 1.28
			t1 = 0.075
			t2 = 0.085
		"greatsword":
			squash_peak = Vector2(1.32, 0.72) if is_heavy else Vector2(1.24, 0.78)
			rebound_scale = Vector2(0.89, 1.12)
			tilt_peak = (0.195 if is_heavy else 0.14) * tilt_sign
			bounce_h = 7.0 if is_heavy else 4.0
			recoil_mult = 1.30
			t1 = 0.082
			t2 = 0.090
		"hammer":
			squash_peak = Vector2(1.36, 0.68) if is_heavy else Vector2(1.28, 0.74)
			rebound_scale = Vector2(0.86, 1.16)
			tilt_peak = (0.19 if is_heavy else 0.135) * tilt_sign
			bounce_h = 8.5 if is_heavy else 5.5
			recoil_mult = 1.32
			t1 = 0.088
			t2 = 0.095

	# Bos / super armor: hanya micro-squash visual + sentakan minim tanpa mematahkan postur/pola bos.
	if super_armor_only:
		squash_peak = Vector2.ONE.lerp(squash_peak, 0.34)
		rebound_scale = Vector2.ONE.lerp(rebound_scale, 0.30)
		tilt_peak = clampf(tilt_peak * 0.22, -0.035, 0.035)
		bounce_h = 0.0
		recoil_mult = minf(recoil_mult, 0.65)
		t1 = minf(t1, 0.055)
		t2 = minf(t2, 0.060)

	var offset: Vector2 = dir_n * (strength * recoil_mult)
	if super_armor_only and offset.length() > 1.5:
		offset = offset.normalized() * 1.5
	var mid_offset: Vector2 = offset * 0.25 if bounce_h > 0.1 else -offset * 0.25

	# Terapkan pose benturan instan di frame kontak
	_recoil_offset = offset
	_recoil_scale_mult = squash_peak
	_recoil_bounce_y = 0.0
	_recoil_target.rotation = _recoil_rest_rot + tilt_peak
	_apply_hit_reaction_transform()

	_recoil_tween = create_tween()
	_recoil_tween.set_parallel(true)
	_recoil_tween.tween_method(_set_hit_recoil, offset, mid_offset, t1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_recoil_tween.tween_method(_set_hit_scale_mult, squash_peak, rebound_scale, t1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_recoil_tween.tween_property(_recoil_target, "rotation", _recoil_rest_rot - tilt_peak * 0.22, t1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if bounce_h > 0.1:
		_recoil_tween.tween_method(_set_hit_bounce_y, 0.0, bounce_h, t1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	_recoil_tween.chain()
	if bounce_h > 0.1:
		var land_squash: Vector2 = Vector2(1.09, 0.92)
		_recoil_tween.tween_method(_set_hit_recoil, mid_offset, Vector2.ZERO, t2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_recoil_tween.tween_method(_set_hit_bounce_y, bounce_h, 0.0, t2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_recoil_tween.tween_method(_set_hit_scale_mult, rebound_scale, land_squash, t2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_recoil_tween.tween_property(_recoil_target, "rotation", _recoil_rest_rot, t2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_recoil_tween.chain()
		_recoil_tween.tween_method(_set_hit_scale_mult, land_squash, Vector2.ONE, 0.048).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		_recoil_tween.tween_method(_set_hit_recoil, mid_offset, Vector2.ZERO, t2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_recoil_tween.tween_method(_set_hit_scale_mult, rebound_scale, Vector2.ONE, t2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_recoil_tween.tween_property(_recoil_target, "rotation", _recoil_rest_rot, t2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	_recoil_tween.chain()
	_recoil_tween.tween_callback(reset_hit_reaction_visuals)

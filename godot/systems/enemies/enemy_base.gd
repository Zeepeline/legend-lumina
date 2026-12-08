class_name EnemyBase
extends CharacterBody2D

const PROJECTILE_SCENE: PackedScene = preload("res://systems/combat/projectile.tscn")
const PLAYER_RIG_SCENE: PackedScene = preload("res://systems/player/player_rig.tscn")
const PIXEL_KIT_RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const COMBAT_SHADER: Shader = preload("res://systems/combat/combat_sprite.gdshader")
const ENEMY_BASE_SCENE_PATH: String = "res://systems/enemies/enemy_base.tscn"
const SHROOM_PACK_SIZE: int = 4
const SHROOM_PACK_OFFSETS: Array[Vector2] = [
	Vector2(-15.0, -9.0),
	Vector2(15.0, -9.0),
	Vector2(-14.0, 11.0),
	Vector2(14.0, 11.0),
]
const SHROOM_PACK_TURN_GAP_MS: int = 260
static var _pack_states: Dictionary = {}
static var _next_pack_seq: int = 1
const PIXEL_KIT_FEET_Y: float = -28.0
const PIXEL_KIT_COMBO: Array[String] = ["jab", "cross", "uppercut", "chop"]
const PIXEL_KIT_WEAPON_COMBO: Array[String] = ["chop", "cross", "jab"]
const PIXEL_KIT_SKIN_UPGRADES: Dictionary = {
	"slaver": "bandit_melee_v7",
	"bandit_archer": "bandit_archer_v7",
}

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
var phase2: bool = false
var is_punishable: bool = false
var home_pos: Vector2 = Vector2.ZERO
var facing: Vector2 = Vector2.RIGHT
var pending_knockback: Vector2 = Vector2.ZERO
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _rig: Node2D = null
var _pixel_rig: PixelKitRig = null
var _rig_combo_step: int = 0
var _rig_windup_act: String = ""
var _rig_windup_peak: int = -1
var _combat_mat: ShaderMaterial = null
var _flash_tween: Tween = null
var _recoil_tween: Tween = null
var _hp_trail_fill: ColorRect = null
var _hp_trail_tween: Tween = null
var _combat_fx: EnemyCombatFx = null
var _active_telegraph: EnemyCombatFx = null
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
var pack_id: StringName = &""
var pack_slot: int = 0
var is_pack_minion: bool = false
var _pack_spawned: bool = false
var _steer_dir: Vector2 = Vector2.ZERO
var _orbit_sign: float = 1.0


func _physics_process(delta: float) -> void:
	if not active_statuses.is_empty() and state_machine != null and not state_machine.is_in(&"Dead"):
		tick_statuses(delta)
	_ai_cull_timer -= delta
	if _ai_cull_timer <= 0.0:
		_ai_cull_timer = AI_CULL_CHECK_STEP
		_update_distance_culling()
	if _ai_culled:
		return
	if _rig != null and _rig.has_method(&"tick_external_vfx"):
		_rig.call(&"tick_external_vfx", delta, velocity.length() > 14.0, false)


func _update_distance_culling() -> void:
	var is_boss_enemy: bool = data != null and data.is_boss
	if is_boss_enemy or not active_statuses.is_empty():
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
	var mode: ProcessMode = PROCESS_MODE_DISABLED if culled else PROCESS_MODE_INHERIT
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
	_update_hp_bar()
	if data != null and data.id == &"shroom" and not data.is_boss and not is_pack_minion:
		call_deferred(&"_spawn_shroom_pack_if_needed")


func _exit_tree() -> void:
	CombatDirector.release_all(self)
	_unregister_from_pack()
	clear_active_telegraph()
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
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


func get_body_visual_height() -> float:
	var sc: float = data.sprite_scale if data != null else 1.0
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		return _pixel_rig.get_visual_height() * sc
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
		_active_telegraph.cancel()
	_active_telegraph = null


func spawn_attack_telegraph(duration: float, is_chain: bool = false) -> void:
	clear_active_telegraph()
	if data == null or get_parent() == null:
		return
	if data.is_boss and not is_chain:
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
	if GameStateStore.ref != null and GameStateStore.ref.relaxed_mode:
		return false
	if data.is_boss and phase2:
		return true
	if data.id == &"golem":
		return _golem_pattern == &"punch"
	return data.id == &"slaver" or data.id == &"golemi"


func prepare_attack_pattern() -> void:
	if data == null:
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
	if data == null or data.ai_type != "ranged":
		return false
	if data.id == &"ember_slime":
		return _ember_pattern != &"tackle"
	if data.id == &"golem":
		return _golem_pattern != &"punch"
	return true


func get_attack_phase_duration() -> float:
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
	var resolved_skin: String = str(PIXEL_KIT_SKIN_UPGRADES.get(skin_name, skin_name))
	var meta_path: String = "res://assets/rig/%s/anim_meta.json" % resolved_skin
	if FileAccess.file_exists(meta_path):
		var pkr: PixelKitRig = PIXEL_KIT_RIG_SCENE.instantiate() as PixelKitRig
		if pkr != null:
			pkr.skin = resolved_skin
			pkr.scale = Vector2(sc, sc)
			pkr.position = Vector2(0.0, PIXEL_KIT_FEET_Y * sc)
			pkr.modulate = base_tint()
			add_child(pkr)
			_pixel_rig = pkr
			_rig = pkr
			var vh: float = pkr.get_visual_height() * sc
			if hp_bar_bg != null:
				hp_bar_bg.offset_top = -(vh + 10.0)
				hp_bar_bg.offset_bottom = -(vh + 6.0)
			var shadow: Node2D = get_node_or_null(^"Shadow") as Node2D
			if shadow != null:
				match pkr.get_build_id():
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
	var inst: Node2D = PLAYER_RIG_SCENE.instantiate() as Node2D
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
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, fps)
		sf.set_animation_loop(anim_name, loop)
		for col: int in frames_count:
			var at: AtlasTexture = AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(col * fsize.x, row * fsize.y, fsize.x, fsize.y)
			sf.add_frame(anim_name, at)
	return sf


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


func play_anim(anim_name: StringName) -> void:
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		_pixel_rig.face_vec(facing)
		var has_melee_wpn: bool = data != null and data.ai_type != "ranged" and not data.rig_weapon.is_empty()
		match anim_name:
			&"wind":
				_pixel_rig.playback_speed = 1.10 if phase2 else 1.0
				if data != null and data.ai_type == "ranged":
					if _pixel_rig.has_action("bow_shoot"):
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
					var wind_f: int = _rig_windup_peak_frame(next_act)
					_rig_windup_act = next_act
					_rig_windup_peak = wind_f
					_pixel_rig.play_until(next_act, wind_f)
			&"atk":
				var prev_wind_act: String = _rig_windup_act
				var prev_wind_peak: int = _rig_windup_peak
				_rig_windup_act = ""
				_rig_windup_peak = -1
				if data != null and data.ai_type == "ranged":
					_pixel_rig.playback_speed = 1.15 if phase2 else 1.0
					if _pixel_rig.has_action("bow_shoot"):
						_pixel_rig.play_from_frame("bow_shoot", 8)
					elif _pixel_rig.has_action("staff_cast"):
						_pixel_rig.play_from_frame("staff_cast", 8)
					else:
						_pixel_rig.restart("cross")
				else:
					var combo_arr: Array[String] = PIXEL_KIT_WEAPON_COMBO if has_melee_wpn else PIXEL_KIT_COMBO
					var step_idx: int = _rig_combo_step % combo_arr.size()
					var atk_act: String = combo_arr[step_idx]
					_rig_combo_step = (_rig_combo_step + 1) % combo_arr.size()
					_pixel_rig.playback_speed = 1.15 if phase2 else 1.0
					if prev_wind_act == atk_act and prev_wind_peak >= 0:
						# Lanjutkan mulus tepat dari puncak ancang-ancang tanpa balik ke frame 0!
						_pixel_rig.play_from_frame(atk_act, prev_wind_peak + 1)
					else:
						_pixel_rig.restart(atk_act)
					if has_melee_wpn and get_parent() != null and DisplayServer.get_name() != "headless":
						var accent_id: StringName = &"crystal_sword" if (data != null and data.id == &"samurai") else &"iron_sword"
						SlashVfx.spawn_weapon_accent(get_parent(), global_position + Vector2(0.0, -12.0), facing, step_idx + 1, "sword", accent_id)
			&"hurt":
				_rig_windup_act = ""
				_rig_windup_peak = -1
				_pixel_rig.playback_speed = 1.0
				_pixel_rig.play("idle")
				var sc_cur: float = data.sprite_scale if data != null else 1.0
				var base_pos: Vector2 = Vector2(0.0, PIXEL_KIT_FEET_Y * sc_cur)
				_pixel_rig.position = base_pos - facing.normalized() * 2.5
				if get_tree() != null:
					var tw_h: Tween = _pixel_rig.create_tween()
					tw_h.tween_property(_pixel_rig, "position", base_pos, 0.14)
			&"move":
				_rig_windup_act = ""
				_rig_windup_peak = -1
				_pixel_rig.playback_speed = 1.15 if phase2 else 1.0
				_pixel_rig.play("run" if phase2 else "walk")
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
	if active_statuses.is_empty() or hp <= 0 or (state_machine != null and state_machine.is_in(&"Dead")):
		if _status_vfx != null and is_instance_valid(_status_vfx):
			_status_vfx.clear_all()
		return
	if _status_vfx == null or not is_instance_valid(_status_vfx):
		_status_vfx = EnemyStatusVfx.new()
		add_child(_status_vfx)
	var body_h: float = 24.0
	var badge_y: float = -34.0
	var sc: float = data.sprite_scale if data != null else 1.0
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		body_h = _pixel_rig.get_visual_height() * sc
	elif _rig != null and is_instance_valid(_rig):
		body_h = 38.0 * sc
	elif data != null and data.id == &"golem":
		body_h = 104.0 * sc
	elif data != null:
		body_h = float(data.frame_size.y) * sc
	if hp_bar_bg != null:
		badge_y = minf(hp_bar_bg.offset_top - 8.0, -(body_h + 10.0))
	else:
		badge_y = -(body_h + 14.0)
	_status_vfx.sync_statuses(active_statuses, badge_y, body_h)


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
					notify_boss_hp(hp > 0)
				if get_parent() != null:
					DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -8.0), str(tdmg), sp["color"] as Color)
				ticks.append({"id": sid, "damage": tdmg})
				if hp <= 0 and state_machine != null and not state_machine.is_in(&"Dead"):
					active_statuses.clear()
					_status_tick_accum.clear()
					_sync_status_vfx()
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
	var atk_st: Dictionary = StatusEffects.enemy_attack_status(data.id)
	hitbox.status_effect = atk_st.get("id", &"") as StringName if not atk_st.is_empty() else &""
	hitbox.status_duration = float(atk_st.get("duration", 0.0)) if not atk_st.is_empty() else 0.0
	if data.id == &"golem":
		hitbox.position = Vector2(0.0, -22.0) + facing * 38.0
	else:
		hitbox.position = Vector2(0.0, -8.0) + facing * 14.0
	hitbox.set_active(enabled)


func fire_ranged_projectile() -> void:
	if data == null or get_parent() == null:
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
		var angles_w: PackedFloat32Array = PackedFloat32Array([-18.0, 0.0, 18.0]) if not phase2 else PackedFloat32Array([-32.0, -16.0, 0.0, 16.0, 32.0])
		for deg: float in angles_w:
			_spawn_single_projectile(
				base_dir.rotated(deg_to_rad(deg)),
				122.0 if phase2 else 112.0,
				effective_attack(),
				data.projectile_kind,
				data.projectile_color,
				1.75
			)
		return
	if data.is_boss and data.id == &"kryos":
		var angles_k: PackedFloat32Array = PackedFloat32Array([-16.0, 0.0, 16.0]) if not phase2 else PackedFloat32Array([-28.0, -14.0, 0.0, 14.0, 28.0])
		var k_kind: StringName = &"ice_shard" if data.projectile_kind == &"orb" else data.projectile_kind
		for deg_k: float in angles_k:
			_spawn_single_projectile(
				base_dir.rotated(deg_to_rad(deg_k)),
				156.0 if phase2 else 142.0,
				effective_attack(),
				k_kind,
				data.projectile_color,
				1.80
			)
		if phase2:
			trigger_aoe_burst(58.0, roundi(float(effective_attack()) * 0.85), Color(0.62, 0.92, 1.0, 0.85))
		return
	_spawn_single_projectile(
		base_dir,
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
	var spawn_y: float = -44.0 if p_kind == &"golem_rock" else -12.0
	if _pixel_rig != null:
		if data != null and data.id == &"witch":
			spawn_y = -20.0
		elif p_kind == &"arrow":
			spawn_y = -16.0
	var forward_off: float = 30.0 if p_kind == &"golem_rock" else 10.0
	proj.position = position + Vector2(0.0, spawn_y) + proj.direction * forward_off
	get_parent().add_child(proj)
	return proj


func spawn_boss_telegraph(duration: float) -> void:
	if data == null or not data.is_boss or get_parent() == null:
		return
	var dir: Vector2 = facing.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.RIGHT

	if data.id == &"golemk":
		SlashVfx.spawn_boss_telegraph(get_parent(), position, &"circle", dir, duration, {
			"radius": 66.0 if phase2 else 52.0,
			"fill_col": Color(0.95, 0.28, 0.16, 0.45),
			"border_col": Color(1.0, 0.46, 0.20, 0.95),
			"flash_col": Color(1.0, 0.96, 0.72, 1.0),
		})
	elif data.id == &"witch" or data.id == &"kryos":
		var is_ice: bool = data.id == &"kryos"
		SlashVfx.spawn_boss_telegraph(get_parent(), position, &"cone", dir, duration, {
			"half_rad": deg_to_rad(30.0 if phase2 else 20.0),
			"reach": 115.0,
			"inner_ring_rad": 58.0 if (is_ice and phase2) else 0.0,
			"fill_col": Color(0.16, 0.58, 0.96, 0.48) if is_ice else Color(0.80, 0.28, 0.96, 0.45),
			"border_col": Color(0.32, 0.80, 1.0, 0.96) if is_ice else Color(0.96, 0.56, 1.0, 0.95),
			"flash_col": Color(0.92, 0.98, 1.0, 1.0) if is_ice else Color(1.0, 0.94, 0.82, 1.0),
		})
	else:
		# Koridor terjang lurus piksel dengan panah >>> untuk bos melee (samurai, slaver_captain, golemk, squeen)
		var dash_len: float = maxf(48.0, data.lunge_speed * data.attack_sec + 18.0)
		SlashVfx.spawn_boss_telegraph(get_parent(), position, &"line", dir, duration, {
			"dash_len": dash_len,
			"half_width": 14.0,
			"fill_col": Color(0.95, 0.24, 0.18, 0.44),
			"border_col": Color(1.0, 0.40, 0.22, 0.95),
			"flash_col": Color(1.0, 0.95, 0.72, 1.0),
		})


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


func _on_hurtbox_hurt(incoming: Hitbox) -> void:
	if state_machine.is_in(&"Dead"):
		return
	var def_val: int = data.defense if data != null else 0
	var dmg: int = maxi(1, incoming.damage - int(float(def_val) * 0.5))
	var push_dir: Vector2 = (global_position - incoming.global_position).normalized()
	if push_dir.length_squared() < 0.01:
		push_dir = -facing
	var pl: Player = incoming.source as Player
	var w_type: String = incoming.weapon_type
	var elem_id: StringName = incoming.element_id
	if elem_id == &"" and incoming.status_effect != &"":
		elem_id = incoming.status_effect
	if w_type.is_empty() and pl != null and incoming == pl.melee_hitbox:
		var wpn: WeaponData = pl.current_weapon()
		var eq_empty: bool = GameStateStore.ref != null and GameStateStore.ref.equipped_weapon_id == &""
		w_type = "unarmed" if eq_empty else wpn.weapon_type
		if elem_id == &"" and not eq_empty and wpn.id == &"crystal_sword":
			elem_id = &"holy"
	apply_direct_damage(dmg, incoming.is_crit, push_dir * incoming.knockback, w_type, elem_id)
	if hp > 0 and incoming.status_effect != &"":
		apply_status(incoming.status_effect, incoming.status_duration)
	if pl != null:
		var heavy: bool = incoming.is_crit or pl.combo_step >= 3
		HitStop.apply(get_tree(), 0.07 if heavy else 0.045)
		pl.shake_camera(2.0 if heavy else 1.2, 0.08)
		if incoming == pl.melee_hitbox:
			pl.grant_melee_mp_on_hit(incoming.is_crit, global_position + Vector2(0.0, -10.0))


func apply_direct_damage(
	dmg: int,
	is_crit_hit: bool,
	knockback_vec: Vector2,
	weapon_type: String = "",
	element_id: StringName = &""
) -> void:
	if state_machine.is_in(&"Dead"):
		return
	if _golem_asleep or _golem_waking_t > 0.0:
		_golem_asleep = false
		_golem_waking_t = 0.0
	var effective_dmg: int = maxi(1, dmg)
	var was_punish: bool = is_punishable
	if was_punish:
		effective_dmg = maxi(effective_dmg + 1, roundi(float(effective_dmg) * 1.25))
		set_punishable(false)
	hp = maxi(0, hp - effective_dmg)
	_update_hp_bar()

	if data != null and data.is_boss:
		if not phase2 and hp > 0 and hp <= int(float(max_hp) * 0.5):
			phase2 = true
			_apply_visual_tint(base_tint())
			_sync_combat_fx()
			if get_parent() != null:
				EnemyCombatFx.spawn_phase2_enrage(get_parent(), global_position, data.id)
			var pl_boss: Player = find_player() as Player
			if pl_boss != null and is_instance_valid(pl_boss) and pl_boss.global_position.distance_to(global_position) <= 260.0:
				pl_boss.shake_camera(2.8, 0.16)
			if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
				AudioService.ref.play_sfx_id(&"boss_roar")
			if EventsBus.ref != null:
				EventsBus.ref.notification_requested.emit(tr("msg_boss_phase2") % tr(data.name_key))
		notify_boss_hp(hp > 0)

	var hit_dir: Vector2 = knockback_vec.normalized() if knockback_vec.length_squared() > 0.01 else -facing
	var show_crit: bool = is_crit_hit or was_punish
	var imp_y: float = -32.0 if (data != null and data.id == &"golem") else -10.0
	SlashVfx.spawn_impact(get_parent(), global_position + Vector2(0.0, imp_y), show_crit, hit_dir, weapon_type, element_id)
	_flash_white()
	_play_hit_recoil_post_motion(hit_dir, show_crit)
	if was_punish:
		var punish_y: float = (hp_bar_bg.offset_top + 10.0) if (hp_bar_bg != null and hp_bar_bg.visible) else -28.0
		DamageNumber.spawn_styled(get_parent(), global_position + Vector2(0.0, punish_y), "BALAS! %d" % effective_dmg, &"crit")
	elif is_crit_hit:
		DamageNumber.spawn_styled(get_parent(), global_position, str(effective_dmg), &"crit")
	else:
		DamageNumber.spawn(get_parent(), global_position, str(effective_dmg), Color.WHITE)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"crit" if show_crit else &"hit")

	pending_knockback = knockback_vec
	CombatDirector.release_token(self)
	release_pack_turn()
	if hp <= 0:
		CombatDirector.release_all(self)
		_unregister_from_pack()
		clear_active_telegraph()
		set_punishable(false)
		active_statuses.clear()
		_status_tick_accum.clear()
		_sync_status_vfx()
		_sync_combat_fx()
		state_machine.transition_to(&"Dead")
	else:
		propagate_group_alert()
		state_machine.transition_to(&"Hurt")


func _ensure_combat_material() -> ShaderMaterial:
	if _combat_mat == null:
		_combat_mat = ShaderMaterial.new()
		_combat_mat.shader = COMBAT_SHADER
	if sprite != null and is_instance_valid(sprite):
		sprite.material = _combat_mat
	if _pixel_rig != null and is_instance_valid(_pixel_rig):
		_pixel_rig.set_sprite_material(_combat_mat)
	return _combat_mat


func set_telegraph_glow(active: bool) -> void:
	var mat: ShaderMaterial = _ensure_combat_material()
	mat.set_shader_parameter(&"rim_amount", 0.95 if active else 0.0)
	if active:
		var is_water_shroom: bool = data != null and data.id == &"shroom" and not data.is_boss
		mat.set_shader_parameter(&"rim_color", Color(0.38, 0.90, 1.0, 1.0) if is_water_shroom else Color(1.0, 0.40, 0.18, 1.0))
	if _rig != null and _pixel_rig == null and is_instance_valid(_rig):
		_rig.modulate = Color(1.35, 0.72, 0.65, 1.0) if active else base_tint()


static func death_vfx_archetype(enemy_id: StringName) -> StringName:
	match enemy_id:
		&"shroom", &"plant", &"squeen":
			return &"slime"
		&"skel":
			return &"bone"
		&"ghost", &"witch":
			return &"spirit"
		&"golem", &"golemk", &"mimic":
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


## --- Gerombolan 4 Jamur Air & Koordinasi Serangan Bergantian ---

func trigger_shroom_water_vfx(phase: StringName) -> void:
	if data == null or data.id != &"shroom" or get_parent() == null:
		return
	var d: Vector2 = facing.normalized() if facing.length_squared() > 0.01 else Vector2.RIGHT
	SlashVfx.spawn_water_shroom_vfx(get_parent(), position, phase, d)


func _spawn_shroom_pack_if_needed() -> void:
	if _pack_spawned or is_pack_minion or not is_inside_tree():
		return
	if data == null or data.id != &"shroom" or data.is_boss:
		return
	var parent: Node = get_parent()
	if parent == null:
		return
	_pack_spawned = true

	var pid: StringName = StringName("shroom_pack_%d" % _next_pack_seq)
	_next_pack_seq += 1
	pack_id = pid
	pack_slot = 0

	var base_pos: Vector2 = position
	position = base_pos + SHROOM_PACK_OFFSETS[0]
	home_pos = global_position

	var members: Array[EnemyBase] = [self]
	var scene_res: PackedScene = ResourceLoader.load(ENEMY_BASE_SCENE_PATH) as PackedScene
	if scene_res != null:
		for i: int in range(1, SHROOM_PACK_SIZE):
			var sib: EnemyBase = scene_res.instantiate() as EnemyBase
			if sib == null:
				continue
			sib.name = "%s_Pack%d" % [name, i]
			sib.data = data
			sib.is_pack_minion = true
			sib.pack_id = pid
			sib.pack_slot = i
			sib.position = base_pos + SHROOM_PACK_OFFSETS[i]
			parent.add_child(sib)
			sib.home_pos = sib.global_position
			members.append(sib)

	_pack_states[pid] = {
		"members": members,
		"turn_idx": 0,
		"active": null,
		"next_ready_ms": 0,
	}


func _prune_pack_members(st: Dictionary) -> Array[EnemyBase]:
	var raw_members: Array = st.get("members", [])
	var alive: Array[EnemyBase] = []
	for m: Variant in raw_members:
		var eb: EnemyBase = m as EnemyBase
		if eb == null or not is_instance_valid(eb) or not eb.is_inside_tree():
			continue
		if eb.hp <= 0 or (eb.state_machine != null and eb.state_machine.is_in(&"Dead")):
			continue
		alive.append(eb)
	st["members"] = alive
	var active_eb: EnemyBase = st.get("active", null) as EnemyBase
	if active_eb != null and (not is_instance_valid(active_eb) or not alive.has(active_eb)):
		st["active"] = null
	if alive.is_empty():
		_pack_states.erase(pack_id)
	else:
		st["turn_idx"] = int(st.get("turn_idx", 0)) % alive.size()
	return alive


func _unregister_from_pack() -> void:
	if String(pack_id).is_empty() or not _pack_states.has(pack_id):
		return
	var st: Dictionary = _pack_states[pack_id]
	var was_active: bool = (st.get("active", null) == self)
	var raw_members: Array = st.get("members", [])
	raw_members.erase(self)
	st["members"] = raw_members
	if was_active:
		st["active"] = null
		st["next_ready_ms"] = Time.get_ticks_msec() + SHROOM_PACK_TURN_GAP_MS
	_prune_pack_members(st)


func has_pack_coordination() -> bool:
	return not String(pack_id).is_empty() and _pack_states.has(pack_id)


func get_pack_members() -> Array[EnemyBase]:
	if not has_pack_coordination():
		return []
	var st: Dictionary = _pack_states[pack_id]
	return _prune_pack_members(st)


func alert_pack_members() -> void:
	if not has_pack_coordination():
		return
	var alive: Array[EnemyBase] = get_pack_members()
	for eb: EnemyBase in alive:
		if eb == self or eb.state_machine == null:
			continue
		if eb.state_machine.is_in(&"Idle") or eb.state_machine.is_in(&"Patrol"):
			eb.state_machine.transition_to(&"Chase")


func can_start_pack_attack() -> bool:
	if not has_pack_coordination():
		return true
	var st: Dictionary = _pack_states[pack_id]
	var alive: Array[EnemyBase] = _prune_pack_members(st)
	if alive.is_empty():
		return true
	var active_eb: EnemyBase = st.get("active", null) as EnemyBase
	if active_eb != null and active_eb != self:
		return false
	if Time.get_ticks_msec() < int(st.get("next_ready_ms", 0)):
		return false
	var idx: int = int(st.get("turn_idx", 0)) % alive.size()
	if alive[idx] == self:
		return true
	# Jika pemegang giliran saat ini jauh dari pemain, geser giliran agar gerombolan tidak macet
	var pl: Node2D = find_player()
	if pl != null and is_instance_valid(pl) and data != null:
		var holder: EnemyBase = alive[idx]
		var max_wait_dist: float = data.attack_range * 1.75
		if holder.global_position.distance_to(pl.global_position) > max_wait_dist:
			var self_idx: int = alive.find(self)
			if self_idx >= 0:
				st["turn_idx"] = self_idx
				return true
	return false


func claim_pack_turn() -> bool:
	if not has_pack_coordination():
		return true
	var st: Dictionary = _pack_states[pack_id]
	var alive: Array[EnemyBase] = _prune_pack_members(st)
	if alive.is_empty():
		return true
	var active_eb: EnemyBase = st.get("active", null) as EnemyBase
	if active_eb != null and active_eb != self:
		return false
	st["active"] = self
	var self_idx: int = alive.find(self)
	if self_idx >= 0:
		st["turn_idx"] = self_idx
	alert_pack_members()
	return true


func release_pack_turn() -> void:
	if not has_pack_coordination():
		return
	var st: Dictionary = _pack_states[pack_id]
	if st.get("active", null) != self:
		return
	st["active"] = null
	var alive: Array[EnemyBase] = _prune_pack_members(st)
	if not alive.is_empty():
		var cur_idx: int = alive.find(self)
		var next_idx: int = (cur_idx + 1) % alive.size() if cur_idx >= 0 else (int(st.get("turn_idx", 0)) + 1) % alive.size()
		st["turn_idx"] = next_idx
		st["next_ready_ms"] = Time.get_ticks_msec() + SHROOM_PACK_TURN_GAP_MS


func get_pack_wait_velocity(player_pos: Vector2) -> Vector2:
	var spd: float = effective_speed()
	if spd <= 0.0:
		return Vector2.ZERO
	var from_player: Vector2 = global_position - player_pos
	var dist: float = from_player.length()
	var radial: Vector2 = from_player / maxf(dist, 0.01)
	var ideal_dist: float = (data.attack_range * 1.15) if data != null else 54.0
	var vel: Vector2 = Vector2.ZERO
	if dist < ideal_dist - 8.0:
		vel += radial * spd * 0.65
	elif dist > ideal_dist + 10.0:
		vel -= radial * spd * 0.75
	# Mengitari perlahan sesuai slot gerombolan sambil menunggu giliran seruduk
	var orbit_sign: float = 1.0 if (pack_slot % 2 == 0) else -1.0
	var tangent: Vector2 = Vector2(-radial.y, radial.x) * orbit_sign
	vel += tangent * spd * 0.42
	# Pisahkan sedikit antar-jamur dalam gerombolan agar tidak menumpuk di 1 piksel
	var sep: Vector2 = Vector2.ZERO
	for eb: EnemyBase in get_pack_members():
		if eb == self:
			continue
		var diff: Vector2 = global_position - eb.global_position
		var d_sib: float = diff.length()
		if d_sib > 0.01 and d_sib < 24.0:
			sep += (diff / d_sib) * ((24.0 - d_sib) / 24.0) * spd * 1.15
	vel += sep
	if vel.length() > spd * 0.85:
		vel = vel.normalized() * spd * 0.85
	return vel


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
	alert_pack_members()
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


func _flash_white() -> void:
	if get_tree() == null:
		return
	var mat: ShaderMaterial = _ensure_combat_material()
	mat.set_shader_parameter(&"flash_amount", 1.0)
	if _rig != null and _pixel_rig == null and is_instance_valid(_rig) and _rig.has_method(&"flash_white"):
		_rig.call(&"flash_white", _rig)
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_interval(0.055)
	_flash_tween.tween_method(_set_shader_flash, 1.0, 0.0, 0.06)


## Post-motion benturan terarah (squash-stretch searah vektor tebasan + pantulan pegas ala Dimraeth).
func _play_hit_recoil_post_motion(hit_dir: Vector2, is_heavy: bool) -> void:
	if get_tree() == null or sprite == null or not is_instance_valid(sprite):
		return
	if _recoil_tween != null and _recoil_tween.is_valid():
		_recoil_tween.kill()
	var base_sc: Vector2 = sprite.scale
	var mag_x: float = absf(base_sc.x) if absf(base_sc.x) > 0.01 else 1.0
	var mag_y: float = absf(base_sc.y) if absf(base_sc.y) > 0.01 else 1.0
	var sx_sign: float = -1.0 if base_sc.x < 0.0 else 1.0
	var sy_sign: float = -1.0 if base_sc.y < 0.0 else 1.0
	var horiz: bool = absf(hit_dir.x) >= absf(hit_dir.y)
	var sq_a: float = 0.78 if is_heavy else 0.84
	var st_a: float = 1.24 if is_heavy else 1.16
	var squash_v: Vector2 = Vector2(
		sx_sign * mag_x * (sq_a if horiz else st_a),
		sy_sign * mag_y * (st_a if horiz else sq_a)
	)
	var rebound_v: Vector2 = Vector2(
		sx_sign * mag_x * (1.10 if horiz else 0.92),
		sy_sign * mag_y * (0.92 if horiz else 1.10)
	)
	var rest_v: Vector2 = Vector2(sx_sign * mag_x, sy_sign * mag_y)
	sprite.scale = squash_v
	_recoil_tween = create_tween()
	_recoil_tween.tween_property(sprite, ^"scale", rebound_v, 0.075).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_recoil_tween.tween_property(sprite, ^"scale", rest_v, 0.085).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

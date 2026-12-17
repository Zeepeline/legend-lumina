class_name ArenaTrialController
extends Node

const ENEMY_SCENE_PATH: String = "res://systems/enemies/enemy_base.tscn"
const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const ENEMY_BANDIT: EnemyData = preload("res://data/enemies/slaver.tres")
const ENEMY_ARCHER: EnemyData = preload("res://data/enemies/bandit_archer.tres")
const ENEMY_BANDIT_BRUTE: EnemyData = preload("res://data/enemies/bandit_brute.tres")
const ENEMY_BRUTE_KNIGHT: EnemyData = preload("res://data/enemies/brute_knight.tres")
const ENEMY_SKEL: EnemyData = preload("res://data/enemies/skel.tres")
const ENEMY_GOLEM: EnemyData = preload("res://data/enemies/golem.tres")
const ENEMY_GOLEMI: EnemyData = preload("res://data/enemies/golemi.tres")
const ENEMY_WISP: EnemyData = preload("res://data/enemies/wisp.tres")
const ENEMY_BANDIT_CAPT: EnemyData = preload("res://data/enemies/slaver_captain.tres")
const ENEMY_SAMURAI: EnemyData = preload("res://data/enemies/samurai.tres")

static var ref: ArenaTrialController = null

var _trial_active: bool = false
var _trial_tier: int = 0
var _spawned_enemies: Array[EnemyBase] = []
var _check_delay: float = 0.25
var _elapsed_sec: float = 0.0


static func rank_title_for(wins: int, best_tier: int) -> String:
	if best_tier >= 4 and wins >= 4:
		return "Mahajawara Lumina"
	if best_tier >= 3 and wins >= 3:
		return "Jawara Lumina"
	if best_tier >= 2 or wins >= 2:
		return "Juara Distrik"
	if wins >= 1:
		return "Petarung Bawah"
	return "Pendatang Baru"


static func is_tier4_unlocked(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	if int(gs.get_flag(&"arena_best_tier", 0)) >= 3:
		return true
	var boss_count: int = 0
	for bflag: String in ["boss_slaver_captain", "boss_golemk", "boss_witch", "boss_kryos", "boss_squeen", "boss_samurai"]:
		if bool(gs.flags.get(bflag, false)):
			boss_count += 1
	return boss_count >= 2


static func format_best_time(sec: float) -> String:
	if not is_finite(sec) or sec <= 0.0:
		return "-"
	return "%.1f dtk" % sec


func is_trial_active() -> bool:
	return _trial_active


func get_trial_tier() -> int:
	return _trial_tier


func register_trial_enemy(enemy: EnemyBase) -> void:
	if _trial_active and enemy != null and is_instance_valid(enemy) and not _spawned_enemies.has(enemy):
		_spawned_enemies.append(enemy)


func _enter_tree() -> void:
	ref = self


func _ready() -> void:
	if EventsBus.ref != null and not EventsBus.ref.player_died.is_connected(_on_player_died):
		EventsBus.ref.player_died.connect(_on_player_died)
	call_deferred(&"_init_trial_if_needed")


func _exit_tree() -> void:
	HitStop.cancel()
	if ref == self:
		ref = null
	if EventsBus.ref != null and EventsBus.ref.player_died.is_connected(_on_player_died):
		EventsBus.ref.player_died.disconnect(_on_player_died)


func _on_player_died() -> void:
	_trial_active = false
	HitStop.cancel()


func _clear_static_enemies() -> void:
	var map_root: Node = get_parent()
	if map_root == null:
		return
	var ysorted: Node2D = map_root.get_node_or_null(^"YSorted") as Node2D
	if ysorted == null:
		ysorted = map_root as Node2D
	if ysorted == null:
		return
	for child: Node in ysorted.get_children():
		if child is EnemyBase and not _spawned_enemies.has(child):
			child.queue_free()


func _init_trial_if_needed() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var requested_tier: int = int(gs.get_flag(&"arena_trial_pending", 0))
	if requested_tier <= 0:
		_clear_static_enemies()
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Gelanggang sedang sepi. Daftar lewat Papan Gelanggang atau Pengawas di luar.")
		return
	gs.set_flag(&"arena_trial_pending", 0)
	var tier: int = clampi(requested_tier, 1, 4)
	start_trial(tier)


func start_trial(tier: int) -> void:
	HitStop.cancel()
	var map_root: Node = get_parent()
	if map_root == null:
		return
	var ysorted: Node2D = map_root.get_node_or_null(^"YSorted") as Node2D
	if ysorted == null:
		ysorted = map_root as Node2D
	if ysorted == null:
		return

	# Bersihkan sisa musuh statis jika pemain masuk ke mode tantangan khusus
	for child: Node in ysorted.get_children():
		if child is EnemyBase and not _spawned_enemies.has(child):
			child.queue_free()

	_spawned_enemies.clear()
	_trial_tier = clampi(tier, 1, 4)
	_trial_active = false
	_check_delay = 0.25
	_elapsed_sec = 0.0

	var wave_specs: Array[Array] = []
	match _trial_tier:
		1:
			wave_specs = [
				[ENEMY_BANDIT, Vector2(150, 168), 1.0],
				[ENEMY_BANDIT, Vector2(298, 168), 1.0],
				[ENEMY_ARCHER, Vector2(224, 128), 1.0],
			]
		2:
			wave_specs = [
				[ENEMY_ARCHER, Vector2(148, 166), 1.15],
				[ENEMY_GOLEM, Vector2(300, 166), 1.05],
				[ENEMY_BANDIT_BRUTE, Vector2(224, 126), 1.05],
			]
		3:
			wave_specs = [
				[ENEMY_BRUTE_KNIGHT, Vector2(146, 168), 1.0],
				[ENEMY_SKEL, Vector2(302, 168), 1.25],
				[ENEMY_BANDIT_CAPT, Vector2(224, 126), 0.85],
			]
		_:
			wave_specs = [
				[ENEMY_GOLEMI, Vector2(142, 170), 1.25],
				[ENEMY_WISP, Vector2(306, 170), 1.35],
				[ENEMY_ARCHER, Vector2(168, 126), 1.30],
				[ENEMY_SAMURAI, Vector2(280, 126), 0.90],
			]

	var enemy_ps: PackedScene = ENEMY_SCENE
	if enemy_ps == null:
		return
	for spec: Array in wave_specs:
		var base_res: EnemyData = spec[0] as EnemyData
		if base_res == null:
			continue
		var pos: Vector2 = spec[1] as Vector2
		var hp_mult: float = float(spec[2])
		var dup: EnemyData = base_res.duplicate() as EnemyData
		if dup == null:
			continue
		# Sengaja non-bos di Arena: mencegah alih Boss HUD/BGM, bypass token CombatDirector
		# pada gelombang 3-4 musuh, serta penulisan boss_flag cerita. (wind_blade samurai di
		# enemy_base.gd terikat data.is_boss, sehingga aman tetap dinonaktifkan di Arena.)
		dup.is_boss = false
		dup.boss_flag = &""
		dup.max_hp = maxi(40, roundi(float(base_res.max_hp) * hp_mult))
		# EXP per musuh 35% (monotonik lintas tier: Tier 2 bandit_brute 20 < Tier 3 brute_knight 25).
		dup.exp_reward = maxi(8, roundi(float(base_res.exp_reward) * 0.35))
		dup.gold_min = 4
		dup.gold_max = 8
		var inst: EnemyBase = enemy_ps.instantiate() as EnemyBase
		if inst == null:
			continue
		inst.position = pos
		inst.data = dup
		ysorted.add_child(inst)
		_spawned_enemies.append(inst)

	if _spawned_enemies.is_empty():
		return
	_trial_active = true
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(_start_announcement(_trial_tier))


func _physics_process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if not _trial_active or _spawned_enemies.is_empty():
		return
	_elapsed_sec += delta
	if _check_delay > 0.0:
		_check_delay -= delta
		return
	var alive_count: int = 0
	for enemy: EnemyBase in _spawned_enemies:
		if is_instance_valid(enemy) and enemy.hp > 0:
			alive_count += 1
	if alive_count == 0:
		_complete_trial()


func _complete_trial() -> void:
	_trial_active = false
	HitStop.cancel()
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var gold_rw: int = 110
	var exp_rw: int = 90
	var bonus_item: StringName = &""
	var bonus_qty: int = 1
	match _trial_tier:
		2:
			gold_rw = 220
			exp_rw = 180
			bonus_item = &"hi_potion"
		3:
			gold_rw = 380
			exp_rw = 300
			bonus_item = &"shard"
		4:
			gold_rw = 550
			exp_rw = 420
			bonus_item = &"shard"
			bonus_qty = 2
	var daily_full_key: StringName = StringName("arena_daily_full_day_%d" % _trial_tier)
	var claimed_day: int = int(gs.get_flag(daily_full_key, 0))
	var already_claimed_today: bool = claimed_day == gs.world_day
	var gold_note: String = ""
	if already_claimed_today:
		gold_rw = maxi(10, roundi(float(gold_rw) * 0.25))
		gold_note = " (25% ulang harian)"
		bonus_item = &""
		bonus_qty = 0
	else:
		gs.set_flag(daily_full_key, gs.world_day)
	var levels_gained: int = gs.grant_rewards(exp_rw, gold_rw)
	if not already_claimed_today and bonus_item != &"" and bonus_qty > 0:
		gs.add_item(bonus_item, bonus_qty)
	var wins: int = int(gs.get_flag(&"arena_wins", 0)) + 1
	gs.set_flag(&"arena_wins", wins)
	var prev_best_tier: int = int(gs.get_flag(&"arena_best_tier", 0))
	if _trial_tier > prev_best_tier:
		gs.set_flag(&"arena_best_tier", _trial_tier)
	var t_key: StringName = StringName("arena_best_time_t%d" % _trial_tier)
	var raw_prev_time: float = float(gs.get_flag(t_key, 0.0))
	var prev_time: float = raw_prev_time if is_finite(raw_prev_time) and raw_prev_time > 0.0 else 0.0
	var safe_elapsed: float = _elapsed_sec if is_finite(_elapsed_sec) and _elapsed_sec > 0.0 else 0.1
	var cur_time: float = maxf(0.1, safe_elapsed)
	if prev_time <= 0.0 or cur_time < prev_time:
		gs.set_flag(t_key, cur_time)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		var bonus_txt: String = ""
		if bonus_item != &"":
			bonus_txt = ", %s" % ItemDatabase.display_name(bonus_item)
			if bonus_qty > 1:
				bonus_txt += " x%d" % bonus_qty
		EventsBus.ref.notification_requested.emit(
			"Uji %s tuntas (%.1f dtk). +%d G%s, +%d EXP%s. Gelar: %s" % [
				_tier_title(_trial_tier),
				cur_time,
				gold_rw,
				gold_note,
				exp_rw,
				bonus_txt,
				rank_title_for(wins, maxi(prev_best_tier, _trial_tier)),
			]
		)
		if levels_gained > 0:
			EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)


## Pengumuman pembuka gaya tradisi uji ketangkasan Balai Pemburu & prajurit (membumi, tanpa pujian berlebihan).
func _start_announcement(tier: int) -> String:
	var title: String = _tier_title(tier)
	match tier:
		2:
			return "Uji %s dimulai. Lawan lebih liat, baca geraknya dulu." % title
		3:
			return "Uji %s dimulai. Para pemburu senior menonton dari pagar." % title
		4:
			return "Uji %s dimulai. Sedikit peserta yang bertahan sampai babak ini." % title
		_:
			return "Pengawas mengangkat bendera: Uji %s dimulai. Jaga napas." % title


func _tier_title(tier: int) -> String:
	var key: String = "ui_arena_tier_1"
	var fallback: String = "Kelas Perunggu"
	match tier:
		2:
			key = "ui_arena_tier_2"
			fallback = "Kelas Perak"
		3:
			key = "ui_arena_tier_3"
			fallback = "Kelas Juara"
		4:
			key = "ui_arena_tier_4"
			fallback = "Kelas Mahajawara"
	var translated: String = tr(key).strip_edges()
	if translated.is_empty() or translated == key or translated.begins_with("ui_arena_tier_"):
		return fallback
	return translated

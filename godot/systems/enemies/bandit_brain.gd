extends "res://systems/enemies/pack_brain.gd"
## Otak regu bandit: golok, pemanah, dan kapten berbagi satu rencana. Mereka mengepung, memberi ruang
## pada pemanah, menipu pemain yang suka berguling, memancing, dan menyergap saat pemain minum.
## Yang dibaca hanya hal yang terlihat di layar: gulingan, tebasan, dan isi botol yang berkurang.

const GOLOK: StringName = &"slaver"
const ARCHER: StringName = &"bandit_archer"
const CAPTAIN: StringName = &"slaver_captain"
const BRUTE: StringName = &"bandit_brute"
const BRUTE_KNIGHT: StringName = &"brute_knight"
const IDS: Array[StringName] = [GOLOK, ARCHER, CAPTAIN, BRUTE, BRUTE_KNIGHT]
const ARCHER_DATA: String = "res://data/enemies/bandit_archer.tres"
const GOLOK_DATA: String = "res://data/enemies/slaver.tres"
const BRUTE_DATA: String = "res://data/enemies/bandit_brute.tres"
const BRUTE_KNIGHT_DATA: String = "res://data/enemies/brute_knight.tres"
const WILD: Array[StringName] = [&"forest", &"deepwood", &"road", &"meadow", &"river"]
const JOIN_RANGE: float = 240.0
const CAMP_RANGE: float = 270.0
const FRIEND_HP: float = 0.8
const LANE: float = 13.0
const WATCH: float = 78.0
const SLAM_RADIUS: float = 48.0
const RUSH_SPEED: float = 235.0
const RUSH_SEC: float = 0.75
const STUN_SEC: float = 2.4
const RAISE_HP: float = 0.45
const FLEE_AT: float = 28.0
const CALL: Dictionary = {
	&"kepung": "bandit_say_surround", &"panah": "bandit_say_shoot", &"tunggu": "bandit_say_wait",
	&"umpan": "bandit_say_lure", &"minum": "bandit_say_drink",
}
const ACTS: Dictionary = {
	&"tebas": {"active": 0.24, "recover": 0.5, "ranged": false, "power": 0.85, "push": 150.0, "lunge": 150.0},
	&"palu": {"active": 0.28, "recover": 0.62, "ranged": false, "power": 1.15, "push": 240.0, "lunge": 155.0, "rig": "chop", "peak": 5},
	&"tebas_besar": {"active": 0.28, "recover": 0.62, "ranged": false, "power": 1.2, "push": 260.0, "lunge": 165.0, "rig": "chop", "peak": 5},
	&"palsu": {"active": 0.1, "recover": 0.1, "ranged": false, "fake": true},
	&"tendang": {"active": 0.24, "recover": 0.5, "ranged": false, "power": 0.4, "push": 330.0, "lunge": 185.0, "rig": "kick", "peak": 5},
	&"panah": {"active": 0.3, "recover": 0.4, "ranged": true, "power": 0.85},
	&"hantam": {"active": 0.4, "recover": 0.5, "ranged": true, "power": 1.2, "rig": "chop", "peak": 5},
	&"terjang": {"active": RUSH_SEC, "recover": 0.55, "ranged": false, "power": 1.0, "push": 330.0, "lunge": RUSH_SPEED, "rig": "cross", "peak": 4},
	&"bangun": {"active": 0.3, "recover": 0.3, "ranged": true, "rig": "windup", "peak": 8},
}
## Pemetaan klip rig V2 untuk aksi yang memakai nama animasi legacy non-V2.
const V2_RIG_OVERRIDES: Dictionary = {
	&"tendang": {"rig": "angry_stomp", "peak": 4},
	&"bangun": {"rig": "cast", "peak": 4},
}

var mind: Dictionary = {}
var habit: Dictionary = {"roll": 0.0, "spam": 0.0} # dua kebiasaan pemain; luntur sendiri
var squad: Dictionary = {"k": &"", "t": 0.0}
var raised: bool = false

var _camp: Vector2 = Vector2.ZERO
var _next: float = 1.1
var _last: StringName = &""
var _since_lure: float = 4.0
var _since_arrow: float = 1.0
var _since_hit: float = 9.0
var _swing_gap: float = 0.0
var _clock: float = 0.0
var _head: Vector2 = Vector2.ZERO
var _last_at: Vector2 = Vector2.INF
var _was_rolling: bool = false
var _was_swinging: bool = false
var _rolls: int = 0
var _flask: int = -1
var _kneelers: Array[Node] = []
var _arrows: Array[Node] = []


# ---------- MEMBENTUK REGU ----------

## Kumpulkan bandit di sekitar `host`. null = terlalu sedikit untuk bekerja sama, pakai AI biasa.
static func muster(host: EnemyBase) -> RefCounted:
	var parent: Node = host.get_parent()
	if parent == null or host.has_meta(&"ch1b_raid_slaver") or _in_training(host):
		return null
	var found: Array[EnemyBase] = [host]
	var index: int = 0
	while index < found.size():
		for child: Node in parent.get_children():
			var e: EnemyBase = child as EnemyBase
			if e == null or found.has(e) or e.data == null or e.data.id not in IDS or e.hp <= 0 or e.pack_brain != null or e.has_meta(&"ch1b_raid_slaver"):
				continue
			if e.global_position.distance_to(found[index].global_position) <= JOIN_RANGE:
				found.append(e)
		index += 1
	var melees: int = found.filter(func(e: EnemyBase) -> bool: return _is_frontliner(e)).size()
	if melees == 0:
		return null
	var has_golok: bool = found.any(func(e: EnemyBase) -> bool: return e.data.id == GOLOK)
	if not found.any(func(e: EnemyBase) -> bool: return e.data.id == CAPTAIN) and has_golok and host.pack_limit != 1 and _in_wild(host) and not _in_arena_trial():
		for i: int in maxi(0, 2 - melees):
			_recruit(found, GOLOK_DATA)
		if not found.any(func(e: EnemyBase) -> bool: return e.data.id == ARCHER):
			_recruit(found, ARCHER_DATA)
	if found.size() < 2:
		return null
	var brain: RefCounted = new()
	for e: EnemyBase in found:
		brain._join(e)
	brain._seal()
	return brain


static func _in_training(host: Node) -> bool:
	var node: Node = host.get_parent()
	while node != null:
		if node.scene_file_path.contains("training_glade"):
			return true
		node = node.get_parent()
	return false


static func _in_wild(host: Node2D) -> bool:
	var node: Node = host.get_parent()
	while node != null and node.name != &"Chunks":
		node = node.get_parent()
	return node != null and WorldLayout.region_at(host.global_position) in WILD


static func _in_arena_trial() -> bool:
	return ArenaTrialController.ref != null and is_instance_valid(ArenaTrialController.ref) and ArenaTrialController.ref.is_trial_active()


## Teman tambahan: lebih rapuh dan hadiahnya separuh, supaya satu titik tidak jadi ladang EXP.
static func _recruit(found: Array[EnemyBase], path: String) -> void:
	var host: EnemyBase = found[0]
	var spot: Vector2 = _free_spot(host, found)
	if not spot.is_finite():
		return
	var kin: EnemyBase = _make(path, FRIEND_HP, 0.5)
	kin.name = "%s_Regu%d" % [host.name, found.size()]
	kin.position = (host.get_parent() as Node2D).to_local(spot) if host.get_parent() is Node2D else spot
	host.get_parent().add_child(kin)
	found.append(kin)


static func _make(path: String, hp_scale: float, reward: float) -> EnemyBase:
	var kin: EnemyBase = (ResourceLoader.load(ENEMY_SCENE_PATH) as PackedScene).instantiate() as EnemyBase
	kin.data = (ResourceLoader.load(path) as EnemyData).duplicate() as EnemyData
	kin.data.max_hp = maxi(1, roundi(float(kin.data.max_hp) * hp_scale))
	kin.data.exp_reward = roundi(float(kin.data.exp_reward) * reward)
	kin.data.gold_min = roundi(float(kin.data.gold_min) * reward)
	kin.data.gold_max = roundi(float(kin.data.gold_max) * reward)
	kin.data.drop_chance *= reward
	return kin


static func _free_spot(host: EnemyBase, found: Array[EnemyBase]) -> Vector2:
	var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 11.0
	query.shape = shape
	query.collision_mask = 137
	for gap: float in [40.0, 56.0]:
		for i: int in 8:
			var at: Vector2 = host.global_position + Vector2.from_angle(TAU * float(i) / 8.0 + 0.4) * gap
			if found.any(func(e: EnemyBase) -> bool: return e.global_position.distance_to(at) < 24.0):
				continue
			query.transform = Transform2D(0.0, at)
			if not PlayerWaterNav.is_point_in_water(host, at) and host.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty() and _clear(host, host.global_position, at):
				return at
	return Vector2.INF


func _join(e: EnemyBase) -> void:
	super(e)
	var init_cool: float = 3.2 if e.data.id == CAPTAIN else (1.5 if e.data.id == BRUTE_KNIGHT else (1.4 if e.data.id == BRUTE else 0.6))
	mind[e.get_instance_id()] = {
		"cool": init_cool, "nerve": 100.0, "poke": 0, "mode": &"", "mode_t": 0.0, "wind_t": 0.0,
		"slot": Vector2.INF, "pace": 60.0, "stop": 4.0, "want": false, "warn": -9.0, "pick": 0.0, "to": Vector2.INF, "did": false, "goal": Vector2.ZERO, "shout": -9.0,
	}


func _seal() -> void:
	leader = members[0]
	for e: EnemyBase in members:
		_camp += e.home_pos / float(members.size())
		if e.data.id == CAPTAIN:
			leader = e
		elif e.data.id == BRUTE_KNIGHT and leader.data.id != CAPTAIN:
			leader = e
		elif e.data.id == BRUTE and leader.data.id not in [CAPTAIN, BRUTE_KNIGHT]:
			leader = e


# ---------- SIAPA SAJA ----------

static func _is_frontliner(e: EnemyBase) -> bool:
	return e != null and e.data != null and (e.data.id == GOLOK or e.data.id == BRUTE or e.data.id == BRUTE_KNIGHT)


static func _uses_v2_rig(e: EnemyBase) -> bool:
	return e != null and e._pixel_rig != null and is_instance_valid(e._pixel_rig) and e._pixel_rig.use_v2_visual


static func _base_move_speed(e: EnemyBase) -> float:
	return maxf(1.0, e.data.move_speed if e != null and e.data != null else (e.effective_speed() if e != null else 40.0))


func _m(e: EnemyBase) -> Dictionary:
	return mind[e.get_instance_id()]


func _goloks() -> Array[EnemyBase]:
	return living().filter(_is_frontliner)


func _one(id: StringName) -> EnemyBase:
	for e: EnemyBase in living():
		if e.data.id == id:
			return e
	return null


func _free(e: EnemyBase) -> bool:
	return is_instance_valid(e) and members.has(e) and e.state_machine.is_in(&"Chase") and _m(e)["mode"] == &"" and Engine.get_physics_frames() - int(_seen_frame.get(e.get_instance_id(), -99)) <= 2


## Selama kapten tegak, tidak ada yang berani kabur.
func led() -> bool:
	var cap: EnemyBase = _one(CAPTAIN)
	return cap != null and _m(cap)["mode"] != &"pusing" and cap.hp > int(float(cap.max_hp) * 0.35)


func _voice(e: EnemyBase) -> EnemyBase:
	return _one(CAPTAIN) if led() else e


func _winding(e: EnemyBase) -> bool:
	return e.state_machine.is_in(&"Windup") and not e.strike.has("fake")


## Paling banyak dua serangan dekat sekaligus, termasuk kapten.
func full() -> bool:
	var count: int = 0
	for e: EnemyBase in living():
		if (_winding(e) or e.state_machine.is_in(&"Attack")) and e.strike.get("act", &"") not in [&"panah", &"bangun"]:
			count += 1
	return count >= 2


static func _clear(e: EnemyBase, from: Vector2, to: Vector2) -> bool:
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from + Vector2(0, -8), to + Vector2(0, -8), AIContextSteering.WORLD_ONLY_MASK)
	query.collide_with_areas = false
	return e.get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func friend_in(e: EnemyBase, from: Vector2, to: Vector2) -> EnemyBase:
	for o: EnemyBase in living():
		if o != e and Geometry2D.get_closest_point_to_segment(o.global_position, from, to).distance_to(o.global_position) < LANE:
			return o
	return null


func shout(e: EnemyBase, key: String) -> void:
	if e == null or DisplayServer.get_name() == "headless" or _clock - float(_m(e)["shout"]) < 0.8:
		return
	_m(e)["shout"] = _clock
	var bubble: NpcChatBubble = e.get_node_or_null(^"Teriak") as NpcChatBubble
	if bubble == null:
		bubble = NpcChatBubble.new()
		bubble.name = "Teriak"
		bubble.position = Vector2(0.0, -e.get_body_visual_height() - 14.0)
		e.add_child(bubble)
	bubble.show_message(e.tr(key), &"", 1.5)


# ---------- NYALI ----------

func _scare(e: EnemyBase, amount: float) -> void:
	_m(e)["nerve"] = clampf(float(_m(e)["nerve"]) - amount, 0.0, 100.0)


func _nerves(delta: float) -> void:
	var brave: bool = led()
	for e: EnemyBase in living():
		if e.data.id == CAPTAIN or e.data.id == BRUTE_KNIGHT:
			continue
		var m: Dictionary = _m(e)
		if brave:
			m["nerve"] = maxf(float(m["nerve"]), 35.0)
		if _since_hit > 3.0:
			m["nerve"] = minf(100.0, float(m["nerve"]) + delta * 2.0)
		if float(m["nerve"]) < FLEE_AT and _free(e):
			shout(e, "bandit_say_mercy")
			e.yield_mode = &"flee"
			e.hp = 0
			e._update_hp_bar()
			remove(e, true)
			e.state_machine.transition_to(&"Dead")


func remove(e: EnemyBase, died: bool) -> void:
	if not members.has(e):
		return
	telegraph_over(e)
	if died and e.yield_mode == &"" and e.data.id != BRUTE_KNIGHT:
		shout(e, "bandit_say_yield")
		if not _in_arena_trial():
			_kneelers.append(e)
			e.yield_hold = _may_rise
	var role: StringName = e.data.id
	var fled: bool = e.yield_mode == &"flee"
	members.erase(e)
	e.pack_brain = null
	for table: Dictionary in [_seen_frame, _dirs, _think, mind]:
		table.erase(e.get_instance_id())
	var left: Array[EnemyBase] = living()
	if e == leader:
		leader = null if left.is_empty() else left[0]
	if not died:
		return
	_cancel()
	for o: EnemyBase in left:
		var scare_amt: float = 14.0 if fled else (75.0 if role == CAPTAIN else (50.0 if role == BRUTE_KNIGHT else (42.0 if role == BRUTE else (34.0 if role == ARCHER else 30.0))))
		_scare(o, scare_amt)


## Yang berlutut menunggu selama kapten masih bisa membangunkannya (dinonaktifkan saat uji Gelanggang).
func _may_rise() -> bool:
	return not _in_arena_trial() and not raised and _one(CAPTAIN) != null


func ignores_leash(e: EnemyBase) -> bool:
	var player: Node2D = e.find_player()
	return player != null and player.global_position.distance_to(_camp) < CAMP_RANGE


# ---------- KENA PUKUL ----------

## Pemain menebas terus-menerus: golok melompat mundur lalu menendang.
func evades(e: EnemyBase, from: Vector2) -> bool:
	var m: Dictionary = _m(e)
	if e.data.id != GOLOK or float(habit["spam"]) <= 2.15 or m["mode"] != &"" or _calm() or e.state_machine.is_in(&"Attack") or full():
		return m["mode"] == &"hindar"
	habit["spam"] = 0.0
	m["mode"] = &"hindar"
	m["mode_t"] = 0.0
	var away: Vector2 = from.normalized() if from.length_squared() > 0.01 else -e.facing
	m["goal"] = away * 190.0
	stats["plans"][&"tendang"] = int(stats["plans"].get(&"tendang", 0)) + 1
	shout(e, "bandit_say_back")
	if not e.state_machine.is_in(&"Chase"):
		e.state_machine.transition_to(&"Chase")
	return true


func incoming(e: EnemyBase, dmg: int) -> int:
	return dmg * 2 if _m(e)["mode"] == &"pusing" else dmg


func on_hit(e: EnemyBase, dmg: int) -> void:
	var m: Dictionary = _m(e)
	_since_hit = 0.0
	m["poke"] += 1
	if e.data.id == BRUTE_KNIGHT:
		return
	if e.data.id != CAPTAIN:
		_scare(e, 3.0 if e.data.id == BRUTE else 5.0)
		return
	var line: int = int(float(e.max_hp) * 0.35)
	if e.hp <= line and e.hp + dmg > line:
		shout(e, "bandit_say_hold")
		for o: EnemyBase in living():
			if o != e:
				_scare(o, 25.0)
	if e.strike.get("act", &"") == &"bangun" and e.state_machine.is_in(&"Windup") and int(m["poke"]) >= 2:
		m["cool"] = 1.2
		raised = false
		e.state_machine.transition_to(&"Chase")


func _calm() -> bool:
	return GameStateStore.ref != null and GameStateStore.ref.relaxed_mode


# ---------- LANGKAH REGU ----------

func tick(delta: float) -> void:
	if not _first_this_frame():
		return
	_clock += delta
	_since_lure += delta
	_since_arrow += delta
	_since_hit += delta
	_swing_gap = maxf(0.0, _swing_gap - delta)
	habit["roll"] *= exp(-delta / 7.0)
	habit["spam"] *= exp(-delta / 1.6)
	if leader == null or not is_instance_valid(leader):
		return
	var player: Node2D = leader.find_player()
	if player == null:
		return
	_watch(player, delta)
	var fighting: bool = false
	for e: EnemyBase in living():
		var m: Dictionary = _m(e)
		m["cool"] = maxf(0.0, float(m["cool"]) - delta)
		m["mode_t"] += delta
		fighting = fighting or not e.state_machine.is_in(&"Idle")
		if e.state_machine.is_in(&"Windup"):
			m["wind_t"] += delta
			_aim(e, player)
		else:
			m["wind_t"] = 0.0
		if e.strike.get("act", &"") == &"terjang" and e.state_machine.is_in(&"Attack"):
			_check_crash(e)
	_step_arrows()
	if not fighting:
		_cancel()
		return
	_nerves(delta)
	_step_plan(player, delta)


func _watch(player: Node2D, delta: float) -> void:
	var at: Vector2 = player.global_position
	if _last_at.is_finite() and delta > 0.0:
		_head = _head.lerp(((at - _last_at) / delta).limit_length(240.0), minf(1.0, delta * 6.0))
	_last_at = at
	var pl: Player = player as Player
	if pl == null:
		return
	var close: bool = living().any(func(e: EnemyBase) -> bool: return e.global_position.distance_to(at) < 90.0)
	var rolling: bool = pl.state_machine.is_in(&"Roll")
	if rolling and not _was_rolling:
		saw_roll(close)
	_was_rolling = rolling
	var swinging: bool = pl.melee_hitbox != null and pl.melee_hitbox.monitorable
	if swinging and not _was_swinging and close:
		habit["spam"] += 1.0
	_was_swinging = swinging
	var left: int = GameStateStore.ref.flask_charges if GameStateStore.ref != null else -1
	if left < _flask:
		saw_drink(player)
	_flask = left


func saw_roll(close: bool) -> void:
	_rolls += 1
	if close:
		habit["roll"] += 1.0


func saw_drink(player: Node2D) -> void:
	if _calm():
		return
	var group: Array[EnemyBase] = _goloks().filter(func(e: EnemyBase) -> bool: return e.global_position.distance_to(player.global_position) < 170.0 and not e.state_machine.is_in(&"Idle"))
	if group.is_empty() or (squad["k"] == &"umpan" and int(squad["step"]) > 0):
		return
	_cancel()
	for e: EnemyBase in group:
		_m(e)["did"] = false
	_start_plan(&"minum", _by_distance(group, player))


func _by_distance(group: Array[EnemyBase], player: Node2D) -> Array[EnemyBase]:
	var at: Vector2 = player.global_position
	group.sort_custom(func(a: EnemyBase, b: EnemyBase) -> bool: return a.global_position.distance_squared_to(at) < b.global_position.distance_squared_to(at))
	return group


func _cancel() -> void:
	squad = {"k": &"", "t": 0.0}
	_next = 0.8
	for e: EnemyBase in living():
		var m: Dictionary = _m(e)
		m["slot"] = Vector2.INF
		m["want"] = false
		if m["mode"] == &"umpan":
			_set_mode(e, &"")


func _set_mode(e: EnemyBase, mode: StringName) -> void:
	_m(e)["mode"] = mode
	_m(e)["mode_t"] = 0.0
	if mode != &"umpan":
		e.set_pose(&"")


func _done(wait: float = 0.6) -> void:
	_cancel()
	_next = wait * (0.6 if led() else 1.0)


func _start_plan(k: StringName, group: Array[EnemyBase]) -> void:
	_last = k
	squad = {"k": k, "t": 0.0, "g": group, "step": 0, "at": 0.0}
	stats["plans"][k] = int(stats["plans"].get(k, 0)) + 1
	if CALL.has(k):
		shout(group[0] if k in [&"umpan", &"minum"] else _voice(group[-1] if k == &"tunggu" else group[0]), CALL[k])


func think(player: Node2D) -> Dictionary:
	var group: Array[EnemyBase] = _goloks().filter(_free)
	var archer: EnemyBase = _one(ARCHER)
	if archer != null and archer.state_machine.is_in(&"Idle"):
		archer = null
	var score: Dictionary = {
		&"kepung": 0.75 if group.size() >= 2 else 0.0,
		&"panah": 0.55 + minf(0.35, _since_arrow / 20.0) if archer != null and not group.is_empty() else 0.0,
		&"tunggu": 0.65 + float(habit["roll"]) * 0.2 if not group.is_empty() and float(habit["roll"]) > 1.4 and not _calm() else 0.0,
		&"umpan": 0.0,
		&"desak": 0.6 if group.size() == 1 else 0.0,
	}
	if archer != null and group.size() >= 2 and _since_lure > 9.0:
		var hurt: bool = group.any(func(e: EnemyBase) -> bool: return e.hp < int(float(e.max_hp) * 0.6))
		score[&"umpan"] = 0.8 + minf(0.4, (_since_lure - 9.0) * 0.1) + (0.3 if hurt else 0.0)
	if float(score.get(_last, 0.0)) > 0.0:
		score[_last] -= 0.4
	var best: StringName = &"kepung"
	for key: StringName in score:
		if float(score[key]) > float(score[best]):
			best = key
	return {"k": best if float(score[best]) > 0.0 else &"", "score": score, "g": _by_distance(group, player).slice(0, 3)}


func _step_plan(player: Node2D, delta: float) -> void:
	squad["t"] += delta
	if squad["k"] == &"":
		_next -= delta
		if _next > 0.0:
			return
		var choice: Dictionary = think(player)
		if choice["k"] == &"":
			_next = 0.5
			return
		var group: Array[EnemyBase] = choice["g"]
		_start_plan(choice["k"], group)
		var at: Vector2 = player.global_position
		squad["ang"] = (group[0].global_position - at).angle()
		if choice["k"] == &"panah":
			var arc: EnemyBase = _one(ARCHER)
			if arc != null:
				_m(arc)["want"] = true
			_since_arrow = 1.0
			squad["shot"] = false
		elif choice["k"] == &"umpan":
			_since_lure = 0.0
			group.sort_custom(func(a: EnemyBase, b: EnemyBase) -> bool: return a.hp < b.hp)
			squad["chase"] = 0.0
			_set_mode(group[0], &"umpan")
		return
	var g: Array[EnemyBase] = squad["g"]
	g = g.filter(func(e: Variant) -> bool: return is_instance_valid(e) and members.has(e))
	squad["g"] = g
	if g.is_empty():
		_done()
		return
	match squad["k"]:
		&"kepung":
			_plan_surround(g, player)
		&"panah":
			_plan_shoot(g, player)
		&"tunggu":
			_plan_wait(g[0], player)
		&"desak":
			_plan_press(g[0], player)
		&"minum":
			_plan_drink(g, player)
		&"umpan":
			_plan_lure(g, player, delta)


func _slot(e: EnemyBase, at: Vector2, pace: float, stop: float = 4.0) -> void:
	_m(e).merge({"slot": at, "pace": pace, "stop": stop}, true)


func _far(e: EnemyBase, player: Node2D) -> float:
	return e.global_position.distance_to(player.global_position)


func _advance(step: int) -> void:
	squad["step"] = step
	squad["at"] = squad["t"]


func _since_step() -> float:
	return float(squad["t"]) - float(squad["at"])


## Dua sisi berlawanan; tebasan kedua menyusul setengah detik kemudian.
func _plan_surround(g: Array[EnemyBase], player: Node2D) -> void:
	var at: Vector2 = player.global_position
	var ready: bool = true
	for i: int in g.size():
		var spot: Vector2 = at + Vector2.from_angle(float(squad["ang"]) + TAU * float(i) / float(g.size())) * Vector2(58, 54)
		_slot(g[i], spot, 112.0)
		ready = ready and g[i].global_position.distance_to(spot) < 20.0
	match squad["step"]:
		0:
			if ready or float(squad["t"]) > 2.8:
				_advance(1)
				_swing(g[0], player, 0.5)
		1:
			if _since_step() > 0.5 and (g.size() < 2 or _swing(g[1], player, 0.5) or _since_step() > 1.0):
				_advance(2)
		2:
			if _since_step() > 1.5:
				_done()


## Golok minggir dari garis tembak, lalu menyusul setelah panah lepas.
func _plan_shoot(g: Array[EnemyBase], player: Node2D) -> void:
	var archer: EnemyBase = _one(ARCHER)
	if archer == null or float(squad["t"]) > 4.5:
		_done()
		return
	var at: Vector2 = player.global_position
	var side: Vector2 = (at - archer.global_position).normalized().orthogonal() * 42.0
	for i: int in g.size():
		_slot(g[i], at + side * (1.0 if i % 2 == 0 else -1.0), 84.0)
	if squad["step"] == 0 and squad["shot"]:
		_advance(1)
	elif squad["step"] == 1 and _since_step() > 0.3:
		_advance(2)
		var first: EnemyBase = _by_distance(g, player)[0]
		if _far(first, player) < 70.0:
			_swing(first, player, 0.42)
	elif squad["step"] == 2 and _since_step() > 1.1:
		_done()


## Ayunan palsu: tunggu gulingan pemain habis, baru menebas sungguhan.
func _plan_wait(e: EnemyBase, player: Node2D) -> void:
	var at: Vector2 = player.global_position
	match squad["step"]:
		0:
			_slot(e, at, 96.0, 34.0)
			if _far(e, player) < 42.0 and _swing(e, player, 0.5, &"palsu"):
				squad["rolls"] = _rolls
				_advance(1)
			elif float(squad["t"]) > 3.0:
				_done()
		1:
			if _rolls > int(squad["rolls"]):
				_advance(2)
				if e.state_machine.is_in(&"Windup"):
					e.state_machine.transition_to(&"Chase")
			elif _free(e):
				_swing(e, player, 0.34)
				_advance(3)
		2:
			_slot(e, at, 150.0, 28.0)
			if not _was_rolling and (_far(e, player) < 44.0 or _since_step() > 0.9):
				if _far(e, player) < 64.0:
					_swing(e, player, 0.3)
				_advance(3)
		3:
			if _since_step() > 1.2:
				habit["roll"] *= 0.5
				_done()


func _plan_press(e: EnemyBase, player: Node2D) -> void:
	_slot(e, player.global_position, 78.0, 34.0)
	if squad["step"] == 0 and _far(e, player) < 44.0 and _swing(e, player, 0.5):
		_advance(1)
	if (squad["step"] == 1 and _since_step() > 1.4) or float(squad["t"]) > 4.0:
		_done(1.2)


func _plan_drink(g: Array[EnemyBase], player: Node2D) -> void:
	for i: int in g.size():
		_slot(g[i], player.global_position, 150.0, 30.0)
		if not _m(g[i])["did"] and (i == 0 or float(squad["t"]) > 0.45) and _far(g[i], player) < 46.0:
			_m(g[i])["did"] = _swing(g[i], player, 0.32)
	if float(squad["t"]) > 1.9:
		_done()


## Satu golok pura-pura kabur ke arah pemanah; kalau dikejar, regu berbalik.
func _plan_lure(g: Array[EnemyBase], player: Node2D, delta: float) -> void:
	var bait: EnemyBase = g[0]
	var archer: EnemyBase = _one(ARCHER)
	var other: EnemyBase = g[1] if g.size() > 1 else null
	var at: Vector2 = player.global_position
	var to_bait: Vector2 = (bait.global_position - at).normalized()
	if squad["step"] == 0:
		if _m(bait)["mode"] != &"umpan":
			_done()
			return
		var gap: float = _far(bait, player)
		if gap < 92.0 and _head.dot(to_bait) > 20.0:
			squad["chase"] += delta
		_m(bait)["goal"] = (archer.global_position - bait.global_position).normalized() if archer != null else to_bait
		_m(bait)["pace"] = 104.0 if gap < 58.0 else 66.0
		if other != null: # temannya menutup jalan pulang
			_slot(other, at - to_bait * 74.0, 84.0)
		var arrived: bool = archer != null and archer.global_position.distance_to(bait.global_position) < 34.0
		if float(squad["chase"]) > 0.75 or (arrived and float(squad["chase"]) > 0.3):
			_advance(1)
			_set_mode(bait, &"")
			shout(bait, "bandit_say_trap")
			if archer != null:
				_m(archer)["want"] = true
			stats["fooled"] += 1
		elif float(squad["t"]) > 3.6:
			_set_mode(bait, &"")
			shout(bait, "bandit_say_ignored")
			_done()
		return
	if archer != null:
		_slot(bait, at + (at - archer.global_position).normalized().orthogonal() * 46.0, 100.0)
	if other != null:
		_slot(other, at, 130.0, 30.0)
		if squad["step"] == 1 and _far(other, player) < 46.0 and _swing(other, player, 0.42):
			squad["step"] = 2
	if _since_step() > 2.6:
		_done()


# ---------- SERANGAN ----------

func _swing(e: EnemyBase, player: Node2D, windup: float, act: StringName = &"tebas") -> bool:
	if not _free(e) or (act not in [&"panah", &"bangun", &"palsu"] and full()):
		return false
	if act == &"tebas" and e.data != null:
		if e.data.id == BRUTE_KNIGHT:
			act = &"tebas_besar"
			windup = maxf(windup, 0.52)
		elif e.data.id == BRUTE:
			act = &"palu"
			windup = maxf(windup, 0.50)
	e.strike = (ACTS[act] as Dictionary).duplicate()
	if V2_RIG_OVERRIDES.has(act) and _uses_v2_rig(e):
		e.strike.merge(V2_RIG_OVERRIDES[act] as Dictionary, true)
	e.strike.merge({"act": act, "windup": windup})
	if act == &"tebas": # terjangan secukupnya, tidak menembus pemain
		e.strike["lunge"] = clampf((_far(e, player) - 14.0) / 0.24, 110.0, 240.0)
	e.state_machine.transition_to(&"Windup")
	if not e.state_machine.is_in(&"Windup"):
		e.strike = {}
		return false
	_m(e)["wind_t"] = 0.0
	if act != &"palsu":
		_swing_gap = 0.35
	return true


## Arah serang masih mengikuti pemain pada awal ancang-ancang, lalu terkunci.
func _aim(e: EnemyBase, player: Node2D) -> void:
	var act: StringName = e.strike.get("act", &"")
	var m: Dictionary = _m(e)
	var at: Vector2 = player.global_position
	if act == &"panah":
		at += _head * 0.28
		if friend_in(e, e.global_position, at) != null:
			_hold_fire(e)
			return
	if float(m["wind_t"]) > float(e.strike.get("windup", 0.5)) * 0.65 or act in [&"hantam", &"bangun"]:
		return
	e.face_toward(at - e.global_position)
	if m.has("sign") and is_instance_valid(m["sign"]):
		m["sign"].set(&"dir", e.facing)
	elif e._active_telegraph != null and is_instance_valid(e._active_telegraph):
		if e._active_telegraph is SlashVfx.BossTelegraphNode:
			e._active_telegraph.set(&"dir", e.facing)
		else:
			e._active_telegraph.set(&"_dir", e.facing)


func _hold_fire(e: EnemyBase) -> void:
	var m: Dictionary = _m(e)
	m["cool"] = 0.35
	if _clock - float(m["warn"]) > 2.5:
		m["warn"] = _clock
		shout(e, "bandit_say_move")
	stats["held"] = int(stats.get("held", 0)) + 1
	if e.state_machine.is_in(&"Windup"):
		e.state_machine.transition_to(&"Chase")


func telegraph(e: EnemyBase, duration: float) -> bool:
	var paint: Dictionary = {"fill_col": Color(0.95, 0.24, 0.18, 0.44), "border_col": Color(1.0, 0.40, 0.22, 0.95), "flash_col": Color(1.0, 0.95, 0.72, 1.0)}
	match e.strike.get("act", &""):
		&"palsu", &"bangun":
			return true # tanpa tanda lantai: itu bedanya dengan serangan asli
		&"hantam":
			paint["radius"] = SLAM_RADIUS
			_m(e)["sign"] = SlashVfx.spawn_boss_telegraph(e.get_parent(), e.position, &"circle", e.facing, duration, paint)
			return true
		&"terjang":
			paint.merge({"dash_len": RUSH_SPEED * RUSH_SEC, "half_width": 14.0})
			_m(e)["sign"] = SlashVfx.spawn_boss_telegraph(e.get_parent(), e.position, &"line", e.facing, duration, paint)
			return true
	return false


func telegraph_over(e: EnemyBase) -> void:
	var m: Dictionary = mind.get(e.get_instance_id(), {})
	if m.has("sign"):
		if is_instance_valid(m["sign"]):
			(m["sign"] as Node).queue_free()
		m.erase("sign")


func release(e: EnemyBase) -> bool:
	var power: int = maxi(1, roundi(float(e.effective_attack()) * float(e.strike.get("power", 1.0))))
	match e.strike.get("act", &""):
		&"hantam":
			SlashVfx.spawn_ground_fissure(e.get_parent(), e.position + Vector2(0, 2), SLAM_RADIUS * 0.9, Vector2.ZERO, false, false)
			e.trigger_aoe_burst(SLAM_RADIUS, power, Color(0.86, 0.72, 0.48, 0.88))
		&"bangun":
			_raise(e)
		&"panah":
			var arrow_dir: Vector2 = e.aim_projectile_dir(e.facing, &"arrow")
			var arrow: Projectile = e._spawn_single_projectile(arrow_dir, 190.0, power, &"arrow", e.data.projectile_color, 1.0)
			if arrow != null:
				_arrows.append(arrow)
			_since_arrow = 0.0
			_m(e)["want"] = false
			_m(e)["cool"] = 1.9
			if squad["k"] == &"panah":
				squad["shot"] = true
		_:
			return false
	return true


## Panah tidak pilih-pilih: teman yang melintas juga kena.
func _step_arrows() -> void:
	_arrows = _arrows.filter(func(a: Variant) -> bool: return is_instance_valid(a) and not a.is_queued_for_deletion())
	for node: Node in _arrows:
		var arrow: Projectile = node as Projectile
		var at: Vector2 = arrow.global_position + Vector2(0, 16)
		for e: EnemyBase in living():
			if e == arrow.source or e.global_position.distance_to(at) > 13.0:
				continue
			arrow.queue_free()
			shout(e, "bandit_say_ouch")
			_scare(e, 10.0)
			e.apply_direct_damage(8, false, arrow.direction * 60.0)
			break


# ---------- KAPTEN ----------

## Terjangan yang menabrak dinding, batu, atau pohon membuat kapten pusing.
func _check_crash(e: EnemyBase) -> void:
	if e.velocity.length() < 40.0:
		return
	for i: int in e.get_slide_collision_count():
		var hit: KinematicCollision2D = e.get_slide_collision(i)
		if hit.get_collider() is CharacterBody2D or hit.get_normal().dot(e.facing) > -0.5:
			continue
		stun(e)
		return


func stun(e: EnemyBase) -> void:
	e.state_machine.transition_to(&"Chase")
	_set_mode(e, &"pusing")
	e.set_punishable(true)
	var player: Player = e.find_player() as Player
	if player != null:
		player.shake_camera(2.0, 0.12)
	SlashVfx.spawn_boss_dash_dust(e.get_parent(), e.position, e.facing, true)
	for o: EnemyBase in living():
		if o != e:
			_scare(o, 10.0)


func _fallen() -> EnemyBase:
	if _in_arena_trial():
		return null
	_kneelers = _kneelers.filter(func(n: Variant) -> bool: return is_instance_valid(n) and not n.is_queued_for_deletion())
	for node: Node in _kneelers:
		var e: EnemyBase = node as EnemyBase
		if e != null and e.data != null and e.data.id != CAPTAIN and e.is_kneeling():
			return e
	return null


func _raise(cap: EnemyBase) -> void:
	if _in_arena_trial():
		return
	var fallen: EnemyBase = _fallen()
	if fallen == null:
		return
	var parent: Node = fallen.get_parent()
	if parent == null:
		return
	_kneelers.erase(fallen)
	var data_path: String = ARCHER_DATA if fallen.data.id == ARCHER else (BRUTE_KNIGHT_DATA if fallen.data.id == BRUTE_KNIGHT else (BRUTE_DATA if fallen.data.id == BRUTE else GOLOK_DATA))
	var kin: EnemyBase = _make(data_path, 1.0, 0.0)
	kin.position = fallen.position
	parent.add_child(kin)
	_join(kin)
	kin.max_hp = fallen.max_hp
	kin.hp = maxi(1, roundi(float(kin.max_hp) * RAISE_HP))
	kin.home_pos = fallen.home_pos
	kin._update_hp_bar()
	_m(kin).merge({"nerve": 60.0, "cool": 1.0}, true)
	fallen.queue_free()
	raised = true
	SlashVfx.spawn_boss_dash_dust(cap.get_parent(), kin.position, Vector2.DOWN, true)
	kin.state_machine.transition_to(&"Chase")
	shout(kin, "bandit_say_aye")
	stats["raised"] = int(stats.get("raised", 0)) + 1


func _steer_captain(e: EnemyBase, player: Node2D, m: Dictionary, delta: float) -> void:
	var at: Vector2 = player.global_position
	var pos: Vector2 = e.global_position
	var dist: float = _far(e, player)
	var busy: bool = _swing_gap > 0.0 or full() or _goloks().any(_winding)
	if float(m["cool"]) <= 0.0 and not busy:
		var act: StringName = &""
		if not raised and dist > 60.0 and _fallen() != null:
			act = &"bangun"
		elif dist < 46.0 or (int(m["poke"]) >= 3 and dist < 60.0):
			act = &"hantam"
		elif dist > 76.0 and dist < 175.0 and friend_in(e, pos, at) == null and _clear(e, pos, at):
			act = &"terjang"
		if act != &"" and _swing(e, player, {&"bangun": 1.3, &"hantam": 0.8, &"terjang": 0.75}[act], act):
			m.merge({"poke": 0, "cool": 2.8}, true)
			stats["plans"][act] = int(stats["plans"].get(act, 0)) + 1
			if act != &"hantam":
				shout(e, "bandit_say_rise" if act == &"bangun" else "bandit_say_mine")
			return
	if dist > 100.0:
		_go(e, at, 56.0, delta)
	elif dist < 40.0 and float(m["cool"]) > 0.8:
		_go(e, pos + (pos - at).normalized() * 30.0, 40.0, delta)
	elif float(m["cool"]) <= 0.4 and dist > 44.0:
		_go(e, at, 60.0, delta, 40.0)
	else:
		_stand(e, &"idle")


# ---------- GERAK ----------

func steer_member(e: EnemyBase, player: Node2D, delta: float) -> bool:
	_seen_frame[e.get_instance_id()] = Engine.get_physics_frames()
	var m: Dictionary = _m(e)
	var at: Vector2 = player.global_position
	e.face_toward(at - e.global_position)
	match m["mode"]:
		&"pusing":
			_stand(e, &"hurt" if int(float(m["mode_t"]) * 2.0) % 2 == 0 else &"idle")
			if float(m["mode_t"]) > STUN_SEC:
				_set_mode(e, &"")
				e.set_punishable(false)
				m.merge({"cool": 0.8, "poke": 0}, true)
			return true
		&"hindar":
			e.velocity = (m["goal"] as Vector2) * maxf(0.0, 1.0 - float(m["mode_t"]) / 0.34)
			e.move_and_slide()
			e.play_anim(&"idle")
			if float(m["mode_t"]) > 0.3:
				_set_mode(e, &"")
				_swing(e, player, 0.28, &"tendang")
			return true
		&"umpan":
			var look: bool = sin(float(m["mode_t"]) * 5.0) > -0.2
			e.set_pose(&"run" if look else &"")
			gait = &"run"
			_walk(e, m["goal"] as Vector2, float(m["pace"]) / _base_move_speed(e), delta, true)
			gait = &"move"
			return true
	match e.data.id:
		CAPTAIN:
			_steer_captain(e, player, m, delta)
		ARCHER:
			_steer_archer(e, player, m, delta)
		BRUTE:
			_steer_brute(e, player, m, delta)
		BRUTE_KNIGHT:
			_steer_brute_knight(e, player, m, delta)
		_:
			_steer_golok(e, player, m, delta)
	return true


func _steer_brute_knight(e: EnemyBase, player: Node2D, m: Dictionary, delta: float) -> void:
	var slot: Vector2 = m["slot"] as Vector2
	if slot.is_finite():
		_go(e, slot, minf(float(m["pace"]), 88.0), delta, float(m["stop"]))
		return
	var at: Vector2 = player.global_position
	var away: Vector2 = (e.global_position - at).normalized()
	var dist: float = _far(e, player)
	var group: Array[EnemyBase] = _goloks()
	var side: float = 1.0 if group.find(e) % 2 == 0 else -1.0
	if float(m["cool"]) <= 0.0 and _swing_gap <= 0.0:
		if int(m["poke"]) >= 3 and dist < 50.0 and _swing(e, player, 0.74, &"hantam"):
			m.merge({"poke": 0, "cool": 2.4}, true)
			return
		if dist < 42.0 and _swing(e, player, 0.58, &"tebas_besar"):
			m["cool"] = 1.9
			return
	_go(e, at + away.rotated(0.35 * side) * (WATCH * 0.68), 64.0 if dist < 68.0 else 52.0, delta)


func _steer_brute(e: EnemyBase, player: Node2D, m: Dictionary, delta: float) -> void:
	var slot: Vector2 = m["slot"] as Vector2
	if slot.is_finite():
		_go(e, slot, minf(float(m["pace"]), 92.0), delta, float(m["stop"]))
		return
	var at: Vector2 = player.global_position
	var away: Vector2 = (e.global_position - at).normalized()
	var dist: float = _far(e, player)
	var group: Array[EnemyBase] = _goloks()
	var side: float = 1.0 if group.find(e) % 2 == 0 else -1.0
	if dist < 38.0 and float(m["cool"]) <= 0.0 and _swing_gap <= 0.0:
		m["cool"] = 1.9
		if _swing(e, player, 0.56, &"palu"):
			return
	_go(e, at + away.rotated(0.4 * side) * (WATCH * 0.72), 68.0 if dist < 64.0 else 54.0, delta)


func _steer_golok(e: EnemyBase, player: Node2D, m: Dictionary, delta: float) -> void:
	var slot: Vector2 = m["slot"] as Vector2
	if slot.is_finite():
		_go(e, slot, float(m["pace"]), delta, float(m["stop"]))
		return
	# Mengamati: jaga jarak sambil mengitari pelan di sisi masing-masing.
	var at: Vector2 = player.global_position
	var away: Vector2 = (e.global_position - at).normalized()
	var dist: float = _far(e, player)
	var group: Array[EnemyBase] = _goloks()
	var side: float = 1.0 if group.find(e) % 2 == 0 else -1.0
	if dist < 30.0 and float(m["cool"]) <= 0.0 and _swing_gap <= 0.0:
		m["cool"] = 1.6
		if _swing(e, player, 0.42):
			return
	_go(e, at + away.rotated(0.5 * side) * WATCH, 86.0 if dist < 58.0 else 60.0, delta)


func _steer_archer(e: EnemyBase, player: Node2D, m: Dictionary, delta: float) -> void:
	var at: Vector2 = player.global_position
	var pos: Vector2 = e.global_position
	var dist: float = _far(e, player)
	var friend: EnemyBase = friend_in(e, pos, at)
	if dist < 30.0 and float(m["cool"]) <= 0.0:
		m["cool"] = 1.2
		if _swing(e, player, 0.34, &"tendang"):
			return
	var hold: bool = squad["k"] == &"umpan" and int(squad["step"]) == 0
	if float(m["cool"]) <= 0.0 and _swing_gap <= 0.0 and not hold and friend == null and dist > 56.0 and dist < 165.0 and (m["want"] or _since_arrow > 3.4) and _clear(e, pos, at):
		if _swing(e, player, 0.62, &"panah"):
			return
	m["pick"] -= delta
	if float(m["pick"]) <= 0.0:
		m["pick"] = 0.4
		m["to"] = _spot(e, at) if dist < 70.0 or dist > 150.0 or friend != null or not _clear(e, pos, at) else Vector2.INF
		if friend != null and m["want"]:
			_hold_fire(e)
	if (m["to"] as Vector2).is_finite():
		_go(e, m["to"], 78.0 if dist < 70.0 else 66.0, delta)
	else:
		_stand(e, &"idle")


## Tempat menembak: garis bersih dari teman dan batu, jarak aman, tidak jauh dari posisi sekarang.
func _spot(e: EnemyBase, at: Vector2) -> Vector2:
	var best: Vector2 = Vector2.INF
	var best_score: float = -INF
	for i: int in 12:
		for gap: float in [100.0, 128.0]:
			var spot: Vector2 = at + Vector2.from_angle(TAU * float(i) / 12.0) * gap
			var score: float = -spot.distance_to(e.global_position) * 0.9
			if friend_in(e, spot, at) != null:
				score -= 110.0
			if Geometry2D.get_closest_point_to_segment(at, e.global_position, spot).distance_to(at) < 50.0:
				score -= 90.0
			if score <= best_score:
				continue
			if not _clear(e, spot, at):
				score -= 130.0
			if not _clear(e, e.global_position, spot):
				score -= 90.0
			if score > best_score:
				best_score = score
				best = spot
	return best


func _go(e: EnemyBase, to: Vector2, speed: float, delta: float, stop: float = 5.0) -> void:
	var want: Vector2 = to - e.global_position
	if want.length() <= stop:
		_stand(e, &"idle")
		return
	gait = &"run" if speed > 80.0 else &"move"
	_walk(e, want, minf(speed, want.length() * 12.0) / _base_move_speed(e), delta, false)
	gait = &"move"

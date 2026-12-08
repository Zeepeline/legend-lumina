class_name CombatDirector
extends RefCounted

## Pengelola koordinasi tempur global (ala Genshin Impact + Helldivers 2):
## 1) Attack Token Pool: membatasi jumlah musuh yang menyerang serentak agar adil & terbaca.
## 2) Spatial Engagement Slots: membagi 8 slot melingkar di sekitar pemain berdasarkan peran
##    (frontline menekan dari depan, flanker mengepung sisi/belakang, ranged menjaga cincin luar).
## 3) Group Alert Propagation: satu musuh yang siaga memicu teman di radius sekitar ikut mengepung.

const MAX_MELEE_TOKENS: int = 2
const MAX_RANGED_TOKENS: int = 1
const TOKEN_GAP_MS: int = 220
const TOKEN_TIMEOUT_MS: int = 3600
const RING_SLOT_COUNT: int = 8

# Pool token aktif: { instance_id: { "enemy": CharacterBody2D, "claimed_ms": int } }
static var _melee_tokens: Dictionary = {}
static var _ranged_tokens: Dictionary = {}
static var _last_melee_release_ms: int = 0
static var _last_ranged_release_ms: int = 0

# Slot posisi melingkar: { slot_idx: CharacterBody2D } dan kebalikannya { instance_id: slot_idx }
static var _slot_owners: Dictionary = {}
static var _enemy_to_slot: Dictionary = {}


static func reset_all() -> void:
	_melee_tokens.clear()
	_ranged_tokens.clear()
	_last_melee_release_ms = 0
	_last_ranged_release_ms = 0
	_slot_owners.clear()
	_enemy_to_slot.clear()


static func _get_state_machine(enemy: CharacterBody2D) -> StateMachine:
	if enemy == null or not is_instance_valid(enemy):
		return null
	return enemy.get(&"state_machine") as StateMachine


static func _get_enemy_data(enemy: CharacterBody2D) -> EnemyData:
	if enemy == null or not is_instance_valid(enemy):
		return null
	return enemy.get(&"data") as EnemyData


static func _is_valid_combatant(enemy: CharacterBody2D) -> bool:
	if enemy == null or not is_instance_valid(enemy) or not enemy.is_inside_tree():
		return false
	if int(enemy.get(&"hp")) <= 0:
		return false
	var sm: StateMachine = _get_state_machine(enemy)
	if sm != null and sm.is_in(&"Dead"):
		return false
	return true


static func _is_boss_enemy(enemy: CharacterBody2D) -> bool:
	var ed: EnemyData = _get_enemy_data(enemy)
	return ed != null and ed.is_boss


static func _is_ranged_pool(enemy: CharacterBody2D) -> bool:
	if enemy == null or not is_instance_valid(enemy):
		return false
	if enemy.has_method(&"uses_ranged_attack"):
		return bool(enemy.call(&"uses_ranged_attack"))
	var ed: EnemyData = _get_enemy_data(enemy)
	return ed != null and ed.ai_type == "ranged"


static func _prune_pool(pool: Dictionary) -> void:
	var now_ms: int = Time.get_ticks_msec()
	var dead_keys: Array = []
	for key: Variant in pool.keys():
		var entry: Dictionary = pool[key] as Dictionary
		var eb: CharacterBody2D = entry.get("enemy", null) as CharacterBody2D
		var claimed_ms: int = int(entry.get("claimed_ms", 0))
		var expired: bool = (now_ms - claimed_ms) > TOKEN_TIMEOUT_MS
		var sm: StateMachine = _get_state_machine(eb)
		var valid_state: bool = _is_valid_combatant(eb) and (
			sm == null
			or sm.is_in(&"Windup")
			or sm.is_in(&"Attack")
			or sm.is_in(&"Chase")
		)
		if expired or not valid_state:
			dead_keys.append(key)
	for key: Variant in dead_keys:
		pool.erase(key)


static func _prune_slots() -> void:
	var stale_slots: Array[int] = []
	for slot_key: Variant in _slot_owners.keys():
		var slot_idx: int = int(slot_key)
		var eb: CharacterBody2D = _slot_owners[slot_idx] as CharacterBody2D
		var sm: StateMachine = _get_state_machine(eb)
		var active: bool = _is_valid_combatant(eb) and (
			sm == null
			or sm.is_in(&"Chase")
			or sm.is_in(&"Windup")
			or sm.is_in(&"Attack")
			or sm.is_in(&"Hurt")
		)
		if not active:
			stale_slots.append(slot_idx)
	for s: int in stale_slots:
		var old_eb: CharacterBody2D = _slot_owners.get(s, null) as CharacterBody2D
		_slot_owners.erase(s)
		if old_eb != null and is_instance_valid(old_eb):
			_enemy_to_slot.erase(old_eb.get_instance_id())


static func has_token(enemy: CharacterBody2D) -> bool:
	if enemy == null:
		return false
	if _is_boss_enemy(enemy):
		return true
	var eid: int = enemy.get_instance_id()
	return _melee_tokens.has(eid) or _ranged_tokens.has(eid)


static func can_request_token(enemy: CharacterBody2D) -> bool:
	if not _is_valid_combatant(enemy):
		return false
	if _is_boss_enemy(enemy):
		return true
	var is_ranged: bool = _is_ranged_pool(enemy)
	var pool: Dictionary = _ranged_tokens if is_ranged else _melee_tokens
	_prune_pool(pool)
	var eid: int = enemy.get_instance_id()
	if pool.has(eid):
		return true
	var cap: int = MAX_RANGED_TOKENS if is_ranged else MAX_MELEE_TOKENS
	if pool.size() >= cap:
		return false
	var last_rel: int = _last_ranged_release_ms if is_ranged else _last_melee_release_ms
	if Time.get_ticks_msec() - last_rel < TOKEN_GAP_MS:
		return false
	return true


static func request_token(enemy: CharacterBody2D) -> bool:
	if not can_request_token(enemy):
		return false
	if _is_boss_enemy(enemy):
		return true
	var is_ranged: bool = _is_ranged_pool(enemy)
	var pool: Dictionary = _ranged_tokens if is_ranged else _melee_tokens
	var eid: int = enemy.get_instance_id()
	pool[eid] = {
		"enemy": enemy,
		"claimed_ms": Time.get_ticks_msec(),
	}
	return true


static func release_token(enemy: CharacterBody2D) -> void:
	if enemy == null:
		return
	var eid: int = enemy.get_instance_id()
	var now_ms: int = Time.get_ticks_msec()
	if _melee_tokens.has(eid):
		_melee_tokens.erase(eid)
		_last_melee_release_ms = now_ms
	if _ranged_tokens.has(eid):
		_ranged_tokens.erase(eid)
		_last_ranged_release_ms = now_ms


static func release_slot(enemy: CharacterBody2D) -> void:
	if enemy == null:
		return
	var eid: int = enemy.get_instance_id()
	if _enemy_to_slot.has(eid):
		var slot_idx: int = int(_enemy_to_slot[eid])
		_enemy_to_slot.erase(eid)
		if _slot_owners.get(slot_idx, null) == enemy:
			_slot_owners.erase(slot_idx)


static func release_all(enemy: CharacterBody2D) -> void:
	release_token(enemy)
	release_slot(enemy)


static func _get_player_facing(player: Node2D) -> Vector2:
	if player == null or not is_instance_valid(player):
		return Vector2.DOWN
	var raw_f: Variant = player.get(&"facing")
	if raw_f is Vector2:
		var fv: Vector2 = raw_f as Vector2
		if fv.length_squared() > 0.01:
			return fv.normalized()
	return Vector2.DOWN


static func claim_slot(enemy: CharacterBody2D, player: Node2D) -> int:
	if not _is_valid_combatant(enemy) or player == null or not is_instance_valid(player):
		return -1
	_prune_slots()
	var eid: int = enemy.get_instance_id()
	if _enemy_to_slot.has(eid):
		var cur_slot: int = int(_enemy_to_slot[eid])
		if _slot_owners.get(cur_slot, null) == enemy:
			return cur_slot

	var role: StringName = StringName(enemy.call(&"get_ai_role")) if enemy.has_method(&"get_ai_role") else &"frontline"
	var p_facing: Vector2 = _get_player_facing(player)
	var from_player: Vector2 = enemy.global_position - player.global_position
	var cur_dir: Vector2 = from_player.normalized() if from_player.length_squared() > 1.0 else -p_facing

	var best_slot: int = -1
	var best_score: float = -99999.0
	for i: int in range(RING_SLOT_COUNT):
		var owner_eb: CharacterBody2D = _slot_owners.get(i, null) as CharacterBody2D
		if owner_eb != null and owner_eb != enemy:
			continue
		var angle: float = (TAU / float(RING_SLOT_COUNT)) * float(i)
		var slot_dir: Vector2 = Vector2.from_angle(angle)
		var proximity_score: float = slot_dir.dot(cur_dir) * 1.15
		var facing_dot: float = slot_dir.dot(p_facing)
		var role_score: float = 0.0
		if role == &"frontline":
			role_score = facing_dot * 1.35
		elif role == &"flanker":
			role_score = -facing_dot * 1.45 + (1.0 - absf(facing_dot)) * 0.45
		elif role == &"ranged":
			role_score = proximity_score * 0.65
		var total: float = proximity_score + role_score
		if total > best_score:
			best_score = total
			best_slot = i

	if best_slot >= 0:
		_slot_owners[best_slot] = enemy
		_enemy_to_slot[eid] = best_slot
	return best_slot


static func get_slot_world_pos(enemy: CharacterBody2D, player: Node2D, desired_radius: float) -> Vector2:
	if player == null or not is_instance_valid(player):
		return enemy.global_position
	var slot_idx: int = claim_slot(enemy, player)
	if slot_idx < 0:
		var fallback_ang: float = float(enemy.get_instance_id() % 16) * (TAU / 16.0)
		return player.global_position + Vector2.from_angle(fallback_ang) * desired_radius
	var angle: float = (TAU / float(RING_SLOT_COUNT)) * float(slot_idx)
	return player.global_position + Vector2.from_angle(angle) * desired_radius


static func propagate_alert(source: CharacterBody2D, alert_radius: float) -> void:
	if not _is_valid_combatant(source) or alert_radius <= 0.0:
		return
	var tree: SceneTree = source.get_tree()
	if tree == null:
		return
	var r_sq: float = alert_radius * alert_radius
	var nodes: Array[Node] = tree.get_nodes_in_group(&"enemies")
	for node: Node in nodes:
		var ally: CharacterBody2D = node as CharacterBody2D
		if ally == null or ally == source or not _is_valid_combatant(ally):
			continue
		var sm: StateMachine = _get_state_machine(ally)
		if sm == null:
			continue
		if not (sm.is_in(&"Idle") or sm.is_in(&"Patrol")):
			continue
		if ally.global_position.distance_squared_to(source.global_position) > r_sq:
			continue
		if ally.has_method(&"is_sleeping_golem") and bool(ally.call(&"is_sleeping_golem")):
			var pl: Node2D = ally.call(&"find_player") as Node2D if ally.has_method(&"find_player") else null
			if pl != null and ally.has_method(&"face_toward"):
				ally.call(&"face_toward", pl.global_position - ally.global_position)
			if ally.has_method(&"start_golem_awaken"):
				ally.call(&"start_golem_awaken")
			continue
		if ally.has_method(&"trigger_aggro_alert"):
			ally.call(&"trigger_aggro_alert")
		sm.transition_to(&"Chase")

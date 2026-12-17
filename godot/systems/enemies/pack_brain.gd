extends RefCounted
## Otak kawanan mob kecil: mengingat arah pemain menghindar, lalu memancing, menipu, atau menjebak.
## Hanya memakai gerakan yang sudah terlihat; tombol pemain tidak pernah dibaca.
## Satu objek dipakai bersama oleh seluruh anggota (EnemyBase.pack_brain).

const ENEMY_SCENE_PATH: String = "res://systems/enemies/enemy_base.tscn"
const OFFSETS: Array[Vector2] = [Vector2(0, -12), Vector2(18, 4), Vector2(-18, 4), Vector2(0, 20)]

const FORGET: float = 0.72 # bobot ingatan lama tiap ada pengamatan baru
const HALF_LIFE: float = 25.0
const SURE_SUM: float = 1.8 # kira-kira tiga pengamatan searah
const SURE_RATIO: float = 0.66
const SIDE_MIN: float = 14.0 # geser sekecil ini belum dianggap menghindar
const TELL_SEC: float = 0.6
const FEINT_SEC: float = 0.55
const PLACE_MAX: float = 3.5
const OPEN_SEC: float = 0.8 # tambahan lengah setelah jebakan meleset
const PANIC_SEC: float = 3.2
const GAP_SEC: float = 0.35
const THINK_SEC: float = 0.08
const LEADER_SCALE: float = 1.2
const LEADER_HP: float = 1.3

enum Phase { REST, PLACE, TELL, FEINT, STRIKE }

var members: Array[EnemyBase] = []
var leader: EnemyBase = null
var memory: Dictionary = {&"left": 0.0, &"right": 0.0, &"back": 0.0, &"early": 0.0, &"late": 0.0}
var reach: float = 45.0 # jarak geser pemain yang biasa terlihat
var phase: Phase = Phase.REST
var plan: StringName = &""
var attacker: EnemyBase = null
var trapper: EnemyBase = null
var side: StringName = &""
var panic_left: float = 0.0
var stats: Dictionary = {"plans": {}, "fooled": 0}
var gait: StringName = &"move" # gerak kaki yang dipakai _walk

var _t: float = 0.0
var _gap: float = 0.5
var _last_plan: StringName = &""
var _last_attacker: EnemyBase = null
var _tick_frame: int = -1
var _seen_frame: Dictionary = {}
var _open: Dictionary = {}
var _dirs: Dictionary = {}
var _think: Dictionary = {}
var _lock_player: Vector2 = Vector2.ZERO
var _lock_face: Vector2 = Vector2.RIGHT
var _was_early: bool = false
var _early_checked: bool = false
var _struck: bool = false
var _trap_started: bool = false


## Lengkapi `host` menjadi kawanan berisi `size` ekor. Kembalikan null bila hanya seekor.
static func gather(host: EnemyBase, size: int, custom: RefCounted = null) -> RefCounted:
	var parent: Node = host.get_parent()
	var scene: PackedScene = ResourceLoader.load(ENEMY_SCENE_PATH) as PackedScene
	if parent == null or scene == null or (size < 2 and custom == null):
		return null
	var brain: RefCounted = custom if custom != null else new()
	var base_pos: Vector2 = host.position
	if size > 1:
		host.position = base_pos + OFFSETS[0]
		host.home_pos = host.global_position
	brain._join(host)
	for i: int in range(1, mini(size, OFFSETS.size())):
		var sib: EnemyBase = scene.instantiate() as EnemyBase
		sib.name = "%s_Pack%d" % [host.name, i]
		sib.data = host.data
		sib.is_pack_minion = true
		sib.position = base_pos + OFFSETS[i]
		parent.add_child(sib)
		brain._join(sib)
	brain._seal()
	return brain


## Dipanggil sekali setelah semua anggota berkumpul.
func _seal() -> void:
	_crown(members[0])
	leader.max_hp = roundi(float(leader.max_hp) * LEADER_HP)
	leader.hp = leader.max_hp


# ---------- SAMBUNGAN UNTUK OTAK KHUSUS ----------

## Gambar tanda serangan sendiri; true = tanda bawaan tidak perlu digambar.
func telegraph(_e: EnemyBase, _duration: float) -> bool:
	return false


func telegraph_over(_e: EnemyBase) -> void:
	pass


## Lepaskan serangan `e.strike`; true = proyektil bawaan tidak dipakai.
func release(_e: EnemyBase) -> bool:
	return false


## Damage yang benar-benar diterima anggota.
func incoming(_e: EnemyBase, dmg: int) -> int:
	return dmg


## true = pukulan ini dihindari sepenuhnya.
func evades(_e: EnemyBase, _from: Vector2) -> bool:
	return false


func on_hit(_e: EnemyBase, _dmg: int) -> void:
	pass


func tint(_e: EnemyBase) -> Color:
	return Color.WHITE


## true = anggota boleh melewati batas leash (sedang kabur).
func ignores_leash(_e: EnemyBase) -> bool:
	return false


func _join(e: EnemyBase) -> void:
	members.append(e)
	e.pack_brain = self


func _crown(e: EnemyBase) -> void:
	leader = e
	if e.sprite != null and e.data != null and (e._pixel_rig == null or not is_instance_valid(e._pixel_rig)):
		e.sprite.scale = Vector2.ONE * e.data.sprite_scale * LEADER_SCALE


func living() -> Array[EnemyBase]:
	var out: Array[EnemyBase] = []
	for e: EnemyBase in members:
		if is_instance_valid(e) and e.is_inside_tree() and not e.is_queued_for_deletion() and e.hp > 0:
			out.append(e)
	return out


func alert(source: EnemyBase) -> void:
	for e: EnemyBase in living():
		if e != source and e.state_machine.is_in(&"Idle"):
			e.state_machine.transition_to(&"Chase")


## Dipanggil saat anggota mati atau keluar dari peta.
func remove(e: EnemyBase, died: bool) -> void:
	if not members.has(e):
		return
	members.erase(e)
	e.pack_brain = null
	for table: Dictionary in [_seen_frame, _open, _dirs, _think]:
		table.erase(e.get_instance_id())
	if e == attacker or e == trapper:
		_rest(0.6)
	if e == _last_attacker:
		_last_attacker = null
	var left: Array[EnemyBase] = living()
	if left.is_empty():
		leader = null
		return
	if e == leader:
		leader = left[0]
		if died:
			_start_panic()
	elif died and left.size() == 1:
		_start_panic()


## Pukulan balasan menghabiskan jendela lengah.
func end_open(e: EnemyBase) -> void:
	_open.erase(e.get_instance_id())


func _start_panic() -> void:
	panic_left = PANIC_SEC
	_rest(1.2)
	for e: EnemyBase in living():
		if e.state_machine.is_in(&"Windup") or e.state_machine.is_in(&"Attack") or e.state_machine.is_in(&"Idle"):
			e.state_machine.transition_to(&"Chase")


func _end_panic() -> void:
	var left: Array[EnemyBase] = living()
	if left.size() < 2: # yang tersisa sendirian kembali memakai AI biasa
		for e: EnemyBase in left:
			e.pack_brain = null
		members.clear()
		leader = null
		return
	_crown(left[0])
	for key: StringName in memory:
		memory[key] *= 0.5


# ---------- INGATAN ----------

func remember(seen: StringName, early: bool, distance: float = 45.0) -> void:
	for key: StringName in memory:
		memory[key] *= FORGET
	memory[seen] += 1.0
	memory[&"early" if early else &"late"] += 1.0
	if seen != &"back":
		reach = lerpf(reach, clampf(distance, 28.0, 75.0), 0.4)


func belief() -> Dictionary:
	var top: StringName = &"left"
	var total: float = 0.0
	for key: StringName in [&"left", &"right", &"back"]:
		total += float(memory[key])
		if float(memory[key]) > float(memory[top]):
			top = key
	var confidence: float = float(memory[top]) / total if total > 0.0 else 0.0
	var timing: float = float(memory[&"early"]) + float(memory[&"late"])
	return {
		"side": top, "confidence": confidence,
		"sure": total >= SURE_SUM and confidence >= SURE_RATIO,
		"early": timing >= SURE_SUM and float(memory[&"early"]) / timing >= SURE_RATIO,
	}


## Sisi dilihat dari pemain yang menghadap penyerang.
static func side_vector(face: Vector2, which: StringName) -> Vector2:
	return Vector2(face.y, -face.x) * (1.0 if which == &"left" else -1.0)


func _observe(player_pos: Vector2) -> StringName:
	var moved: Vector2 = player_pos - _lock_player
	var lateral: float = moved.dot(side_vector(_lock_face, &"left"))
	var seen: StringName = &""
	if absf(lateral) >= SIDE_MIN:
		seen = &"left" if lateral > 0.0 else &"right"
	elif -moved.dot(_lock_face) >= SIDE_MIN:
		seen = &"back"
	if seen != &"":
		remember(seen, _was_early, absf(lateral))
	return seen


# ---------- RENCANA ----------

func _ready_members() -> Array[EnemyBase]:
	var out: Array[EnemyBase] = []
	var now: int = Engine.get_physics_frames()
	for e: EnemyBase in living():
		var id: int = e.get_instance_id()
		if e.state_machine.is_in(&"Chase") and now - int(_seen_frame.get(id, -99)) <= 2 and not _open.has(id):
			out.append(e)
	return out


func _choose(player: Node2D) -> void:
	var ready: Array[EnemyBase] = _ready_members()
	if ready.is_empty():
		return
	var b: Dictionary = belief()
	var calm: bool = GameStateStore.ref != null and GameStateStore.ref.relaxed_mode
	var lead_ready: bool = ready.has(leader)
	var score: Dictionary = {&"pancing": 0.6, &"tipuan": 0.0, &"cegat": 0.0}
	if lead_ready and not calm:
		if b["early"]:
			score[&"tipuan"] = 1.25
		if b["sure"] and b["side"] != &"back" and ready.size() >= 2:
			score[&"cegat"] = float(b["confidence"]) * 1.2
	if score.has(_last_plan):
		score[_last_plan] *= 0.75 # trik yang sama tidak diulang terus
	plan = &"pancing"
	for key: StringName in score:
		if float(score[key]) > float(score[plan]):
			plan = key
	trapper = null
	side = &""
	if plan == &"pancing":
		attacker = _nearest(ready, player.global_position, _last_attacker)
	else:
		attacker = leader
	if plan == &"cegat":
		side = b["side"]
		ready.erase(leader)
		trapper = _nearest(ready, _trap_spot(player.global_position), null)
	_last_plan = plan
	stats["plans"][plan] = int(stats["plans"].get(plan, 0)) + 1
	_enter(Phase.PLACE)


func _nearest(pool: Array[EnemyBase], point: Vector2, avoid: EnemyBase) -> EnemyBase:
	var best: EnemyBase = null
	for e: EnemyBase in pool:
		if e == avoid and pool.size() > 1:
			continue
		if best == null or e.global_position.distance_squared_to(point) < best.global_position.distance_squared_to(point):
			best = e
	return best


func _lunge_length(e: EnemyBase) -> float:
	return e.data.lunge_speed * e.data.attack_sec


func _landing(player_pos: Vector2) -> Vector2:
	var face: Vector2 = (attacker.global_position - player_pos).normalized()
	return player_pos + side_vector(face, side) * reach


func _trap_spot(player_pos: Vector2) -> Vector2:
	var land: Vector2 = _landing(player_pos)
	return land + (land - player_pos).normalized() * (_lunge_length(attacker) * 0.8 + 6.0)


func _enter(next: Phase) -> void:
	phase = next
	_t = 0.0


func _rest(gap: float) -> void:
	for e: EnemyBase in [attacker, trapper]:
		if is_instance_valid(e) and not e.state_machine.is_in(&"Windup"):
			e.set_telegraph_glow(false)
	attacker = null
	trapper = null
	side = &""
	_gap = gap
	_enter(Phase.REST)


## Dipanggil setiap anggota; hanya anggota pertama di tiap frame yang menjalankannya.
func tick(delta: float) -> void:
	if not _first_this_frame():
		return
	var fade: float = pow(0.5, delta / HALF_LIFE)
	for key: StringName in memory:
		memory[key] *= fade
	for id: int in _open.keys():
		_open[id] = float(_open[id]) - delta
		if float(_open[id]) <= 0.0:
			_open.erase(id)
			if is_instance_id_valid(id):
				var rested: EnemyBase = instance_from_id(id) as EnemyBase
				if rested != null:
					rested.set_punishable(false)
	if panic_left > 0.0:
		panic_left -= delta
		if panic_left <= 0.0:
			_end_panic()
		return
	if leader == null or not is_instance_valid(leader):
		return
	var player: Node2D = leader.find_player()
	if player == null:
		return
	_t += delta
	if phase == Phase.REST:
		_gap -= delta
		if _gap <= 0.0:
			_choose(player)
	elif phase == Phase.STRIKE:
		_follow_strike(player)
	else:
		_prepare(player)


func _first_this_frame() -> bool:
	var now: int = Engine.get_physics_frames()
	if now == _tick_frame:
		return false
	_tick_frame = now
	return true


func _prepare(player: Node2D) -> void:
	if not attacker.state_machine.is_in(&"Chase") or not _ready_members().has(attacker):
		_rest(GAP_SEC)
		return
	if trapper != null and not trapper.state_machine.is_in(&"Chase"):
		trapper = null # penjebaknya terganggu: serang biasa saja
		if phase == Phase.TELL:
			_rest(GAP_SEC)
			return
	var near: bool = attacker.global_position.distance_to(player.global_position) <= attacker.data.attack_range
	match phase:
		Phase.PLACE:
			if _t > PLACE_MAX and trapper != null:
				trapper = null
			if _t > PLACE_MAX * 2.0:
				_rest(GAP_SEC)
			elif near and CombatDirector.can_request_token(attacker):
				if trapper != null:
					if trapper.global_position.distance_to(_trap_spot(player.global_position)) < 14.0:
						_enter(Phase.TELL)
						for e: EnemyBase in [attacker, trapper]:
							EnemyCombatFx.spawn_aggro_alert(e.get_parent(), e, e.get_body_visual_height())
				elif plan == &"tipuan":
					_enter(Phase.FEINT)
					attacker.set_telegraph_glow(true) # tanpa panah lantai: itu bedanya dengan serangan asli
				else:
					_strike(player)
		Phase.TELL:
			if _t >= TELL_SEC:
				_strike(player)
		Phase.FEINT:
			if _t >= FEINT_SEC:
				attacker.set_telegraph_glow(false)
				_strike(player)


func _strike(player: Node2D) -> void:
	_lock_player = player.global_position
	_lock_face = (attacker.global_position - _lock_player).normalized()
	_was_early = false
	_early_checked = false
	_struck = false
	_trap_started = false
	var aim: Vector2 = _landing(_lock_player) if trapper != null else Vector2.ZERO
	attacker.state_machine.transition_to(&"Windup")
	if not attacker.state_machine.is_in(&"Windup"):
		_rest(0.2) # jatah serang global sedang dipakai mob lain
		return
	_last_attacker = attacker
	if trapper != null:
		trapper.strike_aim = aim - trapper.global_position
		trapper.state_machine.transition_to(&"Windup")
		_trap_started = trapper.state_machine.is_in(&"Windup")
	_enter(Phase.STRIKE)


func _follow_strike(player: Node2D) -> void:
	var winding: bool = attacker.state_machine.is_in(&"Windup")
	var hitting: bool = attacker.state_machine.is_in(&"Attack")
	if winding and not _early_checked and _t >= attacker.data.windup_sec * 0.45:
		_early_checked = true
		var moved: Vector2 = player.global_position - _lock_player
		_was_early = absf(moved.dot(side_vector(_lock_face, &"left"))) >= SIDE_MIN
	if not winding and not hitting:
		_rest(0.6) # dipukul di tengah serangan
		return
	_struck = _struck or hitting
	if _t < attacker.data.windup_sec + attacker.data.attack_sec:
		return
	var seen: StringName = _observe(player.global_position) if _struck else &""
	if _trap_started and seen != &"" and seen != side:
		stats["fooled"] += 1
		for e: EnemyBase in [attacker, trapper]:
			if is_instance_valid(e) and e.state_machine.is_in(&"Attack"):
				_open[e.get_instance_id()] = e.data.recover_sec + OPEN_SEC
				e.set_punishable(true)
		_rest(attacker.data.recover_sec + OPEN_SEC)
	else:
		_rest(GAP_SEC)


# ---------- GERAK ----------

## Menggerakkan satu anggota saat Chase. true = sudah ditangani kawanan.
func steer_member(e: EnemyBase, player: Node2D, delta: float) -> bool:
	var id: int = e.get_instance_id()
	var offset: Vector2 = e.global_position - player.global_position
	var dist: float = maxf(offset.length(), 0.01)
	var away: Vector2 = offset / dist
	if panic_left > 0.0:
		_walk(e, away * 60.0, 1.5, delta, true)
		return true
	if members.size() < 2:
		return false
	_seen_frame[id] = Engine.get_physics_frames()
	e.face_toward(-away)
	if _open.has(id):
		e.set_punishable(true)
		_stand(e, &"hurt")
		return true
	if phase == Phase.TELL and (e == attacker or e == trapper):
		_stand(e, &"alert")
		return true
	if phase == Phase.FEINT and e == attacker:
		_stand(e, &"wind")
		return true

	var attack_r: float = e.data.attack_range
	var ring: float = maxf(attack_r * 1.35 + 14.0, 58.0)
	var target: Vector2 = player.global_position + away * ring
	var pace: float = 0.8
	if phase == Phase.PLACE and e == attacker:
		target = player.global_position + away * attack_r * 0.85
		pace = 1.15
	elif phase == Phase.PLACE and e == trapper:
		target = _trap_spot(player.global_position)
		pace = 1.7
	elif e != leader and leader != null: # sayap membuka sudut dari pemimpin
		var wing: int = living().filter(func(m: EnemyBase) -> bool: return m != leader).find(e)
		var base: float = (leader.global_position - player.global_position).angle()
		var spread: float = [1.7, -1.7, PI][maxi(wing, 0) % 3]
		target = player.global_position + Vector2.from_angle(base + spread) * (ring + 14.0)
		pace = 1.3
	var want: Vector2 = target - e.global_position
	if want.length() < (2.5 if e == attacker else 5.0): # jangkauan mob terpendek hanya 30 px
		_stand(e, &"idle")
		return true
	if e != attacker and dist < ring - 8.0: # memutar, bukan menembus pemain
		want = want.normalized() * 20.0 + away * 18.0
	_walk(e, want, pace, delta, false)
	return true


func _stand(e: EnemyBase, anim: StringName) -> void:
	e.velocity = Vector2.ZERO
	e.play_anim(anim)


func _walk(e: EnemyBase, want: Vector2, pace: float, delta: float, look: bool) -> void:
	var id: int = e.get_instance_id()
	var wait: float = float(_think.get(id, 0.0)) - delta
	if wait <= 0.0 or not _dirs.has(id): # 12 raycast cukup ±12x per detik
		_dirs[id] = e.steer_direction(want.normalized(), THINK_SEC, Vector2.ZERO, 0.0, 24.0)
		wait = THINK_SEC
	_think[id] = wait
	var dir: Vector2 = _dirs[id]
	if dir.length_squared() < 0.01:
		_stand(e, &"idle")
		return
	if look:
		e.face_toward(dir)
	e.velocity = dir * e.effective_speed() * pace
	e.move_and_slide()
	e.play_anim(gait)
	e.tick_walk_step_fx()

extends "res://systems/enemies/pack_brain.gd"
## Otak slime bara: memakai medan (Wildfire) sebagai senjata. Memotong jalan dengan api, mendorong
## pemain ke nyala, membakar pohon di atasnya, makan api untuk pulih, dan takut pada pemain yang basah.

const Wildfire = preload("res://systems/world/wildfire.gd")
const PACK_HP: float = 0.65 # bertiga: tiap ekor lebih rapuh
const SIGHT: float = 190.0
const SOAK_SEC: float = 3.6
const SOAK_SCALE: float = 2.0
const CUT_REST: float = 4.5
const TREE_REST: float = 12.0
const EAT_REST: float = 9.0
const EAT_HEAL: float = 0.11
const BURST_RADIUS: float = 46.0
const MAX_BUSY: int = 2
const SPREAD: Array[float] = [0.0, 1.25, -1.25]
## windup, active, recover, ranged, pattern, power
const ACTS: Dictionary = {
	&"potong": {"windup": 0.35, "active": 0.36, "recover": 0.5, "ranged": true, "pattern": &"shoot", "power": 0.8},
	&"pohon": {"windup": 0.6, "active": 0.36, "recover": 0.5, "ranged": true, "pattern": &"shoot", "power": 0.8},
	&"tembak": {"windup": 0.48, "active": 0.36, "recover": 0.5, "ranged": true, "pattern": &"shoot", "power": 0.8},
	&"ledak": {"windup": 0.6, "active": 0.4, "recover": 0.6, "ranged": true, "pattern": &"burst", "power": 1.0},
	&"dorong": {"windup": 0.55, "active": 0.42, "recover": 0.5, "ranged": false, "pattern": &"tackle", "power": 0.8, "push": 290.0},
}

var field: Node2D = null
var mind: Dictionary = {} # instance id -> keadaan tiap slime
var since_cut: float = 9.0
var since_tree: float = 8.0
var _water: Vector2 = Vector2.ZERO
var _water_wait: float = 0.0
var _now: float = 0.0


func _init(wildfire: Node2D) -> void:
	field = wildfire


func _join(e: EnemyBase) -> void:
	super(e)
	mind[e.get_instance_id()] = {"gap": 0.7 + float(members.size() - 1) * 0.8, "act": &"", "soak": 0.0, "warm": 0.0, "called": false, "combo": 0, "ate": -99.0, "eating": 0.0, "plan": &""}


func _crown(e: EnemyBase) -> void:
	leader = e


func _seal() -> void:
	_crown(members[0])
	if members.size() < 2:
		return
	for e: EnemyBase in members:
		e.max_hp = roundi(float(e.max_hp) * PACK_HP)
		e.hp = e.max_hp


func remove(e: EnemyBase, _died: bool) -> void:
	if not members.has(e):
		return
	telegraph_over(e)
	members.erase(e)
	e.pack_brain = null
	for table: Dictionary in [_dirs, _think, mind]:
		table.erase(e.get_instance_id())
	var left: Array[EnemyBase] = living()
	if e == leader:
		leader = null if left.is_empty() else left[0]


func _usable() -> bool:
	return is_instance_valid(field) and field.is_inside_tree()


func tint(e: EnemyBase) -> Color:
	return Color(0.52, 0.60, 0.72) if is_soaked(e) else Color.WHITE


func is_soaked(e: EnemyBase) -> bool:
	return float(mind.get(e.get_instance_id(), {}).get("soak", 0.0)) > 0.0


# ---------- KENA PUKUL ----------

func incoming(e: EnemyBase, dmg: int) -> int:
	return roundi(float(dmg) * SOAK_SCALE) if is_soaked(e) else dmg


func on_hit(e: EnemyBase, _dmg: int) -> void:
	var m: Dictionary = mind[e.get_instance_id()]
	m["gap"] = maxf(m["gap"], 0.35)
	if is_soaked(e):
		return
	m["combo"] += 1
	if _usable() and float(field.wet) > 0.0 and not field.is_raining():
		field.wet = maxf(0.0, float(field.wet) - 4.0)
		_soak(e)


func _soak(e: EnemyBase) -> void:
	var m: Dictionary = mind[e.get_instance_id()]
	m.merge({"soak": SOAK_SEC, "warm": 0.0, "called": false, "eating": 0.0, "combo": 0}, true)
	e._apply_visual_tint(e.base_tint())
	field.steam[e.get_instance_id()] = {"host": e, "left": SOAK_SEC}
	DamageNumber.spawn(e.get_parent(), e.global_position, e.tr("ember_doused"), Color(0.62, 0.86, 1.0))
	if e.state_machine.is_in(&"Windup") or e.state_machine.is_in(&"Attack"):
		e.state_machine.transition_to(&"Chase")


func _rekindle(e: EnemyBase, gap: float) -> void:
	var m: Dictionary = mind[e.get_instance_id()]
	m.merge({"soak": 0.0, "warm": 0.0, "called": false, "gap": gap}, true)
	field.steam.erase(e.get_instance_id())
	e._apply_visual_tint(e.base_tint())


# ---------- PIKIRAN ----------

func tick(delta: float) -> void:
	if not _first_this_frame() or not _usable():
		return
	_now += delta
	since_cut += delta
	since_tree += delta
	var fighting: bool = false
	for e: EnemyBase in living():
		var m: Dictionary = mind[e.get_instance_id()]
		m["gap"] -= delta
		fighting = fighting or not e.state_machine.is_in(&"Idle")
		if float(m["soak"]) > 0.0:
			m["soak"] -= delta
			if float(m["soak"]) <= 0.0:
				_rekindle(e, 0.6)
		elif (e.state_machine.is_in(&"Hurt") or e.state_machine.is_in(&"Attack")) and not field.is_raining() and field.water_near(e.global_position, 12.0) != Vector2.ZERO:
			_soak(e) # terpental ke tepi air
	if fighting:
		field.engaged = 3.0
	_water_wait -= delta
	if _water_wait <= 0.0 and fighting and leader != null:
		_water_wait = 0.7
		var player: Node2D = leader.find_player()
		_water = field.water_near(player.global_position, 240.0).normalized() if player != null else Vector2.ZERO


func busy(e: EnemyBase) -> Array[StringName]:
	var out: Array[StringName] = []
	for other: EnemyBase in living():
		if other != e and (other.state_machine.is_in(&"Windup") or other.state_machine.is_in(&"Attack")):
			out.append(mind[other.get_instance_id()]["act"])
	return out


## Jumlah petak api tepat di belakang pemain menurut garis terjang.
func pinned(e: EnemyBase, at: Vector2) -> int:
	var to: Vector2 = (at - e.global_position).normalized()
	var count: int = 0
	for cell: Vector2i in field.fire:
		var off: Vector2 = Wildfire.center_of(cell) - at
		var along: float = off.dot(to)
		if along > 6.0 and along < 52.0 and absf(off.cross(to)) < 18.0:
			count += 1
	return count


func think(e: EnemyBase, player: Node2D) -> Dictionary:
	var at: Vector2 = player.global_position
	var pos: Vector2 = e.global_position
	var dist: float = pos.distance_to(at)
	var to: Vector2 = (at - pos).normalized()
	var rain: bool = field.is_raining()
	var others: Array[StringName] = busy(e)
	var melee: bool = others.has(&"dorong") or others.has(&"ledak")
	var fear: bool = float(field.wet) > 0.0 and not rain
	var calm: bool = GameStateStore.ref != null and GameStateStore.ref.relaxed_mode
	var head: Vector2 = field.head
	var moving: bool = head.length() > 30.0
	var dir: Vector2 = head.normalized() if moving else (_water if _water != Vector2.ZERO else to)
	var to_water: bool = _water != Vector2.ZERO and dir.dot(_water) > 0.55
	var cells: Array[Vector2i] = []
	var aim: Vector2 = at
	if since_cut > CUT_REST and not others.has(&"potong") and not fear and not rain:
		# Titik potong = kecepatan pemain x waktu sampai api menyala; mundur bila tanahnya tak bisa terbakar.
		var lead: float = head.length() * 1.3 + 26.0 if moving else 48.0
		while lead >= 44.0 and cells.size() < 4:
			aim = at + dir * lead
			cells = field.fence(aim, dir)
			lead -= 16.0
	var tree: Dictionary = {}
	if since_tree > TREE_REST and not rain and not calm and not others.has(&"pohon"):
		tree = field.tree_near(at, 50.0)
		if not tree.is_empty() and pos.distance_to(tree["at"]) > 175.0:
			tree = {}
	var score: Dictionary = {
		&"tembak": 0.55 + (0.15 if dist > 80.0 else 0.0) + (0.2 if fear else 0.0),
		&"potong": (1.15 if to_water else 0.8) if cells.size() >= 4 else 0.0,
		&"dorong": 1.35 if not calm and not melee and not fear and dist < 95.0 and pinned(e, at) > 0 and field.water_near(pos + to * 85.0, 12.0) == Vector2.ZERO else 0.0,
		&"ledak": 0.95 if dist < 44.0 and not melee else 0.0,
		&"pohon": 1.25 if not tree.is_empty() else 0.0,
	}
	var act: StringName = &"tembak"
	for key: StringName in score:
		if float(score[key]) > float(score[act]):
			act = key
	return {"act": act, "score": score, "aim": aim, "cells": cells, "tree": tree}


func _begin(e: EnemyBase, choice: Dictionary) -> bool:
	var act: StringName = choice["act"]
	var m: Dictionary = mind[e.get_instance_id()]
	e.strike = (ACTS[act] as Dictionary).duplicate()
	e.strike.merge({"act": act, "cells": choice.get("cells", []), "aim": choice.get("aim", Vector2.ZERO), "tree": choice.get("tree", {})})
	if act == &"potong":
		e.strike_aim = (choice["aim"] as Vector2) - e.global_position
	elif act == &"pohon":
		e.strike_aim = (choice["tree"]["at"] as Vector2) + Vector2(0, 8) - e.global_position
	e.state_machine.transition_to(&"Windup")
	if not e.state_machine.is_in(&"Windup"):
		e.strike = {}
		e.strike_aim = Vector2.ZERO
		m["gap"] = 0.25 # jatah serang sedang dipakai
		return false
	m["act"] = act
	m["gap"] = 1.7 if field.is_raining() else 0.9
	if act == &"potong":
		since_cut = 0.0
	elif act == &"pohon":
		since_tree = 0.0
	stats["plans"][act] = int(stats["plans"].get(act, 0)) + 1
	return true


func telegraph(e: EnemyBase, duration: float) -> bool:
	if not _usable():
		return false
	match e.strike.get("act", &""):
		&"potong":
			field.add_mark(&"cells", e.global_position, duration + 0.35, {"cells": e.strike["cells"], "owner": e.get_instance_id()})
			return true
		&"ledak":
			field.add_mark(&"circle", e.global_position, duration, {"radius": BURST_RADIUS, "owner": e.get_instance_id()})
			return true
	return false


func telegraph_over(e: EnemyBase) -> void:
	if _usable():
		field.drop_marks(e.get_instance_id())


func release(e: EnemyBase) -> bool:
	if not _usable():
		return false
	var from: Vector2 = e.global_position
	var power: int = maxi(1, roundi(float(e.effective_attack()) * float(e.strike["power"])))
	match e.strike["act"]:
		&"potong":
			var cells: Array[Vector2i] = []
			cells.assign(e.strike["cells"])
			field.add_mark(&"cells", from, 0.35, {"cells": cells})
			field.lob(from + Vector2(0, -14), e.strike["aim"], cells)
		&"ledak":
			e._spawn_ember_effect(3, 2, 9.0)
			e.trigger_aoe_burst(BURST_RADIUS, power, Color(1.0, 0.42, 0.10, 0.90))
			for i: int in 8:
				field.ignite(Wildfire.cell_of(from + Vector2.from_angle(TAU * float(i) / 8.0) * Vector2(34, 30)))
		_:
			var tree: bool = e.strike["act"] == &"pohon"
			var life: float = 1.3 if tree else 0.6 if field.is_raining() else 1.0
			var orb: Projectile = e._spawn_single_projectile(e.facing, 170.0 if tree else 138.0, power, &"ember_orb", e.data.projectile_color, life)
			if orb != null:
				orb.tree_exiting.connect(_orb_landed.bind(orb, field))
	return true


## Bara yang padam menyalakan rumput atau pohon di tempat jatuhnya.
static func _orb_landed(orb: Projectile, where: Node2D) -> void:
	if not is_instance_valid(where) or not where.is_inside_tree() or where.is_queued_for_deletion():
		return
	var at: Vector2 = orb.global_position + Vector2(0, 12)
	var tree: Dictionary = where.tree_near(at, 20.0)
	if tree.is_empty():
		where.ignite(Wildfire.cell_of(at))
	else:
		where.light_tree.call_deferred(tree)


# ---------- GERAK ----------

func steer_member(e: EnemyBase, player: Node2D, delta: float) -> bool:
	if not _usable():
		return false
	var m: Dictionary = mind[e.get_instance_id()]
	var at: Vector2 = player.global_position
	var pos: Vector2 = e.global_position
	var dist: float = maxf(pos.distance_to(at), 0.01)
	var away: Vector2 = (pos - at) / dist
	var rain: bool = field.is_raining()
	e.face_toward(-away)
	if float(m["soak"]) > 0.0:
		_stand(e, &"hurt")
		return true
	if float(m["eating"]) > 0.0 and _eat(e, m, delta):
		return true
	var ratio: float = float(e.hp) / float(maxi(1, e.max_hp))
	var fires: Array[Vector2] = field.flames()
	if ratio < 0.5 and _now - float(m["ate"]) > EAT_REST and fires.any(func(p: Vector2) -> bool: return p.distance_to(pos) < 170.0):
		m["ate"] = _now
		m["eating"] = 4.0
		return true
	if int(m["combo"]) >= 2 and dist < 80.0: # terdesak: meledak supaya pemain mundur
		m["combo"] = 0
		if _begin(e, {"act": &"ledak"}):
			return true
	if not rain and ratio > 0.3 and _help(e, m, delta):
		return true
	var others: Array[EnemyBase] = living()
	var afraid: bool = float(field.wet) > 0.0 and not rain
	var target: Vector2 = at + away * 88.0
	var speed: float = 46.0
	m["plan"] = &"mengamati"
	if afraid:
		target = pos + away * 50.0
		speed = 66.0 if dist < 130.0 else 0.0
		m["plan"] = &"takut"
	elif dist > 72.0 and pinned(e, at) > 0 and others.all(func(o: EnemyBase) -> bool: return o == e or pinned(o, at) == 0 or o.global_position.distance_to(at) >= dist):
		target = at
		speed = 104.0
		m["plan"] = &"menyergap"
	elif fires.size() > 2: # pemain selalu di antara slime dan api
		var near: Array = fires.filter(func(p: Vector2) -> bool: return p.distance_to(at) < 110.0)
		if near.is_empty():
			near = fires
		var middle: Vector2 = Vector2.ZERO
		for p: Vector2 in near:
			middle += p / float(near.size())
		target = at + (at - middle).normalized() * 66.0 + (away * 60.0 if dist < 50.0 else Vector2.ZERO)
		speed = 62.0
		m["plan"] = &"mengurung"
	if m["plan"] != &"menyergap":
		if not afraid and others.size() > 1:
			target = at + (target - at).rotated(SPREAD[others.find(e) % SPREAD.size()])
		for o: EnemyBase in others:
			var gap: Vector2 = pos - o.global_position
			if o != e and gap.length() < 42.0:
				target += gap.normalized() * 40.0
	if float(m["gap"]) <= 0.0 and dist < SIGHT and not (m["plan"] == &"menyergap" and dist > 90.0) and busy(e).size() < MAX_BUSY:
		if _begin(e, think(e, player)):
			return true
	if speed <= 0.0 or pos.distance_to(target) < 6.0:
		_stand(e, &"idle")
	else:
		_go(e, target - pos, speed, delta)
	return true


func _go(e: EnemyBase, want: Vector2, speed: float, delta: float) -> void:
	var water: Vector2 = field.water_near(e.global_position, 24.0) if not _think.has(e.get_instance_id()) or float(_think[e.get_instance_id()]) <= delta else Vector2.ZERO
	var dir: Vector2 = want.normalized() - water.normalized() * 1.4 if water != Vector2.ZERO else want
	_walk(e, dir, speed / e.data.move_speed, delta, false)


## Makan nyala terdekat; false = sudah selesai.
func _eat(e: EnemyBase, m: Dictionary, delta: float) -> bool:
	m["eating"] -= delta
	var pos: Vector2 = e.global_position
	var meal: Vector2 = Vector2.INF
	for p: Vector2 in field.flames():
		if not meal.is_finite() or p.distance_squared_to(pos) < meal.distance_squared_to(pos):
			meal = p
	if not meal.is_finite() or float(m["eating"]) <= 0.0 or e.hp >= int(float(e.max_hp) * 0.75):
		m["eating"] = 0.0
		m["gap"] = 0.5
		return false
	m["plan"] = &"makan"
	if pos.distance_to(meal) > 12.0:
		_go(e, meal - pos, 98.0, delta)
		return true
	field.eat(meal)
	var heal: int = maxi(1, roundi(float(e.max_hp) * EAT_HEAL))
	e.hp = mini(e.max_hp, e.hp + heal)
	e._update_hp_bar()
	DamageNumber.spawn(e.get_parent(), pos, "+%d" % heal, Color(0.55, 1.0, 0.55))
	return true


## Satu slime menghampiri teman yang padam dan menyalakannya lagi.
func _help(e: EnemyBase, m: Dictionary, delta: float) -> bool:
	var pal: EnemyBase = null
	var free: EnemyBase = null
	for o: EnemyBase in living():
		if is_soaked(o):
			if pal == null or o.global_position.distance_squared_to(e.global_position) < pal.global_position.distance_squared_to(e.global_position):
				pal = o
		elif free == null and o.state_machine.is_in(&"Chase"):
			free = o
	if pal == null or free != e or pal.global_position.distance_to(e.global_position) > 170.0:
		return false
	m["plan"] = &"menolong"
	if pal.global_position.distance_to(e.global_position) > 30.0:
		_go(e, pal.global_position - e.global_position, 74.0, delta)
		return true
	_stand(e, &"alert")
	var other: Dictionary = mind[pal.get_instance_id()]
	other["warm"] += delta
	if float(other["warm"]) > 0.7:
		_rekindle(pal, 0.9)
	return true

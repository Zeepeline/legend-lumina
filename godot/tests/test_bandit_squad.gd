extends SceneTree
## Regu bandit: membentuk regu, batas serangan, tahan tembakan, tipuan guling, tendangan,
## menyergap saat minum, nyali, menyerah/kabur, dan kapten (pusing, membangunkan).
## Godot --headless --fixed-fps 60 --path godot --script res://tests/test_bandit_squad.gd

const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const BanditBrain = preload("res://systems/enemies/bandit_brain.gd")

var _passed: int = 0
var _failed: int = 0
var _arena: Node2D = null
var _player: Node2D = null


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", msg)


func _initialize() -> void:
	call_deferred(&"_run")


func _add(kind: String, at: Vector2, raid: bool = false) -> EnemyBase:
	var e: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	e.data = load("res://data/enemies/%s.tres" % kind).duplicate() as EnemyData
	e.data.is_boss = false
	e.position = at
	if raid:
		e.set_meta(&"ch1b_raid_slaver", true)
	_arena.add_child(e)
	return e


func _setup(kinds: Array[String]) -> Array[EnemyBase]:
	CombatDirector.reset_all()
	_arena = Node2D.new()
	root.add_child(_arena)
	_player = Node2D.new()
	_player.add_to_group(&"player")
	_player.position = Vector2(300, 300)
	_arena.add_child(_player)
	var out: Array[EnemyBase] = []
	for i: int in kinds.size():
		out.append(_add(kinds[i], Vector2(400 + (i % 2) * 24, 262 + i * 26)))
	await _frames(3)
	return out


func _teardown() -> void:
	_arena.queue_free()
	await _frames(3)


func _frames(count: int) -> void:
	for i: int in count:
		CombatDirector._last_melee_release_ms = -10000 # jam dinding tidak ikut --fixed-fps
		CombatDirector._last_ranged_release_ms = -10000
		await physics_frame


func _fight(brain: RefCounted, seconds: float, each: Callable = Callable()) -> int:
	var most: int = 0
	for i: int in int(seconds * 60.0):
		if each.is_valid():
			each.call(i)
		var busy: int = 0
		for e: EnemyBase in brain.living():
			if (e.state_machine.is_in(&"Windup") or e.state_machine.is_in(&"Attack")) and not e.strike.has("fake") and e.strike.get("act", &"") not in [&"panah", &"bangun", &""]:
				busy += 1
		most = maxi(most, busy)
		await _frames(1)
	return most


func _plans(brain: RefCounted, key: StringName) -> int:
	return int(brain.stats["plans"].get(key, 0))


func _run() -> void:
	await _test_muster()
	await _test_fight()
	await _test_tricks()
	await _test_nerve()
	await _test_captain()
	print("Test Bandit Squad: %d lolos, %d gagal" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_muster() -> void:
	var list: Array[EnemyBase] = await _setup(["slaver", "bandit_archer", "slaver"])
	_assert(list[0].pack_brain is BanditBrain and list[1].pack_brain == list[0].pack_brain and list[2].pack_brain == list[0].pack_brain, "tiga bandit berdekatan jadi satu regu")
	_assert(_arena.get_children().filter(func(n: Node) -> bool: return n is EnemyBase).size() == 3, "di luar dunia benua tidak ada teman tambahan")
	var raid: EnemyBase = _add("slaver", Vector2(420, 300), true)
	var far: EnemyBase = _add("bandit_archer", Vector2(1800, 300))
	await _frames(3)
	_assert(raid.pack_brain == null, "bandit penjarah cerita tetap AI lama")
	_assert(far.pack_brain == null, "pemanah sendirian tetap AI lama")
	await _teardown()


func _test_fight() -> void:
	var list: Array[EnemyBase] = await _setup(["slaver", "bandit_archer", "slaver"])
	var brain: RefCounted = list[0].pack_brain
	var most: int = await _fight(brain, 24.0)
	_assert(most >= 1 and most <= 2, "paling banyak dua serangan dekat: %d" % most)
	_assert(_plans(brain, &"kepung") > 0, "mengepung: %s" % [brain.stats["plans"]])
	_assert(_plans(brain, &"panah") > 0, "memberi ruang pada pemanah")
	_assert(_plans(brain, &"umpan") > 0, "memancing")
	_assert(brain.living().size() == 3, "tidak saling menghabisi")
	var archer: EnemyBase = list[1]
	brain._cancel()
	archer.position = _player.position + Vector2(110, 0)
	list[0].position = _player.position + Vector2(60, 0)
	_assert(brain.friend_in(archer, archer.global_position, _player.global_position) == list[0], "teman di garis tembak terlihat")
	await _teardown()


func _test_tricks() -> void:
	var list: Array[EnemyBase] = await _setup(["slaver", "bandit_archer", "slaver"])
	var brain: RefCounted = list[0].pack_brain
	await _fight(brain, 0.4)
	for i: int in 3:
		brain.saw_roll(true)
	_assert(brain.think(_player)["k"] == &"tunggu", "sering berguling: pancing gulingan dulu")
	brain._start_plan(&"tunggu", brain._by_distance(brain._goloks(), _player))
	var faked: Array[bool] = [false]
	await _fight(brain, 3.0, func(_i: int) -> void:
		for e: EnemyBase in brain.living():
			if e.strike.has("fake") and not faked[0]:
				faked[0] = true
				brain.saw_roll(true)
	)
	_assert(faked[0], "ayunan palsu dilakukan")
	brain._cancel()
	brain._next = 99.0
	await _fight(brain, 1.2)
	brain.habit["spam"] = 3.0
	var golok: EnemyBase = list[0]
	var before: int = golok.hp
	golok.apply_direct_damage(12, false, Vector2(100, 0))
	_assert(golok.hp == before and _plans(brain, &"tendang") == 1, "tebasan beruntun dihindari")
	var kicked: Array[bool] = [false]
	await _fight(brain, 1.0, func(_i: int) -> void: kicked[0] = kicked[0] or golok.strike.get("act", &"") == &"tendang")
	_assert(kicked[0], "lalu menendang")
	brain._cancel()
	brain._next = 99.0
	var archer: EnemyBase = list[1]
	for i: int in 200:
		if brain._free(archer):
			break
		await _frames(1)
	_assert(brain._swing(archer, _player, 0.3, &"tendang") and archer._pixel_rig.current_action == "kick", "pemanah yang didekati menendang, bukan menarik busur")
	await _fight(brain, 1.2)
	brain.saw_drink(_player)
	_assert(brain.squad["k"] == &"minum", "menyergap saat pemain minum")
	await _teardown()


func _test_nerve() -> void:
	var list: Array[EnemyBase] = await _setup(["slaver", "bandit_archer", "slaver"])
	var brain: RefCounted = list[0].pack_brain
	await _fight(brain, 0.3)
	list[0].apply_direct_damage(9999, false, Vector2.ZERO)
	_assert(list[0].state_machine.is_in(&"Dead") and list[0].is_kneeling(), "yang kalah berlutut, bukan mati")
	_assert(brain.living().size() == 2, "regu berkurang")
	list[1].apply_direct_damage(9999, false, Vector2.ZERO)
	await _fight(brain, 0.4)
	_assert(is_instance_valid(list[2]) and float(brain.mind.get(list[2].get_instance_id(), {}).get("nerve", 0.0)) < 40.0, "yang tersisa gentar")
	if brain.living().size() == 1:
		brain._scare(list[2], 30.0)
	await _fight(brain, 1.5)
	_assert(list[2].hp <= 0 and list[2].yield_mode == &"flee" and not list[2].is_kneeling(), "lalu kabur")
	await _frames(400)
	_assert(not is_instance_valid(list[0]) and not is_instance_valid(list[2]), "semuanya pergi dan dibersihkan")
	await _teardown()


func _test_captain() -> void:
	var list: Array[EnemyBase] = await _setup(["slaver_captain", "slaver", "bandit_archer", "slaver"])
	var brain: RefCounted = list[0].pack_brain
	var cap: EnemyBase = list[0]
	_assert(brain != null and brain.leader == cap, "kapten memimpin")
	var most: int = await _fight(brain, 10.0)
	_assert(most <= 2, "bersama kapten pun paling banyak dua: %d" % most)
	_assert(_plans(brain, &"terjang") + _plans(brain, &"hantam") > 0, "kapten menyerang: %s" % [brain.stats["plans"]])
	for e: EnemyBase in brain.living():
		brain._scare(e, 100.0)
	await _fight(brain, 0.5)
	_assert(brain.living().size() == 4, "selama kapten tegak tidak ada yang kabur")
	list[1].apply_direct_damage(9999, false, Vector2.ZERO)
	await _fight(brain, 8.0, func(_i: int) -> void: _player.position = cap.position + Vector2(-80, 0))
	_assert(int(brain.stats.get("raised", 0)) == 1 and brain.living().size() == 4, "kapten membangunkan satu anak buah: %s" % [brain.stats])
	var wall: StaticBody2D = StaticBody2D.new()
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(20, 300)
	wall.add_child(shape)
	wall.collision_layer = 1
	for e: EnemyBase in brain.living():
		if e != cap:
			e.queue_free()
	await _frames(3)
	cap.position = Vector2(700, 300)
	wall.position = Vector2(760, 300)
	_arena.add_child(wall)
	_player.position = Vector2(830, 300)
	brain._camp = cap.position
	for i: int in 240:
		if brain._free(cap):
			break
		await _frames(1)
	brain._m(cap)["cool"] = 9.0
	_assert(brain._swing(cap, _player, 0.2, &"terjang"), "kapten menerjang")
	await _fight(brain, 0.9)
	_assert(brain._m(cap)["mode"] == &"pusing", "menabrak dinding membuatnya pusing")
	var before: int = cap.hp
	cap.set_punishable(false)
	cap.apply_direct_damage(10, false, Vector2.ZERO)
	_assert(before - cap.hp == 20, "pusing: damage dua kali lipat (%d)" % (before - cap.hp))
	cap.apply_direct_damage(9999, false, Vector2.ZERO)
	_assert(cap.is_kneeling(), "kapten pun menyerah, tidak mati")
	await _teardown()

extends SceneTree
## Otak kawanan: belajar arah hindar, menjebak, terkecoh, menipu, panik, dan pulih jadi soliter.
## Godot --headless --fixed-fps 60 --path godot --script res://tests/test_pack_brain.gd

const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const KINDS: Array[String] = ["shroom", "sand_blob", "moss_ball", "water_drop", "living_pebble", "cloud_pudding"]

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


func _setup(kind: String) -> EnemyBase:
	CombatDirector.reset_all()
	_arena = Node2D.new()
	root.add_child(_arena)
	_player = Node2D.new()
	_player.add_to_group(&"player")
	_player.position = Vector2(300, 300)
	_arena.add_child(_player)
	var host: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	host.data = load("res://data/enemies/%s.tres" % kind) as EnemyData
	host.position = Vector2(300, 220)
	_arena.add_child(host)
	for i: int in 3:
		await physics_frame
	return host


func _teardown() -> void:
	_arena.queue_free()
	for i: int in 3:
		await physics_frame


## Pemain tiruan menggeser diri tegak lurus saat penyerang ancang-ancang/menyerang.
func _fight(host: EnemyBase, style: String, seconds: float) -> Dictionary:
	var brain: RefCounted = host.pack_brain
	var seen: Dictionary = {"sides": {}, "max_attackers": 0, "trap_gap": 999.0}
	var last: EnemyBase = null
	var moved: float = 0.0
	for i: int in int(seconds * 60.0):
		CombatDirector._last_melee_release_ms = -10000 # jam dinding tidak ikut --fixed-fps
		var atk: EnemyBase = brain.attacker
		if brain.phase == brain.Phase.STRIKE and atk != null:
			if last != atk or brain._t < 0.02:
				moved = 0.0
				last = atk
			var which: String = style
			if style == "kecoh":
				which = "left" if brain.side != &"left" else "right"
			var begin: float = 0.0 if style == "cepat" else atk.data.windup_sec * 0.7
			if which == "cepat":
				which = "left"
			if brain._t >= begin and moved < 50.0:
				_player.position += brain.side_vector(brain._lock_face, StringName(which)) * 3.2
				moved += 3.2
		var trap: EnemyBase = brain.trapper
		if trap != null and trap.state_machine.is_in(&"Attack"):
			seen["trap_gap"] = minf(float(seen["trap_gap"]), trap.global_position.distance_to(_player.global_position))
		if brain.side != &"":
			seen["sides"][brain.side] = true
		var busy: int = 0
		for e: EnemyBase in brain.living():
			e.home_pos = _player.global_position # arena uji tanpa batas leash
			if CombatDirector.has_token(e):
				busy += 1
		seen["max_attackers"] = maxi(int(seen["max_attackers"]), busy)
		await physics_frame
	return seen


func _run() -> void:
	for kind: String in KINDS:
		var host: EnemyBase = await _setup(kind)
		var size: int = host.data.pack_size
		_assert(host.get_pack_members().size() == size, "%s berkelompok %d" % [kind, size])
		for which: String in ["left", "right"]:
			if which == "right":
				await _teardown()
				host = await _setup(kind)
			var seen: Dictionary = await _fight(host, which, 25.0)
			var brain: RefCounted = host.pack_brain
			var info: String = "%s/%s %s %s" % [kind, which, brain.stats, seen]
			_assert(seen["sides"].has(StringName(which)) and seen["sides"].size() == 1, "jebakan di sisi kebiasaan: " + info)
			_assert(int(seen["max_attackers"]) == 2, "tepat dua penyerang saat menjebak: " + info)
			_assert(int(brain.stats["fooled"]) == 0, "pemain satu arah tidak mengecoh: " + info)
			# Hitbox musuh 13 px + hurtbox pemain: jebakan harus benar-benar sampai.
			_assert(float(seen["trap_gap"]) < 20.0, "terkaman penjebak sampai ke pemain: " + info)
			print(info)
		await _teardown()

	# Pemain yang berbelok saat dijebak membuat keduanya lengah.
	var h: EnemyBase = await _setup("shroom")
	await _fight(h, "kecoh", 25.0)
	_assert(int(h.pack_brain.stats["fooled"]) > 0, "jebakan bisa dikecoh: %s" % h.pack_brain.stats)
	await _teardown()

	# Menghindar terlalu cepat memancing serangan tipuan.
	h = await _setup("shroom")
	await _fight(h, "cepat", 25.0)
	_assert(h.pack_brain.stats["plans"].has(&"tipuan"), "menghindar terlalu cepat dibalas tipuan: %s" % h.pack_brain.stats)

	# Pemimpin tumbang: panik, pemimpin baru, ingatan separuh; yang terakhir kembali soliter.
	var brain2: RefCounted = h.pack_brain
	var before: float = brain2.memory[&"left"]
	h.apply_direct_damage(9999, false, Vector2.ZERO)
	_assert(brain2.panic_left > 0.0 and brain2.leader != h, "pemimpin tumbang membuat panik")
	var far: float = brain2.leader.global_position.distance_to(_player.global_position)
	for i: int in 60:
		await physics_frame
	_assert(brain2.leader.global_position.distance_to(_player.global_position) > far, "kawanan menjauh saat panik")
	for i: int in 60 * 4:
		await physics_frame
	_assert(brain2.panic_left <= 0.0 and brain2.memory[&"left"] < before * 0.6, "panik selesai, ingatan memudar")
	var rest: Array[EnemyBase] = brain2.living()
	_assert(rest.size() == 3, "tiga jamur tersisa")
	rest[1].apply_direct_damage(9999, false, Vector2.ZERO)
	rest[2].apply_direct_damage(9999, false, Vector2.ZERO)
	for i: int in 60 * 4:
		await physics_frame
	_assert(is_instance_valid(rest[0]) and rest[0].pack_brain == null, "yang terakhir kembali soliter")
	await _teardown()

	print("Test Pack Brain: %d lolos, %d gagal" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

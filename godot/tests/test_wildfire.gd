extends SceneTree
## Api liar + otak slime bara di arena tiruan: potong jalan, dorong, makan, padam, ledakan, dan hujan.
## Godot --headless --fixed-fps 60 --path godot --script res://tests/test_wildfire.gd

const FAKE_FIELD: String = """
extends "res://systems/world/wildfire.gd"
var raining: bool = false
var river: float = 99999.0

func configure(_world: Node) -> void:
	pass

func is_raining() -> bool:
	return raining

func kind_at(point: Vector2) -> Kind:
	return Kind.WATER if point.x > river else Kind.GRASS
"""
const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const EmberBrain = preload("res://systems/enemies/ember_brain.gd")
const SLIME: EnemyData = preload("res://data/enemies/ember_slime.tres")

var _passed: int = 0
var _failed: int = 0
var _arena: Node2D = null
var _player: Node2D = null
var _field: Node2D = null


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", msg)


func _initialize() -> void:
	call_deferred(&"_run")


func _setup(size: int) -> EnemyBase:
	CombatDirector.reset_all()
	_arena = Node2D.new()
	root.add_child(_arena)
	_player = Node2D.new()
	_player.add_to_group(&"player")
	_player.position = Vector2(300, 300)
	_arena.add_child(_player)
	var script: GDScript = GDScript.new()
	script.source_code = FAKE_FIELD
	script.reload()
	_field = script.new() as Node2D
	_arena.add_child(_field)
	var host: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	host.data = SLIME
	host.pack_limit = size
	host.position = Vector2(300, 215)
	_arena.add_child(host)
	for i: int in 3:
		await physics_frame
	return host


func _teardown() -> void:
	_arena.queue_free()
	for i: int in 3:
		await physics_frame


func _free_tokens() -> void: # jam dinding tidak ikut --fixed-fps
	CombatDirector._last_melee_release_ms = -10000
	CombatDirector._last_ranged_release_ms = -10000


func _fight(brain: RefCounted, seconds: float, walk: Vector2 = Vector2.ZERO) -> int:
	var most: int = 0
	for i: int in int(seconds * 60.0):
		_free_tokens()
		_player.position += walk / 60.0
		var winding: int = 0
		for e: EnemyBase in brain.living():
			e.home_pos = _player.global_position
			if e.state_machine.is_in(&"Windup") or e.state_machine.is_in(&"Attack"):
				winding += 1
		most = maxi(most, winding)
		await physics_frame
	return most


func _run() -> void:
	await _test_fire()
	await _test_pack()
	await _test_soak_and_eat()
	await _test_push()
	await _test_old_pattern()
	print("Test Wildfire: %d lolos, %d gagal" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_fire() -> void:
	var host: EnemyBase = await _setup(1)
	host.queue_free()
	_field.set_physics_process(false)
	var cell: Vector2i = Vector2i(5, 5)
	_assert(_field.ignite(cell), "rumput menyala")
	_assert(not _field.ignite(cell), "petak yang sama tidak menyala dua kali")
	_field.step(0.3, null)
	_assert(not _field.burning(_field.center_of(cell)), "masih membara, belum melukai")
	_field.step(0.5, null)
	_assert(_field.burning(_field.center_of(cell)), "menyala setelah 0,6 detik")
	_field.step(5.0, null)
	_assert(_field.fire.is_empty() and _field.burnt.has(cell) and not _field.can_burn(cell), "hangus dan tidak bisa terbakar lagi")
	_field.step(41.0, null)
	_assert(_field.can_burn(cell), "rumput tumbuh lagi")
	for i: int in 80:
		_field.ignite(Vector2i(i, 30))
	_assert(_field.fire.size() <= _field.MAX_FIRE, "jumlah api dibatasi: %d" % _field.fire.size())
	_field.fire.clear()
	_field.slash(Vector2(400, 400), Vector2.RIGHT)
	_assert(_field.cut.size() >= 4, "tebasan memotong rumput")
	_assert(not _field.can_burn(_field.cut.keys()[0]), "rumput yang ditebas menahan api")
	_field.raining = true
	_assert(not _field.ignite(Vector2i(70, 70)), "hujan mencegah api")
	await _teardown()


func _test_pack() -> void:
	var host: EnemyBase = await _setup(3)
	_assert(host.pack_brain is EmberBrain, "slime bara memakai otak medan")
	_assert(host.get_pack_members().size() == 3, "bertiga di medan terbuka")
	_assert(host.max_hp == 44, "HP tiap ekor diturunkan: %d" % host.max_hp)
	var brain: RefCounted = host.pack_brain
	var most: int = await _fight(brain, 14.0, Vector2(14, 5))
	_assert(most >= 1 and most <= 2, "paling banyak dua yang beraksi: %d" % most)
	_assert(int(brain.stats["plans"].get(&"potong", 0)) > 0, "memotong jalan: %s" % [brain.stats["plans"]])
	_assert(int(_field.stats["burn"]) >= 4, "rumput benar-benar terbakar")
	_field.raining = true
	_field.fire.clear()
	brain.stats["plans"] = {}
	await _fight(brain, 5.0)
	_assert(int(brain.stats["plans"].get(&"potong", 0)) == 0, "hujan: tidak memotong jalan")
	var second: EnemyBase = host.get_pack_members()[1]
	host.apply_direct_damage(9999, false, Vector2.ZERO)
	_assert(brain.living().size() == 2 and brain.leader == second and second.pack_brain == brain, "sisa kawanan tetap cerdas")
	await _teardown()


func _test_soak_and_eat() -> void:
	var host: EnemyBase = await _setup(3)
	var brain: RefCounted = host.pack_brain
	await _fight(brain, 0.5)
	_field.wet = 9.0
	host.apply_direct_damage(4, false, Vector2.ZERO)
	_assert(brain.is_soaked(host), "pukulan pemain basah memadamkan slime")
	_assert(float(_field.wet) < 9.0, "basah berkurang")
	var before: int = host.hp
	host.apply_direct_damage(5, false, Vector2.ZERO)
	_assert(before - host.hp == 10, "padam: damage dua kali lipat (%d)" % (before - host.hp))
	_field.wet = 0.0
	var healed: bool = false
	for i: int in 200:
		await _fight(brain, 1.0 / 60.0)
		if not brain.is_soaked(host):
			healed = i < 190
			break
	_assert(healed, "dinyalakan teman sebelum waktunya")
	host.hp = 12
	for x: int in 4:
		_field.ignite(_field.cell_of(host.global_position) + Vector2i(x - 2, -2))
	for m: Dictionary in brain.mind.values():
		m["gap"] = 9.0
	await _fight(brain, 3.0)
	_assert(host.hp > 12, "memakan api memulihkan HP: %d" % host.hp)
	await _teardown()


func _test_push() -> void:
	var host: EnemyBase = await _setup(1)
	var brain: RefCounted = host.pack_brain
	_assert(brain is EmberBrain and host.max_hp == 68, "seekor tetap HP penuh")
	host.position = _player.position + Vector2(-60, 0)
	for y: int in range(-1, 2):
		_field.ignite(_field.cell_of(_player.position + Vector2(30, float(y) * 16.0)))
	await _fight(brain, 0.1)
	_assert(brain.think(host, _player)["act"] == &"dorong", "api di belakang pemain: mendorong")
	_field.river = _player.position.x + 20.0
	_field.fire.clear()
	brain.since_cut = 0.0
	_assert(brain.think(host, _player)["act"] != &"dorong", "tanpa api tidak mendorong")
	await _teardown()


func _test_old_pattern() -> void:
	CombatDirector.reset_all()
	_arena = Node2D.new()
	root.add_child(_arena)
	var host: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	host.data = SLIME
	_arena.add_child(host)
	for i: int in 3:
		await physics_frame
	_assert(host.pack_brain == null, "di luar Benua memakai pola lama")
	host.prepare_attack_pattern()
	_assert(host.uses_ranged_attack(), "pola lama utuh")
	await _teardown()

extends SceneTree
## Regu bandit dan slime bara melawan Player asli di dunia benua asli (hutan dan padang terbuka).
## Godot --headless --fixed-fps 60 --path godot --script res://tests/test_smart_mobs_world.gd

const BanditBrain = preload("res://systems/enemies/bandit_brain.gd")
const EmberBrain = preload("res://systems/enemies/ember_brain.gd")
const Wildfire = preload("res://systems/world/wildfire.gd")

var _passed: int = 0
var _failed: int = 0
var _world: BenuaWorld = null
var _player: Player = null


func _initialize() -> void:
	_run.call_deferred()


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", label)


func _frames(count: int, heal: bool = true) -> void:
	for i: int in count:
		CombatDirector._last_melee_release_ms = -10000
		CombatDirector._last_ranged_release_ms = -10000
		if heal:
			GameStateStore.ref.hp = 100
		await physics_frame


func _bandits() -> Array[EnemyBase]:
	var out: Array[EnemyBase] = []
	for node: Node in get_nodes_in_group(&"enemies"):
		var e: EnemyBase = node as EnemyBase
		if e != null and e.data.id in BanditBrain.IDS and e.hp > 0:
			out.append(e)
	return out


func _run() -> void:
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	_world = BenuaWorld.new()
	root.add_child(_world)
	_world.get_node("Chunks/SlimeLiar").set_physics_process(false)
	_player = _world.start_at(&"forest") as Player
	await _frames(20)
	await _test_bandits()
	await _test_slimes()
	_world.cleanup()
	_world.queue_free()
	await process_frame
	print("Test Smart Mobs World: %d lolos, %d gagal" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_bandits() -> void:
	var squads: Dictionary = {}
	for e: EnemyBase in _bandits():
		if e.pack_brain != null:
			squads[e.pack_brain] = true
	_check(squads.size() >= 2, "hutan punya beberapa regu: %d" % squads.size())
	for brain: RefCounted in squads:
		var goloks: int = brain._goloks().size()
		_check(goloks == 2 and brain._one(&"bandit_archer") != null, "regu lengkap dua golok satu pemanah: %d" % goloks)
	var fight: RefCounted = squads.keys()[0]
	var host: EnemyBase = fight.leader
	_player.global_position = host.global_position + Vector2(0, 70)
	await _frames(60 * 14)
	var plans: Dictionary = fight.stats["plans"]
	_check(plans.size() >= 2, "regu bertarung dengan Player asli: %s" % [plans])
	print("regu hutan: ", fight.stats)
	for e: EnemyBase in fight.living():
		e.apply_direct_damage(9999, false, Vector2.ZERO)
	await _frames(60 * 7)
	_check(fight.living().is_empty(), "regu selesai")


func _test_slimes() -> void:
	var mobs: Node2D = _world.get_node("Chunks/SlimeLiar") as Node2D
	var field: Node2D = Wildfire.find_for(mobs)
	var spot: Vector2 = Vector2.INF
	var base: Vector2 = Vector2(WorldLayout.get_rect(&"forest").position)
	for i: int in 400:
		var at: Vector2 = base + Vector2.from_angle(float(i) * 0.7) * (500.0 + float(i) * 6.0)
		if WorldLayout.region_at(at) != &"" or not ContinentGeography.is_land(at):
			continue
		_world.get_continent_terrain().update_at(at, true)
		field._kinds.clear()
		var open: bool = true
		for j: int in 16:
			open = open and field.kind_at(at + Vector2.from_angle(TAU * float(j % 8) / 8.0) * (40.0 + 60.0 * float(j / 8))) == Wildfire.Kind.GRASS
		if open:
			spot = at
			break
	_check(spot.is_finite(), "ada padang rumput terbuka")
	if not spot.is_finite():
		return
	_player.global_position = spot
	await _frames(5)
	var slime: EnemyBase = mobs._spawn(Vector2i(3, 3), spot + Vector2(70, -30), 6) as EnemyBase
	for member: EnemyBase in slime.get_pack_members():
		member.queue_free()
	slime.queue_free()
	await _frames(3)
	slime = load("res://systems/enemies/enemy_base.tscn").instantiate() as EnemyBase
	slime.data = load("res://data/enemies/ember_slime.tres") as EnemyData
	slime.pack_limit = 6
	slime.position = spot + Vector2(80, -30)
	mobs.add_child(slime)
	await _frames(5)
	_check(slime.pack_brain is EmberBrain and slime.get_pack_members().size() == 3, "tiga slime bara di padang")
	var brain: RefCounted = slime.pack_brain
	await _frames(60 * 16)
	print("slime padang: ", brain.stats, " api: ", field.stats)
	_check(int(field.stats["burn"]) > 4, "rumput terbakar sungguhan")
	for e: EnemyBase in brain.living():
		e.queue_free()
	await _frames(150) # bara dan dahan terakhir selesai dulu
	GameStateStore.ref.hp = 100
	field.wet = 0.0
	field.fire.clear()
	field.burnt.clear()
	field.cut.clear()
	_check(field.ignite(Wildfire.cell_of(_player.global_position)), "rumput di kaki pemain menyala")
	_player.state_machine.transition_to(&"Idle")
	field.stats["hurt"] = 0
	await _frames(90, false)
	_check(int(field.stats["hurt"]) >= 1 and GameStateStore.ref.hp < 100 and not _player.state_machine.is_in(&"Hurt"), "api melukai tanpa menghentikan langkah: %d" % GameStateStore.ref.hp)

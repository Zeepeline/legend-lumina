extends SceneTree
## Burung liar: titik hinggap aman, mematuk, kabur dari MC & pohon tebang, kembali, dan hilang saat malam/hujan.

const TREE_SCENE: PackedScene = preload("res://systems/world/sprout_tree.tscn")
const FAR: Vector2 = Vector2(-9000.0, -9000.0)
const STEP: float = 1.0 / 30.0

var _passed: int = 0
var _failed: int = 0
var _started: bool = false


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run_all()
	return false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]WILD_BIRDS FAIL: %s[/color]" % msg)


func _run_all() -> void:
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	GameStateStore.ref.world_hour = 10.0
	for rid: StringName in WildBirdDatabase.SPOTS:
		await _test_region(rid)
	_test_behaviour()
	await _test_tree_scare()
	print("TEST_WILD_BIRDS: %d lolos, %d gagal" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _test_region(rid: StringName) -> void:
	var world: BenuaWorld = BenuaWorld.new()
	world._chunks_root = Node2D.new()
	root.add_child(world._chunks_root)
	world._load_region(rid)
	var chunk: Node2D = world._loaded_chunks.get(rid) as Node2D
	var birds: WildBirds = chunk.get_node_or_null("YSorted/WildBirds") as WildBirds
	_assert(birds != null, "%s punya burung" % rid)
	if birds == null:
		return
	birds.set_process(false)
	await physics_frame
	await physics_frame
	var space: PhysicsDirectSpaceState2D = chunk.get_world_2d().direct_space_state
	for bird: WildBirds.Bird in birds.get_birds():
		_assert((bird.global_position - chunk.global_position).is_equal_approx(bird.home), "%s %s koordinat" % [rid, bird.home])
		if bird.perch > 0.0:
			continue
		var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
		query.position = bird.global_position
		query.collision_mask = 1 | 128
		var hits: Array[Dictionary] = space.intersect_point(query, 4)
		_assert(hits.is_empty(), "%s %s bukan di air atau benda padat: %s" % [rid, bird.home, hits])
	WorldEnvBinder.attach_to_region(chunk, rid)
	_assert(chunk.get_node("YSorted").find_children("WildBirds*", "", false, false).size() == 1, "%s tidak dobel" % rid)
	world._chunks_root.free()
	world.free()


func _test_behaviour() -> void:
	var birds: WildBirds = _make_birds(&"lake")
	var total: int = birds.get_birds().size()
	var pecked: bool = false
	for _i: int in 600:
		birds.tick(STEP, FAR, Rect2())
		for bird: WildBirds.Bird in birds.get_birds():
			pecked = pecked or bird.body.frame % WildBirds.COLUMNS == WildBirds.FRAME_PECK
	_assert(pecked, "burung mematuk")
	_assert(birds.count_in_mode(WildBirds.Mode.RESTING) == total, "tenang kalau MC jauh")

	var target: WildBirds.Bird = birds.get_birds()[0]
	var near: Vector2 = target.home + Vector2(-30.0, 0.0)
	_run(birds, 0.6, near)
	_assert(target.mode == WildBirds.Mode.FLEEING and target.position.x > target.home.x, "kabur menjauhi MC")
	_assert(target.lift > 5.0 and target.body.z_index > 0, "terbang di atas benda lain")
	_run(birds, 20.0, near)
	_assert(target.mode == WildBirds.Mode.AWAY and not target.visible, "tidak kembali selama MC di situ")
	_run(birds, 16.0, FAR)
	_assert(target.mode == WildBirds.Mode.RESTING and target.position.distance_to(target.home) <= 8.0, "kembali setelah MC pergi")
	_assert(is_equal_approx(target.body.modulate.a, 1.0) and target.visible, "terlihat penuh setelah kembali")

	_run(birds, 0.3, near)
	birds.set_out(false)
	birds.set_out(true)
	_run(birds, 4.0, FAR)
	_assert(target.mode != WildBirds.Mode.FLEEING, "tidak menggantung di udara saat cuaca berganti")
	birds.set_out(false)
	_run(birds, 12.0, FAR)
	_assert(birds.count_in_mode(WildBirds.Mode.AWAY) == total, "malam: semua pulang")
	birds.set_out(true)
	_run(birds, 14.0, FAR)
	_assert(birds.count_in_mode(WildBirds.Mode.RESTING) == total, "pagi: semua datang lagi")

	_run(birds, 0.4, near)
	birds.tick(STEP, FAR, Rect2(5000.0, 5000.0, 10.0, 10.0))
	_assert(birds.count_in_mode(WildBirds.Mode.RESTING) == total, "di luar layar langsung selesai")

	GameStateStore.ref.world_hour = 22.0
	birds.refresh_conditions(true)
	_assert(birds.count_in_mode(WildBirds.Mode.AWAY) == total, "peta dimuat malam hari: kosong")
	GameStateStore.ref.world_hour = 10.0
	birds.free()


func _test_tree_scare() -> void:
	var birds: WildBirds = _make_birds(&"forest")
	var tree_node: SproutTree = TREE_SCENE.instantiate() as SproutTree
	tree_node.name = "NatTree_BirdTest"
	tree_node.variant = "tall_dark"
	tree_node.position = Vector2(600.0, 540.0)
	root.add_child(tree_node)
	await process_frame
	tree_node.chop_hit(1, Vector2(560.0, 540.0))
	var after_chop: int = birds.count_in_mode(WildBirds.Mode.FLEEING)
	_assert(after_chop >= 1, "tebasan mengusir burung terdekat")
	tree_node.chop_hit(99, Vector2(560.0, 540.0))
	_assert(tree_node.is_felled() and birds.count_in_mode(WildBirds.Mode.FLEEING) > after_chop, "pohon tumbang mengusir lebih banyak")
	_assert(birds.count_in_mode(WildBirds.Mode.RESTING) > 0, "burung yang jauh tetap tenang")
	tree_node.free()
	birds.free()


func _make_birds(rid: StringName) -> WildBirds:
	var birds: WildBirds = WildBirds.new()
	birds.configure(rid)
	root.add_child(birds)
	birds.set_process(false)
	return birds


func _run(birds: WildBirds, seconds: float, player_pos: Vector2) -> void:
	for _i: int in int(seconds / STEP):
		birds.tick(STEP, player_pos, Rect2())

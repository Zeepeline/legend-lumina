extends SceneTree
## Api liar pada medan benua asli: permukiman aman, pohon terbakar menutup pohon aslinya,
## dahan jatuh, lalu pulih; tetap tertutup setelah petaknya dimuat ulang.
## Opsi DUMP=<berkas.json> menulis susunan gambar untuk diperiksa di luar Godot.

const Wildfire = preload("res://systems/world/wildfire.gd")

var _passed: int = 0
var _failed: int = 0
var _world: BenuaWorld = null
var _field: Node2D = null


func _initialize() -> void:
	_run.call_deferred()


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", label)


func _load_around(point: Vector2) -> void:
	_world.get_continent_terrain().update_at(point, true)


func _find_tree() -> Dictionary:
	var rect: Rect2 = Rect2(WorldLayout.get_rect(&"village")).grow(900.0)
	for y: int in range(int(rect.position.y), int(rect.end.y), 420):
		for x: int in range(int(rect.position.x), int(rect.end.x), 420):
			var point: Vector2 = Vector2(x, y)
			if WorldLayout.region_at(point) != &"" or not ContinentGeography.is_land(point):
				continue
			_load_around(point)
			_field._kinds.clear()
			var found: Dictionary = _field.tree_near(point, 200.0)
			if not found.is_empty():
				return found
	return {}


func _run() -> void:
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	_world = BenuaWorld.new()
	root.add_child(_world)
	_world.set_physics_process(false)
	var mobs: Node2D = _world.get_node("Chunks/SlimeLiar") as Node2D
	mobs.set_physics_process(false)
	_field = Wildfire.find_for(mobs)
	_check(_field != null, "api dibuat untuk dunia benua")
	var anchor: Node2D = Node2D.new()
	mobs.add_child(anchor)
	_check(Wildfire.find_for(anchor) == _field, "satu api dipakai bersama")
	anchor.queue_free()
	_field.set_physics_process(false)
	for rid: StringName in [&"village", &"desa_pertanian", &"ibu_kota"]:
		_check(_field.kind_at(Rect2(WorldLayout.get_rect(rid)).get_center()) == Wildfire.Kind.NONE, "%s tidak bisa terbakar" % rid)
		_check(not _field.ignite(Wildfire.cell_of(Vector2(WorldLayout.get_rect(rid).position) - Vector2(40, 40))), "%s: tepinya juga aman" % rid)
	_check(_field.kind_at(Rect2(WorldLayout.get_rect(&"deepwood")).get_center()) == Wildfire.Kind.POOL, "scene wilayah hanya api singkat")
	_field.stats["burn"] = 0
	var found: Dictionary = _find_tree()
	_check(not found.is_empty(), "ada pohon yang bisa terbakar di medan terbuka")
	if not found.is_empty():
		await _test_tree(found)
	await _test_slimes(found.get("at", Vector2.ZERO))
	_world.cleanup()
	_world.queue_free()
	await process_frame
	print("Test Wildfire World: %d lolos, %d gagal" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_tree(found: Dictionary) -> void:
	var at: Vector2 = found["at"]
	var sprite: Sprite2D = found["sprite"]
	_check(_field.light_tree(found), "pohon terbakar")
	_check(not sprite.visible, "pohon asli tertutup")
	var tree: Dictionary = _field.trees[Vector2i(at)]
	_check(tree["shadow"] != null and not (tree["shadow"] as Sprite2D).visible, "bayangannya ikut tertutup")
	_check(_field.tree_near(at, 4.0).is_empty(), "pohon yang sama tidak dinyalakan lagi")
	for i: int in 27:
		_field.step(0.1, null)
	_check(_field.limbs.size() == 1, "dahan pertama jatuh")
	for i: int in 24:
		_field.step(0.1, null)
	for x: int in 5:
		_field.ignite(Wildfire.cell_of(at) + Vector2i(x - 2, 1), 0.0)
		_field.ignite(Wildfire.cell_of(at) + Vector2i(x - 4, 2), 0.0)
	for i: int in 12:
		_field.step(0.1, null)
	_dump(at)
	for i: int in 60:
		_field.step(0.1, null)
	_check(tree["state"] == &"char", "jadi arang")
	_load_around(at + Vector2(6000, 0))
	await process_frame
	_field._scan = 0.0
	_field.step(0.1, null)
	_check(not (tree["node"] as Node2D).visible, "arang ikut hilang saat petaknya dilepas")
	_load_around(at)
	_field._scan = 0.0
	_field.step(0.1, null)
	var again: Sprite2D = tree["sprite"]
	_check(is_instance_valid(again) and not again.visible, "pohon asli tetap tertutup setelah petak dimuat ulang")
	_field.step(151.0, null)
	_check(tree["state"] == &"young", "tunas tumbuh")
	_field.step(31.0, null)
	_check(_field.trees.is_empty() and is_instance_valid(again) and again.visible, "pohon pulih seperti semula")


func _test_slimes(at: Vector2) -> void:
	var mobs: Node2D = _world.get_node("Chunks/SlimeLiar") as Node2D
	var slime: Node2D = mobs._spawn(Vector2i(9, 9), at + Vector2(60, 60), 6) as Node2D
	slime.data = load("res://data/enemies/ember_slime.tres")
	await process_frame
	await process_frame
	_check(slime.pack_brain != null, "slime medan terbuka punya otak")
	slime.queue_free()
	await process_frame


func _dump(at: Vector2) -> void:
	var path: String = OS.get_environment("DUMP")
	if path.is_empty():
		return
	var out: Dictionary = {"at": [at.x, at.y], "tiles": [], "sprites": [], "scorch": [], "flames": [], "carpet": []}
	var terrain: ContinentTerrain = _world.get_continent_terrain()
	for key: Vector2i in terrain._chunks:
		var chunk: Node2D = terrain._chunks[key]
		var ground: TileMapLayer = chunk.get_node("GroundTerrain")
		for cell: Vector2i in ground.get_used_cells():
			var pos: Vector2 = chunk.position + Vector2(cell) * 16.0
			if absf(pos.x - at.x) < 200.0 and absf(pos.y - at.y) < 160.0:
				var a: Vector2i = ground.get_cell_atlas_coords(cell)
				out["tiles"].append([pos.x, pos.y, a.x, a.y, ground.get_cell_source_id(cell)])
		for child: Node in chunk.get_node("Flora").get_children():
			var s: Sprite2D = child as Sprite2D
			if s != null and s.global_position.distance_to(at) < 320.0:
				out["sprites"].append([s.global_position.x, s.global_position.y, s.texture.resource_path, s.hframes, s.frame, s.offset.y, s.visible])
	for tree: Dictionary in _field.trees.values():
		var b: Sprite2D = tree["node"].body
		out["sprites"].append([b.global_position.x, b.global_position.y, b.texture.resource_path, b.hframes, b.frame, b.offset.y, true])
		out["tree"] = [tree["t"], tree["tall"]]
	for cell: Vector2i in _field.fire:
		out["scorch"].append([cell.x, cell.y, _field._mask(cell, _field._is_black), Wildfire._hash(cell) % 3, _field._is_black(cell)])
	for s: Sprite2D in _field._pool:
		if s.visible:
			out["flames"].append([s.position.x, s.position.y, s.frame_coords.x, s.frame_coords.y])
	FileAccess.open(path, FileAccess.WRITE).store_string(JSON.stringify(out))

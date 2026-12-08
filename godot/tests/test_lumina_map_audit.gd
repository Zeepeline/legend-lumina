extends SceneTree
## Pengujian otomatis LuminaMapAuditEngine, LuminaMapAuditDock, & plugin lumina_map_audit.

const LUMINA_TILESET_PATH: String = "res://maps/tilesets/lumina_overworld.tres"
const NPC_SCRIPT_PATH: String = "res://systems/npc/npc.gd"
const CHEST_SCRIPT_PATH: String = "res://systems/world/chest.gd"
const ENEMY_SCRIPT_PATH: String = "res://systems/enemies/enemy_base.gd"
const PORTAL_SCRIPT_PATH: String = "res://systems/world/portal.gd"
const SPAWN_SCRIPT_PATH: String = "res://systems/world/spawn_point.gd"
const SPROUT_TREE_SCENE_PATH: String = "res://systems/world/sprout_tree.tscn"
const PLUGIN_SCRIPT_PATH: String = "res://addons/lumina_map_audit/plugin.gd"

var _passed: int = 0
var _failed: int = 0
var _started: bool = false
var _finished: bool = false


func _process(_delta: float) -> bool:
	if _finished:
		return true
	if not _started:
		_started = true
		call_deferred(&"_run_all")
	return false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]MAP_AUDIT FAIL: %s[/color]" % msg)


func _run_all() -> void:
	await process_frame
	_test_synthetic_stuck_and_bridge()
	_test_synthetic_tree_door_and_schedule()
	_test_real_maps_audit()
	_test_dock_and_plugin_load()

	print_rich(
		"[color=cyan]TEST_LUMINA_MAP_AUDIT: %d lolos, %d gagal[/color]" % [_passed, _failed]
	)
	_finished = true
	quit(1 if _failed > 0 else 0)


func _add_solid_wall(parent: Node, node_name: String, pos: Vector2, sz: Vector2) -> StaticBody2D:
	var sb: StaticBody2D = StaticBody2D.new()
	sb.name = node_name
	sb.position = pos
	sb.collision_layer = 1
	var cs: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = sz
	cs.shape = rect
	sb.add_child(cs)
	parent.add_child(sb)
	return sb


func _test_synthetic_stuck_and_bridge() -> void:
	var ts: TileSet = ResourceLoader.load(LUMINA_TILESET_PATH) as TileSet
	var root_n: Node2D = Node2D.new()
	root_n.scene_file_path = "res://maps/river.tscn"

	var terrain: TileMapLayer = TileMapLayer.new()
	terrain.name = &"GroundTerrain"
	terrain.tile_set = ts
	root_n.add_child(terrain)

	for y: int in 20:
		for x: int in 20:
			var ac: Vector2i = Vector2i(12, 0) if y >= 10 and y <= 12 else Vector2i(0, 0)
			terrain.set_cell(Vector2i(x, y), 0, ac)

	_add_solid_wall(root_n, "TestWall", Vector2(80.0, 80.0), Vector2(40.0, 40.0))

	# NPC terjebak di TestWall
	var stuck_npc: CharacterBody2D = CharacterBody2D.new()
	stuck_npc.name = "StuckVillager"
	stuck_npc.position = Vector2(80.0, 80.0)
	stuck_npc.set_script(ResourceLoader.load(NPC_SCRIPT_PATH))
	root_n.add_child(stuck_npc)

	# Enemy & Chest di atas air tanpa jembatan (Chest terjebak air)
	var water_chest: StaticBody2D = StaticBody2D.new()
	water_chest.name = "WaterChest"
	water_chest.position = Vector2(48.0, 176.0)
	water_chest.set_script(ResourceLoader.load(CHEST_SCRIPT_PATH))
	water_chest.set(&"chest_id", &"test_chest")
	root_n.add_child(water_chest)

	# Spawn di atas jembatan buatan -> harus AMAN (tidak dihitung terjebak air)
	var bridge: Sprite2D = Sprite2D.new()
	bridge.name = "Bridge_0"
	bridge.centered = true
	bridge.position = Vector2(200.0, 176.0)
	bridge.scale = Vector2(1.0, 1.0)
	root_n.add_child(bridge)

	var spawns: Node2D = Node2D.new()
	spawns.name = &"SpawnPoints"
	root_n.add_child(spawns)
	var bridge_spawn: Marker2D = Marker2D.new()
	bridge_spawn.name = "FromBridge"
	bridge_spawn.position = Vector2(200.0, 176.0)
	bridge_spawn.set_script(ResourceLoader.load(SPAWN_SCRIPT_PATH))
	spawns.add_child(bridge_spawn)

	var res: Dictionary = LuminaMapAuditEngine.run_audit(root_n, {"region_id": "river"})
	var summary: Dictionary = res["summary"] as Dictionary
	var issues: Array = res["issues"] as Array
	_assert(int(summary["stuck"]) == 2, "terdeteksi tepat 2 entitas terjebak (NPC wall + Chest air)")
	var bridge_flagged: bool = false
	for iv: Variant in issues:
		if str((iv as Dictionary).get("title", "")).contains("FromBridge"):
			bridge_flagged = true
	_assert(not bridge_flagged, "Spawn di atas Bridge_0 tidak dianggap terjebak air")

	root_n.free()


func _test_synthetic_tree_door_and_schedule() -> void:
	var ts: TileSet = ResourceLoader.load(LUMINA_TILESET_PATH) as TileSet
	var root_n: Node2D = Node2D.new()
	root_n.scene_file_path = "res://maps/village.tscn"

	var terrain: TileMapLayer = TileMapLayer.new()
	terrain.name = &"GroundTerrain"
	terrain.tile_set = ts
	root_n.add_child(terrain)

	for y: int in 70:
		for x: int in 70:
			var ac: Vector2i = Vector2i(4, 0) if x == 2 else Vector2i(0, 0)
			terrain.set_cell(Vector2i(x, y), 0, ac)

	var ysorted: Node2D = Node2D.new()
	ysorted.name = &"YSorted"
	root_n.add_child(ysorted)

	# PakDarto (jadwal ada di NpcScheduleDatabase) ditempatkan aman di (100, 100)
	var darto: CharacterBody2D = CharacterBody2D.new()
	darto.name = "PakDarto"
	darto.position = Vector2(100.0, 100.0)
	darto.set_script(ResourceLoader.load(NPC_SCRIPT_PATH))
	ysorted.add_child(darto)

	# Taruh kolider tepat di titik jadwal pagi PakDarto (656, 656)
	_add_solid_wall(root_n, "BlockingBox", Vector2(656.0, 654.0), Vector2(24.0, 24.0))

	# Tambahkan node SeatInteractable untuk BenchMarket agar seats dicek tanpa error hilang node,
	# sedangkan bench_north tetap tanpa node agar deteksi SeatInteractable hilang ikut teruji.
	var bench_m: Node2D = Node2D.new()
	bench_m.name = &"BenchMarket"
	ysorted.add_child(bench_m)
	var seat_m: Area2D = Area2D.new()
	seat_m.name = &"SeatInteractable"
	bench_m.add_child(seat_m)

	# Taruh kolider tepat di bangku "seats" (697, 555) -> tidak boleh error life_spot,
	# tapi taruh juga kolider di "stall" slots (636, 516) -> harus error life_spot!
	_add_solid_wall(root_n, "BenchSeatBox", Vector2(697.0, 553.0), Vector2(20.0, 12.0))
	_add_solid_wall(root_n, "StallBlocker", Vector2(636.0, 514.0), Vector2(18.0, 14.0))

	# Pohon menutup PakDarto (di y=130 depan y=100) & pohon di jalan x=2 -> (40, 200)
	var tree_ps: PackedScene = ResourceLoader.load(SPROUT_TREE_SCENE_PATH) as PackedScene
	var sight_tree: Node2D = tree_ps.instantiate() as Node2D
	sight_tree.name = "TreeSight"
	sight_tree.position = Vector2(100.0, 130.0)
	ysorted.add_child(sight_tree)

	var road_tree: Node2D = tree_ps.instantiate() as Node2D
	road_tree.name = "TreeRoad"
	road_tree.position = Vector2(40.0, 200.0)
	ysorted.add_child(road_tree)

	# Portal rusak (target hilang) & portal valid ke home.tscn
	var bad_portal: Area2D = Area2D.new()
	bad_portal.name = "DoorBroken"
	bad_portal.position = Vector2(300.0, 300.0)
	bad_portal.set_script(ResourceLoader.load(PORTAL_SCRIPT_PATH))
	bad_portal.set(&"target_map", "res://maps/interiors/tidak_ada.tscn")
	root_n.add_child(bad_portal)

	var res: Dictionary = LuminaMapAuditEngine.run_audit(root_n, {"region_id": "village"})
	var summary: Dictionary = res["summary"] as Dictionary
	var issues: Array = res["issues"] as Array

	_assert(int(summary["tree"]) >= 2, "deteksi clearance pohon kanopi & batang di jalan")
	_assert(int(summary["door"]) >= 1, "deteksi portal tujuan hilang")
	_assert(int(summary["schedule"]) >= 1, "deteksi bentrok jadwal PakDarto")
	_assert(int(summary["life_spot"]) >= 1, "deteksi bentrok life spot stall")

	var seat_false_pos: bool = false
	var missing_seat_caught: bool = false
	for iv: Variant in issues:
		var iss: Dictionary = iv as Dictionary
		if str(iss["category"]) == "life_spot":
			if str(iss["title"]).contains("bench_market"):
				if (iss["pos"] as Vector2).distance_to(Vector2(697.0, 555.0)) < 4.0:
					seat_false_pos = true
			if str(iss["title"]).contains("bench_north") and str(iss["title"]).contains("SeatInteractable hilang"):
				missing_seat_caught = true
	_assert(not seat_false_pos, "titik 'seats' bangku tetap dikecualikan dari bentrok")
	_assert(missing_seat_caught, "deteksi SeatInteractable hilang pada bench_north berfungsi")
	_assert(not (res["npc_routes"] as Array).is_empty(), "data rute NPC terbentuk")
	_assert(not (res["life_spots"] as Array).is_empty(), "data life spot village terbaca")

	root_n.free()


func _test_real_maps_audit() -> void:
	for rid: String in ["village", "river"]:
		var mpath: String = "res://maps/%s.tscn" % rid
		var ps: PackedScene = ResourceLoader.load(mpath) as PackedScene
		_assert(ps != null, "%s dapat dimuat" % mpath)
		if ps == null:
			continue
		var mroot: Node2D = ps.instantiate() as Node2D
		var res: Dictionary = LuminaMapAuditEngine.run_audit(mroot)
		_assert(str(res["region_id"]) == rid, "region_id '%s' terdeteksi" % rid)
		_assert(not (res["door_links"] as Array).is_empty(), "%s memiliki tautan portal" % rid)
		if rid == "village":
			_assert((res["npc_routes"] as Array).size() >= 6, "village menampilkan >= 6 rute NPC")
			_assert((res["life_spots"] as Array).size() >= 6, "village menampilkan >= 6 life spot")
			var summary: Dictionary = res["summary"] as Dictionary
			_assert(int(summary["stuck"]) == 0, "village bebas entitas stuck")
			_assert(int(summary["door"]) == 0, "village bebas masalah pintu/portal")
		mroot.free()


func _test_dock_and_plugin_load() -> void:
	var plugin_scr: Script = ResourceLoader.load(PLUGIN_SCRIPT_PATH) as Script
	_assert(plugin_scr != null and plugin_scr.can_instantiate(), "lumina_map_audit/plugin.gd valid")

	var dock: LuminaMapAuditDock = LuminaMapAuditDock.new()
	_assert(dock != null, "LuminaMapAuditDock dapat diinstansiasi")
	dock.set_audit_result({
		"region_id": "village",
		"summary": {"stuck": 0, "tree": 0, "door": 0, "schedule": 0, "life_spot": 0, "total_issues": 0},
		"issues": [],
	})
	var flags: Dictionary = dock.get_layer_flags()
	_assert(bool(flags["routes"]) and bool(flags["life_spots"]) and bool(flags["doors"]), "layer flag aktif")
	dock.set_selected_coord(Vector2(512.4, 656.2), "WellSpot")
	dock.free()

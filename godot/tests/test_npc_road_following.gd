extends SceneTree
## NPC yang berjalan jauh lebih memilih ubin jalan (GroundTerrain jalan/paving) daripada rumput.

var _pass: int = 0
var _fail: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _ok(cond: bool, msg: String) -> void:
	if cond:
		_pass += 1
	else:
		_fail += 1
		print("FAIL: ", msg)


func _road_share(path: PackedVector2Array) -> float:
	if path.size() < 2:
		return 0.0
	var road: int = 0
	for p: Vector2 in path:
		var c: Vector2i = Vector2i((p / NpcActor.ASTAR_CELL).floor())
		if NpcActor._astar_road.get(c, false):
			road += 1
	return float(road) / float(path.size())


func _length(path: PackedVector2Array) -> float:
	var total: float = 0.0
	for i: int in range(1, path.size()):
		total += path[i - 1].distance_to(path[i])
	return total


func _run() -> void:
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	var map: Node = (load("res://maps/village.tscn") as PackedScene).instantiate()
	root.add_child(map)
	for i: int in 10:
		await physics_frame
	var npc: NpcActor = null
	for n: Node in map.find_children("*", "NpcActor", true, false):
		if (n as NpcActor).name == &"PakDarto":
			npc = n as NpcActor
	_ok(npc != null, "PakDarto found")
	npc.process_mode = Node.PROCESS_MODE_DISABLED
	_ok(npc._find_ground_terrain() != null, "NPC finds the map GroundTerrain")

	var trips: Array[Array] = [
		[Vector2(200, 300), Vector2(820, 640)],
		[Vector2(150, 700), Vector2(860, 260)],
		[Vector2(300, 900), Vector2(760, 350)],
		[Vector2(880, 820), Vector2(180, 420)],
		[Vector2(520, 230), Vector2(300, 860)],
		[Vector2(700, 900), Vector2(250, 250)],
	]
	var share_on: float = 0.0
	var share_off: float = 0.0
	var len_on: float = 0.0
	var len_off: float = 0.0
	var counted: int = 0
	for t: Array in trips:
		npc.global_position = t[0]
		npc.prefer_roads = false
		npc._recompute_astar(t[1])
		var off: PackedVector2Array = npc._astar_path.duplicate()
		npc.prefer_roads = true
		npc._recompute_astar(t[1])
		var on: PackedVector2Array = npc._astar_path.duplicate()
		if off.size() < 2 or on.size() < 2:
			continue
		counted += 1
		share_off += _road_share(off)
		share_on += _road_share(on)
		len_off += _length(off)
		len_on += _length(on)
		print("trip %s→%s road %.2f→%.2f len %.0f→%.0f" % [t[0], t[1], _road_share(off), _road_share(on), _length(off), _length(on)])
		_ok(on[on.size() - 1].distance_to(off[off.size() - 1]) < 1.0, "same destination with road preference")
	_ok(counted >= 4, "most trips have a path (%d)" % counted)
	_ok(share_on > share_off + 0.1 * counted, "road share rises (%.2f vs %.2f total)" % [share_on, share_off])
	_ok(len_on <= len_off * 1.6, "detour stays reasonable (%.0f vs %.0f)" % [len_on, len_off])

	# Short trips ignore roads (no detour for errands next door).
	npc.global_position = Vector2(600, 560)
	npc.prefer_roads = false
	npc._recompute_astar(Vector2(680, 560))
	var s_off: PackedVector2Array = npc._astar_path.duplicate()
	npc.prefer_roads = true
	npc._recompute_astar(Vector2(680, 560))
	_ok(npc._astar_path == s_off, "short trip path unchanged")

	print("npc_road_following: %d passed, %d failed" % [_pass, _fail])
	quit(1 if _fail > 0 else 0)

extends SceneTree
## NPC yang duduk harus benar-benar di kursi: ada prop kursi di bawahnya, kaki menapak tanah tepat di depan
## kursi (bukan di udara / di belakang sandaran), dan tamu tavern memakai pose duduk.

const INN_SCRIPT: Script = preload("res://systems/world/inn_evening_gathering.gd")
const SEAT_RX: String = "(?i)bench|chair|stool|seat|sofa|pew"
## Kaki boleh 0..4 px di bawah dasar gambar kursi (doll V2 duduk: kaki di titik NPC, pinggul di papan kursi).
const FEET_BELOW_MIN: float = 0.0
const FEET_BELOW_MAX: float = 4.0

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


func _seat_rects(map: Node) -> Array[Rect2]:
	var rx: RegEx = RegEx.new()
	rx.compile(SEAT_RX)
	var out: Array[Rect2] = []
	for n: Node in map.find_children("*", "Sprite2D", true, false):
		var s: Sprite2D = n as Sprite2D
		if s.texture == null or rx.search(s.texture.resource_path) == null:
			continue
		var sz: Vector2 = s.texture.get_size() * s.global_scale.abs()
		var c: Vector2 = s.global_position + s.offset * s.global_scale
		out.append(Rect2(c - sz * 0.5, sz) if s.centered else Rect2(c, sz))
	return out


func _check_point(map_id: String, tag: String, p: Vector2, rects: Array[Rect2], space: PhysicsDirectSpaceState2D, need_free: bool) -> void:
	var best: Rect2 = Rect2()
	var found: bool = false
	for r: Rect2 in rects:
		if p.x >= r.position.x and p.x <= r.end.x:
			var below: float = p.y - r.end.y
			if below >= FEET_BELOW_MIN and below <= FEET_BELOW_MAX:
				best = r
				found = true
				break
	_ok(found, "%s %s at %s sits right in front of a seat prop" % [map_id, tag, p])
	if need_free and space != null:
		var q: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
		var body: RectangleShape2D = RectangleShape2D.new()
		body.size = Vector2(12, 6)
		q.shape = body
		q.collision_mask = 1
		q.transform = Transform2D(0.0, p + Vector2(0, -3))
		_ok(space.intersect_shape(q, 1).is_empty(), "%s %s at %s is reachable (no seat collision on the feet)" % [map_id, tag, p])


func _run() -> void:
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	var maps: Array[String] = ["village", "kgate", "kpermukiman", "kakademi", "lake", "road", "kbawah"]
	for id: String in maps:
		var map: Node = (load("res://maps/%s.tscn" % id) as PackedScene).instantiate()
		root.add_child(map)
		for i: int in 3:
			await physics_frame
		var rects: Array[Rect2] = _seat_rects(map)
		var space: PhysicsDirectSpaceState2D = (map as Node2D).get_world_2d().direct_space_state
		for sp: Dictionary in NpcLifeSpotDatabase.get_spots(id):
			if not sp.has("seats"):
				continue
			if sp.has("seat_node"):
				_ok(map.get_node_or_null(NodePath(str(sp["seat_node"]))) is SeatInteractable, "%s %s seat_node exists" % [id, sp["id"]])
			for v: Vector2 in sp["seats"]:
				_check_point(id, str(sp["id"]), v, rects, space, false)
		for n: Node in map.find_children("*", "NpcActor", true, false):
			for slot: Dictionary in NpcScheduleDatabase.SCHEDULES.get(String(n.name), []):
				if str(slot.get("pose", "")) == "sit":
					_check_point(id, "schedule " + String(n.name), slot["pos"] as Vector2, rects, space, true)
		map.queue_free()
		await process_frame

	# Tamu tavern duduk (rig tak punya pose makan/minum berdiri yang masuk akal di kursi).
	for k: String in ["VILLAGE_DAY_GUESTS", "VILLAGE_EVENING_GUESTS", "CITY_DAY_GUESTS", "CITY_EVENING_GUESTS"]:
		for g: Dictionary in INN_SCRIPT.get_script_constant_map()[k]:
			_ok(str(g.get("pose", "")) == "sit", "%s %s sits" % [k, g["name"]])
	# Tamu inn duduk di kursi asli (SeatInteractable inn, ≤ 4 px).
	var inn: Node = (load("res://maps/interiors/inn.tscn") as PackedScene).instantiate()
	root.add_child(inn)
	await process_frame
	var inn_seats: Array[Vector2] = []
	for n: Node in inn.find_children("*", "SeatInteractable", true, false):
		inn_seats.append((n as Node2D).global_position)
	for k: String in ["VILLAGE_DAY_GUESTS", "VILLAGE_EVENING_GUESTS"]:
		for g: Dictionary in INN_SCRIPT.get_script_constant_map()[k]:
			var gp: Vector2 = g["pos"] as Vector2
			var near: float = INF
			for sp: Vector2 in inn_seats:
				near = minf(near, sp.distance_to(gp))
			_ok(near <= 4.0, "inn guest %s on a real seat (%.1f px)" % [g["name"], near])

	# Gestur adegan (melambai) tidak membuat tamu yang duduk berdiri.
	var guest: NpcActor = (load("res://systems/npc/npc.tscn") as PackedScene).instantiate() as NpcActor
	guest.name = "TesTamu"
	guest.is_tavern_guest = true
	guest.tavern_director_managed = true
	guest.tavern_pose = "sit"
	guest.position = Vector2(211, 126)
	inn.add_child(guest)
	for i: int in 5:
		await physics_frame
	var rig: PixelKitRig = guest._pixel_rig
	_ok(rig != null and rig.current_action == "sit", "tavern guest plays sit (%s)" % (rig.current_action if rig else "no rig"))
	guest.say_tavern_line("Halo!", &"", 2.0, "wave")
	for i: int in 20:
		await physics_frame
	_ok(rig != null and rig.current_action == "sit", "seated guest stays seated during a skit gesture (%s)" % (rig.current_action if rig else "no rig"))
	inn.queue_free()
	await process_frame

	# Runtime: Lina pergi ke bangku timur (yang tadinya hilang), duduk di kursinya, dan tergambar di depan bangku.
	if GameStateStore.ref != null:
		GameStateStore.ref.world_hour = 16.0
	var village: Node = (load("res://maps/village.tscn") as PackedScene).instantiate()
	root.add_child(village)
	var lina: NpcActor = village.find_child("Lina", true, false) as NpcActor
	_ok(lina != null, "Lina found")
	if lina != null:
		for i: int in 3:
			await physics_frame
		lina._life_stop()
		var spot: Dictionary = NpcLifeSpotDatabase.find_spot("village", "bench_market")
		lina.global_position = Vector2(697, 600)
		_ok(NpcLife.reserve(lina._life_map_key, spot, 0, lina.get_instance_id()), "reserve east bench seat")
		lina._life_spot = spot
		lina._life_slot = 0
		lina._life_state = NpcActor.LifeState.GOING
		lina._life_timer = 9999.0
		lina._reset_goal_tracking()
		var sat: bool = false
		for i: int in 900:
			await physics_frame
			if lina._life_state == NpcActor.LifeState.DOING and lina._life_seated:
				sat = true
				break
		_ok(sat, "Lina sits on the east bench (state %d at %s)" % [lina._life_state, lina.global_position])
		var bench: Node2D = village.get_node_or_null(^"YSorted/BenchMarket") as Node2D
		_ok(bench != null, "east bench restored")
		if bench != null:
			_ok(lina.global_position.distance_to(Vector2(697, 564)) < 1.0, "Lina's feet on the seat point (%s)" % lina.global_position)
			_ok(lina.global_position.y > bench.global_position.y, "Lina is drawn in front of the bench (y-sort)")
		await physics_frame
		_ok(lina._pixel_rig != null and lina._pixel_rig.current_action == "sit", "Lina plays the sit animation")
	village.queue_free()
	await process_frame

	print("npc_seating: %d passed, %d failed" % [_pass, _fail])
	quit(1 if _fail > 0 else 0)

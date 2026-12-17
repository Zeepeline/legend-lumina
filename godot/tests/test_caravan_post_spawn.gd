extends SceneTree
## Kafilah benua mulai dari pos terdekat (bukan di tengah jalan) dan berhenti di pos tengah.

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


func _run() -> void:
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	var route: Array[Vector2] = BenuaWorld.CARAVAN_ROUTE
	var posts: Array[int] = BenuaWorld.caravan_post_indices()
	_ok(posts.size() == 3, "three caravan posts (village, road rest stop, city gate)")
	_ok(posts[0] == 0 and posts[2] == route.size() - 1, "route ends are posts")
	var road_post: Vector2 = Vector2(WorldLayout.get_rect(&"road").position) + BenuaWorld.CARAVAN_ROAD_POST_LOCAL
	_ok(route[posts[1]].distance_to(road_post) < 80.0, "middle post sits at the Jalan Raya rest stop")

	for rid: StringName in [&"village", &"road", &"kgate"]:
		var world: BenuaWorld = BenuaWorld.new()
		root.add_child(world)
		var player: Node2D = world.start_at(rid)
		_ok(player != null, "start_at %s" % rid)
		var ppos: Vector2 = player.global_position
		var cpos: Vector2 = world.get_caravan_position()
		var near_post: int = posts[0]
		for i: int in posts:
			if route[i].distance_to(ppos) < route[near_post].distance_to(ppos):
				near_post = i
		var from_post: float = cpos.distance_to(route[near_post])
		_ok(from_post <= BenuaWorld.CARAVAN_PARK_OFFSET + 24.0,
			"%s: caravan parked at nearest post (%.0f px from it)" % [rid, from_post])
		_ok(cpos.distance_to(ppos) > 52.0, "%s: caravan not parked on top of player" % rid)
		_ok(world._caravan_wait >= BenuaWorld.CARAVAN_PARK_WAIT - 0.01, "%s: caravan waits at post before departing" % rid)
		var before: Vector2 = cpos
		world._update_caravan(1.0, ppos + Vector2(4000, 4000))
		_ok(world.get_caravan_position() == before, "%s: still parked during wait" % rid)
		world._update_caravan(BenuaWorld.CARAVAN_PARK_WAIT, ppos + Vector2(4000, 4000))
		world._update_caravan(0.5, ppos + Vector2(4000, 4000))
		_ok(world.get_caravan_position() != before, "%s: departs after wait" % rid)
		world.cleanup()
		world.free()
		await process_frame

	# Rute kafilah tidak menembus bangunan/prop di dalam peta (dulu menembus rumah Arka & rumah danau).
	for rid: StringName in [&"village", &"lake", &"road"]:
		var wr: BenuaWorld = BenuaWorld.new()
		root.add_child(wr)
		wr.start_at(rid)
		for i: int in 5:
			await physics_frame
		var rect: Rect2 = Rect2(WorldLayout.get_rect(rid))
		var space: PhysicsDirectSpaceState2D = wr.get_world_2d().direct_space_state
		var q: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
		var cart: RectangleShape2D = RectangleShape2D.new()
		cart.size = Vector2(56, 20)
		q.shape = cart
		q.collision_mask = 1
		var inside: int = 0
		var blocked: Array = []
		for i: int in route.size():
			if not rect.has_point(route[i]):
				continue
			inside += 1
			q.transform = Transform2D(0.0, route[i] + Vector2(0, -8))
			for h: Dictionary in space.intersect_shape(q, 4):
				var n: Node = h.collider as Node
				if n != null and not n.is_in_group(&"player"):
					blocked.append("%s %s" % [route[i] - rect.position, n.get_parent().name])
					break
		_ok(inside > 3, "%s: route passes through the map (%d points)" % [rid, inside])
		_ok(blocked.is_empty(), "%s: caravan route clear of buildings/props %s" % [rid, blocked.slice(0, 4)])
		wr.cleanup()
		wr.free()
		await process_frame

	# Passing the middle post makes the caravan stop briefly.
	var w2: BenuaWorld = BenuaWorld.new()
	var chunks: Node2D = Node2D.new()
	w2._chunks_root = chunks
	w2.add_child(chunks)
	var mid: int = posts[1]
	w2._caravan_pos = route[mid]
	w2._caravan_idx = mid
	w2._caravan_step = 1
	w2._caravan_wait = 0.0
	w2._update_caravan(0.016, route[mid] + Vector2(5000, 5000))
	_ok(w2._caravan_wait >= BenuaWorld.CARAVAN_POST_WAIT - 0.01, "caravan pauses at middle post")
	w2.free()

	print("caravan_post_spawn: %d passed, %d failed" % [_pass, _fail])
	quit(1 if _fail > 0 else 0)

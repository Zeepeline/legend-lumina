extends SceneTree
## Tiga warga Desa Pesisir: bekerja di tempatnya, istirahat siang, pulang malam, dan bisa diajak bicara.

const PESISIR: StringName = &"desa_pesisir"
const PEOPLE: Dictionary = {"NelayanTua": &"fishing_rod", "PenjemurIkan": &"", "PembetulJala": &"fish_net"}

var _passed: int = 0
var _failed: int = 0
var _origin: Vector2 = Vector2.ZERO
var _npcs: Dictionary = {}


func _initialize() -> void:
	create_timer(280.0, true, false, true).timeout.connect(func() -> void: quit(1))
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", label)


func _run() -> void:
	var gs: GameStateStore = GameStateStore.ref
	gs.world_hour = 9.0
	var world: BenuaWorld = BenuaWorld.new()
	root.add_child(world)
	world.set_physics_process(false)
	world._load_region(PESISIR)
	_origin = Vector2(WorldLayout.get_rect(PESISIR).position)
	await physics_frame
	await physics_frame
	var chunk: Node = world._loaded_chunks[PESISIR]
	for key: String in PEOPLE:
		_npcs[key] = chunk.get_node(key) as NpcActor
		(_npcs[key] as NpcActor)._hour_offset = 0.0
		_check(V2ItemCatalog.has_npc_outfit(key), "%s punya pakaian sendiri" % key)
		_check(V2Portrait.for_npc(key) != null, "%s punya potret dialog" % key)
		_check_texts(_npcs[key] as NpcActor)
	_check_slots()
	for key: String in PEOPLE:
		var npc: NpcActor = _npcs[key]
		npc._break_timer = 999.0
		npc._work_break_in = 99999.0
	await _live(2.0)
	for key: String in PEOPLE:
		var npc: NpcActor = _npcs[key]
		_check(npc._active_work_tool_kind() == PEOPLE[key], "%s memegang alat kerjanya (%s)" % [key, npc._active_work_tool_kind()])
		_check(npc.visible, "%s terlihat di pagi hari" % key)
	_check((_npcs["PembetulJala"] as NpcActor)._is_sitting_now(), "pembetul jala duduk")
	_check((_npcs["PembetulJala"] as NpcActor)._pixel_rig.current_action == "sit", "pembetul jala memakai pose duduk")
	for hour: float in [12.2, 14.0, 19.0]:
		gs.world_hour = hour
		await _live(34.0)
		for key: String in PEOPLE:
			var npc: NpcActor = _npcs[key]
			var slot: Dictionary = NpcScheduleDatabase.get_slot_for_hour(key, hour)
			var near: float = INF
			for point: Vector2 in [slot["pos"]] + (slot.get("waypoints", []) as Array):
				near = minf(near, (npc.global_position - _origin).distance_to(point))
			_check(near < 26.0, "%s sampai di tempatnya jam %.1f (sisa %.0f px, di %s)" % [key, hour, near, npc.global_position - _origin])
	gs.world_hour = 22.5
	await _live(8.0)
	for key: String in PEOPLE:
		_check(not (_npcs[key] as NpcActor).visible, "%s masuk rumah malam hari" % key)
	gs.world_hour = 7.0
	await _live(4.0)
	for key: String in PEOPLE:
		_check((_npcs[key] as NpcActor).visible, "%s keluar lagi pagi hari" % key)
	world.cleanup()
	world.queue_free()
	await process_frame
	print("TEST_FISHING_VILLAGERS: %d lolos, %d gagal" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


## Jam dunia ditahan supaya jadwal tidak berganti di tengah perjalanan.
func _live(seconds: float) -> void:
	var hour: float = GameStateStore.ref.world_hour
	for i: int in int(seconds * 60.0):
		GameStateStore.ref.world_hour = hour
		await physics_frame


func _check_texts(npc: NpcActor) -> void:
	var key: String = npc.name
	_check(npc.dialogue != null and npc.dialogue.dm_resource != null, "%s punya percakapan" % key)
	_check(tr(npc.npc_name_key) != npc.npc_name_key, "%s punya nama terjemahan" % key)
	for line: String in npc.dialogue.line_keys:
		_check(tr(line) != line, "%s: kalimat %s ada" % [key, line])


func _check_slots() -> void:
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(12, 6)
	var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = 129
	for key: String in PEOPLE:
		for slot: Dictionary in NpcScheduleDatabase.SCHEDULES[key]:
			for point: Vector2 in [slot["pos"]] + (slot.get("waypoints", []) as Array):
				query.transform = Transform2D(0.0, _origin + point)
				_check(root.world_2d.direct_space_state.intersect_shape(query, 1).is_empty(), "%s: titik %s bebas" % [key, point])

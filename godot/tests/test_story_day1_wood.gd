extends SceneTree
## Bab 1A Hari 1 di peta asli: kedai -> menebang kayu -> gerobak pulang ke kedai -> gubuk dari Tetua Bram.
## Jalankan dengan `-- --real` untuk memakai jeda, animasi, dan layar gelap sungguhan.

const INN: String = "res://maps/interiors/inn.tscn"
const VILLAGE: String = "res://maps/village.tscn"
const FOREST: String = "res://maps/forest.tscn"

var _passed: int = 0
var _failed: int = 0
var _started: bool = false
var _gs: GameStateStore = null
var _sm: StoryManager = null
var _day: LoggingDay = null


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run()
	return false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]DAY1_WOOD FAIL: %s[/color]" % msg)


func _run() -> void:
	SaveService.ref.auto_save_suppressed = true
	_gs = GameStateStore.ref
	_gs.reset()
	var world_root: Node2D = Node2D.new()
	root.add_child(world_root)
	SceneService.ref.setup(world_root, null)
	_sm = StoryManager.new()
	_sm.headless_fast_mode = not OS.get_cmdline_user_args().has("--real")
	root.add_child(_sm)
	_day = _sm._logging
	if not _sm.headless_fast_mode:
		Engine.time_scale = 6.0
		EventsBus.ref.dialogue_requested.connect(func(d: DialogueData) -> void:
			await create_timer(0.1).timeout
			EventsBus.ref.dialogue_finished.emit(d.id)
		)
	_gs.player_name = "Surya"
	_gs.gold = 1
	_gs.set_story_stage(3)
	await _go(VILLAGE, &"from_forest")
	await _test_tavern()
	await _test_forest()
	await _test_homecoming()
	await _test_bram()
	await _test_resume_and_old_saves()
	print("TEST_STORY_DAY1_WOOD: %d lolos, %d gagal" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _test_tavern() -> void:
	_assert(_objective("npc_inn_name") and not _objective("npc_elder_name"), "tujuan pertama Bu Rina")
	await _talk("npc_elder_name")
	_assert(_gs.story_stage == 3, "Tetua Bram menyuruh makan dulu")
	await _go(INN, &"default")
	await _talk("npc_inn_name")
	_assert(_gs.story_stage == 4 and bool(_gs.flags.get("ch1a_ate_food", false)), "habis makan langsung dapat kerjaan")
	_assert(_gs.owned_weapons.has(&"wood_axe") and _gs.equipped_weapon_id == &"wood_axe", "kapak dipinjamkan Bu Rina")
	_assert(_gs.gold == 0, "uang tidak minus")
	_assert(_said(_gs.player_name, "Biar aku bantu"), "MC sendiri yang menawarkan bantuan")


func _test_forest() -> void:
	await _go(VILLAGE, &"from_inn")
	_assert(_sm._waypoint_pos.distance_to(_sm.region_to_parent_pos(&"village", StoryManager.VILLAGE_SOUTH_GATE_POS)) < 4.0, "panah ke gerbang selatan")
	var space: PhysicsDirectSpaceState2D = _player().get_world_2d().direct_space_state
	for s: Vector2 in [LoggingDay.HOME_PLAYER_POS, LoggingDay.HOME_RINA_POS, LoggingDay.HOME_CART_POS, LoggingDay.HOME_LOGGER_POS]:
		var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
		query.position = _sm.region_to_parent_pos(&"village", s)
		query.collision_mask = 1 | 128
		_assert(space.intersect_point(query, 2).is_empty(), "halaman kedai %s bebas halangan" % s)
	for n: Node in _player().get_parent().find_children("FirewoodBundle*", "", true, false):
		_assert(false, "tidak ada kayu tergeletak di desa: %s" % n.name)
	await _talk("npc_elder_name")
	_assert(_gs.story_stage == 4, "Tetua Bram tidak bisa melewati tugas")
	await _go(FOREST, &"from_village")
	var logger: NpcActor = _npc("npc_lumberjack_name")
	_assert(logger != null, "penebang ada di hutan")
	_assert(not logger._pixel_rig._v2_look().same_as(_gs.visible_appearance()), "penebang tidak kembar dengan MC")
	_assert(_day.logger_tree() != null and _day.logger_tree().global_position.distance_to(logger.global_position) < 22.0, "penebang berdiri di samping pohonnya")
	_assert(_sm._waypoint_pos.distance_to(logger.global_position) < 4.0, "panah ke penebang")
	_test_area(logger)
	# Gerobak sebelum berkenalan: penebang menyapa dulu.
	(_sm._log_cart_node as Interactable).interact(null)
	await _settle()
	_assert(bool(_gs.flags.get("ch1a_logger_met", false)), "berkenalan dengan penebang")
	var hp: int = int(_day.logger_tree().call(&"chop_hits_remaining"))
	var swung: bool = false
	for _i: int in 400:
		_day._process(0.02)
		swung = swung or logger._pixel_rig.v2_tool_weapon == "wood_axe" or logger._pixel_rig.current_action == LoggingDay.CHOP_CLIP
	_assert(swung, "penebang ikut mengayun kapak")
	_assert(int(_day.logger_tree().call(&"chop_hits_remaining")) == hp, "pohon penebang tidak habis")
	(_sm._log_cart_node as Interactable).interact(null)
	await _settle()
	_assert(int(_gs.flags.get("ch1a_wood_delivered", 0)) == 0, "tanpa kayu tidak bisa setor")
	# Simpan dan muat di tengah tugas.
	_gs.add_item(&"wood", 2)
	(_sm._log_cart_node as Interactable).interact(null)
	await _settle()
	_gs.flags = JSON.parse_string(JSON.stringify(_gs.flags)) as Dictionary
	await _go(VILLAGE, &"from_forest")
	await _go(FOREST, &"from_village")
	_assert(int(_gs.flags["ch1a_wood_delivered"]) == 2 and _sm._log_cart_node != null, "kemajuan bertahan")


## Semua tempat kerja bisa didatangi dan di luar jangkauan musuh.
func _test_area(logger: NpcActor) -> void:
	var chunk: Node = SceneService.ref.get_benua_world()._loaded_chunks[&"forest"] as Node
	var spots: Array[Vector2] = [StoryManager.FOREST_LOG_CART_POS + Vector2(0.0, 14.0), LoggingDay.LOGGER_POS, Vector2(512.0, 62.0), Vector2(512.0, 120.0)]
	var trees: int = 0
	for t: Node in chunk.get_node("YSorted").get_children():
		if t.has_method(&"chop_hit") and bool(t.call(&"is_choppable")) and (t as Node2D).position.distance_to(StoryManager.FOREST_LOG_CART_POS) < 170.0:
			trees += 1
			spots.append((t as Node2D).position + Vector2(0.0, 14.0))
	_assert(trees >= 3, "cukup pohon di dekat gerobak: %d" % trees)
	var space: PhysicsDirectSpaceState2D = logger.get_world_2d().direct_space_state
	for s: Vector2 in spots:
		var at: Vector2 = _sm.region_to_parent_pos(&"forest", s)
		var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
		query.position = at
		query.collision_mask = 1 | 128
		var hits: Array[Dictionary] = space.intersect_point(query, 2)
		_assert(hits.is_empty(), "titik %s bebas halangan: %s" % [s, hits])
		for e: Node in get_nodes_in_group(&"enemies"):
			var gap: float = (e as Node2D).global_position.distance_to(at)
			_assert(gap > float(e.get("data").aggro_radius) + 60.0, "%s terlalu dekat ke %s (%d px)" % [e.name, s, gap])


func _test_homecoming() -> void:
	# Tebang pohon sungguhan sampai kayunya jatuh, lalu pungut.
	var tree: Node = SceneService.ref.get_benua_world()._loaded_chunks[&"forest"].get_node("YSorted/NatTree_5")
	var result: Dictionary = {}
	for _i: int in 4:
		result = tree.call(&"chop_hit", 1, _player().global_position, &"wood_axe") as Dictionary
	_assert(bool(result["felled"]) and int(result["wood_qty"]) >= 1, "pohon tumbang dalam 4 tebasan")
	_gs.add_item(&"wood", int(result["wood_qty"]))
	var gold: int = _gs.gold
	(_sm._log_cart_node as Interactable).interact(null)
	await _settle()
	_assert(_gs.get_item_count(&"wood") == int(result["wood_qty"]) - 1, "hanya kayu yang kurang yang diambil")
	_assert(bool(_gs.flags.get("ch1a_wood_home", false)), "kayu sampai di kedai")
	_assert(_gs.gold == gold + 12, "upah 12 emas")
	_assert(_sm._current_region_id() == &"village", "pindah ke desa")
	_assert(_player().global_position.distance_to(_sm.region_to_parent_pos(&"village", LoggingDay.HOME_PLAYER_POS)) < 30.0, "MC di depan kedai")
	_assert(_npc("npc_lumberjack_name") == null and _npc("npc_inn_name") == null, "pemeran adegan sudah dibereskan")
	_assert(is_instance_valid(_sm._tavern_woodpile_node), "tumpukan kayu muncul di samping kedai")
	_assert(_objective("npc_elder_name"), "tujuan berikutnya Tetua Bram")


func _test_bram() -> void:
	await _talk("npc_elder_name")
	_assert(_gs.story_stage == 5 and _gs.skin_id == &"mc2", "gubuk dan baju bersih")
	_assert(is_instance_valid(_sm._mila_node), "Mila muncul")
	for d: Dictionary in _sm.recorded_dialogues:
		for line: String in d["lines"]:
			_assert(not line.contains("golok") and not line.contains("bandit"), "hari pertama bebas cerita seram: %s" % line)


func _test_resume_and_old_saves() -> void:
	# Game ditutup saat gerobak sudah penuh.
	_gs.flags = {"ch1a_ate_food": true, "ch1a_logger_met": true, "ch1a_wood_delivered": 3, "ch1a_wood_cart_done": true}
	_gs.set_story_stage(4)
	await _go(FOREST, &"from_village")
	_assert(bool(_gs.flags.get("ch1a_wood_home", false)), "adegan pulang diulang setelah muat")
	# Save lama: 3 ikat kayu dari desa, belum ke hutan.
	_gs.flags = {"ch1a_ate_food": true, "ch1a_wood_taken": [0, 1, 2], "ch1a_wood_count": 3}
	_gs.remove_item(&"wood", _gs.get_item_count(&"wood"))
	await _go(VILLAGE, &"from_forest")
	_assert(_gs.get_item_count(&"wood") == 3 and not _gs.flags.has("ch1a_wood_taken"), "kayu save lama pindah ke tas")
	# Save lama: sudah makan, belum bicara dengan Tetua Bram.
	_gs.flags = {"ch1a_ate_food": true}
	_gs.set_story_stage(3)
	await _talk("npc_inn_name")
	_assert(_gs.story_stage == 4, "save lama tahap 3 bisa lanjut lewat Bu Rina")


func _go(path: String, spawn: StringName) -> void:
	await SceneService.ref.change_map(path, spawn, false)
	await _settle()


func _talk(npc_key: String) -> void:
	_assert(_sm.try_handle_npc_interaction(npc_key, null), "%s menanggapi" % npc_key)
	await _settle()


func _settle() -> void:
	for _i: int in 4:
		await process_frame
	var frames: int = 0
	while _sm._busy or _sm._in_cutscene:
		await process_frame
		frames += 1
		if frames > 5000:
			_assert(false, "macet di stage %d %s" % [_gs.story_stage, _gs.flags])
			quit(1)
			return
	for _i: int in 4:
		await process_frame
	await physics_frame
	var pl: Player = _player()
	_assert(pl == null or not pl.state_machine.is_in(&"Locked"), "pemain tidak terkunci")


func _said(speaker: String, part: String) -> bool:
	return _sm.recorded_dialogues.any(func(d: Dictionary) -> bool: return str(d["speaker"]) == speaker and " ".join(PackedStringArray(d["lines"])).contains(part))


func _objective(npc_key: String) -> bool:
	return StoryDatabase.is_stage_npc_objective(npc_key, _gs.story_stage, _gs.flags)


func _npc(npc_key: String) -> NpcActor:
	for n: Node in get_nodes_in_group(&"npcs"):
		if n is NpcActor and (n as NpcActor).npc_name_key == npc_key and not n.is_queued_for_deletion():
			return n as NpcActor
	return null


func _player() -> Player:
	return SceneService.ref.get_current_player() as Player

extends SceneTree
## Bab 1A "Seminggu di Desa Lumina": Hari 2 sampai hari bebas dimainkan utuh di peta asli, plus save lama.

var _passed: int = 0
var _failed: int = 0
var _started: bool = false
var _gs: GameStateStore = null
var _sm: StoryManager = null
var _week: VillageWeek = null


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
		print_rich("[color=red]VILLAGE_WEEK FAIL: %s[/color]" % msg)


func _run() -> void:
	SaveService.ref.auto_save_suppressed = true
	_gs = GameStateStore.ref
	_gs.reset()
	var world_root: Node2D = Node2D.new()
	root.add_child(world_root)
	SceneService.ref.setup(world_root, null)
	_sm = StoryManager.new()
	_sm.headless_fast_mode = true
	root.add_child(_sm)
	_week = _sm._week
	_gs.player_name = "Surya"
	_gs.set_story_stage(5)
	_gs.flags["ch1a_day"] = 2
	_gs.flags["ch1a_farm_state"] = 0
	_gs.flags["ch1a_mila_meetings"] = 1
	await SceneService.ref.change_map("res://maps/village.tscn", &"from_forest", false)
	await _settle()

	await _day_two()
	_test_spots_reachable()
	await _day_three()
	await _day_four()
	await _day_five()
	await _day_six()
	await _day_seven()
	await _free_days()
	await _test_old_save()
	await _test_forest_logger()
	print("TEST_VILLAGE_WEEK: %d lolos, %d gagal" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _day_two() -> void:
	_assert(_fence_texture("FarmFenceWM_SH_1").contains("fence_broken"), "hari 2: pagar Pak Darto patah")
	_assert(_fence_texture("FarmFenceWM_SH_2").contains("gpt_city_fence"), "pagar lain tetap utuh")
	await _talk("npc_farmer_name")
	for bed: int in HomeFarmDatabase.bed_count():
		for _i: int in 4:
			HomeFarmDatabase.apply_next(_gs, bed)
		EventsBus.ref.farm_bed_changed.emit(bed, &"water")
	await _settle()
	_assert(int(_gs.flags["ch1a_farm_state"]) == 2, "hari 2: bertani selesai")
	await _mila()
	await _sleep()


func _day_three() -> void:
	_expect_day(3)
	_assert(_objective("npc_lumberjack_name"), "hari 3: Penduduk Desa bertanda misi")
	_assert(_npc("npc_lumberjack_name") != null, "hari 3: Penduduk Desa ada di desa")
	await _talk("npc_lumberjack_name")
	_assert(_spots().size() == 3, "hari 3: 3 titik perbaikan, ada %d" % _spots().size())
	await _use_first_spot()
	_assert(_fence_texture("FarmFenceWM_SH_1").contains("gpt_city_fence"), "pagar pertama utuh lagi")
	_assert(_fence_texture("FarmFenceWM_SH_4").contains("fence_broken"), "pagar kedua masih patah")
	# Simpan dan muat di tengah tugas: kemajuan tidak hilang walau angka jadi pecahan.
	_gs.flags = JSON.parse_string(JSON.stringify(_gs.flags)) as Dictionary
	_week.resume()
	await _settle()
	_assert(_spots().size() == 2, "kemajuan bertahan setelah save")
	await _use_first_spot()
	await _use_first_spot()
	_assert(_decor_texture("WeekPorch").contains("porch_patch"), "teras gubuk tertambal")
	await _evening()


func _day_four() -> void:
	_expect_day(4)
	await _talk("npc_lina_name")
	_assert(_decor_texture("WeekTrough0").contains("trough_empty"), "bak pakan kosong")
	for _i: int in 3:
		await _use_first_spot()
	_assert(_decor_texture("WeekTrough2").contains("city_feed_trough"), "bak pakan terisi")
	_assert(is_instance_valid(_week._rabbit), "kelinci muncul")
	for _i: int in 3:
		await _use_first_spot()
	_assert(_week._rabbit_follows, "kelinci mengikuti MC")
	var pl: Player = SceneService.ref.get_current_player() as Player
	pl.global_position += Vector2(120.0, 0.0)
	for _i: int in 200:
		_week._process(0.02)
	_assert(_week._rabbit.global_position.distance_to(pl.global_position) < 24.0, "kelinci menyusul MC")
	await _use_first_spot()
	_assert(_ysorted().get_node_or_null("RanchRabbitPutih") != null, "kelinci pulang ke kandang")
	await _evening()


func _day_five() -> void:
	_expect_day(5)
	await _talk("npc_smith_name")
	for _i: int in 3:
		await _use_first_spot()
	_assert(_objective("npc_smith_name"), "kembali ke Pak Besi")
	_gs.remove_item(&"wood", _gs.get_item_count(&"wood"))
	await _talk("npc_smith_name")
	_assert(not _gs.flags.has("axe_reforged"), "tanpa kayu belum bisa ditempa")
	_gs.add_item(&"wood", 4)
	await _talk("npc_smith_name")
	_assert(bool(_gs.flags.get("axe_reforged", false)) and _gs.get_item_count(&"wood") == 1, "kapak ditempa, 3 kayu terpakai")
	await _evening()


func _day_six() -> void:
	_expect_day(6)
	_assert(HomeFarmDatabase.next_action(_gs, 0) == &"harvest", "tanaman hari 2 matang di hari 6")
	await _talk("npc_farmer_name")
	for bed: int in HomeFarmDatabase.bed_count():
		_assert(VillageWeekDatabase.task_of(_gs.flags) == VillageWeekDatabase.Task.WORKING, "panen belum selesai sebelum petak %d" % bed)
		HomeFarmDatabase.apply_next(_gs, bed)
		EventsBus.ref.farm_bed_changed.emit(bed, &"harvest")
		await _settle()
	_assert(_gs.get_item_count(&"carrot") == 12 and _gs.get_item_count(&"cabbage") == 12, "12 wortel dan 12 kol")
	_assert(_decor_texture("WeekBasket0").contains("basket_veg"), "keranjang panen di depan gubuk")
	await _evening()


func _day_seven() -> void:
	_expect_day(7)
	await _talk("npc_elder_name")
	for guest: String in VillageWeekDatabase.GUESTS:
		_assert(_objective(guest), "%s perlu diundang" % guest)
		await _talk(guest)
		_assert(not _objective(guest), "%s sudah diundang" % guest)
	_assert(_spots().size() == 1, "kuali sup muncul")
	var before: int = _sm.get_parent().get_child_count()
	await _use_first_spot()
	_assert(_gs.get_item_count(&"carrot") == 9 and _gs.get_item_count(&"cabbage") == 9, "sayur terpakai untuk sup")
	_assert(bool(_gs.flags.get("ch1a_day3_bram_done", false)), "Tetua Bram menerima MC")
	_assert(_npc("npc_farmer_name").visible, "warga terlihat lagi setelah pesta")
	_assert(_sm.get_parent().get_child_count() == before, "tidak ada sisa adegan")
	await _sleep()


func _free_days() -> void:
	_assert(_gs.story_stage == 6 and VillageWeekDatabase.day_of(_gs.flags) == 8, "hari bebas dimulai")
	for _i: int in 3:
		await _sleep()
	_assert(_gs.story_stage == 6 and VillageWeekDatabase.day_of(_gs.flags) == 8, "tidur berkali-kali tidak memicu serbuan")
	_sm.pending_test_choice = "later"
	await _talk("npc_guard_name")
	_assert(int(_gs.flags.get("ch1a_hunt_state", 0)) == 0, "boleh menolak berburu")
	_sm.pending_test_choice = "go"
	await _talk("npc_guard_name")
	_assert(int(_gs.flags.get("ch1a_hunt_state", 0)) == 1, "berburu dimulai setelah setuju")
	for _i: int in 4:
		EventsBus.ref.enemy_defeated.emit(&"shroom", 1, 1)
	await _settle()
	var clue: Interactable = SceneService.ref.get_current_player().get_parent().get_node_or_null("Ch1ADay3Clue") as Interactable
	_assert(clue != null, "jejak asing muncul")
	if clue != null:
		clue.interact(null)
	await _settle()
	_assert(int(_gs.flags.get("ch1a_hunt_state", 0)) == 2, "berburu selesai")
	await _sleep()
	_assert(_gs.story_stage == 7, "cerita utama berlanjut setelah berburu")


func _test_old_save() -> void:
	_gs.flags = {"ch1a_day": 3, "ch1a_hunt_state": 2, "ch1a_day3_bram_done": true, "ch1a_mila_meetings": 3}
	_gs.set_story_stage(6)
	_week.resume()
	await _settle()
	_assert(VillageWeekDatabase.day_of(_gs.flags) == 3 and _objective("npc_lumberjack_name"), "save lama masuk Hari 3 yang baru")
	_gs.flags["ch1a_day"] = 6
	_gs.flags.erase("home_farm")
	await _talk("npc_farmer_name")
	_assert(VillageWeekDatabase.task_of(_gs.flags) == VillageWeekDatabase.Task.EVENING, "tanpa tanaman, hari panen tetap bisa selesai")


func _test_forest_logger() -> void:
	_gs.flags = {"ch1a_ate_food": true}
	_gs.set_story_stage(4)
	await SceneService.ref.change_map("res://maps/forest.tscn", &"from_village", false)
	await _settle()
	_assert(_npc("npc_lumberjack_name") != null, "Penduduk Desa ada di hutan pada hari 1")
	await _talk("npc_lumberjack_name")
	_assert(bool(_gs.flags.get("ch1a_logger_met", false)), "Penduduk Desa bisa diajak bicara")


## Semua titik kerja harus bisa didatangi: bukan di dalam tembok, air, atau benda padat.
func _test_spots_reachable() -> void:
	var points: Array[Vector2] = [VillageWeekDatabase.LOGGER_POS, VillageWeekDatabase.PEN_POS, VillageWeekDatabase.SOUP_POS + Vector2(-30.0, 12.0)]
	for spec: Dictionary in VillageWeekDatabase.REPAIR_SPOTS:
		points.append(spec["pos"])
	points.append_array(VillageWeekDatabase.RABBIT_SPOTS)
	points.append_array(VillageWeekDatabase.ORE_POSITIONS)
	for trough: Vector2 in VillageWeekDatabase.TROUGH_SPOTS:
		points.append(trough + Vector2(0.0, 6.0))
	var space: PhysicsDirectSpaceState2D = _ysorted().get_world_2d().direct_space_state
	for p: Vector2 in points:
		var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
		query.position = _sm.region_to_parent_pos(&"village", p)
		query.collision_mask = 1 | 128
		_assert(space.intersect_point(query, 2).is_empty(), "titik %s bebas halangan: %s" % [p, space.intersect_point(query, 2)])


func _expect_day(day: int) -> void:
	_assert(_gs.story_stage == 6 and VillageWeekDatabase.day_of(_gs.flags) == day, "masuk hari %d" % day)
	var text: Dictionary = StoryDatabase.get_stage_for(_gs.story_stage, _gs.flags)
	_assert(str(text["stage_title"]).begins_with("Hari %d" % day) and not str(text["immediate"]).is_empty(), "teks HUD hari %d" % day)


func _evening() -> void:
	_assert(VillageWeekDatabase.task_of(_gs.flags) == VillageWeekDatabase.Task.EVENING, "tugas hari %d selesai" % VillageWeekDatabase.day_of(_gs.flags))
	await _mila()
	await _sleep()


func _mila() -> void:
	_assert(is_instance_valid(_sm._mila_node), "Mila muncul sore hari")
	if is_instance_valid(_sm._mila_node):
		(_sm._mila_node.get_node("Interactable") as Interactable).interact(null)
	await _settle()


func _sleep() -> void:
	var day: int = _gs.world_day
	_assert(is_instance_valid(_sm._rest_node), "lentera tidur muncul")
	if is_instance_valid(_sm._rest_node):
		(_sm._rest_node as Interactable).interact(null)
	await _settle()
	_assert(_gs.world_day == day + 1 or _gs.story_stage == 7, "hari berganti")


func _talk(npc_key: String) -> void:
	_assert(_sm.try_handle_npc_interaction(npc_key, null), "%s menanggapi" % npc_key)
	await _settle()


func _spots() -> Array[Interactable]:
	var out: Array[Interactable] = []
	for n: Node in _week._nodes:
		if is_instance_valid(n) and n is Interactable and not n.is_queued_for_deletion():
			out.append(n as Interactable)
	return out


func _use_first_spot() -> void:
	var spots: Array[Interactable] = _spots()
	_assert(not spots.is_empty(), "ada titik kerja")
	if not spots.is_empty():
		spots[0].interact(null)
	await _settle()


func _objective(npc_key: String) -> bool:
	return StoryDatabase.is_stage_npc_objective(npc_key, _gs.story_stage, _gs.flags)


func _npc(npc_key: String) -> NpcActor:
	for n: Node in get_nodes_in_group(&"npcs"):
		if n is NpcActor and (n as NpcActor).npc_name_key == npc_key and not n.is_queued_for_deletion():
			return n as NpcActor
	return null


func _ysorted() -> Node2D:
	return _week._village_ysorted()


func _fence_texture(fence: String) -> String:
	return (_ysorted().get_node("%s/Sprite2D" % fence) as Sprite2D).texture.resource_path


func _decor_texture(node_name: String) -> String:
	var spr: Sprite2D = _ysorted().get_node_or_null(node_name) as Sprite2D
	return spr.texture.resource_path if spr != null else ""


func _settle() -> void:
	for _i: int in 4:
		await process_frame
	await physics_frame

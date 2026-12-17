extends SceneTree
## Ladang pinjaman MC: aturan petak, tampilan, gerakan kerja, dan penyelesaian misi Bab 1A hari ke-2.

const PLAYER: PackedScene = preload("res://systems/player/player.tscn")

var _passed: int = 0
var _failed: int = 0
var _started: bool = false
var _changes: Array[StringName] = []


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
		print_rich("[color=red]HOME_FARM FAIL: %s[/color]" % msg)


func _run_all() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	_test_rules(gs)
	_test_map(gs)
	await _test_player_work(gs)
	await _test_story(gs)
	_test_world_chunk(gs)
	print("TEST_HOME_FARM: %d lolos, %d gagal" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _test_rules(gs: GameStateStore) -> void:
	gs.flags = {}
	gs.world_day = 2
	gs.story_stage = 4
	_assert(not HomeFarmDatabase.is_open(gs), "tertutup sebelum dipinjamkan")
	gs.story_stage = 5
	gs.flags = {"ch1a_day": 2, "ch1a_farm_state": 0}
	_assert(not HomeFarmDatabase.is_open(gs), "tertutup sebelum bicara dengan Pak Darto")
	gs.flags["ch1a_farm_state"] = 1
	_assert(HomeFarmDatabase.is_open(gs), "terbuka setelah dipinjamkan")
	gs.story_stage = 9
	_assert(HomeFarmDatabase.is_open(gs), "tetap terbuka setelah cerita maju")

	var order: Array[StringName] = []
	for _i: int in 4:
		order.append(HomeFarmDatabase.apply_next(gs, 0))
	_assert(str(order) == str([&"weed", &"hoe", &"plant", &"water"]), "urutan kerja %s" % [order])
	_assert(HomeFarmDatabase.apply_next(gs, 0) == &"", "tidak bisa dipanen sebelum matang")
	var stages: Array[int] = []
	for day: int in range(2, 8):
		gs.world_day = day
		stages.append(HomeFarmDatabase.growth_of(gs, 0))
	_assert(str(stages) == str([0, 0, 1, 2, 3, 3]), "tahap tumbuh per hari %s" % [stages])

	# Simpan-muat lewat JSON mengubah int menjadi float.
	gs.flags = JSON.parse_string(JSON.stringify(gs.flags)) as Dictionary
	_assert(HomeFarmDatabase.next_action(gs, 0) == &"harvest", "status bertahan setelah simpan-muat")
	var before: int = gs.get_item_count(&"carrot")
	_assert(HomeFarmDatabase.apply_next(gs, 0) == &"harvest", "panen")
	_assert(gs.get_item_count(&"carrot") == before + 6, "dapat 6 wortel")
	_assert(HomeFarmDatabase.next_action(gs, 0) == &"plant", "habis panen langsung bisa ditanam lagi")
	_assert(HomeFarmDatabase.state_of(gs, 1) == HomeFarmDatabase.BedState.WILD, "petak lain tidak ikut berubah")
	for crop: StringName in HomeFarmDatabase.BED_CROPS:
		_assert(ItemDatabase.get_item(crop) != null, "barang %s terdaftar" % crop)
		_assert(not ItemDatabase.display_name(crop).begins_with("item_"), "nama %s diterjemahkan" % crop)
		_assert(InventoryMenu.icon_for(crop) != null, "ikon %s ada" % crop)
	gs.flags["home_farm"] = "rusak"
	_assert(HomeFarmDatabase.apply_next(gs, 2) == &"weed", "data rusak tidak membuat error")


func _test_map(gs: GameStateStore) -> void:
	gs.flags = {}
	gs.story_stage = 4
	var map: Node = (load("res://maps/village.tscn") as PackedScene).instantiate()
	var farm: Node2D = map.get_node_or_null("HomeFarm") as Node2D
	_assert(farm is HomeFarm, "HomeFarm terpasang di desa")
	var terrain: TileMapLayer = map.get_node("GroundTerrain") as TileMapLayer
	var off: int = 0
	for center: Vector2 in HomeFarmDatabase.BED_CENTERS:
		var rect: Rect2 = Rect2(center - HomeFarmDatabase.BED_SIZE * 0.5, HomeFarmDatabase.BED_SIZE)
		for corner: Vector2 in [rect.position, rect.end - Vector2.ONE]:
			var atlas: Vector2i = terrain.get_cell_atlas_coords(Vector2i((corner / 16.0).floor()))
			off += int(atlas.y != 0 or atlas.x < 4 or atlas.x > 7)
	_assert(off == 0, "semua petak di atas tanah (%d meleset)" % off)
	map.free()

	var node: HomeFarm = HomeFarm.new()
	root.add_child(node)
	_assert(node.beds.size() == 4, "empat petak")
	var bed: FarmBed = node.beds[0]
	_assert(not bed.monitorable and not (bed.get_node("Soil") as Sprite2D).visible, "tertutup: hanya rumput liar")
	gs.story_stage = 9
	gs.world_day = 10
	for _i: int in 4:
		HomeFarmDatabase.apply_next(gs, 0)
	node.refresh()
	var soil: Sprite2D = bed.get_node("Soil") as Sprite2D
	_assert(bed.monitorable and soil.visible and soil.frame == 4, "tanah basah setelah disiram")
	_assert(bed.get_node("Plants").get_child_count() == 6, "enam tanaman")
	gs.set_world_day(14)
	_assert(soil.frame == 0, "ganti hari memperbarui petak")
	_assert((bed.get_node("Plants").get_child(0) as Sprite2D).frame == 3, "gambar wortel matang")
	_assert(bed.get_prompt_text() == "Panen Wortel", "teks tombol: %s" % bed.get_prompt_text())
	node.free()


func _test_player_work(gs: GameStateStore) -> void:
	gs.flags = {}
	gs.story_stage = 9
	gs.world_day = 20
	var farm: HomeFarm = HomeFarm.new()
	root.add_child(farm)
	var pl: Player = PLAYER.instantiate() as Player
	root.add_child(pl)
	pl.global_position = HomeFarmDatabase.BED_CENTERS[0] + Vector2(-34.0, 0.0)
	await process_frame
	await process_frame
	var bed: FarmBed = farm.beds[0]
	if not EventsBus.ref.farm_bed_changed.is_connected(_on_changed):
		EventsBus.ref.farm_bed_changed.connect(_on_changed)
	var visual: ModularCharacterV2 = pl.get_pixel_rig().get_v2_visual()
	for pair: Array in [["weed", "pickup"], ["hoe", "farm_hoe"], ["plant", "pickup"], ["water", "interact"]]:
		_changes.clear()
		bed.interact(pl)
		bed.interact(pl)
		await process_frame
		_assert(visual.current_anim == str(pair[1]), "%s memakai pose %s (dapat %s)" % [pair[0], pair[1], visual.current_anim])
		_assert(pl.state_machine.is_in(&"Locked"), "%s mengunci gerak" % pair[0])
		_assert(_changes.is_empty(), "%s baru berlaku setelah gerakan selesai" % pair[0])
		if pair[0] == "water":
			await create_timer(0.75).timeout
			var hand: FarmWork = _find_hand(visual)
			_assert(hand != null and hand.visible, "gembor terlihat di tangan")
		await _until_changed(4.0)
		_assert(str(_changes) == str([StringName(str(pair[0]))]), "%s tercatat sekali: %s" % [pair[0], _changes])
		_assert(pl.state_machine.is_in(&"Idle"), "%s selesai, bisa jalan lagi" % pair[0])
		_assert(is_equal_approx(pl.get_pixel_rig().playback_speed, 1.0), "kecepatan animasi kembali normal")
	await process_frame
	_assert(_find_hand(visual) == null, "benda di tangan dibersihkan")

	_changes.clear()
	farm.beds[1].interact(pl)
	await process_frame
	pl.state_machine.transition_to(&"Idle")
	await create_timer(1.6).timeout
	_assert(_changes.is_empty(), "kerja yang terpotong tidak dihitung")
	_assert(HomeFarmDatabase.state_of(gs, 1) == HomeFarmDatabase.BedState.WILD, "petak tetap seperti semula")
	pl.free()
	farm.free()


func _test_story(gs: GameStateStore) -> void:
	var sm: StoryManager = StoryManager.new()
	sm.headless_fast_mode = true
	root.add_child(sm)
	gs.story_stage = 5
	gs.world_day = 2
	gs.flags = {"ch1a_day": 2, "ch1a_farm_state": 0, "ch1a_mila_meetings": 1}
	await sm._play_ch1a_day2_farmer_briefing()
	_assert(int(gs.flags["ch1a_farm_state"]) == 1 and HomeFarmDatabase.is_open(gs), "Pak Darto meminjamkan lahan")
	for i: int in 4:
		for _step: int in 4:
			var action: StringName = HomeFarmDatabase.apply_next(gs, i)
			EventsBus.ref.farm_bed_changed.emit(i, action)
		if i == 2:
			await process_frame
			_assert(int(gs.flags["ch1a_farm_state"]) == 1, "3 petak belum cukup")
	for _i: int in 10:
		await process_frame
	_assert(int(gs.flags["ch1a_farm_state"]) == 2, "4 petak disiram menyelesaikan misi")
	_assert((gs.flags["ch1a_farm_done"] as Array).size() == 4, "hitungan jurnal 4")
	sm.free()


## Di dunia gabungan, petak dan penunjuk arah harus berada di titik yang sama.
func _test_world_chunk(gs: GameStateStore) -> void:
	gs.flags = {}
	gs.story_stage = 9
	var world: BenuaWorld = BenuaWorld.new()
	world._chunks_root = Node2D.new()
	world.add_child(world._chunks_root)
	world._load_region(&"village")
	var chunk: Node2D = world._loaded_chunks.get(&"village") as Node2D
	_assert(chunk != null and chunk.get_node_or_null("HomeFarm") is HomeFarm, "HomeFarm ikut termuat di BenuaWorld")
	world.free()


func _on_changed(_idx: int, action: StringName) -> void:
	_changes.append(action)


func _until_changed(limit: float) -> void:
	var end: int = Time.get_ticks_msec() + int(limit * 1000.0)
	while _changes.is_empty() and Time.get_ticks_msec() < end:
		await process_frame


func _find_hand(visual: Node) -> FarmWork:
	for c: Node in visual.get_children():
		if c is FarmWork:
			return c as FarmWork
	return null

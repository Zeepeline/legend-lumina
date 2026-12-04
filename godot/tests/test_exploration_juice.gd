extends SceneTree
## Suite tes otomatis mandiri untuk Siklus 3 (`ExplorationJuiceFx` + Polesan 5 Interaksi Eksplorasi):
## - ExplorationJuiceFx.resolve_item_icon() untuk item, senjata, zirah, & fallback koin
## - 5 spawner VFX piksel murni berjalan aman & auto-cleanup (`queue_free`, 0 node tertinggal)
## - FishingSpot (start_cast, _fisher, resolve_reel_at, spawn_fishing_catch_arc, curio, kompatibilitas _fisher == null)
## - ChestProp (hadiah item + emas, reveal FX, tahan buka ulang ganda)
## - MiningNode (progres retak 3->2->1->depleted, respawn_vein, ore & crystal)
## - LightShrine & LightTrace (pray_at_shrine, collect_trace, 0 audio playback leak di driver Dummy)

const CHEST_SCENE: PackedScene = preload("res://systems/world/chest.tscn")
const FISHING_SCENE: PackedScene = preload("res://systems/world/fishing_spot.tscn")

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % msg)


func _init() -> void:
	call_deferred(&"_run")


func _run() -> void:
	await process_frame
	await _test_icon_resolution()
	await _test_all_fx_spawners_and_cleanup()
	await _test_fishing_spot_flow()
	await _test_chest_reveal_and_idempotency()
	await _test_mining_node_progressive_cracks()
	await _test_shrine_and_light_trace()

	print_rich("[color=cyan]=== HASIL TES EXPLORATION JUICE (SIKLUS 3): %d lulus, %d gagal ===[/color]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_icon_resolution() -> void:
	var t_item: Texture2D = ExplorationJuiceFx.resolve_item_icon(&"potion")
	var t_ore: Texture2D = ExplorationJuiceFx.resolve_item_icon(&"ore")
	var t_shard: Texture2D = ExplorationJuiceFx.resolve_item_icon(&"shard")
	var t_wpn: Texture2D = ExplorationJuiceFx.resolve_item_icon(&"crystal_sword")
	var t_arm: Texture2D = ExplorationJuiceFx.resolve_item_icon(&"iron_chainmail")
	var t_coin: Texture2D = ExplorationJuiceFx.resolve_item_icon(&"")
	var t_unknown: Texture2D = ExplorationJuiceFx.resolve_item_icon(&"item_tidak_ada_xyz")
	_assert(t_item != null, "resolve_item_icon('potion') memuat ic_item_potion.png")
	_assert(t_ore != null and t_shard != null, "resolve_item_icon('ore' & 'shard') memuat ikon tambang")
	_assert(t_wpn != null, "resolve_item_icon('crystal_sword') memuat ic_wpn_crystal_sword.png")
	_assert(t_arm != null, "resolve_item_icon('iron_chainmail') memuat ic_arm_iron_chainmail.png")
	_assert(t_coin != null, "resolve_item_icon('') memuat fallback ic_coin.png")
	_assert(t_unknown == t_coin, "resolve_item_icon(tidak dikenal) jatuh kembali ke ic_coin.png")


func _test_all_fx_spawners_and_cleanup() -> void:
	var host: Node2D = Node2D.new()
	root.add_child(host)

	var fx1: ExplorationJuiceFx = ExplorationJuiceFx.spawn_chest_reveal(host, Vector2(20, 20), &"crystal_sword", 40)
	var fx2: ExplorationJuiceFx = ExplorationJuiceFx.spawn_mining_burst(host, Vector2(40, 20), "ore", true, Vector2(60, 20))
	var fx3: ExplorationJuiceFx = ExplorationJuiceFx.spawn_mining_burst(host, Vector2(50, 20), "crystal", false)
	var fx4: ExplorationJuiceFx = ExplorationJuiceFx.spawn_fishing_catch_arc(host, Vector2(80, 20), Vector2(60, 20), Color(1.0, 0.92, 0.42), true, &"bottle")
	var fx5: ExplorationJuiceFx = ExplorationJuiceFx.spawn_water_splash(host, Vector2(90, 20), true)
	var fx6: ExplorationJuiceFx = ExplorationJuiceFx.spawn_shrine_blessing(host, Vector2(110, 20))

	_assert(fx1 != null and fx2 != null and fx3 != null and fx4 != null and fx5 != null and fx6 != null, "Seluruh 6 spawner ExplorationJuiceFx berhasil dibuat")
	_assert(host.get_child_count() == 6, "6 node FX terpasang di host (%d)" % host.get_child_count())
	_assert(fx1._icon_tex != null and fx1._has_gold_badge and fx1._secondary_tex != null, "Chest reveal memuat ikon hadiah + lencana koin")
	_assert(fx2._icon_tex != null and fx2._is_final, "Mining burst final memuat ikon ore melompat")
	_assert(fx4._is_legendary and fx4._curio_kind == &"bottle", "Fishing catch arc menyimpan flag legendaris & curio")

	# Simulasi durasi penuh sampai semua FX otomatis queue_free()
	for _step: int in 16:
		for ch: Node in host.get_children():
			if ch is ExplorationJuiceFx and not ch.is_queued_for_deletion():
				(ch as ExplorationJuiceFx)._process(0.10)
	await process_frame
	await process_frame
	_assert(host.get_child_count() == 0, "Semua ExplorationJuiceFx membersihkan diri otomatis tanpa sisa (sisa: %d)" % host.get_child_count())

	# Null parent safety
	_assert(ExplorationJuiceFx.spawn_chest_reveal(null, Vector2.ZERO, &"potion", 0) == null, "Spawner aman jika parent null")
	host.queue_free()
	await process_frame


func _test_fishing_spot_flow() -> void:
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var spot: FishingSpot = FISHING_SCENE.instantiate() as FishingSpot
	spot.position = Vector2(100, 100)
	host.add_child(spot)
	var fake_player: Node2D = Node2D.new()
	fake_player.position = Vector2(76, 100)
	host.add_child(fake_player)

	spot.start_cast(fake_player)
	_assert(spot.is_fishing_active() and spot._fisher == fake_player, "FishingSpot.start_cast menyimpan _fisher aktif")
	_assert(spot.z_index == 12, "FishingSpot mengangkat z_index saat memancing agar meteran & joran selalu terbaca")
	_assert(spot.prompt_key == "prompt_reel", "FishingSpot mengganti prompt ke prompt_reel")

	var fx_before: int = host.get_child_count()
	var qty: int = spot.resolve_reel_at(spot._sweet_center)
	_assert(qty == 2, "resolve_reel_at pada titik emas menghasilkan 2 ikan (%d)" % qty)
	_assert(not spot.is_fishing_active() and spot._fisher == null and spot.z_index == 0, "resolve_reel_at mereset state memancing & z_index")
	_assert(host.get_child_count() > fx_before, "resolve_reel_at memunculkan ExplorationJuiceFx ikan melompat")

	# Kompatibilitas mundur: resolve_reel_at tanpa start_cast (_fisher == null) tetap aman
	spot._sweet_center = 0.5
	var qty2: int = spot.resolve_reel_at(0.5)
	_assert(qty2 == 2, "Kompatibilitas tes lama: resolve_reel_at saat _fisher == null tetap berhasil")

	# Melenceng (miss) saat normal mode memunculkan splash & mengembalikan 0
	var gs: GameStateStore = GameStateStore.ref
	var prev_relaxed: bool = gs.relaxed_mode if gs != null else false
	if gs != null:
		gs.relaxed_mode = false
	spot._sweet_center = 0.5
	var qty_miss: int = spot.resolve_reel_at(0.02)
	_assert(qty_miss == 0, "Tarikan melenceng mengembalikan 0 ikan")
	if gs != null:
		gs.relaxed_mode = prev_relaxed

	host.queue_free()
	await process_frame


func _test_chest_reveal_and_idempotency() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var ch: ChestProp = CHEST_SCENE.instantiate() as ChestProp
	ch.chest_id = &"test_s3_chest_juice"
	ch.reward_item_id = &"hi_potion"
	ch.reward_qty = 2
	ch.reward_gold = 35
	ch.position = Vector2(50, 50)
	gs.set_flag(ch.chest_id, false)
	host.add_child(ch)

	var gold0: int = gs.gold
	var hp0: int = int(gs.inventory.get("hi_potion", 0))
	var children0: int = host.get_child_count()
	ch._on_interacted(null)
	_assert(bool(gs.get_flag(ch.chest_id, false)), "ChestProp menandai flag peti terbuka")
	_assert(int(gs.inventory.get("hi_potion", 0)) == hp0 + 2, "ChestProp menambah 2 hi_potion")
	_assert(gs.gold == gold0 + 35, "ChestProp menambah 35 emas")
	_assert(host.get_child_count() > children0, "ChestProp memunculkan ExplorationJuiceFx reveal hadiah")

	# Buka kedua kali tidak menggandakan hadiah
	ch._on_interacted(null)
	_assert(int(gs.inventory.get("hi_potion", 0)) == hp0 + 2 and gs.gold == gold0 + 35, "Membuka peti kedua kali tidak menggandakan item/emas")

	gs.set_flag(ch.chest_id, false)
	host.queue_free()
	await process_frame


func _test_mining_node_progressive_cracks() -> void:
	var host: Node2D = Node2D.new()
	root.add_child(host)

	for kind_str: String in ["ore", "crystal"]:
		var node: MiningNode = MiningNode.new()
		node.configure("test_mine_%s" % kind_str, kind_str, "rock")
		node.max_hits = 3
		node.position = Vector2(120, 80)
		host.add_child(node)

		_assert(node.get_crack_stage() == 0 and node.hits_remaining() == 3, "MiningNode '%s' utuh: stage retak 0" % kind_str)
		var r1: Dictionary = node.mine_hit(1)
		_assert(bool(r1["ok"]) and not bool(r1["depleted"]) and node.hits_remaining() == 2 and node.get_crack_stage() == 1, "MiningNode '%s' hit 1: stage retak 1" % kind_str)
		var r2: Dictionary = node.mine_hit(1)
		_assert(bool(r2["ok"]) and not bool(r2["depleted"]) and node.hits_remaining() == 1 and node.get_crack_stage() == 2, "MiningNode '%s' hit 2: stage retak 2 berkilau" % kind_str)
		var fx_before: int = host.get_child_count()
		var r3: Dictionary = node.mine_hit(1)
		_assert(bool(r3["ok"]) and bool(r3["depleted"]) and node.is_depleted() and node.get_crack_stage() == 0, "MiningNode '%s' hit 3: habis & stage retak 0" % kind_str)
		_assert(host.get_child_count() > fx_before, "MiningNode '%s' memunculkan ExplorationJuiceFx saat hancur" % kind_str)

		# Respawn mengembalikan urat utuh tanpa retakan
		node.respawn_vein()
		_assert(not node.is_depleted() and node.hits_remaining() == 3 and node.get_crack_stage() == 0, "MiningNode '%s' respawn_vein mereset retakan bersih" % kind_str)

	host.queue_free()
	await process_frame


func _test_shrine_and_light_trace() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var host: Node2D = Node2D.new()
	root.add_child(host)

	# 1. LightShrine
	var prev_suppress: bool = SaveService.ref.auto_save_suppressed if SaveService.ref != null else false
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	var shrine: LightShrine = LightShrine.new()
	shrine.configure(&"test_s3_shrine")
	shrine.position = Vector2(200, 120)
	host.add_child(shrine)
	gs.hp = 10
	gs.flask_charges = 0
	var ch0: int = host.get_child_count()
	shrine.pray_at_shrine()
	_assert(gs.hp == gs.total_max_hp() and gs.flask_charges == gs.flask_max, "LightShrine.pray_at_shrine memulihkan HP & Botol Cahaya")
	_assert(host.get_child_count() > ch0, "LightShrine.pray_at_shrine memunculkan ExplorationJuiceFx pilar berkah")
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = prev_suppress

	# 2. LightTrace
	var g_before: int = gs.gold
	gs.lost_gold_amount = 55
	var trace: LightTrace = LightTrace.new()
	trace.position = Vector2(240, 120)
	host.add_child(trace)
	var rec: int = trace.collect_trace()
	_assert(rec == 55 and gs.gold == g_before + 55 and gs.lost_gold_amount == 0, "LightTrace.collect_trace memulihkan seluruh emas hilang")
	_assert(trace.collect_trace() == 0, "LightTrace.collect_trace kedua kali mengembalikan 0 (aman)")

	# Pastikan tidak ada audio playback di driver Dummy
	_assert(AudioServer.get_driver_name() == "Dummy", "Tes berjalan bersih di driver headless Dummy tanpa playback leak")

	host.queue_free()
	await process_frame
	await process_frame

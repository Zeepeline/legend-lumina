extends SceneTree
## Tes regresi & verifikasi Next Task #8:
## 1) SproutTree: 0 duplikasi _SwayDriver saat 30 pohon dimuat dalam 1 frame, unregister & Mode Hemat
## 2) Lifecycle & Kebocoran Sinyal Streaming Chunk: delta koneksi 0 pada seluruh 10 rig dunia + tween safety di BuildingProp
## 3) MarketStallRig: throttle REDRAW_STEP, Mode Hemat, visibility culling, & jam tutup
## 4) MarketFestivalRig: in-place pruning lentera & burst, _player_cache merpati, rope_points precompute, & visual_quality_changed
## 5) LivedInPropsRig & ArchiveInteriorRig: has_active_overlay_animation(), compute_door_boots(), & live visual_quality_changed

const TREE_SCENE: PackedScene = preload("res://systems/world/sprout_tree.tscn")
const HOUSE_SCENE: PackedScene = preload("res://maps/buildings/house_thatch.tscn")
const SMITH_SCENE: PackedScene = preload("res://maps/buildings/blacksmith_thatch.tscn")
const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")

var _passed: int = 0
var _failed: int = 0
var _stage_idx: int = 0
var _tree_stage: Node2D = null
var _spawned_trees: Array[SproutTree] = []
var _vq_conns_before_trees: int = 0


func _process(_delta: float) -> bool:
	if _stage_idx == 0:
		_stage_idx = 1
		_setup_sprout_tree_burst_frame()
		# Kembalikan false agar call_deferred(&"add_child", _sway_driver) tereksekusi di akhir frame ini.
		return false
	if _stage_idx == 1:
		_stage_idx = 2
		_verify_sprout_tree_burst_and_cleanup()
		_test_chunk_signal_leaks_and_building_tween_safety()
		_test_market_stall_rig_perf_and_quality()
		_test_market_festival_rig_perf_and_pruning()
		_test_lived_in_props_and_archive_rig()

		print_rich("[b]=== test_world_rigs_lifecycle_and_perf: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
		quit(0 if _failed == 0 else 1)
		return true
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _conn_counts(eb: EventsBus) -> Dictionary:
	return {
		"time": eb.time_of_day_changed.get_connections().size(),
		"day": eb.day_changed.get_connections().size() if eb.has_signal(&"day_changed") else 0,
		"weather": eb.weather_changed.get_connections().size() if eb.has_signal(&"weather_changed") else 0,
		"quality": eb.visual_quality_changed.get_connections().size() if eb.has_signal(&"visual_quality_changed") else 0,
	}


func _count_sway_drivers_on_root() -> int:
	var c: int = 0
	for ch: Node in root.get_children():
		if String(ch.name).begins_with("SproutTreeSwayDriver"):
			c += 1
	return c


func _setup_sprout_tree_burst_frame() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	_check(gs != null and eb != null, "Autoload tersedia untuk tes Next Task #8")
	if gs == null or eb == null:
		return
	gs.reset()
	gs.set_visual_quality_high(true)
	_vq_conns_before_trees = eb.visual_quality_changed.get_connections().size()

	_tree_stage = Node2D.new()
	_tree_stage.name = "TestTreeBurstStage"
	root.add_child(_tree_stage)
	_spawned_trees.clear()
	for i: int in 30:
		var t: SproutTree = TREE_SCENE.instantiate() as SproutTree
		t.position = Vector2(float(i % 6) * 48.0, float(i / 6) * 48.0)
		_tree_stage.add_child(t)
		_spawned_trees.append(t)


func _verify_sprout_tree_burst_and_cleanup() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	if gs == null or eb == null:
		return

	# Setelah flush deferred di frame 2, jumlah SproutTreeSwayDriver di root HARUS tepat 1!
	var driver_cnt: int = _count_sway_drivers_on_root()
	_check(driver_cnt == 1, "30 SproutTree dalam 1 frame hanya membuat tepat 1 SproutTreeSwayDriver (got %d)" % driver_cnt)
	_check(SproutTree._sway_driver != null and is_instance_valid(SproutTree._sway_driver) and SproutTree._sway_driver.is_inside_tree(),
		"Singleton SproutTree._sway_driver terpasang valid di SceneTree")
	_check(SproutTree._sway_driver._trees.size() == 30,
		"Seluruh 30 SproutTree terdaftar ke satu _SwayDriver (got %d)" % SproutTree._sway_driver._trees.size())
	_check(SproutTree._sway_driver.is_processing(), "_SwayDriver aktif memproses sway saat kualitas tinggi")

	# Mode Hemat harus langsung mematikan tick sway pada _SwayDriver
	gs.set_visual_quality_high(false)
	_check(not SproutTree._sway_driver.is_processing(), "_SwayDriver berhenti memproses saat visual_quality_high == false")
	gs.set_visual_quality_high(true)
	_check(SproutTree._sway_driver.is_processing(), "_SwayDriver aktif kembali saat visual_quality_high == true")

	# Unmount & free seluruh 30 pohon -> 0 koneksi yatim & daftar pohon _SwayDriver kosong
	root.remove_child(_tree_stage)
	_tree_stage.free()
	_tree_stage = null
	_spawned_trees.clear()

	_check(SproutTree._sway_driver._trees.is_empty(), "Daftar _trees di _SwayDriver kosong setelah semua pohon dilepas (got %d)" % SproutTree._sway_driver._trees.size())
	_check(not SproutTree._sway_driver.is_processing(), "_SwayDriver menonaktifkan _process saat _trees kosong")
	var vq_after: int = eb.visual_quality_changed.get_connections().size()
	_check(vq_after == _vq_conns_before_trees,
		"0 koneksi yatim pada visual_quality_changed setelah 30 SproutTree dilepas (%d vs %d)" % [vq_after, _vq_conns_before_trees])


func _test_chunk_signal_leaks_and_building_tween_safety() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	if gs == null or eb == null:
		return
	gs.reset()
	gs.world_hour = 20.0
	gs.set_visual_quality_high(true)

	var before: Dictionary = _conn_counts(eb)

	# 1) Pasang seluruh 10 jenis rig dunia sekaligus dalam satu chunk kontainer
	var chunk: Node2D = Node2D.new()
	chunk.name = "TestStreamingChunk"
	root.add_child(chunk)

	var house: BuildingProp = HOUSE_SCENE.instantiate() as BuildingProp
	house.name = "TestHouseLit"
	chunk.add_child(house)

	var smith: BuildingProp = SMITH_SCENE.instantiate() as BuildingProp
	smith.name = "TestSmithLit"
	chunk.add_child(smith)

	var tree_one: SproutTree = TREE_SCENE.instantiate() as SproutTree
	chunk.add_child(tree_one)

	var stall_spr: Sprite2D = Sprite2D.new()
	var stall_rig: MarketStallRig = MarketStallRig.new()
	stall_rig.configure(stall_spr, true)
	chunk.add_child(stall_spr)
	chunk.add_child(stall_rig)

	var smoke_rig: ChimneySmokeRig = ChimneySmokeRig.new()
	smoke_rig.configure(true)
	chunk.add_child(smoke_rig)

	var sign_rig: ShopSignRig = ShopSignRig.new()
	sign_rig.configure(&"blacksmith", false, 0.4)
	chunk.add_child(sign_rig)

	var door_fx: DoorThresholdFx = DoorThresholdFx.new()
	chunk.add_child(door_fx)

	var boat_rig: DockBoatRig = DockBoatRig.new()
	boat_rig.configure(Vector2(24.0, 20.0), false, 0.2, true)
	chunk.add_child(boat_rig)

	var fest_rig: MarketFestivalRig = MarketFestivalRig.new()
	fest_rig.configure(&"kpasar")
	chunk.add_child(fest_rig)

	var lived_rig: LivedInPropsRig = LivedInPropsRig.new()
	lived_rig.configure(&"village", null)
	chunk.add_child(lived_rig)

	var arch_rig: ArchiveInteriorRig = ArchiveInteriorRig.new()
	chunk.add_child(arch_rig)

	_check(house._has_night_fx(), "BuildingProp rumah menyala memiliki efek malam aktif")
	_check(smith.get_node_or_null("ChimneySmokeRig") != null and smith.get_node_or_null("ShopSignRig") != null,
		"BuildingProp pandai besi otomatis memasang ChimneySmokeRig & ShopSignRig")

	var during: Dictionary = _conn_counts(eb)
	_check(int(during["time"]) > int(before["time"]), "Sinyal time_of_day_changed tersambung saat chunk aktif")
	_check(int(during["quality"]) > int(before["quality"]), "Sinyal visual_quality_changed tersambung saat chunk aktif")

	# 2) Uji negatif: lepas chunk dari tree (SEBELUM free()) lalu pancarkan sinyal -> tidak boleh ada error create_tween()
	house._on_screen = true
	root.remove_child(chunk)
	eb.time_of_day_changed.emit(21.5)
	if eb.has_signal(&"weather_changed"):
		eb.weather_changed.emit(&"rain")
	if eb.has_signal(&"day_changed"):
		eb.day_changed.emit(7, 6)
	if eb.has_signal(&"visual_quality_changed"):
		eb.visual_quality_changed.emit(false)
		eb.visual_quality_changed.emit(true)
	# Panggil langsung handler pada house di luar tree untuk memverifikasi guard is_inside_tree()
	house._on_time_changed(22.0)
	house._set_peek_state(true)
	house._tween_alpha(0.5)
	_check(house._light_tween == null and house._fade_tween == null, "BuildingProp tidak membuat tween saat berada di luar SceneTree")

	var after_remove: Dictionary = _conn_counts(eb)
	_check(int(after_remove["time"]) == int(before["time"]),
		"Delta koneksi time_of_day_changed == 0 pasca remove_child (got %d vs %d)" % [int(after_remove["time"]), int(before["time"])])
	_check(int(after_remove["day"]) == int(before["day"]),
		"Delta koneksi day_changed == 0 pasca remove_child (got %d vs %d)" % [int(after_remove["day"]), int(before["day"])])
	_check(int(after_remove["weather"]) == int(before["weather"]),
		"Delta koneksi weather_changed == 0 pasca remove_child (got %d vs %d)" % [int(after_remove["weather"]), int(before["weather"])])
	_check(int(after_remove["quality"]) == int(before["quality"]),
		"Delta koneksi visual_quality_changed == 0 pasca remove_child (got %d vs %d)" % [int(after_remove["quality"]), int(before["quality"])])

	chunk.free()


func _test_market_stall_rig_perf_and_quality() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	if gs == null or eb == null:
		return
	gs.reset()
	gs.set_visual_quality_high(true)
	gs.set_world_day(7) # Hari Pasar (day_of_week == 6)
	gs.world_hour = 10.0

	var stage: Node2D = Node2D.new()
	stage.name = "TestMarketStallStage"
	var spr: Sprite2D = Sprite2D.new()
	var stall: MarketStallRig = MarketStallRig.new()
	stall.configure(spr, false)
	stage.add_child(spr)
	stage.add_child(stall)
	root.add_child(stage)

	stall._on_screen_entered()
	_check(stall.is_stall_open() and stall.is_market_banner_active(), "MarketStallRig buka & panji aktif di siang Hari Pasar")
	_check(stall.is_processing(), "MarketStallRig aktif memproses saat buka Hari Pasar + kualitas tinggi + di layar")

	# Uji throttle REDRAW_STEP
	stall._redraw_accum = 0.0
	stall._process(0.02)
	_check(stall._redraw_accum > 0.015, "MarketStallRig menahan redraw sebelum mencapai REDRAW_STEP")
	stall._process(0.06)
	_check(is_zero_approx(stall._redraw_accum), "MarketStallRig mereset akumulator redraw tepat setelah melewati REDRAW_STEP")

	# Mode Hemat mematikan _process namun panji/status tetap akurat
	eb.visual_quality_changed.emit(false)
	_check(not stall.is_processing(), "MarketStallRig mematikan _process di Mode Hemat")
	_check(stall.is_market_banner_active(), "Status panji Hari Pasar tetap aktif secara visual statis di Mode Hemat")

	# Keluar layar mematikan _process walau kualitas tinggi
	eb.visual_quality_changed.emit(true)
	_check(stall.is_processing(), "MarketStallRig kembali memproses saat kualitas kembali tinggi")
	stall._on_screen_exited()
	_check(not stall.is_processing(), "MarketStallRig berhenti memproses saat keluar viewport")
	stall._on_screen_entered()
	_check(stall.is_processing(), "MarketStallRig kembali memproses saat masuk viewport")

	# Jam tutup malam mematikan _process
	gs.world_hour = 22.0
	eb.time_of_day_changed.emit(22.0)
	_check(not stall.is_stall_open() and not stall.is_processing(), "MarketStallRig berhenti memproses saat lapak tutup malam")

	root.remove_child(stage)
	stage.free()


func _test_market_festival_rig_perf_and_pruning() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	if gs == null or eb == null:
		return
	gs.reset()
	gs.set_visual_quality_high(true)
	gs.set_world_day(7)
	gs.world_hour = 11.0

	var stage: Node2D = Node2D.new()
	stage.name = "TestFestivalStage"
	var pl: Player = PLAYER_SCENE.instantiate() as Player
	pl.global_position = Vector2(100.0, 100.0)
	var fest: MarketFestivalRig = MarketFestivalRig.new()
	fest.configure(&"kpasar")
	stage.add_child(pl)
	stage.add_child(fest)
	root.add_child(stage)

	# 1) Precompute rope_points & zone bounds
	_check(fest._strands.size() == MarketFestivalRig.KPASAR_STRANDS.size(), "MarketFestivalRig memuat semua strand kpasar")
	var all_precomputed: bool = true
	for st: Dictionary in fest._strands:
		var rpts: PackedVector2Array = st.get("rope_points", PackedVector2Array()) as PackedVector2Array
		if rpts.size() < 14:
			all_precomputed = false
	_check(all_precomputed, "Seluruh strand tali catenary memiliki rope_points yang sudah di-precompute di configure()")
	_check(fest._zone_bounds.size.x > 100.0 and fest._zone_bounds.size.y > 100.0, "_zone_bounds terhitung valid untuk culling kamera")

	# 2) In-place pruning untuk _sky_lanterns & _bursts
	fest.launch_sky_lanterns(Vector2(800.0, 620.0), 4)
	fest.spawn_confetti_burst(Vector2(800.0, 620.0))
	fest.spawn_confetti_burst(Vector2(812.0, 624.0))
	_check(fest.get_active_sky_lantern_count() == 4 and fest._bursts.size() == 2, "Lentera langit & burst konfeti bertambah")
	fest._tick_lanterns_and_bursts(1.5)
	_check(fest._bursts.is_empty() and fest.get_active_sky_lantern_count() == 4, "Burst konfeti (1.2 dtk) habis via in-place pruning sementara lentera (9 dtk) tetap naik")
	fest._tick_lanterns_and_bursts(8.0)
	_check(fest.get_active_sky_lantern_count() == 0, "Seluruh lentera langit habis bersih via in-place pruning tanpa sisa")

	# 3) Merpati terkejut oleh _player_cache lalu kembali mendarat
	_check(fest.get_grounded_pigeon_count() == 5, "5 merpati awal bertengger di alun-alun kpasar")
	pl.global_position = Vector2(736.0, 668.0)
	fest._tick_pigeons(0.1)
	_check(fest.get_grounded_pigeon_count() < 5, "Merpati terkejut & terbang saat pemain mendekat lewat lookup player ter-cache")
	# Jauhkan pemain & majukan waktu sampai merpati pulang ke ground
	pl.global_position = Vector2(100.0, 100.0)
	for _step: int in 40:
		fest._tick_pigeons(0.35)
	_check(fest.get_grounded_pigeon_count() == 5, "Merpati kembali mendarat ke posisi awal setelah pemain menjauh")

	# 4) visual_quality_changed diperbarui live
	eb.visual_quality_changed.emit(false)
	_check(not fest._high_quality, "MarketFestivalRig memperbarui _high_quality saat Mode Hemat aktif")
	eb.visual_quality_changed.emit(true)
	_check(fest._high_quality, "MarketFestivalRig mengembalikan _high_quality saat kualitas tinggi")

	var vq_before: int = eb.visual_quality_changed.get_connections().size()
	root.remove_child(stage)
	stage.free()
	_check(eb.visual_quality_changed.get_connections().size() == vq_before - 1,
		"MarketFestivalRig memutus visual_quality_changed di _exit_tree()")


func _test_lived_in_props_and_archive_rig() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var eb: EventsBus = EventsBus.ref
	if gs == null or eb == null:
		return
	gs.reset()
	gs.set_visual_quality_high(true)
	gs.world_hour = 10.0

	var stage: Node2D = Node2D.new()
	stage.name = "TestLivedAndArchiveStage"
	var lived: LivedInPropsRig = LivedInPropsRig.new()
	lived.configure(&"village", null)
	var arch: ArchiveInteriorRig = ArchiveInteriorRig.new()
	stage.add_child(lived)
	stage.add_child(arch)
	root.add_child(stage)

	# 1) LivedInPropsRig: animasi overlay aktif pada siang cerah & nonaktif saat malam hujan / Mode Hemat
	lived._hour = 10.0
	lived._rain_intensity = 0.0
	lived._puddle_wetness = 0.0
	_check(lived.has_active_overlay_animation(), "LivedInPropsRig.has_active_overlay_animation() == true di siang cerah (jemuran berkibar)")

	lived._hour = 23.0
	lived._rain_intensity = 0.8
	_check(not lived.has_active_overlay_animation(), "LivedInPropsRig.has_active_overlay_animation() == false di malam hujan")

	lived._hour = 10.0
	lived._rain_intensity = 0.0
	eb.visual_quality_changed.emit(false)
	_check(not lived.has_active_overlay_animation(), "LivedInPropsRig.has_active_overlay_animation() == false di Mode Hemat")
	eb.visual_quality_changed.emit(true)
	_check(lived.has_active_overlay_animation(), "LivedInPropsRig.has_active_overlay_animation() kembali true di kualitas tinggi")

	# Pastikan logika sepatu depan pintu tetap akurat
	gs.world_hour = 23.0
	lived._sync_state(true)
	_check(lived.get_door_count() > 0 and lived.get_active_boot_pairs() >= lived.get_door_count(),
		"LivedInPropsRig.compute_door_boots & get_active_boot_pairs tetap akurat pada pukul 23.00")

	# 2) ArchiveInteriorRig: live visual_quality_changed & throttle REDRAW_STEP
	_check(arch.is_high_quality(), "ArchiveInteriorRig awal mengikuti kualitas tinggi")
	eb.visual_quality_changed.emit(false)
	_check(not arch.is_high_quality(), "ArchiveInteriorRig merespons visual_quality_changed(false) secara live")
	eb.visual_quality_changed.emit(true)
	_check(arch.is_high_quality(), "ArchiveInteriorRig merespons visual_quality_changed(true) secara live")
	arch._redraw_accum = 0.0
	arch._process(0.02)
	_check(arch._redraw_accum > 0.015, "ArchiveInteriorRig menahan redraw sebelum REDRAW_STEP")
	arch._process(0.06)
	_check(is_zero_approx(arch._redraw_accum), "ArchiveInteriorRig mereset akumulator redraw setelah REDRAW_STEP")

	var vq_before: int = eb.visual_quality_changed.get_connections().size()
	root.remove_child(stage)
	stage.free()
	_check(eb.visual_quality_changed.get_connections().size() == vq_before - 2,
		"LivedInPropsRig & ArchiveInteriorRig keduanya memutus visual_quality_changed di _exit_tree()")

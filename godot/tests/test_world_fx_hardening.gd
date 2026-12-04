extends SceneTree
## Suite pengujian otomatis headless untuk T-36 (Siklus 7):
## 1) 0 Kebocoran sinyal EventsBus.ref pasca siklus add_child -> remove_child/free pada 10 kelas dunia
## 2) Reaksi hujan instan FireflySwarm & AmbientFoliageFx + mode Kualitas Hemat
## 3) Viewport culling VisibleOnScreenNotifier2D, throttle 15 FPS, & mode Hemat (FishingSpot, LightShrine,
##    BrazierFlameAura, WindChimeRibbonAura, HomesteadController, GalleryController)

const TRACKED_SIGNALS: Array[StringName] = [
	&"time_of_day_changed",
	&"visual_quality_changed",
	&"weather_changed",
	&"homestead_changed",
	&"inventory_changed",
	&"player_stats_changed",
]

var _passed: int = 0
var _failed: int = 0
var _sections: int = 0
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
		print_rich("[color=red]FX_HARDEN FAIL: %s[/color]" % msg)


func _snapshot_signal_counts() -> Dictionary:
	var counts: Dictionary = {}
	if EventsBus.ref == null:
		return counts
	for sig: StringName in TRACKED_SIGNALS:
		counts[sig] = EventsBus.ref.get_signal_connection_list(sig).size()
	return counts


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await _test_zero_signal_leaks()
	await _test_firefly_and_foliage_rain_shelter()
	await _test_viewport_culling_and_15fps_throttling()

	print_rich("[b]World FX Hardening (T-36) Summary: %d sections, %d passed, %d failed[/b]" % [_sections, _passed, _failed])
	_finished = true
	quit(0 if (_failed == 0 and _sections == 3) else 1)


# =========================================================================
# 1. NOL KEBOCORAN SINYAL EVENTSBUS.REF LINTAS 10 KELAS DUNIA
# =========================================================================
func _test_zero_signal_leaks() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var ev: EventsBus = EventsBus.ref
	_assert(gs != null and ev != null, "Autoload siap untuk tes kebocoran sinyal T-36")
	if gs == null or ev == null:
		return

	gs.reset()
	gs.visual_quality_high = true
	gs.homestead_upgrades.append(&"workshop")
	var before: Dictionary = _snapshot_signal_counts()

	var host: Node2D = Node2D.new()
	root.add_child(host)

	# Pasang banyak instance sekaligus (meniru beban pindah chunk nyata)
	var ff: FireflySwarm = FireflySwarm.new()
	ff.configure(Vector2(480.0, 270.0), 12, 77)
	host.add_child(ff)

	var af: AmbientFoliageFx = AmbientFoliageFx.new()
	af.configure(&"village", Vector2(480.0, 270.0))
	host.add_child(af)

	for i: int in 5:
		var np: NatureProp = NatureProp.new()
		np.prop_kind = "bush_green"
		host.add_child(np)

	for i: int in 3:
		var mh: ModularHouse = ModularHouse.new()
		mh.name = "LeakTestHouse_%d" % i
		host.add_child(mh)

	var chest_ps: PackedScene = ResourceLoader.load("res://systems/world/chest.tscn") as PackedScene
	_assert(chest_ps != null, "chest.tscn termuat untuk tes sinyal")
	if chest_ps != null:
		var cp: Node = chest_ps.instantiate()
		host.add_child(cp)

	var hc: HomesteadController = HomesteadController.new()
	host.add_child(hc)

	var gc: GalleryController = GalleryController.new()
	host.add_child(gc)

	var ls: LightShrine = LightShrine.new()
	ls.configure(&"shrine_leak_test")
	host.add_child(ls)

	SnowBiomeKitSpawner.attach_to_snow(host)
	MeadowBiomeKitSpawner.attach_to_meadow(host)
	await process_frame

	var during: Dictionary = _snapshot_signal_counts()
	_assert(int(during[&"visual_quality_changed"]) > int(before[&"visual_quality_changed"]), "Saat aktif, node dunia terhubung ke visual_quality_changed")
	_assert(int(during[&"time_of_day_changed"]) > int(before[&"time_of_day_changed"]), "Saat aktif, node dunia terhubung ke time_of_day_changed")
	_assert(int(during[&"weather_changed"]) > int(before[&"weather_changed"]), "Saat aktif, node dunia terhubung ke weather_changed")

	# Lepas dan bebaskan seluruh host (mensimulasikan pindah peta)
	root.remove_child(host)
	host.free()
	await process_frame

	var after: Dictionary = _snapshot_signal_counts()
	for sig: StringName in TRACKED_SIGNALS:
		var b_cnt: int = int(before[sig])
		var a_cnt: int = int(after[sig])
		_assert(a_cnt == b_cnt, "0 kebocoran sinyal pada EventsBus.%s (sebelum=%d, sesudah=%d)" % [String(sig), b_cnt, a_cnt])

	_sections += 1


# =========================================================================
# 2. REAKSI HUJAN INSTAN FIREFLYSWARM & AMBIENTFOLIAGEFX + MODE HEMAT
# =========================================================================
func _test_firefly_and_foliage_rain_shelter() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var ev: EventsBus = EventsBus.ref
	_assert(gs != null and ev != null, "Autoload siap untuk tes hujan kunang-kunang & dedaunan")
	if gs == null or ev == null:
		return

	gs.reset()
	gs.visual_quality_high = true
	gs.world_hour = 21.5

	var host: Node2D = Node2D.new()
	root.add_child(host)

	var ff: FireflySwarm = FireflySwarm.new()
	ff.configure(Vector2(480.0, 270.0), 16, 42)
	host.add_child(ff)
	await process_frame

	_assert(ff.visible and ff.is_processing(), "FireflySwarm aktif & terlihat pada malam cerah (21:30)")

	# Hujan turun -> kunang-kunang langsung berteduh!
	ev.weather_changed.emit(&"rain")
	_assert(not ff.visible and not ff.is_processing(), "FireflySwarm langsung padam & tidur (0% CPU) saat hujan turun")

	# Hujan reda -> kunang-kunang muncul lagi!
	ev.weather_changed.emit(&"clear")
	_assert(ff.visible and ff.is_processing(), "FireflySwarm kembali aktif saat cuaca cerah di malam hari")

	# Mode Kualitas Hemat -> kunang-kunang tidur
	gs.visual_quality_high = false
	ev.visual_quality_changed.emit(false)
	_assert(not ff.visible and not ff.is_processing(), "FireflySwarm tidur total di Mode Kualitas Hemat")
	gs.visual_quality_high = true
	ev.visual_quality_changed.emit(true)

	# Uji AmbientFoliageFx di siang hari (11:00) bereaksi instan terhadap weather_changed
	gs.world_hour = 11.0
	ev.time_of_day_changed.emit(11.0)
	_assert(not ff.visible and not ff.is_processing(), "FireflySwarm tidur di siang hari (11:00)")

	var af: AmbientFoliageFx = AmbientFoliageFx.new()
	af.configure(&"meadow", Vector2(480.0, 270.0))
	host.add_child(af)
	await process_frame

	_assert(af.visible and af.is_processing(), "AmbientFoliageFx aktif pada siang cerah (11:00)")
	ev.weather_changed.emit(&"rain")
	_assert(not af.visible and not af.is_processing(), "AmbientFoliageFx langsung tidur saat weather_changed(&'rain') tanpa polling")
	ev.weather_changed.emit(&"clear")
	_assert(af.visible and af.is_processing(), "AmbientFoliageFx kembali aktif saat hujan berhenti")

	root.remove_child(host)
	host.free()
	await process_frame
	_sections += 1


# =========================================================================
# 3. VIEWPORT CULLING, THROTTLE 15 FPS, & MODE HEMAT ANDROID 480x270
# =========================================================================
func _test_viewport_culling_and_15fps_throttling() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var ev: EventsBus = EventsBus.ref
	_assert(gs != null and ev != null, "Autoload siap untuk tes culling & 15 FPS")
	if gs == null or ev == null:
		return

	gs.reset()
	gs.visual_quality_high = true

	var host: Node2D = Node2D.new()
	root.add_child(host)

	# 3a) BrazierFlameAura & WindChimeRibbonAura
	SnowBiomeKitSpawner.attach_to_snow(host)
	MeadowBiomeKitSpawner.attach_to_meadow(host)
	await process_frame

	var brazier_aura: Node2D = host.get_node_or_null("SnowKit_snow_south/BrazierFlameAura") as Node2D
	var chime_aura: Node2D = host.get_node_or_null("MeadowKit_meadow_chime_west/WindChimeRibbonAura") as Node2D
	_assert(brazier_aura != null and chime_aura != null, "BrazierFlameAura & WindChimeRibbonAura terpasang")

	if brazier_aura != null:
		var vn_b: VisibleOnScreenNotifier2D = brazier_aura.get_node_or_null("VisNotifier") as VisibleOnScreenNotifier2D
		_assert(vn_b != null, "BrazierFlameAura memiliki VisibleOnScreenNotifier2D")
		_assert(float(brazier_aura.get("REDRAW_STEP")) >= 0.06, "BrazierFlameAura dibatasi <= 15 FPS")
		_assert(brazier_aura.is_processing(), "BrazierFlameAura aktif di kualitas Tinggi & on-screen")
		brazier_aura.call("_on_screen_exited")
		_assert(not brazier_aura.is_processing(), "BrazierFlameAura tidur (0% CPU) saat off-screen")
		brazier_aura.call("_on_screen_entered")
		_assert(brazier_aura.is_processing(), "BrazierFlameAura bangun saat masuk layar")

	if chime_aura != null:
		var vn_c: VisibleOnScreenNotifier2D = chime_aura.get_node_or_null("VisNotifier") as VisibleOnScreenNotifier2D
		_assert(vn_c != null, "WindChimeRibbonAura memiliki VisibleOnScreenNotifier2D")
		_assert(float(chime_aura.get("REDRAW_STEP")) >= 0.06, "WindChimeRibbonAura dibatasi <= 15 FPS")
		_assert(chime_aura.is_processing(), "WindChimeRibbonAura aktif di kualitas Tinggi & on-screen")
		chime_aura.call("_on_screen_exited")
		_assert(not chime_aura.is_processing(), "WindChimeRibbonAura tidur (0% CPU) saat off-screen")
		chime_aura.call("_on_screen_entered")
		_assert(chime_aura.is_processing(), "WindChimeRibbonAura bangun saat masuk layar")

	# 3b) FishingSpot: idle off-screen tidur, aktif memancing tetap 60 FPS penuh!
	var fs: FishingSpot = FishingSpot.new()
	host.add_child(fs)
	var dummy_player: Node2D = Node2D.new()
	dummy_player.position = Vector2(12.0, 0.0)
	host.add_child(dummy_player)
	await process_frame

	var vn_f: VisibleOnScreenNotifier2D = fs.get_node_or_null("VisNotifier") as VisibleOnScreenNotifier2D
	_assert(vn_f != null, "FishingSpot memiliki VisibleOnScreenNotifier2D")
	_assert(FishingSpot.IDLE_REDRAW_STEP >= 0.06, "FishingSpot idle dibatasi <= 15 FPS")
	fs.call("_on_screen_exited")
	_assert(not fs.is_processing(), "FishingSpot idle tidur (0% CPU) saat off-screen")
	fs.start_cast(dummy_player)
	_assert(fs.is_fishing_active() and fs.is_processing(), "FishingSpot langsung aktif 60 FPS saat mulai memancing")
	var bar_before: float = fs.get_cursor_ratio()
	fs._process(0.016)
	_assert(not is_equal_approx(fs.get_cursor_ratio(), bar_before), "Meteran tangkapan FishingSpot tetap berjalan presisi per-frame (60 FPS)")
	fs.call("_cancel_fishing")
	_assert(not fs.is_fishing_active() and not fs.is_processing(), "FishingSpot kembali tidur saat selesai memancing di luar layar")
	fs.call("_on_screen_entered")
	_assert(fs.is_processing(), "FishingSpot kembali aktif saat masuk viewport")

	# 3c) LightShrine, HomesteadController, & GalleryController: throttle 15 FPS & mode Hemat
	gs.homestead_upgrades.append(&"arcane_study")
	gs.flags["boss_squeen"] = true
	var ls: LightShrine = LightShrine.new()
	var hc: HomesteadController = HomesteadController.new()
	var gc: GalleryController = GalleryController.new()
	host.add_child(ls)
	host.add_child(hc)
	host.add_child(gc)
	await process_frame

	_assert(LightShrine.REDRAW_STEP >= 0.06, "LightShrine dibatasi <= 15 FPS")
	_assert(HomesteadController.REDRAW_STEP >= 0.06, "HomesteadController dibatasi <= 15 FPS")
	_assert(GalleryController.REDRAW_STEP >= 0.06, "GalleryController dibatasi <= 15 FPS")
	_assert(hc.is_processing() and gc.is_processing(), "HomesteadController & GalleryController aktif saat kualitas Tinggi dengan dekorasi/koleksi")

	# Mode Kualitas Hemat mematikan loop animasi seluruh rig aura & interior
	gs.visual_quality_high = false
	ev.visual_quality_changed.emit(false)
	_assert(brazier_aura != null and not brazier_aura.is_processing(), "BrazierFlameAura tidur di Mode Kualitas Hemat")
	_assert(chime_aura != null and not chime_aura.is_processing(), "WindChimeRibbonAura tidur di Mode Kualitas Hemat")
	_assert(not ls.is_processing(), "LightShrine tidur di Mode Kualitas Hemat")
	_assert(not hc.is_processing(), "HomesteadController tidur di Mode Kualitas Hemat")
	_assert(not gc.is_processing(), "GalleryController tidur di Mode Kualitas Hemat")

	gs.visual_quality_high = true
	ev.visual_quality_changed.emit(true)
	_assert(hc.is_processing() and gc.is_processing(), "HomesteadController & GalleryController aktif lagi saat kembali ke kualitas Tinggi")

	root.remove_child(host)
	host.free()
	await process_frame
	_sections += 1

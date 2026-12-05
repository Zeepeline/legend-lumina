extends SceneTree
## Tes regresi & verifikasi Next Task #4:
## 1) WeatherOverlay + AtmosphereController + DayNightController: 0 runtime error pada sinyal enemy_defeated 3-argumen,
##    siklus hujan abadi Rawa Senja pra-bos & cerah pasca-bos, pelunakan badai Puncak Beku + sunbeam pagi, tint DayNight pasca-bos & home_gallery
## 2) EnemyDeadState: boss_flag diset SEBELUM enemy_defeated dipancarkan, plus null-safety
## 3) ArenaTrialController: anti-false-victory saat player_died atau _spawned_enemies kosong, notifikasi level-up, & rekor waktu
## 4) SceneService: _on_player_died aman di headless (tanpa fade hang) & _exit_tree membersihkan ref

const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const WITCH_DATA: EnemyData = preload("res://data/enemies/witch.tres")
const MIMIC_DATA: EnemyData = preload("res://data/enemies/mimic.tres")

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	_test_weather_atmosphere_daynight_boss_reactivity()
	_test_enemy_dead_boss_flag_order()
	_test_arena_trial_anti_false_victory_and_rewards()
	_test_scene_service_headless_death_and_cleanup()

	print_rich("[b]=== test_boss_reactivity_weather_and_arena: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _test_weather_atmosphere_daynight_boss_reactivity() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var bus: EventsBus = EventsBus.ref
	_check(gs != null and bus != null, "Autoload GameStateStore & EventsBus tersedia")
	if gs == null or bus == null:
		return

	gs.reset()
	gs.is_indoor = false
	gs.is_dark_cave = false
	gs.visual_quality_high = true
	gs.world_hour = 8.5

	var holder: Node2D = Node2D.new()
	holder.name = "TestWorldReactivityHolder"
	var dn: DayNightController = DayNightController.new()
	var atmo: AtmosphereController = AtmosphereController.new()
	var weather: WeatherOverlay = WeatherOverlay.new()
	holder.add_child(dn)
	holder.add_child(atmo)
	holder.add_child(weather)
	root.add_child(holder)

	_check(WeatherOverlay.ref == weather, "WeatherOverlay.ref terdaftar")
	_check(AtmosphereController.ref == atmo, "AtmosphereController.ref terdaftar")

	# 1) Rawa Senja sebelum boss_witch kalah: hujan abadi bertahan melewati expiry _cycle_timer
	gs.current_map = "res://maps/swamp.tscn"
	bus.map_changed.emit(gs.current_map, &"default")
	_check(weather.weather_mode == &"rain", "Rawa Senja mulai dengan hujan saat boss_witch belum kalah")
	weather._cycle_timer = 0.01
	weather._process(0.05)
	_check(weather.weather_mode == &"rain", "Siklus auto_weather menjaga hujan Rawa Senja saat boss_witch belum kalah")

	var swamp_tint_before: Color = dn._compute_target_color(10.0)
	var swamp_atmo_before: Dictionary = atmo.get_target_snapshot()

	# Kalahkan Penyihir Rawa: set boss_witch lalu pancarkan enemy_defeated 3 argumen -> 0 runtime error!
	var weather_events: Array[StringName] = []
	var on_w: Callable = func(m: StringName) -> void:
		weather_events.append(m)
	bus.weather_changed.connect(on_w)

	gs.set_flag(&"boss_witch", true)
	bus.enemy_defeated.emit(&"witch", 260, 180)
	_check(weather.weather_mode == &"clear", "Langit Rawa Senja menjadi clear setelah boss_witch dikalahkan")
	_check(weather_events.has(&"clear"), "weather_changed(&'clear') dipancarkan setelah boss_witch tumbang")

	weather.set_weather(&"clear", false, true)
	var swamp_tint_after: Color = dn._compute_target_color(10.0)
	var swamp_atmo_after: Dictionary = atmo.get_target_snapshot()
	_check(swamp_tint_after.r > swamp_tint_before.r and swamp_tint_after.g > swamp_tint_before.g, "DayNight tint Rawa Senja melunak setelah boss_witch kalah")
	_check(float(swamp_atmo_after.get("vig", 1.0)) < float(swamp_atmo_before.get("vig", 0.0)), "Atmosphere vignette Rawa Senja berkurang setelah boss_witch kalah")

	# 2) Puncak Beku: badai melunak + sunbeam pagi terbuka setelah boss_kryos kalah
	gs.current_map = "res://maps/snow.tscn"
	gs.world_hour = 8.5
	bus.map_changed.emit(gs.current_map, &"default")
	_check(weather.weather_mode == &"snow" and not weather.is_snow_calm(), "Puncak Beku mulai dengan badai salju (snow_calm=false)")
	var snow_atmo_before: Dictionary = atmo.get_target_snapshot()
	_check(float(snow_atmo_before.get("beam_a", 1.0)) <= 0.001, "Sunbeam Puncak Beku tertutup sebelum boss_kryos kalah")

	weather_events.clear()
	gs.set_flag(&"boss_kryos", true)
	bus.enemy_defeated.emit(&"kryos", 380, 320)
	_check(weather.is_snow_calm(), "Badai Puncak Beku melunak (snow_calm=true) setelah boss_kryos kalah")
	_check(weather_events.has(&"snow"), "weather_changed dipancarkan saat badai Puncak Beku melunak")
	var snow_atmo_after: Dictionary = atmo.get_target_snapshot()
	_check(float(snow_atmo_after.get("beam_a", 0.0)) > 0.1, "Sunbeam pagi Puncak Beku terbuka setelah boss_kryos kalah (beam_a=%.2f)" % float(snow_atmo_after.get("beam_a", 0.0)))

	# 3) Hutan Dalam: tint DayNight asli pra-bos & melunak pasca kedua bos kalah
	gs.current_map = "res://maps/deepwood.tscn"
	weather.set_weather(&"clear", false, true)
	var dw_before: Color = dn._compute_target_color(10.0)
	var expected_dw_base: Color = dn._color_for_hour(10.0)
	var dw_bt: Color = DayNightController.BIOME_TINTS[&"deepwood"] as Color
	_check(is_equal_approx(dw_before.r, expected_dw_base.r * dw_bt.r), "Tint Hutan Dalam pra-bos cocok eksak dengan BIOME_TINTS")
	gs.set_flag(&"boss_slaver_captain", true)
	gs.set_flag(&"boss_squeen", true)
	var dw_after: Color = dn._compute_target_color(10.0)
	_check(dw_after.r > dw_before.r and dw_after.g > dw_before.g, "Tint Hutan Dalam melunak setelah boss_slaver_captain & boss_squeen kalah")

	# 4) Loteng Rumah Arka (home_gallery) memakai tint interior hangat saat visual_quality_high
	gs.is_indoor = true
	gs.current_map = "res://maps/interiors/home_gallery.tscn"
	var gal_col: Color = dn._compute_target_color(12.0)
	_check(is_equal_approx(gal_col.r, 0.78) and is_equal_approx(gal_col.g, 0.74), "home_gallery mendapat tint interior hangat pada kualitas tinggi")

	bus.weather_changed.disconnect(on_w)
	root.remove_child(holder)
	holder.free()
	_check(WeatherOverlay.ref == null, "WeatherOverlay.ref dibersihkan di _exit_tree")
	_check(AtmosphereController.ref == null, "AtmosphereController.ref dibersihkan di _exit_tree")
	gs.reset()


func _test_enemy_dead_boss_flag_order() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var bus: EventsBus = EventsBus.ref
	if gs == null or bus == null:
		return
	gs.reset()

	var arena_stub: Node2D = Node2D.new()
	arena_stub.name = "TestEnemyDeadStage"
	root.add_child(arena_stub)

	# 1) Uji urutan boss_flag == true SAAT enemy_defeated diterima pendengar
	var boss_inst: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	var boss_data: EnemyData = WITCH_DATA.duplicate() as EnemyData
	boss_data.is_boss = true
	boss_data.boss_flag = &"boss_witch"
	boss_inst.data = boss_data
	arena_stub.add_child(boss_inst)

	var flag_seen_at_emit: Array[bool] = []
	var on_defeat: Callable = func(eid: StringName, _exp: int, _gold: int) -> void:
		if eid == boss_data.id:
			flag_seen_at_emit.append(bool(gs.get_flag(&"boss_witch", false)))
	bus.enemy_defeated.connect(on_defeat)

	var dead_st: EnemyDeadState = EnemyDeadState.new()
	dead_st.actor = boss_inst
	dead_st.enter({})
	_check(flag_seen_at_emit.size() == 1 and flag_seen_at_emit[0], "EnemyDeadState menyetel boss_flag SEBELUM memancarkan enemy_defeated")
	bus.enemy_defeated.disconnect(on_defeat)

	# 2) Uji musuh non-bos aman tanpa crash
	var mob_inst: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	var mob_data: EnemyData = MIMIC_DATA.duplicate() as EnemyData
	mob_data.is_boss = false
	mob_data.boss_flag = &""
	mob_inst.data = mob_data
	arena_stub.add_child(mob_inst)

	var mob_emitted: Array[StringName] = []
	var on_mob: Callable = func(eid: StringName, _exp: int, _gold: int) -> void:
		mob_emitted.append(eid)
	bus.enemy_defeated.connect(on_mob)
	var dead_st2: EnemyDeadState = EnemyDeadState.new()
	dead_st2.actor = mob_inst
	dead_st2.enter({})
	_check(mob_emitted.has(mob_data.id), "EnemyDeadState memancarkan enemy_defeated untuk musuh non-bos tanpa error")
	bus.enemy_defeated.disconnect(on_mob)

	dead_st.free()
	dead_st2.free()
	root.remove_child(arena_stub)
	arena_stub.free()
	gs.reset()


func _test_arena_trial_anti_false_victory_and_rewards() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var bus: EventsBus = EventsBus.ref
	if gs == null or bus == null:
		return
	gs.reset()

	var stage: Node2D = Node2D.new()
	stage.name = "TestArenaStage"
	var ysorted: Node2D = Node2D.new()
	ysorted.name = "YSorted"
	stage.add_child(ysorted)
	var ctrl: ArenaTrialController = ArenaTrialController.new()
	stage.add_child(ctrl)
	root.add_child(stage)

	# 1) Negative test: _spawned_enemies kosong tidak boleh memicu kemenangan palsu
	ctrl._trial_active = true
	ctrl._trial_tier = 3
	ctrl._spawned_enemies.clear()
	ctrl._check_delay = 0.0
	ctrl._physics_process(0.1)
	_check(int(gs.get_flag(&"arena_wins", 0)) == 0, "ArenaTrialController tidak memberi kemenangan palsu saat _spawned_enemies kosong")
	ctrl._trial_active = false

	# 2) Mulai trial tier 2 -> 3 musuh ter-spawn & trial aktif
	ctrl.start_trial(2)
	_check(ctrl.is_trial_active() and ctrl.get_trial_tier() == 2, "start_trial(2) mengaktifkan trial tier 2")
	_check(ctrl._spawned_enemies.size() == 3, "start_trial(2) memunculkan 3 musuh gelombang")

	# 3) player_died di tengah pertandingan langsung membatalkan trial tanpa hadiah palsu
	bus.player_died.emit()
	_check(not ctrl.is_trial_active(), "player_died langsung membatalkan trial aktif")
	var gold_after_die: int = gs.gold
	for en: EnemyBase in ctrl._spawned_enemies:
		if is_instance_valid(en):
			en.hp = 0
	ctrl._check_delay = 0.0
	ctrl._physics_process(0.1)
	_check(int(gs.get_flag(&"arena_wins", 0)) == 0 and gs.gold == gold_after_die, "Tidak ada hadiah/kemenangan palsu setelah player_died")

	# 4) Kemenangan sah tier 3 + verifikasi notifikasi level-up, bonus item shard, dan rekor waktu
	gs.reset()
	gs.level = 1
	gs.exp = CombatMath.exp_to_next_level(1) - 10
	var notifs: Array[String] = []
	var on_notif: Callable = func(msg: String) -> void:
		notifs.append(msg)
	bus.notification_requested.connect(on_notif)

	ctrl.start_trial(3)
	_check(ctrl.is_trial_active() and ctrl.get_trial_tier() == 3, "start_trial(3) aktif")
	for en2: EnemyBase in ctrl._spawned_enemies:
		if is_instance_valid(en2):
			en2.hp = 0
	ctrl._check_delay = 0.0
	ctrl._elapsed_sec = 14.5
	ctrl._physics_process(0.1)

	_check(not ctrl.is_trial_active(), "Trial selesai dan dinonaktifkan setelah semua musuh tumbang")
	_check(int(gs.get_flag(&"arena_wins", 0)) == 1, "arena_wins bertambah menjadi 1")
	_check(int(gs.get_flag(&"arena_best_tier", 0)) == 3, "arena_best_tier mencatat tier 3")
	_check(float(gs.get_flag(&"arena_best_time_t3", 0.0)) > 14.0, "arena_best_time_t3 tersimpan")
	_check(int(gs.inventory.get(&"shard", 0)) >= 1, "Hadiah bonus tier 3 (shard) diberikan")
	_check(gs.level > 1, "EXP kemenangan Gelanggang menaikkan level pemain")
	var expected_lvl_msg: String = tr("msg_level_up") % gs.level
	_check(notifs.has(expected_lvl_msg), "Notifikasi level-up dipancarkan saat menang Gelanggang")

	bus.notification_requested.disconnect(on_notif)
	root.remove_child(stage)
	stage.free()
	gs.reset()


func _test_scene_service_headless_death_and_cleanup() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var saved_sv: SceneService = SceneService.ref
	if gs == null:
		return
	gs.reset()
	gs.gold = 100

	# Uji instance SceneService terpisah untuk _on_player_died (headless, tanpa _world_root & tanpa fade hang) dan _exit_tree
	var sv_tmp: SceneService = SceneService.new()
	root.add_child(sv_tmp)
	_check(SceneService.ref == sv_tmp, "SceneService._enter_tree mendaftarkan ref")
	sv_tmp._on_player_died()
	_check(not sv_tmp.is_busy(), "SceneService._on_player_died tidak menggantung _busy di headless")
	_check(gs.hp == gs.total_max_hp(), "SceneService._on_player_died memulihkan HP via respawn_after_defeat")
	root.remove_child(sv_tmp)
	_check(SceneService.ref == null, "SceneService._exit_tree membersihkan SceneService.ref")
	sv_tmp.free()

	# Pulihkan autoload SceneService.ref
	SceneService.ref = saved_sv
	gs.reset()

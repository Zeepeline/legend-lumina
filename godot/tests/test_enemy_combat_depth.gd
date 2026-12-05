extends SceneTree
## Suite tes otomatis mandiri untuk Siklus 5 (`EnemyCombatFx` + Kedalaman Tempur Musuh & Bos):
## - EnemyIdleState aggro alert + cooldown anti-spam
## - EnemyWindupState telegraf non-bos (melee & ranged) + auto-cancel saat diinterupsi
## - Serangan Berantai 2-hit Bos Fase 2 & elit + pembatasan 1-hit di relaxed_mode
## - Jendela hukuman `is_punishable` (+25% bonus damage "BALAS!", konsumsi status, regresi math normal)
## - Transisi Bos Fase 2 (spawn_phase2_enrage, aura _combat_fx, sleep saat culled/mati)
## - Trailing HP bar (`HpBarTrail` di `HpBarBg`) & drop loot koin/item melompat (0 leak)

const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const MIMIC_DATA: EnemyData = preload("res://data/enemies/mimic.tres")
const SLAVER_DATA: EnemyData = preload("res://data/enemies/slaver.tres")
const ARCHER_DATA: EnemyData = preload("res://data/enemies/bandit_archer.tres")
const SAMURAI_DATA: EnemyData = preload("res://data/enemies/samurai.tres")
const WITCH_DATA: EnemyData = preload("res://data/enemies/witch.tres")
const KRYOS_DATA: EnemyData = preload("res://data/enemies/kryos.tres")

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
	await _test_aggro_alert_and_non_boss_telegraph()
	await _test_phase2_chain_attack_and_relaxed_mode()
	await _test_punish_window_bonus_and_math()
	await _test_boss_phase2_enrage_aura_and_cull()
	await _test_trailing_hp_bar_and_loot_drop_cleanup()

	print_rich("[color=cyan]=== HASIL TES ENEMY COMBAT DEPTH (SIKLUS 5): %d lulus, %d gagal ===[/color]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_aggro_alert_and_non_boss_telegraph() -> void:
	var host: Node2D = Node2D.new()
	root.add_child(host)

	var fake_pl: Node2D = Node2D.new()
	fake_pl.add_to_group(&"player")
	fake_pl.position = Vector2(120, 100)
	host.add_child(fake_pl)

	var mimic: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	mimic.data = MIMIC_DATA
	mimic.position = Vector2(100, 100)
	host.add_child(mimic)

	# 1. Aggro alert dari EnemyIdleState + cooldown anti-spam
	var c0: int = host.get_child_count()
	mimic.trigger_aggro_alert()
	var c1: int = host.get_child_count()
	mimic.trigger_aggro_alert()
	var c2: int = host.get_child_count()
	_assert(c1 == c0 + 1, "trigger_aggro_alert() memunculkan 1 lencana '!'")
	_assert(c2 == c1, "Cooldown aggro alert mencegah spam bertubi-tubi")

	# 2. Windup non-bos melee & ranged memunculkan telegraf + auto-cancel saat diinterupsi
	mimic.state_machine.transition_to(&"Windup")
	_assert(mimic._active_telegraph != null and is_instance_valid(mimic._active_telegraph), "Non-bos melee (Mimic) memunculkan telegraf lantai saat Windup")
	var tele_ref: EnemyCombatFx = mimic._active_telegraph
	mimic.state_machine.transition_to(&"Hurt")
	await process_frame
	_assert(mimic._active_telegraph == null and not is_instance_valid(tele_ref), "Telegraf dibersihkan otomatis saat Windup diinterupsi ke Hurt")

	var archer: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	archer.data = ARCHER_DATA
	archer.position = Vector2(160, 100)
	host.add_child(archer)
	archer.state_machine.transition_to(&"Windup")
	_assert(archer._active_telegraph != null and archer._active_telegraph._is_ranged, "Non-bos ranged (Bandit Archer) memunculkan garis bidik putus-putus")
	archer.clear_active_telegraph()

	host.queue_free()
	await process_frame


func _test_phase2_chain_attack_and_relaxed_mode() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var prev_relaxed: bool = gs.relaxed_mode if gs != null else false
	var host: Node2D = Node2D.new()
	root.add_child(host)

	var fake_pl: Node2D = Node2D.new()
	fake_pl.add_to_group(&"player")
	fake_pl.position = Vector2(128, 100)
	host.add_child(fake_pl)

	if gs != null:
		gs.relaxed_mode = false
		gs.set_flag(SAMURAI_DATA.boss_flag, false)
		gs.set_flag(WITCH_DATA.boss_flag, false)
		gs.set_flag(KRYOS_DATA.boss_flag, false)

	for bdata: EnemyData in [SAMURAI_DATA, WITCH_DATA, KRYOS_DATA]:
		var boss: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
		boss.data = bdata
		boss.position = Vector2(100, 100)
		host.add_child(boss)
		boss.phase2 = true
		_assert(boss.supports_chain_attack(), "Bos Fase 2 '%s' mengaktifkan serangan berantai 2-hit di mode Normal" % String(bdata.id))

		boss.state_machine.transition_to(&"Attack")
		var atk_st: EnemyAttackState = boss.state_machine.get_node_or_null(^"Attack") as EnemyAttackState
		_assert(atk_st != null and atk_st._chain_total == 2, "EnemyAttackState Bos '%s' Fase 2 memakai _chain_total == 2" % String(bdata.id))

		# Simulasi sampai masuk jeda chain (strike 1 selesai -> chain gap)
		var saw_gap: bool = false
		var saw_second_strike: bool = false
		var saw_punishable: bool = false
		for _step: int in 90:
			if boss.state_machine.is_in(&"Attack"):
				atk_st.physics_update(0.05)
				if atk_st._in_chain_gap:
					saw_gap = true
				if atk_st._strike_idx == 1 and not atk_st._in_chain_gap:
					saw_second_strike = true
				if boss.is_punishable:
					saw_punishable = true
		_assert(saw_gap and saw_second_strike, "Bos '%s' mengeksekusi jeda rantai & hantaman ke-2" % String(bdata.id))
		_assert(saw_punishable, "Bos '%s' membuka jendela hukuman (is_punishable=true) pasca serangan berantai" % String(bdata.id))
		_assert(not boss.is_punishable and boss.state_machine.is_in(&"Chase"), "Bos '%s' menutup jendela hukuman & kembali ke Chase" % String(bdata.id))

	# Mode santai (relaxed_mode == true): rantai dibatasi 1-hit
	if gs != null:
		gs.relaxed_mode = true
		var slaver: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
		slaver.data = SLAVER_DATA
		host.add_child(slaver)
		_assert(not slaver.supports_chain_attack(), "Pada relaxed_mode=true, serangan berantai dibatasi 1-hit")
		gs.relaxed_mode = prev_relaxed

	host.queue_free()
	await process_frame


func _test_punish_window_bonus_and_math() -> void:
	var host: Node2D = Node2D.new()
	root.add_child(host)

	var en: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	en.data = SLAVER_DATA
	en.position = Vector2(100, 100)
	host.add_child(en)

	# 1. Normal (is_punishable == false): damage 20 -> HP turun tepat 20
	en.hp = 100
	en.max_hp = 100
	en.set_punishable(false)
	en.apply_direct_damage(20, false, Vector2.ZERO)
	_assert(en.hp == 80, "Damage normal 20 mengurangi HP tepat 20 (sisa %d)" % en.hp)

	# 2. Jendela Hukuman (is_punishable == true): damage 20 -> bonus +25% = 25, lalu is_punishable dikonsumsi (false)
	en.hp = 100
	en.state_machine.transition_to(&"Idle")
	en.set_punishable(true)
	_assert(en.is_punishable and en._combat_fx != null and en._combat_fx.visible, "set_punishable(true) menyalakan aura jendela hukuman")
	en.apply_direct_damage(20, false, Vector2.ZERO)
	_assert(en.hp == 75, "Jendela hukuman 'BALAS!' memberi bonus +25%% (20 -> 25, sisa HP %d)" % en.hp)
	_assert(not en.is_punishable, "Status is_punishable otomatis dikonsumsi setelah pukulan balasan")

	host.queue_free()
	await process_frame


func _test_boss_phase2_enrage_aura_and_cull() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		gs.set_flag(SAMURAI_DATA.boss_flag, false)
	var host: Node2D = Node2D.new()
	root.add_child(host)

	var boss: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	boss.data = SAMURAI_DATA
	boss.position = Vector2(100, 100)
	host.add_child(boss)

	_assert(not boss.phase2 and boss._combat_fx == null, "Bos Fase 1 tidak menyalakan aura Fase 2 (lazy 0 overhead)")
	var half_hit: int = int(float(boss.max_hp) * 0.55)
	var c0: int = host.get_child_count()
	boss.apply_direct_damage(half_hit, false, Vector2.ZERO)
	_assert(boss.phase2, "HP bos <= 50%% memicu phase2 = true")
	_assert(boss._combat_fx != null and boss._combat_fx.visible and boss._combat_fx.is_processing(), "Aura Fase 2 menyala aktif di tubuh bos")
	var has_enrage_fx: bool = false
	for ch: Node in host.get_children():
		if ch is EnemyCombatFx and (ch as EnemyCombatFx).mode == EnemyCombatFx.FxMode.PHASE2_ENRAGE:
			has_enrage_fx = true
	_assert(has_enrage_fx and host.get_child_count() > c0, "Transisi Fase 2 memunculkan gelombang kejut EnemyCombatFx.PHASE2_ENRAGE")

	# Culling menonaktifkan proses _combat_fx
	boss._set_ai_culled(true)
	_assert(boss._combat_fx.process_mode == Node.PROCESS_MODE_DISABLED, "Culling menonaktifkan proses _combat_fx")
	boss._set_ai_culled(false)

	# Kematian mematikan aura Fase 2
	boss.apply_direct_damage(boss.hp + 50, false, Vector2.ZERO)
	_assert(not boss._combat_fx.visible and not boss._combat_fx.is_processing(), "Kematian bos otomatis menidurkan aura Fase 2")

	host.queue_free()
	await process_frame


func _test_trailing_hp_bar_and_loot_drop_cleanup() -> void:
	var host: Node2D = Node2D.new()
	root.add_child(host)

	var mimic: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	mimic.data = MIMIC_DATA
	mimic.position = Vector2(100, 100)
	host.add_child(mimic)

	_assert(mimic._hp_trail_fill != null and mimic._hp_trail_fill.get_parent() == mimic.hp_bar_bg, "HpBarTrail terpasang di dalam HpBarBg")
	_assert(mimic._hp_trail_fill.get_index() == 0, "HpBarTrail berada di belakang HpBarFill (index 0)")
	mimic.hp = maxi(1, int(mimic.max_hp / 2))
	mimic._update_hp_bar()
	_assert(mimic.hp_bar_bg.visible and mimic.hp_bar_fill.size.x < 22.0, "HpBarBg tampil & HpBarFill menyusut saat HP berkurang")

	# Uji spawner drop loot & auto-cleanup tanpa sisa node
	var drop_fx: EnemyCombatFx = EnemyCombatFx.spawn_enemy_loot_drop(
		host, Vector2(100, 92), Vector2(132, 100), 24, &"tusk"
	)
	_assert(drop_fx != null and drop_fx._coin_count >= 2 and drop_fx._drop_icon != null, "spawn_enemy_loot_drop memuat keping koin & ikon drop nyata")
	for _s: int in 10:
		if is_instance_valid(drop_fx) and not drop_fx.is_queued_for_deletion():
			drop_fx._process(0.10)
	await process_frame
	await process_frame
	_assert(not is_instance_valid(drop_fx), "EnemyCombatFx drop loot membersihkan diri otomatis (0 leak)")

	host.queue_free()
	await process_frame

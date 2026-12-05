extends SceneTree
## Suite tes otomatis mandiri untuk Siklus 4 (`PlayerFeedbackFx`, perbaikan bug hit-flash & i-frame blink,
## Dodge Roll Afterimage, Aura Status Arka, VFX Botol Cahaya/Naik Level/Gugur, DamageNumber anti-tumpuk, & AoE Elemental).

const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")
const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const MIMIC_DATA: EnemyData = preload("res://data/enemies/mimic.tres")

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
	await _test_hit_flash_and_iframe_blink()
	await _test_roll_afterimages_and_cleanup()
	await _test_player_status_aura_lazy_sleep()
	await _test_flask_heal_level_up_and_defeat_fx()
	await _test_damage_number_anti_overlap_and_styles()
	await _test_aoe_elemental_wiring()

	print_rich("[color=cyan]=== HASIL TES PLAYER COMBAT FEEL (SIKLUS 4): %d lulus, %d gagal ===[/color]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_hit_flash_and_iframe_blink() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var p: Player = PLAYER_SCENE.instantiate() as Player
	p.position = Vector2(100, 100)
	host.add_child(p)
	if gs != null:
		gs.clear_all_statuses()

	# Masuk PlayerHurtState: _hurt_flash_t > 0, dan TIDAK BOLEH tertimpa jadi Color.WHITE oleh _physics_process!
	p.pending_knockback = Vector2(-60.0, 0.0)
	var fx_before: int = host.get_child_count()
	p.state_machine.transition_to(&"Hurt")
	_assert(p._hurt_flash_t > 0.05, "PlayerHurtState menyetel _hurt_flash_t > 0 (%.3f)" % p._hurt_flash_t)
	_assert(host.get_child_count() > fx_before, "PlayerHurtState memunculkan PlayerFeedbackFx hurt burst")

	p._physics_process(0.016)
	_assert(p.sprite.modulate.r > 1.5, "REGRESI BUG: sprite.modulate.r tetap > 1.5 setelah _physics_process (%.2f)" % p.sprite.modulate.r)
	if p._rig != null:
		_assert(p._rig.modulate.r > 1.5, "REGRESI BUG: _rig.modulate.r ikut berkilat merah-putih (%.2f)" % p._rig.modulate.r)

	# Setelah flash habis sementara invuln_timer > 0 -> terjadi kedipan alpha (i-frame blink)
	p._hurt_flash_t = 0.0
	p.invuln_timer = 0.34 # 0.324 / 0.075 = 4.32 (genap -> alpha 0.48)
	p._physics_process(0.016)
	var alpha_dim: float = p.sprite.modulate.a
	p.invuln_timer = 0.26 # 0.244 / 0.075 = 3.25 (ganjil -> alpha 0.96)
	p._physics_process(0.016)
	var alpha_bright: float = p.sprite.modulate.a
	_assert(alpha_dim < 0.70 and alpha_bright > 0.85, "I-frame blink bergantian redup (%.2f) & terang (%.2f)" % [alpha_dim, alpha_bright])

	# Begitu invuln_timer habis -> alpha kembali tepat 1.0
	p.invuln_timer = 0.01
	p._physics_process(0.02)
	_assert(is_equal_approx(p.sprite.modulate.a, 1.0), "Alpha kembali 1.0 penuh saat invuln_timer berakhir (%.2f)" % p.sprite.modulate.a)

	host.queue_free()
	await process_frame


func _test_roll_afterimages_and_cleanup() -> void:
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var p: Player = PLAYER_SCENE.instantiate() as Player
	p.position = Vector2(100, 100)
	p.facing = Vector2.RIGHT
	host.add_child(p)

	p.state_machine.transition_to(&"Roll")
	var roll_st: PlayerRollState = p.state_machine.get_node_or_null(^"Roll") as PlayerRollState
	_assert(roll_st != null and p.state_machine.is_in(&"Roll"), "State aktif adalah PlayerRollState")
	# Majukan 0.24 dtk melewati 3 jadwal afterimage (0.03, 0.10, 0.18)
	for _i: int in 12:
		roll_st.physics_update(0.02)
	var after_cnt: int = 0
	for ch: Node in host.get_children():
		if ch is PlayerFeedbackFx and (ch as PlayerFeedbackFx).mode == PlayerFeedbackFx.FxMode.ROLL_AFTERIMAGE:
			after_cnt += 1
	_assert(after_cnt == 3, "PlayerRollState memunculkan tepat 3 afterimage guling (%d)" % after_cnt)
	p.state_machine.transition_to(&"Idle")

	# Pastikan semua FX (3 afterimage + debu mendarat) membersihkan diri otomatis setelah durasinya berakhir
	for _step: int in 12:
		for ch: Node in host.get_children():
			if ch is PlayerFeedbackFx and not ch.is_queued_for_deletion():
				(ch as PlayerFeedbackFx)._process(0.05)
	await process_frame
	await process_frame
	var left_fx: int = 0
	for ch: Node in host.get_children():
		if ch is PlayerFeedbackFx:
			left_fx += 1
	_assert(left_fx == 0, "Semua afterimage guling auto-cleanup tanpa sisa (%d)" % left_fx)

	host.queue_free()
	await process_frame


func _test_player_status_aura_lazy_sleep() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var p: Player = PLAYER_SCENE.instantiate() as Player
	host.add_child(p)
	gs.clear_all_statuses()
	p._physics_process(0.016)
	_assert(p._status_fx == null, "Aura status lazy: tidak dibuat saat pemain sehat (0 overhead)")

	gs.apply_status(&"burn", 4.0)
	gs.apply_status(&"poison", 4.0)
	gs.apply_status(&"freeze", 4.0)
	p._physics_process(0.016)
	_assert(p._status_fx != null and p._status_fx.visible and p._status_fx.is_processing(), "Aura status aktif & memproses saat terkena burn/poison/freeze")
	_assert(p._status_fx._has_burn and p._status_fx._has_poison and p._status_fx._has_freeze, "Ketiga flag status aura aktif serentak")

	gs.clear_all_statuses()
	p._physics_process(0.016)
	_assert(not p._status_fx.visible and not p._status_fx.is_processing(), "Aura status otomatis sleep (visible=false, process=false) saat status bersih")

	host.queue_free()
	await process_frame


func _test_flask_heal_level_up_and_defeat_fx() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var p: Player = PLAYER_SCENE.instantiate() as Player
	p.position = Vector2(140, 120)
	host.add_child(p)

	# 1. Botol Cahaya (try_heal)
	var prev_hp: int = gs.hp
	var prev_flask: int = gs.flask_charges
	gs.hp = maxi(1, gs.total_max_hp() - 30)
	gs.flask_charges = maxi(1, gs.flask_max)
	var ok_heal: bool = p.try_heal()
	_assert(ok_heal, "Player.try_heal() berhasil memulihkan HP")
	var has_heal_fx: bool = false
	for ch: Node in host.get_children():
		if ch is PlayerFeedbackFx and (ch as PlayerFeedbackFx).mode == PlayerFeedbackFx.FxMode.FLASK_HEAL:
			has_heal_fx = true
	_assert(has_heal_fx, "try_heal() memunculkan PlayerFeedbackFx.FLASK_HEAL")

	# 2. Naik Level (level_up via player_stats_changed)
	var prev_lvl: int = gs.level
	p._last_seen_level = prev_lvl
	gs.level = prev_lvl + 1
	EventsBus.ref.player_stats_changed.emit()
	var has_lvl_fx: bool = false
	for ch: Node in host.get_children():
		if ch is PlayerFeedbackFx and (ch as PlayerFeedbackFx).mode == PlayerFeedbackFx.FxMode.LEVEL_UP:
			has_lvl_fx = true
	_assert(has_lvl_fx and p._last_seen_level == prev_lvl + 1, "Kenaikan gs.level memunculkan PlayerFeedbackFx.LEVEL_UP")
	gs.level = prev_lvl
	p._last_seen_level = prev_lvl

	# 3. Gugur (PlayerDeadState -> DEFEAT_SOUL)
	p.state_machine.transition_to(&"Dead")
	var has_dead_fx: bool = false
	for ch: Node in host.get_children():
		if ch is PlayerFeedbackFx and (ch as PlayerFeedbackFx).mode == PlayerFeedbackFx.FxMode.DEFEAT_SOUL:
			has_dead_fx = true
	_assert(has_dead_fx, "PlayerDeadState memunculkan PlayerFeedbackFx.DEFEAT_SOUL")

	gs.hp = prev_hp
	gs.flask_charges = prev_flask
	host.queue_free()
	await process_frame


func _test_damage_number_anti_overlap_and_styles() -> void:
	var host: Node2D = Node2D.new()
	root.add_child(host)
	DamageNumber.clear_recent_slots()

	var d1: DamageNumber = DamageNumber.spawn_styled(host, Vector2(200, 100), "14", &"normal")
	var d2: DamageNumber = DamageNumber.spawn_styled(host, Vector2(200, 100), "29!", &"crit")
	var d3: DamageNumber = DamageNumber.spawn_styled(host, Vector2(200, 100), "+3 MP", &"mp")
	var d4: DamageNumber = DamageNumber.spawn_styled(host, Vector2(200, 100), "+45 HP", &"heal")
	var d5: DamageNumber = DamageNumber.spawn_styled(host, Vector2(200, 100), "-12", &"player_hit")
	var d6: DamageNumber = DamageNumber.spawn_styled(host, Vector2(200, 100), "LV.2!", &"level_up")

	_assert(d1 != null and d2 != null and d3 != null and d4 != null and d5 != null and d6 != null, "Seluruh 6 gaya DamageNumber.spawn_styled berhasil dibuat")
	_assert(not is_equal_approx(d1.position.x, d2.position.x), "Anti-overlap memberi offset X berbeda untuk angka beruntun (%.1f vs %.1f)" % [d1.position.x, d2.position.x])
	_assert(d2.scale.x > 1.25, "Gaya crit memulai dengan pop-bounce skala > 1.25 (%.2f)" % d2.scale.x)
	_assert(d6.scale.x > 1.35, "Gaya level_up memulai dengan pop-bounce skala besar (%.2f)" % d6.scale.x)

	# Kompatibilitas mundur DamageNumber.spawn()
	var c_before: int = host.get_child_count()
	DamageNumber.spawn(host, Vector2(250, 100), "18", Color.WHITE)
	_assert(host.get_child_count() == c_before + 1, "DamageNumber.spawn() klasik tetap kompatibel penuh")

	host.queue_free()
	await process_frame


func _test_aoe_elemental_wiring() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var p: Player = PLAYER_SCENE.instantiate() as Player
	p.position = Vector2(200, 200)
	host.add_child(p)
	var en: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	en.data = MIMIC_DATA
	en.position = Vector2(224, 200)
	host.add_child(en)

	var prev_mp: int = gs.mp
	var prev_skill: StringName = gs.active_skill_id
	for sk: StringName in [&"nova", &"venom", &"holy"]:
		gs.mp = gs.max_mp
		gs.active_skill_id = sk
		p.fireball_cooldown = 0.0
		en.hp = 999
		var ok: bool = p.try_cast_skill()
		_assert(ok and en.hp < 999, "AoE sihir '%s' tetap memberi damage ke musuh dengan kabel elemental aktif" % String(sk))

	gs.mp = prev_mp
	gs.active_skill_id = prev_skill
	host.queue_free()
	await process_frame

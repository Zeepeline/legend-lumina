extends SceneTree
## Tes regresi & verifikasi Next Task #6:
## 1) StoryManager: recovery anti-softlock Prolog (PrologBandit) & Bab 1B (Ch1BSlaver / aftermath),
##    _cleanup_stage_nodes (_prolog_nodes & _spring_node), anti-overlap modal nama/pilihan, & touch restore
## 2) FeatureTooltip: _process mati saat idle, token _action_seq anti-race, & guard luar tree
## 3) StateMachine: anti-zombie transition queue saat masuk Dead, has_state(), & current_state_name()
## 4) EnemyAttackState & EnemyIdleState: recovery anim ranged, guard hp>0, boss special cleanup di exit(), & freeze pada wander
## 5) BedInteractable, PlayerIdleState, & PlayerDeadState: null-safety & guard dialog/pause

const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")
const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const ARCHER_DATA: EnemyData = preload("res://data/enemies/bandit_archer.tres")
const MIMIC_DATA: EnemyData = preload("res://data/enemies/mimic.tres")
const GOLEM_BOSS_DATA: EnemyData = preload("res://data/enemies/golemk.tres")
const DIALOGUE_SCENE: PackedScene = preload("res://systems/dialogue/dialogue_box.tscn")
const PAUSE_SCENE: PackedScene = preload("res://ui/pause_menu.tscn")

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	_test_story_manager_anti_softlock_and_modals()
	_test_feature_tooltip_idle_and_seq_guard()
	_test_state_machine_anti_zombie_dead()
	_test_enemy_attack_and_idle_states()
	_test_bed_and_player_states_safety()

	print_rich("[b]=== test_story_fsm_and_enemy_states: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _make_action_event(action_name: StringName) -> InputEventAction:
	var ev: InputEventAction = InputEventAction.new()
	ev.action = action_name
	ev.pressed = true
	ev.strength = 1.0
	return ev


func _test_story_manager_anti_softlock_and_modals() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SceneService = SceneService.ref
	_check(gs != null and sv != null, "Autoload GameStateStore & SceneService tersedia")
	if gs == null or sv == null:
		return
	gs.reset()
	paused = false

	var stage: Node2D = Node2D.new()
	stage.name = "TestStoryStage"
	var pl: Player = PLAYER_SCENE.instantiate() as Player
	stage.add_child(pl)

	var ui_layer: CanvasLayer = CanvasLayer.new()
	ui_layer.name = "TestStoryUILayer"
	var pause_m: PauseMenu = PAUSE_SCENE.instantiate() as PauseMenu
	pause_m.name = "PauseMenu"
	var sm: StoryManager = StoryManager.new()
	sm.name = "StoryManager"
	sm.headless_fast_mode = true
	ui_layer.add_child(pause_m)
	ui_layer.add_child(sm)

	root.add_child(stage)
	root.add_child(ui_layer)

	var prev_player: Node2D = sv._current_player
	sv._current_player = pl

	# 1) Recovery Prolog step 2 -> respawn PrologBandit jika hilang, tanpa duplikasi
	gs.story_stage = 2
	gs.flags["prolog_step"] = 2
	sm._respawn_prolog_bandit_if_missing()
	var bandit_cnt: int = 0
	for ch: Node in stage.get_children():
		if String(ch.name).begins_with("PrologBandit"):
			bandit_cnt += 1
	_check(bandit_cnt == 1, "Recovery Prolog step 2 men-spawn 1 PrologBandit")
	sm._respawn_prolog_bandit_if_missing()
	bandit_cnt = 0
	for ch2: Node in stage.get_children():
		if String(ch2.name).begins_with("PrologBandit"):
			bandit_cnt += 1
	_check(bandit_cnt == 1, "Recovery Prolog step 2 idempoten (tidak menggandakan PrologBandit)")

	# 2) _cleanup_stage_nodes membersihkan _prolog_nodes & _spring_node
	var dummy_spring: Area2D = Area2D.new()
	stage.add_child(dummy_spring)
	sm._spring_node = dummy_spring
	sm._cleanup_stage_nodes()
	_check(sm._prolog_nodes.is_empty(), "_cleanup_stage_nodes membersihkan _prolog_nodes")
	_check(sm._spring_node == null and dummy_spring.is_queued_for_deletion(), "_cleanup_stage_nodes membersihkan _spring_node")

	# 3) Recovery Bab 1B (stage 7, ch1b_slavers_left=2) -> respawn 2 Ch1BSlaver_*
	gs.story_stage = 7
	gs.flags["ch1b_slavers_left"] = 2
	sm._respawn_ch1b_slavers_if_missing()
	var slaver_cnt: int = 0
	for ch3: Node in stage.get_children():
		if is_instance_valid(ch3) and not ch3.is_queued_for_deletion() and String(ch3.name).begins_with("Ch1BSlaver"):
			slaver_cnt += 1
	_check(slaver_cnt == 2, "Recovery Bab 1B men-spawn 2 Ch1BSlaver saat tersisa 2 (got %d)" % slaver_cnt)
	sm._respawn_ch1b_slavers_if_missing()
	slaver_cnt = 0
	for ch4: Node in stage.get_children():
		if is_instance_valid(ch4) and not ch4.is_queued_for_deletion() and String(ch4.name).begins_with("Ch1BSlaver"):
			slaver_cnt += 1
	_check(slaver_cnt == 2, "Recovery Bab 1B idempoten (tetap 2 Ch1BSlaver)")

	# 4) Jika ch1b_slavers_left == 0 di stage 7, langsung picu _play_ch1b_aftermath -> stage 8
	sm._cleanup_stage_nodes()
	gs.flags["ch1b_slavers_left"] = 0
	sm._play_ch1b_aftermath()
	_check(gs.story_stage == 8, "Bab 1B aftermath menaikkan story_stage dari 7 ke 8 (got %d)" % gs.story_stage)

	# 5) Anti-overlap modal StoryManager vs PauseMenu
	_check(not sm.is_modal_open(), "is_modal_open() false saat modal tertutup")
	sm._name_modal.visible = true
	_check(sm.is_modal_open(), "is_modal_open() true saat _name_modal terbuka")
	root.push_input(_make_action_event(&"pause"))
	_check(not pause_m.visible, "Esc saat modal nama StoryManager aktif tidak membuka PauseMenu")
	sm._name_modal.visible = false

	sm._choice_modal.visible = true
	_check(sm.is_modal_open(), "is_modal_open() true saat _choice_modal terbuka")
	root.push_input(_make_action_event(&"pause"))
	_check(not pause_m.visible, "Esc saat modal pilihan StoryManager aktif tidak membuka PauseMenu")
	sm._choice_modal.visible = false

	sv._current_player = prev_player
	root.remove_child(ui_layer)
	ui_layer.free()
	root.remove_child(stage)
	stage.free()
	paused = false
	gs.reset()


func _test_feature_tooltip_idle_and_seq_guard() -> void:
	# 1) Guard luar tree tidak crash
	var detached: FeatureTooltip = FeatureTooltip.new()
	detached._update_highlights(["StatsPanel"])
	_check(true, "FeatureTooltip._update_highlights() aman dipanggil di luar tree")
	detached.free()

	# 2) _process mati saat idle / tanpa highlight, aktif saat show_action berhighlight, mati lagi saat complete_action
	var fake_hud: Control = Control.new()
	fake_hud.name = "HUD"
	fake_hud.visible = true
	var tgt: Control = Control.new()
	tgt.name = "StatsPanel"
	tgt.visible = true
	tgt.size = Vector2(40.0, 16.0)
	fake_hud.add_child(tgt)
	root.add_child(fake_hud)

	var tt: FeatureTooltip = FeatureTooltip.new()
	root.add_child(tt)
	_check(not tt.is_processing(), "FeatureTooltip menonaktifkan _process() saat idle")

	tt.show_action("Langkah 1", "Uji 1", [])
	var seq1: int = tt._action_seq
	_check(tt.visible and not tt.is_processing(), "show_action tanpa highlight tampil tanpa mengaktifkan _process()")

	tt.show_action("Langkah 2", "Uji 2", ["StatsPanel"])
	_check(tt._action_seq == seq1 + 1, "show_action baru menaikkan token _action_seq")
	_check(tt.is_processing() and tt.visible, "show_action dengan target highlight mengaktifkan _process() dan visible")

	tt.complete_action("OK")
	_check(not tt.visible and not tt.is_processing(), "complete_action di headless menyembunyikan tooltip & mematikan _process()")

	root.remove_child(tt)
	tt.free()
	root.remove_child(fake_hud)
	fake_hud.free()


class _ZombieTriggerState extends State:
	var target_on_enter: StringName = &""
	func enter(_msg: Dictionary) -> void:
		if target_on_enter != &"" and machine != null:
			machine.transition_to(target_on_enter)


func _test_state_machine_anti_zombie_dead() -> void:
	var host: Node = Node.new()
	var sm: StateMachine = StateMachine.new()
	var st_idle: State = State.new()
	st_idle.name = "Idle"
	var st_hurt: State = State.new()
	st_hurt.name = "Hurt"
	var st_dead: _ZombieTriggerState = _ZombieTriggerState.new()
	st_dead.name = "Dead"
	st_dead.target_on_enter = &"Hurt"

	sm.initial_state = st_idle
	sm.actor = host
	sm.add_child(st_idle)
	sm.add_child(st_hurt)
	sm.add_child(st_dead)
	host.add_child(sm)
	root.add_child(host)

	_check(sm.has_state(&"Idle") and sm.has_state(&"Dead") and not sm.has_state(&"Unknown"), "StateMachine.has_state() akurat")
	_check(sm.current_state_name() == &"Idle", "StateMachine mulai di Idle")

	# Simulasi antrean basi sebelum masuk Dead + upaya keluar saat Dead.enter()
	sm._queued.append([&"Idle", {}])
	sm.transition_to(&"Dead")
	_check(sm.current_state_name() == &"Dead", "Transisi ke Dead tidak ditimpa antrean basi maupun escape dari enter() (got %s)" % String(sm.current_state_name()))
	_check(sm._queued.is_empty(), "Antrean transisi dibersihkan setelah masuk Dead")

	root.remove_child(host)
	host.free()


func _test_enemy_attack_and_idle_states() -> void:
	var stage: Node2D = Node2D.new()
	root.add_child(stage)

	# 1) Musuh ranged: guard hp<=0 sebelum menembak & kembali ke anim idle saat fase recovery
	var archer: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	archer.data = ARCHER_DATA.duplicate() as EnemyData
	stage.add_child(archer)
	var atk_st: EnemyAttackState = archer.get_node_or_null("StateMachine/Attack") as EnemyAttackState
	_check(atk_st != null, "EnemyAttackState ditemukan pada musuh ranged")
	if atk_st != null:
		archer.hp = 0
		atk_st.enter({})
		atk_st.physics_update(0.10)
		_check(not atk_st._projectile_fired, "Musuh ranged dengan hp <= 0 tidak menembakkan proyektil")

		archer.hp = archer.data.max_hp
		atk_st.enter({})
		_check(not atk_st._in_recovery and atk_st._hit_disabled, "Ranged attack mulai di fase serang (_in_recovery=false)")
		atk_st.physics_update(0.10)
		_check(atk_st._projectile_fired, "Musuh ranged hidup menembakkan proyektil saat >= 0.08 dtk")
		atk_st.physics_update(atk_st._atk_sec + 0.05)
		_check(atk_st._in_recovery, "Musuh ranged memasuki fase recovery (_in_recovery=true)")
		var anim_is_idle: bool = false
		if archer._pixel_rig != null:
			anim_is_idle = archer._pixel_rig.current_action == "idle"
		elif archer.sprite != null:
			anim_is_idle = archer.sprite.animation == &"idle"
		_check(anim_is_idle, "Animasi musuh ranged kembali ke idle saat recovery")

	# 2) Bos melee diinterupsi di tengah serangan -> exit() aman mematikan boss special & velocity
	var boss: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	boss.data = GOLEM_BOSS_DATA.duplicate() as EnemyData
	stage.add_child(boss)
	var boss_atk: EnemyAttackState = boss.get_node_or_null("StateMachine/Attack") as EnemyAttackState
	if boss_atk != null:
		boss_atk.enter({})
		boss_atk.exit()
		_check(boss.velocity == Vector2.ZERO, "EnemyAttackState.exit() mereset velocity & membersihkan boss special aman")

	# 3) EnemyIdleState: wander mengikuti effective_speed() (melambat saat freeze) & berhenti saat dir ZERO
	var mob: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
	mob.data = MIMIC_DATA.duplicate() as EnemyData
	stage.add_child(mob)
	var idle_st: EnemyIdleState = mob.get_node_or_null("StateMachine/Idle") as EnemyIdleState
	_check(idle_st != null, "EnemyIdleState ditemukan pada mimic")
	if idle_st != null:
		idle_st.enter({})
		idle_st._timer = 10.0
		idle_st._wander_dir = Vector2.RIGHT
		idle_st.physics_update(0.016)
		var normal_vx: float = mob.velocity.x
		_check(normal_vx > 1.0, "Wander normal memiliki kecepatan positif (%.2f)" % normal_vx)

		mob.apply_status(&"freeze", 4.0)
		idle_st._timer = 10.0
		idle_st._wander_dir = Vector2.RIGHT
		idle_st.physics_update(0.016)
		var frozen_vx: float = mob.velocity.x
		_check(frozen_vx < normal_vx * 0.85, "Wander melambat saat status freeze aktif (%.2f < %.2f)" % [frozen_vx, normal_vx])

		idle_st._wander_dir = Vector2.ZERO
		idle_st.physics_update(0.016)
		_check(mob.velocity == Vector2.ZERO, "EnemyIdleState menjaga velocity=ZERO saat _wander_dir ZERO")

	root.remove_child(stage)
	stage.free()


func _test_bed_and_player_states_safety() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var bus: EventsBus = EventsBus.ref
	var sv: SaveService = SaveService.ref
	if gs == null or bus == null:
		return
	gs.reset()
	paused = false
	var prev_suppress: bool = sv.auto_save_suppressed if sv != null else false
	if sv != null:
		sv.auto_save_suppressed = true

	var stage: Node2D = Node2D.new()
	var dlg: DialogueBox = DIALOGUE_SCENE.instantiate() as DialogueBox
	var bed: BedInteractable = BedInteractable.new()
	var pl: Player = PLAYER_SCENE.instantiate() as Player
	stage.add_child(dlg)
	stage.add_child(bed)
	stage.add_child(pl)
	root.add_child(stage)

	# 1) BedInteractable diblokir saat DialogueBox terbuka & saat paused
	gs.world_hour = 22.0
	var dd: DialogueData = DialogueData.new()
	dd.id = &"test_bed_dlg"
	dd.speaker_key = "npc_elder"
	dd.line_keys = PackedStringArray(["ui_close"])
	bus.dialogue_requested.emit(dd)
	bed._on_interacted(pl)
	_check(is_equal_approx(gs.world_hour, 22.0), "BedInteractable diblokir saat DialogueBox terbuka")
	dlg._advance()
	dlg._advance()

	paused = true
	bed._on_interacted(pl)
	_check(is_equal_approx(gs.world_hour, 22.0), "BedInteractable diblokir saat game paused")
	paused = false

	# 2) BedInteractable aman saat GameStateStore.ref == null
	var saved_gs: GameStateStore = GameStateStore.ref
	GameStateStore.ref = null
	bed._on_interacted(pl)
	GameStateStore.ref = saved_gs
	_check(true, "BedInteractable aman saat GameStateStore.ref == null")

	# 3) BedInteractable bekerja normal saat tidak ada penghalang
	bed._on_interacted(pl)
	_check(is_equal_approx(gs.world_hour, 7.0), "BedInteractable memajukan waktu ke pagi (07:00) saat bebas")

	# 4) PlayerIdleState & PlayerDeadState aman saat autoload null
	var p_idle: PlayerIdleState = pl.get_node_or_null("StateMachine/Idle") as PlayerIdleState
	var p_dead: PlayerDeadState = pl.get_node_or_null("StateMachine/Dead") as PlayerDeadState
	if p_idle != null:
		GameStateStore.ref = null
		p_idle.physics_update(0.016)
		GameStateStore.ref = saved_gs
		_check(true, "PlayerIdleState aman saat GameStateStore.ref == null")
	if p_dead != null:
		var saved_bus: EventsBus = EventsBus.ref
		EventsBus.ref = null
		p_dead.enter({})
		p_dead.physics_update(1.5)
		EventsBus.ref = saved_bus
		_check(p_dead._emitted, "PlayerDeadState aman saat EventsBus.ref == null")

	if sv != null:
		sv.auto_save_suppressed = prev_suppress
	root.remove_child(stage)
	stage.free()
	gs.reset()

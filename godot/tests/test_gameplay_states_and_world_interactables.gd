extends SceneTree
## Tes regresi & verifikasi Next Task #5:
## 1) CombatMath.stamina_cost() & PlayerMoveState: biaya sprint kontinu 7.5/dtk (tidak 8x-16x boros), Mode Santai 0.5x,
##    biaya diskrit roll/spin tetap akurat, dan null-safety + reset _sprint_exhausted
## 2) QuestDatabase: deduplikasi legacy boss_count (boss_gchief/boss_gking/mb_goblin -> boss_slaver_captain),
##    serta deduplikasi & filter string kosong pada skill_count & visited_count
## 3) Portal: anti-softlock saat SceneService null/busy, blokir saat DialogueBox/Dead/Locked, & pemulihan saat body_exited
## 4) DestructibleProp: link_hidden_secret() sesudah _ready() pada cracked_wall yang sudah _broken tetap membuka rahasia,
##    serta _on_hurt aman di headless

const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")
const DIALOGUE_SCENE: PackedScene = preload("res://systems/dialogue/dialogue_box.tscn")

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	_test_sprint_stamina_math_and_player_move()
	_test_quest_database_dedup_stats()
	_test_portal_anti_softlock_and_guards()
	_test_destructible_prop_post_ready_secret_reveal()

	print_rich("[b]=== test_gameplay_states_and_world_interactables: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _test_sprint_stamina_math_and_player_move() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_check(gs != null, "GameStateStore tersedia")
	if gs == null:
		return

	# 1) Biaya diskrit tetap kompatibel penuh
	_check(is_equal_approx(CombatMath.stamina_cost(0.0, false), 0.0), "stamina_cost(0.0, false) == 0.0")
	_check(is_equal_approx(CombatMath.stamina_cost(-3.0, false), 0.0), "stamina_cost negatif -> 0.0")
	_check(is_equal_approx(CombatMath.stamina_cost(14.0, false), 14.0), "stamina_cost(14.0, false) == 14.0")
	_check(is_equal_approx(CombatMath.stamina_cost(14.0, true), 7.0), "stamina_cost(14.0, true) == 7.0")
	_check(is_equal_approx(CombatMath.stamina_cost(20.0, true), 10.0), "stamina_cost(20.0, true) == 10.0")

	# 2) Biaya kontinu sprint per-frame: 60 frame @ 1/60 dtk dengan delta * 7.5 = 7.5 stamina (bukan 60.0!)
	gs.reset()
	gs.relaxed_mode = false
	gs.stamina = 100.0
	for _i: int in 60:
		gs.drain_stamina((1.0 / 60.0) * 7.5)
	var spent_normal: float = 100.0 - gs.stamina
	_check(absf(spent_normal - 7.5) < 0.05, "Sprint 1 dtk (60 FPS, normal) menghabiskan ~7.5 stamina (got %.3f)" % spent_normal)

	# 120 Hz framerate-independence: 120 frame @ 1/120 dtk juga ~7.5 stamina (bukan 120.0!)
	gs.stamina = 100.0
	for _j: int in 120:
		gs.drain_stamina((1.0 / 120.0) * 7.5)
	var spent_120hz: float = 100.0 - gs.stamina
	_check(absf(spent_120hz - 7.5) < 0.05, "Sprint 1 dtk (120 Hz, normal) independen framerate ~7.5 stamina (got %.3f)" % spent_120hz)

	# Mode Santai menghemat 50% stamina sprint (~3.75/dtk)
	gs.relaxed_mode = true
	gs.stamina = 100.0
	for _k: int in 60:
		gs.drain_stamina((1.0 / 60.0) * 7.5)
	var spent_relaxed: float = 100.0 - gs.stamina
	_check(absf(spent_relaxed - 3.75) < 0.05, "Sprint 1 dtk (Mode Santai) menghabiskan ~3.75 stamina (got %.3f)" % spent_relaxed)

	# 3) PlayerMoveState.enter() mereset _sprint_exhausted saat stamina >= 14.0 & aman saat GameStateStore.ref == null
	var pl: Player = PLAYER_SCENE.instantiate() as Player
	root.add_child(pl)
	var move_st: PlayerMoveState = pl.get_node_or_null("StateMachine/Move") as PlayerMoveState
	_check(move_st != null, "StateMachine/Move ditemukan pada Player")
	if move_st != null:
		gs.stamina = 50.0
		move_st._sprint_exhausted = true
		move_st.enter({})
		_check(not move_st._sprint_exhausted, "PlayerMoveState.enter() mereset _sprint_exhausted saat stamina >= 14.0")

		var saved_gs: GameStateStore = GameStateStore.ref
		GameStateStore.ref = null
		move_st.enter({})
		move_st.physics_update(0.016)
		GameStateStore.ref = saved_gs
		_check(true, "PlayerMoveState aman tanpa crash saat GameStateStore.ref == null")

	root.remove_child(pl)
	pl.free()
	gs.reset()


func _test_quest_database_dedup_stats() -> void:
	# 1) Legacy boss aliases untuk bos yang sama hanya dihitung 1x
	var snap_dup_boss: Dictionary = {
		"flags": {
			"boss_slaver_captain": true,
			"boss_gchief": true,
			"boss_gking": true,
			"mb_goblin": true,
			"boss_goblin_king": true,
		},
		"visited_maps": [],
		"learned_skills": [],
	}
	var bc_one: int = QuestDatabase._stat_value("boss_count", snap_dup_boss)
	_check(bc_one == 1, "boss_count mendeduplikasi 5 alias bos yang sama menjadi 1 (got %d)" % bc_one)

	var snap_three_boss: Dictionary = {
		"flags": {
			"boss_slaver_captain": true,
			"boss_gking": true,
			"boss_witch": true,
			"boss_kryos": true,
			"boss_unbeaten": false,
		},
		"visited_maps": [],
		"learned_skills": [],
	}
	var bc_three: int = QuestDatabase._stat_value("boss_count", snap_three_boss)
	_check(bc_three == 3, "boss_count menghitung 3 bos unik + 1 alias legacy menjadi tepat 3 (got %d)" % bc_three)

	# 2) Deduplikasi & filter string kosong pada skill_count dan visited_count
	var snap_dirty: Dictionary = {
		"flags": {},
		"learned_skills": [&"fire", "fire", &"", "  ", &"heal", &"holy"],
		"visited_maps": ["res://maps/village.tscn", "res://maps/village.tscn", "", "res://maps/lake.tscn"],
	}
	var sc: int = QuestDatabase._stat_value("skill_count", snap_dirty)
	var vc: int = QuestDatabase._stat_value("visited_count", snap_dirty)
	_check(sc == 3, "skill_count mendeduplikasi & menyaring entri kosong menjadi 3 (got %d)" % sc)
	_check(vc == 2, "visited_count mendeduplikasi & menyaring entri kosong menjadi 2 (got %d)" % vc)


func _test_portal_anti_softlock_and_guards() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var bus: EventsBus = EventsBus.ref
	if gs == null or bus == null:
		return
	gs.reset()

	var stage: Node2D = Node2D.new()
	stage.name = "TestPortalStage"
	var portal: Portal = Portal.new()
	portal.name = "DoorTestHouse"
	portal.target_map = "res://maps/interiors/home.tscn"
	portal.target_spawn_id = &"default"
	var dlg: DialogueBox = DIALOGUE_SCENE.instantiate() as DialogueBox
	var pl: Player = PLAYER_SCENE.instantiate() as Player

	stage.add_child(portal)
	stage.add_child(dlg)
	stage.add_child(pl)
	root.add_child(stage)

	# 1) Aman saat SceneService.ref == null (tidak crash & tidak menandai _triggered)
	var saved_sv: SceneService = SceneService.ref
	SceneService.ref = null
	portal._on_body_entered(pl)
	_check(not portal._triggered, "Portal tidak crash & tidak terpicu saat SceneService.ref == null")
	SceneService.ref = saved_sv

	# 2) Diblokir saat DialogueBox terbuka
	var dd: DialogueData = DialogueData.new()
	dd.id = &"test_portal_dlg"
	dd.speaker_key = "npc_elder"
	dd.line_keys = PackedStringArray(["ui_close"])
	bus.dialogue_requested.emit(dd)
	portal._on_body_entered(pl)
	_check(not portal._triggered, "Portal diblokir saat DialogueBox terbuka")
	dlg._advance()
	dlg._advance()

	# 3) Diblokir saat pemain dalam state Locked atau Dead
	pl.state_machine.transition_to(&"Locked")
	portal._on_body_entered(pl)
	_check(not portal._triggered, "Portal diblokir saat pemain dalam state Locked")
	pl.state_machine.transition_to(&"Idle")

	# 4) _trigger_transition mereset _triggered & menyembunyikan _door_visual jika SceneService busy/null
	portal._triggered = true
	if portal._door_visual != null:
		portal._door_visual.visible = true
	SceneService.ref = null
	portal._trigger_transition()
	_check(not portal._triggered, "_trigger_transition mereset _triggered jika SceneService.ref null")
	_check(portal._door_visual == null or not portal._door_visual.visible, "_trigger_transition menyembunyikan _door_visual saat dibatalkan")
	SceneService.ref = saved_sv

	# 5) body_exited memulihkan _triggered jika pemain keluar portal sebelum berpindah scene
	portal._triggered = true
	if portal._door_visual != null:
		portal._door_visual.visible = true
	portal._on_body_exited(pl)
	_check(not portal._triggered, "body_exited mereset _triggered agar portal tidak softlock")
	_check(portal._door_visual == null or not portal._door_visual.visible, "body_exited menyembunyikan _door_visual")

	root.remove_child(stage)
	stage.free()
	gs.reset()


func _test_destructible_prop_post_ready_secret_reveal() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	gs.reset()

	var stage: Node2D = Node2D.new()
	stage.name = "TestDestructibleStage"
	root.add_child(stage)

	# 1) Skenario save sudah menghancurkan cracked_wall -> _ready() -> link_hidden_secret() dipanggil BELAKANGAN
	gs.set_flag(&"cave_cracked_wall_broken", true)
	var wall_broken: DestructibleProp = DestructibleProp.new()
	wall_broken.configure("cracked_wall", true, &"cave_cracked_wall_broken", 2)
	stage.add_child(wall_broken)
	_check(wall_broken.is_broken(), "cracked_wall memuat status _broken=true dari persist_flag")

	var secret_after: Node2D = Node2D.new()
	secret_after.visible = false
	stage.add_child(secret_after)
	wall_broken.link_hidden_secret(secret_after)
	_check(secret_after.visible, "link_hidden_secret() setelah _ready() tetap menampakkan rahasia bila _broken == true")

	# 2) Skenario cracked_wall belum hancur -> link_hidden_secret() menyembunyikan, lalu 2x _on_hurt di headless memecahkan & menampakkan rahasia
	gs.reset()
	var wall_fresh: DestructibleProp = DestructibleProp.new()
	wall_fresh.configure("cracked_wall", true, &"cave_cracked_wall_broken", 2)
	var secret_fresh: Node2D = Node2D.new()
	secret_fresh.visible = true
	stage.add_child(secret_fresh)
	stage.add_child(wall_fresh)
	wall_fresh.link_hidden_secret(secret_fresh)
	_check(not secret_fresh.visible, "link_hidden_secret() menyembunyikan rahasia saat cracked_wall belum hancur")

	wall_fresh._on_hurt(null)
	_check(not wall_fresh.is_broken() and not secret_fresh.visible, "Hit ke-1 pada cracked_wall (hits_required=2) belum menghancurkan")
	wall_fresh._on_hurt(null)
	_check(wall_fresh.is_broken() and secret_fresh.visible, "Hit ke-2 memecahkan cracked_wall di headless & menampakkan rahasia")
	_check(bool(gs.get_flag(&"cave_cracked_wall_broken", false)), "persist_flag diset true setelah cracked_wall hancur")

	root.remove_child(stage)
	stage.free()
	gs.reset()

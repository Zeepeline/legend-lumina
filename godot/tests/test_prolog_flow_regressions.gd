extends SceneTree
## Tes regresi alur Prolog di scene game asli (headless). Ditemukan lewat playtest 2026-12-05:
## 1) Musuh biasa di sekitar pemain dibekukan & disembunyikan selama tutorial Prolog (zona aman).
## 2) Bandit tutorial beku total (termasuk StateMachine) selama dialog penyergapan — tidak memukul.
## 3) Menyeberang batas wilayah secara seamless (sungai <-> hutan) tidak menghapus PrologBandit.
## 4) Mati saat Prolog -> respawn di tepi sungai (bukan desa), stage tidak naik, bandit muncul lagi & terlihat.
## 5) Setelah prolog_step >= 3 semua musuh yang disembunyikan dipulihkan.
## 6) Setelah cuci muka, prompt "Cuci Muka [E]" hilang (tidak menempel di bawah modal nama).
## 7) Save yang terputus di cutscene pembuka (stage 0 + prolog_started) melanjutkan Prolog saat dimuat.

var ok: int = 0
var bad: int = 0


func check(cond: bool, msg: String) -> void:
	if cond:
		ok += 1
		print("  OK   ", msg)
	else:
		bad += 1
		print("  FAIL ", msg)


func _initialize() -> void:
	root.add_child((load("res://main.tscn") as PackedScene).instantiate())
	create_timer(240.0, true, false, true).timeout.connect(func() -> void:
		print("WATCHDOG")
		quit(1))
	_go.call_deferred()


func frames(n: int) -> void:
	for i: int in n:
		await process_frame


func secs(t: float) -> void:
	var end: int = Time.get_ticks_msec() + int(t * 1000.0)
	while Time.get_ticks_msec() < end:
		await process_frame


func press(action: StringName) -> void:
	var e: InputEventAction = InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)
	await frames(2)
	var e2: InputEventAction = InputEventAction.new()
	e2.action = action
	Input.parse_input_event(e2)
	await frames(2)


func dialog_open() -> bool:
	var d: Node = root.find_child("DialogueBox", true, false)
	return d != null and bool(d.call("is_open"))


func close_dialogs(_max_pages: int = 12) -> void:
	# Press through dialogues until none has been open for 1.5 s and the StoryManager is idle.
	var quiet: float = 0.0
	var end: int = Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < end:
		if dialog_open():
			quiet = 0.0
			await secs(0.15)
			await press(&"interact")
			continue
		if not bool(StoryManager.ref.get("_busy")):
			quiet += 0.1
			if quiet >= 1.5:
				return
		await secs(0.1)


func find_bandit() -> Node:
	for en: Node in get_nodes_in_group(&"enemies"):
		if en.has_meta(&"prolog_bandit") and is_instance_valid(en) and not en.is_queued_for_deletion():
			return en
	return null


func hidden_enemies_near(pl: Node2D, r: float) -> Array:
	var hid: int = 0
	var vis: int = 0
	for en: Node in get_nodes_in_group(&"enemies"):
		if en is Node2D and not en.has_meta(&"prolog_bandit") and (en as Node2D).global_position.distance_to(pl.global_position) <= r:
			if (en as CanvasItem).visible and en.process_mode != Node.PROCESS_MODE_DISABLED:
				vis += 1
			else:
				hid += 1
	return [hid, vis]


func _go() -> void:
	# The real game scene auto-saves on every map change: never write into the player's slots.
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	await secs(4.0)
	var sm: StoryManager = StoryManager.ref
	var gs: GameStateStore = GameStateStore.ref
	print("== 1. start prolog: ordinary enemies near the start are suppressed")
	sm.start_prolog()
	await secs(3.0)
	var pl: Node2D = SceneService.ref.get_current_player()
	var hv: Array = hidden_enemies_near(pl, 440.0)
	print("  enemies near start: hidden=%d visible=%d" % [hv[0], hv[1]])
	check(int(hv[1]) == 0, "no active ordinary enemy within 440px during intro cutscene")
	await close_dialogs()
	await secs(1.0)
	check(gs.story_stage == 1, "stage 1 after intro (got %d)" % gs.story_stage)

	print("== 1b. wash face: the spring prompt disappears")
	var spring0: Area2D = sm.get("_spring_node") as Area2D
	if spring0 != null:
		pl.global_position = spring0.global_position + Vector2(0.0, 6.0)
	await secs(0.5)
	check(bool(pl.get("_last_prompt_visible")), "precondition: wash prompt visible next to the spring")
	sm.call("_on_spring_interacted", null)
	await secs(0.5)
	var spring: Area2D = sm.get("_spring_node") as Area2D
	check(spring == null or not spring.monitorable, "spring no longer offered as interactable after washing")
	check(not bool(SceneService.ref.get_current_player().get("_last_prompt_visible")), "'Cuci Muka [E]' prompt hidden during the wash narration")
	await close_dialogs()
	# name modal pauses the tree; confirm with Enter like a player
	for i: int in 30:
		if gs.story_stage >= 2:
			break
		var k: InputEventKey = InputEventKey.new()
		k.keycode = KEY_ENTER
		k.pressed = true
		Input.parse_input_event(k)
		await frames(2)
		k = k.duplicate() as InputEventKey
		k.pressed = false
		Input.parse_input_event(k)
		await secs(0.2)
	await close_dialogs()
	check(gs.story_stage == 2, "name confirmed -> stage 2 (got %d)" % gs.story_stage)

	print("== 2. jump to the bandit ambush (stage 2 step 1, both items taken)")
	gs.set_story_stage(2)
	gs.flags["prolog_step"] = 1
	gs.flags["prolog_berry"] = true
	gs.flags["prolog_branch"] = true
	var hp_before: int = gs.hp
	sm.call("_start_prolog_combat_tutorial")
	await secs(0.5)
	var bandit: Node = find_bandit()
	check(bandit != null, "PrologBandit spawned")
	check(bandit != null and bandit.process_mode == Node.PROCESS_MODE_DISABLED, "bandit frozen while ambush dialogue is open")
	# Leave the dialogue open for 3s like a slow reader; the bandit must not hit.
	await secs(3.0)
	check(gs.hp == hp_before, "no damage while the dialogue is open (hp %d -> %d)" % [hp_before, gs.hp])
	await close_dialogs()
	await secs(0.5)
	bandit = find_bandit()
	check(bandit != null and bandit.process_mode == Node.PROCESS_MODE_INHERIT, "bandit active after the dialogue")
	check(int(gs.flags.get("prolog_step", 0)) == 2, "prolog_step == 2 (combat)")

	print("== 3. cross into the forest region and back (seamless)")
	var start_map: String = gs.current_map
	var forest_rect: Rect2i = WorldLayout.get_rect(&"forest")
	var river_rect: Rect2i = WorldLayout.get_rect(&"river")
	print("  start map=%s pl=%s forest=%s river=%s" % [start_map.get_file(), str(pl.global_position), str(forest_rect), str(river_rect)])
	var back_pos: Vector2 = pl.global_position
	# step west until region changes (max 300px)
	var crossed: bool = false
	for i: int in 30:
		pl.global_position += Vector2(-10.0, 0.0)
		await frames(2)
		if WorldLayout.region_at(pl.global_position) != WorldLayout.region_at(back_pos):
			crossed = true
			break
	await secs(0.6)
	print("  now map=%s region=%s" % [gs.current_map.get_file(), str(WorldLayout.region_at(pl.global_position))])
	check(crossed and gs.current_map != start_map, "player crossed into another region")
	bandit = find_bandit()
	check(bandit != null and is_instance_valid(bandit) and not bandit.is_queued_for_deletion(), "PrologBandit still exists after crossing")
	pl.global_position = back_pos
	await secs(0.6)
	bandit = find_bandit()
	check(bandit != null and is_instance_valid(bandit) and not bandit.is_queued_for_deletion(), "PrologBandit still exists after crossing back")

	print("== 4. die during the prologue")
	gs.hp = 0
	# Real death path: Dead state emits player_died after its animation.
	(SceneService.ref.get_current_player().get("state_machine") as StateMachine).transition_to(&"Dead")
	await secs(5.5)
	await close_dialogs()
	await secs(1.0)
	print("  after death: map=%s stage=%d step=%s hp=%d" % [gs.current_map.get_file(), gs.story_stage, str(gs.flags.get("prolog_step")), gs.hp])
	check(gs.current_map.ends_with("river.tscn"), "respawned at the river, not the village")
	check(gs.story_stage == 2, "prologue NOT skipped (stage stays 2)")
	var pl_sm: StateMachine = SceneService.ref.get_current_player().get("state_machine") as StateMachine
	check(not pl_sm.is_in(&"Dead"), "player left the Dead state after respawn (no soft-lock)")
	await secs(1.0)
	bandit = find_bandit()
	check(bandit != null and (bandit as CanvasItem).visible and bandit.process_mode != Node.PROCESS_MODE_DISABLED, "tutorial bandit back, visible and active after respawn (%s)" % (str(bandit.name) if bandit else "none"))
	await frames(3)

	print("== 5. finishing the prologue releases suppressed enemies")
	gs.flags["prolog_step"] = 3
	await secs(1.2)
	var hv2: Array = hidden_enemies_near(SceneService.ref.get_current_player(), 2000.0)
	check(int(hv2[0]) == 0, "no enemy left suppressed after step 3 (hidden=%d)" % hv2[0])
	print("== 6. save interrupted during the opening cutscene resumes the prologue")
	gs.set_story_stage(0)
	gs.flags["prolog_started"] = true
	SceneService.ref.change_map("res://maps/river.tscn", &"default", false)
	await secs(3.0)
	check(dialog_open() or gs.story_stage >= 1, "intro narration replays after loading a stage-0 prologue save")
	await close_dialogs()
	check(gs.story_stage == 1, "intro completes again -> stage 1 (got %d)" % gs.story_stage)
	print("=== test_prolog_flow_regressions: %d lulus, %d gagal ===" % [ok, bad])
	quit(0 if bad == 0 else 1)

extends SceneTree
## Regression suite for the Dialogue Manager bridge in DialogueBox:
## 1) All 47 NPC greetings link a .dialogue script whose first line resolves (no raw {{...}})
## 2) Tetua Bram: player name interpolated, choices filtered by story_stage, topic -> "more" menu -> goodbye
## 3) tail_keys (quest/weather lines appended by NpcActor) play after the DM conversation, then close
## 4) DialogueData without dm_resource keeps the old line_keys flow

var _passed: int = 0
var _failed: int = 0
var _started: bool = false
var _finished: bool = false
var _finished_ids: Array[StringName] = []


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
		print_rich("[color=red]DM_BRIDGE FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await process_frame
	var dm: Node = root.get_node_or_null(^"DialogueManager")
	_assert(dm != null, "DialogueManager autoload is registered")
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore ready")
	if dm == null or gs == null:
		_finish()
		return
	EventsBus.ref.dialogue_finished.connect(func(id: StringName) -> void: _finished_ids.append(id))

	await _test_all_greetings_resolve(dm)
	var dbox: DialogueBox = (load("res://systems/dialogue/dialogue_box.tscn") as PackedScene).instantiate() as DialogueBox
	root.add_child(dbox)
	await process_frame
	await _test_bram_choices(dbox, gs)
	await _test_tail_keys(dbox)
	await _test_line_keys_fallback(dbox)
	root.remove_child(dbox)
	dbox.free()
	_finish()


func _finish() -> void:
	print_rich("[color=cyan]TEST_DM_BRIDGE: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


## Waits (bounded) until the box shows a line or choices; DM fetches are async.
func _settle(dbox: DialogueBox) -> void:
	for _i: int in 20:
		await process_frame
		if not dbox.visible or (dbox._dm_line != null) or dbox._dm_resource == null:
			break
	if dbox._is_typing:
		dbox._finish_typing_now()


func _test_all_greetings_resolve(dm: Node) -> void:
	GameStateStore.ref.player_name = "Nadia"
	var linked: int = 0
	for f: String in DirAccess.get_files_at("res://data/dialogues"):
		if not f.ends_with(".tres"):
			continue
		var d: DialogueData = load("res://data/dialogues/" + f) as DialogueData
		if d == null or d.dm_resource == null:
			_assert(false, "%s links a .dialogue script" % f)
			continue
		linked += 1
		var start: String = str(d.dm_resource.get("first_cue"))
		var line: Object = await dm.get_next_dialogue_line(d.dm_resource, start)
		var txt: String = str(line.get("text")) if line != null else ""
		_assert(not txt.strip_edges().is_empty(), "%s first line has text" % f)
		_assert(not txt.contains("{{") and not txt.contains("Arka"), "%s first line has no raw interpolation/hardcoded default name: %s" % [f, txt])
	_assert(linked == 47, "47 greetings use Dialogue Manager (got %d)" % linked)


func _test_bram_choices(dbox: DialogueBox, gs: GameStateStore) -> void:
	var bram: DialogueData = load("res://data/dialogues/elder_intro.tres") as DialogueData
	gs.player_name = "Nadia"
	gs.set_story_stage(0)
	_finished_ids.clear()
	dbox._on_dialogue_requested(bram)
	await _settle(dbox)
	_assert(dbox.visible, "Bram dialogue opens")
	_assert(dbox.body_label.text.contains("Nadia"), "Greeting interpolates player name: %s" % dbox.body_label.text)
	_assert(dbox.get_choice_count() == 0, "No choices on the greeting line")
	dbox._advance()
	await _settle(dbox)
	_assert(dbox.body_label.text == "Ada yang bisa kubantu?", "Second line leads into the menu: %s" % dbox.body_label.text)
	_assert(dbox.get_choice_count() == 3, "story_stage 0 hides the conditional topic: 3 choices (got %d)" % dbox.get_choice_count())
	for b: Node in dbox._choice_box.get_children():
		_assert(not (b as Button).text.contains("[if"), "Choice text has no raw condition: %s" % (b as Button).text)
	_assert(not dbox.advance_hint_label.visible, "Advance hint hidden while choosing")
	dbox._advance() # must not skip the menu
	_assert(dbox.get_choice_count() == 3, "_advance() ignored while awaiting a choice")

	dbox.choose(0)
	await _settle(dbox)
	_assert(dbox.body_label.text.begins_with("Tiga jalan desa"), "Topic 1 answer shown: %s" % dbox.body_label.text)
	dbox._advance()
	await _settle(dbox)
	dbox._advance()
	await _settle(dbox)
	_assert(dbox.body_label.text.begins_with("Ada lagi"), "Returns to the 'more' menu: %s" % dbox.body_label.text)
	_assert(dbox.get_choice_count() == 3, "'more' menu offers the same 3 choices")
	dbox.choose(dbox.get_choice_count() - 1)
	await _settle(dbox)
	_assert(dbox.body_label.text.begins_with("Jaga dirimu"), "Goodbye line shown: %s" % dbox.body_label.text)
	dbox._advance()
	await _settle(dbox)
	_assert(not dbox.visible, "Dialogue closes after goodbye")
	_assert(_finished_ids.has(&"elder_intro"), "dialogue_finished emitted with elder_intro")

	gs.set_story_stage(1)
	dbox._on_dialogue_requested(bram)
	await _settle(dbox)
	_assert(dbox.body_label.text.begins_with("Ah, kamu lagi"), "story_stage >= 1 uses the returning greeting")
	dbox._advance()
	await _settle(dbox)
	_assert(dbox.get_choice_count() == 4, "story_stage 1 unlocks the village news topic: 4 choices")
	dbox._close()
	gs.set_story_stage(0)


func _test_tail_keys(dbox: DialogueBox) -> void:
	var base: DialogueData = load("res://data/dialogues/wiryo_greet.tres") as DialogueData
	var d: DialogueData = DialogueData.new()
	d.id = &"wiryo_greet"
	d.speaker_key = base.speaker_key
	d.line_keys = base.line_keys
	d.dm_resource = base.dm_resource
	d.tail_keys = PackedStringArray(["dlg_weather_rain_1"])
	_finished_ids.clear()
	dbox._on_dialogue_requested(d)
	await _settle(dbox)
	dbox._advance()
	await _settle(dbox)
	dbox.choose(dbox.get_choice_count() - 1) # goodbye
	await _settle(dbox)
	dbox._advance() # past the farewell -> DM ends -> tail line
	await _settle(dbox)
	_assert(dbox.visible and dbox.body_label.text == tr("dlg_weather_rain_1"), "Tail line shown after DM ends: %s" % dbox.body_label.text)
	dbox._advance()
	await _settle(dbox)
	_assert(not dbox.visible, "Closes after the tail line")
	_assert(_finished_ids.has(&"wiryo_greet"), "dialogue_finished keeps the original id")


func _test_line_keys_fallback(dbox: DialogueBox) -> void:
	var d: DialogueData = DialogueData.new()
	d.id = &"plain"
	d.speaker_key = "npc_lina_name"
	d.line_keys = PackedStringArray(["dlg_lina_1", "dlg_lina_2"])
	dbox._on_dialogue_requested(d)
	_assert(dbox.body_label.text == tr("dlg_lina_1"), "Plain dialogue shows line_keys synchronously")
	_assert(dbox.page_label.text == "1/2", "Plain dialogue keeps the page badge")
	dbox._finish_typing_now()
	dbox._advance()
	dbox._finish_typing_now()
	dbox._advance()
	_assert(not dbox.visible, "Plain dialogue closes after its last line")

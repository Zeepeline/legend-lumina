extends SceneTree
## Tes regresi navigasi keyboard Title Screen (playtest 2026-12-05): footer menulis "[W/S] Pilih"
## tetapi ui_up/ui_down hanya tombol panah, dan layar slot tidak memberi fokus ke tombol mana pun.
## 1) W/S memindah fokus di menu utama.  2) Layar slot langsung fokus ke slot kosong pertama, W/S pindah slot.
## 3) Fokus tetap di tombol "Yakin Timpa?" setelah daftar slot dibangun ulang.  4) Esc kembali dengan fokus aktif.
## 5) "Petualangan Baru" langsung memulai Prolog di tepi sungai (bukan sandbox desa) — folder save tes terpisah.
var ok: int = 0
var bad: int = 0
func check(c: bool, m: String) -> void:
	if c:
		ok += 1
		print("  OK   ", m)
	else:
		bad += 1
		print("  FAIL ", m)
func _initialize() -> void:
	root.add_child((load("res://main.tscn") as PackedScene).instantiate())
	create_timer(120.0, true, false, true).timeout.connect(func() -> void: quit(1))
	_go.call_deferred()
func secs(t: float) -> void:
	var end: int = Time.get_ticks_msec() + int(t * 1000.0)
	while Time.get_ticks_msec() < end:
		await process_frame
func key(code: Key) -> void:
	for pr: bool in [true, false]:
		var k: InputEventKey = InputEventKey.new()
		k.keycode = code
		k.physical_keycode = code
		k.pressed = pr
		Input.parse_input_event(k)
		await process_frame
		await process_frame
	await secs(0.1)
func focus_name() -> String:
	var f: Control = root.get_viewport().gui_get_focus_owner()
	return String(f.name) if f else "none"
func _go() -> void:
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	await secs(3.0)
	var ts: Node = root.find_child("TitleScreen", true, false)
	ts.call("open_title")
	await secs(1.0)
	var f0: String = focus_name()
	await key(KEY_S)
	var f1: String = focus_name()
	print("  main: start=%s after S=%s" % [f0, f1])
	check(f1 != f0 and f1 != "none", "S moves focus down on the main menu")
	await key(KEY_W)
	check(focus_name() == f0, "W moves focus back up (%s)" % focus_name())
	# go to New Game and press Enter
	for i: int in 4:
		if focus_name() == "NewGameBtn":
			break
		await key(KEY_S)
	check(focus_name() == "NewGameBtn", "reach 'Petualangan Baru' with S")
	await key(KEY_ENTER)
	await secs(0.6)
	var fs: String = focus_name()
	print("  slots: focus=%s" % fs)
	check(fs.begins_with("StartBtn_") or fs.begins_with("OverwriteBtn_"), "slot screen gives keyboard focus to a slot button")
	await key(KEY_S)
	var fs2: String = focus_name()
	print("  slots after S: %s" % fs2)
	check(fs2 != fs and fs2 != "none", "S moves between slot buttons")
	await key(KEY_W)
	check(focus_name() == fs, "W moves back (%s)" % focus_name())
	# overwrite confirm keeps focus on the same slot after the list is rebuilt
	var ow: Node = root.find_child("OverwriteBtn_1", true, false)
	if ow != null:
		(ow as Button).grab_focus()
		await key(KEY_ENTER)
		await secs(0.4)
		check(focus_name() == "OverwriteBtn_1", "focus stays on 'Yakin Timpa?' after first Enter (%s)" % focus_name())
	await key(KEY_ESCAPE)
	await secs(0.5)
	check(focus_name() != "none", "Esc back to main menu keeps a focused button (%s)" % focus_name())
	# 5) New game starts the prologue. Use a throwaway save dir so the player's slots stay untouched.
	ts.set("save_dir_override", "user://test_title_newgame_saves")
	if SaveService.ref != null:
		SaveService.ref.delete_slot(1, "user://test_title_newgame_saves")
	for i: int in 4:
		if focus_name() == "NewGameBtn":
			break
		await key(KEY_S)
	await key(KEY_ENTER)
	await secs(0.6)
	print("  new game slot focus=%s" % focus_name())
	await key(KEY_ENTER)
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	await secs(3.0)
	var gs: GameStateStore = GameStateStore.ref
	var dlg: Node = root.find_child("DialogueBox", true, false)
	var dlg_open: bool = dlg != null and bool(dlg.call("is_open"))
	print("  after new game: map=%s stage=%d skin=%s dialog=%s" % [gs.current_map.get_file(), gs.story_stage, str(gs.skin_id), str(dlg_open)])
	check(gs.current_map.ends_with("river.tscn"), "new game opens at the riverbank (prologue), not the village")
	check(gs.story_stage == 0 and gs.skin_id == &"mc2_slave", "prologue state: stage 0 + escaped-slave outfit")
	check(dlg_open, "prologue intro narration is playing")
	if SaveService.ref != null:
		SaveService.ref.delete_slot(1, "user://test_title_newgame_saves")
	print("=== test_title_keyboard_nav: %d lulus, %d gagal ===" % [ok, bad])
	quit(0 if bad == 0 else 1)

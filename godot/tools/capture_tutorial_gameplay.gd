extends SceneTree
## Capture gameplay nyata; jalankan berjendela hanya atas permintaan pemilik.
const MAIN: PackedScene = preload("res://main.tscn")
const OUT: String = "res://../docs/previews/"

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Capture ini membutuhkan renderer berjendela yang diminta pemilik.")
		quit(1)
		return
	SaveService.ref.auto_save_suppressed = true
	var main: Node = MAIN.instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	while SceneService.ref.is_busy() or SceneService.ref.get_current_player() == null:
		await process_frame
	await SceneService.ref.change_map("res://maps/river.tscn", &"default", false)
	var story: StoryManager = main.get_node(^"UILayer/StoryManager") as StoryManager
	var player: Player = SceneService.ref.get_current_player() as Player
	var gs: GameStateStore = GameStateStore.ref
	gs.story_stage = 2
	gs.flags["prolog_step"] = 1
	gs.flags["prolog_moved"] = false
	gs.flags["prolog_berry"] = false
	gs.flags["prolog_branch"] = false
	player.position = story.region_to_parent_pos(&"river", Vector2(142, 624))
	player.velocity = Vector2.ZERO
	var camera: Camera2D = player.get_node(^"Camera2D") as Camera2D
	camera.reset_smoothing()
	for frame: int in range(12):
		await process_frame
	await _capture("tutorial_gameplay_world.png")
	story.call(&"_run_prolog_move_step")
	for frame: int in range(12):
		await process_frame
	await _capture("tutorial_gameplay_move.png")
	var tooltip: FeatureTooltip = story.get("_feature_tooltip") as FeatureTooltip
	var dialog: Control = tooltip.get("_lesson_dialog") as Control
	var snapshot: Control = dialog.get("_snapshot") as Control
	if not dialog.visible or snapshot.get("capture") == null or not paused:
		push_error("Dialog produksi/capture/jeda belum aktif.")
		quit(1)
		return
	var close: Button = dialog.get("_close") as Button
	close.pressed.emit()
	if paused:
		push_error("Tombol silang belum melepas jeda.")
		quit(1)
		return
	print_rich("Capture gameplay tutorial selesai: dialog produksi, cuplikan viewport, dan silang aktif.")
	# Akhiri coroutine gerak sebelum melepas scene preview.
	gs.story_stage = 0
	await process_frame
	var world: BenuaWorld = SceneService.ref.get_benua_world()
	if world != null:
		world.cleanup()
	main.queue_free()
	await process_frame
	quit()

func _capture(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	var error: Error = image.save_png(OUT + filename)
	if error != OK:
		push_error("Gagal menyimpan capture: %s" % filename)
		quit(1)

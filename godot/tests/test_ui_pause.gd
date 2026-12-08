extends SceneTree
## Suite pengujian otomatis headless untuk UI PauseMenu (Task UI-4):
## 1) Anti-overflow 2-kolom di 480x270 (story_stage == 0 dan >= 1 + label terpanjang)
## 2) Helper murni format_slot_preview() & format_session_meta()
## 3) Seluruh toggle, pewarnaan status, bilah audio HudGradientBar, potret skin, CloseBtn, & bebas glyph terlarang

var _passed: int = 0
var _failed: int = 0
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
		print_rich("[color=red]UI_PAUSE FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await process_frame

	_test_pure_helpers()
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and SaveService.ref != null, "Autoload GameStateStore & SaveService siap")
	if gs != null:
		await _test_layout_toggles_and_portrait(gs)

	paused = false
	print_rich("[color=cyan]TEST_UI_PAUSE: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_pure_helpers() -> void:
	var empty_str: String = PauseMenu.format_slot_preview(2, {"exists": false})
	_assert(empty_str == "Slot 2 · %s" % TranslationServer.translate("ui_slot_empty"), "format_slot_preview kosong (%s)" % empty_str)

	var pop_str: String = PauseMenu.format_slot_preview(1, {
		"exists": true,
		"level": 5,
		"location_name": "Desa Lumina",
		"from_backup": false,
	})
	_assert(pop_str == "Slot 1 · Lv.5 Desa Lumina", "format_slot_preview terisi (%s)" % pop_str)

	var bak_str: String = PauseMenu.format_slot_preview(3, {
		"exists": true,
		"level": 7,
		"location_name": "Puncak Beku",
		"from_backup": true,
	})
	_assert(bak_str.contains("Slot 3 · Lv.7 Puncak Beku") and bak_str.contains("[Cadangan]"), "format_slot_preview cadangan (%s)" % bak_str)

	var meta_str: String = PauseMenu.format_session_meta(245, 3, 14.5)
	_assert(meta_str == "245 G · H3 14:30", "format_session_meta sesuai (%s)" % meta_str)


func _test_layout_toggles_and_portrait(gs: GameStateStore) -> void:
	gs.reset()
	gs.skin_id = &"mc2"
	gs.relaxed_mode = true
	gs.aim_assist = true
	gs.quest_compass = true
	gs.show_minimap = true
	gs.visual_quality_high = true
	gs.gold = 999
	gs.level = 12

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(vp)

	var pm_path: String = "res://ui/pause_menu.tscn"
	var pm_ps: PackedScene = ResourceLoader.load(pm_path) as PackedScene
	_assert(pm_ps != null, "pause_menu.tscn termuat")
	if pm_ps == null:
		vp.queue_free()
		return

	var pm: PauseMenu = pm_ps.instantiate() as PauseMenu
	vp.add_child(pm)
	await process_frame

	# 1. Anti-overflow saat story_stage == 0 (StartStoryBtn tampil) & label terpanjang
	gs.story_stage = 0
	pm.call("_open")
	await process_frame
	_assert(pm.visible and paused, "PauseMenu terbuka & pause=true")
	_assert(pm._start_story_btn.visible, "StartStoryBtn tampil saat story_stage == 0")
	var min_root_0: Vector2 = pm.root_panel.get_combined_minimum_size()
	var min_pnl_0: Vector2 = pm.panel_box.get_combined_minimum_size()
	_assert(min_root_0.x <= 436.0 and min_root_0.y <= 250.0, "Root fit <= (436,250) saat stage=0 (%s)" % str(min_root_0))
	_assert(min_pnl_0.x <= 436.0 and min_pnl_0.y <= 250.0, "Panel fit <= (436,250) saat stage=0 (%s)" % str(min_pnl_0))
	_assert(_has_no_forbidden_glyphs(pm), "Tidak ada glyph terlarang pada stage=0")

	# 2. Anti-overflow saat story_stage == 5 (StartStoryBtn tersembunyi)
	gs.story_stage = 5
	pm._refresh_labels()
	await process_frame
	_assert(not pm._start_story_btn.visible, "StartStoryBtn tersembunyi saat story_stage == 5")
	var min_root_5: Vector2 = pm.root_panel.get_combined_minimum_size()
	_assert(min_root_5.x <= 436.0 and min_root_5.y <= 250.0, "Root fit <= (436,250) saat stage=5 (%s)" % str(min_root_5))

	# 3. Potret Sesi mengikuti skin_id
	_assert(pm._portrait_atlas.atlas == PauseMenu.HERO_TEX_MC2, "Potret sesi menggunakan hero_mc2 saat skin_id=mc2")
	pm.skin_btn.pressed.emit()
	_assert(gs.skin_id == &"mc2_slave" and pm._portrait_atlas.atlas == PauseMenu.HERO_TEX_SLAVE, "SkinBtn mengganti potret ke hero_mc2_slave")

	# 4. Seluruh toggle & pewarnaan status ON vs OFF + bilah volume
	var rel0: bool = gs.relaxed_mode
	pm.relaxed_btn.pressed.emit()
	_assert(gs.relaxed_mode != rel0, "RelaxedBtn toggle relaxed_mode")
	_assert(pm.relaxed_btn.get_theme_color("font_color").is_equal_approx(PauseMenu.COL_TOGGLE_OFF if not gs.relaxed_mode else PauseMenu.COL_TOGGLE_ON), "Warna font RelaxedBtn sesuai status")

	var touch0: bool = gs.touch_controls_override == 1
	pm.touch_btn.pressed.emit()
	_assert((gs.touch_controls_override == 1) != touch0, "TouchBtn toggle kontrol sentuh")

	var aim0: bool = gs.aim_assist
	pm.aim_btn.pressed.emit()
	_assert(gs.aim_assist != aim0, "AimBtn toggle aim_assist")

	var qc0: bool = gs.quest_compass
	pm.quest_compass_btn.pressed.emit()
	_assert(gs.quest_compass != qc0, "QuestCompassBtn toggle quest_compass")

	var mm0: bool = gs.show_minimap
	pm._minimap_btn.pressed.emit()
	_assert(gs.show_minimap != mm0, "MinimapBtn toggle show_minimap")

	var vq0: bool = gs.visual_quality_high
	pm.visual_quality_btn.pressed.emit()
	_assert(gs.visual_quality_high != vq0, "VisualQualityBtn toggle visual_quality_high")

	# Opsi jarak kamera (Luas 0.75x <-> Dekat 1.0x) + save/load
	_assert(gs.camera_wide and is_equal_approx(gs.get_outdoor_camera_zoom(), 0.75), "Bawaan camera_wide == true (0.75x)")
	pm.camera_zoom_btn.pressed.emit()
	_assert((not gs.camera_wide) and is_equal_approx(gs.get_outdoor_camera_zoom(), 1.0), "CameraZoomBtn beralih ke Dekat (1.0x)")
	_assert(pm.camera_zoom_btn.get_theme_color("font_color").is_equal_approx(PauseMenu.COL_TOGGLE_OFF), "Warna font CameraZoomBtn saat Dekat (OFF)")
	var saved_cam: Dictionary = gs.to_dict()
	gs.set_camera_wide(true)
	gs.from_dict(saved_cam)
	_assert(not gs.camera_wide and is_equal_approx(gs.get_outdoor_camera_zoom(), 1.0), "Save/load memulihkan camera_wide=false")
	pm.camera_zoom_btn.pressed.emit()
	_assert(gs.camera_wide and is_equal_approx(gs.get_outdoor_camera_zoom(), 0.75), "CameraZoomBtn kembali ke Luas (0.75x)")
	_assert(pm.camera_zoom_btn.get_theme_color("font_color").is_equal_approx(PauseMenu.COL_TOGGLE_ON), "Warna font CameraZoomBtn saat Luas (ON)")

	# Audio step + MusicBar/SfxBar
	gs.set_music_volume(0.0)
	gs.set_sfx_volume(0.5)
	pm._refresh_labels()
	pm.music_vol_btn.pressed.emit()
	_assert(is_equal_approx(gs.music_volume, 0.5) and is_equal_approx(pm.music_bar._ratio, 0.5), "MusicVolBtn memperbarui music_volume & MusicBar ke 0.5")
	pm.sfx_vol_btn.pressed.emit()
	_assert(is_equal_approx(gs.sfx_volume, 1.0) and is_equal_approx(pm.sfx_bar._ratio, 1.0), "SfxVolBtn memperbarui sfx_volume & SfxBar ke 1.0")

	# Slot cycle
	var s0: int = SaveService.ref.active_slot
	pm.slot_btn.pressed.emit()
	_assert(SaveService.ref.active_slot != s0, "SlotBtn berpindah slot simpanan")

	# CloseBtn menutup menu & melepas pause
	pm.close_btn.pressed.emit()
	_assert(not pm.visible and not paused, "CloseBtn menutup PauseMenu & melepas paused")

	vp.queue_free()
	await process_frame


func _has_no_forbidden_glyphs(root_n: Node) -> bool:
	var stack: Array[Node] = [root_n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		if cur is Label or cur is Button:
			var txt: String = (cur as Label).text if cur is Label else (cur as Button).text
			if txt.contains("\u2605") or txt.contains("\u2606") or txt.contains("\u2013"):
				return false
		for ch: Node in cur.get_children():
			stack.append(ch)
	return true

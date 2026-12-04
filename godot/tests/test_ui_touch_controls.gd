extends SceneTree
## Suite pengujian otomatis headless untuk UI TouchControls & JoystickDrawer (Task UI-6):
## 1) InteractButton memakai tekstur native 30x30 (btn_round.png)
## 2) short_interact_verb(), effective_skill_mp_cost() (termasuk diskon Jimat), & can_afford_roll()
## 3) FlaskBadge, MpCostBadge, indikator stamina RollButton, InteractVerbPlank, & squash tekan
## 4) Bebas tabrakan ActionPad vs SpellBar di 480x270 & is_processing() == false saat headless/diam

const TOUCH_SCENE: PackedScene = preload("res://ui/touch_controls.tscn")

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
		print_rich("[color=red]UI_TOUCH FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await process_frame

	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "Autoload GameStateStore & EventsBus tersedia")
	if gs != null:
		_test_pure_helpers(gs)
		await _test_touch_ui_runtime(gs)

	paused = false
	print_rich("[color=cyan]TEST_UI_TOUCH_CONTROLS: %d lolos, %d gagal[/color]" % [_passed, _failed])
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_pure_helpers(gs: GameStateStore) -> void:
	gs.reset()
	_assert(TouchControls.short_interact_verb("prompt_talk") == "Bicara", "short_interact_verb('prompt_talk') == 'Bicara'")
	_assert(TouchControls.short_interact_verb("prompt_chest") == "Buka Peti", "short_interact_verb('prompt_chest') == 'Buka Peti'")
	_assert(TouchControls.short_interact_verb("prompt_shop") == "Buka Toko", "short_interact_verb('prompt_shop') == 'Buka Toko'")
	var long_v: String = TouchControls.short_interact_verb("[E] Baca Prasasti")
	_assert(long_v.length() <= 12 and not long_v.begins_with("[E]"), "short_interact_verb memotong aman <=12 kar (%s)" % long_v)
	_assert(TouchControls.short_interact_verb("") == "", "short_interact_verb('') == ''")

	gs.learned_skills = [&"fire", &"venom"]
	gs.active_skill_id = &"venom"
	var base_venom_cost: int = TouchControls.effective_skill_mp_cost(gs)
	_assert(base_venom_cost == 6, "effective_skill_mp_cost(venom) == 6 (%d)" % base_venom_cost)
	gs.add_item(&"lumina_talisman", 1)
	gs.equip_charm(&"lumina_talisman")
	var disc_venom_cost: int = TouchControls.effective_skill_mp_cost(gs)
	_assert(disc_venom_cost == 5, "lumina_talisman mendiskon biaya MP venom -> 5 (%d)" % disc_venom_cost)

	gs.relaxed_mode = false
	gs.stamina = 14.0
	_assert(TouchControls.can_afford_roll(gs), "can_afford_roll true saat stamina >= 14")
	gs.stamina = 11.0
	_assert(not TouchControls.can_afford_roll(gs), "can_afford_roll false saat stamina 11 (normal)")
	gs.relaxed_mode = true
	_assert(TouchControls.can_afford_roll(gs), "can_afford_roll true di relaxed_mode dengan stamina 11")


func _test_touch_ui_runtime(gs: GameStateStore) -> void:
	gs.reset()
	gs.touch_controls_override = 1
	paused = false

	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(vp)

	var pre_skill_conns: int = EventsBus.ref.skill_changed.get_connections().size()
	var tc: TouchControls = TOUCH_SCENE.instantiate() as TouchControls
	vp.add_child(tc)
	await process_frame

	# 1. InteractButton memakai tekstur native 30x30
	var ib_norm: StyleBoxTexture = tc.btn_interact.get_theme_stylebox("normal") as StyleBoxTexture
	_assert(ib_norm != null and ib_norm.texture != null and ib_norm.texture.get_size() == Vector2(30, 30), "InteractButton memakai tekstur native 30x30")

	# 2. Posisi ActionPad tidak bertabrakan dengan SpellBar (x=172..308) pada 480x270
	var apad: Control = tc.get_node("ActionPad") as Control
	_assert(apad != null and apad.position.x >= 340.0, "ActionPad (x=%.1f) berjarak aman dari SpellBar (x<=308)" % (apad.position.x if apad != null else 0.0))
	_assert(not tc.is_processing(), "TouchControls tidak memproses saat headless / tanpa interaksi aktif")

	# 3. FlaskBadge & MpCostBadge & RollButton
	gs.flask_charges = 3
	gs.mp = 20
	gs.stamina = 50.0
	gs.active_skill_id = &"fire"
	EventsBus.ref.player_stats_changed.emit()
	_assert(tc.flask_badge_label.text == "3" and tc.btn_heal.modulate.is_equal_approx(Color.WHITE), "FlaskBadge == 3 & HealButton terang saat tersedia")
	_assert(tc.mp_cost_label.text == "3" and tc.btn_skill.modulate.is_equal_approx(Color.WHITE), "MpCostBadge == 3 & SkillButton terang saat MP cukup")
	_assert(tc.btn_roll.modulate.is_equal_approx(Color.WHITE), "RollButton terang saat stamina cukup")

	gs.flask_charges = 0
	gs.mp = 1
	gs.stamina = 4.0
	EventsBus.ref.player_stats_changed.emit()
	_assert(tc.flask_badge_label.text == "0" and tc.btn_heal.modulate.a < 0.9, "FlaskBadge == 0 & HealButton meredup saat kosong")
	_assert(tc.btn_skill.modulate.a < 0.9, "SkillButton meredup saat MP kurang")
	_assert(tc.btn_roll.modulate.a < 0.9, "RollButton meredup saat stamina habis")

	# 4. interact_prompt_changed -> InteractButton, halo, & InteractVerbPlank
	EventsBus.ref.interact_prompt_changed.emit("prompt_talk", true)
	_assert(tc.btn_interact.visible and tc.interact_halo.visible and tc.interact_verb_plank.visible, "InteractButton + halo + InteractVerbPlank tampil saat prompt_talk")
	_assert(tc.interact_verb_label.text == "Bicara", "InteractVerbLabel menampilkan 'Bicara'")
	_assert(not tc.is_processing(), "Headless tetap tidak menjalankan _process")
	EventsBus.ref.interact_prompt_changed.emit("", false)
	_assert(not tc.btn_interact.visible and not tc.interact_halo.visible and not tc.interact_verb_plank.visible, "InteractButton + halo + plank sembunyi saat prompt false")

	# 5. Squash tekan button_down -> button_up & release_all_inputs()
	tc.btn_attack.button_down.emit()
	_assert(tc.btn_attack.scale.x < 1.0 and tc.btn_attack.scale.y < 1.0, "button_down memberi efek squash (<1.0)")
	tc.btn_attack.button_up.emit()
	_assert(tc.btn_attack.scale.is_equal_approx(Vector2.ONE), "button_up mengembalikan scale ke (1,1)")
	tc.btn_roll.button_down.emit()
	tc.release_all_inputs()
	_assert(tc.btn_roll.scale.is_equal_approx(Vector2.ONE), "release_all_inputs() mereset scale tombol")
	_assert(not tc.is_joystick_active(), "is_joystick_active() false setelah reset")

	_assert(_has_no_forbidden_glyphs(tc), "Tidak ada glyph terlarang pada TouchControls")

	tc.release_all_inputs()
	vp.queue_free()
	await process_frame
	_assert(EventsBus.ref.skill_changed.get_connections().size() == pre_skill_conns, "Semua sinyal EventsBus terputus bersih saat TouchControls keluar dari tree")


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

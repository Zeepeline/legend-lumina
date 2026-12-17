class_name TouchControls
extends Control
## Kontrol sentuh: joystick kompas kayu adaptif di kiri; di kanan tombol bundar berikon 1:1 —
## Serang (besar, merah) di pojok, Guling (indikator stamina), Sihir (lencana biaya MP),
## Botol (lencana sisa isi), serta tombol Aksi 30x30 dengan halo emas & pil kata kerja kontekstual.

@onready var joystick_area: Control = $JoystickArea
@onready var btn_attack: Button = $ActionPad/AttackButton
@onready var btn_roll: Button = $ActionPad/RollButton
@onready var btn_interact: Button = $ActionPad/InteractButton
@onready var btn_heal: Button = $ActionPad/HealButton
@onready var btn_skill: Button = $ActionPad/SkillButton
@onready var interact_halo: Control = %InteractHalo
@onready var interact_verb_plank: PanelContainer = %InteractVerbPlank
@onready var interact_verb_label: Label = %InteractVerbLabel
@onready var flask_badge: PanelContainer = %FlaskBadge
@onready var flask_badge_label: Label = %FlaskBadgeLabel
@onready var mp_cost_badge: PanelContainer = %MpCostBadge
@onready var mp_cost_label: Label = %MpCostLabel

const JOY_RADIUS: float = 28.0
const DEADZONE: float = 0.22
const ROLL_STAMINA_BASE: float = 14.0
const HALO_REDRAW_INTERVAL: float = 0.066
const TOUCH_ACTIONS: Array[StringName] = [&"attack", &"roll", &"interact", &"heal", &"skill"]
const COL_CRIT: Color = Color(1.0, 0.56, 0.46, 1.0)
const COL_MP_OK: Color = Color(0.68, 0.88, 1.0, 1.0)
const COL_FLASK_OK: Color = Color(1.0, 0.93, 0.68, 1.0)
const COL_DIM_BTN: Color = Color(0.70, 0.64, 0.64, 0.78)
const COL_BORDER_GOLD: Color = Color(0.94, 0.76, 0.443, 0.92)
const COL_COUNTER_GOLD_LO: Color = Color(1.06, 0.88, 0.50, 1.0)
const COL_COUNTER_GOLD_HI: Color = Color(1.24, 1.08, 0.68, 1.0)
const PRESS_SCALE: Vector2 = Vector2(0.90, 0.90)
const PRESS_TINT: Color = Color(0.90, 0.86, 0.80, 1.0)
const PRESS_IN_DUR: float = 0.05
const PRESS_OUT_DUR: float = 0.08
const HAPTIC_MS_STANDARD: int = 12
const HAPTIC_MS_ATTACK: int = 18

var _touch_idx: int = -1
var _mouse_dragging: bool = false
var _joy_origin: Vector2 = Vector2(36.0, 36.0)
var _knob_offset: Vector2 = Vector2.ZERO
var _t: float = 0.0
var _halo_acc: float = 0.0
var _sb_badge_ok: StyleBox = null
var _sb_badge_crit: StyleBox = null
var _btn_tweens: Dictionary = {}
var _btn_base_modulate: Dictionary = {}
var _btn_pressed_visual: Dictionary = {}
var _attack_counter_glow: bool = false


## Mengekstrak kata kerja interaksi ringkas ("Bicara", "Buka Peti") tanpa awalan "[E]".
static func short_interact_verb(label_key: String) -> String:
	if label_key.is_empty():
		return ""
	var txt: String = TranslationServer.translate(label_key)
	for prefix: String in ["[E] ", "[E]", "[A] ", "[A]"]:
		if txt.begins_with(prefix):
			txt = txt.substr(prefix.length())
			break
	for suffix: String in [" [E]", " [A]"]:
		if txt.ends_with(suffix):
			txt = txt.substr(0, txt.length() - suffix.length())
			break
	txt = txt.strip_edges()
	const COMPACT_VERBS: Dictionary = {
		"Rawat Lentera": "Cek Lentera",
		"Periksa Petunjuk": "Petunjuk",
		"Lempar Koin Harapan": "Lempar Koin",
		"Timba Air Sumur": "Timba Air",
		"Belah Kayu Bakar": "Belah Kayu",
		"Tempa di Tungku": "Tempa",
		"Amati Altar Kristal Lumina": "Amati Altar",
		"Papan Misi & Warta": "Papan Misi",
	}
	if COMPACT_VERBS.has(txt):
		txt = COMPACT_VERBS[txt] as String
	elif txt.begins_with("Bicara dengan ") or txt.begins_with("Bicara · ") or txt.begins_with("Bicara: "):
		var npc_nm: String = ""
		if txt.begins_with("Bicara dengan "):
			npc_nm = txt.substr("Bicara dengan ".length()).strip_edges()
		elif txt.begins_with("Bicara · "):
			npc_nm = txt.substr("Bicara · ".length()).strip_edges()
		else:
			npc_nm = txt.substr("Bicara: ".length()).strip_edges()
		if not npc_nm.is_empty() and npc_nm.length() <= 12:
			txt = npc_nm
		else:
			txt = "Bicara"
	if txt.length() > 12:
		txt = txt.substr(0, 9).strip_edges() + "..."
	return txt


## Menghitung biaya MP efektif jurus aktif setelah potongan Jimat/aliran.
static func effective_skill_mp_cost(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	return gs.effective_skill_mp_cost(gs.active_skill_id)


## Mengembalikan true bila stamina pemain saat ini cukup untuk berguling.
static func can_afford_roll(gs: GameStateStore) -> bool:
	if gs == null:
		return true
	return gs.stamina >= CombatMath.stamina_cost(ROLL_STAMINA_BASE, gs.relaxed_mode)


func is_joystick_active() -> bool:
	return _touch_idx != -1 or _mouse_dragging


func _ready() -> void:
	visible = (GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled()) and not _is_title_screen_open() and not _is_cutscene_active()
	_setup_badge_styles()
	_setup_compact_verb_plank()

	if EventsBus.ref != null:
		EventsBus.ref.touch_controls_toggled.connect(_on_toggled)
		EventsBus.ref.dialogue_requested.connect(_on_dialogue_started)
		EventsBus.ref.dialogue_finished.connect(_on_dialogue_ended)
		EventsBus.ref.map_changed.connect(_on_map_changed)
		EventsBus.ref.interact_prompt_changed.connect(_on_interact_prompt_changed)
		EventsBus.ref.skill_changed.connect(_on_skill_changed)
		EventsBus.ref.player_stats_changed.connect(_refresh_button_states)
		EventsBus.ref.inventory_changed.connect(_refresh_button_states)

	joystick_area.gui_input.connect(_on_joystick_gui_input)
	if interact_halo != null:
		interact_halo.draw.connect(_draw_interact_halo)

	btn_attack.tooltip_text = tr("ui_touch_atk")
	btn_roll.tooltip_text = tr("ui_touch_roll")
	btn_interact.tooltip_text = tr("ui_touch_act")
	btn_heal.tooltip_text = tr("ui_touch_heal")
	btn_skill.tooltip_text = tr("ui_touch_skill")

	btn_interact.visible = false
	if interact_halo != null:
		interact_halo.visible = false
	if interact_verb_plank != null:
		interact_verb_plank.visible = false

	_refresh_skill_icon()
	_refresh_attack_icon()
	_refresh_button_states()

	_bind_action_button(btn_attack, &"attack")
	_bind_action_button(btn_roll, &"roll")
	_bind_action_button(btn_interact, &"interact")
	_bind_action_button(btn_heal, &"heal")
	_bind_action_button(btn_skill, &"skill")
	_update_process_state()


func _setup_badge_styles() -> void:
	_sb_badge_ok = _make_badge_sb(COL_BORDER_GOLD)
	_sb_badge_crit = _make_badge_sb(COL_CRIT)
	if flask_badge != null:
		flask_badge.add_theme_stylebox_override("panel", _sb_badge_ok)
	if mp_cost_badge != null:
		mp_cost_badge.add_theme_stylebox_override("panel", _sb_badge_ok)


func _make_badge_sb(border_col: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.153, 0.239, 0.267, 0.94)
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.corner_detail = 1
	sb.anti_aliasing = false
	sb.content_margin_left = 4.0
	sb.content_margin_right = 4.0
	sb.content_margin_top = 1.0
	sb.content_margin_bottom = 2.0
	return sb


func _setup_compact_verb_plank() -> void:
	if interact_verb_plank == null:
		return
	var base_sb: StyleBox = get_theme_stylebox("panel", "PlankPanel")
	if base_sb != null:
		var dup_sb: StyleBox = base_sb.duplicate()
		dup_sb.content_margin_left = 10.0
		dup_sb.content_margin_right = 10.0
		dup_sb.content_margin_top = 6.0
		dup_sb.content_margin_bottom = 6.0
		interact_verb_plank.add_theme_stylebox_override("panel", dup_sb)


func _update_process_state() -> void:
	var need_proc: bool = (
		visible
		and DisplayServer.get_name() != "headless"
	)
	set_process(need_proc)
	if not need_proc and _attack_counter_glow:
		_attack_counter_glow = false
		_set_button_base_modulate(btn_attack, Color.WHITE)


func _process(delta: float) -> void:
	_t = fmod(_t + delta, 3600.0)
	if interact_halo != null and interact_halo.visible:
		_halo_acc += delta
		if _halo_acc >= HALO_REDRAW_INTERVAL:
			_halo_acc = 0.0
			interact_halo.queue_redraw()
	_update_attack_counter_glow()


## Memberikan kilau emas hangat berdenyut lembut pada tombol Serang saat jendela Serangan Balasan aktif.
func _update_attack_counter_glow() -> void:
	if btn_attack == null:
		return
	var counter_t: float = 0.0
	if SceneService.ref != null:
		var player: Node2D = SceneService.ref.get_current_player()
		if player != null and is_instance_valid(player):
			var raw_val: Variant = player.get("counter_ready_timer")
			if raw_val is float or raw_val is int:
				counter_t = maxf(0.0, float(raw_val))
	if counter_t > 0.0:
		_attack_counter_glow = true
		var pulse: float = 0.5 + 0.5 * sin(_t * 9.5)
		var glow_col: Color = COL_COUNTER_GOLD_LO.lerp(COL_COUNTER_GOLD_HI, pulse)
		_set_button_base_modulate(btn_attack, glow_col)
	elif _attack_counter_glow:
		_attack_counter_glow = false
		_set_button_base_modulate(btn_attack, Color.WHITE)


func _disconnect_if_connected(sig: Signal, cb: Callable) -> void:
	if sig.is_connected(cb):
		sig.disconnect(cb)


func _exit_tree() -> void:
	var bus: EventsBus = EventsBus.ref
	if bus == null:
		return
	_disconnect_if_connected(bus.touch_controls_toggled, _on_toggled)
	_disconnect_if_connected(bus.dialogue_requested, _on_dialogue_started)
	_disconnect_if_connected(bus.dialogue_finished, _on_dialogue_ended)
	_disconnect_if_connected(bus.map_changed, _on_map_changed)
	_disconnect_if_connected(bus.interact_prompt_changed, _on_interact_prompt_changed)
	_disconnect_if_connected(bus.skill_changed, _on_skill_changed)
	_disconnect_if_connected(bus.player_stats_changed, _refresh_button_states)
	_disconnect_if_connected(bus.inventory_changed, _refresh_button_states)


func _draw_interact_halo() -> void:
	if interact_halo == null:
		return
	var center: Vector2 = (interact_halo.size * 0.5).floor()
	var pulse: float = 0.5 + 0.5 * sin(_t * 6.0)
	var radius: float = 16.0 + roundf(pulse * 1.5)
	draw_circle_halo(interact_halo, center, radius, 0.42 + pulse * 0.40)


func draw_circle_halo(ctrl: Control, center: Vector2, radius: float, alpha_val: float) -> void:
	ctrl.draw_arc(center, radius, 0.0, TAU, 24, Color(0.96, 0.80, 0.42, alpha_val), 1.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_EXIT_TREE:
		release_all_inputs()
	elif what == NOTIFICATION_VISIBILITY_CHANGED and not visible:
		release_all_inputs()


func _is_title_screen_open() -> bool:
	var ui_layer: Node = get_parent()
	if ui_layer == null:
		return false
	var ts: CanvasItem = ui_layer.get_node_or_null(^"TitleScreen") as CanvasItem
	return ts != null and ts.visible


func _is_cutscene_active() -> bool:
	return StoryManager.ref != null and StoryManager.ref.is_in_cutscene()


func _can_accept_touch_input() -> bool:
	if not visible or _is_title_screen_open():
		return false
	if get_tree() != null and get_tree().paused:
		return false
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return false
	return true


func release_all_inputs() -> void:
	_reset_joystick()
	for action_name: StringName in TOUCH_ACTIONS:
		Input.action_release(action_name)
	var instant_reset: bool = (
		not is_inside_tree()
		or not visible
		or (get_tree() != null and get_tree().paused)
	)
	for btn: Button in [btn_attack, btn_roll, btn_interact, btn_heal, btn_skill]:
		if btn != null:
			_animate_button_release(btn, instant_reset)


func _on_interact_prompt_changed(label_key: String, shown: bool) -> void:
	btn_interact.visible = shown
	if interact_halo != null:
		interact_halo.visible = shown
		if shown:
			_halo_acc = 0.0
			interact_halo.queue_redraw()
	if interact_verb_plank != null and interact_verb_label != null:
		var verb: String = short_interact_verb(label_key)
		interact_verb_label.text = verb
		interact_verb_plank.visible = shown and not verb.is_empty()
	_update_process_state()


func _on_skill_changed(_id: StringName) -> void:
	_refresh_skill_icon()
	_refresh_attack_icon()
	_refresh_button_states()


func _refresh_skill_icon() -> void:
	if GameStateStore.ref == null:
		return
	var tex: Texture2D = SpellBar.ICONS.get(GameStateStore.ref.active_skill_id, null) as Texture2D
	if tex != null:
		btn_skill.icon = tex


func _refresh_attack_icon() -> void:
	if GameStateStore.ref == null or btn_attack == null:
		return
	var tex: Texture2D = IconRegistry.for_touch_attack(GameStateStore.ref.equipped_weapon_id)
	if tex != null:
		btn_attack.icon = tex


func _refresh_button_states() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if flask_badge_label != null and flask_badge != null:
		flask_badge_label.text = str(gs.flask_charges)
		var has_flask: bool = gs.flask_charges > 0
		flask_badge_label.add_theme_color_override("font_color", COL_FLASK_OK if has_flask else COL_CRIT)
		flask_badge.add_theme_stylebox_override("panel", _sb_badge_ok if has_flask else _sb_badge_crit)
		_set_button_base_modulate(btn_heal, Color.WHITE if has_flask else COL_DIM_BTN)

	var mp_cost: int = effective_skill_mp_cost(gs)
	if mp_cost_label != null and mp_cost_badge != null:
		mp_cost_label.text = str(mp_cost)
		var has_mp: bool = gs.mp >= mp_cost
		mp_cost_label.add_theme_color_override("font_color", COL_MP_OK if has_mp else COL_CRIT)
		mp_cost_badge.add_theme_stylebox_override("panel", _sb_badge_ok if has_mp else _sb_badge_crit)
		_set_button_base_modulate(btn_skill, Color.WHITE if has_mp else COL_DIM_BTN)

	_refresh_attack_icon()
	_set_button_base_modulate(btn_roll, Color.WHITE if can_afford_roll(gs) else COL_DIM_BTN)


func _get_base_modulate(btn: Button) -> Color:
	return _btn_base_modulate.get(btn, Color.WHITE) as Color


func _set_button_base_modulate(btn: Button, col: Color) -> void:
	if btn == null:
		return
	_btn_base_modulate[btn] = col
	if not bool(_btn_pressed_visual.get(btn, false)):
		btn.modulate = col


func _kill_button_tween(btn: Button) -> void:
	var prev: Tween = _btn_tweens.get(btn, null) as Tween
	if prev != null and prev.is_valid():
		prev.kill()
	_btn_tweens.erase(btn)


func _animate_button_press(btn: Button) -> void:
	if btn == null:
		return
	btn.pivot_offset = Vector2.ZERO
	btn.pivot_offset_ratio = Vector2(0.5, 0.5)
	_btn_pressed_visual[btn] = true
	_kill_button_tween(btn)
	var base_col: Color = _get_base_modulate(btn)
	var target_col: Color = Color(
		base_col.r * PRESS_TINT.r,
		base_col.g * PRESS_TINT.g,
		base_col.b * PRESS_TINT.b,
		base_col.a * PRESS_TINT.a
	)
	if not is_inside_tree() or DisplayServer.get_name() == "headless":
		btn.scale = PRESS_SCALE
		btn.modulate = target_col
		return
	var tw: Tween = create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	tw.set_ease(Tween.EASE_OUT)
	tw.set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(btn, "scale", PRESS_SCALE, PRESS_IN_DUR)
	tw.tween_property(btn, "modulate", target_col, PRESS_IN_DUR)
	_btn_tweens[btn] = tw


func _animate_button_release(btn: Button, instant: bool = false) -> void:
	if btn == null:
		return
	btn.pivot_offset = Vector2.ZERO
	btn.pivot_offset_ratio = Vector2(0.5, 0.5)
	_btn_pressed_visual[btn] = false
	_kill_button_tween(btn)
	var target_col: Color = _get_base_modulate(btn)
	if instant or not is_inside_tree() or not visible or DisplayServer.get_name() == "headless":
		btn.scale = Vector2.ONE
		btn.modulate = target_col
		return
	var tw: Tween = create_tween()
	tw.set_ignore_time_scale(true)
	tw.set_parallel(true)
	tw.set_ease(Tween.EASE_OUT)
	tw.set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(btn, "scale", Vector2.ONE, PRESS_OUT_DUR)
	tw.tween_property(btn, "modulate", target_col, PRESS_OUT_DUR)
	_btn_tweens[btn] = tw


func _trigger_haptic(action_name: StringName) -> void:
	if DisplayServer.get_name() == "headless" or not OS.has_feature("mobile"):
		return
	var ms: int = HAPTIC_MS_ATTACK if action_name == &"attack" else HAPTIC_MS_STANDARD
	Input.vibrate_handheld(ms)


func _bind_action_button(btn: Button, action_name: StringName) -> void:
	btn.pivot_offset = Vector2.ZERO
	btn.pivot_offset_ratio = Vector2(0.5, 0.5)
	if not _btn_base_modulate.has(btn):
		_btn_base_modulate[btn] = Color.WHITE
	btn.button_down.connect(func() -> void:
		if _can_accept_touch_input():
			_animate_button_press(btn)
			_trigger_haptic(action_name)
			Input.action_press(action_name)
	)
	btn.button_up.connect(func() -> void:
		_animate_button_release(btn)
		Input.action_release(action_name)
	)
	btn.mouse_exited.connect(func() -> void:
		if bool(_btn_pressed_visual.get(btn, false)):
			_animate_button_release(btn)
	)


func _on_toggled(enabled: bool) -> void:
	var dlg_open: bool = DialogueBox.ref != null and DialogueBox.ref.is_open()
	visible = enabled and not _is_title_screen_open() and not dlg_open and not _is_cutscene_active()
	if not visible:
		release_all_inputs()
	else:
		_refresh_button_states()
	_update_process_state()


func _on_dialogue_started(_data: DialogueData) -> void:
	visible = false
	release_all_inputs()
	_update_process_state()


func _on_dialogue_ended(_id: StringName) -> void:
	visible = (
		GameStateStore.ref != null
		and GameStateStore.ref.is_touch_enabled()
		and not _is_title_screen_open()
		and not _is_cutscene_active()
	)
	if visible:
		_refresh_button_states()
	_update_process_state()


func _on_map_changed(_map_path: String, _spawn_id: StringName) -> void:
	release_all_inputs()


func _on_joystick_gui_input(event: InputEvent) -> void:
	if not _can_accept_touch_input():
		return
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed and _touch_idx == -1:
			_touch_idx = st.index
			_update_joystick(st.position)
			joystick_area.accept_event()
		elif not st.pressed and st.index == _touch_idx:
			_reset_joystick()
			joystick_area.accept_event()
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		if sd.index == _touch_idx:
			_update_joystick(sd.position)
			joystick_area.accept_event()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_mouse_dragging = true
				_update_joystick(mb.position)
			else:
				_reset_joystick()
			joystick_area.accept_event()
	elif event is InputEventMouseMotion and _mouse_dragging:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_update_joystick(mm.position)
		joystick_area.accept_event()


func _update_joystick(local_pos: Vector2) -> void:
	var delta: Vector2 = local_pos - _joy_origin
	var clamped: Vector2 = delta.limit_length(JOY_RADIUS)
	_knob_offset = clamped
	var norm: Vector2 = clamped / JOY_RADIUS
	_apply_move_action(&"move_left", norm.x < -DEADZONE, clampf(-norm.x, 0.0, 1.0))
	_apply_move_action(&"move_right", norm.x > DEADZONE, clampf(norm.x, 0.0, 1.0))
	_apply_move_action(&"move_up", norm.y < -DEADZONE, clampf(-norm.y, 0.0, 1.0))
	_apply_move_action(&"move_down", norm.y > DEADZONE, clampf(norm.y, 0.0, 1.0))
	joystick_area.queue_redraw()


func _apply_move_action(action_name: StringName, pressed: bool, strength: float) -> void:
	if pressed:
		Input.action_press(action_name, strength)
	else:
		Input.action_release(action_name)


func _reset_joystick() -> void:
	_touch_idx = -1
	_mouse_dragging = false
	_knob_offset = Vector2.ZERO
	for action_name: StringName in [&"move_left", &"move_right", &"move_up", &"move_down"]:
		Input.action_release(action_name)
	if joystick_area != null:
		joystick_area.queue_redraw()

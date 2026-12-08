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

var _touch_idx: int = -1
var _mouse_dragging: bool = false
var _joy_origin: Vector2 = Vector2(36.0, 36.0)
var _knob_offset: Vector2 = Vector2.ZERO
var _t: float = 0.0
var _halo_acc: float = 0.0
var _sb_badge_ok: StorybookStyleBox = null
var _sb_badge_crit: StorybookStyleBox = null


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
	elif txt.begins_with("Bicara dengan "):
		var npc_nm: String = txt.substr("Bicara dengan ".length()).strip_edges()
		if not npc_nm.is_empty() and npc_nm.length() <= 12:
			txt = npc_nm
		else:
			txt = "Bicara"
	if txt.length() > 12:
		txt = txt.substr(0, 11) + "…"
	return txt


## Menghitung biaya MP efektif jurus aktif setelah potongan Jimat/aliran.
static func effective_skill_mp_cost(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	var sk_id: StringName = gs.active_skill_id
	var sk: Dictionary = SkillDatabase.get_skill(sk_id)
	if sk.is_empty():
		return 0
	var cost: int = int(sk.get("mp_cost", 3))
	if gs.active_archetype_id == &"mist_stalker" and (sk_id == &"venom" or sk_id == &"nova"):
		cost = maxi(1, cost - 1)
	var disc: int = gs.charm_mp_discount()
	if disc > 0:
		cost = maxi(1, cost - disc)
	return maxi(1, cost)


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


func _make_badge_sb(border_col: Color) -> StorybookStyleBox:
	var sb: StorybookStyleBox = StorybookStyleBox.create(&"pill", 81, Color(0.153, 0.239, 0.267, 0.94))
	sb.ink_color = border_col
	sb.inner_ink_color = Color(border_col.r, border_col.g, border_col.b, 0.32)
	sb.edge_color = Color(0.075, 0.130, 0.155, 0.30)
	sb.rim_color = Color(0.114, 0.184, 0.208, 0.94)
	sb.draw_shadow = false
	sb.corner_radius = 3.0
	sb.wobble_amp = 0.28
	sb.content_margin_left = 2.0
	sb.content_margin_right = 2.0
	sb.content_margin_top = 0.0
	sb.content_margin_bottom = 0.0
	return sb


func _setup_compact_verb_plank() -> void:
	if interact_verb_plank == null:
		return
	var base_sb: StyleBox = get_theme_stylebox("panel", "PlankPanel")
	if base_sb != null:
		var dup_sb: StyleBox = base_sb.duplicate()
		dup_sb.content_margin_left = 4.0
		dup_sb.content_margin_right = 4.0
		dup_sb.content_margin_top = 2.0
		dup_sb.content_margin_bottom = 2.0
		interact_verb_plank.add_theme_stylebox_override("panel", dup_sb)


func _update_process_state() -> void:
	var need_proc: bool = (
		visible
		and btn_interact != null
		and btn_interact.visible
		and DisplayServer.get_name() != "headless"
	)
	set_process(need_proc)


func _process(delta: float) -> void:
	_t += delta
	_halo_acc += delta
	if _halo_acc >= HALO_REDRAW_INTERVAL:
		_halo_acc = 0.0
		if interact_halo != null and interact_halo.visible:
			interact_halo.queue_redraw()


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
	for btn: Button in [btn_attack, btn_roll, btn_interact, btn_heal, btn_skill]:
		if btn != null:
			btn.scale = Vector2.ONE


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
	_refresh_button_states()


func _refresh_skill_icon() -> void:
	if GameStateStore.ref == null:
		return
	var tex: Texture2D = SpellBar.ICONS.get(GameStateStore.ref.active_skill_id, null) as Texture2D
	if tex != null:
		btn_skill.icon = tex


func _refresh_button_states() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if flask_badge_label != null and flask_badge != null:
		flask_badge_label.text = str(gs.flask_charges)
		var has_flask: bool = gs.flask_charges > 0
		flask_badge_label.add_theme_color_override("font_color", COL_FLASK_OK if has_flask else COL_CRIT)
		flask_badge.add_theme_stylebox_override("panel", _sb_badge_ok if has_flask else _sb_badge_crit)
		btn_heal.modulate = Color.WHITE if has_flask else COL_DIM_BTN

	var mp_cost: int = effective_skill_mp_cost(gs)
	if mp_cost_label != null and mp_cost_badge != null:
		mp_cost_label.text = str(mp_cost)
		var has_mp: bool = gs.mp >= mp_cost
		mp_cost_label.add_theme_color_override("font_color", COL_MP_OK if has_mp else COL_CRIT)
		mp_cost_badge.add_theme_stylebox_override("panel", _sb_badge_ok if has_mp else _sb_badge_crit)
		btn_skill.modulate = Color.WHITE if has_mp else COL_DIM_BTN

	btn_roll.modulate = Color.WHITE if can_afford_roll(gs) else COL_DIM_BTN


func _bind_action_button(btn: Button, action_name: StringName) -> void:
	btn.pivot_offset = btn.size * 0.5
	btn.button_down.connect(func() -> void:
		if _can_accept_touch_input():
			btn.pivot_offset = btn.size * 0.5
			btn.scale = Vector2(0.92, 0.92)
			Input.action_press(action_name)
	)
	btn.button_up.connect(func() -> void:
		btn.scale = Vector2.ONE
		Input.action_release(action_name)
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

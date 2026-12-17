class_name ComboChainBar
extends Control
## Strip Rantai Jurus di HUD: menampilkan susunan kombo pemain dan menyorot jurus yang sedang dimainkan.
## Dilengkapi animasi slot pop kinetik, chevron emas menyala, garis timer jendela kombo 1 px,
## dan denyut bintang Finisher — hanya muncul selama rantai berjalan lalu memudar bersih.

const SLOT: float = 26.0
const ICON: float = 24.0
const GAP: float = 8.0
const PAD: float = 4.0
const HIDE_DELAY: float = 0.45
const FADE: float = 0.18
const POP_DURATION: float = 0.10
const COMBO_WINDOW_MAX: float = 0.55
const PULSE_REDRAW_INTERVAL: float = 0.05
## Jarak dasar strip dari tepi bawah layar (di atas PromptPanel & SpellBar).
const BOTTOM_MARGIN: float = 76.0
const STAR4_TEX: Texture2D = preload("res://assets/art/ui/grimoire_star4.png")
const COL_CHEV_LIT: Color = Color(0.949, 0.792, 0.455, 1.0)    # #f2ca74
const COL_CHEV_DIM: Color = Color(0.975, 0.935, 0.865, 0.35)
const COL_TIMER_TRACK: Color = Color(0.114, 0.082, 0.098, 0.72)
const COL_TIMER_FILL: Color = Color(0.949, 0.792, 0.455, 1.0)  # #f2ca74
const COL_TIMER_FINISHER: Color = Color(1.0, 0.941, 0.722, 1.0)

var _chain: Array[StringName] = []
var _index: int = -1
var _hide_t: float = 0.0
var _pop_t: float = 0.0
var _window_ratio: float = 0.0
var _star_pulse_t: float = 0.0
var _star_pulse_acc: float = 0.0
var _sb_dock: StorybookStyleBox = null
var _sb: StorybookStyleBox = null
var _sb_sel: StorybookStyleBox = null
var _fade_tw: Tween = null
var _chev_pts: PackedVector2Array = PackedVector2Array()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chev_pts.resize(3)
	_sb_dock = StorybookStyleBox.create(&"hud_dark", 71)
	_sb = StorybookStyleBox.create(&"slot_plum", 72)
	_sb_sel = StorybookStyleBox.create(&"slot_moss", 73)
	modulate.a = 0.0
	visible = false
	set_process(false)
	if EventsBus.ref != null:
		EventsBus.ref.combo_chain_changed.connect(refresh_chain)
		EventsBus.ref.combo_progress.connect(_on_progress)
		EventsBus.ref.inventory_changed.connect(_on_inventory_or_context_changed)
		EventsBus.ref.dialogue_requested.connect(_on_dialogue_opened)
		EventsBus.ref.map_changed.connect(_on_map_changed)
	refresh_chain()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.combo_chain_changed.is_connected(refresh_chain):
			EventsBus.ref.combo_chain_changed.disconnect(refresh_chain)
		if EventsBus.ref.combo_progress.is_connected(_on_progress):
			EventsBus.ref.combo_progress.disconnect(_on_progress)
		if EventsBus.ref.inventory_changed.is_connected(_on_inventory_or_context_changed):
			EventsBus.ref.inventory_changed.disconnect(_on_inventory_or_context_changed)
		if EventsBus.ref.dialogue_requested.is_connected(_on_dialogue_opened):
			EventsBus.ref.dialogue_requested.disconnect(_on_dialogue_opened)
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
	if _fade_tw != null and _fade_tw.is_valid():
		_fade_tw.kill()


func _is_ranged_equipped() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.equipped_weapon_id == &"":
		return false
	var wpn: WeaponData = ItemDatabase.get_weapon(gs.equipped_weapon_id)
	return wpn != null and (wpn.weapon_type == "bow" or wpn.weapon_type == "staff")


func _hide_immediately() -> void:
	_index = -1
	_hide_t = 0.0
	_pop_t = 0.0
	_window_ratio = 0.0
	if _fade_tw != null and _fade_tw.is_valid():
		_fade_tw.kill()
	modulate.a = 0.0
	visible = false
	set_process(false)


func _on_inventory_or_context_changed() -> void:
	refresh_chain()
	if _is_ranged_equipped():
		_hide_immediately()


func _on_dialogue_opened(_data: DialogueData) -> void:
	_hide_immediately()


func _on_map_changed(_map_path: String, _spawn_id: StringName) -> void:
	_hide_immediately()


func refresh_chain() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_chain = ComboDatabase.attack_chain(gs.finisher_id, gs.basic_style_id) if gs != null else ComboDatabase.attack_chain(ComboDatabase.DEFAULT_FINISHER)
	var n: int = maxi(1, _chain.size())
	var w: float = floorf(PAD * 2.0 + SLOT * float(n) + GAP * float(n - 1))
	var h: float = floorf(SLOT + PAD * 2.0)
	custom_minimum_size = Vector2(w, h)
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = -floorf(w * 0.5)
	offset_right = offset_left + w
	offset_bottom = -BOTTOM_MARGIN
	offset_top = offset_bottom - h
	size = Vector2(w, h)
	queue_redraw()


func current_index() -> int:
	return _index


func _on_progress(index: int, _length: int) -> void:
	if _is_ranged_equipped() or (DialogueBox.ref != null and DialogueBox.ref.visible):
		_hide_immediately()
		return
	var prev_idx: int = _index
	_index = index
	if index >= 0:
		_hide_t = 0.0
		_window_ratio = 1.0
		if index != prev_idx or index == 0:
			_pop_t = POP_DURATION
		_fade_to(1.0)
		set_process(true)
	else:
		_hide_t = HIDE_DELAY
		_pop_t = 0.0
		_window_ratio = 0.0
		_star_pulse_t = 0.0
		_star_pulse_acc = 0.0
		set_process(true)
	queue_redraw()


func _is_finisher_primed() -> bool:
	return _index >= ComboDatabase.FINISHER_SLOT - 1 and ComboDatabase.FINISHER_SLOT < _chain.size()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if DialogueBox.ref != null and DialogueBox.ref.visible:
		_hide_immediately()
		return
	var ts: float = Engine.time_scale
	var eff_dt: float = minf(delta / ts, 0.1) if (is_finite(ts) and ts > 0.001 and ts < 0.99) else delta
	var need_redraw: bool = false

	if _pop_t > 0.0:
		_pop_t = maxf(0.0, _pop_t - eff_dt)
		need_redraw = true

	if _index >= 0:
		var new_ratio: float = 1.0
		if SceneService.ref != null:
			var player: Node2D = SceneService.ref.get_current_player()
			if player != null and is_instance_valid(player):
				var cw_val: Variant = player.get("combo_window")
				if cw_val is float or cw_val is int:
					var cw: float = maxf(0.0, float(cw_val))
					if cw > 0.0:
						new_ratio = clampf(cw / COMBO_WINDOW_MAX, 0.0, 1.0)
		if not is_equal_approx(new_ratio, _window_ratio):
			_window_ratio = new_ratio
			need_redraw = true

		if _is_finisher_primed():
			_star_pulse_t = fmod(_star_pulse_t + eff_dt, 3600.0)
			_star_pulse_acc += eff_dt
			if _star_pulse_acc >= PULSE_REDRAW_INTERVAL:
				_star_pulse_acc = fmod(_star_pulse_acc, PULSE_REDRAW_INTERVAL)
				need_redraw = true
		else:
			_star_pulse_t = 0.0
			_star_pulse_acc = 0.0
	elif _hide_t > 0.0:
		_hide_t = maxf(0.0, _hide_t - eff_dt)
		if _hide_t <= 0.0:
			_fade_to(0.0)
	elif not visible:
		set_process(false)
		return

	if need_redraw:
		queue_redraw()


func _fade_to(alpha: float) -> void:
	if _fade_tw != null and _fade_tw.is_valid():
		_fade_tw.kill()
	if alpha > 0.0:
		visible = true
	if not is_inside_tree():
		modulate.a = alpha
		visible = alpha > 0.0
		if not visible and _index < 0 and _hide_t <= 0.0:
			set_process(false)
		return
	_fade_tw = create_tween()
	_fade_tw.set_ignore_time_scale(true)
	_fade_tw.tween_property(self, "modulate:a", alpha, FADE)
	if alpha <= 0.0:
		_fade_tw.tween_callback(func() -> void:
			visible = false
			if _index < 0 and _hide_t <= 0.0:
				set_process(false)
		)


func _active_slot_y_offset() -> float:
	if _pop_t <= 0.0:
		return -1.0
	var u: float = 1.0 - clampf(_pop_t / POP_DURATION, 0.0, 1.0)
	var eased: float = 1.0 - (1.0 - u) * (1.0 - u)
	return roundf(lerpf(-3.0, -1.0, eased))


func _draw() -> void:
	var w: float = floorf(size.x)
	var h: float = floorf(size.y)
	draw_style_box(_sb_dock, Rect2(Vector2.ZERO, Vector2(w, h)))

	var active_y_off: float = _active_slot_y_offset()
	var icon_inset: float = floorf((SLOT - ICON) * 0.5)
	var finisher_primed: bool = _is_finisher_primed()
	var star_pulse: float = 0.5 + 0.5 * sin(_star_pulse_t * 8.0) if finisher_primed else 0.0

	for i: int in _chain.size():
		var m: Dictionary = ComboDatabase.get_move(_chain[i])
		var x: float = floorf(PAD + float(i) * (SLOT + GAP))
		var is_now: bool = i == _index
		var sy: float = floorf(PAD + (active_y_off if is_now else 0.0))
		var r: Rect2 = Rect2(x, sy, SLOT, SLOT)
		draw_style_box(_sb_sel if is_now else _sb, r)

		var tex: Texture2D = m.get("icon", null) as Texture2D
		if tex != null:
			var dim: bool = _index >= 0 and i < _index
			var mod: Color = Color(1.0, 1.0, 1.0, 0.40 if dim else 1.0)
			var ir: Rect2 = Rect2(r.position.x + icon_inset, r.position.y + icon_inset, ICON, ICON)
			draw_texture_rect(tex, ir, false, mod)

		if i == ComboDatabase.FINISHER_SLOT:
			var s_sz: float = 10.0 if (finisher_primed and star_pulse > 0.55) else 8.0
			var ax: float = r.end.x - 2.0
			var ay: float = r.position.y + 2.0
			var sr: Rect2 = Rect2(floorf(ax - s_sz * 0.5), floorf(ay - s_sz * 0.5), s_sz, s_sz)
			var s_mod: Color = Color(1.0, 0.96, 0.85, 0.78)
			if finisher_primed:
				s_mod = Color(1.0, 0.98, 0.82, 0.82 + 0.18 * star_pulse)
			draw_texture_rect(STAR4_TEX, sr, false, s_mod)

		if i < _chain.size() - 1:
			if _chev_pts.size() != 3:
				_chev_pts.resize(3)
			var cx: float = floorf(r.end.x + GAP * 0.5)
			var cy: float = floorf(PAD + SLOT * 0.5)
			var chev_col: Color = COL_CHEV_LIT if (_index > i) else COL_CHEV_DIM
			_chev_pts[0] = Vector2(cx - 2.0, cy - 3.0)
			_chev_pts[1] = Vector2(cx + 2.0, cy)
			_chev_pts[2] = Vector2(cx - 2.0, cy + 3.0)
			draw_colored_polygon(_chev_pts, chev_col)

	# Garis tipis 1 px integer di tepi bawah dock mengikuti sisa jendela kombo
	var track_w: float = maxf(2.0, w - PAD * 2.0)
	var track_y: float = floorf(h - 2.0)
	draw_rect(Rect2(PAD, track_y, track_w, 1.0), COL_TIMER_TRACK)
	if _window_ratio > 0.0:
		var fill_w: float = clampf(floorf(track_w * _window_ratio), 1.0, track_w)
		var line_col: Color = COL_TIMER_FINISHER if finisher_primed else COL_TIMER_FILL
		draw_rect(Rect2(PAD, track_y, fill_w, 1.0), line_col)

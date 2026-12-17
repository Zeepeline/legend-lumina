class_name SpellBar
extends Control
## Bilah 5 slot jurus ramping (26 px) bergaya Ivory_HUD Hotbar: bingkai batu gading pahat
## bersayap runcing berhias wajik di kedua ujung (< ◆ ... ◆ >), slot plum gelap 22×22,
## bingkai emas pada jurus aktif, serta angka tombol (1..5) & biaya MP ber-outline tajam di dalam slot.

const SLOT_COUNT: int = 5
const BAR_H: float = 26.0
const SLOT_STEP: float = 24.0
const SLOT_W: float = 22.0
const SLOT_H: float = 22.0
const SLOT_TEXT_PAD: float = 3.0
const SLOT_FONT_SIZE: int = 7
const SLOT_OUTLINE_SIZE: int = 2
const ICONS: Dictionary = {
	&"fire": preload("res://assets/art/ui/ic_fire.png"),
	&"venom": preload("res://assets/art/ui/ic_venom.png"),
	&"nova": preload("res://assets/art/ui/ic_nova.png"),
	&"heal": preload("res://assets/art/ui/ic_heal.png"),
	&"holy": preload("res://assets/art/ui/ic_holy.png"),
}
const LOCK_TEX: Texture2D = preload("res://assets/art/ui/ic_lock.png")
const CURSOR_TEX: Texture2D = preload("res://assets/art/ui/grimoire_cursor.png")
const STAR4_TEX: Texture2D = preload("res://assets/art/ui/grimoire_star4.png")
const WING_L_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_hotbar_wing_l.png")
const WING_R_TEX: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_hotbar_wing_r.png")
const MAX_COOLDOWN: float = 0.50
const COUNTER_READY_MAX: float = 2.5
const PULSE_REDRAW_INTERVAL: float = 0.05
const COL_KEY_IDLE: Color = Color(0.961, 0.925, 0.859, 1.0)
const COL_MP_OK: Color = Color(0.651, 0.890, 1.0, 1.0)      # #a6e3ff
const COL_MP_LOW: Color = Color(1.0, 0.478, 0.502, 1.0)     # #ff7a80
const COL_LUMINA_BORDER: Color = Color(0.42, 0.78, 0.98, 1.0)
const COL_LUMINA_GLOW: Color = Color(0.76, 0.94, 1.0, 1.0)
const COL_LUMINA_BG: Color = Color(0.114, 0.192, 0.275, 0.97)

var _cooldown_ratio: float = 0.0
var _cooldown_sec: float = 0.0
var _counter_ready_t: float = 0.0
var _combo_momentum: int = 0
var _pulse_t: float = 0.0
var _pulse_acc: float = 0.0
var _active_id: StringName = &"fire"
var _mp_cur: int = 30
var _learned: Array[StringName] = [&"fire"]
var _touch_offset: bool = false
var _sb_dock: StorybookStyleBox = null
var _sb: StorybookStyleBox = null
var _sb_sel: StorybookStyleBox = null
var _cursor_rect: TextureRect = null
var _star_rect: TextureRect = null


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = Vector2(142.0, BAR_H)
	_sb_dock = StorybookStyleBox.create(&"hud_dark", 61)
	_sb = StorybookStyleBox.create(&"slot_plum", 62)
	_sb_sel = StorybookStyleBox.create(&"slot_moss", 63)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.connect(refresh_from_state)
		EventsBus.ref.inventory_changed.connect(refresh_from_state)
		EventsBus.ref.skill_changed.connect(_on_skill_changed)
		EventsBus.ref.touch_controls_toggled.connect(_on_touch_toggled)
	_on_touch_toggled(GameStateStore.ref != null and GameStateStore.ref.is_touch_enabled())
	_setup_active_ornaments()
	refresh_from_state()


func _setup_active_ornaments() -> void:
	if _cursor_rect == null:
		_cursor_rect = TextureRect.new()
		_cursor_rect.name = "ActiveCursor"
		_cursor_rect.texture = CURSOR_TEX
		_cursor_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_cursor_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cursor_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_cursor_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_cursor_rect.size = Vector2(7.0, 7.0)
		add_child(_cursor_rect)
	if _star_rect == null:
		_star_rect = TextureRect.new()
		_star_rect.name = "ActiveStar"
		_star_rect.texture = STAR4_TEX
		_star_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_star_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_star_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_star_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_star_rect.size = Vector2(8.0, 8.0)
		add_child(_star_rect)


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.player_stats_changed.is_connected(refresh_from_state):
			EventsBus.ref.player_stats_changed.disconnect(refresh_from_state)
		if EventsBus.ref.inventory_changed.is_connected(refresh_from_state):
			EventsBus.ref.inventory_changed.disconnect(refresh_from_state)
		if EventsBus.ref.skill_changed.is_connected(_on_skill_changed):
			EventsBus.ref.skill_changed.disconnect(_on_skill_changed)
		if EventsBus.ref.touch_controls_toggled.is_connected(_on_touch_toggled):
			EventsBus.ref.touch_controls_toggled.disconnect(_on_touch_toggled)


func _draw_ivory_hotbar_wings() -> void:
	var w: float = floorf(size.x)
	var h: float = floorf(size.y)
	var wy: float = floorf((h - BAR_H) * 0.5)
	if WING_L_TEX != null:
		draw_texture_rect(WING_L_TEX, Rect2(0.0, wy, 10.0, BAR_H), false)
	if WING_R_TEX != null:
		draw_texture_rect(WING_R_TEX, Rect2(w - 10.0, wy, 10.0, BAR_H), false)


func _on_skill_changed(_id: StringName) -> void:
	refresh_from_state()


func _process(delta: float) -> void:
	var new_cd: float = 0.0
	var new_sec: float = 0.0
	var new_counter: float = 0.0
	var new_combo: int = 0
	if SceneService.ref != null:
		var player: Node2D = SceneService.ref.get_current_player()
		if player != null and is_instance_valid(player):
			var cd_val: Variant = player.get("fireball_cooldown")
			if cd_val is float:
				new_sec = maxf(0.0, cd_val as float)
				new_cd = clampf(new_sec / MAX_COOLDOWN, 0.0, 1.0)
			var ct_val: Variant = player.get("counter_ready_timer")
			if ct_val is float or ct_val is int:
				new_counter = maxf(0.0, float(ct_val))
			var cm_val: Variant = player.get("combo_momentum")
			if cm_val is int or cm_val is float:
				new_combo = maxi(0, int(cm_val))

	var need_redraw: bool = false
	if not is_equal_approx(new_cd, _cooldown_ratio):
		_cooldown_ratio = new_cd
		_cooldown_sec = new_sec
		need_redraw = true
	if not is_equal_approx(new_counter, _counter_ready_t):
		_counter_ready_t = new_counter
		need_redraw = true
	if new_combo != _combo_momentum:
		_combo_momentum = new_combo
		need_redraw = true

	var badge_active: bool = _counter_ready_t > 0.0 or _combo_momentum >= 3
	if badge_active:
		_pulse_t = fmod(_pulse_t + delta, TAU)
		_pulse_acc += delta
		if _pulse_acc >= PULSE_REDRAW_INTERVAL:
			_pulse_acc = 0.0
			need_redraw = true
	else:
		_pulse_t = 0.0
		_pulse_acc = 0.0

	if need_redraw:
		queue_redraw()


func refresh_from_state() -> void:
	if GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	_active_id = gs.active_skill_id
	_mp_cur = gs.mp
	_learned = gs.learned_skills.duplicate()
	# Shrink-to-fit dock width (selalu bilangan genap integer agar posisi tengah tanpa pecahan .5)
	var n_vis: int = maxi(1, _visible_skills().size())
	var span_w: float = float(n_vis) * SLOT_W + float(n_vis - 1) * (SLOT_STEP - SLOT_W)
	var fit_w: float = clampf(span_w + 24.0, 46.0, 142.0)
	var half_w: float = floorf(fit_w * 0.5)
	custom_minimum_size = Vector2(fit_w, BAR_H)
	offset_left = -half_w
	offset_right = half_w
	size = Vector2(fit_w, BAR_H)
	queue_redraw()


func _on_touch_toggled(enabled: bool) -> void:
	_touch_offset = enabled
	var bottom_m: float = 26.0 if enabled else 6.0
	offset_bottom = -bottom_m
	offset_top = -(bottom_m + BAR_H)


func _visible_skills() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for sk: Dictionary in SkillDatabase.SKILLS:
		if _learned.has(sk["id"] as StringName):
			out.append(sk)
			if out.size() >= SLOT_COUNT:
				break
	return out


func _slot_x(idx: int, total: int = SLOT_COUNT) -> float:
	var n: int = maxi(1, total)
	var span_w: float = float(n) * SLOT_W + float(n - 1) * (SLOT_STEP - SLOT_W)
	var start_x: float = floorf((floorf(size.x) - span_w) * 0.5)
	return floorf(start_x + float(idx) * SLOT_STEP)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not (event is InputEventKey):
		return
	var kev: InputEventKey = event as InputEventKey
	if not kev.pressed or kev.echo:
		return
	var slot_idx: int = -1
	match kev.keycode:
		KEY_1:
			slot_idx = 0
		KEY_2:
			slot_idx = 1
		KEY_3:
			slot_idx = 2
		KEY_4:
			slot_idx = 3
		KEY_5:
			slot_idx = 4
	if slot_idx < 0:
		return
	var vis: Array[Dictionary] = _visible_skills()
	if slot_idx < vis.size() and GameStateStore.ref != null:
		var sk_id: StringName = vis[slot_idx]["id"] as StringName
		GameStateStore.ref.set_active_skill(sk_id)
		if AudioService.ref != null:
			AudioService.ref.play_ui_id(&"ui_click")
		refresh_from_state()
		get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	var tap_pos: Vector2 = Vector2(-1.0, -1.0)
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			tap_pos = mb.position
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			tap_pos = st.position
	if tap_pos.x < 0.0:
		return

	var vis: Array[Dictionary] = _visible_skills()
	var h: float = floorf(size.y)
	for i: int in vis.size():
		var sx: float = _slot_x(i, vis.size())
		var hit_rect: Rect2 = Rect2(sx - 1.0, 1.0, SLOT_W + 2.0, maxf(1.0, h - 2.0))
		if hit_rect.has_point(tap_pos):
			var sk: Dictionary = vis[i]
			var sk_id: StringName = sk["id"]
			if GameStateStore.ref != null:
				GameStateStore.ref.set_active_skill(sk_id)
				if AudioService.ref != null:
					AudioService.ref.play_ui_id(&"ui_click")
				refresh_from_state()
			accept_event()
			return


static func effective_mp_cost(gs: GameStateStore, sk: Dictionary) -> int:
	var cost: int = int(sk.get("mp_cost", 0))
	if gs == null:
		return cost
	var sk_id: StringName = sk.get("id", &"") as StringName
	if sk_id == &"" or SkillDatabase.get_skill(sk_id).is_empty():
		return cost
	return gs.effective_skill_mp_cost(sk_id)


func _draw() -> void:
	var w: float = floorf(size.x)
	var h: float = floorf(size.y)
	_draw_ivory_hotbar_wings()
	draw_style_box(_sb_dock, Rect2(Vector2(6.0, 0.0), Vector2(maxf(20.0, w - 12.0), h)))
	var bold_font: Font = get_theme_font(&"font", &"HeadLabel")
	if bold_font == null:
		bold_font = get_theme_default_font()
	var asc: float = floorf(bold_font.get_ascent(SLOT_FONT_SIZE))
	var vis: Array[Dictionary] = _visible_skills()
	var gs: GameStateStore = GameStateStore.ref
	var found_active: bool = false
	for i: int in vis.size():
		var sk: Dictionary = vis[i]
		var sk_id: StringName = sk["id"]
		var is_active: bool = _active_id == sk_id
		var mp_cost: int = effective_mp_cost(gs, sk)
		var no_mp: bool = _mp_cur < mp_cost
		var sx: float = _slot_x(i, vis.size())
		var sy: float = 1.0 if is_active else 2.0
		var r: Rect2 = Rect2(sx, sy, SLOT_W, SLOT_H)
		draw_style_box(_sb_sel if is_active else _sb, r)

		var tex: Texture2D = ICONS.get(sk_id, LOCK_TEX) as Texture2D
		var ipos: Vector2 = Vector2(
			floorf(r.position.x + (SLOT_W - float(tex.get_width())) * 0.5),
			floorf(r.position.y + (SLOT_H - float(tex.get_height())) * 0.5)
		)
		var mod: Color = Color(1.0, 1.0, 1.0, 0.45) if no_mp else Color(1.0, 1.0, 1.0, 1.0)
		draw_texture(tex, ipos, mod)

		if is_active and _cooldown_ratio > 0.02:
			var ch: float = floorf((SLOT_H - 6.0) * _cooldown_ratio)
			if ch >= 1.0:
				draw_rect(Rect2(r.position.x + 3.0, r.position.y + 3.0, SLOT_W - 6.0, ch), Color(0.114, 0.082, 0.098, 0.64))

		# Angka tombol 1..5 di pojok kiri-atas DI DALAM slot (jarak aman 3 px, outline #1d1519 1 px)
		var k_txt: String = "%d" % (i + 1)
		var k_pos: Vector2 = Vector2(
			floorf(r.position.x + SLOT_TEXT_PAD),
			floorf(r.position.y + SLOT_TEXT_PAD + asc)
		)
		var k_col: Color = StorybookStyleBox.COL_GOLD_HI if is_active else COL_KEY_IDLE
		draw_string_outline(bold_font, k_pos, k_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, SLOT_FONT_SIZE, SLOT_OUTLINE_SIZE, StorybookStyleBox.COL_OUTLINE)
		draw_string(bold_font, k_pos, k_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, SLOT_FONT_SIZE, k_col)

		# Biaya MP di pojok kanan-bawah DI DALAM slot (jarak aman 3 px, outline #1d1519 1 px)
		var cost_text: String = "%d" % mp_cost
		var tsize: Vector2 = bold_font.get_string_size(cost_text, HORIZONTAL_ALIGNMENT_LEFT, -1, SLOT_FONT_SIZE)
		var mp_pos: Vector2 = Vector2(
			floorf(r.end.x - SLOT_TEXT_PAD - ceilf(tsize.x)),
			floorf(r.end.y - SLOT_TEXT_PAD)
		)
		var mp_col: Color = COL_MP_LOW if no_mp else COL_MP_OK
		draw_string_outline(bold_font, mp_pos, cost_text, HORIZONTAL_ALIGNMENT_LEFT, -1, SLOT_FONT_SIZE, SLOT_OUTLINE_SIZE, StorybookStyleBox.COL_OUTLINE)
		draw_string(bold_font, mp_pos, cost_text, HORIZONTAL_ALIGNMENT_LEFT, -1, SLOT_FONT_SIZE, mp_col)

		if is_active:
			found_active = true
			if _cursor_rect != null:
				_cursor_rect.visible = true
				_cursor_rect.position = Vector2(floorf(r.position.x - 4.0), floorf(r.position.y + 6.0))
			if _star_rect != null:
				_star_rect.visible = true
				_star_rect.position = Vector2(floorf(r.end.x - 5.0), floorf(r.position.y - 2.0))
	if not found_active:
		if _cursor_rect != null:
			_cursor_rect.visible = false
		if _star_rect != null:
			_star_rect.visible = false

	_draw_combat_badges(bold_font)


## Menggambar lencana pil Serangan Balasan & Momentum Kombo di atas bilah jurus saat aktif.
func _draw_combat_badges(bold_font: Font) -> void:
	if _counter_ready_t <= 0.0 and _combo_momentum < 3:
		return
	var w: float = floorf(size.x)
	var pulse: float = 0.5 + 0.5 * sin(_pulse_t * 9.0)
	var fsize: int = SLOT_FONT_SIZE
	var asc: float = bold_font.get_ascent(fsize)
	var desc: float = bold_font.get_descent(fsize)
	var counter_right: float = -1.0

	if _counter_ready_t > 0.0:
		var txt: String = "BALAS! +40%"
		var t_sz: Vector2 = bold_font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
		var bw: float = ceilf(maxf(56.0, t_sz.x + 12.0))
		var bh: float = 13.0
		var bx: float = floorf((w - bw) * 0.5)
		var by: float = -17.0
		var rect: Rect2 = Rect2(bx, by, bw, bh)
		var rim_col: Color = StorybookStyleBox.COL_GOLD_MID.lerp(StorybookStyleBox.COL_GOLD_HI, 0.45 + 0.55 * pulse)
		var txt_col: Color = StorybookStyleBox.COL_GOLD_HI.lerp(Color(1.0, 0.96, 0.78, 1.0), 0.35 * pulse)

		draw_rect(rect, StorybookStyleBox.COL_OUTLINE)
		draw_rect(Rect2(bx + 1.0, by + 1.0, bw - 2.0, bh - 2.0), rim_col)
		draw_rect(Rect2(bx + 2.0, by + 2.0, bw - 4.0, bh - 4.0), StorybookStyleBox.COL_PLUM_DARK)
		draw_rect(Rect2(bx + 2.0, by + 2.0, bw - 4.0, 1.0), Color(0.965, 0.831, 0.541, 0.28 + 0.22 * pulse))

		var tx: float = floorf(bx + (bw - t_sz.x) * 0.5)
		var ty: float = floorf(by + (bh - 3.0 + asc - desc) * 0.5)
		draw_string(bold_font, Vector2(tx, ty), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, txt_col)

		# Bar 1px integer sisa durasi jendela Serangan Balasan (_counter_ready_t / 2.5)
		var bar_w: float = bw - 6.0
		var ratio: float = clampf(_counter_ready_t / COUNTER_READY_MAX, 0.0, 1.0)
		var bar_y: float = by + bh - 3.0
		draw_rect(Rect2(bx + 3.0, bar_y, bar_w, 1.0), StorybookStyleBox.COL_PLUM_RECESS)
		if ratio > 0.0:
			draw_rect(Rect2(bx + 3.0, bar_y, maxf(1.0, floorf(bar_w * ratio)), 1.0), StorybookStyleBox.COL_GOLD_HI)
		counter_right = bx + bw

	if _combo_momentum >= 3:
		var c_txt: String = "%dx!" % _combo_momentum if _combo_momentum >= 10 else "%dx" % _combo_momentum
		var c_sz: Vector2 = bold_font.get_string_size(c_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
		var cw: float = ceilf(maxf(20.0, c_sz.x + 8.0))
		var ch: float = 11.0
		var cx: float = w - cw - 2.0
		if counter_right > 0.0:
			cx = maxf(cx, counter_right + 3.0)
		var cy: float = -15.0
		var c_rect: Rect2 = Rect2(cx, cy, cw, ch)

		var rim_col: Color = StorybookStyleBox.COL_IVORY_MID
		var bg_col: Color = StorybookStyleBox.COL_PLUM_DARK
		var txt_col: Color = StorybookStyleBox.COL_IVORY_HI
		if _combo_momentum >= 10:
			# Tingkat Kristal Lumina (+10% KRIT)
			rim_col = COL_LUMINA_BORDER.lerp(COL_LUMINA_GLOW, 0.35 + 0.50 * pulse)
			bg_col = COL_LUMINA_BG
			txt_col = COL_LUMINA_GLOW
		elif _combo_momentum >= 5:
			# Tingkat Emas Hangat (+5% KRIT)
			rim_col = StorybookStyleBox.COL_GOLD_MID.lerp(StorybookStyleBox.COL_GOLD_HI, 0.30 + 0.45 * pulse)
			txt_col = StorybookStyleBox.COL_GOLD_HI

		draw_rect(c_rect, StorybookStyleBox.COL_OUTLINE)
		draw_rect(Rect2(cx + 1.0, cy + 1.0, cw - 2.0, ch - 2.0), rim_col)
		draw_rect(Rect2(cx + 2.0, cy + 2.0, cw - 4.0, ch - 4.0), bg_col)
		var ctx: float = floorf(cx + (cw - c_sz.x) * 0.5)
		var cty: float = floorf(cy + (ch + asc - desc) * 0.5)
		draw_string(bold_font, Vector2(ctx, cty), c_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, txt_col)

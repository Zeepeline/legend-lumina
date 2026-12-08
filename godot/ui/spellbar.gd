class_name SpellBar
extends Control
## Bilah 5 slot jurus bergaya Botanical Grimoire: dock Twilight Plum bertinta tipis,
## ubin jurus double-inked (Deep Forest Moss aktif berpanah kursor + Twilight Plum nonaktif),
## pil biaya MP Vellum terpisah di bawah tiap ubin, dan ornamen sulur daun di kedua sudut.

const SLOT_COUNT: int = 5
const SLOT_STEP: float = 28.0
const SLOT_W: float = 24.0
const SLOT_H: float = 21.0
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
const VINE_BL_TEX: Texture2D = preload("res://assets/art/ui/grimoire_vine_bl.png")
const VINE_TR_TEX: Texture2D = preload("res://assets/art/ui/grimoire_vine_tr.png")
const MAX_COOLDOWN: float = 0.50

var _cooldown_ratio: float = 0.0
var _cooldown_sec: float = 0.0
var _active_id: StringName = &"fire"
var _mp_cur: int = 30
var _learned: Array[StringName] = [&"fire"]
var _touch_offset: bool = false
var _sb_dock: StorybookStyleBox = null
var _sb: StorybookStyleBox = null
var _sb_sel: StorybookStyleBox = null
var _sb_mp: StorybookStyleBox = null
var _cursor_rect: TextureRect = null
var _star_rect: TextureRect = null


func _ready() -> void:
	custom_minimum_size = Vector2(156.0, 42.0)
	_sb_dock = StorybookStyleBox.create(&"hud_dark", 61)
	_sb = StorybookStyleBox.create(&"slot_plum", 62)
	_sb_sel = StorybookStyleBox.create(&"slot_moss", 63)
	_sb_mp = StorybookStyleBox.create(&"pill", 64, Color(0.975, 0.935, 0.865, 1.0))
	_sb_mp.edge_color = Color(0.620, 0.455, 0.285, 0.22)
	_sb_mp.rim_color = Color(0.860, 0.770, 0.630, 1.0)
	_sb_mp.draw_shadow = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.connect(refresh_from_state)
		EventsBus.ref.inventory_changed.connect(refresh_from_state)
		EventsBus.ref.skill_changed.connect(_on_skill_changed)
		EventsBus.ref.touch_controls_toggled.connect(_on_touch_toggled)
	if GameStateStore.ref != null:
		_on_touch_toggled(GameStateStore.ref.is_touch_enabled())
	_setup_corner_vines()
	_setup_active_ornaments()
	refresh_from_state()


func _setup_active_ornaments() -> void:
	if _cursor_rect == null:
		_cursor_rect = TextureRect.new()
		_cursor_rect.name = "ActiveCursor"
		_cursor_rect.texture = CURSOR_TEX
		_cursor_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_cursor_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cursor_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_cursor_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_cursor_rect.size = Vector2(9.0, 9.0)
		add_child(_cursor_rect)
	if _star_rect == null:
		_star_rect = TextureRect.new()
		_star_rect.name = "ActiveStar"
		_star_rect.texture = STAR4_TEX
		_star_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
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


func _setup_corner_vines() -> void:
	if get_node_or_null(^"VineBL") == null:
		var v_bl: TextureRect = TextureRect.new()
		v_bl.name = "VineBL"
		v_bl.texture = VINE_BL_TEX
		v_bl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		v_bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v_bl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		v_bl.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		v_bl.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		v_bl.offset_left = -5.0
		v_bl.offset_top = -17.0
		v_bl.offset_right = 15.0
		v_bl.offset_bottom = 3.0
		add_child(v_bl)
	if get_node_or_null(^"VineTR") == null:
		var v_tr: TextureRect = TextureRect.new()
		v_tr.name = "VineTR"
		v_tr.texture = VINE_TR_TEX
		v_tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		v_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		v_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		v_tr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		v_tr.offset_left = -16.0
		v_tr.offset_top = -5.0
		v_tr.offset_right = 4.0
		v_tr.offset_bottom = 15.0
		add_child(v_tr)


func _on_skill_changed(_id: StringName) -> void:
	refresh_from_state()


func _process(_delta: float) -> void:
	var new_cd: float = 0.0
	var new_sec: float = 0.0
	if SceneService.ref != null:
		var player: Node2D = SceneService.ref.get_current_player()
		if player != null and is_instance_valid(player):
			var cd_val: Variant = player.get("fireball_cooldown")
			if cd_val is float:
				new_sec = maxf(0.0, cd_val as float)
				new_cd = clampf(new_sec / MAX_COOLDOWN, 0.0, 1.0)
	if not is_equal_approx(new_cd, _cooldown_ratio):
		_cooldown_ratio = new_cd
		_cooldown_sec = new_sec
		queue_redraw()


func refresh_from_state() -> void:
	if GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	_active_id = gs.active_skill_id
	_mp_cur = gs.mp
	_learned = gs.learned_skills.duplicate()
	# Shrink-to-fit dock width berdasarkan jumlah jurus yang dimiliki (tidak lagi kotak kosong raksasa!)
	var n_vis: int = _visible_skills().size()
	var fit_w: float = clampf(float(maxi(1, n_vis)) * SLOT_STEP + 20.0, 48.0, 156.0)
	custom_minimum_size = Vector2(fit_w, 42.0)
	offset_left = -fit_w * 0.5
	offset_right = fit_w * 0.5
	size.x = fit_w
	queue_redraw()


func _on_touch_toggled(enabled: bool) -> void:
	_touch_offset = enabled
	offset_top = -68.0 if enabled else -48.0
	offset_bottom = -26.0 if enabled else -6.0


func _visible_skills() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for sk: Dictionary in SkillDatabase.SKILLS:
		if _learned.has(sk["id"] as StringName):
			out.append(sk)
			if out.size() >= SLOT_COUNT:
				break
	return out


func _slot_x(idx: int, total: int = SLOT_COUNT) -> float:
	var span_w: float = float(maxi(1, total)) * SLOT_W + float(maxi(0, total - 1)) * (SLOT_STEP - SLOT_W)
	var start_x: float = (size.x - span_w) * 0.5
	return floorf(start_x + float(idx) * SLOT_STEP)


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
	for i: int in vis.size():
		var sx: float = _slot_x(i, vis.size())
		var hit_rect: Rect2 = Rect2(sx - 1.0, 1.0, SLOT_W + 2.0, size.y - 2.0)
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
	if gs.active_archetype_id == &"mist_stalker" and (sk_id == &"venom" or sk_id == &"nova"):
		cost = maxi(1, cost - 1)
	var disc: int = gs.charm_mp_discount()
	if disc > 0:
		cost = maxi(1, cost - disc)
	return maxi(1, cost)


func _draw() -> void:
	draw_style_box(_sb_dock, Rect2(Vector2.ZERO, size))
	var bold_font: Font = get_theme_font(&"font", &"HeadLabel")
	if bold_font == null:
		bold_font = get_theme_default_font()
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
		var sy: float = 5.5 if is_active else 6.5
		var r: Rect2 = Rect2(sx, sy, SLOT_W, SLOT_H)
		draw_style_box(_sb_sel if is_active else _sb, r)

		var tex: Texture2D = ICONS.get(sk_id, LOCK_TEX) as Texture2D
		var ipos: Vector2 = Vector2(
			floorf(r.position.x + (SLOT_W - tex.get_width()) * 0.5),
			floorf(r.position.y + (SLOT_H - tex.get_height()) * 0.5)
		)
		var mod: Color = Color(1.0, 1.0, 1.0, 0.45) if no_mp else Color(1.0, 1.0, 1.0, 1.0)
		draw_texture(tex, ipos, mod)

		if is_active and _cooldown_ratio > 0.02:
			var ch: float = floorf((SLOT_H - 6.0) * _cooldown_ratio)
			draw_rect(Rect2(r.position.x + 3.0, r.position.y + 3.0, SLOT_W - 6.0, ch), Color(0.137, 0.110, 0.102, 0.62))

		# Pil biaya MP Vellum sejajar horizontal tepat di bawah setiap ubin jurus
		var pill_rect: Rect2 = Rect2(sx + 3.0, 28.5, 18.0, 8.5)
		draw_style_box(_sb_mp, pill_rect)
		var cost_text: String = "%d" % mp_cost
		var fsize: int = 7
		var col: Color = Color(0.137, 0.110, 0.102, 1.0) if not no_mp else Color(0.659, 0.161, 0.141, 1.0)
		var tsize: Vector2 = bold_font.get_string_size(cost_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
		var tx: float = pill_rect.position.x + (pill_rect.size.x - tsize.x) * 0.5
		var asc: float = bold_font.get_ascent(fsize)
		var desc: float = bold_font.get_descent(fsize)
		var ty: float = pill_rect.position.y + (pill_rect.size.y + asc - desc) * 0.5 - 0.5
		draw_string(bold_font, Vector2(tx, ty), cost_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)

		if is_active:
			found_active = true
			if _cursor_rect != null:
				_cursor_rect.visible = true
				_cursor_rect.position = Vector2(r.position.x - 4.0, r.position.y + 8.0)
			if _star_rect != null:
				_star_rect.visible = true
				_star_rect.position = Vector2(r.end.x - 5.0, r.position.y - 2.0)
	if not found_active:
		if _cursor_rect != null:
			_cursor_rect.visible = false
		if _star_rect != null:
			_star_rect.visible = false

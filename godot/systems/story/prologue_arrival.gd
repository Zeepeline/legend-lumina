class_name PrologueArrival
extends Node2D
## Pengalaman kedatangan Prolog ke Desa Lumina lewat poros Selatan (rekomendasi final Tim QA):
## - Spawn di tepi utara sungai asli `outlet` (12944, 25328) -> Gerbang Selatan Desa Lumina (12944, 23276).
## - Perjalanan tenang ~2.052 px (~22-26 detik jalan kaki) tanpa teleport, tanpa floating arrow, tanpa combat wajib.
## - Pengungkapan bertahap di kamera top-down 50°:
##   1. Papan kayu in-world `↑ Desa Lumina` di tepi sungai & pertengahan jalur,
##   2. Pagar ladang pertama di tepi jalur utara + DryDayVignette (angin berjalan & gardu pandang kain berkibar),
##   3. Jendela rumah selatan nyata (`HouseArka`) menyala hangat keemasan saat Arka mendekat (< 380 px),
##   4. Warga desa melangkah maju membuka daun Gerbang Selatan saat Arka tiba (< 185 px).

const ARRIVAL_SPAWN_WORLD: Vector2 = Vector2(12944.0, 25328.0)
const SPRING_WORLD_POS: Vector2 = Vector2(12944.0, 25372.0)
const SIGN_START_POS: Vector2 = Vector2(12904.0, 25248.0)
const SIGN_MID_POS: Vector2 = Vector2(12902.0, 24310.0)
const LIT_WINDOW_POS: Vector2 = Vector2(12712.0, 23062.0)
const GATE_POS: Vector2 = Vector2(12944.0, 23278.0)

const PIXEL_FONT: Font = preload("res://assets/art/ui/lumina_pixel.fnt")
const TEX_FENCE_V: Texture2D = preload("res://assets/art/props/prop_wood_fence_v.png")
const PATH_ENEMY_SCENE: String = "res://systems/enemies/enemy_base.tscn"
const PATH_ENEMY_SLIME: String = "res://data/enemies/ember_slime.tres"

## Pagar ladang pertama di kiri-kanan jalur selatan (y = 24040..23740) sebelum DryDayVignette.
const FIRST_FENCES: Array[Array] = [
	[12896.0, 24020.0, -0.04], [12994.0, 23980.0, 0.05],
	[12892.0, 23910.0, 0.03], [12996.0, 23870.0, -0.03],
	[12896.0, 23800.0, -0.02], [12992.0, 23760.0, 0.02],
]


class _WoodenArrowSign extends Node2D:
	const BOARD_POLY: PackedVector2Array = [
		Vector2(0.0, -32.0), Vector2(12.0, -23.0), Vector2(12.0, -13.0),
		Vector2(-12.0, -13.0), Vector2(-12.0, -23.0),
	]
	const BOARD_OUTLINE: PackedVector2Array = [
		Vector2(0.0, -32.0), Vector2(12.0, -23.0), Vector2(12.0, -13.0),
		Vector2(-12.0, -13.0), Vector2(-12.0, -23.0), Vector2(0.0, -32.0),
	]

	var label_text: String = "Desa Lumina"

	func _ready() -> void:
		var lbl: Label = Label.new()
		lbl.text = label_text
		lbl.add_theme_font_override(&"font", PIXEL_FONT)
		lbl.add_theme_font_size_override(&"font_size", 10)
		lbl.add_theme_color_override(&"font_color", Color(0.98, 0.94, 0.82, 1.0))
		lbl.add_theme_color_override(&"font_shadow_color", Color(0.16, 0.10, 0.06, 0.95))
		lbl.add_theme_constant_override(&"shadow_offset_x", 1)
		lbl.add_theme_constant_override(&"shadow_offset_y", 1)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.position = Vector2(-46.0, -44.0)
		lbl.size = Vector2(92.0, 14.0)
		lbl.z_index = 2
		add_child(lbl)

	func _draw() -> void:
		draw_circle(Vector2(0.0, 1.0), 6.0, Color(0.10, 0.12, 0.08, 0.35))
		var post_col: Color = Color(0.40, 0.28, 0.17, 1.0)
		var out_col: Color = Color(0.18, 0.12, 0.07, 1.0)
		draw_rect(Rect2(-2.0, -26.0, 4.0, 27.0), post_col)
		draw_rect(Rect2(-2.0, -26.0, 4.0, 27.0), out_col, false, 1.0)
		# Papan kayu dengan ujung panah menunjuk ke UTARA (atas, arah Desa Lumina)
		draw_colored_polygon(BOARD_POLY, Color(0.56, 0.41, 0.25, 1.0))
		draw_line(Vector2(-10.0, -22.0), Vector2(0.0, -30.0), Color(0.68, 0.52, 0.34, 1.0), 1.0)
		draw_polyline(BOARD_OUTLINE, out_col, 1.2)


class _LitWindowBeacon extends Node2D:
	var glow_alpha: float = 0.0

	func _draw() -> void:
		if glow_alpha <= 0.01:
			return
		var warm_outer: Color = Color(1.0, 0.80, 0.42, glow_alpha * 0.24)
		var warm_inner: Color = Color(1.0, 0.88, 0.58, glow_alpha * 0.56)
		var pane_col: Color = Color(1.0, 0.92, 0.68, glow_alpha * 0.92)
		draw_circle(Vector2(0.0, 10.0), 34.0, warm_outer)
		draw_circle(Vector2(0.0, 4.0), 18.0, warm_inner)
		draw_rect(Rect2(-6.0, -5.0, 12.0, 10.0), pane_col)
		draw_line(Vector2(0.0, -5.0), Vector2(0.0, 5.0), Color(0.32, 0.21, 0.12, glow_alpha), 1.0)
		draw_line(Vector2(-6.0, 0.0), Vector2(6.0, 0.0), Color(0.32, 0.21, 0.12, glow_alpha), 1.0)


class _SouthGateVisual extends Node2D:
	var open_ratio: float = 0.0

	func _draw() -> void:
		var post_col: Color = Color(0.42, 0.29, 0.18, 1.0)
		var wood_col: Color = Color(0.54, 0.39, 0.24, 1.0)
		var out_col: Color = Color(0.18, 0.12, 0.08, 1.0)
		# Dua tiang gerbang kiri & kanan jalan selatan
		for px: float in [-32.0, 24.0]:
			draw_rect(Rect2(px, -14.0, 8.0, 20.0), post_col)
			draw_rect(Rect2(px, -14.0, 8.0, 20.0), out_col, false, 1.2)
		# Dua daun gerbang horizontal yang mengayun terbuka ke dalam desa (utara)
		var swing_y: float = open_ratio * 20.0
		var leaf_w: float = 24.0 * (1.0 - open_ratio * 0.65)
		var leaf_h: float = lerpf(7.0, 16.0, open_ratio)
		# Daun kiri
		draw_rect(Rect2(-24.0, -4.0 - swing_y, leaf_w, leaf_h), wood_col)
		draw_rect(Rect2(-24.0, -4.0 - swing_y, leaf_w, leaf_h), out_col, false, 1.0)
		# Daun kanan
		draw_rect(Rect2(24.0 - leaf_w, -4.0 - swing_y, leaf_w, leaf_h), wood_col)
		draw_rect(Rect2(24.0 - leaf_w, -4.0 - swing_y, leaf_w, leaf_h), out_col, false, 1.0)


var _window_beacon: _LitWindowBeacon = null
var _gate_visual: _SouthGateVisual = null
var _gate_blocker: CollisionShape2D = null
var _keeper_root: Node2D = null
var _keeper_rig: PixelKitRig = null

var _gate_opened: bool = false
var _gate_open_t: float = 0.0
var _window_t: float = 0.0
var _ambush_spawned: bool = false
var _ambush_enemies: Array[Node2D] = []
var _keeper_bubble: NpcChatBubble = null


func _ready() -> void:
	name = "PrologueArrival"
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_inworld_signs()
	_build_first_fences()
	_build_lit_window()
	_build_south_gate_and_keeper()
	if EventsBus.ref != null and not EventsBus.ref.quest_updated.is_connected(_on_story_changed):
		EventsBus.ref.quest_updated.connect(_on_story_changed)
	_on_story_changed()


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.quest_updated.is_connected(_on_story_changed):
		EventsBus.ref.quest_updated.disconnect(_on_story_changed)


func _on_story_changed() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var stage: int = gs.story_stage if gs != null else 0
	if stage < 3:
		var gate_saved: bool = gs != null and bool(gs.flags.get("prolog_gate_saved", false))
		if not gate_saved and (not is_processing() or stage == 0):
			_gate_opened = false
			_gate_open_t = 0.0
			_window_t = 0.0
			_ambush_spawned = false
			_ambush_enemies.clear()
			if _keeper_root != null:
				_keeper_root.position = Vector2(-22.0, -18.0)
		set_process(true)
	else:
		_finalize_completed_prolog()


func _finalize_completed_prolog() -> void:
	_gate_open_t = 1.0
	_window_t = 0.0
	if _gate_visual != null:
		if not is_equal_approx(_gate_visual.open_ratio, 1.0):
			_gate_visual.open_ratio = 1.0
			_gate_visual.queue_redraw()
	if _gate_blocker != null:
		_gate_blocker.disabled = true
	if _keeper_root != null:
		_keeper_root.visible = false
	if _window_beacon != null:
		if not is_equal_approx(_window_beacon.glow_alpha, 0.0):
			_window_beacon.glow_alpha = 0.0
			_window_beacon.queue_redraw()
	var gate_done: bool = _gate_visual == null or _gate_visual.open_ratio >= 1.0
	var beacon_done: bool = _window_beacon == null or _window_beacon.glow_alpha <= 0.001
	if gate_done and beacon_done:
		set_process(false)


func _build_inworld_signs() -> void:
	var sign_specs: Array[Dictionary] = [
		{
			"pos": SIGN_START_POS,
			"title": "Papan Tepi Sungai",
			"lines": PackedStringArray([
				"Desa Lumina - Ikuti jalan tanah ke arah utara. Hati-hati bila arus Sungai Senja sedang naik.",
				"Di tepi papan ada goresan arang samar: 'Gerobak pasokan harap melapor di gerbang sebelum senja.'",
			]),
		},
		{
			"pos": SIGN_MID_POS,
			"title": "Papan Batas Ladang",
			"lines": PackedStringArray([
				"Batas Selatan Desa Lumina - Sebentar lagi sampai. Kedai Daun Emas buka untuk warga dan pengelana.",
				"Dari balik pepohonan utara, bau asap tungku kayu kering mulai tercium tipis terbawa angin.",
			]),
		},
	]
	for idx: int in sign_specs.size():
		var spec: Dictionary = sign_specs[idx]
		var sign_node: _WoodenArrowSign = _WoodenArrowSign.new()
		sign_node.name = "DesaLuminaSign%d" % idx
		sign_node.position = spec["pos"] as Vector2
		sign_node.label_text = "Desa Lumina"
		add_child(sign_node)

		var area: ReadableProp = ReadableProp.new()
		area.name = "ReadableProp"
		area.board_id = StringName("sign_prologue_desa_%d" % idx)
		area.title_key = str(spec["title"])
		area.is_notice_board = false
		area.line_keys = spec["lines"] as PackedStringArray
		var col: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = 24.0
		col.shape = sh
		area.add_child(col)
		sign_node.add_child(area)


func _build_first_fences() -> void:
	for i: int in FIRST_FENCES.size():
		var spec: Array = FIRST_FENCES[i]
		var body: StaticBody2D = StaticBody2D.new()
		body.name = "ArrivalFirstFence%d" % i
		body.position = Vector2(float(spec[0]), float(spec[1]))
		body.collision_mask = 0
		var spr: Sprite2D = Sprite2D.new()
		spr.texture = TEX_FENCE_V
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.rotation = float(spec[2])
		spr.offset = Vector2(0.0, -float(TEX_FENCE_V.get_height()) * 0.45)
		body.add_child(spr)
		var col: CollisionShape2D = CollisionShape2D.new()
		var sh: RectangleShape2D = RectangleShape2D.new()
		sh.size = Vector2(18.0, 8.0)
		col.shape = sh
		col.position = Vector2(0.0, -3.0)
		body.add_child(col)
		add_child(body)


func _build_lit_window() -> void:
	_window_beacon = _LitWindowBeacon.new()
	_window_beacon.name = "ArrivalLitWindow"
	_window_beacon.position = LIT_WINDOW_POS
	_window_beacon.z_index = 6
	add_child(_window_beacon)


func _build_south_gate_and_keeper() -> void:
	var gate_root: Node2D = Node2D.new()
	gate_root.name = "SouthArrivalGate"
	gate_root.position = GATE_POS
	gate_root.y_sort_enabled = true
	add_child(gate_root)

	_gate_visual = _SouthGateVisual.new()
	_gate_visual.name = "GateVisual"
	gate_root.add_child(_gate_visual)

	var body: StaticBody2D = StaticBody2D.new()
	body.name = "GateBlockBody"
	body.collision_mask = 0
	_gate_blocker = CollisionShape2D.new()
	var sh: RectangleShape2D = RectangleShape2D.new()
	sh.size = Vector2(54.0, 10.0)
	_gate_blocker.shape = sh
	_gate_blocker.position = Vector2(0.0, 0.0)
	body.add_child(_gate_blocker)
	gate_root.add_child(body)

	_keeper_root = Node2D.new()
	_keeper_root.name = "GateOpeningVillager"
	_keeper_root.position = Vector2(-22.0, -18.0)
	gate_root.add_child(_keeper_root)

	_keeper_rig = PixelKitRig.new()
	_keeper_rig.name = "Rig"
	_keeper_rig.skin = "farmer_v7"
	_keeper_root.add_child(_keeper_rig)
	_keeper_rig.face_dir("S")
	_keeper_rig.play("idle")


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var dt: float = clampf(delta, 0.0, 0.1)
	var gs: GameStateStore = GameStateStore.ref
	var prolog_step: int = int(gs.flags.get("prolog_step", 0)) if gs != null else 0
	var is_prolog_phase: bool = gs != null and (gs.story_stage == 1 or gs.story_stage == 2)
	var can_open_gate: bool = gs != null and gs.story_stage == 2 and prolog_step >= 3

	if not is_prolog_phase:
		if gs != null and gs.story_stage >= 3:
			_finalize_completed_prolog()
			return
		if _gate_visual != null and not is_equal_approx(_gate_visual.open_ratio, 1.0):
			_gate_visual.open_ratio = 1.0
			_gate_visual.queue_redraw()
		if _gate_blocker != null:
			_gate_blocker.disabled = true
		if _keeper_root != null:
			_keeper_root.visible = false
		if _window_beacon != null and not is_equal_approx(_window_beacon.glow_alpha, 0.0):
			_window_beacon.glow_alpha = 0.0
			_window_beacon.queue_redraw()
		return

	if _keeper_root != null:
		_keeper_root.visible = true
	var player: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D if get_tree() != null else null
	if player == null:
		return
	var dist_gate: float = player.global_position.distance_to(GATE_POS)

	# Jendela rumah selatan nyata menyala hangat saat Arka mendekat (< 380 px)
	var target_win: float = 1.0 if (can_open_gate and dist_gate < 380.0) else 0.0
	_window_t = lerpf(_window_t, target_win, clampf(dt * 2.5, 0.0, 1.0))
	if absf(_window_t - target_win) <= 0.0005:
		_window_t = target_win
	if _window_beacon != null and not is_equal_approx(_window_beacon.glow_alpha, _window_t):
		_window_beacon.glow_alpha = _window_t
		_window_beacon.queue_redraw()

	# Ambush aksi Prolog di depan Gerbang Selatan: 2 slime mencegat warga penjaga gerbang!
	var gate_saved: bool = bool(gs.flags.get("prolog_gate_saved", false))
	if can_open_gate and not gate_saved:
		if not _ambush_spawned and dist_gate < 260.0:
			_spawn_gate_ambush()
		elif _ambush_spawned:
			var alive_cnt: int = _count_alive_ambush()
			if alive_cnt <= 0:
				gs.flags["prolog_gate_saved"] = true
				gate_saved = true
				_gate_opened = true
				if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
					AudioService.ref.play_sfx_id(&"door_open", &"SFX", -4.0)
				_keeper_say("Syukurlah, makasih! Basah begitu, ayo masuk ke kedai Bu Rina!", &"heart", 4.0)

	# Gerbang terbuka begitu tutorial sungai & penyelamatan gerbang selesai
	if can_open_gate and gate_saved and not _gate_opened and dist_gate < 185.0:
		_gate_opened = true
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"door_open", &"SFX", -4.0)
		_keeper_say("Ayo masuk! Tungku kedai Bu Rina masih hangat.", &"tea", 3.2)
	if _gate_opened and can_open_gate:
		_gate_open_t = minf(1.0, _gate_open_t + dt * 1.6)
		if _gate_blocker != null and _gate_open_t >= 0.45:
			_gate_blocker.disabled = true
		if _keeper_root != null and _keeper_rig != null:
			var target_kpos: Vector2 = Vector2(-34.0, -30.0)
			_keeper_root.position = _keeper_root.position.move_toward(target_kpos, 32.0 * dt)
			if _keeper_root.position.distance_to(target_kpos) > 2.0:
				_keeper_rig.face_dir("NW")
				_keeper_rig.play("walk")
			else:
				_keeper_rig.face_dir("S")
				_keeper_rig.play("idle")
	elif _gate_blocker != null:
		_gate_blocker.disabled = false

	var desired_open: float = _gate_open_t if can_open_gate else 0.0
	if _gate_visual != null and not is_equal_approx(_gate_visual.open_ratio, desired_open):
		_gate_visual.open_ratio = desired_open
		_gate_visual.queue_redraw()


func _spawn_gate_ambush() -> void:
	_ambush_spawned = true
	_ambush_enemies.clear()
	var enemy_ps: PackedScene = ResourceLoader.load(PATH_ENEMY_SCENE) as PackedScene
	var base_data: EnemyData = ResourceLoader.load(PATH_ENEMY_SLIME) as EnemyData
	if enemy_ps == null or base_data == null:
		if GameStateStore.ref != null:
			GameStateStore.ref.flags["prolog_gate_saved"] = true
		return
	var parent_n: Node = get_parent() if get_parent() != null else self
	var offsets: Array[Vector2] = [Vector2(-26.0, 38.0), Vector2(28.0, 44.0)]
	for i: int in offsets.size():
		var ed: EnemyData = base_data.duplicate() as EnemyData
		if ed == null:
			continue
		ed.max_hp = 18
		ed.attack = 6
		ed.defense = 1
		ed.move_speed = 42.0
		ed.exp_reward = 10
		ed.gold_min = 3
		ed.gold_max = 6
		var en: Node2D = enemy_ps.instantiate() as Node2D
		en.name = "PrologGateSlime_%d" % i
		en.position = GATE_POS + offsets[i]
		en.set("data", ed)
		en.set_meta(&"prolog_gate_slime", true)
		parent_n.add_child(en, true)
		_ambush_enemies.append(en)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"bush_cut")
	_keeper_say("Tolong! Gerbang dicegat dua slime!", &"alert", 3.6)


func _count_alive_ambush() -> int:
	var alive: int = 0
	for en: Node2D in _ambush_enemies:
		if not is_instance_valid(en) or en.is_queued_for_deletion():
			continue
		var hp_v: Variant = en.get("hp")
		if hp_v == null or int(hp_v) > 0:
			alive += 1
	return alive


func _keeper_say(txt: String, emote: StringName = &"", dur: float = 3.0) -> void:
	if _keeper_root == null or not is_instance_valid(_keeper_root) or DisplayServer.get_name() == "headless":
		return
	if _keeper_bubble == null or not is_instance_valid(_keeper_bubble):
		_keeper_bubble = NpcChatBubble.new()
		_keeper_bubble.name = "KeeperBubble"
		_keeper_root.add_child(_keeper_bubble)
	_keeper_bubble.position = Vector2(0.0, -34.0)
	_keeper_bubble.show_message(txt, emote, dur)

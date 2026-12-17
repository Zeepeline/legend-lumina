class_name BiomeForageNode
extends Node2D
## Bahan alam liar khas bioma Benua Lumina yang dapat dipetik/diambil pemain (`[E]`).
## Menggunakan sprite Aseprite asli (20x18, YSort z_index = 0), persistent cooldown di GameStateStore,
## burst partikel ringan pixel-snapped, serta tidur 0% CPU saat habis dipetik atau di Mode Hemat.

const REGEN_SECONDS: float = 150.0
const BURST_MAX_LIFE: float = 0.42
const TIME_ROLLOVER_SEC: float = 3800.0

const FORAGE_SPECS: Dictionary = {
	&"wild_berry": {
		"name": "Beri Liar Hutan",
		"verb": "Petik",
		"tex": "res://assets/art/nature/forage_wild_berry.png",
		"col": Color(0.92, 0.24, 0.36, 1.0),
		"spark": Color(1.0, 0.78, 0.84, 1.0),
	},
	&"forest_mushroom": {
		"name": "Jamur Rimba",
		"verb": "Petik",
		"tex": "res://assets/art/nature/forage_forest_mushroom.png",
		"col": Color(0.84, 0.50, 0.26, 1.0),
		"spark": Color(0.98, 0.90, 0.72, 1.0),
	},
	&"river_mint": {
		"name": "Daun Mint Sungai",
		"verb": "Petik",
		"tex": "res://assets/art/nature/forage_river_mint.png",
		"col": Color(0.28, 0.76, 0.46, 1.0),
		"spark": Color(0.62, 0.94, 1.0, 1.0),
	},
	&"pine_cone_nut": {
		"name": "Biji Pinus Dataran",
		"verb": "Ambil",
		"tex": "res://assets/art/nature/forage_pine_cone_nut.png",
		"col": Color(0.76, 0.50, 0.24, 1.0),
		"spark": Color(0.96, 0.80, 0.46, 1.0),
	},
	&"coastal_clam": {
		"name": "Kerang Pesisir",
		"verb": "Ambil",
		"tex": "res://assets/art/nature/forage_coastal_clam.png",
		"col": Color(0.92, 0.84, 0.76, 1.0),
		"spark": Color(0.76, 0.94, 1.0, 1.0),
	},
}

static var _tex_cache: Dictionary = {}

@export var forage_id: StringName = &"wild_berry"
@export var node_id: String = ""

var _harvested: bool = false
var _cooldown: float = 0.0
var _phase: float = 0.0
var _time: float = 0.0
var _redraw_acc: float = 0.0
var _sparkle_visible: bool = false
var _sprite: Sprite2D = null
var _shadow: Polygon2D = null
var _interact: Interactable = null
var _regen_timer: Timer = null
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _on_screen: bool = true
var _b_pos: PackedVector2Array = PackedVector2Array()
var _b_vel: PackedVector2Array = PackedVector2Array()
var _b_life: PackedFloat32Array = PackedFloat32Array()
var _b_col: PackedColorArray = PackedColorArray()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


static func item_for_biome(biome: StringName, roll: float) -> StringName:
	match biome:
		&"coastal":
			return &"coastal_clam"
		&"woodland":
			return &"forest_mushroom" if roll < 0.80 else &"wild_berry"
		&"flower_meadow":
			return &"wild_berry" if roll < 0.76 else &"river_mint"
		&"autumn_woods":
			return &"wild_berry" if roll < 0.55 else &"forest_mushroom"
		&"pine_highlands":
			return &"pine_cone_nut" if roll < 0.70 else &"forest_mushroom"
		&"golden_steppe":
			return &"pine_cone_nut" if roll < 0.65 else &"wild_berry"
		&"river_valley":
			return &"river_mint" if roll < 0.80 else &"wild_berry"
		&"wetland":
			return &"river_mint" if roll < 0.74 else &"forest_mushroom"
		_:
			return &"wild_berry" if roll < 0.72 else &"river_mint"


static func _load_forage_texture(item_id: StringName) -> Texture2D:
	if _tex_cache.has(item_id):
		return _tex_cache[item_id] as Texture2D
	var spec: Dictionary = FORAGE_SPECS.get(item_id, FORAGE_SPECS[&"wild_berry"]) as Dictionary
	var path: String = str(spec["tex"])
	var tex: Texture2D = ResourceLoader.load(path) as Texture2D if ResourceLoader.exists(path) else null
	_tex_cache[item_id] = tex
	return tex


func configure(p_node_id: String, p_item_id: StringName, seed_val: int = 0) -> void:
	node_id = p_node_id
	forage_id = p_item_id if FORAGE_SPECS.has(p_item_id) else &"wild_berry"
	_rng.seed = seed_val if seed_val != 0 else absi(p_node_id.hash()) + 409
	_phase = _rng.randf_range(0.0, TAU)
	if is_node_ready():
		_apply_spec()
		_restore_cooldown()


func is_harvested() -> bool:
	return _harvested


func get_item_id() -> StringName:
	return forage_id


func _init() -> void:
	material = NightLightFx.unshaded_material()


func _ready() -> void:
	z_index = 0
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	material = NightLightFx.unshaded_material()
	add_to_group(&"biome_forage_nodes")
	_build_nodes()
	if DisplayServer.get_name() != "headless" and _vis_notifier != null:
		_on_screen = _vis_notifier.is_on_screen()
	else:
		_on_screen = true
	_apply_spec()
	_restore_cooldown()
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_refresh_process_state()


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
	if _vis_notifier != null and is_instance_valid(_vis_notifier):
		if _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.disconnect(_on_screen_entered)
		if _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.disconnect(_on_screen_exited)


func _on_screen_entered() -> void:
	_on_screen = true
	_refresh_process_state()


func _on_screen_exited() -> void:
	if DisplayServer.get_name() != "headless":
		_on_screen = false
	if not _on_screen and _sparkle_visible:
		_sparkle_visible = false
		queue_redraw()
	_refresh_process_state()


func _on_quality_changed(high: bool) -> void:
	if not high and _sparkle_visible:
		_sparkle_visible = false
		queue_redraw()
	_refresh_process_state()


func _build_nodes() -> void:
	_shadow = Polygon2D.new()
	_shadow.name = "Shadow"
	_shadow.z_index = -1
	_shadow.color = Color(0.04, 0.06, 0.05, 0.26)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 10:
		var ang: float = (float(i) / 10.0) * TAU
		pts.append(Vector2(cos(ang) * 7.5, sin(ang) * 3.0))
	_shadow.polygon = pts
	add_child(_shadow)

	_sprite = Sprite2D.new()
	_sprite.name = "ForageSprite"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.offset = Vector2(0.0, -7.0)
	_sprite.show_behind_parent = true
	add_child(_sprite)

	_interact = Interactable.new()
	_interact.name = "Interactable"
	_interact.collision_layer = 64
	_interact.collision_mask = 0
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 20.0
	cs.shape = sh
	cs.position = Vector2(0.0, -5.0)
	_interact.add_child(cs)
	_interact.interacted.connect(_on_interacted)
	add_child(_interact)

	_regen_timer = Timer.new()
	_regen_timer.name = "RegenTimer"
	_regen_timer.wait_time = 1.0
	_regen_timer.one_shot = false
	_regen_timer.timeout.connect(_on_regen_timer_timeout)
	add_child(_regen_timer)

	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "ScreenNotifier"
	_vis_notifier.rect = Rect2(-24.0, -24.0, 48.0, 32.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)


func _apply_spec() -> void:
	if _sprite != null:
		_sprite.texture = _load_forage_texture(forage_id)
	_sync_prompt()


func _sync_prompt() -> void:
	if _interact == null:
		return
	var spec: Dictionary = FORAGE_SPECS.get(forage_id, FORAGE_SPECS[&"wild_berry"]) as Dictionary
	var display_nm: String = ItemDatabase.display_name(forage_id)
	if display_nm == String(forage_id) or display_nm.is_empty():
		display_nm = str(spec["name"])
	if _harvested:
		_interact.dynamic_prompt = "[E] %s Sedang Tumbuh..." % display_nm
	else:
		_interact.dynamic_prompt = "[E] %s · %s" % [str(spec["verb"]), display_nm]


func _restore_cooldown() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or node_id.is_empty():
		_set_harvested_visual(false)
		return
	var rem: float = gs.get_world_cooldown_remaining(node_id)
	if rem > 0.0:
		_cooldown = rem
		_set_harvested_visual(true)
	else:
		_cooldown = 0.0
		_set_harvested_visual(false)


func _set_harvested_visual(is_done: bool) -> void:
	_harvested = is_done
	if is_done:
		_sparkle_visible = false
	if _sprite != null:
		if is_done:
			_sprite.modulate = Color(0.62, 0.66, 0.60, 0.42)
			_sprite.scale = Vector2(0.76, 0.70)
		else:
			_sprite.modulate = Color.WHITE
			_sprite.scale = Vector2.ONE
	if _shadow != null:
		_shadow.modulate.a = 0.45 if is_done else 1.0
	if _regen_timer != null:
		if is_done:
			if _regen_timer.is_inside_tree() and _regen_timer.is_stopped():
				_regen_timer.start()
		else:
			_regen_timer.stop()
	_sync_prompt()
	_refresh_process_state()
	queue_redraw()


func _refresh_process_state() -> void:
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	var screen_ok: bool = _on_screen if DisplayServer.get_name() != "headless" else true
	var need_tick: bool = (not _b_life.is_empty()) or (not _harvested and high and screen_ok)
	set_process(need_tick)


func _on_regen_timer_timeout() -> void:
	if not _harvested:
		if _regen_timer != null:
			_regen_timer.stop()
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and not node_id.is_empty():
		_cooldown = gs.get_world_cooldown_remaining(node_id)
	else:
		var step: float = _regen_timer.wait_time if _regen_timer != null else 1.0
		_cooldown = maxf(0.0, _cooldown - step)
	if _cooldown <= 0.0:
		_cooldown = 0.0
		_set_harvested_visual(false)


func _is_near_camera(margin: float = 48.0) -> bool:
	var vp: Viewport = get_viewport()
	if vp == null:
		return true
	var cam: Camera2D = vp.get_camera_2d()
	if cam == null or cam.zoom.x <= 0.0 or cam.zoom.y <= 0.0:
		return true
	var half: Vector2 = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(margin, margin)
	var delta_p: Vector2 = (global_position - cam.get_screen_center_position()).abs()
	return delta_p.x <= half.x and delta_p.y <= half.y


func _on_interacted(_by: Node) -> void:
	if (DialogueBox.ref != null and DialogueBox.ref.is_open()) or (get_tree() != null and get_tree().paused):
		return
	var spec: Dictionary = FORAGE_SPECS.get(forage_id, FORAGE_SPECS[&"wild_berry"]) as Dictionary
	var display_nm: String = ItemDatabase.display_name(forage_id)
	if display_nm == String(forage_id) or display_nm.is_empty():
		display_nm = str(spec["name"])
	if _harvested:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("%s baru saja dipetik, tunggu tumbuh kembali." % display_nm)
		return

	var qty: int = 2 if _rng.randf() < 0.25 else 1
	var gs: GameStateStore = GameStateStore.ref
	var levels_gained: int = 0
	if gs != null:
		gs.add_item(forage_id, qty)
		levels_gained = gs.grant_rewards(5, 0)
		if not node_id.is_empty():
			gs.set_world_cooldown(node_id, REGEN_SECONDS)
	_cooldown = REGEN_SECONDS

	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"pickup", &"SFX", -7.0, _rng.randf_range(0.96, 1.12))
		if levels_gained > 0:
			AudioService.ref.play_sfx_id(&"level_up")

	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit("+%d %s (+5 EXP)" % [qty, display_nm])
		if levels_gained > 0 and gs != null:
			EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)

	_spawn_burst(spec["col"] as Color, spec["spark"] as Color)
	_set_harvested_visual(true)


func _spawn_burst(col_a: Color, col_b: Color) -> void:
	_b_pos.resize(6)
	_b_vel.resize(6)
	_b_life.resize(6)
	_b_col.resize(6)
	for i: int in 6:
		var ang: float = -PI * 0.85 + float(i) * (PI * 0.70 / 5.0) + _rng.randf_range(-0.18, 0.18)
		var spd: float = _rng.randf_range(18.0, 34.0)
		_b_pos[i] = Vector2(_rng.randf_range(-4.0, 4.0), -6.0)
		_b_vel[i] = Vector2(cos(ang) * spd, sin(ang) * spd - 8.0)
		_b_life[i] = BURST_MAX_LIFE
		_b_col[i] = col_a if (i % 2 == 0) else col_b
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var dt: float = minf(delta, 0.05)
	_time = fmod(_time + delta, TIME_ROLLOVER_SEC)
	if not _b_life.is_empty():
		var i: int = _b_life.size() - 1
		while i >= 0:
			var lf: float = _b_life[i] - dt
			if lf > 0.0:
				var vel: Vector2 = _b_vel[i]
				vel.y += 72.0 * dt
				_b_vel[i] = vel
				_b_pos[i] = _b_pos[i] + vel * dt
				_b_life[i] = lf
			else:
				var last: int = _b_life.size() - 1
				if i != last:
					_b_pos[i] = _b_pos[last]
					_b_vel[i] = _b_vel[last]
					_b_life[i] = _b_life[last]
					_b_col[i] = _b_col[last]
				_b_pos.resize(last)
				_b_vel.resize(last)
				_b_life.resize(last)
				_b_col.resize(last)
			i -= 1
		queue_redraw()
		if _b_life.is_empty():
			_refresh_process_state()
		return
	if _harvested:
		_refresh_process_state()
		return
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if not high:
		if _sparkle_visible:
			_sparkle_visible = false
			queue_redraw()
		set_process(false)
		return
	_redraw_acc += dt
	if _redraw_acc >= 0.12:
		_redraw_acc = 0.0
		if not _is_near_camera(48.0):
			return
		var cyc: float = fposmod(_time + _phase, 3.8)
		if cyc < 1.1:
			_sparkle_visible = true
			queue_redraw()
		elif _sparkle_visible:
			_sparkle_visible = false
			queue_redraw()


func _draw() -> void:
	# Burst partikel petik
	for i: int in _b_life.size():
		var p: Vector2 = _b_pos[i].round()
		var ratio: float = clampf(_b_life[i] / BURST_MAX_LIFE, 0.0, 1.0)
		var c: Color = _b_col[i]
		draw_rect(Rect2(p, Vector2(2.0, 2.0)), Color(c.r, c.g, c.b, ratio))

	# Kilau alami sangat lembut (1x1 px) berkedip sesekali agar mudah dikenali mata tanpa norak
	if _harvested:
		return
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if not high:
		return
	var cyc: float = fposmod(_time + _phase, 3.8)
	if cyc >= 1.1:
		return
	var env: float = sin((cyc / 1.1) * PI)
	var a: float = env * env * 0.82
	if a < 0.08:
		return
	var spec: Dictionary = FORAGE_SPECS.get(forage_id, FORAGE_SPECS[&"wild_berry"]) as Dictionary
	var sc: Color = spec["spark"] as Color
	var sx: float = roundf(cos(_phase * 2.1) * 4.5)
	var sy: float = roundf(-9.0 - sin(cyc * PI) * 2.0)
	draw_rect(Rect2(sx - 1.0, sy, 3.0, 1.0), Color(sc.r, sc.g, sc.b, a * 0.35))
	draw_rect(Rect2(sx, sy - 1.0, 1.0, 3.0), Color(sc.r, sc.g, sc.b, a * 0.35))
	draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 0.99, 0.95, a))

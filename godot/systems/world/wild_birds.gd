class_name WildBirds
extends Node2D
## Burung liar satu wilayah: mematuk, melompat, kabur saat MC mendekat atau pohon ditebang, lalu kembali.
## Hanya keluar saat siang cerah. Satu node menggerakkan semua burung, dan burung di luar layar diam.

enum Mode { RESTING, FLEEING, AWAY, RETURNING }

const SHEET: Texture2D = preload("res://assets/art/nature/wild_birds.png")
const COLUMNS: int = 6
const ROWS: int = 8
const SHADOW_ROW: int = 5
const CHAIN_STARTLE_RADIUS: float = 56.0
const CHAIN_STARTLE_RADIUS_SQ: float = CHAIN_STARTLE_RADIUS * CHAIN_STARTLE_RADIUS
const FRAME_IDLE: int = 0
const FRAME_HOP: int = 1
const FRAME_PECK: int = 2
const FLAP: Array[int] = [3, 4, 5, 4]
const TICK: float = 1.0 / 30.0
const CONDITION_POLL: float = 0.5
const VIEW_MARGIN: float = 48.0
const GONE_HEIGHT: float = 120.0
const SAFE_RETURN_DISTANCE: float = 110.0
const SAFE_RETURN_DIST_SQ: float = SAFE_RETURN_DISTANCE * SAFE_RETURN_DISTANCE
const FAST_PLAYER_SPEED_SQ: float = 105.0 * 105.0
const RETURN_SECONDS: float = 1.7
const FLYING_Z: int = 8
const GROUP: StringName = &"wild_birds"


class Bird:
	extends Node2D
	var index: int = 0
	var species: int = 0
	var species_name: String = ""
	var home: Vector2 = Vector2.ZERO
	var perch: float = 0.0
	var mode: int = Mode.RESTING
	var lift: float = 0.0
	var dir: Vector2 = Vector2.RIGHT
	var timer: float = 0.0
	var clock: float = 0.0
	var pecks: int = 0
	var from: Vector2 = Vector2.ZERO
	var group_key: Vector2i = Vector2i(999999, 999999)
	var body: Sprite2D = null
	var shadow: Sprite2D = null


var _birds: Array[Bird] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _region_id: StringName = &""
var _out: bool = true
var _hush_level: int = 0
var _tick_acc: float = 0.0
var _poll_acc: float = 0.0
var _last_flap_sfx_ms: int = 0


## Usir burung di sekitar titik global, misalnya saat pohon ditebang.
static func scare_near(tree: SceneTree, global_pos: Vector2, radius: float) -> void:
	if tree == null:
		return
	for node: Node in tree.get_nodes_in_group(GROUP):
		(node as WildBirds).scare(global_pos, radius)


static func _first_sentence(raw: String) -> String:
	var clean: String = raw.strip_edges().replace(String.chr(0x2013), "-").replace(String.chr(0x2014), "-")
	if clean.is_empty():
		return ""
	var cut: int = clean.find(". ")
	return clean.substr(0, cut + 1) if cut >= 0 else clean


func configure(region_id: StringName) -> void:
	_region_id = region_id
	_rng.seed = absi(String(region_id).hash()) + 73
	var kinds: Dictionary = WildBirdDatabase.SPOTS.get(region_id, {})
	for species: int in kinds:
		for spot: Array in kinds[species]:
			_add_bird(species, Vector2(spot[0], spot[1]), float(spot[2]))


func get_region_id() -> StringName:
	return _region_id


func is_story_hushed() -> bool:
	return _hush_level > 0


func get_species_in_region() -> Array[int]:
	return WildBirdDatabase.species_in_region(_region_id)


func get_species_name(species: int) -> String:
	return WildBirdDatabase.species_name(species)


func get_species_note(species: int) -> String:
	return WildBirdDatabase.species_note(species)


## Catatan suasana burung per wilayah, termasuk firasat senyap Hutan & Desa Lumina di Bab 1B.
func get_region_ecology_note() -> String:
	if _hush_level > 0 and _region_id == &"forest":
		return "Kepodang Hutan mendadak senyap di tajuk Hutan Lumina - pertanda ada gangguan mendekat dari arah selatan."
	if _hush_level > 0 and _region_id == &"village":
		return "Kawanan Pipit Sawah di Desa Lumina ikut meredup dan gelisah menjelang malam."
	return WildBirdDatabase.region_note(_region_id)


func _ready() -> void:
	y_sort_enabled = true
	add_to_group(GROUP)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	refresh_conditions(true)


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_quality_changed(_high: bool) -> void:
	refresh_conditions(true)


## Tambah burung liar dinamis milik sel Benua tertentu (dibersihkan otomatis saat sel unload).
func add_bird_in_group(group_key: Vector2i, species: int, home: Vector2, perch: float = 0.0) -> void:
	var bird: Bird = _add_bird(species, home, perch)
	bird.group_key = group_key
	if not _bird_allowed_out(bird):
		_vanish(bird)


func remove_bird_group(group_key: Vector2i) -> void:
	for i: int in range(_birds.size() - 1, -1, -1):
		var b: Bird = _birds[i]
		if b.group_key == group_key:
			_birds.remove_at(i)
			if is_instance_valid(b):
				remove_child(b)
				b.queue_free()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_poll_acc = fmod(_poll_acc + delta, 60.0)
	if _poll_acc >= CONDITION_POLL:
		_poll_acc = 0.0
		refresh_conditions()
	_tick_acc += delta
	if _tick_acc < TICK:
		return
	var step: float = minf(_tick_acc, 0.1)
	_tick_acc = 0.0
	if visible:
		tick(step, _player_global_pos(), _view_rect())


func get_birds() -> Array[Bird]:
	return _birds


func count_in_mode(mode: int) -> int:
	var total: int = 0
	for bird: Bird in _birds:
		if bird.mode == mode:
			total += 1
	return total


## Siang cerah = burung keluar. Di Bab 1B (stage 6-7), burung hutan/desa meredup & senyap halus.
func refresh_conditions(instant: bool = false) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var high: bool = gs == null or gs.visual_quality_high
	visible = high
	var hour: float = gs.world_hour if gs != null else 10.0
	var rain: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
	var next_hush: int = _compute_hush_level(gs)
	var hush_changed: bool = next_hush != _hush_level
	_hush_level = next_hush
	var next_out: bool = high and WorldMicroclimate.are_wild_birds_out(hour, rain)
	if hush_changed and next_out == _out and not instant:
		_apply_out_state(false)
		return
	set_out(next_out, instant)


func set_out(out: bool, instant: bool = false) -> void:
	if out == _out and not instant:
		return
	_out = out
	_apply_out_state(instant)


func _compute_hush_level(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	if _region_id != &"forest" and _region_id != &"village":
		return 0
	if gs.story_stage == 7:
		return 2
	if gs.story_stage == 6:
		return 1
	return 0


func _bird_allowed_out(bird: Bird) -> bool:
	if not _out:
		return false
	if _hush_level >= 2:
		return false
	if _hush_level == 1:
		return (bird.index % 3) == 0
	return true


func _resting_tint() -> Color:
	return Color(0.84, 0.85, 0.90, 0.88) if _hush_level == 1 else Color(1.0, 1.0, 1.0, 1.0)


func _effective_flee_radius(species: int, player_fast: bool = false) -> float:
	var base_r: float = WildBirdDatabase.flee_radius(species)
	if _hush_level == 1:
		base_r *= 1.45
	if player_fast:
		base_r *= 1.42
	return base_r


func _is_player_fast() -> bool:
	var player: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if player == null or not is_instance_valid(player):
		return false
	if player is CharacterBody2D and (player as CharacterBody2D).velocity.length_squared() > FAST_PLAYER_SPEED_SQ:
		return true
	var sm: Variant = player.get("state_machine")
	if sm != null and sm is Object and (sm as Object).has_method("is_in"):
		return bool((sm as Object).call("is_in", &"Roll"))
	return false


func _apply_out_state(instant: bool) -> void:
	for bird: Bird in _birds:
		var allow: bool = _bird_allowed_out(bird)
		if instant:
			if allow:
				_rest(bird)
			else:
				_vanish(bird)
		elif allow and bird.mode == Mode.AWAY:
			bird.timer = _rng.randf_range(0.5, 8.0)
		elif allow and bird.mode == Mode.RESTING:
			bird.body.modulate = _resting_tint()
		elif not allow and bird.mode == Mode.RESTING:
			# Pulang atau menyingkir satu per satu, tidak serempak.
			_flee(bird, Vector2(_rng.randf_range(-1.0, 1.0), -0.2), _rng.randf_range(0.0, 2.5))


func scare(global_pos: Vector2, radius: float) -> void:
	var rad_sq: float = radius * radius
	for bird: Bird in _birds:
		var away: Vector2 = bird.global_position - global_pos
		if bird.mode == Mode.RESTING and away.length_squared() < rad_sq:
			_flee(bird, away, _rng.randf_range(0.0, 0.25))


func tick(delta: float, player_pos: Vector2, view: Rect2) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var player_fast: bool = _is_player_fast()
	for bird: Bird in _birds:
		if view.has_area() and not view.has_point(bird.global_position) and not view.has_point(to_global(bird.home)):
			_settle_offscreen(bird)
			continue
		match bird.mode:
			Mode.RESTING:
				_tick_resting(bird, delta, player_pos, player_fast)
			Mode.FLEEING:
				_tick_fleeing(bird, delta)
			Mode.AWAY:
				_tick_away(bird, delta, player_pos)
			Mode.RETURNING:
				_tick_returning(bird, delta, player_pos, player_fast)


func _add_bird(species: int, home: Vector2, perch: float) -> Bird:
	var bird: Bird = Bird.new()
	bird.index = _birds.size()
	bird.species = species
	bird.species_name = WildBirdDatabase.species_name(species)
	bird.home = home
	bird.perch = perch
	bird.shadow = _make_sprite(SHADOW_ROW * COLUMNS + (1 if WildBirdDatabase.is_big(species) else 0))
	bird.shadow.offset.y += 1.0
	bird.body = _make_sprite(species * COLUMNS)
	bird.body.flip_h = _rng.randf() < 0.5
	bird.add_child(bird.shadow)
	bird.add_child(bird.body)
	add_child(bird)
	_birds.append(bird)
	_rest(bird)
	return bird


func _make_sprite(frame: int) -> Sprite2D:
	var spr: Sprite2D = Sprite2D.new()
	spr.texture = SHEET
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.hframes = COLUMNS
	spr.vframes = ROWS
	spr.frame = frame
	spr.offset = Vector2(0.0, -9.0)
	return spr


func _rest(bird: Bird) -> void:
	bird.mode = Mode.RESTING
	bird.position = bird.home
	bird.visible = true
	bird.body.z_index = 0
	bird.body.modulate = _resting_tint()
	bird.timer = _rng.randf_range(1.6, 3.8) if _hush_level == 1 else _rng.randf_range(0.4, 2.4)
	bird.pecks = 0
	_set_lift(bird, bird.perch)
	_set_frame(bird, FRAME_IDLE)


func _flee(bird: Bird, away: Vector2, delay: float) -> void:
	bird.mode = Mode.FLEEING
	bird.timer = delay
	var side: float = 1.0 if away.x >= 0.0 else -1.0
	bird.dir = Vector2(side, clampf(away.normalized().y, -0.5, 0.5))
	bird.clock = _rng.randf()


func _vanish(bird: Bird) -> void:
	bird.mode = Mode.AWAY
	bird.visible = false
	bird.position = bird.home
	bird.timer = _rng.randf_range(6.0, 12.0)


## Di luar layar tidak perlu animasi: langsung ke keadaan akhirnya.
func _settle_offscreen(bird: Bird) -> void:
	var allow: bool = _bird_allowed_out(bird)
	if allow and bird.mode != Mode.RESTING:
		_rest(bird)
	elif not allow and bird.mode != Mode.AWAY:
		_vanish(bird)


func _maybe_announce_bird_observation(bird: Bird) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if EventsBus.ref == null or GameStateStore.ref == null:
		return
	if (DialogueBox.ref != null and DialogueBox.ref.is_open()) or (get_tree() != null and get_tree().paused):
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs.story_stage < 3:
		return
	if _hush_level == 1 and _region_id == &"forest":
		if not bool(gs.flags.get("bird_hush_noticed_ch1", false)):
			gs.flags["bird_hush_noticed_ch1"] = true
			EventsBus.ref.notification_requested.emit("Tajuk Hutan Lumina terasa anehnya senyap - kicau Kepodang Hutan nyaris tak terdengar.")
		return
	if _hush_level > 0:
		return
	var seen_flag: String = "bird_seen_%d" % bird.species
	if bool(gs.flags.get(seen_flag, false)):
		return
	gs.flags[seen_flag] = true
	var sp_name: String = bird.species_name if not bird.species_name.is_empty() else WildBirdDatabase.species_name(bird.species)
	var note: String = _first_sentence(WildBirdDatabase.species_note(bird.species))
	if not sp_name.is_empty() and not note.is_empty():
		EventsBus.ref.notification_requested.emit("%s - %s" % [sp_name, note])


func _tick_resting(bird: Bird, delta: float, player_pos: Vector2, player_fast: bool = false) -> void:
	var away: Vector2 = bird.global_position - player_pos
	var flee_r: float = _effective_flee_radius(bird.species, player_fast)
	if away.length_squared() < flee_r * flee_r:
		_maybe_announce_bird_observation(bird)
		_flee(bird, away, _rng.randf_range(0.0, 0.14))
		# Chain-startle: burung lain dalam radius 56 px ikut terbang kaget bersahutan
		for other: Bird in _birds:
			if other != bird and other.mode == Mode.RESTING:
				if other.global_position.distance_squared_to(bird.global_position) <= CHAIN_STARTLE_RADIUS_SQ:
					_flee(other, other.global_position - player_pos, _rng.randf_range(0.06, 0.22))
		var now_ms: int = Time.get_ticks_msec()
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy" and now_ms - _last_flap_sfx_ms >= 900:
			_last_flap_sfx_ms = now_ms
			AudioService.ref.play_sfx_id(&"bio_wing_flap", &"SFX", -14.5, _rng.randf_range(0.92, 1.12))
		return
	bird.timer -= delta
	if bird.timer > 0.0:
		return
	if _hush_level == 1:
		# Burung yang tersisa saat menjelang serbuan tetap diam waspada, hanya sesekali menoleh.
		bird.pecks = 0
		_set_frame(bird, FRAME_IDLE)
		bird.body.flip_h = not bird.body.flip_h
		bird.timer = _rng.randf_range(1.8, 4.2)
		return
	if bird.pecks > 0:
		bird.pecks -= 1
		_set_frame(bird, FRAME_PECK if bird.pecks % 2 == 1 else FRAME_IDLE)
		bird.timer = 0.16 if bird.pecks > 0 else _rng.randf_range(0.5, 2.2)
		return
	if bird.body.frame % COLUMNS == FRAME_HOP:
		_set_frame(bird, FRAME_IDLE)
		bird.timer = _rng.randf_range(0.3, 1.4)
		return
	var roll: float = _rng.randf()
	if bird.perch > 0.0 or roll < 0.2:
		bird.body.flip_h = not bird.body.flip_h
		bird.timer = _rng.randf_range(0.9, 3.0)
	elif roll < 0.7 or WildBirdDatabase.is_big(bird.species):
		bird.pecks = 2 * _rng.randi_range(1, 3)
		bird.timer = 0.0
	else:
		_hop(bird)


func _hop(bird: Bird) -> void:
	var step: float = -3.0 if bird.body.flip_h else 3.0
	if absf(bird.position.x + step - bird.home.x) > 8.0:
		step = -step
		bird.body.flip_h = step < 0.0
	bird.position.x += step
	_set_frame(bird, FRAME_HOP)
	bird.timer = 0.12


func _tick_fleeing(bird: Bird, delta: float) -> void:
	if bird.timer > 0.0:
		bird.timer -= delta
		return
	var speed: Vector2 = WildBirdDatabase.fly_speed(bird.species)
	bird.body.flip_h = bird.dir.x < 0.0
	bird.body.z_index = FLYING_Z
	bird.position += bird.dir * speed.x * delta
	_set_lift(bird, bird.lift + speed.y * delta)
	_flap(bird, delta)
	if bird.lift >= GONE_HEIGHT:
		bird.body.modulate.a = maxf(0.0, bird.body.modulate.a - delta * 2.5)
		if bird.body.modulate.a <= 0.0:
			bird.body.modulate = _resting_tint()
			_vanish(bird)


func _tick_away(bird: Bird, delta: float, player_pos: Vector2) -> void:
	if not _bird_allowed_out(bird):
		return
	bird.timer -= delta
	if bird.timer > 0.0 or to_global(bird.home).distance_squared_to(player_pos) < SAFE_RETURN_DIST_SQ:
		return
	var side: float = -1.0 if _rng.randf() < 0.5 else 1.0
	bird.mode = Mode.RETURNING
	bird.timer = 0.0
	bird.from = bird.home + Vector2(side * 110.0, -12.0)
	bird.position = bird.from
	bird.body.flip_h = side > 0.0
	bird.body.z_index = FLYING_Z
	var tint: Color = _resting_tint()
	bird.body.modulate = Color(tint.r, tint.g, tint.b, 0.0)
	_set_lift(bird, bird.perch + 90.0)
	bird.visible = true


func _tick_returning(bird: Bird, delta: float, player_pos: Vector2, player_fast: bool = false) -> void:
	var away: Vector2 = to_global(bird.home) - player_pos
	var flee_r: float = _effective_flee_radius(bird.species, player_fast)
	if not _bird_allowed_out(bird) or away.length_squared() < flee_r * flee_r:
		bird.body.modulate = _resting_tint()
		_flee(bird, away, 0.0)
		return
	bird.timer += delta
	var t: float = minf(bird.timer / RETURN_SECONDS, 1.0)
	var eased: float = 1.0 - (1.0 - t) * (1.0 - t)
	var tint: Color = _resting_tint()
	bird.body.modulate = Color(tint.r, tint.g, tint.b, minf(tint.a, t * 5.0))
	bird.position = bird.from.lerp(bird.home, eased)
	_set_lift(bird, bird.perch + 90.0 * (1.0 - eased))
	_flap(bird, delta)
	if t >= 1.0:
		_rest(bird)


func _flap(bird: Bird, delta: float) -> void:
	var flap_len: int = maxi(1, FLAP.size())
	bird.clock = fmod(bird.clock + delta * (7.0 if WildBirdDatabase.is_big(bird.species) else 13.0), float(flap_len))
	_set_frame(bird, FLAP[int(bird.clock) % flap_len])


func _set_frame(bird: Bird, column: int) -> void:
	var frame: int = bird.species * COLUMNS + column
	if bird.body.frame != frame:
		bird.body.frame = frame


func _set_lift(bird: Bird, lift: float) -> void:
	bird.lift = lift
	bird.body.position.y = -roundf(lift)
	# Yang hinggap di pagar atau ranting tidak punya bayangan sendiri di tanah.
	var resting_on_prop: bool = bird.mode == Mode.RESTING and bird.perch > 0.0
	bird.shadow.visible = not resting_on_prop
	bird.shadow.modulate.a = 0.28 * clampf(1.0 - lift / 90.0, 0.0, 1.0)


func _player_global_pos() -> Vector2:
	var player: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group(&"player") as Node2D
	return player.global_position if player != null else Vector2.INF


func _view_rect() -> Rect2:
	var vp: Viewport = get_viewport()
	var cam: Camera2D = vp.get_camera_2d() if vp != null else null
	if cam == null or cam.zoom.x <= 0.0 or cam.zoom.y <= 0.0:
		return Rect2()
	var size: Vector2 = vp.get_visible_rect().size / cam.zoom
	return Rect2(cam.get_screen_center_position() - size * 0.5, size).grow(VIEW_MARGIN)

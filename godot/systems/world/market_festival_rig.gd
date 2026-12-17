class_name MarketFestivalRig
extends Node2D
## Dekorasi Hari Pasar (Hari ke-7), Meja Kudapan & Lentera Doa Malam, Lentera Langit,
## serta kawanan Merpati Alun-Alun reaktif di kpasar dan village.

enum PigeonState { GROUND, FLYING_AWAY, RETURNING }

## Bentangan bunting & lentera kertas menempel tepat ke puncak tiang lampu / cucuran teras (kpasar: y - 56; village: LampCenter ke Inn & teras Inn).
const KPASAR_STRANDS: Array[Dictionary] = [
	{"a": Vector2(695.0, 479.0), "b": Vector2(905.0, 479.0), "sag": 13.0, "flags": 13, "lanterns": 5},
	{"a": Vector2(695.0, 649.0), "b": Vector2(905.0, 649.0), "sag": 13.0, "flags": 13, "lanterns": 5},
	{"a": Vector2(720.0, 164.0), "b": Vector2(880.0, 164.0), "sag": 11.0, "flags": 10, "lanterns": 4},
	{"a": Vector2(720.0, 904.0), "b": Vector2(880.0, 904.0), "sag": 11.0, "flags": 10, "lanterns": 4},
]

const VILLAGE_STRANDS: Array[Dictionary] = [
	{"a": Vector2(628.0, 424.0), "b": Vector2(772.0, 424.0), "sag": 8.0, "flags": 9, "lanterns": 4},
	{"a": Vector2(460.0, 542.0), "b": Vector2(588.0, 444.0), "sag": 10.0, "flags": 8, "lanterns": 3},
]

const KPASAR_PIGEONS: Array[Vector2] = [
	Vector2(736.0, 668.0),
	Vector2(864.0, 668.0),
	Vector2(800.0, 694.0),
	Vector2(768.0, 712.0),
	Vector2(832.0, 712.0),
]

const PIGEON_ROW: int = 4  # baris merpati di wild_birds.png

const VILLAGE_PIGEONS: Array[Vector2] = [
	Vector2(484.0, 608.0),
	Vector2(512.0, 588.0),
	Vector2(536.0, 686.0),
	Vector2(482.0, 682.0),
]

const FLAG_COLORS: Array[Color] = [
	Color(0.95, 0.78, 0.24, 1.0), # Emas gandum (Desa Pertanian)
	Color(0.76, 0.20, 0.24, 1.0), # Merah hangat (Desa Lumina)
	Color(0.96, 0.92, 0.80, 1.0), # Krem wol (Desa Ternak)
	Color(0.24, 0.44, 0.78, 1.0), # Biru teluk (Desa Pesisir)
	Color(0.32, 0.62, 0.36, 1.0), # Hijau herba (Desa Rempah)
]
const REDRAW_STEP: float = 0.066
const CULL_MARGIN: float = 128.0

static var _pigeon_cell_size: Vector2 = Vector2.ZERO

var _region_id: StringName = &"kpasar"
var _strands: Array[Dictionary] = []
var _stations: Array[Dictionary] = []
var _pigeons: Array[Dictionary] = []
var _confetti: Array[Dictionary] = []
var _sky_lanterns: Array[Dictionary] = []
var _bursts: Array[Dictionary] = []
var _interactables: Array[FestivalInteractable] = []

var _is_market_day: bool = false
var _high_quality: bool = true
var _hour: float = 9.0
var _rain_intensity: float = 0.0
var _t: float = 0.0
var _poll_acc: float = 0.0
var _redraw_accum: float = 0.0
var _last_sync_hash: int = -1
var _player_cache: Node2D = null
var _zone_bounds: Rect2 = Rect2()

var _ground_layer: _TablesAndPigeonsLayer = null
var _bunting_layer: _BuntingSkylineLayer = null
var _lantern_layer: _UnshadedLanternLayer = null


class _TablesAndPigeonsLayer extends Node2D:
	var owner_rig: MarketFestivalRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_tables_and_pigeons(self)


class _BuntingSkylineLayer extends Node2D:
	var owner_rig: MarketFestivalRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_bunting_and_confetti(self)


class _UnshadedLanternLayer extends Node2D:
	var owner_rig: MarketFestivalRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_unshaded_lanterns(self)


func configure(rid: StringName) -> void:
	_region_id = rid
	_strands.clear()
	_stations.clear()
	_pigeons.clear()
	_confetti.clear()
	if rid == &"kpasar":
		_strands = KPASAR_STRANDS.duplicate(true)
		_stations = [
			{"name": "FestivalSnackStand", "kind": &"snack", "pos": Vector2(752.0, 682.0), "radius": 28.0},
			{"name": "FestivalLanternTable", "kind": &"lantern", "pos": Vector2(848.0, 682.0), "radius": 28.0},
		]
		_init_pigeons(KPASAR_PIGEONS)
		_init_confetti(Vector2(800.0, 620.0), 140.0)
	elif rid == &"village":
		_strands = VILLAGE_STRANDS.duplicate(true)
		_stations = [
			{"name": "VillageFestivalStand", "kind": &"dual", "pos": Vector2(574.0, 280.0), "radius": 28.0},
		]
		_init_pigeons(VILLAGE_PIGEONS)
		_init_confetti(Vector2(540.0, 310.0), 96.0)
	_precompute_strands_and_bounds()


func _precompute_strands_and_bounds() -> void:
	var has_pt: bool = false
	var min_p: Vector2 = Vector2.ZERO
	var max_p: Vector2 = Vector2.ZERO
	for si: int in _strands.size():
		var st: Dictionary = _strands[si]
		var a: Vector2 = st["a"] as Vector2
		var b: Vector2 = st["b"] as Vector2
		var sag: float = float(st["sag"])
		var segs: int = maxi(14, int(a.distance_to(b) * 0.28))
		var pts: PackedVector2Array = PackedVector2Array()
		pts.resize(segs)
		for ri: int in segs:
			var u: float = float(ri) / float(segs)
			var rx: float = roundf(lerpf(a.x, b.x, u))
			var ry: float = roundf(lerpf(a.y, b.y, u) + sin(u * PI) * sag)
			pts[ri] = Vector2(rx, ry)
		st["rope_points"] = pts
		_strands[si] = st
		for ep: Vector2 in [a, b]:
			if not has_pt:
				min_p = ep
				max_p = ep
				has_pt = true
			else:
				min_p = min_p.min(ep)
				max_p = max_p.max(ep)
	for st2: Dictionary in _stations:
		var sp: Vector2 = st2["pos"] as Vector2
		if not has_pt:
			min_p = sp
			max_p = sp
			has_pt = true
		else:
			min_p = min_p.min(sp)
			max_p = max_p.max(sp)
	for pg: Dictionary in _pigeons:
		var hp: Vector2 = pg["home"] as Vector2
		if not has_pt:
			min_p = hp
			max_p = hp
			has_pt = true
		else:
			min_p = min_p.min(hp)
			max_p = max_p.max(hp)
	for cf: Dictionary in _confetti:
		var bp: Vector2 = cf["base"] as Vector2
		if not has_pt:
			min_p = bp
			max_p = bp
			has_pt = true
		else:
			min_p = min_p.min(bp)
			max_p = max_p.max(bp)
	_zone_bounds = Rect2(min_p - Vector2(96.0, 96.0), (max_p - min_p) + Vector2(192.0, 192.0)) if has_pt else Rect2()


func _init_pigeons(pts: Array[Vector2]) -> void:
	for i: int in pts.size():
		var p: Vector2 = pts[i]
		_pigeons.append({
			"home": p,
			"pos": p,
			"vel": Vector2.ZERO,
			"state": PigeonState.GROUND,
			"facing": 1.0 if (i % 2 == 0) else -1.0,
			"phase": float(i) * 1.43,
			"timer": 1.5 + float(i) * 0.6,
		})


func _init_confetti(center: Vector2, spread: float) -> void:
	for i: int in 14:
		_confetti.append({
			"base": center + Vector2(float((i * 47) % int(spread * 2.0)) - spread, float((i * 31) % int(spread * 1.5)) - spread * 0.75),
			"phase": float(i) * 0.87,
			"color_idx": i % FLAG_COLORS.size(),
		})


func _ready() -> void:
	name = "MarketFestivalRig"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_ground_layer = _TablesAndPigeonsLayer.new()
	_ground_layer.name = "FestivalTablesAndPigeons"
	_ground_layer.z_index = 1
	_ground_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ground_layer.owner_rig = self
	add_child(_ground_layer)

	_bunting_layer = _BuntingSkylineLayer.new()
	_bunting_layer.name = "FestivalBuntingSkyline"
	_bunting_layer.z_index = 7
	_bunting_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bunting_layer.owner_rig = self
	add_child(_bunting_layer)

	_lantern_layer = _UnshadedLanternLayer.new()
	_lantern_layer.name = "FestivalLanternsUnshaded"
	_lantern_layer.z_index = 8
	_lantern_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_lantern_layer.material = NightLightFx.unshaded_material()
	_lantern_layer.owner_rig = self
	add_child(_lantern_layer)

	_spawn_interactables()
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_sync_state(true)
	_update_process_mode()

	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"day_changed") and not EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.connect(_on_day_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)


func _exit_tree() -> void:
	_player_cache = null
	if _ground_layer != null and is_instance_valid(_ground_layer):
		_ground_layer.owner_rig = null
	if _bunting_layer != null and is_instance_valid(_bunting_layer):
		_bunting_layer.owner_rig = null
	if _lantern_layer != null and is_instance_valid(_lantern_layer):
		_lantern_layer.owner_rig = null
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"day_changed") and EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.disconnect(_on_day_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _spawn_interactables() -> void:
	_interactables.clear()
	for st: Dictionary in _stations:
		var nm: String = str(st["name"])
		var ex: FestivalInteractable = get_node_or_null(nm) as FestivalInteractable
		if ex != null:
			_interactables.append(ex)
			continue
		var inter: FestivalInteractable = FestivalInteractable.new()
		inter.name = nm
		inter.position = st["pos"] as Vector2
		inter.configure(st["kind"] as StringName, _region_id, self)
		var cs: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = float(st["radius"])
		cs.shape = sh
		inter.add_child(cs)
		add_child(inter)
		_interactables.append(inter)


func _on_time_changed(_h: float) -> void:
	_sync_state(false)


func _on_day_changed(_d: int, _dow: int) -> void:
	_sync_state(true)


func _on_weather_changed(_mode: StringName) -> void:
	_sync_state(false)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_update_process_mode()
	if _ground_layer != null:
		_ground_layer.queue_redraw()
	if _bunting_layer != null:
		_bunting_layer.queue_redraw()
	if _lantern_layer != null:
		_lantern_layer.queue_redraw()


func _has_transient_fx() -> bool:
	return not _sky_lanterns.is_empty() or not _bursts.is_empty()


func _update_process_mode() -> void:
	if _has_transient_fx():
		set_process(true)
	else:
		set_process(_high_quality and DisplayServer.get_name() != "headless")


func _sync_state(force_redraw: bool) -> void:
	var prev_mkt: bool = _is_market_day
	var gs: GameStateStore = GameStateStore.ref
	var snack_claimed_bit: int = 0
	var lantern_claimed_bit: int = 0
	if gs != null:
		MarketFestivalDatabase.prune_old_flags(gs)
		_hour = gs.world_hour
		_is_market_day = gs.is_market_day()
		snack_claimed_bit = 1 if int(gs.flags.get(MarketFestivalDatabase.snack_claim_flag(_region_id), 0)) == gs.world_day else 0
		lantern_claimed_bit = 1 if int(gs.flags.get(MarketFestivalDatabase.lantern_claim_flag(_region_id), 0)) == gs.world_day else 0
	else:
		_is_market_day = false
	if WeatherOverlay.ref != null:
		_rain_intensity = WeatherOverlay.ref.rain_intensity
	else:
		_rain_intensity = 0.0

	var mkt_bit: int = 1 if _is_market_day else 0
	var hour_slot: int = clampi(int(floorf(fposmod(_hour, 24.0) * 2.0)), 0, 48)
	var rain_slot: int = clampi(int(roundf(clampf(_rain_intensity, 0.0, 1.0) * 20.0)), 0, 20)
	var sync_hash: int = (snack_claimed_bit << 14) | (lantern_claimed_bit << 13) | (mkt_bit << 12) | (hour_slot << 5) | rain_slot
	var state_changed: bool = force_redraw or sync_hash != _last_sync_hash
	if state_changed:
		_last_sync_hash = sync_hash
		for inter: FestivalInteractable in _interactables:
			if is_instance_valid(inter):
				inter.refresh_state()

	if force_redraw or prev_mkt != _is_market_day or state_changed:
		if _ground_layer != null:
			_ground_layer.queue_redraw()
		if _bunting_layer != null:
			_bunting_layer.queue_redraw()
		if _lantern_layer != null:
			_lantern_layer.queue_redraw()


func launch_sky_lanterns(origin: Vector2, count: int = 3) -> void:
	for i: int in maxi(1, count):
		_sky_lanterns.append({
			"pos": origin + Vector2(float(i - 1) * 10.0, float(i % 2) * -4.0),
			"vy": -16.0 - float(i) * 3.0,
			"phase": float(i) * 1.7 + _t,
			"t": 0.0,
			"dur": 9.0,
		})
	_update_process_mode()
	_sync_state(true)
	if _lantern_layer != null:
		_lantern_layer.queue_redraw()


func spawn_confetti_burst(origin: Vector2) -> void:
	_bursts.append({"pos": origin, "t": 0.0, "dur": 1.2})
	_update_process_mode()
	_sync_state(true)
	if _ground_layer != null:
		_ground_layer.queue_redraw()
	if _lantern_layer != null:
		_lantern_layer.queue_redraw()


func trigger_pigeon_startle_near(local_pos: Vector2) -> int:
	if not are_pigeons_out(_hour, _rain_intensity):
		return 0
	var count: int = 0
	for i: int in _pigeons.size():
		var pg: Dictionary = _pigeons[i]
		var pos: Vector2 = pg["pos"] as Vector2
		if int(pg["state"]) == PigeonState.GROUND and pos.distance_to(local_pos) < 44.0:
			var away_x: float = 1.0 if pos.x >= local_pos.x else -1.0
			pg["state"] = PigeonState.FLYING_AWAY
			pg["vel"] = Vector2(away_x * (44.0 + float(i % 3) * 8.0), -50.0 - float(i % 2) * 10.0)
			pg["facing"] = away_x
			pg["timer"] = 6.0
			_pigeons[i] = pg
			count += 1
	return count


func get_grounded_pigeon_count() -> int:
	if not are_pigeons_out(_hour, _rain_intensity):
		return 0
	var c: int = 0
	for pg: Dictionary in _pigeons:
		if int(pg["state"]) == PigeonState.GROUND:
			c += 1
	return c


func get_active_sky_lantern_count() -> int:
	return _sky_lanterns.size()


func is_festival_active() -> bool:
	return _is_market_day


func get_region_id() -> StringName:
	return _region_id


func is_evening_phase() -> bool:
	return is_evening_hour(_hour)


func get_atmosphere_note(gs: GameStateStore = null) -> String:
	var base_note: String = MarketFestivalDatabase.atmosphere_for(_region_id, is_evening_phase())
	var store: GameStateStore = gs if gs != null else GameStateStore.ref
	var branch_note: String = MarketFestivalDatabase.branch_festival_note(store)
	var live_note: String = MarketFestivalDatabase.live_supply_festival_note(_region_id, store)
	var parts: PackedStringArray = PackedStringArray()
	if not base_note.is_empty():
		parts.append(base_note)
	if not branch_note.is_empty():
		parts.append(branch_note)
	if not live_note.is_empty():
		parts.append(live_note)
	elif store != null and store.is_market_day() and store.transport_sim != null:
		var caravan_line: String = ContinentGeography.sanitize_text(store.transport_sim.get_summary_line_for_region(_region_id).strip_edges())
		if not caravan_line.is_empty():
			parts.append(caravan_line)
	return ContinentGeography.sanitize_text(" ".join(parts))


static func is_evening_hour(hour: float) -> bool:
	var h: float = fposmod(hour, 24.0)
	return h >= 17.5 or h < 5.0


static func are_pigeons_out(hour: float, rain_intensity: float) -> bool:
	if rain_intensity >= 0.25:
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= 6.5 and h < 18.0


static func lantern_glow_strength(hour: float, rain_intensity: float) -> float:
	if rain_intensity >= 0.45:
		return 0.0
	var h: float = fposmod(hour, 24.0)
	if h >= 18.2 or h < 5.0:
		return 1.0
	if h >= 17.0:
		return clampf((h - 17.0) / 1.2, 0.0, 1.0)
	if h < 6.0:
		return clampf(1.0 - (h - 5.0) / 1.0, 0.0, 1.0)
	return 0.0


func _find_player_local_pos() -> Vector2:
	var p: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if p == null:
		if _player_cache != null and is_instance_valid(_player_cache) and _player_cache.is_inside_tree():
			p = _player_cache
		else:
			var tree: SceneTree = get_tree()
			if tree == null:
				return Vector2(INF, INF)
			_player_cache = tree.get_first_node_in_group(&"player") as Node2D
			p = _player_cache
	if p == null or not is_instance_valid(p):
		return Vector2(INF, INF)
	return to_local(p.global_position)


func _is_zone_near_camera() -> bool:
	if _zone_bounds.size == Vector2.ZERO:
		return true
	var vp: Viewport = get_viewport()
	var cam: Camera2D = vp.get_camera_2d() if vp != null else null
	if cam == null or cam.zoom.x <= 0.0 or cam.zoom.y <= 0.0:
		return true
	var half: Vector2 = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(CULL_MARGIN, CULL_MARGIN)
	var center_local: Vector2 = to_local(cam.get_screen_center_position())
	var cam_rect: Rect2 = Rect2(center_local - half, half * 2.0)
	return cam_rect.intersects(_zone_bounds)


func _has_airborne_pigeons() -> bool:
	for pg: Dictionary in _pigeons:
		if int(pg["state"]) != PigeonState.GROUND:
			return true
	return false


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_t = fmod(_t + delta, 3600.0)
	if _high_quality:
		_poll_acc += delta
		if _poll_acc >= 0.5:
			_poll_acc = 0.0
			_sync_state(false)

	var near_cam: bool = _is_zone_near_camera()
	var airborne: bool = false
	if _high_quality:
		airborne = _has_airborne_pigeons()
		if near_cam or airborne:
			_tick_pigeons(delta)
			airborne = _has_airborne_pigeons()
	var had_fx: bool = _has_transient_fx()
	_tick_lanterns_and_bursts(delta)
	var has_fx_now: bool = _has_transient_fx()
	if had_fx and not has_fx_now:
		if _lantern_layer != null and DisplayServer.get_name() != "headless":
			_lantern_layer.queue_redraw()
		_update_process_mode()

	if DisplayServer.get_name() == "headless":
		return
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if not near_cam:
		return
	if _ground_layer != null and ((are_pigeons_out(_hour, _rain_intensity) and _high_quality) or airborne):
		_ground_layer.queue_redraw()
	if _bunting_layer != null and _is_market_day and _high_quality:
		_bunting_layer.queue_redraw()
	if _lantern_layer != null and ((_is_market_day and _high_quality and lantern_glow_strength(_hour, _rain_intensity) > 0.04) or has_fx_now):
		_lantern_layer.queue_redraw()


func _tick_pigeons(delta: float) -> void:
	var out: bool = are_pigeons_out(_hour, _rain_intensity)
	var ppos: Vector2 = _find_player_local_pos()
	for i: int in _pigeons.size():
		var pg: Dictionary = _pigeons[i]
		var st: int = int(pg["state"])
		var pos: Vector2 = pg["pos"] as Vector2
		var home: Vector2 = pg["home"] as Vector2
		if st == PigeonState.GROUND:
			pg["timer"] = float(pg["timer"]) - delta
			if float(pg["timer"]) <= 0.0:
				pg["facing"] = -float(pg["facing"])
				pg["timer"] = 2.0 + fposmod(float(pg["phase"]) + _t, 2.5)
			if out and ppos.x < 1e9 and pos.distance_to(ppos) < 44.0:
				var away_x: float = 1.0 if pos.x >= ppos.x else -1.0
				pg["state"] = PigeonState.FLYING_AWAY
				pg["vel"] = Vector2(away_x * 46.0, -52.0)
				pg["facing"] = away_x
				pg["timer"] = 6.0
		elif st == PigeonState.FLYING_AWAY:
			var vel: Vector2 = pg["vel"] as Vector2
			pg["pos"] = pos + vel * delta
			pg["timer"] = float(pg["timer"]) - delta
			if float(pg["timer"]) <= 0.0 and (ppos.x >= 1e9 or home.distance_to(ppos) > 100.0):
				pg["state"] = PigeonState.RETURNING
				pg["pos"] = home + Vector2(-float(pg["facing"]) * 64.0, -72.0)
		elif st == PigeonState.RETURNING:
			var to_home: Vector2 = home - pos
			if to_home.length() <= 3.0:
				pg["pos"] = home
				pg["state"] = PigeonState.GROUND
				pg["timer"] = 2.0
			else:
				var dir: Vector2 = to_home.normalized()
				pg["facing"] = 1.0 if dir.x >= 0.0 else -1.0
				pg["pos"] = pos + dir * 56.0 * delta
		_pigeons[i] = pg


func _tick_lanterns_and_bursts(delta: float) -> void:
	for i: int in range(_sky_lanterns.size() - 1, -1, -1):
		var lt: Dictionary = _sky_lanterns[i]
		var nt: float = float(lt["t"]) + delta
		if nt >= float(lt["dur"]):
			_sky_lanterns.remove_at(i)
		else:
			lt["t"] = nt
			var p: Vector2 = lt["pos"] as Vector2
			var drift_x: float = sin(_t * 1.4 + float(lt["phase"])) * 7.0
			lt["pos"] = p + Vector2(drift_x, float(lt["vy"])) * delta
			_sky_lanterns[i] = lt

	for bi: int in range(_bursts.size() - 1, -1, -1):
		var b: Dictionary = _bursts[bi]
		var nt2: float = float(b["t"]) + delta
		if nt2 >= float(b["dur"]):
			_bursts.remove_at(bi)
		else:
			b["t"] = nt2
			_bursts[bi] = b


func _draw_tables_and_pigeons(canvas: CanvasItem) -> void:
	# 1) Meja festival (HANYA muncul saat Hari Pasar!)
	if _is_market_day:
		var dual_is_lantern: bool = MarketFestivalDatabase.resolve_dual_station_mode(GameStateStore.ref, _region_id, _hour, _rain_intensity) == &"lantern"
		for st: Dictionary in _stations:
			var pos: Vector2 = st["pos"] as Vector2
			var kind: StringName = st["kind"] as StringName
			var draw_lantern: bool = (kind == &"lantern") or (kind == &"dual" and dual_is_lantern)
			_draw_festival_table(canvas, roundf(pos.x), roundf(pos.y), draw_lantern)

	# 2) Merpati alun-alun reaktif (semua hari cerah siang)
	var out: bool = are_pigeons_out(_hour, _rain_intensity)
	for pg: Dictionary in _pigeons:
		var state: int = int(pg["state"])
		if not out and state == PigeonState.GROUND:
			continue
		_draw_pigeon(canvas, pg)


func _draw_festival_table(canvas: CanvasItem, x: float, y: float, is_lantern_table: bool) -> void:
	# Bayangan tanah + kaki meja kayu + taplak kain festival beroutline tajam (24x13 px)
	canvas.draw_rect(Rect2(x - 13.0, y + 3.0, 26.0, 2.0), Color(0.08, 0.06, 0.05, 0.34))
	var out_c: Color = Color(0.18, 0.11, 0.07, 1.0)
	var wood_c: Color = Color(0.48, 0.29, 0.16, 1.0)
	var cloth_c: Color = Color(0.20, 0.30, 0.62, 1.0) if is_lantern_table else Color(0.74, 0.22, 0.24, 1.0)
	var trim_c: Color = Color(0.95, 0.80, 0.32, 1.0)
	# Kaki meja
	canvas.draw_rect(Rect2(x - 10.0, y - 3.0, 2.0, 6.0), wood_c)
	canvas.draw_rect(Rect2(x + 8.0, y - 3.0, 2.0, 6.0), wood_c)
	# Badan meja + taplak
	canvas.draw_rect(Rect2(x - 12.0, y - 12.0, 24.0, 11.0), out_c)
	canvas.draw_rect(Rect2(x - 11.0, y - 11.0, 22.0, 9.0), cloth_c)
	canvas.draw_rect(Rect2(x - 11.0, y - 11.0, 22.0, 4.0), Color(0.96, 0.91, 0.78, 1.0))
	canvas.draw_rect(Rect2(x - 11.0, y - 4.0, 22.0, 1.0), trim_c)

	if is_lantern_table:
		# 3 lentera kertas krem-oranye duduk di atas meja
		for li: int in 3:
			var lx: float = x + float(li - 1) * 7.0
			canvas.draw_rect(Rect2(lx - 2.0, y - 15.0, 5.0, 5.0), out_c)
			canvas.draw_rect(Rect2(lx - 1.0, y - 14.0, 3.0, 3.0), Color(1.0, 0.84, 0.42, 1.0))
			canvas.draw_rect(Rect2(lx, y - 13.0, 1.0, 1.0), Color(1.0, 0.98, 0.84, 1.0))
	else:
		# Nampan kudapan Hari Pasar (roti emas, toples madu, piring)
		canvas.draw_rect(Rect2(x - 8.0, y - 13.0, 7.0, 4.0), Color(0.84, 0.56, 0.24, 1.0))
		canvas.draw_rect(Rect2(x - 7.0, y - 14.0, 5.0, 2.0), Color(0.96, 0.76, 0.36, 1.0))
		canvas.draw_rect(Rect2(x + 1.0, y - 14.0, 4.0, 5.0), Color(0.94, 0.72, 0.18, 1.0))
		canvas.draw_rect(Rect2(x + 1.0, y - 15.0, 4.0, 1.0), Color(0.80, 0.24, 0.24, 1.0))
		canvas.draw_rect(Rect2(x + 6.0, y - 12.0, 4.0, 3.0), Color(0.92, 0.90, 0.84, 1.0))


static func _get_pigeon_cell_size() -> Vector2:
	if _pigeon_cell_size == Vector2.ZERO and WildBirds.SHEET != null:
		_pigeon_cell_size = WildBirds.SHEET.get_size() / Vector2(float(WildBirds.COLUMNS), float(WildBirds.ROWS))
	return _pigeon_cell_size


func _draw_pigeon(canvas: CanvasItem, pg: Dictionary) -> void:
	var pos: Vector2 = (pg["pos"] as Vector2).round()
	var ph: float = float(pg["phase"])
	var column: int = WildBirds.FRAME_IDLE
	if int(pg["state"]) == PigeonState.GROUND:
		canvas.draw_rect(Rect2(pos.x - 4.0, pos.y - 1.0, 8.0, 2.0), Color(0.08, 0.06, 0.05, 0.26))
		if sin(_t * 2.8 + ph) > 0.76:
			column = WildBirds.FRAME_PECK
	else:
		column = WildBirds.FLAP[int(_t * 13.0 + ph) % WildBirds.FLAP.size()]
	var cell: Vector2 = _get_pigeon_cell_size()
	var src: Rect2 = Rect2(Vector2(column, PIGEON_ROW) * cell, cell)
	# Lebar negatif = digambar menghadap kiri.
	var width: float = cell.x if float(pg["facing"]) >= 0.0 else -cell.x
	canvas.draw_texture_rect_region(WildBirds.SHEET, Rect2(pos.x - cell.x * 0.5, pos.y - cell.y, width, cell.y), src)


func _draw_bunting_and_confetti(canvas: CanvasItem) -> void:
	if not _is_market_day:
		return
	var rope_col: Color = Color(0.28, 0.19, 0.12, 0.85)
	for si: int in _strands.size():
		var st: Dictionary = _strands[si]
		var a: Vector2 = st["a"] as Vector2
		var b: Vector2 = st["b"] as Vector2
		var sag: float = float(st["sag"])
		var flags: int = int(st["flags"])
		var rope_pts: PackedVector2Array = st.get("rope_points", PackedVector2Array()) as PackedVector2Array
		if not rope_pts.is_empty():
			for rp: Vector2 in rope_pts:
				canvas.draw_rect(Rect2(rp.x, rp.y, 1.0, 1.0), rope_col)
		else:
			var segs: int = maxi(14, int(a.distance_to(b) * 0.28))
			for ri: int in segs:
				var u: float = float(ri) / float(segs)
				var rx: float = roundf(lerpf(a.x, b.x, u))
				var ry: float = roundf(lerpf(a.y, b.y, u) + sin(u * PI) * sag)
				canvas.draw_rect(Rect2(rx, ry, 1.0, 1.0), rope_col)
		# Panji segitiga warna-warni berkibar pelan
		for fi: int in flags:
			var u2: float = float(fi + 1) / float(flags + 1)
			var fx: float = roundf(lerpf(a.x, b.x, u2))
			var fy: float = roundf(lerpf(a.y, b.y, u2) + sin(u2 * PI) * sag + 1.0)
			var sway: float = roundf(sin(_t * 3.0 + float(si * 5 + fi) * 0.9) * 0.7) if _high_quality else 0.0
			var col: Color = FLAG_COLORS[(si + fi) % FLAG_COLORS.size()]
			var dark: Color = col.darkened(0.25)
			canvas.draw_rect(Rect2(fx - 2.0, fy, 5.0, 2.0), col)
			canvas.draw_rect(Rect2(fx - 1.0 + sway, fy + 2.0, 3.0, 2.0), col)
			canvas.draw_rect(Rect2(fx + sway, fy + 4.0, 1.0, 1.0), dark)

	# Konfeti perayaan tipis saat siang cerah Hari Pasar
	var h: float = fposmod(_hour, 24.0)
	if _high_quality and h >= 8.0 and h < 17.5 and _rain_intensity < 0.25:
		for cf: Dictionary in _confetti:
			var base: Vector2 = cf["base"] as Vector2
			var ph: float = float(cf["phase"])
			var cyc: float = fposmod(_t * 0.11 + ph * 0.23, 1.0)
			var cx: float = roundf(base.x + sin(_t * 1.8 + ph) * 8.0)
			var cy: float = roundf(base.y - 18.0 + cyc * 34.0)
			var ccol: Color = FLAG_COLORS[int(cf["color_idx"])]
			var a2: float = sin(cyc * PI) * 0.72
			canvas.draw_rect(Rect2(cx, cy, 2.0, 1.0), Color(ccol.r, ccol.g, ccol.b, a2))


func _draw_unshaded_lanterns(canvas: CanvasItem) -> void:
	# 1) Lentera kertas bulat gantung di bentangan tali Hari Pasar
	if _is_market_day:
		var glow_str: float = lantern_glow_strength(_hour, _rain_intensity)
		if glow_str > 0.04:
			for si: int in _strands.size():
				var st: Dictionary = _strands[si]
				var a: Vector2 = st["a"] as Vector2
				var b: Vector2 = st["b"] as Vector2
				var sag: float = float(st["sag"])
				var lcount: int = int(st["lanterns"])
				for li: int in lcount:
					var u: float = float(li + 1) / float(lcount + 1)
					var lx: float = roundf(lerpf(a.x, b.x, u))
					var ly: float = roundf(lerpf(a.y, b.y, u) + sin(u * PI) * sag + 3.0)
					var tw: float = 0.86 + 0.14 * sin(_t * 3.6 + float(si * 4 + li) * 1.3)
					var br: float = glow_str * tw
					var lcol: Color = Color(1.0, 0.76, 0.34, 1.0) if (li % 2 == 0) else Color(1.0, 0.56, 0.36, 1.0)
					canvas.draw_rect(Rect2(lx - 4.0, ly - 3.0, 9.0, 9.0), Color(lcol.r, lcol.g, lcol.b, 0.15 * br))
					canvas.draw_rect(Rect2(lx - 2.0, ly - 1.0, 5.0, 6.0), Color(lcol.r, lcol.g, lcol.b, 0.92 * br))
					canvas.draw_rect(Rect2(lx - 1.0, ly, 3.0, 3.0), Color(1.0, 0.97, 0.84, 0.98 * br))
					canvas.draw_rect(Rect2(lx - 1.0, ly - 2.0, 3.0, 1.0), Color(0.32, 0.18, 0.10, 0.9 * br))
					canvas.draw_rect(Rect2(lx - 1.0, ly + 5.0, 3.0, 1.0), Color(0.32, 0.18, 0.10, 0.9 * br))

			# Pendar hangat 3 lentera kertas di atas meja lentera saat senja/malam
			var dual_is_lantern_glow: bool = MarketFestivalDatabase.resolve_dual_station_mode(GameStateStore.ref, _region_id, _hour, _rain_intensity) == &"lantern"
			var h_now: float = fposmod(_hour, 24.0)
			var is_night_table: bool = h_now >= 18.0 or h_now < 4.5
			for st_tbl: Dictionary in _stations:
				var tbl_kind: StringName = st_tbl["kind"] as StringName
				if (tbl_kind == &"lantern" and is_night_table) or (tbl_kind == &"dual" and dual_is_lantern_glow and is_night_table):
					var tpos: Vector2 = (st_tbl["pos"] as Vector2).round()
					var ttw: float = 0.88 + 0.12 * sin(_t * 4.1 + tpos.x * 0.05)
					var tbr: float = glow_str * ttw
					for li2: int in 3:
						var tlx: float = tpos.x + float(li2 - 1) * 7.0
						var tly: float = tpos.y - 13.0
						canvas.draw_rect(Rect2(tlx - 4.0, tly - 4.0, 9.0, 9.0), Color(1.0, 0.78, 0.34, 0.16 * tbr))
						canvas.draw_rect(Rect2(tlx - 1.0, tly - 1.0, 3.0, 3.0), Color(1.0, 0.92, 0.60, 0.85 * tbr))

			# Lentera langit ambient perlahan naik di malam cerah Hari Pasar
			if _high_quality and glow_str > 0.65:
				var anc: Vector2 = Vector2(800.0, 620.0) if _region_id == &"kpasar" else Vector2(540.0, 340.0)
				for ai: int in 4:
					var cyc: float = fposmod(_t * 0.065 + float(ai) * 0.25, 1.0)
					var ax: float = roundf(anc.x + float(ai - 1) * 52.0 - 20.0 + sin(_t * 1.1 + float(ai) * 2.1) * 10.0)
					var ay: float = roundf(anc.y + 30.0 - cyc * 140.0)
					var aa: float = sin(cyc * PI) * 0.92 * glow_str
					_draw_sky_lantern(canvas, ax, ay, aa)

	# 2) Lentera langit yang dilepas langsung oleh Arka
	for lt: Dictionary in _sky_lanterns:
		var p: Vector2 = lt["pos"] as Vector2
		var prog: float = clampf(float(lt["t"]) / maxf(0.1, float(lt["dur"])), 0.0, 1.0)
		var aa: float = clampf(minf(prog * 5.0, (1.0 - prog) * 3.5), 0.0, 1.0)
		_draw_sky_lantern(canvas, roundf(p.x), roundf(p.y), aa)

	# 3) Burst konfeti saat mencicip kudapan
	for b: Dictionary in _bursts:
		var prog: float = clampf(float(b["t"]) / maxf(0.1, float(b["dur"])), 0.0, 1.0)
		var pos: Vector2 = b["pos"] as Vector2
		var fade: float = 1.0 - prog
		var rad: float = 5.0 + prog * 20.0
		for pi: int in 8:
			var ang: float = float(pi) * (TAU / 8.0) + prog * 0.9
			var px: float = roundf(pos.x + cos(ang) * rad)
			var py: float = roundf(pos.y + sin(ang) * rad * 0.65 - prog * 12.0)
			var col: Color = FLAG_COLORS[pi % FLAG_COLORS.size()]
			canvas.draw_rect(Rect2(px, py, 2.0, 2.0), Color(col.r, col.g, col.b, fade * 0.95))


func _draw_sky_lantern(canvas: CanvasItem, x: float, y: float, alpha: float) -> void:
	if alpha <= 0.03:
		return
	canvas.draw_rect(Rect2(x - 4.0, y - 4.0, 10.0, 10.0), Color(1.0, 0.74, 0.30, 0.16 * alpha))
	canvas.draw_rect(Rect2(x - 2.0, y - 2.0, 6.0, 7.0), Color(1.0, 0.72, 0.28, 0.92 * alpha))
	canvas.draw_rect(Rect2(x - 1.0, y - 1.0, 4.0, 4.0), Color(1.0, 0.96, 0.80, 0.98 * alpha))
	canvas.draw_rect(Rect2(x, y + 4.0, 2.0, 1.0), Color(1.0, 0.56, 0.20, 0.95 * alpha))

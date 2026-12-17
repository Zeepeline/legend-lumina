class_name CityDistrictAtmosphereRig
extends Node2D
## Atmosfer khas & properti interaktif 3 distrik Kota Lumina (kgate, kpermukiman, kbawah).
## Dirancang hemat CPU untuk Android 480x270: 0 alokasi Array di _draw(), throttle redraw 20 FPS,
## set_process(false) di mode Hemat/headless, & pemutusan sinyal penuh di _exit_tree().

enum BirdState { PERCHED, FLYING_AWAY, RETURNING }

const REDRAW_STEP: float = 0.05

## kgate: untaian Lentera Seribu Gerbang pada leher GateLampL/R & menara Gatehouse.
const KGATE_STRANDS: Array[Dictionary] = [
	{"a": Vector2(1228.0, 301.0), "b": Vector2(1372.0, 301.0), "sag": 8.0, "bulbs": 7},
	{"a": Vector2(1228.0, 481.0), "b": Vector2(1372.0, 481.0), "sag": 8.0, "bulbs": 7},
	{"a": Vector2(1258.0, 606.0), "b": Vector2(1342.0, 606.0), "sag": 6.0, "bulbs": 5},
	{"a": Vector2(1228.0, 686.0), "b": Vector2(1372.0, 686.0), "sag": 8.0, "bulbs": 7},
]
const KGATE_BIRDS: Array[Vector2] = [
	Vector2(1228.0, 476.0),
	Vector2(1372.0, 476.0),
	Vector2(1228.0, 681.0),
	Vector2(1372.0, 681.0),
]

## kpermukiman: lampu atap pergola, poros Balai Dewan, tepi kolam air mancur, & 6 kupu-kupu siang.
const KPERM_STRANDS: Array[Dictionary] = [
	{"a": Vector2(478.0, 368.0), "b": Vector2(534.0, 368.0), "sag": 4.0, "bulbs": 4},
	{"a": Vector2(874.0, 368.0), "b": Vector2(930.0, 368.0), "sag": 4.0, "bulbs": 4},
	{"a": Vector2(620.0, 357.0), "b": Vector2(780.0, 357.0), "sag": 8.0, "bulbs": 7},
]
const KPERM_FOUNTAIN_LANTERNS: Array[Vector2] = [
	Vector2(1148.0, 706.0),
	Vector2(1224.0, 706.0),
	Vector2(1148.0, 750.0),
	Vector2(1224.0, 750.0),
]
const KPERM_BUTTERFLIES: Array[Dictionary] = [
	{"anchor": Vector2(1162.0, 718.0), "phase": 0.4, "col": Color(1.0, 0.88, 0.34, 1.0)},
	{"anchor": Vector2(1210.0, 722.0), "phase": 1.6, "col": Color(0.56, 0.88, 1.0, 1.0)},
	{"anchor": Vector2(1176.0, 754.0), "phase": 2.8, "col": Color(1.0, 0.66, 0.82, 1.0)},
	{"anchor": Vector2(1204.0, 752.0), "phase": 4.1, "col": Color(0.98, 0.96, 0.84, 1.0)},
	{"anchor": Vector2(506.0, 434.0), "phase": 5.2, "col": Color(1.0, 0.84, 0.36, 1.0)},
	{"anchor": Vector2(902.0, 434.0), "phase": 3.5, "col": Color(0.66, 0.90, 1.0, 1.0)},
]
const CATHEDRAL_BELL_POS: Vector2 = Vector2(1048.0, 272.0)

## Titik cahaya dari posisi bangunan di kbawah dikurangi jangkar bawah-tengah PNG.
const KBAWAH_FORGE_POS: Vector2 = Vector2(418.0, 322.0)
const KBAWAH_BRAZIERS: Array[Vector2] = [
	Vector2(363.0, 660.0),
	Vector2(445.0, 660.0),
]
const KBAWAH_MINE_LANTERNS: Array[Vector2] = [
	Vector2(147.0, 845.0),
	Vector2(213.0, 845.0),
]
const KBAWAH_MINECART_POS: Vector2 = Vector2(294.0, 838.0)
const KBAWAH_NIGHT_STALL_POS: Vector2 = Vector2(504.0, 744.0)
const KBAWAH_NIGHT_STRAND_A: Vector2 = Vector2(490.0, 718.0)
const KBAWAH_NIGHT_STRAND_B: Vector2 = Vector2(518.0, 718.0)

## Warna konstanta agar 0 alokasi Color berulang di _draw().
const COL_SHADOW: Color = Color(0.08, 0.06, 0.05, 0.32)
const COL_OUTLINE: Color = Color(0.18, 0.11, 0.07, 1.0)
const COL_WOOD: Color = Color(0.46, 0.28, 0.16, 1.0)
const COL_WOOD_HI: Color = Color(0.62, 0.40, 0.24, 1.0)
const COL_PAPER: Color = Color(0.96, 0.92, 0.80, 1.0)
const COL_INK: Color = Color(0.48, 0.38, 0.28, 0.85)
const COL_WIRE: Color = Color(0.22, 0.18, 0.16, 0.65)
const COL_GOLD_CORE: Color = Color(1.0, 0.97, 0.84, 0.96)
const COL_GOLD_WARM: Color = Color(1.0, 0.80, 0.34, 0.90)
const COL_GOLD_HALO: Color = Color(1.0, 0.78, 0.32, 0.18)
const COL_RED_LANTERN: Color = Color(0.96, 0.32, 0.22, 0.94)
const COL_RED_HALO: Color = Color(1.0, 0.42, 0.22, 0.18)
const COL_CRYSTAL_SHIVER: Color = Color(0.68, 0.92, 1.0, 0.72)
const COL_MINE_CHILL: Color = Color(0.66, 0.90, 1.0, 0.65)
const COL_BIRD_BODY: Color = Color(0.20, 0.24, 0.34, 1.0)
const COL_BIRD_WING: Color = Color(0.34, 0.40, 0.54, 1.0)
const COL_BIRD_BEAK: Color = Color(0.88, 0.68, 0.26, 1.0)
const COL_ROSE_PETAL: Color = Color(0.96, 0.60, 0.74, 0.92)
const COL_LEAF: Color = Color(0.26, 0.62, 0.32, 1.0)

var _region_id: StringName = &"kgate"
var _high_quality: bool = true
var _hour: float = 9.0
var _rain_intensity: float = 0.0
var _story_stage: int = 0
var _t: float = 0.0
var _redraw_acc: float = 0.0
var _poll_acc: float = 0.0
var _bell_pulse: float = 0.0

var _birds: Array[Dictionary] = []
var _bursts: Array[Dictionary] = []
var _interactables: Array[DistrictLifeInteractable] = []
var _player_ref: Node2D = null
var _player_lookup_acc: float = 0.0

var _prop_layer: _DistrictPropsLayer = null
var _sky_layer: _DistrictSkyLayer = null
var _glow_layer: _DistrictUnshadedGlowLayer = null
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _on_screen: bool = true
var _boot_frames: int = 0


class _DistrictPropsLayer extends Node2D:
	var owner_rig: CityDistrictAtmosphereRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_props(self)


class _DistrictSkyLayer extends Node2D:
	var owner_rig: CityDistrictAtmosphereRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_sky_and_critters(self)


class _DistrictUnshadedGlowLayer extends Node2D:
	var owner_rig: CityDistrictAtmosphereRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_unshaded_glow(self)


static func _district_bounds_for(rid: StringName) -> Rect2:
	match rid:
		&"kgate":
			return Rect2(0.0, 0.0, 1920.0, 1024.0)
		&"kpermukiman":
			return Rect2(0.0, 0.0, 1408.0, 992.0)
		&"kbawah":
			return Rect2(0.0, 0.0, 1200.0, 992.0)
		_:
			return Rect2(0.0, 0.0, 1920.0, 1100.0)


func configure(rid: StringName) -> void:
	_region_id = rid
	if _vis_notifier != null:
		_vis_notifier.rect = _district_bounds_for(rid)
	_birds.clear()
	if rid == &"kgate":
		for i: int in KGATE_BIRDS.size():
			var p: Vector2 = KGATE_BIRDS[i]
			_birds.append({
				"home": p,
				"pos": p,
				"vel": Vector2.ZERO,
				"state": BirdState.PERCHED,
				"facing": 1.0 if (i % 2 == 0) else -1.0,
				"phase": float(i) * 1.4,
				"timer": 1.8 + float(i) * 0.5,
			})


func _ready() -> void:
	name = "CityDistrictAtmosphereRig"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_prop_layer = _DistrictPropsLayer.new()
	_prop_layer.name = "DistrictPropsLayer"
	_prop_layer.z_index = 1
	_prop_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prop_layer.owner_rig = self
	add_child(_prop_layer)

	_sky_layer = _DistrictSkyLayer.new()
	_sky_layer.name = "DistrictSkyLayer"
	_sky_layer.z_index = 6
	_sky_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sky_layer.owner_rig = self
	add_child(_sky_layer)

	_glow_layer = _DistrictUnshadedGlowLayer.new()
	_glow_layer.name = "DistrictGlowLayer"
	_glow_layer.z_index = 8
	_glow_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_glow_layer.material = NightLightFx.unshaded_material()
	_glow_layer.owner_rig = self
	add_child(_glow_layer)

	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisNotifier"
	_vis_notifier.rect = _district_bounds_for(_region_id)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	_on_screen = true
	_boot_frames = 0

	_spawn_interactables()
	_sync_env(true)
	_update_process_mode()

	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"day_changed") and not EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.connect(_on_day_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"quest_updated") and not EventsBus.ref.quest_updated.is_connected(_on_quest_updated):
			EventsBus.ref.quest_updated.connect(_on_quest_updated)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"day_changed") and EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.disconnect(_on_day_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"quest_updated") and EventsBus.ref.quest_updated.is_connected(_on_quest_updated):
			EventsBus.ref.quest_updated.disconnect(_on_quest_updated)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _spawn_interactables() -> void:
	_interactables.clear()
	var specs: Array[Dictionary] = []
	match _region_id:
		&"kgate":
			specs.append({"name": "InteractGateLog", "kind": &"gate_log", "pos": Vector2(1154.0, 616.0), "radius": 28.0})
		&"kpermukiman":
			specs.append({"name": "InteractNobleGarden", "kind": &"noble_garden", "pos": Vector2(1186.0, 766.0), "radius": 28.0})
		&"kbawah":
			specs.append({"name": "InteractNightStall", "kind": &"night_stall", "pos": KBAWAH_NIGHT_STALL_POS, "radius": 30.0})
			specs.append({"name": "InteractMineShift", "kind": &"mine_shift", "pos": Vector2(230.0, 866.0), "radius": 28.0})
	for sp: Dictionary in specs:
		var nm: String = str(sp["name"])
		var ex: DistrictLifeInteractable = get_node_or_null(nm) as DistrictLifeInteractable
		if ex != null:
			_interactables.append(ex)
			continue
		var inter: DistrictLifeInteractable = DistrictLifeInteractable.new()
		inter.name = nm
		inter.position = sp["pos"] as Vector2
		inter.configure(sp["kind"] as StringName, self, _region_id)
		var cs: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = float(sp["radius"])
		cs.shape = sh
		inter.add_child(cs)
		add_child(inter)
		_interactables.append(inter)


func _on_time_changed(_h: float) -> void:
	_sync_env(false)


func _on_day_changed(_d: int, _dow: int) -> void:
	_sync_env(true)


func _on_weather_changed(_mode: StringName) -> void:
	_sync_env(true)


func _on_quest_updated() -> void:
	_sync_env(true)


func _on_quality_changed(high: bool) -> void:
	if high:
		_on_screen = true
		_boot_frames = 0
	_sync_env(true)
	_update_process_mode()


func _on_screen_entered() -> void:
	_on_screen = true
	_update_process_mode()
	_queue_all_redraw()


func _on_screen_exited() -> void:
	if DisplayServer.get_name() == "headless":
		_on_screen = true
		return
	_on_screen = false
	_update_process_mode()


func _is_effectively_on_screen() -> bool:
	return DisplayServer.get_name() == "headless" or _on_screen


static func crystal_lantern_stability(story_stage: int) -> float:
	if story_stage >= 18:
		return 1.0
	if story_stage >= 17:
		return 0.88
	return 0.78


func _crystal_lantern_mod(seed_phase: float) -> float:
	var stability: float = crystal_lantern_stability(_story_stage)
	var h: float = fposmod(_hour, 24.0)
	var is_night: bool = h >= 18.0 or h < 5.5
	if stability >= 0.99:
		return 0.96 + 0.06 * sin(_t * 2.4 + seed_phase)
	var base_dim: float = lerpf(0.84, 0.94, (stability - 0.78) / 0.22) if is_night else 0.92
	var slow_wave: float = 0.06 * sin(_t * 3.2 + seed_phase)
	var shiver_amp: float = (1.0 - stability) * (0.42 if is_night else 0.18)
	var shiver: float = shiver_amp * sin(_t * 7.6 + seed_phase * 1.7) * sin(_t * 2.1 + seed_phase * 0.6)
	return clampf(base_dim + slow_wave + shiver, 0.64, 1.0)


func _update_process_mode() -> void:
	set_process(_high_quality and _is_effectively_on_screen())


func _sync_env(force_redraw: bool) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		_hour = gs.world_hour
		_high_quality = gs.visual_quality_high
		_story_stage = gs.story_stage
	if WeatherOverlay.ref != null:
		_rain_intensity = WeatherOverlay.ref.rain_intensity
	else:
		_rain_intensity = 0.0

	# Lonceng Katedral Cahaya otomatis pada 12:00 & 18:00 di kpermukiman
	if _region_id == &"kpermukiman" and gs != null:
		var slot: StringName = DistrictLifeDatabase.check_and_mark_cathedral_bell(gs, _hour)
		if slot != &"":
			_bell_pulse = 1.6
			if EventsBus.ref != null:
				var msg: String = "Lonceng Katedral Cahaya berdentang menandai tengah hari." if slot == &"noon" else "Lonceng Katedral Cahaya berdentang menyambut senja."
				EventsBus.ref.notification_requested.emit(msg)
			if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
				AudioService.ref.play_sfx_id(&"heal")

	for inter: DistrictLifeInteractable in _interactables:
		if is_instance_valid(inter):
			inter.refresh_prompt()

	if force_redraw:
		_queue_all_redraw()


func _queue_all_redraw() -> void:
	if _prop_layer != null:
		_prop_layer.queue_redraw()
	if _sky_layer != null:
		_sky_layer.queue_redraw()
	if _glow_layer != null:
		_glow_layer.queue_redraw()


func spawn_district_burst(pos: Vector2, col: Color) -> void:
	_bursts.append({"pos": pos, "color": col, "t": 0.0, "dur": 1.0})
	if _glow_layer != null:
		_glow_layer.queue_redraw()


func trigger_bird_startle_near(local_pos: Vector2) -> int:
	if _region_id != &"kgate" or _rain_intensity >= 0.45:
		return 0
	var count: int = 0
	for i: int in _birds.size():
		var b: Dictionary = _birds[i]
		var pos: Vector2 = b["pos"] as Vector2
		if int(b["state"]) == BirdState.PERCHED and pos.distance_to(local_pos) < 48.0:
			var away_x: float = 1.0 if pos.x >= local_pos.x else -1.0
			b["state"] = BirdState.FLYING_AWAY
			b["vel"] = Vector2(away_x * 46.0, -52.0)
			b["facing"] = away_x
			b["timer"] = 6.0
			_birds[i] = b
			count += 1
	return count


func get_perched_bird_count() -> int:
	var c: int = 0
	for b: Dictionary in _birds:
		if int(b["state"]) == BirdState.PERCHED:
			c += 1
	return c


func get_interactable_count() -> int:
	return _interactables.size()


func _find_player_local_pos() -> Vector2:
	if _player_ref != null and is_instance_valid(_player_ref):
		return to_local(_player_ref.global_position)
	if _player_lookup_acc > 0.0:
		return Vector2(INF, INF)
	_player_lookup_acc = 1.0
	var tree: SceneTree = get_tree()
	if tree == null:
		return Vector2(INF, INF)
	var p: Node2D = tree.get_first_node_in_group(&"player") as Node2D
	if p == null or not is_instance_valid(p):
		return Vector2(INF, INF)
	_player_ref = p
	return to_local(_player_ref.global_position)


func _process(delta: float) -> void:
	if DisplayServer.get_name() != "headless" and _boot_frames < 2:
		_boot_frames += 1
		if _boot_frames == 2 and _vis_notifier != null and not _vis_notifier.is_on_screen():
			_on_screen = false
			_update_process_mode()
			return
	_t = fmod(_t + delta, 3600.0)
	if _player_lookup_acc > 0.0:
		_player_lookup_acc = maxf(0.0, _player_lookup_acc - delta)
	_poll_acc += delta
	if _poll_acc >= 0.8:
		_poll_acc = 0.0
		_sync_env(false)

	if _bell_pulse > 0.0:
		_bell_pulse = maxf(0.0, _bell_pulse - delta)

	if _region_id == &"kgate":
		_tick_birds(delta)

	if not _bursts.is_empty():
		for bi: int in range(_bursts.size() - 1, -1, -1):
			var b: Dictionary = _bursts[bi]
			var nt: float = float(b["t"]) + delta
			if nt < float(b["dur"]):
				b["t"] = nt
			else:
				_bursts.remove_at(bi)

	_redraw_acc += delta
	if _redraw_acc >= REDRAW_STEP:
		_redraw_acc = 0.0
		_queue_animated_redraw()


func _queue_animated_redraw() -> void:
	if DisplayServer.get_name() == "headless":
		return
	# Hanya redraw layer yang benar-benar beranimasi di distrik aktif (hemat CPU Android 480x270).
	match _region_id:
		&"kgate":
			if _prop_layer != null:
				_prop_layer.queue_redraw() # uap teh hangat
			if _sky_layer != null:
				_sky_layer.queue_redraw() # burung lampu
			if _glow_layer != null and (DistrictLifeDatabase.is_gate_lanterns_lit(_hour, _rain_intensity) or not _bursts.is_empty()):
				_glow_layer.queue_redraw()
		&"kpermukiman":
			if _sky_layer != null and DistrictLifeDatabase.are_butterflies_out(_hour, _rain_intensity):
				_sky_layer.queue_redraw() # kupu-kupu siang
			if _glow_layer != null and (DistrictLifeDatabase.is_gate_lanterns_lit(_hour, _rain_intensity) or _bell_pulse > 0.0 or not _bursts.is_empty()):
				_glow_layer.queue_redraw()
		&"kbawah":
			if _prop_layer != null and DistrictLifeDatabase.is_night_market_open(_hour, _rain_intensity):
				_prop_layer.queue_redraw() # uap kedai malam
			if _glow_layer != null:
				_glow_layer.queue_redraw() # bara pandai besi, lentera tambang, kilau bijih, lentera malam


func _tick_birds(delta: float) -> void:
	var heavy_rain: bool = _rain_intensity >= 0.45
	var ppos: Vector2 = _find_player_local_pos()
	for i: int in _birds.size():
		var b: Dictionary = _birds[i]
		var st: int = int(b["state"])
		var pos: Vector2 = b["pos"] as Vector2
		var home: Vector2 = b["home"] as Vector2
		if st == BirdState.PERCHED:
			b["timer"] = float(b["timer"]) - delta
			if float(b["timer"]) <= 0.0:
				b["facing"] = -float(b["facing"])
				b["timer"] = 2.5 + fposmod(float(b["phase"]) + _t, 2.2)
			if not heavy_rain and ppos.x < 1e9 and pos.distance_to(ppos) < 48.0:
				var away_x: float = 1.0 if pos.x >= ppos.x else -1.0
				b["state"] = BirdState.FLYING_AWAY
				b["vel"] = Vector2(away_x * 46.0, -52.0)
				b["facing"] = away_x
				b["timer"] = 6.0
		elif st == BirdState.FLYING_AWAY:
			var vel: Vector2 = b["vel"] as Vector2
			b["pos"] = pos + vel * delta
			b["timer"] = float(b["timer"]) - delta
			if float(b["timer"]) <= 0.0 and (ppos.x >= 1e9 or home.distance_to(ppos) > 105.0):
				b["state"] = BirdState.RETURNING
				b["pos"] = home + Vector2(-float(b["facing"]) * 66.0, -68.0)
		elif st == BirdState.RETURNING:
			var diff: Vector2 = home - pos
			if diff.length() <= 3.0:
				b["pos"] = home
				b["state"] = BirdState.PERCHED
				b["timer"] = 2.0
			else:
				var dir: Vector2 = diff.normalized()
				b["facing"] = 1.0 if dir.x >= 0.0 else -1.0
				b["pos"] = pos + dir * 56.0 * delta
		_birds[i] = b


func _draw_props(canvas: CanvasItem) -> void:
	match _region_id:
		&"kgate":
			# Meja Pos Log Gerbang & cangkir teh hangat di halaman batu sebelah GateBoard (1154, 616)
			_draw_log_desk(canvas, 1154.0, 616.0, true)
		&"kpermukiman":
			# Bak bunga mawar kayu harum di taman selatan GardenFountain (1186, 766)
			_draw_rose_planter(canvas, 1186.0, 766.0)
		&"kbawah":
			# Meja Buku Shift Tambang di sebelah batu pintu tambang (230, 866)
			_draw_log_desk(canvas, 230.0, 866.0, false)
			# Kedai Yatai Pasar Malam berkanopi & tiang terpadu di halaman batu (504, 744)
			var nm_open: bool = DistrictLifeDatabase.is_night_market_open(_hour, _rain_intensity)
			_draw_night_stall_desk(canvas, KBAWAH_NIGHT_STALL_POS.x, KBAWAH_NIGHT_STALL_POS.y, nm_open)


func _draw_log_desk(canvas: CanvasItem, x: float, y: float, with_tea: bool) -> void:
	canvas.draw_rect(Rect2(x - 10.0, y + 3.0, 21.0, 2.0), COL_SHADOW)
	canvas.draw_rect(Rect2(x - 9.0, y - 9.0, 18.0, 12.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 8.0, y - 8.0, 16.0, 6.0), COL_WOOD_HI)
	canvas.draw_rect(Rect2(x - 8.0, y - 2.0, 2.0, 5.0), COL_WOOD)
	canvas.draw_rect(Rect2(x + 6.0, y - 2.0, 2.0, 5.0), COL_WOOD)
	# Buku log terbuka + garis tinta
	canvas.draw_rect(Rect2(x - 6.0, y - 10.0, 9.0, 6.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 5.0, y - 9.0, 3.0, 4.0), COL_PAPER)
	canvas.draw_rect(Rect2(x - 1.0, y - 9.0, 3.0, 4.0), COL_PAPER)
	canvas.draw_rect(Rect2(x - 5.0, y - 8.0, 3.0, 1.0), COL_INK)
	canvas.draw_rect(Rect2(x - 1.0, y - 7.0, 3.0, 1.0), COL_INK)
	if with_tea:
		canvas.draw_rect(Rect2(x + 4.0, y - 9.0, 3.0, 3.0), COL_WOOD)
		var ph: float = fposmod(_t * 0.7, 1.0)
		canvas.draw_rect(Rect2(roundf(x + 5.0), roundf(y - 10.0 - ph * 4.0), 1.0, 1.0), Color(0.98, 0.96, 0.90, (1.0 - ph) * 0.65))


func _draw_rose_planter(canvas: CanvasItem, x: float, y: float) -> void:
	canvas.draw_rect(Rect2(x - 10.0, y + 3.0, 21.0, 2.0), COL_SHADOW)
	canvas.draw_rect(Rect2(x - 9.0, y - 5.0, 18.0, 8.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 8.0, y - 4.0, 16.0, 2.0), COL_WOOD_HI)
	canvas.draw_rect(Rect2(x - 8.0, y - 2.0, 16.0, 4.0), COL_WOOD)
	canvas.draw_rect(Rect2(x - 7.0, y - 8.0, 14.0, 5.0), Color(0.16, 0.42, 0.20, 1.0))
	canvas.draw_rect(Rect2(x - 6.0, y - 9.0, 12.0, 4.0), COL_LEAF)
	canvas.draw_rect(Rect2(x - 5.0, y - 10.0, 3.0, 3.0), Color(0.84, 0.24, 0.36, 1.0))
	canvas.draw_rect(Rect2(x - 4.0, y - 10.0, 2.0, 2.0), COL_ROSE_PETAL)
	canvas.draw_rect(Rect2(x - 1.0, y - 11.0, 3.0, 3.0), Color(0.84, 0.24, 0.36, 1.0))
	canvas.draw_rect(Rect2(x, y - 11.0, 2.0, 2.0), COL_ROSE_PETAL)
	canvas.draw_rect(Rect2(x + 3.0, y - 10.0, 3.0, 3.0), Color(0.84, 0.24, 0.36, 1.0))
	canvas.draw_rect(Rect2(x + 4.0, y - 10.0, 2.0, 2.0), COL_ROSE_PETAL)


func _draw_night_stall_desk(canvas: CanvasItem, x: float, y: float, is_open: bool) -> void:
	canvas.draw_rect(Rect2(x - 15.0, y + 3.0, 31.0, 2.0), COL_SHADOW)
	# Tiang kanopi terpadu di sudut kiri & kanan lapak (tidak menghalangi jalan utama)
	canvas.draw_rect(Rect2(x - 14.0, y - 27.0, 3.0, 30.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 13.0, y - 26.0, 1.0, 28.0), COL_WOOD_HI)
	canvas.draw_rect(Rect2(x + 11.0, y - 27.0, 3.0, 30.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x + 12.0, y - 26.0, 1.0, 28.0), COL_WOOD_HI)
	# Meja kayu & tirai kain depan
	canvas.draw_rect(Rect2(x - 13.0, y - 10.0, 26.0, 13.0), COL_OUTLINE)
	canvas.draw_rect(Rect2(x - 12.0, y - 9.0, 24.0, 5.0), COL_WOOD_HI)
	canvas.draw_rect(Rect2(x - 12.0, y - 4.0, 24.0, 6.0), Color(0.70, 0.20, 0.18, 1.0) if is_open else Color(0.42, 0.40, 0.36, 1.0))
	if is_open:
		# Aksen lipatan tirai noren & panci kuah hangat + piring sate + uap
		canvas.draw_rect(Rect2(x - 4.0, y - 4.0, 1.0, 6.0), COL_OUTLINE)
		canvas.draw_rect(Rect2(x + 4.0, y - 4.0, 1.0, 6.0), COL_OUTLINE)
		canvas.draw_rect(Rect2(x - 9.0, y - 12.0, 7.0, 5.0), Color(0.22, 0.20, 0.22, 1.0))
		canvas.draw_rect(Rect2(x - 8.0, y - 12.0, 5.0, 2.0), COL_GOLD_WARM)
		canvas.draw_rect(Rect2(x + 2.0, y - 10.0, 7.0, 3.0), COL_PAPER)
		canvas.draw_rect(Rect2(x + 3.0, y - 11.0, 5.0, 2.0), Color(0.76, 0.36, 0.16, 1.0))
		for si: int in 2:
			var ph: float = fposmod(_t * 0.8 + float(si) * 0.5, 1.0)
			canvas.draw_rect(Rect2(roundf(x - 6.0 + float(si) * 2.0), roundf(y - 13.0 - ph * 6.0), 1.0, 1.0), Color(0.98, 0.96, 0.90, (1.0 - ph) * 0.75))


func _draw_sky_and_critters(canvas: CanvasItem) -> void:
	match _region_id:
		&"kgate":
			for st: Dictionary in KGATE_STRANDS:
				_draw_wire(canvas, st["a"] as Vector2, st["b"] as Vector2, float(st["sag"]))
			var heavy_rain: bool = _rain_intensity >= 0.45
			for b: Dictionary in _birds:
				if heavy_rain and int(b["state"]) == BirdState.PERCHED:
					continue
				_draw_bird(canvas, b)
		&"kpermukiman":
			for st2: Dictionary in KPERM_STRANDS:
				_draw_wire(canvas, st2["a"] as Vector2, st2["b"] as Vector2, float(st2["sag"]))
			if DistrictLifeDatabase.are_butterflies_out(_hour, _rain_intensity):
				for bf: Dictionary in KPERM_BUTTERFLIES:
					var anc: Vector2 = bf["anchor"] as Vector2
					var ph: float = float(bf["phase"])
					var col: Color = bf["col"] as Color
					var bx: float = roundf(anc.x + sin(_t * 1.3 + ph) * 14.0)
					var by: float = roundf(anc.y + cos(_t * 1.9 + ph * 1.4) * 8.0)
					var open_w: bool = int(floorf(_t * 9.0 + ph)) % 2 == 0
					if open_w:
						canvas.draw_rect(Rect2(bx - 2.0, by - 1.0, 2.0, 2.0), col)
						canvas.draw_rect(Rect2(bx + 1.0, by - 1.0, 2.0, 2.0), col)
						canvas.draw_rect(Rect2(bx, by, 1.0, 2.0), COL_OUTLINE)
					else:
						canvas.draw_rect(Rect2(bx, by - 1.0, 1.0, 3.0), col)
		&"kbawah":
			# Balok atas & kanopi kain merah-putih Kedai Yatai Pasar Malam
			var sx: float = KBAWAH_NIGHT_STALL_POS.x
			var sy: float = KBAWAH_NIGHT_STALL_POS.y
			var nm_open: bool = DistrictLifeDatabase.is_night_market_open(_hour, _rain_intensity)
			canvas.draw_rect(Rect2(sx - 16.0, sy - 31.0, 32.0, 6.0), COL_OUTLINE)
			canvas.draw_rect(Rect2(sx - 15.0, sy - 30.0, 30.0, 4.0), Color(0.76, 0.22, 0.18, 1.0) if nm_open else Color(0.46, 0.44, 0.40, 1.0))
			if nm_open:
				canvas.draw_rect(Rect2(sx - 11.0, sy - 30.0, 4.0, 4.0), COL_PAPER)
				canvas.draw_rect(Rect2(sx - 2.0, sy - 30.0, 4.0, 4.0), COL_PAPER)
				canvas.draw_rect(Rect2(sx + 7.0, sy - 30.0, 4.0, 4.0), COL_PAPER)
				_draw_wire(canvas, KBAWAH_NIGHT_STRAND_A, KBAWAH_NIGHT_STRAND_B, 2.0)


func _draw_wire(canvas: CanvasItem, a: Vector2, b: Vector2, sag: float) -> void:
	var segs: int = maxi(10, int(a.distance_to(b) * 0.26))
	for si: int in segs:
		var u: float = float(si) / float(segs)
		var wx: float = roundf(lerpf(a.x, b.x, u))
		var wy: float = roundf(lerpf(a.y, b.y, u) + sin(u * PI) * sag)
		canvas.draw_rect(Rect2(wx, wy, 1.0, 1.0), COL_WIRE)


func _draw_bird(canvas: CanvasItem, b: Dictionary) -> void:
	var pos: Vector2 = b["pos"] as Vector2
	var bx: float = roundf(pos.x)
	var by: float = roundf(pos.y)
	var f: float = float(b["facing"])
	if int(b["state"]) == BirdState.PERCHED:
		canvas.draw_rect(Rect2(bx - 2.0, by - 3.0, 4.0, 3.0), COL_BIRD_BODY)
		canvas.draw_rect(Rect2(bx - 1.0, by - 2.0, 2.0, 2.0), COL_BIRD_WING)
		canvas.draw_rect(Rect2(bx + f * 1.0, by - 5.0, 2.0, 2.0), COL_BIRD_BODY)
		canvas.draw_rect(Rect2(bx + f * 3.0, by - 4.0, 1.0, 1.0), COL_BIRD_BEAK)
	else:
		var up: bool = int(floorf(_t * 14.0 + float(b["phase"]))) % 2 == 0
		canvas.draw_rect(Rect2(bx - 2.0, by - 2.0, 4.0, 2.0), COL_BIRD_BODY)
		if up:
			canvas.draw_rect(Rect2(bx - 3.0, by - 4.0, 2.0, 2.0), COL_BIRD_WING)
			canvas.draw_rect(Rect2(bx + 1.0, by - 4.0, 2.0, 2.0), COL_BIRD_WING)
		else:
			canvas.draw_rect(Rect2(bx - 3.0, by, 2.0, 1.0), COL_BIRD_WING)
			canvas.draw_rect(Rect2(bx + 1.0, by, 2.0, 1.0), COL_BIRD_WING)


func _draw_unshaded_glow(canvas: CanvasItem) -> void:
	match _region_id:
		&"kgate":
			if DistrictLifeDatabase.is_gate_lanterns_lit(_hour, _rain_intensity):
				for si: int in KGATE_STRANDS.size():
					var st: Dictionary = KGATE_STRANDS[si]
					_draw_strand_lanterns(canvas, st["a"] as Vector2, st["b"] as Vector2, float(st["sag"]), int(st["bulbs"]), false, si)
		&"kpermukiman":
			if DistrictLifeDatabase.is_gate_lanterns_lit(_hour, _rain_intensity):
				for si2: int in KPERM_STRANDS.size():
					var st2: Dictionary = KPERM_STRANDS[si2]
					_draw_strand_lanterns(canvas, st2["a"] as Vector2, st2["b"] as Vector2, float(st2["sag"]), int(st2["bulbs"]), false, si2)
				var wet_ground: bool = _rain_intensity >= 0.25
				for fi: int in KPERM_FOUNTAIN_LANTERNS.size():
					var fp: Vector2 = KPERM_FOUNTAIN_LANTERNS[fi]
					var lx: float = roundf(fp.x)
					var ly: float = roundf(fp.y)
					var tw_f: float = _crystal_lantern_mod(float(fi) * 1.65 + 2.0)
					canvas.draw_rect(Rect2(lx - 3.0, ly - 3.0, 7.0, 7.0), Color(COL_GOLD_HALO.r, COL_GOLD_HALO.g, COL_GOLD_HALO.b, COL_GOLD_HALO.a * tw_f))
					canvas.draw_rect(Rect2(lx - 1.0, ly - 1.0, 3.0, 3.0), Color(COL_GOLD_WARM.r, COL_GOLD_WARM.g, COL_GOLD_WARM.b, COL_GOLD_WARM.a * tw_f))
					canvas.draw_rect(Rect2(lx, ly, 1.0, 1.0), COL_CRYSTAL_SHIVER if (_story_stage < 17 and tw_f < 0.74) else COL_GOLD_CORE)
					if wet_ground:
						canvas.draw_rect(Rect2(lx - 1.0, ly + 8.0, 3.0, 1.0), Color(COL_GOLD_WARM.r, COL_GOLD_WARM.g, COL_GOLD_WARM.b, 0.24 * tw_f))
			# Gelombang emas Lonceng Katedral saat 12:00 / 18:00
			if _bell_pulse > 0.0:
				var p: float = 1.0 - (_bell_pulse / 1.6)
				var rad: float = 8.0 + p * 46.0
				var ba: float = (1.0 - p) * 0.85
				var bc: Color = Color(1.0, 0.90, 0.44, ba)
				for bi: int in 24:
					var ang: float = float(bi) * (TAU / 24.0)
					var rx: float = roundf(CATHEDRAL_BELL_POS.x + cos(ang) * rad)
					var ry: float = roundf(CATHEDRAL_BELL_POS.y + sin(ang) * rad * 0.72)
					canvas.draw_rect(Rect2(rx, ry, 2.0, 2.0), bc)
		&"kbawah":
			# Percikan tungku WestBlacksmith dan kedua anglo di tangga ArenaHall.
			var f_flick: float = 0.78 + 0.22 * sin(_t * 8.0)
			canvas.draw_rect(Rect2(KBAWAH_FORGE_POS.x - 7.0, KBAWAH_FORGE_POS.y - 5.0, 14.0, 10.0), Color(1.0, 0.48, 0.16, 0.26 * f_flick))
			for brazier: Vector2 in KBAWAH_BRAZIERS:
				canvas.draw_rect(Rect2(brazier.x - 5.0, brazier.y - 4.0, 10.0, 8.0), Color(1.0, 0.56, 0.18, 0.24 * f_flick))
			for ei: int in 5:
				var cyc: float = fposmod(_t * 0.85 + float(ei) * 0.21, 1.0)
				var base_p: Vector2 = KBAWAH_FORGE_POS if (ei % 2 == 0) else KBAWAH_BRAZIERS[ei >> 1]
				var ex: float = roundf(base_p.x - 3.0 + float((ei * 3) % 7) + sin(_t * 4.0 + float(ei)) * 2.0)
				var ey: float = roundf(base_p.y - cyc * 16.0)
				canvas.draw_rect(Rect2(ex, ey, 1.0, 1.0), Color(1.0, 0.82, 0.30, (1.0 - cyc) * 0.94))

			# 2 lentera pilar pintu tambang WestMineEntrance + embusan dingin + kilau bijih gerobak tambang
			for mi: int in KBAWAH_MINE_LANTERNS.size():
				var mp: Vector2 = KBAWAH_MINE_LANTERNS[mi]
				var mx: float = roundf(mp.x)
				var my: float = roundf(mp.y)
				var tw_m: float = _crystal_lantern_mod(float(mi) * 2.3 + 4.0)
				canvas.draw_rect(Rect2(mx - 4.0, my - 4.0, 9.0, 9.0), Color(COL_GOLD_HALO.r, COL_GOLD_HALO.g, COL_GOLD_HALO.b, COL_GOLD_HALO.a * tw_m))
				canvas.draw_rect(Rect2(mx - 1.0, my - 2.0, 3.0, 4.0), Color(COL_GOLD_WARM.r, COL_GOLD_WARM.g, COL_GOLD_WARM.b, COL_GOLD_WARM.a * tw_m))
				canvas.draw_rect(Rect2(mx, my - 1.0, 1.0, 2.0), COL_CRYSTAL_SHIVER if (_story_stage < 17 and tw_m < 0.74) else COL_GOLD_CORE)
			# Butiran hawa dingin lorong tambang (lebih tenang selepas Bab 5)
			var chill_alpha: float = 0.30 if _story_stage >= 18 else 0.62
			var chill_speed: float = 0.28 if _story_stage >= 18 else 0.45
			for ci: int in 3:
				var cph: float = fposmod(_t * chill_speed + float(ci) * 0.33, 1.0)
				var cx: float = roundf(174.0 + float(ci) * 6.0 + sin(_t * 1.8 + float(ci) * 1.4) * 3.0)
				var cy: float = roundf(838.0 + cph * 12.0)
				canvas.draw_rect(Rect2(cx, cy, 1.0, 1.0), Color(COL_MINE_CHILL.r, COL_MINE_CHILL.g, COL_MINE_CHILL.b, sin(cph * PI) * chill_alpha))
			var glint: float = maxf(0.0, sin(_t * 3.0))
			if glint > 0.35:
				canvas.draw_rect(Rect2(KBAWAH_MINECART_POS.x, KBAWAH_MINECART_POS.y, 1.0, 1.0), Color(0.72, 0.94, 1.0, glint))
				canvas.draw_rect(Rect2(KBAWAH_MINECART_POS.x + 5.0, KBAWAH_MINECART_POS.y + 2.0, 1.0, 1.0), Color(1.0, 0.90, 0.48, glint * 0.85))

			# 3 lentera kertas merah-oranye tergantung tepat di bawah kanopi Kedai Yatai
			if DistrictLifeDatabase.is_night_market_open(_hour, _rain_intensity):
				_draw_strand_lanterns(canvas, KBAWAH_NIGHT_STRAND_A, KBAWAH_NIGHT_STRAND_B, 2.0, 3, true, 0)
				if _rain_intensity >= 0.18:
					canvas.draw_rect(Rect2(KBAWAH_NIGHT_STALL_POS.x - 6.0, KBAWAH_NIGHT_STALL_POS.y + 7.0, 4.0, 1.0), Color(COL_RED_LANTERN.r, COL_RED_LANTERN.g, COL_RED_LANTERN.b, 0.24))
					canvas.draw_rect(Rect2(KBAWAH_NIGHT_STALL_POS.x + 3.0, KBAWAH_NIGHT_STALL_POS.y + 7.0, 4.0, 1.0), Color(COL_GOLD_WARM.r, COL_GOLD_WARM.g, COL_GOLD_WARM.b, 0.22))

	# Burst interaksi
	for b: Dictionary in _bursts:
		var prog: float = clampf(float(b["t"]) / maxf(0.1, float(b["dur"])), 0.0, 1.0)
		var pos: Vector2 = b["pos"] as Vector2
		var col: Color = b["color"] as Color
		var fade: float = 1.0 - prog
		var rad: float = 5.0 + prog * 18.0
		for pi: int in 8:
			var ang: float = float(pi) * (TAU / 8.0) + prog * 0.9
			var px: float = roundf(pos.x + cos(ang) * rad)
			var py: float = roundf(pos.y + sin(ang) * rad * 0.65 - prog * 10.0)
			canvas.draw_rect(Rect2(px, py, 2.0, 2.0), Color(col.r, col.g, col.b, fade * 0.92))


func _draw_strand_lanterns(canvas: CanvasItem, a: Vector2, b: Vector2, sag: float, count: int, red_theme: bool, seed_i: int) -> void:
	for li: int in count:
		var u: float = float(li + 1) / float(count + 1)
		var lx: float = roundf(lerpf(a.x, b.x, u))
		var ly: float = roundf(lerpf(a.y, b.y, u) + sin(u * PI) * sag + 2.0)
		var phase: float = float(seed_i * 5 + li) * 1.2
		if red_theme:
			var tw_red: float = 0.86 + 0.14 * sin(_t * 3.8 + phase)
			canvas.draw_rect(Rect2(lx - 4.0, ly - 3.0, 9.0, 9.0), Color(COL_RED_HALO.r, COL_RED_HALO.g, COL_RED_HALO.b, COL_RED_HALO.a * tw_red))
			canvas.draw_rect(Rect2(lx - 2.0, ly - 1.0, 5.0, 6.0), Color(COL_RED_LANTERN.r, COL_RED_LANTERN.g, COL_RED_LANTERN.b, COL_RED_LANTERN.a * tw_red))
			canvas.draw_rect(Rect2(lx - 1.0, ly, 3.0, 3.0), COL_GOLD_CORE)
		else:
			var tw_crys: float = _crystal_lantern_mod(phase)
			canvas.draw_rect(Rect2(lx - 3.0, ly - 3.0, 7.0, 7.0), Color(COL_GOLD_HALO.r, COL_GOLD_HALO.g, COL_GOLD_HALO.b, COL_GOLD_HALO.a * tw_crys))
			canvas.draw_rect(Rect2(lx - 1.0, ly - 1.0, 3.0, 4.0), Color(COL_GOLD_WARM.r, COL_GOLD_WARM.g, COL_GOLD_WARM.b, COL_GOLD_WARM.a * tw_crys))
			var core_c: Color = COL_CRYSTAL_SHIVER if (_story_stage < 17 and tw_crys < 0.74) else COL_GOLD_CORE
			canvas.draw_rect(Rect2(lx, ly, 1.0, 2.0), core_c)

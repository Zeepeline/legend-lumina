class_name AcademyAtmosphereRig
extends Node2D
## Atmosfer magis & hidup khusus Distrik Akademi (kakademi) terinspirasi Witchbrook College:
## - Lingkaran rune praktikum sihir berpendar saat jam kelas hari belajar
## - Untaian lampu gantung hangat (fairy lights) di teras depan, kafe, & gazebo saat senja/malam
## - Burung kampus bertengger di pilar teras & Patung Naga (terbang pergi saat pemain mendekat)
## - Partikel kelopak bunga siang cerah & kunang-kunang senja-malam di sekitar rumah kaca & Kolam Bintang

enum BirdState { PERCHED, FLYING_AWAY, RETURNING }

## Koordinat pilar batu teras & puncak Patung Naga (diverifikasi dari sprite asli kakademi).
const BIRD_PERCHES: Array[Dictionary] = [
	{"pos": Vector2(535.0, 589.0), "kind": "crow"},
	{"pos": Vector2(647.0, 589.0), "kind": "dove"},
	{"pos": Vector2(761.0, 589.0), "kind": "crow"},
	{"pos": Vector2(873.0, 589.0), "kind": "dove"},
	{"pos": Vector2(446.0, 526.0), "kind": "crow"},
]

## Untaian fairy lights melengkung di teras, tepi bawah kanopi payung kafe, & gazebo timur.
const FAIRY_STRANDS: Array[Dictionary] = [
	{"a": Vector2(536.0, 594.0), "b": Vector2(646.0, 594.0), "sag": 6.0, "bulbs": 7},
	{"a": Vector2(762.0, 594.0), "b": Vector2(872.0, 594.0), "sag": 6.0, "bulbs": 7},
	{"a": Vector2(866.0, 688.0), "b": Vector2(944.0, 688.0), "sag": 5.0, "bulbs": 5},
	{"a": Vector2(1248.0, 688.0), "b": Vector2(1326.0, 688.0), "sag": 5.0, "bulbs": 5},
	{"a": Vector2(1048.0, 888.0), "b": Vector2(1144.0, 888.0), "sag": 5.0, "bulbs": 6},
	{"a": Vector2(956.0, 700.0), "b": Vector2(1038.0, 700.0), "sag": 4.0, "bulbs": 5},
]

## Dua lingkaran rune praktikum di halaman utama & mozaik kompas Student Center.
const RUNE_CIRCLES: Array[Dictionary] = [
	{"pos": Vector2(704.0, 548.0), "radius": 22.0, "color": Color(0.95, 0.84, 0.44, 1.0), "accent": Color(0.46, 0.84, 1.0, 1.0)},
	{"pos": Vector2(1096.0, 806.0), "radius": 20.0, "color": Color(0.56, 0.88, 1.0, 1.0), "accent": Color(0.84, 0.66, 1.0, 1.0)},
]

## Zona kelopak bunga siang & kunang-kunang senja-malam.
const FIREFLY_ANCHORS: Array[Vector2] = [
	Vector2(410.0, 430.0),  # Greenhouse
	Vector2(314.0, 796.0),  # Herb garden
	Vector2(886.0, 652.0),  # Student Center West Alcove
	Vector2(1308.0, 652.0), # Student Center East Alcove
]

const ANIMATION_FPS: float = 18.0
const ANIMATION_STEP: float = 1.0 / ANIMATION_FPS
const WEATHER_SAMPLE_STEP: float = 0.25
const WEATHER_SETTLE_SECONDS: float = 8.5
const ACADEMY_BOUNDS: Rect2 = Rect2(0.0, 0.0, 1472.0, 1024.0)
const RUNE_BOUNDS: Rect2 = Rect2(670.0, 510.0, 460.0, 325.0)
const STATIC_DECOR_BOUNDS: Rect2 = Rect2(520.0, 580.0, 820.0, 325.0)
const BIRD_PETAL_BOUNDS: Rect2 = Rect2(250.0, 200.0, 1200.0, 700.0)
const GLOW_BOUNDS: Rect2 = Rect2(280.0, 390.0, 1120.0, 520.0)

const COL_WIRE: Color = Color(0.22, 0.18, 0.16, 0.55)
const COL_WARM_LAMP: Color = Color(1.0, 0.86, 0.46, 1.0)
const COL_SPECIAL_LAMP: Color = Color(1.0, 0.72, 0.56, 1.0)
const COL_BULB_CORE: Color = Color(1.0, 0.97, 0.84, 1.0)
const COL_CRYSTAL_SHIVER: Color = Color(0.72, 0.94, 1.0, 1.0)
const COL_BIRD_FOOT: Color = Color(0.24, 0.18, 0.14, 0.90)
const COL_CROW_BODY: Color = Color(0.16, 0.18, 0.28, 1.0)
const COL_CROW_WING: Color = Color(0.28, 0.34, 0.48, 1.0)
const COL_CROW_BEAK: Color = Color(0.86, 0.68, 0.24, 1.0)
const COL_DOVE_BODY: Color = Color(0.52, 0.56, 0.66, 1.0)
const COL_DOVE_WING: Color = Color(0.32, 0.36, 0.46, 1.0)
const COL_DOVE_BEAK: Color = Color(0.88, 0.56, 0.30, 1.0)

var _t: float = 0.0
var _hour: float = 9.0
var _rain_intensity: float = 0.0
var _is_study_day: bool = true
var _is_special_day: bool = false
var _story_stage: int = 0
var _high_quality: bool = true
var _birds: Array[Dictionary] = []
var _petals: Array[Dictionary] = []
var _fireflies: Array[Dictionary] = []
var _animation_accum: float = 0.0
var _weather_sample_accum: float = 0.0
var _weather_settle_left: float = 0.0
var _player_ref: Node2D = null
var _static_redraw_requests: int = 0
var _animated_redraw_requests: int = 0

var _rune_layer: _RuneFloorLayer = null
var _static_layer: _StaticDecorationLayer = null
var _bird_layer: _BirdAndPetalLayer = null
var _glow_layer: _UnshadedGlowLayer = null
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _on_screen: bool = true
var _boot_frames: int = 0


class _RuneFloorLayer extends Node2D:
	var owner_rig: AcademyAtmosphereRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_runes(self)


class _BirdAndPetalLayer extends Node2D:
	var owner_rig: AcademyAtmosphereRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_birds_and_petals(self)


class _StaticDecorationLayer extends Node2D:
	var owner_rig: AcademyAtmosphereRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_static_decorations(self)


class _UnshadedGlowLayer extends Node2D:
	var owner_rig: AcademyAtmosphereRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_fairy_lights_and_fireflies(self)


func _ready() -> void:
	name = "AcademyAtmosphereRig"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_init_birds()
	_init_particles()

	_rune_layer = _RuneFloorLayer.new()
	_rune_layer.name = "PracticeRuneLayer"
	_rune_layer.z_index = -2
	_rune_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rune_layer.owner_rig = self
	add_child(_rune_layer)

	_static_layer = _StaticDecorationLayer.new()
	_static_layer.name = "StaticFairyLightWires"
	_static_layer.z_index = 6
	_static_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_static_layer.owner_rig = self
	add_child(_static_layer)

	_bird_layer = _BirdAndPetalLayer.new()
	_bird_layer.name = "BirdsAndPetalsLayer"
	_bird_layer.z_index = 6
	_bird_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bird_layer.owner_rig = self
	add_child(_bird_layer)

	_glow_layer = _UnshadedGlowLayer.new()
	_glow_layer.name = "FairyLightsGlowLayer"
	_glow_layer.z_index = 7
	_glow_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_glow_layer.material = NightLightFx.unshaded_material()
	_glow_layer.owner_rig = self
	add_child(_glow_layer)

	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisNotifier"
	_vis_notifier.rect = ACADEMY_BOUNDS
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	_on_screen = true
	_boot_frames = 0

	_sync_env(true)
	_update_process_mode()
	_request_static_redraw()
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


func _init_birds() -> void:
	_birds.clear()
	for i: int in BIRD_PERCHES.size():
		var cfg: Dictionary = BIRD_PERCHES[i]
		var p: Vector2 = cfg["pos"] as Vector2
		_birds.append({
			"home": p,
			"pos": p,
			"vel": Vector2.ZERO,
			"kind": str(cfg["kind"]),
			"state": BirdState.PERCHED,
			"facing": 1.0 if (i % 2 == 0) else -1.0,
			"timer": 1.2 + float(i) * 0.7,
			"phase": float(i) * 1.37,
		})


func _init_particles() -> void:
	_petals.clear()
	for i: int in 14:
		_petals.append({
			"base": Vector2(360.0 + float((i * 73) % 760), 460.0 + float((i * 59) % 410)),
			"speed": 9.0 + float(i % 4) * 3.5,
			"phase": float(i) * 0.91,
			"pink": (i % 3 != 0),
		})
	_fireflies.clear()
	for ai: int in FIREFLY_ANCHORS.size():
		var anchor: Vector2 = FIREFLY_ANCHORS[ai]
		for fi: int in 4:
			var ang: float = float(fi) * 1.57 + float(ai) * 0.6
			_fireflies.append({
				"anchor": anchor + Vector2(cos(ang) * 24.0, sin(ang) * 16.0),
				"phase": float(ai * 4 + fi) * 1.13,
				"gold": (fi % 2 == 0),
			})


func _on_time_changed(_h: float) -> void:
	_sync_env(true)


func _on_day_changed(_d: int, _dow: int) -> void:
	_sync_env(true)


func _on_weather_changed(_mode: StringName) -> void:
	_weather_settle_left = WEATHER_SETTLE_SECONDS
	_weather_sample_accum = WEATHER_SAMPLE_STEP
	_sync_env(true)


func _on_quest_updated() -> void:
	_sync_env(true)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	if high:
		_on_screen = true
		_boot_frames = 0
	_update_process_mode()
	_sync_env(true)


func _on_screen_entered() -> void:
	_on_screen = true
	_update_process_mode()
	_request_animated_redraws()


func _on_screen_exited() -> void:
	if DisplayServer.get_name() == "headless":
		_on_screen = true
		return
	_on_screen = false
	_update_process_mode()


func _is_effectively_on_screen() -> bool:
	return DisplayServer.get_name() == "headless" or _on_screen


func _update_process_mode() -> void:
	set_process(_high_quality and _is_effectively_on_screen())


func _sync_env(force_redraw: bool = false) -> void:
	var prev_hour: float = _hour
	var prev_rain: float = _rain_intensity
	var prev_study: bool = _is_study_day
	var prev_special: bool = _is_special_day
	var prev_stage: int = _story_stage
	if GameStateStore.ref != null:
		_hour = GameStateStore.ref.world_hour
		_is_study_day = GameStateStore.ref.is_academy_study_day()
		_is_special_day = GameStateStore.ref.is_market_day() or (not _is_study_day)
		_story_stage = GameStateStore.ref.story_stage
		_high_quality = GameStateStore.ref.visual_quality_high
	if WeatherOverlay.ref != null:
		_rain_intensity = WeatherOverlay.ref.rain_intensity
	else:
		_rain_intensity = 0.0
	if force_redraw or not is_equal_approx(prev_hour, _hour) or not is_equal_approx(prev_rain, _rain_intensity) or prev_study != _is_study_day or prev_special != _is_special_day or prev_stage != _story_stage:
		_request_animated_redraws()


func _process(delta: float) -> void:
	if DisplayServer.get_name() != "headless" and _boot_frames < 2:
		_boot_frames += 1
		if _boot_frames == 2 and _vis_notifier != null and not _vis_notifier.is_on_screen():
			_on_screen = false
			_update_process_mode()
			return
	var dt: float = minf(delta, 0.10)
	if _weather_settle_left > 0.0:
		_weather_settle_left = maxf(0.0, _weather_settle_left - dt)
		_weather_sample_accum += dt
		if _weather_sample_accum >= WEATHER_SAMPLE_STEP:
			_weather_sample_accum = 0.0
			_sync_weather_intensity()
	_animation_accum += dt
	if _animation_accum < ANIMATION_STEP:
		return
	var step: float = _animation_accum
	_animation_accum = 0.0
	_t = fmod(_t + step, 3600.0)
	_tick_birds(step)
	_update_layer_culling()
	if DisplayServer.get_name() != "headless":
		_request_animated_redraws()


func _sync_weather_intensity() -> void:
	var next_rain: float = WeatherOverlay.ref.rain_intensity if WeatherOverlay.ref != null else 0.0
	if not is_equal_approx(next_rain, _rain_intensity):
		_rain_intensity = next_rain
		_request_animated_redraws()


func _request_static_redraw() -> void:
	if _static_layer != null and is_instance_valid(_static_layer):
		_static_redraw_requests += 1
		_static_layer.queue_redraw()


func _request_animated_redraws() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var visible_rect: Rect2 = _get_visible_local_rect(32.0)
	if _rune_layer != null and _is_bounds_visible(RUNE_BOUNDS, visible_rect):
		_animated_redraw_requests += 1
		_rune_layer.queue_redraw()
	if _bird_layer != null and _is_bounds_visible(BIRD_PETAL_BOUNDS, visible_rect):
		_animated_redraw_requests += 1
		_bird_layer.queue_redraw()
	if _glow_layer != null and _is_bounds_visible(GLOW_BOUNDS, visible_rect):
		_animated_redraw_requests += 1
		_glow_layer.queue_redraw()


func _get_visible_local_rect(margin: float = 0.0) -> Rect2:
	var viewport: Viewport = get_viewport()
	if viewport == null:
		return Rect2()
	var camera: Camera2D = viewport.get_camera_2d()
	if camera == null or camera.zoom.x <= 0.0 or camera.zoom.y <= 0.0:
		return Rect2()
	var half: Vector2 = viewport.get_visible_rect().size / camera.zoom * 0.5 + Vector2(margin, margin)
	var center_local: Vector2 = to_local(camera.get_screen_center_position())
	return Rect2(center_local - half, half * 2.0)


func _is_bounds_visible(bounds: Rect2, visible_rect: Rect2) -> bool:
	return visible_rect.size == Vector2.ZERO or visible_rect.intersects(bounds)


func _update_layer_culling() -> void:
	var visible_rect: Rect2 = _get_visible_local_rect(32.0)
	if visible_rect.size == Vector2.ZERO:
		return
	if _rune_layer != null:
		_rune_layer.visible = visible_rect.intersects(RUNE_BOUNDS)
	if _static_layer != null:
		_static_layer.visible = visible_rect.intersects(STATIC_DECOR_BOUNDS)
	if _bird_layer != null:
		_bird_layer.visible = visible_rect.intersects(BIRD_PETAL_BOUNDS)
	if _glow_layer != null:
		_glow_layer.visible = visible_rect.intersects(GLOW_BOUNDS)


func get_static_redraw_request_count() -> int:
	return _static_redraw_requests


func get_animated_redraw_request_count() -> int:
	return _animated_redraw_requests


func _find_player_local_pos() -> Vector2:
	if _player_ref == null or not is_instance_valid(_player_ref):
		var tree: SceneTree = get_tree()
		if tree == null:
			return Vector2(INF, INF)
		_player_ref = tree.get_first_node_in_group(&"player") as Node2D
	if _player_ref == null or not is_instance_valid(_player_ref):
		return Vector2(INF, INF)
	return to_local(_player_ref.global_position)


func _tick_birds(delta: float) -> void:
	var ppos: Vector2 = _find_player_local_pos()
	var heavy_rain: bool = _rain_intensity >= 0.45
	for i: int in _birds.size():
		var b: Dictionary = _birds[i]
		var st: int = int(b["state"])
		var pos: Vector2 = b["pos"] as Vector2
		var home: Vector2 = b["home"] as Vector2
		if st == BirdState.PERCHED:
			b["timer"] = float(b["timer"]) - delta
			if float(b["timer"]) <= 0.0:
				b["facing"] = -float(b["facing"])
				b["timer"] = 2.4 + fposmod(float(b["phase"]) + _t, 2.8)
			if not heavy_rain and ppos.x < 1e9 and pos.distance_to(ppos) < 46.0:
				var away_x: float = 1.0 if pos.x >= ppos.x else -1.0
				b["state"] = BirdState.FLYING_AWAY
				b["vel"] = Vector2(away_x * 46.0, -52.0)
				b["facing"] = away_x
				b["timer"] = 6.5
		elif st == BirdState.FLYING_AWAY:
			var vel: Vector2 = b["vel"] as Vector2
			pos += vel * delta
			b["pos"] = pos
			b["timer"] = float(b["timer"]) - delta
			if float(b["timer"]) <= 0.0 and (ppos.x >= 1e9 or home.distance_to(ppos) > 104.0):
				b["state"] = BirdState.RETURNING
				b["pos"] = home + Vector2(-float(b["facing"]) * 72.0, -76.0)
		elif st == BirdState.RETURNING:
			var to_home: Vector2 = home - pos
			if to_home.length() <= 3.0:
				b["pos"] = home
				b["state"] = BirdState.PERCHED
				b["timer"] = 2.0
			else:
				var dir: Vector2 = to_home.normalized()
				b["facing"] = 1.0 if dir.x >= 0.0 else -1.0
				b["pos"] = pos + dir * 56.0 * delta
		_birds[i] = b


func trigger_bird_startle_near(local_pos: Vector2) -> int:
	var startled: int = 0
	for i: int in _birds.size():
		var b: Dictionary = _birds[i]
		var pos: Vector2 = b["pos"] as Vector2
		if int(b["state"]) == BirdState.PERCHED and pos.distance_to(local_pos) < 46.0:
			var away_x: float = 1.0 if pos.x >= local_pos.x else -1.0
			b["state"] = BirdState.FLYING_AWAY
			b["vel"] = Vector2(away_x * 46.0, -52.0)
			b["facing"] = away_x
			b["timer"] = 6.5
			_birds[i] = b
			startled += 1
	return startled


func get_perched_bird_count() -> int:
	var c: int = 0
	for b: Dictionary in _birds:
		if int(b["state"]) == BirdState.PERCHED:
			c += 1
	return c


static func practice_rune_alpha(hour: float, is_study_day: bool, rain_intensity: float) -> float:
	if not is_study_day or rain_intensity >= 0.45:
		return 0.10
	var h: float = fposmod(hour, 24.0)
	if h >= 8.0 and h <= 17.2:
		if h < 8.5:
			return lerpf(0.14, 0.72, (h - 8.0) / 0.5)
		if h > 16.5:
			return lerpf(0.72, 0.14, (h - 16.5) / 0.7)
		return 0.72
	return 0.12


static func fairy_light_strength(hour: float, rain_intensity: float, is_special_day: bool) -> float:
	var h: float = fposmod(hour, 24.0)
	var night_k: float = 0.0
	if h >= 18.2 or h < 5.6:
		night_k = 1.0
	elif h >= 16.8:
		night_k = clampf((h - 16.8) / 1.4, 0.0, 1.0)
	elif h < 6.6:
		night_k = clampf(1.0 - (h - 5.6) / 1.0, 0.0, 1.0)
	var rain_k: float = clampf(rain_intensity * 0.75, 0.0, 0.65)
	var base: float = maxf(night_k, rain_k)
	if is_special_day and base > 0.1:
		return minf(1.0, base + 0.14)
	return base


static func firefly_visibility(hour: float, rain_intensity: float) -> float:
	if rain_intensity >= 0.35:
		return 0.0
	var h: float = fposmod(hour, 24.0)
	if h >= 18.2 or h < 4.8:
		return 1.0
	if h >= 17.2:
		return (h - 17.2) / 1.0
	if h < 5.5:
		return 1.0 - (h - 4.8) / 0.7
	return 0.0


static func crystal_lamp_stability(story_stage: int) -> float:
	if story_stage >= 18:
		return 1.0
	if story_stage >= 17:
		return 0.90
	return 0.80


func _crystal_lamp_mod(seed_phase: float) -> float:
	var stability: float = crystal_lamp_stability(_story_stage)
	var h: float = fposmod(_hour, 24.0)
	var is_night: bool = h >= 18.0 or h < 5.8
	if stability >= 0.99:
		return 0.95 + 0.06 * sin(_t * 2.6 + seed_phase)
	var base_dim: float = lerpf(0.86, 0.94, (stability - 0.80) / 0.20) if is_night else 0.93
	var gentle_wave: float = 0.06 * sin(_t * 3.8 + seed_phase)
	var shiver_amp: float = (1.0 - stability) * (0.38 if is_night else 0.16)
	var shiver: float = shiver_amp * sin(_t * 6.8 + seed_phase * 1.6) * sin(_t * 2.2 + seed_phase * 0.7)
	return clampf(base_dim + gentle_wave + shiver, 0.68, 1.0)


func _draw_static_decorations(canvas: CanvasItem) -> void:
	# Gambar seluruh 6 kabel sekali saja ke display list _static_layer;
	# culling layar ditangani per-frame oleh _update_layer_culling().
	for st: Dictionary in FAIRY_STRANDS:
		var a: Vector2 = st["a"] as Vector2
		var b: Vector2 = st["b"] as Vector2
		var sag: float = float(st["sag"])
		var segs: int = maxi(10, int(a.distance_to(b) * 0.35))
		for si: int in segs:
			var u: float = float(si) / float(segs)
			var wx: float = roundf(lerpf(a.x, b.x, u))
			var wy: float = roundf(lerpf(a.y, b.y, u) + sin(u * PI) * sag)
			canvas.draw_rect(Rect2(wx, wy, 1.0, 1.0), COL_WIRE)


func _draw_runes(canvas: CanvasItem) -> void:
	var base_a: float = practice_rune_alpha(_hour, _is_study_day, _rain_intensity)
	var active: bool = base_a > 0.25
	var visible_rect: Rect2 = _get_visible_local_rect(12.0)
	for ri: int in RUNE_CIRCLES.size():
		var rc: Dictionary = RUNE_CIRCLES[ri]
		var center: Vector2 = rc["pos"] as Vector2
		var rad: float = float(rc["radius"])
		if visible_rect.size != Vector2.ZERO and not visible_rect.intersects(Rect2(center - Vector2(rad + 8.0, rad + 20.0), Vector2((rad + 8.0) * 2.0, (rad + 20.0) * 2.0))):
			continue
		var col: Color = rc["color"] as Color
		var acc: Color = rc["accent"] as Color
		var rune_stable: bool = _story_stage >= 18
		var pulse_spd: float = 2.0 if rune_stable else 2.8
		var pulse: float = (0.90 + 0.10 * sin(_t * pulse_spd + float(ri) * 1.7)) if (active and rune_stable) else ((0.84 + 0.16 * sin(_t * pulse_spd + float(ri) * 1.7)) if active else 1.0)
		var a: float = clampf(base_a * pulse * (1.16 if rune_stable else 1.08), 0.0, 0.92)
		var rim_c: Color = Color(0.16, 0.24, 0.48, a * 0.65)
		var main_c: Color = Color(col.r, col.g, col.b, a)
		var acc_c: Color = Color(acc.r, acc.g, acc.b, a * 0.92)
		var ry: float = rad * 0.62

		# Alas pendaran biru-indigo lembut agar cincin rune emas-cyan kontras di atas paving krem
		var steps: int = 40
		for si: int in steps:
			var ang: float = float(si) / float(steps) * TAU
			var ox: float = roundf(center.x + cos(ang) * rad)
			var oy: float = roundf(center.y + sin(ang) * ry)
			canvas.draw_rect(Rect2(ox - 1.0, oy, 3.0, 2.0), rim_c)
			canvas.draw_rect(Rect2(ox, oy, 2.0, 1.0), main_c)
			if si % 2 == 0:
				var ix: float = roundf(center.x + cos(ang) * (rad * 0.66))
				var iy: float = roundf(center.y + sin(ang) * (ry * 0.66))
				canvas.draw_rect(Rect2(ix, iy, 1.0, 1.0), acc_c)

		# 8 titik simpul rune berputar perlahan saat jam kelas aktif
		var spin: float = (_t * 0.35 * (1.0 if ri == 0 else -1.0)) if active else 0.0
		for ni: int in 8:
			var ang2: float = spin + float(ni) * (TAU / 8.0)
			var nx: float = roundf(center.x + cos(ang2) * (rad * 0.84))
			var ny: float = roundf(center.y + sin(ang2) * (ry * 0.84))
			var node_c: Color = acc_c if (ni % 2 == 0) else main_c
			canvas.draw_rect(Rect2(nx - 1.0, ny - 1.0, 3.0, 3.0), rim_c)
			canvas.draw_rect(Rect2(nx, ny, 2.0, 1.0), node_c)

		# Bintang kompas 4-sudut di pusat lingkaran
		var cx: float = roundf(center.x)
		var cy: float = roundf(center.y)
		canvas.draw_rect(Rect2(cx - 6.0, cy - 1.0, 13.0, 3.0), rim_c)
		canvas.draw_rect(Rect2(cx - 1.0, cy - 4.0, 3.0, 9.0), rim_c)
		canvas.draw_rect(Rect2(cx - 5.0, cy, 11.0, 1.0), main_c)
		canvas.draw_rect(Rect2(cx, cy - 3.0, 1.0, 7.0), main_c)
		canvas.draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), Color(1.0, 0.98, 0.86, a))

		# Percikan mana halus naik saat praktikum aktif
		if active:
			for mi: int in 4:
				var mp: float = fposmod(_t * 0.48 + float(mi) * 0.25 + float(ri) * 0.4, 1.0)
				var ma: float = float(mi) * 1.57 + _t * 0.6
				var sway: float = 0.0 if rune_stable else sin(_t * 6.0 + float(mi) * 2.1) * 1.0
				var mx: float = roundf(center.x + cos(ma) * (rad * 0.55) + sway)
				var my: float = roundf(center.y + sin(ma) * (ry * 0.55) - mp * 14.0)
				canvas.draw_rect(Rect2(mx, my, 1.0, 1.0), Color(acc.r, acc.g, acc.b, (1.0 - mp) * 0.85))


func _draw_birds_and_petals(canvas: CanvasItem) -> void:
	var visible_rect: Rect2 = _get_visible_local_rect(12.0)
	# 1) Burung bertengger / terbang (berteduh saat hujan deras)
	var heavy_rain: bool = _rain_intensity >= 0.45
	for b: Dictionary in _birds:
		var state: int = int(b["state"])
		if heavy_rain and state == BirdState.PERCHED:
			continue
		var bird_pos: Vector2 = b["pos"] as Vector2
		if visible_rect.size != Vector2.ZERO and not visible_rect.has_point(bird_pos):
			continue
		_draw_bird(canvas, b)

	# 2) Kelopak bunga siang cerah melayang santai
	var h: float = fposmod(_hour, 24.0)
	if h >= 7.0 and h < 17.4 and _rain_intensity < 0.22:
		for pt: Dictionary in _petals:
			var base: Vector2 = pt["base"] as Vector2
			var spd: float = float(pt["speed"])
			var ph: float = float(pt["phase"])
			var cycle: float = fposmod(_t * 0.08 + ph * 0.19, 1.0)
			var px: float = roundf(base.x + cycle * spd * 4.5 + sin(_t * 1.6 + ph) * 6.0)
			var py: float = roundf(base.y + cycle * 26.0 + cos(_t * 1.9 + ph) * 2.0)
			if visible_rect.size != Vector2.ZERO and not visible_rect.has_point(Vector2(px, py)):
				continue
			var pa: float = sin(cycle * PI) * 0.72
			var pcol: Color = Color(1.0, 0.78, 0.86, pa) if bool(pt["pink"]) else Color(0.98, 0.96, 0.86, pa)
			canvas.draw_rect(Rect2(px, py, 2.0, 1.0), pcol)


func _draw_bird(canvas: CanvasItem, b: Dictionary) -> void:
	var pos: Vector2 = b["pos"] as Vector2
	var bx: float = roundf(pos.x)
	var by: float = roundf(pos.y)
	var f: float = float(b["facing"])
	var is_crow: bool = str(b["kind"]) == "crow"
	var body_c: Color = COL_CROW_BODY if is_crow else COL_DOVE_BODY
	var wing_c: Color = COL_CROW_WING if is_crow else COL_DOVE_WING
	var beak_c: Color = COL_CROW_BEAK if is_crow else COL_DOVE_BEAK
	var st: int = int(b["state"])
	if st == BirdState.PERCHED:
		var hop: float = -1.0 if sin(_t * 3.0 + float(b["phase"])) > 0.96 else 0.0
		# Kaki kecil menapak batu + badan 4x3 + kepala + paruh + ekor
		canvas.draw_rect(Rect2(bx - 1.0, by - 1.0, 1.0, 1.0), COL_BIRD_FOOT)
		canvas.draw_rect(Rect2(bx + 1.0, by - 1.0, 1.0, 1.0), COL_BIRD_FOOT)
		canvas.draw_rect(Rect2(bx - 2.0, by - 4.0 + hop, 4.0, 3.0), body_c)
		canvas.draw_rect(Rect2(bx - 1.0, by - 3.0 + hop, 2.0, 2.0), wing_c)
		canvas.draw_rect(Rect2(bx + f * 1.0, by - 6.0 + hop, 2.0, 2.0), body_c)
		canvas.draw_rect(Rect2(bx + f * 3.0, by - 5.0 + hop, 1.0, 1.0), beak_c)
		canvas.draw_rect(Rect2(bx - f * 3.0, by - 3.0 + hop, 2.0, 1.0), body_c)
	else:
		# Terbang dengan kepakan sayap 2 fase
		var flap_up: bool = int(floorf(_t * 14.0 + float(b["phase"]))) % 2 == 0
		canvas.draw_rect(Rect2(bx - 2.0, by - 2.0, 4.0, 2.0), body_c)
		if flap_up:
			canvas.draw_rect(Rect2(bx - 3.0, by - 4.0, 2.0, 2.0), wing_c)
			canvas.draw_rect(Rect2(bx + 1.0, by - 4.0, 2.0, 2.0), wing_c)
		else:
			canvas.draw_rect(Rect2(bx - 3.0, by, 2.0, 1.0), wing_c)
			canvas.draw_rect(Rect2(bx + 1.0, by, 2.0, 1.0), wing_c)


func _draw_fairy_lights_and_fireflies(canvas: CanvasItem) -> void:
	var visible_rect: Rect2 = _get_visible_local_rect(12.0)
	# 1) Bohlam fairy lights unshaded (menyala hangat menembus gelap malam)
	var fl_str: float = fairy_light_strength(_hour, _rain_intensity, _is_special_day)
	if fl_str > 0.04:
		for si: int in FAIRY_STRANDS.size():
			var st: Dictionary = FAIRY_STRANDS[si]
			var a: Vector2 = st["a"] as Vector2
			var b: Vector2 = st["b"] as Vector2
			var sag: float = float(st["sag"])
			var bulbs: int = int(st["bulbs"])
			var strand_rect: Rect2 = Rect2(a.min(b) - Vector2(4.0, 4.0), (b - a).abs() + Vector2(8.0, sag + 8.0))
			if visible_rect.size != Vector2.ZERO and not visible_rect.intersects(strand_rect):
				continue
			for bi: int in bulbs:
				var u: float = float(bi + 1) / float(bulbs + 1)
				var lx: float = roundf(lerpf(a.x, b.x, u))
				var ly: float = roundf(lerpf(a.y, b.y, u) + sin(u * PI) * sag + 1.0)
				var tw: float = _crystal_lamp_mod(float(si * 7 + bi) * 1.1)
				var br: float = fl_str * tw
				var warm: Color = COL_SPECIAL_LAMP if (_is_special_day and bi % 2 == 1) else COL_WARM_LAMP
				var shiver_low: bool = _story_stage < 17 and tw < 0.76 and ((si + bi) % 2 == 0)
				var core: Color = COL_CRYSTAL_SHIVER if shiver_low else COL_BULB_CORE
				# Halo lembut + inti bohlam 2x2 px tajam
				canvas.draw_rect(Rect2(lx - 2.0, ly - 2.0, 6.0, 6.0), Color(warm.r, warm.g, warm.b, 0.14 * br))
				canvas.draw_rect(Rect2(lx - 1.0, ly - 1.0, 4.0, 4.0), Color(warm.r, warm.g, warm.b, 0.30 * br))
				canvas.draw_rect(Rect2(lx, ly, 2.0, 2.0), Color(core.r, core.g, core.b, 0.96 * br))

	# 2) Kunang-kunang senja-malam di sekitar rumah kaca, kebun herbal, Kolam Bintang, & gazebo
	var ff_vis: float = firefly_visibility(_hour, _rain_intensity)
	if ff_vis > 0.04:
		for ff: Dictionary in _fireflies:
			var anc: Vector2 = ff["anchor"] as Vector2
			var ph: float = float(ff["phase"])
			var glow: float = 0.25 + 0.75 * maxf(0.0, sin(_t * 2.1 + ph))
			var fx: float = roundf(anc.x + sin(_t * 0.9 + ph) * 14.0)
			var fy: float = roundf(anc.y + cos(_t * 1.2 + ph * 1.3) * 9.0)
			if visible_rect.size != Vector2.ZERO and not visible_rect.has_point(Vector2(fx, fy)):
				continue
			var col: Color = Color(1.0, 0.92, 0.48, 1.0) if bool(ff["gold"]) else Color(0.64, 0.98, 0.78, 1.0)
			var a2: float = ff_vis * glow
			canvas.draw_rect(Rect2(fx - 1.0, fy - 1.0, 3.0, 3.0), Color(col.r, col.g, col.b, 0.24 * a2))
			canvas.draw_rect(Rect2(fx, fy, 1.0, 1.0), Color(1.0, 0.99, 0.86, 0.95 * a2))

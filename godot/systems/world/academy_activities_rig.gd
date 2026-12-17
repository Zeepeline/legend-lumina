class_name AcademyActivitiesRig
extends Node2D
## Pengelola visual & titik interaksi 4 aktivitas kampus Akademi Cahaya Lumina (kakademi):
## - Proyeksi rasi bintang & berkas cahaya kubah Observatorium malam cerah
## - 3 petak pot botani di sisi timur Rumah Kaca (3 tahap visual + otomatis tersiram hujan)
## - Titik interaksi Kafe Teh Kampus & 2 Lingkaran Rune Praktikum
## - Efek partikel burst saat interaksi berlangsung
## - Obrolan kampus hidup (AcademyActivitiesDatabase.campus_discussion_for) per titik:
##   2 meja kafe = topik bebas berbeda, Observatorium = topik lentera/prisma/pelabuhan timur,
##   Rumah Kaca = topik lumut lumen Nimas (+ greenhouse_botanical_note di interactable)

const REDRAW_STEP: float = 0.05
const ACADEMY_BOUNDS: Rect2 = Rect2(0.0, 0.0, 1472.0, 1024.0)
const OBSERVATORY_LENS_POS: Vector2 = Vector2(141.0, 504.0)
const OBSERVATORY_CONSTELLATION_POS: Vector2 = Vector2(142.0, 480.0)
const FLOWER_COLS: Array[Color] = [
	Color(1.0, 0.84, 0.34, 1.0),
	Color(0.56, 0.86, 1.0, 1.0),
	Color(1.0, 0.62, 0.78, 1.0),
]

## 3 petak pot botani rapi di koridor paving aman sebelah timur AcadGreenhouseW (410, 418).
const GREENHOUSE_POTS: Array[Vector2] = [
	Vector2(483.0, 384.0),
	Vector2(483.0, 401.0),
	Vector2(483.0, 418.0),
]

const INTERACT_SPECS: Array[Dictionary] = [
	{"name": "InteractObservatory", "kind": &"observatory", "id": &"obs_main", "pos": Vector2(138.0, 604.0), "radius": 34.0},
	{"name": "InteractGreenhouse", "kind": &"greenhouse", "id": &"gh_beds", "pos": Vector2(476.0, 404.0), "radius": 36.0},
	{"name": "InteractCafeE1", "kind": &"cafe", "id": &"cafe_e1", "pos": Vector2(1038.0, 728.0), "radius": 28.0},
	{"name": "InteractCafeE2", "kind": &"cafe", "id": &"cafe_e2", "pos": Vector2(1152.0, 728.0), "radius": 28.0},
	{"name": "InteractRunePlaza", "kind": &"rune", "id": &"rune_plaza", "pos": Vector2(704.0, 548.0), "radius": 28.0},
	{"name": "InteractRunePond", "kind": &"rune", "id": &"rune_pond", "pos": Vector2(1096.0, 806.0), "radius": 28.0},
]

var _t: float = 0.0
var _poll_acc: float = 0.0
var _redraw_acc: float = 0.0
var _high_quality: bool = true
var _hour: float = 9.0
var _day_of_week: int = 0
var _rain_intensity: float = 0.0
var _puddle_wetness: float = 0.0
var _greenhouse_stage: int = 0
var _bursts: Array[Dictionary] = []
var _interactables: Array[AcademyActivityInteractable] = []

var _pot_layer: _GreenhousePotsLayer = null
var _unshaded_fx_layer: _ObservatoryAndBurstLayer = null
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _on_screen: bool = true
var _boot_frames: int = 0

## Indeks awal rotasi obrolan per titik interaksi agar 2 meja kafe tidak menguping topik yang sama.
const DISCUSSION_SLOTS: Dictionary = {
	&"cafe_e1": 0,
	&"cafe_e2": 1,
	&"obs_main": 2,
	&"gh_beds": 3,
}

## Kata kunci tema per jenis aktivitas (kosong = topik apa pun).
const DISCUSSION_KEYWORDS: Dictionary = {
	&"observatory": ["Observatorium", "Lentera", "Prisma"],
	&"greenhouse": ["Lumut", "Rumah Kaca"],
}


static func discussion_slot_for(id: StringName) -> int:
	return int(DISCUSSION_SLOTS.get(id, 0))


## Ambil obrolan kampus dari AcademyActivitiesDatabase yang paling cocok dengan tema titik.
## Rotasi tetap mengikuti hari, jam (slot 6 jam), cuaca, indeks titik, dan langkah baca ulang.
static func pick_campus_discussion(gs: GameStateStore, hour: float, weather_mode: StringName, kind: StringName, id: StringName, step: int = 0) -> Dictionary:
	var base_slot: int = discussion_slot_for(id)
	var step_idx: int = maxi(0, step)
	var keywords: Array = DISCUSSION_KEYWORDS.get(kind, []) as Array
	var total: int = maxi(1, AcademyActivitiesDatabase.ACADEMY_DISCUSSIONS.size())
	var first: Dictionary = AcademyActivitiesDatabase.campus_discussion_for(gs, hour, weather_mode, base_slot + step_idx)
	if keywords.is_empty():
		return first
	var matches: Array[Dictionary] = []
	for i: int in total:
		var spec: Dictionary = AcademyActivitiesDatabase.campus_discussion_for(gs, hour, weather_mode, base_slot + i)
		var hay: String = "%s %s %s" % [str(spec.get("topic", "")), str(spec.get("speakers", "")), str(spec.get("line", ""))]
		var matched: bool = false
		for kw: Variant in keywords:
			if hay.contains(str(kw)):
				matched = true
				break
		if matched:
			matches.append(spec)
	if not matches.is_empty():
		return matches[posmod(step_idx, matches.size())]
	return first


static func format_campus_discussion(spec: Dictionary, lead: String) -> String:
	if spec.is_empty():
		return ""
	return "%s - %s (\"%s\"): %s" % [
		lead,
		str(spec.get("speakers", "Warga kampus")),
		str(spec.get("topic", "Obrolan Kampus")),
		str(spec.get("line", "")),
	]


class _GreenhousePotsLayer extends Node2D:
	var owner_rig: AcademyActivitiesRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_greenhouse_pots(self)


class _ObservatoryAndBurstLayer extends Node2D:
	var owner_rig: AcademyActivitiesRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_observatory_and_bursts(self)


func _ready() -> void:
	name = "AcademyActivitiesRig"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_pot_layer = _GreenhousePotsLayer.new()
	_pot_layer.name = "GreenhousePotsLayer"
	_pot_layer.z_index = 1
	_pot_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pot_layer.owner_rig = self
	add_child(_pot_layer)

	_unshaded_fx_layer = _ObservatoryAndBurstLayer.new()
	_unshaded_fx_layer.name = "ObservatoryAndBurstLayer"
	_unshaded_fx_layer.z_index = 8
	_unshaded_fx_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_unshaded_fx_layer.material = NightLightFx.unshaded_material()
	_unshaded_fx_layer.owner_rig = self
	add_child(_unshaded_fx_layer)

	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisNotifier"
	_vis_notifier.rect = ACADEMY_BOUNDS
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	_on_screen = true
	_boot_frames = 0

	_spawn_interactables()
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
	if _vis_notifier != null:
		if _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.disconnect(_on_screen_entered)
		if _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.disconnect(_on_screen_exited)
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
	for spec: Dictionary in INTERACT_SPECS:
		var node_name: String = str(spec["name"])
		var existing: AcademyActivityInteractable = get_node_or_null(node_name) as AcademyActivityInteractable
		if existing != null:
			_interactables.append(existing)
			continue
		var inter: AcademyActivityInteractable = AcademyActivityInteractable.new()
		inter.name = node_name
		inter.position = spec["pos"] as Vector2
		inter.configure(spec["kind"] as StringName, spec["id"] as StringName, self)
		var cs: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = float(spec["radius"])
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


func _on_quality_changed(_high: bool) -> void:
	_sync_state(true)
	if _high_quality:
		_on_screen = true
		_boot_frames = 0
	_update_process_mode()


func _on_screen_entered() -> void:
	_on_screen = true
	_update_process_mode()
	if _pot_layer != null:
		_pot_layer.queue_redraw()
	if _unshaded_fx_layer != null:
		_unshaded_fx_layer.queue_redraw()


func _on_screen_exited() -> void:
	if DisplayServer.get_name() == "headless":
		_on_screen = true
		return
	_on_screen = false
	_update_process_mode()


func _is_effectively_on_screen() -> bool:
	return DisplayServer.get_name() == "headless" or _on_screen


func _update_process_mode() -> void:
	set_process(_high_quality and _is_effectively_on_screen() and DisplayServer.get_name() != "headless")


func _sync_state(force_redraw: bool) -> void:
	var prev_stage: int = _greenhouse_stage
	var prev_rain: float = _rain_intensity
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		_hour = gs.world_hour
		_day_of_week = gs.day_of_week()
		_high_quality = gs.visual_quality_high
	if WeatherOverlay.ref != null:
		_rain_intensity = WeatherOverlay.ref.rain_intensity
		_puddle_wetness = WeatherOverlay.ref.puddle_wetness
	else:
		_rain_intensity = 0.0
		_puddle_wetness = 0.0

	var gh_res: Dictionary = AcademyActivitiesDatabase.resolve_greenhouse_stage(gs, _rain_intensity, _puddle_wetness)
	_greenhouse_stage = int(gh_res["stage"])
	if bool(gh_res["auto_watered"]):
		spawn_activity_burst(&"water", Vector2(478.0, 401.0), Color(0.46, 0.84, 1.0, 1.0))
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit("Hujan otomatis menyiram petak herba Rumah Kaca Akademi!")

	for inter: AcademyActivityInteractable in _interactables:
		if is_instance_valid(inter):
			inter.refresh_prompt()

	if force_redraw or prev_stage != _greenhouse_stage or absf(prev_rain - _rain_intensity) > 0.04:
		if _pot_layer != null:
			_pot_layer.queue_redraw()
		if _unshaded_fx_layer != null:
			_unshaded_fx_layer.queue_redraw()


func spawn_activity_burst(kind: StringName, pos: Vector2, col: Color) -> void:
	if not _high_quality or DisplayServer.get_name() == "headless":
		return
	_bursts.append({
		"kind": kind,
		"pos": pos,
		"color": col,
		"t": 0.0,
		"dur": 1.1,
	})
	if _unshaded_fx_layer != null:
		_unshaded_fx_layer.queue_redraw()


func get_greenhouse_stage() -> int:
	return _greenhouse_stage


func get_interactable_count() -> int:
	return _interactables.size()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if DisplayServer.get_name() != "headless" and _boot_frames < 2:
		_boot_frames += 1
		if _boot_frames == 2 and _vis_notifier != null and not _vis_notifier.is_on_screen():
			_on_screen = false
			_update_process_mode()
			return
	if not _is_effectively_on_screen():
		return
	_t = fmod(_t + delta, 3600.0)
	_poll_acc += delta
	if _poll_acc >= 0.75:
		_poll_acc = 0.0
		_sync_state(false)

	if not _bursts.is_empty():
		var kept: Array[Dictionary] = []
		for b: Dictionary in _bursts:
			var nt: float = float(b["t"]) + delta
			if nt < float(b["dur"]):
				b["t"] = nt
				kept.append(b)
		_bursts = kept

	_redraw_acc += delta
	if _redraw_acc >= REDRAW_STEP:
		_redraw_acc = 0.0
		if _pot_layer != null and _greenhouse_stage >= 1:
			_pot_layer.queue_redraw()
		if _unshaded_fx_layer != null and (AcademyActivitiesDatabase.is_observatory_clear_night(_hour, _rain_intensity) or not _bursts.is_empty()):
			_unshaded_fx_layer.queue_redraw()


func _draw_greenhouse_pots(canvas: CanvasItem) -> void:
	for pi: int in GREENHOUSE_POTS.size():
		var p: Vector2 = GREENHOUSE_POTS[pi]
		var x: float = roundf(p.x)
		var y: float = roundf(p.y)
		# Bayangan & kotak pot kayu-terakota (14x10 px) beroutline tajam
		canvas.draw_rect(Rect2(x - 7.0, y + 3.0, 15.0, 2.0), Color(0.08, 0.06, 0.05, 0.30))
		canvas.draw_rect(Rect2(x - 7.0, y - 5.0, 14.0, 9.0), Color(0.18, 0.11, 0.07, 1.0))
		canvas.draw_rect(Rect2(x - 6.0, y - 4.0, 12.0, 7.0), Color(0.60, 0.36, 0.20, 1.0))
		canvas.draw_rect(Rect2(x - 6.0, y - 4.0, 12.0, 1.0), Color(0.76, 0.50, 0.30, 1.0))

		# Tanah: kering cokelat muda (tahap 0) vs lembap gelap (tahap 1 & 2)
		var soil_col: Color = Color(0.54, 0.40, 0.25, 1.0) if _greenhouse_stage == 0 else Color(0.26, 0.18, 0.12, 1.0)
		canvas.draw_rect(Rect2(x - 5.0, y - 3.0, 10.0, 4.0), soil_col)

		if _greenhouse_stage == 0:
			# Tahap 0: tunas kecil kering
			var dry_leaf: Color = Color(0.48, 0.64, 0.32, 1.0)
			canvas.draw_rect(Rect2(x - 3.0, y - 5.0, 2.0, 3.0), dry_leaf)
			canvas.draw_rect(Rect2(x + 1.0, y - 4.0, 2.0, 2.0), dry_leaf)
		elif _greenhouse_stage == 1:
			# Tahap 1: daun hijau segar + kilau tetes air embun
			var leaf_d: Color = Color(0.16, 0.48, 0.24, 1.0)
			var leaf_l: Color = Color(0.38, 0.78, 0.36, 1.0)
			canvas.draw_rect(Rect2(x - 4.0, y - 7.0, 4.0, 5.0), leaf_d)
			canvas.draw_rect(Rect2(x - 3.0, y - 8.0, 3.0, 4.0), leaf_l)
			canvas.draw_rect(Rect2(x + 1.0, y - 6.0, 4.0, 4.0), leaf_d)
			canvas.draw_rect(Rect2(x + 1.0, y - 7.0, 3.0, 3.0), leaf_l)
			var drop_y: float = roundf(y - 9.0 + fposmod(_t * 1.4 + float(pi) * 0.37, 1.0) * 5.0)
			var drop_a: float = 0.45 + 0.50 * absf(sin(_t * 3.0 + float(pi)))
			canvas.draw_rect(Rect2(x - 1.0, drop_y, 1.0, 2.0), Color(0.56, 0.90, 1.0, drop_a))
			canvas.draw_rect(Rect2(x + 3.0, y - 5.0, 1.0, 1.0), Color(0.76, 0.96, 1.0, drop_a))
		else:
			# Tahap 2: rimbun mekar penuh + bunga warna-warni + kilau siap panen
			var leaf_d: Color = Color(0.14, 0.46, 0.22, 1.0)
			var leaf_l: Color = Color(0.36, 0.80, 0.38, 1.0)
			canvas.draw_rect(Rect2(x - 5.0, y - 8.0, 10.0, 6.0), leaf_d)
			canvas.draw_rect(Rect2(x - 4.0, y - 9.0, 8.0, 5.0), leaf_l)
			var fc: Color = FLOWER_COLS[pi % FLOWER_COLS.size()]
			var fc2: Color = FLOWER_COLS[(pi + 1) % FLOWER_COLS.size()]
			canvas.draw_rect(Rect2(x - 4.0, y - 10.0, 3.0, 3.0), fc)
			canvas.draw_rect(Rect2(x - 3.0, y - 9.0, 1.0, 1.0), Color(1.0, 0.98, 0.84, 1.0))
			canvas.draw_rect(Rect2(x + 1.0, y - 9.0, 3.0, 3.0), fc2)
			canvas.draw_rect(Rect2(x + 2.0, y - 8.0, 1.0, 1.0), Color(1.0, 0.98, 0.84, 1.0))
			# Kilau siap panen berkelip di atas pot
			var sp: float = 0.35 + 0.65 * maxf(0.0, sin(_t * 3.4 + float(pi) * 1.9))
			var sx: float = roundf(x + sin(_t * 1.5 + float(pi)) * 3.0)
			var sy: float = roundf(y - 13.0 - sp * 2.0)
			canvas.draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 0.96, 0.66, sp))
			if sp > 0.65:
				canvas.draw_rect(Rect2(sx - 1.0, sy, 3.0, 1.0), Color(1.0, 0.96, 0.66, sp * 0.45))
				canvas.draw_rect(Rect2(sx, sy - 1.0, 1.0, 3.0), Color(1.0, 0.96, 0.66, sp * 0.45))


func _draw_observatory_and_bursts(canvas: CanvasItem) -> void:
	# 1) Observatorium Bintang malam cerah: berkas lensa + proyeksi miniatur rasi bintang harian
	if AcademyActivitiesDatabase.is_observatory_clear_night(_hour, _rain_intensity):
		var spec: Dictionary = AcademyActivitiesDatabase.constellation_for_day(_day_of_week)
		var rcol: Color = spec["color"] as Color
		var breathe: float = 0.82 + 0.18 * sin(_t * 2.2)

		# Pendaran lembut di 2 jendela kecil menara observatorium (AcadObservatoryW di 123, 600)
		canvas.draw_rect(Rect2(93.0, 560.0, 6.0, 9.0), Color(1.0, 0.84, 0.44, 0.34 * breathe))
		canvas.draw_rect(Rect2(113.0, 568.0, 7.0, 9.0), Color(1.0, 0.84, 0.44, 0.36 * breathe))

		# Berkas cahaya kubah bertingkat piksel dari lensa (141, 504) menuju proyeksi rasi (152, 468)
		for bi: int in 7:
			var u: float = float(bi) / 6.0
			var bx: float = roundf(lerpf(OBSERVATORY_LENS_POS.x, OBSERVATORY_CONSTELLATION_POS.x, u))
			var by: float = roundf(lerpf(OBSERVATORY_LENS_POS.y, OBSERVATORY_CONSTELLATION_POS.y + 8.0, u))
			var bw: float = roundf(lerpf(4.0, 22.0, u))
			var ba: float = (1.0 - u * 0.55) * 0.14 * breathe
			canvas.draw_rect(Rect2(bx - floorf(bw * 0.5), by - 2.0, bw, 5.0), Color(rcol.r, rcol.g, rcol.b, ba))

		# Lensa kuningan berpendar cyan-emas
		canvas.draw_rect(Rect2(OBSERVATORY_LENS_POS.x - 2.0, OBSERVATORY_LENS_POS.y - 2.0, 5.0, 5.0), Color(rcol.r, rcol.g, rcol.b, 0.42 * breathe))
		canvas.draw_rect(Rect2(OBSERVATORY_LENS_POS.x - 1.0, OBSERVATORY_LENS_POS.y - 1.0, 3.0, 3.0), Color(1.0, 0.98, 0.88, 0.92 * breathe))

		# Proyeksi miniatur rasi bintang (garis penghubung tipis + bintang berdenyut)
		var center: Vector2 = OBSERVATORY_CONSTELLATION_POS + Vector2(0.0, roundf(sin(_t * 1.4) * 1.2))
		var stars: Array = spec["stars"] as Array
		var edges: Array = spec["edges"] as Array
		var line_col: Color = Color(rcol.r, rcol.g, rcol.b, 0.72 * breathe)
		for ed_v: Variant in edges:
			var ed: Array = ed_v as Array
			var sa: Vector2 = center + (stars[int(ed[0])] as Vector2)
			var sb: Vector2 = center + (stars[int(ed[1])] as Vector2)
			var steps: int = maxi(4, int(sa.distance_to(sb) * 0.7))
			for si: int in steps:
				var u2: float = float(si) / float(steps)
				var lx: float = roundf(lerpf(sa.x, sb.x, u2))
				var ly: float = roundf(lerpf(sa.y, sb.y, u2))
				canvas.draw_rect(Rect2(lx, ly, 1.0, 1.0), line_col)
		for si: int in stars.size():
			var sp: Vector2 = center + (stars[si] as Vector2)
			var sx: float = roundf(sp.x)
			var sy: float = roundf(sp.y)
			var tw: float = 0.72 + 0.28 * sin(_t * 3.8 + float(si) * 1.5)
			canvas.draw_rect(Rect2(sx - 1.0, sy - 1.0, 3.0, 3.0), Color(rcol.r, rcol.g, rcol.b, 0.34 * tw))
			canvas.draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 0.99, 0.90, 0.98 * tw))
			if si == 0:
				canvas.draw_rect(Rect2(sx - 2.0, sy, 5.0, 1.0), Color(rcol.r, rcol.g, rcol.b, 0.45 * tw))
				canvas.draw_rect(Rect2(sx, sy - 2.0, 1.0, 5.0), Color(rcol.r, rcol.g, rcol.b, 0.45 * tw))

	# 2) Burst partikel saat interaksi berlangsung
	for b: Dictionary in _bursts:
		var prog: float = clampf(float(b["t"]) / maxf(0.1, float(b["dur"])), 0.0, 1.0)
		var pos: Vector2 = b["pos"] as Vector2
		var col: Color = b["color"] as Color
		var fade: float = 1.0 - prog
		var rad: float = 6.0 + prog * 22.0
		for pi: int in 8:
			var ang: float = float(pi) * (TAU / 8.0) + prog * 1.2
			var px: float = roundf(pos.x + cos(ang) * rad)
			var py: float = roundf(pos.y + sin(ang) * rad * 0.65 - prog * 10.0)
			canvas.draw_rect(Rect2(px, py, 2.0, 2.0), Color(col.r, col.g, col.b, fade * 0.92))

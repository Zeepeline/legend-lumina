class_name DeepwoodAtmosphere
extends Node2D
## Atmosfer Hutan Dalam (T-29):
## - Berkas cahaya matahari siang/sore cerah & berkas bulan perak lembut malam cerah (0 sunbeam malam/hujan!)
## - Pita kabut pixel-stepped organik berlapis lembut (bukan kotak persegi kaku)
## - Kunang-kunang hanya aktif saat senja/malam tidak hujan deras; tidur 0% CPU di mode Hemat.
## - Lumut lumen rimba purba (S15): bercak pendar teal kecil di kaki pohon tua, menyala lembut mulai
##   sore & penuh di malam hari. Lapisan terpisah di bawah YSorted (z absolut -4) supaya tidak pernah
##   menutupi pemain/musuh, digambar ulang 10x/dtk & di-cull ke layar (tajam di 480×270).
## - Dunia bereaksi: setelah markas Kapten Bandit dibersihkan (`boss_slaver_captain`) rimba terasa
##   lega & hangat tipis (kabut menipis, berkas cahaya sedikit lebih emas); lega penuh setelah Ratu Laba-laba.

const SUNBEAMS: Array[Dictionary] = [
	{"pos": Vector2(560.0, 355.0), "w": 110.0, "h": 240.0, "col": Color(0.95, 1.0, 0.72, 0.13)},
	{"pos": Vector2(1310.0, 795.0), "w": 92.0, "h": 210.0, "col": Color(0.90, 0.98, 0.72, 0.11)},
	{"pos": Vector2(1820.0, 1320.0), "w": 100.0, "h": 220.0, "col": Color(0.65, 0.96, 0.88, 0.11)},
	{"pos": Vector2(2260.0, 402.0), "w": 84.0, "h": 195.0, "col": Color(0.96, 1.0, 0.78, 0.12)},
	{"pos": Vector2(1460.0, 215.0), "w": 68.0, "h": 170.0, "col": Color(0.76, 0.86, 1.0, 0.12)},
]

const MIST_BANDS: Array[Dictionary] = [
	{"pos": Vector2(620.0, 520.0), "w": 360.0, "h": 54.0, "speed": 7.0, "phase": 0.4},
	{"pos": Vector2(1240.0, 960.0), "w": 420.0, "h": 62.0, "speed": 5.5, "phase": 1.8},
	{"pos": Vector2(1780.0, 1180.0), "w": 380.0, "h": 56.0, "speed": 6.2, "phase": 3.1},
	{"pos": Vector2(960.0, 1380.0), "w": 400.0, "h": 60.0, "speed": 5.0, "phase": 4.5},
	{"pos": Vector2(1940.0, 560.0), "w": 340.0, "h": 52.0, "speed": 6.8, "phase": 2.3},
]

var fireflies_active: bool = false
var _time: float = 0.0
var _spores: CPUParticles2D = null
var _sync_accum: float = 0.0
var _redraw_accum: float = 0.0
var _cached_snap: Dictionary = {}
var _relief_cur: float = -1.0
var _moss_layer: _LumenMossLayer = null
var _moss_accum: float = 0.0
var _blue_flies: Array[Dictionary] = []
var _blue_nodes: Array[_BlueFireflyNode] = []
var _blue_mat: CanvasItemMaterial = null
var _blue_lights: Array[PointLight2D] = []
var _blue_accum: float = 0.0
var _blue_strength: float = 0.0
var _entry_fade: float = 0.0
var _top_light_pos: PackedVector2Array = PackedVector2Array()
var _top_light_e: PackedFloat32Array = PackedFloat32Array()
var _top_light_d2: PackedFloat32Array = PackedFloat32Array()
var _beam_pts: PackedVector2Array = PackedVector2Array()
var _beam_cols: PackedColorArray = PackedColorArray()
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _on_screen: bool = true
var _boot_frames: int = 0

static var _blue_light_tex: Texture2D = null

const REDRAW_STEP: float = 0.055
const BLUE_FIREFLY_COUNT: int = 44
const BLUE_LIGHT_POOL_SIZE: int = 6
const ENTRY_FADE_SEC: float = 3.2
const DEEPWOOD_SIZE: Vector2 = Vector2(2400.0, 1792.0)
const MOSS_MAX_PATCHES: int = 48
const MOSS_TREE_STRIDE: int = 4
const RELIEF_SPEED: float = 0.25
const MOSS_SPECKS: Array[Vector2] = [
	Vector2(-3.0, -1.0), Vector2(2.0, -1.0), Vector2(-1.0, 1.0), Vector2(4.0, 0.0), Vector2(-5.0, 0.0),
]


## Tekstur gradien radial putih murni (di-tint oleh PointLight2D biru tanpa tercampur oranye).
static func get_blue_light_texture() -> Texture2D:
	if _blue_light_tex == null:
		var grad: Gradient = Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 0.34, 0.70, 1.0])
		grad.colors = PackedColorArray([
			Color(1.0, 1.0, 1.0, 1.0),
			Color(1.0, 1.0, 1.0, 0.46),
			Color(1.0, 1.0, 1.0, 0.12),
			Color(1.0, 1.0, 1.0, 0.0),
		])
		var gtex: GradientTexture2D = GradientTexture2D.new()
		gtex.width = 96
		gtex.height = 96
		gtex.fill = GradientTexture2D.FILL_RADIAL
		gtex.fill_from = Vector2(0.5, 0.5)
		gtex.fill_to = Vector2(1.0, 0.5)
		gtex.gradient = grad
		_blue_light_tex = gtex
	return _blue_light_tex


## Satu kunang-kunang biru ringan yang ikut YSort bersama batang/tajuk pohon & karakter.
## position.y = pijakan tanah untuk urutan YSort; visual digambar melayang di -alt_y.
class _BlueFireflyNode extends Node2D:
	var alt_y: float = 16.0
	var halo_col: Color = Color(0.24, 0.72, 1.0, 1.0)
	var core_col: Color = Color(0.90, 0.98, 1.0, 1.0)
	var glow_alpha: float = 0.0

	func _draw() -> void:
		if glow_alpha < 0.05:
			return
		var py: float = -roundf(alt_y)
		var hc: Color = Color(halo_col.r, halo_col.g, halo_col.b, glow_alpha * 0.28)
		draw_rect(Rect2(-1.0, py, 3.0, 1.0), hc)
		draw_rect(Rect2(0.0, py - 1.0, 1.0, 3.0), hc)
		draw_rect(Rect2(0.0, py, 1.0, 1.0), Color(core_col.r, core_col.g, core_col.b, minf(1.0, glow_alpha * 0.96)))


static func _blue_fly_ground_pos(f: Dictionary, t: float) -> Vector2:
	var ph: float = float(f["ph"])
	var spd: float = float(f["spd"])
	return Vector2(
		roundf(float(f["cx"]) + cos(t * spd + ph) * float(f["rx"])),
		roundf(float(f["cy"]) + sin(t * spd * 1.32 + ph * 1.4) * float(f["ry"]))
	)


static func _blue_fly_glow(f: Dictionary, t: float) -> float:
	var period: float = float(f["period"])
	var on_dur: float = float(f["on_dur"])
	var ph: float = float(f["ph"])
	var cycle_t: float = fposmod(t + ph, period)
	if cycle_t >= on_dur:
		return 0.0
	var u: float = cycle_t / on_dur
	var env: float = sin(u * PI)
	return env * env * (0.86 + 0.14 * sin(t * 3.2 + ph))


## Bercak lumut lumen pixel-stepped di kaki pohon (additive + unshaded agar berpendar di malam gelap).
class _LumenMossLayer extends Node2D:
	var patches: Array[Dictionary] = []
	var anim_t: float = 0.0
	var lumen_k: float = 0.0
	var relief_k: float = 0.0

	func _draw() -> void:
		if lumen_k <= 0.01 or patches.is_empty():
			return
		var inv: Transform2D = get_global_transform_with_canvas().affine_inverse()
		var view: Rect2 = (inv * get_viewport_rect()).grow(24.0)
		var teal: Color = Color(0.34, 1.0, 0.78).lerp(Color(0.62, 1.0, 0.66), relief_k * 0.35)
		var blue: Color = Color(0.42, 0.86, 1.0).lerp(Color(0.60, 0.96, 0.84), relief_k * 0.35)
		for pd: Dictionary in patches:
			var p: Vector2 = pd["pos"] as Vector2
			if not view.has_point(p):
				continue
			var ph: float = float(pd["phase"])
			var s: float = float(pd["size"])
			var col: Color = blue if int(pd["tint"]) == 1 else teal
			var breathe: float = 0.80 + 0.20 * sin(anim_t * 0.9 + ph)
			var k: float = lumen_k * breathe
			ExplorationJuiceFx.draw_pixel_filled_ellipse(self, p, roundf(9.0 * s), roundf(4.0 * s), Color(col.r, col.g, col.b, 0.060 * k))
			ExplorationJuiceFx.draw_pixel_filled_ellipse(self, p, roundf(5.0 * s), roundf(2.0 * s), Color(col.r, col.g, col.b, 0.120 * k))
			# Bintik spora lumut berkedip bergiliran (1 px tajam)
			for si: int in MOSS_SPECKS.size():
				var tw: float = 0.5 + 0.5 * sin(anim_t * 2.1 + ph * 1.7 + float(si) * 1.9)
				if tw < 0.35:
					continue
				var off: Vector2 = MOSS_SPECKS[si] * s
				draw_rect(
					Rect2(roundf(p.x + off.x), roundf(p.y + off.y), 1.0, 1.0),
					Color(minf(1.0, col.r + 0.35), 1.0, minf(1.0, col.b + 0.12), 0.55 * tw * lumen_k)
				)


func _ready() -> void:
	z_index = 40
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_beam_pts.resize(4)
	_beam_cols.resize(4)
	_relief_cur = _relief_target()
	_setup_moss_layer()
	_setup_blue_fireflies()
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisNotifier"
	_vis_notifier.rect = Rect2(0.0, 0.0, DEEPWOOD_SIZE.x, DEEPWOOD_SIZE.y)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	_on_screen = true
	_boot_frames = 0
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_env_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_env_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_env_changed):
			EventsBus.ref.weather_changed.connect(_on_env_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_env_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_env_changed)
	sync_atmosphere_state()


func _exit_tree() -> void:
	for n: _BlueFireflyNode in _blue_nodes:
		if is_instance_valid(n) and n.get_parent() != self:
			n.queue_free()
	_blue_nodes.clear()
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_env_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_env_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_env_changed):
			EventsBus.ref.weather_changed.disconnect(_on_env_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_env_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_env_changed)


func _on_screen_entered() -> void:
	_on_screen = true
	sync_atmosphere_state()


func _on_screen_exited() -> void:
	if DisplayServer.get_name() == "headless":
		_on_screen = true
		return
	_on_screen = false
	sync_atmosphere_state()


func _is_effectively_on_screen() -> bool:
	return DisplayServer.get_name() == "headless" or _on_screen


func _on_env_changed(_arg: Variant = null) -> void:
	if _is_high_quality() and not visible:
		_on_screen = true
		_boot_frames = 0
	sync_atmosphere_state()


func _is_high_quality() -> bool:
	return GameStateStore.ref == null or GameStateStore.ref.visual_quality_high


func _current_hour() -> float:
	return GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0


func _current_rain_w() -> float:
	if WeatherOverlay.ref == null:
		return 0.0
	if WeatherOverlay.ref.weather_mode == &"rain":
		return maxf(WeatherOverlay.ref.get_rain_intensity(), 0.85)
	return WeatherOverlay.ref.get_rain_intensity()


func _is_cleared() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	return gs != null and bool(gs.flags.get("boss_slaver_captain", false)) and bool(gs.flags.get("boss_squeen", false))


## Kelegaan rimba bertahap: markas Kapten Bandit bersih = 0,6; Ratu Laba-laba juga tumbang = 1,0.
func _relief_target() -> float:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or not bool(gs.flags.get("boss_slaver_captain", false)):
		return 0.0
	return 1.0 if bool(gs.flags.get("boss_squeen", false)) else 0.6


func _relief_k() -> float:
	return _relief_cur if _relief_cur >= 0.0 else _relief_target()


## Pendar lumut lumen: nol di siang, merekah mulai sore (15.5), penuh saat malam; hujan meredupkan.
func _lumen_k(h: float, rain_w: float) -> float:
	var dusk: float = clampf((h - 15.5) / 3.0, 0.0, 1.0) if h >= 12.0 else 0.0
	var k: float = maxf(dusk, NightLightFx.night_factor(h))
	return k * clampf(1.0 - rain_w * 0.35, 0.0, 1.0)


func _write_visual_state_snapshot(out: Dictionary) -> void:
	var high_q: bool = _is_high_quality()
	var h: float = _current_hour()
	var rain_w: float = _current_rain_w()
	var sun_k: float = 0.0
	if h >= 6.5 and h < 18.5:
		sun_k = sin(((h - 6.5) / 12.0) * PI) * clampf(1.0 - rain_w * 1.15, 0.0, 1.0)
	var moon_k: float = 0.0
	if h >= 20.0 or h < 4.8:
		moon_k = clampf(1.0 - rain_w * 1.35, 0.0, 1.0)
	var sp_active: bool = high_q and rain_w < 0.65
	var blue_ff_active: bool = high_q and rain_w < 0.65
	var ff_active: bool = blue_ff_active and (h >= 17.5 or h < 5.5) and rain_w < 0.45
	var night_k: float = NightLightFx.night_factor(h)
	var dusk_k: float = clampf((h - 15.5) / 2.5, 0.0, 1.0) if h >= 12.0 else 0.0
	var blue_ff_strength: float = lerpf(0.56, 1.0, maxf(night_k, dusk_k)) * clampf(1.0 - rain_w * 0.55, 0.0, 1.0) if blue_ff_active else 0.0
	var relief: float = _relief_k()
	var cleared_mult: float = lerpf(1.0, 0.58, relief)
	var mist_a: float = (0.042 + rain_w * 0.022 + (0.014 if (h >= 17.5 or h < 6.0) else 0.0)) * cleared_mult
	# Rimba lega: berkas cahaya siang sedikit lebih kuat setelah markas bandit bersih
	sun_k = clampf(sun_k * (1.0 + relief * 0.18), 0.0, 1.0)
	var lumen: float = _lumen_k(h, rain_w)
	if not high_q:
		sun_k = 0.0
		moon_k = 0.0
		mist_a = 0.0
		lumen = 0.0
	out["high_quality"] = high_q
	out["sunbeam_strength"] = sun_k
	out["sunbeam_active"] = sun_k > 0.02
	out["moonbeam_strength"] = moon_k
	out["moonbeam_active"] = moon_k > 0.05
	out["fireflies_active"] = ff_active
	out["blue_fireflies_active"] = blue_ff_active
	out["blue_fireflies_strength"] = blue_ff_strength
	out["spores_active"] = sp_active
	out["mist_alpha"] = mist_a
	out["relief_k"] = relief
	out["lumen_moss_k"] = lumen


func get_visual_state_snapshot() -> Dictionary:
	var out: Dictionary = {}
	_write_visual_state_snapshot(out)
	return out


func sync_atmosphere_state() -> void:
	_write_visual_state_snapshot(_cached_snap)
	var snap: Dictionary = _cached_snap
	var high_q: bool = bool(snap["high_quality"])
	var on_scr: bool = _is_effectively_on_screen()
	var active: bool = high_q and on_scr
	visible = high_q
	set_process(active)
	fireflies_active = bool(snap["fireflies_active"])
	var relief: float = float(snap["relief_k"])
	var sp_on: bool = active and bool(snap["spores_active"])
	if sp_on:
		_ensure_spores()
	if _spores != null and is_instance_valid(_spores):
		_spores.emitting = sp_on
		_spores.visible = sp_on
	if _moss_layer != null and is_instance_valid(_moss_layer):
		_moss_layer.lumen_k = float(snap["lumen_moss_k"])
		_moss_layer.relief_k = relief
		_moss_layer.visible = active and _moss_layer.lumen_k > 0.01
		if _moss_layer.visible:
			_moss_layer.queue_redraw()
	var bf_on: bool = active and bool(snap["blue_fireflies_active"])
	_blue_strength = float(snap["blue_fireflies_strength"]) * _effective_entry_fade() if bf_on else 0.0
	if bf_on:
		_update_blue_fireflies(_blue_strength)
	else:
		for n: _BlueFireflyNode in _blue_nodes:
			if is_instance_valid(n):
				n.visible = false
		for lt: PointLight2D in _blue_lights:
			if is_instance_valid(lt):
				lt.enabled = false
	if active:
		queue_redraw()


func _effective_entry_fade() -> float:
	# Di headless/uji sinkronisasi instan sebelum _process jalan, izinkan pendar awal lembut lalu naik mulus ke 1.0.
	return 1.0 if _entry_fade >= 1.0 else lerpf(0.35, 1.0, _entry_fade)


func _process(delta: float) -> void:
	if DisplayServer.get_name() != "headless" and _boot_frames < 2:
		_boot_frames += 1
		if _boot_frames == 2 and _vis_notifier != null and not _vis_notifier.is_on_screen():
			_on_screen = false
			sync_atmosphere_state()
			return
	if not _is_high_quality() or not _is_effectively_on_screen():
		sync_atmosphere_state()
		return
	_time = fmod(_time + delta, 3600.0)
	if _entry_fade < 1.0:
		_entry_fade = minf(1.0, _entry_fade + delta / ENTRY_FADE_SEC)
	# Rimba pulih perlahan saat Kapten Bandit tumbang di depan mata pemain
	_relief_cur = move_toward(_relief_k(), _relief_target(), delta * RELIEF_SPEED)
	_sync_accum += delta
	if _sync_accum >= 0.25:
		_sync_accum = 0.0
		sync_atmosphere_state()
	_moss_accum += delta
	if _moss_accum >= 0.1 and _moss_layer != null and _moss_layer.visible:
		_moss_accum = 0.0
		_moss_layer.anim_t = _time
		_moss_layer.queue_redraw()
	_blue_accum += delta
	if _blue_accum >= 0.05 and _blue_strength > 0.01:
		_blue_accum = 0.0
		var base_bf: float = float(_cached_snap.get("blue_fireflies_strength", 0.0))
		_blue_strength = base_bf * _effective_entry_fade()
		_update_blue_fireflies(_blue_strength)
	_redraw_accum += delta
	if _redraw_accum >= REDRAW_STEP:
		_redraw_accum = 0.0
		queue_redraw()


func _make_blue_fly(cx: float, cy: float, rng: RandomNumberGenerator, halos: Array[Color], cores: Array[Color], idx: int) -> Dictionary:
	var ti: int = idx % halos.size()
	var period: float = rng.randf_range(7.5, 13.5)
	var on_dur: float = rng.randf_range(2.6, 4.4)
	return {
		"cx": cx,
		"cy": cy,
		"alt": rng.randf_range(12.0, 26.0),
		"rx": rng.randf_range(14.0, 34.0),
		"ry": rng.randf_range(10.0, 24.0),
		"spd": rng.randf_range(0.28, 0.68),
		"ph": rng.randf_range(0.0, period),
		"period": period,
		"on_dur": on_dur,
		"halo": halos[ti],
		"core": cores[ti],
	}


func _setup_blue_fireflies() -> void:
	_blue_mat = NightLightFx.additive_light_material()
	_top_light_pos.resize(BLUE_LIGHT_POOL_SIZE)
	_top_light_e.resize(BLUE_LIGHT_POOL_SIZE)
	_top_light_d2.resize(BLUE_LIGHT_POOL_SIZE)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 202612161
	var halos: Array[Color] = [
		Color(0.20, 0.58, 1.0, 1.0),
		Color(0.28, 0.78, 1.0, 1.0),
		Color(0.36, 0.52, 1.0, 1.0),
	]
	var cores: Array[Color] = [
		Color(0.86, 0.97, 1.0, 1.0),
		Color(0.92, 0.99, 1.0, 1.0),
		Color(0.84, 0.93, 1.0, 1.0),
	]
	_blue_flies.clear()
	_blue_nodes.clear()
	while _blue_flies.size() < BLUE_FIREFLY_COUNT:
		var idx: int = _blue_flies.size()
		var f: Dictionary = _make_blue_fly(
			rng.randf_range(80.0, DEEPWOOD_SIZE.x - 80.0),
			rng.randf_range(80.0, DEEPWOOD_SIZE.y - 80.0),
			rng, halos, cores, idx
		)
		_blue_flies.append(f)
		var fn: _BlueFireflyNode = _BlueFireflyNode.new()
		fn.name = "BlueFirefly_%d" % idx
		fn.z_index = 0
		fn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fn.material = _blue_mat
		fn.alt_y = float(f["alt"])
		fn.halo_col = f["halo"] as Color
		fn.core_col = f["core"] as Color
		fn.visible = false
		fn.set_process(false)
		add_child(fn)
		_blue_nodes.append(fn)

	# Pool 6 PointLight2D biru nyata yang hanya menyala pada kunang-kunang yang sedang berpendar
	var ltex: Texture2D = get_blue_light_texture()
	_blue_lights.clear()
	for i: int in BLUE_LIGHT_POOL_SIZE:
		var lt: PointLight2D = PointLight2D.new()
		lt.name = "BlueFireflyLight_%d" % i
		lt.texture = ltex
		lt.blend_mode = Light2D.BLEND_MODE_ADD
		lt.color = Color(0.24, 0.68, 1.0, 1.0) if (i % 2 == 0) else Color(0.36, 0.84, 1.0, 1.0)
		lt.texture_scale = 0.34 + float(i % 3) * 0.05
		lt.energy = 0.0
		lt.enabled = false
		add_child(lt)
		_blue_lights.append(lt)
	call_deferred(&"_anchor_blue_fireflies_to_trees")


## Pindahkan node kunang-kunang biru ke YSorted & jangkar di belakang/sela pohon tua agar keluar-masuk balik tajuk.
func _anchor_blue_fireflies_to_trees() -> void:
	if not is_inside_tree() or _blue_flies.is_empty():
		return
	var map_root: Node = get_parent()
	var ys: Node2D = map_root.get_node_or_null("YSorted") as Node2D if map_root != null else null
	if ys == null:
		return
	var tree_positions: Array[Vector2] = []
	for ch: Node in ys.get_children():
		var nm: String = String(ch.name)
		if nm.begins_with("NatTree") or nm.begins_with("DwChokeTree"):
			var n2: Node2D = ch as Node2D
			if n2 != null:
				tree_positions.append(to_local(n2.global_position))
	# Reparent seluruh _BlueFireflyNode ke YSorted agar otomatis terurut dengan batang & tajuk pohon!
	for fn: _BlueFireflyNode in _blue_nodes:
		if is_instance_valid(fn) and fn.get_parent() != ys:
			fn.reparent(ys, false)
			fn.z_as_relative = true
			fn.z_index = 0
	if tree_positions.is_empty():
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 202612162
	var stride: int = maxi(1, tree_positions.size() / maxi(1, _blue_flies.size()))
	for i: int in _blue_flies.size():
		var tp: Vector2 = tree_positions[(i * stride) % tree_positions.size()]
		var ang: float = rng.randf_range(0.0, TAU)
		var dist: float = rng.randf_range(16.0, 42.0)
		var f: Dictionary = _blue_flies[i]
		# Bias tipis ke sisi belakang/samping batang pohon (-14..+10 px Y) agar sering mengintip dari balik tajuk
		f["cx"] = tp.x + cos(ang) * dist
		f["cy"] = tp.y + rng.randf_range(-16.0, 12.0)


func _update_blue_fireflies(strength: float) -> void:
	if _blue_flies.is_empty():
		return
	var focus: Vector2 = DEEPWOOD_SIZE * 0.5
	var has_view: bool = false
	var view_rect: Rect2 = Rect2()
	if is_inside_tree():
		var vp: Viewport = get_viewport()
		var cam: Camera2D = vp.get_camera_2d() if vp != null else null
		if cam != null and cam.zoom.x > 0.0 and cam.zoom.y > 0.0:
			focus = to_local(cam.get_screen_center_position())
			var half: Vector2 = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(96.0, 96.0)
			view_rect = Rect2(focus - half, half * 2.0)
			has_view = true
		else:
			var pl: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
			if pl != null and is_instance_valid(pl):
				focus = to_local(pl.global_position)
				view_rect = Rect2(focus - Vector2(360.0, 240.0), Vector2(720.0, 480.0))
				has_view = true

	if _top_light_pos.size() != BLUE_LIGHT_POOL_SIZE:
		_top_light_pos.resize(BLUE_LIGHT_POOL_SIZE)
		_top_light_e.resize(BLUE_LIGHT_POOL_SIZE)
		_top_light_d2.resize(BLUE_LIGHT_POOL_SIZE)
	var top_count: int = 0
	for i: int in _blue_flies.size():
		var f: Dictionary = _blue_flies[i]
		var fn: _BlueFireflyNode = _blue_nodes[i] if i < _blue_nodes.size() else null
		var raw_g: float = _blue_fly_glow(f, _time)
		var g: float = raw_g * strength
		if raw_g < 0.04 or g < 0.05:
			if fn != null and is_instance_valid(fn) and fn.visible:
				fn.visible = false
			continue
		var ground_p: Vector2 = _blue_fly_ground_pos(f, _time)
		if has_view and not view_rect.has_point(ground_p):
			if fn != null and is_instance_valid(fn) and fn.visible:
				fn.visible = false
			continue
		var alt: float = float(f["alt"]) + sin(_time * 1.4 + float(f["ph"])) * 3.0
		if fn != null and is_instance_valid(fn):
			var par: Node2D = fn.get_parent() as Node2D
			var target_pos: Vector2 = par.to_local(to_global(ground_p)) if (par != null and par != self) else ground_p
			fn.position = target_pos
			fn.alt_y = alt
			fn.glow_alpha = g
			fn.visible = true
			fn.queue_redraw()
		if raw_g >= 0.08:
			var d2: float = ground_p.distance_squared_to(focus)
			if top_count < BLUE_LIGHT_POOL_SIZE or d2 < _top_light_d2[BLUE_LIGHT_POOL_SIZE - 1]:
				var ins: int = top_count if top_count < BLUE_LIGHT_POOL_SIZE else (BLUE_LIGHT_POOL_SIZE - 1)
				if top_count < BLUE_LIGHT_POOL_SIZE:
					top_count += 1
				while ins > 0 and d2 < _top_light_d2[ins - 1]:
					_top_light_d2[ins] = _top_light_d2[ins - 1]
					_top_light_pos[ins] = _top_light_pos[ins - 1]
					_top_light_e[ins] = _top_light_e[ins - 1]
					ins -= 1
				_top_light_d2[ins] = d2
				_top_light_pos[ins] = Vector2(ground_p.x, ground_p.y - alt)
				_top_light_e[ins] = raw_g

	var h: float = _current_hour()
	var night_k: float = NightLightFx.night_factor(h)
	var base_e: float = lerpf(0.26, 0.58, night_k) * strength
	var scale_mult: float = lerpf(0.92, 1.12, night_k)
	for i: int in _blue_lights.size():
		var lt: PointLight2D = _blue_lights[i]
		if not is_instance_valid(lt):
			continue
		if i < top_count:
			lt.position = _top_light_pos[i]
			lt.energy = base_e * _top_light_e[i]
			lt.texture_scale = (0.34 + float(i % 3) * 0.05) * scale_mult
			lt.enabled = lt.energy > 0.025
		else:
			lt.enabled = false


func get_active_blue_light_count() -> int:
	var n: int = 0
	for lt: PointLight2D in _blue_lights:
		if is_instance_valid(lt) and lt.enabled:
			n += 1
	return n


func get_lit_blue_firefly_count() -> int:
	if _blue_strength <= 0.01:
		return 0
	var n: int = 0
	for f: Dictionary in _blue_flies:
		if _blue_fly_glow(f, _time) >= 0.08:
			n += 1
	return n


func is_blue_fireflies_ysorted() -> bool:
	var map_root: Node = get_parent()
	var ys: Node = map_root.get_node_or_null("YSorted") if map_root != null else null
	if _blue_nodes.is_empty():
		return false
	var first: _BlueFireflyNode = _blue_nodes[0]
	if ys != null:
		return is_instance_valid(first) and first.get_parent() == ys and first.z_index == 0
	return is_instance_valid(first) and first.z_index == 0


func _setup_moss_layer() -> void:
	_moss_layer = _LumenMossLayer.new()
	_moss_layer.name = "LumenMoss"
	_moss_layer.z_as_relative = false
	_moss_layer.z_index = -4
	_moss_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_moss_layer.material = NightLightFx.additive_light_material()
	_moss_layer.visible = false
	add_child(_moss_layer)
	call_deferred(&"_collect_moss_spots")


## Ambil kaki pohon tua (NatTree / DwChokeTree) secara deterministik sebagai tempat lumut lumen.
func _collect_moss_spots() -> void:
	if not is_inside_tree() or _moss_layer == null or not is_instance_valid(_moss_layer):
		return
	var spots: Array[Dictionary] = []
	var map_root: Node = get_parent()
	var ys: Node = map_root.get_node_or_null("YSorted") if map_root != null else null
	if ys != null:
		var tree_i: int = 0
		for ch: Node in ys.get_children():
			if spots.size() >= MOSS_MAX_PATCHES:
				break
			var nm: String = String(ch.name)
			if not (nm.begins_with("NatTree") or nm.begins_with("DwChokeTree")):
				continue
			var n2: Node2D = ch as Node2D
			if n2 == null:
				continue
			tree_i += 1
			if tree_i % MOSS_TREE_STRIDE != 0:
				continue
			var side: float = -1.0 if spots.size() % 2 == 0 else 1.0
			var base: Vector2 = _moss_layer.to_local(n2.global_position)
			spots.append({
				"pos": Vector2(roundf(base.x + side * (8.0 + float(tree_i % 3) * 2.0)), roundf(base.y + 2.0)),
				"phase": float(tree_i) * 0.83,
				"size": 0.8 + float(tree_i % 3) * 0.2,
				"tint": 1 if (tree_i % 5 == 0) else 0,
			})
	if spots.is_empty():
		# Cadangan: bercak di tepi clearing berkas cahaya bila peta tidak memiliki pohon bernama standar
		for bi: int in SUNBEAMS.size():
			var sp_pos: Vector2 = (SUNBEAMS[bi] as Dictionary)["pos"] as Vector2
			spots.append({"pos": sp_pos + Vector2(-34.0, 18.0), "phase": float(bi), "size": 1.0, "tint": 0})
			spots.append({"pos": sp_pos + Vector2(38.0, 14.0), "phase": float(bi) + 0.5, "size": 0.8, "tint": 1})
	_moss_layer.patches = spots
	sync_atmosphere_state()


func _ensure_spores() -> void:
	if _spores != null and is_instance_valid(_spores):
		return
	var spores: CPUParticles2D = CPUParticles2D.new()
	spores.name = "MysticSpores"
	spores.position = Vector2(1200.0, 896.0)
	spores.amount = 40
	spores.lifetime = 7.5
	spores.preprocess = 3.5
	spores.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	spores.emission_rect_extents = Vector2(1120.0, 820.0)
	spores.direction = Vector2(-0.2, -1.0)
	spores.spread = 65.0
	spores.gravity = Vector2.ZERO
	spores.initial_velocity_min = 2.0
	spores.initial_velocity_max = 6.0
	spores.scale_amount_min = 1.2
	spores.scale_amount_max = 2.0
	spores.color = Color(0.58, 0.92, 1.0, 0.50)
	add_child(spores)
	_spores = spores


func _draw() -> void:
	if _cached_snap.is_empty():
		_write_visual_state_snapshot(_cached_snap)
	var snap: Dictionary = _cached_snap
	if not bool(snap["high_quality"]) or not _is_effectively_on_screen():
		return
	var has_view: bool = false
	var view_rect: Rect2 = Rect2()
	if is_inside_tree() and get_viewport() != null:
		var inv: Transform2D = get_global_transform_with_canvas().affine_inverse()
		view_rect = (inv * get_viewport_rect()).abs().grow(48.0)
		has_view = view_rect.size.x > 0.0 and view_rect.size.y > 0.0

	# 1) Pita kabut pixel-stepped organik berlapis lembut (tanpa tepi kotak persegi kaku)
	var base_mist_a: float = float(snap["mist_alpha"])
	var h: float = _current_hour()
	var is_night: bool = h >= 19.5 or h < 5.5
	var relief_d: float = float(snap["relief_k"])
	var mist_rgb: Color = Color(0.58, 0.74, 0.88, 1.0) if is_night else Color(0.74, 0.88, 0.82, 1.0)
	# Kabut sedikit menghangat (krem-hijau) setelah rimba lega
	mist_rgb = mist_rgb.lerp(Color(0.86, 0.90, 0.78, 1.0) if not is_night else Color(0.66, 0.80, 0.86, 1.0), relief_d * 0.35)
	const STRIPS: int = 7
	for m: Dictionary in MIST_BANDS:
		var base_p: Vector2 = m["pos"] as Vector2
		var mw: float = float(m["w"])
		var mh: float = float(m["h"])
		var ph: float = float(m["phase"])
		var drift_x: float = sin(_time * 0.22 + ph) * 38.0
		var center: Vector2 = Vector2(roundf(base_p.x + drift_x), roundf(base_p.y))
		if has_view and not view_rect.intersects(Rect2(center.x - mw * 0.5 - 16.0, center.y - mh * 0.5, mw + 32.0, mh)):
			continue
		var strip_h: float = maxf(2.0, roundf(mh / float(STRIPS)))
		var pulse_m: float = 0.85 + 0.15 * sin(_time * 0.35 + ph)
		for s_i: int in STRIPS:
			var u: float = (float(s_i) + 0.5) / float(STRIPS)
			var arch: float = sin(u * PI)
			var row_w: float = roundf((mw * (0.42 + 0.58 * arch)) * 0.5) * 2.0
			var row_off_x: float = roundf(sin(_time * 0.32 + ph + float(s_i) * 0.85) * 14.0)
			var ry: float = roundf(center.y - mh * 0.5 + float(s_i) * strip_h)
			var ra: float = base_mist_a * arch * pulse_m
			draw_rect(Rect2(center.x - row_w * 0.5 + row_off_x, ry, row_w, strip_h), Color(mist_rgb.r, mist_rgb.g, mist_rgb.b, ra))

	# 2) Berkas cahaya matahari siang/sore cerah ATAU berkas cahaya bulan perak saat malam cerah
	var sun_k: float = float(snap["sunbeam_strength"])
	var moon_k: float = float(snap["moonbeam_strength"])
	if sun_k <= 0.02 and moon_k <= 0.05:
		return

	var use_moon: bool = moon_k > sun_k
	var beam_k: float = moon_k if use_moon else sun_k
	for sb: Dictionary in SUNBEAMS:
		var p: Vector2 = sb["pos"] as Vector2
		var w: float = float(sb["w"])
		var bh: float = float(sb["h"])
		var slant: float = 42.0
		var min_x: float = p.x - maxf(w * 0.56, w * 0.36 + slant)
		var max_x: float = p.x + w * 0.56
		var min_y: float = p.y - bh
		var max_y: float = p.y + maxf(22.0, w * 0.16 + 4.0)
		if has_view and not view_rect.intersects(Rect2(min_x, min_y, max_x - min_x, max_y - min_y)):
			continue
		var raw_col: Color = (sb["col"] as Color).lerp(Color(1.0, 0.92, 0.66, (sb["col"] as Color).a), relief_d * 0.30)
		var col: Color = Color(0.62, 0.80, 1.0, 0.075) if use_moon else raw_col
		var pulse: float = 0.86 + 0.14 * sin(_time * 0.9 + p.x * 0.01)
		var top_col: Color = Color(col.r, col.g, col.b, col.a * pulse * beam_k)
		var bot_col: Color = Color(col.r, col.g, col.b, 0.0)
		if _beam_pts.size() != 4:
			_beam_pts.resize(4)
		if _beam_cols.size() != 4:
			_beam_cols.resize(4)
		_beam_pts[0] = p + Vector2(-w * 0.36 - slant, -bh)
		_beam_pts[1] = p + Vector2(w * 0.36 - slant, -bh)
		_beam_pts[2] = p + Vector2(w * 0.56, 22.0)
		_beam_pts[3] = p + Vector2(-w * 0.56, 22.0)
		_beam_cols[0] = top_col
		_beam_cols[1] = top_col
		_beam_cols[2] = bot_col
		_beam_cols[3] = bot_col
		draw_polygon(_beam_pts, _beam_cols)
		var core_top: Color = Color(col.r, col.g, col.b, col.a * 0.82 * pulse * beam_k)
		_beam_pts[0] = p + Vector2(-w * 0.16 - slant, -bh)
		_beam_pts[1] = p + Vector2(w * 0.16 - slant, -bh)
		_beam_pts[2] = p + Vector2(w * 0.24, 16.0)
		_beam_pts[3] = p + Vector2(-w * 0.24, 16.0)
		_beam_cols[0] = core_top
		_beam_cols[1] = core_top
		_beam_cols[2] = bot_col
		_beam_cols[3] = bot_col
		draw_polygon(_beam_pts, _beam_cols)
		# Kolam cahaya lembut berbentuk elips piksel berundak di tanah clearing (tanpa tepi kotak keras)
		var pool_rx: float = w * 0.40
		var pool_ry: float = w * 0.16
		const POOL_ROWS: int = 6
		var prow_h: float = maxf(2.0, roundf((pool_ry * 2.0) / float(POOL_ROWS)))
		for pr: int in POOL_ROWS:
			var pu: float = (float(pr) + 0.5) / float(POOL_ROWS)
			var pa: float = sin(pu * PI)
			var rw: float = roundf(pool_rx * 2.0 * pa * 0.5) * 2.0
			var ry_p: float = roundf(p.y - pool_ry + float(pr) * prow_h)
			draw_rect(
				Rect2(roundf(p.x - rw * 0.5), ry_p, rw, prow_h),
				Color(col.r, col.g, col.b, col.a * 0.42 * pa * pulse * beam_k)
			)

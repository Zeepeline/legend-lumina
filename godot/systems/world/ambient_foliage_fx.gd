class_name AmbientFoliageFx
extends Node2D
## Partikel angin mikro per bioma (kelopak, daun, sekam gandum, daun herba, serat rumput,
## kabut garam tipis, dan kelopak gading-emas istana — pixel-snapped, nol shader).
## Otomatis mati (0% CPU) saat mode Kualitas Hemat, hujan, atau malam pekat.

enum ThemeKind {
	BLOSSOM,
	FOREST_LEAF,
	AUTUMN_LEAF,
	WHEAT_CHAFF,
	HERB_LEAF,
	PASTURE_GRASS,
	SEA_SPRAY,
	ROYAL_PETAL,
}

const REDRAW_STEP: float = 0.05
const REF_AREA_PX2: float = 1032192.0 # ~1024x1008 (Desa Lumina)
const MAX_PARTICLES: int = 104

const SUPPORTED_REGIONS: Array[StringName] = [
	&"village", &"meadow", &"forest", &"deepwood", &"lake", &"river", &"road",
	&"desa_pertanian", &"desa_rempah", &"desa_ternak", &"desa_pesisir", &"ibu_kota",
]

var _region_id: StringName = &""
var _bounds: Vector2 = Vector2(1024.0, 720.0)
var _theme: int = ThemeKind.BLOSSOM
var _item_x: PackedFloat32Array = PackedFloat32Array()
var _item_y: PackedFloat32Array = PackedFloat32Array()
var _item_vx: PackedFloat32Array = PackedFloat32Array()
var _item_vy: PackedFloat32Array = PackedFloat32Array()
var _item_amp: PackedFloat32Array = PackedFloat32Array()
var _item_freq: PackedFloat32Array = PackedFloat32Array()
var _item_ph: PackedFloat32Array = PackedFloat32Array()
var _item_col: PackedColorArray = PackedColorArray()
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _alpha: float = 1.0
var _weather_mode: StringName = &"clear"


static func supports_region(region_id: StringName) -> bool:
	return SUPPORTED_REGIONS.has(region_id)


func get_particle_count() -> int:
	return _item_x.size()


func configure(region_id: StringName, area_size: Vector2) -> void:
	_region_id = region_id
	_bounds = area_size
	var base_count: int = 26
	var vx_min: float = 6.0
	var vx_max: float = 13.0
	var vy_min: float = 7.0
	var vy_max: float = 14.0
	var amp_min: float = 6.0
	var amp_max: float = 15.0
	var freq_min: float = 1.1
	var freq_max: float = 2.2
	var palette: Array[Color] = []

	match region_id:
		&"village", &"meadow":
			_theme = ThemeKind.BLOSSOM
			base_count = 28
			palette = [
				Color(1.0, 0.96, 0.94, 0.84),
				Color(1.0, 0.82, 0.87, 0.82),
				Color(1.0, 0.92, 0.72, 0.78),
			]
		&"forest", &"deepwood", &"lake", &"river":
			_theme = ThemeKind.FOREST_LEAF
			base_count = 32 if (region_id == &"forest" or region_id == &"deepwood") else 22
			palette = [
				Color(0.86, 0.62, 0.24, 0.82),
				Color(0.76, 0.44, 0.18, 0.78),
				Color(0.54, 0.76, 0.30, 0.80),
				Color(0.68, 0.84, 0.36, 0.78),
			]
		&"desa_pertanian":
			# Sekam gandum emas hangat terbawa angin ladang
			_theme = ThemeKind.WHEAT_CHAFF
			base_count = 26
			vx_min = 10.0
			vx_max = 19.0
			vy_min = 5.0
			vy_max = 11.0
			amp_min = 7.0
			amp_max = 15.0
			freq_min = 1.35
			freq_max = 2.45
			palette = [
				Color(0.98, 0.86, 0.42, 0.84),
				Color(0.90, 0.74, 0.30, 0.80),
				Color(1.0, 0.94, 0.66, 0.74),
			]
		&"desa_rempah":
			# Daun herba hijau-amber lembut di kebun berundak
			_theme = ThemeKind.HERB_LEAF
			base_count = 26
			vx_min = 5.0
			vx_max = 11.0
			vy_min = 6.0
			vy_max = 12.0
			amp_min = 8.0
			amp_max = 16.0
			freq_min = 0.95
			freq_max = 1.90
			palette = [
				Color(0.46, 0.78, 0.48, 0.82),
				Color(0.32, 0.68, 0.56, 0.78),
				Color(0.88, 0.66, 0.28, 0.80),
				Color(0.76, 0.54, 0.24, 0.76),
			]
		&"desa_ternak":
			# Serat rumput padang tinggi & jerami ringan tertiup angin lapang
			_theme = ThemeKind.PASTURE_GRASS
			base_count = 22
			vx_min = 14.0
			vx_max = 24.0
			vy_min = 3.0
			vy_max = 8.0
			amp_min = 4.0
			amp_max = 11.0
			freq_min = 1.55
			freq_max = 2.75
			palette = [
				Color(0.74, 0.84, 0.44, 0.78),
				Color(0.88, 0.82, 0.48, 0.76),
				Color(0.58, 0.74, 0.36, 0.76),
			]
		&"desa_pesisir":
			# Kabut angin garam tipis & percik buih halus dermaga teluk
			_theme = ThemeKind.SEA_SPRAY
			base_count = 24
			vx_min = 15.0
			vx_max = 26.0
			vy_min = 2.0
			vy_max = 6.0
			amp_min = 3.5
			amp_max = 9.0
			freq_min = 0.85
			freq_max = 1.65
			palette = [
				Color(0.90, 0.97, 1.0, 0.46),
				Color(0.76, 0.92, 0.98, 0.40),
				Color(0.96, 0.99, 1.0, 0.52),
			]
		&"ibu_kota":
			# Kelopak gading-emas anggun taman istana kerajaan
			_theme = ThemeKind.ROYAL_PETAL
			base_count = 24
			vx_min = 5.0
			vx_max = 10.0
			vy_min = 6.0
			vy_max = 11.0
			amp_min = 8.0
			amp_max = 16.0
			freq_min = 0.95
			freq_max = 1.80
			palette = [
				Color(0.99, 0.96, 0.88, 0.84),
				Color(0.98, 0.87, 0.54, 0.80),
				Color(1.0, 0.93, 0.86, 0.78),
			]
		_:
			_theme = ThemeKind.AUTUMN_LEAF
			base_count = 16
			palette = [
				Color(0.84, 0.62, 0.26, 0.74),
				Color(0.72, 0.46, 0.20, 0.70),
			]

	# Skala jumlah secara proporsional terhadap luas peta agar wilayah besar tetap terasa hidup tanpa membebani CPU.
	var area_ratio: float = clampf((area_size.x * area_size.y) / REF_AREA_PX2, 0.65, 3.6)
	var count: int = clampi(int(roundf(float(base_count) * area_ratio)), 12, MAX_PARTICLES)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = abs(String(region_id).hash()) + 409
	_item_x.resize(count)
	_item_y.resize(count)
	_item_vx.resize(count)
	_item_vy.resize(count)
	_item_amp.resize(count)
	_item_freq.resize(count)
	_item_ph.resize(count)
	_item_col.resize(count)
	var max_sx: float = maxf(64.0, area_size.x - 24.0)
	var max_sy: float = maxf(64.0, area_size.y - 24.0)
	var pal_n: int = palette.size()
	for i: int in count:
		_item_x[i] = rng.randf_range(24.0, max_sx)
		_item_y[i] = rng.randf_range(24.0, max_sy)
		_item_vx[i] = rng.randf_range(vx_min, vx_max)
		_item_vy[i] = rng.randf_range(vy_min, vy_max)
		_item_amp[i] = rng.randf_range(amp_min, amp_max)
		_item_freq[i] = rng.randf_range(freq_min, freq_max)
		_item_ph[i] = rng.randf_range(0.0, TAU)
		_item_col[i] = palette[i % pal_n]


func _ready() -> void:
	name = "AmbientFoliageFx"
	z_index = 11
	add_to_group(&"ambient_foliage")
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
	if WeatherOverlay.ref != null:
		_weather_mode = WeatherOverlay.ref.weather_mode
	_refresh_activity()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)


func _on_time_changed(_hour: float) -> void:
	_refresh_activity()


func _on_quality_changed(_high: bool) -> void:
	_refresh_activity()


func _on_weather_changed(mode: StringName) -> void:
	_weather_mode = mode
	_refresh_activity()


func _is_raining_now() -> bool:
	if _weather_mode == &"rain":
		return true
	if WeatherOverlay.ref != null and WeatherOverlay.ref.is_raining_active() and _weather_mode != &"clear":
		return true
	return false


func _refresh_activity() -> void:
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if not high or _is_raining_now():
		_alpha = 0.0
		visible = false
		set_process(false)
		return
	var h: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
	var nf: float = NightLightFx.night_factor(h)
	# Siang-sore penuh, memudar saat malam pekat agar kunang-kunang menjadi bintang utama
	_alpha = clampf(1.0 - maxf(0.0, nf - 0.15) * 1.15, 0.0, 1.0)
	var active: bool = _alpha > 0.06
	visible = active
	set_process(active)
	if active:
		queue_redraw()


func _get_visible_local_rect(margin: float) -> Rect2:
	var vp: Viewport = get_viewport()
	if vp == null:
		return Rect2()
	var cam: Camera2D = vp.get_camera_2d()
	if cam == null or cam.zoom.x <= 0.0 or cam.zoom.y <= 0.0:
		return Rect2()
	var half: Vector2 = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(margin, margin)
	var center_local: Vector2 = cam.get_screen_center_position() - global_position
	return Rect2(center_local - half, half * 2.0)


func _process(delta: float) -> void:
	if not is_finite(delta):
		return
	var dt: float = clampf(delta, 0.0, 0.05)
	_time = fmod(_time + dt, TAU * 1000.0)
	_redraw_accum += dt
	if _redraw_accum < REDRAW_STEP:
		return
	var step: float = _redraw_accum
	_redraw_accum = 0.0
	var vis: Rect2 = _get_visible_local_rect(48.0)
	if vis.size != Vector2.ZERO and not vis.intersects(Rect2(Vector2.ZERO, _bounds)):
		return
	var w: float = maxf(64.0, _bounds.x)
	var h: float = maxf(64.0, _bounds.y)
	var n: int = _item_x.size()
	for i: int in n:
		var nx: float = _item_x[i] + _item_vx[i] * step
		var ny: float = _item_y[i] + _item_vy[i] * step
		if nx > w + 12.0:
			nx = -10.0
		if ny > h + 12.0:
			ny = -10.0
		_item_x[i] = nx
		_item_y[i] = ny
	queue_redraw()


func _draw() -> void:
	var n: int = _item_x.size()
	if _alpha <= 0.04 or n == 0:
		return
	var vis: Rect2 = _get_visible_local_rect(24.0)
	var cull: bool = vis.size != Vector2.ZERO
	if cull and not vis.intersects(Rect2(Vector2.ZERO, _bounds)):
		return
	var min_x: float = vis.position.x
	var max_x: float = vis.end.x
	var min_y: float = vis.position.y
	var max_y: float = vis.end.y
	for i: int in n:
		var ph: float = _item_ph[i]
		var freq: float = _item_freq[i]
		var sway: float = sin(_time * freq + ph)
		var px: float = roundf(_item_x[i] + sway * _item_amp[i])
		var py: float = roundf(_item_y[i] + cos(_time * freq * 0.7 + ph) * 2.5)
		if cull and (px < min_x or px > max_x or py < min_y or py > max_y):
			continue
		var base_c: Color = _item_col[i]
		var c: Color = Color(base_c.r, base_c.g, base_c.b, base_c.a * _alpha)
		# Siluet piksel berputar lembut sesuai identitas bioma (tetap ringan & terbaca di 480x270)
		match _theme:
			ThemeKind.BLOSSOM:
				if sway >= 0.0:
					draw_rect(Rect2(px, py, 2.0, 1.0), c)
					draw_rect(Rect2(px + 1.0, py + 1.0, 1.0, 1.0), Color(c.r, c.g, c.b, c.a * 0.65))
				else:
					draw_rect(Rect2(px, py, 1.0, 2.0), c)
					draw_rect(Rect2(px + 1.0, py, 1.0, 1.0), Color(c.r, c.g, c.b, c.a * 0.65))
			ThemeKind.WHEAT_CHAFF:
				# Sekam gandum emas ramping berkilau miring
				if sway >= 0.0:
					draw_rect(Rect2(px, py, 2.0, 1.0), c)
					draw_rect(Rect2(px + 2.0, py - 1.0, 1.0, 1.0), Color(1.0, 0.96, 0.78, c.a * 0.62))
				else:
					draw_rect(Rect2(px, py, 2.0, 1.0), c)
					draw_rect(Rect2(px - 1.0, py + 1.0, 1.0, 1.0), Color(c.r * 0.86, c.g * 0.80, c.b * 0.70, c.a * 0.72))
			ThemeKind.HERB_LEAF:
				# Daun herba hijau-amber beraksen terang lembut
				var shade_h: Color = Color(c.r * 0.80, c.g * 0.84, c.b * 0.80, c.a * 0.86)
				if sway >= 0.0:
					draw_rect(Rect2(px, py, 2.0, 1.0), c)
					draw_rect(Rect2(px + 1.0, py + 1.0, 2.0, 1.0), shade_h)
				else:
					draw_rect(Rect2(px + 1.0, py, 2.0, 1.0), c)
					draw_rect(Rect2(px, py + 1.0, 1.0, 1.0), shade_h)
			ThemeKind.PASTURE_GRASS:
				# Helai rumput padang tipis meluncur mendatar terbawa angin
				if sway >= 0.0:
					draw_rect(Rect2(px, py, 3.0, 1.0), c)
				else:
					draw_rect(Rect2(px, py, 2.0, 1.0), c)
					draw_rect(Rect2(px + 2.0, py + 1.0, 1.0, 1.0), Color(c.r, c.g, c.b, c.a * 0.72))
			ThemeKind.SEA_SPRAY:
				# Kabut angin garam tipis 2 lapis (sangat halus agar tidak mengganggu piksel)
				draw_rect(Rect2(px - 1.0, py, 4.0, 1.0), Color(c.r, c.g, c.b, c.a * 0.55))
				draw_rect(Rect2(px, py, 2.0, 1.0), c)
			ThemeKind.ROYAL_PETAL:
				# Kelopak gading-emas taman istana berputar halus
				var gold_tint: Color = Color(0.99, 0.86, 0.48, c.a * 0.72)
				if sway >= 0.0:
					draw_rect(Rect2(px, py, 2.0, 1.0), c)
					draw_rect(Rect2(px + 1.0, py + 1.0, 1.0, 1.0), gold_tint)
				else:
					draw_rect(Rect2(px, py, 1.0, 2.0), c)
					draw_rect(Rect2(px + 1.0, py, 1.0, 1.0), gold_tint)
			_:
				# Daun gugur sedikit lebih berisi (2x2 / diagonal 3 px)
				if sway >= 0.0:
					draw_rect(Rect2(px, py, 2.0, 1.0), c)
					draw_rect(Rect2(px + 1.0, py + 1.0, 2.0, 1.0), Color(c.r * 0.82, c.g * 0.82, c.b * 0.82, c.a * 0.88))
				else:
					draw_rect(Rect2(px + 1.0, py, 2.0, 1.0), c)
					draw_rect(Rect2(px, py + 1.0, 2.0, 1.0), Color(c.r * 0.82, c.g * 0.82, c.b * 0.82, c.a * 0.88))

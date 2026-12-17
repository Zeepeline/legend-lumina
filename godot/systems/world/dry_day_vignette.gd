class_name DryDayVignette
extends Node2D
## Pilot "Living Dry Day" di jalur pendek luar gerbang selatan Desa Lumina:
## 1. Traveling Wind Gust: gelombang angin berjalan yang melenturkan rumpun rumput tinggi satu per satu.
## 2. Village Life Beyond the Gates: petani senja pulang membawa perkakas menuju Desa Lumina tanpa dialog/quest.
## 3. Exploration Clue & Forgotten Lookout: cabang tanah usang + carik kain cerah berkibar di balik batu +
##    suara kibaran lembut -> bangku batu & papan petunjuk tua menunjuk kembali ke Desa Lumina (bukan peti).

const TEX_GRASS_MID: Texture2D = preload("res://assets/art/nature/grass_mid_spring.png")
const TEX_GRASS_TUFT: Texture2D = preload("res://assets/art/nature/grass_tuft_spring.png")
const TEX_BOULDER: Texture2D = preload("res://assets/art/nature/rock_boulder.png")
const TEX_ROCK_SMALL: Texture2D = preload("res://assets/art/nature/rock_small.png")
const TEX_BENCH: Texture2D = preload("res://assets/art/props/bench.png")
const TEX_SIGNPOST: Texture2D = preload("res://assets/art/props/prop_signpost.png")

const WIND_DIR: Vector2 = Vector2(0.92, 0.39)
const WIND_ORIGIN: Vector2 = Vector2(340.0, 1060.0)
const WIND_SPEED: float = 168.0
const WIND_START_PROJ: float = -110.0
const WIND_END_PROJ: float = 540.0
const WIND_PAUSE_SEC: float = 4.6
const WIND_HALF_WIDTH: float = 68.0

const FARMER_START: Vector2 = Vector2(512.0, 1348.0)
const FARMER_END: Vector2 = Vector2(512.0, 956.0)
const FARMER_SPEED: float = 32.0

const CLOTH_REDRAW_STEP: float = 0.066
const CAMERA_CULL_MARGIN: float = 180.0

const ROCK_POS: Vector2 = Vector2(664.0, 1172.0)
const CLOTH_POS: Vector2 = Vector2(682.0, 1162.0)
const BENCH_POS: Vector2 = Vector2(728.0, 1138.0)
const SIGN_POS: Vector2 = Vector2(704.0, 1118.0)

## Rumpun rumput tinggi melintasi kedua sisi jalur pendek (x, y, is_tall, scale).
const GRASS_SPECS: Array[Array] = [
	[356.0, 1084.0, true, 1.05], [386.0, 1114.0, true, 1.15], [412.0, 1088.0, false, 1.0],
	[436.0, 1138.0, true, 1.10], [398.0, 1174.0, true, 1.18], [452.0, 1188.0, true, 1.05],
	[424.0, 1226.0, false, 1.05], [468.0, 1236.0, true, 1.12],
	[556.0, 1076.0, true, 1.08], [584.0, 1106.0, true, 1.16], [562.0, 1134.0, false, 1.0],
	[612.0, 1126.0, true, 1.12], [602.0, 1160.0, true, 1.05], [568.0, 1218.0, true, 1.15],
	[608.0, 1232.0, true, 1.10], [642.0, 1214.0, false, 1.0], [684.0, 1216.0, true, 1.12],
	[712.0, 1192.0, true, 1.05], [752.0, 1162.0, true, 1.10], [748.0, 1114.0, false, 1.0],
]


class _WornDirtPath extends Node2D:
	const DIRT_PTS: PackedVector2Array = [
		Vector2(528.0, 1176.0), Vector2(564.0, 1180.0), Vector2(604.0, 1186.0),
		Vector2(648.0, 1192.0), Vector2(692.0, 1184.0), Vector2(722.0, 1158.0), Vector2(728.0, 1142.0),
	]
	const PEBBLE_DOTS: PackedVector2Array = [
		Vector2(552.0, 1174.0), Vector2(588.0, 1188.0), Vector2(630.0, 1194.0), Vector2(674.0, 1186.0),
		Vector2(706.0, 1168.0), Vector2(734.0, 1146.0), Vector2(710.0, 1130.0),
	]

	func _draw() -> void:
		# Cabang tanah usang dari jalan utama (530, 1176) mengarah ke balik batu & gardu pandang (728, 1142)
		var dirt_outer: Color = Color(0.58, 0.49, 0.34, 0.42)
		var dirt_inner: Color = Color(0.67, 0.57, 0.40, 0.72)
		var pebble: Color = Color(0.46, 0.40, 0.31, 0.62)
		for i: int in range(DIRT_PTS.size() - 1):
			draw_line(DIRT_PTS[i], DIRT_PTS[i + 1], dirt_outer, 20.0, false)
			draw_line(DIRT_PTS[i], DIRT_PTS[i + 1], dirt_inner, 11.0, false)
		for p: Vector2 in DIRT_PTS:
			draw_circle(p, 6.0, dirt_inner)
		# Hamparan kerikil kecil di sekitar bangku batu gardu pandang
		draw_circle(Vector2(722.0, 1138.0), 22.0, dirt_outer)
		draw_circle(Vector2(722.0, 1138.0), 14.0, dirt_inner)
		for dot: Vector2 in PEBBLE_DOTS:
			draw_rect(Rect2(dot, Vector2(2.0, 2.0)), pebble)


class _ClothFlagNode extends Node2D:
	var owner_vignette: DryDayVignette = null
	var phase: float = 0.0
	var gust_boost: float = 0.0
	var _poly_buf: PackedVector2Array = PackedVector2Array()
	var _outline_buf: PackedVector2Array = PackedVector2Array()

	func _init() -> void:
		_poly_buf.resize(5)
		_outline_buf.resize(6)

	func _draw() -> void:
		# Tongkat kayu kecil miring di balik batu
		draw_line(Vector2(0.0, 2.0), Vector2(5.0, -22.0), Color(0.36, 0.25, 0.16, 1.0), 2.0)
		# Carik kain merah-oranye cerah berkibar (mudah terlihat dalam satu layar bahkan saat mute)
		var amp: float = 2.6 + gust_boost * 4.5
		var w1: float = sin(phase) * amp
		var w2: float = sin(phase - 1.35) * (amp * 1.35)
		var top0: Vector2 = Vector2(4.0, -21.0)
		var bot0: Vector2 = Vector2(3.0, -14.0)
		var top1: Vector2 = Vector2(13.0, -20.0 + w1)
		var bot1: Vector2 = Vector2(12.0, -13.0 + w1 * 0.85)
		var tip: Vector2 = Vector2(23.0, -17.0 + w2)
		var cloth_main: Color = Color(0.90, 0.30, 0.22, 1.0)
		var cloth_hi: Color = Color(0.98, 0.72, 0.32, 1.0)
		var cloth_out: Color = Color(0.34, 0.12, 0.10, 0.9)
		_poly_buf[0] = top0
		_poly_buf[1] = top1
		_poly_buf[2] = tip
		_poly_buf[3] = bot1
		_poly_buf[4] = bot0
		draw_colored_polygon(_poly_buf, cloth_main)
		draw_line(top0, top1, cloth_hi, 1.5)
		_outline_buf[0] = top0
		_outline_buf[1] = top1
		_outline_buf[2] = tip
		_outline_buf[3] = bot1
		_outline_buf[4] = bot0
		_outline_buf[5] = top0
		draw_polyline(_outline_buf, cloth_out, 1.0)


class _WindWispOverlay extends Node2D:
	const WISP_OFFSETS: PackedInt32Array = [-54, 4, 62]

	var active: bool = false
	var gust_proj: float = 0.0
	var alpha: float = 0.0
	var _wisp_buf: PackedVector2Array = PackedVector2Array()

	func _init() -> void:
		_wisp_buf.resize(3)

	func _draw() -> void:
		if not active or alpha <= 0.01:
			return
		var perp: Vector2 = WIND_DIR.orthogonal()
		var col: Color = Color(0.96, 0.99, 0.94, alpha * 0.32)
		for offset_i: int in WISP_OFFSETS:
			var head: Vector2 = WIND_ORIGIN + WIND_DIR * gust_proj + perp * float(offset_i)
			var tail: Vector2 = head - WIND_DIR * 38.0
			var mid: Vector2 = tail.lerp(head, 0.5) + perp * (sin(gust_proj * 0.05 + float(offset_i)) * 4.0)
			_wisp_buf[0] = tail
			_wisp_buf[1] = mid
			_wisp_buf[2] = head
			draw_polyline(_wisp_buf, col, 1.0)


var _grass_patches: Array[Dictionary] = []
var _gust_proj: float = WIND_START_PROJ
var _gust_cooldown: float = 1.4
var _gust_active: bool = false
var _wind_overlay: _WindWispOverlay = null
var _wind_overlay_was_active: bool = false

var _cloth_node: _ClothFlagNode = null
var _cloth_audio: AudioStreamPlayer2D = null
var _cloth_proj: float = 0.0
var _cloth_redraw_accum: float = 0.0

var _farmer_root: Node2D = null
var _farmer_rig: PixelKitRig = null
var _farmer_active: bool = false
var _farmer_walking: bool = false
var _farmer_done_day: int = -1
var _high_quality: bool = true


func _ready() -> void:
	name = "DryDayVignette"
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_setup_traveling_wind()
	_setup_lookout_clue()
	_setup_sunset_farmer()
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_apply_quality_state()


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
	if _cloth_node != null:
		_cloth_node.owner_vignette = null
	if _cloth_audio != null and _cloth_audio.playing:
		_cloth_audio.stop()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_apply_quality_state()


func _apply_quality_state() -> void:
	set_process(_high_quality)
	if not _high_quality:
		_gust_active = false
		for patch: Dictionary in _grass_patches:
			var spr: Sprite2D = patch["sprite"] as Sprite2D
			if spr != null:
				var base_sc: float = float(patch["base_scale"])
				spr.skew = 0.0
				spr.scale = Vector2(base_sc, base_sc)
			patch["bend"] = 0.0
			patch["vel"] = 0.0
		if _wind_overlay != null:
			_wind_overlay.active = false
			_wind_overlay.alpha = 0.0
			if _wind_overlay_was_active:
				_wind_overlay_was_active = false
				_wind_overlay.queue_redraw()
			_wind_overlay.visible = false
		if _cloth_node != null:
			_cloth_node.gust_boost = 0.0
			_cloth_node.queue_redraw()
		if _cloth_audio != null and _cloth_audio.playing:
			_cloth_audio.stop()
		if _farmer_root != null:
			_farmer_active = false
			_farmer_walking = false
			_farmer_root.visible = false
	else:
		if _wind_overlay != null:
			_wind_overlay.visible = true
		if _cloth_audio != null and not _cloth_audio.playing and AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			if _cloth_audio.stream == null:
				_cloth_audio.stream = AudioService.ref.get_cloth_flap_stream()
			_cloth_audio.play()


func _setup_traveling_wind() -> void:
	for i: int in GRASS_SPECS.size():
		var spec: Array = GRASS_SPECS[i]
		var pos: Vector2 = Vector2(float(spec[0]), float(spec[1]))
		var is_tall: bool = bool(spec[2])
		var sc: float = float(spec[3])
		var spr: Sprite2D = Sprite2D.new()
		spr.name = "GustGrass%d" % i
		spr.texture = TEX_GRASS_MID if is_tall else TEX_GRASS_TUFT
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.centered = true
		var h: float = float(spr.texture.get_height()) if spr.texture != null else 16.0
		# Pivot di pangkal rumput agar saat melentur terlihat seperti batang membungkuk dari tanah
		spr.offset = Vector2(0.0, -h * 0.5)
		spr.position = pos
		spr.scale = Vector2(sc, sc)
		add_child(spr)
		var proj: float = (pos - WIND_ORIGIN).dot(WIND_DIR)
		_grass_patches.append({
			"sprite": spr,
			"proj": proj,
			"base_scale": sc,
			"bend": 0.0,
			"vel": 0.0,
			"phase": float(i) * 0.73,
		})
	_wind_overlay = _WindWispOverlay.new()
	_wind_overlay.name = "WindWisps"
	_wind_overlay.z_index = 4
	add_child(_wind_overlay)


func _setup_lookout_clue() -> void:
	var dirt: _WornDirtPath = _WornDirtPath.new()
	dirt.name = "WornDirtBranch"
	dirt.z_index = -6
	add_child(dirt)

	# Batu besar penanda di tepi percabangan
	var rock_body: StaticBody2D = StaticBody2D.new()
	rock_body.name = "LookoutBoulder"
	rock_body.position = ROCK_POS
	rock_body.collision_mask = 0
	var rock_spr: Sprite2D = Sprite2D.new()
	rock_spr.texture = TEX_BOULDER
	rock_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rock_spr.offset = Vector2(0.0, -float(TEX_BOULDER.get_height()) * 0.42)
	rock_body.add_child(rock_spr)
	var rock_col: CollisionShape2D = CollisionShape2D.new()
	var rock_shape: RectangleShape2D = RectangleShape2D.new()
	rock_shape.size = Vector2(28.0, 14.0)
	rock_col.shape = rock_shape
	rock_col.position = Vector2(0.0, -4.0)
	rock_body.add_child(rock_col)
	add_child(rock_body)

	var small_rock: Sprite2D = Sprite2D.new()
	small_rock.name = "LookoutPebbleRock"
	small_rock.texture = TEX_ROCK_SMALL
	small_rock.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	small_rock.position = ROCK_POS + Vector2(-18.0, 10.0)
	add_child(small_rock)

	# Carik kain cerah berkibar di balik batu
	_cloth_node = _ClothFlagNode.new()
	_cloth_node.name = "ClothClue"
	_cloth_node.owner_vignette = self
	_cloth_node.position = CLOTH_POS
	add_child(_cloth_node)
	_cloth_proj = (CLOTH_POS - WIND_ORIGIN).dot(WIND_DIR)

	_cloth_audio = AudioStreamPlayer2D.new()
	_cloth_audio.name = "ClothFlapAudio"
	_cloth_audio.position = CLOTH_POS
	_cloth_audio.max_distance = 220.0
	_cloth_audio.attenuation = 1.6
	_cloth_audio.volume_db = -12.0
	_cloth_audio.bus = &"SFX"
	add_child(_cloth_audio)
	if _high_quality and AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		_cloth_audio.stream = AudioService.ref.get_cloth_flap_stream()
		_cloth_audio.play()

	# Tempat singgah tua: bangku batu + papan petunjuk kembali ke Desa Lumina (bukan peti!)
	var bench_body: StaticBody2D = StaticBody2D.new()
	bench_body.name = "LookoutStoneBench"
	bench_body.position = BENCH_POS
	bench_body.collision_mask = 0
	var bench_spr: Sprite2D = Sprite2D.new()
	bench_spr.texture = TEX_BENCH
	bench_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bench_spr.offset = Vector2(0.0, -float(TEX_BENCH.get_height()) * 0.45)
	bench_body.add_child(bench_spr)
	var bench_col: CollisionShape2D = CollisionShape2D.new()
	var bench_shape: RectangleShape2D = RectangleShape2D.new()
	bench_shape.size = Vector2(26.0, 10.0)
	bench_col.shape = bench_shape
	bench_col.position = Vector2(0.0, -3.0)
	bench_body.add_child(bench_col)
	add_child(bench_body)

	var sign_body: StaticBody2D = StaticBody2D.new()
	sign_body.name = "LookoutOldSign"
	sign_body.position = SIGN_POS
	sign_body.collision_mask = 0
	var sign_spr: Sprite2D = Sprite2D.new()
	sign_spr.texture = TEX_SIGNPOST
	sign_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sign_spr.offset = Vector2(0.0, -float(TEX_SIGNPOST.get_height()) * 0.45)
	sign_body.add_child(sign_spr)
	var sign_col: CollisionShape2D = CollisionShape2D.new()
	var sign_shape: RectangleShape2D = RectangleShape2D.new()
	sign_shape.size = Vector2(12.0, 8.0)
	sign_col.shape = sign_shape
	sign_col.position = Vector2(0.0, -2.0)
	sign_body.add_child(sign_col)
	var area: ReadableProp = ReadableProp.new()
	area.name = "ReadableProp"
	area.board_id = &"sign_village_lookout"
	area.title_key = "Papan Petunjuk Tua"
	area.is_notice_board = false
	area.line_keys = PackedStringArray([
		"Tempat singgah tua di tepi padang, tepat di luar Gerbang Selatan Desa Lumina. Carik kain merah di balik batu dulu diikat warga sebagai penanda angin dan arah pulang saat kabut Sungai Senja naik.",
		"Dari bangku batu ini, atap-atap Desa Lumina dan asap tipis tungku dapur tampak tenang di utara, sementara arus sungai mengalir jauh di selatan.",
	])
	var area_col: CollisionShape2D = CollisionShape2D.new()
	var area_shape: CircleShape2D = CircleShape2D.new()
	area_shape.radius = 24.0
	area_col.shape = area_shape
	area.add_child(area_col)
	sign_body.add_child(area)
	add_child(sign_body)


func _setup_sunset_farmer() -> void:
	_farmer_root = Node2D.new()
	_farmer_root.name = "SunsetReturningFarmer"
	_farmer_root.visible = false
	_farmer_root.position = FARMER_START
	add_child(_farmer_root)

	_farmer_rig = PixelKitRig.new()
	_farmer_rig.name = "Rig"
	_farmer_rig.skin = "farmer_v7"
	_farmer_rig.v2_work_tool = "hoe"
	_farmer_root.add_child(_farmer_rig)
	_farmer_rig.face_dir("N")

	# Perkakas cangkul kayu sederhana yang dipanggul di bahu saat pulang kerja
	var tool_spr: Node2D = _FarmerHoeProp.new()
	tool_spr.name = "ShoulderHoe"
	tool_spr.position = Vector2(6.0, -17.0)
	tool_spr.z_index = 2
	_farmer_root.add_child(tool_spr)


class _FarmerHoeProp extends Node2D:
	func _draw() -> void:
		draw_line(Vector2(-3.0, 8.0), Vector2(6.0, -10.0), Color(0.46, 0.30, 0.17, 1.0), 2.0)
		draw_line(Vector2(4.0, -10.0), Vector2(10.0, -7.0), Color(0.55, 0.58, 0.62, 1.0), 2.5)


func _is_camera_in_range() -> bool:
	if not is_inside_tree():
		return true
	var vp: Viewport = get_viewport()
	if vp == null:
		return true
	var cam: Camera2D = vp.get_camera_2d()
	if cam == null or not is_instance_valid(cam):
		return true
	var cam_pos: Vector2 = cam.get_screen_center_position()
	if cam_pos == Vector2.ZERO and cam.global_position != Vector2.ZERO:
		cam_pos = cam.global_position
	var v_rect: Rect2i = WorldLayout.get_rect(&"village")
	var local_span: Vector2 = Vector2(
		maxf(float(v_rect.size.x), 800.0),
		maxf(float(v_rect.size.y), FARMER_START.y)
	)
	if Rect2(global_position, local_span).grow(CAMERA_CULL_MARGIN).has_point(cam_pos):
		return true
	return Rect2(v_rect).grow(CAMERA_CULL_MARGIN).has_point(cam_pos)


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if not _high_quality:
		set_process(false)
		return
	if not _is_camera_in_range():
		return
	var dt: float = clampf(delta, 0.0, 0.1)
	var is_raining: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain"
	_step_wind(dt, is_raining)
	_step_cloth(dt, is_raining)
	_step_farmer(dt, is_raining)


func _step_wind(dt: float, is_raining: bool) -> void:
	if is_raining:
		_gust_active = false
		_gust_cooldown = 2.0
	elif _gust_active:
		_gust_proj += WIND_SPEED * dt
		if _gust_proj > WIND_END_PROJ:
			_gust_active = false
			_gust_cooldown = WIND_PAUSE_SEC
	else:
		_gust_cooldown -= dt
		if _gust_cooldown <= 0.0:
			_gust_active = true
			_gust_proj = WIND_START_PROJ

	var now_s: float = float(Time.get_ticks_msec()) * 0.001
	for patch: Dictionary in _grass_patches:
		var spr: Sprite2D = patch["sprite"] as Sprite2D
		if spr == null:
			continue
		var proj: float = float(patch["proj"])
		var target_bend: float = sin(now_s * 1.4 + float(patch["phase"])) * 0.045
		if _gust_active:
			var d: float = proj - _gust_proj
			if absf(d) < WIND_HALF_WIDTH:
				var norm: float = d / WIND_HALF_WIDTH
				var wave: float = exp(-norm * norm * 3.2)
				target_bend += wave * 0.42
		# Pegas lembut agar tiap rumpun membungkuk lalu memantul balik secara organik
		var bend: float = float(patch["bend"])
		var vel: float = float(patch["vel"])
		vel += (target_bend - bend) * 28.0 * dt
		vel *= exp(-6.2 * dt)
		bend += vel * dt
		patch["bend"] = bend
		patch["vel"] = vel
		var base_sc: float = float(patch["base_scale"])
		spr.skew = bend
		spr.scale = Vector2(base_sc, base_sc * (1.0 - absf(bend) * 0.22))

	if _wind_overlay != null:
		_wind_overlay.active = _gust_active
		_wind_overlay.gust_proj = _gust_proj
		if _gust_active:
			var fade_in: float = clampf((_gust_proj - WIND_START_PROJ) / 70.0, 0.0, 1.0)
			var fade_out: float = clampf((WIND_END_PROJ - _gust_proj) / 80.0, 0.0, 1.0)
			_wind_overlay.alpha = fade_in * fade_out
			_wind_overlay_was_active = true
			_wind_overlay.queue_redraw()
		elif _wind_overlay_was_active:
			_wind_overlay.alpha = 0.0
			_wind_overlay_was_active = false
			_wind_overlay.queue_redraw()


func _step_cloth(dt: float, is_raining: bool) -> void:
	if _cloth_node == null:
		return
	var boost: float = 0.0
	if _gust_active:
		var d: float = _cloth_proj - _gust_proj
		if absf(d) < WIND_HALF_WIDTH * 1.2:
			var norm: float = d / (WIND_HALF_WIDTH * 1.2)
			boost = exp(-norm * norm * 2.8)
	_cloth_node.gust_boost = lerpf(_cloth_node.gust_boost, boost, clampf(dt * 8.0, 0.0, 1.0))
	var speed: float = (4.2 if is_raining else 6.0) + _cloth_node.gust_boost * 7.5
	_cloth_node.phase = fmod(_cloth_node.phase + speed * dt, TAU)
	_cloth_redraw_accum += dt
	if _cloth_redraw_accum >= CLOTH_REDRAW_STEP:
		_cloth_redraw_accum = 0.0
		_cloth_node.queue_redraw()
	if _cloth_audio != null and AudioServer.get_driver_name() != "Dummy":
		_cloth_audio.volume_db = -14.0 if is_raining else (-11.5 + _cloth_node.gust_boost * 3.5)


func _step_farmer(dt: float, is_raining: bool) -> void:
	if _farmer_root == null or _farmer_rig == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var hour: float = fposmod(gs.world_hour, 24.0)
	var day_idx: int = gs.world_day
	var is_sunset_window: bool = hour >= 16.5 and hour <= 19.5 and not is_raining
	if not _farmer_active:
		if is_sunset_window and _farmer_done_day != day_idx:
			_farmer_active = true
			_farmer_root.visible = true
			_farmer_root.position = FARMER_START
			_farmer_root.modulate.a = 0.0
			if not _farmer_walking:
				_farmer_walking = true
				_farmer_rig.face_dir("N")
				_farmer_rig.play("walk")
		return
	var dir_v: Vector2 = (FARMER_END - _farmer_root.position)
	var dist: float = dir_v.length()
	if dist <= 4.0:
		_farmer_active = false
		_farmer_walking = false
		_farmer_done_day = day_idx
		_farmer_root.visible = false
		return
	_farmer_root.position += dir_v.normalized() * FARMER_SPEED * dt
	var fade_in: float = clampf((FARMER_START.y - _farmer_root.position.y) / 36.0, 0.0, 1.0)
	var fade_out: float = clampf((_farmer_root.position.y - FARMER_END.y) / 36.0, 0.0, 1.0)
	_farmer_root.modulate.a = minf(fade_in, fade_out)

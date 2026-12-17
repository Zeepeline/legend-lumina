class_name CityWallPatrolRig
extends Node2D
## Menggerakkan NPC penjaga berzirah (`knight_v7_2`) berpatroli langsung di atas
## dek kayu tembok kota (horisontal bermerlon, vertikal samping, dan benteng atas
## `Gatehouse`) untuk ke-5 distrik Kota Lumina (`kgate`, `kpasar`, `kpermukiman`,
## `kakademi`, `kbawah`). Sepenuhnya deterministik & aman terhadap lock peta lain.

const PIXEL_KIT_RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")

const H_WALL_MIN_SPAN: float = 72.0
const V_WALL_MIN_SPAN: float = 110.0
const WALL_END_MARGIN: float = 18.0
const WALK_SPEED_MIN: float = 26.0
const WALK_SPEED_MAX: float = 30.0
const REDRAW_STEP: float = 0.066
const CHATTER_COOLDOWN_MIN: float = 7.5
const CHATTER_COOLDOWN_MAX: float = 11.5
const CHATTER_PLAYER_RANGE: float = 240.0
const CHATTER_DURATION: float = 3.6

const COL_FOOT_SHADOW: Color = Color(0.10, 0.06, 0.04, 0.34)
const COL_LANTERN_FRAME: Color = Color(0.20, 0.14, 0.10, 1.0)
const COL_LANTERN_CORE: Color = Color(1.0, 0.90, 0.50, 1.0)
const COL_LANTERN_HALO: Color = Color(1.0, 0.78, 0.34, 0.42)

## Balon ucapan patroli tembok 5 distrik (membumi, 0 hero-worship, 0 en-dash).
const PATROL_CHATTER_BY_DISTRICT: Dictionary = {
	&"kgate": [
		{"text": "Kapten Bratasena minta peti tanpa cap diperiksa ulang.", "emote": &"alert"},
		{"text": "Surat jalur cepat Serikat makin banyak, antrean menumpuk.", "emote": &"rumor"},
		{"text": "Regu Balai Pemburu Tapak Senja baru masuk, selatan aman.", "emote": &""},
		{"text": "Ketua Baskara kirim kabar, serigala turun dekat pos luar.", "emote": &"alert"},
		{"text": "Catat kereta gandum barat sebelum palang gerbang dibuka.", "emote": &""},
	],
	&"kpasar": [
		{"text": "Gudang Serikat penuh sejak subuh, harga gandum tetap tinggi.", "emote": &"rumor"},
		{"text": "Awasi gerobak belakang Balai Lelang, jangan macetkan jalan.", "emote": &""},
		{"text": "Izin jalur cepat baru dari Balai Dewan, cek segel lilinnya.", "emote": &"alert"},
		{"text": "Kuli pasar ribut soal timbangan, jaga jalur gerbang lancar.", "emote": &""},
	],
	&"kpermukiman": [
		{"text": "Kurir Istana baru turun membawa surat wajib militer Gandewa.", "emote": &"alert"},
		{"text": "Wakil Dewan Widya rapat sejak fajar, pos selatan harap tenang.", "emote": &""},
		{"text": "Lentera sudut selatan berkedip lagi, lapor pengawas lampu.", "emote": &"rumor"},
		{"text": "Lonceng Katedral hampir berdentang, bersiap ganti regu.", "emote": &""},
	],
	&"kakademi": [
		{"text": "Pelajar Akademi dilarang naik tembok untuk ukur cahaya lampu.", "emote": &"alert"},
		{"text": "Rektor Seno minta gerbang Arsip dijaga lebih ketat pekan ini.", "emote": &""},
		{"text": "Pagi tadi pemburu Balai Tapak mengantar laporan ke Akademi.", "emote": &"rumor"},
		{"text": "Angin bukit dingin, pastikan lentera menara tetap menyala.", "emote": &""},
	],
	&"kbawah": [
		{"text": "Antrean Dapur Umum makin panjang, awasi tanpa bikin gaduh.", "emote": &""},
		{"text": "Kabar wajib militer Panglima Gandewa bikin lorong barat tegang.", "emote": &"alert"},
		{"text": "Shift tambang baru naik, catat gerobak yang keluar malam.", "emote": &""},
		{"text": "Bengkel Perakit Lingga kurang baja, jatah Istana ditahan lagi.", "emote": &"rumor"},
	],
}

const PATROL_CHATTER_RAIN: Array[Dictionary] = [
	{"text": "Papan tembok licin kena hujan, melangkah pelan dan jaga lampu.", "emote": &"rain"},
	{"text": "Hujan begini surat jalur cepat sering basah, cek segelnya.", "emote": &"rain"},
	{"text": "Kabut hujan menutup jalan selatan, tetap awasi luar tembok.", "emote": &"rain"},
	{"text": "Untung pemburu Tapak Senja tetap ronda di luar meski hujan.", "emote": &"rain"},
]

const PATROL_CHATTER_NIGHT_DIM: Array[Dictionary] = [
	{"text": "Lentera kristal tembok agak meredup, siapkan minyak cadangan.", "emote": &"rumor"},
	{"text": "Jaga malam panjang. Gerobak tanpa lentera segera tahan di pos.", "emote": &"alert"},
	{"text": "Regu malam Balai Pemburu baru melintas bawah tembok, aman.", "emote": &""},
]

const PATROL_CHATTER_NIGHT_STEADY: Array[Dictionary] = [
	{"text": "Malam ini lentera tembok menyala tenang, semoga jalur jelas.", "emote": &""},
	{"text": "Regu malam Balai Pemburu baru melintas bawah tembok, aman.", "emote": &""},
	{"text": "Jaga malam tertib. Kapten Bratasena cek pos tiap dua jam.", "emote": &""},
]

const PATROL_CHATTER_LATE: Array[Dictionary] = [
	{"text": "Kapten Bratasena perketat razia surat, jangan ada peti lolos.", "emote": &"alert"},
	{"text": "Prajurit baru makin banyak ditarik atas perintah Panglima Gandewa.", "emote": &"rumor"},
	{"text": "Pemburu Tapak Senja bilang jejak peti gelap menuju ke timur.", "emote": &"rumor"},
]

static var _merlon_overlay_cache: Dictionary = {}

## Balon ucapan jaga kontekstual untuk 14 flag Okta-Quest yang paling relevan bagi garnisun & gerbang kota.
## Hanya dipakai bila flag aktif (0 perubahan pada baseline 0-flag).
const PATROL_CHATTER_HEXA_ORDER: Array[StringName] = [
	&"bm1_pajak_ditinjau_istana",
	&"bm1_jalur_pangan_terbuka",
	&"bm2_jalur_tikus_disegel",
	&"bm2_peti_bertanda_dilacak",
	&"bm3_manifes_timur_terbuka",
	&"bm_nota_widya_diam",
	&"bm_nota_bratasena_buka",
	&"bm_buku_publikasi_terbuka",
	&"bm_sendaru_reformasi_cakra",
	&"bm_sendaru_pasokan_gandewa",
	&"bm_balai_mandiri_koperasi",
	&"bm_balai_piagam_garnisun",
	&"bm_kuil_rawat_warga",
	&"bm_kuil_jaga_katedral",
]

const PATROL_CHATTER_HEXA: Dictionary = {
	&"bm1_pajak_ditinjau_istana": {"text": "Timbangan karung gandum kini dicatat, periksa tiap segelnya.", "emote": &"alert"},
	&"bm1_jalur_pangan_terbuka": {"text": "Gerobak gandum ke Kota Bawah lewat, biarkan jalan lancar.", "emote": &""},
	&"bm2_jalur_tikus_disegel": {"text": "Jalan tikus timur sudah disegel, gerobak gelap berkurang.", "emote": &""},
	&"bm2_peti_bertanda_dilacak": {"text": "Peti bertanda dilacak sampai Ibu Kota, catat tiap cap lilin.", "emote": &"rumor"},
	&"bm3_manifes_timur_terbuka": {"text": "Kayu perahu dan obat dari timur lewat gerbang, periksa manifesnya.", "emote": &""},
	&"bm_nota_widya_diam": {"text": "Gaji jaga cair tepat waktu, tapi cap kuningan tetap diawasi.", "emote": &"rumor"},
	&"bm_nota_bratasena_buka": {"text": "Peti Serikat kini dibongkar di gerbang, antrean memang panjang.", "emote": &"alert"},
	&"bm_buku_publikasi_terbuka": {"text": "Warga ramai membahas data lentera, jaga agar tidak ricuh.", "emote": &"alert"},
	&"bm_sendaru_reformasi_cakra": {"text": "Surat tarik paksa dicabut, regu sukarelawan baru mulai berjaga.", "emote": &""},
	&"bm_sendaru_pasokan_gandewa": {"text": "Kereta baja dan ransum ke Sendaru lewat, beri jalan lebih dulu.", "emote": &"alert"},
	&"bm_balai_mandiri_koperasi": {"text": "Balai Tapak Senja tetap mandiri lewat koperasi; tukar kabar tetap lancar.", "emote": &"rumor"},
	&"bm_balai_piagam_garnisun": {"text": "Regu Balai berpiagam ikut isi pos perbatasan, peti baja barusan masuk.", "emote": &""},
	&"bm_kuil_rawat_warga": {"text": "Panduan lentera sudah beredar ke desa; awasi tas gerobak dari penjarah serpihan.", "emote": &"alert"},
	&"bm_kuil_jaga_katedral": {"text": "Kurir kuota serpihan Katedral lewat gerbang; kawal tertib dan jaga dari pencuri.", "emote": &""},
}


class _GuardFootShadow extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(-5.0, -2.0, 10.0, 2.0), COL_FOOT_SHADOW)
		draw_rect(Rect2(-3.0, -3.0, 6.0, 4.0), COL_FOOT_SHADOW)


class _GuardLanternDraw extends Node2D:
	var core_alpha: float = 1.0

	func _draw() -> void:
		if core_alpha <= 0.05:
			return
		draw_rect(Rect2(-2.0, -3.0, 4.0, 5.0), Color(COL_LANTERN_FRAME.r, COL_LANTERN_FRAME.g, COL_LANTERN_FRAME.b, core_alpha))
		draw_rect(Rect2(-1.0, -2.0, 2.0, 3.0), Color(COL_LANTERN_CORE.r, COL_LANTERN_CORE.g, COL_LANTERN_CORE.b, core_alpha))


var _region_id: StringName = &"kgate"
var _ysorted: Node2D = null
var _high_quality: bool = true
var _hour: float = 9.0
var _rain_intensity: float = 0.0
var _weather_mode: StringName = &"clear"
var _story_stage: int = 0
var _time: float = 0.0
var _redraw_acc: float = 0.0
var _chatter_cooldown: float = 4.0
var _chatter_seq: int = 0
var _player_ref: Node2D = null
var _player_lookup_acc: float = 0.0
var _guards: Array[Dictionary] = []
var _fade_overlays: Array[Dictionary] = []
var _merlon_overlay_count: int = 0


func configure(rid: StringName, ysorted: Node2D) -> void:
	_region_id = rid
	_ysorted = ysorted
	_disconnect_guard_notifiers()
	_guards.clear()
	_fade_overlays.clear()
	_merlon_overlay_count = 0
	if ysorted == null:
		return

	var h_segs: Array[Dictionary] = []
	var v_segs: Array[Dictionary] = []
	var towers: Array[Vector2] = []
	var gatehouses: Array[Vector2] = []

	for ch: Node in ysorted.get_children():
		var body: StaticBody2D = ch as StaticBody2D
		if body == null:
			continue
		var spr: Sprite2D = body.get_node_or_null(^"Sprite2D") as Sprite2D
		if spr == null or spr.texture == null:
			continue
		var tpath: String = spr.texture.resource_path.to_lower()
		var pos: Vector2 = body.position
		if tpath.contains("sp_b_citywall_h") or tpath.contains("sp_b_citywall_l") or tpath.contains("sp_b_citywall_r"):
			var hw: float = float(spr.texture.get_width()) * absf(spr.scale.x) * 0.5
			h_segs.append({
				"body": body,
				"spr": spr,
				"tex": spr.texture,
				"pos": pos,
				"x0": pos.x - hw,
				"x1": pos.x + hw,
				"y": pos.y,
			})
		elif tpath.contains("sp_b_citywall_v"):
			var vh: float = float(spr.texture.get_height()) * absf(spr.scale.y)
			v_segs.append({
				"body": body,
				"pos": pos,
				"y0": pos.y - vh,
				"y1": pos.y,
				"x": pos.x,
			})
		elif tpath.contains("sp_b_citywall_tower"):
			towers.append(pos)
		elif tpath.contains("sp_b_gatehouse"):
			gatehouses.append(pos)

	var guard_idx: int = 0
	guard_idx = _build_horizontal_patrols(h_segs, towers, gatehouses, guard_idx)
	guard_idx = _build_vertical_patrols(v_segs, towers, guard_idx)
	_build_gatehouse_patrols(gatehouses, guard_idx)


func _ready() -> void:
	_sync_world_context()
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"quest_updated") and not EventsBus.ref.quest_updated.is_connected(_on_quest_updated):
			EventsBus.ref.quest_updated.connect(_on_quest_updated)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	for g: Dictionary in _guards:
		_apply_guard_visual(g)
	_sync_lantern_visibility()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"quest_updated") and EventsBus.ref.quest_updated.is_connected(_on_quest_updated):
			EventsBus.ref.quest_updated.disconnect(_on_quest_updated)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
	_disconnect_guard_notifiers()
	_guards.clear()
	_fade_overlays.clear()


func _sync_world_context() -> void:
	if GameStateStore.ref != null:
		_hour = GameStateStore.ref.world_hour
		_high_quality = GameStateStore.ref.visual_quality_high
		_story_stage = GameStateStore.ref.story_stage
	if WeatherOverlay.ref != null:
		_rain_intensity = WeatherOverlay.ref.rain_intensity
		_weather_mode = WeatherOverlay.ref.weather_mode
	else:
		_rain_intensity = 0.0
		_weather_mode = &"clear"


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_time = fmod(_time + delta, TAU * 100.0)
	if _chatter_cooldown > 0.0:
		_chatter_cooldown = maxf(0.0, _chatter_cooldown - delta)
	if _player_lookup_acc > 0.0:
		_player_lookup_acc = maxf(0.0, _player_lookup_acc - delta)
	_sync_fade_overlays()
	step_patrol(delta)
	_redraw_acc += delta
	if _redraw_acc >= REDRAW_STEP:
		_redraw_acc = 0.0
		if WeatherOverlay.ref != null:
			_rain_intensity = WeatherOverlay.ref.rain_intensity
			_weather_mode = WeatherOverlay.ref.weather_mode
		_sync_lantern_visibility()
		_sync_bubbles_visibility()


func step_patrol(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var rain_speed_scale: float = 0.88 if (_rain_intensity >= 0.35 or _weather_mode == &"rain") else 1.0
	for g: Dictionary in _guards:
		var vis: bool = bool(g.get("on_screen", true))
		var rig_v: Variant = g["rig"]
		if rig_v != null and is_instance_valid(rig_v):
			var rig: PixelKitRig = rig_v as PixelKitRig
			if rig != null:
				var mode: ProcessMode = PROCESS_MODE_INHERIT if vis else PROCESS_MODE_DISABLED
				if rig.process_mode != mode:
					rig.process_mode = mode
		var state: String = str(g["state"])
		if state == "watch":
			var rem: float = float(g["watch_timer"]) - delta
			g["watch_timer"] = rem
			if not bool(g.get("glanced", false)) and rem <= float(g.get("watch_half", 1.2)):
				g["glanced"] = true
				_apply_guard_glance(g)
			if rem <= 0.0:
				g["state"] = "walk"
				g["glanced"] = false
				var next_dir: int = -int(g["dir"])
				if float(g["t"]) <= 0.02:
					next_dir = 1
				elif float(g["t"]) >= 0.98:
					next_dir = -1
				g["dir"] = next_dir
				_apply_guard_visual(g)
			continue

		var p_min: float = float(g["min"])
		var p_max: float = float(g["max"])
		var span: float = maxf(1.0, p_max - p_min)
		var dir_sign: int = int(g["dir"])
		var speed: float = float(g["speed"]) * rain_speed_scale
		var prev_t: float = float(g["t"])
		var next_t: float = prev_t + float(dir_sign) * (speed * delta / span)
		var mid_t: float = float(g["mid_watch_t"])
		var hit_end: bool = false
		var hit_mid: bool = false

		if next_t <= 0.0:
			next_t = 0.0
			hit_end = true
		elif next_t >= 1.0:
			next_t = 1.0
			hit_end = true
		elif mid_t > 0.15 and mid_t < 0.85:
			if (prev_t < mid_t and next_t >= mid_t) or (prev_t > mid_t and next_t <= mid_t):
				next_t = mid_t
				hit_mid = true

		g["t"] = next_t
		_update_guard_node_transform(g)

		if hit_end or hit_mid:
			g["state"] = "watch"
			g["glanced"] = false
			var phase: float = float(g["seed"]) * 0.37
			var extra_rain_watch: float = 0.55 if _rain_intensity >= 0.35 else 0.0
			var w_dur: float = 2.2 + fmod(phase, 2.2) + extra_rain_watch
			g["watch_timer"] = w_dur
			g["watch_half"] = w_dur * 0.5
			if hit_end:
				g["dir"] = 1 if next_t <= 0.01 else -1
			_apply_guard_visual(g)
			_try_show_guard_callout(g)


func get_guard_count() -> int:
	return _guards.size()


func get_merlon_overlay_count() -> int:
	return _merlon_overlay_count


func get_guard_states() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for g: Dictionary in _guards:
		var root_n: Node2D = g["root"] as Node2D
		var vis_n: Node2D = g["visual"] as Node2D
		var rig: PixelKitRig = g["rig"] as PixelKitRig
		var glow: Sprite2D = g["glow"] as Sprite2D
		out.append({
			"name": String(root_n.name) if root_n != null else "",
			"kind": str(g["kind"]),
			"state": str(g["state"]),
			"anchor_pos": root_n.position if root_n != null else Vector2.ZERO,
			"feet_world_pos": (root_n.position + vis_n.position) if (root_n != null and vis_n != null) else Vector2.ZERO,
			"dir": rig.current_dir if rig != null else "S",
			"action": rig.current_action if rig != null else "idle",
			"lantern_on": glow != null and glow.visible,
		})
	return out


func set_preview_hour(hour: float) -> void:
	_hour = hour
	_sync_lantern_visibility()


func _on_time_changed(hour: float) -> void:
	_hour = hour
	_sync_lantern_visibility()


func _on_weather_changed(mode: StringName) -> void:
	_weather_mode = mode
	if WeatherOverlay.ref != null:
		_rain_intensity = WeatherOverlay.ref.rain_intensity
	elif mode == &"rain":
		_rain_intensity = 0.65
	else:
		_rain_intensity = 0.0
	_sync_lantern_visibility()


func _on_quest_updated() -> void:
	if GameStateStore.ref != null:
		_story_stage = GameStateStore.ref.story_stage


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_sync_lantern_visibility()


static func pick_patrol_callout(
	rid: StringName,
	hour: float,
	rain_intensity: float,
	story_stage: int,
	seed_idx: int,
	flags: Dictionary = {}
) -> Dictionary:
	var idx: int = absi(seed_idx)
	var h: float = fposmod(hour, 24.0)
	var is_night: bool = h >= 19.0 or h < 5.0
	var is_rain: bool = rain_intensity >= 0.35
	if is_rain and (idx % 2 == 0):
		return (PATROL_CHATTER_RAIN[idx % PATROL_CHATTER_RAIN.size()] as Dictionary).duplicate()
	if is_night and (idx % 3 == 1):
		var night_pool: Array[Dictionary] = PATROL_CHATTER_NIGHT_STEADY if story_stage >= 18 else PATROL_CHATTER_NIGHT_DIM
		return (night_pool[idx % night_pool.size()] as Dictionary).duplicate()
	if story_stage >= 17 and (idx % 4 == 3):
		return (PATROL_CHATTER_LATE[idx % PATROL_CHATTER_LATE.size()] as Dictionary).duplicate()
	if not flags.is_empty() and (idx % 3 == 2):
		var hexa_active: Array[StringName] = []
		for hk: StringName in PATROL_CHATTER_HEXA_ORDER:
			if bool(flags.get(String(hk), false)):
				hexa_active.append(hk)
		if not hexa_active.is_empty():
			var pick_key: StringName = hexa_active[int(float(idx) / 3.0) % hexa_active.size()]
			return (PATROL_CHATTER_HEXA[pick_key] as Dictionary).duplicate()
	var dist_pool: Array = PATROL_CHATTER_BY_DISTRICT.get(rid, PATROL_CHATTER_BY_DISTRICT[&"kgate"]) as Array
	if dist_pool.is_empty():
		return {"text": "", "emote": &""}
	return (dist_pool[idx % dist_pool.size()] as Dictionary).duplicate()


func _find_player_global_pos() -> Vector2:
	if _player_ref != null and is_instance_valid(_player_ref):
		return _player_ref.global_position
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
	return _player_ref.global_position


func _try_show_guard_callout(g: Dictionary) -> void:
	if DisplayServer.get_name() == "headless" or _chatter_cooldown > 0.0:
		return
	if not bool(g.get("on_screen", false)):
		return
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return
	var visual: Node2D = g["visual"] as Node2D
	if visual == null or not is_instance_valid(visual):
		return
	var ppos: Vector2 = _find_player_global_pos()
	if ppos.x < 1e9 and visual.global_position.distance_to(ppos) > CHATTER_PLAYER_RANGE:
		return
	var bubble: NpcChatBubble = g.get("bubble", null) as NpcChatBubble
	if bubble == null or not is_instance_valid(bubble):
		bubble = NpcChatBubble.new()
		bubble.position = Vector2(0.0, -44.0)
		visual.add_child(bubble)
		g["bubble"] = bubble
	var live_flags: Dictionary = GameStateStore.ref.flags if GameStateStore.ref != null else {}
	var line_data: Dictionary = pick_patrol_callout(_region_id, _hour, _rain_intensity, _story_stage, int(g["seed"]) + _chatter_seq, live_flags)
	var txt: String = str(line_data.get("text", ""))
	if txt.is_empty():
		return
	var emote: StringName = line_data.get("emote", &"") as StringName
	bubble.show_message(txt, emote, CHATTER_DURATION)
	_chatter_seq += 1
	_chatter_cooldown = lerpf(CHATTER_COOLDOWN_MIN, CHATTER_COOLDOWN_MAX, float(_chatter_seq % 5) / 4.0)


func _sync_bubbles_visibility() -> void:
	var dlg_open: bool = DialogueBox.ref != null and DialogueBox.ref.is_open()
	for g: Dictionary in _guards:
		var bubble: NpcChatBubble = g.get("bubble", null) as NpcChatBubble
		if bubble == null or not is_instance_valid(bubble):
			continue
		if dlg_open or not bool(g.get("on_screen", true)):
			if bubble.is_showing():
				bubble.hide_bubble()


func _apply_guard_glance(g: Dictionary) -> void:
	var rig: PixelKitRig = g["rig"] as PixelKitRig
	if rig == null or not rig.is_node_ready():
		return
	var kind: String = str(g["kind"])
	var face_d: String = rig.current_dir
	if kind == "h" or kind == "gate":
		face_d = "SE" if face_d == "SW" or face_d == "S" else "SW"
	elif kind == "v":
		face_d = "SW" if float(g["fixed"]) < 680.0 else "SE"
	rig.face_dir(face_d)
	_position_lantern_for_dir(g, face_d)


func _build_horizontal_patrols(
	h_segs: Array[Dictionary],
	towers: Array[Vector2],
	gatehouses: Array[Vector2],
	guard_idx: int
) -> int:
	if h_segs.is_empty():
		return guard_idx
	var rows: Array[Dictionary] = []
	for seg: Dictionary in h_segs:
		var sy: float = float(seg["y"])
		var assigned: bool = false
		for row: Dictionary in rows:
			if absf(sy - float(row["y"])) <= 8.0:
				(row["segs"] as Array).append(seg)
				assigned = true
				break
		if not assigned:
			rows.append({"y": sy, "segs": [seg]})

	var active_segs: Dictionary = {}
	for row: Dictionary in rows:
		var row_y: float = float(row["y"])
		var seg_list: Array = row["segs"] as Array
		seg_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["x0"]) < float(b["x0"]))
		var merged: Array[Vector2] = []
		for seg: Dictionary in seg_list:
			var sx0: float = float(seg["x0"])
			var sx1: float = float(seg["x1"])
			if merged.is_empty() or sx0 > merged[merged.size() - 1].y + 20.0:
				merged.append(Vector2(sx0, sx1))
			else:
				merged[merged.size() - 1].y = maxf(merged[merged.size() - 1].y, sx1)

		var blockers: Array[Vector2] = []
		for tw: Vector2 in towers:
			if absf(tw.y - row_y) <= 36.0:
				blockers.append(Vector2(tw.x - 56.0, tw.x + 56.0))
		for gh: Vector2 in gatehouses:
			if absf(gh.y - row_y) <= 36.0:
				blockers.append(Vector2(gh.x - 142.0, gh.x + 142.0))

		var walkable_spans: Array[Vector2] = _subtract_intervals(merged, blockers)
		for sp: Vector2 in walkable_spans:
			var p0: float = sp.x + WALL_END_MARGIN
			var p1: float = sp.y - WALL_END_MARGIN
			var span_len: float = p1 - p0
			if span_len < H_WALL_MIN_SPAN:
				continue
			for seg: Dictionary in seg_list:
				if float(seg["x1"]) >= p0 - 24.0 and float(seg["x0"]) <= p1 + 24.0:
					active_segs[seg["body"]] = seg
			var count: int = 1 if span_len < 340.0 else (2 if span_len < 860.0 else 3)
			var slot_len: float = span_len / float(count)
			for i: int in count:
				var s_min: float = p0 + slot_len * float(i) + (12.0 if i > 0 else 0.0)
				var s_max: float = p0 + slot_len * float(i + 1) - (12.0 if i + 1 < count else 0.0)
				if s_max - s_min < 36.0:
					s_min = p0 + slot_len * float(i)
					s_max = p0 + slot_len * float(i + 1)
				_spawn_guard("h", row_y, s_min, s_max, 99999.0, guard_idx)
				guard_idx += 1

	for seg_key: Variant in active_segs.keys():
		_attach_merlon_overlay(active_segs[seg_key] as Dictionary)
	return guard_idx


func _build_vertical_patrols(
	v_segs: Array[Dictionary],
	towers: Array[Vector2],
	guard_idx: int
) -> int:
	if v_segs.is_empty():
		return guard_idx
	var cols: Array[Dictionary] = []
	for seg: Dictionary in v_segs:
		var sx: float = float(seg["x"])
		var assigned: bool = false
		for col: Dictionary in cols:
			if absf(sx - float(col["x"])) <= 8.0:
				(col["segs"] as Array).append(seg)
				assigned = true
				break
		if not assigned:
			cols.append({"x": sx, "segs": [seg]})

	for col: Dictionary in cols:
		var col_x: float = float(col["x"])
		var seg_list: Array = col["segs"] as Array
		seg_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["y0"]) < float(b["y0"]))
		var runs: Array[Vector2] = []
		for seg: Dictionary in seg_list:
			var sy0: float = float(seg["y0"])
			var sy1: float = float(seg["y1"])
			if runs.is_empty() or sy0 > runs[runs.size() - 1].y + 24.0:
				runs.append(Vector2(sy0, sy1))
			else:
				runs[runs.size() - 1].y = maxf(runs[runs.size() - 1].y, sy1)

		for r: Vector2 in runs:
			var y_min: float = r.x + 28.0
			if r.x < 16.0:
				y_min = maxf(y_min, 44.0)
			var y_max: float = r.y - 24.0
			var south_tower_y: float = 99999.0
			for tw: Vector2 in towers:
				if absf(tw.x - col_x) > 44.0:
					continue
				if tw.y < r.x + 140.0:
					y_min = maxf(y_min, tw.y + 30.0)
				elif tw.y > r.y - 80.0:
					y_max = minf(y_max, tw.y - 182.0)
					south_tower_y = minf(south_tower_y, tw.y)

			var span_len: float = y_max - y_min
			if span_len < V_WALL_MIN_SPAN:
				continue
			var count: int = 1 if span_len < 580.0 else 2
			var slot_len: float = span_len / float(count)
			for i: int in count:
				var s_min: float = y_min + slot_len * float(i) + (14.0 if i > 0 else 0.0)
				var s_max: float = y_min + slot_len * float(i + 1) - (14.0 if i + 1 < count else 0.0)
				_spawn_guard("v", col_x, s_min, s_max, south_tower_y, guard_idx)
				guard_idx += 1
	return guard_idx


func _build_gatehouse_patrols(gatehouses: Array[Vector2], guard_idx: int) -> int:
	for gh: Vector2 in gatehouses:
		_spawn_guard("gate", gh.y, gh.x - 26.0, gh.x + 26.0, 99999.0, guard_idx)
		guard_idx += 1
	return guard_idx


static func _subtract_intervals(intervals: Array[Vector2], blockers: Array[Vector2]) -> Array[Vector2]:
	var cur: Array[Vector2] = intervals.duplicate()
	for blk: Vector2 in blockers:
		var nxt: Array[Vector2] = []
		for iv: Vector2 in cur:
			if blk.y <= iv.x or blk.x >= iv.y:
				nxt.append(iv)
				continue
			if blk.x > iv.x:
				nxt.append(Vector2(iv.x, blk.x))
			if blk.y < iv.y:
				nxt.append(Vector2(blk.y, iv.y))
		cur = nxt
	return cur


func _spawn_guard(
	kind: String,
	fixed_axis: float,
	p_min: float,
	p_max: float,
	south_tower_y: float,
	idx: int
) -> void:
	var gname: String = "WallPatrolGuard_%s_%d" % [String(_region_id), idx]
	if _ysorted.get_node_or_null(gname) != null:
		return
	var seed_val: int = absi((String(_region_id) + "_" + kind + "_" + str(idx)).hash())
	var t0: float = 0.24 + float(seed_val % 53) / 100.0
	var dir0: int = 1 if (idx % 2 == 0) else -1
	var speed: float = lerpf(WALK_SPEED_MIN, WALK_SPEED_MAX, float((seed_val / 7) % 11) / 10.0)

	var root_node: Node2D = Node2D.new()
	root_node.name = gname
	root_node.z_index = 0

	var visual: Node2D = Node2D.new()
	visual.name = "VisualRoot"
	root_node.add_child(visual)

	if kind != "gate":
		var sh: _GuardFootShadow = _GuardFootShadow.new()
		sh.name = "FootShadow"
		sh.z_index = 0
		visual.add_child(sh)

	var rig: PixelKitRig = PIXEL_KIT_RIG_SCENE.instantiate() as PixelKitRig
	rig.name = "PixelKitRig"
	rig.skin = "knight_v7_2"
	rig.use_v2_visual = true
	rig.v2_outfit_key = gname
	rig.position = Vector2(0.0, -28.0)
	rig.playback_speed = 0.72
	visual.add_child(rig)

	var l_node: _GuardLanternDraw = _GuardLanternDraw.new()
	l_node.name = "NightLantern"
	l_node.z_index = 1
	l_node.visible = false
	visual.add_child(l_node)

	var glow: Sprite2D = Sprite2D.new()
	glow.name = "NightLanternGlow"
	glow.texture = NightLightFx.radial_light_texture()
	glow.scale = Vector2(0.28, 0.24)
	glow.material = NightLightFx.additive_light_material()
	glow.modulate = COL_LANTERN_HALO
	glow.z_index = 2
	glow.visible = false
	l_node.add_child(glow)

	var vis_notifier: VisibleOnScreenNotifier2D = VisibleOnScreenNotifier2D.new()
	vis_notifier.name = "PatrolVis"
	vis_notifier.rect = Rect2(-56.0, -72.0, 112.0, 96.0)
	visual.add_child(vis_notifier)

	var entry: Dictionary = {
		"root": root_node,
		"visual": visual,
		"rig": rig,
		"lantern": l_node,
		"glow": glow,
		"vis": vis_notifier,
		"bubble": null,
		"on_screen": true,
		"kind": kind,
		"fixed": fixed_axis,
		"min": p_min,
		"max": p_max,
		"south_tower_y": south_tower_y,
		"t": t0,
		"dir": dir0,
		"state": "walk",
		"watch_timer": 0.0,
		"watch_half": 1.2,
		"glanced": false,
		"mid_watch_t": 0.42 + float(seed_val % 19) / 100.0,
		"speed": speed,
		"seed": seed_val,
	}

	var guard_idx: int = _guards.size()
	var cb_enter: Callable = _on_guard_screen_entered.bind(guard_idx)
	var cb_exit: Callable = _on_guard_screen_exited.bind(guard_idx)
	entry["cb_enter"] = cb_enter
	entry["cb_exit"] = cb_exit
	entry["lantern_static_drawn"] = false

	_update_guard_node_transform(entry)
	_ysorted.add_child(root_node)
	entry["on_screen"] = vis_notifier.is_on_screen() if is_inside_tree() else true
	if rig.is_node_ready():
		_apply_guard_visual(entry)
	_guards.append(entry)
	vis_notifier.screen_entered.connect(cb_enter)
	vis_notifier.screen_exited.connect(cb_exit)


func _on_guard_screen_entered(idx: int) -> void:
	if idx < 0 or idx >= _guards.size():
		return
	var g: Dictionary = _guards[idx]
	g["on_screen"] = true
	g["lantern_static_drawn"] = false
	var rig_v: Variant = g.get("rig", null)
	if rig_v != null and is_instance_valid(rig_v):
		var rig: PixelKitRig = rig_v as PixelKitRig
		if rig != null and rig.process_mode != PROCESS_MODE_INHERIT:
			rig.process_mode = PROCESS_MODE_INHERIT


func _on_guard_screen_exited(idx: int) -> void:
	if idx < 0 or idx >= _guards.size():
		return
	var g: Dictionary = _guards[idx]
	g["on_screen"] = false
	var rig_v: Variant = g.get("rig", null)
	if rig_v != null and is_instance_valid(rig_v):
		var rig: PixelKitRig = rig_v as PixelKitRig
		if rig != null and rig.process_mode != PROCESS_MODE_DISABLED:
			rig.process_mode = PROCESS_MODE_DISABLED


func _disconnect_guard_notifiers() -> void:
	for i: int in _guards.size():
		var g: Dictionary = _guards[i]
		var vis_v: Variant = g.get("vis", null)
		if vis_v == null or not is_instance_valid(vis_v):
			continue
		var vis_n: VisibleOnScreenNotifier2D = vis_v as VisibleOnScreenNotifier2D
		if vis_n == null:
			continue
		var cb_in: Callable = g.get("cb_enter", _on_guard_screen_entered.bind(i)) as Callable
		var cb_out: Callable = g.get("cb_exit", _on_guard_screen_exited.bind(i)) as Callable
		if cb_in.is_valid() and vis_n.screen_entered.is_connected(cb_in):
			vis_n.screen_entered.disconnect(cb_in)
		if cb_out.is_valid() and vis_n.screen_exited.is_connected(cb_out):
			vis_n.screen_exited.disconnect(cb_out)


func _update_guard_node_transform(g: Dictionary) -> void:
	var root_node: Node2D = g["root"] as Node2D
	var visual: Node2D = g["visual"] as Node2D
	if root_node == null or visual == null:
		return
	var kind: String = str(g["kind"])
	var fixed_val: float = float(g["fixed"])
	var pos_along: float = lerpf(float(g["min"]), float(g["max"]), float(g["t"]))

	if kind == "h":
		root_node.position = Vector2(roundf(pos_along), fixed_val + 0.5)
		visual.position = Vector2(0.0, -83.5)
	elif kind == "gate":
		root_node.position = Vector2(roundf(pos_along), fixed_val - 1.0)
		visual.position = Vector2(0.0, -145.0)
	else:
		var gy: float = roundf(pos_along)
		var south_tw: float = float(g["south_tower_y"])
		var anchor_y: float = minf(gy + 146.0, south_tw - 1.0)
		root_node.position = Vector2(fixed_val, anchor_y)
		visual.position = Vector2(0.0, gy - anchor_y)


func _apply_guard_visual(g: Dictionary) -> void:
	var rig: PixelKitRig = g["rig"] as PixelKitRig
	if rig == null or not rig.is_node_ready():
		return
	var kind: String = str(g["kind"])
	var state: String = str(g["state"])
	var dir_sign: int = int(g["dir"])
	var face_d: String = "S"
	if state == "watch":
		if kind == "v":
			face_d = "W" if float(g["fixed"]) < 680.0 else "E"
		elif kind == "gate":
			face_d = "S"
		else:
			var watch_cycle: int = (int(g["seed"]) + int(g["dir"]) + 2) % 3
			face_d = "S" if watch_cycle == 0 else ("SW" if watch_cycle == 1 else "SE")
	else:
		if kind == "v":
			face_d = "S" if dir_sign > 0 else "N"
		else:
			face_d = "E" if dir_sign > 0 else "W"

	rig.face_dir(face_d)
	if state == "walk":
		rig.playback_speed = 0.72
		rig.play("walk")
	else:
		rig.playback_speed = 0.85
		rig.play("idle")
	_position_lantern_for_dir(g, face_d)


func _position_lantern_for_dir(g: Dictionary, face_d: String) -> void:
	var l_node: _GuardLanternDraw = g["lantern"] as _GuardLanternDraw
	if l_node == null:
		return
	match face_d:
		"E", "NE", "SE":
			l_node.position = Vector2(8.0, -18.0)
		"W", "NW", "SW":
			l_node.position = Vector2(-8.0, -18.0)
		"N":
			l_node.position = Vector2(-6.0, -19.0)
		_:
			l_node.position = Vector2(7.0, -17.0)


func _sync_lantern_visibility() -> void:
	var nf: float = NightLightFx.night_factor(_hour)
	var rain_lit: bool = _rain_intensity >= 0.45
	var lit: bool = nf > 0.05 or rain_lit
	var eff_nf: float = maxf(nf, 0.58 if rain_lit else 0.0)
	var pre_crisis_clear: bool = _story_stage < 18
	var target_core: float = clampf(eff_nf * 1.15 * (0.94 if pre_crisis_clear else 1.0), 0.25, 1.0)
	for i: int in _guards.size():
		var g: Dictionary = _guards[i]
		var l_node: _GuardLanternDraw = g["lantern"] as _GuardLanternDraw
		var glow: Sprite2D = g["glow"] as Sprite2D
		if l_node == null or glow == null:
			continue
		var was_lit: bool = l_node.visible
		l_node.visible = lit
		glow.visible = lit and _high_quality
		if not lit:
			g["lantern_static_drawn"] = false
			continue
		if not bool(g.get("on_screen", true)):
			continue
		if not _high_quality:
			var pulse_static: float = 1.0
			if not was_lit or not bool(g.get("lantern_static_drawn", false)) or not is_equal_approx(l_node.core_alpha, target_core * pulse_static):
				l_node.core_alpha = target_core * pulse_static
				l_node.queue_redraw()
				g["lantern_static_drawn"] = true
			continue
		g["lantern_static_drawn"] = false
		var fi: float = float(i)
		var base_pulse: float = 0.92 + 0.08 * sin(_time * 4.2 + fi * 1.37)
		if pre_crisis_clear:
			var dip: float = 0.08 * sin(_time * 7.8 + fi * 2.1) * sin(_time * 2.3 + fi * 0.9)
			base_pulse = clampf(base_pulse * 0.90 + dip, 0.72, 1.0)
		if not was_lit or not is_equal_approx(l_node.core_alpha, target_core):
			l_node.core_alpha = target_core
			l_node.queue_redraw()
		glow.modulate = Color(COL_LANTERN_HALO.r, COL_LANTERN_HALO.g, COL_LANTERN_HALO.b, 0.40 * eff_nf * base_pulse)


func _attach_merlon_overlay(seg: Dictionary) -> void:
	var src_spr: Sprite2D = seg["spr"] as Sprite2D
	var tex: Texture2D = seg["tex"] as Texture2D
	var pos: Vector2 = seg["pos"] as Vector2
	if src_spr == null or tex == null:
		return
	var ov_tex: Texture2D = _get_front_merlon_texture(tex)
	if ov_tex == null:
		return
	var ov_name: String = "WallMerlonMask_%s_%d" % [String(_region_id), _merlon_overlay_count]
	if _ysorted.get_node_or_null(ov_name) != null:
		return
	var ov: Sprite2D = Sprite2D.new()
	ov.name = ov_name
	ov.texture = ov_tex
	ov.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ov.centered = false
	ov.position = Vector2(pos.x, pos.y + 1.0)
	ov.offset = Vector2(-float(tex.get_width()) * 0.5, -95.0)
	ov.scale = Vector2(absf(src_spr.scale.x), absf(src_spr.scale.y))
	_ysorted.add_child(ov)
	_merlon_overlay_count += 1
	var body: StaticBody2D = seg["body"] as StaticBody2D
	if body is BuildingProp:
		_fade_overlays.append({"src": src_spr, "ov": ov})


func _sync_fade_overlays() -> void:
	if _fade_overlays.is_empty():
		return
	for pair: Dictionary in _fade_overlays:
		var src_v: Variant = pair["src"]
		var ov_v: Variant = pair["ov"]
		if src_v == null or ov_v == null or not is_instance_valid(src_v) or not is_instance_valid(ov_v):
			continue
		var src: Sprite2D = src_v as Sprite2D
		var ov: Sprite2D = ov_v as Sprite2D
		if src == null or ov == null:
			continue
		var src_a: float = src.modulate.a
		var same_mat: bool = ov.material == src.material
		if is_equal_approx(ov.modulate.a, src_a) and same_mat:
			continue
		if not is_equal_approx(ov.modulate.a, src_a):
			ov.modulate.a = src_a
		if not same_mat:
			ov.material = src.material


static func _get_front_merlon_texture(src_tex: Texture2D) -> Texture2D:
	if src_tex == null:
		return null
	var key: String = src_tex.resource_path
	if not key.is_empty() and _merlon_overlay_cache.has(key):
		return _merlon_overlay_cache[key] as Texture2D
	var src_img: Image = src_tex.get_image()
	if src_img == null or src_img.is_empty():
		return null
	var w: int = src_img.get_width()
	var h: int = src_img.get_height()
	if w <= 0 or h < 41:
		return null

	var is_merlon: PackedByteArray = PackedByteArray()
	is_merlon.resize(w)
	for x: int in w:
		var hit: int = 0
		for sy: int in [23, 24, 25]:
			var c: Color = src_img.get_pixel(x, sy)
			if c.a > 0.5 and c.r > 0.58 and c.g > 0.54 and c.b > 0.39 and (c.r - c.b) < 0.26:
				hit = 1
				break
		is_merlon[x] = hit

	var dilated: PackedByteArray = PackedByteArray()
	dilated.resize(w)
	for x: int in w:
		var d: int = is_merlon[x]
		if x > 0 and is_merlon[x - 1] == 1:
			d = 1
		if x + 1 < w and is_merlon[x + 1] == 1:
			d = 1
		dilated[x] = d

	var mask_img: Image = Image.create(w, 19, false, Image.FORMAT_RGBA8)
	for dy: int in 19:
		var sy: int = 22 + dy
		var solid_lip: bool = sy >= 34
		for x: int in w:
			if solid_lip or dilated[x] == 1:
				mask_img.set_pixel(x, dy, src_img.get_pixel(x, sy))

	var out_tex: ImageTexture = ImageTexture.create_from_image(mask_img)
	if not key.is_empty():
		_merlon_overlay_cache[key] = out_tex
	return out_tex

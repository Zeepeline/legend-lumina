class_name DockBoatRig
extends Node2D
## Perahu kayu mengapung lembut di tepi dermaga (Danau Cermin, Desa Pesisir, & Sungai Senja)
## lengkap dengan patok tambat kayu di daratan, tali tambat melengkung realistis, riak air 1-px,
## pelita senja/malam sadar wilayah, dan inspeksi tambatan ringan bebas kolider.

const BOAT_TEX: Texture2D = preload("res://assets/art/props/prop_wooden_boat.png")

@export var post_offset: Vector2 = Vector2(28.0, 26.0)
@export var flip_boat: bool = false
@export var phase_offset: float = 0.0
@export var with_pier: bool = false

const REDRAW_STEP: float = 0.05

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _boat_spr: Sprite2D = null
var _high_quality: bool = true
var _on_screen: bool = true
var _region_id: StringName = &""
var _hour: float = 9.0
var _rain_intensity: float = 0.0
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _moor_interactable: Interactable = null
var _lantern_overlay: _DockLanternOverlay = null
var _was_lantern_active: bool = false
var _lantern_redraw_count: int = 0


class _DockLanternOverlay extends Node2D:
	var owner_rig: DockBoatRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_night_lantern_overlay(self)


func configure(moor_post_offset: Vector2, mirrored: bool = false, phase: float = 0.0, show_pier: bool = false) -> void:
	post_offset = moor_post_offset
	flip_boat = mirrored
	phase_offset = phase
	with_pier = show_pier


## Kotak lantai kayu dermaga dalam koordinat lokal DockBoatRig (untuk deteksi langkah kayu T6).
func get_pier_local_rect() -> Rect2:
	if not with_pier:
		return Rect2()
	return Rect2(roundf(post_offset.x) - 10.0, roundf(post_offset.y) - 12.0, 24.0, 24.0)


func _resolve_region_id() -> StringName:
	var cur: Node = get_parent()
	while cur != null:
		if cur.has_meta("region_id"):
			var rid: StringName = StringName(str(cur.get_meta("region_id", "")))
			if rid != &"":
				return rid
		cur = cur.get_parent()
	if is_inside_tree():
		var by_pos: StringName = WorldLayout.region_at(global_position)
		if by_pos != &"":
			return by_pos
	if GameStateStore.ref != null:
		return WorldLayout.id_from_path(GameStateStore.ref.current_map)
	return &""


static func night_lantern_strength_at(hour: float, rain_intensity: float) -> float:
	if rain_intensity >= 0.45:
		return 0.0
	var h: float = fposmod(hour, 24.0)
	if h >= 18.2 or h < 5.0:
		return 1.0
	if h >= 17.5 and h < 18.2:
		return lerpf(0.25, 1.0, clampf((h - 17.5) / 0.7, 0.0, 1.0))
	if h >= 5.0 and h < 5.5:
		return lerpf(1.0, 0.25, clampf((h - 5.0) / 0.5, 0.0, 1.0))
	return 0.0


func get_night_lantern_strength() -> float:
	return night_lantern_strength_at(_hour, _rain_intensity)


func get_lantern_redraw_count() -> int:
	return _lantern_redraw_count


func _is_evening_or_night() -> bool:
	var h: float = fposmod(_hour, 24.0)
	return h >= 17.5 or h < 5.5


func _moor_prompt_text() -> String:
	match _region_id:
		&"desa_pesisir":
			return "[E] Periksa Perahu Dermaga Teluk"
		&"lake":
			return "[E] Periksa Perahu Danau Cermin"
		&"river":
			return "[E] Periksa Sampan Sungai Senja"
		&"swamp":
			return "[E] Periksa Sampan Rawa Senja"
		_:
			return "[E] Periksa Perahu Tambatan"


func _setup_moor_interactable() -> void:
	if _moor_interactable != null and is_instance_valid(_moor_interactable):
		_moor_interactable.dynamic_prompt = _moor_prompt_text()
		return
	var inter: Interactable = Interactable.new()
	inter.name = "BoatMoorInteractable"
	inter.position = post_offset
	inter.collision_layer = 64
	inter.collision_mask = 0
	inter.dynamic_prompt = _moor_prompt_text()
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: CircleShape2D = CircleShape2D.new()
	sh.radius = 20.0
	cs.shape = sh
	inter.add_child(cs)
	inter.interacted.connect(_on_moor_interacted)
	add_child(inter)
	_moor_interactable = inter


## Status langsung armada pelayaran niaga untuk tambatan dermaga wilayah ini.
## Menghubungkan `perahu_teluk_pesisir` (`desa_pesisir`) & `tongkang_sungai_senja` (`lake`/`river`/`swamp`).
static func live_dock_fleet_line(region_id: StringName, gs: GameStateStore) -> String:
	if gs == null or gs.transport_sim == null:
		return ""
	var fleet_id: StringName = &""
	match region_id:
		&"desa_pesisir":
			fleet_id = &"perahu_teluk_pesisir"
		&"lake", &"river", &"swamp":
			fleet_id = &"tongkang_sungai_senja"
		_:
			return ""
	var st: Dictionary = gs.transport_sim.get_fleet_state(fleet_id)
	if st.is_empty():
		return ""
	var status: StringName = st.get("status", &"en_route") as StringName
	var fleet_name: String = ContinentGeography.sanitize_text(str(st.get("name", "Armada Perahu")))
	var going_fwd: bool = bool(st.get("going_forward", true))
	var wait_h: float = float(st.get("wait_hours", 0.0))

	if status == &"disrupted":
		if fleet_id == &"perahu_teluk_pesisir":
			return "Kabar Pelayaran: %s sedang terhadang pencegat di perairan teluk! Ikuti tanda Suar Pantai di pesisir tenggara Desa Pesisir untuk membantu membebaskan jalurnya." % fleet_name
		return "Kabar Pelayaran: %s sedang tertahan pencegat di hilir muara! Periksa tanda Suar Pantai di tepian barat Rawa Senja untuk mengamankan jalur air." % fleet_name

	var msg: String = ""
	if wait_h > 0.0 or status == &"unloading":
		if fleet_id == &"perahu_teluk_pesisir":
			var dock_label: String = "dermaga Desa Pesisir" if going_fwd else "muara Rawa Senja"
			msg = "Kabar Pelayaran: %s sedang bongkar-muat karung garam laut dan balok kayu di %s." % [fleet_name, dock_label]
		else:
			var dock_label2: String = "dermaga Danau Cermin" if going_fwd else "tambatan Rawa Senja"
			msg = "Kabar Pelayaran: %s sedang bongkar-muat kayu dan garam pesisir di %s." % [fleet_name, dock_label2]
	elif status == &"delayed_rain":
		if fleet_id == &"perahu_teluk_pesisir":
			msg = "Kabar Pelayaran: %s tetap mengangkut bongkar-muat garam laut dan kayu perlahan menembus hujan teluk." % fleet_name
		else:
			msg = "Kabar Pelayaran: %s berlayar hati-hati di bawah guyuran hujan membawa pasokan kayu dan garam sungai." % fleet_name
	else:
		if fleet_id == &"perahu_teluk_pesisir":
			if going_fwd:
				msg = "Kabar Pelayaran: %s sedang berlayar lancar membawa bongkar-muat garam laut dan ikan asap menuju muara selatan." % fleet_name
			else:
				msg = "Kabar Pelayaran: %s sedang berlayar kembali ke teluk membawa bongkar-muat kayu dan paku perbaikan perahu." % fleet_name
		else:
			if going_fwd:
				msg = "Kabar Pelayaran: %s sedang menyusuri arus Sungai Senja membawa bongkar-muat kayu dan hasil hulu menuju hilir." % fleet_name
			else:
				msg = "Kabar Pelayaran: %s sedang melaju ke hulu Danau Cermin membawa bongkar-muat garam pesisir dan herba." % fleet_name

	if gs.is_market_day():
		msg += " Keramaian Hari Pasar membuat jadwal angkut air hari ini lebih padat sejak fajar."
	return msg


func _on_moor_interacted(_by: Node) -> void:
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return
	if EventsBus.ref == null:
		return
	var night: bool = _is_evening_or_night()
	var speaker: String = "Tambatan Perahu"
	var lines: PackedStringArray = PackedStringArray()
	match _region_id:
		&"desa_pesisir":
			speaker = "Dermaga Teluk Desa Pesisir"
			if night:
				lines = PackedStringArray([
					"Lentera minyak di haluan perahu nelayan berayun pelan mengikuti alun teluk.",
					"Beberapa bekas lilitan tali baru masih hangat terikat di patok kayu, seperti bekas sekoci malam yang biasa singgah diam-diam di dermaga Nahkoda Pandu.",
				])
			else:
				lines = PackedStringArray([
					"Perahu kayu ini berbau garam laut dan asap tungku pengeringan ikan Desa Pesisir.",
					"Jaring bersih tersampir rapi di buritan, siap menemani anak buah Nahkoda Pandu melaut begitu angin teluk tenang.",
				])
		&"lake":
			speaker = "Dermaga Kayu Danau Cermin"
			if night:
				lines = PackedStringArray([
					"Pelita di patok dermaga memantul panjang di permukaan Danau Cermin yang nyaris tak beriak.",
					"Dari arah pulau kecil di tengah danau, semilir angin malam membawa keheningan dari Kuil Penjaga Cahaya.",
				])
			else:
				lines = PackedStringArray([
					"Sampan tua ini terikat rapi di papan dermaga Danau Cermin.",
					"Air danau begitu bening hingga bayangan pepohonan tepi dan atap Kuil Penjaga Cahaya terlihat utuh di permukaannya.",
				])
		&"river":
			speaker = "Tambatan Sampan Sungai Senja"
			if night:
				lines = PackedStringArray([
					"Pelita kecil di haluan sampan berpendar hangat, memantulkan cahaya keemasan di atas riak arus Sungai Senja yang gelap.",
					"Embun malam membasahi lilitan tali rami di patok tepian selagi suara jangkrik bantaran sungai terdengar tenang.",
				])
			else:
				lines = PackedStringArray([
					"Sampan kayu ini ditambatkan kuat ke patok tepian agar tak terseret arus Sungai Senja.",
					"Tali raminya basah oleh embun sungai yang mengalir jernih menuju hilir selatan.",
				])
		&"swamp":
			speaker = "Tambatan Muara Rawa Senja"
			if night:
				lines = PackedStringArray([
					"Pelita minyak di haluan sampan menembus kabut tipis Rawa Senja dengan pendar kuning hangat.",
					"Air muara bergerak pelan di sela akar bakau tempat tongkang hulu biasa bertambat menjelang gelap.",
				])
			else:
				lines = PackedStringArray([
					"Sampan rawa ini terikat erat pada patok kayu di tepi muara Rawa Senja.",
					"Jejak lumpur basah dan karung garam di papan dasarnya menandakan jalur air menuju sungai dan pesisir masih dilalui.",
				])
		_:
			lines = PackedStringArray([
				"Perahu kayu ini terikat rapi pada patok tambat, berayun pelan mengikuti permukaan air.",
			])

	var fleet_line: String = live_dock_fleet_line(_region_id, GameStateStore.ref)
	if not fleet_line.is_empty():
		lines.append(fleet_line)

	var dlg: DialogueData = DialogueData.new()
	dlg.id = StringName("dock_boat_%s" % (String(_region_id) if _region_id != &"" else "default"))
	dlg.speaker_key = speaker
	dlg.line_keys = lines
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"ui_open")
	EventsBus.ref.dialogue_requested.emit(dlg)


func _ready() -> void:
	name = "DockBoatRig"
	z_index = -3
	_region_id = _resolve_region_id()
	_boat_spr = Sprite2D.new()
	_boat_spr.name = "BoatSprite"
	_boat_spr.texture = BOAT_TEX
	_boat_spr.flip_h = flip_boat
	_boat_spr.z_index = 1
	add_child(_boat_spr)
	_lantern_overlay = _DockLanternOverlay.new()
	_lantern_overlay.name = "DockLanternOverlay"
	_lantern_overlay.z_index = 2
	_lantern_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_lantern_overlay.material = NightLightFx.unshaded_material()
	_lantern_overlay.owner_rig = self
	add_child(_lantern_overlay)
	_setup_moor_interactable()
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-64.0, -48.0, 128.0, 96.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	_on_screen = _vis_notifier.is_on_screen()
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
	_sync_env()
	_on_quality_changed(GameStateStore.ref == null or GameStateStore.ref.visual_quality_high)
	_request_redraw()


func _exit_tree() -> void:
	if _lantern_overlay != null and is_instance_valid(_lantern_overlay):
		_lantern_overlay.owner_rig = null
	_lantern_overlay = null
	if _vis_notifier != null and is_instance_valid(_vis_notifier):
		if _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.disconnect(_on_screen_entered)
		if _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.disconnect(_on_screen_exited)
	_vis_notifier = null
	if _moor_interactable != null and is_instance_valid(_moor_interactable):
		if _moor_interactable.interacted.is_connected(_on_moor_interacted):
			_moor_interactable.interacted.disconnect(_on_moor_interacted)
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)


func _request_redraw() -> void:
	queue_redraw()
	if _lantern_overlay != null and is_instance_valid(_lantern_overlay):
		var lantern_str: float = get_night_lantern_strength()
		var active_now: bool = lantern_str > 0.03
		_lantern_overlay.visible = active_now
		if active_now:
			_was_lantern_active = true
			_lantern_redraw_count += 1
			_lantern_overlay.queue_redraw()
		elif _was_lantern_active:
			_was_lantern_active = false
			_lantern_overlay.queue_redraw()


func _on_screen_entered() -> void:
	_on_screen = true
	set_process(_high_quality)
	_request_redraw()


func _on_screen_exited() -> void:
	_on_screen = false
	set_process(false)


func _on_time_changed(h: float) -> void:
	_hour = h
	_request_redraw()


func _on_weather_changed(_mode: StringName) -> void:
	_sync_env()
	_request_redraw()


func _sync_env() -> void:
	if GameStateStore.ref != null:
		_hour = GameStateStore.ref.world_hour
	if WeatherOverlay.ref != null:
		_rain_intensity = WeatherOverlay.ref.rain_intensity
	else:
		_rain_intensity = 0.0


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	set_process(high and _on_screen)
	if not high and _boat_spr != null:
		_boat_spr.position = Vector2.ZERO
		_request_redraw()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_time = fmod(_time + delta, 3600.0)
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _boat_spr != null:
		var sway_scale: float = 1.35 if _region_id == &"desa_pesisir" else (0.80 if _region_id == &"lake" else 1.0)
		var storm_boost: float = 1.25 if _rain_intensity >= 0.30 else 1.0
		var bob_y: float = roundf(sin(_time * (1.85 * storm_boost) + phase_offset) * (1.15 * sway_scale))
		var drift_x: float = roundf(sin(_time * (0.92 * storm_boost) + phase_offset * 1.4) * (0.65 * sway_scale))
		_boat_spr.position = Vector2(drift_x, bob_y)
	_request_redraw()


func _draw() -> void:
	var boff: Vector2 = _boat_spr.position if _boat_spr != null else Vector2.ZERO
	var h: float = fposmod(_hour, 24.0)
	var dusk_river: bool = _region_id == &"river" and h >= 16.5 and h < 18.8

	# 1. Bayangan gelap lembut di bawah lunas perahu
	var shadow_col: Color = Color(0.06, 0.22, 0.36, 0.36) if _region_id == &"desa_pesisir" else Color(0.08, 0.24, 0.34, 0.34)
	draw_rect(Rect2(boff.x - 21.0, boff.y + 8.0, 42.0, 3.0), shadow_col)
	draw_rect(Rect2(boff.x - 16.0, boff.y + 11.0, 32.0, 2.0), Color(shadow_col.r, shadow_col.g, shadow_col.b, 0.20))

	# 2. Riak air 1-px berdenyut pelan mengitari lunas perahu (nuansa air per wilayah)
	if _high_quality:
		var ripple_col: Color = Color(0.92, 0.98, 1.0, 1.0) if _region_id == &"desa_pesisir" else (
			Color(0.98, 0.88, 0.68, 1.0) if dusk_river else Color(0.88, 0.97, 0.99, 1.0)
		)
		var ripple_speed: float = 0.52 if _region_id == &"desa_pesisir" else (0.34 if _region_id == &"lake" else 0.42)
		for ring_i: int in 2:
			var p: float = fmod(_time * ripple_speed + phase_offset * 0.3 + float(ring_i) * 0.5, 1.0)
			var a: float = sin(p * PI) * (0.52 if _region_id == &"desa_pesisir" else 0.46)
			if a > 0.03:
				var rx: float = 25.0 + p * 8.0
				var ry: float = 8.5 + p * 4.0
				_draw_pixel_ellipse(boff + Vector2(0.0, 5.0), rx, ry, Color(ripple_col.r, ripple_col.g, ripple_col.b, a))
		# Riak tetes hujan kecil di sekitar perahu saat hujan turun
		if _rain_intensity >= 0.25:
			for ri: int in 3:
				var rp: float = fmod(_time * 1.4 + float(ri) * 0.37 + phase_offset, 1.0)
				var ra: float = (1.0 - rp) * 0.40
				var rpx: float = roundf(boff.x + float(ri - 1) * 18.0 + sin(float(ri) * 2.3) * 5.0)
				var rpy: float = roundf(boff.y + 12.0 + float(ri % 2) * 5.0)
				var rrad: float = 2.0 + rp * 4.0
				draw_rect(Rect2(rpx - rrad, rpy, rrad * 2.0, 1.0), Color(0.86, 0.96, 1.0, ra))

	# 2.5 Dermaga kayu pendek (Danau Cermin) menjulur dari tepi pasir menuju patok tambat
	if with_pier:
		_draw_wooden_pier(Vector2(roundf(post_offset.x), roundf(post_offset.y)))

	# 3. Patok tambat kayu mungil di tepi pantai/dermaga
	var px: float = roundf(post_offset.x)
	var py: float = roundf(post_offset.y)
	# Bayangan patok
	draw_rect(Rect2(px - 3.0, py + 1.0, 8.0, 3.0), Color(0.10, 0.14, 0.12, 0.35))
	# Tiang kayu (outline cokelat tua + isian kayu + lilitan tali + tutup atas)
	draw_rect(Rect2(px - 3.0, py - 9.0, 6.0, 11.0), Color(0.22, 0.13, 0.08, 1.0))
	draw_rect(Rect2(px - 2.0, py - 8.0, 4.0, 9.0), Color(0.58, 0.37, 0.21, 1.0))
	draw_rect(Rect2(px - 2.0, py - 8.0, 2.0, 8.0), Color(0.73, 0.49, 0.29, 1.0))
	draw_rect(Rect2(px - 2.0, py - 8.0, 4.0, 2.0), Color(0.84, 0.64, 0.42, 1.0))
	# Lilitan tali rami di leher patok
	draw_rect(Rect2(px - 3.0, py - 5.0, 6.0, 2.0), Color(0.80, 0.72, 0.54, 1.0))
	draw_rect(Rect2(px - 3.0, py - 4.0, 6.0, 1.0), Color(0.54, 0.46, 0.32, 1.0))

	# 4. Tali tambat melengkung (catenary) dari haluan perahu ke patok tambat
	var bow_anchor: Vector2 = boff + Vector2(-21.0 if flip_boat else 21.0, -1.0)
	var post_anchor: Vector2 = Vector2(px, py - 5.0)
	var rope_steps: int = maxi(8, int(roundf(bow_anchor.distance_to(post_anchor) * 0.9)))
	var prev_pt: Vector2i = Vector2i(9999, 9999)
	for i: int in range(rope_steps + 1):
		var t: float = float(i) / float(rope_steps)
		var sag: float = sin(t * PI) * 4.0
		var pt_f: Vector2 = bow_anchor.lerp(post_anchor, t) + Vector2(0.0, sag)
		var pt: Vector2i = Vector2i(int(roundf(pt_f.x)), int(roundf(pt_f.y)))
		if pt != prev_pt:
			draw_rect(Rect2(float(pt.x), float(pt.y) + 1.0, 1.0, 1.0), Color(0.32, 0.24, 0.15, 0.75))
			draw_rect(Rect2(float(pt.x), float(pt.y), 1.0, 1.0), Color(0.84, 0.76, 0.58, 0.96))
			prev_pt = pt


func _draw_night_lantern_overlay(canvas: CanvasItem) -> void:
	var lantern_str: float = get_night_lantern_strength()
	if lantern_str <= 0.03:
		return
	var boff: Vector2 = _boat_spr.position if _boat_spr != null else Vector2.ZERO
	var px: float = roundf(post_offset.x)
	var py: float = roundf(post_offset.y)
	var tw: float = (0.86 + 0.14 * sin(_time * 3.8 + phase_offset)) * lantern_str
	match _region_id:
		&"lake":
			canvas.draw_rect(Rect2(px - 4.0, py - 15.0, 9.0, 8.0), Color(1.0, 0.84, 0.44, 0.16 * tw))
			canvas.draw_rect(Rect2(px - 2.0, py - 13.0, 4.0, 4.0), Color(0.22, 0.14, 0.08, 1.0))
			canvas.draw_rect(Rect2(px - 1.0, py - 12.0, 2.0, 2.0), Color(1.0, 0.94, 0.70, 0.95 * tw))
			canvas.draw_rect(Rect2(boff.x - 4.0, boff.y + 12.0, 8.0, 1.0), Color(1.0, 0.88, 0.54, 0.26 * tw))
		&"desa_pesisir":
			var lx: float = roundf(boff.x + (-18.0 if flip_boat else 18.0))
			var ly: float = roundf(boff.y - 6.0)
			canvas.draw_rect(Rect2(lx - 4.0, ly - 4.0, 9.0, 9.0), Color(1.0, 0.74, 0.30, 0.18 * tw))
			canvas.draw_rect(Rect2(lx - 2.0, ly - 2.0, 4.0, 4.0), Color(0.22, 0.14, 0.08, 1.0))
			canvas.draw_rect(Rect2(lx - 1.0, ly - 1.0, 2.0, 2.0), Color(1.0, 0.90, 0.56, 0.96 * tw))
			canvas.draw_rect(Rect2(lx - 3.0, boff.y + 11.0, 6.0, 1.0), Color(1.0, 0.78, 0.36, 0.30 * tw))
		&"river":
			var rlx: float = roundf(boff.x + (-16.0 if flip_boat else 16.0))
			var rly: float = roundf(boff.y - 5.0)
			canvas.draw_rect(Rect2(rlx - 4.0, rly - 4.0, 8.0, 8.0), Color(1.0, 0.78, 0.34, 0.17 * tw))
			canvas.draw_rect(Rect2(rlx - 2.0, rly - 2.0, 4.0, 4.0), Color(0.22, 0.14, 0.08, 1.0))
			canvas.draw_rect(Rect2(rlx - 1.0, rly - 1.0, 2.0, 2.0), Color(1.0, 0.92, 0.62, 0.95 * tw))
			canvas.draw_rect(Rect2(rlx - 4.0, boff.y + 11.0, 7.0, 1.0), Color(1.0, 0.82, 0.42, 0.28 * tw))
		&"swamp":
			var slx: float = roundf(boff.x + (-16.0 if flip_boat else 16.0))
			var sly: float = roundf(boff.y - 5.0)
			canvas.draw_rect(Rect2(slx - 4.0, sly - 4.0, 9.0, 9.0), Color(0.96, 0.82, 0.36, 0.19 * tw))
			canvas.draw_rect(Rect2(slx - 2.0, sly - 2.0, 4.0, 4.0), Color(0.20, 0.14, 0.08, 1.0))
			canvas.draw_rect(Rect2(slx - 1.0, sly - 1.0, 2.0, 2.0), Color(1.0, 0.93, 0.60, 0.95 * tw))
			canvas.draw_rect(Rect2(slx - 3.0, boff.y + 11.0, 6.0, 1.0), Color(0.94, 0.82, 0.40, 0.26 * tw))
		_:
			var flx: float = roundf(boff.x + (-16.0 if flip_boat else 16.0))
			var fly: float = roundf(boff.y - 5.0)
			canvas.draw_rect(Rect2(flx - 4.0, fly - 4.0, 8.0, 8.0), Color(1.0, 0.80, 0.36, 0.16 * tw))
			canvas.draw_rect(Rect2(flx - 2.0, fly - 2.0, 4.0, 4.0), Color(0.22, 0.14, 0.08, 1.0))
			canvas.draw_rect(Rect2(flx - 1.0, fly - 1.0, 2.0, 2.0), Color(1.0, 0.92, 0.62, 0.94 * tw))
			canvas.draw_rect(Rect2(flx - 3.0, boff.y + 11.0, 6.0, 1.0), Color(1.0, 0.82, 0.42, 0.25 * tw))


func _draw_wooden_pier(post_p: Vector2) -> void:
	# Dermaga kayu pendek 28x24 px berpalet sama persis dengan jembatan kayu horizontal (river_2.png)
	var x0: float = post_p.x - 10.0
	var y0: float = post_p.y - 12.0
	var pw: float = 24.0
	var ph: float = 24.0
	# Bayangan air di sisi utara/kiri dermaga
	draw_rect(Rect2(x0 - 2.0, y0 - 2.0, pw + 4.0, 4.0), Color(0.08, 0.24, 0.34, 0.28))
	draw_rect(Rect2(x0 + 1.0, y0 + ph, pw - 2.0, 3.0), Color(0.10, 0.14, 0.10, 0.28))
	# Bingkai luar & rel kayu kiri-kanan
	draw_rect(Rect2(x0, y0, pw, ph), Color(0.22, 0.13, 0.08, 1.0))
	draw_rect(Rect2(x0 + 1.0, y0 + 1.0, 2.0, ph - 2.0), Color(0.56, 0.36, 0.20, 1.0))
	draw_rect(Rect2(x0 + pw - 3.0, y0 + 1.0, 2.0, ph - 2.0), Color(0.56, 0.36, 0.20, 1.0))
	# 5 papan kayu melintang dengan highlight & celah antar-papan
	for pi: int in 5:
		var py: float = y0 + 2.0 + float(pi) * 4.0
		var hi_col: Color = Color(0.84, 0.65, 0.44, 1.0) if (pi % 2) == 0 else Color(0.79, 0.59, 0.38, 1.0)
		var md_col: Color = Color(0.68, 0.47, 0.28, 1.0)
		draw_rect(Rect2(x0 + 4.0, py, pw - 8.0, 1.0), hi_col)
		draw_rect(Rect2(x0 + 4.0, py + 1.0, pw - 8.0, 2.0), md_col)
	# Tiang pancang sudut depan di air
	for cx: float in [x0 - 1.0, x0 + pw - 3.0]:
		draw_rect(Rect2(cx, y0 - 3.0, 4.0, 6.0), Color(0.22, 0.13, 0.08, 1.0))
		draw_rect(Rect2(cx + 1.0, y0 - 2.0, 2.0, 4.0), Color(0.76, 0.54, 0.32, 1.0))
		draw_rect(Rect2(cx + 1.0, y0 - 2.0, 2.0, 1.0), Color(0.90, 0.72, 0.48, 1.0))


func _draw_pixel_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var steps: int = maxi(24, int(roundf((rx + ry) * 2.4)))
	var prev: Vector2i = Vector2i(9999, 9999)
	for i: int in range(steps):
		var ang: float = TAU * float(i) / float(steps)
		# Hanya gambar setengah bawah & samping lunas agar tampak realistis mengelilingi perahu
		if sin(ang) < -0.25:
			continue
		var pt: Vector2i = Vector2i(int(roundf(center.x + cos(ang) * rx)), int(roundf(center.y + sin(ang) * ry)))
		if pt != prev:
			draw_rect(Rect2(float(pt.x), float(pt.y), 1.0, 1.0), col)
			prev = pt

class_name InteriorStoryRig
extends Node2D
## Environmental storytelling & properti ritual piksel untuk 5 interior utama:
## - inn & kinn: tulisan kapur papan menu, uap mangkuk sup & panci dapur, buku tamu, serta lilin kenangan Mila (Bab 1C-1D)
## - temple & cathedral_hall: 2 rak tembaga Lilin Doa (menyala unshaded sepanjang hari),
##   podium Prasasti Kronik Cahaya, & partikel cahaya suci
## - elderhome: 4 pin status wilayah dinamis pada gulungan Peta Benua di meja tengah Tetua Bram & cangkir teh ber-uap

const REDRAW_STEP: float = 1.0 / 15.0

var _room_id: StringName = &"inn"
var _high_quality: bool = true
var _candles_lit: bool = false
var _t: float = 0.0
var _redraw_accum: float = 0.0
var _bursts: Array[Dictionary] = []
var _interactables: Array[InteriorStoryInteractable] = []

var _wall_layer: _InteriorWallDecorLayer = null
var _prop_layer: _InteriorPropDecorLayer = null
var _glow_layer: _InteriorUnshadedGlowLayer = null


class _InteriorWallDecorLayer extends Node2D:
	var owner_rig: InteriorStoryRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_wall_decor(self)


class _InteriorPropDecorLayer extends Node2D:
	var owner_rig: InteriorStoryRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_prop_decor(self)


class _InteriorUnshadedGlowLayer extends Node2D:
	var owner_rig: InteriorStoryRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_unshaded_fx(self)


func configure(room_name: String, high_quality: bool) -> void:
	_room_id = StringName(room_name)
	_high_quality = high_quality


func _ready() -> void:
	name = "InteriorStoryRig"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_as_relative = false

	_wall_layer = _InteriorWallDecorLayer.new()
	_wall_layer.name = "StoryWallDecor"
	_wall_layer.z_index = -1
	_wall_layer.z_as_relative = false
	_wall_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_wall_layer.owner_rig = self
	add_child(_wall_layer)

	_prop_layer = _InteriorPropDecorLayer.new()
	_prop_layer.name = "StoryPropDecor"
	_prop_layer.z_index = 2
	_prop_layer.z_as_relative = false
	_prop_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prop_layer.owner_rig = self
	add_child(_prop_layer)

	_glow_layer = _InteriorUnshadedGlowLayer.new()
	_glow_layer.name = "StoryGlowFx"
	_glow_layer.z_index = 5
	_glow_layer.z_as_relative = false
	_glow_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_glow_layer.material = NightLightFx.unshaded_material()
	_glow_layer.owner_rig = self
	add_child(_glow_layer)

	_spawn_interactables()
	sync_story_state()

	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"day_changed") and not EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.connect(_on_day_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_sync_process_state()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.has_signal(&"day_changed") and EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.disconnect(_on_day_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	if _prop_layer != null:
		_prop_layer.queue_redraw()
	if _glow_layer != null:
		_glow_layer.queue_redraw()
	_sync_process_state()


func _sync_process_state() -> void:
	var active: bool = DisplayServer.get_name() != "headless" and (_high_quality or not _bursts.is_empty())
	set_process(active)


func _on_day_changed(_d: int, _dow: int) -> void:
	sync_story_state()


func sync_story_state() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_candles_lit = InteriorStoryDatabase.are_sanctuary_candles_lit(_room_id, gs)
	for inter: InteriorStoryInteractable in _interactables:
		if is_instance_valid(inter):
			inter.refresh_prompt()
	if _wall_layer != null:
		_wall_layer.queue_redraw()
	if _prop_layer != null:
		_prop_layer.queue_redraw()
	if _glow_layer != null:
		_glow_layer.queue_redraw()


func spawn_story_burst(pos: Vector2, col: Color) -> void:
	_bursts.append({"pos": pos, "color": col, "t": 0.0, "dur": 1.0})
	_sync_process_state()
	if _glow_layer != null:
		_glow_layer.queue_redraw()


func get_interactable_count() -> int:
	return _interactables.size()


func are_candles_lit() -> bool:
	return _candles_lit


func _interact_specs_for_room() -> Array[Dictionary]:
	match _room_id:
		&"inn":
			return [
				{"name": "InnDailySoup", "kind": &"soup", "pos": Vector2(196.0, 120.0), "radius": 24.0},
				{"name": "InnGuestbook", "kind": &"guestbook", "pos": Vector2(288.0, 120.0), "radius": 24.0},
			]
		&"kinn":
			return [
				{"name": "KInnDailySoup", "kind": &"soup", "pos": Vector2(154.0, 128.0), "radius": 24.0},
				{"name": "KInnGuestbook", "kind": &"guestbook", "pos": Vector2(202.0, 126.0), "radius": 24.0},
			]
		&"temple":
			return [
				{"name": "TempleCandleRackW", "kind": &"candle", "pos": Vector2(116.0, 174.0), "radius": 24.0},
				{"name": "TempleCandleRackE", "kind": &"candle", "pos": Vector2(204.0, 174.0), "radius": 24.0},
				{"name": "TempleChroniclePodium", "kind": &"chronicle", "pos": Vector2(116.0, 146.0), "radius": 22.0},
			]
		&"cathedral_hall":
			return [
				{"name": "CathedralCandleRackW", "kind": &"candle", "pos": Vector2(116.0, 128.0), "radius": 24.0},
				{"name": "CathedralCandleRackE", "kind": &"candle", "pos": Vector2(204.0, 128.0), "radius": 24.0},
				{"name": "CathedralChroniclePodium", "kind": &"chronicle", "pos": Vector2(204.0, 198.0), "radius": 22.0},
			]
		&"elderhome":
			return [
				{"name": "ElderExpeditionMap", "kind": &"elder_map", "pos": Vector2(164.0, 146.0), "radius": 26.0},
			]
	return []


func _spawn_interactables() -> void:
	_interactables.clear()
	for spec: Dictionary in _interact_specs_for_room():
		var nm: String = str(spec["name"])
		var ex: InteriorStoryInteractable = get_node_or_null(nm) as InteriorStoryInteractable
		if ex != null:
			_interactables.append(ex)
			continue
		var inter: InteriorStoryInteractable = InteriorStoryInteractable.new()
		inter.name = nm
		inter.position = spec["pos"] as Vector2
		inter.configure(spec["kind"] as StringName, _room_id, self)
		var cs: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = float(spec["radius"])
		cs.shape = sh
		inter.add_child(cs)
		add_child(inter)
		_interactables.append(inter)


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_t = fmod(_t + delta, 3600.0)
	if not _bursts.is_empty():
		var kept: Array[Dictionary] = []
		for b: Dictionary in _bursts:
			var nt: float = float(b["t"]) + delta
			if nt < float(b["dur"]):
				b["t"] = nt
				kept.append(b)
		_bursts = kept
		if _bursts.is_empty() and not _high_quality:
			_sync_process_state()
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _prop_layer != null:
		_prop_layer.queue_redraw()
	if _glow_layer != null:
		_glow_layer.queue_redraw()


func _is_mila_remembrance_stage() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	return gs != null and gs.story_stage >= 8 and gs.story_stage <= 11


func _draw_wall_decor(canvas: CanvasItem) -> void:
	match _room_id:
		&"kinn":
			# Tulisan kapur menu harian langsung di dalam papan kapur dinding utara kinn_bg.png
			_draw_chalk_lines(canvas, 142.0, 33.0, 34.0)
		&"inn":
			# tavern_imagen_bg.png sudah memuat papan pengumuman, rak botol, kuali, & buku tamu secara presisi
			pass
		&"temple", &"cathedral_hall":
			# temple_bg.png & cathedral_hall_bg.png sudah memuat panji Ordo Cahaya di dinding utara
			pass


func _draw_chalk_lines(canvas: CanvasItem, x: float, y: float, w: float) -> void:
	var chalk: Color = Color(0.94, 0.90, 0.78, 0.85)
	var gold: Color = Color(0.96, 0.80, 0.36, 0.92)
	canvas.draw_rect(Rect2(x, y, w - 6.0, 1.0), gold)
	canvas.draw_rect(Rect2(x, y + 3.0, w - 10.0, 1.0), chalk)
	canvas.draw_rect(Rect2(x, y + 6.0, w - 4.0, 1.0), chalk)
	canvas.draw_rect(Rect2(x, y + 9.0, w - 12.0, 1.0), chalk)


func _draw_prop_decor(canvas: CanvasItem) -> void:
	match _room_id:
		&"kinn":
			# Uap halus di atas kuali sup di konter kinn_bg.png (146, 100)
			for si: int in 2:
				var phk: float = fposmod(_t * 0.7 + float(si) * 0.5, 1.0)
				var sxk: float = roundf(145.0 + float(si) * 2.0 + sin(_t * 2.4 + float(si) * 1.9) * 1.0)
				var syk: float = roundf(99.0 - phk * 6.0)
				canvas.draw_rect(Rect2(sxk, syk, 1.0, 1.0), Color(0.98, 0.96, 0.90, (1.0 - phk) * 0.65))
		&"inn":
			# Uap halus di atas panci sup dapur (61, 56) & panci sup konter (196, 86)
			var ph1: float = fposmod(_t * 0.7, 1.0)
			canvas.draw_rect(
				Rect2(roundf(61.0 + sin(_t * 2.4) * 1.0), roundf(56.0 - ph1 * 6.0), 1.0, 1.0),
				Color(0.98, 0.96, 0.90, (1.0 - ph1) * 0.60)
			)
			var ph2: float = fposmod(_t * 0.7 + 0.45, 1.0)
			canvas.draw_rect(
				Rect2(roundf(196.0 + cos(_t * 2.2) * 0.8), roundf(86.0 - ph2 * 5.0), 1.0, 1.0),
				Color(0.98, 0.96, 0.90, (1.0 - ph2) * 0.58)
			)
			if _is_mila_remembrance_stage():
				_draw_mila_counter_candle(canvas, 270.0, 91.0)
		&"temple":
			_draw_candle_rack(canvas, 116.0, 174.0)
			_draw_candle_rack(canvas, 204.0, 174.0)
			_draw_chronicle_podium(canvas, 116.0, 146.0)
		&"cathedral_hall":
			_draw_candle_rack(canvas, 116.0, 128.0)
			_draw_candle_rack(canvas, 204.0, 128.0)
			_draw_chronicle_podium(canvas, 204.0, 198.0)
		&"elderhome":
			# 4 pin wilayah dinamis pada gulungan Peta Benua meja tengah elderhome_bg.png & cangkir teh hangat
			_draw_elder_map_on_table(canvas, 165.0, 128.0)


func _draw_mila_counter_candle(canvas: CanvasItem, x: float, y: float) -> void:
	# Lilin kenangan kecil + aksen pita merah terlipat di pojok konter Bu Rina (Bab 1C-1D)
	canvas.draw_rect(Rect2(x - 2.0, y + 1.0, 5.0, 2.0), Color(0.54, 0.40, 0.22, 1.0))
	canvas.draw_rect(Rect2(x - 1.0, y - 3.0, 2.0, 4.0), Color(0.96, 0.93, 0.84, 1.0))
	canvas.draw_rect(Rect2(x - 1.0, y - 4.0, 1.0, 1.0), Color(0.22, 0.14, 0.10, 1.0))
	# Lipatan kecil pita merah di samping alas lilin
	canvas.draw_rect(Rect2(x + 2.0, y + 1.0, 3.0, 1.0), Color(0.84, 0.22, 0.22, 1.0))
	canvas.draw_rect(Rect2(x + 3.0, y + 2.0, 2.0, 1.0), Color(0.66, 0.16, 0.16, 1.0))


func _draw_candle_rack(canvas: CanvasItem, x: float, y: float) -> void:
	# Rak tembaga Lilin Doa 16x13 px dengan 4 batang lilin putih
	canvas.draw_rect(Rect2(x - 9.0, y + 3.0, 19.0, 2.0), Color(0.06, 0.06, 0.10, 0.34))
	var iron: Color = Color(0.24, 0.20, 0.26, 1.0)
	var bronze: Color = Color(0.68, 0.52, 0.24, 1.0)
	var brass: Color = Color(0.88, 0.74, 0.36, 1.0)
	# Kaki & tatakan tembaga
	canvas.draw_rect(Rect2(x - 7.0, y - 2.0, 2.0, 6.0), iron)
	canvas.draw_rect(Rect2(x + 5.0, y - 2.0, 2.0, 6.0), iron)
	canvas.draw_rect(Rect2(x - 8.0, y - 6.0, 16.0, 5.0), iron)
	canvas.draw_rect(Rect2(x - 7.0, y - 5.0, 14.0, 3.0), bronze)
	canvas.draw_rect(Rect2(x - 7.0, y - 5.0, 14.0, 1.0), brass)
	# 4 batang lilin gading berdiri rapi
	var wax: Color = Color(0.96, 0.93, 0.84, 1.0)
	var wick: Color = Color(0.20, 0.14, 0.10, 1.0)
	for ci: int in 4:
		var cx: float = x - 6.0 + float(ci) * 4.0
		var ch: float = 5.0 if (ci % 2 == 0) else 4.0
		canvas.draw_rect(Rect2(cx, y - 5.0 - ch, 2.0, ch), wax)
		canvas.draw_rect(Rect2(cx, y - 6.0 - ch, 1.0, 1.0), wick)


func _draw_chronicle_podium(canvas: CanvasItem, x: float, y: float) -> void:
	# Podium kayu-batu kecil + buku Kronik Cahaya terbuka di atasnya
	canvas.draw_rect(Rect2(x - 6.0, y + 3.0, 13.0, 2.0), Color(0.06, 0.06, 0.10, 0.32))
	canvas.draw_rect(Rect2(x - 5.0, y - 9.0, 11.0, 13.0), Color(0.20, 0.14, 0.12, 1.0))
	canvas.draw_rect(Rect2(x - 4.0, y - 8.0, 9.0, 11.0), Color(0.44, 0.30, 0.20, 1.0))
	canvas.draw_rect(Rect2(x - 5.0, y - 10.0, 11.0, 4.0), Color(0.58, 0.42, 0.24, 1.0))
	# Buku kronik bersampul biru-emas
	canvas.draw_rect(Rect2(x - 4.0, y - 12.0, 9.0, 4.0), Color(0.18, 0.36, 0.70, 1.0))
	canvas.draw_rect(Rect2(x - 3.0, y - 12.0, 3.0, 3.0), Color(0.98, 0.95, 0.84, 1.0))
	canvas.draw_rect(Rect2(x + 1.0, y - 12.0, 3.0, 3.0), Color(0.98, 0.95, 0.84, 1.0))
	canvas.draw_rect(Rect2(x, y - 12.0, 1.0, 4.0), Color(0.92, 0.78, 0.32, 1.0))


func _draw_elder_map_on_table(canvas: CanvasItem, x: float, y: float) -> void:
	# 4 pin status wilayah dinamis langsung di atas gulungan peta pada meja tengah elderhome_bg.png
	var gs: GameStateStore = GameStateStore.ref
	var forest_safe: bool = gs != null and (bool(gs.flags.get("boss_slaver_captain", false)) or bool(gs.flags.get("boss_goblin_king", false)) or bool(gs.flags.get("boss_gking", false)))
	var cave_safe: bool = gs != null and bool(gs.flags.get("boss_golemk", false))
	var swamp_safe: bool = gs != null and bool(gs.flags.get("boss_witch", false))
	var snow_safe: bool = gs != null and bool(gs.flags.get("boss_kryos", false))
	var safe_col: Color = Color(0.36, 0.84, 0.46, 1.0)
	var alert_col: Color = Color(0.92, 0.34, 0.28, 1.0)
	var pins: Array[Dictionary] = [
		{"off": Vector2(-4.0, 1.0), "col": safe_col if forest_safe else alert_col},
		{"off": Vector2(-1.0, -1.0), "col": safe_col if cave_safe else Color(0.96, 0.78, 0.26, 1.0)},
		{"off": Vector2(2.0, 2.0), "col": safe_col if swamp_safe else Color(0.72, 0.46, 0.92, 1.0)},
		{"off": Vector2(4.0, -2.0), "col": safe_col if snow_safe else Color(0.56, 0.84, 0.98, 1.0)},
	]
	for pi: int in pins.size():
		var po: Vector2 = pins[pi]["off"] as Vector2
		var pcol: Color = pins[pi]["col"] as Color
		canvas.draw_rect(Rect2(x + po.x, y + po.y, 1.0, 1.0), pcol)
	# Cangkir teh hangat ber-uap di tepi kiri meja kerja Tetua Bram
	var tx: float = x - 30.0
	var ty: float = y - 2.0
	canvas.draw_rect(Rect2(tx, ty, 3.0, 3.0), Color(0.58, 0.34, 0.18, 1.0))
	var ph: float = fposmod(_t * 0.7, 1.0)
	canvas.draw_rect(Rect2(roundf(tx + 1.0), roundf(ty - 1.0 - ph * 4.0), 1.0, 1.0), Color(0.98, 0.96, 0.90, (1.0 - ph) * 0.65))


func _draw_unshaded_fx(canvas: CanvasItem) -> void:
	# 1) Api Lilin Doa unshaded menyala berdenyut hangat di temple & cathedral_hall
	if _candles_lit and (_room_id == &"temple" or _room_id == &"cathedral_hall"):
		var racks: Array[Vector2] = [Vector2(116.0, 128.0), Vector2(204.0, 128.0)]
		if _room_id == &"temple":
			racks = [Vector2(116.0, 174.0), Vector2(204.0, 174.0)]
		for ri: int in racks.size():
			var rp: Vector2 = racks[ri]
			# Halo hangat menyelimuti rak lilin
			var glow_fl: float = 0.84 + 0.16 * sin(_t * 5.2 + float(ri) * 1.9)
			canvas.draw_rect(Rect2(rp.x - 10.0, rp.y - 16.0, 21.0, 13.0), Color(1.0, 0.78, 0.32, 0.16 * glow_fl))
			for ci: int in 4:
				var cx: float = rp.x - 6.0 + float(ci) * 4.0
				var ch: float = 5.0 if (ci % 2 == 0) else 4.0
				var fy: float = rp.y - 7.0 - ch
				var fl: float = 0.80 + 0.20 * sin(_t * 10.5 + float(ri * 4 + ci) * 1.4)
				canvas.draw_rect(Rect2(cx - 1.0, fy - 2.0, 4.0, 4.0), Color(1.0, 0.72, 0.24, 0.26 * fl))
				canvas.draw_rect(Rect2(cx, fy - 1.0, 2.0, 2.0), Color(1.0, 0.68, 0.18, 0.95 * fl))
				canvas.draw_rect(Rect2(cx, fy, 1.0, 1.0), Color(1.0, 0.98, 0.86, 1.0))

	# 1b) Api lembut lilin kenangan Mila di konter Kedai Daun Emas (story_stage 8..11)
	if _room_id == &"inn" and _is_mila_remembrance_stage():
		var mfl: float = 0.82 + 0.18 * sin(_t * 7.8)
		var mx: float = 269.0
		var my: float = 86.0
		canvas.draw_rect(Rect2(mx - 2.0, my - 2.0, 5.0, 5.0), Color(1.0, 0.74, 0.28, 0.24 * mfl))
		canvas.draw_rect(Rect2(mx, my - 1.0, 2.0, 2.0), Color(1.0, 0.70, 0.22, 0.92 * mfl))
		canvas.draw_rect(Rect2(mx, my, 1.0, 1.0), Color(1.0, 0.98, 0.86, 1.0))

	# 2) Partikel debu emas / cahaya suci lembut (hanya pada mode kualitas penuh)
	if _high_quality:
		if _room_id == &"temple" or _room_id == &"cathedral_hall":
			for si: int in 8:
				var cyc: float = fposmod(_t * 0.12 + float(si) * 0.13, 1.0)
				var sx: float = roundf(108.0 + float((si * 17) % 104) + sin(_t * 1.1 + float(si)) * 3.0)
				var sy: float = roundf(196.0 - cyc * 116.0)
				var sa: float = sin(cyc * PI) * 0.52
				var col: Color = Color(0.68, 0.94, 1.0, sa) if (si % 2 == 0) else Color(1.0, 0.92, 0.60, sa)
				canvas.draw_rect(Rect2(sx, sy, 1.0, 1.0), col)
		elif _room_id == &"kinn":
			for di: int in 6:
				var cyc2: float = fposmod(_t * 0.14 + float(di) * 0.17, 1.0)
				var dx: float = roundf(86.0 + float((di * 29) % 148) + sin(_t + float(di)) * 2.0)
				var dy: float = roundf(36.0 + cyc2 * 88.0)
				canvas.draw_rect(Rect2(dx, dy, 1.0, 1.0), Color(1.0, 0.94, 0.72, sin(cyc2 * PI) * 0.45))
		elif _room_id == &"elderhome":
			for ei: int in 4:
				var gl: float = 0.35 + 0.65 * maxf(0.0, sin(_t * 2.4 + float(ei) * 1.6))
				var ex: float = roundf(161.0 + float(ei) * 2.7)
				var ey: float = roundf(127.0 + float(ei % 2) * 2.0)
				canvas.draw_rect(Rect2(ex, ey, 1.0, 1.0), Color(1.0, 0.96, 0.72, 0.48 * gl))

	# 3) Burst interaksi
	for b: Dictionary in _bursts:
		var prog: float = clampf(float(b["t"]) / maxf(0.1, float(b["dur"])), 0.0, 1.0)
		var pos: Vector2 = b["pos"] as Vector2
		var col: Color = b["color"] as Color
		var fade: float = 1.0 - prog
		var rad: float = 4.0 + prog * 16.0
		for pi: int in 8:
			var ang: float = float(pi) * (TAU / 8.0) + prog * 0.8
			var px: float = roundf(pos.x + cos(ang) * rad)
			var py: float = roundf(pos.y + sin(ang) * rad * 0.65 - prog * 8.0)
			canvas.draw_rect(Rect2(px, py, 2.0, 2.0), Color(col.r, col.g, col.b, fade * 0.90))

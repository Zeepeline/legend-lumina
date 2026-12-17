class_name MarketStallRig
extends Node2D
## Properti lapak sadar-jam & sadar-hari (pixel art 100%):
## - Jam tutup malam (20:00 - 06:00 untuk lapak siang): kain terpal penutup rapi + sprite lapak meneduh tenang.
## - Hari Pasar (day_of_week == 6, saat buka): panji segitiga warna-warni berkibar di sudut atap lapak sesuai ciri wilayah.
## - Lapak siang menjelang tutup (17:30 - 20:00): lentera dagang hangat menyala di sudut lapak.
## - Lapak malam (is_night_stall = true): buka 17:00 - 06:00 dengan lentera gantung hangat, tutup terpal di siang hari.

const OUTLINE: Color = Color(0.14, 0.10, 0.08, 0.96)
const TARP_MAIN: Color = Color(0.66, 0.61, 0.52, 0.96)
const TARP_SHADE: Color = Color(0.46, 0.41, 0.35, 0.96)
const TARP_HI: Color = Color(0.80, 0.75, 0.66, 0.96)
const ROPE_COL: Color = Color(0.42, 0.28, 0.16, 0.96)
const PENNANT_GOLD: Color = Color(0.96, 0.78, 0.24, 0.98)
const PENNANT_RED: Color = Color(0.82, 0.24, 0.20, 0.98)
const PENNANT_CREAM: Color = Color(0.96, 0.91, 0.78, 0.98)
const PENNANT_HERB: Color = Color(0.32, 0.62, 0.36, 0.98)
const PENNANT_BAY: Color = Color(0.26, 0.50, 0.78, 0.98)
const PENNANT_OCHRE: Color = Color(0.76, 0.48, 0.24, 0.98)
const PENNANT_SAPPHIRE: Color = Color(0.18, 0.36, 0.78, 0.98)
const PENNANT_MEADOW: Color = Color(0.46, 0.74, 0.32, 0.98)
const REDRAW_STEP: float = 0.066

var _is_night_stall: bool = false
var _is_layered: bool = false
var _layered_root: LayeredBuilding = null
var _layered_sprites: Array[Sprite2D] = []
var _tarp_overlay: _LayeredTarpOverlay = null
var _stall_sprite: Sprite2D = null
var _stall_size: Vector2 = Vector2(36.0, 32.0)
var _region_id: StringName = &""
var _hour: float = 9.0
var _is_open: bool = true
var _is_market_day: bool = false
var _high_quality: bool = true
var _on_screen: bool = true
var _phase: float = 0.0
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _lantern_glow: Sprite2D = null
var _lantern_overlay: _StallLanternOverlay = null
var _vis_notifier: VisibleOnScreenNotifier2D = null


class _LayeredTarpOverlay extends Node2D:
	var owner_rig: MarketStallRig = null

	func _draw() -> void:
		if owner_rig == null or owner_rig._is_open:
			return
		MarketStallRig._draw_tarp_rect(self, -36.0, -31.0, 72.0, 14.0)
		draw_rect(Rect2(-36.0, -16.0, 72.0, 2.0), Color(0.16, 0.12, 0.10, 0.55))


class _StallLanternOverlay extends Node2D:
	var owner_rig: MarketStallRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_unshaded_lantern(self)


func configure(target_sprite: Sprite2D, is_night_stall: bool = false) -> void:
	_is_layered = false
	_layered_root = null
	_layered_sprites.clear()
	_stall_sprite = target_sprite
	_is_night_stall = is_night_stall
	if target_sprite != null and target_sprite.texture != null:
		_stall_size = target_sprite.texture.get_size() * target_sprite.scale.abs()


func configure_layered(layered_root: LayeredBuilding, is_night_stall: bool = false) -> void:
	_is_layered = true
	_layered_root = layered_root
	_layered_sprites.clear()
	_stall_sprite = null
	_is_night_stall = is_night_stall
	_stall_size = Vector2(102.0, 108.0)
	if layered_root != null:
		for sp_path: NodePath in [^"Body/Sprite2D", ^"FrontRailing/Sprite2D", ^"Roof"]:
			var sp: Sprite2D = layered_root.get_node_or_null(sp_path) as Sprite2D
			if sp != null:
				_layered_sprites.append(sp)


func is_stall_open() -> bool:
	return _is_open


func is_market_banner_active() -> bool:
	return _is_open and _is_market_day and not _is_night_stall


func is_dusk_lantern_active() -> bool:
	if not _is_open or _is_night_stall:
		return false
	var h: float = fposmod(_hour, 24.0)
	return h >= 17.5 and h < 20.0


func is_lantern_lit() -> bool:
	return (_is_night_stall and _is_open) or is_dusk_lantern_active()


func _lantern_anchor() -> Vector2:
	var w: float = clampf(_stall_size.x, 28.0, 96.0)
	var h: float = clampf(_stall_size.y, 26.0, 84.0)
	var lx: float = 34.0 if _is_layered else roundf(w * 0.32)
	var ly: float = -54.0 if _is_layered else roundf(-h * 0.56)
	return Vector2(lx, ly)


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


func _pennant_color_at(idx: int) -> Color:
	var accent: Color = PENNANT_RED
	match _region_id:
		&"desa_rempah":
			accent = PENNANT_HERB
		&"desa_pesisir":
			accent = PENNANT_BAY
		&"desa_ternak":
			accent = PENNANT_OCHRE
		&"desa_pertanian":
			accent = PENNANT_GOLD
		&"ibu_kota":
			accent = PENNANT_SAPPHIRE
		&"meadow":
			accent = PENNANT_MEADOW
		_:
			accent = PENNANT_RED
	var slot: int = idx % 3
	if slot == 0:
		return PENNANT_GOLD
	if slot == 1:
		return accent
	if _region_id == &"ibu_kota":
		return PENNANT_GOLD
	return PENNANT_CREAM


static func is_open_at(hour: float, is_night_stall: bool) -> bool:
	var h: float = fposmod(hour, 24.0)
	if is_night_stall:
		return h >= 17.0 or h < 6.0
	return h >= 6.0 and h < 20.0


func _ready() -> void:
	name = "MarketStallRig"
	z_index = 6 if _is_layered else 4
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_phase = fmod(absf(global_position.x * 0.09 + global_position.y * 0.13), TAU)
	_region_id = _resolve_region_id()
	if _is_layered and _layered_root != null:
		var front_railing: Node = _layered_root.get_node_or_null(^"FrontRailing")
		if front_railing != null:
			var existing_tarp: _LayeredTarpOverlay = front_railing.get_node_or_null(^"LayeredTarpOverlay") as _LayeredTarpOverlay
			if existing_tarp != null:
				existing_tarp.queue_free()
			_tarp_overlay = _LayeredTarpOverlay.new()
			_tarp_overlay.name = "LayeredTarpOverlay"
			_tarp_overlay.z_index = 0
			_tarp_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_tarp_overlay.position = Vector2(0.0, 4.0)
			_tarp_overlay.owner_rig = self
			front_railing.add_child(_tarp_overlay)
	_lantern_glow = Sprite2D.new()
	_lantern_glow.name = "NightStallGlow"
	_lantern_glow.texture = NightLightFx.radial_light_texture()
	_lantern_glow.position = _lantern_anchor() + Vector2(0.0, 1.0)
	_lantern_glow.scale = Vector2(0.45, 0.36)
	_lantern_glow.material = NightLightFx.additive_light_material()
	_lantern_glow.modulate = Color(1.0, 0.82, 0.42, 0.42)
	_lantern_glow.visible = false
	add_child(_lantern_glow)

	_lantern_overlay = _StallLanternOverlay.new()
	_lantern_overlay.name = "StallLanternOverlay"
	_lantern_overlay.z_index = 1
	_lantern_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_lantern_overlay.material = NightLightFx.unshaded_material()
	_lantern_overlay.owner_rig = self
	_lantern_overlay.visible = false
	add_child(_lantern_overlay)
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-64.0, -72.0, 128.0, 96.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	_on_screen = _vis_notifier.is_on_screen()
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"day_changed") and not EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.connect(_on_day_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_refresh_state()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"day_changed") and EventsBus.ref.day_changed.is_connected(_on_day_changed):
			EventsBus.ref.day_changed.disconnect(_on_day_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
	if _vis_notifier != null and is_instance_valid(_vis_notifier):
		if _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.disconnect(_on_screen_entered)
		if _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.disconnect(_on_screen_exited)
	_vis_notifier = null
	if _tarp_overlay != null and is_instance_valid(_tarp_overlay):
		_tarp_overlay.owner_rig = null
	_tarp_overlay = null
	if _lantern_overlay != null and is_instance_valid(_lantern_overlay):
		_lantern_overlay.owner_rig = null
	_lantern_overlay = null
	_layered_root = null
	_layered_sprites.clear()


func _on_screen_entered() -> void:
	_on_screen = true
	_refresh_state()


func _on_screen_exited() -> void:
	_on_screen = false
	_refresh_state()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_refresh_state()


func _on_time_changed(_hour: float) -> void:
	_refresh_state()


func _on_day_changed(_day: int, _dow: int) -> void:
	_refresh_state()


func _refresh_state() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_hour = gs.world_hour if gs != null else 9.0
	_is_open = is_open_at(_hour, _is_night_stall)
	_is_market_day = gs != null and gs.is_market_day()
	if _is_layered:
		var layer_mod: Color = Color.WHITE if _is_open else Color(0.78, 0.80, 0.88, 1.0)
		for sp: Sprite2D in _layered_sprites:
			if sp != null and is_instance_valid(sp):
				if sp.name == &"Roof":
					sp.modulate.r = layer_mod.r
					sp.modulate.g = layer_mod.g
					sp.modulate.b = layer_mod.b
				else:
					sp.modulate = layer_mod
		if _tarp_overlay != null and is_instance_valid(_tarp_overlay):
			_tarp_overlay.queue_redraw()
	elif _stall_sprite != null and is_instance_valid(_stall_sprite):
		_stall_sprite.modulate = Color.WHITE if _is_open else Color(0.76, 0.78, 0.86, 1.0)
	var lantern_lit: bool = is_lantern_lit()
	if _lantern_glow != null and is_instance_valid(_lantern_glow):
		_lantern_glow.position = _lantern_anchor() + Vector2(0.0, 1.0)
		_lantern_glow.visible = lantern_lit and _high_quality and _on_screen
	if _lantern_overlay != null and is_instance_valid(_lantern_overlay):
		_lantern_overlay.visible = lantern_lit
		if lantern_lit:
			_lantern_overlay.queue_redraw()
	var animate: bool = _high_quality and _on_screen and (is_market_banner_active() or lantern_lit)
	set_process(animate)
	queue_redraw()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_time = fmod(_time + minf(delta, 0.05), 3600.0)
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _lantern_glow != null and _lantern_glow.visible:
		_lantern_glow.modulate.a = 0.38 + 0.07 * sin(_time * 4.2 + _phase)
	if _lantern_overlay != null and _lantern_overlay.visible:
		_lantern_overlay.queue_redraw()
	queue_redraw()


static func _draw_tarp_rect(canvas: CanvasItem, tx: float, ty: float, tw: float, th: float) -> void:
	canvas.draw_rect(Rect2(tx - 1.0, ty - 1.0, tw + 2.0, th + 2.0), OUTLINE)
	canvas.draw_rect(Rect2(tx, ty, tw, th), TARP_MAIN)
	canvas.draw_rect(Rect2(tx, ty, tw, 2.0), TARP_HI)
	canvas.draw_rect(Rect2(tx, ty + th - 3.0, tw, 3.0), TARP_SHADE)
	var folds: int = maxi(2, int(tw / 16.0))
	for fi: int in range(1, folds):
		var fx: float = roundf(tx + tw * (float(fi) / float(folds)))
		canvas.draw_rect(Rect2(fx, ty + 2.0, 1.0, th - 4.0), TARP_SHADE)
		canvas.draw_rect(Rect2(fx + 1.0, ty + 2.0, 1.0, th - 5.0), TARP_HI)
	canvas.draw_rect(Rect2(tx, ty + roundf(th * 0.55), tw, 1.0), ROPE_COL)
	canvas.draw_rect(Rect2(tx - 1.0, ty + roundf(th * 0.55) - 1.0, 2.0, 3.0), ROPE_COL)
	canvas.draw_rect(Rect2(tx + tw - 1.0, ty + roundf(th * 0.55) - 1.0, 2.0, 3.0), ROPE_COL)


func _draw() -> void:
	var w: float = clampf(_stall_size.x, 28.0, 96.0)
	var h: float = clampf(_stall_size.y, 26.0, 84.0)
	if not _is_open:
		if _is_layered:
			return
		# Kain terpal penutup membentang menutupi rak & meja dagangan di tengah lapak (pixel-art 1px outline)
		var tw: float = roundf(w * 0.78)
		var th: float = roundf(clampf(h * 0.34, 10.0, 24.0))
		_draw_tarp_rect(self, roundf(-tw * 0.5), roundf(-h * 0.54), tw, th)
		return

	if is_market_banner_active():
		# Rangkaian panji segitiga meriah Hari Pasar di bibir atap lapak
		var span: float = 80.0 if _is_layered else roundf(w * 0.78)
		var sx0: float = -40.0 if _is_layered else roundf(-span * 0.5)
		var sy: float = -63.0 if _is_layered else roundf(-h * 0.62)
		var sway: float = roundf(sin(_time * 3.1 + _phase) * 1.0)
		draw_rect(Rect2(sx0, sy, span, 1.0), ROPE_COL)
		var flags: int = clampi(int(span / 8.0), 3, 10)
		var step: float = span / float(flags)
		for i: int in flags:
			var fx: float = roundf(sx0 + float(i) * step + 1.0)
			var col: Color = _pennant_color_at(i)
			var f_sway: float = sway if (i % 2 == 0) else -sway * 0.5
			draw_rect(Rect2(fx, sy + 1.0, 5.0, 2.0), col)
			draw_rect(Rect2(fx + 1.0 + f_sway * 0.5, sy + 3.0, 3.0, 2.0), col)
			draw_rect(Rect2(fx + 2.0 + f_sway, sy + 5.0, 1.0, 1.0), col)


func _draw_unshaded_lantern(canvas: CanvasItem) -> void:
	if not is_lantern_lit():
		return
	# Lentera dagang hangat menyala di sudut lapak saat malam atau senja menjelang tutup (unshaded)
	var anc: Vector2 = _lantern_anchor()
	var lx: float = anc.x
	var ly: float = anc.y
	var pulse: float = 0.88 + 0.12 * sin(_time * 4.0 + _phase)
	canvas.draw_rect(Rect2(lx - 4.0, ly - 3.0, 8.0, 9.0), Color(1.0, 0.80, 0.36, 0.16 * pulse))
	canvas.draw_rect(Rect2(lx - 2.0, ly - 1.0, 4.0, 5.0), OUTLINE)
	canvas.draw_rect(Rect2(lx - 1.0, ly, 2.0, 3.0), Color(1.0, 0.86, 0.42, 1.0))
	canvas.draw_rect(Rect2(lx - 1.0, ly + 1.0, 1.0, 1.0), Color(1.0, 0.97, 0.82, pulse))

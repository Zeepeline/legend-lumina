class_name MarketStallRig
extends Node2D
## Properti lapak sadar-jam & sadar-hari (pixel art 100%):
## - Jam tutup malam (20:00–06:00 untuk lapak siang): kain terpal penutup rapi + sprite lapak meneduh tenang.
## - Hari Pasar (day_of_week == 6, saat buka): panji segitiga warna emas-merah berkibar di sudut atap lapak.
## - Lapak malam (is_night_stall = true): buka 17:00–06:00 dengan lentera gantung hangat, tutup terpal di siang hari.

const OUTLINE: Color = Color(0.14, 0.10, 0.08, 0.96)
const TARP_MAIN: Color = Color(0.66, 0.61, 0.52, 0.96)
const TARP_SHADE: Color = Color(0.46, 0.41, 0.35, 0.96)
const TARP_HI: Color = Color(0.80, 0.75, 0.66, 0.96)
const ROPE_COL: Color = Color(0.42, 0.28, 0.16, 0.96)
const PENNANT_GOLD: Color = Color(0.96, 0.78, 0.24, 0.98)
const PENNANT_RED: Color = Color(0.82, 0.24, 0.20, 0.98)
const PENNANT_CREAM: Color = Color(0.96, 0.91, 0.78, 0.98)
const REDRAW_STEP: float = 0.066

var _is_night_stall: bool = false
var _stall_sprite: Sprite2D = null
var _stall_size: Vector2 = Vector2(36.0, 32.0)
var _is_open: bool = true
var _is_market_day: bool = false
var _high_quality: bool = true
var _on_screen: bool = true
var _phase: float = 0.0
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _lantern_glow: Sprite2D = null
var _vis_notifier: VisibleOnScreenNotifier2D = null


func configure(target_sprite: Sprite2D, is_night_stall: bool = false) -> void:
	_stall_sprite = target_sprite
	_is_night_stall = is_night_stall
	if target_sprite != null and target_sprite.texture != null:
		_stall_size = target_sprite.texture.get_size() * target_sprite.scale.abs()


func is_stall_open() -> bool:
	return _is_open


func is_market_banner_active() -> bool:
	return _is_open and _is_market_day and not _is_night_stall


static func is_open_at(hour: float, is_night_stall: bool) -> bool:
	var h: float = fposmod(hour, 24.0)
	if is_night_stall:
		return h >= 17.0 or h < 6.0
	return h >= 6.0 and h < 20.0


func _ready() -> void:
	name = "MarketStallRig"
	z_index = 4
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_phase = fmod(absf(global_position.x * 0.09 + global_position.y * 0.13), TAU)
	if _is_night_stall:
		_lantern_glow = Sprite2D.new()
		_lantern_glow.name = "NightStallGlow"
		_lantern_glow.texture = NightLightFx.radial_light_texture()
		_lantern_glow.position = Vector2(0.0, -_stall_size.y * 0.45)
		_lantern_glow.scale = Vector2(0.45, 0.36)
		var mat: CanvasItemMaterial = CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		_lantern_glow.material = mat
		_lantern_glow.modulate = Color(1.0, 0.82, 0.42, 0.42)
		_lantern_glow.visible = false
		add_child(_lantern_glow)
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
	var hour: float = gs.world_hour if gs != null else 9.0
	_is_open = is_open_at(hour, _is_night_stall)
	_is_market_day = gs != null and gs.is_market_day()
	if _stall_sprite != null and is_instance_valid(_stall_sprite):
		_stall_sprite.modulate = Color.WHITE if _is_open else Color(0.76, 0.78, 0.86, 1.0)
	if _lantern_glow != null and is_instance_valid(_lantern_glow):
		_lantern_glow.visible = _is_night_stall and _is_open and _on_screen
	var animate: bool = _high_quality and _on_screen and (is_market_banner_active() or (_is_night_stall and _is_open))
	set_process(animate)
	queue_redraw()


func _process(delta: float) -> void:
	_time += minf(delta, 0.05)
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _lantern_glow != null and _lantern_glow.visible:
		_lantern_glow.modulate.a = 0.38 + 0.07 * sin(_time * 4.2 + _phase)
	queue_redraw()


func _draw() -> void:
	var w: float = clampf(_stall_size.x, 28.0, 96.0)
	var h: float = clampf(_stall_size.y, 26.0, 84.0)
	if not _is_open:
		# Kain terpal penutup membentang menutupi rak & meja dagangan di tengah lapak (pixel-art 1px outline)
		var tw: float = roundf(w * 0.78)
		var th: float = roundf(clampf(h * 0.34, 10.0, 24.0))
		var tx: float = roundf(-tw * 0.5)
		var ty: float = roundf(-h * 0.54)
		draw_rect(Rect2(tx - 1.0, ty - 1.0, tw + 2.0, th + 2.0), OUTLINE)
		draw_rect(Rect2(tx, ty, tw, th), TARP_MAIN)
		draw_rect(Rect2(tx, ty, tw, 2.0), TARP_HI)
		draw_rect(Rect2(tx, ty + th - 3.0, tw, 3.0), TARP_SHADE)
		# Lipatan kain terpal & tali pengikat horizontal
		var folds: int = maxi(2, int(tw / 16.0))
		for fi: int in range(1, folds):
			var fx: float = roundf(tx + tw * (float(fi) / float(folds)))
			draw_rect(Rect2(fx, ty + 2.0, 1.0, th - 4.0), TARP_SHADE)
			draw_rect(Rect2(fx + 1.0, ty + 2.0, 1.0, th - 5.0), TARP_HI)
		draw_rect(Rect2(tx, ty + roundf(th * 0.55), tw, 1.0), ROPE_COL)
		# Simpul tali di kedua sisi
		draw_rect(Rect2(tx - 1.0, ty + roundf(th * 0.55) - 1.0, 2.0, 3.0), ROPE_COL)
		draw_rect(Rect2(tx + tw - 1.0, ty + roundf(th * 0.55) - 1.0, 2.0, 3.0), ROPE_COL)
		return

	if is_market_banner_active():
		# Rangkaian panji segitiga meriah Hari Pasar di bibir atap lapak
		var span: float = roundf(w * 0.78)
		var sx0: float = roundf(-span * 0.5)
		var sy: float = roundf(-h * 0.62)
		var sway: float = roundf(sin(_time * 3.1 + _phase) * 1.0)
		draw_rect(Rect2(sx0, sy, span, 1.0), ROPE_COL)
		var flags: int = clampi(int(span / 8.0), 3, 8)
		var step: float = span / float(flags)
		for i: int in flags:
			var fx: float = roundf(sx0 + float(i) * step + 1.0)
			var col: Color = PENNANT_GOLD if (i % 3 == 0) else (PENNANT_RED if (i % 3 == 1) else PENNANT_CREAM)
			var f_sway: float = sway if (i % 2 == 0) else -sway * 0.5
			draw_rect(Rect2(fx, sy + 1.0, 5.0, 2.0), col)
			draw_rect(Rect2(fx + 1.0 + f_sway * 0.5, sy + 3.0, 3.0, 2.0), col)
			draw_rect(Rect2(fx + 2.0 + f_sway, sy + 5.0, 1.0, 1.0), col)
	elif _is_night_stall and _is_open:
		# Lentera gantung mungil menyala di sudut lapak malam
		var lx: float = roundf(w * 0.32)
		var ly: float = roundf(-h * 0.56)
		draw_rect(Rect2(lx - 2.0, ly - 1.0, 4.0, 5.0), OUTLINE)
		draw_rect(Rect2(lx - 1.0, ly, 2.0, 3.0), Color(1.0, 0.88, 0.44, 1.0))

@tool
class_name HudGradientBar
extends Control
## Bilah kemajuan bergaya Ivory_HUD: bingkai batu gading pahat berujung runcing chevron (>)
## di sisi kanan, outline gelap tajam (#1d1519), relung plum gelap (#3a2d34),
## isi berwarna tegas berkoordinat piksel integer murni, palet Stamina Teal-Emerald,
## serta efek Combat Juice (hit flash, exhaustion flash, heal sweep).

const TEX_BAR_FRAME: Texture2D = preload("res://assets/art/ui/ivory_hud/ivory_bar_frame.png")
const COL_OUTLINE: Color = Color(0.114, 0.082, 0.098, 1.0)
const COL_IVORY_HI: Color = Color(0.871, 0.831, 0.753, 1.0)
const COL_IVORY_MID: Color = Color(0.749, 0.698, 0.620, 1.0)
const COL_IVORY_SHADE: Color = Color(0.545, 0.486, 0.486, 1.0)
const COL_TROUGH: Color = Color(0.227, 0.176, 0.204, 1.0)

## Palet Stamina dingin Teal-Emerald (kontras tajam di atas rumput desa & semua bioma).
const COL_STA_HI: Color = Color(0.620, 0.941, 0.839, 1.0)    # #9ef0d6
const COL_STA_MID: Color = Color(0.184, 0.659, 0.525, 1.0)   # #2fa886
const COL_STA_SHADE: Color = Color(0.098, 0.380, 0.345, 1.0) # #196158
const COL_LEGACY_STA_MID: Color = Color(0.533, 0.659, 0.306, 1.0)

## Palet Combat Juice.
const COL_FLASH_HIT: Color = Color(1.0, 0.953, 0.812, 1.0)        # #fff3cf
const COL_EXHAUST_HI: Color = Color(1.0, 0.561, 0.322, 1.0)       # #ff8f52
const COL_EXHAUST_MID: Color = Color(0.898, 0.298, 0.212, 1.0)    # #e54c36
const COL_EXHAUST_TROUGH: Color = Color(0.490, 0.145, 0.145, 1.0)
const COL_HEAL_GLOW: Color = Color(0.953, 1.0, 0.902, 1.0)

@export var bg_color: Color = COL_TROUGH
@export var border_color: Color = COL_OUTLINE
@export var fill_top: Color = Color(0.729, 0.271, 0.286, 1.0)
@export var fill_bottom: Color = Color(0.557, 0.173, 0.196, 1.0)
@export var ghost_top: Color = Color(0.965, 0.831, 0.541, 1.0)
@export var ghost_bottom: Color = Color(0.855, 0.635, 0.345, 1.0)
@export var highlight: Color = Color(0.860, 0.440, 0.450, 1.0)
@export var show_ghost: bool = false
@export var color_preset: StringName = &"":
	set(value):
		color_preset = value
		if color_preset != &"":
			apply_palette(color_preset)

var _ratio: float = 1.0
var _ghost_ratio: float = 1.0
var _flash_t: float = 0.0
var _flash_dur: float = 0.08
var _exhaust_t: float = 0.0
var _exhaust_dur: float = 0.24
var _heal_sweep_t: float = 0.0
var _heal_sweep_dur: float = 0.28
var _poly_buf: PackedVector2Array = PackedVector2Array()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false)
	if color_preset != &"":
		apply_palette(color_preset)
	elif not Engine.is_editor_hint() and name == &"StaBar" and fill_top.is_equal_approx(COL_LEGACY_STA_MID):
		apply_stamina_palette()


func apply_stamina_palette() -> void:
	highlight = COL_STA_HI
	fill_top = COL_STA_MID
	fill_bottom = COL_STA_SHADE
	queue_redraw()


func apply_palette(preset: StringName) -> void:
	match preset:
		&"stamina":
			apply_stamina_palette()
		&"hp":
			highlight = Color(0.860, 0.440, 0.450, 1.0)
			fill_top = Color(0.729, 0.271, 0.286, 1.0)
			fill_bottom = Color(0.557, 0.173, 0.196, 1.0)
			queue_redraw()
		&"mp":
			highlight = Color(0.416, 0.675, 0.875, 1.0)
			fill_top = Color(0.239, 0.510, 0.737, 1.0)
			fill_bottom = Color(0.153, 0.369, 0.569, 1.0)
			queue_redraw()
		&"exp":
			highlight = Color(0.973, 0.878, 0.580, 1.0)
			fill_top = Color(0.886, 0.722, 0.337, 1.0)
			fill_bottom = Color(0.600, 0.451, 0.173, 1.0)
			queue_redraw()


func trigger_hit_flash(dur: float = 0.08) -> void:
	_flash_dur = maxf(0.01, dur)
	_flash_t = _flash_dur
	set_process(true)
	queue_redraw()


func trigger_exhaustion_flash(dur: float = 0.24) -> void:
	_exhaust_dur = maxf(0.01, dur)
	_exhaust_t = _exhaust_dur
	set_process(true)
	queue_redraw()


func trigger_heal_sweep(dur: float = 0.28) -> void:
	_heal_sweep_dur = maxf(0.01, dur)
	_heal_sweep_t = _heal_sweep_dur
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var eff_dt: float = delta
	if not Engine.is_editor_hint():
		var ts: float = Engine.time_scale
		if is_finite(ts) and ts > 0.001 and ts < 0.99:
			eff_dt = minf(delta / ts, 0.1)
	var active: bool = false
	if _flash_t > 0.0:
		_flash_t = maxf(0.0, _flash_t - eff_dt)
		if _flash_t > 0.0:
			active = true
	if _exhaust_t > 0.0:
		_exhaust_t = maxf(0.0, _exhaust_t - eff_dt)
		if _exhaust_t > 0.0:
			active = true
	if _heal_sweep_t > 0.0:
		_heal_sweep_t = maxf(0.0, _heal_sweep_t - eff_dt)
		if _heal_sweep_t > 0.0:
			active = true
	queue_redraw()
	if not active:
		set_process(false)


func set_ratios(fill_ratio: float, ghost_ratio: float = -1.0) -> void:
	var nr: float = clampf(fill_ratio, 0.0, 1.0)
	var ng: float = clampf(ghost_ratio, 0.0, 1.0) if ghost_ratio >= 0.0 else _ghost_ratio
	if not is_equal_approx(nr, _ratio) or not is_equal_approx(ng, _ghost_ratio):
		_ratio = nr
		_ghost_ratio = ng
		queue_redraw()


func _exhaust_blink_active() -> bool:
	if _exhaust_t <= 0.0:
		return false
	var prog: float = 1.0 - clampf(_exhaust_t / maxf(0.01, _exhaust_dur), 0.0, 1.0)
	return (int(floorf(prog * 4.0)) % 2) == 0


func _draw() -> void:
	var w: float = floorf(size.x)
	var h: float = floorf(size.y)
	if w < 6.0 or h < 3.0:
		return

	var tip: float = clampf(floorf(h * 0.5), 2.0, 4.0)
	var left_ch: float = 1.0 if h >= 5.0 else 0.0
	var is_compact: bool = h < 5.0
	var ex_on: bool = _exhaust_blink_active()

	# 1. Outline gelap luar berujung chevron (>)
	var outer_pts: PackedVector2Array = _chevron_poly(Rect2(0.0, 0.0, w, h), left_ch, tip)
	_draw_poly_safe(outer_pts, border_color)

	if is_compact:
		# Bar tipis (EXP / progress mini): bingkai gading 1px integer + isi langsung
		var inner_h: float = maxf(1.0, h - 2.0)
		var inner_r: Rect2 = Rect2(1.0, 1.0, maxf(2.0, w - 2.0), inner_h)
		var inner_tip: float = maxf(1.0, tip - 1.0) if inner_h >= 2.0 else 0.0
		_draw_poly_safe(_chevron_poly(inner_r, 0.0, inner_tip), COL_EXHAUST_TROUGH if ex_on else bg_color)
		_draw_bar_fills(inner_r, inner_tip, ex_on)
		# Aksen tepi atas batu gading 1px integer
		draw_rect(Rect2(1.0, 0.0, maxf(1.0, w - tip - 1.0), 1.0), COL_IVORY_HI)
		return

	# 2. Bingkai batu gading piksel asli (9-slice horizontal dengan ujung chevron > tajam)
	if TEX_BAR_FRAME != null and w >= 16.0:
		RenderingServer.canvas_item_add_nine_patch(
			get_canvas_item(),
			Rect2(0.0, 0.0, w, h),
			Rect2(Vector2.ZERO, TEX_BAR_FRAME.get_size()),
			TEX_BAR_FRAME.get_rid(),
			Vector2(4.0, 3.0),
			Vector2(8.0, 3.0),
			RenderingServer.NINE_PATCH_STRETCH,
			RenderingServer.NINE_PATCH_STRETCH,
			true,
			Color.WHITE
		)
		var inset_y: float = 2.0
		var trough_r: Rect2 = Rect2(2.0, inset_y, maxf(2.0, w - 6.0), maxf(1.0, h - inset_y * 2.0))
		var trough_tip: float = maxf(1.0, tip - 1.0) if trough_r.size.y >= 2.0 else 0.0
		if ex_on:
			_draw_poly_safe(_chevron_poly(trough_r, 0.0, trough_tip), COL_EXHAUST_TROUGH)
		_draw_bar_fills(trough_r, trough_tip, ex_on)
		return

	# Fallback poligon integer bila bar terlalu sempit
	var stone_r: Rect2 = Rect2(1.0, 1.0, maxf(4.0, w - 2.0), maxf(3.0, h - 2.0))
	var stone_tip: float = maxf(1.0, tip - 1.0)
	_draw_poly_safe(_chevron_poly(stone_r, 0.0, stone_tip), COL_IVORY_MID)

	# Bevel atas terang (#ded4c0) dan bawah teduh (#8b7c7c) 1px integer
	var bevel_w: float = maxf(1.0, stone_r.size.x - stone_tip - 1.0)
	draw_rect(Rect2(stone_r.position.x + 1.0, stone_r.position.y, bevel_w, 1.0), COL_IVORY_HI)
	draw_rect(Rect2(stone_r.position.x + 1.0, stone_r.end.y - 1.0, bevel_w, 1.0), COL_IVORY_SHADE)

	# 3. Relung gelap di dalam bingkai batu gading
	var inset_y: float = 2.0
	var inset_x: float = 2.0
	var trough_r: Rect2 = Rect2(
		inset_x,
		inset_y,
		maxf(2.0, w - inset_x * 2.0 - 1.0),
		maxf(1.0, h - inset_y * 2.0)
	)
	var trough_tip: float = maxf(1.0, tip - 1.0) if trough_r.size.y >= 2.0 else 0.0
	_draw_poly_safe(_chevron_poly(trough_r, 0.0, trough_tip), COL_EXHAUST_TROUGH if ex_on else bg_color)

	# 4. Isi bar & jejak ghost
	_draw_bar_fills(trough_r, trough_tip, ex_on)


func _draw_bar_fills(trough_r: Rect2, trough_tip: float, ex_on: bool) -> void:
	var tx: float = floorf(trough_r.position.x)
	var ty: float = floorf(trough_r.position.y)
	var iw: float = floorf(trough_r.size.x)
	var ih: float = floorf(trough_r.size.y)
	if iw < 1.0 or ih < 1.0:
		return

	var flash_k: float = clampf(_flash_t / maxf(0.01, _flash_dur), 0.0, 1.0) if _flash_t > 0.0 else 0.0

	if show_ghost and _ghost_ratio > _ratio + 0.004:
		var gw: float = clampf(roundf(iw * _ghost_ratio), 1.0, iw)
		var g_tip: float = minf(trough_tip, floorf(gw * 0.35)) if (_ghost_ratio >= 0.92 and ih >= 2.0) else 0.0
		var g_col: Color = ghost_top.lerp(COL_FLASH_HIT, flash_k * 0.75) if flash_k > 0.0 else ghost_top
		_draw_poly_safe(_chevron_poly(Rect2(tx, ty, gw, ih), 0.0, g_tip), g_col)

	var eff_top: Color = fill_top
	var eff_bot: Color = fill_bottom
	var eff_hi: Color = highlight
	if ex_on:
		eff_top = COL_EXHAUST_MID
		eff_bot = COL_EXHAUST_TROUGH
		eff_hi = COL_EXHAUST_HI
	if flash_k > 0.0:
		eff_top = eff_top.lerp(COL_FLASH_HIT, flash_k * 0.92)
		eff_bot = eff_bot.lerp(COL_FLASH_HIT, flash_k * 0.78)
		eff_hi = eff_hi.lerp(Color.WHITE, flash_k * 0.95)

	var fw: float = roundf(iw * _ratio)
	if _ratio > 0.0 and fw < 2.0:
		fw = minf(2.0, iw)
	if fw >= 1.0:
		var clamped_fw: float = minf(fw, iw)
		var f_tip: float = 0.0
		if ih >= 2.0:
			if _ratio >= 0.92:
				f_tip = minf(trough_tip, floorf(clamped_fw * 0.35))
			elif ih >= 3.0 and clamped_fw >= 4.0:
				f_tip = 1.0
		var f_rect: Rect2 = Rect2(tx, ty, clamped_fw, ih)
		_draw_poly_safe(_chevron_poly(f_rect, 0.0, f_tip), eff_top)
		if ih >= 3.0 and clamped_fw >= 3.0:
			var bot_h: float = maxf(1.0, floorf(ih * 0.38))
			var inner_w: float = maxf(1.0, clamped_fw - f_tip)
			draw_rect(Rect2(tx, ty + ih - bot_h, inner_w, bot_h), Color(eff_bot.r, eff_bot.g, eff_bot.b, 0.85))
			draw_rect(Rect2(tx, ty, inner_w, 1.0), Color(eff_hi.r, eff_hi.g, eff_hi.b, 0.82))
		elif ih >= 2.0 and clamped_fw >= 3.0:
			var inner_w: float = maxf(1.0, clamped_fw - f_tip)
			draw_rect(Rect2(tx, ty, inner_w, 1.0), Color(eff_hi.r, eff_hi.g, eff_hi.b, 0.78))

		# Kilau sapuan pemulihan HP (kiri -> kanan) berkoordinat integer
		if _heal_sweep_t > 0.0 and clamped_fw >= 3.0:
			var sweep_prog: float = 1.0 - clampf(_heal_sweep_t / maxf(0.01, _heal_sweep_dur), 0.0, 1.0)
			var band_w: float = clampf(floorf(clamped_fw * 0.28), 3.0, 12.0)
			var sx_raw: float = floorf(lerpf(tx - band_w, tx + clamped_fw, sweep_prog))
			var max_x: float = tx + maxf(1.0, clamped_fw - f_tip)
			var clip_l: float = maxf(tx, sx_raw)
			var clip_r: float = minf(max_x, sx_raw + band_w)
			if clip_r > clip_l:
				var fade: float = 1.0 - sweep_prog * 0.35
				draw_rect(
					Rect2(clip_l, ty, clip_r - clip_l, ih),
					Color(COL_HEAL_GLOW.r, COL_HEAL_GLOW.g, COL_HEAL_GLOW.b, 0.42 * fade)
				)
				var core_x: float = floorf(sx_raw + floorf(band_w * 0.5))
				var core_l: float = maxf(tx, core_x)
				var core_r: float = minf(max_x, core_x + 2.0)
				if core_r > core_l:
					draw_rect(
						Rect2(core_l, ty, core_r - core_l, ih),
						Color(COL_FLASH_HIT.r, COL_FLASH_HIT.g, COL_FLASH_HIT.b, 0.86 * fade)
					)

	# Aksen tepi peringatan 1px saat stamina habis agar tetap terbaca walau bar kosong
	if ex_on:
		var warn_w: float = maxf(1.0, iw - trough_tip)
		draw_rect(Rect2(tx, ty, warn_w, 1.0), COL_EXHAUST_HI)
		if ih >= 2.0:
			draw_rect(Rect2(tx, ty + ih - 1.0, warn_w, 1.0), COL_EXHAUST_MID)


func _chevron_poly(rect: Rect2, left_ch: float, right_tip: float) -> PackedVector2Array:
	var x0: float = floorf(rect.position.x)
	var y0: float = floorf(rect.position.y)
	var x1: float = floorf(rect.end.x)
	var y1: float = floorf(rect.end.y)
	var rw: float = maxf(0.0, x1 - x0)
	var rh: float = maxf(0.0, y1 - y0)
	if rw < 1.0 or rh < 1.0:
		_poly_buf.resize(0)
		return _poly_buf
	var ym: float = y0 + floorf(rh * 0.5)
	var tip: float = clampf(floorf(right_tip), 0.0, floorf(rw * 0.45)) if (rh >= 2.0 and rw >= 3.0) else 0.0
	var lch: float = clampf(floorf(left_ch), 0.0, floorf(minf(rw, rh) * 0.35)) if (rh >= 3.0 and rw >= 3.0) else 0.0
	if x1 - tip <= x0 + lch:
		tip = 0.0
		lch = 0.0
	var has_tip: bool = tip >= 1.0 and ym > y0 and ym < y1
	var has_lch: bool = lch >= 1.0 and (y0 + lch) < (y1 - lch)
	var eff_lch: float = lch if has_lch else 0.0
	var eff_tip: float = tip if has_tip else 0.0
	var count: int = 4 + (1 if has_tip else 0) + (2 if has_lch else 0)
	if _poly_buf.size() != count:
		_poly_buf.resize(count)
	var idx: int = 0
	_poly_buf[idx] = Vector2(x0 + eff_lch, y0)
	idx += 1
	_poly_buf[idx] = Vector2(x1 - eff_tip, y0)
	idx += 1
	if has_tip:
		_poly_buf[idx] = Vector2(x1, ym)
		idx += 1
	_poly_buf[idx] = Vector2(x1 - eff_tip, y1)
	idx += 1
	_poly_buf[idx] = Vector2(x0 + eff_lch, y1)
	idx += 1
	if has_lch:
		_poly_buf[idx] = Vector2(x0, y1 - eff_lch)
		idx += 1
		_poly_buf[idx] = Vector2(x0, y0 + eff_lch)
	return _poly_buf


func _draw_poly_safe(pts: PackedVector2Array, col: Color) -> void:
	var n: int = pts.size()
	if n < 3 or col.a <= 0.005:
		return
	if n == 4:
		draw_rect(Rect2(pts[0], pts[2] - pts[0]), col)
		return
	draw_colored_polygon(pts, col)

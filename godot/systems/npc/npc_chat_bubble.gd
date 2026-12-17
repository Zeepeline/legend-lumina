class_name NpcChatBubble
extends Node2D
## Gelembung obrolan & ikon emosi pixel-art bergaya perkamen hangat di atas kepala NPC.
## Seluruh kotak, ikon 7x7, dan teks `lumina_pixel.fnt` digambar langsung di `_draw()` pada
## koordinat lokal yang sama agar 100% rapat, tajam, dan mustahil meleset dari bingkai.

const PIXEL_FONT: Font = preload("res://assets/art/ui/lumina_pixel.fnt")
const PARCHMENT_BG: Color = Color(0.985, 0.945, 0.835, 0.96)
const PARCHMENT_HI: Color = Color(1.0, 0.985, 0.93, 0.95)
const WOOD_BORDER: Color = Color(0.28, 0.17, 0.10, 0.98)
const SHADOW_COL: Color = Color(0.10, 0.06, 0.04, 0.32)
const INK_COLOR: Color = Color(0.20, 0.11, 0.06, 1.0)
const MAX_LINE_WIDTH: float = 80.0
const LINE_HEIGHT: float = 10.0

var current_text: String = ""
var _lines: PackedStringArray = PackedStringArray()
var _emote: StringName = &""
var _emote_only: bool = false
var _box_size: Vector2 = Vector2(48.0, 16.0)
var _box_shift_x: float = 0.0
var _box_shift_y: float = 0.0
var _time_left: float = 0.0
var _duration: float = 2.8
var _pop_t: float = 0.0
var _anim_t: float = 0.0


func _ready() -> void:
	name = "NpcChatBubble"
	z_index = 26
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	material = NightLightFx.unshaded_material()
	visible = false
	set_process(false)


func _wrap_lines(txt: String, max_w: float) -> PackedStringArray:
	var words: PackedStringArray = txt.split(" ", false)
	var out: PackedStringArray = PackedStringArray()
	var cur: String = ""
	for w: String in words:
		var cand: String = w if cur.is_empty() else ("%s %s" % [cur, w])
		var cw: float = PIXEL_FONT.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 10).x
		if not cur.is_empty() and cw > max_w:
			out.append(cur)
			cur = w
		else:
			cur = cand
	if not cur.is_empty():
		out.append(cur)
	if out.is_empty():
		out.append(txt)
	return out


func _inv_cam_scale() -> float:
	var vp: Viewport = get_viewport()
	if vp == null:
		return 1.0
	var cam: Camera2D = vp.get_camera_2d()
	if cam == null or not is_finite(cam.zoom.x) or cam.zoom.x <= 0.01:
		return 1.0
	return clampf(1.0 / cam.zoom.x, 0.45, 1.0)


func show_message(txt: String, emote: StringName = &"", duration: float = 2.8, shift_x: float = 0.0, shift_y: float = 0.0) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var clean: String = txt.strip_edges()
	if clean.is_empty():
		return
	current_text = clean
	_emote = emote
	_emote_only = false
	_box_shift_x = roundf(shift_x)
	if GameStateStore.ref != null and GameStateStore.ref.is_indoor and global_position.x < 115.0:
		_box_shift_x = maxf(_box_shift_x, 22.0)
	_box_shift_y = roundf(shift_y)
	_duration = maxf(1.2, duration)
	_time_left = _duration
	_pop_t = 0.0
	_anim_t = 0.0

	var icon_pad: float = 10.0 if _emote != &"" else 0.0
	_lines = _wrap_lines(clean, MAX_LINE_WIDTH)
	var max_tw: float = 18.0
	for ln: String in _lines:
		var lw: float = ceilf(PIXEL_FONT.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 10).x)
		max_tw = maxf(max_tw, lw)

	var pad_x: float = 4.0
	var pad_y: float = 3.0
	var text_h: float = float(_lines.size()) * LINE_HEIGHT
	_box_size = Vector2(
		roundf(max_tw + icon_pad + pad_x * 2.0),
		roundf(maxf(text_h, 9.0) + pad_y * 2.0)
	)

	visible = true
	var inv_z: float = _inv_cam_scale()
	scale = Vector2(0.80 * inv_z, 0.80 * inv_z)
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	set_process(true)
	queue_redraw()


func show_emote_only(emote: StringName, duration: float = 2.1, shift_x: float = 0.0, shift_y: float = 0.0) -> void:
	if emote == &"":
		return
	current_text = ""
	_lines = PackedStringArray()
	_emote = emote
	_emote_only = true
	_box_shift_x = roundf(shift_x)
	_box_shift_y = roundf(shift_y)
	_duration = maxf(0.8, duration)
	_time_left = _duration
	_pop_t = 0.0
	_anim_t = 0.0
	_box_size = Vector2(15.0, 13.0)
	if DisplayServer.get_name() == "headless":
		return
	visible = true
	var inv_z: float = _inv_cam_scale()
	scale = Vector2(0.75 * inv_z, 0.75 * inv_z)
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	set_process(true)
	queue_redraw()


func hide_bubble() -> void:
	_time_left = 0.0
	_emote_only = false
	visible = false
	set_process(false)


func is_showing() -> bool:
	return visible and _time_left > 0.0


func is_emote_only() -> bool:
	return _emote_only


func get_current_emote() -> StringName:
	return _emote


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if _time_left <= 0.0:
		visible = false
		set_process(false)
		return
	var ts: float = Engine.time_scale
	var eff_dt: float = minf(delta / ts, 0.1) if (is_finite(ts) and ts > 0.001 and ts < 0.99) else delta
	_time_left -= delta
	_anim_t = fmod(_anim_t + eff_dt, 3600.0)
	_pop_t = minf(1.0, _pop_t + eff_dt * 8.0)
	var inv_z: float = _inv_cam_scale()
	var sc: float = lerpf(0.80, 1.0, 1.0 - pow(1.0 - _pop_t, 3.0)) * inv_z
	scale = Vector2(sc, sc)
	if _emote_only:
		queue_redraw()
	if _time_left < 0.35:
		modulate.a = clampf(_time_left / 0.35, 0.0, 1.0)
	else:
		modulate.a = 1.0
	if _time_left <= 0.0:
		visible = false
		_emote_only = false
		set_process(false)


func _draw() -> void:
	if not visible or (not _emote_only and _lines.is_empty()):
		return
	var w: float = _box_size.x
	var h: float = _box_size.y
	var bob_y: float = roundf(sin(_anim_t * 5.2) * 0.75) if _emote_only else 0.0
	var x0: float = roundf(-w * 0.5 + _box_shift_x)
	var y0: float = roundf(-h - 4.0 + _box_shift_y + bob_y)

	# Bayangan lembut 1-px di bawah kotak
	draw_rect(Rect2(x0 + 2.0, y0 + h + 1.0, w - 3.0, 1.0), SHADOW_COL)
	draw_rect(Rect2(x0 + w, y0 + 2.0, 1.0, h - 2.0), SHADOW_COL)

	# Bingkai kayu piksel bersudut tumpul 1-px
	draw_rect(Rect2(x0 + 1.0, y0, w - 2.0, h), WOOD_BORDER)
	draw_rect(Rect2(x0, y0 + 1.0, w, h - 2.0), WOOD_BORDER)

	# Isi perkamen hangat + sorotan tipis atas
	draw_rect(Rect2(x0 + 1.0, y0 + 1.0, w - 2.0, h - 2.0), PARCHMENT_BG)
	draw_rect(Rect2(x0 + 2.0, y0 + 1.0, w - 4.0, 1.0), PARCHMENT_HI)

	# Ekor panah piksel tetap menunjuk lurus ke kepala NPC (x = 0)
	var tx: float = clampf(0.0, x0 + 5.0, x0 + w - 6.0)
	var ty: float = y0 + h
	draw_rect(Rect2(tx - 3.0, ty - 1.0, 6.0, 1.0), PARCHMENT_BG)
	draw_rect(Rect2(tx - 3.0, ty, 1.0, 1.0), WOOD_BORDER)
	draw_rect(Rect2(tx - 2.0, ty, 4.0, 1.0), PARCHMENT_BG)
	draw_rect(Rect2(tx + 2.0, ty, 1.0, 1.0), WOOD_BORDER)
	draw_rect(Rect2(tx - 2.0, ty + 1.0, 1.0, 1.0), WOOD_BORDER)
	draw_rect(Rect2(tx - 1.0, ty + 1.0, 2.0, 1.0), PARCHMENT_BG)
	draw_rect(Rect2(tx + 1.0, ty + 1.0, 1.0, 1.0), WOOD_BORDER)
	draw_rect(Rect2(tx - 1.0, ty + 2.0, 2.0, 1.0), WOOD_BORDER)

	if _emote_only:
		_draw_emote_icon(Vector2(x0 + floorf((w - 7.0) * 0.5), y0 + floorf((h - 7.0) * 0.5)))
		return

	var icon_pad: float = 0.0
	if _emote != &"":
		icon_pad = 10.0
		_draw_emote_icon(Vector2(x0 + 4.0, y0 + floorf((h - 7.0) * 0.5)))

	# Gambar teks langsung dengan lumina_pixel.fnt di dalam koordinat kotak!
	var ascent: float = PIXEL_FONT.get_ascent(10)
	var text_x: float = x0 + 4.0 + icon_pad
	var text_y: float = y0 + 3.0 + ascent
	for i: int in _lines.size():
		draw_string(
			PIXEL_FONT,
			Vector2(text_x, roundf(text_y + float(i) * LINE_HEIGHT)),
			_lines[i],
			HORIZONTAL_ALIGNMENT_LEFT,
			-1.0,
			10,
			INK_COLOR
		)


func _draw_emote_icon(orig: Vector2) -> void:
	var ox: float = orig.x
	var oy: float = orig.y
	match _emote:
		&"heart":
			var c: Color = Color(0.84, 0.22, 0.28, 1.0)
			draw_rect(Rect2(ox + 1.0, oy + 1.0, 2.0, 2.0), c)
			draw_rect(Rect2(ox + 4.0, oy + 1.0, 2.0, 2.0), c)
			draw_rect(Rect2(ox, oy + 2.0, 7.0, 2.0), c)
			draw_rect(Rect2(ox + 1.0, oy + 4.0, 5.0, 1.0), c)
			draw_rect(Rect2(ox + 2.0, oy + 5.0, 3.0, 1.0), c)
			draw_rect(Rect2(ox + 3.0, oy + 6.0, 1.0, 1.0), c)
		&"rain":
			var c: Color = Color(0.24, 0.50, 0.78, 1.0)
			var hi: Color = Color(0.68, 0.88, 1.0, 1.0)
			draw_rect(Rect2(ox + 3.0, oy, 1.0, 2.0), c)
			draw_rect(Rect2(ox + 2.0, oy + 2.0, 3.0, 2.0), c)
			draw_rect(Rect2(ox + 1.0, oy + 4.0, 5.0, 2.0), c)
			draw_rect(Rect2(ox + 2.0, oy + 6.0, 3.0, 1.0), c)
			draw_rect(Rect2(ox + 2.0, oy + 4.0, 1.0, 1.0), hi)
		&"tea":
			var cup: Color = Color(0.58, 0.34, 0.18, 1.0)
			var steam: Color = Color(0.65, 0.62, 0.56, 0.9)
			draw_rect(Rect2(ox + 2.0, oy, 1.0, 2.0), steam)
			draw_rect(Rect2(ox + 4.0, oy + 1.0, 1.0, 1.0), steam)
			draw_rect(Rect2(ox + 1.0, oy + 3.0, 4.0, 3.0), cup)
			draw_rect(Rect2(ox + 5.0, oy + 4.0, 2.0, 1.0), cup)
			draw_rect(Rect2(ox + 1.0, oy + 6.0, 4.0, 1.0), Color(0.36, 0.21, 0.11, 1.0))
		&"music":
			var c: Color = Color(0.76, 0.44, 0.14, 1.0)
			draw_rect(Rect2(ox + 2.0, oy + 1.0, 4.0, 1.0), c)
			draw_rect(Rect2(ox + 2.0, oy + 2.0, 1.0, 4.0), c)
			draw_rect(Rect2(ox + 5.0, oy + 2.0, 1.0, 3.0), c)
			draw_rect(Rect2(ox + 1.0, oy + 5.0, 2.0, 2.0), c)
			draw_rect(Rect2(ox + 4.0, oy + 4.0, 2.0, 2.0), c)
		&"laugh", &"wave":
			var c: Color = Color(0.86, 0.56, 0.12, 1.0)
			draw_rect(Rect2(ox + 1.0, oy + 1.0, 5.0, 5.0), c)
			draw_rect(Rect2(ox + 2.0, oy + 2.0, 1.0, 1.0), INK_COLOR)
			draw_rect(Rect2(ox + 4.0, oy + 2.0, 1.0, 1.0), INK_COLOR)
			draw_rect(Rect2(ox + 2.0, oy + 4.0, 3.0, 1.0), INK_COLOR)
		&"star":
			var c: Color = Color(0.88, 0.66, 0.14, 1.0)
			draw_rect(Rect2(ox + 3.0, oy, 1.0, 7.0), c)
			draw_rect(Rect2(ox, oy + 3.0, 7.0, 1.0), c)
			draw_rect(Rect2(ox + 2.0, oy + 2.0, 3.0, 3.0), Color(1.0, 0.90, 0.45, 1.0))
		&"alert":
			var c: Color = Color(0.84, 0.20, 0.16, 1.0)
			draw_rect(Rect2(ox + 3.0, oy, 1.0, 4.0), c)
			draw_rect(Rect2(ox + 3.0, oy + 5.0, 1.0, 2.0), c)
		&"idea":
			# Tanda seru ganda berkilau emas (ala Witchbrook "!!")
			var c: Color = Color(0.90, 0.56, 0.12, 1.0)
			var hi: Color = Color(1.0, 0.90, 0.42, 1.0)
			draw_rect(Rect2(ox + 1.0, oy, 2.0, 4.0), c)
			draw_rect(Rect2(ox + 1.0, oy, 1.0, 2.0), hi)
			draw_rect(Rect2(ox + 1.0, oy + 5.0, 2.0, 2.0), c)
			draw_rect(Rect2(ox + 4.0, oy, 2.0, 4.0), c)
			draw_rect(Rect2(ox + 4.0, oy, 1.0, 2.0), hi)
			draw_rect(Rect2(ox + 4.0, oy + 5.0, 2.0, 2.0), c)
		&"smile":
			var face: Color = Color(0.95, 0.72, 0.22, 1.0)
			var blush: Color = Color(0.92, 0.46, 0.50, 1.0)
			draw_rect(Rect2(ox + 1.0, oy, 5.0, 7.0), face)
			draw_rect(Rect2(ox, oy + 1.0, 7.0, 5.0), face)
			draw_rect(Rect2(ox + 2.0, oy + 2.0, 1.0, 1.0), INK_COLOR)
			draw_rect(Rect2(ox + 4.0, oy + 2.0, 1.0, 1.0), INK_COLOR)
			draw_rect(Rect2(ox + 1.0, oy + 3.0, 1.0, 1.0), blush)
			draw_rect(Rect2(ox + 5.0, oy + 3.0, 1.0, 1.0), blush)
			draw_rect(Rect2(ox + 2.0, oy + 4.0, 3.0, 1.0), INK_COLOR)
		&"book":
			# Buku terbuka bersampul biru Akademi Lumina
			var cov: Color = Color(0.20, 0.38, 0.72, 1.0)
			var pg: Color = Color(0.98, 0.96, 0.88, 1.0)
			var ln: Color = Color(0.56, 0.48, 0.36, 1.0)
			draw_rect(Rect2(ox, oy + 1.0, 7.0, 5.0), cov)
			draw_rect(Rect2(ox + 1.0, oy + 1.0, 2.0, 4.0), pg)
			draw_rect(Rect2(ox + 4.0, oy + 1.0, 2.0, 4.0), pg)
			draw_rect(Rect2(ox + 3.0, oy + 2.0, 1.0, 4.0), Color(0.14, 0.24, 0.46, 1.0))
			draw_rect(Rect2(ox + 1.0, oy + 2.0, 2.0, 1.0), ln)
			draw_rect(Rect2(ox + 4.0, oy + 3.0, 2.0, 1.0), ln)
		&"constellation":
			# Petak langit malam mini 7x7 agar rasi bintang emas-cyan sangat terbaca
			var sky_c: Color = Color(0.14, 0.20, 0.44, 1.0)
			var line_c: Color = Color(0.42, 0.68, 0.96, 0.90)
			var star_c: Color = Color(1.0, 0.88, 0.32, 1.0)
			var glint: Color = Color(0.72, 0.96, 1.0, 1.0)
			draw_rect(Rect2(ox, oy, 7.0, 7.0), sky_c)
			draw_rect(Rect2(ox + 2.0, oy + 2.0, 1.0, 1.0), line_c)
			draw_rect(Rect2(ox + 3.0, oy + 3.0, 1.0, 1.0), line_c)
			draw_rect(Rect2(ox + 4.0, oy + 4.0, 1.0, 1.0), line_c)
			draw_rect(Rect2(ox + 4.0, oy + 2.0, 1.0, 1.0), line_c)
			draw_rect(Rect2(ox + 1.0, oy + 1.0, 1.0, 1.0), star_c)
			draw_rect(Rect2(ox + 5.0, oy + 1.0, 1.0, 1.0), glint)
			draw_rect(Rect2(ox + 3.0, oy + 4.0, 2.0, 2.0), star_c)
			draw_rect(Rect2(ox + 1.0, oy + 5.0, 1.0, 1.0), glint)
		&"magic":
			# Percikan rune cyan-ungu berdenyut
			var tw: bool = int(floorf(_anim_t * 4.5)) % 2 == 0
			var c1: Color = Color(0.28, 0.72, 0.96, 1.0) if tw else Color(0.62, 0.44, 0.94, 1.0)
			var c2: Color = Color(0.98, 0.86, 0.36, 1.0)
			draw_rect(Rect2(ox + 3.0, oy, 1.0, 7.0), c1)
			draw_rect(Rect2(ox, oy + 3.0, 7.0, 1.0), c1)
			draw_rect(Rect2(ox + 2.0, oy + 2.0, 3.0, 3.0), c2)
			draw_rect(Rect2(ox + 1.0, oy + 1.0, 1.0, 1.0), c1)
			draw_rect(Rect2(ox + 5.0, oy + 5.0, 1.0, 1.0), c1)
		&"herb":
			# Daun herba zamrud + titik embun biru
			var leaf: Color = Color(0.24, 0.62, 0.30, 1.0)
			var hi: Color = Color(0.50, 0.84, 0.44, 1.0)
			draw_rect(Rect2(ox + 2.0, oy + 1.0, 4.0, 3.0), leaf)
			draw_rect(Rect2(ox + 1.0, oy + 2.0, 3.0, 3.0), leaf)
			draw_rect(Rect2(ox + 2.0, oy + 2.0, 2.0, 1.0), hi)
			draw_rect(Rect2(ox + 1.0, oy + 5.0, 1.0, 2.0), Color(0.32, 0.46, 0.20, 1.0))
			draw_rect(Rect2(ox + 5.0, oy + 1.0, 1.0, 1.0), Color(0.58, 0.90, 1.0, 1.0))
		&"food":
			# Mangkuk sup hangat mengepul untuk pesanan makanan di tavern
			var bowl: Color = Color(0.62, 0.34, 0.18, 1.0)
			var rim: Color = Color(0.38, 0.20, 0.10, 1.0)
			var broth: Color = Color(0.95, 0.72, 0.26, 1.0)
			var steam: Color = Color(0.76, 0.72, 0.66, 0.90)
			draw_rect(Rect2(ox + 2.0, oy, 1.0, 2.0), steam)
			draw_rect(Rect2(ox + 4.0, oy + 1.0, 1.0, 1.0), steam)
			draw_rect(Rect2(ox + 1.0, oy + 3.0, 5.0, 1.0), broth)
			draw_rect(Rect2(ox, oy + 4.0, 7.0, 1.0), bowl)
			draw_rect(Rect2(ox + 1.0, oy + 5.0, 5.0, 1.0), bowl)
			draw_rect(Rect2(ox + 2.0, oy + 6.0, 3.0, 1.0), rim)
		&"coin":
			# Koin emas berkilau untuk transaksi di kasir tavern
			var rim: Color = Color(0.72, 0.46, 0.10, 1.0)
			var gold: Color = Color(0.96, 0.78, 0.22, 1.0)
			var hi: Color = Color(1.0, 0.96, 0.64, 1.0)
			draw_rect(Rect2(ox + 2.0, oy, 3.0, 7.0), rim)
			draw_rect(Rect2(ox + 1.0, oy + 1.0, 5.0, 5.0), rim)
			draw_rect(Rect2(ox + 2.0, oy + 1.0, 3.0, 5.0), gold)
			draw_rect(Rect2(ox + 2.0, oy + 2.0, 1.0, 2.0), hi)
		&"rumor":
			# Gulungan kabar / rumor hangat desa & kota
			var paper: Color = Color(0.96, 0.88, 0.68, 1.0)
			var edge: Color = Color(0.56, 0.36, 0.18, 1.0)
			var ink: Color = Color(0.32, 0.20, 0.12, 1.0)
			draw_rect(Rect2(ox + 1.0, oy, 5.0, 1.0), edge)
			draw_rect(Rect2(ox + 1.0, oy + 1.0, 5.0, 5.0), paper)
			draw_rect(Rect2(ox + 2.0, oy + 2.0, 3.0, 1.0), ink)
			draw_rect(Rect2(ox + 2.0, oy + 4.0, 2.0, 1.0), ink)
			draw_rect(Rect2(ox + 1.0, oy + 6.0, 5.0, 1.0), edge)
		_:
			var c: Color = Color(0.45, 0.34, 0.22, 0.9)
			draw_rect(Rect2(ox + 1.0, oy + 3.0, 1.0, 1.0), c)
			draw_rect(Rect2(ox + 3.0, oy + 3.0, 1.0, 1.0), c)
			draw_rect(Rect2(ox + 5.0, oy + 3.0, 1.0, 1.0), c)

class_name NpcUmbrella
extends Node2D
## Payung hujan pixel-art 26x10 px untuk NPC luar ruangan saat cuaca hujan.
## Palet warna kain hangat & kontras lembut ditentukan deterministik dari nama NPC
## dengan bingkai gelap 1-px, rusuk bayangan, tepi krem, dan tetesan hujan halus.

const OUTLINE: Color = Color(0.11, 0.08, 0.07, 0.98)
const WOOD_HANDLE: Color = Color(0.52, 0.34, 0.18, 1.0)
const WOOD_DARK: Color = Color(0.30, 0.18, 0.10, 1.0)
const TRIM_CREAM: Color = Color(0.95, 0.90, 0.78, 0.96)
const DROP_COL: Color = Color(0.76, 0.92, 1.0, 0.90)
const REDRAW_STEP: float = 1.0 / 15.0

const PALETTES: Array[Dictionary] = [
	{"main": Color(0.76, 0.27, 0.23), "hi": Color(0.92, 0.48, 0.40), "sh": Color(0.50, 0.16, 0.14)}, # Merah terakota
	{"main": Color(0.24, 0.50, 0.34), "hi": Color(0.42, 0.68, 0.48), "sh": Color(0.14, 0.32, 0.21)}, # Hijau lumut
	{"main": Color(0.26, 0.42, 0.64), "hi": Color(0.44, 0.62, 0.84), "sh": Color(0.15, 0.26, 0.42)}, # Biru nila
	{"main": Color(0.80, 0.58, 0.20), "hi": Color(0.96, 0.78, 0.38), "sh": Color(0.56, 0.38, 0.11)}, # Kuning oker
	{"main": Color(0.56, 0.28, 0.44), "hi": Color(0.74, 0.46, 0.62), "sh": Color(0.36, 0.16, 0.28)}, # Ungu beri
]

var _pal: Dictionary = PALETTES[0]
var _open_ratio: float = 0.0
var _target_open: bool = false
var _walk_bob: float = 0.0
var _phase: float = 0.0
var _handle_side: float = 1.0
var _shaft_len: float = 16.0
var _bob_y: float = 0.0
var _redraw_accum: float = 0.0


func configure(npc_name: String, head_top_y: float) -> void:
	var h: int = absi(npc_name.hash())
	_pal = PALETTES[h % PALETTES.size()]
	_phase = float(h % 31) * 0.21
	position = Vector2(0.0, head_top_y - 5.0)
	_shaft_len = clampf(absf(head_top_y) * 0.36, 14.0, 20.0)


func set_open(open: bool) -> void:
	if _target_open == open:
		return
	_target_open = open
	if open:
		visible = true
		set_process(true)
	else:
		set_process(true)


func set_facing_and_motion(facing_dir: String, is_moving: bool) -> void:
	_handle_side = -1.0 if facing_dir == "left" else 1.0
	_walk_bob = 1.0 if is_moving else 0.0


func _ready() -> void:
	name = "NpcUmbrella"
	# z_index = 0 (setara anak NpcActor setelah rig) agar tetap di atas kepala NPC,
	# namun ikut Y-sorting dunia sehingga tidak menembus atap rumah saat NPC di balik bangunan!
	z_index = 0
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false
	set_process(false)


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var ts: float = Engine.time_scale
	var eff_dt: float = minf(delta / ts, 0.1) if (is_finite(ts) and ts > 0.001 and ts < 0.99) else delta
	var target: float = 1.0 if _target_open else 0.0
	var settled_open: bool = _target_open and _open_ratio >= 0.999
	_open_ratio = move_toward(_open_ratio, target, eff_dt * 5.8)
	if _open_ratio <= 0.001 and not _target_open:
		_open_ratio = 0.0
		visible = false
		set_process(false)
		return
	if settled_open:
		var next_accum: float = _redraw_accum + eff_dt
		if next_accum < REDRAW_STEP:
			_redraw_accum = next_accum
			return
		_redraw_accum = fmod(next_accum, REDRAW_STEP)
	else:
		_redraw_accum = 0.0
	var t: float = float(posmod(Time.get_ticks_msec(), 3600000)) * 0.006 + _phase
	_bob_y = roundf(sin(t * 2.2) * 0.9) if _walk_bob > 0.5 else roundf(sin(t * 0.8) * 0.3)
	scale = Vector2(lerpf(0.28, 1.0, _open_ratio), lerpf(0.55, 1.0, _open_ratio))
	queue_redraw()


func _draw() -> void:
	if _open_ratio <= 0.02:
		return
	var main_c: Color = _pal["main"] as Color
	var hi_c: Color = _pal["hi"] as Color
	var sh_c: Color = _pal["sh"] as Color
	var by: float = _bob_y
	var sx: float = roundf(_handle_side * 2.0)

	# Gagang kayu tipis dari bawah kubah menuju bahu/tangan NPC
	draw_rect(Rect2(sx, by - 1.0, 2.0, _shaft_len), WOOD_DARK)
	draw_rect(Rect2(sx, by - 1.0, 1.0, _shaft_len - 1.0), WOOD_HANDLE)
	draw_rect(Rect2(sx + _handle_side, by + _shaft_len - 2.0, 2.0, 2.0), WOOD_DARK)

	# Ujung puncak kayu (ferrule) di atas kubah
	draw_rect(Rect2(-1.0, by - 12.0, 2.0, 2.0), OUTLINE)
	draw_rect(Rect2(0.0, by - 11.0, 1.0, 1.0), WOOD_HANDLE)

	# Outline kubah payung melengkung 26x10 px
	draw_rect(Rect2(-5.0, by - 10.0, 10.0, 1.0), OUTLINE)
	draw_rect(Rect2(-9.0, by - 9.0, 18.0, 1.0), OUTLINE)
	draw_rect(Rect2(-11.0, by - 8.0, 22.0, 2.0), OUTLINE)
	draw_rect(Rect2(-12.0, by - 6.0, 24.0, 2.0), OUTLINE)
	draw_rect(Rect2(-13.0, by - 4.0, 26.0, 4.0), OUTLINE)
	draw_rect(Rect2(-12.0, by, 24.0, 1.0), OUTLINE)

	# Isi kain kubah utama
	draw_rect(Rect2(-5.0, by - 9.0, 10.0, 1.0), hi_c)
	draw_rect(Rect2(-9.0, by - 8.0, 18.0, 2.0), main_c)
	draw_rect(Rect2(-11.0, by - 6.0, 22.0, 2.0), main_c)
	draw_rect(Rect2(-12.0, by - 4.0, 24.0, 3.0), main_c)

	# Sorotan kain atas-kiri agar siluet kubah terbaca 3D & cerah di tengah hujan
	draw_rect(Rect2(-8.0, by - 8.0, 8.0, 1.0), hi_c)
	draw_rect(Rect2(-10.0, by - 7.0, 6.0, 1.0), hi_c)
	draw_rect(Rect2(-11.0, by - 5.0, 4.0, 2.0), hi_c)

	# 3 rusuk bayangan panel payung + pita tepi krem rapi di bibir kubah
	draw_rect(Rect2(-5.0, by - 8.0, 1.0, 7.0), sh_c)
	draw_rect(Rect2(0.0, by - 8.0, 1.0, 7.0), sh_c)
	draw_rect(Rect2(5.0, by - 8.0, 1.0, 7.0), sh_c)
	draw_rect(Rect2(-12.0, by - 2.0, 24.0, 1.0), sh_c)
	draw_rect(Rect2(-12.0, by - 1.0, 24.0, 1.0), TRIM_CREAM)

	# Lekuk ujung rusuk di tepi bawah
	draw_rect(Rect2(-12.0, by, 1.0, 1.0), OUTLINE)
	draw_rect(Rect2(-5.0, by, 1.0, 1.0), OUTLINE)
	draw_rect(Rect2(0.0, by, 1.0, 1.0), OUTLINE)
	draw_rect(Rect2(5.0, by, 1.0, 1.0), OUTLINE)
	draw_rect(Rect2(11.0, by, 1.0, 1.0), OUTLINE)

	# Tetesan hujan 1-px menetes dari kedua tepi payung
	var t: float = float(posmod(Time.get_ticks_msec(), 3600000)) * 0.005 + _phase
	var p1: float = fmod(t, 1.0)
	var p2: float = fmod(t + 0.52, 1.0)
	if p1 < 0.65:
		draw_rect(Rect2(-13.0, roundf(by + p1 * 10.0), 1.0, 2.0), DROP_COL)
	if p2 < 0.65:
		draw_rect(Rect2(12.0, roundf(by + p2 * 10.0), 1.0, 2.0), DROP_COL)

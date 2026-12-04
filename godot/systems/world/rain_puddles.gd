class_name RainPuddles
extends Node2D
## Genangan air pixel-art organik bertambat di koordinat dunia (z_index = -3, di atas tanah dan di bawah bangunan/NPC).
## Digambar dari susunan kotak piksel bulat (tanpa elips vektor mulus) agar menyatu alami dengan seni piksel Lumina.

const CELL_SIZE: float = 96.0
const MARGIN: float = 36.0
const MIN_WETNESS: float = 0.03
const REDRAW_STEP: float = 0.05

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _visible_rect_world: Rect2 = Rect2()


func _ready() -> void:
	name = "RainPuddles"
	z_index = -3
	z_as_relative = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false


func _process(delta: float) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var wo: WeatherOverlay = WeatherOverlay.ref
	if wo == null or (gs != null and (gs.is_indoor or gs.is_dark_cave or not gs.visual_quality_high)):
		visible = false
		return
	var rid: StringName = WorldLayout.id_from_path(gs.current_map) if gs != null else &""
	if rid == &"snow":
		visible = false
		return
	var wet: float = wo.get_wetness()
	if wet <= MIN_WETNESS:
		visible = false
		return
	visible = true
	_time += minf(delta, 0.05)
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var inv: Transform2D = vp.get_canvas_transform().affine_inverse()
	var vis: Rect2 = vp.get_visible_rect()
	var tl: Vector2 = inv * vis.position
	var br: Vector2 = inv * vis.end
	_visible_rect_world = Rect2(tl, br - tl).abs().grow(MARGIN)
	queue_redraw()


static func _cell_hash(cx: int, cy: int) -> int:
	var h: int = (cx * 73856093) ^ (cy * 19349663) ^ 0x5A17
	return absi(h)


## Mengembalikan true bila posisi dunia jatuh tepat di atas genangan hujan aktif (untuk percikan langkah T6).
static func is_puddle_at(world_pos: Vector2, wetness: float) -> bool:
	if wetness <= 0.12:
		return false
	var cx: int = int(floor(world_pos.x / CELL_SIZE))
	var cy: int = int(floor(world_pos.y / CELL_SIZE))
	var h: int = _cell_hash(cx, cy)
	if (h % 100) >= 34:
		return false
	var ox: float = 18.0 + float((h / 7) % 60)
	var oy: float = 18.0 + float((h / 61) % 60)
	var px: float = float(cx) * CELL_SIZE + ox
	var py: float = float(cy) * CELL_SIZE + oy
	var size_k: float = lerpf(0.50, 1.0, clampf(wetness, 0.0, 1.0))
	var half_w: float = maxf(3.0, roundf((5.0 + float((h / 251) % 5)) * size_k))
	var half_h: float = maxf(2.0, roundf(half_w * 0.38))
	var dx: float = (world_pos.x - px) / half_w
	var dy: float = (world_pos.y - py) / half_h
	return (dx * dx + dy * dy) <= 1.05


## Menggambar satu genangan pixel-art organik berbentuk stepped-pixel (bukan elips vektor).
func _draw_pixel_puddle(px: float, py: float, half_w: int, half_h: int,
		rim_col: Color, fill_col: Color, hi_col: Color, lobe_dx: int) -> void:
	# 1. Tepi tanah lembap (1 px melebar di sekeliling)
	for dy: int in range(-half_h - 1, half_h + 2):
		var t: float = absf(float(dy)) / float(maxi(1, half_h + 1))
		var span: int = maxi(2, int(roundf(float(half_w + 1) * sqrt(maxf(0.0, 1.0 - t * t * 0.85)))))
		var shift: int = lobe_dx if dy > 0 else 0
		draw_rect(Rect2(px - float(span) + float(shift), py + float(dy), float(span * 2), 1.0), rim_col)

	# 2. Permukaan air reflektif di dalam tepi lembap
	for dy: int in range(-half_h, half_h + 1):
		var t: float = absf(float(dy)) / float(maxi(1, half_h + 1))
		var span: int = maxi(1, int(roundf(float(half_w) * sqrt(maxf(0.0, 1.0 - t * t * 0.90)))))
		var shift: int = lobe_dx if dy > 0 else 0
		draw_rect(Rect2(px - float(span) + float(shift), py + float(dy), float(span * 2), 1.0), fill_col)

	# 3. Kilau langit pixel-art 1 px putus-putus di sisi atas genangan
	var hi_w: int = maxi(2, int(roundf(float(half_w) * 0.65)))
	draw_rect(Rect2(px - float(hi_w) * 0.5 - 1.0, py - float(maxi(1, half_h - 1)), float(hi_w), 1.0), hi_col)
	if half_w >= 6:
		draw_rect(Rect2(px + float(hi_w) * 0.5 + 1.0, py - float(maxi(0, half_h - 2)), 2.0, 1.0), hi_col)


## Cincin riak rintik hujan bergaya pixel-art (4 segmen piksel tajam).
func _draw_pixel_ripple(px: float, py: float, rx: int, ry: int, col: Color) -> void:
	if rx < 2:
		draw_rect(Rect2(px - 1.0, py, 2.0, 1.0), col)
		return
	var top_w: int = maxi(2, rx * 2 - 2)
	draw_rect(Rect2(px - float(top_w) * 0.5, py - float(ry), float(top_w), 1.0), col)
	draw_rect(Rect2(px - float(top_w) * 0.5, py + float(ry), float(top_w), 1.0), col)
	draw_rect(Rect2(px - float(rx), py - float(maxi(0, ry - 1)), 1.0, float(maxi(1, ry * 2 - 1))), col)
	draw_rect(Rect2(px + float(rx) - 1.0, py - float(maxi(0, ry - 1)), 1.0, float(maxi(1, ry * 2 - 1))), col)


func _draw() -> void:
	var wo: WeatherOverlay = WeatherOverlay.ref
	if wo == null:
		return
	var wet: float = clampf(wo.get_wetness(), 0.0, 1.0)
	if wet <= MIN_WETNESS:
		return
	var rain_i: float = clampf(wo.get_rain_intensity(), 0.0, 1.0)
	var gs: GameStateStore = GameStateStore.ref
	var night_k: float = NightLightFx.night_factor(gs.world_hour) if gs != null else 0.0

	var rim_col: Color = Color(0.14, 0.21, 0.30, 0.20 * wet).lerp(Color(0.07, 0.12, 0.20, 0.24 * wet), night_k)
	var fill_col: Color = Color(0.42, 0.58, 0.74, 0.28 * wet).lerp(Color(0.22, 0.34, 0.54, 0.32 * wet), night_k)
	var hi_col: Color = Color(0.84, 0.94, 1.0, 0.30 * wet).lerp(Color(0.64, 0.78, 0.96, 0.24 * wet), night_k)
	var ripple_col: Color = Color(0.88, 0.96, 1.0, 0.42 * wet * rain_i)

	var min_cx: int = int(floor(_visible_rect_world.position.x / CELL_SIZE))
	var max_cx: int = int(floor(_visible_rect_world.end.x / CELL_SIZE))
	var min_cy: int = int(floor(_visible_rect_world.position.y / CELL_SIZE))
	var max_cy: int = int(floor(_visible_rect_world.end.y / CELL_SIZE))

	for cy: int in range(min_cy, max_cy + 1):
		for cx: int in range(min_cx, max_cx + 1):
			var h: int = _cell_hash(cx, cy)
			if (h % 100) >= 34:
				continue
			var ox: float = 18.0 + float((h / 7) % 60)
			var oy: float = 18.0 + float((h / 61) % 60)
			var px: float = roundf(float(cx) * CELL_SIZE + ox - global_position.x)
			var py: float = roundf(float(cy) * CELL_SIZE + oy - global_position.y)
			var size_k: float = lerpf(0.50, 1.0, wet)
			var half_w: int = maxi(3, int(roundf((5.0 + float((h / 251) % 5)) * size_k)))
			var half_h: int = maxi(2, int(roundf(float(half_w) * 0.38)))
			var lobe_dx: int = ((h / 13) % 3) - 1

			_draw_pixel_puddle(px, py, half_w, half_h, rim_col, fill_col, hi_col, lobe_dx)

			if rain_i > 0.22:
				var phase: float = fmod(_time * 1.15 + float(h % 97) * 0.07, 1.8)
				if phase < 0.72:
					var rp: float = phase / 0.72
					var rrx: int = maxi(1, int(roundf(float(half_w) * (0.20 + rp * 0.65))))
					var rry: int = maxi(1, int(roundf(float(half_h) * (0.25 + rp * 0.65))))
					var ra: float = sin(rp * PI) * ripple_col.a
					_draw_pixel_ripple(px, py, rrx, rry, Color(ripple_col.r, ripple_col.g, ripple_col.b, ra))

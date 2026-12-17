class_name RainPuddles
extends Node2D
## Genangan air pixel-art organik bertambat di koordinat dunia (z_index = -3, di atas tanah dan di bawah bangunan/NPC).
## Digambar dari susunan kotak piksel bulat (tanpa elips vektor mulus) agar menyatu alami dengan seni piksel Lumina.

const CELL_SIZE: float = 96.0
const MARGIN: float = 36.0
const MIN_WETNESS: float = 0.02
const REDRAW_STEP: float = 0.05
const REDRAW_STEP_LOW: float = 0.10
const LAMP_REFLECT_RADIUS: float = 110.0
const LAMP_REFLECT_RADIUS_SQ: float = 12100.0
const MAX_STEP_RIPPLES: int = 8
const STEP_RIPPLE_LIFETIME: float = 0.58
const STEP_TRIGGER_DIST: float = 10.0

var _time: float = 0.0
var _wetness: float = 0.0
var _redraw_accum: float = 0.0
var _visible_rect_world: Rect2 = Rect2()
var _last_cell_bounds: Rect2i = Rect2i(2147483647, 2147483647, -1, -1)
var _last_wet_quant: int = -1
var _high_quality: bool = true
var _last_gs_high: bool = true
var _redraw_count: int = 0
var _sr_pos: PackedVector2Array = PackedVector2Array()
var _sr_age: PackedFloat32Array = PackedFloat32Array()
var _sr_seed: PackedInt32Array = PackedInt32Array()
var _sr_cursor: int = 0
var _sr_active_count: int = 0
var _last_player_pos: Vector2 = Vector2.INF
var _step_dist_accum: float = 0.0
var _needs_clear_redraw: bool = false
var _last_has_lamp_shimmer: bool = false
var _last_drawn_high_q: bool = true


func _ready() -> void:
	name = "RainPuddles"
	z_index = -3
	z_as_relative = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false
	_init_step_ripples()
	_last_gs_high = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_high_quality = _last_gs_high
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)


func _init_step_ripples() -> void:
	_sr_pos.resize(MAX_STEP_RIPPLES)
	_sr_age.resize(MAX_STEP_RIPPLES)
	_sr_seed.resize(MAX_STEP_RIPPLES)
	_sr_age.fill(-1.0)
	_sr_cursor = 0
	_sr_active_count = 0


func spawn_step_ripple(world_pos: Vector2) -> void:
	if _sr_age.size() != MAX_STEP_RIPPLES:
		_init_step_ripples()
	var was_inactive: bool = _sr_age[_sr_cursor] < 0.0
	_sr_pos[_sr_cursor] = world_pos
	_sr_age[_sr_cursor] = 0.0
	_sr_seed[_sr_cursor] = _cell_hash(int(floor(world_pos.x)), int(floor(world_pos.y)))
	_sr_cursor = (_sr_cursor + 1) % MAX_STEP_RIPPLES
	if was_inactive:
		_sr_active_count = mini(MAX_STEP_RIPPLES, _sr_active_count + 1)


func get_active_step_ripple_count() -> int:
	return _sr_active_count


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	if GameStateStore.ref != null:
		_last_gs_high = GameStateStore.ref.visual_quality_high


func _resolve_high_quality(gs: GameStateStore) -> bool:
	if gs != null and gs.visual_quality_high != _last_gs_high:
		_last_gs_high = gs.visual_quality_high
		_high_quality = _last_gs_high
	return _high_quality


func get_redraw_count() -> int:
	return _redraw_count


func _hide_puddles() -> void:
	if visible:
		visible = false
	_wetness = 0.0
	_last_wet_quant = -1
	_last_cell_bounds = Rect2i(2147483647, 2147483647, -1, -1)
	_last_player_pos = Vector2.INF
	_step_dist_accum = 0.0
	_needs_clear_redraw = false
	_last_has_lamp_shimmer = false
	if _sr_active_count > 0:
		_sr_age.fill(-1.0)
		_sr_active_count = 0


func _tick_step_ripples(delta: float, high_q: bool) -> void:
	var prev_active: int = _sr_active_count
	if not high_q:
		if _sr_active_count > 0:
			_sr_age.fill(-1.0)
			_sr_active_count = 0
			_needs_clear_redraw = true
		_last_player_pos = Vector2.INF
		_step_dist_accum = 0.0
		return
	if _sr_age.size() != MAX_STEP_RIPPLES:
		_init_step_ripples()
	var active_n: int = 0
	for i: int in MAX_STEP_RIPPLES:
		var age: float = _sr_age[i]
		if age >= 0.0:
			age += delta
			if age >= STEP_RIPPLE_LIFETIME:
				_sr_age[i] = -1.0
			else:
				_sr_age[i] = age
				active_n += 1
	_sr_active_count = active_n
	if SceneService.ref != null:
		var player: Node2D = SceneService.ref.get_current_player()
		if player != null and is_instance_valid(player):
			var p_pos: Vector2 = player.global_position
			if _last_player_pos.is_finite():
				var move_d: float = p_pos.distance_to(_last_player_pos)
				if move_d > 0.25 and move_d < 96.0:
					_step_dist_accum += move_d
					if _step_dist_accum >= STEP_TRIGGER_DIST:
						_step_dist_accum = 0.0
						if RainPuddles.is_puddle_at(p_pos, _wetness):
							spawn_step_ripple(p_pos)
				elif move_d >= 96.0:
					_step_dist_accum = 0.0
			_last_player_pos = p_pos
		else:
			_last_player_pos = Vector2.INF
	if prev_active > 0 and _sr_active_count == 0:
		_needs_clear_redraw = true


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	var gs: GameStateStore = GameStateStore.ref
	var wo: WeatherOverlay = WeatherOverlay.ref
	if wo == null or (gs != null and (gs.is_indoor or gs.is_dark_cave)):
		_hide_puddles()
		return
	var rid: StringName = WorldLayout.id_from_path(gs.current_map) if gs != null else &""
	if rid == &"snow":
		_hide_puddles()
		return
	var wet: float = wo.get_wetness()
	if wet <= MIN_WETNESS:
		_hide_puddles()
		return
	visible = true
	_wetness = wet
	_time = fmod(_time + delta, 3600.0)
	var high_q: bool = _resolve_high_quality(gs)
	_tick_step_ripples(delta, high_q)
	var step_interval: float = REDRAW_STEP if high_q else REDRAW_STEP_LOW
	_redraw_accum += delta
	if _redraw_accum < step_interval:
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
	var c_min_x: int = int(floor(_visible_rect_world.position.x / CELL_SIZE))
	var c_max_x: int = int(floor(_visible_rect_world.end.x / CELL_SIZE))
	var c_min_y: int = int(floor(_visible_rect_world.position.y / CELL_SIZE))
	var c_max_y: int = int(floor(_visible_rect_world.end.y / CELL_SIZE))
	var cur_bounds: Rect2i = Rect2i(c_min_x, c_min_y, c_max_x - c_min_x, c_max_y - c_min_y)
	var wet_q: int = int(roundf(_wetness * 25.0))
	var rain_i: float = clampf(wo.get_rain_intensity(), 0.0, 1.0)
	var night_k: float = NightLightFx.night_factor(gs.world_hour) if gs != null else 0.0
	var has_lamp_shimmer: bool = high_q and (night_k > 0.08 or rain_i > 0.25) and DayNightController.get_active_lamp_count() > 0
	var state_transition: bool = _needs_clear_redraw or (has_lamp_shimmer != _last_has_lamp_shimmer) or (high_q != _last_drawn_high_q)
	if not state_transition and rain_i <= 0.22 and cur_bounds == _last_cell_bounds and wet_q == _last_wet_quant and _sr_active_count == 0 and not has_lamp_shimmer:
		return
	_needs_clear_redraw = false
	_last_has_lamp_shimmer = has_lamp_shimmer
	_last_drawn_high_q = high_q
	_last_cell_bounds = cur_bounds
	_last_wet_quant = wet_q
	_redraw_count += 1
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


func _resolve_continent_terrain() -> ContinentTerrain:
	if SceneService.ref != null:
		var bw: BenuaWorld = SceneService.ref.get_benua_world()
		if bw != null and SceneService.ref.get_current_map() == bw:
			return bw.get_continent_terrain()
	var p: Node = get_parent()
	if p is BenuaWorld:
		return (p as BenuaWorld).get_continent_terrain()
	if p != null:
		var bw_child: BenuaWorld = p.get_node_or_null("BenuaWorld") as BenuaWorld
		if bw_child != null:
			return bw_child.get_continent_terrain()
	return null


## Pantulan cahaya lampu jalan/kristal bergoyang 1-px di tengah genangan hujan malam.
func _draw_lamp_reflection(px: float, py: float, half_w: int, half_h: int, lobe_dx: int,
		lamp_col: Color, strength: float, dir_x: float, seed_h: int, night_k: float) -> void:
	# Kompensasi CanvasModulate malam agar pendar amber-emas tetap hangat & terbaca.
	var boost: float = lerpf(1.0, 1.85, clampf(night_k, 0.0, 1.0))
	var glow_rim: Color = Color(lamp_col.r * boost, lamp_col.g * boost, lamp_col.b * boost, clampf(strength * 0.28, 0.0, 0.38))
	var rim_w: int = maxi(2, half_w - 1)
	draw_rect(Rect2(px - float(rim_w) + float(lobe_dx) * 0.5, py - float(maxi(0, half_h - 1)), float(rim_w * 2), float(maxi(1, half_h * 2 - 1))), glow_rim)
	var strip_col: Color = Color(lamp_col.r * boost, lamp_col.g * boost, lamp_col.b * boost, clampf(strength * 0.62, 0.0, 0.74))
	var core_col: Color = Color(
		minf(2.0, (lamp_col.r + 0.14) * boost),
		minf(2.0, (lamp_col.g + 0.16) * boost),
		minf(2.0, (lamp_col.b + 0.24) * boost),
		clampf(strength * 0.76, 0.0, 0.85)
	)
	var bias_x: float = roundf(dir_x * float(maxi(1, half_w / 3)))
	var max_dy: int = maxi(0, half_h - 1)
	for dy: int in range(-max_dy, max_dy + 1):
		var sway: float = roundf(sin(_time * 2.7 + float(seed_h % 47) * 0.19 + float(dy) * 1.45) * 1.1)
		var sw: int = maxi(2, int(roundf(float(half_w) * (0.72 - absf(float(dy)) * 0.20))))
		var sx: float = roundf(px - float(sw) * 0.5 + bias_x + sway + (float(lobe_dx) if dy > 0 else 0.0))
		draw_rect(Rect2(sx, py + float(dy), float(sw), 1.0), strip_col)
		if dy == 0 and sw >= 3:
			var cw: int = maxi(1, sw / 2)
			draw_rect(Rect2(roundf(sx + float(sw - cw) * 0.5), py, float(cw), 1.0), core_col)


func _draw() -> void:
	var wo: WeatherOverlay = WeatherOverlay.ref
	if wo == null:
		return
	var wet: float = clampf(wo.get_wetness(), 0.0, 1.0)
	if wet <= MIN_WETNESS:
		return
	var rain_i: float = clampf(wo.get_rain_intensity(), 0.0, 1.0)
	var gs: GameStateStore = GameStateStore.ref
	var high_q: bool = _resolve_high_quality(gs)
	var night_k: float = NightLightFx.night_factor(gs.world_hour) if gs != null else 0.0

	var rim_col: Color = Color(0.14, 0.21, 0.30, 0.20 * wet).lerp(Color(0.07, 0.12, 0.20, 0.24 * wet), night_k)
	var fill_col: Color = Color(0.42, 0.58, 0.74, 0.28 * wet).lerp(Color(0.22, 0.34, 0.54, 0.32 * wet), night_k)
	var hi_col: Color = Color(0.84, 0.94, 1.0, 0.30 * wet).lerp(Color(0.64, 0.78, 0.96, 0.24 * wet), night_k)
	var ripple_col: Color = Color(0.88, 0.96, 1.0, 0.42 * wet * rain_i)

	var lamp_pos: PackedVector2Array = DayNightController.get_active_lamp_positions()
	var lamp_col: PackedColorArray = DayNightController.get_active_lamp_colors()
	var lamp_en: PackedFloat32Array = DayNightController.get_active_lamp_energies()
	var lamp_count: int = lamp_pos.size()
	var do_lamp_refl: bool = high_q and (night_k > 0.08 or rain_i > 0.25) and lamp_count > 0

	var min_cx: int = int(floor(_visible_rect_world.position.x / CELL_SIZE))
	var max_cx: int = int(floor(_visible_rect_world.end.x / CELL_SIZE))
	var min_cy: int = int(floor(_visible_rect_world.position.y / CELL_SIZE))
	var max_cy: int = int(floor(_visible_rect_world.end.y / CELL_SIZE))
	var terrain: ContinentTerrain = _resolve_continent_terrain()

	for cy: int in range(min_cy, max_cy + 1):
		for cx: int in range(min_cx, max_cx + 1):
			var h: int = _cell_hash(cx, cy)
			if (h % 100) >= 34:
				continue
			var ox: float = 18.0 + float((h / 7) % 60)
			var oy: float = 18.0 + float((h / 61) % 60)
			var center: Vector2 = Vector2(float(cx) * CELL_SIZE + ox, float(cy) * CELL_SIZE + oy)
			if terrain != null and terrain.water_depth(center) > 0.05:
				continue
			var px: float = roundf(center.x - global_position.x)
			var py: float = roundf(center.y - global_position.y)
			var size_k: float = lerpf(0.50, 1.0, wet)
			var half_w: int = maxi(3, int(roundf((5.0 + float((h / 251) % 5)) * size_k)))
			var half_h: int = maxi(2, int(roundf(float(half_w) * 0.38)))
			var lobe_dx: int = ((h / 13) % 3) - 1

			_draw_pixel_puddle(px, py, half_w, half_h, rim_col, fill_col, hi_col, lobe_dx)

			if do_lamp_refl:
				var best_w: float = 0.0
				var best_c: Color = Color(1.0, 0.78, 0.38, 1.0)
				var best_dir_x: float = 0.0
				for li: int in lamp_count:
					var lp: Vector2 = lamp_pos[li]
					var dsq: float = center.distance_squared_to(lp)
					if dsq <= LAMP_REFLECT_RADIUS_SQ:
						var dk: float = 1.0 - sqrt(dsq) / LAMP_REFLECT_RADIUS
						var en_v: float = lamp_en[li] if li < lamp_en.size() else 0.7
						var w: float = dk * dk * clampf(en_v * 1.35, 0.35, 1.0)
						if w > best_w:
							best_w = w
							best_c = lamp_col[li] if li < lamp_col.size() else Color(1.0, 0.78, 0.38, 1.0)
							best_dir_x = clampf((lp.x - center.x) / LAMP_REFLECT_RADIUS, -1.0, 1.0)
				if best_w > 0.02:
					_draw_lamp_reflection(px, py, half_w, half_h, lobe_dx, best_c, best_w * wet, best_dir_x, h, night_k)

			if rain_i > 0.22:
				var phase: float = fmod(_time * 1.15 + float(h % 97) * 0.07, 1.8)
				if phase < 0.72:
					var rp: float = phase / 0.72
					var rrx: int = maxi(1, int(roundf(float(half_w) * (0.20 + rp * 0.65))))
					var rry: int = maxi(1, int(roundf(float(half_h) * (0.25 + rp * 0.65))))
					var ra: float = sin(rp * PI) * ripple_col.a
					_draw_pixel_ripple(px, py, rrx, rry, Color(ripple_col.r, ripple_col.g, ripple_col.b, ra))

	if _sr_active_count > 0:
		for si: int in MAX_STEP_RIPPLES:
			var age: float = _sr_age[si]
			if age < 0.0:
				continue
			var t: float = clampf(age / STEP_RIPPLE_LIFETIME, 0.0, 1.0)
			var inv_t: float = 1.0 - t
			var wp_s: Vector2 = _sr_pos[si]
			var spx: float = roundf(wp_s.x - global_position.x)
			var spy: float = roundf(wp_s.y - global_position.y)
			var base_col: Color = Color(0.92, 0.98, 1.0, 1.0)
			if do_lamp_refl:
				for li2: int in lamp_count:
					if wp_s.distance_squared_to(lamp_pos[li2]) <= LAMP_REFLECT_RADIUS_SQ:
						var lc2: Color = lamp_col[li2] if li2 < lamp_col.size() else Color(1.0, 0.82, 0.44, 1.0)
						base_col = base_col.lerp(lc2, 0.55)
						break
			var rx1: int = maxi(1, int(roundf(1.5 + t * 7.5)))
			var ry1: int = maxi(1, int(roundf(0.8 + t * 3.0)))
			var a1: float = inv_t * inv_t * 0.60 * wet
			_draw_pixel_ripple(spx, spy, rx1, ry1, Color(base_col.r, base_col.g, base_col.b, a1))
			if t > 0.16:
				var t2: float = (t - 0.16) / 0.84
				var rx2: int = maxi(1, int(roundf(1.0 + t2 * 4.5)))
				var ry2: int = maxi(1, int(roundf(0.5 + t2 * 1.8)))
				var a2: float = (1.0 - t2) * 0.45 * wet
				_draw_pixel_ripple(spx, spy, rx2, ry2, Color(base_col.r, base_col.g, base_col.b, a2))
			if t < 0.55:
				var st: float = t / 0.55
				var sh: int = _sr_seed[si]
				var drop_n: int = 2 + (sh % 2)
				var da: float = (1.0 - st) * 0.76 * wet
				var dcol: Color = Color(base_col.r, base_col.g, base_col.b, da)
				for di: int in drop_n:
					var d_sign: float = -1.0 if ((di + sh) % 2) == 0 else 1.0
					var spread_x: float = d_sign * (1.5 + st * (3.2 + float(di) * 1.3))
					var arc_y: float = -sin(st * PI) * (3.0 + float(di) * 1.2)
					draw_rect(Rect2(roundf(spx + spread_x), roundf(spy + arc_y), 1.0, 1.0), dcol)

class_name FootstepFx
extends Node2D
## Efek jejak kaki, kepulan debu langkah, percikan air, jejak pasir, daun gugur, kelopak bunga,
## dan serpihan jarum pinus pixel-art adaptif per bioma.
## Ringan (nol shader tambahan, pure pixel-snapped _draw(), otomatis queue_free saat selesai).

enum Kind { SNOW_PRINT, WATER_RIPPLE, DUST_PUFF, GRASS_FLECK, SAND_PRINT, LEAF_FLUTTER, PETAL_SCATTER }

const PRINT_FADE_REDRAW_STEP: float = 0.055 # ~18.2 FPS (rentang 15-20 FPS)
const PALETTE_AUTUMN_LEAF: Array[Color] = [
	Color(0.86, 0.44, 0.16, 0.95),
	Color(0.94, 0.72, 0.24, 0.95),
	Color(0.74, 0.28, 0.16, 0.92),
]
const PALETTE_PINE_NEEDLE: Array[Color] = [
	Color(0.24, 0.44, 0.30, 0.92),
	Color(0.38, 0.58, 0.40, 0.90),
	Color(0.52, 0.38, 0.22, 0.86),
]
const PALETTE_MEADOW_PETAL: Array[Color] = [
	Color(0.52, 0.80, 1.0, 0.94),
	Color(0.98, 0.64, 0.80, 0.94),
	Color(1.0, 0.94, 0.58, 0.92),
	Color(0.98, 0.99, 1.0, 0.90),
]

static var _shared_rng: RandomNumberGenerator = null

var _kind: int = Kind.DUST_PUFF
var _age: float = 0.0
var _max_life: float = 0.36
var _color_a: Color = Color(0.86, 0.78, 0.62, 0.55)
var _color_b: Color = Color(0.95, 0.90, 0.78, 0.65)
var _particles: Array[Dictionary] = []
var _is_vertical_step: bool = false
var _fade_redraw_acc: float = 0.0
var _initial_drawn: bool = false


static func _get_shared_rng() -> RandomNumberGenerator:
	if _shared_rng == null:
		_shared_rng = RandomNumberGenerator.new()
		_shared_rng.randomize()
	return _shared_rng


static func spawn_step(
	parent_node: Node,
	world_pos: Vector2,
	move_dir: Vector2,
	surface: StringName,
	is_running: bool,
	side_alt: bool,
	biome: StringName = &""
) -> void:
	if DisplayServer.get_name() == "headless" or parent_node == null:
		return
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	var dir_n: Vector2 = move_dir.normalized() if move_dir.length_squared() > 0.001 else Vector2.DOWN
	var perp: Vector2 = Vector2(-dir_n.y, dir_n.x) * (2.5 if side_alt else -2.5)
	var foot_pos: Vector2 = world_pos + perp + Vector2(0.0, -1.0)

	if surface == &"snow":
		var pr: FootstepFx = FootstepFx.new()
		pr.setup_snow_print(foot_pos, dir_n)
		parent_node.add_child(pr)
		if high and is_running:
			var sp: FootstepFx = FootstepFx.new()
			sp.setup_dust_puff(foot_pos, dir_n, Color(0.90, 0.95, 1.0, 0.58), Color(0.74, 0.84, 0.95, 0.45), 2, 1.0)
			parent_node.add_child(sp)
	elif surface == &"water" or surface == &"swamp" or (biome == &"wetland" and surface == &"grass"):
		var is_swamp: bool = surface == &"swamp" or biome == &"wetland"
		var wp: FootstepFx = FootstepFx.new()
		var col_main: Color = Color(0.68, 0.82, 0.58, 0.58) if is_swamp else Color(0.84, 0.96, 0.98, 0.62)
		var col_drop: Color = Color(0.82, 0.92, 0.70, 0.74) if is_swamp else Color(0.96, 1.0, 1.0, 0.80)
		wp.setup_water_ripple(world_pos + Vector2(0.0, -1.0), col_main, col_drop)
		parent_node.add_child(wp)
	elif surface == &"sand":
		# Jejak kaki halus di pasir pantai yang memudar alami + kepulan pasir tipis saat lari
		var sp_print: FootstepFx = FootstepFx.new()
		sp_print.setup_sand_print(foot_pos, dir_n)
		parent_node.add_child(sp_print)
		if high and is_running:
			var sd: FootstepFx = FootstepFx.new()
			sd.setup_dust_puff(foot_pos, dir_n, Color(0.93, 0.85, 0.64, 0.56), Color(0.99, 0.94, 0.78, 0.66), 3, 1.12)
			parent_node.add_child(sd)
	elif surface == &"dirt":
		if biome == &"autumn_woods" and high:
			var lf_d: FootstepFx = FootstepFx.new()
			lf_d.setup_leaf_flutter(foot_pos, dir_n, &"autumn_woods", is_running)
			parent_node.add_child(lf_d)
		if not high and not is_running:
			return
		var col_a: Color = Color(0.88, 0.76, 0.50, 0.54) if biome == &"golden_steppe" else Color(0.84, 0.73, 0.54, 0.52)
		var col_b: Color = Color(0.98, 0.90, 0.68, 0.64) if biome == &"golden_steppe" else Color(0.95, 0.88, 0.74, 0.60)
		var cnt: int = 3 if is_running else 2
		var scale_k: float = 1.15 if is_running else 0.85
		var dp: FootstepFx = FootstepFx.new()
		dp.setup_dust_puff(foot_pos, dir_n, col_a, col_b, cnt, scale_k)
		parent_node.add_child(dp)
	elif surface == &"grass":
		if not high:
			return
		match biome:
			&"autumn_woods":
				var lf: FootstepFx = FootstepFx.new()
				lf.setup_leaf_flutter(foot_pos, dir_n, &"autumn_woods", is_running)
				parent_node.add_child(lf)
			&"flower_meadow":
				var pt: FootstepFx = FootstepFx.new()
				pt.setup_petal_scatter(foot_pos, dir_n, is_running)
				parent_node.add_child(pt)
			&"pine_highlands":
				var pn: FootstepFx = FootstepFx.new()
				pn.setup_leaf_flutter(foot_pos, dir_n, &"pine_highlands", is_running)
				parent_node.add_child(pn)
			&"golden_steppe":
				var gs_fx: FootstepFx = FootstepFx.new()
				gs_fx.setup_grass_fleck(foot_pos, dir_n, is_running, Color(0.76, 0.64, 0.24, 0.88), Color(0.95, 0.84, 0.38, 0.92))
				parent_node.add_child(gs_fx)
				if is_running:
					var sd2: FootstepFx = FootstepFx.new()
					sd2.setup_dust_puff(foot_pos, dir_n, Color(0.88, 0.78, 0.52, 0.44), Color(0.98, 0.90, 0.68, 0.52), 2, 0.95)
					parent_node.add_child(sd2)
			_:
				var gf: FootstepFx = FootstepFx.new()
				gf.setup_grass_fleck(foot_pos, dir_n, is_running)
				parent_node.add_child(gf)
	elif surface == &"stone" and is_running and high:
		var st: FootstepFx = FootstepFx.new()
		st.setup_dust_puff(foot_pos, dir_n, Color(0.82, 0.81, 0.76, 0.36), Color(0.94, 0.93, 0.89, 0.44), 2, 0.85)
		parent_node.add_child(st)


static func spawn_dash_burst(parent_node: Node, world_pos: Vector2, move_dir: Vector2, surface: StringName, biome: StringName = &"") -> void:
	if DisplayServer.get_name() == "headless" or parent_node == null:
		return
	var dir_n: Vector2 = move_dir.normalized() if move_dir.length_squared() > 0.001 else Vector2.DOWN
	var base_pos: Vector2 = world_pos + Vector2(0.0, -2.0)
	if surface == &"water" or surface == &"swamp" or (biome == &"wetland" and surface == &"grass"):
		var wp: FootstepFx = FootstepFx.new()
		var cm: Color = Color(0.86, 0.97, 1.0, 0.74) if surface == &"water" else Color(0.76, 0.88, 0.66, 0.66)
		wp.setup_water_ripple(base_pos, cm, Color(1.0, 1.0, 1.0, 0.88))
		parent_node.add_child(wp)
		return
	if biome == &"autumn_woods" and surface in [&"grass", &"dirt"]:
		var lf: FootstepFx = FootstepFx.new()
		lf.setup_leaf_flutter(base_pos, dir_n, &"autumn_woods", true)
		parent_node.add_child(lf)
	elif biome == &"flower_meadow" and surface == &"grass":
		var pt: FootstepFx = FootstepFx.new()
		pt.setup_petal_scatter(base_pos, dir_n, true)
		parent_node.add_child(pt)
	elif biome == &"pine_highlands" and surface in [&"grass", &"dirt"]:
		var pn: FootstepFx = FootstepFx.new()
		pn.setup_leaf_flutter(base_pos, dir_n, &"pine_highlands", true)
		parent_node.add_child(pn)

	var ca: Color = Color(0.86, 0.76, 0.58, 0.65)
	var cb: Color = Color(0.96, 0.91, 0.78, 0.74)
	match surface:
		&"snow":
			ca = Color(0.86, 0.94, 1.0, 0.72)
			cb = Color(1.0, 1.0, 1.0, 0.86)
		&"stone", &"wood":
			ca = Color(0.84, 0.82, 0.78, 0.52)
			cb = Color(0.96, 0.95, 0.92, 0.62)
		&"grass":
			if biome == &"golden_steppe":
				ca = Color(0.84, 0.72, 0.34, 0.66)
				cb = Color(0.98, 0.88, 0.52, 0.74)
			elif biome == &"autumn_woods":
				ca = Color(0.82, 0.46, 0.18, 0.64)
				cb = Color(0.95, 0.72, 0.32, 0.72)
			else:
				ca = Color(0.62, 0.80, 0.44, 0.62)
				cb = Color(0.86, 0.92, 0.68, 0.70)
		&"sand":
			ca = Color(0.94, 0.86, 0.64, 0.66)
			cb = Color(1.0, 0.96, 0.80, 0.76)
	var dp: FootstepFx = FootstepFx.new()
	dp.setup_dust_puff(base_pos, dir_n, ca, cb, 4, 1.35)
	parent_node.add_child(dp)


func setup_snow_print(world_pos: Vector2, move_dir: Vector2) -> void:
	_kind = Kind.SNOW_PRINT
	_max_life = 2.6
	_is_vertical_step = absf(move_dir.y) >= absf(move_dir.x)
	_fade_redraw_acc = 0.0
	_initial_drawn = false
	top_level = true
	z_index = -5
	global_position = Vector2(roundf(world_pos.x), roundf(world_pos.y))
	queue_redraw()


func setup_sand_print(world_pos: Vector2, move_dir: Vector2) -> void:
	_kind = Kind.SAND_PRINT
	_max_life = 2.4
	_is_vertical_step = absf(move_dir.y) >= absf(move_dir.x)
	_fade_redraw_acc = 0.0
	_initial_drawn = false
	top_level = true
	z_index = -5
	global_position = Vector2(roundf(world_pos.x), roundf(world_pos.y))
	queue_redraw()


func setup_leaf_flutter(world_pos: Vector2, move_dir: Vector2, biome: StringName, is_running: bool) -> void:
	_kind = Kind.LEAF_FLUTTER
	_max_life = 0.58 if is_running else 0.46
	top_level = true
	z_index = -3
	global_position = Vector2(roundf(world_pos.x), roundf(world_pos.y))
	var rng: RandomNumberGenerator = _get_shared_rng()
	_particles.clear()
	var palette: Array[Color] = PALETTE_PINE_NEEDLE if biome == &"pine_highlands" else PALETTE_AUTUMN_LEAF
	var cnt: int = 4 if is_running else 2
	for i: int in cnt:
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		_particles.append({
			"x": rng.randf_range(-2.5, 2.5),
			"y": rng.randf_range(-1.5, 1.0),
			"vx": -move_dir.x * rng.randf_range(5.0, 11.0) + side * rng.randf_range(7.0, 15.0),
			"vy": -rng.randf_range(12.0, 22.0) * (1.2 if is_running else 0.95),
			"ph": rng.randf_range(0.0, TAU),
			"col": palette[i % palette.size()],
			"is_pine": biome == &"pine_highlands",
		})


func setup_petal_scatter(world_pos: Vector2, move_dir: Vector2, is_running: bool) -> void:
	_kind = Kind.PETAL_SCATTER
	_max_life = 0.62 if is_running else 0.48
	top_level = true
	z_index = -3
	global_position = Vector2(roundf(world_pos.x), roundf(world_pos.y))
	var rng: RandomNumberGenerator = _get_shared_rng()
	_particles.clear()
	var cnt: int = 4 if is_running else 2
	for i: int in cnt:
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		_particles.append({
			"x": rng.randf_range(-2.5, 2.5),
			"y": rng.randf_range(-1.5, 1.0),
			"vx": -move_dir.x * rng.randf_range(4.0, 9.0) + side * rng.randf_range(6.0, 14.0),
			"vy": -rng.randf_range(11.0, 19.0) * (1.18 if is_running else 0.92),
			"ph": rng.randf_range(0.0, TAU),
			"col": PALETTE_MEADOW_PETAL[rng.randi_range(0, PALETTE_MEADOW_PETAL.size() - 1)],
		})


func setup_water_ripple(world_pos: Vector2, ring_col: Color, drop_col: Color) -> void:
	_kind = Kind.WATER_RIPPLE
	_max_life = 0.46
	_color_a = ring_col
	_color_b = drop_col
	top_level = true
	z_index = -5
	global_position = Vector2(roundf(world_pos.x), roundf(world_pos.y))
	var rng: RandomNumberGenerator = _get_shared_rng()
	_particles.clear()
	for i: int in 3:
		var side: float = -1.0 if i == 0 else (1.0 if i == 1 else rng.randf_range(-0.5, 0.5))
		_particles.append({
			"vx": side * rng.randf_range(7.0, 14.0),
			"vy": -rng.randf_range(13.0, 21.0),
		})


func setup_dust_puff(world_pos: Vector2, move_dir: Vector2, col_a: Color, col_b: Color, count: int, power: float) -> void:
	_kind = Kind.DUST_PUFF
	_max_life = 0.36 * clampf(power, 0.85, 1.3)
	_color_a = col_a
	_color_b = col_b
	top_level = true
	z_index = -4
	global_position = Vector2(roundf(world_pos.x), roundf(world_pos.y))
	var rng: RandomNumberGenerator = _get_shared_rng()
	_particles.clear()
	for i: int in count:
		var spread: Vector2 = Vector2(rng.randf_range(-3.5, 3.5), rng.randf_range(-2.0, 1.5))
		var back_v: Vector2 = (-move_dir * rng.randf_range(8.0, 16.0) + Vector2(rng.randf_range(-5.0, 5.0), -rng.randf_range(4.0, 10.0))) * power
		_particles.append({
			"x": spread.x,
			"y": spread.y,
			"vx": back_v.x,
			"vy": back_v.y,
			"sz": 3.0 if (i == 0 and power >= 1.0) else 2.0,
			"bright": (i % 2) == 0,
		})


func setup_grass_fleck(
	world_pos: Vector2,
	move_dir: Vector2,
	is_running: bool,
	col_a: Color = Color(0.45, 0.72, 0.25, 0.85),
	col_b: Color = Color(0.68, 0.86, 0.36, 0.90)
) -> void:
	_kind = Kind.GRASS_FLECK
	_max_life = 0.32
	_color_a = col_a
	_color_b = col_b
	top_level = true
	z_index = -4
	global_position = Vector2(roundf(world_pos.x), roundf(world_pos.y))
	var rng: RandomNumberGenerator = _get_shared_rng()
	_particles.clear()
	var cnt: int = 3 if is_running else 2
	for i: int in cnt:
		var sx: float = -1.0 if (i % 2) == 0 else 1.0
		_particles.append({
			"x": rng.randf_range(-2.0, 2.0),
			"y": rng.randf_range(-1.0, 1.0),
			"vx": -move_dir.x * 6.0 + sx * rng.randf_range(6.0, 12.0),
			"vy": -rng.randf_range(12.0, 20.0),
			"bright": (i % 2) == 1,
		})


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_age += delta
	if _age >= _max_life:
		queue_free()
		return
	if _kind == Kind.SNOW_PRINT or _kind == Kind.SAND_PRINT:
		var p_step: float = _age / maxf(0.01, _max_life)
		if p_step < 0.52:
			if not _initial_drawn:
				_initial_drawn = true
				queue_redraw()
			return
		_fade_redraw_acc += delta
		if _fade_redraw_acc < PRINT_FADE_REDRAW_STEP:
			return
		_fade_redraw_acc = 0.0
	queue_redraw()


func _draw() -> void:
	_initial_drawn = true
	var p: float = clampf(_age / maxf(0.01, _max_life), 0.0, 1.0)
	match _kind:
		Kind.SNOW_PRINT:
			var a: float = 1.0 if p < 0.55 else clampf(1.0 - (p - 0.55) / 0.45, 0.0, 1.0)
			var w: float = 3.0 if _is_vertical_step else 4.0
			var h: float = 4.0 if _is_vertical_step else 3.0
			var ox: float = -floorf(w * 0.5)
			var oy: float = -floorf(h * 0.5)
			draw_rect(Rect2(ox - 1.0, oy - 1.0, w + 1.0, 1.0), Color(0.98, 1.0, 1.0, 0.58 * a))
			draw_rect(Rect2(ox, oy, w, h), Color(0.46, 0.62, 0.82, 0.68 * a))
			draw_rect(Rect2(ox, oy + h - 1.0, w, 1.0), Color(0.36, 0.50, 0.72, 0.50 * a))
		Kind.SAND_PRINT:
			var a_s: float = 1.0 if p < 0.52 else clampf(1.0 - (p - 0.52) / 0.48, 0.0, 1.0)
			var ws: float = 3.0 if _is_vertical_step else 4.0
			var hs: float = 4.0 if _is_vertical_step else 3.0
			var oxs: float = -floorf(ws * 0.5)
			var oys: float = -floorf(hs * 0.5)
			# Bibir pasir terang tipis + cekungan pasir hangat kontras lembut
			draw_rect(Rect2(oxs - 1.0, oys - 1.0, ws + 1.0, 1.0), Color(0.98, 0.93, 0.74, 0.42 * a_s))
			draw_rect(Rect2(oxs, oys, ws, hs), Color(0.68, 0.56, 0.36, 0.46 * a_s))
			draw_rect(Rect2(oxs, oys + hs - 1.0, ws, 1.0), Color(0.56, 0.44, 0.28, 0.36 * a_s))
		Kind.LEAF_FLUTTER:
			var a_l: float = 1.0 - p * p
			for pt: Dictionary in _particles:
				var sway: float = sin(_age * 11.0 + float(pt["ph"])) * 2.2
				var px: float = roundf(float(pt["x"]) + float(pt["vx"]) * _age * (1.0 - 0.35 * p) + sway)
				var py: float = roundf(float(pt["y"]) + float(pt["vy"]) * _age + 36.0 * _age * _age)
				var c: Color = pt["col"] as Color
				var col: Color = Color(c.r, c.g, c.b, c.a * a_l)
				if bool(pt.get("is_pine", false)):
					draw_rect(Rect2(px, py, 2.0, 1.0), col)
				else:
					draw_rect(Rect2(px, py, 2.0, 1.0), col)
					if p < 0.65:
						draw_rect(Rect2(px + 1.0, py + 1.0, 1.0, 1.0), Color(c.r * 0.75, c.g * 0.75, c.b * 0.75, col.a))
		Kind.PETAL_SCATTER:
			var a_p: float = 1.0 - p * p
			for pt: Dictionary in _particles:
				var sway: float = sin(_age * 9.5 + float(pt["ph"])) * 2.8
				var px: float = roundf(float(pt["x"]) + float(pt["vx"]) * _age * (1.0 - 0.30 * p) + sway)
				var py: float = roundf(float(pt["y"]) + float(pt["vy"]) * _age + 24.0 * _age * _age)
				var c: Color = pt["col"] as Color
				draw_rect(Rect2(px, py, 2.0 if p < 0.55 else 1.0, 1.0), Color(c.r, c.g, c.b, c.a * a_p))
		Kind.WATER_RIPPLE:
			var a_r: float = sin(p * PI) * _color_a.a
			var rx: float = 2.5 + p * 5.2
			var ry: float = 1.3 + p * 2.8
			_draw_pixel_ellipse(rx, ry, Color(_color_a.r, _color_a.g, _color_a.b, a_r))
			if p > 0.25:
				var p2: float = (p - 0.25) / 0.75
				var rx2: float = 1.5 + p2 * 3.0
				var ry2: float = 0.8 + p2 * 1.6
				_draw_pixel_ellipse(rx2, ry2, Color(_color_b.r, _color_b.g, _color_b.b, (1.0 - p2) * 0.45))
			if p < 0.72:
				var da: float = (1.0 - p / 0.72) * _color_b.a
				var dcol: Color = Color(_color_b.r, _color_b.g, _color_b.b, da)
				for pt: Dictionary in _particles:
					var px: float = roundf(float(pt["vx"]) * _age)
					var py: float = roundf(float(pt["vy"]) * _age + 48.0 * _age * _age)
					draw_rect(Rect2(px, py, 1.0, 1.0), dcol)
		Kind.DUST_PUFF:
			var a_d: float = (1.0 - p * p)
			for pt: Dictionary in _particles:
				var drag: float = 1.0 - 0.45 * p
				var px: float = roundf(float(pt["x"]) + float(pt["vx"]) * _age * drag)
				var py: float = roundf(float(pt["y"]) + float(pt["vy"]) * _age * drag)
				var base_sz: float = float(pt["sz"])
				var sz: float = maxf(1.0, roundf(base_sz * (1.0 - p * 0.65)))
				var c: Color = _color_b if bool(pt["bright"]) else _color_a
				draw_rect(Rect2(px, py, sz, maxf(1.0, sz - (1.0 if sz >= 3.0 else 0.0))), Color(c.r, c.g, c.b, c.a * a_d))
		Kind.GRASS_FLECK:
			var a_g: float = 1.0 - p
			for pt: Dictionary in _particles:
				var px: float = roundf(float(pt["x"]) + float(pt["vx"]) * _age)
				var py: float = roundf(float(pt["y"]) + float(pt["vy"]) * _age + 56.0 * _age * _age)
				var c: Color = _color_b if bool(pt["bright"]) else _color_a
				var col: Color = Color(c.r, c.g, c.b, c.a * a_g)
				draw_rect(Rect2(px, py, 2.0 if p < 0.5 else 1.0, 1.0), col)


func _draw_pixel_ellipse(rx: float, ry: float, col: Color) -> void:
	if col.a <= 0.02:
		return
	var steps: int = maxi(12, int(roundf((rx + ry) * 3.5)))
	var prev: Vector2i = Vector2i(9999, 9999)
	for i: int in range(steps):
		var ang: float = TAU * float(i) / float(steps)
		var pt: Vector2i = Vector2i(int(roundf(cos(ang) * rx)), int(roundf(sin(ang) * ry)))
		if pt != prev:
			draw_rect(Rect2(float(pt.x), float(pt.y), 1.0, 1.0), col)
			prev = pt

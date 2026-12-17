class_name ExplorationJuiceFx
extends Node2D
## Modul Game Juice & VFX Eksplorasi Piksel Murni (100% Nearest-Pixel, 480x270):
## 1) spawn_chest_reveal       - Pilar cahaya emas + ikon hadiah nyata melayang & kilau bintang
## 2) spawn_mining_burst       - Kilat pahat + serpihan batu/kristal + parabola bongkahan ore/shard
## 3) spawn_fishing_catch_arc  - Ikan piksel melompat (sesuai tint AnglerDatabase + aura Arwana Lumina) & curio
## 4) spawn_water_splash       - Cipratan air piksel murni (tanpa CPUParticles2D)
## 5) spawn_shrine_blessing    - Pilar berkah emas-cyan + cincin rune piksel 1-px + butiran cahaya naik
## Semua geometri memakai koordinat bulat & garis/elips 1-px tanpa anti-aliasing; otomatis `queue_free()`.

enum FxMode {
	CHEST_REVEAL,
	MINING_BURST,
	FISHING_CATCH,
	WATER_SPLASH,
	SHRINE_BLESSING,
	TREE_CHOP,
}

const OUTLINE: Color = Color(0.10, 0.07, 0.08, 0.96)
const GOLD_HI: Color = Color(1.0, 0.96, 0.68, 1.0)
const GOLD_MID: Color = Color(1.0, 0.82, 0.28, 1.0)
const GOLD_DEEP: Color = Color(0.84, 0.56, 0.14, 1.0)
const CYAN_HI: Color = Color(0.86, 0.99, 1.0, 1.0)
const CYAN_MID: Color = Color(0.42, 0.86, 1.0, 1.0)
const WATER_HI: Color = Color(0.92, 0.98, 1.0, 0.96)
const WATER_MID: Color = Color(0.44, 0.82, 0.98, 0.92)
const WATER_COLORS: Array[Color] = [
	Color(0.92, 0.98, 1.0, 0.96),
	Color(0.44, 0.82, 0.98, 0.92),
]
const FISH_LEGEND_COLORS: Array[Color] = [
	Color(1.0, 0.96, 0.68, 1.0),
	Color(1.0, 0.82, 0.28, 1.0),
	Color(0.92, 0.98, 1.0, 0.96),
	Color(0.44, 0.82, 0.98, 0.92),
]
const ROCK_COLORS: Array[Color] = [
	Color(0.76, 0.72, 0.66, 1.0),
	Color(0.56, 0.53, 0.50, 1.0),
	Color(0.38, 0.36, 0.36, 1.0),
	Color(0.96, 0.80, 0.36, 1.0),
]
const CRYSTAL_COLORS: Array[Color] = [
	Color(0.92, 1.0, 1.0, 1.0),
	Color(0.52, 0.92, 1.0, 1.0),
	Color(0.36, 0.68, 0.96, 1.0),
	Color(0.78, 0.62, 1.0, 1.0),
]
const CHEST_COLORS: Array[Color] = [
	Color(1.0, 0.98, 0.82, 1.0),
	Color(1.0, 0.86, 0.34, 1.0),
	Color(0.96, 0.68, 0.18, 1.0),
]
const SHRINE_COLORS: Array[Color] = [
	Color(1.0, 0.96, 0.72, 1.0),
	Color(0.74, 0.98, 1.0, 1.0),
	Color(1.0, 0.84, 0.38, 1.0),
]
const WOOD_CHIP_COLORS: Array[Color] = [
	Color(0.92, 0.80, 0.56, 1.0),
	Color(0.80, 0.60, 0.34, 1.0),
	Color(0.54, 0.36, 0.22, 1.0),
	Color(0.98, 0.90, 0.68, 1.0),
]
const TREE_DUST_COLORS: Array[Color] = [
	Color(0.84, 0.78, 0.64, 0.92),
	Color(0.68, 0.62, 0.48, 0.85),
]

static var _icon_cache: Dictionary = {}

var mode: FxMode = FxMode.WATER_SPLASH:
	set(value):
		mode = value
		_apply_mode_material()
var elapsed: float = 0.0
var duration: float = 0.60

var _icon_tex: Texture2D = null
var _secondary_tex: Texture2D = null
var _has_gold_badge: bool = false
var _vein_kind: String = "ore":
	set(value):
		_vein_kind = value
		_apply_mode_material()
var _is_final: bool = false
var _is_legendary: bool = false
var _fish_tint: Color = Color(0.58, 0.88, 1.0, 1.0)
var _curio_kind: StringName = &""
var _target_local: Vector2 = Vector2.ZERO
var _tree_variant: String = "big"
var _hit_dir_x: float = 1.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Pool partikel piksel ringan (nol alokasi node per frame)
var _p_pos: PackedVector2Array = PackedVector2Array()
var _p_vel: PackedVector2Array = PackedVector2Array()
var _p_grav: PackedFloat32Array = PackedFloat32Array()
var _p_life: PackedFloat32Array = PackedFloat32Array()
var _p_max: PackedFloat32Array = PackedFloat32Array()
var _p_size: PackedFloat32Array = PackedFloat32Array()
var _p_col: PackedColorArray = PackedColorArray()


static func resolve_item_icon(item_id: StringName) -> Texture2D:
	var key: String = String(item_id).strip_edges()
	if _icon_cache.has(key):
		return _icon_cache[key] as Texture2D
	var candidates: Array[String] = []
	if not key.is_empty():
		candidates.append("res://assets/art/ui/ic_item_%s.png" % key)
		candidates.append("res://assets/art/ui/ic_wpn_%s.png" % key)
		candidates.append("res://assets/art/ui/ic_arm_%s.png" % key)
		candidates.append("res://assets/art/ui/ic_charm_%s.png" % key)
		candidates.append("res://assets/art/ui/ic_%s.png" % key)
	candidates.append("res://assets/art/ui/ic_coin.png")
	var found: Texture2D = null
	for p: String in candidates:
		if ResourceLoader.exists(p):
			found = ResourceLoader.load(p) as Texture2D
			if found != null:
				break
	_icon_cache[key] = found
	return found


static func draw_pixel_ellipse(canvas: CanvasItem, center: Vector2, rx: float, ry: float, col: Color, segments: int = 24) -> void:
	if rx <= 0.4 or ry <= 0.4 or col.a <= 0.01:
		return
	var prev: Vector2i = Vector2i(-99999, -99999)
	var segs: int = maxi(8, segments)
	for i: int in segs:
		var ang: float = (float(i) / float(segs)) * TAU
		var px: int = int(roundf(center.x + cos(ang) * rx))
		var py: int = int(roundf(center.y + sin(ang) * ry))
		var cur: Vector2i = Vector2i(px, py)
		if cur != prev:
			canvas.draw_rect(Rect2(float(px), float(py), 1.0, 1.0), col)
			prev = cur


static func draw_pixel_filled_ellipse(canvas: CanvasItem, center: Vector2, rx: float, ry: float, col: Color) -> void:
	if rx <= 0.5 or ry <= 0.5 or col.a <= 0.01:
		return
	var cx: float = roundf(center.x)
	var cy: float = roundf(center.y)
	var iry: int = int(ceilf(ry))
	for dy: int in range(-iry, iry + 1):
		var yn: float = float(dy) / maxf(0.5, ry)
		var sq: float = 1.0 - yn * yn
		if sq <= 0.0:
			continue
		var hw: float = floorf(rx * sqrt(sq))
		if hw >= 0.0:
			canvas.draw_rect(Rect2(cx - hw, cy + float(dy), hw * 2.0 + 1.0, 1.0), col)


static func draw_pixel_line(canvas: CanvasItem, a: Vector2, b: Vector2, col: Color) -> void:
	if col.a <= 0.01:
		return
	var x0: int = int(roundf(a.x))
	var y0: int = int(roundf(a.y))
	var x1: int = int(roundf(b.x))
	var y1: int = int(roundf(b.y))
	var dx: int = absi(x1 - x0)
	var dy: int = -absi(y1 - y0)
	var sx: int = 1 if x0 < x1 else -1
	var sy: int = 1 if y0 < y1 else -1
	var err: int = dx + dy
	var guard: int = 0
	while guard < 240:
		canvas.draw_rect(Rect2(float(x0), float(y0), 1.0, 1.0), col)
		if x0 == x1 and y0 == y1:
			break
		var e2: int = 2 * err
		if e2 >= dy:
			err += dy
			x0 += sx
		if e2 <= dx:
			err += dx
			y0 += sy
		guard += 1


static func draw_pixel_star(canvas: CanvasItem, center: Vector2, arm: int, col: Color, core_col: Color = Color.WHITE) -> void:
	if arm <= 0 or col.a <= 0.01:
		return
	var cx: float = roundf(center.x)
	var cy: float = roundf(center.y)
	var fa: float = float(arm)
	canvas.draw_rect(Rect2(cx - fa, cy, fa * 2.0 + 1.0, 1.0), col)
	canvas.draw_rect(Rect2(cx, cy - fa, 1.0, fa * 2.0 + 1.0), col)
	if arm >= 2:
		canvas.draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), Color(col.r, col.g, col.b, col.a * 0.55))
	canvas.draw_rect(Rect2(cx, cy, 1.0, 1.0), Color(core_col.r, core_col.g, core_col.b, col.a))


static func draw_pixel_fish(
	canvas: CanvasItem,
	center: Vector2,
	flip_x: float,
	tilt: float,
	tint: Color,
	is_legendary: bool
) -> void:
	var body_hi: Color = tint.lightened(0.28)
	var body_mid: Color = tint
	var body_dark: Color = tint.darkened(0.32)
	var fin_col: Color = GOLD_HI if is_legendary else tint.lightened(0.40)
	canvas.draw_set_transform(Vector2(roundf(center.x), roundf(center.y)), tilt, Vector2(flip_x, 1.0))
	if is_legendary:
		# Arwana Lumina - tubuh panjang berkilau emas dengan sirip punggung elegan
		canvas.draw_rect(Rect2(-8.0, -3.0, 4.0, 6.0), OUTLINE)
		canvas.draw_rect(Rect2(-5.0, -4.0, 11.0, 8.0), OUTLINE)
		canvas.draw_rect(Rect2(5.0, -2.0, 3.0, 4.0), OUTLINE)
		# Ekor bercabang
		canvas.draw_rect(Rect2(-7.0, -2.0, 2.0, 4.0), body_dark)
		canvas.draw_rect(Rect2(-7.0, -2.0, 1.0, 1.0), fin_col)
		canvas.draw_rect(Rect2(-7.0, 1.0, 1.0, 1.0), fin_col)
		# Badan emas + kilau punggung
		canvas.draw_rect(Rect2(-4.0, -3.0, 9.0, 6.0), body_mid)
		canvas.draw_rect(Rect2(-3.0, -3.0, 7.0, 2.0), body_hi)
		canvas.draw_rect(Rect2(-2.0, 1.0, 6.0, 2.0), body_dark)
		canvas.draw_rect(Rect2(5.0, -1.0, 2.0, 2.0), body_hi)
		# Sirip & mata
		canvas.draw_rect(Rect2(-2.0, -4.0, 5.0, 1.0), fin_col)
		canvas.draw_rect(Rect2(0.0, 3.0, 3.0, 1.0), fin_col)
		canvas.draw_rect(Rect2(4.0, -1.0, 1.0, 1.0), OUTLINE)
		canvas.draw_rect(Rect2(3.0, -2.0, 1.0, 1.0), Color.WHITE)
	else:
		# Ikan piksel klasik regional (11x7 px)
		canvas.draw_rect(Rect2(-6.0, -3.0, 3.0, 6.0), OUTLINE)
		canvas.draw_rect(Rect2(-4.0, -4.0, 9.0, 8.0), OUTLINE)
		canvas.draw_rect(Rect2(4.0, -2.0, 2.0, 4.0), OUTLINE)
		canvas.draw_rect(Rect2(-5.0, -2.0, 2.0, 4.0), body_dark)
		canvas.draw_rect(Rect2(-3.0, -3.0, 7.0, 6.0), body_mid)
		canvas.draw_rect(Rect2(-2.0, -3.0, 5.0, 2.0), body_hi)
		canvas.draw_rect(Rect2(-1.0, 1.0, 4.0, 2.0), body_dark)
		canvas.draw_rect(Rect2(4.0, -1.0, 1.0, 2.0), body_mid)
		canvas.draw_rect(Rect2(-1.0, -4.0, 3.0, 1.0), fin_col)
		canvas.draw_rect(Rect2(2.0, -1.0, 1.0, 1.0), OUTLINE)
		canvas.draw_rect(Rect2(2.0, -2.0, 1.0, 1.0), Color.WHITE)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func spawn_chest_reveal(
	parent: Node,
	world_pos: Vector2,
	item_id: StringName,
	reward_gold: int = 0
) -> ExplorationJuiceFx:
	if parent == null:
		return null
	var fx: ExplorationJuiceFx = ExplorationJuiceFx.new()
	fx.mode = FxMode.CHEST_REVEAL
	fx.duration = 1.05
	fx.global_position = world_pos
	fx._icon_tex = resolve_item_icon(item_id)
	fx._has_gold_badge = reward_gold > 0 and not String(item_id).is_empty() and item_id != &"coin"
	if fx._has_gold_badge:
		fx._secondary_tex = resolve_item_icon(&"coin")
	parent.add_child(fx)
	fx._init_particles()
	return fx


static func spawn_mining_burst(
	parent: Node,
	world_pos: Vector2,
	vein_kind: String,
	is_final: bool,
	target_pos: Vector2 = Vector2.ZERO
) -> ExplorationJuiceFx:
	if parent == null:
		return null
	var fx: ExplorationJuiceFx = ExplorationJuiceFx.new()
	fx.mode = FxMode.MINING_BURST
	fx._vein_kind = vein_kind
	fx._is_final = is_final
	fx.duration = 0.78 if is_final else 0.46
	fx.global_position = world_pos
	if is_final:
		var drop_id: StringName = &"shard" if vein_kind == "crystal" else &"ore"
		fx._icon_tex = resolve_item_icon(drop_id)
		if target_pos != Vector2.ZERO:
			fx._target_local = target_pos - world_pos
		else:
			fx._target_local = Vector2(18.0, 6.0)
	parent.add_child(fx)
	fx._init_particles()
	return fx


static func spawn_fishing_catch_arc(
	parent: Node,
	from_pos: Vector2,
	to_pos: Vector2,
	fish_tint: Color,
	is_legendary: bool,
	curio_kind: StringName = &""
) -> ExplorationJuiceFx:
	if parent == null:
		return null
	var fx: ExplorationJuiceFx = ExplorationJuiceFx.new()
	fx.mode = FxMode.FISHING_CATCH
	fx._fish_tint = fish_tint
	fx._is_legendary = is_legendary
	fx._curio_kind = curio_kind if (curio_kind != &"none") else &""
	fx.duration = 1.12 if (is_legendary or fx._curio_kind != &"") else 0.92
	fx.global_position = from_pos
	var delta_v: Vector2 = to_pos - from_pos
	if delta_v.length_squared() < 16.0:
		delta_v = Vector2(18.0, -6.0)
	fx._target_local = delta_v
	if fx._curio_kind == &"ancient_coin":
		fx._secondary_tex = resolve_item_icon(&"coin")
	elif fx._curio_kind == &"water_shard":
		fx._secondary_tex = resolve_item_icon(&"shard")
	parent.add_child(fx)
	fx._init_particles()
	return fx


static func spawn_water_splash(parent: Node, world_pos: Vector2, big: bool = false) -> ExplorationJuiceFx:
	if parent == null:
		return null
	var fx: ExplorationJuiceFx = ExplorationJuiceFx.new()
	fx.mode = FxMode.WATER_SPLASH
	fx._is_final = big
	fx.duration = 0.56 if big else 0.42
	fx.global_position = world_pos
	parent.add_child(fx)
	fx._init_particles()
	return fx


static func spawn_shrine_blessing(parent: Node, world_pos: Vector2) -> ExplorationJuiceFx:
	if parent == null:
		return null
	var fx: ExplorationJuiceFx = ExplorationJuiceFx.new()
	fx.mode = FxMode.SHRINE_BLESSING
	fx.duration = 1.10
	fx.global_position = world_pos
	parent.add_child(fx)
	fx._init_particles()
	return fx


static func spawn_tree_chop(
	parent: Node,
	world_pos: Vector2,
	variant_name: String,
	is_final: bool,
	hit_dir_x: float = 1.0,
	target_pos: Vector2 = Vector2.ZERO
) -> ExplorationJuiceFx:
	if parent == null:
		return null
	var fx: ExplorationJuiceFx = ExplorationJuiceFx.new()
	fx.mode = FxMode.TREE_CHOP
	fx._tree_variant = variant_name
	fx._is_final = is_final
	fx._hit_dir_x = 1.0 if hit_dir_x >= 0.0 else -1.0
	fx.duration = 0.86 if is_final else 0.52
	fx.global_position = world_pos
	if is_final:
		fx._icon_tex = resolve_item_icon(&"wood")
		if target_pos != Vector2.ZERO:
			fx._target_local = target_pos - world_pos
		else:
			fx._target_local = Vector2(18.0, 6.0)
	parent.add_child(fx)
	fx._init_particles()
	return fx


static func _leaf_palette_for_variant(v: String) -> Array[Color]:
	if v == "snow" or v == "snow_tall":
		return [Color(0.92, 0.96, 1.0, 1.0), Color(0.75, 0.85, 0.94, 1.0), Color(0.28, 0.42, 0.52, 1.0)]
	if v == "sakura_tall":
		return [Color(0.98, 0.72, 0.82, 1.0), Color(0.92, 0.56, 0.70, 1.0), Color(1.0, 0.88, 0.92, 1.0)]
	if v == "dry_big" or v == "dry_tall":
		return [Color(0.90, 0.64, 0.28, 1.0), Color(0.76, 0.46, 0.22, 1.0), Color(0.64, 0.52, 0.26, 1.0)]
	if v == "swamp" or v == "swamp_tall":
		return [Color(0.42, 0.56, 0.28, 1.0), Color(0.30, 0.44, 0.22, 1.0), Color(0.58, 0.68, 0.36, 1.0)]
	if v == "big_dark" or v == "tall_dark":
		return [Color(0.24, 0.52, 0.34, 1.0), Color(0.16, 0.40, 0.26, 1.0), Color(0.38, 0.64, 0.38, 1.0)]
	if v == "river_big" or v == "river_tall":
		return [Color(0.26, 0.62, 0.48, 1.0), Color(0.42, 0.76, 0.56, 1.0), Color(0.18, 0.46, 0.38, 1.0)]
	return [Color(0.42, 0.74, 0.28, 1.0), Color(0.60, 0.84, 0.36, 1.0), Color(0.28, 0.58, 0.22, 1.0)]


func _should_use_unshaded() -> bool:
	return mode != FxMode.WATER_SPLASH


func _apply_mode_material() -> void:
	material = NightLightFx.unshaded_material() if _should_use_unshaded() else null


func _ready() -> void:
	name = "ExplorationJuiceFx"
	z_index = 20
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_mode_material()
	_rng.randomize()
	if _p_life.is_empty():
		_init_particles()


func _init_particles() -> void:
	_p_pos.clear()
	_p_vel.clear()
	_p_grav.clear()
	_p_life.clear()
	_p_max.clear()
	_p_size.clear()
	_p_col.clear()
	match mode:
		FxMode.CHEST_REVEAL:
			_seed_burst(Vector2(0.0, -4.0), CHEST_COLORS, 14, 24.0, 56.0, 0.42, 0.78, 72.0, -PI * 0.92, -PI * 0.08)
		FxMode.MINING_BURST:
			var pal: Array[Color] = CRYSTAL_COLORS if _vein_kind == "crystal" else ROCK_COLORS
			var cnt: int = 14 if _is_final else 9
			_seed_burst(Vector2(0.0, -8.0), pal, cnt, 34.0, 74.0 if _is_final else 58.0, 0.30, 0.56, 155.0, -PI * 0.94, -PI * 0.06)
		FxMode.FISHING_CATCH:
			var pal_f: Array[Color] = FISH_LEGEND_COLORS if _is_legendary else WATER_COLORS
			_seed_burst(Vector2.ZERO, pal_f, 14 if _is_legendary else 10, 28.0, 62.0, 0.34, 0.62, 130.0, -PI * 0.90, -PI * 0.10)
		FxMode.WATER_SPLASH:
			var cnt_w: int = 11 if _is_final else 7
			_seed_burst(Vector2.ZERO, WATER_COLORS, cnt_w, 20.0, 48.0 if _is_final else 34.0, 0.24, 0.46, 118.0, -PI * 0.90, -PI * 0.10)
		FxMode.SHRINE_BLESSING:
			for i: int in 16:
				var ang: float = TAU * float(i) / 16.0
				var rx: float = _rng.randf_range(5.0, 17.0)
				var ry: float = _rng.randf_range(2.0, 7.0)
				var start_p: Vector2 = Vector2(cos(ang) * rx, sin(ang) * ry - _rng.randf_range(0.0, 12.0))
				var vel_p: Vector2 = Vector2(cos(ang) * 4.0, -_rng.randf_range(28.0, 56.0))
				var life_p: float = _rng.randf_range(0.60, 1.05)
				_p_pos.append(start_p)
				_p_vel.append(vel_p)
				_p_grav.append(-8.0)
				_p_life.append(life_p)
				_p_max.append(life_p)
				_p_size.append(2.0 if (i % 3 == 0) else 1.5)
				_p_col.append(SHRINE_COLORS[i % SHRINE_COLORS.size()])
		FxMode.TREE_CHOP:
			var chip_cnt: int = 12 if _is_final else 7
			var ang_mid: float = -PI * 0.32 if _hit_dir_x >= 0.0 else -PI * 0.68
			_seed_burst(Vector2(_hit_dir_x * 3.0, -10.0), WOOD_CHIP_COLORS, chip_cnt, 36.0, 76.0 if _is_final else 58.0, 0.28, 0.52, 150.0, ang_mid - 0.65, ang_mid + 0.65)
			var leaf_pal: Array[Color] = _leaf_palette_for_variant(_tree_variant)
			var leaf_cnt: int = 12 if _is_final else 5
			for _li: int in leaf_cnt:
				var lpos: Vector2 = Vector2(_rng.randf_range(-14.0, 14.0), _rng.randf_range(-48.0, -26.0))
				var lvel: Vector2 = Vector2(_hit_dir_x * _rng.randf_range(6.0, 26.0) + _rng.randf_range(-10.0, 10.0), _rng.randf_range(-6.0, 18.0))
				var llife: float = _rng.randf_range(0.45, 0.80 if _is_final else 0.52)
				_p_pos.append(lpos)
				_p_vel.append(lvel)
				_p_grav.append(34.0)
				_p_life.append(llife)
				_p_max.append(llife)
				_p_size.append(2.0 if _rng.randf() < 0.5 else 1.5)
				_p_col.append(leaf_pal[_rng.randi_range(0, leaf_pal.size() - 1)])
			if _is_final:
				_seed_burst(Vector2(0.0, -2.0), TREE_DUST_COLORS, 6, 16.0, 38.0, 0.25, 0.45, 45.0, -PI * 0.90, -PI * 0.10)


func _seed_burst(
	origin: Vector2,
	palette: Array[Color],
	count: int,
	spd_min: float,
	spd_max: float,
	life_min: float,
	life_max: float,
	grav: float,
	ang_min: float,
	ang_max: float
) -> void:
	for _i: int in count:
		var ang: float = _rng.randf_range(ang_min, ang_max)
		var spd: float = _rng.randf_range(spd_min, spd_max)
		var life: float = _rng.randf_range(life_min, life_max)
		_p_pos.append(origin + Vector2(_rng.randf_range(-3.0, 3.0), _rng.randf_range(-2.0, 2.0)))
		_p_vel.append(Vector2(cos(ang) * spd, sin(ang) * spd))
		_p_grav.append(grav)
		_p_life.append(life)
		_p_max.append(life)
		_p_size.append(2.0 if _rng.randf() < 0.45 else 1.5)
		_p_col.append(palette[_rng.randi_range(0, palette.size() - 1)])


func step_for_preview(dt: float) -> void:
	if not is_finite(dt) or dt <= 0.0:
		return
	var sub: int = maxi(1, int(ceilf(dt / 0.04)))
	var h: float = dt / float(sub)
	for _i: int in sub:
		_step_sim(h)
	queue_redraw()


func _step_sim(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	elapsed += delta
	var i: int = _p_life.size() - 1
	while i >= 0:
		var nl: float = _p_life[i] - delta
		if nl <= 0.0:
			var last: int = _p_life.size() - 1
			if i != last:
				_p_pos[i] = _p_pos[last]
				_p_vel[i] = _p_vel[last]
				_p_grav[i] = _p_grav[last]
				_p_life[i] = _p_life[last]
				_p_max[i] = _p_max[last]
				_p_size[i] = _p_size[last]
				_p_col[i] = _p_col[last]
			_p_pos.resize(last)
			_p_vel.resize(last)
			_p_grav.resize(last)
			_p_life.resize(last)
			_p_max.resize(last)
			_p_size.resize(last)
			_p_col.resize(last)
		else:
			_p_life[i] = nl
			var v: Vector2 = _p_vel[i]
			v.y += _p_grav[i] * delta
			_p_vel[i] = v
			_p_pos[i] = _p_pos[i] + v * delta
		i -= 1


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_step_sim(delta)
	if elapsed >= duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	match mode:
		FxMode.CHEST_REVEAL:
			_draw_chest_reveal()
		FxMode.MINING_BURST:
			_draw_mining_burst()
		FxMode.FISHING_CATCH:
			_draw_fishing_catch()
		FxMode.WATER_SPLASH:
			_draw_water_splash()
		FxMode.SHRINE_BLESSING:
			_draw_shrine_blessing()
		FxMode.TREE_CHOP:
			_draw_tree_chop()
	_draw_particles()


func _draw_particles() -> void:
	for i: int in _p_life.size():
		var ratio: float = clampf(_p_life[i] / maxf(_p_max[i], 0.01), 0.0, 1.0)
		var c: Color = _p_col[i]
		c.a *= minf(1.0, ratio * 1.9)
		var px: float = roundf(_p_pos[i].x)
		var py: float = roundf(_p_pos[i].y)
		var sz: float = _p_size[i]
		if _p_grav[i] > 60.0:
			draw_rect(Rect2(px - 0.5, py - 0.5, sz + 1.0, sz + 1.0), Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, c.a * 0.65))
		draw_rect(Rect2(px, py, sz, sz), c)


func _draw_chest_reveal() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	# 1. Pilar cahaya emas vertikal piksel 3 lapis (0.0 .. 0.72 dtk)
	if elapsed < 0.72:
		var bp: float = clampf(elapsed / 0.72, 0.0, 1.0)
		var ba: float = sin(bp * PI) * 0.85
		var bh: float = roundf(lerpf(18.0, 56.0, minf(1.0, bp * 2.2)))
		var w_outer: float = roundf(lerpf(16.0, 6.0, bp))
		var w_mid: float = maxf(2.0, roundf(w_outer * 0.58))
		var w_core: float = maxf(2.0, roundf(w_outer * 0.25))
		draw_rect(Rect2(-w_outer * 0.5, -bh, w_outer, bh + 2.0), Color(GOLD_DEEP.r, GOLD_DEEP.g, GOLD_DEEP.b, ba * 0.32))
		draw_rect(Rect2(-w_mid * 0.5, -bh + 4.0, w_mid, bh - 2.0), Color(GOLD_MID.r, GOLD_MID.g, GOLD_MID.b, ba * 0.52))
		draw_rect(Rect2(-w_core * 0.5, -bh + 8.0, w_core, bh - 6.0), Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, ba * 0.80))
		# Cincin kilau di mulut peti
		var rx: float = lerpf(4.0, 13.0, bp)
		draw_pixel_ellipse(self, Vector2(0.0, -1.0), rx, rx * 0.42, Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, ba * 0.85), 24)

	# 2. Ikon hadiah nyata melayang naik dengan kurva pantul ease-out-back
	var rise_t: float = clampf(elapsed / 0.34, 0.0, 1.0)
	var overshoot: float = 1.0 + 2.1 * pow(rise_t - 1.0, 3.0) + 1.1 * pow(rise_t - 1.0, 2.0)
	var hover: float = sin(elapsed * 7.5) * 1.2 if elapsed > 0.34 else 0.0
	var icon_y: float = roundf(-4.0 - 22.0 * overshoot + hover)
	var fade_a: float = 1.0 if p < 0.72 else clampf(1.0 - (p - 0.72) / 0.28, 0.0, 1.0)

	# Halo bingkai piksel bulat hangat di belakang ikon
	draw_pixel_filled_ellipse(self, Vector2(0.0, icon_y), 9.0, 9.0, Color(GOLD_MID.r, GOLD_MID.g, GOLD_MID.b, fade_a * 0.28))
	draw_pixel_ellipse(self, Vector2(0.0, icon_y), 9.0, 9.0, Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, fade_a * 0.72), 20)
	if _icon_tex != null:
		var tw: float = float(_icon_tex.get_width())
		var th: float = float(_icon_tex.get_height())
		var draw_w: float = tw if tw <= 16.0 else 14.0
		var draw_h: float = th if th <= 16.0 else 14.0
		var rect: Rect2 = Rect2(roundf(-draw_w * 0.5), roundf(icon_y - draw_h * 0.5), draw_w, draw_h)
		draw_texture_rect(_icon_tex, rect, false, Color(1.0, 1.0, 1.0, fade_a))
	if _has_gold_badge and _secondary_tex != null:
		var bw: float = minf(8.0, float(_secondary_tex.get_width()))
		var bh: float = minf(8.0, float(_secondary_tex.get_height()))
		var crect: Rect2 = Rect2(4.0, roundf(icon_y + 1.0), bw, bh)
		draw_texture_rect(_secondary_tex, crect, false, Color(1.0, 1.0, 1.0, fade_a))

	# Kilau bintang 4-ujung di sudut ikon
	var sp_arm: int = 3 if (int(elapsed * 12.0) % 2 == 0) else 2
	draw_pixel_star(self, Vector2(-8.0, icon_y - 6.0), sp_arm, Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, fade_a))
	draw_pixel_star(self, Vector2(8.0, icon_y - 4.0), 2, Color(Color.WHITE.r, Color.WHITE.g, Color.WHITE.b, fade_a * 0.9))


func _draw_mining_burst() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var accent: Color = CYAN_HI if _vein_kind == "crystal" else GOLD_HI
	var accent_mid: Color = CYAN_MID if _vein_kind == "crystal" else GOLD_MID
	# 1. Kilat hantaman pahat (silang bintang piksel tajam di 0.0 .. 0.16 dtk)
	if elapsed < 0.18:
		var fp: float = 1.0 - elapsed / 0.18
		var arm: int = maxi(2, int(roundf(lerpf(6.0, 2.0, 1.0 - fp))))
		draw_pixel_star(self, Vector2(0.0, -9.0), arm, Color(accent.r, accent.g, accent.b, fp))
		# Diagonal 1-px percikan silang
		var d: float = roundf(float(arm) * 0.65)
		draw_pixel_line(self, Vector2(-d, -9.0 - d), Vector2(d, -9.0 + d), Color(accent_mid.r, accent_mid.g, accent_mid.b, fp * 0.85))
		draw_pixel_line(self, Vector2(-d, -9.0 + d), Vector2(d, -9.0 - d), Color(accent_mid.r, accent_mid.g, accent_mid.b, fp * 0.85))

	# 2. Cincin gelombang benturan piksel 1-px di tanah
	if elapsed < 0.34:
		var rp: float = elapsed / 0.34
		var rx: float = lerpf(4.0, 16.0 if _is_final else 12.0, rp)
		var ry: float = rx * 0.42
		draw_pixel_ellipse(self, Vector2(0.0, -2.0), rx, ry, Color(accent_mid.r, accent_mid.g, accent_mid.b, (1.0 - rp) * 0.85), 24)

	# 3. Bongkahan ikon ore / shard melompat parabola menuju pemain saat urat hancur
	if _is_final and _icon_tex != null:
		var ap: float = clampf(elapsed / 0.68, 0.0, 1.0)
		var ease_t: float = 1.0 - pow(1.0 - ap, 2.0)
		var base_p: Vector2 = Vector2(0.0, -10.0).lerp(_target_local + Vector2(0.0, -10.0), ease_t)
		var arc_y: float = -sin(ap * PI) * 24.0
		var pos: Vector2 = Vector2(roundf(base_p.x), roundf(base_p.y + arc_y))
		var alpha: float = 1.0 if p < 0.78 else clampf(1.0 - (p - 0.78) / 0.22, 0.0, 1.0)
		draw_pixel_filled_ellipse(self, pos, 7.0, 7.0, Color(accent_mid.r, accent_mid.g, accent_mid.b, alpha * 0.35))
		draw_texture_rect(_icon_tex, Rect2(pos.x - 6.0, pos.y - 6.0, 12.0, 12.0), false, Color(1.0, 1.0, 1.0, alpha))
		if ap > 0.25 and ap < 0.88:
			draw_pixel_star(self, pos + Vector2(-5.0, -5.0), 2, Color(accent.r, accent.g, accent.b, alpha))


func _draw_fishing_catch() -> void:
	# 1. Dua cincin percikan air piksel 1-px di titik pelampung (emas bila Arwana Lumina!)
	var ring_col: Color = GOLD_HI if _is_legendary else WATER_HI
	for r_i: int in 2:
		var rp: float = clampf((elapsed - float(r_i) * 0.12) / 0.55, 0.0, 1.0)
		if rp > 0.0 and rp < 1.0:
			var rx: float = lerpf(4.0, 17.0 if _is_legendary else 13.0, rp)
			var ry: float = rx * 0.45
			draw_pixel_ellipse(self, Vector2.ZERO, rx, ry, Color(ring_col.r, ring_col.g, ring_col.b, (1.0 - rp) * 0.90), 24)

	# 2. Ikan piksel melompat parabola dari pelampung menuju tangan Arka
	var fish_dur: float = 0.82 if _is_legendary else 0.74
	var fp: float = clampf(elapsed / fish_dur, 0.0, 1.0)
	if fp < 1.0:
		var arc_h: float = 42.0 if _is_legendary else 32.0
		var end_pt: Vector2 = _target_local + Vector2(0.0, -14.0)
		var fpos: Vector2 = Vector2.ZERO.lerp(end_pt, fp) + Vector2(0.0, -sin(fp * PI) * arc_h)
		var prev_fp: float = maxf(0.0, fp - 0.04)
		var prev_pos: Vector2 = Vector2.ZERO.lerp(end_pt, prev_fp) + Vector2(0.0, -sin(prev_fp * PI) * arc_h)
		var vel_v: Vector2 = fpos - prev_pos
		var flip_x: float = 1.0 if end_pt.x >= 0.0 else -1.0
		var tilt: float = clampf(atan2(vel_v.y, maxf(2.0, absf(vel_v.x))) * flip_x * 0.65, -0.85, 0.85)
		var fa: float = 1.0 if fp < 0.82 else clampf(1.0 - (fp - 0.82) / 0.18, 0.0, 1.0)

		# Aura bintang emas berkilau khusus ikan legendaris (Arwana Lumina)
		if _is_legendary:
			draw_pixel_filled_ellipse(self, fpos, 10.0, 7.0, Color(GOLD_MID.r, GOLD_MID.g, GOLD_MID.b, fa * 0.32))
			var s_arm: int = 3 if (int(elapsed * 14.0) % 2 == 0) else 2
			draw_pixel_star(self, fpos + Vector2(-7.0, -5.0), s_arm, Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, fa))
			draw_pixel_star(self, fpos + Vector2(7.0, 4.0), 2, Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, fa))
		# Tetesan air di belakang ekor ikan
		for d_i: int in 3:
			var dp: float = clampf(fp - float(d_i + 1) * 0.055, 0.0, 1.0)
			if dp > 0.02:
				var dpos: Vector2 = Vector2.ZERO.lerp(end_pt, dp) + Vector2(0.0, -sin(dp * PI) * arc_h + float(d_i) * 2.5)
				var dc: Color = GOLD_HI if (_is_legendary and d_i == 0) else WATER_HI
				draw_rect(Rect2(roundf(dpos.x), roundf(dpos.y), 1.5, 1.5), Color(dc.r, dc.g, dc.b, fa * (0.85 - float(d_i) * 0.22)))

		draw_pixel_fish(self, fpos, flip_x, tilt, Color(_fish_tint.r, _fish_tint.g, _fish_tint.b, fa), _is_legendary)

	# 3. Curio langka (Botol Pesan / Koin Kuno / Pecahan Kristal Air) menyusul +0.12 dtk
	if _curio_kind != &"" and elapsed >= 0.10:
		var cp: float = clampf((elapsed - 0.10) / 0.85, 0.0, 1.0)
		if cp < 1.0:
			var c_end: Vector2 = _target_local + Vector2(-8.0 if _target_local.x >= 0.0 else 8.0, -18.0)
			var cpos: Vector2 = Vector2.ZERO.lerp(c_end, cp) + Vector2(0.0, -sin(cp * PI) * 26.0)
			var cx: float = roundf(cpos.x)
			var cy: float = roundf(cpos.y)
			var ca: float = 1.0 if cp < 0.80 else clampf(1.0 - (cp - 0.80) / 0.20, 0.0, 1.0)
			if _curio_kind == &"bottle":
				# Botol kaca cyan mini bertutup gabus & gulungan perkamen di dalam
				draw_rect(Rect2(cx - 3.0, cy - 5.0, 6.0, 9.0), Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, ca))
				draw_rect(Rect2(cx - 1.0, cy - 6.0, 2.0, 2.0), Color(0.70, 0.48, 0.26, ca))
				draw_rect(Rect2(cx - 2.0, cy - 3.0, 4.0, 6.0), Color(0.56, 0.92, 0.98, ca))
				draw_rect(Rect2(cx - 1.0, cy - 2.0, 2.0, 4.0), Color(0.97, 0.92, 0.76, ca))
				draw_rect(Rect2(cx - 2.0, cy - 2.0, 1.0, 2.0), Color(1.0, 1.0, 1.0, ca))
				draw_pixel_star(self, Vector2(cx + 4.0, cy - 5.0), 2, Color(CYAN_HI.r, CYAN_HI.g, CYAN_HI.b, ca))
			elif _secondary_tex != null:
				var cw: float = minf(12.0, float(_secondary_tex.get_width()))
				var ch: float = minf(12.0, float(_secondary_tex.get_height()))
				draw_texture_rect(_secondary_tex, Rect2(roundf(cx - cw * 0.5), roundf(cy - ch * 0.5), cw, ch), false, Color(1.0, 1.0, 1.0, ca))
				draw_pixel_star(self, Vector2(cx + 4.0, cy - 4.0), 2, Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, ca))


func _draw_water_splash() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var rx: float = lerpf(3.0, 13.0 if _is_final else 10.0, p)
	var ry: float = rx * 0.45
	draw_pixel_ellipse(self, Vector2.ZERO, rx, ry, Color(WATER_HI.r, WATER_HI.g, WATER_HI.b, (1.0 - p) * 0.88), 24)


func _draw_shrine_blessing() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var a_beam: float = sin(p * PI)
	# 1. Pilar cahaya suci emas-cyan vertikal (82 px) dengan 3 lapis lebar piksel
	var bh: float = roundf(lerpf(28.0, 82.0, minf(1.0, p * 2.4)))
	var w_outer: float = roundf(lerpf(24.0, 10.0, p))
	var w_mid: float = maxf(4.0, roundf(w_outer * 0.58))
	var w_core: float = maxf(2.0, roundf(w_outer * 0.25))
	draw_rect(Rect2(-w_outer * 0.5, -bh, w_outer, bh + 4.0), Color(CYAN_MID.r, CYAN_MID.g, CYAN_MID.b, a_beam * 0.28))
	draw_rect(Rect2(-w_mid * 0.5, -bh + 4.0, w_mid, bh), Color(GOLD_MID.r, GOLD_MID.g, GOLD_MID.b, a_beam * 0.44))
	draw_rect(Rect2(-w_core * 0.5, -bh + 8.0, w_core, bh - 4.0), Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, a_beam * 0.85))

	# 2. Dua cincin rune piksel 1-px mengembang di lantai + 8 tanda rune kardinal
	for r_i: int in 2:
		var rp: float = clampf((elapsed - float(r_i) * 0.16) / 0.84, 0.0, 1.0)
		if rp <= 0.0 or rp >= 1.0:
			continue
		var rx: float = lerpf(8.0, 34.0, rp)
		var ry: float = rx * 0.44
		var ra: float = (1.0 - rp) * 0.92
		var rc: Color = GOLD_HI if r_i == 0 else CYAN_HI
		draw_pixel_ellipse(self, Vector2(0.0, 1.0), rx, ry, Color(rc.r, rc.g, rc.b, ra), 32)
		if r_i == 0:
			for k: int in 8:
				var ka: float = TAU * float(k) / 8.0 + elapsed * 0.9
				var kx: float = roundf(cos(ka) * rx)
				var ky: float = roundf(1.0 + sin(ka) * ry)
				draw_rect(Rect2(kx - 1.0, ky, 3.0, 1.0), Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, ra))
				draw_rect(Rect2(kx, ky - 1.0, 1.0, 3.0), Color(Color.WHITE.r, Color.WHITE.g, Color.WHITE.b, ra))

	# 3. Kilau bintang puncak di atas kristal altar
	var star_y: float = roundf(-30.0 - p * 18.0)
	draw_pixel_star(self, Vector2(0.0, star_y), 4 if p < 0.5 else 3, Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, a_beam))
	draw_pixel_star(self, Vector2(-10.0, star_y + 10.0), 2, Color(CYAN_HI.r, CYAN_HI.g, CYAN_HI.b, a_beam))
	draw_pixel_star(self, Vector2(10.0, star_y + 8.0), 2, Color(CYAN_HI.r, CYAN_HI.g, CYAN_HI.b, a_beam))


func _draw_tree_chop() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	if elapsed < 0.16:
		var fp: float = 1.0 - elapsed / 0.16
		var flash_pos: Vector2 = Vector2(_hit_dir_x * 2.0, -9.0)
		draw_pixel_star(self, flash_pos, 3 if fp > 0.5 else 2, Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, fp))
		var d: float = roundf(3.0 * fp)
		draw_pixel_line(self, flash_pos + Vector2(-d, -d), flash_pos + Vector2(d, d), Color(Color.WHITE.r, Color.WHITE.g, Color.WHITE.b, fp * 0.9))
	if _is_final and elapsed < 0.38:
		var rp: float = elapsed / 0.38
		var rx: float = lerpf(5.0, 20.0, rp)
		var ry: float = rx * 0.42
		draw_pixel_ellipse(self, Vector2(0.0, -1.0), rx, ry, Color(0.88, 0.80, 0.62, (1.0 - rp) * 0.82), 24)
	if _is_final and _icon_tex != null:
		var ap: float = clampf(elapsed / 0.72, 0.0, 1.0)
		var ease_t: float = 1.0 - pow(1.0 - ap, 2.0)
		var base_p: Vector2 = Vector2(0.0, -10.0).lerp(_target_local + Vector2(0.0, -10.0), ease_t)
		var arc_y: float = -sin(ap * PI) * 26.0
		var pos: Vector2 = Vector2(roundf(base_p.x), roundf(base_p.y + arc_y))
		var alpha: float = 1.0 if p < 0.78 else clampf(1.0 - (p - 0.78) / 0.22, 0.0, 1.0)
		draw_pixel_filled_ellipse(self, pos, 7.5, 7.5, Color(GOLD_MID.r, GOLD_MID.g, GOLD_MID.b, alpha * 0.34))
		draw_texture_rect(_icon_tex, Rect2(pos.x - 6.0, pos.y - 6.0, 12.0, 12.0), false, Color(1.0, 1.0, 1.0, alpha))
		if ap > 0.22 and ap < 0.90:
			draw_pixel_star(self, pos + Vector2(-5.0, -5.0), 2, Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, alpha))

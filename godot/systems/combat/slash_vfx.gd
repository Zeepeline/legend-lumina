class_name SlashVfx
extends AnimatedSprite2D

const SWING_TEX: Texture2D = preload("res://assets/art/vfx/vfx_swing_combo.png")
const IMPACT_TEX: Texture2D = preload("res://assets/art/vfx/vfx_hit_impact.png")
const SPIN_TEX: Texture2D = preload("res://assets/art/vfx/vfx_charge_spin.png")
const CHARGE_TYPE2_TEX: Texture2D = preload("res://assets/art/vfx/vfx_charge_type2.png")
const CHARGE_TYPE2_CELL: Vector2 = Vector2(128.0, 96.0)
const CHARGE_TYPE2_ANCHOR: Vector2 = Vector2(64.0, 68.0)
const CHARGE_TYPE2_FRAME_COUNT: int = 8
const FIRE_BURST_TEX: Texture2D = preload("res://assets/art/vfx/vfx_fire_burst.png")
const SPELL_TEX: Texture2D = preload("res://assets/art/vfx/vfx_skill_spells.png")

const COL_WHITE: Color = Color(1.0, 1.0, 1.0, 1.0)
const COL_ICE: Color = Color(0.80, 0.91, 1.0, 1.0)
const COL_CRYSTAL: Color = Color(0.46, 0.92, 1.0, 1.0)
const COL_GOLD_PALE: Color = Color(1.0, 0.95, 0.70, 1.0)
const COL_GOLD_BRIGHT: Color = Color(1.0, 0.88, 0.38, 1.0)
const COL_GOLD_DEEP: Color = Color(0.91, 0.66, 0.17, 1.0)
const COL_BURN_HOT: Color = Color(1.0, 0.94, 0.42, 1.0)
const COL_BURN_MID: Color = Color(1.0, 0.48, 0.12, 1.0)
const COL_BURN_DARK: Color = Color(0.77, 0.18, 0.11, 1.0)
const COL_POISON_HI: Color = Color(0.58, 0.98, 0.40, 1.0)
const COL_POISON_MID: Color = Color(0.24, 0.68, 0.26, 1.0)
const COL_POISON_VIOLET: Color = Color(0.68, 0.36, 0.90, 1.0)
const COL_FREEZE_HI: Color = Color(0.76, 0.96, 1.0, 1.0)
const COL_FREEZE_MID: Color = Color(0.32, 0.76, 1.0, 1.0)
const COL_STEEL_SILVER: Color = Color(0.86, 0.93, 1.0, 1.0)
const COL_STEEL_BLUE: Color = Color(0.58, 0.78, 0.96, 1.0)
const COL_BOW_WIND: Color = Color(0.45, 0.96, 0.84, 1.0)
const COL_BOW_WIND_HI: Color = Color(0.76, 1.0, 0.94, 1.0)
const COL_STAFF_ARCANE: Color = Color(0.76, 0.56, 1.0, 1.0)
const COL_STAFF_ARCANE_HI: Color = Color(0.90, 0.80, 1.0, 1.0)
const COL_HAMMER_EMBER: Color = Color(1.0, 0.62, 0.25, 1.0)
const COL_HAMMER_BRONZE: Color = Color(0.84, 0.44, 0.16, 1.0)
const COL_OUTLINE_DARK: Color = Color(0.11, 0.08, 0.10, 0.95)
const MAX_ACTIVE_FLASH_LIGHTS: int = 2
const MAX_ACTIVE_VFX_LIGHTS: int = 2

static var _swing_frames: SpriteFrames = null
static var _impact_frames: SpriteFrames = null
static var _spin_frames: SpriteFrames = null
static var _fire_burst_frames: SpriteFrames = null
static var _spell_frames: SpriteFrames = null
static var _combat_light_tex: GradientTexture2D = null
static var _active_flash_lights: int = 0
static var _active_vfx_lights: int = 0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	material = NightLightFx.unshaded_material()


static func _is_low_visual_quality() -> bool:
	return GameStateStore.ref != null and not GameStateStore.ref.visual_quality_high


static func _on_combat_flash_light_exited() -> void:
	_active_flash_lights = maxi(0, _active_flash_lights - 1)


static func _get_combat_light_tex() -> GradientTexture2D:
	if _combat_light_tex == null:
		var g: Gradient = Gradient.new()
		g.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
		g.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
		var gt: GradientTexture2D = GradientTexture2D.new()
		gt.gradient = g
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(0.5, 0.0)
		gt.width = 64
		gt.height = 64
		_combat_light_tex = gt
	return _combat_light_tex


## Kilatan cahaya real-time singkat (ala Dimraeth) pada lantai & dinding sekitar tebasan/benturan.
static func _spawn_combat_light_flash(
	parent: Node,
	world_pos: Vector2,
	light_col: Color,
	energy: float = 0.65,
	tex_scale: float = 0.85,
	dur: float = 0.11,
	force_in_headless: bool = false
) -> void:
	if parent == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return
	if not parent.is_inside_tree():
		return
	if _is_low_visual_quality():
		return
	if _active_flash_lights >= MAX_ACTIVE_FLASH_LIGHTS:
		return
	var lt: PointLight2D = PointLight2D.new()
	lt.position = world_pos.round()
	lt.texture = _get_combat_light_tex()
	lt.texture_scale = tex_scale
	lt.color = light_col
	lt.energy = energy
	lt.shadow_enabled = false
	_active_flash_lights += 1
	lt.tree_exited.connect(_on_combat_flash_light_exited, CONNECT_ONE_SHOT)
	parent.add_child(lt)
	var tw: Tween = lt.create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(lt, ^"energy", 0.0, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(lt.queue_free)


static func _on_transient_element_light_exited() -> void:
	_active_vfx_lights = maxi(0, _active_vfx_lights - 1)


## Kilatan PointLight2D elemen sesaat untuk ledakan api & jurus sihir (maks 2 bersamaan, nonaktif saat Hemat/headless).
static func _spawn_transient_element_light(
	parent: Node,
	pos: Vector2,
	tint: Color,
	energy: float = 0.92,
	scale_v: float = 1.15,
	dur: float = 0.16
) -> void:
	if parent == null or DisplayServer.get_name() == "headless":
		return
	if not parent.is_inside_tree():
		return
	if _is_low_visual_quality():
		return
	if _active_vfx_lights >= MAX_ACTIVE_VFX_LIGHTS:
		return
	var lt: PointLight2D = PointLight2D.new()
	lt.name = "VfxElementFlashLight"
	lt.position = pos.round()
	lt.texture = _get_combat_light_tex()
	lt.texture_scale = scale_v
	lt.color = Color(tint.r, tint.g, tint.b, 1.0)
	lt.energy = energy
	lt.shadow_enabled = false
	_active_vfx_lights += 1
	lt.tree_exited.connect(_on_transient_element_light_exited, CONNECT_ONE_SHOT)
	parent.add_child(lt)
	var tw: Tween = lt.create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(lt, ^"energy", 0.0, clampf(dur, 0.14, 0.18)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(lt.queue_free)


## VFX area sekitar pemain saat mengayun senjata: debu tendangan kaki, air-shavings sekeliling,
## serta kerikil & serpihan angin perak-biru saat tebasan berat/finisher (bara api khusus elemen &"fire").
static func _spawn_surrounding_slash_fx(
	parent: Node,
	world_pos: Vector2,
	dir: Vector2,
	is_heavy: bool,
	element_id: StringName = &"",
	force_in_headless: bool = false
) -> void:
	if parent == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return
	var low_q: bool = _is_low_visual_quality()
	var is_fire: bool = element_id == &"fire" or element_id == &"burn"
	var d: Vector2 = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	var perp: Vector2 = Vector2(-d.y, d.x)
	var foot_pos: Vector2 = world_pos + Vector2(0.0, 7.0)
	# 1. Debu tendangan kaki belakang saat menerjang maju (dilewati saat Mode Hemat Android)
	if not low_q:
		var dust_cols: Array[Color] = [Color(0.88, 0.78, 0.62, 1.0), Color(0.68, 0.54, 0.39, 1.0), Color(0.48, 0.36, 0.25, 1.0)]
		_spawn_mote_burst(
			parent, foot_pos - d * 4.0, -d, 4 if is_heavy else 3, 0.85, 18.0, 42.0,
			dust_cols, 0.22, 1, -18.0, false, 2, true
		)
	# 2. Serpihan angin / baja tajam di udara sekeliling pemain mengikuti tepi luar ayunan
	var air_cols: Array[Color] = [COL_WHITE, COL_STEEL_SILVER, COL_ICE]
	if is_heavy:
		if is_fire:
			air_cols = [COL_WHITE, COL_GOLD_BRIGHT, COL_BURN_MID]
		else:
			air_cols = [COL_WHITE, COL_STEEL_SILVER, COL_STEEL_BLUE]
	_spawn_mote_burst(
		parent, world_pos + d * 10.0 + perp * 6.0, (d * 0.7 + perp * 0.7).normalized(),
		(3 if is_heavy else 2) if low_q else (5 if is_heavy else 3),
		0.75, 42.0, 88.0, air_cols, 0.19, 4, 0.0, true, 1
	)
	if not low_q:
		_spawn_mote_burst(
			parent, world_pos + d * 10.0 - perp * 6.0, (d * 0.7 - perp * 0.7).normalized(),
			3 if is_heavy else 2, 0.65, 36.0, 74.0, air_cols, 0.17, 4, 0.0, true, 1
		)
	# 3. Khusus tebasan berat / finisher: kerikil lantai + serpihan angin perak-biru (bara api khusus &"fire")
	if is_heavy:
		var grit_cols: Array[Color] = [Color(0.76, 0.66, 0.52, 1.0), Color(0.46, 0.38, 0.30, 1.0)]
		_spawn_mote_burst(
			parent, foot_pos + d * 5.0, (d * 0.5 + Vector2.UP * 0.85).normalized(),
			2 if low_q else 4, 0.95, 34.0, 68.0, grit_cols, 0.28, 2, 260.0, false, 1, true
		)
		if not low_q:
			var wisp_air_cols: Array[Color] = [COL_WHITE, COL_STEEL_SILVER, COL_STEEL_BLUE]
			if is_fire:
				wisp_air_cols = [COL_GOLD_BRIGHT, COL_BURN_MID, COL_BURN_DARK]
			_spawn_mote_burst(
				parent, world_pos + Vector2(0.0, 2.0), Vector2.UP,
				4, 1.15, 16.0, 34.0, wisp_air_cols, 0.34, 5, -26.0, false, 1
			)


## Kanvas partikel & efek skill pixel-art murni (tanpa anti-aliasing, tanpa Polygon2D halus).
## Semua bentuk digambar dengan piksel integer via draw_rect & langkah penyusutan/burn-down diskrit.
class PixelVfxCanvas extends Node2D:
	var mode: StringName = &"motes":
		set(value):
			mode = value
			_apply_mode_material()
	var force_shaded: bool = false:
		set(value):
			force_shaded = value
			_apply_mode_material()
	var elapsed: float = 0.0
	var duration: float = 0.24
	var radius: float = 36.0
	var ry_scale: float = 0.68
	var dir_vec: Vector2 = Vector2.RIGHT
	var primary_col: Color = Color.WHITE
	var secondary_col: Color = Color(0.80, 0.91, 1.0, 1.0)
	var accent_col: Color = Color(1.0, 0.88, 0.38, 1.0)
	var motes: Array[Dictionary] = []

	static func _is_unshaded_mode(m: StringName) -> bool:
		match m:
			&"dust_puffs", \
			&"death_beast", \
			&"death_stone", \
			&"death_bone", \
			&"death_slime":
				return false
			_:
				return true

	func _apply_mode_material() -> void:
		if force_shaded or not _is_unshaded_mode(mode):
			material = null
		else:
			material = NightLightFx.unshaded_material()

	func _init() -> void:
		_apply_mode_material()

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_apply_mode_material()
		set_process(true)
		queue_redraw()

	func _process(delta: float) -> void:
		elapsed += delta
		if elapsed >= duration:
			queue_free()
			return
		for m: Dictionary in motes:
			var vel: Vector2 = m["vel"] as Vector2
			var pos: Vector2 = m["pos"] as Vector2
			var grav: float = float(m.get("grav", 0.0))
			var drag: float = float(m.get("drag", 4.5))
			vel.y += grav * delta
			pos += vel * delta
			vel *= maxf(0.0, 1.0 - drag * delta)
			m["pos"] = pos
			m["vel"] = vel
		queue_redraw()

	func _px(x: float, y: float, col: Color, sz: int = 1) -> void:
		var ix: float = roundf(x)
		var iy: float = roundf(y)
		var s: float = float(maxi(1, sz))
		draw_rect(Rect2(ix, iy, s, s), col)

	func _draw_glint_px(cx: float, cy: float, arm: int, core: Color, edge: Color) -> void:
		if arm <= 0:
			return
		var ix: float = roundf(cx)
		var iy: float = roundf(cy)
		draw_rect(Rect2(ix, iy, 1.0, 1.0), core)
		for d: int in range(1, arm + 1):
			var c: Color = core if d == 1 else edge
			draw_rect(Rect2(ix - float(d), iy, 1.0, 1.0), c)
			draw_rect(Rect2(ix + float(d), iy, 1.0, 1.0), c)
			draw_rect(Rect2(ix, iy - float(d), 1.0, 1.0), c)
			draw_rect(Rect2(ix, iy + float(d), 1.0, 1.0), c)

	func _draw_pixel_ellipse(
		cx: float,
		cy: float,
		rx: float,
		ry: float,
		col: Color,
		break_level: float,
		thick: int = 1,
		phase_off: float = 0.0
	) -> void:
		var steps: int = clampi(int(maxf(rx, ry) * 3.6), 24, 96)
		for i: int in steps:
			var frac: float = float(i) / float(steps)
			var ang: float = frac * TAU + phase_off
			# Patahkan cincin secara bersih menjadi 4-6 busur terpisah seiring ekspansi (BROKEN RING)
			var seg_v: float = fposmod(frac * 5.0 + 0.15, 1.0)
			if break_level > 0.25 and seg_v > (1.0 - break_level * 0.72):
				continue
			if break_level > 0.72 and (i % 3 != 0):
				continue
			for t_i: int in thick:
				var px: float = cx + cos(ang) * maxf(1.0, rx - float(t_i))
				var py: float = cy + sin(ang) * maxf(1.0, ry - float(t_i) * ry_scale)
				_px(px, py, col, 1)

	func _draw_pixel_circle(cx: float, cy: float, r: float, col: Color, hollow: bool = false) -> void:
		var ri: int = int(ceilf(r))
		var r2: float = r * r
		var in2: float = maxf(0.0, (r - 1.2) * (r - 1.2))
		for oy: int in range(-ri, ri + 1):
			for ox: int in range(-ri, ri + 1):
				var d2: float = float(ox * ox + oy * oy)
				if d2 <= r2 and (not hollow or d2 >= in2):
					_px(cx + float(ox), cy + float(oy), col, 1)

	func _draw() -> void:
		var t: float = clampf(elapsed / maxf(0.01, duration), 0.0, 1.0)

		if mode == &"motes":
			for m: Dictionary in motes:
				var m_life: float = float(m.get("life", duration))
				var u: float = clampf(elapsed / maxf(0.01, m_life), 0.0, 1.0)
				if u >= 1.0:
					continue
				var cols: Array = m.get("cols", [primary_col, secondary_col]) as Array
				var ci: int = clampi(int(u * float(cols.size())), 0, maxi(0, cols.size() - 1))
				var c: Color = cols[ci] as Color if not cols.is_empty() else primary_col
				var sz0: int = int(m.get("size", 1))
				var sz: int = sz0 if u < 0.45 else 1
				var p: Vector2 = m["pos"] as Vector2
				_px(p.x, p.y, c, sz)
				if bool(m.get("streak", false)) and u < 0.55:
					var v: Vector2 = m["vel"] as Vector2
					if v.length() > 16.0:
						var back: Vector2 = p - v.normalized() * 1.6
						_px(back.x, back.y, secondary_col, 1)
			return

		if mode == &"glint":
			var arm: int = 4 if t < 0.28 else (3 if t < 0.55 else (2 if t < 0.80 else 1))
			_draw_glint_px(0.0, 0.0, arm, primary_col, secondary_col)
			if t < 0.40:
				_px(-1.0, -1.0, primary_col, 1)
				_px(1.0, -1.0, primary_col, 1)
				_px(-1.0, 1.0, primary_col, 1)
				_px(1.0, 1.0, primary_col, 1)
			return

		if mode == &"aoe_ring":
			var ease_out: float = 1.0 - pow(1.0 - t, 2.2)
			var cur_r: float = maxf(4.0, radius * lerpf(0.22, 1.02, ease_out))
			var th: int = 2 if t < 0.35 else 1
			var ring_c: Color = Color.WHITE if t < 0.16 else (primary_col if t < 0.68 else secondary_col)
			_draw_pixel_ellipse(0.0, 0.0, cur_r, cur_r * ry_scale, ring_c, t, th, 0.3)
			if t < 0.42:
				var in_r: float = maxf(2.0, cur_r - 3.0)
				_draw_pixel_ellipse(0.0, 0.0, in_r, in_r * ry_scale, secondary_col, t + 0.2, 1, 1.1)
			return

		if mode == &"skill_fire":
			if t < 0.45:
				var arm_f: int = 5 if t < 0.22 else 3
				_draw_glint_px(0.0, 0.0, arm_f, Color.WHITE, Color(1.0, 0.94, 0.40))
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var c_f: Color = Color.WHITE if u < 0.22 else (
					Color(1.0, 0.94, 0.40) if u < 0.50 else (
						Color(1.0, 0.48, 0.12) if u < 0.78 else Color(0.77, 0.17, 0.11)
					)
				)
				var p_f: Vector2 = m["pos"] as Vector2
				_px(p_f.x, p_f.y, c_f, 2 if u < 0.38 else 1)
			return

		if mode == &"skill_venom":
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_v: Vector2 = m["pos"] as Vector2
				var r_v: float = float(m.get("rad", 4.0))
				var is_lime: bool = bool(m.get("lime", true))
				var col_out: Color = Color(0.24, 0.65, 0.25) if is_lime else Color(0.49, 0.24, 0.66)
				var col_hi: Color = Color(0.56, 0.96, 0.40) if is_lime else Color(0.76, 0.44, 0.94)
				if u < 0.68:
					var rr: float = r_v * lerpf(0.65, 1.15, u / 0.68)
					_draw_pixel_circle(p_v.x, p_v.y, rr, col_out, false)
					_draw_pixel_circle(p_v.x - 1.0, p_v.y - 1.0, maxf(1.0, rr - 1.5), col_hi, false)
					_px(p_v.x - 1.0, p_v.y - 2.0, Color.WHITE, 1)
				elif u < 0.88:
					# Gelembung pecah jadi cincin piksel berongga tajam!
					_draw_pixel_circle(p_v.x, p_v.y, r_v * 1.15, col_hi, true)
				else:
					_px(p_v.x - 2.0, p_v.y, col_hi, 1)
					_px(p_v.x + 2.0, p_v.y - 1.0, col_out, 1)
					_px(p_v.x, p_v.y + 2.0, col_hi, 1)
			return

		if mode == &"skill_nova":
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_n: Vector2 = m["pos"] as Vector2
				var dir_n: Vector2 = m["dir"] as Vector2
				var perp: Vector2 = Vector2(-dir_n.y, dir_n.x)
				var seg_len: int = 7 if u < 0.40 else (4 if u < 0.72 else 2)
				for k: int in range(-1, seg_len):
					var q: Vector2 = p_n + dir_n * float(k)
					var c_core: Color = Color.WHITE if (k >= seg_len - 3 or u < 0.25) else Color(0.62, 0.94, 1.0)
					_px(q.x, q.y, c_core, 1)
					if u < 0.62 and k >= 0 and k <= seg_len - 3:
						_px(q.x + perp.x, q.y + perp.y, Color(0.32, 0.74, 0.98), 1)
						_px(q.x - perp.x, q.y - perp.y, Color(0.62, 0.94, 1.0), 1)
				if u > 0.35 and u < 0.78 and bool(m.get("glint", false)):
					_draw_glint_px(p_n.x, p_n.y, 2, Color.WHITE, Color(0.62, 0.94, 1.0))
			return

		if mode == &"skill_heal":
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var ang0: float = float(m["ang"])
				var ang: float = ang0 + u * 3.6
				var rad_h: float = float(m["rad"]) * lerpf(1.05, 0.72, u)
				var px_h: float = cos(ang) * rad_h
				var py_h: float = sin(ang) * rad_h * 0.55 - u * 26.0
				var is_front: bool = sin(ang) >= 0.0
				var c_h: Color
				if not is_front:
					c_h = Color(0.22, 0.62, 0.44)
				elif bool(m["gold"]):
					c_h = Color.WHITE if u < 0.25 else Color(1.0, 0.94, 0.55)
				else:
					c_h = Color.WHITE if u < 0.25 else Color(0.42, 0.98, 0.64)
				if u < 0.70 and is_front:
					_draw_glint_px(px_h, py_h, 2 if u < 0.45 else 1, Color.WHITE, c_h)
				else:
					_px(px_h, py_h, c_h, 1)
			return

		if mode == &"skill_holy":
			# Pilar cahaya suci vertikal dari langit (menjulang mulus ke atas layar, tanpa potongan kotak!)
			var half_w: int = int(roundf(lerpf(10.0, 1.0, pow(t, 1.25))))
			var top_y: int = -148
			var bot_y: int = 4
			if half_w >= 1 and t < 0.92:
				for yy: int in range(top_y, bot_y, 2):
					# Meruncing lembut di puncak & tepi berkilau vertikal piksel
					var top_fade: float = clampf(float(yy - top_y) / 28.0, 0.25, 1.0)
					var edge_jit: int = 1 if ((yy / 4 + int(elapsed * 24.0)) % 3 == 0) else 0
					var w_cur: int = maxi(1, int(roundf(float(half_w) * top_fade)) - edge_jit)
					draw_rect(Rect2(float(-w_cur), float(yy), float(w_cur * 2), 2.0), Color(0.92, 0.72, 0.24, 1.0))
					if w_cur >= 3:
						var w_mid: int = w_cur - 2
						draw_rect(Rect2(float(-w_mid), float(yy), float(w_mid * 2), 2.0), Color(1.0, 0.95, 0.58, 1.0))
					if w_cur >= 5 and t < 0.65:
						var w_in: int = w_cur - 4
						draw_rect(Rect2(float(-w_in), float(yy), float(w_in * 2), 2.0), Color.WHITE)
			# Salib sinar piksel di tanah + percikan cahaya naik
			if t < 0.78:
				var cross_len: int = int(roundf(radius * 0.85 * (1.0 - t * 0.45)))
				var c_ray: Color = Color.WHITE if t < 0.25 else Color(1.0, 0.92, 0.48)
				draw_rect(Rect2(float(-cross_len), -1.0, float(cross_len * 2), 2.0), c_ray)
				var v_len: int = int(roundf(float(cross_len) * 0.65))
				draw_rect(Rect2(-1.0, float(-v_len), 2.0, float(v_len * 2)), c_ray)
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_h: Vector2 = m["pos"] as Vector2
				var c_sp: Color = Color.WHITE if u < 0.40 else Color(1.0, 0.92, 0.48)
				if u < 0.55:
					_draw_glint_px(p_h.x, p_h.y, 2, Color.WHITE, c_sp)
				else:
					_px(p_h.x, p_h.y, c_sp, 1)
			return

		if mode == &"dust_puffs" or mode == &"death_beast":
			# Gumpalan asap piksel bergaya Saint11 (membesar -> berongga -> pecah jadi bintik halus)
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_d: Vector2 = m["pos"] as Vector2
				var r0: float = float(m.get("rad", 4.0))
				var c_hi: Color = m.get("c_hi", primary_col) as Color
				var c_mid: Color = m.get("c_mid", secondary_col) as Color
				var c_sh: Color = m.get("c_sh", accent_col) as Color
				if u < 0.55:
					var rr: float = r0 * lerpf(0.65, 1.25, u / 0.55)
					_draw_pixel_circle(p_d.x, p_d.y, rr, c_sh, false)
					_draw_pixel_circle(p_d.x - 0.6, p_d.y - 0.8, maxf(1.0, rr - 1.0), c_mid, false)
					if u < 0.35:
						_px(p_d.x - 1.0, p_d.y - 1.0, c_hi, 1)
				elif u < 0.82:
					_draw_pixel_circle(p_d.x, p_d.y, r0 * 1.15, c_mid, true)
				else:
					_px(p_d.x - 2.0, p_d.y, c_mid, 1)
					_px(p_d.x + 2.0, p_d.y - 1.0, c_sh, 1)
					_px(p_d.x, p_d.y + 1.0, c_hi, 1)
			return

		if mode == &"death_slime":
			# Tetesan lendir zamrud/racun memercik + gelembung lendir pecah jadi cincin
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_s: Vector2 = m["pos"] as Vector2
				var is_bub: bool = bool(m.get("bubble", false))
				if is_bub:
					var rb: float = float(m.get("rad", 3.2))
					if u < 0.62:
						_draw_pixel_circle(p_s.x, p_s.y, rb * lerpf(0.6, 1.15, u / 0.62), secondary_col, false)
						_px(p_s.x - 1.0, p_s.y - 1.0, Color.WHITE, 1)
					elif u < 0.88:
						_draw_pixel_circle(p_s.x, p_s.y, rb * 1.15, primary_col, true)
				else:
					var c_dr: Color = Color.WHITE if u < 0.14 else (primary_col if u < 0.58 else secondary_col)
					_px(p_s.x, p_s.y, c_dr, 2 if u < 0.45 else 1)
			return

		if mode == &"death_bone":
			# Serpihan tulang gading berputar (3x1 <-> 1x3) terpental dengan gravitasi
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_b: Vector2 = m["pos"] as Vector2
				var spin: int = int(elapsed * 18.0 + float(m.get("seed", 0))) % 2
				var c_bn: Color = Color.WHITE if u < 0.15 else (primary_col if u < 0.65 else secondary_col)
				if u < 0.72:
					if spin == 0:
						draw_rect(Rect2(roundf(p_b.x) - 1.0, roundf(p_b.y), 3.0, 1.0), c_bn)
					else:
						draw_rect(Rect2(roundf(p_b.x), roundf(p_b.y) - 1.0, 1.0, 3.0), c_bn)
				else:
					_px(p_b.x, p_b.y, secondary_col, 1)
			return

		if mode == &"death_spirit":
			# Roh / wisp: percikan lentera biru-ungu melayang spiral ke atas lalu lenyap
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var ang0: float = float(m.get("ang", 0.0))
				var ang: float = ang0 + u * 4.2
				var rr_sp: float = float(m.get("rad", 10.0)) * lerpf(0.75, 1.35, u)
				var px_sp: float = cos(ang) * rr_sp
				var py_sp: float = sin(ang) * rr_sp * 0.55 - u * 28.0
				var c_sp: Color = Color.WHITE if u < 0.28 else (primary_col if u < 0.68 else secondary_col)
				if u < 0.60 and bool(m.get("star", false)):
					_draw_glint_px(px_sp, py_sp, 2 if u < 0.35 else 1, Color.WHITE, c_sp)
				else:
					_px(px_sp, py_sp, c_sp, 2 if u < 0.35 else 1)
			return

		if mode == &"death_stone" or mode == &"death_frost" or mode == &"death_ember":
			# Bongkahan batu / kristal es / bara vulkanik terpental
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_st: Vector2 = m["pos"] as Vector2
				var c_st: Color = Color.WHITE if u < 0.16 else (primary_col if u < 0.52 else (secondary_col if u < 0.82 else accent_col))
				var sz_st: int = int(m.get("size", 2))
				if u > 0.62:
					sz_st = maxi(1, sz_st - 1)
				_px(p_st.x, p_st.y, c_st, sz_st)
				if mode == &"death_frost" and u < 0.48 and bool(m.get("glint", false)):
					_draw_glint_px(p_st.x, p_st.y, 2, Color.WHITE, primary_col)
			return

		if mode == &"impact_sword":
			# Silang tebasan tajam miring + garis kecepatan searah vektor (tanpa percikan api oranye!)
			var d_sw: Vector2 = dir_vec.normalized() if dir_vec.length_squared() > 0.001 else Vector2.RIGHT
			var diag1: Vector2 = d_sw.rotated(0.68)
			var diag2: Vector2 = d_sw.rotated(-0.68)
			if t < 0.58:
				var half_l: int = int(roundf(lerpf(10.0, 3.0, t / 0.58)))
				var c_cut: Color = Color.WHITE if t < 0.28 else secondary_col
				for s: int in range(-half_l, half_l + 1):
					_px(diag1.x * float(s), diag1.y * float(s), c_cut, 1)
					if abs(s) <= maxi(1, half_l - 3):
						_px(diag2.x * float(s), diag2.y * float(s), primary_col, 1)
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_m: Vector2 = m["pos"] as Vector2
				var v_m: Vector2 = m["vel"] as Vector2
				var cm: Color = primary_col if u < 0.45 else secondary_col
				_px(p_m.x, p_m.y, cm, 1)
				if u < 0.55 and v_m.length() > 14.0:
					var bp: Vector2 = p_m - v_m.normalized() * 2.0
					_px(bp.x, bp.y, secondary_col, 1)
			return

		if mode == &"impact_spear":
			# Garis tusukan menembus lurus + cincin kompresi sonic di titik masuk
			var d_sp: Vector2 = dir_vec.normalized() if dir_vec.length_squared() > 0.001 else Vector2.RIGHT
			var perp_sp: Vector2 = Vector2(-d_sp.y, d_sp.x)
			if t < 0.62:
				var front_l: int = int(roundf(lerpf(17.0, 22.0, t / 0.62)))
				var back_l: int = int(roundf(lerpf(5.0, 0.0, t / 0.62)))
				var c_needle: Color = Color.WHITE if t < 0.34 else primary_col
				for s: int in range(-back_l, front_l + 1):
					var q: Vector2 = d_sp * float(s)
					_px(q.x, q.y, c_needle, 1)
					if t < 0.30 and s >= 0 and s <= 7:
						_px(q.x + perp_sp.x, q.y + perp_sp.y, secondary_col, 1)
						_px(q.x - perp_sp.x, q.y - perp_sp.y, secondary_col, 1)
			if t < 0.52:
				var sr: float = lerpf(3.0, 9.5, t / 0.52)
				for k: int in 12:
					var a_k: float = TAU * float(k) / 12.0
					var ring_p: Vector2 = perp_sp * (cos(a_k) * sr) + d_sp * (sin(a_k) * sr * 0.36)
					_px(ring_p.x, ring_p.y, primary_col if t < 0.25 else secondary_col, 1)
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_m: Vector2 = m["pos"] as Vector2
				_px(p_m.x, p_m.y, primary_col if u < 0.5 else secondary_col, 1)
			return

		if mode == &"impact_axe":
			# Hantaman berat: palang kilat tebal + busur kejut patah + kerikil GRIT berbingkai gelap
			var d_ax: Vector2 = dir_vec.normalized() if dir_vec.length_squared() > 0.001 else Vector2.RIGHT
			var perp_ax: Vector2 = Vector2(-d_ax.y, d_ax.x)
			if t < 0.42:
				var bar_l: int = int(roundf(lerpf(11.0, 5.0, t / 0.42)))
				var c_bar: Color = Color.WHITE if t < 0.22 else accent_col
				for s: int in range(-bar_l, bar_l + 1):
					var q: Vector2 = perp_ax * float(s)
					_px(q.x, q.y, c_bar, 2 if abs(s) < 5 else 1)
			if t < 0.72:
				var ar: float = lerpf(5.0, 18.0, t / 0.72)
				_draw_pixel_ellipse(0.0, 2.0, ar, ar * 0.62, accent_col if t > 0.25 else Color.WHITE, t, 2 if t < 0.35 else 1, 0.2)
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_g: Vector2 = m["pos"] as Vector2
				var sz_g: int = 2 if u < 0.55 else 1
				_px(p_g.x - 0.5, p_g.y - 0.5, COL_OUTLINE_DARK, sz_g + 1)
				_px(p_g.x, p_g.y, accent_col if u < 0.45 else secondary_col, sz_g)
			return

		if mode == &"impact_holy":
			# Kilau prisma bintang 4-lengan + diagonal emas-cyan (Pedang Kristal & Cahaya)
			if t < 0.72:
				var arm_h: int = 7 if t < 0.24 else (5 if t < 0.48 else 2)
				_draw_glint_px(0.0, 0.0, arm_h, Color.WHITE, primary_col)
				if t < 0.48:
					var d_arm: int = 3 if t < 0.24 else 2
					for k: int in range(1, d_arm + 1):
						var cd: Color = accent_col if k == 1 else primary_col
						_px(float(k), float(k), cd, 1)
						_px(float(-k), float(k), cd, 1)
						_px(float(k), float(-k), cd, 1)
						_px(float(-k), float(-k), cd, 1)
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_h: Vector2 = m["pos"] as Vector2
				var is_gold: bool = bool(m.get("gold", false))
				var ch: Color = Color.WHITE if u < 0.25 else (accent_col if is_gold else primary_col)
				if u < 0.45 and bool(m.get("star", false)):
					_draw_glint_px(p_h.x, p_h.y, 2, Color.WHITE, ch)
				else:
					_px(p_h.x, p_h.y, ch, 1)
			return

		if mode == &"impact_burn":
			# Kilat bara api + percikan bara meliuk naik (EMBER)
			if t < 0.52:
				var arm_b: int = 5 if t < 0.24 else 3
				_draw_glint_px(0.0, 0.0, arm_b, Color.WHITE, COL_BURN_HOT)
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_e: Vector2 = m["pos"] as Vector2
				var sway: float = sin(elapsed * 22.0 + float(m.get("seed", 0))) * 1.6
				var ce: Color = Color.WHITE if u < 0.20 else (COL_BURN_HOT if u < 0.48 else (COL_BURN_MID if u < 0.78 else COL_BURN_DARK))
				_px(p_e.x + sway, p_e.y, ce, 2 if u < 0.42 else 1)
			return

		if mode == &"impact_poison":
			# Letupan gelembung racun hijau-ungu + spora
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_p: Vector2 = m["pos"] as Vector2
				var is_bub: bool = bool(m.get("bubble", false))
				var is_v: bool = bool(m.get("violet", false))
				var c_fill: Color = COL_POISON_VIOLET if is_v else COL_POISON_MID
				var c_hi: Color = COL_POISON_HI if not is_v else Color(0.84, 0.56, 1.0)
				if is_bub:
					var rb: float = float(m.get("rad", 3.0))
					if u < 0.58:
						_draw_pixel_circle(p_p.x, p_p.y, rb * lerpf(0.65, 1.15, u / 0.58), c_fill, false)
						_px(p_p.x - 1.0, p_p.y - 1.0, Color.WHITE, 1)
					elif u < 0.86:
						_draw_pixel_circle(p_p.x, p_p.y, rb * 1.15, c_hi, true)
				else:
					_px(p_p.x, p_p.y, c_hi if u < 0.5 else c_fill, 1)
			return

		if mode == &"impact_freeze":
			# Pecahan kristal es tajam 4-arah + bintang beku putih-cyan
			if t < 0.65:
				var arm_i: int = 5 if t < 0.28 else 3
				_draw_glint_px(0.0, 0.0, arm_i, Color.WHITE, COL_FREEZE_HI)
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var p_i: Vector2 = m["pos"] as Vector2
				var dir_i: Vector2 = m["dir"] as Vector2
				var seg: int = 5 if u < 0.42 else (3 if u < 0.72 else 1)
				for s: int in seg:
					var q: Vector2 = p_i + dir_i * float(s)
					_px(q.x, q.y, Color.WHITE if (s == seg - 1 or u < 0.22) else (COL_FREEZE_HI if s >= 1 else COL_FREEZE_MID), 1)
			return

		if mode == &"charge_spear_cyclone":
			# 8 jarum tusuk angin meluncur radial cepat untuk Charge Spin Tombak
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var dir_c: Vector2 = m["dir"] as Vector2
				var p_c: Vector2 = m["pos"] as Vector2
				var ln: int = 8 if u < 0.45 else (5 if u < 0.75 else 2)
				for s: int in ln:
					var q: Vector2 = p_c + dir_c * float(s)
					_px(q.x, q.y, Color.WHITE if s >= ln - 3 else primary_col, 1)
			return

		if mode == &"charge_crystal_prism":
			# Cincin prisma cyan-emas + bintang berputar untuk Charge Spin Pedang Kristal
			var ease_c: float = 1.0 - pow(1.0 - t, 2.0)
			var cur_r: float = lerpf(10.0, radius, ease_c)
			_draw_pixel_ellipse(0.0, 0.0, cur_r, cur_r * 0.66, COL_WHITE if t < 0.22 else COL_CRYSTAL, t, 2 if t < 0.35 else 1, t * 2.4)
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var ang: float = float(m["ang"]) + u * 4.2
				var rr: float = lerpf(8.0, radius * 1.08, u)
				var px_c: float = cos(ang) * rr
				var py_c: float = sin(ang) * rr * 0.66 - u * 6.0
				var is_g: bool = bool(m.get("gold", false))
				_draw_glint_px(px_c, py_c, 2 if u < 0.55 else 1, Color.WHITE, COL_GOLD_BRIGHT if is_g else COL_CRYSTAL)
			return

		if mode == &"charge_solar_cleave":
			# Busur Heavy Cleave Pedang Besar: cincin surya emas-perak lebar + bintang kembar berkilau
			var ease_gs: float = 1.0 - pow(1.0 - t, 2.0)
			var cur_r_gs: float = lerpf(12.0, radius, ease_gs)
			var rim_c_gs: Color = COL_WHITE if t < 0.20 else (COL_GOLD_BRIGHT if t < 0.60 else COL_STEEL_SILVER)
			_draw_pixel_ellipse(0.0, 2.0, cur_r_gs, cur_r_gs * 0.60, rim_c_gs, t, 2 if t < 0.42 else 1, t * 2.0)
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var ang: float = float(m["ang"]) + u * 3.6
				var rr: float = lerpf(10.0, radius * 1.06, u)
				var px_gs: float = cos(ang) * rr
				var py_gs: float = sin(ang) * rr * 0.60 - u * 4.0
				var is_gold_gs: bool = bool(m.get("gold", false))
				_draw_glint_px(px_gs, py_gs, 3 if u < 0.40 else (2 if u < 0.72 else 1), COL_WHITE, COL_GOLD_BRIGHT if is_gold_gs else COL_STEEL_SILVER)
			return

		if mode == &"charge_arcane_ring":
			# Cincin bintang ungu-emas Lumina untuk Charge Tongkat Penyihir Agung
			var ease_st: float = 1.0 - pow(1.0 - t, 2.0)
			var cur_r_st: float = lerpf(9.0, radius, ease_st)
			_draw_pixel_ellipse(0.0, 0.0, cur_r_st, cur_r_st * 0.64, COL_WHITE if t < 0.22 else COL_STAFF_ARCANE, t, 2 if t < 0.36 else 1, -t * 2.8)
			for m: Dictionary in motes:
				var u: float = clampf(elapsed / maxf(0.01, float(m.get("life", duration))), 0.0, 1.0)
				if u >= 1.0:
					continue
				var ang: float = float(m["ang"]) - u * 4.4
				var rr: float = lerpf(9.0, radius * 1.04, u)
				var px_st: float = cos(ang) * rr
				var py_st: float = sin(ang) * rr * 0.64 - u * 7.0
				var is_gold_st: bool = bool(m.get("gold", false))
				_draw_glint_px(px_st, py_st, 2 if u < 0.58 else 1, COL_WHITE, COL_GOLD_BRIGHT if is_gold_st else COL_STAFF_ARCANE)
			return


## Dekal & partikel retakan tanah piksel murni saat Golem menghantam tanah (Ground Slam & Punch Smash).
## Menggambar cekungan kawah pusat + cincin kerak amblas + 7-9 retakan bercabang Y-fork berbibir terang + bongkahan batu memantul,
## lalu menutup kembali dengan matriks Bayer 4x4 Dither tajam (0 #000000, 0 alpha blur, hemat CPU Android).
class GroundFissureNode extends Node2D:
	const BAYER_4X4: Array[int] = [
		0,  8,  2, 10,
		12, 4, 14,  6,
		3, 11,  1,  9,
		15, 7, 13,  5,
	]
	const COL_ABYSS: Color = Color(0.11, 0.086, 0.15, 1.0)    # #1c1626 (0 #000000!)
	const COL_TRENCH: Color = Color(0.24, 0.20, 0.29, 1.0)   # dinding celah batu
	const COL_RIM_HI: Color = Color(0.88, 0.78, 0.65, 1.0)   # bibir tanah terangkat terang
	const COL_RIM_MID: Color = Color(0.69, 0.59, 0.48, 1.0)  # bibir tanah sekunder
	const COL_EMBER_CORE: Color = Color(1.0, 0.94, 0.62, 1.0)
	const COL_EMBER_MID: Color = Color(0.94, 0.49, 0.16, 1.0)
	const COL_ICE_ABYSS: Color = Color(0.12, 0.24, 0.42, 1.0)
	const COL_ICE_RIM: Color = Color(0.84, 0.96, 1.0, 1.0)
	const RY_PERSP: float = 0.50

	var radius: float = 64.0
	var duration: float = 1.35
	var elapsed: float = 0.0
	var dir_vec: Vector2 = Vector2.RIGHT
	var is_directional: bool = false
	var is_ice: bool = false
	var _redraw_accum: float = 0.0
	var _cracks: Array[Dictionary] = []
	var _chunks: Array[Dictionary] = []

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = -1
		_build_geometry()
		set_process(true)
		queue_redraw()

	func _det_hash(seed_i: int) -> float:
		var v: float = sin(float(seed_i) * 12.9898 + position.x * 0.13 + position.y * 0.07) * 43758.5453
		return v - floorf(v)

	func _build_geometry() -> void:
		_cracks.clear()
		_chunks.clear()

		var base_ang: float = dir_vec.angle() if dir_vec.length_squared() > 0.001 else 0.0
		var crack_count: int = 5 if is_directional else 7
		for c_i: int in crack_count:
			var ang: float
			var len_scale: float = 1.0
			if is_directional:
				var fan: float = lerpf(-0.92, 0.92, float(c_i) / float(maxi(1, crack_count - 1)))
				ang = base_ang + fan + lerpf(-0.06, 0.06, _det_hash(c_i * 11 + 5))
				len_scale = lerpf(0.82, 1.16, 1.0 - absf(fan) * 0.48)
			else:
				ang = TAU * float(c_i) / float(crack_count) + 0.22 + lerpf(-0.09, 0.09, _det_hash(c_i * 13 + 1))
				# Buat urat samping kiri-kanan sedikit lebih panjang mengikuti rentang dua kepalan Golem
				var horiz_boost: float = 1.0 + absf(cos(ang)) * 0.18
				len_scale = lerpf(0.78, 0.98, _det_hash(c_i * 17 + 9)) * horiz_boost

			var max_r: float = radius * len_scale
			var seg_cnt: int = clampi(int(roundf(max_r / 10.5)), 4, 7)
			var pts: Array[Vector2] = [Vector2.ZERO]
			var cur_ang: float = ang
			var fork_pts: Array[Vector2] = []
			var fork_idx: int = maxi(2, int(roundf(float(seg_cnt) * 0.55)))
			for s_i: int in range(1, seg_cnt + 1):
				var frac: float = float(s_i) / float(seg_cnt)
				var bend_sign: float = 1.0 if ((s_i + c_i) % 2 == 0) else -1.0
				var bend_mag: float = lerpf(0.06, 0.13, _det_hash(c_i * 31 + s_i * 5))
				cur_ang += bend_sign * bend_mag
				var rr: float = max_r * frac
				var p_next: Vector2 = Vector2(cos(cur_ang) * rr, sin(cur_ang) * rr * RY_PERSP)
				pts.append(p_next)
				if s_i == fork_idx and max_r >= 28.0:
					var f_sign: float = -bend_sign
					var f_ang1: float = cur_ang + f_sign * 0.42
					var f_ang2: float = f_ang1 + f_sign * 0.12
					var r_f1: float = rr + max_r * 0.18
					var r_f2: float = rr + max_r * 0.32
					fork_pts.append(p_next)
					fork_pts.append(Vector2(cos(f_ang1) * r_f1, sin(f_ang1) * r_f1 * RY_PERSP))
					fork_pts.append(Vector2(cos(f_ang2) * r_f2, sin(f_ang2) * r_f2 * RY_PERSP))
			_cracks.append({
				"pts": pts,
				"fork": fork_pts,
				"fork_frac": float(fork_idx) / float(seg_cnt),
			})

		var chunk_cnt: int = 5 if is_directional else 8
		for k_i: int in chunk_cnt:
			var c_ang: float = (
				base_ang + lerpf(-0.95, 0.95, float(k_i) / float(maxi(1, chunk_cnt - 1)))
				if is_directional
				else TAU * float(k_i) / float(chunk_cnt) + 0.35
			)
			var dist0: float = radius * lerpf(0.14, 0.32, _det_hash(k_i * 29 + 2))
			var start_p: Vector2 = Vector2(cos(c_ang) * dist0, sin(c_ang) * dist0 * RY_PERSP)
			var out_spd: float = lerpf(26.0, 58.0, _det_hash(k_i * 37 + 4)) * (radius / 58.0)
			var ground_y: float = start_p.y + sin(c_ang) * lerpf(6.0, 16.0, _det_hash(k_i * 41)) * RY_PERSP
			_chunks.append({
				"pos": start_p,
				"vel": Vector2(cos(c_ang) * out_spd, sin(c_ang) * out_spd * RY_PERSP - lerpf(50.0, 86.0, _det_hash(k_i * 43))),
				"ground_y": ground_y,
				"bounced": false,
				"settled": false,
				"big": (k_i % 3 == 0),
			})

	func _process(delta: float) -> void:
		elapsed += delta
		if elapsed >= duration:
			queue_free()
			return
		var active_physics: bool = false
		for ch: Dictionary in _chunks:
			if bool(ch["settled"]):
				continue
			active_physics = true
			var p: Vector2 = ch["pos"] as Vector2
			var v: Vector2 = ch["vel"] as Vector2
			v.y += 340.0 * delta
			p += v * delta
			var gy: float = float(ch["ground_y"])
			if v.y > 0.0 and p.y >= gy:
				p.y = gy
				if not bool(ch["bounced"]):
					ch["bounced"] = true
					v.y = -absf(v.y) * 0.32
					v.x *= 0.55
				else:
					ch["settled"] = true
					v = Vector2.ZERO
			ch["pos"] = p
			ch["vel"] = v

		var step: float = 0.016 if (elapsed < 0.32 or active_physics) else 0.066
		_redraw_accum += delta
		if _redraw_accum >= step:
			_redraw_accum = 0.0
			queue_redraw()

	func _passes_bayer(ix: int, iy: int, keep_ratio: float) -> bool:
		if keep_ratio >= 0.99:
			return true
		if keep_ratio <= 0.01:
			return false
		var bx: int = posmod(ix, 4)
		var by: int = posmod(iy, 4)
		var thresh: float = (float(BAYER_4X4[by * 4 + bx]) + 0.5) / 16.0
		return keep_ratio > thresh

	func _px_dither(x: float, y: float, col: Color, keep_ratio: float) -> void:
		var ix: int = roundi(x)
		var iy: int = roundi(y)
		if not _passes_bayer(ix, iy, keep_ratio):
			return
		draw_rect(Rect2(float(ix), float(iy), 1.0, 1.0), col)

	func _draw_fissure_pass(
		p0: Vector2,
		p1: Vector2,
		width_px: int,
		layer_mode: int,
		col: Color,
		keep_ratio: float
	) -> void:
		var dist: float = p0.distance_to(p1)
		var steps: int = maxi(1, int(ceilf(dist)))
		var dv: Vector2 = p1 - p0
		var perp: Vector2 = Vector2(0.0, -1.0) if absf(dv.x) >= absf(dv.y) else Vector2(1.0 if dv.y >= 0.0 else -1.0, 0.0)
		for i: int in range(steps + 1):
			var p: Vector2 = p0.lerp(p1, float(i) / float(steps))
			if layer_mode == 0:
				# Lapis bawah: bibir tanah terangkat terang di sisi atas/luar + dinding parit batu
				var rim_d: float = 2.0 if width_px >= 3 else 1.0
				_px_dither(p.x + perp.x * rim_d, p.y + perp.y * rim_d, col, keep_ratio)
				if width_px >= 2:
					var wall_c: Color = COL_ICE_ABYSS if is_ice else COL_TRENCH
					_px_dither(p.x - perp.x, p.y - perp.y, wall_c, keep_ratio)
					if width_px >= 3:
						_px_dither(p.x + perp.x, p.y + perp.y, wall_c, keep_ratio)
			else:
				# Lapis atas: celah jurang gelap murni menyambung tanpa pernah tertutup rim segmen tetangga!
				_px_dither(p.x, p.y, col, keep_ratio)
				if width_px >= 3:
					_px_dither(p.x + perp.x, p.y + perp.y, COL_ABYSS if not is_ice else COL_ICE_ABYSS, keep_ratio)

	func _draw() -> void:
		var t: float = clampf(elapsed / maxf(0.01, duration), 0.0, 1.0)
		var prop: float = clampf(elapsed / 0.10, 0.0, 1.0)
		var fade_keep: float = 1.0 if t < 0.66 else clampf(1.0 - (t - 0.66) / 0.34, 0.0, 1.0)
		var c_dark: Color = COL_ICE_ABYSS if is_ice else COL_ABYSS
		var c_rim: Color = COL_ICE_RIM if is_ice else COL_RIM_HI
		var c_rim_sub: Color = COL_FREEZE_MID if is_ice else COL_RIM_MID

		# Dua pass terpisah (Pass 0 = bibir tanah terangkat & dinding batu; Pass 1 = inti celah jurang + urat bara)
		# agar inti celah retakan menyambung 100% bersih dari pusat bintang sampai ke ujung ranting!
		for pass_i: int in 2:
			# Simpul retakan pusat tak beraturan (bukan lingkaran hitam polos!)
			if pass_i == 0:
				for ox: int in range(-5, 6):
					for oy: int in range(-3, 4):
						if abs(ox) + abs(oy) * 2 <= 6:
							_px_dither(float(ox), float(oy) - 1.0, c_rim, fade_keep)
							_px_dither(float(ox), float(oy), COL_TRENCH if not is_ice else COL_ICE_ABYSS, fade_keep)
			else:
				for ox2: int in range(-4, 5):
					for oy2: int in range(-2, 3):
						if abs(ox2) + abs(oy2) * 2 <= 4:
							var center_hot: bool = (not is_ice) and elapsed < 0.20 and (abs(ox2) + abs(oy2) <= 2)
							var cc: Color = (COL_EMBER_CORE if elapsed < 0.09 else COL_EMBER_MID) if center_hot else c_dark
							_px_dither(float(ox2), float(oy2), cc, fade_keep)

			for cr: Dictionary in _cracks:
				var pts: Array = cr["pts"] as Array
				var seg_total: int = pts.size() - 1
				if seg_total <= 0:
					continue
				var reach_f: float = prop * float(seg_total)
				for s_i: int in seg_total:
					if float(s_i) >= reach_f:
						break
					var seg_u: float = float(s_i) / float(seg_total)
					var tip_keep: float = clampf(fade_keep * 1.18 - seg_u * (1.0 - fade_keep) * 0.55, 0.0, 1.0)
					if tip_keep <= 0.02:
						continue
					var p0: Vector2 = pts[s_i] as Vector2
					var p1: Vector2 = pts[s_i + 1] as Vector2
					var sub_t: float = clampf(reach_f - float(s_i), 0.0, 1.0)
					if sub_t < 1.0:
						p1 = p0.lerp(p1, sub_t)
					var w_px: int = 3 if (s_i == 0 and radius >= 46.0) else (2 if s_i <= 1 else 1)
					if pass_i == 0:
						_draw_fissure_pass(p0, p1, w_px, 0, c_rim if s_i < 2 else c_rim_sub, tip_keep)
					else:
						var hot_vein: bool = (not is_ice) and elapsed < 0.20 and s_i <= 1
						var core_col: Color = (COL_EMBER_CORE if (elapsed < 0.08 and s_i == 0) else COL_EMBER_MID) if hot_vein else c_dark
						_draw_fissure_pass(p0, p1, w_px, 1, core_col, tip_keep)

				var fork_pts: Array = cr["fork"] as Array
				var fork_frac: float = float(cr["fork_frac"])
				if fork_pts.size() >= 3 and prop > fork_frac:
					var f_prop: float = clampf((prop - fork_frac) / maxf(0.1, 1.0 - fork_frac), 0.0, 1.0)
					var f_keep: float = clampf(fade_keep * 1.05 - 0.22 * (1.0 - fade_keep), 0.0, 1.0)
					if f_keep > 0.02:
						var fp0: Vector2 = fork_pts[0] as Vector2
						var fp1: Vector2 = fork_pts[1] as Vector2
						var fp2: Vector2 = fork_pts[2] as Vector2
						var f_col: Color = c_rim_sub if pass_i == 0 else c_dark
						if f_prop <= 0.5:
							_draw_fissure_pass(fp0, fp0.lerp(fp1, f_prop * 2.0), 1, pass_i, f_col, f_keep)
						else:
							_draw_fissure_pass(fp0, fp1, 1, pass_i, f_col, f_keep)
							_draw_fissure_pass(fp1, fp1.lerp(fp2, (f_prop - 0.5) * 2.0), 1, pass_i, f_col, f_keep)

		# Bongkahan batu berfaset 3-warna yang terpental & mendarat di tepi retakan
		var ch_hi: Color = COL_ICE_RIM if is_ice else Color(0.74, 0.70, 0.68, 1.0)
		var ch_sh: Color = COL_FREEZE_MID if is_ice else Color(0.42, 0.37, 0.46, 1.0)
		for ch: Dictionary in _chunks:
			var cp: Vector2 = ch["pos"] as Vector2
			var is_big: bool = bool(ch["big"])
			var cx_i: float = roundf(cp.x)
			var cy_i: float = roundf(cp.y)
			if not _passes_bayer(int(cx_i), int(cy_i), fade_keep):
				continue
			if is_big:
				draw_rect(Rect2(cx_i - 2.0, cy_i - 2.0, 5.0, 4.0), c_dark)
				draw_rect(Rect2(cx_i - 1.0, cy_i - 1.0, 3.0, 2.0), ch_sh)
				draw_rect(Rect2(cx_i - 1.0, cy_i - 1.0, 2.0, 1.0), ch_hi)
			else:
				draw_rect(Rect2(cx_i - 1.0, cy_i - 1.0, 4.0, 3.0), c_dark)
				draw_rect(Rect2(cx_i, cy_i, 2.0, 1.0), ch_hi)
				draw_rect(Rect2(cx_i + 1.0, cy_i, 1.0, 1.0), ch_sh)


## T-27: Tanda peringatan serangan bos 100% pixel-art (Bayer 2x2 dither + gelombang isi + panah >>>, 0 Polygon2D/Line2D).
class BossTelegraphNode extends Node2D:
	var shape_kind: StringName = &"line"  # &"circle", &"cone", &"line"
	var dir: Vector2 = Vector2.RIGHT
	var duration: float = 0.45
	var elapsed: float = 0.0
	var radius: float = 56.0
	var half_rad: float = 0.35
	var reach: float = 115.0
	var dash_len: float = 64.0
	var half_width: float = 14.0
	var inner_ring_rad: float = 0.0
	var fan_half_rad: float = 0.0
	var fan_reach: float = 0.0
	var fan_col: Color = Color(0.56, 0.94, 1.0, 0.90)
	var fill_col: Color = Color(0.95, 0.24, 0.16, 0.45)
	var border_col: Color = Color(1.0, 0.42, 0.22, 0.95)
	var flash_col: Color = Color(1.0, 0.96, 0.78, 1.0)

	func cancel() -> void:
		if not is_queued_for_deletion():
			queue_free()

	func _init() -> void:
		material = NightLightFx.unshaded_material()

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		material = NightLightFx.unshaded_material()
		z_index = -1
		set_process(true)
		queue_redraw()

	func _process(delta: float) -> void:
		if DialogueBox.ref != null and is_instance_valid(DialogueBox.ref) and DialogueBox.ref.visible:
			return
		elapsed += delta
		if elapsed >= duration + 0.08:
			queue_free()
			return
		queue_redraw()

	func _px(x: float, y: float, col: Color, sz: float = 1.0) -> void:
		draw_rect(Rect2(roundf(x), roundf(y), sz, sz), col)

	func _draw_pixel_line(p0: Vector2, p1: Vector2, col: Color, dashed: bool = false, phase: int = 0) -> void:
		var dist: float = p0.distance_to(p1)
		var steps: int = maxi(2, int(ceilf(dist)))
		for i: int in range(steps + 1):
			if dashed and ((i + phase) % 4 >= 2):
				continue
			var p: Vector2 = p0.lerp(p1, float(i) / float(steps))
			_px(p.x, p.y, col)

	func _draw_ellipse_px(rx: float, ry: float, col: Color, dashed: bool = false, phase: int = 0) -> void:
		var steps: int = clampi(int(maxf(rx, ry) * 3.5), 24, 110)
		for i: int in steps:
			if dashed and ((i + phase) % 4 >= 2):
				continue
			var ang: float = TAU * float(i) / float(steps)
			_px(cos(ang) * rx, sin(ang) * ry, col)

	func _draw() -> void:
		var prog: float = clampf(elapsed / maxf(0.01, duration), 0.0, 1.0)
		var final_flash: bool = prog >= 0.80 and (int(elapsed * 26.0) % 2 == 0)
		var cur_border: Color = flash_col if final_flash else border_col
		var cur_fill: Color = Color(fill_col.r, fill_col.g, fill_col.b, lerpf(0.28, 0.56, prog))
		var dash_phase: int = int(elapsed * 18.0)

		if shape_kind == &"circle":
			var ry: float = radius * 0.78
			# Isi Bayer checkerboard 3-px piksel tajam
			var rx_i: int = int(ceilf(radius))
			var ry_i: int = int(ceilf(ry))
			var charge_r: float = radius * clampf(prog, 0.12, 1.0)
			for yy: int in range(-ry_i, ry_i + 1, 3):
				for xx: int in range(-rx_i, rx_i + 1, 3):
					var nx: float = float(xx) / maxf(1.0, radius)
					var ny: float = float(yy) / maxf(1.0, ry)
					var d2: float = nx * nx + ny * ny
					if d2 <= 0.96 and (((xx / 3 + yy / 3) & 1) == 0):
						var inside_wave: bool = sqrt(d2) * radius <= charge_r
						_px(float(xx), float(yy), border_col * Color(1, 1, 1, 0.55) if inside_wave else cur_fill, 2.0)
			# Gelombang pengisian bagian dalam menuju tepi
			_draw_ellipse_px(charge_r, charge_r * 0.78, flash_col if prog > 0.75 else border_col, false, 0)
			# Tepi luar putus-putus / berkedip
			_draw_ellipse_px(radius, ry, cur_border, not final_flash, dash_phase)
			_draw_ellipse_px(radius - 1.0, ry - 1.0, cur_border, true, dash_phase + 2)
			# Penanda kompas 4 sisi
			for ang_c: float in [0.0, PI * 0.5, PI, PI * 1.5]:
				var px_c: float = cos(ang_c) * (radius + 2.0)
				var py_c: float = sin(ang_c) * (ry + 2.0)
				_px(px_c, py_c, flash_col, 2.0)
			return

		if shape_kind == &"cone":
			var base_a: float = dir.angle()
			var p_left: Vector2 = Vector2(cos(base_a - half_rad), sin(base_a - half_rad)) * reach
			var p_right: Vector2 = Vector2(cos(base_a + half_rad), sin(base_a + half_rad)) * reach
			# Isi Bayer dither sektor kipas
			var r_step: int = 5
			var wave_r: float = reach * prog
			for rr_i: int in range(8, int(reach), r_step):
				var rr: float = float(rr_i)
				var arc_steps: int = maxi(4, int(rr * half_rad * 0.55))
				for ai: int in range(arc_steps + 1):
					if ((rr_i / r_step + ai) & 1) != 0:
						continue
					var a: float = lerpf(base_a - half_rad, base_a + half_rad, float(ai) / float(arc_steps))
					var c_pt: Color = border_col * Color(1, 1, 1, 0.58) if rr <= wave_r else cur_fill
					_px(cos(a) * rr, sin(a) * rr, c_pt, 2.0)
			# Gelombang lengkung pengisian bergerak keluar
			var w_steps: int = maxi(8, int(wave_r * half_rad * 1.8))
			for wi: int in range(w_steps + 1):
				var wa: float = lerpf(base_a - half_rad, base_a + half_rad, float(wi) / float(w_steps))
				_px(cos(wa) * wave_r, sin(wa) * wave_r, flash_col if prog > 0.72 else border_col)
			# Garis tepi kipas kiri, kanan, & busur luar
			_draw_pixel_line(Vector2.ZERO, p_left, cur_border, not final_flash, dash_phase)
			_draw_pixel_line(Vector2.ZERO, p_right, cur_border, not final_flash, dash_phase)
			var out_steps: int = maxi(12, int(reach * half_rad * 2.2))
			for oi: int in range(out_steps + 1):
				if not final_flash and ((oi + dash_phase) % 4 >= 2):
					continue
				var oa: float = lerpf(base_a - half_rad, base_a + half_rad, float(oi) / float(out_steps))
				_px(cos(oa) * reach, sin(oa) * reach, cur_border)
			if inner_ring_rad > 1.0:
				_draw_ellipse_px(inner_ring_rad, inner_ring_rad * 0.78, cur_border, not final_flash, dash_phase)
			return

		# &"line" — Koridor terjang lurus + panah chevron >>> bergerak maju!
		var d_n: Vector2 = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
		# Indikasi tambahan kipas 3 arah (mis. Ronin Fase 2 wind_blade ±14°, reach 130 px)
		if fan_half_rad > 0.0 and fan_reach > 1.0:
			var fan_base: float = d_n.angle()
			var fan_c: Color = flash_col if final_flash else fan_col
			var fan_wave_r: float = fan_reach * prog
			for ray_ang: float in [fan_base - fan_half_rad, fan_base, fan_base + fan_half_rad]:
				var ray_tip: Vector2 = Vector2(cos(ray_ang), sin(ray_ang)) * fan_reach
				_draw_pixel_line(Vector2.ZERO, ray_tip, fan_c, not final_flash, dash_phase)
			var f_out_steps: int = maxi(10, int(fan_reach * fan_half_rad * 2.0))
			for fi: int in range(f_out_steps + 1):
				if not final_flash and ((fi + dash_phase) % 4 >= 2):
					continue
				var fa: float = lerpf(fan_base - fan_half_rad, fan_base + fan_half_rad, float(fi) / float(f_out_steps))
				_px(cos(fa) * fan_reach, sin(fa) * fan_reach, fan_c)
			var f_w_steps: int = maxi(6, int(fan_wave_r * fan_half_rad * 1.6))
			for fw: int in range(f_w_steps + 1):
				var fwa: float = lerpf(fan_base - fan_half_rad, fan_base + fan_half_rad, float(fw) / float(f_w_steps))
				_px(cos(fwa) * fan_wave_r, sin(fwa) * fan_wave_r, flash_col if prog > 0.72 else fan_col)
		var perp: Vector2 = Vector2(-d_n.y, d_n.x)
		var c0: Vector2 = -perp * half_width
		var c1: Vector2 = d_n * dash_len - perp * half_width
		var c2: Vector2 = d_n * dash_len + perp * half_width
		var c3: Vector2 = perp * half_width
		var fill_dist: float = dash_len * prog
		# Bayer dither isi koridor
		for u_i: int in range(2, int(dash_len) - 1, 4):
			for v_i: int in range(-int(half_width) + 2, int(half_width) - 1, 4):
				if (((u_i / 4) + (v_i / 4)) & 1) != 0:
					continue
				var pt: Vector2 = d_n * float(u_i) + perp * float(v_i)
				var cp: Color = border_col * Color(1, 1, 1, 0.55) if float(u_i) <= fill_dist else cur_fill
				_px(pt.x, pt.y, cp, 2.0)
		# 3 panah chevron piksel (>>>) meluncur maju menunjukkan arah terjang bos!
		var chev_off: float = fposmod(elapsed * 42.0, 18.0)
		for k_c: int in 4:
			var dist_c: float = 8.0 + chev_off + float(k_c) * 18.0
			if dist_c >= dash_len - 4.0:
				continue
			var tip: Vector2 = d_n * dist_c
			var wing_l: Vector2 = d_n * (dist_c - 6.0) - perp * 6.0
			var wing_r: Vector2 = d_n * (dist_c - 6.0) + perp * 6.0
			_draw_pixel_line(wing_l, tip, flash_col, false, 0)
			_draw_pixel_line(wing_r, tip, flash_col, false, 0)
		# Bingkai koridor piksel putus-putus / menyala penuh menjelang terjang
		_draw_pixel_line(c0, c1, cur_border, not final_flash, dash_phase)
		_draw_pixel_line(c3, c2, cur_border, not final_flash, dash_phase)
		_draw_pixel_line(c1, c2, flash_col if prog > 0.72 else cur_border, false, 0)
		_draw_pixel_line(c0, c3, cur_border, true, dash_phase)


## R-06: Partikel serap mana biru-safir melengkung dari musuh yang terpukul masuk ke tubuh Arka.
class MpSiphonNode extends Node2D:
	var target: Node2D = null
	var orbs: Array[Dictionary] = []
	var elapsed: float = 0.0
	var duration: float = 0.28

	func _init() -> void:
		material = NightLightFx.unshaded_material()

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		material = NightLightFx.unshaded_material()
		z_index = 6
		set_process(true)
		queue_redraw()

	func _process(delta: float) -> void:
		elapsed += delta
		if elapsed >= duration:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var end_pos: Vector2 = Vector2.ZERO
		if target != null and is_instance_valid(target):
			end_pos = to_local(target.global_position + Vector2(0.0, -14.0))
		for orb: Dictionary in orbs:
			var life: float = float(orb["life"])
			var u: float = clampf(elapsed / maxf(0.01, life), 0.0, 1.0)
			if u >= 1.0:
				continue
			var ctrl: Vector2 = orb["ctrl"] as Vector2
			var ease_u: float = u * u * (3.0 - 2.0 * u)
			var q0: Vector2 = Vector2.ZERO.lerp(ctrl, ease_u)
			var q1: Vector2 = ctrl.lerp(end_pos, ease_u)
			var p: Vector2 = q0.lerp(q1, ease_u)
			var px_p: Vector2 = p.round()
			if u > 0.82:
				# Kilau + biru-putih sesaat tiba di dada Arka
				draw_rect(Rect2(px_p, Vector2.ONE), Color.WHITE)
				draw_rect(Rect2(px_p + Vector2(-1.0, 0.0), Vector2(3.0, 1.0)), Color(0.55, 0.92, 1.0))
				draw_rect(Rect2(px_p + Vector2(0.0, -1.0), Vector2(1.0, 3.0)), Color(0.55, 0.92, 1.0))
			else:
				draw_rect(Rect2(px_p, Vector2(2.0, 2.0)), Color(0.32, 0.72, 1.0))
				draw_rect(Rect2(px_p, Vector2.ONE), Color.WHITE)
				var prev_u: float = maxf(0.0, ease_u - 0.10)
				var tp: Vector2 = Vector2.ZERO.lerp(ctrl, prev_u).lerp(ctrl.lerp(end_pos, prev_u), prev_u).round()
				draw_rect(Rect2(tp, Vector2.ONE), Color(0.24, 0.56, 0.92))


## Aura penahanan Charge Attack: STREAK per senjata atau atlas angin berlapis.
class ChargeAuraNode extends Node2D:
	const PEAK_FRAME: int = 4
	const FULL_RATIO: float = 0.85
	const LAYER_NAMES: Array[StringName] = [
		&"L1_Back", &"L1_Front", &"L2_Back", &"L2_Front", &"L3_Back", &"L3_Front",
	]
	const LAYER_THRESHOLDS: Array[float] = [0.01, 0.01, 0.22, 0.22, 0.50, 0.50]

	var charge_type: int = 1:
		set(value):
			var next_type: int = 2 if value == 2 else 1
			if charge_type == next_type:
				return
			charge_type = next_type
			z_index = 0 if charge_type == 2 else 3
			_frame_cursor = float(PEAK_FRAME) if hold_ratio >= FULL_RATIO else 0.0
			if charge_type == 2:
				_ensure_type2_groups()
			_refresh_hold_visuals()
			queue_redraw()
	var hold_ratio: float = 0.0:
		set(value):
			var ratio: float = clampf(value, 0.0, 1.0)
			if ratio == hold_ratio:
				return
			if charge_type == 2 and hold_ratio < FULL_RATIO and ratio >= FULL_RATIO:
				# Puncak harus muncul sebelum pemicu otomatis, terlepas dari laju render.
				_frame_cursor = float(PEAK_FRAME)
			hold_ratio = ratio
			_refresh_hold_visuals()
	var weapon_style: StringName = &"sword"
	var _t: float = 0.0
	var _actor_parent: Node2D = null
	var _renderer_node: Node2D = null
	var _foot_pos: Vector2 = Vector2.ZERO
	var _back: Node2D = null
	var _front: Node2D = null
	var _layers: Array[Sprite2D] = []
	var _frame_cursor: float = 0.0
	var _atlas_frame: int = -1

	func set_charge_type(t: int) -> void:
		charge_type = t

	func attach_to_actor(actor_parent: Node2D, renderer_node: Node2D, foot_pos: Vector2 = Vector2.ZERO) -> void:
		_actor_parent = actor_parent
		_renderer_node = renderer_node
		_foot_pos = foot_pos
		if charge_type == 2:
			if _back == null:
				_ensure_type2_groups()
			else:
				_place_type2_groups()

	func clear_aura() -> void:
		hold_ratio = 0.0
		_t = 0.0

	func _ensure_type2_groups() -> void:
		if _back != null:
			return
		_layers.resize(LAYER_NAMES.size())
		_back = _create_type2_group(&"Back", [4, 2, 0])
		_front = _create_type2_group(&"Front", [1, 3, 5])
		_atlas_frame = -1
		_place_type2_groups()

	func _create_type2_group(group_name: StringName, rows: Array[int]) -> Node2D:
		var group: Node2D = Node2D.new()
		group.name = group_name
		group.z_index = 0
		group.z_as_relative = true
		group.show_behind_parent = false
		group.material = NightLightFx.unshaded_material()
		group.hide()
		add_child(group)
		for row: int in rows:
			var layer: Sprite2D = Sprite2D.new()
			layer.name = LAYER_NAMES[row]
			layer.texture = CHARGE_TYPE2_TEX
			layer.region_enabled = true
			layer.region_filter_clip_enabled = true
			layer.centered = false
			layer.offset = -CHARGE_TYPE2_ANCHOR
			layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			layer.material = NightLightFx.unshaded_material()
			layer.hide()
			group.add_child(layer)
			_layers[row] = layer
		return group

	func _place_type2_groups() -> void:
		var attach: bool = is_instance_valid(_actor_parent) \
			and is_instance_valid(_renderer_node) and _renderer_node.get_parent() == _actor_parent
		var host: Node2D = _actor_parent if attach else self
		for group: Node2D in [_back, _front]:
			if group.get_parent() != host:
				group.reparent(host, false)
			group.position = _foot_pos
		if attach:
			# Satu Z relatif menjaga pemilahan Y pada induk pemain di dunia.
			var index: int = _renderer_node.get_index()
			_actor_parent.move_child(_back, index - 1 if _back.get_index() < index else index)
			index = _renderer_node.get_index()
			_actor_parent.move_child(_front, index + 1 if _front.get_index() > index else index)

	func _type2_layer_tint(row: int) -> Color:
		match weapon_style:
			&"greatsword":
				return Color(0.95, 0.98, 1.0, 1.0) if (row == 2 or row == 3) else Color(1.0, 0.93, 0.62, 1.0)
			&"bow":
				return COL_BOW_WIND_HI if row >= 4 else COL_BOW_WIND
			&"staff":
				return COL_GOLD_BRIGHT if row >= 4 else COL_STAFF_ARCANE
			&"hammer":
				return Color(1.0, 0.78, 0.42, 1.0) if row <= 1 else COL_HAMMER_EMBER
			_:
				return COL_WHITE

	func _type2_flash_color() -> Color:
		match weapon_style:
			&"greatsword":
				return COL_GOLD_BRIGHT
			&"bow":
				return COL_BOW_WIND
			&"staff":
				return COL_STAFF_ARCANE
			&"hammer":
				return COL_HAMMER_EMBER
			_:
				return COL_ICE

	func _type2_speed_mult() -> float:
		match weapon_style:
			&"bow":
				return 1.30
			&"staff":
				return 1.10
			&"greatsword":
				return 0.95
			&"hammer":
				return 0.85
			_:
				return 1.0

	func _refresh_hold_visuals() -> void:
		visible = hold_ratio > 0.01
		set_process(visible)
		var atlas_active: bool = visible and charge_type == 2
		if atlas_active:
			_ensure_type2_groups()
		else:
			_frame_cursor = 0.0
		if _back != null:
			_back.visible = atlas_active
			_front.visible = atlas_active
			for row: int in _layers.size():
				var layer: Sprite2D = _layers[row]
				var threshold: float = LAYER_THRESHOLDS[row]
				layer.visible = atlas_active and hold_ratio >= threshold
				if layer.visible:
					var strength: float = inverse_lerp(threshold, FULL_RATIO, minf(hold_ratio, FULL_RATIO))
					var tint: Color = _type2_layer_tint(row)
					layer.modulate = Color(tint.r, tint.g, tint.b, lerpf(0.55, 1.0, strength))
			_update_atlas_frame()
		if charge_type == 1:
			queue_redraw()

	func _update_atlas_frame() -> void:
		var frame: int = floori(_frame_cursor)
		if frame == _atlas_frame:
			return
		_atlas_frame = frame
		for row: int in _layers.size():
			var origin: Vector2 = Vector2(frame, row) * CHARGE_TYPE2_CELL
			_layers[row].region_rect = Rect2(origin, CHARGE_TYPE2_CELL)
		if frame == PEAK_FRAME and hold_ratio >= FULL_RATIO and _back.is_inside_tree():
			SlashVfx._spawn_combat_light_flash(_back, Vector2.ZERO, _type2_flash_color(), 0.24, 0.90, 0.10)

	func _exit_tree() -> void:
		clear_aura()
		if _back == null or _back.get_parent() == self:
			return
		_back.queue_free()
		_front.queue_free()
		_back = null
		_front = null
		_layers.clear()

	func set_weapon_style(weapon_name: String) -> void:
		var next_style: StringName = &"sword"
		if (
			weapon_name == "knight_greatsword"
			or weapon_name == "royal_greatsword"
			or weapon_name == "greatsword"
			or weapon_name.contains("greatsword")
		):
			next_style = &"greatsword"
		elif (
			weapon_name == "hunter_bow"
			or weapon_name == "wind_longbow"
			or weapon_name == "bow"
			or weapon_name.contains("bow")
		):
			next_style = &"bow"
		elif (
			weapon_name == "academy_staff"
			or weapon_name == "archmage_staff"
			or weapon_name == "staff"
			or weapon_name == "archstaff"
			or weapon_name.contains("staff")
		):
			next_style = &"staff"
		elif weapon_name == "iron_hammer" or weapon_name == "hammer" or weapon_name.contains("hammer"):
			next_style = &"hammer"
		elif weapon_name == "battle_axe" or weapon_name == "wood_axe" or weapon_name == "axe":
			next_style = &"axe"
		elif weapon_name == "iron_spear" or weapon_name.contains("spear"):
			next_style = &"spear"
		elif weapon_name == "crystal_sword":
			next_style = &"crystal"
		if weapon_style != next_style:
			weapon_style = next_style
			if charge_type == 2:
				_refresh_hold_visuals()
			queue_redraw()

	func _init() -> void:
		material = NightLightFx.unshaded_material()

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		material = NightLightFx.unshaded_material()
		_refresh_hold_visuals()

	func _process(delta: float) -> void:
		if not is_finite(delta):
			return
		if charge_type == 2:
			var frames: int = CHARGE_TYPE2_FRAME_COUNT if hold_ratio >= FULL_RATIO else PEAK_FRAME
			_frame_cursor = fposmod(_frame_cursor + delta * lerpf(12.0, 15.0, hold_ratio) * _type2_speed_mult(), float(frames))
			_update_atlas_frame()
			return
		var speed_mult: float = 1.0
		match weapon_style:
			&"spear":
				speed_mult = 1.25
			&"axe":
				speed_mult = 0.85
			&"bow":
				speed_mult = 1.38
			&"staff":
				speed_mult = 1.12
			&"greatsword":
				speed_mult = 0.92
			&"hammer":
				speed_mult = 0.80
			_:
				speed_mult = 1.0
		_t = fposmod(_t + delta * lerpf(2.2, 4.6, hold_ratio) * speed_mult, TAU * 200.0)
		queue_redraw()

	func _draw() -> void:
		if charge_type == 2 or hold_ratio <= 0.01:
			return
		var center: Vector2 = Vector2(0.0, -13.0)
		var count: int = 4 if hold_ratio < 0.5 else 6
		if weapon_style == &"axe":
			# Kapak: tarikan berat ke bawah + debu/emas konvergensi lebar di sekitar kaki & gagang
			for i: int in count:
				var phase: float = fposmod(_t + float(i) / float(count), 1.0)
				var ang: float = TAU * float(i) / float(count) + 0.3
				var dir_v: Vector2 = Vector2(cos(ang) * 1.15, sin(ang) * 0.52)
				var r_out: float = lerpf(28.0, 8.0, pow(phase, 1.35))
				var seg_len: float = lerpf(5.0, 8.0, hold_ratio) * (1.0 - phase * 0.4)
				var col_s: Color = COL_GOLD_BRIGHT if (i % 2 == 0) else (COL_WHITE if phase > 0.55 else COL_GOLD_PALE)
				var steps: int = maxi(2, int(roundf(seg_len)))
				for s_i: int in steps:
					var p: Vector2 = Vector2(0.0, -7.0) + dir_v * (r_out + float(s_i))
					draw_rect(Rect2(roundf(p.x), roundf(p.y), 2.0 if s_i == 0 else 1.0, 1.0), col_s)
		elif weapon_style == &"greatsword":
			# Pedang Besar: aura emas-perak surya gagah & lebar mengelilingi tubuh & bilah
			var gs_count: int = 6 if hold_ratio < 0.5 else 8
			for i: int in gs_count:
				var phase: float = fposmod(_t + float(i) / float(gs_count), 1.0)
				var ang: float = TAU * float(i) / float(gs_count) + 0.2
				var dir_v: Vector2 = Vector2(cos(ang) * 1.22, sin(ang) * 0.58)
				var r_out: float = lerpf(30.0, 8.0, pow(phase, 1.35))
				var seg_len: float = lerpf(5.0, 9.0, hold_ratio) * (1.0 - phase * 0.35)
				var col_s: Color = (COL_WHITE if phase > 0.62 else COL_GOLD_BRIGHT) if (i % 2 == 0) else (COL_WHITE if phase > 0.58 else COL_STEEL_SILVER)
				var steps: int = maxi(2, int(roundf(seg_len)))
				for s_i: int in steps:
					var p: Vector2 = Vector2(0.0, -10.0) + dir_v * (r_out + float(s_i))
					draw_rect(Rect2(roundf(p.x), roundf(p.y), 2.0 if s_i == 0 else 1.0, 1.0), col_s)
		elif weapon_style == &"bow":
			# Busur: pusaran angin emerald-cyan berputar cepat khas Pemanah Rimba
			var bow_count: int = 5 if hold_ratio < 0.5 else 7
			for i: int in bow_count:
				var phase: float = fposmod(_t * 1.25 + float(i) / float(bow_count), 1.0)
				var ang: float = TAU * float(i) / float(bow_count) + _t * 2.2
				var r_out: float = lerpf(25.0, 7.0, pow(phase, 1.30))
				var seg_len: int = maxi(3, int(roundf(lerpf(4.0, 7.0, hold_ratio))))
				for s_i: int in seg_len:
					var a_s: float = ang - float(s_i) * 0.14
					var r_s: float = r_out + float(s_i) * 0.6
					var p: Vector2 = center + Vector2(cos(a_s) * r_s, sin(a_s) * r_s * 0.62)
					var col_s: Color = COL_WHITE if s_i == 0 else (COL_BOW_WIND_HI if s_i == 1 else COL_BOW_WIND)
					draw_rect(Rect2(roundf(p.x), roundf(p.y), 1.0, 1.0), col_s)
		elif weapon_style == &"staff":
			# Tongkat: cincin bintang ungu-emas Lumina mengorbit khas Penyihir Agung
			var st_count: int = 6 if hold_ratio < 0.5 else 8
			var orbit_r: float = lerpf(21.0, 14.0, hold_ratio)
			for i: int in st_count:
				var ang: float = TAU * float(i) / float(st_count) - _t * 1.6
				var p: Vector2 = center + Vector2(cos(ang) * orbit_r, sin(ang) * orbit_r * 0.58)
				var px_x: float = roundf(p.x)
				var px_y: float = roundf(p.y)
				var is_gold: bool = (i % 2 == 0)
				var star_c: Color = COL_GOLD_BRIGHT if is_gold else COL_STAFF_ARCANE
				draw_rect(Rect2(px_x, px_y, 1.0, 1.0), COL_WHITE)
				draw_rect(Rect2(px_x - 1.0, px_y, 1.0, 1.0), star_c)
				draw_rect(Rect2(px_x + 1.0, px_y, 1.0, 1.0), star_c)
				if hold_ratio >= 0.45:
					draw_rect(Rect2(px_x, px_y - 1.0, 1.0, 1.0), star_c)
					draw_rect(Rect2(px_x, px_y + 1.0, 1.0, 1.0), star_c)
		elif weapon_style == &"hammer":
			# Palu: bara perunggu-oranye berat mengumpul rendah di sekitar kaki & kepala palu
			for i: int in count:
				var phase: float = fposmod(_t + float(i) / float(count), 1.0)
				var ang: float = TAU * float(i) / float(count) + 0.35
				var dir_v: Vector2 = Vector2(cos(ang) * 1.18, sin(ang) * 0.48)
				var r_out: float = lerpf(28.0, 7.0, pow(phase, 1.35))
				var seg_len: float = lerpf(5.0, 8.0, hold_ratio) * (1.0 - phase * 0.35)
				var col_s: Color = COL_GOLD_PALE if phase > 0.65 else (COL_HAMMER_EMBER if (i % 2 == 0) else COL_HAMMER_BRONZE)
				var steps: int = maxi(2, int(roundf(seg_len)))
				for s_i: int in steps:
					var p: Vector2 = Vector2(0.0, -6.0) + dir_v * (r_out + float(s_i))
					draw_rect(Rect2(roundf(p.x), roundf(p.y), 2.0 if s_i == 0 else 1.0, 2.0 if s_i == 0 else 1.0), col_s)
		elif weapon_style == &"spear":
			# Tombak: jarum angin horizontal rapat & fokus meluncur masuk dengan cepat
			for i: int in count:
				var phase: float = fposmod(_t * 1.15 + float(i) / float(count), 1.0)
				var side_x: float = -1.0 if (i % 2 == 0) else 1.0
				var row_y: float = -18.0 + float(i % 3) * 5.0
				var x_cur: float = side_x * lerpf(27.0, 7.0, pow(phase, 1.55))
				var ln: int = maxi(3, int(roundf(lerpf(5.0, 9.0, hold_ratio) * (1.0 - phase * 0.35))))
				var col_s: Color = COL_WHITE if phase > 0.45 else COL_ICE
				for s_i: int in ln:
					draw_rect(Rect2(roundf(x_cur + side_x * float(s_i)), roundf(row_y), 1.0, 1.0), col_s)
		else:
			# Pedang & Pedang Kristal: garis STREAK konvergensi mengelilingi tubuh (Kristal = cyan + emas)
			for i: int in count:
				var phase: float = fposmod(_t + float(i) / float(count), 1.0)
				var ang: float = TAU * float(i) / float(count) + 0.45
				var dir_v: Vector2 = Vector2(cos(ang), sin(ang) * 0.68)
				var r_out: float = lerpf(24.0, 7.0, pow(phase, 1.45))
				var seg_len: float = lerpf(4.0, 7.0, hold_ratio) * (1.0 - phase * 0.45)
				var col_s: Color
				if weapon_style == &"crystal":
					col_s = COL_GOLD_PALE if (i % 2 == 0 and hold_ratio >= 0.65) else (COL_WHITE if phase > 0.5 else COL_CRYSTAL)
				else:
					col_s = COL_GOLD_PALE if (hold_ratio >= 0.90 and i % 2 == 0) else (COL_WHITE if phase > 0.45 else COL_ICE)
				var steps: int = maxi(2, int(roundf(seg_len)))
				for s_i: int in steps:
					var p: Vector2 = center + dir_v * (r_out + float(s_i))
					draw_rect(Rect2(roundf(p.x), roundf(p.y), 1.0, 1.0), col_s)

		# Kilau bintang 4-lengan (+) tajam di sisi senjata saat charge penuh (>= 88%)
		if hold_ratio >= 0.88:
			var pulse: float = fposmod(_t * 1.8, 1.0)
			var arm: int = 4 if pulse < 0.45 else 2
			var gp: Vector2 = Vector2(9.0, -14.0)
			var edge_c: Color = COL_GOLD_BRIGHT
			match weapon_style:
				&"crystal":
					edge_c = COL_CRYSTAL
				&"spear":
					edge_c = COL_ICE
				&"bow":
					edge_c = COL_BOW_WIND
				&"staff":
					edge_c = COL_STAFF_ARCANE
				&"hammer":
					edge_c = COL_HAMMER_EMBER
				_:
					edge_c = COL_GOLD_BRIGHT
			draw_rect(Rect2(gp.x, gp.y, 1.0, 1.0), COL_WHITE)
			for d: int in range(1, arm + 1):
				var cg: Color = COL_WHITE if d <= 1 else edge_c
				draw_rect(Rect2(gp.x - float(d), gp.y, 1.0, 1.0), cg)
				draw_rect(Rect2(gp.x + float(d), gp.y, 1.0, 1.0), cg)
				draw_rect(Rect2(gp.x, gp.y - float(d), 1.0, 1.0), cg)
				draw_rect(Rect2(gp.x, gp.y + float(d), 1.0, 1.0), cg)
			if weapon_style == &"crystal":
				var gp2: Vector2 = Vector2(-10.0, -19.0)
				draw_rect(Rect2(gp2.x, gp2.y, 1.0, 1.0), COL_WHITE)
				draw_rect(Rect2(gp2.x - 2.0, gp2.y, 5.0, 1.0), COL_GOLD_PALE)
				draw_rect(Rect2(gp2.x, gp2.y - 2.0, 1.0, 5.0), COL_GOLD_PALE)
			elif weapon_style == &"greatsword":
				var gp2_gs: Vector2 = Vector2(-11.0, -18.0)
				draw_rect(Rect2(gp2_gs.x, gp2_gs.y, 1.0, 1.0), COL_WHITE)
				draw_rect(Rect2(gp2_gs.x - 2.0, gp2_gs.y, 5.0, 1.0), COL_STEEL_SILVER)
				draw_rect(Rect2(gp2_gs.x, gp2_gs.y - 2.0, 1.0, 5.0), COL_STEEL_SILVER)
			elif weapon_style == &"staff":
				var gp2_st: Vector2 = Vector2(-10.0, -20.0)
				draw_rect(Rect2(gp2_st.x, gp2_st.y, 1.0, 1.0), COL_WHITE)
				draw_rect(Rect2(gp2_st.x - 2.0, gp2_st.y, 5.0, 1.0), COL_GOLD_BRIGHT)
				draw_rect(Rect2(gp2_st.x, gp2_st.y - 2.0, 1.0, 5.0), COL_GOLD_BRIGHT)


static func create_charge_aura(p_charge_type: int = 1) -> ChargeAuraNode:
	var aura: ChargeAuraNode = ChargeAuraNode.new()
	aura.z_index = 3
	aura.visible = false
	aura.set_charge_type(p_charge_type)
	return aura


static func _get_swing_frames() -> SpriteFrames:
	if _swing_frames != null:
		return _swing_frames
	var sf: SpriteFrames = SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	for row: int in 5:
		var anim_name: StringName = StringName("swing_%d" % row)
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, 30.0)
		sf.set_animation_loop(anim_name, false)
		for col: int in 4:
			var atlas: AtlasTexture = AtlasTexture.new()
			atlas.atlas = SWING_TEX
			atlas.region = Rect2(col * 48, row * 36, 48, 36)
			sf.add_frame(anim_name, atlas)
	_swing_frames = sf
	return _swing_frames


static func _get_spell_frames() -> SpriteFrames:
	if _spell_frames != null:
		return _spell_frames
	var sf: SpriteFrames = SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var spell_names: Array[StringName] = [&"fire", &"venom", &"nova", &"heal", &"holy"]
	for row: int in spell_names.size():
		var anim_name: StringName = spell_names[row]
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, 13.0)
		sf.set_animation_loop(anim_name, false)
		for col: int in 4:
			var atlas: AtlasTexture = AtlasTexture.new()
			atlas.atlas = SPELL_TEX
			atlas.region = Rect2(col * 48, row * 48, 48, 48)
			sf.add_frame(anim_name, atlas)
	_spell_frames = sf
	return _spell_frames


static func _get_impact_frames() -> SpriteFrames:
	if _impact_frames != null:
		return _impact_frames
	var sf: SpriteFrames = SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	for row: int in 2:
		var anim_name: StringName = StringName("hit_%d" % row)
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, 28.0)
		sf.set_animation_loop(anim_name, false)
		for col: int in 5:
			var atlas: AtlasTexture = AtlasTexture.new()
			atlas.atlas = IMPACT_TEX
			atlas.region = Rect2(col * 48, row * 36, 48, 36)
			sf.add_frame(anim_name, atlas)
	_impact_frames = sf
	return _impact_frames


static func _get_spin_frames() -> SpriteFrames:
	if _spin_frames != null:
		return _spin_frames
	var sf: SpriteFrames = SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var specs: Array[Array] = [
		[&"spin", 0],
		[&"spin_front", 0],
		[&"spin_back", 1],
	]
	for spec: Array in specs:
		var an: StringName = spec[0] as StringName
		var row_i: int = int(spec[1])
		sf.add_animation(an)
		sf.set_animation_speed(an, 22.0)
		sf.set_animation_loop(an, false)
		for col: int in 7:
			var atlas: AtlasTexture = AtlasTexture.new()
			atlas.atlas = SPIN_TEX
			atlas.region = Rect2(col * 84, row_i * 48, 84, 48)
			sf.add_frame(an, atlas)
	_spin_frames = sf
	return _spin_frames


static func _get_fire_burst_frames() -> SpriteFrames:
	if _fire_burst_frames != null:
		return _fire_burst_frames
	var sf: SpriteFrames = SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	sf.add_animation(&"burst")
	sf.set_animation_speed(&"burst", 22.0)
	sf.set_animation_loop(&"burst", false)
	for col: int in 6:
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = FIRE_BURST_TEX
		atlas.region = Rect2(col * 36, 0, 36, 36)
		sf.add_frame(&"burst", atlas)
	_fire_burst_frames = sf
	return _fire_burst_frames


static func _make_sprite(frames: SpriteFrames, pos: Vector2, z_ord: int) -> SlashVfx:
	var vfx: SlashVfx = SlashVfx.new()
	vfx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vfx.material = NightLightFx.unshaded_material()
	vfx.sprite_frames = frames
	vfx.position = pos.round()
	vfx.z_index = z_ord
	return vfx


static func _spawn_mote_burst(
	parent: Node,
	pos: Vector2,
	base_dir: Vector2,
	count: int,
	spread_rad: float,
	speed_min: float,
	speed_max: float,
	cols: Array[Color],
	life: float = 0.22,
	z_ord: int = 4,
	grav: float = 0.0,
	streak: bool = true,
	size_px: int = 1,
	is_dust_or_grit: bool = false
) -> void:
	if parent == null or count <= 0:
		return
	var fx: PixelVfxCanvas = PixelVfxCanvas.new()
	fx.mode = &"motes"
	fx.force_shaded = is_dust_or_grit
	fx.position = pos.round()
	fx.duration = life
	fx.z_index = z_ord
	fx.primary_col = cols[0] if not cols.is_empty() else COL_WHITE
	fx.secondary_col = cols[mini(1, cols.size() - 1)] if not cols.is_empty() else COL_ICE
	var base_ang: float = base_dir.angle() if base_dir.length_squared() > 0.001 else 0.0
	for i: int in count:
		var f: float = (float(i) + 0.5) / float(count) - 0.5
		var ang: float = base_ang + f * spread_rad * 2.0 + sin(float(i) * 2.7) * 0.14
		var spd: float = lerpf(speed_min, speed_max, fposmod(float(i) * 0.37 + 0.21, 1.0))
		fx.motes.append({
			"pos": Vector2(cos(ang), sin(ang)) * 2.0,
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"life": life * lerpf(0.75, 1.0, fposmod(float(i) * 0.53, 1.0)),
			"cols": cols,
			"grav": grav,
			"drag": 4.2 if grav == 0.0 else 2.2,
			"streak": streak,
			"size": size_px,
		})
	parent.add_child(fx)


static func spawn_swing(parent: Node, world_pos: Vector2, dir: Vector2, combo_step: int) -> void:
	if parent == null:
		return
	var d: Vector2 = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	var row: int = 4 if combo_step >= 5 else (3 if combo_step == 4 else clampi(combo_step - 1, 0, 2))
	var vfx: SlashVfx = _make_sprite(_get_swing_frames(), world_pos, 3)
	vfx.rotation = d.angle()
	vfx.flip_v = d.x < -0.1
	vfx.offset = Vector2(9.0, 0.0)
	vfx.scale = Vector2(1.15, 1.15) if combo_step >= 3 else Vector2.ONE
	parent.add_child(vfx)
	vfx.animation_finished.connect(vfx.queue_free)
	vfx.play(StringName("swing_%d" % row))
	EnvImpactVfx.spawn_pixel_slash(parent, world_pos, d, combo_step, "sword")
	var is_heavy: bool = combo_step >= 3
	_spawn_surrounding_slash_fx(parent, world_pos, d, is_heavy)
	_spawn_combat_light_flash(
		parent,
		world_pos + d * 10.0,
		COL_STEEL_SILVER if is_heavy else Color(0.42, 0.82, 1.0, 1.0),
		0.72 if is_heavy else 0.48,
		1.05 if is_heavy else 0.78,
		0.12 if is_heavy else 0.09
	)


## Tusukan tombak aerodinamis (Mach-Cone + 1 cincin kompresi), menggantikan Line2D lama.
static func spawn_thrust(parent: Node, world_pos: Vector2, dir: Vector2, z_ord: int = 3) -> void:
	if parent == null:
		return
	var d: Vector2 = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	var vfx: SlashVfx = _make_sprite(_get_swing_frames(), world_pos, z_ord)
	vfx.rotation = d.angle()
	# Geser ke depan agar kerucut Mach keluar bersih dari gagang/ujung tombak, bukan menutup dada!
	vfx.offset = Vector2(19.0, 0.0)
	parent.add_child(vfx)
	vfx.animation_finished.connect(vfx.queue_free)
	vfx.play(&"swing_3")
	_spawn_mote_burst(
		parent, world_pos + d * 20.0, d, 4, 0.35, 55.0, 95.0,
		[COL_WHITE, COL_ICE], 0.16, z_ord, 0.0, true, 1
	)


static func _is_heavy_weapon_class(weapon_type: String, weapon_id: StringName = &"") -> bool:
	if weapon_type == "axe" or weapon_type == "hammer" or weapon_type == "greatsword":
		return true
	if (weapon_type == "sword" or weapon_type == "") and weapon_id != &"":
		return String(weapon_id).contains("greatsword")
	return false


## Aksen serangan per jenis senjata yang melengkapi PlayerRig & RigTrail tanpa tumpang tindih.
static func spawn_weapon_accent(
	parent: Node,
	world_pos: Vector2,
	dir: Vector2,
	combo_step: int,
	weapon_type: String,
	weapon_id: StringName = &""
) -> void:
	if parent == null:
		return
	var wid: StringName = weapon_id
	if wid == &"" and weapon_type != "unarmed" and GameStateStore.ref != null:
		wid = GameStateStore.ref.equipped_weapon_id
	var is_heavy_class: bool = _is_heavy_weapon_class(weapon_type, wid)
	var is_heavy_w: bool = combo_step >= 3 or is_heavy_class
	if weapon_type != "unarmed":
		EnvImpactVfx.spawn_pixel_slash(parent, world_pos, dir, combo_step, "greatsword" if is_heavy_class and weapon_type == "sword" else weapon_type)
	_spawn_surrounding_slash_fx(parent, world_pos, dir, is_heavy_w)
	_spawn_combat_light_flash(
		parent,
		world_pos + (dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT) * 10.0,
		COL_STEEL_SILVER if is_heavy_w else Color(0.45, 0.84, 1.0, 1.0),
		0.68 if is_heavy_w else 0.45,
		0.95 if is_heavy_w else 0.72,
		0.11 if is_heavy_w else 0.085
	)
	var is_crystal: bool = wid == &"crystal_sword"
	var is_steel: bool = wid == &"steel_sword"
	var d: Vector2 = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	var z_ord: int = -1 if d.y < -0.35 else 4
	var tip_pos: Vector2 = world_pos + d * 14.0

	if combo_step < 3:
		# Pukulan 1 & 2: aksen tajam berbeda per kelas & tingkatan senjata (RigTrail tetap jadi bintang utama!)
		if is_heavy_class:
			# Kapak / Palu / Pedang Besar kombo 1-2: serpihan angin berat + debu bawah mengikuti bobot ayunan
			_spawn_mote_burst(parent, tip_pos, d, 5, 0.95, 44.0, 82.0, [COL_WHITE, COL_GOLD_PALE], 0.19, z_ord)
			_spawn_mote_burst(
				parent, world_pos + Vector2(0.0, 7.0) + d * 12.0, Vector2(0.0, -1.0), 3, 1.1, 22.0, 46.0,
				[Color(0.88, 0.80, 0.66), Color(0.62, 0.52, 0.38)], 0.22, z_ord, 150.0, false, 1, true
			)
		elif weapon_type == "sword":
			var glint: PixelVfxCanvas = PixelVfxCanvas.new()
			glint.mode = &"glint"
			glint.position = tip_pos.round()
			glint.duration = 0.15 if is_crystal else 0.12
			glint.z_index = z_ord
			glint.primary_col = COL_WHITE
			glint.secondary_col = COL_CRYSTAL if is_crystal else COL_ICE
			parent.add_child(glint)
			if is_crystal:
				_spawn_mote_burst(parent, tip_pos, d, 5, 0.85, 44.0, 82.0, [COL_WHITE, COL_CRYSTAL, COL_GOLD_PALE], 0.20, z_ord)
			elif is_steel:
				_spawn_mote_burst(parent, tip_pos, d, 4, 0.72, 44.0, 78.0, [COL_WHITE, COL_ICE], 0.17, z_ord)
			else:
				_spawn_mote_burst(parent, tip_pos, d, 3, 0.75, 38.0, 68.0, [COL_WHITE, COL_ICE], 0.16, z_ord)
		elif weapon_type == "spear":
			# Tombak kombo 1-2: garis tusukan angin fokus di depan ujung tombak
			var fx_sp: PixelVfxCanvas = PixelVfxCanvas.new()
			fx_sp.mode = &"impact_spear"
			fx_sp.position = (world_pos + d * 12.0).round()
			fx_sp.dir_vec = d
			fx_sp.duration = 0.14
			fx_sp.z_index = z_ord
			fx_sp.primary_col = COL_WHITE
			fx_sp.secondary_col = COL_ICE
			parent.add_child(fx_sp)
			_spawn_mote_burst(parent, tip_pos + d * 6.0, d, 4, 0.30, 62.0, 102.0, [COL_WHITE, COL_ICE], 0.15, z_ord)
		else:
			# Tangan kosong (unarmed): percikan angin tinju cepat
			_spawn_mote_burst(parent, tip_pos, d, 3, 0.55, 42.0, 74.0, [COL_WHITE, COL_ICE], 0.14, z_ord)
		return

	# Pukulan Penutup (Combo 3 Finisher): klimaks tegas & berbeda per jenis senjata!
	if is_heavy_class:
		# Hantaman kapak berat: sabit emas-putih besar + cincin kejut tanah ganda + kerikil debu memantul (GRIT)
		var vfx_a: SlashVfx = _make_sprite(_get_swing_frames(), world_pos + d * 10.0, z_ord)
		vfx_a.rotation = d.angle()
		vfx_a.flip_v = d.x < -0.1
		vfx_a.offset = Vector2(11.0, 0.0)
		vfx_a.scale = Vector2(1.18, 1.18)
		parent.add_child(vfx_a)
		vfx_a.animation_finished.connect(vfx_a.queue_free)
		vfx_a.play(&"swing_4")
		var slam_pos: Vector2 = world_pos + Vector2(0.0, 8.0) + d * 18.0
		spawn_aoe_ring(parent, slam_pos, 24.0, COL_GOLD_PALE)
		spawn_aoe_ring(parent, slam_pos, 13.0, COL_WHITE)
		_spawn_mote_burst(
			parent, slam_pos, Vector2(0.0, -1.0), 8, 1.38, 38.0, 78.0,
			[COL_WHITE, Color(0.90, 0.82, 0.68), Color(0.66, 0.54, 0.38)],
			0.30, 4, 195.0, false, 2, true
		)
	elif weapon_type == "spear":
		# Finisher tombak: tusukan tembus panjang + cincin sonic + sapuan emas-putih
		var vfx_sp: SlashVfx = _make_sprite(_get_swing_frames(), world_pos + d * 10.0, z_ord)
		vfx_sp.rotation = d.angle()
		vfx_sp.flip_v = d.x < -0.1
		vfx_sp.offset = Vector2(14.0, 0.0)
		parent.add_child(vfx_sp)
		vfx_sp.animation_finished.connect(vfx_sp.queue_free)
		vfx_sp.play(&"swing_3")
		var fx_fin_sp: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_fin_sp.mode = &"impact_spear"
		fx_fin_sp.position = (world_pos + d * 16.0).round()
		fx_fin_sp.dir_vec = d
		fx_fin_sp.duration = 0.22
		fx_fin_sp.z_index = z_ord
		fx_fin_sp.primary_col = COL_GOLD_PALE
		fx_fin_sp.secondary_col = COL_ICE
		parent.add_child(fx_fin_sp)
		_spawn_mote_burst(parent, tip_pos + d * 10.0, d, 6, 0.42, 65.0, 112.0, [COL_WHITE, COL_GOLD_PALE, COL_ICE], 0.20, z_ord)
	elif weapon_type == "unarmed" or weapon_type == "":
		# Finisher uppercut tangan kosong: kilau bintang + cincin udara patah + percikan angin
		var glint_u: PixelVfxCanvas = PixelVfxCanvas.new()
		glint_u.mode = &"glint"
		glint_u.position = tip_pos.round()
		glint_u.duration = 0.16
		glint_u.z_index = z_ord
		glint_u.primary_col = COL_WHITE
		glint_u.secondary_col = COL_GOLD_BRIGHT
		parent.add_child(glint_u)
		spawn_aoe_ring(parent, tip_pos, 15.0, COL_GOLD_PALE)
		_spawn_mote_burst(parent, tip_pos, d, 5, 1.0, 45.0, 82.0, [COL_WHITE, COL_GOLD_PALE], 0.18, z_ord)
	else:
		# Finisher pedang (bedakan Pedang Kristal bercahaya prisma vs pedang baja/besi/awal!)
		var vfx_sw: SlashVfx = _make_sprite(_get_swing_frames(), world_pos + d * 12.0, z_ord)
		vfx_sw.rotation = d.angle()
		vfx_sw.flip_v = d.x < -0.1
		vfx_sw.offset = Vector2(11.0, 0.0)
		vfx_sw.scale = Vector2(1.10, 1.10) if is_crystal else Vector2(1.0, 1.0)
		if is_crystal:
			vfx_sw.modulate = Color(0.84, 0.98, 1.0, 1.0)
		parent.add_child(vfx_sw)
		vfx_sw.animation_finished.connect(vfx_sw.queue_free)
		vfx_sw.play(&"swing_4")
		if is_crystal:
			var prism: PixelVfxCanvas = PixelVfxCanvas.new()
			prism.mode = &"impact_holy"
			prism.position = (tip_pos + d * 8.0).round()
			prism.duration = 0.24
			prism.z_index = z_ord
			prism.primary_col = COL_CRYSTAL
			prism.accent_col = COL_GOLD_BRIGHT
			for i: int in 6:
				var a_p: float = d.angle() + lerpf(-0.95, 0.95, float(i) / 5.0)
				prism.motes.append({
					"pos": Vector2.ZERO,
					"vel": Vector2(cos(a_p), sin(a_p)) * (56.0 + float(i % 2) * 28.0),
					"life": 0.22,
					"gold": (i % 2 == 0),
					"star": (i % 3 == 0),
					"drag": 3.5,
				})
			parent.add_child(prism)
			spawn_aoe_ring(parent, tip_pos + d * 6.0, 16.0, COL_CRYSTAL)
		else:
			_spawn_mote_burst(parent, tip_pos + d * 6.0, d, 6, 1.05, 45.0, 88.0, [COL_WHITE, COL_GOLD_PALE, COL_GOLD_BRIGHT], 0.20, z_ord)


## Dampak pukulan searah vektor serangan, dibedakan per senjata (sword/spear/axe) & elemen (burn/poison/freeze/holy).
## Serangan fisik normal bebas percikan api oranye (hanya putih + biru es tajam; crit = emas).
static func spawn_impact(
	parent: Node,
	world_pos: Vector2,
	is_crit: bool,
	hit_dir: Vector2 = Vector2.RIGHT,
	weapon_type: String = "",
	element_id: StringName = &""
) -> void:
	if parent == null:
		return
	var d: Vector2 = hit_dir.normalized() if hit_dir.length_squared() > 0.001 else Vector2.RIGHT
	var is_heavy_imp: bool = _is_heavy_weapon_class(weapon_type)
	var vfx: SlashVfx = _make_sprite(_get_impact_frames(), world_pos, 5)
	vfx.rotation = d.angle()
	# Geser offset agar titik kontak (14..17, 18) jatuh tepat di badan musuh & ledakan menyembur searah d
	vfx.offset = Vector2(8.0 if not is_crit else 6.0, 0.0)
	var base_sc: float = 1.14 if is_crit else (1.06 if is_heavy_imp else 0.95)
	vfx.scale = Vector2(base_sc, base_sc)
	var is_fire_el: bool = element_id == &"burn" or element_id == &"fire"
	match element_id:
		&"burn", &"fire":
			vfx.modulate = Color(1.0, 0.72, 0.42, 1.0)
		&"poison":
			vfx.modulate = Color(0.68, 1.0, 0.56, 1.0)
		&"freeze":
			vfx.modulate = Color(0.72, 0.96, 1.0, 1.0)
		&"holy":
			vfx.modulate = Color(0.92, 0.98, 1.0, 1.0)
	parent.add_child(vfx)
	vfx.animation_finished.connect(vfx.queue_free)
	vfx.play(&"hit_1" if is_crit else &"hit_0")
	_spawn_combat_light_flash(
		parent,
		world_pos,
		COL_BURN_MID if is_fire_el else (COL_GOLD_PALE if is_crit else Color(0.46, 0.86, 1.0, 1.0)),
		0.88 if is_crit else 0.58,
		1.15 if is_crit else 0.82,
		0.13 if is_crit else 0.095
	)

	# Lapisan 2: efek piksel tajam khusus elemen / kelas senjata
	if is_fire_el:
		var fx_b: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_b.mode = &"impact_burn"
		fx_b.position = world_pos.round()
		fx_b.duration = 0.30
		fx_b.z_index = 6
		for i: int in 7:
			var ab: float = lerpf(-2.6, -0.5, float(i) / 6.0)
			fx_b.motes.append({
				"pos": Vector2(lerpf(-3.0, 3.0, float(i) / 6.0), 0.0),
				"vel": Vector2(cos(ab) * (36.0 + float(i % 3) * 14.0), sin(ab) * 46.0 - 16.0),
				"grav": -24.0,
				"drag": 2.4,
				"seed": i * 1.7,
				"life": 0.26 + float(i % 2) * 0.04,
			})
		parent.add_child(fx_b)
		return
	if element_id == &"poison":
		var fx_p: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_p.mode = &"impact_poison"
		fx_p.position = world_pos.round()
		fx_p.duration = 0.34
		fx_p.z_index = 6
		for i: int in 7:
			var ap: float = TAU * float(i) / 7.0 + 0.2
			var is_b: bool = i < 4
			fx_p.motes.append({
				"pos": Vector2(cos(ap), sin(ap) * 0.7) * 3.0,
				"vel": Vector2(cos(ap) * (24.0 if is_b else 48.0), sin(ap) * 18.0 - (24.0 if is_b else 10.0)),
				"drag": 2.2,
				"rad": 2.8 + float(i % 2) * 0.9,
				"bubble": is_b,
				"violet": (i % 3 == 0),
				"life": 0.30 + float(i % 2) * 0.04,
			})
		parent.add_child(fx_p)
		return
	if element_id == &"freeze":
		var fx_fr: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_fr.mode = &"impact_freeze"
		fx_fr.position = world_pos.round()
		fx_fr.duration = 0.26
		fx_fr.z_index = 6
		for i: int in 6:
			var afr: float = TAU * float(i) / 6.0 + d.angle() * 0.25
			var df: Vector2 = Vector2(cos(afr), sin(afr))
			fx_fr.motes.append({
				"pos": df * 2.0,
				"vel": df * (58.0 + float(i % 2) * 24.0),
				"dir": df,
				"drag": 3.2,
				"life": 0.24,
			})
		parent.add_child(fx_fr)
		return
	if element_id == &"holy":
		var fx_hl: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_hl.mode = &"impact_holy"
		fx_hl.position = world_pos.round()
		fx_hl.duration = 0.26
		fx_hl.z_index = 6
		fx_hl.primary_col = COL_CRYSTAL
		fx_hl.accent_col = COL_GOLD_BRIGHT
		for i: int in 8:
			var ahl: float = d.angle() + lerpf(-1.1, 1.1, float(i) / 7.0)
			fx_hl.motes.append({
				"pos": Vector2.ZERO,
				"vel": Vector2(cos(ahl), sin(ahl)) * (52.0 + float(i % 3) * 22.0),
				"drag": 3.4,
				"gold": (i % 2 == 0 or is_crit),
				"star": (i % 3 == 0),
				"life": 0.24,
			})
		parent.add_child(fx_hl)
		return

	if weapon_type == "spear":
		var fx_sp: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_sp.mode = &"impact_spear"
		fx_sp.position = world_pos.round()
		fx_sp.dir_vec = d
		fx_sp.duration = 0.20
		fx_sp.z_index = 6
		fx_sp.primary_col = COL_GOLD_PALE if is_crit else COL_WHITE
		fx_sp.secondary_col = COL_GOLD_BRIGHT if is_crit else COL_ICE
		for i: int in 5:
			var asp: float = d.angle() + lerpf(-0.28, 0.28, float(i) / 4.0)
			fx_sp.motes.append({
				"pos": d * 4.0,
				"vel": Vector2(cos(asp), sin(asp)) * (78.0 + float(i % 2) * 32.0),
				"drag": 3.8,
				"life": 0.18,
			})
		parent.add_child(fx_sp)
		return
	if is_heavy_imp:
		var fx_ax: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_ax.mode = &"impact_axe"
		fx_ax.position = world_pos.round()
		fx_ax.dir_vec = d
		fx_ax.duration = 0.28
		fx_ax.z_index = 6
		fx_ax.primary_col = COL_WHITE
		fx_ax.secondary_col = Color(0.68, 0.56, 0.42)
		fx_ax.accent_col = COL_GOLD_BRIGHT if is_crit else COL_GOLD_PALE
		for i: int in 7:
			var aax: float = lerpf(-2.4, -0.7, float(i) / 6.0)
			fx_ax.motes.append({
				"pos": Vector2(lerpf(-4.0, 4.0, float(i) / 6.0), 2.0),
				"vel": Vector2(cos(aax) * 58.0 + d.x * 26.0, sin(aax) * 68.0 - 12.0),
				"grav": 220.0,
				"drag": 1.6,
				"life": 0.26,
			})
		parent.add_child(fx_ax)
		return
	if weapon_type == "sword":
		var fx_sw: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_sw.mode = &"impact_sword"
		fx_sw.position = world_pos.round()
		fx_sw.dir_vec = d
		fx_sw.duration = 0.20 if not is_crit else 0.24
		fx_sw.z_index = 6
		fx_sw.primary_col = COL_GOLD_PALE if is_crit else COL_WHITE
		fx_sw.secondary_col = COL_GOLD_BRIGHT if is_crit else COL_ICE
		var cnt_sw: int = 7 if is_crit else 5
		for i: int in cnt_sw:
			var asw: float = d.angle() + lerpf(-0.78, 0.78, float(i) / float(maxi(1, cnt_sw - 1)))
			fx_sw.motes.append({
				"pos": Vector2.ZERO,
				"vel": Vector2(cos(asw), sin(asw)) * (54.0 + float(i % 3) * 22.0),
				"drag": 3.8,
				"life": 0.18 if not is_crit else 0.22,
			})
		parent.add_child(fx_sw)
		return

	if is_crit:
		_spawn_mote_burst(
			parent, world_pos, d, 8, 0.95, 58.0, 118.0,
			[COL_WHITE, COL_GOLD_PALE, COL_GOLD_BRIGHT], 0.24, 5, 0.0, true, 1
		)
	else:
		# Serangan fisik normal: murni putih + biru es tajam (TIDAK ADA percikan api oranye!)
		_spawn_mote_burst(
			parent, world_pos, d, 5, 0.72, 46.0, 92.0,
			[COL_WHITE, COL_ICE], 0.18, 5, 0.0, true, 1
		)


## Tebasan Putar 360° bergaya Saint11: 2 lapisan spiral angin 3D menanjak + aksen khusus per jenis senjata.
static func spawn_charge_spin(
	parent: Node,
	world_pos: Vector2,
	behind_host: CanvasItem = null,
	weapon_type: String = "sword",
	weapon_id: StringName = &""
) -> void:
	if parent == null and behind_host == null:
		return
	var wid: StringName = weapon_id
	if wid == &"" and weapon_type != "unarmed" and GameStateStore.ref != null:
		wid = GameStateStore.ref.equipped_weapon_id
	var wid_str: String = String(wid)
	var is_greatsword: bool = (
		weapon_type == "greatsword"
		or wid == &"knight_greatsword"
		or wid == &"royal_greatsword"
		or wid_str.contains("greatsword")
	)
	var is_bow: bool = (
		weapon_type == "bow"
		or wid == &"hunter_bow"
		or wid == &"wind_longbow"
		or wid_str.contains("bow")
	)
	var is_staff: bool = (
		weapon_type == "staff"
		or wid == &"academy_staff"
		or wid == &"archmage_staff"
		or wid == &"archstaff"
		or wid_str.contains("staff")
	)
	var is_hammer: bool = (
		weapon_type == "hammer"
		or wid == &"iron_hammer"
		or wid_str.contains("hammer")
	)
	var is_crystal: bool = wid == &"crystal_sword"
	var is_heavy_spin: bool = _is_heavy_weapon_class(weapon_type, wid)
	if parent != null:
		var flash_col: Color = Color(0.50, 0.88, 1.0, 1.0)
		var flash_energy: float = 0.78
		var flash_scale: float = 1.25
		var flash_dur: float = 0.14
		if is_greatsword:
			flash_col = COL_GOLD_BRIGHT
			flash_energy = 0.86
			flash_scale = 1.38
			flash_dur = 0.16
		elif is_bow:
			flash_col = COL_BOW_WIND
			flash_energy = 0.76
			flash_scale = 1.22
			flash_dur = 0.13
		elif is_staff:
			flash_col = COL_STAFF_ARCANE
			flash_energy = 0.84
			flash_scale = 1.32
			flash_dur = 0.16
		elif is_hammer:
			flash_col = COL_HAMMER_EMBER
			flash_energy = 0.84
			flash_scale = 1.32
			flash_dur = 0.16
		_spawn_combat_light_flash(parent, world_pos, flash_col, flash_energy, flash_scale, flash_dur)
	var frames: SpriteFrames = _get_spin_frames()
	var spin_scale: Vector2 = Vector2.ONE
	var front_tint: Color = COL_WHITE
	var back_tint: Color = COL_WHITE
	var spin_speed: float = 1.0
	if is_greatsword:
		spin_scale = Vector2(1.26, 1.18)
		front_tint = Color(1.0, 0.96, 0.76, 1.0)
		back_tint = COL_STEEL_SILVER
	elif is_bow:
		spin_scale = Vector2(1.08, 1.04)
		front_tint = COL_BOW_WIND_HI
		back_tint = COL_BOW_WIND
		spin_speed = 1.25
	elif is_staff:
		spin_scale = Vector2(1.12, 1.08)
		front_tint = COL_STAFF_ARCANE_HI
		back_tint = COL_STAFF_ARCANE
	elif is_hammer:
		spin_scale = Vector2(1.18, 1.14)
		front_tint = Color(1.0, 0.78, 0.46, 1.0)
		back_tint = COL_HAMMER_EMBER
	elif is_heavy_spin:
		spin_scale = Vector2(1.16, 1.12)
		front_tint = Color(1.0, 0.95, 0.80, 1.0)
	elif is_crystal:
		spin_scale = Vector2(1.08, 1.06)
		front_tint = Color(0.80, 0.98, 1.0, 1.0)
	if behind_host != null:
		var back_vfx: SlashVfx = _make_sprite(frames, Vector2(0.0, -14.0), 0)
		back_vfx.show_behind_parent = true
		back_vfx.scale = spin_scale
		back_vfx.modulate = back_tint
		back_vfx.speed_scale = spin_speed
		behind_host.add_child(back_vfx)
		back_vfx.animation_finished.connect(back_vfx.queue_free)
		back_vfx.play(&"spin_back")

		var front_vfx: SlashVfx = _make_sprite(frames, Vector2(0.0, -14.0), 3)
		front_vfx.scale = spin_scale
		front_vfx.modulate = front_tint
		front_vfx.speed_scale = spin_speed
		behind_host.add_child(front_vfx)
		front_vfx.animation_finished.connect(front_vfx.queue_free)
		front_vfx.play(&"spin_front")
	else:
		var back_w: SlashVfx = _make_sprite(frames, world_pos, -1)
		back_w.scale = spin_scale
		back_w.modulate = back_tint
		back_w.speed_scale = spin_speed
		parent.add_child(back_w)
		back_w.animation_finished.connect(back_w.queue_free)
		back_w.play(&"spin_back")

		var front_w: SlashVfx = _make_sprite(frames, world_pos, 4)
		front_w.scale = spin_scale
		front_w.modulate = front_tint
		front_w.speed_scale = spin_speed
		parent.add_child(front_w)
		front_w.animation_finished.connect(front_w.queue_free)
		front_w.play(&"spin_front")

	var mote_host: Node = parent if parent != null else behind_host
	var mote_pos: Vector2 = world_pos if parent != null else Vector2(0.0, -4.0)
	var low_q: bool = _is_low_visual_quality()
	if is_greatsword:
		# Pedang Besar (Ksatria / Kerajaan): busur Heavy Cleave surya emas-perak lebih lebar & berkilau
		spawn_aoe_ring(mote_host, mote_pos + Vector2(0.0, 4.0), 40.0, COL_GOLD_BRIGHT)
		spawn_aoe_ring(mote_host, mote_pos + Vector2(0.0, 4.0), 26.0, COL_STEEL_SILVER)
		var solar_fx: PixelVfxCanvas = PixelVfxCanvas.new()
		solar_fx.mode = &"charge_solar_cleave"
		solar_fx.position = mote_pos.round()
		solar_fx.radius = 40.0
		solar_fx.duration = 0.34
		solar_fx.z_index = 4
		var star_cnt_gs: int = 4 if low_q else 8
		for i: int in star_cnt_gs:
			solar_fx.motes.append({
				"pos": Vector2.ZERO,
				"vel": Vector2.ZERO,
				"ang": TAU * float(i) / float(star_cnt_gs),
				"gold": (i % 2 == 0),
				"life": 0.32,
			})
		mote_host.add_child(solar_fx)
		_spawn_mote_burst(
			mote_host, mote_pos + Vector2(0.0, 2.0), Vector2.RIGHT, 5 if low_q else 10, PI, 48.0, 96.0,
			[COL_WHITE, COL_GOLD_BRIGHT, COL_STEEL_SILVER], 0.30, 4, -14.0, true, 1
		)
		if not low_q:
			_spawn_mote_burst(
				mote_host, mote_pos + Vector2(0.0, 4.0), Vector2.UP, 6, PI, 38.0, 82.0,
				[COL_GOLD_PALE, Color(0.68, 0.56, 0.40)], 0.32, 4, 175.0, false, 2, true
			)
	elif is_bow:
		# Busur (Pemanah Rimba): pusaran angin emerald-cyan cepat keluar radial
		var bow_cyc: PixelVfxCanvas = PixelVfxCanvas.new()
		bow_cyc.mode = &"charge_spear_cyclone"
		bow_cyc.position = (mote_pos + Vector2(0.0, -4.0)).round()
		bow_cyc.duration = 0.24
		bow_cyc.z_index = 4
		bow_cyc.primary_col = COL_BOW_WIND
		var bow_needles: int = 6 if low_q else 8
		for i: int in bow_needles:
			var ang_b: float = TAU * float(i) / float(bow_needles)
			var db: Vector2 = Vector2(cos(ang_b), sin(ang_b) * 0.64).normalized()
			bow_cyc.motes.append({
				"pos": db * 6.0,
				"vel": db * 108.0,
				"dir": db,
				"drag": 2.2,
				"life": 0.22,
			})
		mote_host.add_child(bow_cyc)
		spawn_aoe_ring(mote_host, mote_pos, 30.0, COL_BOW_WIND)
		_spawn_mote_burst(
			mote_host, mote_pos, Vector2.RIGHT, 5 if low_q else 8, PI, 56.0, 102.0,
			[COL_WHITE, COL_BOW_WIND_HI, COL_BOW_WIND], 0.22, 4, 0.0, true, 1
		)
	elif is_staff:
		# Tongkat (Penyihir Agung): cincin bintang ungu-emas Lumina mengorbit naik
		var arc_ring: PixelVfxCanvas = PixelVfxCanvas.new()
		arc_ring.mode = &"charge_arcane_ring"
		arc_ring.position = mote_pos.round()
		arc_ring.radius = 36.0
		arc_ring.duration = 0.34
		arc_ring.z_index = 4
		var star_cnt_st: int = 4 if low_q else 8
		for i: int in star_cnt_st:
			arc_ring.motes.append({
				"pos": Vector2.ZERO,
				"vel": Vector2.ZERO,
				"ang": TAU * float(i) / float(star_cnt_st),
				"gold": (i % 2 == 0),
				"life": 0.32,
			})
		mote_host.add_child(arc_ring)
		spawn_aoe_ring(mote_host, mote_pos, 22.0, COL_GOLD_BRIGHT)
		_spawn_mote_burst(
			mote_host, mote_pos, Vector2.UP, 5 if low_q else 8, PI, 38.0, 78.0,
			[COL_WHITE, COL_STAFF_ARCANE, COL_GOLD_BRIGHT], 0.30, 4, -26.0, true, 1
		)
	elif is_hammer:
		# Palu Besi: cincin kejut bara perunggu-oranye berat + percikan bara & kerikil
		spawn_aoe_ring(mote_host, mote_pos + Vector2(0.0, 4.0), 36.0, COL_HAMMER_EMBER)
		spawn_aoe_ring(mote_host, mote_pos + Vector2(0.0, 4.0), 22.0, COL_GOLD_PALE)
		_spawn_mote_burst(
			mote_host, mote_pos + Vector2(0.0, 3.0), Vector2.UP, 6 if low_q else 10, PI, 44.0, 90.0,
			[COL_WHITE, COL_HAMMER_EMBER, COL_HAMMER_BRONZE], 0.34, 4, 185.0, false, 2
		)
		if not low_q:
			_spawn_mote_burst(
				mote_host, mote_pos + Vector2(0.0, 4.0), Vector2.UP, 6, PI, 36.0, 76.0,
				[COL_GOLD_PALE, Color(0.58, 0.44, 0.30)], 0.32, 4, 210.0, false, 2, true
			)
	elif is_heavy_spin:
		# Kapak 360°: cincin kejut tanah emas-debu + kerikil berat memantul ke segala arah
		spawn_aoe_ring(mote_host, mote_pos + Vector2(0.0, 4.0), 34.0, COL_GOLD_PALE)
		spawn_aoe_ring(mote_host, mote_pos + Vector2(0.0, 4.0), 20.0, COL_WHITE)
		_spawn_mote_burst(
			mote_host, mote_pos + Vector2(0.0, 3.0), Vector2.UP, 10, PI, 42.0, 88.0,
			[COL_WHITE, COL_GOLD_PALE, Color(0.68, 0.56, 0.40)], 0.34, 4, 175.0, false, 2, true
		)
	elif weapon_type == "spear":
		# Tombak 360°: 8 jarum pusaran angin tajam keluar ke segala arah
		var cyc: PixelVfxCanvas = PixelVfxCanvas.new()
		cyc.mode = &"charge_spear_cyclone"
		cyc.position = (mote_pos + Vector2(0.0, -4.0)).round()
		cyc.duration = 0.28
		cyc.z_index = 4
		cyc.primary_col = COL_ICE
		for i: int in 8:
			var ang_c: float = TAU * float(i) / 8.0
			var dc: Vector2 = Vector2(cos(ang_c), sin(ang_c) * 0.68).normalized()
			cyc.motes.append({
				"pos": dc * 6.0,
				"vel": dc * 96.0,
				"dir": dc,
				"drag": 2.4,
				"life": 0.26,
			})
		mote_host.add_child(cyc)
		_spawn_mote_burst(mote_host, mote_pos, Vector2.RIGHT, 8, PI, 52.0, 96.0, [COL_WHITE, COL_ICE], 0.24, 4, 0.0, true, 1)
	elif is_crystal:
		# Pedang Kristal 360°: cincin prisma cyan-emas + bintang prisma mengorbit naik
		var pr: PixelVfxCanvas = PixelVfxCanvas.new()
		pr.mode = &"charge_crystal_prism"
		pr.position = mote_pos.round()
		pr.radius = 34.0
		pr.duration = 0.34
		pr.z_index = 4
		for i: int in 8:
			pr.motes.append({
				"pos": Vector2.ZERO,
				"vel": Vector2.ZERO,
				"ang": TAU * float(i) / 8.0,
				"gold": (i % 2 == 0),
				"life": 0.32,
			})
		mote_host.add_child(pr)
	else:
		_spawn_mote_burst(
			mote_host, mote_pos, Vector2.RIGHT, 8, PI, 38.0, 76.0,
			[COL_WHITE, COL_ICE], 0.28, 4, -22.0, true, 1
		)


## Ledakan 4 lapis bergaya Saint11 untuk proyektil Bola Api / orb sihir saat meledak.
static func spawn_fire_explosion(
	parent: Node,
	world_pos: Vector2,
	tint_col: Color = Color(1.0, 0.56, 0.16)
) -> void:
	if parent == null:
		return
	var vfx: SlashVfx = _make_sprite(_get_fire_burst_frames(), world_pos, 5)
	# Jika orb musuh bernuansa dingin/ungu, sesuaikan rona lembut; jika api normal, pakai palet asli penuh!
	if tint_col.b > tint_col.r + 0.18:
		vfx.modulate = tint_col.lerp(Color.WHITE, 0.45)
	parent.add_child(vfx)
	vfx.animation_finished.connect(vfx.queue_free)
	vfx.play(&"burst")

	var ember_cols: Array[Color] = [
		COL_WHITE,
		Color(1.0, 0.94, 0.40),
		Color(1.0, 0.48, 0.10),
		Color(0.77, 0.17, 0.11),
	]
	if tint_col.b > tint_col.r + 0.18:
		ember_cols = [COL_WHITE, tint_col.lightened(0.35), tint_col]
	_spawn_mote_burst(parent, world_pos, Vector2.UP, 7, PI, 34.0, 78.0, ember_cols, 0.28, 5, 95.0, false, 1)
	var flash_tint: Color = tint_col if (tint_col.b > tint_col.r + 0.18) else Color(1.0, 0.58, 0.18, 1.0)
	_spawn_transient_element_light(parent, world_pos, flash_tint, 0.95, 1.15, 0.16)


static func spawn_aoe_ring(parent: Node, world_pos: Vector2, radius: float, ring_color: Color) -> void:
	if parent == null:
		return
	var fx: PixelVfxCanvas = PixelVfxCanvas.new()
	fx.mode = &"aoe_ring"
	fx.position = world_pos.round()
	fx.radius = radius
	fx.ry_scale = 0.70
	fx.duration = 0.28
	fx.z_index = 3
	fx.primary_col = Color(ring_color.r, ring_color.g, ring_color.b, 1.0)
	fx.secondary_col = fx.primary_col.lightened(0.35)
	parent.add_child(fx)


static func spawn_skill_vfx(parent: Node, world_pos: Vector2, skill_id: StringName, radius: float, ring_color: Color) -> void:
	if parent == null:
		return
	var sf_spells: SpriteFrames = _get_spell_frames()
	var sc: float = clampf(radius / 38.0, 0.95, 1.55) if skill_id in [&"venom", &"nova", &"holy"] else 1.15
	if sf_spells.has_animation(skill_id):
		var sp_vfx: SlashVfx = _make_sprite(sf_spells, world_pos, 6)
		sp_vfx.scale = Vector2(sc, sc)
		parent.add_child(sp_vfx)
		sp_vfx.animation_finished.connect(sp_vfx.queue_free)
		sp_vfx.play(skill_id)
	var elem_tint: Color = ring_color
	match skill_id:
		&"fire":
			elem_tint = Color(1.0, 0.56, 0.16, 1.0)
		&"venom":
			elem_tint = Color(0.45, 0.96, 0.36, 1.0)
		&"nova":
			elem_tint = Color(0.42, 0.86, 1.0, 1.0)
		&"wind", &"heal":
			elem_tint = Color(0.45, 0.96, 0.78, 1.0)
		&"holy":
			elem_tint = Color(1.0, 0.92, 0.48, 1.0)
	_spawn_transient_element_light(parent, world_pos, elem_tint, 0.92, maxf(1.0, sc * 1.15), 0.17)
	if skill_id == &"fire":
		var fx_f: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_f.mode = &"skill_fire"
		fx_f.position = world_pos.round()
		fx_f.duration = 0.22
		fx_f.z_index = 5
		for i: int in 7:
			var ang_f: float = TAU * float(i) / 7.0 + 0.2
			var spd_f: float = 42.0 + float(i % 3) * 16.0
			fx_f.motes.append({
				"pos": Vector2.ZERO,
				"vel": Vector2(cos(ang_f), sin(ang_f)) * spd_f,
				"life": 0.18 + float(i % 2) * 0.04,
				"grav": -18.0,
				"drag": 4.8,
			})
		parent.add_child(fx_f)
		return

	spawn_aoe_ring(parent, world_pos, radius, ring_color)

	if skill_id == &"venom":
		var fx_v: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_v.mode = &"skill_venom"
		fx_v.position = world_pos.round()
		fx_v.duration = 0.44
		fx_v.z_index = 4
		for i: int in 8:
			var ang_v: float = TAU * float(i) / 8.0 + 0.25
			var r_v: float = radius * (0.28 + 0.52 * float(i % 3) / 2.0)
			fx_v.motes.append({
				"pos": Vector2(cos(ang_v) * r_v, sin(ang_v) * r_v * 0.68),
				"vel": Vector2(cos(ang_v) * 6.0, -28.0 - float(i % 3) * 6.0),
				"life": 0.36 + float(i % 3) * 0.04,
				"rad": 3.5 + float(i % 2) * 1.2,
				"lime": (i % 2 == 0),
				"drag": 1.6,
			})
		parent.add_child(fx_v)
	elif skill_id == &"nova":
		var fx_n: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_n.mode = &"skill_nova"
		fx_n.position = world_pos.round()
		fx_n.duration = 0.30
		fx_n.z_index = 4
		for i: int in 8:
			var ang_n: float = TAU * float(i) / 8.0
			var dir_n: Vector2 = Vector2(cos(ang_n), sin(ang_n) * 0.72).normalized()
			fx_n.motes.append({
				"pos": dir_n * 6.0,
				"vel": dir_n * (radius * 2.8),
				"dir": dir_n,
				"life": 0.28,
				"glint": (i % 2 == 0),
				"drag": 2.4,
			})
		parent.add_child(fx_n)
	elif skill_id == &"heal":
		var fx_h: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_h.mode = &"skill_heal"
		fx_h.position = world_pos.round()
		fx_h.duration = 0.48
		fx_h.z_index = 5
		for i: int in 8:
			fx_h.motes.append({
				"pos": Vector2.ZERO,
				"vel": Vector2.ZERO,
				"ang": TAU * float(i) / 8.0,
				"rad": 14.0 + float(i % 2) * 4.0,
				"gold": (i % 2 == 1),
				"life": 0.46,
			})
		parent.add_child(fx_h)
	elif skill_id == &"holy":
		var fx_l: PixelVfxCanvas = PixelVfxCanvas.new()
		fx_l.mode = &"skill_holy"
		fx_l.position = world_pos.round()
		fx_l.radius = radius
		fx_l.duration = 0.36
		fx_l.z_index = 5
		for i: int in 8:
			var rx_l: float = lerpf(-16.0, 16.0, float(i) / 7.0)
			fx_l.motes.append({
				"pos": Vector2(rx_l, -4.0 - float(i % 3) * 14.0),
				"vel": Vector2(0.0, -48.0 - float(i % 2) * 22.0),
				"life": 0.34,
				"drag": 1.0,
			})
		parent.add_child(fx_l)


## R-06: Munculkan bola-bola mana safir yang mengalir dari musuh yang dipukul masuk ke Arka.
static func spawn_mp_siphon(parent: Node, start_pos: Vector2, target_node: Node2D, mp_amount: int) -> void:
	if parent == null or target_node == null:
		return
	var node: MpSiphonNode = MpSiphonNode.new()
	node.position = start_pos.round()
	node.target = target_node
	node.duration = 0.28
	var cnt: int = clampi(mp_amount + 1, 3, 5)
	var delta_v: Vector2 = (target_node.global_position + Vector2(0.0, -14.0)) - start_pos
	var perp: Vector2 = Vector2(-delta_v.y, delta_v.x).normalized()
	if perp.length_squared() < 0.01:
		perp = Vector2.UP
	for i: int in cnt:
		var side: float = -1.0 if (i % 2 == 0) else 1.0
		var arc_h: float = (10.0 + float(i) * 4.5) * side
		node.orbs.append({
			"ctrl": delta_v * 0.45 + perp * arc_h + Vector2(0.0, -8.0),
			"life": 0.20 + float(i) * 0.02,
		})
	parent.add_child(node)


## T-27: Munculkan tanda bahaya serangan bos 100% pixel-art (menggantikan Polygon2D/Line2D lama).
static func spawn_boss_telegraph(
	parent: Node,
	world_pos: Vector2,
	shape_kind: StringName,
	dir: Vector2,
	duration: float,
	params: Dictionary = {}
) -> BossTelegraphNode:
	if parent == null:
		return null
	var node: BossTelegraphNode = BossTelegraphNode.new()
	node.name = "BossTelegraph"
	node.position = world_pos.round()
	node.shape_kind = shape_kind
	node.dir = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	node.duration = maxf(0.10, duration)
	node.radius = float(params.get("radius", 56.0))
	node.half_rad = float(params.get("half_rad", 0.35))
	node.reach = float(params.get("reach", 115.0))
	node.dash_len = float(params.get("dash_len", 64.0))
	node.half_width = float(params.get("half_width", 14.0))
	node.inner_ring_rad = float(params.get("inner_ring_rad", 0.0))
	node.fan_half_rad = float(params.get("fan_half_rad", 0.0))
	node.fan_reach = float(params.get("fan_reach", 0.0))
	if params.has("fan_col"):
		node.fan_col = params["fan_col"] as Color
	if params.has("fill_col"):
		node.fill_col = params["fill_col"] as Color
	if params.has("border_col"):
		node.border_col = params["border_col"] as Color
	if params.has("flash_col"):
		node.flash_col = params["flash_col"] as Color
	parent.add_child(node)
	return node


## Munculkan kawah & retakan tanah bercabang piksel saat Golem menghantam lantai (Ground Slam / Punch Smash).
static func spawn_ground_fissure(
	parent: Node,
	world_pos: Vector2,
	radius: float,
	dir: Vector2 = Vector2.ZERO,
	is_directional: bool = false,
	is_ice: bool = false
) -> GroundFissureNode:
	if parent == null:
		return null
	var node: GroundFissureNode = GroundFissureNode.new()
	node.name = "GroundFissure"
	node.position = world_pos.round()
	node.radius = maxf(18.0, radius)
	node.dir_vec = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	node.is_directional = is_directional
	node.is_ice = is_ice
	node.duration = 1.15 if is_directional else 1.40
	parent.add_child(node, true)
	return node


## T-27: Ledakan hentakan tanah bos (cincin kejut patah ganda + asap pendaratan + kerikil batu/es memantul).
static func spawn_boss_slam_vfx(parent: Node, world_pos: Vector2, radius: float, fx_color: Color) -> void:
	if parent == null:
		return
	spawn_aoe_ring(parent, world_pos, radius, fx_color)
	spawn_aoe_ring(parent, world_pos, radius * 0.58, COL_WHITE)
	# Gumpalan asap pendaratan melingkar di kaki bos
	var dust: PixelVfxCanvas = PixelVfxCanvas.new()
	dust.mode = &"dust_puffs"
	dust.position = world_pos.round()
	dust.duration = 0.36
	dust.z_index = 3
	var is_ice: bool = fx_color.b > fx_color.r + 0.15
	dust.primary_col = COL_WHITE
	dust.secondary_col = Color(0.74, 0.92, 1.0) if is_ice else Color(0.86, 0.80, 0.68)
	dust.accent_col = Color(0.42, 0.68, 0.90) if is_ice else Color(0.62, 0.54, 0.42)
	for i: int in 8:
		var ang: float = TAU * float(i) / 8.0 + 0.2
		var d_v: Vector2 = Vector2(cos(ang), sin(ang) * 0.72)
		dust.motes.append({
			"pos": d_v * (radius * 0.22),
			"vel": d_v * (radius * 1.45) + Vector2(0.0, -14.0),
			"rad": 4.2 + float(i % 2) * 1.2,
			"life": 0.30 + float(i % 3) * 0.03,
			"drag": 4.0,
		})
	parent.add_child(dust)
	# Kerikil / pecahan es memantul keluar
	var debris_cols: Array[Color] = [COL_WHITE, Color(0.88, 0.78, 0.60), Color(0.58, 0.48, 0.36)]
	if is_ice:
		debris_cols = [COL_WHITE, Color(0.62, 0.92, 1.0), Color(0.32, 0.64, 0.92)]
	_spawn_mote_burst(parent, world_pos, Vector2.UP, 10, 1.45, 42.0, 92.0, debris_cols, 0.32, 4, 185.0, false, 2, not is_ice)


## T-27: Kepulan asap peluncuran & pendaratan terjang bos melee di tanah.
static func spawn_boss_dash_dust(parent: Node, world_pos: Vector2, dash_dir: Vector2, is_landing: bool) -> void:
	if parent == null:
		return
	var d: Vector2 = dash_dir.normalized() if dash_dir.length_squared() > 0.001 else Vector2.RIGHT
	var dust: PixelVfxCanvas = PixelVfxCanvas.new()
	dust.mode = &"dust_puffs"
	dust.position = world_pos.round()
	dust.duration = 0.28
	dust.z_index = 2
	dust.primary_col = COL_WHITE
	dust.secondary_col = Color(0.86, 0.80, 0.68)
	dust.accent_col = Color(0.60, 0.52, 0.40)
	var cnt: int = 6 if is_landing else 4
	for i: int in cnt:
		var ang: float = (TAU * float(i) / float(cnt)) if is_landing else ((-d).angle() + lerpf(-0.75, 0.75, float(i) / float(maxi(1, cnt - 1))))
		var v: Vector2 = Vector2(cos(ang), sin(ang) * 0.72) * (48.0 if is_landing else 58.0)
		dust.motes.append({
			"pos": Vector2(cos(ang), sin(ang) * 0.6) * 4.0,
			"vel": v + Vector2(0.0, -10.0),
			"rad": 3.8 if is_landing else 3.2,
			"life": 0.24 + float(i % 2) * 0.03,
			"drag": 4.4,
		})
	parent.add_child(dust)


## T-27: Efek kematian pixel-art unik per tipe musuh (slime, bone, spirit, stone, ice_stone, frost, ember, beast).
static func spawn_enemy_death_vfx(
	parent: Node,
	world_pos: Vector2,
	archetype: StringName,
	is_boss: bool = false
) -> void:
	if parent == null:
		return
	var fx: PixelVfxCanvas = PixelVfxCanvas.new()
	fx.position = world_pos.round()
	fx.z_index = 5
	var boss_boost: float = 1.35 if is_boss else 1.0

	if archetype in [&"slime", &"water", &"cloud"]:
		fx.mode = &"death_slime"
		fx.duration = 0.42
		fx.primary_col = Color(0.54, 0.96, 0.42)
		fx.secondary_col = Color(0.24, 0.68, 0.30)
		if archetype == &"water":
			fx.primary_col = Color("93d5da")
			fx.secondary_col = Color("3d839b")
		elif archetype == &"cloud":
			fx.primary_col = Color("e5e8de")
			fx.secondary_col = Color("819ba6")
		for i: int in 9:
			var ang: float = TAU * float(i) / 9.0 + 0.15
			fx.motes.append({
				"pos": Vector2(cos(ang), sin(ang) * 0.6) * 3.0,
				"vel": Vector2(cos(ang) * 52.0 * boss_boost, sin(ang) * 28.0 - 44.0),
				"grav": 155.0,
				"drag": 1.8,
				"life": 0.34 + float(i % 3) * 0.03,
				"bubble": false,
			})
		for j: int in 4:
			var aj: float = TAU * float(j) / 4.0 + 0.5
			fx.motes.append({
				"pos": Vector2(cos(aj) * 8.0, sin(aj) * 5.0),
				"vel": Vector2(cos(aj) * 10.0, -18.0 - float(j % 2) * 6.0),
				"grav": 0.0,
				"drag": 1.8,
				"rad": 3.4 * boss_boost,
				"life": 0.38,
				"bubble": true,
			})
	elif archetype == &"bone":
		fx.mode = &"death_bone"
		fx.duration = 0.44
		fx.primary_col = Color(0.96, 0.94, 0.88)
		fx.secondary_col = Color(0.76, 0.72, 0.62)
		for i: int in 8:
			var ang_b: float = lerpf(-2.6, -0.5, float(i) / 7.0)
			var spd_b: float = (58.0 + float(i % 3) * 18.0) * boss_boost
			fx.motes.append({
				"pos": Vector2(lerpf(-5.0, 5.0, float(i) / 7.0), -2.0),
				"vel": Vector2(cos(ang_b) * spd_b, sin(ang_b) * spd_b),
				"grav": 195.0,
				"drag": 1.2,
				"seed": i,
				"life": 0.40,
			})
	elif archetype == &"spirit":
		fx.mode = &"death_spirit"
		fx.duration = 0.52
		fx.primary_col = Color(0.58, 0.92, 1.0)
		fx.secondary_col = Color(0.68, 0.44, 0.96)
		for i: int in 8:
			fx.motes.append({
				"pos": Vector2.ZERO,
				"vel": Vector2.ZERO,
				"ang": TAU * float(i) / 8.0,
				"rad": (8.0 + float(i % 3) * 3.5) * boss_boost,
				"star": (i % 2 == 0),
				"life": 0.48,
			})
	elif archetype == &"stone" or archetype == &"ice_stone":
		fx.mode = &"death_stone"
		fx.duration = 0.46
		var is_ice_g: bool = archetype == &"ice_stone"
		fx.primary_col = Color(0.72, 0.94, 1.0) if is_ice_g else Color(0.78, 0.74, 0.66)
		fx.secondary_col = Color(0.42, 0.74, 0.94) if is_ice_g else Color(0.54, 0.50, 0.44)
		fx.accent_col = Color(0.24, 0.46, 0.72) if is_ice_g else Color(0.36, 0.32, 0.28)
		for i: int in 10:
			var ang_st: float = lerpf(-2.7, -0.4, float(i) / 9.0)
			var spd_st: float = (52.0 + float(i % 3) * 20.0) * boss_boost
			fx.motes.append({
				"pos": Vector2(lerpf(-6.0, 6.0, float(i) / 9.0), -3.0),
				"vel": Vector2(cos(ang_st) * spd_st, sin(ang_st) * spd_st),
				"grav": 215.0,
				"drag": 1.3,
				"size": 3 if (i % 3 == 0) else 2,
				"life": 0.42,
			})
		spawn_aoe_ring(parent, world_pos + Vector2(0.0, 6.0), 18.0 * boss_boost, fx.primary_col)
	elif archetype == &"frost":
		fx.mode = &"death_frost"
		fx.duration = 0.44
		fx.primary_col = Color(0.68, 0.96, 1.0)
		fx.secondary_col = Color(0.32, 0.76, 1.0)
		fx.accent_col = Color(0.18, 0.46, 0.84)
		for i: int in 9:
			var ang_fr: float = TAU * float(i) / 9.0
			var spd_fr: float = (62.0 + float(i % 3) * 16.0) * boss_boost
			fx.motes.append({
				"pos": Vector2(cos(ang_fr), sin(ang_fr) * 0.7) * 4.0,
				"vel": Vector2(cos(ang_fr) * spd_fr, sin(ang_fr) * spd_fr * 0.75 - 12.0),
				"grav": 55.0,
				"drag": 2.4,
				"size": 2,
				"glint": (i % 2 == 0),
				"life": 0.40,
			})
		spawn_aoe_ring(parent, world_pos, 22.0 * boss_boost, fx.primary_col)
	elif archetype == &"ember":
		fx.mode = &"death_ember"
		fx.duration = 0.44
		fx.primary_col = Color(1.0, 0.94, 0.42)
		fx.secondary_col = Color(1.0, 0.48, 0.12)
		fx.accent_col = Color(0.76, 0.18, 0.12)
		for i: int in 9:
			var ang_em: float = TAU * float(i) / 9.0 + 0.3
			fx.motes.append({
				"pos": Vector2(cos(ang_em), sin(ang_em) * 0.6) * 3.0,
				"vel": Vector2(cos(ang_em) * 44.0, sin(ang_em) * 26.0 - 38.0),
				"grav": -16.0,
				"drag": 2.5,
				"size": 2,
				"life": 0.40,
			})
	else:
		# &"beast" / bandit / samurai — gumpalan asap komik Saint11 + percikan bintang
		fx.mode = &"death_beast"
		fx.duration = 0.40
		fx.primary_col = COL_WHITE
		fx.secondary_col = Color(0.90, 0.86, 0.82)
		fx.accent_col = Color(0.64, 0.58, 0.56)
		for i: int in 5:
			var ang_p: float = TAU * float(i) / 5.0 + 0.4
			fx.motes.append({
				"pos": Vector2(cos(ang_p) * 5.0, sin(ang_p) * 3.5),
				"vel": Vector2(cos(ang_p) * 26.0 * boss_boost, sin(ang_p) * 16.0 - 18.0),
				"rad": (4.5 + float(i % 2) * 1.2) * boss_boost,
				"life": 0.34 + float(i % 2) * 0.04,
				"drag": 3.4,
			})

	parent.add_child(fx)

	if is_boss:
		spawn_aoe_ring(parent, world_pos, 34.0, COL_GOLD_BRIGHT)
		_spawn_mote_burst(
			parent, world_pos, Vector2.UP, 12, PI, 54.0, 118.0,
			[COL_WHITE, COL_GOLD_PALE, COL_GOLD_BRIGHT], 0.42, 6, 85.0, true, 2
		)


## VFX elemen air untuk Jamur Air (shroom): windup, dash (aqua rush), impact, & step.
static func spawn_water_shroom_vfx(
	parent: Node,
	world_pos: Vector2,
	phase: StringName,
	dash_dir: Vector2 = Vector2.RIGHT
) -> void:
	if parent == null:
		return
	var d: Vector2 = dash_dir.normalized() if dash_dir.length_squared() > 0.001 else Vector2.RIGHT
	const COL_FOAM: Color = Color(0.89, 0.98, 1.0, 1.0)
	const COL_SPLASH: Color = Color(0.56, 0.89, 1.0, 1.0)
	const COL_AQUA: Color = Color(0.36, 0.77, 0.93, 1.0)
	const COL_DEEP: Color = Color(0.18, 0.53, 0.78, 1.0)

	if phase == &"windup":
		spawn_aoe_ring(parent, world_pos + Vector2(0.0, 2.0), 15.0, COL_AQUA)
		var bub: PixelVfxCanvas = PixelVfxCanvas.new()
		bub.mode = &"death_slime"
		bub.position = (world_pos + Vector2(0.0, -6.0)).round()
		bub.duration = 0.34
		bub.z_index = 4
		bub.primary_col = COL_FOAM
		bub.secondary_col = COL_AQUA
		for i: int in 4:
			var ang: float = TAU * float(i) / 4.0 + 0.35
			bub.motes.append({
				"pos": Vector2(cos(ang) * 9.0, sin(ang) * 5.0),
				"vel": Vector2(cos(ang) * 8.0, -24.0 - float(i % 2) * 7.0),
				"grav": 0.0,
				"drag": 2.2,
				"rad": 2.6 + float(i % 2) * 0.6,
				"life": 0.30,
				"bubble": true,
			})
		parent.add_child(bub)
	elif phase == &"dash":
		var spray: PixelVfxCanvas = PixelVfxCanvas.new()
		spray.mode = &"dust_puffs"
		spray.position = (world_pos - d * 4.0).round()
		spray.duration = 0.28
		spray.z_index = 3
		spray.primary_col = COL_FOAM
		spray.secondary_col = COL_SPLASH
		spray.accent_col = COL_DEEP
		for i: int in 5:
			var ang_d: float = (-d).angle() + lerpf(-0.68, 0.68, float(i) / 4.0)
			var vel_d: Vector2 = Vector2(cos(ang_d), sin(ang_d) * 0.72) * (54.0 + float(i % 2) * 14.0)
			spray.motes.append({
				"pos": Vector2(cos(ang_d), sin(ang_d) * 0.55) * 3.0,
				"vel": vel_d + Vector2(0.0, -8.0),
				"rad": 3.0 if (i % 2 == 0) else 2.2,
				"life": 0.24 + float(i % 2) * 0.03,
				"drag": 4.2,
			})
		parent.add_child(spray)

		var drops: PixelVfxCanvas = PixelVfxCanvas.new()
		drops.mode = &"death_slime"
		drops.position = (world_pos + Vector2(0.0, -6.0) + d * 4.0).round()
		drops.duration = 0.30
		drops.z_index = 4
		drops.primary_col = COL_SPLASH
		drops.secondary_col = COL_DEEP
		for j: int in 5:
			var ang_j: float = (-d).angle() + lerpf(-0.95, 0.95, float(j) / 4.0)
			drops.motes.append({
				"pos": Vector2.ZERO,
				"vel": Vector2(cos(ang_j) * 46.0, sin(ang_j) * 26.0 - 26.0),
				"grav": 140.0,
				"drag": 1.6,
				"life": 0.26 + float(j % 2) * 0.03,
				"bubble": false,
			})
		parent.add_child(drops)
	elif phase == &"impact":
		spawn_aoe_ring(parent, world_pos + Vector2(0.0, 2.0), 18.0, COL_SPLASH)
		var burst: PixelVfxCanvas = PixelVfxCanvas.new()
		burst.mode = &"death_slime"
		burst.position = (world_pos + Vector2(0.0, -4.0)).round()
		burst.duration = 0.36
		burst.z_index = 4
		burst.primary_col = COL_SPLASH
		burst.secondary_col = COL_DEEP
		for i: int in 7:
			var ang_b: float = TAU * float(i) / 7.0 + 0.2
			burst.motes.append({
				"pos": Vector2(cos(ang_b), sin(ang_b) * 0.55) * 3.0,
				"vel": Vector2(cos(ang_b) * 48.0, sin(ang_b) * 24.0 - 38.0),
				"grav": 160.0,
				"drag": 1.9,
				"life": 0.30 + float(i % 3) * 0.02,
				"bubble": false,
			})
		for k: int in 3:
			var ak: float = TAU * float(k) / 3.0 + 0.5
			burst.motes.append({
				"pos": Vector2(cos(ak) * 6.0, sin(ak) * 4.0),
				"vel": Vector2(cos(ak) * 12.0, -20.0 - float(k) * 4.0),
				"grav": 0.0,
				"drag": 2.0,
				"rad": 2.8,
				"life": 0.32,
				"bubble": true,
			})
		parent.add_child(burst)
	elif phase == &"step":
		var step_fx: PixelVfxCanvas = PixelVfxCanvas.new()
		step_fx.mode = &"death_slime"
		step_fx.position = (world_pos + Vector2(0.0, 2.0)).round()
		step_fx.duration = 0.22
		step_fx.z_index = 2
		step_fx.primary_col = COL_SPLASH
		step_fx.secondary_col = COL_AQUA
		for s: int in 2:
			var sx: float = -1.0 if s == 0 else 1.0
			step_fx.motes.append({
				"pos": Vector2(sx * 3.0, 0.0),
				"vel": Vector2(sx * 16.0, -18.0),
				"grav": 120.0,
				"drag": 2.0,
				"life": 0.20,
				"bubble": false,
			})
		parent.add_child(step_fx)

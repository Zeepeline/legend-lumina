class_name RigTrail
extends Node2D
## Jejak tebasan (smear) senjata rig, gaya SLYNYRD / Penusbmic: bulan sabit PUTIH PADAT
## berujung runcing halus (Catmull-Rom spline + taper 100 % di ekor, tanpa sudut patah).

const LIFE: float = 0.072
const DECAY_IDLE_MULT: float = 2.8   # cepat bersih saat fase follow-through
const MIN_SPEED: float = 1.8
const CORE_COLOR: Color = Color(1.0, 1.0, 1.0, 1.0)       # putih murni solid (#FFFFFF)
const TAIL_COLOR: Color = Color(0.80, 0.91, 1.0, 1.0)     # biru es tajam (#CCE8FF, bebas outline di shader)
const INNER_NEW: float = -0.05  # mulai tepat di belakang kepalan agar menutupi transisi tangan
const INNER_OLD: float = 1.00   # ekor paling tua: meruncing tepat ke ujung bilah (tajam)
const OUTER_BOOST: float = 2.0  # sedikit lebih lebar keluar di tepi aktif
const SUBDIV: int = 4
const ARC_SNAP_STEP: float = 0.22
const MOTE_INTERVAL: float = 0.014
const MOTE_LIFE: float = 0.075
const DOT_LIFE: float = 0.085

var _samples: Array[Dictionary] = []   # {tip, grip, age}
var _motes: Array[Dictionary] = []     # {pos, vel, age, life}
var _dots: Array[Dictionary] = []      # {pos, age}
var _mote_cd: float = 0.0
var _glint_pos: Vector2 = Vector2.ZERO
var _glint_age: float = 99.0
var _glint_life: float = 0.055
var tail_color: Color = TAIL_COLOR
var outer_boost: float = OUTER_BOOST
var weapon_style: StringName = &"sword"


func configure_weapon(weapon_name: String) -> void:
	# Semua warna di dalam PixelViewport wajib menjaga b > 0.97 && g > 0.78 agar rig_outline.gdshader tidak memberi garis tepi hitam.
	match weapon_name:
		"crystal_sword":
			weapon_style = &"crystal"
			tail_color = Color(0.56, 0.90, 1.0, 1.0)
			outer_boost = 2.5
		"steel_sword":
			weapon_style = &"steel"
			tail_color = Color(0.88, 0.96, 1.0, 1.0)
			outer_boost = 2.4
		"iron_spear":
			weapon_style = &"spear"
			tail_color = Color(0.84, 0.94, 1.0, 1.0)
			outer_boost = 1.35
		"battle_axe":
			weapon_style = &"axe"
			tail_color = Color(0.95, 0.93, 1.0, 1.0)
			outer_boost = 3.5
		"wood_axe":
			weapon_style = &"axe"
			tail_color = Color(0.95, 0.93, 1.0, 1.0)
			outer_boost = 2.8
		_:
			weapon_style = &"sword"
			tail_color = TAIL_COLOR
			outer_boost = OUTER_BOOST


func _ready() -> void:
	z_index = 5


func push(wpn: RigWeapon, active: bool, dt: float) -> void:
	var age_step: float = dt if active else dt * DECAY_IDLE_MULT
	for smp: Dictionary in _samples:
		smp["age"] = float(smp["age"]) + age_step
		if float(smp["age"]) > LIFE and not bool(smp.get("dotted", false)) and _dots.size() < 6:
			smp["dotted"] = true
			var tp: Vector2 = smp["tip"] as Vector2
			var gp: Vector2 = smp["grip"] as Vector2
			_dots.append({"pos": tp + (tp - gp).normalized(), "age": 0.0})
	_samples = _samples.filter(func(smp: Dictionary) -> bool: return float(smp["age"]) <= LIFE)

	for d: Dictionary in _dots:
		d["age"] = float(d["age"]) + dt
	_dots = _dots.filter(func(d: Dictionary) -> bool: return float(d["age"]) <= DOT_LIFE)

	for m: Dictionary in _motes:
		m["age"] = float(m["age"]) + dt
		m["pos"] = (m["pos"] as Vector2) + (m["vel"] as Vector2) * dt
		m["vel"] = (m["vel"] as Vector2) * maxf(0.0, 1.0 - 4.0 * dt)
	_motes = _motes.filter(func(m: Dictionary) -> bool: return float(m["age"]) <= float(m["life"]))
	_mote_cd = maxf(0.0, _mote_cd - dt)
	_glint_age += dt

	if wpn == null or not active:
		queue_redraw()
		return
	var parent: Node2D = get_parent() as Node2D
	var tip: Vector2 = parent.to_local(wpn.tip_global())
	var grip: Vector2 = parent.to_local(wpn.global_position)
	var was_empty: bool = _samples.is_empty()
	if was_empty or (tip - (_samples[-1]["tip"] as Vector2)).length() >= MIN_SPEED:
		var max_motes: int = 6 if (weapon_style == &"crystal" or weapon_style == &"axe") else 4
		var mote_cd_step: float = 0.010 if (weapon_style == &"crystal" or weapon_style == &"axe") else MOTE_INTERVAL
		if not was_empty and _mote_cd <= 0.0 and _motes.size() < max_motes:
			var prev_tip: Vector2 = _samples[-1]["tip"] as Vector2
			var tang: Vector2 = tip - prev_tip
			if tang.length() >= 2.2:
				var rad: Vector2 = (tip - grip).normalized()
				var dir_m: Vector2 = tang.normalized() if weapon_style == &"spear" else (tang.normalized() * 0.8 + rad * 0.45).normalized()
				var m_spd: float = 78.0 if weapon_style == &"spear" else (64.0 if weapon_style == &"axe" else 55.0)
				_motes.append({
					"pos": tip + rad * (2.2 if weapon_style == &"axe" else 1.5),
					"vel": dir_m * m_spd,
					"age": 0.0,
					"life": MOTE_LIFE * (1.25 if weapon_style == &"crystal" else 1.0),
				})
				_mote_cd = mote_cd_step
		if was_empty:
			_glint_pos = tip
			_glint_age = 0.0
		else:
			# Jika key pose melompat (INTERPOLATION_NEAREST), isi busur putar agar sabit tetap melengkung mulus
			var p_tip: Vector2 = _samples[-1]["tip"] as Vector2
			var p_grip: Vector2 = _samples[-1]["grip"] as Vector2
			var v1: Vector2 = p_tip - p_grip
			var v2: Vector2 = tip - grip
			var da: float = wrapf(v2.angle() - v1.angle(), -PI, PI)
			if absf(da) > 0.28 and v1.length() > 1.0 and v2.length() > 1.0:
				var steps: int = clampi(int(absf(da) / ARC_SNAP_STEP), 2, 6)
				var a1: float = v1.angle()
				var l1: float = v1.length()
				var l2: float = v2.length()
				for k: int in range(1, steps):
					var f: float = float(k) / float(steps)
					var g_mid: Vector2 = p_grip.lerp(grip, f)
					var t_mid: Vector2 = g_mid + Vector2.RIGHT.rotated(a1 + da * f) * lerpf(l1, l2, f)
					_samples.append({"tip": t_mid, "grip": g_mid, "age": lerpf(LIFE * 0.22, 0.0, f)})
		_samples.append({"tip": tip, "grip": grip, "age": 0.0})
	queue_redraw()


func clear() -> void:
	_samples.clear()
	_motes.clear()
	_dots.clear()
	_mote_cd = 0.0
	_glint_age = 99.0
	queue_redraw()


func _catmull(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
	var t2: float = t * t
	var t3: float = t2 * t
	return 0.5 * (
		(2.0 * p1)
		+ (-p0 + p2) * t
		+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
		+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
	)


func _draw_crescent(tips: Array[Vector2], inns: Array[Vector2], col: Color) -> void:
	var n: int = tips.size()
	if n < 2:
		return
	var prev_t: Vector2 = tips[0]
	var prev_i: Vector2 = inns[0]
	for i: int in range(n - 1):
		var t0: Vector2 = tips[maxi(0, i - 1)]
		var t1: Vector2 = tips[i]
		var t2: Vector2 = tips[i + 1]
		var t3: Vector2 = tips[mini(n - 1, i + 2)]
		var i0: Vector2 = inns[maxi(0, i - 1)]
		var i1: Vector2 = inns[i]
		var i2: Vector2 = inns[i + 1]
		var i3: Vector2 = inns[mini(n - 1, i + 2)]
		for s: int in range(1, SUBDIV + 1):
			var st: float = float(s) / float(SUBDIV)
			var cur_t: Vector2 = _catmull(t0, t1, t2, t3, st)
			var cur_i: Vector2 = _catmull(i0, i1, i2, i3, st)
			if absf((cur_t - prev_i).cross(prev_t - prev_i)) >= 0.05:
				draw_colored_polygon(PackedVector2Array([prev_i, prev_t, cur_t]), col)
			if absf((cur_i - prev_i).cross(cur_t - prev_i)) >= 0.05:
				draw_colored_polygon(PackedVector2Array([prev_i, cur_t, cur_i]), col)
			prev_t = cur_t
			prev_i = cur_i


func _draw() -> void:
	var n: int = _samples.size()
	if n >= 2:
		var tail_tips: Array[Vector2] = []
		var tail_inns: Array[Vector2] = []
		var core_tips: Array[Vector2] = []
		var core_inns: Array[Vector2] = []
		for i: int in n:
			var smp: Dictionary = _samples[i]
			var u: float = clampf(float(smp["age"]) / LIFE, 0.0, 1.0)
			var tip_p: Vector2 = smp["tip"] as Vector2
			var grip_p: Vector2 = smp["grip"] as Vector2
			var rad_dir: Vector2 = (tip_p - grip_p).normalized()
			var outer_p: Vector2 = tip_p + rad_dir * (outer_boost * (1.0 - u))
			var f_tail: float = lerpf(INNER_NEW, INNER_OLD, pow(u, 1.85))
			tail_tips.append(outer_p)
			tail_inns.append(grip_p.lerp(tip_p, f_tail))
			# Putih inti (#FFFFFF) lebih ramping & fokus di paruh depan tebasan
			var u_core: float = clampf(u / 0.62, 0.0, 1.0)
			var f_core: float = lerpf(maxf(0.12, INNER_NEW + 0.18), INNER_OLD, pow(u_core, 1.35))
			core_tips.append(tip_p + rad_dir * (1.0 * (1.0 - u_core)))
			core_inns.append(grip_p.lerp(tip_p, f_core))
		_draw_crescent(tail_tips, tail_inns, tail_color)
		_draw_crescent(core_tips, core_inns, CORE_COLOR)

	# jejak titik tipis (dotted trace) warna ekor di tepi luar yang mulai pudar
	for d: Dictionary in _dots:
		var dp: Vector2 = (d["pos"] as Vector2).round()
		draw_rect(Rect2(dp, Vector2.ONE), tail_color)

	# serpihan angin bilah (mote) 1-2 px di tepi luar busur
	for m: Dictionary in _motes:
		var mp: Vector2 = (m["pos"] as Vector2).round()
		var mv: Vector2 = m["vel"] as Vector2
		var age_r: float = float(m["age"]) / float(m["life"])
		if weapon_style == &"crystal" and age_r < 0.55:
			# Serpihan prisma kecil berbentuk + untuk Pedang Kristal
			draw_rect(Rect2(mp, Vector2.ONE), CORE_COLOR)
			draw_rect(Rect2(mp + Vector2(-1.0, 0.0), Vector2.ONE), tail_color)
			draw_rect(Rect2(mp + Vector2(1.0, 0.0), Vector2.ONE), tail_color)
			draw_rect(Rect2(mp + Vector2(0.0, -1.0), Vector2.ONE), tail_color)
			draw_rect(Rect2(mp + Vector2(0.0, 1.0), Vector2.ONE), tail_color)
		elif weapon_style == &"axe":
			# Serpihan lebih tebal untuk Kapak Perang
			draw_rect(Rect2(mp, Vector2(2.0, 2.0) if age_r < 0.45 else Vector2.ONE), tail_color)
		else:
			draw_rect(Rect2(mp, Vector2.ONE), CORE_COLOR if (weapon_style == &"spear" and age_r < 0.4) else tail_color)
			if age_r < 0.60 and mv.length() > 12.0:
				var tail_p: Vector2 = (mp - mv.normalized()).round()
				draw_rect(Rect2(tail_p, Vector2.ONE), tail_color)
				if weapon_style == &"spear" and age_r < 0.40:
					var tail_p2: Vector2 = (mp - mv.normalized() * 2.0).round()
					draw_rect(Rect2(tail_p2, Vector2.ONE), tail_color)

	# kilau bintang 4-lengan (+) putih murni di awal ayunan
	if _glint_age < _glint_life:
		var gp: Vector2 = _glint_pos.round()
		var base_arm: float = 3.0 if (weapon_style == &"crystal" or weapon_style == &"steel") else 2.0
		var arm: float = base_arm if _glint_age < (_glint_life * 0.5) else 1.0
		draw_rect(Rect2(gp + Vector2(-arm, 0.0), Vector2(arm * 2.0 + 1.0, 1.0)), CORE_COLOR)
		draw_rect(Rect2(gp + Vector2(0.0, -arm), Vector2(1.0, arm * 2.0 + 1.0)), CORE_COLOR)
		if weapon_style == &"crystal" and arm >= 2.0:
			draw_rect(Rect2(gp + Vector2(-1.0, -1.0), Vector2.ONE), tail_color)
			draw_rect(Rect2(gp + Vector2(1.0, -1.0), Vector2.ONE), tail_color)
			draw_rect(Rect2(gp + Vector2(-1.0, 1.0), Vector2.ONE), tail_color)
			draw_rect(Rect2(gp + Vector2(1.0, 1.0), Vector2.ONE), tail_color)

class_name EnemyStatusVfx
extends Node2D
## Indikator lencana status pixel-art (7x7 px di atas HP bar) & aura partikel ringan untuk musuh:
## - `"burn"`   : ikon api + bara naik meliuk (EMBER)
## - `"poison"` : ikon tetes racun + gelembung toksik pecah
## - `"freeze"` : ikon kristal es + kilau es di badan/kaki
## Nol beban saat tidak ada status aktif (`visible = false`, `set_process(false)`).

const ORDER: Array[StringName] = [&"burn", &"poison", &"freeze"]
const OUTLINE: Color = Color(0.10, 0.07, 0.09, 0.96)
const BURN_DARK: Color = Color(0.82, 0.22, 0.12, 1.0)
const BURN_MID: Color = Color(1.0, 0.56, 0.16, 1.0)
const BURN_HI: Color = Color(1.0, 0.94, 0.44, 1.0)
const POISON_DARK: Color = Color(0.18, 0.52, 0.20, 1.0)
const POISON_MID: Color = Color(0.38, 0.84, 0.30, 1.0)
const POISON_HI: Color = Color(0.76, 1.0, 0.52, 1.0)
const POISON_VIO: Color = Color(0.66, 0.34, 0.88, 1.0)
const FREEZE_DARK: Color = Color(0.18, 0.46, 0.78, 1.0)
const FREEZE_MID: Color = Color(0.42, 0.84, 1.0, 1.0)
const FREEZE_HI: Color = Color(0.84, 0.98, 1.0, 1.0)

var active_ids: Array[StringName] = []
var _badge_y: float = -34.0
var _body_h: float = 24.0
var _clock: float = 0.0
var _spawn_cd: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Pool partikel lokal ringan (tanpa alokasi node baru)
var _p_kind: Array[StringName] = []
var _p_pos: PackedVector2Array = PackedVector2Array()
var _p_vel: PackedVector2Array = PackedVector2Array()
var _p_life: PackedFloat32Array = PackedFloat32Array()
var _p_max: PackedFloat32Array = PackedFloat32Array()
var _p_seed: PackedFloat32Array = PackedFloat32Array()


func _ready() -> void:
	name = "EnemyStatusVfx"
	z_index = 4
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rng.randomize()
	visible = false
	set_process(false)


func sync_statuses(statuses: Dictionary, badge_anchor_y: float = -34.0, body_height: float = 24.0) -> void:
	_badge_y = badge_anchor_y
	_body_h = maxf(14.0, body_height)
	active_ids.clear()
	for sid: StringName in ORDER:
		if float(statuses.get(sid, 0.0)) > 0.0:
			active_ids.append(sid)
	if active_ids.is_empty():
		clear_all()
		return
	visible = true
	set_process(true)
	queue_redraw()


func clear_all() -> void:
	active_ids.clear()
	_p_kind.clear()
	_p_pos.clear()
	_p_vel.clear()
	_p_life.clear()
	_p_max.clear()
	_p_seed.clear()
	visible = false
	set_process(false)


func _process(delta: float) -> void:
	if active_ids.is_empty():
		clear_all()
		return
	_clock += delta
	if DisplayServer.get_name() != "headless":
		_spawn_cd -= delta
		if _spawn_cd <= 0.0:
			_spawn_cd = 0.16
			_spawn_aura_particle()
		var i: int = _p_life.size() - 1
		while i >= 0:
			var nl: float = _p_life[i] - delta
			if nl <= 0.0:
				_p_kind.remove_at(i)
				_p_pos.remove_at(i)
				_p_vel.remove_at(i)
				_p_life.remove_at(i)
				_p_max.remove_at(i)
				_p_seed.remove_at(i)
			else:
				_p_life[i] = nl
				var p: Vector2 = _p_pos[i] + _p_vel[i] * delta
				if _p_kind[i] == &"burn":
					p.x += sin(_clock * 14.0 + _p_seed[i]) * 14.0 * delta
				_p_pos[i] = p
			i -= 1
	queue_redraw()


func _spawn_aura_particle() -> void:
	if active_ids.is_empty() or _p_life.size() >= 12:
		return
	var sid: StringName = active_ids[_rng.randi_range(0, active_ids.size() - 1)]
	var px: float = _rng.randf_range(-8.0, 8.0)
	var py: float = _rng.randf_range(-_body_h * 0.85, -2.0)
	var vel: Vector2 = Vector2(0.0, -24.0)
	var life: float = 0.52
	if sid == &"burn":
		vel = Vector2(_rng.randf_range(-6.0, 6.0), _rng.randf_range(-34.0, -22.0))
		life = _rng.randf_range(0.42, 0.62)
	elif sid == &"poison":
		vel = Vector2(_rng.randf_range(-5.0, 5.0), _rng.randf_range(-20.0, -12.0))
		life = _rng.randf_range(0.55, 0.78)
	elif sid == &"freeze":
		py = _rng.randf_range(-_body_h * 0.75, 0.0)
		vel = Vector2(_rng.randf_range(-4.0, 4.0), _rng.randf_range(4.0, 10.0))
		life = _rng.randf_range(0.45, 0.68)
	_p_kind.append(sid)
	_p_pos.append(Vector2(px, py))
	_p_vel.append(vel)
	_p_life.append(life)
	_p_max.append(life)
	_p_seed.append(_rng.randf_range(0.0, TAU))


func _px(x: float, y: float, col: Color, sz: float = 1.0) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), sz, sz), col)


func _draw() -> void:
	if active_ids.is_empty():
		return

	# 1. Partikel aura lembut di badan musuh
	for i: int in _p_life.size():
		var u: float = 1.0 - clampf(_p_life[i] / maxf(0.01, _p_max[i]), 0.0, 1.0)
		var p: Vector2 = _p_pos[i]
		var kind: StringName = _p_kind[i]
		if kind == &"burn":
			var cb: Color = Color.WHITE if u < 0.22 else (BURN_HI if u < 0.55 else (BURN_MID if u < 0.82 else BURN_DARK))
			_px(p.x, p.y, cb, 2.0 if u < 0.35 else 1.0)
		elif kind == &"poison":
			if u < 0.68:
				var cp: Color = POISON_HI if (int(_p_seed[i] * 3.0) % 2 == 0) else POISON_VIO
				_px(p.x - 0.5, p.y - 0.5, OUTLINE, 3.0)
				_px(p.x, p.y, cp, 2.0)
				_px(p.x, p.y, Color.WHITE, 1.0)
			else:
				# Gelembung pecah jadi cincin 3x3 berongga
				_px(p.x - 1.0, p.y - 1.0, POISON_HI, 1.0)
				_px(p.x + 1.0, p.y - 1.0, POISON_HI, 1.0)
				_px(p.x - 1.0, p.y + 1.0, POISON_MID, 1.0)
				_px(p.x + 1.0, p.y + 1.0, POISON_MID, 1.0)
		elif kind == &"freeze":
			var arm: float = 2.0 if (u > 0.20 and u < 0.65) else 1.0
			_px(p.x, p.y, Color.WHITE, 1.0)
			_px(p.x - arm, p.y, FREEZE_MID, 1.0)
			_px(p.x + arm, p.y, FREEZE_MID, 1.0)
			_px(p.x, p.y - arm, FREEZE_HI, 1.0)
			_px(p.x, p.y + arm, FREEZE_HI, 1.0)

	# 2. Lencana status pixel-art 7x7 berbingkai gelap tepat di atas HP bar
	var n: int = active_ids.size()
	var spacing: float = 9.0
	var start_x: float = -float(n - 1) * spacing * 0.5
	for idx: int in n:
		var sid: StringName = active_ids[idx]
		var cx: float = roundf(start_x + float(idx) * spacing)
		var bob: float = roundf(sin(_clock * 5.0 + float(idx) * 1.4) * 0.6)
		var cy: float = roundf(_badge_y + bob)
		match sid:
			&"burn":
				_draw_badge_burn(cx, cy)
			&"poison":
				_draw_badge_poison(cx, cy)
			&"freeze":
				_draw_badge_freeze(cx, cy)


func _draw_badge_burn(cx: float, cy: float) -> void:
	var flick: float = -1.0 if (int(_clock * 10.0) % 2 == 0) else 0.0
	# Bingkai gelap 7x7 berbentuk lidah api
	draw_rect(Rect2(cx - 1.0, cy - 4.0 + flick, 3.0, 2.0), OUTLINE)
	draw_rect(Rect2(cx - 2.0, cy - 3.0, 5.0, 2.0), OUTLINE)
	draw_rect(Rect2(cx - 3.0, cy - 1.0, 7.0, 4.0), OUTLINE)
	draw_rect(Rect2(cx - 2.0, cy + 3.0, 5.0, 1.0), OUTLINE)
	# Isi nyala api merah -> oranye -> kuning-putih
	draw_rect(Rect2(cx, cy - 3.0 + flick, 1.0, 1.0), BURN_MID)
	draw_rect(Rect2(cx - 1.0, cy - 2.0, 3.0, 2.0), BURN_MID)
	draw_rect(Rect2(cx - 2.0, cy - 1.0, 5.0, 3.0), BURN_DARK)
	draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), BURN_MID)
	draw_rect(Rect2(cx - 1.0, cy, 3.0, 2.0), BURN_HI)
	draw_rect(Rect2(cx, cy + 1.0, 1.0, 1.0), Color.WHITE)


func _draw_badge_poison(cx: float, cy: float) -> void:
	# Bingkai gelap tetes racun
	draw_rect(Rect2(cx - 1.0, cy - 4.0, 3.0, 2.0), OUTLINE)
	draw_rect(Rect2(cx - 2.0, cy - 2.0, 5.0, 2.0), OUTLINE)
	draw_rect(Rect2(cx - 3.0, cy, 7.0, 3.0), OUTLINE)
	draw_rect(Rect2(cx - 2.0, cy + 3.0, 5.0, 1.0), OUTLINE)
	# Isi tetes hijau toksik + kilau putih + titik ungu tipis
	draw_rect(Rect2(cx, cy - 3.0, 1.0, 1.0), POISON_MID)
	draw_rect(Rect2(cx - 1.0, cy - 2.0, 3.0, 2.0), POISON_MID)
	draw_rect(Rect2(cx - 2.0, cy, 5.0, 2.0), POISON_DARK)
	draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), POISON_MID)
	draw_rect(Rect2(cx - 1.0, cy, 2.0, 2.0), POISON_HI)
	draw_rect(Rect2(cx - 1.0, cy, 1.0, 1.0), Color.WHITE)
	draw_rect(Rect2(cx + 1.0, cy + 1.0, 1.0, 1.0), POISON_VIO)


func _draw_badge_freeze(cx: float, cy: float) -> void:
	# Bingkai gelap kristal es 7x7
	draw_rect(Rect2(cx - 1.0, cy - 4.0, 3.0, 9.0), OUTLINE)
	draw_rect(Rect2(cx - 4.0, cy - 1.0, 9.0, 3.0), OUTLINE)
	draw_rect(Rect2(cx - 3.0, cy - 3.0, 7.0, 7.0), OUTLINE)
	# Salib & diagonal kristal es tajam
	draw_rect(Rect2(cx, cy - 3.0, 1.0, 7.0), FREEZE_MID)
	draw_rect(Rect2(cx - 3.0, cy, 7.0, 1.0), FREEZE_MID)
	draw_rect(Rect2(cx - 2.0, cy - 2.0, 1.0, 1.0), FREEZE_DARK)
	draw_rect(Rect2(cx + 2.0, cy - 2.0, 1.0, 1.0), FREEZE_DARK)
	draw_rect(Rect2(cx - 2.0, cy + 2.0, 1.0, 1.0), FREEZE_DARK)
	draw_rect(Rect2(cx + 2.0, cy + 2.0, 1.0, 1.0), FREEZE_DARK)
	draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), FREEZE_HI)
	draw_rect(Rect2(cx, cy, 1.0, 1.0), Color.WHITE)

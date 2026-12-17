class_name EnemyStatusVfx
extends Node2D
## Indikator lencana status pixel-art 12x12 (1:1 di atas HP bar) & aura partikel ringan untuk musuh:
## - `"stagger"`: ikon bintang retak emas + percikan goyah
## - `"burn"`   : ikon api + bara naik meliuk (EMBER)
## - `"poison"` : ikon tetes racun + gelembung toksik pecah
## - `"freeze"` : ikon kristal es + kilau es di badan/kaki
## Nol beban saat tidak ada status aktif (`visible = false`, `set_process(false)`).

const ORDER: Array[StringName] = [&"stagger", &"burn", &"poison", &"freeze"]
const IC_BURN: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_status_burn.png")
const IC_POISON: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_status_poison.png")
const IC_FREEZE: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_status_freeze.png")
const IC_STAGGER: Texture2D = preload("res://assets/art/ui/ivory_hud/ic_status_stagger.png")
const OUTLINE: Color = Color(0.10, 0.07, 0.09, 0.96)
const STAGGER_MID: Color = Color(0.98, 0.72, 0.22, 1.0)
const STAGGER_HI: Color = Color(1.0, 0.95, 0.62, 1.0)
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


func sync_statuses(statuses: Dictionary, badge_anchor_y: float = -34.0, body_height: float = 24.0, stagger_broken: bool = false) -> void:
	_badge_y = badge_anchor_y
	_body_h = maxf(14.0, body_height)
	active_ids.clear()
	if stagger_broken or float(statuses.get(&"stagger", 0.0)) > 0.0:
		active_ids.append(&"stagger")
	for sid: StringName in ORDER:
		if sid == &"stagger":
			continue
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
	elif sid == &"stagger":
		py = _rng.randf_range(-_body_h * 0.95, -_body_h * 0.55)
		vel = Vector2(_rng.randf_range(-12.0, 12.0), _rng.randf_range(-16.0, -6.0))
		life = _rng.randf_range(0.32, 0.48)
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
		elif kind == &"stagger":
			var cs: Color = Color.WHITE if u < 0.28 else (STAGGER_HI if u < 0.65 else STAGGER_MID)
			_px(p.x, p.y, cs, 2.0 if u < 0.40 else 1.0)

	# 2. Lencana status pixel-art 12x12 (1:1 Nearest) tepat di atas HP bar
	var n: int = active_ids.size()
	var spacing: float = 13.0
	var start_x: float = -float(n - 1) * spacing * 0.5
	for idx: int in n:
		var sid: StringName = active_ids[idx]
		var cx: float = roundf(start_x + float(idx) * spacing)
		var bob: float = roundf(sin(_clock * 5.0 + float(idx) * 1.4) * 0.8)
		var cy: float = roundf(_badge_y + bob)
		_draw_status_badge_icon(sid, cx, cy)


static func badge_texture_for(sid: StringName) -> Texture2D:
	match sid:
		&"stagger":
			return IC_STAGGER
		&"burn":
			return IC_BURN
		&"poison":
			return IC_POISON
		&"freeze":
			return IC_FREEZE
		_:
			return null


func _draw_status_badge_icon(sid: StringName, cx: float, cy: float) -> void:
	var tex: Texture2D = badge_texture_for(sid)
	if tex == null:
		return
	var sz: Vector2 = tex.get_size()
	draw_texture(tex, Vector2(roundf(cx - sz.x * 0.5), roundf(cy - sz.y * 0.5)))

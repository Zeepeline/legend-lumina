class_name PlayerFeedbackFx
extends Node2D
## Komponen VFX Piksel Murni untuk Rasa Tempur & Umpan Balik Tubuh Pemain (Android-safe, 480x270):
## 1) STATUS_AURA      — Child node lazy di Player (burn/poison/freeze), auto-sleep saat sehat (0 beban CPU)
## 2) ROLL_AFTERIMAGE  — Siluet bayangan guling hindar piksel + 3 garis angin 1-px (varian Mist Stalker)
## 3) ROLL_LAND_DUST   — Percikan debu pendaratan lembut saat keluar guling
## 4) HURT_BURST       — Kilat kejut merah-putih + percikan & selip debu knockback
## 5) FLASK_HEAL       — Pilar zamrud-emas + cincin 1-px + partikel tanda '+' naik mengikuti Player
## 6) LEVEL_UP         — Pilar kemenangan emas + 2 cincin rune 1-px + bintang naik mengikuti Player
## 7) DEFEAT_SOUL      — Cincin emas redup + butiran jiwa naik menjembatani munculnya LightTrace

enum FxMode {
	STATUS_AURA,
	ROLL_AFTERIMAGE,
	ROLL_LAND_DUST,
	HURT_BURST,
	FLASK_HEAL,
	LEVEL_UP,
	DEFEAT_SOUL,
	SPRINT_BURST,
	SKID_DUST,
	SPRINT_WISP,
	DASH_SHOCKWAVE,
}

const OUTLINE: Color = Color(0.10, 0.07, 0.08, 0.92)
const ROLL_BLUE_HI: Color = Color(0.76, 0.94, 1.0, 0.85)
const ROLL_BLUE_MID: Color = Color(0.42, 0.72, 0.96, 0.72)
const MIST_HI: Color = Color(0.92, 0.96, 1.0, 0.90)
const MIST_MID: Color = Color(0.64, 0.80, 0.94, 0.78)
const HURT_COLORS: Array[Color] = [
	Color(1.0, 0.96, 0.92, 1.0),
	Color(1.0, 0.42, 0.36, 1.0),
	Color(0.86, 0.20, 0.22, 1.0),
]
const DUST_COLORS: Array[Color] = [
	Color(0.90, 0.85, 0.74, 0.88),
	Color(0.74, 0.66, 0.54, 0.80),
]
const HEAL_COLORS: Array[Color] = [
	Color(0.88, 1.0, 0.84, 1.0),
	Color(0.42, 0.96, 0.56, 1.0),
	Color(1.0, 0.92, 0.48, 1.0),
]
const LEVEL_COLORS: Array[Color] = [
	Color(1.0, 1.0, 0.90, 1.0),
	Color(1.0, 0.88, 0.34, 1.0),
	Color(0.96, 0.68, 0.18, 1.0),
]
const SOUL_COLORS: Array[Color] = [
	Color(1.0, 0.98, 0.82, 0.94),
	Color(1.0, 0.86, 0.38, 0.88),
	Color(0.78, 0.96, 1.0, 0.84),
]

var mode: FxMode = FxMode.STATUS_AURA
var elapsed: float = 0.0
var duration: float = 0.30

var _host: Node2D = null
var _dir: Vector2 = Vector2.RIGHT
var _step_idx: int = 0
var _is_mist_stalker: bool = false
var _has_burn: bool = false
var _has_poison: bool = false
var _has_freeze: bool = false
var _clock: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _p_pos: PackedVector2Array = PackedVector2Array()
var _p_vel: PackedVector2Array = PackedVector2Array()
var _p_grav: PackedFloat32Array = PackedFloat32Array()
var _p_life: PackedFloat32Array = PackedFloat32Array()
var _p_max: PackedFloat32Array = PackedFloat32Array()
var _p_size: PackedFloat32Array = PackedFloat32Array()
var _p_col: PackedColorArray = PackedColorArray()


static func create_status_aura() -> PlayerFeedbackFx:
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.name = "PlayerStatusAuraFx"
	fx.mode = FxMode.STATUS_AURA
	fx.z_index = 4
	fx.visible = false
	fx.set_process(false)
	return fx


static func spawn_roll_afterimage(
	parent: Node,
	world_pos: Vector2,
	dir: Vector2,
	step_idx: int,
	is_mist_stalker: bool = false
) -> PlayerFeedbackFx:
	if parent == null:
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.ROLL_AFTERIMAGE
	fx.duration = 0.22
	fx.z_index = -1
	fx.global_position = world_pos
	fx._dir = dir.normalized() if dir.length_squared() > 0.01 else Vector2.RIGHT
	fx._step_idx = clampi(step_idx, 0, 2)
	fx._is_mist_stalker = is_mist_stalker
	parent.add_child(fx)
	return fx


static func spawn_roll_land_dust(parent: Node, world_pos: Vector2, dir: Vector2) -> PlayerFeedbackFx:
	if parent == null:
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.ROLL_LAND_DUST
	fx.duration = 0.26
	fx.z_index = 2
	fx.global_position = world_pos
	fx._dir = dir.normalized() if dir.length_squared() > 0.01 else Vector2.RIGHT
	parent.add_child(fx)
	fx._init_particles()
	return fx


## Ledakan angin & debu kaki saat mulai melesat lari (ala Hades / Celeste).
static func spawn_sprint_burst(parent: Node, world_pos: Vector2, dir: Vector2) -> PlayerFeedbackFx:
	if parent == null or DisplayServer.get_name() == "headless":
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.SPRINT_BURST
	fx.duration = 0.22
	fx.z_index = 2
	fx.global_position = world_pos
	fx._dir = dir.normalized() if dir.length_squared() > 0.01 else Vector2.RIGHT
	parent.add_child(fx)
	fx._init_particles()
	return fx


## Kepulan debu selip saat berbalik arah tajam atau berhenti mendadak dari sprint.
static func spawn_skid_dust(parent: Node, world_pos: Vector2, old_dir: Vector2) -> PlayerFeedbackFx:
	if parent == null or DisplayServer.get_name() == "headless":
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.SKID_DUST
	fx.duration = 0.26
	fx.z_index = 3
	fx.global_position = world_pos
	fx._dir = old_dir.normalized() if old_dir.length_squared() > 0.01 else Vector2.RIGHT
	parent.add_child(fx)
	fx._init_particles()
	return fx


## Pita angin tipis 1-px yang melintas di bahu saat berlari kencang.
static func spawn_sprint_wisp(parent: Node, world_pos: Vector2, dir: Vector2) -> PlayerFeedbackFx:
	if parent == null or DisplayServer.get_name() == "headless":
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.SPRINT_WISP
	fx.duration = 0.16
	fx.z_index = 4
	fx.global_position = world_pos
	fx._dir = dir.normalized() if dir.length_squared() > 0.01 else Vector2.RIGHT
	parent.add_child(fx)
	return fx


## Cincin kejut sonik tegak lurus saat meluncur dash/guling (ala Hyper Light Drifter / Dimraeth).
static func spawn_dash_shockwave(
	parent: Node,
	world_pos: Vector2,
	dir: Vector2,
	is_mist_stalker: bool = false
) -> PlayerFeedbackFx:
	if parent == null or DisplayServer.get_name() == "headless":
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.DASH_SHOCKWAVE
	fx.duration = 0.20
	fx.z_index = 5
	fx.global_position = world_pos
	fx._dir = dir.normalized() if dir.length_squared() > 0.01 else Vector2.RIGHT
	fx._is_mist_stalker = is_mist_stalker
	parent.add_child(fx)
	fx._init_particles()
	return fx


static func spawn_hurt_burst(parent: Node, world_pos: Vector2, knock_dir: Vector2) -> PlayerFeedbackFx:
	if parent == null:
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.HURT_BURST
	fx.duration = 0.30
	fx.z_index = 18
	fx.global_position = world_pos
	fx._dir = knock_dir.normalized() if knock_dir.length_squared() > 0.01 else Vector2.DOWN
	parent.add_child(fx)
	fx._init_particles()
	return fx


static func spawn_flask_heal(parent: Node, host: Node2D) -> PlayerFeedbackFx:
	if parent == null:
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.FLASK_HEAL
	fx.duration = 0.56
	fx.z_index = 16
	fx._host = host
	if host != null and is_instance_valid(host):
		fx.global_position = host.global_position
	parent.add_child(fx)
	fx._init_particles()
	return fx


static func spawn_level_up(parent: Node, host: Node2D) -> PlayerFeedbackFx:
	if parent == null:
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.LEVEL_UP
	fx.duration = 0.84
	fx.z_index = 19
	fx._host = host
	if host != null and is_instance_valid(host):
		fx.global_position = host.global_position
	parent.add_child(fx)
	fx._init_particles()
	return fx


static func spawn_defeat_soul(parent: Node, world_pos: Vector2) -> PlayerFeedbackFx:
	if parent == null:
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.DEFEAT_SOUL
	fx.duration = 1.20
	fx.z_index = 15
	fx.global_position = world_pos
	parent.add_child(fx)
	fx._init_particles()
	return fx


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rng.randomize()
	if mode == FxMode.STATUS_AURA:
		var any_st: bool = _has_burn or _has_poison or _has_freeze
		visible = any_st
		set_process(any_st)
	elif _p_life.is_empty():
		_init_particles()


func sync_statuses(active_statuses: Dictionary) -> void:
	var nb: bool = float(active_statuses.get(&"burn", active_statuses.get("burn", 0.0))) > 0.0
	var np: bool = float(active_statuses.get(&"poison", active_statuses.get("poison", 0.0))) > 0.0
	var nf: bool = float(active_statuses.get(&"freeze", active_statuses.get("freeze", 0.0))) > 0.0
	var any_st: bool = nb or np or nf
	if nb == _has_burn and np == _has_poison and nf == _has_freeze and visible == any_st:
		return
	_has_burn = nb
	_has_poison = np
	_has_freeze = nf
	visible = any_st
	set_process(any_st)
	if any_st:
		queue_redraw()


func has_active_status_vfx() -> bool:
	return _has_burn or _has_poison or _has_freeze


func _init_particles() -> void:
	_p_pos.clear()
	_p_vel.clear()
	_p_grav.clear()
	_p_life.clear()
	_p_max.clear()
	_p_size.clear()
	_p_col.clear()
	match mode:
		FxMode.ROLL_LAND_DUST:
			for i: int in 6:
				var side: float = -1.0 if (i % 2 == 0) else 1.0
				var vx: float = -_dir.x * _rng.randf_range(12.0, 26.0) + side * _rng.randf_range(6.0, 14.0)
				var vy: float = _rng.randf_range(-16.0, -4.0)
				var lf: float = _rng.randf_range(0.16, 0.25)
				_p_pos.append(Vector2(side * 4.0, -1.0))
				_p_vel.append(Vector2(vx, vy))
				_p_grav.append(35.0)
				_p_life.append(lf)
				_p_max.append(lf)
				_p_size.append(2.0 if i < 3 else 1.5)
				_p_col.append(DUST_COLORS[i % DUST_COLORS.size()])
		FxMode.SPRINT_BURST:
			var perp_sb: Vector2 = Vector2(-_dir.y, _dir.x)
			for i: int in 6:
				var side_sb: float = -1.0 if (i % 2 == 0) else 1.0
				var v_sb: Vector2 = -_dir * _rng.randf_range(26.0, 52.0) + perp_sb * (side_sb * _rng.randf_range(8.0, 18.0))
				var lf_sb: float = _rng.randf_range(0.14, 0.22)
				_p_pos.append(Vector2(0.0, -2.0) - _dir * 3.0 + perp_sb * (side_sb * 3.0))
				_p_vel.append(Vector2(v_sb.x, v_sb.y - 6.0))
				_p_grav.append(20.0)
				_p_life.append(lf_sb)
				_p_max.append(lf_sb)
				_p_size.append(2.0 if i < 2 else 1.0)
				_p_col.append(ROLL_BLUE_HI if i >= 4 else DUST_COLORS[i % DUST_COLORS.size()])
		FxMode.SKID_DUST:
			var perp_sk: Vector2 = Vector2(-_dir.y, _dir.x)
			for i: int in 7:
				var side_sk: float = -1.0 if (i % 2 == 0) else 1.0
				var v_sk: Vector2 = _dir * _rng.randf_range(22.0, 46.0) + perp_sk * (side_sk * _rng.randf_range(6.0, 16.0))
				var lf_sk: float = _rng.randf_range(0.16, 0.26)
				_p_pos.append(Vector2(0.0, -1.0) + _dir * 3.0 + perp_sk * (side_sk * 2.5))
				_p_vel.append(Vector2(v_sk.x, v_sk.y - 10.0))
				_p_grav.append(28.0)
				_p_life.append(lf_sk)
				_p_max.append(lf_sk)
				_p_size.append(2.0 if i < 4 else 1.0)
				_p_col.append(DUST_COLORS[i % DUST_COLORS.size()])
		FxMode.DASH_SHOCKWAVE:
			var perp_ds: Vector2 = Vector2(-_dir.y, _dir.x)
			var c_ds: Color = MIST_HI if _is_mist_stalker else ROLL_BLUE_HI
			for i: int in 6:
				var side_ds: float = -1.0 if (i % 2 == 0) else 1.0
				var v_ds: Vector2 = -_dir * _rng.randf_range(38.0, 72.0) + perp_ds * (side_ds * _rng.randf_range(12.0, 26.0))
				var lf_ds: float = _rng.randf_range(0.12, 0.19)
				_p_pos.append(Vector2(0.0, -10.0) + perp_ds * (side_ds * 4.0))
				_p_vel.append(v_ds)
				_p_grav.append(0.0)
				_p_life.append(lf_ds)
				_p_max.append(lf_ds)
				_p_size.append(1.0)
				_p_col.append(Color.WHITE if i < 2 else c_ds)
		FxMode.HURT_BURST:
			for i: int in 8:
				var base_a: float = atan2(_dir.y, _dir.x)
				var ang: float = base_a + _rng.randf_range(-1.35, 1.35)
				var spd: float = _rng.randf_range(34.0, 74.0)
				var lf: float = _rng.randf_range(0.16, 0.28)
				_p_pos.append(Vector2(_rng.randf_range(-2.0, 2.0), _rng.randf_range(-2.0, 2.0)))
				_p_vel.append(Vector2(cos(ang) * spd, sin(ang) * spd - 8.0))
				_p_grav.append(120.0)
				_p_life.append(lf)
				_p_max.append(lf)
				_p_size.append(2.0 if i < 4 else 1.5)
				_p_col.append(HURT_COLORS[i % HURT_COLORS.size()])
		FxMode.FLASK_HEAL:
			for i: int in 10:
				var ang: float = TAU * float(i) / 10.0
				var lf: float = _rng.randf_range(0.34, 0.54)
				_p_pos.append(Vector2(cos(ang) * _rng.randf_range(4.0, 11.0), sin(ang) * 3.5 - _rng.randf_range(0.0, 8.0)))
				_p_vel.append(Vector2(cos(ang) * 4.0, -_rng.randf_range(28.0, 48.0)))
				_p_grav.append(-10.0)
				_p_life.append(lf)
				_p_max.append(lf)
				_p_size.append(2.0 if (i % 2 == 0) else 1.5)
				_p_col.append(HEAL_COLORS[i % HEAL_COLORS.size()])
		FxMode.LEVEL_UP:
			for i: int in 16:
				var ang: float = TAU * float(i) / 16.0
				var lf: float = _rng.randf_range(0.48, 0.80)
				_p_pos.append(Vector2(cos(ang) * _rng.randf_range(6.0, 16.0), sin(ang) * 5.0 - _rng.randf_range(0.0, 10.0)))
				_p_vel.append(Vector2(cos(ang) * 6.0, -_rng.randf_range(34.0, 64.0)))
				_p_grav.append(-14.0)
				_p_life.append(lf)
				_p_max.append(lf)
				_p_size.append(2.0 if (i % 3 == 0) else 1.5)
				_p_col.append(LEVEL_COLORS[i % LEVEL_COLORS.size()])
		FxMode.DEFEAT_SOUL:
			for i: int in 10:
				var ang: float = TAU * float(i) / 10.0
				var lf: float = _rng.randf_range(0.75, 1.15)
				_p_pos.append(Vector2(cos(ang) * _rng.randf_range(5.0, 13.0), sin(ang) * 4.5 - _rng.randf_range(0.0, 6.0)))
				_p_vel.append(Vector2(cos(ang + 0.8) * 5.0, -_rng.randf_range(18.0, 36.0)))
				_p_grav.append(-6.0)
				_p_life.append(lf)
				_p_max.append(lf)
				_p_size.append(2.0 if (i % 2 == 0) else 1.5)
				_p_col.append(SOUL_COLORS[i % SOUL_COLORS.size()])


func step_for_preview(dt: float) -> void:
	var sub: int = maxi(1, int(ceilf(dt / 0.04)))
	var h: float = dt / float(sub)
	for _i: int in sub:
		_step_sim(h)
	queue_redraw()


func _step_sim(delta: float) -> void:
	_clock += delta
	if mode == FxMode.STATUS_AURA:
		return
	elapsed += delta
	if _host != null and is_instance_valid(_host):
		global_position = _host.global_position
	var i: int = _p_life.size() - 1
	while i >= 0:
		var nl: float = _p_life[i] - delta
		if nl <= 0.0:
			_p_pos.remove_at(i)
			_p_vel.remove_at(i)
			_p_grav.remove_at(i)
			_p_life.remove_at(i)
			_p_max.remove_at(i)
			_p_size.remove_at(i)
			_p_col.remove_at(i)
		else:
			_p_life[i] = nl
			var v: Vector2 = _p_vel[i]
			v.y += _p_grav[i] * delta
			_p_vel[i] = v
			_p_pos[i] = _p_pos[i] + v * delta
		i -= 1


func _process(delta: float) -> void:
	_step_sim(delta)
	if mode != FxMode.STATUS_AURA and elapsed >= duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	match mode:
		FxMode.STATUS_AURA:
			_draw_status_aura()
		FxMode.ROLL_AFTERIMAGE:
			_draw_roll_afterimage()
		FxMode.ROLL_LAND_DUST:
			_draw_particles()
		FxMode.HURT_BURST:
			_draw_hurt_burst()
			_draw_particles()
		FxMode.FLASK_HEAL:
			_draw_flask_heal()
			_draw_particles()
		FxMode.LEVEL_UP:
			_draw_level_up()
			_draw_particles()
		FxMode.DEFEAT_SOUL:
			_draw_defeat_soul()
			_draw_particles()
		FxMode.SPRINT_BURST:
			_draw_sprint_burst()
			_draw_particles()
		FxMode.SKID_DUST:
			_draw_particles()
		FxMode.SPRINT_WISP:
			_draw_sprint_wisp()
		FxMode.DASH_SHOCKWAVE:
			_draw_dash_shockwave()
			_draw_particles()


func _draw_particles() -> void:
	for i: int in _p_life.size():
		var ratio: float = clampf(_p_life[i] / maxf(_p_max[i], 0.01), 0.0, 1.0)
		var c: Color = _p_col[i]
		c.a *= minf(1.0, ratio * 1.8)
		var px: float = roundf(_p_pos[i].x)
		var py: float = roundf(_p_pos[i].y)
		var sz: float = _p_size[i]
		if _p_grav[i] > 50.0:
			draw_rect(Rect2(px - 0.5, py - 0.5, sz + 1.0, sz + 1.0), Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, c.a * 0.6))
		draw_rect(Rect2(px, py, sz, sz), c)


func _draw_status_aura() -> void:
	# Partikel elemental ringan di pinggir tubuh Arka (tidak pernah menutupi wajah!)
	if _has_burn:
		for i: int in 4:
			var side: float = -1.0 if (i % 2 == 0) else 1.0
			var ph: float = fmod(_clock * 1.9 + float(i) * 0.25, 1.0)
			var bx: float = roundf(side * (8.5 + float(i / 2) * 3.0) + sin(_clock * 8.0 + float(i)) * 1.2)
			var by: float = roundf(-4.0 - ph * 22.0)
			var ba: float = sin(ph * PI) * 0.95
			draw_rect(Rect2(bx - 1.0, by - 1.0, 3.0, 4.0), Color(0.96, 0.34, 0.12, ba))
			draw_rect(Rect2(bx, by, 1.5, 2.5), Color(1.0, 0.88, 0.32, ba))
			draw_rect(Rect2(bx, by - 2.0, 1.0, 1.0), Color(1.0, 0.96, 0.72, ba * 0.85))
	if _has_poison:
		for i: int in 4:
			var side: float = -1.0 if (i % 2 == 0) else 1.0
			var ph: float = fmod(_clock * 1.35 + float(i) * 0.27, 1.0)
			var px: float = roundf(side * (9.5 + sin(_clock * 4.0 + float(i) * 2.0) * 2.0))
			var py: float = roundf(-5.0 - ph * 24.0)
			var pa: float = sin(ph * PI) * 0.92
			if ph < 0.82:
				draw_rect(Rect2(px - 1.0, py - 1.0, 3.0, 3.0), Color(0.14, 0.42, 0.18, pa))
				draw_rect(Rect2(px, py, 2.0, 2.0), Color(0.46, 0.94, 0.36, pa))
				draw_rect(Rect2(px, py, 1.0, 1.0), Color(0.88, 1.0, 0.82, pa))
			else:
				# Gelembung pecah jadi 2 titik toksik
				draw_rect(Rect2(px - 2.0, py, 1.0, 1.0), Color(0.54, 0.98, 0.42, pa))
				draw_rect(Rect2(px + 2.0, py - 1.0, 1.0, 1.0), Color(0.54, 0.98, 0.42, pa))
	if _has_freeze:
		# Lapisan embun beku tipis 1-px di sekitar sepatu + 3 kristal es berputar
		ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2(0.0, 0.0), 11.0, 4.5, Color(0.68, 0.95, 1.0, 0.58), 20)
		for i: int in 3:
			var ang: float = _clock * 2.1 + TAU * float(i) / 3.0
			var fx: float = roundf(cos(ang) * 11.0)
			var fy: float = roundf(-7.0 + sin(ang) * 4.0)
			draw_rect(Rect2(fx, fy - 2.0, 1.0, 5.0), Color(0.64, 0.94, 1.0, 0.92))
			draw_rect(Rect2(fx - 2.0, fy, 5.0, 1.0), Color(0.64, 0.94, 1.0, 0.92))
			draw_rect(Rect2(fx, fy, 1.0, 1.0), Color.WHITE)


func _draw_roll_afterimage() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var step_fade: float = 0.52 + float(_step_idx) * 0.14
	var alpha: float = (1.0 - p) * step_fade
	var hi: Color = MIST_HI if _is_mist_stalker else ROLL_BLUE_HI
	var mid: Color = MIST_MID if _is_mist_stalker else ROLL_BLUE_MID
	var c_hi: Color = Color(hi.r, hi.g, hi.b, alpha)
	var c_mid: Color = Color(mid.r, mid.g, mid.b, alpha * 0.85)
	var c_deep: Color = Color(mid.r * 0.65, mid.g * 0.72, mid.b * 0.92, alpha * 0.65)

	# Siluet tubuh piksel membungkuk melesat searah guling (kepala membulat + syal berkibar + jubah meruncing)
	var lean_x: float = roundf(_dir.x * 3.0)
	var lean_y: float = roundf(_dir.y * 2.0)
	var back_x: float = roundf(-_dir.x * 4.0)
	# Kepala siluet membulat (tanpa sudut kotak tajam)
	draw_rect(Rect2(-3.0 + lean_x, -27.0 + lean_y, 6.0, 1.0), c_hi)
	draw_rect(Rect2(-4.0 + lean_x, -26.0 + lean_y, 8.0, 5.0), c_mid)
	draw_rect(Rect2(-3.0 + lean_x, -26.0 + lean_y, 6.0, 2.0), c_hi)
	draw_rect(Rect2(-3.0 + lean_x, -21.0 + lean_y, 6.0, 2.0), c_mid)
	# Ujung syal berkibar ke belakang arah gerak
	draw_rect(Rect2(-2.0 + back_x, -19.0, 5.0, 2.0), c_hi)
	draw_rect(Rect2(-3.0 + back_x * 1.6, -18.0, 4.0, 2.0), c_mid)
	# Badan & jubah meruncing ke belakang arah gerak
	draw_rect(Rect2(-4.0, -19.0, 8.0, 11.0), c_mid)
	draw_rect(Rect2(-4.0 - lean_x, -16.0, 8.0, 8.0), c_deep)
	# Kaki melangkah/melipat
	draw_rect(Rect2(-4.0, -8.0, 3.0, 6.0), c_deep)
	draw_rect(Rect2(1.0 + lean_x * 0.5, -8.0, 3.0, 5.0), c_deep)

	# 3 garis angin kecepatan 1-px tajam mengarah ke belakang (-_dir)
	var back: Vector2 = -_dir
	var perp: Vector2 = Vector2(-_dir.y, _dir.x)
	var ys: Array[float] = [-21.0, -13.0, -6.0]
	var lens: Array[float] = [11.0, 15.0, 9.0]
	for k: int in 3:
		var start_p: Vector2 = Vector2(0.0, ys[k]) + back * 4.0 + perp * (float(k - 1) * 1.5)
		var seg_len: float = lens[k] * (1.0 - p * 0.55)
		var steps_l: int = maxi(2, int(seg_len))
		for s_i: int in steps_l:
			var pt: Vector2 = start_p + back * float(s_i)
			var col_l: Color = Color(1.0, 1.0, 1.0, alpha * 0.92) if s_i < 3 else c_hi
			draw_rect(Rect2(roundf(pt.x), roundf(pt.y), 1.0, 1.0), col_l)


func _draw_sprint_burst() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var alpha: float = (1.0 - p) * 0.85
	var back: Vector2 = -_dir
	var perp: Vector2 = Vector2(-_dir.y, _dir.x)
	var r: float = lerpf(4.0, 12.0, p)
	# Busur angin melengkung di belakang tumit saat melesat
	for i: int in 14:
		var u: float = float(i) / 13.0
		var ang: float = lerpf(-1.15, 1.15, u)
		var pt: Vector2 = Vector2(0.0, -3.0) + back * (3.0 + p * 6.0) + (back * cos(ang) + perp * sin(ang)) * r
		var c: Color = Color(1.0, 1.0, 1.0, alpha) if absf(u - 0.5) < 0.2 else Color(ROLL_BLUE_HI.r, ROLL_BLUE_HI.g, ROLL_BLUE_HI.b, alpha * 0.8)
		draw_rect(Rect2(roundf(pt.x), roundf(pt.y), 1.0, 1.0), c)


func _draw_sprint_wisp() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var alpha: float = sin(p * PI) * 0.72
	var back: Vector2 = -_dir
	var perp: Vector2 = Vector2(-_dir.y, _dir.x)
	var wlen: int = maxi(3, int(lerpf(11.0, 5.0, p)))
	var side_off: float = 6.0 if (int(global_position.x + global_position.y) % 2 == 0) else -6.0
	var origin: Vector2 = Vector2(0.0, -11.0) + perp * side_off + back * (2.0 + p * 9.0)
	for i: int in wlen:
		var pt: Vector2 = origin + back * float(i)
		var col: Color = Color(1.0, 1.0, 1.0, alpha) if i < 2 else Color(ROLL_BLUE_HI.r, ROLL_BLUE_HI.g, ROLL_BLUE_HI.b, alpha * 0.75)
		draw_rect(Rect2(roundf(pt.x), roundf(pt.y), 1.0, 1.0), col)


func _draw_dash_shockwave() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var alpha: float = (1.0 - p) * 0.94
	var perp: Vector2 = Vector2(-_dir.y, _dir.x)
	var rx: float = lerpf(4.0, 14.0, 1.0 - pow(1.0 - p, 2.0))
	var ry: float = rx * 0.48
	var c_hi: Color = Color.WHITE if p < 0.25 else (MIST_HI if _is_mist_stalker else ROLL_BLUE_HI)
	var c_mid: Color = MIST_MID if _is_mist_stalker else ROLL_BLUE_MID
	c_hi.a = alpha
	c_mid.a = alpha * 0.80
	# Cincin sonik tegak lurus arah luncur yang retak terbuka (BROKEN RING)
	var steps: int = 24
	for i: int in steps:
		var frac: float = float(i) / float(steps)
		var seg: float = fposmod(frac * 4.0 + 0.1, 1.0)
		if p > 0.35 and seg > (1.0 - p * 0.72):
			continue
		var ang: float = frac * TAU
		var pt: Vector2 = Vector2(0.0, -10.0) + perp * (cos(ang) * rx) + _dir * (sin(ang) * ry)
		draw_rect(Rect2(roundf(pt.x), roundf(pt.y), 1.0, 1.0), c_hi if (i % 2 == 0) else c_mid)


func _draw_hurt_burst() -> void:
	if elapsed < 0.16:
		var fp: float = 1.0 - elapsed / 0.16
		var arm: int = maxi(2, int(roundf(lerpf(6.0, 2.0, 1.0 - fp))))
		ExplorationJuiceFx.draw_pixel_star(self, Vector2.ZERO, arm, Color(1.0, 0.38, 0.34, fp), Color.WHITE)
		# 2 garis selip mundur searah knockback
		var perp: Vector2 = Vector2(-_dir.y, _dir.x)
		for s: int in [-1, 1]:
			var a: Vector2 = perp * float(s) * 4.0
			var b: Vector2 = a + _dir * (10.0 * fp + 4.0)
			ExplorationJuiceFx.draw_pixel_line(self, a, b, Color(1.0, 0.88, 0.78, fp * 0.85))


func _draw_flask_heal() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var ba: float = sin(p * PI)
	# Pilar cahaya zamrud-emas lembut 3 lapis di sekeliling Arka
	var bh: float = roundf(lerpf(20.0, 48.0, minf(1.0, p * 2.2)))
	var w_out: float = roundf(lerpf(18.0, 8.0, p))
	var w_core: float = maxf(2.0, roundf(w_out * 0.35))
	draw_rect(Rect2(-w_out * 0.5, -bh, w_out, bh + 2.0), Color(0.32, 0.92, 0.52, ba * 0.24))
	draw_rect(Rect2(-w_core * 0.5, -bh + 4.0, w_core, bh - 2.0), Color(0.88, 1.0, 0.76, ba * 0.55))
	# Cincin lantai 1-px mengembang
	var rx: float = lerpf(6.0, 18.0, p)
	ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2(0.0, 0.0), rx, rx * 0.42, Color(0.56, 1.0, 0.68, (1.0 - p) * 0.88), 24)
	# 3 tanda silang '+' piksel 3x3 melayang naik
	for k: int in 3:
		var xp: float = float(k - 1) * 9.0
		var yp: float = roundf(-10.0 - p * 24.0 - float(k % 2) * 6.0)
		var pa: float = ba * 0.96
		draw_rect(Rect2(xp - 1.0, yp, 3.0, 1.0), Color(0.58, 1.0, 0.68, pa))
		draw_rect(Rect2(xp, yp - 1.0, 1.0, 3.0), Color(1.0, 0.98, 0.76, pa))


func _draw_level_up() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var ba: float = sin(p * PI)
	# Pilar kemenangan emas tinggi 68 px
	var bh: float = roundf(lerpf(28.0, 68.0, minf(1.0, p * 2.4)))
	var w_out: float = roundf(lerpf(22.0, 10.0, p))
	var w_mid: float = maxf(4.0, roundf(w_out * 0.56))
	var w_core: float = maxf(2.0, roundf(w_out * 0.24))
	draw_rect(Rect2(-w_out * 0.5, -bh, w_out, bh + 3.0), Color(0.92, 0.62, 0.14, ba * 0.28))
	draw_rect(Rect2(-w_mid * 0.5, -bh + 4.0, w_mid, bh), Color(1.0, 0.86, 0.30, ba * 0.46))
	draw_rect(Rect2(-w_core * 0.5, -bh + 8.0, w_core, bh - 4.0), Color(1.0, 0.98, 0.80, ba * 0.82))
	# 2 cincin rune piksel 1-px mengembang + 8 tanda rune kardinal emas
	for r_i: int in 2:
		var rp: float = clampf((elapsed - float(r_i) * 0.14) / 0.68, 0.0, 1.0)
		if rp <= 0.0 or rp >= 1.0:
			continue
		var rx: float = lerpf(8.0, 28.0, rp)
		var ry: float = rx * 0.42
		var ra: float = (1.0 - rp) * 0.94
		var rc: Color = Color(1.0, 0.92, 0.42, ra) if r_i == 0 else Color(1.0, 0.98, 0.80, ra)
		ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2(0.0, 1.0), rx, ry, rc, 28)
		if r_i == 0:
			for k: int in 8:
				var ka: float = TAU * float(k) / 8.0 + elapsed * 1.1
				var kx: float = roundf(cos(ka) * rx)
				var ky: float = roundf(1.0 + sin(ka) * ry)
				draw_rect(Rect2(kx, ky, 1.5, 1.5), Color(1.0, 1.0, 0.88, ra))
	# Bintang mahkota di atas kepala Arka
	var sy: float = roundf(-36.0 - p * 14.0)
	ExplorationJuiceFx.draw_pixel_star(self, Vector2(0.0, sy), 4 if p < 0.55 else 3, Color(1.0, 0.94, 0.48, ba))
	ExplorationJuiceFx.draw_pixel_star(self, Vector2(-10.0, sy + 10.0), 2, Color(1.0, 0.96, 0.72, ba))
	ExplorationJuiceFx.draw_pixel_star(self, Vector2(10.0, sy + 8.0), 2, Color(1.0, 0.96, 0.72, ba))


func _draw_defeat_soul() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var a: float = sin(p * PI)
	# Cincin emas redup di tanah menjembatani munculnya Jejak Cahaya
	ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(0.0, 2.0), 12.0, 5.0, Color(1.0, 0.86, 0.34, a * 0.22))
	ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2(0.0, 2.0), 12.0 + p * 4.0, 5.0 + p * 1.8, Color(1.0, 0.94, 0.56, a * 0.78), 24)
	# Inti cahaya jiwa melayang perlahan ke atas
	var soul_y: float = roundf(-6.0 - p * 24.0)
	ExplorationJuiceFx.draw_pixel_star(self, Vector2(0.0, soul_y), 3, Color(1.0, 0.94, 0.56, a * 0.90))

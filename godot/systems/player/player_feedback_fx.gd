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
## 8) PERFECT_DODGE    — Cincin kejut biru-perak + 2 garis kilatan silang + 4 bintang biru-putih
## 9) COUNTER_READY_SPARK — Kilatan silang emas + cincin kecil cepat saat serangan balik dilepaskan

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
	PERFECT_DODGE,
	COUNTER_READY_SPARK,
}

const OUTLINE: Color = Color(0.10, 0.07, 0.08, 0.92)
const AURA_REDRAW_STEP_HIGH: float = 0.066
const AURA_REDRAW_STEP_LOW: float = 0.10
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
const ROLL_STREAK_YS: Array[float] = [-21.0, -13.0, -6.0]
const ROLL_STREAK_LENS: Array[float] = [11.0, 15.0, 9.0]

static var _shared_rng: RandomNumberGenerator = null

var mode: FxMode = FxMode.STATUS_AURA:
	set(value):
		mode = value
		_apply_mode_material()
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
var _aura_redraw_accum: float = 0.0
var _initialized: bool = false
var _init_count: int = 0

var _p_pos: PackedVector2Array = PackedVector2Array()
var _p_vel: PackedVector2Array = PackedVector2Array()
var _p_grav: PackedFloat32Array = PackedFloat32Array()
var _p_life: PackedFloat32Array = PackedFloat32Array()
var _p_max: PackedFloat32Array = PackedFloat32Array()
var _p_size: PackedFloat32Array = PackedFloat32Array()
var _p_col: PackedColorArray = PackedColorArray()


static func _get_rng() -> RandomNumberGenerator:
	if _shared_rng == null:
		_shared_rng = RandomNumberGenerator.new()
		_shared_rng.randomize()
	return _shared_rng


static func _is_low_visual_quality() -> bool:
	return GameStateStore.ref != null and not GameStateStore.ref.visual_quality_high


static func _meta_key_for_pillar(target_mode: FxMode) -> StringName:
	if target_mode == FxMode.FLASK_HEAL:
		return &"_active_flask_heal_fx"
	if target_mode == FxMode.LEVEL_UP:
		return &"_active_level_up_fx"
	return &""


static func _find_active_pillar_fx(parent: Node, host: Node2D, target_mode: FxMode) -> PlayerFeedbackFx:
	if host != null and is_instance_valid(host):
		var mkey: StringName = _meta_key_for_pillar(target_mode)
		if mkey != &"" and host.has_meta(mkey):
			var prev_v: Variant = host.get_meta(mkey)
			if prev_v is Object and is_instance_valid(prev_v as Object):
				var prev_fx: PlayerFeedbackFx = prev_v as PlayerFeedbackFx
				if prev_fx != null and not prev_fx.is_queued_for_deletion() and prev_fx.mode == target_mode and prev_fx.elapsed < prev_fx.duration:
					return prev_fx
		for ch: Node in host.get_children():
			if ch is PlayerFeedbackFx and not ch.is_queued_for_deletion():
				var cfx: PlayerFeedbackFx = ch as PlayerFeedbackFx
				if cfx.mode == target_mode and cfx.elapsed < cfx.duration:
					if mkey != &"":
						host.set_meta(mkey, cfx)
					return cfx
	if parent != null and parent != host and host != null and is_instance_valid(host):
		for pch: Node in parent.get_children():
			if pch is PlayerFeedbackFx and not pch.is_queued_for_deletion():
				var pfx: PlayerFeedbackFx = pch as PlayerFeedbackFx
				if pfx.mode == target_mode and pfx._host == host and pfx.elapsed < pfx.duration:
					var mkey2: StringName = _meta_key_for_pillar(target_mode)
					if mkey2 != &"":
						host.set_meta(mkey2, pfx)
					return pfx
	return null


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
	fx._ensure_initialized()
	return fx


## Ledakan angin & debu kaki saat mulai melesat lari (ala Hades / Celeste).
static func spawn_sprint_burst(
	parent: Node,
	world_pos: Vector2,
	dir: Vector2,
	force_in_headless: bool = false
) -> PlayerFeedbackFx:
	if parent == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.SPRINT_BURST
	fx.duration = 0.22
	fx.z_index = 2
	fx.global_position = world_pos
	fx._dir = dir.normalized() if dir.length_squared() > 0.01 else Vector2.RIGHT
	parent.add_child(fx)
	fx._ensure_initialized()
	return fx


## Kepulan debu selip saat berbalik arah tajam atau berhenti mendadak dari sprint.
static func spawn_skid_dust(
	parent: Node,
	world_pos: Vector2,
	old_dir: Vector2,
	force_in_headless: bool = false
) -> PlayerFeedbackFx:
	if parent == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.SKID_DUST
	fx.duration = 0.26
	fx.z_index = 3
	fx.global_position = world_pos
	fx._dir = old_dir.normalized() if old_dir.length_squared() > 0.01 else Vector2.RIGHT
	parent.add_child(fx)
	fx._ensure_initialized()
	return fx


## Pita angin tipis 1-px yang melintas di bahu saat berlari kencang.
static func spawn_sprint_wisp(
	parent: Node,
	world_pos: Vector2,
	dir: Vector2,
	force_in_headless: bool = false
) -> PlayerFeedbackFx:
	if parent == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return null
	if _is_low_visual_quality():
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
	is_mist_stalker: bool = false,
	force_in_headless: bool = false
) -> PlayerFeedbackFx:
	if parent == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return null
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.DASH_SHOCKWAVE
	fx.duration = 0.20
	fx.z_index = 5
	fx.global_position = world_pos
	fx._dir = dir.normalized() if dir.length_squared() > 0.01 else Vector2.RIGHT
	fx._is_mist_stalker = is_mist_stalker
	parent.add_child(fx)
	fx._ensure_initialized()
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
	fx._ensure_initialized()
	return fx


static func spawn_flask_heal(parent: Node, host: Node2D) -> PlayerFeedbackFx:
	if parent == null:
		return null
	var existing: PlayerFeedbackFx = _find_active_pillar_fx(parent, host, FxMode.FLASK_HEAL)
	if existing != null:
		existing.elapsed = 0.0
		if host != null and is_instance_valid(host):
			existing.global_position = host.global_position
		for p_i: int in existing._p_life.size():
			existing._p_life[p_i] = existing._p_max[p_i]
		existing.queue_redraw()
		return existing
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.FLASK_HEAL
	fx.duration = 0.56
	fx.z_index = 16
	fx._host = host
	if host != null and is_instance_valid(host):
		fx.global_position = host.global_position
		host.set_meta(&"_active_flask_heal_fx", fx)
	parent.add_child(fx)
	fx._ensure_initialized()
	return fx


static func spawn_level_up(parent: Node, host: Node2D) -> PlayerFeedbackFx:
	if parent == null:
		return null
	var existing: PlayerFeedbackFx = _find_active_pillar_fx(parent, host, FxMode.LEVEL_UP)
	if existing != null:
		existing.elapsed = 0.0
		if host != null and is_instance_valid(host):
			existing.global_position = host.global_position
		for p_i: int in existing._p_life.size():
			existing._p_life[p_i] = existing._p_max[p_i]
		existing.queue_redraw()
		return existing
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.LEVEL_UP
	fx.duration = 0.84
	fx.z_index = 19
	fx._host = host
	if host != null and is_instance_valid(host):
		fx.global_position = host.global_position
		host.set_meta(&"_active_level_up_fx", fx)
	parent.add_child(fx)
	fx._ensure_initialized()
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
	fx._ensure_initialized()
	return fx


## Cincin shockwave biru-perak + 2 garis kilatan silang + 4 percikan bintang biru-putih saat Elak Sempurna.
static func spawn_perfect_dodge_fx(parent: Node, pos: Vector2, facing_dir: Vector2) -> void:
	if parent == null:
		return
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.PERFECT_DODGE
	fx.duration = 0.24
	fx.z_index = 18
	fx.global_position = pos
	fx._dir = facing_dir.normalized() if facing_dir.length_squared() > 0.01 else Vector2.RIGHT
	parent.add_child(fx)


## Kilatan silang emas + cincin kecil cepat saat serangan balik (Counter Ready) dilepaskan.
static func spawn_counter_ready_spark(parent: Node, pos: Vector2) -> void:
	if parent == null:
		return
	var fx: PlayerFeedbackFx = PlayerFeedbackFx.new()
	fx.mode = FxMode.COUNTER_READY_SPARK
	fx.duration = 0.18
	fx.z_index = 19
	fx.global_position = pos
	parent.add_child(fx)


static func _is_unshaded_mode(m: FxMode) -> bool:
	match m:
		FxMode.PERFECT_DODGE, \
		FxMode.COUNTER_READY_SPARK, \
		FxMode.HURT_BURST, \
		FxMode.FLASK_HEAL, \
		FxMode.LEVEL_UP, \
		FxMode.DEFEAT_SOUL, \
		FxMode.STATUS_AURA, \
		FxMode.DASH_SHOCKWAVE:
			return true
		_:
			return false


func _apply_mode_material() -> void:
	material = NightLightFx.unshaded_material() if _is_unshaded_mode(mode) else null


func _init() -> void:
	_apply_mode_material()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apply_mode_material()
	if mode == FxMode.STATUS_AURA:
		_initialized = true
		var any_st: bool = _has_burn or _has_poison or _has_freeze
		visible = any_st
		set_process(any_st)
	else:
		_ensure_initialized()


func _exit_tree() -> void:
	if _host != null and is_instance_valid(_host):
		var mkey: StringName = _meta_key_for_pillar(mode)
		if mkey != &"" and _host.has_meta(mkey) and _host.get_meta(mkey) == self:
			_host.remove_meta(mkey)


func _ensure_initialized() -> void:
	if _initialized:
		return
	if mode in [
		FxMode.STATUS_AURA,
		FxMode.ROLL_AFTERIMAGE,
		FxMode.SPRINT_WISP,
		FxMode.PERFECT_DODGE,
		FxMode.COUNTER_READY_SPARK,
	]:
		_initialized = true
		return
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
		_aura_redraw_accum = 0.0
		queue_redraw()


func has_active_status_vfx() -> bool:
	return _has_burn or _has_poison or _has_freeze


func _init_particles() -> void:
	_initialized = true
	_init_count += 1
	var rng: RandomNumberGenerator = _get_rng()
	var low_q: bool = _is_low_visual_quality()
	_p_pos.clear()
	_p_vel.clear()
	_p_grav.clear()
	_p_life.clear()
	_p_max.clear()
	_p_size.clear()
	_p_col.clear()
	match mode:
		FxMode.ROLL_LAND_DUST:
			var cnt_rld: int = 3 if low_q else 6
			for i: int in cnt_rld:
				var side: float = -1.0 if (i % 2 == 0) else 1.0
				var vx: float = -_dir.x * rng.randf_range(12.0, 26.0) + side * rng.randf_range(6.0, 14.0)
				var vy: float = rng.randf_range(-16.0, -4.0)
				var lf: float = rng.randf_range(0.16, 0.25)
				_p_pos.append(Vector2(side * 4.0, -1.0))
				_p_vel.append(Vector2(vx, vy))
				_p_grav.append(35.0)
				_p_life.append(lf)
				_p_max.append(lf)
				_p_size.append(2.0 if i < 3 else 1.5)
				_p_col.append(DUST_COLORS[i % DUST_COLORS.size()])
		FxMode.SPRINT_BURST:
			var perp_sb: Vector2 = Vector2(-_dir.y, _dir.x)
			var cnt_sb: int = 3 if low_q else 6
			for i: int in cnt_sb:
				var side_sb: float = -1.0 if (i % 2 == 0) else 1.0
				var v_sb: Vector2 = -_dir * rng.randf_range(26.0, 52.0) + perp_sb * (side_sb * rng.randf_range(8.0, 18.0))
				var lf_sb: float = rng.randf_range(0.14, 0.22)
				_p_pos.append(Vector2(0.0, -2.0) - _dir * 3.0 + perp_sb * (side_sb * 3.0))
				_p_vel.append(Vector2(v_sb.x, v_sb.y - 6.0))
				_p_grav.append(20.0)
				_p_life.append(lf_sb)
				_p_max.append(lf_sb)
				_p_size.append(2.0 if i < 2 else 1.0)
				_p_col.append(ROLL_BLUE_HI if (i >= 4 or (low_q and i == cnt_sb - 1)) else DUST_COLORS[i % DUST_COLORS.size()])
		FxMode.SKID_DUST:
			var perp_sk: Vector2 = Vector2(-_dir.y, _dir.x)
			var cnt_sk: int = 3 if low_q else 7
			for i: int in cnt_sk:
				var side_sk: float = -1.0 if (i % 2 == 0) else 1.0
				var v_sk: Vector2 = _dir * rng.randf_range(22.0, 46.0) + perp_sk * (side_sk * rng.randf_range(6.0, 16.0))
				var lf_sk: float = rng.randf_range(0.16, 0.26)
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
			var cnt_ds: int = 3 if low_q else 6
			for i: int in cnt_ds:
				var side_ds: float = -1.0 if (i % 2 == 0) else 1.0
				var v_ds: Vector2 = -_dir * rng.randf_range(38.0, 72.0) + perp_ds * (side_ds * rng.randf_range(12.0, 26.0))
				var lf_ds: float = rng.randf_range(0.12, 0.19)
				_p_pos.append(Vector2(0.0, -10.0) + perp_ds * (side_ds * 4.0))
				_p_vel.append(v_ds)
				_p_grav.append(0.0)
				_p_life.append(lf_ds)
				_p_max.append(lf_ds)
				_p_size.append(1.0)
				_p_col.append(Color.WHITE if i < (1 if low_q else 2) else c_ds)
		FxMode.HURT_BURST:
			for i: int in 8:
				var base_a: float = atan2(_dir.y, _dir.x)
				var ang: float = base_a + rng.randf_range(-1.35, 1.35)
				var spd: float = rng.randf_range(34.0, 74.0)
				var lf: float = rng.randf_range(0.16, 0.28)
				_p_pos.append(Vector2(rng.randf_range(-2.0, 2.0), rng.randf_range(-2.0, 2.0)))
				_p_vel.append(Vector2(cos(ang) * spd, sin(ang) * spd - 8.0))
				_p_grav.append(120.0)
				_p_life.append(lf)
				_p_max.append(lf)
				_p_size.append(2.0 if i < 4 else 1.5)
				_p_col.append(HURT_COLORS[i % HURT_COLORS.size()])
		FxMode.FLASK_HEAL:
			for i: int in 10:
				var ang: float = TAU * float(i) / 10.0
				var lf: float = rng.randf_range(0.34, 0.54)
				_p_pos.append(Vector2(cos(ang) * rng.randf_range(4.0, 11.0), sin(ang) * 3.5 - rng.randf_range(0.0, 8.0)))
				_p_vel.append(Vector2(cos(ang) * 4.0, -rng.randf_range(28.0, 48.0)))
				_p_grav.append(-10.0)
				_p_life.append(lf)
				_p_max.append(lf)
				_p_size.append(2.0 if (i % 2 == 0) else 1.5)
				_p_col.append(HEAL_COLORS[i % HEAL_COLORS.size()])
		FxMode.LEVEL_UP:
			for i: int in 16:
				var ang: float = TAU * float(i) / 16.0
				var lf: float = rng.randf_range(0.48, 0.80)
				_p_pos.append(Vector2(cos(ang) * rng.randf_range(6.0, 16.0), sin(ang) * 5.0 - rng.randf_range(0.0, 10.0)))
				_p_vel.append(Vector2(cos(ang) * 6.0, -rng.randf_range(34.0, 64.0)))
				_p_grav.append(-14.0)
				_p_life.append(lf)
				_p_max.append(lf)
				_p_size.append(2.0 if (i % 3 == 0) else 1.5)
				_p_col.append(LEVEL_COLORS[i % LEVEL_COLORS.size()])
		FxMode.DEFEAT_SOUL:
			for i: int in 10:
				var ang: float = TAU * float(i) / 10.0
				var lf: float = rng.randf_range(0.75, 1.15)
				_p_pos.append(Vector2(cos(ang) * rng.randf_range(5.0, 13.0), sin(ang) * 4.5 - rng.randf_range(0.0, 6.0)))
				_p_vel.append(Vector2(cos(ang + 0.8) * 5.0, -rng.randf_range(18.0, 36.0)))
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
	if not is_finite(delta):
		return
	_clock = fmod(_clock + delta, TAU * 200.0)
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
	if not is_finite(delta):
		return
	if mode == FxMode.STATUS_AURA:
		_clock = fmod(_clock + delta, TAU * 200.0)
		_aura_redraw_accum += delta
		var aura_step: float = AURA_REDRAW_STEP_LOW if _is_low_visual_quality() else AURA_REDRAW_STEP_HIGH
		if _aura_redraw_accum >= aura_step:
			_aura_redraw_accum = 0.0
			queue_redraw()
		return
	var eff_delta: float = delta
	if (mode == FxMode.PERFECT_DODGE or mode == FxMode.COUNTER_READY_SPARK) and HitStop.is_active() and Engine.time_scale < 0.99:
		eff_delta = minf(delta / maxf(Engine.time_scale, 0.01), 0.05)
	_step_sim(eff_delta)
	if elapsed >= duration:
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
		FxMode.PERFECT_DODGE:
			_draw_perfect_dodge()
		FxMode.COUNTER_READY_SPARK:
			_draw_counter_ready_spark()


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
	for k: int in 3:
		var start_p: Vector2 = Vector2(0.0, ROLL_STREAK_YS[k]) + back * 4.0 + perp * (float(k - 1) * 1.5)
		var seg_len: float = ROLL_STREAK_LENS[k] * (1.0 - p * 0.55)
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


func _draw_perfect_dodge() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var ease_p: float = 1.0 - pow(1.0 - p, 2.0)
	var alpha: float = clampf(1.0 - p, 0.0, 1.0)
	var center: Vector2 = Vector2(0.0, -10.0)
	var ring_col: Color = Color(0.55, 0.92, 1.0, alpha * 0.96)
	var core_col: Color = Color(0.92, 0.98, 1.0, alpha)

	# Cincin shockwave biru-perak membesar cepat (0.24 dtk)
	var rx: float = lerpf(5.0, 23.0, ease_p)
	var ry: float = rx * 0.72
	ExplorationJuiceFx.draw_pixel_ellipse(self, center, rx, ry, ring_col, 28)
	if p < 0.55:
		var inner_a: float = (1.0 - p / 0.55) * 0.92
		var irx: float = lerpf(3.0, 15.0, ease_p)
		ExplorationJuiceFx.draw_pixel_ellipse(self, center, irx, irx * 0.72, Color(0.95, 0.99, 1.0, inner_a), 20)

	# 2 garis kilatan silang sejajar & tegak lurus arah hadap
	var d_fwd: Vector2 = _dir.normalized() if _dir.length_squared() > 0.01 else Vector2.RIGHT
	var d_perp: Vector2 = Vector2(-d_fwd.y, d_fwd.x)
	var span_main: float = lerpf(16.0, 6.0, p)
	var span_cross: float = lerpf(12.0, 4.0, p)
	ExplorationJuiceFx.draw_pixel_line(self, center - d_fwd * span_main, center + d_fwd * span_main, ring_col)
	ExplorationJuiceFx.draw_pixel_line(self, center - d_perp * span_cross, center + d_perp * span_cross, core_col)

	# 4 percikan bintang biru-putih menyebar keluar di empat sudut
	var star_dist: float = lerpf(6.0, 20.0, ease_p)
	var star_arm: int = 3 if p < 0.45 else 2
	for i: int in 4:
		var ang: float = PI * 0.25 + float(i) * (PI * 0.5)
		var spos: Vector2 = center + Vector2(cos(ang) * star_dist, sin(ang) * star_dist * 0.78)
		var scol: Color = core_col if (i % 2 == 0) else ring_col
		ExplorationJuiceFx.draw_pixel_star(self, spos.round(), star_arm, scol, Color(1.0, 1.0, 1.0, alpha))


func _draw_counter_ready_spark() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var ease_p: float = 1.0 - pow(1.0 - p, 2.0)
	var alpha: float = clampf(1.0 - p, 0.0, 1.0)
	var gold_col: Color = Color(1.0, 0.92, 0.45, alpha)
	var core_col: Color = Color(1.0, 0.99, 0.88, alpha)

	# Cincin kecil cepat mengembang (0.18 dtk)
	var r: float = lerpf(3.0, 12.0, ease_p)
	ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2.ZERO, r, r * 0.82, Color(1.0, 0.92, 0.45, alpha * 0.92), 20)

	# Kilatan silang emas tajam di pusat serangan balik
	var arm_len: float = lerpf(11.0, 4.0, p)
	var diag_len: float = lerpf(7.0, 2.0, p)
	ExplorationJuiceFx.draw_pixel_line(self, Vector2(-arm_len, 0.0), Vector2(arm_len, 0.0), gold_col)
	ExplorationJuiceFx.draw_pixel_line(self, Vector2(0.0, -arm_len), Vector2(0.0, arm_len), gold_col)
	ExplorationJuiceFx.draw_pixel_line(self, Vector2(-diag_len, -diag_len), Vector2(diag_len, diag_len), core_col)
	ExplorationJuiceFx.draw_pixel_line(self, Vector2(-diag_len, diag_len), Vector2(diag_len, -diag_len), core_col)
	ExplorationJuiceFx.draw_pixel_star(self, Vector2.ZERO, 3 if p < 0.50 else 2, gold_col, core_col)

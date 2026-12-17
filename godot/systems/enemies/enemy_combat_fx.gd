class_name EnemyCombatFx
extends Node2D
## Komponen VFX Piksel Murni untuk Kedalaman Tempur Musuh & Bos (Android-safe, 480x270):
## 1) AURA_STATE       — Child lazy di EnemyBase (Aura Bos Fase 2 + Jendela Hukuman "BALAS!"), 15 fps & auto-sleep
## 2) AGGRO_ALERT      — Lencana piksel '!' memantul saat musuh menyadari pemain
## 3) ENEMY_TELEGRAPH  — Panah lantai terjang 1-px (melee) & garis bidik putus-putus 1-px (ranged) + penanda chain '!!'
## 4) PHASE2_ENRAGE      — Gelombang kejut 1-px + pilar singkat & percikan palet khas per bos
## 5) LOOT_DROP          — Keping koin emas & ikon barang drop nyata melompat parabola menuju Arka
## 6) STAGGER_BREAK      — Cincin pecah emas + 4 bintang memencar + kilatan putih 1-frame (GOYAH!)
## 7) ELEMENTAL_REACTION — Cincin gelombang reaksi 2-tone + 6 partikel piksel memancar
## Zero CPUParticles2D, zero draw_circle/draw_arc anti-aliased, zero alokasi berat di _process/_draw.

enum FxMode {
	AURA_STATE,
	AGGRO_ALERT,
	ENEMY_TELEGRAPH,
	PHASE2_ENRAGE,
	LOOT_DROP,
	STAGGER_BREAK,
	ELEMENTAL_REACTION,
}

const OUTLINE: Color = Color(0.10, 0.07, 0.08, 0.96)
const GOLD_HI: Color = Color(1.0, 0.96, 0.64, 1.0)
const GOLD_MID: Color = Color(1.0, 0.80, 0.24, 1.0)
const AURA_REDRAW_STEP: float = 1.0 / 15.0
const AURA_REDRAW_STEP_LOW: float = 0.10
const REACTION_COALESCE_RADIUS_SQ: float = 196.0 # 14 px
const REACTION_COALESCE_USEC: int = 60_000 # 60 ms
const REACTION_COALESCE_ELAPSED: float = 0.06

static var _shared_rng: RandomNumberGenerator = null
static var _recent_reaction_ids: PackedInt64Array = PackedInt64Array()

var mode: FxMode = FxMode.AURA_STATE
var elapsed: float = 0.0
var duration: float = 0.50

var _host: Node2D = null
var _dir: Vector2 = Vector2.RIGHT
var _head_h: float = 24.0
var _boss_id: StringName = &""
var _is_ranged: bool = false
var _is_chain: bool = false
var _phase2_active: bool = false
var _punishable: bool = false
var _clock: float = 0.0
var _redraw_accum: float = 0.0
var _pal_primary: Color = Color(1.0, 0.36, 0.20, 1.0)
var _pal_secondary: Color = Color(1.0, 0.86, 0.34, 1.0)
var _reaction_id: StringName = &""
var _reaction_col: Color = Color.WHITE
var _spawn_usec: int = 0
var _initialized: bool = false
var _init_count: int = 0

# Data drop fisik melompat (koin + ikon item)
var _target_local: Vector2 = Vector2.ZERO
var _coin_count: int = 0
var _coin_delays: PackedFloat32Array = PackedFloat32Array()
var _coin_arcs: PackedFloat32Array = PackedFloat32Array()
var _coin_lat: PackedFloat32Array = PackedFloat32Array()
var _drop_icon: Texture2D = null

# Pool partikel piksel ringan (khusus PHASE2_ENRAGE)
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


static func boss_palette(bid: StringName) -> Array[Color]:
	match bid:
		&"samurai":
			return [Color(0.98, 0.24, 0.24, 1.0), Color(1.0, 0.94, 0.88, 1.0)]
		&"witch":
			return [Color(0.76, 0.34, 0.98, 1.0), Color(0.42, 0.96, 0.44, 1.0)]
		&"kryos":
			return [Color(0.46, 0.92, 1.0, 1.0), Color(0.94, 1.0, 1.0, 1.0)]
		&"golemk":
			return [Color(1.0, 0.78, 0.24, 1.0), Color(1.0, 0.44, 0.14, 1.0)]
		_:
			return [Color(1.0, 0.38, 0.20, 1.0), Color(1.0, 0.86, 0.34, 1.0)]


static func create_aura_node(boss_id: StringName, head_height: float) -> EnemyCombatFx:
	var fx: EnemyCombatFx = EnemyCombatFx.new()
	fx.name = "EnemyCombatAuraFx"
	fx.mode = FxMode.AURA_STATE
	fx._boss_id = boss_id
	fx._head_h = maxf(16.0, head_height)
	var pal: Array[Color] = boss_palette(boss_id)
	fx._pal_primary = pal[0]
	fx._pal_secondary = pal[1]
	fx.material = NightLightFx.unshaded_material()
	fx.z_index = 4
	fx.visible = false
	fx.set_process(false)
	return fx


static func spawn_aggro_alert(parent: Node, host: Node2D, head_height: float) -> EnemyCombatFx:
	if parent == null:
		return null
	var fx: EnemyCombatFx = EnemyCombatFx.new()
	fx.mode = FxMode.AGGRO_ALERT
	fx.duration = 0.44
	fx._host = host
	fx._head_h = maxf(16.0, head_height)
	fx.z_index = 22
	if host != null and is_instance_valid(host):
		fx.global_position = host.global_position
	parent.add_child(fx)
	return fx


static func spawn_enemy_telegraph(
	parent: Node,
	host: Node2D,
	dir: Vector2,
	dur: float,
	is_ranged: bool,
	is_chain_followup: bool = false,
	head_height: float = 24.0
) -> EnemyCombatFx:
	if parent == null:
		return null
	var fx: EnemyCombatFx = EnemyCombatFx.new()
	fx.mode = FxMode.ENEMY_TELEGRAPH
	fx.duration = maxf(0.14, dur)
	fx._host = host
	fx._dir = dir.normalized() if dir.length_squared() > 0.01 else Vector2.RIGHT
	fx._is_ranged = is_ranged
	fx._is_chain = is_chain_followup
	fx._head_h = maxf(16.0, head_height)
	fx.z_index = 6
	if host != null and is_instance_valid(host):
		fx.global_position = host.global_position
	parent.add_child(fx)
	return fx


static func spawn_phase2_enrage(parent: Node, world_pos: Vector2, boss_id: StringName) -> EnemyCombatFx:
	if parent == null:
		return null
	var fx: EnemyCombatFx = EnemyCombatFx.new()
	fx.mode = FxMode.PHASE2_ENRAGE
	fx.duration = 0.78
	fx._boss_id = boss_id
	var pal: Array[Color] = boss_palette(boss_id)
	fx._pal_primary = pal[0]
	fx._pal_secondary = pal[1]
	fx.z_index = 18
	fx.global_position = world_pos
	parent.add_child(fx)
	fx._ensure_initialized()
	return fx


static func spawn_enemy_loot_drop(
	parent: Node,
	origin: Vector2,
	target_pos: Vector2,
	gold_gain: int,
	drop_item_id: StringName = &""
) -> EnemyCombatFx:
	if parent == null:
		return null
	var fx: EnemyCombatFx = EnemyCombatFx.new()
	fx.mode = FxMode.LOOT_DROP
	fx.duration = 0.78
	fx.z_index = 19
	fx.global_position = origin
	var diff: Vector2 = target_pos - origin
	if diff.length_squared() < 16.0:
		diff = Vector2(22.0, 4.0)
	fx._target_local = diff
	fx._coin_count = clampi(1 + int(gold_gain / 8), 2, 4) if gold_gain > 0 else 0
	if not String(drop_item_id).is_empty():
		fx._drop_icon = ExplorationJuiceFx.resolve_item_icon(drop_item_id)
	parent.add_child(fx)
	fx._ensure_initialized()
	return fx


static func spawn_stagger_break_fx(parent: Node, pos: Vector2) -> void:
	if parent == null:
		return
	var fx: EnemyCombatFx = EnemyCombatFx.new()
	fx.mode = FxMode.STAGGER_BREAK
	fx.duration = 0.35
	fx.z_index = 21
	fx.global_position = pos
	parent.add_child(fx)


static func spawn_elemental_reaction_fx(parent: Node, pos: Vector2, reaction_id: StringName, col: Color) -> void:
	if parent == null:
		return
	var now_usec: int = Time.get_ticks_usec()
	var i_rec: int = _recent_reaction_ids.size() - 1
	while i_rec >= 0:
		var fid: int = _recent_reaction_ids[i_rec]
		if not is_instance_id_valid(fid):
			_recent_reaction_ids.remove_at(i_rec)
			i_rec -= 1
			continue
		var prev_obj: Object = instance_from_id(fid)
		var prev_fx: EnemyCombatFx = prev_obj as EnemyCombatFx
		if prev_fx == null or prev_fx.is_queued_for_deletion() or (now_usec - prev_fx._spawn_usec) > REACTION_COALESCE_USEC or prev_fx.elapsed > REACTION_COALESCE_ELAPSED:
			_recent_reaction_ids.remove_at(i_rec)
			i_rec -= 1
			continue
		if prev_fx.get_parent() == parent and prev_fx.global_position.distance_squared_to(pos) <= REACTION_COALESCE_RADIUS_SQ:
			prev_fx._reaction_id = reaction_id
			prev_fx._reaction_col = col
			prev_fx.elapsed = 0.0
			prev_fx.queue_redraw()
			return
		i_rec -= 1

	var fx: EnemyCombatFx = EnemyCombatFx.new()
	fx.mode = FxMode.ELEMENTAL_REACTION
	fx.duration = 0.38
	fx._reaction_id = reaction_id
	fx._reaction_col = col
	fx._spawn_usec = now_usec
	fx.z_index = 21
	fx.global_position = pos
	parent.add_child(fx)
	fx._ensure_initialized()
	_recent_reaction_ids.append(fx.get_instance_id())


func _init() -> void:
	material = NightLightFx.unshaded_material()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	material = NightLightFx.unshaded_material()
	if mode == FxMode.AURA_STATE:
		_initialized = true
		var act: bool = _phase2_active or _punishable
		visible = act
		set_process(act)
	else:
		_ensure_initialized()


func _ensure_initialized() -> void:
	if _initialized:
		return
	match mode:
		FxMode.PHASE2_ENRAGE:
			_init_enrage_particles()
		FxMode.ELEMENTAL_REACTION:
			_init_reaction_particles()
		FxMode.LOOT_DROP:
			if _coin_count > 0:
				_init_loot_arcs()
			else:
				_initialized = true
		_:
			_initialized = true


func _init_particles() -> void:
	_ensure_initialized()


func sync_combat_state(phase2_on: bool, punishable_on: bool, head_height: float = -1.0) -> void:
	if head_height > 0.0:
		_head_h = maxf(16.0, head_height)
	var act: bool = phase2_on or punishable_on
	if _phase2_active == phase2_on and _punishable == punishable_on and visible == act:
		return
	_phase2_active = phase2_on
	_punishable = punishable_on
	visible = act
	set_process(act)
	if act:
		_redraw_accum = AURA_REDRAW_STEP
		queue_redraw()


func cancel() -> void:
	if not is_queued_for_deletion():
		queue_free()


func _init_enrage_particles() -> void:
	_initialized = true
	_init_count += 1
	var rng: RandomNumberGenerator = _get_rng()
	var count: int = 7 if _is_low_visual_quality() else 14
	_p_pos.clear()
	_p_vel.clear()
	_p_grav.clear()
	_p_life.clear()
	_p_max.clear()
	_p_size.clear()
	_p_col.clear()
	for i: int in count:
		var ang: float = TAU * float(i) / float(count)
		var spd: float = rng.randf_range(34.0, 72.0)
		var lf: float = rng.randf_range(0.38, 0.72)
		_p_pos.append(Vector2(cos(ang) * 6.0, -8.0 + sin(ang) * 3.0))
		_p_vel.append(Vector2(cos(ang) * spd, sin(ang) * spd * 0.45 - rng.randf_range(18.0, 42.0)))
		_p_grav.append(38.0)
		_p_life.append(lf)
		_p_max.append(lf)
		_p_size.append(2.0 if (i % 2 == 0) else 1.5)
		_p_col.append(_pal_primary if (i % 2 == 0) else _pal_secondary)


func _init_loot_arcs() -> void:
	_initialized = true
	_init_count += 1
	_coin_delays.clear()
	_coin_arcs.clear()
	_coin_lat.clear()
	for i: int in _coin_count:
		_coin_delays.append(float(i) * 0.045)
		_coin_arcs.append(22.0 + float(i % 2) * 8.0)
		_coin_lat.append((float(i) - float(_coin_count - 1) * 0.5) * 7.0)


func _init_reaction_particles() -> void:
	_initialized = true
	_init_count += 1
	var rng: RandomNumberGenerator = _get_rng()
	var count: int = 3 if _is_low_visual_quality() else 6
	_p_pos.clear()
	_p_vel.clear()
	_p_grav.clear()
	_p_life.clear()
	_p_max.clear()
	_p_size.clear()
	_p_col.clear()
	var bright_col: Color = _reaction_col.lerp(Color.WHITE, 0.55)
	for i: int in count:
		var ang: float = TAU * float(i) / float(count) + rng.randf_range(-0.18, 0.18)
		var spd: float = rng.randf_range(44.0, 70.0)
		var lf: float = rng.randf_range(0.26, 0.38)
		_p_pos.append(Vector2(cos(ang) * 3.0, sin(ang) * 2.0))
		_p_vel.append(Vector2(cos(ang) * spd, sin(ang) * spd * 0.65 - rng.randf_range(6.0, 16.0)))
		_p_grav.append(26.0)
		_p_life.append(lf)
		_p_max.append(lf)
		_p_size.append(2.0 if (i % 2 == 0) else 1.5)
		_p_col.append(_reaction_col if (i % 2 == 0) else bright_col)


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
	if mode == FxMode.AURA_STATE:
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
	if mode == FxMode.AURA_STATE:
		_clock = fmod(_clock + delta, TAU * 200.0)
		_redraw_accum += delta
		var aura_step: float = AURA_REDRAW_STEP_LOW if _is_low_visual_quality() else AURA_REDRAW_STEP
		if _redraw_accum >= aura_step:
			_redraw_accum = 0.0
			queue_redraw()
		return
	if mode == FxMode.ENEMY_TELEGRAPH:
		if _host == null or not is_instance_valid(_host):
			queue_free()
			return
		var h_hp: Variant = _host.get("hp")
		if h_hp != null and int(h_hp) <= 0:
			queue_free()
			return
	var eff_delta: float = delta
	if (mode == FxMode.STAGGER_BREAK or mode == FxMode.ELEMENTAL_REACTION) and HitStop.is_active() and Engine.time_scale < 0.99:
		eff_delta = minf(delta / maxf(Engine.time_scale, 0.01), 0.05)
	_step_sim(eff_delta)
	if elapsed >= duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	match mode:
		FxMode.AURA_STATE:
			_draw_aura_state()
		FxMode.AGGRO_ALERT:
			_draw_aggro_alert()
		FxMode.ENEMY_TELEGRAPH:
			_draw_enemy_telegraph()
		FxMode.PHASE2_ENRAGE:
			_draw_phase2_enrage()
			_draw_particles()
		FxMode.LOOT_DROP:
			_draw_loot_drop()
		FxMode.STAGGER_BREAK:
			_draw_stagger_break()
		FxMode.ELEMENTAL_REACTION:
			_draw_elemental_reaction()
			_draw_particles()


func _draw_particles() -> void:
	for i: int in _p_life.size():
		var ratio: float = clampf(_p_life[i] / maxf(_p_max[i], 0.01), 0.0, 1.0)
		var c: Color = _p_col[i]
		c.a *= minf(1.0, ratio * 1.8)
		var px: float = roundf(_p_pos[i].x)
		var py: float = roundf(_p_pos[i].y)
		var sz: float = _p_size[i]
		draw_rect(Rect2(px - 0.5, py - 0.5, sz + 1.0, sz + 1.0), Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, c.a * 0.6))
		draw_rect(Rect2(px, py, sz, sz), c)


func _draw_aura_state() -> void:
	if _phase2_active:
		var pulse: float = 0.5 + 0.5 * sin(_clock * 4.5)
		ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2(0.0, 1.0), 14.0 + pulse * 1.5, 5.5 + pulse * 0.6, Color(_pal_primary.r, _pal_primary.g, _pal_primary.b, 0.65 + pulse * 0.25), 24)
		for i: int in 5:
			var side: float = -1.0 if (i % 2 == 0) else 1.0
			var ph: float = fmod(_clock * 1.25 + float(i) * 0.21, 1.0)
			var mx: float = roundf(side * (12.0 + float(i / 2) * 3.5) + sin(_clock * 5.0 + float(i)) * 1.5)
			var my: float = roundf(-4.0 - ph * (_head_h * 0.85))
			var ma: float = sin(ph * PI) * 0.92
			var mc: Color = _pal_primary if (i % 2 == 0) else _pal_secondary
			draw_rect(Rect2(mx, my, 2.0 if (i % 2 == 0) else 1.5, 2.0 if (i % 2 == 0) else 1.5), Color(mc.r, mc.g, mc.b, ma))

	if _punishable:
		# Cincin terbuka emas putus-putus 1-px di kaki (isyarat "BALAS!" — jendela hukuman terbuka!)
		var p_pulse: float = 0.5 + 0.5 * sin(_clock * 12.0)
		var rx: float = 16.0 + p_pulse * 1.5
		var ry: float = 6.8 + p_pulse * 0.6
		var ring_c: Color = Color(1.0, lerpf(0.84, 0.98, p_pulse), lerpf(0.28, 0.66, p_pulse), 0.95)
		for seg: int in 24:
			if (seg % 3) == 2:
				continue
			var ang: float = (float(seg) / 24.0) * TAU + _clock * 1.4
			var px: float = roundf(cos(ang) * rx)
			var py: float = roundf(1.0 + sin(ang) * ry)
			draw_rect(Rect2(px, py, 1.0, 1.0), ring_c)
		# 2 kepulan uap terengah biru-putih di samping kepala musuh (jelas tanpa menutupi wajah/HP bar)
		for k: int in 2:
			var side_k: float = -1.0 if k == 0 else 1.0
			var ph_p: float = fmod(_clock * 2.2 + float(k) * 0.5, 1.0)
			var ux: float = roundf(side_k * (10.0 + ph_p * 7.0))
			var uy: float = roundf(-_head_h * 0.72 - ph_p * 5.0)
			var ua: float = (1.0 - ph_p) * 0.92
			draw_rect(Rect2(ux - 1.0, uy - 1.0, 3.0, 2.0), Color(0.84, 0.96, 1.0, ua))
			draw_rect(Rect2(ux, uy - 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, ua))
		# Bintang peluang emas berkedip di sisi kanan atas
		ExplorationJuiceFx.draw_pixel_star(self, Vector2(12.0, roundf(-_head_h - 4.0)), 2 if p_pulse > 0.5 else 1, ring_c)


func _draw_aggro_alert() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var pop_t: float = clampf(elapsed / 0.14, 0.0, 1.0)
	var bounce: float = 1.0 + 1.8 * pow(pop_t - 1.0, 3.0) + 0.8 * pow(pop_t - 1.0, 2.0)
	var alpha: float = 1.0 if p < 0.70 else clampf(1.0 - (p - 0.70) / 0.30, 0.0, 1.0)
	var ay: float = roundf(-_head_h - 14.0 - 6.0 * bounce)
	# Lencana '!' merah-oranye berbingkai gelap
	draw_rect(Rect2(-3.0, ay - 6.0, 6.0, 11.0), Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, alpha))
	draw_rect(Rect2(-2.0, ay - 5.0, 4.0, 6.0), Color(1.0, 0.28, 0.16, alpha))
	draw_rect(Rect2(-1.0, ay - 5.0, 2.0, 2.0), Color(1.0, 0.94, 0.56, alpha))
	draw_rect(Rect2(-2.0, ay + 2.0, 4.0, 2.0), Color(1.0, 0.84, 0.28, alpha))
	if p < 0.45:
		ExplorationJuiceFx.draw_pixel_star(self, Vector2(5.0, ay - 4.0), 1, Color(1.0, 0.94, 0.52, alpha))


func _draw_enemy_telegraph() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var urgent: bool = p >= 0.72
	var blink_hi: bool = urgent and (int(elapsed * 28.0) % 2 == 0)
	var col_main: Color = Color(1.0, 0.96, 0.62, 0.96) if blink_hi else Color(1.0, 0.34, 0.18, 0.92)
	var col_rail: Color = Color(1.0, 0.68, 0.26, 0.55) if urgent else Color(0.96, 0.28, 0.16, 0.45)
	var perp: Vector2 = Vector2(-_dir.y, _dir.x)

	if _is_ranged:
		# Garis bidik putus-putus 1-px (56 px) + silang sasaran di ujung
		var aim_len: float = 56.0
		var origin: Vector2 = Vector2(0.0, -10.0) + _dir * 10.0
		var steps: int = 12
		for s: int in steps:
			if (s % 2) == 1:
				continue
			var u0: float = float(s) / float(steps)
			var u1: float = minf(1.0, float(s + 1) / float(steps))
			ExplorationJuiceFx.draw_pixel_line(self, origin + _dir * (aim_len * u0), origin + _dir * (aim_len * u1), col_main)
		var tip_r: Vector2 = origin + _dir * aim_len
		ExplorationJuiceFx.draw_pixel_star(self, tip_r, 3 if urgent else 2, col_main)
	else:
		# Panah terjang lantai 1-px (32 px) + dua rel koridor tipis + mata panah tajam
		var lunge_len: float = 34.0
		var start_p: Vector2 = Vector2(0.0, -2.0) + _dir * 6.0
		var tip_p: Vector2 = start_p + _dir * (lunge_len * clampf(0.45 + p * 0.55, 0.0, 1.0))
		ExplorationJuiceFx.draw_pixel_line(self, start_p + perp * 4.0, tip_p + perp * 4.0, col_rail)
		ExplorationJuiceFx.draw_pixel_line(self, start_p - perp * 4.0, tip_p - perp * 4.0, col_rail)
		ExplorationJuiceFx.draw_pixel_line(self, start_p, tip_p, col_main)
		# Mata panah di ujung terjang
		var back_v: Vector2 = -_dir * 5.0
		ExplorationJuiceFx.draw_pixel_line(self, tip_p, tip_p + back_v + perp * 4.0, col_main)
		ExplorationJuiceFx.draw_pixel_line(self, tip_p, tip_p + back_v - perp * 4.0, col_main)

	# Kilat bahaya di atas kepala (tanda '!!' emas khusus rantai lanjutan Fase 2)
	var top_y: float = roundf(-_head_h - 16.0)
	if _is_chain:
		for cx: float in [-2.5, 2.5]:
			draw_rect(Rect2(cx - 1.0, top_y - 4.0, 2.0, 5.0), OUTLINE)
			draw_rect(Rect2(cx - 0.5, top_y - 3.0, 1.0, 3.0), Color(1.0, 0.92, 0.34, 1.0))
			draw_rect(Rect2(cx - 0.5, top_y + 1.0, 1.0, 1.0), Color(1.0, 0.36, 0.18, 1.0))
	else:
		ExplorationJuiceFx.draw_pixel_star(self, Vector2(0.0, top_y), 3 if urgent else 2, col_main)


func _draw_phase2_enrage() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var ba: float = sin(p * PI)
	# Pilar kemarahan pendek berpalet khas bos (transparan lembut agar wajah/senjata bos tetap tegas)
	var bh: float = roundf(lerpf(22.0, 56.0, minf(1.0, p * 2.5)))
	var w_out: float = roundf(lerpf(24.0, 10.0, p))
	var w_core: float = maxf(2.0, roundf(w_out * 0.28))
	draw_rect(Rect2(-w_out * 0.5, -bh, w_out, bh + 2.0), Color(_pal_primary.r, _pal_primary.g, _pal_primary.b, ba * 0.22))
	draw_rect(Rect2(-w_core * 0.5, -bh + 6.0, w_core, bh - 4.0), Color(_pal_secondary.r, _pal_secondary.g, _pal_secondary.b, ba * 0.36))
	# 2 gelombang kejut elips 1-px mengembang lebar
	for r_i: int in 2:
		var rp: float = clampf((elapsed - float(r_i) * 0.12) / 0.62, 0.0, 1.0)
		if rp <= 0.0 or rp >= 1.0:
			continue
		var rx: float = lerpf(8.0, 42.0, rp)
		var ry: float = rx * 0.44
		var ra: float = (1.0 - rp) * 0.95
		var rc: Color = _pal_primary if r_i == 0 else _pal_secondary
		ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2(0.0, 1.0), rx, ry, Color(rc.r, rc.g, rc.b, ra), 32)


func _draw_loot_drop() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var fade_a: float = 1.0 if p < 0.78 else clampf(1.0 - (p - 0.78) / 0.22, 0.0, 1.0)
	var perp: Vector2 = Vector2(-_target_local.y, _target_local.x).normalized()

	# 1. Keping koin emas piksel melompat parabola lalu meluncur ke Arka
	for i: int in _coin_count:
		var dly: float = _coin_delays[i]
		if elapsed < dly:
			continue
		var cp: float = clampf((elapsed - dly) / maxf(0.01, duration - dly), 0.0, 1.0)
		var ease_c: float = 1.0 - pow(1.0 - cp, 2.0)
		var base_p: Vector2 = Vector2.ZERO.lerp(_target_local + Vector2(0.0, -8.0), ease_c)
		var lat_off: Vector2 = perp * (_coin_lat[i] * sin(cp * PI))
		var arc_y: float = -sin(cp * PI) * _coin_arcs[i]
		var cx: float = roundf(base_p.x + lat_off.x)
		var cy: float = roundf(base_p.y + lat_off.y + arc_y)
		# Koin emas 4x4 piksel berbingkai gelap + kilau berputar
		var spin_narrow: bool = (int((elapsed + float(i) * 0.1) * 18.0) % 3) == 0
		var cw: float = 2.0 if spin_narrow else 4.0
		draw_rect(Rect2(cx - cw * 0.5 - 1.0, cy - 3.0, cw + 2.0, 6.0), Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, fade_a))
		draw_rect(Rect2(cx - cw * 0.5, cy - 2.0, cw, 4.0), Color(GOLD_MID.r, GOLD_MID.g, GOLD_MID.b, fade_a))
		draw_rect(Rect2(cx - cw * 0.5, cy - 2.0, maxf(1.0, cw - 1.0), 1.0), Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, fade_a))

	# 2. Ikon barang drop nyata melompat lebih tinggi dengan kilau bintang
	if _drop_icon != null:
		var dp: float = clampf(elapsed / 0.72, 0.0, 1.0)
		var ease_d: float = 1.0 - pow(1.0 - dp, 2.0)
		var dbase: Vector2 = Vector2(0.0, -4.0).lerp(_target_local + Vector2(0.0, -12.0), ease_d)
		var darc: float = -sin(dp * PI) * 32.0
		var dx: float = roundf(dbase.x)
		var dy: float = roundf(dbase.y + darc)
		var iw: float = minf(14.0, float(_drop_icon.get_width()))
		var ih: float = minf(14.0, float(_drop_icon.get_height()))
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(dx, dy), 8.0, 8.0, Color(GOLD_MID.r, GOLD_MID.g, GOLD_MID.b, fade_a * 0.30))
		draw_texture_rect(_drop_icon, Rect2(roundf(dx - iw * 0.5), roundf(dy - ih * 0.5), iw, ih), false, Color(1.0, 1.0, 1.0, fade_a))
		ExplorationJuiceFx.draw_pixel_star(self, Vector2(dx + 6.0, dy - 6.0), 2, Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, fade_a))


func _draw_stagger_break() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var ease_out: float = 1.0 - pow(1.0 - p, 2.0)
	var alpha: float = clampf(1.0 - p * 0.95, 0.0, 1.0)
	var gold_ring: Color = Color(1.0, 0.86, 0.28, alpha)
	# Kilatan putih tajam 1-frame pada awal pecah keseimbangan
	if elapsed < 0.045:
		draw_rect(Rect2(-6.0, -2.0, 12.0, 4.0), Color(1.0, 1.0, 1.0, 0.96))
		draw_rect(Rect2(-2.0, -6.0, 4.0, 12.0), Color(1.0, 1.0, 1.0, 0.96))
		draw_rect(Rect2(-4.0, -4.0, 8.0, 8.0), Color(1.0, 0.96, 0.72, 0.90))
	# Cincin pecah emas membesar cepat
	var rx: float = lerpf(4.0, 26.0, ease_out)
	var ry: float = rx * 0.62
	ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2.ZERO, rx, ry, gold_ring, 28)
	if p < 0.58:
		var inner_a: float = clampf(1.0 - p / 0.58, 0.0, 1.0)
		ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2.ZERO, maxf(2.0, rx - 2.0), maxf(1.5, ry - 1.5), Color(GOLD_HI.r, GOLD_HI.g, GOLD_HI.b, inner_a * 0.90), 24)
	# 4 bintang emas kecil memencar diagonal
	var star_dist: float = lerpf(4.0, 22.0, ease_out)
	var star_rad: int = 2 if p < 0.55 else 1
	var star_a: float = clampf((1.0 - p) * 1.25, 0.0, 1.0)
	var star_c: Color = Color(1.0, 0.86, 0.28, star_a)
	var star_core: Color = Color(1.0, 1.0, 1.0, star_a)
	for i: int in 4:
		var ang: float = PI * 0.25 + float(i) * (PI * 0.5)
		var sx: float = roundf(cos(ang) * star_dist)
		var sy: float = roundf(sin(ang) * star_dist * 0.72 - p * 4.0)
		ExplorationJuiceFx.draw_pixel_star(self, Vector2(sx, sy), star_rad, star_c, star_core)


func _draw_elemental_reaction() -> void:
	var p: float = clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	var ease_out: float = 1.0 - pow(1.0 - p, 2.0)
	var ra: float = clampf((1.0 - p) * 1.15, 0.0, 1.0)
	# Cincin gelombang reaksi 2-tone (warna reaksi + tepi putih tajam)
	var rx: float = lerpf(5.0, 28.0, ease_out)
	var ry: float = rx * 0.58
	ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2.ZERO, rx, ry, Color(_reaction_col.r, _reaction_col.g, _reaction_col.b, ra * 0.95), 28)
	ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2.ZERO, rx + 1.5, ry + 1.0, Color(1.0, 1.0, 1.0, ra * 0.85), 28)
	if p < 0.30:
		var fa: float = clampf(1.0 - p / 0.30, 0.0, 1.0)
		var core_r: int = 3 if _reaction_id == &"lumina_purify" else 2
		ExplorationJuiceFx.draw_pixel_star(self, Vector2.ZERO, core_r, Color(_reaction_col.r, _reaction_col.g, _reaction_col.b, fa), Color(1.0, 1.0, 1.0, fa))

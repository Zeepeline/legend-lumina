class_name NpcWorkActionFx
extends Node2D
## Visual alat kerja, properti kerja stasioner, partikel pixel-art, & SFX proksimitas lembut untuk 13 profesi NPC:
## 1)  "hoe"           (farm)        : Cangkul petani + bongkahan tanah & daun
## 2)  "watering_can"  (water)       : Gembor miring + pancuran air biru & riak
## 3)  "axe"           (chop_wood)   : Kapak penebang + serpihan kayu & kilat hantaman
## 4)  "forge_hammer"  (forge)       : Palu tempa + landasan besi membara (hanya saat diam) + percikan bara
## 5)  "mallet"        (repair)      : Palu tukang kayu + serpihan & debu perbaikan
## 6)  "broom"         (sweep)       : Sapu ijuk menyapu ritmis + debu halaman & daun kering
## 7)  "fishing_rod"   (fish)        : Joran bambu melengkung + senar + pelampung merah-putih + riak air & tarikan ikan
## 8)  "mortar_pestle" (pound_herbs) : Lesung batu & alu herbal + uap/serbuk hijau-mint
## 9)  "ladle"         (cook)        : Sendok kayu mengaduk + uap masakan hangat naik
## 10) "crate"         (carry/lift)  : Peti kayu berpalang dipeluk saat jalan maupun berdiri
## 11) "book"          (read)        : Kitab terbuka dengan animasi membalik halaman
## 12) "quill_scroll"  (write)       : Gulungan perkamen + pena bulu putih menulis ritmis
## 13) "brush"         (brush_horse) : Sikat kuda menggosok maju-mundur + debu bulu halus
## Zero overhead saat tidak aktif (`visible = false`, `set_process(false)`).

const ALL_TOOL_KINDS: Array[StringName] = [
	&"hoe", &"watering_can", &"axe", &"forge_hammer", &"mallet", &"broom",
	&"fishing_rod", &"mortar_pestle", &"ladle", &"crate", &"book", &"quill_scroll", &"brush",
]

const OUTLINE: Color = Color(0.11, 0.08, 0.07, 0.98)
const WOOD_HI: Color = Color(0.76, 0.54, 0.30, 1.0)
const WOOD_MID: Color = Color(0.56, 0.36, 0.18, 1.0)
const WOOD_DARK: Color = Color(0.36, 0.21, 0.10, 1.0)
const STEEL_EDGE: Color = Color(0.95, 0.97, 1.0, 1.0)
const STEEL_HI: Color = Color(0.74, 0.80, 0.88, 1.0)
const STEEL_MID: Color = Color(0.50, 0.57, 0.66, 1.0)
const STEEL_DARK: Color = Color(0.28, 0.32, 0.40, 1.0)
const IRON_DARK: Color = Color(0.20, 0.22, 0.27, 1.0)
const CAN_HI: Color = Color(0.78, 0.84, 0.88, 1.0)
const CAN_MID: Color = Color(0.56, 0.64, 0.70, 1.0)
const CAN_DARK: Color = Color(0.36, 0.42, 0.48, 1.0)
const CAN_BRASS: Color = Color(0.88, 0.72, 0.38, 1.0)
const SMEAR_CORE: Color = Color(1.0, 0.98, 0.88, 0.82)
const SMEAR_EDGE: Color = Color(0.92, 0.88, 0.74, 0.42)
const SMEAR_FORGE: Color = Color(1.0, 0.86, 0.46, 0.65)
const WATER_HI: Color = Color(0.90, 0.98, 1.0, 0.96)
const WATER_MID: Color = Color(0.42, 0.82, 0.98, 0.92)
const WATER_SPLASH: Color = Color(0.76, 0.94, 1.0, 0.85)
const IMPACT_FLASH: Color = Color(1.0, 0.96, 0.78, 0.92)
const STRAW_HI: Color = Color(0.92, 0.78, 0.40, 1.0)
const STRAW_MID: Color = Color(0.74, 0.58, 0.24, 1.0)
const STRAW_DARK: Color = Color(0.52, 0.38, 0.14, 1.0)
const STONE_HI: Color = Color(0.74, 0.72, 0.68, 1.0)
const STONE_MID: Color = Color(0.54, 0.52, 0.50, 1.0)
const STONE_DARK: Color = Color(0.34, 0.33, 0.34, 1.0)
const HERB_HI: Color = Color(0.62, 0.96, 0.58, 1.0)
const HERB_MID: Color = Color(0.28, 0.74, 0.36, 1.0)
const PAPER_HI: Color = Color(0.97, 0.94, 0.84, 1.0)
const PAPER_MID: Color = Color(0.86, 0.80, 0.66, 1.0)
const INK_COL: Color = Color(0.26, 0.22, 0.20, 0.90)
const BOOK_COVER: Color = Color(0.58, 0.22, 0.18, 1.0)
const BOOK_COVER_DARK: Color = Color(0.36, 0.12, 0.10, 1.0)
const FLOAT_RED: Color = Color(0.92, 0.24, 0.20, 1.0)
const LINE_COL: Color = Color(0.88, 0.94, 0.98, 0.82)

const SOIL_COLORS: Array[Color] = [
	Color(0.36, 0.23, 0.13, 1.0),
	Color(0.50, 0.33, 0.18, 1.0),
	Color(0.64, 0.44, 0.24, 1.0),
	Color(0.44, 0.70, 0.30, 1.0),
]
const CHIP_COLORS: Array[Color] = [
	Color(0.96, 0.84, 0.58, 1.0),
	Color(0.84, 0.61, 0.36, 1.0),
	Color(0.64, 0.40, 0.21, 1.0),
	Color(0.46, 0.26, 0.13, 1.0),
]
const FORGE_COLORS: Array[Color] = [
	Color(1.0, 1.0, 0.92, 1.0),
	Color(1.0, 0.92, 0.42, 1.0),
	Color(1.0, 0.54, 0.14, 1.0),
	Color(0.86, 0.22, 0.12, 1.0),
]
const DUST_COLORS: Array[Color] = [
	Color(0.90, 0.85, 0.72, 0.86),
	Color(0.76, 0.68, 0.54, 0.82),
	Color(0.64, 0.52, 0.34, 0.78),
]
const HERB_MIST_COLORS: Array[Color] = [
	Color(0.76, 1.0, 0.74, 0.90),
	Color(0.44, 0.90, 0.52, 0.85),
	Color(0.92, 1.0, 0.90, 0.85),
]
const STEAM_COLORS: Array[Color] = [
	Color(1.0, 0.98, 0.92, 0.94),
	Color(0.95, 0.93, 0.87, 0.82),
	Color(0.88, 0.86, 0.82, 0.68),
]

const PROXIMITY_SFX_DIST_SQ: float = 150.0 * 150.0
const PROXIMITY_SFX_COOLDOWN: float = 0.78

var tool_kind: StringName = &""
var _facing: String = "down"
var _is_working: bool = false
var _is_moving: bool = false
var _rig_frame: int = -1
var _rig_is_chop: bool = false
var _body_scale: float = 0.86
var _clock: float = 0.0
var _action_phase: float = 0.0
var _emit_cd: float = 0.0
var _nibble_cd: float = 3.2
var _nibble_t: float = 0.0
var _sfx_cd: float = 0.0
var _impact_fired_for_swing: bool = false
var _impact_flash_t: float = 0.0
var _impact_pos: Vector2 = Vector2.ZERO
var _ring_t: float = 0.0
var _ring_pos: Vector2 = Vector2.ZERO
var _ring_color: Color = Color(0.55, 0.38, 0.20, 0.75)
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var allow_headless_particles: bool = false

# Pool partikel ringan (tanpa alokasi node baru per ayunan)
var _p_pos: PackedVector2Array = PackedVector2Array()
var _p_vel: PackedVector2Array = PackedVector2Array()
var _p_grav: PackedFloat32Array = PackedFloat32Array()
var _p_life: PackedFloat32Array = PackedFloat32Array()
var _p_max: PackedFloat32Array = PackedFloat32Array()
var _p_size: PackedFloat32Array = PackedFloat32Array()
var _p_col: PackedColorArray = PackedColorArray()


func _ready() -> void:
	name = "NpcWorkActionFx"
	z_index = 0
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rng.randomize()
	_nibble_cd = _rng.randf_range(2.2, 4.8)
	visible = false
	set_process(false)


func set_work_state(
	kind: StringName,
	facing_dir: String,
	is_working: bool,
	is_moving: bool,
	rig_frame: int = -1,
	rig_is_chop: bool = false,
	body_height: float = 39.0
) -> void:
	var prev_kind: StringName = tool_kind
	tool_kind = kind
	_facing = facing_dir
	_is_moving = is_moving
	_rig_frame = rig_frame
	_rig_is_chop = rig_is_chop
	_body_scale = clampf(body_height / 45.0, 0.76, 1.04)

	if tool_kind == &"":
		_is_working = false
		_impact_fired_for_swing = false
		if _p_life.is_empty() and _impact_flash_t <= 0.0 and _ring_t <= 0.0:
			visible = false
			set_process(false)
		else:
			set_process(true)
		return

	if prev_kind != tool_kind:
		_impact_fired_for_swing = false
		_action_phase = 0.0
		_emit_cd = 0.0

	if not is_working:
		_impact_fired_for_swing = false
	_is_working = is_working

	# Jaga z_index = 0 agar alat SELALU ikut Y-sorting NPC (tidak pernah tenggelam di balik bangunan/pagar/tanaman).
	# Untuk menyelipkan alat di balik badan NPC (menghadap "up" atau ancang-ancang menyamping f2..f5),
	# cukup geser urutan child di dalam NpcActor relatif terhadap rig.
	z_index = 0
	var is_swing_tool: bool = _is_swing_tool_kind(tool_kind)
	var behind_body: bool = false
	if _facing == "up":
		if is_swing_tool:
			behind_body = not (_is_working and _rig_is_chop and _rig_frame >= 3 and _rig_frame <= 6)
		else:
			behind_body = true
	elif (_facing == "left" or _facing == "right") and is_swing_tool and _is_working and _rig_is_chop and _rig_frame >= 2 and _rig_frame <= 5:
		behind_body = true
	var p: Node = get_parent()
	if p != null:
		if behind_body and get_index() != 0:
			p.move_child(self, 0)
		elif not behind_body and get_index() != p.get_child_count() - 1:
			p.move_child(self, p.get_child_count() - 1)

	# Pemicu hantaman tepat di frame dampak animasi chop (frame 8) untuk cangkul, kapak, palu tempa, & palu tukang
	if _is_working and is_swing_tool and _rig_is_chop:
		if _rig_frame <= 3:
			_impact_fired_for_swing = false
		elif _rig_frame >= 8 and _rig_frame <= 10 and not _impact_fired_for_swing:
			_impact_fired_for_swing = true
			_fire_strike_impact()

	visible = true
	set_process(true)


func _is_swing_tool_kind(k: StringName) -> bool:
	return k == &"hoe" or k == &"axe" or k == &"forge_hammer" or k == &"mallet"


func trigger_manual_impact() -> void:
	if _is_swing_tool_kind(tool_kind):
		_fire_strike_impact()


func _process(delta: float) -> void:
	_clock += delta
	if _sfx_cd > 0.0:
		_sfx_cd = maxf(0.0, _sfx_cd - delta)

	if _is_working:
		_action_phase += delta * 3.8
		_tick_continuous_work_fx(delta)
	else:
		_action_phase = 0.0
		_nibble_t = maxf(0.0, _nibble_t - delta)

	if _impact_flash_t > 0.0:
		_impact_flash_t = maxf(0.0, _impact_flash_t - delta)
	if _ring_t > 0.0:
		_ring_t = maxf(0.0, _ring_t - delta)

	# Perbarui partikel lokal ringan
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

	if tool_kind == &"" and _p_life.is_empty() and _impact_flash_t <= 0.0 and _ring_t <= 0.0:
		visible = false
		set_process(false)
		return
	queue_redraw()


func _tick_continuous_work_fx(delta: float) -> void:
	if _is_moving:
		return
	if tool_kind == &"fishing_rod":
		if _nibble_t > 0.0:
			_nibble_t = maxf(0.0, _nibble_t - delta)
		else:
			_nibble_cd -= delta
			if _nibble_cd <= 0.0:
				_nibble_t = 0.45
				_nibble_cd = _rng.randf_range(2.8, 5.4)
				var bob_pt: Vector2 = _compute_bobber_point()
				_spawn_burst(bob_pt, [WATER_HI, WATER_MID], 4, 18.0, 36.0, 0.28, 0.42, 110.0)
				_try_play_proximity_sfx_id(&"step_water", -20.0)
		return

	_emit_cd -= delta
	if _emit_cd > 0.0:
		return
	match tool_kind:
		&"broom":
			_emit_cd = 0.34
			var sweep_pt: Vector2 = _forward_offset(12.0, -1.0)
			_spawn_burst(sweep_pt, DUST_COLORS, 3, 14.0, 30.0, 0.32, 0.50, 20.0)
		&"mortar_pestle":
			_emit_cd = 0.38
			var mort_pt: Vector2 = _forward_offset(11.0, -9.0 * _body_scale)
			_spawn_burst(mort_pt, HERB_MIST_COLORS, 3, 10.0, 22.0, 0.45, 0.68, -22.0)
		&"ladle":
			_emit_cd = 0.28
			var pot_pt: Vector2 = _forward_offset(9.0 * _body_scale, -13.0 * _body_scale)
			_spawn_burst(pot_pt, STEAM_COLORS, 3, 9.0, 18.0, 0.55, 0.85, -28.0)
		&"brush":
			_emit_cd = 0.40
			var br_pt: Vector2 = _forward_offset(12.0, -13.0 * _body_scale)
			_spawn_burst(br_pt, DUST_COLORS, 2, 12.0, 24.0, 0.28, 0.42, 16.0)
		&"book":
			_emit_cd = 1.45
			var bk_pt: Vector2 = _forward_offset(7.0, -16.0 * _body_scale)
			_spawn_burst(bk_pt, [Color(1.0, 0.96, 0.78, 0.9), Color(0.76, 0.92, 1.0, 0.85)], 1, 6.0, 12.0, 0.45, 0.65, -18.0)


func _forward_offset(dist: float, y_pos: float) -> Vector2:
	match _facing:
		"right":
			return Vector2(dist, y_pos)
		"left":
			return Vector2(-dist, y_pos)
		"up":
			return Vector2(0.0, y_pos - dist * 0.65)
		_:
			return Vector2(0.0, y_pos + dist * 0.45)


func _compute_impact_point() -> Vector2:
	var s: float = _body_scale
	match tool_kind:
		&"axe":
			match _facing:
				"right":
					return Vector2(22.0 * s, -9.0 * s)
				"left":
					return Vector2(-22.0 * s, -9.0 * s)
				"up":
					return Vector2(0.0, -22.0 * s)
				_:
					return Vector2(0.0, 2.0)
		&"forge_hammer":
			match _facing:
				"right":
					return Vector2(20.0 * s, -9.0 * s)
				"left":
					return Vector2(-20.0 * s, -9.0 * s)
				"up":
					return Vector2(0.0, -24.0 * s)
				_:
					return Vector2(0.0, 2.0)
		&"mallet":
			match _facing:
				"right":
					return Vector2(17.0 * s, -7.0 * s)
				"left":
					return Vector2(-17.0 * s, -7.0 * s)
				"up":
					return Vector2(0.0, -19.0 * s)
				_:
					return Vector2(0.0, 2.0)
		_:
			match _facing:
				"right":
					return Vector2(20.0 * s, -2.0)
				"left":
					return Vector2(-20.0 * s, -2.0)
				"up":
					return Vector2(0.0, -18.0 * s)
				_:
					return Vector2(0.0, 5.0)


func _compute_bobber_point() -> Vector2:
	match _facing:
		"right":
			return Vector2(31.0, 1.0)
		"left":
			return Vector2(-31.0, 1.0)
		"up":
			return Vector2(10.0, -48.0)
		_:
			return Vector2(8.0, 24.0)


func _player_in_audio_range() -> bool:
	if AudioServer.get_driver_name() == "Dummy" or AudioService.ref == null:
		return false
	if _sfx_cd > 0.0:
		return false
	var tree: SceneTree = get_tree()
	if tree == null:
		return false
	var pl: Node2D = tree.get_first_node_in_group(&"player") as Node2D
	if pl == null or not is_instance_valid(pl):
		return false
	return global_position.distance_squared_to(pl.global_position) <= PROXIMITY_SFX_DIST_SQ


func _try_play_proximity_sfx_stream(stream: AudioStream, vol_db: float) -> void:
	if stream == null or not _player_in_audio_range():
		return
	_sfx_cd = PROXIMITY_SFX_COOLDOWN
	AudioService.ref.play_sfx(stream, &"Ambience", vol_db)


func _try_play_proximity_sfx_id(sfx_id: StringName, vol_db: float) -> void:
	if not _player_in_audio_range():
		return
	_sfx_cd = PROXIMITY_SFX_COOLDOWN
	AudioService.ref.play_sfx_id(sfx_id, &"Ambience", vol_db)


func _fire_strike_impact() -> void:
	var pt: Vector2 = _compute_impact_point()
	_impact_pos = pt
	_ring_pos = pt + Vector2(0.0, 2.0)
	match tool_kind:
		&"axe":
			_impact_flash_t = 0.11
			_ring_t = 0.34
			_ring_color = Color(0.88, 0.72, 0.44, 0.72)
			_spawn_burst(pt, CHIP_COLORS, 10, 42.0, 78.0, 0.42, 0.62, 140.0)
			_try_play_proximity_sfx_stream(AudioService.SFX_SLASH_CHOP, -21.0)
		&"forge_hammer":
			_impact_flash_t = 0.13
			_ring_t = 0.36
			_ring_color = Color(1.0, 0.62, 0.18, 0.82)
			_spawn_burst(pt, FORGE_COLORS, 12, 48.0, 92.0, 0.36, 0.56, 165.0)
			_try_play_proximity_sfx_stream(AudioService.SFX_HIT_METAL, -19.0)
		&"mallet":
			_impact_flash_t = 0.08
			_ring_t = 0.28
			_ring_color = Color(0.82, 0.72, 0.54, 0.72)
			_spawn_burst(pt, CHIP_COLORS, 7, 28.0, 56.0, 0.32, 0.48, 140.0)
			_try_play_proximity_sfx_stream(AudioService.SFX_SLASH_CHOP, -22.0)
		&"hoe":
			_impact_flash_t = 0.07
			_ring_t = 0.42
			_ring_color = Color(0.48, 0.31, 0.16, 0.78)
			_spawn_burst(pt, SOIL_COLORS, 8, 28.0, 58.0, 0.38, 0.56, 140.0)


func _spawn_burst(
	origin: Vector2,
	palette: Array[Color],
	count: int,
	spd_min: float,
	spd_max: float,
	life_min: float,
	life_max: float,
	grav: float = 140.0
) -> void:
	if DisplayServer.get_name() == "headless" and not allow_headless_particles:
		return
	var dir_bias_x: float = 0.0
	if _facing == "right":
		dir_bias_x = 10.0
	elif _facing == "left":
		dir_bias_x = -10.0
	for _k: int in count:
		if _p_life.size() >= 32:
			break
		var ang: float = _rng.randf_range(-PI * 0.85, -PI * 0.15)
		var spd: float = _rng.randf_range(spd_min, spd_max)
		var vel: Vector2 = Vector2(cos(ang) * spd + dir_bias_x, sin(ang) * spd - 6.0)
		var life: float = _rng.randf_range(life_min, life_max)
		_p_pos.append(origin + Vector2(_rng.randf_range(-2.0, 2.0), _rng.randf_range(-1.0, 1.0)))
		_p_vel.append(vel)
		_p_grav.append(grav)
		_p_life.append(life)
		_p_max.append(life)
		_p_size.append(2.0 if _rng.randf() < 0.55 else 1.5)
		_p_col.append(palette[_rng.randi_range(0, palette.size() - 1)])


func _draw() -> void:
	# 1. Properti kerja stasioner (landasan tempa / lesung batu / kuali sup) — HANYA saat tidak berjalan!
	if not _is_moving:
		if tool_kind == &"forge_hammer":
			_draw_anvil_station()
		elif tool_kind == &"mortar_pestle":
			_draw_mortar_station()
		elif tool_kind == &"ladle":
			_draw_cooking_pot_station()

	# 2. Cincin dampak tanah / serbuk kayu / percikan tempa
	if _ring_t > 0.0:
		var prog: float = 1.0 - (_ring_t / 0.42)
		var rx: float = lerpf(3.0, 9.5, clampf(prog, 0.0, 1.0))
		var alpha: float = clampf(_ring_t * 2.4, 0.0, 1.0) * _ring_color.a
		var rc: Color = Color(_ring_color.r, _ring_color.g, _ring_color.b, alpha)
		draw_rect(Rect2(roundf(_ring_pos.x - rx), roundf(_ring_pos.y - 1.0), roundf(rx * 2.0), 2.0), rc)
		draw_rect(Rect2(roundf(_ring_pos.x - rx * 0.65), roundf(_ring_pos.y - 2.0), roundf(rx * 1.3), 1.0), rc)

	# 3. Alat di tangan NPC sesuai jenis pekerjaan
	match tool_kind:
		&"hoe", &"axe", &"forge_hammer", &"mallet":
			_draw_swing_tool(tool_kind)
		&"watering_can":
			_draw_watering_can()
		&"broom":
			_draw_broom()
		&"fishing_rod":
			_draw_fishing_rod()
		&"mortar_pestle":
			_draw_pestle()
		&"ladle":
			_draw_ladle()
		&"crate":
			_draw_crate()
		&"book":
			_draw_book()
		&"quill_scroll":
			_draw_quill_scroll()
		&"brush":
			_draw_brush()

	# 4. Kilat hantaman singkat saat kapak / cangkul / palu tempa mengenai sasaran
	if _impact_flash_t > 0.0:
		var fa: float = clampf(_impact_flash_t / 0.13, 0.0, 1.0)
		var base_f: Color = Color(1.0, 0.78, 0.34, 0.96) if tool_kind == &"forge_hammer" else IMPACT_FLASH
		var fc: Color = Color(base_f.r, base_f.g, base_f.b, base_f.a * fa)
		var ix: float = roundf(_impact_pos.x)
		var iy: float = roundf(_impact_pos.y)
		draw_rect(Rect2(ix - 3.0, iy - 1.0, 7.0, 2.0), fc)
		draw_rect(Rect2(ix - 1.0, iy - 3.0, 2.0, 7.0), fc)
		draw_rect(Rect2(ix - 2.0, iy - 2.0, 4.0, 4.0), Color(1.0, 1.0, 0.94, fa))

	# 5. Partikel bongkahan tanah / serpihan kayu / bara / debu / uap
	for idx: int in _p_life.size():
		var ratio: float = clampf(_p_life[idx] / maxf(_p_max[idx], 0.01), 0.0, 1.0)
		var c: Color = _p_col[idx]
		c.a *= minf(1.0, ratio * 1.8)
		var sz: float = _p_size[idx]
		var px: float = roundf(_p_pos[idx].x)
		var py: float = roundf(_p_pos[idx].y)
		var need_outline: bool = _p_grav[idx] > 40.0
		if need_outline:
			draw_rect(Rect2(px - 0.5, py - 0.5, sz + 1.0, sz + 1.0), Color(OUTLINE.r, OUTLINE.g, OUTLINE.b, c.a * 0.7))
		draw_rect(Rect2(px, py, sz, sz), c)


func _draw_anvil_station() -> void:
	var pt: Vector2 = _compute_impact_point()
	var ax: float = roundf(pt.x)
	var ay: float = roundf(pt.y + 4.0)
	# Bayangan landasan di tanah
	draw_rect(Rect2(ax - 7.0, ay + 4.0, 14.0, 2.0), Color(0.0, 0.0, 0.0, 0.25))
	# Dudukan balok kayu + badan landasan besi
	draw_rect(Rect2(ax - 6.0, ay - 2.0, 12.0, 7.0), OUTLINE)
	draw_rect(Rect2(ax - 7.0, ay - 4.0, 14.0, 4.0), OUTLINE)
	draw_rect(Rect2(ax - 5.0, ay + 1.0, 10.0, 3.0), WOOD_DARK)
	draw_rect(Rect2(ax - 4.0, ay + 1.0, 8.0, 2.0), WOOD_MID)
	draw_rect(Rect2(ax - 6.0, ay - 3.0, 12.0, 2.0), IRON_DARK)
	draw_rect(Rect2(ax - 5.0, ay - 3.0, 10.0, 1.0), STEEL_MID)
	# Bilah besi membara di atas landasan (berdenyut hangat)
	var pulse: float = 0.5 + 0.5 * sin(_clock * 6.0)
	var hot_c: Color = Color(1.0, lerpf(0.42, 0.72, pulse), 0.14, 1.0)
	var core_c: Color = Color(1.0, lerpf(0.84, 0.96, pulse), 0.45, 1.0)
	draw_rect(Rect2(ax - 4.0, ay - 5.0, 8.0, 3.0), OUTLINE)
	draw_rect(Rect2(ax - 3.0, ay - 4.0, 6.0, 1.5), hot_c)
	draw_rect(Rect2(ax - 2.0, ay - 4.0, 4.0, 1.0), core_c)


func _draw_mortar_station() -> void:
	var pt: Vector2 = _forward_offset(12.0 * _body_scale, -3.0)
	var mx: float = roundf(pt.x)
	var my: float = roundf(pt.y)
	# Lesung batu bundar kecil berisi daun herbal tumbuk
	draw_rect(Rect2(mx - 5.0, my - 3.0, 10.0, 6.0), OUTLINE)
	draw_rect(Rect2(mx - 4.0, my + 2.0, 8.0, 2.0), OUTLINE)
	draw_rect(Rect2(mx - 4.0, my - 2.0, 8.0, 4.0), STONE_MID)
	draw_rect(Rect2(mx - 3.0, my - 2.0, 4.0, 3.0), STONE_HI)
	draw_rect(Rect2(mx - 3.0, my + 1.0, 6.0, 2.0), STONE_DARK)
	# Isi ramuan hijau-mint di mulut lesung
	draw_rect(Rect2(mx - 3.0, my - 3.0, 6.0, 2.0), HERB_MID)
	draw_rect(Rect2(mx - 2.0, my - 3.0, 4.0, 1.0), HERB_HI)


func _draw_cooking_pot_station() -> void:
	var pt: Vector2 = _forward_offset(10.0 * _body_scale, -5.0 * _body_scale)
	var px: float = roundf(pt.x)
	var py: float = roundf(pt.y)
	# Kuali besi hitam berisi kuah sup hangat keemasan
	draw_rect(Rect2(px - 6.0, py - 3.0, 12.0, 7.0), OUTLINE)
	draw_rect(Rect2(px - 5.0, py + 3.0, 10.0, 2.0), OUTLINE)
	draw_rect(Rect2(px - 5.0, py - 2.0, 10.0, 5.0), IRON_DARK)
	draw_rect(Rect2(px - 4.0, py - 1.0, 4.0, 3.0), STEEL_DARK)
	# Kuah sup oranye-emas bergelembung hangat
	var shimmer: float = 0.5 + 0.5 * sin(_clock * 5.0)
	var soup_c: Color = Color(0.94, lerpf(0.62, 0.76, shimmer), 0.24, 1.0)
	draw_rect(Rect2(px - 4.0, py - 3.0, 8.0, 2.0), soup_c)
	draw_rect(Rect2(px - 2.0, py - 3.0, 3.0, 1.0), Color(1.0, 0.90, 0.56, 1.0))


func _draw_swing_tool(kind: StringName) -> void:
	var s: float = _body_scale
	var bob: float = roundf(sin(_clock * 8.5) * 1.0) if _is_moving else roundf(sin(_clock * 2.2) * 0.4)
	var hand: Vector2 = Vector2.ZERO
	var ang: float = 0.0
	var flip_blade_y: float = 1.0
	var show_smear: bool = false
	var is_short_hammer: bool = (kind == &"forge_hammer" or kind == &"mallet")

	if _is_working and _rig_is_chop and _rig_frame >= 0:
		var f: int = clampi(_rig_frame, 0, 15)
		show_smear = (f == 6 or f == 7)
		if _facing == "right" or _facing == "left":
			var sx: float = 1.0 if _facing == "right" else -1.0
			flip_blade_y = 1.0 if sx > 0.0 else -1.0
			var strike_ang: float = 0.62 if kind == &"forge_hammer" else (0.34 if kind == &"mallet" else (0.24 if kind == &"axe" else 0.78))
			var local_ang: float = -0.95
			var hx: float = 6.0
			var hy: float = -19.0
			if f <= 1:
				hx = 6.0; hy = -19.0; local_ang = -0.95
			elif f <= 3:
				hx = -1.0; hy = -31.0; local_ang = -2.00
			elif f <= 5:
				hx = -5.0; hy = -38.0; local_ang = -2.10
			elif f == 6:
				hx = 9.0; hy = -26.0; local_ang = -0.78
			elif f == 7:
				hx = 13.0; hy = -22.0; local_ang = -0.05
			elif f <= 9:
				hx = 14.0; hy = -22.0; local_ang = strike_ang
			elif f <= 11:
				hx = 13.0; hy = -21.0; local_ang = strike_ang - 0.05
			elif f <= 13:
				hx = 9.0; hy = -20.0; local_ang = -0.10
			else:
				hx = 6.0; hy = -19.0; local_ang = -0.78
			hand = Vector2(sx * hx * s, hy * s)
			ang = local_ang if sx > 0.0 else (PI - local_ang)
		elif _facing == "down":
			flip_blade_y = 1.0
			if f <= 1:
				hand = Vector2(6.0 * s, -17.0 * s); ang = -0.85
			elif f <= 3:
				hand = Vector2(3.0 * s, -28.0 * s); ang = -1.35
			elif f <= 5:
				hand = Vector2(0.0, -35.0 * s); ang = -1.57
			elif f == 6:
				hand = Vector2(2.0 * s, -25.0 * s); ang = 0.65
			elif f == 7:
				hand = Vector2(1.0 * s, -19.0 * s); ang = 1.25
			elif f <= 10:
				hand = Vector2(0.0, -15.0 * s); ang = 1.52
			elif f <= 13:
				hand = Vector2(3.0 * s, -17.0 * s); ang = 0.85
			else:
				hand = Vector2(5.0 * s, -17.0 * s); ang = -0.45
		else: # "up"
			flip_blade_y = -1.0
			if f <= 1:
				hand = Vector2(7.0 * s, -18.0 * s); ang = -1.05
			elif f <= 3:
				hand = Vector2(3.0 * s, -28.0 * s); ang = -1.45
			elif f <= 5:
				hand = Vector2(0.0, -36.0 * s); ang = -1.57
			elif f == 6:
				hand = Vector2(0.0, -31.0 * s); ang = -1.57
			elif f == 7:
				hand = Vector2(0.0, -26.0 * s); ang = -1.57
			elif f <= 10:
				hand = Vector2(0.0, -23.0 * s); ang = -1.57
			else:
				hand = Vector2(5.0 * s, -20.0 * s); ang = -1.25
	else:
		# Pose siaga / berjalan membawa alat
		if _facing == "right":
			hand = Vector2(5.0 * s, -16.0 * s + bob)
			ang = -1.05
			flip_blade_y = 1.0
		elif _facing == "left":
			hand = Vector2(-5.0 * s, -16.0 * s + bob)
			ang = PI + 1.05
			flip_blade_y = -1.0
		elif _facing == "up":
			hand = Vector2(8.0 * s, -17.0 * s + bob)
			ang = -1.35
			flip_blade_y = -1.0
		else:
			hand = Vector2(8.0 * s, -15.0 * s + bob)
			ang = -1.18
			flip_blade_y = 1.0

	if show_smear:
		_draw_swing_smear(hand, kind)

	draw_set_transform(Vector2(roundf(hand.x), roundf(hand.y)), ang, Vector2(1.0, flip_blade_y))
	match kind:
		&"axe":
			_draw_axe_local()
		&"forge_hammer":
			_draw_forge_hammer_local()
		&"mallet":
			_draw_mallet_local()
		_:
			_draw_hoe_local()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_swing_smear(hand: Vector2, kind: StringName) -> void:
	var r_outer: float = 16.0 if (kind == &"forge_hammer" or kind == &"mallet") else (19.0 if kind == &"axe" else 17.0)
	var r_inner: float = 10.0 if (kind == &"forge_hammer" or kind == &"mallet") else 11.0
	var a0: float = -2.2
	var a1: float = 0.35
	if _facing == "left":
		a0 = PI - 0.35
		a1 = PI + 2.2
	elif _facing == "down":
		a0 = -1.4
		a1 = 1.45
	elif _facing == "up":
		return
	var steps: int = 7
	var pts: PackedVector2Array = PackedVector2Array()
	for s_i: int in range(steps + 1):
		var t: float = float(s_i) / float(steps)
		var a: float = lerpf(a0, a1, t)
		pts.append(hand + Vector2(cos(a), sin(a)) * r_outer)
	for s_i: int in range(steps, -1, -1):
		var t: float = float(s_i) / float(steps)
		var a: float = lerpf(a0, a1, t)
		var rad: float = lerpf(r_outer - 1.5, r_inner, t)
		pts.append(hand + Vector2(cos(a), sin(a)) * rad)
	var edge_c: Color = SMEAR_FORGE if kind == &"forge_hammer" else SMEAR_EDGE
	if pts.size() >= 3:
		draw_colored_polygon(pts, edge_c)
	var core_a: float = a1 if _facing != "left" else a0
	var tip_dir: Vector2 = Vector2(cos(core_a), sin(core_a))
	var prev_dir: Vector2 = Vector2(cos(lerpf(a0, a1, 0.72)), sin(lerpf(a0, a1, 0.72)))
	draw_line(hand + prev_dir * (r_outer - 1.5), hand + tip_dir * (r_outer - 1.0), SMEAR_CORE, 2.0)


func _draw_axe_local() -> void:
	draw_rect(Rect2(-5.0, -2.0, 21.0, 4.0), OUTLINE)
	draw_rect(Rect2(-4.0, -1.0, 19.0, 2.0), WOOD_MID)
	draw_rect(Rect2(-3.0, -1.0, 17.0, 1.0), WOOD_HI)
	draw_rect(Rect2(-4.0, 0.0, 4.0, 1.0), WOOD_DARK)
	draw_rect(Rect2(10.0, -3.0, 7.0, 5.0), OUTLINE)
	draw_rect(Rect2(9.0, 1.0, 9.0, 4.0), OUTLINE)
	draw_rect(Rect2(8.0, 4.0, 11.0, 4.0), OUTLINE)
	draw_rect(Rect2(9.0, 7.0, 9.0, 2.0), OUTLINE)
	draw_rect(Rect2(11.0, -2.0, 5.0, 3.0), STEEL_DARK)
	draw_rect(Rect2(12.0, -2.0, 3.0, 1.0), STEEL_MID)
	draw_rect(Rect2(10.0, 1.0, 7.0, 3.0), STEEL_MID)
	draw_rect(Rect2(9.0, 4.0, 9.0, 2.0), STEEL_HI)
	draw_rect(Rect2(9.0, 6.0, 9.0, 1.0), STEEL_EDGE)
	draw_rect(Rect2(10.0, 7.0, 7.0, 1.0), STEEL_EDGE)


func _draw_hoe_local() -> void:
	draw_rect(Rect2(-4.0, -2.0, 21.0, 4.0), OUTLINE)
	draw_rect(Rect2(-3.0, -1.0, 19.0, 2.0), WOOD_MID)
	draw_rect(Rect2(-2.0, -1.0, 17.0, 1.0), WOOD_HI)
	draw_rect(Rect2(-3.0, 0.0, 4.0, 1.0), WOOD_DARK)
	draw_rect(Rect2(13.0, -2.0, 5.0, 5.0), OUTLINE)
	draw_rect(Rect2(14.0, -1.0, 3.0, 3.0), STEEL_DARK)
	draw_rect(Rect2(13.0, 2.0, 6.0, 7.0), OUTLINE)
	draw_rect(Rect2(12.0, 6.0, 6.0, 4.0), OUTLINE)
	draw_rect(Rect2(14.0, 2.0, 4.0, 4.0), STEEL_MID)
	draw_rect(Rect2(14.0, 3.0, 2.0, 3.0), STEEL_HI)
	draw_rect(Rect2(13.0, 6.0, 4.0, 2.0), STEEL_HI)
	draw_rect(Rect2(13.0, 8.0, 4.0, 1.0), STEEL_EDGE)


func _draw_forge_hammer_local() -> void:
	# Gagang palu tempa pendek & tebal (-4..+13)
	draw_rect(Rect2(-4.0, -2.0, 17.0, 4.0), OUTLINE)
	draw_rect(Rect2(-3.0, -1.0, 15.0, 2.0), WOOD_MID)
	draw_rect(Rect2(-2.0, -1.0, 13.0, 1.0), WOOD_HI)
	# Kepala palu besi persegi berat (x=9..16, y=-5..+6)
	draw_rect(Rect2(9.0, -5.0, 7.0, 11.0), OUTLINE)
	draw_rect(Rect2(10.0, -4.0, 5.0, 9.0), IRON_DARK)
	draw_rect(Rect2(10.0, -3.0, 3.0, 7.0), STEEL_MID)
	draw_rect(Rect2(11.0, -3.0, 2.0, 4.0), STEEL_HI)
	# Permukaan pukul mengilap di sisi bawah kepala palu
	draw_rect(Rect2(10.0, 4.0, 5.0, 1.0), STEEL_EDGE)


func _draw_mallet_local() -> void:
	# Gagang palu tukang (-4..+13)
	draw_rect(Rect2(-4.0, -2.0, 17.0, 4.0), OUTLINE)
	draw_rect(Rect2(-3.0, -1.0, 15.0, 2.0), WOOD_MID)
	draw_rect(Rect2(-2.0, -1.0, 13.0, 1.0), WOOD_HI)
	# Kepala palu kayu persegi lebar
	draw_rect(Rect2(9.0, -5.0, 7.0, 10.0), OUTLINE)
	draw_rect(Rect2(10.0, -4.0, 5.0, 8.0), WOOD_DARK)
	draw_rect(Rect2(10.0, -3.0, 4.0, 6.0), WOOD_MID)
	draw_rect(Rect2(10.0, -3.0, 2.0, 5.0), WOOD_HI)
	# Sabuk pengikat besi di tengah kepala palu
	draw_rect(Rect2(10.0, -1.0, 5.0, 2.0), STEEL_MID)


func _draw_watering_can() -> void:
	var s: float = _body_scale
	var bob: float = roundf(sin(_clock * 8.0) * 1.0) if _is_moving else roundf(sin(_clock * 3.0) * 0.5)
	var pos: Vector2 = Vector2.ZERO
	var dir_x: float = 1.0
	var tilt: float = 0.0

	if _is_working:
		var sway: float = sin(_action_phase * 1.4) * 0.08
		match _facing:
			"right":
				pos = Vector2(13.0 * s, -19.0 * s + bob * 0.4)
				dir_x = 1.0
				tilt = 0.46 + sway
			"left":
				pos = Vector2(-13.0 * s, -19.0 * s + bob * 0.4)
				dir_x = -1.0
				tilt = -(0.46 + sway)
			"up":
				pos = Vector2(7.0 * s, -23.0 * s + bob * 0.4)
				dir_x = 1.0
				tilt = 0.35 + sway
			_:
				pos = Vector2(5.0 * s, -15.0 * s + bob * 0.4)
				dir_x = 1.0
				tilt = 0.48 + sway
	else:
		match _facing:
			"right":
				pos = Vector2(7.0 * s, -13.0 * s + bob)
				dir_x = 1.0
				tilt = 0.05
			"left":
				pos = Vector2(-7.0 * s, -13.0 * s + bob)
				dir_x = -1.0
				tilt = -0.05
			"up":
				pos = Vector2(8.0 * s, -15.0 * s + bob)
				dir_x = 1.0
				tilt = 0.0
			_:
				pos = Vector2(9.0 * s, -13.0 * s + bob)
				dir_x = 1.0
				tilt = 0.06

	draw_set_transform(Vector2(roundf(pos.x), roundf(pos.y)), tilt, Vector2(dir_x, 1.0))
	draw_rect(Rect2(-5.0, -7.0, 8.0, 2.0), OUTLINE)
	draw_rect(Rect2(-4.0, -6.0, 6.0, 1.0), CAN_HI)
	draw_rect(Rect2(-7.0, -4.0, 3.0, 7.0), OUTLINE)
	draw_rect(Rect2(-6.0, -3.0, 1.0, 5.0), CAN_MID)
	draw_rect(Rect2(-5.0, -4.0, 9.0, 9.0), OUTLINE)
	draw_rect(Rect2(-4.0, -3.0, 7.0, 7.0), CAN_MID)
	draw_rect(Rect2(-3.0, -3.0, 3.0, 6.0), CAN_HI)
	draw_rect(Rect2(1.0, -2.0, 2.0, 5.0), CAN_DARK)
	draw_rect(Rect2(-4.0, 3.0, 7.0, 1.0), CAN_DARK)
	draw_rect(Rect2(3.0, -3.0, 5.0, 4.0), OUTLINE)
	draw_rect(Rect2(4.0, -2.0, 4.0, 2.0), CAN_MID)
	draw_rect(Rect2(6.0, -5.0, 5.0, 4.0), OUTLINE)
	draw_rect(Rect2(7.0, -4.0, 3.0, 2.0), CAN_BRASS)
	draw_rect(Rect2(10.0, -5.0, 2.0, 4.0), OUTLINE)
	draw_rect(Rect2(10.0, -4.0, 1.0, 2.0), CAN_HI)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if _is_working:
		var nozzle_local: Vector2 = Vector2(11.0 * dir_x, -3.0).rotated(tilt)
		var nozzle: Vector2 = pos + nozzle_local
		var ground_y: float = 3.0 if _facing == "down" else (-12.0 if _facing == "up" else 0.0)
		var span_x: float = (13.0 if _facing != "down" else 7.0) * dir_x
		var drop_count: int = 7
		for d_i: int in drop_count:
			var t: float = fmod(_action_phase * 0.65 + float(d_i) / float(drop_count), 1.0)
			var spread: float = (float(d_i % 3) - 1.0) * 2.2
			var dx: float = nozzle.x + span_x * t + spread * t
			var dy: float = lerpf(nozzle.y, ground_y, t * t) + (1.0 - t) * t * -4.0
			var col: Color = WATER_HI if (d_i % 2 == 0) else WATER_MID
			draw_rect(Rect2(roundf(dx), roundf(dy), 1.5, 2.0), col)
		var splash_x: float = roundf(nozzle.x + span_x)
		var splash_y: float = roundf(ground_y)
		var sp_phase: float = fmod(_action_phase * 1.1, 1.0)
		var sr: float = lerpf(2.0, 6.0, sp_phase)
		var sa: float = (1.0 - sp_phase) * WATER_SPLASH.a
		draw_rect(Rect2(roundf(splash_x - sr), splash_y, roundf(sr * 2.0), 1.0), Color(WATER_SPLASH.r, WATER_SPLASH.g, WATER_SPLASH.b, sa))
		draw_rect(Rect2(roundf(splash_x - sr * 0.5), splash_y - 2.0, 1.5, 1.5), Color(WATER_HI.r, WATER_HI.g, WATER_HI.b, sa))
		draw_rect(Rect2(roundf(splash_x + sr * 0.4), splash_y - 1.5, 1.5, 1.5), Color(WATER_MID.r, WATER_MID.g, WATER_MID.b, sa))


func _draw_broom() -> void:
	var s: float = _body_scale
	var sweep: float = sin(_action_phase * 2.1) if (_is_working and not _is_moving) else 0.0
	var bob: float = roundf(sin(_clock * 8.0) * 1.0) if _is_moving else 0.0
	var pivot: Vector2 = Vector2.ZERO
	var ang: float = 0.0
	match _facing:
		"right":
			pivot = Vector2(7.0 * s + sweep * 3.0, -17.0 * s + bob)
			ang = 1.28 - sweep * 0.34
		"left":
			pivot = Vector2(-7.0 * s + sweep * 3.0, -17.0 * s + bob)
			ang = PI - 1.28 - sweep * 0.34
		"up":
			pivot = Vector2(5.0 * s + sweep * 4.0, -18.0 * s + bob)
			ang = 1.48 - sweep * 0.25
		_:
			pivot = Vector2(4.0 * s + sweep * 4.5, -15.0 * s + bob)
			ang = 1.45 - sweep * 0.32
	draw_set_transform(Vector2(roundf(pivot.x), roundf(pivot.y)), ang, Vector2.ONE)
	# Gagang kayu panjang (-7..+14)
	draw_rect(Rect2(-7.0, -1.5, 21.0, 3.0), OUTLINE)
	draw_rect(Rect2(-6.0, -0.5, 19.0, 1.5), WOOD_MID)
	draw_rect(Rect2(-5.0, -0.5, 17.0, 1.0), WOOD_HI)
	# Ikat kepala sapu + serabut ijuk/jerami melebar (+12..+19)
	draw_rect(Rect2(12.0, -3.0, 3.0, 6.0), OUTLINE)
	draw_rect(Rect2(13.0, -2.0, 1.5, 4.0), CAN_BRASS)
	draw_rect(Rect2(14.0, -4.5, 6.0, 9.0), OUTLINE)
	draw_rect(Rect2(15.0, -3.5, 4.0, 7.0), STRAW_MID)
	draw_rect(Rect2(15.0, -2.5, 3.0, 3.0), STRAW_HI)
	draw_rect(Rect2(16.0, 1.5, 3.0, 2.0), STRAW_DARK)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_fishing_rod() -> void:
	var s: float = _body_scale
	var sway: float = sin(_clock * 1.8) * 1.2
	var tug: float = sin(_clock * 28.0) * 1.8 if _nibble_t > 0.0 else 0.0
	var hand: Vector2 = _forward_offset(7.0 * s, -15.0 * s)
	var tip: Vector2 = Vector2.ZERO
	var ctrl_off: Vector2 = Vector2(0.0, -5.0)
	match _facing:
		"right":
			tip = Vector2(27.0, -24.0 * s + sway + tug)
		"left":
			tip = Vector2(-27.0, -24.0 * s + sway + tug)
		"up":
			hand = Vector2(6.0 * s, -22.0 * s)
			tip = Vector2(11.0, -47.0 * s + tug)
			ctrl_off = Vector2(4.0, -4.0)
		_:
			hand = Vector2(5.0 * s, -13.0 * s)
			tip = Vector2(11.0, -4.0 * s + sway + tug)
			ctrl_off = Vector2(3.0, -5.0)

	# Joran bambu melengkung halus (10 segmen piksel dengan garis gelap tipis)
	var ctrl: Vector2 = hand.lerp(tip, 0.55) + ctrl_off
	var segs: int = 10
	for i: int in range(segs + 1):
		var u: float = float(i) / float(segs)
		var q0: Vector2 = hand.lerp(ctrl, u)
		var q1: Vector2 = ctrl.lerp(tip, u)
		var pt: Vector2 = q0.lerp(q1, u)
		var thick: float = 2.0 if i < 4 else 1.5
		draw_rect(Rect2(roundf(pt.x) - 0.5, roundf(pt.y) - 0.5, thick + 1.0, thick + 1.0), OUTLINE)
		draw_rect(Rect2(roundf(pt.x), roundf(pt.y), thick, thick), WOOD_HI if i % 2 == 0 else WOOD_MID)

	if _is_moving:
		return

	# Senar tipis dari ujung joran ke pelampung di permukaan air
	var bob_base: Vector2 = _compute_bobber_point()
	var bob_y: float = sin(_clock * 3.4) * 1.0 + (2.0 if _nibble_t > 0.0 else 0.0)
	var bob_pt: Vector2 = Vector2(roundf(bob_base.x), roundf(bob_base.y + bob_y))
	draw_line(Vector2(roundf(tip.x), roundf(tip.y)), bob_pt, LINE_COL, 1.0)

	# Riak air elips 1-px mengembang di sekitar pelampung
	for r_i: int in 2:
		var rp: float = fmod(_clock * (1.2 if _nibble_t > 0.0 else 0.55) + float(r_i) * 0.5, 1.0)
		var rx: float = lerpf(3.0, 10.0 if _nibble_t > 0.0 else 8.0, rp)
		var ra: float = (1.0 - rp) * 0.78
		var rc: Color = Color(WATER_SPLASH.r, WATER_SPLASH.g, WATER_SPLASH.b, ra)
		draw_rect(Rect2(roundf(bob_pt.x - rx), roundf(bob_pt.y + 1.0), roundf(rx * 2.0), 1.0), rc)
		draw_rect(Rect2(roundf(bob_pt.x - rx * 0.6), roundf(bob_pt.y + 2.0), roundf(rx * 1.2), 1.0), rc)

	# Pelampung pancing merah-putih berbingkai gelap
	draw_rect(Rect2(bob_pt.x - 2.0, bob_pt.y - 3.0, 4.0, 5.0), OUTLINE)
	draw_rect(Rect2(bob_pt.x - 1.0, bob_pt.y - 2.0, 2.0, 2.0), FLOAT_RED)
	draw_rect(Rect2(bob_pt.x - 1.0, bob_pt.y, 2.0, 1.5), Color.WHITE)


func _draw_pestle() -> void:
	var s: float = _body_scale
	var pound: float = absf(sin(_action_phase * 2.4)) * -4.5 if (_is_working and not _is_moving) else 0.0
	var bob: float = roundf(sin(_clock * 8.0) * 1.0) if _is_moving else 0.0
	var pt: Vector2 = _forward_offset(11.0 * s, -9.0 * s + pound + bob)
	var px: float = roundf(pt.x)
	var py: float = roundf(pt.y)
	# Alu kayu penumbuk herbal
	draw_rect(Rect2(px - 2.0, py - 5.0, 4.0, 10.0), OUTLINE)
	draw_rect(Rect2(px - 1.0, py - 4.0, 2.0, 8.0), WOOD_MID)
	draw_rect(Rect2(px - 1.0, py - 4.0, 1.0, 6.0), WOOD_HI)
	draw_rect(Rect2(px - 1.0, py + 2.0, 2.0, 2.0), HERB_MID)


func _draw_ladle() -> void:
	var s: float = _body_scale
	var stir_x: float = cos(_action_phase * 2.0) * 2.5 if (_is_working and not _is_moving) else 0.0
	var stir_y: float = sin(_action_phase * 2.0) * 1.2 if (_is_working and not _is_moving) else 0.0
	var bob: float = roundf(sin(_clock * 8.0) * 1.0) if _is_moving else 0.0
	var pt: Vector2 = _forward_offset(10.0 * s, -11.0 * s + bob) + Vector2(stir_x, stir_y)
	var lx: float = roundf(pt.x)
	var ly: float = roundf(pt.y)
	# Sendok sayur kayu berbingkai gelap mengaduk di dalam kuali
	draw_rect(Rect2(lx - 1.5, ly - 7.0, 3.0, 10.0), OUTLINE)
	draw_rect(Rect2(lx - 0.5, ly - 6.0, 1.5, 8.0), WOOD_MID)
	draw_rect(Rect2(lx - 0.5, ly - 6.0, 1.0, 5.0), WOOD_HI)
	draw_rect(Rect2(lx - 2.5, ly + 1.0, 5.0, 3.0), OUTLINE)
	draw_rect(Rect2(lx - 1.5, ly + 2.0, 3.0, 1.5), WOOD_HI)


func _draw_crate() -> void:
	var s: float = _body_scale
	var bob: float = roundf(sin(_clock * 9.0) * 1.0) if _is_moving else roundf(sin(_clock * 2.0) * 0.3)
	var pos: Vector2 = Vector2.ZERO
	match _facing:
		"right":
			pos = Vector2(9.0 * s, -14.0 * s + bob)
		"left":
			pos = Vector2(-9.0 * s, -14.0 * s + bob)
		"up":
			pos = Vector2(0.0, -18.0 * s + bob)
		_:
			pos = Vector2(0.0, -12.0 * s + bob)
	var cx: float = roundf(pos.x)
	var cy: float = roundf(pos.y)
	var hw: float = 8.0 if _facing == "up" else 6.0
	var iw: float = hw * 2.0 - 2.0
	# Peti kayu 12x10 px (16x10 saat membelakangi agar sudut peti mengintip di kedua sisi pinggang)
	draw_rect(Rect2(cx - hw, cy - 5.0, hw * 2.0, 10.0), OUTLINE)
	draw_rect(Rect2(cx - hw + 1.0, cy - 4.0, iw, 8.0), WOOD_MID)
	# Papan tepi & sorotan atas
	draw_rect(Rect2(cx - hw + 1.0, cy - 4.0, iw, 2.0), WOOD_HI)
	draw_rect(Rect2(cx - hw + 1.0, cy + 2.0, iw, 2.0), WOOD_DARK)
	draw_rect(Rect2(cx - hw + 2.0, cy - 2.0, iw - 2.0, 4.0), WOOD_DARK)
	draw_rect(Rect2(cx - hw + 3.0, cy - 1.0, iw - 4.0, 2.0), WOOD_MID)
	# Palang kayu diagonal & paku sudut
	draw_rect(Rect2(cx - 3.0, cy - 2.0, 2.0, 1.0), WOOD_HI)
	draw_rect(Rect2(cx - 1.0, cy - 1.0, 2.0, 1.0), WOOD_HI)
	draw_rect(Rect2(cx + 1.0, cy, 2.0, 1.0), WOOD_HI)
	draw_rect(Rect2(cx - hw + 2.0, cy - 3.0, 1.0, 1.0), STEEL_MID)
	draw_rect(Rect2(cx + hw - 3.0, cy - 3.0, 1.0, 1.0), STEEL_MID)


func _draw_book() -> void:
	var s: float = _body_scale
	var pos: Vector2 = _forward_offset(7.0 * s, -14.0 * s)
	var bx: float = roundf(pos.x)
	var by: float = roundf(pos.y)
	# Kitab terbuka bersampul kulit cokelat-merah + 2 halaman krem
	draw_rect(Rect2(bx - 6.0, by - 4.0, 12.0, 8.0), OUTLINE)
	draw_rect(Rect2(bx - 5.0, by - 3.0, 10.0, 6.0), BOOK_COVER)
	draw_rect(Rect2(bx - 5.0, by + 2.0, 10.0, 1.0), BOOK_COVER_DARK)
	draw_rect(Rect2(bx - 4.0, by - 3.0, 4.0, 5.0), PAPER_HI)
	draw_rect(Rect2(bx + 1.0, by - 3.0, 4.0, 5.0), PAPER_MID)
	draw_rect(Rect2(bx, by - 3.0, 1.0, 5.0), BOOK_COVER_DARK)
	# Baris tulisan mini
	draw_rect(Rect2(bx - 3.0, by - 2.0, 2.0, 1.0), INK_COL)
	draw_rect(Rect2(bx - 3.0, by, 2.0, 1.0), INK_COL)
	draw_rect(Rect2(bx + 2.0, by - 2.0, 2.0, 1.0), INK_COL)
	# Animasi membalik halaman setiap ~2,6 detik
	var flip_p: float = fmod(_clock, 2.6)
	if flip_p < 0.24:
		var fx: float = lerpf(bx + 2.0, bx - 2.0, flip_p / 0.24)
		draw_rect(Rect2(roundf(fx), by - 4.0, 2.0, 5.0), PAPER_HI)


func _draw_quill_scroll() -> void:
	var s: float = _body_scale
	var pos: Vector2 = _forward_offset(7.0 * s, -14.0 * s)
	var qx: float = roundf(pos.x)
	var qy: float = roundf(pos.y)
	# Gulungan perkamen terbuka + gagang kayu kiri-kanan
	draw_rect(Rect2(qx - 6.0, qy - 4.0, 12.0, 8.0), OUTLINE)
	draw_rect(Rect2(qx - 5.0, qy - 3.0, 1.5, 6.0), WOOD_MID)
	draw_rect(Rect2(qx + 3.5, qy - 3.0, 1.5, 6.0), WOOD_MID)
	draw_rect(Rect2(qx - 3.5, qy - 3.0, 7.0, 6.0), PAPER_HI)
	draw_rect(Rect2(qx - 3.0, qy + 1.0, 6.0, 2.0), PAPER_MID)
	draw_rect(Rect2(qx - 2.0, qy - 2.0, 4.0, 1.0), INK_COL)
	draw_rect(Rect2(qx - 2.0, qy, 3.0, 1.0), INK_COL)
	# Pena bulu putih bergerak menulis zig-zag ritmis
	var write_x: float = sin(_clock * 9.0) * 2.0 if _is_working else 0.0
	var write_y: float = cos(_clock * 18.0) * 0.6 if _is_working else 0.0
	var tip_x: float = roundf(qx + 1.0 + write_x)
	var tip_y: float = roundf(qy - 1.0 + write_y)
	draw_rect(Rect2(tip_x, tip_y - 6.0, 3.0, 6.0), OUTLINE)
	draw_rect(Rect2(tip_x + 1.0, tip_y - 5.0, 1.5, 4.0), Color.WHITE)
	draw_rect(Rect2(tip_x + 2.0, tip_y - 6.0, 2.0, 3.0), Color(0.92, 0.95, 1.0, 1.0))
	draw_rect(Rect2(tip_x, tip_y, 1.0, 1.0), INK_COL)


func _draw_brush() -> void:
	var s: float = _body_scale
	var stroke: float = sin(_action_phase * 2.8) * 3.0 if (_is_working and not _is_moving) else 0.0
	var bob: float = roundf(sin(_clock * 8.0) * 1.0) if _is_moving else 0.0
	var pos: Vector2 = _forward_offset(10.0 * s + stroke, -14.0 * s + bob)
	var rx: float = roundf(pos.x)
	var ry: float = roundf(pos.y)
	# Sikat kuda kayu + bulu sikat krem
	draw_rect(Rect2(rx - 4.0, ry - 3.0, 8.0, 6.0), OUTLINE)
	draw_rect(Rect2(rx - 3.0, ry - 2.0, 6.0, 2.0), WOOD_MID)
	draw_rect(Rect2(rx - 2.0, ry - 2.0, 4.0, 1.0), WOOD_HI)
	draw_rect(Rect2(rx - 3.0, ry, 6.0, 2.0), STRAW_HI)
	draw_rect(Rect2(rx - 2.0, ry + 1.0, 4.0, 1.0), STRAW_MID)
	if _is_working and not _is_moving:
		var streak_dir: float = -1.0 if _facing == "left" else 1.0
		draw_rect(Rect2(rx + streak_dir * 5.0, ry - 1.0, 2.0, 1.0), Color(0.95, 0.90, 0.72, 0.78))
		draw_rect(Rect2(rx + streak_dir * 6.0, ry + 1.0, 2.0, 1.0), Color(0.95, 0.90, 0.72, 0.60))

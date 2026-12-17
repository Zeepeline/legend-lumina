class_name ComboMovePreview
extends Control
## Pratinjau animasi gerakan Arka V3.5 langsung di UI (HUD & Jurnal).
## Memutar atlas asli karakter + VFX depan/belakang + cincin AoE sesuai kombo.json & lintasan.json.
## Gaya ragam_* memakai jam, bingkai, lintasan dan titik pasang yang sama dengan MesinKombo, skala 1:1.

const Mesin: GDScript = preload("res://systems/combat/mesin_kombo.gd")
const RULES: JSON = preload("res://core/kombo.json")
const TRACKS: JSON = preload("res://assets/rig_3d_v2/v3_jurus/lintasan.json")
const V31_ARENA: Texture2D = preload("res://assets/rig_3d_v2/v3_jurus/arena_v31.png")
const GND_VILLAGE: Texture2D = preload("res://assets/art/ground/gnd_village_custom.png")
const BUSH_FLOWER: Texture2D = preload("res://assets/art/nature/bush_flower_spring.png")
const BUSH_GREEN: Texture2D = preload("res://assets/art/nature/bush_green.png")
const CLOVER_TEX: Texture2D = preload("res://assets/art/nature/clutter_clovers.png")
const SLIME_TEX: Texture2D = preload("res://assets/art/monsters/esh_ember_slime.png")
const SLIME_CELL: Vector2 = Vector2(24.0, 24.0)
const DIR_VECS: Dictionary = {
	0: Vector2(0.0, 1.0),
	1: Vector2(-0.78, 0.62),
	2: Vector2(-1.0, 0.0),
	3: Vector2(-0.78, -0.62),
	4: Vector2(0.0, -1.0),
	5: Vector2(0.78, -0.62),
	6: Vector2(1.0, 0.0),
	7: Vector2(0.78, 0.62),
}
const V3_DIR: String = "res://assets/rig_3d_v2/v3_jurus/"
const CHAR_CELL: Vector2 = Vector2(80.0, 80.0)
const FX_CELL: Vector2 = Vector2(104.0, 96.0)
const LOOP_PAUSE_MS: float = 380.0
const DIR_CYCLE: Array[int] = [7, 0, 1, 6, 2, 4, 5, 3]
const DIR_LABELS: Dictionary = {
	0: "S",
	1: "BD",
	2: "B",
	3: "BL",
	4: "U",
	5: "TL",
	6: "T",
	7: "TG",
}

const COL_BG: Color = Color(0.118, 0.106, 0.153, 1.0)
const COL_FLOOR: Color = Color(0.192, 0.172, 0.235, 0.72)
const COL_FLOOR_RIM: Color = Color(0.760, 0.655, 0.485, 0.24)
const COL_BORDER: Color = Color(0.137, 0.110, 0.102, 0.96)
const COL_INNER_RIM: Color = Color(0.875, 0.770, 0.575, 0.42)
const COL_SHADOW: Color = Color(0.055, 0.045, 0.075, 0.76)
const COL_DOT_IDLE: Color = Color(0.62, 0.56, 0.52, 0.55)
const COL_DOT_ON: Color = Color(0.96, 0.84, 0.46, 1.0)
const COL_DOT_FIN: Color = Color(0.54, 0.92, 0.85, 1.0)

const CHAR_HEADROOM: float = 43.0
const TEX_CACHE_MAX: int = 16
## Jarak pusat sasaran dari telapak Arka, mengikuti ujung jejak tiap senjata di atlas.
const RAGAM_REACH: Dictionary = {"tombak": 42.0, "pedang": 42.0, "kapak": 38.0, "palu": 38.0, "petinju": 25.0}
const REACH_SQUASH: float = 0.55
## Ke arah atas jaraknya dilonggarkan agar sasaran tidak tertutup badan Arka.
const REACH_SQUASH_UP: float = 0.90
const KNOCK_MS: float = 240.0
const KNOCK_PX: float = 9.0
const SPARK_MS: float = 130.0
const PAN_MS: float = 120.0
## Sama dengan durasi dan perbandingan cincin di SlashVfx.spawn_aoe_ring.
const RING_MS: float = 280.0
const RING_SQUASH: float = 0.70
const ELLIPSE_SEG: int = 20
const OUTLINE_SEG: int = 24

static var _tex_cache: Dictionary = {}
static var _ellipse_unit: PackedVector2Array = PackedVector2Array()
static var _outline_unit: PackedVector2Array = PackedVector2Array()

var _basic_id: StringName = ComboDatabase.DEFAULT_BASIC
var _finisher_id: StringName = ComboDatabase.DEFAULT_FINISHER
var _mode: StringName = &"basic"
var _dir_idx: int = 7
var _speed: float = 1.0
var _clips: Array[Dictionary] = []
var _total_ms: float = 1.0
var _time_ms: float = 0.0
var _stage: SubViewport
var _actor: ModularCharacterV2
var _ellipse_pts: PackedVector2Array = PackedVector2Array()
var _outline_pts: PackedVector2Array = PackedVector2Array()


static func _ensure_unit_circles() -> void:
	if _ellipse_unit.size() != ELLIPSE_SEG:
		_ellipse_unit.resize(ELLIPSE_SEG)
		for i: int in ELLIPSE_SEG:
			var a: float = TAU * float(i) / float(ELLIPSE_SEG)
			_ellipse_unit[i] = Vector2(cos(a), sin(a))
	if _outline_unit.size() != OUTLINE_SEG + 1:
		_outline_unit.resize(OUTLINE_SEG + 1)
		for i: int in OUTLINE_SEG + 1:
			var a: float = TAU * float(i % OUTLINE_SEG) / float(OUTLINE_SEG)
			_outline_unit[i] = Vector2(cos(a), sin(a))


func _ready() -> void:
	_ensure_unit_circles()
	_ellipse_pts.resize(ELLIPSE_SEG)
	_outline_pts.resize(OUTLINE_SEG + 1)
	process_mode = Node.PROCESS_MODE_ALWAYS
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage = SubViewport.new()
	_stage.size = Vector2i(CHAR_CELL)
	_stage.transparent_bg = true
	_stage.disable_3d = true
	_stage.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_stage)
	_actor = ModularCharacterV2.new()
	_actor.preview_body_only = true
	_actor.weapon_style = "none"
	_actor.process_mode = Node.PROCESS_MODE_DISABLED
	_stage.add_child(_actor)
	if not visibility_changed.is_connected(_on_visibility_changed):
		visibility_changed.connect(_on_visibility_changed)
	if EventsBus.ref != null:
		if not EventsBus.ref.skin_changed.is_connected(_sync_actor):
			EventsBus.ref.skin_changed.connect(_sync_actor)
		if not EventsBus.ref.inventory_changed.is_connected(_sync_actor):
			EventsBus.ref.inventory_changed.connect(_sync_actor)
	_sync_actor()
	_rebuild_clips()
	_on_visibility_changed()


func _exit_tree() -> void:
	if visibility_changed.is_connected(_on_visibility_changed):
		visibility_changed.disconnect(_on_visibility_changed)
	if EventsBus.ref != null:
		if EventsBus.ref.skin_changed.is_connected(_sync_actor):
			EventsBus.ref.skin_changed.disconnect(_sync_actor)
		if EventsBus.ref.inventory_changed.is_connected(_sync_actor):
			EventsBus.ref.inventory_changed.disconnect(_sync_actor)


func _on_visibility_changed() -> void:
	var vis: bool = is_visible_in_tree()
	set_process(vis)
	if vis:
		queue_redraw()


func _sync_actor(_skin: StringName = &"") -> void:
	var gs: GameStateStore = GameStateStore.ref
	_actor.face_variant = "arka_ref" if gs == null or gs.get_player_rig_skin() == "hero_arka_v7" else ""
	var look: CharacterAppearance = gs.visible_appearance() if gs != null else CharacterAppearance.from_config(V2ItemCatalog.preset("arka_ref"))
	if not look.same_as(_actor.current_appearance()):
		_actor.apply_appearance(look)
	_stage.render_target_update_mode = SubViewport.UPDATE_ONCE
	queue_redraw()


func _draw_actor(clip: String, frame: int, feet: Vector2, v31: bool) -> void:
	var anim: String = "combo_" + clip
	if _actor.current_anim != anim or _actor.current_dir != _dir_idx or _actor.original_v31 != v31 or _actor.current_frame_index() != frame:
		var restart: bool = _actor.original_v31 != v31
		_actor.original_v31 = v31
		_actor.position = Vector2(40, 59 if v31 or clip.begins_with("ragam_") else 60)
		_actor.play_anim(anim, _dir_idx, restart)
		_actor.seek_jurus(frame, Vector3.ZERO)
		_stage.render_target_update_mode = SubViewport.UPDATE_ONCE
	draw_texture(_stage.get_texture(), feet - _actor.position)


func set_preview(basic_id: StringName, finisher_id: StringName, mode: StringName = &"basic") -> void:
	var valid_basic: StringName = basic_id if basic_id in ComboDatabase.BASIC_STYLES else ComboDatabase.DEFAULT_BASIC
	var valid_fin: StringName = finisher_id if finisher_id in ComboDatabase.FINISHERS else ComboDatabase.DEFAULT_FINISHER
	var valid_mode: StringName = mode if mode in [&"basic", &"finisher", &"full"] else &"basic"
	if valid_basic in ComboDatabase.V31_STYLES and _basic_id not in ComboDatabase.V31_STYLES:
		_dir_idx = 6
	if valid_basic == _basic_id and valid_fin == _finisher_id and valid_mode == _mode and not _clips.is_empty():
		return
	_basic_id = valid_basic
	_finisher_id = valid_fin
	_mode = valid_mode
	_rebuild_clips()


func set_mode(mode: StringName) -> void:
	set_preview(_basic_id, _finisher_id, mode)


func get_mode() -> StringName:
	return _mode


func cycle_direction() -> int:
	var idx: int = DIR_CYCLE.find(_dir_idx)
	_dir_idx = DIR_CYCLE[(idx + 1) % DIR_CYCLE.size()]
	queue_redraw()
	return _dir_idx


func direction_label() -> String:
	return str(DIR_LABELS.get(_dir_idx, "TG"))


func toggle_speed() -> float:
	_speed = 0.5 if _speed > 0.75 else 1.0
	return _speed


func get_speed() -> float:
	return _speed


func restart() -> void:
	_time_ms = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if not is_visible_in_tree():
		set_process(false)
		return
	if _clips.is_empty():
		return
	var ts: float = Engine.time_scale
	var eff_dt: float = minf(delta / ts, 0.08) if (is_finite(ts) and ts > 0.001 and ts < 0.99) else minf(delta, 0.08)
	var pause_ms: float = 0.0 if _mode == &"basic" and _basic_id in ComboDatabase.V31_STYLES else LOOP_PAUSE_MS
	_time_ms = fmod(_time_ms + eff_dt * 1000.0 * _speed, _total_ms + pause_ms)
	queue_redraw()


func _rebuild_clips() -> void:
	_clips.clear()
	_total_ms = 0.0
	var rules_d: Dictionary = RULES.data as Dictionary
	var tracks_d: Dictionary = TRACKS.data as Dictionary
	var dasar_d: Dictionary = rules_d["dasar"] as Dictionary
	var pam_d: Dictionary = rules_d["pamungkas"] as Dictionary

	var entries: Array[Dictionary] = []
	if _mode == &"basic" or _mode == &"full":
		var base_list: Array = dasar_d.get(String(_basic_id), []) as Array
		for idx: int in base_list.size():
			var m: Dictionary = base_list[idx] as Dictionary
			entries.append({"rule": m, "klip": String(m["klip"]), "is_finisher": false, "step": idx})
	if _mode == &"finisher" or _mode == &"full":
		var fin_m: Dictionary = pam_d.get(String(_finisher_id), {}) as Dictionary
		if not fin_m.is_empty():
			entries.append({"rule": fin_m, "klip": String(_finisher_id), "is_finisher": true, "step": 3})

	for idx: int in entries.size():
		var e: Dictionary = entries[idx]
		var q: Dictionary = e["rule"] as Dictionary
		var klip: String = str(e["klip"])
		if not q.has("mulai") and not q.has("waktu") and not tracks_d.has(klip):
			continue
		var frames: Array[int] = []
		if q.has("mulai"):
			frames.assign(range(int(q.mulai), int(q.mulai) + int(q.lanjut)))
		elif q.has("pose"):
			var poses: Array = q["pose"] as Array
			for p: Variant in poses:
				frames.append(int(p))
		else:
			var dir0: Array = (tracks_d[klip] as Array)[0] as Array
			for j: int in dir0.size():
				frames.append(j)
		if frames.is_empty():
			continue
		var ms_per_frame: float = float(q.get("ms", 24.0))
		var is_last: bool = idx == entries.size() - 1
		var step_frames: float = float(frames.size()) if is_last else float(q.get("lanjut", frames.size()))
		var start_ms: float = _total_ms
		_total_ms += float(q.waktu[int(step_frames)]) if q.has("waktu") else step_frames * ms_per_frame
		_clips.append({
			"rule": q,
			"klip": klip,
			"element": ComboDatabase.element_atlas(klip, not e.is_finisher),
			"frames": frames,
			"ms": ms_per_frame,
			"start": start_ms,
			"end": _total_ms,
			"is_finisher": bool(e["is_finisher"]),
			"step": int(e["step"]),
		})
	_total_ms = maxf(_total_ms, 1.0)
	_time_ms = 0.0
	queue_redraw()


static func _load_atlas(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	# Satu atlas VFX tombak bisa 30 MB. Delapan atlas cukup untuk satu rantai penuh.
	if _tex_cache.size() >= TEX_CACHE_MAX:
		_tex_cache.erase(_tex_cache.keys()[0])
	if not ResourceLoader.exists(path):
		_tex_cache[path] = null
		return null
	var tex: Texture2D = ResourceLoader.load(path) as Texture2D
	_tex_cache[path] = tex
	return tex


func _sample_pos(clip: Dictionary, pos_f: float, dir_i: int) -> Vector3:
	var q: Dictionary = clip["rule"] as Dictionary
	var frames: Array[int] = clip["frames"] as Array[int]
	var max_i: int = frames.size() - 1
	var i0: int = clampi(int(floorf(pos_f)), 0, max_i)
	var i1: int = clampi(i0 + 1, 0, max_i)
	var frac: float = clampf(pos_f - float(i0), 0.0, 1.0)
	var p0: Vector3 = _point_at(q, clip["klip"] as String, frames, i0, dir_i)
	var p1: Vector3 = _point_at(q, clip["klip"] as String, frames, i1, dir_i)
	var prev: Vector3 = _point_at(q, clip.klip, frames, maxi(0, i0 - 1), dir_i)
	var next: Vector3 = _point_at(q, clip.klip, frames, mini(max_i, i1 + 1), dir_i)
	return Mesin.lintasan(prev, p0, p1, next, frac)


func _point_at(q: Dictionary, klip: String, frames: Array[int], idx: int, dir_i: int) -> Vector3:
	if q.has("pose"):
		var ang: float = float(dir_i) * PI * 0.25
		var fx: float = -sin(ang)
		var fy: float = cos(ang)
		var maju_arr: Array = q["maju"] as Array
		var m: float = float(maju_arr[clampi(idx, 0, maju_arr.size() - 1)])
		var h: float = 0.0
		if q.has("tinggi"):
			var t_arr: Array = q["tinggi"] as Array
			h = float(t_arr[clampi(idx, 0, t_arr.size() - 1)])
		return Vector3(m * fx, m * fy, h)
	var tracks_d: Dictionary = TRACKS.data as Dictionary
	var dir_arr: Array = (tracks_d[klip] as Array)[dir_i] as Array
	var xyz: Array = dir_arr[clampi(frames[idx], 0, dir_arr.size() - 1)] as Array
	return Vector3(float(xyz[0]), float(xyz[1]), float(xyz[2]))


## Latar rumput asli Desa Lumina + semak, bunga dan jalur tanah. `scroll` mengikuti geser kamera.
func _draw_ground(stage_c: Vector2, scroll: Vector2 = Vector2.ZERO) -> void:
	draw_texture_rect_region(GND_VILLAGE, Rect2(Vector2.ZERO, size), Rect2(Vector2(64.0, 64.0) - scroll, size))
	draw_texture_rect(BUSH_GREEN, Rect2(Vector2(-10.0, -8.0), Vector2(36.0, 21.0)), false)
	draw_texture_rect(BUSH_FLOWER, Rect2(Vector2(size.x - 30.0, -6.0), Vector2(36.0, 22.0)), false)
	draw_texture_rect(CLOVER_TEX, Rect2(Vector2(10.0, size.y - 18.0), Vector2(22.0, 12.0)), false)
	draw_texture_rect(CLOVER_TEX, Rect2(Vector2(size.x - 32.0, size.y - 16.0), Vector2(20.0, 11.0)), false)
	_draw_ellipse(stage_c, size.x * 0.38, size.y * 0.16, Color(0.72, 0.59, 0.41, 0.34))


func _draw_nature_stage(stage_c: Vector2, elapsed_hit: float, shift: Vector2 = Vector2.ZERO) -> void:
	_draw_ground(stage_c)
	# Mob sasaran Ember Slime tepat di jangkauan serang depan Arka (sesuai arah hadap _dir_idx)
	var dir_v: Vector2 = DIR_VECS.get(_dir_idx, Vector2(1.0, 0.0)) as Vector2
	var base_slime: Vector2 = stage_c + dir_v * 13.0
	base_slime.x = clampf(base_slime.x, 16.0, size.x - 16.0)
	base_slime.y = clampf(base_slime.y, 26.0, size.y - 8.0)
	var slime_pos: Vector2 = base_slime + shift
	if elapsed_hit >= 0.0 and elapsed_hit < 220.0:
		slime_pos += (dir_v * sin((elapsed_hit / 220.0) * PI) * 9.0).round()
	_draw_slime(slime_pos, 0.0, elapsed_hit, dir_v)


## Sasaran di titik lantai `pos`. Kilau, pose meringis dan percikan dimulai tepat saat `elapsed_hit` = 0.
func _draw_slime(pos: Vector2, hop: float, elapsed_hit: float, push: Vector2) -> void:
	var hit_now: bool = elapsed_hit >= 0.0 and elapsed_hit < 220.0
	_draw_ellipse(pos + Vector2(0.0, 1.0), 7.5, 2.5, COL_SHADOW)
	var body: Vector2 = pos - Vector2(0.0, roundf(hop))
	var s_frame: int = 1 if hit_now else (int(floorf(_time_ms / 160.0)) % 4)
	var s_row: int = 8 if hit_now else 0
	var s_src := Rect2(Vector2(float(s_frame) * SLIME_CELL.x, float(s_row) * SLIME_CELL.y), SLIME_CELL)
	var s_mod: Color = Color(1.65, 1.5, 1.45, 1.0) if hit_now else Color.WHITE
	draw_texture_rect_region(SLIME_TEX, Rect2(body - Vector2(12.0, 21.0), SLIME_CELL), s_src, s_mod)
	if not hit_now or elapsed_hit >= SPARK_MS:
		return
	# Bintang kontak + serpihan piksel yang menyembur searah dorongan.
	var u: float = elapsed_hit / SPARK_MS
	var c: Vector2 = (body - Vector2(0.0, 10.0)).round()
	var arm: float = roundf(lerpf(6.0, 1.0, u))
	var hot := Color(1.0, 0.94, 0.72, 0.95)
	draw_rect(Rect2(c - Vector2(arm, 0.0), Vector2(arm * 2.0 + 1.0, 1.0)), hot)
	draw_rect(Rect2(c - Vector2(0.0, arm), Vector2(1.0, arm * 2.0 + 1.0)), hot)
	draw_rect(Rect2(c - Vector2.ONE, Vector2(3.0, 3.0)), Color.WHITE)
	for k: int in 5:
		var a: float = push.angle() + (float(k) - 2.0) * 0.48
		var p: Vector2 = (c + Vector2.from_angle(a) * lerpf(4.0, 15.0 - absf(float(k) - 2.0) * 2.0, u)).round()
		draw_rect(Rect2(p, Vector2.ONE * (2.0 if u < 0.5 else 1.0)), Color.WHITE if k % 2 == 0 else hot)


func _clip_index(t: float) -> int:
	for i: int in _clips.size():
		if t < float(_clips[i]["end"]):
			return i
	return _clips.size() - 1


func _is_ragam(ci: int) -> bool:
	return ci >= 0 and ci < _clips.size() and (_clips[ci]["rule"] as Dictionary).has("waktu")


## Posisi pecahan bingkai klip pada jam pratinjau `t`, dihitung seperti MesinKombo.majukan().
func _phase_at(ci: int, t: float) -> float:
	var clip: Dictionary = _clips[ci]
	var q: Dictionary = clip["rule"] as Dictionary
	var jam: float = t - float(clip["start"])
	return Mesin.fase(q["waktu"] as Array, jam) if q.has("waktu") else maxf(0.0, jam / float(clip["ms"]))


func _hit_ms(ci: int) -> float:
	var clip: Dictionary = _clips[ci]
	var q: Dictionary = clip["rule"] as Dictionary
	var kena: int = int(q.get("kena", 0))
	return float(clip["start"]) + (float((q["waktu"] as Array)[kena]) if q.has("waktu") else float(kena) * float(clip["ms"]))


## Perpindahan lantai yang sudah ditempuh ketukan sebelum `ci`.
func _travel_before(ci: int) -> Vector2:
	var acc := Vector2.ZERO
	for j: int in ci:
		var clip: Dictionary = _clips[j]
		var q: Dictionary = clip["rule"] as Dictionary
		if q.has("mulai"):
			continue # Pose terakhir sudah kembali ke titik awal.
		var last: float = float(q.get("lanjut", (clip["frames"] as Array).size() - 1))
		var r: Vector3 = _sample_pos(clip, last, _dir_idx)
		acc += Vector2(r.x, r.y)
	return acc


func _facing() -> Vector2:
	return Vector2.DOWN.rotated(float(_dir_idx) * PI * 0.25)


## Titik lantai sasaran klip ragam di ruang gerak Arka. `side` -1 adalah sasaran belakang untuk jurus area.
func _ragam_target(ci: int, side: float = 1.0) -> Vector2:
	var clip: Dictionary = _clips[ci]
	var q: Dictionary = clip["rule"] as Dictionary
	var hit: Vector3 = _sample_pos(clip, float(q["kena"]), _dir_idx)
	var reach: float = float(RAGAM_REACH.get(str(clip["klip"]).get_slice("_", 1), 38.0))
	if side < 0.0:
		reach *= 0.8
	var offset: Vector2 = _facing() * reach * side
	offset.y *= REACH_SQUASH if offset.y > 0.0 else REACH_SQUASH_UP
	return _travel_before(ci) + Vector2(hit.x, hit.y) + offset


## Titik ruang gerak yang jatuh di tengah panggung: antara Arka dan sasaran, lebih dekat ke Arka untuk jurus area.
func _ragam_camera(ci: int) -> Vector2:
	var root: Vector2 = _travel_before(ci)
	var weight: float = 0.5 if float((_clips[ci]["rule"] as Dictionary).get("radius", 0.0)) <= 0.0 else 0.25
	return root.lerp(_ragam_target(ci), weight)


func _stage_center() -> Vector2:
	return Vector2(floorf(size.x * 0.5), floorf(size.y * 0.72))


## Titik lantai Arka di layar sebelum geser sambungan dan ruang kepala.
func _feet_on_stage(ci: int, phase: float) -> Vector2:
	var local: Vector3 = _sample_pos(_clips[ci], phase, _dir_idx)
	var world: Vector2 = _travel_before(ci) + Vector2(local.x, local.y)
	var c: Vector2 = _stage_center()
	if _is_ragam(ci):
		return c + world - _ragam_camera(ci)
	world = world.round()
	return c + Vector2(roundf(world.x * 0.16), clampf(roundf(world.y * 0.10), -3.0, 3.0))


## Kamera meluncur ke bingkai klip berikutnya agar Arka tidak melompat di batas ketukan.
func _pan_shift(ci: int, t: float) -> Vector2:
	if ci == 0 or not (_is_ragam(ci) or _is_ragam(ci - 1)) or (_clips[ci - 1]["rule"] as Dictionary).has("mulai"):
		return Vector2.ZERO
	var u: float = 1.0 - smoothstep(0.0, PAN_MS, t - float(_clips[ci]["start"]))
	var prev_q: Dictionary = _clips[ci - 1]["rule"] as Dictionary
	var prev_end: float = float(prev_q.get("lanjut", (_clips[ci - 1]["frames"] as Array).size() - 1))
	return (_feet_on_stage(ci - 1, prev_end) - _feet_on_stage(ci, 0.0)) * u


func _slime_on_stage(ci: int) -> Vector2:
	if _is_ragam(ci):
		return _stage_center() + _ragam_target(ci) - _ragam_camera(ci)
	return _stage_center() + (DIR_VECS[_dir_idx] as Vector2) * 13.0


## Sasaran ikut meluncur bila rantai mencampur gaya ragam dengan gaya lama yang jaraknya lebih rapat.
func _slime_shift(ci: int, t: float) -> Vector2:
	if ci == 0 or _is_ragam(ci) == _is_ragam(ci - 1) or _pan_shift(ci, float(_clips[ci]["start"])) == Vector2.ZERO:
		return Vector2.ZERO
	return (_slime_on_stage(ci - 1) - _slime_on_stage(ci)) * (1.0 - smoothstep(0.0, PAN_MS, t - float(_clips[ci]["start"])))


## Panggung 1:1 untuk gaya ragam. Jam, bingkai, maju, tinggi dan atlas sama dengan MesinKombo di game.
func _draw_ragam(ci: int, t: float) -> void:
	var clip: Dictionary = _clips[ci]
	var q: Dictionary = clip["rule"] as Dictionary
	var klip: String = str(clip["klip"])
	var phase: float = _phase_at(ci, t)
	var n: int = (clip["frames"] as Array[int])[clampi(int(phase), 0, (clip["frames"] as Array).size() - 1)]
	var local: Vector3 = _sample_pos(clip, phase, _dir_idx)
	var lift: float = roundf(local.z)
	var dir_v: Vector2 = _facing()

	# `origin` memetakan ruang gerak ke layar. Turunkan panggung bila lompatan melewati bingkai atas.
	var origin: Vector2 = _stage_center() - _ragam_camera(ci) + _pan_shift(ci, t)
	var root := Vector2(local.x, local.y) + _travel_before(ci)
	origin.y += maxf(0.0, lift + CHAR_HEADROOM - (origin.y + root.y))
	var feet: Vector2 = (origin + root).round()
	var only_ragam: bool = _is_ragam(0) and _is_ragam(_clips.size() - 1)
	var scroll: Vector2 = (origin - _stage_center()).round() if only_ragam else Vector2.ZERO
	_draw_ground(_stage_center() + scroll, scroll)

	# Benturan terakhir tetap berjalan melewati batas ketukan dan jeda putar ulang.
	var hit_i: int = -1
	for j: int in _clips.size():
		if _is_ragam(j) and _time_ms >= _hit_ms(j):
			hit_i = j
	var since: float = _time_ms - _hit_ms(hit_i) if hit_i >= 0 else -1.0
	var knock: float = clampf(since / KNOCK_MS, 0.0, 1.0)
	var bounce: float = sin(knock * PI)
	var front: Vector2 = _ragam_target(maxi(hit_i, 0) if hit_i >= 0 or _is_ragam(0) else ci)
	if hit_i >= 0 and _is_ragam(hit_i + 1):
		front = front.lerp(_ragam_target(hit_i + 1), smoothstep(0.0, 1.0, knock))
	elif hit_i < 0 and ci > 0:
		front += _slime_shift(ci, t) - _pan_shift(ci, t)
	front = (origin + front + dir_v * bounce * KNOCK_PX).round()

	var area: float = float(q.get("radius", 0.0))
	var ring_t: float = _time_ms - _hit_ms(ci)
	if area > 0.0 and ring_t >= 0.0:
		# Titik pusat tetap di lantai tempat benturan, sama seperti cincin di game.
		var at: Vector3 = _sample_pos(clip, float(q["kena"]), _dir_idx)
		var center: Vector2 = (origin + _travel_before(ci) + Vector2(at.x, at.y)).round()
		_draw_area_ring(center, area, ring_t, Color(str(q.get("warna", "ffe68b"))))

	_draw_ellipse(feet, maxf(4.0, 10.0 - lift * 0.18), 3.0, COL_SHADOW)
	var has_back_slime: bool = area > 0.0
	var back_pos: Vector2 = Vector2.ZERO
	var back_wait: bool = false
	if has_back_slime:
		# Sasaran kedua meluncur masuk dari belakang agar jangkauan area terlihat.
		var entry: float = 1.0 - smoothstep(0.0, 200.0, t - float(clip["start"])) if ci > 0 else 0.0
		var hit_back: float = bounce if hit_i == ci else 0.0
		back_pos = (origin + _ragam_target(ci, -1.0) - dir_v * (hit_back * KNOCK_PX + entry * 50.0)).round()
		back_wait = hit_i != ci
	if front.y <= feet.y:
		_draw_target_at(front, dir_v, false, bounce, since)
	if has_back_slime and back_pos.y <= feet.y:
		_draw_target_at(back_pos, -dir_v, back_wait, bounce, since)

	# Titik pasang sama dengan JurusVfxBack/Front pada ModularCharacterV2 (_vfx_local).
	var anchor: Vector2 = feet - Vector2(0.0, lift)
	var frame_cnt: int = (clip["frames"] as Array).size()
	var elem_str: String = str(clip["element"])
	_draw_vfx(elem_str + "_belakang.png", anchor, n, frame_cnt)
	_draw_actor(klip, n, anchor, false)
	_draw_vfx(elem_str + "_depan.png", anchor, n, frame_cnt)
	if front.y > feet.y:
		_draw_target_at(front, dir_v, false, bounce, since)
	if has_back_slime and back_pos.y > feet.y:
		_draw_target_at(back_pos, -dir_v, back_wait, bounce, since)


func _draw_target_at(pos: Vector2, push: Vector2, waiting: bool, bounce: float, since: float) -> void:
	_draw_slime(pos, 0.0 if waiting else bounce * 5.0, -1.0 if waiting else since, push)


func _draw_vfx(path: String, anchor: Vector2, frame: int, count: int) -> void:
	var tex: Texture2D = _load_atlas(path)
	if tex == null:
		return
	var cell: Vector2 = tex.get_size() / Vector2(float(count), 8.0)
	var at: Vector2 = anchor + Vector2(52.0, 48.0) - ComboDatabase.ELEMENT_ORIGIN - cell * 0.5
	draw_texture_rect_region(tex, Rect2(at, cell), Rect2(Vector2(frame, _dir_idx) * cell, cell))


## Cincin membesar sampai radius hitbox sebenarnya, lalu memudar sebentar agar luasnya terbaca.
func _draw_area_ring(center: Vector2, radius: float, elapsed: float, col: Color) -> void:
	var u: float = elapsed / RING_MS
	var fade: float = clampf(1.0 - (elapsed - RING_MS) / 140.0, 0.0, 1.0)
	if fade <= 0.0:
		return
	var r: float = maxf(4.0, radius * lerpf(0.22, 1.0, 1.0 - pow(1.0 - minf(u, 1.0), 2.2)))
	_draw_ellipse(center, r, r * RING_SQUASH, Color(col, 0.20 * fade))
	_draw_ellipse_outline(center, r, r * RING_SQUASH, Color(Color.WHITE if u < 0.16 else col, 0.95 * fade))
	if u < 0.42 and r > 5.0:
		_draw_ellipse_outline(center, r - 3.0, (r - 3.0) * RING_SQUASH, Color(col.lightened(0.35), 0.8))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), COL_BG, true)
	if _clips.is_empty():
		_draw_nature_stage(Vector2(floorf(size.x * 0.5), floorf(size.y * 0.72)), -1.0)
		draw_rect(Rect2(Vector2(0.5, 0.5), size - Vector2.ONE), COL_BORDER, false, 1.0)
		return

	var t: float = minf(_time_ms, _total_ms - 0.01)
	var ci: int = _clip_index(t)
	if _is_ragam(ci):
		_draw_ragam(ci, t)
		_draw_frame(ci)
		return
	var clip: Dictionary = _clips[ci]
	var q: Dictionary = clip["rule"] as Dictionary
	var klip: String = str(clip["klip"])
	var frames: Array[int] = clip["frames"] as Array[int]
	var p_f: float = _phase_at(ci, t)
	var f_idx: int = clampi(int(floorf(p_f)), 0, frames.size() - 1)
	var n: int = frames[f_idx]
	if q.has("mulai"):
		_draw_v31(klip, n, p_f - f_idx, clip.element)
		return

	var local_pos: Vector3 = _sample_pos(clip, p_f, _dir_idx)
	var tracks_d: Dictionary = TRACKS.data as Dictionary
	var root_xyz: Array = ((tracks_d[klip] as Array)[_dir_idx] as Array)[n] as Array
	var ax: float = float(root_xyz[0])
	var ay: float = float(root_xyz[1])
	var az: float = float(root_xyz[2])
	var shift: Vector2 = _pan_shift(ci, t).round()
	var feet: Vector2 = _feet_on_stage(ci, p_f) + shift
	var cx: float = feet.x
	# Ikuti lompatan tinggi agar kepala dan ayunan atas tetap masuk bingkai.
	var floor_y: float = floorf(size.y * 0.72)
	var base_y: float = feet.y
	var headroom: float = 54.0 if klip == "pendekar" else 48.0
	var cy: float = maxf(base_y, headroom + roundf(local_pos.z))
	var h: float = cy - roundf(local_pos.z)

	# Jam mentah membuat reaksi sasaran tuntas selama jeda putar ulang.
	var elapsed_hit: float = _time_ms - _hit_ms(ci)
	# Latar alam asli Desa Lumina + mob sasaran Ember Slime
	var stage_c := Vector2(floorf(size.x * 0.5), floor_y + cy - base_y)
	_draw_nature_stage(stage_c, elapsed_hit, _slime_shift(ci, t))

	# Bayangan lantai
	var sh_rx: float = maxf(4.0, 10.0 - local_pos.z * 0.18)
	_draw_ellipse(Vector2(cx, cy), sh_rx, 3.0, COL_SHADOW)

	# Cincin AoE saat momen benturan
	var aoe_r: float = float(q.get("radius", 0.0))
	if aoe_r > 0.0 and elapsed_hit >= 0.0 and elapsed_hit < 340.0:
		var col: Color = Color(str(q.get("warna", "ffe68b")))
		var fade: float = minf(1.0, (340.0 - elapsed_hit) / 140.0)
		var fill_c: Color = Color(col.r, col.g, col.b, 0.16 * fade)
		var rim_c: Color = Color(col.r, col.g, col.b, 0.90 * fade)
		var scaled_r: float = minf(aoe_r * 0.85, size.x * 0.44)
		_draw_ellipse(Vector2(cx, cy), scaled_r, scaled_r * 0.62, fill_c)
		_draw_ellipse_outline(Vector2(cx, cy), scaled_r, scaled_r * 0.62, rim_c)

	# VFX belakang -> Karakter -> VFX depan
	var fx_pos: Vector2 = Vector2(roundf(cx - ax) - 52.0, roundf(h - ay + az) - 73.0)
	var cell: Vector2 = FX_CELL
	var fx_src := Rect2(Vector2(n, _dir_idx) * cell, cell)
	var fx_base: String = clip["element"]
	if fx_base.is_empty():
		fx_base = V3_DIR + "arka_" + klip
	else:
		fx_pos = Vector2(cx, h) - cell * 0.5 - Vector2(0, 16)
	var back_tex: Texture2D = _load_atlas(fx_base + "_belakang.png")
	if back_tex != null:
		draw_texture_rect_region(back_tex, Rect2(fx_pos, cell), fx_src)

	_draw_actor(klip, n, Vector2(cx, h), false)

	var front_tex: Texture2D = _load_atlas(fx_base + "_depan.png")
	if front_tex != null:
		draw_texture_rect_region(front_tex, Rect2(fx_pos, cell), fx_src)

	_draw_frame(ci)


func _draw_frame(ci: int) -> void:
	# Indikator langkah (titik bawah kiri)
	var dot_y: float = size.y - 6.0
	var dot_x: float = 7.0
	for i: int in _clips.size():
		var is_fin: bool = bool(_clips[i]["is_finisher"])
		var is_now: bool = i == ci
		var dc: Color = (COL_DOT_FIN if is_fin else COL_DOT_ON) if is_now else COL_DOT_IDLE
		var r_dot: float = 2.6 if is_now else 1.8
		draw_circle(Vector2(dot_x + float(i) * 8.0, dot_y), r_dot, dc)

	# Bingkai ganda tinta arang + garis emas dalam
	draw_rect(Rect2(Vector2(1.5, 1.5), size - Vector2(3.0, 3.0)), COL_INNER_RIM, false, 1.0)
	draw_rect(Rect2(Vector2(0.5, 0.5), size - Vector2.ONE), COL_BORDER, false, 1.0)


## Komposisi piksel asli 104 × 96 dari pembanding V3.1.
func _draw_v31(clip: String, frame: int, frac: float, element: String) -> void:
	var origin: Vector2 = ((size - FX_CELL) * 0.5).floor()
	var track: Array = ComboDatabase.V31_TRACKS.data[clip][_dir_idx]
	var pos: Vector3 = Mesin.posisi_v31(track, frame + frac).round()
	var feet: Vector2 = origin + Vector2(52 + pos.x, 73 + pos.y)
	var height: float = pos.z
	var radius: float = roundf(11.0 - height * 0.24)
	draw_texture(V31_ARENA, origin)
	for j: int in range(-3, 4):
		var half: float = roundf(radius * sqrt(1.0 - float(j * j) / 11.0))
		draw_rect(Rect2(feet + Vector2(-half, j), Vector2(2 * half + 1, 1)), Color(0.047, 0.102, 0.161, 0.53 - height * 0.011))
	var cell := Vector2(frame, _dir_idx)
	var region := Rect2(cell * FX_CELL, FX_CELL)
	var anchor: Vector2 = feet - Vector2(0, pos.z)
	var path: String = V3_DIR + "arka_" + clip if element.is_empty() else element
	var fx_pos: Vector2 = origin if element.is_empty() else anchor - ComboDatabase.ELEMENT_ORIGIN
	var back_tex: Texture2D = _load_atlas(path + "_belakang.png")
	if back_tex != null:
		draw_texture_rect_region(back_tex, Rect2(fx_pos, FX_CELL), region)
	_draw_actor(clip, frame, anchor, true)
	var front_tex: Texture2D = _load_atlas(path + "_depan.png")
	if front_tex != null:
		draw_texture_rect_region(front_tex, Rect2(fx_pos, FX_CELL), region)


func _draw_ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	_ensure_unit_circles()
	if _ellipse_pts.size() != ELLIPSE_SEG:
		_ellipse_pts.resize(ELLIPSE_SEG)
	for i: int in ELLIPSE_SEG:
		var u: Vector2 = _ellipse_unit[i]
		_ellipse_pts[i] = Vector2(center.x + u.x * rx, center.y + u.y * ry)
	draw_colored_polygon(_ellipse_pts, color)


func _draw_ellipse_outline(center: Vector2, rx: float, ry: float, color: Color) -> void:
	_ensure_unit_circles()
	if _outline_pts.size() != OUTLINE_SEG + 1:
		_outline_pts.resize(OUTLINE_SEG + 1)
	for i: int in OUTLINE_SEG + 1:
		var u: Vector2 = _outline_unit[i]
		_outline_pts[i] = Vector2(center.x + u.x * rx, center.y + u.y * ry)
	draw_polyline(_outline_pts, color, 1.2, false)

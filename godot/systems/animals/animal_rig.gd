class_name AnimalRig
extends Node2D
## Rig 8-arah terstruktur untuk 5 satwa liar Legenda Lumina (deer, rabbit, squirrel, duck, owl).
## Struktur node jelas:
##   AnimalRig (origin = titik pijakan kaki di tanah)
##   ├── Shadow (Polygon2D elips lembut sesuai rig.json, mengecil saat melompat)
##   ├── BodyPivot (Node2D berporos di tanah)
##   │   └── Sprite (Sprite2D region-clipped Nearest dari atlas 8-arah)
##   └── DustFx (CPUParticles2D kepulan debu halus saat berlari panik)

const ANGLE_DIRS: Array[String] = ["E", "SE", "S", "SW", "W", "NW", "N", "NE"]
const AIRBORNE_SPECIES: Array[String] = ["rabbit", "squirrel", "owl"]
const PHASE_ROLLOVER_SECONDS: float = 3600.0


class AnimalHeartFx extends Node2D:
	var hearts: Array[Dictionary] = []

	func burst(base_y: float) -> void:
		hearts.clear()
		var offsets: Array[Vector2] = [Vector2(0.0, base_y), Vector2(-6.0, base_y + 3.0), Vector2(6.0, base_y + 2.0)]
		for i: int in offsets.size():
			hearts.append({
				"pos": offsets[i],
				"vx": float(i - 1) * 5.0,
				"vy": -15.0 - float(i) * 3.0,
				"t": 0.0,
				"dur": 1.05 + float(i) * 0.12,
				"delay": float(i) * 0.09,
			})
		visible = true
		set_process(true)
		queue_redraw()

	func _ready() -> void:
		z_index = 18
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		visible = false
		set_process(false)

	func _process(delta: float) -> void:
		if not is_finite(delta) or delta <= 0.0:
			return
		var alive: bool = false
		for h: Dictionary in hearts:
			var dt: float = float(h["t"]) + delta
			h["t"] = dt
			if dt < float(h["dur"]) + float(h["delay"]):
				alive = true
		if not alive:
			hearts.clear()
			visible = false
			set_process(false)
		queue_redraw()

	func _draw() -> void:
		for h: Dictionary in hearts:
			var t: float = float(h["t"]) - float(h["delay"])
			var dur: float = float(h["dur"])
			if t < 0.0 or t >= dur:
				continue
			var p: float = t / dur
			var orig: Vector2 = h["pos"] as Vector2
			var px: float = roundf(orig.x + float(h["vx"]) * t + sin(t * 7.0) * 1.2)
			var py: float = roundf(orig.y + float(h["vy"]) * t)
			var alpha: float = clampf((1.0 - p) * 1.45, 0.0, 1.0)
			var out_c: Color = Color(0.28, 0.08, 0.12, alpha)
			var fill_c: Color = Color(0.96, 0.30, 0.40, alpha)
			var hi_c: Color = Color(1.0, 0.72, 0.76, alpha)
			# Hati pixel-art 7x6 px berbingkai tipis
			draw_rect(Rect2(px - 2.0, py - 2.0, 2.0, 1.0), out_c)
			draw_rect(Rect2(px + 1.0, py - 2.0, 2.0, 1.0), out_c)
			draw_rect(Rect2(px - 3.0, py - 1.0, 7.0, 2.0), out_c)
			draw_rect(Rect2(px - 2.0, py + 1.0, 5.0, 1.0), out_c)
			draw_rect(Rect2(px - 1.0, py + 2.0, 3.0, 1.0), out_c)
			draw_rect(Rect2(px, py + 3.0, 1.0, 1.0), out_c)
			draw_rect(Rect2(px - 2.0, py - 1.0, 2.0, 2.0), fill_c)
			draw_rect(Rect2(px + 1.0, py - 1.0, 2.0, 2.0), fill_c)
			draw_rect(Rect2(px - 1.0, py, 3.0, 1.0), fill_c)
			draw_rect(Rect2(px - 1.0, py + 1.0, 3.0, 1.0), fill_c)
			draw_rect(Rect2(px, py + 2.0, 1.0, 1.0), fill_c)
			draw_rect(Rect2(px - 2.0, py - 1.0, 1.0, 1.0), hi_c)


static var _cache: Dictionary = {}

@export_enum("rabbit", "squirrel", "duck", "owl", "deer") var species: String = "rabbit"

var _shadow: Polygon2D = null
var _body_pivot: Node2D = null
var _sprite: Sprite2D = null
var _dust_fx: CPUParticles2D = null
var _heart_fx: AnimalHeartFx = null
var _hop_tween: Tween = null

var _meta: Dictionary = {}
var _tex: Texture2D = null
var _cell: int = 32
var _ground_y: int = 29
var _dir_code: String = "S"
var _anim_name: String = "idle"
var _speed_mult: float = 1.0
var _frame_idx: int = 0
var _frame_accum: float = 0.0
var _phase_clock: float = 0.0
var _ready_done: bool = false


func _ready() -> void:
	_build_nodes()
	_ready_done = true
	set_species(species)


func _exit_tree() -> void:
	if _hop_tween != null and _hop_tween.is_valid():
		_hop_tween.kill()
	_hop_tween = null


func _build_nodes() -> void:
	if _shadow != null:
		return
	_shadow = Polygon2D.new()
	_shadow.name = "Shadow"
	_shadow.z_index = -1
	_shadow.color = Color(0.05, 0.04, 0.03, 0.28)
	add_child(_shadow)

	_body_pivot = Node2D.new()
	_body_pivot.name = "BodyPivot"
	add_child(_body_pivot)

	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.region_filter_clip_enabled = true
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_body_pivot.add_child(_sprite)

	_dust_fx = CPUParticles2D.new()
	_dust_fx.name = "DustFx"
	_dust_fx.z_index = -1
	_dust_fx.one_shot = true
	_dust_fx.explosiveness = 0.85
	_dust_fx.emitting = false
	_dust_fx.amount = 5
	_dust_fx.lifetime = 0.34
	_dust_fx.direction = Vector2(0.0, -1.0)
	_dust_fx.spread = 55.0
	_dust_fx.gravity = Vector2(0.0, 18.0)
	_dust_fx.initial_velocity_min = 10.0
	_dust_fx.initial_velocity_max = 22.0
	_dust_fx.scale_amount_min = 1.5
	_dust_fx.scale_amount_max = 2.6
	_dust_fx.color = Color(0.88, 0.84, 0.74, 0.65)
	add_child(_dust_fx)

	_heart_fx = AnimalHeartFx.new()
	_heart_fx.name = "HeartFx"
	add_child(_heart_fx)


func set_species(sp: String) -> void:
	species = sp
	if not _ready_done:
		return
	var bundle: Dictionary = _load_species_bundle(sp)
	if bundle.is_empty():
		return
	_tex = bundle.get("texture") as Texture2D
	_meta = bundle.get("meta") as Dictionary
	_cell = int(_meta.get("cell", 32))
	_ground_y = int(_meta.get("ground_y", 29))

	if _sprite != null and _tex != null:
		_sprite.texture = _tex
		_sprite.offset = Vector2(-float(_cell) * 0.5, -float(_ground_y))

	_rebuild_shadow(float(_meta.get("shadow_rx", 7.0)), float(_meta.get("shadow_ry", 2.8)))
	_anim_name = "idle"
	_frame_idx = 0
	_frame_accum = 0.0
	_apply_region()


func _rebuild_shadow(rx: float, ry: float) -> void:
	if _shadow == null:
		return
	var pts: PackedVector2Array = PackedVector2Array()
	var steps: int = 16
	for i: int in steps:
		var ang: float = (float(i) / float(steps)) * TAU
		pts.append(Vector2(cos(ang) * rx, sin(ang) * ry))
	_shadow.polygon = pts


func face(dir: Vector2) -> void:
	if dir.length_squared() < 0.0001:
		return
	var idx: int = posmod(int(roundf(dir.angle() / (PI * 0.25))), 8)
	var code: String = ANGLE_DIRS[idx]
	if code != _dir_code:
		_dir_code = code
		_apply_region()


func face_code(code: String) -> void:
	if code.is_empty():
		return
	_dir_code = code
	_apply_region()


func has_anim(anim_name: String) -> bool:
	var anims: Dictionary = _meta.get("animations", {}) as Dictionary
	return anims.has(anim_name)


func play(anim_name: String, speed_mult: float = 1.0) -> void:
	var target: String = anim_name if has_anim(anim_name) else "idle"
	_speed_mult = maxf(0.1, speed_mult)
	if target != _anim_name:
		_anim_name = target
		_frame_idx = 0
		_frame_accum = 0.0
		_apply_region()


func set_frame_direct(frame_idx: int) -> void:
	var count: int = _current_frame_count()
	_frame_idx = posmod(frame_idx, maxi(1, count))
	_apply_region()


func emit_flee_dust() -> void:
	if _dust_fx != null and DisplayServer.get_name() != "headless":
		_dust_fx.restart()
		_dust_fx.emitting = true


func play_pet_happy() -> void:
	if _heart_fx != null:
		var top_y: float = -24.0 if species == "deer" else -15.0
		_heart_fx.burst(top_y)
	if _body_pivot != null and is_inside_tree():
		if _hop_tween != null and _hop_tween.is_valid():
			_hop_tween.kill()
		_body_pivot.position = Vector2.ZERO
		_body_pivot.scale = Vector2.ONE
		_hop_tween = create_tween()
		_hop_tween.set_ignore_time_scale(true)
		_hop_tween.tween_property(_body_pivot, "scale", Vector2(1.16, 0.86), 0.07)
		_hop_tween.parallel().tween_property(_body_pivot, "position:y", -5.0, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_hop_tween.tween_property(_body_pivot, "scale", Vector2(0.92, 1.12), 0.08)
		_hop_tween.tween_property(_body_pivot, "position:y", 0.0, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_hop_tween.parallel().tween_property(_body_pivot, "scale", Vector2.ONE, 0.09)


func get_walk_speed() -> float:
	return float(_meta.get("walk_speed", 30.0))


func get_flee_speed() -> float:
	return float(_meta.get("flee_speed", 58.0))


func get_dir_code() -> String:
	return _dir_code


func get_anim_name() -> String:
	return _anim_name


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_phase_clock = fmod(_phase_clock + delta, PHASE_ROLLOVER_SECONDS)
	if _tex == null or _meta.is_empty():
		return
	var anims: Dictionary = _meta.get("animations", {}) as Dictionary
	var info: Dictionary = anims.get(_anim_name, {}) as Dictionary
	var fps: float = float(info.get("fps", 4.0)) * _speed_mult
	if not is_finite(fps) or fps <= 0.0:
		return
	var count: int = maxi(1, int(info.get("frames", 4)))
	_frame_accum = fmod(_frame_accum + delta * fps, PHASE_ROLLOVER_SECONDS)
	if _frame_accum >= 1.0:
		var steps: int = int(floorf(_frame_accum))
		_frame_accum -= float(steps)
		_frame_idx = (_frame_idx + steps) % count
		_apply_region()


func _current_frame_count() -> int:
	var anims: Dictionary = _meta.get("animations", {}) as Dictionary
	var info: Dictionary = anims.get(_anim_name, {}) as Dictionary
	return maxi(1, int(info.get("frames", 4)))


func _apply_region() -> void:
	if _sprite == null or _meta.is_empty():
		return
	var rows: Dictionary = _meta.get("rows", {}) as Dictionary
	var key: String = "%s_%s" % [_dir_code, _anim_name]
	if not rows.has(key):
		key = "%s_idle" % _dir_code
	var row: int = int(rows.get(key, 0))
	_sprite.region_rect = Rect2(
		float(_frame_idx * _cell),
		float(row * _cell),
		float(_cell),
		float(_cell)
	)
	# Kecilkan bayangan sedikit pada puncak lompatan / kepakan (kelinci, tupai, burung hantu)
	if _shadow != null:
		var airborne: bool = _anim_name == "walk" and AIRBORNE_SPECIES.has(species) and (_frame_idx == 1 or _frame_idx == 2)
		var sc: float = 0.78 if (_frame_idx == 2 and airborne) else (0.88 if airborne else 1.0)
		_shadow.scale = Vector2(sc, sc)


static func _load_species_bundle(sp: String) -> Dictionary:
	if _cache.has(sp):
		return _cache[sp] as Dictionary
	var base: String = "res://assets/rig/animals/%s" % sp
	var sheet_path: String = "%s/sheet.png" % base
	var json_path: String = "%s/rig.json" % base
	if not ResourceLoader.exists(sheet_path) or not FileAccess.file_exists(json_path):
		return {}
	var tex: Texture2D = ResourceLoader.load(sheet_path) as Texture2D
	var raw_txt: String = FileAccess.get_file_as_string(json_path)
	var parsed: Variant = JSON.parse_string(raw_txt)
	if tex == null or not (parsed is Dictionary):
		return {}
	var bundle: Dictionary = {"texture": tex, "meta": parsed as Dictionary}
	_cache[sp] = bundle
	return bundle

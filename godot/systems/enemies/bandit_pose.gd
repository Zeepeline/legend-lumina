extends Sprite2D
## Pose tambahan bandit di atas PixelKitRig: lari sambil menoleh dan berlutut menyerah.
## Juga menjalankan akhir pertarungannya: berlutut lalu pergi. Tidak ada bandit yang mati.

const FOLDER: String = "res://assets/rig/bandit_poses/"
const CELL: int = 88
const KNEEL_SEC: float = 2.4
const HOLD_MAX: float = 45.0
const RUN_SEC: float = 2.8
const RUN_SPEED: float = 104.0
const FADE_SEC: float = 0.4

var mode: StringName = &""
var hold: Callable = Callable() # selama mengembalikan true, bandit tetap berlutut

var _rig: PixelKitRig = null
var _host: EnemyBase = null
var _use_v2: bool = false
var _ending: StringName = &""
var _t: float = 0.0
var _clock: float = 0.0
var _turn: float = 0.0
var _way: Vector2 = Vector2.ZERO


static func has_atlas(rig: PixelKitRig) -> bool:
	if rig == null:
		return false
	if rig.use_v2_visual:
		return true
	return ResourceLoader.exists(FOLDER + rig.skin + ".png")


func setup(host: EnemyBase, rig: PixelKitRig) -> void:
	_host = host
	_rig = rig
	_use_v2 = rig != null and rig.use_v2_visual
	if _use_v2:
		texture = null
	else:
		var tex_path: String = FOLDER + rig.skin + ".png"
		texture = ResourceLoader.load(tex_path) as Texture2D if ResourceLoader.exists(tex_path) else null
	centered = false
	region_enabled = true
	region_filter_clip_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	position = Vector2(-44, -44)
	visible = false


func _v2_clip_for_mode(target_mode: StringName) -> String:
	if _rig == null or not is_instance_valid(_rig):
		return ""
	match target_mode:
		&"kneel":
			if _rig.has_action("pray"):
				return "pray"
			if _rig.has_action("sit_idle"):
				return "sit_idle"
			return "idle"
		&"run":
			return "run" if _rig.has_action("run") else "walk"
		_:
			return ""


func set_mode(next: StringName) -> void:
	if next == mode:
		return
	var prev_mode: StringName = mode
	mode = next
	_clock = 0.0
	if _rig == null or not is_instance_valid(_rig):
		visible = false
		return
	if _use_v2:
		visible = false
		if mode != &"":
			if _host != null and is_instance_valid(_host):
				_host.cancel_v2_idle_personality()
			_rig.v2_work_tool = ""
			_rig.playback_speed = 1.0
			_refresh_v2()
		elif prev_mode != &"":
			var in_idle: bool = _host == null or not is_instance_valid(_host) or _host.state_machine == null or _host.state_machine.is_in(&"Idle")
			var playing_idle_v2: bool = _host != null and is_instance_valid(_host) and _host.is_playing_v2_idle_clip()
			if in_idle and not playing_idle_v2:
				_rig.v2_work_tool = ""
				_rig.playback_speed = 1.0
				_rig.play("idle")
		return
	visible = mode != &""
	var body: Sprite2D = _rig.get("_sprite") as Sprite2D
	var weapon: Sprite2D = _rig.get("_weapon_sprite") as Sprite2D
	if body != null and is_instance_valid(body):
		body.visible = not visible
		if visible:
			material = body.material
	if visible:
		if weapon != null and is_instance_valid(weapon):
			weapon.visible = false
		_refresh()


## `how`: &"kneel" berlutut dulu, &"flee" langsung kabur.
func finish(how: StringName, hold_while: Callable = Callable()) -> void:
	_ending = how
	hold = hold_while
	_t = 0.0
	if how == &"flee":
		_start_run()
	else:
		set_mode(&"kneel")


func is_kneeling() -> bool:
	return _ending == &"kneel"


func _start_run() -> void:
	_ending = &"flee"
	_t = 0.0
	if _host == null or not is_instance_valid(_host):
		return
	# Bisa menabrak dinding, tetapi tidak menghalangi siapa pun.
	_host.collision_layer = 0
	_host.collision_mask = 137
	if _host.body_shape != null:
		_host.body_shape.set_deferred("disabled", false)
	set_mode(&"run")


func _physics_process(delta: float) -> void:
	if _host == null or not is_instance_valid(_host) or _rig == null or not is_instance_valid(_rig):
		return
	_clock += delta
	if _ending == &"":
		if mode == &"":
			return
		# Pastikan pose sementara tidak pernah menimpa animasi saat musuh sudah kembali Idle.
		if _host.state_machine != null and _host.state_machine.is_in(&"Idle"):
			set_mode(&"")
			return
		if _use_v2:
			_refresh_v2()
		else:
			_refresh()
		return
	if _use_v2:
		_refresh_v2()
	elif mode != &"":
		_refresh()
	_t += delta
	if _ending == &"kneel":
		var waiting: bool = _t < HOLD_MAX and hold.is_valid() and bool(hold.call())
		if _t >= KNEEL_SEC and not waiting:
			_start_run()
		return
	_run_away(delta)


func _run_away(delta: float) -> void:
	_turn -= delta
	if _turn <= 0.0:
		_turn = 0.12
		var player: Node2D = _host.find_player()
		var away: Vector2 = (_host.global_position - player.global_position).normalized() if player != null else -_host.facing
		_way = _host.steer_direction(away, 0.12, Vector2.ZERO, 0.0, 0.0)
		if _way == Vector2.ZERO:
			_way = away
	_host.face_toward(_way)
	_host.velocity = _way * RUN_SPEED
	_host.move_and_slide()
	if _t > RUN_SEC - FADE_SEC:
		_host.modulate.a = clampf((RUN_SEC - _t) / FADE_SEC, 0.0, 1.0)
	if _t >= RUN_SEC:
		_host.queue_free()


func _refresh_v2() -> void:
	var clip: String = _v2_clip_for_mode(mode)
	if clip.is_empty():
		return
	if _rig.current_action != clip:
		_rig.play(clip)


func _refresh() -> void:
	if _use_v2:
		_refresh_v2()
		return
	var row: int = maxi(0, PixelKitRig.DIRS.find(_rig.current_dir))
	var column: int = 8 + int(_clock * 2.5) % 2 if mode == &"kneel" else int(_clock * 12.5) % 8
	region_rect = Rect2(column * CELL, row * CELL, CELL, CELL)

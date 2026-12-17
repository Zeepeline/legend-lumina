class_name FarmWork
extends Node2D
## Gerakan bertani MC: memakai pose rig V2 yang ada (pickup, farm_hoe, interact) plus benda di tangan.

const TEX_CAN: Texture2D = preload("res://assets/art/props/farm/farm_can.png")
const TEX_SEED: Texture2D = preload("res://assets/art/props/farm/farm_seed.png")
const TEX_WEEDS: Texture2D = preload("res://assets/art/props/farm/farm_weeds.png")
const TEX_CROPS: Texture2D = preload("res://assets/art/props/farm/farm_crops.png")
const TEX_LOG: Texture2D = preload("res://assets/art/props/farm/wood_log.png")
const SPOUT: Vector2 = Vector2(8.0, 6.0)
const POUR_TIME: float = 0.95
const WATER_A: Color = Color8(120, 196, 240)
const WATER_B: Color = Color8(200, 236, 255)
## Pekerjaan yang gerakannya diulang.
const LOOPS: Dictionary = {&"hoe": 2, &"repair": 2, &"cook": 2}
## pekerjaan -> [pose, kecepatan, frame pertama & terakhir benda terlihat di tangan]
const MOTIONS: Dictionary = {
	&"weed": ["pickup", 0.8, 3, 7],
	&"hoe": ["farm_hoe", 1.0, -1, -1],
	&"plant": ["pickup", 0.8, 1, 3],
	&"water": ["interact", 1.0, 1, 4],
	&"harvest": ["pickup", 0.8, 3, 7],
	&"wood": ["pickup", 0.8, 3, 7],
	&"feed": ["pickup", 0.8, 1, 3],
	&"gather": ["pickup", 0.8, -1, -1],
	&"repair": ["hammer", 1.0, -1, -1],
	&"cook": ["interact", 0.8, -1, -1],
}

const WORK_CLIPS: Dictionary = {
	&"hoe": "kerja2_cangkul", &"plant": "kerja2_tanam", &"water": "kerja_siram",
	&"harvest": "kerja2_panen", &"cook": "kerja2_masak", &"gather": "kerja_ambil",
	&"weed": "kerja_ambil", &"wood": "kerja_ambil",
}

var _visual: ModularCharacterV2 = null
var _item: Sprite2D = null
var _first_frame: int = 0
var _last_frame: int = 0
var _pouring: bool = false
var _target_splash_only: bool = false
var _clock: float = 0.0


static func is_night_or_dim() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return false
	if gs.is_dark_cave:
		return true
	return NightLightFx.night_factor(gs.world_hour) > 0.15


## Mainkan satu pekerjaan menghadap target. false bila terpotong (mis. pemain terkena pukulan).
static func perform(player: Player, action: StringName, target: Vector2, crop_frame: int) -> bool:
	var rig: PixelKitRig = player.get_pixel_rig()
	if rig == null or not player.is_inside_tree() or not MOTIONS.has(action):
		return true
	var spec: Array = MOTIONS[action] as Array
	var pose: String = str(spec[0])
	var dir: Vector2 = target - player.global_position
	if dir.length_squared() > 16.0:
		player.update_facing(dir)
	HitStop.cancel()
	player.state_machine.transition_to(&"Locked")
	rig.face_vec(player.facing)
	if rig.get_v2_visual() != null and WORK_CLIPS.has(action):
		var clip: String = WORK_CLIPS[action]
		var target_splash: FarmWork = null
		if action == &"water" and player.get_parent() != null:
			target_splash = FarmWork.new()
			target_splash._setup_target_splash(player.get_parent(), target)
		rig.playback_speed = 1.35
		rig.restart(clip)
		var seconds: float = ModularCharacterV2.Activity.duration(clip) / rig.playback_speed
		var clip_ok: bool = await _wait(player, seconds) and rig.current_action == clip
		if is_instance_valid(target_splash):
			target_splash.queue_free()
		if not clip_ok:
			return false
		rig.playback_speed = 1.0
		player.state_machine.transition_to(&"Idle")
		return true
	rig.playback_speed = float(spec[1])
	rig.restart(pose)
	var hand: FarmWork = null
	if int(spec[2]) >= 0 and rig.get_v2_visual() != null:
		hand = FarmWork.new()
		hand._setup(rig.get_v2_visual(), action, crop_frame, int(spec[2]), int(spec[3]))
	var alive: bool = true
	if action == &"water":
		alive = await _wait(player, _pose_time(pose, 0, 3))
		if alive:
			rig.playback_speed = 0.0
			if hand != null:
				hand.set_pouring(true)
			alive = await _wait(player, POUR_TIME)
			if is_instance_valid(hand):
				hand.set_pouring(false)
			if is_instance_valid(rig):
				rig.playback_speed = 1.0
		if alive:
			alive = await _wait(player, _pose_time(pose, 3, 6))
	else:
		var loops: int = int(LOOPS.get(action, 1))
		alive = await _wait(player, _pose_time(pose, 0, 99) * loops / float(spec[1]))
	if is_instance_valid(hand):
		hand.queue_free()
	if is_instance_valid(rig):
		rig.playback_speed = 1.0
	if alive:
		player.state_machine.transition_to(&"Idle")
	return alive


static func _pose_time(pose: String, from_frame: int, to_frame: int) -> float:
	var motion: GDScript = ModularCharacterV2.ActionMotion
	var total: float = 0.0
	for f: int in range(from_frame, mini(to_frame, int(motion.call("frame_count", pose)))):
		total += float(motion.call("frame_duration", pose, f))
	return total


static func _wait(player: Player, seconds: float) -> bool:
	var tree: SceneTree = player.get_tree()
	await tree.create_timer(seconds, false).timeout
	return is_instance_valid(player) and player.is_inside_tree() and player.state_machine.is_in(&"Locked")


func _sync_water_material() -> void:
	material = NightLightFx.unshaded_material() if (_pouring and is_night_or_dim()) else null


func set_pouring(on: bool) -> void:
	_pouring = on
	if _item != null and (_item.hframes * _item.vframes) > int(on):
		_item.frame = int(on)
	_sync_water_material()
	queue_redraw()


func _setup_target_splash(parent_node: Node, world_target: Vector2) -> void:
	_target_splash_only = true
	_pouring = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 6
	_sync_water_material()
	parent_node.add_child(self)
	global_position = (world_target + Vector2(-10.0, -14.0)).round()
	queue_redraw()


func _setup(visual: ModularCharacterV2, action: StringName, crop_frame: int, first: int, last: int) -> void:
	_visual = visual
	_first_frame = first
	_last_frame = last
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if _item == null:
		_item = Sprite2D.new()
	_item.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_item.use_parent_material = false
	match action:
		&"water":
			_item.texture = TEX_CAN
			_item.hframes = 2
		&"plant", &"feed":
			_item.texture = TEX_SEED
		&"wood":
			_item.texture = TEX_LOG
		&"weed":
			_item.texture = TEX_WEEDS
			_item.hframes = 3
		_:
			_item.texture = TEX_CROPS
			_item.hframes = 4
			_item.vframes = 2
			_item.frame = crop_frame
	add_child(_item)
	visual.add_child(self)
	_follow_hand()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_clock = fmod(_clock + delta, 3600.0)
	if not _target_splash_only:
		_follow_hand()
	if _pouring:
		_sync_water_material()
		queue_redraw()


func _follow_hand() -> void:
	if _visual == null:
		return
	var hand: Vector3 = _visual.right_hand_local()
	var frame_idx: int = _visual.current_frame_index()
	visible = frame_idx >= _first_frame and frame_idx <= _last_frame and is_finite(hand.x)
	if not visible:
		return
	position = Vector2(hand.x, hand.y).round()
	# Lapisan sama dengan properti rig: 5 di depan badan, -2 di belakang.
	z_index = 5 if hand.z > 0.0 else -2
	scale.x = -1.0 if _visual.current_dir in [1, 2, 3, 4] else 1.0


func _draw() -> void:
	if not _pouring:
		return
	var tick: int = int(_clock * 18.0)
	for jet: int in 5:
		for step: int in 13:
			if posmod(step + jet * 3 - tick * 2, 5) >= 3:
				continue
			var p: Vector2 = SPOUT + Vector2(jet * 0.6 + step * (0.1 + jet * 0.12), step * 0.95 + jet % 2)
			draw_rect(Rect2(p.round(), Vector2.ONE), WATER_B if (step + jet) % 3 == 0 else WATER_A)

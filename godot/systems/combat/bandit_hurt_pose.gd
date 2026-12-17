extends Sprite2D
## Pose enam fase yang disetujui; visual pemulihan boleh tuntas setelah stun berakhir.
const ATLAS: String = "res://assets/rig/bandit_melee_v7/hurt_combo.png"
const WEIGHTS: Array[float] = [0.14, 0.24, 0.20, 0.18, 0.16, 0.08]
const DURATIONS: Array[float] = [0.17, 0.25, 0.36]
var active: bool = false
var phase: int = 0
var _rig: PixelKitRig = null
var _body: Sprite2D = null
var _weapon: Sprite2D = null
var _body_was_visible: bool = true
var _weapon_was_visible: bool = false
var _stage: int = 1
var _direction: int = 0
var _elapsed: float = 0.0

func start(rig: PixelKitRig, stage: int) -> bool:
	if rig == null or rig.use_v2_visual or rig.skin != "bandit_melee_v7":
		return false
	stop()
	texture = ResourceLoader.load(ATLAS) as Texture2D
	if texture == null:
		return false
	_rig = rig
	_body = rig.get("_sprite") as Sprite2D
	_weapon = rig.get("_weapon_sprite") as Sprite2D
	_body_was_visible = _body.visible
	_weapon_was_visible = _weapon.visible
	_stage = clampi(stage, 1, 3)
	_direction = maxi(0, PixelKitRig.DIRS.find(rig.current_dir))
	_elapsed = 0.0
	phase = 0
	active = true
	centered = false
	region_enabled = true
	region_filter_clip_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	position = Vector2(-44, -44)
	material = _body.material
	visible = true
	_apply_pose()
	return true

func stop() -> void:
	if active:
		if is_instance_valid(_body):
			_body.visible = _body_was_visible
		if is_instance_valid(_weapon):
			_weapon.visible = _weapon_was_visible
	active = false
	visible = false

func _apply_pose() -> void:
	_body.visible = false
	_weapon.visible = false
	region_rect = Rect2(phase * 88, (_direction * 3 + _stage - 1) * 88, 88, 88)

func advance(delta: float) -> void:
	if not active:
		return
	if not is_instance_valid(_rig) or _rig.skin != "bandit_melee_v7" or _rig.use_v2_visual or _rig.current_action not in ["idle", "walk", "run", "hurt"]:
		stop()
		return
	_elapsed += delta
	var duration: float = DURATIONS[_stage - 1]
	if _elapsed >= duration:
		stop()
		return
	var end: float = 0.0
	for index: int in range(WEIGHTS.size()):
		end += WEIGHTS[index] * duration
		if _elapsed < end:
			phase = index
			break
	_apply_pose()

func _process(delta: float) -> void:
	advance(delta)

func _exit_tree() -> void:
	stop()

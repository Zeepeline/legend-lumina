class_name WindmillRotor
extends Sprite2D
## Rig baling-baling kincir angin Full Arsitektural (216x216 px × 24 frame, langkah 3.75°/frame).
## Memanfaatkan simetri 90° empat bilah (24 × 3.75° = 90° -> 96 langkah virtual per 360° penuh)
## sehingga putaran bilah besar 200 px tampak sangat halus tanpa gerigi rotasi piksel.

const BLADES_ROT_TEX: Texture2D = preload("res://assets/art/buildings/sp_b_blades_rot.png")
const DEFAULT_ROTOR_POS: Vector2 = Vector2(15.0, -164.0)
const FRAME_COUNT: int = 24
const VIRTUAL_FULL_STEPS: int = 96
const BASE_FPS: float = 13.5
const BASE_ANGULAR_SPEED: float = (BASE_FPS / float(VIRTUAL_FULL_STEPS)) * TAU
const LOW_QUALITY_FRAME_STEP: float = 0.08
const GUST_TIME_ROLLOVER: float = 3600.0

var _angle: float = 0.0
var _gust_t: float = 0.0
var _low_step_accum: float = 0.0
var _phase: float = 0.0
var _frame_idx: int = 0
var _high_quality: bool = true
var _on_screen: bool = true
var _ready_done: bool = false
var _vis_notifier: VisibleOnScreenNotifier2D = null


func _init() -> void:
	position = DEFAULT_ROTOR_POS


func _enter_tree() -> void:
	if _ready_done:
		_connect_signals()


func _ready() -> void:
	name = "WindmillRotor"
	texture = BLADES_ROT_TEX
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hframes = FRAME_COUNT
	vframes = 1
	centered = true
	z_as_relative = true
	z_index = 2
	_phase = fmod(absf(global_position.x * 0.07 + global_position.y * 0.05), TAU)
	_angle = fmod(_phase, TAU)
	_frame_idx = posmod(int(floorf((_angle / TAU) * float(VIRTUAL_FULL_STEPS))), FRAME_COUNT)
	frame = _frame_idx
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-120.0, -120.0, 240.0, 240.0)
	add_child(_vis_notifier)
	_on_screen = _vis_notifier.is_on_screen()
	_connect_signals()
	set_process(_on_screen)
	_ready_done = true


func _exit_tree() -> void:
	if _vis_notifier != null and is_instance_valid(_vis_notifier):
		if _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.disconnect(_on_screen_entered)
		if _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.disconnect(_on_screen_exited)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _connect_signals() -> void:
	if _vis_notifier != null and is_instance_valid(_vis_notifier):
		if not _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.connect(_on_screen_entered)
		if not _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.connect(_on_screen_exited)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)


func _on_screen_entered() -> void:
	_on_screen = true
	set_process(true)


func _on_screen_exited() -> void:
	_on_screen = false
	set_process(false)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_low_step_accum = 0.0


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_gust_t = fmod(_gust_t + delta, GUST_TIME_ROLLOVER)
	var gust: float = 1.0 + 0.14 * sin(_gust_t * 0.7 + _phase)
	var speed: float = BASE_ANGULAR_SPEED * gust
	_angle = fmod(_angle + speed * delta, TAU)
	if _angle < 0.0:
		_angle += TAU
	if not _high_quality:
		_low_step_accum += delta
		if _low_step_accum < LOW_QUALITY_FRAME_STEP:
			return
		_low_step_accum = 0.0
	var next_idx: int = posmod(int(floorf((_angle / TAU) * float(VIRTUAL_FULL_STEPS))), FRAME_COUNT)
	if next_idx != _frame_idx:
		_frame_idx = next_idx
		frame = _frame_idx

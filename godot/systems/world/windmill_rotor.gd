class_name WindmillRotor
extends Sprite2D
## Rig baling-baling kincir angin Full Arsitektural (216x216 px × 24 frame, langkah 3.75°/frame).
## Memanfaatkan simetri 90° empat bilah (24 × 3.75° = 90° -> 96 langkah virtual per 360° penuh)
## sehingga putaran bilah besar 200 px tampak sangat halus tanpa gerigi rotasi piksel.

const BLADES_ROT_TEX: Texture2D = preload("res://assets/art/buildings/sp_b_blades_rot.png")
const FRAME_COUNT: int = 24
const BASE_FPS: float = 13.5

var _accum: float = 0.0
var _phase: float = 0.0
var _frame_idx: int = 0


func _ready() -> void:
	name = "WindmillRotor"
	texture = BLADES_ROT_TEX
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hframes = FRAME_COUNT
	vframes = 1
	centered = true
	z_index = 2
	_phase = fmod(absf(global_position.x * 0.07 + global_position.y * 0.05), TAU)
	_frame_idx = posmod(int(_phase * 4.0), FRAME_COUNT)
	frame = _frame_idx
	var vis: VisibleOnScreenNotifier2D = VisibleOnScreenNotifier2D.new()
	vis.name = "VisibilityNotifier"
	vis.rect = Rect2(-120.0, -120.0, 240.0, 240.0)
	vis.screen_entered.connect(func() -> void: set_process(true))
	vis.screen_exited.connect(func() -> void: set_process(false))
	add_child(vis)
	set_process(vis.is_on_screen())


func _process(delta: float) -> void:
	# Ayunan hembusan angin lembut agar rotasi kincir raksasa terasa bernyawa
	var gust: float = 1.0 + 0.14 * sin(float(Time.get_ticks_msec()) * 0.0007 + _phase)
	_accum += delta * BASE_FPS * gust
	if _accum >= 1.0:
		var steps: int = int(floorf(_accum))
		_accum -= float(steps)
		_frame_idx = (_frame_idx + steps) % FRAME_COUNT
		frame = _frame_idx

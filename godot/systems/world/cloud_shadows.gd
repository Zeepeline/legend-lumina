class_name CloudShadows
extends Node2D
## Bayangan awan yang berjalan pelan di atas peta luar (gaya pixel art).
## Menutupi area kamera saja; pola noise di shader memakai koordinat dunia sehingga bayangan
## tetap "menempel" ke dunia saat kamera bergerak. Dimatikan di interior/gua, saat hujan/salju,
## dan memudar menjelang malam.

const SHADER: Shader = preload("res://systems/world/cloud_shadows.gdshader")
const MARGIN: float = 32.0
const BASE_INTENSITY: float = 0.40
const FADE_SPEED: float = 0.6

var _rect: ColorRect = null
var _mat: ShaderMaterial = null
var _time: float = 0.0
var _level: float = 0.0


func _ready() -> void:
	name = "CloudShadows"
	z_index = 60
	z_as_relative = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_rect = ColorRect.new()
	_rect.name = "Shadow"
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.color = Color.WHITE
	_rect.material = _mat
	add_child(_rect)
	_level = _target_level()
	_mat.set_shader_parameter(&"intensity", BASE_INTENSITY * _level)


func _process(delta: float) -> void:
	_time += delta
	_level = move_toward(_level, _target_level(), FADE_SPEED * delta)
	visible = _level > 0.001
	if not visible:
		return
	var vp: Viewport = get_viewport()
	var inv: Transform2D = vp.get_canvas_transform().affine_inverse()
	var vis: Rect2 = vp.get_visible_rect()
	var tl: Vector2 = inv * vis.position
	var br: Vector2 = inv * vis.end
	var r: Rect2 = Rect2(tl, br - tl).abs().grow(MARGIN)
	_rect.position = r.position - global_position
	_rect.size = r.size
	_mat.set_shader_parameter(&"time_s", _time)
	_mat.set_shader_parameter(&"intensity", BASE_INTENSITY * _level)


## 1 = penuh, 0 = mati. Bergantung pada lokasi, cuaca, dan jam.
func _target_level() -> float:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.is_indoor or gs.is_dark_cave:
		return 0.0
	if WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode != &"clear":
		return 0.0
	return _daylight(gs.world_hour)


## Penuh 07:00–17:00, memudar ke 0 pada 05:00 dan 19:00.
static func _daylight(hour: float) -> float:
	if hour >= 7.0 and hour <= 17.0:
		return 1.0
	if hour > 5.0 and hour < 7.0:
		return (hour - 5.0) / 2.0
	if hour > 17.0 and hour < 19.0:
		return (19.0 - hour) / 2.0
	return 0.0

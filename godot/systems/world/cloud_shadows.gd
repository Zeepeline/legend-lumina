class_name CloudShadows
extends Node2D
## Bayangan awan yang berjalan pelan di atas peta luar (gaya pixel art).
## Menutupi area kamera saja; memakai tekstur FastNoiseLite seamless (2 lookup per piksel — ringan di Android)
## pada koordinat dunia sehingga bayangan tetap "menempel" ke dunia saat kamera bergerak.

const SHADER: Shader = preload("res://systems/world/cloud_shadows.gdshader")
const MARGIN: float = 32.0
const BASE_INTENSITY: float = 0.30
const FADE_SPEED: float = 0.6

static var _noise_tex: Texture2D = null

var _rect: ColorRect = null
var _mat: ShaderMaterial = null
var _time: float = 0.0
var _level: float = 0.0


static func _shared_noise_texture() -> Texture2D:
	if _noise_tex == null:
		var fn: FastNoiseLite = FastNoiseLite.new()
		fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		fn.seed = 4072
		fn.frequency = 0.022
		fn.fractal_type = FastNoiseLite.FRACTAL_FBM
		fn.fractal_octaves = 3
		fn.fractal_lacunarity = 2.0
		fn.fractal_gain = 0.5
		var img: Image = fn.get_seamless_image(128, 128, false, false, 0.18)
		_noise_tex = ImageTexture.create_from_image(img)
	return _noise_tex


func _ready() -> void:
	name = "CloudShadows"
	z_index = 60
	z_as_relative = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.set_shader_parameter(&"noise_tex", _shared_noise_texture())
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
## Saat hujan mulai turun (0..0.38), awan mendung sedikit menebal sebelum melunak menjadi mendung rata.
func _target_level() -> float:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.is_indoor or gs.is_dark_cave:
		return 0.0
	var day_k: float = _daylight(gs.world_hour)
	if WeatherOverlay.ref != null:
		var snow_w: float = WeatherOverlay.ref.get_snow_intensity()
		if snow_w > 0.01:
			return day_k * maxf(0.0, 1.0 - snow_w)
		var rain_w: float = WeatherOverlay.ref.get_rain_intensity()
		if rain_w > 0.005:
			var gather_boost: float = sin(clampf(rain_w / 0.45, 0.0, 1.0) * PI) * 0.35
			var rain_mult: float = clampf(1.0 + gather_boost - rain_w * 0.72, 0.28, 1.35)
			return day_k * rain_mult
	return day_k


## Penuh 07:00–17:00, memudar ke 0 pada 05:00 dan 19:00.
static func _daylight(hour: float) -> float:
	if hour >= 7.0 and hour <= 17.0:
		return 1.0
	if hour > 5.0 and hour < 7.0:
		return (hour - 5.0) / 2.0
	if hour > 17.0 and hour < 19.0:
		return (19.0 - hour) / 2.0
	return 0.0

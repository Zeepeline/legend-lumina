extends SceneTree
## Probe visual bangunan kota baru tanpa membuka Godot GUI.

const SHOTS: Array[Dictionary] = [
	{"id": "kpasar_full", "path": "res://maps/kpasar.tscn", "pos": Vector2(800.0, 600.0), "zoom": 0.375},
	{"id": "kpasar_center", "path": "res://maps/kpasar.tscn", "pos": Vector2(800.0, 620.0)},
	{"id": "kpasar_north", "path": "res://maps/kpasar.tscn", "pos": Vector2(800.0, 278.0)},
	{"id": "kpasar_south", "path": "res://maps/kpasar.tscn", "pos": Vector2(800.0, 1000.0)},
	{"id": "kpasar_block_nw", "path": "res://maps/kpasar.tscn", "pos": Vector2(390.0, 320.0)},
	{"id": "kpasar_block_ne", "path": "res://maps/kpasar.tscn", "pos": Vector2(1210.0, 320.0)},
	{"id": "kpasar_block_sw", "path": "res://maps/kpasar.tscn", "pos": Vector2(390.0, 1010.0)},
	{"id": "kpasar_block_se", "path": "res://maps/kpasar.tscn", "pos": Vector2(1210.0, 1010.0)},
	{"id": "kakademi_main", "path": "res://maps/kakademi.tscn", "pos": Vector2(704.0, 345.0)},
	{"id": "kakademi_court", "path": "res://maps/kakademi.tscn", "pos": Vector2(704.0, 620.0)},
	{"id": "kgate_west", "path": "res://maps/kgate.tscn", "pos": Vector2(920.0, 480.0)},
	{"id": "kgate_east", "path": "res://maps/kgate.tscn", "pos": Vector2(1600.0, 460.0)},
	{"id": "kpermukiman", "path": "res://maps/kpermukiman.tscn", "pos": Vector2(700.0, 760.0)},
	{"id": "kbawah", "path": "res://maps/kbawah.tscn", "pos": Vector2(685.0, 430.0)},
]

var _shot_index: int = 0
var _wait_frames: int = 0
var _map: Node2D = null
var _camera: Camera2D = null


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/gt/city_assets")
	_camera = Camera2D.new()
	_camera.enabled = true
	root.add_child(_camera)


func _process(_delta: float) -> bool:
	if _shot_index >= SHOTS.size():
		return true
	if _map == null:
		var shot: Dictionary = SHOTS[_shot_index]
		var packed: PackedScene = ResourceLoader.load(str(shot["path"])) as PackedScene
		if packed == null:
			_shot_index += 1
			return false
		_map = packed.instantiate() as Node2D
		root.add_child(_map)
		_camera.global_position = shot["pos"] as Vector2
		var zoom_value: float = float(shot.get("zoom", 1.0))
		_camera.zoom = Vector2(zoom_value, zoom_value)
		_camera.reset_smoothing()
		_wait_frames = 12
		return false
	if _wait_frames > 0:
		_wait_frames -= 1
		return false

	RenderingServer.force_draw(false)
	var viewport_texture: ViewportTexture = root.get_viewport().get_texture()
	if viewport_texture == null:
		push_error("Probe kota membutuhkan renderer non-dummy")
		return true
	var image: Image = viewport_texture.get_image()
	if image == null:
		push_error("Probe kota gagal mengambil gambar viewport")
		return true
	var shot_id: String = str(SHOTS[_shot_index]["id"])
	image.save_png("/tmp/gt/city_assets/%s.png" % shot_id)
	_map.queue_free()
	_map = null
	_shot_index += 1
	_wait_frames = 2
	return false

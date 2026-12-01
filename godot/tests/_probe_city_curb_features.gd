extends SceneTree
## Probe visual sintetis area penghapus dan curb manual tanpa mengubah scene sumber.

const OUTPUT_PATH: String = "/tmp/gt/city_assets/curb_features.png"
const CURB_SCRIPT: Script = preload("res://systems/world/city_curb_layer.gd")

var _camera: Camera2D = null
var _wait_frames: int = 16


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT_PATH.get_base_dir())
	var background: Polygon2D = Polygon2D.new()
	background.polygon = PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(480.0, 0.0), Vector2(480.0, 270.0), Vector2(0.0, 270.0),
	])
	background.color = Color("8d887e")
	root.add_child(background)
	var road: Polygon2D = Polygon2D.new()
	road.polygon = PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(480.0, 0.0), Vector2(480.0, 135.0), Vector2(0.0, 135.0),
	])
	road.color = Color("d9d3c5")
	root.add_child(road)

	var curb: Node2D = Node2D.new()
	curb.set_script(CURB_SCRIPT)
	curb.set("curb_segments", PackedVector2Array([Vector2(40.0, 135.0), Vector2(440.0, 135.0)]))
	curb.set("eraser_center", Vector2(240.0, 135.0))
	curb.set("eraser_size", Vector2(64.0, 32.0))
	curb.call("add_eraser_area")
	curb.set("manual_start", Vector2(176.0, 190.0))
	curb.set("manual_end", Vector2(304.0, 190.0))
	curb.call("add_manual_curb")
	root.add_child(curb)

	_camera = Camera2D.new()
	_camera.enabled = true
	_camera.global_position = Vector2(240.0, 135.0)
	root.add_child(_camera)
	_camera.reset_smoothing()


func _process(_delta: float) -> bool:
	if _wait_frames > 0:
		_wait_frames -= 1
		return false
	RenderingServer.force_draw(false)
	var image: Image = root.get_viewport().get_texture().get_image()
	if image == null:
		push_error("Probe curb gagal mengambil viewport")
		return true
	image.save_png(OUTPUT_PATH)
	return true

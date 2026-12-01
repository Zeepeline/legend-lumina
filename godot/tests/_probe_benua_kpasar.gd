extends SceneTree
## Probe KPasar melalui jalur gameplay BenuaWorld, bukan instansiasi map standalone.

const OUTPUT_PATH: String = "/tmp/gt/city_assets/kpasar_benua_gameplay.png"

var _world: BenuaWorld = null
var _camera: Camera2D = null
var _wait_frames: int = 18


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT_PATH.get_base_dir())
	_world = BenuaWorld.new()
	root.add_child(_world)
	_world.start_at(&"kpasar", &"default")
	_report_ground_layers()

	var region_rect: Rect2i = WorldLayout.get_rect(&"kpasar")
	_camera = Camera2D.new()
	_camera.enabled = true
	_camera.global_position = Vector2(region_rect.position) + Vector2(800.0, 600.0)
	_camera.zoom = Vector2(0.375, 0.375)
	root.add_child(_camera)
	_camera.reset_smoothing()


func _report_ground_layers() -> void:
	var chunks: Node = _world.get_node_or_null("Chunks")
	if chunks == null:
		return
	for chunk: Node in chunks.get_children():
		if StringName(str(chunk.get_meta("region_id", ""))) != &"kpasar":
			continue
		var child_names: PackedStringArray = PackedStringArray()
		for child: Node in chunk.get_children():
			child_names.append(str(child.name))
		print_rich("[color=yellow]KPasar children=%s[/color]" % ",".join(child_names))
		for layer_name: String in ["GroundDirt", "GroundGrass", "GroundSprite", "GroundWater"]:
			var item: CanvasItem = chunk.get_node_or_null(layer_name) as CanvasItem
			if item != null:
				print_rich("[color=cyan]%s z=%d visible=%s[/color]" % [layer_name, item.z_index, item.visible])
		var ground_sprite: Sprite2D = chunk.get_node_or_null("GroundSprite") as Sprite2D
		if ground_sprite != null and ground_sprite.texture != null:
			var ground_image: Image = ground_sprite.texture.get_image()
			var center_color: Color = ground_image.get_pixel(800, 620)
			print_rich("[color=cyan]GroundSprite center=%s[/color]" % center_color.to_html(false))


func _process(_delta: float) -> bool:
	if _wait_frames > 0:
		_wait_frames -= 1
		return false

	RenderingServer.force_draw(false)
	var viewport_texture: ViewportTexture = root.get_viewport().get_texture()
	if viewport_texture == null:
		push_error("Probe BenuaWorld membutuhkan renderer non-dummy")
		return true
	var image: Image = viewport_texture.get_image()
	if image == null:
		push_error("Probe BenuaWorld gagal mengambil gambar viewport")
		return true
	image.save_png(OUTPUT_PATH)
	return true

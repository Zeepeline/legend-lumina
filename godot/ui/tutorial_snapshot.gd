extends Control
## Cuplikan viewport; cadangan menampilkan TileMap Lumina dan pemain modular V2.
const Source: GDScript = preload("res://ui/tutorial_scene_source.gd")
const BERRY: Texture2D = preload("res://assets/art/nature/bush_berry.png")
const SCROLL: Texture2D = preload("res://assets/art/ui/ic_scroll.png")
var capture: Texture2D = null
var lesson_id: StringName = &"move"
var _fallback: Node2D = null
var _icon: TextureRect = null
var _bracket: Control = null
var _hero_region: Rect2 = Rect2()
var _defer_fallback: bool = false

class Bracket extends Control:
	func _draw() -> void:
		var center: Vector2 = size * Vector2(0.52, 0.53)
		var gold: Color = Color("f5d782")
		for side: float in [-1.0, 1.0]:
			var x: float = center.x + side * 19
			draw_line(Vector2(x, center.y - 22), Vector2(x, center.y - 15), gold, 1.0)
			draw_line(Vector2(x, center.y - 22), Vector2(x - side * 6, center.y - 22), gold, 1.0)
			draw_line(Vector2(x, center.y + 21), Vector2(x, center.y + 14), gold, 1.0)
			draw_line(Vector2(x, center.y + 21), Vector2(x - side * 6, center.y + 21), gold, 1.0)

func _enter_tree() -> void:
	if _bracket != null and not resized.is_connected(_layout):
		resized.connect(_layout)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon = TextureRect.new()
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.z_index = 12
	add_child(_icon)
	_bracket = Bracket.new()
	_bracket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bracket.z_index = 20
	add_child(_bracket)
	if not resized.is_connected(_layout):
		resized.connect(_layout)
	_sync_icon()
	_layout()


func _exit_tree() -> void:
	if resized.is_connected(_layout):
		resized.disconnect(_layout)
	_free_fallback()


func _free_fallback() -> void:
	if _fallback != null:
		if is_instance_valid(_fallback):
			if _fallback.get_parent() == self:
				remove_child(_fallback)
			_fallback.queue_free()
		_fallback = null


func _sync_icon() -> void:
	if _icon == null:
		return
	_icon.visible = (capture == null and not _defer_fallback) and lesson_id in [&"interact", &"inventory", &"map"]
	_icon.texture = BERRY if lesson_id == &"interact" else SCROLL


func configure(id: StringName, screenshot: Texture2D, defer_fallback: bool = false) -> void:
	lesson_id = id
	capture = screenshot
	_defer_fallback = defer_fallback and capture == null
	if capture != null:
		_free_fallback()
	elif not _defer_fallback:
		if _fallback == null or not is_instance_valid(_fallback):
			_fallback = Source.create()
			add_child(_fallback)
		_fallback.visible = true
		if GameStateStore.ref != null:
			var hero: PixelKitRig = _fallback.get_node_or_null(^"CurrentHero") as PixelKitRig
			if hero != null:
				hero.set_appearance(GameStateStore.ref.visible_appearance())
	_sync_icon()
	_layout()
	_update_hero_region()
	queue_redraw()


func _update_hero_region() -> void:
	var eff_size: Vector2 = size
	if eff_size.x < 1.0 or eff_size.y < 1.0:
		eff_size = custom_minimum_size if (custom_minimum_size.x >= 1.0 and custom_minimum_size.y >= 1.0) else Source.PATCH.size
	if capture != null and capture.get_width() > 0 and capture.get_height() > 0:
		var factor_cap: float = minf(eff_size.x / float(capture.get_width()), eff_size.y / float(capture.get_height()))
		var fitted: Vector2 = capture.get_size() * factor_cap
		var cap_origin: Vector2 = (eff_size - fitted) * 0.5
		var box_size: Vector2 = Vector2(32.0, 44.0) * factor_cap
		_hero_region = Rect2(cap_origin + fitted * 0.5 - box_size * 0.5, box_size)
	elif _fallback != null and is_instance_valid(_fallback):
		var factor_fb: float = minf(eff_size.x / Source.PATCH.size.x, eff_size.y / Source.PATCH.size.y)
		var fb_pos: Vector2 = (eff_size - Source.PATCH.size * factor_fb) * 0.5 - Source.PATCH.position * factor_fb
		_hero_region = Rect2(
			fb_pos + (Source.HERO_POINT - Vector2(16.0, 40.0)) * factor_fb,
			Vector2(32.0, 44.0) * factor_fb
		)
	else:
		_hero_region = Rect2()


func _layout() -> void:
	if size.x < 1.0 or size.y < 1.0:
		_update_hero_region()
		return
	var factor: float = minf(size.x / Source.PATCH.size.x, size.y / Source.PATCH.size.y)
	if _fallback != null and is_instance_valid(_fallback):
		_fallback.scale = Vector2.ONE * factor
		_fallback.position = (size - Source.PATCH.size * factor) * 0.5 - Source.PATCH.position * factor
	if _icon != null:
		_icon.position = (size * Vector2(0.72, 0.44)).floor()
		_icon.size = Vector2(28.0, 28.0)
	if _bracket != null:
		_bracket.size = size
		_bracket.queue_redraw()
	_update_hero_region()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("26372d"))
	if capture != null and size.x > 0 and size.y > 0:
		var factor: float = minf(size.x / capture.get_width(), size.y / capture.get_height())
		var fitted: Vector2 = capture.get_size() * factor
		draw_texture_rect(capture, Rect2((size - fitted) * 0.5, fitted), false)

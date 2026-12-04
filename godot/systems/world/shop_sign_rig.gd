class_name ShopSignRig
extends Node2D
## Papan toko gantung berengsel 2-lapis (dudukan kayu dinding tetap + papan berayun pendulum lembut).
## Memakai shear halus pada poros rantai agar garis kayu piksel tetap tajam tanpa staircasing rotasi.

const SIGNS: Dictionary = {
	&"inn": {
		"bracket": preload("res://assets/art/props/shop_signs/sp_sign_inn_bracket.png"),
		"board": preload("res://assets/art/props/shop_signs/sp_sign_inn_board.png"),
		"mount": Vector2(14.0, 20.0),
		"pivot": Vector2(35.0, 22.0),
	},
	&"blacksmith": {
		"bracket": preload("res://assets/art/props/shop_signs/sp_sign_blacksmith_bracket.png"),
		"board": preload("res://assets/art/props/shop_signs/sp_sign_blacksmith_board.png"),
		"mount": Vector2(14.0, 22.0),
		"pivot": Vector2(35.0, 24.0),
	},
	&"food": {
		"bracket": preload("res://assets/art/props/shop_signs/sp_sign_food_bracket.png"),
		"board": preload("res://assets/art/props/shop_signs/sp_sign_food_board.png"),
		"mount": Vector2(14.0, 17.0),
		"pivot": Vector2(35.0, 19.0),
	},
	&"general": {
		"bracket": preload("res://assets/art/props/shop_signs/sp_sign_general_bracket.png"),
		"board": preload("res://assets/art/props/shop_signs/sp_sign_general_board.png"),
		"mount": Vector2(14.0, 17.0),
		"pivot": Vector2(35.0, 19.0),
	},
}

var _sign_id: StringName = &"inn"
var _face_left: bool = false
var _phase: float = 0.0
var _time: float = 0.0
var _pivot: Node2D = null
var _board: Sprite2D = null
var _high_quality: bool = true
var _on_screen: bool = true
var _vis_notifier: VisibleOnScreenNotifier2D = null


func configure(sign_id: StringName, face_left: bool = false, phase_offset: float = 0.0) -> void:
	_sign_id = sign_id if SIGNS.has(sign_id) else &"inn"
	_face_left = face_left
	_phase = phase_offset


func _ready() -> void:
	name = "ShopSignRig"
	z_index = 2
	var cfg: Dictionary = SIGNS.get(_sign_id, SIGNS[&"inn"]) as Dictionary
	var mount: Vector2 = cfg["mount"] as Vector2
	var piv: Vector2 = cfg["pivot"] as Vector2

	var root_flip: Node2D = Node2D.new()
	root_flip.name = "FlipRoot"
	root_flip.scale.x = -1.0 if _face_left else 1.0
	add_child(root_flip)

	_pivot = Node2D.new()
	_pivot.name = "HingePivot"
	_pivot.position = piv - mount
	root_flip.add_child(_pivot)

	_board = Sprite2D.new()
	_board.name = "SignBoard"
	_board.texture = cfg["board"] as Texture2D
	_board.centered = false
	_board.position = -piv
	_board.z_index = 0
	_pivot.add_child(_board)

	var bracket: Sprite2D = Sprite2D.new()
	bracket.name = "WallBracket"
	bracket.texture = cfg["bracket"] as Texture2D
	bracket.centered = false
	bracket.position = -mount
	bracket.z_index = 1
	root_flip.add_child(bracket)

	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-48.0, -48.0, 96.0, 96.0)
	_vis_notifier.screen_entered.connect(func() -> void: _on_screen = true; _sync_process())
	_vis_notifier.screen_exited.connect(func() -> void: _on_screen = false; _sync_process())
	add_child(_vis_notifier)
	_on_screen = _vis_notifier.is_on_screen()
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_on_quality_changed(GameStateStore.ref == null or GameStateStore.ref.visual_quality_high)


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _sync_process() -> void:
	set_process(_high_quality and _on_screen)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	set_process(_high_quality and _on_screen)
	if not _high_quality and _pivot != null:
		_pivot.skew = 0.0
		_pivot.rotation = 0.0


func _process(delta: float) -> void:
	if _pivot == null:
		return
	_time += delta
	var gust: float = sin(_time * 1.65 + _phase) * 0.65 + sin(_time * 3.1 + _phase * 1.7) * 0.35
	_pivot.skew = gust * 0.068
	_pivot.rotation = gust * 0.022

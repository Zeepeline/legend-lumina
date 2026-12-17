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

const REDRAW_STEP: float = 0.066
const LANTERN_OUTLINE: Color = Color(0.18, 0.11, 0.07, 1.0)

var _sign_id: StringName = &"inn"
var _face_left: bool = false
var _phase: float = 0.0
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _hour: float = 9.0
var _is_lantern_lit: bool = false
var _pivot: Node2D = null
var _board: Sprite2D = null
var _lantern_glow: Sprite2D = null
var _lantern_overlay: _BracketLanternOverlay = null
var _high_quality: bool = true
var _on_screen: bool = true
var _vis_notifier: VisibleOnScreenNotifier2D = null


class _BracketLanternOverlay extends Node2D:
	var owner_rig: ShopSignRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_bracket_lantern(self)


static func is_lantern_lit_at(hour: float) -> bool:
	var h: float = fposmod(hour, 24.0)
	return h >= 17.5 or h < 5.5


func configure(sign_id: StringName, face_left: bool = false, phase_offset: float = 0.0) -> void:
	_sign_id = sign_id if SIGNS.has(sign_id) else &"inn"
	_face_left = face_left
	_phase = phase_offset


func is_bracket_lantern_lit() -> bool:
	return _is_lantern_lit


func is_halo_visible() -> bool:
	return _lantern_glow != null and _lantern_glow.visible


func _ready() -> void:
	name = "ShopSignRig"
	z_index = 2
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var cfg: Dictionary = SIGNS.get(_sign_id, SIGNS[&"inn"]) as Dictionary
	var mount: Vector2 = cfg["mount"] as Vector2
	var piv: Vector2 = cfg["pivot"] as Vector2
	var lantern_pos: Vector2 = (piv - mount) + Vector2(2.0, -2.0)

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

	_lantern_glow = Sprite2D.new()
	_lantern_glow.name = "BracketLanternGlow"
	_lantern_glow.texture = NightLightFx.radial_light_texture()
	_lantern_glow.material = NightLightFx.additive_light_material()
	_lantern_glow.position = lantern_pos
	_lantern_glow.scale = Vector2(0.32, 0.28)
	_lantern_glow.z_index = 1
	_lantern_glow.modulate = Color(1.0, 0.82, 0.44, 0.36)
	_lantern_glow.visible = false
	root_flip.add_child(_lantern_glow)

	_lantern_overlay = _BracketLanternOverlay.new()
	_lantern_overlay.name = "BracketLanternOverlay"
	_lantern_overlay.position = lantern_pos
	_lantern_overlay.z_index = 2
	_lantern_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_lantern_overlay.material = NightLightFx.unshaded_material()
	_lantern_overlay.owner_rig = self
	_lantern_overlay.visible = false
	root_flip.add_child(_lantern_overlay)

	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-48.0, -48.0, 96.0, 96.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	_on_screen = _vis_notifier.is_on_screen()

	_hour = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high

	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)

	_refresh_lantern_state()
	_sync_process()


func _exit_tree() -> void:
	if _lantern_overlay != null and is_instance_valid(_lantern_overlay):
		_lantern_overlay.owner_rig = null
	_lantern_overlay = null
	_lantern_glow = null
	if _vis_notifier != null and is_instance_valid(_vis_notifier):
		if _vis_notifier.screen_entered.is_connected(_on_screen_entered):
			_vis_notifier.screen_entered.disconnect(_on_screen_entered)
		if _vis_notifier.screen_exited.is_connected(_on_screen_exited):
			_vis_notifier.screen_exited.disconnect(_on_screen_exited)
	_vis_notifier = null
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_screen_entered() -> void:
	_on_screen = true
	_refresh_lantern_state()
	_sync_process()


func _on_screen_exited() -> void:
	_on_screen = false
	_refresh_lantern_state()
	_sync_process()


func _on_time_changed(h: float) -> void:
	_hour = h
	_refresh_lantern_state()


func _refresh_lantern_state() -> void:
	_is_lantern_lit = is_lantern_lit_at(_hour)
	if _lantern_glow != null and is_instance_valid(_lantern_glow):
		_lantern_glow.visible = _is_lantern_lit and _high_quality and _on_screen
	if _lantern_overlay != null and is_instance_valid(_lantern_overlay):
		_lantern_overlay.visible = _is_lantern_lit
		if _is_lantern_lit:
			_lantern_overlay.queue_redraw()


func _sync_process() -> void:
	set_process(_high_quality and _on_screen)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_refresh_lantern_state()
	_sync_process()
	if not _high_quality and _pivot != null:
		_pivot.skew = 0.0
		_pivot.rotation = 0.0


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if _pivot == null:
		return
	_time = fmod(_time + delta, 3600.0)
	var gust: float = sin(_time * 1.65 + _phase) * 0.65 + sin(_time * 3.1 + _phase * 1.7) * 0.35
	_pivot.skew = gust * 0.068
	_pivot.rotation = gust * 0.022
	if _is_lantern_lit:
		_redraw_accum += delta
		if _redraw_accum >= REDRAW_STEP:
			_redraw_accum = 0.0
			if _lantern_glow != null and _lantern_glow.visible:
				_lantern_glow.modulate.a = 0.32 + 0.06 * sin(_time * 4.0 + _phase)
			if _lantern_overlay != null and _lantern_overlay.visible:
				_lantern_overlay.queue_redraw()


func _draw_bracket_lantern(canvas: CanvasItem) -> void:
	if not _is_lantern_lit:
		return
	var pulse: float = 0.88 + 0.12 * sin(_time * 4.0 + _phase) if _high_quality else 0.94
	canvas.draw_rect(Rect2(-3.0, -3.0, 6.0, 7.0), Color(1.0, 0.80, 0.36, 0.16 * pulse))
	canvas.draw_rect(Rect2(-2.0, -2.0, 4.0, 5.0), LANTERN_OUTLINE)
	canvas.draw_rect(Rect2(-1.0, -1.0, 2.0, 3.0), Color(1.0, 0.86, 0.44, 1.0))
	canvas.draw_rect(Rect2(-1.0, 0.0, 1.0, 1.0), Color(1.0, 0.97, 0.82, pulse))

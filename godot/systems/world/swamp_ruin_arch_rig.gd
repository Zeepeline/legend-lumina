class_name SwampRuinArchRig
extends Node2D
## Pengendali visual & atmosfer 3-layer untuk Gapura Reruntuhan Menara Aurel (`swamp_ruin_arch.tscn`):
## 1) `BaseSprite` (z=-1): undakan & pelataran altar batu retak yang dapat diinjak pemain.
## 2) `Body` (Y-Sorted StaticBody2D): kedua pilar menara kiri & kanan (lorong tengah terbuka 72 px).
## 3) `TopFade` (z=4): lengkungan batu patah bagian atas yang memudar ke 32% saat pemain melintas
##    di bawah atau di belakang gapura (`TopFadeArea`), serta pendar rune ungu/zamrud reaktif `boss_morgath`.
## Mematuhi standar performa Android R14 (15 FPS, VisibleOnScreenNotifier2D, 0 draw_circle, 0 signal leak).

const TOP_FADE_ALPHA: float = 0.32
const REDRAW_STEP: float = 0.066

@export var pillar_rune_positions: PackedVector2Array = PackedVector2Array([
	Vector2(-56.0, -70.0),
	Vector2(56.0, -70.0),
])
@export var crystal_positions: PackedVector2Array = PackedVector2Array([
	Vector2(-38.0, -36.0),
	Vector2(38.0, -36.0),
])

var _top_sprite: Sprite2D = null
var _top_fade_area: Area2D = null
var _notifier: VisibleOnScreenNotifier2D = null
var _glow_layer: _ArchNightGlowLayer = null
var _fade_tween: Tween = null
var _top_faded: bool = false
var _bodies_behind: Array[Node] = []
var _night_strength: float = 0.0
var _morgath_cleared: bool = false
var _frame_accum: float = 0.0
var _on_screen: bool = true


class _ArchNightGlowLayer extends Node2D:
	var phase: float = 0.0
	var strength: float = 0.0
	var cleared: bool = false
	var rune_positions: PackedVector2Array = PackedVector2Array()
	var crystal_pts: PackedVector2Array = PackedVector2Array()

	func _draw_soft_glow(center: Vector2, rx: float, ry: float, col: Color, alpha_scale: float) -> void:
		if alpha_scale <= 0.005 or rx <= 1.0:
			return
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, rx, ry, Color(col.r, col.g, col.b, 0.08 * alpha_scale))
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, rx * 0.65, ry * 0.65, Color(col.r, col.g, col.b, 0.14 * alpha_scale))
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, rx * 0.35, ry * 0.35, Color(col.r, col.g, col.b, 0.24 * alpha_scale))

	func _draw() -> void:
		var k: float = 0.28 + strength * 0.72
		var base_col: Color = Color(0.36, 0.94, 0.78) if cleared else Color(0.76, 0.38, 1.0)
		var pulse: float = 0.88 + 0.12 * sin(phase * (2.0 if cleared else 3.2))
		for rp: Vector2 in rune_positions:
			_draw_soft_glow(rp, 15.0, 22.0, base_col, k * pulse)
		for cp: Vector2 in crystal_pts:
			_draw_soft_glow(cp, 14.0, 14.0, base_col, k * pulse * 0.92)


func _ready() -> void:
	y_sort_enabled = true
	_top_sprite = get_node_or_null(^"TopFade") as Sprite2D
	_top_fade_area = get_node_or_null(^"TopFadeArea") as Area2D
	_notifier = get_node_or_null(^"VisibleOnScreenNotifier2D") as VisibleOnScreenNotifier2D

	if _top_fade_area != null:
		if not _top_fade_area.body_entered.is_connected(_on_top_area_entered):
			_top_fade_area.body_entered.connect(_on_top_area_entered)
		if not _top_fade_area.body_exited.is_connected(_on_top_area_exited):
			_top_fade_area.body_exited.connect(_on_top_area_exited)

	if _notifier != null:
		if not _notifier.screen_entered.is_connected(_on_screen_entered):
			_notifier.screen_entered.connect(_on_screen_entered)
		if not _notifier.screen_exited.is_connected(_on_screen_exited):
			_notifier.screen_exited.connect(_on_screen_exited)

	_glow_layer = _ArchNightGlowLayer.new()
	_glow_layer.name = "ArchNightGlow"
	_glow_layer.z_index = 5
	_glow_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var mat: CanvasItemMaterial = CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow_layer.material = mat
	_glow_layer.rune_positions = pillar_rune_positions
	_glow_layer.crystal_pts = crystal_positions
	add_child(_glow_layer)

	if EventsBus.ref != null and not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
		EventsBus.ref.time_of_day_changed.connect(_on_time_changed)

	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 12.0
	_update_visual_state(hour)


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
		EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null


func is_top_faded() -> bool:
	return _top_faded


func _on_screen_entered() -> void:
	_on_screen = true
	set_process(true)


func _on_screen_exited() -> void:
	_on_screen = false
	set_process(false)


func _on_time_changed(hour: float) -> void:
	_update_visual_state(hour)


func _update_visual_state(hour: float) -> void:
	_night_strength = NightLightFx.night_factor(hour)
	_morgath_cleared = GameStateStore.ref != null and (bool(GameStateStore.ref.get_flag(&"boss_witch", false)) or bool(GameStateStore.ref.get_flag(&"boss_morgath", false)))
	if _glow_layer != null:
		_glow_layer.strength = _night_strength
		_glow_layer.cleared = _morgath_cleared
		_glow_layer.queue_redraw()


func _process(delta: float) -> void:
	if not _on_screen or _glow_layer == null:
		return
	_frame_accum += delta
	if _frame_accum < REDRAW_STEP:
		return
	_glow_layer.phase += _frame_accum
	_frame_accum = 0.0
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		_glow_layer.cleared = bool(gs.get_flag(&"boss_witch", false)) or bool(gs.get_flag(&"boss_morgath", false))
		_glow_layer.strength = NightLightFx.night_factor(gs.world_hour)
	_glow_layer.queue_redraw()


func _on_top_area_entered(body: Node) -> void:
	if body == null or not body.is_in_group(&"player"):
		return
	if not _bodies_behind.has(body):
		_bodies_behind.append(body)
	_set_top_faded(true)


func _on_top_area_exited(body: Node) -> void:
	if body != null:
		_bodies_behind.erase(body)
	if _bodies_behind.is_empty():
		_set_top_faded(false)


func _set_top_faded(faded: bool) -> void:
	if _top_faded == faded:
		return
	_top_faded = faded
	if _top_sprite == null:
		return
	var target_a: float = TOP_FADE_ALPHA if faded else 1.0
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if not is_inside_tree():
		_top_sprite.modulate.a = target_a
		return
	_fade_tween = create_tween()
	_fade_tween.tween_property(_top_sprite, ^"modulate:a", target_a, 0.16)

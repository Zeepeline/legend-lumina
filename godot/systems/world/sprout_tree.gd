@tool
class_name SproutTree
extends BuildingProp
## Pohon pixel-art seragam 10 varian dengan sprite sheet animasi 8 frame (daun bergoyang, akar diam) & auto-fade kanopi raksasa.

const SHEET_MAP: Dictionary = {
	"big": preload("res://assets/art/nature/tree_tall_sheet.png"),
	"big_dark": preload("res://assets/art/nature/tree_tall_dark_sheet.png"),
	"snow": preload("res://assets/art/nature/tree_tall_snow_sheet.png"),
	"swamp": preload("res://assets/art/nature/tree_big_swamp_sheet.png"),
	"apple": preload("res://assets/art/nature/tree_tall_sheet.png"),
	"orange": preload("res://assets/art/nature/tree_tall_sheet.png"),
	"tall": preload("res://assets/art/nature/tree_tall_sheet.png"),
	"tall_dark": preload("res://assets/art/nature/tree_tall_dark_sheet.png"),
	"river_big": preload("res://assets/art/nature/tree_tall_river_sheet.png"),
	"river_tall": preload("res://assets/art/nature/tree_tall_river_sheet.png"),
	"dry_big": preload("res://assets/art/nature/tree_tall_dry_sheet.png"),
	"dry_tall": preload("res://assets/art/nature/tree_tall_dry_sheet.png"),
	"snow_tall": preload("res://assets/art/nature/tree_tall_snow_sheet.png"),
	"giant": preload("res://assets/art/nature/tree_giant_sheet.png"),
}
const TALL_VARIANTS: Array[Texture2D] = [
	preload("res://assets/art/nature/tree_tall_sheet.png"),
	preload("res://assets/art/nature/tree_tall_v2_sheet.png"),
	preload("res://assets/art/nature/tree_tall_v3_sheet.png"),
	preload("res://assets/art/nature/tree_tall_v4_sheet.png"),
]
const TALL_DARK_VARIANTS: Array[Texture2D] = [
	preload("res://assets/art/nature/tree_tall_dark_sheet.png"),
	preload("res://assets/art/nature/tree_tall_dark_v2_sheet.png"),
	preload("res://assets/art/nature/tree_tall_dark_v3_sheet.png"),
	preload("res://assets/art/nature/tree_tall_dark_v4_sheet.png"),
]
const TALL_RIVER_VARIANTS: Array[Texture2D] = [
	preload("res://assets/art/nature/tree_tall_river_sheet.png"),
	preload("res://assets/art/nature/tree_tall_river_v2_sheet.png"),
	preload("res://assets/art/nature/tree_tall_river_v3_sheet.png"),
	preload("res://assets/art/nature/tree_tall_river_v4_sheet.png"),
]
const TALL_DRY_VARIANTS: Array[Texture2D] = [
	preload("res://assets/art/nature/tree_tall_dry_sheet.png"),
	preload("res://assets/art/nature/tree_tall_dry_v2_sheet.png"),
	preload("res://assets/art/nature/tree_tall_dry_v3_sheet.png"),
	preload("res://assets/art/nature/tree_tall_dry_v4_sheet.png"),
]
const TALL_SNOW_VARIANTS: Array[Texture2D] = [
	preload("res://assets/art/nature/tree_tall_snow_sheet.png"),
	preload("res://assets/art/nature/tree_tall_snow_v2_sheet.png"),
	preload("res://assets/art/nature/tree_tall_snow_v3_sheet.png"),
	preload("res://assets/art/nature/tree_tall_snow_v4_sheet.png"),
]
const SHEET_VARIANTS: Dictionary = {
	"tall": TALL_VARIANTS,
	"big": TALL_VARIANTS,
	"apple": TALL_VARIANTS,
	"orange": TALL_VARIANTS,
	"tall_dark": TALL_DARK_VARIANTS,
	"big_dark": TALL_DARK_VARIANTS,
	"river_tall": TALL_RIVER_VARIANTS,
	"river_big": TALL_RIVER_VARIANTS,
	"dry_tall": TALL_DRY_VARIANTS,
	"dry_big": TALL_DRY_VARIANTS,
	"snow_tall": TALL_SNOW_VARIANTS,
	"snow": TALL_SNOW_VARIANTS,
}
const YOUNG_SHEET_MAP: Dictionary = {
	"big": preload("res://assets/art/nature/tree_tall_young_sheet.png"),
	"big_dark": preload("res://assets/art/nature/tree_tall_dark_young_sheet.png"),
	"river_big": preload("res://assets/art/nature/tree_tall_river_young_sheet.png"),
	"dry_big": preload("res://assets/art/nature/tree_tall_dry_young_sheet.png"),
	"snow": preload("res://assets/art/nature/tree_tall_snow_young_sheet.png"),
	"apple": preload("res://assets/art/nature/tree_tall_young_sheet.png"),
	"orange": preload("res://assets/art/nature/tree_tall_young_sheet.png"),
	"swamp": preload("res://assets/art/nature/tree_big_swamp_young_sheet.png"),
	"tall": preload("res://assets/art/nature/tree_tall_young_sheet.png"),
	"tall_dark": preload("res://assets/art/nature/tree_tall_dark_young_sheet.png"),
	"river_tall": preload("res://assets/art/nature/tree_tall_river_young_sheet.png"),
	"dry_tall": preload("res://assets/art/nature/tree_tall_dry_young_sheet.png"),
	"snow_tall": preload("res://assets/art/nature/tree_tall_snow_young_sheet.png"),
	"giant": preload("res://assets/art/nature/tree_giant_young_sheet.png"),
}
const SHEET_FRAMES: int = 8
const SWAY_MAT_BUCKETS: int = 8
const SWAY_TICK_INTERVAL: float = 0.22
const SWAY_CULL_MARGIN: float = 96.0


class _SwayDriver extends Node:
	var _accum: float = 0.0
	var _trees: Array[SproutTree] = []
	var _queued_attach: bool = false
	var _high_quality: bool = true

	func _enter_tree() -> void:
		_queued_attach = false
		set_process(_high_quality and not _trees.is_empty())

	func _exit_tree() -> void:
		_queued_attach = false

	func set_high_quality(high: bool) -> void:
		_high_quality = high
		set_process(_high_quality and not _trees.is_empty())

	func register(tree: SproutTree) -> void:
		if not _trees.has(tree):
			_trees.append(tree)
		set_process(_high_quality and not _trees.is_empty())

	func unregister(tree: SproutTree) -> void:
		var idx: int = _trees.find(tree)
		if idx >= 0:
			_trees.remove_at(idx)
		if _trees.is_empty():
			set_process(false)

	func _process(delta: float) -> void:
		if not _high_quality:
			set_process(false)
			return
		_accum += delta
		if _accum < SWAY_TICK_INTERVAL:
			return
		_accum = 0.0
		if _trees.is_empty():
			set_process(false)
			return
		var vp: Viewport = get_viewport()
		var cam: Camera2D = vp.get_camera_2d() if vp != null else null
		var cull: bool = cam != null and cam.zoom.x > 0.0 and cam.zoom.y > 0.0
		var cam_center: Vector2 = Vector2.ZERO
		var half: Vector2 = Vector2.ZERO
		if cull:
			cam_center = cam.get_screen_center_position()
			half = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(SWAY_CULL_MARGIN, SWAY_CULL_MARGIN)
		var write_i: int = 0
		var total: int = _trees.size()
		for read_i: int in total:
			var t: SproutTree = _trees[read_i]
			if not is_instance_valid(t) or not t.is_inside_tree():
				continue
			_trees[write_i] = t
			write_i += 1
			if not t.visible:
				continue
			if cull:
				var d: Vector2 = (cam_center - t.global_position).abs()
				if d.x > half.x or d.y > half.y:
					continue
			t._on_sway_tick()
		if write_i < total:
			_trees.resize(write_i)
		if _trees.is_empty():
			set_process(false)


static var _sway_driver: _SwayDriver = null
static var _shape_young: RectangleShape2D = null
static var _shape_adult: RectangleShape2D = null
static var _sway_mat_pool: Array[ShaderMaterial] = []

@export_enum("big", "tall", "big_dark", "tall_dark", "river_big", "river_tall", "dry_big", "dry_tall", "apple", "orange", "snow", "snow_tall", "swamp", "giant") var variant: String = "big":
	set(v):
		variant = v
		if is_inside_tree():
			_apply_variant()
@export var young: bool = false:
	set(value):
		young = value
		if is_inside_tree():
			_apply_variant()
@export var show_understory: bool = true:
	set(value):
		show_understory = value
		if is_inside_tree():
			_apply_variant()

var _canopy_fade_tween: Tween = null
var _registered_sway: bool = false
var _sil_shadow: Sprite2D = null
var _understory: Sprite2D = null


func _ready() -> void:
	if Engine.is_editor_hint():
		_apply_variant()
		return
	super._ready()
	_apply_variant()
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_visual_quality_changed)
	if variant == "giant":
		_setup_canopy_fade()


func _exit_tree() -> void:
	if Engine.is_editor_hint():
		return
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_visual_quality_changed)
	if _registered_sway:
		if _sway_driver != null and is_instance_valid(_sway_driver):
			_sway_driver.unregister(self)
		_registered_sway = false
	if _canopy_fade_tween != null and _canopy_fade_tween.is_valid():
		_canopy_fade_tween.kill()
	_canopy_fade_tween = null
	super._exit_tree()


func _on_visual_quality_changed(high: bool) -> void:
	_update_understory_visibility()
	if _sway_driver != null and is_instance_valid(_sway_driver):
		_sway_driver.set_high_quality(high)


func _update_understory_visibility() -> void:
	if _understory == null:
		_understory = get_node_or_null("Understory") as Sprite2D
	if _understory != null:
		var uses_green_ground: bool = variant not in ["snow", "snow_tall", "swamp"]
		var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
		_understory.visible = show_understory and uses_green_ground and high


func _apply_variant() -> void:
	var spr: Sprite2D = sprite if sprite != null else get_node_or_null("Sprite2D") as Sprite2D
	if spr == null:
		return
	var is_giant: bool = variant == "giant"
	var tex: Texture2D = SHEET_MAP.get(variant, SHEET_MAP["big"]) as Texture2D
	var shape_options: Array = SHEET_VARIANTS.get(variant, []) as Array
	if young and YOUNG_SHEET_MAP.has(variant):
		tex = YOUNG_SHEET_MAP[variant] as Texture2D
	elif not shape_options.is_empty():
		var shape_seed: int = (int(round(position.x)) * 73856093) ^ (int(round(position.y)) * 19349663)
		tex = shape_options[posmod(shape_seed, shape_options.size())] as Texture2D

	spr.texture = tex
	spr.hframes = SHEET_FRAMES
	spr.vframes = 1
	spr.frame = posmod(int(absf(position.x * 0.13 + position.y * 0.07)), SHEET_FRAMES)
	spr.scale = Vector2.ONE
	spr.offset = Vector2(0.0, -float(tex.get_height()) * 0.5)
	spr.modulate = Color.WHITE

	var trunk_collision: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if trunk_collision != null and trunk_collision.shape is RectangleShape2D:
		if young:
			if _shape_young == null:
				_shape_young = RectangleShape2D.new()
				_shape_young.size = Vector2(12.0, 6.0)
			trunk_collision.shape = _shape_young
		else:
			if _shape_adult == null:
				_shape_adult = RectangleShape2D.new()
				_shape_adult.size = Vector2(16.0, 8.0)
			trunk_collision.shape = _shape_adult

	if _understory == null:
		_understory = get_node_or_null("Understory") as Sprite2D
	if _understory != null:
		_update_understory_visibility()
		_understory.flip_h = posmod(int(position.x + position.y), 2) == 1
		# Setiap objek pohon memengaruhi tepat 8x8 petak tanah (128x128 px).
		_understory.scale = Vector2.ONE

	if not Engine.is_editor_hint() and not _registered_sway:
		_register_with_sway_driver()

	var shadow: Node2D = get_node_or_null("Shadow") as Node2D
	if shadow != null:
		shadow.visible = false

	# Bayangan siluet asli mengikuti bentuk & animasi pohon (miring + pipih di tanah)
	if _sil_shadow == null:
		_sil_shadow = get_node_or_null("SilhouetteShadow") as Sprite2D
	if _sil_shadow == null:
		_sil_shadow = Sprite2D.new()
		_sil_shadow.name = "SilhouetteShadow"
		_sil_shadow.z_index = -1
		_sil_shadow.show_behind_parent = true
		add_child(_sil_shadow)
	_sil_shadow.texture = tex
	_sil_shadow.hframes = SHEET_FRAMES
	_sil_shadow.vframes = 1
	_sil_shadow.frame = spr.frame
	_sil_shadow.centered = true
	_sil_shadow.offset = Vector2(0.0, -float(tex.get_height()) * 0.5)
	_sil_shadow.position = Vector2(0.0, 0.0)
	_sil_shadow.scale = Vector2(1.0, 0.40)
	_sil_shadow.skew = -0.52
	_sil_shadow.modulate = Color(0.04, 0.09, 0.14, 0.28)
	if not Engine.is_editor_hint():
		_update_sun_shadow()

	if not Engine.is_editor_hint():
		var mat: ShaderMaterial = spr.material as ShaderMaterial
		if mat != null:
			var ph: float = fmod(absf(position.x * 0.07 + position.y * 0.03), TAU)
			if is_giant:
				var unique_mat: ShaderMaterial = mat.duplicate() as ShaderMaterial
				unique_mat.set_shader_parameter("phase_offset", ph)
				spr.material = unique_mat
			else:
				spr.material = _get_pooled_sway_mat(mat, ph)


static func _get_pooled_sway_mat(template: ShaderMaterial, phase: float) -> ShaderMaterial:
	if _sway_mat_pool.is_empty():
		for bi: int in SWAY_MAT_BUCKETS:
			var m: ShaderMaterial = template.duplicate() as ShaderMaterial
			m.set_shader_parameter("phase_offset", TAU * float(bi) / float(SWAY_MAT_BUCKETS))
			_sway_mat_pool.append(m)
	var idx: int = posmod(int(roundf((phase / TAU) * float(SWAY_MAT_BUCKETS))), SWAY_MAT_BUCKETS)
	return _sway_mat_pool[idx]


func _register_with_sway_driver() -> void:
	var tree: SceneTree = get_tree()
	if tree == null or tree.root == null:
		return
	if _sway_driver == null or not is_instance_valid(_sway_driver):
		var existing: _SwayDriver = tree.root.get_node_or_null("SproutTreeSwayDriver") as _SwayDriver
		if existing != null and is_instance_valid(existing):
			_sway_driver = existing
		else:
			_sway_driver = _SwayDriver.new()
			_sway_driver.name = "SproutTreeSwayDriver"
	if not _sway_driver.is_inside_tree() and not _sway_driver._queued_attach:
		_sway_driver._queued_attach = true
		tree.root.call_deferred(&"add_child", _sway_driver)
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_sway_driver.set_high_quality(high)
	_sway_driver.register(self)
	_registered_sway = true


func _on_sway_tick() -> void:
	if sprite != null and sprite.hframes > 1:
		sprite.frame = (sprite.frame + 1) % sprite.hframes
		if _sil_shadow != null:
			_sil_shadow.frame = sprite.frame
			_update_sun_shadow()


func _update_sun_shadow() -> void:
	if _sil_shadow == null or GameStateStore.ref == null:
		return
	var h: float = GameStateStore.ref.world_hour
	if h < 5.5 or h > 18.5:
		_sil_shadow.modulate.a = 0.06
		_sil_shadow.skew = 0.0
		_sil_shadow.scale.y = 0.24
		return
	var sun_t: float = clampf((h - 6.0) / 12.0, 0.0, 1.0)
	_sil_shadow.skew = lerpf(-0.95, 0.95, sun_t)
	_sil_shadow.scale.y = lerpf(0.28, 0.56, absf(sun_t - 0.5) * 2.0)
	_sil_shadow.modulate.a = 0.08 + 0.24 * sin(sun_t * PI)


func _setup_canopy_fade() -> void:
	var area: Area2D = Area2D.new()
	area.name = "CanopyFadeZone"
	area.collision_layer = 0
	area.collision_mask = 2
	area.monitoring = true
	area.monitorable = false
	var cs: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(104.0, 168.0)
	cs.shape = rect
	cs.position = Vector2(0.0, -112.0)
	area.add_child(cs)
	add_child(area)
	area.body_entered.connect(_on_canopy_body_entered)
	area.body_exited.connect(_on_canopy_body_exited)


var _canopy_peek_val: float = 0.0


func _on_canopy_body_entered(body: Node) -> void:
	if body.is_in_group(&"player"):
		_set_canopy_peek(true)


func _on_canopy_body_exited(body: Node) -> void:
	if body.is_in_group(&"player"):
		_set_canopy_peek(false)


func _set_canopy_peek(active: bool) -> void:
	if sprite == null or not is_inside_tree():
		return
	var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	var mat: ShaderMaterial = sprite.material as ShaderMaterial
	if high and mat != null:
		sprite.modulate.a = 1.0
		if _canopy_fade_tween != null and _canopy_fade_tween.is_valid():
			_canopy_fade_tween.kill()
		_canopy_fade_tween = create_tween()
		_canopy_fade_tween.tween_method(_apply_canopy_peek, _canopy_peek_val, 1.0 if active else 0.0, 0.18)
	else:
		_tween_canopy_alpha(0.52 if active else 1.0)


func _apply_canopy_peek(v: float) -> void:
	_canopy_peek_val = v
	if sprite != null and sprite.material is ShaderMaterial:
		(sprite.material as ShaderMaterial).set_shader_parameter(&"cutout_amount", v)


func _tween_canopy_alpha(target_a: float) -> void:
	if sprite == null or not is_inside_tree():
		return
	if _canopy_fade_tween != null and _canopy_fade_tween.is_valid():
		_canopy_fade_tween.kill()
	_canopy_fade_tween = create_tween()
	_canopy_fade_tween.tween_property(sprite, "modulate:a", target_a, 0.18)

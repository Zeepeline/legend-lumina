@tool
class_name SproutTree
extends BuildingProp
## Pohon pixel-art seragam 10 varian dengan sprite sheet animasi 8 frame (daun bergoyang, akar diam) & auto-fade kanopi raksasa.

const TEX_TALL_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_sheet.png")
const TEX_TALL_DARK_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_dark_sheet.png")
const TEX_TALL_RIVER_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_river_sheet.png")
const TEX_TALL_DRY_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_dry_sheet.png")
const TEX_TALL_SNOW_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_snow_sheet.png")
const TEX_TALL_YOUNG_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_young_sheet.png")
const TEX_TALL_DARK_YOUNG_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_dark_young_sheet.png")
const TEX_TALL_RIVER_YOUNG_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_river_young_sheet.png")
const TEX_TALL_DRY_YOUNG_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_dry_young_sheet.png")
const TEX_TALL_SNOW_YOUNG_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_snow_young_sheet.png")
const TEX_TALL_SAKURA_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_sakura_sheet.png")
const TEX_TALL_SAKURA_YOUNG_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_sakura_young_sheet.png")
const TEX_TALL_SWAMP_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_swamp_sheet.png")
const TEX_TALL_SWAMP_YOUNG_SHEET: Texture2D = preload("res://assets/art/nature/tree_tall_swamp_young_sheet.png")
const TEX_COCONUT_SHEET: Texture2D = preload("res://assets/art/nature/tree_coconut_sheet.png")
const TEX_PINE_SHEET: Texture2D = preload("res://assets/art/nature/tree_pine_sheet.png")
const TEX_PINE_V2_SHEET: Texture2D = preload("res://assets/art/nature/tree_pine_v2_sheet.png")
const TEX_PINE_YOUNG_SHEET: Texture2D = preload("res://assets/art/nature/tree_pine_young_sheet.png")
const TEX_SAVANNA_OAK_SHEET: Texture2D = preload("res://assets/art/nature/tree_savanna_oak_sheet.png")
const TEX_SAVANNA_OAK_V2_SHEET: Texture2D = preload("res://assets/art/nature/tree_savanna_oak_v2_sheet.png")
const TEX_SAVANNA_YOUNG_SHEET: Texture2D = preload("res://assets/art/nature/tree_savanna_young_sheet.png")
const TEX_WILLOW_SHEET: Texture2D = preload("res://assets/art/nature/tree_willow_sheet.png")
const TEX_WILLOW_YOUNG_SHEET: Texture2D = preload("res://assets/art/nature/tree_willow_young_sheet.png")
const TEX_AUTUMN_AMBER_SHEET: Texture2D = preload("res://assets/art/nature/tree_autumn_amber_sheet.png")
const TEX_AUTUMN_CRIMSON_SHEET: Texture2D = preload("res://assets/art/nature/tree_autumn_crimson_sheet.png")
const TEX_AUTUMN_GOLD_SHEET: Texture2D = preload("res://assets/art/nature/tree_autumn_gold_sheet.png")
const TEX_AUTUMN_YOUNG_SHEET: Texture2D = preload("res://assets/art/nature/tree_autumn_young_sheet.png")
const STUMP_SHEET: Texture2D = preload("res://assets/art/nature/tree_stump_sheet.png")
const STUMP_COLS: int = 6
const STUMP_ROWS: int = 2
const DEFAULT_REGROW_SECONDS: float = 180.0
## Miring pelan dulu, lalu rebah.
const FALL_SECONDS: float = 0.78
const SCARE_RADIUS_CHOP: float = 90.0
const SCARE_RADIUS_FELL: float = 190.0
const LOG_PILE_OFFSET: Vector2 = Vector2(24.0, 2.0)
const PROTECTED_NAME_PREFIXES: PackedStringArray = [
	"BorderTree",
	"VoidBorderTree",
	"RingTree",
	"DwChokeTree",
	"AcadTree",
	"GateDecoTree",
	"GatePine",
	"PasarDecoTree",
	"PermDecoTree",
	"BawahMedTree",
]

const SHEET_MAP: Dictionary = {
	"big": TEX_TALL_SHEET,
	"big_dark": TEX_TALL_DARK_SHEET,
	"snow": TEX_TALL_SNOW_SHEET,
	"swamp": TEX_TALL_SWAMP_SHEET,
	"swamp_tall": TEX_TALL_SWAMP_SHEET,
	"apple": TEX_TALL_SHEET,
	"orange": TEX_TALL_SHEET,
	"tall": TEX_TALL_SHEET,
	"oak": TEX_TALL_SHEET,
	"tall_dark": TEX_TALL_DARK_SHEET,
	"river_big": TEX_TALL_RIVER_SHEET,
	"river_tall": TEX_TALL_RIVER_SHEET,
	"dry_big": TEX_TALL_DRY_SHEET,
	"dry_tall": TEX_TALL_DRY_SHEET,
	"snow_tall": TEX_TALL_SNOW_SHEET,
	"sakura_tall": TEX_TALL_SAKURA_SHEET,
	"coconut": TEX_COCONUT_SHEET,
	"pine": TEX_PINE_SHEET,
	"GatePine": TEX_PINE_SHEET,
	"savanna": TEX_SAVANNA_OAK_SHEET,
	"willow": TEX_WILLOW_SHEET,
	"autumn": TEX_AUTUMN_AMBER_SHEET,
	"giant": preload("res://assets/art/nature/tree_giant_sheet.png"),
}
const TALL_VARIANTS: Array[Texture2D] = [
	TEX_TALL_SHEET,
	preload("res://assets/art/nature/tree_tall_v2_sheet.png"),
	preload("res://assets/art/nature/tree_tall_v3_sheet.png"),
	preload("res://assets/art/nature/tree_tall_v4_sheet.png"),
]
const TALL_DARK_VARIANTS: Array[Texture2D] = [
	TEX_TALL_DARK_SHEET,
	preload("res://assets/art/nature/tree_tall_dark_v2_sheet.png"),
	preload("res://assets/art/nature/tree_tall_dark_v3_sheet.png"),
	preload("res://assets/art/nature/tree_tall_dark_v4_sheet.png"),
]
const TALL_RIVER_VARIANTS: Array[Texture2D] = [
	TEX_TALL_RIVER_SHEET,
	preload("res://assets/art/nature/tree_tall_river_v2_sheet.png"),
	preload("res://assets/art/nature/tree_tall_river_v3_sheet.png"),
	preload("res://assets/art/nature/tree_tall_river_v4_sheet.png"),
]
const TALL_DRY_VARIANTS: Array[Texture2D] = [
	TEX_TALL_DRY_SHEET,
	preload("res://assets/art/nature/tree_tall_dry_v2_sheet.png"),
	preload("res://assets/art/nature/tree_tall_dry_v3_sheet.png"),
	preload("res://assets/art/nature/tree_tall_dry_v4_sheet.png"),
]
const TALL_SNOW_VARIANTS: Array[Texture2D] = [
	TEX_TALL_SNOW_SHEET,
	preload("res://assets/art/nature/tree_tall_snow_v2_sheet.png"),
	preload("res://assets/art/nature/tree_tall_snow_v3_sheet.png"),
	preload("res://assets/art/nature/tree_tall_snow_v4_sheet.png"),
]
const TALL_SAKURA_VARIANTS: Array[Texture2D] = [
	TEX_TALL_SAKURA_SHEET,
	preload("res://assets/art/nature/tree_tall_sakura_v2_sheet.png"),
	preload("res://assets/art/nature/tree_tall_sakura_v3_sheet.png"),
	preload("res://assets/art/nature/tree_tall_sakura_v4_sheet.png"),
]
const TALL_SWAMP_VARIANTS: Array[Texture2D] = [
	TEX_TALL_SWAMP_SHEET,
	preload("res://assets/art/nature/tree_tall_swamp_v2_sheet.png"),
	preload("res://assets/art/nature/tree_tall_swamp_v3_sheet.png"),
	preload("res://assets/art/nature/tree_tall_swamp_v4_sheet.png"),
]
const PINE_VARIANTS: Array[Texture2D] = [
	TEX_PINE_SHEET,
	TEX_PINE_V2_SHEET,
]
const SAVANNA_VARIANTS: Array[Texture2D] = [
	TEX_SAVANNA_OAK_SHEET,
	TEX_SAVANNA_OAK_V2_SHEET,
]
const WILLOW_VARIANTS: Array[Texture2D] = [
	TEX_WILLOW_SHEET,
]
const AUTUMN_VARIANTS: Array[Texture2D] = [
	TEX_AUTUMN_AMBER_SHEET,
	TEX_AUTUMN_CRIMSON_SHEET,
	TEX_AUTUMN_GOLD_SHEET,
]
const SHEET_VARIANTS: Dictionary = {
	"tall": TALL_VARIANTS,
	"oak": TALL_VARIANTS,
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
	"sakura_tall": TALL_SAKURA_VARIANTS,
	"swamp": TALL_SWAMP_VARIANTS,
	"swamp_tall": TALL_SWAMP_VARIANTS,
	"coconut": [TEX_COCONUT_SHEET],
	"pine": PINE_VARIANTS,
	"GatePine": PINE_VARIANTS,
	"savanna": SAVANNA_VARIANTS,
	"willow": WILLOW_VARIANTS,
	"autumn": AUTUMN_VARIANTS,
}
const YOUNG_SHEET_MAP: Dictionary = {
	"big": TEX_TALL_YOUNG_SHEET,
	"big_dark": TEX_TALL_DARK_YOUNG_SHEET,
	"river_big": TEX_TALL_RIVER_YOUNG_SHEET,
	"dry_big": TEX_TALL_DRY_YOUNG_SHEET,
	"snow": TEX_TALL_SNOW_YOUNG_SHEET,
	"apple": TEX_TALL_YOUNG_SHEET,
	"orange": TEX_TALL_YOUNG_SHEET,
	"swamp": TEX_TALL_SWAMP_YOUNG_SHEET,
	"swamp_tall": TEX_TALL_SWAMP_YOUNG_SHEET,
	"tall": TEX_TALL_YOUNG_SHEET,
	"oak": TEX_TALL_YOUNG_SHEET,
	"tall_dark": TEX_TALL_DARK_YOUNG_SHEET,
	"river_tall": TEX_TALL_RIVER_YOUNG_SHEET,
	"dry_tall": TEX_TALL_DRY_YOUNG_SHEET,
	"snow_tall": TEX_TALL_SNOW_YOUNG_SHEET,
	"sakura_tall": TEX_TALL_SAKURA_YOUNG_SHEET,
	"coconut": TEX_COCONUT_SHEET,
	"pine": TEX_PINE_YOUNG_SHEET,
	"GatePine": TEX_PINE_YOUNG_SHEET,
	"savanna": TEX_SAVANNA_YOUNG_SHEET,
	"willow": TEX_WILLOW_YOUNG_SHEET,
	"autumn": TEX_AUTUMN_YOUNG_SHEET,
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
		set_process(not _trees.is_empty())

	func _exit_tree() -> void:
		_queued_attach = false

	func set_high_quality(high: bool) -> void:
		_high_quality = high
		set_process(not _trees.is_empty())

	func register(tree: SproutTree) -> void:
		if not _trees.has(tree):
			_trees.append(tree)
		set_process(not _trees.is_empty())

	func unregister(tree: SproutTree) -> void:
		var idx: int = _trees.find(tree)
		if idx >= 0:
			_trees.remove_at(idx)
		if _trees.is_empty():
			set_process(false)

	func _process(delta: float) -> void:
		_accum += delta
		# Mode ringan menghentikan daun, bukan perubahan bayangan siang-malam.
		if _accum < (SWAY_TICK_INTERVAL if _high_quality else 1.0):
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
			t._on_sway_tick(_high_quality)
		if write_i < total:
			_trees.resize(write_i)
		if _trees.is_empty():
			set_process(false)


static var _sway_driver: _SwayDriver = null
static var _shape_young: RectangleShape2D = null
static var _shape_adult: RectangleShape2D = null
static var _chop_shape_young: CircleShape2D = null
static var _chop_shape_adult: CircleShape2D = null
static var _sway_mat_pool: Array[ShaderMaterial] = []
static var _last_need_axe_popup_msec: int = -10000
static var _last_need_axe_toast_msec: int = -20000

@export_enum("big", "tall", "big_dark", "tall_dark", "river_big", "river_tall", "dry_big", "dry_tall", "apple", "orange", "snow", "snow_tall", "sakura_tall", "swamp", "swamp_tall", "coconut", "pine", "savanna", "willow", "autumn", "giant") var variant: String = "big":
	set(v):
		variant = v
		if is_inside_tree():
			_apply_variant()
@export var young: bool = false:
	set(value):
		young = value
		_chop_hp = mini(_chop_hp, chop_max_hits())
		if is_inside_tree():
			_apply_variant()
@export var show_understory: bool = true:
	set(value):
		show_understory = value
		if is_inside_tree():
			_apply_variant()
@export var choppable: bool = true:
	set(value):
		choppable = value
		if is_inside_tree() and not Engine.is_editor_hint():
			_sync_chop_hurtbox_state()
@export var chop_regrow_seconds: float = DEFAULT_REGROW_SECONDS

var _canopy_fade_tween: Tween = null
var _fade_shape_unique: bool = false
var _registered_sway: bool = false
var _sil_shadow: Sprite2D = null
var _understory: Sprite2D = null
var _chop_hp: int = 4
var _felled: bool = false
var _is_falling: bool = false
var _chop_side: float = 1.0
var _log_pile: WoodLogPile = null
var _chop_hurtbox: Hurtbox = null
var _chop_notch: Node2D = null
var _falling_sprite: Sprite2D = null
var _chop_tween: Tween = null
var _fall_tween: Tween = null
var _regrow_poll_accum: float = 0.0
var _saved_sway_mat: Material = null


func _ready() -> void:
	if Engine.is_editor_hint():
		_apply_variant()
		return
	super._ready()
	set_process(false)
	_chop_hp = chop_max_hits()
	_apply_variant()
	add_to_group(&"rain_canopy_tree")
	set_meta(&"canopy_radius", _canopy_radius())
	set_meta(&"canopy_offset", _canopy_offset())
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_visual_quality_changed)
	if variant == "giant":
		_setup_canopy_fade()
	if is_choppable():
		_setup_chop_hurtbox()
		_restore_chop_state()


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
	if _chop_tween != null and _chop_tween.is_valid():
		_chop_tween.kill()
	_chop_tween = null
	if _fall_tween != null and _fall_tween.is_valid():
		_fall_tween.kill()
	_fall_tween = null
	if _falling_sprite != null and is_instance_valid(_falling_sprite):
		_falling_sprite.queue_free()
	_falling_sprite = null
	super._exit_tree()


func _process(delta: float) -> void:
	if not _felled:
		set_process(false)
		return
	_regrow_poll_accum += delta
	if _regrow_poll_accum < 1.0:
		return
	_regrow_poll_accum = 0.0
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if gs.get_world_cooldown_remaining(get_chop_cooldown_id()) > 0.0:
		return
	if _is_player_overlapping_trunk(24.0):
		return
	regrow_tree(true)


func is_choppable() -> bool:
	if not choppable or variant == "giant":
		return false
	var sname: String = String(name)
	for prefix: String in PROTECTED_NAME_PREFIXES:
		if sname.begins_with(prefix):
			return false
	return true


func is_felled() -> bool:
	return _felled


func chop_hits_remaining() -> int:
	return _chop_hp


func chop_max_hits() -> int:
	return 2 if young else 4


func get_chop_cooldown_id() -> String:
	var reg_id: String = ""
	var cur: Node = get_parent()
	var hops: int = 0
	while cur != null and hops < 8:
		if cur.has_meta("region_id"):
			reg_id = str(cur.get_meta("region_id", ""))
			if not reg_id.is_empty():
				break
		cur = cur.get_parent()
		hops += 1
	if reg_id.is_empty() and owner != null:
		reg_id = String(owner.name)
	if reg_id.is_empty() and get_parent() != null:
		reg_id = String(get_parent().name)
	return "tree_%s_%s_%d_%d" % [reg_id, String(name), roundi(position.x), roundi(position.y)]


func _stump_biome_col() -> int:
	if variant in ["big_dark", "tall_dark", "pine", "GatePine"]:
		return 1
	if variant in ["river_big", "river_tall", "willow"]:
		return 2
	if variant in ["dry_big", "dry_tall", "savanna", "autumn"]:
		return 3
	if variant in ["snow", "snow_tall"]:
		return 4
	if variant in ["swamp", "swamp_tall"]:
		return 5
	return 0


func _canopy_radius() -> float:
	if variant == "giant":
		return 66.0
	if variant == "coconut":
		return 36.0 if young else 50.0
	if young:
		if variant == "savanna" or variant == "willow":
			return 38.0
		if variant in ["pine", "GatePine", "tall", "autumn"]:
			return 32.0
		return 33.0
	if variant == "savanna":
		return 53.0
	if variant == "willow":
		return 50.0
	if variant == "pine" or variant == "GatePine":
		return 42.0
	if variant in ["tall", "autumn", "snow_tall", "swamp_tall"]:
		return 43.0
	return 42.0


func _canopy_offset() -> Vector2:
	if variant == "giant":
		return Vector2(0.0, -52.0)
	if variant == "coconut":
		return Vector2(0.0, -26.0 if young else -38.0)
	if young:
		return Vector2(0.0, -18.0)
	if variant in ["pine", "GatePine", "tall", "autumn", "snow_tall", "swamp_tall"]:
		return Vector2(0.0, -28.0)
	if variant == "savanna" or variant == "willow":
		return Vector2(0.0, -27.0)
	return Vector2(0.0, -22.0)


func _on_visual_quality_changed(high: bool) -> void:
	_update_understory_visibility()
	if _sway_driver != null and is_instance_valid(_sway_driver):
		_sway_driver.set_high_quality(high)


func _update_understory_visibility() -> void:
	if _understory == null:
		_understory = get_node_or_null("Understory") as Sprite2D
	if _understory != null:
		var uses_green_ground: bool = variant not in ["snow", "snow_tall", "swamp", "swamp_tall"]
		var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
		_understory.visible = show_understory and uses_green_ground and high


func _sheet_bottom_pad_px() -> float:
	if variant in ["pine", "GatePine", "savanna", "willow"] or String(name).begins_with("GatePine"):
		return 2.0
	return 0.0


func _visual_scale() -> Vector2:
	if variant == "giant":
		return Vector2.ONE
	if variant == "coconut":
		return Vector2(1.65, 1.65)
	if young:
		return Vector2(1.25, 1.25)
	if variant == "pine" or variant == "GatePine":
		return Vector2(1.48, 1.48)
	if variant == "willow":
		return Vector2(1.42, 1.42)
	if variant == "savanna":
		return Vector2(1.38, 1.38)
	return Vector2(1.45, 1.45)


func _apply_variant() -> void:
	if not Engine.is_editor_hint():
		set_meta(&"canopy_radius", _canopy_radius())
		set_meta(&"canopy_offset", _canopy_offset())
	var spr: Sprite2D = sprite if sprite != null else get_node_or_null("Sprite2D") as Sprite2D
	if spr == null:
		return
	if _felled:
		_refresh_stump_frame(spr)
		return
	var is_giant: bool = variant == "giant"
	var tex: Texture2D = SHEET_MAP.get(variant, SHEET_MAP["big"]) as Texture2D
	var shape_options: Array = SHEET_VARIANTS.get(variant, []) as Array
	if young and YOUNG_SHEET_MAP.has(variant):
		tex = YOUNG_SHEET_MAP[variant] as Texture2D
	elif not shape_options.is_empty():
		var shape_seed: int = (int(round(position.x)) * 73856093) ^ (int(round(position.y)) * 19349663)
		tex = shape_options[posmod(shape_seed, shape_options.size())] as Texture2D

	var vis_scale: Vector2 = _visual_scale()
	var pad_bot: float = _sheet_bottom_pad_px()
	spr.texture = tex
	spr.hframes = SHEET_FRAMES
	spr.vframes = 1
	spr.frame = posmod(int(absf(position.x * 0.13 + position.y * 0.07)), SHEET_FRAMES)
	spr.scale = vis_scale
	spr.offset = Vector2(0.0, -float(tex.get_height()) * 0.5 + pad_bot)
	spr.modulate = Color.WHITE

	var fade_node: Area2D = fade_area if fade_area != null else get_node_or_null("FadeArea") as Area2D
	if fade_node != null:
		var fade_col: CollisionShape2D = fade_node.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if fade_col != null:
			var fade_rect: RectangleShape2D = fade_col.shape as RectangleShape2D
			if fade_rect == null:
				fade_rect = RectangleShape2D.new()
				fade_col.shape = fade_rect
				_fade_shape_unique = true
			elif not _fade_shape_unique:
				fade_rect = fade_rect.duplicate() as RectangleShape2D
				fade_col.shape = fade_rect
				_fade_shape_unique = true
			var fw_f: float = float(maxi(1, tex.get_width() / SHEET_FRAMES))
			var fh_f: float = float(tex.get_height())
			var fade_w: float = maxf(36.0, roundf(0.78 * fw_f * vis_scale.x))
			var fade_h: float = maxf(56.0, roundf(fh_f * vis_scale.y - 18.0))
			fade_rect.size = Vector2(fade_w, fade_h)
			fade_col.position = Vector2(0.0, -8.0 - fade_h * 0.5)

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
	_sil_shadow.offset = Vector2(0.0, -float(tex.get_height()) * 0.5 + pad_bot)
	_sil_shadow.position = Vector2(0.0, 0.0)
	_sil_shadow.scale = Vector2(vis_scale.x, 0.40 * vis_scale.y)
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
				_saved_sway_mat = unique_mat
			else:
				var pooled_mat: ShaderMaterial = _get_pooled_sway_mat(mat, ph)
				spr.material = pooled_mat
				_saved_sway_mat = pooled_mat
	if not Engine.is_editor_hint() and _chop_hurtbox != null:
		_sync_chop_hurtbox_shape()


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


func _on_sway_tick(animate_leaves: bool = true) -> void:
	if animate_leaves and sprite != null and sprite.hframes > 1:
		sprite.frame = (sprite.frame + 1) % sprite.hframes
	if _sil_shadow != null:
		if sprite != null:
			_sil_shadow.frame = sprite.frame
		_update_sun_shadow()


func _update_sun_shadow() -> void:
	if _sil_shadow == null or GameStateStore.ref == null:
		return
	var vis_scale: Vector2 = _visual_scale()
	var h: float = GameStateStore.ref.world_hour
	if h < 5.5 or h > 18.5:
		_sil_shadow.modulate.a = 0.06
		_sil_shadow.skew = 0.0
		_sil_shadow.scale = Vector2(vis_scale.x, 0.24 * vis_scale.y)
		return
	var sun_t: float = clampf((h - 6.0) / 12.0, 0.0, 1.0)
	_sil_shadow.skew = lerpf(-0.95, 0.95, sun_t)
	_sil_shadow.scale = Vector2(vis_scale.x, lerpf(0.28, 0.56, absf(sun_t - 0.5) * 2.0) * vis_scale.y)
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


func _on_fade_entered(body: Node) -> void:
	if _felled:
		return
	super._on_fade_entered(body)


func _on_fade_exited(body: Node) -> void:
	if _felled:
		return
	super._on_fade_exited(body)


func _tween_canopy_alpha(target_a: float) -> void:
	if sprite == null or not is_inside_tree():
		return
	if _canopy_fade_tween != null and _canopy_fade_tween.is_valid():
		_canopy_fade_tween.kill()
	_canopy_fade_tween = create_tween()
	_canopy_fade_tween.tween_property(sprite, "modulate:a", target_a, 0.18)


func _setup_chop_hurtbox() -> void:
	if _chop_hurtbox != null and is_instance_valid(_chop_hurtbox):
		_sync_chop_hurtbox_shape()
		_chop_hurtbox.set_invulnerable(_felled)
		return
	_chop_hurtbox = Hurtbox.new()
	_chop_hurtbox.name = "ChopHurtbox"
	_chop_hurtbox.collision_layer = 4
	_chop_hurtbox.collision_mask = 16
	var hcs: CollisionShape2D = CollisionShape2D.new()
	hcs.name = "Shape"
	hcs.position = Vector2(0.0, -6.0)
	_chop_hurtbox.add_child(hcs)
	_chop_hurtbox.hurt.connect(_on_chop_hurt)
	add_child(_chop_hurtbox)
	_sync_chop_hurtbox_shape()


func _sync_chop_hurtbox_shape() -> void:
	if _chop_hurtbox == null or not is_instance_valid(_chop_hurtbox):
		return
	var hcs: CollisionShape2D = _chop_hurtbox.get_node_or_null("Shape") as CollisionShape2D
	if hcs == null:
		return
	if young:
		if _chop_shape_young == null:
			_chop_shape_young = CircleShape2D.new()
			_chop_shape_young.radius = 14.0
		hcs.shape = _chop_shape_young
	else:
		if _chop_shape_adult == null:
			_chop_shape_adult = CircleShape2D.new()
			_chop_shape_adult.radius = 17.0
		hcs.shape = _chop_shape_adult


func _sync_chop_hurtbox_state() -> void:
	if is_choppable():
		_setup_chop_hurtbox()
	elif _chop_hurtbox != null and is_instance_valid(_chop_hurtbox):
		_chop_hurtbox.set_invulnerable(true)


func _restore_chop_state() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	_spawn_log_pile()
	var cd_id: String = get_chop_cooldown_id()
	var rem: float = gs.get_world_cooldown_remaining(cd_id)
	if rem > 0.0:
		_felled = true
		_is_falling = false
		_chop_hp = 0
		_apply_stump_visual()
		set_process(true)
	elif gs.world_cooldowns.has(cd_id):
		gs.clear_world_cooldown(cd_id)


func _on_chop_hurt(hb: Hitbox) -> void:
	if _felled or _is_falling or hb == null or not is_choppable():
		return
	if hb is Projectile:
		return
	if hb.weapon_type != "axe":
		if hb.source != null and hb.source.is_in_group(&"player"):
			_on_non_axe_hit(hb)
		return
	var power: int = 2 if hb.weapon_id == &"battle_axe" else 1
	if hb.weapon_id == &"wood_axe" and GameStateStore.ref != null and bool(GameStateStore.ref.flags.get("axe_reforged", false)):
		# Kapak sudah ditempa ulang Pak Besi (Bab 1A hari ke-5).
		power = 2
	if hb.is_crit:
		power += 1
	var hitter_pos: Vector2 = hb.global_position
	if hb.source is Node2D and is_instance_valid(hb.source):
		hitter_pos = (hb.source as Node2D).global_position
	chop_hit(power, hitter_pos, hb.weapon_id)


func _on_non_axe_hit(_hb: Hitbox) -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"step_wood", &"SFX", -7.0, 0.88)
	if sprite != null and DisplayServer.get_name() != "headless":
		if _chop_tween != null and _chop_tween.is_valid():
			_chop_tween.kill()
		sprite.position = Vector2.ZERO
		_chop_tween = create_tween()
		_chop_tween.tween_property(sprite, "position:x", 1.0, 0.03)
		_chop_tween.tween_property(sprite, "position:x", -1.0, 0.03)
		_chop_tween.tween_property(sprite, "position:x", 0.0, 0.03)
	var now_msec: int = Time.get_ticks_msec()
	if DisplayServer.get_name() != "headless" and get_parent() != null and (now_msec - _last_need_axe_popup_msec) >= 3500:
		_last_need_axe_popup_msec = now_msec
		DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -24.0), "Butuh Kapak!", Color(0.96, 0.84, 0.56))
	if EventsBus.ref != null and (now_msec - _last_need_axe_toast_msec) >= 8000 and not _has_nearby_enemy(96.0):
		_last_need_axe_toast_msec = now_msec
		EventsBus.ref.notification_requested.emit(tr("msg_tree_need_axe"))


func _has_nearby_enemy(radius: float) -> bool:
	if not is_inside_tree():
		return false
	var tree: SceneTree = get_tree()
	if tree == null:
		return false
	var r2: float = radius * radius
	for n: Node in tree.get_nodes_in_group(&"enemies"):
		var e: Node2D = n as Node2D
		if e == null or not is_instance_valid(e) or not e.is_visible_in_tree():
			continue
		var hp_val: Variant = e.get("hp")
		if hp_val != null and int(hp_val) <= 0:
			continue
		if e.global_position.distance_squared_to(global_position) <= r2:
			return true
	return false


func _is_player_overlapping_trunk(radius: float) -> bool:
	if not is_inside_tree():
		return false
	var tree: SceneTree = get_tree()
	if tree == null:
		return false
	var r2: float = radius * radius
	for n: Node in tree.get_nodes_in_group(&"player"):
		var p: Node2D = n as Node2D
		if p != null and is_instance_valid(p) and p.global_position.distance_squared_to(global_position) < r2:
			return true
	return false


func _find_active_player() -> Node2D:
	if not is_inside_tree():
		return null
	var tree: SceneTree = get_tree()
	if tree == null:
		return null
	for n: Node in tree.get_nodes_in_group(&"player"):
		var p: Node2D = n as Node2D
		if p != null and is_instance_valid(p):
			return p
	return null


## Memukul/menebang pohon (`power` = 1..4). Mengembalikan kamus status tebang.
func chop_hit(power: int = 1, hitter_pos: Vector2 = Vector2.ZERO, _weapon_id: StringName = &"wood_axe") -> Dictionary:
	if not is_choppable() or _felled or _is_falling:
		return {"ok": false, "felled": _felled, "hits_left": _chop_hp, "wood_qty": 0, "exp": 0}
	var fall_dir_x: float = 1.0 if hitter_pos == Vector2.ZERO or hitter_pos.x <= global_position.x else -1.0
	_chop_side = -fall_dir_x
	_chop_hp = maxi(0, _chop_hp - maxi(1, power))
	if _chop_hp > 0:
		_ensure_chop_notch()
		if _chop_notch != null:
			_chop_notch.visible = true
			_chop_notch.queue_redraw()
		_play_chop_hit_fx(fall_dir_x)
		_scare_birds(SCARE_RADIUS_CHOP)
		return {"ok": true, "felled": false, "hits_left": _chop_hp, "wood_qty": 0, "exp": 0}
	return _fell_tree(fall_dir_x)


func _ensure_chop_notch() -> void:
	if _chop_notch != null and is_instance_valid(_chop_notch):
		return
	_chop_notch = Node2D.new()
	_chop_notch.name = "ChopNotch"
	_chop_notch.z_index = 2
	_chop_notch.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_chop_notch.draw.connect(_draw_chop_notch)
	add_child(_chop_notch)


func _draw_chop_notch() -> void:
	if _chop_notch == null or _felled or _chop_hp >= chop_max_hits():
		return
	var stage: int = maxi(1, chop_max_hits() - _chop_hp)
	var sc_x: float = _visual_scale().x
	# Lebar batang di y=-11..-7 diskalakan dengan _visual_scale().x agar takik kapak
	# muncul pas di tepi kulit batang, bukan tenggelam di tengah batang.
	var base_outer: float = 2.0 if young else 3.0
	var base_depth: float = (2.0 if young else 3.0) if stage == 1 else (3.0 if young else 4.0)
	var outer_x: float = _chop_side * roundf(base_outer * sc_x)
	var depth: float = maxf(2.0, roundf(base_depth * sc_x))
	var x0: float = minf(outer_x, outer_x - _chop_side * depth)
	var notch_h: float = 3.0 if stage == 1 else 4.0
	var ink: Color = Color(0.19, 0.13, 0.09, 0.96)
	var wood_hi: Color = Color(0.90, 0.78, 0.56, 1.0)
	var wood_mid: Color = Color(0.76, 0.60, 0.36, 1.0)
	_chop_notch.draw_rect(Rect2(roundf(x0), -11.0, roundf(depth), notch_h), ink)
	var inner_w: float = maxf(1.0, roundf(depth - 1.0))
	var inner_x: float = x0 if _chop_side > 0.0 else (x0 + 1.0)
	_chop_notch.draw_rect(Rect2(roundf(inner_x), -10.0, inner_w, maxf(1.0, notch_h - 2.0)), wood_mid)
	_chop_notch.draw_rect(Rect2(roundf(inner_x), -10.0, inner_w, 1.0), wood_hi)


## Getaran tebasan warga: pohon tidak berkurang umurnya.
func shake_from_chop(fall_dir_x: float) -> void:
	_play_chop_hit_fx(fall_dir_x, false)


func _play_chop_hit_fx(fall_dir_x: float, by_player: bool = true) -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"tree_chop", &"SFX", -4.0 if by_player else -13.0)
	if get_parent() != null and DisplayServer.get_name() != "headless":
		ExplorationJuiceFx.spawn_tree_chop(get_parent(), global_position, variant, false, fall_dir_x)
	var active_player: Node2D = _find_active_player()
	if by_player and active_player != null and active_player.has_method(&"shake_camera") and DisplayServer.get_name() != "headless":
		active_player.call(&"shake_camera", 1.4, 0.06)
	if sprite != null and DisplayServer.get_name() != "headless":
		if _chop_tween != null and _chop_tween.is_valid():
			_chop_tween.kill()
		sprite.position = Vector2.ZERO
		sprite.rotation = 0.0
		sprite.modulate = Color(1.25, 1.18, 1.08, 1.0)
		_chop_tween = create_tween()
		_chop_tween.tween_property(sprite, "rotation", fall_dir_x * 0.055, 0.045)
		_chop_tween.parallel().tween_property(sprite, "position:x", fall_dir_x * 1.5, 0.045)
		_chop_tween.tween_property(sprite, "rotation", -fall_dir_x * 0.025, 0.06)
		_chop_tween.parallel().tween_property(sprite, "position:x", 0.0, 0.06)
		_chop_tween.parallel().tween_property(sprite, "modulate", Color.WHITE, 0.12)
		_chop_tween.tween_property(sprite, "rotation", 0.0, 0.06)


func _compute_wood_rewards() -> Dictionary:
	if young:
		return {"qty": 1, "exp": 3}
	if variant in ["big_dark", "tall_dark"]:
		return {"qty": 3, "exp": 6}
	return {"qty": 2, "exp": 5}


func _scare_birds(radius: float) -> void:
	if is_inside_tree():
		WildBirds.scare_near(get_tree(), global_position, radius)


func _fell_tree(fall_dir_x: float) -> Dictionary:
	_felled = true
	var prev_spr: Sprite2D = sprite if sprite != null else get_node_or_null("Sprite2D") as Sprite2D
	var prev_tex: Texture2D = prev_spr.texture if prev_spr != null else null
	var prev_frame: int = prev_spr.frame if prev_spr != null else 0
	var prev_scale: Vector2 = prev_spr.scale if prev_spr != null and prev_spr.scale != Vector2.ZERO else _visual_scale()

	var reward: Dictionary = _compute_wood_rewards()
	var qty: int = int(reward["qty"])
	var exp_gain: int = int(reward["exp"])

	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		gs.grant_rewards(exp_gain, 0)
		gs.record_env_action("env_wood_chopped", 1)
		gs.set_world_cooldown(get_chop_cooldown_id(), maxf(1.0, chop_regrow_seconds))
		# Kayu jatuh ke tanah; baru masuk tas setelah dipungut (WoodLogPile).
		WoodLogPile.store(gs, get_chop_cooldown_id(), qty)

	_regrow_poll_accum = 0.0
	set_process(true)
	_apply_stump_visual()
	_play_fall_animation(fall_dir_x, prev_tex, prev_frame, prev_scale)
	_scare_birds(SCARE_RADIUS_FELL)
	if not _is_falling:
		# Ditunda: tebasan datang dari sinyal fisika yang sedang dihitung.
		_spawn_log_pile.call_deferred()

	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"tree_fall", &"SFX", -3.0)

	var active_player: Node2D = _find_active_player()
	if get_parent() != null and DisplayServer.get_name() != "headless":
		ExplorationJuiceFx.spawn_tree_chop(get_parent(), global_position, variant, false, fall_dir_x)
	if active_player != null and active_player.has_method(&"shake_camera") and DisplayServer.get_name() != "headless":
		active_player.call(&"shake_camera", 3.0, 0.14)
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_tree_felled") % exp_gain)

	return {"ok": true, "felled": true, "hits_left": 0, "wood_qty": qty, "exp": exp_gain}


## Munculkan kayu yang belum dipungut dari pohon ini (juga setelah muat ulang peta).
func _spawn_log_pile() -> void:
	var id: String = get_chop_cooldown_id()
	if not is_inside_tree() or WoodLogPile.stored(GameStateStore.ref, id) <= 0:
		return
	if _log_pile != null and is_instance_valid(_log_pile):
		_log_pile.queue_free()
	_log_pile = WoodLogPile.new()
	_log_pile.name = "WoodLogPile"
	_log_pile.pile_id = id
	_log_pile.position = Vector2(-_chop_side * LOG_PILE_OFFSET.x, LOG_PILE_OFFSET.y)
	add_child(_log_pile)


func _refresh_stump_frame(spr: Sprite2D) -> void:
	spr.texture = STUMP_SHEET
	spr.hframes = STUMP_COLS
	spr.vframes = STUMP_ROWS
	var row_i: int = 1 if young else 0
	spr.frame = row_i * STUMP_COLS + _stump_biome_col()
	spr.offset = Vector2(0.0, -10.0)
	spr.position = Vector2.ZERO
	spr.rotation = 0.0
	spr.scale = Vector2.ONE
	spr.modulate = Color.WHITE


func _apply_stump_visual() -> void:
	if not Engine.is_editor_hint():
		RainShelterDetector.invalidate_cache()
	if _registered_sway:
		if _sway_driver != null and is_instance_valid(_sway_driver):
			_sway_driver.unregister(self)
		_registered_sway = false
	if _chop_tween != null and _chop_tween.is_valid():
		_chop_tween.kill()
	_chop_tween = null
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null
	if _canopy_fade_tween != null and _canopy_fade_tween.is_valid():
		_canopy_fade_tween.kill()
	_canopy_fade_tween = null

	var spr: Sprite2D = sprite if sprite != null else get_node_or_null("Sprite2D") as Sprite2D
	if spr != null:
		if spr.material != null and _saved_sway_mat == null:
			_saved_sway_mat = spr.material
		spr.material = null
		_refresh_stump_frame(spr)
	if _sil_shadow != null and is_instance_valid(_sil_shadow):
		_sil_shadow.visible = false
	if _chop_notch != null and is_instance_valid(_chop_notch):
		_chop_notch.visible = false
	if _understory != null and is_instance_valid(_understory):
		_understory.modulate.a = 0.45

	collision_layer = 0
	var trunk_collision: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if trunk_collision != null:
		trunk_collision.set_deferred(&"disabled", true)
	if fade_area != null and is_instance_valid(fade_area):
		fade_area.set_deferred(&"monitoring", false)
		fade_area.set_deferred(&"monitorable", false)
	if _chop_hurtbox != null and is_instance_valid(_chop_hurtbox):
		_chop_hurtbox.set_invulnerable(true)


func _build_falling_tree_sprite(prev_tex: Texture2D, prev_frame: int, vis_sc: Vector2 = Vector2.ZERO) -> Sprite2D:
	var eff_sc: Vector2 = vis_sc if vis_sc != Vector2.ZERO else _visual_scale()
	var pad_bot: float = _sheet_bottom_pad_px()
	var fall_sp: Sprite2D = Sprite2D.new()
	fall_sp.name = "FallingTreeSprite"
	fall_sp.texture = prev_tex
	var fw: int = maxi(1, prev_tex.get_width() / SHEET_FRAMES)
	var fh: int = prev_tex.get_height()
	var stump_world_h: float = 8.0 if young else 10.0
	var cut_from_bottom_px: int = maxi(4, roundi(stump_world_h / maxf(0.1, eff_sc.y)) + int(roundf(pad_bot)))
	var cut_crop_h: int = maxi(16, fh - cut_from_bottom_px)
	var f_idx: int = clampi(prev_frame, 0, SHEET_FRAMES - 1)
	var cut_pivot_y: float = (float(cut_crop_h) - float(fh) + pad_bot) * eff_sc.y
	fall_sp.region_enabled = true
	fall_sp.region_rect = Rect2(float(f_idx * fw), 0.0, float(fw), float(cut_crop_h))
	fall_sp.centered = true
	fall_sp.scale = eff_sc
	fall_sp.position = Vector2(0.0, cut_pivot_y)
	fall_sp.offset = Vector2(0.0, -float(cut_crop_h) * 0.5)
	fall_sp.z_index = 2
	fall_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return fall_sp


func _play_fall_animation(fall_dir_x: float, prev_tex: Texture2D, prev_frame: int, prev_scale: Vector2 = Vector2.ZERO) -> void:
	if DisplayServer.get_name() == "headless" or prev_tex == null:
		_is_falling = false
		return
	if _falling_sprite != null and is_instance_valid(_falling_sprite):
		_falling_sprite.queue_free()
		_falling_sprite = null
	if _fall_tween != null and _fall_tween.is_valid():
		_fall_tween.kill()
	_is_falling = true
	var vis_sc: Vector2 = prev_scale if prev_scale != Vector2.ZERO else _visual_scale()
	var fall_sp: Sprite2D = _build_falling_tree_sprite(prev_tex, prev_frame, vis_sc)
	var cut_crop_h: float = fall_sp.region_rect.size.y
	add_child(fall_sp)
	_falling_sprite = fall_sp

	_fall_tween = create_tween()
	_fall_tween.tween_property(fall_sp, "rotation", fall_dir_x * 1.46, FALL_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_fall_tween.tween_callback(func() -> void:
		if is_inside_tree() and get_parent() != null:
			var crown_dist: float = clampf(cut_crop_h * vis_sc.y * 0.52, 24.0, 108.0)
			ExplorationJuiceFx.spawn_tree_chop(get_parent(), global_position + Vector2(fall_dir_x * crown_dist, -2.0), variant, false, fall_dir_x)
	)
	_fall_tween.tween_property(fall_sp, "rotation", fall_dir_x * 1.38, 0.06)
	_fall_tween.tween_property(fall_sp, "rotation", fall_dir_x * 1.48, 0.06)
	_fall_tween.tween_callback(_spawn_log_pile)
	_fall_tween.tween_property(fall_sp, "modulate:a", 0.0, 0.34)
	_fall_tween.tween_callback(func() -> void:
		_is_falling = false
		if is_instance_valid(fall_sp):
			fall_sp.queue_free()
		if _falling_sprite == fall_sp:
			_falling_sprite = null
	)


## Menumbuhkan kembali pohon dari tunggul secara utuh.
func regrow_tree(animated: bool = true) -> void:
	_felled = false
	if not Engine.is_editor_hint():
		RainShelterDetector.invalidate_cache()
	_is_falling = false
	_chop_hp = chop_max_hits()
	_regrow_poll_accum = 0.0
	set_process(false)
	if _fall_tween != null and _fall_tween.is_valid():
		_fall_tween.kill()
	_fall_tween = null
	if _falling_sprite != null and is_instance_valid(_falling_sprite):
		_falling_sprite.queue_free()
	_falling_sprite = null
	if GameStateStore.ref != null:
		GameStateStore.ref.clear_world_cooldown(get_chop_cooldown_id())

	collision_layer = 1
	var trunk_collision: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if trunk_collision != null:
		trunk_collision.set_deferred(&"disabled", false)
	if fade_area != null and is_instance_valid(fade_area):
		fade_area.set_deferred(&"monitoring", true)
	if _chop_hurtbox != null and is_instance_valid(_chop_hurtbox):
		_chop_hurtbox.set_invulnerable(false)
	if _understory != null and is_instance_valid(_understory):
		_understory.modulate.a = 1.0
	if _chop_notch != null and is_instance_valid(_chop_notch):
		_chop_notch.visible = false
	if sprite != null and _saved_sway_mat != null:
		sprite.material = _saved_sway_mat

	_apply_variant()
	if _sil_shadow != null and is_instance_valid(_sil_shadow):
		_sil_shadow.visible = true

	if animated and sprite != null and DisplayServer.get_name() != "headless":
		if _chop_tween != null and _chop_tween.is_valid():
			_chop_tween.kill()
		var target_scale: Vector2 = _visual_scale()
		sprite.scale = target_scale * Vector2(0.45, 0.25)
		_chop_tween = create_tween()
		_chop_tween.tween_property(sprite, "scale", target_scale, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

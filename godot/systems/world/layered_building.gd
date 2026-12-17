class_name LayeredBuilding
extends Node2D
## Pengelola bangunan 4-layer ala Witchbrook (PorchFloor, Body, FrontRailing, Roof)
## dengan memudar atap 32% saat pemain lewat di belakang bangunan serta cahaya malam otomatis.

@export var roof_fade_alpha: float = 0.32
@export var shadow_specs: Array[Vector4] = []
@export var polish_bounds: Rect2 = Rect2()
@export var stairs_gap_x: Vector2 = Vector2.ZERO
@export var porch_light_pos: Vector2 = Vector2(256.0, 232.0)
@export var porch_light_scale: Vector2 = Vector2(1.15, 0.72)
@export var chimney_positions: PackedVector2Array = PackedVector2Array()
@export var lantern_pos: Vector2 = Vector2(-9999.0, -9999.0)
@export var has_dirt_apron: bool = true
@export var is_flipped_h: bool = false
@export var enable_window_glow: bool = true
@export var enable_ground_polish: bool = true
@export var enable_night_lights: bool = true
@export var porch_is_covered: bool = true
@export var shelter_level: int = 0
@export var extra_shelter_rects: Array[Rect2] = []

## Doll V2 memakai z_index 1..6 per bagian tubuh; atap harus di atasnya agar
## NPC yang lewat di belakang bangunan tidak tampak berdiri di atas atap.
const ROOF_MIN_Z: int = 7
static var _roof_opaque_top_cache: Dictionary = {}

var _roof_sprite: Sprite2D = null
var _body_sprite: Sprite2D = null
var _roof_fade_area: Area2D = null
var _roof_faded: bool = false
var _roof_tween: Tween = null
var _light_tween: Tween = null
var _force_tweens_in_headless: bool = false

var _window_glow: Sprite2D = null
var _curtain_overlay: Sprite2D = null
var _porch_light: Sprite2D = null
var _light_seed: String = ""
var _light_profile: String = "all_night"
var _light_tint: Color = Color(1.0, 0.86, 0.48, 1.0)
var _shadow_layer: _GroundShadowsNode = null


class _GroundShadowsNode extends Node2D:
	var specs: Array[Vector4] = []

	func _draw() -> void:
		var col: Color = Color(42.0 / 255.0, 28.0 / 255.0, 32.0 / 255.0, 58.0 / 255.0)
		for sp: Vector4 in specs:
			if sp.z <= 0.0 or sp.w <= 0.0:
				continue
			var pts: PackedVector2Array = PackedVector2Array()
			var segs: int = 16
			for si: int in segs:
				var ang: float = TAU * float(si) / float(segs)
				pts.append(Vector2(sp.x + cos(ang) * sp.z, sp.y + sin(ang) * sp.w))
			draw_colored_polygon(pts, col)


func _ready() -> void:
	add_to_group(RainShelterDetector.GROUP_LAYERED_BUILDING)
	_roof_sprite = get_node_or_null(^"Roof") as Sprite2D
	_body_sprite = get_node_or_null(^"Body/Sprite2D") as Sprite2D
	if _roof_sprite != null and _roof_sprite.z_index < ROOF_MIN_Z:
		_roof_sprite.z_index = ROOF_MIN_Z
	_roof_fade_area = get_node_or_null(^"RoofFadeArea") as Area2D
	if _roof_fade_area != null:
		_ensure_roof_fade_walk_behind()
		if not _roof_fade_area.body_entered.is_connected(_on_roof_area_entered):
			_roof_fade_area.body_entered.connect(_on_roof_area_entered)
		if not _roof_fade_area.body_exited.is_connected(_on_roof_area_exited):
			_roof_fade_area.body_exited.connect(_on_roof_area_exited)
	_setup_shadows()
	if enable_ground_polish:
		if polish_bounds.size.x > 0.0 and polish_bounds.size.y > 0.0:
			LayeredHousePolish.attach(self)
		else:
			BuildingGroundPolish.attach_to_layered_building(self)
	if enable_night_lights:
		_setup_night_lights()
	if _has_night_fx() and EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if GameStateStore.ref != null:
			_apply_night_immediate(GameStateStore.ref.world_hour)


func _exit_tree() -> void:
	if _roof_fade_area != null and is_instance_valid(_roof_fade_area):
		if _roof_fade_area.body_entered.is_connected(_on_roof_area_entered):
			_roof_fade_area.body_entered.disconnect(_on_roof_area_entered)
		if _roof_fade_area.body_exited.is_connected(_on_roof_area_exited):
			_roof_fade_area.body_exited.disconnect(_on_roof_area_exited)
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
	if _roof_tween != null and _roof_tween.is_valid():
		_roof_tween.kill()
	_roof_tween = null
	if _light_tween != null and _light_tween.is_valid():
		_light_tween.kill()
	_light_tween = null


func is_roof_faded() -> bool:
	return _roof_faded


## Mengembalikan zona lantai beranda/tritisan/kanopi yang benar-benar beratap di atas level berjalan Arka.
## RoofFadeArea (halaman belakang yang cuma tertutup sprite atap di layar) TIDAK pernah dianggap shelter.
func get_rain_shelter_rects(player_level: int = 0) -> Array[Rect2]:
	var out: Array[Rect2] = []
	if player_level != shelter_level:
		return out
	if porch_is_covered and polish_bounds.size.x > 0.0 and polish_bounds.size.y > 0.0:
		var low_name: String = String(name).to_lower()
		var uncovered_kind: bool = (
			low_name.contains("well")
			or low_name.contains("cave")
			or low_name.contains("mine")
			or low_name.contains("arena")
			or low_name.contains("tower")
			or low_name.contains("fountain")
		)
		if not uncovered_kind:
			var porch_spr: Sprite2D = get_node_or_null(^"PorchFloor") as Sprite2D
			var base_off: Vector2 = porch_spr.offset if porch_spr != null else Vector2.ZERO
			out.append(Rect2(base_off + polish_bounds.position + Vector2(-4.0, -4.0), polish_bounds.size + Vector2(8.0, 8.0)))
	for r: Rect2 in extra_shelter_rects:
		if r.size.x > 0.0 and r.size.y > 0.0:
			out.append(r)
	return out


func get_roof_sprite() -> Sprite2D:
	return _roof_sprite if _roof_sprite != null else get_node_or_null(^"Roof") as Sprite2D


func get_body_sprite() -> Sprite2D:
	return _body_sprite if _body_sprite != null else get_node_or_null(^"Body/Sprite2D") as Sprite2D


func _setup_shadows() -> void:
	if shadow_specs.is_empty():
		return
	_shadow_layer = get_node_or_null(^"GroundShadows") as _GroundShadowsNode
	if _shadow_layer == null:
		_shadow_layer = _GroundShadowsNode.new()
		_shadow_layer.name = "GroundShadows"
		_shadow_layer.z_index = -1
		add_child(_shadow_layer)
	_shadow_layer.specs = shadow_specs
	_shadow_layer.queue_redraw()


func _on_roof_area_entered(body: Node) -> void:
	if body != null and body.is_in_group(&"player"):
		_set_roof_faded(true)


func _on_roof_area_exited(body: Node) -> void:
	if body != null and body.is_in_group(&"player"):
		_set_roof_faded(false)


static func _get_roof_opaque_top_px(tex: Texture2D) -> int:
	if tex == null:
		return -1
	var key: String = tex.resource_path
	if not key.is_empty() and _roof_opaque_top_cache.has(key):
		return int(_roof_opaque_top_cache[key])
	var img: Image = tex.get_image()
	if img == null:
		return -1
	if img.is_compressed():
		img.decompress()
	var used: Rect2i = img.get_used_rect()
	var top_px: int = used.position.y if used.size.y > 0 else -1
	if not key.is_empty():
		_roof_opaque_top_cache[key] = top_px
	return top_px


## Menjamin zona walk-behind di balik dinding utara Body tertutup RoofFadeArea tanpa celah mati
## (tidak pernah meluas ke sisi depan bangunan karena batas bawah berhenti di tepi utara kolisi).
func _ensure_roof_fade_walk_behind() -> void:
	if _roof_fade_area == null or _roof_sprite == null or _roof_sprite.texture == null:
		return
	var body_node: Node2D = get_node_or_null(^"Body") as Node2D
	if body_node == null:
		return
	var col_top_local: float = 1e9
	for bch: Node in body_node.get_children():
		if bch is CollisionShape2D:
			var bcs: CollisionShape2D = bch as CollisionShape2D
			if bcs.disabled or bcs.shape == null:
				continue
			var br: Rect2 = bcs.shape.get_rect()
			var y_top: float = body_node.position.y + bcs.position.y + br.position.y
			if y_top < col_top_local:
				col_top_local = y_top
	if col_top_local > 1e8:
		return
	var top_px: int = _get_roof_opaque_top_px(_roof_sprite.texture)
	if top_px < 0:
		return
	var tex_h: float = _roof_sprite.texture.get_size().y
	var spr_tl_y: float = _roof_sprite.position.y + _roof_sprite.offset.y - (tex_h * 0.5 if _roof_sprite.centered else 0.0)
	var roof_top_local: float = spr_tl_y + float(top_px) * absf(_roof_sprite.scale.y)
	var overhang_h: float = col_top_local - roof_top_local
	if overhang_h < 16.0:
		return
	var fade_cs: CollisionShape2D = null
	for fch: Node in _roof_fade_area.get_children():
		if fch is CollisionShape2D and not (fch as CollisionShape2D).disabled and (fch as CollisionShape2D).shape is RectangleShape2D:
			fade_cs = fch as CollisionShape2D
			break
	if fade_cs == null:
		return
	var frect: RectangleShape2D = fade_cs.shape as RectangleShape2D
	var cur_top: float = _roof_fade_area.position.y + fade_cs.position.y - frect.size.y * 0.5
	var cur_bot: float = _roof_fade_area.position.y + fade_cs.position.y + frect.size.y * 0.5
	var target_bot: float = maxf(cur_bot, col_top_local + 2.0)
	var mid_overhang_y: float = maxf(roof_top_local + 10.0, col_top_local - overhang_h * 0.5)
	var target_top: float = minf(cur_top, mid_overhang_y - 4.0) if cur_top > mid_overhang_y else cur_top
	if target_bot <= cur_bot + 0.5 and target_top >= cur_top - 0.5:
		return
	var dup: RectangleShape2D = frect.duplicate() as RectangleShape2D
	dup.size.y = target_bot - target_top
	fade_cs.shape = dup
	fade_cs.position.y = (target_top + target_bot) * 0.5 - _roof_fade_area.position.y


func _set_roof_faded(active: bool) -> void:
	_roof_faded = active
	var rspr: Sprite2D = get_roof_sprite()
	if rspr == null:
		return
	var target_a: float = clampf(roof_fade_alpha, 0.1, 1.0) if active else 1.0
	if _roof_tween != null and _roof_tween.is_valid():
		_roof_tween.kill()
	if not is_inside_tree() or (DisplayServer.get_name() == "headless" and not _force_tweens_in_headless):
		rspr.modulate.a = target_a
		return
	_roof_tween = create_tween()
	_roof_tween.set_ignore_time_scale(true)
	_roof_tween.tween_property(rspr, "modulate:a", target_a, 0.18)


func _has_night_fx() -> bool:
	return _window_glow != null or _curtain_overlay != null or _porch_light != null


func _setup_night_lights() -> void:
	var bspr: Sprite2D = get_body_sprite()
	if bspr == null or bspr.texture == null:
		return
	var tex_path: String = bspr.texture.resource_path
	_light_seed = "%s|%d|%d" % [String(name), int(roundf(position.x / 8.0)), int(roundf(position.y / 8.0))]
	_light_profile = NightLightFx.classify_building_light_profile(tex_path, String(name))
	_light_tint = NightLightFx.building_warm_tint(_light_seed)
	if enable_window_glow:
		if DisplayServer.get_name() == "headless":
			_on_window_glow_ready(NightLightFx.window_glow_for(bspr.texture))
		else:
			NightLightFx.request_window_glow(bspr.texture, _on_window_glow_ready)
	_porch_light = Sprite2D.new()
	_porch_light.name = "PorchLight"
	_porch_light.position = porch_light_pos
	_porch_light.texture = NightLightFx.radial_light_texture()
	_porch_light.scale = porch_light_scale
	_porch_light.z_index = 4
	_porch_light.material = NightLightFx.additive_light_material()
	_porch_light.modulate = Color(_light_tint.r, _light_tint.g, _light_tint.b, 0.0)
	_porch_light.visible = false
	add_child(_porch_light)


func _on_window_glow_ready(wtex: Texture2D) -> void:
	var bspr: Sprite2D = get_body_sprite()
	if wtex == null or bspr == null or not is_instance_valid(bspr) or _window_glow != null:
		return
	_window_glow = Sprite2D.new()
	_window_glow.name = "WindowGlow"
	_window_glow.texture = wtex
	_window_glow.centered = bspr.centered
	_window_glow.offset = bspr.offset
	_window_glow.flip_h = bspr.flip_h
	_window_glow.material = NightLightFx.unshaded_material()
	var wg_tint: Color = Color.WHITE.lerp(_light_tint, 0.35)
	_window_glow.modulate = Color(wg_tint.r, wg_tint.g, wg_tint.b, 0.0)
	_window_glow.visible = false
	bspr.add_child(_window_glow)

	_curtain_overlay = Sprite2D.new()
	_curtain_overlay.name = "CurtainSway"
	_curtain_overlay.texture = wtex
	_curtain_overlay.centered = bspr.centered
	_curtain_overlay.offset = bspr.offset
	_curtain_overlay.flip_h = bspr.flip_h
	_curtain_overlay.material = BuildingProp._get_pooled_curtain_mat(float(abs(name.hash()) % 628) / 100.0)
	_curtain_overlay.modulate.a = 0.0
	_curtain_overlay.visible = false
	bspr.add_child(_curtain_overlay)
	if is_inside_tree() and GameStateStore.ref != null:
		_apply_night_immediate(GameStateStore.ref.world_hour)


func _compute_light_factor(hour: float) -> float:
	var rain_w: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
	if WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain" and rain_w < 0.25:
		rain_w = maxf(rain_w, 0.35)
	return NightLightFx.building_light_factor(hour, _light_seed, _light_profile, rain_w)


func _on_weather_changed(_mode: StringName) -> void:
	if GameStateStore.ref != null:
		_on_time_changed(GameStateStore.ref.world_hour)


func _apply_night_immediate(hour: float) -> void:
	var k: float = _compute_light_factor(hour)
	var is_on: bool = k > 0.02
	if _window_glow != null:
		_window_glow.visible = is_on
		_window_glow.modulate.a = k * 0.92
	if _porch_light != null:
		_porch_light.visible = is_on
		_porch_light.modulate = Color(_light_tint.r, _light_tint.g, _light_tint.b, k * 0.36)
	if _curtain_overlay != null:
		_curtain_overlay.visible = is_on
		_curtain_overlay.modulate.a = k


func _on_time_changed(hour: float) -> void:
	if not _has_night_fx() or not is_inside_tree():
		return
	if DisplayServer.get_name() == "headless" and not _force_tweens_in_headless:
		_apply_night_immediate(hour)
		return
	var k: float = _compute_light_factor(hour)
	var is_on: bool = k > 0.02
	if _light_tween != null and _light_tween.is_valid():
		_light_tween.kill()
	_light_tween = create_tween()
	_light_tween.set_ignore_time_scale(true)
	_light_tween.set_parallel(true)
	if _window_glow != null:
		_window_glow.visible = is_on or _window_glow.modulate.a > 0.01
		_light_tween.tween_property(_window_glow, "modulate:a", k * 0.92, 1.15)
	if _porch_light != null:
		_porch_light.visible = is_on or _porch_light.modulate.a > 0.01
		_light_tween.tween_property(_porch_light, "modulate:a", k * 0.36, 1.0)
	if _curtain_overlay != null:
		_curtain_overlay.visible = is_on
		_light_tween.tween_property(_curtain_overlay, "modulate:a", k, 1.35)

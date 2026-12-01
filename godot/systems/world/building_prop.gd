@tool
class_name BuildingProp
extends StaticBody2D

@onready var sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D
@onready var fade_area: Area2D = get_node_or_null("FadeArea") as Area2D

var _fade_tween: Tween = null
var _window_glow: Sprite2D = null
var _porch_light: PointLight2D = null


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if fade_area != null:
		fade_area.body_entered.connect(_on_fade_entered)
		fade_area.body_exited.connect(_on_fade_exited)
	_setup_night_lights()
	NightLightFx.ensure_occluders_for_body(self)
	if EventsBus.ref != null:
		EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
	if GameStateStore.ref != null:
		_on_time_changed(GameStateStore.ref.world_hour)


func _setup_night_lights() -> void:
	if sprite == null or sprite.texture == null:
		return
	var tex_path: String = sprite.texture.resource_path
	if not NightLightFx.is_lit_building_path(tex_path) and not NightLightFx.is_lit_building_path(scene_file_path):
		return
	var wtex: Texture2D = NightLightFx.window_glow_for(sprite.texture)
	if wtex != null:
		_window_glow = Sprite2D.new()
		_window_glow.name = "WindowGlow"
		_window_glow.texture = wtex
		_window_glow.offset = sprite.offset
		_window_glow.material = NightLightFx.unshaded_material()
		_window_glow.visible = false
		sprite.add_child(_window_glow)
	_porch_light = PointLight2D.new()
	_porch_light.name = "PorchLight"
	_porch_light.position = Vector2(0.0, -14.0)
	_porch_light.color = Color(1.0, 0.80, 0.44, 1.0)
	_porch_light.texture = NightLightFx.radial_light_texture()
	_porch_light.texture_scale = 0.85
	_porch_light.shadow_enabled = true
	_porch_light.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	_porch_light.shadow_filter_smooth = 1.5
	_porch_light.enabled = false
	add_child(_porch_light)


func _on_time_changed(hour: float) -> void:
	var k: float = NightLightFx.night_factor(hour)
	var is_on: bool = k > 0.02
	if _window_glow != null:
		_window_glow.visible = is_on
		_window_glow.modulate = Color(1.0, 1.0, 1.0, k * 0.92)
	if _porch_light != null:
		_porch_light.enabled = is_on
		_porch_light.energy = k * 0.65


func _on_fade_entered(body: Node) -> void:
	if body.is_in_group(&"player"):
		_tween_alpha(0.45)


func _on_fade_exited(body: Node) -> void:
	if body.is_in_group(&"player"):
		_tween_alpha(1.0)


func _tween_alpha(target_a: float) -> void:
	if sprite == null:
		return
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(sprite, "modulate:a", target_a, 0.16)

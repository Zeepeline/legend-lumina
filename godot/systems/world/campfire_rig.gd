class_name CampfireRig
extends Node2D
## Rig api unggun pixel-art untuk bandit_campfire.png:
## lidah api menari 1-px, percikan bara naik, asap tipis hangat, dan cahaya PointLight2D berkedip.

const REDRAW_STEP: float = 0.05

var _time: float = 0.0
var _redraw_accum: float = 0.0
var _phase: float = 0.0
var _light: PointLight2D = null
var _embers: CPUParticles2D = null
var _smoke: CPUParticles2D = null
var _vis_notifier: VisibleOnScreenNotifier2D = null
var _high_quality: bool = true
var _on_screen: bool = true


func _ready() -> void:
	name = "CampfireRig"
	z_index = 1
	_phase = fmod(absf(global_position.x * 0.09 + global_position.y * 0.13), TAU)
	_build_fx()
	_attach_cooking_spot()
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisibilityNotifier"
	_vis_notifier.rect = Rect2(-150.0, -150.0, 300.0, 300.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	_on_screen = _vis_notifier.is_on_screen()
	_refresh_fx()


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_screen_entered() -> void:
	_on_screen = true
	_refresh_fx()


func _on_screen_exited() -> void:
	_on_screen = false
	_refresh_fx()


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_refresh_fx()


func _refresh_fx() -> void:
	var active: bool = _high_quality and _on_screen
	_set_fx_active(active)
	queue_redraw()


func _set_fx_active(active: bool) -> void:
	set_process(active)
	if _light != null:
		_light.enabled = active
	if _embers != null:
		_embers.emitting = active
	if _smoke != null:
		_smoke.emitting = active
	if active:
		queue_redraw()


func _attach_cooking_spot() -> void:
	if get_node_or_null("CookingSpot") != null:
		return
	var spot: CookingSpot = CookingSpot.new()
	spot.name = "CookingSpot"
	spot.station_title_key = "ui_cook_campfire_title"
	spot.interact_radius = 26.0
	add_child(spot)


func _build_fx() -> void:
	_light = PointLight2D.new()
	_light.name = "FireLight"
	_light.position = Vector2(0.0, -4.0)
	_light.color = Color(1.0, 0.64, 0.28, 1.0)
	_light.texture = NightLightFx.radial_light_texture()
	_light.texture_scale = 0.92
	_light.energy = 0.72
	add_child(_light)

	_smoke = CPUParticles2D.new()
	_smoke.name = "SmokeFx"
	_smoke.position = Vector2(0.0, -8.0)
	_smoke.amount = 6
	_smoke.lifetime = 1.6
	_smoke.direction = Vector2(0.25, -1.0)
	_smoke.spread = 18.0
	_smoke.gravity = Vector2(4.0, -6.0)
	_smoke.initial_velocity_min = 6.0
	_smoke.initial_velocity_max = 11.0
	_smoke.scale_amount_min = 2.0
	_smoke.scale_amount_max = 3.6
	_smoke.color = Color(0.68, 0.64, 0.60, 0.24)
	add_child(_smoke)

	_embers = CPUParticles2D.new()
	_embers.name = "EmberFx"
	_embers.position = Vector2(0.0, -5.0)
	_embers.amount = 7
	_embers.lifetime = 1.05
	_embers.direction = Vector2(0.0, -1.0)
	_embers.spread = 32.0
	_embers.gravity = Vector2(3.0, -10.0)
	_embers.initial_velocity_min = 10.0
	_embers.initial_velocity_max = 20.0
	_embers.scale_amount_min = 1.0
	_embers.scale_amount_max = 1.8
	_embers.color = Color(1.0, 0.76, 0.26, 0.92)
	add_child(_embers)


func _process(delta: float) -> void:
	_time += delta
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _light != null:
		var t: float = _time + _phase
		_light.energy = 0.68 + 0.14 * sin(t * 7.3) + 0.06 * sin(t * 15.1)
	queue_redraw()


func _draw() -> void:
	var t: float = _time + _phase
	var sway_a: float = roundf(sin(t * 7.5) * 1.2)
	var sway_b: float = roundf(sin(t * 10.8 + 1.4) * 1.0)
	var tall: float = roundf(sin(t * 9.2) * 1.5)

	# Lapisan api luar (oranye hangat)
	draw_rect(Rect2(-4.0, -5.0, 8.0, 4.0), Color(0.95, 0.36, 0.12, 0.85))
	draw_rect(Rect2(-3.0 + sway_a * 0.5, -8.0 - tall * 0.5, 6.0, 4.0), Color(0.98, 0.48, 0.14, 0.88))
	draw_rect(Rect2(-1.0 + sway_a, -11.0 - tall, 3.0, 3.0), Color(1.0, 0.62, 0.18, 0.85))

	# Inti api kuning-krem terang
	draw_rect(Rect2(-2.0, -5.0, 4.0, 3.0), Color(1.0, 0.84, 0.32, 0.94))
	draw_rect(Rect2(-1.0 + sway_b * 0.5, -7.0 - tall * 0.4, 2.0, 3.0), Color(1.0, 0.96, 0.68, 0.95))
	# Percikan lidah puncak
	if sin(t * 12.0) > 0.2:
		draw_rect(Rect2(sway_b, -13.0 - tall, 1.0, 2.0), Color(1.0, 0.82, 0.30, 0.85))

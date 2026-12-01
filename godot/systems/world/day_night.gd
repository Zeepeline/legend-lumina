class_name DayNightController
extends CanvasModulate
## Pengatur pencahayaan siang-malam dan nuansa bioma (termasuk keteduhan Hutan Dalam & Rawa Senja).

const BIOME_TINTS: Dictionary = {
	&"deepwood": Color(0.56, 0.66, 0.62, 1.0),
	&"swamp": Color(0.78, 0.82, 0.74, 1.0),
	&"forest": Color(0.91, 0.95, 0.91, 1.0),
	&"kbawah": Color(0.85, 0.85, 0.92, 1.0),
}

var _tint_tween: Tween = null
var _lamp_lights: Array[Dictionary] = []


func _ready() -> void:
	if EventsBus.ref != null:
		EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		EventsBus.ref.map_changed.connect(_on_map_changed)
	_apply_tint(GameStateStore.ref.world_hour, false)
	call_deferred(&"_scan_street_lamps")


func _process(_delta: float) -> void:
	if _lamp_lights.is_empty():
		return
	var t: float = float(Time.get_ticks_msec()) * 0.005
	for entry: Dictionary in _lamp_lights:
		var lt: PointLight2D = entry["light"] as PointLight2D
		if lt == null or not is_instance_valid(lt) or not lt.enabled:
			continue
		var base_e: float = float(entry["base_e"])
		var ph: float = float(entry["phase"])
		lt.energy = base_e + 0.05 * sin(t + ph)


func _on_time_changed(hour: float) -> void:
	_apply_tint(hour, false)
	_update_street_lamps(hour)


func _on_map_changed(_path: String, _spawn: StringName) -> void:
	_apply_tint(GameStateStore.ref.world_hour, true)
	call_deferred(&"_scan_street_lamps")


func _scan_street_lamps() -> void:
	_lamp_lights.clear()
	var wr: Node = get_parent()
	if wr == null:
		return
	var light_positions: Array[Vector2] = []
	var queue: Array[Node] = [wr]
	while not queue.is_empty():
		var cur: Node = queue.pop_back()
		for ch: Node in cur.get_children():
			queue.append(ch)
		if cur is PointLight2D and String(cur.name).begins_with("CrystalLight"):
			var crystal_light: PointLight2D = cur as PointLight2D
			crystal_light.shadow_enabled = true
			crystal_light.shadow_filter = Light2D.SHADOW_FILTER_PCF5
			crystal_light.shadow_filter_smooth = 1.5
			light_positions.append(crystal_light.global_position)
		if cur is Sprite2D:
			var spr: Sprite2D = cur as Sprite2D
			if spr.texture != null and spr.texture.resource_path.to_lower().contains("lamp"):
				var top_y: float = spr.offset.y - float(spr.texture.get_height()) * 0.34
				var lt: PointLight2D = spr.get_node_or_null("NightLampLight") as PointLight2D
				if lt == null:
					lt = PointLight2D.new()
					lt.name = "NightLampLight"
					lt.position = Vector2(0.0, top_y)
					lt.color = Color(1.0, 0.80, 0.44, 1.0)
					lt.texture = NightLightFx.radial_light_texture()
					lt.texture_scale = 0.95
					lt.enabled = false
					spr.add_child(lt)
				lt.shadow_enabled = true
				lt.shadow_filter = Light2D.SHADOW_FILTER_PCF5
				lt.shadow_filter_smooth = 1.5

				var glow: Sprite2D = spr.get_node_or_null("NightLampGlow") as Sprite2D
				if glow == null:
					glow = Sprite2D.new()
					glow.name = "NightLampGlow"
					glow.position = Vector2(0.0, top_y)
					glow.texture = NightLightFx.radial_light_texture()
					glow.scale = Vector2(0.14, 0.14)
					glow.material = NightLightFx.unshaded_material()
					glow.visible = false
					spr.add_child(glow)

				_lamp_lights.append({
					"light": lt,
					"glow": glow,
					"base_e": 0.0,
					"phase": fmod(absf(spr.global_position.x * 0.13 + spr.global_position.y * 0.07), TAU),
				})
				light_positions.append(lt.global_position)
	NightLightFx.ensure_occluders_near(wr, light_positions)
	if GameStateStore.ref != null:
		_update_street_lamps(GameStateStore.ref.world_hour)


func _update_street_lamps(hour: float) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var k: float = 0.0 if (gs != null and gs.is_indoor) else NightLightFx.night_factor(hour)
	var is_on: bool = k > 0.02
	for entry: Dictionary in _lamp_lights:
		var lt: PointLight2D = entry["light"] as PointLight2D
		var glow: Sprite2D = entry["glow"] as Sprite2D
		if lt != null and is_instance_valid(lt):
			lt.enabled = is_on
			var be: float = k * 0.72
			entry["base_e"] = be
			lt.energy = be
		if glow != null and is_instance_valid(glow):
			glow.visible = is_on
			glow.modulate = Color(1.0, 0.86, 0.48, k * 0.72)


func _apply_tint(hour: float, smooth: bool) -> void:
	var target: Color = _compute_target_color(hour)
	if not smooth or not is_inside_tree():
		color = target
		return
	if _tint_tween != null and _tint_tween.is_valid():
		_tint_tween.kill()
	_tint_tween = create_tween()
	_tint_tween.tween_property(self, "color", target, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _compute_target_color(hour: float) -> Color:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return Color.WHITE
	if gs.is_indoor:
		return Color.WHITE
	if gs.is_dark_cave:
		return Color(0.28, 0.26, 0.38, 1.0)
	var base_c: Color = _color_for_hour(hour)
	if WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain":
		var rain_c: Color = Color(0.78, 0.84, 0.94, 1.0)
		base_c = Color(base_c.r * rain_c.r, base_c.g * rain_c.g, base_c.b * rain_c.b, 1.0)
	var rid: StringName = WorldLayout.id_from_path(gs.current_map)
	if BIOME_TINTS.has(rid):
		var bt: Color = BIOME_TINTS[rid] as Color
		return Color(base_c.r * bt.r, base_c.g * bt.g, base_c.b * bt.b, 1.0)
	return base_c


func _color_for_hour(h: float) -> Color:
	var day_c: Color = Color(1.0, 0.99, 0.96)
	var dusk_c: Color = Color(1.0, 0.82, 0.65)
	var night_c: Color = Color(0.46, 0.50, 0.72)
	var dawn_c: Color = Color(0.92, 0.80, 0.72)
	if h >= 7.0 and h < 16.0:
		return day_c
	if h >= 16.0 and h < 18.5:
		return day_c.lerp(dusk_c, (h - 16.0) / 2.5)
	if h >= 18.5 and h < 20.0:
		return dusk_c.lerp(night_c, (h - 18.5) / 1.5)
	if h >= 20.0 or h < 5.0:
		return night_c
	if h >= 5.0 and h < 6.0:
		return night_c.lerp(dawn_c, h - 5.0)
	return dawn_c.lerp(day_c, h - 6.0)

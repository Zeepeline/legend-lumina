class_name DayNightController
extends CanvasModulate
## Pengatur pencahayaan siang-malam dan nuansa bioma (termasuk keteduhan Hutan Dalam & Rawa Senja).

const BIOME_TINTS: Dictionary = {
	&"deepwood": Color(0.56, 0.66, 0.62, 1.0),
	&"swamp": Color(0.78, 0.82, 0.74, 1.0),
	&"forest": Color(0.91, 0.95, 0.91, 1.0),
	&"kbawah": Color(0.85, 0.85, 0.92, 1.0),
}

const LAMP_TICK_INTERVAL: float = 0.066
const LAMP_CULL_MARGIN: float = 180.0

var _tint_tween: Tween = null
var _lamp_lights: Array[Dictionary] = []
var _last_rain_w: float = -1.0
var _lamp_tick_accum: float = 0.0
var _lamps_want_on: bool = false


func _ready() -> void:
	if EventsBus.ref != null:
		EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		EventsBus.ref.map_changed.connect(_on_map_changed)
		EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)
		if EventsBus.ref.has_signal(&"weather_changed"):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed"):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	var start_hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	_apply_tint(start_hour, false)
	call_deferred(&"_scan_street_lamps")
	call_deferred(&"_ensure_rain_puddles")


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.map_changed.is_connected(_on_map_changed):
			EventsBus.ref.map_changed.disconnect(_on_map_changed)
		if EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
			EventsBus.ref.enemy_defeated.disconnect(_on_enemy_defeated)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _ensure_rain_puddles() -> void:
	var wr: Node = get_parent()
	if wr == null or wr.get_node_or_null("RainPuddles") != null:
		return
	var puddles: RainPuddles = RainPuddles.new()
	wr.add_child(puddles)


func _on_weather_changed(_mode: StringName) -> void:
	if GameStateStore.ref != null:
		_apply_tint(GameStateStore.ref.world_hour, false)
		_update_street_lamps(GameStateStore.ref.world_hour)


func _on_quality_changed(_high: bool) -> void:
	if GameStateStore.ref != null:
		_apply_tint(GameStateStore.ref.world_hour, true)


func _on_enemy_defeated(_enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	if GameStateStore.ref != null:
		_apply_tint(GameStateStore.ref.world_hour, true)


func _process(delta: float) -> void:
	_lamp_tick_accum += delta
	if _lamp_tick_accum < LAMP_TICK_INTERVAL:
		return
	_lamp_tick_accum = 0.0
	var rain_w: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
	if absf(rain_w - _last_rain_w) > 0.015:
		_last_rain_w = rain_w
		if GameStateStore.ref != null:
			_apply_tint(GameStateStore.ref.world_hour, false)
			_update_street_lamps(GameStateStore.ref.world_hour)
	if _lamp_lights.is_empty():
		return
	var vp: Viewport = get_viewport()
	var cam: Camera2D = vp.get_camera_2d() if vp != null else null
	var cull: bool = cam != null and cam.zoom.x > 0.0 and cam.zoom.y > 0.0
	var cam_center: Vector2 = Vector2.ZERO
	var half: Vector2 = Vector2.ZERO
	if cull:
		cam_center = cam.get_screen_center_position()
		half = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(LAMP_CULL_MARGIN, LAMP_CULL_MARGIN)
	var t: float = float(Time.get_ticks_msec()) * 0.005
	var write_i: int = 0
	var total: int = _lamp_lights.size()
	for read_i: int in total:
		var entry: Dictionary = _lamp_lights[read_i]
		var raw_lt: Variant = entry.get("light")
		if not is_instance_valid(raw_lt):
			continue
		_lamp_lights[write_i] = entry
		write_i += 1
		var is_crystal: bool = bool(entry.get("is_crystal", false))
		var want_on: bool = true if is_crystal else _lamps_want_on
		if raw_lt is PointLight2D:
			var lt: PointLight2D = raw_lt as PointLight2D
			if not want_on:
				if lt.enabled:
					lt.enabled = false
				continue
			if cull:
				var d: Vector2 = (cam_center - lt.global_position).abs()
				var near: bool = d.x <= half.x and d.y <= half.y
				if lt.enabled != near:
					lt.enabled = near
				if not near:
					continue
			elif not lt.enabled:
				lt.enabled = true
			lt.energy = float(entry["base_e"]) + 0.05 * sin(t + float(entry["phase"]))
		elif raw_lt is Sprite2D:
			var pool: Sprite2D = raw_lt as Sprite2D
			if not want_on:
				if pool.visible:
					pool.visible = false
				continue
			if cull:
				var d2: Vector2 = (cam_center - pool.global_position).abs()
				var near2: bool = d2.x <= half.x and d2.y <= half.y
				if pool.visible != near2:
					pool.visible = near2
				if not near2:
					continue
			elif not pool.visible:
				pool.visible = true
			pool.modulate.a = clampf(float(entry["base_e"]) + 0.03 * sin(t + float(entry["phase"])), 0.0, 1.0)
	if write_i < total:
		_lamp_lights.resize(write_i)


func _on_time_changed(hour: float) -> void:
	_apply_tint(hour, false)
	_update_street_lamps(hour)


func _on_map_changed(_path: String, _spawn: StringName) -> void:
	_lamp_lights.clear()
	if GameStateStore.ref != null:
		_apply_tint(GameStateStore.ref.world_hour, true)
	call_deferred(&"_scan_street_lamps")


func _scan_street_lamps() -> void:
	_lamp_lights.clear()
	var wr: Node = get_parent()
	if wr == null:
		return
	var crystal_positions: Array[Vector2] = []
	var queue: Array[Node] = [wr]
	while not queue.is_empty():
		var cur: Node = queue.pop_back()
		for ch: Node in cur.get_children():
			queue.append(ch)
		if cur is PointLight2D and String(cur.name).begins_with("CrystalLight"):
			var crystal_light: PointLight2D = cur as PointLight2D
			crystal_light.shadow_enabled = true
			crystal_light.shadow_filter = Light2D.SHADOW_FILTER_NONE
			var cglow: Sprite2D = crystal_light.get_node_or_null("CrystalGlow") as Sprite2D
			if cglow == null:
				cglow = Sprite2D.new()
				cglow.name = "CrystalGlow"
				cglow.texture = NightLightFx.radial_light_texture()
				cglow.scale = Vector2(0.32, 0.32)
				var cmat: CanvasItemMaterial = CanvasItemMaterial.new()
				cmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
				cmat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
				cglow.material = cmat
				cglow.modulate = Color(0.45, 0.90, 1.0, 0.38)
				crystal_light.add_child(cglow)
			_lamp_lights.append({
				"light": crystal_light,
				"glow": cglow,
				"base_e": crystal_light.energy,
				"phase": fmod(absf(crystal_light.global_position.x * 0.09 + crystal_light.global_position.y * 0.11), TAU),
				"is_crystal": true,
			})
			crystal_positions.append(crystal_light.global_position)
		if cur is Sprite2D:
			var spr: Sprite2D = cur as Sprite2D
			if spr.texture != null and spr.texture.resource_path.to_lower().contains("lamp"):
				var tw: float = float(spr.texture.get_width())
				var th: float = float(spr.texture.get_height())
				var lamp_center: Vector2 = (
					Vector2(spr.offset.x, spr.offset.y - th * 0.28)
					if spr.centered
					else Vector2(spr.offset.x + tw * 0.5, spr.offset.y + th * 0.22)
				)
				var pool: Sprite2D = spr.get_node_or_null("NightLampLight") as Sprite2D
				if pool == null:
					var old_pl: Node = spr.get_node_or_null("NightLampLight")
					if old_pl != null:
						old_pl.queue_free()
					pool = Sprite2D.new()
					pool.name = "NightLampLight"
					pool.position = lamp_center
					pool.texture = NightLightFx.radial_light_texture()
					pool.scale = Vector2(0.95, 0.72)
					pool.z_index = 4
					pool.material = NightLightFx.additive_light_material()
					pool.modulate = Color(1.0, 0.80, 0.44, 0.0)
					pool.visible = false
					spr.add_child(pool)
				else:
					pool.position = lamp_center

				var glow: Sprite2D = spr.get_node_or_null("NightLampGlow") as Sprite2D
				if glow == null:
					glow = Sprite2D.new()
					glow.name = "NightLampGlow"
					glow.position = lamp_center
					glow.texture = NightLightFx.radial_light_texture()
					glow.scale = Vector2(0.16, 0.16)
					glow.material = NightLightFx.additive_light_material()
					glow.visible = false
					spr.add_child(glow)
				else:
					glow.position = lamp_center

				_lamp_lights.append({
					"light": pool,
					"glow": glow,
					"base_e": 0.0,
					"phase": fmod(absf(spr.global_position.x * 0.13 + spr.global_position.y * 0.07), TAU),
				})
	if not crystal_positions.is_empty():
		NightLightFx.ensure_occluders_near(wr, crystal_positions)
	if GameStateStore.ref != null:
		_update_street_lamps(GameStateStore.ref.world_hour)


func _update_street_lamps(hour: float) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var rain_w: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
	var k: float = 0.0 if (gs != null and gs.is_indoor) else clampf(maxf(NightLightFx.night_factor(hour), rain_w * 0.52), 0.0, 1.0)
	var is_on: bool = k > 0.02
	_lamps_want_on = is_on
	var vp: Viewport = get_viewport()
	var cam: Camera2D = vp.get_camera_2d() if vp != null else null
	var cull: bool = cam != null and cam.zoom.x > 0.0 and cam.zoom.y > 0.0
	var cam_center: Vector2 = Vector2.ZERO
	var half: Vector2 = Vector2.ZERO
	if cull:
		cam_center = cam.get_screen_center_position()
		half = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(LAMP_CULL_MARGIN, LAMP_CULL_MARGIN)
	var alive: Array[Dictionary] = []
	var pruned: bool = false
	for entry: Dictionary in _lamp_lights:
		var raw_lt: Variant = entry.get("light")
		var raw_glow: Variant = entry.get("glow")
		var lt_ok: bool = is_instance_valid(raw_lt)
		var glow_ok: bool = is_instance_valid(raw_glow)
		if not lt_ok and not glow_ok:
			pruned = true
			continue
		alive.append(entry)
		if bool(entry.get("is_crystal", false)):
			continue
		if lt_ok:
			var near: bool = true
			if is_on and cull and raw_lt is Node2D:
				var d: Vector2 = (cam_center - (raw_lt as Node2D).global_position).abs()
				near = d.x <= half.x and d.y <= half.y
			if raw_lt is PointLight2D:
				var lt: PointLight2D = raw_lt as PointLight2D
				lt.enabled = is_on and near
				var be: float = k * 0.72
				entry["base_e"] = be
				lt.energy = be
			elif raw_lt is Sprite2D:
				var pool_s: Sprite2D = raw_lt as Sprite2D
				pool_s.visible = is_on and near
				var pa: float = k * 0.42
				entry["base_e"] = pa
				pool_s.modulate = Color(1.0, 0.80, 0.44, pa)
		if glow_ok:
			var glow: Sprite2D = raw_glow as Sprite2D
			if glow != null:
				glow.visible = is_on
				glow.modulate = Color(1.0, 0.86, 0.48, k * 0.72)
	if pruned:
		_lamp_lights = alive


func _apply_tint(hour: float, smooth: bool) -> void:
	var target: Color = _compute_target_color(hour)
	if not smooth or not is_inside_tree():
		color = target
		return
	if _tint_tween != null and _tint_tween.is_valid():
		_tint_tween.kill()
	_tint_tween = create_tween()
	_tint_tween.tween_property(self, "color", target, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _active_region_id(gs: GameStateStore) -> StringName:
	if SceneService.ref != null and SceneService.ref.get_benua_world() != null:
		var pl: Node2D = SceneService.ref.get_current_player()
		if pl != null and is_instance_valid(pl):
			var at_rid: StringName = WorldLayout.region_at(pl.global_position)
			if at_rid != &"":
				return at_rid
	return WorldLayout.id_from_path(gs.current_map) if gs != null else &"village"


func _compute_target_color(hour: float) -> Color:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return Color.WHITE
	if gs.is_indoor:
		var map_file: String = gs.current_map.get_file().get_basename().to_lower()
		if map_file in [
			"home", "home_gallery", "linahome", "inn", "elderhome",
			"kinn", "arsip", "temple", "arena",
			"cathedral_hall", "balai_dewan", "clinic_kitchen", "garnisun_hall",
		]:
			if not gs.visual_quality_high:
				return Color(0.84, 0.81, 0.80, 1.0)
			# Ambient indoor teduh dinamis agar PointLight2D & real shadow LightOccluder2D terlihat nyata
			var day_in: Color = Color(0.74, 0.71, 0.70, 1.0)
			var dusk_in: Color = Color(0.68, 0.60, 0.56, 1.0)
			var night_in: Color = Color(0.54, 0.53, 0.62, 1.0)
			if hour >= 7.0 and hour < 16.0:
				return day_in
			if hour >= 16.0 and hour < 18.5:
				return day_in.lerp(dusk_in, (hour - 16.0) / 2.5)
			if hour >= 18.5 and hour < 20.0:
				return dusk_in.lerp(night_in, (hour - 18.5) / 1.5)
			if hour >= 20.0 or hour < 5.0:
				return night_in
			return night_in.lerp(day_in, (hour - 5.0) / 2.0)
		return Color.WHITE
	if gs.is_dark_cave:
		return Color(0.28, 0.26, 0.38, 1.0)
	var base_c: Color = _color_for_hour(hour)
	var rain_w: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
	if rain_w > 0.005:
		var rain_c: Color = Color.WHITE.lerp(Color(0.78, 0.84, 0.94, 1.0), rain_w)
		base_c = Color(base_c.r * rain_c.r, base_c.g * rain_c.g, base_c.b * rain_c.b, 1.0)
	var rid: StringName = _active_region_id(gs)
	if BIOME_TINTS.has(rid):
		var bt: Color = BIOME_TINTS[rid] as Color
		if rid == &"deepwood" and bool(gs.flags.get("boss_slaver_captain", false)) and bool(gs.flags.get("boss_squeen", false)):
			bt = bt.lerp(Color.WHITE, 0.42)
		elif rid == &"swamp" and bool(gs.flags.get("boss_witch", false)):
			bt = bt.lerp(Color.WHITE, 0.45)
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

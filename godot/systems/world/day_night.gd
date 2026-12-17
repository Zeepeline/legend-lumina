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
const FLICKER_TIME_WRAP_MSEC: int = 6283185
const LAMP_WARM_COLOR: Color = Color(1.0, 0.78, 0.38, 1.0)
const LAMP_CRYSTAL_COLOR: Color = Color(0.45, 0.90, 1.0, 1.0)
const CHUNK_RESCAN_INTERVAL: float = 1.0

static var _active_lamp_positions: PackedVector2Array = PackedVector2Array()
static var _active_lamp_colors: PackedColorArray = PackedColorArray()
static var _active_lamp_energies: PackedFloat32Array = PackedFloat32Array()
static var _active_lamp_is_crystal: PackedByteArray = PackedByteArray()


## Sub-lapisan ringan ngengat piksel 1-2 px di sekitar lampu jalan pada malam cerah.
## Tidur penuh (set_process(false), visible = false -> 0% CPU) saat siang, hujan, indoor, atau Mode Hemat.
class _LampMothsLayer extends Node2D:
	const MOTH_REDRAW_STEP: float = 0.066
	const MOTH_BODY_COLOR: Color = Color(1.0, 0.95, 0.76, 0.94)
	const MOTH_WING_COLOR: Color = Color(1.0, 0.83, 0.46, 0.66)

	var _active: bool = false
	var _time: float = 0.0
	var _accum: float = 0.0
	var _redraw_count: int = 0

	func _ready() -> void:
		name = "LampMothsLayer"
		z_index = 18
		z_as_relative = false
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		material = NightLightFx.unshaded_material()
		visible = false
		set_process(false)

	func set_moths_active(enable: bool) -> void:
		if _active == enable:
			return
		_active = enable
		visible = enable
		set_process(enable)
		if enable:
			_accum = MOTH_REDRAW_STEP
			queue_redraw()

	func get_redraw_count() -> int:
		return _redraw_count

	func _process(delta: float) -> void:
		if not _active:
			set_process(false)
			return
		if not is_finite(delta) or delta <= 0.0:
			return
		_time = fmod(_time + delta, 3600.0)
		_accum += delta
		if _accum < MOTH_REDRAW_STEP:
			return
		_accum = 0.0
		if DayNightController._active_lamp_positions.is_empty():
			set_moths_active(false)
			return
		_redraw_count += 1
		queue_redraw()

	func _draw() -> void:
		if not _active:
			return
		var positions: PackedVector2Array = DayNightController._active_lamp_positions
		var is_crystals: PackedByteArray = DayNightController._active_lamp_is_crystal
		var count: int = positions.size()
		if count == 0:
			return
		var has_view: bool = false
		var view_rect: Rect2 = Rect2()
		var vp: Viewport = get_viewport()
		if vp != null:
			var inv: Transform2D = vp.get_canvas_transform().affine_inverse()
			var vis: Rect2 = vp.get_visible_rect()
			if vis.size.x > 1.0 and vis.size.y > 1.0:
				var tl: Vector2 = inv * vis.position
				var br: Vector2 = inv * vis.end
				view_rect = Rect2(tl, br - tl).abs().grow(24.0)
				has_view = true
		for i: int in count:
			if i < is_crystals.size() and is_crystals[i] != 0:
				continue
			var wp: Vector2 = positions[i]
			if has_view and not view_rect.has_point(wp):
				continue
			var lp: Vector2 = (wp - global_position).round()
			var seed_i: int = absi(int(roundf(wp.x)) * 73856093 ^ int(roundf(wp.y)) * 19349663)
			var moth_count: int = 2 + (seed_i % 2)
			for m: int in moth_count:
				var mh: int = absi(seed_i + m * 2654435761)
				var phase_m: float = float(mh % 628) * 0.01
				var dir_sign: float = -1.0 if ((mh / 11) % 2) == 0 else 1.0
				var spd: float = dir_sign * (1.85 + float((mh / 29) % 10) * 0.14)
				var rx: float = 5.5 + float((mh / 71) % 7)
				var ry: float = 3.2 + float((mh / 131) % 5)
				var ang: float = _time * spd + phase_m
				var mx: float = roundf(lp.x + cos(ang) * rx + sin(ang * 1.7 + phase_m) * 2.0)
				var my: float = roundf(lp.y + sin(ang * 1.15) * ry - 1.5 + cos(ang * 2.3 + phase_m) * 1.1)
				draw_rect(Rect2(mx, my, 1.0, 1.0), MOTH_BODY_COLOR)
				var flap: int = int(floor(_time * 16.0 + phase_m * 3.0)) & 1
				draw_rect(Rect2(mx + (1.0 if flap == 0 else -1.0), my - float(flap), 1.0, 1.0), MOTH_WING_COLOR)


var _tint_tween: Tween = null
var _lamp_lights: Array[Dictionary] = []
var _last_rain_w: float = -1.0
var _lamp_tick_accum: float = 0.0
var _chunk_rescan_accum: float = 0.0
var _last_chunks_sig: int = -1
var _lamps_want_on: bool = false
var _has_crystal_lights: bool = false
var _lamps_all_off: bool = true
var _last_biome_region: StringName = &""
var _moths_layer: _LampMothsLayer = null


static func get_active_lamp_positions() -> PackedVector2Array:
	return _active_lamp_positions


static func get_active_lamp_colors() -> PackedColorArray:
	return _active_lamp_colors


static func get_active_lamp_energies() -> PackedFloat32Array:
	return _active_lamp_energies


static func get_active_lamp_is_crystal() -> PackedByteArray:
	return _active_lamp_is_crystal


static func get_active_lamp_count() -> int:
	return _active_lamp_positions.size()


static func clear_active_lamps() -> void:
	_active_lamp_positions.resize(0)
	_active_lamp_colors.resize(0)
	_active_lamp_energies.resize(0)
	_active_lamp_is_crystal.resize(0)


static func flicker_time_from_msec(msec: int) -> float:
	return float(posmod(msec, FLICKER_TIME_WRAP_MSEC)) * 0.005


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
	_ensure_moths_layer()
	call_deferred(&"_scan_street_lamps")
	call_deferred(&"_ensure_rain_puddles")


func get_moths_layer() -> Node2D:
	return _moths_layer


func is_moths_active() -> bool:
	return _moths_layer != null and is_instance_valid(_moths_layer) and _moths_layer._active


func _ensure_moths_layer() -> void:
	if _moths_layer != null and is_instance_valid(_moths_layer):
		return
	_moths_layer = _LampMothsLayer.new()
	add_child(_moths_layer)


func _exit_tree() -> void:
	clear_active_lamps()
	if _moths_layer != null and is_instance_valid(_moths_layer):
		_moths_layer.set_moths_active(false)
	if _tint_tween != null and _tint_tween.is_valid():
		_tint_tween.kill()
	_tint_tween = null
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


func _on_quality_changed(high: bool) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var want_high: bool = gs.visual_quality_high if gs != null else high
	_sync_crystal_lights_quality(want_high)
	if gs != null:
		_apply_tint(gs.world_hour, true)
		_update_street_lamps(gs.world_hour)


func _sync_crystal_lights_quality(high_quality: bool) -> void:
	var crystal_positions: Array[Vector2] = []
	for entry: Dictionary in _lamp_lights:
		if not bool(entry.get("is_crystal", false)):
			continue
		var raw_lt: Variant = entry.get("light")
		if not (raw_lt is PointLight2D) or not is_instance_valid(raw_lt):
			continue
		var crystal_light: PointLight2D = raw_lt as PointLight2D
		crystal_light.shadow_enabled = high_quality
		if not crystal_light.enabled:
			crystal_light.enabled = true
		if high_quality:
			crystal_positions.append(crystal_light.global_position)
	if high_quality and not crystal_positions.is_empty():
		var wr: Node = get_parent()
		if wr != null:
			NightLightFx.ensure_occluders_near(wr, crystal_positions)


func _on_enemy_defeated(_enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	if GameStateStore.ref != null:
		_apply_tint(GameStateStore.ref.world_hour, true)


func _process(delta: float) -> void:
	_lamp_tick_accum += delta
	if _lamp_tick_accum < LAMP_TICK_INTERVAL:
		return
	var step_dt: float = _lamp_tick_accum
	_lamp_tick_accum = 0.0
	var gs: GameStateStore = GameStateStore.ref
	var rain_w: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
	var rain_changed: bool = absf(rain_w - _last_rain_w) > 0.015
	var cur_region: StringName = _active_region_id(gs) if gs != null else &""
	var region_changed: bool = gs != null and cur_region != _last_biome_region
	if rain_changed:
		_last_rain_w = rain_w
	if region_changed:
		_last_biome_region = cur_region
	if gs != null and (rain_changed or region_changed):
		_apply_tint(gs.world_hour, region_changed)
		if rain_changed:
			_update_street_lamps(gs.world_hour)
	_chunk_rescan_accum += step_dt
	if _chunk_rescan_accum >= CHUNK_RESCAN_INTERVAL:
		_chunk_rescan_accum = 0.0
		var sig: int = _compute_benua_chunks_sig()
		if sig != _last_chunks_sig:
			_last_chunks_sig = sig
			_scan_street_lamps()
	if _lamp_lights.is_empty() or (not _lamps_want_on and not _has_crystal_lights and _lamps_all_off):
		if not _active_lamp_positions.is_empty():
			clear_active_lamps()
		_sync_moths_state(gs, rain_w, false)
		return
	var vp: Viewport = get_viewport()
	var cam: Camera2D = vp.get_camera_2d() if vp != null else null
	var cull: bool = cam != null and cam.zoom.x > 0.0 and cam.zoom.y > 0.0
	var cam_center: Vector2 = Vector2.ZERO
	var half: Vector2 = Vector2.ZERO
	if cull:
		cam_center = cam.get_screen_center_position()
		half = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(LAMP_CULL_MARGIN, LAMP_CULL_MARGIN)
	var t: float = float(Time.get_ticks_msec() % FLICKER_TIME_WRAP_MSEC) * 0.005
	var write_i: int = 0
	var total: int = _lamp_lights.size()
	var any_crystal: bool = false
	var any_street_on: bool = false
	var active_write: int = 0
	if _active_lamp_positions.size() < total:
		_active_lamp_positions.resize(total)
		_active_lamp_colors.resize(total)
		_active_lamp_energies.resize(total)
		_active_lamp_is_crystal.resize(total)
	for read_i: int in total:
		var entry: Dictionary = _lamp_lights[read_i]
		var raw_lt: Variant = entry.get("light")
		if not is_instance_valid(raw_lt):
			continue
		_lamp_lights[write_i] = entry
		write_i += 1
		var is_crystal: bool = bool(entry.get("is_crystal", false))
		if is_crystal:
			any_crystal = true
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
			var e_val: float = float(entry["base_e"]) + 0.05 * sin(t + float(entry["phase"]))
			lt.energy = e_val
			_active_lamp_positions[active_write] = lt.global_position
			_active_lamp_colors[active_write] = LAMP_CRYSTAL_COLOR if is_crystal else LAMP_WARM_COLOR
			_active_lamp_energies[active_write] = clampf(e_val, 0.0, 1.5)
			_active_lamp_is_crystal[active_write] = 1 if is_crystal else 0
			active_write += 1
			if not is_crystal:
				any_street_on = true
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
			var a_val: float = clampf(float(entry["base_e"]) + 0.04 * sin(t + float(entry["phase"])), 0.0, 1.0)
			pool.modulate.a = a_val
			_active_lamp_positions[active_write] = pool.global_position
			_active_lamp_colors[active_write] = LAMP_WARM_COLOR
			_active_lamp_energies[active_write] = clampf(a_val * 1.45, 0.0, 1.0)
			_active_lamp_is_crystal[active_write] = 0
			active_write += 1
			any_street_on = true
	if write_i < total:
		_lamp_lights.resize(write_i)
	if _active_lamp_positions.size() != active_write:
		_active_lamp_positions.resize(active_write)
		_active_lamp_colors.resize(active_write)
		_active_lamp_energies.resize(active_write)
		_active_lamp_is_crystal.resize(active_write)
	_has_crystal_lights = any_crystal
	_lamps_all_off = not _lamps_want_on
	_sync_moths_state(gs, rain_w, any_street_on)


func _compute_benua_chunks_sig() -> int:
	if SceneService.ref == null:
		return -1
	var bw: BenuaWorld = SceneService.ref.get_benua_world()
	if bw == null or not is_instance_valid(bw):
		return -1
	var loaded: Dictionary = bw.get_loaded_chunks()
	var sig: int = loaded.size() * 131
	for k: Variant in loaded:
		sig = (sig * 31 + absi(String(k).hash())) & 0x7FFFFFFF
	return sig


func _sync_moths_state(gs: GameStateStore, rain_w: float, any_street_on: bool) -> void:
	if _moths_layer == null or not is_instance_valid(_moths_layer):
		return
	var high_q: bool = gs == null or gs.visual_quality_high
	var indoor_or_cave: bool = gs != null and (gs.is_indoor or gs.is_dark_cave)
	var hour: float = gs.world_hour if gs != null else 9.0
	var night_k: float = NightLightFx.night_factor(hour)
	var want_moths: bool = high_q and not indoor_or_cave and any_street_on and night_k > 0.25 and rain_w < 0.25
	_moths_layer.set_moths_active(want_moths)


func _on_time_changed(hour: float) -> void:
	_apply_tint(hour, false)
	_update_street_lamps(hour)


func _on_map_changed(_path: String, _spawn: StringName) -> void:
	_lamp_lights.clear()
	clear_active_lamps()
	_last_chunks_sig = -1
	_has_crystal_lights = false
	_lamps_all_off = true
	if _moths_layer != null and is_instance_valid(_moths_layer):
		_moths_layer.set_moths_active(false)
	if GameStateStore.ref != null:
		_apply_tint(GameStateStore.ref.world_hour, true)
	call_deferred(&"_scan_street_lamps")


func _scan_street_lamps() -> void:
	_lamp_lights.clear()
	_has_crystal_lights = false
	_lamps_all_off = true
	var wr: Node = get_parent()
	if wr == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var high_quality: bool = gs == null or gs.visual_quality_high
	var crystal_positions: Array[Vector2] = []
	var queue: Array[Node] = [wr]
	while not queue.is_empty():
		var cur: Node = queue.pop_back()
		for ci: int in cur.get_child_count():
			queue.append(cur.get_child(ci))
		if cur is PointLight2D and String(cur.name).begins_with("CrystalLight"):
			var crystal_light: PointLight2D = cur as PointLight2D
			crystal_light.enabled = true
			crystal_light.shadow_enabled = high_quality
			crystal_light.shadow_filter = Light2D.SHADOW_FILTER_NONE
			var cglow: Sprite2D = crystal_light.get_node_or_null("CrystalGlow") as Sprite2D
			if cglow == null:
				cglow = Sprite2D.new()
				cglow.name = "CrystalGlow"
				cglow.texture = NightLightFx.radial_light_texture()
				cglow.scale = Vector2(0.32, 0.32)
				cglow.material = NightLightFx.additive_light_material()
				cglow.modulate = Color(0.45, 0.90, 1.0, 0.38)
				crystal_light.add_child(cglow)
			_lamp_lights.append({
				"light": crystal_light,
				"glow": cglow,
				"base_e": crystal_light.energy,
				"phase": fmod(absf(crystal_light.global_position.x * 0.09 + crystal_light.global_position.y * 0.11), TAU),
				"is_crystal": true,
			})
			_has_crystal_lights = true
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
					pool.scale = Vector2(1.12, 0.84)
					pool.z_index = 4
					pool.material = NightLightFx.additive_light_material()
					pool.modulate = Color(1.0, 0.78, 0.38, 0.0)
					pool.visible = false
					spr.add_child(pool)
				else:
					pool.position = lamp_center
					pool.scale = Vector2(1.12, 0.84)

				var glow: Sprite2D = spr.get_node_or_null("NightLampGlow") as Sprite2D
				if glow == null:
					glow = Sprite2D.new()
					glow.name = "NightLampGlow"
					glow.position = lamp_center
					glow.texture = NightLightFx.radial_light_texture()
					glow.scale = Vector2(0.22, 0.22)
					glow.material = NightLightFx.additive_light_material()
					glow.visible = false
					spr.add_child(glow)
				else:
					glow.position = lamp_center
					glow.scale = Vector2(0.22, 0.22)

				_lamp_lights.append({
					"light": pool,
					"glow": glow,
					"base_e": 0.0,
					"phase": fmod(absf(spr.global_position.x * 0.13 + spr.global_position.y * 0.07), TAU),
				})
	if high_quality and not crystal_positions.is_empty():
		NightLightFx.ensure_occluders_near(wr, crystal_positions)
	_last_chunks_sig = _compute_benua_chunks_sig()
	_update_street_lamps(gs.world_hour if gs != null else 9.0)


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
	var any_crystal: bool = false
	var any_street_on: bool = false
	var active_write: int = 0
	var max_n: int = _lamp_lights.size()
	if _active_lamp_positions.size() < max_n:
		_active_lamp_positions.resize(max_n)
		_active_lamp_colors.resize(max_n)
		_active_lamp_energies.resize(max_n)
		_active_lamp_is_crystal.resize(max_n)
	for i: int in range(_lamp_lights.size() - 1, -1, -1):
		var entry: Dictionary = _lamp_lights[i]
		var raw_lt: Variant = entry.get("light")
		var raw_glow: Variant = entry.get("glow")
		var lt_ok: bool = is_instance_valid(raw_lt)
		var glow_ok: bool = is_instance_valid(raw_glow)
		var is_crystal: bool = bool(entry.get("is_crystal", false))
		if (not lt_ok and not glow_ok) or (is_crystal and not lt_ok):
			_lamp_lights.remove_at(i)
			continue
		if is_crystal:
			any_crystal = true
			if raw_lt is PointLight2D:
				var clt: PointLight2D = raw_lt as PointLight2D
				var cnear: bool = true
				if cull:
					var cd: Vector2 = (cam_center - clt.global_position).abs()
					cnear = cd.x <= half.x and cd.y <= half.y
				if cnear and active_write < _active_lamp_positions.size():
					_active_lamp_positions[active_write] = clt.global_position
					_active_lamp_colors[active_write] = LAMP_CRYSTAL_COLOR
					_active_lamp_energies[active_write] = clampf(clt.energy, 0.0, 1.5)
					_active_lamp_is_crystal[active_write] = 1
					active_write += 1
			continue
		if lt_ok:
			var near: bool = true
			if is_on and cull and raw_lt is Node2D:
				var d: Vector2 = (cam_center - (raw_lt as Node2D).global_position).abs()
				near = d.x <= half.x and d.y <= half.y
			if raw_lt is PointLight2D:
				var lt: PointLight2D = raw_lt as PointLight2D
				lt.enabled = is_on and near
				var be: float = k * 0.82
				entry["base_e"] = be
				lt.energy = be
				if is_on and near and active_write < _active_lamp_positions.size():
					_active_lamp_positions[active_write] = lt.global_position
					_active_lamp_colors[active_write] = LAMP_WARM_COLOR
					_active_lamp_energies[active_write] = clampf(be, 0.0, 1.5)
					_active_lamp_is_crystal[active_write] = 0
					active_write += 1
					any_street_on = true
			elif raw_lt is Sprite2D:
				var pool_s: Sprite2D = raw_lt as Sprite2D
				pool_s.visible = is_on and near
				var pa: float = k * 0.54
				entry["base_e"] = pa
				pool_s.modulate = Color(1.0, 0.78, 0.38, pa)
				if is_on and near and active_write < _active_lamp_positions.size():
					_active_lamp_positions[active_write] = pool_s.global_position
					_active_lamp_colors[active_write] = LAMP_WARM_COLOR
					_active_lamp_energies[active_write] = clampf(k, 0.0, 1.0)
					_active_lamp_is_crystal[active_write] = 0
					active_write += 1
					any_street_on = true
		if glow_ok:
			var glow: Sprite2D = raw_glow as Sprite2D
			if glow != null:
				glow.visible = is_on
				glow.modulate = Color(1.0, 0.90, 0.54, k * 0.86)
	if _active_lamp_positions.size() != active_write:
		_active_lamp_positions.resize(active_write)
		_active_lamp_colors.resize(active_write)
		_active_lamp_energies.resize(active_write)
		_active_lamp_is_crystal.resize(active_write)
	_has_crystal_lights = any_crystal
	_lamps_all_off = not is_on
	_sync_moths_state(gs, rain_w, any_street_on)


func _apply_tint(hour: float, smooth: bool) -> void:
	if GameStateStore.ref != null:
		_last_biome_region = _active_region_id(GameStateStore.ref)
	var target: Color = _compute_target_color(hour)
	if not smooth or not is_inside_tree():
		if _tint_tween != null and _tint_tween.is_valid():
			_tint_tween.kill()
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
		base_c = Color(base_c.r * bt.r, base_c.g * bt.g, base_c.b * bt.b, 1.0)
	if not gs.visual_quality_high:
		base_c = Color(maxf(base_c.r, 0.28), maxf(base_c.g, 0.30), maxf(base_c.b, 0.34), 1.0)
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

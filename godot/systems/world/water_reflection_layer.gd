class_name WaterReflectionLayer
extends Node2D
## Lapisan refleksi permukaan air pixel-snapped (z_index = -6, di atas WaterSurfaceLayer & CoastalShore,
## di bawah jembatan -5, perahu, & YSort 0).
## Memantulkan aktor (Arka + NPC terdekat), lampu jalan/kristal malam, dan pohon tepi air
## hanya pada piksel yang tepat berada di atas petak air. Zero-alloc di _draw() dan tidur 0% CPU
## saat Mode Hemat, indoor, atau gua gelap.

const REDRAW_STEP: float = 0.066
const TREE_SCAN_INTERVAL: float = 0.45
const TREE_CAM_MOVE_SQ: float = 1024.0 # 32 px
const ACTOR_MAX_DIST: float = 180.0
const ACTOR_MAX_DIST_SQ: float = 32400.0
const MAX_ACTORS: int = 6
const MAX_LAMPS: int = 16
const MAX_TREES: int = 12
const CLOCK_WRAP_SEC: float = 3600.0

const ACTOR_STRIP_DY: PackedFloat32Array = [4.0, 7.0, 10.0, 13.0, 16.0, 19.0]
const ACTOR_STRIP_HW: PackedFloat32Array = [3.0, 4.0, 5.0, 5.0, 4.0, 3.0]
const LAMP_STRIP_DY: PackedFloat32Array = [14.0, 17.0, 20.0, 23.0, 26.0, 29.0, 32.0, 35.0]
const LAMP_STRIP_W: PackedFloat32Array = [9.0, 11.0, 10.0, 8.0, 7.0, 6.0, 4.0, 3.0]
const TREE_STRIP_DY: PackedFloat32Array = [10.0, 16.0, 22.0, 28.0, 34.0, 40.0]
const TREE_STRIP_WF: PackedFloat32Array = [0.22, 0.78, 0.96, 0.92, 0.68, 0.36]

const PLAYER_BODY_COLOR: Color = Color(0.24, 0.42, 0.56, 1.0)
const PLAYER_HEAD_COLOR: Color = Color(0.28, 0.22, 0.18, 1.0)
const NPC_BODY_PALETTE: Array[Color] = [
	Color(0.32, 0.44, 0.52, 1.0),
	Color(0.46, 0.34, 0.28, 1.0),
	Color(0.34, 0.48, 0.38, 1.0),
	Color(0.48, 0.32, 0.38, 1.0),
	Color(0.46, 0.42, 0.30, 1.0),
	Color(0.30, 0.36, 0.50, 1.0),
]
const NPC_HEAD_PALETTE: Array[Color] = [
	Color(0.24, 0.18, 0.14, 1.0),
	Color(0.38, 0.28, 0.18, 1.0),
	Color(0.46, 0.44, 0.42, 1.0),
	Color(0.20, 0.20, 0.24, 1.0),
]

## Sub-lapisan aditif unshaded untuk kolom pantulan lampu & kristal agar tetap berpendar hangat di malam hari.
class _LampGlowWaterLayer extends Node2D:
	var owner_layer: WaterReflectionLayer = null

	func _ready() -> void:
		name = "LampGlowWaterLayer"
		z_index = 0
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		material = NightLightFx.additive_light_material()

	func _draw() -> void:
		if owner_layer != null:
			owner_layer._draw_lamp_reflections(self)


var _world: Node2D = null
var _terrain: ContinentTerrain = null
var _lamp_glow_layer: _LampGlowWaterLayer = null
var _contexts: Dictionary = {}
var _active: bool = false
var _time: float = 0.0
var _redraw_accum: float = 0.0
var _tree_scan_accum: float = TREE_SCAN_INTERVAL
var _last_tree_cam: Vector2 = Vector2.INF
var _cam_center: Vector2 = Vector2.ZERO
var _view_rect: Rect2 = Rect2()
var _is_lake_view: bool = false
var _rain_intensity: float = 0.0
var _night_factor: float = 0.0
var _had_drawn: bool = false
var _redraw_count: int = 0

# SoA buffers — pre-allocated once, zero allocation in _draw()
var _act_count: int = 0
var _act_pos: PackedVector2Array = PackedVector2Array()
var _act_body_col: PackedColorArray = PackedColorArray()
var _act_head_col: PackedColorArray = PackedColorArray()
var _act_alpha: PackedFloat32Array = PackedFloat32Array()
var _act_mask: PackedInt32Array = PackedInt32Array()
var _act_phase: PackedFloat32Array = PackedFloat32Array()
var _act_dist_sq: PackedFloat32Array = PackedFloat32Array()

var _lmp_count: int = 0
var _lmp_pos: PackedVector2Array = PackedVector2Array()
var _lmp_col: PackedColorArray = PackedColorArray()
var _lmp_en: PackedFloat32Array = PackedFloat32Array()
var _lmp_mask: PackedInt32Array = PackedInt32Array()
var _lmp_phase: PackedFloat32Array = PackedFloat32Array()
var _lmp_crystal: PackedByteArray = PackedByteArray()
var _lmp_dist_sq: PackedFloat32Array = PackedFloat32Array()

var _tr_count: int = 0
var _tr_pos: PackedVector2Array = PackedVector2Array()
var _tr_col: PackedColorArray = PackedColorArray()
var _tr_radius: PackedFloat32Array = PackedFloat32Array()
var _tr_mask: PackedInt32Array = PackedInt32Array()
var _tr_phase: PackedFloat32Array = PackedFloat32Array()
var _tr_dist_sq: PackedFloat32Array = PackedFloat32Array()


func _init() -> void:
	_allocate_buffers()


func _allocate_buffers() -> void:
	_act_pos.resize(MAX_ACTORS)
	_act_body_col.resize(MAX_ACTORS)
	_act_head_col.resize(MAX_ACTORS)
	_act_alpha.resize(MAX_ACTORS)
	_act_mask.resize(MAX_ACTORS)
	_act_phase.resize(MAX_ACTORS)
	_act_dist_sq.resize(MAX_ACTORS)

	_lmp_pos.resize(MAX_LAMPS)
	_lmp_col.resize(MAX_LAMPS)
	_lmp_en.resize(MAX_LAMPS)
	_lmp_mask.resize(MAX_LAMPS)
	_lmp_phase.resize(MAX_LAMPS)
	_lmp_crystal.resize(MAX_LAMPS)
	_lmp_dist_sq.resize(MAX_LAMPS)

	_tr_pos.resize(MAX_TREES)
	_tr_col.resize(MAX_TREES)
	_tr_radius.resize(MAX_TREES)
	_tr_mask.resize(MAX_TREES)
	_tr_phase.resize(MAX_TREES)
	_tr_dist_sq.resize(MAX_TREES)


func configure(world: Node2D) -> void:
	_world = world
	_terrain = _resolve_terrain()
	_contexts.clear()
	name = "WaterReflectionLayer"
	z_index = -6
	z_as_relative = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_last_tree_cam = Vector2.INF
	_tree_scan_accum = TREE_SCAN_INTERVAL
	_sync_active_state()


func _ready() -> void:
	name = "WaterReflectionLayer"
	z_index = -6
	z_as_relative = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if _world == null:
		var p: Node = get_parent()
		if p is Node2D:
			_world = p as Node2D
	_terrain = _resolve_terrain()
	_ensure_lamp_glow_layer()
	_connect_events()
	_sync_active_state()


func _ensure_lamp_glow_layer() -> void:
	if _lamp_glow_layer != null and is_instance_valid(_lamp_glow_layer):
		return
	_lamp_glow_layer = _LampGlowWaterLayer.new()
	_lamp_glow_layer.owner_layer = self
	add_child(_lamp_glow_layer)


func _request_all_redraw() -> void:
	queue_redraw()
	if _lamp_glow_layer != null and is_instance_valid(_lamp_glow_layer):
		_lamp_glow_layer.queue_redraw()


func _exit_tree() -> void:
	_disconnect_events()
	_contexts.clear()
	_clear_counts()


func _connect_events() -> void:
	if EventsBus.ref == null:
		return
	if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
		EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	if EventsBus.ref.has_signal(&"map_changed") and not EventsBus.ref.map_changed.is_connected(_on_map_changed):
		EventsBus.ref.map_changed.connect(_on_map_changed)
	if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
		EventsBus.ref.weather_changed.connect(_on_weather_changed)
	if EventsBus.ref.has_signal(&"time_of_day_changed") and not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
		EventsBus.ref.time_of_day_changed.connect(_on_time_changed)


func _disconnect_events() -> void:
	if EventsBus.ref == null:
		return
	if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
		EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
	if EventsBus.ref.has_signal(&"map_changed") and EventsBus.ref.map_changed.is_connected(_on_map_changed):
		EventsBus.ref.map_changed.disconnect(_on_map_changed)
	if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
		EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
	if EventsBus.ref.has_signal(&"time_of_day_changed") and EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
		EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)


func _on_quality_changed(_high: bool) -> void:
	_sync_active_state()


func _on_map_changed(_path: String, _spawn: StringName) -> void:
	_contexts.clear()
	_terrain = _resolve_terrain()
	_last_tree_cam = Vector2.INF
	_tree_scan_accum = TREE_SCAN_INTERVAL
	_sync_active_state()


func _on_weather_changed(_mode: StringName) -> void:
	if WeatherOverlay.ref != null:
		_rain_intensity = clampf(WeatherOverlay.ref.get_rain_intensity(), 0.0, 1.0)


func _on_time_changed(hour: float) -> void:
	_night_factor = NightLightFx.night_factor(hour)


func _should_be_active() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		if not gs.visual_quality_high or gs.is_indoor or gs.is_dark_cave:
			return false
	return true


func _sync_active_state() -> void:
	var want: bool = _should_be_active()
	if not want:
		_active = false
		visible = false
		set_process(false)
		_clear_counts()
		if _had_drawn:
			_had_drawn = false
			_request_all_redraw()
		return
	_active = true
	visible = true
	set_process(true)
	_redraw_accum = REDRAW_STEP
	_tree_scan_accum = TREE_SCAN_INTERVAL


func _clear_counts() -> void:
	_act_count = 0
	_lmp_count = 0
	_tr_count = 0


func get_reflection_stats() -> Dictionary:
	return {
		"active": _active,
		"actors": _act_count,
		"lamps": _lmp_count,
		"trees": _tr_count,
		"redraw_count": _redraw_count,
		"is_lake": _is_lake_view,
	}


func force_refresh() -> void:
	_sync_active_state()
	if not _active:
		return
	_terrain = _resolve_terrain()
	_update_camera_and_env()
	_refresh_actors()
	_refresh_lamps()
	_refresh_trees()
	_last_tree_cam = _cam_center
	_tree_scan_accum = 0.0
	var has_any: bool = _act_count > 0 or _lmp_count > 0 or _tr_count > 0
	if has_any or _had_drawn:
		_had_drawn = has_any
		_redraw_count += 1
		_request_all_redraw()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if not _should_be_active():
		_sync_active_state()
		return
	_time = fmod(_time + delta, CLOCK_WRAP_SEC)
	_redraw_accum += delta
	_tree_scan_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if not is_instance_valid(_terrain):
		_terrain = _resolve_terrain()
	_update_camera_and_env()
	_refresh_actors()
	_refresh_lamps()
	var cam_moved: bool = not _last_tree_cam.is_finite() or _cam_center.distance_squared_to(_last_tree_cam) > TREE_CAM_MOVE_SQ
	if _tree_scan_accum >= TREE_SCAN_INTERVAL or cam_moved:
		_tree_scan_accum = 0.0
		_last_tree_cam = _cam_center
		_refresh_trees()
	var has_any: bool = _act_count > 0 or _lmp_count > 0 or _tr_count > 0
	if has_any:
		_had_drawn = true
		_redraw_count += 1
		_request_all_redraw()
	elif _had_drawn:
		_had_drawn = false
		_redraw_count += 1
		_request_all_redraw()


func _resolve_terrain() -> ContinentTerrain:
	if is_instance_valid(_world):
		var t_raw: Variant = _world.get("_continent_terrain")
		if t_raw is ContinentTerrain and is_instance_valid(t_raw):
			return t_raw as ContinentTerrain
		if _world.has_method(&"get_continent_terrain"):
			var t_m: Variant = _world.call(&"get_continent_terrain")
			if t_m is ContinentTerrain and is_instance_valid(t_m):
				return t_m as ContinentTerrain
	if SceneService.ref != null:
		var bw: BenuaWorld = SceneService.ref.get_benua_world()
		if bw != null and is_instance_valid(bw):
			return bw.get_continent_terrain()
	return null


func _resolve_player() -> Node2D:
	if is_instance_valid(_world):
		var p_raw: Variant = _world.get("_player")
		if p_raw is Node2D and is_instance_valid(p_raw):
			return p_raw as Node2D
	if SceneService.ref != null:
		var pl: Node2D = SceneService.ref.get_current_player()
		if pl != null and is_instance_valid(pl):
			return pl
	return null


func _update_camera_and_env() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_night_factor = NightLightFx.night_factor(gs.world_hour) if gs != null else 0.0
	_rain_intensity = clampf(WeatherOverlay.ref.get_rain_intensity(), 0.0, 1.0) if WeatherOverlay.ref != null else 0.0

	var half: Vector2 = Vector2(360.0, 220.0)
	var center: Vector2 = _cam_center
	var found_cam: bool = false
	var vp: Viewport = get_viewport()
	if vp != null:
		var cam: Camera2D = vp.get_camera_2d()
		if cam != null and is_instance_valid(cam) and cam.zoom.x > 0.05 and cam.zoom.y > 0.05:
			var vis_sz: Vector2 = vp.get_visible_rect().size
			if vis_sz.x > 1.0 and vis_sz.y > 1.0:
				center = cam.get_screen_center_position()
				if center == Vector2.ZERO and cam.global_position != Vector2.ZERO:
					center = cam.global_position
				half = Vector2(vis_sz.x / cam.zoom.x, vis_sz.y / cam.zoom.y) * 0.5 + Vector2(64.0, 64.0)
				found_cam = true
	if not found_cam:
		var pl: Node2D = _resolve_player()
		if pl != null:
			center = pl.global_position
	_cam_center = center
	_view_rect = Rect2(center - half, half * 2.0)

	var rid: StringName = WorldLayout.region_at(_cam_center)
	_is_lake_view = rid == &"lake"
	if not _is_lake_view and WorldLayout.is_benua_id(&"lake"):
		_is_lake_view = WorldLayout.distance_to_rect(_cam_center, WorldLayout.get_rect(&"lake")) <= 240.0


func _refresh_actors() -> void:
	_act_count = 0
	var base_alpha: float = 0.36 if _is_lake_view else 0.27
	base_alpha *= lerpf(1.0, 0.48, _rain_intensity)
	base_alpha *= lerpf(1.0, 0.72, _night_factor)
	if base_alpha < 0.04:
		return

	var pl: Node2D = _resolve_player()
	if pl != null and pl.is_visible_in_tree():
		var p_pos: Vector2 = pl.global_position
		var p_dsq: float = _cam_center.distance_squared_to(p_pos)
		if p_dsq <= ACTOR_MAX_DIST_SQ:
			var p_mask: int = _sample_actor_water_mask(p_pos)
			if p_mask != 0:
				_insert_actor(p_pos, p_dsq, PLAYER_BODY_COLOR, PLAYER_HEAD_COLOR, minf(0.36, base_alpha + 0.03), p_mask, 0.0)

	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var npcs: Array[Node] = tree.get_nodes_in_group(&"npcs")
	for node: Node in npcs:
		if not (node is Node2D):
			continue
		var actor: Node2D = node as Node2D
		if not is_instance_valid(actor) or not actor.is_visible_in_tree():
			continue
		var a_pos: Vector2 = actor.global_position
		var dsq: float = _cam_center.distance_squared_to(a_pos)
		if dsq > ACTOR_MAX_DIST_SQ:
			continue
		if _act_count >= MAX_ACTORS and dsq >= _act_dist_sq[MAX_ACTORS - 1]:
			continue
		var a_mask: int = _sample_actor_water_mask(a_pos)
		if a_mask == 0:
			continue
		var h: int = absi(String(actor.name).hash())
		var bcol: Color = NPC_BODY_PALETTE[h % NPC_BODY_PALETTE.size()]
		var hcol: Color = NPC_HEAD_PALETTE[(h / 7) % NPC_HEAD_PALETTE.size()]
		var phase: float = float(h % 628) * 0.01
		_insert_actor(a_pos, dsq, bcol, hcol, base_alpha, a_mask, phase)


func _sample_actor_water_mask(foot_pos: Vector2) -> int:
	# Tolak pantulan bila aktor berdiri jauh di daratan (cek cepat titik tengah dulu).
	if not is_water_at(Vector2(foot_pos.x, foot_pos.y + 10.0)) and not is_water_at(Vector2(foot_pos.x, foot_pos.y + 16.0)):
		return 0
	var mask: int = 0
	for si: int in ACTOR_STRIP_DY.size():
		if is_water_at(Vector2(foot_pos.x, foot_pos.y + ACTOR_STRIP_DY[si])):
			mask |= (1 << si)
	return mask


func _insert_actor(pos: Vector2, dsq: float, bcol: Color, hcol: Color, alpha: float, mask: int, phase: float) -> void:
	var slot: int = _act_count
	if slot < MAX_ACTORS:
		_act_count += 1
	else:
		slot = MAX_ACTORS - 1
		if dsq >= _act_dist_sq[slot]:
			return
	while slot > 0 and dsq < _act_dist_sq[slot - 1]:
		_act_pos[slot] = _act_pos[slot - 1]
		_act_body_col[slot] = _act_body_col[slot - 1]
		_act_head_col[slot] = _act_head_col[slot - 1]
		_act_alpha[slot] = _act_alpha[slot - 1]
		_act_mask[slot] = _act_mask[slot - 1]
		_act_phase[slot] = _act_phase[slot - 1]
		_act_dist_sq[slot] = _act_dist_sq[slot - 1]
		slot -= 1
	_act_pos[slot] = pos
	_act_body_col[slot] = bcol
	_act_head_col[slot] = hcol
	_act_alpha[slot] = alpha
	_act_mask[slot] = mask
	_act_phase[slot] = phase
	_act_dist_sq[slot] = dsq


func _refresh_lamps() -> void:
	_lmp_count = 0
	var lamp_pos: PackedVector2Array = DayNightController.get_active_lamp_positions()
	var total: int = lamp_pos.size()
	if total == 0:
		return
	var lamp_col: PackedColorArray = DayNightController.get_active_lamp_colors()
	var lamp_en: PackedFloat32Array = DayNightController.get_active_lamp_energies()
	var lamp_crys: PackedByteArray = DayNightController.get_active_lamp_is_crystal()
	var lamp_view: Rect2 = _view_rect.grow(48.0)

	for i: int in total:
		var lp: Vector2 = lamp_pos[i]
		if not lamp_view.has_point(lp):
			continue
		var dsq: float = _cam_center.distance_squared_to(lp)
		if _lmp_count >= MAX_LAMPS and dsq >= _lmp_dist_sq[MAX_LAMPS - 1]:
			continue
		var mask: int = _sample_lamp_water_mask(lp)
		if mask == 0:
			continue
		var col: Color = lamp_col[i] if i < lamp_col.size() else DayNightController.LAMP_WARM_COLOR
		var en: float = lamp_en[i] if i < lamp_en.size() else 0.7
		var is_c: int = int(lamp_crys[i]) if i < lamp_crys.size() else 0
		var phase: float = fmod(absf(lp.x * 0.09 + lp.y * 0.13), TAU)
		_insert_lamp(lp, dsq, col, en, mask, phase, is_c)


func _sample_lamp_water_mask(lp: Vector2) -> int:
	if not is_water_at(Vector2(lp.x, lp.y + 20.0)) and not is_water_at(Vector2(lp.x, lp.y + 32.0)):
		return 0
	var mask: int = 0
	for si: int in LAMP_STRIP_DY.size():
		if is_water_at(Vector2(lp.x, lp.y + LAMP_STRIP_DY[si])):
			mask |= (1 << si)
	return mask


func _insert_lamp(pos: Vector2, dsq: float, col: Color, en: float, mask: int, phase: float, is_c: int) -> void:
	var slot: int = _lmp_count
	if slot < MAX_LAMPS:
		_lmp_count += 1
	else:
		slot = MAX_LAMPS - 1
		if dsq >= _lmp_dist_sq[slot]:
			return
	while slot > 0 and dsq < _lmp_dist_sq[slot - 1]:
		_lmp_pos[slot] = _lmp_pos[slot - 1]
		_lmp_col[slot] = _lmp_col[slot - 1]
		_lmp_en[slot] = _lmp_en[slot - 1]
		_lmp_mask[slot] = _lmp_mask[slot - 1]
		_lmp_phase[slot] = _lmp_phase[slot - 1]
		_lmp_crystal[slot] = _lmp_crystal[slot - 1]
		_lmp_dist_sq[slot] = _lmp_dist_sq[slot - 1]
		slot -= 1
	_lmp_pos[slot] = pos
	_lmp_col[slot] = col
	_lmp_en[slot] = en
	_lmp_mask[slot] = mask
	_lmp_phase[slot] = phase
	_lmp_crystal[slot] = is_c
	_lmp_dist_sq[slot] = dsq


func _refresh_trees() -> void:
	_tr_count = 0
	var tree_sc: SceneTree = get_tree()
	if tree_sc == null:
		return
	var nodes: Array[Node] = tree_sc.get_nodes_in_group(&"rain_canopy_tree")
	if nodes.is_empty():
		return
	var scan_rect: Rect2 = _view_rect.grow(80.0)
	for node: Node in nodes:
		if not (node is Node2D):
			continue
		var tn: Node2D = node as Node2D
		if not is_instance_valid(tn) or not tn.is_visible_in_tree():
			continue
		if bool(tn.get("_felled")):
			continue
		var tp: Vector2 = tn.global_position
		if not scan_rect.has_point(tp):
			continue
		var dsq: float = _cam_center.distance_squared_to(tp)
		if _tr_count >= MAX_TREES and dsq >= _tr_dist_sq[MAX_TREES - 1]:
			continue
		var mask: int = _sample_tree_water_mask(tp)
		if mask == 0:
			continue
		var rad: float = clampf(float(tn.get_meta(&"canopy_radius", 36.0)) * 0.42, 11.0, 22.0)
		var col: Color = _classify_tree_reflection_color(tn)
		var phase: float = fmod(absf(tp.x * 0.05 + tp.y * 0.09), TAU)
		_insert_tree(tp, dsq, col, rad, mask, phase)


func _sample_tree_water_mask(tp: Vector2) -> int:
	if not is_water_at(Vector2(tp.x, tp.y + 22.0)) and not is_water_at(Vector2(tp.x, tp.y + 34.0)):
		return 0
	var mask: int = 0
	var hits: int = 0
	for si: int in TREE_STRIP_DY.size():
		if is_water_at(Vector2(tp.x, tp.y + TREE_STRIP_DY[si])):
			mask |= (1 << si)
			hits += 1
	return mask if hits >= 2 else 0


func _classify_tree_reflection_color(tn: Node2D) -> Color:
	var hint: String = ""
	if tn is Sprite2D:
		var spr: Sprite2D = tn as Sprite2D
		if spr.texture != null:
			hint = spr.texture.resource_path.to_lower()
	else:
		var v_raw: Variant = tn.get("variant")
		if v_raw != null:
			hint = str(v_raw).to_lower()
	if hint.contains("autumn"):
		return Color(0.36, 0.22, 0.14, 1.0)
	if hint.contains("sakura"):
		return Color(0.38, 0.24, 0.34, 1.0)
	if hint.contains("swamp"):
		return Color(0.14, 0.24, 0.20, 1.0)
	if hint.contains("pine") or hint.contains("dark"):
		return Color(0.08, 0.22, 0.20, 1.0)
	return Color(0.10, 0.28, 0.22, 1.0)


func _insert_tree(pos: Vector2, dsq: float, col: Color, rad: float, mask: int, phase: float) -> void:
	var slot: int = _tr_count
	if slot < MAX_TREES:
		_tr_count += 1
	else:
		slot = MAX_TREES - 1
		if dsq >= _tr_dist_sq[slot]:
			return
	while slot > 0 and dsq < _tr_dist_sq[slot - 1]:
		_tr_pos[slot] = _tr_pos[slot - 1]
		_tr_col[slot] = _tr_col[slot - 1]
		_tr_radius[slot] = _tr_radius[slot - 1]
		_tr_mask[slot] = _tr_mask[slot - 1]
		_tr_phase[slot] = _tr_phase[slot - 1]
		_tr_dist_sq[slot] = _tr_dist_sq[slot - 1]
		slot -= 1
	_tr_pos[slot] = pos
	_tr_col[slot] = col
	_tr_radius[slot] = rad
	_tr_mask[slot] = mask
	_tr_phase[slot] = phase
	_tr_dist_sq[slot] = dsq


func is_water_at(world_pos: Vector2) -> bool:
	var rid: StringName = WorldLayout.region_at(world_pos)
	if rid == &"":
		if is_instance_valid(_terrain):
			return _terrain.water_depth(world_pos) > 0.05
		if is_instance_valid(_world) and _world.get("_loaded_chunks") == null:
			return _check_region_node_water(_world, &"_standalone", world_pos)
		return false

	var chunk: Node2D = _find_loaded_region_chunk(rid)
	if chunk == null:
		return false
	return _check_region_node_water(chunk, rid, world_pos)


func _find_loaded_region_chunk(rid: StringName) -> Node2D:
	if is_instance_valid(_world):
		var loaded_v: Variant = _world.get("_loaded_chunks")
		if loaded_v is Dictionary:
			var node_v: Variant = (loaded_v as Dictionary).get(rid, null)
			if node_v is Node2D and is_instance_valid(node_v):
				return node_v as Node2D
	if SceneService.ref != null:
		var bw: BenuaWorld = SceneService.ref.get_benua_world()
		if bw != null and is_instance_valid(bw):
			var loaded_bw: Dictionary = bw.get_loaded_chunks()
			var bw_node: Variant = loaded_bw.get(rid, null)
			if bw_node is Node2D and is_instance_valid(bw_node):
				return bw_node as Node2D
	if is_instance_valid(_world) and _world.get("_loaded_chunks") == null:
		return _world
	return null


func _check_region_node_water(root: Node2D, rid: StringName, world_pos: Vector2) -> bool:
	var ctx: Dictionary = _contexts.get(rid, {}) as Dictionary
	if ctx.is_empty() or int(ctx["source"]) != root.get_instance_id():
		ctx = _build_region_context(root, rid)
		_contexts[rid] = ctx
	var local: Vector2 = root.to_local(world_pos)
	var bridges: Array[Rect2] = ctx["bridges"] as Array[Rect2]
	for br: Rect2 in bridges:
		if br.has_point(local):
			return false
	if is_instance_valid(_terrain) and _terrain.get_local_decks().has(Vector2i((world_pos / 16.0).floor())):
		return false
	var cell: Vector2i = Vector2i((local / 16.0).floor())
	var gter: TileMapLayer = ctx["terrain"] as TileMapLayer
	if gter != null and is_instance_valid(gter) and gter.get_cell_source_id(cell) != -1:
		var ac: Vector2i = gter.get_cell_atlas_coords(cell)
		return ac.x >= 12 and ac.y >= 0 and ac.y <= 1
	var gwat: TileMapLayer = ctx["water"] as TileMapLayer
	if gwat != null and is_instance_valid(gwat):
		return gwat.get_cell_source_id(cell) != -1
	return false


func _build_region_context(root: Node2D, rid: StringName) -> Dictionary:
	var bridges: Array[Rect2] = []
	var bd_list: Array = BridgesData.LIST.get(rid, []) as Array
	for rect_v: Variant in bd_list:
		bridges.append(Rect2(rect_v as Rect2i).grow(2.0))
	for parent: Node in [root, root.get_node_or_null("YSorted")]:
		if parent == null:
			continue
		for child: Node in parent.get_children():
			if child is DockBoatRig:
				var dock: DockBoatRig = child as DockBoatRig
				var area: Rect2 = dock.get_pier_local_rect()
				if area.has_area():
					bridges.append(Rect2(root.to_local(dock.global_position) + area.position, area.size).grow(2.0))
			elif child is Sprite2D and child.name.begins_with("Bridge") and not child.name.begins_with("BridgeRail_"):
				var spr: Sprite2D = child as Sprite2D
				if spr.texture != null:
					bridges.append((root.global_transform.affine_inverse() * spr.global_transform) * spr.get_rect())
	return {
		"source": root.get_instance_id(),
		"terrain": root.get_node_or_null("GroundTerrain") as TileMapLayer,
		"water": root.get_node_or_null("GroundWater") as TileMapLayer,
		"bridges": bridges,
	}


func _draw() -> void:
	if not _active:
		return
	var rain_damp: float = lerpf(1.0, 0.45, _rain_intensity)
	var ox: float = global_position.x
	var oy: float = global_position.y

	# 1. Refleksi bayangan mahkota pohon tepi air (paling belakang)
	if _tr_count > 0:
		var tr_base_a: float = (0.28 if _is_lake_view else 0.21) * rain_damp * lerpf(1.0, 0.55, _night_factor)
		if tr_base_a > 0.03:
			for ti: int in _tr_count:
				var tp: Vector2 = _tr_pos[ti]
				var tcol: Color = _tr_col[ti]
				var trad: float = _tr_radius[ti]
				var tmask: int = _tr_mask[ti]
				var tph: float = _tr_phase[ti]
				var bx: float = roundf(tp.x - ox)
				var by: float = roundf(tp.y - oy)
				for si: int in TREE_STRIP_DY.size():
					if (tmask & (1 << si)) == 0:
						continue
					var dy: float = TREE_STRIP_DY[si]
					var sway: float = roundf(sin(_time * 2.1 + float(si) * 0.72 + tph) * 1.5)
					var hw: float = maxf(2.0, roundf(trad * TREE_STRIP_WF[si]))
					var fade: float = lerpf(0.95, 0.52, float(si) / 5.0)
					var strip_h: float = 2.0 if si == 0 or si == 5 else 3.0
					draw_rect(
						Rect2(bx - hw + sway, by + dy, hw * 2.0, strip_h),
						Color(tcol.r, tcol.g, tcol.b, tr_base_a * fade)
					)

	# 2. Refleksi siluet terbalik Arka & NPC terdekat
	if _act_count > 0:
		for ai: int in _act_count:
			var ap: Vector2 = _act_pos[ai]
			var bcol: Color = _act_body_col[ai]
			var hcol: Color = _act_head_col[ai]
			var alpha: float = _act_alpha[ai]
			var amask: int = _act_mask[ai]
			var aph: float = _act_phase[ai]
			var ax: float = roundf(ap.x - ox)
			var ay: float = roundf(ap.y - oy)
			for si: int in ACTOR_STRIP_DY.size():
				if (amask & (1 << si)) == 0:
					continue
				var dy: float = ACTOR_STRIP_DY[si]
				var world_y: float = ap.y + dy
				var sway: float = roundf(sin(_time * 2.8 + world_y * 0.55 + aph) * 1.4)
				var hw: float = ACTOR_STRIP_HW[si]
				var c: Color = hcol if si >= 4 else bcol
				var fade: float = lerpf(1.0, 0.58, float(si) / 5.0)
				draw_rect(
					Rect2(ax - hw + sway, ay + dy, hw * 2.0, 2.0),
					Color(c.r, c.g, c.b, alpha * fade)
				)

	# 3. Kolom pantulan cahaya lentera/lampu jalan & kristal malam digambar di _LampGlowWaterLayer (aditif unshaded).
	if _lamp_glow_layer == null or not is_instance_valid(_lamp_glow_layer):
		_draw_lamp_reflections(self)


func _draw_lamp_reflections(target: CanvasItem) -> void:
	if not _active or _lmp_count <= 0:
		return
	var ox: float = global_position.x
	var oy: float = global_position.y
	var lake_boost: float = 1.22 if _is_lake_view else 1.0
	for li: int in _lmp_count:
		var lp: Vector2 = _lmp_pos[li]
		var lcol: Color = _lmp_col[li]
		var len_v: float = clampf(_lmp_en[li], 0.25, 1.2)
		var lmask: int = _lmp_mask[li]
		var lph: float = _lmp_phase[li]
		var is_c: bool = _lmp_crystal[li] != 0
		var lx: float = roundf(lp.x - ox)
		var ly: float = roundf(lp.y - oy)
		var base_la: float = clampf(0.56 * len_v * lake_boost * lerpf(1.0, 0.65, _rain_intensity), 0.14, 0.72)
		var core_r: float = 0.85 if is_c else 1.0
		var core_g: float = 0.98 if is_c else 0.95
		var core_b: float = 1.0 if is_c else 0.74
		for si: int in LAMP_STRIP_DY.size():
			if (lmask & (1 << si)) == 0:
				continue
			var dy: float = LAMP_STRIP_DY[si]
			var wave: float = sin(_time * 3.1 + float(si) * 0.85 + lph)
			var sway: float = roundf(wave * (1.2 + float(si) * 0.18))
			var bar_w: float = maxf(3.0, roundf(LAMP_STRIP_W[si] + wave * 1.2))
			var fade: float = lerpf(1.0, 0.34, float(si) / 7.0)
			var sx: float = roundf(lx - bar_w * 0.5 + sway)
			target.draw_rect(
				Rect2(sx, ly + dy, bar_w, 1.0),
				Color(lcol.r, lcol.g, lcol.b, base_la * fade)
			)
			if si <= 4:
				var cw: float = maxf(2.0, roundf(bar_w * 0.45))
				target.draw_rect(
					Rect2(roundf(sx + (bar_w - cw) * 0.5), ly + dy, cw, 1.0),
					Color(core_r, core_g, core_b, base_la * fade * 0.92)
				)
			elif si >= 5:
				# Kilau pecah terputus di ekor bawah pantulan
				var spark_dx: float = roundf(cos(_time * 3.8 + float(si) * 1.7 + lph) * 2.0)
				target.draw_rect(
					Rect2(roundf(lx + spark_dx), ly + dy + 1.0, 2.0, 1.0),
					Color(core_r, core_g, core_b, base_la * fade * 0.65)
				)

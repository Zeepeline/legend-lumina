class_name WorldMapCanvas
extends Control
## Kanvas visual interaktif Peta Benua Lumina dengan pan seret, zoom, marker wilayah, gua, dan posisi Arka.

signal region_selected(region_id: StringName)
signal npc_selected(info: Dictionary)
signal pin_changed

const MIN_ZOOM: float = 0.018
const MAX_ZOOM: float = 0.140
const DEFAULT_ZOOM: float = 0.036
const PULSE_STEP: float = 1.0 / 15.0
const MARKER_CACHE_STEP: float = 0.50

const REGION_TEXTURES: Dictionary = {
	&"village": preload("res://assets/art/ground/gnd_village_custom.png"),
	&"lake": preload("res://assets/art/ground/gnd_lake_custom.png"),
	&"meadow": preload("res://assets/art/ground/gnd_meadow_custom.png"),
	&"forest": preload("res://assets/art/ground/gnd_forest_custom.png"),
	&"deepwood": preload("res://assets/art/ground/gnd_deepwood_custom.png"),
	&"river": preload("res://assets/art/ground/gnd_river_custom.png"),
	&"swamp": preload("res://assets/art/ground/gnd_swamp_custom.png"),
	&"snow": preload("res://assets/art/ground/gnd_snow_custom.png"),
	&"road": preload("res://assets/art/ground/gnd_road_custom.png"),
	&"kgate": preload("res://assets/art/ground/gnd_kgate_custom.png"),
	&"kpasar": preload("res://assets/art/ground/gnd_kpasar_custom.png"),
	&"kakademi": preload("res://assets/art/ground/gnd_kakademi_custom.png"),
	&"kbawah": preload("res://assets/art/ground/gnd_kbawah_custom.png"),
	&"kpermukiman": preload("res://assets/art/ground/gnd_kpermukiman_custom.png"),
}

const SHORT_LABELS: Dictionary = {
	&"village": "Desa",
	&"lake": "Danau",
	&"meadow": "Padang",
	&"forest": "Hutan",
	&"deepwood": "H. Dalam",
	&"river": "Sungai",
	&"swamp": "Rawa",
	&"snow": "P. Beku",
	&"road": "Jl. Raya",
	&"kgate": "Gerbang",
	&"kpasar": "Pasar",
	&"kakademi": "Akademi",
	&"kbawah": "Bawah",
	&"kpermukiman": "Perm.",
}

## Peta wilayah & titik awal 8 sekutu utama untuk Pin NPC Real-Time (R-05)
const NPC_HOME_MAP: Dictionary = {
	&"Lina": {"region": &"village", "fallback": Vector2(398.0, 250.0), "indoor_gate": false},
	&"TetuaBram": {"region": &"village", "fallback": Vector2(486.0, 145.0), "indoor_gate": false},
	&"PakBesi": {"region": &"village", "fallback": Vector2(856.0, 568.0), "indoor_gate": false},
	&"PemburuRaka": {"region": &"forest", "fallback": Vector2(540.0, 115.0), "indoor_gate": false},
	&"PendetaElian": {"region": &"lake", "fallback": Vector2(945.0, 500.0), "indoor_gate": true},
	&"PertapaSura": {"region": &"swamp", "fallback": Vector2(490.0, 290.0), "indoor_gate": false},
	&"PenjagaNila": {"region": &"snow", "fallback": Vector2(565.0, 1080.0), "indoor_gate": false},
	&"GuruLestari": {"region": &"kbawah", "fallback": Vector2(665.0, 560.0), "indoor_gate": false},
}

var _pan_center_world: Vector2 = Vector2(3900.0, 2200.0)
var _zoom: float = DEFAULT_ZOOM
var _selected_id: StringName = &"village"
var _selected_npc_id: StringName = &""
var _npc_portraits: Dictionary = {}
var show_poi_markers: bool = true
var _dragging: bool = false
var _drag_moved: bool = false
var _drag_start_pos: Vector2 = Vector2.ZERO
var _last_drag_pos: Vector2 = Vector2.ZERO
var _pulse_time: float = 0.0
var _pulse_redraw_accum: float = 0.0
var _cache_refresh_accum: float = 0.0
var _cache_dirty: bool = true
var _cached_show_npcs: bool = true
var _cached_show_pois: bool = true
var _cached_visited_count: int = -1
var _cached_ritual_mask: int = -1
var _cached_npc_markers: Array[Dictionary] = []
var _cached_poi_markers: Array[Dictionary] = []


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP


func invalidate_marker_cache() -> void:
	_cache_dirty = true


static func _compute_ritual_state_mask(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	var mask: int = 0
	var ritual_flags: Array[String] = [
		"snow_brazier_south_lit", "snow_brazier_north_lit",
		"meadow_chime_west_tuned", "meadow_chime_east_tuned",
		"lake_lantern_east_lit", "lake_lantern_north_lit",
		"swamp_ward_west_purified", "swamp_ward_east_purified",
	]
	for i: int in ritual_flags.size():
		if bool(gs.flags.get(ritual_flags[i], false)):
			mask |= (1 << i)
	return mask


func _ensure_marker_cache() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var cur_npcs: bool = gs != null and gs.show_map_npcs
	var cur_pois: bool = show_poi_markers
	var cur_vis: int = gs.visited_maps.size() if gs != null else 0
	var cur_rmask: int = _compute_ritual_state_mask(gs)
	if _cache_dirty or cur_npcs != _cached_show_npcs or cur_pois != _cached_show_pois or cur_vis != _cached_visited_count or cur_rmask != _cached_ritual_mask:
		_cached_show_npcs = cur_npcs
		_cached_show_pois = cur_pois
		_cached_visited_count = cur_vis
		_cached_ritual_mask = cur_rmask
		_cached_npc_markers = get_live_npc_markers()
		_cached_poi_markers = get_discovered_poi_markers()
		_cache_dirty = false


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_pulse_time += delta
	_pulse_redraw_accum += delta
	_cache_refresh_accum += delta
	if _cache_refresh_accum >= MARKER_CACHE_STEP:
		_cache_refresh_accum = 0.0
		_cache_dirty = true
	if _pulse_redraw_accum >= PULSE_STEP:
		_pulse_redraw_accum = fmod(_pulse_redraw_accum, PULSE_STEP)
		queue_redraw()


func set_selected_id(rid: StringName) -> void:
	_selected_id = rid
	_selected_npc_id = &""
	queue_redraw()


func get_selected_id() -> StringName:
	return _selected_id


func get_selected_npc_id() -> StringName:
	return _selected_npc_id


func _portrait_for_ally(ally: Dictionary) -> Texture2D:
	var aid: StringName = ally["id"] as StringName
	if _npc_portraits.has(aid):
		return _npc_portraits[aid] as Texture2D
	var sp: String = str(ally.get("sprite_path", ""))
	var tex: Texture2D = null
	if not sp.is_empty() and ResourceLoader.exists(sp):
		var sheet: Texture2D = ResourceLoader.load(sp) as Texture2D
		tex = DialogueBox.portrait_from_sheet(sheet)
	_npc_portraits[aid] = tex
	return tex


## Mengembalikan daftar lokasi real-time sekutu kunci yang wilayahnya sudah dikenal/dikunjungi.
func get_live_npc_markers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or not gs.show_map_npcs:
		return out
	# Kumpulkan posisi live NpcActor yang sedang aktif di BenuaWorld bila ada
	var live_pos: Dictionary = {}
	var tree: SceneTree = get_tree()
	if tree != null:
		for node: Node in tree.get_nodes_in_group(&"npcs"):
			if node is Node2D and is_instance_valid(node):
				var nm: StringName = StringName(node.name)
				if NPC_HOME_MAP.has(nm):
					live_pos[nm] = (node as Node2D).global_position
	var h: float = gs.world_hour
	var dow: int = gs.day_of_week()
	for ally: Dictionary in BondDatabase.ALLIES:
		var aid: StringName = ally["id"] as StringName
		if not NPC_HOME_MAP.has(aid):
			continue
		var cfg: Dictionary = NPC_HOME_MAP[aid] as Dictionary
		var rid: StringName = cfg["region"] as StringName
		var reg_path: String = WorldLayout.path_from_id(rid)
		var met_key: String = "met_%s" % str(ally["name_key"])
		var visible_now: bool = (rid == &"village") or gs.visited_maps.has(reg_path) or bool(gs.flags.get(met_key, false)) or gs.get_bond_points(aid) > 0
		if not visible_now:
			continue
		var slot: Dictionary = NpcScheduleDatabase.get_slot_for_hour(String(aid), h, dow)
		var wpos: Vector2 = Vector2.ZERO
		if live_pos.has(aid) and not bool(cfg["indoor_gate"]):
			wpos = live_pos[aid] as Vector2
		else:
			var r_rect: Rect2i = WorldLayout.get_rect(rid)
			var local_p: Vector2 = cfg["fallback"] as Vector2
			if not bool(cfg["indoor_gate"]) and slot.has("pos"):
				local_p = slot["pos"] as Vector2
			wpos = Vector2(r_rect.position) + local_p
		var activity: String = str(slot.get("activity", ""))
		if activity.is_empty():
			activity = tr(String(ally["role_key"]))
		out.append({
			"id": aid,
			"name": tr(String(ally["name_key"])),
			"region_id": rid,
			"region_name": str(WorldLayout.get_region(rid).get("name", String(rid))),
			"world_pos": wpos,
			"activity": activity,
			"bond_rank": gs.get_bond_rank(aid),
			"portrait": _portrait_for_ally(ally),
		})
	return out


func zoom_in() -> void:
	_zoom = clampf(_zoom * 1.25, MIN_ZOOM, MAX_ZOOM)
	queue_redraw()


func zoom_out() -> void:
	_zoom = clampf(_zoom * 0.80, MIN_ZOOM, MAX_ZOOM)
	queue_redraw()


func fit_continent() -> void:
	var b: Rect2i = WorldLayout.continent_bounds()
	var c: Vector2 = Vector2(b.position) + Vector2(b.size) * 0.5
	_pan_center_world = c
	if size.x > 16.0 and size.y > 16.0:
		var zx: float = (size.x - 24.0) / maxf(1.0, float(b.size.x))
		var zy: float = (size.y - 32.0) / maxf(1.0, float(b.size.y))
		_zoom = clampf(minf(zx, zy), MIN_ZOOM, MAX_ZOOM)
	else:
		_zoom = DEFAULT_ZOOM
	queue_redraw()


func focus_player() -> void:
	_pan_center_world = _player_world_position()
	_zoom = clampf(maxf(_zoom, 0.048), MIN_ZOOM, MAX_ZOOM)
	queue_redraw()


func world_to_canvas(world_pos: Vector2) -> Vector2:
	return size * 0.5 + (world_pos - _pan_center_world) * _zoom


func canvas_to_world(canvas_pos: Vector2) -> Vector2:
	return _pan_center_world + (canvas_pos - size * 0.5) / _zoom


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			zoom_in()
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			zoom_out()
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			_toggle_pin_at_canvas(mb.position)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_dragging = true
				_drag_moved = false
				_drag_start_pos = mb.position
				_last_drag_pos = mb.position
			else:
				if _dragging and not _drag_moved:
					_pick_at(mb.position)
				_dragging = false
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var diff: Vector2 = mm.position - _last_drag_pos
		_last_drag_pos = mm.position
		if mm.position.distance_to(_drag_start_pos) > 4.0:
			_drag_moved = true
		_pan_center_world -= diff / _zoom
		queue_redraw()
		accept_event()
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_dragging = true
			_drag_moved = false
			_drag_start_pos = st.position
			_last_drag_pos = st.position
		else:
			if _dragging and not _drag_moved:
				_pick_at(st.position)
			_dragging = false
		accept_event()
	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		_drag_moved = true
		_pan_center_world -= sd.relative / _zoom
		queue_redraw()
		accept_event()


func _pick_at(canvas_pos: Vector2) -> void:
	# 1. Hit-test ikon NPC real-time terlebih dahulu bila pin NPC aktif
	var npcs: Array[Dictionary] = get_live_npc_markers()
	var best_npc: Dictionary = {}
	var best_d: float = 9.5
	for info: Dictionary in npcs:
		var nc: Vector2 = world_to_canvas(info["world_pos"] as Vector2)
		var d: float = canvas_pos.distance_to(nc)
		if d <= best_d:
			best_d = d
			best_npc = info
	if not best_npc.is_empty():
		_selected_npc_id = best_npc["id"] as StringName
		_selected_id = best_npc["region_id"] as StringName
		npc_selected.emit(best_npc)
		queue_redraw()
		return

	_selected_npc_id = &""
	for m: Dictionary in WorldLayout.SPECIAL_MARKERS:
		var mc: Vector2 = world_to_canvas(m["world_pos"] as Vector2)
		if canvas_pos.distance_to(mc) <= 11.0:
			_selected_id = m["id"] as StringName
			region_selected.emit(_selected_id)
			queue_redraw()
			return

	var wp: Vector2 = canvas_to_world(canvas_pos)
	var rid: StringName = WorldLayout.region_at(wp)
	if rid != &"":
		_selected_id = rid
		region_selected.emit(rid)
		queue_redraw()


func _toggle_pin_at_canvas(canvas_pos: Vector2) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if gs.map_pin_active:
		var cur_p: Vector2 = world_to_canvas(gs.map_pin_world_pos)
		if canvas_pos.distance_to(cur_p) <= 12.0:
			gs.clear_map_pin()
			pin_changed.emit()
			queue_redraw()
			return
	gs.set_map_pin(canvas_to_world(canvas_pos))
	pin_changed.emit()
	queue_redraw()


func _lost_gold_world_position(gs: GameStateStore) -> Vector2:
	if gs == null or gs.lost_gold_amount <= 0 or gs.lost_gold_map.is_empty():
		return Vector2(-99999.0, -99999.0)
	var rid: StringName = WorldLayout.id_from_path(gs.lost_gold_map)
	if WorldLayout.is_benua_id(rid):
		var r: Rect2i = WorldLayout.get_rect(rid)
		return Vector2(r.position) + gs.lost_gold_pos
	for m: Dictionary in WorldLayout.SPECIAL_MARKERS:
		if str(m["path"]) == gs.lost_gold_map:
			return m["world_pos"] as Vector2
	return Vector2(-99999.0, -99999.0)


func _player_world_position() -> Vector2:
	if SceneService.ref != null:
		var p: Node2D = SceneService.ref.get_current_player()
		if p != null and is_instance_valid(p) and GameStateStore.ref != null:
			var cur_id: StringName = WorldLayout.id_from_path(GameStateStore.ref.current_map)
			if WorldLayout.is_benua_id(cur_id):
				return p.global_position
	if GameStateStore.ref != null:
		var cid: StringName = WorldLayout.id_from_path(GameStateStore.ref.current_map)
		if WorldLayout.is_benua_id(cid):
			var r: Rect2i = WorldLayout.get_rect(cid)
			return Vector2(r.position) + Vector2(r.size) * 0.5
		for m: Dictionary in WorldLayout.SPECIAL_MARKERS:
			if (m["id"] as StringName) == cid:
				return m["world_pos"] as Vector2
	var vr: Rect2i = WorldLayout.get_rect(&"village")
	return Vector2(vr.position) + Vector2(vr.size) * 0.5


func get_active_quest_targets(gs: GameStateStore) -> Array[StringName]:
	if gs == null:
		return []
	if StoryDatabase.is_story_active(gs.story_stage):
		var s_rid: StringName = StoryDatabase.target_region_for(gs.story_stage, gs.flags)
		if s_rid != &"":
			return [s_rid]
		return []
	var snap: Dictionary = gs.quest_snapshot()
	var aq: Dictionary = QuestDatabase.active_quest_for(snap, gs.claimed_quests, gs.story_stage, gs.accepted_quests)
	if not aq.is_empty() and not QuestDatabase.is_completed(aq, snap):
		return QuestDatabase.target_regions_for_quest(aq["id"] as StringName, snap)
	return []


func _draw() -> void:
	# Latar laut/perairan RPG klasik di sekeliling Benua Lumina
	draw_rect(Rect2(Vector2.ZERO, size), Color("#1b496b"))

	var grid_step: float = 1000.0
	var top_left_w: Vector2 = canvas_to_world(Vector2.ZERO)
	var bot_right_w: Vector2 = canvas_to_world(size)
	var gx_start: float = floorf(top_left_w.x / grid_step) * grid_step
	var gx: float = gx_start
	while gx <= bot_right_w.x:
		var cx: float = world_to_canvas(Vector2(gx, 0.0)).x
		draw_line(Vector2(cx, 0.0), Vector2(cx, size.y), Color(0.55, 0.78, 0.92, 0.10), 1.0)
		gx += grid_step
	var gy_start: float = floorf(top_left_w.y / grid_step) * grid_step
	var gy: float = gy_start
	while gy <= bot_right_w.y:
		var cy: float = world_to_canvas(Vector2(0.0, gy)).y
		draw_line(Vector2(0.0, cy), Vector2(size.x, cy), Color(0.55, 0.78, 0.92, 0.10), 1.0)
		gy += grid_step

	var gs: GameStateStore = GameStateStore.ref
	var cur_path: String = gs.current_map if gs != null else ""
	var quest_targets: Array[StringName] = get_active_quest_targets(gs)
	var pulse_alpha: float = 0.55 + 0.38 * (0.5 + 0.5 * sin(_pulse_time * 4.2))

	# Lapisan 1: Render peta daratan asli (gnd_*_custom.png) menyambung menjadi satu benua utuh
	for k: Variant in WorldLayout.REGIONS.keys():
		var rid: StringName = k as StringName
		var reg: Dictionary = WorldLayout.REGIONS[rid]
		var r: Rect2i = reg["rect"]
		var tl: Vector2 = world_to_canvas(Vector2(r.position))
		var sz: Vector2 = Vector2(r.size) * _zoom
		var draw_r: Rect2 = Rect2(tl, sz)
		if draw_r.end.x < -8.0 or draw_r.position.x > size.x + 8.0 or draw_r.end.y < -8.0 or draw_r.position.y > size.y + 8.0:
			continue
		# Tepi pantai/bayangan lembut di sekitar benua
		draw_rect(draw_r.grow(2.5), Color(0.08, 0.22, 0.34, 0.45))

	var font: Font = ThemeDB.fallback_font
	var region_labels: Array[Dictionary] = []
	for k: Variant in WorldLayout.REGIONS.keys():
		var rid: StringName = k as StringName
		var reg: Dictionary = WorldLayout.REGIONS[rid]
		var r: Rect2i = reg["rect"]
		var tl: Vector2 = world_to_canvas(Vector2(r.position))
		var sz: Vector2 = Vector2(r.size) * _zoom
		var draw_r: Rect2 = Rect2(tl, sz)
		if draw_r.end.x < -8.0 or draw_r.position.x > size.x + 8.0 or draw_r.end.y < -8.0 or draw_r.position.y > size.y + 8.0:
			continue

		var map_path: String = str(reg["path"])
		var is_vis: bool = gs != null and gs.visited_maps.has(map_path)
		var is_cur: bool = cur_path == map_path
		var is_sel: bool = _selected_id == rid
		var is_q_target: bool = quest_targets.has(rid)

		var tex: Texture2D = REGION_TEXTURES.get(rid, null) as Texture2D
		if tex != null:
			var tint: Color = Color.WHITE if is_vis else Color(0.54, 0.58, 0.66, 0.94)
			if rid == &"deepwood" and is_vis:
				tint = Color(0.76, 0.86, 0.78, 1.0)
			draw_texture_rect(tex, draw_r, false, tint)
		else:
			var col: Color = reg.get("color", Color("#4e7844"))
			draw_rect(draw_r, col if is_vis else col.darkened(0.55))

		if is_q_target:
			draw_rect(draw_r.grow(-1.0), Color(1.0, 0.82, 0.20, pulse_alpha), false, 1.8)
		if is_sel or is_cur:
			var border_col: Color = Color(0.98, 0.86, 0.36, 0.95) if is_sel else Color(0.42, 0.96, 0.84, 0.85)
			draw_rect(draw_r, border_col, false, 1.6 if is_sel else 1.1)

		if draw_r.size.x >= 18.0 and draw_r.size.y >= 12.0:
			region_labels.append({
				"rid": rid,
				"name": str(reg["name"]),
				"rect": draw_r,
				"visited": is_vis,
			})

		if is_q_target:
			var qpos: Vector2 = Vector2(draw_r.get_center().x, draw_r.position.y + minf(6.5, draw_r.size.y * 0.28))
			_draw_quest_diamond(qpos, pulse_alpha)

	# Jalur dagang Karavan Benua & posisi real-time ContinentCaravan
	for ci: int in range(BenuaWorld.CARAVAN_ROUTE.size() - 1):
		var a_c: Vector2 = world_to_canvas(BenuaWorld.CARAVAN_ROUTE[ci])
		var b_c: Vector2 = world_to_canvas(BenuaWorld.CARAVAN_ROUTE[ci + 1])
		var seg_d: float = a_c.distance_to(b_c)
		var dots: int = maxi(2, int(seg_d / 6.0))
		for di: int in range(dots + 1):
			var dp: Vector2 = a_c.lerp(b_c, float(di) / float(dots))
			draw_circle(dp, 0.9, Color(0.96, 0.84, 0.52, 0.45))
	if SceneService.ref != null:
		var bw: BenuaWorld = SceneService.ref.get_benua_world()
		if bw != null:
			var cpos: Vector2 = world_to_canvas(bw.get_caravan_position())
			draw_rect(Rect2(cpos - Vector2(3.5, 2.5), Vector2(7.0, 5.0)), Color(0.46, 0.28, 0.14, 0.96))
			draw_rect(Rect2(cpos - Vector2(3.5, 2.5), Vector2(7.0, 5.0)), Color(0.98, 0.84, 0.42, 0.95), false, 1.0)
			draw_circle(cpos + Vector2(2.2, -2.0), 1.4, Color(1.0, 0.92, 0.48, 1.0))

	# Penanda khusus (Gua Batu, Arena Latihan)
	for m: Dictionary in WorldLayout.SPECIAL_MARKERS:
		var mid: StringName = m["id"]
		var mpath: String = str(m["path"])
		var mpos: Vector2 = world_to_canvas(m["world_pos"] as Vector2)
		var is_sel_m: bool = _selected_id == mid
		var is_vis_m: bool = gs != null and gs.visited_maps.has(mpath)
		var is_qm: bool = quest_targets.has(mid)
		if is_qm:
			draw_arc(mpos, 7.2 + sin(_pulse_time * 4.2) * 1.2, 0.0, TAU, 20, Color(1.0, 0.84, 0.20, pulse_alpha), 1.4)
		var mc: Color = m["color"] if is_vis_m else (m["color"] as Color).darkened(0.45)
		var mr: float = 5.5 if is_sel_m else 4.5
		var poly: PackedVector2Array = PackedVector2Array([
			mpos + Vector2(0.0, -mr), mpos + Vector2(mr, 0.0),
			mpos + Vector2(0.0, mr), mpos + Vector2(-mr, 0.0),
		])
		draw_colored_polygon(poly, mc)
		var m_rim: Color = Color(0.98, 0.84, 0.34) if (is_sel_m or is_qm) else Color(0.90, 0.88, 0.80)
		draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[0]]), m_rim, 1.2)
		var m_lbl: String = str(m["name"])
		if _zoom < 0.045:
			if mid == &"training_glade":
				m_lbl = "Latih"
			elif mid == &"cave":
				m_lbl = "Gua"
		var m_tpos: Vector2 = mpos + (Vector2(-32.0, 9.5) if mid == &"training_glade" else Vector2(-22.0, 10.5))
		draw_string_outline(font, m_tpos, m_lbl, HORIZONTAL_ALIGNMENT_CENTER, 44, 5, 2, Color(0.05, 0.07, 0.10, 0.92))
		draw_string(font, m_tpos, m_lbl, HORIZONTAL_ALIGNMENT_CENTER, 44, 5, Color(0.94, 0.9, 0.78))

	# Lensa POI Eksplorasi (Patung Cahaya, Perkemahan Api Unggun, & Prasasti Kuno)
	_draw_poi_markers()

	# Penanda posisi Arka berkedip real-time
	var p_world: Vector2 = _player_world_position()
	var ppos: Vector2 = world_to_canvas(p_world)

	# Garis bantu & ikon Pin Tujuan Kustom
	if gs != null and gs.map_pin_active:
		var pin_c: Vector2 = world_to_canvas(gs.map_pin_world_pos)
		var dist_c: float = ppos.distance_to(pin_c)
		var steps_p: int = maxi(2, int(dist_c / 8.0))
		for pi: int in range(1, steps_p):
			if pi % 2 == 1:
				var pt_d: Vector2 = ppos.lerp(pin_c, float(pi) / float(steps_p))
				draw_circle(pt_d, 1.0, Color(1.0, 0.56, 0.42, 0.72))
		draw_line(pin_c, pin_c + Vector2(0.0, -8.0), Color(0.18, 0.10, 0.08, 0.95), 2.0)
		var flag_poly: PackedVector2Array = PackedVector2Array([
			pin_c + Vector2(0.0, -8.0),
			pin_c + Vector2(6.5, -5.5),
			pin_c + Vector2(0.0, -3.0),
		])
		draw_colored_polygon(flag_poly, Color(0.96, 0.32, 0.26, 1.0))
		draw_circle(pin_c, 2.0, Color(1.0, 0.90, 0.45, 1.0))

	# Penanda Jejak Cahaya (emas gugur yang belum diambil)
	if gs != null and gs.lost_gold_amount > 0:
		var tr_w: Vector2 = _lost_gold_world_position(gs)
		if tr_w.x > -90000.0:
			var tr_c: Vector2 = world_to_canvas(tr_w)
			var tr_pulse: float = 5.5 + sin(_pulse_time * 5.8) * 2.0
			draw_arc(tr_c, tr_pulse, 0.0, TAU, 18, Color(1.0, 0.88, 0.30, 0.88), 1.3)
			var tr_poly: PackedVector2Array = PackedVector2Array([
				tr_c + Vector2(0.0, -4.5), tr_c + Vector2(3.5, 0.0),
				tr_c + Vector2(0.0, 4.5), tr_c + Vector2(-3.5, 0.0),
			])
			draw_colored_polygon(tr_poly, Color(1.0, 0.92, 0.36, 1.0))

	# Pin Posisi NPC Real-Time (R-05) — lencana potret adaptif zoom agar tidak menumpuk label wilayah
	_draw_npc_pins(font)

	# Lapisan teks nama wilayah digambar setelah potret NPC agar tetap tajam & mudah dibaca
	_draw_region_labels(font, region_labels)

	var pulse_r: float = 4.5 + sin(_pulse_time * 5.0) * 1.8
	draw_circle(ppos, pulse_r, Color(0.32, 0.94, 1.0, 0.32))
	draw_circle(ppos, 2.8, Color(0.25, 0.95, 1.0, 1.0))
	draw_arc(ppos, 3.0, 0.0, TAU, 16, Color(1.0, 1.0, 1.0, 0.95), 1.0)


func _draw_region_labels(font: Font, labels: Array[Dictionary]) -> void:
	for item: Dictionary in labels:
		var rid: StringName = item["rid"] as StringName
		var full_name: String = str(item["name"])
		var draw_r: Rect2 = item["rect"] as Rect2
		var is_vis: bool = bool(item["visited"])
		var label_str: String = full_name if _zoom >= 0.048 else str(SHORT_LABELS.get(rid, full_name))
		var f_sz: int = 6 if _zoom >= 0.042 else 5
		var txt_col: Color = Color(1.0, 0.98, 0.90, 0.98) if is_vis else Color(0.78, 0.82, 0.88, 0.84)
		var y_pos: float = draw_r.get_center().y + 2.5
		if _zoom < 0.045:
			match rid:
				&"village":
					y_pos = draw_r.end.y - 1.5
				&"meadow":
					y_pos = draw_r.position.y + 6.5
				&"lake":
					y_pos = draw_r.position.y + 6.5
				&"forest":
					y_pos = draw_r.end.y - 2.0
				&"snow":
					y_pos = draw_r.position.y + 7.5
				&"kbawah":
					y_pos = draw_r.position.y + 7.5
				&"kpasar":
					y_pos = draw_r.end.y - 2.5
				&"kpermukiman":
					y_pos = draw_r.position.y + 7.5
		var max_w: int = maxi(32, int(draw_r.size.x) + (6 if _zoom < 0.045 else 10))
		var tpos: Vector2 = Vector2(draw_r.get_center().x - float(max_w) * 0.5, y_pos)
		draw_string_outline(font, tpos, label_str, HORIZONTAL_ALIGNMENT_CENTER, max_w, f_sz, 2, Color(0.05, 0.07, 0.10, 0.94))
		draw_string(font, tpos, label_str, HORIZONTAL_ALIGNMENT_CENTER, max_w, f_sz, txt_col)


func _draw_npc_pins(font: Font) -> void:
	_ensure_marker_cache()
	var markers: Array[Dictionary] = _cached_npc_markers
	if markers.is_empty():
		return
	var compact_zoom: bool = _zoom < 0.045
	var min_sep: float = 8.5 if compact_zoom else 11.0
	var placed: Array[Vector2] = []
	for info: Dictionary in markers:
		var aid: StringName = info["id"] as StringName
		var nc: Vector2 = world_to_canvas(info["world_pos"] as Vector2).round()
		if compact_zoom and (info.get("region_id", &"") as StringName) == &"village":
			nc.y -= 3.0
		# Pisahkan dengan rapi jika dua NPC berdekatan pada zoom jauh
		var tries: int = 0
		while tries < 4:
			var collided: bool = false
			for prev_p: Vector2 in placed:
				if nc.distance_to(prev_p) < min_sep:
					nc.x += min_sep
					collided = true
					break
			if not collided:
				break
			tries += 1
		placed.append(nc)
		if nc.x < -10.0 or nc.x > size.x + 10.0 or nc.y < -10.0 or nc.y > size.y + 10.0:
			continue
		var is_sel_n: bool = _selected_npc_id == aid
		var rank: int = int(info["bond_rank"])
		var half: float = 6.0 if is_sel_n else (3.5 if compact_zoom else 5.0)
		var box: Rect2 = Rect2(nc - Vector2(half, half), Vector2(half * 2.0, half * 2.0))
		# Bayangan & bingkai kayu-emas
		draw_rect(Rect2(box.position + Vector2(1.0, 1.0), box.size), Color(0.06, 0.04, 0.04, 0.72))
		var rim_col: Color = Color(1.0, 0.90, 0.36, 1.0) if is_sel_n else (Color(0.96, 0.78, 0.42, 0.96) if rank >= 2 else Color(0.86, 0.76, 0.58, 0.95))
		draw_rect(box.grow(1.0), Color(0.20, 0.12, 0.08, 0.96))
		draw_rect(box, rim_col)
		var inner: Rect2 = box.grow(-1.0)
		draw_rect(inner, Color(0.92, 0.86, 0.74, 1.0))
		var ptex: Texture2D = info["portrait"] as Texture2D
		if ptex != null:
			draw_texture_rect(ptex, inner, false)
		else:
			draw_circle(nc, 2.5, Color(0.42, 0.72, 0.94, 1.0))
		# Label nama mungil saat dipilih atau zoom cukup dekat (>= 0.055)
		if is_sel_n or _zoom >= 0.055:
			var nm: String = str(info["name"])
			var lpos: Vector2 = Vector2(nc.x - 28.0, box.end.y + 6.5)
			draw_string_outline(font, lpos, nm, HORIZONTAL_ALIGNMENT_CENTER, 56, 5, 2, Color(0.08, 0.05, 0.04, 0.94))
			draw_string(font, lpos, nm, HORIZONTAL_ALIGNMENT_CENTER, 56, 5, Color(1.0, 0.95, 0.76, 1.0) if is_sel_n else Color(0.95, 0.93, 0.86, 0.92))


func _draw_quest_diamond(pos: Vector2, alpha: float) -> void:
	var r: float = 3.6
	var outer: PackedVector2Array = PackedVector2Array([
		pos + Vector2(0.0, -r - 1.0), pos + Vector2(r + 1.0, 0.0),
		pos + Vector2(0.0, r + 1.0), pos + Vector2(-r - 1.0, 0.0),
	])
	var inner: PackedVector2Array = PackedVector2Array([
		pos + Vector2(0.0, -r), pos + Vector2(r, 0.0),
		pos + Vector2(0.0, r), pos + Vector2(-r, 0.0),
	])
	draw_colored_polygon(outer, Color(0.12, 0.08, 0.03, 0.92))
	draw_colored_polygon(inner, Color(1.0, 0.84, 0.20, clampf(alpha + 0.15, 0.0, 1.0)))
	draw_circle(pos + Vector2(0.0, -0.6), 1.0, Color(1.0, 0.98, 0.82, 0.95))


func get_discovered_poi_markers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var gs: GameStateStore = GameStateStore.ref
	if not show_poi_markers or gs == null:
		return out
	for k: Variant in WorldLayout.REGIONS.keys():
		var rid: StringName = k as StringName
		var path: String = WorldLayout.path_from_id(rid)
		if rid != &"village" and not gs.visited_maps.has(path):
			continue
		var origin: Vector2 = Vector2(WorldLayout.get_rect(rid).position)
		if WorldSecretsSpawner.LIGHT_SHRINES.has(rid):
			var sh_cfg: Dictionary = WorldSecretsSpawner.LIGHT_SHRINES[rid] as Dictionary
			out.append({
				"kind": "shrine",
				"region_id": rid,
				"world_pos": origin + (sh_cfg["pos"] as Vector2),
			})
		if WorldSecretsSpawner.RUNESTONES.has(rid):
			var r_cfg: Dictionary = WorldSecretsSpawner.RUNESTONES[rid] as Dictionary
			var flag_s: String = str(r_cfg.get("flag", ""))
			out.append({
				"kind": "runestone",
				"region_id": rid,
				"world_pos": origin + (r_cfg["pos"] as Vector2),
				"read": not flag_s.is_empty() and bool(gs.flags.get(flag_s, false)),
			})
		if WorldMicroPoiSpawner.REGION_POIS.has(rid):
			var plist: Array = WorldMicroPoiSpawner.REGION_POIS[rid] as Array
			for item_v: Variant in plist:
				var item: Dictionary = item_v as Dictionary
				if str(item.get("kind", "")) == "camp":
					out.append({
						"kind": "camp",
						"region_id": rid,
						"world_pos": origin + (item["pos"] as Vector2),
					})
		if rid == &"snow":
			for br_spec: Array in [[Vector2(488.0, 1016.0), "snow_brazier_south_lit"], [Vector2(864.0, 528.0), "snow_brazier_north_lit"]]:
				out.append({
					"kind": "ritual",
					"region_id": rid,
					"world_pos": origin + (br_spec[0] as Vector2),
					"active": bool(gs.flags.get(str(br_spec[1]), false)),
				})
		elif rid == &"meadow":
			for ch_spec: Array in [[Vector2(438.0, 470.0), "meadow_chime_west_tuned"], [Vector2(1081.0, 360.0), "meadow_chime_east_tuned"]]:
				out.append({
					"kind": "ritual",
					"region_id": rid,
					"world_pos": origin + (ch_spec[0] as Vector2),
					"active": bool(gs.flags.get(str(ch_spec[1]), false)),
				})
		elif rid == &"lake":
			for lk_spec: Array in [[Vector2(1072.0, 520.0), "lake_lantern_east_lit"], [Vector2(690.0, 214.0), "lake_lantern_north_lit"]]:
				out.append({
					"kind": "ritual",
					"region_id": rid,
					"world_pos": origin + (lk_spec[0] as Vector2),
					"active": bool(gs.flags.get(str(lk_spec[1]), false)),
				})
		elif rid == &"swamp":
			for sw_spec: Array in [[Vector2(328.0, 419.0), "swamp_ward_west_purified"], [Vector2(920.0, 528.0), "swamp_ward_east_purified"]]:
				out.append({
					"kind": "ritual",
					"region_id": rid,
					"world_pos": origin + (sw_spec[0] as Vector2),
					"active": bool(gs.flags.get(str(sw_spec[1]), false)),
				})
	return out


func _draw_poi_markers() -> void:
	_ensure_marker_cache()
	var list: Array[Dictionary] = _cached_poi_markers
	if list.is_empty():
		return
	for poi: Dictionary in list:
		var pc: Vector2 = world_to_canvas(poi["world_pos"] as Vector2).round()
		if pc.x < -8.0 or pc.x > size.x + 8.0 or pc.y < -8.0 or pc.y > size.y + 8.0:
			continue
		var kind: String = str(poi["kind"])
		match kind:
			"shrine":
				var sr: float = 3.2
				var s_poly: PackedVector2Array = PackedVector2Array([
					pc + Vector2(0.0, -sr), pc + Vector2(sr * 0.85, 0.0),
					pc + Vector2(0.0, sr), pc + Vector2(-sr * 0.85, 0.0),
				])
				draw_colored_polygon(s_poly, Color(0.52, 0.96, 1.0, 0.96))
				draw_polyline(PackedVector2Array([s_poly[0], s_poly[1], s_poly[2], s_poly[3], s_poly[0]]), Color(0.08, 0.16, 0.24, 0.95), 1.0)
			"camp":
				draw_rect(Rect2(pc - Vector2(2.5, 2.5), Vector2(5.0, 5.0)), Color(0.18, 0.08, 0.04, 0.92))
				draw_rect(Rect2(pc - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), Color(1.0, 0.56, 0.18, 0.98))
				draw_rect(Rect2(pc - Vector2(0.5, 1.5), Vector2(1.0, 2.0)), Color(1.0, 0.94, 0.52, 1.0))
			"runestone":
				var is_read: bool = bool(poi.get("read", false))
				draw_rect(Rect2(pc - Vector2(2.5, 3.0), Vector2(5.0, 6.0)), Color(0.10, 0.12, 0.18, 0.94))
				var fill_c: Color = Color(1.0, 0.88, 0.36, 0.98) if is_read else Color(0.68, 0.84, 0.96, 0.95)
				draw_rect(Rect2(pc - Vector2(1.5, 2.0), Vector2(3.0, 4.0)), fill_c)
			"ritual":
				var is_act: bool = bool(poi.get("active", false))
				var r_col: Color = Color(1.0, 0.84, 0.28, 0.98) if is_act else Color(0.62, 0.82, 0.90, 0.90)
				draw_circle(pc, 2.8, Color(0.14, 0.10, 0.08, 0.94))
				draw_circle(pc, 1.8, r_col)

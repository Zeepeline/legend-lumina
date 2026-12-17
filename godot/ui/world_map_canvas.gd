class_name WorldMapCanvas
extends Control
## Kanvas visual interaktif Peta Benua Lumina dengan pan seret, zoom, marker wilayah, gua, dan posisi Arka.

signal region_selected(region_id: StringName)
signal npc_selected(info: Dictionary)
signal landmark_selected(info: Dictionary)
signal fleet_selected(fleet_id: StringName)
signal pin_changed

const ATLAS := preload("res://assets/art/ui/atlas_lumina.png")
const BANNERS := preload("res://assets/art/ui/atlas_lumina_nama.png")
const V2_PORTRAIT := preload("res://assets/rig_3d_v2/items/v2_portrait.gd")

const MAP_IC_CAMP: Texture2D = preload("res://assets/art/ui/map/map_camp.png")
const MAP_IC_SHRINE: Texture2D = preload("res://assets/art/ui/map/map_shrine.png")
const MAP_IC_RUNESTONE: Texture2D = preload("res://assets/art/ui/map/map_runestone.png")
const MAP_IC_RUNESTONE_READ: Texture2D = preload("res://assets/art/ui/map/map_runestone_read.png")
const MAP_IC_RITUAL: Texture2D = preload("res://assets/art/ui/map/map_ritual.png")
const MAP_IC_RITUAL_IDLE: Texture2D = preload("res://assets/art/ui/map/map_ritual_idle.png")
const MAP_IC_LANDMARK: Texture2D = preload("res://assets/art/ui/map/map_landmark.png")
const MAP_IC_CART: Texture2D = preload("res://assets/art/ui/map/map_cart.png")
const MAP_IC_BOAT: Texture2D = preload("res://assets/art/ui/map/map_boat.png")
const MAP_IC_BEACON: Texture2D = preload("res://assets/art/ui/map/map_beacon.png")
const MAP_IC_PIN: Texture2D = preload("res://assets/art/ui/map/map_pin.png")
const MAP_IC_LOST_GOLD: Texture2D = preload("res://assets/art/ui/map/map_lost_gold.png")
const MAP_IC_QUEST: Texture2D = preload("res://assets/art/ui/map/map_quest.png")

const NPC_PORTRAIT_ALIASES: Dictionary = {
	"lina": "Lina",
	"npc_lina": "Lina",
	"npc_lina_name": "Lina",
	"girl": "Lina",
	"tetua_bram": "TetuaBram",
	"tetuabram": "TetuaBram",
	"bram": "TetuaBram",
	"elder": "TetuaBram",
	"npc_elder": "TetuaBram",
	"npc_elder_name": "TetuaBram",
	"pak_besi": "PakBesi",
	"pakbesi": "PakBesi",
	"besi": "PakBesi",
	"smith": "PakBesi",
	"npc_smith": "PakBesi",
	"npc_smith_name": "PakBesi",
	"pemburu_raka": "PemburuRaka",
	"pembururaka": "PemburuRaka",
	"raka": "PemburuRaka",
	"hunter": "PemburuRaka",
	"npc_hunter": "PemburuRaka",
	"npc_hunter_name": "PemburuRaka",
	"pendeta_elian": "PendetaElian",
	"pendetaelian": "PendetaElian",
	"elian": "PendetaElian",
	"priest": "PendetaElian",
	"npc_priest": "PendetaElian",
	"npc_priest_name": "PendetaElian",
	"pertapa_sura": "PertapaSura",
	"pertapasura": "PertapaSura",
	"sura": "PertapaSura",
	"hermit": "PertapaSura",
	"npc_hermit": "PertapaSura",
	"npc_hermit_name": "PertapaSura",
	"penjaga_nila": "PenjagaNila",
	"penjaganila": "PenjagaNila",
	"nila": "PenjagaNila",
	"npc_nila": "PenjagaNila",
	"npc_nila_name": "PenjagaNila",
	"guru_lestari": "GuruLestari",
	"gurulestari": "GuruLestari",
	"lestari": "GuruLestari",
	"npc_lestari": "GuruLestari",
	"bu_rina": "BuRina",
	"burina": "BuRina",
	"rina": "BuRina",
	"npc_rina": "BuRina",
	"bu_prapti": "BuPrapti",
	"buprapti": "BuPrapti",
	"prapti": "BuPrapti",
	"npc_prapti": "BuPrapti",
	"galih": "Galih",
	"npc_galih": "Galih",
	"nimas": "Nimas",
	"npc_nimas": "Nimas",
	"juragan_mahesa": "JuraganMahesa",
	"juraganmahesa": "JuraganMahesa",
	"mahesa": "JuraganMahesa",
	"npc_mahesa": "JuraganMahesa",
	"nahkoda_pandu": "NahkodaPandu",
	"nahkodapandu": "NahkodaPandu",
	"pandu": "NahkodaPandu",
	"npc_pandu": "NahkodaPandu",
	"wakil_dewan_widya": "WakilDewanWidya",
	"wakildewanwidya": "WakilDewanWidya",
	"dewan_widya": "WakilDewanWidya",
	"widya": "WakilDewanWidya",
	"npc_dewan_widya": "WakilDewanWidya",
	"saudagar_prawira": "SaudagarPrawira",
	"saudagarprawira": "SaudagarPrawira",
	"prawira": "SaudagarPrawira",
	"npc_prawira": "SaudagarPrawira",
	"rektor_seno": "RektorSeno",
	"rektorseno": "RektorSeno",
	"seno": "RektorSeno",
	"npc_seno": "RektorSeno",
	"kang_jati": "KangJati",
	"kangjati": "KangJati",
	"jati": "KangJati",
	"npc_jati": "KangJati",
	"kinanti": "Kinanti",
	"npc_kinanti": "Kinanti",
	"kapten_bratasena": "KaptenBratasena",
	"kaptenbratasena": "KaptenBratasena",
	"bratasena": "KaptenBratasena",
	"npc_bratasena": "KaptenBratasena",
	"ratu_wali_nirmala": "RatuWaliNirmala",
	"ratuwalinirmala": "RatuWaliNirmala",
	"wali_nirmala": "RatuWaliNirmala",
	"nirmala": "RatuWaliNirmala",
	"npc_wali_nirmala": "RatuWaliNirmala",
	"panglima_gandewa": "PanglimaGandewa",
	"panglimagandewa": "PanglimaGandewa",
	"panglima_agung_gandewa": "PanglimaGandewa",
	"gandewa": "PanglimaGandewa",
	"npc_panglima_gandewa": "PanglimaGandewa",
	"bendahara_dananjaya": "BendaharaDananjaya",
	"bendaharadananjaya": "BendaharaDananjaya",
	"bendahara_utama_dananjaya": "BendaharaDananjaya",
	"dananjaya": "BendaharaDananjaya",
	"npc_bendahara_dananjaya": "BendaharaDananjaya",
	"pangeran_cakra": "PangeranCakra",
	"pangerancakra": "PangeranCakra",
	"cakra": "PangeranCakra",
	"npc_pangeran_cakra": "PangeranCakra",
	"duta_soraya": "DutaSoraya",
	"dutasoraya": "DutaSoraya",
	"soraya": "DutaSoraya",
	"npc_duta_soraya": "DutaSoraya",
	"ksatria_wira": "KsatriaWira",
	"ksatriawira": "KsatriaWira",
	"wira": "KsatriaWira",
	"npc_ksatria_wira": "KsatriaWira",
}
# Proyeksi ilustrasi V7 dari koordinat dunia ke piksel atlas.
const ATLAS_ORIGIN := Vector2(414, 47)
const ATLAS_SCALE := 0.0062
const ATLAS_LIMIT := 0.012
const BANNER_IDS := [&"kpasar", &"village", &"deepwood", &"swamp"]
const BANNER_CENTERS := [Vector2(362, 79), Vector2(395, 173), Vector2(397, 252), Vector2(677, 241)]
const MIN_ZOOM: float = 0.002
const MAX_ZOOM: float = 0.140
const DEFAULT_ZOOM: float = 0.036
const PULSE_STEP: float = 1.0 / 15.0
const MARKER_CACHE_STEP: float = 0.50
const FLEET_ROUTE_DOWNSAMPLE_STEP_PX: float = 160.0
const FLEET_CHOKEPOINT_KEEP_RADIUS_PX: float = 88.0
const FLEET_PICK_RADIUS_PX: float = 12.0
const BOAT_BEACON_MIN_ZOOM: float = 0.040

const COL_LAND_ROUTE_NORMAL: Color = Color(0.84, 0.65, 0.30, 0.34)
const COL_LAND_ROUTE_ACTIVE: Color = Color(0.95, 0.78, 0.36, 0.84)
const COL_SEA_ROUTE_NORMAL: Color = Color(0.32, 0.76, 0.88, 0.40)
const COL_SEA_ROUTE_ACTIVE: Color = Color(0.46, 0.88, 0.98, 0.84)
const COL_ROUTE_DISRUPTED: Color = Color(0.94, 0.38, 0.24, 0.72)
const COL_ROUTE_DISRUPTED_ACTIVE: Color = Color(0.98, 0.46, 0.28, 0.90)
const ATLAS_TOOLBAR_EDGE_Y: float = 24.0
const ATLAS_FOOTER_HEIGHT: float = 67.0
const ATLAS_EDGE_SHADE_BANDS: int = 5
const ATLAS_EDGE_SHADE_STEP_PX: float = 2.0
const COL_ATLAS_BG: Color = Color("#a59567")
const COL_ATLAS_EDGE_SHADE: Color = Color(0.18, 0.14, 0.10, 1.0)

const SHORT_LABELS: Dictionary = {
	&"village": "Desa",
	&"desa_pertanian": "D. Tani",
	&"desa_rempah": "D. Rempah",
	&"desa_ternak": "D. Ternak",
	&"desa_pesisir": "D. Pesisir",
	&"ibu_kota": "Ibu Kota",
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
	&"cave": "Gua",
	&"training_glade": "Latih",
}

const NEW_SETTLEMENT_IDS: Array[StringName] = [
	&"desa_pertanian",
	&"desa_rempah",
	&"desa_ternak",
	&"desa_pesisir",
	&"ibu_kota",
]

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
var _selected_landmark_id: String = ""
var selected_fleet_id: StringName = &""
var _hovered_fleet_id: StringName = &""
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
var _land_mesh: ArrayMesh = null
# Dua piksel dunia setara maksimal 0,28 piksel kanvas pada zoom tertinggi.
const MAP_TOLERANCE := 2.0
var _coast := PackedVector2Array()
var _lake := PackedVector2Array()
var _lake_bounds: Rect2 = Rect2()
var _biome_polys: Array[Dictionary] = []
var _relief: Array[Dictionary] = []
var _rivers: Array[Dictionary] = []
var _roads: Array[Dictionary] = []
var _caravan_path := PackedVector2Array()
var _cached_fleet_routes: Dictionary = {}
var _cached_fleet_route_bounds: Dictionary = {}
var _cached_fleet_screen_bufs: Dictionary = {}
var _fleet_routes_cached_sim: Object = null
var _hull_poly_buf: PackedVector2Array = PackedVector2Array()
var _hull_line_buf: PackedVector2Array = PackedVector2Array()
var _beacon_outer_buf: PackedVector2Array = PackedVector2Array()
var _beacon_inner_buf: PackedVector2Array = PackedVector2Array()


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_caravan_path = NavigationServer2D.simplify_path(PackedVector2Array(BenuaWorld.CARAVAN_ROUTE), MAP_TOLERANCE)
	_hull_poly_buf.resize(4)
	_hull_line_buf.resize(5)
	_beacon_outer_buf.resize(4)
	_beacon_inner_buf.resize(4)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _hovered_fleet_id != &"":
		_hovered_fleet_id = &""
		queue_redraw()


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
	if not is_finite(delta) or delta <= 0.0:
		return
	if not is_visible_in_tree():
		return
	_pulse_time = fmod(_pulse_time + delta, 3600.0)
	_pulse_redraw_accum += delta
	_cache_refresh_accum += delta
	if _cache_refresh_accum >= MARKER_CACHE_STEP:
		_cache_refresh_accum = fmod(_cache_refresh_accum, MARKER_CACHE_STEP)
		_cache_dirty = true
	if _pulse_redraw_accum >= PULSE_STEP:
		_pulse_redraw_accum = fmod(_pulse_redraw_accum, PULSE_STEP)
		queue_redraw()


static func canonical_region_name(rid: StringName, fallback: String = "") -> String:
	var id_str: String = String(rid)
	var key: String = "map_%s" % id_str
	var translated: String = String(TranslationServer.translate(StringName(key)))
	if translated != key and not translated.is_empty():
		return ContinentGeography.sanitize_text(translated)
	if ContinentGeography.CANONICAL_REGION_NAMES.has(id_str):
		return ContinentGeography.canonical_region_name(id_str)
	if not fallback.is_empty():
		return ContinentGeography.sanitize_text(fallback)
	return ContinentGeography.sanitize_text(id_str)


static func get_all_special_markers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m: Dictionary in WorldLayout.SPECIAL_MARKERS:
		var mid: StringName = m["id"] as StringName
		var copy: Dictionary = m.duplicate()
		copy["name"] = canonical_region_name(mid, str(m.get("name", String(mid))))
		out.append(copy)
	return out


static func get_continent_landmarks() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for marker_v: Variant in ContinentGeography.data().get("landmarks", []):
		if not (marker_v is Dictionary):
			continue
		var marker: Dictionary = marker_v as Dictionary
		var raw: Array = marker.get("position", []) as Array
		if raw.size() < 2:
			continue
		var lid: String = str(marker.get("id", ""))
		var desc: String = ContinentGeography.landmark_description(lid)
		if desc.is_empty():
			desc = str(marker.get("description", ""))
		out.append({
			"id": lid,
			"name": ContinentGeography.canonical_landmark_name(lid),
			"description": ContinentGeography.sanitize_text(desc),
			"world_pos": Vector2(float(raw[0]), float(raw[1])),
		})
	return out


func set_selected_id(rid: StringName) -> void:
	_selected_id = rid
	_selected_npc_id = &""
	_selected_landmark_id = ""
	selected_fleet_id = &""
	_hovered_fleet_id = &""
	queue_redraw()


func get_selected_id() -> StringName:
	return _selected_id


func get_selected_npc_id() -> StringName:
	return _selected_npc_id


func get_selected_landmark_id() -> String:
	return _selected_landmark_id


func set_selected_fleet_id(fid: StringName) -> void:
	selected_fleet_id = fid
	if fid != &"":
		_selected_npc_id = &""
		_selected_landmark_id = ""
	queue_redraw()


func get_selected_fleet_id() -> StringName:
	return selected_fleet_id


func cycle_selected_fleet(step: int = 1) -> StringName:
	var order: Array[StringName] = WorldTransportSim.FLEET_ORDER
	if order.is_empty():
		return &""
	var dir_step: int = 1 if step >= 0 else -1
	var cur_idx: int = order.find(selected_fleet_id)
	var next_idx: int = 0
	if cur_idx < 0:
		next_idx = 0 if dir_step > 0 else (order.size() - 1)
	else:
		next_idx = posmod(cur_idx + dir_step, order.size())
	var fid: StringName = order[next_idx]
	selected_fleet_id = fid
	_selected_npc_id = &""
	_selected_landmark_id = ""
	fleet_selected.emit(fid)
	queue_redraw()
	return fid


static func _downsample_fleet_route(raw_pts: PackedVector2Array, chokepoint_pos: Vector2) -> PackedVector2Array:
	var n: int = raw_pts.size()
	if n <= 2:
		return raw_pts.duplicate()
	var cp_idx: int = -1
	var best_cp_d2: float = INF
	var has_cp: bool = chokepoint_pos != Vector2.ZERO
	if has_cp:
		for i: int in range(1, n - 1):
			var d2: float = raw_pts[i].distance_squared_to(chokepoint_pos)
			if d2 < best_cp_d2:
				best_cp_d2 = d2
				cp_idx = i
	var keep_cp_r2: float = FLEET_CHOKEPOINT_KEEP_RADIUS_PX * FLEET_CHOKEPOINT_KEEP_RADIUS_PX
	var out: PackedVector2Array = PackedVector2Array()
	out.append(raw_pts[0])
	var seg_acc: float = 0.0
	for i: int in range(1, n - 1):
		var pt: Vector2 = raw_pts[i]
		seg_acc += raw_pts[i - 1].distance_to(pt)
		var near_cp: bool = (i == cp_idx) or (has_cp and absi(i - cp_idx) <= 1 and pt.distance_squared_to(chokepoint_pos) <= keep_cp_r2)
		var sharp_turn: bool = false
		if seg_acc >= 64.0:
			var prev_kept: Vector2 = out[out.size() - 1]
			var v_in: Vector2 = pt - prev_kept
			var v_out: Vector2 = raw_pts[i + 1] - pt
			if v_in.length_squared() > 1.0 and v_out.length_squared() > 1.0:
				sharp_turn = v_in.normalized().dot(v_out.normalized()) < 0.80
		if near_cp or seg_acc >= FLEET_ROUTE_DOWNSAMPLE_STEP_PX or sharp_turn:
			if out[out.size() - 1].distance_squared_to(pt) > 1.0:
				out.append(pt)
			seg_acc = 0.0
			if i == cp_idx and has_cp and pt.distance_squared_to(chokepoint_pos) > 16.0 and chokepoint_pos.distance_squared_to(raw_pts[n - 1]) > 16.0:
				out.append(chokepoint_pos)
	var end_pt: Vector2 = raw_pts[n - 1]
	if out[out.size() - 1].distance_squared_to(end_pt) <= 1.0 and out.size() >= 2:
		out[out.size() - 1] = end_pt
	else:
		out.append(end_pt)
	return out


func ensure_fleet_route_cache(tsim: Object = null) -> void:
	var sim_obj: Object = tsim
	if sim_obj == null:
		var gs: GameStateStore = GameStateStore.ref
		if gs != null:
			sim_obj = gs.get(&"transport_sim") as Object
	if sim_obj == null or not sim_obj.has_method(&"get_route_points"):
		return
	if _fleet_routes_cached_sim == sim_obj and _cached_fleet_routes.size() == WorldTransportSim.FLEET_ORDER.size():
		return
	_cached_fleet_routes.clear()
	_cached_fleet_route_bounds.clear()
	_cached_fleet_screen_bufs.clear()
	var has_fleet_state: bool = sim_obj.has_method(&"get_fleet_state")
	for fid: StringName in WorldTransportSim.FLEET_ORDER:
		var raw_v: Variant = sim_obj.call(&"get_route_points", fid)
		var raw_pts: PackedVector2Array = raw_v as PackedVector2Array if raw_v is PackedVector2Array else PackedVector2Array()
		var cp_pos: Vector2 = Vector2.ZERO
		if has_fleet_state:
			var st_v: Variant = sim_obj.call(&"get_fleet_state", fid)
			if st_v is Dictionary:
				cp_pos = (st_v as Dictionary).get("chokepoint_pos", Vector2.ZERO) as Vector2
		var down_pts: PackedVector2Array = _downsample_fleet_route(raw_pts, cp_pos)
		_cached_fleet_routes[fid] = down_pts
		_cached_fleet_route_bounds[fid] = _points_bounds(down_pts).grow(64.0)
		var scr_buf: PackedVector2Array = PackedVector2Array()
		scr_buf.resize(down_pts.size())
		_cached_fleet_screen_bufs[fid] = scr_buf
	if _cached_fleet_routes.size() == WorldTransportSim.FLEET_ORDER.size():
		_fleet_routes_cached_sim = sim_obj


func get_cached_fleet_routes() -> Dictionary:
	ensure_fleet_route_cache()
	return _cached_fleet_routes


func get_active_boat_rescue_beacons() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var gs: GameStateStore = GameStateStore.ref
	var tsim: Object = gs.get(&"transport_sim") as Object if gs != null else null
	if tsim == null or not tsim.has_method(&"get_all_fleet_states"):
		return out
	var raw_fleets: Variant = tsim.call(&"get_all_fleet_states")
	if not (raw_fleets is Array):
		return out
	for entry_v: Variant in (raw_fleets as Array):
		if not (entry_v is Dictionary):
			continue
		var st: Dictionary = entry_v as Dictionary
		var mode: StringName = st.get("mode", &"cart") as StringName
		var status: StringName = st.get("status", &"en_route") as StringName
		if mode != &"boat" or status != &"disrupted":
			continue
		var fid: StringName = st.get("id", &"") as StringName
		var shore_wpos: Vector2 = BenuaTrafficController.CURATED_BOAT_SHORE_SPOTS.get(fid, Vector2.ZERO) as Vector2
		if shore_wpos == Vector2.ZERO:
			continue
		var boat_wpos: Vector2 = st.get("pos", Vector2.ZERO) as Vector2
		var show_tether: bool = _zoom >= BOAT_BEACON_MIN_ZOOM or selected_fleet_id == fid or _hovered_fleet_id == fid
		out.append({
			"fleet_id": fid,
			"boat_world_pos": boat_wpos,
			"shore_world_pos": shore_wpos,
			"boat_canvas_pos": world_to_canvas(boat_wpos),
			"shore_canvas_pos": world_to_canvas(shore_wpos),
			"visible_on_canvas": show_tether,
		})
	return out


static func _resolve_v2_npc_key(raw_key: String) -> String:
	var clean: String = raw_key.strip_edges()
	if clean.is_empty():
		return ""
	if V2ItemCatalog.has_npc_outfit(clean):
		return clean
	var compact: String = clean.replace(" ", "")
	if compact != clean and V2ItemCatalog.has_npc_outfit(compact):
		return compact
	var low: String = clean.to_lower().replace(" ", "_")
	var aliased: String = str(NPC_PORTRAIT_ALIASES.get(low, ""))
	if not aliased.is_empty() and V2ItemCatalog.has_npc_outfit(aliased):
		return aliased
	var low_compact: String = low.replace("_", "")
	var aliased_compact: String = str(NPC_PORTRAIT_ALIASES.get(low_compact, ""))
	if not aliased_compact.is_empty() and V2ItemCatalog.has_npc_outfit(aliased_compact):
		return aliased_compact
	var pascal: String = ""
	for part: String in low.split("_", false):
		if part == "npc" or part == "name":
			continue
		pascal += part.substr(0, 1).to_upper() + part.substr(1)
	if not pascal.is_empty() and V2ItemCatalog.has_npc_outfit(pascal):
		return pascal
	return ""


static func resolve_ally_portrait(ally: Dictionary) -> Texture2D:
	for cand_key: String in ["id", "npc_key", "name_key", "name"]:
		var raw_cand: String = str(ally.get(cand_key, "")).strip_edges()
		if raw_cand.is_empty():
			continue
		var npc_key: String = _resolve_v2_npc_key(raw_cand)
		if not npc_key.is_empty():
			var v2_tex: Texture2D = V2_PORTRAIT.for_npc(npc_key)
			if v2_tex != null:
				return v2_tex
	var skin_id: String = str(ally.get("rig_skin", ally.get("skin", ""))).strip_edges()
	if not skin_id.is_empty():
		var skin_tex: Texture2D = V2_PORTRAIT.for_skin(skin_id)
		if skin_tex != null:
			return skin_tex
	var sp: String = str(ally.get("sprite_path", "")).strip_edges()
	if not sp.is_empty() and ResourceLoader.exists(sp):
		var sheet: Texture2D = ResourceLoader.load(sp) as Texture2D
		return DialogueBox.portrait_from_sheet(sheet)
	return null


func _portrait_for_ally(ally: Dictionary) -> Texture2D:
	var aid_str: String = str(ally.get("id", "")).strip_edges()
	var aid: StringName = StringName(aid_str)
	if aid != &"" and _npc_portraits.has(aid):
		return _npc_portraits[aid] as Texture2D
	var tex: Texture2D = resolve_ally_portrait(ally)
	if aid != &"":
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
	var current_map: Node2D = SceneService.ref.get_current_map() as Node2D if SceneService.ref != null else null
	var local_rid: StringName = WorldLayout.id_from_path(gs.current_map)
	if tree != null and not gs.is_indoor:
		for node: Node in tree.get_nodes_in_group(&"npcs"):
			if node is Node2D and is_instance_valid(node):
				var nm: StringName = StringName(node.name)
				if NPC_HOME_MAP.has(nm):
					var point: Vector2 = (node as Node2D).global_position
					if current_map != null and not current_map is BenuaWorld and WorldLayout.is_benua_id(local_rid):
						point = Vector2(WorldLayout.get_rect(local_rid).position) + current_map.to_local(point)
					live_pos[nm] = point
	var h: float = gs.world_hour
	var dow: int = gs.day_of_week()
	for ally: Dictionary in BondDatabase.ALLIES:
		var aid: StringName = ally["id"] as StringName
		if not NPC_HOME_MAP.has(aid):
			continue
		var cfg: Dictionary = NPC_HOME_MAP[aid] as Dictionary
		var rid: StringName = cfg["region"] as StringName
		if not WorldLayout.is_benua_id(rid):
			continue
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
			"region_name": canonical_region_name(rid, str(WorldLayout.get_region(rid).get("name", String(rid)))),
			"world_pos": wpos,
			"activity": ContinentGeography.sanitize_text(activity),
			"bond_rank": gs.get_bond_rank(aid),
			"portrait": _portrait_for_ally(ally),
		})
	return out


func zoom_in() -> void:
	_zoom = clampf(_zoom * 1.25, MIN_ZOOM, MAX_ZOOM)
	_hovered_fleet_id = &""
	queue_redraw()


func zoom_out() -> void:
	_zoom = clampf(_zoom * 0.80, MIN_ZOOM, MAX_ZOOM)
	_hovered_fleet_id = &""
	queue_redraw()


func fit_continent() -> void:
	# Sisakan ruang untuk bilah atas dan bawah. Potong hanya laut di sisi atlas.
	var ratio := (size - Vector2(0, 76)) / Vector2(800, 324)
	_zoom = clampf(minf(ratio.x, ratio.y) * ATLAS_SCALE, MIN_ZOOM, MAX_ZOOM)
	_pan_center_world = (ATLAS.get_size() * 0.5 - ATLAS_ORIGIN) / ATLAS_SCALE + Vector2(0, 14) / _zoom
	_hovered_fleet_id = &""
	queue_redraw()


func focus_player() -> void:
	_pan_center_world = _player_world_position()
	_zoom = clampf(maxf(_zoom, 0.048), MIN_ZOOM, MAX_ZOOM)
	_hovered_fleet_id = &""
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
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if _dragging:
			var diff: Vector2 = mm.position - _last_drag_pos
			_last_drag_pos = mm.position
			if mm.position.distance_to(_drag_start_pos) > 4.0:
				_drag_moved = true
				_hovered_fleet_id = &""
			_pan_center_world -= diff / _zoom
			queue_redraw()
			accept_event()
		else:
			var hov_fid: StringName = _find_nearest_fleet_at(mm.position, FLEET_PICK_RADIUS_PX)
			if hov_fid != _hovered_fleet_id:
				_hovered_fleet_id = hov_fid
				queue_redraw()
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


func _find_nearest_fleet_at(canvas_pos: Vector2, max_radius: float) -> StringName:
	var res: Dictionary = _query_nearest_fleet_at(canvas_pos, max_radius)
	return res.get("id", &"") as StringName


func _query_nearest_fleet_at(canvas_pos: Vector2, max_radius: float) -> Dictionary:
	var gs: GameStateStore = GameStateStore.ref
	var tsim: Object = gs.get(&"transport_sim") as Object if gs != null else null
	if tsim == null or not tsim.has_method(&"get_all_fleet_states"):
		return {"id": &"", "dist": INF}
	var raw_fleets: Variant = tsim.call(&"get_all_fleet_states")
	if not (raw_fleets is Array):
		return {"id": &"", "dist": INF}
	var best_fid: StringName = &""
	var best_d: float = max_radius
	for entry_v: Variant in (raw_fleets as Array):
		if not (entry_v is Dictionary):
			continue
		var st: Dictionary = entry_v as Dictionary
		var fid: StringName = st.get("id", &"") as StringName
		if fid == &"":
			continue
		var fpos: Vector2 = world_to_canvas(st.get("pos", Vector2.ZERO) as Vector2)
		var d: float = canvas_pos.distance_to(fpos)
		var mode: StringName = st.get("mode", &"cart") as StringName
		var status: StringName = st.get("status", &"en_route") as StringName
		if mode == &"boat" and status == &"disrupted" and (_zoom >= BOAT_BEACON_MIN_ZOOM or selected_fleet_id == fid):
			var shore_wpos: Vector2 = BenuaTrafficController.CURATED_BOAT_SHORE_SPOTS.get(fid, Vector2.ZERO) as Vector2
			if shore_wpos != Vector2.ZERO:
				d = minf(d, canvas_pos.distance_to(world_to_canvas(shore_wpos)))
		if d <= best_d:
			if best_fid != &"" and absf(d - best_d) <= 1.25 and best_fid == selected_fleet_id and fid != selected_fleet_id:
				best_d = d
				best_fid = fid
			elif d < best_d or best_fid == &"":
				best_d = d
				best_fid = fid
	return {"id": best_fid, "dist": best_d}


func _compute_npc_pin_canvas_positions(markers: Array[Dictionary]) -> Array[Vector2]:
	var placed: Array[Vector2] = []
	var compact_zoom: bool = _zoom < 0.045
	var min_sep: float = 8.5 if compact_zoom else 11.0
	for info: Dictionary in markers:
		var nc: Vector2 = world_to_canvas(info["world_pos"] as Vector2).round()
		if compact_zoom and (info.get("region_id", &"") as StringName) == &"village":
			nc.y -= 3.0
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
	return placed


func pick_at_canvas(canvas_pos: Vector2) -> void:
	_pick_at(canvas_pos)


func _pick_at(canvas_pos: Vector2) -> void:
	# Kumpulkan kandidat pin titik (Armada, NPC, Special Marker, Landmark, & Pusat Wilayah)
	var fleet_hit: Dictionary = _query_nearest_fleet_at(canvas_pos, FLEET_PICK_RADIUS_PX)
	var best_fid: StringName = fleet_hit["id"] as StringName
	var best_fleet_d: float = float(fleet_hit["dist"])

	var npcs: Array[Dictionary] = get_live_npc_markers()
	var npc_positions: Array[Vector2] = _compute_npc_pin_canvas_positions(npcs)
	var best_npc: Dictionary = {}
	var best_npc_d: float = 9.5
	var found_npc: bool = false
	for ni: int in range(npcs.size()):
		var nc: Vector2 = npc_positions[ni]
		var dn: float = canvas_pos.distance_to(nc)
		if dn <= best_npc_d:
			best_npc_d = dn
			best_npc = npcs[ni]
			found_npc = true

	var best_spec: Dictionary = {}
	var best_spec_d: float = 11.0
	var found_spec: bool = false
	for m: Dictionary in get_all_special_markers():
		var mc: Vector2 = world_to_canvas(m["world_pos"] as Vector2)
		var ds: float = canvas_pos.distance_to(mc)
		if ds <= best_spec_d:
			best_spec_d = ds
			best_spec = m
			found_spec = true

	var best_lm: Dictionary = {}
	var best_lm_d: float = 8.5
	var found_lm: bool = false
	for lm: Dictionary in get_continent_landmarks():
		var lc: Vector2 = world_to_canvas(lm["world_pos"] as Vector2)
		var ld: float = canvas_pos.distance_to(lc)
		if ld <= best_lm_d:
			best_lm_d = ld
			best_lm = lm
			found_lm = true

	var nearest_reg_id: StringName = &""
	var nearest_reg_d: float = INF
	for k: Variant in WorldLayout.REGIONS.keys():
		var cand_id: StringName = k as StringName
		var cand_rect: Rect2i = (WorldLayout.REGIONS[cand_id] as Dictionary)["rect"] as Rect2i
		var cand_c: Vector2 = world_to_canvas(Vector2(cand_rect.position) + Vector2(cand_rect.size) * 0.5)
		var dr: float = canvas_pos.distance_to(cand_c)
		if dr < nearest_reg_d:
			nearest_reg_d = dr
			nearest_reg_id = cand_id

	# 1. Prioritaskan pin 7 armada bila kursor/tap berada pada/paling dekat ke pin armada
	if best_fid != &"":
		var npc_closer: bool = found_npc and (best_npc_d + 0.5 < best_fleet_d)
		var spec_closer: bool = found_spec and (best_spec_d + 0.5 < best_fleet_d)
		var lm_closer: bool = found_lm and (best_lm_d + 0.5 < best_fleet_d)
		var reg_pin_closer: bool = (nearest_reg_id != &"") and (nearest_reg_d <= 3.5) and (nearest_reg_d + 0.5 < best_fleet_d)
		if not npc_closer and not spec_closer and not lm_closer and not reg_pin_closer:
			selected_fleet_id = best_fid
			_selected_npc_id = &""
			_selected_landmark_id = ""
			fleet_selected.emit(best_fid)
			queue_redraw()
			return

	# 2. Hit-test ikon NPC real-time bila pin NPC aktif (tanpa menelan special marker / landmark / pusat wilayah overview yang lebih dekat)
	if found_npc:
		var spec_beats_npc: bool = found_spec and (best_spec_d + 0.5 < best_npc_d)
		var lm_beats_npc: bool = found_lm and (best_lm_d + 0.5 < best_npc_d)
		var ov_reg_beats_npc: bool = (_zoom <= ATLAS_LIMIT) and (nearest_reg_id != &"") and (nearest_reg_d <= 2.5) and (nearest_reg_d + 0.5 < best_npc_d)
		if not spec_beats_npc and not lm_beats_npc and not ov_reg_beats_npc:
			selected_fleet_id = &""
			_selected_npc_id = best_npc["id"] as StringName
			_selected_id = best_npc["region_id"] as StringName
			_selected_landmark_id = ""
			npc_selected.emit(best_npc)
			queue_redraw()
			return

	selected_fleet_id = &""
	_selected_npc_id = &""
	_selected_landmark_id = ""

	# 3. Special markers (Gua Batu & Arena Latihan Desa) dan 6 Landmark Benua (pilih yang paling dekat jika beririsan)
	if found_spec and (not found_lm or best_spec_d <= best_lm_d):
		if not (_zoom <= ATLAS_LIMIT and nearest_reg_id != &"" and nearest_reg_d <= 2.5 and nearest_reg_d + 0.5 < best_spec_d):
			_selected_id = best_spec["id"] as StringName
			region_selected.emit(_selected_id)
			queue_redraw()
			return

	if found_lm:
		if not (_zoom <= ATLAS_LIMIT and nearest_reg_id != &"" and nearest_reg_d <= 2.5 and nearest_reg_d + 0.5 < best_lm_d):
			_selected_landmark_id = str(best_lm["id"])
			landmark_selected.emit(best_lm)
			queue_redraw()
			return

	# 4. Kotak wilayah langsung (19 wilayah BenuaWorld)
	var wp: Vector2 = canvas_to_world(canvas_pos)
	var rid: StringName = WorldLayout.region_at(wp)
	if rid != &"":
		_selected_id = rid
		region_selected.emit(rid)
		queue_redraw()
		return

	# 5. Pita nama ilustrasi pada mode overview (untuk area pita di luar kotak wilayah)
	if _zoom <= ATLAS_LIMIT:
		if nearest_reg_id != &"" and nearest_reg_d <= 5.0:
			_selected_id = nearest_reg_id
			region_selected.emit(nearest_reg_id)
			queue_redraw()
			return
		for i: int in BANNER_IDS.size():
			var banner: Rect2 = _banner_rect(i)
			if banner.grow_individual(-banner.size.x * 0.12, 0.0, -banner.size.x * 0.12, 0.0).has_point(canvas_pos):
				set_selected_id(BANNER_IDS[i])
				region_selected.emit(_selected_id)
				return

	# 6. Fallback klik dekat pusat wilayah (membantu memilih desa baru & distrik saat zoom jauh)
	var near_limit: float = 10.5 if _zoom <= ATLAS_LIMIT else 7.0
	if nearest_reg_id != &"" and nearest_reg_d <= near_limit:
		_selected_id = nearest_reg_id
		region_selected.emit(nearest_reg_id)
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
	for m: Dictionary in get_all_special_markers():
		if str(m["path"]) == gs.lost_gold_map:
			return m["world_pos"] as Vector2
	return Vector2(-99999.0, -99999.0)


func _player_world_position() -> Vector2:
	if SceneService.ref != null:
		return SceneService.ref.get_player_map_position()
	return Vector2(WorldLayout.get_rect(&"village").position) + (WorldLayout.get_region(&"village")["spawn_default"] as Vector2)


func _region_texture(rid: StringName) -> ImageTexture:
	var world: BenuaWorld = SceneService.ref.get_benua_world() if SceneService.ref != null else null
	var chunk: Node = world._loaded_chunks.get(rid, null) as Node if world != null else null
	return MinimapHud.region_terrain_texture(chunk, WorldLayout.get_rect(rid), rid)


func get_active_quest_targets(gs: GameStateStore) -> Array[StringName]:
	if gs == null:
		return []
	if StoryDatabase.is_story_active(gs.story_stage):
		var s_rid: StringName = StoryDatabase.target_region_for(gs.story_stage, gs.flags)
		if s_rid != &"":
			return [WorldLayout.gateway_region(s_rid)]
		return []
	var snap: Dictionary = gs.quest_snapshot()
	var aq: Dictionary = QuestDatabase.active_quest_for(snap, gs.claimed_quests, gs.story_stage, gs.accepted_quests)
	if not aq.is_empty() and not QuestDatabase.is_completed(aq, snap):
		return QuestDatabase.target_regions_for_quest(aq["id"] as StringName, snap)
	return []


static func _points_bounds(points: PackedVector2Array) -> Rect2:
	if points.is_empty():
		return Rect2()
	var rect: Rect2 = Rect2(points[0], Vector2.ZERO)
	for pt: Vector2 in points:
		rect = rect.expand(pt)
	return rect


func _map_paths(paths: Array[Dictionary]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for path: Dictionary in paths:
		var copy: Dictionary = path.duplicate()
		var simplified: PackedVector2Array = NavigationServer2D.simplify_path(path.points, MAP_TOLERANCE)
		copy["points"] = simplified
		var pad: float = float(copy.get("width", 0.0)) * 0.5
		copy["bounds"] = _points_bounds(simplified).grow(pad)
		result.append(copy)
	return result


func _ellipse_polygon(center: Vector2, radii: Vector2, segments: int = 24) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	pts.resize(segments)
	for i: int in segments:
		var a: float = TAU * float(i) / float(segments)
		pts[i] = center + Vector2(cos(a) * radii.x, sin(a) * radii.y)
	return pts


func _prepare_geography() -> void:
	var land := NavigationServer2D.simplify_path(ContinentGeography.land_polygon(), MAP_TOLERANCE)
	if land.size() < 3:
		return
	_coast = land.duplicate()
	_coast.append(land[0])
	_lake = NavigationServer2D.simplify_path(ContinentGeography.lake_polygon(), MAP_TOLERANCE)
	_lake_bounds = _points_bounds(_lake)
	_biome_polys.clear()
	var clip_land: PackedVector2Array = NavigationServer2D.simplify_path(land, 96.0)
	for b_entry: Dictionary in ContinentGeography.biomes():
		var kind: StringName = b_entry["kind"] as StringName
		if kind == &"grassland":
			continue
		var col: Color = (ContinentGeography.biome_meta(kind)["map_color"] as Color)
		var b_op: float = float(b_entry.get("opacity", 1.0))
		var center: Vector2 = b_entry["center"] as Vector2
		var radii: Vector2 = b_entry["radii"] as Vector2
		for pass_cfg: Array in [[1.0, 0.36], [0.66, 0.56]]:
			var ring_poly: PackedVector2Array = _ellipse_polygon(center, radii * float(pass_cfg[0]), 22)
			var clipped: Array[PackedVector2Array] = Geometry2D.intersect_polygons(ring_poly, clip_land)
			var tint: Color = Color(col.r, col.g, col.b, float(pass_cfg[1]) * b_op)
			for poly: PackedVector2Array in clipped:
				if poly.size() >= 3 and not Geometry2D.is_polygon_clockwise(poly):
					_biome_polys.append({
						"points": poly,
						"color": tint,
						"bounds": _points_bounds(poly),
					})
	_relief = _map_paths(ContinentGeography.relief())
	_rivers = _map_paths(ContinentGeography.rivers())
	_roads = _map_paths(ContinentGeography.roads())
	_land_mesh = ArrayMesh.new()
	var vertices: PackedVector3Array = PackedVector3Array()
	vertices.resize(land.size())
	for i: int in land.size():
		vertices[i] = Vector3(land[i].x, land[i].y, 0)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = Geometry2D.triangulate_polygon(land)
	_land_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


func _banner_rect(index: int) -> Rect2:
	var center: Vector2 = world_to_canvas((BANNER_CENTERS[index] - ATLAS_ORIGIN) / ATLAS_SCALE)
	var ratio := _zoom / ATLAS_SCALE
	var extent := (Vector2(160, 32) * clampf(ratio, 0.6875, 1.0)).round()
	center.x += maxf(0.0, 1.0 - ratio) * (76.0 if index == 3 else -64.0)
	return Rect2((center - extent * 0.5).round(), extent)


func _draw_atlas() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), COL_ATLAS_BG)
	var tex_sz: Vector2 = ATLAS.get_size()
	var tw: float = tex_sz.x
	var th: float = tex_sz.y
	var start: Vector2 = world_to_canvas(-ATLAS_ORIGIN / ATLAS_SCALE)
	var extent: Vector2 = tex_sz * (_zoom / ATLAS_SCALE)
	var dst: Rect2 = Rect2(start, extent)
	if dst.size.x > 0.0 and dst.size.y > 0.0 and tw >= 2.0 and th >= 2.0:
		if dst.position.y > 0.0:
			var top_h: float = minf(size.y, dst.position.y + 1.0)
			draw_texture_rect_region(ATLAS, Rect2(dst.position.x, 0.0, dst.size.x, top_h), Rect2(0.0, 0.0, tw, 2.0))
		if dst.end.y < size.y:
			var bot_y: float = maxf(0.0, dst.end.y - 1.0)
			var bot_h: float = size.y - bot_y
			if bot_h > 0.0:
				draw_texture_rect_region(ATLAS, Rect2(dst.position.x, bot_y, dst.size.x, bot_h), Rect2(0.0, th - 2.0, tw, 2.0))
		if dst.position.x > 0.0:
			var left_w: float = minf(size.x, dst.position.x + 1.0)
			draw_texture_rect_region(ATLAS, Rect2(0.0, dst.position.y, left_w, dst.size.y), Rect2(0.0, 0.0, 2.0, th))
			if dst.position.y > 0.0:
				draw_texture_rect_region(ATLAS, Rect2(0.0, 0.0, left_w, minf(size.y, dst.position.y + 1.0)), Rect2(0.0, 0.0, 2.0, 2.0))
			if dst.end.y < size.y:
				var cl_bot_y: float = maxf(0.0, dst.end.y - 1.0)
				if size.y > cl_bot_y:
					draw_texture_rect_region(ATLAS, Rect2(0.0, cl_bot_y, left_w, size.y - cl_bot_y), Rect2(0.0, th - 2.0, 2.0, 2.0))
		if dst.end.x < size.x:
			var right_x: float = maxf(0.0, dst.end.x - 1.0)
			var right_w: float = size.x - right_x
			if right_w > 0.0:
				draw_texture_rect_region(ATLAS, Rect2(right_x, dst.position.y, right_w, dst.size.y), Rect2(tw - 2.0, 0.0, 2.0, th))
				if dst.position.y > 0.0:
					draw_texture_rect_region(ATLAS, Rect2(right_x, 0.0, right_w, minf(size.y, dst.position.y + 1.0)), Rect2(tw - 2.0, 0.0, 2.0, 2.0))
				if dst.end.y < size.y:
					var cr_bot_y: float = maxf(0.0, dst.end.y - 1.0)
					if size.y > cr_bot_y:
						draw_texture_rect_region(ATLAS, Rect2(right_x, cr_bot_y, right_w, size.y - cr_bot_y), Rect2(tw - 2.0, th - 2.0, 2.0, 2.0))
	draw_texture_rect(ATLAS, dst, false)
	var need_top_shade: bool = dst.position.y > ATLAS_TOOLBAR_EDGE_Y
	var footer_top_y: float = size.y - ATLAS_FOOTER_HEIGHT
	var need_bot_shade: bool = dst.end.y < footer_top_y and footer_top_y > ATLAS_TOOLBAR_EDGE_Y
	if need_top_shade or need_bot_shade:
		for band_i: int in ATLAS_EDGE_SHADE_BANDS:
			var falloff: float = 1.0 - float(band_i) / float(ATLAS_EDGE_SHADE_BANDS)
			var shade_col: Color = Color(COL_ATLAS_EDGE_SHADE.r, COL_ATLAS_EDGE_SHADE.g, COL_ATLAS_EDGE_SHADE.b, 0.16 * falloff * falloff)
			if need_top_shade:
				draw_rect(Rect2(0.0, ATLAS_TOOLBAR_EDGE_Y + float(band_i) * ATLAS_EDGE_SHADE_STEP_PX, size.x, ATLAS_EDGE_SHADE_STEP_PX), shade_col)
			if need_bot_shade:
				draw_rect(Rect2(0.0, footer_top_y - float(band_i + 1) * ATLAS_EDGE_SHADE_STEP_PX, size.x, ATLAS_EDGE_SHADE_STEP_PX), shade_col)
	for i: int in BANNER_IDS.size():
		draw_texture_rect_region(BANNERS, _banner_rect(i), Rect2(i * 160, 0, 160, 32))


func _draw_continent_geography() -> void:
	if _land_mesh == null:
		_prepare_geography()
	if _land_mesh == null:
		return
	var view_tl: Vector2 = canvas_to_world(Vector2.ZERO)
	var view_br: Vector2 = canvas_to_world(size)
	var view_pad: float = maxf(4.0 / _zoom, 16.0)
	var view_rect: Rect2 = Rect2(view_tl, view_br - view_tl).abs().grow(view_pad)
	var transform: Transform2D = Transform2D(Vector2(_zoom, 0), Vector2(0, _zoom), world_to_canvas(Vector2.ZERO))
	draw_mesh(_land_mesh, null, transform, Color("#9db86e"))
	draw_set_transform_matrix(transform)
	for b_poly: Dictionary in _biome_polys:
		if not view_rect.intersects(b_poly["bounds"] as Rect2, true):
			continue
		draw_colored_polygon(b_poly["points"] as PackedVector2Array, b_poly["color"] as Color)
	for ridge: Dictionary in _relief:
		if not view_rect.intersects(ridge["bounds"] as Rect2, true):
			continue
		var tint: Color = Color(str(ridge.color))
		tint.a = float(ridge.opacity)
		draw_colored_polygon(ridge.points, tint)
	draw_polyline(_coast, Color("#d8cc98"), 2.0 / _zoom)
	if _lake.size() >= 3 and view_rect.intersects(_lake_bounds, true):
		draw_colored_polygon(_lake, Color("#41888b"))
	for river: Dictionary in _rivers:
		if not view_rect.intersects(river["bounds"] as Rect2, true):
			continue
		draw_polyline(river.points, Color("#4e949a"), maxf(1.0 / _zoom, float(river.width)))
	for road: Dictionary in _roads:
		if not view_rect.intersects(road["bounds"] as Rect2, true):
			continue
		draw_polyline(road.points, Color("#c8b486"), maxf(1.0 / _zoom, float(road.width)))
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_detail_background() -> void:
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

	_draw_continent_geography()


func _draw() -> void:
	var overview: bool = _zoom <= ATLAS_LIMIT
	if overview:
		_draw_atlas()
	else:
		_draw_detail_background()
	var gs: GameStateStore = GameStateStore.ref
	var cur_path: String = gs.current_map if gs != null else ""
	var quest_targets: Array[StringName] = get_active_quest_targets(gs)
	var pulse_alpha: float = 0.55 + 0.38 * (0.5 + 0.5 * sin(_pulse_time * 4.2))
	var bounds: Rect2 = Rect2(Vector2.ZERO, size).grow(1.0)
	var view_tl_w: Vector2 = canvas_to_world(Vector2.ZERO)
	var view_br_w: Vector2 = canvas_to_world(size)
	var view_pad_w: float = maxf(240.0, 12.0 / maxf(_zoom, 0.0005))
	var view_world_rect: Rect2 = Rect2(view_tl_w, view_br_w - view_tl_w).abs().grow(view_pad_w)

	# Pass 1 (mode detail): gambar tekstur tanah wilayah di bawah jalur koridor niaga.
	if not overview:
		for k_bg: Variant in WorldLayout.REGIONS.keys():
			var rid_bg: StringName = k_bg as StringName
			var reg_bg: Dictionary = WorldLayout.REGIONS[rid_bg] as Dictionary
			var r_bg: Rect2i = reg_bg["rect"] as Rect2i
			var tl_bg: Vector2 = world_to_canvas(Vector2(r_bg.position))
			var sz_bg: Vector2 = Vector2(r_bg.size) * _zoom
			var draw_r_bg: Rect2 = Rect2(tl_bg, sz_bg)
			if draw_r_bg.end.x < -8.0 or draw_r_bg.position.x > size.x + 8.0 or draw_r_bg.end.y < -8.0 or draw_r_bg.position.y > size.y + 8.0:
				continue
			var map_path_bg: String = str(reg_bg["path"])
			var is_vis_bg: bool = gs != null and gs.visited_maps.has(map_path_bg)
			var tex: Texture2D = _region_texture(rid_bg)
			if tex != null:
				var tint: Color = Color.WHITE if is_vis_bg else Color(0.54, 0.58, 0.66, 0.94)
				if rid_bg == &"deepwood" and is_vis_bg:
					tint = Color(0.76, 0.86, 0.78, 1.0)
				draw_texture_rect(tex, draw_r_bg, false, tint)
			else:
				var col: Color = reg_bg.get("color", Color("#4e7844")) as Color
				draw_rect(draw_r_bg, col if is_vis_bg else col.darkened(0.55))

	# Pass 2: gambar 7 koridor polilin niaga (di bawah pin wilayah & pin armada, zero per-frame heap alloc).
	var tsim: Object = gs.get(&"transport_sim") as Object if gs != null else null
	var fleet_states: Array = []
	var has_tsim_fleets: bool = tsim != null and tsim.has_method(&"get_all_fleet_states")
	if has_tsim_fleets:
		var raw_fleets_v: Variant = tsim.call(&"get_all_fleet_states")
		if raw_fleets_v is Array:
			fleet_states = raw_fleets_v as Array
		ensure_fleet_route_cache(tsim)
		_draw_fleet_corridors(fleet_states, view_world_rect, bounds)
	else:
		var next_dot: float = 0.0
		for ci: int in range(_caravan_path.size() - 1):
			var a_c: Vector2 = world_to_canvas(_caravan_path[ci])
			var b_c: Vector2 = world_to_canvas(_caravan_path[ci + 1])
			var seg_d: float = a_c.distance_to(b_c)
			while next_dot < seg_d:
				var dp: Vector2 = a_c.lerp(b_c, next_dot / seg_d)
				if bounds.has_point(dp):
					draw_circle(dp, 0.9, Color(0.96, 0.84, 0.52, 0.45))
				next_dot += 6.0
			next_dot -= seg_d

	# Pass 3: gambar pin wilayah, border seleksi, & kumpulkan label wilayah.
	var font: Font = ThemeDB.fallback_font
	var region_labels: Array[Dictionary] = []
	for k: Variant in WorldLayout.REGIONS.keys():
		var rid: StringName = k as StringName
		var reg: Dictionary = WorldLayout.REGIONS[rid] as Dictionary
		var r: Rect2i = reg["rect"] as Rect2i
		var tl: Vector2 = world_to_canvas(Vector2(r.position))
		var sz: Vector2 = Vector2(r.size) * _zoom
		var draw_r: Rect2 = Rect2(tl, sz)
		if draw_r.end.x < -8.0 or draw_r.position.x > size.x + 8.0 or draw_r.end.y < -8.0 or draw_r.position.y > size.y + 8.0:
			continue

		var map_path: String = str(reg["path"])
		var is_vis: bool = gs != null and gs.visited_maps.has(map_path)
		var is_cur: bool = cur_path == map_path
		var is_sel: bool = selected_fleet_id == &"" and _selected_landmark_id.is_empty() and _selected_id == rid
		var is_q_target: bool = quest_targets.has(rid)
		var canon_name: String = canonical_region_name(rid, str(reg.get("name", String(rid))))

		if overview:
			var ov_center: Vector2 = draw_r.get_center()
			if rid in NEW_SETTLEMENT_IDS:
				var pin_r: float = 3.4 if rid == &"ibu_kota" else 2.6
				draw_circle(ov_center, pin_r + 1.0, Color("#2c1e14"))
				draw_circle(ov_center, pin_r, Color("#f7e3a1") if is_vis else Color("#d2d9be"))
				var ov_lbl: String = str(SHORT_LABELS.get(rid, canon_name))
				var ov_tpos: Vector2 = ov_center + Vector2(-24.0, pin_r + 6.5)
				draw_string_outline(font, ov_tpos, ov_lbl, HORIZONTAL_ALIGNMENT_CENTER, 48, 5, 2, Color(0.08, 0.06, 0.05, 0.94))
				draw_string(font, ov_tpos, ov_lbl, HORIZONTAL_ALIGNMENT_CENTER, 48, 5, Color(1.0, 0.96, 0.84, 0.98) if is_vis else Color(0.88, 0.90, 0.84, 0.92))
			elif not (rid in BANNER_IDS):
				draw_circle(ov_center, 2.2, Color(0.18, 0.13, 0.09, 0.85))
				draw_circle(ov_center, 1.4, Color("#f0dca0") if is_vis else Color("#b8c2a8"))
			if is_sel or is_cur:
				draw_arc(ov_center, 6.0, 0.0, TAU, 20, Color("#703e25"), 2.0)
				draw_arc(ov_center, 6.0, 0.0, TAU, 20, Color("#ffdf85"), 1.0)
			if is_q_target:
				_draw_quest_diamond(ov_center - Vector2(0.0, 6.0), pulse_alpha)
			continue

		if is_q_target:
			draw_rect(draw_r.grow(-1.0), Color(1.0, 0.82, 0.20, pulse_alpha), false, 1.8)
		if is_sel or is_cur:
			var border_col: Color = Color(0.98, 0.86, 0.36, 0.95) if is_sel else Color(0.42, 0.96, 0.84, 0.85)
			draw_rect(draw_r, border_col, false, 1.6 if is_sel else 1.1)
		if draw_r.size.x < 18.0 or draw_r.size.y < 12.0:
			var center: Vector2 = draw_r.get_center()
			draw_circle(center, 3.0, Color("#f5e6b7") if is_vis else Color("#aab59b"))
			draw_circle(center, 3.0, Color("#465646"), false, 1.0)
			region_labels.append({"rid": rid, "name": canon_name, "rect": Rect2(center - Vector2(24.0, 7.0), Vector2(48.0, 14.0)), "visited": is_vis, "selected": is_sel, "current": is_cur})

		if draw_r.size.x >= 18.0 and draw_r.size.y >= 12.0:
			region_labels.append({
				"rid": rid,
				"name": canon_name,
				"rect": draw_r,
				"visited": is_vis,
			})

		if is_q_target:
			var qpos: Vector2 = Vector2(draw_r.get_center().x, draw_r.position.y + minf(6.5, draw_r.size.y * 0.28))
			_draw_quest_diamond(qpos, pulse_alpha)

	# Penanda khusus (Gua Batu & Arena Latihan Desa)
	for m: Dictionary in get_all_special_markers():
		var mid: StringName = m["id"] as StringName
		var mpath: String = str(m["path"])
		var mpos: Vector2 = world_to_canvas(m["world_pos"] as Vector2)
		var is_sel_m: bool = selected_fleet_id == &"" and _selected_landmark_id.is_empty() and _selected_id == mid
		var is_vis_m: bool = gs != null and gs.visited_maps.has(mpath)
		var is_qm: bool = quest_targets.has(mid)
		if is_qm:
			draw_arc(mpos, 7.2 + sin(_pulse_time * 4.2) * 1.2, 0.0, TAU, 20, Color(1.0, 0.84, 0.20, pulse_alpha), 1.4)
		var mc: Color = m["color"] if is_vis_m else (m["color"] as Color).darkened(0.45)
		var mr: float = 5.5 if is_sel_m else (3.8 if overview else 4.5)
		var poly: PackedVector2Array = PackedVector2Array([
			mpos + Vector2(0.0, -mr), mpos + Vector2(mr, 0.0),
			mpos + Vector2(0.0, mr), mpos + Vector2(-mr, 0.0),
		])
		draw_colored_polygon(poly, mc)
		var m_rim: Color = Color(0.98, 0.84, 0.34) if (is_sel_m or is_qm) else Color(0.90, 0.88, 0.80)
		draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[0]]), m_rim, 1.2)
		if overview:
			if is_sel_m:
				var ov_m_lbl: String = str(SHORT_LABELS.get(mid, str(m["name"])))
				var ov_m_pos: Vector2 = mpos + Vector2(-24.0, mr + 6.5)
				draw_string_outline(font, ov_m_pos, ov_m_lbl, HORIZONTAL_ALIGNMENT_CENTER, 48, 5, 2, Color(0.05, 0.07, 0.10, 0.92))
				draw_string(font, ov_m_pos, ov_m_lbl, HORIZONTAL_ALIGNMENT_CENTER, 48, 5, Color(0.96, 0.94, 0.84))
			continue
		var m_lbl: String = str(m["name"])
		if _zoom < 0.045:
			m_lbl = str(SHORT_LABELS.get(mid, m_lbl))
		var m_tpos: Vector2 = mpos + (Vector2(-32.0, 9.5) if mid == &"training_glade" else Vector2(-26.0, 10.5))
		draw_string_outline(font, m_tpos, m_lbl, HORIZONTAL_ALIGNMENT_CENTER, 52, 5, 2, Color(0.05, 0.07, 0.10, 0.92))
		draw_string(font, m_tpos, m_lbl, HORIZONTAL_ALIGNMENT_CENTER, 52, 5, Color(0.94, 0.9, 0.78))

	# 6 Landmark Benua & Lensa POI Eksplorasi
	_draw_landmarks(font, overview)
	_draw_poi_markers()

	# Pass 4: Pin live 7 armada + Tether & Penanda Suar Pantai BoatRescueBeacon
	if has_tsim_fleets:
		_draw_transport_fleets(fleet_states, bounds, pulse_alpha)
	elif SceneService.ref != null:
		var bw: BenuaWorld = SceneService.ref.get_benua_world()
		if bw != null:
			var cpos: Vector2 = world_to_canvas(bw.get_caravan_position())
			_draw_map_icon(MAP_IC_CART, cpos)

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
		draw_texture(MAP_IC_PIN, (pin_c - Vector2(3.0, 10.0)).round(), Color.WHITE)

	# Penanda Jejak Cahaya (emas gugur yang belum diambil)
	if gs != null and gs.lost_gold_amount > 0:
		var tr_w: Vector2 = _lost_gold_world_position(gs)
		if tr_w.x > -90000.0:
			var tr_c: Vector2 = world_to_canvas(tr_w)
			var tr_pulse: float = 6.5 + sin(_pulse_time * 5.8) * 1.6
			draw_arc(tr_c, tr_pulse, 0.0, TAU, 18, Color(1.0, 0.88, 0.30, 0.88), 1.2)
			_draw_map_icon(MAP_IC_LOST_GOLD, tr_c)

	# Pin Posisi NPC Real-Time (R-05) — lencana potret adaptif zoom agar tidak menumpuk label wilayah
	_draw_npc_pins(font)

	# Lapisan teks nama wilayah digambar setelah potret NPC agar tetap tajam & mudah dibaca
	_draw_region_labels(font, region_labels)

	var pulse_r: float = 4.5 + sin(_pulse_time * 5.0) * 1.8
	draw_circle(ppos, pulse_r, Color(0.32, 0.94, 1.0, 0.32))
	draw_circle(ppos, 2.8, Color(0.25, 0.95, 1.0, 1.0))
	draw_arc(ppos, 3.0, 0.0, TAU, 16, Color(1.0, 1.0, 1.0, 0.95), 1.0)


func _draw_map_icon(tex: Texture2D, center: Vector2, tint: Color = Color.WHITE) -> void:
	if tex == null:
		return
	var sz: Vector2 = tex.get_size()
	draw_texture(tex, (center - sz * 0.5).round(), tint)


func _draw_landmarks(font: Font, overview: bool) -> void:
	for lm: Dictionary in get_continent_landmarks():
		var lid: String = str(lm["id"])
		var lp: Vector2 = world_to_canvas(lm["world_pos"] as Vector2).round()
		if lp.x < -12.0 or lp.x > size.x + 12.0 or lp.y < -12.0 or lp.y > size.y + 12.0:
			continue
		var is_sel_lm: bool = _selected_landmark_id == lid
		if is_sel_lm:
			draw_arc(lp, 7.0, 0.0, TAU, 18, Color(0.16, 0.10, 0.05, 0.86), 2.0)
			draw_arc(lp, 7.0, 0.0, TAU, 18, Color("#ffdf85"), 1.2)
		_draw_map_icon(MAP_IC_LANDMARK, lp, Color(1.06, 1.02, 0.90, 1.0) if is_sel_lm else Color.WHITE)
		if (not overview) or is_sel_lm:
			var lm_name: String = str(lm["name"])
			var tx: float = clampf(lp.x + 7.0, 4.0, maxf(4.0, size.x - 108.0))
			var ty: float = lp.y - 3.0
			draw_string_outline(font, Vector2(tx, ty), lm_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 5, 2, Color(0.06, 0.05, 0.04, 0.94))
			draw_string(font, Vector2(tx, ty), lm_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 5, Color("#fff2b2") if is_sel_lm else Color("#f1e4be"))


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
	_draw_map_icon(MAP_IC_QUEST, pos, Color(1.0, 1.0, 1.0, clampf(alpha + 0.18, 0.0, 1.0)))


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
				_draw_map_icon(MAP_IC_SHRINE, pc)
			"camp":
				_draw_map_icon(MAP_IC_CAMP, pc)
			"runestone":
				var is_read: bool = bool(poi.get("read", false))
				_draw_map_icon(MAP_IC_RUNESTONE_READ if is_read else MAP_IC_RUNESTONE, pc)
			"ritual":
				var is_act: bool = bool(poi.get("active", false))
				_draw_map_icon(MAP_IC_RITUAL if is_act else MAP_IC_RITUAL_IDLE, pc)


## Menggambar 7 koridor polilin armada niaga memakai buffer PackedVector2Array ter-cache (0 heap alloc per frame).
func _draw_fleet_corridors(fleets: Array, view_world_rect: Rect2, bounds: Rect2) -> void:
	if _cached_fleet_routes.is_empty():
		return
	var clip_bounds: Rect2 = bounds.grow(10.0)
	# 3-pass ringan (normal -> disrupted -> dipilih/hover) agar koridor yang disorot selalu di atas jalur bersama.
	for pass_idx: int in range(3):
		for entry_v: Variant in fleets:
			if not (entry_v is Dictionary):
				continue
			var st: Dictionary = entry_v as Dictionary
			var fid: StringName = st.get("id", &"") as StringName
			if not _cached_fleet_routes.has(fid):
				continue
			var status: StringName = st.get("status", &"en_route") as StringName
			var is_disrupted: bool = status == &"disrupted"
			var is_active: bool = (fid == selected_fleet_id) or (fid == _hovered_fleet_id)
			var target_pass: int = 2 if is_active else (1 if is_disrupted else 0)
			if target_pass != pass_idx:
				continue
			var route_bounds: Rect2 = _cached_fleet_route_bounds.get(fid, Rect2()) as Rect2
			if not view_world_rect.intersects(route_bounds, true):
				continue
			var world_pts: PackedVector2Array = _cached_fleet_routes[fid] as PackedVector2Array
			var screen_buf: PackedVector2Array = _cached_fleet_screen_bufs[fid] as PackedVector2Array
			var pt_count: int = world_pts.size()
			if pt_count < 2 or screen_buf.size() != pt_count:
				continue
			for pi: int in range(pt_count):
				screen_buf[pi] = world_to_canvas(world_pts[pi])

			var mode: StringName = st.get("mode", &"cart") as StringName
			var is_boat: bool = mode == &"boat"
			var line_col: Color = COL_SEA_ROUTE_NORMAL if is_boat else COL_LAND_ROUTE_NORMAL
			var line_w: float = 1.15
			var dash_len: float = 4.5 if is_boat else 3.5
			var gap_len: float = 3.2 if is_boat else 2.8
			if is_disrupted:
				line_col = COL_ROUTE_DISRUPTED_ACTIVE if is_active else COL_ROUTE_DISRUPTED
				line_w = 1.9 if is_active else 1.5
				dash_len = 5.0
				gap_len = 2.6
			elif is_active:
				line_col = COL_SEA_ROUTE_ACTIVE if is_boat else COL_LAND_ROUTE_ACTIVE
				line_w = 1.8
				dash_len = 5.2 if is_boat else 4.4
				gap_len = 2.5

			_draw_dashed_screen_polyline(screen_buf, clip_bounds, line_col, line_w, dash_len, gap_len)


func _draw_dashed_screen_polyline(
	screen_buf: PackedVector2Array,
	clip_bounds: Rect2,
	col: Color,
	width: float,
	dash_len: float,
	gap_len: float
) -> void:
	var period: float = maxf(1.0, dash_len + gap_len)
	var cycle_pos: float = 0.0
	var n: int = screen_buf.size()
	for i: int in range(n - 1):
		var a: Vector2 = screen_buf[i]
		var b: Vector2 = screen_buf[i + 1]
		var seg_len: float = a.distance_to(b)
		if seg_len < 0.05:
			continue
		var min_x: float = minf(a.x, b.x)
		var max_x: float = maxf(a.x, b.x)
		var min_y: float = minf(a.y, b.y)
		var max_y: float = maxf(a.y, b.y)
		var seg_visible: bool = not (
			max_x < clip_bounds.position.x
			or min_x > clip_bounds.end.x
			or max_y < clip_bounds.position.y
			or min_y > clip_bounds.end.y
		)
		if not seg_visible:
			cycle_pos = fmod(cycle_pos + seg_len, period)
			continue
		var traveled: float = 0.0
		while traveled + 0.01 < seg_len:
			var phase: float = fmod(cycle_pos, period)
			if phase < dash_len:
				var step_on: float = maxf(0.01, minf(dash_len - phase, seg_len - traveled))
				if step_on > 0.04:
					var p0: Vector2 = a.lerp(b, traveled / seg_len)
					var p1: Vector2 = a.lerp(b, minf(1.0, (traveled + step_on) / seg_len))
					draw_line(p0, p1, col, width)
				traveled += step_on
				cycle_pos = fmod(cycle_pos + step_on, period)
			else:
				var step_off: float = maxf(0.01, minf(period - phase, seg_len - traveled))
				traveled += step_off
				cycle_pos = fmod(cycle_pos + step_off, period)


func _draw_boat_rescue_beacon_tether(boat_cpos: Vector2, shore_cpos: Vector2, pulse_alpha: float) -> void:
	var dist: float = boat_cpos.distance_to(shore_cpos)
	if dist >= 2.5:
		var dash_step: float = 3.2
		var gap_step: float = 2.2
		var period: float = dash_step + gap_step
		var cur: float = 0.0
		while cur < dist:
			var end_d: float = minf(cur + dash_step, dist)
			var p0: Vector2 = boat_cpos.lerp(shore_cpos, cur / dist)
			var p1: Vector2 = boat_cpos.lerp(shore_cpos, end_d / dist)
			draw_line(p0, p1, Color(0.14, 0.07, 0.04, 0.78), 2.1)
			draw_line(p0, p1, Color(1.0, 0.76, 0.24, 0.94), 1.2)
			cur += period
	else:
		draw_line(boat_cpos, shore_cpos, Color(1.0, 0.76, 0.24, 0.92), 1.2)

	var pulse_r: float = 6.2 + sin(_pulse_time * 5.4) * 1.2
	draw_arc(shore_cpos, pulse_r, 0.0, TAU, 16, Color(1.0, 0.56, 0.18, pulse_alpha * 0.90), 1.1)
	_draw_map_icon(MAP_IC_BEACON, shore_cpos)


## Menggambar seluruh armada dagang aktif (gerobak & perahu) dari WorldTransportSim secara real-time.
func _draw_transport_fleets(fleets: Array, bounds: Rect2, pulse_alpha: float) -> void:
	var clip_bounds: Rect2 = bounds.grow(16.0)
	for entry_v: Variant in fleets:
		if not (entry_v is Dictionary):
			continue
		var fleet: Dictionary = entry_v as Dictionary
		var fid: StringName = fleet.get("id", &"") as StringName
		var wpos: Vector2 = fleet.get("pos", Vector2.ZERO) as Vector2
		var fpos: Vector2 = world_to_canvas(wpos)
		var mode: StringName = fleet.get("mode", &"cart") as StringName
		var status: StringName = fleet.get("status", &"normal") as StringName
		var is_disrupted: bool = status == &"disrupted"
		var is_sel_fleet: bool = (fid != &"") and (fid == selected_fleet_id)
		var is_hov_fleet: bool = (fid != &"") and (fid == _hovered_fleet_id)

		# Penanda Suar Pantai BoatRescueBeacon & garis tether darurat untuk perahu yang dicegat.
		if mode == &"boat" and is_disrupted and (_zoom >= BOAT_BEACON_MIN_ZOOM or is_sel_fleet or is_hov_fleet):
			var shore_wpos: Vector2 = BenuaTrafficController.CURATED_BOAT_SHORE_SPOTS.get(fid, Vector2.ZERO) as Vector2
			if shore_wpos != Vector2.ZERO:
				var spos: Vector2 = world_to_canvas(shore_wpos)
				if clip_bounds.has_point(fpos) or clip_bounds.has_point(spos):
					_draw_boat_rescue_beacon_tether(fpos, spos, pulse_alpha)

		if not clip_bounds.has_point(fpos):
			continue

		var fdir: Vector2 = fleet.get("dir", Vector2.RIGHT) as Vector2
		if fdir.length_squared() < 0.0001:
			fdir = Vector2.RIGHT
		else:
			fdir = fdir.normalized()

		var is_rain: bool = status == &"delayed_rain"
		var fleet_tint: Color = Color.WHITE
		if is_disrupted:
			fleet_tint = Color(1.0, 0.68, 0.62, 1.0)
		elif is_sel_fleet:
			fleet_tint = Color(1.06, 1.02, 0.88, 1.0)
		elif is_rain:
			fleet_tint = Color(0.78, 0.90, 1.0, 1.0)
		if mode == &"boat":
			var perp: Vector2 = Vector2(-fdir.y, fdir.x)
			var wake_base: Vector2 = fpos - fdir * 5.2
			var wake_col: Color = Color(0.92, 0.98, 1.0, 0.72)
			draw_line(wake_base, wake_base - fdir * 2.2 + perp * 1.8, wake_col, 1.0)
			draw_line(wake_base, wake_base - fdir * 2.2 - perp * 1.8, wake_col, 1.0)
			_draw_map_icon(MAP_IC_BOAT, fpos, fleet_tint)
		else:
			_draw_map_icon(MAP_IC_CART, fpos, fleet_tint)
		if is_disrupted:
			draw_arc(fpos, 6.4 + sin(_pulse_time * 4.8) * 0.9, 0.0, TAU, 16, Color(0.96, 0.34, 0.24, pulse_alpha * 0.88), 1.1)
			draw_circle(fpos + Vector2(4.0, -4.0), 1.6 + sin(_pulse_time * 5.2) * 0.35, Color(0.96, 0.34, 0.24, pulse_alpha))

		# Cincin sorot emas/putih halus di sekeliling pin armada terpilih / di-hover.
		if is_sel_fleet:
			var sel_r: float = 7.2 + sin(_pulse_time * 4.6) * 0.75
			draw_arc(fpos, sel_r + 0.8, 0.0, TAU, 20, Color(0.16, 0.10, 0.05, 0.88), 2.2)
			draw_arc(fpos, sel_r, 0.0, TAU, 20, Color(1.0, 0.88, 0.42, 0.96), 1.35)
			draw_arc(fpos, sel_r - 1.2, 0.0, TAU, 18, Color(1.0, 0.98, 0.92, 0.82), 0.85)
		elif is_hov_fleet:
			draw_arc(fpos, 6.4, 0.0, TAU, 18, Color(1.0, 0.94, 0.72, 0.68), 1.0)

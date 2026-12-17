class_name BenuaTrafficController
extends Node2D
## Kontroler Tier 2 on-screen untuk BenuaWorld: memunculkan & memperbarui aktor fisik
## gerobak kafilah (`HorseCart`), perahu niaga (`BoatActor`), penyergapan bandit fisik
## pada kafilah `disrupted`, serta musafir pedagang keliling (`Musafir Kelana`) dalam
## radius pemain berdasarkan simulasi data Tier 1 (`GameStateStore.transport_sim`).

const BoatActorScript: GDScript = preload("res://systems/world/boat_actor.gd")
const ENEMY_SCENE: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
const BANDIT_RAIDER_DATA: EnemyData = preload("res://data/enemies/slaver.tres")
const BANDIT_ARCHER_DATA: EnemyData = preload("res://data/enemies/bandit_archer.tres")
const NPC_SCENE: PackedScene = preload("res://systems/npc/npc.tscn")
const BEACON_POST_TEX: Texture2D = preload("res://assets/art/props/prop_signpost.png")
const BEACON_CRATE_TEX: Texture2D = preload("res://assets/art/props/prop_crate_small.png")

const PROXIMITY_CHECK_INTERVAL: float = 0.40
const FLEET_STATE_POLL_INTERVAL: float = 0.125
const SPAWN_RADIUS: float = 640.0
const DESPAWN_RADIUS: float = 820.0
const MAX_ACTIVE_CARTS: int = 2
const MAX_ACTIVE_BOATS: int = 2
const MAX_ACTIVE_CARTS_LOW: int = 1
const MAX_ACTIVE_BOATS_LOW: int = 1
const POS_LERP_SPEED: float = 8.0
const RAIN_LERP_MULTIPLIER: float = 0.72
const SNAP_DIST_SQ: float = 240.0 * 240.0
const DIR_UPDATE_THRESHOLD: float = 0.12
const CART_YIELD_RADIUS: float = 48.0
const CART_YIELD_FRONT_DOT: float = 0.15
const CART_INTERACT_RADIUS: float = 42.0
const AMBUSH_DIST_MIN: float = 42.0
const AMBUSH_DIST_MAX: float = 58.0
const AMBUSH_DIST_DEFAULT: float = 49.0
const CART_AMBUSH_RADII: Array[float] = [49.0, 44.0, 54.0, 57.0]
const SHORE_AMBUSH_RADII: Array[float] = [38.0, 46.0, 30.0, 52.0, 24.0]
const AMBUSH_MAX_GUARDS: int = 2
const AMBUSH_MAX_GUARDS_LOW: int = 1
const BOAT_BEACON_INTERACT_RADIUS: float = 38.0
const CURATED_BOAT_SHORE_SPOTS: Dictionary = {
	&"tongkang_sungai_senja": Vector2(30240.0, 28760.0),
	&"perahu_teluk_pesisir": Vector2(35708.0, 36128.0),
}
const PEDDLER_NIGHT_START: float = 22.0
const PEDDLER_NIGHT_END: float = 5.5
const PEDDLER_REGION_MARGIN: float = 96.0
const PEDDLER_WATER_CLEARANCE: float = 22.0
const MACRO_BRIDGE_CENTERS: Array[Vector2] = [
	Vector2(15392.0, 26808.8), # bridge-2 (outlet Sungai Senja)
	Vector2(36564.8, 27468.8), # bridge-4 (estuari timur)
]
const BRIDGE_UNDERPASS_INNER_RADIUS: float = 38.0
const BRIDGE_UNDERPASS_OUTER_RADIUS: float = 84.0
const BRIDGE_UNDERPASS_MIN_ALPHA: float = 0.08
const BRIDGE_ALPHA_LERP_RATE: float = 14.0
const TRAFFIC_RUSTLE_INTERVAL: float = 0.09
const TRAFFIC_RUSTLE_RADIUS_SQ: float = 260.0 * 260.0
const TRAFFIC_RUSTLE_SFX_RADIUS_SQ: float = 110.0 * 110.0

static var active_instance: BenuaTrafficController = null

var skip_fleet_ids: Array[StringName] = [&"kafilah_poros_barat"]

var _ysort_parent: Node2D = null
var _proximity_timer: float = 0.0
var _state_poll_timer: float = 0.0
var _cached_all_states: Array[Dictionary] = []
var _cached_states_by_id: Dictionary = {}
var _active_carts: Dictionary = {}
var _active_boats: Dictionary = {}
var _rig_skin_exists_cache: Dictionary = {}
var _ambush_guards: Dictionary = {}
var _resolved_ambush_day: Dictionary = {}
var _boat_shore_beacons: Dictionary = {}
var _beacon_pulse_t: float = 0.0
var _last_gs: GameStateStore = null
var _roving_peddler: Node2D = null
var _roving_peddler_slot: int = -1
var _roving_peddler_day: int = -1
var _peddler_crossroads: Array[Vector2] = []
var _peddler_crossroads_ready: bool = false
var _rustle_poll_acc: float = 0.0
var _peddler_last_pos: Vector2 = Vector2.INF


func setup(ysort_parent: Node2D, skip_ids: Array[StringName] = [&"kafilah_poros_barat"]) -> void:
	if _ysort_parent != ysort_parent:
		clear_all()
	_ysort_parent = ysort_parent
	active_instance = self
	skip_fleet_ids = skip_ids.duplicate()
	_proximity_timer = 0.0
	_state_poll_timer = 0.0
	_beacon_pulse_t = 0.0
	_rustle_poll_acc = 0.0
	_peddler_last_pos = Vector2.INF


func tick(delta: float, player_pos: Vector2, gs: GameStateStore, is_raining: bool = false) -> void:
	if gs == null or _ysort_parent == null or not is_instance_valid(_ysort_parent):
		return
	active_instance = self
	_last_gs = gs
	var transport_sim: Object = gs.get(&"transport_sim") as Object
	var economy_sim: Object = gs.get(&"economy_sim") as Object
	if transport_sim == null:
		return

	_prune_invalid_actors()
	if not _ambush_guards.is_empty():
		var prev_ambush_count: int = _ambush_guards.size()
		_check_ambush_resolutions(gs)
		if _ambush_guards.size() != prev_ambush_count:
			_state_poll_timer = 0.0

	var dt_tick: float = delta if (is_finite(delta) and delta >= 0.0) else 0.0
	_proximity_timer -= dt_tick
	_state_poll_timer -= dt_tick
	if dt_tick > 0.0:
		_beacon_pulse_t = fmod(_beacon_pulse_t + dt_tick, 3600.0)
	var run_proximity_scan: bool = _proximity_timer <= 0.0
	var has_active: bool = (
		(not _active_carts.is_empty())
		or (not _active_boats.is_empty())
		or (not _ambush_guards.is_empty())
		or (not _boat_shore_beacons.is_empty())
		or (_roving_peddler != null and is_instance_valid(_roving_peddler))
	)
	var run_state_poll: bool = run_proximity_scan or (_state_poll_timer <= 0.0 and has_active)

	if run_state_poll:
		_state_poll_timer = FLEET_STATE_POLL_INTERVAL
		_check_ambush_resolutions(gs)
		_refresh_cached_fleet_states(transport_sim)

	if run_proximity_scan:
		_proximity_timer = PROXIMITY_CHECK_INTERVAL
		_run_proximity_pass(player_pos, _cached_all_states, _cached_states_by_id, economy_sim, gs)
		_update_roving_peddler(player_pos, gs)

	if run_state_poll and not _boat_shore_beacons.is_empty():
		_update_boat_shore_beacon_halos(gs)

	_update_active_actors(delta, player_pos, _cached_states_by_id, economy_sim, is_raining)


func get_active_counts() -> Dictionary:
	_prune_invalid_actors()
	var cart_count: int = _active_carts.size()
	var boat_count: int = _active_boats.size()
	var peddler_count: int = 1 if (_roving_peddler != null and is_instance_valid(_roving_peddler)) else 0
	return {
		"carts": cart_count,
		"boats": boat_count,
		"total": cart_count + boat_count,
		"ambush_fleets": _ambush_guards.size(),
		"peddler": peddler_count,
	}


func get_live_fleet_world_pos(fid: StringName, fallback_pos: Vector2) -> Vector2:
	if _active_carts.has(fid):
		var rec_c: Dictionary = _active_carts[fid] as Dictionary
		var actor_c: Node2D = rec_c.get("actor", null) as Node2D
		if actor_c != null and is_instance_valid(actor_c) and not actor_c.is_queued_for_deletion():
			return actor_c.global_position if actor_c.is_inside_tree() else actor_c.position
	if _active_boats.has(fid):
		var rec_b: Dictionary = _active_boats[fid] as Dictionary
		var actor_b: Node2D = rec_b.get("actor", null) as Node2D
		if actor_b != null and is_instance_valid(actor_b) and not actor_b.is_queued_for_deletion():
			return actor_b.global_position if actor_b.is_inside_tree() else actor_b.position
	return fallback_pos


func get_boat_rescue_beacon_world_pos(fid: StringName, boat_pos: Vector2) -> Vector2:
	if _boat_shore_beacons.has(fid):
		var rec: Dictionary = _boat_shore_beacons[fid] as Dictionary
		var node: Node2D = rec.get("node", null) as Node2D
		if node != null and is_instance_valid(node) and not node.is_queued_for_deletion():
			return node.global_position if node.is_inside_tree() else node.position
	return _get_known_boat_shore_pos(fid, boat_pos)


func get_roving_peddler_world_pos(gs: GameStateStore) -> Vector2:
	if gs == null or _is_peddler_night_hours(gs.world_hour):
		return Vector2(-99999.0, -99999.0)
	if _roving_peddler != null and is_instance_valid(_roving_peddler) and not _roving_peddler.is_queued_for_deletion():
		return _roving_peddler.global_position if _roving_peddler.is_inside_tree() else _roving_peddler.position
	_ensure_peddler_crossroads()
	if not _peddler_crossroads.is_empty():
		return _peddler_crossroads[posmod(maxi(1, gs.world_day), _peddler_crossroads.size())]
	return Vector2(-99999.0, -99999.0)


func clear_all() -> void:
	_clear_all_ambush_guards()
	var beacon_ids: Array[StringName] = []
	for fid_b_v: Variant in _boat_shore_beacons.keys():
		beacon_ids.append(fid_b_v as StringName)
	for fid_b: StringName in beacon_ids:
		_clear_boat_shore_beacon(fid_b)
	_boat_shore_beacons.clear()
	_resolved_ambush_day.clear()
	_despawn_roving_peddler()
	for fid: Variant in _active_carts.keys():
		var rec: Dictionary = _active_carts[fid] as Dictionary
		var actor: Node2D = rec.get("actor", null) as Node2D
		if actor != null and is_instance_valid(actor):
			actor.queue_free()
	_active_carts.clear()
	var active_boat_ids: Array[StringName] = []
	for fid_v: Variant in _active_boats.keys():
		active_boat_ids.append(fid_v as StringName)
	for fid_ab: StringName in active_boat_ids:
		_despawn_boat(fid_ab)
	_active_boats.clear()
	_cached_all_states.clear()
	_cached_states_by_id.clear()
	_proximity_timer = 0.0
	_state_poll_timer = 0.0
	_beacon_pulse_t = 0.0
	_rustle_poll_acc = 0.0
	_peddler_last_pos = Vector2.INF
	if active_instance == self:
		active_instance = null


func _exit_tree() -> void:
	clear_all()
	if active_instance == self:
		active_instance = null


func _refresh_cached_fleet_states(transport_sim: Object) -> void:
	_cached_states_by_id.clear()
	_cached_all_states.clear()
	if transport_sim != null and transport_sim.has_method(&"get_all_fleet_states"):
		_cached_all_states = _extract_fleet_list(transport_sim.call(&"get_all_fleet_states"))
		for st: Dictionary in _cached_all_states:
			var fid: StringName = _read_fleet_id(st)
			if fid != &"":
				_cached_states_by_id[fid] = st


func _prune_invalid_actors() -> void:
	var dead_carts: Array[StringName] = []
	for fid_v: Variant in _active_carts.keys():
		var fid: StringName = fid_v as StringName
		var rec: Dictionary = _active_carts[fid] as Dictionary
		var actor: Node2D = rec.get("actor", null) as Node2D
		if actor == null or not is_instance_valid(actor):
			dead_carts.append(fid)
	for fid: StringName in dead_carts:
		_active_carts.erase(fid)

	var dead_boats: Array[StringName] = []
	for fid_v: Variant in _active_boats.keys():
		var fid: StringName = fid_v as StringName
		var rec: Dictionary = _active_boats[fid] as Dictionary
		var actor: Node2D = rec.get("actor", null) as Node2D
		if actor == null or not is_instance_valid(actor):
			dead_boats.append(fid)
	for fid: StringName in dead_boats:
		_active_boats.erase(fid)

	var dead_beacons: Array[StringName] = []
	for fid_v: Variant in _boat_shore_beacons.keys():
		var fid_bc: StringName = fid_v as StringName
		var rec_bc: Dictionary = _boat_shore_beacons[fid_bc] as Dictionary
		var b_node: Node2D = rec_bc.get("node", null) as Node2D
		if b_node == null or not is_instance_valid(b_node):
			dead_beacons.append(fid_bc)
	for fid_bc: StringName in dead_beacons:
		_boat_shore_beacons.erase(fid_bc)

	if _roving_peddler != null and not is_instance_valid(_roving_peddler):
		_roving_peddler = null
		_roving_peddler_slot = -1
		_roving_peddler_day = -1


func _is_low_visual_quality(gs: GameStateStore = null) -> bool:
	var store: GameStateStore = gs if gs != null else GameStateStore.ref
	return store != null and not store.visual_quality_high


func _run_proximity_pass(
	player_pos: Vector2,
	all_states: Array[Dictionary],
	states_by_id: Dictionary,
	economy_sim: Object,
	gs: GameStateStore = null
) -> void:
	var low_quality: bool = _is_low_visual_quality(gs)
	var max_carts: int = MAX_ACTIVE_CARTS_LOW if low_quality else MAX_ACTIVE_CARTS
	var max_boats: int = MAX_ACTIVE_BOATS_LOW if low_quality else MAX_ACTIVE_BOATS

	# 1. Despawn aktor yang melampaui DESPAWN_RADIUS atau tidak lagi terdaftar/masuk daftar skip
	var despawn_carts: Array[StringName] = []
	var quality_rebuild_carts: Array[StringName] = []
	for fid_v: Variant in _active_carts.keys():
		var fid: StringName = fid_v as StringName
		if not states_by_id.has(fid):
			despawn_carts.append(fid)
			continue
		var st: Dictionary = states_by_id[fid] as Dictionary
		var f_status: StringName = StringName(str(st.get("status", &"")))
		if (fid in skip_fleet_ids) and f_status != &"disrupted":
			despawn_carts.append(fid)
			continue
		var pos: Vector2 = _read_vec2(st, &"pos", &"position", Vector2.ZERO)
		if pos.distance_to(player_pos) > DESPAWN_RADIUS:
			despawn_carts.append(fid)
			continue
		var rec: Dictionary = _active_carts[fid] as Dictionary
		var actor_c: HorseCart = rec.get("actor", null) as HorseCart
		if low_quality and actor_c != null and is_instance_valid(actor_c) and actor_c.driver_rig != null:
			quality_rebuild_carts.append(fid)
	for fid: StringName in despawn_carts:
		_despawn_cart(fid, true)
	for fid: StringName in quality_rebuild_carts:
		_despawn_cart(fid, false)

	var despawn_boats: Array[StringName] = []
	for fid_v: Variant in _active_boats.keys():
		var fid: StringName = fid_v as StringName
		if not states_by_id.has(fid):
			despawn_boats.append(fid)
			continue
		var st: Dictionary = states_by_id[fid] as Dictionary
		var f_status_b: StringName = StringName(str(st.get("status", &"")))
		if (fid in skip_fleet_ids) and f_status_b != &"disrupted":
			despawn_boats.append(fid)
			continue
		var pos: Vector2 = _read_vec2(st, &"pos", &"position", Vector2.ZERO)
		var is_disr_b: bool = _is_fleet_disrupted(fid, st, economy_sim)
		if pos.distance_to(player_pos) > DESPAWN_RADIUS:
			if is_disr_b:
				var shore_b: Vector2 = _get_known_boat_shore_pos(fid, pos)
				if shore_b.distance_to(player_pos) > DESPAWN_RADIUS:
					despawn_boats.append(fid)
			else:
				despawn_boats.append(fid)
	for fid: StringName in despawn_boats:
		_despawn_boat(fid)

	# Bersihkan juga pengepung bandit & suar pantai yatim jika pemain telah menjauh > DESPAWN_RADIUS
	var orphan_ambushes: Array[StringName] = []
	for fid_v: Variant in _ambush_guards.keys():
		var fid: StringName = fid_v as StringName
		if not states_by_id.has(fid):
			orphan_ambushes.append(fid)
			continue
		var st_a: Dictionary = states_by_id[fid] as Dictionary
		var f_status_a: StringName = StringName(str(st_a.get("status", &"")))
		if (fid in skip_fleet_ids) and f_status_a != &"disrupted":
			orphan_ambushes.append(fid)
			continue
		if not _is_fleet_disrupted(fid, st_a, economy_sim):
			orphan_ambushes.append(fid)
			continue
		var pos_a: Vector2 = _read_vec2(st_a, &"pos", &"position", Vector2.ZERO)
		if _is_boat_fleet(st_a):
			var shore_a: Vector2 = _get_known_boat_shore_pos(fid, pos_a)
			if pos_a.distance_to(player_pos) > DESPAWN_RADIUS and shore_a.distance_to(player_pos) > DESPAWN_RADIUS:
				orphan_ambushes.append(fid)
		elif pos_a.distance_to(player_pos) > DESPAWN_RADIUS:
			orphan_ambushes.append(fid)
	for fid: StringName in orphan_ambushes:
		_clear_ambush_guards(fid)
		_clear_boat_shore_beacon(fid)

	var orphan_beacons: Array[StringName] = []
	for fid_v: Variant in _boat_shore_beacons.keys():
		var fid_bc: StringName = fid_v as StringName
		if not states_by_id.has(fid_bc):
			orphan_beacons.append(fid_bc)
			continue
		var st_bc: Dictionary = states_by_id[fid_bc] as Dictionary
		if not _is_fleet_disrupted(fid_bc, st_bc, economy_sim):
			orphan_beacons.append(fid_bc)
			continue
		var pos_bc: Vector2 = _read_vec2(st_bc, &"pos", &"position", Vector2.ZERO)
		var shore_bc: Vector2 = _get_known_boat_shore_pos(fid_bc, pos_bc)
		if pos_bc.distance_to(player_pos) > DESPAWN_RADIUS and shore_bc.distance_to(player_pos) > DESPAWN_RADIUS:
			orphan_beacons.append(fid_bc)
	for fid_bc: StringName in orphan_beacons:
		_clear_boat_shore_beacon(fid_bc)
		_clear_ambush_guards(fid_bc)

	# Pangkas aktor terjauh bila pemain baru beralih ke Mode Hemat Android
	while _active_carts.size() > max_carts:
		var far_cid: StringName = _farthest_active_id(_active_carts, player_pos)
		if far_cid == &"":
			break
		_despawn_cart(far_cid, true)
	while _active_boats.size() > max_boats:
		var far_bid: StringName = _farthest_active_id(_active_boats, player_pos)
		if far_bid == &"":
			break
		_despawn_boat(far_bid)

	# 2. Kumpulkan kandidat dalam SPAWN_RADIUS, urutkan dari terdekat ke terjauh
	var cart_candidates: Array[Dictionary] = []
	var boat_candidates: Array[Dictionary] = []
	for st: Dictionary in all_states:
		var fid: StringName = _read_fleet_id(st)
		if fid == &"":
			continue
		var f_status: StringName = StringName(str(st.get("status", &"")))
		if (fid in skip_fleet_ids) and f_status != &"disrupted":
			continue
		var pos: Vector2 = _read_vec2(st, &"pos", &"position", Vector2.ZERO)
		var dist: float = pos.distance_to(player_pos)
		var is_boat_st: bool = _is_boat_fleet(st)
		if is_boat_st and _is_fleet_disrupted(fid, st, economy_sim):
			var shore_cand: Vector2 = _get_known_boat_shore_pos(fid, pos)
			dist = minf(dist, shore_cand.distance_to(player_pos))
		if dist > SPAWN_RADIUS:
			continue
		var entry: Dictionary = {
			"fleet_id": fid,
			"dist": dist,
			"state": st,
		}
		if is_boat_st:
			if not _active_boats.has(fid):
				boat_candidates.append(entry)
		else:
			if not _active_carts.has(fid):
				cart_candidates.append(entry)

	cart_candidates.sort_custom(_sort_candidate_by_dist)
	boat_candidates.sort_custom(_sort_candidate_by_dist)

	for cand: Dictionary in cart_candidates:
		if _active_carts.size() >= max_carts:
			break
		var fid: StringName = cand["fleet_id"] as StringName
		var st: Dictionary = cand["state"] as Dictionary
		_spawn_cart(fid, st, economy_sim, low_quality)

	for cand: Dictionary in boat_candidates:
		if _active_boats.size() >= max_boats:
			break
		var fid: StringName = cand["fleet_id"] as StringName
		var st: Dictionary = cand["state"] as Dictionary
		_spawn_boat(fid, st, economy_sim)

	# 3. Sinkronkan penyergapan bandit pada TrafficCart_* & TrafficBoat_* aktif yang berstatus disrupted
	_sync_ambush_for_active_fleets(player_pos, states_by_id, economy_sim, gs, low_quality)


func _farthest_active_id(pool: Dictionary, player_pos: Vector2) -> StringName:
	var best_id: StringName = &""
	var best_d2: float = -1.0
	for fid_v: Variant in pool.keys():
		var fid: StringName = fid_v as StringName
		var rec: Dictionary = pool[fid] as Dictionary
		var actor: Node2D = rec.get("actor", null) as Node2D
		var d2: float = actor.position.distance_squared_to(player_pos) if (actor != null and is_instance_valid(actor)) else INF
		if d2 > best_d2:
			best_d2 = d2
			best_id = fid
	return best_id


func _spawn_cart(fid: StringName, st: Dictionary, economy_sim: Object, low_quality: bool = false) -> void:
	if _ysort_parent == null or not is_instance_valid(_ysort_parent):
		return
	var pos: Vector2 = _read_vec2(st, &"pos", &"position", Vector2.ZERO)
	var dir: Vector2 = _read_dir(st)
	var disrupted: bool = _is_fleet_disrupted(fid, st, economy_sim)
	var walking: bool = (not disrupted) and _is_fleet_moving(st)
	var cart_kind: String = _resolve_cart_kind(st)
	var cargo: StringName = _resolve_cargo_type(st)
	var drv: String = "" if (low_quality or _is_low_visual_quality()) else _resolve_safe_driver_skin(_read_driver_skin(st))
	var fleet_title: String = str(st.get("name", st.get("fleet_name", tr("npc_kafilah_name"))))

	var cart_node: HorseCart = HorseCart.new()
	cart_node.name = "TrafficCart_%s" % String(fid)
	cart_node.cart = cart_kind
	cart_node.cargo_type = cargo
	cart_node.driver = drv
	cart_node.initial_dir = dir
	cart_node.initial_pose = "walk" if walking else "idle"
	cart_node.position = pos
	cart_node.z_index = 0

	var c_inter: Interactable = Interactable.new()
	c_inter.name = "Interactable"
	c_inter.position = Vector2(0.0, -14.0)
	c_inter.collision_layer = 64
	c_inter.collision_mask = 0
	c_inter.prompt_key = "prompt_caravan"
	c_inter.dynamic_prompt = _format_cart_prompt(fleet_title, disrupted)
	var c_shape: CollisionShape2D = CollisionShape2D.new()
	var c_circle: CircleShape2D = CircleShape2D.new()
	c_circle.radius = CART_INTERACT_RADIUS
	c_shape.shape = c_circle
	c_inter.add_child(c_shape)
	c_inter.interacted.connect(_on_traffic_cart_interacted.bind(fid))
	cart_node.add_child(c_inter)

	_ysort_parent.add_child(cart_node)
	cart_node.set_cargo_type(cargo)

	_active_carts[fid] = {
		"actor": cart_node,
		"interactable": c_inter,
		"fleet_name": fleet_title,
		"last_dir": dir,
		"walking": walking,
		"disrupted": disrupted,
		"cargo_type": cargo,
	}


func _format_cart_prompt(fleet_title: String, disrupted: bool) -> String:
	if disrupted:
		return "[E] Selamatkan Kafilah · %s" % fleet_title
	return "[E] Kafilah · %s" % fleet_title


func _spawn_boat(fid: StringName, st: Dictionary, economy_sim: Object) -> void:
	if _ysort_parent == null or not is_instance_valid(_ysort_parent):
		return
	var pos: Vector2 = _read_vec2(st, &"pos", &"position", Vector2.ZERO)
	var dir: Vector2 = _read_dir(st)
	var disrupted: bool = _is_fleet_disrupted(fid, st, economy_sim)
	var moving: bool = (not disrupted) and _is_fleet_moving(st)
	var is_loaded: bool = bool(st.get("loaded", true))
	var bname: String = str(st.get("name", st.get("fleet_name", String(fid))))

	var boat_node: Node2D = BoatActorScript.new() as Node2D
	boat_node.name = "TrafficBoat_%s" % String(fid)
	boat_node.set(&"fleet_id", fid)
	boat_node.set(&"boat_name", bname)
	boat_node.set(&"loaded", is_loaded)
	boat_node.set(&"is_moving", moving)
	boat_node.set(&"facing_dir", dir)
	boat_node.position = pos
	boat_node.z_index = 0
	boat_node.modulate.a = _compute_boat_bridge_alpha(pos)
	_ysort_parent.add_child(boat_node)
	boat_node.call(&"face", dir)
	boat_node.call(&"set_loaded", is_loaded)
	boat_node.call(&"set_moving", moving)
	boat_node.call(&"set_disrupted", disrupted)

	_active_boats[fid] = {
		"actor": boat_node,
		"fleet_name": bname,
		"last_dir": dir,
		"moving": moving,
		"disrupted": disrupted,
		"loaded": is_loaded,
	}


func _despawn_cart(fid: StringName, clear_ambush: bool = true) -> void:
	if clear_ambush:
		_clear_ambush_guards(fid)
	if not _active_carts.has(fid):
		return
	var rec: Dictionary = _active_carts[fid] as Dictionary
	var actor: Node2D = rec.get("actor", null) as Node2D
	if actor != null and is_instance_valid(actor):
		actor.queue_free()
	_active_carts.erase(fid)


func _despawn_boat(fid: StringName) -> void:
	_clear_ambush_guards(fid)
	_clear_boat_shore_beacon(fid)
	if not _active_boats.has(fid):
		return
	var rec: Dictionary = _active_boats[fid] as Dictionary
	var actor: Node2D = rec.get("actor", null) as Node2D
	if actor != null and is_instance_valid(actor):
		actor.queue_free()
	_active_boats.erase(fid)


func _update_active_actors(
	delta: float,
	player_pos: Vector2,
	states_by_id: Dictionary,
	economy_sim: Object,
	is_raining: bool
) -> void:
	var safe_dt: float = delta if (is_finite(delta) and delta > 0.0) else 0.0
	var lerp_rate: float = POS_LERP_SPEED * (RAIN_LERP_MULTIPLIER if is_raining else 1.0)
	var blend: float = clampf(1.0 - exp(-lerp_rate * safe_dt), 0.0, 1.0)
	var alpha_blend: float = clampf(1.0 - exp(-BRIDGE_ALPHA_LERP_RATE * safe_dt), 0.0, 1.0)
	var modal_open: bool = CaravanModal.ref != null and CaravanModal.ref.is_open()
	var check_rustle: bool = false
	if safe_dt > 0.0:
		_rustle_poll_acc = fmod(_rustle_poll_acc + safe_dt, 60.0)
		if _rustle_poll_acc >= TRAFFIC_RUSTLE_INTERVAL:
			_rustle_poll_acc = 0.0
			check_rustle = (FoliageRustleSystem.ref != null and is_instance_valid(FoliageRustleSystem.ref))

	for fid_v: Variant in _active_carts.keys():
		var fid: StringName = fid_v as StringName
		if not states_by_id.has(fid):
			continue
		var st: Dictionary = states_by_id[fid] as Dictionary
		var rec: Dictionary = _active_carts[fid] as Dictionary
		var cart_node: HorseCart = rec.get("actor", null) as HorseCart
		if cart_node == null or not is_instance_valid(cart_node):
			continue

		var target_dir: Vector2 = _read_dir(st)
		var last_dir: Vector2 = rec.get("last_dir", Vector2.DOWN) as Vector2
		if last_dir.distance_to(target_dir) > DIR_UPDATE_THRESHOLD:
			rec["last_dir"] = target_dir
			last_dir = target_dir
			cart_node.face(target_dir)

		var disrupted: bool = _is_fleet_disrupted(fid, st, economy_sim)
		if disrupted != bool(rec.get("disrupted", false)):
			rec["disrupted"] = disrupted
			var c_inter: Interactable = rec.get("interactable", null) as Interactable
			if c_inter != null and is_instance_valid(c_inter):
				var f_title: String = str(rec.get("fleet_name", tr("npc_kafilah_name")))
				c_inter.dynamic_prompt = _format_cart_prompt(f_title, disrupted)

		var yielding: bool = _should_cart_yield_to_player(cart_node.position, last_dir, player_pos)
		if not yielding and modal_open and cart_node.position.distance_squared_to(player_pos) <= 72.0 * 72.0:
			yielding = true

		var prev_cart_pos: Vector2 = cart_node.position
		if not yielding:
			var target_pos: Vector2 = _read_vec2(st, &"pos", &"position", cart_node.position)
			if cart_node.position.distance_squared_to(target_pos) > SNAP_DIST_SQ:
				cart_node.position = target_pos
			else:
				cart_node.position = cart_node.position.lerp(target_pos, blend)

		var walking: bool = (not disrupted) and (not yielding) and _is_fleet_moving(st)
		var was_walking: bool = bool(rec.get("walking", false))
		if walking != was_walking:
			rec["walking"] = walking
			cart_node.play_pose("walk" if walking else "idle")

		var cargo: StringName = _resolve_cargo_type(st)
		var prev_cargo: StringName = rec.get("cargo_type", &"") as StringName
		if cargo != prev_cargo:
			rec["cargo_type"] = cargo
			cart_node.set_cargo_type(cargo)

		if check_rustle and walking:
			var status_raw: String = str(st.get("status", "en_route")).to_lower()
			if status_raw != "parked" and status_raw != "disrupted":
				var actor_pos: Vector2 = cart_node.global_position if cart_node.is_inside_tree() else cart_node.position
				var d2_cart_pl: float = actor_pos.distance_squared_to(player_pos)
				if d2_cart_pl <= TRAFFIC_RUSTLE_RADIUS_SQ:
					var vel_est: Vector2 = cart_node.position - prev_cart_pos
					if vel_est.length_squared() < 0.0004:
						vel_est = last_dir
					var play_sfx: bool = d2_cart_pl <= TRAFFIC_RUSTLE_SFX_RADIUS_SQ
					FoliageRustleSystem.ref.check_motion_at(actor_pos, vel_est, false, play_sfx)

	for fid_v: Variant in _active_boats.keys():
		var fid: StringName = fid_v as StringName
		if not states_by_id.has(fid):
			continue
		var st: Dictionary = states_by_id[fid] as Dictionary
		var rec: Dictionary = _active_boats[fid] as Dictionary
		var boat_node: Node2D = rec.get("actor", null) as Node2D
		if boat_node == null or not is_instance_valid(boat_node):
			continue

		var target_pos: Vector2 = _read_vec2(st, &"pos", &"position", boat_node.position)
		if boat_node.position.distance_squared_to(target_pos) > SNAP_DIST_SQ:
			boat_node.position = target_pos
		else:
			boat_node.position = boat_node.position.lerp(target_pos, blend)

		var want_alpha: float = _compute_boat_bridge_alpha(boat_node.position)
		boat_node.modulate.a = lerpf(boat_node.modulate.a, want_alpha, alpha_blend)

		var target_dir: Vector2 = _read_dir(st)
		var last_dir: Vector2 = rec.get("last_dir", Vector2.DOWN) as Vector2
		if last_dir.distance_to(target_dir) > DIR_UPDATE_THRESHOLD:
			rec["last_dir"] = target_dir
			boat_node.call(&"face", target_dir)

		var disrupted: bool = _is_fleet_disrupted(fid, st, economy_sim)
		var moving: bool = (not disrupted) and _is_fleet_moving(st)
		var is_loaded: bool = bool(st.get("loaded", true))

		if disrupted != bool(rec.get("disrupted", false)):
			rec["disrupted"] = disrupted
			boat_node.call(&"set_disrupted", disrupted)
		if moving != bool(rec.get("moving", false)):
			rec["moving"] = moving
			boat_node.call(&"set_moving", moving)
		if is_loaded != bool(rec.get("loaded", true)):
			rec["loaded"] = is_loaded
			boat_node.call(&"set_loaded", is_loaded)

	if check_rustle and _roving_peddler != null and is_instance_valid(_roving_peddler) and not _roving_peddler.is_queued_for_deletion():
		var ped_pos: Vector2 = _roving_peddler.global_position if _roving_peddler.is_inside_tree() else _roving_peddler.position
		if _peddler_last_pos != Vector2.INF:
			var ped_step: Vector2 = ped_pos - _peddler_last_pos
			var ped_vel: Vector2 = (_roving_peddler as CharacterBody2D).velocity if (_roving_peddler is CharacterBody2D) else Vector2.ZERO
			if ped_step.length_squared() > 0.16 or ped_vel.length_squared() > 64.0:
				var d2_ped_pl: float = ped_pos.distance_squared_to(player_pos)
				if d2_ped_pl <= TRAFFIC_RUSTLE_RADIUS_SQ:
					var ped_vel_est: Vector2 = ped_vel if ped_vel.length_squared() > 1.0 else ped_step
					var ped_sfx: bool = d2_ped_pl <= TRAFFIC_RUSTLE_SFX_RADIUS_SQ
					FoliageRustleSystem.ref.check_motion_at(ped_pos, ped_vel_est, false, ped_sfx)
		_peddler_last_pos = ped_pos


# ==============================================================================
# A. PENYERGAPAN BANDIT & PENYELAMATAN FISIK KAFILAH / PERAHU (`disrupted`)
# ==============================================================================

func _sync_ambush_for_active_carts(
	player_pos: Vector2,
	states_by_id: Dictionary,
	economy_sim: Object,
	gs: GameStateStore,
	low_quality: bool
) -> void:
	_sync_ambush_for_active_fleets(player_pos, states_by_id, economy_sim, gs, low_quality)


func _sync_ambush_for_active_fleets(
	player_pos: Vector2,
	states_by_id: Dictionary,
	economy_sim: Object,
	gs: GameStateStore,
	low_quality: bool
) -> void:
	if gs == null or _ysort_parent == null or not is_instance_valid(_ysort_parent):
		return
	var cur_day: int = gs.world_day
	var max_guards: int = AMBUSH_MAX_GUARDS_LOW if low_quality else AMBUSH_MAX_GUARDS

	for fid_v: Variant in _active_carts.keys():
		var fid: StringName = fid_v as StringName
		if not states_by_id.has(fid):
			continue
		var st: Dictionary = states_by_id[fid] as Dictionary
		var disrupted: bool = _is_fleet_disrupted(fid, st, economy_sim)
		if not disrupted:
			if _ambush_guards.has(fid):
				_clear_ambush_guards(fid)
			continue
		if int(_resolved_ambush_day.get(fid, -1)) == cur_day:
			continue

		var rec: Dictionary = _active_carts[fid] as Dictionary
		var cart_node: HorseCart = rec.get("actor", null) as HorseCart
		if cart_node == null or not is_instance_valid(cart_node):
			continue
		var cart_pos: Vector2 = cart_node.position
		if cart_pos.distance_to(player_pos) > SPAWN_RADIUS:
			continue

		if _ambush_guards.has(fid):
			if low_quality:
				_trim_ambush_guards_for_low_quality(fid, max_guards)
			continue

		var cart_dir: Vector2 = _read_dir(st)
		_spawn_ambush_pack(fid, cart_pos, cart_dir, gs)

	for fid_b_v: Variant in _active_boats.keys():
		var fid_b: StringName = fid_b_v as StringName
		if not states_by_id.has(fid_b):
			continue
		var st_b: Dictionary = states_by_id[fid_b] as Dictionary
		var disrupted_b: bool = _is_fleet_disrupted(fid_b, st_b, economy_sim)
		if not disrupted_b:
			if _ambush_guards.has(fid_b):
				_clear_ambush_guards(fid_b)
			if _boat_shore_beacons.has(fid_b):
				_clear_boat_shore_beacon(fid_b)
			continue
		if int(_resolved_ambush_day.get(fid_b, -1)) == cur_day:
			if _boat_shore_beacons.has(fid_b):
				_clear_boat_shore_beacon(fid_b)
			continue

		var rec_b: Dictionary = _active_boats[fid_b] as Dictionary
		var boat_node: Node2D = rec_b.get("actor", null) as Node2D
		if boat_node == null or not is_instance_valid(boat_node):
			continue
		var boat_pos: Vector2 = boat_node.position
		var shore_pos: Vector2 = _resolve_boat_rescue_shore_pos(fid_b, boat_pos)

		if player_pos.distance_to(shore_pos) > SPAWN_RADIUS:
			if player_pos.distance_to(shore_pos) > DESPAWN_RADIUS and player_pos.distance_to(boat_pos) > DESPAWN_RADIUS:
				_clear_ambush_guards(fid_b)
				_clear_boat_shore_beacon(fid_b)
			continue

		var fleet_name: String = str(rec_b.get("fleet_name", st_b.get("name", String(fid_b))))
		_ensure_boat_shore_beacon(fid_b, shore_pos, fleet_name)

		if _ambush_guards.has(fid_b):
			if low_quality:
				_trim_ambush_guards_for_low_quality(fid_b, max_guards)
			continue

		var dir_to_boat: Vector2 = (boat_pos - shore_pos).normalized()
		if dir_to_boat == Vector2.ZERO:
			dir_to_boat = _read_dir(st_b)
		_spawn_ambush_pack(fid_b, shore_pos, dir_to_boat, gs, boat_pos)


func _get_known_boat_shore_pos(fid: StringName, fallback_boat_pos: Vector2) -> Vector2:
	if _boat_shore_beacons.has(fid):
		var rec: Dictionary = _boat_shore_beacons[fid] as Dictionary
		var node: Node2D = rec.get("node", null) as Node2D
		if node != null and is_instance_valid(node):
			return node.position
		if rec.has("shore_pos") and rec["shore_pos"] is Vector2:
			return rec["shore_pos"] as Vector2
	if CURATED_BOAT_SHORE_SPOTS.has(fid):
		return CURATED_BOAT_SHORE_SPOTS[fid] as Vector2
	return fallback_boat_pos


func _is_ambush_spot_clear(pt: Vector2, check_physics: bool = true) -> bool:
	return _is_ambush_point_valid(pt, [], check_physics)


func _resolve_boat_rescue_shore_pos(fid: StringName, boat_pos: Vector2) -> Vector2:
	if _boat_shore_beacons.has(fid):
		var rec_existing: Dictionary = _boat_shore_beacons[fid] as Dictionary
		var existing_node: Node2D = rec_existing.get("node", null) as Node2D
		if existing_node != null and is_instance_valid(existing_node):
			return existing_node.position

	var base_angle: float = 0.0
	if CURATED_BOAT_SHORE_SPOTS.has(fid):
		var curated: Vector2 = CURATED_BOAT_SHORE_SPOTS[fid] as Vector2
		if _is_ambush_spot_clear(curated, true):
			return curated
		if curated.distance_squared_to(boat_pos) > 1.0:
			base_angle = (curated - boat_pos).angle()

	var ring_radii: Array[float] = [80.0, 96.0, 112.0, 64.0, 128.0, 144.0]
	var ring_steps: int = 16
	for check_phys: bool in [true, false]:
		for r: float in ring_radii:
			for step_i: int in range(ring_steps):
				var alt: int = (step_i + 1) >> 1
				var signed_step: int = alt if (step_i % 2) == 1 else -alt
				var ang: float = base_angle + float(signed_step) * (TAU / float(ring_steps))
				var cand: Vector2 = boat_pos + Vector2.from_angle(ang) * r
				if _is_ambush_spot_clear(cand, check_phys):
					return cand

	if CURATED_BOAT_SHORE_SPOTS.has(fid):
		return CURATED_BOAT_SHORE_SPOTS[fid] as Vector2
	return boat_pos + Vector2(84.0, 0.0)


func _ensure_boat_shore_beacon(fid: StringName, shore_pos: Vector2, fleet_name: String) -> void:
	if _ysort_parent == null or not is_instance_valid(_ysort_parent):
		return
	var prompt_text: String = "[E] Selamatkan Perahu · %s" % fleet_name
	if _boat_shore_beacons.has(fid):
		var existing_rec: Dictionary = _boat_shore_beacons[fid] as Dictionary
		var existing_node: Node2D = existing_rec.get("node", null) as Node2D
		if existing_node != null and is_instance_valid(existing_node) and not existing_node.is_queued_for_deletion():
			existing_node.position = shore_pos
			existing_rec["shore_pos"] = shore_pos
			var existing_inter: Interactable = existing_rec.get("interactable", null) as Interactable
			if existing_inter != null and is_instance_valid(existing_inter):
				existing_inter.dynamic_prompt = prompt_text
			return
		_boat_shore_beacons.erase(fid)

	var beacon_name: String = "BoatRescueBeacon_%s" % String(fid)
	var stale: Node = _ysort_parent.get_node_or_null(beacon_name)
	if stale != null and is_instance_valid(stale):
		stale.free()

	var beacon: Node2D = Node2D.new()
	beacon.name = beacon_name
	beacon.position = shore_pos
	beacon.z_index = 0
	beacon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var ground_pool: Sprite2D = Sprite2D.new()
	ground_pool.name = "BeaconGroundPool"
	ground_pool.texture = NightLightFx.radial_light_texture()
	ground_pool.material = NightLightFx.additive_light_material()
	ground_pool.centered = true
	ground_pool.position = Vector2(0.0, 3.0)
	ground_pool.scale = Vector2(0.56, 0.28)
	ground_pool.modulate = Color(1.0, 0.56, 0.20, 0.26)
	ground_pool.z_index = -1
	beacon.add_child(ground_pool)

	var post_spr: Sprite2D = Sprite2D.new()
	post_spr.name = "PostSprite"
	post_spr.texture = BEACON_POST_TEX
	post_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	post_spr.offset = Vector2(0.0, -11.0)
	beacon.add_child(post_spr)

	var crate_spr: Sprite2D = Sprite2D.new()
	crate_spr.name = "CrateSprite"
	crate_spr.texture = BEACON_CRATE_TEX
	crate_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crate_spr.position = Vector2(9.0, 2.0)
	crate_spr.offset = Vector2(0.0, -6.0)
	beacon.add_child(crate_spr)

	var halo_top: Sprite2D = Sprite2D.new()
	halo_top.name = "BeaconHaloTop"
	halo_top.texture = NightLightFx.radial_light_texture()
	halo_top.material = NightLightFx.additive_light_material()
	halo_top.centered = true
	halo_top.position = Vector2(0.0, -18.0)
	halo_top.scale = Vector2(0.42, 0.42)
	halo_top.modulate = Color(1.0, 0.52, 0.18, 0.62)
	halo_top.z_index = 2
	beacon.add_child(halo_top)

	var b_inter: Interactable = Interactable.new()
	b_inter.name = "Interactable"
	b_inter.position = Vector2(0.0, -8.0)
	b_inter.collision_layer = 64
	b_inter.collision_mask = 0
	b_inter.prompt_key = "prompt_caravan"
	b_inter.dynamic_prompt = prompt_text
	var b_shape: CollisionShape2D = CollisionShape2D.new()
	var b_circle: CircleShape2D = CircleShape2D.new()
	b_circle.radius = BOAT_BEACON_INTERACT_RADIUS
	b_shape.shape = b_circle
	b_inter.add_child(b_shape)
	b_inter.interacted.connect(_on_boat_rescue_beacon_interacted.bind(fid))
	beacon.add_child(b_inter)

	_ysort_parent.add_child(beacon)
	_boat_shore_beacons[fid] = {
		"node": beacon,
		"interactable": b_inter,
		"halo_top": halo_top,
		"ground_pool": ground_pool,
		"shore_pos": shore_pos,
		"fleet_name": fleet_name,
	}


func _update_boat_shore_beacon_halos(gs: GameStateStore) -> void:
	if _boat_shore_beacons.is_empty():
		return
	var store: GameStateStore = gs if gs != null else GameStateStore.ref
	var raw_h: float = store.world_hour if store != null else 12.0
	var h: float = fposmod(raw_h, 24.0) if is_finite(raw_h) else 12.0
	var is_dusk_or_night: bool = h >= 17.5 or h < 6.2
	var wave: float = sin(_beacon_pulse_t * 3.4)
	var halo_alpha: float = clampf(0.61 + wave * 0.11, 0.50, 0.72) if is_dusk_or_night else clampf(0.26 + wave * 0.03, 0.22, 0.30)
	var pool_alpha: float = clampf(0.26 + wave * 0.04, 0.22, 0.30) if is_dusk_or_night else 0.12
	for fid_v: Variant in _boat_shore_beacons:
		var rec: Dictionary = _boat_shore_beacons[fid_v] as Dictionary
		var halo_top: Sprite2D = rec.get("halo_top", null) as Sprite2D
		if halo_top != null and is_instance_valid(halo_top):
			halo_top.modulate.a = halo_alpha
		var ground_pool: Sprite2D = rec.get("ground_pool", null) as Sprite2D
		if ground_pool != null and is_instance_valid(ground_pool):
			ground_pool.modulate.a = pool_alpha


func _clear_boat_shore_beacon(fid: StringName) -> void:
	if not _boat_shore_beacons.has(fid):
		return
	var rec: Dictionary = _boat_shore_beacons[fid] as Dictionary
	var node: Node2D = rec.get("node", null) as Node2D
	if node != null and is_instance_valid(node) and not node.is_queued_for_deletion():
		node.queue_free()
	_boat_shore_beacons.erase(fid)


func _on_boat_rescue_beacon_interacted(_by: Node, fid: StringName) -> void:
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return
	if CaravanModal.ref != null and CaravanModal.ref.is_open():
		return
	var gs: GameStateStore = _last_gs if _last_gs != null else GameStateStore.ref
	if _is_fleet_currently_disrupted(fid, gs):
		if _count_alive_ambush_guards(fid) > 0:
			if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
				AudioService.ref.play_sfx_id(&"ui_click")
			if EventsBus.ref != null:
				EventsBus.ref.notification_requested.emit("Kalahkan pencegat di tepi pantai lebih dulu!")
			return
		_complete_caravan_rescue(fid, gs)
		return
	_clear_boat_shore_beacon(fid)


func _spawn_ambush_pack(
	fid: StringName,
	center_pos: Vector2,
	facing_dir: Vector2,
	gs: GameStateStore,
	avoid_water_pos: Vector2 = Vector2.INF
) -> void:
	var want_count: int = AMBUSH_MAX_GUARDS_LOW if _is_low_visual_quality(gs) else AMBUSH_MAX_GUARDS
	_spawn_ambush_guards_for_cart(fid, center_pos, facing_dir, want_count, avoid_water_pos)


func _spawn_ambush_guards_for_cart(
	fid: StringName,
	cart_pos: Vector2,
	cart_dir: Vector2,
	want_count: int,
	avoid_water_pos: Vector2 = Vector2.INF
) -> void:
	if _ysort_parent == null or not is_instance_valid(_ysort_parent) or want_count <= 0:
		return
	var positions: Array[Vector2] = _find_ambush_guard_positions(cart_pos, cart_dir, want_count, avoid_water_pos)
	var spawned: Array[EnemyBase] = []
	for idx: int in range(mini(want_count, positions.size())):
		var enemy: EnemyBase = ENEMY_SCENE.instantiate() as EnemyBase
		if enemy == null:
			continue
		var guard_pos: Vector2 = positions[idx]
		enemy.name = "AmbushBandit_%s_%d" % [String(fid), idx]
		enemy.data = BANDIT_RAIDER_DATA if idx == 0 else BANDIT_ARCHER_DATA
		enemy.pack_limit = 1
		enemy.position = guard_pos
		enemy.home_pos = guard_pos
		_ysort_parent.add_child(enemy)
		spawned.append(enemy)
	if not spawned.is_empty():
		_ambush_guards[fid] = spawned


func _find_ambush_guard_positions(
	cart_pos: Vector2,
	cart_dir: Vector2,
	want_count: int,
	avoid_water_pos: Vector2 = Vector2.INF
) -> Array[Vector2]:
	var fwd: Vector2 = cart_dir.normalized() if cart_dir != Vector2.ZERO else Vector2.DOWN
	var side: Vector2 = Vector2(-fwd.y, fwd.x)
	var base_angles: Array[float] = [
		side.angle() + 0.22,
		(-side).angle() - 0.22,
	]
	var is_shore_mode: bool = avoid_water_pos != Vector2.INF
	var min_water_dist: float = maxf(48.0, cart_pos.distance_to(avoid_water_pos) - 18.0) if is_shore_mode else 0.0
	var min_r: float = 24.0 if is_shore_mode else AMBUSH_DIST_MIN
	var radii: Array[float] = SHORE_AMBUSH_RADII if is_shore_mode else CART_AMBUSH_RADII
	var angle_tweaks: Array[float] = [0.0, 0.38, -0.38, 0.78, -0.78, 1.18, -1.18, PI * 0.5]
	var picked: Array[Vector2] = []

	for slot_idx: int in range(want_count):
		var anchor_ang: float = base_angles[slot_idx % base_angles.size()]
		var chosen: Vector2 = Vector2.ZERO
		var found: bool = false

		for r: float in radii:
			var clamped_r: float = clampf(r, min_r, AMBUSH_DIST_MAX)
			for tweak: float in angle_tweaks:
				var cand: Vector2 = cart_pos + Vector2.from_angle(anchor_ang + tweak) * clamped_r
				if is_shore_mode and cand.distance_to(avoid_water_pos) < min_water_dist:
					continue
				if not _is_ambush_point_valid(cand, picked, true):
					continue
				chosen = cand
				found = true
				break
			if found:
				break

		if not found:
			for r2: float in radii:
				var clamped_r2: float = clampf(r2, min_r, AMBUSH_DIST_MAX)
				for tweak2: float in angle_tweaks:
					var cand2: Vector2 = cart_pos + Vector2.from_angle(anchor_ang + tweak2) * clamped_r2
					if is_shore_mode and cand2.distance_to(avoid_water_pos) < min_water_dist:
						continue
					if not _is_ambush_point_valid(cand2, picked, false):
						continue
					chosen = cand2
					found = true
					break
				if found:
					break

		if not found:
			var fallback_sign: float = 1.0 if (slot_idx % 2) == 0 else -1.0
			if is_shore_mode:
				chosen = cart_pos - (fwd * 24.0) + (side * fallback_sign * 20.0)
			else:
				chosen = cart_pos + (side * fallback_sign * 48.0) + (fwd * fallback_sign * 10.0)
		picked.append(chosen)
	return picked


func _is_ambush_point_valid(pt: Vector2, existing: Array[Vector2], check_physics: bool) -> bool:
	if not ContinentGeography.is_land(pt) or ContinentGeography.water_at(pt):
		return false
	for other: Vector2 in existing:
		if pt.distance_squared_to(other) < 26.0 * 26.0:
			return false
	if check_physics and is_inside_tree():
		var w2d: World2D = get_world_2d()
		if w2d != null and w2d.direct_space_state != null:
			var circle: CircleShape2D = CircleShape2D.new()
			circle.radius = 9.0
			var q: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
			q.shape = circle
			q.transform = Transform2D(0.0, pt)
			q.collision_mask = 129
			q.collide_with_areas = false
			if not w2d.direct_space_state.intersect_shape(q, 1).is_empty():
				return false
	return true


func _trim_ambush_guards_for_low_quality(fid: StringName, max_guards: int) -> void:
	if not _ambush_guards.has(fid):
		return
	var raw_list: Array = _ambush_guards[fid] as Array
	var alive_nodes: Array[EnemyBase] = []
	for item: Variant in raw_list:
		var en: EnemyBase = item as EnemyBase
		if en != null and is_instance_valid(en) and not en.is_queued_for_deletion() and en.hp > 0:
			alive_nodes.append(en)
	if alive_nodes.size() <= max_guards:
		return
	while alive_nodes.size() > max_guards:
		var extra: EnemyBase = alive_nodes.pop_back() as EnemyBase
		raw_list.erase(extra)
		if extra != null and is_instance_valid(extra):
			extra.queue_free()


func _count_alive_ambush_guards(fid: StringName) -> int:
	if not _ambush_guards.has(fid):
		return 0
	var raw_list: Array = _ambush_guards[fid] as Array
	var alive: int = 0
	for item: Variant in raw_list:
		var en: EnemyBase = item as EnemyBase
		if en != null and is_instance_valid(en) and not en.is_queued_for_deletion() and en.hp > 0:
			alive += 1
	return alive


func _clear_ambush_guards(fid: StringName) -> void:
	if not _ambush_guards.has(fid):
		return
	var raw_list: Array = _ambush_guards[fid] as Array
	for item: Variant in raw_list:
		var en: Node2D = item as Node2D
		if en != null and is_instance_valid(en) and not en.is_queued_for_deletion():
			en.queue_free()
	_ambush_guards.erase(fid)


func _clear_all_ambush_guards() -> void:
	var all_ids: Array[StringName] = []
	for fid_v: Variant in _ambush_guards.keys():
		all_ids.append(fid_v as StringName)
	for fid: StringName in all_ids:
		_clear_ambush_guards(fid)
	_ambush_guards.clear()


func _check_ambush_resolutions(gs: GameStateStore) -> void:
	if gs == null or _ambush_guards.is_empty():
		return
	var rescued_fleets: Array[StringName] = []
	for fid_v: Variant in _ambush_guards.keys():
		var fid: StringName = fid_v as StringName
		if _count_alive_ambush_guards(fid) == 0:
			rescued_fleets.append(fid)
	for fid: StringName in rescued_fleets:
		_complete_caravan_rescue(fid, gs)


func _is_fleet_currently_disrupted(fid: StringName, gs: GameStateStore) -> bool:
	if gs != null and gs.transport_sim != null:
		var st_live: Dictionary = gs.transport_sim.get_fleet_state(fid)
		if not st_live.is_empty():
			return _is_fleet_disrupted(fid, st_live, gs.economy_sim)
	if _cached_states_by_id.has(fid):
		var st_cached: Dictionary = _cached_states_by_id[fid] as Dictionary
		var econ: Object = gs.economy_sim if gs != null else null
		return _is_fleet_disrupted(fid, st_cached, econ)
	return false


func _complete_caravan_rescue(fid: StringName, gs: GameStateStore) -> bool:
	var store: GameStateStore = gs if gs != null else (_last_gs if _last_gs != null else GameStateStore.ref)
	_ambush_guards.erase(fid)
	_clear_boat_shore_beacon(fid)
	if store == null or store.transport_sim == null:
		return false
	var res: Dictionary = store.transport_sim.resolve_disruption(fid, store.economy_sim)
	var was_resolved: bool = bool(res.get("resolved", res.get("ok", false)))
	if not was_resolved:
		return false

	_resolved_ambush_day[fid] = store.world_day
	var reward_gold: int = maxi(0, int(res.get("reward_gold", 30)))
	if reward_gold > 0:
		store.gold = maxi(0, store.gold + reward_gold)
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()

	var raw_item_str: String = String(res.get("reward_item", "")).strip_edges()
	var reward_item: StringName = StringName(raw_item_str) if not raw_item_str.is_empty() else &""
	var reward_qty: int = maxi(1, int(res.get("reward_qty", 1)))
	var item_text: String = ""
	if reward_item != &"" and reward_qty > 0:
		store.add_item(reward_item, reward_qty)
		var disp_item: String = ItemDatabase.display_name(reward_item).replace("\u2013", "-")
		item_text = " + %d %s" % [reward_qty, disp_item]

	_refresh_cached_fleet_states(store.transport_sim)
	if _active_carts.has(fid):
		if fid in skip_fleet_ids:
			_despawn_cart(fid, true)
		else:
			var rec: Dictionary = _active_carts[fid] as Dictionary
			rec["disrupted"] = false
			rec["walking"] = true
			var cart_node: HorseCart = rec.get("actor", null) as HorseCart
			if cart_node != null and is_instance_valid(cart_node):
				cart_node.play_pose("walk")
			var c_inter: Interactable = rec.get("interactable", null) as Interactable
			if c_inter != null and is_instance_valid(c_inter):
				var f_title: String = str(rec.get("fleet_name", tr("npc_kafilah_name")))
				c_inter.dynamic_prompt = _format_cart_prompt(f_title, false)

	if _active_boats.has(fid):
		if fid in skip_fleet_ids:
			_despawn_boat(fid)
		else:
			var b_rec: Dictionary = _active_boats[fid] as Dictionary
			b_rec["disrupted"] = false
			b_rec["moving"] = true
			var boat_node: Node2D = b_rec.get("actor", null) as Node2D
			if boat_node != null and is_instance_valid(boat_node):
				boat_node.call(&"set_disrupted", false)
				boat_node.call(&"set_moving", true)

	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"chest")

	var fleet_label: String = str(res.get("fleet_name", String(fid))).replace("\u2013", "-")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(
			"%s berhasil diselamatkan! Jalur niaga kembali aman (+%d Emas%s)." % [fleet_label, reward_gold, item_text]
		)
	return true


# ==============================================================================
# B. PEDDLER KELILING `Musafir Kelana` BERANSEL `peddler_pack`
# ==============================================================================

func _is_peddler_night_hours(world_hour: float) -> bool:
	var h: float = fposmod(world_hour, 24.0)
	return h >= PEDDLER_NIGHT_START or h < PEDDLER_NIGHT_END


func _update_roving_peddler(player_pos: Vector2, gs: GameStateStore) -> void:
	if gs == null or _ysort_parent == null or not is_instance_valid(_ysort_parent):
		return
	if _is_peddler_night_hours(gs.world_hour):
		_despawn_roving_peddler()
		return

	_ensure_peddler_crossroads()
	if _peddler_crossroads.is_empty():
		_despawn_roving_peddler()
		return

	var active_slot: int = posmod(gs.world_day, _peddler_crossroads.size())
	var spot_pos: Vector2 = _peddler_crossroads[active_slot]
	var dist: float = player_pos.distance_to(spot_pos)

	if _roving_peddler != null and is_instance_valid(_roving_peddler):
		if _roving_peddler_slot != active_slot or _roving_peddler_day != gs.world_day or dist > DESPAWN_RADIUS:
			_despawn_roving_peddler()
			if dist > SPAWN_RADIUS:
				return
		else:
			return

	if dist <= SPAWN_RADIUS:
		_spawn_roving_peddler(spot_pos, active_slot, gs)


func _spawn_roving_peddler(world_pos: Vector2, slot_idx: int, gs: GameStateStore) -> void:
	_despawn_roving_peddler()
	if _ysort_parent == null or not is_instance_valid(_ysort_parent):
		return
	var peddler: NpcActor = NPC_SCENE.instantiate() as NpcActor
	if peddler == null:
		return

	var shop_cfg: Dictionary = _resolve_nearest_peddler_shop(world_pos)
	var peddler_title: String = "Musafir Kelana"
	if gs != null:
		gs.flags["met_" + peddler_title] = true

	peddler.name = "MusafirKelana"
	peddler.v2_outfit_key_override = "MusafirKelana"
	peddler.npc_name_key = peddler_title
	peddler.rig_skin = "pengelana_v7"
	peddler.carry_prop_override = &"peddler_pack"
	peddler.set_meta("carry_prop_kind", &"peddler_pack")
	peddler.facing_dir = "down"
	peddler.wander_radius = 12.0
	peddler.dialogue = null
	peddler.shop_id = shop_cfg["shop_id"] as StringName
	peddler.shop_title_key = str(shop_cfg["title_key"])
	peddler.shop_item_ids = (shop_cfg["item_ids"] as Array[StringName]).duplicate()
	peddler.position = world_pos

	_ysort_parent.add_child(peddler)
	if peddler.name_label != null:
		peddler.name_label.text = peddler_title
	if peddler.interactable != null:
		peddler.interactable.dynamic_prompt = "[E] Toko · %s" % peddler_title
		if not peddler.interactable.interacted.is_connected(_on_roving_peddler_interacted):
			peddler.interactable.interacted.connect(_on_roving_peddler_interacted)

	_roving_peddler = peddler
	_roving_peddler_slot = slot_idx
	_roving_peddler_day = gs.world_day if gs != null else 1
	_peddler_last_pos = world_pos


func _on_roving_peddler_interacted(_by: Node) -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"ui_open")


func _despawn_roving_peddler() -> void:
	if _roving_peddler != null and is_instance_valid(_roving_peddler):
		var p: Node = _roving_peddler.get_parent()
		if p != null:
			p.remove_child(_roving_peddler)
		_roving_peddler.queue_free()
	_roving_peddler = null
	_roving_peddler_slot = -1
	_roving_peddler_day = -1
	_peddler_last_pos = Vector2.INF


func _resolve_nearest_peddler_shop(world_pos: Vector2) -> Dictionary:
	var catalog_hubs: Array[Dictionary] = [
		{
			"region_id": &"meadow",
			"shop_id": &"meadow_shop",
			"title_key": "ui_shop_meadow",
			"item_ids": [&"potion", &"hi_potion", &"ether", &"honey", &"bread_mila"] as Array[StringName],
		},
		{
			"region_id": &"desa_pertanian",
			"shop_id": &"desa_pertanian_shop",
			"title_key": "ui_shop_desa_pertanian",
			"item_ids": [&"wheat_sack", &"carrot", &"cabbage", &"bread_mila", &"potion"] as Array[StringName],
		},
		{
			"region_id": &"desa_rempah",
			"shop_id": &"desa_rempah_shop",
			"title_key": "ui_shop_desa_rempah",
			"item_ids": [&"herb", &"potion", &"antidote", &"ether", &"honey"] as Array[StringName],
		},
		{
			"region_id": &"desa_ternak",
			"shop_id": &"desa_ternak_shop",
			"title_key": "ui_shop_desa_ternak",
			"item_ids": [&"wool_fleece", &"pelt", &"bread_mila", &"hi_potion"] as Array[StringName],
		},
		{
			"region_id": &"desa_pesisir",
			"shop_id": &"desa_pesisir_shop",
			"title_key": "ui_shop_desa_pesisir",
			"item_ids": [&"sea_salt", &"grilled_fish", &"fish", &"antidote"] as Array[StringName],
		},
		{
			"region_id": &"ibu_kota",
			"shop_id": &"capital_market",
			"title_key": "ui_shop_capital",
			"item_ids": [&"hi_potion", &"ether", &"nails", &"ore", &"wool_fleece", &"wheat_sack"] as Array[StringName],
		},
	]
	var best_cfg: Dictionary = catalog_hubs[0]
	var best_d2: float = INF
	for hub: Dictionary in catalog_hubs:
		var rid: StringName = hub["region_id"] as StringName
		if not WorldLayout.REGIONS.has(rid):
			continue
		var rect: Rect2i = WorldLayout.get_rect(rid)
		var center: Vector2 = Vector2(rect.position) + Vector2(rect.size) * 0.5
		var d2: float = world_pos.distance_squared_to(center)
		if d2 < best_d2:
			best_d2 = d2
			best_cfg = hub
	return best_cfg


func _ensure_peddler_crossroads() -> void:
	if _peddler_crossroads_ready:
		return
	_peddler_crossroads_ready = true
	_peddler_crossroads.clear()

	var road_map: Dictionary = {}
	for entry: Dictionary in ContinentGeography.roads():
		var rid: String = str(entry.get("id", ""))
		var pts_v: Variant = entry.get("points", PackedVector2Array())
		if not rid.is_empty() and pts_v is PackedVector2Array:
			var pts: PackedVector2Array = pts_v as PackedVector2Array
			if pts.size() >= 2:
				road_map[rid] = pts

	# 1) Simpang Rempah - Jalan Raya Lama (pertemuan polilin `new-central` & `gate-road`)
	_try_append_junction_point(
		_pick_junction_between_roads(
			road_map.get("gate-road", PackedVector2Array()) as PackedVector2Array,
			road_map.get("new-central", PackedVector2Array()) as PackedVector2Array
		)
	)
	# 2) Simpang Barat - Lumbung Barat & Poros Danau (`new-west` / `road-lake`)
	_try_append_junction_point(
		_pick_junction_between_roads(
			road_map.get("new-west", PackedVector2Array()) as PackedVector2Array,
			road_map.get("road-lake", PackedVector2Array()) as PackedVector2Array
		)
	)
	# 3) Pos Persinggahan Koridor Timur (`capital`, antara Kota Lumina & Ibu Kota)
	_try_append_junction_point(
		_pick_safe_midpoint_on_road(road_map.get("capital", PackedVector2Array()) as PackedVector2Array, 0.50)
	)
	# 4) Simpang Padang Ternak - Pesisir Timur (`new-east` & `new-coast`)
	_try_append_junction_point(
		_pick_junction_between_roads(
			road_map.get("new-east", PackedVector2Array()) as PackedVector2Array,
			road_map.get("new-coast", PackedVector2Array()) as PackedVector2Array
		)
	)

	# Cadangan deterministik dari seluruh polilin jalan raya bila kurang dari 4 titik
	if _peddler_crossroads.size() < 4:
		for entry2: Dictionary in ContinentGeography.roads():
			if _peddler_crossroads.size() >= 4:
				break
			var pts2: PackedVector2Array = entry2.get("points", PackedVector2Array()) as PackedVector2Array
			if pts2.size() < 4:
				continue
			var cand_pt: Vector2 = _pick_safe_midpoint_on_road(pts2, 0.50)
			_try_append_junction_point(cand_pt)


func _try_append_junction_point(pt: Vector2) -> void:
	if pt == Vector2.ZERO or _peddler_crossroads.size() >= 4:
		return
	if not _is_safe_wild_road_point(pt):
		return
	for existing: Vector2 in _peddler_crossroads:
		if existing.distance_squared_to(pt) < 900.0 * 900.0:
			return
	_peddler_crossroads.append(pt)


func _pick_junction_between_roads(primary: PackedVector2Array, secondary: PackedVector2Array) -> Vector2:
	if primary.is_empty() and secondary.is_empty():
		return Vector2.ZERO
	if primary.is_empty():
		return _pick_safe_midpoint_on_road(secondary, 0.50)
	if secondary.is_empty():
		return _pick_safe_midpoint_on_road(primary, 0.50)

	var sec_head: Vector2 = secondary[0]
	var sec_tail: Vector2 = secondary[secondary.size() - 1]
	var idx_head: int = _nearest_poly_index(primary, sec_head)
	var idx_tail: int = _nearest_poly_index(primary, sec_tail)
	var anchor_idx: int = idx_head
	if primary[idx_tail].distance_squared_to(sec_tail) < primary[idx_head].distance_squared_to(sec_head):
		anchor_idx = idx_tail

	var from_primary: Vector2 = _scan_polyline_for_safe_point(primary, anchor_idx)
	if from_primary != Vector2.ZERO:
		return from_primary
	var sec_anchor: int = 0 if anchor_idx == idx_head else (secondary.size() - 1)
	return _scan_polyline_for_safe_point(secondary, sec_anchor)


func _pick_safe_midpoint_on_road(poly: PackedVector2Array, ratio: float) -> Vector2:
	if poly.is_empty():
		return Vector2.ZERO
	var start_idx: int = clampi(roundi(float(poly.size() - 1) * ratio), 0, poly.size() - 1)
	return _scan_polyline_for_safe_point(poly, start_idx)


func _nearest_poly_index(poly: PackedVector2Array, target: Vector2) -> int:
	var best_idx: int = 0
	var best_d2: float = INF
	for i: int in range(poly.size()):
		var d2: float = poly[i].distance_squared_to(target)
		if d2 < best_d2:
			best_d2 = d2
			best_idx = i
	return best_idx


func _scan_polyline_for_safe_point(poly: PackedVector2Array, center_idx: int) -> Vector2:
	if poly.is_empty():
		return Vector2.ZERO
	var n: int = poly.size()
	for radius: int in range(n):
		var i_fwd: int = center_idx + radius
		if i_fwd >= 0 and i_fwd < n:
			var cand_f: Vector2 = _nudge_to_safe_road_shoulder(poly, i_fwd)
			if cand_f != Vector2.ZERO:
				return cand_f
		if radius > 0:
			var i_bwd: int = center_idx - radius
			if i_bwd >= 0 and i_bwd < n:
				var cand_b: Vector2 = _nudge_to_safe_road_shoulder(poly, i_bwd)
				if cand_b != Vector2.ZERO:
					return cand_b
	return Vector2.ZERO


func _nudge_to_safe_road_shoulder(poly: PackedVector2Array, idx: int) -> Vector2:
	var base_pt: Vector2 = poly[idx]
	if not _is_safe_wild_road_point(base_pt):
		return Vector2.ZERO
	var prev_pt: Vector2 = poly[maxi(0, idx - 1)]
	var next_pt: Vector2 = poly[mini(poly.size() - 1, idx + 1)]
	var tangent: Vector2 = next_pt - prev_pt
	if tangent.length_squared() > 0.01:
		var normal: Vector2 = Vector2(-tangent.y, tangent.x).normalized()
		for side_sign: float in [1.0, -1.0]:
			var shoulder: Vector2 = base_pt + normal * (10.0 * side_sign)
			if ContinentGeography.road_at(shoulder) and _is_safe_wild_road_point(shoulder):
				return shoulder
	return base_pt


func _is_safe_wild_road_point(pt: Vector2) -> bool:
	if not ContinentGeography.is_land(pt) or ContinentGeography.water_at(pt):
		return false
	for probe_dir: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var probe: Vector2 = pt + probe_dir * PEDDLER_WATER_CLEARANCE
		if not ContinentGeography.is_land(probe) or ContinentGeography.water_at(probe):
			return false
	for reg_key: Variant in WorldLayout.REGIONS.keys():
		var reg_info: Dictionary = WorldLayout.REGIONS[reg_key] as Dictionary
		var rect_i: Rect2i = reg_info.get("rect", Rect2i()) as Rect2i
		if Rect2(rect_i).grow(PEDDLER_REGION_MARGIN).has_point(pt):
			return false
	return true


# ==============================================================================
# HELPER UMUM LALU LINTAS & INTERAKSI GEROBAK
# ==============================================================================

func _should_cart_yield_to_player(cart_pos: Vector2, cart_dir: Vector2, player_pos: Vector2) -> bool:
	var to_player: Vector2 = player_pos - cart_pos
	var dist_sq: float = to_player.length_squared()
	if dist_sq > CART_YIELD_RADIUS * CART_YIELD_RADIUS:
		return false
	if dist_sq < 16.0 * 16.0:
		return true
	var dist: float = sqrt(dist_sq)
	var fwd: Vector2 = cart_dir.normalized() if cart_dir != Vector2.ZERO else Vector2.DOWN
	return fwd.dot(to_player / dist) >= CART_YIELD_FRONT_DOT


func _compute_boat_bridge_alpha(world_pos: Vector2) -> float:
	var min_d2: float = INF
	for b_center: Vector2 in MACRO_BRIDGE_CENTERS:
		var d2: float = world_pos.distance_squared_to(b_center)
		if d2 < min_d2:
			min_d2 = d2
	if min_d2 >= BRIDGE_UNDERPASS_OUTER_RADIUS * BRIDGE_UNDERPASS_OUTER_RADIUS:
		return 1.0
	var dist: float = sqrt(min_d2)
	if dist <= BRIDGE_UNDERPASS_INNER_RADIUS:
		return BRIDGE_UNDERPASS_MIN_ALPHA
	var t: float = clampf(
		(dist - BRIDGE_UNDERPASS_INNER_RADIUS) / maxf(1.0, BRIDGE_UNDERPASS_OUTER_RADIUS - BRIDGE_UNDERPASS_INNER_RADIUS),
		0.0,
		1.0
	)
	var smooth_t: float = t * t * (3.0 - 2.0 * t)
	return lerpf(BRIDGE_UNDERPASS_MIN_ALPHA, 1.0, smooth_t)


func _on_traffic_cart_interacted(_by: Node, fid: StringName) -> void:
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return
	if CaravanModal.ref != null and CaravanModal.ref.is_open():
		return

	var gs: GameStateStore = _last_gs if _last_gs != null else GameStateStore.ref
	if _is_fleet_currently_disrupted(fid, gs):
		if _count_alive_ambush_guards(fid) > 0:
			if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
				AudioService.ref.play_sfx_id(&"ui_click")
			if EventsBus.ref != null:
				EventsBus.ref.notification_requested.emit("Kalahkan pencegat di sekitar kafilah lebih dulu!")
			return
		if _complete_caravan_rescue(fid, gs):
			return

	var cart_pos: Vector2 = Vector2.ZERO
	var fleet_title: String = tr("npc_kafilah_name")
	if _active_carts.has(fid):
		var rec: Dictionary = _active_carts[fid] as Dictionary
		fleet_title = str(rec.get("fleet_name", fleet_title))
		var cart_node: Node2D = rec.get("actor", null) as Node2D
		if cart_node != null and is_instance_valid(cart_node):
			cart_pos = cart_node.global_position
	var stop_id: StringName = _resolve_nearest_stop_for_pos(cart_pos)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"ui_open")
	if CaravanModal.ref != null and CaravanModal.ref.has_method(&"open_for_origin"):
		CaravanModal.ref.call(&"open_for_origin", stop_id, fleet_title)
	elif EventsBus.ref != null:
		EventsBus.ref.caravan_requested.emit(stop_id, fleet_title)


func _resolve_nearest_stop_for_pos(world_pos: Vector2) -> StringName:
	var by_reg: StringName = WorldLayout.region_at(world_pos)
	if by_reg != &"" and not CaravanDatabase.get_stop(by_reg).is_empty():
		return by_reg
	var best_id: StringName = &"road"
	var best_d2: float = INF
	for st: Dictionary in CaravanDatabase.STOPS:
		var sid: StringName = st.get("id", &"") as StringName
		if sid == &"" or not WorldLayout.REGIONS.has(sid):
			continue
		var reg: Dictionary = WorldLayout.get_region(sid)
		var rect: Rect2i = reg.get("rect", Rect2i()) as Rect2i
		var spawn_local: Vector2 = reg.get("spawn_default", Vector2(rect.size) * 0.5) as Vector2
		var stop_world: Vector2 = Vector2(rect.position) + spawn_local
		var d2: float = world_pos.distance_squared_to(stop_world)
		if d2 < best_d2:
			best_d2 = d2
			best_id = sid
	return best_id


func _extract_fleet_list(raw: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if raw is Array:
		var arr: Array = raw as Array
		for item: Variant in arr:
			if item is Dictionary:
				out.append(item as Dictionary)
	elif raw is Dictionary:
		var dict: Dictionary = raw as Dictionary
		for key: Variant in dict.keys():
			var val: Variant = dict[key]
			if val is Dictionary:
				var copy: Dictionary = (val as Dictionary).duplicate()
				if not copy.has("fleet_id") and not copy.has("id"):
					copy["fleet_id"] = StringName(str(key))
				out.append(copy)
	return out


func _read_fleet_id(st: Dictionary) -> StringName:
	if st.has("fleet_id"):
		return StringName(str(st["fleet_id"]))
	if st.has("id"):
		return StringName(str(st["id"]))
	return &""


func _read_vec2(st: Dictionary, primary_key: StringName, fallback_key: StringName, fallback: Vector2) -> Vector2:
	var p_key: String = String(primary_key)
	var f_key: String = String(fallback_key)
	if st.has(p_key) and st[p_key] is Vector2:
		return st[p_key] as Vector2
	if st.has(primary_key) and st[primary_key] is Vector2:
		return st[primary_key] as Vector2
	if st.has(f_key) and st[f_key] is Vector2:
		return st[f_key] as Vector2
	if st.has(fallback_key) and st[fallback_key] is Vector2:
		return st[fallback_key] as Vector2
	return fallback


func _read_dir(st: Dictionary) -> Vector2:
	var dir: Vector2 = _read_vec2(st, &"dir", &"facing", Vector2.DOWN)
	if dir == Vector2.ZERO:
		dir = _read_vec2(st, &"direction", &"heading", Vector2.DOWN)
	return dir.normalized() if dir != Vector2.ZERO else Vector2.DOWN


func _is_boat_fleet(st: Dictionary) -> bool:
	if bool(st.get("is_boat", false)):
		return true
	var mode_str: String = str(st.get("mode", st.get("transport_mode", st.get("kind", st.get("vehicle", ""))))).to_lower()
	return (
		mode_str.contains("boat")
		or mode_str.contains("water")
		or mode_str.contains("ship")
		or mode_str.contains("perahu")
		or mode_str.contains("tongkang")
		or mode_str.contains("sekoci")
	)


func _is_fleet_disrupted(fid: StringName, st: Dictionary, economy_sim: Object) -> bool:
	if bool(st.get("disrupted", st.get("is_disrupted", false))):
		return true
	var status_str: String = str(st.get("status", "")).to_lower()
	if status_str == "disrupted":
		return true
	if economy_sim != null and economy_sim.has_method(&"is_fleet_disrupted"):
		return bool(economy_sim.call(&"is_fleet_disrupted", fid))
	return false


func _is_fleet_moving(st: Dictionary) -> bool:
	if st.has("is_moving"):
		return bool(st["is_moving"])
	if st.has("moving"):
		return bool(st["moving"])
	if st.has("walking"):
		return bool(st["walking"])
	var wait_t: float = float(st.get("wait_timer", st.get("pause_timer", 0.0)))
	if wait_t > 0.0:
		return false
	var status_str: String = str(st.get("status", "moving")).to_lower()
	return not (status_str in ["parked", "docked", "waiting", "idle", "disrupted", "stopped"])


func _resolve_cart_kind(st: Dictionary) -> String:
	var raw: String = str(st.get("cart", st.get("cart_kind", st.get("cart_type", st.get("vehicle", "cart_open"))))).to_lower()
	if raw == "cart_covered" or raw.contains("covered"):
		return "cart_covered"
	return "cart_open"


func _resolve_cargo_type(st: Dictionary) -> StringName:
	var raw_val: Variant = st.get("cargo_type", st.get("cargo_visual", st.get("cargo", &"")))
	var raw_name: StringName = StringName(str(raw_val).to_lower())
	if raw_name == &"" or raw_name == &"none":
		return &""
	if HorseCart.CARGO_TEXTURES.has(raw_name):
		return raw_name
	match raw_name:
		&"wheat", &"wheat_sack", &"gandum", &"herb", &"herbs":
			return &"grain"
		&"timber", &"log", &"logs", &"kayu":
			return &"wood"
		&"fish", &"sea_salt", &"grilled_fish", &"ikan", &"garam":
			return &"fish_salt"
		&"ore", &"nails", &"wool_fleece", &"pelt", &"crate", &"goods", &"supplies":
			return &"crates"
		_:
			return &""


func _read_driver_skin(st: Dictionary) -> String:
	return str(st.get("driver", st.get("driver_skin", "")))


func _resolve_safe_driver_skin(raw_driver: String) -> String:
	if raw_driver.is_empty() or _is_low_visual_quality():
		return ""
	var mapped: String = raw_driver
	match raw_driver:
		"npc_mc_merchant", "merchant_stout_v7", "farmer_v7", "pengelana_v7", "outlander_m_v7", "village_folk_m_v7", "city_citizen_m_v7":
			mapped = "villager_male"
		"npc_mc_guard_spear", "knight_v7_2", "village_guard_v7", "brute_knight_v7", "mercenary_capt_v7":
			mapped = "courier"
		"outlander_f_v7", "village_folk_f_v7", "city_citizen_f_v7", "village_matron_v7":
			mapped = "villager_female"
	if mapped == "mc":
		return "mc"
	if _rig_skin_exists_cache.has(mapped):
		return mapped if (_rig_skin_exists_cache[mapped] as bool) else ""
	var rig_json_path: String = "res://assets/rig/%s/rig.json" % mapped
	var exists: bool = ResourceLoader.exists(rig_json_path)
	_rig_skin_exists_cache[mapped] = exists
	return mapped if exists else ""


static func _sort_candidate_by_dist(a: Dictionary, b: Dictionary) -> bool:
	return float(a.get("dist", 0.0)) < float(b.get("dist", 0.0))

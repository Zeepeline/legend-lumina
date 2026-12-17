class_name DartoFenceDriver
extends RefCounted
## Pilot perilaku: Pak Darto memperbaiki pagar utara ladang yang patah.
## Rutinitas (jadwal + kebutuhan NpcLife) tetap bawaan. Driver hanya mengambil alih gerak saat
## FenceRepairPlan memilih tindakan nyata: memperbaiki, menemui Pak Besi, atau minta tolong warga.
## Hujan: tidak mengambil alih (Darto berteduh lewat sistem biasa), rencana disimpan lalu dilanjutkan.
## Status pagar/paku/kemajuan disimpan di GameStateStore.flags supaya ikut tersimpan.

const FLAG_FIXED: String = "darto_fence_fixed"
const FLAG_NAILS: String = "darto_fence_nails"
const FLAG_PROGRESS: String = "darto_fence_progress"
const NAILS_ITEM: StringName = &"nails"
const FENCE_NODES: Array[String] = ["YSorted/FarmFenceWM_NH_2", "YSorted/FarmFenceWM_NH_3"]
## Titip berdiri Darto saat memalu (sisi ladang, menghadap ke atas), koordinat lokal peta desa.
const REPAIR_SPOT: Vector2 = Vector2(654, 614)
const FENCE_CENTER: Vector2 = Vector2(654, 596)
const NOTICE_RADIUS: float = 170.0
const REPAIR_SECONDS: float = 18.0
const TALK_SECONDS: float = 2.4
const WALK_TIMEOUT: float = 120.0
const DECIDE_EVERY: float = 1.5
const DAY_START: float = 6.0
const DAY_END: float = 19.5
const HAMMER_TAP_INTERVAL: float = 1.35
const HAMMER_HEAR_RADIUS: float = 220.0
const HELPER_IDS: Array[String] = ["Lina", "BuSari"]

var npc_ref: WeakRef
var map_root_ref: WeakRef
var plan: FenceRepairPlan = FenceRepairPlan.new()
var noticed: bool = false
var errand: NpcErrand = null
var clock: float = 0.0
## Penghitung untuk tes: berapa kali paku diterima dari tiap sumber.
var nails_received: Dictionary = {}

var _phase: String = "" # "" | "walk" | "talk" | "work"
var _phase_time: float = 0.0
var _decide_in: float = 0.0
var _last_goal: Vector2 = Vector2(INF, INF)
var _was_overriding: bool = false
var _rain_paused: bool = false
var _tap_in: float = 0.35


func _init(npc: NpcActor, map_root: Node2D) -> void:
	npc_ref = weakref(npc)
	map_root_ref = weakref(map_root)
	apply_fence_visual()


# ---------- status tersimpan ----------

static func _flags() -> Dictionary:
	return GameStateStore.ref.flags if GameStateStore.ref != null else {}


func is_fixed() -> bool:
	return bool(_flags().get(FLAG_FIXED, false))


func has_nails() -> bool:
	return int(_flags().get(FLAG_NAILS, 0)) > 0


func progress() -> float:
	return float(_flags().get(FLAG_PROGRESS, 0.0))


func _set_nails(n: int) -> void:
	if GameStateStore.ref != null:
		GameStateStore.ref.flags[FLAG_NAILS] = clampi(n, 0, 1)


func is_active() -> bool:
	return not is_fixed() and noticed and plan.act != FenceRepairPlan.Act.NONE and plan.act != FenceRepairPlan.Act.WAIT_HELPER


func activity_text() -> String:
	match plan.act:
		FenceRepairPlan.Act.REPAIR:
			return "Memperbaiki pagar utara ladang"
		FenceRepairPlan.Act.FETCH_BESI:
			return "Menemui Pak Besi untuk minta paku"
		FenceRepairPlan.Act.ASK_HELPER:
			return "Minta tolong diambilkan paku"
	return ""


# ---------- pagar di peta ----------

func apply_fence_visual() -> void:
	var root: Node2D = map_root_ref.get_ref() as Node2D
	if root == null:
		return
	var p: float = 1.0 if is_fixed() else progress()
	for i: int in FENCE_NODES.size():
		var body: Node2D = root.get_node_or_null(FENCE_NODES[i]) as Node2D
		if body == null:
			continue
		var whole: bool = p >= (0.5 if i == 0 else 1.0)
		var spr: Sprite2D = body.get_node_or_null("Sprite2D") as Sprite2D
		if spr != null:
			spr.rotation = 0.0 if whole else (0.42 if i == 0 else -0.36)
			spr.position = Vector2.ZERO if whole else Vector2(0.0, 5.0)
			spr.modulate = Color.WHITE if whole else Color(0.82, 0.78, 0.74)
		var col: CollisionShape2D = body.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if col != null:
			col.set_deferred(&"disabled", not whole)


# ---------- pemain membawa paku ----------

## Dipanggil dari NpcActor._on_interacted. true = interaksi dipakai untuk serah-terima paku.
func try_accept_player_nails() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or is_fixed() or has_nails() or gs.get_item_count(NAILS_ITEM) <= 0:
		return false
	if not gs.remove_item(NAILS_ITEM, 1):
		return false
	receive_nails("arka")
	var npc: NpcActor = npc_ref.get_ref() as NpcActor
	if npc != null:
		npc.show_compact_emote(&"heart", 2.2)
		npc._show_ambient_text(npc.tr("darto_fence_thanks"), &"heart")
		npc.hold_for_exchange(null, 1.4, "receive")
	return true


func receive_nails(source: String) -> void:
	if is_fixed() or has_nails():
		return
	nails_received[source] = int(nails_received.get(source, 0)) + 1
	_set_nails(1)
	noticed = true
	# Titipan yang masih jalan tidak perlu lagi: hentikan supaya paku tidak dobel.
	if errand != null and errand.is_active() and source != "helper":
		var helper: NpcActor = _find_npc(plan.helper_id)
		errand.cancel(helper)
	errand = null
	_decide(true)


# ---------- otak ----------

func _context(npc: NpcActor) -> Dictionary:
	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	var helpers: Array = []
	for hid: String in HELPER_IDS:
		var h: NpcActor = _find_npc(hid)
		helpers.append({"id": hid, "available": _available(h), "dist": npc.global_position.distance_to(h.global_position) if h != null else 9999.0})
	var besi: NpcActor = _find_npc("PakBesi")
	return {
		"has_nails": has_nails(), "hour": hour, "now": clock,
		"raining": npc._is_raining,
		"wetness": WeatherOverlay.ref.get_wetness() if WeatherOverlay.ref != null else 0.0,
		"helpers": helpers,
		"besi": {"available": _available(besi), "dist": npc.global_position.distance_to(besi.global_position) if besi != null else 9999.0},
	}


func _available(h: NpcActor) -> bool:
	if h == null or not is_instance_valid(h) or not h.visible or h._is_talking:
		return false
	if h._life_state == NpcActor.LifeState.INSIDE:
		return false
	if h.behavior_override != null:
		return false
	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	return hour >= DAY_START and hour < DAY_END - 1.0


func _decide(changed: bool) -> void:
	var npc: NpcActor = npc_ref.get_ref() as NpcActor
	if npc == null:
		return
	if plan.decide(_context(npc), changed):
		_start_phase("walk" if plan.act != FenceRepairPlan.Act.NONE else "")


func _start_phase(p: String) -> void:
	_phase = p
	_phase_time = 0.0
	if p == "work":
		_tap_in = 0.25
	_last_goal = Vector2(INF, INF)
	var npc: NpcActor = npc_ref.get_ref() as NpcActor
	if npc != null:
		npc._reset_goal_tracking()


func _find_npc(id: String) -> NpcActor:
	var root: Node2D = map_root_ref.get_ref() as Node2D
	if root == null or id.is_empty():
		return null
	return root.get_node_or_null("YSorted/" + id) as NpcActor


## Dipanggil tiap physics frame dari NpcActor. true = driver mengambil alih gerak frame ini.
func tick_override(npc: NpcActor, delta: float) -> bool:
	if not is_finite(delta) or delta <= 0.0:
		return false
	if npc == null or not is_instance_valid(npc):
		return false
	clock += delta
	if is_fixed():
		npc.behavior_override = null
		return false
	var root: Node2D = map_root_ref.get_ref() as Node2D
	if root == null:
		return false
	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	if hour < DAY_START or hour >= DAY_END:
		if plan.act == FenceRepairPlan.Act.FETCH_BESI or plan.act == FenceRepairPlan.Act.ASK_HELPER:
			plan.finish()
		return _release(npc)
	if not noticed:
		if npc.global_position.distance_to(root.global_position + FENCE_CENTER) <= NOTICE_RADIUS and not npc._is_raining:
			noticed = true
			npc.show_compact_emote(&"alert", 2.0)
			npc._face_vector(root.global_position + FENCE_CENTER - npc.global_position, false)
			npc.hold_for_exchange(null, 1.6, "point")
			_decide_in = 1.6
		return false
	if npc._is_raining:
		# Berteduh lewat perilaku hujan biasa; langkah yang sedang dikerjakan disimpan.
		if not _rain_paused:
			_rain_paused = true
			npc.show_compact_emote(&"rain", 1.8)
		return _release(npc)
	if _rain_paused:
		_rain_paused = false
		_start_phase("walk" if plan.act != FenceRepairPlan.Act.NONE else "")
	_decide_in -= delta
	if _decide_in <= 0.0:
		_decide_in = DECIDE_EVERY
		_decide(false)
	match plan.act:
		FenceRepairPlan.Act.REPAIR:
			return _tick_repair(npc, root, delta)
		FenceRepairPlan.Act.FETCH_BESI:
			return _tick_visit(npc, _find_npc("PakBesi"), delta)
		FenceRepairPlan.Act.ASK_HELPER:
			return _tick_visit(npc, _find_npc(plan.helper_id), delta)
	return _release(npc)


func _release(npc: NpcActor) -> bool:
	if _was_overriding:
		_was_overriding = false
		npc._reset_goal_tracking()
	return false


func _take(npc: NpcActor) -> void:
	if not _was_overriding:
		_was_overriding = true
		npc._reset_goal_tracking()
	if npc._life_state != NpcActor.LifeState.NONE:
		npc._life_stop()


func _walk(npc: NpcActor, goal: Vector2, delta: float) -> bool:
	if goal.distance_to(_last_goal) > 24.0:
		_last_goal = goal
		npc._reset_goal_tracking()
	_phase_time += delta
	return npc._walk_to(goal, delta)


func _tick_repair(npc: NpcActor, root: Node2D, delta: float) -> bool:
	_take(npc)
	var spot: Vector2 = root.global_position + REPAIR_SPOT
	if _phase == "walk":
		if npc.global_position.distance_to(spot) <= 8.0 or _walk(npc, spot, delta):
			_start_phase("work")
		elif _phase_time > WALK_TIMEOUT:
			# Tak bisa mencapai titik: perbaiki dari posisi terdekat yang bisa dicapai.
			_start_phase("work")
		return true
	npc.velocity = Vector2.ZERO
	npc.facing_dir = "up"
	npc._play_pose_or_idle("repair", "up")
	_tap_in -= delta
	if _tap_in <= 0.0:
		_tap_in = HAMMER_TAP_INTERVAL
		_play_hammer_tap(npc)
	var before: float = progress()
	var p: float = minf(1.0, before + delta / REPAIR_SECONDS)
	if GameStateStore.ref != null:
		GameStateStore.ref.flags[FLAG_PROGRESS] = p
	if (before < 0.5) != (p < 0.5):
		apply_fence_visual()
	if p >= 1.0:
		if GameStateStore.ref != null:
			GameStateStore.ref.flags[FLAG_FIXED] = true
		_set_nails(0)
		plan.finish()
		apply_fence_visual()
		npc.show_compact_emote(&"smile", 2.4)
		npc.hold_for_exchange(null, 1.8, "cheer")
		npc.behavior_override = null
		_release(npc)
	return true


func _play_hammer_tap(npc: NpcActor) -> void:
	if AudioServer.get_driver_name() == "Dummy" or AudioService.ref == null:
		return
	var pl: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
	if pl != null and is_instance_valid(pl) and pl.global_position.distance_to(npc.global_position) > HAMMER_HEAR_RADIUS:
		return
	AudioService.ref.play_sfx_id(&"step_wood", &"SFX", -7.5)


## Menemui Pak Besi (minta paku) atau penolong (titip paku).
func _tick_visit(npc: NpcActor, other: NpcActor, delta: float) -> bool:
	if other == null:
		plan.fail(clock)
		return _release(npc)
	_take(npc)
	if _phase == "walk":
		var goal: Vector2 = other.global_position + Vector2(0.0, 14.0)
		if npc.global_position.distance_to(other.global_position) <= 30.0 or _walk(npc, goal, delta):
			_start_phase("talk")
			npc.velocity = Vector2.ZERO
			npc._face_vector(other.global_position - npc.global_position, false)
			other.hold_for_exchange(npc, TALK_SECONDS, "give" if plan.act == FenceRepairPlan.Act.FETCH_BESI else "nod")
			npc.show_compact_emote(&"idea", 1.8)
		elif _phase_time > WALK_TIMEOUT:
			plan.fail(clock)
			_start_phase("")
			return _release(npc)
		return true
	npc.velocity = Vector2.ZERO
	npc._play_pose_or_idle("talk_gesture", npc.facing_dir)
	_phase_time += delta
	if _phase_time < TALK_SECONDS:
		return true
	if plan.act == FenceRepairPlan.Act.FETCH_BESI:
		nails_received["besi"] = int(nails_received.get("besi", 0)) + 1
		_set_nails(1)
		npc.show_compact_emote(&"smile", 1.6)
		_decide(true)
		return true
	# Titip ke penolong, lalu kembali ke rutinitas sambil menunggu.
	var besi: NpcActor = _find_npc("PakBesi")
	if besi == null:
		plan.fail(clock)
		return _release(npc)
	errand = NpcErrand.new(besi, npc, _on_errand_done, _on_errand_failed)
	other.behavior_override = errand
	other.show_compact_emote(&"wave", 1.6)
	plan.act = FenceRepairPlan.Act.WAIT_HELPER
	_start_phase("")
	return _release(npc)


func _on_errand_done(_helper: NpcActor, _receiver: NpcActor) -> void:
	errand = null
	if is_fixed() or has_nails():
		return
	receive_nails("helper")
	var npc: NpcActor = npc_ref.get_ref() as NpcActor
	if npc != null:
		npc.show_compact_emote(&"heart", 1.8)


func _on_errand_failed(_helper: NpcActor) -> void:
	errand = null
	if plan.act == FenceRepairPlan.Act.WAIT_HELPER:
		plan.fail(clock)

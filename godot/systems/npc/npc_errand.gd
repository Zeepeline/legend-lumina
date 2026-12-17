class_name NpcErrand
extends RefCounted
## Titipan sederhana untuk warga penolong: ambil barang dari satu NPC lalu antar ke NPC lain.
## Dipasang sebagai NpcActor.behavior_override. Saat hujan atau malam, titipan berhenti sementara
## (warga berteduh/pulang lewat jadwal biasanya) lalu dilanjutkan dari langkah yang sama.

const PAUSE_SECONDS: float = 2.2
const LEG_TIMEOUT: float = 120.0
const REACH: float = 30.0

var from_npc: WeakRef
var to_npc: WeakRef
var on_done: Callable
var on_fail: Callable
var leg: int = 0 # 0 = menuju pemberi, 1 = menuju penerima
var _pausing: float = 0.0
var _leg_time: float = 0.0
var _last_goal: Vector2 = Vector2(INF, INF)
var finished: bool = false


func _init(giver: NpcActor, receiver: NpcActor, done_cb: Callable, fail_cb: Callable) -> void:
	from_npc = weakref(giver)
	to_npc = weakref(receiver)
	on_done = done_cb
	on_fail = fail_cb


func is_active() -> bool:
	return not finished


func activity_text() -> String:
	return "Mengambil paku di bengkel Pak Besi" if leg == 0 else "Mengantar paku untuk Pak Darto"


func cancel(npc: NpcActor) -> void:
	finished = true
	if npc != null and npc.behavior_override == self:
		npc.behavior_override = null
		npc._reset_goal_tracking()


## true = errand mengambil alih gerak NPC frame ini.
func tick_override(npc: NpcActor, delta: float) -> bool:
	if finished or npc == null or not is_finite(delta) or delta < 0.0:
		return false
	var raw_hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	var hour: float = fposmod(raw_hour, 24.0) if is_finite(raw_hour) else 9.0
	if hour >= 20.0 or hour < 6.0:
		_fail(npc)
		return false
	if npc._is_raining:
		return false
	var target_npc: NpcActor = (from_npc.get_ref() if leg == 0 else to_npc.get_ref()) as NpcActor
	if target_npc == null or not target_npc.visible:
		_fail(npc)
		return false
	if npc._life_state != NpcActor.LifeState.NONE:
		npc._life_stop()
	if _pausing > 0.0:
		_pausing -= delta
		npc.velocity = Vector2.ZERO
		npc._face_vector(target_npc.global_position - npc.global_position, false)
		npc._play_pose_or_idle("give" if leg == 1 else "receive", npc.facing_dir)
		if _pausing <= 0.0:
			_finish_leg(npc, target_npc)
		return true
	_leg_time += delta
	if _leg_time > LEG_TIMEOUT:
		_fail(npc)
		return false
	var goal: Vector2 = target_npc.global_position + Vector2(0.0, 14.0)
	if goal.distance_to(_last_goal) > 24.0:
		_last_goal = goal
		npc._reset_goal_tracking()
	if npc.global_position.distance_to(target_npc.global_position) <= REACH or npc._walk_to(goal, delta):
		npc.velocity = Vector2.ZERO
		_pausing = PAUSE_SECONDS
		target_npc.hold_for_exchange(npc, PAUSE_SECONDS, "give" if leg == 0 else "receive")
	return true


func _finish_leg(npc: NpcActor, target_npc: NpcActor) -> void:
	if leg == 0:
		leg = 1
		_leg_time = 0.0
		_last_goal = Vector2(INF, INF)
		npc._reset_goal_tracking()
		npc.show_compact_emote(&"wave", 1.6)
		return
	finished = true
	if npc.behavior_override == self:
		npc.behavior_override = null
	npc._reset_goal_tracking()
	if on_done.is_valid():
		on_done.call(npc, target_npc)


func _fail(npc: NpcActor) -> void:
	if finished:
		return
	finished = true
	if npc.behavior_override == self:
		npc.behavior_override = null
	if on_fail.is_valid():
		on_fail.call(npc)

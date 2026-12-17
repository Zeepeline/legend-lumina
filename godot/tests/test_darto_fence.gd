extends SceneTree
## Pilot perilaku Pak Darto memperbaiki pagar utara ladang.
## Godot --headless --fixed-fps 60 --path godot --script res://tests/test_darto_fence.gd

const VILLAGE: String = "res://maps/village.tscn"
const Plan = preload("res://systems/npc/fence_repair_plan.gd")

var _passed: int = 0
var _failed: int = 0
var _map: Node2D = null
var _weather: WeatherOverlay = null


func _initialize() -> void:
	_run.call_deferred()


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", label)


func _run() -> void:
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	var gs: GameStateStore = GameStateStore.ref
	gs.is_indoor = false
	gs.is_dark_cave = false
	_weather = WeatherOverlay.new()
	root.add_child(_weather)
	_weather.set_weather(&"clear", true, true)
	_test_plan_scores()
	await _test_nails_on_hand()
	await _test_alternate_helper()
	await _test_direct_besi()
	await _test_player_delivery()
	await _test_rain_interrupt()
	await _test_routine_when_fixed()
	await _test_normal_entry()
	print("Test Darto Fence: %d lolos, %d gagal" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


# ---------- skor murni ----------

func _ctx(nails: bool, hour: float, helpers: Array, besi_av: bool, besi_d: float, rain: bool = false) -> Dictionary:
	return {"has_nails": nails, "hour": hour, "raining": rain, "wetness": 0.0, "now": 0.0, "helpers": helpers, "besi": {"available": besi_av, "dist": besi_d}}


func _test_plan_scores() -> void:
	var p: FenceRepairPlan = Plan.new()
	p.decide(_ctx(true, 9.0, [], true, 300.0))
	_check(p.act == FenceRepairPlan.Act.REPAIR, "punya paku -> langsung memperbaiki")
	p = Plan.new()
	p.decide(_ctx(false, 9.0, [{"id": "Lina", "available": true, "dist": 60.0}], true, 320.0))
	_check(p.act == FenceRepairPlan.Act.ASK_HELPER and p.helper_id == "Lina", "pagi, Lina dekat, hubungan dengan Besi renggang -> minta tolong Lina")
	p = Plan.new()
	p.decide(_ctx(false, 17.5, [{"id": "Lina", "available": true, "dist": 650.0}], true, 300.0, true))
	_check(p.act == FenceRepairPlan.Act.FETCH_BESI, "sore + hujan, Lina jauh -> gengsi kalah, temui Besi sendiri")
	p = Plan.new()
	p.decide(_ctx(false, 9.0, [{"id": "Lina", "available": false, "dist": 60.0}], true, 320.0))
	_check(p.act == FenceRepairPlan.Act.FETCH_BESI, "tak ada penolong -> temui Besi")
	var good: Dictionary = _ctx(false, 9.0, [{"id": "Lina", "available": true, "dist": 300.0}], true, 300.0)
	good["besi_relation"] = 0.9
	p = Plan.new()
	p.decide(good)
	_check(p.act == FenceRepairPlan.Act.FETCH_BESI, "kalau hubungan dengan Besi baik -> langsung ke Besi")
	# Stabil: pilihan dipegang walau skor lain naik, berganti hanya bila ada perubahan nyata.
	p = Plan.new()
	p.decide(_ctx(false, 9.0, [{"id": "Lina", "available": true, "dist": 60.0}, {"id": "BuSari", "available": true, "dist": 400.0}], true, 320.0))
	var flips: int = 0
	for i: int in 30:
		var d_lina: float = 60.0 + float(i) * 25.0
		var d_sari: float = 400.0 - float(i) * 12.0
		if p.decide(_ctx(false, 9.0, [{"id": "Lina", "available": true, "dist": d_lina}, {"id": "BuSari", "available": true, "dist": d_sari}], true, 320.0)):
			flips += 1
	_check(flips == 0 and p.helper_id == "Lina", "pilihan tidak bolak-balik hanya karena jarak berubah (%d)" % flips)
	_check(p.decide(_ctx(true, 9.0, [], true, 320.0), true) and p.act == FenceRepairPlan.Act.REPAIR, "paku datang = perubahan nyata -> beralih memperbaiki")
	p = Plan.new()
	p.decide(_ctx(false, 9.0, [], true, 320.0))
	p.fail(0.0)
	p.decide(_ctx(false, 9.0, [], true, 320.0))
	_check(p.act == FenceRepairPlan.Act.NONE, "pilihan yang baru gagal tidak langsung diulang")


# ---------- dunia: peta desa asli ----------

func _fresh(hour: float, fixed: bool = false, nails: int = 0) -> void:
	if _map != null:
		_map.queue_free()
		await process_frame
	_weather.set_weather(&"clear", true, true)
	var gs: GameStateStore = GameStateStore.ref
	gs.world_hour = hour
	gs.flags.erase(DartoFenceDriver.FLAG_PROGRESS)
	gs.flags[DartoFenceDriver.FLAG_FIXED] = fixed
	gs.flags[DartoFenceDriver.FLAG_NAILS] = nails
	gs.inventory.erase(&"nails")
	_map = (load(VILLAGE) as PackedScene).instantiate() as Node2D
	root.add_child(_map)
	_drv = _npc("PakDarto").behavior_override as DartoFenceDriver
	await physics_frame


func _npc(id: String) -> NpcActor:
	return _map.get_node("YSorted/" + id) as NpcActor


var _drv: DartoFenceDriver = null


## Driver dicatat saat peta dimuat; setelah pagar jadi, Darto melepasnya (behavior_override = null).
func _driver() -> DartoFenceDriver:
	return _drv


func _place(id: String, local: Vector2) -> void:
	var n: NpcActor = _npc(id)
	if n._life_state != NpcActor.LifeState.NONE:
		n._life_stop()
	n.global_position = _map.global_position + local
	n._reset_goal_tracking()


func _hide(id: String) -> void:
	_npc(id).visible = false


## Jalankan frame sampai cond() benar atau habis waktu. Mencatat urutan pilihan Darto.
func _until(cond: Callable, seconds: float, acts: Array = []) -> bool:
	var drv: DartoFenceDriver = _driver()
	for i: int in int(seconds * 60.0):
		await physics_frame
		if drv != null and (acts.is_empty() or acts[-1] != drv.plan.act):
			acts.append(drv.plan.act)
		if cond.call():
			return true
	return false


func _no_return(acts: Array) -> bool:
	# A -> B -> A dilarang (kecuali NONE sebagai jeda awal).
	for i: int in range(2, acts.size()):
		if acts[i] == acts[i - 2] and acts[i] != FenceRepairPlan.Act.NONE:
			return false
	return true


func _fence_whole() -> bool:
	var col: CollisionShape2D = _map.get_node("YSorted/FarmFenceWM_NH_3/CollisionShape2D") as CollisionShape2D
	return not col.disabled


func _test_nails_on_hand() -> void:
	await _fresh(9.0, false, 1)
	_check(_driver() != null and _npc("PakDarto").behavior_override == _driver(), "Pak Darto punya driver pagar di desa")
	await physics_frame
	_check(not _fence_whole(), "pagar tampil patah (collision ruas patah mati)")
	_place("PakDarto", Vector2(600, 640))
	var acts: Array = []
	var ok: bool = await _until(func() -> bool: return _driver().is_fixed(), 70.0, acts)
	_check(ok, "punya paku -> pagar selesai")
	_check(int(GameStateStore.ref.flags.get(DartoFenceDriver.FLAG_NAILS, 0)) == 0, "paku terpakai setelah pagar jadi")
	_check(_driver().nails_received.is_empty(), "tidak ada titipan/kunjungan bengkel saat paku sudah ada")
	_check(acts.has(FenceRepairPlan.Act.REPAIR) and not acts.has(FenceRepairPlan.Act.FETCH_BESI) and not acts.has(FenceRepairPlan.Act.ASK_HELPER), "langsung memperbaiki: %s" % str(acts))
	await physics_frame
	_check(_fence_whole(), "collision pagar kembali setelah diperbaiki")
	_check(_npc("PakDarto").behavior_override == null, "driver lepas, jadwal biasa kembali")


func _test_alternate_helper() -> void:
	await _fresh(9.0)
	_place("PakDarto", Vector2(600, 640))
	_place("Lina", Vector2(560, 610))
	var acts: Array = []
	var asked: bool = await _until(func() -> bool: return _npc("Lina").behavior_override is NpcErrand, 30.0, acts)
	_check(asked, "Darto mendatangi Lina dan menitip paku")
	_check(_driver().plan.helper_id == "Lina", "penolong yang dipilih Lina")
	var besi_reached: bool = await _until(func() -> bool: return (_npc("Lina").behavior_override as NpcErrand) == null or (_npc("Lina").behavior_override as NpcErrand).leg == 1, 90.0, acts)
	_check(besi_reached, "Lina sampai di bengkel Pak Besi")
	var ok: bool = await _until(func() -> bool: return _driver().is_fixed(), 150.0, acts)
	_check(ok, "paku dari Lina -> pagar selesai")
	_check(_driver().nails_received == {"helper": 1}, "paku diterima tepat sekali dari penolong: %s" % str(_driver().nails_received))
	_check(_no_return(acts), "tanpa bolak-balik pilihan: %s" % str(acts))
	_check(_npc("Lina").behavior_override == null, "Lina kembali ke rutinitas")


func _test_direct_besi() -> void:
	await _fresh(9.0)
	_hide("Lina")
	_hide("BuSari")
	_place("PakDarto", Vector2(600, 640))
	var acts: Array = []
	var ok: bool = await _until(func() -> bool: return _driver().is_fixed(), 150.0, acts)
	_check(ok, "tanpa penolong -> ke Pak Besi lalu memperbaiki")
	_check(_driver().nails_received == {"besi": 1}, "paku dari Pak Besi tepat sekali: %s" % str(_driver().nails_received))
	_check(acts.has(FenceRepairPlan.Act.FETCH_BESI) and _no_return(acts), "urutan pilihan: %s" % str(acts))


func _test_player_delivery() -> void:
	await _fresh(9.0)
	_place("PakDarto", Vector2(600, 640))
	_place("Lina", Vector2(560, 610))
	await _until(func() -> bool: return _npc("Lina").behavior_override is NpcErrand, 30.0)
	var errand: NpcErrand = _npc("Lina").behavior_override as NpcErrand
	_check(errand != null, "titipan Lina sedang berjalan sebelum Arka datang")
	var gs: GameStateStore = GameStateStore.ref
	_check(not _driver().try_accept_player_nails(), "tanpa paku di tas, interaksi biasa tidak diambil alih")
	gs.add_item(&"nails", 2)
	_npc("PakDarto")._on_interacted(null)
	_check(int(gs.flags.get(DartoFenceDriver.FLAG_NAILS, 0)) == 1 and _driver().nails_received == {"arka": 1}, "Arka menyerahkan paku lewat interaksi biasa dengan Pak Darto")
	_check(gs.get_item_count(&"nails") == 1, "satu paku diambil dari tas Arka")
	_check(not _driver().try_accept_player_nails() and gs.get_item_count(&"nails") == 1, "paku kedua ditolak, tidak dobel")
	_check(_npc("Lina").behavior_override == null and errand.finished, "titipan Lina dibatalkan")
	var acts: Array = []
	var ok: bool = await _until(func() -> bool: return _driver().is_fixed(), 70.0, acts)
	_check(ok, "paku dari Arka -> pagar selesai")
	_check(_driver().nails_received == {"arka": 1}, "sumber paku hanya Arka: %s" % str(_driver().nails_received))
	for i: int in 120:
		await physics_frame
	_check(_driver().nails_received == {"arka": 1} and int(gs.flags.get(DartoFenceDriver.FLAG_NAILS, 0)) == 0, "tidak ada paku menyusul dari titipan yang dibatalkan")
	gs.inventory.erase(&"nails")


func _test_rain_interrupt() -> void:
	await _fresh(9.0, false, 1)
	_place("PakDarto", Vector2(600, 640))
	var acts: Array = []
	var working: bool = await _until(func() -> bool: return _driver().progress() >= 0.3, 60.0, acts)
	_check(working, "Darto mulai memalu pagar")
	var drv: DartoFenceDriver = _driver()
	var switches: int = drv.plan.switches
	_weather.set_weather(&"rain", true, true)
	var darto: NpcActor = _npc("PakDarto")
	var spot: Vector2 = _map.global_position + DartoFenceDriver.REPAIR_SPOT
	await _until(func() -> bool: return darto._is_raining, 3.0, acts)
	var frozen: float = drv.progress()
	var left: bool = await _until(func() -> bool: return darto.global_position.distance_to(spot) > 40.0 or darto._life_mode == "rain", 20.0, acts)
	_check(left, "hujan -> Darto berhenti memalu dan berteduh")
	for i: int in 300:
		await physics_frame
	_check(absf(drv.progress() - frozen) < 0.02, "kemajuan tidak bertambah selama hujan (%.2f -> %.2f)" % [frozen, drv.progress()])
	_check(drv.plan.act == FenceRepairPlan.Act.REPAIR, "rencana disimpan selama berteduh")
	_weather.set_weather(&"clear", true, true)
	var ok: bool = await _until(func() -> bool: return drv.is_fixed(), 120.0, acts)
	_check(ok, "hujan reda -> kembali memperbaiki sampai selesai")
	_check(drv.plan.switches == switches, "tidak memilih ulang setelah hujan (%d -> %d)" % [switches, drv.plan.switches])
	_check(int(GameStateStore.ref.flags.get(DartoFenceDriver.FLAG_NAILS, 0)) == 0 and drv.nails_received.is_empty(), "tidak ada paku tambahan")


func _test_routine_when_fixed() -> void:
	await _fresh(9.0, true)
	await _until(func() -> bool: return false, 2.0)
	var darto: NpcActor = _npc("PakDarto")
	_check(darto.behavior_override == null, "pagar sudah beres -> tanpa driver")
	_check(_fence_whole(), "pagar utuh saat sudah beres")
	_check(str(darto._cur_slot.get("pose", "")) == "farm", "jadwal pagi Darto tetap bertani")
	var start: Vector2 = darto.global_position
	var moved: bool = await _until(func() -> bool: return darto.global_position.distance_to(start) > 20.0, 30.0)
	_check(moved, "Darto tetap berkeliling petak ladang sesuai jadwal")
	for id: String in ["Lina", "BuSari", "PakBesi", "TetuaBram", "Penjaga"]:
		_check(_npc(id).behavior_override == null, "%s tanpa perilaku khusus" % id)


func _test_normal_entry() -> void:
	if _map != null:
		_map.queue_free()
		await process_frame
		_map = null
	var gs: GameStateStore = GameStateStore.ref
	gs.world_hour = 9.0
	gs.flags[DartoFenceDriver.FLAG_FIXED] = false
	gs.flags[DartoFenceDriver.FLAG_NAILS] = 0
	var world: BenuaWorld = BenuaWorld.new()
	root.add_child(world)
	var player: Node2D = world.start_at(&"village")
	for i: int in 120:
		await physics_frame
	var darto: NpcActor = null
	for n: Node in get_nodes_in_group(&"npcs"):
		if n.name == &"PakDarto":
			darto = n as NpcActor
	_check(player != null and darto != null, "desa dimuat lewat BenuaWorld.start_at seperti permainan biasa")
	_check(darto != null and darto.behavior_override is DartoFenceDriver, "driver pagar terpasang di Pak Darto dunia benua")
	world.cleanup()
	world.queue_free()
	await process_frame

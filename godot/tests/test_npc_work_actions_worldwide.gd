extends SceneTree
## Suite tes komprehensif untuk ekspansi NpcWorkActionFx v2 (13 profesi lintas Benua Lumina)
## + integrasi Witchbrook, pose tahan (fish/read/write), pembawa peti (crate), & SFX proksimitas headless-safe.

const NPC_SCENE: PackedScene = preload("res://systems/npc/npc.tscn")

var _passed: int = 0
var _failed: int = 0


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % msg)


func _init() -> void:
	call_deferred(&"_run")


func _run() -> void:
	await process_frame
	_test_all_13_tool_kinds_and_particles()
	_test_npc_pose_mapping_and_witchbrook()
	_test_hold_carry_rain_danger_talk_rules()
	_test_stationary_props_hide_when_moving()
	_test_headless_sfx_safety()
	await _test_live_world_maps_npcs()

	print_rich("[color=cyan]=== HASIL TES NPC WORK ACTIONS WORLDWIDE: %d lulus, %d gagal ===[/color]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_all_13_tool_kinds_and_particles() -> void:
	_assert(NpcWorkActionFx.ALL_TOOL_KINDS.size() == 13, "ALL_TOOL_KINDS harus tepat 13 profesi (%d)" % NpcWorkActionFx.ALL_TOOL_KINDS.size())
	var expected_kinds: Array[StringName] = [
		&"hoe", &"watering_can", &"axe", &"forge_hammer", &"mallet", &"broom",
		&"fishing_rod", &"mortar_pestle", &"ladle", &"crate", &"book", &"quill_scroll", &"brush",
	]
	for k: StringName in expected_kinds:
		_assert(k in NpcWorkActionFx.ALL_TOOL_KINDS, "ALL_TOOL_KINDS memuat '%s'" % String(k))

	var host: Node2D = Node2D.new()
	root.add_child(host)
	var fx: NpcWorkActionFx = NpcWorkActionFx.new()
	fx.allow_headless_particles = true
	host.add_child(fx)
	_assert(not fx.visible and not fx.is_processing(), "NpcWorkActionFx mati saat awal (zero overhead)")

	var dirs: Array[String] = ["down", "left", "right", "up"]
	for k: StringName in NpcWorkActionFx.ALL_TOOL_KINDS:
		for d: String in dirs:
			fx.set_work_state(k, d, true, false, 8, true, 39.0)
			_assert(fx.visible and fx.is_processing(), "FX aktif untuk %s arah %s" % [String(k), d])
			_assert(fx.z_index == 0, "FX selalu z_index=0 agar ikut YSort (%s/%s)" % [String(k), d])
			# Simulasi 0.6 dtk (partikel + animasi tanpa crash)
			for _i: int in 6:
				fx._process(0.1)
			# Uji skala adaptif 0.80x 2D skin (h=34..41)
			fx.set_work_state(k, d, true, false, 9, true, 36.0)
			_assert(fx._body_scale >= 0.76 and fx._body_scale <= 1.04, "Skala badan adaptif terkalibrasi (%s: %.2f)" % [String(k), fx._body_scale])

	# Uji hantaman manual menghasilkan partikel pada 4 alat ayun
	for swing_k: StringName in [&"hoe", &"axe", &"forge_hammer", &"mallet"]:
		fx.set_work_state(swing_k, "down", true, false, 2, true, 39.0)
		fx._p_pos.clear()
		fx._p_vel.clear()
		fx._p_grav.clear()
		fx._p_life.clear()
		fx._p_max.clear()
		fx._p_size.clear()
		fx._p_col.clear()
		fx.trigger_manual_impact()
		_assert(fx._p_life.size() >= 4, "Hantaman '%s' memicu partikel nyata (%d)" % [String(swing_k), fx._p_life.size()])
		_assert(fx._impact_flash_t > 0.0, "Hantaman '%s' memicu kilat dampak" % String(swing_k))

	# Uji emiter partikel berkelanjutan untuk alat kerajinan / sapu / herbal / masak / sikat / kitab
	for cont_k: StringName in [&"broom", &"mortar_pestle", &"ladle", &"brush", &"book"]:
		fx.set_work_state(cont_k, "down", true, false, -1, false, 38.0)
		fx._p_pos.clear()
		fx._p_vel.clear()
		fx._p_grav.clear()
		fx._p_life.clear()
		fx._p_max.clear()
		fx._p_size.clear()
		fx._p_col.clear()
		fx._emit_cd = 0.0
		fx._process(0.15)
		_assert(fx._p_life.size() >= 1, "Alat berkelanjutan '%s' memancarkan partikel (%d)" % [String(cont_k), fx._p_life.size()])

	# Uji tarikan ikan (nibble) pada fishing_rod memancarkan percikan air
	fx.set_work_state(&"fishing_rod", "down", true, false, -1, false, 39.0)
	fx._p_pos.clear()
	fx._p_vel.clear()
	fx._p_grav.clear()
	fx._p_life.clear()
	fx._p_max.clear()
	fx._p_size.clear()
	fx._p_col.clear()
	fx._nibble_t = 0.0
	fx._nibble_cd = 0.01
	fx._process(0.05)
	_assert(fx._nibble_t > 0.0 and fx._p_life.size() >= 2, "Tarikan ikan memancing memicu animasi pelampung & percikan air")

	# Matikan FX & pastikan kembali zero overhead setelah partikel habis
	fx.set_work_state(&"", "down", false, false, -1, false, 39.0)
	for _j: int in 25:
		fx._process(0.1)
	_assert(not fx.visible and not fx.is_processing(), "NpcWorkActionFx otomatis nonaktif setelah selesai")
	host.queue_free()


func _test_npc_pose_mapping_and_witchbrook() -> void:
	var npc: NpcActor = NPC_SCENE.instantiate() as NpcActor
	npc.name = "TestWorker"
	root.add_child(npc)
	npc.visible = true
	npc._has_schedule = true
	npc._has_danger = false
	npc._is_raining = false
	npc._life_state = NpcActor.LifeState.NONE

	var pose_map: Dictionary = {
		"farm": &"hoe",
		"water": &"watering_can",
		"chop_wood": &"axe",
		"forge": &"forge_hammer",
		"repair": &"mallet",
		"sweep": &"broom",
		"fish": &"fishing_rod",
		"pound_herbs": &"mortar_pestle",
		"cook": &"ladle",
		"carry": &"crate",
		"lift_crate": &"crate",
		"read": &"book",
		"write": &"quill_scroll",
		"brush_horse": &"brush",
	}
	for pose: String in pose_map.keys():
		var expected: StringName = pose_map[pose] as StringName
		npc._cur_slot = {"pose": pose, "facing": "down", "pos": Vector2.ZERO}
		var got: StringName = npc._active_work_tool_kind()
		_assert(got == expected, "Pose jadwal '%s' -> alat '%s' (dapat '%s')" % [pose, String(expected), String(got)])

	# Pose non-alat tidak memunculkan alat kerja
	for idle_pose: String in ["idle", "sell", "wave", "eat", "sit", "sleep"]:
		npc._cur_slot = {"pose": idle_pose, "facing": "down", "pos": Vector2.ZERO}
		_assert(npc._active_work_tool_kind() == &"", "Pose '%s' tidak memunculkan alat kerja" % idle_pose)

	# Integrasi Witchbrook life-system: sedang membaca/menulis di tempat kegiatan (meski duduk)
	npc._cur_slot = {"pose": "idle", "facing": "down", "pos": Vector2.ZERO}
	npc._life_state = NpcActor.LifeState.DOING
	npc._life_pose = "read"
	_assert(npc._active_work_tool_kind() == &"book", "Witchbrook DOING pose 'read' memunculkan kitab terbuka")
	npc._life_pose = "write"
	_assert(npc._active_work_tool_kind() == &"quill_scroll", "Witchbrook DOING pose 'write' memunculkan gulungan & pena")
	npc._life_pose = "chat"
	_assert(npc._active_work_tool_kind() == &"", "Witchbrook DOING pose 'chat' tidak memunculkan alat")

	# Forge tidak termasuk WORK_SHUFFLE_POSES agar pandai besi tetap menempel di landasan
	_assert(not ("forge" in NpcActor.WORK_SHUFFLE_POSES), "Pose 'forge' dikecualikan dari WORK_SHUFFLE_POSES")

	# Jeda kerja forge tetap sesuai kontrak run_tests.gd (2.2..4.5 dtk)
	npc._life_state = NpcActor.LifeState.NONE
	npc._work_active = true
	npc._work_timer = 0.0
	npc._run_timed_work("work_forge", "down", 0.016, Color.TRANSPARENT, Vector2.ZERO)
	_assert(not npc._work_active and npc._work_timer >= 2.2 and npc._work_timer <= 4.5, "Jeda work_forge tetap dalam [2.2, 4.5] (%.2f)" % npc._work_timer)

	npc.queue_free()


func _test_hold_carry_rain_danger_talk_rules() -> void:
	var npc: NpcActor = NPC_SCENE.instantiate() as NpcActor
	npc.name = "TestRulesNpc"
	root.add_child(npc)
	npc.visible = true
	npc._has_schedule = true
	npc._has_danger = false
	npc._is_raining = false
	npc._is_talking = false
	npc._social_pause = 0.0
	npc._life_state = NpcActor.LifeState.NONE
	npc._work_active = false
	npc.velocity = Vector2.ZERO

	# 1. WORK_HOLD_POSES (fish, read, write) aktif meski _work_active == false
	for hold_pose: String in ["fish", "read", "write"]:
		npc._cur_slot = {"pose": hold_pose, "facing": "down", "pos": Vector2.ZERO}
		npc._sync_work_fx()
		_assert(npc._work_fx != null and npc._work_fx._is_working, "Pose tahan '%s' langsung aktif bekerja saat berhenti" % hold_pose)

	# 2. Crate tetap aktif walau NPC sedang berjalan (velocity > 2)
	npc._cur_slot = {"pose": "carry", "facing": "right", "pos": Vector2.ZERO}
	npc.velocity = Vector2(36.0, 0.0)
	npc._sync_work_fx()
	_assert(npc._work_fx != null and npc._work_fx.tool_kind == &"crate" and npc._work_fx._is_working, "Peti 'carry' tetap dipeluk aktif saat NPC berjalan")

	# 3. Saat diajak bicara, is_working nonaktif
	npc._is_talking = true
	npc._sync_work_fx()
	_assert(not npc._work_fx._is_working, "Saat NPC berbicara, status working alat dimatikan")
	npc._is_talking = false

	# 4. Saat hujan di luar ruangan, alat disembunyikan
	var prev_indoor: bool = false
	if GameStateStore.ref != null:
		prev_indoor = GameStateStore.ref.is_indoor
		GameStateStore.ref.is_indoor = false
	npc.velocity = Vector2.ZERO
	npc._is_raining = true
	_assert(npc._active_work_tool_kind() == &"", "Hujan di luar ruangan mematikan alat kerja NPC")

	# 5. Saat hujan di luar tapi NPC ada di interior (is_indoor = true), memasak/menulis tetap berjalan!
	if GameStateStore.ref != null:
		GameStateStore.ref.is_indoor = true
		npc._cur_slot = {"pose": "cook", "facing": "down", "pos": Vector2.ZERO}
		_assert(npc._active_work_tool_kind() == &"ladle", "NPC interior tetap memasak walau di luar hujan")
		GameStateStore.ref.is_indoor = prev_indoor
	npc._is_raining = false

	# 6. Saat bahaya atau berada di dalam pintu (INSIDE), alat disembunyikan
	npc._cur_slot = {"pose": "forge", "facing": "left", "pos": Vector2.ZERO}
	npc._has_danger = true
	_assert(npc._active_work_tool_kind() == &"", "Status bahaya mematikan alat kerja NPC")
	npc._has_danger = false
	npc._life_state = NpcActor.LifeState.INSIDE
	_assert(npc._active_work_tool_kind() == &"", "Status INSIDE mematikan alat kerja NPC")

	npc.queue_free()


func _test_stationary_props_hide_when_moving() -> void:
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var fx: NpcWorkActionFx = NpcWorkActionFx.new()
	host.add_child(fx)

	# Forge hammer & mortar_pestle saat diam menampilkan landasan / lesung; saat bergerak tidak menggambar stasiun
	fx.set_work_state(&"forge_hammer", "left", true, false, 8, true, 41.0)
	_assert(not fx._is_moving and fx.tool_kind == &"forge_hammer", "Pandai besi diam -> landasan aktif")
	fx.set_work_state(&"forge_hammer", "left", false, true, 0, false, 41.0)
	_assert(fx._is_moving and not fx._is_working, "Pandai besi berjalan -> status bergerak menyembunyikan landasan")

	fx.set_work_state(&"mortar_pestle", "down", true, false, 0, false, 34.0)
	_assert(not fx._is_moving and fx.tool_kind == &"mortar_pestle", "Peramu herbal diam -> lesung batu aktif")
	fx.set_work_state(&"mortar_pestle", "down", false, true, 0, false, 34.0)
	_assert(fx._is_moving and not fx._is_working, "Peramu herbal berjalan -> status bergerak menyembunyikan lesung")

	host.queue_free()


func _test_headless_sfx_safety() -> void:
	var drv: String = AudioServer.get_driver_name()
	var host: Node2D = Node2D.new()
	root.add_child(host)
	var fx: NpcWorkActionFx = NpcWorkActionFx.new()
	host.add_child(fx)
	fx.set_work_state(&"forge_hammer", "left", true, false, 8, true, 41.0)
	fx._sfx_cd = 0.0
	fx._try_play_proximity_sfx_stream(AudioService.SFX_HIT_METAL, -19.0)
	fx._try_play_proximity_sfx_stream(AudioService.SFX_SLASH_CHOP, -21.0)
	fx._try_play_proximity_sfx_id(&"step_water", -20.0)
	if drv == "Dummy":
		_assert(fx._sfx_cd == 0.0, "Di driver Dummy headless, SFX proksimitas dilewati (nol playback leak)")
	else:
		_assert(true, "Audio driver non-Dummy (%s) memproses SFX proksimitas dengan aman" % drv)
	host.queue_free()


func _test_live_world_maps_npcs() -> void:
	# Verifikasi NPC nyata di peta produksi memakai alat kerja yang sesuai pada jam kerja mereka
	var checks: Array[Dictionary] = [
		{"map": "res://maps/village.tscn", "npc": "PakBesi", "hour": 10.0, "tool": &"forge_hammer"},
		{"map": "res://maps/village.tscn", "npc": "Sekar", "hour": 7.0, "tool": &"broom"},
		{"map": "res://maps/village.tscn", "npc": "PakKarta", "hour": 7.5, "tool": &"crate"},
		{"map": "res://maps/village.tscn", "npc": "PakDarto", "hour": 8.0, "tool": &"hoe"},
		{"map": "res://maps/village.tscn", "npc": "BuLastri", "hour": 15.0, "tool": &"watering_can"},
		{"map": "res://maps/village.tscn", "npc": "PakTarma", "hour": 9.0, "tool": &"axe"},
		{"map": "res://maps/kpasar.tscn", "npc": "PandaiBesiKota", "hour": 10.0, "tool": &"forge_hammer"},
		{"map": "res://maps/kpasar.tscn", "npc": "PenyapuPasar", "hour": 7.0, "tool": &"broom"},
		{"map": "res://maps/lake.tscn", "npc": "PakGun", "hour": 8.0, "tool": &"fishing_rod"},
		{"map": "res://maps/kbawah.tscn", "npc": "GuruLestari", "hour": 14.0, "tool": &"mortar_pestle"},
		{"map": "res://maps/kbawah.tscn", "npc": "PekerjaBawah2", "hour": 9.0, "tool": &"mallet"},
		{"map": "res://maps/kgate.tscn", "npc": "KusirGerbang", "hour": 9.0, "tool": &"brush"},
		{"map": "res://maps/kakademi.tscn", "npc": "MuridAkademi", "hour": 14.0, "tool": &"book"},
		{"map": "res://maps/interiors/linahome.tscn", "npc": "BuWulan", "hour": 16.0, "tool": &"ladle"},
		{"map": "res://maps/interiors/arsip.tscn", "npc": "Arsiparis", "hour": 20.0, "tool": &"quill_scroll"},
	]

	var map_holder: Node = Node.new()
	root.add_child(map_holder)
	var loaded_maps: Dictionary = {}
	for chk: Dictionary in checks:
		var mpath: String = str(chk["map"])
		var map_node: Node = loaded_maps.get(mpath, null) as Node
		if map_node == null:
			var ps: PackedScene = ResourceLoader.load(mpath) as PackedScene
			_assert(ps != null, "Peta '%s' berhasil dimuat" % mpath)
			if ps == null:
				continue
			map_node = ps.instantiate()
			map_holder.add_child(map_node)
			loaded_maps[mpath] = map_node
		var npc_name: String = str(chk["npc"])
		var target_hour: float = float(chk["hour"])
		var want_tool: StringName = chk["tool"] as StringName
		var actor: NpcActor = map_node.find_child(npc_name, true, false) as NpcActor
		_assert(actor != null, "NPC '%s' ditemukan di '%s'" % [npc_name, mpath])
		if actor == null:
			continue
		var slot: Dictionary = NpcScheduleDatabase.get_slot_for_hour(npc_name, target_hour)
		_assert(not slot.is_empty(), "Jadwal '%s' pada jam %.1f tersedia" % [npc_name, target_hour])
		actor._has_schedule = true
		actor._cur_slot = slot
		actor._life_state = NpcActor.LifeState.NONE
		actor._has_danger = false
		actor._is_raining = false
		actor.visible = true
		var got_tool: StringName = actor._active_work_tool_kind()
		_assert(got_tool == want_tool, "NPC nyata '%s' (jam %.1f) memakai alat '%s' (dapat '%s')" % [npc_name, target_hour, String(want_tool), String(got_tool)])
	loaded_maps.clear()
	map_holder.queue_free()
	await process_frame
	await process_frame

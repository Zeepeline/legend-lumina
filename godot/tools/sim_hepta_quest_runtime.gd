extends SceneTree
## Simulator integrasi runtime end-to-end Hepta-Quest 7/7 (16 jalur akhir) untuk Legenda Lumina.
## Menguji tanpa mengaktifkan plugin Quest Weaver: LuminaQuestBridge (memakai test double QuestWeaverGlobal &
## QuestController), LuminaQuestInventoryAdapter, LuminaQuestKillAdapter, dan SaveService v5 round-trip.
##
## Jalankan:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/sim_hepta_quest_runtime.gd

const QUEST_PATHS: Array[String] = [
	"res://data/quests_weaver/karung_tak_bernomor.quest",
	"res://data/quests_weaver/tapal_jalan_sunyi.quest",
	"res://data/quests_weaver/akar_dan_dermaga.quest",
	"res://data/quests_weaver/nota_cap_kuningan.quest",
	"res://data/quests_weaver/buku_tandingan.quest",
	"res://data/quests_weaver/gerbang_sendaru.quest",
	"res://data/quests_weaver/balai_tapak_senja.quest",
	"res://data/quests_weaver/lentera_kuil_retakan.quest",
]

const DIALOGUE_PATHS: Array[String] = [
	"res://data/dialogues/dm/quests/bm1_karung_tak_bernomor.dialogue",
	"res://data/dialogues/dm/quests/bm2_tapal_jalan_sunyi.dialogue",
	"res://data/dialogues/dm/quests/bm3_akar_dan_dermaga.dialogue",
	"res://data/dialogues/dm/quests/bm_nota_cap_kuningan.dialogue",
	"res://data/dialogues/dm/quests/bm_buku_tandingan.dialogue",
	"res://data/dialogues/dm/quests/bm_gerbang_sendaru.dialogue",
	"res://data/dialogues/dm/quests/bm_balai_tapak_senja.dialogue",
	"res://data/dialogues/dm/quests/bm_lentera_kuil_retakan.dialogue",
]

## Flag kanonik tiap jalur akhir: variabel switch -> {pilihan: flag}.
const CANON_FLAGS: Dictionary = {
	"ktb_branch_choice": {"opsi_a": "bm1_pajak_ditinjau_istana", "opsi_b": "bm1_kuota_kompromi_aktif", "opsi_c": "bm1_jalur_pangan_terbuka"},
	"bm2_branch_choice": {"opsi_a": "bm2_kontrak_galih_aktif", "opsi_b": "bm2_jalur_tikus_disegel", "opsi_c": "bm2_peti_bertanda_dilacak"},
	"bm3_branch_choice": {"opsi_a": "bm3_ekologi_pulih_keras", "opsi_b": "bm3_manifes_timur_terbuka"},
	"nota_branch_choice": {"opsi_a": "bm_nota_widya_diam", "opsi_b": "bm_nota_bratasena_buka"},
	"buku_branch_choice": {"opsi_a": "bm_buku_publikasi_terbuka", "opsi_b": "bm_buku_protokol_terkendali"},
	"sendaru_branch_choice": {"opsi_a": "bm_sendaru_reformasi_cakra", "opsi_b": "bm_sendaru_pasokan_gandewa"},
	"balai_branch_choice": {"opsi_a": "bm_balai_mandiri_koperasi", "opsi_b": "bm_balai_piagam_garnisun"},
	"kuil_branch_choice": {"opsi_a": "bm_kuil_rawat_warga", "opsi_b": "bm_kuil_jaga_katedral"},
}

const TMP_SAVE_DIR: String = "user://_sim_hepta_tmp"


## Test double QuestWeaverGlobal (autoload plugin) untuk menguji bridge tanpa mengaktifkan plugin.
class FakeQW extends Node:
	signal quest_event_fired(event_name: StringName, payload: Dictionary)
	signal entered_location(region_id: StringName)
	signal enemy_was_killed(enemy_id: StringName)
	signal interacted_with_object(obj: Node)

	var variables: Dictionary = {}
	var active: Dictionary = {}
	var last_loaded: Dictionary = {}
	var load_calls: int = 0
	var started: Array[StringName] = []

	func set_variable(var_name: StringName, value: Variant) -> void:
		variables[var_name] = value

	func is_quest_active(qid: StringName) -> bool:
		return bool(active.get(qid, false))

	func is_quest_available(_qid: StringName) -> bool:
		return true

	func is_quest_completed(_qid: StringName) -> bool:
		return false

	func is_quest_failed(_qid: StringName) -> bool:
		return false

	func start_quest_id(qid: StringName) -> void:
		started.append(qid)
		active[qid] = true

	func complete_quest_id(qid: StringName, _success: bool = true) -> void:
		active.erase(qid)

	func complete_objective(_oid: StringName) -> void:
		pass

	func get_quest_save_data() -> Dictionary:
		return {"active": active.duplicate(), "vars": variables.duplicate()}

	func load_quest_data(data: Dictionary) -> void:
		last_loaded = data.duplicate(true)
		load_calls += 1


## Test double QuestController: tanpa manajer internal, menghitung reset & membersihkan status aktif.
class FakeController extends QuestController:
	var reset_calls: int = 0
	var fake_qw: FakeQW = null

	func reset_all_graphs_and_quests() -> void:
		reset_calls += 1
		if fake_qw != null:
			fake_qw.active.clear()

	func get_kill_adapter() -> QuestKillAdapterBase:
		return null

	func get_quest_data_manager() -> QuestDataManager:
		return null


var _checks: int = 0
var _errors: Array[String] = []
var _events: Array[Dictionary] = []
var _notes: Array[String] = []
var _inv_updates: int = 0
var _kill_updates: int = 0
var _graphs: Dictionary = {}
var _paths_ok: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_errors.append(msg)


func _on_fake_event(event_name: StringName, payload: Dictionary) -> void:
	_events.append({"name": event_name, "payload": payload.duplicate()})


func _on_note(text: String) -> void:
	_notes.append(text)


func _on_inv_updated() -> void:
	_inv_updates += 1


func _on_kills_updated() -> void:
	_kill_updates += 1


func _verdict_events() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Dictionary in _events:
		var n: String = String(e["name"])
		if n.ends_with("_verdict_selected") or n == "ktb_choice_selected":
			out.append(e)
	return out


func _run() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var bus: EventsBus = EventsBus.ref
	if gs == null or bus == null:
		push_error("[SIM_HEPTA] GameStateStore.ref / EventsBus.ref null")
		quit(1)
		return

	var snapshot: Dictionary = gs.to_dict()
	_load_graphs()
	_test_standby_bridge()
	_test_prefix_and_dialogue_sync()

	var fake: FakeQW = FakeQW.new()
	fake.name = "FakeQW"
	var ctrl: FakeController = FakeController.new()
	ctrl.name = "FakeController"
	ctrl.fake_qw = fake
	var bridge: LuminaQuestBridge = LuminaQuestBridge.new()
	bridge.name = "SimLuminaQuestBridge"
	root.add_child(bridge)
	root.add_child(fake)
	bridge._qw_global = fake
	bridge._controller = ctrl
	bridge._qw_enabled = true
	bridge._connect_game_signals()
	bridge._connect_qw_signals()
	fake.quest_event_fired.connect(_on_fake_event)
	bus.notification_requested.connect(_on_note)
	_check(bridge.is_available(), "bridge harus tersedia setelah test double dipasang")
	_check(LuminaQuestBridge.ref == bridge, "LuminaQuestBridge.ref harus menunjuk instans simulasi")

	_test_verdict_dispatch(gs, bridge, fake, ctrl)
	_test_bond_events(gs, bridge)
	_test_game_signal_forwarding(bridge, fake, bus)
	_test_all_paths(gs, bridge, fake, snapshot)
	_test_adapters(gs, bus)
	_test_save_roundtrip(gs, bridge, fake)

	bus.notification_requested.disconnect(_on_note)
	gs.from_dict(snapshot)
	root.remove_child(bridge)
	bridge.free()
	root.remove_child(fake)
	fake.free()
	ctrl.free()
	_check(LuminaQuestBridge.ref == null, "LuminaQuestBridge.ref harus null setelah bridge simulasi dibuang")

	if _errors.is_empty():
		print_rich("[color=green]SIM_HEPTA_RUNTIME_PASS[/color] (quests=8/8 paths=%d/18 errors=0 checks=%d)" % [_paths_ok, _checks])
		quit(0)
	else:
		print_rich("[color=red]SIM_HEPTA_RUNTIME_FAIL[/color] (quests=%d/8 paths=%d/18 errors=%d checks=%d)" % [_graphs.size(), _paths_ok, _errors.size(), _checks])
		for e: String in _errors:
			push_error("[SIM_HEPTA] %s" % e)
		quit(1)


func _load_graphs() -> void:
	for qp: String in QUEST_PATHS:
		var fa: FileAccess = FileAccess.open(qp, FileAccess.READ)
		_check(fa != null, "gagal membuka %s" % qp)
		if fa == null:
			continue
		var raw: Variant = fa.get_var(true)
		fa.close()
		_check(raw is Dictionary, "format .quest bukan Dictionary: %s" % qp)
		if not (raw is Dictionary):
			continue
		var g: QuestGraphResource = QuestGraphResource.new()
		g.from_dictionary(raw as Dictionary)
		_graphs[qp] = g
	_check(_graphs.size() == 8, "harus 8 graf .quest termuat (dapat %d)" % _graphs.size())


func _graph_info(g: QuestGraphResource) -> Dictionary:
	var info: Dictionary = {"qid": &"", "switch_id": &"", "switch_var": "", "cases": [], "listener": &""}
	var cases: Array[String] = []
	for nid: Variant in g.nodes.keys():
		var node: GraphNodeResource = g.nodes[nid] as GraphNodeResource
		if node is QuestContextNodeResource:
			info["qid"] = (node as QuestContextNodeResource).quest_id
		elif node is SwitchNodeResource:
			var sw: SwitchNodeResource = node as SwitchNodeResource
			info["switch_id"] = sw.id
			info["switch_var"] = String(sw.variable_name)
			for sc: SwitchCasePort in sw.cases:
				cases.append(sc.value_string)
		elif node is EventListenerNodeResource:
			info["listener"] = (node as EventListenerNodeResource).event_name
	info["cases"] = cases
	return info


func _test_standby_bridge() -> void:
	var sb: LuminaQuestBridge = LuminaQuestBridge.new()
	sb.name = "SimStandbyBridge"
	root.add_child(sb)
	_check(not sb.is_available(), "standby: bridge tanpa plugin tidak boleh tersedia")
	sb.start_quest(&"bm_balai_tapak_senja")
	sb.complete_quest(&"bm_balai_tapak_senja")
	sb.complete_objective(&"obj_balai_read_charter")
	sb.fire_story_event("balai_verdict_selected", {"choice": "opsi_a"})
	sb.notify_interact(null, &"npc_ketua_baskara")
	sb.sync_core_vars_to_qw()
	sb.import_save_dict({})
	sb.reset_all_quests()
	_check(not sb.is_quest_active(&"bm_balai_tapak_senja"), "standby: is_quest_active harus false")
	_check(not sb.is_quest_completed(&"bm_balai_tapak_senja"), "standby: is_quest_completed harus false")
	_check(sb.export_save_dict().is_empty(), "standby: export_save_dict harus kosong")
	_check(sb.get_journal_entries().is_empty(), "standby: get_journal_entries harus kosong")
	_check(sb.get_primary_tracker_text().is_empty(), "standby: tracker harus kosong")
	root.remove_child(sb)
	sb.free()


func _test_prefix_and_dialogue_sync() -> void:
	var re: RegEx = RegEx.new()
	re.compile("set_flag\\(\"([^\"]+)\"")
	var all_flag_names: Dictionary = {}
	var event_names: Dictionary = {}
	var idx: int = 0
	for qp: String in QUEST_PATHS:
		var g: QuestGraphResource = _graphs.get(qp, null) as QuestGraphResource
		if g == null:
			idx += 1
			continue
		var info: Dictionary = _graph_info(g)
		var sv: String = str(info["switch_var"])
		_check(_has_synced_prefix(sv), "variabel switch '%s' tidak tercakup SYNCED_FLAG_PREFIXES" % sv)
		_check(LuminaQuestBridge.VERDICT_EVENT_MAP.has(sv), "VERDICT_EVENT_MAP tidak memuat '%s'" % sv)
		if LuminaQuestBridge.VERDICT_EVENT_MAP.has(sv):
			var spec: Array = LuminaQuestBridge.VERDICT_EVENT_MAP[sv] as Array
			_check(StringName(str(spec[0])) == (info["listener"] as StringName), "event verdict '%s' != listener graf '%s' (%s)" % [str(spec[0]), str(info["listener"]), sv])
			_check(StringName(str(spec[1])) == (info["qid"] as StringName), "quest_id peta '%s' != graf '%s' (%s)" % [str(spec[1]), str(info["qid"]), sv])
		for nid: Variant in g.nodes.keys():
			var node: GraphNodeResource = g.nodes[nid] as GraphNodeResource
			if node is EventNodeResource:
				var ev: EventNodeResource = node as EventNodeResource
				event_names[String(ev.event_name)] = true
				if ev.event_name == &"lumina_set_flag":
					var payload: Dictionary = ev.get_runtime_payload()
					var fname: String = str(payload.get("flag", ""))
					all_flag_names[fname] = true
					_check(_has_synced_prefix(fname), "flag graf '%s' tidak tercakup SYNCED_FLAG_PREFIXES" % fname)
					_check(payload.get("value", null) is bool, "nilai flag '%s' harus bool (bukan string)" % fname)
		var dtxt: String = FileAccess.get_file_as_string(DIALOGUE_PATHS[idx])
		_check(not dtxt.is_empty(), "berkas dialog kosong/hilang: %s" % DIALOGUE_PATHS[idx])
		_check(dtxt.contains(sv), "dialog %s tidak memuat variabel switch '%s'" % [DIALOGUE_PATHS[idx].get_file(), sv])
		for m: RegExMatch in re.search_all(dtxt):
			var dflag: String = m.get_string(1)
			_check(_has_synced_prefix(dflag), "flag dialog '%s' (%s) tidak tercakup SYNCED_FLAG_PREFIXES" % [dflag, DIALOGUE_PATHS[idx].get_file()])
		idx += 1
	for en: Variant in event_names.keys():
		var ens: String = str(en)
		_check(ens in ["lumina_set_flag", "lumina_add_bond", "lumina_notify", "lumina_play_dialogue"], "nama event graf tak dikenal bridge: %s" % ens)
	_check(LuminaQuestBridge.VERDICT_EVENT_MAP.size() == 8, "VERDICT_EVENT_MAP harus 8 entri (dapat %d)" % LuminaQuestBridge.VERDICT_EVENT_MAP.size())


func _has_synced_prefix(key: String) -> bool:
	for pref: String in LuminaQuestBridge.SYNCED_FLAG_PREFIXES:
		if key.begins_with(pref):
			return true
	return false


func _test_verdict_dispatch(gs: GameStateStore, bridge: LuminaQuestBridge, fake: FakeQW, ctrl: FakeController) -> void:
	gs.flags = {}
	fake.active.clear()
	_events.clear()
	bridge.reset_all_quests()
	_events.clear()
	var base_resets: int = ctrl.reset_calls

	# 1) Quest belum aktif: tidak ada event verdict yang terkirim.
	gs.flags["balai_branch_choice"] = "opsi_a"
	bridge.sync_core_vars_to_qw()
	_check(_verdict_events().is_empty(), "verdict tidak boleh terkirim saat quest belum aktif")
	_check(fake.variables.get(&"balai_branch_choice", "") == "opsi_a", "balai_branch_choice harus tersalin ke variabel QW")
	_check(int(fake.variables.get(&"story_stage", -1)) == gs.story_stage, "story_stage harus tersinkron")

	# 1b) Nilai non-string (false / null) tidak boleh memicu verdict palsu.
	gs.flags["nota_branch_choice"] = false
	fake.active[&"bm_nota_cap_kuningan"] = true
	bridge.sync_core_vars_to_qw()
	_check(_verdict_events().is_empty(), "nilai bool false pada branch_choice tidak boleh memicu verdict")
	fake.active.erase(&"bm_nota_cap_kuningan")
	gs.flags.erase("nota_branch_choice")

	# 2) Quest aktif: terkirim tepat 1x, dan tidak ganda pada sinkronisasi berikutnya.
	fake.active[&"bm_balai_tapak_senja"] = true
	bridge.sync_core_vars_to_qw()
	var ve1: Array[Dictionary] = _verdict_events()
	_check(ve1.size() == 1, "verdict Balai harus terkirim 1x saat aktif (dapat %d)" % ve1.size())
	if ve1.size() == 1:
		_check(ve1[0]["name"] == &"balai_verdict_selected", "nama event verdict Balai salah")
		_check(str((ve1[0]["payload"] as Dictionary).get("choice", "")) == "opsi_a", "payload verdict Balai harus opsi_a")
	bridge.sync_core_vars_to_qw()
	bridge.sync_core_vars_to_qw()
	_check(_verdict_events().size() == 1, "verdict tidak boleh terkirim ganda")

	# 3) Pilihan berbeda pada variabel yang sama menghasilkan event baru (kunci var:pilihan).
	gs.flags["balai_branch_choice"] = "opsi_b"
	bridge.sync_core_vars_to_qw()
	_check(_verdict_events().size() == 2, "pilihan baru harus memicu event baru (dapat %d)" % _verdict_events().size())

	# 4) Reset bersih: status aktif kosong sehingga tidak ada event nyasar, lalu saat aktif lagi verdict terkirim 1x.
	_events.clear()
	bridge.reset_all_quests()
	_check(ctrl.reset_calls == base_resets + 1, "reset_all_quests harus memanggil controller.reset_all_graphs_and_quests")
	_check(_verdict_events().is_empty(), "saat reset_all_quests tidak boleh ada verdict nyasar sebelum quest aktif lagi")
	fake.active[&"bm_balai_tapak_senja"] = true
	bridge.sync_core_vars_to_qw()
	_check(_verdict_events().size() == 1, "setelah reset & diaktifkan lagi, verdict harus terkirim 1x (dapat %d)" % _verdict_events().size())

	# 5) Ketujuh quest aktif sekaligus: 7/7 event terkirim tepat 1x masing-masing.
	bridge.reset_all_quests()
	_events.clear()
	gs.flags = {}
	for var_key: Variant in LuminaQuestBridge.VERDICT_EVENT_MAP.keys():
		var spec: Array = LuminaQuestBridge.VERDICT_EVENT_MAP[var_key] as Array
		gs.flags[str(var_key)] = "opsi_a"
		fake.active[StringName(str(spec[1]))] = true
	bridge.sync_core_vars_to_qw()
	var names: Dictionary = {}
	for e: Dictionary in _verdict_events():
		names[String(e["name"])] = int(names.get(String(e["name"]), 0)) + 1
	_check(names.size() == 8, "harus 8 event verdict berbeda (dapat %d)" % names.size())
	for nk: Variant in names.keys():
		_check(int(names[nk]) == 1, "event verdict '%s' terkirim %dx (harus 1)" % [str(nk), int(names[nk])])
	var before: int = _verdict_events().size()
	bridge.sync_core_vars_to_qw()
	_check(_verdict_events().size() == before, "sinkronisasi ulang tidak boleh menambah event verdict")

	# 6) import_save_dict: kosong = soft reset + fired dibersihkan; berisi = load_quest_data dipanggil.
	var resets_before: int = ctrl.reset_calls
	_events.clear()
	bridge.import_save_dict({})
	_check(ctrl.reset_calls == resets_before + 1, "import_save_dict({}) harus soft-reset controller")
	_check(_verdict_events().is_empty(), "import_save_dict({}) tidak boleh memicu verdict sebelum quest diaktifkan")
	for var_key2: Variant in LuminaQuestBridge.VERDICT_EVENT_MAP.keys():
		var spec2: Array = LuminaQuestBridge.VERDICT_EVENT_MAP[var_key2] as Array
		fake.active[StringName(str(spec2[1]))] = true
	bridge.sync_core_vars_to_qw()
	_check(_verdict_events().size() == 8, "setelah import kosong & aktivasi ulang, 8 verdict harus terkirim lagi (dapat %d)" % _verdict_events().size())
	var loads_before: int = fake.load_calls
	var payload_save: Dictionary = {"active": {"bm_balai_tapak_senja": true}, "vars": {"balai_branch_choice": "opsi_b"}}
	bridge.import_save_dict(payload_save)
	_check(fake.load_calls == loads_before + 1, "import_save_dict(data) harus memanggil load_quest_data")
	_check(fake.last_loaded == payload_save, "data save harus diteruskan utuh ke load_quest_data")
	gs.flags = {}
	fake.active.clear()
	bridge.reset_all_quests()


func _test_bond_events(gs: GameStateStore, bridge: LuminaQuestBridge) -> void:
	gs.flags = {}
	var lina_before: int = gs.get_bond_points(&"Lina")
	bridge._on_qw_event_fired(&"lumina_add_bond", {"npc_id": "Lina", "delta": 5})
	_check(gs.get_bond_points(&"Lina") == mini(100, lina_before + 5), "sekutu klasik delta positif harus lewat add_bond_points")
	_check(not gs.flags.has("qw_bond_Lina"), "sekutu klasik positif tidak boleh dicatat ganda di qw_bond_*")
	bridge._on_qw_event_fired(&"lumina_add_bond", {"npc_id": "Lina", "delta": -10})
	_check(int(gs.flags.get("qw_bond_Lina", 0)) == -10, "delta negatif sekutu klasik harus dicatat di qw_bond_Lina")
	_check(gs.get_bond_points(&"Lina") == mini(100, lina_before + 5), "delta negatif tidak boleh mengubah poin bond klasik")

	for npc: String in ["npc_ketua_baskara", "npc_pemburu_dirga", "npc_juru_tantri", "npc_perakit_lingga"]:
		var k: String = "qw_bond_%s" % npc
		bridge._on_qw_event_fired(&"lumina_add_bond", {"npc_id": npc, "delta": 20})
		_check(int(gs.flags.get(k, 0)) == 20, "%s harus 20 setelah +20" % k)
		bridge._on_qw_event_fired(&"lumina_add_bond", {"npc_id": npc, "delta": 15})
		_check(int(gs.flags.get(k, 0)) == 35, "%s harus 35 setelah +15" % k)
		bridge._on_qw_event_fired(&"lumina_add_bond", {"npc_id": npc, "delta": -10})
		_check(int(gs.flags.get(k, 0)) == 25, "%s harus 25 setelah -10" % k)
	bridge._on_qw_event_fired(&"lumina_add_bond", {"npc_id": "npc_ketua_baskara", "delta": 500})
	_check(int(gs.flags.get("qw_bond_npc_ketua_baskara", 0)) == 100, "clamp atas 100 gagal")
	bridge._on_qw_event_fired(&"lumina_add_bond", {"npc_id": "npc_ketua_baskara", "delta": -900})
	_check(int(gs.flags.get("qw_bond_npc_ketua_baskara", 0)) == -100, "clamp bawah -100 gagal")
	bridge._on_qw_event_fired(&"lumina_add_bond", {"npc_id": "npc_nol", "delta": 0})
	_check(not gs.flags.has("qw_bond_npc_nol"), "delta 0 harus diabaikan")
	bridge._on_qw_event_fired(&"lumina_add_bond", {"npc_id": "", "delta": 10})
	_check(not gs.flags.has("qw_bond_"), "npc_id kosong harus diabaikan")
	bridge._on_qw_event_fired(&"lumina_add_bond", {"delta": 10})

	_notes.clear()
	bridge._on_qw_event_fired(&"lumina_notify", {"text": "  Kabar Balai Tapak Senja  "})
	bridge._on_qw_event_fired(&"lumina_notify", {"text": "   "})
	_check(_notes.size() == 1 and _notes[0] == "Kabar Balai Tapak Senja", "lumina_notify harus meneruskan teks yang dirapikan 1x")
	bridge._on_qw_event_fired(&"event_tak_dikenal", {"x": 1})
	bridge._on_qw_event_fired(&"lumina_set_flag", {"flag": "", "value": true})
	bridge._on_qw_event_fired(&"lumina_play_dialogue", {"dialogue_path": "res://tidak/ada.dialogue"})
	gs.flags = {}
	gs.npc_bonds.erase("Lina")


func _test_game_signal_forwarding(bridge: LuminaQuestBridge, fake: FakeQW, bus: EventsBus) -> void:
	var locs: Array[StringName] = []
	var kills: Array[StringName] = []
	fake.entered_location.connect(func(r: StringName) -> void: locs.append(r))
	fake.enemy_was_killed.connect(func(e: StringName) -> void: kills.append(e))
	_events.clear()
	bus.map_changed.emit("res://maps/kgate.tscn", &"default")
	_check(locs.size() == 1 and locs[0] == &"kgate", "map_changed kgate harus menjadi entered_location(kgate) (dapat %s)" % str(locs))
	bus.map_changed.emit("", &"default")
	_check(locs.size() == 1, "map_changed path kosong harus diabaikan")
	bus.enemy_defeated.emit(&"slaver", 5, 3)
	_check(kills.size() == 1 and kills[0] == &"slaver", "enemy_defeated harus diteruskan saat tanpa kill adapter")
	bus.dialogue_finished.emit(&"balai_intro")
	var df: int = 0
	for e: Dictionary in _events:
		if e["name"] == &"lumina_dialogue_finished" and str((e["payload"] as Dictionary).get("id", "")) == "balai_intro":
			df += 1
	_check(df == 1, "dialogue_finished harus menjadi lumina_dialogue_finished 1x (dapat %d)" % df)
	bridge.notify_interact(null, &"npc_ketua_baskara")
	var it: int = 0
	for e2: Dictionary in _events:
		if e2["name"] == &"lumina_interact" and str((e2["payload"] as Dictionary).get("target", "")) == "npc_ketua_baskara":
			it += 1
	_check(it == 1, "notify_interact harus memancarkan lumina_interact 1x")


func _walk_path(g: QuestGraphResource, switch_id: StringName, port_idx: int, qid: StringName) -> Dictionary:
	var events: Array[EventNodeResource] = []
	var gives: Array[GiveTakeItemNodeResource] = []
	var reached_end: bool = false
	var completed: bool = false
	var queue: Array[StringName] = []
	var visited: Dictionary = {}
	for c: Dictionary in g.connections:
		if (c.get("from_node", &"") as StringName) == switch_id and int(c.get("from_port", -1)) == port_idx:
			queue.append(c.get("to_node", &"") as StringName)
	while not queue.is_empty():
		var cur: StringName = queue.pop_front()
		if visited.has(cur) or not g.nodes.has(cur):
			continue
		visited[cur] = true
		var node: GraphNodeResource = g.nodes[cur] as GraphNodeResource
		if node is EventNodeResource:
			events.append(node as EventNodeResource)
		elif node is GiveTakeItemNodeResource:
			gives.append(node as GiveTakeItemNodeResource)
		elif node is QuestNodeResource:
			var qn: QuestNodeResource = node as QuestNodeResource
			if qn.action == QuestNodeResource.QuestAction.COMPLETE and qn.target_quest_id == qid:
				completed = true
		elif node is EndNodeResource:
			reached_end = true
		for c2: Dictionary in g.connections:
			if (c2.get("from_node", &"") as StringName) == cur:
				queue.append(c2.get("to_node", &"") as StringName)
	return {"events": events, "gives": gives, "end": reached_end, "completed": completed}


func _test_all_paths(gs: GameStateStore, bridge: LuminaQuestBridge, fake: FakeQW, snapshot: Dictionary) -> void:
	var inv: LuminaQuestInventoryAdapter = LuminaQuestInventoryAdapter.new()
	for qp: String in QUEST_PATHS:
		var g: QuestGraphResource = _graphs.get(qp, null) as QuestGraphResource
		if g == null:
			continue
		var info: Dictionary = _graph_info(g)
		var sv: String = str(info["switch_var"])
		var qid: StringName = info["qid"] as StringName
		var cases: Array = info["cases"] as Array
		var canon: Dictionary = CANON_FLAGS.get(sv, {}) as Dictionary
		_check(not canon.is_empty(), "CANON_FLAGS tidak memuat '%s'" % sv)
		_check(canon.size() == cases.size(), "%s: jumlah pilihan graf %d != tabel kanon %d" % [sv, cases.size(), canon.size()])
		for ci: int in range(cases.size()):
			var choice: String = str(cases[ci])
			var local_err: int = _errors.size()
			gs.from_dict(snapshot)
			gs.flags = {}
			fake.active.clear()
			fake.variables.clear()
			bridge.reset_all_quests()
			_events.clear()
			# a) Dialog menyetel pilihan; quest aktif; verdict terkirim 1x sesuai listener graf.
			gs.story_stage = 18
			gs.flags[sv] = choice
			fake.active[qid] = true
			bridge.sync_core_vars_to_qw()
			var ve: Array[Dictionary] = _verdict_events()
			_check(ve.size() == 1, "%s/%s: verdict harus 1x (dapat %d)" % [sv, choice, ve.size()])
			if ve.size() == 1:
				_check(ve[0]["name"] == (info["listener"] as StringName), "%s/%s: event verdict != listener graf" % [sv, choice])
				_check(str((ve[0]["payload"] as Dictionary).get("choice", "")) == choice, "%s/%s: payload choice salah" % [sv, choice])
			# b) Telusuri graf dari port Switch pilihan ini; jalankan semua EventNode & GiveTake.
			var walk: Dictionary = _walk_path(g, info["switch_id"] as StringName, ci, qid)
			_check(bool(walk["end"]), "%s/%s: jalur tidak mencapai EndNode" % [sv, choice])
			_check(bool(walk["completed"]), "%s/%s: jalur tidak menyelesaikan quest %s" % [sv, choice, String(qid)])
			var gold_before: int = gs.gold
			var gold_expected: int = 0
			for gv: GiveTakeItemNodeResource in (walk["gives"] as Array[GiveTakeItemNodeResource]):
				for ik: Variant in gv.items.keys():
					var amt: int = int(gv.items[ik])
					if StringName(str(ik)) == &"gold":
						gold_expected += amt
					inv.give_item(StringName(str(ik)), amt)
			_check(gs.gold - gold_before == gold_expected, "%s/%s: emas hadiah %d != %d" % [sv, choice, gs.gold - gold_before, gold_expected])
			var seen_done: bool = false
			for ev: EventNodeResource in (walk["events"] as Array[EventNodeResource]):
				var pl: Dictionary = ev.get_runtime_payload()
				bridge._on_qw_event_fired(ev.event_name, pl)
				if ev.event_name == &"lumina_set_flag" and String(pl.get("flag", "")).ends_with("_done"):
					seen_done = true
			_check(seen_done, "%s/%s: flag *_done tidak disetel jalur ini" % [sv, choice])
			# c) Flag kanonik jalur ini aktif, flag saudara tidak aktif, dan tersinkron ke variabel QW.
			var want: String = str(canon.get(choice, ""))
			_check(bool(gs.flags.get(want, false)) == true, "%s/%s: flag kanonik '%s' tidak aktif" % [sv, choice, want])
			_check(fake.variables.get(StringName(want), false) == true, "%s/%s: flag kanonik '%s' tidak tersinkron ke QW" % [sv, choice, want])
			for other_choice: Variant in canon.keys():
				if str(other_choice) == choice:
					continue
				var other_flag: String = str(canon[other_choice])
				_check(not bool(gs.flags.get(other_flag, false)), "%s/%s: flag saudara '%s' tidak boleh aktif" % [sv, choice, other_flag])
			# d) Efek ekonomi & basis dunia membaca flag ini dengan aman.
			var econ: WorldEconomySim = WorldEconomySim.new()
			var econ_fl: Dictionary = {want: true}
			var sold_ok: bool = true
			for rk: Variant in WorldEconomySim.REGION_BASELINE_SUPPLY.keys():
				for comm: StringName in WorldEconomySim.TRADE_COMMODITIES:
					var off: int = econ.narrative_price_band_offset(comm, rk as StringName, econ_fl)
					if off < -2 or off > 2:
						sold_ok = false
			_check(sold_ok, "%s/%s: offset ekonomi keluar pita" % [sv, choice])
			if _errors.size() == local_err:
				_paths_ok += 1
	gs.from_dict(snapshot)
	gs.flags = {}
	fake.active.clear()
	bridge.reset_all_quests()
	inv.cleanup()


func _test_adapters(gs: GameStateStore, bus: EventsBus) -> void:
	var snap: Dictionary = gs.to_dict()
	var inv: LuminaQuestInventoryAdapter = LuminaQuestInventoryAdapter.new()
	inv.inventory_updated.connect(_on_inv_updated)
	inv.initialize()
	_inv_updates = 0
	bus.inventory_changed.emit()
	bus.player_stats_changed.emit()
	_check(_inv_updates == 2, "inventory_updated harus terpancar 2x (dapat %d)" % _inv_updates)
	var gold0: int = gs.gold
	inv.give_item(&"gold", 50)
	_check(inv.count_item(&"gold") == gold0 + 50, "give_item gold harus menambah emas 50")
	_check(inv.check_item(&"gold", gold0 + 50), "check_item gold harus true")
	_check(not inv.check_item(&"gold", gold0 + 51), "check_item gold melebihi harus false")
	_check(inv.take_item(&"gold", 20) and gs.gold == gold0 + 30, "take_item gold 20 harus berhasil")
	_check(not inv.take_item(&"gold", 999999), "take_item gold berlebih harus gagal")
	_check(not inv.take_item(&"exp", 1), "take_item exp harus ditolak")
	var wood0: int = inv.count_item(&"wood")
	inv.give_item(&"wood", 3)
	_check(inv.count_item(&"wood") == wood0 + 3, "give_item wood 3 harus menambah stok")
	_check(inv.take_item(&"wood", 2) and inv.count_item(&"wood") == wood0 + 1, "take_item wood 2 harus berhasil")
	_check(not inv.take_item(&"wood", 50), "take_item wood berlebih harus gagal")
	inv.give_item(&"", 5)
	inv.give_item(&"wood", 0)
	inv.give_item(&"wood", -4)
	_check(inv.count_item(&"wood") == wood0 + 1, "give_item id kosong/jumlah <= 0 harus diabaikan")
	_check(inv.check_item(&"tidak_ada_item", 0), "check_item jumlah 0 harus true")
	_check(not inv.check_item(&"tidak_ada_item", 1), "check_item item tak dikenal harus false")
	inv.cleanup()
	_inv_updates = 0
	bus.inventory_changed.emit()
	_check(_inv_updates == 0, "setelah cleanup(), inventory_updated tidak boleh terpancar")
	_check(not bus.inventory_changed.is_connected(inv._on_lumina_inventory_changed), "cleanup() harus memutus inventory_changed")
	inv.cleanup()

	var kill: LuminaQuestKillAdapter = LuminaQuestKillAdapter.new()
	kill.kills_updated.connect(_on_kills_updated)
	kill.initialize()
	_kill_updates = 0
	bus.enemy_defeated.emit(&"slaver", 1, 1)
	_check(_kill_updates == 1, "kills_updated harus terpancar 1x (dapat %d)" % _kill_updates)
	gs.record_enemy_kill(&"slaver")
	gs.record_enemy_kill(&"bandit_archer")
	_check(kill.count_kill(&"slaver") == gs.get_enemy_kills(&"slaver"), "count_kill slaver harus sama dengan GameStateStore")
	_check(kill.count_kill(&"any") == gs.kill_count, "count_kill any harus sama dengan kill_count")
	_check(kill.count_kill(&"any_bandit") == gs.get_group_kills([&"slaver", &"bandit_archer", &"bandit_brute"]), "count_kill any_bandit harus gabungan bandit")
	_check(kill.count_kill(&"") == 0, "count_kill id kosong harus 0")
	kill.cleanup()
	_kill_updates = 0
	bus.enemy_defeated.emit(&"slaver", 1, 1)
	_check(_kill_updates == 0, "setelah cleanup(), kills_updated tidak boleh terpancar")
	kill.cleanup()
	gs.from_dict(snap)


func _test_save_roundtrip(gs: GameStateStore, bridge: LuminaQuestBridge, fake: FakeQW) -> void:
	var ss: SaveService = SaveService.ref
	_check(ss != null, "SaveService.ref null")
	if ss == null:
		return
	var tmp_dir: String = ProjectSettings.globalize_path(TMP_SAVE_DIR)
	DirAccess.make_dir_recursive_absolute(tmp_dir)
	ss.delete_slot(1, tmp_dir)
	ss.delete_slot(2, tmp_dir)
	var prev: Dictionary = gs.to_dict()

	var all16: Array[String] = []
	for sv: String in CANON_FLAGS.keys():
		var cm: Dictionary = CANON_FLAGS[sv] as Dictionary
		for fv: Variant in cm.values():
			all16.append(str(fv))
	_check(all16.size() == 18, "kombinasi flag kanon harus 18 (dapat %d)" % all16.size())

	gs.flags = {}
	for f: String in all16:
		gs.flags[f] = true
	gs.flags["balai_branch_choice"] = "opsi_b"
	gs.flags["qw_bond_npc_ketua_baskara"] = -10
	gs.flags["qw_bond_npc_juru_tantri"] = 35
	gs.flags["bm_balai_outcome"] = "piagam_garnisun_tantri"
	var want_flags: Dictionary = gs.flags.duplicate(true)

	# Mode standby: kunci "quest_weaver" tidak boleh bocor ke berkas save.
	var saved_enabled: bool = bridge._qw_enabled
	bridge._qw_enabled = false
	var wrote_a: bool = ss.save_slot(1, tmp_dir)
	var raw_a: String = FileAccess.get_file_as_string("%s/slot_1.json" % tmp_dir)
	_check(wrote_a, "save_slot standby gagal")
	_check(not raw_a.contains("\"quest_weaver\""), "kunci quest_weaver tidak boleh bocor saat standby")
	gs.flags = {}
	var loaded_a: bool = ss.load_slot(1, tmp_dir)
	_check(loaded_a, "load_slot standby gagal")
	_check(_flags_equal(gs.flags, want_flags), "flag 16 jalur + qw_bond harus utuh setelah round-trip standby")

	# Mode aktif (test double): data QW tersimpan & dipulihkan lewat import_save_dict.
	bridge._qw_enabled = saved_enabled
	fake.active = {"bm_balai_tapak_senja": true}
	fake.variables = {"balai_branch_choice": "opsi_b"}
	var wrote_b: bool = ss.save_slot(2, tmp_dir)
	var raw_b: String = FileAccess.get_file_as_string("%s/slot_2.json" % tmp_dir)
	_check(wrote_b, "save_slot aktif gagal")
	_check(raw_b.contains("\"quest_weaver\""), "kunci quest_weaver harus ada saat bridge aktif")
	gs.flags = {}
	fake.last_loaded = {}
	var loads_before: int = fake.load_calls
	var loaded_b: bool = ss.load_slot(2, tmp_dir)
	_check(loaded_b, "load_slot aktif gagal")
	_check(fake.load_calls == loads_before + 1, "load_slot aktif harus memanggil load_quest_data 1x")
	_check((fake.last_loaded.get("active", {}) as Dictionary).has("bm_balai_tapak_senja"), "data QW aktif harus dipulihkan")
	_check(_flags_equal(gs.flags, want_flags), "flag harus utuh setelah round-trip aktif")

	# Save lama tanpa kunci quest_weaver saat bridge aktif: soft-reset aman.
	var resets_before: int = (bridge._controller as FakeController).reset_calls
	bridge._qw_enabled = false
	ss.save_slot(1, tmp_dir)
	bridge._qw_enabled = saved_enabled
	var loaded_c: bool = ss.load_slot(1, tmp_dir)
	_check(loaded_c, "load_slot save lama gagal")
	_check((bridge._controller as FakeController).reset_calls == resets_before + 1, "save tanpa quest_weaver harus memicu soft-reset aman")

	ss.delete_slot(1, tmp_dir)
	ss.delete_slot(2, tmp_dir)
	DirAccess.remove_absolute(tmp_dir)
	_check(not DirAccess.dir_exists_absolute(tmp_dir), "direktori save sementara harus terhapus")
	gs.from_dict(prev)
	bridge.reset_all_quests()


func _flags_equal(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for k: Variant in b.keys():
		if not a.has(k):
			return false
		var va: Variant = a[k]
		var vb: Variant = b[k]
		if (va is int or va is float) and (vb is int or vb is float):
			if not is_equal_approx(float(va), float(vb)):
				return false
		elif va != vb:
			return false
	return true

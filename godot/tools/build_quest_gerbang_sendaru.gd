extends SceneTree
## Generator headless untuk graf Quest Weaver ke-6 (Penutup 15/15 Tokoh Pilar):
## "Beban Gerbang Sendaru" (Wajib Militer & Logistik Sendaru: Panglima Agung Gandewa x Bendahara Dananjaya x Pangeran Cakra x Ksatria Wira, 2 cabang).
##
## Jalankan:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/build_quest_gerbang_sendaru.gd

const OUTPUT_DIR: String = "res://data/quests_weaver"
const OUTPUT_PATH: String = "res://data/quests_weaver/gerbang_sendaru.quest"
const QUEST_ID: StringName = &"bm_gerbang_sendaru"


func _initialize() -> void:
	var ok: bool = _build_and_verify()
	quit(0 if ok else 1)


func _build_and_verify() -> bool:
	var abs_dir: String = ProjectSettings.globalize_path(OUTPUT_DIR)
	var mk_err: Error = DirAccess.make_dir_recursive_absolute(abs_dir)
	if mk_err != OK and mk_err != ERR_ALREADY_EXISTS:
		push_error("[build_quest_sendaru] Gagal membuat direktori %s (err=%d)" % [abs_dir, mk_err])
		return false

	var graph: QuestGraphResource = _build_graph()

	var saver: QWFormat.QuestGraphFormatSaver = QWFormat.QuestGraphFormatSaver.new()
	var save_err: Error = saver._save(graph, OUTPUT_PATH)
	if save_err != OK:
		push_error("[build_quest_sendaru] Gagal menyimpan %s (err=%d)" % [OUTPUT_PATH, save_err])
		return false

	var f: FileAccess = FileAccess.open(OUTPUT_PATH, FileAccess.READ)
	if f == null:
		push_error("[build_quest_sendaru] Gagal membaca balik %s" % OUTPUT_PATH)
		return false
	var raw_var: Variant = f.get_var(true)
	f.close()
	if not (raw_var is Dictionary):
		push_error("[build_quest_sendaru] Isi file .quest bukan Dictionary valid.")
		return false

	var loaded: QuestGraphResource = QuestGraphResource.new()
	loaded.from_dictionary(raw_var as Dictionary)

	if loaded.nodes.size() != graph.nodes.size():
		push_error("[build_quest_sendaru] Jumlah node round-trip tidak cocok (%d vs %d)." % [loaded.nodes.size(), graph.nodes.size()])
		return false
	if loaded.connections.size() != graph.connections.size():
		push_error("[build_quest_sendaru] Jumlah koneksi round-trip tidak cocok (%d vs %d)." % [loaded.connections.size(), graph.connections.size()])
		return false

	var err_count: int = _validate_graph(loaded)
	if err_count > 0:
		push_error("[build_quest_sendaru] Ditemukan %d error validasi pada graf %s." % [err_count, OUTPUT_PATH])
		return false

	print_rich("[color=green][build_quest_sendaru] OK[/color] Tersimpan: %s | nodes=%d | connections=%d | validation_errors=0" % [
		OUTPUT_PATH,
		loaded.nodes.size(),
		loaded.connections.size(),
	])
	return true


func _build_graph() -> QuestGraphResource:
	var g: QuestGraphResource = QuestGraphResource.new()
	g.editor_scroll_offset = Vector2.ZERO
	g.editor_zoom = 0.85

	# --- S00: Start ---
	var s00: StartNodeResource = StartNodeResource.new()
	s00.id = &"s00_start"
	s00.graph_position = Vector2(0.0, 220.0)
	s00.graph_category = "Misi Pilar Ibu Kota: Wajib Militer & Logistik Sendaru"
	g.add_node(s00)

	# --- S01: Quest Context ---
	var s01: QuestContextNodeResource = QuestContextNodeResource.new()
	s01.id = &"s01_context"
	s01.graph_position = Vector2(220.0, 180.0)
	s01.quest_type = QuestContextNodeResource.QuestType.SIDE
	s01.quest_id = QUEST_ID
	s01.quest_title = "Beban Gerbang Sendaru"
	s01.quest_description = "Surat wajib militer Panglima Agung Gandewa dan neraca dua tinta Bendahara Utama Dananjaya menekan Desa Ternak, Desa Pertanian, dan Kota Bawah demi memperkuat Benteng Sendaru. Pangeran Cakra dan Ksatria Wira membawa usulan reformasi yang menuntut pilihan berat."
	s01.log_on_start = "Ksatria Wira di tangga Istana Ibu Kota menunjukkan catatan gerak pasukan dan daftar tarik paksa desa menuju Benteng Sendaru. Bandingkan alasan Panglima Gandewa dan Bendahara Dananjaya dengan rancangan reformasi Pangeran Cakra sebelum mengambil sikap."
	s01.rewards = [
		{"id": &"gold", "amount": 210, "linked_objective_id": &"", "description": "Imbalan penataan ulang kebijakan wajib militer dan pasokan perbatasan"},
		{"id": &"exp", "amount": 200, "linked_objective_id": &"", "description": "Pengalaman menimbang beban pertahanan Benteng Sendaru dan napas rakyat desa"},
	]
	g.add_node(s01)

	# --- S02: Branch prasyarat story_stage >= 17 ---
	var s02: BranchNodeResource = BranchNodeResource.new()
	s02.id = &"s02_gate_stage17"
	s02.graph_position = Vector2(540.0, 180.0)
	s02.operator = BranchNodeResource.LogicOperator.AND
	s02.conditions.clear()
	var cond_stage: ConditionResource = ConditionResource.new()
	cond_stage.type = ConditionResource.ConditionType.CHECK_VARIABLE
	cond_stage.variable_name = &"story_stage"
	cond_stage.operator = ConditionResource.Operator.GREATER_OR_EQUAL
	cond_stage.expected_value_string = "17"
	s02.conditions.append(cond_stage)
	g.add_node(s02)

	var s_end_early: EndNodeResource = EndNodeResource.new()
	s_end_early.id = &"s02_end_blocked"
	s_end_early.graph_position = Vector2(860.0, 400.0)
	g.add_node(s_end_early)

	# --- S03: Log awal + flag bm_sendaru_started ---
	var s03: TextNodeResource = TextNodeResource.new()
	s03.id = &"s03_log_intro"
	s03.graph_position = Vector2(860.0, 140.0)
	s03.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	s03.text_content = "Benteng Sendaru di perbatasan membutuhkan prajurit dan logistik besar, namun penarikan paksa kuda beban, ransum, serta pemuda desa dan Kota Bawah mulai memicu kemarahan meluas."
	g.add_node(s03)

	var s03b: EventNodeResource = _make_flag_event(&"s03b_flag_started", Vector2(1140.0, 140.0), &"bm_sendaru_started", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s03b)

	# --- S04: TaskNode Fase 1 Telaah Surat Wajib Militer ---
	var s04: TaskNodeResource = TaskNodeResource.new()
	s04.id = &"s04_task_arrival"
	s04.graph_position = Vector2(1400.0, 120.0)
	s04.objectives.clear()
	s04.objectives.append(_make_location_obj(
		&"obj_sendaru_visit_ibukota",
		"Datangi pelataran Istana dan Garnisun di Ibu Kota Kerajaan.",
		"ibu_kota",
		false
	))
	s04.objectives.append(_make_manual_obj(
		&"obj_sendaru_read_draft",
		"Periksa surat wajib militer Panglima Gandewa dan catatan gerak pasukan rahasia dari Ksatria Wira.",
		false
	))
	g.add_node(s04)

	# --- S05: ParallelNode (2 Jalur Audit Ibu Kota) ---
	var s05: ParallelNodeResource = ParallelNodeResource.new()
	s05.id = &"s05_parallel_audit"
	s05.graph_position = Vector2(1740.0, 120.0)
	s05.keep_listening = false
	s05.outputs.clear()
	s05.outputs.append(_make_parallel_port(&"Cek Garnisun & Neraca"))
	s05.outputs.append(_make_parallel_port(&"Audit Lapangan Cakra"))
	s05._update_ports_from_data()
	g.add_node(s05)

	# --- S06A / S06B: 2 TaskNode + Flag Petunjuk ---
	var s06a: TaskNodeResource = TaskNodeResource.new()
	s06a.id = &"s06a_clue_garnisun"
	s06a.graph_position = Vector2(2080.0, 0.0)
	s06a.objectives.clear()
	s06a.objectives.append(_make_manual_obj(
		&"obj_sendaru_hear_gandewa",
		"Dengarkan langsung laporan ancaman Benteng Sendaru dari Panglima Agung Gandewa di Lapangan Baris.",
		false
	))
	s06a.objectives.append(_make_manual_obj(
		&"obj_sendaru_check_ledger",
		"Cocokkan neraca dua tinta ongkos prajurit dan ransum bersama Bendahara Utama Dananjaya.",
		false
	))
	g.add_node(s06a)

	var s06a_flag: EventNodeResource = _make_flag_event(&"s06a_flag_garnisun", Vector2(2400.0, 0.0), &"bm_sendaru_clue_garnisun", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s06a_flag)

	var s06b: TaskNodeResource = TaskNodeResource.new()
	s06b.id = &"s06b_clue_reformasi"
	s06b.graph_position = Vector2(2080.0, 260.0)
	s06b.objectives.clear()
	s06b.objectives.append(_make_manual_obj(
		&"obj_sendaru_hear_wira",
		"Periksa catatan patroli perbatasan tanpa stempel Takhta milik Ksatria Wira di tangga Istana.",
		false
	))
	s06b.objectives.append(_make_manual_obj(
		&"obj_sendaru_hear_cakra",
		"Bahas rancangan reformasi wajib militer dan transparansi anggaran bersama Pangeran Cakra.",
		false
	))
	g.add_node(s06b)

	var s06b_flag: EventNodeResource = _make_flag_event(&"s06b_flag_reformasi", Vector2(2400.0, 260.0), &"bm_sendaru_clue_reformasi", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s06b_flag)

	# --- S07: SynchronizeNode (ALL_INPUTS 2/2) ---
	var s07: SynchronizeNodeResource = SynchronizeNodeResource.new()
	s07.id = &"s07_sync_audit"
	s07.graph_position = Vector2(2700.0, 120.0)
	s07.keep_listening = false
	s07.logic_mode = SynchronizeNodeResource.LogicMode.EXCLUSIVE
	s07.inputs.clear()
	s07.inputs.append(_make_sync_input(&"Garnisun & Kas"))
	s07.inputs.append(_make_sync_input(&"Istana & Peta"))
	s07.outputs.clear()
	s07.outputs.append(_make_sync_output(&"Laporan Sendaru Lengkap", [
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.REQUIRED,
	]))
	s07._update_ports_from_data()
	g.add_node(s07)

	# --- S08: TextNode (Deskripsi keputusan) ---
	var s08: TextNodeResource = TextNodeResource.new()
	s08.id = &"s08_desc_verdict"
	s08.graph_position = Vector2(3040.0, 120.0)
	s08.target_property = TextNodeResource.TextTarget.SET_QUEST_DESCRIPTION
	s08.text_content = "Seluruh laporan garnisun, neraca kas, dan peta lapangan sudah terkumpul. Pilih antara mendukung reformasi wajib militer Pangeran Cakra agar desa bebas tarik paksa, atau mendukung pasokan cepat Panglima Gandewa agar pertahanan Benteng Sendaru berdiri kokoh."
	g.add_node(s08)

	# --- S09: EventNode (bm_sendaru_ready_for_verdict = true) ---
	var s09: EventNodeResource = _make_flag_event(&"s09_flag_verdict", Vector2(3340.0, 120.0), &"bm_sendaru_ready_for_verdict", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s09)

	# --- S10: EventListenerNode (menunggu pilihan .dialogue) ---
	var s10: EventListenerNodeResource = EventListenerNodeResource.new()
	s10.id = &"s10_listen_choice"
	s10.graph_position = Vector2(3600.0, 120.0)
	s10.event_name = &"sendaru_verdict_selected"
	s10.use_simple_conditions = true
	s10.keep_listening = false
	s10.simple_conditions = [
		{"key": "choice", "op": EventListenerNodeResource.SimpleOperator.HAS, "value": ""},
	]
	g.add_node(s10)

	# --- S11: SwitchNode (sendaru_branch_choice -> opsi_a / opsi_b) ---
	var s11: SwitchNodeResource = SwitchNodeResource.new()
	s11.id = &"s11_switch_branch"
	s11.graph_position = Vector2(3940.0, 120.0)
	s11.variable_name = &"sendaru_branch_choice"
	s11.cases.clear()
	s11.cases.append(_make_switch_case("opsi_a", &"Opsi A: Reformasi Cakra"))
	s11.cases.append(_make_switch_case("opsi_b", &"Opsi B: Pasokan Gandewa"))
	s11._update_ports_from_data()
	g.add_node(s11)

	# =========================================================================
	# CABANG OPSI A: Dukung Reformasi Wajib Militer Pangeran Cakra
	# =========================================================================
	var s12a: StartScopeNodeResource = StartScopeNodeResource.new()
	s12a.id = &"s12a_scope_start"
	s12a.graph_position = Vector2(4300.0, -80.0)
	s12a.scope_id = &"bm_sendaru_scope_opsi_a"
	s12a.max_executions = 1
	g.add_node(s12a)

	var s13a: TaskNodeResource = TaskNodeResource.new()
	s13a.id = &"s13a_task_reformasi"
	s13a.graph_position = Vector2(4580.0, -100.0)
	s13a.objectives.clear()
	s13a.objectives.append(_make_manual_obj(
		&"obj_sendaru_revoke_conscription",
		"Sahkan pencabutan surat tarik paksa desa dan buka daftar anggaran garnisun bersama Pangeran Cakra.",
		false
	))
	s13a.objectives.append(_make_manual_obj(
		&"obj_sendaru_coordinate_wira",
		"Susun jadwal giliran sukarelawan pengganti bersama Ksatria Wira agar pos perbatasan tetap terjaga.",
		false
	))
	g.add_node(s13a)

	var s14a_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	s14a_give.id = &"s14a_give_rewards"
	s14a_give.graph_position = Vector2(4960.0, -100.0)
	s14a_give.action = GiveTakeItemNodeResource.Action.GIVE
	s14a_give.items = {&"gold": 200, &"exp": 210, &"hi_potion": 2, &"bread_mila": 2}
	s14a_give._update_ports_from_data()
	g.add_node(s14a_give)

	var s15a_var: SetVariableNodeResource = _make_set_var(&"s15a_var_outcome", Vector2(5240.0, -100.0), &"bm_sendaru_outcome", "reformasi_wajib_militer_cakra")
	g.add_node(s15a_var)

	var s15a_f1: EventNodeResource = _make_flag_event(&"s15a_flag_reformasi", Vector2(5500.0, -100.0), &"bm_sendaru_reformasi_cakra", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s15a_f1)

	var s15a_f2: EventNodeResource = _make_flag_event(&"s15a_flag_barracks_thin", Vector2(5760.0, -100.0), &"bm_sendaru_barracks_thin_temp", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s15a_f2)

	var s15a_b1: EventNodeResource = _make_bond_event(&"s15a_bond_cakra", Vector2(6020.0, -100.0), &"npc_pangeran_cakra", 20)
	g.add_node(s15a_b1)

	var s15a_b2: EventNodeResource = _make_bond_event(&"s15a_bond_wira", Vector2(6280.0, -100.0), &"npc_ksatria_wira", 15)
	g.add_node(s15a_b2)

	var s15a_b3: EventNodeResource = _make_bond_event(&"s15a_bond_gandewa_minus", Vector2(6540.0, -100.0), &"npc_panglima_gandewa", -10)
	g.add_node(s15a_b3)

	var s16a: EndScopeNodeResource = EndScopeNodeResource.new()
	s16a.id = &"s16a_scope_end"
	s16a.graph_position = Vector2(6820.0, -100.0)
	s16a.scope_id = &"bm_sendaru_scope_opsi_a"
	g.add_node(s16a)

	# =========================================================================
	# CABANG OPSI B: Dukung Pasokan Cepat Panglima Gandewa
	# =========================================================================
	var s12b: StartScopeNodeResource = StartScopeNodeResource.new()
	s12b.id = &"s12b_scope_start"
	s12b.graph_position = Vector2(4300.0, 320.0)
	s12b.scope_id = &"bm_sendaru_scope_opsi_b"
	s12b.max_executions = 1
	g.add_node(s12b)

	var s13b: TaskNodeResource = TaskNodeResource.new()
	s13b.id = &"s13b_task_pasokan"
	s13b.graph_position = Vector2(4580.0, 300.0)
	s13b.objectives.clear()
	s13b.objectives.append(_make_manual_obj(
		&"obj_sendaru_sign_supply",
		"Sahkan pengiriman cepat ransum, kuda beban, dan baja menuju Benteng Sendaru bersama Panglima Agung Gandewa.",
		false
	))
	s13b.objectives.append(_make_manual_obj(
		&"obj_sendaru_lock_ledger",
		"Kunci pencairan anggaran darurat di meja Bendahara Utama Dananjaya agar barak Garda Surya dan perbatasan penuh.",
		false
	))
	g.add_node(s13b)

	var s14b_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	s14b_give.id = &"s14b_give_rewards"
	s14b_give.graph_position = Vector2(4960.0, 300.0)
	s14b_give.action = GiveTakeItemNodeResource.Action.GIVE
	s14b_give.items = {&"gold": 235, &"exp": 195, &"ore": 3, &"ether": 2}
	s14b_give._update_ports_from_data()
	g.add_node(s14b_give)

	var s15b_var: SetVariableNodeResource = _make_set_var(&"s15b_var_outcome", Vector2(5240.0, 300.0), &"bm_sendaru_outcome", "pasokan_cepat_gandewa")
	g.add_node(s15b_var)

	var s15b_f1: EventNodeResource = _make_flag_event(&"s15b_flag_pasokan", Vector2(5500.0, 300.0), &"bm_sendaru_pasokan_gandewa", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s15b_f1)

	var s15b_f2: EventNodeResource = _make_flag_event(&"s15b_flag_levy_heavy", Vector2(5760.0, 300.0), &"bm_sendaru_village_levy_heavy", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s15b_f2)

	var s15b_b1: EventNodeResource = _make_bond_event(&"s15b_bond_gandewa", Vector2(6020.0, 300.0), &"npc_panglima_gandewa", 20)
	g.add_node(s15b_b1)

	var s15b_b2: EventNodeResource = _make_bond_event(&"s15b_bond_dananjaya", Vector2(6280.0, 300.0), &"npc_bendahara_dananjaya", 15)
	g.add_node(s15b_b2)

	var s15b_b3: EventNodeResource = _make_bond_event(&"s15b_bond_cakra_minus", Vector2(6540.0, 300.0), &"npc_pangeran_cakra", -10)
	g.add_node(s15b_b3)

	var s16b: EndScopeNodeResource = EndScopeNodeResource.new()
	s16b.id = &"s16b_scope_end"
	s16b.graph_position = Vector2(6820.0, 300.0)
	s16b.scope_id = &"bm_sendaru_scope_opsi_b"
	g.add_node(s16b)

	# =========================================================================
	# KONVERGENSI & PENUTUP MISI
	# =========================================================================
	var s17: TextNodeResource = TextNodeResource.new()
	s17.id = &"s17_log_epilogue"
	s17.graph_position = Vector2(7180.0, 120.0)
	s17.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	s17.text_content = "Keputusan atas surat wajib militer dan logistik Benteng Sendaru telah ditetapkan di Ibu Kota. Keseimbangan antara kesiapan tembok perbatasan dan ketahanan hidup warga desa kini bergantung pada pilihan tersebut."
	g.add_node(s17)

	var s17b: EventNodeResource = _make_flag_event(&"s17b_flag_done", Vector2(7480.0, 120.0), &"bm_sendaru_done", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s17b)

	var s18: QuestNodeResource = QuestNodeResource.new()
	s18.id = &"s18_complete_quest"
	s18.graph_position = Vector2(7760.0, 120.0)
	s18.target_quest_id = QUEST_ID
	s18.action = QuestNodeResource.QuestAction.COMPLETE
	g.add_node(s18)

	var s19: EndNodeResource = EndNodeResource.new()
	s19.id = &"s19_end_complete"
	s19.graph_position = Vector2(8040.0, 120.0)
	g.add_node(s19)

	# =========================================================================
	# KONEKSI ANTAR NODE
	# =========================================================================
	g.add_connection(&"s00_start", 0, &"s01_context", 0)
	g.add_connection(&"s01_context", 0, &"s02_gate_stage17", 0)
	g.add_connection(&"s02_gate_stage17", 0, &"s03_log_intro", 0)
	g.add_connection(&"s02_gate_stage17", 1, &"s02_end_blocked", 0)
	g.add_connection(&"s03_log_intro", 0, &"s03b_flag_started", 0)
	g.add_connection(&"s03b_flag_started", 0, &"s04_task_arrival", 0)
	g.add_connection(&"s04_task_arrival", 0, &"s05_parallel_audit", 0)

	# Parallel -> 2 jalur audit -> Flag -> Synchronize (2/2)
	g.add_connection(&"s05_parallel_audit", 0, &"s06a_clue_garnisun", 0)
	g.add_connection(&"s05_parallel_audit", 1, &"s06b_clue_reformasi", 0)
	g.add_connection(&"s06a_clue_garnisun", 0, &"s06a_flag_garnisun", 0)
	g.add_connection(&"s06b_clue_reformasi", 0, &"s06b_flag_reformasi", 0)
	g.add_connection(&"s06a_flag_garnisun", 0, &"s07_sync_audit", 0)
	g.add_connection(&"s06b_flag_reformasi", 0, &"s07_sync_audit", 1)

	g.add_connection(&"s07_sync_audit", 0, &"s08_desc_verdict", 0)
	g.add_connection(&"s08_desc_verdict", 0, &"s09_flag_verdict", 0)
	g.add_connection(&"s09_flag_verdict", 0, &"s10_listen_choice", 0)
	g.add_connection(&"s10_listen_choice", 0, &"s11_switch_branch", 0)

	# Switch -> 2 cabang + Default fallback aman
	g.add_connection(&"s11_switch_branch", 0, &"s12a_scope_start", 0)
	g.add_connection(&"s11_switch_branch", 1, &"s12b_scope_start", 0)
	g.add_connection(&"s11_switch_branch", 2, &"s02_end_blocked", 0)

	# Rantai Opsi A (Reformasi Cakra)
	g.add_connection(&"s12a_scope_start", 0, &"s13a_task_reformasi", 0)
	g.add_connection(&"s13a_task_reformasi", 0, &"s14a_give_rewards", 0)
	g.add_connection(&"s14a_give_rewards", 0, &"s15a_var_outcome", 0)
	g.add_connection(&"s15a_var_outcome", 0, &"s15a_flag_reformasi", 0)
	g.add_connection(&"s15a_flag_reformasi", 0, &"s15a_flag_barracks_thin", 0)
	g.add_connection(&"s15a_flag_barracks_thin", 0, &"s15a_bond_cakra", 0)
	g.add_connection(&"s15a_bond_cakra", 0, &"s15a_bond_wira", 0)
	g.add_connection(&"s15a_bond_wira", 0, &"s15a_bond_gandewa_minus", 0)
	g.add_connection(&"s15a_bond_gandewa_minus", 0, &"s16a_scope_end", 0)
	g.add_connection(&"s16a_scope_end", 0, &"s17_log_epilogue", 0)

	# Rantai Opsi B (Pasokan Gandewa)
	g.add_connection(&"s12b_scope_start", 0, &"s13b_task_pasokan", 0)
	g.add_connection(&"s13b_task_pasokan", 0, &"s14b_give_rewards", 0)
	g.add_connection(&"s14b_give_rewards", 0, &"s15b_var_outcome", 0)
	g.add_connection(&"s15b_var_outcome", 0, &"s15b_flag_pasokan", 0)
	g.add_connection(&"s15b_flag_pasokan", 0, &"s15b_flag_levy_heavy", 0)
	g.add_connection(&"s15b_flag_levy_heavy", 0, &"s15b_bond_gandewa", 0)
	g.add_connection(&"s15b_bond_gandewa", 0, &"s15b_bond_dananjaya", 0)
	g.add_connection(&"s15b_bond_dananjaya", 0, &"s15b_bond_cakra_minus", 0)
	g.add_connection(&"s15b_bond_cakra_minus", 0, &"s16b_scope_end", 0)
	g.add_connection(&"s16b_scope_end", 0, &"s17_log_epilogue", 0)

	# Penutup
	g.add_connection(&"s17_log_epilogue", 0, &"s17b_flag_done", 0)
	g.add_connection(&"s17b_flag_done", 0, &"s18_complete_quest", 0)
	g.add_connection(&"s18_complete_quest", 0, &"s19_end_complete", 0)

	return g


func _validate_graph(graph: QuestGraphResource) -> int:
	var errors: int = 0
	for nid: Variant in graph.nodes.keys():
		var node: GraphNodeResource = graph.nodes[nid] as GraphNodeResource
		if node == null:
			push_error("[build_quest_sendaru] Node '%s' null." % str(nid))
			errors += 1
			continue
		var res_list: Array[ValidationResult] = node._validate({})
		for vr: ValidationResult in res_list:
			if vr.severity == ValidationResult.Severity.ERROR:
				push_error("[build_quest_sendaru] Validation ERROR pada %s: %s" % [str(vr.node_id), vr.message])
				errors += 1

	for c: Dictionary in graph.connections:
		var fn: StringName = c.get("from_node", &"") as StringName
		var fp: int = int(c.get("from_port", -1))
		var tn: StringName = c.get("to_node", &"") as StringName
		var tp: int = int(c.get("to_port", -1))
		if not graph.nodes.has(fn) or not graph.nodes.has(tn):
			push_error("[build_quest_sendaru] Koneksi menuju/dari node tidak ada: %s -> %s" % [str(fn), str(tn)])
			errors += 1
			continue
		var fnode: GraphNodeResource = graph.nodes[fn] as GraphNodeResource
		var tnode: GraphNodeResource = graph.nodes[tn] as GraphNodeResource
		if fp < 0 or fp >= fnode.output_ports.size():
			push_error("[build_quest_sendaru] Port keluar invalid: %s[%d] (max %d)" % [str(fn), fp, fnode.output_ports.size()])
			errors += 1
		if tp < 0 or tp >= tnode.input_ports.size():
			push_error("[build_quest_sendaru] Port masuk invalid: %s[%d] (max %d)" % [str(tn), tp, tnode.input_ports.size()])
			errors += 1
	return errors


func _make_manual_obj(obj_id: StringName, desc: String, optional: bool) -> ObjectiveResource:
	var o: ObjectiveResource = ObjectiveResource.new()
	o.id = obj_id
	o.description = desc
	o.trigger_type = ObjectiveResource.TriggerType.MANUAL
	o.is_optional = optional
	o.show_counter = false
	return o


func _make_location_obj(obj_id: StringName, desc: String, loc_id: String, optional: bool) -> ObjectiveResource:
	var o: ObjectiveResource = ObjectiveResource.new()
	o.id = obj_id
	o.description = desc
	o.trigger_type = ObjectiveResource.TriggerType.LOCATION_ENTER
	o.trigger_params = {"location_id": loc_id}
	o.is_optional = optional
	o.show_counter = false
	return o


func _make_parallel_port(pname: StringName) -> ParallelOutputPort:
	var p: ParallelOutputPort = ParallelOutputPort.new()
	p.port_name = pname
	p.condition = ConditionResource.new()
	p.condition.type = ConditionResource.ConditionType.BOOL
	p.condition.is_true = true
	return p


func _make_sync_input(pname: StringName) -> SynchronizeInputPort:
	var p: SynchronizeInputPort = SynchronizeInputPort.new()
	p.port_name = pname
	return p


func _make_sync_output(pname: StringName, pats: Array[int]) -> SynchronizeOutputPort:
	var p: SynchronizeOutputPort = SynchronizeOutputPort.new()
	p.port_name = pname
	p.patterns = pats.duplicate()
	p.condition = ConditionResource.new()
	p.condition.type = ConditionResource.ConditionType.BOOL
	p.condition.is_true = true
	return p


func _make_switch_case(val_str: String, pname: StringName) -> SwitchCasePort:
	var c: SwitchCasePort = SwitchCasePort.new()
	c.value_string = val_str
	c.port_name = pname
	return c


func _make_set_var(node_id: StringName, pos: Vector2, var_name: StringName, val_str: String) -> SetVariableNodeResource:
	var n: SetVariableNodeResource = SetVariableNodeResource.new()
	n.id = node_id
	n.graph_position = pos
	n.variable_name = var_name
	n.value_to_set_string = val_str
	n.operator = SetVariableNodeResource.Operator.SET
	return n


func _make_flag_event(
	node_id: StringName,
	pos: Vector2,
	flag_name: StringName,
	val_str: String,
	val_type: EventNodeResource.PayloadEntry.Type
) -> EventNodeResource:
	var ev: EventNodeResource = EventNodeResource.new()
	ev.id = node_id
	ev.graph_position = pos
	ev.event_name = &"lumina_set_flag"
	var e_flag: EventNodeResource.PayloadEntry = EventNodeResource.PayloadEntry.new()
	e_flag.key = &"flag"
	e_flag.value_string = String(flag_name)
	e_flag.value_type = EventNodeResource.PayloadEntry.Type.STRING
	var e_val: EventNodeResource.PayloadEntry = EventNodeResource.PayloadEntry.new()
	e_val.key = &"value"
	e_val.value_string = val_str
	e_val.value_type = val_type
	ev.payload_entries = [e_flag, e_val]
	return ev


func _make_bond_event(node_id: StringName, pos: Vector2, npc_id: StringName, delta: int) -> EventNodeResource:
	var ev: EventNodeResource = EventNodeResource.new()
	ev.id = node_id
	ev.graph_position = pos
	ev.event_name = &"lumina_add_bond"
	var e_npc: EventNodeResource.PayloadEntry = EventNodeResource.PayloadEntry.new()
	e_npc.key = &"npc_id"
	e_npc.value_string = String(npc_id)
	e_npc.value_type = EventNodeResource.PayloadEntry.Type.STRING
	var e_delta: EventNodeResource.PayloadEntry = EventNodeResource.PayloadEntry.new()
	e_delta.key = &"delta"
	e_delta.value_string = str(delta)
	e_delta.value_type = EventNodeResource.PayloadEntry.Type.INT
	ev.payload_entries = [e_npc, e_delta]
	return ev

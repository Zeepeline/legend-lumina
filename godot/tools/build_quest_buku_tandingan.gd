extends SceneTree
## Generator headless untuk graf Quest Weaver ke-5:
## "Buku Data Tandingan" (Rahasia Data Paku Segel: Kinanti x Rektor Seno x Ratu Wali Nirmala x Duta Soraya x Pangeran Cakra, 2 cabang).
##
## Jalankan:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/build_quest_buku_tandingan.gd

const OUTPUT_DIR: String = "res://data/quests_weaver"
const OUTPUT_PATH: String = "res://data/quests_weaver/buku_tandingan.quest"
const QUEST_ID: StringName = &"bm_buku_tandingan"


func _initialize() -> void:
	var ok: bool = _build_and_verify()
	quit(0 if ok else 1)


func _build_and_verify() -> bool:
	var abs_dir: String = ProjectSettings.globalize_path(OUTPUT_DIR)
	var mk_err: Error = DirAccess.make_dir_recursive_absolute(abs_dir)
	if mk_err != OK and mk_err != ERR_ALREADY_EXISTS:
		push_error("[build_quest_buku] Gagal membuat direktori %s (err=%d)" % [abs_dir, mk_err])
		return false

	var graph: QuestGraphResource = _build_graph()

	var saver: QWFormat.QuestGraphFormatSaver = QWFormat.QuestGraphFormatSaver.new()
	var save_err: Error = saver._save(graph, OUTPUT_PATH)
	if save_err != OK:
		push_error("[build_quest_buku] Gagal menyimpan %s (err=%d)" % [OUTPUT_PATH, save_err])
		return false

	var f: FileAccess = FileAccess.open(OUTPUT_PATH, FileAccess.READ)
	if f == null:
		push_error("[build_quest_buku] Gagal membaca balik %s" % OUTPUT_PATH)
		return false
	var raw_var: Variant = f.get_var(true)
	f.close()
	if not (raw_var is Dictionary):
		push_error("[build_quest_buku] Isi file .quest bukan Dictionary valid.")
		return false

	var loaded: QuestGraphResource = QuestGraphResource.new()
	loaded.from_dictionary(raw_var as Dictionary)

	if loaded.nodes.size() != graph.nodes.size():
		push_error("[build_quest_buku] Jumlah node round-trip tidak cocok (%d vs %d)." % [loaded.nodes.size(), graph.nodes.size()])
		return false
	if loaded.connections.size() != graph.connections.size():
		push_error("[build_quest_buku] Jumlah koneksi round-trip tidak cocok (%d vs %d)." % [loaded.connections.size(), graph.connections.size()])
		return false

	var err_count: int = _validate_graph(loaded)
	if err_count > 0:
		push_error("[build_quest_buku] Ditemukan %d error validasi pada graf %s." % [err_count, OUTPUT_PATH])
		return false

	print_rich("[color=green][build_quest_buku] OK[/color] Tersimpan: %s | nodes=%d | connections=%d | validation_errors=0" % [
		OUTPUT_PATH,
		loaded.nodes.size(),
		loaded.connections.size(),
	])
	return true


func _build_graph() -> QuestGraphResource:
	var g: QuestGraphResource = QuestGraphResource.new()
	g.editor_scroll_offset = Vector2.ZERO
	g.editor_zoom = 0.85

	# --- B00: Start ---
	var b00: StartNodeResource = StartNodeResource.new()
	b00.id = &"b00_start"
	b00.graph_position = Vector2(0.0, 220.0)
	b00.graph_category = "Misi Pilar Akademi & Takhta: Rahasia Data Paku Segel"
	g.add_node(b00)

	# --- B01: Quest Context ---
	var b01: QuestContextNodeResource = QuestContextNodeResource.new()
	b01.id = &"b01_context"
	b01.graph_position = Vector2(220.0, 180.0)
	b01.quest_type = QuestContextNodeResource.QuestType.SIDE
	b01.quest_id = QUEST_ID
	b01.quest_title = "Buku Data Tandingan"
	b01.quest_description = "Kinanti diam-diam menyusun buku data tandingan yang menautkan meredupnya lentera kota, laporan arsip tersegel Rektor Seno, dan catatan gejala Benua Timur milik Duta Soraya. Timbang antara keterbukaan penuh atau protokol riset terkendali."
	b01.log_on_start = "Kinanti mengajak mencocokkan kurva redup lentera Akademi dengan catatan pelabuhan Benua Timur di Ibu Kota. Rektor Seno dan Ratu Wali Nirmala mengingatkan bahaya kepanikan pasar bila data paku segel dibuka tanpa kendali."
	b01.rewards = [
		{"id": &"gold", "amount": 195, "linked_objective_id": &"", "description": "Imbalan penyusunan berkas data lentera dan segel lintas benua"},
		{"id": &"exp", "amount": 185, "linked_objective_id": &"", "description": "Pengalaman menimbang keterbukaan data ilmiah dan ketertiban rakyat"},
	]
	g.add_node(b01)

	# --- B02: Branch prasyarat story_stage >= 17 ---
	var b02: BranchNodeResource = BranchNodeResource.new()
	b02.id = &"b02_gate_stage17"
	b02.graph_position = Vector2(540.0, 180.0)
	b02.operator = BranchNodeResource.LogicOperator.AND
	b02.conditions.clear()
	var cond_stage: ConditionResource = ConditionResource.new()
	cond_stage.type = ConditionResource.ConditionType.CHECK_VARIABLE
	cond_stage.variable_name = &"story_stage"
	cond_stage.operator = ConditionResource.Operator.GREATER_OR_EQUAL
	cond_stage.expected_value_string = "17"
	b02.conditions.append(cond_stage)
	g.add_node(b02)

	var b_end_early: EndNodeResource = EndNodeResource.new()
	b_end_early.id = &"b02_end_blocked"
	b_end_early.graph_position = Vector2(860.0, 400.0)
	g.add_node(b_end_early)

	# --- B03: Log awal + flag bm_buku_started ---
	var b03: TextNodeResource = TextNodeResource.new()
	b03.id = &"b03_log_intro"
	b03.graph_position = Vector2(860.0, 140.0)
	b03.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	b03.text_content = "Buku catatan tandingan Kinanti menyimpan kurva redup pendar lentera lima tahun terakhir yang selama ini disegel di rak terdalam Akademi Cahaya dan Sumpah Sunyi Istana."
	g.add_node(b03)

	var b03b: EventNodeResource = _make_flag_event(&"b03b_flag_started", Vector2(1140.0, 140.0), &"bm_buku_started", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(b03b)

	# --- B04: TaskNode Fase 1 Pemeriksaan Buku Data Tandingan ---
	var b04: TaskNodeResource = TaskNodeResource.new()
	b04.id = &"b04_task_inspect"
	b04.graph_position = Vector2(1400.0, 120.0)
	b04.objectives.clear()
	b04.objectives.append(_make_location_obj(
		&"obj_buku_visit_kakademi",
		"Temui Kinanti di pelataran Kubah Kaca Distrik Akademi.",
		"kakademi",
		false
	))
	b04.objectives.append(_make_manual_obj(
		&"obj_buku_read_ledger",
		"Periksa buku data tandingan Kinanti yang menautkan kurva lentera kota dengan laporan gerbang.",
		false
	))
	g.add_node(b04)

	# --- B05: ParallelNode (2 Jalur Verifikasi: Akademi vs Ibu Kota) ---
	var b05: ParallelNodeResource = ParallelNodeResource.new()
	b05.id = &"b05_parallel_data"
	b05.graph_position = Vector2(1740.0, 120.0)
	b05.keep_listening = false
	b05.outputs.clear()
	b05.outputs.append(_make_parallel_port(&"Uji Lentera Akademi"))
	b05.outputs.append(_make_parallel_port(&"Catatan Benua Timur"))
	b05._update_ports_from_data()
	g.add_node(b05)

	# --- B06A / B06B: 2 TaskNode + Flag Petunjuk ---
	var b06a: TaskNodeResource = TaskNodeResource.new()
	b06a.id = &"b06a_clue_akademi"
	b06a.graph_position = Vector2(2080.0, 0.0)
	b06a.objectives.clear()
	b06a.objectives.append(_make_manual_obj(
		&"obj_buku_measure_lanterns",
		"Ukur penurunan pendar lentera Distrik Akademi dan dengarkan peringatan Rektor Seno soal risiko kepanikan pasar.",
		false
	))
	g.add_node(b06a)

	var b06a_flag: EventNodeResource = _make_flag_event(&"b06a_flag_akademi", Vector2(2400.0, 0.0), &"bm_buku_clue_akademi", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(b06a_flag)

	var b06b: TaskNodeResource = TaskNodeResource.new()
	b06b.id = &"b06b_clue_ibukota"
	b06b.graph_position = Vector2(2080.0, 260.0)
	b06b.objectives.clear()
	b06b.objectives.append(_make_location_obj(
		&"obj_buku_visit_ibukota",
		"Berangkat ke Ibu Kota Kerajaan untuk memeriksa catatan utusan dan sikap Istana.",
		"ibu_kota",
		false
	))
	b06b.objectives.append(_make_manual_obj(
		&"obj_buku_hear_soraya_nirmala",
		"Cocokkan catatan gejala redup kristal Benua Timur bersama Duta Soraya dan dengarkan pertimbangan Ratu Wali Nirmala.",
		false
	))
	g.add_node(b06b)

	var b06b_flag: EventNodeResource = _make_flag_event(&"b06b_flag_ibukota", Vector2(2400.0, 260.0), &"bm_buku_clue_ibukota", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(b06b_flag)

	# --- B07: SynchronizeNode (ALL_INPUTS 2/2) ---
	var b07: SynchronizeNodeResource = SynchronizeNodeResource.new()
	b07.id = &"b07_sync_data"
	b07.graph_position = Vector2(2700.0, 120.0)
	b07.keep_listening = false
	b07.logic_mode = SynchronizeNodeResource.LogicMode.EXCLUSIVE
	b07.inputs.clear()
	b07.inputs.append(_make_sync_input(&"Akademi Cahaya"))
	b07.inputs.append(_make_sync_input(&"Paviliun & Istana"))
	b07.outputs.clear()
	b07.outputs.append(_make_sync_output(&"Data Lintas Benua Utuh", [
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.REQUIRED,
	]))
	b07._update_ports_from_data()
	g.add_node(b07)

	# --- B08: TextNode (Deskripsi keputusan) ---
	var b08: TextNodeResource = TextNodeResource.new()
	b08.id = &"b08_desc_verdict"
	b08.graph_position = Vector2(3040.0, 120.0)
	b08.target_property = TextNodeResource.TextTarget.SET_QUEST_DESCRIPTION
	b08.text_content = "Data lentera Akademi dan catatan pelabuhan Benua Timur saling menguatkan. Pilih antara publikasi terbuka bersama Kinanti dan Pangeran Cakra, atau protokol riset terkendali bersama Rektor Seno dan Ratu Wali Nirmala."
	g.add_node(b08)

	# --- B09: EventNode (bm_buku_ready_for_verdict = true) ---
	var b09: EventNodeResource = _make_flag_event(&"b09_flag_verdict", Vector2(3340.0, 120.0), &"bm_buku_ready_for_verdict", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(b09)

	# --- B10: EventListenerNode (menunggu pilihan .dialogue) ---
	var b10: EventListenerNodeResource = EventListenerNodeResource.new()
	b10.id = &"b10_listen_choice"
	b10.graph_position = Vector2(3600.0, 120.0)
	b10.event_name = &"buku_verdict_selected"
	b10.use_simple_conditions = true
	b10.keep_listening = false
	b10.simple_conditions = [
		{"key": "choice", "op": EventListenerNodeResource.SimpleOperator.HAS, "value": ""},
	]
	g.add_node(b10)

	# --- B11: SwitchNode (buku_branch_choice -> opsi_a / opsi_b) ---
	var b11: SwitchNodeResource = SwitchNodeResource.new()
	b11.id = &"b11_switch_branch"
	b11.graph_position = Vector2(3940.0, 120.0)
	b11.variable_name = &"buku_branch_choice"
	b11.cases.clear()
	b11.cases.append(_make_switch_case("opsi_a", &"Opsi A: Publikasi Terbuka"))
	b11.cases.append(_make_switch_case("opsi_b", &"Opsi B: Protokol Terkendali"))
	b11._update_ports_from_data()
	g.add_node(b11)

	# =========================================================================
	# CABANG OPSI A: Publikasi Terbuka Bersama Kinanti & Pangeran Cakra
	# =========================================================================
	var b12a: StartScopeNodeResource = StartScopeNodeResource.new()
	b12a.id = &"b12a_scope_start"
	b12a.graph_position = Vector2(4300.0, -80.0)
	b12a.scope_id = &"bm_buku_scope_opsi_a"
	b12a.max_executions = 1
	g.add_node(b12a)

	var b13a: TaskNodeResource = TaskNodeResource.new()
	b13a.id = &"b13a_task_publish"
	b13a.graph_position = Vector2(4580.0, -100.0)
	b13a.objectives.clear()
	b13a.objectives.append(_make_manual_obj(
		&"obj_buku_share_cakra_kinanti",
		"Salin buku data tandingan bersama Kinanti dan sampaikan naskah terbuka bersama Pangeran Cakra.",
		false
	))
	b13a.objectives.append(_make_manual_obj(
		&"obj_buku_open_east_exchange",
		"Buka pertukaran catatan gejala paku segel secara terbuka dengan Duta Soraya.",
		false
	))
	g.add_node(b13a)

	var b14a_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	b14a_give.id = &"b14a_give_rewards"
	b14a_give.graph_position = Vector2(4960.0, -100.0)
	b14a_give.action = GiveTakeItemNodeResource.Action.GIVE
	b14a_give.items = {&"gold": 190, &"exp": 195, &"ether": 2, &"dew_moss_tonic": 1}
	b14a_give._update_ports_from_data()
	g.add_node(b14a_give)

	var b15a_var: SetVariableNodeResource = _make_set_var(&"b15a_var_outcome", Vector2(5240.0, -100.0), &"bm_buku_outcome", "publikasi_terbuka")
	g.add_node(b15a_var)

	var b15a_f1: EventNodeResource = _make_flag_event(&"b15a_flag_publikasi", Vector2(5500.0, -100.0), &"bm_buku_publikasi_terbuka", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(b15a_f1)

	var b15a_f2: EventNodeResource = _make_flag_event(&"b15a_flag_panic", Vector2(5760.0, -100.0), &"bm_buku_market_panic_temp", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(b15a_f2)

	var b15a_b1: EventNodeResource = _make_bond_event(&"b15a_bond_kinanti", Vector2(6020.0, -100.0), &"npc_kinanti", 20)
	g.add_node(b15a_b1)

	var b15a_b2: EventNodeResource = _make_bond_event(&"b15a_bond_cakra", Vector2(6280.0, -100.0), &"npc_pangeran_cakra", 15)
	g.add_node(b15a_b2)

	var b15a_b3: EventNodeResource = _make_bond_event(&"b15a_bond_soraya", Vector2(6540.0, -100.0), &"npc_duta_soraya", 15)
	g.add_node(b15a_b3)

	var b15a_b4: EventNodeResource = _make_bond_event(&"b15a_bond_seno_minus", Vector2(6800.0, -100.0), &"npc_seno", -10)
	g.add_node(b15a_b4)

	var b16a: EndScopeNodeResource = EndScopeNodeResource.new()
	b16a.id = &"b16a_scope_end"
	b16a.graph_position = Vector2(7080.0, -100.0)
	b16a.scope_id = &"bm_buku_scope_opsi_a"
	g.add_node(b16a)

	# =========================================================================
	# CABANG OPSI B: Protokol Terkendali Bersama Rektor Seno & Ratu Wali Nirmala
	# =========================================================================
	var b12b: StartScopeNodeResource = StartScopeNodeResource.new()
	b12b.id = &"b12b_scope_start"
	b12b.graph_position = Vector2(4300.0, 320.0)
	b12b.scope_id = &"bm_buku_scope_opsi_b"
	b12b.max_executions = 1
	g.add_node(b12b)

	var b13b: TaskNodeResource = TaskNodeResource.new()
	b13b.id = &"b13b_task_protocol"
	b13b.graph_position = Vector2(4580.0, 300.0)
	b13b.objectives.clear()
	b13b.objectives.append(_make_manual_obj(
		&"obj_buku_seal_archive",
		"Daftarkan buku data tandingan ke protokol riset terkendali bersama Rektor Seno dan Ratu Wali Nirmala.",
		false
	))
	b13b.objectives.append(_make_manual_obj(
		&"obj_buku_quiet_east_pact",
		"Jalankan pertukaran catatan senyap antara ruang arsip Akademi dan Duta Soraya tanpa memicu gejolak pasar.",
		false
	))
	g.add_node(b13b)

	var b14b_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	b14b_give.id = &"b14b_give_rewards"
	b14b_give.graph_position = Vector2(4960.0, 300.0)
	b14b_give.action = GiveTakeItemNodeResource.Action.GIVE
	b14b_give.items = {&"gold": 220, &"exp": 185, &"hi_potion": 2, &"shard": 1}
	b14b_give._update_ports_from_data()
	g.add_node(b14b_give)

	var b15b_var: SetVariableNodeResource = _make_set_var(&"b15b_var_outcome", Vector2(5240.0, 300.0), &"bm_buku_outcome", "protokol_terkendali")
	g.add_node(b15b_var)

	var b15b_f1: EventNodeResource = _make_flag_event(&"b15b_flag_protokol", Vector2(5500.0, 300.0), &"bm_buku_protokol_terkendali", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(b15b_f1)

	var b15b_f2: EventNodeResource = _make_flag_event(&"b15b_flag_kbawah_blind", Vector2(5760.0, 300.0), &"bm_buku_kbawah_kept_blind", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(b15b_f2)

	var b15b_b1: EventNodeResource = _make_bond_event(&"b15b_bond_seno", Vector2(6020.0, 300.0), &"npc_seno", 20)
	g.add_node(b15b_b1)

	var b15b_b2: EventNodeResource = _make_bond_event(&"b15b_bond_nirmala", Vector2(6280.0, 300.0), &"npc_wali_nirmala", 20)
	g.add_node(b15b_b2)

	var b15b_b3: EventNodeResource = _make_bond_event(&"b15b_bond_kinanti_minus", Vector2(6540.0, 300.0), &"npc_kinanti", -10)
	g.add_node(b15b_b3)

	var b16b: EndScopeNodeResource = EndScopeNodeResource.new()
	b16b.id = &"b16b_scope_end"
	b16b.graph_position = Vector2(7080.0, 300.0)
	b16b.scope_id = &"bm_buku_scope_opsi_b"
	g.add_node(b16b)

	# =========================================================================
	# KONVERGENSI & PENUTUP MISI
	# =========================================================================
	var b17: TextNodeResource = TextNodeResource.new()
	b17.id = &"b17_log_epilogue"
	b17.graph_position = Vector2(7440.0, 120.0)
	b17.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	b17.text_content = "Nasib buku data tandingan Kinanti telah ditentukan. Riset paku segel antara Akademi Cahaya dan Benua Timur kini melangkah maju dengan harga sosial yang berbeda bagi Kota Lumina dan Istana."
	g.add_node(b17)

	var b17b: EventNodeResource = _make_flag_event(&"b17b_flag_done", Vector2(7740.0, 120.0), &"bm_buku_done", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(b17b)

	var b18: QuestNodeResource = QuestNodeResource.new()
	b18.id = &"b18_complete_quest"
	b18.graph_position = Vector2(8020.0, 120.0)
	b18.target_quest_id = QUEST_ID
	b18.action = QuestNodeResource.QuestAction.COMPLETE
	g.add_node(b18)

	var b19: EndNodeResource = EndNodeResource.new()
	b19.id = &"b19_end_complete"
	b19.graph_position = Vector2(8300.0, 120.0)
	g.add_node(b19)

	# =========================================================================
	# KONEKSI ANTAR NODE
	# =========================================================================
	g.add_connection(&"b00_start", 0, &"b01_context", 0)
	g.add_connection(&"b01_context", 0, &"b02_gate_stage17", 0)
	g.add_connection(&"b02_gate_stage17", 0, &"b03_log_intro", 0)
	g.add_connection(&"b02_gate_stage17", 1, &"b02_end_blocked", 0)
	g.add_connection(&"b03_log_intro", 0, &"b03b_flag_started", 0)
	g.add_connection(&"b03b_flag_started", 0, &"b04_task_inspect", 0)
	g.add_connection(&"b04_task_inspect", 0, &"b05_parallel_data", 0)

	# Parallel -> 2 jalur data -> Flag -> Synchronize (2/2)
	g.add_connection(&"b05_parallel_data", 0, &"b06a_clue_akademi", 0)
	g.add_connection(&"b05_parallel_data", 1, &"b06b_clue_ibukota", 0)
	g.add_connection(&"b06a_clue_akademi", 0, &"b06a_flag_akademi", 0)
	g.add_connection(&"b06b_clue_ibukota", 0, &"b06b_flag_ibukota", 0)
	g.add_connection(&"b06a_flag_akademi", 0, &"b07_sync_data", 0)
	g.add_connection(&"b06b_flag_ibukota", 0, &"b07_sync_data", 1)

	g.add_connection(&"b07_sync_data", 0, &"b08_desc_verdict", 0)
	g.add_connection(&"b08_desc_verdict", 0, &"b09_flag_verdict", 0)
	g.add_connection(&"b09_flag_verdict", 0, &"b10_listen_choice", 0)
	g.add_connection(&"b10_listen_choice", 0, &"b11_switch_branch", 0)

	# Switch -> 2 cabang + Default fallback aman
	g.add_connection(&"b11_switch_branch", 0, &"b12a_scope_start", 0)
	g.add_connection(&"b11_switch_branch", 1, &"b12b_scope_start", 0)
	g.add_connection(&"b11_switch_branch", 2, &"b02_end_blocked", 0)

	# Rantai Opsi A (Publikasi Terbuka)
	g.add_connection(&"b12a_scope_start", 0, &"b13a_task_publish", 0)
	g.add_connection(&"b13a_task_publish", 0, &"b14a_give_rewards", 0)
	g.add_connection(&"b14a_give_rewards", 0, &"b15a_var_outcome", 0)
	g.add_connection(&"b15a_var_outcome", 0, &"b15a_flag_publikasi", 0)
	g.add_connection(&"b15a_flag_publikasi", 0, &"b15a_flag_panic", 0)
	g.add_connection(&"b15a_flag_panic", 0, &"b15a_bond_kinanti", 0)
	g.add_connection(&"b15a_bond_kinanti", 0, &"b15a_bond_cakra", 0)
	g.add_connection(&"b15a_bond_cakra", 0, &"b15a_bond_soraya", 0)
	g.add_connection(&"b15a_bond_soraya", 0, &"b15a_bond_seno_minus", 0)
	g.add_connection(&"b15a_bond_seno_minus", 0, &"b16a_scope_end", 0)
	g.add_connection(&"b16a_scope_end", 0, &"b17_log_epilogue", 0)

	# Rantai Opsi B (Protokol Terkendali)
	g.add_connection(&"b12b_scope_start", 0, &"b13b_task_protocol", 0)
	g.add_connection(&"b13b_task_protocol", 0, &"b14b_give_rewards", 0)
	g.add_connection(&"b14b_give_rewards", 0, &"b15b_var_outcome", 0)
	g.add_connection(&"b15b_var_outcome", 0, &"b15b_flag_protokol", 0)
	g.add_connection(&"b15b_flag_protokol", 0, &"b15b_flag_kbawah_blind", 0)
	g.add_connection(&"b15b_flag_kbawah_blind", 0, &"b15b_bond_seno", 0)
	g.add_connection(&"b15b_bond_seno", 0, &"b15b_bond_nirmala", 0)
	g.add_connection(&"b15b_bond_nirmala", 0, &"b15b_bond_kinanti_minus", 0)
	g.add_connection(&"b15b_bond_kinanti_minus", 0, &"b16b_scope_end", 0)
	g.add_connection(&"b16b_scope_end", 0, &"b17_log_epilogue", 0)

	# Penutup
	g.add_connection(&"b17_log_epilogue", 0, &"b17b_flag_done", 0)
	g.add_connection(&"b17b_flag_done", 0, &"b18_complete_quest", 0)
	g.add_connection(&"b18_complete_quest", 0, &"b19_end_complete", 0)

	return g


func _validate_graph(graph: QuestGraphResource) -> int:
	var errors: int = 0
	for nid: Variant in graph.nodes.keys():
		var node: GraphNodeResource = graph.nodes[nid] as GraphNodeResource
		if node == null:
			push_error("[build_quest_buku] Node '%s' null." % str(nid))
			errors += 1
			continue
		var res_list: Array[ValidationResult] = node._validate({})
		for vr: ValidationResult in res_list:
			if vr.severity == ValidationResult.Severity.ERROR:
				push_error("[build_quest_buku] Validation ERROR pada %s: %s" % [str(vr.node_id), vr.message])
				errors += 1

	for c: Dictionary in graph.connections:
		var fn: StringName = c.get("from_node", &"") as StringName
		var fp: int = int(c.get("from_port", -1))
		var tn: StringName = c.get("to_node", &"") as StringName
		var tp: int = int(c.get("to_port", -1))
		if not graph.nodes.has(fn) or not graph.nodes.has(tn):
			push_error("[build_quest_buku] Koneksi menuju/dari node tidak ada: %s -> %s" % [str(fn), str(tn)])
			errors += 1
			continue
		var fnode: GraphNodeResource = graph.nodes[fn] as GraphNodeResource
		var tnode: GraphNodeResource = graph.nodes[tn] as GraphNodeResource
		if fp < 0 or fp >= fnode.output_ports.size():
			push_error("[build_quest_buku] Port keluar invalid: %s[%d] (max %d)" % [str(fn), fp, fnode.output_ports.size()])
			errors += 1
		if tp < 0 or tp >= tnode.input_ports.size():
			push_error("[build_quest_buku] Port masuk invalid: %s[%d] (max %d)" % [str(tn), tp, tnode.input_ports.size()])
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

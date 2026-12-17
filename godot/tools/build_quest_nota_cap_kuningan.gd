extends SceneTree
## Generator headless untuk graf Quest Weaver ke-4:
## "Nota di Balik Cap Kuningan" (Politik Anggaran Kota & Gerbang: Wakil Dewan Widya x Kapten Bratasena x Saudagar Prawira, 2 cabang).
##
## Jalankan:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/build_quest_nota_cap_kuningan.gd

const OUTPUT_DIR: String = "res://data/quests_weaver"
const OUTPUT_PATH: String = "res://data/quests_weaver/nota_cap_kuningan.quest"
const QUEST_ID: StringName = &"bm_nota_cap_kuningan"


func _initialize() -> void:
	var ok: bool = _build_and_verify()
	quit(0 if ok else 1)


func _build_and_verify() -> bool:
	var abs_dir: String = ProjectSettings.globalize_path(OUTPUT_DIR)
	var mk_err: Error = DirAccess.make_dir_recursive_absolute(abs_dir)
	if mk_err != OK and mk_err != ERR_ALREADY_EXISTS:
		push_error("[build_quest_nota] Gagal membuat direktori %s (err=%d)" % [abs_dir, mk_err])
		return false

	var graph: QuestGraphResource = _build_graph()

	var saver: QWFormat.QuestGraphFormatSaver = QWFormat.QuestGraphFormatSaver.new()
	var save_err: Error = saver._save(graph, OUTPUT_PATH)
	if save_err != OK:
		push_error("[build_quest_nota] Gagal menyimpan %s (err=%d)" % [OUTPUT_PATH, save_err])
		return false

	var f: FileAccess = FileAccess.open(OUTPUT_PATH, FileAccess.READ)
	if f == null:
		push_error("[build_quest_nota] Gagal membaca balik %s" % OUTPUT_PATH)
		return false
	var raw_var: Variant = f.get_var(true)
	f.close()
	if not (raw_var is Dictionary):
		push_error("[build_quest_nota] Isi file .quest bukan Dictionary valid.")
		return false

	var loaded: QuestGraphResource = QuestGraphResource.new()
	loaded.from_dictionary(raw_var as Dictionary)

	if loaded.nodes.size() != graph.nodes.size():
		push_error("[build_quest_nota] Jumlah node round-trip tidak cocok (%d vs %d)." % [loaded.nodes.size(), graph.nodes.size()])
		return false
	if loaded.connections.size() != graph.connections.size():
		push_error("[build_quest_nota] Jumlah koneksi round-trip tidak cocok (%d vs %d)." % [loaded.connections.size(), graph.connections.size()])
		return false

	var err_count: int = _validate_graph(loaded)
	if err_count > 0:
		push_error("[build_quest_nota] Ditemukan %d error validasi pada graf %s." % [err_count, OUTPUT_PATH])
		return false

	print_rich("[color=green][build_quest_nota] OK[/color] Tersimpan: %s | nodes=%d | connections=%d | validation_errors=0" % [
		OUTPUT_PATH,
		loaded.nodes.size(),
		loaded.connections.size(),
	])
	return true


func _build_graph() -> QuestGraphResource:
	var g: QuestGraphResource = QuestGraphResource.new()
	g.editor_scroll_offset = Vector2.ZERO
	g.editor_zoom = 0.85

	# --- N00: Start ---
	var n00: StartNodeResource = StartNodeResource.new()
	n00.id = &"n00_start"
	n00.graph_position = Vector2(0.0, 220.0)
	n00.graph_category = "Misi Pilar Kota: Politik Anggaran & Gerbang"
	g.add_node(n00)

	# --- N01: Quest Context ---
	var n01: QuestContextNodeResource = QuestContextNodeResource.new()
	n01.id = &"n01_context"
	n01.graph_position = Vector2(220.0, 180.0)
	n01.quest_type = QuestContextNodeResource.QuestType.SIDE
	n01.quest_id = QUEST_ID
	n01.quest_title = "Nota di Balik Cap Kuningan"
	n01.quest_description = "Kurir pembawa perpanjangan nota utang lunak antara Balai Dewan dan Serikat Dagang dicegat di dekat Gerbang Kota. Di balik cap kuningan Wakil Dewan Widya terselip klausul jalur cepat tanpa bongkar bagi peti khusus Serikat."
	n01.log_on_start = "Sebuah amplop bersegel kuningan jatuh dari tangan kurir malam di perbatasan Distrik Permukiman dan Gerbang Kota. Dengarkan alasan Wakil Dewan Widya dan cocokkan buku pos Kapten Bratasena sebelum menentukan nasib nota tersebut."
	n01.rewards = [
		{"id": &"gold", "amount": 180, "linked_objective_id": &"", "description": "Upah penyelesaian sengketa nota anggaran Balai Dewan"},
		{"id": &"exp", "amount": 165, "linked_objective_id": &"", "description": "Pengalaman menimbang politik anggaran dan keamanan gerbang kota"},
	]
	g.add_node(n01)

	# --- N02: Branch prasyarat story_stage >= 17 (Bab 5 Kota Lumina) ---
	var n02: BranchNodeResource = BranchNodeResource.new()
	n02.id = &"n02_gate_stage17"
	n02.graph_position = Vector2(540.0, 180.0)
	n02.operator = BranchNodeResource.LogicOperator.AND
	n02.conditions.clear()
	var cond_stage: ConditionResource = ConditionResource.new()
	cond_stage.type = ConditionResource.ConditionType.CHECK_VARIABLE
	cond_stage.variable_name = &"story_stage"
	cond_stage.operator = ConditionResource.Operator.GREATER_OR_EQUAL
	cond_stage.expected_value_string = "17"
	n02.conditions.append(cond_stage)
	g.add_node(n02)

	var n_end_early: EndNodeResource = EndNodeResource.new()
	n_end_early.id = &"n02_end_blocked"
	n_end_early.graph_position = Vector2(860.0, 400.0)
	g.add_node(n_end_early)

	# --- N03: Log awal + flag bm_nota_started ---
	var n03: TextNodeResource = TextNodeResource.new()
	n03.id = &"n03_log_intro"
	n03.graph_position = Vector2(860.0, 140.0)
	n03.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	n03.text_content = "Kas Kota Lumina menipis di bawah tagihan penuh Bendahara Dananjaya. Nota utang lunak bersegel kuningan milik Wakil Dewan Widya ternyata menyimpan klausul jalur cepat tanpa bongkar untuk peti khusus Serikat Dagang."
	g.add_node(n03)

	var n03b: EventNodeResource = _make_flag_event(&"n03b_flag_started", Vector2(1140.0, 140.0), &"bm_nota_started", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n03b)

	# --- N04: TaskNode Fase 1 Penyegatan & Pemeriksaan Nota ---
	var n04: TaskNodeResource = TaskNodeResource.new()
	n04.id = &"n04_task_intercept"
	n04.graph_position = Vector2(1400.0, 120.0)
	n04.objectives.clear()
	n04.objectives.append(_make_location_obj(
		&"obj_nota_visit_kpermukiman",
		"Datangi pelataran Balai Dewan di Distrik Permukiman.",
		"kpermukiman",
		false
	))
	n04.objectives.append(_make_manual_obj(
		&"obj_nota_intercept_courier",
		"Cegat kurir pembawa perpanjangan nota utang di dekat jembatan perbatasan gerbang.",
		false
	))
	n04.objectives.append(_make_manual_obj(
		&"obj_nota_read_clause",
		"Periksa cap kuningan dan klausul jalur cepat tanpa bongkar pada lembar belakang nota.",
		false
	))
	g.add_node(n04)

	# --- N05: ParallelNode (2 Perspektif Kunci: Balai Dewan vs Gerbang Kota) ---
	var n05: ParallelNodeResource = ParallelNodeResource.new()
	n05.id = &"n05_parallel_views"
	n05.graph_position = Vector2(1740.0, 120.0)
	n05.keep_listening = false
	n05.outputs.clear()
	n05.outputs.append(_make_parallel_port(&"Dengar Pembelaan Widya"))
	n05.outputs.append(_make_parallel_port(&"Cocokkan Pos Bratasena"))
	n05._update_ports_from_data()
	g.add_node(n05)

	# --- N06A / N06B: 2 TaskNode + Flag Petunjuk ---
	var n06a: TaskNodeResource = TaskNodeResource.new()
	n06a.id = &"n06a_clue_widya"
	n06a.graph_position = Vector2(2080.0, 0.0)
	n06a.objectives.clear()
	n06a.objectives.append(_make_manual_obj(
		&"obj_nota_hear_widya",
		"Dengarkan pembelaan Wakil Dewan Widya soal gaji penjaga gerbang, subsidi gandum, dan ancaman ambil alih hukum militer.",
		false
	))
	g.add_node(n06a)

	var n06a_flag: EventNodeResource = _make_flag_event(&"n06a_flag_widya", Vector2(2400.0, 0.0), &"bm_nota_clue_widya", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n06a_flag)

	var n06b: TaskNodeResource = TaskNodeResource.new()
	n06b.id = &"n06b_clue_bratasena"
	n06b.graph_position = Vector2(2080.0, 260.0)
	n06b.objectives.clear()
	n06b.objectives.append(_make_location_obj(
		&"obj_nota_visit_kgate",
		"Datangi Pos Gerbang Seribu Lentera di Gerbang Kota.",
		"kgate",
		false
	))
	n06b.objectives.append(_make_manual_obj(
		&"obj_nota_hear_bratasena",
		"Cocokkan daftar peti jalur cepat Serikat dengan buku jaga Kapten Bratasena.",
		false
	))
	g.add_node(n06b)

	var n06b_flag: EventNodeResource = _make_flag_event(&"n06b_flag_bratasena", Vector2(2400.0, 260.0), &"bm_nota_clue_bratasena", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n06b_flag)

	# --- N07: SynchronizeNode (ALL_INPUTS 2/2) ---
	var n07: SynchronizeNodeResource = SynchronizeNodeResource.new()
	n07.id = &"n07_sync_views"
	n07.graph_position = Vector2(2700.0, 120.0)
	n07.keep_listening = false
	n07.logic_mode = SynchronizeNodeResource.LogicMode.EXCLUSIVE
	n07.inputs.clear()
	n07.inputs.append(_make_sync_input(&"Balai Dewan"))
	n07.inputs.append(_make_sync_input(&"Gerbang Kota"))
	n07.outputs.clear()
	n07.outputs.append(_make_sync_output(&"Kedua Sisi Terdengar", [
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.REQUIRED,
	]))
	n07._update_ports_from_data()
	g.add_node(n07)

	# --- N08: TextNode (Deskripsi keputusan) ---
	var n08: TextNodeResource = TextNodeResource.new()
	n08.id = &"n08_desc_verdict"
	n08.graph_position = Vector2(3040.0, 120.0)
	n08.target_property = TextNodeResource.TextTarget.SET_QUEST_DESCRIPTION
	n08.text_content = "Kedua sisi telah berbicara: nota utang lunak menyelamatkan gaji penjaga gerbang dan subsidi gandum, namun membuka celah peti kristal gelap lewat tanpa bongkar. Putuskan apakah nota dikembalikan diam-diam kepada Wakil Dewan Widya atau salinan klausulnya diserahkan kepada Kapten Bratasena."
	g.add_node(n08)

	# --- N09: EventNode (bm_nota_ready_for_verdict = true) ---
	var n09: EventNodeResource = _make_flag_event(&"n09_flag_verdict", Vector2(3340.0, 120.0), &"bm_nota_ready_for_verdict", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n09)

	# --- N10: EventListenerNode (menunggu pilihan .dialogue) ---
	var n10: EventListenerNodeResource = EventListenerNodeResource.new()
	n10.id = &"n10_listen_choice"
	n10.graph_position = Vector2(3600.0, 120.0)
	n10.event_name = &"nota_verdict_selected"
	n10.use_simple_conditions = true
	n10.keep_listening = false
	n10.simple_conditions = [
		{"key": "choice", "op": EventListenerNodeResource.SimpleOperator.HAS, "value": ""},
	]
	g.add_node(n10)

	# --- N11: SwitchNode (nota_branch_choice -> opsi_a / opsi_b) ---
	var n11: SwitchNodeResource = SwitchNodeResource.new()
	n11.id = &"n11_switch_branch"
	n11.graph_position = Vector2(3940.0, 120.0)
	n11.variable_name = &"nota_branch_choice"
	n11.cases.clear()
	n11.cases.append(_make_switch_case("opsi_a", &"Opsi A: Kembalikan ke Widya"))
	n11.cases.append(_make_switch_case("opsi_b", &"Opsi B: Serahkan ke Bratasena"))
	n11._update_ports_from_data()
	g.add_node(n11)

	# =========================================================================
	# CABANG OPSI A: Kembalikan Diam-Diam ke Wakil Dewan Widya
	# =========================================================================
	var n12a: StartScopeNodeResource = StartScopeNodeResource.new()
	n12a.id = &"n12a_scope_start"
	n12a.graph_position = Vector2(4300.0, -80.0)
	n12a.scope_id = &"bm_nota_scope_opsi_a"
	n12a.max_executions = 1
	g.add_node(n12a)

	var n13a: TaskNodeResource = TaskNodeResource.new()
	n13a.id = &"n13a_task_widya"
	n13a.graph_position = Vector2(4580.0, -100.0)
	n13a.objectives.clear()
	n13a.objectives.append(_make_manual_obj(
		&"obj_nota_return_widya",
		"Kembalikan nota perpanjangan utang secara diam-diam kepada Wakil Dewan Widya di Balai Dewan.",
		false
	))
	n13a.objectives.append(_make_manual_obj(
		&"obj_nota_confirm_payroll",
		"Pastikan pencairan gaji penjaga gerbang dan subsidi gandum berjalan tanpa kegaduhan publik.",
		false
	))
	g.add_node(n13a)

	var n14a_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	n14a_give.id = &"n14a_give_rewards"
	n14a_give.graph_position = Vector2(4960.0, -100.0)
	n14a_give.action = GiveTakeItemNodeResource.Action.GIVE
	n14a_give.items = {&"gold": 210, &"exp": 170, &"bread_mila": 2, &"ether": 1}
	n14a_give._update_ports_from_data()
	g.add_node(n14a_give)

	var n15a_var: SetVariableNodeResource = _make_set_var(&"n15a_var_outcome", Vector2(5240.0, -100.0), &"bm_nota_outcome", "widya_diam_kas_aman")
	g.add_node(n15a_var)

	var n15a_f1: EventNodeResource = _make_flag_event(&"n15a_flag_widya_diam", Vector2(5500.0, -100.0), &"bm_nota_widya_diam", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n15a_f1)

	var n15a_f2: EventNodeResource = _make_flag_event(&"n15a_flag_crystal_slipped", Vector2(5760.0, -100.0), &"bm_nota_crystal_slipped", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n15a_f2)

	var n15a_b1: EventNodeResource = _make_bond_event(&"n15a_bond_widya", Vector2(6020.0, -100.0), &"npc_dewan_widya", 20)
	g.add_node(n15a_b1)

	var n15a_b2: EventNodeResource = _make_bond_event(&"n15a_bond_prawira", Vector2(6280.0, -100.0), &"npc_prawira", 10)
	g.add_node(n15a_b2)

	var n16a: EndScopeNodeResource = EndScopeNodeResource.new()
	n16a.id = &"n16a_scope_end"
	n16a.graph_position = Vector2(6560.0, -100.0)
	n16a.scope_id = &"bm_nota_scope_opsi_a"
	g.add_node(n16a)

	# =========================================================================
	# CABANG OPSI B: Serahkan Salinan Klausul ke Kapten Bratasena
	# =========================================================================
	var n12b: StartScopeNodeResource = StartScopeNodeResource.new()
	n12b.id = &"n12b_scope_start"
	n12b.graph_position = Vector2(4300.0, 320.0)
	n12b.scope_id = &"bm_nota_scope_opsi_b"
	n12b.max_executions = 1
	g.add_node(n12b)

	var n13b: TaskNodeResource = TaskNodeResource.new()
	n13b.id = &"n13b_task_bratasena"
	n13b.graph_position = Vector2(4580.0, 300.0)
	n13b.objectives.clear()
	n13b.objectives.append(_make_manual_obj(
		&"obj_nota_handover_bratasena",
		"Serahkan salinan klausul jalur cepat tanpa bongkar kepada Kapten Bratasena di Gerbang Kota.",
		false
	))
	n13b.objectives.append(_make_manual_obj(
		&"obj_nota_seal_crates",
		"Dampingi penyegelan peti kristal gelap Serikat sebelum meninggalkan pos pemeriksaan gerbang.",
		false
	))
	g.add_node(n13b)

	var n14b_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	n14b_give.id = &"n14b_give_rewards"
	n14b_give.graph_position = Vector2(4960.0, 300.0)
	n14b_give.action = GiveTakeItemNodeResource.Action.GIVE
	n14b_give.items = {&"gold": 175, &"exp": 190, &"hi_potion": 2, &"shard": 1}
	n14b_give._update_ports_from_data()
	g.add_node(n14b_give)

	var n15b_var: SetVariableNodeResource = _make_set_var(&"n15b_var_outcome", Vector2(5240.0, 300.0), &"bm_nota_outcome", "bratasena_buka_peti_gelap")
	g.add_node(n15b_var)

	var n15b_f1: EventNodeResource = _make_flag_event(&"n15b_flag_bratasena_buka", Vector2(5500.0, 300.0), &"bm_nota_bratasena_buka", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n15b_f1)

	var n15b_f2: EventNodeResource = _make_flag_event(&"n15b_flag_loan_frozen", Vector2(5760.0, 300.0), &"bm_nota_serikat_loan_frozen", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n15b_f2)

	var n15b_b1: EventNodeResource = _make_bond_event(&"n15b_bond_bratasena", Vector2(6020.0, 300.0), &"npc_bratasena", 20)
	g.add_node(n15b_b1)

	var n15b_b2: EventNodeResource = _make_bond_event(&"n15b_bond_widya_minus", Vector2(6280.0, 300.0), &"npc_dewan_widya", -10)
	g.add_node(n15b_b2)

	var n16b: EndScopeNodeResource = EndScopeNodeResource.new()
	n16b.id = &"n16b_scope_end"
	n16b.graph_position = Vector2(6560.0, 300.0)
	n16b.scope_id = &"bm_nota_scope_opsi_b"
	g.add_node(n16b)

	# =========================================================================
	# KONVERGENSI & PENUTUP MISI
	# =========================================================================
	var n17: TextNodeResource = TextNodeResource.new()
	n17.id = &"n17_log_epilogue"
	n17.graph_position = Vector2(6920.0, 120.0)
	n17.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	n17.text_content = "Nasib nota bersegel kuningan antara Balai Dewan dan Serikat Dagang telah diputuskan. Pilihannya akan langsung membentuk kas Kota Lumina dan ketatnya jalur logistik menuju Benteng Sendaru."
	g.add_node(n17)

	var n17b: EventNodeResource = _make_flag_event(&"n17b_flag_done", Vector2(7220.0, 120.0), &"bm_nota_done", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n17b)

	var n18: QuestNodeResource = QuestNodeResource.new()
	n18.id = &"n18_complete_quest"
	n18.graph_position = Vector2(7500.0, 120.0)
	n18.target_quest_id = QUEST_ID
	n18.action = QuestNodeResource.QuestAction.COMPLETE
	g.add_node(n18)

	var n19: EndNodeResource = EndNodeResource.new()
	n19.id = &"n19_end_complete"
	n19.graph_position = Vector2(7780.0, 120.0)
	g.add_node(n19)

	# =========================================================================
	# KONEKSI ANTAR NODE
	# =========================================================================
	g.add_connection(&"n00_start", 0, &"n01_context", 0)
	g.add_connection(&"n01_context", 0, &"n02_gate_stage17", 0)
	g.add_connection(&"n02_gate_stage17", 0, &"n03_log_intro", 0)
	g.add_connection(&"n02_gate_stage17", 1, &"n02_end_blocked", 0)
	g.add_connection(&"n03_log_intro", 0, &"n03b_flag_started", 0)
	g.add_connection(&"n03b_flag_started", 0, &"n04_task_intercept", 0)
	g.add_connection(&"n04_task_intercept", 0, &"n05_parallel_views", 0)

	# Parallel -> 2 perspektif -> Flag -> Synchronize (2/2)
	g.add_connection(&"n05_parallel_views", 0, &"n06a_clue_widya", 0)
	g.add_connection(&"n05_parallel_views", 1, &"n06b_clue_bratasena", 0)
	g.add_connection(&"n06a_clue_widya", 0, &"n06a_flag_widya", 0)
	g.add_connection(&"n06b_clue_bratasena", 0, &"n06b_flag_bratasena", 0)
	g.add_connection(&"n06a_flag_widya", 0, &"n07_sync_views", 0)
	g.add_connection(&"n06b_flag_bratasena", 0, &"n07_sync_views", 1)

	g.add_connection(&"n07_sync_views", 0, &"n08_desc_verdict", 0)
	g.add_connection(&"n08_desc_verdict", 0, &"n09_flag_verdict", 0)
	g.add_connection(&"n09_flag_verdict", 0, &"n10_listen_choice", 0)
	g.add_connection(&"n10_listen_choice", 0, &"n11_switch_branch", 0)

	# Switch -> 2 cabang + Default fallback aman
	g.add_connection(&"n11_switch_branch", 0, &"n12a_scope_start", 0)
	g.add_connection(&"n11_switch_branch", 1, &"n12b_scope_start", 0)
	g.add_connection(&"n11_switch_branch", 2, &"n02_end_blocked", 0)

	# Rantai Opsi A (Widya Diam)
	g.add_connection(&"n12a_scope_start", 0, &"n13a_task_widya", 0)
	g.add_connection(&"n13a_task_widya", 0, &"n14a_give_rewards", 0)
	g.add_connection(&"n14a_give_rewards", 0, &"n15a_var_outcome", 0)
	g.add_connection(&"n15a_var_outcome", 0, &"n15a_flag_widya_diam", 0)
	g.add_connection(&"n15a_flag_widya_diam", 0, &"n15a_flag_crystal_slipped", 0)
	g.add_connection(&"n15a_flag_crystal_slipped", 0, &"n15a_bond_widya", 0)
	g.add_connection(&"n15a_bond_widya", 0, &"n15a_bond_prawira", 0)
	g.add_connection(&"n15a_bond_prawira", 0, &"n16a_scope_end", 0)
	g.add_connection(&"n16a_scope_end", 0, &"n17_log_epilogue", 0)

	# Rantai Opsi B (Bratasena Buka)
	g.add_connection(&"n12b_scope_start", 0, &"n13b_task_bratasena", 0)
	g.add_connection(&"n13b_task_bratasena", 0, &"n14b_give_rewards", 0)
	g.add_connection(&"n14b_give_rewards", 0, &"n15b_var_outcome", 0)
	g.add_connection(&"n15b_var_outcome", 0, &"n15b_flag_bratasena_buka", 0)
	g.add_connection(&"n15b_flag_bratasena_buka", 0, &"n15b_flag_loan_frozen", 0)
	g.add_connection(&"n15b_flag_loan_frozen", 0, &"n15b_bond_bratasena", 0)
	g.add_connection(&"n15b_bond_bratasena", 0, &"n15b_bond_widya_minus", 0)
	g.add_connection(&"n15b_bond_widya_minus", 0, &"n16b_scope_end", 0)
	g.add_connection(&"n16b_scope_end", 0, &"n17_log_epilogue", 0)

	# Penutup
	g.add_connection(&"n17_log_epilogue", 0, &"n17b_flag_done", 0)
	g.add_connection(&"n17b_flag_done", 0, &"n18_complete_quest", 0)
	g.add_connection(&"n18_complete_quest", 0, &"n19_end_complete", 0)

	return g


func _validate_graph(graph: QuestGraphResource) -> int:
	var errors: int = 0
	for nid: Variant in graph.nodes.keys():
		var node: GraphNodeResource = graph.nodes[nid] as GraphNodeResource
		if node == null:
			push_error("[build_quest_nota] Node '%s' null." % str(nid))
			errors += 1
			continue
		var res_list: Array[ValidationResult] = node._validate({})
		for vr: ValidationResult in res_list:
			if vr.severity == ValidationResult.Severity.ERROR:
				push_error("[build_quest_nota] Validation ERROR pada %s: %s" % [str(vr.node_id), vr.message])
				errors += 1

	for c: Dictionary in graph.connections:
		var fn: StringName = c.get("from_node", &"") as StringName
		var fp: int = int(c.get("from_port", -1))
		var tn: StringName = c.get("to_node", &"") as StringName
		var tp: int = int(c.get("to_port", -1))
		if not graph.nodes.has(fn) or not graph.nodes.has(tn):
			push_error("[build_quest_nota] Koneksi menuju/dari node tidak ada: %s -> %s" % [str(fn), str(tn)])
			errors += 1
			continue
		var fnode: GraphNodeResource = graph.nodes[fn] as GraphNodeResource
		var tnode: GraphNodeResource = graph.nodes[tn] as GraphNodeResource
		if fp < 0 or fp >= fnode.output_ports.size():
			push_error("[build_quest_nota] Port keluar invalid: %s[%d] (max %d)" % [str(fn), fp, fnode.output_ports.size()])
			errors += 1
		if tp < 0 or tp >= tnode.input_ports.size():
			push_error("[build_quest_nota] Port masuk invalid: %s[%d] (max %d)" % [str(tn), tp, tnode.input_ports.size()])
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

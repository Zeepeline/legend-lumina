extends SceneTree
## Generator headless untuk graf purwarupa Quest Weaver pertama Legenda Lumina:
## "Karung Tak Bernomor" (Benang Merah 1: Pangan & Pajak, 3 cabang keputusan).
##
## Jalankan:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/build_quest_karung_tak_bernomor.gd

const OUTPUT_DIR: String = "res://data/quests_weaver"
const OUTPUT_PATH: String = "res://data/quests_weaver/karung_tak_bernomor.quest"
const QUEST_ID: StringName = &"bm1_karung_tak_bernomor"


func _initialize() -> void:
	var ok: bool = _build_and_verify()
	quit(0 if ok else 1)


func _build_and_verify() -> bool:
	var abs_dir: String = ProjectSettings.globalize_path(OUTPUT_DIR)
	var mk_err: Error = DirAccess.make_dir_recursive_absolute(abs_dir)
	if mk_err != OK and mk_err != ERR_ALREADY_EXISTS:
		push_error("[build_quest_ktb] Gagal membuat direktori %s (err=%d)" % [abs_dir, mk_err])
		return false

	var graph: QuestGraphResource = _build_graph()

	# Simpan dalam format biner resmi Quest Weaver (.quest via QWFormat.QuestGraphFormatSaver).
	var saver: QWFormat.QuestGraphFormatSaver = QWFormat.QuestGraphFormatSaver.new()
	var save_err: Error = saver._save(graph, OUTPUT_PATH)
	if save_err != OK:
		push_error("[build_quest_ktb] Gagal menyimpan %s (err=%d)" % [OUTPUT_PATH, save_err])
		return false

	# Round-trip verifikasi: baca balik file .quest mentah & deserialisasi penuh.
	var f: FileAccess = FileAccess.open(OUTPUT_PATH, FileAccess.READ)
	if f == null:
		push_error("[build_quest_ktb] Gagal membaca balik %s" % OUTPUT_PATH)
		return false
	var raw_var: Variant = f.get_var(true)
	f.close()
	if not (raw_var is Dictionary):
		push_error("[build_quest_ktb] Isi file .quest bukan Dictionary valid.")
		return false

	var loaded: QuestGraphResource = QuestGraphResource.new()
	loaded.from_dictionary(raw_var as Dictionary)

	if loaded.nodes.size() != graph.nodes.size():
		push_error("[build_quest_ktb] Jumlah node round-trip tidak cocok (%d vs %d)." % [loaded.nodes.size(), graph.nodes.size()])
		return false
	if loaded.connections.size() != graph.connections.size():
		push_error("[build_quest_ktb] Jumlah koneksi round-trip tidak cocok (%d vs %d)." % [loaded.connections.size(), graph.connections.size()])
		return false

	var err_count: int = _validate_graph(loaded)
	if err_count > 0:
		push_error("[build_quest_ktb] Ditemukan %d error validasi pada graf %s." % [err_count, OUTPUT_PATH])
		return false

	print_rich("[color=green][build_quest_ktb] OK[/color] Tersimpan: %s | nodes=%d | connections=%d | validation_errors=0" % [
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
	n00.graph_position = Vector2(0.0, 260.0)
	n00.graph_category = "Benang Merah 1: Pangan & Pajak"
	g.add_node(n00)

	# --- N01: Quest Context ---
	var n01: QuestContextNodeResource = QuestContextNodeResource.new()
	n01.id = &"n01_context"
	n01.graph_position = Vector2(220.0, 220.0)
	n01.quest_type = QuestContextNodeResource.QuestType.MAIN
	n01.quest_id = QUEST_ID
	n01.quest_title = "Karung Tak Bernomor"
	n01.quest_description = "Selisih timbangan gandum di Lumbung Barat memicu rencana sidak. Telusuri pihak yang terlibat di Desa Pertanian, Pasar Kota, dan Kota Bawah sebelum fajar tiba."
	n01.log_on_start = "Bu Prapti di Desa Pertanian terancam sidak lumbung karena 15% gandum tercatat sebagai susut hama tanpa cap resmi."
	n01.rewards = [
		{"id": &"gold", "amount": 180, "linked_objective_id": &"", "description": "Upah dasar penanganan perkara lumbung"},
		{"id": &"exp", "amount": 140, "linked_objective_id": &"", "description": "Pengalaman menengahi sengketa Benua Lumina"},
	]
	g.add_node(n01)

	# --- N02: Branch prasyarat story_stage >= 17 ---
	var n02: BranchNodeResource = BranchNodeResource.new()
	n02.id = &"n02_gate_stage17"
	n02.graph_position = Vector2(540.0, 220.0)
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
	n_end_early.graph_position = Vector2(860.0, 440.0)
	g.add_node(n_end_early)

	# --- N03: TextNode (Log awal + flag ktb_started) ---
	var n03: TextNodeResource = TextNodeResource.new()
	n03.id = &"n03_log_intro"
	n03.graph_position = Vector2(860.0, 180.0)
	n03.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	n03.text_content = "Kabar sidak lumbung di Desa Pertanian tersebar hingga gerbang kota. Periksa buku timbangan di Desa Pertanian sebelum mengambil sikap."
	g.add_node(n03)

	var n03b: EventNodeResource = _make_flag_event(&"n03b_flag_started", Vector2(1140.0, 180.0), &"ktb_started", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n03b)

	# --- N04: TaskNode Fase 1 Investigasi Awal ---
	var n04: TaskNodeResource = TaskNodeResource.new()
	n04.id = &"n04_task_investigate"
	n04.graph_position = Vector2(1400.0, 160.0)
	n04.objectives.clear()
	n04.objectives.append(_make_location_obj(
		&"obj_visit_pertanian",
		"Datangi Desa Pertanian di Lumbung Barat.",
		"desa_pertanian",
		false
	))
	n04.objectives.append(_make_manual_obj(
		&"obj_inspect_timbangan",
		"Periksa buku timbangan dan karung tanpa nomor bersama Bu Prapti.",
		false
	))
	g.add_node(n04)

	# --- N05: ParallelNode (3 Jalur Petunjuk) ---
	var n05: ParallelNodeResource = ParallelNodeResource.new()
	n05.id = &"n05_parallel_clues"
	n05.graph_position = Vector2(1740.0, 160.0)
	n05.keep_listening = false
	n05.outputs.clear()
	n05.outputs.append(_make_parallel_port(&"Jalur Prapti"))
	n05.outputs.append(_make_parallel_port(&"Jalur Prawira"))
	n05.outputs.append(_make_parallel_port(&"Jalur Kota Bawah"))
	n05._update_ports_from_data()
	g.add_node(n05)

	# --- N06A / N06B / N06C: 3 TaskNode Petunjuk ---
	var n06a: TaskNodeResource = TaskNodeResource.new()
	n06a.id = &"n06a_clue_prapti"
	n06a.graph_position = Vector2(2080.0, -40.0)
	n06a.objectives.clear()
	n06a.objectives.append(_make_manual_obj(
		&"obj_hear_prapti",
		"Dengarkan keterangan Bu Prapti dan Pak Joko soal benih cadangan desa.",
		false
	))
	g.add_node(n06a)

	var n06b: TaskNodeResource = TaskNodeResource.new()
	n06b.id = &"n06b_clue_prawira"
	n06b.graph_position = Vector2(2080.0, 180.0)
	n06b.objectives.clear()
	n06b.objectives.append(_make_manual_obj(
		&"obj_check_gudang",
		"Periksa nota gudang Saudagar Prawira di Distrik Pasar Kota.",
		true
	))
	g.add_node(n06b)

	var n06c: TaskNodeResource = TaskNodeResource.new()
	n06c.id = &"n06c_clue_kbawah"
	n06c.graph_position = Vector2(2080.0, 400.0)
	n06c.objectives.clear()
	n06c.objectives.append(_make_manual_obj(
		&"obj_check_kbawah",
		"Cek pasokan Dapur Umum Guru Lestari dan Kang Jati di Kota Bawah.",
		true
	))
	g.add_node(n06c)

	# --- N07: SynchronizeNode (Prapti wajib + minimal 1 dari Prawira / Kota Bawah) ---
	var n07: SynchronizeNodeResource = SynchronizeNodeResource.new()
	n07.id = &"n07_sync_clues"
	n07.graph_position = Vector2(2440.0, 160.0)
	n07.keep_listening = false
	n07.logic_mode = SynchronizeNodeResource.LogicMode.EXCLUSIVE
	n07.inputs.clear()
	n07.inputs.append(_make_sync_input(&"Prapti"))
	n07.inputs.append(_make_sync_input(&"Prawira"))
	n07.inputs.append(_make_sync_input(&"Kota Bawah"))
	n07.outputs.clear()
	n07.outputs.append(_make_sync_output(&"Prapti + Prawira", [
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.IGNORE,
	]))
	n07.outputs.append(_make_sync_output(&"Prapti + Kota Bawah", [
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.IGNORE,
		SynchronizeNodeResource.InputState.REQUIRED,
	]))
	n07._update_ports_from_data()
	g.add_node(n07)

	# --- N08: TextNode (Update deskripsi menjelang keputusan) ---
	var n08: TextNodeResource = TextNodeResource.new()
	n08.id = &"n08_desc_verdict"
	n08.graph_position = Vector2(2780.0, 160.0)
	n08.target_property = TextNodeResource.TextTarget.SET_QUEST_DESCRIPTION
	n08.text_content = "Tiga jalan terbuka sebelum sidak lumbung besok pagi: bawa bukti ke Ratu Wali Nirmala, negosiasi nota kompromi dengan Prawira dan Wakil Dewan Widya, atau bongkar jalur pangan gelap bersama Kota Bawah."
	g.add_node(n08)

	# --- N09: EventNode (ktb_ready_for_verdict = true) ---
	var n09: EventNodeResource = _make_flag_event(&"n09_flag_verdict", Vector2(3080.0, 160.0), &"ktb_ready_for_verdict", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n09)

	# --- N10: EventListenerNode (menunggu pilihan dari .dialogue) ---
	var n10: EventListenerNodeResource = EventListenerNodeResource.new()
	n10.id = &"n10_listen_choice"
	n10.graph_position = Vector2(3340.0, 160.0)
	n10.event_name = &"ktb_choice_selected"
	n10.use_simple_conditions = true
	n10.keep_listening = false
	n10.simple_conditions = [
		{"key": "choice", "op": EventListenerNodeResource.SimpleOperator.HAS, "value": ""},
	]
	g.add_node(n10)

	# --- N11: SwitchNode (ktb_branch_choice -> opsi_a / opsi_b / opsi_c) ---
	var n11: SwitchNodeResource = SwitchNodeResource.new()
	n11.id = &"n11_switch_branch"
	n11.graph_position = Vector2(3680.0, 160.0)
	n11.variable_name = &"ktb_branch_choice"
	n11.cases.clear()
	n11.cases.append(_make_switch_case("opsi_a", &"Opsi A: Istana"))
	n11.cases.append(_make_switch_case("opsi_b", &"Opsi B: Serikat"))
	n11.cases.append(_make_switch_case("opsi_c", &"Opsi C: Kota Bawah"))
	n11._update_ports_from_data()
	g.add_node(n11)

	# =========================================================================
	# CABANG OPSI A: Bela Petani & Laporkan ke Ratu Wali Nirmala (Ibu Kota)
	# =========================================================================
	var n12a: StartScopeNodeResource = StartScopeNodeResource.new()
	n12a.id = &"n12a_scope_start"
	n12a.graph_position = Vector2(4040.0, -240.0)
	n12a.scope_id = &"ktb_scope_opsi_a"
	n12a.max_executions = 1
	g.add_node(n12a)

	var n13a: TaskNodeResource = TaskNodeResource.new()
	n13a.id = &"n13a_task_istana"
	n13a.graph_position = Vector2(4320.0, -260.0)
	n13a.objectives.clear()
	n13a.objectives.append(_make_item_obj(
		&"obj_collect_bukti_tani",
		"Bawa 2 karung gandum sampel tanpa nomor sebagai barang bukti.",
		{&"wheat_sack": 2},
		true
	))
	n13a.objectives.append(_make_location_obj(
		&"obj_enter_ibu_kota",
		"Berangkat ke Ibu Kota Kerajaan untuk audiensi.",
		"ibu_kota",
		false
	))
	n13a.objectives.append(_make_manual_obj(
		&"obj_report_nirmala",
		"Serahkan bukti timbangan kepada Ratu Wali Nirmala.",
		false
	))
	g.add_node(n13a)

	var n14a_take: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	n14a_take.id = &"n14a_take_samples"
	n14a_take.graph_position = Vector2(4680.0, -260.0)
	n14a_take.action = GiveTakeItemNodeResource.Action.TAKE
	n14a_take.items = {&"wheat_sack": 2}
	n14a_take.allow_partial_deposit = false
	n14a_take._update_ports_from_data()
	g.add_node(n14a_take)

	var n14a_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	n14a_give.id = &"n14a_give_rewards"
	n14a_give.graph_position = Vector2(4960.0, -260.0)
	n14a_give.action = GiveTakeItemNodeResource.Action.GIVE
	n14a_give.items = {&"gold": 180, &"exp": 140, &"bread_mila": 2}
	n14a_give._update_ports_from_data()
	g.add_node(n14a_give)

	var n15a_var: SetVariableNodeResource = _make_set_var(&"n15a_var_outcome", Vector2(5240.0, -260.0), &"ktb_outcome", "bela_petani_istana")
	g.add_node(n15a_var)

	var n15a_flag: EventNodeResource = _make_flag_event(&"n15a_flag_world", Vector2(5500.0, -260.0), &"bm1_pajak_ditinjau_istana", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n15a_flag)

	var n15a_bond: EventNodeResource = _make_bond_event(&"n15a_bond_prapti", Vector2(5760.0, -260.0), &"npc_prapti", 20)
	g.add_node(n15a_bond)

	var n16a: EndScopeNodeResource = EndScopeNodeResource.new()
	n16a.id = &"n16a_scope_end"
	n16a.graph_position = Vector2(6020.0, -260.0)
	n16a.scope_id = &"ktb_scope_opsi_a"
	g.add_node(n16a)

	# =========================================================================
	# CABANG OPSI B: Negosiasi Saudagar Prawira & Wakil Dewan Widya
	# =========================================================================
	var n12b: StartScopeNodeResource = StartScopeNodeResource.new()
	n12b.id = &"n12b_scope_start"
	n12b.graph_position = Vector2(4040.0, 160.0)
	n12b.scope_id = &"ktb_scope_opsi_b"
	n12b.max_executions = 1
	g.add_node(n12b)

	var n13b: TaskNodeResource = TaskNodeResource.new()
	n13b.id = &"n13b_task_serikat"
	n13b.graph_position = Vector2(4320.0, 140.0)
	n13b.objectives.clear()
	n13b.objectives.append(_make_manual_obj(
		&"obj_meet_prawira",
		"Rundingkan pelepasan stok gudang bersama Saudagar Prawira di Pasar Kota.",
		false
	))
	n13b.objectives.append(_make_manual_obj(
		&"obj_meet_widya",
		"Sahkan nota kuota kompromi di Balai Dewan bersama Wakil Dewan Widya.",
		false
	))
	g.add_node(n13b)

	var n14b_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	n14b_give.id = &"n14b_give_rewards"
	n14b_give.graph_position = Vector2(4960.0, 140.0)
	n14b_give.action = GiveTakeItemNodeResource.Action.GIVE
	n14b_give.items = {&"gold": 210, &"exp": 130, &"hi_potion": 1}
	n14b_give._update_ports_from_data()
	g.add_node(n14b_give)

	var n15b_var: SetVariableNodeResource = _make_set_var(&"n15b_var_outcome", Vector2(5240.0, 140.0), &"ktb_outcome", "negosiasi_serikat_dewan")
	g.add_node(n15b_var)

	var n15b_flag: EventNodeResource = _make_flag_event(&"n15b_flag_world", Vector2(5500.0, 140.0), &"bm1_kuota_kompromi_aktif", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n15b_flag)

	var n15b_bond: EventNodeResource = _make_bond_event(&"n15b_bond_widya", Vector2(5760.0, 140.0), &"npc_dewan_widya", 15)
	g.add_node(n15b_bond)

	var n16b: EndScopeNodeResource = EndScopeNodeResource.new()
	n16b.id = &"n16b_scope_end"
	n16b.graph_position = Vector2(6020.0, 140.0)
	n16b.scope_id = &"ktb_scope_opsi_b"
	g.add_node(n16b)

	# =========================================================================
	# CABANG OPSI C: Bongkar Jalur Pangan Gelap Bersama Kota Bawah
	# =========================================================================
	var n12c: StartScopeNodeResource = StartScopeNodeResource.new()
	n12c.id = &"n12c_scope_start"
	n12c.graph_position = Vector2(4040.0, 560.0)
	n12c.scope_id = &"ktb_scope_opsi_c"
	n12c.max_executions = 1
	g.add_node(n12c)

	var n13c: TaskNodeResource = TaskNodeResource.new()
	n13c.id = &"n13c_task_kbawah"
	n13c.graph_position = Vector2(4320.0, 540.0)
	n13c.objectives.clear()
	n13c.objectives.append(_make_location_obj(
		&"obj_escort_lorong",
		"Turun ke Kota Bawah untuk menemui Kang Jati dan Guru Lestari.",
		"kbawah",
		false
	))
	n13c.objectives.append(_make_kill_obj(
		&"obj_expose_jalur",
		"Hadang pengawal gelap gudang timbunan bersama warga Kota Bawah (2 musuh).",
		{&"slaver": 2}
	))
	g.add_node(n13c)

	var n14c_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	n14c_give.id = &"n14c_give_rewards"
	n14c_give.graph_position = Vector2(4960.0, 540.0)
	n14c_give.action = GiveTakeItemNodeResource.Action.GIVE
	n14c_give.items = {&"gold": 160, &"exp": 160, &"herb": 3, &"dew_moss_tonic": 1}
	n14c_give._update_ports_from_data()
	g.add_node(n14c_give)

	var n15c_var: SetVariableNodeResource = _make_set_var(&"n15c_var_outcome", Vector2(5240.0, 540.0), &"ktb_outcome", "jalur_gelap_kota_bawah")
	g.add_node(n15c_var)

	var n15c_flag: EventNodeResource = _make_flag_event(&"n15c_flag_world", Vector2(5500.0, 540.0), &"bm1_jalur_pangan_terbuka", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n15c_flag)

	var n15c_bond: EventNodeResource = _make_bond_event(&"n15c_bond_jati", Vector2(5760.0, 540.0), &"npc_jati", 20)
	g.add_node(n15c_bond)

	var n16c: EndScopeNodeResource = EndScopeNodeResource.new()
	n16c.id = &"n16c_scope_end"
	n16c.graph_position = Vector2(6020.0, 540.0)
	n16c.scope_id = &"ktb_scope_opsi_c"
	g.add_node(n16c)

	# =========================================================================
	# KONVERGENSI & PENUTUP MISI
	# =========================================================================
	var n17: TextNodeResource = TextNodeResource.new()
	n17.id = &"n17_log_epilogue"
	n17.graph_position = Vector2(6360.0, 140.0)
	n17.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	n17.text_content = "Perkara karung tak bernomor telah diputuskan. Setiap pilihan membawa kelegaan di satu sisi dan beban baru di sisi lain Benua Lumina."
	g.add_node(n17)

	var n17b: EventNodeResource = _make_flag_event(&"n17b_flag_done", Vector2(6660.0, 140.0), &"ktb_done", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(n17b)

	var n18: QuestNodeResource = QuestNodeResource.new()
	n18.id = &"n18_complete_quest"
	n18.graph_position = Vector2(6940.0, 140.0)
	n18.target_quest_id = QUEST_ID
	n18.action = QuestNodeResource.QuestAction.COMPLETE
	g.add_node(n18)

	var n19: EndNodeResource = EndNodeResource.new()
	n19.id = &"n19_end_complete"
	n19.graph_position = Vector2(7220.0, 140.0)
	g.add_node(n19)

	# =========================================================================
	# KONEKSI ANTAR NODE
	# =========================================================================
	g.add_connection(&"n00_start", 0, &"n01_context", 0)
	g.add_connection(&"n01_context", 0, &"n02_gate_stage17", 0)
	g.add_connection(&"n02_gate_stage17", 0, &"n03_log_intro", 0)
	g.add_connection(&"n02_gate_stage17", 1, &"n02_end_blocked", 0)
	g.add_connection(&"n03_log_intro", 0, &"n03b_flag_started", 0)
	g.add_connection(&"n03b_flag_started", 0, &"n04_task_investigate", 0)
	g.add_connection(&"n04_task_investigate", 0, &"n05_parallel_clues", 0)

	# Parallel -> 3 petunjuk -> Synchronize
	g.add_connection(&"n05_parallel_clues", 0, &"n06a_clue_prapti", 0)
	g.add_connection(&"n05_parallel_clues", 1, &"n06b_clue_prawira", 0)
	g.add_connection(&"n05_parallel_clues", 2, &"n06c_clue_kbawah", 0)
	g.add_connection(&"n06a_clue_prapti", 0, &"n07_sync_clues", 0)
	g.add_connection(&"n06b_clue_prawira", 0, &"n07_sync_clues", 1)
	g.add_connection(&"n06c_clue_kbawah", 0, &"n07_sync_clues", 2)

	# Kedua pola Synchronize (Prapti+Prawira atau Prapti+Kota Bawah) masuk ke verdict
	g.add_connection(&"n07_sync_clues", 0, &"n08_desc_verdict", 0)
	g.add_connection(&"n07_sync_clues", 1, &"n08_desc_verdict", 0)
	g.add_connection(&"n08_desc_verdict", 0, &"n09_flag_verdict", 0)
	g.add_connection(&"n09_flag_verdict", 0, &"n10_listen_choice", 0)
	g.add_connection(&"n10_listen_choice", 0, &"n11_switch_branch", 0)

	# Switch -> 3 cabang + Default fallback aman
	g.add_connection(&"n11_switch_branch", 0, &"n12a_scope_start", 0)
	g.add_connection(&"n11_switch_branch", 1, &"n12b_scope_start", 0)
	g.add_connection(&"n11_switch_branch", 2, &"n12c_scope_start", 0)
	g.add_connection(&"n11_switch_branch", 3, &"n02_end_blocked", 0)

	# Rantai Opsi A
	g.add_connection(&"n12a_scope_start", 0, &"n13a_task_istana", 0)
	g.add_connection(&"n13a_task_istana", 0, &"n14a_take_samples", 0)
	g.add_connection(&"n14a_take_samples", 0, &"n14a_give_rewards", 0)
	g.add_connection(&"n14a_take_samples", 1, &"n13a_task_istana", 0)
	g.add_connection(&"n14a_give_rewards", 0, &"n15a_var_outcome", 0)
	g.add_connection(&"n15a_var_outcome", 0, &"n15a_flag_world", 0)
	g.add_connection(&"n15a_flag_world", 0, &"n15a_bond_prapti", 0)
	g.add_connection(&"n15a_bond_prapti", 0, &"n16a_scope_end", 0)
	g.add_connection(&"n16a_scope_end", 0, &"n17_log_epilogue", 0)

	# Rantai Opsi B
	g.add_connection(&"n12b_scope_start", 0, &"n13b_task_serikat", 0)
	g.add_connection(&"n13b_task_serikat", 0, &"n14b_give_rewards", 0)
	g.add_connection(&"n14b_give_rewards", 0, &"n15b_var_outcome", 0)
	g.add_connection(&"n15b_var_outcome", 0, &"n15b_flag_world", 0)
	g.add_connection(&"n15b_flag_world", 0, &"n15b_bond_widya", 0)
	g.add_connection(&"n15b_bond_widya", 0, &"n16b_scope_end", 0)
	g.add_connection(&"n16b_scope_end", 0, &"n17_log_epilogue", 0)

	# Rantai Opsi C
	g.add_connection(&"n12c_scope_start", 0, &"n13c_task_kbawah", 0)
	g.add_connection(&"n13c_task_kbawah", 0, &"n14c_give_rewards", 0)
	g.add_connection(&"n14c_give_rewards", 0, &"n15c_var_outcome", 0)
	g.add_connection(&"n15c_var_outcome", 0, &"n15c_flag_world", 0)
	g.add_connection(&"n15c_flag_world", 0, &"n15c_bond_jati", 0)
	g.add_connection(&"n15c_bond_jati", 0, &"n16c_scope_end", 0)
	g.add_connection(&"n16c_scope_end", 0, &"n17_log_epilogue", 0)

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
			push_error("[build_quest_ktb] Node '%s' null." % str(nid))
			errors += 1
			continue
		var res_list: Array[ValidationResult] = node._validate({})
		for vr: ValidationResult in res_list:
			if vr.severity == ValidationResult.Severity.ERROR:
				push_error("[build_quest_ktb] Validation ERROR pada %s: %s" % [str(vr.node_id), vr.message])
				errors += 1

	for c: Dictionary in graph.connections:
		var fn: StringName = c.get("from_node", &"") as StringName
		var fp: int = int(c.get("from_port", -1))
		var tn: StringName = c.get("to_node", &"") as StringName
		var tp: int = int(c.get("to_port", -1))
		if not graph.nodes.has(fn) or not graph.nodes.has(tn):
			push_error("[build_quest_ktb] Koneksi menuju/dari node tidak ada: %s -> %s" % [str(fn), str(tn)])
			errors += 1
			continue
		var fnode: GraphNodeResource = graph.nodes[fn] as GraphNodeResource
		var tnode: GraphNodeResource = graph.nodes[tn] as GraphNodeResource
		if fp < 0 or fp >= fnode.output_ports.size():
			push_error("[build_quest_ktb] Port keluar invalid: %s[%d] (max %d)" % [str(fn), fp, fnode.output_ports.size()])
			errors += 1
		if tp < 0 or tp >= tnode.input_ports.size():
			push_error("[build_quest_ktb] Port masuk invalid: %s[%d] (max %d)" % [str(tn), tp, tnode.input_ports.size()])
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


func _make_item_obj(obj_id: StringName, desc: String, reqs: Dictionary, on_delivery: bool) -> ObjectiveResource:
	var o: ObjectiveResource = ObjectiveResource.new()
	o.id = obj_id
	o.description = desc
	o.trigger_type = ObjectiveResource.TriggerType.ITEM_COLLECT
	o.requirements = reqs.duplicate()
	o.complete_on_delivery = on_delivery
	o.track_progress_since_activation = false
	o.show_counter = true
	return o


func _make_kill_obj(obj_id: StringName, desc: String, reqs: Dictionary) -> ObjectiveResource:
	var o: ObjectiveResource = ObjectiveResource.new()
	o.id = obj_id
	o.description = desc
	o.trigger_type = ObjectiveResource.TriggerType.KILL
	o.requirements = reqs.duplicate()
	o.track_progress_since_activation = true
	o.show_counter = true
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

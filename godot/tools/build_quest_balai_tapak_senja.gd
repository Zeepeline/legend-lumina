extends SceneTree
## Generator headless untuk graf Quest Weaver ke-7 (Hepta-Quest 7/7):
## "Sumpah Balai Tapak Senja" (Balai Pemburu: Ketua Baskara x Juru Kontrak Tantri x Perakit Lingga x Pemburu Dirga, 2 cabang: Koperasi Mandiri vs Piagam Garnisun).
##
## Jalankan:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/build_quest_balai_tapak_senja.gd

const OUTPUT_DIR: String = "res://data/quests_weaver"
const OUTPUT_PATH: String = "res://data/quests_weaver/balai_tapak_senja.quest"
const QUEST_ID: StringName = &"bm_balai_tapak_senja"


func _initialize() -> void:
	var ok: bool = _build_and_verify()
	quit(0 if ok else 1)


func _build_and_verify() -> bool:
	var abs_dir: String = ProjectSettings.globalize_path(OUTPUT_DIR)
	var mk_err: Error = DirAccess.make_dir_recursive_absolute(abs_dir)
	if mk_err != OK and mk_err != ERR_ALREADY_EXISTS:
		push_error("[build_quest_balai] Gagal membuat direktori %s (err=%d)" % [abs_dir, mk_err])
		return false

	var graph: QuestGraphResource = _build_graph()

	var saver: QWFormat.QuestGraphFormatSaver = QWFormat.QuestGraphFormatSaver.new()
	var save_err: Error = saver._save(graph, OUTPUT_PATH)
	if save_err != OK:
		push_error("[build_quest_balai] Gagal menyimpan %s (err=%d)" % [OUTPUT_PATH, save_err])
		return false

	var f: FileAccess = FileAccess.open(OUTPUT_PATH, FileAccess.READ)
	if f == null:
		push_error("[build_quest_balai] Gagal membaca balik %s" % OUTPUT_PATH)
		return false
	var raw_var: Variant = f.get_var(true)
	f.close()
	if not (raw_var is Dictionary):
		push_error("[build_quest_balai] Isi file .quest bukan Dictionary valid.")
		return false

	var loaded: QuestGraphResource = QuestGraphResource.new()
	loaded.from_dictionary(raw_var as Dictionary)

	if loaded.nodes.size() != graph.nodes.size():
		push_error("[build_quest_balai] Jumlah node round-trip tidak cocok (%d vs %d)." % [loaded.nodes.size(), graph.nodes.size()])
		return false
	if loaded.connections.size() != graph.connections.size():
		push_error("[build_quest_balai] Jumlah koneksi round-trip tidak cocok (%d vs %d)." % [loaded.connections.size(), graph.connections.size()])
		return false

	var err_count: int = _validate_graph(loaded)
	if err_count > 0:
		push_error("[build_quest_balai] Ditemukan %d error validasi pada graf %s." % [err_count, OUTPUT_PATH])
		return false

	print_rich("[color=green][build_quest_balai] OK[/color] Tersimpan: %s | nodes=%d | connections=%d | validation_errors=0" % [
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
	var s00: StartNodeResource = StartNodeResource.new()
	s00.id = &"s00_start"
	s00.graph_position = Vector2(0.0, 220.0)
	s00.graph_category = "Misi Pilar Balai Pemburu: Piagam Garnisun vs Koperasi Mandiri"
	g.add_node(s00)

	# --- B01: Quest Context ---
	var s01: QuestContextNodeResource = QuestContextNodeResource.new()
	s01.id = &"s01_context"
	s01.graph_position = Vector2(220.0, 180.0)
	s01.quest_type = QuestContextNodeResource.QuestType.SIDE
	s01.quest_id = QUEST_ID
	s01.quest_title = "Sumpah Balai Tapak Senja"
	s01.quest_description = "Istana dan Garnisun menawarkan piagam pasokan resmi kepada Balai Pemburu Tapak Senja: baja dan upah tetap, dengan syarat pemburu mendahulukan pos perbatasan. Ketua Baskara dan Pemburu Dirga ingin Balai hidup dari iuran koperasi desa dan kafilah supaya tetap bebas membela warga. Juru Kontrak Tantri dan Perakit Lingga melihat kas Balai yang kian menipis."
	s01.log_on_start = "Di papan kontrak Balai Tapak Senja, Juru Kontrak Tantri menunjukkan surat piagam dari Garnisun dan daftar iuran koperasi yang diusulkan Ketua Baskara. Dengarkan kedua kubu, periksa gudang senjata dan catatan lapangan, lalu putuskan bendera mana yang akan dikibarkan Balai."
	s01.rewards = [
		{"id": &"gold", "amount": 220, "linked_objective_id": &"", "description": "Imbalan menengahi sumpah dan kas Balai Pemburu"},
		{"id": &"exp", "amount": 205, "linked_objective_id": &"", "description": "Pengalaman menimbang kemandirian Balai dan pasokan perbatasan"},
	]
	g.add_node(s01)

	# --- B02: Branch prasyarat story_stage >= 17 ---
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

	# --- B03: Log awal + flag bm_balai_started ---
	var s03: TextNodeResource = TextNodeResource.new()
	s03.id = &"s03_log_intro"
	s03.graph_position = Vector2(860.0, 140.0)
	s03.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	s03.text_content = "Balai Pemburu Tapak Senja diperebutkan dua kubu: piagam Garnisun yang menjanjikan baja dan upah tetap, atau iuran koperasi desa dan kafilah yang menjaga Balai tetap mandiri. Kas gudang senjata kian menipis dan papan kontrak makin sering memuat buruan berbahaya."
	g.add_node(s03)

	var s03b: EventNodeResource = _make_flag_event(&"s03b_flag_started", Vector2(1140.0, 140.0), &"bm_balai_started", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s03b)

	# --- B04: TaskNode Fase 1 Datangi Balai ---
	var s04: TaskNodeResource = TaskNodeResource.new()
	s04.id = &"s04_task_arrival"
	s04.graph_position = Vector2(1400.0, 120.0)
	s04.objectives.clear()
	s04.objectives.append(_make_location_obj(
		&"obj_balai_visit_gerbang",
		"Datangi Balai Pemburu Tapak Senja di Distrik Gerbang Kota Lumina.",
		"kgate",
		false
	))
	s04.objectives.append(_make_manual_obj(
		&"obj_balai_read_charter",
		"Baca surat piagam pasokan Garnisun dan daftar iuran koperasi di papan kontrak Tantri.",
		false
	))
	g.add_node(s04)

	# --- B05: ParallelNode (2 Jalur Pemeriksaan Balai) ---
	var s05: ParallelNodeResource = ParallelNodeResource.new()
	s05.id = &"s05_parallel_audit"
	s05.graph_position = Vector2(1740.0, 120.0)
	s05.keep_listening = false
	s05.outputs.clear()
	s05.outputs.append(_make_parallel_port(&"Meja Tantri & Gudang Lingga"))
	s05.outputs.append(_make_parallel_port(&"Lapangan Dirga & Lintang"))
	s05._update_ports_from_data()
	g.add_node(s05)

	# --- B06A / B06B: 2 TaskNode + Flag Petunjuk ---
	var s06a: TaskNodeResource = TaskNodeResource.new()
	s06a.id = &"s06a_clue_piagam"
	s06a.graph_position = Vector2(2080.0, 0.0)
	s06a.objectives.clear()
	s06a.objectives.append(_make_manual_obj(
		&"obj_balai_hear_tantri",
		"Dengarkan Juru Kontrak Tantri soal syarat upah tetap dan prioritas pos perbatasan dalam piagam Garnisun.",
		false
	))
	s06a.objectives.append(_make_manual_obj(
		&"obj_balai_check_armory",
		"Hitung sisa baja dan pasak gagang di gudang bersama Perakit Lingga.",
		false
	))
	g.add_node(s06a)

	var s06a_flag: EventNodeResource = _make_flag_event(&"s06a_flag_piagam", Vector2(2400.0, 0.0), &"bm_balai_clue_piagam", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s06a_flag)

	var s06b: TaskNodeResource = TaskNodeResource.new()
	s06b.id = &"s06b_clue_koperasi"
	s06b.graph_position = Vector2(2080.0, 260.0)
	s06b.objectives.clear()
	s06b.objectives.append(_make_manual_obj(
		&"obj_balai_hear_dirga",
		"Ikuti Pemburu Dirga memeriksa jalur kafilah dan desa yang bersedia menyumbang iuran koperasi.",
		false
	))
	s06b.objectives.append(_make_manual_obj(
		&"obj_balai_hear_lintang",
		"Cocokkan catatan migrasi monster Pengintai Lintang dengan daftar kontrak yang ditolak Garnisun.",
		false
	))
	g.add_node(s06b)

	var s06b_flag: EventNodeResource = _make_flag_event(&"s06b_flag_koperasi", Vector2(2400.0, 260.0), &"bm_balai_clue_koperasi", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s06b_flag)

	# --- B07: SynchronizeNode (2/2) ---
	var s07: SynchronizeNodeResource = SynchronizeNodeResource.new()
	s07.id = &"s07_sync_audit"
	s07.graph_position = Vector2(2700.0, 120.0)
	s07.keep_listening = false
	s07.logic_mode = SynchronizeNodeResource.LogicMode.EXCLUSIVE
	s07.inputs.clear()
	s07.inputs.append(_make_sync_input(&"Piagam & Gudang"))
	s07.inputs.append(_make_sync_input(&"Koperasi & Lapangan"))
	s07.outputs.clear()
	s07.outputs.append(_make_sync_output(&"Telaah Balai Lengkap", [
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.REQUIRED,
	]))
	s07._update_ports_from_data()
	g.add_node(s07)

	# --- B08: TextNode (Deskripsi keputusan) ---
	var s08: TextNodeResource = TextNodeResource.new()
	s08.id = &"s08_desc_verdict"
	s08.graph_position = Vector2(3040.0, 120.0)
	s08.target_property = TextNodeResource.TextTarget.SET_QUEST_DESCRIPTION
	s08.text_content = "Piagam Garnisun, isi gudang senjata, dan catatan lapangan sudah terkumpul. Pilih antara koperasi mandiri bersama Ketua Baskara dan Pemburu Dirga agar Balai bebas membela desa, atau piagam Garnisun bersama Tantri dan Lingga agar baja dan upah terjamin."
	g.add_node(s08)

	# --- B09: EventNode (bm_balai_ready_for_verdict = true) ---
	var s09: EventNodeResource = _make_flag_event(&"s09_flag_verdict", Vector2(3340.0, 120.0), &"bm_balai_ready_for_verdict", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s09)

	# --- B10: EventListenerNode (menunggu pilihan .dialogue) ---
	var s10: EventListenerNodeResource = EventListenerNodeResource.new()
	s10.id = &"s10_listen_choice"
	s10.graph_position = Vector2(3600.0, 120.0)
	s10.event_name = &"balai_verdict_selected"
	s10.use_simple_conditions = true
	s10.keep_listening = false
	s10.simple_conditions = [
		{"key": "choice", "op": EventListenerNodeResource.SimpleOperator.HAS, "value": ""},
	]
	g.add_node(s10)

	# --- B11: SwitchNode (balai_branch_choice -> opsi_a / opsi_b) ---
	var s11: SwitchNodeResource = SwitchNodeResource.new()
	s11.id = &"s11_switch_branch"
	s11.graph_position = Vector2(3940.0, 120.0)
	s11.variable_name = &"balai_branch_choice"
	s11.cases.clear()
	s11.cases.append(_make_switch_case("opsi_a", &"Opsi A: Koperasi Mandiri"))
	s11.cases.append(_make_switch_case("opsi_b", &"Opsi B: Piagam Garnisun"))
	s11._update_ports_from_data()
	g.add_node(s11)

	# =========================================================================
	# CABANG OPSI A: Koperasi Mandiri (Baskara & Dirga)
	# =========================================================================
	var s12a: StartScopeNodeResource = StartScopeNodeResource.new()
	s12a.id = &"s12a_scope_start"
	s12a.graph_position = Vector2(4300.0, -80.0)
	s12a.scope_id = &"bm_balai_scope_opsi_a"
	s12a.max_executions = 1
	g.add_node(s12a)

	var s13a: TaskNodeResource = TaskNodeResource.new()
	s13a.id = &"s13a_task_koperasi"
	s13a.graph_position = Vector2(4580.0, -100.0)
	s13a.objectives.clear()
	s13a.objectives.append(_make_manual_obj(
		&"obj_balai_sign_cooperative",
		"Tanda tangani sumpah koperasi bersama Ketua Baskara dan wakil desa serta kafilah di papan kontrak.",
		false
	))
	s13a.objectives.append(_make_manual_obj(
		&"obj_balai_plan_rotation",
		"Susun jadwal giliran jaga desa bersama Pemburu Dirga dan tetapkan pos yang boleh ditinggalkan.",
		false
	))
	g.add_node(s13a)

	var s14a_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	s14a_give.id = &"s14a_give_rewards"
	s14a_give.graph_position = Vector2(4960.0, -100.0)
	s14a_give.action = GiveTakeItemNodeResource.Action.GIVE
	s14a_give.items = {&"gold": 190, &"exp": 205, &"wood": 3, &"hi_potion": 1}
	s14a_give._update_ports_from_data()
	g.add_node(s14a_give)

	var s15a_var: SetVariableNodeResource = _make_set_var(&"s15a_var_outcome", Vector2(5240.0, -100.0), &"bm_balai_outcome", "koperasi_mandiri_baskara")
	g.add_node(s15a_var)

	var s15a_f1: EventNodeResource = _make_flag_event(&"s15a_flag_koperasi", Vector2(5500.0, -100.0), &"bm_balai_mandiri_koperasi", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s15a_f1)

	var s15a_f2: EventNodeResource = _make_flag_event(&"s15a_flag_dana_tipis", Vector2(5760.0, -100.0), &"bm_balai_dana_senjata_tipis", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s15a_f2)

	var s15a_b1: EventNodeResource = _make_bond_event(&"s15a_bond_baskara", Vector2(6020.0, -100.0), &"npc_ketua_baskara", 20)
	g.add_node(s15a_b1)

	var s15a_b2: EventNodeResource = _make_bond_event(&"s15a_bond_dirga", Vector2(6280.0, -100.0), &"npc_pemburu_dirga", 15)
	g.add_node(s15a_b2)

	var s15a_b3: EventNodeResource = _make_bond_event(&"s15a_bond_tantri_minus", Vector2(6540.0, -100.0), &"npc_juru_tantri", -10)
	g.add_node(s15a_b3)

	var s16a: EndScopeNodeResource = EndScopeNodeResource.new()
	s16a.id = &"s16a_scope_end"
	s16a.graph_position = Vector2(6820.0, -100.0)
	s16a.scope_id = &"bm_balai_scope_opsi_a"
	g.add_node(s16a)

	# =========================================================================
	# CABANG OPSI B: Piagam Garnisun (Tantri, Lingga & Kapten Bratasena)
	# =========================================================================
	var s12b: StartScopeNodeResource = StartScopeNodeResource.new()
	s12b.id = &"s12b_scope_start"
	s12b.graph_position = Vector2(4300.0, 320.0)
	s12b.scope_id = &"bm_balai_scope_opsi_b"
	s12b.max_executions = 1
	g.add_node(s12b)

	var s13b: TaskNodeResource = TaskNodeResource.new()
	s13b.id = &"s13b_task_piagam"
	s13b.graph_position = Vector2(4580.0, 300.0)
	s13b.objectives.clear()
	s13b.objectives.append(_make_manual_obj(
		&"obj_balai_sign_charter",
		"Bubuhkan cap Balai pada piagam pasokan bersama Juru Kontrak Tantri dan utusan Kapten Bratasena.",
		false
	))
	s13b.objectives.append(_make_manual_obj(
		&"obj_balai_stock_armory",
		"Terima kiriman baja pertama dan susun jatah perawatan senjata bersama Perakit Lingga.",
		false
	))
	g.add_node(s13b)

	var s14b_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	s14b_give.id = &"s14b_give_rewards"
	s14b_give.graph_position = Vector2(4960.0, 300.0)
	s14b_give.action = GiveTakeItemNodeResource.Action.GIVE
	s14b_give.items = {&"gold": 240, &"exp": 190, &"ore": 4, &"nails": 3}
	s14b_give._update_ports_from_data()
	g.add_node(s14b_give)

	var s15b_var: SetVariableNodeResource = _make_set_var(&"s15b_var_outcome", Vector2(5240.0, 300.0), &"bm_balai_outcome", "piagam_garnisun_tantri")
	g.add_node(s15b_var)

	var s15b_f1: EventNodeResource = _make_flag_event(&"s15b_flag_piagam", Vector2(5500.0, 300.0), &"bm_balai_piagam_garnisun", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s15b_f1)

	var s15b_f2: EventNodeResource = _make_flag_event(&"s15b_flag_pos_prioritas", Vector2(5760.0, 300.0), &"bm_balai_pos_perbatasan_prioritas", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(s15b_f2)

	var s15b_b1: EventNodeResource = _make_bond_event(&"s15b_bond_tantri", Vector2(6020.0, 300.0), &"npc_juru_tantri", 20)
	g.add_node(s15b_b1)

	var s15b_b2: EventNodeResource = _make_bond_event(&"s15b_bond_lingga", Vector2(6280.0, 300.0), &"npc_perakit_lingga", 15)
	g.add_node(s15b_b2)

	var s15b_b3: EventNodeResource = _make_bond_event(&"s15b_bond_baskara_minus", Vector2(6540.0, 300.0), &"npc_ketua_baskara", -10)
	g.add_node(s15b_b3)

	var s16b: EndScopeNodeResource = EndScopeNodeResource.new()
	s16b.id = &"s16b_scope_end"
	s16b.graph_position = Vector2(6820.0, 300.0)
	s16b.scope_id = &"bm_balai_scope_opsi_b"
	g.add_node(s16b)

	# =========================================================================
	# KONVERGENSI & PENUTUP MISI
	# =========================================================================
	var s17: TextNodeResource = TextNodeResource.new()
	s17.id = &"s17_log_epilogue"
	s17.graph_position = Vector2(7180.0, 120.0)
	s17.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	s17.text_content = "Sumpah Balai Tapak Senja telah ditetapkan di papan kontrak. Arah Balai antara kemandirian koperasi dan jaminan piagam Garnisun kini menentukan siapa yang dibela pemburu lebih dulu saat dua panggilan datang bersamaan."
	g.add_node(s17)

	var s17b: EventNodeResource = _make_flag_event(&"s17b_flag_done", Vector2(7480.0, 120.0), &"bm_balai_done", "true", EventNodeResource.PayloadEntry.Type.BOOL)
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

	g.add_connection(&"s05_parallel_audit", 0, &"s06a_clue_piagam", 0)
	g.add_connection(&"s05_parallel_audit", 1, &"s06b_clue_koperasi", 0)
	g.add_connection(&"s06a_clue_piagam", 0, &"s06a_flag_piagam", 0)
	g.add_connection(&"s06b_clue_koperasi", 0, &"s06b_flag_koperasi", 0)
	g.add_connection(&"s06a_flag_piagam", 0, &"s07_sync_audit", 0)
	g.add_connection(&"s06b_flag_koperasi", 0, &"s07_sync_audit", 1)

	g.add_connection(&"s07_sync_audit", 0, &"s08_desc_verdict", 0)
	g.add_connection(&"s08_desc_verdict", 0, &"s09_flag_verdict", 0)
	g.add_connection(&"s09_flag_verdict", 0, &"s10_listen_choice", 0)
	g.add_connection(&"s10_listen_choice", 0, &"s11_switch_branch", 0)

	g.add_connection(&"s11_switch_branch", 0, &"s12a_scope_start", 0)
	g.add_connection(&"s11_switch_branch", 1, &"s12b_scope_start", 0)
	g.add_connection(&"s11_switch_branch", 2, &"s02_end_blocked", 0)

	g.add_connection(&"s12a_scope_start", 0, &"s13a_task_koperasi", 0)
	g.add_connection(&"s13a_task_koperasi", 0, &"s14a_give_rewards", 0)
	g.add_connection(&"s14a_give_rewards", 0, &"s15a_var_outcome", 0)
	g.add_connection(&"s15a_var_outcome", 0, &"s15a_flag_koperasi", 0)
	g.add_connection(&"s15a_flag_koperasi", 0, &"s15a_flag_dana_tipis", 0)
	g.add_connection(&"s15a_flag_dana_tipis", 0, &"s15a_bond_baskara", 0)
	g.add_connection(&"s15a_bond_baskara", 0, &"s15a_bond_dirga", 0)
	g.add_connection(&"s15a_bond_dirga", 0, &"s15a_bond_tantri_minus", 0)
	g.add_connection(&"s15a_bond_tantri_minus", 0, &"s16a_scope_end", 0)
	g.add_connection(&"s16a_scope_end", 0, &"s17_log_epilogue", 0)

	g.add_connection(&"s12b_scope_start", 0, &"s13b_task_piagam", 0)
	g.add_connection(&"s13b_task_piagam", 0, &"s14b_give_rewards", 0)
	g.add_connection(&"s14b_give_rewards", 0, &"s15b_var_outcome", 0)
	g.add_connection(&"s15b_var_outcome", 0, &"s15b_flag_piagam", 0)
	g.add_connection(&"s15b_flag_piagam", 0, &"s15b_flag_pos_prioritas", 0)
	g.add_connection(&"s15b_flag_pos_prioritas", 0, &"s15b_bond_tantri", 0)
	g.add_connection(&"s15b_bond_tantri", 0, &"s15b_bond_lingga", 0)
	g.add_connection(&"s15b_bond_lingga", 0, &"s15b_bond_baskara_minus", 0)
	g.add_connection(&"s15b_bond_baskara_minus", 0, &"s16b_scope_end", 0)
	g.add_connection(&"s16b_scope_end", 0, &"s17_log_epilogue", 0)

	g.add_connection(&"s17_log_epilogue", 0, &"s17b_flag_done", 0)
	g.add_connection(&"s17b_flag_done", 0, &"s18_complete_quest", 0)
	g.add_connection(&"s18_complete_quest", 0, &"s19_end_complete", 0)

	return g


func _validate_graph(graph: QuestGraphResource) -> int:
	var errors: int = 0
	for nid: Variant in graph.nodes.keys():
		var node: GraphNodeResource = graph.nodes[nid] as GraphNodeResource
		if node == null:
			push_error("[build_quest_balai] Node '%s' null." % str(nid))
			errors += 1
			continue
		var res_list: Array[ValidationResult] = node._validate({})
		for vr: ValidationResult in res_list:
			if vr.severity == ValidationResult.Severity.ERROR:
				push_error("[build_quest_balai] Validation ERROR pada %s: %s" % [str(vr.node_id), vr.message])
				errors += 1

	for c: Dictionary in graph.connections:
		var fn: StringName = c.get("from_node", &"") as StringName
		var fp: int = int(c.get("from_port", -1))
		var tn: StringName = c.get("to_node", &"") as StringName
		var tp: int = int(c.get("to_port", -1))
		if not graph.nodes.has(fn) or not graph.nodes.has(tn):
			push_error("[build_quest_balai] Koneksi menuju/dari node tidak ada: %s -> %s" % [str(fn), str(tn)])
			errors += 1
			continue
		var fnode: GraphNodeResource = graph.nodes[fn] as GraphNodeResource
		var tnode: GraphNodeResource = graph.nodes[tn] as GraphNodeResource
		if fp < 0 or fp >= fnode.output_ports.size():
			push_error("[build_quest_balai] Port keluar invalid: %s[%d] (max %d)" % [str(fn), fp, fnode.output_ports.size()])
			errors += 1
		if tp < 0 or tp >= tnode.input_ports.size():
			push_error("[build_quest_balai] Port masuk invalid: %s[%d] (max %d)" % [str(tn), tp, tnode.input_ports.size()])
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

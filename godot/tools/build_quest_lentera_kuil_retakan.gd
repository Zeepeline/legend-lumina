extends SceneTree
## Generator headless untuk graf Quest Weaver ke-8 (Okta-Quest 8/8):
## "Lentera Kuil di Atas Retakan" (Kuil & Katedral: Pendeta Elian x Pertapa Sura x Penjaga Nila x Uskup Vaelen x Rektor Seno, 2 cabang).
##
## Jalankan:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/build_quest_lentera_kuil_retakan.gd

const OUTPUT_DIR: String = "res://data/quests_weaver"
const OUTPUT_PATH: String = "res://data/quests_weaver/lentera_kuil_retakan.quest"
const QUEST_ID: StringName = &"bm_lentera_kuil_retakan"


func _initialize() -> void:
	var ok: bool = _build_and_verify()
	quit(0 if ok else 1)


func _build_and_verify() -> bool:
	var abs_dir: String = ProjectSettings.globalize_path(OUTPUT_DIR)
	var mk_err: Error = DirAccess.make_dir_recursive_absolute(abs_dir)
	if mk_err != OK and mk_err != ERR_ALREADY_EXISTS:
		push_error("[build_quest_kuil] Gagal membuat direktori %s (err=%d)" % [abs_dir, mk_err])
		return false

	var graph: QuestGraphResource = _build_graph()

	var saver: QWFormat.QuestGraphFormatSaver = QWFormat.QuestGraphFormatSaver.new()
	var save_err: Error = saver._save(graph, OUTPUT_PATH)
	if save_err != OK:
		push_error("[build_quest_kuil] Gagal menyimpan %s (err=%d)" % [OUTPUT_PATH, save_err])
		return false

	var f: FileAccess = FileAccess.open(OUTPUT_PATH, FileAccess.READ)
	if f == null:
		push_error("[build_quest_kuil] Gagal membaca balik %s" % OUTPUT_PATH)
		return false
	var raw_var: Variant = f.get_var(true)
	f.close()
	if not (raw_var is Dictionary):
		push_error("[build_quest_kuil] Isi file .quest bukan Dictionary valid.")
		return false

	var loaded: QuestGraphResource = QuestGraphResource.new()
	loaded.from_dictionary(raw_var as Dictionary)

	if loaded.nodes.size() != graph.nodes.size():
		push_error("[build_quest_kuil] Jumlah node round-trip tidak cocok (%d vs %d)." % [loaded.nodes.size(), graph.nodes.size()])
		return false
	if loaded.connections.size() != graph.connections.size():
		push_error("[build_quest_kuil] Jumlah koneksi round-trip tidak cocok (%d vs %d)." % [loaded.connections.size(), graph.connections.size()])
		return false

	var err_count: int = _validate_graph(loaded)
	if err_count > 0:
		push_error("[build_quest_kuil] Ditemukan %d error validasi pada graf %s." % [err_count, OUTPUT_PATH])
		return false

	print_rich("[color=green][build_quest_kuil] OK[/color] Tersimpan: %s | nodes=%d | connections=%d | validation_errors=0" % [
		OUTPUT_PATH,
		loaded.nodes.size(),
		loaded.connections.size(),
	])
	return true


func _build_graph() -> QuestGraphResource:
	var g: QuestGraphResource = QuestGraphResource.new()
	g.editor_scroll_offset = Vector2.ZERO
	g.editor_zoom = 0.85

	# --- K00: Start ---
	var k00: StartNodeResource = StartNodeResource.new()
	k00.id = &"k00_start"
	k00.graph_position = Vector2(0.0, 220.0)
	k00.graph_category = "Misi Pilar Kuil & Katedral: Perawatan Warga vs Penjagaan Terpusat"
	g.add_node(k00)

	# --- K01: Quest Context ---
	var k01: QuestContextNodeResource = QuestContextNodeResource.new()
	k01.id = &"k01_context"
	k01.graph_position = Vector2(220.0, 180.0)
	k01.quest_type = QuestContextNodeResource.QuestType.SIDE
	k01.quest_id = QUEST_ID
	k01.quest_title = "Lentera Kuil di Atas Retakan"
	k01.quest_description = "Pendar lentera kristal tua di Kuil Penjaga Cahaya dan jalur lima desa makin melemah. Pendeta Elian, Pertapa Sura, dan Penjaga Nila mendorong perawatan terbuka bersama perajin desa, sementara Uskup Vaelen dan Rektor Seno menilai pemusatan stok di Katedral dan Akademi lebih aman dari pengumpul liar."
	k01.log_on_start = "Di altar Kuil Penjaga Cahaya, Pendeta Elian menunjukkan buku perawatan lentera lama yang retak pinggirnya beserta surat usulan pemusatan dari Katedral Lumina. Dengarkan kedua pihak sebelum ikut menimbang arah tata kelola lentera dan paku segel."
	k01.rewards = [
		{"id": &"gold", "amount": 215, "linked_objective_id": &"", "description": "Imbalan menengahi tata kelola lentera Kuil dan Katedral"},
		{"id": &"exp", "amount": 205, "linked_objective_id": &"", "description": "Pengalaman menimbang kemandirian desa dan pengawasan paku segel"},
	]
	g.add_node(k01)

	# --- K02: Branch prasyarat story_stage >= 15 (Bab 4-5) ---
	var k02: BranchNodeResource = BranchNodeResource.new()
	k02.id = &"k02_gate_stage15"
	k02.graph_position = Vector2(540.0, 180.0)
	k02.operator = BranchNodeResource.LogicOperator.AND
	k02.conditions.clear()
	var cond_stage: ConditionResource = ConditionResource.new()
	cond_stage.type = ConditionResource.ConditionType.CHECK_VARIABLE
	cond_stage.variable_name = &"story_stage"
	cond_stage.operator = ConditionResource.Operator.GREATER_OR_EQUAL
	cond_stage.expected_value_string = "15"
	k02.conditions.append(cond_stage)
	g.add_node(k02)

	var k_end_early: EndNodeResource = EndNodeResource.new()
	k_end_early.id = &"k02_end_blocked"
	k_end_early.graph_position = Vector2(860.0, 400.0)
	g.add_node(k_end_early)

	# --- K03: Log awal + flag bm_kuil_started ---
	var k03: TextNodeResource = TextNodeResource.new()
	k03.id = &"k03_log_intro"
	k03.graph_position = Vector2(860.0, 140.0)
	k03.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	k03.text_content = "Lentera kristal tua di pilar Kuil Penjaga Cahaya dan jalur desa meredup makin cepat. Perdebatan terbuka muncul antara membagi panduan perawatan ke perajin desa atau memusatkan seluruh stok serpihan di Katedral dan Akademi."
	g.add_node(k03)

	var k03b: EventNodeResource = _make_flag_event(&"k03b_flag_started", Vector2(1140.0, 140.0), &"bm_kuil_started", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(k03b)

	# --- K04: TaskNode Fase 1 Datangi Danau Cermin & Kuil ---
	var k04: TaskNodeResource = TaskNodeResource.new()
	k04.id = &"k04_task_arrival"
	k04.graph_position = Vector2(1400.0, 120.0)
	k04.objectives.clear()
	k04.objectives.append(_make_location_obj(
		&"obj_kuil_visit_lake",
		"Datangi Danau Cermin dan Kuil Penjaga Cahaya untuk memeriksa pilar lentera tua.",
		"lake",
		false
	))
	k04.objectives.append(_make_manual_obj(
		&"obj_kuil_read_manual",
		"Baca catatan perawatan lentera lama milik Pendeta Elian dan surat usulan Katedral Lumina.",
		false
	))
	g.add_node(k04)

	# --- K05: ParallelNode (2 Jalur Peninjauan Kuil & Katedral) ---
	var k05: ParallelNodeResource = ParallelNodeResource.new()
	k05.id = &"k05_parallel_audit"
	k05.graph_position = Vector2(1740.0, 120.0)
	k05.keep_listening = false
	k05.outputs.clear()
	k05.outputs.append(_make_parallel_port(&"Suara Kuil, Sura & Nila"))
	k05.outputs.append(_make_parallel_port(&"Hitungan Vaelen & Seno"))
	k05._update_ports_from_data()
	g.add_node(k05)

	# --- K06A / K06B: 2 TaskNode + Flag Petunjuk ---
	var k06a: TaskNodeResource = TaskNodeResource.new()
	k06a.id = &"k06a_clue_warga"
	k06a.graph_position = Vector2(2080.0, 0.0)
	k06a.objectives.clear()
	k06a.objectives.append(_make_manual_obj(
		&"obj_kuil_hear_sura",
		"Dengarkan pengalaman Pertapa Sura tentang lentera jalur rawa yang mati terlalu lama menunggu kiriman kota.",
		false
	))
	k06a.objectives.append(_make_manual_obj(
		&"obj_kuil_hear_nila",
		"Cocokkan catatan pos Puncak Beku bersama Penjaga Nila soal kemandirian perajin desa merawat pelita segel.",
		false
	))
	g.add_node(k06a)

	var k06a_flag: EventNodeResource = _make_flag_event(&"k06a_flag_warga", Vector2(2400.0, 0.0), &"bm_kuil_clue_warga", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(k06a_flag)

	var k06b: TaskNodeResource = TaskNodeResource.new()
	k06b.id = &"k06b_clue_katedral"
	k06b.graph_position = Vector2(2080.0, 260.0)
	k06b.objectives.clear()
	k06b.objectives.append(_make_manual_obj(
		&"obj_kuil_hear_vaelen",
		"Dengarkan kekhawatiran Uskup Vaelen di Katedral Lumina soal serpihan yang mudah diincar pengumpul liar.",
		false
	))
	k06b.objectives.append(_make_manual_obj(
		&"obj_kuil_hear_seno",
		"Periksa neraca cadangan kristal dan jadwal pengiriman terpusat bersama Rektor Seno di Akademi Cahaya.",
		false
	))
	g.add_node(k06b)

	var k06b_flag: EventNodeResource = _make_flag_event(&"k06b_flag_katedral", Vector2(2400.0, 260.0), &"bm_kuil_clue_katedral", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(k06b_flag)

	# --- K07: SynchronizeNode (2/2) ---
	var k07: SynchronizeNodeResource = SynchronizeNodeResource.new()
	k07.id = &"k07_sync_audit"
	k07.graph_position = Vector2(2700.0, 120.0)
	k07.keep_listening = false
	k07.logic_mode = SynchronizeNodeResource.LogicMode.EXCLUSIVE
	k07.inputs.clear()
	k07.inputs.append(_make_sync_input(&"Kuil & Jalur Luar"))
	k07.inputs.append(_make_sync_input(&"Katedral & Akademi"))
	k07.outputs.clear()
	k07.outputs.append(_make_sync_output(&"Telaah Lentera Lengkap", [
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.REQUIRED,
	]))
	k07._update_ports_from_data()
	g.add_node(k07)

	# --- K08: TextNode (Deskripsi keputusan) ---
	var k08: TextNodeResource = TextNodeResource.new()
	k08.id = &"k08_desc_verdict"
	k08.graph_position = Vector2(3040.0, 120.0)
	k08.target_property = TextNodeResource.TextTarget.SET_QUEST_DESCRIPTION
	k08.text_content = "Catatan Kuil, kesaksian Pertapa Sura dan Penjaga Nila, serta neraca Katedral dan Akademi sudah lengkap. Pilih antara perawatan terbuka bersama perajin lima desa atau penjagaan terpusat di bawah Katedral dan Akademi."
	g.add_node(k08)

	# --- K09: EventNode (bm_kuil_ready_for_verdict = true) ---
	var k09: EventNodeResource = _make_flag_event(&"k09_flag_verdict", Vector2(3340.0, 120.0), &"bm_kuil_ready_for_verdict", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(k09)

	# --- K10: EventListenerNode (menunggu pilihan .dialogue) ---
	var k10: EventListenerNodeResource = EventListenerNodeResource.new()
	k10.id = &"k10_listen_choice"
	k10.graph_position = Vector2(3600.0, 120.0)
	k10.event_name = &"kuil_verdict_selected"
	k10.use_simple_conditions = true
	k10.keep_listening = false
	k10.simple_conditions = [
		{"key": "choice", "op": EventListenerNodeResource.SimpleOperator.HAS, "value": ""},
	]
	g.add_node(k10)

	# --- K11: SwitchNode (kuil_branch_choice -> opsi_a / opsi_b) ---
	var k11: SwitchNodeResource = SwitchNodeResource.new()
	k11.id = &"k11_switch_branch"
	k11.graph_position = Vector2(3940.0, 120.0)
	k11.variable_name = &"kuil_branch_choice"
	k11.cases.clear()
	k11.cases.append(_make_switch_case("opsi_a", &"Opsi A: Perawatan Terbuka Warga"))
	k11.cases.append(_make_switch_case("opsi_b", &"Opsi B: Penjagaan Terpusat Katedral"))
	k11._update_ports_from_data()
	g.add_node(k11)

	# =========================================================================
	# CABANG OPSI A: Perawatan Terbuka Warga (Elian, Sura & Nila)
	# =========================================================================
	var k12a: StartScopeNodeResource = StartScopeNodeResource.new()
	k12a.id = &"k12a_scope_start"
	k12a.graph_position = Vector2(4300.0, -80.0)
	k12a.scope_id = &"bm_kuil_scope_opsi_a"
	k12a.max_executions = 1
	g.add_node(k12a)

	var k13a: TaskNodeResource = TaskNodeResource.new()
	k13a.id = &"k13a_task_warga"
	k13a.graph_position = Vector2(4580.0, -100.0)
	k13a.objectives.clear()
	k13a.objectives.append(_make_manual_obj(
		&"obj_kuil_share_guide",
		"Salin dan bagikan panduan perawatan lentera serta segel bersama Pendeta Elian kepada perajin lima desa.",
		false
	))
	k13a.objectives.append(_make_manual_obj(
		&"obj_kuil_set_watch",
		"Susun tanda kewaspadaan jalur luar bersama Pertapa Sura dan Penjaga Nila agar pengumpul liar cepat terdeteksi.",
		false
	))
	g.add_node(k13a)

	var k14a_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	k14a_give.id = &"k14a_give_rewards"
	k14a_give.graph_position = Vector2(4960.0, -100.0)
	k14a_give.action = GiveTakeItemNodeResource.Action.GIVE
	k14a_give.items = {&"gold": 200, &"exp": 210, &"herb": 3, &"ether": 2}
	k14a_give._update_ports_from_data()
	g.add_node(k14a_give)

	var k15a_var: SetVariableNodeResource = _make_set_var(&"k15a_var_outcome", Vector2(5240.0, -100.0), &"bm_kuil_outcome", "perawatan_terbuka_warga")
	g.add_node(k15a_var)

	var k15a_f1: EventNodeResource = _make_flag_event(&"k15a_flag_warga", Vector2(5500.0, -100.0), &"bm_kuil_rawat_warga", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(k15a_f1)

	var k15a_f2: EventNodeResource = _make_flag_event(&"k15a_flag_awasi", Vector2(5760.0, -100.0), &"bm_kuil_serpihan_sulit_diawasi", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(k15a_f2)

	var k15a_b1: EventNodeResource = _make_bond_event(&"k15a_bond_elian", Vector2(6020.0, -100.0), &"PendetaElian", 15)
	g.add_node(k15a_b1)

	var k15a_b2: EventNodeResource = _make_bond_event(&"k15a_bond_sura", Vector2(6280.0, -100.0), &"PertapaSura", 10)
	g.add_node(k15a_b2)

	var k15a_b3: EventNodeResource = _make_bond_event(&"k15a_bond_vaelen_minus", Vector2(6540.0, -100.0), &"npc_uskup_vaelen", -10)
	g.add_node(k15a_b3)

	var k16a: EndScopeNodeResource = EndScopeNodeResource.new()
	k16a.id = &"k16a_scope_end"
	k16a.graph_position = Vector2(6820.0, -100.0)
	k16a.scope_id = &"bm_kuil_scope_opsi_a"
	g.add_node(k16a)

	# =========================================================================
	# CABANG OPSI B: Penjagaan Terpusat Katedral (Vaelen & Seno)
	# =========================================================================
	var k12b: StartScopeNodeResource = StartScopeNodeResource.new()
	k12b.id = &"k12b_scope_start"
	k12b.graph_position = Vector2(4300.0, 320.0)
	k12b.scope_id = &"bm_kuil_scope_opsi_b"
	k12b.max_executions = 1
	g.add_node(k12b)

	var k13b: TaskNodeResource = TaskNodeResource.new()
	k13b.id = &"k13b_task_katedral"
	k13b.graph_position = Vector2(4580.0, 300.0)
	k13b.objectives.clear()
	k13b.objectives.append(_make_manual_obj(
		&"obj_kuil_lock_vault",
		"Sahkan pencatatan terpusat cadangan serpihan kristal bersama Uskup Vaelen di Katedral Lumina.",
		false
	))
	k13b.objectives.append(_make_manual_obj(
		&"obj_kuil_schedule_quota",
		"Susun jadwal kiriman kuota lentera berkala dari Kota Lumina bersama Rektor Seno.",
		false
	))
	g.add_node(k13b)

	var k14b_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	k14b_give.id = &"k14b_give_rewards"
	k14b_give.graph_position = Vector2(4960.0, 300.0)
	k14b_give.action = GiveTakeItemNodeResource.Action.GIVE
	k14b_give.items = {&"gold": 230, &"exp": 200, &"shard": 2, &"hi_potion": 2}
	k14b_give._update_ports_from_data()
	g.add_node(k14b_give)

	var k15b_var: SetVariableNodeResource = _make_set_var(&"k15b_var_outcome", Vector2(5240.0, 300.0), &"bm_kuil_outcome", "penjagaan_terpusat_katedral")
	g.add_node(k15b_var)

	var k15b_f1: EventNodeResource = _make_flag_event(&"k15b_flag_katedral", Vector2(5500.0, 300.0), &"bm_kuil_jaga_katedral", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(k15b_f1)

	var k15b_f2: EventNodeResource = _make_flag_event(&"k15b_flag_kuota", Vector2(5760.0, 300.0), &"bm_kuil_desa_bergantung_kuota", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(k15b_f2)

	var k15b_b1: EventNodeResource = _make_bond_event(&"k15b_bond_vaelen", Vector2(6020.0, 300.0), &"npc_uskup_vaelen", 20)
	g.add_node(k15b_b1)

	var k15b_b2: EventNodeResource = _make_bond_event(&"k15b_bond_seno", Vector2(6280.0, 300.0), &"npc_seno", 15)
	g.add_node(k15b_b2)

	var k15b_b3: EventNodeResource = _make_bond_event(&"k15b_bond_elian_minus", Vector2(6540.0, 300.0), &"PendetaElian", -10)
	g.add_node(k15b_b3)

	var k16b: EndScopeNodeResource = EndScopeNodeResource.new()
	k16b.id = &"k16b_scope_end"
	k16b.graph_position = Vector2(6820.0, 300.0)
	k16b.scope_id = &"bm_kuil_scope_opsi_b"
	g.add_node(k16b)

	# =========================================================================
	# KONVERGENSI & PENUTUP MISI
	# =========================================================================
	var k17: TextNodeResource = TextNodeResource.new()
	k17.id = &"k17_log_epilogue"
	k17.graph_position = Vector2(7180.0, 120.0)
	k17.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	k17.text_content = "Tata kelola lentera kristal Kuil Penjaga Cahaya dan jalur desa telah ditetapkan. Keseimbangan antara kemandirian perajin lima desa dan pengawasan ketat Katedral kini membentuk cara warga menjaga terang di atas retakan."
	g.add_node(k17)

	var k17b: EventNodeResource = _make_flag_event(&"k17b_flag_done", Vector2(7480.0, 120.0), &"bm_kuil_done", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(k17b)

	var k18: QuestNodeResource = QuestNodeResource.new()
	k18.id = &"k18_complete_quest"
	k18.graph_position = Vector2(7760.0, 120.0)
	k18.target_quest_id = QUEST_ID
	k18.action = QuestNodeResource.QuestAction.COMPLETE
	g.add_node(k18)

	var k19: EndNodeResource = EndNodeResource.new()
	k19.id = &"k19_end_complete"
	k19.graph_position = Vector2(8040.0, 120.0)
	g.add_node(k19)

	# =========================================================================
	# KONEKSI ANTAR NODE
	# =========================================================================
	g.add_connection(&"k00_start", 0, &"k01_context", 0)
	g.add_connection(&"k01_context", 0, &"k02_gate_stage15", 0)
	g.add_connection(&"k02_gate_stage15", 0, &"k03_log_intro", 0)
	g.add_connection(&"k02_gate_stage15", 1, &"k02_end_blocked", 0)
	g.add_connection(&"k03_log_intro", 0, &"k03b_flag_started", 0)
	g.add_connection(&"k03b_flag_started", 0, &"k04_task_arrival", 0)
	g.add_connection(&"k04_task_arrival", 0, &"k05_parallel_audit", 0)

	g.add_connection(&"k05_parallel_audit", 0, &"k06a_clue_warga", 0)
	g.add_connection(&"k05_parallel_audit", 1, &"k06b_clue_katedral", 0)
	g.add_connection(&"k06a_clue_warga", 0, &"k06a_flag_warga", 0)
	g.add_connection(&"k06b_clue_katedral", 0, &"k06b_flag_katedral", 0)
	g.add_connection(&"k06a_flag_warga", 0, &"k07_sync_audit", 0)
	g.add_connection(&"k06b_flag_katedral", 0, &"k07_sync_audit", 1)

	g.add_connection(&"k07_sync_audit", 0, &"k08_desc_verdict", 0)
	g.add_connection(&"k08_desc_verdict", 0, &"k09_flag_verdict", 0)
	g.add_connection(&"k09_flag_verdict", 0, &"k10_listen_choice", 0)
	g.add_connection(&"k10_listen_choice", 0, &"k11_switch_branch", 0)

	g.add_connection(&"k11_switch_branch", 0, &"k12a_scope_start", 0)
	g.add_connection(&"k11_switch_branch", 1, &"k12b_scope_start", 0)
	g.add_connection(&"k11_switch_branch", 2, &"k02_end_blocked", 0)

	g.add_connection(&"k12a_scope_start", 0, &"k13a_task_warga", 0)
	g.add_connection(&"k13a_task_warga", 0, &"k14a_give_rewards", 0)
	g.add_connection(&"k14a_give_rewards", 0, &"k15a_var_outcome", 0)
	g.add_connection(&"k15a_var_outcome", 0, &"k15a_flag_warga", 0)
	g.add_connection(&"k15a_flag_warga", 0, &"k15a_flag_awasi", 0)
	g.add_connection(&"k15a_flag_awasi", 0, &"k15a_bond_elian", 0)
	g.add_connection(&"k15a_bond_elian", 0, &"k15a_bond_sura", 0)
	g.add_connection(&"k15a_bond_sura", 0, &"k15a_bond_vaelen_minus", 0)
	g.add_connection(&"k15a_bond_vaelen_minus", 0, &"k16a_scope_end", 0)
	g.add_connection(&"k16a_scope_end", 0, &"k17_log_epilogue", 0)

	g.add_connection(&"k12b_scope_start", 0, &"k13b_task_katedral", 0)
	g.add_connection(&"k13b_task_katedral", 0, &"k14b_give_rewards", 0)
	g.add_connection(&"k14b_give_rewards", 0, &"k15b_var_outcome", 0)
	g.add_connection(&"k15b_var_outcome", 0, &"k15b_flag_katedral", 0)
	g.add_connection(&"k15b_flag_katedral", 0, &"k15b_flag_kuota", 0)
	g.add_connection(&"k15b_flag_kuota", 0, &"k15b_bond_vaelen", 0)
	g.add_connection(&"k15b_bond_vaelen", 0, &"k15b_bond_seno", 0)
	g.add_connection(&"k15b_bond_seno", 0, &"k15b_bond_elian_minus", 0)
	g.add_connection(&"k15b_bond_elian_minus", 0, &"k16b_scope_end", 0)
	g.add_connection(&"k16b_scope_end", 0, &"k17_log_epilogue", 0)

	g.add_connection(&"k17_log_epilogue", 0, &"k17b_flag_done", 0)
	g.add_connection(&"k17b_flag_done", 0, &"k18_complete_quest", 0)
	g.add_connection(&"k18_complete_quest", 0, &"k19_end_complete", 0)

	return g


func _validate_graph(graph: QuestGraphResource) -> int:
	var errors: int = 0
	for nid: Variant in graph.nodes.keys():
		var node: GraphNodeResource = graph.nodes[nid] as GraphNodeResource
		if node == null:
			push_error("[build_quest_kuil] Node '%s' null." % str(nid))
			errors += 1
			continue
		var res_list: Array[ValidationResult] = node._validate({})
		for vr: ValidationResult in res_list:
			if vr.severity == ValidationResult.Severity.ERROR:
				push_error("[build_quest_kuil] Validation ERROR pada %s: %s" % [str(vr.node_id), vr.message])
				errors += 1

	for c: Dictionary in graph.connections:
		var fn: StringName = c.get("from_node", &"") as StringName
		var fp: int = int(c.get("from_port", -1))
		var tn: StringName = c.get("to_node", &"") as StringName
		var tp: int = int(c.get("to_port", -1))
		if not graph.nodes.has(fn) or not graph.nodes.has(tn):
			push_error("[build_quest_kuil] Koneksi menuju/dari node tidak ada: %s -> %s" % [str(fn), str(tn)])
			errors += 1
			continue
		var fnode: GraphNodeResource = graph.nodes[fn] as GraphNodeResource
		var tnode: GraphNodeResource = graph.nodes[tn] as GraphNodeResource
		if fp < 0 or fp >= fnode.output_ports.size():
			push_error("[build_quest_kuil] Port keluar invalid: %s[%d] (max %d)" % [str(fn), fp, fnode.output_ports.size()])
			errors += 1
		if tp < 0 or tp >= tnode.input_ports.size():
			push_error("[build_quest_kuil] Port masuk invalid: %s[%d] (max %d)" % [str(tn), tp, tnode.input_ports.size()])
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

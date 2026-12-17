extends SceneTree
## Generator headless untuk graf purwarupa Quest Weaver Benang Merah 2:
## "Tapal di Jalan Sunyi" & "Tinta di Atas Kontrak" (Rantai Serpihan Kristal, 3 cabang).
##
## Jalankan:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/build_quest_tapal_jalan_sunyi.gd

const OUTPUT_DIR: String = "res://data/quests_weaver"
const OUTPUT_PATH: String = "res://data/quests_weaver/tapal_jalan_sunyi.quest"
const QUEST_ID: StringName = &"bm2_rantai_kristal"


func _initialize() -> void:
	var ok: bool = _build_and_verify()
	quit(0 if ok else 1)


func _build_and_verify() -> bool:
	var abs_dir: String = ProjectSettings.globalize_path(OUTPUT_DIR)
	var mk_err: Error = DirAccess.make_dir_recursive_absolute(abs_dir)
	if mk_err != OK and mk_err != ERR_ALREADY_EXISTS:
		push_error("[build_quest_bm2] Gagal membuat direktori %s (err=%d)" % [abs_dir, mk_err])
		return false

	var graph: QuestGraphResource = _build_graph()

	var saver: QWFormat.QuestGraphFormatSaver = QWFormat.QuestGraphFormatSaver.new()
	var save_err: Error = saver._save(graph, OUTPUT_PATH)
	if save_err != OK:
		push_error("[build_quest_bm2] Gagal menyimpan %s (err=%d)" % [OUTPUT_PATH, save_err])
		return false

	var f: FileAccess = FileAccess.open(OUTPUT_PATH, FileAccess.READ)
	if f == null:
		push_error("[build_quest_bm2] Gagal membaca balik %s" % OUTPUT_PATH)
		return false
	var raw_var: Variant = f.get_var(true)
	f.close()
	if not (raw_var is Dictionary):
		push_error("[build_quest_bm2] Isi file .quest bukan Dictionary valid.")
		return false

	var loaded: QuestGraphResource = QuestGraphResource.new()
	loaded.from_dictionary(raw_var as Dictionary)

	if loaded.nodes.size() != graph.nodes.size():
		push_error("[build_quest_bm2] Jumlah node round-trip tidak cocok (%d vs %d)." % [loaded.nodes.size(), graph.nodes.size()])
		return false
	if loaded.connections.size() != graph.connections.size():
		push_error("[build_quest_bm2] Jumlah koneksi round-trip tidak cocok (%d vs %d)." % [loaded.connections.size(), graph.connections.size()])
		return false

	var err_count: int = _validate_graph(loaded)
	if err_count > 0:
		push_error("[build_quest_bm2] Ditemukan %d error validasi pada graf %s." % [err_count, OUTPUT_PATH])
		return false

	print_rich("[color=green][build_quest_bm2] OK[/color] Tersimpan: %s | nodes=%d | connections=%d | validation_errors=0" % [
		OUTPUT_PATH,
		loaded.nodes.size(),
		loaded.connections.size(),
	])
	return true


func _build_graph() -> QuestGraphResource:
	var g: QuestGraphResource = QuestGraphResource.new()
	g.editor_scroll_offset = Vector2.ZERO
	g.editor_zoom = 0.85

	# --- M00: Start ---
	var m00: StartNodeResource = StartNodeResource.new()
	m00.id = &"m00_start"
	m00.graph_position = Vector2(0.0, 260.0)
	m00.graph_category = "Benang Merah 2: Rantai Serpihan Kristal"
	g.add_node(m00)

	# --- M01: Quest Context ---
	var m01: QuestContextNodeResource = QuestContextNodeResource.new()
	m01.id = &"m01_context"
	m01.graph_position = Vector2(220.0, 220.0)
	m01.quest_type = QuestContextNodeResource.QuestType.MAIN
	m01.quest_id = QUEST_ID
	m01.quest_title = "Tapal di Jalan Sunyi"
	m01.quest_description = "Kontrak kios Galih di Desa Lumina dan larinya kuda beban Juragan Mahesa di jalan tikus timur membuka jejak rantai serpihan kristal. Telusuri bukti di Desa Lumina, Desa Ternak, dan Gerbang Kota sebelum peti terakhir lepas."
	m01.log_on_start = "Kuda beban bermata merah milik Juragan Mahesa kabur di jalur berbatu timur sambil membawa peti serpihan kristal retak, sementara Galih menyiapkan kontrak pasokan eksklusif untuk kios Bu Sari."
	m01.rewards = [
		{"id": &"gold", "amount": 190, "linked_objective_id": &"", "description": "Upah penelusuran rantai serpihan kristal"},
		{"id": &"exp", "amount": 150, "linked_objective_id": &"", "description": "Pengalaman menyingkap jalur kafilah timur"},
	]
	g.add_node(m01)

	# --- M02: Branch prasyarat story_stage >= 17 ---
	var m02: BranchNodeResource = BranchNodeResource.new()
	m02.id = &"m02_gate_stage17"
	m02.graph_position = Vector2(540.0, 220.0)
	m02.operator = BranchNodeResource.LogicOperator.AND
	m02.conditions.clear()
	var cond_stage: ConditionResource = ConditionResource.new()
	cond_stage.type = ConditionResource.ConditionType.CHECK_VARIABLE
	cond_stage.variable_name = &"story_stage"
	cond_stage.operator = ConditionResource.Operator.GREATER_OR_EQUAL
	cond_stage.expected_value_string = "17"
	m02.conditions.append(cond_stage)
	g.add_node(m02)

	var m_end_early: EndNodeResource = EndNodeResource.new()
	m_end_early.id = &"m02_end_blocked"
	m_end_early.graph_position = Vector2(860.0, 440.0)
	g.add_node(m_end_early)

	# --- M03: Log awal + flag bm2_started ---
	var m03: TextNodeResource = TextNodeResource.new()
	m03.id = &"m03_log_intro"
	m03.graph_position = Vector2(860.0, 180.0)
	m03.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	m03.text_content = "Dua jejak yang tampak terpisah di Desa Lumina dan Desa Ternak ternyata merujuk pada makelar Serikat Dagang yang sama."
	g.add_node(m03)

	var m03b: EventNodeResource = _make_flag_event(&"m03b_flag_started", Vector2(1140.0, 180.0), &"bm2_started", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(m03b)

	# --- M04: TaskNode Fase 1 Jejak Awal ---
	var m04: TaskNodeResource = TaskNodeResource.new()
	m04.id = &"m04_task_initial"
	m04.graph_position = Vector2(1400.0, 160.0)
	m04.objectives.clear()
	m04.objectives.append(_make_location_obj(
		&"obj_visit_ternak",
		"Datangi Desa Ternak di jalur kafilah timur.",
		"desa_ternak",
		false
	))
	m04.objectives.append(_make_manual_obj(
		&"obj_check_draft_galih",
		"Periksa draf kontrak pasokan kios Bu Sari yang disiapkan Galih.",
		false
	))
	m04.objectives.append(_make_manual_obj(
		&"obj_track_runaway_horse",
		"Lacak kuda beban bermata merah milik Juragan Mahesa di jalan tikus timur.",
		false
	))
	g.add_node(m04)

	# --- M05: ParallelNode (3 Jalur Bukti) ---
	var m05: ParallelNodeResource = ParallelNodeResource.new()
	m05.id = &"m05_parallel_clues"
	m05.graph_position = Vector2(1740.0, 160.0)
	m05.keep_listening = false
	m05.outputs.clear()
	m05.outputs.append(_make_parallel_port(&"Draf Kontrak"))
	m05.outputs.append(_make_parallel_port(&"Jalan Tikus"))
	m05.outputs.append(_make_parallel_port(&"Buku Gerbang"))
	m05._update_ports_from_data()
	g.add_node(m05)

	# --- M06A / M06B / M06C: 3 TaskNode + Flag Petunjuk ---
	var m06a: TaskNodeResource = TaskNodeResource.new()
	m06a.id = &"m06a_clue_klausul"
	m06a.graph_position = Vector2(2080.0, -60.0)
	m06a.objectives.clear()
	m06a.objectives.append(_make_manual_obj(
		&"obj_clue_klausul",
		"Teliti klausul denda tersembunyi dan sketsa rute pinggiran hutan milik Galih.",
		false
	))
	g.add_node(m06a)

	var m06a_flag: EventNodeResource = _make_flag_event(&"m06a_flag_klausul", Vector2(2380.0, -60.0), &"bm2_clue_klausul", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(m06a_flag)

	var m06b: TaskNodeResource = TaskNodeResource.new()
	m06b.id = &"m06b_clue_jalur"
	m06b.graph_position = Vector2(2080.0, 180.0)
	m06b.objectives.clear()
	m06b.objectives.append(_make_manual_obj(
		&"obj_clue_jalan_tikus",
		"Dengarkan pengakuan Juragan Mahesa soal sewa jalur berbatu timur.",
		false
	))
	g.add_node(m06b)

	var m06b_flag: EventNodeResource = _make_flag_event(&"m06b_flag_jalur", Vector2(2380.0, 180.0), &"bm2_clue_jalan_tikus", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(m06b_flag)

	var m06c: TaskNodeResource = TaskNodeResource.new()
	m06c.id = &"m06c_clue_manifes"
	m06c.graph_position = Vector2(2080.0, 420.0)
	m06c.objectives.clear()
	m06c.objectives.append(_make_manual_obj(
		&"obj_clue_manifes",
		"Cocokkan selisih tiga peti kristal dengan buku pos Kapten Bratasena di Gerbang Kota.",
		true
	))
	g.add_node(m06c)

	var m06c_flag: EventNodeResource = _make_flag_event(&"m06c_flag_manifes", Vector2(2380.0, 420.0), &"bm2_clue_manifes", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(m06c_flag)

	# --- M07: SynchronizeNode (Minimal 2 dari 3 petunjuk terkumpul) ---
	var m07: SynchronizeNodeResource = SynchronizeNodeResource.new()
	m07.id = &"m07_sync_clues"
	m07.graph_position = Vector2(2680.0, 160.0)
	m07.keep_listening = false
	m07.logic_mode = SynchronizeNodeResource.LogicMode.EXCLUSIVE
	m07.inputs.clear()
	m07.inputs.append(_make_sync_input(&"Klausul"))
	m07.inputs.append(_make_sync_input(&"Jalan Tikus"))
	m07.inputs.append(_make_sync_input(&"Manifes"))
	m07.outputs.clear()
	m07.outputs.append(_make_sync_output(&"Klausul + Jalan Tikus", [
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.IGNORE,
	]))
	m07.outputs.append(_make_sync_output(&"Klausul + Manifes", [
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.IGNORE,
		SynchronizeNodeResource.InputState.REQUIRED,
	]))
	m07.outputs.append(_make_sync_output(&"Jalan Tikus + Manifes", [
		SynchronizeNodeResource.InputState.IGNORE,
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.REQUIRED,
	]))
	m07._update_ports_from_data()
	g.add_node(m07)

	# --- M08: TextNode (Deskripsi keputusan) ---
	var m08: TextNodeResource = TextNodeResource.new()
	m08.id = &"m08_desc_verdict"
	m08.graph_position = Vector2(3020.0, 160.0)
	m08.target_property = TextNodeResource.TextTarget.SET_QUEST_DESCRIPTION
	m08.text_content = "Rantai darat serpihan kristal telah terpetakan. Tentukan sikap: dukung kontrak terbatas sambil selamatkan kuda Mahesa, bongkar klausul dan lapor ke Kapten Bratasena, atau tandai peti terakhir memakai serbuk lumut bersama Kinanti."
	g.add_node(m08)

	# --- M09: EventNode (bm2_ready_for_verdict = true) ---
	var m09: EventNodeResource = _make_flag_event(&"m09_flag_verdict", Vector2(3320.0, 160.0), &"bm2_ready_for_verdict", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(m09)

	# --- M10: EventListenerNode (menunggu pilihan .dialogue) ---
	var m10: EventListenerNodeResource = EventListenerNodeResource.new()
	m10.id = &"m10_listen_choice"
	m10.graph_position = Vector2(3580.0, 160.0)
	m10.event_name = &"bm2_verdict_selected"
	m10.use_simple_conditions = true
	m10.keep_listening = false
	m10.simple_conditions = [
		{"key": "choice", "op": EventListenerNodeResource.SimpleOperator.HAS, "value": ""},
	]
	g.add_node(m10)

	# --- M11: SwitchNode (bm2_branch_choice -> opsi_a / opsi_b / opsi_c) ---
	var m11: SwitchNodeResource = SwitchNodeResource.new()
	m11.id = &"m11_switch_branch"
	m11.graph_position = Vector2(3920.0, 160.0)
	m11.variable_name = &"bm2_branch_choice"
	m11.cases.clear()
	m11.cases.append(_make_switch_case("opsi_a", &"Opsi A: Kontrak Terbatas"))
	m11.cases.append(_make_switch_case("opsi_b", &"Opsi B: Bongkar & Sita"))
	m11.cases.append(_make_switch_case("opsi_c", &"Opsi C: Tandai Peti"))
	m11._update_ports_from_data()
	g.add_node(m11)

	# =========================================================================
	# CABANG OPSI A: Kontrak Terbatas & Selamatkan Kuda Mahesa Diam-Diam
	# =========================================================================
	var m12a: StartScopeNodeResource = StartScopeNodeResource.new()
	m12a.id = &"m12a_scope_start"
	m12a.graph_position = Vector2(4280.0, -260.0)
	m12a.scope_id = &"bm2_scope_opsi_a"
	m12a.max_executions = 1
	g.add_node(m12a)

	var m13a: TaskNodeResource = TaskNodeResource.new()
	m13a.id = &"m13a_task_kontrak"
	m13a.graph_position = Vector2(4560.0, -280.0)
	m13a.objectives.clear()
	m13a.objectives.append(_make_manual_obj(
		&"obj_sign_limited",
		"Dampingi pengesahan kontrak pasokan terbatas bersama Galih di kios Bu Sari.",
		false
	))
	m13a.objectives.append(_make_manual_obj(
		&"obj_quiet_release",
		"Bantu Juragan Mahesa mengamankan kuda beban dan menerima peta jalan tikus.",
		false
	))
	g.add_node(m13a)

	var m14a_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	m14a_give.id = &"m14a_give_rewards"
	m14a_give.graph_position = Vector2(4920.0, -280.0)
	m14a_give.action = GiveTakeItemNodeResource.Action.GIVE
	m14a_give.items = {&"gold": 200, &"exp": 130, &"sea_salt": 2}
	m14a_give._update_ports_from_data()
	g.add_node(m14a_give)

	var m15a_var: SetVariableNodeResource = _make_set_var(&"m15a_var_outcome", Vector2(5200.0, -280.0), &"bm2_outcome", "kontrak_galih_aktif")
	g.add_node(m15a_var)

	var m15a_f1: EventNodeResource = _make_flag_event(&"m15a_flag_kontrak", Vector2(5460.0, -280.0), &"bm2_kontrak_galih_aktif", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(m15a_f1)

	var m15a_f2: EventNodeResource = _make_flag_event(&"m15a_flag_scav", Vector2(5720.0, -280.0), &"bm2_forest_scavengers_spawn", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(m15a_f2)

	var m15a_b1: EventNodeResource = _make_bond_event(&"m15a_bond_galih", Vector2(5980.0, -280.0), &"npc_galih", 15)
	g.add_node(m15a_b1)

	var m15a_b2: EventNodeResource = _make_bond_event(&"m15a_bond_mahesa", Vector2(6240.0, -280.0), &"npc_mahesa", 15)
	g.add_node(m15a_b2)

	var m16a: EndScopeNodeResource = EndScopeNodeResource.new()
	m16a.id = &"m16a_scope_end"
	m16a.graph_position = Vector2(6500.0, -280.0)
	m16a.scope_id = &"bm2_scope_opsi_a"
	g.add_node(m16a)

	# =========================================================================
	# CABANG OPSI B: Bongkar Klausul & Serahkan Jalur ke Kapten Bratasena
	# =========================================================================
	var m12b: StartScopeNodeResource = StartScopeNodeResource.new()
	m12b.id = &"m12b_scope_start"
	m12b.graph_position = Vector2(4280.0, 160.0)
	m12b.scope_id = &"bm2_scope_opsi_b"
	m12b.max_executions = 1
	g.add_node(m12b)

	var m13b: TaskNodeResource = TaskNodeResource.new()
	m13b.id = &"m13b_task_sita"
	m13b.graph_position = Vector2(4560.0, 140.0)
	m13b.objectives.clear()
	m13b.objectives.append(_make_manual_obj(
		&"obj_expose_klausul",
		"Buka klausul denda tersembunyi di hadapan Bu Sari dan Tetua Bram.",
		false
	))
	m13b.objectives.append(_make_location_obj(
		&"obj_enter_kgate_bm2",
		"Datangi Pos Garnisun di Gerbang Kota Lumina.",
		"kgate",
		false
	))
	m13b.objectives.append(_make_manual_obj(
		&"obj_handover_bratasena",
		"Serahkan peti retak dan peta jalan tikus timur kepada Kapten Bratasena.",
		false
	))
	g.add_node(m13b)

	var m14b_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	m14b_give.id = &"m14b_give_rewards"
	m14b_give.graph_position = Vector2(4920.0, 140.0)
	m14b_give.action = GiveTakeItemNodeResource.Action.GIVE
	m14b_give.items = {&"gold": 170, &"exp": 150, &"ore": 2, &"hi_potion": 1}
	m14b_give._update_ports_from_data()
	g.add_node(m14b_give)

	var m15b_var: SetVariableNodeResource = _make_set_var(&"m15b_var_outcome", Vector2(5200.0, 140.0), &"bm2_outcome", "jalur_tikus_disegel")
	g.add_node(m15b_var)

	var m15b_f1: EventNodeResource = _make_flag_event(&"m15b_flag_segel", Vector2(5460.0, 140.0), &"bm2_jalur_tikus_disegel", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(m15b_f1)

	var m15b_f2: EventNodeResource = _make_flag_event(&"m15b_flag_denda", Vector2(5720.0, 140.0), &"bm2_galih_fined", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(m15b_f2)

	var m15b_b1: EventNodeResource = _make_bond_event(&"m15b_bond_bram", Vector2(5980.0, 140.0), &"TetuaBram", 15)
	g.add_node(m15b_b1)

	var m15b_b2: EventNodeResource = _make_bond_event(&"m15b_bond_bratasena", Vector2(6240.0, 140.0), &"npc_bratasena", 15)
	g.add_node(m15b_b2)

	var m16b: EndScopeNodeResource = EndScopeNodeResource.new()
	m16b.id = &"m16b_scope_end"
	m16b.graph_position = Vector2(6500.0, 140.0)
	m16b.scope_id = &"bm2_scope_opsi_b"
	g.add_node(m16b)

	# =========================================================================
	# CABANG OPSI C: Tandai Peti Terakhir Bersama Kinanti untuk Jebak Makelar
	# =========================================================================
	var m12c: StartScopeNodeResource = StartScopeNodeResource.new()
	m12c.id = &"m12c_scope_start"
	m12c.graph_position = Vector2(4280.0, 560.0)
	m12c.scope_id = &"bm2_scope_opsi_c"
	m12c.max_executions = 1
	g.add_node(m12c)

	var m13c: TaskNodeResource = TaskNodeResource.new()
	m13c.id = &"m13c_task_jebak"
	m13c.graph_position = Vector2(4560.0, 540.0)
	m13c.objectives.clear()
	m13c.objectives.append(_make_manual_obj(
		&"obj_mark_crate",
		"Taburkan serbuk lumut lumen bersama Kinanti pada peti kristal terakhir.",
		false
	))
	m13c.objectives.append(_make_kill_obj(
		&"obj_defeat_thugs",
		"Halau preman pengawal jalur tikus Serikat saat penyergapan (2 musuh).",
		{&"slaver": 2}
	))
	g.add_node(m13c)

	var m14c_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	m14c_give.id = &"m14c_give_rewards"
	m14c_give.graph_position = Vector2(4920.0, 540.0)
	m14c_give.action = GiveTakeItemNodeResource.Action.GIVE
	m14c_give.items = {&"gold": 190, &"exp": 175, &"shard": 1}
	m14c_give._update_ports_from_data()
	g.add_node(m14c_give)

	var m15c_var: SetVariableNodeResource = _make_set_var(&"m15c_var_outcome", Vector2(5200.0, 540.0), &"bm2_outcome", "peti_bertanda_dilacak")
	g.add_node(m15c_var)

	var m15c_f1: EventNodeResource = _make_flag_event(&"m15c_flag_lacak", Vector2(5460.0, 540.0), &"bm2_peti_bertanda_dilacak", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(m15c_f1)

	var m15c_f2: EventNodeResource = _make_flag_event(&"m15c_flag_dananjaya", Vector2(5720.0, 540.0), &"bm2_dananjaya_evidence", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(m15c_f2)

	var m15c_b1: EventNodeResource = _make_bond_event(&"m15c_bond_kinanti", Vector2(5980.0, 540.0), &"npc_kinanti", 20)
	g.add_node(m15c_b1)

	var m16c: EndScopeNodeResource = EndScopeNodeResource.new()
	m16c.id = &"m16c_scope_end"
	m16c.graph_position = Vector2(6500.0, 540.0)
	m16c.scope_id = &"bm2_scope_opsi_c"
	g.add_node(m16c)

	# =========================================================================
	# KONVERGENSI & PENUTUP MISI
	# =========================================================================
	var m17: TextNodeResource = TextNodeResource.new()
	m17.id = &"m17_log_epilogue"
	m17.graph_position = Vector2(6840.0, 140.0)
	m17.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	m17.text_content = "Jalur rantai serpihan kristal dari Desa Lumina hingga Desa Ternak telah ditentukan arahnya. Pengaruhnya akan segera terasa di pasar, gerbang kota, dan pos kafilah timur."
	g.add_node(m17)

	var m17b: EventNodeResource = _make_flag_event(&"m17b_flag_done", Vector2(7140.0, 140.0), &"bm2_done", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(m17b)

	var m18: QuestNodeResource = QuestNodeResource.new()
	m18.id = &"m18_complete_quest"
	m18.graph_position = Vector2(7420.0, 140.0)
	m18.target_quest_id = QUEST_ID
	m18.action = QuestNodeResource.QuestAction.COMPLETE
	g.add_node(m18)

	var m19: EndNodeResource = EndNodeResource.new()
	m19.id = &"m19_end_complete"
	m19.graph_position = Vector2(7700.0, 140.0)
	g.add_node(m19)

	# =========================================================================
	# KONEKSI ANTAR NODE
	# =========================================================================
	g.add_connection(&"m00_start", 0, &"m01_context", 0)
	g.add_connection(&"m01_context", 0, &"m02_gate_stage17", 0)
	g.add_connection(&"m02_gate_stage17", 0, &"m03_log_intro", 0)
	g.add_connection(&"m02_gate_stage17", 1, &"m02_end_blocked", 0)
	g.add_connection(&"m03_log_intro", 0, &"m03b_flag_started", 0)
	g.add_connection(&"m03b_flag_started", 0, &"m04_task_initial", 0)
	g.add_connection(&"m04_task_initial", 0, &"m05_parallel_clues", 0)

	# Parallel -> 3 petunjuk -> Flag -> Synchronize
	g.add_connection(&"m05_parallel_clues", 0, &"m06a_clue_klausul", 0)
	g.add_connection(&"m05_parallel_clues", 1, &"m06b_clue_jalur", 0)
	g.add_connection(&"m05_parallel_clues", 2, &"m06c_clue_manifes", 0)
	g.add_connection(&"m06a_clue_klausul", 0, &"m06a_flag_klausul", 0)
	g.add_connection(&"m06b_clue_jalur", 0, &"m06b_flag_jalur", 0)
	g.add_connection(&"m06c_clue_manifes", 0, &"m06c_flag_manifes", 0)
	g.add_connection(&"m06a_flag_klausul", 0, &"m07_sync_clues", 0)
	g.add_connection(&"m06b_flag_jalur", 0, &"m07_sync_clues", 1)
	g.add_connection(&"m06c_flag_manifes", 0, &"m07_sync_clues", 2)

	# 3 pola Synchronize (2 dari 3 petunjuk) -> verdict
	g.add_connection(&"m07_sync_clues", 0, &"m08_desc_verdict", 0)
	g.add_connection(&"m07_sync_clues", 1, &"m08_desc_verdict", 0)
	g.add_connection(&"m07_sync_clues", 2, &"m08_desc_verdict", 0)
	g.add_connection(&"m08_desc_verdict", 0, &"m09_flag_verdict", 0)
	g.add_connection(&"m09_flag_verdict", 0, &"m10_listen_choice", 0)
	g.add_connection(&"m10_listen_choice", 0, &"m11_switch_branch", 0)

	# Switch -> 3 cabang + Default fallback aman
	g.add_connection(&"m11_switch_branch", 0, &"m12a_scope_start", 0)
	g.add_connection(&"m11_switch_branch", 1, &"m12b_scope_start", 0)
	g.add_connection(&"m11_switch_branch", 2, &"m12c_scope_start", 0)
	g.add_connection(&"m11_switch_branch", 3, &"m02_end_blocked", 0)

	# Rantai Opsi A
	g.add_connection(&"m12a_scope_start", 0, &"m13a_task_kontrak", 0)
	g.add_connection(&"m13a_task_kontrak", 0, &"m14a_give_rewards", 0)
	g.add_connection(&"m14a_give_rewards", 0, &"m15a_var_outcome", 0)
	g.add_connection(&"m15a_var_outcome", 0, &"m15a_flag_kontrak", 0)
	g.add_connection(&"m15a_flag_kontrak", 0, &"m15a_flag_scav", 0)
	g.add_connection(&"m15a_flag_scav", 0, &"m15a_bond_galih", 0)
	g.add_connection(&"m15a_bond_galih", 0, &"m15a_bond_mahesa", 0)
	g.add_connection(&"m15a_bond_mahesa", 0, &"m16a_scope_end", 0)
	g.add_connection(&"m16a_scope_end", 0, &"m17_log_epilogue", 0)

	# Rantai Opsi B
	g.add_connection(&"m12b_scope_start", 0, &"m13b_task_sita", 0)
	g.add_connection(&"m13b_task_sita", 0, &"m14b_give_rewards", 0)
	g.add_connection(&"m14b_give_rewards", 0, &"m15b_var_outcome", 0)
	g.add_connection(&"m15b_var_outcome", 0, &"m15b_flag_segel", 0)
	g.add_connection(&"m15b_flag_segel", 0, &"m15b_flag_denda", 0)
	g.add_connection(&"m15b_flag_denda", 0, &"m15b_bond_bram", 0)
	g.add_connection(&"m15b_bond_bram", 0, &"m15b_bond_bratasena", 0)
	g.add_connection(&"m15b_bond_bratasena", 0, &"m16b_scope_end", 0)
	g.add_connection(&"m16b_scope_end", 0, &"m17_log_epilogue", 0)

	# Rantai Opsi C
	g.add_connection(&"m12c_scope_start", 0, &"m13c_task_jebak", 0)
	g.add_connection(&"m13c_task_jebak", 0, &"m14c_give_rewards", 0)
	g.add_connection(&"m14c_give_rewards", 0, &"m15c_var_outcome", 0)
	g.add_connection(&"m15c_var_outcome", 0, &"m15c_flag_lacak", 0)
	g.add_connection(&"m15c_flag_lacak", 0, &"m15c_flag_dananjaya", 0)
	g.add_connection(&"m15c_flag_dananjaya", 0, &"m15c_bond_kinanti", 0)
	g.add_connection(&"m15c_bond_kinanti", 0, &"m16c_scope_end", 0)
	g.add_connection(&"m16c_scope_end", 0, &"m17_log_epilogue", 0)

	# Penutup
	g.add_connection(&"m17_log_epilogue", 0, &"m17b_flag_done", 0)
	g.add_connection(&"m17b_flag_done", 0, &"m18_complete_quest", 0)
	g.add_connection(&"m18_complete_quest", 0, &"m19_end_complete", 0)

	return g


func _validate_graph(graph: QuestGraphResource) -> int:
	var errors: int = 0
	for nid: Variant in graph.nodes.keys():
		var node: GraphNodeResource = graph.nodes[nid] as GraphNodeResource
		if node == null:
			push_error("[build_quest_bm2] Node '%s' null." % str(nid))
			errors += 1
			continue
		var res_list: Array[ValidationResult] = node._validate({})
		for vr: ValidationResult in res_list:
			if vr.severity == ValidationResult.Severity.ERROR:
				push_error("[build_quest_bm2] Validation ERROR pada %s: %s" % [str(vr.node_id), vr.message])
				errors += 1

	for c: Dictionary in graph.connections:
		var fn: StringName = c.get("from_node", &"") as StringName
		var fp: int = int(c.get("from_port", -1))
		var tn: StringName = c.get("to_node", &"") as StringName
		var tp: int = int(c.get("to_port", -1))
		if not graph.nodes.has(fn) or not graph.nodes.has(tn):
			push_error("[build_quest_bm2] Koneksi menuju/dari node tidak ada: %s -> %s" % [str(fn), str(tn)])
			errors += 1
			continue
		var fnode: GraphNodeResource = graph.nodes[fn] as GraphNodeResource
		var tnode: GraphNodeResource = graph.nodes[tn] as GraphNodeResource
		if fp < 0 or fp >= fnode.output_ports.size():
			push_error("[build_quest_bm2] Port keluar invalid: %s[%d] (max %d)" % [str(fn), fp, fnode.output_ports.size()])
			errors += 1
		if tp < 0 or tp >= tnode.input_ports.size():
			push_error("[build_quest_bm2] Port masuk invalid: %s[%d] (max %d)" % [str(tn), tp, tnode.input_ports.size()])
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

extends SceneTree
## Generator headless untuk graf purwarupa Quest Weaver Benang Merah 3:
## "Akar yang Terlalu Cepat Dipetik" & "Lentera di Ujung Dermaga" (Rahasia Segel & Ekologi, 2 cabang).
##
## Jalankan:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/build_quest_akar_dan_dermaga.gd

const OUTPUT_DIR: String = "res://data/quests_weaver"
const OUTPUT_PATH: String = "res://data/quests_weaver/akar_dan_dermaga.quest"
const QUEST_ID: StringName = &"bm3_segel_ekologi"


func _initialize() -> void:
	var ok: bool = _build_and_verify()
	quit(0 if ok else 1)


func _build_and_verify() -> bool:
	var abs_dir: String = ProjectSettings.globalize_path(OUTPUT_DIR)
	var mk_err: Error = DirAccess.make_dir_recursive_absolute(abs_dir)
	if mk_err != OK and mk_err != ERR_ALREADY_EXISTS:
		push_error("[build_quest_bm3] Gagal membuat direktori %s (err=%d)" % [abs_dir, mk_err])
		return false

	var graph: QuestGraphResource = _build_graph()

	var saver: QWFormat.QuestGraphFormatSaver = QWFormat.QuestGraphFormatSaver.new()
	var save_err: Error = saver._save(graph, OUTPUT_PATH)
	if save_err != OK:
		push_error("[build_quest_bm3] Gagal menyimpan %s (err=%d)" % [OUTPUT_PATH, save_err])
		return false

	var f: FileAccess = FileAccess.open(OUTPUT_PATH, FileAccess.READ)
	if f == null:
		push_error("[build_quest_bm3] Gagal membaca balik %s" % OUTPUT_PATH)
		return false
	var raw_var: Variant = f.get_var(true)
	f.close()
	if not (raw_var is Dictionary):
		push_error("[build_quest_bm3] Isi file .quest bukan Dictionary valid.")
		return false

	var loaded: QuestGraphResource = QuestGraphResource.new()
	loaded.from_dictionary(raw_var as Dictionary)

	if loaded.nodes.size() != graph.nodes.size():
		push_error("[build_quest_bm3] Jumlah node round-trip tidak cocok (%d vs %d)." % [loaded.nodes.size(), graph.nodes.size()])
		return false
	if loaded.connections.size() != graph.connections.size():
		push_error("[build_quest_bm3] Jumlah koneksi round-trip tidak cocok (%d vs %d)." % [loaded.connections.size(), graph.connections.size()])
		return false

	var err_count: int = _validate_graph(loaded)
	if err_count > 0:
		push_error("[build_quest_bm3] Ditemukan %d error validasi pada graf %s." % [err_count, OUTPUT_PATH])
		return false

	print_rich("[color=green][build_quest_bm3] OK[/color] Tersimpan: %s | nodes=%d | connections=%d | validation_errors=0" % [
		OUTPUT_PATH,
		loaded.nodes.size(),
		loaded.connections.size(),
	])
	return true


func _build_graph() -> QuestGraphResource:
	var g: QuestGraphResource = QuestGraphResource.new()
	g.editor_scroll_offset = Vector2.ZERO
	g.editor_zoom = 0.85

	# --- E00: Start ---
	var e00: StartNodeResource = StartNodeResource.new()
	e00.id = &"e00_start"
	e00.graph_position = Vector2(0.0, 220.0)
	e00.graph_category = "Benang Merah 3: Rahasia Segel & Ekologi"
	g.add_node(e00)

	# --- E01: Quest Context ---
	var e01: QuestContextNodeResource = QuestContextNodeResource.new()
	e01.id = &"e01_context"
	e01.graph_position = Vector2(220.0, 180.0)
	e01.quest_type = QuestContextNodeResource.QuestType.MAIN
	e01.quest_id = QUEST_ID
	e01.quest_title = "Akar yang Terlalu Cepat Dipetik"
	e01.quest_description = "Lumut lumen di Desa Rempah meredup seiring munculnya sekoci malam tanpa bendera di dermaga selatan Desa Pesisir. Cocokkan data ilmiah Akademi Cahaya dengan kenyataan di teluk sebelum mengambil keputusan."
	e01.log_on_start = "Nimas melaporkan bunga lentera lereng utara layu akibat panen paksa, sementara Nahkoda Pandu melihat sekoci tanpa bendera menukar kayu perahu dengan peti kristal di Desa Pesisir."
	e01.rewards = [
		{"id": &"gold", "amount": 185, "linked_objective_id": &"", "description": "Upah penyelidikan ekologi lumut dan dermaga"},
		{"id": &"exp", "amount": 170, "linked_objective_id": &"", "description": "Pengalaman merangkai bukti segel lintas wilayah"},
	]
	g.add_node(e01)

	# --- E02: Branch prasyarat story_stage >= 15 (pasca Bab 2/4) ---
	var e02: BranchNodeResource = BranchNodeResource.new()
	e02.id = &"e02_gate_stage15"
	e02.graph_position = Vector2(540.0, 180.0)
	e02.operator = BranchNodeResource.LogicOperator.AND
	e02.conditions.clear()
	var cond_stage: ConditionResource = ConditionResource.new()
	cond_stage.type = ConditionResource.ConditionType.CHECK_VARIABLE
	cond_stage.variable_name = &"story_stage"
	cond_stage.operator = ConditionResource.Operator.GREATER_OR_EQUAL
	cond_stage.expected_value_string = "15"
	e02.conditions.append(cond_stage)
	g.add_node(e02)

	var e_end_early: EndNodeResource = EndNodeResource.new()
	e_end_early.id = &"e02_end_blocked"
	e_end_early.graph_position = Vector2(860.0, 400.0)
	g.add_node(e_end_early)

	# --- E03: Log awal + flag bm3_started ---
	var e03: TextNodeResource = TextNodeResource.new()
	e03.id = &"e03_log_intro"
	e03.graph_position = Vector2(860.0, 140.0)
	e03.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	e03.text_content = "Kematian lumut lumen di lereng rempah dan sekoci kristal di teluk selatan menunjuk pada krisis pendar yang sama."
	g.add_node(e03)

	var e03b: EventNodeResource = _make_flag_event(&"e03b_flag_started", Vector2(1140.0, 140.0), &"bm3_started", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(e03b)

	# --- E04: TaskNode Fase 1 Observasi Alam ---
	var e04: TaskNodeResource = TaskNodeResource.new()
	e04.id = &"e04_task_observe"
	e04.graph_position = Vector2(1400.0, 120.0)
	e04.objectives.clear()
	e04.objectives.append(_make_location_obj(
		&"obj_visit_rempah",
		"Datangi Desa Rempah di lereng kebun herba.",
		"desa_rempah",
		false
	))
	e04.objectives.append(_make_manual_obj(
		&"obj_inspect_lumut",
		"Periksa lereng lumut lumen yang layu bersama Nimas.",
		false
	))
	e04.objectives.append(_make_location_obj(
		&"obj_watch_pier",
		"Amati tambatan dermaga selatan di Desa Pesisir.",
		"desa_pesisir",
		false
	))
	g.add_node(e04)

	# --- E05: ParallelNode (2 Jalur Bukti Ekologi) ---
	var e05: ParallelNodeResource = ParallelNodeResource.new()
	e05.id = &"e05_parallel_clues"
	e05.graph_position = Vector2(1740.0, 120.0)
	e05.keep_listening = false
	e05.outputs.clear()
	e05.outputs.append(_make_parallel_port(&"Uji Sampel Akademi"))
	e05.outputs.append(_make_parallel_port(&"Sidak Dermaga Timur"))
	e05._update_ports_from_data()
	g.add_node(e05)

	# --- E06A / E06B: 2 TaskNode + Flag Petunjuk ---
	var e06a: TaskNodeResource = TaskNodeResource.new()
	e06a.id = &"e06a_clue_akademi"
	e06a.graph_position = Vector2(2080.0, 0.0)
	e06a.objectives.clear()
	e06a.objectives.append(_make_location_obj(
		&"obj_enter_kakademi_bm3",
		"Bawa sampel lumut ke Distrik Akademi Cahaya.",
		"kakademi",
		false
	))
	e06a.objectives.append(_make_manual_obj(
		&"obj_uji_lumut",
		"Cocokkan kurva matinya lumut lumen dengan tabel lentera milik Kinanti.",
		false
	))
	g.add_node(e06a)

	var e06a_flag: EventNodeResource = _make_flag_event(&"e06a_flag_akademi", Vector2(2400.0, 0.0), &"bm3_clue_akademi", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(e06a_flag)

	var e06b: TaskNodeResource = TaskNodeResource.new()
	e06b.id = &"e06b_clue_timur"
	e06b.graph_position = Vector2(2080.0, 260.0)
	e06b.objectives.clear()
	e06b.objectives.append(_make_manual_obj(
		&"obj_dermaga_malam",
		"Interogasi pertemuan malam Nahkoda Pandu dengan utusan Duta Soraya di Desa Pesisir.",
		false
	))
	g.add_node(e06b)

	var e06b_flag: EventNodeResource = _make_flag_event(&"e06b_flag_timur", Vector2(2400.0, 260.0), &"bm3_clue_timur", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(e06b_flag)

	# --- E07: SynchronizeNode (ALL_INPUTS 2/2) ---
	var e07: SynchronizeNodeResource = SynchronizeNodeResource.new()
	e07.id = &"e07_sync_clues"
	e07.graph_position = Vector2(2700.0, 120.0)
	e07.keep_listening = false
	e07.logic_mode = SynchronizeNodeResource.LogicMode.EXCLUSIVE
	e07.inputs.clear()
	e07.inputs.append(_make_sync_input(&"Akademi"))
	e07.inputs.append(_make_sync_input(&"Dermaga"))
	e07.outputs.clear()
	e07.outputs.append(_make_sync_output(&"Semua Bukti Lengkap", [
		SynchronizeNodeResource.InputState.REQUIRED,
		SynchronizeNodeResource.InputState.REQUIRED,
	]))
	e07._update_ports_from_data()
	g.add_node(e07)

	# --- E08: TextNode (Deskripsi keputusan) ---
	var e08: TextNodeResource = TextNodeResource.new()
	e08.id = &"e08_desc_verdict"
	e08.graph_position = Vector2(3040.0, 120.0)
	e08.target_property = TextNodeResource.TextTarget.SET_QUEST_DESCRIPTION
	e08.text_content = "Kedua bukti terhubung: nasib lumut lumen lokal dan mercusuar Benua Timur saling bertabrakan. Pilih antara menyita keras panen liar dan peti dermaga, atau mengatur jatah bergilir, mengobati ibu buruh, serta menyalin buku manifes timur."
	g.add_node(e08)

	# --- E09: EventNode (bm3_ready_for_verdict = true) ---
	var e09: EventNodeResource = _make_flag_event(&"e09_flag_verdict", Vector2(3340.0, 120.0), &"bm3_ready_for_verdict", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(e09)

	# --- E10: EventListenerNode (menunggu pilihan .dialogue) ---
	var e10: EventListenerNodeResource = EventListenerNodeResource.new()
	e10.id = &"e10_listen_choice"
	e10.graph_position = Vector2(3600.0, 120.0)
	e10.event_name = &"bm3_verdict_selected"
	e10.use_simple_conditions = true
	e10.keep_listening = false
	e10.simple_conditions = [
		{"key": "choice", "op": EventListenerNodeResource.SimpleOperator.HAS, "value": ""},
	]
	g.add_node(e10)

	# --- E11: SwitchNode (bm3_branch_choice -> opsi_a / opsi_b) ---
	var e11: SwitchNodeResource = SwitchNodeResource.new()
	e11.id = &"e11_switch_branch"
	e11.graph_position = Vector2(3940.0, 120.0)
	e11.variable_name = &"bm3_branch_choice"
	e11.cases.clear()
	e11.cases.append(_make_switch_case("opsi_a", &"Opsi A: Sita Keras"))
	e11.cases.append(_make_switch_case("opsi_b", &"Opsi B: Bergilir & Manifes"))
	e11._update_ports_from_data()
	g.add_node(e11)

	# =========================================================================
	# CABANG OPSI A: Sita Keras & Lindungi Segel Lokal
	# =========================================================================
	var e12a: StartScopeNodeResource = StartScopeNodeResource.new()
	e12a.id = &"e12a_scope_start"
	e12a.graph_position = Vector2(4300.0, -80.0)
	e12a.scope_id = &"bm3_scope_opsi_a"
	e12a.max_executions = 1
	g.add_node(e12a)

	var e13a: TaskNodeResource = TaskNodeResource.new()
	e13a.id = &"e13a_task_sita"
	e13a.graph_position = Vector2(4580.0, -100.0)
	e13a.objectives.clear()
	e13a.objectives.append(_make_manual_obj(
		&"obj_seize_moss",
		"Hentikan panen liar lumut lumen di lereng utara bersama Nimas.",
		false
	))
	e13a.objectives.append(_make_manual_obj(
		&"obj_stop_boat",
		"Gagalkan pemindahan dua peti kristal ke sekoci malam di dermaga selatan.",
		false
	))
	g.add_node(e13a)

	var e14a_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	e14a_give.id = &"e14a_give_rewards"
	e14a_give.graph_position = Vector2(4960.0, -100.0)
	e14a_give.action = GiveTakeItemNodeResource.Action.GIVE
	e14a_give.items = {&"gold": 175, &"exp": 165, &"ether": 2, &"dew_moss_tonic": 1}
	e14a_give._update_ports_from_data()
	g.add_node(e14a_give)

	var e15a_var: SetVariableNodeResource = _make_set_var(&"e15a_var_outcome", Vector2(5240.0, -100.0), &"bm3_outcome", "ekologi_pulih_keras")
	g.add_node(e15a_var)

	var e15a_f1: EventNodeResource = _make_flag_event(&"e15a_flag_ekologi", Vector2(5500.0, -100.0), &"bm3_ekologi_pulih_keras", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(e15a_f1)

	var e15a_f2: EventNodeResource = _make_flag_event(&"e15a_flag_glass", Vector2(5760.0, -100.0), &"bm3_glass_supply_cut", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(e15a_f2)

	var e15a_b1: EventNodeResource = _make_bond_event(&"e15a_bond_nimas", Vector2(6020.0, -100.0), &"npc_nimas", 15)
	g.add_node(e15a_b1)

	var e15a_b2: EventNodeResource = _make_bond_event(&"e15a_bond_seno", Vector2(6280.0, -100.0), &"npc_seno", 10)
	g.add_node(e15a_b2)

	var e16a: EndScopeNodeResource = EndScopeNodeResource.new()
	e16a.id = &"e16a_scope_end"
	e16a.graph_position = Vector2(6560.0, -100.0)
	e16a.scope_id = &"bm3_scope_opsi_a"
	g.add_node(e16a)

	# =========================================================================
	# CABANG OPSI B: Jatah Bergilir, Obati Ibu Buruh & Salin Manifes Timur
	# =========================================================================
	var e12b: StartScopeNodeResource = StartScopeNodeResource.new()
	e12b.id = &"e12b_scope_start"
	e12b.graph_position = Vector2(4300.0, 320.0)
	e12b.scope_id = &"bm3_scope_opsi_b"
	e12b.max_executions = 1
	g.add_node(e12b)

	var e13b: TaskNodeResource = TaskNodeResource.new()
	e13b.id = &"e13b_task_manifes"
	e13b.graph_position = Vector2(4580.0, 300.0)
	e13b.objectives.clear()
	e13b.objectives.append(_make_item_obj(
		&"obj_collect_herb_obat",
		"Siapkan 2 herba segar untuk meramu obat ibu buruh bersama Nimas.",
		{&"herb": 2},
		true
	))
	e13b.objectives.append(_make_manual_obj(
		&"obj_heal_mother",
		"Atur jatah petik bergilir dan serahkan ramuan untuk ibu buruh Desa Rempah.",
		false
	))
	e13b.objectives.append(_make_manual_obj(
		&"obj_copy_manifest",
		"Salin buku manifes pelayaran Benua Timur dari utusan Duta Soraya di dermaga selatan.",
		false
	))
	g.add_node(e13b)

	var e14b_take: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	e14b_take.id = &"e14b_take_herb"
	e14b_take.graph_position = Vector2(4920.0, 300.0)
	e14b_take.action = GiveTakeItemNodeResource.Action.TAKE
	e14b_take.items = {&"herb": 2}
	e14b_take.allow_partial_deposit = false
	e14b_take._update_ports_from_data()
	g.add_node(e14b_take)

	var e14b_give: GiveTakeItemNodeResource = GiveTakeItemNodeResource.new()
	e14b_give.id = &"e14b_give_rewards"
	e14b_give.graph_position = Vector2(5180.0, 300.0)
	e14b_give.action = GiveTakeItemNodeResource.Action.GIVE
	e14b_give.items = {&"gold": 195, &"exp": 180, &"hi_potion": 2}
	e14b_give._update_ports_from_data()
	g.add_node(e14b_give)

	var e15b_var: SetVariableNodeResource = _make_set_var(&"e15b_var_outcome", Vector2(5440.0, 300.0), &"bm3_outcome", "manifes_timur_terbuka")
	g.add_node(e15b_var)

	var e15b_f1: EventNodeResource = _make_flag_event(&"e15b_flag_manifes", Vector2(5700.0, 300.0), &"bm3_manifes_timur_terbuka", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(e15b_f1)

	var e15b_f2: EventNodeResource = _make_flag_event(&"e15b_flag_leak", Vector2(5960.0, 300.0), &"bm3_serikat_warehouse_leaked", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(e15b_f2)

	var e15b_b1: EventNodeResource = _make_bond_event(&"e15b_bond_kinanti", Vector2(6220.0, 300.0), &"npc_kinanti", 20)
	g.add_node(e15b_b1)

	var e15b_b2: EventNodeResource = _make_bond_event(&"e15b_bond_pandu", Vector2(6480.0, 300.0), &"npc_pandu", 15)
	g.add_node(e15b_b2)

	var e15b_b3: EventNodeResource = _make_bond_event(&"e15b_bond_soraya", Vector2(6740.0, 300.0), &"npc_duta_soraya", 15)
	g.add_node(e15b_b3)

	var e16b: EndScopeNodeResource = EndScopeNodeResource.new()
	e16b.id = &"e16b_scope_end"
	e16b.graph_position = Vector2(7000.0, 300.0)
	e16b.scope_id = &"bm3_scope_opsi_b"
	g.add_node(e16b)

	# =========================================================================
	# KONVERGENSI & PENUTUP MISI
	# =========================================================================
	var e17: TextNodeResource = TextNodeResource.new()
	e17.id = &"e17_log_epilogue"
	e17.graph_position = Vector2(7340.0, 120.0)
	e17.target_property = TextNodeResource.TextTarget.ADD_TO_QUEST_LOG
	e17.text_content = "Sengketa lereng lumut lumen dan dermaga selatan telah diputuskan. Bukti yang terkumpul menautkan kondisi alam Benua Lumina dengan krisis redupnya kristal di Benua Timur."
	g.add_node(e17)

	var e17b: EventNodeResource = _make_flag_event(&"e17b_flag_done", Vector2(7640.0, 120.0), &"bm3_done", "true", EventNodeResource.PayloadEntry.Type.BOOL)
	g.add_node(e17b)

	var e18: QuestNodeResource = QuestNodeResource.new()
	e18.id = &"e18_complete_quest"
	e18.graph_position = Vector2(7920.0, 120.0)
	e18.target_quest_id = QUEST_ID
	e18.action = QuestNodeResource.QuestAction.COMPLETE
	g.add_node(e18)

	var e19: EndNodeResource = EndNodeResource.new()
	e19.id = &"e19_end_complete"
	e19.graph_position = Vector2(8200.0, 120.0)
	g.add_node(e19)

	# =========================================================================
	# KONEKSI ANTAR NODE
	# =========================================================================
	g.add_connection(&"e00_start", 0, &"e01_context", 0)
	g.add_connection(&"e01_context", 0, &"e02_gate_stage15", 0)
	g.add_connection(&"e02_gate_stage15", 0, &"e03_log_intro", 0)
	g.add_connection(&"e02_gate_stage15", 1, &"e02_end_blocked", 0)
	g.add_connection(&"e03_log_intro", 0, &"e03b_flag_started", 0)
	g.add_connection(&"e03b_flag_started", 0, &"e04_task_observe", 0)
	g.add_connection(&"e04_task_observe", 0, &"e05_parallel_clues", 0)

	# Parallel -> 2 bukti -> Flag -> Synchronize (2/2)
	g.add_connection(&"e05_parallel_clues", 0, &"e06a_clue_akademi", 0)
	g.add_connection(&"e05_parallel_clues", 1, &"e06b_clue_timur", 0)
	g.add_connection(&"e06a_clue_akademi", 0, &"e06a_flag_akademi", 0)
	g.add_connection(&"e06b_clue_timur", 0, &"e06b_flag_timur", 0)
	g.add_connection(&"e06a_flag_akademi", 0, &"e07_sync_clues", 0)
	g.add_connection(&"e06b_flag_timur", 0, &"e07_sync_clues", 1)

	g.add_connection(&"e07_sync_clues", 0, &"e08_desc_verdict", 0)
	g.add_connection(&"e08_desc_verdict", 0, &"e09_flag_verdict", 0)
	g.add_connection(&"e09_flag_verdict", 0, &"e10_listen_choice", 0)
	g.add_connection(&"e10_listen_choice", 0, &"e11_switch_branch", 0)

	# Switch -> 2 cabang + Default fallback aman
	g.add_connection(&"e11_switch_branch", 0, &"e12a_scope_start", 0)
	g.add_connection(&"e11_switch_branch", 1, &"e12b_scope_start", 0)
	g.add_connection(&"e11_switch_branch", 2, &"e02_end_blocked", 0)

	# Rantai Opsi A
	g.add_connection(&"e12a_scope_start", 0, &"e13a_task_sita", 0)
	g.add_connection(&"e13a_task_sita", 0, &"e14a_give_rewards", 0)
	g.add_connection(&"e14a_give_rewards", 0, &"e15a_var_outcome", 0)
	g.add_connection(&"e15a_var_outcome", 0, &"e15a_flag_ekologi", 0)
	g.add_connection(&"e15a_flag_ekologi", 0, &"e15a_flag_glass", 0)
	g.add_connection(&"e15a_flag_glass", 0, &"e15a_bond_nimas", 0)
	g.add_connection(&"e15a_bond_nimas", 0, &"e15a_bond_seno", 0)
	g.add_connection(&"e15a_bond_seno", 0, &"e16a_scope_end", 0)
	g.add_connection(&"e16a_scope_end", 0, &"e17_log_epilogue", 0)

	# Rantai Opsi B
	g.add_connection(&"e12b_scope_start", 0, &"e13b_task_manifes", 0)
	g.add_connection(&"e13b_task_manifes", 0, &"e14b_take_herb", 0)
	g.add_connection(&"e14b_take_herb", 0, &"e14b_give_rewards", 0)
	g.add_connection(&"e14b_take_herb", 1, &"e13b_task_manifes", 0)
	g.add_connection(&"e14b_give_rewards", 0, &"e15b_var_outcome", 0)
	g.add_connection(&"e15b_var_outcome", 0, &"e15b_flag_manifes", 0)
	g.add_connection(&"e15b_flag_manifes", 0, &"e15b_flag_leak", 0)
	g.add_connection(&"e15b_flag_leak", 0, &"e15b_bond_kinanti", 0)
	g.add_connection(&"e15b_bond_kinanti", 0, &"e15b_bond_pandu", 0)
	g.add_connection(&"e15b_bond_pandu", 0, &"e15b_bond_soraya", 0)
	g.add_connection(&"e15b_bond_soraya", 0, &"e16b_scope_end", 0)
	g.add_connection(&"e16b_scope_end", 0, &"e17_log_epilogue", 0)

	# Penutup
	g.add_connection(&"e17_log_epilogue", 0, &"e17b_flag_done", 0)
	g.add_connection(&"e17b_flag_done", 0, &"e18_complete_quest", 0)
	g.add_connection(&"e18_complete_quest", 0, &"e19_end_complete", 0)

	return g


func _validate_graph(graph: QuestGraphResource) -> int:
	var errors: int = 0
	for nid: Variant in graph.nodes.keys():
		var node: GraphNodeResource = graph.nodes[nid] as GraphNodeResource
		if node == null:
			push_error("[build_quest_bm3] Node '%s' null." % str(nid))
			errors += 1
			continue
		var res_list: Array[ValidationResult] = node._validate({})
		for vr: ValidationResult in res_list:
			if vr.severity == ValidationResult.Severity.ERROR:
				push_error("[build_quest_bm3] Validation ERROR pada %s: %s" % [str(vr.node_id), vr.message])
				errors += 1

	for c: Dictionary in graph.connections:
		var fn: StringName = c.get("from_node", &"") as StringName
		var fp: int = int(c.get("from_port", -1))
		var tn: StringName = c.get("to_node", &"") as StringName
		var tp: int = int(c.get("to_port", -1))
		if not graph.nodes.has(fn) or not graph.nodes.has(tn):
			push_error("[build_quest_bm3] Koneksi menuju/dari node tidak ada: %s -> %s" % [str(fn), str(tn)])
			errors += 1
			continue
		var fnode: GraphNodeResource = graph.nodes[fn] as GraphNodeResource
		var tnode: GraphNodeResource = graph.nodes[tn] as GraphNodeResource
		if fp < 0 or fp >= fnode.output_ports.size():
			push_error("[build_quest_bm3] Port keluar invalid: %s[%d] (max %d)" % [str(fn), fp, fnode.output_ports.size()])
			errors += 1
		if tp < 0 or tp >= tnode.input_ports.size():
			push_error("[build_quest_bm3] Port masuk invalid: %s[%d] (max %d)" % [str(tn), tp, tnode.input_ports.size()])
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

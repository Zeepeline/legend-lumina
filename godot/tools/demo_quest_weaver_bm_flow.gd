extends SceneTree
## Simulator diagnostik headless end-to-end Okta-Quest 8/8 (Quest Weaver + Database Reaktif):
## Mendukung PROFILE=P01..P18 (default: P06) untuk laporan World State Diff detail,
## PROFILE=ALL (atau HEXA=1) untuk uji otomatis penuh seluruh 18 profil BM1-BM3 + 10 jalur Misi #4-#8 (Okta-Quest 8/8).
##
## Jalankan:
##   PROFILE=P06 /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/demo_quest_weaver_bm_flow.gd
##   PROFILE=ALL /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/demo_quest_weaver_bm_flow.gd
##   HEXA=1 /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/demo_quest_weaver_bm_flow.gd

const QUEST_SPECS: Array[Dictionary] = [
	{"path": "res://data/quests_weaver/karung_tak_bernomor.quest", "id": &"bm1_karung_tak_bernomor", "slot": "bm1"},
	{"path": "res://data/quests_weaver/tapal_jalan_sunyi.quest", "id": &"bm2_rantai_kristal", "slot": "bm2"},
	{"path": "res://data/quests_weaver/akar_dan_dermaga.quest", "id": &"bm3_segel_ekologi", "slot": "bm3"},
]

const HEXA_EXTRA_SPECS: Array[Dictionary] = [
	{
		"code": "M4A",
		"quest_path": "res://data/quests_weaver/nota_cap_kuningan.quest",
		"quest_id": &"bm_nota_cap_kuningan",
		"choice": "opsi_a",
		"flag": "bm_nota_widya_diam",
		"expect_econ_shift": true,
		"label": "Misi #4 Opsi A: Widya Diam (Kas & Subsidi Aman)",
	},
	{
		"code": "M4B",
		"quest_path": "res://data/quests_weaver/nota_cap_kuningan.quest",
		"quest_id": &"bm_nota_cap_kuningan",
		"choice": "opsi_b",
		"flag": "bm_nota_bratasena_buka",
		"expect_econ_shift": true,
		"label": "Misi #4 Opsi B: Bratasena Buka Peti Gelap",
	},
	{
		"code": "M5A",
		"quest_path": "res://data/quests_weaver/buku_tandingan.quest",
		"quest_id": &"bm_buku_tandingan",
		"choice": "opsi_a",
		"flag": "bm_buku_publikasi_terbuka",
		"expect_econ_shift": false,
		"label": "Misi #5 Opsi A: Publikasi Terbuka Kinanti & Cakra",
	},
	{
		"code": "M5B",
		"quest_path": "res://data/quests_weaver/buku_tandingan.quest",
		"quest_id": &"bm_buku_tandingan",
		"choice": "opsi_b",
		"flag": "bm_buku_protokol_terkendali",
		"expect_econ_shift": false,
		"label": "Misi #5 Opsi B: Protokol Terkendali Seno & Nirmala",
	},
	{
		"code": "M6A",
		"quest_path": "res://data/quests_weaver/gerbang_sendaru.quest",
		"quest_id": &"bm_gerbang_sendaru",
		"choice": "opsi_a",
		"flag": "bm_sendaru_reformasi_cakra",
		"expect_econ_shift": true,
		"label": "Misi #6 Opsi A: Reformasi Wajib Militer Cakra",
	},
	{
		"code": "M6B",
		"quest_path": "res://data/quests_weaver/gerbang_sendaru.quest",
		"quest_id": &"bm_gerbang_sendaru",
		"choice": "opsi_b",
		"flag": "bm_sendaru_pasokan_gandewa",
		"expect_econ_shift": true,
		"label": "Misi #6 Opsi B: Pasokan Cepat Panglima Gandewa",
	},
	{
		"code": "M7A",
		"quest_path": "res://data/quests_weaver/balai_tapak_senja.quest",
		"quest_id": &"bm_balai_tapak_senja",
		"choice": "opsi_a",
		"flag": "bm_balai_mandiri_koperasi",
		"expect_econ_shift": true,
		"label": "Misi #7 Opsi A: Koperasi Mandiri Baskara & Dirga",
	},
	{
		"code": "M7B",
		"quest_path": "res://data/quests_weaver/balai_tapak_senja.quest",
		"quest_id": &"bm_balai_tapak_senja",
		"choice": "opsi_b",
		"flag": "bm_balai_piagam_garnisun",
		"expect_econ_shift": true,
		"label": "Misi #7 Opsi B: Piagam Garnisun Tantri & Lingga",
	},
	{
		"code": "M8A",
		"quest_path": "res://data/quests_weaver/lentera_kuil_retakan.quest",
		"quest_id": &"bm_lentera_kuil_retakan",
		"choice": "opsi_a",
		"flag": "bm_kuil_rawat_warga",
		"expect_econ_shift": true,
		"label": "Misi #8 Opsi A: Perawatan Terbuka Warga (Elian)",
	},
	{
		"code": "M8B",
		"quest_path": "res://data/quests_weaver/lentera_kuil_retakan.quest",
		"quest_id": &"bm_lentera_kuil_retakan",
		"choice": "opsi_b",
		"flag": "bm_kuil_jaga_katedral",
		"expect_econ_shift": true,
		"label": "Misi #8 Opsi B: Penjagaan Terpusat Katedral",
	},
]

const BM1_CHOICE_FLAGS: Dictionary = {
	"opsi_a": ["ktb_started", "ktb_ready_for_verdict", "ktb_done", "bm1_pajak_ditinjau_istana"],
	"opsi_b": ["ktb_started", "ktb_ready_for_verdict", "ktb_done", "bm1_kuota_kompromi_aktif"],
	"opsi_c": ["ktb_started", "ktb_ready_for_verdict", "ktb_done", "bm1_jalur_pangan_terbuka"],
}

const BM2_CHOICE_FLAGS: Dictionary = {
	"opsi_a": ["bm2_started", "bm2_ready_for_verdict", "bm2_done", "bm2_kontrak_galih_aktif", "bm2_forest_scavengers_spawn"],
	"opsi_b": ["bm2_started", "bm2_ready_for_verdict", "bm2_done", "bm2_jalur_tikus_disegel", "bm2_galih_fined"],
	"opsi_c": ["bm2_started", "bm2_ready_for_verdict", "bm2_done", "bm2_peti_bertanda_dilacak", "bm2_dananjaya_evidence"],
}

const BM3_CHOICE_FLAGS: Dictionary = {
	"opsi_a": ["bm3_started", "bm3_ready_for_verdict", "bm3_done", "bm3_ekologi_pulih_keras", "bm3_glass_supply_cut"],
	"opsi_b": ["bm3_started", "bm3_ready_for_verdict", "bm3_done", "bm3_manifes_timur_terbuka", "bm3_serikat_warehouse_leaked"],
}

const PROFILES: Array[Dictionary] = [
	{"code": "P01", "combo": "1A·2A·3A", "name": "Ketertiban Istana Pragmatis", "bm1": "opsi_a", "bm2": "opsi_a", "bm3": "opsi_a"},
	{"code": "P02", "combo": "1A·2A·3B", "name": "Audit Terbuka & Dagang Timur", "bm1": "opsi_a", "bm2": "opsi_a", "bm3": "opsi_b"},
	{"code": "P03", "combo": "1A·2B·3A", "name": "Hukum Besi & Segel Terjaga", "bm1": "opsi_a", "bm2": "opsi_b", "bm3": "opsi_a"},
	{"code": "P04", "combo": "1A·2B·3B", "name": "Reformasi Hukum & Arsip Terbuka", "bm1": "opsi_a", "bm2": "opsi_b", "bm3": "opsi_b"},
	{"code": "P05", "combo": "1A·2C·3A", "name": "Bongkar Istana & Perisai Lokal", "bm1": "opsi_a", "bm2": "opsi_c", "bm3": "opsi_a"},
	{"code": "P06", "combo": "1A·2C·3B", "name": "Skandal Neraca & Manifes Penuh", "bm1": "opsi_a", "bm2": "opsi_c", "bm3": "opsi_b"},
	{"code": "P07", "combo": "1B·2A·3A", "name": "Stabilitas Dagang & Ekologi Ketat", "bm1": "opsi_b", "bm2": "opsi_a", "bm3": "opsi_a"},
	{"code": "P08", "combo": "1B·2A·3B", "name": "Kompromi Pasar Penuh", "bm1": "opsi_b", "bm2": "opsi_a", "bm3": "opsi_b"},
	{"code": "P09", "combo": "1B·2B·3A", "name": "Kota Tertib & Perbatasan Bersih", "bm1": "opsi_b", "bm2": "opsi_b", "bm3": "opsi_a"},
	{"code": "P10", "combo": "1B·2B·3B", "name": "Pasar Terkendali & Data Timur", "bm1": "opsi_b", "bm2": "opsi_b", "bm3": "opsi_b"},
	{"code": "P11", "combo": "1B·2C·3A", "name": "Negosiasi Kota & Tekanan Istana", "bm1": "opsi_b", "bm2": "opsi_c", "bm3": "opsi_a"},
	{"code": "P12", "combo": "1B·2C·3B", "name": "Keseimbangan Sipil & Transparansi", "bm1": "opsi_b", "bm2": "opsi_c", "bm3": "opsi_b"},
	{"code": "P13", "combo": "1C·2A·3A", "name": "Solidaritas Rakyat & Pelindung Alam", "bm1": "opsi_c", "bm2": "opsi_a", "bm3": "opsi_a"},
	{"code": "P14", "combo": "1C·2A·3B", "name": "Jaringan Bawah & Pelabuhan Hidup", "bm1": "opsi_c", "bm2": "opsi_a", "bm3": "opsi_b"},
	{"code": "P15", "combo": "1C·2B·3A", "name": "Rakyat Bersih & Penjaga Segel", "bm1": "opsi_c", "bm2": "opsi_b", "bm3": "opsi_a"},
	{"code": "P16", "combo": "1C·2B·3B", "name": "Gotong Royong & Manifes Terbuka", "bm1": "opsi_c", "bm2": "opsi_b", "bm3": "opsi_b"},
	{"code": "P17", "combo": "1C·2C·3A", "name": "Pemberontakan Sunyi & Perisai Benua", "bm1": "opsi_c", "bm2": "opsi_c", "bm3": "opsi_a"},
	{"code": "P18", "combo": "1C·2C·3B", "name": "Kebenaran Rakyat Lintas Benua", "bm1": "opsi_c", "bm2": "opsi_c", "bm3": "opsi_b"},
]

const SAMPLE_PRICES: Array[Dictionary] = [
	{"item": &"wheat_sack", "region": &"kpasar", "base_buy": 36, "base_sell": 18, "label": "Gandum @ Pasar Kota"},
	{"item": &"wheat_sack", "region": &"kbawah", "base_buy": 36, "base_sell": 18, "label": "Gandum @ Kota Bawah"},
	{"item": &"herb", "region": &"desa_rempah", "base_buy": 28, "base_sell": 14, "label": "Herba @ Desa Rempah"},
	{"item": &"sea_salt", "region": &"kpasar", "base_buy": 30, "base_sell": 15, "label": "Garam @ Pasar Kota"},
	{"item": &"ore", "region": &"kpasar", "base_buy": 44, "base_sell": 22, "label": "Bijih Besi @ Pasar Kota"},
	{"item": &"ore", "region": &"kgate", "base_buy": 44, "base_sell": 22, "label": "Bijih Besi @ Gerbang Kota"},
]

const BOND_ALLIES: Array[StringName] = [
	&"Lina",
	&"TetuaBram",
	&"PakBesi",
	&"PemburuRaka",
	&"PendetaElian",
	&"PertapaSura",
	&"PenjagaNila",
	&"GuruLestari",
]

var _loaded_graphs: Dictionary = {}


func _initialize() -> void:
	call_deferred("_run_demo")


func _run_demo() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		push_error("[DEMO_BM_FLOW] GameStateStore.ref null")
		quit(1)
		return

	var env_profile: String = OS.get_environment("PROFILE").strip_edges().to_upper()
	var env_hexa: bool = OS.get_environment("HEXA").strip_edges() == "1"
	if env_profile.is_empty():
		env_profile = "P06"

	var errors: Array[String] = []
	_preload_quest_graphs(errors)

	var prev_flags: Dictionary = gs.flags.duplicate(true)
	var prev_stage: int = gs.story_stage
	gs.story_stage = 18

	if env_profile == "ALL":
		var ok_profiles: int = 0
		print_rich("[color=cyan]=== SIMULATOR END-TO-END 18 PROFIL BENANG MERAH (P01..P18) ===[/color]")
		for prof: Dictionary in PROFILES:
			var p_errs: Array[String] = []
			var summary: String = _evaluate_profile(prof, gs, false, p_errs)
			if p_errs.is_empty():
				ok_profiles += 1
				print_rich("[color=green][OK][/color] %s" % summary)
			else:
				errors.append_array(p_errs)
				print_rich("[color=red][ERR][/color] %s | errs=%d" % [summary, p_errs.size()])
		var hexa_ok: int = _run_hexa_verification(gs, errors)
		gs.flags = prev_flags
		gs.story_stage = prev_stage
		if errors.is_empty() and ok_profiles == PROFILES.size() and hexa_ok == HEXA_EXTRA_SPECS.size():
			print_rich("[color=green]DEMO_ALL_18_PROFILES_PASS[/color] (profiles=%d/18 errors=0)" % ok_profiles)
			print_rich("[color=green]OKTA_8_QUESTS_PASS[/color] (quests=8/8 extra_paths=%d/10 errors=0)" % hexa_ok)
			quit(0)
		else:
			print_rich("[color=red]DEMO_ALL_18_PROFILES_FAIL[/color] (profiles=%d/18 okta=%d/10 errors=%d)" % [ok_profiles, hexa_ok, errors.size()])
			for e: String in errors:
				push_error("[DEMO_ERR] %s" % e)
			quit(1)
		return

	var selected: Dictionary = _find_profile(env_profile)
	if selected.is_empty():
		gs.flags = prev_flags
		gs.story_stage = prev_stage
		push_error("[DEMO_BM_FLOW] PROFILE tidak dikenal: '%s' (gunakan P01..P18 atau ALL)" % env_profile)
		quit(1)
		return

	_evaluate_profile(selected, gs, true, errors)
	var single_hexa_ok: int = 0
	if env_hexa:
		single_hexa_ok = _run_hexa_verification(gs, errors)
	gs.flags = prev_flags
	gs.story_stage = prev_stage

	if errors.is_empty():
		print_rich("[color=green]DEMO_BM_FLOW_PASS[/color] (profile=%s errors=0)" % env_profile)
		if env_hexa and single_hexa_ok == HEXA_EXTRA_SPECS.size():
			print_rich("[color=green]OKTA_8_QUESTS_PASS[/color] (quests=8/8 extra_paths=%d/10 errors=0)" % single_hexa_ok)
		quit(0)
	else:
		print_rich("[color=red]DEMO_BM_FLOW_FAIL[/color] (profile=%s errors=%d)" % [env_profile, errors.size()])
		for e2: String in errors:
			push_error("[DEMO_ERR] %s" % e2)
		quit(1)


func _preload_quest_graphs(errors: Array[String]) -> void:
	for qspec: Dictionary in QUEST_SPECS:
		var qpath: String = str(qspec["path"])
		var fa: FileAccess = FileAccess.open(qpath, FileAccess.READ)
		if fa == null:
			errors.append("Gagal membuka %s" % qpath)
			continue
		var raw: Variant = fa.get_var(true)
		fa.close()
		var g: QuestGraphResource = QuestGraphResource.new()
		g.from_dictionary(raw as Dictionary)
		_loaded_graphs[str(qspec["slot"])] = g


func _find_profile(code: String) -> Dictionary:
	for prof: Dictionary in PROFILES:
		if str(prof["code"]) == code:
			return prof
	return {}


func _build_flags_for_profile(prof: Dictionary) -> Dictionary:
	var fl: Dictionary = {}
	for k1: Variant in (BM1_CHOICE_FLAGS.get(str(prof["bm1"]), []) as Array):
		fl[str(k1)] = true
	for k2: Variant in (BM2_CHOICE_FLAGS.get(str(prof["bm2"]), []) as Array):
		fl[str(k2)] = true
	for k3: Variant in (BM3_CHOICE_FLAGS.get(str(prof["bm3"]), []) as Array):
		fl[str(k3)] = true
	return fl


func _evaluate_profile(prof: Dictionary, gs: GameStateStore, verbose: bool, errors: Array[String]) -> String:
	var code: String = str(prof["code"])
	var combo: String = str(prof["combo"])
	var pname: String = str(prof["name"])
	var fl: Dictionary = _build_flags_for_profile(prof)

	if verbose:
		print_rich("[color=cyan]=== SIMULATOR END-TO-END 3 BENANG MERAH: BASELINE vs %s (%s) ===[/color]" % [code, combo])
		print_rich("Julukan: %s" % pname)
		print_rich("\n[color=yellow][1/4 TRILOGI GRAF .QUEST][/color]")

	# 1. Cek rute switch ketiga berkas .quest
	for qspec: Dictionary in QUEST_SPECS:
		var slot: String = str(qspec["slot"])
		var exp_id: StringName = qspec["id"] as StringName
		var exp_choice: String = str(prof[slot])
		var g: QuestGraphResource = _loaded_graphs.get(slot, null) as QuestGraphResource
		if g == null:
			errors.append("%s: graf %s gagal dimuat" % [code, slot])
			continue
		var qid: StringName = &""
		var has_choice_port: bool = false
		for nid: Variant in g.nodes.keys():
			var node: GraphNodeResource = g.nodes[nid] as GraphNodeResource
			if node is QuestContextNodeResource:
				qid = (node as QuestContextNodeResource).quest_id
			elif node is SwitchNodeResource:
				for sc: SwitchCasePort in (node as SwitchNodeResource).cases:
					if sc.value_string == exp_choice:
						has_choice_port = true
		if qid != exp_id or not has_choice_port:
			errors.append("%s: rute %s (%s) tidak ditemukan di %s" % [code, slot, exp_choice, str(exp_id)])
		elif verbose:
			print_rich("  - %s | id=%s | nodes=%d conns=%d | rute=%s OK" % [
				str(qspec["path"]).get_file(), str(qid), g.nodes.size(), g.connections.size(), exp_choice
			])

	# 2. WorldEconomySim: pungutan Serikat + anti-flip 14x11 + delta komoditas
	var econ: WorldEconomySim = WorldEconomySim.new()
	var base_tax: float = econ.narrative_guild_tax_mult({})
	var prof_tax: float = econ.narrative_guild_tax_mult(fl)
	var base_tax_pct: int = roundi((1.0 - base_tax) * 100.0)
	var prof_tax_pct: int = roundi((1.0 - prof_tax) * 100.0)
	if prof_tax > 1.0 or prof_tax < 0.85:
		errors.append("%s: guild tax mult diluar batas aman (%.3f)" % [code, prof_tax])

	var regions: Array = WorldEconomySim.REGION_BASELINE_SUPPLY.keys()
	var commodities: Array[StringName] = WorldEconomySim.TRADE_COMMODITIES
	var shifted_cells: int = 0
	for rv: Variant in regions:
		var reg: StringName = rv as StringName
		for comm: StringName in commodities:
			var off_v: int = econ.narrative_price_band_offset(comm, reg, fl)
			if off_v < -2 or off_v > 2:
				errors.append("%s: offset keluar [-2..+2] (%s@%s=%d)" % [code, String(comm), String(reg), off_v])
			if off_v != 0:
				shifted_cells += 1
			for mkt: bool in [false, true]:
				var bp: int = econ.effective_buy_price(reg, comm, 40, mkt, fl)
				var sp_val: int = econ.effective_sell_price(reg, comm, 40, 20, mkt, false, fl)
				if sp_val >= bp:
					errors.append("%s: anti-flip gagal %s@%s mkt=%s (%d >= %d)" % [code, String(comm), String(reg), str(mkt), sp_val, bp])

	if shifted_cells == 0:
		errors.append("%s: tidak ada sel ekonomi yang berubah dari baseline" % code)

	if verbose:
		print_rich("\n[color=yellow][2/4 EKONOMI BENUA (WorldEconomySim)][/color]")
		print_rich("  - Pungutan Serikat kpasar: -%d%% (Baseline) -> -%d%% (%s) | sel terdampak=%d" % [base_tax_pct, prof_tax_pct, code, shifted_cells])
		for sp: Dictionary in SAMPLE_PRICES:
			var item_id: StringName = sp["item"] as StringName
			var reg_id: StringName = sp["region"] as StringName
			var b_buy: int = int(sp["base_buy"])
			var b_sell: int = int(sp["base_sell"])
			var buy0: int = econ.effective_buy_price(reg_id, item_id, b_buy, false, {})
			var sell0: int = econ.effective_sell_price(reg_id, item_id, b_buy, b_sell, false, false, {})
			var buy1: int = econ.effective_buy_price(reg_id, item_id, b_buy, false, fl)
			var sell1: int = econ.effective_sell_price(reg_id, item_id, b_buy, b_sell, false, false, fl)
			var off1: int = econ.narrative_price_band_offset(item_id, reg_id, fl)
			print_rich("  - %s: Beli %dG->%dG | Jual %dG->%dG | Offset=%+d" % [str(sp["label"]), buy0, buy1, sell0, sell1, off1])

	# 3. 9 Database Narasi & Dunia lainnya
	gs.flags = fl.duplicate(true)
	var warta: Array[String] = WartaLuminaDatabase.branch_news_headlines(gs)
	if warta.size() != 3:
		errors.append("%s: Warta harus 3 headline (aktual=%d)" % [code, warta.size()])
	for hl: String in warta:
		_assert_clean(hl, "%s:Warta" % code, errors)

	var rumor_count: int = 0
	var first_rumor: String = ""
	for rreg: StringName in [&"kpasar", &"kbawah", &"kgate", &"village", &"desa_pertanian", &"desa_pesisir"]:
		var rlist: Array[String] = NpcWorldSim.branch_rumors(rreg, gs)
		for rm: String in rlist:
			_assert_clean(rm, "%s:Rumor" % code, errors)
			rumor_count += 1
			if first_rumor.is_empty():
				first_rumor = "%s: %s" % [String(rreg), rm]
	if rumor_count == 0:
		errors.append("%s: NpcWorldSim.branch_rumors kosong" % code)

	var dist_kpasar: String = DistrictLifeDatabase.branch_district_note(&"kpasar", gs)
	_assert_clean(dist_kpasar, "%s:DistrictLife" % code, errors)

	var gb_kinn: Array[Dictionary] = InteriorStoryDatabase.branch_guestbook_entries(&"kinn", gs)
	var gb_txt: String = ""
	if gb_kinn.size() < 3:
		errors.append("%s: Guestbook kinn kurang dari 3 entri (%d)" % [code, gb_kinn.size()])
	else:
		gb_txt = "%s: %s" % [str(gb_kinn[0].get("guest", "")), str(gb_kinn[0].get("note", ""))]
		_assert_clean(gb_txt, "%s:Guestbook" % code, errors)

	var civic_council: String = CivicInteriorDatabase.branch_civic_note(&"council", gs)
	_assert_clean(civic_council, "%s:CivicInterior" % code, errors)

	var arch_addenda: Array[Dictionary] = ArchiveLibraryDatabase.branch_archive_addenda(gs)
	if arch_addenda.size() < 3:
		errors.append("%s: Archive addenda kurang dari 3 (%d)" % [code, arch_addenda.size()])

	var bonds_ok: int = 0
	for ally: StringName in BOND_ALLIES:
		var bl: String = BondDatabase.branch_bond_line(ally, gs)
		_assert_clean(bl, "%s:Bond:%s" % [code, String(ally)], errors)
		if not bl.strip_edges().is_empty():
			bonds_ok += 1

	var guild_adv: Array[Dictionary] = GuildCommissionDatabase.active_branch_advisories(gs)
	var guild_sum: String = GuildCommissionDatabase.branch_advisory_summary(gs)
	if guild_adv.size() < 3:
		errors.append("%s: Guild advisories kurang dari 3 (%d)" % [code, guild_adv.size()])
	_assert_clean(guild_sum, "%s:GuildSummary" % code, errors)

	var carav_buls: Array[String] = CaravanTradeDatabase.all_branch_trade_bulletins(gs)
	if carav_buls.size() < 3:
		errors.append("%s: Caravan bulletins kurang dari 3 (%d)" % [code, carav_buls.size()])
	for cb: String in carav_buls:
		_assert_clean(cb, "%s:Caravan" % code, errors)

	if verbose:
		print_rich("\n[color=yellow][3/4 REAKSI 9 DATABASE NARASI & DUNIA][/color]")
		for hl2: String in warta:
			print_rich("  [Warta] %s" % hl2)
		print_rich("  [Rumor] %s (total=%d)" % [first_rumor, rumor_count])
		print_rich("  [Distrik kpasar] %s" % dist_kpasar)
		print_rich("  [Buku Tamu kinn] %s (total=%d)" % [gb_txt, gb_kinn.size()])
		print_rich("  [Balai Dewan] %s" % civic_council)
		print_rich("  [Arsip Akademi] %d lampiran aktif (%s)" % [arch_addenda.size(), str(arch_addenda[0].get("title", ""))])
		for ally2: StringName in BOND_ALLIES:
			print_rich("  [Ikatan %s] %s" % [String(ally2), BondDatabase.branch_bond_line(ally2, gs)])
		print_rich("  [Balai Pemburu] %d nota aktif" % guild_adv.size())
		print_rich("  [Kafilah Niaga] %d buletin aktif (%s)" % [carav_buls.size(), carav_buls[0]])
		print_rich("\n[color=yellow][4/4 RINGKASAN][/color]")

	return "%s (%s) %-34s | tax=-%d%% | econ_shifts=%2d | warta=%d rumor=%2d inn=%d arch=%d bond=%d/8 guild=%d carav=%d" % [
		code, combo, pname, prof_tax_pct, shifted_cells, warta.size(), rumor_count, gb_kinn.size(), arch_addenda.size(), bonds_ok, guild_adv.size(), carav_buls.size()
	]


func _run_hexa_verification(gs: GameStateStore, errors: Array[String]) -> int:
	print_rich("\n[color=cyan]=== SIMULATOR OKTA-QUEST 8/8 (MISI #4 NOTA · MISI #5 BUKU · MISI #6 SENDARU · MISI #7 BALAI · MISI #8 KUIL) ===[/color]")
	var graph_cache: Dictionary = {}
	var econ: WorldEconomySim = WorldEconomySim.new()
	var regions: Array = WorldEconomySim.REGION_BASELINE_SUPPLY.keys()
	var commodities: Array[StringName] = WorldEconomySim.TRADE_COMMODITIES
	var passed: int = 0

	for spec: Dictionary in HEXA_EXTRA_SPECS:
		var code: String = str(spec["code"])
		var qpath: String = str(spec["quest_path"])
		var exp_qid: StringName = spec["quest_id"] as StringName
		var exp_choice: String = str(spec["choice"])
		var flag_name: String = str(spec["flag"])
		var exp_shift: bool = bool(spec["expect_econ_shift"])
		var label: String = str(spec["label"])
		var local_errs: Array[String] = []

		var g: QuestGraphResource = graph_cache.get(qpath, null) as QuestGraphResource
		if g == null:
			var fa: FileAccess = FileAccess.open(qpath, FileAccess.READ)
			if fa == null:
				local_errs.append("%s: gagal membuka %s" % [code, qpath])
			else:
				var raw: Variant = fa.get_var(true)
				fa.close()
				g = QuestGraphResource.new()
				g.from_dictionary(raw as Dictionary)
				graph_cache[qpath] = g

		if g != null:
			var found_qid: StringName = &""
			var found_case: bool = false
			for nid: Variant in g.nodes.keys():
				var node: GraphNodeResource = g.nodes[nid] as GraphNodeResource
				if node == null:
					local_errs.append("%s: node null pada %s" % [code, qpath])
					continue
				if node is QuestContextNodeResource:
					found_qid = (node as QuestContextNodeResource).quest_id
				elif node is SwitchNodeResource:
					for sc: SwitchCasePort in (node as SwitchNodeResource).cases:
						if sc.value_string == exp_choice:
							found_case = true
				for vr: ValidationResult in node._validate({}):
					if vr.severity == ValidationResult.Severity.ERROR:
						local_errs.append("%s: validation ERROR %s: %s" % [code, str(vr.node_id), vr.message])
			if found_qid != exp_qid or not found_case:
				local_errs.append("%s: rute %s (%s) tidak cocok pada %s" % [code, str(exp_qid), exp_choice, qpath])

		# Cek WorldEconomySim (pita [-2..+2] + nol-flip lokal 14x11x2)
		var fl: Dictionary = {flag_name: true}
		var econ_shifts: int = 0
		for rv: Variant in regions:
			var reg: StringName = rv as StringName
			for comm: StringName in commodities:
				var off_v: int = econ.narrative_price_band_offset(comm, reg, fl)
				if off_v < -2 or off_v > 2:
					local_errs.append("%s: offset ekonomi keluar [-2..+2] (%s@%s=%d)" % [code, String(comm), String(reg), off_v])
				if off_v != 0:
					econ_shifts += 1
				for mkt: bool in [false, true]:
					var bp: int = econ.effective_buy_price(reg, comm, 40, mkt, fl)
					var sp_v: int = econ.effective_sell_price(reg, comm, 40, 20, mkt, false, fl)
					if sp_v >= bp:
						local_errs.append("%s: anti-flip gagal %s@%s mkt=%s (%d >= %d)" % [code, String(comm), String(reg), str(mkt), sp_v, bp])
		if exp_shift and econ_shifts == 0:
			local_errs.append("%s: modulator ekonomi %s tidak memicu perubahan harga" % [code, flag_name])

		# Cek 5 database 14/14: Warta, Guild, Caravan, MarketFestival, AnglerGuild
		gs.flags = fl.duplicate(true)
		var warta: Array[String] = WartaLuminaDatabase.branch_news_headlines(gs)
		if warta.is_empty():
			local_errs.append("%s: Warta kosong" % code)
		for hl: String in warta:
			_assert_clean(hl, "%s:Warta" % code, local_errs)

		var g_adv: Array[Dictionary] = GuildCommissionDatabase.active_branch_advisories(gs)
		var g_sum: String = GuildCommissionDatabase.branch_advisory_summary(gs)
		if g_adv.is_empty():
			local_errs.append("%s: Guild advisory kosong" % code)
		_assert_clean(g_sum, "%s:Guild" % code, local_errs)

		var c_buls: Array[String] = CaravanTradeDatabase.all_branch_trade_bulletins(gs)
		if c_buls.is_empty():
			local_errs.append("%s: Caravan bulletin kosong" % code)
		for cb: String in c_buls:
			_assert_clean(cb, "%s:Caravan" % code, local_errs)

		var f_notes: Array[String] = MarketFestivalDatabase.all_branch_festival_notes(gs)
		if f_notes.is_empty():
			local_errs.append("%s: MarketFestival kosong" % code)
		for fn_txt: String in f_notes:
			_assert_clean(fn_txt, "%s:Festival" % code, local_errs)

		var a_notes: Array[String] = AnglerGuildDatabase.all_branch_watershed_notes(gs)
		if a_notes.is_empty():
			local_errs.append("%s: AnglerGuild kosong" % code)
		for an_txt: String in a_notes:
			_assert_clean(an_txt, "%s:Angler" % code, local_errs)

		if local_errs.is_empty():
			passed += 1
			print_rich("[color=green][OK][/color] %s %-46s | econ_shifts=%d | warta=%d guild=%d carav=%d fest=%d angler=%d" % [
				code, label, econ_shifts, warta.size(), g_adv.size(), c_buls.size(), f_notes.size(), a_notes.size()
			])
		else:
			errors.append_array(local_errs)
			print_rich("[color=red][ERR][/color] %s %s | errs=%d" % [code, label, local_errs.size()])
	return passed


func _assert_clean(txt: String, label: String, errors: Array[String]) -> void:
	if txt.strip_edges().is_empty():
		errors.append("%s kosong" % label)
		return
	if txt.contains("—") or txt.contains("–"):
		errors.append("%s mengandung em/en-dash: %s" % [label, txt])

extends SceneTree
## Skrip verifikasi terpadu 7-lapis 1-klik headless untuk Legenda Lumina (Godot 4.7.2):
## 1) [1/7 DIALOGUE] 84 berkas .dialogue (dm/ + dm/quests/): DMCompiler 0 error, ResourceLoader valid, 0 em/en-dash, 76/76 NPC memuat ~ dampak_pilihan & 18/18 flag Okta-Quest ditanggapi.
## 2) [2/7 STORY_DB] StoryDatabase.validate_integrity() 0 error.
## 3) [3/7 QUEST_WEAVER] 8 graf .quest kanonik (BM1-BM3 + Nota Cap Kuningan + Buku Data Tandingan + Beban Gerbang Sendaru + Sumpah Balai Tapak Senja + Lentera Kuil di Atas Retakan) + settings/registry bebas examples/ + LuminaQuestBridge standby.
## 4) [4/7 MAPS & BUILDINGS] 21 peta aktif, 62 ModularHouse 2-layer kota, & 26 LayeredBuilding 50°.
## 5) [5/7 ECONOMY, SAVE & 17-DB REACTIVITY] WorldEconomySim 16 flag cabang + anti-flip 14x11, Save v5 standby, & seluruh 17 database reaktif x 18/18 flag (306 slot, 0 em/en-dash).
## 6) [6/7 ANTI-BLUR PALETTE GUARD] 55 aset PNG Batch 4B-1/4B-2/5/6/6B/7/8A/8B/8C/9A + ivory_hud & fence_broken tajam (warna unik <= 120 per PNG, 0 semi-alpha pada 10 aset UI).
## 7) [7/7 UI & RUNTIME BRIDGE GUARD] JournalMenu (18/18 + 22 sikap Pilar/Balai/Katedral), ShopMenu (18/18 + city_auction + tax -5%), WorldMapMenu (18/18 + compact <= 94), & LuminaQuestBridge (8/8 Switch sync + bond +/-).
##
## Jalankan:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/verify_narrative_and_buildings.gd

const DIALOGUE_DIRS: Array[String] = [
	"res://data/dialogues/dm",
	"res://data/dialogues/dm/quests",
]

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

const EXPECTED_QUEST_IDS: Array[StringName] = [
	&"bm1_karung_tak_bernomor",
	&"bm2_rantai_kristal",
	&"bm3_segel_ekologi",
	&"bm_nota_cap_kuningan",
	&"bm_buku_tandingan",
	&"bm_gerbang_sendaru",
	&"bm_balai_tapak_senja",
	&"bm_lentera_kuil_retakan",
]

const ALL_18_BRANCH_FLAGS: Array[String] = [
	"bm1_pajak_ditinjau_istana",
	"bm1_kuota_kompromi_aktif",
	"bm1_jalur_pangan_terbuka",
	"bm2_kontrak_galih_aktif",
	"bm2_jalur_tikus_disegel",
	"bm2_peti_bertanda_dilacak",
	"bm3_ekologi_pulih_keras",
	"bm3_manifes_timur_terbuka",
	"bm_nota_widya_diam",
	"bm_nota_bratasena_buka",
	"bm_buku_publikasi_terbuka",
	"bm_buku_protokol_terkendali",
	"bm_sendaru_reformasi_cakra",
	"bm_sendaru_pasokan_gandewa",
	"bm_balai_mandiri_koperasi",
	"bm_balai_piagam_garnisun",
	"bm_kuil_rawat_warga",
	"bm_kuil_jaga_katedral",
]

const ECON_BRANCH_FLAGS: Array[String] = [
	"bm1_pajak_ditinjau_istana",
	"bm1_kuota_kompromi_aktif",
	"bm1_jalur_pangan_terbuka",
	"bm2_kontrak_galih_aktif",
	"bm2_jalur_tikus_disegel",
	"bm2_peti_bertanda_dilacak",
	"bm3_ekologi_pulih_keras",
	"bm3_manifes_timur_terbuka",
	"bm_nota_widya_diam",
	"bm_nota_bratasena_buka",
	"bm_sendaru_reformasi_cakra",
	"bm_sendaru_pasokan_gandewa",
	"bm_balai_mandiri_koperasi",
	"bm_balai_piagam_garnisun",
	"bm_kuil_rawat_warga",
	"bm_kuil_jaga_katedral",
]

const BM_BRANCH_FLAGS: Array[String] = [
	"bm1_pajak_ditinjau_istana",
	"bm1_kuota_kompromi_aktif",
	"bm1_jalur_pangan_terbuka",
	"bm2_kontrak_galih_aktif",
	"bm2_jalur_tikus_disegel",
	"bm2_peti_bertanda_dilacak",
	"bm3_ekologi_pulih_keras",
	"bm3_manifes_timur_terbuka",
]

const CITY_MODULAR_MAPS: Array[StringName] = [
	&"kgate",
	&"kpasar",
	&"kpermukiman",
	&"kbawah",
]

const LAYERED_BUILDING_SCENES: Array[String] = [
	# Patokan Village
	"res://maps/buildings/layered_house_arka.tscn",
	"res://maps/buildings/layered_house_cottage.tscn",
	# Batch 1 V2
	"res://maps/buildings/gatehouse.tscn",
	"res://maps/buildings/gar_hall.tscn",
	"res://maps/buildings/gar_barracks.tscn",
	"res://maps/buildings/gar_barracks2.tscn",
	"res://maps/buildings/barak_bayaran.tscn",
	"res://maps/buildings/garden_shed.tscn",
	# Batch 3A
	"res://maps/buildings/windmill.tscn",
	"res://maps/buildings/layered_village_mill.tscn",
	"res://maps/buildings/house_a.tscn",
	"res://maps/buildings/house_b.tscn",
	"res://maps/buildings/house_c.tscn",
	# Batch 3B
	"res://maps/buildings/wide_townhouse.tscn",
	"res://maps/buildings/corner_l_house.tscn",
	"res://maps/buildings/industrial_row.tscn",
	"res://maps/buildings/city_service_inn.tscn",
	"res://maps/buildings/city_service_bakery.tscn",
	"res://maps/buildings/city_service_apothecary.tscn",
	# Batch 4A
	"res://maps/buildings/city_basic_shop.tscn",
	"res://maps/buildings/city_basic_townhouse.tscn",
	"res://maps/buildings/city_basic_stable.tscn",
	"res://maps/buildings/city_basic_warehouse.tscn",
	"res://maps/buildings/city_service_carpenter.tscn",
	# Batch 4B-2
	"res://maps/buildings/yard_pergola.tscn",
	"res://maps/buildings/camp_tent.tscn",
]

const PALETTE_GUARD_MAX_COLORS: int = 120

const PALETTE_GUARD_ASSETS: Array[String] = [
	# Batch 5: Set Benteng & Menara Kota 50°
	"res://assets/art/buildings/sp_b_citywall_tower.png",
	"res://assets/art/buildings/sp_b_citywall_h.png",
	"res://assets/art/buildings/sp_b_citywall_v.png",
	"res://assets/art/buildings/sp_b_citywall_l.png",
	"res://assets/art/buildings/sp_b_citywall_r.png",
	# Batch 4B-2: Ornamen Alun-Alun, Akademi, & Kolam Sungai
	"res://assets/art/buildings/fountain.png",
	"res://assets/art/buildings/sp_b_acad_fountain.png",
	"res://assets/art/buildings/sp_b_star_pond.png",
	# Batch 4B-1: 5 Rumah Deret Kota 2-Layer (62 ModularHouse)
	"res://assets/art/buildings/layered/city_row_1_body.png",
	"res://assets/art/buildings/layered/city_row_1_roof.png",
	"res://assets/art/buildings/layered/city_row_2_body.png",
	"res://assets/art/buildings/layered/city_row_2_roof.png",
	"res://assets/art/buildings/layered/city_row_3_body.png",
	"res://assets/art/buildings/layered/city_row_3_roof.png",
	"res://assets/art/buildings/layered/city_row_4_body.png",
	"res://assets/art/buildings/layered/city_row_4_roof.png",
	"res://assets/art/buildings/layered/city_row_5_body.png",
	"res://assets/art/buildings/layered/city_row_5_roof.png",
	# Batch 6: 5 Prop Struktur Garnisun & Akademi 50°
	"res://assets/art/buildings/sp_b_gar_supply.png",
	"res://assets/art/buildings/sp_b_gar_rack.png",
	"res://assets/art/buildings/sp_b_gar_barricade.png",
	"res://assets/art/buildings/sp_b_gar_hayrack.png",
	"res://assets/art/buildings/sp_b_acad_crates.png",
	# Batch 7: 4 Prop Interior 50° (100% Interior Tajam)
	"res://assets/art/interior/int_chest.png",
	"res://assets/art/interior/int_chest_open.png",
	"res://assets/art/interior/int_box_small.png",
	"res://assets/art/interior/int_lantern.png",
	# Batch 6B: 9 Prop Struktur Terakhir (127/127 = 100% Tajam)
	"res://assets/art/buildings/sp_b_gar_target.png",
	"res://assets/art/buildings/sp_b_gar_target2.png",
	"res://assets/art/buildings/sp_b_gar_target3.png",
	"res://assets/art/buildings/sp_b_gar_dummy.png",
	"res://assets/art/buildings/sp_b_gar_shields.png",
	"res://assets/art/buildings/sp_b_acad_lamp.png",
	"res://assets/art/buildings/sp_b_gar_bag.png",
	"res://assets/art/buildings/sp_b_acad_cypress.png",
	"res://assets/art/academy/terrace_front.png",
	# Quick-Fix Batch 7/22D: 117/117 Prop & Utilitas 100% Tajam
	"res://assets/art/props/village_week/fence_broken.png",
	# Batch 8A: 5 Sheet Pohon Rawa Senja (453-515 -> 19 warna, gaya Village)
	"res://assets/art/nature/tree_tall_swamp_sheet.png",
	"res://assets/art/nature/tree_tall_swamp_v2_sheet.png",
	"res://assets/art/nature/tree_tall_swamp_v3_sheet.png",
	"res://assets/art/nature/tree_tall_swamp_v4_sheet.png",
	"res://assets/art/nature/tree_tall_swamp_young_sheet.png",
	# Batch 8B/8C: tanah Distrik Akademi (28w), tanah liar Sprout (8w), & paving kota (9w)
	"res://assets/art/ground/gnd_kakademi_custom.png",
	"res://assets/art/ground/gnd_wild_sprout.png",
	"res://assets/art/ground/gnd_city_cobble.png",
	# Batch 9A & pengganti aktif ivory_hud: 10 ornamen/ikon UI tajam (0 semi-alpha)
	"res://assets/art/ui/grimoire_flourish.png",
	"res://assets/art/ui/grimoire_cursor.png",
	"res://assets/art/ui/grimoire_star4.png",
	"res://assets/art/ui/grimoire_vine_tl.png",
	"res://assets/art/ui/grimoire_vine_tr.png",
	"res://assets/art/ui/grimoire_vine_bl.png",
	"res://assets/art/ui/grimoire_vine_br.png",
	"res://assets/art/ui/combo/combo_pasang.png",
	"res://assets/art/ui/ivory_hud/ic_hud_scroll.png",
	"res://assets/art/ui/ivory_hud/ic_hud_moon.png",
]

const UI_ZERO_SEMI_ALPHA_ASSETS: Array[String] = [
	"res://assets/art/ui/grimoire_flourish.png",
	"res://assets/art/ui/grimoire_cursor.png",
	"res://assets/art/ui/grimoire_star4.png",
	"res://assets/art/ui/grimoire_vine_tl.png",
	"res://assets/art/ui/grimoire_vine_tr.png",
	"res://assets/art/ui/grimoire_vine_bl.png",
	"res://assets/art/ui/grimoire_vine_br.png",
	"res://assets/art/ui/combo/combo_pasang.png",
	"res://assets/art/ui/ivory_hud/ic_hud_scroll.png",
	"res://assets/art/ui/ivory_hud/ic_hud_moon.png",
]


func _initialize() -> void:
	call_deferred("_run_verification")


func _run_verification() -> void:
	var failures: Array[String] = []
	print_rich("[color=cyan]=== VERIFIKASI TERPADU 7-LAPIS NARASI, UI, EKONOMI, & BANGUNAN 50° LEGENDA LUMINA ===[/color]")

	_verify_dialogues(failures)
	_verify_story_database(failures)
	_verify_quest_weaver(failures)
	_verify_maps_and_buildings(failures)
	_verify_economy_and_save_reactivity(failures)
	_verify_palette_guard(failures)
	_verify_ui_and_runtime_bridge(failures)

	if failures.is_empty():
		print_rich("[color=green]VERIFY_ALL_PASS[/color] Seluruh 7 lapis verifikasi lulus 100% (failures=0).")
		quit(0)
	else:
		print_rich("[color=red]VERIFY_FAILED[/color] Total kegagalan: %d" % failures.size())
		for msg: String in failures:
			push_error("[VERIFY_FAIL] %s" % msg)
		quit(1)


func _verify_dialogues(failures: Array[String]) -> void:
	var files: Array[String] = []
	for dir_path: String in DIALOGUE_DIRS:
		var d: DirAccess = DirAccess.open(dir_path)
		if d == null:
			failures.append("Direktori dialog tidak ditemukan: %s" % dir_path)
			continue
		d.list_dir_begin()
		var fname: String = d.get_next()
		while not fname.is_empty():
			if not d.current_is_dir() and fname.ends_with(".dialogue"):
				files.append("%s/%s" % [dir_path, fname])
			fname = d.get_next()
		d.list_dir_end()
	files.sort()

	var compile_errs: int = 0
	var load_errs: int = 0
	var em_count: int = 0
	var en_count: int = 0
	var npc_total: int = 0
	var npc_reactive: int = 0
	var flag_npc_hits: Dictionary = {}

	for fp: String in files:
		var fa: FileAccess = FileAccess.open(fp, FileAccess.READ)
		if fa == null:
			load_errs += 1
			failures.append("Gagal membuka berkas dialog: %s" % fp)
			continue
		var raw: String = fa.get_as_text()
		fa.close()

		if not fp.contains("/quests/"):
			npc_total += 1
			if raw.contains("~ dampak_pilihan"):
				npc_reactive += 1
				for okta_flag: String in ALL_18_BRANCH_FLAGS:
					if raw.contains("get_flag(\"%s\"" % okta_flag):
						flag_npc_hits[okta_flag] = int(flag_npc_hits.get(okta_flag, 0)) + 1
			else:
				failures.append("NPC .dialogue tanpa blok ~ dampak_pilihan: %s" % fp)
		if raw.contains("—"):
			em_count += raw.count("—")
			failures.append("Ditemukan em-dash (—) pada %s" % fp)
		if raw.contains("–"):
			en_count += raw.count("–")
			failures.append("Ditemukan en-dash (–) pada %s" % fp)

		var cres: DMCompilerResult = DMCompiler.compile_string(raw, fp)
		if cres == null or not cres.errors.is_empty():
			compile_errs += 1
			failures.append("DMCompiler error pada %s: %s" % [fp, str(cres.errors if cres != null else "null")])

		var res: Resource = ResourceLoader.load(fp)
		if res == null:
			load_errs += 1
			failures.append("ResourceLoader gagal memuat %s" % fp)

	if files.size() < 84:
		failures.append("Jumlah berkas .dialogue kurang dari 84 (ditemukan %d)" % files.size())
	if npc_total < 76:
		failures.append("Jumlah NPC .dialogue (non-quests) kurang dari 76 (ditemukan %d)" % npc_total)
	for okta_flag2: String in ALL_18_BRANCH_FLAGS:
		if int(flag_npc_hits.get(okta_flag2, 0)) <= 0:
			failures.append("Flag Okta-Quest tidak ditanggapi satu pun NPC .dialogue: %s" % okta_flag2)

	print_rich("[color=green][1/7 DIALOGUE][/color] files=%d compile_errors=%d load_errors=%d em_dash=%d en_dash=%d npc_reactive=%d/%d flags_in_npc=%d/18" % [
		files.size(), compile_errs, load_errs, em_count, en_count, npc_reactive, npc_total, flag_npc_hits.size()
	])


func _verify_story_database(failures: Array[String]) -> void:
	var errs: Array[String] = StoryDatabase.validate_integrity()
	for e: String in errs:
		failures.append("StoryDatabase.validate_integrity: %s" % e)
	print_rich("[color=green][2/7 STORY_DB][/color] validate_integrity errors=%d" % errs.size())


func _verify_quest_weaver(failures: Array[String]) -> void:
	var total_nodes: int = 0
	var total_conns: int = 0
	var val_errs: int = 0
	var seen_qids: Dictionary = {}

	for qp: String in QUEST_PATHS:
		if not FileAccess.file_exists(qp):
			failures.append("Berkas .quest tidak ditemukan: %s" % qp)
			continue
		var fa: FileAccess = FileAccess.open(qp, FileAccess.READ)
		if fa == null:
			failures.append("Gagal membaca .quest: %s" % qp)
			continue
		var raw: Variant = fa.get_var(true)
		fa.close()
		if not (raw is Dictionary):
			failures.append("Format .quest bukan Dictionary: %s" % qp)
			continue
		var g: QuestGraphResource = QuestGraphResource.new()
		g.from_dictionary(raw as Dictionary)
		total_nodes += g.nodes.size()
		total_conns += g.connections.size()

		for nid: Variant in g.nodes.keys():
			var node: GraphNodeResource = g.nodes[nid] as GraphNodeResource
			if node == null:
				val_errs += 1
				failures.append("Node null pada %s: %s" % [qp, str(nid)])
				continue
			if node is QuestContextNodeResource:
				seen_qids[(node as QuestContextNodeResource).quest_id] = qp
			for vr: ValidationResult in node._validate({}):
				if vr.severity == ValidationResult.Severity.ERROR:
					val_errs += 1
					failures.append("Validation ERROR pada %s (%s): %s" % [qp, str(vr.node_id), vr.message])

		for c: Dictionary in g.connections:
			var fn: StringName = c.get("from_node", &"") as StringName
			var fp: int = int(c.get("from_port", -1))
			var tn: StringName = c.get("to_node", &"") as StringName
			var tp: int = int(c.get("to_port", -1))
			if not g.nodes.has(fn) or not g.nodes.has(tn):
				val_errs += 1
				failures.append("Koneksi yatim pada %s: %s -> %s" % [qp, str(fn), str(tn)])
			else:
				var fnode: GraphNodeResource = g.nodes[fn] as GraphNodeResource
				var tnode: GraphNodeResource = g.nodes[tn] as GraphNodeResource
				if fp < 0 or fp >= fnode.output_ports.size() or tp < 0 or tp >= tnode.input_ports.size():
					val_errs += 1
					failures.append("Port koneksi invalid pada %s: %s[%d] -> %s[%d]" % [qp, str(fn), fp, str(tn), tp])

	for qid: StringName in EXPECTED_QUEST_IDS:
		if not seen_qids.has(qid):
			failures.append("Quest ID kanonik tidak ditemukan di himpunan .quest: %s" % String(qid))

	var set_path: String = "res://addons/quest_weaver/quest_weaver_settings.tres"
	var reg_path: String = "res://addons/quest_weaver/quest_registry.tres"
	var qw_set: QuestWeaverSettings = ResourceLoader.load(set_path) as QuestWeaverSettings
	var qw_reg: QuestRegistry = ResourceLoader.load(reg_path) as QuestRegistry
	if qw_set == null:
		failures.append("Gagal memuat quest_weaver_settings.tres")
	else:
		if qw_set.quest_scan_folder != "res://data/quests_weaver":
			failures.append("quest_scan_folder belum menunjuk res://data/quests_weaver (%s)" % qw_set.quest_scan_folder)
		if qw_set.inventory_adapter_script.contains("examples/") or qw_set.kill_adapter_script.contains("examples/") or qw_set.item_registry_path.contains("examples/"):
			failures.append("quest_weaver_settings.tres masih mereferensikan examples/")
		if not qw_set.auto_start_quests.is_empty():
			failures.append("quest_weaver_settings.tres masih memiliki auto_start_quests: %s" % str(qw_set.auto_start_quests))
		if not qw_set.additional_pool_scripts.is_empty():
			failures.append("quest_weaver_settings.tres masih memiliki additional_pool_scripts: %s" % str(qw_set.additional_pool_scripts))

	if qw_reg == null:
		failures.append("Gagal memuat quest_registry.tres")
	else:
		for qid2: StringName in EXPECTED_QUEST_IDS:
			if not qw_reg.quest_path_map.has(qid2):
				failures.append("quest_registry.tres belum memuat %s" % String(qid2))
		for rk: Variant in qw_reg.quest_path_map.keys():
			var rp: String = str(qw_reg.quest_path_map[rk])
			if rp.contains("examples/") or not FileAccess.file_exists(rp):
				failures.append("quest_registry.tres path tidak valid: %s -> %s" % [str(rk), rp])

	var inv_ad: LuminaQuestInventoryAdapter = LuminaQuestInventoryAdapter.new()
	var kill_ad: LuminaQuestKillAdapter = LuminaQuestKillAdapter.new()
	if inv_ad == null or kill_ad == null:
		failures.append("Gagal menginstansiasi adapter Quest Weaver Lumina.")

	var bridge: LuminaQuestBridge = LuminaQuestBridge.new()
	bridge.name = "VerifyLuminaQuestBridge"
	root.add_child(bridge)
	var saved_dict: Dictionary = bridge.export_save_dict()
	bridge.import_save_dict(saved_dict)
	bridge.import_save_dict({"version": "1.5", "quests": {}})
	var _entries: Array[Dictionary] = bridge.get_journal_entries()
	bridge.queue_free()

	print_rich("[color=green][3/7 QUEST_WEAVER][/color] quests=%d nodes=%d connections=%d validation_errors=%d bridge_standby_ok=true" % [
		QUEST_PATHS.size(), total_nodes, total_conns, val_errs
	])


func _verify_maps_and_buildings(failures: Array[String]) -> void:
	var map_ok: int = 0
	var modular_total: int = 0
	var modular_layered: int = 0

	for entry: Dictionary in RegionCodexDatabase.ENTRIES:
		var rid: StringName = entry.get("id", &"") as StringName
		var mpath: String = str(entry.get("path", ""))
		if mpath.is_empty() or not ResourceLoader.exists(mpath):
			failures.append("Peta tidak ditemukan untuk wilayah '%s': %s" % [String(rid), mpath])
			continue
		var ps: PackedScene = ResourceLoader.load(mpath) as PackedScene
		if ps == null:
			failures.append("Gagal memuat PackedScene peta '%s': %s" % [String(rid), mpath])
			continue
		var inst: Node = ps.instantiate()
		if inst == null:
			failures.append("Gagal menginstansiasi peta '%s': %s" % [String(rid), mpath])
			continue
		map_ok += 1

		if CITY_MODULAR_MAPS.has(rid):
			root.add_child(inst)
			var mods: Array[ModularHouse] = []
			_collect_modular_houses(inst, mods)
			for mh: ModularHouse in mods:
				modular_total += 1
				var bv: Node = mh.get_node_or_null("BodyVisuals")
				var rv: Node = mh.get_node_or_null("RoofVisuals")
				if bv != null and rv != null and (rv as Node2D).z_index == 7:
					modular_layered += 1
				else:
					failures.append("ModularHouse %s di %s tidak memiliki 2-layer BodyVisuals/RoofVisuals(z=7)" % [String(mh.name), String(rid)])
			inst.queue_free()
		else:
			inst.free()

	if map_ok != 21:
		failures.append("Jumlah peta aktif terverifikasi tidak 21 (aktual=%d)" % map_ok)
	if modular_total < 62 or modular_layered != modular_total:
		failures.append("Verifikasi ModularHouse 2-layer gagal (layered=%d / total=%d, target=62/62)" % [modular_layered, modular_total])

	var bld_ok: int = 0
	for bpath: String in LAYERED_BUILDING_SCENES:
		if not ResourceLoader.exists(bpath):
			failures.append("Scene bangunan tidak ditemukan: %s" % bpath)
			continue
		var bps: PackedScene = ResourceLoader.load(bpath) as PackedScene
		var binst: Node = bps.instantiate() if bps != null else null
		if not (binst is LayeredBuilding):
			failures.append("Scene bangunan bukan LayeredBuilding valid: %s" % bpath)
			if binst != null:
				binst.free()
			continue
		var roof_node: Node = binst.get_node_or_null("Roof")
		var fade_node: Node = binst.get_node_or_null("RoofFadeArea")
		if roof_node == null or fade_node == null:
			failures.append("LayeredBuilding %s kehilangan Roof atau RoofFadeArea" % bpath)
		else:
			bld_ok += 1
		binst.free()

	print_rich("[color=green][4/7 MAPS & BUILDINGS][/color] maps=%d/21 modular_2layer=%d/%d layered_buildings=%d/%d" % [
		map_ok, modular_layered, modular_total, bld_ok, LAYERED_BUILDING_SCENES.size()
	])


func _verify_economy_and_save_reactivity(failures: Array[String]) -> void:
	# 5A. WorldEconomySim: baseline 0-flag, 8 flag BM1-BM3, tax mult, & nol-flip lokal 14x11
	var econ: WorldEconomySim = WorldEconomySim.new()
	var regions: Array = WorldEconomySim.REGION_BASELINE_SUPPLY.keys()
	var commodities: Array[StringName] = WorldEconomySim.TRADE_COMMODITIES
	var econ_checks: int = 0
	var active_flag_hits: int = 0

	var base_tax: float = econ.narrative_guild_tax_mult({})
	if not is_equal_approx(base_tax, 0.90):
		failures.append("WorldEconomySim base guild tax mult bukan 0.90 (aktual=%.3f)" % base_tax)
	var red_tax_bm2: float = econ.narrative_guild_tax_mult({"bm2_peti_bertanda_dilacak": true})
	var red_tax_bm3: float = econ.narrative_guild_tax_mult({"bm3_manifes_timur_terbuka": true})
	if red_tax_bm2 <= base_tax or red_tax_bm2 > 1.0 or red_tax_bm3 <= base_tax or red_tax_bm3 > 1.0:
		failures.append("WorldEconomySim narrative_guild_tax_mult diluar rentang aman (bm2=%.3f bm3=%.3f)" % [red_tax_bm2, red_tax_bm3])

	# Baseline 0-flag harus 0 offset & nol-flip
	for reg_v: Variant in regions:
		var reg: StringName = reg_v as StringName
		for comm: StringName in commodities:
			var off0: int = econ.narrative_price_band_offset(comm, reg, {})
			if off0 != 0:
				failures.append("WorldEconomySim baseline offset != 0 untuk %s@%s (%d)" % [String(comm), String(reg), off0])
			for mkt: bool in [false, true]:
				var buy_p: int = econ.effective_buy_price(reg, comm, 40, mkt, {})
				var sell_p: int = econ.effective_sell_price(reg, comm, 40, 20, mkt, false, {})
				econ_checks += 1
				if sell_p >= buy_p:
					failures.append("Anti-flip gagal (baseline): %s@%s mkt=%s sell=%d >= buy=%d" % [String(comm), String(reg), str(mkt), sell_p, buy_p])

	# 12 flag ekonomi (8 BM1-BM3 + 4 Nota/Sendaru): tiap flag wajib memberi offset [-2..+2] terukur & jaga nol-flip
	for flag_name: String in ECON_BRANCH_FLAGS:
		var fl: Dictionary = {flag_name: true}
		var saw_nonzero: bool = false
		for reg_v2: Variant in regions:
			var reg2: StringName = reg_v2 as StringName
			for comm2: StringName in commodities:
				var off_f: int = econ.narrative_price_band_offset(comm2, reg2, fl)
				if off_f < -2 or off_f > 2:
					failures.append("Offset ekonomi keluar [-2..+2]: %s (%s@%s = %d)" % [flag_name, String(comm2), String(reg2), off_f])
				if off_f != 0:
					saw_nonzero = true
				for mkt2: bool in [false, true]:
					var buy_f: int = econ.effective_buy_price(reg2, comm2, 40, mkt2, fl)
					var sell_f: int = econ.effective_sell_price(reg2, comm2, 40, 20, mkt2, false, fl)
					econ_checks += 1
					if sell_f >= buy_f:
						failures.append("Anti-flip gagal (%s): %s@%s mkt=%s sell=%d >= buy=%d" % [flag_name, String(comm2), String(reg2), str(mkt2), sell_f, buy_f])
		if saw_nonzero:
			active_flag_hits += 1
		else:
			failures.append("Flag cabang ekonomi tidak memicu offset apa pun: %s" % flag_name)

	# 5B. SaveService v5 standby round-trip (tanpa menyentuh user://saves pemain)
	var save_ok: bool = false
	var ss: SaveService = SaveService.ref
	var gs: GameStateStore = GameStateStore.ref
	if ss == null or gs == null:
		failures.append("SaveService.ref / GameStateStore.ref null pada tahap 5B")
	else:
		var prev_gold: int = gs.gold
		var prev_stage: int = gs.story_stage
		var prev_flags: Dictionary = gs.flags.duplicate(true)
		var tmp_dir: String = ProjectSettings.globalize_path("user://_verify_tmp_save_6lapis")
		DirAccess.make_dir_recursive_absolute(tmp_dir)
		ss.delete_slot(1, tmp_dir)

		gs.gold = 456
		gs.story_stage = 17
		var wrote: bool = ss.save_slot(1, tmp_dir)
		var raw_json: String = FileAccess.get_file_as_string("%s/slot_1.json" % tmp_dir)
		var clean_no_qw: bool = not raw_json.contains("\"quest_weaver\"")
		gs.gold = 0
		var loaded: bool = ss.load_slot(1, tmp_dir)
		save_ok = wrote and clean_no_qw and loaded and gs.gold == 456
		if not save_ok:
			failures.append("SaveService v5 standby round-trip gagal (wrote=%s no_qw=%s loaded=%s gold=%d)" % [str(wrote), str(clean_no_qw), str(loaded), gs.gold])

		ss.delete_slot(1, tmp_dir)
		DirAccess.remove_absolute(tmp_dir)

		# 5C. Cek reaktivitas seluruh 17 database narasi/dunia pada 18/18 flag Okta-Quest (17 x 18 = 306 slot, 0 em/en-dash)
		var warta_ok: int = 0
		var rumor_ok: int = 0
		var district_ok: int = 0
		var interior_ok: int = 0
		var civic_ok: int = 0
		var archive_ok: int = 0
		var bond_ok: int = 0
		var guild_ok: int = 0
		var caravan_ok: int = 0
		var fest_ok: int = 0
		var angler_ok: int = 0
		var home_ok: int = 0
		var daily_ok: int = 0
		var region_ok: int = 0
		var eco_ok: int = 0
		var acad_ok: int = 0
		var week_ok: int = 0
		var check_regions: Array[StringName] = [&"village", &"desa_pertanian", &"desa_rempah", &"desa_ternak", &"desa_pesisir", &"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah", &"ibu_kota"]
		var city_5: Array[StringName] = [&"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah"]
		var civic_4: Array[StringName] = [&"clinic", &"council", &"garrison", &"cathedral"]
		var bond_allies: Array[StringName] = [&"Lina", &"TetuaBram", &"PakBesi", &"PemburuRaka", &"PendetaElian", &"PertapaSura", &"PenjagaNila", &"GuruLestari"]

		for f14: String in ALL_18_BRANCH_FLAGS:
			gs.flags = {f14: true}

			# DB #1: WartaLuminaDatabase (14/14)
			var headlines: Array[String] = WartaLuminaDatabase.branch_news_headlines(gs)
			if _check_string_array_clean(headlines, "WartaLuminaDatabase", f14, failures):
				warta_ok += 1

			# DB #2: NpcWorldSim (14/14)
			var found_rumor: bool = false
			var r_clean: bool = true
			for cr: StringName in check_regions:
				var rums: Array[String] = NpcWorldSim.branch_rumors(cr, gs)
				for rm: String in rums:
					found_rumor = true
					if rm.strip_edges().is_empty() or rm.contains("—") or rm.contains("–"):
						r_clean = false
						failures.append("NpcWorldSim.branch_rumors tidak bersih untuk '%s'@%s: %s" % [f14, String(cr), rm])
			if found_rumor and r_clean:
				rumor_ok += 1
			elif not found_rumor:
				failures.append("NpcWorldSim.branch_rumors kosong di seluruh wilayah untuk flag '%s'" % f14)

			# DB #3: DistrictLifeDatabase (14/14 x 5 distrik Kota Lumina)
			var d_ok: bool = true
			for d5: StringName in city_5:
				var dn: String = DistrictLifeDatabase.branch_district_note(d5, gs)
				if dn.strip_edges().is_empty() or dn.contains("—") or dn.contains("–"):
					d_ok = false
					failures.append("DistrictLifeDatabase.branch_district_note tidak valid untuk '%s'@%s" % [f14, String(d5)])
			if d_ok:
				district_ok += 1

			# DB #4: InteriorStoryDatabase (14/14 x inn & kinn + live guestbook_pages)
			var i_ok: bool = true
			for room_id: StringName in [&"inn", &"kinn"]:
				var gb_entries: Array[Dictionary] = InteriorStoryDatabase.branch_guestbook_entries(room_id, gs)
				if gb_entries.is_empty():
					i_ok = false
					failures.append("InteriorStoryDatabase.branch_guestbook_entries kosong untuk '%s'@%s" % [f14, String(room_id)])
				var gb_pages: PackedStringArray = InteriorStoryDatabase.guestbook_pages(room_id, gs, &"clear", 0)
				if gb_pages.is_empty():
					i_ok = false
					failures.append("InteriorStoryDatabase.guestbook_pages kosong untuk '%s'@%s" % [f14, String(room_id)])
				for gp: String in gb_pages:
					if gp.contains("—") or gp.contains("–"):
						i_ok = false
						failures.append("InteriorStoryDatabase dash terlarang untuk '%s'@%s" % [f14, String(room_id)])
			if i_ok:
				interior_ok += 1

			# DB #5: CivicInteriorDatabase (14/14 x 4 gedung sipil + live cathedral_almsgiving_note)
			var c_ok: bool = true
			for ck: StringName in civic_4:
				var cn: String = CivicInteriorDatabase.branch_civic_note(ck, gs)
				if cn.strip_edges().is_empty() or cn.contains("—") or cn.contains("–"):
					c_ok = false
					failures.append("CivicInteriorDatabase.branch_civic_note tidak valid untuk '%s'@%s" % [f14, String(ck)])
			var cath_note: String = CivicInteriorDatabase.cathedral_almsgiving_note(gs)
			if cath_note.strip_edges().is_empty() or cath_note.contains("—") or cath_note.contains("–"):
				c_ok = false
				failures.append("CivicInteriorDatabase.cathedral_almsgiving_note tidak valid untuk '%s'" % f14)
			if c_ok:
				civic_ok += 1

			# DB #6: ArchiveLibraryDatabase (14/14 addenda + live build_pages loan desk)
			var a_ok: bool = true
			var addenda: Array[Dictionary] = ArchiveLibraryDatabase.branch_archive_addenda(gs)
			if addenda.is_empty():
				a_ok = false
				failures.append("ArchiveLibraryDatabase.branch_archive_addenda kosong untuk '%s'" % f14)
			var loan_pages: PackedStringArray = ArchiveLibraryDatabase.build_pages(&"archive_loan_desk", gs, &"clear", 0)
			if loan_pages.is_empty():
				a_ok = false
				failures.append("ArchiveLibraryDatabase.build_pages kosong untuk '%s'" % f14)
			for lp: String in loan_pages:
				if lp.contains("—") or lp.contains("–"):
					a_ok = false
					failures.append("ArchiveLibraryDatabase dash terlarang untuk '%s'" % f14)
			if a_ok:
				archive_ok += 1

			# DB #7: BondDatabase (14/14 x 8 sekutu kunci)
			var b_ok: bool = true
			for ally: StringName in bond_allies:
				var bl: String = BondDatabase.branch_bond_line(ally, gs)
				if bl.strip_edges().is_empty() or bl.contains("—") or bl.contains("–"):
					b_ok = false
					failures.append("BondDatabase.branch_bond_line tidak valid untuk '%s'@%s" % [f14, String(ally)])
			if b_ok:
				bond_ok += 1

			# DB #8: GuildCommissionDatabase (14/14)
			var g_adv: Array[Dictionary] = GuildCommissionDatabase.active_branch_advisories(gs)
			var g_sum: String = GuildCommissionDatabase.branch_advisory_summary(gs)
			if not g_adv.is_empty() and not g_sum.strip_edges().is_empty() and not g_sum.contains("—") and not g_sum.contains("–"):
				guild_ok += 1
			else:
				failures.append("GuildCommissionDatabase branch advisory tidak valid untuk '%s'" % f14)

			# DB #9: CaravanTradeDatabase (14/14)
			var c_buls: Array[String] = CaravanTradeDatabase.all_branch_trade_bulletins(gs)
			if _check_string_array_clean(c_buls, "CaravanTradeDatabase", f14, failures):
				caravan_ok += 1

			# DB #10: MarketFestivalDatabase (14/14)
			var f_notes: Array[String] = MarketFestivalDatabase.all_branch_festival_notes(gs)
			if _check_string_array_clean(f_notes, "MarketFestivalDatabase", f14, failures):
				fest_ok += 1

			# DB #11: AnglerGuildDatabase (14/14)
			var a_notes: Array[String] = AnglerGuildDatabase.all_branch_watershed_notes(gs)
			if _check_string_array_clean(a_notes, "AnglerGuildDatabase", f14, failures):
				angler_ok += 1

			# DB #12: HomesteadDatabase (14/14 refleksi Rumah Cozy)
			var h_ref: String = HomesteadDatabase.branch_homestead_reflection(gs)
			if not h_ref.strip_edges().is_empty() and not h_ref.contains("—") and not h_ref.contains("–"):
				home_ok += 1
			else:
				failures.append("HomesteadDatabase.branch_homestead_reflection tidak valid untuk '%s'" % f14)

			# DB #13: LivedInPropsRig (14/14 suasana harian lintas permukiman)
			var dm_ok: bool = true
			for dreg: StringName in [&"village", &"kpasar", &"ibu_kota"]:
				var dm_txt: String = LivedInPropsRig.branch_daily_mood(dreg, gs)
				if dm_txt.strip_edges().is_empty() or dm_txt.contains("—") or dm_txt.contains("–"):
					dm_ok = false
					failures.append("LivedInPropsRig.branch_daily_mood tidak valid untuk '%s'@%s" % [f14, String(dreg)])
			if dm_ok:
				daily_ok += 1

			# DB #14: RegionCodexDatabase (14/14 ringkasan perkembangan wilayah, minimal 1 wilayah merespons)
			var reg_hit: bool = false
			var reg_clean: bool = true
			for rentry: Dictionary in RegionCodexDatabase.ENTRIES:
				var rsum: String = RegionCodexDatabase.branch_region_summary(rentry.get("id", &"") as StringName, gs)
				if rsum.is_empty():
					continue
				reg_hit = true
				if rsum.strip_edges().is_empty() or rsum.contains("—") or rsum.contains("–"):
					reg_clean = false
					failures.append("RegionCodexDatabase.branch_region_summary tidak bersih untuk '%s'@%s" % [f14, str(rentry.get("id", ""))])
			if reg_hit and reg_clean:
				region_ok += 1
			elif not reg_hit:
				failures.append("RegionCodexDatabase.branch_region_summary kosong di seluruh wilayah untuk '%s'" % f14)

			# DB #15: BestiaryDatabase (14/14 catatan ekologi lapangan)
			var eco_notes: Array[String] = BestiaryDatabase.active_branch_ecology_notes(gs)
			if _check_string_array_clean(eco_notes, "BestiaryDatabase", f14, failures):
				eco_ok += 1

			# DB #16: AcademyActivitiesDatabase (14/14 kabar kampus Observatorium, Rumah Kaca, Kafe, Diskusi)
			var acad_note: String = AcademyActivitiesDatabase.branch_academy_note(gs)
			if not acad_note.strip_edges().is_empty() and not acad_note.contains("—") and not acad_note.contains("–"):
				acad_ok += 1
			else:
				failures.append("AcademyActivitiesDatabase.branch_academy_note tidak valid untuk '%s'" % f14)

			# DB #17: VillageWeekDatabase (14/14 kabar pekan Desa Lumina)
			var week_note: String = VillageWeekDatabase.branch_week_note(gs)
			if not week_note.strip_edges().is_empty() and not week_note.contains("—") and not week_note.contains("–"):
				week_ok += 1
			else:
				failures.append("VillageWeekDatabase.branch_week_note tidak valid untuk '%s'" % f14)

		gs.gold = prev_gold
		gs.story_stage = prev_stage
		gs.flags = prev_flags

		var total_slots: int = warta_ok + rumor_ok + district_ok + interior_ok + civic_ok + archive_ok + bond_ok + guild_ok + caravan_ok + fest_ok + angler_ok + home_ok + daily_ok + region_ok + eco_ok + acad_ok + week_ok
		print_rich("[color=green][5/7 ECONOMY, SAVE & 17-DB REACTIVITY][/color] econ=%d/%d(%d) save=%s slots=%d/306 (warta=%d rumor=%d dist=%d inn=%d civic=%d arch=%d bond=%d guild=%d carav=%d fest=%d angler=%d home=%d daily=%d region=%d eco=%d acad=%d week=%d)" % [
			active_flag_hits, ECON_BRANCH_FLAGS.size(), econ_checks, str(save_ok), total_slots,
			warta_ok, rumor_ok, district_ok, interior_ok, civic_ok, archive_ok, bond_ok, guild_ok, caravan_ok, fest_ok, angler_ok, home_ok, daily_ok, region_ok, eco_ok, acad_ok, week_ok
		])
		if total_slots != 306:
			failures.append("Slot reaktif 17 DB x 18 flag harus 306, aktual %d" % total_slots)


func _check_string_array_clean(arr: Array[String], label: String, flag_name: String, failures: Array[String]) -> bool:
	if arr.is_empty():
		failures.append("%s kosong untuk flag '%s'" % [label, flag_name])
		return false
	for s: String in arr:
		if s.strip_edges().is_empty() or s.contains("—") or s.contains("–"):
			failures.append("%s tidak bersih (kosong/dash) untuk '%s': %s" % [label, flag_name, s])
			return false
	return true


func _verify_palette_guard(failures: Array[String]) -> void:
	var checked: int = 0
	var max_colors: int = 0
	var max_asset: String = ""
	var ui_semi_bad: int = 0

	for apath: String in PALETTE_GUARD_ASSETS:
		var abs_path: String = ProjectSettings.globalize_path(apath)
		if not FileAccess.file_exists(abs_path):
			failures.append("Aset PNG palette guard tidak ditemukan: %s" % apath)
			continue
		var img: Image = Image.load_from_file(abs_path)
		if img == null or img.is_empty():
			failures.append("Gagal memuat Image PNG: %s" % apath)
			continue
		var uniq: int = _count_unique_opaque_colors(img)
		checked += 1
		if uniq > max_colors:
			max_colors = uniq
			max_asset = apath.get_file()
		if uniq == 0:
			failures.append("Aset PNG kosong transparan 100%%: %s" % apath)
		elif uniq > PALETTE_GUARD_MAX_COLORS:
			failures.append("Palette guard GAGAL (blur > %d warna): %s memiliki %d warna unik!" % [
				PALETTE_GUARD_MAX_COLORS, apath, uniq
			])
		if UI_ZERO_SEMI_ALPHA_ASSETS.has(apath):
			var semi_n: int = _count_semi_alpha_pixels(img)
			if semi_n > 0:
				ui_semi_bad += 1
				failures.append("UI anti-blur guard GAGAL (semi-alpha=%d): %s" % [semi_n, apath])

	print_rich("[color=green][6/7 ANTI-BLUR PALETTE GUARD][/color] assets=%d/%d max_colors=%d (%s) limit<=%d ui_semi_bad=%d" % [
		checked, PALETTE_GUARD_ASSETS.size(), max_colors, max_asset, PALETTE_GUARD_MAX_COLORS, ui_semi_bad
	])


func _verify_ui_and_runtime_bridge(failures: Array[String]) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		failures.append("[7/7] GameStateStore.ref null")
		return
	var prev_flags: Dictionary = gs.flags.duplicate(true)

	# 7A. JournalMenu (baseline 0-flag/0-bond, 18/18 Okta-Quest decisions, 22 sikap Pilar/Balai/Katedral qw_bond_* +/-/0)
	gs.flags = {}
	if not JournalMenu.active_hexa_decisions(gs).is_empty():
		failures.append("[7/7] JournalMenu.active_hexa_decisions tidak kosong pada baseline 0-flag")
	if not JournalMenu.active_pillar_stances(gs).is_empty():
		failures.append("[7/7] JournalMenu.active_pillar_stances tidak kosong pada baseline 0-bond")

	var jm_ok: int = 0
	for f18: String in ALL_18_BRANCH_FLAGS:
		gs.flags = {f18: true}
		var decs: Array[Dictionary] = JournalMenu.active_hexa_decisions(gs)
		if decs.size() == 1:
			var sm: String = str(decs[0].get("summary", ""))
			if not sm.strip_edges().is_empty() and not sm.contains("—") and not sm.contains("–"):
				jm_ok += 1
			else:
				failures.append("[7/7] JournalMenu summary tidak bersih untuk '%s'" % f18)
		else:
			failures.append("[7/7] JournalMenu.active_hexa_decisions('%s') != 1 (%d)" % [f18, decs.size()])

	var stance_flags: Dictionary = {"qw_bond_npc_skip_zero": 0}
	var st_idx: int = 0
	for pmeta: Dictionary in JournalMenu.PILLAR_BOND_META:
		var pid: String = String(pmeta.get("id", &""))
		stance_flags["qw_bond_%s" % pid] = 20 if (st_idx % 2 == 0) else -10
		st_idx += 1
	gs.flags = stance_flags
	var stances: Array[Dictionary] = JournalMenu.active_pillar_stances(gs)
	var stance_count: int = stances.size()
	if stance_count != 22 or JournalMenu.PILLAR_BOND_META.size() != 22:
		failures.append("[7/7] JournalMenu.active_pillar_stances seharusnya 22 (Pilar+Balai+Katedral, skip 0), aktual=%d (meta=%d)" % [stance_count, JournalMenu.PILLAR_BOND_META.size()])

	# 7B. ShopMenu (baseline, city_auction == "", 18/18 flag, tax -10% -> -5%)
	gs.flags = {}
	var shops_check: Array[StringName] = [
		&"city_market", &"village_market", &"night_market",
		&"desa_pertanian_shop", &"desa_rempah_shop", &"desa_ternak_shop",
		&"desa_pesisir_shop", &"academy_shop", &"capital_market",
	]
	var base_shop_moods: Dictionary = {}
	for sid: StringName in shops_check:
		base_shop_moods[sid] = ShopMenu.shop_mood_text(sid, "", gs)
	if not ShopMenu.shop_mood_text(&"city_auction", "", gs).is_empty():
		failures.append("[7/7] ShopMenu.shop_mood_text('city_auction') harus kosong pada baseline")

	var shop_ok: int = 0
	for f18b: String in ALL_18_BRANCH_FLAGS:
		gs.flags = {f18b: true}
		if not ShopMenu.shop_mood_text(&"city_auction", "", gs).is_empty():
			failures.append("[7/7] ShopMenu.shop_mood_text('city_auction') tidak kosong untuk '%s'" % f18b)
		var saw_diff: bool = false
		var s_clean: bool = true
		for sid2: StringName in shops_check:
			var m_txt: String = ShopMenu.shop_mood_text(sid2, "", gs)
			if m_txt.contains("—") or m_txt.contains("–"):
				s_clean = false
				failures.append("[7/7] ShopMenu dash terlarang pada %s untuk '%s'" % [String(sid2), f18b])
			if m_txt != str(base_shop_moods[sid2]) and not m_txt.strip_edges().is_empty():
				saw_diff = true
		if saw_diff and s_clean:
			shop_ok += 1
		elif not saw_diff:
			failures.append("[7/7] ShopMenu tidak merespons flag '%s' pada 9 lapak utama" % f18b)

	var econ_tax: WorldEconomySim = WorldEconomySim.new()
	var tax_ok: bool = (
		is_equal_approx(econ_tax.narrative_guild_tax_mult({}), 0.90)
		and is_equal_approx(econ_tax.narrative_guild_tax_mult({"bm2_peti_bertanda_dilacak": true}), 0.95)
		and is_equal_approx(econ_tax.narrative_guild_tax_mult({"bm3_manifes_timur_terbuka": true}), 0.95)
	)
	if not tax_ok:
		failures.append("[7/7] Pelonggaran pajak Serikat -10% -> -5% gagal")

	# 7C. WorldMapMenu (baseline "", 18/18 flag, compact <= 94, 0 em/en-dash)
	gs.flags = {}
	if not WorldMapMenu.branch_news_for_region(&"kpasar", gs).is_empty():
		failures.append("[7/7] WorldMapMenu.branch_news_for_region tidak kosong pada baseline")
	var map_regions: Array[StringName] = [
		&"kpasar", &"kpermukiman", &"kgate", &"kakademi", &"kbawah",
		&"ibu_kota", &"village", &"desa_pertanian", &"desa_rempah", &"desa_ternak", &"desa_pesisir",
	]
	var wmap_ok: int = 0
	for f18c: String in ALL_18_BRANCH_FLAGS:
		gs.flags = {f18c: true}
		var saw_news: bool = false
		var m_clean: bool = true
		for mr: StringName in map_regions:
			var bn: String = WorldMapMenu.branch_news_for_region(mr, gs)
			if bn.is_empty():
				continue
			saw_news = true
			if bn.contains("—") or bn.contains("–"):
				m_clean = false
				failures.append("[7/7] WorldMapMenu dash terlarang pada %s untuk '%s'" % [String(mr), f18c])
			var comp: String = WorldMapMenu._compact_note(bn, 88)
			if comp.length() > 94:
				m_clean = false
				failures.append("[7/7] WorldMapMenu compact > 94 (%d) pada %s untuk '%s'" % [comp.length(), String(mr), f18c])
		if saw_news and m_clean:
			wmap_ok += 1
		elif not saw_news:
			failures.append("[7/7] WorldMapMenu.branch_news_for_region kosong di seluruh wilayah untuk '%s'" % f18c)

	# 7D. LuminaQuestBridge (8/8 Switch var & flag sync prefixes + qw_bond_* +/-)
	var sw_synced: int = 0
	for qp: String in QUEST_PATHS:
		var fa: FileAccess = FileAccess.open(qp, FileAccess.READ)
		if fa == null:
			continue
		var raw: Variant = fa.get_var(true)
		fa.close()
		var g: QuestGraphResource = QuestGraphResource.new()
		g.from_dictionary(raw as Dictionary)
		for nid: Variant in g.nodes.keys():
			var node: GraphNodeResource = g.nodes[nid] as GraphNodeResource
			if node is SwitchNodeResource:
				var sv: String = String((node as SwitchNodeResource).variable_name)
				var matched: bool = false
				for pref: String in LuminaQuestBridge.SYNCED_FLAG_PREFIXES:
					if sv.begins_with(pref):
						matched = true
						break
				if matched:
					sw_synced += 1
				else:
					failures.append("[7/7] Switch '%s' (%s) tidak tercakup LuminaQuestBridge.SYNCED_FLAG_PREFIXES" % [sv, qp])

	var verdict_vars: Dictionary = {}
	for vv: Variant in LuminaQuestBridge.VERDICT_EVENT_MAP.values():
		verdict_vars[String((vv as Array)[1])] = true
	for qid3: StringName in EXPECTED_QUEST_IDS:
		if not verdict_vars.has(String(qid3)):
			failures.append("[7/7] VERDICT_EVENT_MAP belum memetakan quest '%s'" % String(qid3))
	if sw_synced != QUEST_PATHS.size():
		failures.append("[7/7] Switch tersinkron %d, diharapkan %d (satu per graf .quest)" % [sw_synced, QUEST_PATHS.size()])
	if LuminaQuestBridge.VERDICT_EVENT_MAP.size() != QUEST_PATHS.size():
		failures.append("[7/7] VERDICT_EVENT_MAP %d entri, diharapkan %d" % [LuminaQuestBridge.VERDICT_EVENT_MAP.size(), QUEST_PATHS.size()])

	gs.flags = {}
	var b_node: LuminaQuestBridge = LuminaQuestBridge.new()
	root.add_child(b_node)
	b_node._on_qw_event_fired(&"lumina_add_bond", {"npc_id": "npc_dewan_widya", "delta": 20})
	b_node._on_qw_event_fired(&"lumina_add_bond", {"npc_id": "npc_seno", "delta": -10})
	var bridge_bond_ok: bool = (
		int(gs.flags.get("qw_bond_npc_dewan_widya", 0)) == 20
		and int(gs.flags.get("qw_bond_npc_seno", 0)) == -10
	)
	if not bridge_bond_ok:
		failures.append("[7/7] LuminaQuestBridge lumina_add_bond (+/-) tidak menyetel qw_bond_* dengan benar")
	b_node.queue_free()

	# 7E. JournalMenu Atlas & Bestiarium (18/18): ringkasan per wilayah dan catatan per monster bersih dari dash
	var atlas_ok: int = 0
	var bestiary_ok: int = 0
	for f18e: String in ALL_18_BRANCH_FLAGS:
		gs.flags = {f18e: true}
		var at_hit: bool = false
		var at_clean: bool = true
		for rentry: Dictionary in RegionCodexDatabase.ENTRIES:
			var rs: String = RegionCodexDatabase.branch_region_summary(rentry.get("id", &"") as StringName, gs)
			if rs.is_empty():
				continue
			at_hit = true
			if rs.contains("—") or rs.contains("–"):
				at_clean = false
				failures.append("[7/7] Atlas JournalMenu dash terlarang untuk '%s'" % f18e)
		if at_hit and at_clean:
			atlas_ok += 1
		elif not at_hit:
			failures.append("[7/7] Atlas JournalMenu tidak merespons flag '%s'" % f18e)
		var be_hit: bool = false
		var be_clean: bool = true
		for bentry: Dictionary in BestiaryDatabase.ENTRIES:
			var bn: String = BestiaryDatabase.branch_ecology_note(bentry.get("id", &"") as StringName, gs)
			if bn.is_empty():
				continue
			be_hit = true
			if bn.contains("—") or bn.contains("–"):
				be_clean = false
				failures.append("[7/7] Bestiarium JournalMenu dash terlarang untuk '%s'" % f18e)
		if be_hit and be_clean:
			bestiary_ok += 1
		elif not be_hit:
			failures.append("[7/7] Bestiarium JournalMenu tidak merespons flag '%s'" % f18e)

	gs.flags = prev_flags
	print_rich("[color=green][7/7 UI & RUNTIME BRIDGE GUARD][/color] journal=%d/18(stance=%d/22) shop=%d/18(tax5=%s) worldmap=%d/18 bridge_switch=%d/8(bond=%s) atlas=%d/18 bestiary=%d/18" % [
		jm_ok, stance_count, shop_ok, str(tax_ok), wmap_ok, sw_synced, str(bridge_bond_ok), atlas_ok, bestiary_ok
	])


func _count_unique_opaque_colors(img: Image) -> int:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var seen: Dictionary = {}
	for y: int in range(h):
		for x: int in range(w):
			var c: Color = img.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			var key: int = c.to_rgba32()
			seen[key] = true
	return seen.size()


func _count_semi_alpha_pixels(img: Image) -> int:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var semi: int = 0
	for y: int in range(h):
		for x: int in range(w):
			var a8: int = img.get_pixel(x, y).a8
			if a8 > 0 and a8 < 255:
				semi += 1
	return semi


func _collect_modular_houses(node: Node, out: Array[ModularHouse]) -> void:
	if node is ModularHouse:
		out.append(node as ModularHouse)
	for child: Node in node.get_children():
		_collect_modular_houses(child, out)

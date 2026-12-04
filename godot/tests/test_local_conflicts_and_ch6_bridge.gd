extends SceneTree
## Suite pengujian otomatis headless untuk:
## 1) Audit posisi, tabrakan, & air pada 4 objek investigasi fisik (meadow, road, river, kpasar)
## 2) Konflik Lokal 1: Desa Kincir Padang Angin (sq_batas_ladang — Pak Joko, Darma, Wati, Babi Hutan)
## 3) Konflik Lokal 2: Dapur Umum Kota Bawah (sq_dapur_bawah — Wati, Jalan Raya Lama, Guru Lestari)
## 4) Konflik Lokal 3: Pemulihan Sungai Senja (sq_air_sungai_senja — Pak Teguh, Morgath, kejernihan air)
## 5) Jembatan Bab 6: Penyelidikan Penyelundupan Serpihan Kristal (sq_jejak_serikat — Bastian, Bratasena, Dewan)

var _passed: int = 0
var _failed: int = 0
var _sections: int = 0
var _started: bool = false
var _finished: bool = false


func _process(_delta: float) -> bool:
	if _finished:
		return true
	if not _started:
		_started = true
		call_deferred(&"_run_all")
	return false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]CONFLICT_CH6 FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	_test_regional_clue_props_placement_and_safety()
	await _test_e2e_desakincir_batas_ladang()
	await _test_e2e_dapur_umum_kota_bawah()
	await _test_e2e_pemulihan_sungai_senja()
	await _test_e2e_penyelundupan_kristal_ch6_bridge()

	print_rich("[b]Local Conflicts & Ch6 Bridge Test Summary: %d sections, %d passed, %d failed[/b]" % [_sections, _passed, _failed])
	_finished = true
	quit(0 if (_failed == 0 and _sections == 5) else 1)


func _collect_solid_rects_excluding(ysorted: Node, skip_name: String) -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for ch: Node in ysorted.get_children():
		if not (ch is Node2D) or String(ch.name) == skip_name:
			continue
		var sb: StaticBody2D = ch as StaticBody2D
		if sb == null:
			sb = ch.get_node_or_null("StaticBody2D") as StaticBody2D
		if sb == null:
			continue
		var base_pos: Vector2 = (ch as Node2D).position + (sb.position if sb != ch else Vector2.ZERO)
		for sub: Node in sb.get_children():
			if not (sub is CollisionShape2D):
				continue
			var cs: CollisionShape2D = sub as CollisionShape2D
			if cs.disabled or cs.shape == null:
				continue
			var cpos: Vector2 = base_pos + cs.position
			if cs.shape is RectangleShape2D:
				var sz: Vector2 = (cs.shape as RectangleShape2D).size
				rects.append(Rect2(cpos - sz * 0.5, sz))
			elif cs.shape is CircleShape2D:
				var r: float = (cs.shape as CircleShape2D).radius
				rects.append(Rect2(cpos - Vector2(r, r), Vector2(r * 2.0, r * 2.0)))
	return rects


func _test_regional_clue_props_placement_and_safety() -> void:
	for rid_var: Variant in WorldEnvBinder.REGIONAL_CLUE_PROPS.keys():
		var rid: StringName = rid_var as StringName
		var cfg: Dictionary = WorldEnvBinder.REGIONAL_CLUE_PROPS[rid] as Dictionary
		var reg: Dictionary = WorldLayout.get_region(rid)
		var mpath: String = str(reg.get("path", ""))
		var ps: PackedScene = ResourceLoader.load(mpath) as PackedScene
		_assert(ps != null, "Map loads cleanly for clue check: %s" % mpath)
		if ps == null:
			continue
		var chunk: Node2D = ps.instantiate() as Node2D
		var b1: int = WorldEnvBinder.attach_to_region(chunk, rid)
		var b2: int = WorldEnvBinder.attach_to_region(chunk, rid)
		_assert(b1 > 0 and b2 == 0, "WorldEnvBinder binds clue idempotently in %s (%d, %d)" % [rid, b1, b2])

		var ysorted: Node = chunk.get_node_or_null("YSorted")
		if ysorted == null:
			ysorted = chunk
		var nname: String = str(cfg["node_name"])
		var clue_node: Node2D = ysorted.get_node_or_null(nname) as Node2D
		_assert(clue_node != null, "Clue node '%s' spawned in %s" % [nname, rid])
		if clue_node != null:
			var env_ia: WorldPropInteractable = clue_node.get_node_or_null("EnvInteractable") as WorldPropInteractable
			_assert(env_ia != null and env_ia.env_kind == "clue", "%s mounts WorldPropInteractable('clue')" % nname)
			_assert(clue_node.get_node_or_null("Sprite2D") != null, "%s has pixel Sprite2D" % nname)

			var p: Vector2 = clue_node.position
			var reg_size: Vector2 = Vector2((reg["rect"] as Rect2i).size)
			_assert(p.x >= 24.0 and p.y >= 24.0 and p.x <= reg_size.x - 24.0 and p.y <= reg_size.y - 24.0, "%s in bounds at %s" % [nname, p])

			# Cek tidak menindih solid bangunan/properti lain
			var solids: Array[Rect2] = _collect_solid_rects_excluding(ysorted, nname)
			var crect: Rect2 = Rect2(p - Vector2(8.0, 8.0), Vector2(16.0, 16.0))
			var hit_solid: bool = false
			for sr: Rect2 in solids:
				if sr.intersects(crect):
					hit_solid = true
					break
			_assert(not hit_solid, "%s at %s clear of all solid props/buildings" % [nname, p])

			# Cek tidak di atas petak air (GroundWater / GroundTerrain air)
			var cell: Vector2i = Vector2i(floori(p.x / 16.0), floori(p.y / 16.0))
			var gw: TileMapLayer = chunk.get_node_or_null("GroundWater") as TileMapLayer
			var on_water: bool = gw != null and gw.get_cell_source_id(cell) != -1
			var gter: TileMapLayer = chunk.get_node_or_null("GroundTerrain") as TileMapLayer
			if gter != null and gter.get_cell_source_id(cell) != -1:
				var ac: Vector2i = gter.get_cell_atlas_coords(cell)
				if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
					on_water = true
			_assert(not on_water, "%s at %s stands on dry land (not water)" % [nname, p])

			# Cek jarak aman dari NPC, Portal, dan SpawnPoints
			for ch: Node in ysorted.get_children():
				if ch is NpcActor:
					_assert(p.distance_to((ch as Node2D).position) >= 32.0, "%s clear of NPC %s" % [nname, ch.name])
			for ch_top: Node in chunk.get_children():
				if ch_top is Portal:
					_assert(p.distance_to((ch_top as Node2D).position) >= 32.0, "%s clear of Portal %s" % [nname, ch_top.name])
			var sp_root: Node = chunk.get_node_or_null("SpawnPoints")
			if sp_root != null:
				for sp: Node in sp_root.get_children():
					if sp is Marker2D:
						_assert(p.distance_to((sp as Node2D).position) >= 32.0, "%s clear of Spawn %s" % [nname, sp.name])

		chunk.free()
	_sections += 1


func _spawn_test_npc(host: Node, nname: String, key: String, dlg_path: String = "res://data/dialogues/villager_greet.tres") -> NpcActor:
	var ps: PackedScene = ResourceLoader.load("res://systems/npc/npc.tscn") as PackedScene
	var npc: NpcActor = ps.instantiate() as NpcActor
	npc.name = nname
	npc.npc_name_key = key
	npc.dialogue = ResourceLoader.load(dlg_path) as DialogueData
	host.add_child(npc)
	return npc


func _test_e2e_desakincir_batas_ladang() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var ev: EventsBus = EventsBus.ref
	gs.reset()

	var host: Node2D = Node2D.new()
	root.add_child(host)
	var joko: NpcActor = _spawn_test_npc(host, "PakJoko", "npc_joko_name", "res://data/dialogues/joko_greet.tres")
	var darma: NpcActor = _spawn_test_npc(host, "Darma", "npc_darma_name", "res://data/dialogues/darma_greet.tres")
	var wati: NpcActor = _spawn_test_npc(host, "Wati", "npc_wati_name", "res://data/dialogues/wati_greet.tres")
	var marker: WorldPropInteractable = WorldPropInteractable.new()
	marker.configure("clue", "meadow_boundary_marker", "Patok Batas Ladang Baru")
	host.add_child(marker)
	await process_frame

	var dlgs: Array[String] = []
	var toasts: Array[String] = []
	var cb_d: Callable = func(d: DialogueData) -> void:
		if d != null:
			dlgs.append("\n".join(d.line_keys))
	var cb_t: Callable = func(m: String) -> void:
		toasts.append(m)
	ev.dialogue_requested.connect(cb_d)
	ev.notification_requested.connect(cb_t)

	# 1) Terima misi dari Pak Joko
	_assert(str(joko.call("_get_role_badge_text")) == "[! Misi]", "Pak Joko shows [! Misi] for sq_batas_ladang")
	_assert(gs.accept_quest(&"sq_batas_ladang"), "Accept sq_batas_ladang")

	# 2) Halau 2 babi hutan -> meadow_boars_cleared
	gs.record_enemy_kill(&"boar")
	_assert(not bool(gs.flags.get("meadow_boars_cleared", false)), "1 boar kill is not enough yet")
	gs.record_enemy_kill(&"boar")
	_assert(bool(gs.flags.get("meadow_boars_cleared", false)), "2 boar kills set meadow_boars_cleared")

	# 3) Periksa patok batas ladang -> meadow_boundary_inspected
	_assert(marker.trigger_env_action(null) == &"clue_found", "Inspecting meadow boundary marker returns clue_found")
	_assert(bool(gs.flags.get("meadow_boundary_inspected", false)), "Boundary marker sets meadow_boundary_inspected")
	_assert(not dlgs.is_empty() and dlgs.back().contains("Serikat Dagang"), "Boundary marker dialogue reveals Serikat Dagang seal")

	# 4) Dengarkan kesaksian jujur Darma -> meadow_darma_heard & misi siap serahkan!
	toasts.clear()
	darma.call("_on_interacted", null)
	_assert(bool(gs.flags.get("meadow_darma_heard", false)), "Speaking to Darma sets meadow_darma_heard")
	_assert(dlgs.back().contains("Serikat Dagang"), "Darma testimony mentions Serikat Dagang pressure")
	var ready_toast: bool = false
	for t: String in toasts:
		if t.to_lower().contains("siap diserahkan"):
			ready_toast = true
	_assert(ready_toast, "Finishing all 3 conditions emits 'siap diserahkan' toast")
	_assert(QuestDatabase.is_completed(QuestDatabase.get_quest(&"sq_batas_ladang"), gs.quest_snapshot()), "sq_batas_ladang is completed")

	# 5) Serahkan ke Pak Joko -> hadiah + dialog reaksi pasca-misi
	var g0: int = gs.gold
	var b0: int = InventoryLogic.count_item(gs.inventory, &"bread_mila")
	joko.call("_on_interacted", null)
	_assert(gs.claimed_quests.has(&"sq_batas_ladang"), "Pak Joko turns in sq_batas_ladang")
	_assert(gs.gold == g0 + 105 and InventoryLogic.count_item(gs.inventory, &"bread_mila") == b0 + 2, "Pak Joko grants 105G + 2 bread_mila")

	# Dialog reaksi pasca-misi untuk Pak Joko, Darma, & Wati
	joko.call("_on_interacted", null)
	_assert(dlgs.back().contains("Darma"), "Pak Joko post-quest reaction mentions reconciliation with Darma")
	darma.call("_on_interacted", null)
	_assert(dlgs.back().contains("Pak Joko"), "Darma post-quest reaction mentions peace with Pak Joko")
	# Terima dulu sq_dapur_bawah agar Wati mengeluarkan dialog reaksi bukan offer
	gs.accept_quest(&"sq_dapur_bawah")
	wati.call("_on_interacted", null)
	_assert(dlgs.back().contains("berdamai"), "Wati reacts to Desa Kincir reconciliation")

	ev.dialogue_requested.disconnect(cb_d)
	ev.notification_requested.disconnect(cb_t)
	host.queue_free()
	await process_frame
	_sections += 1


func _test_e2e_dapur_umum_kota_bawah() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var ev: EventsBus = EventsBus.ref
	gs.reset()

	var host: Node2D = Node2D.new()
	root.add_child(host)
	var wati: NpcActor = _spawn_test_npc(host, "Wati", "npc_wati_name", "res://data/dialogues/wati_greet.tres")
	var lestari: NpcActor = _spawn_test_npc(host, "GuruLestari", "npc_lestari", "res://data/dialogues/villager_greet.tres")
	var cart: WorldPropInteractable = WorldPropInteractable.new()
	cart.configure("clue", "road_supply_cart", "Karung Pangan Desa Kincir")
	host.add_child(cart)
	await process_frame

	var dlgs: Array[String] = []
	var cb_d: Callable = func(d: DialogueData) -> void:
		if d != null:
			dlgs.append("\n".join(d.line_keys))
	ev.dialogue_requested.connect(cb_d)

	# 1) Terima misi dari Wati -> wayfinder menunjuk road
	_assert(str(wati.call("_get_role_badge_text")) == "[! Misi]", "Wati offers sq_dapur_bawah")
	gs.accept_quest(&"sq_dapur_bawah")
	_assert(QuestDatabase.target_regions_for_quest(&"sq_dapur_bawah", gs.quest_snapshot()) == [&"road"], "Wayfinder points to road first")

	# 2) Ambil karung gandum di Jalan Raya Lama -> wayfinder berpindah ke kbawah
	_assert(cart.trigger_env_action(null) == &"clue_found", "Road supply cart clue recovered")
	_assert(bool(gs.flags.get("supply_road_recovered", false)), "supply_road_recovered flag set")
	_assert(QuestDatabase.target_regions_for_quest(&"sq_dapur_bawah", gs.quest_snapshot()) == [&"kbawah"], "Wayfinder shifts to kbawah after recovery")

	# 3) Serahkan ke Guru Lestari -> beat Dapur Umum Kota Bawah, wayfinder kembali ke meadow
	lestari.call("_on_interacted", null)
	_assert(bool(gs.flags.get("supply_delivered_lestari", false)), "Guru Lestari accepts grain supply for Dapur Umum")
	_assert(dlgs.back().contains("Dapur Umum Kota Bawah"), "Guru Lestari dialogue mentions Dapur Umum Kota Bawah")
	_assert(QuestDatabase.target_regions_for_quest(&"sq_dapur_bawah", gs.quest_snapshot()) == [&"meadow"], "Wayfinder shifts back to meadow for turn-in")

	# 4) Serahkan ke Wati -> hadiah + reaksi
	var g0: int = gs.gold
	wati.call("_on_interacted", null)
	_assert(gs.claimed_quests.has(&"sq_dapur_bawah") and gs.gold == g0 + 110, "Wati turns in sq_dapur_bawah (+110G)")
	wati.call("_on_interacted", null)
	_assert(dlgs.back().contains("Dapur Umum"), "Wati post-quest dialogue celebrates Dapur Umum warmth")

	ev.dialogue_requested.disconnect(cb_d)
	host.queue_free()
	await process_frame
	_sections += 1


func _test_e2e_pemulihan_sungai_senja() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var ev: EventsBus = EventsBus.ref
	gs.reset()

	var host: Node2D = Node2D.new()
	root.add_child(host)
	var teguh: NpcActor = _spawn_test_npc(host, "PakTeguh", "npc_teguh_name", "res://data/dialogues/teguh_greet.tres")
	var water_spot: WorldPropInteractable = WorldPropInteractable.new()
	water_spot.configure("clue", "river_clarity_spot", "Tepian Air Sungai Senja")
	host.add_child(water_spot)
	await process_frame

	var dlgs: Array[String] = []
	var cb_d: Callable = func(d: DialogueData) -> void:
		if d != null:
			dlgs.append("\n".join(d.line_keys))
	ev.dialogue_requested.connect(cb_d)

	# 1) Sebelum Morgath kalah -> cek sungai ditolak (keruh) & wayfinder menunjuk swamp
	gs.accept_quest(&"sq_air_sungai_senja")
	_assert(QuestDatabase.target_regions_for_quest(&"sq_air_sungai_senja", gs.quest_snapshot()) == [&"swamp"], "Wayfinder points to swamp before Morgath defeated")
	_assert(water_spot.trigger_env_action(null) == &"clue_blocked", "River spot reports murky water before Morgath defeated")
	_assert(not bool(gs.flags.get("river_water_checked", false)), "river_water_checked stays false while Morgath alive")
	_assert(dlgs.back().contains("Morgath"), "Murky water dialogue hints at Morgath in Rawa Senja")

	# 2) Morgath kalah -> cek sungai berhasil & wayfinder menunjuk river
	gs.set_flag(&"boss_witch", true)
	_assert(QuestDatabase.target_regions_for_quest(&"sq_air_sungai_senja", gs.quest_snapshot()) == [&"river"], "Wayfinder shifts to river once Morgath defeated")
	_assert(water_spot.trigger_env_action(null) == &"clue_found", "River spot confirms clear water after Morgath defeated")
	_assert(bool(gs.flags.get("river_water_checked", false)), "river_water_checked set to true")
	_assert(QuestDatabase.is_completed(QuestDatabase.get_quest(&"sq_air_sungai_senja"), gs.quest_snapshot()), "sq_air_sungai_senja completes cleanly")

	# 3) Serahkan ke Pak Teguh (klaim sq_snake_river dulu jika belum, atau langsung serahkan)
	var g0: int = gs.gold
	teguh.call("_on_interacted", null)
	_assert(gs.claimed_quests.has(&"sq_air_sungai_senja") and gs.gold == g0 + 125, "Pak Teguh turns in sq_air_sungai_senja (+125G)")
	gs.claimed_quests.append(&"sq_snake_river")
	teguh.call("_on_interacted", null)
	_assert(dlgs.back().contains("bening"), "Pak Teguh post-quest reaction mentions clear river water")

	ev.dialogue_requested.disconnect(cb_d)
	host.queue_free()
	await process_frame
	_sections += 1


func _test_e2e_penyelundupan_kristal_ch6_bridge() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var ev: EventsBus = EventsBus.ref
	gs.reset()

	var host: Node2D = Node2D.new()
	root.add_child(host)
	var bastian: NpcActor = _spawn_test_npc(host, "JuruLelangBastian", "npc_bastian", "res://data/dialogues/bastian_greet.tres")
	var bratasena: NpcActor = _spawn_test_npc(host, "KaptenBratasena", "npc_bratasena", "res://data/dialogues/bratasena_greet.tres")
	var dewan: NpcActor = _spawn_test_npc(host, "PetugasDewan", "npc_dewan", "res://data/dialogues/dewan_greet.tres")
	var crate: WorldPropInteractable = WorldPropInteractable.new()
	crate.configure("clue", "kpasar_smuggle_crate", "Peti Bersegel Serikat Dagang")
	host.add_child(crate)
	await process_frame

	var dlgs: Array[String] = []
	var cb_d: Callable = func(d: DialogueData) -> void:
		if d != null:
			dlgs.append("\n".join(d.line_keys))
	ev.dialogue_requested.connect(cb_d)

	# 1) Ambil misi dari Bastian -> wayfinder menunjuk kpasar
	_assert(str(bastian.call("_get_role_badge_text")) == "[! Misi]", "Bastian shows [! Misi] for sq_jejak_serikat")
	gs.accept_quest(&"sq_jejak_serikat")
	_assert(QuestDatabase.target_regions_for_quest(&"sq_jejak_serikat", gs.quest_snapshot()) == [&"kpasar"], "Ch6 bridge wayfinder starts at kpasar")

	# 2) Bukti 1: Peti bersegel pasar -> faktur Lembah Besi -> Simpang Rantau -> Teluk Karang
	_assert(crate.trigger_env_action(null) == &"clue_found", "Smuggle crate inspected")
	_assert(bool(gs.flags.get("clue_smuggle_crate", false)), "clue_smuggle_crate set")
	_assert(dlgs.back().contains("Lembah Besi") and dlgs.back().contains("Simpang Rantau"), "Crate invoice names Lembah Besi and Simpang Rantau")
	_assert(QuestDatabase.target_regions_for_quest(&"sq_jejak_serikat", gs.quest_snapshot()) == [&"kgate"], "Wayfinder shifts to kgate (Bratasena)")

	# 3) Bukti 2: Kapten Bratasena membuka manifest gerbang (mengalahkan offer misi lain saat investigasi)
	bratasena.call("_on_interacted", null)
	_assert(bool(gs.flags.get("clue_smuggle_gate", false)), "Bratasena confirms gate manifest -> clue_smuggle_gate")
	_assert(dlgs.back().contains("Serikat Dagang"), "Bratasena testimony implicates Serikat Dagang caravan permits")
	_assert(QuestDatabase.target_regions_for_quest(&"sq_jejak_serikat", gs.quest_snapshot()) == [&"kpermukiman"], "Wayfinder shifts to kpermukiman (Dewan)")

	# 4) Bukti 3: Petugas Dewan mencatat berkas & mandat penyelidikan Lembah Besi
	dewan.call("_on_interacted", null)
	_assert(bool(gs.flags.get("clue_smuggle_dewan", false)), "Dewan records official smuggling dossier -> clue_smuggle_dewan")
	_assert(dlgs.back().contains("Lembah Besi") and dlgs.back().contains("Simpang Rantau"), "Dewan prepares mandate for Lembah Besi & Simpang Rantau")
	_assert(QuestDatabase.target_regions_for_quest(&"sq_jejak_serikat", gs.quest_snapshot()) == [&"kpasar"], "Wayfinder returns to kpasar (Bastian)")

	# 5) Serahkan ke Bastian -> 160G, 130 EXP, +1 shard, +1 hi_potion + entri Discovery Lore lengkap!
	var g0: int = gs.gold
	var sh0: int = InventoryLogic.count_item(gs.inventory, &"shard")
	bastian.call("_on_interacted", null)
	_assert(gs.claimed_quests.has(&"sq_jejak_serikat"), "Bastian turns in sq_jejak_serikat")
	_assert(gs.gold == g0 + 160 and InventoryLogic.count_item(gs.inventory, &"shard") == sh0 + 1, "Bastian grants 160G and +1 crystal shard")

	# Verifikasi seluruh 4 entri Discovery Lore baru tercatat di StoryDatabase & muncul di Tab Cerita Jurnal
	gs.flags["meadow_darma_heard"] = true
	gs.flags["supply_delivered_lestari"] = true
	gs.flags["river_water_checked"] = true
	var disc: Array[Dictionary] = StoryDatabase.unlocked_discovery_lore(gs.flags, gs.player_name)
	var disc_ids: Dictionary = {}
	for de: Dictionary in disc:
		disc_ids[de["id"]] = true
	for req_id: StringName in [&"disc_batas_ladang", &"disc_dapur_bawah", &"disc_sungai_jernih", &"disc_rantai_kristal"]:
		_assert(disc_ids.has(req_id), "Discovery lore '%s' unlocked in StoryDatabase" % req_id)

	# Cek dialog reaksi pasca-misi Bastian
	bastian.call("_on_interacted", null)
	_assert(dlgs.back().contains("Serikat Dagang"), "Bastian post-quest reaction reflects Dewan investigation")

	ev.dialogue_requested.disconnect(cb_d)
	host.queue_free()
	await process_frame
	_sections += 1

extends SceneTree
## Suite pengujian otomatis headless untuk:
## 1) Jasa Kereta Kafilah (CaravanDatabase, CaravanModal, KusirKafilah & 4 Pos Kafilah)
## 2) Minimap Pojok (MinimapHud), toggle PauseMenu, & persistensi Save v4
## 3) Papan Rekor & Peringkat Arena (ArenaTrialController, QuestOfferModal, ArenaRecordBoard)
## 4) Sinergi Memancing Regional & Resep Ikan Khusus (FishingSpot, AnglerDatabase, CookingDatabase, CookingMenu)
## 5) 3 Interior Bangunan Kunci Kota Lumina (Balai Dewan, Markas Garnisun, Klinik Timur & Dapur) + pintu dua arah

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
		print_rich("[color=red]QOL_INT FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await _test_caravan_fast_travel_and_posts()
	await _test_minimap_and_save_v4()
	await _test_arena_records_and_board()
	await _test_regional_fishing_and_cooking_synergy()
	await _test_city_key_interiors_and_doors()

	print_rich("[b]QoL & City Interiors Test Summary: %d sections, %d passed, %d failed[/b]" % [_sections, _passed, _failed])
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


# =========================================================================
# 1. JASA KERETA KAFILAH (CARAVAN FAST TRAVEL & 4 POS FISIK)
# =========================================================================
func _test_caravan_fast_travel_and_posts() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "Autoload GameStateStore & EventsBus ready")
	if gs == null or EventsBus.ref == null:
		return

	_assert(CaravanDatabase.STOPS.size() == 5, "CaravanDatabase memiliki 5 pos persinggahan")
	var empty_visited: Array[String] = []
	_assert(CaravanDatabase.is_stop_unlocked(&"village", empty_visited), "Desa Lumina selalu terbuka sebagai pos kafilah")
	_assert(not CaravanDatabase.is_stop_unlocked(&"kgate", empty_visited), "Gerbang Kota terkunci sebelum dikunjungi")
	_assert(CaravanDatabase.is_stop_unlocked(&"kgate", ["res://maps/kgate.tscn"]), "Gerbang Kota terbuka setelah ada di visited_maps")
	_assert(CaravanDatabase.compute_fare(&"village", &"kgate", false) == 20, "Tarif Desa -> Gerbang Kota = 20G")
	_assert(CaravanDatabase.compute_fare(&"kgate", &"kpasar", false) == 8, "Tarif antar distrik kota = 8G")
	_assert(CaravanDatabase.compute_fare(&"village", &"kpasar", true) == 0, "Tarif mode santai (relaxed_mode) = 0G")
	_assert(CaravanDatabase.compute_fare(&"village", &"village", false) == 0, "Tarif pos asal == tujuan = 0G")

	gs.reset()
	gs.gold = 35
	gs.world_hour = 9.0
	gs.current_map = "res://maps/village.tscn"
	gs.mark_map_visited("res://maps/village.tscn")
	gs.mark_map_visited("res://maps/kgate.tscn")

	var modal: CaravanModal = CaravanModal.new()
	root.add_child(modal)
	await process_frame

	var last_notif: Array[String] = [""]
	var notif_cb: Callable = func(txt: String) -> void:
		last_notif[0] = txt
	EventsBus.ref.notification_requested.connect(notif_cb)

	EventsBus.ref.caravan_requested.emit(&"village", "Pos Kafilah Desa")
	_assert(modal.is_open(), "CaravanModal terbuka saat caravan_requested dipancarkan")
	_assert(not modal.travel_to(&"kpasar"), "Perjalanan ke pos yang belum dikunjungi (kpasar) ditolak")
	_assert(not modal.travel_to(&"village"), "Perjalanan ke pos saat ini (village) ditolak")
	_assert(modal.travel_to(&"kgate"), "Perjalanan ke Gerbang Kota (terbuka & cukup emas) berhasil")
	_assert(not modal.is_open(), "CaravanModal menutup otomatis setelah berangkat")
	_assert(gs.gold == 15, "Emas berkurang 20G setelah naik kereta kafilah (35 -> %d)" % gs.gold)
	_assert(gs.world_hour >= 9.48 and gs.world_hour <= 9.65, "Waktu dunia maju +0.5 jam (%.2f)" % gs.world_hour)
	_assert(last_notif[0].contains("Kereta Kafilah") or last_notif[0].contains("tiba"), "Notifikasi Bahasa Indonesia tampil saat perjalanan kafilah: %s" % last_notif[0])

	# Tes emas tidak cukup
	gs.gold = 5
	EventsBus.ref.caravan_requested.emit(&"village", "Pos Kafilah Desa")
	_assert(not modal.travel_to(&"kgate"), "Perjalanan ditolak saat emas kurang dari tarif")
	_assert(gs.gold == 5, "Emas tetap utuh saat perjalanan gagal")
	# Tes relaxed_mode gratis
	gs.relaxed_mode = true
	_assert(modal.travel_to(&"kgate"), "Perjalanan gratis berhasil di relaxed_mode meski emas 5G")
	_assert(gs.gold == 5, "Emas tidak terpotong di relaxed_mode")
	gs.relaxed_mode = false

	# Verifikasi NPC KusirKafilah di road.tscn membuka CaravanModal
	gs.current_map = "res://maps/road.tscn"
	var road_ps: PackedScene = ResourceLoader.load("res://maps/road.tscn") as PackedScene
	_assert(road_ps != null, "Peta road.tscn termuat untuk cek KusirKafilah")
	if road_ps != null:
		var road_node: Node2D = road_ps.instantiate() as Node2D
		root.add_child(road_node)
		await process_frame
		var kusir: NpcActor = road_node.get_node_or_null("YSorted/KusirKafilah") as NpcActor
		_assert(kusir != null, "NPC KusirKafilah ada di road.tscn")
		if kusir != null:
			var got_caravan: Array[StringName] = [&""]
			var car_cb: Callable = func(orig: StringName, _drv: String) -> void:
				got_caravan[0] = orig
			EventsBus.ref.caravan_requested.connect(car_cb)
			kusir.call("_on_interacted", null)
			EventsBus.ref.caravan_requested.disconnect(car_cb)
			_assert(got_caravan[0] == &"road", "Interaksi KusirKafilah memancarkan caravan_requested dari road (%s)" % got_caravan[0])
			modal.close_modal()
		road_node.queue_free()
		await process_frame

	EventsBus.ref.notification_requested.disconnect(notif_cb)
	modal.queue_free()
	await process_frame

	# Audit fisik 4 Pos Kafilah (CaravanPost_*)
	for rid_var: Variant in WorldEnvBinder.CARAVAN_POSTS.keys():
		var rid: StringName = rid_var as StringName
		var cfg: Dictionary = WorldEnvBinder.CARAVAN_POSTS[rid] as Dictionary
		var reg: Dictionary = WorldLayout.get_region(rid)
		var mpath: String = str(reg.get("path", ""))
		var ps: PackedScene = ResourceLoader.load(mpath) as PackedScene
		_assert(ps != null, "Peta termuat untuk Pos Kafilah: %s" % mpath)
		if ps == null:
			continue
		var chunk: Node2D = ps.instantiate() as Node2D
		var b1: int = WorldEnvBinder.attach_to_region(chunk, rid)
		var b2: int = WorldEnvBinder.attach_to_region(chunk, rid)
		_assert(b1 > 0 and b2 == 0, "WorldEnvBinder idempoten untuk Pos Kafilah di %s" % rid)

		var ysorted: Node = chunk.get_node_or_null("YSorted")
		if ysorted == null:
			ysorted = chunk
		var node_name: String = "CaravanPost_%s" % String(rid)
		var post: Node2D = ysorted.get_node_or_null(node_name) as Node2D
		_assert(post != null, "Node %s terpasang di %s" % [node_name, rid])
		if post != null:
			var ppos: Vector2 = post.position
			var solids: Array[Rect2] = _collect_solid_rects_excluding(ysorted, node_name)
			var hit_solid: bool = false
			for r: Rect2 in solids:
				if r.grow(2.0).has_point(ppos):
					hit_solid = true
					break
			_assert(not hit_solid, "%s @ %s tidak tumpang tindih dengan kolisi padat" % [node_name, ppos])

			var gw: TileMapLayer = chunk.get_node_or_null("GroundWater") as TileMapLayer
			var in_water: bool = false
			if gw != null:
				var cell: Vector2i = gw.local_to_map(gw.to_local(ppos))
				in_water = gw.get_cell_source_id(cell) != -1
			_assert(not in_water, "%s @ %s tidak berada di atas petak air" % [node_name, ppos])

			var min_portal: float = 9999.0
			for ch: Node in chunk.get_children():
				if ch is Portal:
					min_portal = minf(min_portal, ppos.distance_to((ch as Node2D).position))
			_assert(min_portal >= 40.0, "%s aman dari portal (%.1f px >= 40)" % [node_name, min_portal])

			var min_npc: float = 9999.0
			for ch: Node in ysorted.get_children():
				if ch is NpcActor:
					min_npc = minf(min_npc, ppos.distance_to((ch as Node2D).position))
			_assert(min_npc >= 28.0, "%s aman dari NPC terdekat (%.1f px >= 28)" % [node_name, min_npc])

			var env_area: WorldPropInteractable = post.get_node_or_null("EnvInteractable") as WorldPropInteractable
			_assert(env_area != null and env_area.env_kind == "caravan", "%s punya EnvInteractable caravan" % node_name)
			_assert(String(cfg.get("title", "")).length() > 0, "Konfigurasi judul pos kafilah %s valid" % rid)
		chunk.free()

	_sections += 1


# =========================================================================
# 2. MINIMAP POJOK, TOGGLE PAUSE MENU, & PERSISTENSI SAVE V4
# =========================================================================
func _test_minimap_and_save_v4() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "GameStateStore & EventsBus aktif untuk tes minimap")
	if gs == null or EventsBus.ref == null:
		return

	gs.reset()
	gs.current_map = "res://maps/village.tscn"
	gs.is_indoor = false
	_assert(gs.show_minimap, "show_minimap default = true pada game baru")

	var mm: MinimapHud = MinimapHud.new()
	root.add_child(mm)
	await process_frame

	mm.refresh_now()
	_assert(mm.visible, "MinimapHud tampil di peta luar saat show_minimap = true")
	_assert(mm.get_active_region_id() == &"village", "MinimapHud mendeteksi region aktif village (%s)" % mm.get_active_region_id())

	# Sembunyi otomatis di dalam ruangan
	gs.current_map = "res://maps/interiors/balai_dewan.tscn"
	gs.is_indoor = true
	mm.refresh_now()
	_assert(not mm.visible, "MinimapHud otomatis tersembunyi di peta interior")

	# Kembali ke luar dan uji toggle
	gs.current_map = "res://maps/kgate.tscn"
	gs.is_indoor = false
	mm.refresh_now()
	_assert(mm.visible and mm.get_active_region_id() == &"kgate", "MinimapHud tampil kembali di luar (kgate)")

	var toggled_vals: Array[bool] = []
	var tog_cb: Callable = func(en: bool) -> void:
		toggled_vals.append(en)
	EventsBus.ref.minimap_toggled.connect(tog_cb)

	var r1: bool = gs.toggle_minimap()
	_assert(not r1 and not gs.show_minimap and not mm.visible, "toggle_minimap() menyembunyikan MinimapHud")
	var r2: bool = gs.toggle_minimap()
	_assert(r2 and gs.show_minimap and mm.visible, "toggle_minimap() kedua menampilkan kembali MinimapHud")
	_assert(toggled_vals.size() == 2 and toggled_vals[0] == false and toggled_vals[1] == true, "Sinyal minimap_toggled terpancar sesuai urutan")
	EventsBus.ref.minimap_toggled.disconnect(tog_cb)

	# Uji geser vertikal untuk QuestCard
	mm.set_vertical_offset(102.0)
	_assert(is_equal_approx(mm.offset_top, 102.0), "set_vertical_offset menggeser MinimapHud ke bawah saat QuestCard terbuka")
	mm.set_vertical_offset(24.0)
	_assert(is_equal_approx(mm.offset_top, 24.0), "set_vertical_offset(24) mengembalikan posisi MinimapHud")

	# Uji Save v4 roundtrip & migrasi v3 -> v4
	gs.show_minimap = false
	var saved: Dictionary = gs.to_dict()
	_assert(saved.has("show_minimap") and saved["show_minimap"] == false, "to_dict() menyimpan show_minimap = false")
	gs.reset()
	_assert(gs.show_minimap == true, "reset() mereset show_minimap ke true")
	gs.from_dict(saved)
	_assert(gs.show_minimap == false, "from_dict() memulihkan show_minimap = false")

	var sm: SaveManager = SaveService.ref
	_assert(sm != null, "SaveService tersedia untuk tes migrasi")
	if sm != null:
		var legacy_v3: Dictionary = {"version": 3, "state": {"hp": 100, "flags": {}}}
		var migrated: Dictionary = sm.migrate(legacy_v3)
		var mig_st: Dictionary = migrated.get("state", {}) as Dictionary
		_assert(int(migrated.get("version", 0)) == 4 and bool(mig_st.get("show_minimap", false)) == true, "Migrasi save v3->v4 mengisi default state.show_minimap = true")

	# Uji tombol MinimapBtn pada PauseMenu
	var pause_ps: PackedScene = ResourceLoader.load("res://ui/pause_menu.tscn") as PackedScene
	_assert(pause_ps != null, "pause_menu.tscn termuat")
	if pause_ps != null:
		var pm: PauseMenu = pause_ps.instantiate() as PauseMenu
		root.add_child(pm)
		await process_frame
		var mm_btn: Button = pm.find_child("MinimapBtn", true, false) as Button
		_assert(mm_btn != null, "PauseMenu membangun tombol MinimapBtn di AssistRow")
		if mm_btn != null:
			gs.show_minimap = true
			mm_btn.pressed.emit()
			_assert(not gs.show_minimap, "Menekan MinimapBtn di PauseMenu mematikan show_minimap")
			mm_btn.pressed.emit()
			_assert(gs.show_minimap, "Menekan MinimapBtn lagi mengaktifkan show_minimap")
		pm.queue_free()
		await process_frame

	mm.queue_free()
	await process_frame
	_sections += 1


# =========================================================================
# 3. PAPAN REKOR & PERINGKAT ARENA (ARENA CONTROLLER, MODAL, BOARD)
# =========================================================================
func _test_arena_records_and_board() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "Autoload siap untuk tes Arena")
	if gs == null or EventsBus.ref == null:
		return

	_assert(ArenaTrialController.rank_title_for(0, 0) == "Pendatang Baru", "Gelar 0 menang = Pendatang Baru")
	_assert(ArenaTrialController.rank_title_for(1, 1) == "Petarung Bawah", "Gelar 1 menang T1 = Petarung Bawah")
	_assert(ArenaTrialController.rank_title_for(2, 1) == "Juara Distrik", "Gelar 2 menang = Juara Distrik")
	_assert(ArenaTrialController.rank_title_for(1, 2) == "Juara Distrik", "Gelar T2 = Juara Distrik")
	_assert(ArenaTrialController.rank_title_for(3, 3) == "Jawara Lumina", "Gelar 3+ menang & T3 = Jawara Lumina")
	_assert(ArenaTrialController.format_best_time(0.0) == "—", "format_best_time(0) mengembalikan '—'")
	_assert(ArenaTrialController.format_best_time(14.25) == "14.3 dtk" or ArenaTrialController.format_best_time(14.25) == "14.2 dtk", "format_best_time memformat detik: %s" % ArenaTrialController.format_best_time(14.25))

	gs.reset()
	var host: Node2D = Node2D.new()
	var ys: Node2D = Node2D.new()
	ys.name = "YSorted"
	host.add_child(ys)
	var ctrl: ArenaTrialController = ArenaTrialController.new()
	host.add_child(ctrl)
	root.add_child(host)
	await process_frame

	# Simulasi kemenangan Tier 1 dalam 28.4 detik, lalu perbaikan rekor ke 19.2 detik, lalu waktu lebih lambat 35.0 detik
	ctrl._trial_tier = 1
	ctrl._trial_active = true
	ctrl._elapsed_sec = 28.4
	ctrl.call("_complete_trial")
	_assert(int(gs.get_flag(&"arena_wins", 0)) == 1, "arena_wins = 1 setelah menang pertama")
	_assert(int(gs.get_flag(&"arena_best_tier", 0)) == 1, "arena_best_tier = 1")
	_assert(is_equal_approx(float(gs.get_flag(&"arena_best_time_t1", 0.0)), 28.4), "arena_best_time_t1 tercatat 28.4 dtk")

	ctrl._trial_tier = 1
	ctrl._trial_active = true
	ctrl._elapsed_sec = 19.2
	ctrl.call("_complete_trial")
	_assert(is_equal_approx(float(gs.get_flag(&"arena_best_time_t1", 0.0)), 19.2), "arena_best_time_t1 diperbarui saat lebih cepat (19.2 dtk)")

	ctrl._trial_tier = 1
	ctrl._trial_active = true
	ctrl._elapsed_sec = 35.0
	ctrl.call("_complete_trial")
	_assert(is_equal_approx(float(gs.get_flag(&"arena_best_time_t1", 0.0)), 19.2), "arena_best_time_t1 tidak tertimpa waktu lebih lambat")

	ctrl._trial_tier = 3
	ctrl._trial_active = true
	ctrl._elapsed_sec = 41.5
	ctrl.call("_complete_trial")
	_assert(int(gs.get_flag(&"arena_best_tier", 0)) == 3, "arena_best_tier naik ke 3")
	_assert(is_equal_approx(float(gs.get_flag(&"arena_best_time_t3", 0.0)), 41.5), "arena_best_time_t3 tercatat 41.5 dtk")
	_assert(ArenaTrialController.rank_title_for(int(gs.get_flag(&"arena_wins", 0)), int(gs.get_flag(&"arena_best_tier", 0))) == "Jawara Lumina", "Gelar naik ke Jawara Lumina")

	host.queue_free()
	await process_frame

	# Uji QuestOfferModal menangani arena_board_requested dan start_arena_tier
	var qmodal: QuestOfferModal = QuestOfferModal.new()
	root.add_child(qmodal)
	await process_frame

	EventsBus.ref.arena_board_requested.emit()
	_assert(qmodal.is_open(), "QuestOfferModal terbuka saat arena_board_requested dipancarkan")
	_assert(qmodal.start_arena_tier(2), "start_arena_tier(2) mengembalikan true")
	_assert(int(gs.get_flag(&"arena_trial_pending", 0)) == 2, "arena_trial_pending diset ke 2")
	_assert(not qmodal.is_open(), "QuestOfferModal menutup setelah memilih tingkat Arena")
	qmodal.queue_free()
	await process_frame

	# Audit fisik ArenaRecordBoard di kbawah.tscn
	var kb_ps: PackedScene = ResourceLoader.load("res://maps/kbawah.tscn") as PackedScene
	_assert(kb_ps != null, "kbawah.tscn termuat untuk cek ArenaRecordBoard")
	if kb_ps != null:
		var chunk: Node2D = kb_ps.instantiate() as Node2D
		WorldEnvBinder.attach_to_region(chunk, &"kbawah")
		var kb_ys: Node = chunk.get_node_or_null("YSorted")
		var board: Node2D = kb_ys.get_node_or_null("ArenaRecordBoard") as Node2D if kb_ys != null else null
		_assert(board != null, "ArenaRecordBoard terpasang di kbawah.tscn")
		if board != null:
			var bpos: Vector2 = board.position
			var solids: Array[Rect2] = _collect_solid_rects_excluding(kb_ys, "ArenaRecordBoard")
			var hit_solid: bool = false
			for r: Rect2 in solids:
				if r.grow(2.0).has_point(bpos):
					hit_solid = true
					break
			_assert(not hit_solid, "ArenaRecordBoard @ %s tidak tumpang tindih dengan kolisi padat" % bpos)
			var min_portal: float = 9999.0
			for ch: Node in chunk.get_children():
				if ch is Portal:
					min_portal = minf(min_portal, bpos.distance_to((ch as Node2D).position))
			_assert(min_portal >= 40.0, "ArenaRecordBoard aman dari portal (%.1f px >= 40)" % min_portal)
			var env_area: WorldPropInteractable = board.get_node_or_null("EnvInteractable") as WorldPropInteractable
			_assert(env_area != null and env_area.env_kind == "arena_board", "ArenaRecordBoard memiliki EnvInteractable arena_board")
			if env_area != null:
				var board_fired: Array[bool] = [false]
				var bcb: Callable = func() -> void:
					board_fired[0] = true
				EventsBus.ref.arena_board_requested.connect(bcb)
				var res: StringName = env_area.trigger_env_action(null)
				EventsBus.ref.arena_board_requested.disconnect(bcb)
				_assert(res == &"arena_board_opened" and board_fired[0], "Interaksi ArenaRecordBoard memancarkan arena_board_requested")
		chunk.free()

	_sections += 1


# =========================================================================
# 4. SINERGI MEMANCING REGIONAL & RESEP IKAN KHUSUS
# =========================================================================
func _test_regional_fishing_and_cooking_synergy() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore siap untuk tes memancing & memasak")
	if gs == null:
		return

	_assert(CookingDatabase.MEALS.size() == 4, "CookingDatabase.MEALS tetap 4 resep dasar (zero regression)")
	_assert(CookingDatabase.REGIONAL_MEALS.size() >= 3, "CookingDatabase.REGIONAL_MEALS memiliki minimal 3 resep ikan khas")
	_assert(CookingDatabase.all_meals().size() >= 7, "CookingDatabase.all_meals() berisi minimal 7 resep total")
	_assert(CookingDatabase.unlocked_meals({}).size() == 4, "Tanpa tangkapan spesies, hanya 4 resep dasar yang terbuka")
	_assert(not CookingDatabase.get_meal(&"mirror_gourami_soup").is_empty(), "get_meal menemukan resep regional mirror_gourami_soup")

	gs.reset()
	gs.current_map = "res://maps/lake.tscn"
	var exp_before: int = gs.exp
	var spot: FishingSpot = FishingSpot.new()
	spot.position = Vector2(500.0, 500.0)
	root.add_child(spot)
	await process_frame

	spot.start_cast(null)
	var caught_qty: int = spot.resolve_reel_at(spot._sweet_center)
	_assert(caught_qty == 2, "Tarikan sempurna di sweet center memberi 2 ikan (got %d)" % caught_qty)
	var info: Dictionary = spot.get_last_catch_info()
	_assert(not info.is_empty() and bool(info.get("is_new", false)), "FishingSpot mencatat spesies baru dari AnglerDatabase: %s" % str(info))
	_assert(gs.caught_fish_species.size() == 1, "GameStateStore.caught_fish_species terisi 1 spesies")
	_assert(gs.exp >= exp_before + 10, "Tangkapan spesies baru memberi bonus +10 EXP (%d -> %d)" % [exp_before, gs.exp])

	var lake_unlocked: Array[Dictionary] = CookingDatabase.unlocked_meals(gs.caught_fish_species)
	var has_mirror_soup: bool = false
	for m: Dictionary in lake_unlocked:
		if (m["id"] as StringName) == &"mirror_gourami_soup":
			has_mirror_soup = true
	_assert(has_mirror_soup, "Menangkap ikan Danau Cermin membuka resep Sup Gurame Cermin")

	# Uji 2 resep regional lainnya via spesies sungai & rawa
	gs.record_species_catch(&"barbel_river", 34, 8)
	gs.record_species_catch(&"catfish_swamp", 46, 12)
	var all_unlocked: Array[Dictionary] = CookingDatabase.unlocked_meals(gs.caught_fish_species)
	_assert(all_unlocked.size() == 7, "Setelah menangkap spesies danau/sungai/rawa, seluruh 7 resep terbuka (%d)" % all_unlocked.size())

	# Verifikasi CookingMenu juga menerima resep regional
	var cmenu: CookingMenu = CookingMenu.new()
	root.add_child(cmenu)
	await process_frame
	EventsBus.ref.cooking_requested.emit("ui_cook_clinic_title")
	_assert(cmenu.visible, "CookingMenu terbuka dengan judul Klinik Timur")
	cmenu.call("_close")
	_assert(not cmenu.visible, "CookingMenu menutup dengan bersih")
	cmenu.queue_free()

	spot.queue_free()
	await process_frame
	_sections += 1


# =========================================================================
# 5. 3 INTERIOR BANGUNAN KUNCI KOTA LUMINA + PINTU DUA ARAH
# =========================================================================
func _test_city_key_interiors_and_doors() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "Autoload siap untuk tes interior kota")
	if gs == null or EventsBus.ref == null:
		return

	# Cek pasangan pintu dua arah
	var door_pairs: Array[Dictionary] = [
		{
			"ext_path": "res://maps/kgate.tscn",
			"ext_portal": "DoorGarrison",
			"ext_spawn": &"from_garrison",
			"int_path": "res://maps/interiors/garnisun_hall.tscn",
			"int_portal": "ToKGate",
			"int_spawn": &"default",
		},
		{
			"ext_path": "res://maps/kpermukiman.tscn",
			"ext_portal": "DoorBalaiDewan",
			"ext_spawn": &"from_balai_dewan",
			"int_path": "res://maps/interiors/balai_dewan.tscn",
			"int_portal": "ToKPermukiman",
			"int_spawn": &"default",
		},
		{
			"ext_path": "res://maps/kpermukiman.tscn",
			"ext_portal": "DoorClinic",
			"ext_spawn": &"from_clinic",
			"int_path": "res://maps/interiors/clinic_kitchen.tscn",
			"int_portal": "ToKPermukiman",
			"int_spawn": &"default",
		},
	]

	for dp: Dictionary in door_pairs:
		var ext_ps: PackedScene = ResourceLoader.load(str(dp["ext_path"])) as PackedScene
		var int_ps: PackedScene = ResourceLoader.load(str(dp["int_path"])) as PackedScene
		_assert(ext_ps != null and int_ps != null, "Peta pasangan termuat: %s <-> %s" % [dp["ext_path"], dp["int_path"]])
		if ext_ps == null or int_ps == null:
			continue
		var ext_node: Node2D = ext_ps.instantiate() as Node2D
		var int_node: Node2D = int_ps.instantiate() as Node2D

		var p_in: Portal = ext_node.get_node_or_null(str(dp["ext_portal"])) as Portal
		var p_out: Portal = int_node.get_node_or_null(str(dp["int_portal"])) as Portal
		_assert(p_in != null and p_in.target_map == str(dp["int_path"]) and p_in.target_spawn_id == (dp["int_spawn"] as StringName),
			"Portal masuk %s mengarah tepat ke %s (%s)" % [dp["ext_portal"], dp["int_path"], dp["int_spawn"]])
		_assert(p_out != null and p_out.target_map == str(dp["ext_path"]) and p_out.target_spawn_id == (dp["ext_spawn"] as StringName),
			"Portal keluar %s mengarah balik ke %s (%s)" % [dp["int_portal"], dp["ext_path"], dp["ext_spawn"]])

		var ext_has_sp: bool = false
		var ext_sp_parent: Node = ext_node.get_node_or_null("SpawnPoints")
		if ext_sp_parent != null:
			for sp_ch: Node in ext_sp_parent.get_children():
				if sp_ch is SpawnPoint and (sp_ch as SpawnPoint).spawn_id == (dp["ext_spawn"] as StringName):
					ext_has_sp = true
		_assert(ext_has_sp, "Peta luar %s memiliki SpawnPoint %s" % [dp["ext_path"], dp["ext_spawn"]])

		var int_has_sp: bool = false
		var int_sp_parent: Node = int_node.get_node_or_null("SpawnPoints")
		if int_sp_parent != null:
			for sp_ch: Node in int_sp_parent.get_children():
				if sp_ch is SpawnPoint and (sp_ch as SpawnPoint).spawn_id == (dp["int_spawn"] as StringName):
					int_has_sp = true
		_assert(int_has_sp, "Peta interior %s memiliki SpawnPoint %s" % [dp["int_path"], dp["int_spawn"]])
		_assert(bool(int_node.get_meta("is_indoor", false)), "Interior %s bertanda metadata is_indoor = true" % dp["int_path"])

		ext_node.free()
		int_node.free()

	# Cek isi & interaksi lore dinamis Balai Dewan Kota
	gs.reset()
	var captured_dlgs: Array[DialogueData] = []
	var dlg_cb: Callable = func(d: DialogueData) -> void:
		captured_dlgs.append(d)
	EventsBus.ref.dialogue_requested.connect(dlg_cb)

	var bd_ps: PackedScene = ResourceLoader.load("res://maps/interiors/balai_dewan.tscn") as PackedScene
	var bd_node: Node2D = bd_ps.instantiate() as Node2D
	root.add_child(bd_node)
	await process_frame
	var scribe: NpcActor = bd_node.get_node_or_null("YSorted/JuruTulisDewan") as NpcActor
	var bd_chest: ChestProp = bd_node.get_node_or_null("YSorted/CouncilChest") as ChestProp
	var ledger: WorldPropInteractable = bd_node.get_node_or_null("YSorted/EnvInteractable") as WorldPropInteractable
	_assert(scribe != null and scribe.dialogue != null, "Balai Dewan memiliki NPC JuruTulisDewan berdialog")
	_assert(bd_chest != null and bd_chest.chest_id == &"balai_dewan_c1", "Balai Dewan memiliki peti balai_dewan_c1")
	_assert(ledger != null and ledger.prop_id == "council_ledger", "Balai Dewan memiliki Berkas Pajak council_ledger")
	if ledger != null:
		captured_dlgs.clear()
		var r_pre: StringName = ledger.trigger_env_action(null)
		_assert(r_pre == &"clue_found" and bool(gs.get_flag(&"council_ledger_read", false)), "Interaksi pertama council_ledger mencatat flag & +10 EXP")
		_assert(captured_dlgs.size() == 1 and "\n".join(captured_dlgs[0].line_keys).contains("Selisih berat"), "council_ledger menampilkan teks sebelum mandat penyelidikan")
		gs.set_flag(&"clue_smuggle_dewan", true)
		captured_dlgs.clear()
		var r_post: StringName = ledger.trigger_env_action(null)
		_assert(r_post == &"clue_repeat", "Interaksi ulang council_ledger mengembalikan clue_repeat")
		_assert(captured_dlgs.size() == 1 and "\n".join(captured_dlgs[0].line_keys).contains("MANDAT PENYELIDIKAN RESMI"), "council_ledger bereaksi terhadap flag clue_smuggle_dewan")
	bd_node.queue_free()
	await process_frame

	# Cek isi & laporan dinamis Markas Garnisun
	var gh_ps: PackedScene = ResourceLoader.load("res://maps/interiors/garnisun_hall.tscn") as PackedScene
	var gh_node: Node2D = gh_ps.instantiate() as Node2D
	root.add_child(gh_node)
	await process_frame
	var sersan: NpcActor = gh_node.get_node_or_null("YSorted/SersanBima") as NpcActor
	var gh_chest: ChestProp = gh_node.get_node_or_null("YSorted/GarnisunChest") as ChestProp
	var gh_bed: BedInteractable = gh_node.get_node_or_null("RestBed") as BedInteractable
	var tactics: WorldPropInteractable = gh_node.get_node_or_null("YSorted/EnvInteractable") as WorldPropInteractable
	_assert(sersan != null and sersan.dialogue != null, "Markas Garnisun memiliki NPC SersanBima berdialog")
	_assert(gh_chest != null and gh_chest.chest_id == &"garnisun_c1", "Markas Garnisun memiliki peti garnisun_c1")
	_assert(gh_bed != null, "Markas Garnisun memiliki ranjang istirahat RestBed")
	_assert(tactics != null and tactics.prop_id == "garrison_tactics", "Markas Garnisun memiliki Peta Patroli garrison_tactics")
	if tactics != null:
		captured_dlgs.clear()
		tactics.trigger_env_action(null)
		var txt_before: String = "\n".join(captured_dlgs[0].line_keys) if captured_dlgs.size() > 0 else ""
		_assert(txt_before.contains("BAHAYA (Morgath)") and txt_before.contains("BADAI (Naga Es Kryos)"), "Peta Patroli Garnisun melaporkan bahaya sebelum bos dikalahkan")
		gs.set_flag(&"boss_slaver_captain", true)
		gs.set_flag(&"boss_golemk", true)
		gs.set_flag(&"boss_witch", true)
		gs.set_flag(&"boss_kryos", true)
		captured_dlgs.clear()
		tactics.trigger_env_action(null)
		var txt_after: String = "\n".join(captured_dlgs[0].line_keys) if captured_dlgs.size() > 0 else ""
		_assert(txt_after.contains("Rawa Senja: AMAN") and txt_after.contains("Puncak Beku: TENANG"), "Peta Patroli Garnisun berubah menjadi AMAN/TENANG setelah bos dikalahkan")
	gh_node.queue_free()
	await process_frame

	EventsBus.ref.dialogue_requested.disconnect(dlg_cb)

	# Cek isi Klinik Timur & Dapur Herbal
	var ck_ps: PackedScene = ResourceLoader.load("res://maps/interiors/clinic_kitchen.tscn") as PackedScene
	var ck_node: Node2D = ck_ps.instantiate() as Node2D
	root.add_child(ck_node)
	await process_frame
	var nurse: NpcActor = ck_node.get_node_or_null("YSorted/PerawatSari") as NpcActor
	var ck_chest: ChestProp = ck_node.get_node_or_null("YSorted/ClinicChest") as ChestProp
	var ck_bed: BedInteractable = ck_node.get_node_or_null("RestBed") as BedInteractable
	var ck_cook: CookingSpot = ck_node.get_node_or_null("YSorted/ClinicCookingSpot") as CookingSpot
	_assert(nurse != null and nurse.dialogue != null, "Klinik Timur memiliki NPC PerawatSari berdialog")
	_assert(ck_chest != null and ck_chest.chest_id == &"clinic_c1", "Klinik Timur memiliki peti clinic_c1")
	_assert(ck_bed != null, "Klinik Timur memiliki ranjang pemulihan RestBed")
	_assert(ck_cook != null and ck_cook.station_title_key == "ui_cook_clinic_title", "Klinik Timur memiliki tungku masak ClinicCookingSpot")
	ck_node.queue_free()
	await process_frame

	# Cek DebugMenu memuat 3 interior baru
	var dbg_paths: Array[String] = []
	for item: Array in DebugMenu.EXTRA_MAPS:
		dbg_paths.append(str(item[1]))
	_assert(dbg_paths.has("res://maps/interiors/balai_dewan.tscn"), "DebugMenu memuat Balai Dewan")
	_assert(dbg_paths.has("res://maps/interiors/garnisun_hall.tscn"), "DebugMenu memuat Markas Garnisun")
	_assert(dbg_paths.has("res://maps/interiors/clinic_kitchen.tscn"), "DebugMenu memuat Klinik Timur & Dapur")

	_sections += 1

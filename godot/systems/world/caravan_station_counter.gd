class_name CaravanStationCounter
extends Interactable
## Loket interaktif Pos Kafilah & Stasiun Angkutan di Gerbang Kota (`kgate`) dan pos wilayah lain.
## Terhubung langsung ke CaravanModal untuk perjalanan & barter kafilah, dengan fallback dialog info
## plus ringkasan langsung jaringan transportasi bila CaravanModal belum tersedia.

const BASE_PROMPT: String = "[E] Buka Pos & Barter Kafilah"
const DISRUPT_CACHE_TTL_USEC: int = 250000

const FLEET_CORRIDOR_REGIONS: Dictionary = {
	&"kafilah_poros_barat": [&"village", &"lake", &"road", &"kgate", &"kpasar"],
	&"kafilah_lumbung_barat": [&"desa_pertanian", &"village", &"road", &"kgate", &"kpasar"],
	&"kafilah_kebun_rempah": [&"desa_rempah", &"village", &"road", &"kgate", &"kpasar"],
	&"kafilah_timur_mahesa": [&"desa_pesisir", &"swamp", &"desa_ternak", &"meadow", &"ibu_kota"],
	&"kafilah_kerajaan": [&"kbawah", &"kpasar", &"kgate", &"ibu_kota"],
	&"tongkang_sungai_senja": [&"lake", &"river", &"swamp", &"village", &"road", &"desa_pesisir"],
	&"perahu_teluk_pesisir": [&"desa_pesisir", &"swamp", &"road"],
}

var _cached_region_id: StringName = &""
var _cached_disrupted: bool = false
var _cached_disrupted_usec: int = -1000000
var _cached_disrupted_rid: StringName = &""
var _cached_disrupted_day: int = -1
var _cached_disrupted_tsim_id: int = 0


func _ready() -> void:
	super._ready()
	dynamic_prompt = BASE_PROMPT
	_cached_region_id = _resolve_region_id()
	invalidate_prompt_cache()
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _exit_tree() -> void:
	_cached_region_id = &""
	invalidate_prompt_cache()
	if interacted.is_connected(_on_interacted):
		interacted.disconnect(_on_interacted)


func invalidate_prompt_cache() -> void:
	_cached_disrupted_usec = -1000000
	_cached_disrupted_rid = &""
	_cached_disrupted_day = -1
	_cached_disrupted_tsim_id = 0


func _get_cached_or_resolved_region_id() -> StringName:
	if _cached_region_id != &"":
		return _cached_region_id
	var resolved: StringName = _resolve_region_id()
	if is_inside_tree():
		_cached_region_id = resolved
	return resolved


static func _is_story_blocking_interaction() -> bool:
	return StoryManager.ref != null and (StoryManager.ref.is_in_cutscene() or StoryManager.ref.is_controlling_camera())


static func _has_disrupted_corridor_fleet(gs: GameStateStore, region_id: StringName) -> bool:
	if gs == null or gs.transport_sim == null or region_id == &"":
		return false
	var tsim: WorldTransportSim = gs.transport_sim
	for fid: StringName in WorldTransportSim.FLEET_ORDER:
		if tsim.get_fleet_status(fid) != &"disrupted":
			continue
		var def: Dictionary = WorldTransportSim.FLEET_DEFS.get(fid, {}) as Dictionary
		if _fleet_def_connects_to_region(def, region_id):
			return true
	return false


static func _fleet_def_connects_to_region(def: Dictionary, region_id: StringName) -> bool:
	if def.is_empty() or region_id == &"":
		return false
	var canon_reg: StringName = WorldTransportSim.REGION_ALIAS_TO_CANONICAL.get(region_id, region_id) as StringName
	var fid: StringName = StringName(str(def.get("id", &"")))
	var orig: StringName = StringName(str(def.get("origin", &"")))
	var dst: StringName = StringName(str(def.get("dest", &"")))
	if orig == canon_reg or dst == canon_reg:
		return true
	if fid != &"" and FLEET_CORRIDOR_REGIONS.has(fid):
		var corr: Array = FLEET_CORRIDOR_REGIONS[fid] as Array
		for c_v: Variant in corr:
			if (c_v as StringName) == canon_reg:
				return true
	var stops_v: Variant = def.get("stops", [])
	if stops_v is Array:
		for s_v: Variant in (stops_v as Array):
			var sid: StringName = StringName(str(s_v))
			if sid == canon_reg:
				return true
			var feeder_stop: Dictionary = CaravanDatabase.feeder_route_for(sid)
			if not feeder_stop.is_empty() and (feeder_stop.get("hub_stop_id", &"") as StringName) == canon_reg:
				return true
	# Koridor air-sungai & kafilah transit eksplisit bila def dipanggil tanpa field "id"
	var is_river_barge: bool = fid == &"tongkang_sungai_senja" or (orig == &"lake" and dst == &"swamp")
	if is_river_barge and canon_reg in [&"lake", &"river", &"swamp", &"village", &"road", &"desa_pesisir"]:
		return true
	var is_bay_boat: bool = fid == &"perahu_teluk_pesisir" or (orig == &"desa_pesisir" and dst == &"swamp")
	if is_bay_boat and canon_reg in [&"desa_pesisir", &"swamp", &"road"]:
		return true
	var feeder_orig: Dictionary = CaravanDatabase.feeder_route_for(orig)
	if not feeder_orig.is_empty() and (feeder_orig.get("hub_stop_id", &"") as StringName) == canon_reg:
		return true
	var feeder_dst: Dictionary = CaravanDatabase.feeder_route_for(dst)
	if not feeder_dst.is_empty() and (feeder_dst.get("hub_stop_id", &"") as StringName) == canon_reg:
		return true
	return false


func get_prompt_text() -> String:
	var base: String = dynamic_prompt if not dynamic_prompt.is_empty() else BASE_PROMPT
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return base
	var rid: StringName = _get_cached_or_resolved_region_id()
	var now_usec: int = Time.get_ticks_usec()
	var tsim_id: int = gs.transport_sim.get_instance_id() if gs.transport_sim != null else 0
	if (
		_cached_disrupted_rid != rid
		or _cached_disrupted_day != gs.world_day
		or _cached_disrupted_tsim_id != tsim_id
		or (now_usec - _cached_disrupted_usec) >= DISRUPT_CACHE_TTL_USEC
	):
		_cached_disrupted = _has_disrupted_corridor_fleet(gs, rid)
		_cached_disrupted_usec = now_usec
		_cached_disrupted_rid = rid
		_cached_disrupted_day = gs.world_day
		_cached_disrupted_tsim_id = tsim_id
	var has_disrupted: bool = _cached_disrupted
	var is_mkt: bool = gs.is_market_day()
	if has_disrupted and is_mkt:
		return "%s (Hari Pasar -50%%) (Kawal Jalur!)" % base
	if has_disrupted:
		return "%s (Kawal Jalur!)" % base
	if is_mkt:
		return "%s (Hari Pasar -50%%)" % base
	return base


func get_route_summary() -> String:
	return CaravanDatabase.route_specialty(_get_cached_or_resolved_region_id())


func _resolve_region_id() -> StringName:
	var cur: Node = get_parent()
	while cur != null:
		if cur.has_meta("region_id"):
			var rid: StringName = StringName(str(cur.get_meta("region_id", "")))
			if rid != &"":
				return rid
		if cur is Node2D and cur.scene_file_path.begins_with("res://maps/"):
			var map_rid: StringName = WorldLayout.id_from_path(cur.scene_file_path)
			if WorldLayout.is_benua_id(map_rid):
				return map_rid
		cur = cur.get_parent()
	if is_inside_tree():
		var by_pos: StringName = WorldLayout.region_at(global_position)
		if by_pos != &"":
			return by_pos if not CaravanDatabase.get_stop(by_pos).is_empty() else _nearest_stop_id(global_position)
		if global_position.length_squared() > 256.0 * 256.0:
			return _nearest_stop_id(global_position)
	if GameStateStore.ref != null:
		var by_map: StringName = WorldLayout.id_from_path(GameStateStore.ref.current_map)
		if by_map != &"" and not CaravanDatabase.get_stop(by_map).is_empty():
			return by_map
	if is_inside_tree() and global_position != Vector2.ZERO:
		var near_id: StringName = _nearest_stop_id(global_position)
		if near_id != &"" and global_position.length_squared() > 256.0 * 256.0:
			return near_id
	return &"kgate"


static func _nearest_stop_id(world_pos: Vector2) -> StringName:
	var best_id: StringName = &"kgate"
	var best_d2: float = INF
	for st: Dictionary in CaravanDatabase.STOPS:
		var sid: StringName = st.get("id", &"") as StringName
		if sid == &"" or not WorldLayout.REGIONS.has(sid):
			continue
		var reg: Dictionary = WorldLayout.get_region(sid)
		var rect: Rect2i = reg.get("rect", Rect2i()) as Rect2i
		var spawn_local: Vector2 = reg.get("spawn_default", Vector2(rect.size) * 0.5) as Vector2
		var stop_world: Vector2 = Vector2(rect.position) + spawn_local
		var d2: float = world_pos.distance_squared_to(stop_world)
		if d2 < best_d2:
			best_d2 = d2
			best_id = sid
	return best_id


func _stop_short_name(stop_id: StringName) -> String:
	match stop_id:
		&"village":
			return "Alun-Alun Desa Lumina"
		&"desa_pertanian":
			return "Lumbung Barat Desa Pertanian"
		&"desa_rempah":
			return "Kebun Berundak Desa Rempah"
		&"desa_ternak":
			return "Pos Kandang Desa Ternak"
		&"desa_pesisir":
			return "Dermaga Teluk Desa Pesisir"
		&"meadow":
			return "Simpang Padang Angin"
		&"road":
			return "Persinggahan Jalan Raya Lama"
		&"kpasar":
			return "Alun-Alun Distrik Pasar"
		&"ibu_kota":
			return "Alun-Alun Ibu Kota Kerajaan"
		_:
			return "Gerbang Kota Lumina"


## Satu kabar dagang cabang Okta-Quest (18 flag) untuk loket pos kafilah, dipilih bergilir per hari agar dialog tetap ringkas.
## Kosong saat 0 flag aktif atau gs null sehingga dialog baseline 100% identik.
static func branch_station_line(stop_id: StringName, gs: GameStateStore) -> String:
	if gs == null or gs.flags.is_empty():
		return ""
	var candidates: Array[String] = []
	for flag_key: String in CaravanTradeDatabase.BRANCH_BULLETIN_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var entry: Dictionary = CaravanTradeDatabase.BRANCH_TRADE_BULLETINS.get(flag_key, {}) as Dictionary
		var regions: Dictionary = entry.get("regions", {}) as Dictionary
		var line: String = str(regions.get(stop_id, entry.get("default", "")))
		if not line.is_empty():
			candidates.append(line.replace("\u2013", "-").replace("\u2014", "-"))
	if candidates.is_empty():
		return ""
	return "Kabar Dagang: %s" % candidates[posmod(maxi(1, gs.world_day) - 1, candidates.size())]


func _on_interacted(_by: Node) -> void:
	invalidate_prompt_cache()
	if _is_story_blocking_interaction():
		return
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return
	if CaravanModal.ref != null and CaravanModal.ref.is_open():
		return
	var gs: GameStateStore = GameStateStore.ref
	var rid: StringName = _get_cached_or_resolved_region_id()
	var stop_id: StringName = rid if not CaravanDatabase.get_stop(rid).is_empty() else (_nearest_stop_id(global_position) if is_inside_tree() and global_position.length_squared() > 256.0 * 256.0 else &"kgate")
	var stop_label: String = _stop_short_name(stop_id)

	if CaravanModal.ref != null:
		var station_title: String = "Loket Pos Kafilah - %s" % stop_label
		if not _is_story_blocking_interaction() and AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_sfx_id(&"ui_open")
		if CaravanModal.ref.has_method(&"open_for_origin"):
			CaravanModal.ref.call(&"open_for_origin", stop_id, station_title)
		elif EventsBus.ref != null:
			EventsBus.ref.caravan_requested.emit(stop_id, station_title)
		else:
			CaravanModal.ref.call(&"_on_caravan_requested", stop_id, station_title)
		return

	if EventsBus.ref == null:
		return
	var specialty: String = CaravanDatabase.route_specialty(stop_id)
	if specialty.is_empty():
		specialty = CaravanDatabase.route_specialty(&"kgate")

	var hour: float = fposmod(gs.world_hour, 24.0) if gs != null else 9.0
	var is_mkt: bool = gs != null and gs.is_market_day()
	var is_night: bool = hour >= 19.0 or hour < 5.5

	var line_1: String = ""
	if is_mkt:
		line_1 = "Jadwal Hari Pasar (%s): kereta muatan lima desa melintas sejak fajar dan tarif perjalanan kafilah dipotong setengah. %s" % [stop_label, specialty]
	elif is_night:
		line_1 = "Catatan Malam (%s): kereta logistik terakhir dari Jalan Raya Lama sudah merapat dan kuda beban beristirahat di bilik kandang timur. %s" % [stop_label, specialty]
	else:
		line_1 = "Jadwal Pos %s: kereta logistik ke Distrik Pasar bertolak pukul 08.00 dan 14.00. %s" % [stop_label, specialty]

	var ternak: Dictionary = CaravanDatabase.feeder_route_for(&"desa_ternak")
	var petani: Dictionary = CaravanDatabase.feeder_route_for(&"desa_pertanian")
	var rempah: Dictionary = CaravanDatabase.feeder_route_for(&"desa_rempah")
	var pesisir: Dictionary = CaravanDatabase.feeder_route_for(&"desa_pesisir")
	var line_2: String = (
		"Jaringan 5 Desa: rombongan kuda angkut %s dari Desa Ternak rutin beriringan dengan gandum Desa Pertanian (%s), herba Desa Rempah (%s), kayu Desa Lumina, dan ikan asap Desa Pesisir (%s)."
		% [
			str(ternak.get("steward", "Juragan Mahesa")),
			str(petani.get("steward", "Bu Prapti")),
			str(rempah.get("steward", "Nimas")),
			str(pesisir.get("steward", "Nahkoda Pandu")),
		]
	)

	var line_3: String = ""
	if gs != null and gs.story_stage >= 17:
		line_3 = "Catatan Buku Gerbang: beberapa peti tertutup dari jalur timur Juragan Mahesa belakangan melintas cepat memakai surat izin khusus, sementara bangku beranda tetap terbuka untuk kusir dan pengelana."
	else:
		var visited: Array[String] = gs.visited_maps if gs != null else []
		var stops_info: Array[Dictionary] = CaravanDatabase.stops_for(stop_id, visited, false, is_mkt)
		var unlocked_cnt: int = 0
		for entry: Dictionary in stops_info:
			if bool(entry.get("unlocked", false)):
				unlocked_cnt += 1
		line_3 = "Rambu Pelintas: %d dari %d pos kafilah utama sudah tercatat terbuka di petamu. Bangku tunggu di beranda terbuka untuk kusir maupun pengelana yang hendak beristirahat." % [unlocked_cnt, stops_info.size()]

	var lines: PackedStringArray = PackedStringArray([line_1, line_2, line_3])
	var branch_line: String = branch_station_line(stop_id, gs)
	if not branch_line.is_empty():
		lines.append(branch_line)
	if gs != null:
		var tsim_v: Variant = gs.get(&"transport_sim")
		if tsim_v != null and tsim_v is Object and (tsim_v as Object).has_method(&"get_summary_line_for_region"):
			var live_line: String = str((tsim_v as Object).call(&"get_summary_line_for_region", stop_id)).strip_edges()
			if not live_line.is_empty():
				lines.append(live_line)

	var dlg: DialogueData = DialogueData.new()
	dlg.id = &"caravan_station_counter"
	dlg.speaker_key = "Loket Pos Kafilah - %s" % stop_label
	dlg.line_keys = lines
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	if not _is_story_blocking_interaction() and AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"ui_open")
	EventsBus.ref.dialogue_requested.emit(dlg)

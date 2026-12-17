class_name CaravanDatabase
extends RefCounted
## Katalog 10 Pos Utama Jasa Kereta Kafilah Benua Lumina (Fast Travel In-World) beserta
## 4 jalur cabang komoditas desa penghubung (Desa Pertanian, Desa Rempah, Desa Ternak, Desa Pesisir).
## Hanya pos yang wilayahnya sudah pernah dikunjungi pemain (`visited_maps`) yang terbuka,
## menjaga rasa penemuan awal sekaligus memangkas waktu tempuh perjalanan ulang.

const STOPS: Array[Dictionary] = [
	{
		"id": &"village",
		"name_key": "map_village",
		"subtitle": "Pos Alun-alun Desa Lumina (Kayu, Madu & Jalur Barat)",
		"path": "res://maps/village.tscn",
		"spawn_id": &"default",
		"base_fare": 10,
		"specialty": "Kayu hutan selatan, madu, dan hasil kebun Desa Lumina; terhubung langsung ke gerobak gandum Desa Pertanian dan herba Desa Rempah.",
	},
	{
		"id": &"meadow",
		"name_key": "map_meadow",
		"subtitle": "Simpang Kincir - Padang Angin (Gandum & Jalur Timur)",
		"path": "res://maps/meadow.tscn",
		"spawn_id": &"default",
		"base_fare": 15,
		"specialty": "Gandum penggilingan Pak Joko di Padang Angin, persinggahan gerobak susu dan wol Juragan Mahesa dari Desa Ternak menuju barat.",
	},
	{
		"id": &"road",
		"name_key": "map_road",
		"subtitle": "Pos Persinggahan Jalan Raya Lama (Simpul Lima Desa)",
		"path": "res://maps/road.tscn",
		"spawn_id": &"default",
		"base_fare": 15,
		"specialty": "Titik temu kafilah gandum Desa Pertanian, herba Desa Rempah, ternak Desa Ternak, serta ikan asap dan garam dari Desa Pesisir.",
	},
	{
		"id": &"kgate",
		"name_key": "map_kgate",
		"subtitle": "Gerbang Seribu Lentera - Kota Lumina (Pos Garnisun & Balai)",
		"path": "res://maps/kgate.tscn",
		"spawn_id": &"default",
		"base_fare": 20,
		"specialty": "Pos pemeriksaan muatan Kapten Bratasena dan perbekalan Balai Pemburu Tapak Senja sebelum masuk ke distrik niaga kota.",
	},
	{
		"id": &"kpasar",
		"name_key": "map_kpasar",
		"subtitle": "Alun-alun Distrik Pasar Kota (Perkakas & Serikat Dagang)",
		"path": "res://maps/kpasar.tscn",
		"spawn_id": &"default",
		"base_fare": 25,
		"specialty": "Pusat bongkar muat perkakas besi Kota Lumina, gudang Serikat Dagang Saudagar Prawira, dan Balai Lelang Bastian.",
	},
	{
		"id": &"desa_pertanian",
		"name_key": "map_desa_pertanian",
		"subtitle": "Lumbung Barat Desa Pertanian (Gandum & Sayur)",
		"path": "res://maps/desa_pertanian.tscn",
		"spawn_id": &"default",
		"base_fare": 15,
		"specialty": "Tujuh ladang gandum dan lumbung utama Bu Prapti di sisi barat benua.",
	},
	{
		"id": &"desa_rempah",
		"name_key": "map_desa_rempah",
		"subtitle": "Kebun Berundak Desa Rempah (Herba & Ramuan)",
		"path": "res://maps/desa_rempah.tscn",
		"spawn_id": &"default",
		"base_fare": 15,
		"specialty": "Kebun herba dan rak pengering rempah Nimas yang memasok desa dan Akademi Cahaya.",
	},
	{
		"id": &"desa_ternak",
		"name_key": "map_desa_ternak",
		"subtitle": "Pos Kandang Desa Ternak (Wol, Susu & Kuda Beban)",
		"path": "res://maps/desa_ternak.tscn",
		"spawn_id": &"default",
		"base_fare": 22,
		"specialty": "Kandang timur dan armada kuda beban Juragan Mahesa yang menghubungkan Ibu Kota dengan pesisir.",
	},
	{
		"id": &"desa_pesisir",
		"name_key": "map_desa_pesisir",
		"subtitle": "Dermaga Teluk Desa Pesisir (Garam & Ikan Asap)",
		"path": "res://maps/desa_pesisir.tscn",
		"spawn_id": &"default",
		"base_fare": 24,
		"specialty": "Pelabuhan nelayan Nahkoda Pandu, penghasil utama garam teluk dan kakap asap benua.",
	},
	{
		"id": &"ibu_kota",
		"name_key": "map_ibu_kota",
		"subtitle": "Alun-alun Ibu Kota Kerajaan (Istana & Perbendaharaan)",
		"path": "res://maps/ibu_kota.tscn",
		"spawn_id": &"default",
		"base_fare": 30,
		"specialty": "Pusat pemerintahan Kerajaan Lumina, gudang utama logistik timur, dan perbendaharaan Bendahara Dananjaya.",
	},
]

## Jalur cabang komoditas 4 desa luar yang memasok lima pos kafilah utama Benua Lumina.
const VILLAGE_FEEDER_ROUTES: Array[Dictionary] = [
	{
		"region_id": &"desa_pertanian",
		"hub_stop_id": &"village",
		"steward": "Bu Prapti",
		"commodity": "Gandum & Hasil Ladang Lumbung Barat",
		"route_note": "Gerobak gandum tujuh ladang Desa Pertanian berangkat tiap fajar melewati jalur barat menuju Penggilingan dan Pasar Lumina.",
	},
	{
		"region_id": &"desa_rempah",
		"hub_stop_id": &"road",
		"steward": "Nimas",
		"commodity": "Herba, Rempah & Sari Lumut Sehat",
		"route_note": "Pikulan herba kering dan botol ramuan Desa Rempah menyusuri lereng menuju Jalan Raya Lama, kios Bu Sari, dan Akademi Cahaya.",
	},
	{
		"region_id": &"desa_ternak",
		"hub_stop_id": &"meadow",
		"steward": "Juragan Mahesa",
		"commodity": "Susu, Wol & Kuda Angkut Kafilah Timur",
		"route_note": "Kafilah kuda beban Desa Ternak membawa susu, wol hangat, dan kulit pelana melintasi Padang Angin menuju Gerbang Kota.",
	},
	{
		"region_id": &"desa_pesisir",
		"hub_stop_id": &"road",
		"steward": "Nahkoda Pandu",
		"commodity": "Ikan Asap & Garam Pesisir Teluk",
		"route_note": "Keranjang kakap asap dan karung garam laut dari dermaga Desa Pesisir diangkut ke utara untuk memasok Pasar Lumina dan kandang Desa Ternak.",
	},
]


static func get_stop(stop_id: StringName) -> Dictionary:
	for st: Dictionary in STOPS:
		if (st["id"] as StringName) == stop_id:
			return st
	return {}


static func route_specialty(stop_id: StringName) -> String:
	var st: Dictionary = get_stop(stop_id)
	if not st.is_empty():
		return str(st.get("specialty", ""))
	var feeder: Dictionary = feeder_route_for(stop_id)
	if not feeder.is_empty():
		return str(feeder.get("route_note", ""))
	return ""


static func feeder_route_for(region_id: StringName) -> Dictionary:
	for fr: Dictionary in VILLAGE_FEEDER_ROUTES:
		if (fr["region_id"] as StringName) == region_id:
			return fr
	return {}


static func _is_prolog_active(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	if StoryManager.ref != null and gs == GameStateStore.ref and StoryManager.ref.is_prolog_tutorial_active():
		return true
	if gs.story_stage == 0 and bool(gs.flags.get("prolog_started", false)):
		return true
	if gs.story_stage == 1:
		return true
	if gs.story_stage == 2 and int(gs.flags.get("prolog_step", 0)) <= 3:
		return true
	return false


static func _is_arena_trial_active() -> bool:
	if ArenaTrialController.ref != null and is_instance_valid(ArenaTrialController.ref) and ArenaTrialController.ref.is_trial_active():
		return true
	if SceneService.ref != null:
		var cur_map: Node = SceneService.ref.get_current_map()
		if cur_map != null:
			var ctrl: ArenaTrialController = cur_map.get_node_or_null(^"ArenaTrialController") as ArenaTrialController
			if ctrl != null and ctrl.is_trial_active():
				return true
	return false


static func is_caravan_service_available(gs: GameStateStore = GameStateStore.ref) -> bool:
	if _is_arena_trial_active():
		return false
	if gs == null:
		return true
	if _is_prolog_active(gs):
		return false
	if gs.story_stage == 7:
		return false
	if gs.story_stage == 8 and not bool(gs.flags.get("mila_buried", false)):
		return false
	return true


static func caravan_unavailable_reason(gs: GameStateStore = GameStateStore.ref) -> String:
	if is_caravan_service_available(gs):
		return ""
	if _is_arena_trial_active():
		return "Selesaikan ronde Gelanggang terlebih dahulu."
	if gs != null and gs.story_stage == 7:
		return "Jalur kafilah ditutup sementara selama Desa Lumina diserbu penjarah!"
	if gs != null and gs.story_stage == 8 and not bool(gs.flags.get("mila_buried", false)):
		return "Makamkan Mila terlebih dahulu di bawah pohon timur laut desa sebelum bepergian."
	return "Layanan kereta kafilah belum beroperasi sebelum kamu tiba di Desa Lumina."


static func _resolve_active_region(gs: GameStateStore, origin_id: StringName = &"") -> StringName:
	if origin_id != &"":
		return origin_id
	if SceneService.ref != null and SceneService.ref.get_benua_world() != null:
		var pl: Node2D = SceneService.ref.get_current_player()
		if pl != null and is_instance_valid(pl):
			var at_rid: StringName = WorldLayout.region_at(pl.global_position)
			if at_rid != &"":
				return at_rid
	if gs != null and not gs.current_map.is_empty():
		return WorldLayout.id_from_path(gs.current_map)
	return &""


static func is_stop_unlocked(
	stop_id: StringName,
	visited_maps: Array[String],
	gs: GameStateStore = GameStateStore.ref,
	origin_id: StringName = &""
) -> bool:
	var st: Dictionary = get_stop(stop_id)
	if st.is_empty():
		return false
	if not is_caravan_service_available(gs):
		var active_rid: StringName = _resolve_active_region(gs, origin_id)
		if active_rid == &"" or stop_id != active_rid:
			return false
	if stop_id == &"village":
		return true
	var p: String = str(st.get("path", ""))
	return visited_maps.has(p)


static func compute_fare(from_id: StringName, to_id: StringName, relaxed_mode: bool = false, is_market_day: bool = false) -> int:
	if from_id == to_id or relaxed_mode:
		return 0
	var dest: Dictionary = get_stop(to_id)
	var normal_fare: int = 15
	if not dest.is_empty():
		var base_cost: int = int(dest.get("base_fare", 15))
		var is_city_hop: bool = from_id in [&"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah"] and to_id in [&"kgate", &"kpasar"]
		normal_fare = 8 if is_city_hop else base_cost
	if is_market_day and normal_fare > 0:
		return maxi(5, int(floor(float(normal_fare) * 0.5)))
	return normal_fare


static func stops_for(
	origin_id: StringName,
	visited_maps: Array[String],
	relaxed_mode: bool = false,
	is_market_day: bool = false,
	gs: GameStateStore = GameStateStore.ref
) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for st: Dictionary in STOPS:
		var sid: StringName = st["id"] as StringName
		out.append({
			"stop": st,
			"id": sid,
			"is_current": sid == origin_id,
			"unlocked": is_stop_unlocked(sid, visited_maps, gs, origin_id),
			"fare": compute_fare(origin_id, sid, relaxed_mode, is_market_day),
		})
	return out

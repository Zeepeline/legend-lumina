class_name CaravanDatabase
extends RefCounted
## Katalog 5 Pos Persinggahan Jasa Kereta Kafilah Benua Lumina (Fast Travel In-World).
## Hanya pos yang wilayahnya sudah pernah dikunjungi pemain (`visited_maps`) yang terbuka,
## menjaga rasa penemuan awal sekaligus memangkas waktu tempuh perjalanan ulang.

const STOPS: Array[Dictionary] = [
	{
		"id": &"village",
		"name_key": "map_village",
		"subtitle": "Pos Alun-alun Desa Lumina",
		"path": "res://maps/village.tscn",
		"spawn_id": &"default",
		"base_fare": 10,
	},
	{
		"id": &"meadow",
		"name_key": "map_meadow",
		"subtitle": "Simpang Desa Kincir — Padang Angin",
		"path": "res://maps/meadow.tscn",
		"spawn_id": &"default",
		"base_fare": 15,
	},
	{
		"id": &"road",
		"name_key": "map_road",
		"subtitle": "Pos Persinggahan Jalan Raya Lama",
		"path": "res://maps/road.tscn",
		"spawn_id": &"default",
		"base_fare": 15,
	},
	{
		"id": &"kgate",
		"name_key": "map_kgate",
		"subtitle": "Gerbang Seribu Lentera — Kota Lumina",
		"path": "res://maps/kgate.tscn",
		"spawn_id": &"default",
		"base_fare": 20,
	},
	{
		"id": &"kpasar",
		"name_key": "map_kpasar",
		"subtitle": "Alun-alun Distrik Pasar Kota",
		"path": "res://maps/kpasar.tscn",
		"spawn_id": &"default",
		"base_fare": 25,
	},
]


static func get_stop(stop_id: StringName) -> Dictionary:
	for st: Dictionary in STOPS:
		if (st["id"] as StringName) == stop_id:
			return st
	return {}


static func is_stop_unlocked(stop_id: StringName, visited_maps: Array[String]) -> bool:
	var st: Dictionary = get_stop(stop_id)
	if st.is_empty():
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


static func stops_for(origin_id: StringName, visited_maps: Array[String], relaxed_mode: bool = false, is_market_day: bool = false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for st: Dictionary in STOPS:
		var sid: StringName = st["id"] as StringName
		out.append({
			"stop": st,
			"id": sid,
			"is_current": sid == origin_id,
			"unlocked": is_stop_unlocked(sid, visited_maps),
			"fare": compute_fare(origin_id, sid, relaxed_mode, is_market_day),
		})
	return out

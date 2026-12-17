class_name NpcLife
extends RefCounted
## Kebutuhan NPC (ala Sims ringan) + pemesanan tempat di benda aktif bersama semua NPC.
## Nilai kebutuhan = tingkat "butuh" 0..1 (1 = sangat lapar/capek/kesepian/bosan); naik per jam game,
## turun saat NPC melakukan aktivitas di benda yang memenuhinya.

const NEEDS: Array[String] = ["hunger", "energy", "social", "fun"]
const RISE_PER_HOUR: Dictionary = {"hunger": 0.07, "energy": 0.05, "social": 0.10, "fun": 0.09}
## Kebutuhan sosial hanya terpenuhi penuh bila ada NPC lain di benda yang sama.
const SOCIAL_ALONE_FACTOR: float = 0.35
## Biaya jarak: skor berkurang 1 per DISTANCE_COST px (lebih longgar agar warga mau melintasi alun-alun/kota).
const DISTANCE_COST: float = 1600.0
const REPEAT_PENALTY: float = 0.35
const MIN_SCORE: float = 0.04
## Bonus daya tarik sosial: warga cenderung menghampiri tempat yang sudah ada temannya untuk ngobrol.
const SOCIAL_COMPANY_BONUS: float = 0.14
## Bonus Hari Pasar: warga lebih tertarik meramaikan lapak, alun-alun, dan panggung keramaian.
const MARKET_DAY_BONUS: float = 0.22

var needs: Dictionary = {}

## Pemesanan bersama: "<map_key>|<spot_id>" → PackedInt64Array (id NPC per slot; 0 = kosong).
static var _reservations: Dictionary = {}


func _init(rng: RandomNumberGenerator = null) -> void:
	for n: String in NEEDS:
		needs[n] = rng.randf_range(0.15, 0.6) if rng != null else 0.3


func rise(hours: float) -> void:
	if not is_finite(hours) or hours <= 0.0:
		return
	for n: String in NEEDS:
		needs[n] = clampf(float(needs[n]) + float(RISE_PER_HOUR[n]) * hours, 0.0, 1.0)


func satisfy(spot_needs: Dictionary, hours: float, has_company: bool) -> void:
	if not is_finite(hours) or hours <= 0.0:
		return
	for n: String in spot_needs:
		if not needs.has(n):
			continue
		var gain: float = float(spot_needs[n])
		if not is_finite(gain):
			continue
		if n == "social" and not has_company:
			gain *= SOCIAL_ALONE_FACTOR
		needs[n] = clampf(float(needs[n]) - gain * hours, 0.0, 1.0)


func meets_min_need(spot: Dictionary) -> bool:
	var mins: Dictionary = spot.get("min_need", {}) as Dictionary
	for n: String in mins:
		if float(needs.get(n, 0.0)) < float(mins[n]):
			return false
	return true


## Seberapa besar benda ini memenuhi kebutuhan sekarang (tanpa jarak).
func benefit(spot_needs: Dictionary, has_company: bool) -> float:
	var total: float = 0.0
	for n: String in spot_needs:
		if not needs.has(n):
			continue
		var gain: float = float(spot_needs[n])
		if n == "social" and not has_company:
			gain *= SOCIAL_ALONE_FACTOR
		total += float(needs[n]) * gain
	return total


## Kebutuhan yang paling terpenuhi oleh benda ini (untuk ikon emote).
func top_need(spot_needs: Dictionary) -> String:
	var best: String = ""
	var best_v: float = -1.0
	for n: String in spot_needs:
		if not needs.has(n):
			continue
		var v: float = float(needs[n]) * float(spot_needs[n])
		if v > best_v:
			best_v = v
			best = n
	return best


static func _key(map_key: String, spot_id: String) -> String:
	return map_key + "|" + spot_id


static func _slots(map_key: String, spot: Dictionary) -> PackedInt64Array:
	var k: String = _key(map_key, str(spot.get("id", "")))
	if not _reservations.has(k):
		var arr: PackedInt64Array = PackedInt64Array()
		arr.resize(NpcLifeSpotDatabase.slot_count(spot))
		_reservations[k] = arr
	return _reservations[k] as PackedInt64Array


static func free_slot(map_key: String, spot: Dictionary) -> int:
	var arr: PackedInt64Array = _slots(map_key, spot)
	for i: int in arr.size():
		if arr[i] == 0:
			return i
	return -1


static func occupants(map_key: String, spot: Dictionary, except_id: int = 0) -> int:
	var c: int = 0
	for v: int in _slots(map_key, spot):
		if v != 0 and v != except_id:
			c += 1
	return c


static func reserve(map_key: String, spot: Dictionary, slot: int, npc_id: int) -> bool:
	if npc_id == 0:
		return false
	var arr: PackedInt64Array = _slots(map_key, spot)
	if slot < 0 or slot >= arr.size() or (arr[slot] != 0 and arr[slot] != npc_id):
		return false
	arr[slot] = npc_id
	_reservations[_key(map_key, str(spot.get("id", "")))] = arr
	return true


static func release(map_key: String, spot: Dictionary, npc_id: int) -> void:
	var k: String = _key(map_key, str(spot.get("id", "")))
	if not _reservations.has(k):
		return
	var arr: PackedInt64Array = _reservations[k] as PackedInt64Array
	for i: int in arr.size():
		if arr[i] == npc_id:
			arr[i] = 0
	_reservations[k] = arr


static func release_all_for_npc(npc_id: int) -> int:
	if npc_id == 0:
		return 0
	var released: int = 0
	for k: Variant in _reservations:
		var arr: PackedInt64Array = _reservations[k] as PackedInt64Array
		var changed: bool = false
		for i: int in arr.size():
			if arr[i] == npc_id:
				arr[i] = 0
				released += 1
				changed = true
		if changed:
			_reservations[k] = arr
	return released


static func clear_all() -> void:
	_reservations.clear()


## Pilih benda terbaik untuk waktu bebas. Rumah orang lain dilewati; rumah sendiri boleh (istirahat).
## blocked_ids: benda yang sedang tidak bisa dipakai (mis. bangku diduduki pemain).
## Hasil: {"spot": Dictionary, "slot": int} atau {} bila tidak ada yang layak.
func choose(map_key: String, spots: Array, from_local: Vector2, hour: float, home_id: String, last_id: String,
		rng: RandomNumberGenerator, blocked_ids: Array[String] = [], is_market_day: bool = false) -> Dictionary:
	var best: Dictionary = {}
	var best_score: float = MIN_SCORE
	for sv: Variant in spots:
		var spot: Dictionary = sv as Dictionary
		var sid: String = str(spot.get("id", ""))
		var kind: String = str(spot.get("kind", ""))
		if kind == "home" and sid != home_id:
			continue
		if sid in blocked_ids or not NpcLifeSpotDatabase.is_open(spot, hour) or not meets_min_need(spot):
			continue
		var slot: int = free_slot(map_key, spot)
		if slot < 0:
			continue
		var occ: int = occupants(map_key, spot)
		var company: bool = kind == "stroll" or occ > 0
		var score: float = benefit(spot.get("needs", {}) as Dictionary, company)
		if occ > 0 and kind != "stroll" and kind != "home" and kind != "inn":
			score += SOCIAL_COMPANY_BONUS * clampf(float(needs.get("social", 0.3)), 0.25, 1.0)
		if is_market_day and (kind == "stall" or kind == "well" or kind == "watch"):
			score += MARKET_DAY_BONUS
		var dist: float = 0.0
		if kind == "stroll":
			dist = INF
			for pv: Variant in spot.get("points", []) as Array:
				dist = minf(dist, from_local.distance_to(pv as Vector2))
			if dist == INF:
				dist = 0.0
		else:
			dist = from_local.distance_to(NpcLifeSpotDatabase.stand_point(spot, slot))
		score -= dist / DISTANCE_COST
		if sid == last_id:
			score -= REPEAT_PENALTY
		if rng != null:
			score += rng.randf_range(0.0, 0.14)
		if score > best_score:
			best_score = score
			best = {"spot": spot, "slot": slot}
	return best


## Tempat berteduh terdekat yang masih muat (hujan): rumah sendiri bila dekat, lalu benda "shelter".
static func choose_shelter(map_key: String, spots: Array, from_local: Vector2, home: Dictionary, home_near: float, hour: float = -1.0) -> Dictionary:
	var home_slot: int = free_slot(map_key, home) if not home.is_empty() else -1
	if home_slot >= 0:
		if from_local.distance_to(NpcLifeSpotDatabase.stand_point(home, 0)) <= home_near:
			return {"spot": home, "slot": home_slot}
	var best: Dictionary = {}
	var best_d: float = INF
	for sv: Variant in spots:
		var spot: Dictionary = sv as Dictionary
		if not bool(spot.get("shelter", false)):
			continue
		if hour >= 0.0 and not NpcLifeSpotDatabase.is_open(spot, hour):
			continue
		var slot: int = free_slot(map_key, spot)
		if slot < 0:
			continue
		var d: float = from_local.distance_to(NpcLifeSpotDatabase.stand_point(spot, slot))
		if d < best_d:
			best_d = d
			best = {"spot": spot, "slot": slot}
	if best.is_empty() and home_slot >= 0:
		return {"spot": home, "slot": home_slot}
	return best


## Pilihan spot saat hujan ala Witchbrook (3 kelas perilaku):
## - &"umbrella_commuter": tetap beraktivitas berpayung di spot terbuka (lapak, jalan-jalan, nonton, beranda), bukan bangku basah/dalam rumah.
## - &"porch_shelter": memprioritaskan tempat berteduh terbuka yang terlihat pemain (beranda/paviliun/tenda) sambil mengobrol sebelum masuk rumah.
## - &"go_home": pulang ke rumah terdekat atau masuk penginapan (sama seperti choose_shelter).
static func choose_rain_spot(map_key: String, spots: Array, from_local: Vector2, hour: float,
		home: Dictionary, home_near: float, behavior: StringName, energy_need: float,
		rng: RandomNumberGenerator = null) -> Dictionary:
	var h: float = fposmod(hour, 24.0)
	if behavior == &"go_home" or energy_need >= 0.78 or h >= 19.0 or h < 6.0:
		return choose_shelter(map_key, spots, from_local, home, home_near, hour)

	if behavior == &"umbrella_commuter":
		var best_c: Dictionary = {}
		var best_c_score: float = -INF
		for sv: Variant in spots:
			var spot: Dictionary = sv as Dictionary
			var kind: String = str(spot.get("kind", ""))
			if kind == "bench" or kind == "home" or kind == "inn" or spot.has("door"):
				continue
			if not NpcLifeSpotDatabase.is_open(spot, hour):
				continue
			var slot: int = free_slot(map_key, spot)
			if slot < 0:
				continue
			var dist: float = 0.0
			if kind == "stroll":
				dist = 180.0
			else:
				dist = from_local.distance_to(NpcLifeSpotDatabase.stand_point(spot, slot))
			var occ: int = occupants(map_key, spot)
			var score: float = 0.65 - dist / 1400.0 + (0.14 if occ > 0 and kind != "stroll" else 0.0)
			if kind == "stroll":
				score += 0.12
			elif kind == "stall":
				score += 0.16
			elif bool(spot.get("shelter", false)):
				score += 0.10
			if rng != null:
				score += rng.randf_range(0.0, 0.22)
			if score > best_c_score:
				best_c_score = score
				best_c = {"spot": spot, "slot": slot}
		if not best_c.is_empty():
			return best_c
		return choose_shelter(map_key, spots, from_local, home, home_near, hour)

	# &"porch_shelter": pilih beranda/paviliun/tenda terbuka (tanpa pintu) yang masih dekat & mengajak ngobrol bersama.
	var best_p: Dictionary = {}
	var best_p_score: float = -INF
	for sv: Variant in spots:
		var spot: Dictionary = sv as Dictionary
		if not bool(spot.get("shelter", false)) or spot.has("door"):
			continue
		if not NpcLifeSpotDatabase.is_open(spot, hour):
			continue
		var slot: int = free_slot(map_key, spot)
		if slot < 0:
			continue
		var d: float = from_local.distance_to(NpcLifeSpotDatabase.stand_point(spot, slot))
		if d > 520.0:
			continue
		var occ: int = occupants(map_key, spot)
		var score: float = 1.0 - d / 560.0 + (0.22 if occ > 0 else 0.0)
		if rng != null:
			score += rng.randf_range(0.0, 0.12)
		if score > best_p_score:
			best_p_score = score
			best_p = {"spot": spot, "slot": slot}
	if not best_p.is_empty():
		return best_p
	return choose_shelter(map_key, spots, from_local, home, home_near, hour)


## Rumah NPC: override, atau pintu "home" terdekat dari posisi slot malam (jam 2) di jadwal.
static func resolve_home(map_id: String, npc_id: String, night_pos: Vector2) -> Dictionary:
	if NpcLifeSpotDatabase.HOME_OVERRIDES.has(npc_id):
		var ov: Dictionary = NpcLifeSpotDatabase.find_spot(map_id, str(NpcLifeSpotDatabase.HOME_OVERRIDES[npc_id]))
		if not ov.is_empty():
			return ov
	var best: Dictionary = {}
	var best_d: float = INF
	for sv: Variant in NpcLifeSpotDatabase.get_spots(map_id):
		var spot: Dictionary = sv as Dictionary
		if str(spot.get("kind", "")) != "home":
			continue
		var d: float = night_pos.distance_to(spot.get("door", Vector2.ZERO) as Vector2)
		if d < best_d:
			best_d = d
			best = spot
	return best

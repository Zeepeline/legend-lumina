class_name NpcWorldSim
extends RefCounted
## Mesin simulasi dunia NPC 2-lapisan ala Witchbrook ("Spellbound by Simulation"):
## 1) Persistensi NPC chunk: menyimpan posisi dunia, arah, dan kebutuhan NpcLife saat chunk dibongkar,
##    lalu terus menggerakkan mereka dengan biaya minimal (low-fidelity) di latar belakang sehingga
##    saat pemain kembali, NPC berada di posisi berjalan alaminya (nol teleportasi).
## 2) Komuter Lintas Distrik Kota Lumina: 5 warga kota yang benar-benar berjalan kaki menembus
##    perbatasan antar 5 distrik (kgate <-> kpasar <-> kakademi / kpermukiman / kbawah) lewat
##    graf jalan beraspal terverifikasi.

static var active: NpcWorldSim = null

const COMMUTER_SPAWN_DIST: float = 760.0
const COMMUTER_DESPAWN_DIST: float = 940.0
const LOW_FI_STEP_INTERVAL: float = 0.50

## Graf jalan beraspal bebas collision menghubungkan 5 distrik Kota Lumina dalam koordinat global.
const CITY_ROAD_NODES: Dictionary = {
	# Gerbang Kota (origin 1112, 160)
	&"kgate_south": Vector2(2412.0, 900.0),
	&"kgate_mid": Vector2(2412.0, 600.0),
	&"kgate_north": Vector2(2412.0, 280.0),
	&"kgate_gate_n": Vector2(2412.0, 222.0),
	# Pasar Lumina (origin 1612, -1040)
	&"kpasar_gate_s": Vector2(2412.0, 98.0),
	&"kpasar_south": Vector2(2412.0, -80.0),
	&"kpasar_plaza_s": Vector2(2412.0, -300.0),
	&"kpasar_plaza_sw": Vector2(2292.0, -320.0),
	&"kpasar_plaza_se": Vector2(2532.0, -320.0),
	&"kpasar_west_mid": Vector2(2172.0, -420.0),
	&"kpasar_east_mid": Vector2(2652.0, -420.0),
	&"kpasar_west_far": Vector2(1972.0, -420.0),
	&"kpasar_east_far": Vector2(2852.0, -420.0),
	&"kpasar_gate_w": Vector2(1674.0, -420.0),
	&"kpasar_gate_e": Vector2(3150.0, -420.0),
	&"kpasar_nw_turn": Vector2(2152.0, -700.0),
	&"kpasar_ne_turn": Vector2(2672.0, -700.0),
	&"kpasar_north": Vector2(2412.0, -700.0),
	&"kpasar_gate_n": Vector2(2412.0, -900.0),
	# Akademi Lumina (origin 1708, -2032)
	&"acad_gate_s": Vector2(2412.0, -1107.0),
	&"acad_medallion": Vector2(2412.0, -1272.0),
	&"acad_main_plaza": Vector2(2412.0, -1492.0),
	&"acad_east_walk": Vector2(2576.0, -1492.0),
	&"acad_cafe": Vector2(2672.0, -1398.0),
	# Permukiman Kota (origin 3212, -920)
	&"perm_gate_w": Vector2(3274.0, -420.0),
	&"perm_west": Vector2(3562.0, -400.0),
	&"perm_plaza": Vector2(3916.0, -400.0),
	&"perm_balai": Vector2(3562.0, -502.0),
	# Distrik Bawah (origin 412, -920)
	&"kbw_gate_e": Vector2(1550.0, -420.0),
	&"kbw_east": Vector2(1392.0, -410.0),
	&"kbw_center": Vector2(1052.0, -410.0),
	&"kbw_arena": Vector2(902.0, -300.0),
}

const CITY_ROAD_EDGES: Array[Array] = [
	[&"kgate_south", &"kgate_mid"],
	[&"kgate_mid", &"kgate_north"],
	[&"kgate_north", &"kgate_gate_n"],
	[&"kgate_gate_n", &"kpasar_gate_s"],
	[&"kpasar_gate_s", &"kpasar_south"],
	[&"kpasar_south", &"kpasar_plaza_s"],
	[&"kpasar_plaza_s", &"kpasar_plaza_sw"],
	[&"kpasar_plaza_s", &"kpasar_plaza_se"],
	[&"kpasar_plaza_sw", &"kpasar_west_mid"],
	[&"kpasar_plaza_se", &"kpasar_east_mid"],
	[&"kpasar_west_mid", &"kpasar_west_far"],
	[&"kpasar_west_far", &"kpasar_gate_w"],
	[&"kpasar_east_mid", &"kpasar_east_far"],
	[&"kpasar_east_far", &"kpasar_gate_e"],
	[&"kpasar_west_mid", &"kpasar_nw_turn"],
	[&"kpasar_east_mid", &"kpasar_ne_turn"],
	[&"kpasar_nw_turn", &"kpasar_north"],
	[&"kpasar_ne_turn", &"kpasar_north"],
	[&"kpasar_north", &"kpasar_gate_n"],
	[&"kpasar_gate_n", &"acad_gate_s"],
	[&"acad_gate_s", &"acad_medallion"],
	[&"acad_medallion", &"acad_main_plaza"],
	[&"acad_main_plaza", &"acad_east_walk"],
	[&"acad_east_walk", &"acad_cafe"],
	[&"kpasar_gate_e", &"perm_gate_w"],
	[&"perm_gate_w", &"perm_west"],
	[&"perm_west", &"perm_plaza"],
	[&"perm_west", &"perm_balai"],
	[&"kpasar_gate_w", &"kbw_gate_e"],
	[&"kbw_gate_e", &"kbw_east"],
	[&"kbw_east", &"kbw_center"],
	[&"kbw_center", &"kbw_arena"],
]

## 5 warga komuter persisten lintas distrik Kota Lumina.
const COMMUTER_DEFS: Array[Dictionary] = [
	{
		"id": &"KomuterPelajarNadia",
		"display_name": "Nadia (Pelajar Akademi)",
		"skin": "acad_student_f_v7",
		"speed": 35.0,
		"lines": [
			"Setiap pagi aku berjalan dari Permukiman melintasi Pasar menuju Akademi!",
			"Kalau Hari Pasar, aku selalu sempatkan mampir membeli roti hangat di Pasar Lumina.",
		],
		"schedule": [
			{"start": 6.0, "end": 11.5, "node": &"acad_main_plaza", "activity": "Berangkat kuliah ke Akademi Lumina"},
			{"start": 11.5, "end": 15.0, "node": &"kpasar_plaza_se", "activity": "Mampir makan siang di Pasar Lumina"},
			{"start": 15.0, "end": 18.5, "node": &"acad_cafe", "activity": "Belajar sore di kafe Akademi"},
			{"start": 18.5, "end": 6.0, "node": &"perm_plaza", "activity": "Pulang ke Distrik Permukiman"},
		],
		"market_schedule": [
			{"start": 6.0, "end": 10.0, "node": &"acad_medallion", "activity": "Mengikuti forum pagi Akademi"},
			{"start": 10.0, "end": 17.5, "node": &"kpasar_plaza_se", "activity": "Berbelanja meriah di Hari Pasar Lumina"},
			{"start": 17.5, "end": 6.0, "node": &"perm_plaza", "activity": "Pulang membawa belanjaan ke Permukiman"},
		],
	},
	{
		"id": &"KomuterKurirBima",
		"display_name": "Bima (Kurir Lintas Distrik)",
		"skin": "city_citizen_m_v7",
		"speed": 42.0,
		"lines": [
			"Surat dan paket dari Gerbang Kota sampai Akademi tak pernah boleh terlambat!",
			"Hujan atau cerah, aku selalu bawa payung lipat saat keliling lima distrik.",
		],
		"schedule": [
			{"start": 6.0, "end": 9.5, "node": &"acad_gate_s", "activity": "Mengantar surat ke Gerbang Akademi"},
			{"start": 9.5, "end": 13.0, "node": &"perm_balai", "activity": "Mengantar berkas ke Balai Dewan"},
			{"start": 13.0, "end": 16.5, "node": &"kbw_center", "activity": "Mengantar paket ke Distrik Bawah"},
			{"start": 16.5, "end": 20.0, "node": &"kpasar_plaza_s", "activity": "Mengambil titipan di Pasar Lumina"},
			{"start": 20.0, "end": 6.0, "node": &"kgate_mid", "activity": "Kembali ke pos kurir Gerbang Kota"},
		],
	},
	{
		"id": &"KomuterPedagangSinta",
		"display_name": "Sinta (Pemasok Rempah)",
		"skin": "city_citizen_f_v7",
		"speed": 33.0,
		"lines": [
			"Aku memasok rempah dari gudang Distrik Bawah ke lapak-lapak Pasar Lumina.",
			"Menjelang malam lapak ditutup terpal, saatnya pulang ke Distrik Bawah.",
		],
		"schedule": [
			{"start": 6.0, "end": 16.5, "node": &"kpasar_west_mid", "activity": "Memasok rempah ke Pasar Lumina"},
			{"start": 16.5, "end": 6.0, "node": &"kbw_center", "activity": "Pulang ke gudang Distrik Bawah"},
		],
		"market_schedule": [
			{"start": 6.0, "end": 19.0, "node": &"kpasar_west_mid", "activity": "Berjualan rempah di Hari Pasar Lumina"},
			{"start": 19.0, "end": 6.0, "node": &"kbw_center", "activity": "Pulang ke Distrik Bawah usai Hari Pasar"},
		],
	},
	{
		"id": &"KomuterSarjanaReno",
		"display_name": "Reno (Asisten Arsip)",
		"skin": "acad_student_m_v7",
		"speed": 34.0,
		"lines": [
			"Aku rutin bolak-balik antara Arsip Akademi dan Balai Dewan untuk menyalin catatan kota.",
			"Berjalan melintasi alun-alun Pasar selalu memberi inspirasi untuk risetku.",
		],
		"schedule": [
			{"start": 6.0, "end": 12.5, "node": &"perm_balai", "activity": "Menyalin arsip kota di Balai Dewan"},
			{"start": 12.5, "end": 19.0, "node": &"acad_main_plaza", "activity": "Menyusun catatan di Akademi Lumina"},
			{"start": 19.0, "end": 6.0, "node": &"acad_medallion", "activity": "Kembali ke asrama Akademi"},
		],
	},
	{
		"id": &"KomuterPengelanaTaro",
		"display_name": "Taro (Pelintas Kafilah)",
		"skin": "outlander_m_v7",
		"speed": 34.0,
		"lines": [
			"Begitu tiba di Gerbang Kota, aku langsung berjalan ke Pasar Lumina mencari bekal.",
			"Kota Lumina ini sungguh hidup — semua distriknya terhubung tanpa sekat!",
		],
		"schedule": [
			{"start": 7.0, "end": 16.0, "node": &"kpasar_plaza_sw", "activity": "Mencari perbekalan di Pasar Lumina"},
			{"start": 16.0, "end": 7.0, "node": &"kgate_south", "activity": "Kembali ke pos kafilah Gerbang Kota"},
		],
	},
]

static var _adj_cache: Dictionary = {}

## State persisten NPC per chunk: "<home_region>|<npc_name>" -> Dictionary.
var _chunk_npcs: Dictionary = {}
## State persisten 5 komuter lintas distrik: StringName -> Dictionary.
var _commuters: Dictionary = {}
var _sim_accum: float = 0.0


func _init() -> void:
	_ensure_adjacency()
	_init_commuters(9.0, 0)


static func _ensure_adjacency() -> void:
	if not _adj_cache.is_empty():
		return
	for k: Variant in CITY_ROAD_NODES.keys():
		_adj_cache[k as StringName] = []
	for edge: Array in CITY_ROAD_EDGES:
		var a: StringName = edge[0] as StringName
		var b: StringName = edge[1] as StringName
		(_adj_cache[a] as Array).append(b)
		(_adj_cache[b] as Array).append(a)


static func nearest_road_node(world_pos: Vector2) -> StringName:
	var best_id: StringName = &"kpasar_plaza_s"
	var best_d2: float = INF
	for k: Variant in CITY_ROAD_NODES.keys():
		var nid: StringName = k as StringName
		var p: Vector2 = CITY_ROAD_NODES[nid] as Vector2
		var d2: float = world_pos.distance_squared_to(p)
		if d2 < best_d2:
			best_d2 = d2
			best_id = nid
	return best_id


## Mencari rute node graf jalan terpendek (BFS) antar 2 simpul di 5 distrik Kota Lumina.
static func find_road_path(from_node: StringName, to_node: StringName) -> Array[Vector2]:
	_ensure_adjacency()
	var out: Array[Vector2] = []
	if not CITY_ROAD_NODES.has(from_node) or not CITY_ROAD_NODES.has(to_node):
		return out
	if from_node == to_node:
		out.append(CITY_ROAD_NODES[to_node] as Vector2)
		return out
	var queue: Array[StringName] = [from_node]
	var prev: Dictionary = {from_node: &""}
	var head: int = 0
	var found: bool = false
	while head < queue.size():
		var cur: StringName = queue[head]
		head += 1
		if cur == to_node:
			found = true
			break
		for nb_var: Variant in _adj_cache.get(cur, []) as Array:
			var nb: StringName = nb_var as StringName
			if not prev.has(nb):
				prev[nb] = cur
				queue.append(nb)
	if not found:
		out.append(CITY_ROAD_NODES[to_node] as Vector2)
		return out
	var rev: Array[StringName] = []
	var step_n: StringName = to_node
	while step_n != &"":
		rev.append(step_n)
		step_n = prev.get(step_n, &"") as StringName
	rev.reverse()
	for nid: StringName in rev:
		out.append(CITY_ROAD_NODES[nid] as Vector2)
	return out


func _init_commuters(hour: float, dow: int) -> void:
	_commuters.clear()
	for def: Dictionary in COMMUTER_DEFS:
		var cid: StringName = def["id"] as StringName
		var slot: Dictionary = _commuter_slot_for(def, hour, dow)
		var start_node: StringName = slot.get("node", &"kpasar_plaza_s") as StringName
		var start_pos: Vector2 = CITY_ROAD_NODES.get(start_node, Vector2(2412.0, -300.0)) as Vector2
		_commuters[cid] = {
			"id": cid,
			"def": def,
			"world_pos": start_pos,
			"facing": "down",
			"target_node": start_node,
			"activity": str(slot.get("activity", "Berjalan melintasi Kota Lumina")),
			"path": [start_pos],
			"path_idx": 0,
			"is_high_fi": false,
		}


static func _commuter_slot_for(def: Dictionary, hour: float, dow: int) -> Dictionary:
	var h: float = fposmod(hour, 24.0)
	var slots: Array = def.get("schedule", []) as Array
	if dow == 6 and def.has("market_schedule"):
		slots = def.get("market_schedule", slots) as Array
	for raw: Variant in slots:
		var sl: Dictionary = raw as Dictionary
		var s: float = float(sl.get("start", 0.0))
		var e: float = float(sl.get("end", 24.0))
		if s < e:
			if h >= s and h < e:
				return sl
		else:
			if h >= s or h < e:
				return sl
	return slots[0] as Dictionary if not slots.is_empty() else {}


static func _chunk_key(rid: StringName, npc_name: String) -> String:
	return "%s|%s" % [String(rid), npc_name]


func has_chunk_record(rid: StringName, npc_name: String) -> bool:
	return _chunk_npcs.has(_chunk_key(rid, npc_name))


func get_chunk_record(rid: StringName, npc_name: String) -> Dictionary:
	return _chunk_npcs.get(_chunk_key(rid, npc_name), {}) as Dictionary


func get_commuter_state(cid: StringName) -> Dictionary:
	return _commuters.get(cid, {}) as Dictionary


func all_commuter_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for k: Variant in _commuters.keys():
		ids.append(k as StringName)
	return ids


## Dipanggil saat NPC masuk ke chunk aktif: kembalikan posisi & kebutuhan terakhir (tanpa teleportasi).
func restore_or_register_chunk_npc(rid: StringName, npc_name: String, initial_world_pos: Vector2,
		facing: String, speed: float, hour_offset: float, needs: Dictionary) -> Dictionary:
	var key: String = _chunk_key(rid, npc_name)
	if _chunk_npcs.has(key):
		var rec: Dictionary = _chunk_npcs[key] as Dictionary
		rec["is_high_fi"] = true
		return rec
	var fresh: Dictionary = {
		"key": key,
		"npc_name": npc_name,
		"home_region": rid,
		"world_pos": initial_world_pos,
		"facing": facing,
		"speed": maxf(24.0, speed),
		"hour_offset": hour_offset,
		"needs": needs.duplicate(true),
		"is_high_fi": true,
	}
	_chunk_npcs[key] = fresh
	return fresh


## Simpan snapshot terbaru dari NpcActor aktif ke state persisten.
func snapshot_chunk_npc(rid: StringName, npc_name: String, world_pos: Vector2,
		facing: String, needs: Dictionary, mark_unloaded: bool = false) -> void:
	var key: String = _chunk_key(rid, npc_name)
	if not _chunk_npcs.has(key):
		_chunk_npcs[key] = {
			"key": key,
			"npc_name": npc_name,
			"home_region": rid,
			"world_pos": world_pos,
			"facing": facing,
			"speed": 34.0,
			"hour_offset": 0.0,
			"needs": needs.duplicate(true),
			"is_high_fi": not mark_unloaded,
		}
		return
	var rec: Dictionary = _chunk_npcs[key] as Dictionary
	rec["world_pos"] = world_pos
	rec["facing"] = facing
	if not needs.is_empty():
		rec["needs"] = needs.duplicate(true)
	if mark_unloaded:
		rec["is_high_fi"] = false


## Sinkronkan posisi komuter dari node NpcActor aktif (High-Fidelity -> state persisten).
func sync_commuter_from_actor(cid: StringName, world_pos: Vector2, facing: String, high_fi: bool) -> void:
	if not _commuters.has(cid):
		return
	var st: Dictionary = _commuters[cid] as Dictionary
	st["world_pos"] = world_pos
	st["facing"] = facing
	st["is_high_fi"] = high_fi


## Periksa apakah tujuan komuter berubah karena jam/hari, dan bangun rute jalan baru bila berubah.
func refresh_commuter_goal(cid: StringName, hour: float, dow: int) -> bool:
	if not _commuters.has(cid):
		return false
	var st: Dictionary = _commuters[cid] as Dictionary
	var def: Dictionary = st["def"] as Dictionary
	var slot: Dictionary = _commuter_slot_for(def, hour, dow)
	if slot.is_empty():
		return false
	var want_node: StringName = slot.get("node", &"kpasar_plaza_s") as StringName
	var want_act: String = str(slot.get("activity", "Berjalan melintasi Kota Lumina"))
	if want_node == (st["target_node"] as StringName) and want_act == str(st["activity"]):
		return false
	var from_node: StringName = nearest_road_node(st["world_pos"] as Vector2)
	var new_path: Array[Vector2] = find_road_path(from_node, want_node)
	st["target_node"] = want_node
	st["activity"] = want_act
	st["path"] = new_path
	st["path_idx"] = 0
	return true


## Tick simulasi latar belakang (Low-Fidelity): murah CPU (dipanggil tiap 0.5 dtk),
## memajukan semua NPC chunk yang sedang tidak di-load & komuter yang berada di luar radius kamera.
func step_background(delta: float, hour: float, dow: int, is_raining: bool = false) -> void:
	if delta <= 0.0:
		return
	var hours_dt: float = delta / 25.0

	# 1) NPC chunk yang sedang tidak di-load (Low-Fidelity persistence)
	for key: Variant in _chunk_npcs.keys():
		var rec: Dictionary = _chunk_npcs[key] as Dictionary
		if bool(rec.get("is_high_fi", false)):
			continue
		var rid: StringName = rec["home_region"] as StringName
		var reg_rect: Rect2i = WorldLayout.get_rect(rid)
		if reg_rect.size == Vector2i.ZERO:
			continue
		var npc_name: String = str(rec["npc_name"])
		var h_eff: float = hour + float(rec.get("hour_offset", 0.0))
		var slot: Dictionary = NpcScheduleDatabase.get_slot_for_hour(npc_name, h_eff, dow)
		if slot.is_empty():
			continue
		var target_local: Vector2 = slot.get("pos", Vector2(reg_rect.size) * 0.5) as Vector2
		if is_raining and not npc_name.contains("Penjaga") and not npc_name.contains("Prajurit"):
			var night_s: Dictionary = NpcScheduleDatabase.get_slot_for_hour(npc_name, 2.0, dow)
			if not night_s.is_empty():
				target_local = night_s.get("pos", target_local) as Vector2
		var target_world: Vector2 = Vector2(reg_rect.position) + target_local
		var cur_pos: Vector2 = rec["world_pos"] as Vector2
		var spd: float = float(rec.get("speed", 34.0))
		var diff: Vector2 = target_world - cur_pos
		if diff.length() > 2.0:
			var next_pos: Vector2 = cur_pos.move_toward(target_world, spd * delta)
			rec["world_pos"] = next_pos
			rec["facing"] = _dir_to_facing(diff)
		else:
			rec["facing"] = str(slot.get("facing", rec.get("facing", "down")))

		# Simulasi kenaikan/penurunan kebutuhan ringan di latar belakang
		var needs: Dictionary = rec.get("needs", {}) as Dictionary
		for n_key: String in NpcLife.NEEDS:
			var cur_v: float = float(needs.get(n_key, 0.3))
			var rise_r: float = float(NpcLife.RISE_PER_HOUR.get(n_key, 0.06))
			var h_norm: float = fposmod(h_eff, 24.0)
			if n_key == "energy" and (h_norm >= 21.0 or h_norm < 6.0):
				cur_v = maxf(0.05, cur_v - 0.35 * hours_dt)
			else:
				cur_v = clampf(cur_v + rise_r * hours_dt * 0.65, 0.0, 0.95)
			needs[n_key] = cur_v
		rec["needs"] = needs

	# 2) Komuter lintas distrik Kota Lumina yang sedang Low-Fidelity (jauh dari pemain)
	for cid_var: Variant in _commuters.keys():
		var cid: StringName = cid_var as StringName
		var st: Dictionary = _commuters[cid] as Dictionary
		if bool(st.get("is_high_fi", false)):
			continue
		refresh_commuter_goal(cid, hour, dow)
		var path: Array = st.get("path", []) as Array
		var idx: int = int(st.get("path_idx", 0))
		if path.is_empty() or idx >= path.size():
			continue
		var def: Dictionary = st["def"] as Dictionary
		var spd_c: float = float(def.get("speed", 35.0))
		var pos_c: Vector2 = st["world_pos"] as Vector2
		var remain: float = spd_c * delta
		while remain > 0.0 and idx < path.size():
			var wp: Vector2 = path[idx] as Vector2
			var dv: Vector2 = wp - pos_c
			var dist: float = dv.length()
			if dist <= remain:
				pos_c = wp
				remain -= dist
				idx += 1
				if dist > 0.5:
					st["facing"] = _dir_to_facing(dv)
			else:
				pos_c += dv.normalized() * remain
				st["facing"] = _dir_to_facing(dv)
				remain = 0.0
		st["world_pos"] = pos_c
		st["path_idx"] = idx


func tick_throttled(delta: float, hour: float, dow: int, is_raining: bool = false) -> bool:
	_sim_accum += delta
	if _sim_accum < LOW_FI_STEP_INTERVAL:
		return false
	var step_dt: float = _sim_accum
	_sim_accum = 0.0
	step_background(step_dt, hour, dow, is_raining)
	return true


static func _dir_to_facing(v: Vector2) -> String:
	if absf(v.x) > absf(v.y):
		return "right" if v.x >= 0.0 else "left"
	return "down" if v.y >= 0.0 else "up"

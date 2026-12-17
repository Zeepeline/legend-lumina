class_name WorldTransportSim
extends RefCounted
## Mesin simulasi Tier 1 (off-screen, murni data) untuk 7 armada transportasi Benua Lumina:
## 5 kafilah gerobak darat dan 2 armada perahu/tongkang sungai-pesisir.
## Posisi disampel O(log N) via binary search pada polilin precomputed, dan lompat waktu
## (tidur / fast-travel) dihitung analitik O(1) tanpa loop panjang.

const PIXELS_PER_SPEED_HOUR: float = 90.0
const RAIN_SPEED_MULT: float = 0.65
const UNLOAD_WAIT_HOURS: float = 0.75
const MAX_ARRIVALS_PER_JUMP: int = 4

const FLEET_ORDER: Array[StringName] = [
	&"kafilah_poros_barat",
	&"kafilah_lumbung_barat",
	&"kafilah_kebun_rempah",
	&"kafilah_timur_mahesa",
	&"kafilah_kerajaan",
	&"tongkang_sungai_senja",
	&"perahu_teluk_pesisir",
]

const REGION_MARKER_ALIASES: Dictionary = {
	&"desa_pertanian": "new-west",
	&"desa_rempah": "new-central",
	&"desa_ternak": "new-east",
	&"desa_pesisir": "new-south",
	&"ibu_kota": "capital",
}

const REGION_ALIAS_TO_CANONICAL: Dictionary = {
	&"new-west": &"desa_pertanian",
	&"new-central": &"desa_rempah",
	&"new-east": &"desa_ternak",
	&"new-south": &"desa_pesisir",
	&"capital": &"ibu_kota",
}

const MAX_ROUTE_SEGMENT_PX: float = 40.0
const COASTAL_SEA_OFFSET_PX: float = 300.0
const COASTAL_REGION_CLEARANCE_PX: float = 180.0

## Jalur jalan lokal bebas kolisi per wilayah (koordinat lokal piksel terhadap WorldLayout.get_rect(rid).position).
## Diadaptasi dari BenuaWorld.CARAVAN_REGION_PATHS dan diperluas ke distrik kota (kgate, kpasar, kbawah) & desa baru.
const REGION_ROAD_PATHS: Dictionary = {
	&"village": [
		Vector2(508.0, 716.0), Vector2(500.0, 708.0), Vector2(500.0, 652.0), Vector2(484.0, 636.0),
		Vector2(484.0, 628.0), Vector2(476.0, 620.0), Vector2(52.0, 620.0), Vector2(44.0, 628.0),
		Vector2(44.0, 660.0), Vector2(28.0, 676.0), Vector2(28.0, 884.0), Vector2(20.0, 892.0),
		Vector2(20.0, 900.0), Vector2(12.0, 908.0), Vector2(12.0, 916.0),
	],
	&"lake": [
		Vector2(1404.0, 524.0), Vector2(1404.0, 276.0), Vector2(1396.0, 268.0), Vector2(1396.0, 36.0),
		Vector2(1388.0, 28.0), Vector2(1300.0, 28.0), Vector2(1292.0, 20.0), Vector2(1284.0, 20.0),
	],
	&"road": [
		Vector2(332.0, 1988.0), Vector2(380.0, 1988.0), Vector2(388.0, 1980.0), Vector2(388.0, 1900.0),
		Vector2(436.0, 1852.0), Vector2(436.0, 1540.0), Vector2(444.0, 1532.0), Vector2(444.0, 1372.0),
		Vector2(428.0, 1356.0), Vector2(428.0, 1292.0), Vector2(412.0, 1276.0), Vector2(412.0, 1260.0),
		Vector2(348.0, 1196.0), Vector2(340.0, 1196.0), Vector2(340.0, 1156.0), Vector2(348.0, 1156.0),
		Vector2(356.0, 1148.0), Vector2(356.0, 1068.0), Vector2(372.0, 1052.0), Vector2(372.0, 1036.0),
		Vector2(428.0, 980.0), Vector2(460.0, 980.0), Vector2(484.0, 956.0), Vector2(484.0, 932.0),
		Vector2(460.0, 908.0), Vector2(460.0, 812.0), Vector2(508.0, 764.0), Vector2(508.0, 596.0),
		Vector2(540.0, 564.0), Vector2(540.0, 524.0), Vector2(452.0, 436.0), Vector2(452.0, 340.0),
		Vector2(436.0, 324.0), Vector2(436.0, 36.0), Vector2(428.0, 28.0), Vector2(300.0, 28.0),
		Vector2(292.0, 20.0), Vector2(284.0, 20.0), Vector2(276.0, 12.0), Vector2(268.0, 12.0),
		Vector2(260.0, 4.0), Vector2(252.0, 4.0),
	],
	&"road_from_west": [
		Vector2(16.0, 1676.0), Vector2(220.0, 1676.0), Vector2(388.0, 1672.0), Vector2(436.0, 1540.0),
		Vector2(444.0, 1532.0), Vector2(444.0, 1372.0), Vector2(428.0, 1356.0), Vector2(428.0, 1292.0),
		Vector2(412.0, 1276.0), Vector2(412.0, 1260.0), Vector2(348.0, 1196.0), Vector2(340.0, 1196.0),
		Vector2(340.0, 1156.0), Vector2(348.0, 1156.0), Vector2(356.0, 1148.0), Vector2(356.0, 1068.0),
		Vector2(372.0, 1052.0), Vector2(372.0, 1036.0), Vector2(428.0, 980.0), Vector2(460.0, 980.0),
		Vector2(484.0, 956.0), Vector2(484.0, 932.0), Vector2(460.0, 908.0), Vector2(460.0, 812.0),
		Vector2(508.0, 764.0), Vector2(508.0, 596.0), Vector2(540.0, 564.0), Vector2(540.0, 524.0),
		Vector2(452.0, 436.0), Vector2(452.0, 340.0), Vector2(436.0, 324.0), Vector2(436.0, 36.0),
		Vector2(428.0, 28.0), Vector2(300.0, 28.0), Vector2(292.0, 20.0), Vector2(284.0, 20.0),
		Vector2(276.0, 12.0), Vector2(268.0, 12.0), Vector2(260.0, 4.0), Vector2(252.0, 4.0),
	],
	# Gerbang Kota: lurus menembus celah Gatehouse x=1300, bebas CityWallL, TavernTable2, GateFountain, & Borders.
	&"kgate": [
		Vector2(1300.0, 944.0), Vector2(1300.0, 888.0), Vector2(1300.0, 740.0), Vector2(1300.0, 664.0),
		Vector2(1300.0, 480.0), Vector2(1300.0, 240.0), Vector2(1300.0, 8.0),
	],
	# Distrik Pasar (arah selatan -> alun-alun pasar): koridor jalan utama bebas PasarShop & PasarDecoTree_11.
	&"kpasar": [
		Vector2(800.0, 1192.0), Vector2(792.0, 1080.0), Vector2(792.0, 920.0), Vector2(792.0, 800.0),
		Vector2(800.0, 728.0),
	],
	# Kota Bawah (halaman logistik timur -> gerbang ToKPasar): bebas BawahWallWV_6 & bangunan KbwSW4.
	&"kbawah": [
		Vector2(480.0, 480.0), Vector2(540.0, 520.0), Vector2(600.0, 484.0), Vector2(880.0, 484.0),
		Vector2(1192.0, 496.0),
	],
	&"desa_pertanian": [
		Vector2(1632.0, 824.0), Vector2(1688.0, 888.0), Vector2(1784.0, 936.0),
	],
	&"desa_rempah": [
		Vector2(896.0, 984.0), Vector2(876.0, 830.0), Vector2(536.0, 830.0), Vector2(120.0, 830.0),
		Vector2(8.0, 836.0),
	],
	# Ibu Kota Kerajaan (masuk dari koridor barat -> bulevar barat -> plaza utama): bebas rumah warga.
	&"ibu_kota_west": [
		Vector2(8.0, 1746.0), Vector2(400.0, 2000.0), Vector2(700.0, 2180.0), Vector2(1400.0, 2290.0),
		Vector2(2120.0, 2180.0), Vector2(2048.0, 2800.0),
	],
	# Desa Pesisir: koridor jalan darat tengah/utara desa (y <= 672, >400 px di utara ubin air laut teluk y >= 1072).
	&"desa_pesisir": [
		Vector2(904.0, 672.0), Vector2(950.0, 640.0), Vector2(950.0, 420.0), Vector2(950.0, 200.0),
		Vector2(950.0, 8.0),
	],
	# Rawa Senja: koridor jalan tanah resmi bebas kolam rawa tenggara & Borders.
	&"swamp": [
		Vector2(728.0, 948.0), Vector2(728.0, 600.0), Vector2(1168.0, 600.0), Vector2(1168.0, 456.0),
		Vector2(1272.0, 456.0),
	],
}

## Alur tengah air sungai lokal di dalam `river.tscn` di sebelah timur jalan tanah `x=80..96` (100% ubin air).
const RIVER_LOCAL_WATER_CHANNEL: Array[Vector2] = [
	Vector2(112.0, 536.0), Vector2(136.0, 536.0), Vector2(200.0, 560.0),
	Vector2(264.0, 616.0), Vector2(328.0, 664.0), Vector2(392.0, 640.0), Vector2(456.0, 576.0),
	Vector2(520.0, 536.0), Vector2(584.0, 560.0), Vector2(648.0, 624.0), Vector2(712.0, 664.0),
	Vector2(776.0, 640.0), Vector2(840.0, 584.0), Vector2(904.0, 536.0), Vector2(968.0, 552.0),
	Vector2(1032.0, 560.0), Vector2(1096.0, 536.0), Vector2(1160.0, 520.0), Vector2(1224.0, 568.0),
	Vector2(1288.0, 624.0), Vector2(1352.0, 688.0), Vector2(1416.0, 688.0), Vector2(1480.0, 600.0),
	Vector2(1544.0, 520.0), Vector2(1608.0, 496.0), Vector2(1672.0, 536.0), Vector2(1736.0, 616.0),
	Vector2(1800.0, 688.0), Vector2(1864.0, 712.0), Vector2(1928.0, 656.0), Vector2(1992.0, 576.0),
	Vector2(2056.0, 496.0), Vector2(2120.0, 480.0), Vector2(2184.0, 520.0), Vector2(2248.0, 600.0),
	Vector2(2312.0, 656.0), Vector2(2376.0, 672.0), Vector2(2440.0, 608.0), Vector2(2504.0, 584.0),
	Vector2(2584.0, 600.0),
]

## Kanal air penghubung resmi ContinentTerrain antara mulut air timur `lake.tscn` dan `RIVER outlet`.
const WATER_JOIN_LAKE_EAST: Array[Vector2] = [
	Vector2(9816.0, 24632.0), Vector2(9944.0, 24632.0), Vector2(9948.0, 24746.0), Vector2(9959.0, 24860.0),
	Vector2(9940.0, 24974.0), Vector2(9944.0, 25088.0), Vector2(9848.0, 25137.0), Vector2(9760.0, 25201.0),
	Vector2(9660.0, 25243.0), Vector2(9556.0, 25276.0), Vector2(9463.0, 25331.0),
]

## Kanal air penghubung resmi ContinentTerrain antara `RIVER middle` dan mulut sungai barat/timur `river.tscn`.
const WATER_JOIN_RIVER_WEST: Array[Vector2] = [
	Vector2(21724.3, 27116.6), Vector2(21795.5, 27197.6), Vector2(21860.6, 27284.2),
	Vector2(21946.9, 27351.0), Vector2(22018.0, 27432.0), Vector2(22120.0, 27432.0),
]

const WATER_JOIN_RIVER_EAST: Array[Vector2] = [
	Vector2(24696.0, 27448.0), Vector2(24824.0, 27448.0), Vector2(24883.3, 27342.6), Vector2(24944.6, 27238.6),
	Vector2(25018.5, 27143.6), Vector2(25105.3, 27057.7), Vector2(25194.6, 26973.5), Vector2(25273.4, 26882.0),
	Vector2(25336.8, 26779.4), Vector2(25391.2, 26670.6), Vector2(25449.5, 26564.4), Vector2(25520.0, 26467.0),
]

## Kanal air penghubung resmi ContinentTerrain antara `RIVER estuary` dan teluk air barat `swamp.tscn`.
const WATER_JOIN_SWAMP_WEST: Array[Vector2] = [
	Vector2(29774.0, 27391.0), Vector2(29797.0, 27515.0), Vector2(29823.0, 27637.0), Vector2(29860.0, 27756.0),
	Vector2(29908.0, 27872.0), Vector2(29962.0, 27986.0), Vector2(30014.0, 28101.0), Vector2(30057.0, 28219.0),
	Vector2(30087.0, 28340.0), Vector2(30106.0, 28464.0), Vector2(30123.0, 28589.0), Vector2(30144.0, 28713.0),
	Vector2(30175.0, 28834.0), Vector2(30216.0, 28952.0), Vector2(30344.0, 28952.0),
]

## Keluar teluk perairan dalam melewati mulut teluk dekat pantai pasir tenggara `desa_pesisir.tscn`.
const DESA_PESISIR_DOCK_WATER_LOCAL: Array[Vector2] = [
	Vector2(1344.0, 1536.0),
	Vector2(1464.0, 1624.0),
	Vector2(1584.0, 1648.0),
	Vector2(1560.0, 1800.0),
	Vector2(1536.0, 2032.0),
]

const FLEET_DEFS: Dictionary = {
	&"kafilah_poros_barat": {
		"id": &"kafilah_poros_barat",
		"name": "Kafilah Poros Barat",
		"mode": &"cart",
		"cart_kind": "cart_covered",
		"cargo_type": &"",
		"return_cargo_type": &"crates",
		"origin": &"village",
		"dest": &"kpasar",
		"stops": [&"village", &"lake", &"road", &"kgate", &"kpasar"],
		"driver": "courier",
		"speed": 32.0,
		"cargo_items": [&"wood", &"honey", &"fish"],
		"return_items": [&"nails", &"sea_salt"],
		"chokepoint_ratio": 0.50,
		"boss_flag": "boss_slaver_captain",
		"initial_progress": 0.18,
		"initial_forward": true,
	},
	&"kafilah_lumbung_barat": {
		"id": &"kafilah_lumbung_barat",
		"name": "Kafilah Lumbung Barat",
		"mode": &"cart",
		"cart_kind": "cart_open",
		"cargo_type": &"grain",
		"return_cargo_type": &"wood",
		"origin": &"desa_pertanian",
		"dest": &"kpasar",
		"stops": [&"desa_pertanian", &"road", &"kgate", &"kpasar"],
		"driver": "villager_female",
		"speed": 30.0,
		"cargo_items": [&"wheat_sack", &"carrot", &"cabbage"],
		"return_items": [&"nails", &"wood"],
		"chokepoint_ratio": 0.52,
		"boss_flag": "boss_slaver_captain",
		"initial_progress": 0.42,
		"initial_forward": true,
	},
	&"kafilah_kebun_rempah": {
		"id": &"kafilah_kebun_rempah",
		"name": "Kafilah Kebun Rempah",
		"mode": &"cart",
		"cart_kind": "cart_open",
		"cargo_type": &"crates",
		"return_cargo_type": &"grain",
		"origin": &"desa_rempah",
		"dest": &"kpasar",
		"stops": [&"desa_rempah", &"road", &"kgate", &"kpasar"],
		"driver": "villager_male",
		"speed": 31.0,
		"cargo_items": [&"herb", &"honey"],
		"return_items": [&"wheat_sack"],
		"chokepoint_ratio": 0.48,
		"boss_flag": "boss_slaver_captain",
		"initial_progress": 0.62,
		"initial_forward": false,
	},
	&"kafilah_timur_mahesa": {
		"id": &"kafilah_timur_mahesa",
		"name": "Kafilah Timur Mahesa",
		"mode": &"cart",
		"cart_kind": "cart_open",
		"cargo_type": &"fish_salt",
		"return_cargo_type": &"crates",
		"origin": &"desa_pesisir",
		"dest": &"ibu_kota",
		"stops": [&"desa_pesisir", &"swamp", &"desa_ternak", &"ibu_kota"],
		"driver": "villager_male",
		"speed": 31.0,
		"cargo_items": [&"wool_fleece", &"sea_salt", &"fish"],
		"return_items": [&"ore", &"nails", &"fine_sand"],
		"chokepoint_ratio": 0.54,
		"boss_flag": "boss_witch",
		"initial_progress": 0.30,
		"initial_forward": true,
	},
	&"kafilah_kerajaan": {
		"id": &"kafilah_kerajaan",
		"name": "Kafilah Kerajaan",
		"mode": &"cart",
		"cart_kind": "cart_covered",
		"cargo_type": &"",
		"return_cargo_type": &"grain",
		"origin": &"kpasar",
		"dest": &"ibu_kota",
		"stops": [&"kbawah", &"kpasar", &"kgate", &"ibu_kota"],
		"driver": "courier",
		"speed": 34.0,
		"cargo_items": [&"ore", &"nails"],
		"return_items": [&"wool_fleece", &"wheat_sack"],
		"chokepoint_ratio": 0.51,
		"boss_flag": "boss_samurai",
		"initial_progress": 0.70,
		"initial_forward": false,
	},
	&"tongkang_sungai_senja": {
		"id": &"tongkang_sungai_senja",
		"name": "Tongkang Sungai Senja",
		"mode": &"boat",
		"cart_kind": "boat",
		"cargo_type": &"wood",
		"return_cargo_type": &"fish_salt",
		"origin": &"lake",
		"dest": &"swamp",
		"stops": [&"lake", &"river", &"swamp"],
		"driver": "",
		"speed": 26.0,
		"cargo_items": [&"wood", &"fish", &"wheat_sack"],
		"return_items": [&"sea_salt", &"herb"],
		"chokepoint_ratio": 0.985,
		"boss_flag": "boss_squeen",
		"initial_progress": 0.36,
		"initial_forward": true,
	},
	&"perahu_teluk_pesisir": {
		"id": &"perahu_teluk_pesisir",
		"name": "Perahu Teluk Pesisir",
		"mode": &"boat",
		"cart_kind": "boat",
		"cargo_type": &"fish_salt",
		"return_cargo_type": &"wood",
		"origin": &"desa_pesisir",
		"dest": &"swamp",
		"stops": [&"desa_pesisir", &"swamp"],
		"driver": "",
		"speed": 28.0,
		"cargo_items": [&"sea_salt", &"grilled_fish", &"fish"],
		"return_items": [&"wood", &"nails"],
		"chokepoint_ratio": 0.0046,
		"boss_flag": "boss_witch",
		"initial_progress": 0.12,
		"initial_forward": true,
	},
}

var _routes_built: bool = false
var _routes: Dictionary = {}
var _fleets: Dictionary = {}
var _last_disruption_day: int = 0


func _init() -> void:
	reset()


func reset() -> void:
	_fleets.clear()
	_last_disruption_day = 0
	for fid: StringName in FLEET_ORDER:
		var def: Dictionary = FLEET_DEFS[fid] as Dictionary
		var init_prog: float = float(def.get("initial_progress", 0.0))
		var init_fwd: bool = bool(def.get("initial_forward", true))
		var total_len: float = 0.0
		if _routes_built and _routes.has(fid):
			total_len = float((_routes[fid] as Dictionary).get("total_len", 0.0))
		_fleets[fid] = {
			"dist": init_prog * total_len,
			"pending_progress": init_prog if not _routes_built else -1.0,
			"going_forward": init_fwd,
			"wait_hours": 0.0,
			"status": &"en_route",
			"disrupted_day": 0,
		}


func ensure_routes_built() -> void:
	if _routes_built:
		return
	_routes_built = true
	_routes.clear()

	var road_map: Dictionary = {}
	for entry: Dictionary in ContinentGeography.roads():
		var rid: String = str(entry.get("id", ""))
		var pts_v: Variant = entry.get("points", PackedVector2Array())
		if not rid.is_empty() and pts_v is PackedVector2Array:
			road_map[rid] = pts_v as PackedVector2Array

	var river_map: Dictionary = {}
	for entry: Dictionary in ContinentGeography.rivers():
		var rid: String = str(entry.get("id", ""))
		var pts_v: Variant = entry.get("points", PackedVector2Array())
		if not rid.is_empty() and pts_v is PackedVector2Array:
			river_map[rid] = pts_v as PackedVector2Array

	for fid: StringName in FLEET_ORDER:
		var def: Dictionary = FLEET_DEFS[fid] as Dictionary
		var pts: PackedVector2Array = _build_polyline_for_fleet(fid, def, road_map, river_map)
		if pts.size() < 2:
			pts = _build_fallback_polyline(def)
		var is_boat_mode: bool = (def["mode"] as StringName) == &"boat"
		if is_boat_mode:
			pts = _ensure_points_on_water(pts)
		var route_data: Dictionary = _precompute_route(
			pts,
			float(def.get("chokepoint_ratio", 0.50)),
			is_boat_mode
		)
		_routes[fid] = route_data

		if _fleets.has(fid):
			var st: Dictionary = _fleets[fid] as Dictionary
			var total_len: float = float(route_data["total_len"])
			var raw_pending: float = float(st.get("pending_progress", -1.0))
			var pending_prog: float = raw_pending if is_finite(raw_pending) else -1.0
			if pending_prog >= 0.0:
				st["dist"] = clampf(pending_prog, 0.0, 1.0) * total_len
				st["pending_progress"] = -1.0
			else:
				st["dist"] = clampf(_sanitize_finite_float(st.get("dist", 0.0), 0.0), 0.0, total_len)
			if (st.get("status", &"en_route") as StringName) == &"disrupted":
				st["dist"] = float(route_data["chokepoint_dist"])


func advance_hours(
	dh: float,
	is_raining: bool = false,
	world_day: int = 1,
	economy_sim: Object = null
) -> Array[Dictionary]:
	if not is_finite(dh) or dh <= 0.0:
		var empty: Array[Dictionary] = []
		return empty
	return advance_sim_hours(dh, is_raining, world_day, economy_sim)


func advance_sim_hours(
	dh: float,
	is_raining: bool = false,
	world_day: int = 1,
	economy_sim: Object = null
) -> Array[Dictionary]:
	ensure_routes_built()
	var arrivals: Array[Dictionary] = []
	if not is_finite(dh):
		return arrivals
	if dh <= 0.0:
		for fid: StringName in FLEET_ORDER:
			var st0: Dictionary = _fleets[fid] as Dictionary
			var cur_status: StringName = st0.get("status", &"en_route") as StringName
			if cur_status != &"disrupted":
				if is_raining:
					st0["status"] = &"delayed_rain"
				elif _sanitize_finite_float(st0.get("wait_hours", 0.0), 0.0) > 0.0:
					st0["status"] = &"unloading"
				else:
					st0["status"] = &"en_route"
		return arrivals

	var _unused_day: int = world_day
	var speed_mult: float = RAIN_SPEED_MULT if is_raining else 1.0
	var arrival_status: StringName = &"delayed_rain" if is_raining else &"arrived"

	for fid: StringName in FLEET_ORDER:
		var def: Dictionary = FLEET_DEFS[fid] as Dictionary
		var route: Dictionary = _routes[fid] as Dictionary
		var st: Dictionary = _fleets[fid] as Dictionary
		var status: StringName = st.get("status", &"en_route") as StringName
		if status == &"disrupted":
			st["dist"] = float(route["chokepoint_dist"])
			st["wait_hours"] = 0.0
			continue

		var total_len: float = float(route["total_len"])
		var speed: float = float(def.get("speed", 30.0))
		var eff_px_per_hour: float = maxf(1.0, speed * PIXELS_PER_SPEED_HOUR * speed_mult)
		if total_len <= 0.001:
			st["status"] = &"delayed_rain" if is_raining else &"en_route"
			continue

		var rem_h: float = dh
		var wait_h: float = maxf(0.0, _sanitize_finite_float(st.get("wait_hours", 0.0), 0.0))
		if wait_h > 0.0:
			if rem_h < wait_h:
				st["wait_hours"] = wait_h - rem_h
				st["status"] = &"delayed_rain" if is_raining else &"unloading"
				continue
			rem_h -= wait_h
			st["wait_hours"] = 0.0

		var dist: float = clampf(_sanitize_finite_float(st.get("dist", 0.0), 0.0), 0.0, total_len)
		var going_fwd: bool = bool(st.get("going_forward", true))
		var rem_dist: float = (total_len - dist) if going_fwd else dist
		var t_to_end: float = rem_dist / eff_px_per_hour

		if rem_h < t_to_end:
			var step_px: float = rem_h * eff_px_per_hour
			dist = clampf(dist + step_px if going_fwd else dist - step_px, 0.0, total_len)
			st["dist"] = dist
			st["wait_hours"] = 0.0
			st["status"] = &"delayed_rain" if is_raining else &"en_route"
			continue

		# Mencapai ujung rute saat ini.
		rem_h -= t_to_end
		var first_arrival: Dictionary = _record_arrival(fid, def, going_fwd, arrival_status, economy_sim)
		arrivals.append(first_arrival)
		going_fwd = not going_fwd
		dist = 0.0 if going_fwd else total_len

		if rem_h < UNLOAD_WAIT_HOURS:
			st["dist"] = dist
			st["going_forward"] = going_fwd
			st["wait_hours"] = UNLOAD_WAIT_HOURS - rem_h
			st["status"] = &"delayed_rain" if is_raining else &"unloading"
			continue

		rem_h -= UNLOAD_WAIT_HOURS
		var leg_hours: float = total_len / eff_px_per_hour
		var half_cycle: float = leg_hours + UNLOAD_WAIT_HOURS
		var extra_legs: int = int(floor(rem_h / half_cycle))
		var tail_h: float = rem_h - float(extra_legs) * half_cycle

		# Analitik O(1): bila lompat waktu melewati banyak leg, catat maksimal MAX_ARRIVALS_PER_JUMP.
		if extra_legs > 0:
			var skipped: int = maxi(0, extra_legs - MAX_ARRIVALS_PER_JUMP)
			if (skipped % 2) == 1:
				going_fwd = not going_fwd
			var emit_count: int = mini(extra_legs, MAX_ARRIVALS_PER_JUMP)
			for _i: int in range(emit_count):
				var ev: Dictionary = _record_arrival(fid, def, going_fwd, arrival_status, economy_sim)
				arrivals.append(ev)
				going_fwd = not going_fwd

		if tail_h < leg_hours:
			var moved_px: float = tail_h * eff_px_per_hour
			dist = clampf(moved_px if going_fwd else total_len - moved_px, 0.0, total_len)
			st["dist"] = dist
			st["going_forward"] = going_fwd
			st["wait_hours"] = 0.0
			st["status"] = &"delayed_rain" if is_raining else &"en_route"
		else:
			var tail_arrival: Dictionary = _record_arrival(fid, def, going_fwd, arrival_status, economy_sim)
			arrivals.append(tail_arrival)
			going_fwd = not going_fwd
			dist = 0.0 if going_fwd else total_len
			var used_wait: float = tail_h - leg_hours
			st["dist"] = dist
			st["going_forward"] = going_fwd
			st["wait_hours"] = maxf(0.0, UNLOAD_WAIT_HOURS - used_wait)
			st["status"] = &"delayed_rain" if is_raining else &"unloading"

	return arrivals


func on_new_day(
	world_day: int,
	defeated_boss_flags: Dictionary = {},
	economy_sim: Object = null
) -> void:
	ensure_routes_built()
	if world_day == _last_disruption_day and world_day > 0:
		_sync_economy_disruptions(economy_sim)
		return

	# Pulihkan gangguan dari hari sebelumnya saat hari berganti.
	for fid: StringName in FLEET_ORDER:
		var st: Dictionary = _fleets[fid] as Dictionary
		if (st.get("status", &"en_route") as StringName) == &"disrupted":
			st["status"] = &"en_route"
			st["disrupted_day"] = 0
			st["wait_hours"] = 0.0
	_sync_economy_disruptions(economy_sim)

	_last_disruption_day = world_day

	# Lewati hari pertama agar awal perjalanan pemain tetap tenang.
	if world_day <= 1:
		return

	# Pola deterministik 1 rute per 2-3 hari (hari 2, 4, 7, 9, 12, 14, ...).
	var cycle_slot: int = posmod(world_day - 2, 5)
	if cycle_slot != 0 and cycle_slot != 2:
		return

	var pick_idx: int = posmod(world_day * 3 + 1, FLEET_ORDER.size())
	var picked_id: StringName = FLEET_ORDER[pick_idx]
	var picked_def: Dictionary = FLEET_DEFS[picked_id] as Dictionary

	# Peluang gangguan jauh lebih rendah jika bos koridor terkait telah dikalahkan.
	var boss_flag: String = str(picked_def.get("boss_flag", ""))
	if not boss_flag.is_empty() and _is_boss_defeated(defeated_boss_flags, boss_flag):
		var reduced_roll: int = posmod(world_day * 37 + pick_idx * 17, 100)
		if reduced_roll >= 30:
			return

	var picked_st: Dictionary = _fleets[picked_id] as Dictionary
	var picked_route: Dictionary = _routes[picked_id] as Dictionary
	var picked_fwd: bool = bool(picked_st.get("going_forward", true))
	var target_reg: StringName = (picked_def["dest"] as StringName) if picked_fwd else (picked_def["origin"] as StringName)
	var target_cargo: Array = _active_cargo_for_direction(picked_def, picked_fwd)
	picked_st["status"] = &"disrupted"
	picked_st["dist"] = float(picked_route["chokepoint_dist"])
	picked_st["wait_hours"] = 0.0
	picked_st["disrupted_day"] = world_day
	if economy_sim != null and economy_sim.has_method(&"sync_disruptions_from_fleets"):
		_sync_economy_disruptions(economy_sim)
	else:
		_notify_economy_disruption(
			economy_sim,
			target_reg,
			target_cargo,
			true
		)


## Menormalkan batas hari gangguan armada saat load save atau lompatan jam mundur/lintas pekan
## agar armada yang tersimpan `disrupted` di hari lain tidak pernah membeku selamanya.
func clamp_clock_bounds(cur_world_day: int, economy_sim: Object = null) -> void:
	var safe_day: int = maxi(1, cur_world_day)
	if _last_disruption_day < 0 or _last_disruption_day > safe_day:
		_last_disruption_day = 0 if safe_day < 2 else safe_day
	for fid: StringName in FLEET_ORDER:
		if not _fleets.has(fid):
			continue
		var st: Dictionary = _fleets[fid] as Dictionary
		var status: StringName = st.get("status", &"en_route") as StringName
		if status == &"disrupted":
			var disr_day: int = _sanitize_nonneg_int(st.get("disrupted_day", 0), 0)
			if disr_day <= 0 or disr_day != safe_day:
				st["status"] = &"en_route"
				st["disrupted_day"] = 0
		elif int(st.get("disrupted_day", 0)) != 0:
			st["disrupted_day"] = 0
	if economy_sim != null:
		_sync_economy_disruptions(economy_sim)


func resolve_disruption(fleet_id: StringName, economy_sim: Object = null) -> Dictionary:
	ensure_routes_built()
	if not _fleets.has(fleet_id) or not FLEET_DEFS.has(fleet_id):
		return {
			"ok": false,
			"resolved": false,
			"fleet_id": fleet_id,
		}
	var st: Dictionary = _fleets[fleet_id] as Dictionary
	if (st.get("status", &"en_route") as StringName) != &"disrupted":
		return {
			"ok": false,
			"resolved": false,
			"fleet_id": fleet_id,
		}
	var def: Dictionary = FLEET_DEFS[fleet_id] as Dictionary
	var going_fwd: bool = bool(st.get("going_forward", true))
	var active_origin: StringName = (def["origin"] as StringName) if going_fwd else (def["dest"] as StringName)
	var active_dest: StringName = (def["dest"] as StringName) if going_fwd else (def["origin"] as StringName)
	st["status"] = &"en_route"
	st["wait_hours"] = 0.0
	st["disrupted_day"] = 0
	var cargo: Array = _active_cargo_for_direction(def, going_fwd)
	if economy_sim != null and economy_sim.has_method(&"sync_disruptions_from_fleets"):
		_sync_economy_disruptions(economy_sim)
	else:
		_notify_economy_disruption(economy_sim, active_dest, cargo, false)

	var reward_item: StringName = &"bread_mila"
	if not cargo.is_empty():
		reward_item = StringName(str(cargo[0]))
	return {
		"ok": true,
		"resolved": true,
		"fleet_id": fleet_id,
		"fleet_name": str(def["name"]),
		"going_forward": going_fwd,
		"origin": active_origin,
		"dest": active_dest,
		"cargo_items": cargo,
		"reward_gold": 30,
		"reward_item": reward_item,
	}


func get_fleet_status(fid: StringName) -> StringName:
	if not _fleets.has(fid):
		return &""
	var st: Dictionary = _fleets[fid] as Dictionary
	return st.get("status", &"en_route") as StringName


func is_fleet_boat(fid: StringName) -> bool:
	if not FLEET_DEFS.has(fid):
		return false
	var def: Dictionary = FLEET_DEFS[fid] as Dictionary
	return (def.get("mode", &"cart") as StringName) == &"boat"


func sample_fleet_world_pos(fid: StringName) -> Vector2:
	ensure_routes_built()
	if not _routes.has(fid) or not _fleets.has(fid):
		return Vector2.ZERO
	var route: Dictionary = _routes[fid] as Dictionary
	var st: Dictionary = _fleets[fid] as Dictionary
	var total_len: float = float(route["total_len"])
	var dist: float = clampf(_sanitize_finite_float(st.get("dist", 0.0), 0.0), 0.0, total_len)
	return _sample_route_pos(
		route["points"] as PackedVector2Array,
		route["cum_dist"] as PackedFloat32Array,
		total_len,
		dist
	)


func get_all_fleet_states() -> Array[Dictionary]:
	ensure_routes_built()
	var result: Array[Dictionary] = []
	for fid: StringName in FLEET_ORDER:
		result.append(_build_fleet_state(fid))
	return result


func get_fleet_state(fleet_id: StringName) -> Dictionary:
	ensure_routes_built()
	if not FLEET_DEFS.has(fleet_id) or not _fleets.has(fleet_id):
		return {}
	return _build_fleet_state(fleet_id)


func get_disrupted_fleets() -> Array[Dictionary]:
	ensure_routes_built()
	var result: Array[Dictionary] = []
	for fid: StringName in FLEET_ORDER:
		var st: Dictionary = _fleets[fid] as Dictionary
		if (st.get("status", &"en_route") as StringName) == &"disrupted":
			result.append(_build_fleet_state(fid))
	return result


func get_route_points(fleet_id: StringName) -> PackedVector2Array:
	ensure_routes_built()
	if not _routes.has(fleet_id):
		return PackedVector2Array()
	var route: Dictionary = _routes[fleet_id] as Dictionary
	return route.get("points", PackedVector2Array()) as PackedVector2Array


func get_summary_line_for_region(region_id: StringName) -> String:
	ensure_routes_built()
	var canonical_reg: StringName = _canonical_region(region_id)
	var relevant: Array[Dictionary] = []
	for fid: StringName in FLEET_ORDER:
		var st_dict: Dictionary = _build_fleet_state(fid)
		var orig: StringName = st_dict["origin"] as StringName
		var dst: StringName = st_dict["dest"] as StringName
		var stops_arr: Array = st_dict.get("stops", []) as Array
		if orig == canonical_reg or dst == canonical_reg or stops_arr.has(canonical_reg):
			relevant.append(st_dict)

	if relevant.is_empty():
		var reg_label: String = ContinentGeography.canonical_region_name(String(canonical_reg))
		return "Jalur dagang sekitar %s terpantau tenang hari ini." % reg_label

	for st_dict: Dictionary in relevant:
		if (st_dict["status"] as StringName) == &"disrupted":
			var disr_target: StringName = (st_dict["dest"] as StringName) if bool(st_dict["going_forward"]) else (st_dict["origin"] as StringName)
			var dst_name: String = ContinentGeography.canonical_region_name(String(disr_target))
			return "%s terhadang di jalur menuju %s; pasokan setempat sedang tersendat." % [
				str(st_dict["name"]),
				dst_name,
			]

	for st_dict: Dictionary in relevant:
		if (st_dict["status"] as StringName) == &"delayed_rain":
			var orig_name: String = ContinentGeography.canonical_region_name(String(st_dict["origin"]))
			var dst_name: String = ContinentGeography.canonical_region_name(String(st_dict["dest"]))
			return "%s melambat diguyur hujan di rute %s - %s." % [
				str(st_dict["name"]),
				orig_name,
				dst_name,
			]

	for st_dict: Dictionary in relevant:
		if float(st_dict["wait_hours"]) > 0.0:
			var at_reg: StringName = (st_dict["origin"] as StringName) if bool(st_dict["going_forward"]) else (st_dict["dest"] as StringName)
			var at_name: String = ContinentGeography.canonical_region_name(String(at_reg))
			return "%s sedang bongkar muat muatan di %s." % [str(st_dict["name"]), at_name]

	var lead: Dictionary = relevant[0]
	var going_fwd: bool = bool(lead["going_forward"])
	var target_reg: StringName = (lead["dest"] as StringName) if going_fwd else (lead["origin"] as StringName)
	var target_name: String = ContinentGeography.canonical_region_name(String(target_reg))
	var prog_val: float = float(lead["progress"])
	var leg_pct: int = clampi(roundi((prog_val if going_fwd else (1.0 - prog_val)) * 100.0), 0, 100)
	return "%s sedang menuju %s (%d%% jalur)." % [str(lead["name"]), target_name, leg_pct]


static func _sanitize_finite_float(v: Variant, fallback: float = 0.0) -> float:
	if v is float:
		var fv: float = v as float
		return fv if is_finite(fv) else fallback
	if v is int:
		return float(v as int)
	if v is String or v is StringName:
		var s: String = str(v)
		if s.is_valid_float():
			var parsed: float = s.to_float()
			return parsed if is_finite(parsed) else fallback
	return fallback


static func _sanitize_nonneg_int(v: Variant, fallback: int = 0) -> int:
	if v is int:
		return maxi(0, v as int)
	if v is float:
		var fv: float = v as float
		if not is_finite(fv):
			return maxi(0, fallback)
		return maxi(0, int(fv))
	if v is String or v is StringName:
		var s: String = str(v)
		if s.is_valid_int():
			return maxi(0, s.to_int())
		if s.is_valid_float():
			var parsed: float = s.to_float()
			if is_finite(parsed):
				return maxi(0, int(parsed))
	return maxi(0, fallback)


func to_dict() -> Dictionary:
	var fleets_out: Dictionary = {}
	for fid: StringName in FLEET_ORDER:
		if not _fleets.has(fid):
			continue
		var st: Dictionary = _fleets[fid] as Dictionary
		var item_d: Dictionary = {
			"dist": maxf(0.0, _sanitize_finite_float(st.get("dist", 0.0), 0.0)),
			"going_forward": bool(st.get("going_forward", true)),
			"wait_hours": maxf(0.0, _sanitize_finite_float(st.get("wait_hours", 0.0), 0.0)),
			"status": String(st.get("status", &"en_route")),
			"disrupted_day": _sanitize_nonneg_int(st.get("disrupted_day", 0), 0),
		}
		var raw_pending: float = float(st.get("pending_progress", -1.0))
		var pending_p: float = raw_pending if is_finite(raw_pending) else -1.0
		if pending_p >= 0.0:
			item_d["pending_progress"] = clampf(pending_p, 0.0, 1.0)
		fleets_out[String(fid)] = item_d
	return {
		"version": 1,
		"last_disruption_day": _last_disruption_day,
		"fleets": fleets_out,
	}


func from_dict(d: Dictionary) -> void:
	reset()
	if d.is_empty():
		return
	_last_disruption_day = _sanitize_nonneg_int(d.get("last_disruption_day", 0), 0)
	var fleets_in_v: Variant = d.get("fleets", {})
	if not (fleets_in_v is Dictionary):
		return
	var fleets_in: Dictionary = fleets_in_v as Dictionary
	for fid: StringName in FLEET_ORDER:
		var key_str: String = String(fid)
		var raw_v: Variant = fleets_in.get(key_str, fleets_in.get(fid, null))
		if not (raw_v is Dictionary):
			continue
		var raw: Dictionary = raw_v as Dictionary
		var st: Dictionary = _fleets[fid] as Dictionary
		var dist_val: float = maxf(0.0, _sanitize_finite_float(raw.get("dist", 0.0), 0.0))
		var pending_p: float = -1.0
		if raw.has("pending_progress"):
			var pp_raw: float = _sanitize_finite_float(raw.get("pending_progress", -1.0), 0.0)
			pending_p = clampf(pp_raw, 0.0, 1.0) if pp_raw >= 0.0 else -1.0
		if _routes_built and _routes.has(fid):
			var total_len: float = float((_routes[fid] as Dictionary).get("total_len", 0.0))
			if pending_p >= 0.0 and total_len > 0.0:
				dist_val = clampf(pending_p, 0.0, 1.0) * total_len
				pending_p = -1.0
			else:
				dist_val = clampf(dist_val, 0.0, total_len)
		st["dist"] = dist_val
		st["pending_progress"] = pending_p
		st["going_forward"] = bool(raw.get("going_forward", true))
		st["wait_hours"] = maxf(0.0, _sanitize_finite_float(raw.get("wait_hours", 0.0), 0.0))
		var status_sn: StringName = StringName(str(raw.get("status", "en_route")))
		if status_sn != &"en_route" and status_sn != &"delayed_rain" and status_sn != &"unloading" and status_sn != &"disrupted":
			status_sn = &"en_route"
		st["status"] = status_sn
		st["disrupted_day"] = _sanitize_nonneg_int(raw.get("disrupted_day", 0), 0)


func _build_fleet_state(fid: StringName) -> Dictionary:
	var def: Dictionary = FLEET_DEFS[fid] as Dictionary
	var route: Dictionary = _routes[fid] as Dictionary
	var st: Dictionary = _fleets[fid] as Dictionary
	var total_len: float = float(route["total_len"])
	var dist: float = clampf(_sanitize_finite_float(st.get("dist", 0.0), 0.0), 0.0, total_len)
	var going_fwd: bool = bool(st.get("going_forward", true))
	var sampled: Dictionary = _sample_route(
		route["points"] as PackedVector2Array,
		route["cum_dist"] as PackedFloat32Array,
		total_len,
		dist,
		going_fwd
	)
	var status: StringName = st.get("status", &"en_route") as StringName
	var wait_h: float = maxf(0.0, _sanitize_finite_float(st.get("wait_hours", 0.0), 0.0))
	var is_loaded: bool = wait_h <= 0.0
	var progress: float = clampf(dist / total_len, 0.0, 1.0) if total_len > 0.001 else 0.0
	var active_cargo: Array = _active_cargo_for_direction(def, going_fwd)
	var active_cargo_type: StringName = (
		(def["cargo_type"] as StringName)
		if going_fwd
		else (def.get("return_cargo_type", def["cargo_type"]) as StringName)
	)
	var moving: bool = status != &"disrupted" and wait_h <= 0.0 and total_len > 0.001
	var affected_reg: StringName = (def["dest"] as StringName) if going_fwd else (def["origin"] as StringName)

	return {
		"id": fid,
		"name": str(def["name"]),
		"mode": def["mode"] as StringName,
		"cart_kind": str(def["cart_kind"]),
		"cargo_type": active_cargo_type,
		"loaded": is_loaded,
		"origin": def["origin"] as StringName,
		"dest": def["dest"] as StringName,
		"affected_region": affected_reg,
		"stops": (def.get("stops", []) as Array).duplicate(),
		"pos": sampled["pos"] as Vector2,
		"dir": sampled["dir"] as Vector2,
		"status": status,
		"going_forward": going_fwd,
		"progress": progress,
		"cargo_items": active_cargo,
		"active_cargo_items": active_cargo.duplicate(),
		"chokepoint_pos": route["chokepoint_pos"] as Vector2,
		"wait_hours": wait_h,
		"driver": str(def["driver"]),
		"speed": float(def["speed"]),
		"is_moving": moving,
	}


func _active_cargo_for_direction(def: Dictionary, going_fwd: bool) -> Array:
	var raw_items: Array = (def["cargo_items"] as Array) if going_fwd else (def.get("return_items", []) as Array)
	var out: Array = raw_items.duplicate()
	if out.is_empty():
		out = (def["cargo_items"] as Array).duplicate()
	return out


func _record_arrival(
	fid: StringName,
	def: Dictionary,
	was_going_forward: bool,
	arrival_status: StringName,
	economy_sim: Object
) -> Dictionary:
	var arrived_region: StringName = (def["dest"] as StringName) if was_going_forward else (def["origin"] as StringName)
	var arrived_cargo: Array = _active_cargo_for_direction(def, was_going_forward)
	if economy_sim != null and economy_sim.has_method(&"on_caravan_arrived"):
		economy_sim.call(&"on_caravan_arrived", arrived_region, arrived_cargo, arrival_status)
	_sync_economy_disruptions(economy_sim)
	return {
		"fleet_id": fid,
		"fleet_name": str(def["name"]),
		"region_id": arrived_region,
		"cargo_items": arrived_cargo,
		"status": arrival_status,
	}


func _sync_economy_disruptions(economy_sim: Object) -> void:
	if economy_sim != null and economy_sim.has_method(&"sync_disruptions_from_fleets"):
		economy_sim.call(&"sync_disruptions_from_fleets", get_disrupted_fleets())


func _notify_economy_disruption(
	economy_sim: Object,
	region_id: StringName,
	cargo_items: Array,
	active: bool
) -> void:
	if economy_sim != null and economy_sim.has_method(&"set_region_disrupted"):
		economy_sim.call(&"set_region_disrupted", region_id, cargo_items, active)


func _build_polyline_for_fleet(
	fid: StringName,
	def: Dictionary,
	road_map: Dictionary,
	river_map: Dictionary
) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var kpasar_goal: Vector2 = _region_center_safe(&"kpasar")
	var ibukota_goal: Vector2 = _region_center_safe(&"ibu_kota")
	match fid:
		&"kafilah_poros_barat":
			_append_corridor_segment(pts, road_map.get("lake-village", PackedVector2Array()) as PackedVector2Array, _region_center_safe(&"lake"))
			_append_corridor_segment(pts, road_map.get("road-lake", PackedVector2Array()) as PackedVector2Array, _region_center_safe(&"road"))
			_append_corridor_segment(pts, road_map.get("gate-road", PackedVector2Array()) as PackedVector2Array, _region_center_safe(&"kgate"))
			_append_corridor_segment(pts, road_map.get("city-gate", PackedVector2Array()) as PackedVector2Array, kpasar_goal)
			pts = _splice_region_road(pts, &"village", REGION_ROAD_PATHS[&"village"] as Array)
			pts = _splice_region_road(pts, &"lake", REGION_ROAD_PATHS[&"lake"] as Array)
			pts = _splice_region_road(pts, &"road", REGION_ROAD_PATHS[&"road"] as Array)
			pts = _splice_city_gate_and_pasar(pts)
		&"kafilah_lumbung_barat":
			_append_corridor_segment(pts, road_map.get("new-west", PackedVector2Array()) as PackedVector2Array, _region_center_safe(&"road"))
			_append_corridor_segment(pts, road_map.get("gate-road", PackedVector2Array()) as PackedVector2Array, _region_center_safe(&"kgate"))
			_append_corridor_segment(pts, road_map.get("city-gate", PackedVector2Array()) as PackedVector2Array, kpasar_goal)
			pts = _splice_region_road(pts, &"desa_pertanian", REGION_ROAD_PATHS[&"desa_pertanian"] as Array)
			pts = _splice_region_road(pts, &"road", REGION_ROAD_PATHS[&"road_from_west"] as Array)
			pts = _splice_city_gate_and_pasar(pts)
		&"kafilah_kebun_rempah":
			_append_corridor_segment(pts, road_map.get("new-central", PackedVector2Array()) as PackedVector2Array, _region_center_safe(&"road"))
			_append_corridor_segment(pts, road_map.get("gate-road", PackedVector2Array()) as PackedVector2Array, _region_center_safe(&"kgate"))
			_append_corridor_segment(pts, road_map.get("city-gate", PackedVector2Array()) as PackedVector2Array, kpasar_goal)
			pts = _splice_region_road(pts, &"desa_rempah", REGION_ROAD_PATHS[&"desa_rempah"] as Array)
			pts = _splice_city_gate_and_pasar(pts)
		&"kafilah_timur_mahesa":
			_append_corridor_segment(pts, road_map.get("new-south", PackedVector2Array()) as PackedVector2Array, _region_center_safe(&"swamp"))
			_append_corridor_segment(pts, road_map.get("new-coast", PackedVector2Array()) as PackedVector2Array, _region_center_safe(&"desa_ternak"))
			_append_corridor_segment(pts, road_map.get("new-east", PackedVector2Array()) as PackedVector2Array, ibukota_goal)
			pts = _splice_region_road(pts, &"desa_pesisir", REGION_ROAD_PATHS[&"desa_pesisir"] as Array)
			pts = _splice_region_road(pts, &"swamp", REGION_ROAD_PATHS[&"swamp"] as Array)
		&"kafilah_kerajaan":
			pts = _build_royal_caravan_polyline(road_map, ibukota_goal)
		&"tongkang_sungai_senja":
			pts = _build_river_barge_polyline(river_map)
		&"perahu_teluk_pesisir":
			pts = _build_coastal_bay_boat_polyline(river_map)
		_:
			pts = _build_fallback_polyline(def)
	return pts


## Menyambung segmen koridor mulus dari titik terdekat (`_nearest_point_index`) menuju `toward_goal`
## tanpa lompatan garis lurus menembus hutan maupun duplikasi titik.
func _append_corridor_segment(
	dst: PackedVector2Array,
	seg: PackedVector2Array,
	toward_goal: Vector2
) -> void:
	if seg.is_empty():
		return
	var n: int = seg.size()
	if n == 1:
		_append_point_smooth(dst, seg[0])
		return
	var go_to_start: bool = seg[0].distance_squared_to(toward_goal) < seg[n - 1].distance_squared_to(toward_goal)
	if dst.is_empty():
		if go_to_start:
			for i: int in range(n - 1, -1, -1):
				_append_point_smooth(dst, seg[i])
		else:
			for i: int in range(n):
				_append_point_smooth(dst, seg[i])
		return

	var join_pt: Vector2 = dst[dst.size() - 1]
	var join_idx: int = _nearest_point_index(seg, join_pt)
	if go_to_start:
		for i: int in range(join_idx, -1, -1):
			_append_point_smooth(dst, seg[i])
	else:
		for i: int in range(join_idx, n):
			_append_point_smooth(dst, seg[i])


func _append_point_smooth(
	dst: PackedVector2Array,
	pt: Vector2,
	max_step: float = MAX_ROUTE_SEGMENT_PX
) -> void:
	if dst.is_empty():
		dst.append(pt)
		return
	var prev: Vector2 = dst[dst.size() - 1]
	var dist_sq: float = prev.distance_squared_to(pt)
	if dist_sq < 1.0:
		return
	var dist: float = sqrt(dist_sq)
	if dist <= max_step or max_step <= 1.0:
		dst.append(pt)
		return
	var steps: int = maxi(2, ceili(dist / max_step))
	for s: int in range(1, steps + 1):
		var t: float = float(s) / float(steps)
		dst.append(prev.lerp(pt, t))


func _append_segment(dst: PackedVector2Array, seg: PackedVector2Array, reverse: bool) -> void:
	if seg.is_empty():
		return
	var count: int = seg.size()
	if reverse:
		for i: int in range(count - 1, -1, -1):
			_append_point_smooth(dst, seg[i])
	else:
		for i: int in range(count):
			_append_point_smooth(dst, seg[i])


func _nearest_point_index(poly: PackedVector2Array, target_pt: Vector2) -> int:
	var best_idx: int = 0
	var best_sq: float = INF
	for i: int in range(poly.size()):
		var sq: float = poly[i].distance_squared_to(target_pt)
		if sq < best_sq:
			best_sq = sq
			best_idx = i
	return best_idx


func _closest_point_index(poly: PackedVector2Array, target: Vector2) -> int:
	return _nearest_point_index(poly, target)


## Mengganti irisan polilin benua yang memotong suatu wilayah dengan jalur jalan lokal wilayah tersebut.
func _splice_region_road(
	pts: PackedVector2Array,
	region_id: StringName,
	local_path: Array,
	capture_grow_px: float = 0.0
) -> PackedVector2Array:
	if pts.size() < 2 or local_path.is_empty():
		return pts
	var reg_rect_i: Rect2i = WorldLayout.get_rect(region_id)
	if reg_rect_i.size == Vector2i.ZERO:
		return pts
	var origin: Vector2 = Vector2(reg_rect_i.position)
	var capture_rect: Rect2 = Rect2(reg_rect_i).grow(capture_grow_px)
	var first: int = -1
	var last: int = -1
	for i: int in range(pts.size()):
		if capture_rect.has_point(pts[i]):
			if first < 0:
				first = i
			last = i
	if first < 0:
		return pts

	var world_local: PackedVector2Array = PackedVector2Array()
	for lp_v: Variant in local_path:
		if lp_v is Vector2:
			world_local.append(origin + (lp_v as Vector2))
	if world_local.is_empty():
		return pts

	var enter_ref: Vector2 = pts[maxi(0, first - 1)]
	var exit_ref: Vector2 = pts[mini(pts.size() - 1, last + 1)]
	var fwd_score: float = (
		enter_ref.distance_to(world_local[0])
		+ exit_ref.distance_to(world_local[world_local.size() - 1])
	)
	var rev_score: float = (
		enter_ref.distance_to(world_local[world_local.size() - 1])
		+ exit_ref.distance_to(world_local[0])
	)
	var use_reverse: bool = rev_score + 1.0 < fwd_score

	var out: PackedVector2Array = PackedVector2Array()
	for i: int in range(first):
		_append_point_smooth(out, pts[i])
	if use_reverse:
		for i: int in range(world_local.size() - 1, -1, -1):
			_append_point_smooth(out, world_local[i])
	else:
		for i: int in range(world_local.size()):
			_append_point_smooth(out, world_local[i])
	for i: int in range(last + 1, pts.size()):
		_append_point_smooth(out, pts[i])
	return out


## Menyambung jalur gerobak selatan menuju Kota Lumina lewat celah Gatehouse kgate (x=1300)
## langsung ke jalan utama selatan Distrik Pasar (`kpasar`), 0 tabrakan tembok/bangunan.
func _splice_city_gate_and_pasar(pts: PackedVector2Array) -> PackedVector2Array:
	if pts.size() < 2:
		return pts
	var kgate_rect: Rect2i = WorldLayout.get_rect(&"kgate")
	var kpasar_rect: Rect2i = WorldLayout.get_rect(&"kpasar")
	if kgate_rect.size == Vector2i.ZERO or kpasar_rect.size == Vector2i.ZERO:
		return pts
	var approach_rect: Rect2 = Rect2(
		float(kgate_rect.position.x) - 64.0,
		float(kpasar_rect.position.y),
		float(kgate_rect.size.x) + 128.0,
		float(kgate_rect.end.y - kpasar_rect.position.y) + 140.0
	)
	var cut_idx: int = -1
	for i: int in range(pts.size()):
		if approach_rect.has_point(pts[i]):
			cut_idx = i
			break
	if cut_idx < 0:
		return pts

	var out: PackedVector2Array = PackedVector2Array()
	for i: int in range(cut_idx):
		_append_point_smooth(out, pts[i])
	var kg_origin: Vector2 = Vector2(kgate_rect.position)
	for lp_v: Variant in (REGION_ROAD_PATHS[&"kgate"] as Array):
		_append_point_smooth(out, kg_origin + (lp_v as Vector2))
	var kp_origin: Vector2 = Vector2(kpasar_rect.position)
	for lp_v: Variant in (REGION_ROAD_PATHS[&"kpasar"] as Array):
		_append_point_smooth(out, kp_origin + (lp_v as Vector2))
	return out


## Membangun rute `kafilah_kerajaan`: halaman logistik `kbawah` (bebas BawahWallWV_6 & KbwSW4)
## -> jalan pasar `kpasar` -> keluar lewat satu-satunya gerbang kota `Gatehouse x=1300` di `kgate`
## -> memutari luar benteng tenggara kota -> menyambung ke `city-east` & `capital` menuju `ibu_kota`.
func _build_royal_caravan_polyline(road_map: Dictionary, ibukota_goal: Vector2) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var kbw_rect: Rect2i = WorldLayout.get_rect(&"kbawah")
	var kp_rect: Rect2i = WorldLayout.get_rect(&"kpasar")
	var kg_rect: Rect2i = WorldLayout.get_rect(&"kgate")
	var kperm_rect: Rect2i = WorldLayout.get_rect(&"kpermukiman")

	if kbw_rect.size != Vector2i.ZERO and kp_rect.size != Vector2i.ZERO and kg_rect.size != Vector2i.ZERO:
		var kbw_origin: Vector2 = Vector2(kbw_rect.position)
		for lp_v: Variant in (REGION_ROAD_PATHS[&"kbawah"] as Array):
			_append_point_smooth(out, kbw_origin + (lp_v as Vector2))

		var kp_origin: Vector2 = Vector2(kp_rect.position)
		var kp_through: Array[Vector2] = [
			Vector2(8.0, 616.0),
			Vector2(672.0, 616.0),
			Vector2(672.0, 680.0),
			Vector2(800.0, 680.0),
			Vector2(800.0, 728.0),
			Vector2(792.0, 860.0),
			Vector2(792.0, 1192.0),
		]
		for lp: Vector2 in kp_through:
			_append_point_smooth(out, kp_origin + lp)

		var kg_origin: Vector2 = Vector2(kg_rect.position)
		var kg_list: Array = REGION_ROAD_PATHS[&"kgate"] as Array
		for i: int in range(kg_list.size() - 1, -1, -1):
			_append_point_smooth(out, kg_origin + (kg_list[i] as Vector2))

		# Putari luar tembok selatan kgate & timur kpermukiman di padang terbuka menuju koridor timur.
		var south_y: float = float(kg_rect.end.y) + 48.0
		var east_x: float = float(kperm_rect.end.x if kperm_rect.size != Vector2i.ZERO else kp_rect.end.x) + 96.0
		var east_join_y: float = float(kperm_rect.position.y + 360) if kperm_rect.size != Vector2i.ZERO else float(kp_rect.position.y + 480)
		_append_point_smooth(out, Vector2(float(kg_rect.end.x) + 72.0, south_y))
		_append_point_smooth(out, Vector2((float(kg_rect.end.x) + east_x) * 0.5, (south_y + float(kperm_rect.end.y)) * 0.5 + 32.0))
		_append_point_smooth(out, Vector2(east_x, float(kperm_rect.end.y) + 40.0))
		_append_point_smooth(out, Vector2(east_x + 24.0, east_join_y))

	_append_corridor_segment(out, road_map.get("city-east", PackedVector2Array()) as PackedVector2Array, Vector2(12089.6, 6614.4))
	_append_corridor_segment(out, road_map.get("capital", PackedVector2Array()) as PackedVector2Array, ibukota_goal)
	out = _splice_region_road(out, &"ibu_kota", REGION_ROAD_PATHS[&"ibu_kota_west"] as Array)
	return out


## Membangun rute `tongkang_sungai_senja`: perairan timur `lake.tscn` -> kanal air resmi `WATER_JOIN_LAKE_EAST`
## -> `RIVER outlet` -> `RIVER middle` (kanal sungai utama bebas bendung tanah `x=80..96` & `Bridge_0` di `river.tscn`,
## dengan pelindung `_splice_river_water_if_entered`) -> `RIVER estuary` -> kanal air `WATER_JOIN_SWAMP_WEST`.
func _build_river_barge_polyline(river_map: Dictionary) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var lake_rect: Rect2i = WorldLayout.get_rect(&"lake")
	if lake_rect.size != Vector2i.ZERO:
		var lk_origin: Vector2 = Vector2(lake_rect.position)
		_append_point_smooth(out, lk_origin + Vector2(1344.0, 640.0))
		_append_point_smooth(out, lk_origin + Vector2(1400.0, 672.0))
	for wp: Vector2 in WATER_JOIN_LAKE_EAST:
		_append_point_smooth(out, wp)

	var outlet_seg: PackedVector2Array = river_map.get("outlet", PackedVector2Array()) as PackedVector2Array
	var middle_seg: PackedVector2Array = river_map.get("middle", PackedVector2Array()) as PackedVector2Array
	if not outlet_seg.is_empty():
		_append_corridor_segment(out, outlet_seg, outlet_seg[outlet_seg.size() - 1])
	if not middle_seg.is_empty():
		_append_corridor_segment(out, middle_seg, middle_seg[middle_seg.size() - 1])

	var est_seg: PackedVector2Array = river_map.get("estuary", PackedVector2Array()) as PackedVector2Array
	var swamp_join_head: Vector2 = WATER_JOIN_SWAMP_WEST[0]
	if not est_seg.is_empty():
		var start_idx: int = _nearest_point_index(est_seg, out[out.size() - 1]) if not out.is_empty() else 0
		var end_idx: int = _nearest_point_index(est_seg, swamp_join_head)
		var step: int = 1 if end_idx >= start_idx else -1
		var idx: int = start_idx
		while true:
			_append_point_smooth(out, est_seg[idx])
			if idx == end_idx:
				break
			idx += step

	for wp: Vector2 in WATER_JOIN_SWAMP_WEST:
		_append_point_smooth(out, wp)
	var swamp_rect: Rect2i = WorldLayout.get_rect(&"swamp")
	if swamp_rect.size != Vector2i.ZERO:
		_append_point_smooth(out, Vector2(swamp_rect.position) + Vector2(64.0, 600.0))

	return _splice_river_water_if_entered(out)


## Pelindung alur air `river.tscn`: bila polilin perahu memotong kotak `river`, arahkan 100%
## melalui centerline ubin air sungai (`RIVER_LOCAL_WATER_CHANNEL`) sehingga 0 titik di rumput kering.
func _splice_river_water_if_entered(pts: PackedVector2Array) -> PackedVector2Array:
	var river_rect: Rect2i = WorldLayout.get_rect(&"river")
	if river_rect.size == Vector2i.ZERO or pts.size() < 2:
		return pts
	var r2: Rect2 = Rect2(river_rect)
	var first: int = -1
	var last: int = -1
	for i: int in range(pts.size()):
		if r2.has_point(pts[i]):
			if first < 0:
				first = i
			last = i
	if first < 0:
		return pts

	var rv_origin: Vector2 = Vector2(river_rect.position)
	var world_ch: PackedVector2Array = PackedVector2Array()
	for lp: Vector2 in RIVER_LOCAL_WATER_CHANNEL:
		world_ch.append(rv_origin + lp)
	var enter_idx: int = _nearest_point_index(world_ch, pts[first])
	var exit_idx: int = _nearest_point_index(world_ch, pts[last])
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in range(first):
		_append_point_smooth(out, pts[i])
	var step: int = 1 if exit_idx >= enter_idx else -1
	var idx: int = enter_idx
	while true:
		_append_point_smooth(out, world_ch[idx])
		if idx == exit_idx:
			break
		idx += step
	for i: int in range(last + 1, pts.size()):
		_append_point_smooth(out, pts[i])
	return out


## Membangun rute `perahu_teluk_pesisir`: perairan timur dermaga `GudangJala` (`FishingDock`) `desa_pesisir`
## -> menyusuri pesisir laut timur benua (100% di laut lepas luar pantai) -> masuk mulut `RIVER estuary`
## -> menyusuri muara sungai selatan hingga kanal air muara dekat `swamp`.
func _build_coastal_bay_boat_polyline(river_map: Dictionary) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var dp_rect: Rect2i = WorldLayout.get_rect(&"desa_pesisir")
	var dp_origin: Vector2 = Vector2(dp_rect.position) if dp_rect.size != Vector2i.ZERO else Vector2(34032.0, 34528.0)

	for lp: Vector2 in DESA_PESISIR_DOCK_WATER_LOCAL:
		_append_point_smooth(out, dp_origin + lp)

	var sea_departure: Vector2 = dp_origin + Vector2(1632.0, 2272.0)
	_append_point_smooth(out, sea_departure)

	var est_seg: PackedVector2Array = river_map.get("estuary", PackedVector2Array()) as PackedVector2Array
	var est_east_idx: int = 0
	var est_mouth_pt: Vector2 = Vector2(56312.0, 28366.4)
	if est_seg.size() >= 2:
		if est_seg[est_seg.size() - 1].x >= est_seg[0].x:
			est_east_idx = est_seg.size() - 1
		else:
			est_east_idx = 0
		est_mouth_pt = est_seg[est_east_idx]

	var sea_corridor: PackedVector2Array = _build_coastal_sea_corridor(sea_departure, est_mouth_pt)
	for sp: Vector2 in sea_corridor:
		_append_point_smooth(out, sp)

	var swamp_join_head: Vector2 = WATER_JOIN_SWAMP_WEST[0]
	if est_seg.size() >= 2:
		var target_idx: int = _nearest_point_index(est_seg, swamp_join_head)
		var step: int = 1 if target_idx >= est_east_idx else -1
		var idx: int = est_east_idx
		while true:
			_append_point_smooth(out, est_seg[idx])
			if idx == target_idx:
				break
			idx += step

	for wp: Vector2 in WATER_JOIN_SWAMP_WEST:
		_append_point_smooth(out, wp)
	var swamp_rect: Rect2i = WorldLayout.get_rect(&"swamp")
	if swamp_rect.size != Vector2i.ZERO:
		_append_point_smooth(out, Vector2(swamp_rect.position) + Vector2(64.0, 600.0))
	return out


func _build_coastal_sea_corridor(sea_start: Vector2, sea_end: Vector2) -> PackedVector2Array:
	var corridor: PackedVector2Array = PackedVector2Array()
	var coast: PackedVector2Array = ContinentGeography.land_polygon()
	var n: int = coast.size()
	if n < 16:
		corridor.append(sea_start)
		corridor.append(sea_end)
		return corridor

	var idx_a: int = _nearest_point_index(coast, sea_start)
	var idx_b: int = _nearest_point_index(coast, sea_end)
	var fwd_steps: int = posmod(idx_b - idx_a, n)
	var bwd_steps: int = posmod(idx_a - idx_b, n)
	var dir_step: int = 1 if fwd_steps <= bwd_steps else -1
	var total_steps: int = mini(fwd_steps, bwd_steps)
	var stride: int = 8

	var s: int = stride
	while s < total_steps:
		var ci: int = posmod(idx_a + s * dir_step, n)
		var c_prev: Vector2 = coast[posmod(ci - 4, n)]
		var c_next: Vector2 = coast[posmod(ci + 4, n)]
		var c_pt: Vector2 = coast[ci]
		var tang: Vector2 = (c_next - c_prev).normalized()
		if tang.length_squared() < 0.0001:
			tang = Vector2.RIGHT
		var n1: Vector2 = Vector2(-tang.y, tang.x)
		var n2: Vector2 = -n1
		var sea_normal: Vector2 = n1 if not ContinentGeography.is_land(c_pt + n1 * COASTAL_SEA_OFFSET_PX) else n2
		var candidate: Vector2 = _push_to_safe_open_sea(c_pt, sea_normal)
		corridor.append(candidate)
		s += stride

	corridor.append(sea_end)
	return corridor


func _push_to_safe_open_sea(shore_pt: Vector2, sea_normal: Vector2) -> Vector2:
	var dir_n: Vector2 = sea_normal.normalized() if sea_normal.length_squared() > 0.0001 else Vector2.DOWN
	for mult_i: int in range(6):
		var dist: float = COASTAL_SEA_OFFSET_PX + float(mult_i) * 80.0
		var cand: Vector2 = shore_pt + dir_n * dist
		if not ContinentGeography.is_land(cand) and _min_distance_to_any_region(cand) >= COASTAL_REGION_CLEARANCE_PX:
			return cand
	for ang_i: int in range(8):
		var ang: float = float(ang_i) * (TAU / 8.0)
		var probe_dir: Vector2 = Vector2(cos(ang), sin(ang))
		var cand_fb: Vector2 = shore_pt + probe_dir * (COASTAL_SEA_OFFSET_PX + 120.0)
		if not ContinentGeography.is_land(cand_fb) and _min_distance_to_any_region(cand_fb) >= COASTAL_REGION_CLEARANCE_PX:
			return cand_fb
	return shore_pt + dir_n * COASTAL_SEA_OFFSET_PX


func _min_distance_to_any_region(pt: Vector2) -> float:
	var best: float = INF
	for rid_v: Variant in WorldLayout.REGIONS.keys():
		var rid: StringName = rid_v as StringName
		var d: float = WorldLayout.distance_to_rect(pt, WorldLayout.get_rect(rid))
		if d < best:
			best = d
	return best


func _is_curated_boat_water_point(pt: Vector2) -> bool:
	if ContinentGeography.water_at(pt):
		return true
	var reg: StringName = WorldLayout.region_at(pt)
	if reg == &"desa_pesisir":
		var lp_dp: Vector2 = pt - Vector2(WorldLayout.get_rect(&"desa_pesisir").position)
		return lp_dp.x >= 1280.0 and lp_dp.y >= 1500.0
	if reg == &"lake":
		var lp_lk: Vector2 = pt - Vector2(WorldLayout.get_rect(&"lake").position)
		return lp_lk.x >= 1200.0 and lp_lk.y >= 560.0 and lp_lk.y <= 720.0
	if reg == &"swamp":
		var lp_sw: Vector2 = pt - Vector2(WorldLayout.get_rect(&"swamp").position)
		return lp_sw.x <= 176.0 and lp_sw.y >= 544.0 and lp_sw.y <= 656.0
	if reg == &"river":
		var lp_rv: Vector2 = pt - Vector2(WorldLayout.get_rect(&"river").position)
		for idx_rv: int in range(RIVER_LOCAL_WATER_CHANNEL.size() - 1):
			var seg_rv: Vector2 = Geometry2D.get_closest_point_to_segment(
				lp_rv,
				RIVER_LOCAL_WATER_CHANNEL[idx_rv],
				RIVER_LOCAL_WATER_CHANNEL[idx_rv + 1]
			)
			if lp_rv.distance_squared_to(seg_rv) <= 28.0 * 28.0:
				return true
		return false
	for idx_lk: int in range(WATER_JOIN_LAKE_EAST.size() - 1):
		var seg_lk: Vector2 = Geometry2D.get_closest_point_to_segment(pt, WATER_JOIN_LAKE_EAST[idx_lk], WATER_JOIN_LAKE_EAST[idx_lk + 1])
		if pt.distance_squared_to(seg_lk) <= 48.0 * 48.0:
			return true
	for idx_rw: int in range(WATER_JOIN_RIVER_WEST.size() - 1):
		var seg_rw: Vector2 = Geometry2D.get_closest_point_to_segment(pt, WATER_JOIN_RIVER_WEST[idx_rw], WATER_JOIN_RIVER_WEST[idx_rw + 1])
		if pt.distance_squared_to(seg_rw) <= 48.0 * 48.0:
			return true
	for idx_re: int in range(WATER_JOIN_RIVER_EAST.size() - 1):
		var seg_re: Vector2 = Geometry2D.get_closest_point_to_segment(pt, WATER_JOIN_RIVER_EAST[idx_re], WATER_JOIN_RIVER_EAST[idx_re + 1])
		if pt.distance_squared_to(seg_re) <= 48.0 * 48.0:
			return true
	for idx_sw: int in range(WATER_JOIN_SWAMP_WEST.size() - 1):
		var seg_sw: Vector2 = Geometry2D.get_closest_point_to_segment(pt, WATER_JOIN_SWAMP_WEST[idx_sw], WATER_JOIN_SWAMP_WEST[idx_sw + 1])
		if pt.distance_squared_to(seg_sw) <= 48.0 * 48.0:
			return true
	return false


func _ensure_points_on_water(pts: PackedVector2Array) -> PackedVector2Array:
	if pts.is_empty():
		return pts
	var cleaned: PackedVector2Array = PackedVector2Array()
	cleaned.resize(pts.size())
	for i: int in range(pts.size()):
		var pt: Vector2 = pts[i]
		if not _is_curated_boat_water_point(pt):
			pt = ContinentGeography.nearest_river_point(pt)
		cleaned[i] = pt
	return cleaned


func _build_fallback_polyline(def: Dictionary) -> PackedVector2Array:
	var a: Vector2 = _region_center_safe(def["origin"] as StringName)
	var b: Vector2 = _region_center_safe(def["dest"] as StringName)
	if a.distance_squared_to(b) < 1.0:
		b = a + Vector2(640.0, 0.0)
	var pts: PackedVector2Array = PackedVector2Array()
	pts.append(a)
	pts.append(a.lerp(b, 0.5))
	pts.append(b)
	return pts


func _region_center_safe(region_id: StringName) -> Vector2:
	var pos: Vector2 = ContinentGeography.region_center(String(region_id))
	if pos != Vector2.ZERO:
		return pos
	if REGION_MARKER_ALIASES.has(region_id):
		var alias_key: String = str(REGION_MARKER_ALIASES[region_id])
		pos = ContinentGeography.region_center(alias_key)
		if pos != Vector2.ZERO:
			return pos
	return Vector2.ZERO


func _precompute_route(pts: PackedVector2Array, chokepoint_ratio: float, is_boat: bool = false) -> Dictionary:
	var n: int = pts.size()
	var cum: PackedFloat32Array = PackedFloat32Array()
	cum.resize(n)
	var acc: float = 0.0
	if n > 0:
		cum[0] = 0.0
		for i: int in range(1, n):
			acc += pts[i - 1].distance_to(pts[i])
			cum[i] = acc
	var clamped_ratio: float = clampf(chokepoint_ratio, 0.002, 0.995) if is_boat else clampf(chokepoint_ratio, 0.48, 0.55)
	var cp_dist: float = acc * clamped_ratio
	var cp_sample: Dictionary = _sample_route(pts, cum, acc, cp_dist, true)
	return {
		"points": pts,
		"cum_dist": cum,
		"total_len": acc,
		"chokepoint_dist": cp_dist,
		"chokepoint_pos": cp_sample["pos"] as Vector2,
	}


func _sample_route_pos(
	pts: PackedVector2Array,
	cum: PackedFloat32Array,
	total_len: float,
	dist_val: float
) -> Vector2:
	var n: int = pts.size()
	if n == 0:
		return Vector2.ZERO
	if n == 1 or total_len <= 0.001:
		return pts[0]

	var safe_dist: float = dist_val if is_finite(dist_val) else 0.0
	var d: float = clampf(safe_dist, 0.0, total_len)
	var lo: int = 0
	var hi: int = n - 1
	while lo + 1 < hi:
		var mid: int = (lo + hi) >> 1
		if cum[mid] <= d:
			lo = mid
		else:
			hi = mid

	var seg_len: float = cum[hi] - cum[lo]
	var t: float = clampf((d - cum[lo]) / seg_len, 0.0, 1.0) if seg_len > 0.0001 else 0.0
	return pts[lo].lerp(pts[hi], t)


func _sample_route(
	pts: PackedVector2Array,
	cum: PackedFloat32Array,
	total_len: float,
	dist_val: float,
	going_forward: bool
) -> Dictionary:
	var n: int = pts.size()
	if n == 0:
		return {"pos": Vector2.ZERO, "dir": Vector2.RIGHT}
	if n == 1 or total_len <= 0.001:
		return {"pos": pts[0], "dir": Vector2.RIGHT if going_forward else Vector2.LEFT}

	var safe_dist2: float = dist_val if is_finite(dist_val) else 0.0
	var d: float = clampf(safe_dist2, 0.0, total_len)
	var lo: int = 0
	var hi: int = n - 1
	while lo + 1 < hi:
		var mid: int = (lo + hi) >> 1
		if cum[mid] <= d:
			lo = mid
		else:
			hi = mid

	var seg_len: float = cum[hi] - cum[lo]
	var t: float = clampf((d - cum[lo]) / seg_len, 0.0, 1.0) if seg_len > 0.0001 else 0.0
	var pos: Vector2 = pts[lo].lerp(pts[hi], t)
	var tangent: Vector2 = pts[hi] - pts[lo]
	if tangent.length_squared() < 0.0001:
		if hi + 1 < n:
			tangent = pts[hi + 1] - pts[lo]
		elif lo > 0:
			tangent = pts[hi] - pts[lo - 1]
	var dir: Vector2 = tangent.normalized() if tangent.length_squared() >= 0.0001 else Vector2.RIGHT
	if not going_forward:
		dir = -dir
	return {"pos": pos, "dir": dir}


func _is_boss_defeated(defeated_boss_flags: Dictionary, boss_flag: String) -> bool:
	if defeated_boss_flags.is_empty():
		return false
	if bool(defeated_boss_flags.get(boss_flag, false)):
		return true
	if bool(defeated_boss_flags.get(StringName(boss_flag), false)):
		return true
	return false


func _canonical_region(region_id: StringName) -> StringName:
	if REGION_ALIAS_TO_CANONICAL.has(region_id):
		return REGION_ALIAS_TO_CANONICAL[region_id] as StringName
	return region_id

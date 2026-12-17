class_name WorldEconomySim
extends RefCounted
## Mesin ekonomi regional dinamis anti-eksploitasi untuk Benua Lumina.
## Mengelola pita harga Surplus/Netral/Defisit/Tersendat [-2..+2], stok harian toko,
## kuota serap bertahap, pungutan Serikat Dagang kpasar, nol-flip lokal mutlak,
## serta cooldown hibrida reset harian anti-sleep-spam.

const TRADE_COMMODITIES: Array[StringName] = [
	&"wheat_sack",
	&"herb",
	&"wool_fleece",
	&"sea_salt",
	&"wood",
	&"fish",
	&"honey",
	&"ore",
	&"nails",
	&"pelt",
	&"grilled_fish",
	&"carrot",
	&"cabbage",
	&"fine_sand",
]

const REGION_BASELINE_SUPPLY: Dictionary = {
	&"village": {
		&"wood": 1,
		&"honey": 1,
		&"fish": 1,
		&"sea_salt": -1,
		&"nails": -1,
		&"wool_fleece": -1,
	},
	&"desa_pertanian": {
		&"wheat_sack": 2,
		&"carrot": 1,
		&"cabbage": 1,
		&"nails": -1,
		&"wood": -1,
		&"sea_salt": -1,
	},
	&"desa_rempah": {
		&"herb": 2,
		&"honey": 1,
		&"wheat_sack": -1,
		&"nails": -1,
	},
	&"desa_ternak": {
		&"wool_fleece": 2,
		&"pelt": 1,
		&"sea_salt": -1,
		&"ore": -1,
	},
	&"desa_pesisir": {
		&"sea_salt": 2,
		&"grilled_fish": 1,
		&"fish": 2,
		&"fine_sand": 1,
		&"wood": -1,
		&"nails": -1,
		&"wheat_sack": -1,
	},
	&"meadow": {
		&"wheat_sack": 1,
		&"pelt": 1,
		&"sea_salt": -1,
		&"herb": -1,
	},
	&"road": {
		&"wood": 0,
		&"wheat_sack": 0,
		&"herb": 0,
		&"sea_salt": 0,
	},
	&"kgate": {
		&"ore": 1,
		&"wheat_sack": -1,
		&"herb": -1,
		&"grilled_fish": -1,
	},
	&"kpasar": {
		&"nails": 2,
		&"ore": 1,
		&"wheat_sack": -1,
		&"carrot": -1,
		&"cabbage": -1,
		&"herb": -1,
		&"wool_fleece": -1,
		&"sea_salt": -1,
		&"honey": -1,
	},
	&"kakademi": {
		&"herb": -1,
		&"honey": -1,
		&"sea_salt": -1,
	},
	&"kbawah": {
		&"ore": 1,
		&"wheat_sack": -1,
		&"grilled_fish": -1,
		&"herb": -1,
	},
	&"kpermukiman": {
		&"wheat_sack": -1,
		&"wool_fleece": -1,
		&"honey": -1,
	},
	&"ibu_kota": {
		&"nails": 1,
		&"wheat_sack": -1,
		&"wool_fleece": -1,
		&"sea_salt": -1,
		&"herb": -1,
		&"honey": -1,
	},
	&"snow": {
		&"pelt": 1,
		&"wool_fleece": -1,
		&"wood": -1,
		&"wheat_sack": -1,
	},
}

const REGION_ALIASES: Dictionary = {
	&"new-west": &"desa_pertanian",
	&"new_west": &"desa_pertanian",
	&"new-central": &"desa_rempah",
	&"new_central": &"desa_rempah",
	&"new-east": &"desa_ternak",
	&"new_east": &"desa_ternak",
	&"new-south": &"desa_pesisir",
	&"new_south": &"desa_pesisir",
	&"capital": &"ibu_kota",
}

const SHOP_TO_REGION: Dictionary = {
	&"village_market": &"village",
	&"village_shop": &"village",
	&"village_smith": &"village",
	&"blacksmith": &"village",
	&"village_inn": &"village",
	&"village": &"village",
	&"city_market": &"kpasar",
	&"city_shop": &"kpasar",
	&"city_smith": &"kpasar",
	&"kpasar_smith": &"kpasar",
	&"city_auction": &"kpasar",
	&"kpasar_auction": &"kpasar",
	&"auction_shop": &"kpasar",
	&"kpasar_shop": &"kpasar",
	&"kpasar_market": &"kpasar",
	&"kpasar": &"kpasar",
	&"mercenary_bounty": &"kgate",
	&"bounty_shop": &"kgate",
	&"kgate_shop": &"kgate",
	&"kgate_market": &"kgate",
	&"gate_shop": &"kgate",
	&"kgate": &"kgate",
	&"night_market": &"kbawah",
	&"arena_master": &"kbawah",
	&"arena_shop": &"kbawah",
	&"kbawah_shop": &"kbawah",
	&"kbawah_market": &"kbawah",
	&"kbawah": &"kbawah",
	&"meadow_shop": &"meadow",
	&"meadow_market": &"meadow",
	&"meadow": &"meadow",
	&"road_shop": &"road",
	&"road_market": &"road",
	&"road_inn": &"road",
	&"musafir_kelana": &"road",
	&"road": &"road",
	&"academy_shop": &"kakademi",
	&"academy_market": &"kakademi",
	&"kakademi_shop": &"kakademi",
	&"kakademi_market": &"kakademi",
	&"akademi_shop": &"kakademi",
	&"kakademi": &"kakademi",
	&"cathedral_sanctum": &"kpermukiman",
	&"cathedral_shop": &"kpermukiman",
	&"kpermukiman_shop": &"kpermukiman",
	&"kpermukiman_market": &"kpermukiman",
	&"kpermukiman": &"kpermukiman",
	&"desa_pertanian_shop": &"desa_pertanian",
	&"desa_pertanian_market": &"desa_pertanian",
	&"desa_pertanian": &"desa_pertanian",
	&"pertanian_shop": &"desa_pertanian",
	&"farm_shop": &"desa_pertanian",
	&"new_west_shop": &"desa_pertanian",
	&"new_west": &"desa_pertanian",
	&"new-west": &"desa_pertanian",
	&"desa_rempah_shop": &"desa_rempah",
	&"desa_rempah_market": &"desa_rempah",
	&"desa_rempah": &"desa_rempah",
	&"rempah_shop": &"desa_rempah",
	&"herb_shop": &"desa_rempah",
	&"spice_shop": &"desa_rempah",
	&"new_central_shop": &"desa_rempah",
	&"new_central": &"desa_rempah",
	&"new-central": &"desa_rempah",
	&"desa_ternak_shop": &"desa_ternak",
	&"desa_ternak_market": &"desa_ternak",
	&"desa_ternak": &"desa_ternak",
	&"ternak_shop": &"desa_ternak",
	&"livestock_shop": &"desa_ternak",
	&"new_east_shop": &"desa_ternak",
	&"new_east": &"desa_ternak",
	&"new-east": &"desa_ternak",
	&"desa_pesisir_shop": &"desa_pesisir",
	&"desa_pesisir_market": &"desa_pesisir",
	&"desa_pesisir": &"desa_pesisir",
	&"pesisir_shop": &"desa_pesisir",
	&"coastal_shop": &"desa_pesisir",
	&"fishing_shop": &"desa_pesisir",
	&"new_south_shop": &"desa_pesisir",
	&"new_south": &"desa_pesisir",
	&"new-south": &"desa_pesisir",
	&"ibu_kota_shop": &"ibu_kota",
	&"ibu_kota_market": &"ibu_kota",
	&"ibu_kota": &"ibu_kota",
	&"capital_shop": &"ibu_kota",
	&"capital_market": &"ibu_kota",
	&"capital": &"ibu_kota",
	&"royal_market": &"ibu_kota",
	&"royal_shop": &"ibu_kota",
	&"snow_shop": &"snow",
	&"snow_market": &"snow",
	&"snow": &"snow",
}

const MARKET_DAY_DISCOUNT_MULT: float = 0.85
const SURPLUS_BUY_FLOOR_MULT: float = 0.80
const KPASAR_GUILD_TAX_MULT: float = 0.90
const KPASAR_GUILD_TAX_REDUCED_MULT: float = 0.95
const BONUS_SELL_QUOTA: int = 4
const TIER2_SELL_QUOTA: int = 8
const TIER2_SELL_CAP_MULT: float = 0.60
const TIER3_SELL_CAP_MULT: float = 0.45
const MAX_SHOP_STOCK: int = 12
const CARAVAN_STOCK_ADD_NORMAL: int = 3
const CARAVAN_STOCK_ADD_RAIN: int = 2
const DAILY_RESET_MIN_PLAY_SEC: float = 180.0
const SUPPLY_DECAY_INTERVAL_HOURS: float = 12.0

var _supply_delta: Dictionary = {}
var _daily_stock: Dictionary = {}
var _daily_sold: Dictionary = {}
var _disrupted_items: Dictionary = {}
var _last_reset_day: int = 0
var _last_reset_play_time: float = 0.0
var _decay_accum_hours: float = 0.0
var _narrative_flags: Dictionary = {}


func _init() -> void:
	reset()


func reset() -> void:
	_supply_delta.clear()
	_daily_stock.clear()
	_daily_sold.clear()
	_disrupted_items.clear()
	_last_reset_day = 0
	_last_reset_play_time = 0.0
	_decay_accum_hours = 0.0
	_narrative_flags.clear()


func last_reset_day() -> int:
	return _last_reset_day


func set_narrative_flags(flags: Dictionary) -> void:
	_narrative_flags = flags.duplicate() if not flags.is_empty() else {}


## Mengembalikan offset pita pasokan [-2..+2] berdasarkan flag kanonik 3 Benang Merah (BM1/BM2/BM3).
## Bila tidak ada flag BM yang aktif, mengembalikan 0 (hasil 100% identik dengan ekonomi dasar).
func narrative_price_band_offset(
	item_id: StringName,
	region_id: StringName,
	flags: Dictionary = {}
) -> int:
	if not is_trade_commodity(item_id):
		return 0
	var active_flags: Dictionary = _resolve_flags(flags)
	if active_flags.is_empty():
		return 0
	var reg: StringName = _normalize_region(region_id)
	var offset: int = 0

	# BM1 — Pajak & Pangan (Karung Tak Bernomor)
	if bool(active_flags.get("bm1_pajak_ditinjau_istana", false)):
		if reg == &"desa_pertanian" and (item_id == &"nails" or item_id == &"wood"):
			offset += 1
		elif reg == &"kbawah" and item_id == &"wheat_sack":
			offset -= 1
	if bool(active_flags.get("bm1_kuota_kompromi_aktif", false)):
		if (reg == &"kpasar" or reg == &"kpermukiman") and item_id == &"wheat_sack":
			offset += 1
	if bool(active_flags.get("bm1_jalur_pangan_terbuka", false)):
		if reg == &"kbawah" and item_id == &"wheat_sack":
			offset += 2
		elif reg == &"kpasar" and item_id == &"wheat_sack":
			offset -= 1

	# BM2 — Rantai Serpihan Kristal (Tapal di Jalan Sunyi)
	if bool(active_flags.get("bm2_kontrak_galih_aktif", false)):
		if reg == &"village" and (item_id == &"sea_salt" or item_id == &"nails"):
			offset += 1
		elif reg == &"desa_ternak" and item_id == &"sea_salt":
			offset += 1
	if bool(active_flags.get("bm2_jalur_tikus_disegel", false)):
		if reg == &"desa_ternak" and item_id == &"sea_salt":
			offset -= 1
		elif reg == &"road" and (item_id == &"wheat_sack" or item_id == &"wood"):
			offset += 1
	if bool(active_flags.get("bm2_peti_bertanda_dilacak", false)):
		if (reg == &"kpasar" or reg == &"ibu_kota") and item_id == &"ore":
			offset -= 1
		elif reg == &"kgate" and item_id == &"ore":
			offset += 1

	# BM3 — Rahasia Segel & Ekologi (Akar & Dermaga)
	if bool(active_flags.get("bm3_ekologi_pulih_keras", false)):
		if reg == &"desa_rempah" and item_id == &"herb":
			offset += 1
		elif reg == &"desa_pesisir" and (item_id == &"fish" or item_id == &"grilled_fish"):
			offset += 1
		elif reg == &"kakademi" and item_id == &"herb":
			offset -= 1
	if bool(active_flags.get("bm3_manifes_timur_terbuka", false)):
		if reg == &"desa_pesisir" and (item_id == &"wood" or item_id == &"nails"):
			offset += 1
		elif (reg == &"ibu_kota" or reg == &"kpasar") and (item_id == &"sea_salt" or item_id == &"ore"):
			offset += 1
		elif reg == &"desa_rempah" and item_id == &"herb":
			offset -= 1

	# Misi #4 — Nota di Balik Cap Kuningan (Anggaran Balai Dewan vs Gerbang)
	if bool(active_flags.get("bm_nota_widya_diam", false)):
		if (reg == &"kpermukiman" or reg == &"kpasar") and item_id == &"wheat_sack":
			offset += 1
		elif reg == &"kpasar" and item_id == &"ore":
			offset -= 1
	if bool(active_flags.get("bm_nota_bratasena_buka", false)):
		if reg == &"kpasar" and item_id == &"wheat_sack":
			offset -= 1
		elif reg == &"kgate" and item_id == &"ore":
			offset += 1

	# Misi #6 — Beban Gerbang Sendaru (Reformasi Cakra vs Pasokan Gandewa)
	if bool(active_flags.get("bm_sendaru_reformasi_cakra", false)):
		if reg == &"desa_pertanian" and item_id == &"wheat_sack":
			offset += 1
		elif reg == &"desa_ternak" and item_id == &"wool_fleece":
			offset += 1
	if bool(active_flags.get("bm_sendaru_pasokan_gandewa", false)):
		if reg == &"ibu_kota" and (item_id == &"ore" or item_id == &"nails"):
			offset -= 1
		elif reg == &"desa_pertanian" and item_id == &"wheat_sack":
			offset -= 1

	# Misi #7 — Sumpah Balai Tapak Senja (Koperasi Mandiri vs Piagam Garnisun)
	# Koperasi: pemburu menjual kulit buruan langsung ke desa dan kafilah, tetapi dana perawatan senjata tipis (paku langka di kgate).
	if bool(active_flags.get("bm_balai_mandiri_koperasi", false)):
		if (reg == &"desa_ternak" or reg == &"kgate") and item_id == &"pelt":
			offset += 1
		elif reg == &"kgate" and item_id == &"nails":
			offset -= 1
	# Piagam: kiriman baja dan paku Garnisun mengalir ke Balai, sedangkan buruan desa lebih jarang karena pos perbatasan didahulukan.
	if bool(active_flags.get("bm_balai_piagam_garnisun", false)):
		if reg == &"kgate" and (item_id == &"ore" or item_id == &"nails"):
			offset += 1
		elif reg == &"desa_ternak" and item_id == &"pelt":
			offset -= 1

	# Misi #8 — Lentera Kuil di Atas Retakan (Perawatan Warga vs Penjagaan Terpusat Katedral)
	# Perawatan terbuka: perajin desa merawat kaca/sumbu lentera mandiri (pasir halus & herba +1 di village/desa_rempah), pasokan kaca kota mengetat (-1 di kpermukiman/kpasar).
	if bool(active_flags.get("bm_kuil_rawat_warga", false)):
		if (reg == &"village" or reg == &"desa_rempah") and (item_id == &"fine_sand" or item_id == &"herb"):
			offset += 1
		elif (reg == &"kpermukiman" or reg == &"kpasar") and item_id == &"fine_sand":
			offset -= 1
	# Penjagaan terpusat Katedral: stok bahan lentera & herba stabil di kota (+1 di kpermukiman/kpasar), desa luar menunggu kuota (-1 pasir halus di village/desa_rempah).
	if bool(active_flags.get("bm_kuil_jaga_katedral", false)):
		if (reg == &"kpermukiman" or reg == &"kpasar") and (item_id == &"fine_sand" or item_id == &"herb"):
			offset += 1
		elif (reg == &"village" or reg == &"desa_rempah") and item_id == &"fine_sand":
			offset -= 1

	return clampi(offset, -2, 2)


## Mengembalikan pengali pungutan Serikat Dagang di kpasar (bawaan 0.90 = -10%).
## Jika monopoli/gudang Serikat terbongkar lewat BM2-C atau BM3-B, pungutan melonggar ke 0.95 (-5%).
func narrative_guild_tax_mult(flags: Dictionary = {}) -> float:
	var active_flags: Dictionary = _resolve_flags(flags)
	if active_flags.is_empty():
		return KPASAR_GUILD_TAX_MULT
	var monopoly_weakened: bool = (
		bool(active_flags.get("bm3_manifes_timur_terbuka", false))
		or bool(active_flags.get("bm3_serikat_warehouse_leaked", false))
		or bool(active_flags.get("bm2_peti_bertanda_dilacak", false))
	)
	return KPASAR_GUILD_TAX_REDUCED_MULT if monopoly_weakened else KPASAR_GUILD_TAX_MULT


func is_trade_commodity(item_id: StringName) -> bool:
	return TRADE_COMMODITIES.has(item_id)


func normalize_region_from_shop(shop_id: StringName, fallback_region: StringName = &"village") -> StringName:
	if shop_id != &"":
		if SHOP_TO_REGION.has(shop_id):
			return SHOP_TO_REGION[shop_id] as StringName
		var direct: StringName = _normalize_region(shop_id)
		if REGION_BASELINE_SUPPLY.has(direct):
			return direct
		var raw: String = String(shop_id).to_lower()
		if raw.contains("pertanian") or raw.contains("farm"):
			return &"desa_pertanian"
		if raw.contains("rempah") or raw.contains("herb"):
			return &"desa_rempah"
		if raw.contains("ternak") or raw.contains("livestock"):
			return &"desa_ternak"
		if raw.contains("pesisir") or raw.contains("coast") or raw.contains("fish"):
			return &"desa_pesisir"
		if raw.contains("ibu_kota") or raw.contains("capital") or raw.contains("royal"):
			return &"ibu_kota"
		if raw.contains("kpasar") or raw.contains("city"):
			return &"kpasar"
		if raw.contains("kgate") or raw.contains("gate") or raw.contains("bounty"):
			return &"kgate"
		if raw.contains("kbawah") or raw.contains("night") or raw.contains("arena"):
			return &"kbawah"
		if raw.contains("akademi") or raw.contains("academy"):
			return &"kakademi"
		if raw.contains("permukiman"):
			return &"kpermukiman"
		if raw.contains("meadow"):
			return &"meadow"
		if raw.contains("road"):
			return &"road"
		if raw.contains("snow"):
			return &"snow"
		if raw.contains("village"):
			return &"village"
	var fb: StringName = _normalize_region(fallback_region)
	return fb if fb != &"" else &"village"


func get_supply_level(region_id: StringName, item_id: StringName, flags: Dictionary = {}) -> int:
	if not is_trade_commodity(item_id):
		return 0
	var reg: StringName = _normalize_region(region_id)
	var base_lvl: int = _get_baseline_level(reg, item_id)
	var delta_lvl: int = _get_supply_delta(reg, item_id)
	var narr_lvl: int = narrative_price_band_offset(item_id, reg, flags)
	if _is_item_disrupted(reg, item_id):
		return clampi(mini(base_lvl + delta_lvl + narr_lvl - 1, -2), -2, 2)
	return clampi(base_lvl + delta_lvl + narr_lvl, -2, 2)


func get_supply_tag(region_id: StringName, item_id: StringName, flags: Dictionary = {}) -> Dictionary:
	var reg: StringName = _normalize_region(region_id)
	var level: int = get_supply_level(reg, item_id, flags)
	var is_disr: bool = _is_item_disrupted(reg, item_id)
	var label: String = "Pasokan Normal"
	var short_label: String = "Normal"
	if level >= 1:
		label = "Surplus Lokal"
		short_label = "Surplus"
	elif level == -1:
		label = "Defisit Lokal"
		short_label = "Defisit"
	elif level <= -2:
		label = "Pasokan Tersendat" if is_disr else "Permintaan Mendesak"
		short_label = "Mendesak"
	return {
		"level": level,
		"label": label,
		"short": short_label,
		"is_disrupted": is_disr,
	}


func effective_buy_price(
	region_id: StringName,
	item_id: StringName,
	base_buy: int,
	is_market_day: bool = false,
	flags: Dictionary = {}
) -> int:
	if base_buy <= 0:
		return 0
	if not is_trade_commodity(item_id):
		var nc_mult: float = MARKET_DAY_DISCOUNT_MULT if is_market_day else 1.0
		return maxi(1, roundi(float(base_buy) * nc_mult))

	var level: int = get_supply_level(region_id, item_id, flags)
	var mult: float = _buy_mult_for_level(level)
	if is_market_day:
		mult = maxf(SURPLUS_BUY_FLOOR_MULT, mult * MARKET_DAY_DISCOUNT_MULT)
	return maxi(1, roundi(float(base_buy) * mult))


func effective_sell_price(
	region_id: StringName,
	item_id: StringName,
	base_buy: int,
	base_sell: int,
	is_market_day: bool = false,
	has_tax_exemption: bool = false,
	flags: Dictionary = {}
) -> int:
	if base_sell <= 0 and base_buy <= 0:
		return 0
	var reg: StringName = _normalize_region(region_id)

	if not is_trade_commodity(item_id):
		var std_sell: int = base_sell if base_sell > 0 else maxi(1, int(floor(float(base_buy) * 0.5)))
		if base_buy > 0:
			var eff_buy_nc: int = effective_buy_price(reg, item_id, base_buy, is_market_day, flags)
			return mini(maxi(1, std_sell), maxi(1, eff_buy_nc - 1))
		return maxi(1, std_sell)

	var price_base: int = base_buy if base_buy > 0 else maxi(1, base_sell * 2)
	var level: int = get_supply_level(reg, item_id, flags)
	var sell_mult: float = _sell_mult_for_level(level)

	# Penjaga #2: kuota serap bertahap anti-dumping.
	var sold_today: int = _get_daily_sold(reg, item_id)
	if sold_today >= TIER2_SELL_QUOTA:
		sell_mult = minf(sell_mult, TIER3_SELL_CAP_MULT)
	elif sold_today >= BONUS_SELL_QUOTA:
		sell_mult = minf(sell_mult, TIER2_SELL_CAP_MULT)

	# Penjaga #3: pungutan Serikat Dagang di kpasar (-10% bawaan, -5% jika monopoli terbuka) kecuali bebas pajak.
	if reg == &"kpasar" and not has_tax_exemption:
		sell_mult *= narrative_guild_tax_mult(flags)

	var sell_price: int = maxi(1, roundi(float(price_base) * sell_mult))

	# Penjaga #4: nol-flip lokal mutlak (harga jual selalu < harga beli efektif di wilayah sama).
	if base_buy > 0:
		var eff_buy: int = effective_buy_price(reg, item_id, base_buy, is_market_day, flags)
		sell_price = mini(sell_price, maxi(1, eff_buy - 1))
	return sell_price


func get_shop_stock(region_id: StringName, item_id: StringName) -> int:
	if not is_trade_commodity(item_id):
		return -1
	var reg: StringName = _normalize_region(region_id)
	if _daily_stock.has(reg):
		var reg_map: Dictionary = _daily_stock[reg] as Dictionary
		if reg_map.has(item_id):
			return maxi(0, int(reg_map[item_id]))
	return _default_stock_for(reg, item_id)


func get_remaining_bonus_quota(region_id: StringName, item_id: StringName) -> int:
	if not is_trade_commodity(item_id):
		return 0
	var reg: StringName = _normalize_region(region_id)
	return maxi(0, BONUS_SELL_QUOTA - _get_daily_sold(reg, item_id))


func record_player_buy(region_id: StringName, item_id: StringName, qty: int = 1) -> void:
	if qty <= 0 or not is_trade_commodity(item_id):
		return
	var reg: StringName = _normalize_region(region_id)
	var cur: int = get_shop_stock(reg, item_id)
	if not _daily_stock.has(reg):
		_daily_stock[reg] = {}
	var reg_map: Dictionary = _daily_stock[reg] as Dictionary
	reg_map[item_id] = maxi(0, cur - qty)


func record_player_sell(region_id: StringName, item_id: StringName, qty: int = 1) -> void:
	if qty <= 0 or not is_trade_commodity(item_id):
		return
	var reg: StringName = _normalize_region(region_id)
	if not _daily_sold.has(reg):
		_daily_sold[reg] = {}
	var reg_map: Dictionary = _daily_sold[reg] as Dictionary
	reg_map[item_id] = maxi(0, int(reg_map.get(item_id, 0))) + qty


func on_caravan_arrived(
	region_id: StringName,
	cargo_items: Array,
	status: StringName = &"arrived"
) -> void:
	var reg: StringName = _normalize_region(region_id)
	var stock_add: int = CARAVAN_STOCK_ADD_RAIN if status == &"delayed_rain" else CARAVAN_STOCK_ADD_NORMAL

	for it_v: Variant in cargo_items:
		var item_id: StringName = StringName(str(it_v))
		if not is_trade_commodity(item_id):
			continue
		var cur_stock: int = get_shop_stock(reg, item_id)
		if not _daily_stock.has(reg):
			_daily_stock[reg] = {}
		var stock_map: Dictionary = _daily_stock[reg] as Dictionary
		stock_map[item_id] = mini(MAX_SHOP_STOCK, cur_stock + stock_add)

		var base_lvl: int = _get_baseline_level(reg, item_id)
		var cur_delta: int = _get_supply_delta(reg, item_id)
		var max_delta: int = -base_lvl if base_lvl < 0 else 0
		var next_delta: int = clampi(mini(cur_delta + 1, max_delta), -2, 2)
		_set_supply_delta(reg, item_id, next_delta)


func sync_disruptions_from_fleets(disrupted_fleets: Array[Dictionary]) -> void:
	_disrupted_items.clear()
	for entry: Dictionary in disrupted_fleets:
		var st_sn: StringName = StringName(str(entry.get("status", &"")))
		if st_sn != &"disrupted":
			continue
		var raw_reg: StringName = StringName(str(entry.get("affected_region", &"")))
		if raw_reg == &"":
			var going_fwd: bool = bool(entry.get("going_forward", true))
			raw_reg = StringName(str(entry.get("dest", &""))) if going_fwd else StringName(str(entry.get("origin", &"")))
		if raw_reg == &"":
			continue
		var cargo_v: Variant = entry.get("active_cargo_items", entry.get("cargo_items", []))
		if cargo_v is Array:
			set_region_disrupted(raw_reg, cargo_v as Array, true)


func advance_sim_hours(dh: float) -> void:
	if not is_finite(dh) or dh <= 0.0:
		return
	_decay_accum_hours += dh
	var steps: int = int(floor(_decay_accum_hours / SUPPLY_DECAY_INTERVAL_HOURS))
	if steps <= 0:
		return
	_decay_accum_hours = maxf(0.0, _decay_accum_hours - float(steps) * SUPPLY_DECAY_INTERVAL_HOURS)
	if _supply_delta.is_empty():
		return
	var eff_steps: int = mini(steps, 4)
	for _s: int in range(eff_steps):
		if _supply_delta.is_empty():
			break
		var reg_keys: Array = _supply_delta.keys()
		for reg_v: Variant in reg_keys:
			var reg: StringName = reg_v as StringName
			var item_map: Dictionary = _supply_delta[reg] as Dictionary
			var item_keys: Array = item_map.keys()
			for item_v: Variant in item_keys:
				var item_id: StringName = item_v as StringName
				var val: int = int(item_map[item_id])
				if val > 0:
					val -= 1
					if val == 0:
						item_map.erase(item_id)
					else:
						item_map[item_id] = val
			if item_map.is_empty():
				_supply_delta.erase(reg)


func set_region_disrupted(region_id: StringName, cargo_items: Array, active: bool) -> void:
	var reg: StringName = _normalize_region(region_id)
	if active:
		if not _disrupted_items.has(reg):
			_disrupted_items[reg] = {}
		var reg_disr: Dictionary = _disrupted_items[reg] as Dictionary
		for it_v: Variant in cargo_items:
			var item_id: StringName = StringName(str(it_v))
			if is_trade_commodity(item_id):
				reg_disr[item_id] = true
		if reg_disr.is_empty():
			_disrupted_items.erase(reg)
	else:
		if not _disrupted_items.has(reg):
			return
		if cargo_items.is_empty():
			_disrupted_items.erase(reg)
			return
		var reg_disr: Dictionary = _disrupted_items[reg] as Dictionary
		for it_v: Variant in cargo_items:
			var item_id: StringName = StringName(str(it_v))
			reg_disr.erase(item_id)
		if reg_disr.is_empty():
			_disrupted_items.erase(reg)


func clamp_clock_bounds(cur_world_day: int, cur_play_time_sec: float) -> void:
	var safe_day: int = maxi(0, cur_world_day)
	var safe_play: float = maxf(0.0, cur_play_time_sec if is_finite(cur_play_time_sec) else 0.0)
	if not is_finite(_last_reset_play_time):
		_last_reset_play_time = 0.0
	_last_reset_day = clampi(_last_reset_day, 0, safe_day)
	_last_reset_play_time = clampf(_last_reset_play_time, 0.0, safe_play)


func try_daily_reset(world_day: int, play_time_sec: float) -> bool:
	var safe_day: int = maxi(0, world_day)
	var safe_play_sec: float = maxf(0.0, play_time_sec if is_finite(play_time_sec) else 0.0)
	if not is_finite(_last_reset_play_time) or _last_reset_play_time < 0.0 or _last_reset_play_time > safe_play_sec:
		_last_reset_play_time = 0.0
	if _last_reset_day < 0:
		_last_reset_day = 0
	elif _last_reset_day > safe_day:
		_last_reset_day = maxi(0, safe_day - 1)

	var can_reset: bool = false
	if _last_reset_day == 0:
		can_reset = true
	elif safe_day > _last_reset_day and (safe_play_sec - _last_reset_play_time) >= DAILY_RESET_MIN_PLAY_SEC:
		can_reset = true
	if not can_reset:
		return false

	_daily_stock.clear()
	_daily_sold.clear()

	# Mean-reversion 1 langkah untuk delta pasokan menuju baseline (0).
	var reg_keys: Array = _supply_delta.keys()
	for reg_v: Variant in reg_keys:
		var reg: StringName = reg_v as StringName
		var item_map: Dictionary = _supply_delta[reg] as Dictionary
		var item_keys: Array = item_map.keys()
		for item_v: Variant in item_keys:
			var item_id: StringName = item_v as StringName
			var val: int = int(item_map[item_id])
			if val > 0:
				val -= 1
			elif val < 0:
				val += 1
			if val == 0:
				item_map.erase(item_id)
			else:
				item_map[item_id] = val
		if item_map.is_empty():
			_supply_delta.erase(reg)

	_last_reset_day = safe_day
	_last_reset_play_time = safe_play_sec
	return true


func get_urgent_demands() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var seen: Dictionary = {}

	# Kumpulkan semua wilayah yang relevan (baseline, delta, atau disrupted).
	var candidate_regions: Array[StringName] = []
	for reg_v: Variant in REGION_BASELINE_SUPPLY.keys():
		var reg: StringName = reg_v as StringName
		if not candidate_regions.has(reg):
			candidate_regions.append(reg)
	for reg_v: Variant in _disrupted_items.keys():
		var reg: StringName = reg_v as StringName
		if not candidate_regions.has(reg):
			candidate_regions.append(reg)
	for reg_v: Variant in _supply_delta.keys():
		var reg: StringName = reg_v as StringName
		if not candidate_regions.has(reg):
			candidate_regions.append(reg)

	for reg: StringName in candidate_regions:
		for item_id: StringName in TRADE_COMMODITIES:
			var level: int = get_supply_level(reg, item_id)
			if level <= -2:
				var pair_key: String = "%s:%s" % [String(reg), String(item_id)]
				if seen.has(pair_key):
					continue
				seen[pair_key] = true
				var tag: Dictionary = get_supply_tag(reg, item_id)
				out.append({
					"region_id": reg,
					"region_name": ContinentGeography.canonical_region_name(String(reg)),
					"item_id": item_id,
					"level": level,
					"is_disrupted": bool(tag["is_disrupted"]),
					"label": str(tag["label"]),
				})
	return out


func to_dict() -> Dictionary:
	return {
		"version": 1,
		"last_reset_day": _last_reset_day,
		"last_reset_play_time": _last_reset_play_time,
		"decay_accum_hours": _decay_accum_hours,
		"supply_delta": _nested_int_map_to_json(_supply_delta),
		"daily_stock": _nested_int_map_to_json(_daily_stock),
		"daily_sold": _nested_int_map_to_json(_daily_sold),
		"disrupted_items": _disrupted_to_json(),
	}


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


func from_dict(d: Dictionary) -> void:
	reset()
	if d.is_empty():
		return
	_last_reset_day = _sanitize_nonneg_int(d.get("last_reset_day", 0), 0)
	_last_reset_play_time = maxf(0.0, _sanitize_finite_float(d.get("last_reset_play_time", 0.0), 0.0))
	_decay_accum_hours = clampf(_sanitize_finite_float(d.get("decay_accum_hours", 0.0), 0.0), 0.0, SUPPLY_DECAY_INTERVAL_HOURS)
	_supply_delta = _json_to_nested_int_map(d.get("supply_delta", {}), -2, 2)
	_daily_stock = _json_to_nested_int_map(d.get("daily_stock", {}), 0, MAX_SHOP_STOCK)
	_daily_sold = _json_to_nested_int_map(d.get("daily_sold", {}), 0, 9999)

	var disr_v: Variant = d.get("disrupted_items", {})
	if disr_v is Dictionary:
		var disr_dict: Dictionary = disr_v as Dictionary
		for reg_k: Variant in disr_dict.keys():
			var reg: StringName = _normalize_region(StringName(str(reg_k)))
			var list_v: Variant = disr_dict[reg_k]
			if not (list_v is Array):
				continue
			var reg_map: Dictionary = {}
			for item_v: Variant in (list_v as Array):
				var item_id: StringName = StringName(str(item_v))
				if is_trade_commodity(item_id):
					reg_map[item_id] = true
			if not reg_map.is_empty():
				_disrupted_items[reg] = reg_map


func _normalize_region(region_id: StringName) -> StringName:
	if REGION_ALIASES.has(region_id):
		return REGION_ALIASES[region_id] as StringName
	return region_id


func _resolve_flags(explicit_flags: Dictionary) -> Dictionary:
	if not explicit_flags.is_empty():
		return explicit_flags
	if GameStateStore.ref != null and not GameStateStore.ref.flags.is_empty():
		return GameStateStore.ref.flags
	var ml: MainLoop = Engine.get_main_loop()
	if ml is SceneTree:
		var tree: SceneTree = ml as SceneTree
		if tree.root != null:
			var gs_node: Node = tree.root.get_node_or_null(^"GameState")
			if gs_node != null:
				var f_v: Variant = gs_node.get(&"flags")
				if f_v is Dictionary and not (f_v as Dictionary).is_empty():
					return f_v as Dictionary
	if not _narrative_flags.is_empty():
		return _narrative_flags
	return {}


func _get_baseline_level(reg: StringName, item_id: StringName) -> int:
	if not REGION_BASELINE_SUPPLY.has(reg):
		return 0
	var reg_map: Dictionary = REGION_BASELINE_SUPPLY[reg] as Dictionary
	return int(reg_map.get(item_id, 0))


func _get_supply_delta(reg: StringName, item_id: StringName) -> int:
	if not _supply_delta.has(reg):
		return 0
	var reg_map: Dictionary = _supply_delta[reg] as Dictionary
	return int(reg_map.get(item_id, 0))


func _set_supply_delta(reg: StringName, item_id: StringName, val: int) -> void:
	if val == 0:
		if _supply_delta.has(reg):
			var reg_map: Dictionary = _supply_delta[reg] as Dictionary
			reg_map.erase(item_id)
			if reg_map.is_empty():
				_supply_delta.erase(reg)
		return
	if not _supply_delta.has(reg):
		_supply_delta[reg] = {}
	var reg_map2: Dictionary = _supply_delta[reg] as Dictionary
	reg_map2[item_id] = clampi(val, -2, 2)


func _get_daily_sold(reg: StringName, item_id: StringName) -> int:
	if not _daily_sold.has(reg):
		return 0
	var reg_map: Dictionary = _daily_sold[reg] as Dictionary
	return maxi(0, int(reg_map.get(item_id, 0)))


func _is_item_disrupted(reg: StringName, item_id: StringName) -> bool:
	if not _disrupted_items.has(reg):
		return false
	var reg_map: Dictionary = _disrupted_items[reg] as Dictionary
	return bool(reg_map.get(item_id, false))


func _default_stock_for(reg: StringName, item_id: StringName) -> int:
	var level: int = get_supply_level(reg, item_id)
	if level >= 1:
		return 5
	if level == 0:
		return 3
	return 2


func _buy_mult_for_level(level: int) -> float:
	if level >= 1:
		return 0.85
	if level == 0:
		return 1.00
	if level == -1:
		return 1.15
	return 1.25


func _sell_mult_for_level(level: int) -> float:
	if level >= 1:
		return 0.45
	if level == 0:
		return 0.55
	if level == -1:
		return 0.95
	return 1.10


func _nested_int_map_to_json(src: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for reg_k: Variant in src.keys():
		var item_map: Dictionary = src[reg_k] as Dictionary
		if item_map.is_empty():
			continue
		var sub: Dictionary = {}
		for item_k: Variant in item_map.keys():
			sub[String(item_k)] = int(item_map[item_k])
		out[String(reg_k)] = sub
	return out


func _json_to_nested_int_map(raw_v: Variant, min_val: int, max_val: int) -> Dictionary:
	var out: Dictionary = {}
	if not (raw_v is Dictionary):
		return out
	var raw: Dictionary = raw_v as Dictionary
	for reg_k: Variant in raw.keys():
		var reg: StringName = _normalize_region(StringName(str(reg_k)))
		var sub_v: Variant = raw[reg_k]
		if not (sub_v is Dictionary):
			continue
		var sub_in: Dictionary = sub_v as Dictionary
		var sub_out: Dictionary = {}
		for item_k: Variant in sub_in.keys():
			var item_id: StringName = StringName(str(item_k))
			if not is_trade_commodity(item_id):
				continue
			sub_out[item_id] = clampi(int(sub_in[item_k]), min_val, max_val)
		if not sub_out.is_empty():
			out[reg] = sub_out
	return out


func _disrupted_to_json() -> Dictionary:
	var out: Dictionary = {}
	for reg_k: Variant in _disrupted_items.keys():
		var reg_map: Dictionary = _disrupted_items[reg_k] as Dictionary
		var arr: Array[String] = []
		for item_k: Variant in reg_map.keys():
			if bool(reg_map[item_k]):
				arr.append(String(item_k))
		if not arr.is_empty():
			out[String(reg_k)] = arr
	return out

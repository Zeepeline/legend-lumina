class_name CaravanTradeDatabase
extends RefCounted
## Sistem Barter & Pertukaran Komoditas Kafilah Lintas Wilayah di 5 Pos Persinggahan Benua Lumina.
## Mencerminkan arus ekonomi kanonik BENUA_LUMINA.md (bijih desa, gandum Desa Kincir, perbekalan jalan raya,
## dan komoditas Kota Lumina) dengan kuota 1x per tawaran per hari + Lot Spesial Hari Pasar.

const REGIONAL_OFFERS: Dictionary = {
	&"village": [
		{
			"id": &"barter_vil_ore_hipot",
			"name_key": "barter_vil_ore_hipot_name",
			"cost_gold": 0,
			"give_items": {"ore": 2, "pelt": 1},
			"reward_gold": 35,
			"reward_items": {"hi_potion": 1},
			"icon_id": &"hi_potion",
		},
		{
			"id": &"barter_vil_honey_ether",
			"name_key": "barter_vil_honey_ether_name",
			"cost_gold": 0,
			"give_items": {"honey": 2},
			"reward_gold": 25,
			"reward_items": {"ether": 1},
			"icon_id": &"ether",
		},
	],
	&"meadow": [
		{
			"id": &"barter_mdw_fish_bread",
			"name_key": "barter_mdw_fish_bread_name",
			"cost_gold": 0,
			"give_items": {"fish": 2},
			"reward_gold": 0,
			"reward_items": {"bread_mila": 2, "honey": 1},
			"icon_id": &"bread_mila",
		},
		{
			"id": &"barter_mdw_tusk_gold",
			"name_key": "barter_mdw_tusk_gold_name",
			"cost_gold": 0,
			"give_items": {"tusk": 2, "pelt": 1},
			"reward_gold": 55,
			"reward_items": {"bread_mila": 1},
			"icon_id": &"bread_mila",
		},
	],
	&"road": [
		{
			"id": &"barter_rd_bread_ether",
			"name_key": "barter_rd_bread_ether_name",
			"cost_gold": 0,
			"give_items": {"bread_mila": 2},
			"reward_gold": 30,
			"reward_items": {"ether": 1},
			"icon_id": &"ether",
		},
		{
			"id": &"barter_rd_jelly_shard",
			"name_key": "barter_rd_jelly_shard_name",
			"cost_gold": 0,
			"give_items": {"jelly": 3, "tusk": 1},
			"reward_gold": 0,
			"reward_items": {"shard": 1},
			"icon_id": &"shard",
		},
		{
			"id": &"barter_rd_ember_extract",
			"name_key": "barter_rd_ember_extract_name",
			"cost_gold": 0,
			"give_items": {"jelly": 2, "ore": 1},
			"reward_gold": 12,
			"reward_items": {"ember_gel": 1},
			"icon_id": &"ember_gel",
		},
	],
	&"kgate": [
		{
			"id": &"barter_city_gfish_gold",
			"name_key": "barter_city_gfish_gold_name",
			"cost_gold": 0,
			"give_items": {"grilled_fish": 2, "honey": 1},
			"reward_gold": 85,
			"reward_items": {},
			"icon_id": &"grilled_fish",
		},
		{
			"id": &"barter_city_ore_shard",
			"name_key": "barter_city_ore_shard_name",
			"cost_gold": 0,
			"give_items": {"ore": 3, "tusk": 1},
			"reward_gold": 20,
			"reward_items": {"shard": 1},
			"icon_id": &"shard",
		},
		{
			"id": &"barter_city_ember_bounty",
			"name_key": "barter_city_ember_bounty_name",
			"cost_gold": 0,
			"give_items": {"ember_gel": 2},
			"reward_gold": 20,
			"reward_items": {"hi_potion": 1},
			"icon_id": &"hi_potion",
		},
	],
	&"kpasar": [
		{
			"id": &"barter_mkt_gfish_gold",
			"name_key": "barter_city_gfish_gold_name",
			"cost_gold": 0,
			"give_items": {"grilled_fish": 2, "honey": 1},
			"reward_gold": 90,
			"reward_items": {},
			"icon_id": &"grilled_fish",
		},
		{
			"id": &"barter_mkt_ore_shard",
			"name_key": "barter_city_ore_shard_name",
			"cost_gold": 0,
			"give_items": {"ore": 3, "tusk": 1},
			"reward_gold": 25,
			"reward_items": {"shard": 1},
			"icon_id": &"shard",
		},
		{
			"id": &"barter_mkt_ember_bounty",
			"name_key": "barter_city_ember_bounty_name",
			"cost_gold": 0,
			"give_items": {"ember_gel": 2},
			"reward_gold": 25,
			"reward_items": {"hi_potion": 1},
			"icon_id": &"hi_potion",
		},
	],
}

const MARKET_DAY_SPECIAL: Dictionary = {
	"id": &"barter_market_day_special",
	"name_key": "barter_market_special_name",
	"cost_gold": 85,
	"give_items": {"ore": 1},
	"reward_gold": 0,
	"reward_items": {"shard": 1, "hi_potion": 1},
	"icon_id": &"shard",
}


static func _used_flag_key(world_day: int, offer_id: StringName) -> String:
	return "caravan_barter_%d_%s" % [world_day, String(offer_id)]


static func _normalize_origin(origin_id: StringName) -> StringName:
	if REGIONAL_OFFERS.has(origin_id):
		return origin_id
	if origin_id in [&"kpermukiman", &"kakademi", &"kbawah"]:
		return &"kpasar"
	return &"village"


static func offers_for(origin_id: StringName, gs: GameStateStore) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if gs == null:
		return out
	var key_id: StringName = _normalize_origin(origin_id)
	var base_list: Array = REGIONAL_OFFERS.get(key_id, REGIONAL_OFFERS[&"village"]) as Array
	for raw_v: Variant in base_list:
		out.append(_build_offer_state(raw_v as Dictionary, gs))
	if gs.is_market_day():
		out.append(_build_offer_state(MARKET_DAY_SPECIAL, gs))
	return out


static func get_offer(offer_id: StringName) -> Dictionary:
	if (MARKET_DAY_SPECIAL["id"] as StringName) == offer_id:
		return MARKET_DAY_SPECIAL
	for k: Variant in REGIONAL_OFFERS.keys():
		var arr: Array = REGIONAL_OFFERS[k] as Array
		for raw_v: Variant in arr:
			var d: Dictionary = raw_v as Dictionary
			if (d["id"] as StringName) == offer_id:
				return d
	return {}


static func can_afford(gs: GameStateStore, offer: Dictionary) -> bool:
	if gs == null or offer.is_empty():
		return false
	var oid: StringName = offer["id"] as StringName
	if bool(gs.flags.get(_used_flag_key(gs.world_day, oid), false)):
		return false
	if oid == &"barter_market_day_special" and not gs.is_market_day():
		return false
	if gs.gold < int(offer.get("cost_gold", 0)):
		return false
	var give: Dictionary = offer.get("give_items", {}) as Dictionary
	for ik: Variant in give.keys():
		var iid: StringName = StringName(str(ik))
		if InventoryLogic.count_item(gs.inventory, iid) < int(give[ik]):
			return false
	return true


static func _build_offer_state(offer: Dictionary, gs: GameStateStore) -> Dictionary:
	var oid: StringName = offer["id"] as StringName
	var used: bool = bool(gs.flags.get(_used_flag_key(gs.world_day, oid), false))
	var affordable: bool = (not used) and can_afford(gs, offer)
	return {
		"offer": offer,
		"id": oid,
		"used": used,
		"can_trade": affordable,
		"cost_text": format_cost(gs, offer),
		"reward_text": format_reward(offer),
	}


static func format_cost(gs: GameStateStore, offer: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	var cg: int = int(offer.get("cost_gold", 0))
	if cg > 0:
		parts.append("%dG" % cg)
	var give: Dictionary = offer.get("give_items", {}) as Dictionary
	for ik: Variant in give.keys():
		var iid: StringName = StringName(str(ik))
		var have: int = InventoryLogic.count_item(gs.inventory, iid) if gs != null else 0
		parts.append("%s %d/%d" % [ItemDatabase.display_name(iid), have, int(give[ik])])
	return " + ".join(parts)


static func format_reward(offer: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	var rew_items: Dictionary = offer.get("reward_items", {}) as Dictionary
	for rk: Variant in rew_items.keys():
		var rid: StringName = StringName(str(rk))
		parts.append("+%d %s" % [int(rew_items[rk]), ItemDatabase.display_name(rid)])
	var rg: int = int(offer.get("reward_gold", 0))
	if rg > 0:
		parts.append("+%dG" % rg)
	return " · ".join(parts)


static func execute_trade(gs: GameStateStore, offer_id: StringName) -> Dictionary:
	var offer: Dictionary = get_offer(offer_id)
	if not can_afford(gs, offer):
		return {"ok": false}
	var cg: int = int(offer.get("cost_gold", 0))
	if cg > 0:
		gs.gold -= cg
	var give: Dictionary = offer.get("give_items", {}) as Dictionary
	for ik: Variant in give.keys():
		var iid: StringName = StringName(str(ik))
		if not InventoryLogic.remove_item(gs.inventory, iid, int(give[ik])):
			return {"ok": false}
	var rew_items: Dictionary = offer.get("reward_items", {}) as Dictionary
	for rk: Variant in rew_items.keys():
		var rid: StringName = StringName(str(rk))
		gs.add_item(rid, int(rew_items[rk]))
	var rg: int = int(offer.get("reward_gold", 0))
	if rg > 0:
		gs.gold += rg
	gs.flags[_used_flag_key(gs.world_day, offer_id)] = true
	gs.flags["caravan_trades_done"] = int(gs.flags.get("caravan_trades_done", 0)) + 1
	if EventsBus.ref != null:
		EventsBus.ref.inventory_changed.emit()
		EventsBus.ref.player_stats_changed.emit()
	return {
		"ok": true,
		"reward_text": format_reward(offer),
	}

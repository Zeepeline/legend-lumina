class_name AnglerGuildDatabase
extends RefCounted
## Sistem Serikat Pemancing Desa Muara & Tonggak Rekor Perairan Benua Lumina.
## Menyediakan 4 pangkat pemancing, Pesanan Ikan Harian bereaksi Hari Pasar (+25% Emas),
## serta 3 Tonggak Rekor Spesies (2/6, 4/6, 6/6) yang dapat diklaim di Jurnal.

const ORDER_THEMES: Array[Dictionary] = [
	{"id": &"order_muara_salt", "name_key": "angler_order_muara_name", "desc_key": "angler_order_muara_desc", "featured_species": &"barbel_river"},
	{"id": &"order_kincir_feast", "name_key": "angler_order_kincir_name", "desc_key": "angler_order_kincir_desc", "featured_species": &"carp_village"},
	{"id": &"order_temple_pilgrim", "name_key": "angler_order_temple_name", "desc_key": "angler_order_temple_desc", "featured_species": &"gourami_lake"},
	{"id": &"order_city_banquet", "name_key": "angler_order_city_name", "desc_key": "angler_order_city_desc", "featured_species": &"arowana_lumina"},
]

const BASE_ORDER_NEED_FISH: int = 2
const BASE_ORDER_GOLD: int = 52
const BASE_ORDER_EXP: int = 35

const MILESTONES: Array[Dictionary] = [
	{
		"need": 2,
		"flag": "angler_ms_2_claimed",
		"name_key": "angler_ms_2_name",
		"gold": 55,
		"exp": 35,
		"item_id": &"honey",
		"item_qty": 1,
	},
	{
		"need": 4,
		"flag": "angler_ms_4_claimed",
		"name_key": "angler_ms_4_name",
		"gold": 110,
		"exp": 75,
		"item_id": &"hi_potion",
		"item_qty": 1,
	},
	{
		"need": 6,
		"flag": "angler_ms_6_claimed",
		"name_key": "angler_ms_6_name",
		"gold": 220,
		"exp": 150,
		"item_id": &"shard",
		"item_qty": 1,
	},
]


static func completed_orders(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	return maxi(0, int(gs.flags.get("angler_orders_completed", 0)))


static func rank_title_for(gs: GameStateStore) -> String:
	if gs == null:
		return TranslationServer.translate("angler_rank_1")
	var sp_cnt: int = gs.caught_fish_species.size()
	var total_f: int = gs.fish_count
	if sp_cnt >= 6:
		return TranslationServer.translate("angler_rank_4")
	if sp_cnt >= 4:
		return TranslationServer.translate("angler_rank_3")
	if sp_cnt >= 2 or total_f >= 4:
		return TranslationServer.translate("angler_rank_2")
	return TranslationServer.translate("angler_rank_1")


static func _order_done_flag(world_day: int) -> String:
	return "angler_order_done_%d" % maxi(1, world_day)


static func effective_order_gold(is_market_day: bool) -> int:
	if is_market_day:
		return roundi(float(BASE_ORDER_GOLD) * 1.25)
	return BASE_ORDER_GOLD


static func daily_order_for(gs: GameStateStore) -> Dictionary:
	if gs == null:
		return {}
	var day_n: int = maxi(1, gs.world_day)
	var theme: Dictionary = ORDER_THEMES[posmod(day_n - 1, ORDER_THEMES.size())]
	var done: bool = bool(gs.flags.get(_order_done_flag(day_n), false))
	var have_fish: int = InventoryLogic.count_item(gs.inventory, &"fish")
	var is_mkt: bool = gs.is_market_day()
	return {
		"theme": theme,
		"id": theme["id"] as StringName,
		"need_fish": BASE_ORDER_NEED_FISH,
		"have_fish": have_fish,
		"done": done,
		"can_deliver": (not done) and have_fish >= BASE_ORDER_NEED_FISH,
		"gold": effective_order_gold(is_mkt),
		"exp": BASE_ORDER_EXP,
		"market_bonus": is_mkt,
	}


static func deliver_daily_order(gs: GameStateStore) -> Dictionary:
	var order: Dictionary = daily_order_for(gs)
	if order.is_empty() or not bool(order.get("can_deliver", false)):
		return {"ok": false}
	if not InventoryLogic.remove_item(gs.inventory, &"fish", BASE_ORDER_NEED_FISH):
		return {"ok": false}
	var g_rw: int = int(order["gold"])
	var ex_rw: int = int(order["exp"])
	gs.flags[_order_done_flag(gs.world_day)] = true
	var next_cnt: int = completed_orders(gs) + 1
	gs.flags["angler_orders_completed"] = next_cnt
	gs.grant_rewards(ex_rw, g_rw)
	if EventsBus.ref != null:
		EventsBus.ref.inventory_changed.emit()
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.quest_updated.emit()
	return {
		"ok": true,
		"gold": g_rw,
		"exp": ex_rw,
		"total_orders": next_cnt,
	}


static func format_milestone_reward(ms: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	parts.append("+%dG · +%d EXP" % [int(ms["gold"]), int(ms["exp"])])
	var iid: StringName = ms["item_id"] as StringName
	var qty: int = int(ms["item_qty"])
	if iid != &"" and qty > 0:
		parts.append("+%d %s" % [qty, ItemDatabase.display_name(iid)])
	return " · ".join(parts)


static func can_claim_milestone(gs: GameStateStore, need_species: int) -> bool:
	if gs == null:
		return false
	for ms: Dictionary in MILESTONES:
		if int(ms["need"]) == need_species:
			if bool(gs.flags.get(str(ms["flag"]), false)):
				return false
			return gs.caught_fish_species.size() >= need_species
	return false


static func claim_milestone(gs: GameStateStore, need_species: int) -> Dictionary:
	if not can_claim_milestone(gs, need_species):
		return {"ok": false}
	for ms: Dictionary in MILESTONES:
		if int(ms["need"]) == need_species:
			gs.flags[str(ms["flag"])] = true
			var g: int = int(ms["gold"])
			var ex: int = int(ms["exp"])
			gs.grant_rewards(ex, g)
			var iid: StringName = ms["item_id"] as StringName
			var qty: int = int(ms["item_qty"])
			if iid != &"" and qty > 0:
				gs.add_item(iid, qty)
			if EventsBus.ref != null:
				EventsBus.ref.inventory_changed.emit()
				EventsBus.ref.player_stats_changed.emit()
			return {
				"ok": true,
				"reward_text": format_milestone_reward(ms),
			}
	return {"ok": false}

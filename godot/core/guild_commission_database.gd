class_name GuildCommissionDatabase
extends RefCounted
## Sistem Komisi Harian Serikat Pengelana & Warga di 5 Papan Warta Benua Lumina.
## Memilih 2 komisi harian deterministik per papan berdasarkan (world_day, board_id),
## memberikan bonus +25% Emas pada Hari Pasar, serta melacak pangkat Serikat Pengelana.

const TEMPLATES: Array[Dictionary] = [
	{
		"id": &"comm_village_ore",
		"boards": [&"board_village", &"board_city"],
		"kind": "deliver_item",
		"item_id": &"ore",
		"need": 2,
		"name_key": "comm_village_ore_name",
		"desc_key": "comm_village_ore_desc",
		"gold": 48,
		"exp": 32,
	},
	{
		"id": &"comm_village_fish",
		"boards": [&"board_village", &"board_market"],
		"kind": "deliver_item",
		"item_id": &"fish",
		"need": 2,
		"name_key": "comm_village_fish_name",
		"desc_key": "comm_village_fish_desc",
		"gold": 42,
		"exp": 28,
	},
	{
		"id": &"comm_market_honey",
		"boards": [&"board_market", &"board_dewan"],
		"kind": "deliver_item",
		"item_id": &"honey",
		"need": 2,
		"name_key": "comm_market_honey_name",
		"desc_key": "comm_market_honey_desc",
		"gold": 54,
		"exp": 34,
	},
	{
		"id": &"comm_academy_jelly",
		"boards": [&"board_academy", &"board_market"],
		"kind": "deliver_item",
		"item_id": &"jelly",
		"need": 3,
		"name_key": "comm_academy_jelly_name",
		"desc_key": "comm_academy_jelly_desc",
		"gold": 46,
		"exp": 36,
	},
	{
		"id": &"comm_garrison_pelt",
		"boards": [&"board_city", &"board_dewan"],
		"kind": "deliver_item",
		"item_id": &"pelt",
		"need": 2,
		"name_key": "comm_garrison_pelt_name",
		"desc_key": "comm_garrison_pelt_desc",
		"gold": 58,
		"exp": 38,
	},
	{
		"id": &"comm_forge_tusk",
		"boards": [&"board_city", &"board_village"],
		"kind": "deliver_item",
		"item_id": &"tusk",
		"need": 2,
		"name_key": "comm_forge_tusk_name",
		"desc_key": "comm_forge_tusk_desc",
		"gold": 62,
		"exp": 40,
	},
	{
		"id": &"comm_academy_shard",
		"boards": [&"board_academy", &"board_dewan"],
		"kind": "deliver_item",
		"item_id": &"shard",
		"need": 1,
		"name_key": "comm_academy_shard_name",
		"desc_key": "comm_academy_shard_desc",
		"gold": 95,
		"exp": 55,
	},
	{
		"id": &"comm_daily_angler",
		"boards": [&"board_village", &"board_market", &"board_dewan"],
		"kind": "daily_stat",
		"stat_key": "fish_count",
		"need": 2,
		"name_key": "comm_daily_angler_name",
		"desc_key": "comm_daily_angler_desc",
		"gold": 50,
		"exp": 35,
	},
	{
		"id": &"comm_daily_artisan",
		"boards": [&"board_village", &"board_market", &"board_academy"],
		"kind": "daily_stat",
		"stat_key": "craft_count",
		"need": 1,
		"name_key": "comm_daily_artisan_name",
		"desc_key": "comm_daily_artisan_desc",
		"gold": 45,
		"exp": 32,
	},
	{
		"id": &"comm_daily_patrol",
		"boards": [&"board_city", &"board_dewan", &"board_academy"],
		"kind": "daily_stat",
		"stat_key": "kill_count",
		"need": 4,
		"name_key": "comm_daily_patrol_name",
		"desc_key": "comm_daily_patrol_desc",
		"gold": 64,
		"exp": 44,
	},
]


static func completed_total(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	return maxi(0, int(gs.flags.get("guild_commissions_done", 0)))


static func rank_title_for(total_done: int) -> String:
	if total_done >= 12:
		return TranslationServer.translate("guild_rank_4")
	if total_done >= 7:
		return TranslationServer.translate("guild_rank_3")
	if total_done >= 3:
		return TranslationServer.translate("guild_rank_2")
	return TranslationServer.translate("guild_rank_1")


static func get_template(comm_id: StringName) -> Dictionary:
	for t: Dictionary in TEMPLATES:
		if (t["id"] as StringName) == comm_id:
			return t
	return {}


static func _stat_value(gs: GameStateStore, stat_key: String) -> int:
	if gs == null:
		return 0
	match stat_key:
		"fish_count":
			return gs.fish_count
		"craft_count":
			return gs.craft_count
		"kill_count":
			return gs.kill_count
		_:
			return 0


static func _take_flag_key(world_day: int, comm_id: StringName) -> String:
	return "comm_take_%d_%s" % [world_day, String(comm_id)]


static func _done_flag_key(world_day: int, comm_id: StringName) -> String:
	return "comm_done_%d_%s" % [world_day, String(comm_id)]


static func effective_gold(tmpl: Dictionary, is_market_day: bool) -> int:
	var base_g: int = int(tmpl.get("gold", 40))
	if is_market_day:
		return roundi(float(base_g) * 1.25)
	return base_g


## Mengembalikan 2 komisi harian deterministik untuk papan & hari dunia aktif.
static func daily_commissions_for(board_id: StringName, gs: GameStateStore) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if gs == null:
		return out
	var eff_board: StringName = board_id if board_id != &"" else &"board_village"
	var pool: Array[Dictionary] = []
	for t: Dictionary in TEMPLATES:
		var boards: Array = t["boards"] as Array
		if boards.has(eff_board):
			pool.append(t)
	if pool.size() < 2:
		pool = TEMPLATES.duplicate()

	var day_n: int = maxi(1, gs.world_day)
	var b_seed: int = absi(String(eff_board).hash()) % 97
	var idx_a: int = posmod(day_n * 3 + b_seed, pool.size())
	var idx_b: int = posmod(idx_a + 1 + (day_n + b_seed) % maxi(1, pool.size() - 1), pool.size())
	if idx_b == idx_a:
		idx_b = (idx_a + 1) % pool.size()

	var is_mkt: bool = gs.is_market_day()
	for idx: int in [idx_a, idx_b]:
		var tmpl: Dictionary = pool[idx]
		out.append(_build_entry_state(tmpl, gs, is_mkt))
	return out


static func _build_entry_state(tmpl: Dictionary, gs: GameStateStore, is_mkt: bool) -> Dictionary:
	var cid: StringName = tmpl["id"] as StringName
	var kind: String = str(tmpl["kind"])
	var need: int = int(tmpl["need"])
	var done_k: String = _done_flag_key(gs.world_day, cid)
	var take_k: String = _take_flag_key(gs.world_day, cid)
	var is_done: bool = bool(gs.flags.get(done_k, false))
	var status: String = "available"
	var progress_txt: String = ""

	if is_done:
		status = "done"
		progress_txt = "%d/%d" % [need, need]
	elif kind == "deliver_item":
		var iid: StringName = tmpl["item_id"] as StringName
		var have: int = InventoryLogic.count_item(gs.inventory, iid)
		progress_txt = "%s %d/%d" % [ItemDatabase.display_name(iid), mini(have, need), need]
		status = "ready" if have >= need else "insufficient"
	else:
		var cur_v: int = _stat_value(gs, str(tmpl.get("stat_key", "")))
		if not gs.flags.has(take_k):
			status = "available"
			progress_txt = "0/%d" % need
		else:
			var base_v: int = int(gs.flags.get(take_k, cur_v))
			var gained: int = maxi(0, cur_v - base_v)
			progress_txt = "%d/%d" % [mini(gained, need), need]
			status = "ready" if gained >= need else "active"

	return {
		"template": tmpl,
		"id": cid,
		"kind": kind,
		"status": status,
		"progress": progress_txt,
		"gold": effective_gold(tmpl, is_mkt),
		"exp": int(tmpl.get("exp", 30)),
		"market_bonus": is_mkt,
	}


static func accept_commission(gs: GameStateStore, comm_id: StringName) -> bool:
	if gs == null:
		return false
	var tmpl: Dictionary = get_template(comm_id)
	if tmpl.is_empty() or str(tmpl.get("kind", "")) != "daily_stat":
		return false
	var done_k: String = _done_flag_key(gs.world_day, comm_id)
	var take_k: String = _take_flag_key(gs.world_day, comm_id)
	if bool(gs.flags.get(done_k, false)) or gs.flags.has(take_k):
		return false
	gs.flags[take_k] = _stat_value(gs, str(tmpl.get("stat_key", "")))
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	return true


static func claim_commission(gs: GameStateStore, comm_id: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var tmpl: Dictionary = get_template(comm_id)
	if tmpl.is_empty():
		return {"ok": false}
	var state: Dictionary = _build_entry_state(tmpl, gs, gs.is_market_day())
	if str(state.get("status", "")) != "ready":
		return {"ok": false}

	var kind: String = str(tmpl["kind"])
	if kind == "deliver_item":
		var iid: StringName = tmpl["item_id"] as StringName
		var need: int = int(tmpl["need"])
		if not InventoryLogic.remove_item(gs.inventory, iid, need):
			return {"ok": false}
		if EventsBus.ref != null:
			EventsBus.ref.inventory_changed.emit()

	var done_k: String = _done_flag_key(gs.world_day, comm_id)
	gs.flags[done_k] = true
	var new_total: int = completed_total(gs) + 1
	gs.flags["guild_commissions_done"] = new_total
	var gold_rw: int = int(state["gold"])
	var exp_rw: int = int(state["exp"])
	gs.grant_rewards(exp_rw, gold_rw)
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	return {
		"ok": true,
		"gold": gold_rw,
		"exp": exp_rw,
		"total_done": new_total,
		"rank_title": rank_title_for(new_total),
	}

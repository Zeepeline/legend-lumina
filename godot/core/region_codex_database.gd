class_name RegionCodexDatabase
extends RefCounted
## Ensiklopedia Atlas Wilayah Benua Lumina (14 wilayah luar + Gua Batu + Arena Latihan = 16 lokasi)
## lengkap dengan lencana kelengkapan per wilayah & 3 Tonggak Hadiah Kartografer.

const ENTRIES: Array[Dictionary] = [
	{"id": &"village", "path": "res://maps/village.tscn", "name_key": "map_village", "lore_key": "atlas_village_lore", "fish_id": "carp_village"},
	{"id": &"training_glade", "path": "res://maps/training_glade.tscn", "name_key": "map_training_glade", "lore_key": "atlas_glade_lore", "fish_id": ""},
	{"id": &"forest", "path": "res://maps/forest.tscn", "name_key": "map_forest", "lore_key": "atlas_forest_lore", "fish_id": ""},
	{"id": &"deepwood", "path": "res://maps/deepwood.tscn", "name_key": "map_deepwood", "lore_key": "atlas_deepwood_lore", "fish_id": ""},
	{"id": &"river", "path": "res://maps/river.tscn", "name_key": "map_river", "lore_key": "atlas_river_lore", "fish_id": "barbel_river"},
	{"id": &"lake", "path": "res://maps/lake.tscn", "name_key": "map_lake", "lore_key": "atlas_lake_lore", "fish_id": "gourami_lake"},
	{"id": &"meadow", "path": "res://maps/meadow.tscn", "name_key": "map_meadow", "lore_key": "atlas_meadow_lore", "fish_id": ""},
	{"id": &"cave", "path": "res://maps/cave.tscn", "name_key": "map_cave", "lore_key": "atlas_cave_lore", "fish_id": ""},
	{"id": &"swamp", "path": "res://maps/swamp.tscn", "name_key": "map_swamp", "lore_key": "atlas_swamp_lore", "fish_id": "catfish_swamp"},
	{"id": &"snow", "path": "res://maps/snow.tscn", "name_key": "map_snow", "lore_key": "atlas_snow_lore", "fish_id": "trout_snow"},
	{"id": &"road", "path": "res://maps/road.tscn", "name_key": "map_road", "lore_key": "atlas_road_lore", "fish_id": ""},
	{"id": &"kgate", "path": "res://maps/kgate.tscn", "name_key": "map_kgate", "lore_key": "atlas_kgate_lore", "fish_id": ""},
	{"id": &"kpasar", "path": "res://maps/kpasar.tscn", "name_key": "map_kpasar", "lore_key": "atlas_kpasar_lore", "fish_id": ""},
	{"id": &"kpermukiman", "path": "res://maps/kpermukiman.tscn", "name_key": "map_kpermukiman", "lore_key": "atlas_kpermukiman_lore", "fish_id": ""},
	{"id": &"kakademi", "path": "res://maps/kakademi.tscn", "name_key": "map_kakademi", "lore_key": "atlas_kakademi_lore", "fish_id": "arowana_lumina"},
	{"id": &"kbawah", "path": "res://maps/kbawah.tscn", "name_key": "map_kbawah", "lore_key": "atlas_kbawah_lore", "fish_id": ""},
]

const MILESTONES: Array[Dictionary] = [
	{
		"need": 4,
		"flag": "atlas_reward_4",
		"name_key": "atlas_ms_4_name",
		"gold": 60,
		"exp": 40,
		"item_id": &"",
		"item_qty": 0,
	},
	{
		"need": 10,
		"flag": "atlas_reward_10",
		"name_key": "atlas_ms_10_name",
		"gold": 120,
		"exp": 85,
		"item_id": &"ether",
		"item_qty": 1,
	},
	{
		"need": 16,
		"flag": "atlas_ms_16_claimed",
		"name_key": "atlas_ms_16_name",
		"gold": 220,
		"exp": 150,
		"item_id": &"shard",
		"item_qty": 1,
	},
]


static func is_visited(gs: GameStateStore, entry: Dictionary) -> bool:
	if gs == null or entry.is_empty():
		return false
	var rid: StringName = entry["id"] as StringName
	if rid == &"village":
		return true
	return gs.visited_maps.has(str(entry["path"]))


static func visited_count(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	var cnt: int = 0
	for e: Dictionary in ENTRIES:
		if is_visited(gs, e):
			cnt += 1
	return cnt


static func region_badges_summary(gs: GameStateStore, entry: Dictionary) -> String:
	if gs == null or entry.is_empty():
		return ""
	var rid: StringName = entry["id"] as StringName
	var badges: PackedStringArray = PackedStringArray()

	if WorldSecretsSpawner.RUNESTONES.has(rid):
		var r_cfg: Dictionary = WorldSecretsSpawner.RUNESTONES[rid] as Dictionary
		var r_read: bool = bool(gs.flags.get(str(r_cfg.get("flag", "")), false))
		badges.append("Prasasti [OK]" if r_read else "Prasasti [?]")

	if WorldSecretsSpawner.LIGHT_SHRINES.has(rid) or rid == &"cave":
		badges.append("Altar Cahaya")

	if rid == &"snow":
		var s_ok: bool = bool(gs.flags.get("snow_braziers_blessed", false))
		badges.append("Obor Kuno [OK]" if s_ok else "Obor Kuno [?]")
	elif rid == &"meadow":
		var m_ok: bool = bool(gs.flags.get("meadow_chimes_harmonized", false))
		badges.append("Lonceng Angin [OK]" if m_ok else "Lonceng Angin [?]")
	elif rid == &"cave":
		var c_ok: bool = bool(gs.flags.get("clue_iron_valley_gate", false))
		badges.append("Rel Timur [OK]" if c_ok else "Rel Timur [?]")
	elif rid == &"lake":
		var l_ok: bool = bool(gs.flags.get("lake_lanterns_blessed", false))
		badges.append("Lentera Cermin [OK]" if l_ok else "Lentera Cermin [?]")
	elif rid == &"river":
		var rv_ok: bool = int(gs.flags.get("env_traps_harvested", 0)) > 0
		badges.append("Bubu Muara [OK]" if rv_ok else "Bubu Muara [?]")
	elif rid == &"swamp":
		var sw_ok: bool = bool(gs.flags.get("swamp_wards_purified", false))
		badges.append("Segel Rawa [OK]" if sw_ok else "Segel Rawa [?]")
	elif rid == &"road":
		var rd_ok: bool = bool(gs.flags.get("clue_road_imperial_edict", false))
		badges.append("Piagam Aurel [OK]" if rd_ok else "Piagam Aurel [?]")

	if CaravanDatabase.get_stop(rid).size() > 0:
		badges.append("Pos Kafilah")

	var fid: String = str(entry.get("fish_id", ""))
	if not fid.is_empty():
		var f_ok: bool = gs.caught_fish_species.has(fid)
		badges.append("Ikan [OK]" if f_ok else "Ikan [?]")

	return " · ".join(badges)


static func format_milestone_reward(ms: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	parts.append("+%dG · +%d EXP" % [int(ms["gold"]), int(ms["exp"])])
	var iid: StringName = ms["item_id"] as StringName
	var qty: int = int(ms["item_qty"])
	if iid != &"" and qty > 0:
		parts.append("+%d %s" % [qty, ItemDatabase.display_name(iid)])
	return " · ".join(parts)


static func can_claim_milestone(gs: GameStateStore, need_count: int) -> bool:
	if gs == null:
		return false
	for ms: Dictionary in MILESTONES:
		if int(ms["need"]) == need_count:
			if bool(gs.flags.get(str(ms["flag"]), false)):
				return false
			return visited_count(gs) >= need_count
	return false


static func claim_milestone(gs: GameStateStore, need_count: int) -> Dictionary:
	if not can_claim_milestone(gs, need_count):
		return {"ok": false}
	for ms: Dictionary in MILESTONES:
		if int(ms["need"]) == need_count:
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

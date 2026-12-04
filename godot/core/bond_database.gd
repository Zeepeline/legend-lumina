class_name BondDatabase
extends RefCounted
## Katalog 8 Sekutu Kunci Benua Lumina (Pilar 4 GAME_DESIGN.md: Sekutu & Ikatan):
## Berbicara harian maupun memberikan bingkisan kesukaan meningkatkan poin ikatan (0..100),
## membuka jenjang Kenalan (15) -> Sahabat (40) -> Sekutu Setia (80) beserta tanda mata,
## restu pasif tempur, dan kunjungan pribadi sekutu ke Markas Rumah Arka.

const RANK_THRESHOLDS: Array[int] = [0, 15, 40, 80]

const ALLIES: Array[Dictionary] = [
	{
		"id": &"Lina",
		"name_key": "npc_lina_name",
		"home_key": "map_village",
		"fav_item": &"bread_mila",
		"alt_item": &"honey",
		"role_key": "bond_role_lina",
		"perk_key": "bond_perk_lina",
		"visit_line_key": "dlg_home_visit_lina",
		"rig_skin": "villager_petite_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_girl.png",
		"daily_gift": &"bread_mila",
		"gift_reward_r2": &"hi_potion",
		"gift_reward_r3": &"ether",
	},
	{
		"id": &"TetuaBram",
		"name_key": "npc_elder_name",
		"home_key": "map_village",
		"fav_item": &"honey",
		"alt_item": &"grilled_fish",
		"role_key": "bond_role_bram",
		"perk_key": "bond_perk_bram",
		"visit_line_key": "dlg_home_visit_bram",
		"rig_skin": "elder_bram_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_elder.png",
		"daily_gift": &"honey",
		"gift_reward_r2": &"ether",
		"gift_reward_r3": &"shard",
	},
	{
		"id": &"PakBesi",
		"name_key": "npc_smith_name",
		"home_key": "map_village",
		"fav_item": &"ore",
		"alt_item": &"grilled_fish",
		"role_key": "bond_role_besi",
		"perk_key": "bond_perk_besi",
		"visit_line_key": "dlg_home_visit_besi",
		"rig_skin": "smith_heavy_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_smith.png",
		"daily_gift": &"ore",
		"gift_reward_r2": &"ore",
		"gift_reward_r3": &"shard",
	},
	{
		"id": &"PemburuRaka",
		"name_key": "npc_hunter_name",
		"home_key": "map_forest",
		"fav_item": &"grilled_fish",
		"alt_item": &"tusk",
		"role_key": "bond_role_raka",
		"perk_key": "bond_perk_raka",
		"visit_line_key": "dlg_home_visit_raka",
		"rig_skin": "ranger_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_hunter.png",
		"daily_gift": &"grilled_fish",
		"gift_reward_r2": &"hi_potion",
		"gift_reward_r3": &"shard",
	},
	{
		"id": &"PendetaElian",
		"name_key": "npc_priest_name",
		"home_key": "map_temple",
		"fav_item": &"honey",
		"alt_item": &"jelly",
		"role_key": "bond_role_elian",
		"perk_key": "bond_perk_elian",
		"visit_line_key": "dlg_home_visit_elian",
		"rig_skin": "priest_light_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_tp1.png",
		"daily_gift": &"ether",
		"gift_reward_r2": &"ether",
		"gift_reward_r3": &"hi_potion",
	},
	{
		"id": &"PertapaSura",
		"name_key": "npc_hermit_name",
		"home_key": "map_swamp",
		"fav_item": &"jelly",
		"alt_item": &"honey",
		"role_key": "bond_role_sura",
		"perk_key": "bond_perk_sura",
		"visit_line_key": "dlg_home_visit_sura",
		"rig_skin": "hermit_swamp_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_hermit.png",
		"daily_gift": &"jelly",
		"gift_reward_r2": &"ether",
		"gift_reward_r3": &"shard",
	},
	{
		"id": &"PenjagaNila",
		"name_key": "npc_nila_name",
		"home_key": "map_snow",
		"fav_item": &"grilled_fish",
		"alt_item": &"hi_potion",
		"role_key": "bond_role_nila",
		"perk_key": "bond_perk_nila",
		"visit_line_key": "dlg_home_visit_nila",
		"rig_skin": "frost_warden_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_nila.png",
		"daily_gift": &"potion",
		"gift_reward_r2": &"hi_potion",
		"gift_reward_r3": &"shard",
	},
	{
		"id": &"GuruLestari",
		"name_key": "npc_lestari",
		"home_key": "map_kbawah",
		"fav_item": &"bread_mila",
		"alt_item": &"ether",
		"role_key": "bond_role_lestari",
		"perk_key": "bond_perk_lestari",
		"visit_line_key": "dlg_home_visit_lestari",
		"rig_skin": "healer_sage_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_lestari.png",
		"daily_gift": &"hi_potion",
		"gift_reward_r2": &"hi_potion",
		"gift_reward_r3": &"ether",
	},
]


static func get_ally(npc_id: StringName) -> Dictionary:
	for a: Dictionary in ALLIES:
		if (a["id"] as StringName) == npc_id:
			return a
	return {}


static func is_bond_ally(npc_node_name: String) -> bool:
	return not get_ally(StringName(npc_node_name)).is_empty()


static func rank_for_points(pts: int) -> int:
	if pts >= RANK_THRESHOLDS[3]:
		return 3
	if pts >= RANK_THRESHOLDS[2]:
		return 2
	if pts >= RANK_THRESHOLDS[1]:
		return 1
	return 0


static func rank_title_key(rank: int) -> String:
	match clampi(rank, 0, 3):
		1:
			return "ui_bond_rank_1"
		2:
			return "ui_bond_rank_2"
		3:
			return "ui_bond_rank_3"
		_:
			return "ui_bond_rank_0"


static func next_threshold(pts: int) -> int:
	for th: int in RANK_THRESHOLDS:
		if pts < th:
			return th
	return 100


## Menghitung akumulasi Restu Pasif dari seluruh sekutu yang telah mencapai Sahabat (Rank >= 2).
static func compute_bond_bonuses(npc_bonds: Dictionary) -> Dictionary:
	var res: Dictionary = {
		"max_hp": 0,
		"max_mp": 0,
		"atk": 0,
		"def": 0,
		"mag": 0,
		"crit_bonus": 0.0,
		"exp_mult": 1.0,
		"flask_bonus": 0,
	}
	for ally: Dictionary in ALLIES:
		var aid: String = String(ally["id"])
		var pts: int = clampi(int(npc_bonds.get(aid, 0)), 0, 100)
		var rnk: int = rank_for_points(pts)
		if rnk < 2:
			continue
		var is_loyal: bool = rnk >= 3
		matchally_bonus(res, ally["id"] as StringName, is_loyal)
	return res


static func matchally_bonus(res: Dictionary, aid: StringName, is_loyal: bool) -> void:
	match aid:
		&"Lina":
			res["max_hp"] = int(res["max_hp"]) + (16 if is_loyal else 10)
		&"TetuaBram":
			res["exp_mult"] = float(res["exp_mult"]) + (0.15 if is_loyal else 0.10)
		&"PakBesi":
			res["atk"] = int(res["atk"]) + (2 if is_loyal else 1)
		&"PemburuRaka":
			res["crit_bonus"] = float(res["crit_bonus"]) + (0.07 if is_loyal else 0.04)
		&"PendetaElian":
			res["max_mp"] = int(res["max_mp"]) + (12 if is_loyal else 8)
		&"PertapaSura":
			res["mag"] = int(res["mag"]) + (2 if is_loyal else 1)
		&"PenjagaNila":
			res["def"] = int(res["def"]) + (2 if is_loyal else 1)
		&"GuruLestari":
			res["flask_bonus"] = int(res["flask_bonus"]) + (10 if is_loyal else 6)


## Memilih satu Sekutu Kunci (minimal Sahabat / Rank >= 2) dengan poin tertinggi untuk berkunjung ke Rumah Arka.
static func best_visiting_ally(npc_bonds: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	var best_pts: int = RANK_THRESHOLDS[2] - 1
	for ally: Dictionary in ALLIES:
		var pts: int = clampi(int(npc_bonds.get(String(ally["id"]), 0)), 0, 100)
		if pts > best_pts:
			best_pts = pts
			best = ally
	return best

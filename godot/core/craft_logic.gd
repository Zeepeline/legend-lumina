class_name CraftLogic
extends RefCounted

const RECIPES: Array[Dictionary] = [
	{
		"id": &"potion",
		"name_key": "recipe_potion",
		"result_id": &"potion",
		"result_qty": 1,
		"ingredients": {"jelly": 3},
	},
	{
		"id": &"herb_salve_potion",
		"name_key": "Racik Ramuan Salep Herba",
		"result_id": &"potion",
		"result_qty": 1,
		"ingredients": {"herb": 1, "jelly": 1},
	},
	{
		"id": &"wool_herb_bandages",
		"name_key": "Racik Perban Wol Herba (2x Ramuan)",
		"result_id": &"potion",
		"result_qty": 2,
		"ingredients": {"wool_fleece": 1, "herb": 1},
	},
	{
		"id": &"dew_moss_tonic",
		"name_key": "recipe_dew_moss_tonic",
		"result_id": &"dew_moss_tonic",
		"result_qty": 1,
		"ingredients": {"dewdrop_core": 1, "moss_spore": 2},
	},
	{
		"id": &"hi_potion",
		"name_key": "recipe_hi_potion",
		"result_id": &"hi_potion",
		"result_qty": 1,
		"ingredients": {"potion": 2, "honey": 1},
	},
	{
		"id": &"ether",
		"name_key": "recipe_ether",
		"result_id": &"ether",
		"result_qty": 1,
		"ingredients": {"shard": 1, "jelly": 2},
	},
	{
		"id": &"grilled_fish",
		"name_key": "recipe_grilled_fish",
		"result_id": &"grilled_fish",
		"result_qty": 1,
		"ingredients": {"fish": 1, "honey": 1},
	},
	{
		"id": &"antidote",
		"name_key": "recipe_antidote",
		"result_id": &"antidote",
		"result_qty": 1,
		"ingredients": {"jelly": 2, "honey": 1},
	},
	{
		"id": &"herb_antidote",
		"name_key": "Racik Penawar Herba Lumut",
		"result_id": &"antidote",
		"result_qty": 1,
		"ingredients": {"herb": 1, "moss_spore": 1},
	},
	{
		"id": &"salt_purifier_antidote",
		"name_key": "Racik Penawar Garam Pesisir",
		"result_id": &"antidote",
		"result_qty": 1,
		"ingredients": {"sea_salt": 1, "jelly": 1},
	},
	{
		"id": &"fire_blade_oil",
		"name_key": "recipe_fire_blade_oil",
		"result_id": &"fire_blade_oil",
		"result_qty": 1,
		"ingredients": {"ember_gel": 2, "jelly": 1},
	},
	{
		"id": &"wood_axe",
		"name_key": "recipe_wood_axe",
		"result_id": &"wood_axe",
		"result_qty": 1,
		"ingredients": {"ore": 2},
	},
	{
		"id": &"iron_sword",
		"name_key": "recipe_iron_sword",
		"result_id": &"iron_sword",
		"result_qty": 1,
		"ingredients": {"ore": 3, "tusk": 1},
	},
	{
		"id": &"iron_spear",
		"name_key": "recipe_iron_spear",
		"result_id": &"iron_spear",
		"result_qty": 1,
		"ingredients": {"ore": 3, "tusk": 2},
	},
	{
		"id": &"battle_axe",
		"name_key": "recipe_battle_axe",
		"result_id": &"battle_axe",
		"result_qty": 1,
		"ingredients": {"ore": 5, "tusk": 2, "pelt": 1},
	},
	{
		"id": &"iron_hammer",
		"name_key": "recipe_iron_hammer",
		"result_id": &"iron_hammer",
		"result_qty": 1,
		"ingredients": {"ore": 6, "tusk": 2, "shard": 1},
	},
	{
		"id": &"steel_sword",
		"name_key": "recipe_steel_sword",
		"result_id": &"steel_sword",
		"result_qty": 1,
		"ingredients": {"ore": 4, "pelt": 2, "shard": 1},
	},
	{
		"id": &"crystal_sword",
		"name_key": "recipe_crystal_sword",
		"result_id": &"crystal_sword",
		"result_qty": 1,
		"ingredients": {"shard": 4, "ore": 3},
	},
	{
		"id": &"knight_greatsword",
		"name_key": "recipe_knight_greatsword",
		"result_id": &"knight_greatsword",
		"result_qty": 1,
		"ingredients": {"ore": 6, "shard": 3, "tusk": 2},
	},
	{
		"id": &"royal_greatsword",
		"name_key": "recipe_royal_greatsword",
		"result_id": &"royal_greatsword",
		"result_qty": 1,
		"ingredients": {"ore": 8, "shard": 5, "ember_core": 2},
	},
	{
		"id": &"hunter_bow",
		"name_key": "recipe_hunter_bow",
		"result_id": &"hunter_bow",
		"result_qty": 1,
		"ingredients": {"wood": 4, "pelt": 2, "ore": 2},
	},
	{
		"id": &"wind_longbow",
		"name_key": "recipe_wind_longbow",
		"result_id": &"wind_longbow",
		"result_qty": 1,
		"ingredients": {"wood": 5, "cloud_fiber": 3, "shard": 4, "ember_core": 1},
	},
	{
		"id": &"academy_staff",
		"name_key": "recipe_academy_staff",
		"result_id": &"academy_staff",
		"result_qty": 1,
		"ingredients": {"wood": 4, "shard": 3, "dewdrop_core": 2},
	},
	{
		"id": &"archmage_staff",
		"name_key": "recipe_archmage_staff",
		"result_id": &"archmage_staff",
		"result_qty": 1,
		"ingredients": {"wood": 5, "shard": 6, "cloud_fiber": 3, "ember_core": 2},
	},
	{
		"id": &"iron_chainmail",
		"name_key": "recipe_iron_chainmail",
		"result_id": &"iron_chainmail",
		"result_qty": 1,
		"ingredients": {"ore": 4, "pelt": 2},
	},
	{
		"id": &"stone_armor",
		"name_key": "recipe_stone_armor",
		"result_id": &"stone_armor",
		"result_qty": 1,
		"ingredients": {"ore": 5, "shard": 2},
	},
	{
		"id": &"knight_plate_armor",
		"name_key": "recipe_knight_plate_armor",
		"result_id": &"knight_plate_armor",
		"result_qty": 1,
		"ingredients": {"ore": 7, "shard": 3, "pelt": 2},
	},
	{
		"id": &"royal_guard_armor",
		"name_key": "recipe_royal_guard_armor",
		"result_id": &"royal_guard_armor",
		"result_qty": 1,
		"ingredients": {"ore": 9, "shard": 5, "ember_core": 2},
	},
	{
		"id": &"ranger_archer_armor",
		"name_key": "recipe_ranger_archer_armor",
		"result_id": &"ranger_archer_armor",
		"result_qty": 1,
		"ingredients": {"pelt": 4, "cloud_fiber": 2, "ore": 2},
	},
	{
		"id": &"shadow_archer_armor",
		"name_key": "recipe_shadow_archer_armor",
		"result_id": &"shadow_archer_armor",
		"result_qty": 1,
		"ingredients": {"pelt": 5, "cloud_fiber": 3, "shard": 4, "ember_core": 1},
	},
	{
		"id": &"academy_mage_robe",
		"name_key": "recipe_academy_mage_robe",
		"result_id": &"academy_mage_robe",
		"result_qty": 1,
		"ingredients": {"cloud_fiber": 3, "shard": 3, "dewdrop_core": 1},
	},
	{
		"id": &"archmage_lumina_robe",
		"name_key": "recipe_archmage_lumina_robe",
		"result_id": &"archmage_lumina_robe",
		"result_qty": 1,
		"ingredients": {"cloud_fiber": 4, "shard": 6, "ember_core": 2},
	},
	{
		"id": &"wind_ring",
		"name_key": "recipe_wind_ring",
		"result_id": &"wind_ring",
		"result_qty": 1,
		"ingredients": {"pelt": 2, "shard": 1},
	},
	{
		"id": &"swamp_amulet",
		"name_key": "recipe_swamp_amulet",
		"result_id": &"swamp_amulet",
		"result_qty": 1,
		"ingredients": {"jelly": 3, "honey": 2, "shard": 1},
	},
	{
		"id": &"lumina_talisman",
		"name_key": "recipe_lumina_talisman",
		"result_id": &"lumina_talisman",
		"result_qty": 1,
		"ingredients": {"shard": 3, "ore": 2},
	},
	{
		"id": &"frost_brooch",
		"name_key": "recipe_frost_brooch",
		"result_id": &"frost_brooch",
		"result_qty": 1,
		"ingredients": {"shard": 3, "pelt": 2, "ore": 2},
	},
	{
		"id": &"vanguard_crest",
		"name_key": "recipe_vanguard_crest",
		"result_id": &"vanguard_crest",
		"result_qty": 1,
		"ingredients": {"ore": 4, "shard": 2, "ember_core": 1},
	},
	{
		"id": &"wind_feather",
		"name_key": "recipe_wind_feather",
		"result_id": &"wind_feather",
		"result_qty": 1,
		"ingredients": {"pelt": 3, "cloud_fiber": 2, "shard": 2},
	},
	{
		"id": &"star_signet",
		"name_key": "recipe_star_signet",
		"result_id": &"star_signet",
		"result_qty": 1,
		"ingredients": {"shard": 4, "dewdrop_core": 2, "ore": 2},
	},
]

const MAX_FORGE_LEVEL: int = 3
const WEAPON_ATK_PER_LV: int = 3
const WEAPON_CRIT_PER_LV: float = 0.02
const ARMOR_DEF_PER_LV: int = 2
const ARMOR_HP_PER_LV: int = 10


static func get_recipe(id: StringName) -> Dictionary:
	for r: Dictionary in RECIPES:
		if (r["id"] as StringName) == id:
			return r
	return {}


static func can_craft(inv: Dictionary, recipe: Dictionary) -> bool:
	if recipe.is_empty():
		return false
	var need: Dictionary = recipe.get("ingredients", {}) as Dictionary
	for k: Variant in need.keys():
		var item_id: StringName = StringName(str(k))
		var req_qty: int = int(need[k])
		if InventoryLogic.count_item(inv, item_id) < req_qty:
			return false
	return true


static func consume_ingredients(inv: Dictionary, recipe: Dictionary) -> bool:
	if not can_craft(inv, recipe):
		return false
	var need: Dictionary = recipe.get("ingredients", {}) as Dictionary
	for k: Variant in need.keys():
		var item_id: StringName = StringName(str(k))
		var req_qty: int = int(need[k])
		if not InventoryLogic.remove_item(inv, item_id, req_qty):
			return false
	return true


## Biaya penempaan upgrade (+1 s/d +3) untuk senjata ("weapon") atau zirah ("armor").
static func forge_upgrade_cost(kind: String, current_level: int) -> Dictionary:
	if current_level < 0 or current_level >= MAX_FORGE_LEVEL:
		return {}
	match current_level:
		0:
			return {"gold": 35, "ingredients": {"ore": 2}}
		1:
			var sub_mat: Dictionary = {"ore": 3, "tusk": 1} if kind == "weapon" else {"ore": 3, "pelt": 1}
			return {"gold": 75, "ingredients": sub_mat}
		_:
			return {"gold": 135, "ingredients": {"ore": 4, "shard": 2}}


static func can_forge_upgrade(inv: Dictionary, gold: int, kind: String, current_level: int) -> bool:
	var cost: Dictionary = forge_upgrade_cost(kind, current_level)
	if cost.is_empty():
		return false
	if gold < int(cost.get("gold", 0)):
		return false
	return can_craft(inv, cost)


static func weapon_base_upgrade_atk(lv: int) -> int:
	return clampi(lv, 0, MAX_FORGE_LEVEL) * WEAPON_ATK_PER_LV


static func weapon_base_upgrade_mag(wpn: WeaponData, lv: int) -> int:
	if wpn == null or wpn.magic_bonus <= 0:
		return 0
	return clampi(lv, 0, MAX_FORGE_LEVEL)


static func weapon_base_upgrade_crit(lv: int) -> float:
	return float(clampi(lv, 0, MAX_FORGE_LEVEL)) * WEAPON_CRIT_PER_LV


static func armor_base_upgrade_def(lv: int) -> int:
	return clampi(lv, 0, MAX_FORGE_LEVEL) * ARMOR_DEF_PER_LV


static func armor_base_upgrade_hp(lv: int) -> int:
	return clampi(lv, 0, MAX_FORGE_LEVEL) * ARMOR_HP_PER_LV


static func weapon_upgrade_atk(lv: int) -> int:
	var rb: Dictionary = ForgeRuneDatabase.equipped_weapon_bonuses(GameStateStore.ref)
	return weapon_base_upgrade_atk(lv) + int(rb["atk"])


static func weapon_upgrade_mag(wpn: WeaponData, lv: int) -> int:
	var rb: Dictionary = ForgeRuneDatabase.equipped_weapon_bonuses(GameStateStore.ref)
	var rune_mag: int = int(rb["mag"]) if wpn != null and wpn.id != &"" else 0
	return weapon_base_upgrade_mag(wpn, lv) + rune_mag


static func weapon_upgrade_crit(lv: int) -> float:
	var rb: Dictionary = ForgeRuneDatabase.equipped_weapon_bonuses(GameStateStore.ref)
	return weapon_base_upgrade_crit(lv) + float(rb["crit"])


static func armor_upgrade_def(lv: int) -> int:
	var rb: Dictionary = ForgeRuneDatabase.equipped_armor_bonuses(GameStateStore.ref)
	return armor_base_upgrade_def(lv) + int(rb["def"])


static func armor_upgrade_hp(lv: int) -> int:
	var rb: Dictionary = ForgeRuneDatabase.equipped_armor_bonuses(GameStateStore.ref)
	return armor_base_upgrade_hp(lv) + int(rb["max_hp"])


static func format_name_with_level(base_name: String, lv: int) -> String:
	var clv: int = clampi(lv, 0, MAX_FORGE_LEVEL)
	if clv <= 0:
		return base_name
	return "%s +%d" % [base_name, clv]


static func format_upgrade_cost(inv: Dictionary, cost: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	var g: int = int(cost.get("gold", 0))
	if g > 0:
		parts.append("%dG" % g)
	var need: Dictionary = cost.get("ingredients", {}) as Dictionary
	for k: Variant in need.keys():
		var iid: StringName = StringName(str(k))
		parts.append("%s %d/%d" % [ItemDatabase.display_name(iid), InventoryLogic.count_item(inv, iid), int(need[k])])
	return " · ".join(parts)

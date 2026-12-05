class_name CookingDatabase
extends RefCounted
## Resep masakan hangat untuk perapian rumah & api unggun perjalanan (R-02).
## Semua masakan anti-gagal (cozy): Teh Hangat selalu bisa diseduh gratis, sedangkan masakan
## berbahan hasil panen/pancing memberi buff perjalanan 3–4 menit.

const MEALS: Array[Dictionary] = [
	{
		"id": &"camp_tea",
		"name_key": "meal_camp_tea_name",
		"desc_key": "meal_camp_tea_desc",
		"buff_name_key": "buff_warm_tea",
		"ingredients": {},
		"heal_hp": 15,
		"restore_mp": 10,
		"restore_stamina": 60.0,
		"duration_sec": 180.0,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.25,
		"attack_bonus": 0,
		"defense_bonus": 0,
		"fish_focus_mult": 1.0,
	},
	{
		"id": &"honey_fish",
		"name_key": "meal_honey_fish_name",
		"desc_key": "meal_honey_fish_desc",
		"buff_name_key": "buff_swift_step",
		"ingredients": {"fish": 1, "honey": 1},
		"heal_hp": 45,
		"restore_mp": 10,
		"restore_stamina": 180.0,
		"duration_sec": 240.0,
		"speed_mult": 1.15,
		"stamina_regen_mult": 1.30,
		"attack_bonus": 0,
		"defense_bonus": 0,
		"fish_focus_mult": 1.0,
	},
	{
		"id": &"hearty_stew",
		"name_key": "meal_hearty_stew_name",
		"desc_key": "meal_hearty_stew_desc",
		"buff_name_key": "buff_hearty_vigor",
		"ingredients": {"jelly": 2, "bread_mila": 1},
		"heal_hp": 65,
		"restore_mp": 15,
		"restore_stamina": 140.0,
		"duration_sec": 240.0,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.20,
		"attack_bonus": 3,
		"defense_bonus": 2,
		"fish_focus_mult": 1.0,
	},
	{
		"id": &"lake_broth",
		"name_key": "meal_lake_broth_name",
		"desc_key": "meal_lake_broth_desc",
		"buff_name_key": "buff_angler_focus",
		"ingredients": {"fish": 1, "potion": 1},
		"heal_hp": 40,
		"restore_mp": 25,
		"restore_stamina": 120.0,
		"duration_sec": 240.0,
		"speed_mult": 1.10,
		"stamina_regen_mult": 1.15,
		"attack_bonus": 0,
		"defense_bonus": 0,
		"fish_focus_mult": 1.45,
	},
]


## 3 Resep hidangan ikan khas perairan (terbuka saat spesies ikan wilayah bersangkutan tertangkap).
const REGIONAL_MEALS: Array[Dictionary] = [
	{
		"id": &"mirror_gourami_soup",
		"name_key": "meal_mirror_soup_name",
		"desc_key": "meal_mirror_soup_desc",
		"buff_name_key": "buff_mirror_clarity",
		"req_species": [&"gourami_lake", &"arowana_lumina"],
		"ingredients": {"fish": 1, "honey": 1, "ether": 1},
		"heal_hp": 55,
		"restore_mp": 35,
		"restore_stamina": 150.0,
		"duration_sec": 260.0,
		"speed_mult": 1.08,
		"stamina_regen_mult": 1.35,
		"attack_bonus": 1,
		"defense_bonus": 2,
		"fish_focus_mult": 1.30,
	},
	{
		"id": &"twilight_barbel_roast",
		"name_key": "meal_twilight_roast_name",
		"desc_key": "meal_twilight_roast_desc",
		"buff_name_key": "buff_twilight_blade",
		"req_species": [&"barbel_river", &"carp_village"],
		"ingredients": {"fish": 2, "honey": 1},
		"heal_hp": 70,
		"restore_mp": 15,
		"restore_stamina": 180.0,
		"duration_sec": 260.0,
		"speed_mult": 1.16,
		"stamina_regen_mult": 1.25,
		"attack_bonus": 5,
		"defense_bonus": 1,
		"fish_focus_mult": 1.0,
	},
	{
		"id": &"swamp_catfish_broth",
		"name_key": "meal_swamp_broth_name",
		"desc_key": "meal_swamp_broth_desc",
		"buff_name_key": "buff_iron_shell",
		"req_species": [&"catfish_swamp", &"trout_snow"],
		"ingredients": {"fish": 1, "jelly": 2, "potion": 1},
		"heal_hp": 85,
		"restore_mp": 20,
		"restore_stamina": 140.0,
		"duration_sec": 280.0,
		"speed_mult": 1.04,
		"stamina_regen_mult": 1.20,
		"attack_bonus": 2,
		"defense_bonus": 5,
		"fish_focus_mult": 1.15,
	},
	{
		"id": &"alpine_trout_soup",
		"name_key": "meal_alpine_soup_name",
		"desc_key": "meal_alpine_soup_desc",
		"buff_name_key": "buff_alpine_warmth",
		"req_species": [&"trout_snow"],
		"ingredients": {"fish": 1, "honey": 1},
		"heal_hp": 75,
		"restore_mp": 30,
		"restore_stamina": 180.0,
		"duration_sec": 270.0,
		"speed_mult": 1.12,
		"stamina_regen_mult": 1.35,
		"attack_bonus": 0,
		"defense_bonus": 4,
		"fish_focus_mult": 1.0,
	},
	{
		"id": &"windmill_honey_toast",
		"name_key": "meal_windmill_toast_name",
		"desc_key": "meal_windmill_toast_desc",
		"buff_name_key": "buff_windmill_breeze",
		"req_flag": "meadow_chimes_harmonized",
		"req_species": [&"carp_village"],
		"ingredients": {"bread_mila": 1, "honey": 1},
		"heal_hp": 65,
		"restore_mp": 25,
		"restore_stamina": 180.0,
		"duration_sec": 260.0,
		"speed_mult": 1.14,
		"stamina_regen_mult": 1.40,
		"attack_bonus": 2,
		"defense_bonus": 2,
		"fish_focus_mult": 1.0,
	},
	{
		"id": &"ember_spice_broth",
		"name_key": "meal_ember_broth_name",
		"desc_key": "meal_ember_broth_desc",
		"buff_name_key": "buff_ember_warmth",
		"req_flag": "ember_broth_known",
		"ingredients": {"fish": 1, "ember_gel": 1},
		"heal_hp": 70,
		"restore_mp": 20,
		"restore_stamina": 180.0,
		"duration_sec": 270.0,
		"speed_mult": 1.12,
		"stamina_regen_mult": 1.35,
		"attack_bonus": 0,
		"defense_bonus": 3,
		"fish_focus_mult": 1.35,
		"immune_freeze": true,
	},
]


static func all_meals() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m: Dictionary in MEALS:
		out.append(m)
	for rm: Dictionary in REGIONAL_MEALS:
		out.append(rm)
	return out


static func unlocked_meals(caught_species: Dictionary, flags: Dictionary = {}) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m: Dictionary in MEALS:
		out.append(m)
	for rm: Dictionary in REGIONAL_MEALS:
		var req_flag: String = str(rm.get("req_flag", ""))
		var reqs: Array = rm.get("req_species", []) as Array
		var unlocked: bool = reqs.is_empty() and req_flag.is_empty()
		if not req_flag.is_empty() and bool(flags.get(req_flag, false)):
			unlocked = true
		if not unlocked:
			for sp: Variant in reqs:
				if caught_species.has(str(sp)):
					unlocked = true
					break
		if unlocked:
			out.append(rm)
	return out


static func get_meal(meal_id: StringName) -> Dictionary:
	for m: Dictionary in MEALS:
		if (m["id"] as StringName) == meal_id:
			return m
	for rm: Dictionary in REGIONAL_MEALS:
		if (rm["id"] as StringName) == meal_id:
			return rm
	return {}


static func can_cook(inv: Dictionary, meal: Dictionary) -> bool:
	if meal.is_empty():
		return false
	var need: Dictionary = meal.get("ingredients", {}) as Dictionary
	for k: Variant in need.keys():
		var item_id: StringName = StringName(str(k))
		if InventoryLogic.count_item(inv, item_id) < int(need[k]):
			return false
	return true


static func consume_ingredients(inv: Dictionary, meal: Dictionary) -> bool:
	if not can_cook(inv, meal):
		return false
	var need: Dictionary = meal.get("ingredients", {}) as Dictionary
	for k: Variant in need.keys():
		var item_id: StringName = StringName(str(k))
		if not InventoryLogic.remove_item(inv, item_id, int(need[k])):
			return false
	return true


static func format_ingredients(inv: Dictionary, meal: Dictionary) -> String:
	var need: Dictionary = meal.get("ingredients", {}) as Dictionary
	if need.is_empty():
		return TranslationServer.translate("ui_cook_free")
	var parts: PackedStringArray = PackedStringArray()
	for k: Variant in need.keys():
		var item_id: StringName = StringName(str(k))
		var have: int = InventoryLogic.count_item(inv, item_id)
		var req: int = int(need[k])
		parts.append("%s %d/%d" % [ItemDatabase.display_name(item_id), have, req])
	return " · ".join(parts)


static func format_timer(sec: float) -> String:
	var s: int = maxi(0, int(ceilf(sec)))
	return "%d:%02d" % [s / 60, s % 60]

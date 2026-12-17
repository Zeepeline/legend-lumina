class_name CookingDatabase
extends RefCounted
## Resep masakan hangat untuk perapian rumah & api unggun perjalanan (R-02).
## Semua masakan anti-gagal (cozy): Teh Hangat selalu bisa diseduh gratis, sedangkan masakan
## berbahan hasil panen/pancing memberi buff perjalanan 3-4 menit dan mencerminkan budaya kuliner Benua Lumina.

const MEALS: Array[Dictionary] = [
	{
		"id": &"camp_tea",
		"name_key": "meal_camp_tea_name",
		"desc_key": "meal_camp_tea_desc",
		"buff_name_key": "buff_warm_tea",
		"origin_region": "Desa Lumina & Jalur Hutan",
		"flavor_note": "Seduhan daun kering tepi Hutan Lumina dengan air jernih sumur desa - tradisi sederhana para peronda dan pengelana untuk menghangatkan dada.",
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
		"origin_region": "Sungai Senja & Kedai Daun Emas",
		"flavor_note": "Ikan tangkapan segar diolesi madu liar Hutan Lumina lalu dipanggang perlahan hingga kulitnya karamel harum, menu kegemaran tamu sore Bu Rina.",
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
		"origin_region": "Desa Lumina & Desa Pertanian",
		"flavor_note": "Kuah kental olahan sari jeli bersih yang disantap bersama roti gandum hangat gilingan lumbung barat - pengganjal perut pekerja ladang dan peronda.",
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
		"origin_region": "Danau Cermin & Desa Pesisir",
		"flavor_note": "Kaldu ikan bening dengan sejumput garam teluk dan herba penenang, biasa diminum nelayan sebelum subuh agar tarikan kail tetap stabil.",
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
	{
		"id": &"berry_pine_trailmix",
		"name_key": "meal_berry_pine_name",
		"desc_key": "meal_berry_pine_desc",
		"buff_name_key": "buff_trail_stride",
		"origin_region": "Padang Bunga & Dataran Tinggi Pinus",
		"flavor_note": "Beri liar asam-manis disangrai ringan bersama biji pinus gurih - bekal saku favorit para pengelana dan pengintai lereng utara.",
		"ingredients": {"wild_berry": 1, "pine_cone_nut": 1},
		"heal_hp": 55,
		"restore_mp": 20,
		"restore_stamina": 180.0,
		"duration_sec": 240.0,
		"speed_mult": 1.16,
		"stamina_regen_mult": 1.35,
		"attack_bonus": 0,
		"defense_bonus": 1,
		"fish_focus_mult": 1.0,
	},
	{
		"id": &"forest_mushroom_skewer",
		"name_key": "meal_mushroom_skewer_name",
		"desc_key": "meal_mushroom_skewer_desc",
		"buff_name_key": "buff_woodland_vigor",
		"origin_region": "Hutan Dalam & Hutan Gugur",
		"flavor_note": "Tusukan jamur rimba berdaging tebal dibakar di bara kayu dengan taburan daun mint sungai harum, mengembalikan tenaga otot selepas perjalanan panjang.",
		"ingredients": {"forest_mushroom": 2, "river_mint": 1},
		"heal_hp": 75,
		"restore_mp": 25,
		"restore_stamina": 160.0,
		"duration_sec": 250.0,
		"speed_mult": 1.06,
		"stamina_regen_mult": 1.25,
		"attack_bonus": 4,
		"defense_bonus": 3,
		"fish_focus_mult": 1.0,
	},
	{
		"id": &"mint_dew_infusion",
		"name_key": "meal_mint_infusion_name",
		"desc_key": "meal_mint_infusion_desc",
		"buff_name_key": "buff_clear_breath",
		"origin_region": "Lembah Sungai & Rawa Alami",
		"flavor_note": "Seduhan bening daun mint tepi arus berpadu sari beri liar yang menyegarkan napas dan menjernihkan pikiran di bawah kabut pagi.",
		"ingredients": {"river_mint": 2, "wild_berry": 1},
		"heal_hp": 40,
		"restore_mp": 45,
		"restore_stamina": 150.0,
		"duration_sec": 240.0,
		"speed_mult": 1.08,
		"stamina_regen_mult": 1.40,
		"attack_bonus": 0,
		"defense_bonus": 1,
		"fish_focus_mult": 1.25,
	},
	{
		"id": &"coastal_clam_chowder",
		"name_key": "meal_clam_chowder_name",
		"desc_key": "meal_clam_chowder_desc",
		"buff_name_key": "buff_coastal_warmth",
		"origin_region": "Pesisir & Teluk Benua Lumina",
		"flavor_note": "Sup hangat kerang mutiara dan potongan ikan segar berbumbu garam laut - hidangan andalan nelayan pesisir selepas menarik jala.",
		"ingredients": {"coastal_clam": 2, "fish": 1},
		"heal_hp": 85,
		"restore_mp": 30,
		"restore_stamina": 180.0,
		"duration_sec": 260.0,
		"speed_mult": 1.06,
		"stamina_regen_mult": 1.25,
		"attack_bonus": 3,
		"defense_bonus": 4,
		"fish_focus_mult": 1.35,
	},
	{
		"id": &"village_harvest_stew",
		"name_key": "meal_harvest_stew_name",
		"desc_key": "meal_harvest_stew_desc",
		"buff_name_key": "buff_harvest_warmth",
		"origin_region": "Desa Pertanian & Desa Pesisir",
		"flavor_note": "Wortel dan kol segar ladang barat direbus perlahan bersama sejumput garam teluk - kuah hangat pembangkit stamina favorit para kusir kafilah.",
		"ingredients": {"carrot": 1, "cabbage": 1, "sea_salt": 1},
		"heal_hp": 60,
		"restore_mp": 20,
		"restore_stamina": 170.0,
		"duration_sec": 240.0,
		"speed_mult": 1.10,
		"stamina_regen_mult": 1.32,
		"attack_bonus": 2,
		"defense_bonus": 3,
		"fish_focus_mult": 1.0,
	},
	{
		"id": &"lumina_wheat_loaf",
		"name_key": "meal_wheat_loaf_name",
		"desc_key": "meal_wheat_loaf_desc",
		"buff_name_key": "buff_golden_grain",
		"origin_region": "Lumbung Barat & Hutan Lumina",
		"flavor_note": "Gandum gilingan baru dari Lumbung Barat Bu Prapti dipanggang dengan olesan madu hutan sehingga kulitnya renyah harum dan awet dibawa menempuh jalan raya.",
		"ingredients": {"wheat_sack": 1, "honey": 1},
		"heal_hp": 55,
		"restore_mp": 18,
		"restore_stamina": 190.0,
		"duration_sec": 240.0,
		"speed_mult": 1.12,
		"stamina_regen_mult": 1.38,
		"attack_bonus": 1,
		"defense_bonus": 2,
		"fish_focus_mult": 1.0,
	},
]


## 6 Resep hidangan khas wilayah & perairan Benua Lumina (terbuka dari tangkapan ikan atau pencapaian wilayah).
const REGIONAL_MEALS: Array[Dictionary] = [
	{
		"id": &"mirror_gourami_soup",
		"name_key": "meal_mirror_soup_name",
		"desc_key": "meal_mirror_soup_desc",
		"buff_name_key": "buff_mirror_clarity",
		"origin_region": "Danau Cermin",
		"flavor_note": "Sup bening Gurame Cermin dengan madu dan tetesan sari eter lembut, hidangan penenang napas para peziarah Kuil Penjaga Cahaya.",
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
		"origin_region": "Jalur Sungai Senja",
		"flavor_note": "Tawes Senja berdaging padat dibakar di atas bara ranting sungai dengan olesan madu pekat - sumber tenaga cepat bagi pemburu dan pendayung arus deras.",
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
		"origin_region": "Rawa Senja & Desa Rempah",
		"flavor_note": "Rebusan kental Lele Kabut Rawa dan herba penawar ala Pertapa Sura serta peramu Desa Rempah, membuat tubuh lebih kokoh menahan hawa lembap.",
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
		"origin_region": "Puncak Beku & Tapal Salju",
		"flavor_note": "Sup gurih Salmon Es Puncak berlemak hangat dimasak bersama madu hutan - resep wajib pemandu Tapal Salju sebelum menanjak ke Pegunungan Tulang Naga.",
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
		"origin_region": "Padang Angin & Desa Pertanian",
		"flavor_note": "Roti gandum segar dari baling-baling kincir Pak Joko dipanggang renyah beroles madu liar, teman perjalanan kafilah melintasi sabana berangin.",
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
		"origin_region": "Puncak Beku & Jalur Tambang",
		"flavor_note": "Kaldu ikan rempah berpadu sari Gel Bara yang menyebarkan hangat hingga ke ujung jari, menangkal gigitan beku sekaligus memikat ikan perairan es.",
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


static func flavor_note_for(meal: Dictionary) -> String:
	return str(meal.get("flavor_note", ""))


static func origin_for(meal: Dictionary) -> String:
	return str(meal.get("origin_region", ""))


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

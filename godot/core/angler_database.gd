class_name AnglerDatabase
extends RefCounted
## Katalog 6 Spesies Ikan Khas Benua Lumina untuk Catatan Pemancing di Bestiarium:
## Memancing tetap memberikan item `fish` untuk resep masakan & misi, ditambah pencatatan
## spesies khas bioma, rekor ukuran (cm), dan bonus emas tangkapan langka.

const SPECIES: Array[Dictionary] = [
	{
		"id": &"carp_village",
		"name_key": "fish_sp_carp_name",
		"desc_key": "fish_sp_carp_desc",
		"habitat_key": "map_village",
		"regions": [&"village", &"meadow", &"forest", &"road"],
		"min_cm": 18,
		"max_cm": 36,
		"bonus_gold": 2,
		"tint": Color(1.0, 0.76, 0.42),
	},
	{
		"id": &"gourami_lake",
		"name_key": "fish_sp_gourami_name",
		"desc_key": "fish_sp_gourami_desc",
		"habitat_key": "map_lake",
		"regions": [&"lake", &"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah"],
		"min_cm": 24,
		"max_cm": 48,
		"bonus_gold": 4,
		"tint": Color(0.58, 0.88, 1.0),
	},
	{
		"id": &"barbel_river",
		"name_key": "fish_sp_barbel_name",
		"desc_key": "fish_sp_barbel_desc",
		"habitat_key": "map_river",
		"regions": [&"river", &"deepwood"],
		"min_cm": 22,
		"max_cm": 45,
		"bonus_gold": 4,
		"tint": Color(0.96, 0.68, 0.54),
	},
	{
		"id": &"catfish_swamp",
		"name_key": "fish_sp_catfish_name",
		"desc_key": "fish_sp_catfish_desc",
		"habitat_key": "map_swamp",
		"regions": [&"swamp"],
		"min_cm": 30,
		"max_cm": 64,
		"bonus_gold": 6,
		"tint": Color(0.68, 0.84, 0.56),
	},
	{
		"id": &"trout_snow",
		"name_key": "fish_sp_trout_name",
		"desc_key": "fish_sp_trout_desc",
		"habitat_key": "map_snow",
		"regions": [&"snow"],
		"min_cm": 28,
		"max_cm": 58,
		"bonus_gold": 7,
		"tint": Color(0.74, 0.96, 1.0),
	},
	{
		"id": &"arowana_lumina",
		"name_key": "fish_sp_arowana_name",
		"desc_key": "fish_sp_arowana_desc",
		"habitat_key": "fish_hab_golden",
		"regions": [],
		"min_cm": 52,
		"max_cm": 88,
		"bonus_gold": 12,
		"tint": Color(1.0, 0.92, 0.42),
		"legendary": true,
	},
]


static func get_species(id: StringName) -> Dictionary:
	for sp: Dictionary in SPECIES:
		if (sp["id"] as StringName) == id:
			return sp
	return {}


static func roll_species_for_region(region_id: StringName, is_perfect: bool, rng: RandomNumberGenerator) -> Dictionary:
	if is_perfect and rng.randf() < 0.35:
		var leg: Dictionary = get_species(&"arowana_lumina")
		var l_cm: int = rng.randi_range(int(leg["min_cm"]), int(leg["max_cm"]))
		return {"species": leg, "size_cm": l_cm}
	var chosen: Dictionary = SPECIES[0]
	for sp: Dictionary in SPECIES:
		if bool(sp.get("legendary", false)):
			continue
		var regs: Array = sp.get("regions", []) as Array
		if regs.has(region_id):
			chosen = sp
			break
	var lo: int = int(chosen["min_cm"])
	var hi: int = int(chosen["max_cm"])
	if is_perfect:
		lo = int(lerpf(float(lo), float(hi), 0.55))
	var cm: int = rng.randi_range(lo, hi)
	return {"species": chosen, "size_cm": cm}

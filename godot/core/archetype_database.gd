class_name ArchetypeDatabase
extends RefCounted
## Sistem Aliran & Gelar Sinergi Tempur (Pilar 2 GAME_DESIGN.md: Build & Mantra):
## Memberi identitas gaya bertarung berdasarkan jurus yang telah dipelajari Arka.

const ARCHETYPES: Array[Dictionary] = [
	{
		"id": &"wanderer",
		"name_key": "arch_wanderer_name",
		"desc_key": "arch_wanderer_desc",
		"req_skills": [],
	},
	{
		"id": &"ember_blade",
		"name_key": "arch_ember_name",
		"desc_key": "arch_ember_desc",
		"req_skills": [&"fire"],
	},
	{
		"id": &"holy_warden",
		"name_key": "arch_warden_name",
		"desc_key": "arch_warden_desc",
		"req_skills": [&"heal", &"holy"], # salah satu cukup
	},
	{
		"id": &"mist_stalker",
		"name_key": "arch_stalker_name",
		"desc_key": "arch_stalker_desc",
		"req_skills": [&"venom", &"nova"], # salah satu cukup
	},
]


static func get_archetype(id: StringName) -> Dictionary:
	for a: Dictionary in ARCHETYPES:
		if (a["id"] as StringName) == id:
			return a
	return ARCHETYPES[0]


static func is_unlocked(arch_id: StringName, learned_skills: Array[StringName]) -> bool:
	var a: Dictionary = get_archetype(arch_id)
	if (a["id"] as StringName) != arch_id:
		return false
	var reqs: Array = a["req_skills"] as Array
	if reqs.is_empty():
		return true
	for r: Variant in reqs:
		if learned_skills.has(r as StringName):
			return true
	return false

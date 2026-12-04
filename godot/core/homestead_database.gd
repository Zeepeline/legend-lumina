class_name HomesteadDatabase
extends RefCounted
## Katalog fasilitas pemugaran Markas Rumah Arka (Pilar 3 GAME_DESIGN.md: Markas):
## Rumah Arka berkembang bertahap melalui 3 sudut fungsional yang memberi pasif permanen
## sekaligus stasiun interaktif langsung di dalam interior home.tscn.

const UPGRADES: Array[Dictionary] = [
	{
		"id": &"workshop",
		"name_key": "home_upg_workshop_name",
		"desc_key": "home_upg_workshop_desc",
		"cost_gold": 60,
		"ingredients": {"ore": 2},
	},
	{
		"id": &"kitchen",
		"name_key": "home_upg_kitchen_name",
		"desc_key": "home_upg_kitchen_desc",
		"cost_gold": 50,
		"ingredients": {"fish": 2, "honey": 1},
	},
	{
		"id": &"arcane_study",
		"name_key": "home_upg_study_name",
		"desc_key": "home_upg_study_desc",
		"cost_gold": 80,
		"ingredients": {"shard": 2, "jelly": 2},
	},
	{
		"id": &"gallery_wing",
		"name_key": "home_upg_gallery_name",
		"desc_key": "home_upg_gallery_desc",
		"cost_gold": 100,
		"ingredients": {"ore": 2, "pelt": 2},
	},
]


static func get_upgrade(id: StringName) -> Dictionary:
	for u: Dictionary in UPGRADES:
		if (u["id"] as StringName) == id:
			return u
	return {}


static func has_upgrade(id: StringName) -> bool:
	return not get_upgrade(id).is_empty()


static func can_build(inv: Dictionary, gold: int, built: Array[StringName], id: StringName) -> bool:
	if built.has(id):
		return false
	var u: Dictionary = get_upgrade(id)
	if u.is_empty():
		return false
	if gold < int(u.get("cost_gold", 0)):
		return false
	var need: Dictionary = u.get("ingredients", {}) as Dictionary
	for k: Variant in need.keys():
		if InventoryLogic.count_item(inv, StringName(str(k))) < int(need[k]):
			return false
	return true


static func format_cost(inv: Dictionary, u: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	var g: int = int(u.get("cost_gold", 0))
	if g > 0:
		parts.append("%d G" % g)
	var need: Dictionary = u.get("ingredients", {}) as Dictionary
	for k: Variant in need.keys():
		var iid: StringName = StringName(str(k))
		parts.append("%s %d/%d" % [
			ItemDatabase.display_name(iid),
			InventoryLogic.count_item(inv, iid),
			int(need[k]),
		])
	return " · ".join(parts)

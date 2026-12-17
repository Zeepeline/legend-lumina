class_name ItemDatabase
extends RefCounted
## Katalog senjata, zirah, dan barang Benua Lumina (resource .tres di res://data/).
## Catatan kanon: pakaian awal Arka adalah Pakaian Lusuh (basah terseret arus Sungai Senja),
## dan musuh Bab 1 adalah Bandit Penjarah / Kapten Bandit. Teks tampilan ada di CSV;
## jangan ganti ID atau path resource lama demi kompatibilitas save.

const WEAPONS: Array[WeaponData] = [
	preload("res://data/weapons/starter_sword.tres"),
	preload("res://data/weapons/wood_axe.tres"),
	preload("res://data/weapons/iron_sword.tres"),
	preload("res://data/weapons/steel_sword.tres"),
	preload("res://data/weapons/crystal_sword.tres"),
	preload("res://data/weapons/iron_spear.tres"),
	preload("res://data/weapons/battle_axe.tres"),
	preload("res://data/weapons/iron_hammer.tres"),
	preload("res://data/weapons/knight_greatsword.tres"),
	preload("res://data/weapons/royal_greatsword.tres"),
	preload("res://data/weapons/hunter_bow.tres"),
	preload("res://data/weapons/wind_longbow.tres"),
	preload("res://data/weapons/academy_staff.tres"),
	preload("res://data/weapons/archmage_staff.tres"),
]

const ARMORS: Array[ArmorData] = [
	preload("res://data/armors/cloth_tunic.tres"),
	preload("res://data/armors/leather_vest.tres"),
	preload("res://data/armors/iron_chainmail.tres"),
	preload("res://data/armors/stone_armor.tres"),
	preload("res://data/armors/knight_plate_armor.tres"),
	preload("res://data/armors/royal_guard_armor.tres"),
	preload("res://data/armors/ranger_archer_armor.tres"),
	preload("res://data/armors/shadow_archer_armor.tres"),
	preload("res://data/armors/academy_mage_robe.tres"),
	preload("res://data/armors/archmage_lumina_robe.tres"),
]

const ITEMS: Array[ItemData] = [
	preload("res://data/items/potion.tres"),
	preload("res://data/items/hi_potion.tres"),
	preload("res://data/items/ether.tres"),
	preload("res://data/items/bread_mila.tres"),
	preload("res://data/items/honey.tres"),
	preload("res://data/items/jelly.tres"),
	preload("res://data/items/pelt.tres"),
	preload("res://data/items/tusk.tres"),
	preload("res://data/items/ore.tres"),
	preload("res://data/items/wood.tres"),
	preload("res://data/items/shard.tres"),
	preload("res://data/items/fish.tres"),
	preload("res://data/items/grilled_fish.tres"),
	preload("res://data/items/antidote.tres"),
	preload("res://data/items/ember_gel.tres"),
	preload("res://data/items/ember_core.tres"),
	preload("res://data/items/fire_blade_oil.tres"),
	preload("res://data/items/carrot.tres"),
	preload("res://data/items/cabbage.tres"),
	preload("res://data/items/fine_sand.tres"),
	preload("res://data/items/moss_spore.tres"),
	preload("res://data/items/dewdrop_core.tres"),
	preload("res://data/items/pebble_shard.tres"),
	preload("res://data/items/cloud_fiber.tres"),
	preload("res://data/items/dew_moss_tonic.tres"),
	preload("res://data/items/nails.tres"),
	preload("res://data/items/wild_berry.tres"),
	preload("res://data/items/forest_mushroom.tres"),
	preload("res://data/items/river_mint.tres"),
	preload("res://data/items/pine_cone_nut.tres"),
	preload("res://data/items/coastal_clam.tres"),
	preload("res://data/items/wheat_sack.tres"),
	preload("res://data/items/herb.tres"),
	preload("res://data/items/wool_fleece.tres"),
	preload("res://data/items/sea_salt.tres"),
]

const ITEM_SOURCE_HINTS: Dictionary = {
	&"wheat_sack": "Lapak Desa Pertanian, Ibu Kota, atau kafilah",
	&"sea_salt": "Dermaga Desa Pesisir atau Kafilah Timur",
	&"herb": "Kios Desa Rempah atau Koperasi Akademi",
	&"fish": "Pancing perairan atau Dermaga Desa Pesisir",
	&"wool_fleece": "Lapak Desa Ternak, Puncak Beku, atau Ibu Kota",
	&"ore": "Tambang Gua Batu, Gerbang/Pasar Kota, Ibu Kota",
	&"nails": "Bengkel Pak Besi, Pasar Kota, atau Ibu Kota",
	&"wood": "Tebang pohon (Kapak) atau Pasar Desa Lumina",
	&"wild_berry": "Petik di Padang Bunga, Hutan Gugur, & Rumput",
	&"forest_mushroom": "Petik di Hutan Dalam, Hutan Gugur, & Pinus",
	&"river_mint": "Petik di Lembah Sungai Senja & tepian Rawa",
	&"pine_cone_nut": "Ambil di Dataran Tinggi Pinus & Sabana Timur",
	&"coastal_clam": "Ambil di pasir pantai pesisir & Desa Pesisir",
	&"carrot": "Kebun Rumah Desa & Lapak Desa Pertanian",
	&"cabbage": "Kebun Rumah Desa & Lapak Desa Pertanian",
	&"honey": "Pasar Desa Lumina, Padang Angin, Desa Rempah",
	&"bread_mila": "Pasar Desa Lumina, Desa Pertanian, Jalan Raya",
	&"fine_sand": "Urat Batu Sungai & Pantai Desa Pesisir",
	&"pelt": "Buruan hutan, Desa Ternak, atau Puncak Beku",
	&"tusk": "Buruan Hutan Lumina & Padang Angin",
	&"jelly": "Slime Hutan Lumina, Sungai, atau Rawa",
	&"shard": "Gua Batu, Pasar/Lelang Kota, Barter Jalan Raya",
	&"ember_gel": "Slime Bara (Gua/Salju) atau Barter Jalan Raya",
	&"ember_core": "Slime Bara (Gua/Salju) atau Barter Jalan Raya",
	&"cloud_fiber": "Monster kecil medan benua terbuka",
	&"dewdrop_core": "Monster kecil medan benua terbuka",
	&"moss_spore": "Monster kecil medan benua terbuka",
	&"pebble_shard": "Urat Batu Padang/Sungai & Satwa Batu Gua",
	&"potion": "Racik sendiri atau beli di Pasar/Akademi",
	&"hi_potion": "Beli di Pasar/Lelang atau Ibu Kota",
	&"ether": "Racik sendiri atau beli di Pasar/Akademi",
	&"antidote": "Racik sendiri atau beli di Pasar/Akademi",
	&"grilled_fish": "Masak ikan atau beli di Pasar/Pesisir",
	&"fire_blade_oil": "Racik Gel Bara atau Barter Kafilah",
	&"dew_moss_tonic": "Racik Inti Embun & Spora Lumut",
}


static var _unarmed_cache: WeaponData = null


static func _unarmed_weapon() -> WeaponData:
	if _unarmed_cache == null:
		var w: WeaponData = WeaponData.new()
		w.id = &""
		w.name_key = "Tangan Kosong"
		w.description_key = "Bertarung dengan kepalan tangan kosong. Tidak setajam bilah, tapi selalu siap dipakai."
		w.weapon_type = "unarmed"
		w.damage_bonus = 0
		w.magic_bonus = 0
		w.damage_mult = 0.85
		w.crit_chance = 0.05
		w.stamina_cost = 6.0
		w.knockback = 100.0
		w.cooldown = 0.28
		w.hitbox_radius = 16.0
		w.hitbox_reach = 16.0
		_unarmed_cache = w
	return _unarmed_cache


static func get_weapon(id: StringName) -> WeaponData:
	if id == &"":
		return _unarmed_weapon()
	for w: WeaponData in WEAPONS:
		if w.id == id:
			return w
	return _unarmed_weapon()


static func has_weapon(id: StringName) -> bool:
	for w: WeaponData in WEAPONS:
		if w.id == id:
			return true
	return false


static func get_armor(id: StringName) -> ArmorData:
	for a: ArmorData in ARMORS:
		if a.id == id:
			return a
	return ARMORS[0]


static func has_armor(id: StringName) -> bool:
	for a: ArmorData in ARMORS:
		if a.id == id:
			return true
	return false


static func get_item(id: StringName) -> ItemData:
	for it: ItemData in ITEMS:
		if it.id == id:
			return it
	return null


static func entry_kind(id: StringName) -> String:
	if has_weapon(id):
		return "weapon"
	if has_armor(id):
		return "armor"
	if CharmDatabase.has_charm(id):
		return "charm"
	if get_item(id) != null:
		return "item"
	return ""


static func display_name(id: StringName) -> String:
	var w: WeaponData = null
	for w_cand: WeaponData in WEAPONS:
		if w_cand.id == id:
			w = w_cand
			break
	if w != null:
		return TranslationServer.translate(w.name_key)
	for a: ArmorData in ARMORS:
		if a.id == id:
			return TranslationServer.translate(a.name_key)
	var ch: Dictionary = CharmDatabase.get_charm(id)
	if not ch.is_empty():
		return TranslationServer.translate(String(ch["name_key"]))
	var it: ItemData = get_item(id)
	if it != null:
		return TranslationServer.translate(it.name_key)
	return String(id)


static func get_display_name(id: StringName) -> String:
	return display_name(id)


## Mengembalikan petunjuk singkat asal wilayah, lapak, atau aktivitas pengumpulan untuk bahan item_id.
static func source_hint_for(item_id: StringName) -> String:
	if item_id == &"":
		return ""
	if ITEM_SOURCE_HINTS.has(item_id):
		return str(ITEM_SOURCE_HINTS[item_id])
	var norm_id: StringName = StringName(str(item_id))
	if ITEM_SOURCE_HINTS.has(norm_id):
		return str(ITEM_SOURCE_HINTS[norm_id])
	return ""


## Menyusun hingga max_items baris petunjuk asal bahan yang masih kurang terhadap resep need.
static func missing_ingredients_hint(inv: Dictionary, need: Dictionary, max_items: int = 2) -> String:
	if need.is_empty() or max_items <= 0:
		return ""
	var lines: PackedStringArray = PackedStringArray()
	for k: Variant in need.keys():
		var iid: StringName = StringName(str(k))
		var req: int = int(need[k])
		if req <= 0:
			continue
		if InventoryLogic.count_item(inv, iid) >= req:
			continue
		var hint: String = source_hint_for(iid)
		if hint.is_empty():
			continue
		var disp: String = get_display_name(iid).replace("\u2013", "-").replace("\u2014", "-")
		lines.append("Cari %s: %s" % [disp, hint])
		if lines.size() >= max_items:
			break
	return "\n".join(lines)


static func buy_price(id: StringName) -> int:
	for w: WeaponData in WEAPONS:
		if w.id == id:
			return w.price
	for a: ArmorData in ARMORS:
		if a.id == id:
			return a.price
	var ch: Dictionary = CharmDatabase.get_charm(id)
	if not ch.is_empty():
		return int(ch.get("price", 0))
	var it: ItemData = get_item(id)
	return it.price if it != null else 0


static func sell_price(id: StringName) -> int:
	for w: WeaponData in WEAPONS:
		if w.id == id:
			return w.sell_price
	for a: ArmorData in ARMORS:
		if a.id == id:
			return a.sell_price
	var ch: Dictionary = CharmDatabase.get_charm(id)
	if not ch.is_empty():
		return int(ch.get("sell_price", 0))
	var it: ItemData = get_item(id)
	return it.sell_price if it != null else 0


## Mengundi drop tambahan Slime Bara (8% Inti Bara, 28% Gel Bara) dan bahan khas mob kecil.
static func roll_extra_slime_loot(enemy_id: StringName, rng: RandomNumberGenerator) -> StringName:
	if rng == null:
		return &""
	if not String(enemy_id).contains("ember_slime"):
		return roll_small_mob_material(enemy_id, rng)
	var roll: float = rng.randf()
	if roll < 0.08:
		return &"ember_core"
	if roll < 0.36:
		return &"ember_gel"
	return &""


## Bahan khas dari lima mob kecil di medan penghubung. Satu undian per musuh.
static func roll_small_mob_material(enemy_id: StringName, rng: RandomNumberGenerator) -> StringName:
	if rng == null:
		return &""
	var material_id: StringName = &""
	match enemy_id:
		&"sand_blob":
			material_id = &"fine_sand"
		&"moss_ball":
			material_id = &"moss_spore"
		&"water_drop":
			material_id = &"dewdrop_core"
		&"living_pebble":
			material_id = &"pebble_shard"
		&"cloud_pudding":
			material_id = &"cloud_fiber"
	if material_id != &"" and rng.randf() < 0.55:
		return material_id
	return &""

class_name CollectionDatabase
extends RefCounted
## Katalog Rak Koleksi Loteng Rumah Arka (R-04):
## Menyatukan 18 pajangan visual dalam 3 kategori (7 Piala Bos, 6 Curio & Ikan Pancing, 5 Prasasti Kuno)
## yang otomatis menyala dari progres nyata GameStateStore dan memberi bonus pasif ringan
## begitu Sayap Loteng & Rak Koleksi (&"gallery_wing") selesai dibangun.

const ENTRIES: Array[Dictionary] = [
	# === KATEGORI 1: 7 PIALA BOS BENUA LUMINA (Baris 0 spritesheet, pedestal utara) ===
	{
		"id": &"trophy_squeen",
		"category": &"boss",
		"sheet_col": 0,
		"sheet_row": 0,
		"slot_pos": Vector2(36.0, 48.0),
		"name_key": "col_boss_squeen_name",
		"desc_key": "col_boss_squeen_desc",
		"hint_key": "col_boss_squeen_hint",
		"flag": &"boss_squeen",
		"enemy_id": &"squeen",
	},
	{
		"id": &"trophy_gsnake",
		"category": &"boss",
		"sheet_col": 1,
		"sheet_row": 0,
		"slot_pos": Vector2(64.0, 48.0),
		"name_key": "col_boss_gsnake_name",
		"desc_key": "col_boss_gsnake_desc",
		"hint_key": "col_boss_gsnake_hint",
		"flag": &"boss_gsnake",
		"enemy_id": &"gsnake",
	},
	{
		"id": &"trophy_slaver_captain",
		"category": &"boss",
		"sheet_col": 2,
		"sheet_row": 0,
		"slot_pos": Vector2(92.0, 48.0),
		"name_key": "col_boss_slaver_name",
		"desc_key": "col_boss_slaver_desc",
		"hint_key": "col_boss_slaver_hint",
		"flag": &"boss_slaver_captain",
		"enemy_id": &"slaver_captain",
	},
	{
		"id": &"trophy_golemk",
		"category": &"boss",
		"sheet_col": 3,
		"sheet_row": 0,
		"slot_pos": Vector2(120.0, 48.0),
		"name_key": "col_boss_golemk_name",
		"desc_key": "col_boss_golemk_desc",
		"hint_key": "col_boss_golemk_hint",
		"flag": &"boss_golemk",
		"enemy_id": &"golemk",
	},
	{
		"id": &"trophy_samurai",
		"category": &"boss",
		"sheet_col": 4,
		"sheet_row": 0,
		"slot_pos": Vector2(148.0, 48.0),
		"name_key": "col_boss_samurai_name",
		"desc_key": "col_boss_samurai_desc",
		"hint_key": "col_boss_samurai_hint",
		"flag": &"boss_samurai",
		"enemy_id": &"samurai",
	},
	{
		"id": &"trophy_witch",
		"category": &"boss",
		"sheet_col": 5,
		"sheet_row": 0,
		"slot_pos": Vector2(176.0, 48.0),
		"name_key": "col_boss_witch_name",
		"desc_key": "col_boss_witch_desc",
		"hint_key": "col_boss_witch_hint",
		"flag": &"boss_witch",
		"enemy_id": &"witch",
	},
	{
		"id": &"trophy_kryos",
		"category": &"boss",
		"sheet_col": 6,
		"sheet_row": 0,
		"slot_pos": Vector2(204.0, 48.0),
		"name_key": "col_boss_kryos_name",
		"desc_key": "col_boss_kryos_desc",
		"hint_key": "col_boss_kryos_hint",
		"flag": &"boss_kryos",
		"enemy_id": &"kryos",
	},

	# === KATEGORI 2: 6 CURIO & TANGKAPAN PANCING LANGKA (Baris 1, lemari kaca barat) ===
	{
		"id": &"curio_bottle_1",
		"category": &"angler",
		"sheet_col": 0,
		"sheet_row": 1,
		"slot_pos": Vector2(25.0, 87.0),
		"name_key": "col_bottle_1_name",
		"desc_key": "curio_bottle_1",
		"hint_key": "col_bottle_hint",
		"flag": &"curio_bottle_1",
	},
	{
		"id": &"curio_bottle_2",
		"category": &"angler",
		"sheet_col": 1,
		"sheet_row": 1,
		"slot_pos": Vector2(42.0, 87.0),
		"name_key": "col_bottle_2_name",
		"desc_key": "curio_bottle_2",
		"hint_key": "col_bottle_hint",
		"flag": &"curio_bottle_2",
	},
	{
		"id": &"curio_bottle_3",
		"category": &"angler",
		"sheet_col": 2,
		"sheet_row": 1,
		"slot_pos": Vector2(25.0, 107.0),
		"name_key": "col_bottle_3_name",
		"desc_key": "curio_bottle_3",
		"hint_key": "col_bottle_hint",
		"flag": &"curio_bottle_3",
	},
	{
		"id": &"curio_bottle_4",
		"category": &"angler",
		"sheet_col": 3,
		"sheet_row": 1,
		"slot_pos": Vector2(42.0, 107.0),
		"name_key": "col_bottle_4_name",
		"desc_key": "curio_bottle_4",
		"hint_key": "col_bottle_hint",
		"flag": &"curio_bottle_4",
	},
	{
		"id": &"angler_regional",
		"category": &"angler",
		"sheet_col": 4,
		"sheet_row": 1,
		"slot_pos": Vector2(25.0, 127.0),
		"name_key": "col_fish_regional_name",
		"desc_key": "col_fish_regional_desc",
		"hint_key": "col_fish_regional_hint",
		"min_species": 3,
	},
	{
		"id": &"angler_arowana",
		"category": &"angler",
		"sheet_col": 5,
		"sheet_row": 1,
		"slot_pos": Vector2(42.0, 127.0),
		"name_key": "col_fish_arowana_name",
		"desc_key": "col_fish_arowana_desc",
		"hint_key": "col_fish_arowana_hint",
		"species_id": "arowana_lumina",
	},

	# === KATEGORI 3: 5 PRASASTI KUNO BENUA LUMINA (Baris 2, rak relik timur) ===
	{
		"id": &"relic_lake",
		"category": &"relic",
		"sheet_col": 0,
		"sheet_row": 2,
		"slot_pos": Vector2(199.0, 87.0),
		"name_key": "ui_runestone_lake_title",
		"desc_key": "rune_lake_1",
		"hint_key": "col_relic_lake_hint",
		"flag": &"runestone_lake_read",
	},
	{
		"id": &"relic_meadow",
		"category": &"relic",
		"sheet_col": 1,
		"sheet_row": 2,
		"slot_pos": Vector2(216.0, 87.0),
		"name_key": "ui_runestone_meadow_title",
		"desc_key": "rune_meadow_1",
		"hint_key": "col_relic_meadow_hint",
		"flag": &"runestone_meadow_read",
	},
	{
		"id": &"relic_road",
		"category": &"relic",
		"sheet_col": 2,
		"sheet_row": 2,
		"slot_pos": Vector2(199.0, 107.0),
		"name_key": "ui_runestone_road_title",
		"desc_key": "rune_road_1",
		"hint_key": "col_relic_road_hint",
		"flag": &"runestone_road_read",
	},
	{
		"id": &"relic_snow",
		"category": &"relic",
		"sheet_col": 3,
		"sheet_row": 2,
		"slot_pos": Vector2(216.0, 107.0),
		"name_key": "ui_runestone_snow_title",
		"desc_key": "rune_snow_1",
		"hint_key": "col_relic_snow_hint",
		"flag": &"runestone_snow_read",
	},
	{
		"id": &"relic_aurel",
		"category": &"relic",
		"sheet_col": 4,
		"sheet_row": 2,
		"slot_pos": Vector2(207.0, 127.0),
		"name_key": "ui_runestone_aurel_title",
		"desc_key": "rune_aurel_1",
		"hint_key": "col_relic_aurel_hint",
		"flag": &"runestone_aurel_read",
	},
]


static func is_unlocked(gs: GameStateStore, entry: Dictionary) -> bool:
	if gs == null:
		return false
	if entry.has("flag"):
		var flg: StringName = entry["flag"] as StringName
		if bool(gs.get_flag(flg, false)):
			return true
	if entry.has("enemy_id"):
		var eid: StringName = entry["enemy_id"] as StringName
		if gs.get_enemy_kills(eid) > 0:
			return true
	if entry.has("min_species"):
		if gs.caught_fish_species.size() >= int(entry["min_species"]):
			return true
	if entry.has("species_id"):
		if gs.caught_fish_species.has(str(entry["species_id"])):
			return true
	return false


static func get_entry(id: StringName) -> Dictionary:
	for e: Dictionary in ENTRIES:
		if (e["id"] as StringName) == id:
			return e
	return {}


static func counts_by_category(gs: GameStateStore) -> Dictionary:
	var out: Dictionary = {
		"boss": 0,
		"boss_total": 0,
		"angler": 0,
		"angler_total": 0,
		"relic": 0,
		"relic_total": 0,
		"total": 0,
		"max_total": ENTRIES.size(),
	}
	for e: Dictionary in ENTRIES:
		var cat: String = String(e["category"])
		out[cat + "_total"] = int(out[cat + "_total"]) + 1
		if is_unlocked(gs, e):
			out[cat] = int(out[cat]) + 1
			out["total"] = int(out["total"]) + 1
	return out


## Bonus pasif ringan dari pajangan Rak Koleksi (aktif setelah Sayap Loteng dibangun):
## - Piala Bos: +2 Max HP per piala (maks +14), +1 ATK saat >= 4 piala bos
## - Curio & Pancing: +1 Max MP per pajangan (maks +6), +2% Crit saat Arwana Lumina terpajang
## - Prasasti Kuno: +1 DEF (>= 2 prasasti), +2 DEF (5/5 prasasti), +1 MAG (>= 3 prasasti)
static func compute_bonuses(gs: GameStateStore) -> Dictionary:
	var res: Dictionary = {
		"max_hp": 0,
		"max_mp": 0,
		"atk": 0,
		"def": 0,
		"mag": 0,
		"crit_bonus": 0.0,
	}
	if gs == null or not gs.has_homestead_upgrade(&"gallery_wing"):
		return res
	var c: Dictionary = counts_by_category(gs)
	var b_cnt: int = int(c["boss"])
	var a_cnt: int = int(c["angler"])
	var r_cnt: int = int(c["relic"])
	res["max_hp"] = b_cnt * 2
	if b_cnt >= 4:
		res["atk"] = 1
	res["max_mp"] = a_cnt
	if is_unlocked(gs, get_entry(&"angler_arowana")):
		res["crit_bonus"] = 0.02
	if r_cnt >= 5:
		res["def"] = 2
	elif r_cnt >= 2:
		res["def"] = 1
	if r_cnt >= 3:
		res["mag"] = 1
	return res


const ARMORY_WEAPON_ORDER: Array[StringName] = [
	&"starter_sword",
	&"iron_sword",
	&"iron_spear",
	&"steel_sword",
	&"battle_axe",
	&"crystal_sword",
]

const ARMORY_ARMOR_ORDER: Array[StringName] = [
	&"cloth_tunic",
	&"leather_vest",
	&"iron_chainmail",
	&"stone_armor",
]


## Ringkasan Galeri Persenjataan & Zirah di Loteng Rumah Arka (T-28).
## Tidak mengubah jumlah ENTRIES (18) maupun compute_bonuses() R-04.
static func armory_summary(gs: GameStateStore) -> Dictionary:
	var w_owned: int = 0
	var a_owned: int = 0
	var total_forge: int = 0
	var best_w: StringName = &""
	var best_w_score: int = -1
	var next_w: StringName = &""
	var best_a: StringName = &""
	var best_a_score: int = -1
	var next_a: StringName = &""

	if gs != null:
		for wid: StringName in ARMORY_WEAPON_ORDER:
			if gs.owned_weapons.has(wid):
				w_owned += 1
				var wlv: int = gs.get_weapon_upgrade_level(wid)
				total_forge += wlv
				var wpn: WeaponData = ItemDatabase.get_weapon(wid)
				var sc_w: int = (wpn.damage_bonus if wpn != null else 0) + CraftLogic.weapon_upgrade_atk(wlv)
				if sc_w > best_w_score:
					best_w_score = sc_w
					best_w = wid
			elif next_w == &"":
				next_w = wid

		for aid: StringName in ARMORY_ARMOR_ORDER:
			if gs.owned_armors.has(aid):
				a_owned += 1
				var alv: int = gs.get_armor_upgrade_level(aid)
				total_forge += alv
				var arm: ArmorData = ItemDatabase.get_armor(aid)
				var sc_a: int = (arm.defense_bonus if arm != null else 0) + CraftLogic.armor_upgrade_def(alv)
				if sc_a > best_a_score:
					best_a_score = sc_a
					best_a = aid
			elif next_a == &"":
				next_a = aid
	else:
		next_w = ARMORY_WEAPON_ORDER[0]
		next_a = ARMORY_ARMOR_ORDER[0]

	return {
		"weapons_owned": w_owned,
		"weapons_total": ARMORY_WEAPON_ORDER.size(),
		"armors_owned": a_owned,
		"armors_total": ARMORY_ARMOR_ORDER.size(),
		"total_forge_levels": total_forge,
		"best_weapon_id": best_w,
		"best_armor_id": best_a,
		"next_weapon_id": next_w,
		"next_armor_id": next_a,
	}

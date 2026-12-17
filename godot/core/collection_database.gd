class_name CollectionDatabase
extends RefCounted
## Katalog Rak Koleksi Loteng Rumah Arka (R-04):
## Menyatukan 17 pajangan visual dalam 3 kategori (6 Piala Bos, 6 Curio & Ikan Pancing, 5 Prasasti Kuno)
## yang otomatis menyala dari progres nyata GameStateStore dan memberi bonus pasif ringan
## begitu Sayap Loteng & Rak Koleksi (&"gallery_wing") selesai dibangun.

const ENTRIES: Array[Dictionary] = [
	# === KATEGORI 1: 6 PIALA BOS BENUA LUMINA (Baris 0 spritesheet, pedestal utara) ===
	{
		"id": &"trophy_squeen",
		"category": &"boss",
		"sheet_col": 0,
		"sheet_row": 0,
		"slot_pos": Vector2(36.0, 48.0),
		"name_key": "col_boss_squeen_name",
		"desc_key": "col_boss_squeen_desc",
		"hint_key": "col_boss_squeen_hint",
		"curator_note": "Tudung spora raksasa yang mengering keras setelah Ratu Jamur tumbang di kedalaman Hutan Dalam, penanda jalur rimba selatan kembali bisa dilalui pemburu desa.",
		"flag": &"boss_squeen",
		"enemy_id": &"squeen",
	},
	{
		"id": &"trophy_slaver_captain",
		"category": &"boss",
		"sheet_col": 2,
		"sheet_row": 0,
		"slot_pos": Vector2(70.0, 48.0),
		"name_key": "col_boss_slaver_name",
		"desc_key": "col_boss_slaver_desc",
		"hint_key": "col_boss_slaver_hint",
		"curator_note": "Ketopong baja penyok milik Kapten Bandit penjarah selatan; di balik markasnya dulu tersimpan surat kontrak upeti kristal yang membuka benang merah pertama.",
		"flag": &"boss_slaver_captain",
		"enemy_id": &"slaver_captain",
	},
	{
		"id": &"trophy_golemk",
		"category": &"boss",
		"sheet_col": 3,
		"sheet_row": 0,
		"slot_pos": Vector2(104.0, 48.0),
		"name_key": "col_boss_golemk_name",
		"desc_key": "col_boss_golemk_desc",
		"hint_key": "col_boss_golemk_hint",
		"curator_note": "Bongkahan inti batu penjaga kuno Gua Batu yang dulu mengamuk bukan karena jahat, melainkan karena paku segel kristal tambang tua terus dicongkel penambang liar.",
		"flag": &"boss_golemk",
		"enemy_id": &"golemk",
	},
	{
		"id": &"trophy_samurai",
		"category": &"boss",
		"sheet_col": 4,
		"sheet_row": 0,
		"slot_pos": Vector2(138.0, 48.0),
		"name_key": "col_boss_samurai_name",
		"desc_key": "col_boss_samurai_desc",
		"hint_key": "col_boss_samurai_hint",
		"curator_note": "Ketopong bulan sabit tanda penghormatan dari duel bersih melawan pendekar kelana di tengah hembusan angin Padang Angin.",
		"flag": &"boss_samurai",
		"enemy_id": &"samurai",
	},
	{
		"id": &"trophy_witch",
		"category": &"boss",
		"sheet_col": 5,
		"sheet_row": 0,
		"slot_pos": Vector2(172.0, 48.0),
		"name_key": "col_boss_witch_name",
		"desc_key": "col_boss_witch_desc",
		"hint_key": "col_boss_witch_hint",
		"curator_note": "Topi hitam tua milik Morgath, mantan murid Akademi Cahaya yang tergelincir sihir terlarang; sejak ia dihentikan, aliran Sungai Senja sampai Desa Pesisir perlahan jernih.",
		"flag": &"boss_witch",
		"enemy_id": &"witch",
	},
	{
		"id": &"trophy_kryos",
		"category": &"boss",
		"sheet_col": 6,
		"sheet_row": 0,
		"slot_pos": Vector2(206.0, 48.0),
		"name_key": "col_boss_kryos_name",
		"desc_key": "col_boss_kryos_desc",
		"hint_key": "col_boss_kryos_hint",
		"curator_note": "Pecahan tanduk es safir Naga Es Kryos yang dingin namun tenang setelah amarahnya mereda di puncak Pegunungan Tulang Naga bersama Penjaga Nila.",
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
		"curator_note": "Botol kaca tua bersegel lilin merah yang mengapung dari tepian Danau Cermin, membawa catatan tentang sumpah lama para Penjaga Cahaya.",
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
		"curator_note": "Botol pesan nelayan senior Sungai Senja tentang rahasia memasak Kaldu Ikan Danau sebelum melempar kail di arus deras.",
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
		"curator_note": "Coretan peta penjelajah Gua Batu yang mencatat klaster urat kristal dan ceruk batu retak peninggalan masa penambangan tua.",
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
		"curator_note": "Surat bersegel ungu dari pengelana jalur utara yang melintasi Jalan Raya Lama hingga tonggak batu ziarah Puncak Beku.",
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
		"curator_note": "Plakat kayu jati berukir jaring yang diberikan kepada pemancing yang mengenal watak perairan benua dari Danau Cermin hingga dermaga Kakap Teluk Desa Pesisir.",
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
		"curator_note": "Sisik keemasan Arwana Cahaya Lumina berkilau lembut di balik kaca - bukti kesabaran membaca riak air dan tarikan tepat di detik emas.",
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
		"curator_note": "Salinan gosokan arang dari batu berlumut Danau Cermin, mencatat awal mula pendar cahaya di permukaan air kuil.",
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
		"curator_note": "Salinan prasasti sabana yang menandai hembusan angin gilingan kincir Padang Angin dan jalur lama menuju mulut Gua Batu.",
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
		"curator_note": "Catatan batu tonggak Jalan Raya Lama yang sejak zaman Kerajaan Aurel menjadi penuntun jarak bagi kafilah menuju Gerbang Kota Lumina.",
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
		"curator_note": "Salinan ukiran bersalju dari lereng Pegunungan Tulang Naga tentang kesabaran menjaga obor di tengah badai utara.",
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
		"curator_note": "Gosokan prasasti pualam terlilit akar di Reruntuhan Aurel - saksi bisu Perang Akar seribu tahun silam dan tujuh paku cahaya penjaga benua.",
		"flag": &"runestone_aurel_read",
	},
]


static func curator_note_for(id: StringName) -> String:
	var e: Dictionary = get_entry(id)
	return str(e.get("curator_note", ""))


static func category_lore_blurb(category: StringName) -> String:
	match category:
		&"boss":
			return "Piala dari setiap ancaman besar yang berhasil diredam bersama warga dan sekutu penjuru Benua Lumina."
		&"angler":
			return "Lemari kaca berisi botol pesan hanyut serta catatan tradisi perairan dari Danau Cermin, Sungai Senja, hingga dermaga Desa Pesisir."
		&"relic":
			return "Kumpulan salinan gosokan arang dari prasasti batu kuno peninggalan Kerajaan Aurel dan Ordo Penjaga Cahaya."
	return ""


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
## - Piala Bos: +2 Max HP per piala (maks +12), +1 ATK saat >= 4 piala bos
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
	&"knight_greatsword",
	&"royal_greatsword",
	&"hunter_bow",
	&"wind_longbow",
	&"academy_staff",
	&"archmage_staff",
]

const ARMORY_ARMOR_ORDER: Array[StringName] = [
	&"cloth_tunic",
	&"leather_vest",
	&"iron_chainmail",
	&"stone_armor",
	&"knight_plate_armor",
	&"royal_guard_armor",
	&"ranger_archer_armor",
	&"shadow_archer_armor",
	&"academy_mage_robe",
	&"archmage_lumina_robe",
]


## Ringkasan Galeri Persenjataan & Zirah di Loteng Rumah Arka (T-28).
## Tidak mengubah jumlah ENTRIES (17) maupun compute_bonuses() R-04.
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

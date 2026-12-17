class_name ForgeRuneDatabase
extends RefCounted
## Sistem Ukiran Rune Kristal untuk Senjata & Zirah di Meja Tempa / Jurnal Kerajinan.
## Menyimpan rune per ID perlengkapan di GameStateStore.flags ("wpn_rune_<id>" / "arm_rune_<id>")
## sehingga otomatis tersimpan penuh di Save v4 tanpa mengubah skema save.
## Jika Bengkel Markas ("workshop") sudah dibangun, biaya Emas ukiran mendapat diskon -20%.
##
## Setiap rune adalah teknik tempa milik bengkel nyata Benua Lumina (Pak Besi di Desa Lumina,
## Perakit Lingga di Balai Pemburu, pandai besi & pengukir Kota Lumina, peramu Desa Rempah,
## Kuil Penjaga Cahaya, para penjaga Puncak Beku). Kolom "origin" & "lore" berisi teks
## tampilan langsung (Bahasa Indonesia, tanpa en-dash); lihat origin_text()/lore_text().

const WEAPON_RUNES: Array[Dictionary] = [
	{
		"id": &"rune_keen",
		"name_key": "rune_keen_name",
		"short_key": "rune_keen_short",
		"desc_key": "rune_keen_desc",
		"origin": "Bengkel Pak Besi, Desa Lumina",
		"lore": "Pola garis miring yang digurat Pak Besi di dekat pangkal bilah, lalu diisi serbuk bijih besi dan taring babi hutan yang dibakar. Rune ini tidak bersinar. Kekuatannya datang dari besi yang dikeraskan ulang dan sudut asahan yang tepat. Pak Besi menyebutnya rune orang jujur, karena hasilnya hanya sebaik tangan yang menempa.",
		"atk": 2,
		"mag": 0,
		"crit": 0.03,
		"gold": 60,
		"ingredients": {"ore": 2, "tusk": 1},
	},
	{
		"id": &"rune_arcane",
		"name_key": "rune_arcane_name",
		"short_key": "rune_arcane_short",
		"desc_key": "rune_arcane_desc",
		"origin": "Pengukir Distrik Akademi, Kota Lumina",
		"lore": "Ukiran garis lentera yang biasa dipahat pada tongkat murid Akademi Cahaya. Serbuk serpihan kristal dicampur jeli slime agar menempel di logam, lalu disegel lilin lebah. Pengukir Akademi seharusnya hanya memakai serpihan sisa yang sudah rontok, karena Rektor Seno melarang membeli kristal dari makelar pasar. Larangan itu tidak selalu dipatuhi.",
		"atk": 1,
		"mag": 3,
		"crit": 0.0,
		"gold": 75,
		"ingredients": {"shard": 2, "jelly": 1},
	},
	{
		"id": &"rune_gale",
		"name_key": "rune_gale_name",
		"short_key": "rune_gale_short",
		"desc_key": "rune_gale_desc",
		"origin": "Perakit Lingga, Balai Pemburu Tapak Senja",
		"lore": "Rancangan Perakit Lingga untuk busur dan bilah ringan para pemburu Balai. Kulit buruan direndam serbuk kristal lalu dililit di gagang, membuat ayunan dan tarikan tali terasa ringan seperti terbawa angin Padang. Lingga menyusun polanya dari catatan Lintang tentang cara elang menukik.",
		"atk": 2,
		"mag": 0,
		"max_mp": 0,
		"crit": 0.08,
		"gold": 85,
		"ingredients": {"shard": 2, "pelt": 2},
	},
	{
		"id": &"rune_ember",
		"name_key": "rune_ember_name",
		"short_key": "rune_ember_short",
		"desc_key": "rune_ember_desc",
		"origin": "Tungku bengkel Pak Besi, Desa Lumina",
		"lore": "Inti bara Slime Bara ditanam di alur kecil punggung bilah, lalu ditutup lelehan bijih besi. Pak Besi menemukannya tanpa sengaja ketika inti bara yang ia pakai menjaga panas tungku meleleh ke besi yang sedang ditempa. Pukulan ketiga yang mantap cukup untuk memercikkan sisa panasnya ke lawan.",
		"atk": 2,
		"mag": 1,
		"crit": 0.02,
		"gold": 70,
		"ingredients": {"ember_core": 1, "ore": 2},
		"combo_burn": true,
	},
	{
		"id": &"rune_starlight",
		"name_key": "rune_starlight_name",
		"short_key": "rune_starlight_short",
		"desc_key": "rune_starlight_desc",
		"origin": "Ruang tempa sihir Akademi Cahaya",
		"lore": "Rune paling rumit di katalog Akademi: tiga serpihan kristal disusun membentuk bintang, lalu direndam eter sampai pendarnya stabil, dan hanya boleh dibuat dengan izin tertulis Rektor Seno. Catatan lama Ordo Penjaga Cahaya memakai pola bintang yang sama pada tongkat penjaga segel, hal yang jarang diakui pengajar Akademi di depan murid.",
		"atk": 0,
		"mag": 4,
		"max_mp": 12,
		"crit": 0.02,
		"gold": 95,
		"ingredients": {"shard": 3, "ether": 2},
	},
]

const ARMOR_RUNES: Array[Dictionary] = [
	{
		"id": &"rune_bastion",
		"name_key": "rune_bastion_name",
		"short_key": "rune_bastion_short",
		"desc_key": "rune_bastion_desc",
		"origin": "Pola dinding Benteng Sendaru, ditiru pandai besi Kota Lumina",
		"lore": "Pola anyaman batu dari dinding Benteng Sendaru yang kini terbengkalai di celah tenggara. Pandai besi Kota Lumina menirunya dengan menempa lempeng bijih berlapis dan menjahitnya ke kulit buruan. Para veteran garnisun bilang benteng itu tidak pernah jebol dari depan, hanya ditinggalkan saat kas kerajaan tak sanggup lagi membayar penjaganya.",
		"def": 3,
		"max_hp": 8,
		"gold": 70,
		"ingredients": {"ore": 3, "pelt": 1},
	},
	{
		"id": &"rune_vitality",
		"name_key": "rune_vitality_name",
		"short_key": "rune_vitality_short",
		"desc_key": "rune_vitality_desc",
		"origin": "Peramu Desa Rempah, resep Nimas",
		"lore": "Racikan peramu Desa Rempah: madu hutan dan sejumput serbuk kristal dioleskan pada lapisan dalam zirah, lalu dikeringkan bersama serat akar. Nimas mengajarkan bahwa tubuh yang hangat dan cukup gizi lebih tahan luka daripada zirah tebal mana pun. Belakangan ia mengurangi takaran serbuk kristal, karena lumut lumen di kebunnya meredup setiap kali bongkahan di dekatnya dikeruk.",
		"def": 1,
		"max_hp": 20,
		"gold": 75,
		"ingredients": {"shard": 1, "honey": 2},
	},
	{
		"id": &"rune_ward",
		"name_key": "rune_ward_name",
		"short_key": "rune_ward_short",
		"desc_key": "rune_ward_desc",
		"origin": "Kuil Penjaga Cahaya, Danau Cermin",
		"lore": "Pola cermin berlapis yang diturunkan dari ukiran altar Kuil Penjaga Cahaya dan diajarkan para pendeta Danau Cermin. Lempeng bijih dipoles sampai bisa memantulkan wajah, lalu dilapisi jeli slime agar tidak berkarat. Pendeta Elian bilang rune ini bukan untuk menolak bahaya, melainkan pengingat bahwa yang kamu lindungi ada di belakangmu, bukan di depan.",
		"def": 2,
		"max_hp": 12,
		"gold": 65,
		"ingredients": {"ore": 2, "jelly": 2},
	},
	{
		"id": &"rune_hearth",
		"name_key": "rune_hearth_name",
		"short_key": "rune_hearth_short",
		"desc_key": "rune_hearth_desc",
		"origin": "Pondok Penjaga Nila, jalur Puncak Beku",
		"lore": "Gel Bara dijahit di antara dua lapis kulit buruan, cara para penjaga jalur Puncak Beku agar tidak membeku saat ronda malam. Penjaga Nila menolak menyebutnya rune, katanya ini cuma selimut yang dipaku ke zirah. Tapi belum ada pendaki pemakainya yang pulang dengan jari membiru.",
		"def": 2,
		"max_hp": 14,
		"gold": 65,
		"ingredients": {"ember_gel": 2, "pelt": 1},
		"immune_freeze": true,
	},
	{
		"id": &"rune_bulwark",
		"name_key": "rune_bulwark_name",
		"short_key": "rune_bulwark_short",
		"desc_key": "rune_bulwark_desc",
		"origin": "Perakit Lingga & Ksatria Damar, Balai Pemburu Tapak Senja",
		"lore": "Rancangan bersama Perakit Lingga dan Ksatria Damar 'Tembok Besi' untuk barisan depan Balai Pemburu. Empat lempeng bijih ditempa tumpang tindih dan dikunci taring keras di tiap sudut, sehingga zirah terasa kokoh tanpa banyak menambah beban. Damar bersikeras pemakainya harus sanggup menahan serbuan sambil tetap memberi ruang bagi rekan untuk mundur.",
		"def": 4,
		"max_hp": 22,
		"gold": 95,
		"ingredients": {"ore": 4, "tusk": 2},
	},
]

const ZERO_WPN_BONUS: Dictionary = {"atk": 0, "mag": 0, "max_mp": 0, "crit": 0.0}
const ZERO_ARM_BONUS: Dictionary = {"def": 0, "max_hp": 0, "max_mp": 0}


static func weapon_flag_key(weapon_id: StringName) -> String:
	return "wpn_rune_%s" % String(weapon_id)


static func armor_flag_key(armor_id: StringName) -> String:
	return "arm_rune_%s" % String(armor_id)


static func get_weapon_rune_spec(rune_id: StringName) -> Dictionary:
	for r: Dictionary in WEAPON_RUNES:
		if (r["id"] as StringName) == rune_id:
			return r
	return {}


static func get_armor_rune_spec(rune_id: StringName) -> Dictionary:
	for r: Dictionary in ARMOR_RUNES:
		if (r["id"] as StringName) == rune_id:
			return r
	return {}


## Mencari spesifikasi rune di kedua katalog (senjata lalu zirah).
static func get_any_rune_spec(rune_id: StringName) -> Dictionary:
	var spec: Dictionary = get_weapon_rune_spec(rune_id)
	if spec.is_empty():
		spec = get_armor_rune_spec(rune_id)
	return spec


## Bengkel/tradisi asal rune (mis. "Bengkel Pak Besi, Desa Lumina").
static func origin_text(rune_id: StringName) -> String:
	return str(get_any_rune_spec(rune_id).get("origin", ""))


## Kisah singkat cara rune ditempa, untuk keterangan Meja Tempa.
static func lore_text(rune_id: StringName) -> String:
	return str(get_any_rune_spec(rune_id).get("lore", ""))


static func get_weapon_rune_id(gs: GameStateStore, weapon_id: StringName) -> StringName:
	if gs == null or weapon_id == &"":
		return &""
	var raw: String = str(gs.flags.get(weapon_flag_key(weapon_id), ""))
	return StringName(raw) if not raw.is_empty() else &""


static func get_armor_rune_id(gs: GameStateStore, armor_id: StringName) -> StringName:
	if gs == null or armor_id == &"":
		return &""
	var raw: String = str(gs.flags.get(armor_flag_key(armor_id), ""))
	return StringName(raw) if not raw.is_empty() else &""


static func weapon_bonuses_for_id(gs: GameStateStore, weapon_id: StringName) -> Dictionary:
	var rid: StringName = get_weapon_rune_id(gs, weapon_id)
	if rid == &"":
		return ZERO_WPN_BONUS
	var spec: Dictionary = get_weapon_rune_spec(rid)
	if spec.is_empty():
		return ZERO_WPN_BONUS
	return {
		"atk": int(spec.get("atk", 0)),
		"mag": int(spec.get("mag", 0)),
		"max_mp": int(spec.get("max_mp", 0)),
		"crit": float(spec.get("crit", 0.0)),
	}


static func armor_bonuses_for_id(gs: GameStateStore, armor_id: StringName) -> Dictionary:
	var rid: StringName = get_armor_rune_id(gs, armor_id)
	if rid == &"":
		return ZERO_ARM_BONUS
	var spec: Dictionary = get_armor_rune_spec(rid)
	if spec.is_empty():
		return ZERO_ARM_BONUS
	return {
		"def": int(spec.get("def", 0)),
		"max_hp": int(spec.get("max_hp", 0)),
		"max_mp": int(spec.get("max_mp", 0)),
	}


static func equipped_weapon_bonuses(gs: GameStateStore) -> Dictionary:
	if gs == null or gs.equipped_weapon_id == &"":
		return ZERO_WPN_BONUS
	return weapon_bonuses_for_id(gs, gs.equipped_weapon_id)


static func equipped_armor_bonuses(gs: GameStateStore) -> Dictionary:
	if gs == null or gs.equipped_armor_id == &"":
		return ZERO_ARM_BONUS
	return armor_bonuses_for_id(gs, gs.equipped_armor_id)


static func equipped_rune_max_mp(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	return int(equipped_weapon_bonuses(gs)["max_mp"]) + int(equipped_armor_bonuses(gs)["max_mp"])


static func equipped_weapon_rune_id(gs: GameStateStore) -> StringName:
	if gs == null or gs.equipped_weapon_id == &"":
		return &""
	return get_weapon_rune_id(gs, gs.equipped_weapon_id)


static func equipped_armor_grants_freeze_immunity(gs: GameStateStore) -> bool:
	if gs == null or gs.equipped_armor_id == &"":
		return false
	var rid: StringName = get_armor_rune_id(gs, gs.equipped_armor_id)
	if rid == &"":
		return false
	var spec: Dictionary = get_armor_rune_spec(rid)
	return bool(spec.get("immune_freeze", false))


static func format_gear_name_with_rune(gs: GameStateStore, base_with_lv: String, gear_id: StringName, kind: String) -> String:
	if gs == null or gear_id == &"":
		return base_with_lv
	var rid: StringName = get_weapon_rune_id(gs, gear_id) if kind == "weapon" else get_armor_rune_id(gs, gear_id)
	if rid == &"":
		return base_with_lv
	var spec: Dictionary = get_weapon_rune_spec(rid) if kind == "weapon" else get_armor_rune_spec(rid)
	if spec.is_empty():
		return base_with_lv
	var short_lbl: String = TranslationServer.translate(str(spec["short_key"]))
	return "%s · %s" % [base_with_lv, short_lbl]


static func effective_gold_cost(gs: GameStateStore, spec: Dictionary) -> int:
	var base_g: int = int(spec.get("gold", 60))
	if gs != null and gs.has_homestead_upgrade(&"workshop"):
		return maxi(10, roundi(float(base_g) * 0.80))
	return base_g


static func can_inscribe(gs: GameStateStore, kind: String, gear_id: StringName, rune_id: StringName) -> bool:
	if gs == null or gear_id == &"" or rune_id == &"":
		return false
	var spec: Dictionary = get_weapon_rune_spec(rune_id) if kind == "weapon" else get_armor_rune_spec(rune_id)
	if spec.is_empty():
		return false
	var cur_rid: StringName = get_weapon_rune_id(gs, gear_id) if kind == "weapon" else get_armor_rune_id(gs, gear_id)
	if cur_rid == rune_id:
		return false
	if gs.gold < effective_gold_cost(gs, spec):
		return false
	var need: Dictionary = spec.get("ingredients", {}) as Dictionary
	for ik: Variant in need.keys():
		var iid: StringName = StringName(str(ik))
		if InventoryLogic.count_item(gs.inventory, iid) < int(need[ik]):
			return false
	return true


static func format_rune_cost(gs: GameStateStore, spec: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	var g: int = effective_gold_cost(gs, spec)
	parts.append("%dG" % g)
	var need: Dictionary = spec.get("ingredients", {}) as Dictionary
	for ik: Variant in need.keys():
		var iid: StringName = StringName(str(ik))
		var have: int = InventoryLogic.count_item(gs.inventory, iid) if gs != null else 0
		parts.append("%s %d/%d" % [ItemDatabase.display_name(iid), have, int(need[ik])])
	return " · ".join(parts)


static func inscribe_rune(gs: GameStateStore, kind: String, gear_id: StringName, rune_id: StringName) -> bool:
	if not can_inscribe(gs, kind, gear_id, rune_id):
		return false
	var spec: Dictionary = get_weapon_rune_spec(rune_id) if kind == "weapon" else get_armor_rune_spec(rune_id)
	var g_cost: int = effective_gold_cost(gs, spec)
	var prev_hp_bonus: int = int(equipped_armor_bonuses(gs)["max_hp"])
	var prev_mp_bonus: int = equipped_rune_max_mp(gs)
	var need: Dictionary = spec.get("ingredients", {}) as Dictionary
	for ik: Variant in need.keys():
		var iid: StringName = StringName(str(ik))
		if not InventoryLogic.remove_item(gs.inventory, iid, int(need[ik])):
			return false
	gs.gold -= g_cost
	if kind == "weapon":
		gs.flags[weapon_flag_key(gear_id)] = String(rune_id)
	else:
		gs.flags[armor_flag_key(gear_id)] = String(rune_id)
	gs.craft_count += 1
	if kind == "armor" and gear_id == gs.equipped_armor_id:
		var new_hp_bonus: int = int(equipped_armor_bonuses(gs)["max_hp"])
		var diff_hp: int = new_hp_bonus - prev_hp_bonus
		if diff_hp > 0:
			gs.hp = mini(gs.total_max_hp(), gs.hp + diff_hp)
		else:
			gs.hp = mini(gs.total_max_hp(), gs.hp)
		if equipped_armor_grants_freeze_immunity(gs) and gs.has_status(&"freeze"):
			gs.clear_status(&"freeze")
	var is_equipped_target: bool = (kind == "weapon" and gear_id == gs.equipped_weapon_id) or (kind == "armor" and gear_id == gs.equipped_armor_id)
	if is_equipped_target:
		var new_mp_bonus: int = equipped_rune_max_mp(gs)
		var diff_mp: int = new_mp_bonus - prev_mp_bonus
		if diff_mp > 0:
			gs.mp = mini(gs.total_max_mp(), gs.mp + diff_mp)
		else:
			gs.mp = mini(gs.total_max_mp(), gs.mp)
	if EventsBus.ref != null:
		EventsBus.ref.inventory_changed.emit()
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.quest_updated.emit()
	return true

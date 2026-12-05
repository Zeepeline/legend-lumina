extends SceneTree
## Audit Keseimbangan Ekonomi, Cakupan Material, Kurva Senjata, & Simulasi 6 Bos Bab 1–6 (T-30).
## Jalankan: /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/audit_balance.gd

const WEAPON_ORDER: Array[StringName] = [
	&"starter_sword",
	&"iron_sword",
	&"iron_spear",
	&"steel_sword",
	&"battle_axe",
	&"crystal_sword",
]

const BOSS_SCENARIOS: Array[Dictionary] = [
	{"id": &"squeen", "bab": "Bab 1-2", "lv": 3, "wpn": &"starter_sword", "wpn_lv": 0, "arm": &"cloth_tunic", "arm_lv": 0},
	{"id": &"slaver_captain", "bab": "Bab 3", "lv": 5, "wpn": &"iron_spear", "wpn_lv": 1, "arm": &"leather_vest", "arm_lv": 1},
	{"id": &"golemk", "bab": "Bab 3-4", "lv": 7, "wpn": &"steel_sword", "wpn_lv": 1, "arm": &"iron_chainmail", "arm_lv": 1},
	{"id": &"samurai", "bab": "Bab 4", "lv": 8, "wpn": &"steel_sword", "wpn_lv": 2, "arm": &"iron_chainmail", "arm_lv": 2},
	{"id": &"witch", "bab": "Bab 5", "lv": 10, "wpn": &"battle_axe", "wpn_lv": 2, "arm": &"stone_armor", "arm_lv": 1},
	{"id": &"kryos", "bab": "Bab 6", "lv": 12, "wpn": &"crystal_sword", "wpn_lv": 3, "arm": &"stone_armor", "arm_lv": 3},
]

const GATHERED_SOURCES: Dictionary = {
	&"fish": "FishingSpot (Danau/Sungai/Desa/Rawa)",
	&"bread_mila": "Toko Desa Lumina",
	&"potion": "Toko + Drop + Craft",
	&"ember_gel": "Drop Slime Bara (28%) + Barter Kafilah Jalan Raya",
	&"ember_core": "Drop Langka Slime Bara (8%)",
}

var _ran: bool = false


func _load_res(path: String) -> Resource:
	return ResourceLoader.load(path)


func _load_all_enemies() -> Dictionary:
	var out: Dictionary = {}
	var dir: DirAccess = DirAccess.open("res://data/enemies")
	if dir == null:
		return out
	for fname: String in dir.get_files():
		var clean: String = fname.trim_suffix(".remap")
		if not clean.ends_with(".tres"):
			continue
		var ed: EnemyData = _load_res("res://data/enemies/%s" % clean) as EnemyData
		if ed != null:
			out[ed.id] = ed
	return out


func _expected_weapon_hit(player_atk: int, wpn: WeaponData, wpn_lv: int, enemy_def: int) -> float:
	var tot_atk: int = player_atk + wpn.damage_bonus + CraftLogic.weapon_upgrade_atk(wpn_lv)
	var avg_combo: float = (CombatMath.COMBO_MULT[0] + CombatMath.COMBO_MULT[1] + CombatMath.COMBO_MULT[2]) / 3.0
	var raw: float = maxf(1.0, float(tot_atk) * wpn.damage_mult * avg_combo - float(enemy_def) * 0.5)
	var crit: float = clampf(wpn.crit_chance + CraftLogic.weapon_upgrade_crit(wpn_lv), 0.0, 1.0)
	return raw * (1.0 + 0.5 * crit)


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	var issues: Array[String] = []
	var enemies: Dictionary = _load_all_enemies()

	print_rich("[b]=== AUDIT KESEIMBANGAN LEGENDA LUMINA (T-30) ===[/b]")

	# 1. Cakupan sumber 100% material
	var required_mats: Dictionary = {}
	for r: Dictionary in CraftLogic.RECIPES:
		var need: Dictionary = r.get("ingredients", {}) as Dictionary
		for k: Variant in need.keys():
			required_mats[StringName(str(k))] = true
	for kind: String in ["weapon", "armor"]:
		for lv_i: int in CraftLogic.MAX_FORGE_LEVEL:
			var fcost: Dictionary = CraftLogic.forge_upgrade_cost(kind, lv_i)
			var fneed: Dictionary = fcost.get("ingredients", {}) as Dictionary
			for k: Variant in fneed.keys():
				required_mats[StringName(str(k))] = true
	for upg: Dictionary in HomesteadDatabase.UPGRADES:
		var uneed: Dictionary = upg.get("ingredients", {}) as Dictionary
		for k: Variant in uneed.keys():
			required_mats[StringName(str(k))] = true
	for meal: Dictionary in CookingDatabase.MEALS:
		var mneed: Dictionary = meal.get("ingredients", {}) as Dictionary
		for k: Variant in mneed.keys():
			required_mats[StringName(str(k))] = true
	for r_w: Dictionary in ForgeRuneDatabase.WEAPON_RUNES:
		var rwneed: Dictionary = r_w.get("ingredients", {}) as Dictionary
		for k: Variant in rwneed.keys():
			required_mats[StringName(str(k))] = true
	for r_a: Dictionary in ForgeRuneDatabase.ARMOR_RUNES:
		var raneed: Dictionary = r_a.get("ingredients", {}) as Dictionary
		for k: Variant in raneed.keys():
			required_mats[StringName(str(k))] = true

	var drop_sources: Dictionary = {}
	for eid: Variant in enemies.keys():
		var ed: EnemyData = enemies[eid] as EnemyData
		if ed.drop_chance <= 0.0 or ed.drop_item_id == &"":
			issues.append("Musuh '%s' tidak punya drop aktif (drop_chance=%.2f)" % [String(ed.id), ed.drop_chance])
		else:
			if not drop_sources.has(ed.drop_item_id):
				drop_sources[ed.drop_item_id] = PackedStringArray()
			var arr: PackedStringArray = drop_sources[ed.drop_item_id] as PackedStringArray
			arr.append("%s(%.0f%%)" % [String(ed.id), ed.drop_chance * 100.0])
			drop_sources[ed.drop_item_id] = arr

	print_rich("\n[b]1. Cakupan Sumber Material[/b]")
	for mid_v: Variant in required_mats.keys():
		var mid: StringName = mid_v as StringName
		var srcs: PackedStringArray = drop_sources.get(mid, PackedStringArray()) as PackedStringArray
		var extra: String = str(GATHERED_SOURCES.get(mid, ""))
		if srcs.is_empty() and extra.is_empty():
			issues.append("SOFTLOCK: Material '%s' tidak memiliki sumber drop/toko/aktivitas!" % String(mid))
		var src_str: String = ", ".join(srcs)
		if not extra.is_empty():
			src_str = extra if src_str.is_empty() else "%s + %s" % [src_str, extra]
		print_rich("  - %-12s : %s" % [String(mid), src_str])

	# 2. Audit Ekonomi Resep Consumable
	print_rich("\n[b]2. Ekonomi Resep Consumable[/b]")
	for r: Dictionary in CraftLogic.RECIPES:
		var res_id: StringName = r["result_id"] as StringName
		var it: ItemData = ItemDatabase.get_item(res_id)
		if it == null:
			continue
		var need: Dictionary = r.get("ingredients", {}) as Dictionary
		var mat_sell: int = 0
		var mat_buy_known: int = 0
		var all_buyable: bool = true
		for k: Variant in need.keys():
			var iid: StringName = StringName(str(k))
			var qty: int = int(need[k])
			mat_sell += ItemDatabase.sell_price(iid) * qty
			var bp: int = ItemDatabase.buy_price(iid)
			if bp > 0:
				mat_buy_known += bp * qty
			else:
				all_buyable = false
		print_rich("  - %-14s beli=%2dG jual=%2dG | jual_bahan=%2dG | efek=%dHP/%dMP" % [
			String(res_id), it.price, it.sell_price, mat_sell, it.heal_amount, it.mp_amount
		])
		if it.price > 0 and it.price < mat_sell:
			issues.append("Resep '%s' rugi total: beli %dG < nilai jual bahan %dG" % [String(res_id), it.price, mat_sell])
		if all_buyable and it.sell_price > mat_buy_known:
			issues.append("Exploit emas pada '%s': jual %dG > beli semua bahan %dG" % [String(res_id), it.sell_price, mat_buy_known])

	var pot: ItemData = ItemDatabase.get_item(&"potion")
	var bread: ItemData = ItemDatabase.get_item(&"bread_mila")
	var honey: ItemData = ItemDatabase.get_item(&"honey")
	var ether: ItemData = ItemDatabase.get_item(&"ether")
	var hipot: ItemData = ItemDatabase.get_item(&"hi_potion")
	var fish: ItemData = ItemDatabase.get_item(&"fish")
	var gfish: ItemData = ItemDatabase.get_item(&"grilled_fish")
	if bread.heal_amount < pot.heal_amount:
		issues.append("bread_mila (%d HP) lebih lemah dari potion (%d HP)" % [bread.heal_amount, pot.heal_amount])
	if ether.mp_amount <= honey.mp_amount:
		issues.append("ether (%d MP) tidak unggul atas honey (%d MP)" % [ether.mp_amount, honey.mp_amount])
	if gfish.heal_amount <= fish.heal_amount + honey.heal_amount or gfish.mp_amount <= honey.mp_amount:
		issues.append("grilled_fish tidak unggul atas fish + honey mentah")
	if hipot.heal_amount <= pot.heal_amount * 2 + honey.heal_amount:
		issues.append("hi_potion (%d HP) tidak unggul atas 2 potion + 1 honey" % hipot.heal_amount)

	# 3. Audit Kurva 6 Senjata
	print_rich("\n[b]3. Kurva DPS & Efisiensi 6 Senjata (Lv5 base_atk=18 vs DEF=6)[/b]")
	var prev_dps: float = 0.0
	var prev_price: int = -1
	var max_hit: float = 0.0
	var max_hit_id: StringName = &""
	for wid: StringName in WEAPON_ORDER:
		var wpn: WeaponData = ItemDatabase.get_weapon(wid)
		var avg_hit: float = _expected_weapon_hit(18, wpn, 0, 6)
		var dps: float = avg_hit / maxf(0.05, wpn.cooldown)
		var d_sta: float = avg_hit / maxf(1.0, wpn.stamina_cost)
		var dps3: float = _expected_weapon_hit(18, wpn, 3, 6) / maxf(0.05, wpn.cooldown)
		print_rich("  - %-15s %3dG | Hit=%5.1f | DPS=%6.1f (+3: %6.1f) | Dmg/Sta=%5.2f | Reach=%.0f" % [
			String(wid), wpn.price, avg_hit, dps, dps3, d_sta, wpn.hitbox_reach
		])
		if wpn.price < prev_price:
			issues.append("Harga senjata tidak monotonik pada '%s'" % String(wid))
		if dps <= prev_dps:
			issues.append("DPS senjata '%s' (%.1f) <= tier sebelumnya (%.1f)" % [String(wid), dps, prev_dps])
		prev_dps = dps
		prev_price = wpn.price
		if avg_hit > max_hit:
			max_hit = avg_hit
			max_hit_id = wid
	if max_hit_id != &"battle_axe":
		issues.append("Identitas battle_axe hilang: avg single hit tertinggi dipegang '%s'" % String(max_hit_id))

	# 4. Audit Kurva 6 Bos Bab 1-6 & Batas Mob Puncak
	print_rich("\n[b]4. Kurva 6 Bos Bab 1–6 (Normal & Santai)[/b]")
	var prev_hp: int = 0
	var prev_atk: int = 0
	var prev_def: int = 0
	var prev_exp: int = 0
	for sc: Dictionary in BOSS_SCENARIOS:
		var bid: StringName = sc["id"] as StringName
		var ed: EnemyData = enemies.get(bid, null) as EnemyData
		if ed == null:
			issues.append("Bos '%s' tidak ditemukan" % String(bid))
			continue
		var lv: int = int(sc["lv"])
		var wpn: WeaponData = ItemDatabase.get_weapon(sc["wpn"] as StringName)
		var arm: ArmorData = ItemDatabase.get_armor(sc["arm"] as StringName)
		var wlv: int = int(sc["wpn_lv"])
		var alv: int = int(sc["arm_lv"])
		# Stat dasar pemain di level `lv` (tanpa mengasumsikan semua stat point dihabiskan ekstrem)
		var p_hp: int = 100 + (lv - 1) * 12 + arm.max_hp_bonus + CraftLogic.armor_upgrade_hp(alv)
		var p_atk: int = 10 + (lv - 1) * 2 + (lv - 1)
		var p_def: int = 4 + (lv - 1) + arm.defense_bonus + CraftLogic.armor_upgrade_def(alv)
		var avg_p_hit: float = _expected_weapon_hit(p_atk, wpn, wlv, ed.defense)
		var hits_to_kill: float = float(ed.max_hp) / maxf(1.0, avg_p_hit)
		var est_ttk: float = hits_to_kill * (wpn.cooldown + 0.55)
		var e_dmg_norm: float = maxf(1.0, float(ed.attack) - float(p_def) * 0.5)
		var e_dmg_relax: float = maxf(1.0, e_dmg_norm * CombatMath.RELAXED_DAMAGE_MULT)
		var htd_norm: float = float(p_hp) / e_dmg_norm
		var htd_relax: float = float(p_hp) / e_dmg_relax
		print_rich("  - %-15s (%-7s Lv%2d) | HP=%3d ATK=%2d DEF=%2d EXP=%3d | HTK=%4.1f (~%4.1fs) | HTD=%.1f (Santai %.1f)" % [
			String(bid), str(sc["bab"]), lv, ed.max_hp, ed.attack, ed.defense, ed.exp_reward, hits_to_kill, est_ttk, htd_norm, htd_relax
		])
		if ed.max_hp <= prev_hp:
			issues.append("HP bos '%s' (%d) tidak naik dari sebelumnya (%d)" % [String(bid), ed.max_hp, prev_hp])
		if ed.attack <= prev_atk:
			issues.append("ATK bos '%s' (%d) tidak naik dari sebelumnya (%d)" % [String(bid), ed.attack, prev_atk])
		if ed.defense < prev_def:
			issues.append("DEF bos '%s' (%d) turun dari sebelumnya (%d)" % [String(bid), ed.defense, prev_def])
		if ed.exp_reward <= prev_exp:
			issues.append("EXP bos '%s' (%d) tidak naik dari sebelumnya (%d)" % [String(bid), ed.exp_reward, prev_exp])
		if htd_norm < 5.0:
			issues.append("Bos '%s' terlalu mematikan di Normal (HTD=%.1f < 5.0)" % [String(bid), htd_norm])
		if hits_to_kill < 5.0 or hits_to_kill > 26.0:
			issues.append("Bos '%s' durasi pukul di luar pita ideal (HTK=%.1f)" % [String(bid), hits_to_kill])
		prev_hp = ed.max_hp
		prev_atk = ed.attack
		prev_def = ed.defense
		prev_exp = ed.exp_reward

	var witch: EnemyData = enemies.get(&"witch", null) as EnemyData
	if witch != null:
		for eid2: Variant in enemies.keys():
			var ed2: EnemyData = enemies[eid2] as EnemyData
			if ed2.is_boss:
				continue
			if ed2.attack >= witch.attack or ed2.defense > witch.defense:
				issues.append("Mob non-bos '%s' (ATK=%d DEF=%d) menyamai/melampaui bos Bab 5 witch (ATK=%d DEF=%d)" % [
					String(ed2.id), ed2.attack, ed2.defense, witch.attack, witch.defense
				])

	print_rich("\n[b]Ringkasan Audit: %d temuan anomali[/b]" % issues.size())
	for msg: String in issues:
		print_rich("[color=red]  ! %s[/color]" % msg)
	quit(0 if issues.is_empty() else 1)
	return true

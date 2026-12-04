extends SceneTree
## Suite tes regresi keseimbangan ekonomi, drop material, senjata, & kurva 7 bos Bab 1–6 (T-30).

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL: %s[/color]" % msg)


func _load_res(path: String) -> Resource:
	return ResourceLoader.load(path)


func _expected_dps(base_atk: int, wpn: WeaponData, enemy_def: int) -> float:
	var tot_atk: int = base_atk + wpn.damage_bonus
	var avg_combo: float = (CombatMath.COMBO_MULT[0] + CombatMath.COMBO_MULT[1] + CombatMath.COMBO_MULT[2]) / 3.0
	var raw: float = maxf(1.0, float(tot_atk) * wpn.damage_mult * avg_combo - float(enemy_def) * 0.5)
	var avg_hit: float = raw * (1.0 + 0.5 * wpn.crit_chance)
	return avg_hit / maxf(0.05, wpn.cooldown)


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true

	var enemies: Dictionary = {}
	var dir: DirAccess = DirAccess.open("res://data/enemies")
	_assert(dir != null, "Folder data/enemies tersedia")
	if dir != null:
		for fname: String in dir.get_files():
			var clean: String = fname.trim_suffix(".remap")
			if clean.ends_with(".tres"):
				var ed: EnemyData = _load_res("res://data/enemies/%s" % clean) as EnemyData
				if ed != null:
					enemies[ed.id] = ed
	_assert(enemies.size() == 23, "Seluruh 23 EnemyData termuat (%d)" % enemies.size())

	# 1. Anti-softlock: seluruh material resep, tempa, markas, & masak punya sumber nyata
	var dropped_mats: Dictionary = {}
	for eid: Variant in enemies.keys():
		var ed: EnemyData = enemies[eid] as EnemyData
		_assert(ed.drop_chance > 0.0 and ed.drop_item_id != &"", "Musuh %s punya drop aktif" % String(ed.id))
		dropped_mats[ed.drop_item_id] = true
	for mat_id: StringName in [&"jelly", &"honey", &"pelt", &"tusk", &"ore", &"shard"]:
		_assert(dropped_mats.has(mat_id), "Material '%s' memiliki sumber drop musuh aktif" % String(mat_id))
	var bat: EnemyData = enemies.get(&"bat", null) as EnemyData
	var snake: EnemyData = enemies.get(&"snake", null) as EnemyData
	var bee: EnemyData = enemies.get(&"bee", null) as EnemyData
	_assert(bat != null and bat.drop_item_id == &"pelt" and bat.drop_chance >= 0.30, "bat drop pelt >= 30%")
	_assert(snake != null and snake.drop_item_id == &"pelt" and snake.drop_chance >= 0.35, "snake drop pelt >= 35%")
	_assert(bee != null and bee.drop_item_id == &"honey" and bee.drop_chance >= 0.40, "bee drop honey >= 40%")

	# 2. Ekonomi consumable & anti-exploit kerajinan
	var pot: ItemData = ItemDatabase.get_item(&"potion")
	var bread: ItemData = ItemDatabase.get_item(&"bread_mila")
	var honey: ItemData = ItemDatabase.get_item(&"honey")
	var ether: ItemData = ItemDatabase.get_item(&"ether")
	var hipot: ItemData = ItemDatabase.get_item(&"hi_potion")
	var fish: ItemData = ItemDatabase.get_item(&"fish")
	var gfish: ItemData = ItemDatabase.get_item(&"grilled_fish")
	var pelt: ItemData = ItemDatabase.get_item(&"pelt")
	_assert(pelt != null and pelt.price > 0 and pelt.sell_price > 0, "pelt memiliki harga beli & jual > 0")
	_assert(bread.heal_amount >= pot.heal_amount and bread.price <= pot.price, "bread_mila bernilai >= potion")
	_assert(ether.mp_amount > honey.mp_amount, "ether memulihkan MP lebih besar dari honey")
	_assert(gfish.heal_amount > fish.heal_amount + honey.heal_amount and gfish.mp_amount > honey.mp_amount,
		"grilled_fish unggul HP & MP atas fish + honey mentah")
	_assert(gfish.sell_price > fish.sell_price + honey.sell_price and gfish.sell_price < fish.price + honey.price,
		"grilled_fish untung dari tangkapan tapi bebas infinite gold exploit")
	_assert(hipot.heal_amount > pot.heal_amount * 2 + honey.heal_amount, "hi_potion unggul HP atas bahannya")

	var r_hipot: Dictionary = CraftLogic.get_recipe(&"hi_potion")
	var r_ether: Dictionary = CraftLogic.get_recipe(&"ether")
	var r_spear: Dictionary = CraftLogic.get_recipe(&"iron_spear")
	_assert(int((r_hipot["ingredients"] as Dictionary).get("honey", 0)) == 1, "Resep hi_potion hanya butuh 1 honey")
	_assert(not (r_ether["ingredients"] as Dictionary).has("honey"), "Resep ether tidak membakar honey")
	_assert(int((r_spear["ingredients"] as Dictionary).get("ore", 0)) == 3, "Resep iron_spear seimbang (3 ore)")

	for r: Dictionary in CraftLogic.RECIPES:
		var res_id: StringName = r["result_id"] as StringName
		var it: ItemData = ItemDatabase.get_item(res_id)
		if it == null:
			continue
		var need: Dictionary = r.get("ingredients", {}) as Dictionary
		var mat_sell: int = 0
		var mat_buy: int = 0
		var all_buy: bool = true
		for k: Variant in need.keys():
			var iid: StringName = StringName(str(k))
			var q: int = int(need[k])
			mat_sell += ItemDatabase.sell_price(iid) * q
			var bp: int = ItemDatabase.buy_price(iid)
			if bp > 0:
				mat_buy += bp * q
			else:
				all_buy = false
		_assert(it.price >= mat_sell, "Resep %s tidak rugi dibanding jual bahan" % String(res_id))
		if all_buy:
			_assert(it.sell_price <= mat_buy, "Resep %s bebas exploit beli-craft-jual" % String(res_id))

	# 3. Kurva DPS & identitas 6 senjata
	var w_order: Array[StringName] = [
		&"starter_sword", &"iron_sword", &"iron_spear",
		&"steel_sword", &"battle_axe", &"crystal_sword",
	]
	var prev_dps: float = 0.0
	var prev_price: int = -1
	for wid: StringName in w_order:
		var wpn: WeaponData = ItemDatabase.get_weapon(wid)
		var dps: float = _expected_dps(18, wpn, 6)
		_assert(wpn.price >= prev_price, "Harga senjata %s monotonik" % String(wid))
		_assert(dps > prev_dps, "DPS senjata %s (%.1f) > tier sebelumnya (%.1f)" % [String(wid), dps, prev_dps])
		prev_dps = dps
		prev_price = wpn.price
	var axe: WeaponData = ItemDatabase.get_weapon(&"battle_axe")
	var steel: WeaponData = ItemDatabase.get_weapon(&"steel_sword")
	var spear: WeaponData = ItemDatabase.get_weapon(&"iron_spear")
	_assert(axe.damage_bonus * axe.damage_mult > steel.damage_bonus * steel.damage_mult, "battle_axe unggul burst per hit atas steel_sword")
	_assert(spear.hitbox_reach >= 26.0, "iron_spear mempertahankan jangkauan panjang")

	# 4. Kurva monotonik 7 bos Bab 1-6 & batas mob puncak
	var bosses: Array[StringName] = [&"squeen", &"gsnake", &"slaver_captain", &"golemk", &"samurai", &"witch", &"kryos"]
	var p_hp: int = 0
	var p_atk: int = 0
	var p_def: int = 0
	var p_exp: int = 0
	for bid: StringName in bosses:
		var ed: EnemyData = enemies.get(bid, null) as EnemyData
		_assert(ed != null and ed.is_boss, "Bos %s valid" % String(bid))
		if ed == null:
			continue
		_assert(ed.max_hp > p_hp, "Bos %s HP (%d) > sebelumnya (%d)" % [String(bid), ed.max_hp, p_hp])
		_assert(ed.attack > p_atk, "Bos %s ATK (%d) > sebelumnya (%d)" % [String(bid), ed.attack, p_atk])
		_assert(ed.defense >= p_def, "Bos %s DEF (%d) >= sebelumnya (%d)" % [String(bid), ed.defense, p_def])
		_assert(ed.exp_reward > p_exp, "Bos %s EXP (%d) > sebelumnya (%d)" % [String(bid), ed.exp_reward, p_exp])
		p_hp = ed.max_hp
		p_atk = ed.attack
		p_def = ed.defense
		p_exp = ed.exp_reward

	var witch: EnemyData = enemies.get(&"witch", null) as EnemyData
	var golemi: EnemyData = enemies.get(&"golemi", null) as EnemyData
	var salam: EnemyData = enemies.get(&"salam", null) as EnemyData
	var cap: EnemyData = enemies.get(&"slaver_captain", null) as EnemyData
	_assert(golemi.attack < witch.attack and golemi.defense <= witch.defense, "golemi tidak melampaui bos Bab 5 witch")
	_assert(salam.attack < (enemies[&"golemk"] as EnemyData).attack, "salam tidak menyamai bos Raja Golem")
	_assert(cap.drop_item_id == &"hi_potion", "slaver_captain drop hi_potion bernilai (bukan 1 ore)")

	print_rich("[b]Balance & Economy Test: %d passed, %d failed[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true

class_name CharmDatabase
extends RefCounted
## Katalog 6 Jimat / Aksesori Tempur Benua Lumina.
## Memberikan bonus pasif nyata (regen stamina, kecepatan gerak, diskon MP, ketahanan status,
## atau tambahan stat) saat dipasang pada slot Jimat di Menu Tas.

const CHARMS: Array[Dictionary] = [
	{
		"id": &"mila_ribbon",
		"name_key": "charm_mila_ribbon_name",
		"desc_key": "charm_mila_ribbon_desc",
		"price": 45,
		"sell_price": 20,
		"max_hp": 15,
		"max_mp": 0,
		"atk": 0,
		"def": 1,
		"mag": 0,
		"crit_bonus": 0.0,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.25,
		"mp_discount": 0,
		"status_dur_mult": 1.0,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "bread_mila",
	},
	{
		"id": &"wind_ring",
		"name_key": "charm_wind_ring_name",
		"desc_key": "charm_wind_ring_desc",
		"price": 95,
		"sell_price": 45,
		"max_hp": 0,
		"max_mp": 0,
		"atk": 1,
		"def": 0,
		"mag": 0,
		"crit_bonus": 0.06,
		"speed_mult": 1.12,
		"stamina_regen_mult": 1.10,
		"mp_discount": 0,
		"status_dur_mult": 1.0,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "pelt",
	},
	{
		"id": &"garrison_crest",
		"name_key": "charm_garrison_crest_name",
		"desc_key": "charm_garrison_crest_desc",
		"price": 110,
		"sell_price": 50,
		"max_hp": 10,
		"max_mp": 0,
		"atk": 2,
		"def": 3,
		"mag": 0,
		"crit_bonus": 0.0,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.0,
		"mp_discount": 0,
		"status_dur_mult": 0.70,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "ore",
	},
	{
		"id": &"lumina_talisman",
		"name_key": "charm_lumina_talisman_name",
		"desc_key": "charm_lumina_talisman_desc",
		"price": 140,
		"sell_price": 65,
		"max_hp": 0,
		"max_mp": 12,
		"atk": 0,
		"def": 0,
		"mag": 4,
		"crit_bonus": 0.03,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.0,
		"mp_discount": 1,
		"status_dur_mult": 1.0,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "shard",
	},
	{
		"id": &"swamp_amulet",
		"name_key": "charm_swamp_amulet_name",
		"desc_key": "charm_swamp_amulet_desc",
		"price": 85,
		"sell_price": 40,
		"max_hp": 10,
		"max_mp": 0,
		"atk": 0,
		"def": 2,
		"mag": 1,
		"crit_bonus": 0.0,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.0,
		"mp_discount": 0,
		"status_dur_mult": 0.85,
		"immune_poison": true,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "honey",
	},
	{
		"id": &"frost_brooch",
		"name_key": "charm_frost_brooch_name",
		"desc_key": "charm_frost_brooch_desc",
		"price": 150,
		"sell_price": 70,
		"max_hp": 20,
		"max_mp": 0,
		"atk": 3,
		"def": 2,
		"mag": 0,
		"crit_bonus": 0.04,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.0,
		"mp_discount": 0,
		"status_dur_mult": 0.85,
		"immune_poison": false,
		"immune_freeze": true,
		"immune_burn": true,
		"icon_hint": "ether",
	},
]

const BOSS_REWARD_CHARMS: Dictionary = {
	"boss_slaver_captain": &"garrison_crest",
	"boss_golemk": &"lumina_talisman",
	"boss_witch": &"swamp_amulet",
	"boss_kryos": &"frost_brooch",
}


static func get_charm(id: StringName) -> Dictionary:
	for c: Dictionary in CHARMS:
		if (c["id"] as StringName) == id:
			return c
	return {}


static func has_charm(id: StringName) -> bool:
	return not get_charm(id).is_empty()


static func empty_bonuses() -> Dictionary:
	return {
		"max_hp": 0,
		"max_mp": 0,
		"atk": 0,
		"def": 0,
		"mag": 0,
		"crit_bonus": 0.0,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.0,
		"mp_discount": 0,
		"status_dur_mult": 1.0,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
	}


static func bonuses_for(charm_id: StringName) -> Dictionary:
	var c: Dictionary = get_charm(charm_id)
	if c.is_empty():
		return empty_bonuses()
	return {
		"max_hp": int(c.get("max_hp", 0)),
		"max_mp": int(c.get("max_mp", 0)),
		"atk": int(c.get("atk", 0)),
		"def": int(c.get("def", 0)),
		"mag": int(c.get("mag", 0)),
		"crit_bonus": float(c.get("crit_bonus", 0.0)),
		"speed_mult": float(c.get("speed_mult", 1.0)),
		"stamina_regen_mult": float(c.get("stamina_regen_mult", 1.0)),
		"mp_discount": int(c.get("mp_discount", 0)),
		"status_dur_mult": float(c.get("status_dur_mult", 1.0)),
		"immune_poison": bool(c.get("immune_poison", false)),
		"immune_freeze": bool(c.get("immune_freeze", false)),
		"immune_burn": bool(c.get("immune_burn", false)),
	}


static func summary_text(charm_id: StringName) -> String:
	var b: Dictionary = bonuses_for(charm_id)
	var parts: PackedStringArray = PackedStringArray()
	if int(b["max_hp"]) > 0:
		parts.append("+%d HP" % int(b["max_hp"]))
	if int(b["max_mp"]) > 0:
		parts.append("+%d MP" % int(b["max_mp"]))
	if int(b["atk"]) > 0:
		parts.append("+%d ATK" % int(b["atk"]))
	if int(b["def"]) > 0:
		parts.append("+%d DEF" % int(b["def"]))
	if int(b["mag"]) > 0:
		parts.append("+%d MAG" % int(b["mag"]))
	if float(b["crit_bonus"]) > 0.001:
		parts.append("+%d%% Kritis" % roundi(float(b["crit_bonus"]) * 100.0))
	if float(b["speed_mult"]) > 1.001:
		parts.append("+%d%% Lari" % roundi((float(b["speed_mult"]) - 1.0) * 100.0))
	if float(b["stamina_regen_mult"]) > 1.001:
		parts.append("+%d%% Stamina" % roundi((float(b["stamina_regen_mult"]) - 1.0) * 100.0))
	if int(b["mp_discount"]) > 0:
		parts.append("-%d MP Jurus" % int(b["mp_discount"]))
	if float(b["status_dur_mult"]) < 0.99:
		parts.append("-%d%% Durasi Status" % roundi((1.0 - float(b["status_dur_mult"])) * 100.0))
	if bool(b["immune_poison"]):
		parts.append("Kebal Racun")
	if bool(b["immune_freeze"]):
		parts.append("Kebal Beku")
	if bool(b["immune_burn"]):
		parts.append("Kebal Bakar")
	return " · ".join(parts)

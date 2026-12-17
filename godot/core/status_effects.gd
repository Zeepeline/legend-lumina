class_name StatusEffects
extends RefCounted
## Definisi & logika murni Efek Status Tempur Benua Lumina:
## - poison (Racun): DoT berkala dari Rawa Senja / jamur racun / Morgath / jurus Awan Racun.
## - freeze (Beku): Memperlambat kecepatan gerak -35% dari Puncak Beku / Kryos / jurus Ledakan Es.
## - burn (Terbakar): DoT api cepat dari Wisp / jurus Bola Api.

const STATUS_SPECS: Dictionary = {
	&"poison": {
		"id": &"poison",
		"name_key": "status_poison_name",
		"short_label": "RACUN",
		"default_dur": 6.0,
		"tick_interval": 1.5,
		"player_tick_dmg": 4,
		"enemy_tick_dmg": 5,
		"speed_mult": 1.0,
		"color": Color(0.54, 0.94, 0.38, 1.0),
		"tint": Color(0.76, 1.08, 0.72, 1.0),
	},
	&"freeze": {
		"id": &"freeze",
		"name_key": "status_freeze_name",
		"short_label": "BEKU",
		"default_dur": 4.5,
		"tick_interval": 0.0,
		"player_tick_dmg": 0,
		"enemy_tick_dmg": 0,
		"speed_mult": 0.65,
		"color": Color(0.54, 0.90, 1.0, 1.0),
		"tint": Color(0.72, 0.92, 1.20, 1.0),
	},
	&"burn": {
		"id": &"burn",
		"name_key": "status_burn_name",
		"short_label": "BAKAR",
		"default_dur": 4.5,
		"tick_interval": 1.2,
		"player_tick_dmg": 5,
		"enemy_tick_dmg": 6,
		"speed_mult": 1.0,
		"color": Color(1.0, 0.56, 0.22, 1.0),
		"tint": Color(1.18, 0.80, 0.68, 1.0),
	},
}

const POISON_ENEMIES: Array[StringName] = [&"squeen", &"shroom", &"witch", &"plant"]
const FREEZE_ENEMIES: Array[StringName] = [&"golemi", &"kryos"]
const BURN_ENEMIES: Array[StringName] = [&"wisp", &"ember_slime"]


static func is_valid_status(status_id: StringName) -> bool:
	return STATUS_SPECS.has(status_id)


static func get_spec(status_id: StringName) -> Dictionary:
	return STATUS_SPECS.get(status_id, {}) as Dictionary


static func default_duration(status_id: StringName) -> float:
	var sp: Dictionary = get_spec(status_id)
	return float(sp.get("default_dur", 4.5))


static func speed_multiplier_for(active_statuses: Dictionary) -> float:
	if float(active_statuses.get(&"freeze", 0.0)) > 0.0:
		var sp: Dictionary = get_spec(&"freeze")
		return float(sp.get("speed_mult", 0.65))
	return 1.0


static func enemy_attack_status(enemy_id: StringName, proj_kind: StringName = &"") -> Dictionary:
	if proj_kind == &"ice_shard" or FREEZE_ENEMIES.has(enemy_id):
		return {"id": &"freeze", "duration": 4.5 if enemy_id == &"kryos" else 3.5}
	if POISON_ENEMIES.has(enemy_id):
		return {"id": &"poison", "duration": 7.0 if enemy_id == &"witch" else 5.5}
	if BURN_ENEMIES.has(enemy_id):
		return {"id": &"burn", "duration": 4.5}
	return {}


static func skill_inflicted_status(skill_id: StringName) -> Dictionary:
	match skill_id:
		&"fire":
			return {"id": &"burn", "duration": 4.5}
		&"nova":
			return {"id": &"freeze", "duration": 4.5}
		&"venom":
			return {"id": &"poison", "duration": 6.0}
		_:
			return {}


static func format_hud_summary(active_statuses: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for sid: StringName in [&"poison", &"burn", &"freeze"]:
		var rem: float = float(active_statuses.get(sid, 0.0))
		if rem > 0.05:
			var sp: Dictionary = get_spec(sid)
			parts.append("%s %ds" % [String(sp["short_label"]), ceili(rem)])
	return " · ".join(parts)


static func dominant_color(active_statuses: Dictionary) -> Color:
	for sid: StringName in [&"burn", &"poison", &"freeze"]:
		if float(active_statuses.get(sid, 0.0)) > 0.05:
			var sp: Dictionary = get_spec(sid)
			return sp.get("color", Color.WHITE) as Color
	return Color.WHITE


static func dominant_tint(active_statuses: Dictionary) -> Color:
	for sid: StringName in [&"freeze", &"burn", &"poison"]:
		if float(active_statuses.get(sid, 0.0)) > 0.05:
			var sp: Dictionary = get_spec(sid)
			return sp.get("tint", Color.WHITE) as Color
	return Color.WHITE


## Memeriksa apakah elemen/status masuk memicu reaksi elemental terhadap status aktif target.
static func check_elemental_reaction(
	existing_statuses: Dictionary,
	incoming_element: StringName,
	incoming_status: StringName = &""
) -> Dictionary:
	var has_burn: bool = float(existing_statuses.get(&"burn", 0.0)) > 0.05
	var has_freeze: bool = float(existing_statuses.get(&"freeze", 0.0)) > 0.05
	var has_poison: bool = float(existing_statuses.get(&"poison", 0.0)) > 0.05
	var inc_fire: bool = incoming_element == &"fire" or incoming_status == &"burn"
	var inc_ice: bool = incoming_element == &"ice" or incoming_status == &"freeze"
	var inc_poison: bool = incoming_element == &"poison" or incoming_status == &"poison"
	var inc_holy: bool = incoming_element == &"holy"
	var inc_wind: bool = incoming_element == &"wind" or incoming_element == &"gale"

	if inc_fire and has_freeze:
		return {
			"id": &"shatter_steam",
			"label": "KEJUT UAP!",
			"color": Color(0.55, 0.95, 1.0, 1.0),
			"consume_status": &"freeze",
			"aoe_radius": 44.0,
			"mp_restore": 0,
		}
	if inc_ice and has_burn:
		return {
			"id": &"shatter_steam",
			"label": "KEJUT UAP!",
			"color": Color(0.55, 0.95, 1.0, 1.0),
			"consume_status": &"burn",
			"aoe_radius": 44.0,
			"mp_restore": 0,
		}
	if inc_fire and has_poison:
		return {
			"id": &"toxin_ignite",
			"label": "LEDAKAN TOKSIN!",
			"color": Color(0.76, 1.0, 0.34, 1.0),
			"consume_status": &"poison",
			"aoe_radius": 64.0,
			"mp_restore": 0,
		}
	if inc_poison and has_burn:
		return {
			"id": &"toxin_ignite",
			"label": "LEDAKAN TOKSIN!",
			"color": Color(0.76, 1.0, 0.34, 1.0),
			"consume_status": &"burn",
			"aoe_radius": 64.0,
			"mp_restore": 0,
		}
	if inc_holy and (has_burn or has_freeze or has_poison):
		var consumed: StringName = &"poison" if has_poison else (&"burn" if has_burn else &"freeze")
		return {
			"id": &"lumina_purify",
			"label": "PEMURNIAN!",
			"color": Color(1.0, 0.95, 0.62, 1.0),
			"consume_status": consumed,
			"aoe_radius": 52.0,
			"mp_restore": 5,
		}
	if inc_wind and (has_burn or has_freeze or has_poison):
		var spread: StringName = &"burn" if has_burn else (&"poison" if has_poison else &"freeze")
		return {
			"id": &"gale_swirl",
			"label": "PUSARAN ANGIN!",
			"color": Color(0.55, 0.98, 0.85, 1.0),
			"consume_status": &"",
			"spread_status": spread,
			"aoe_radius": 56.0,
			"bonus_mult": 0.40,
			"mp_restore": 0,
		}
	return {}

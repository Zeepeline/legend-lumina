class_name IconRegistry
extends RefCounted
## Pusat tunggal (Single Source of Truth) resolusi ikon UI Legenda Lumina (Godot 4.7.2).
## Menghindari duplikasi path, mismatch fallback antar layar, dan menjaga cache O(1).

const UI_DIR: String = "res://assets/art/ui/"
const IVORY_DIR: String = "res://assets/art/ui/ivory_hud/"

const SKILL_FILES: Dictionary = {
	&"fire": "ic_fire.png",
	&"venom": "ic_venom.png",
	&"nova": "ic_nova.png",
	&"heal": "ic_heal.png",
	&"holy": "ic_holy.png",
}

const STATUS_FILES: Dictionary = {
	&"burn": "ivory_hud/ic_status_burn.png",
	&"poison": "ivory_hud/ic_status_poison.png",
	&"freeze": "ivory_hud/ic_status_freeze.png",
	&"stagger": "ivory_hud/ic_status_stagger.png",
	&"astro": "ivory_hud/ic_status_astro.png",
	&"meal": "ivory_hud/ic_status_meal.png",
	&"rested": "ivory_hud/ic_status_rested.png",
	&"blade_oil": "ivory_hud/ic_status_blade_oil.png",
	&"ward": "ivory_hud/ic_status_ward.png",
}

const HUD_FILES: Dictionary = {
	&"sun": "ivory_hud/ic_hud_sun.png",
	&"moon": "ivory_hud/ic_hud_moon.png",
	&"coin": "ivory_hud/ic_hud_coin.png",
	&"potion": "ivory_hud/ic_hud_potion.png",
	&"mp": "ivory_hud/ic_hud_mp.png",
	&"sta": "ivory_hud/ic_hud_sta.png",
	&"menu": "ivory_hud/ic_hud_menu.png",
	&"scroll": "ivory_hud/ic_hud_scroll.png",
	&"hp_crest": "ivory_hud/ivory_hp_crest.png",
	&"activity": "ic_quick_activity.png",
	&"compass": "ic_compass.png",
}

const CLASS_FILES: Dictionary = {
	&"knight": "ic_class_knight.png",
	&"archer": "ic_class_archer.png",
	&"archmage": "ic_class_archmage.png",
}

const COMBAT_FILES: Dictionary = {
	&"arcane_nova": "ic_combat_arcane_nova.png",
	&"perfect_dodge": "ic_combat_perfect_dodge.png",
	&"pierce_arrow": "ic_combat_pierce_arrow.png",
	&"stagger": "ic_combat_stagger.png",
}

const TOUCH_ATTACK_FILES: Dictionary = {
	&"sword": "ivory_hud/ic_touch_atk_sword.png",
	&"greatsword": "ivory_hud/ic_touch_atk_greatsword.png",
	&"bow": "ivory_hud/ic_touch_atk_bow.png",
	&"staff": "ivory_hud/ic_touch_atk_staff.png",
}

const TAB_FILES: Dictionary = {
	&"items": "tabs/ic_tab_items.png",
	&"weapons": "tabs/ic_tab_weapons.png",
	&"armors": "tabs/ic_tab_armors.png",
	&"charms": "tabs/ic_tab_charms.png",
	&"story": "tabs/ic_tab_story.png",
	&"quests": "tabs/ic_tab_quests.png",
	&"skills": "tabs/ic_tab_skills.png",
	&"craft": "tabs/ic_tab_craft.png",
	&"bestiary": "tabs/ic_tab_bestiary.png",
	&"buy": "tabs/ic_tab_buy.png",
	&"sell": "tabs/ic_tab_sell.png",
}

const MAP_FILES: Dictionary = {
	&"camp": "map/map_camp.png",
	&"shrine": "map/map_shrine.png",
	&"runestone": "map/map_runestone.png",
	&"runestone_read": "map/map_runestone_read.png",
	&"ritual": "map/map_ritual.png",
	&"ritual_idle": "map/map_ritual_idle.png",
	&"landmark": "map/map_landmark.png",
	&"cart": "map/map_cart.png",
	&"boat": "map/map_boat.png",
	&"beacon": "map/map_beacon.png",
	&"pin": "map/map_pin.png",
	&"lost_gold": "map/map_lost_gold.png",
	&"quest": "map/map_quest.png",
}

const GLYPH_FILES: Dictionary = {
	&"key_e": "ivory_hud/ic_key_e.png",
	&"pad_a": "ivory_hud/ic_pad_a.png",
	&"pad_cross": "ivory_hud/ic_pad_cross.png",
	&"key_q": "ivory_hud/ic_key_q.png",
	&"key_tab": "ivory_hud/ic_key_tab.png",
	&"key_esc": "ivory_hud/ic_key_esc.png",
}

const WORLD_NPC_BADGES_FILE: String = "world_npc_badges.png"

const MEAL_FALLBACK_FILE: String = "ic_meal_hearty_stew.png"

static var _cache: Dictionary = {}


static func _load_cached(rel_path: String) -> Texture2D:
	if rel_path.is_empty():
		return null
	if _cache.has(rel_path):
		return _cache[rel_path] as Texture2D
	var full_path: String = UI_DIR + rel_path
	var tex: Texture2D = null
	if ResourceLoader.exists(full_path):
		tex = ResourceLoader.load(full_path) as Texture2D
	_cache[rel_path] = tex
	return tex


static func for_item(id: StringName) -> Texture2D:
	if id == &"":
		return null
	var kind: String = ItemDatabase.entry_kind(id)
	if kind == "charm":
		var tex_c: Texture2D = _load_cached("ic_charm_%s.png" % String(id))
		if tex_c != null:
			return tex_c
		var ch: Dictionary = CharmDatabase.get_charm(id)
		var hint: String = str(ch.get("icon_hint", "shard"))
		return _load_cached("ic_item_%s.png" % hint)
	var prefix: String = "wpn_" if kind == "weapon" else ("arm_" if kind == "armor" else "item_")
	var tex: Texture2D = _load_cached("ic_%s%s.png" % [prefix, String(id)])
	if tex == null and id == &"antidote":
		return _load_cached("ic_item_potion.png")
	return tex


static func for_meal(meal_id: StringName) -> Texture2D:
	if meal_id != &"":
		var tex: Texture2D = _load_cached("ic_meal_%s.png" % String(meal_id))
		if tex != null:
			return tex
	return _load_cached(MEAL_FALLBACK_FILE)


static func for_skill(skill_id: StringName) -> Texture2D:
	var rel: String = str(SKILL_FILES.get(skill_id, "ic_lock.png"))
	return _load_cached(rel)


static func for_status(status_id: StringName) -> Texture2D:
	var rel: String = str(STATUS_FILES.get(status_id, "ivory_hud/ic_status_astro.png"))
	return _load_cached(rel)


static func for_hud(key: StringName) -> Texture2D:
	var rel: String = str(HUD_FILES.get(key, ""))
	return _load_cached(rel)


static func for_class(class_id: StringName) -> Texture2D:
	var rel: String = str(CLASS_FILES.get(class_id, ""))
	return _load_cached(rel)


static func for_combat(mechanic_id: StringName) -> Texture2D:
	var rel: String = str(COMBAT_FILES.get(mechanic_id, ""))
	return _load_cached(rel)


static func for_touch_attack(weapon_id: StringName) -> Texture2D:
	var kind: StringName = &"sword"
	var w_str: String = String(weapon_id)
	if w_str.contains("greatsword"):
		kind = &"greatsword"
	else:
		var wpn: WeaponData = ItemDatabase.get_weapon(weapon_id)
		if wpn != null:
			match wpn.weapon_type:
				"bow":
					kind = &"bow"
				"staff":
					kind = &"staff"
				"greatsword":
					kind = &"greatsword"
				_:
					kind = &"sword"
	var rel: String = str(TOUCH_ATTACK_FILES.get(kind, "ivory_hud/ic_touch_atk_sword.png"))
	return _load_cached(rel)


static func for_tab(tab_id: StringName) -> Texture2D:
	var rel: String = str(TAB_FILES.get(tab_id, ""))
	return _load_cached(rel)


static func for_map(marker_id: StringName) -> Texture2D:
	var rel: String = str(MAP_FILES.get(marker_id, ""))
	return _load_cached(rel)


static func for_glyph(glyph_id: StringName) -> Texture2D:
	var rel: String = str(GLYPH_FILES.get(glyph_id, ""))
	return _load_cached(rel)


static func world_npc_badges() -> Texture2D:
	return _load_cached(WORLD_NPC_BADGES_FILE)

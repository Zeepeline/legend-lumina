class_name ShopMenu
extends Control
## Menu Toko, Balai Lelang, Kontrak Bayaran, Gelanggang, & Karavan bergaya lapak 2-kolom kayu-perkamen Moonlighter.

const MODAL_OPEN_DUR: float = 0.14
const MODAL_OPEN_SCALE: Vector2 = Vector2(0.95, 0.95)
const BACKDROP_COLOR: Color = Color(0.08, 0.06, 0.11, 0.56)

const COL_INK: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_MUTED: Color = Color(0.353, 0.302, 0.361, 1.0)
const COL_GAIN: Color = Color(0.122, 0.302, 0.361, 1.0)
const COL_LOSS: Color = Color(0.686, 0.212, 0.184, 1.0)

const BOUNTY_SPECS: Array[Dictionary] = [
	{
		"id": "patrol",
		"title_key": "bounty_patrol_title",
		"icon_id": &"ore",
		"need": 5,
		"targets": [],
		"gold": 95,
		"exp": 60,
		"item": &"ore",
	},
	{
		"id": "beast",
		"title_key": "bounty_beast_title",
		"icon_id": &"hi_potion",
		"need": 4,
		"targets": [&"shroom", &"plant", &"slaver"],
		"gold": 135,
		"exp": 90,
		"item": &"hi_potion",
	},
	{
		"id": "cave",
		"title_key": "bounty_cave_title",
		"icon_id": &"ether",
		"need": 4,
		"targets": [&"skel", &"slaver", &"bandit_archer", &"mimic", &"shroom"],
		"gold": 175,
		"exp": 120,
		"item": &"ether",
	},
	{
		"id": "elite",
		"title_key": "bounty_elite_title",
		"icon_id": &"shard",
		"need": 3,
		"targets": [&"golem", &"golemi", &"ghost", &"wisp"],
		"gold": 240,
		"exp": 170,
		"item": &"shard",
	},
]

@onready var backdrop: ColorRect = get_node_or_null("Backdrop") as ColorRect
@onready var root_panel: Control = %Root
@onready var panel: PanelContainer = %Panel
@onready var title_label: Label = %TitleLabel
@onready var close_btn: BaseButton = %CloseBtn
@onready var gold_label: Label = %GoldLabel
@onready var hint_label: Label = %HintLabel
@onready var _hint_glyph_row: HBoxContainer = get_node_or_null("%HintGlyphRow") as HBoxContainer
@onready var tab_buy: Button = %BuyTab
@onready var tab_sell: Button = %SellTab
@onready var scroll_box: ScrollContainer = %Scroll
@onready var list_box: VBoxContainer = %ListBox
@onready var inspect_icon: TextureRect = %InspectIcon
@onready var inspect_name: Label = %InspectName
@onready var inspect_kind: Label = %InspectKind
@onready var inspect_price: Label = %InspectPrice
@onready var inspect_delta: Label = %InspectDelta
@onready var inspect_desc: Label = %InspectDesc
@onready var inspect_action_btn: Button = %InspectActionBtn

var _shop_id: StringName = &""
var _shop_items: Array[StringName] = []
var _mode: String = "buy"
var _row_entries: Array[Dictionary] = []
var _selected_idx: int = 0
var _open_tween: Tween = null
var _row_btn_styles: Dictionary = {}
var _card_style_normal: StyleBox = null
var _card_style_sel: StyleBox = null
var _shop_title_key: String = ""
var _inspect_desc_scroll: ScrollContainer = null


static func _charm_weight(b: Dictionary) -> int:
	return (
		int(b.get("atk", 0)) * 4
		+ int(b.get("def", 0)) * 4
		+ int(b.get("mag", 0)) * 4
		+ int(b.get("max_hp", 0))
		+ int(b.get("max_mp", 0))
		+ roundi(float(b.get("crit_bonus", 0.0)) * 100.0) * 2
		+ int(b.get("mp_discount", 0)) * 8
		+ (6 if float(b.get("speed_mult", 1.0)) > 1.001 else 0)
		+ (5 if float(b.get("stamina_regen_mult", 1.0)) > 1.001 else 0)
		+ (5 if float(b.get("status_dur_mult", 1.0)) < 0.99 else 0)
		+ (5 if bool(b.get("immune_poison", false)) else 0)
		+ (5 if bool(b.get("immune_freeze", false)) else 0)
		+ (5 if bool(b.get("immune_burn", false)) else 0)
	)


## Menghasilkan metadata inspeksi, perbandingan stat perlengkapan terpasang, & jumlah kepemilikan.
static func inspect_info_for_entry(id: StringName, gs: GameStateStore) -> Dictionary:
	var out: Dictionary = {
		"kind_label": "",
		"desc": "",
		"delta_text": "",
		"delta_sign": 0,
		"owned_count": 0,
		"owned_gear": false,
		"equipped_gear": false,
	}
	var kind: String = ItemDatabase.entry_kind(id)
	match kind:
		"weapon":
			var w: WeaponData = ItemDatabase.get_weapon(id)
			var lv: int = gs.get_weapon_upgrade_level(id) if (gs != null and id != &"") else 0
			var cand_rb: Dictionary = ForgeRuneDatabase.weapon_bonuses_for_id(gs, id)
			var cand_atk: int = w.damage_bonus + CraftLogic.weapon_base_upgrade_atk(lv) + int(cand_rb.get("atk", 0))
			var cand_mag: int = w.magic_bonus + CraftLogic.weapon_base_upgrade_mag(w, lv) + int(cand_rb.get("mag", 0))
			var cand_crit: float = w.crit_chance + CraftLogic.weapon_base_upgrade_crit(lv) + float(cand_rb.get("crit", 0.0))
			var cand_mp: int = int(cand_rb.get("max_mp", 0))
			var owned_w: bool = gs != null and gs.owned_weapons.has(id)
			var is_eq_w: bool = gs != null and gs.equipped_weapon_id == id
			out["kind_label"] = "Senjata · Terpasang" if is_eq_w else ("Senjata · Dimiliki" if owned_w else "Senjata")
			out["owned_gear"] = owned_w
			out["equipped_gear"] = is_eq_w
			out["desc"] = _sanitize_ui_text(String(TranslationServer.translate(w.description_key)))
			if is_eq_w:
				out["delta_sign"] = 0
				out["delta_text"] = "Terpasang · ATK +%d%s%s" % [
					cand_atk,
					(" · MAG +%d" % cand_mag) if cand_mag > 0 else "",
					(" · +%d MP" % cand_mp) if cand_mp > 0 else "",
				]
			else:
				var eq_id: StringName = gs.equipped_weapon_id if gs != null else &""
				var eq_w: WeaponData = ItemDatabase.get_weapon(eq_id)
				var eq_lv: int = gs.get_weapon_upgrade_level(eq_id) if (gs != null and eq_id != &"") else 0
				var eq_rb: Dictionary = ForgeRuneDatabase.weapon_bonuses_for_id(gs, eq_id)
				var eq_atk: int = eq_w.damage_bonus + CraftLogic.weapon_base_upgrade_atk(eq_lv) + int(eq_rb.get("atk", 0))
				var eq_mag: int = eq_w.magic_bonus + CraftLogic.weapon_base_upgrade_mag(eq_w, eq_lv) + int(eq_rb.get("mag", 0))
				var eq_crit: float = eq_w.crit_chance + CraftLogic.weapon_base_upgrade_crit(eq_lv) + float(eq_rb.get("crit", 0.0))
				var eq_mp: int = int(eq_rb.get("max_mp", 0))
				var d_atk: int = cand_atk - eq_atk
				var d_mag: int = cand_mag - eq_mag
				var d_mp: int = cand_mp - eq_mp
				var d_crit: int = roundi((cand_crit - eq_crit) * 100.0)
				var toks: PackedStringArray = PackedStringArray()
				if d_atk != 0:
					toks.append("ATK %+d" % d_atk)
				if d_mag != 0:
					toks.append("MAG %+d" % d_mag)
				if d_mp != 0:
					toks.append("MP %+d" % d_mp)
				if d_crit != 0:
					toks.append("Kritis %+d%%" % d_crit)
				out["delta_text"] = " · ".join(toks) if not toks.is_empty() else ("Stat setara (ATK +%d)" % cand_atk)
				var score: int = d_atk * 3 + d_mag * 2 + d_mp + d_crit
				out["delta_sign"] = 1 if score > 0 else (-1 if score < 0 else 0)
		"armor":
			var a: ArmorData = ItemDatabase.get_armor(id)
			var alv: int = gs.get_armor_upgrade_level(id) if gs != null else 0
			var cand_arb: Dictionary = ForgeRuneDatabase.armor_bonuses_for_id(gs, id)
			var cand_def: int = a.defense_bonus + CraftLogic.armor_base_upgrade_def(alv) + int(cand_arb.get("def", 0))
			var cand_hp: int = a.max_hp_bonus + CraftLogic.armor_base_upgrade_hp(alv) + int(cand_arb.get("max_hp", 0))
			var cand_mag_a: int = a.magic_bonus
			var cand_mp_a: int = int(cand_arb.get("max_mp", 0))
			var owned_a: bool = gs != null and gs.owned_armors.has(id)
			var is_eq_a: bool = gs != null and gs.equipped_armor_id == id
			out["kind_label"] = "Zirah · Terpasang" if is_eq_a else ("Zirah · Dimiliki" if owned_a else "Zirah")
			out["owned_gear"] = owned_a
			out["equipped_gear"] = is_eq_a
			out["desc"] = _sanitize_ui_text(String(TranslationServer.translate(a.description_key)))
			if is_eq_a:
				out["delta_sign"] = 0
				out["delta_text"] = "Terpasang · DEF +%d%s%s%s" % [
					cand_def,
					(" · +%d HP" % cand_hp) if cand_hp > 0 else "",
					(" · MAG +%d" % cand_mag_a) if cand_mag_a > 0 else "",
					(" · +%d MP" % cand_mp_a) if cand_mp_a > 0 else "",
				]
			else:
				var eq_arm_id: StringName = gs.equipped_armor_id if gs != null else &"cloth_tunic"
				var eq_a: ArmorData = ItemDatabase.get_armor(eq_arm_id)
				var eq_alv: int = gs.get_armor_upgrade_level(eq_arm_id) if gs != null else 0
				var eq_arb: Dictionary = ForgeRuneDatabase.armor_bonuses_for_id(gs, eq_arm_id)
				var eq_def: int = eq_a.defense_bonus + CraftLogic.armor_base_upgrade_def(eq_alv) + int(eq_arb.get("def", 0))
				var eq_hp: int = eq_a.max_hp_bonus + CraftLogic.armor_base_upgrade_hp(eq_alv) + int(eq_arb.get("max_hp", 0))
				var eq_mp_a: int = int(eq_arb.get("max_mp", 0))
				var d_def: int = cand_def - eq_def
				var d_hp: int = cand_hp - eq_hp
				var d_mag_a: int = cand_mag_a - eq_a.magic_bonus
				var d_mp_a: int = cand_mp_a - eq_mp_a
				var a_toks: PackedStringArray = PackedStringArray()
				if d_def != 0:
					a_toks.append("DEF %+d" % d_def)
				if d_hp != 0:
					a_toks.append("HP %+d" % d_hp)
				if d_mag_a != 0:
					a_toks.append("MAG %+d" % d_mag_a)
				if d_mp_a != 0:
					a_toks.append("MP %+d" % d_mp_a)
				out["delta_text"] = " · ".join(a_toks) if not a_toks.is_empty() else ("Stat setara (DEF +%d)" % cand_def)
				var a_score: int = d_def * 4 + d_hp + d_mag_a * 4 + d_mp_a
				out["delta_sign"] = 1 if a_score > 0 else (-1 if a_score < 0 else 0)
		"charm":
			var ch: Dictionary = CharmDatabase.get_charm(id)
			var owned_c: bool = gs != null and gs.owned_charms.has(id)
			var is_eq_c: bool = gs != null and gs.equipped_charm_id == id
			var summ: String = CharmDatabase.summary_text(id)
			out["kind_label"] = "Jimat · Terpasang" if is_eq_c else ("Jimat · Dimiliki" if owned_c else "Jimat")
			out["owned_gear"] = owned_c
			out["equipped_gear"] = is_eq_c
			var c_desc: String = CharmDatabase.desc_text(id).replace("\u2013", "-")
			var c_origin: String = CharmDatabase.origin_text(id).replace("\u2013", "-")
			out["desc"] = ("%s\nAsal: %s" % [c_desc, c_origin]) if not c_origin.is_empty() else c_desc
			if ch.is_empty():
				out["desc"] = ""
			if is_eq_c:
				out["delta_sign"] = 0
				out["delta_text"] = "Terpasang · %s" % summ
			elif gs == null or gs.equipped_charm_id == &"":
				out["delta_sign"] = 1
				out["delta_text"] = summ
			else:
				var w_cand: int = _charm_weight(CharmDatabase.bonuses_for(id))
				var w_eq: int = _charm_weight(CharmDatabase.bonuses_for(gs.equipped_charm_id))
				out["delta_sign"] = 1 if w_cand > w_eq else (-1 if w_cand < w_eq else 0)
				out["delta_text"] = summ
		"item":
			var it: ItemData = ItemDatabase.get_item(id)
			var cnt: int = InventoryLogic.count_item(gs.inventory, id) if gs != null else 0
			var cat_lbl: String = "Habis Pakai" if it.category == "consumable" else "Bahan"
			out["kind_label"] = "%s · Tas: %d" % [cat_lbl, cnt]
			out["owned_count"] = cnt
			var item_desc: String = String(TranslationServer.translate(it.description_key)).replace("\u2013", "-")
			var meal: Dictionary = _cooking_meal_for_item(id)
			if not meal.is_empty():
				var m_origin: String = CookingDatabase.origin_for(meal).replace("\u2013", "-")
				var m_note: String = CookingDatabase.flavor_note_for(meal).replace("\u2013", "-")
				if not m_origin.is_empty():
					item_desc = "%s\nAsal: %s" % [item_desc, m_origin]
				if not m_note.is_empty():
					item_desc = "%s\n%s" % [item_desc, m_note]
			out["desc"] = item_desc
			var effs: PackedStringArray = PackedStringArray()
			if it.heal_amount > 0:
				effs.append("+%d HP" % it.heal_amount)
			if it.mp_amount > 0:
				effs.append("+%d MP" % it.mp_amount)
			if it.cures_status:
				effs.append("Sembuhkan Racun/Beku/Bakar")
			out["delta_text"] = " · ".join(effs) if not effs.is_empty() else "Bahan kerajinan / tempa"
			out["delta_sign"] = 1 if not effs.is_empty() else 0
	return out


## Mencari entri CookingDatabase untuk ID resep langsung atau padanan makanan toko.
static func _cooking_meal_for_item(id: StringName) -> Dictionary:
	var direct: Dictionary = CookingDatabase.get_meal(id)
	if not direct.is_empty():
		return direct
	if id == &"grilled_fish":
		return CookingDatabase.get_meal(&"honey_fish")
	return {}


const SHOP_ID_ALIASES: Dictionary = {
	&"village_market": &"village_market",
	&"village_shop": &"village_market",
	&"village": &"village_market",
	&"village_inn": &"village_market",
	&"village_smith": &"village_smith",
	&"blacksmith": &"village_smith",
	&"meadow_shop": &"meadow_shop",
	&"meadow_market": &"meadow_shop",
	&"meadow": &"meadow_shop",
	&"road_shop": &"road_shop",
	&"road_market": &"road_shop",
	&"road_inn": &"road_shop",
	&"musafir_kelana": &"road_shop",
	&"road": &"road_shop",
	&"city_market": &"city_market",
	&"city_shop": &"city_market",
	&"kpasar_shop": &"city_market",
	&"kpasar_market": &"city_market",
	&"kpasar": &"city_market",
	&"city_smith": &"city_smith",
	&"kpasar_smith": &"city_smith",
	&"city_auction": &"city_auction",
	&"kpasar_auction": &"city_auction",
	&"auction_shop": &"city_auction",
	&"mercenary_bounty": &"mercenary_bounty",
	&"bounty_shop": &"mercenary_bounty",
	&"kgate_shop": &"kgate_shop",
	&"kgate_market": &"kgate_shop",
	&"gate_shop": &"kgate_shop",
	&"kgate": &"kgate_shop",
	&"night_market": &"night_market",
	&"kbawah_shop": &"night_market",
	&"kbawah_market": &"night_market",
	&"kbawah": &"night_market",
	&"arena_master": &"arena_master",
	&"arena_shop": &"arena_master",
	&"cathedral_sanctum": &"cathedral_sanctum",
	&"cathedral_shop": &"cathedral_sanctum",
	&"kpermukiman_shop": &"cathedral_sanctum",
	&"kpermukiman_market": &"cathedral_sanctum",
	&"kpermukiman": &"cathedral_sanctum",
	&"desa_pertanian_shop": &"desa_pertanian_shop",
	&"desa_pertanian_market": &"desa_pertanian_shop",
	&"desa_pertanian": &"desa_pertanian_shop",
	&"pertanian_shop": &"desa_pertanian_shop",
	&"farm_shop": &"desa_pertanian_shop",
	&"new_west_shop": &"desa_pertanian_shop",
	&"new_west": &"desa_pertanian_shop",
	&"new-west": &"desa_pertanian_shop",
	&"desa_rempah_shop": &"desa_rempah_shop",
	&"desa_rempah_market": &"desa_rempah_shop",
	&"desa_rempah": &"desa_rempah_shop",
	&"rempah_shop": &"desa_rempah_shop",
	&"herb_shop": &"desa_rempah_shop",
	&"spice_shop": &"desa_rempah_shop",
	&"new_central_shop": &"desa_rempah_shop",
	&"new_central": &"desa_rempah_shop",
	&"new-central": &"desa_rempah_shop",
	&"desa_ternak_shop": &"desa_ternak_shop",
	&"desa_ternak_market": &"desa_ternak_shop",
	&"desa_ternak": &"desa_ternak_shop",
	&"ternak_shop": &"desa_ternak_shop",
	&"livestock_shop": &"desa_ternak_shop",
	&"new_east_shop": &"desa_ternak_shop",
	&"new_east": &"desa_ternak_shop",
	&"new-east": &"desa_ternak_shop",
	&"desa_pesisir_shop": &"desa_pesisir_shop",
	&"desa_pesisir_market": &"desa_pesisir_shop",
	&"desa_pesisir": &"desa_pesisir_shop",
	&"pesisir_shop": &"desa_pesisir_shop",
	&"coastal_shop": &"desa_pesisir_shop",
	&"fishing_shop": &"desa_pesisir_shop",
	&"new_south_shop": &"desa_pesisir_shop",
	&"new_south": &"desa_pesisir_shop",
	&"new-south": &"desa_pesisir_shop",
	&"academy_shop": &"academy_shop",
	&"academy_market": &"academy_shop",
	&"kakademi_shop": &"academy_shop",
	&"kakademi_market": &"academy_shop",
	&"akademi_shop": &"academy_shop",
	&"kakademi": &"academy_shop",
	&"capital_market": &"capital_market",
	&"ibu_kota_shop": &"capital_market",
	&"ibu_kota_market": &"capital_market",
	&"ibu_kota": &"capital_market",
	&"capital_shop": &"capital_market",
	&"capital": &"capital_market",
	&"royal_market": &"capital_market",
	&"royal_shop": &"capital_market",
	&"snow_shop": &"snow_shop",
	&"snow_market": &"snow_shop",
	&"snow": &"snow_shop",
	&"caravan": &"caravan",
	&"caravan_shop": &"caravan",
}


## Menormalisasi alias shop_id (mis. ibu_kota_shop -> capital_market, kpasar_shop -> city_market).
static func canonical_shop_id(shop_id: StringName) -> StringName:
	if SHOP_ID_ALIASES.has(shop_id):
		return SHOP_ID_ALIASES[shop_id] as StringName
	return shop_id


## Katalog ringkas bawaan untuk seluruh toko pasar, bengkel, & 6 wilayah baru (beserta seluruh aliasnya).
static func default_catalog_for_shop(shop_id: StringName) -> Array[StringName]:
	var canon_id: StringName = canonical_shop_id(shop_id)
	match canon_id:
		&"village_market":
			return [&"potion", &"hi_potion", &"ether", &"bread_mila", &"honey"]
		&"village_smith":
			return [&"wood_axe", &"iron_sword", &"steel_sword", &"iron_spear", &"battle_axe", &"leather_vest", &"iron_chainmail", &"nails"]
		&"meadow_shop":
			return [&"potion", &"hi_potion", &"ether", &"honey", &"leather_vest", &"wind_feather"]
		&"road_shop":
			return [&"potion", &"hi_potion", &"ether", &"bread_mila", &"honey"]
		&"city_market":
			return [&"potion", &"hi_potion", &"ether", &"grilled_fish", &"shard"]
		&"city_smith":
			return [&"steel_sword", &"crystal_sword", &"iron_spear", &"battle_axe", &"knight_greatsword", &"hunter_bow", &"academy_staff", &"iron_chainmail", &"stone_armor", &"knight_plate_armor", &"ranger_archer_armor", &"academy_mage_robe", &"vanguard_crest"]
		&"kgate_shop":
			return [&"potion", &"hi_potion", &"antidote", &"ether", &"ore"]
		&"night_market":
			return [&"hi_potion", &"ether", &"grilled_fish", &"steel_sword", &"iron_chainmail"]
		&"cathedral_sanctum":
			return [&"potion", &"hi_potion", &"ether", &"honey"]
		&"desa_pertanian_shop":
			return [&"wheat_sack", &"carrot", &"cabbage", &"bread_mila", &"potion"]
		&"desa_rempah_shop":
			return [&"herb", &"potion", &"antidote", &"ether", &"honey"]
		&"desa_ternak_shop":
			return [&"wool_fleece", &"pelt", &"bread_mila", &"hi_potion"]
		&"desa_pesisir_shop":
			return [&"sea_salt", &"grilled_fish", &"fish", &"antidote"]
		&"academy_shop":
			return [&"ether", &"potion", &"antidote", &"herb", &"star_signet"]
		&"capital_market":
			return [&"hi_potion", &"ether", &"nails", &"ore", &"wool_fleece", &"wheat_sack", &"vanguard_crest"]
		&"snow_shop":
			return [&"hi_potion", &"ether", &"pelt", &"wool_fleece"]
		_:
			return []


static func _sanitize_ui_text(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


const CANONICAL_BM_FLAGS: PackedStringArray = [
	"bm1_pajak_ditinjau_istana",
	"bm1_kuota_kompromi_aktif",
	"bm1_jalur_pangan_terbuka",
	"bm2_kontrak_galih_aktif",
	"bm2_jalur_tikus_disegel",
	"bm2_peti_bertanda_dilacak",
	"bm3_ekologi_pulih_keras",
	"bm3_manifes_timur_terbuka",
	"bm_nota_widya_diam",
	"bm_nota_bratasena_buka",
	"bm_buku_publikasi_terbuka",
	"bm_buku_protokol_terkendali",
	"bm_sendaru_reformasi_cakra",
	"bm_sendaru_pasokan_gandewa",
	"bm_balai_mandiri_koperasi",
	"bm_balai_piagam_garnisun",
	"bm_kuil_rawat_warga",
	"bm_kuil_jaga_katedral",
]


static func _has_any_bm_flag(flags: Dictionary) -> bool:
	if flags.is_empty():
		return false
	for fk: String in CANONICAL_BM_FLAGS:
		if bool(flags.get(fk, false)):
			return true
	for cfk: String in CaravanTradeDatabase.BRANCH_BULLETIN_ORDER:
		if bool(flags.get(cfk, false)):
			return true
	return bool(flags.get("bm3_serikat_warehouse_leaked", false))


static func _guild_tax_mult_for(gs: GameStateStore) -> float:
	if gs == null:
		return WorldEconomySim.KPASAR_GUILD_TAX_MULT
	if gs.economy_sim != null:
		return gs.economy_sim.narrative_guild_tax_mult(gs.flags)
	var tmp_econ: WorldEconomySim = WorldEconomySim.new()
	return tmp_econ.narrative_guild_tax_mult(gs.flags)


static func _branch_shop_mood_text(
	shop_id: StringName,
	title_key: String,
	gs: GameStateStore,
	flags: Dictionary
) -> String:
	var canon_id: StringName = canonical_shop_id(shop_id)
	if canon_id == &"city_auction":
		return ""
	var tax_mult: float = _guild_tax_mult_for(gs)
	if canon_id == &"city_market" or title_key in ["ui_shop_city", "ui_shop_city_market", "ui_shop_kpasar"]:
		if tax_mult >= 0.94:
			if bool(flags.get("bm3_manifes_timur_terbuka", false)):
				return "Pasar Kota: monopoli gudang Serikat terbongkar bersama manifes timur; pungutan Serikat melonggar jadi -5% dan stok pangan kembali mengalir ke lapak."
			if bool(flags.get("bm2_peti_bertanda_dilacak", false)):
				return "Pasar Kota: monopoli kuota bayangan terbongkar dari peti bertanda; pungutan Serikat melonggar jadi -5% meski kuli pasar tetap waspada."
			return "Pasar Kota: monopoli gudang Serikat terbongkar; pungutan Serikat melonggar jadi -5% bagi pedagang lokal."
		if bool(flags.get("bm1_jalur_pangan_terbuka", false)):
			return "Pasar Kota: Serikat memperketat razia surat muat dan pungutan -10% setelah karung gandum barat mengalir langsung ke Kota Bawah."
		if bool(flags.get("bm1_kuota_kompromi_aktif", false)):
			return "Pasar Kota: kuota kompromi Dewan dan Serikat menenangkan harga tepung, sementara pungutan Serikat tetap -10%."
		if bool(flags.get("bm1_pajak_ditinjau_istana", false)):
			return "Pasar Kota: audit pajak Istana memaksa gudang Serikat membuka timbangan gandum, walau antrean gerbang sempat menahan stok."
		if bool(flags.get("bm3_ekologi_pulih_keras", false)):
			return "Pasar Kota: herba dan ikan teluk kembali segar di lapak, namun balasan makelar membuat harga botol kaca dan perkakas impor naik."
		if bool(flags.get("bm2_jalur_tikus_disegel", false)):
			return "Pasar Kota: jalur gelap timur disegel garnisun, mengalihkan transaksi ke barang resmi di bawah cap Serikat."
		if bool(flags.get("bm2_kontrak_galih_aktif", false)):
			return "Pasar Kota: wol dan perkakas desa masuk normal lewat kontrak resmi Galih yang tercatat di loket kafilah."
		if bool(flags.get("bm_nota_bratasena_buka", false)):
			return "Pasar Kota: Kapten Bratasena membuka temuan cap ganda secara terbuka; pemeriksaan gerbang makin ketat namun transparan, sementara pembekuan pinjaman Serikat menahan stok gandum dengan pungutan tetap -10%."
		if bool(flags.get("bm_nota_widya_diam", false)):
			return "Pasar Kota: audit diam-diam Wakil Dewan Widya mengoreksi kontrak pengadaan dan menjaga subsidi gandum tanpa kegaduhan, walau pedagang mengeluhkan pemeriksaan pembukuan senyap dan stok bijih yang mengetat."
		if bool(flags.get("bm_buku_publikasi_terbuka", false)):
			return "Pasar Kota: data lumut lumen dan mutu perairan beredar terbuka dari Akademi Cahaya dan Nimas; pembeli makin teliti memilih ramuan, rempah, dan garam di lapak."
		if bool(flags.get("bm_sendaru_pasokan_gandewa", false)):
			return "Pasar Kota: pengadaan darurat Benteng Sendaru dari Panglima Gandewa menaikkan permintaan logistik besi, ransum, dan ternak sehingga stok eceran terasa lebih ketat."
		if bool(flags.get("bm_balai_mandiri_koperasi", false)):
			return "Pasar Kota: pemburu Balai Tapak Senja menjual kulit buruan lewat koperasi mandiri; pedagang kulit senang, tetapi paku untuk perawatan senjata makin langka."
		if bool(flags.get("bm_balai_piagam_garnisun", false)):
			return "Pasar Kota: Piagam Garnisun mengalirkan baja dan paku ke Balai Tapak Senja, sehingga pedagang kulit kebagian buruan desa lebih sedikit."
		if bool(flags.get("bm_kuil_rawat_warga", false)):
			return "Pasar Kota: perajin lima desa merawat lentera sendiri sejak panduan Kuil dibuka; pasir halus kaca di lapak kota agak mengetat karena terbagi ke desa luar."
		if bool(flags.get("bm_kuil_jaga_katedral", false)):
			return "Pasar Kota: penjagaan terpusat Katedral dan Akademi menstabilkan stok pasir kaca serta herba pelita di distrik atas, sementara kurir desa menunggu jatah kuota."
		return ""
	if canon_id == &"city_smith" or title_key == "ui_shop_city_smith":
		if tax_mult >= 0.94:
			return "Pandai besi kota: monopoli izin bijih Serikat melemah dan pungutan pasar melonggar jadi -5% sejak catatan gudang terbongkar."
		if bool(flags.get("bm3_ekologi_pulih_keras", false)):
			return "Pandai besi kota: pasokan baja timur tersendat akibat balasan makelar, namun tungku tetap menempa perkakas desa."
		if bool(flags.get("bm_nota_bratasena_buka", false)):
			return "Pandai besi kota: Kapten Bratasena membuka temuan cap ganda secara terbuka; pemeriksaan bijih di gerbang makin ketat namun lebih transparan bagi bengkel lokal, sementara pungutan pasar tetap -10%."
		if bool(flags.get("bm_nota_widya_diam", false)):
			return "Pandai besi kota: audit diam-diam Wakil Dewan Widya mengoreksi kontrak pengadaan tanpa kegaduhan pasar, namun pemeriksaan pembukuan senyap membuat pasokan bijih sempat mengetat."
		if bool(flags.get("bm_sendaru_pasokan_gandewa", false)):
			return "Pandai besi kota: pengadaan darurat Benteng Sendaru dari Panglima Gandewa menaikkan permintaan logistik besi, paku, dan perkakas tempur di tungku kota."
		if bool(flags.get("bm_balai_mandiri_koperasi", false)):
			return "Pandai besi kota: koperasi mandiri Balai Tapak Senja kehabisan dana perawatan, jadi pesanan paku dan asah bilah pemburu mengecil."
		if bool(flags.get("bm_balai_piagam_garnisun", false)):
			return "Pandai besi kota: Piagam Garnisun menambah pesanan baja dan paku dari Balai Tapak Senja, dan tungku kota bekerja lebih lama."
		return ""
	if canon_id == &"village_market" or title_key == "ui_shop_village":
		if bool(flags.get("bm2_kontrak_galih_aktif", false)):
			return "Kios Bu Sari: stok garam dan perkakas pulih lewat kontrak terbatas Galih tanpa lonjakan harga, walau kusir mewaspadai pengumpul liar di tepi hutan."
		if bool(flags.get("bm2_jalur_tikus_disegel", false)):
			return "Kios Bu Sari: jalan raya makin aman sejak jalur tikus disegel, namun denda kontrak Galih membuat modal belanja kios sempat menyempit."
		if bool(flags.get("bm2_peti_bertanda_dilacak", false)):
			return "Kios Bu Sari: gerobak malam tak berbendera berkurang sejak peti bertanda dilacak, pasokan desa kembali tertib."
		if bool(flags.get("bm_nota_bratasena_buka", false)):
			return "Kios Bu Sari: gerobak dagang menuju desa membawa surat muat lebih jelas sejak Kapten Bratasena membuka temuan cap ganda, walau pemeriksaan gerbang kota makin ketat."
		if bool(flags.get("bm_balai_mandiri_koperasi", false)):
			return "Kios Bu Sari: pemburu Balai menjual kulit buruan lewat koperasi ke warga desa, walau paku dan perkakas perawatan senjata mereka menipis."
		if bool(flags.get("bm_balai_piagam_garnisun", false)):
			return "Kios Bu Sari: pemburu berpiagam lebih sering dikirim ke perbatasan, sehingga kulit dan buruan desa datang lebih jarang."
		if bool(flags.get("bm_kuil_rawat_warga", false)):
			return "Kios Bu Sari: perajin desa merawat lentera sendiri memakai panduan Pendeta Elian; pasir halus kaca dan herba pelita mudah didapat, walau ronda malam makin waspada."
		if bool(flags.get("bm_kuil_jaga_katedral", false)):
			return "Kios Bu Sari: stok pasir kaca lentera menipis di desa sejak pemeliharaan dipusatkan di Katedral, jadi warga menunggu jadwal kiriman kuota kota."
		return ""
	if canon_id == &"night_market" or title_key in ["ui_shop_night", "ui_shop_kbawah"]:
		if bool(flags.get("bm1_jalur_pangan_terbuka", false)):
			return "Kota Bawah: jalur pangan langsung dari Lumbung Barat mengisi Dapur Umum tanpa potong Serikat; suasana pasar malam terasa lebih lega."
		if bool(flags.get("bm1_pajak_ditinjau_istana", false)):
			return "Kota Bawah: pemeriksaan gerbang selama audit pajak Istana menahan kiriman gandum informal ke lorong selatan."
		if bool(flags.get("bm1_kuota_kompromi_aktif", false)):
			return "Kota Bawah: jatah tepung kuota kompromi masuk teratur, meski warga lorong tetap berhemat menghadapi harga pasar atas."
		if bool(flags.get("bm2_jalur_tikus_disegel", false)):
			return "Kota Bawah: makelar gelap di pojok Pasar Malam menghilang sejak Kapten Bratasena menyegel jalan tikus timur."
		if bool(flags.get("bm2_peti_bertanda_dilacak", false)):
			return "Kota Bawah: preman makelar sempat memicu ketegangan di lorong, namun warga kini tahu arah larinya bijih yang ditahan."
		if bool(flags.get("bm3_manifes_timur_terbuka", false)):
			return "Kota Bawah: buruh lorong selatan ikut membongkar gudang timbunan Serikat; lentera pasar malam menyala lebih mantap."
		if bool(flags.get("bm3_ekologi_pulih_keras", false)):
			return "Kota Bawah: botol kaca ramuan sedang dihemat di klinik lorong, tetapi herba segar dari Desa Rempah jauh lebih manjur."
		if bool(flags.get("bm_sendaru_reformasi_cakra", false)):
			return "Kota Bawah: reformasi kuota sukarela Pangeran Cakra meringankan beban pasokan gandum dan daging dari lumbung desa sehingga pasar malam terasa lebih lega."
		return ""
	if canon_id == &"desa_pertanian_shop" or title_key == "ui_shop_desa_pertanian":
		if bool(flags.get("bm1_pajak_ditinjau_istana", false)):
			return "Lumbung Desa Pertanian: penangguhan denda pajak Istana melonggarkan stok kayu dan paku perbaikan lumbung sebelum kafilah gandum berangkat."
		if bool(flags.get("bm1_jalur_pangan_terbuka", false)):
			return "Lumbung Desa Pertanian: karung gandum dibagi langsung ke lorong Kota Bawah bersama Bu Prapti dan Kang Jati dengan pengawalan bergilir."
		if bool(flags.get("bm1_kuota_kompromi_aktif", false)):
			return "Lumbung Desa Pertanian: kuota kompromi gandum terpenuhi tepat waktu agar denda dicabut, meski kas petani masih tipis."
		if bool(flags.get("bm_sendaru_reformasi_cakra", false)):
			return "Lumbung Desa Pertanian: reformasi kuota sukarela Pangeran Cakra meringankan beban pasokan gandum dari lumbung desa dan menjaga tenaga panen tetap utuh."
		if bool(flags.get("bm_sendaru_pasokan_gandewa", false)):
			return "Lumbung Desa Pertanian: pengadaan darurat Benteng Sendaru dari Panglima Gandewa menyerap banyak karung gandum dan ransum sehingga stok lumbung menipis."
		return ""
	if canon_id == &"desa_rempah_shop" or title_key == "ui_shop_desa_rempah":
		if bool(flags.get("bm3_ekologi_pulih_keras", false)):
			return "Lapak Desa Rempah: kebun berundak Nimas pulih cepat dengan herba segar, meski putusnya botol kaca membuat peramu memakai ulang botol warga."
		if bool(flags.get("bm3_manifes_timur_terbuka", false)):
			return "Lapak Desa Rempah: pasokan botol kaca tetap mengalir, namun pemulihan lereng herba berjalan lebih lambat sehingga giliran petik dibatasi."
		if bool(flags.get("bm_buku_publikasi_terbuka", false)):
			return "Lapak Desa Rempah: data lumut lumen dan mutu perairan beredar terbuka dari Akademi Cahaya dan Nimas; pembeli makin teliti memilih rempah dan ramuan."
		if bool(flags.get("bm_buku_protokol_terkendali", false)):
			return "Lapak Desa Rempah: protokol distribusi tenang Rektor Seno menjaga stok obat, herba, dan salep stabil tanpa lonjakan panik."
		if bool(flags.get("bm_kuil_rawat_warga", false)):
			return "Lapak Desa Rempah: panduan terbuka Kuil membuat perajin lokal memesan herba pelita dan pasir halus lebih rutin untuk merawat lentera lereng secara mandiri."
		if bool(flags.get("bm_kuil_jaga_katedral", false)):
			return "Lapak Desa Rempah: sejak stok lentera dipusatkan di Katedral Lumina, pasokan pasir kaca ke lereng rempah bergantung penuh pada jadwal kurir kota."
		return ""
	if canon_id == &"desa_ternak_shop" or title_key == "ui_shop_desa_ternak":
		if bool(flags.get("bm2_kontrak_galih_aktif", false)):
			return "Lapak Desa Ternak: kandang kuda Juragan Mahesa luput dari penyitaan berkat kontrak Galih; kiriman wol dan kulit pelana kembali penuh."
		if bool(flags.get("bm2_jalur_tikus_disegel", false)):
			return "Lapak Desa Ternak: audit surat jalan berlapis usai penyegelan jalur tikus membuat stok garam pakan dan kiriman wol sempat melambat."
		if bool(flags.get("bm2_peti_bertanda_dilacak", false)):
			return "Lapak Desa Ternak: gerobak malam tak berbendera berkurang sejak peti bertanda dilacak hingga Ibu Kota."
		if bool(flags.get("bm_sendaru_reformasi_cakra", false)):
			return "Lapak Desa Ternak: reformasi kuota sukarela Pangeran Cakra meringankan beban pasokan daging dan ternak dari desa sehingga stok wol serta kiriman kandang pulih."
		if bool(flags.get("bm_sendaru_pasokan_gandewa", false)):
			return "Lapak Desa Ternak: pengadaan darurat Benteng Sendaru dari Panglima Gandewa menaikkan permintaan logistik ternak, daging, dan wol hangat dari kandang timur."
		if bool(flags.get("bm_balai_mandiri_koperasi", false)):
			return "Lapak Desa Ternak: kulit buruan dari koperasi Balai Tapak Senja dijual langsung ke kandang dan kafilah dengan harga lebih ramah."
		if bool(flags.get("bm_balai_piagam_garnisun", false)):
			return "Lapak Desa Ternak: pemburu Balai lebih dulu ke pos perbatasan di bawah Piagam Garnisun, sehingga kulit buruan desa tiba lebih jarang."
		return ""
	if canon_id == &"desa_pesisir_shop" or title_key == "ui_shop_desa_pesisir":
		if bool(flags.get("bm3_manifes_timur_terbuka", false)):
			return "Dermaga Desa Pesisir: kayu tambal perahu dan obat tiba bersama manifes timur; dagang garam dan ikan asap ramai meski dermaga dijaga ketat."
		if bool(flags.get("bm3_ekologi_pulih_keras", false)):
			return "Dermaga Desa Pesisir: air teluk berangsur jernih dan ikan asap melimpah, tetapi penutupan palang selatan menipiskan kayu perbaikan perahu."
		if bool(flags.get("bm_buku_publikasi_terbuka", false)):
			return "Dermaga Desa Pesisir: data lumut lumen dan mutu perairan beredar terbuka dari Akademi Cahaya dan Nimas; pembeli makin teliti memeriksa garam dan hasil tangkapan."
		return ""
	if canon_id == &"academy_shop" or title_key in ["ui_shop_academy", "ui_shop_kakademi"]:
		if bool(flags.get("bm3_ekologi_pulih_keras", false)):
			return "Koperasi Akademi Lumina: mutu lumut lumen dan herba meningkat tajam, namun stok botol kaca dan obat impor harus dihemat."
		if bool(flags.get("bm3_manifes_timur_terbuka", false)):
			return "Koperasi Akademi Lumina: salinan manifes Benua Timur dipelajari peneliti sambil menjaga pasokan obat lapangan tetap stabil."
		if bool(flags.get("bm_buku_publikasi_terbuka", false)):
			return "Koperasi Akademi Lumina: data lumut lumen dan mutu perairan beredar terbuka dari Akademi Cahaya dan Nimas; pembeli makin teliti memilih ramuan dan rempah."
		if bool(flags.get("bm_buku_protokol_terkendali", false)):
			return "Koperasi Akademi Lumina: protokol distribusi tenang Rektor Seno menjaga stok obat, eter, dan salep stabil tanpa lonjakan panik."
		if bool(flags.get("bm_kuil_rawat_warga", false)):
			return "Koperasi Akademi Lumina: laporan perawatan lentera dari perajin lima desa mulai masuk rutin ke meja peneliti, meski Rektor Seno tetap mewaspadai kebocoran serpihan."
		if bool(flags.get("bm_kuil_jaga_katedral", false)):
			return "Koperasi Akademi Lumina: gudang terpusat bersama Katedral Lumina membuat cadangan bahan kaca dan herba lentera kota stabil dan tercatat ketat."
		return ""
	if canon_id == &"capital_market" or title_key in ["ui_shop_capital", "ui_shop_ibu_kota"]:
		if bool(flags.get("bm3_manifes_timur_terbuka", false)):
			return "Pasar Agung Ibu Kota: pertukaran garam, kayu, dan obat timur berjalan terbuka sementara Serikat terpaksa membuka sebagian pembukuan gudang."
		if bool(flags.get("bm2_peti_bertanda_dilacak", false)):
			return "Pasar Agung Ibu Kota: neraca logistik istana disorot ketat sejak peti bertanda terungkap; pengadaan wol dan bijih dicatat ulang."
		if bool(flags.get("bm1_pajak_ditinjau_istana", false)):
			return "Pasar Agung Ibu Kota: perbendaharaan menahan potongan cukai lama Lumbung Barat selama pemeriksaan timbangan karung gandum."
		if bool(flags.get("bm3_ekologi_pulih_keras", false)):
			return "Pasar Agung Ibu Kota: gudang menahan sebagian jatah baja halus dan obat timur menyusul penutupan pengapalan kristal di selatan."
		if bool(flags.get("bm_nota_widya_diam", false)):
			return "Pasar Agung Ibu Kota: audit diam-diam Wakil Dewan Widya mengoreksi kontrak pengadaan tanpa kegaduhan pasar, meski pedagang mengeluhkan pemeriksaan pembukuan senyap."
		if bool(flags.get("bm_nota_bratasena_buka", false)):
			return "Pasar Agung Ibu Kota: Kapten Bratasena membuka temuan cap ganda secara terbuka; pemeriksaan muatan gerbang makin ketat namun lebih transparan."
		if bool(flags.get("bm_buku_protokol_terkendali", false)):
			return "Pasar Agung Ibu Kota: protokol distribusi tenang Rektor Seno menjaga stok obat dan salep di lapak Ibu Kota stabil tanpa lonjakan panik."
		if bool(flags.get("bm_sendaru_reformasi_cakra", false)):
			return "Pasar Agung Ibu Kota: reformasi kuota sukarela Pangeran Cakra meringankan beban pasokan gandum dan daging dari lumbung desa ke gudang Ibu Kota."
		if bool(flags.get("bm_sendaru_pasokan_gandewa", false)):
			return "Pasar Agung Ibu Kota: pengadaan darurat Benteng Sendaru dari Panglima Gandewa menaikkan permintaan logistik besi, paku, ransum, dan ternak."
		if bool(flags.get("bm_balai_mandiri_koperasi", false)):
			return "Pasar Agung Ibu Kota: kabar koperasi mandiri Balai Tapak Senja sampai ke lapak, dan pedagang kulit mulai menawar langsung ke pemburu."
		if bool(flags.get("bm_balai_piagam_garnisun", false)):
			return "Pasar Agung Ibu Kota: Piagam Garnisun mengikat Balai Tapak Senja pada pos perbatasan, dan kiriman baja serta paku ke Gerbang Kota dicatat ketat."
		return ""
	if canon_id == &"kgate_shop" or title_key in ["ui_shop_kgate", "ui_shop_gate"]:
		if bool(flags.get("bm_balai_mandiri_koperasi", false)):
			return "Lapak Gerbang Kota: koperasi mandiri Balai Tapak Senja menjual kulit buruan langsung ke desa, tetapi paku perawatan senjata di lapak ini makin langka."
		if bool(flags.get("bm_balai_piagam_garnisun", false)):
			return "Lapak Gerbang Kota: Piagam Garnisun mengalirkan baja dan paku ke Balai Tapak Senja, namun buruan desa lebih jarang karena pos perbatasan didahulukan."
		return ""
	if canon_id == &"meadow_shop" or title_key == "ui_shop_meadow":
		if bool(flags.get("bm1_pajak_ditinjau_istana", false)):
			return "Padang Angin: pelataran kincir Pak Joko menampung antrean gerobak gandum barat yang menunggu giliran pemeriksaan surat jalan."
		return ""
	return ""


## Catatan suasana singkat per lapak, mengikuti wilayah & progres dunia. Kosong bila tidak ada.
static func shop_mood_text(shop_id: StringName, title_key: String, gs: GameStateStore) -> String:
	var canon_id: StringName = canonical_shop_id(shop_id)
	if canon_id == &"city_auction":
		return ""
	var flags: Dictionary = gs.flags if gs != null else {}
	if _has_any_bm_flag(flags):
		var bm_mood: String = _branch_shop_mood_text(canon_id, title_key, gs, flags)
		if not bm_mood.is_empty():
			return _sanitize_ui_text(bm_mood)
	var road_safe: bool = bool(flags.get("boss_slaver_captain", false)) or bool(flags.get("supply_road_recovered", false))
	if canon_id == &"village_market" or title_key == "ui_shop_village":
		if road_safe:
			return "Kios Bu Sari: stok pulih sejak jalan selatan aman, gerobak dari kota kembali rutin singgah."
		return "Kios Bu Sari: rak masih tipis, gerobak dagang jarang berani lewat jalan selatan."
	if canon_id == &"village_smith" or title_key == "ui_shop_smith":
		if road_safe:
			return "Bengkel Pak Besi: sejak serbuan malam itu, warga antre menambal tombak ronda dan engsel pagar."
		return "Bengkel Pak Besi: bara tungku menyala sejak subuh, palu menempa mata cangkul warga."
	if canon_id == &"city_market" or title_key in ["ui_shop_city", "ui_shop_city_market", "ui_shop_kpasar"]:
		if bool(flags.get("boss_kryos", false)) or bool(flags.get("snow_braziers_blessed", false)):
			return "Pasar Kota: bijih dari utara masuk lagi, tapi cap Serikat Dagang tetap menentukan harga."
		return "Pasar Kota: cap Serikat Dagang menempel di tiap peti, pedagang kecil berbisik soal gandum yang ditahan."
	if canon_id == &"city_smith" or title_key == "ui_shop_city_smith":
		return "Pandai besi kota: bajanya bagus, tapi setiap karung bijih harus lewat izin Serikat."
	if canon_id == &"mercenary_bounty" or title_key == "ui_shop_bounty":
		if gs != null and int(gs.get_flag(&"bounties_completed", 0)) >= 3:
			return "Balai Pemburu Tapak Senja: Ketua Baskara mencatat setiap kontrak tuntas, papan tak pernah sepi."
		return "Balai Pemburu Tapak Senja: papan kontrak penuh, monster kian gelisah sejak kristal meredup."
	if canon_id == &"meadow_shop" or title_key == "ui_shop_meadow":
		if bool(flags.get("meadow_chimes_harmonized", false)) or bool(flags.get("meadow_darma_heard", false)):
			return "Padang Angin: lonceng angin kembali selaras, kafilah mau singgah lagi di dekat kincir."
		return "Padang Angin: kincir Pak Joko berderit pelan, pajak kincir terus naik dan kafilah jarang singgah."
	if canon_id == &"road_shop" or title_key == "ui_shop_road":
		return "Pos Jalan Raya: kafilah bertukar bekal sebelum melanjutkan perjalanan lintas wilayah."
	if canon_id == &"kgate_shop" or title_key == "ui_shop_kgate":
		return "Gerbang Kota Lumina: pos perbekalan cepat bagi pengawal dan pelintas gerbang."
	if canon_id == &"night_market" or title_key in ["ui_shop_night", "ui_shop_kbawah"]:
		return "Kota Bawah: lentera redup, barang datang dan pergi tanpa banyak pertanyaan."
	if canon_id == &"cathedral_sanctum" or title_key in ["ui_shop_cathedral", "ui_shop_kpermukiman"]:
		return "Katedral Cahaya: bekal pemulihan disiapkan para pendeta bagi peziarah dan penjaga."
	if canon_id == &"desa_pertanian_shop" or title_key == "ui_shop_desa_pertanian":
		return "Lumbung Desa Pertanian: gandum, wortel, dan kol segar baru dipanen dari ladang barat."
	if canon_id == &"desa_rempah_shop" or title_key == "ui_shop_desa_rempah":
		return "Lapak Desa Rempah: aroma herba kering dan madu hutan memenuhi rak kayu."
	if canon_id == &"desa_ternak_shop" or title_key == "ui_shop_desa_ternak":
		return "Lapak Kandang Desa Ternak: gulungan wol bersih dan kulit olahan siap dibawa kafilah."
	if canon_id == &"desa_pesisir_shop" or title_key == "ui_shop_desa_pesisir":
		return "Dermaga Desa Pesisir: garam laut dan ikan bakar masih hangat dari tungku pantai."
	if canon_id == &"academy_shop" or title_key in ["ui_shop_academy", "ui_shop_kakademi"]:
		return "Koperasi Akademi Lumina: stok eter dan herba murni disiapkan bagi para murid sihir."
	if canon_id == &"capital_market" or title_key in ["ui_shop_capital", "ui_shop_ibu_kota"]:
		return "Pasar Agung Ibu Kota: pusat pertemuan barang dagang dari seluruh penjuru Benua Lumina."
	if canon_id == &"snow_shop" or title_key == "ui_shop_snow":
		return "Puncak Beku: perbekalan hangat untuk menembus angin dingin pegunungan."
	return ""


## Memformat ringkasan harga beli, diskon Hari Pasar/Lelang, hadiah kontrak, atau nilai jual.
static func format_price_summary(mode: String, eff_price: int, base_price: int, can_afford: bool, is_discount: bool) -> String:
	if mode == "sell":
		return "Jual: +%d G" % maxi(0, eff_price)
	if mode == "bounty":
		return "Hadiah: +%d G" % maxi(0, eff_price)
	if mode == "free":
		return "Gratis"
	if mode == "unavailable" or eff_price <= 0:
		return "Tidak Dijual"
	if is_discount and base_price > eff_price:
		var pct: int = clampi(roundi((1.0 - float(eff_price) / float(base_price)) * 100.0), 1, 99)
		return "%d G (Asli %d G -%d%%)%s" % [eff_price, base_price, pct, "" if can_afford else " · Kurang"]
	return "Harga: %d G%s" % [eff_price, "" if can_afford else " · Emas kurang"]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if backdrop != null:
		backdrop.color = BACKDROP_COLOR
	if scroll_box != null:
		scroll_box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	close_btn.tooltip_text = tr("ui_close")
	tab_buy.text = tr("ui_shop_buy")
	tab_sell.text = tr("ui_shop_sell")
	tab_buy.focus_mode = Control.FOCUS_ALL
	tab_sell.focus_mode = Control.FOCUS_ALL
	inspect_action_btn.focus_mode = Control.FOCUS_ALL
	close_btn.focus_mode = Control.FOCUS_ALL
	_setup_close_button_feedback()
	_build_compact_styles()
	_wrap_inspect_desc_in_scroll()
	GrimoireOrnaments.attach_panel_vines(root_panel, panel, true)

	close_btn.pressed.connect(_close)
	tab_buy.pressed.connect(_on_buy_tab_pressed)
	tab_sell.pressed.connect(_on_sell_tab_pressed)
	inspect_action_btn.pressed.connect(_activate_selected_row)
	if EventsBus.ref != null:
		EventsBus.ref.shop_requested.connect(_on_shop_requested)


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	_disconnect_if_connected(close_btn.pressed, _close)
	_disconnect_if_connected(close_btn.mouse_entered, _refresh_close_btn_visual)
	_disconnect_if_connected(close_btn.mouse_exited, _refresh_close_btn_visual)
	_disconnect_if_connected(close_btn.focus_entered, _refresh_close_btn_visual)
	_disconnect_if_connected(close_btn.focus_exited, _refresh_close_btn_visual)
	_disconnect_if_connected(close_btn.button_down, _refresh_close_btn_visual)
	_disconnect_if_connected(close_btn.button_up, _refresh_close_btn_visual)
	_disconnect_if_connected(tab_buy.pressed, _on_buy_tab_pressed)
	_disconnect_if_connected(tab_sell.pressed, _on_sell_tab_pressed)
	_disconnect_if_connected(inspect_action_btn.pressed, _activate_selected_row)
	if EventsBus.ref != null:
		_disconnect_if_connected(EventsBus.ref.shop_requested, _on_shop_requested)


func _setup_close_button_feedback() -> void:
	if close_btn == null:
		return
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.mouse_entered.connect(_refresh_close_btn_visual)
	close_btn.mouse_exited.connect(_refresh_close_btn_visual)
	close_btn.focus_entered.connect(_refresh_close_btn_visual)
	close_btn.focus_exited.connect(_refresh_close_btn_visual)
	close_btn.button_down.connect(_refresh_close_btn_visual)
	close_btn.button_up.connect(_refresh_close_btn_visual)
	_refresh_close_btn_visual()


func _refresh_close_btn_visual() -> void:
	if close_btn == null:
		return
	close_btn.pivot_offset = Vector2.ZERO
	close_btn.pivot_offset_ratio = Vector2(0.5, 0.5)
	if close_btn.button_pressed:
		close_btn.modulate = Color(0.86, 0.82, 0.78, 1.0)
		close_btn.scale = Vector2(0.92, 0.92)
	elif close_btn.is_hovered() or close_btn.has_focus():
		close_btn.modulate = Color(1.14, 1.10, 1.04, 1.0)
		close_btn.scale = Vector2(1.06, 1.06)
	else:
		close_btn.modulate = Color.WHITE
		close_btn.scale = Vector2.ONE


func _disconnect_if_connected(sig: Signal, cb: Callable) -> void:
	if sig.is_connected(cb):
		sig.disconnect(cb)


func _build_compact_styles() -> void:
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		var base_sb: StyleBox = get_theme_stylebox(st, "Button")
		if base_sb != null:
			var dup_sb: StyleBox = base_sb.duplicate()
			dup_sb.content_margin_left = 8.0
			dup_sb.content_margin_right = 8.0
			dup_sb.content_margin_top = 5.0 if st == "pressed" else 4.0
			dup_sb.content_margin_bottom = 4.0 if st == "pressed" else 5.0
			_row_btn_styles[st] = dup_sb
	_card_style_normal = _make_card_style("ParchmentPanel")
	_card_style_sel = _make_card_style("SlotPanel")
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		var pri_sb: StyleBox = get_theme_stylebox(st, "PrimaryButton")
		if pri_sb != null:
			var dup_pri: StyleBox = pri_sb.duplicate()
			dup_pri.content_margin_left = 12.0
			dup_pri.content_margin_right = 12.0
			dup_pri.content_margin_top = 5.0 if st == "pressed" else 4.0
			dup_pri.content_margin_bottom = 4.0 if st == "pressed" else 5.0
			inspect_action_btn.add_theme_stylebox_override(st, dup_pri)
	if inspect_price != null:
		var price_box: PanelContainer = inspect_price.get_parent() as PanelContainer
		if price_box != null:
			var price_sb: StyleBoxFlat = StyleBoxFlat.new()
			price_sb.bg_color = Color(0.890, 0.845, 0.745, 0.72)
			price_sb.border_color = Color(0.55, 0.43, 0.24, 0.62)
			price_sb.set_border_width_all(1)
			price_sb.set_corner_radius_all(3)
			price_sb.content_margin_left = 10.0
			price_sb.content_margin_top = 6.0
			price_sb.content_margin_right = 10.0
			price_sb.content_margin_bottom = 6.0
			price_box.add_theme_stylebox_override("panel", price_sb)


## Membungkus InspectDesc dalam ScrollContainer agar asal-usul jimat/makanan tidak terpotong di 480x270.
func _wrap_inspect_desc_in_scroll() -> void:
	if inspect_desc == null or _inspect_desc_scroll != null:
		return
	var parent_box: Node = inspect_desc.get_parent()
	if parent_box == null or parent_box is ScrollContainer:
		return
	var idx: int = inspect_desc.get_index()
	var sc: ScrollContainer = ScrollContainer.new()
	sc.name = "InspectDescScroll"
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.follow_focus = false
	parent_box.remove_child(inspect_desc)
	parent_box.add_child(sc)
	parent_box.move_child(sc, idx)
	sc.add_child(inspect_desc)
	inspect_desc.owner = self
	inspect_desc.unique_name_in_owner = true
	inspect_desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspect_desc.size_flags_vertical = Control.SIZE_FILL
	inspect_desc.clip_text = false
	inspect_desc.max_lines_visible = -1
	inspect_desc.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	inspect_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspect_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inspect_desc_scroll = sc


func _make_card_style(variation: String) -> StyleBox:
	var base_sb: StyleBox = get_theme_stylebox("panel", variation)
	if base_sb == null:
		return null
	var dup_sb: StyleBox = base_sb.duplicate()
	dup_sb.content_margin_left = 11.0
	dup_sb.content_margin_right = 9.0
	dup_sb.content_margin_top = 6.0
	dup_sb.content_margin_bottom = 6.0
	return dup_sb


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
		return
	var focused: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if event.is_action_pressed(&"ui_focus_next"):
		get_viewport().set_input_as_handled()
		_step_zone_focus(1)
		return
	if event.is_action_pressed(&"ui_focus_prev"):
		get_viewport().set_input_as_handled()
		_step_zone_focus(-1)
		return
	if event.is_action_pressed(&"ui_left"):
		get_viewport().set_input_as_handled()
		_follow_focus_neighbor(focused, SIDE_LEFT)
		return
	if event.is_action_pressed(&"ui_right"):
		get_viewport().set_input_as_handled()
		_follow_focus_neighbor(focused, SIDE_RIGHT)
		return
	if event.is_action_pressed(&"ui_up"):
		get_viewport().set_input_as_handled()
		if focused == tab_buy or focused == tab_sell or focused == close_btn or focused == inspect_action_btn:
			_follow_focus_neighbor(focused, SIDE_TOP)
		elif not _row_entries.is_empty() and _selected_idx == 0 and _is_row_button(focused):
			var active_tab: Button = tab_buy if _mode == "buy" else tab_sell
			_grab_focus_safe(active_tab)
		else:
			_move_selection(-1)
		return
	if event.is_action_pressed(&"ui_down"):
		get_viewport().set_input_as_handled()
		if focused == tab_buy or focused == tab_sell or focused == close_btn or focused == inspect_action_btn:
			_follow_focus_neighbor(focused, SIDE_BOTTOM)
		else:
			_move_selection(1)
		return
	if event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		if focused == tab_buy:
			_on_buy_tab_pressed()
		elif focused == tab_sell:
			_on_sell_tab_pressed()
		elif focused == close_btn:
			_close()
		else:
			_activate_selected_row()
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo:
			match kev.keycode:
				KEY_W:
					get_viewport().set_input_as_handled()
					_move_selection(-1)
				KEY_S:
					get_viewport().set_input_as_handled()
					_move_selection(1)
				KEY_Q:
					get_viewport().set_input_as_handled()
					if _mode != "buy":
						_switch_mode("buy")
				KEY_E:
					get_viewport().set_input_as_handled()
					if _mode != "sell":
						_switch_mode("sell")
				KEY_TAB:
					get_viewport().set_input_as_handled()
					_switch_mode("sell" if _mode == "buy" else "buy")
	elif event is InputEventJoypadButton:
		var jb: InputEventJoypadButton = event as InputEventJoypadButton
		if jb.pressed:
			if jb.button_index == JOY_BUTTON_LEFT_SHOULDER and _mode != "buy":
				get_viewport().set_input_as_handled()
				_switch_mode("buy")
			elif jb.button_index == JOY_BUTTON_RIGHT_SHOULDER and _mode != "sell":
				get_viewport().set_input_as_handled()
				_switch_mode("sell")


func _can_open_modal() -> bool:
	if not visible and get_tree() != null and get_tree().paused:
		return false
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return false
	if StoryManager.ref != null and (StoryManager.ref.is_modal_open() or StoryManager.ref.is_in_cutscene()):
		return false
	if SceneService.ref != null and SceneService.ref.is_busy():
		return false
	var ui_layer: Node = get_parent()
	if ui_layer != null:
		var ts: CanvasItem = ui_layer.get_node_or_null(^"TitleScreen") as CanvasItem
		if ts != null and ts.visible:
			return false
		var sm: Node = ui_layer.get_node_or_null(^"StoryManager")
		if sm != null:
			var cm: CanvasItem = sm.get(&"_choice_modal") as CanvasItem
			if cm != null and cm.visible:
				return false
	return true


const SHOP_TITLE_FALLBACKS_BY_KEY: Dictionary = {
	"ui_shop_village": "Pasar Desa Lumina",
	"shop_village_title": "Pasar Desa Lumina",
	"ui_shop_smith": "Tempa Besi Darma",
	"ui_shop_meadow": "Perbekalan Padang Angin",
	"ui_shop_road": "Perbekalan Jalan Raya",
	"ui_shop_city": "Pasar Raya Kota Lumina",
	"ui_shop_city_market": "Pasar Raya Kota Lumina",
	"ui_shop_kpasar": "Pasar Raya Kota Lumina",
	"ui_shop_city_smith": "Pandai Besi Kota Lumina",
	"ui_shop_night": "Pasar Malam Kota Bawah",
	"ui_shop_kbawah": "Pasar Malam Kota Bawah",
	"ui_shop_cathedral": "Perbekalan Suci Katedral",
	"ui_shop_kpermukiman": "Perbekalan Suci Katedral",
	"ui_shop_kgate": "Perbekalan Gerbang Kota",
	"ui_shop_auction": "Balai Lelang Serikat",
	"ui_shop_bounty": "Papan Kontrak Tentara Bayaran",
	"ui_shop_arena": "Koperasi Gelanggang Kota Bawah",
	"ui_shop_desa_pertanian": "Lapak Lumbung Desa Pertanian",
	"ui_shop_desa_rempah": "Kios Herba Desa Rempah",
	"ui_shop_desa_ternak": "Lapak Kandang Desa Ternak",
	"ui_shop_desa_pesisir": "Dermaga Niaga Desa Pesisir",
	"ui_shop_academy": "Koperasi Akademi Cahaya",
	"ui_shop_kakademi": "Koperasi Akademi Cahaya",
	"ui_shop_capital": "Pasar Agung Ibu Kota",
	"ui_shop_ibu_kota": "Pasar Agung Ibu Kota",
	"ui_shop_snow": "Perbekalan Puncak Beku",
}

const SHOP_TITLE_FALLBACKS_BY_ID: Dictionary = {
	&"village_market": "Pasar Desa Lumina",
	&"village_shop": "Pasar Desa Lumina",
	&"village": "Pasar Desa Lumina",
	&"village_inn": "Pasar Desa Lumina",
	&"village_smith": "Tempa Besi Darma",
	&"blacksmith": "Tempa Besi Darma",
	&"meadow_shop": "Perbekalan Padang Angin",
	&"meadow_market": "Perbekalan Padang Angin",
	&"meadow": "Perbekalan Padang Angin",
	&"road_shop": "Perbekalan Jalan Raya",
	&"road_market": "Perbekalan Jalan Raya",
	&"road_inn": "Perbekalan Jalan Raya",
	&"road": "Perbekalan Jalan Raya",
	&"city_market": "Pasar Raya Kota Lumina",
	&"city_shop": "Pasar Raya Kota Lumina",
	&"kpasar_shop": "Pasar Raya Kota Lumina",
	&"kpasar_market": "Pasar Raya Kota Lumina",
	&"kpasar": "Pasar Raya Kota Lumina",
	&"city_smith": "Pandai Besi Kota Lumina",
	&"kpasar_smith": "Pandai Besi Kota Lumina",
	&"night_market": "Pasar Malam Kota Bawah",
	&"kbawah_shop": "Pasar Malam Kota Bawah",
	&"kbawah_market": "Pasar Malam Kota Bawah",
	&"kbawah": "Pasar Malam Kota Bawah",
	&"cathedral_sanctum": "Perbekalan Suci Katedral",
	&"cathedral_shop": "Perbekalan Suci Katedral",
	&"kpermukiman_shop": "Perbekalan Suci Katedral",
	&"kpermukiman_market": "Perbekalan Suci Katedral",
	&"kpermukiman": "Perbekalan Suci Katedral",
	&"kgate_shop": "Perbekalan Gerbang Kota",
	&"kgate_market": "Perbekalan Gerbang Kota",
	&"gate_shop": "Perbekalan Gerbang Kota",
	&"kgate": "Perbekalan Gerbang Kota",
	&"city_auction": "Balai Lelang Serikat",
	&"kpasar_auction": "Balai Lelang Serikat",
	&"auction_shop": "Balai Lelang Serikat",
	&"mercenary_bounty": "Papan Kontrak Tentara Bayaran",
	&"bounty_shop": "Papan Kontrak Tentara Bayaran",
	&"arena_master": "Koperasi Gelanggang Kota Bawah",
	&"arena_shop": "Koperasi Gelanggang Kota Bawah",
	&"musafir_kelana": "Kafilah Musafir Kelana",
	&"desa_pertanian_shop": "Lapak Lumbung Desa Pertanian",
	&"desa_pertanian_market": "Lapak Lumbung Desa Pertanian",
	&"desa_pertanian": "Lapak Lumbung Desa Pertanian",
	&"pertanian_shop": "Lapak Lumbung Desa Pertanian",
	&"farm_shop": "Lapak Lumbung Desa Pertanian",
	&"new_west_shop": "Lapak Lumbung Desa Pertanian",
	&"desa_rempah_shop": "Kios Herba Desa Rempah",
	&"desa_rempah_market": "Kios Herba Desa Rempah",
	&"desa_rempah": "Kios Herba Desa Rempah",
	&"rempah_shop": "Kios Herba Desa Rempah",
	&"herb_shop": "Kios Herba Desa Rempah",
	&"spice_shop": "Kios Herba Desa Rempah",
	&"new_central_shop": "Kios Herba Desa Rempah",
	&"desa_ternak_shop": "Lapak Kandang Desa Ternak",
	&"desa_ternak_market": "Lapak Kandang Desa Ternak",
	&"desa_ternak": "Lapak Kandang Desa Ternak",
	&"ternak_shop": "Lapak Kandang Desa Ternak",
	&"livestock_shop": "Lapak Kandang Desa Ternak",
	&"new_east_shop": "Lapak Kandang Desa Ternak",
	&"desa_pesisir_shop": "Dermaga Niaga Desa Pesisir",
	&"desa_pesisir_market": "Dermaga Niaga Desa Pesisir",
	&"desa_pesisir": "Dermaga Niaga Desa Pesisir",
	&"pesisir_shop": "Dermaga Niaga Desa Pesisir",
	&"coastal_shop": "Dermaga Niaga Desa Pesisir",
	&"fishing_shop": "Dermaga Niaga Desa Pesisir",
	&"new_south_shop": "Dermaga Niaga Desa Pesisir",
	&"academy_shop": "Koperasi Akademi Cahaya",
	&"academy_market": "Koperasi Akademi Cahaya",
	&"kakademi_shop": "Koperasi Akademi Cahaya",
	&"kakademi_market": "Koperasi Akademi Cahaya",
	&"kakademi": "Koperasi Akademi Cahaya",
	&"akademi_shop": "Koperasi Akademi Cahaya",
	&"capital_market": "Pasar Agung Ibu Kota",
	&"ibu_kota_shop": "Pasar Agung Ibu Kota",
	&"ibu_kota_market": "Pasar Agung Ibu Kota",
	&"ibu_kota": "Pasar Agung Ibu Kota",
	&"capital_shop": "Pasar Agung Ibu Kota",
	&"capital": "Pasar Agung Ibu Kota",
	&"royal_market": "Pasar Agung Ibu Kota",
	&"royal_shop": "Pasar Agung Ibu Kota",
	&"snow_shop": "Perbekalan Puncak Beku",
	&"snow_market": "Perbekalan Puncak Beku",
	&"snow": "Perbekalan Puncak Beku",
}


static func resolve_shop_title(shop_id: StringName, title_key: String, fallback_label: String = "") -> String:
	var canon_id: StringName = canonical_shop_id(shop_id)
	var raw: String = title_key.strip_edges()
	if not raw.is_empty():
		var translated: String = TranslationServer.translate(raw)
		if translated != raw or not raw.contains("_"):
			return _sanitize_ui_text(translated)
		var by_key: String = str(SHOP_TITLE_FALLBACKS_BY_KEY.get(raw, ""))
		if not by_key.is_empty():
			return by_key
	var by_id: String = str(SHOP_TITLE_FALLBACKS_BY_ID.get(shop_id, SHOP_TITLE_FALLBACKS_BY_ID.get(canon_id, "")))
	if not by_id.is_empty():
		return by_id
	var clean_fb: String = fallback_label.strip_edges()
	if not clean_fb.is_empty() and not clean_fb.contains("_"):
		return _sanitize_ui_text(clean_fb)
	return "Toko & Perdagangan"


func _resolve_shop_title(shop_id: StringName, title_key: String) -> String:
	return ShopMenu.resolve_shop_title(shop_id, title_key)


func open_shop(shop_id: StringName, title_key: String, item_ids: Array[StringName] = []) -> void:
	_on_shop_requested(shop_id, title_key, item_ids)


func _on_shop_requested(shop_id: StringName, title_key: String, item_ids: Array[StringName]) -> void:
	var canon_id: StringName = canonical_shop_id(shop_id)
	if canon_id == &"caravan":
		var gs_car: GameStateStore = GameStateStore.ref
		var origin_id: StringName = WorldLayout.id_from_path(gs_car.current_map) if gs_car != null else &"village"
		if CaravanModal.ref != null and CaravanModal.ref.has_method(&"open_for_origin"):
			CaravanModal.ref.open_for_origin(origin_id)
		elif EventsBus.ref != null:
			EventsBus.ref.caravan_requested.emit(origin_id, "")
		return
	if not _can_open_modal():
		return
	_shop_id = canon_id
	_shop_title_key = title_key
	title_label.text = _resolve_shop_title(shop_id, title_key)
	var def_catalog: Array[StringName] = default_catalog_for_shop(canon_id)
	if item_ids.is_empty() and not def_catalog.is_empty():
		_shop_items = def_catalog.duplicate()
	else:
		_shop_items = item_ids.duplicate()
	# Pita Merah Mila adalah peninggalan pribadi (diterima di makam Mila), tidak pernah dijual.
	_shop_items.erase(&"mila_ribbon")
	var gs: GameStateStore = GameStateStore.ref
	if _shop_items.has(&"potion") and not _shop_items.has(&"antidote"):
		_shop_items.append(&"antidote")
	if canon_id == &"village_market" or title_key == "ui_shop_village":
		for vloc: StringName in [&"wood", &"honey"]:
			if not _shop_items.has(vloc):
				_shop_items.append(vloc)
		if gs != null and (bool(gs.flags.get("boss_slaver_captain", false)) or bool(gs.flags.get("supply_road_recovered", false))):
			for vid: StringName in [&"hi_potion", &"ether"]:
				if not _shop_items.has(vid):
					_shop_items.append(vid)
	elif canon_id == &"city_market" or title_key in ["ui_shop_city", "ui_shop_city_market", "ui_shop_kpasar"]:
		for cloc: StringName in [&"nails", &"ore"]:
			if not _shop_items.has(cloc):
				_shop_items.append(cloc)
		for cid: StringName in [&"wind_ring", &"swamp_amulet"]:
			if not _shop_items.has(cid):
				_shop_items.append(cid)
		if gs != null and (bool(gs.flags.get("boss_kryos", false)) or bool(gs.flags.get("snow_braziers_blessed", false))):
			for nid: StringName in [&"ore", &"shard"]:
				if not _shop_items.has(nid):
					_shop_items.append(nid)
	elif canon_id == &"village_smith" or title_key == "ui_shop_smith":
		if not _shop_items.has(&"wood_axe"):
			_shop_items.insert(0, &"wood_axe")
	elif canon_id == &"mercenary_bounty" or title_key == "ui_shop_bounty":
		for mid: StringName in [&"antidote", &"garrison_crest", &"wind_feather"]:
			if not _shop_items.has(mid):
				_shop_items.append(mid)
	elif canon_id == &"meadow_shop" or title_key == "ui_shop_meadow":
		if not _shop_items.has(&"wind_feather"):
			_shop_items.append(&"wind_feather")
		if gs != null and (bool(gs.flags.get("meadow_chimes_harmonized", false)) or bool(gs.flags.get("meadow_darma_heard", false))):
			for mwid: StringName in [&"wind_ring", &"grilled_fish"]:
				if not _shop_items.has(mwid):
					_shop_items.append(mwid)
	elif canon_id == &"city_smith" or title_key == "ui_shop_city_smith":
		if not _shop_items.has(&"vanguard_crest"):
			_shop_items.append(&"vanguard_crest")
	elif canon_id == &"academy_shop" or title_key in ["ui_shop_academy", "ui_shop_kakademi"]:
		if not _shop_items.has(&"star_signet"):
			_shop_items.append(&"star_signet")
	elif canon_id == &"capital_market" or title_key in ["ui_shop_capital", "ui_shop_ibu_kota"]:
		if not _shop_items.has(&"vanguard_crest"):
			_shop_items.append(&"vanguard_crest")
	_mode = "buy"
	_selected_idx = 0
	if scroll_box != null:
		scroll_box.scroll_vertical = 0
	HitStop.cancel()
	visible = true
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_refresh_close_btn_visual()
	_rebuild()
	_grab_initial_shop_focus()
	_play_open_tween()


func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if root_panel == null:
		return
	root_panel.pivot_offset = Vector2.ZERO
	root_panel.pivot_offset_ratio = Vector2(0.5, 0.5)
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		root_panel.scale = Vector2.ONE
		root_panel.modulate.a = 1.0
		if backdrop != null:
			backdrop.modulate.a = 1.0
		return
	root_panel.scale = MODAL_OPEN_SCALE
	root_panel.modulate.a = 0.0
	if backdrop != null:
		backdrop.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_ignore_time_scale(true)
	_open_tween.set_parallel(true)
	_open_tween.tween_property(root_panel, "scale", Vector2.ONE, MODAL_OPEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(root_panel, "modulate:a", 1.0, MODAL_OPEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if backdrop != null:
		_open_tween.tween_property(backdrop, "modulate:a", 1.0, MODAL_OPEN_DUR).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _close() -> void:
	if not visible:
		return
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if root_panel != null:
		root_panel.scale = Vector2.ONE
		root_panel.modulate = Color.WHITE
	if backdrop != null:
		backdrop.modulate = Color.WHITE
	_refresh_close_btn_visual()
	visible = false
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = false


func _on_buy_tab_pressed() -> void:
	_switch_mode("buy")


func _on_sell_tab_pressed() -> void:
	_switch_mode("sell")


func _switch_mode(m: String) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_mode = m
	_selected_idx = 0
	_rebuild()
	_grab_initial_shop_focus()


func _style_tabs() -> void:
	var canon_id: StringName = canonical_shop_id(_shop_id)
	if canon_id == &"city_auction":
		tab_buy.text = tr("ui_auction_lots")
	elif canon_id == &"mercenary_bounty":
		tab_buy.text = tr("ui_bounty_tab")
	elif canon_id == &"arena_master":
		tab_buy.text = tr("ui_arena_tab")
	else:
		tab_buy.text = tr("ui_shop_buy")
	tab_sell.text = tr("ui_shop_sell")
	tab_buy.theme_type_variation = &"TabOn" if _mode == "buy" else &"TabOff"
	tab_sell.theme_type_variation = &"TabOn" if _mode == "sell" else &"TabOff"


func _rebuild() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and gs.economy_sim != null:
		gs.economy_sim.try_daily_reset(gs.world_day, gs.play_time_sec)
	var canon_id: StringName = canonical_shop_id(_shop_id)
	_style_tabs()
	var show_pc_hint: bool = gs == null or not gs.is_touch_enabled()
	if _hint_glyph_row != null:
		_hint_glyph_row.visible = show_pc_hint
		if hint_label != null:
			hint_label.visible = false
	elif hint_label != null:
		hint_label.visible = show_pc_hint
	var gold_val: int = gs.gold if gs != null else 0
	if canon_id == &"arena_master" and gs != null:
		var wins: int = int(gs.get_flag(&"arena_wins", 0))
		gold_label.text = "%s: %d G · %s: %d" % [tr("ui_gold"), gold_val, tr("ui_arena_wins"), wins]
	elif canon_id == &"mercenary_bounty" and gs != null:
		var done_cnt: int = int(gs.get_flag(&"bounties_completed", 0))
		gold_label.text = "%s: %d G · %s: %d" % [tr("ui_gold"), gold_val, tr("ui_bounty_done"), done_cnt]
	elif is_market_discount_active(gs):
		gold_label.text = "%s: %d G · %s" % [tr("ui_gold"), gold_val, tr("ui_shop_market_day_tag")]
	else:
		gold_label.text = "%s: %d G" % [tr("ui_gold"), gold_val]

	for ch: Node in list_box.get_children():
		list_box.remove_child(ch)
		ch.queue_free()
	_row_entries.clear()

	var econ: Object = _economy_sim(gs)
	if econ != null and gs != null and econ.has_method(&"set_narrative_flags"):
		econ.call(&"set_narrative_flags", gs.flags)
	var reg_id: StringName = _active_region_id(gs)
	var has_tax_exempt: bool = _has_tax_exemption(gs)
	if _mode == "buy":
		var base_mood: String = shop_mood_text(canon_id, _shop_title_key, gs)
		var include_tax_note: bool = not base_mood.contains("-5%") and not base_mood.contains("-10%")
		var econ_mood: String = _build_economy_mood_note(gs, econ, reg_id, has_tax_exempt, include_tax_note) if is_regular_market_shop() else ""
		var combined_mood: String = base_mood
		if not econ_mood.is_empty():
			combined_mood = ("%s %s" % [base_mood, econ_mood]) if not base_mood.is_empty() else econ_mood
		_add_mood_header(combined_mood)
	else:
		var econ_mood_sell: String = _build_economy_mood_note(gs, econ, reg_id, has_tax_exempt, true) if is_regular_market_shop() else ""
		if not econ_mood_sell.is_empty():
			_add_mood_header(econ_mood_sell)

	if _mode == "buy" and gs != null:
		if canon_id == &"city_auction":
			_build_auction_rows(gs)
		else:
			if canon_id == &"mercenary_bounty":
				_build_bounty_rows(gs)
			elif canon_id == &"arena_master":
				_build_arena_rows(gs)
			for id: StringName in _shop_items:
				var base_p: int = ItemDatabase.buy_price(id)
				var price: int = effective_buy_price(gs, id)
				var info: Dictionary = inspect_info_for_entry(id, gs)
				var owned_gear: bool = bool(info["owned_gear"])
				var equipped_gear: bool = bool(info.get("equipped_gear", false))
				var owned_cnt: int = int(info["owned_count"])
				var sellable: bool = base_p > 0 and price > 0
				var is_comm: bool = is_regular_market_shop() and _is_trade_commodity(gs, id)
				var stock: int = -1
				var supply_tag: Dictionary = {}
				if is_comm and econ != null:
					if econ.has_method(&"get_shop_stock"):
						stock = int(econ.call(&"get_shop_stock", reg_id, id))
					if econ.has_method(&"get_supply_tag"):
						var tag_var: Variant = econ.call(&"get_supply_tag", reg_id, id, gs.flags)
						if tag_var is Dictionary:
							supply_tag = tag_var as Dictionary
				var out_of_stock: bool = is_comm and stock == 0
				var is_disc: bool = sellable and price < base_p
				var can_buy: bool = sellable and (not owned_gear) and (not out_of_stock) and gs.gold >= price
				var btn_txt: String = ""
				if equipped_gear:
					btn_txt = tr("ui_equipped")
				elif owned_gear:
					btn_txt = tr("ui_owned")
				elif out_of_stock:
					btn_txt = "Habis"
				elif not sellable:
					btn_txt = "Tidak Dijual"
				else:
					btn_txt = "%s (%d G)" % [tr("ui_shop_buy"), price]
				var sub_txt: String = ""
				var sub_col: Color = COL_MUTED
				if equipped_gear:
					sub_txt = tr("ui_equipped")
				elif owned_gear:
					sub_txt = tr("ui_owned")
				elif out_of_stock:
					sub_txt = "Habis hari ini (tunggu kafilah)"
					sub_col = COL_LOSS
				elif not sellable:
					sub_txt = "Tidak dijual di toko"
				elif is_comm:
					var tag_lbl: String = str(supply_tag.get("label", supply_tag.get("short", "")))
					var tag_lvl: int = int(supply_tag.get("level", 0))
					var tag_disr: bool = bool(supply_tag.get("is_disrupted", false))
					if stock >= 0:
						sub_txt = ("Stok %d · %s" % [stock, tag_lbl]) if not tag_lbl.is_empty() else ("Stok %d · Tas: %d" % [stock, owned_cnt])
					elif not tag_lbl.is_empty():
						sub_txt = "%s · Tas: %d" % [tag_lbl, owned_cnt]
					else:
						sub_txt = "Di tas: %d" % owned_cnt
					if tag_disr or tag_lvl < 0 or price > base_p:
						sub_col = COL_LOSS
					elif is_disc or tag_lvl > 0:
						sub_col = COL_GAIN
				elif is_disc:
					sub_txt = ("-15%% Hari Pasar · Tas: %d" % owned_cnt) if ItemDatabase.get_item(id) != null else "-15% Hari Pasar"
					sub_col = COL_GAIN
				elif ItemDatabase.get_item(id) != null:
					sub_txt = "Di tas: %d" % owned_cnt
				else:
					sub_txt = str(info["delta_text"])
				var buy_meta: Dictionary = info.duplicate()
				buy_meta["price_mode"] = "buy" if sellable else "unavailable"
				buy_meta["eff_price"] = price
				buy_meta["base_price"] = base_p
				buy_meta["is_discount"] = is_disc
				buy_meta["can_afford"] = sellable and (not out_of_stock) and gs.gold >= price
				buy_meta["sub"] = sub_txt
				buy_meta["sub_col"] = sub_col
				if out_of_stock:
					buy_meta["delta_text"] = "Habis hari ini (tunggu kafilah)"
					buy_meta["delta_sign"] = -1
				_add_row(id, ItemDatabase.display_name(id), btn_txt, not can_buy, func() -> void: _on_buy(id), buy_meta)
	elif gs != null:
		for k: Variant in gs.inventory.keys():
			var qty: int = int(gs.inventory[k])
			if qty <= 0:
				continue
			var id: StringName = StringName(str(k))
			var base_sp: int = ItemDatabase.sell_price(id)
			var sp: int = effective_sell_price(gs, id)
			if sp <= 0:
				continue
			var s_info: Dictionary = inspect_info_for_entry(id, gs)
			var sell_meta: Dictionary = s_info.duplicate()
			var sub_s: String = "Stok: x%d" % qty
			var sub_s_col: Color = COL_MUTED
			if is_regular_market_shop() and _is_trade_commodity(gs, id) and econ != null:
				var stag: Dictionary = {}
				if econ.has_method(&"get_supply_tag"):
					var stag_var: Variant = econ.call(&"get_supply_tag", reg_id, id, gs.flags)
					if stag_var is Dictionary:
						stag = stag_var as Dictionary
				var stag_lbl: String = str(stag.get("label", stag.get("short", "")))
				var stag_lvl: int = int(stag.get("level", 0))
				var stag_disr: bool = bool(stag.get("is_disrupted", false))
				var rem_quota: int = int(econ.call(&"get_remaining_bonus_quota", reg_id, id)) if econ.has_method(&"get_remaining_bonus_quota") else 0
				if stag_disr or stag_lvl < 0 or sp > base_sp:
					var lead_lbl: String = stag_lbl if not stag_lbl.is_empty() else "Mendesak"
					sub_s = "%s · Kuota bonus %d/4" % [lead_lbl, rem_quota]
					sub_s_col = COL_GAIN
				elif not stag_lbl.is_empty():
					sub_s = "%s · Tas: x%d" % [stag_lbl, qty]
					sub_s_col = COL_LOSS if sp < base_sp else COL_MUTED
				if reg_id == &"kpasar":
					var desc_base: String = str(sell_meta.get("desc", ""))
					var tax_detail_note: String = _kpasar_tax_detail_note(gs, has_tax_exempt)
					if not tax_detail_note.is_empty():
						sell_meta["desc"] = ("%s\n%s" % [desc_base, tax_detail_note]) if not desc_base.is_empty() else tax_detail_note
					if has_tax_exempt:
						sub_s = "%s · Bebas Pungutan" % sub_s
						sub_s_col = COL_GAIN
					else:
						var tax_m: float = _guild_tax_mult_for(gs)
						var tax_pct: int = int(round((1.0 - tax_m) * 100.0))
						if tax_pct > 0:
							sub_s = "%s · Pungutan -%d%%" % [sub_s, tax_pct]
							if tax_m >= 0.94:
								sub_s_col = COL_GAIN
							elif sub_s_col == COL_MUTED:
								sub_s_col = COL_LOSS
			sell_meta["price_mode"] = "sell"
			sell_meta["eff_price"] = sp
			sell_meta["base_price"] = base_sp
			sell_meta["is_discount"] = false
			sell_meta["can_afford"] = true
			sell_meta["sub"] = sub_s
			sell_meta["sub_col"] = sub_s_col
			_add_row(id, "%s x%d" % [ItemDatabase.display_name(id), qty], "%s (+%d G)" % [tr("ui_shop_sell"), sp], false, func() -> void: _on_sell(id), sell_meta)

	if _row_entries.is_empty():
		_add_empty_card()
		_clear_inspector()
	else:
		_selected_idx = clampi(_selected_idx, 0, _row_entries.size() - 1)
		_select_row(_selected_idx, false)
	_wire_shop_focus()
	_restore_focus_after_rebuild()


static func _auction_cycle(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	return int(floor((float(maxi(1, gs.world_day) - 1) * 24.0 + clampf(gs.world_hour, 0.0, 23.999)) / 6.0))


## Memangkas seluruh flag lelang siklus lama (auc_<old_cyc>_<slot>) agar gs.flags tetap O(1).
static func prune_old_auction_flags(gs: GameStateStore) -> void:
	if gs == null or gs.flags.is_empty():
		return
	var cur_cyc: int = _auction_cycle(gs)
	var stale_keys: Array[Variant] = []
	var active_slots: Dictionary = {}
	for raw_k: Variant in gs.flags.keys():
		var ks: String = str(raw_k)
		if not ks.begins_with("auc_"):
			continue
		var parts: PackedStringArray = ks.split("_")
		if parts.size() != 3 or not parts[1].is_valid_int() or not parts[2].is_valid_int():
			stale_keys.append(raw_k)
			continue
		var old_cyc: int = parts[1].to_int()
		var slot_idx: int = parts[2].to_int()
		if old_cyc != cur_cyc or slot_idx < 0 or slot_idx > 3:
			stale_keys.append(raw_k)
			continue
		if bool(gs.flags[raw_k]):
			active_slots[slot_idx] = true
		if not (raw_k is String):
			stale_keys.append(raw_k)
	for sk: Variant in stale_keys:
		gs.flags.erase(sk)
	for slot_v: Variant in active_slots.keys():
		var canonical_k: String = "auc_%d_%d" % [cur_cyc, int(slot_v)]
		if not gs.flags.has(canonical_k):
			gs.flags[canonical_k] = true


func _prune_stale_auction_flags(gs: GameStateStore, _cur_cyc: int = -1) -> void:
	ShopMenu.prune_old_auction_flags(gs)


func _build_auction_rows(gs: GameStateStore) -> void:
	var cyc: int = _auction_cycle(gs)
	_prune_stale_auction_flags(gs, cyc)
	var mat_pool: Array[Array] = [[&"shard", 2], [&"ore", 3], [&"pelt", 3]]
	var sup_pool: Array[Array] = [[&"hi_potion", 2], [&"ether", 2], [&"grilled_fish", 3]]
	var wpn_pool: Array[StringName] = [&"royal_greatsword", &"knight_greatsword", &"wind_longbow", &"hunter_bow", &"archmage_staff", &"academy_staff", &"crystal_sword", &"battle_axe", &"iron_hammer", &"iron_spear", &"steel_sword"]
	var arm_pool: Array[StringName] = [&"royal_guard_armor", &"knight_plate_armor", &"shadow_archer_armor", &"ranger_archer_armor", &"archmage_lumina_robe", &"academy_mage_robe", &"stone_armor", &"iron_chainmail", &"leather_vest"]

	var m_lot: Array = mat_pool[posmod(cyc, mat_pool.size())]
	var s_lot: Array = sup_pool[posmod(cyc + 1, sup_pool.size())]
	var w_id: StringName = wpn_pool[posmod(cyc, wpn_pool.size())]
	var a_id: StringName = arm_pool[posmod(cyc, arm_pool.size())]

	var lots: Array[Dictionary] = [
		{"slot": 0, "id": m_lot[0] as StringName, "qty": int(m_lot[1]), "disc": 0.72},
		{"slot": 1, "id": s_lot[0] as StringName, "qty": int(s_lot[1]), "disc": 0.72},
		{"slot": 2, "id": w_id, "qty": 1, "disc": 0.75},
		{"slot": 3, "id": a_id, "qty": 1, "disc": 0.75},
	]
	for lot: Dictionary in lots:
		var slot_idx: int = int(lot["slot"])
		var item_id: StringName = lot["id"] as StringName
		var qty: int = int(lot["qty"])
		var unit_price: int = ItemDatabase.buy_price(item_id)
		if unit_price <= 0:
			continue
		var base_total: int = unit_price * qty
		var auc_price: int = maxi(5, roundi(float(base_total) * float(lot["disc"])))
		var flag_key: StringName = StringName("auc_%d_%d" % [cyc, slot_idx])
		var already_sold: bool = bool(gs.get_flag(flag_key, false))
		var owned_gear: bool = (
			(ItemDatabase.has_weapon(item_id) and gs.owned_weapons.has(item_id))
			or (ItemDatabase.has_armor(item_id) and gs.owned_armors.has(item_id))
		)
		var equipped_gear: bool = (
			(ItemDatabase.has_weapon(item_id) and gs.equipped_weapon_id == item_id)
			or (ItemDatabase.has_armor(item_id) and gs.equipped_armor_id == item_id)
		)
		var disp_title: String = ItemDatabase.display_name(item_id)
		var disc_pct: int = clampi(roundi((1.0 - float(auc_price) / float(base_total)) * 100.0), 1, 99)
		if qty > 1:
			disp_title = "%s x%d (-%d%%)" % [disp_title, qty, disc_pct]
		else:
			disp_title = "%s (-%d%%)" % [disp_title, disc_pct]
		var btn_txt: String = "%s (%dG)" % [tr("ui_auction_bid"), auc_price]
		if equipped_gear:
			btn_txt = tr("ui_equipped")
		elif owned_gear:
			btn_txt = tr("ui_owned")
		elif already_sold:
			btn_txt = tr("ui_auction_sold")
		var dis: bool = already_sold or owned_gear or gs.gold < auc_price
		var info: Dictionary = inspect_info_for_entry(item_id, gs)
		info["kind_label"] = "Lot Lelang x%d" % qty if qty > 1 else "Lot Lelang"
		info["price_mode"] = "buy"
		info["eff_price"] = auc_price
		info["base_price"] = base_total
		info["is_discount"] = true
		info["can_afford"] = gs.gold >= auc_price
		info["sub"] = "Terjual" if already_sold else (tr("ui_equipped") if equipped_gear else (tr("ui_owned") if owned_gear else ("Lot x%d · Hemat -%d%%" % [qty, disc_pct])))
		info["sub_col"] = COL_MUTED if (already_sold or owned_gear) else COL_GAIN
		_add_row(item_id, disp_title, btn_txt, dis, func() -> void: _on_buy_auction_lot(flag_key, item_id, qty, auc_price), info)


func _on_buy_auction_lot(flag_key: StringName, id: StringName, qty: int, price: int) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if gs.buy_entry_discounted(id, price, qty):
		gs.set_flag(flag_key, true)
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"coin", &"SFX", -6.0, 0.98)
		var label_str: String = ItemDatabase.display_name(id) if qty <= 1 else ("%s x%d" % [ItemDatabase.display_name(id), qty])
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_bought") % [label_str, price])
	else:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_no_gold"))
	_rebuild()


func _bounty_current_count(gs: GameStateStore, spec: Dictionary) -> int:
	var targets: Array = spec["targets"] as Array
	if targets.is_empty():
		return gs.kill_count
	var sn_list: Array[StringName] = []
	for t: Variant in targets:
		sn_list.append(t as StringName)
	return gs.get_group_kills(sn_list)


func _build_bounty_rows(gs: GameStateStore) -> void:
	for spec: Dictionary in BOUNTY_SPECS:
		var cid: String = str(spec["id"])
		var start_key: StringName = StringName("bounty_start_%s" % cid)
		var need: int = int(spec["need"])
		var gold_rw: int = int(spec["gold"])
		var exp_rw: int = int(spec["exp"])
		var icon_id: StringName = spec["icon_id"] as StringName
		var bonus_name: String = ItemDatabase.display_name(icon_id)
		var start_val: int = int(gs.get_flag(start_key, -1))
		var cur_kills: int = _bounty_current_count(gs, spec)
		var row_title: String = "%s (+%dG)" % [tr(str(spec["title_key"])), gold_rw]
		var meta: Dictionary = {
			"kind_label": "Kontrak Serikat",
			"price_mode": "bounty",
			"eff_price": gold_rw,
			"base_price": gold_rw,
			"is_discount": false,
			"can_afford": true,
			"delta_text": "+%d EXP · Bonus %s" % [exp_rw, bonus_name],
			"delta_sign": 1,
		}
		if start_val < 0:
			meta["sub"] = "Siap diambil · Target %d" % need
			meta["sub_col"] = COL_MUTED
			meta["desc"] = "Ambil kontrak ini dan tumbangkan %d musuh sasaran." % need
			_add_row(icon_id, row_title, tr("ui_bounty_accept"), false, func() -> void: _on_bounty_accept(spec), meta)
		else:
			var prog: int = clampi(cur_kills - start_val, 0, need)
			if prog >= need:
				meta["sub"] = "Selesai (%d/%d) · Siap Klaim!" % [prog, need]
				meta["sub_col"] = COL_GAIN
				meta["desc"] = "Target kontrak %d/%d terpenuhi. Klaim hadiahmu sekarang." % [prog, need]
				_add_row(icon_id, row_title, "%s (%d/%d)" % [tr("ui_bounty_claim"), prog, need], false, func() -> void: _on_bounty_claim(spec), meta)
			else:
				meta["sub"] = "Berjalan (%d/%d)" % [prog, need]
				meta["sub_col"] = COL_MUTED
				meta["desc"] = "Sedang memburu: %d dari %d target telah dikalahkan." % [prog, need]
				_add_row(icon_id, row_title, "%d / %d" % [prog, need], true, Callable(), meta)


func _on_bounty_accept(spec: Dictionary) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var cid: String = str(spec["id"])
	var start_key: StringName = StringName("bounty_start_%s" % cid)
	gs.set_flag(start_key, _bounty_current_count(gs, spec))
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_bounty_accepted") % tr(str(spec["title_key"])))
	_rebuild()


func _on_bounty_claim(spec: Dictionary) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var cid: String = str(spec["id"])
	var start_key: StringName = StringName("bounty_start_%s" % cid)
	var gold_rw: int = int(spec["gold"])
	var exp_rw: int = int(spec["exp"])
	var bonus_id: StringName = spec["item"] as StringName
	gs.set_flag(start_key, -1)
	gs.set_flag(&"bounties_completed", int(gs.get_flag(&"bounties_completed", 0)) + 1)
	gs.grant_rewards(exp_rw, gold_rw)
	if bonus_id != &"":
		gs.add_item(bonus_id, 1)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"coin")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_bounty_claimed") % [tr(str(spec["title_key"])), gold_rw, exp_rw])
	_rebuild()


func _build_arena_rows(gs: GameStateStore) -> void:
	var t4_open: bool = ArenaTrialController.is_tier4_unlocked(gs)
	var tiers: Array[Dictionary] = [
		{"tier": 1, "icon": &"steel_sword", "title": tr("ui_arena_row_1"), "unlocked": true, "desc": "2 Bandit Penjarah & 1 Bandit Pemanah · Hadiah: 110G · 90 EXP"},
		{"tier": 2, "icon": &"battle_axe", "title": tr("ui_arena_row_2"), "unlocked": true, "desc": "Bandit Pemanah, Golem, & Bandit · Hadiah: 220G · 180 EXP · +1 Ramuan Besar"},
		{"tier": 3, "icon": &"crystal_sword", "title": tr("ui_arena_row_3"), "unlocked": true, "desc": "Golem Es, Tengkorak, & Kapten Bandit · Hadiah: 380G · 300 EXP · +1 Pecahan Kristal"},
		{"tier": 4, "icon": &"shard", "title": tr("ui_arena_row_4"), "unlocked": t4_open, "desc": tr("ui_arena_tier_4_desc") if t4_open else tr("ui_arena_tier_4_locked")},
	]
	for t_info: Dictionary in tiers:
		var tier_num: int = int(t_info["tier"])
		var is_unlocked: bool = bool(t_info["unlocked"])
		var title_s: String = str(t_info["title"])
		var btn_lbl: String = tr("ui_arena_enter_free") if is_unlocked else "Terkunci"
		var full_day_key: StringName = StringName("arena_daily_full_day_%d" % tier_num)
		var claimed_full_today: bool = int(gs.get_flag(full_day_key, 0)) == gs.world_day
		var desc_s: String = str(t_info["desc"])
		var sub_s: String = "Biaya masuk: Gratis" if is_unlocked else "Selesaikan Kelas Juara / 2 bos"
		var sub_c: Color = COL_GAIN if is_unlocked else COL_LOSS
		var delta_s: String = "Hadiah Menang Emas & EXP"
		if is_unlocked:
			if claimed_full_today:
				sub_s = "Hadiah penuh 1x/hari sudah diambil · Ulang 25% emas"
				sub_c = COL_MUTED
				delta_s = "Ulang hari ini: 25% emas · EXP penuh"
				desc_s = "%s\nHadiah penuh berlaku 1x/hari per kelas (percobaan ulang hari ini 25%% emas)." % desc_s
			else:
				desc_s = "%s\nHadiah emas penuh berlaku 1x/hari per kelas (percobaan ulang 25%% emas)." % desc_s
		var arena_meta: Dictionary = {
			"kind_label": "Gelanggang",
			"price_mode": "free" if is_unlocked else "unavailable",
			"eff_price": 0,
			"base_price": 0,
			"is_discount": false,
			"can_afford": is_unlocked,
			"delta_text": delta_s,
			"delta_sign": 1 if is_unlocked else 0,
			"desc": desc_s,
			"sub": sub_s,
			"sub_col": sub_c,
		}
		_add_row(
			t_info["icon"] as StringName,
			title_s,
			btn_lbl,
			not is_unlocked,
			func() -> void: _on_start_arena_trial(tier_num, 0),
			arena_meta
		)


func _on_start_arena_trial(tier: int, fee: int) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.gold < fee:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_no_gold"))
		return
	if fee > 0:
		gs.gold -= fee
	gs.stamina = gs.max_stamina
	if EventsBus.ref != null:
		gs.set_flag(&"arena_trial_pending", tier)
		EventsBus.ref.player_stats_changed.emit()
	else:
		gs.set_flag(&"arena_trial_pending", tier)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"coin")
	_close()
	if SceneService.ref != null:
		SceneService.ref.change_map("res://maps/interiors/arena.tscn", &"default", true)


func _add_row(id: StringName, title: String, btn_text: String, disabled: bool, on_press: Callable, meta: Dictionary = {}) -> void:
	var row_idx: int = _row_entries.size()
	var card: GrimoireCard = GrimoireCard.new()
	card.ink_seed = row_idx * 17 + absi(title.hash()) % 97
	card.set_card_padding(8.0, 5.5)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.add_child(GrimoireCard.make_floating_icon(InventoryMenu.icon_for(id), Vector2(24, 24)))

	var txt_col: VBoxContainer = VBoxContainer.new()
	txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	txt_col.add_theme_constant_override("separation", 0)

	var lbl: Label = Label.new()
	lbl.theme_type_variation = &"HeadLabel"
	lbl.text = title
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override(&"font_size", 10)
	lbl.add_theme_constant_override(&"line_spacing", 0)
	lbl.max_lines_visible = 2
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	txt_col.add_child(lbl)

	var sub_txt: String = str(meta.get("sub", ""))
	if not sub_txt.is_empty():
		var sub_lbl: Label = Label.new()
		sub_lbl.text = sub_txt
		sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub_lbl.add_theme_constant_override(&"line_spacing", 0)
		sub_lbl.max_lines_visible = 2
		sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var sub_col: Color = meta.get("sub_col", COL_MUTED) as Color
		sub_lbl.add_theme_color_override("font_color", sub_col)
		txt_col.add_child(sub_lbl)
	row.add_child(txt_col)

	var btn: Button = Button.new()
	btn.text = btn_text
	btn.disabled = disabled
	btn.focus_mode = Control.FOCUS_ALL
	btn.clip_text = true
	btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	btn.custom_minimum_size = Vector2(92 if (_mode == "auction" or btn_text.length() >= 12) else 78, 20)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not _row_btn_styles.is_empty():
		for st: String in _row_btn_styles.keys():
			btn.add_theme_stylebox_override(st, _row_btn_styles[st] as StyleBox)
	btn.mouse_entered.connect(func() -> void: _select_row(row_idx, false))
	btn.focus_entered.connect(func() -> void: _select_row(row_idx, false))
	if on_press.is_valid():
		btn.pressed.connect(func() -> void:
			_select_row(row_idx, false)
			on_press.call()
		)
	row.add_child(btn)
	card.add_child(row)
	card.gui_input.connect(func(ev: InputEvent) -> void: _on_row_card_input(ev, row_idx))
	list_box.add_child(card)

	var rec: Dictionary = meta.duplicate()
	rec["id"] = id
	rec["title"] = title
	rec["btn_text"] = btn_text
	rec["disabled"] = disabled
	rec["on_press"] = on_press
	rec["card"] = card
	rec["btn"] = btn
	_row_entries.append(rec)


func _on_row_card_input(event: InputEvent, idx: int) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_select_row(idx, true)
			accept_event()
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_select_row(idx, true)
			accept_event()


## Subjudul suasana lapak di puncak daftar (ikut bergulir, tidak menambah tinggi panel 480x270).
func _add_mood_header(mood: String) -> void:
	if mood.is_empty():
		return
	var lbl: Label = Label.new()
	lbl.name = "MoodHeader"
	lbl.text = _sanitize_ui_text(mood)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_color_override("font_color", COL_MUTED)
	list_box.add_child(lbl)


func _add_empty_card() -> void:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.theme_type_variation = &"ParchmentPanel"
	var lbl: Label = Label.new()
	lbl.text = "Belum ada barang yang dapat dijual." if _mode == "sell" else "Tidak ada barang tersedia."
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_color_override("font_color", COL_MUTED)
	card.add_child(lbl)
	list_box.add_child(card)


func _clear_inspector() -> void:
	inspect_icon.texture = null
	inspect_name.text = tr("ui_shop_sell") if _mode == "sell" else tr("ui_shop_buy")
	inspect_kind.text = "Tas" if _mode == "sell" else "Lapak"
	inspect_price.text = "Tidak ada barang terjual" if _mode == "sell" else "Lapak kosong"
	inspect_price.add_theme_color_override("font_color", COL_MUTED)
	inspect_delta.text = ""
	inspect_desc.text = "Barang rampasan, hasil tambang, atau perlengkapan lebih dapat dijual di sini." if _mode == "sell" else "Pilih barang lain untuk melihat keterangan."
	if _inspect_desc_scroll != null:
		_inspect_desc_scroll.scroll_vertical = 0
	inspect_action_btn.text = tr("ui_shop_sell") if _mode == "sell" else tr("ui_shop_buy")
	inspect_action_btn.disabled = true
	inspect_action_btn.visible = false


func _select_row(idx: int, play_sfx: bool = false) -> void:
	if _row_entries.is_empty():
		_clear_inspector()
		return
	var clamped: int = clampi(idx, 0, _row_entries.size() - 1)
	if play_sfx and clamped != _selected_idx and AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_selected_idx = clamped
	for i: int in _row_entries.size():
		var rec: Dictionary = _row_entries[i]
		var card: PanelContainer = rec.get("card", null) as PanelContainer
		if card == null or not is_instance_valid(card):
			continue
		var is_sel: bool = i == _selected_idx
		if card is GrimoireCard:
			(card as GrimoireCard).set_highlighted(is_sel)
		else:
			card.theme_type_variation = &"SlotPanel" if is_sel else &"ParchmentPanel"
			var sb: StyleBox = _card_style_sel if is_sel else _card_style_normal
			if sb != null:
				card.add_theme_stylebox_override("panel", sb)

	var sel: Dictionary = _row_entries[_selected_idx]
	var sel_id: StringName = sel.get("id", &"") as StringName
	inspect_icon.texture = InventoryMenu.icon_for(sel_id)
	inspect_name.text = str(sel.get("title", ""))
	inspect_kind.text = str(sel.get("kind_label", ""))

	var p_mode: String = str(sel.get("price_mode", "buy"))
	var eff_p: int = int(sel.get("eff_price", 0))
	var base_p: int = int(sel.get("base_price", eff_p))
	var can_af: bool = bool(sel.get("can_afford", true))
	var is_disc: bool = bool(sel.get("is_discount", false))
	inspect_price.text = format_price_summary(p_mode, eff_p, base_p, can_af, is_disc)
	var price_col: Color = COL_GAIN if (p_mode == "sell" or p_mode == "bounty" or (can_af and (is_disc or p_mode == "free"))) else (COL_INK if can_af else COL_LOSS)
	inspect_price.add_theme_color_override("font_color", price_col)

	var d_sign: int = int(sel.get("delta_sign", 0))
	inspect_delta.text = str(sel.get("delta_text", ""))
	inspect_delta.visible = not inspect_delta.text.is_empty()
	var d_col: Color = COL_GAIN if d_sign > 0 else (COL_LOSS if d_sign < 0 else COL_MUTED)
	inspect_delta.add_theme_color_override("font_color", d_col)

	inspect_desc.text = str(sel.get("desc", "")).replace("\u2013", "-")
	if _inspect_desc_scroll != null:
		_inspect_desc_scroll.scroll_vertical = 0
	inspect_action_btn.text = str(sel.get("btn_text", ""))
	inspect_action_btn.disabled = bool(sel.get("disabled", false))
	inspect_action_btn.visible = true

	var sel_card: PanelContainer = sel.get("card", null) as PanelContainer
	if scroll_box != null and sel_card != null and is_instance_valid(sel_card) and sel_card.is_inside_tree():
		scroll_box.ensure_control_visible(sel_card)
	_wire_shop_focus()


func _move_selection(delta: int) -> void:
	if _row_entries.is_empty():
		return
	var next_idx: int = clampi(_selected_idx + delta, 0, _row_entries.size() - 1)
	if next_idx != _selected_idx:
		_select_row(next_idx, true)
	var target_btn: Button = _get_row_button(_selected_idx)
	if target_btn != null:
		_grab_focus_safe(target_btn)


func _get_row_button(idx: int) -> Button:
	if idx < 0 or idx >= _row_entries.size():
		return null
	var b: Button = _row_entries[idx].get("btn", null) as Button
	if b != null and is_instance_valid(b):
		return b
	return null


func _is_row_button(ctrl: Control) -> bool:
	if ctrl == null:
		return false
	for rec: Dictionary in _row_entries:
		if (rec.get("btn", null) as Control) == ctrl:
			return true
	return false


func _grab_focus_safe(ctrl: Control) -> void:
	if ctrl == null or not is_instance_valid(ctrl):
		return
	if not is_visible_in_tree() or not ctrl.is_visible_in_tree():
		return
	if ctrl.focus_mode == Control.FOCUS_NONE:
		return
	if not ctrl.has_focus():
		ctrl.grab_focus()


func _grab_initial_shop_focus() -> void:
	if not is_visible_in_tree():
		return
	if _row_entries.is_empty():
		_grab_focus_safe(tab_buy)
		return
	var first_active_idx: int = -1
	for i: int in _row_entries.size():
		if not bool(_row_entries[i].get("disabled", false)):
			first_active_idx = i
			break
	var target_idx: int = first_active_idx if first_active_idx >= 0 else 0
	_select_row(target_idx, false)
	var target_btn: Button = _get_row_button(target_idx)
	if target_btn != null:
		_grab_focus_safe(target_btn)
	else:
		_grab_focus_safe(tab_buy)


func _restore_focus_after_rebuild() -> void:
	if not is_visible_in_tree():
		return
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused == tab_buy or focused == tab_sell or focused == close_btn:
		return
	if focused == inspect_action_btn and inspect_action_btn != null and inspect_action_btn.visible:
		return
	if _is_row_button(focused):
		return
	if _row_entries.is_empty():
		_grab_focus_safe(tab_buy)
		return
	var cur_btn: Button = _get_row_button(_selected_idx)
	if cur_btn != null:
		_grab_focus_safe(cur_btn)
	else:
		_grab_focus_safe(tab_buy)


func _get_zone_focus_chain() -> Array[Control]:
	var chain: Array[Control] = []
	if tab_buy != null:
		chain.append(tab_buy)
	if tab_sell != null:
		chain.append(tab_sell)
	var sel_btn: Button = _get_row_button(_selected_idx)
	if sel_btn != null:
		chain.append(sel_btn)
	if inspect_action_btn != null and inspect_action_btn.visible:
		chain.append(inspect_action_btn)
	if close_btn != null:
		chain.append(close_btn)
	return chain


func _step_zone_focus(step: int) -> void:
	var chain: Array[Control] = _get_zone_focus_chain()
	if chain.is_empty():
		return
	var focused: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	var cur_idx: int = chain.find(focused)
	if cur_idx < 0 and _is_row_button(focused):
		var sel_btn: Button = _get_row_button(_selected_idx)
		cur_idx = chain.find(sel_btn)
	var next_idx: int = 0 if cur_idx < 0 else posmod(cur_idx + step, chain.size())
	_grab_focus_safe(chain[next_idx])


func _follow_focus_neighbor(focused: Control, side: Side) -> void:
	if focused == null or not _is_ancestor_or_self(focused):
		_grab_initial_shop_focus()
		return
	var np: NodePath = focused.get_focus_neighbor(side)
	if not np.is_empty():
		var target: Control = focused.get_node_or_null(np) as Control
		if target != null and target != focused:
			_grab_focus_safe(target)


func _is_ancestor_or_self(ctrl: Control) -> bool:
	return ctrl == self or is_ancestor_of(ctrl)


func _wire_shop_focus() -> void:
	if tab_buy == null or tab_sell == null or close_btn == null or inspect_action_btn == null:
		return
	var active_tab: Button = tab_buy if _mode == "buy" else tab_sell
	var sel_btn: Button = _get_row_button(_selected_idx)
	var inspect_vis: bool = inspect_action_btn.visible
	var down_from_tabs: Control = sel_btn if sel_btn != null else (inspect_action_btn if inspect_vis else close_btn)
	var right_from_rows: Control = inspect_action_btn if inspect_vis else close_btn

	tab_buy.focus_neighbor_left = tab_buy.get_path_to(tab_buy)
	tab_buy.focus_neighbor_right = tab_buy.get_path_to(tab_sell)
	tab_buy.focus_neighbor_top = tab_buy.get_path_to(tab_buy)
	tab_buy.focus_neighbor_bottom = tab_buy.get_path_to(down_from_tabs)

	tab_sell.focus_neighbor_left = tab_sell.get_path_to(tab_buy)
	tab_sell.focus_neighbor_right = tab_sell.get_path_to(close_btn)
	tab_sell.focus_neighbor_top = tab_sell.get_path_to(tab_sell)
	tab_sell.focus_neighbor_bottom = tab_sell.get_path_to(down_from_tabs)

	var down_from_close: Control = inspect_action_btn if inspect_vis else (sel_btn if sel_btn != null else tab_sell)
	close_btn.focus_neighbor_left = close_btn.get_path_to(tab_sell)
	close_btn.focus_neighbor_right = close_btn.get_path_to(close_btn)
	close_btn.focus_neighbor_top = close_btn.get_path_to(close_btn)
	close_btn.focus_neighbor_bottom = close_btn.get_path_to(down_from_close)

	var left_from_inspect: Control = sel_btn if sel_btn != null else tab_buy
	inspect_action_btn.focus_neighbor_left = inspect_action_btn.get_path_to(left_from_inspect)
	inspect_action_btn.focus_neighbor_top = inspect_action_btn.get_path_to(close_btn)
	inspect_action_btn.focus_neighbor_right = inspect_action_btn.get_path_to(close_btn)
	inspect_action_btn.focus_neighbor_bottom = inspect_action_btn.get_path_to(inspect_action_btn)

	for i: int in _row_entries.size():
		var rbtn: Button = _get_row_button(i)
		if rbtn == null:
			continue
		var top_ctrl: Control = _get_row_button(i - 1) if i > 0 else active_tab
		var bot_ctrl: Control = _get_row_button(i + 1) if (i + 1 < _row_entries.size()) else rbtn
		rbtn.focus_neighbor_top = rbtn.get_path_to(top_ctrl)
		rbtn.focus_neighbor_bottom = rbtn.get_path_to(bot_ctrl)
		rbtn.focus_neighbor_left = rbtn.get_path_to(tab_buy)
		rbtn.focus_neighbor_right = rbtn.get_path_to(right_from_rows)
		rbtn.focus_next = rbtn.get_path_to(right_from_rows)
		rbtn.focus_previous = rbtn.get_path_to(tab_sell)

	var chain: Array[Control] = _get_zone_focus_chain()
	for k: int in chain.size():
		var cur_c: Control = chain[k]
		var next_c: Control = chain[(k + 1) % chain.size()]
		var prev_c: Control = chain[posmod(k - 1, chain.size())]
		cur_c.focus_next = cur_c.get_path_to(next_c)
		cur_c.focus_previous = cur_c.get_path_to(prev_c)


func _activate_selected_row() -> void:
	if _row_entries.is_empty() or _selected_idx < 0 or _selected_idx >= _row_entries.size():
		return
	var rec: Dictionary = _row_entries[_selected_idx]
	if bool(rec.get("disabled", false)):
		return
	var cb: Callable = rec.get("on_press", Callable()) as Callable
	if cb.is_valid():
		cb.call()


func is_regular_market_shop() -> bool:
	var canon_id: StringName = canonical_shop_id(_shop_id)
	return not (canon_id in [&"city_auction", &"mercenary_bounty", &"arena_master"])


func is_market_discount_active(gs: GameStateStore) -> bool:
	return gs != null and is_regular_market_shop() and gs.is_market_day()


func _economy_sim(gs: GameStateStore) -> Object:
	if gs == null:
		return null
	return gs.get(&"economy_sim") as Object


func _active_region_id(gs: GameStateStore) -> StringName:
	var fallback: StringName = WorldLayout.id_from_path(gs.current_map) if gs != null else &"village"
	var canon_id: StringName = canonical_shop_id(_shop_id)
	var econ: Object = _economy_sim(gs)
	if econ != null and econ.has_method(&"normalize_region_from_shop"):
		return econ.call(&"normalize_region_from_shop", canon_id, fallback) as StringName
	return fallback


func _is_trade_commodity(gs: GameStateStore, id: StringName) -> bool:
	var econ: Object = _economy_sim(gs)
	if econ != null and econ.has_method(&"is_trade_commodity"):
		return bool(econ.call(&"is_trade_commodity", id))
	return false


func _has_tax_exemption(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	var econ: Object = _economy_sim(gs)
	if econ != null and econ.has_method(&"has_kpasar_tax_exemption"):
		if bool(econ.call(&"has_kpasar_tax_exemption", gs)):
			return true
	if bool(gs.flags.get("serikat_tax_exempt_permit", false)) or bool(gs.flags.get(&"serikat_tax_exempt_permit", false)):
		return true
	if InventoryLogic.count_item(gs.inventory, &"serikat_tax_exempt_permit") > 0:
		return true
	if gs.owned_charms.has(&"serikat_tax_exempt_permit") or gs.equipped_charm_id == &"serikat_tax_exempt_permit":
		return true
	if gs.flags.has("guild_tax_exempt_until_h") or gs.flags.has(&"guild_tax_exempt_until_h"):
		var raw_u: Variant = gs.flags.get("guild_tax_exempt_until_h", gs.flags.get(&"guild_tax_exempt_until_h", -1.0))
		var until_h: float = -1.0
		if raw_u is float:
			until_h = raw_u as float
		elif raw_u is int:
			until_h = float(raw_u as int)
		elif raw_u is String or raw_u is StringName:
			var su: String = str(raw_u)
			if su.is_valid_float():
				until_h = su.to_float()
		var safe_h: float = clampf(gs.world_hour, 0.0, 24.0) if is_finite(gs.world_hour) else 0.0
		var total_h: float = float(maxi(1, gs.world_day) - 1) * 24.0 + safe_h
		return is_finite(until_h) and until_h > 0.0 and total_h < until_h
	if gs.has_method(&"has_guild_tax_exemption") and bool(gs.call(&"has_guild_tax_exemption")):
		return true
	var raw_d: Variant = gs.flags.get("guild_tax_exempt_day", gs.flags.get(&"guild_tax_exempt_day", 0))
	var exempt_day: int = 0
	if raw_d is int:
		exempt_day = raw_d as int
	elif raw_d is float:
		var fd: float = raw_d as float
		exempt_day = int(fd) if is_finite(fd) else 0
	elif raw_d is String or raw_d is StringName:
		var sd: String = str(raw_d)
		if sd.is_valid_int():
			exempt_day = sd.to_int()
	return exempt_day == gs.world_day


func _kpasar_tax_detail_note(gs: GameStateStore, has_tax_exempt: bool) -> String:
	if gs == null:
		return ""
	if has_tax_exempt:
		return "Bebas Pungutan Serikat aktif di Pasar Kota hari ini."
	var tax_m: float = _guild_tax_mult_for(gs)
	if tax_m >= 0.94:
		return "Pungutan Serikat melonggar jadi -5% karena monopoli terbongkar."
	if bool(gs.flags.get("bm_nota_bratasena_buka", false)):
		return "Temuan cap ganda Bratasena dibuka; pungutan Serikat Pasar Raya tetap -10% tanpa Izin Bebas Pungutan."
	return "Pungutan Serikat Pasar Raya aktif: harga jual dipotong -10% tanpa Izin Bebas Pungutan."


func _build_economy_mood_note(
	gs: GameStateStore,
	econ: Object,
	reg_id: StringName,
	has_tax_exempt: bool,
	include_reduced_tax_note: bool = true
) -> String:
	var notes: PackedStringArray = PackedStringArray()
	if econ != null and econ.has_method(&"get_urgent_demands"):
		var raw_demands: Variant = econ.call(&"get_urgent_demands")
		if raw_demands is Array:
			var urgent_names: PackedStringArray = PackedStringArray()
			for entry_v: Variant in (raw_demands as Array):
				if not (entry_v is Dictionary):
					continue
				var d: Dictionary = entry_v as Dictionary
				var d_reg: StringName = d.get("region_id", d.get("region", &"")) as StringName
				if d_reg != reg_id:
					continue
				var d_item: StringName = d.get("item_id", d.get("item", &"")) as StringName
				if d_item != &"":
					var d_name: String = ItemDatabase.display_name(d_item)
					if not urgent_names.has(d_name):
						urgent_names.append(d_name)
				if urgent_names.size() >= 2:
					break
			if not urgent_names.is_empty():
				notes.append("Permintaan mendesak hari ini: %s." % ", ".join(urgent_names))
	if has_tax_exempt and gs != null:
		if reg_id == &"kpasar":
			notes.append("Bebas Pungutan Serikat aktif di Pasar Kota hari ini.")
		else:
			notes.append("Surat Bebas Pungutan Serikat aktif hari ini.")
	elif include_reduced_tax_note and gs != null and reg_id == &"kpasar":
		var kpasar_note: String = _kpasar_tax_detail_note(gs, false)
		if not kpasar_note.is_empty():
			notes.append(kpasar_note)
	return _sanitize_ui_text(" ".join(notes))


func effective_buy_price(gs: GameStateStore, id: StringName) -> int:
	var base: int = ItemDatabase.buy_price(id)
	if base <= 0:
		return 0
	var is_mkt: bool = is_market_discount_active(gs)
	var econ: Object = _economy_sim(gs)
	if is_regular_market_shop() and econ != null and _is_trade_commodity(gs, id) and econ.has_method(&"effective_buy_price"):
		var reg_id: StringName = _active_region_id(gs)
		return int(econ.call(&"effective_buy_price", reg_id, id, base, is_mkt, gs.flags if gs != null else {}))
	if is_mkt:
		return maxi(1, roundi(float(base) * 0.85))
	return base


func effective_sell_price(gs: GameStateStore, id: StringName) -> int:
	var base_sell: int = ItemDatabase.sell_price(id)
	if base_sell <= 0:
		return 0
	var base_buy: int = ItemDatabase.buy_price(id)
	var is_mkt: bool = is_market_discount_active(gs)
	var econ: Object = _economy_sim(gs)
	if is_regular_market_shop() and econ != null and _is_trade_commodity(gs, id) and econ.has_method(&"effective_sell_price"):
		var reg_id: StringName = _active_region_id(gs)
		var has_tax_exempt: bool = _has_tax_exemption(gs)
		return int(econ.call(&"effective_sell_price", reg_id, id, base_buy, base_sell, is_mkt, has_tax_exempt, gs.flags if gs != null else {}))
	return base_sell


func _on_buy(id: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if (
		(ItemDatabase.has_weapon(id) and gs.owned_weapons.has(id))
		or (ItemDatabase.has_armor(id) and gs.owned_armors.has(id))
		or (CharmDatabase.has_charm(id) and gs.owned_charms.has(id))
	):
		_rebuild()
		return
	var econ: Object = _economy_sim(gs)
	var reg_id: StringName = _active_region_id(gs)
	var is_comm: bool = is_regular_market_shop() and _is_trade_commodity(gs, id)
	if is_comm and econ != null and econ.has_method(&"get_shop_stock"):
		if int(econ.call(&"get_shop_stock", reg_id, id)) == 0:
			if EventsBus.ref != null:
				EventsBus.ref.notification_requested.emit("Habis hari ini (tunggu kafilah)")
			_rebuild()
			return
	var base_p: int = ItemDatabase.buy_price(id)
	var price: int = effective_buy_price(gs, id)
	var bought: bool = gs.buy_entry_discounted(id, price, 1) if (price != base_p) else gs.buy_entry(id)
	if bought:
		if is_comm and econ != null and econ.has_method(&"record_player_buy"):
			econ.call(&"record_player_buy", reg_id, id, 1)
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"coin", &"SFX", -6.0, 0.98)
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_bought") % [ItemDatabase.display_name(id), price])
	else:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_no_gold"))
	_rebuild()


func _on_sell(id: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var base_sp: int = ItemDatabase.sell_price(id)
	var sp: int = effective_sell_price(gs, id)
	if sp <= 0:
		return
	var sold: bool = false
	if sp == base_sp:
		sold = gs.sell_entry(id)
	elif gs.remove_item(id, 1):
		gs.gold += sp
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
		sold = true
	if sold:
		var econ: Object = _economy_sim(gs)
		if is_regular_market_shop() and econ != null and _is_trade_commodity(gs, id) and econ.has_method(&"record_player_sell"):
			var reg_id: StringName = _active_region_id(gs)
			econ.call(&"record_player_sell", reg_id, id, 1)
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"coin", &"SFX", -6.0, 1.04)
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_sold") % [ItemDatabase.display_name(id), sp])
	_rebuild()

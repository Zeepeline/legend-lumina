class_name MarketFestivalDatabase
extends RefCounted
## Data & logika murni Festival Hari Pasar (Hari ke-7) & Lentera Langit Malam di kpasar dan village.
## Seluruh teks bebas karakter en-dash (U+2013) demi kompatibilitas lumina_pixel.fnt.

const FLAG_LANTERNS_RELEASED: String = "festival_lanterns_released"
const SNACK_EXP_REWARD: int = 10
const LANTERN_EXP_REWARD: int = 15

## 7 kudapan lokal khas Hari Pasar yang bergilir tiap pekan (100% memakai item valid di ItemDatabase).
const FESTIVAL_SNACKS: Array[Dictionary] = [
	{
		"name": "Roti Gandum Hangat Mila",
		"desc": "Dipanggang fajar dari oven bata Pasar Lumina dengan taburan biji madu.",
		"item_id": &"bread_mila",
	},
	{
		"name": "Madu Bunga Padang Angin",
		"desc": "Madu keemasan yang baru dipanen oleh peternak lebah dari perbukitan timur.",
		"item_id": &"honey",
	},
	{
		"name": "Ikan Bakar Sungai Senja",
		"desc": "Ikan segar beraroma rempah panggang yang langsung menghangatkan perut.",
		"item_id": &"grilled_fish",
	},
	{
		"name": "Roti Kismis Pasar Utara",
		"desc": "Kudapan manis kesukaan para pelajar Akademi yang turun berbelanja.",
		"item_id": &"bread_mila",
	},
	{
		"name": "Sirup Madu Embun Pagi",
		"desc": "Rasa manis lembutnya mengembalikan tenaga setelah berkeliling alun-alun.",
		"item_id": &"honey",
	},
	{
		"name": "Sate Ikan Danau Cermin",
		"desc": "Daging ikan lembut dibumbui kecap herbal khas nelayan tepi danau.",
		"item_id": &"grilled_fish",
	},
	{
		"name": "Kue Bulan Hari Pasar",
		"desc": "Kue tradisi tujuh hari sekali yang melambangkan berkumpulnya warga benua.",
		"item_id": &"bread_mila",
	},
]

const LANTERN_WISHES: Array[String] = [
	"Semoga jalan-jalan Benua Lumina selalu terang dan aman bagi setiap pengelana.",
	"Lentera kertas naik perlahan, membawa doa panen melimpah bagi Desa Lumina.",
	"Cahaya hangatmu menyatu dengan ratusan bintang di atas Menara Akademi.",
	"Semoga kehangatan Hari Pasar ini selalu menyatukan warga kota dan desa.",
]


static func snack_for_week(world_day: int) -> Dictionary:
	var week_idx: int = maxi(0, (maxi(1, world_day) - 1) / 7)
	return FESTIVAL_SNACKS[week_idx % FESTIVAL_SNACKS.size()]


static func wish_for_count(count: int) -> String:
	return LANTERN_WISHES[absi(count) % LANTERN_WISHES.size()]


static func snack_claim_flag(region_id: StringName) -> String:
	return "festival_snack_%s_day" % String(region_id)


static func lantern_claim_flag(region_id: StringName) -> String:
	return "festival_lantern_%s_day" % String(region_id)


static func is_snack_open(gs: GameStateStore, hour: float, rain_intensity: float) -> bool:
	if gs == null or not gs.is_market_day():
		return false
	if rain_intensity >= 0.40:
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= 8.0 and h < 20.0


static func is_lantern_open(gs: GameStateStore, hour: float, rain_intensity: float) -> bool:
	if gs == null or not gs.is_market_day():
		return false
	if rain_intensity >= 0.30:
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= 18.0 or h < 4.5


static func can_claim_snack(gs: GameStateStore, region_id: StringName, hour: float, rain_intensity: float) -> bool:
	if not is_snack_open(gs, hour, rain_intensity):
		return false
	return int(gs.flags.get(snack_claim_flag(region_id), 0)) != gs.world_day


static func can_release_lantern(gs: GameStateStore, region_id: StringName, hour: float, rain_intensity: float) -> bool:
	if not is_lantern_open(gs, hour, rain_intensity):
		return false
	return int(gs.flags.get(lantern_claim_flag(region_id), 0)) != gs.world_day


static func claim_festival_snack(gs: GameStateStore, region_id: StringName) -> Dictionary:
	if gs == null or not gs.is_market_day():
		return {"ok": false}
	var fk: String = snack_claim_flag(region_id)
	if int(gs.flags.get(fk, 0)) == gs.world_day:
		return {"ok": false}
	var snack: Dictionary = snack_for_week(gs.world_day)
	var item_id: StringName = snack["item_id"] as StringName
	gs.flags[fk] = gs.world_day
	gs.add_item(item_id, 1)
	gs.heal_player(gs.total_max_hp())
	gs.restore_mp(gs.total_max_mp())
	gs.stamina = gs.max_stamina
	gs.grant_rewards(SNACK_EXP_REWARD, 0)
	return {
		"ok": true,
		"snack_name": str(snack["name"]),
		"snack_desc": str(snack["desc"]),
		"item_id": item_id,
		"exp": SNACK_EXP_REWARD,
	}


static func release_sky_lantern(gs: GameStateStore, region_id: StringName) -> Dictionary:
	if gs == null or not gs.is_market_day():
		return {"ok": false}
	var fk: String = lantern_claim_flag(region_id)
	if int(gs.flags.get(fk, 0)) == gs.world_day:
		return {"ok": false}
	gs.flags[fk] = gs.world_day
	var total: int = int(gs.flags.get(FLAG_LANTERNS_RELEASED, 0)) + 1
	gs.flags[FLAG_LANTERNS_RELEASED] = total
	gs.restore_mp(gs.total_max_mp())
	gs.grant_rewards(LANTERN_EXP_REWARD, 0)
	return {
		"ok": true,
		"total_released": total,
		"wish": wish_for_count(total - 1),
		"exp": LANTERN_EXP_REWARD,
	}

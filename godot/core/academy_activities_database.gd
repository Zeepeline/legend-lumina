class_name AcademyActivitiesDatabase
extends RefCounted
## Data & logika murni aktivitas interaktif harian di Akademi Sihir Lumina (ala Witchbrook):
## 1) Observatorium Bintang: 7 Rasi Bintang Lumina berputar per day_of_week -> Berkah Bintang harian.
## 2) Rumah Kaca Botani: 3 tahap (kering -> tersiram/otomatis hujan -> mekar hari berikutnya -> panen).
## 3) Kafe Teh Kampus: menu seduhan dinamis sesuai jam & cuaca.
## 4) Praktikum Fokus Lingkaran Rune: latihan mastery jurus & pemulihan MP saat jam kelas.
## Seluruh teks bebas karakter en-dash (U+2013) demi kompatibilitas lumina_pixel.fnt.

const FLAG_ASTRO_ID: String = "astro_blessing_id"
const FLAG_ASTRO_DAY: String = "astro_blessing_day"
const FLAG_GH_STAGE: String = "acad_gh_stage"
const FLAG_GH_WATERED_DAY: String = "acad_gh_watered_day"
const FLAG_GH_RAIN_NOTIFIED_DAY: String = "acad_gh_rain_day"
const FLAG_CAFE_FREE_DAY: String = "acad_cafe_free_day"

const CAFE_PRICE_GOLD: int = 8
const CAFE_HEAL_HP: int = 22
const CAFE_RESTORE_MP: int = 14
const GREENHOUSE_HARVEST_EXP: int = 12
const RUNE_PRACTICE_EXP: int = 12

const DEFAULT_BONUSES: Dictionary = {
	"max_hp": 0,
	"max_mp": 0,
	"atk": 0,
	"def": 0,
	"mag": 0,
	"crit_bonus": 0.0,
	"speed_mult": 1.0,
	"stamina_regen_mult": 1.0,
	"exp_mult": 1.0,
	"gold_mult": 1.0,
}

## 7 Rasi Bintang Lumina (indeks 0..6 = Hari Cahaya .. Hari Pasar).
const CONSTELLATIONS: Array[Dictionary] = [
	{
		"id": &"lantern_dawn",
		"day_of_week": 0,
		"name": "Rasi Lentera Fajar",
		"short": "Lentera",
		"bonus_text": "+2 MAG",
		"lore": "Gugus empat bintang emas berbentuk lentera penuntun para penyihir awal fajar.",
		"color": Color(1.0, 0.88, 0.46, 1.0),
		"stars": [Vector2(0.0, -9.0), Vector2(-6.0, -1.0), Vector2(6.0, -1.0), Vector2(0.0, 7.0)],
		"edges": [[0, 1], [0, 2], [1, 3], [2, 3]],
		"bonuses": {"mag": 2},
	},
	{
		"id": &"wind_compass",
		"day_of_week": 1,
		"name": "Rasi Kompas Angin",
		"short": "Kompas",
		"bonus_text": "+8% Gerak, +15% Stamina",
		"lore": "Lima bintang terang yang menjadi petunjuk arah kafilah melintasi Padang Angin.",
		"color": Color(0.58, 0.92, 1.0, 1.0),
		"stars": [Vector2(0.0, -9.0), Vector2(8.0, 0.0), Vector2(0.0, 8.0), Vector2(-8.0, 0.0), Vector2(0.0, 0.0)],
		"edges": [[0, 4], [1, 4], [2, 4], [3, 4], [0, 1]],
		"bonuses": {"speed_mult": 1.08, "stamina_regen_mult": 1.15},
	},
	{
		"id": &"dew_crown",
		"day_of_week": 2,
		"name": "Rasi Mahkota Embun",
		"short": "Embun",
		"bonus_text": "+12 HP, +2 DEF",
		"lore": "Lengkungan bintang biru jernih yang selalu tampak cemerlang di atas Sungai Senja.",
		"color": Color(0.52, 0.84, 1.0, 1.0),
		"stars": [Vector2(-9.0, 3.0), Vector2(-5.0, -5.0), Vector2(0.0, -7.0), Vector2(5.0, -5.0), Vector2(9.0, 3.0)],
		"edges": [[0, 1], [1, 2], [2, 3], [3, 4]],
		"bonuses": {"max_hp": 12, "def": 2},
	},
	{
		"id": &"lyra_harp",
		"day_of_week": 3,
		"name": "Rasi Lyra",
		"short": "Lyra",
		"bonus_text": "+6 MP, +1 MAG",
		"lore": "Rasi harpa kesayangan para pelajar Akademi; pantulannya paling jernih di Kolam Bintang.",
		"color": Color(0.76, 0.72, 1.0, 1.0),
		"stars": [Vector2(-4.0, -8.0), Vector2(4.0, -7.0), Vector2(-6.0, 2.0), Vector2(5.0, 3.0), Vector2(0.0, 8.0)],
		"edges": [[0, 1], [0, 2], [1, 3], [2, 4], [3, 4]],
		"bonuses": {"max_mp": 6, "mag": 1},
	},
	{
		"id": &"ember_blade",
		"day_of_week": 4,
		"name": "Rasi Bara Purba",
		"short": "Bara",
		"bonus_text": "+2 ATK, +5% Crit",
		"lore": "Garis bintang merah keemasan lambang keteguhan tempaan para kesatria Lumina.",
		"color": Color(1.0, 0.70, 0.42, 1.0),
		"stars": [Vector2(7.0, -8.0), Vector2(1.0, -2.0), Vector2(-4.0, 3.0), Vector2(-7.0, 7.0), Vector2(-1.0, 6.0)],
		"edges": [[0, 1], [1, 2], [2, 3], [2, 4]],
		"bonuses": {"atk": 2, "crit_bonus": 0.05},
	},
	{
		"id": &"north_warden",
		"day_of_week": 5,
		"name": "Rasi Penjaga Utara",
		"short": "Utara",
		"bonus_text": "+2 MAG, +15% EXP",
		"lore": "Bintang penunjuk utara yang menandai puncak aliran mana malam di Hari Bintang.",
		"color": Color(0.74, 0.88, 1.0, 1.0),
		"stars": [Vector2(0.0, -9.0), Vector2(-6.0, -3.0), Vector2(6.0, -3.0), Vector2(-4.0, 5.0), Vector2(4.0, 5.0), Vector2(0.0, 0.0)],
		"edges": [[0, 1], [0, 2], [1, 3], [2, 4], [0, 5], [3, 5], [4, 5]],
		"bonuses": {"mag": 2, "exp_mult": 1.15},
	},
	{
		"id": &"golden_scales",
		"day_of_week": 6,
		"name": "Rasi Timbangan Emas",
		"short": "Timbangan",
		"bonus_text": "+15% Emas, +10% EXP",
		"lore": "Rasi keberuntungan para pedagang dan pelajar yang berkumpul di Hari Pasar.",
		"color": Color(1.0, 0.90, 0.40, 1.0),
		"stars": [Vector2(0.0, -8.0), Vector2(-8.0, -2.0), Vector2(8.0, -2.0), Vector2(-8.0, 5.0), Vector2(8.0, 5.0)],
		"edges": [[0, 1], [0, 2], [1, 3], [2, 4], [1, 2]],
		"bonuses": {"gold_mult": 1.15, "exp_mult": 1.10},
	},
]


static func constellation_for_day(day_of_week: int) -> Dictionary:
	var idx: int = posmod(day_of_week, CONSTELLATIONS.size())
	return CONSTELLATIONS[idx]


static func get_constellation(id: StringName) -> Dictionary:
	for c: Dictionary in CONSTELLATIONS:
		if (c["id"] as StringName) == id:
			return c
	return {}


static func bonuses_for(id: StringName) -> Dictionary:
	var out: Dictionary = DEFAULT_BONUSES.duplicate()
	var c: Dictionary = get_constellation(id)
	if c.is_empty():
		return out
	var b: Dictionary = c.get("bonuses", {}) as Dictionary
	for k: Variant in b.keys():
		out[k] = b[k]
	return out


static func is_observatory_clear_night(hour: float, rain_intensity: float) -> bool:
	if rain_intensity >= 0.25:
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= 18.5 or h < 5.0


static func resolve_greenhouse_stage(gs: GameStateStore, rain_intensity: float, puddle_wetness: float) -> Dictionary:
	if gs == null:
		return {"stage": 0, "auto_watered": false}
	var stage: int = clampi(int(gs.flags.get(FLAG_GH_STAGE, 0)), 0, 2)
	var watered_day: int = int(gs.flags.get(FLAG_GH_WATERED_DAY, 0))
	var auto_watered: bool = false

	if stage == 1 and watered_day > 0 and gs.world_day > watered_day:
		stage = 2
		gs.flags[FLAG_GH_STAGE] = 2

	if stage == 0 and (rain_intensity >= 0.15 or puddle_wetness >= 0.25):
		stage = 1
		gs.flags[FLAG_GH_STAGE] = 1
		gs.flags[FLAG_GH_WATERED_DAY] = gs.world_day
		if int(gs.flags.get(FLAG_GH_RAIN_NOTIFIED_DAY, 0)) != gs.world_day:
			gs.flags[FLAG_GH_RAIN_NOTIFIED_DAY] = gs.world_day
			auto_watered = true

	return {"stage": stage, "auto_watered": auto_watered}


static func water_greenhouse(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	var cur: int = clampi(int(gs.flags.get(FLAG_GH_STAGE, 0)), 0, 2)
	if cur != 0:
		return false
	gs.flags[FLAG_GH_STAGE] = 1
	gs.flags[FLAG_GH_WATERED_DAY] = gs.world_day
	return true


static func harvest_greenhouse(gs: GameStateStore) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var cur: int = clampi(int(gs.flags.get(FLAG_GH_STAGE, 0)), 0, 2)
	if cur < 2:
		return {"ok": false}
	var main_item: StringName = &"ether" if (gs.world_day % 2 == 1) else &"potion"
	gs.add_item(main_item, 1)
	gs.add_item(&"honey", 1)
	gs.grant_rewards(GREENHOUSE_HARVEST_EXP, 0)
	gs.record_env_action("env_herbs_picked", 1)
	gs.flags[FLAG_GH_STAGE] = 0
	gs.flags[FLAG_GH_WATERED_DAY] = 0
	return {
		"ok": true,
		"items": [main_item, &"honey"],
		"exp": GREENHOUSE_HARVEST_EXP,
	}


static func cafe_menu_for(hour: float, rain_intensity: float, gs: GameStateStore) -> Dictionary:
	var h: float = fposmod(hour, 24.0)
	var tea_name: String = "Teh Mint Sungai Senja"
	var flavor: String = "Segarnya daun mint langsung menyegarkan tubuh dan aliran mana."
	if rain_intensity >= 0.10:
		tea_name = "Teh Jahe Madu Gerimis"
		flavor = "Aroma jahe hangat dan madu mengusir dinginnya rintik hujan."
	elif h >= 16.0:
		tea_name = "Teh Chamomile Senja"
		flavor = "Seduhan kelopak senja menenangkan pikiran seusai jam kelas."
	var is_weekend_or_star: bool = gs != null and ((not gs.is_academy_study_day()) or gs.day_of_week() == 5)
	var free_available: bool = is_weekend_or_star and gs != null and int(gs.flags.get(FLAG_CAFE_FREE_DAY, 0)) != gs.world_day
	var cost: int = 0 if free_available else CAFE_PRICE_GOLD
	return {
		"name": tea_name,
		"flavor": flavor,
		"cost": cost,
		"is_free_perk": free_available,
		"heal_hp": CAFE_HEAL_HP,
		"restore_mp": CAFE_RESTORE_MP,
	}


static func rune_practice_flag(rune_id: StringName) -> String:
	return "acad_rune_%s_day" % String(rune_id)


static func can_practice_rune(gs: GameStateStore, rune_id: StringName, hour: float, rain_intensity: float) -> bool:
	if gs == null:
		return false
	if AcademyAtmosphereRig.practice_rune_alpha(hour, gs.is_academy_study_day(), rain_intensity) < 0.25:
		return false
	return int(gs.flags.get(rune_practice_flag(rune_id), 0)) != gs.world_day


static func complete_rune_practice(gs: GameStateStore, rune_id: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var fk: String = rune_practice_flag(rune_id)
	if int(gs.flags.get(fk, 0)) == gs.world_day:
		return {"ok": false}
	gs.flags[fk] = gs.world_day
	var sk_id: StringName = gs.active_skill_id if gs.active_skill_id != &"" else &"fire"
	gs.restore_mp(gs.total_max_mp())
	gs.grant_rewards(RUNE_PRACTICE_EXP, 0)
	gs.record_skill_use(sk_id)
	var uses_after: int = gs.record_skill_use(sk_id)
	return {
		"ok": true,
		"skill_id": sk_id,
		"uses_after": uses_after,
		"exp": RUNE_PRACTICE_EXP,
	}

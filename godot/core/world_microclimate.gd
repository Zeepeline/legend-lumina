class_name WorldMicroclimate
extends RefCounted
## Kurva mikroklimat & ritme waktu-satwa murni Benua Lumina (0 ketergantungan scene):
## - Embun pagi alami 05:30–08:30 (menguap halus saat matahari naik, berhenti saat hujan/malam).
## - Ritme aktivitas satwa siang vs malam (kupu-kupu/burung/camar/capung vs kunang-kunang/katak/burung hantu).
## - Penyelarasan jam ambien malam lintas bioma alami.

const DEW_START_HOUR: float = 5.35
const DEW_PEAK_START: float = 6.15
const DEW_PEAK_END: float = 7.45
const DEW_END_HOUR: float = 8.65

const BIOME_DEW_WEIGHTS: Dictionary = {
	&"river_valley": 1.00,
	&"wetland": 1.00,
	&"pine_highlands": 0.90,
	&"flower_meadow": 0.55,
	&"woodland": 0.65,
	&"autumn_woods": 0.50,
	&"grassland": 0.35,
	&"coastal": 0.45,
	&"golden_steppe": 0.20,
}

const REGION_DEW_WEIGHTS: Dictionary = {
	&"river": 1.00,
	&"lake": 0.95,
	&"swamp": 1.00,
	&"forest": 0.60,
	&"deepwood": 0.70,
	&"desa_rempah": 0.65,
	&"desa_pesisir": 0.55,
	&"village": 0.40,
	&"desa_pertanian": 0.45,
	&"meadow": 0.30,
}


## Faktor embun pagi [0.0..1.0]: naik lembut 05:21–06:09, penuh 06:09–07:27, menguap 07:27–08:39.
static func morning_dew_factor(world_hour: float, rain_intensity: float = 0.0) -> float:
	var h: float = fposmod(world_hour, 24.0)
	if h < DEW_START_HOUR or h > DEW_END_HOUR:
		return 0.0
	var base: float = 1.0
	if h < DEW_PEAK_START:
		var t_in: float = clampf((h - DEW_START_HOUR) / (DEW_PEAK_START - DEW_START_HOUR), 0.0, 1.0)
		base = t_in * t_in * (3.0 - 2.0 * t_in)
	elif h > DEW_PEAK_END:
		var t_out: float = clampf((DEW_END_HOUR - h) / (DEW_END_HOUR - DEW_PEAK_END), 0.0, 1.0)
		base = t_out * t_out * (3.0 - 2.0 * t_out)
	var rain_damp: float = clampf(1.0 - rain_intensity * 1.25, 0.0, 1.0)
	return clampf(base * rain_damp, 0.0, 1.0)


static func biome_dew_weight(biome_id: StringName) -> float:
	if BIOME_DEW_WEIGHTS.has(biome_id):
		return float(BIOME_DEW_WEIGHTS[biome_id])
	if REGION_DEW_WEIGHTS.has(biome_id):
		return float(REGION_DEW_WEIGHTS[biome_id])
	return 0.0


static func effective_morning_dew(world_hour: float, biome_or_region: StringName, rain_intensity: float = 0.0) -> float:
	return morning_dew_factor(world_hour, rain_intensity) * biome_dew_weight(biome_or_region)


## Satwa siang (kupu-kupu, capung, camar) aktif 06:00–17:45 dan menepi penuh saat malam atau hujan.
static func diurnal_critter_alpha(world_hour: float, rain_intensity: float = 0.0) -> float:
	if rain_intensity >= 0.22:
		return 0.0
	var h: float = fposmod(world_hour, 24.0)
	var time_k: float = 0.0
	if h >= 6.5 and h <= 17.25:
		time_k = 1.0
	elif h >= 5.5 and h < 6.5:
		time_k = clampf((h - 5.5) / 1.0, 0.0, 1.0)
	elif h > 17.25 and h <= 18.75:
		time_k = clampf((18.75 - h) / 1.5, 0.0, 1.0)
	var rain_k: float = clampf(1.0 - rain_intensity / 0.22, 0.0, 1.0)
	return clampf(time_k * rain_k, 0.0, 1.0)


## Satwa malam (kunang-kunang non-deepwood, burung hantu) aktif mulai 18:15 hingga 05:30.
static func nocturnal_critter_alpha(world_hour: float, rain_intensity: float = 0.0) -> float:
	var h: float = fposmod(world_hour, 24.0)
	var time_k: float = 0.0
	if h >= 19.5 or h <= 4.75:
		time_k = 1.0
	elif h >= 18.0 and h < 19.5:
		time_k = clampf((h - 18.0) / 1.5, 0.0, 1.0)
	elif h > 4.75 and h <= 5.75:
		time_k = clampf((5.75 - h) / 1.0, 0.0, 1.0)
	var rain_k: float = clampf(1.0 - rain_intensity * 0.75, 0.15, 1.0)
	return clampf(time_k * rain_k, 0.0, 1.0)


## Katak rawa paling aktif saat senja/malam, pagi berembun, atau saat hujan turun.
static func frog_activity_factor(world_hour: float, rain_intensity: float = 0.0) -> float:
	var night_k: float = nocturnal_critter_alpha(world_hour, 0.0)
	var dew_k: float = morning_dew_factor(world_hour, 0.0) * 0.75
	var rain_k: float = clampf(rain_intensity * 1.2, 0.0, 1.0)
	return clampf(maxf(0.32, maxf(night_k, maxf(dew_k, rain_k))), 0.0, 1.0)


## Burung liar aktif saat cerah pagi hingga senja (05:45–18:15) dan meneduh saat hujan.
static func are_wild_birds_out(world_hour: float, rain_intensity: float = 0.0) -> bool:
	if rain_intensity >= 0.18:
		return false
	var h: float = fposmod(world_hour, 24.0)
	return h >= 5.75 and h < 18.25


## Jam ambien malam konsisten di seluruh sistem audio (19:30–05:00).
static func is_night_ambience_hour(world_hour: float) -> bool:
	var h: float = fposmod(world_hour, 24.0)
	return h >= 19.5 or h < 5.0


## Jam paduan suara fajar burung pagi (05:30–07:45, tidak hujan).
static func is_dawn_chorus_hour(world_hour: float, rain_intensity: float = 0.0) -> bool:
	if rain_intensity >= 0.18:
		return false
	var h: float = fposmod(world_hour, 24.0)
	return h >= 5.5 and h <= 7.75

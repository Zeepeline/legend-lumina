class_name GameStateStore
extends Node

static var ref: GameStateStore = null

const DEFAULT_MAP: String = "res://maps/village.tscn"
const DEFAULT_SPAWN: StringName = &"default"
## Prologue (story stage 1-2) respawn point: back at the riverbank, not the village,
## otherwise dying skips the tutorial and triggers the village-arrival cutscene.
const PROLOG_RESPAWN_MAP: String = "res://maps/river.tscn"
const AVAILABLE_SKINS: Array[StringName] = [&"mc2_slave", &"mc2"]
const DEFAULT_HERO_PRESET: StringName = &"arka_asli"
const HERO_PRESETS: Array[Dictionary] = [
	{
		"id": &"arka_asli",
		"name": "Arka Asli",
		"short_name": "Arka",
		"subtitle": "Tunik Hijau · Pengelana",
		"skin": "hero_arka_v7",
	},
	{
		"id": &"ksatria_perak",
		"name": "Ksatria Perak",
		"short_name": "Ksatria",
		"subtitle": "Zirah Rantai · Spike Perak",
		"skin": "hero_knight_v7",
	},
	{
		"id": &"akademi_pangeran",
		"name": "Akademi Pangeran",
		"short_name": "Akademi",
		"subtitle": "Jubah Cahaya · Pangeran",
		"skin": "hero_academy_v7",
	},
	{
		"id": &"penjelajah_wolf",
		"name": "Penjelajah Wolf",
		"short_name": "Penjelajah",
		"subtitle": "Rompi Kulit · Wolf-Cut",
		"skin": "hero_ranger_v7",
	},
	{
		"id": &"beku_ronin",
		"name": "Beku Ronin",
		"short_name": "Beku Ronin",
		"subtitle": "Mantel Beku · Kuncir Ronin",
		"skin": "hero_frost_v7",
	},
	{
		"id": &"ksatria_helm",
		"name": "Ksatria Helm",
		"short_name": "Helm Baja",
		"subtitle": "Zirah Baja · Jubah Biru",
		"skin": "hero_knight_helm_v7",
	},
]
const MAX_FLASK_CAPACITY: int = 6

static var _hero_sheet_cache: Dictionary = {}

var hp: int = 100
var max_hp: int = 100
var stat_points: int = 3
var mp: int = 30
var max_mp: int = 30
var stamina: float = 180.0
var max_stamina: float = 180.0
var flask_charges: int = 3
var flask_max: int = 3
var level: int = 1
var exp: int = 0
var gold: int = 40
var attack: int = 10
var defense: int = 4
var magic: int = 8
var equipped_weapon_id: StringName = &""
var equipped_armor_id: StringName = &"cloth_tunic"
var equipped_charm_id: StringName = &""
var owned_weapons: Array[StringName] = []
var owned_armors: Array[StringName] = [&"cloth_tunic"]
var owned_charms: Array[StringName] = []
## Tingkat tempa perlengkapan (+1 s/d +3): weapon_id/armor_id -> int.
var weapon_upgrades: Dictionary = {}
var armor_upgrades: Dictionary = {}
## Efek status tempur aktif pada pemain (status_id -> sisa detik).
var active_statuses: Dictionary = {}
var _status_tick_accum: Dictionary = {}
var skin_id: StringName = &"mc2_slave"
var hero_preset_id: StringName = DEFAULT_HERO_PRESET
## Pakaian dasar karakter (tersimpan). Zirah terpasang ditumpuk di atasnya lewat visible_appearance().
var appearance: CharacterAppearance = default_appearance_for(DEFAULT_HERO_PRESET)
var show_armor: bool = true
var player_name: String = "Arka"
var story_stage: int = 0
var relaxed_mode: bool = false
var current_map: String = DEFAULT_MAP
var spawn_id: StringName = DEFAULT_SPAWN
var visited_maps: Array[String] = [DEFAULT_MAP]
var learned_skills: Array[StringName] = [&"fire"]
var active_skill_id: StringName = &"fire"
var basic_style_id: StringName = &"ragam_petinju"
var finisher_id: StringName = &"ragam_petinju_4"
## Rantai Jurus susunan pemain (4 slot, &"" = kosong). Lihat ComboDatabase.
var combo_branching: bool = true
var combo_weapon_moves: bool = false
var combo_chain: Array[StringName] = ComboDatabase.default_chain()
var skill_uses: Dictionary = {}
var claimed_quests: Array[StringName] = []
var accepted_quests: Array[StringName] = []
var kill_count: int = 0
var defeated_enemies: Dictionary = {}
var craft_count: int = 0
var fish_count: int = 0
const DEFAULT_MUSIC_VOLUME: float = 0.75
const DAYS_PER_WEEK: int = 7
const DAY_NAMES: Array[String] = [
	"Hari Cahaya",
	"Hari Angin",
	"Hari Rimba",
	"Hari Air",
	"Hari Bara",
	"Hari Bintang",
	"Hari Pasar",
]
const DAY_SHORT_NAMES: Array[String] = [
	"Cah", "Ang", "Rmb", "Air", "Bar", "Bnt", "Psr",
]
var music_volume: float = DEFAULT_MUSIC_VOLUME
var sfx_volume: float = 0.85
var world_hour: float = 9.0
var world_day: int = 1
var is_indoor: bool = false
var is_dark_cave: bool = false
var flags: Dictionary = {}
var inventory: Dictionary = {"potion": 2, "ether": 1}
var play_time_sec: float = 0.0
var touch_controls_override: int = -1
## Bidik bantu: saat menyerang, pemain otomatis menghadap musuh terdekat (bawaan aktif).
var aim_assist: bool = true
## Kualitas efek suasana (shader split-toning, sunbeams, pantulan air, understory): true = Penuh, false = Hemat (Android).
var visual_quality_high: bool = true
## Penunjuk arah misi kontekstual di HUD kanan atas: true = Aktif, false = Mati.
var quest_compass: bool = true
## Minimap sudut layar luar ruangan (toggle tombol N atau Menu Jeda): true = Aktif, false = Mati.
var show_minimap: bool = true
const CAMERA_ZOOM_WIDE: float = 0.75
const CAMERA_ZOOM_CLOSE: float = 1.0
## Jarak kamera luar ruangan: true = Luas (0.75x diorama), false = Dekat (1.0x fokus aksi/Android).
var camera_wide: bool = true
## Kekuatan getar layar tempur/dampak (aksesibilitas): 1.0 = Penuh, 0.5 = Ringan, 0.0 = Minim/Mati.
var camera_shake_strength: float = 1.0
## Kamera mengintip ke arah gerak/bidik (look-ahead): true = Aktif, false = Mati (preset Minim).
var camera_look_ahead: bool = true
## Buff masakan hangat aktif (id resep dari CookingDatabase & sisa durasi detik).
var active_meal_id: StringName = &""
var meal_buff_timer: float = 0.0
## Rested Buff ala Valheim dari tidur di Rumah Arka (sisa durasi detik & level kenyamanan).
var rested_buff_timer: float = 0.0
var rested_comfort_level: int = 0
## Durasi & bonus olesan Minyak Bilah Api pada senjata (+3 ATK & status Bakar saat menebas).
const FIRE_BLADE_DURATION: float = 60.0
const FIRE_BLADE_ATK_BONUS: int = 3
var fire_blade_timer: float = 0.0
## Jejak Cahaya (Corpse Run): emas yang jatuh di lokasi gugur terakhir dan dapat diambil kembali.
var lost_gold_amount: int = 0
var lost_gold_map: String = ""
var lost_gold_pos: Vector2 = Vector2.ZERO
var _defeat_recorded: bool = false
## Ikatan persahabatan 8 tokoh sekutu kunci (npc_id -> poin 0..100).
var npc_bonds: Dictionary = {}
## Aliran sinergi tempur aktif (ArchetypeDatabase).
var active_archetype_id: StringName = &"wanderer"
## Fasilitas pemugaran Markas Rumah Arka yang telah dibangun (HomesteadDatabase).
var homestead_upgrades: Array[StringName] = []
## Ensiklopedia spesies ikan hasil pancingan (species_id -> {"count": int, "max_cm": int}).
var caught_fish_species: Dictionary = {}
## Pin tujuan eksplorasi kustom di Peta Benua.
var map_pin_active: bool = false
var map_pin_world_pos: Vector2 = Vector2.ZERO
## Tampilkan pin lokasi NPC sekutu utama secara real-time di Peta Benua (R-05).
var show_map_npcs: bool = true
## Batas waktu cooldown/respawn Micro-POI & properti dunia berbasis play_time_sec (id -> deadline_sec).
var world_cooldowns: Dictionary = {}

var _hour_emit_accum: float = 0.0
var _sim_accum_hours: float = 0.0
## Simulasi 2-Tier Transportasi (7 armada kafilah/perahu) & Ekonomi Regional Anti-Eksploitasi.
var transport_sim: WorldTransportSim = null
var economy_sim: WorldEconomySim = null


func _ensure_world_sims() -> void:
	if economy_sim == null:
		economy_sim = WorldEconomySim.new()
		economy_sim.try_daily_reset(world_day, play_time_sec)
	if transport_sim == null:
		transport_sim = WorldTransportSim.new()


func advance_world_sim_hours(dh: float) -> Array[Dictionary]:
	_ensure_world_sims()
	if dh <= 0.0:
		return []
	if economy_sim != null:
		economy_sim.advance_sim_hours(dh)
	if transport_sim == null:
		return []
	var is_raining: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.is_raining_active()
	return transport_sim.advance_sim_hours(dh, is_raining, world_day, economy_sim)


func advance_world_hours(dh: float) -> void:
	_ensure_world_sims()
	if not is_finite(dh) or dh <= 0.0:
		return
	_migrate_legacy_tax_permit_flag()
	if _sim_accum_hours > 0.0:
		advance_world_sim_hours(_sim_accum_hours)
		_sim_accum_hours = 0.0
	var rem_hours: float = dh
	var crossed_midnight: bool = false
	while rem_hours > 0.0:
		var step_to_midnight: float = maxf(0.0, 24.0 - world_hour)
		if step_to_midnight > 0.0 and rem_hours < step_to_midnight:
			advance_world_sim_hours(rem_hours)
			world_hour += rem_hours
			rem_hours = 0.0
		else:
			if step_to_midnight > 0.0:
				advance_world_sim_hours(step_to_midnight)
				rem_hours = maxf(0.0, rem_hours - step_to_midnight)
				if rem_hours < 0.00001:
					rem_hours = 0.0
			world_hour = 0.0
			world_day += 1
			_on_world_day_advanced()
			crossed_midnight = true
	world_hour = clampf(world_hour, 0.0, 23.9999)
	if EventsBus.ref != null:
		if crossed_midnight:
			EventsBus.ref.day_changed.emit(world_day, day_of_week())
		EventsBus.ref.time_of_day_changed.emit(world_hour)


func _on_world_day_advanced() -> void:
	_ensure_world_sims()
	if economy_sim != null:
		economy_sim.try_daily_reset(world_day, play_time_sec)
	if transport_sim != null:
		transport_sim.on_new_day(world_day, flags, economy_sim)
	reconcile_daily_and_tax_flags()
	prune_expired_world_cooldowns()


## Memangkas terpusat seluruh flag klaim harian lintas database Benua Lumina agar ukuran flags tetap O(1).
func _prune_all_daily_flags() -> void:
	if flags.is_empty():
		return
	CaravanTradeDatabase.prune_old_flags(self)
	GuildCommissionDatabase.prune_old_flags(self)
	AnglerGuildDatabase.prune_old_flags(self)
	WorldEncounterSpawner.prune_old_flags(self)
	MarketFestivalDatabase.prune_old_flags(self)
	DistrictLifeDatabase.prune_old_flags(self)
	AcademyActivitiesDatabase.prune_old_flags(self)
	CivicInteriorDatabase.prune_old_flags(self)
	InteriorStoryDatabase.prune_old_flags(self)
	BondDatabase.prune_old_flags(self)
	_prune_old_auction_flags()


## Memangkas seluruh flag lelang siklus lama (auc_<old_cyc>_<slot>) tanpa rujukan siklik ke ShopMenu.
func _prune_old_auction_flags() -> void:
	if flags.is_empty():
		return
	var cur_cyc: int = int(floor((float(maxi(1, world_day) - 1) * 24.0 + clampf(world_hour, 0.0, 23.999)) / 6.0))
	var stale_keys: Array[Variant] = []
	var active_slots: Dictionary = {}
	for raw_k: Variant in flags.keys():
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
		if bool(flags[raw_k]):
			active_slots[slot_idx] = true
		if not (raw_k is String):
			stale_keys.append(raw_k)
	for sk: Variant in stale_keys:
		flags.erase(sk)
	for slot_v: Variant in active_slots.keys():
		var canonical_k: String = "auc_%d_%d" % [cur_cyc, int(slot_v)]
		if not flags.has(canonical_k):
			flags[canonical_k] = true


const _DAILY_PREFIX_COMM_TAKE: String = "comm_take_"
const _DAILY_PREFIX_COMM_DONE: String = "comm_done_"
const _DAILY_PREFIX_CARAVAN_BARTER: String = "caravan_barter_"


static func _to_float_raw(v: Variant, fallback: float = -1.0) -> float:
	if v is float:
		return v as float
	if v is int:
		return float(v as int)
	if v is String or v is StringName:
		var s: String = str(v)
		if s.is_valid_float():
			return s.to_float()
	return fallback


static func _to_int_raw(v: Variant, fallback: int = 0) -> int:
	if v is int:
		return v as int
	if v is float:
		var fv: float = v as float
		return int(fv) if is_finite(fv) else fallback
	if v is String or v is StringName:
		var s: String = str(v)
		if s.is_valid_int():
			return s.to_int()
	return fallback


func _world_total_hours() -> float:
	var safe_h: float = clampf(world_hour, 0.0, 24.0) if is_finite(world_hour) else 0.0
	return float(maxi(1, world_day) - 1) * 24.0 + safe_h


func _migrate_legacy_tax_permit_flag() -> void:
	var has_str: bool = flags.has("serikat_tax_exempt_permit")
	var has_sn: bool = flags.has(&"serikat_tax_exempt_permit")
	if not has_str and not has_sn:
		return
	var active_legacy: bool = (
		bool(flags.get("serikat_tax_exempt_permit", false))
		or bool(flags.get(&"serikat_tax_exempt_permit", false))
	)
	if has_str:
		flags.erase("serikat_tax_exempt_permit")
	if has_sn:
		flags.erase(&"serikat_tax_exempt_permit")
	if active_legacy:
		grant_guild_tax_exemption(24.0)


func grant_guild_tax_exemption(hours: float = 24.0) -> void:
	if not is_finite(hours) or hours <= 0.0:
		return
	var now_h: float = _world_total_hours()
	var raw_prev: Variant = flags.get("guild_tax_exempt_until_h", flags.get(&"guild_tax_exempt_until_h", -1.0))
	var prev_raw: float = _to_float_raw(raw_prev, -1.0)
	if not is_finite(prev_raw) or prev_raw > now_h + 24.0:
		prev_raw = now_h
	if flags.has(&"guild_tax_exempt_until_h"):
		flags.erase(&"guild_tax_exempt_until_h")
	var until_h: float = now_h + hours
	flags["guild_tax_exempt_until_h"] = maxf(prev_raw, until_h)


func has_guild_tax_exemption() -> bool:
	if bool(flags.get("serikat_tax_exempt_permit", false)) or bool(flags.get(&"serikat_tax_exempt_permit", false)):
		return true
	if flags.has("guild_tax_exempt_until_h") or flags.has(&"guild_tax_exempt_until_h"):
		var raw_u: Variant = flags.get("guild_tax_exempt_until_h", flags.get(&"guild_tax_exempt_until_h", -1.0))
		var until_h: float = _to_float_raw(raw_u, -1.0)
		return is_finite(until_h) and until_h > 0.0 and _world_total_hours() < until_h
	var raw_d: Variant = flags.get("guild_tax_exempt_day", flags.get(&"guild_tax_exempt_day", 0))
	return _to_int_raw(raw_d, 0) == world_day


## Rekonsiliasi satu pintu izin bebas pajak Serikat (migrasi boolean legacy, clamp 24 jam anti-freeze)
## dan pemangkasan universal kunci harian komisi/barter (`!= world_day`, aman untuk `String` & `StringName`).
func reconcile_daily_and_tax_flags() -> void:
	_migrate_legacy_tax_permit_flag()
	if flags.is_empty():
		return

	var now_h: float = _world_total_hours()
	var has_until_str: bool = flags.has("guild_tax_exempt_until_h")
	var has_until_sn: bool = flags.has(&"guild_tax_exempt_until_h")
	if has_until_str or has_until_sn:
		var raw_u: Variant = flags.get("guild_tax_exempt_until_h", flags.get(&"guild_tax_exempt_until_h", -1.0))
		var until_h: float = _to_float_raw(raw_u, -1.0)
		if has_until_sn:
			flags.erase(&"guild_tax_exempt_until_h")
		if not is_finite(until_h) or until_h <= 0.0 or now_h >= until_h:
			flags.erase("guild_tax_exempt_until_h")
			flags.erase("guild_tax_exempt_day")
			flags.erase(&"guild_tax_exempt_day")
		else:
			if until_h > now_h + 24.0:
				until_h = now_h + 24.0
			flags["guild_tax_exempt_until_h"] = until_h
			if flags.has(&"guild_tax_exempt_day"):
				var d_sn: int = _to_int_raw(flags.get(&"guild_tax_exempt_day", 0), 0)
				flags.erase(&"guild_tax_exempt_day")
				if d_sn == world_day:
					flags["guild_tax_exempt_day"] = world_day
			if flags.has("guild_tax_exempt_day") and _to_int_raw(flags.get("guild_tax_exempt_day", 0), 0) != world_day:
				flags.erase("guild_tax_exempt_day")
	else:
		if flags.has(&"guild_tax_exempt_day"):
			var leg_d_sn: int = _to_int_raw(flags.get(&"guild_tax_exempt_day", 0), 0)
			flags.erase(&"guild_tax_exempt_day")
			if leg_d_sn == world_day:
				flags["guild_tax_exempt_day"] = world_day
		if flags.has("guild_tax_exempt_day") and _to_int_raw(flags.get("guild_tax_exempt_day", 0), 0) != world_day:
			flags.erase("guild_tax_exempt_day")

	var stale_keys: Array[Variant] = []
	for raw_k: Variant in flags.keys():
		var k_str: String = str(raw_k)
		var rest: String = ""
		if k_str.begins_with(_DAILY_PREFIX_COMM_TAKE):
			rest = k_str.substr(_DAILY_PREFIX_COMM_TAKE.length())
		elif k_str.begins_with(_DAILY_PREFIX_COMM_DONE):
			rest = k_str.substr(_DAILY_PREFIX_COMM_DONE.length())
		elif k_str.begins_with(_DAILY_PREFIX_CARAVAN_BARTER):
			rest = k_str.substr(_DAILY_PREFIX_CARAVAN_BARTER.length())
		else:
			continue
		var sep_idx: int = rest.find("_")
		if sep_idx <= 0:
			continue
		var day_str: String = rest.substr(0, sep_idx)
		if day_str.is_valid_int() and day_str.to_int() != world_day:
			stale_keys.append(raw_k)
	for rk: Variant in stale_keys:
		flags.erase(rk)
	_prune_all_daily_flags()


func _enter_tree() -> void:
	ref = self


func _ready() -> void:
	_ensure_world_sims()
	set_process(true)


func _process(delta: float) -> void:
	if not get_tree().paused:
		play_time_sec += delta
		if economy_sim != null and world_day > economy_sim.last_reset_day():
			economy_sim.try_daily_reset(world_day, play_time_sec)
		if not active_statuses.is_empty():
			tick_statuses(delta)
		if meal_buff_timer > 0.0:
			meal_buff_timer = maxf(0.0, meal_buff_timer - delta)
			if meal_buff_timer <= 0.0:
				active_meal_id = &""
				_emit_stats()
		if rested_buff_timer > 0.0:
			rested_buff_timer = maxf(0.0, rested_buff_timer - delta)
			if rested_buff_timer <= 0.0:
				rested_comfort_level = 0
				hp = mini(hp, total_max_hp())
				_emit_stats()
		if fire_blade_timer > 0.0:
			fire_blade_timer = maxf(0.0, fire_blade_timer - delta)
			if fire_blade_timer <= 0.0:
				_emit_stats()
		if not is_indoor and not is_dark_cave:
			var dh: float = delta / 25.0
			var next_hour: float = world_hour + dh
			if next_hour >= 24.0:
				advance_world_hours(dh)
				_hour_emit_accum = 0.0
			else:
				world_hour = next_hour
				_sim_accum_hours += dh
				if _sim_accum_hours >= 0.01:
					advance_world_sim_hours(_sim_accum_hours)
					_sim_accum_hours = 0.0
				_hour_emit_accum += delta
				if _hour_emit_accum >= 0.4:
					_hour_emit_accum = 0.0
					if EventsBus.ref != null:
						EventsBus.ref.time_of_day_changed.emit(world_hour)


func day_of_week() -> int:
	return posmod(world_day - 1, DAYS_PER_WEEK)


func day_name() -> String:
	return DAY_NAMES[day_of_week()]


func day_short_name() -> String:
	return DAY_SHORT_NAMES[day_of_week()]


func is_market_day() -> bool:
	return day_of_week() == 6


func is_academy_study_day() -> bool:
	return day_of_week() < 5


func set_world_day(day: int) -> void:
	var prev_day: int = world_day
	world_day = maxi(1, day)
	_ensure_world_sims()
	if world_day < prev_day:
		if economy_sim != null:
			economy_sim.clamp_clock_bounds(world_day, play_time_sec)
		if transport_sim != null:
			transport_sim.clamp_clock_bounds(world_day, economy_sim)
	_on_world_day_advanced()
	if EventsBus.ref != null:
		EventsBus.ref.day_changed.emit(world_day, day_of_week())


func _emit_stats() -> void:
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()


func _emit_inventory() -> void:
	if EventsBus.ref != null:
		EventsBus.ref.inventory_changed.emit()


func bond_bonuses() -> Dictionary:
	return BondDatabase.compute_bond_bonuses(npc_bonds)


func collection_bonuses() -> Dictionary:
	return CollectionDatabase.compute_bonuses(self)


func has_homestead_upgrade(id: StringName) -> bool:
	return homestead_upgrades.has(id)


func charm_bonuses() -> Dictionary:
	return CharmDatabase.bonuses_for(equipped_charm_id)


func charm_speed_mult() -> float:
	return float(charm_bonuses()["speed_mult"])


func charm_stamina_regen_mult() -> float:
	return float(charm_bonuses()["stamina_regen_mult"])


func charm_mp_discount() -> int:
	return int(charm_bonuses()["mp_discount"])


## Biaya MP efektif jurus setelah diskon aliran (mist_stalker / lumina_archmage) dan jimat.
## Lantai default 1 MP agar diskon aliran dan jimat (mis. fire 3 MP -> 2 MP / 1 MP) terasa penuh.
func effective_skill_mp_cost(sk_id: StringName, min_floor: int = 1) -> int:
	var sk: Dictionary = SkillDatabase.get_skill(sk_id)
	if sk.is_empty():
		return 0
	var base_cost: int = int(sk.get("mp_cost", CombatMath.MP_FIREBALL))
	var cost: int = base_cost
	var arch_disc: int = int(ArchetypeDatabase.bonuses_for(active_archetype_id).get("mp_discount", 0))
	if arch_disc > 0:
		if active_archetype_id == &"mist_stalker":
			if sk_id == &"venom" or sk_id == &"nova":
				cost -= arch_disc
		else:
			cost -= arch_disc
	var charm_disc: int = charm_mp_discount()
	if charm_disc > 0:
		cost -= charm_disc
	var floor_mp: int = maxi(1, mini(base_cost, min_floor))
	return maxi(floor_mp, cost)


func charm_status_duration_mult() -> float:
	return float(charm_bonuses()["status_dur_mult"])


func is_immune_to_status(status_id: StringName) -> bool:
	var cb: Dictionary = charm_bonuses()
	match status_id:
		&"poison":
			return bool(cb["immune_poison"])
		&"freeze":
			return bool(cb["immune_freeze"]) or meal_grants_freeze_immunity() or ForgeRuneDatabase.equipped_armor_grants_freeze_immunity(self)
		&"burn":
			return bool(cb["immune_burn"])
		_:
			return false


func get_weapon_upgrade_level(id: StringName) -> int:
	if id == &"":
		return 0
	return clampi(int(weapon_upgrades.get(String(id), 0)), 0, CraftLogic.MAX_FORGE_LEVEL)


func get_armor_upgrade_level(id: StringName) -> int:
	if id == &"":
		return 0
	return clampi(int(armor_upgrades.get(String(id), 0)), 0, CraftLogic.MAX_FORGE_LEVEL)


func total_max_hp() -> int:
	var arm: ArmorData = ItemDatabase.get_armor(equipped_armor_id)
	var arm_up_hp: int = CraftLogic.armor_upgrade_hp(get_armor_upgrade_level(equipped_armor_id))
	var arch_hp: int = int(ArchetypeDatabase.bonuses_for(active_archetype_id).get("max_hp", 0))
	return max_hp + arm.max_hp_bonus + arm_up_hp + arch_hp + rested_hp_bonus() + int(charm_bonuses()["max_hp"]) + int(bond_bonuses()["max_hp"]) + int(collection_bonuses()["max_hp"]) + int(astro_bonuses()["max_hp"])


func total_max_mp() -> int:
	var home_mp: int = 6 if has_homestead_upgrade(&"arcane_study") else 0
	var arch_mp: int = int(ArchetypeDatabase.bonuses_for(active_archetype_id).get("max_mp", 0))
	var rune_mp: int = ForgeRuneDatabase.equipped_rune_max_mp(self)
	return max_mp + home_mp + arch_mp + rune_mp + int(charm_bonuses()["max_mp"]) + int(bond_bonuses()["max_mp"]) + int(collection_bonuses()["max_mp"]) + int(astro_bonuses()["max_mp"])


func total_attack() -> int:
	var wpn: WeaponData = ItemDatabase.get_weapon(equipped_weapon_id)
	var wpn_up_atk: int = CraftLogic.weapon_upgrade_atk(get_weapon_upgrade_level(equipped_weapon_id))
	var home_atk: int = 1 if has_homestead_upgrade(&"workshop") else 0
	var oil_atk: int = FIRE_BLADE_ATK_BONUS if fire_blade_timer > 0.0 else 0
	var arch_atk: int = int(ArchetypeDatabase.bonuses_for(active_archetype_id).get("atk", 0))
	return attack + wpn.damage_bonus + wpn_up_atk + arch_atk + meal_attack_bonus() + home_atk + oil_atk + rested_atk_bonus() + int(charm_bonuses()["atk"]) + int(bond_bonuses()["atk"]) + int(collection_bonuses()["atk"]) + int(astro_bonuses()["atk"])


func home_comfort_level() -> int:
	return HomesteadDatabase.comfort_level(homestead_upgrades, bool(flags.get("ember_lantern_crafted", false)))


func rested_hp_bonus() -> int:
	if rested_buff_timer <= 0.0 or rested_comfort_level <= 0:
		return 0
	return int(HomesteadDatabase.rested_buff_stats(rested_comfort_level).get("max_hp_bonus", 0))


func rested_atk_bonus() -> int:
	if rested_buff_timer <= 0.0 or rested_comfort_level <= 0:
		return 0
	return int(HomesteadDatabase.rested_buff_stats(rested_comfort_level).get("atk_bonus", 0))


func rested_stamina_regen_mult() -> float:
	if rested_buff_timer <= 0.0 or rested_comfort_level <= 0:
		return 1.0
	return float(HomesteadDatabase.rested_buff_stats(rested_comfort_level).get("stamina_regen_mult", 1.0))


func apply_rested_buff() -> Dictionary:
	var lv: int = home_comfort_level()
	var stats: Dictionary = HomesteadDatabase.rested_buff_stats(lv)
	rested_comfort_level = lv
	rested_buff_timer = float(stats.get("duration_sec", 180.0))
	hp = total_max_hp()
	mp = total_max_mp()
	stamina = max_stamina
	_emit_stats()
	return stats


func total_defense() -> int:
	var arm: ArmorData = ItemDatabase.get_armor(equipped_armor_id)
	var arm_up_def: int = CraftLogic.armor_upgrade_def(get_armor_upgrade_level(equipped_armor_id))
	var arch_def: int = int(ArchetypeDatabase.bonuses_for(active_archetype_id).get("def", 0))
	return defense + arm.defense_bonus + arm_up_def + meal_defense_bonus() + arch_def + int(charm_bonuses()["def"]) + int(bond_bonuses()["def"]) + int(collection_bonuses()["def"]) + int(astro_bonuses()["def"])


func total_crit_bonus() -> float:
	var wpn_up_crit: float = CraftLogic.weapon_upgrade_crit(get_weapon_upgrade_level(equipped_weapon_id))
	var arch_crit: float = float(ArchetypeDatabase.bonuses_for(active_archetype_id).get("crit_bonus", 0.0))
	return wpn_up_crit + arch_crit + float(charm_bonuses()["crit_bonus"]) + float(bond_bonuses()["crit_bonus"]) + float(collection_bonuses()["crit_bonus"]) + float(astro_bonuses()["crit_bonus"])


func meal_speed_mult() -> float:
	if active_meal_id == &"" or meal_buff_timer <= 0.0:
		return 1.0
	var m: Dictionary = CookingDatabase.get_meal(active_meal_id)
	return float(m.get("speed_mult", 1.0))


func meal_stamina_regen_mult() -> float:
	if active_meal_id == &"" or meal_buff_timer <= 0.0:
		return 1.0
	var m: Dictionary = CookingDatabase.get_meal(active_meal_id)
	return float(m.get("stamina_regen_mult", 1.0))


func meal_attack_bonus() -> int:
	if active_meal_id == &"" or meal_buff_timer <= 0.0:
		return 0
	var m: Dictionary = CookingDatabase.get_meal(active_meal_id)
	return int(m.get("attack_bonus", 0))


func meal_defense_bonus() -> int:
	if active_meal_id == &"" or meal_buff_timer <= 0.0:
		return 0
	var m: Dictionary = CookingDatabase.get_meal(active_meal_id)
	return int(m.get("defense_bonus", 0))


func meal_fish_focus_mult() -> float:
	if active_meal_id == &"" or meal_buff_timer <= 0.0:
		return 1.0
	var m: Dictionary = CookingDatabase.get_meal(active_meal_id)
	return float(m.get("fish_focus_mult", 1.0))


func meal_grants_freeze_immunity() -> bool:
	if active_meal_id == &"" or meal_buff_timer <= 0.0:
		return false
	var m: Dictionary = CookingDatabase.get_meal(active_meal_id)
	return bool(m.get("immune_freeze", false))


func apply_meal_buff(meal_id: StringName) -> void:
	var m: Dictionary = CookingDatabase.get_meal(meal_id)
	if m.is_empty():
		return
	active_meal_id = meal_id
	var dur_mult: float = 1.5 if has_homestead_upgrade(&"kitchen") else 1.0
	meal_buff_timer = float(m.get("duration_sec", 180.0)) * dur_mult
	var heal_amt: int = int(m.get("heal_hp", 0)) + (15 if has_homestead_upgrade(&"kitchen") else 0)
	var mp_amt: int = int(m.get("restore_mp", 0))
	var sta_amt: float = float(m.get("restore_stamina", 0.0))
	if heal_amt > 0:
		hp = mini(total_max_hp(), hp + heal_amt)
	if mp_amt > 0:
		mp = mini(total_max_mp(), mp + mp_amt)
	if has_homestead_upgrade(&"kitchen"):
		stamina = max_stamina
	elif sta_amt > 0.0:
		stamina = minf(max_stamina, stamina + sta_amt)
	if bool(m.get("immune_freeze", false)) and has_status(&"freeze"):
		clear_status(&"freeze")
	_emit_inventory()
	_emit_stats()


func total_magic() -> int:
	var wpn: WeaponData = ItemDatabase.get_weapon(equipped_weapon_id)
	var arm: ArmorData = ItemDatabase.get_armor(equipped_armor_id)
	var wpn_up_mag: int = CraftLogic.weapon_upgrade_mag(wpn, get_weapon_upgrade_level(equipped_weapon_id))
	var home_mag: int = 1 if has_homestead_upgrade(&"arcane_study") else 0
	var arch_mag: int = int(ArchetypeDatabase.bonuses_for(active_archetype_id).get("mag", 0))
	return magic + wpn.magic_bonus + arm.magic_bonus + wpn_up_mag + home_mag + arch_mag + int(charm_bonuses()["mag"]) + int(bond_bonuses()["mag"]) + int(collection_bonuses()["mag"]) + int(astro_bonuses()["mag"])


func active_astro_blessing() -> Dictionary:
	var bday: int = int(flags.get(AcademyActivitiesDatabase.FLAG_ASTRO_DAY, 0))
	if bday != world_day:
		return {}
	var bid: StringName = StringName(str(flags.get(AcademyActivitiesDatabase.FLAG_ASTRO_ID, "")))
	if bid == &"":
		return {}
	return AcademyActivitiesDatabase.get_constellation(bid)


func astro_bonuses() -> Dictionary:
	var active: Dictionary = active_astro_blessing()
	if active.is_empty():
		return AcademyActivitiesDatabase.DEFAULT_BONUSES
	return AcademyActivitiesDatabase.bonuses_for(active["id"] as StringName)


func grant_astro_blessing(constellation_id: StringName) -> Dictionary:
	var spec: Dictionary = AcademyActivitiesDatabase.get_constellation(constellation_id)
	if spec.is_empty():
		return {}
	var prev_hp: int = total_max_hp()
	var prev_mp: int = total_max_mp()
	flags[AcademyActivitiesDatabase.FLAG_ASTRO_ID] = String(constellation_id)
	flags[AcademyActivitiesDatabase.FLAG_ASTRO_DAY] = world_day
	var new_hp: int = total_max_hp()
	var new_mp: int = total_max_mp()
	if new_hp > prev_hp:
		hp = mini(new_hp, hp + (new_hp - prev_hp))
	if new_mp > prev_mp:
		mp = mini(new_mp, mp + (new_mp - prev_mp))
	_emit_stats()
	return spec


func reset() -> void:
	max_hp = 100
	hp = max_hp
	stat_points = 3
	max_mp = 30
	mp = max_mp
	max_stamina = 180.0
	stamina = max_stamina
	flask_max = 3
	flask_charges = flask_max
	level = 1
	exp = 0
	gold = 40
	attack = 10
	defense = 4
	magic = 8
	equipped_weapon_id = &""
	equipped_armor_id = &"cloth_tunic"
	equipped_charm_id = &""
	owned_weapons = []
	owned_armors = [&"cloth_tunic"]
	owned_charms = []
	weapon_upgrades = {}
	armor_upgrades = {}
	active_statuses = {}
	_status_tick_accum = {}
	skin_id = &"mc2_slave"
	hero_preset_id = DEFAULT_HERO_PRESET
	appearance = default_appearance_for(hero_preset_id)
	show_armor = true
	player_name = "Arka"
	story_stage = 0
	relaxed_mode = false
	current_map = DEFAULT_MAP
	spawn_id = DEFAULT_SPAWN
	visited_maps = [DEFAULT_MAP]
	learned_skills = [&"fire"]
	active_skill_id = &"fire"
	basic_style_id = &"ragam_petinju"
	finisher_id = &"ragam_petinju_4"
	combo_branching = true
	combo_weapon_moves = false
	combo_chain = ComboDatabase.default_chain()
	skill_uses = {}
	claimed_quests = []
	accepted_quests = []
	kill_count = 0
	defeated_enemies = {}
	craft_count = 0
	fish_count = 0
	music_volume = DEFAULT_MUSIC_VOLUME
	sfx_volume = 0.85
	world_hour = 9.0
	world_day = 1
	is_indoor = false
	is_dark_cave = false
	active_meal_id = &""
	meal_buff_timer = 0.0
	rested_buff_timer = 0.0
	rested_comfort_level = 0
	fire_blade_timer = 0.0
	lost_gold_amount = 0
	lost_gold_map = ""
	lost_gold_pos = Vector2.ZERO
	_defeat_recorded = false
	npc_bonds = {}
	active_archetype_id = &"wanderer"
	homestead_upgrades = []
	caught_fish_species = {}
	map_pin_active = false
	map_pin_world_pos = Vector2.ZERO
	show_map_npcs = true
	world_cooldowns = {}
	flags = {}
	inventory = {"potion": 2, "ether": 1}
	play_time_sec = 0.0
	_sim_accum_hours = 0.0
	_ensure_world_sims()
	if transport_sim != null:
		transport_sim.reset()
	if economy_sim != null:
		economy_sim.reset()
		economy_sim.try_daily_reset(world_day, play_time_sec)
	quest_compass = true
	show_minimap = true
	camera_wide = true
	_emit_stats()
	_emit_inventory()
	if EventsBus.ref != null:
		EventsBus.ref.skill_changed.emit(active_skill_id)
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.combo_chain_changed.emit()


func set_flag(flag: StringName, value: Variant = true) -> void:
	var prev_done: Dictionary = _snapshot_accepted_done()
	flags[String(flag)] = value
	if bool(value) and CharmDatabase.BOSS_REWARD_CHARMS.has(String(flag)):
		var reward_ch: StringName = CharmDatabase.BOSS_REWARD_CHARMS[String(flag)] as StringName
		if grant_charm(reward_ch) and EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(
				TranslationServer.translate("msg_charm_acquired") % ItemDatabase.display_name(reward_ch)
			)
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		_notify_newly_completed_quests(prev_done)


func set_story_stage(next_stage: int) -> void:
	story_stage = maxi(0, next_stage)
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()


func get_flag(flag: StringName, default_val: Variant = false) -> Variant:
	return flags.get(String(flag), default_val)


func damage_player(amount: int) -> int:
	var dmg: int = maxi(1, amount)
	hp = maxi(0, hp - dmg)
	_emit_stats()
	return dmg


func heal_player(amount: int) -> int:
	var prev: int = hp
	var cap: int = total_max_hp()
	hp = mini(cap, hp + maxi(0, amount))
	var gained: int = hp - prev
	if gained > 0:
		_emit_stats()
	return gained


func spend_mp(cost: int) -> bool:
	if mp < cost:
		return false
	mp -= cost
	_emit_stats()
	return true


func restore_mp(amount: int) -> int:
	var prev: int = mp
	mp = mini(total_max_mp(), mp + maxi(0, amount))
	var gained: int = mp - prev
	if gained > 0:
		_emit_stats()
	return gained


func use_flask() -> int:
	var cap: int = total_max_hp()
	if flask_charges <= 0 or hp >= cap:
		return 0
	flask_charges -= 1
	var amount: int = CombatMath.compute_flask_heal(cap) + int(bond_bonuses()["flask_bonus"])
	if active_archetype_id == &"holy_warden":
		amount = roundi(float(amount) * 1.20)
	var gained: int = heal_player(amount)
	_emit_stats()
	return gained


func next_flask_upgrade_shards() -> int:
	if flask_max >= MAX_FLASK_CAPACITY:
		return 0
	return maxi(1, flask_max - 2)


func upgrade_flask_capacity() -> bool:
	var cost_shards: int = next_flask_upgrade_shards()
	if cost_shards <= 0:
		return false
	if InventoryLogic.count_item(inventory, &"shard") < cost_shards:
		return false
	if not InventoryLogic.remove_item(inventory, &"shard", cost_shards):
		return false
	flask_max += 1
	flask_charges = flask_max
	hp = total_max_hp()
	_emit_inventory()
	_emit_stats()
	return true


func refill_flask() -> void:
	flask_charges = flask_max
	hp = total_max_hp()
	mp = total_max_mp()
	stamina = max_stamina
	clear_all_statuses()
	_emit_stats()


func advance_to_morning() -> void:
	refill_flask()
	var sleep_hours: float = fposmod(7.0 - world_hour, 24.0)
	if sleep_hours < 1.0:
		sleep_hours += 24.0
	if WeatherOverlay.ref != null:
		WeatherOverlay.ref.advance_hours_while_indoor(sleep_hours)
	advance_world_hours(sleep_hours)
	if not is_equal_approx(world_hour, 7.0):
		world_hour = 7.0
		if EventsBus.ref != null:
			EventsBus.ref.time_of_day_changed.emit(world_hour)
	else:
		world_hour = 7.0


func select_basic_style(id: StringName) -> void:
	if id not in ComboDatabase.BASIC_STYLES or id == basic_style_id:
		return
	basic_style_id = id
	if String(id).begins_with("ragam_"):
		finisher_id = StringName(String(id) + "_4")
	if EventsBus.ref != null:
		EventsBus.ref.combo_chain_changed.emit()


func select_finisher(id: StringName) -> void:
	if id not in ComboDatabase.FINISHERS or id == finisher_id:
		return
	finisher_id = id
	if EventsBus.ref != null:
		EventsBus.ref.combo_chain_changed.emit()


func combo_chain_strings() -> Array[String]:
	var out: Array[String] = []
	for id: StringName in combo_chain:
		out.append(String(id))
	return out


## Pasang `id` (atau &"" untuk mengosongkan) di slot Rantai Jurus; bila sudah ada di slot lain, dipindahkan.
## Kembalikan kunci galat, "" bila berhasil.
func set_combo_slot(idx: int, id: StringName) -> String:
	if idx < 0 or idx >= combo_chain.size():
		return "combo_err_slot"
	# Jurus yang sudah terpasang di slot lain dipindahkan, bukan ditolak sebagai dobel.
	var trial: Array[StringName] = combo_chain.duplicate()
	var prev: int = trial.find(id) if id != &"" else -1
	if prev >= 0 and prev != idx:
		trial[prev] = &""
	var err: String = ComboDatabase.slot_error(trial, idx, id, level)
	if not err.is_empty():
		return err
	trial[idx] = id
	combo_chain = trial
	if EventsBus.ref != null:
		EventsBus.ref.combo_chain_changed.emit()
	return ""


func spend_stamina(base_cost: float) -> bool:
	if stamina <= 0.0:
		return false
	var cost: float = CombatMath.stamina_cost(base_cost, relaxed_mode)
	stamina = maxf(0.0, stamina - cost)
	_emit_stats()
	return true


func drain_stamina(amount: float) -> void:
	if stamina <= 0.0 or amount <= 0.0:
		return
	var cost: float = CombatMath.stamina_cost(amount, relaxed_mode)
	stamina = maxf(0.0, stamina - cost)
	_emit_stats()


func regen_stamina(delta: float, multiplier: float = 1.0) -> void:
	if stamina >= max_stamina:
		return
	var arch_mult: float = float(ArchetypeDatabase.bonuses_for(active_archetype_id).get("stamina_regen_mult", 1.0))
	var astro_sta: float = float(astro_bonuses()["stamina_regen_mult"])
	stamina = minf(max_stamina, stamina + CombatMath.STAMINA_REGEN_PER_SEC * multiplier * meal_stamina_regen_mult() * charm_stamina_regen_mult() * rested_stamina_regen_mult() * arch_mult * astro_sta * delta)
	_emit_stats()


func grant_rewards(exp_amt: int, gold_amt: int) -> int:
	var astro: Dictionary = astro_bonuses()
	var eff_gold: int = maxi(0, gold_amt)
	var gold_mult: float = float(astro["gold_mult"])
	if eff_gold > 0 and gold_mult > 1.001:
		eff_gold = roundi(float(eff_gold) * gold_mult)
	gold = maxi(0, gold + eff_gold)
	var eff_exp: int = maxi(0, exp_amt)
	var exp_mult: float = float(bond_bonuses()["exp_mult"]) * float(astro["exp_mult"])
	if eff_exp > 0 and exp_mult > 1.001:
		eff_exp = roundi(float(eff_exp) * exp_mult)
	var res: Dictionary = CombatMath.apply_exp(level, exp, eff_exp)
	var new_level: int = res["level"]
	var levels_gained: int = res["levels_gained"]
	level = new_level
	exp = res["exp"]
	if levels_gained > 0:
		max_hp += levels_gained * 12
		stat_points += levels_gained * 3
		max_mp += levels_gained * 4
		max_stamina += float(levels_gained * 5)
		attack += levels_gained * 2
		defense += levels_gained
		magic += levels_gained
		hp = total_max_hp()
		mp = total_max_mp()
		stamina = max_stamina
	_emit_stats()
	return levels_gained


func record_defeat_at(map_path: String, local_pos: Vector2) -> int:
	var kept: int = int(gold * 0.7)
	var dropped: int = maxi(0, gold - kept)
	gold = kept
	if dropped > 0:
		lost_gold_amount = dropped
		lost_gold_map = map_path if not map_path.is_empty() else current_map
		lost_gold_pos = local_pos
	else:
		lost_gold_amount = 0
		lost_gold_map = ""
		lost_gold_pos = Vector2.ZERO
	_defeat_recorded = true
	_emit_stats()
	return dropped


func recover_lost_gold() -> int:
	if lost_gold_amount <= 0:
		return 0
	var amt: int = lost_gold_amount
	gold += amt
	lost_gold_amount = 0
	lost_gold_map = ""
	lost_gold_pos = Vector2.ZERO
	restore_mp(maxi(6, int(float(max_mp) * 0.25)))
	stamina = max_stamina
	_emit_stats()
	return amt


func respawn_after_defeat() -> void:
	if not _defeat_recorded:
		record_defeat_at(current_map, Vector2(256.0, 200.0))
	_defeat_recorded = false
	refill_flask()
	current_map = PROLOG_RESPAWN_MAP if is_prolog_in_progress() else DEFAULT_MAP
	spawn_id = DEFAULT_SPAWN
	_emit_stats()


## True while the prologue (wash -> tutorial -> travel to the village) is still running.
func is_prolog_in_progress() -> bool:
	return story_stage == 1 or story_stage == 2


func set_active_archetype(arch_id: StringName) -> bool:
	if not ArchetypeDatabase.is_unlocked(arch_id, learned_skills):
		return false
	active_archetype_id = arch_id
	hp = mini(hp, total_max_hp())
	mp = mini(mp, total_max_mp())
	_emit_stats()
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	return true


func get_bond_points(npc_id: StringName) -> int:
	return clampi(int(npc_bonds.get(String(npc_id), 0)), 0, 100)


func get_bond_rank(npc_id: StringName) -> int:
	return BondDatabase.rank_for_points(get_bond_points(npc_id))


func add_bond_points(npc_id: StringName, delta_pts: int) -> Dictionary:
	var ally: Dictionary = BondDatabase.get_ally(npc_id)
	if ally.is_empty() or delta_pts <= 0:
		var cur0: int = get_bond_points(npc_id)
		var r0: int = BondDatabase.rank_for_points(cur0)
		return {"old_rank": r0, "new_rank": r0, "points": cur0, "reward_item": &""}
	var old_pts: int = get_bond_points(npc_id)
	var old_rank: int = BondDatabase.rank_for_points(old_pts)
	var new_pts: int = clampi(old_pts + delta_pts, 0, 100)
	npc_bonds[String(npc_id)] = new_pts
	var new_rank: int = BondDatabase.rank_for_points(new_pts)
	var reward_item: StringName = &""
	if new_rank > old_rank:
		if new_rank == 2:
			reward_item = ally.get("gift_reward_r2", &"") as StringName
		elif new_rank >= 3:
			reward_item = ally.get("gift_reward_r3", &"") as StringName
		if reward_item != &"":
			add_item(reward_item, 1)
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	return {"old_rank": old_rank, "new_rank": new_rank, "points": new_pts, "reward_item": reward_item}


func record_daily_bond_talk(npc_node_name: String) -> Dictionary:
	var npc_id: StringName = StringName(npc_node_name)
	if BondDatabase.get_ally(npc_id).is_empty():
		return {}
	var day_stamp: int = maxi(1, world_day) * 2 + clampi(int(floor(world_hour / 12.0)), 0, 1)
	var fkey: String = "bond_talk_%s" % npc_node_name
	if int(flags.get(fkey, -999)) == day_stamp:
		return {}
	flags[fkey] = day_stamp
	return add_bond_points(npc_id, 5)


func give_bond_gift(npc_id: StringName) -> Dictionary:
	var ally: Dictionary = BondDatabase.get_ally(npc_id)
	if ally.is_empty() or get_bond_points(npc_id) >= 100:
		return {"ok": false}
	var fav: StringName = ally["fav_item"] as StringName
	var alt: StringName = ally["alt_item"] as StringName
	var used_item: StringName = &""
	var pts: int = 0
	if InventoryLogic.count_item(inventory, fav) > 0:
		used_item = fav
		pts = 20
	elif InventoryLogic.count_item(inventory, alt) > 0:
		used_item = alt
		pts = 12
	else:
		return {"ok": false}
	if not InventoryLogic.remove_item(inventory, used_item, 1):
		return {"ok": false}
	_emit_inventory()
	var res: Dictionary = add_bond_points(npc_id, pts)
	res["ok"] = true
	res["used_item"] = used_item
	return res


func add_item(id: StringName, qty: int = 1) -> void:
	if ItemDatabase.has_weapon(id):
		if not owned_weapons.has(id):
			owned_weapons.append(id)
		_emit_inventory()
		return
	if ItemDatabase.has_armor(id):
		if not owned_armors.has(id):
			owned_armors.append(id)
		_emit_inventory()
		return
	if CharmDatabase.has_charm(id):
		grant_charm(id)
		return
	InventoryLogic.add_item(inventory, id, qty)
	if qty > 0 and id == &"ember_gel":
		flags["ember_broth_known"] = true
	_emit_inventory()


func get_item_count(id: StringName) -> int:
	return InventoryLogic.count_item(inventory, id)


func remove_item(id: StringName, qty: int = 1) -> bool:
	var removed: bool = InventoryLogic.remove_item(inventory, id, qty)
	if removed:
		_emit_inventory()
	return removed


func use_item(id: StringName) -> bool:
	var item: ItemData = ItemDatabase.get_item(id)
	if item == null or item.category != "consumable":
		return false
	if InventoryLogic.count_item(inventory, id) <= 0:
		return false
	if id == &"fire_blade_oil":
		if fire_blade_timer > FIRE_BLADE_DURATION - 1.0 and not has_status(&"freeze"):
			return false
		if not InventoryLogic.remove_item(inventory, id, 1):
			return false
		clear_status(&"freeze")
		fire_blade_timer = FIRE_BLADE_DURATION
		_emit_inventory()
		_emit_stats()
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(TranslationServer.translate("msg_fire_blade_applied"))
		return true
	var need_hp: bool = item.heal_amount > 0 and hp < total_max_hp()
	var need_mp: bool = item.mp_amount > 0 and mp < total_max_mp()
	var need_cure: bool = item.cures_status and has_any_status()
	if not need_hp and not need_mp and not need_cure:
		return false
	if not InventoryLogic.remove_item(inventory, id, 1):
		return false
	if item.cures_status:
		clear_all_statuses()
	if item.heal_amount > 0:
		heal_player(item.heal_amount)
	if item.mp_amount > 0:
		restore_mp(item.mp_amount)
	_emit_inventory()
	return true


func grant_charm(id: StringName) -> bool:
	if not CharmDatabase.has_charm(id) or owned_charms.has(id):
		return false
	owned_charms.append(id)
	_emit_inventory()
	return true


func equip_charm(id: StringName) -> bool:
	if id == &"":
		equipped_charm_id = &""
		hp = mini(hp, total_max_hp())
		mp = mini(mp, total_max_mp())
		_emit_stats()
		_emit_inventory()
		return true
	if not owned_charms.has(id) or not CharmDatabase.has_charm(id):
		return false
	equipped_charm_id = id
	# Jika jimat baru memberi kekebalan terhadap status aktif, bersihkan status itu otomatis.
	for sid: StringName in [&"poison", &"freeze", &"burn"]:
		if is_immune_to_status(sid) and has_status(sid):
			clear_status(sid)
	hp = mini(hp, total_max_hp())
	mp = mini(mp, total_max_mp())
	_emit_stats()
	_emit_inventory()
	return true


func upgrade_weapon(id: StringName) -> bool:
	if not owned_weapons.has(id) or not ItemDatabase.has_weapon(id):
		return false
	var cur_lv: int = get_weapon_upgrade_level(id)
	var cost: Dictionary = CraftLogic.forge_upgrade_cost("weapon", cur_lv)
	if cost.is_empty() or not CraftLogic.can_forge_upgrade(inventory, gold, "weapon", cur_lv):
		return false
	if not CraftLogic.consume_ingredients(inventory, cost):
		return false
	gold = maxi(0, gold - int(cost.get("gold", 0)))
	weapon_upgrades[String(id)] = cur_lv + 1
	craft_count += 1
	_emit_inventory()
	_emit_stats()
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	return true


func upgrade_armor(id: StringName) -> bool:
	if not owned_armors.has(id) or not ItemDatabase.has_armor(id):
		return false
	var cur_lv: int = get_armor_upgrade_level(id)
	var cost: Dictionary = CraftLogic.forge_upgrade_cost("armor", cur_lv)
	if cost.is_empty() or not CraftLogic.can_forge_upgrade(inventory, gold, "armor", cur_lv):
		return false
	if not CraftLogic.consume_ingredients(inventory, cost):
		return false
	gold = maxi(0, gold - int(cost.get("gold", 0)))
	armor_upgrades[String(id)] = cur_lv + 1
	craft_count += 1
	hp = mini(total_max_hp(), hp + CraftLogic.ARMOR_HP_PER_LV)
	_emit_inventory()
	_emit_stats()
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	return true


func apply_status(status_id: StringName, duration: float = -1.0) -> bool:
	if not StatusEffects.is_valid_status(status_id):
		return false
	if is_immune_to_status(status_id):
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(
				TranslationServer.translate("msg_status_resisted") % TranslationServer.translate(String(StatusEffects.get_spec(status_id)["name_key"]))
			)
		return false
	var base_dur: float = duration if duration > 0.0 else StatusEffects.default_duration(status_id)
	var eff_dur: float = maxf(1.2, base_dur * charm_status_duration_mult())
	if relaxed_mode:
		eff_dur *= 0.70
	var was_active: bool = float(active_statuses.get(status_id, 0.0)) > 0.0
	active_statuses[status_id] = maxf(float(active_statuses.get(status_id, 0.0)), eff_dur)
	if not was_active:
		_status_tick_accum[status_id] = 0.0
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(
				TranslationServer.translate("msg_status_inflicted") % TranslationServer.translate(String(StatusEffects.get_spec(status_id)["name_key"]))
			)
	if EventsBus.ref != null:
		EventsBus.ref.status_effects_changed.emit()
	return true


func clear_status(status_id: StringName) -> bool:
	if not active_statuses.has(status_id):
		return false
	active_statuses.erase(status_id)
	_status_tick_accum.erase(status_id)
	if EventsBus.ref != null:
		EventsBus.ref.status_effects_changed.emit()
	return true


func clear_all_statuses() -> int:
	var n: int = active_statuses.size()
	if n == 0:
		return 0
	active_statuses.clear()
	_status_tick_accum.clear()
	if EventsBus.ref != null:
		EventsBus.ref.status_effects_changed.emit()
	return n


func has_status(status_id: StringName) -> bool:
	return float(active_statuses.get(status_id, 0.0)) > 0.0


func has_any_status() -> bool:
	for k: Variant in active_statuses.keys():
		if float(active_statuses[k]) > 0.0:
			return true
	return false


func status_speed_mult() -> float:
	return StatusEffects.speed_multiplier_for(active_statuses)


func total_speed_mult() -> float:
	var arch_speed: float = float(ArchetypeDatabase.bonuses_for(active_archetype_id).get("speed_mult", 1.0))
	return meal_speed_mult() * charm_speed_mult() * status_speed_mult() * float(astro_bonuses()["speed_mult"]) * arch_speed


func tick_statuses(delta: float) -> Array[Dictionary]:
	var ticks: Array[Dictionary] = []
	if active_statuses.is_empty() or delta <= 0.0:
		return ticks
	var expired: Array[StringName] = []
	var changed: bool = false
	for k: Variant in active_statuses.keys():
		var sid: StringName = k as StringName
		var rem: float = float(active_statuses[sid]) - delta
		var sp: Dictionary = StatusEffects.get_spec(sid)
		var interval: float = float(sp.get("tick_interval", 0.0))
		var base_dmg: int = int(sp.get("player_tick_dmg", 0))
		if interval > 0.0 and base_dmg > 0:
			var acc: float = float(_status_tick_accum.get(sid, 0.0)) + delta
			while acc >= interval:
				acc -= interval
				var tdmg: int = maxi(1, roundi(float(base_dmg) * (0.65 if relaxed_mode else 1.0)))
				if hp > 1:
					var applied: int = mini(hp - 1, tdmg)
					if applied > 0:
						hp -= applied
						_emit_stats()
						ticks.append({"id": sid, "damage": applied, "color": sp["color"]})
			_status_tick_accum[sid] = acc
		if rem <= 0.0:
			expired.append(sid)
			changed = true
		else:
			active_statuses[sid] = rem
	for ex: StringName in expired:
		active_statuses.erase(ex)
		_status_tick_accum.erase(ex)
	if changed and EventsBus.ref != null:
		EventsBus.ref.status_effects_changed.emit()
	return ticks


func equip_weapon(id: StringName) -> bool:
	if id == &"":
		equipped_weapon_id = &""
		select_basic_style(&"ragam_petinju")
		hp = mini(hp, total_max_hp())
		mp = mini(mp, total_max_mp())
		_emit_stats()
		_emit_inventory()
		return true
	if not owned_weapons.has(id) or not ItemDatabase.has_weapon(id):
		return false
	equipped_weapon_id = id
	match ItemDatabase.get_weapon(id).weapon_type:
		"sword": select_basic_style(&"ragam_pedang")
		"axe": select_basic_style(&"ragam_kapak")
		"hammer": select_basic_style(&"ragam_palu")
		"spear": select_basic_style(&"ragam_tombak")
	hp = mini(hp, total_max_hp())
	mp = mini(mp, total_max_mp())
	_emit_stats()
	_emit_inventory()
	return true


func equip_armor(id: StringName) -> bool:
	if not owned_armors.has(id) or not ItemDatabase.has_armor(id):
		return false
	equipped_armor_id = id
	if is_immune_to_status(&"freeze") and has_status(&"freeze"):
		clear_status(&"freeze")
	hp = mini(hp, total_max_hp())
	mp = mini(mp, total_max_mp())
	_emit_stats()
	_emit_inventory()
	return true


func buy_entry(id: StringName) -> bool:
	var price: int = ItemDatabase.buy_price(id)
	if price <= 0 or gold < price:
		return false
	if ItemDatabase.has_weapon(id):
		if owned_weapons.has(id):
			return false
		gold -= price
		owned_weapons.append(id)
		_emit_stats()
		_emit_inventory()
		return true
	if ItemDatabase.has_armor(id):
		if owned_armors.has(id):
			return false
		gold -= price
		owned_armors.append(id)
		_emit_stats()
		_emit_inventory()
		return true
	if CharmDatabase.has_charm(id):
		if owned_charms.has(id):
			return false
		gold -= price
		owned_charms.append(id)
		_emit_stats()
		_emit_inventory()
		return true
	var res: Dictionary = InventoryLogic.buy_item(gold, inventory, price, id, 1)
	if not bool(res["ok"]):
		return false
	gold = int(res["gold"])
	_emit_stats()
	_emit_inventory()
	return true


func buy_entry_discounted(id: StringName, custom_price: int, qty: int = 1) -> bool:
	var base_price: int = ItemDatabase.buy_price(id)
	if base_price <= 0:
		return false
	var count: int = maxi(1, qty)
	var price: int = maxi(1, custom_price)
	if gold < price:
		return false
	if ItemDatabase.has_weapon(id):
		if owned_weapons.has(id):
			return false
		gold -= price
		owned_weapons.append(id)
		_emit_stats()
		_emit_inventory()
		return true
	if ItemDatabase.has_armor(id):
		if owned_armors.has(id):
			return false
		gold -= price
		owned_armors.append(id)
		_emit_stats()
		_emit_inventory()
		return true
	if CharmDatabase.has_charm(id):
		if owned_charms.has(id):
			return false
		gold -= price
		owned_charms.append(id)
		_emit_stats()
		_emit_inventory()
		return true
	if ItemDatabase.get_item(id) == null:
		return false
	gold -= price
	InventoryLogic.add_item(inventory, id, count)
	_emit_stats()
	_emit_inventory()
	return true


func sell_entry(id: StringName) -> bool:
	var sprice: int = ItemDatabase.sell_price(id)
	if sprice <= 0:
		return false
	var res: Dictionary = InventoryLogic.sell_item(gold, inventory, sprice, id, 1)
	if not bool(res["ok"]):
		return false
	gold = int(res["gold"])
	_emit_stats()
	_emit_inventory()
	return true


func mark_map_visited(path: String) -> void:
	if not path.is_empty() and not visited_maps.has(path):
		visited_maps.append(path)
		if EventsBus.ref != null:
			EventsBus.ref.quest_updated.emit()


func learn_skill(id: StringName, cost_gold: int = 0) -> bool:
	if SkillDatabase.get_skill(id).is_empty():
		return false
	if learned_skills.has(id):
		return false
	if cost_gold > 0 and gold < cost_gold:
		return false
	gold -= cost_gold
	learned_skills.append(id)
	if active_skill_id == &"" or not learned_skills.has(active_skill_id):
		active_skill_id = id
	_emit_stats()
	if EventsBus.ref != null:
		EventsBus.ref.skill_changed.emit(active_skill_id)
		EventsBus.ref.quest_updated.emit()
	return true


func set_active_skill(id: StringName) -> bool:
	if not learned_skills.has(id):
		return false
	active_skill_id = id
	if EventsBus.ref != null:
		EventsBus.ref.skill_changed.emit(active_skill_id)
	return true


func cycle_active_skill() -> StringName:
	if learned_skills.is_empty():
		return &""
	var idx: int = learned_skills.find(active_skill_id)
	var next_idx: int = (idx + 1) % learned_skills.size()
	active_skill_id = learned_skills[next_idx]
	if EventsBus.ref != null:
		EventsBus.ref.skill_changed.emit(active_skill_id)
	return active_skill_id


func skill_tier(id: StringName) -> int:
	return SkillDatabase.tier_for_uses(int(skill_uses.get(String(id), 0)))


func record_skill_use(id: StringName) -> int:
	var old_tier: int = skill_tier(id)
	var uses: int = int(skill_uses.get(String(id), 0)) + 1
	skill_uses[String(id)] = uses
	var new_tier: int = SkillDatabase.tier_for_uses(uses)
	if new_tier > old_tier and EventsBus.ref != null:
		var sk: Dictionary = SkillDatabase.get_skill(id)
		if not sk.is_empty():
			var sname: String = TranslationServer.translate(String(sk["name_key"]))
			EventsBus.ref.notification_requested.emit(TranslationServer.translate("msg_skill_tier") % [sname, new_tier])
	if EventsBus.ref != null:
		EventsBus.ref.skill_changed.emit(active_skill_id)
	return new_tier


func tome_ether_cost() -> int:
	return 0 if has_homestead_upgrade(&"arcane_study") else 1


func can_study_skill_tome(id: StringName) -> bool:
	if not learned_skills.has(id) or skill_tier(id) >= 3:
		return false
	if InventoryLogic.count_item(inventory, &"shard") < 1:
		return false
	var need_eth: int = tome_ether_cost()
	if need_eth > 0 and InventoryLogic.count_item(inventory, &"ether") < need_eth:
		return false
	return true


func study_skill_tome(id: StringName) -> Dictionary:
	if not can_study_skill_tome(id):
		return {"ok": false}
	var need_eth: int = tome_ether_cost()
	if not InventoryLogic.remove_item(inventory, &"shard", 1):
		return {"ok": false}
	if need_eth > 0 and not InventoryLogic.remove_item(inventory, &"ether", need_eth):
		InventoryLogic.add_item(inventory, &"shard", 1)
		return {"ok": false}
	var old_tier: int = skill_tier(id)
	var uses: int = int(skill_uses.get(String(id), 0)) + 9
	skill_uses[String(id)] = uses
	var new_tier: int = SkillDatabase.tier_for_uses(uses)
	craft_count += 1
	_emit_inventory()
	_emit_stats()
	if EventsBus.ref != null:
		EventsBus.ref.skill_changed.emit(active_skill_id)
		EventsBus.ref.quest_updated.emit()
	return {"ok": true, "old_tier": old_tier, "new_tier": new_tier, "uses": uses}


func build_homestead_upgrade(id: StringName) -> bool:
	if not HomesteadDatabase.can_build(inventory, gold, homestead_upgrades, id):
		return false
	var u: Dictionary = HomesteadDatabase.get_upgrade(id)
	var need: Dictionary = u.get("ingredients", {}) as Dictionary
	for k: Variant in need.keys():
		if not InventoryLogic.remove_item(inventory, StringName(str(k)), int(need[k])):
			return false
	gold = maxi(0, gold - int(u.get("cost_gold", 0)))
	homestead_upgrades.append(id)
	craft_count += 1
	hp = total_max_hp()
	mp = total_max_mp()
	_emit_inventory()
	_emit_stats()
	if EventsBus.ref != null:
		EventsBus.ref.homestead_changed.emit()
		EventsBus.ref.quest_updated.emit()
	return true


func record_species_catch(species_id: StringName, size_cm: int, bonus_gold: int = 0) -> bool:
	var key: String = String(species_id)
	if key.is_empty():
		return false
	var prev: Dictionary = caught_fish_species.get(key, {}) as Dictionary
	var prev_max: int = int(prev.get("max_cm", 0))
	var cnt: int = int(prev.get("count", 0)) + 1
	var is_new_or_record: bool = prev.is_empty() or size_cm > prev_max
	caught_fish_species[key] = {
		"count": cnt,
		"max_cm": maxi(prev_max, size_cm),
	}
	if bonus_gold > 0:
		gold += bonus_gold
		_emit_stats()
	return is_new_or_record


func set_map_pin(world_pos: Vector2) -> void:
	map_pin_active = true
	map_pin_world_pos = world_pos


func clear_map_pin() -> void:
	map_pin_active = false
	map_pin_world_pos = Vector2.ZERO


func set_world_cooldown(cd_id: String, duration_sec: float) -> float:
	if cd_id.is_empty():
		return 0.0
	if duration_sec <= 0.0:
		world_cooldowns.erase(cd_id)
		return 0.0
	var deadline: float = play_time_sec + duration_sec
	world_cooldowns[cd_id] = deadline
	return deadline


func get_world_cooldown_remaining(cd_id: String) -> float:
	if cd_id.is_empty() or not world_cooldowns.has(cd_id):
		return 0.0
	var deadline: float = float(world_cooldowns[cd_id])
	var rem: float = deadline - play_time_sec
	if rem <= 0.0:
		world_cooldowns.erase(cd_id)
		return 0.0
	return rem


func clear_world_cooldown(cd_id: String) -> void:
	if not cd_id.is_empty():
		world_cooldowns.erase(cd_id)


func prune_expired_world_cooldowns() -> int:
	var expired: Array[String] = []
	for k: Variant in world_cooldowns.keys():
		if float(world_cooldowns[k]) <= play_time_sec:
			expired.append(str(k))
	for k_exp: String in expired:
		world_cooldowns.erase(k_exp)
	return expired.size()


func record_kill() -> void:
	kill_count += 1
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()


func record_enemy_kill(enemy_id: StringName) -> void:
	var prev_done: Dictionary = _snapshot_accepted_done()
	var key: String = String(enemy_id)
	if not key.is_empty():
		defeated_enemies[key] = int(defeated_enemies.get(key, 0)) + 1
		if (enemy_id == &"slaver" or enemy_id == &"bandit_archer" or enemy_id == &"bandit_brute") and get_group_kills([&"slaver", &"bandit_archer", &"bandit_brute"]) >= 2:
			flags["meadow_bandits_cleared"] = true
	record_kill()
	_notify_newly_completed_quests(prev_done)


func get_enemy_kills(enemy_id: StringName) -> int:
	var key_str: String = String(enemy_id)
	if defeated_enemies.has(key_str):
		return int(defeated_enemies.get(key_str, 0))
	return int(defeated_enemies.get(enemy_id, 0))


func get_group_kills(enemy_ids: Array[StringName]) -> int:
	var total: int = 0
	for eid: StringName in enemy_ids:
		total += get_enemy_kills(eid)
	return total


func record_fish() -> void:
	fish_count += 1
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()


func craft_recipe(recipe_id: StringName) -> bool:
	var recipe: Dictionary = CraftLogic.get_recipe(recipe_id)
	if recipe.is_empty():
		return false
	var res_id: StringName = recipe["result_id"] as StringName
	if ItemDatabase.has_weapon(res_id) and owned_weapons.has(res_id):
		return false
	if ItemDatabase.has_armor(res_id) and owned_armors.has(res_id):
		return false
	if CharmDatabase.has_charm(res_id) and owned_charms.has(res_id):
		return false
	if not CraftLogic.consume_ingredients(inventory, recipe):
		return false
	var qty: int = int(recipe.get("result_qty", 1))
	add_item(res_id, qty)
	craft_count += 1
	_emit_stats()
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	return true


func quest_snapshot() -> Dictionary:
	var sk_strs: Array[String] = []
	for s: StringName in learned_skills:
		sk_strs.append(String(s))
	return {
		"flags": flags,
		"visited_maps": visited_maps,
		"learned_skills": sk_strs,
		"kill_count": kill_count,
		"craft_count": craft_count,
		"fish_count": fish_count,
		"env_herbs_picked": int(flags.get("env_herbs_picked", 0)),
		"env_lanterns_tended": int(flags.get("env_lanterns_tended", 0)),
		"env_wells_used": int(flags.get("env_wells_used", 0)),
		"env_training_hits": int(flags.get("env_training_hits", 0)),
		"env_wood_chopped": int(flags.get("env_wood_chopped", 0)),
		"env_landmarks_inspected": int(flags.get("env_landmarks_inspected", 0)),
		"bandit_kills": get_group_kills([&"slaver", &"bandit_archer", &"bandit_brute"]),
	}


func is_quest_accepted(id: StringName) -> bool:
	return accepted_quests.has(id) or claimed_quests.has(id)


func accept_quest(id: StringName) -> bool:
	if claimed_quests.has(id) or accepted_quests.has(id):
		return false
	var q: Dictionary = QuestDatabase.get_quest(id)
	if q.is_empty():
		return false
	accepted_quests.append(id)
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		var q_title: String = TranslationServer.translate(String(q.get("name_key", String(id))))
		EventsBus.ref.notification_requested.emit(TranslationServer.translate("msg_quest_accepted") % q_title)
	return true


func _snapshot_accepted_done() -> Dictionary:
	var prev_snap: Dictionary = quest_snapshot()
	var prev_done: Dictionary = {}
	for q_id: StringName in accepted_quests:
		if claimed_quests.has(q_id):
			continue
		var q_entry: Dictionary = QuestDatabase.get_quest(q_id)
		if not q_entry.is_empty():
			prev_done[q_id] = QuestDatabase.is_completed(q_entry, prev_snap)
	return prev_done


func _notify_newly_completed_quests(prev_done: Dictionary) -> void:
	if EventsBus.ref == null or accepted_quests.is_empty():
		return
	var after_snap: Dictionary = quest_snapshot()
	for q_id2: StringName in accepted_quests:
		if claimed_quests.has(q_id2) or bool(prev_done.get(q_id2, false)):
			continue
		var q2: Dictionary = QuestDatabase.get_quest(q_id2)
		if not q2.is_empty() and QuestDatabase.is_completed(q2, after_snap):
			var q_title2: String = TranslationServer.translate(String(q2.get("name_key", String(q_id2))))
			EventsBus.ref.notification_requested.emit(TranslationServer.translate("msg_quest_ready_turnin") % q_title2)


func record_env_action(stat_key: String, amount: int = 1) -> int:
	var prev_done: Dictionary = _snapshot_accepted_done()

	var next_val: int = int(flags.get(stat_key, 0)) + maxi(1, amount)
	flags[stat_key] = next_val
	if stat_key == "env_wells_used" and next_val >= 1:
		flags["env_well_used"] = true
	if stat_key == "env_herbs_picked" and next_val >= 2:
		flags["env_harvest_2"] = true

	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		_notify_newly_completed_quests(prev_done)
	return next_val


func turn_in_quest(id: StringName) -> bool:
	return claim_quest(id)


func claim_quest(id: StringName) -> bool:
	if claimed_quests.has(id):
		return false
	var q: Dictionary = QuestDatabase.get_quest(id)
	if q.is_empty():
		return false
	if not QuestDatabase.is_completed(q, quest_snapshot()):
		return false
	if not accepted_quests.has(id):
		accepted_quests.append(id)
	claimed_quests.append(id)
	grant_rewards(int(q.get("reward_exp", 0)), int(q.get("reward_gold", 0)))
	var reward_items: Dictionary = q.get("reward_items", {}) as Dictionary
	for item_k: Variant in reward_items.keys():
		var item_sn: StringName = StringName(str(item_k))
		var qty: int = int(reward_items[item_k])
		if qty > 0:
			add_item(item_sn, qty)
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	return true


func set_music_volume(val: float) -> void:
	music_volume = clampf(val, 0.0, 1.0)
	if AudioService.ref != null:
		AudioService.ref.set_bus_volume(&"Music", music_volume)


func set_sfx_volume(val: float) -> void:
	sfx_volume = clampf(val, 0.0, 1.0)
	if AudioService.ref != null:
		AudioService.ref.set_bus_volume(&"SFX", sfx_volume)
		AudioService.ref.set_bus_volume(&"Ambience", sfx_volume)


func toggle_skin() -> StringName:
	var idx: int = AVAILABLE_SKINS.find(skin_id)
	var next_idx: int = (idx + 1) % AVAILABLE_SKINS.size()
	skin_id = AVAILABLE_SKINS[next_idx]
	if EventsBus.ref != null:
		EventsBus.ref.skin_changed.emit(skin_id)
	return skin_id


static func is_valid_hero_preset(id: StringName) -> bool:
	for p: Dictionary in HERO_PRESETS:
		if (p["id"] as StringName) == id:
			return true
	return false


static func get_hero_preset(id: StringName) -> Dictionary:
	for p: Dictionary in HERO_PRESETS:
		if (p["id"] as StringName) == id:
			return p
	return HERO_PRESETS[0]


static func get_hero_skin_for_preset(id: StringName) -> String:
	return str(get_hero_preset(id).get("skin", "hero_arka_v7"))


static func get_hero_default_name(id: StringName) -> String:
	return str(get_hero_preset(id).get("short_name", "Arka"))


static func get_hero_sheet_for_skin(skin_name: String) -> Texture2D:
	if _hero_sheet_cache.has(skin_name):
		return _hero_sheet_cache[skin_name] as Texture2D
	if skin_name == "hero_arka_v7":
		var ref_path: String = "res://assets/art/hero/arka_idle_ref64.png"
		if ResourceLoader.exists(ref_path):
			var ref_tex: Texture2D = ResourceLoader.load(ref_path) as Texture2D
			if ref_tex != null:
				_hero_sheet_cache[skin_name] = ref_tex
				return ref_tex
	var sheet_path: String = "res://assets/rig/%s/sheet.png" % skin_name
	var tex: Texture2D = null
	if ResourceLoader.exists(sheet_path):
		tex = ResourceLoader.load(sheet_path) as Texture2D
	if tex == null and skin_name != "hero_arka_v7":
		var fb_path: String = "res://assets/rig/hero_arka_v7/sheet.png"
		if ResourceLoader.exists(fb_path):
			tex = ResourceLoader.load(fb_path) as Texture2D
	if tex != null:
		_hero_sheet_cache[skin_name] = tex
	return tex


static func default_appearance_for(preset_id: StringName) -> CharacterAppearance:
	return CharacterAppearance.from_config(V2ItemCatalog.outfit_config(get_hero_skin_for_preset(preset_id)))


## Busana yang tampil di dunia: pakaian dasar + visual zirah yang sedang dipakai.
func visible_appearance() -> CharacterAppearance:
	return outfit_preview(appearance, show_armor)


func set_outfit(look: CharacterAppearance, display_armor: bool) -> void:
	if appearance.same_as(look) and show_armor == display_armor:
		return
	appearance = look.copy()
	show_armor = display_armor
	if EventsBus.ref != null:
		EventsBus.ref.skin_changed.emit(skin_id)


func outfit_preview(base: CharacterAppearance, display_armor: bool) -> CharacterAppearance:
	var look: CharacterAppearance = base.copy()
	if not display_armor:
		return look
	var arm: ArmorData = ItemDatabase.get_armor(equipped_armor_id)
	if arm.visual_item != &"":
		look.wear(String(arm.visual_item), arm.visual_color)
	for extra_val: Variant in arm.visual_extras.values():
		if extra_val is Array:
			var entry: Array = extra_val as Array
			if entry.size() >= 2:
				look.wear(str(entry[0]), str(entry[1]))
			elif entry.size() == 1:
				look.wear(str(entry[0]), "")
	return look


func get_player_rig_skin() -> String:
	return get_hero_skin_for_preset(hero_preset_id)


func set_hero_preset(id: StringName) -> void:
	hero_preset_id = id if is_valid_hero_preset(id) else DEFAULT_HERO_PRESET
	appearance = default_appearance_for(hero_preset_id)
	show_armor = true
	if EventsBus.ref != null:
		EventsBus.ref.skin_changed.emit(skin_id)


func toggle_relaxed_mode() -> bool:
	relaxed_mode = not relaxed_mode
	_emit_stats()
	return relaxed_mode


func is_touch_enabled() -> bool:
	if touch_controls_override == 1:
		return true
	if touch_controls_override == 0:
		return false
	return DisplayServer.is_touchscreen_available()


func toggle_aim_assist() -> bool:
	aim_assist = not aim_assist
	return aim_assist


func toggle_quest_compass() -> bool:
	quest_compass = not quest_compass
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
	return quest_compass


func toggle_minimap() -> bool:
	show_minimap = not show_minimap
	if EventsBus.ref != null:
		EventsBus.ref.minimap_toggled.emit(show_minimap)
	return show_minimap


func get_outdoor_camera_zoom() -> float:
	return CAMERA_ZOOM_WIDE if camera_wide else CAMERA_ZOOM_CLOSE


func set_camera_wide(wide: bool) -> bool:
	camera_wide = wide
	if EventsBus.ref != null:
		EventsBus.ref.camera_zoom_changed.emit(get_outdoor_camera_zoom())
	return camera_wide


func toggle_camera_wide() -> bool:
	return set_camera_wide(not camera_wide)


func camera_feel_preset_key() -> String:
	if camera_shake_strength >= 0.75 and camera_look_ahead:
		return "ui_cam_feel_full"
	if camera_shake_strength > 0.01 or camera_look_ahead:
		return "ui_cam_feel_soft"
	return "ui_cam_feel_min"


func cycle_camera_feel_preset() -> void:
	match camera_feel_preset_key():
		"ui_cam_feel_full":
			camera_shake_strength = 0.5
			camera_look_ahead = true
		"ui_cam_feel_soft":
			camera_shake_strength = 0.0
			camera_look_ahead = false
		_:
			camera_shake_strength = 1.0
			camera_look_ahead = true


func toggle_visual_quality() -> bool:
	return set_visual_quality_high(not visual_quality_high)


func set_visual_quality_high(enabled: bool) -> bool:
	visual_quality_high = enabled
	if EventsBus.ref != null:
		EventsBus.ref.visual_quality_changed.emit(visual_quality_high)
	return visual_quality_high


func toggle_touch_controls() -> bool:
	var next_enabled: bool = not is_touch_enabled()
	touch_controls_override = 1 if next_enabled else 0
	if EventsBus.ref != null:
		EventsBus.ref.touch_controls_toggled.emit(next_enabled)
	return next_enabled


func spend_stat_point(stat_id: StringName) -> bool:
	if stat_points <= 0:
		return false
	match stat_id:
		&"hp":
			max_hp += 15
			hp = mini(hp + 15, total_max_hp())
		&"mp":
			max_mp += 8
			mp = mini(mp + 8, total_max_mp())
		&"atk":
			attack += 3
		&"def":
			defense += 2
		&"mag":
			magic += 3
		_:
			return false
	stat_points -= 1
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
	return true


func to_dict() -> Dictionary:
	var wpn_strs: Array[String] = []
	for w: StringName in owned_weapons:
		wpn_strs.append(String(w))
	var arm_strs: Array[String] = []
	for a: StringName in owned_armors:
		arm_strs.append(String(a))
	var ch_strs: Array[String] = []
	for ch_id: StringName in owned_charms:
		ch_strs.append(String(ch_id))
	var sk_strs: Array[String] = []
	for s: StringName in learned_skills:
		sk_strs.append(String(s))
	var cq_strs: Array[String] = []
	for c: StringName in claimed_quests:
		cq_strs.append(String(c))
	var aq_strs: Array[String] = []
	for aq_id: StringName in accepted_quests:
		aq_strs.append(String(aq_id))
	var hu_strs: Array[String] = []
	for hu_id: StringName in homestead_upgrades:
		hu_strs.append(String(hu_id))
	prune_expired_world_cooldowns()
	return {
		"hp": hp,
		"max_hp": max_hp,
		"mp": mp,
		"max_mp": max_mp,
		"stamina": stamina,
		"max_stamina": max_stamina,
		"flask_charges": flask_charges,
		"flask_max": flask_max,
		"level": level,
		"stat_points": stat_points,
		"exp": exp,
		"gold": gold,
		"attack": attack,
		"defense": defense,
		"magic": magic,
		"equipped_weapon_id": String(equipped_weapon_id),
		"equipped_armor_id": String(equipped_armor_id),
		"equipped_charm_id": String(equipped_charm_id),
		"owned_weapons": wpn_strs,
		"owned_armors": arm_strs,
		"owned_charms": ch_strs,
		"weapon_upgrades": weapon_upgrades.duplicate(true),
		"armor_upgrades": armor_upgrades.duplicate(true),
		"skin_id": String(skin_id),
		"hero_preset_id": String(hero_preset_id),
		"appearance": appearance.to_dict(),
		"show_armor": show_armor,
		"player_name": player_name,
		"story_stage": story_stage,
		"relaxed_mode": relaxed_mode,
		"current_map": current_map,
		"spawn_id": String(spawn_id),
		"visited_maps": visited_maps.duplicate(),
		"learned_skills": sk_strs,
		"active_skill_id": String(active_skill_id),
		"basic_style_id": String(basic_style_id),
		"tombak_v73": true,
		"finisher_id": String(finisher_id),
		"combo_branching": combo_branching,
		"combo_weapon_moves": combo_weapon_moves,
		"combo_chain": combo_chain_strings(),
		"skill_uses": skill_uses.duplicate(true),
		"claimed_quests": cq_strs,
		"accepted_quests": aq_strs,
		"kill_count": kill_count,
		"defeated_enemies": defeated_enemies.duplicate(true),
		"craft_count": craft_count,
		"fish_count": fish_count,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"world_hour": world_hour,
		"world_day": world_day,
		"flags": flags.duplicate(true),
		"inventory": inventory.duplicate(true),
		"play_time_sec": play_time_sec,
		"touch_controls_override": touch_controls_override,
		"aim_assist": aim_assist,
		"visual_quality_high": visual_quality_high,
		"quest_compass": quest_compass,
		"show_minimap": show_minimap,
		"camera_wide": camera_wide,
		"camera_shake_strength": camera_shake_strength,
		"camera_look_ahead": camera_look_ahead,
		"lost_gold_amount": lost_gold_amount,
		"lost_gold_map": lost_gold_map,
		"lost_gold_pos_x": lost_gold_pos.x,
		"lost_gold_pos_y": lost_gold_pos.y,
		"npc_bonds": npc_bonds.duplicate(true),
		"active_archetype_id": String(active_archetype_id),
		"homestead_upgrades": hu_strs,
		"caught_fish_species": caught_fish_species.duplicate(true),
		"map_pin_active": map_pin_active,
		"world_layout_version": 2,
		"map_pin_world_x": map_pin_world_pos.x,
		"map_pin_world_y": map_pin_world_pos.y,
		"show_map_npcs": show_map_npcs,
		"world_cooldowns": world_cooldowns.duplicate(),
		"active_meal_id": String(active_meal_id),
		"meal_buff_timer": meal_buff_timer,
		"fire_blade_timer": fire_blade_timer,
		"rested_buff_timer": rested_buff_timer,
		"rested_comfort_level": rested_comfort_level,
		"world_sim_state": {
			"transport": transport_sim.to_dict() if transport_sim != null else {},
			"economy": economy_sim.to_dict() if economy_sim != null else {},
		},
	}


func from_dict(d: Dictionary) -> void:
	max_hp = maxi(20, int(d.get("max_hp", 100)))
	max_mp = maxi(10, int(d.get("max_mp", 30)))
	mp = clampi(int(d.get("mp", max_mp)), 0, max_mp)
	max_stamina = maxf(180.0, float(d.get("max_stamina", 180.0)))
	stamina = clampf(float(d.get("stamina", max_stamina)), 0.0, max_stamina)
	flask_max = maxi(1, int(d.get("flask_max", 3)))
	flask_charges = clampi(int(d.get("flask_charges", flask_max)), 0, flask_max)
	level = maxi(1, int(d.get("level", 1)))
	stat_points = maxi(0, int(d.get("stat_points", 0)))
	exp = maxi(0, int(d.get("exp", 0)))
	gold = maxi(0, int(d.get("gold", 0)))
	attack = maxi(1, int(d.get("attack", 10)))
	defense = maxi(0, int(d.get("defense", 4)))
	magic = maxi(1, int(d.get("magic", 8)))

	var eq_w: StringName = StringName(str(d.get("equipped_weapon_id", "")))
	equipped_weapon_id = eq_w if ItemDatabase.has_weapon(eq_w) else &""
	var eq_a: StringName = StringName(str(d.get("equipped_armor_id", "cloth_tunic")))
	equipped_armor_id = eq_a if ItemDatabase.has_armor(eq_a) else &"cloth_tunic"

	owned_weapons = []
	var ow_var: Variant = d.get("owned_weapons", [])
	if ow_var is Array:
		for item_v: Variant in ow_var:
			var sn: StringName = StringName(str(item_v))
			if ItemDatabase.has_weapon(sn) and not owned_weapons.has(sn):
				owned_weapons.append(sn)
	if equipped_weapon_id != &"" and not owned_weapons.has(equipped_weapon_id):
		owned_weapons.append(equipped_weapon_id)

	owned_armors = []
	var oa_var: Variant = d.get("owned_armors", ["cloth_tunic"])
	if oa_var is Array:
		for item_v: Variant in oa_var:
			var sn: StringName = StringName(str(item_v))
			if ItemDatabase.has_armor(sn) and not owned_armors.has(sn):
				owned_armors.append(sn)
	if not owned_armors.has(equipped_armor_id):
		owned_armors.append(equipped_armor_id)

	var eq_c: StringName = StringName(str(d.get("equipped_charm_id", "")))
	equipped_charm_id = eq_c if CharmDatabase.has_charm(eq_c) else &""
	owned_charms = []
	var oc_var: Variant = d.get("owned_charms", [])
	if oc_var is Array:
		for c_v: Variant in oc_var:
			var c_sn: StringName = StringName(str(c_v))
			if CharmDatabase.has_charm(c_sn) and not owned_charms.has(c_sn):
				owned_charms.append(c_sn)
	if equipped_charm_id != &"" and not owned_charms.has(equipped_charm_id):
		owned_charms.append(equipped_charm_id)

	weapon_upgrades = {}
	var wu_var: Variant = d.get("weapon_upgrades", {})
	if wu_var is Dictionary:
		for k_wu: Variant in wu_var.keys():
			var sn_wu: StringName = StringName(str(k_wu))
			var lv_wu: int = clampi(int(wu_var[k_wu]), 0, CraftLogic.MAX_FORGE_LEVEL)
			if ItemDatabase.has_weapon(sn_wu) and lv_wu > 0:
				weapon_upgrades[String(sn_wu)] = lv_wu

	armor_upgrades = {}
	var au_var: Variant = d.get("armor_upgrades", {})
	if au_var is Dictionary:
		for k_au: Variant in au_var.keys():
			var sn_au: StringName = StringName(str(k_au))
			var lv_au: int = clampi(int(au_var[k_au]), 0, CraftLogic.MAX_FORGE_LEVEL)
			if ItemDatabase.has_armor(sn_au) and lv_au > 0:
				armor_upgrades[String(sn_au)] = lv_au

	active_statuses = {}
	_status_tick_accum = {}

	hp = clampi(int(d.get("hp", max_hp)), 1, total_max_hp())

	var loaded_skin: StringName = StringName(str(d.get("skin_id", "mc2_slave")))
	skin_id = loaded_skin if AVAILABLE_SKINS.has(loaded_skin) else &"mc2_slave"
	var loaded_preset: StringName = StringName(str(d.get("hero_preset_id", String(DEFAULT_HERO_PRESET))))
	hero_preset_id = loaded_preset if is_valid_hero_preset(loaded_preset) else DEFAULT_HERO_PRESET
	var ap_var: Variant = d.get("appearance", {})
	appearance = CharacterAppearance.from_dict(
		ap_var as Dictionary if ap_var is Dictionary else {},
		default_appearance_for(hero_preset_id)
	)
	# Save lama Arka dengan busana bawaan ikut memakai desain Arka baru.
	# Kombinasi pakaian yang pernah diubah pemain tetap dipertahankan.
	if not d.has("show_armor") and get_hero_skin_for_preset(hero_preset_id) == "hero_arka_v7" and ap_var is Dictionary:
		var old_arka: CharacterAppearance = CharacterAppearance.from_config(V2ItemCatalog.preset("arka_tunic"))
		if appearance.items == old_arka.items and appearance.colors == old_arka.colors:
			appearance = default_appearance_for(hero_preset_id)
	show_armor = bool(d.get("show_armor", true))
	var loaded_name: String = str(d.get("player_name", "Arka")).strip_edges()
	player_name = loaded_name if not loaded_name.is_empty() else "Arka"
	story_stage = maxi(0, int(d.get("story_stage", 0)))
	relaxed_mode = bool(d.get("relaxed_mode", false))
	var map_path: String = str(d.get("current_map", DEFAULT_MAP))
	current_map = map_path if ResourceLoader.exists(map_path) else DEFAULT_MAP
	spawn_id = StringName(str(d.get("spawn_id", "default")))

	visited_maps = [DEFAULT_MAP]
	var vm_var: Variant = d.get("visited_maps", [DEFAULT_MAP])
	if vm_var is Array:
		for v_str: Variant in vm_var:
			var s: String = str(v_str)
			if not visited_maps.has(s):
				visited_maps.append(s)

	learned_skills = [&"fire"]
	var ls_var: Variant = d.get("learned_skills", ["fire"])
	if ls_var is Array:
		for sk_v: Variant in ls_var:
			var sk_sn: StringName = StringName(str(sk_v))
			if not SkillDatabase.get_skill(sk_sn).is_empty() and not learned_skills.has(sk_sn):
				learned_skills.append(sk_sn)
	var act_sk: StringName = StringName(str(d.get("active_skill_id", "fire")))
	active_skill_id = act_sk if learned_skills.has(act_sk) else learned_skills[0]

	combo_chain = ComboDatabase.sanitize(d.get("combo_chain", null), maxi(1, int(d.get("level", 1))))
	basic_style_id = StringName(str(d.get("basic_style_id", ComboDatabase.DEFAULT_BASIC)))
	if basic_style_id not in ComboDatabase.BASIC_STYLES:
		basic_style_id = ComboDatabase.DEFAULT_BASIC
	finisher_id = StringName(str(d.get("finisher_id", ComboDatabase.DEFAULT_FINISHER)))
	if finisher_id not in ComboDatabase.FINISHERS:
		finisher_id = ComboDatabase.DEFAULT_FINISHER
	# Simpanan sebelum V7.3 memaksa pasangan bawaan saat memasang tombak.
	if not d.has("tombak_v73") and equipped_weapon_id == &"iron_spear" and basic_style_id == ComboDatabase.DEFAULT_BASIC:
		basic_style_id = &"ragam_tombak"
		if finisher_id == ComboDatabase.DEFAULT_FINISHER:
			finisher_id = &"ragam_tombak_4"
	combo_weapon_moves = bool(d.get("combo_weapon_moves", false))
	combo_branching = bool(d.get("combo_branching", combo_chain == ComboDatabase.default_chain()))

	var su_var: Variant = d.get("skill_uses", {})
	skill_uses = {}
	if su_var is Dictionary:
		for k_su: Variant in (su_var as Dictionary).keys():
			skill_uses[str(k_su)] = maxi(0, int((su_var as Dictionary)[k_su]))

	claimed_quests = []
	var cq_var: Variant = d.get("claimed_quests", [])
	if cq_var is Array:
		for q_v: Variant in cq_var:
			var q_sn: StringName = StringName(str(q_v))
			if not claimed_quests.has(q_sn):
				claimed_quests.append(q_sn)

	accepted_quests = []
	var aq_var: Variant = d.get("accepted_quests", [])
	if aq_var is Array:
		for aq_v: Variant in aq_var:
			var aq_sn: StringName = StringName(str(aq_v))
			if not accepted_quests.has(aq_sn):
				accepted_quests.append(aq_sn)
	for cq_done: StringName in claimed_quests:
		if not accepted_quests.has(cq_done):
			accepted_quests.append(cq_done)

	kill_count = maxi(0, int(d.get("kill_count", 0)))
	var de_var: Variant = d.get("defeated_enemies", {})
	defeated_enemies = {}
	if de_var is Dictionary:
		for k_de: Variant in de_var.keys():
			var c_de: int = int(de_var[k_de])
			if c_de > 0:
				defeated_enemies[str(k_de)] = c_de
	craft_count = maxi(0, int(d.get("craft_count", 0)))
	fish_count = maxi(0, int(d.get("fish_count", 0)))
	set_music_volume(float(d.get("music_volume", 0.75)))
	set_sfx_volume(float(d.get("sfx_volume", 0.85)))

	world_hour = clampf(float(d.get("world_hour", 9.0)), 0.0, 23.99)
	world_day = maxi(1, int(d.get("world_day", 1)))
	var loaded_flags: Variant = d.get("flags", {})
	flags = loaded_flags.duplicate(true) if loaded_flags is Dictionary else {}
	var loaded_inv: Variant = d.get("inventory", {"potion": 2, "ether": 1})
	inventory = {}
	if loaded_inv is Dictionary:
		for k_inv: Variant in (loaded_inv as Dictionary).keys():
			var c_inv: int = int((loaded_inv as Dictionary)[k_inv])
			if c_inv > 0:
				inventory[str(k_inv)] = c_inv
	else:
		inventory = {"potion": 2}
	play_time_sec = maxf(0.0, float(d.get("play_time_sec", 0.0)))
	touch_controls_override = clampi(int(d.get("touch_controls_override", -1)), -1, 1)
	aim_assist = bool(d.get("aim_assist", true))
	visual_quality_high = bool(d.get("visual_quality_high", true))
	quest_compass = bool(d.get("quest_compass", true))
	show_minimap = bool(d.get("show_minimap", true))
	camera_wide = bool(d.get("camera_wide", true))
	camera_shake_strength = clampf(float(d.get("camera_shake_strength", 1.0)), 0.0, 1.0)
	camera_look_ahead = bool(d.get("camera_look_ahead", true))
	lost_gold_amount = maxi(0, int(d.get("lost_gold_amount", 0)))
	lost_gold_map = str(d.get("lost_gold_map", "")) if lost_gold_amount > 0 else ""
	lost_gold_pos = Vector2(float(d.get("lost_gold_pos_x", 0.0)), float(d.get("lost_gold_pos_y", 0.0)))
	_defeat_recorded = false
	npc_bonds = {}
	var nb_var: Variant = d.get("npc_bonds", {})
	if nb_var is Dictionary:
		for k_nb: Variant in nb_var.keys():
			npc_bonds[str(k_nb)] = clampi(int(nb_var[k_nb]), 0, 100)
	var arch_loaded: StringName = StringName(str(d.get("active_archetype_id", "wanderer")))
	active_archetype_id = arch_loaded if ArchetypeDatabase.is_unlocked(arch_loaded, learned_skills) else &"wanderer"
	homestead_upgrades = []
	var hu_var: Variant = d.get("homestead_upgrades", [])
	if hu_var is Array:
		for hu_v: Variant in hu_var:
			var hu_sn: StringName = StringName(str(hu_v))
			if HomesteadDatabase.has_upgrade(hu_sn) and not homestead_upgrades.has(hu_sn):
				homestead_upgrades.append(hu_sn)
	rested_buff_timer = maxf(0.0, float(d.get("rested_buff_timer", 0.0)))
	rested_comfort_level = clampi(int(d.get("rested_comfort_level", 0)), 0, 16)
	if rested_buff_timer <= 0.0:
		rested_comfort_level = 0
	active_meal_id = StringName(str(d.get("active_meal_id", "")))
	meal_buff_timer = maxf(0.0, float(d.get("meal_buff_timer", 0.0)))
	if active_meal_id == &"" or meal_buff_timer <= 0.0 or CookingDatabase.get_meal(active_meal_id).is_empty():
		active_meal_id = &""
		meal_buff_timer = 0.0
	caught_fish_species = {}
	var cfs_var: Variant = d.get("caught_fish_species", {})
	if cfs_var is Dictionary:
		for k_cf: Variant in cfs_var.keys():
			var rec_v: Variant = cfs_var[k_cf]
			if rec_v is Dictionary:
				caught_fish_species[str(k_cf)] = (rec_v as Dictionary).duplicate()
	map_pin_active = bool(d.get("map_pin_active", false))
	map_pin_world_pos = Vector2(float(d.get("map_pin_world_x", 0.0)), float(d.get("map_pin_world_y", 0.0)))
	if int(d.get("world_layout_version", 1)) < 2:
		map_pin_world_pos = WorldLayout.legacy_to_world(map_pin_world_pos)
	show_map_npcs = bool(d.get("show_map_npcs", true))
	world_cooldowns = {}
	var wc_var: Variant = d.get("world_cooldowns", {})
	if wc_var is Dictionary:
		for k_wc: Variant in wc_var.keys():
			var cd_key: String = str(k_wc).strip_edges()
			var deadline_wc: float = float(wc_var[k_wc])
			if not cd_key.is_empty() and deadline_wc > play_time_sec:
				world_cooldowns[cd_key] = deadline_wc
	fire_blade_timer = clampf(float(d.get("fire_blade_timer", 0.0)), 0.0, FIRE_BLADE_DURATION)
	_sim_accum_hours = 0.0
	_ensure_world_sims()
	var sim_v: Variant = d.get("world_sim_state", {})
	var sim_d: Dictionary = sim_v as Dictionary if sim_v is Dictionary else {}
	var econ_v: Variant = sim_d.get("economy", null)
	var has_valid_econ: bool = econ_v is Dictionary and not (econ_v as Dictionary).is_empty()
	if economy_sim != null:
		if has_valid_econ:
			economy_sim.from_dict(econ_v as Dictionary)
		else:
			economy_sim.reset()
		economy_sim.set_narrative_flags(flags)
		economy_sim.clamp_clock_bounds(world_day, play_time_sec)
		if not has_valid_econ or economy_sim.last_reset_day() <= 0:
			economy_sim.try_daily_reset(world_day, play_time_sec)
	var trans_v: Variant = sim_d.get("transport", null)
	var has_valid_transport: bool = false
	if trans_v is Dictionary and not (trans_v as Dictionary).is_empty():
		var fleets_v: Variant = (trans_v as Dictionary).get("fleets", null)
		has_valid_transport = fleets_v is Dictionary and not (fleets_v as Dictionary).is_empty()
	if transport_sim != null:
		if has_valid_transport:
			transport_sim.from_dict(trans_v as Dictionary)
			transport_sim.clamp_clock_bounds(world_day, economy_sim)
		else:
			transport_sim.reset()
			if world_day >= 2:
				transport_sim.on_new_day(world_day, flags, economy_sim)
	if economy_sim != null and transport_sim != null:
		economy_sim.sync_disruptions_from_fleets(transport_sim.get_all_fleet_states())
	reconcile_daily_and_tax_flags()
	hp = clampi(int(d.get("hp", max_hp)), 1, total_max_hp())
	mp = clampi(int(d.get("mp", max_mp)), 0, total_max_mp())
	_emit_stats()
	_emit_inventory()
	if EventsBus.ref != null:
		EventsBus.ref.skin_changed.emit(skin_id)
		EventsBus.ref.touch_controls_toggled.emit(is_touch_enabled())
		EventsBus.ref.time_of_day_changed.emit(world_hour)
		EventsBus.ref.skill_changed.emit(active_skill_id)
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.visual_quality_changed.emit(visual_quality_high)
		EventsBus.ref.combo_chain_changed.emit()

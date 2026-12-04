class_name DistrictLifeDatabase
extends RefCounted
## Data & logika murni atmosfer serta aktivitas harian 3 distrik Kota Lumina:
## - kgate (Gerbang Seribu Lentera): Buku Log Gerbang & teh hangat penjaga
## - kpermukiman (Taman Bangsawan & Katedral): Harum Taman & Lonceng Katedral 12:00/18:00
## - kbawah (Industri & Pasar Malam): Kedai Pasar Malam & Buku Shift Tambang (+1 ore di Hari Bara/Pasar)
## Seluruh teks bebas en-dash (U+2013) demi kompatibilitas lumina_pixel.fnt.

const FLAG_GATE_LOG_DAY: String = "district_gate_log_day"
const FLAG_GARDEN_DAY: String = "district_garden_day"
const FLAG_NIGHT_STALL_DAY: String = "district_night_stall_day"
const FLAG_MINE_SHIFT_DAY: String = "district_mine_shift_day"
const FLAG_CATHEDRAL_BELL_NOON_DAY: String = "district_cathedral_noon_day"
const FLAG_CATHEDRAL_BELL_DUSK_DAY: String = "district_cathedral_dusk_day"

const NIGHT_STALL_COST: int = 10
const GATE_TEA_HEAL_HP: int = 15
const GATE_LOG_EXP: int = 8
const GARDEN_RESTORE_MP: int = 16
const GARDEN_EXP: int = 8
const NIGHT_STALL_EXP: int = 12
const MINE_SHIFT_EXP: int = 10

const GATE_LOGS: Array[String] = [
	"3 kereta gandum dari Desa Kincir dan 1 kafilah kain memasuki Kota Lumina dengan lancar.",
	"Rombongan pelajar Akademi kembali dari survei Hutan Lumina membawa sampel kristal cahaya.",
	"Kurir Bima melintas pagi-pagi mengantar surat segel menuju Balai Dewan Permukiman.",
	"Pedagang ikan dari Danau Cermin menurunkan 4 peti ikan segar untuk Pasar Lumina.",
	"Kereta pengangkut bijih besi dari Distrik Bawah berangkat menuju pandai besi gerbang.",
	"Para pengelana timur berdatangan membawa kabar cuaca tenang menjelang akhir pekan.",
	"Hari Pasar! Arus kereta dagang meningkat dua kali lipat sejak matahari terbit.",
]

const NIGHT_MARKET_DISHES: Array[Dictionary] = [
	{"name": "Sate Rempah Bara", "rumor": "Katanya para petarung Gelanggang selalu makan tusukan ini sebelum naik ring."},
	{"name": "Wedang Jahe Lentera", "rumor": "Pedagang malam sering melihat cahaya aneh memantul dari rel tambang barat."},
	{"name": "Roti Panggang Bawang Kota", "rumor": "Aroma panggangan malam di Distrik Bawah selalu mengundang penjaga lepas shift."},
	{"name": "Sup Tulang Pekerja", "rumor": "Pandai besi bilang bijih berkualitas paling sering keluar pada Hari Bara dan Hari Pasar."},
]


static func is_night_market_open(hour: float, rain_intensity: float) -> bool:
	if rain_intensity >= 0.42:
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= 17.5 or h < 5.5


static func is_gate_lanterns_lit(hour: float, rain_intensity: float) -> bool:
	if rain_intensity >= 0.25:
		return true
	var h: float = fposmod(hour, 24.0)
	return h >= 17.5 or h < 6.0


static func are_butterflies_out(hour: float, rain_intensity: float) -> bool:
	if rain_intensity >= 0.20:
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= 7.0 and h < 17.5


static func cathedral_bell_slot(hour: float) -> StringName:
	var h: float = fposmod(hour, 24.0)
	if h >= 12.0 and h < 12.35:
		return &"noon"
	if h >= 18.0 and h < 18.35:
		return &"dusk"
	return &""


static func check_and_mark_cathedral_bell(gs: GameStateStore, hour: float) -> StringName:
	if gs == null:
		return &""
	var slot: StringName = cathedral_bell_slot(hour)
	if slot == &"":
		return &""
	var fk: String = FLAG_CATHEDRAL_BELL_NOON_DAY if slot == &"noon" else FLAG_CATHEDRAL_BELL_DUSK_DAY
	if int(gs.flags.get(fk, 0)) == gs.world_day:
		return &""
	gs.flags[fk] = gs.world_day
	return slot


static func can_claim_gate_log(gs: GameStateStore) -> bool:
	return gs != null and int(gs.flags.get(FLAG_GATE_LOG_DAY, 0)) != gs.world_day


static func read_gate_log(gs: GameStateStore, weather_mode: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var dow: int = gs.day_of_week()
	var entry: String = GATE_LOGS[posmod(dow, GATE_LOGS.size())]
	var weather_note: String = "Cuaca hujan membuat petugas memasang lentera gerbang lebih awal." if weather_mode == &"rain" else "Lampu gerbang siap menyala saat senja tiba."
	var claimed_today: bool = can_claim_gate_log(gs)
	if claimed_today:
		gs.flags[FLAG_GATE_LOG_DAY] = gs.world_day
		gs.heal_player(GATE_TEA_HEAL_HP)
		gs.stamina = gs.max_stamina
		gs.grant_rewards(GATE_LOG_EXP, 0)
	return {
		"ok": true,
		"claimed_reward": claimed_today,
		"pages": PackedStringArray([
			"Buku Log Gerbang Seribu Lentera - Hari %d (%s): %s" % [gs.world_day, gs.day_name(), entry],
			"%s %s" % [
				weather_note,
				"Penjaga menyuguhkan secangkir teh hangat (+%d HP, Stamina penuh, +%d EXP)!" % [GATE_TEA_HEAL_HP, GATE_LOG_EXP] if claimed_today else "Terima kasih telah memeriksa laporan gerbang hari ini.",
			],
		]),
	}


static func can_claim_garden(gs: GameStateStore) -> bool:
	return gs != null and int(gs.flags.get(FLAG_GARDEN_DAY, 0)) != gs.world_day


static func visit_noble_garden(gs: GameStateStore, weather_mode: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var weather_desc: String = "Aroma tanah basah dan bunga taman terasa sejuk di bawah rintik hujan." if weather_mode == &"rain" else "Kupu-kupu dan harum kelopak mawar menenangkan pikiran di tepi air mancur."
	var claimed_today: bool = can_claim_garden(gs)
	if claimed_today:
		gs.flags[FLAG_GARDEN_DAY] = gs.world_day
		gs.clear_all_statuses()
		gs.restore_mp(GARDEN_RESTORE_MP)
		gs.grant_rewards(GARDEN_EXP, 0)
	return {
		"ok": true,
		"claimed_reward": claimed_today,
		"pages": PackedStringArray([
			"Taman Air Mancur Permukiman: %s" % weather_desc,
			"Aliran mana terasa jernih kembali (+%d MP, status bersih, +%d EXP)!" % [GARDEN_RESTORE_MP, GARDEN_EXP] if claimed_today else "Suasana taman tetap damai menemani langkahmu di Distrik Permukiman.",
		]),
	}


static func can_order_night_stall(gs: GameStateStore, hour: float, rain_intensity: float) -> bool:
	if gs == null or not is_night_market_open(hour, rain_intensity):
		return false
	return int(gs.flags.get(FLAG_NIGHT_STALL_DAY, 0)) != gs.world_day


static func order_night_stall(gs: GameStateStore, hour: float, rain_intensity: float) -> Dictionary:
	if gs == null or not is_night_market_open(hour, rain_intensity):
		return {"ok": false, "reason": "closed"}
	if int(gs.flags.get(FLAG_NIGHT_STALL_DAY, 0)) == gs.world_day:
		return {"ok": false, "reason": "already_eaten"}
	if gs.gold < NIGHT_STALL_COST:
		return {"ok": false, "reason": "no_gold", "cost": NIGHT_STALL_COST}
	var dish: Dictionary = NIGHT_MARKET_DISHES[posmod(gs.world_day - 1, NIGHT_MARKET_DISHES.size())]
	gs.gold = maxi(0, gs.gold - NIGHT_STALL_COST)
	gs.flags[FLAG_NIGHT_STALL_DAY] = gs.world_day
	gs.heal_player(gs.total_max_hp())
	gs.restore_mp(gs.total_max_mp())
	gs.stamina = gs.max_stamina
	gs.grant_rewards(NIGHT_STALL_EXP, 0)
	return {
		"ok": true,
		"dish_name": str(dish["name"]),
		"rumor": str(dish["rumor"]),
		"cost": NIGHT_STALL_COST,
		"exp": NIGHT_STALL_EXP,
	}


static func is_mine_bonus_day(gs: GameStateStore) -> bool:
	if gs == null:
		return false
	var dow: int = gs.day_of_week()
	return dow == 4 or dow == 6 # Hari Bara (4) atau Hari Pasar (6)


static func can_claim_mine_shift(gs: GameStateStore) -> bool:
	return gs != null and int(gs.flags.get(FLAG_MINE_SHIFT_DAY, 0)) != gs.world_day


static func inspect_mine_shift(gs: GameStateStore) -> Dictionary:
	if gs == null:
		return {"ok": false}
	var bonus_ore: bool = is_mine_bonus_day(gs)
	var claimed_today: bool = can_claim_mine_shift(gs)
	var got_ore: bool = false
	if claimed_today:
		gs.flags[FLAG_MINE_SHIFT_DAY] = gs.world_day
		gs.grant_rewards(MINE_SHIFT_EXP, 0)
		if bonus_ore:
			gs.add_item(&"ore", 1)
			got_ore = true
	var report: String = "Urat bijih besi hari ini melimpah ruah - kepala regu menyisakan 1x Bijih untukmu!" if bonus_ore else "Penggalian hari ini berjalan stabil; bijih terbanyak biasanya muncul pada Hari Bara dan Hari Pasar."
	return {
		"ok": true,
		"claimed_reward": claimed_today,
		"got_ore": got_ore,
		"pages": PackedStringArray([
			"Catatan Shift Tambang Barat - Hari %d (%s): %s" % [gs.world_day, gs.day_name(), report],
			("Kamu mencatat laporan tambang (+%d EXP%s)!" % [MINE_SHIFT_EXP, ", +1x Bijih" if got_ore else ""]) if claimed_today else "Catatan shift hari ini sudah kamu periksa.",
		]),
	}

class_name CombatMath
extends RefCounted

const COMBO_MULT: Array[float] = [1.0, 1.18, 1.35, 1.6, 2.0]
const COMBO_KB: Array[float] = [1.0, 1.15, 1.3, 1.55, 2.1]
const STAMINA_ROLL: float = 14.0
const STAMINA_SPIN: float = 20.0
const MP_FIREBALL: int = 8
const STAMINA_REGEN_DELAY: float = 0.35
const STAMINA_REGEN_PER_SEC: float = 36.0
const FLASK_HEAL_RATIO: float = 0.45
const RELAXED_STAMINA_MULT: float = 0.5
const RELAXED_DAMAGE_MULT: float = 0.65
const MELEE_MP_GAIN_BASE: int = 2
const MELEE_MP_GAIN_FINISHER: int = 3
const MELEE_MP_GAIN_CRIT_BONUS: int = 1
const INPUT_BUFFER_WINDOW: float = 0.14
const POISE_BY_WEAPON: Dictionary = {
	"hammer": 34.0,
	"greatsword": 30.0,
	"axe": 26.0,
	"spear": 20.0,
	"sword": 18.0,
	"unarmed": 16.0,
	"bow": 14.0,
	"staff": 12.0,
}


static func combo_multiplier(combo_step: int) -> float:
	var idx: int = clampi(combo_step - 1, 0, COMBO_MULT.size() - 1)
	return COMBO_MULT[idx]


static func combo_knockback_multiplier(combo_step: int) -> float:
	var idx: int = clampi(combo_step - 1, 0, COMBO_KB.size() - 1)
	return COMBO_KB[idx]


static func compute_damage(
	atk: int,
	target_def: int,
	combo_step: int,
	weapon_mult: float,
	crit_chance: float,
	rng: RandomNumberGenerator
) -> Dictionary:
	var c_mult: float = combo_multiplier(combo_step)
	var raw: float = float(atk) * weapon_mult * c_mult - float(target_def) * 0.5
	var variance: float = 1.0 + rng.randf_range(-0.08, 0.08)
	var is_crit: bool = crit_chance >= 1.0 or rng.randf() < clampf(crit_chance, 0.0, 1.0)
	var crit_mult: float = 1.5 if is_crit else 1.0
	var amount: int = maxi(1, roundi(raw * variance * crit_mult))
	return {
		"amount": amount,
		"is_crit": is_crit,
	}


static func compute_charge_damage(
	atk: int,
	target_def: int,
	weapon_mult: float,
	rng: RandomNumberGenerator,
	crit_chance: float = 0.22
) -> Dictionary:
	var raw: float = float(atk) * weapon_mult * 2.1 - float(target_def) * 0.45
	var variance: float = 1.0 + rng.randf_range(-0.06, 0.06)
	var is_crit: bool = crit_chance >= 1.0 or rng.randf() < clampf(crit_chance, 0.0, 1.0)
	var crit_mult: float = 1.5 if is_crit else 1.0
	return {
		"amount": maxi(1, roundi(raw * variance * crit_mult)),
		"is_crit": is_crit,
	}


static func compute_magic_damage(
	mag: int,
	target_def: int,
	power: float,
	rng: RandomNumberGenerator
) -> int:
	var raw: float = float(mag) * power - float(target_def) * 0.35
	var variance: float = 1.0 + rng.randf_range(-0.06, 0.06)
	return maxi(2, roundi(raw * variance))


static func compute_magic_hit(
	mag: int,
	target_def: int,
	power: float,
	rng: RandomNumberGenerator,
	crit_chance: float = 0.0
) -> Dictionary:
	var raw: float = float(mag) * power - float(target_def) * 0.35
	var variance: float = 1.0 + rng.randf_range(-0.06, 0.06)
	var is_crit: bool = crit_chance >= 1.0 or rng.randf() < clampf(crit_chance, 0.0, 1.0)
	var crit_mult: float = 1.5 if is_crit else 1.0
	var amount: int = maxi(2, roundi(raw * variance * crit_mult))
	return {
		"amount": amount,
		"is_crit": is_crit,
	}


static func compute_enemy_damage(
	enemy_atk: int,
	player_def: int,
	relaxed_mode: bool,
	rng: RandomNumberGenerator
) -> int:
	var raw: float = float(enemy_atk) - float(player_def) * 0.5
	var variance: float = 1.0 + rng.randf_range(-0.06, 0.06)
	var diff_mult: float = RELAXED_DAMAGE_MULT if relaxed_mode else 1.0
	return maxi(1, roundi(raw * variance * diff_mult))


static func stamina_cost(base_cost: float, relaxed_mode: bool) -> float:
	if base_cost <= 0.0:
		return 0.0
	var mult: float = RELAXED_STAMINA_MULT if relaxed_mode else 1.0
	var scaled: float = base_cost * mult
	# Biaya kontinu per-frame (seperti sprint: delta * 7.5 < 1.0) tidak boleh di-clamp ke 1.0/frame.
	if base_cost < 1.0:
		return scaled
	return maxf(1.0, float(roundi(scaled)))


static func compute_flask_heal(max_hp: int) -> int:
	return maxi(1, roundi(float(max_hp) * FLASK_HEAL_RATIO))


## R-06: Ritme "Pedang Isi MP" — pukulan jarak dekat memulihkan +2 MP (+3 untuk finisher/putar, +1 jika kritis).
static func compute_melee_mp_gain(combo_step: int, is_crit: bool, is_spin: bool = false) -> int:
	var gain: int = MELEE_MP_GAIN_FINISHER if (combo_step >= 3 or is_spin) else MELEE_MP_GAIN_BASE
	if is_crit:
		gain += MELEE_MP_GAIN_CRIT_BONUS
	return gain


static func exp_to_next_level(level: int) -> int:
	var lv: int = maxi(1, level)
	return 20 + (lv - 1) * 15 + (lv - 1) * (lv - 1) * 4


static func apply_exp(level: int, current_exp: int, gained_exp: int) -> Dictionary:
	var lv: int = maxi(1, level)
	var xp: int = maxi(0, current_exp) + maxi(0, gained_exp)
	var levels_gained: int = 0
	var needed: int = exp_to_next_level(lv)
	while xp >= needed:
		xp -= needed
		lv += 1
		levels_gained += 1
		needed = exp_to_next_level(lv)
	return {
		"level": lv,
		"exp": xp,
		"levels_gained": levels_gained,
	}


## Menghitung kerusakan poise berdasarkan jenis senjata, tahap kombo, serangan berat, dan kritis.
static func poise_damage_for(
	weapon_type: String,
	combo_step: int,
	is_heavy: bool,
	is_crit: bool
) -> float:
	var base_val: float = float(POISE_BY_WEAPON.get(weapon_type, 16.0))
	base_val *= 1.0 + float(clampi(combo_step - 1, 0, 3)) * 0.14
	if is_heavy:
		base_val *= 1.45
	if is_crit:
		base_val *= 1.25
	return maxf(4.0, base_val)


## Pengali kerusakan saat serangan balasan (counter-ready) aktif setelah tangkis/hindar sempurna.
static func counter_ready_multiplier() -> float:
	return 1.40


## Pengali kerusakan saat mengeksekusi musuh dalam kondisi goyah (stagger).
static func stagger_execute_multiplier() -> float:
	return 1.50


## Menghitung bonus kerusakan ledakan reaksi elemental berdasarkan kerusakan dasar & ID reaksi.
static func elemental_reaction_damage(base_dmg: int, reaction_id: StringName) -> int:
	match reaction_id:
		&"shatter_steam":
			return maxi(10, roundi(float(base_dmg) * 0.65) + 12)
		&"toxin_ignite":
			return maxi(8, roundi(float(base_dmg) * 0.55) + 10)
		&"lumina_purify":
			return maxi(8, roundi(float(base_dmg) * 0.50) + 8)
		&"gale_swirl":
			return maxi(6, roundi(float(base_dmg) * 0.40) + 6)
		_:
			return maxi(6, roundi(float(base_dmg) * 0.40) + 6)

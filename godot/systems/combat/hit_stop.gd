class_name HitStop
extends RefCounted
## Hit stop: permainan dibekukan sesaat (skala waktu sangat kecil) saat pukulan pemain kena, agar pukulan terasa berat.
## Mendukung profil durasi per bobot kelas senjata (unarmed, sword, greatsword, spear, axe, hammer, bow, staff),
## pagar anti-chain-lock (MAX_CHAIN_USEC = 125 ms) untuk rentetan multi-proyektil, satu loop timer tunggal per sesi freeze,
## dan pemulihan Engine.time_scale instan yang aman.
## Dilewati saat headless secara bawaan agar tidak mengganggu waktu simulasi (kecuali force_in_headless = true).

## Batas maksimum perpanjangan beruntun hitstop ringan (0,125 dtk) agar rentetan multi-hit tidak membekukan permainan.
const MAX_CHAIN_USEC: int = 125_000

## Durasi hitstop per kelas senjata: Vector2(ringan, berat/finisher).
const WEAPON_DURATIONS: Dictionary = {
	"unarmed": Vector2(0.028, 0.052),
	"sword": Vector2(0.038, 0.062),
	"greatsword": Vector2(0.050, 0.080),
	"spear": Vector2(0.040, 0.066),
	"axe": Vector2(0.052, 0.082),
	"hammer": Vector2(0.064, 0.095),
	"bow": Vector2(0.024, 0.056),
	"staff": Vector2(0.028, 0.062),
}

static var _until_usec: int = 0
static var _chain_start_usec: int = 0
static var _previous_time_scale: float = 1.0
static var _timer_running: bool = false
static var _token: int = 0


static func hit_stop_for_weapon(weapon_type: String, is_heavy: bool = false, is_crit: bool = false) -> float:
	var key: String = "sword"
	var raw_clean: String = weapon_type.strip_edges().to_lower()
	if raw_clean == "greatsword" or raw_clean == "knight_greatsword" or raw_clean == "royal_greatsword":
		key = "greatsword"
	elif not raw_clean.is_empty():
		key = Hitbox.normalize_weapon_type(raw_clean)
	var pair: Vector2 = WEAPON_DURATIONS.get(key, WEAPON_DURATIONS["sword"]) as Vector2
	if is_heavy and is_crit:
		return minf(pair.y * 1.12, 0.112)
	if is_heavy or is_crit:
		return pair.y
	return pair.x


static func is_active() -> bool:
	return _until_usec > 0


static func cancel() -> void:
	if _until_usec > 0:
		Engine.time_scale = _previous_time_scale
	_until_usec = 0
	_chain_start_usec = 0
	_timer_running = false
	_token += 1


static func apply_for_weapon(
	tree: SceneTree,
	weapon_type: String,
	is_heavy: bool = false,
	is_crit: bool = false,
	time_scale: float = 0.05,
	force_in_headless: bool = false
) -> void:
	if tree == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return
	var dur: float = hit_stop_for_weapon(weapon_type, is_heavy, is_crit)
	apply(tree, dur, time_scale, force_in_headless)


static func apply(
	tree: SceneTree,
	duration: float,
	time_scale: float = 0.05,
	force_in_headless: bool = false
) -> void:
	if not is_finite(duration) or duration <= 0.0:
		return
	if tree == null or (not force_in_headless and DisplayServer.get_name() == "headless"):
		return
	var safe_time_scale: float = clampf(time_scale, 0.01, 1.0) if is_finite(time_scale) else 0.05

	var effective_duration: float = duration
	if GameStateStore.ref != null:
		var shake_val: Variant = GameStateStore.ref.get(&"camera_shake_strength")
		if (shake_val is float or shake_val is int) and is_finite(float(shake_val)) and float(shake_val) <= 0.01:
			effective_duration = minf(effective_duration * 0.5, 0.045)
	if not is_finite(effective_duration) or effective_duration <= 0.0:
		return

	var now_usec: int = Time.get_ticks_usec()
	var dur_usec: int = int(round(effective_duration * 1_000_000.0))
	if dur_usec <= 0:
		return

	var target_usec: int = now_usec + dur_usec
	if now_usec >= _until_usec:
		var cur_engine_ts: float = Engine.time_scale if is_finite(Engine.time_scale) else 1.0
		if _until_usec == 0:
			_previous_time_scale = clampf(cur_engine_ts, 0.1, 2.0)
		else:
			Engine.time_scale = _previous_time_scale
		_chain_start_usec = now_usec
		_until_usec = target_usec
	else:
		target_usec = mini(target_usec, _chain_start_usec + maxi(MAX_CHAIN_USEC, dur_usec))
		if target_usec > _until_usec:
			_until_usec = target_usec

	var base_ts: float = Engine.time_scale if is_finite(Engine.time_scale) else 1.0
	Engine.time_scale = minf(base_ts, safe_time_scale)

	if _timer_running:
		return

	_timer_running = true
	_token += 1
	_run_freeze_timer(tree, _token)


static func _run_freeze_timer(tree: SceneTree, my_token: int) -> void:
	while _timer_running and my_token == _token and _until_usec > 0:
		if tree == null or not is_instance_valid(tree):
			break
		var remaining_usec: int = _until_usec - Time.get_ticks_usec()
		if remaining_usec <= 0:
			break
		var wait_s: float = maxf(0.001, float(remaining_usec) / 1_000_000.0)
		await tree.create_timer(wait_s, true, false, true).timeout
	if my_token == _token:
		_timer_running = false
		if _until_usec > 0:
			cancel()

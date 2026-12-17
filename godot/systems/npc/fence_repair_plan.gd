class_name FenceRepairPlan
extends RefCounted
## Pilihan Pak Darto untuk pagar utara yang patah. Murni logika (tanpa node) supaya mudah diuji.
## Tiap pilihan yang sah diberi skor sederhana; pilihan terbaik lalu DIPEGANG sampai selesai,
## ada perubahan nyata (paku datang), atau gagal jelas (penolong tak tersedia / macet).

enum Act { NONE, REPAIR, FETCH_BESI, ASK_HELPER, WAIT_HELPER }

## Kepercayaan Darto pada calon penolong (0..1). Tetap, bukan sistem reputasi.
const HELPER_TRUST: Dictionary = {"Lina": 0.75, "BuSari": 0.6}
## Hubungan Darto–Besi yang sudah ada sejak awal: renggang (gengsi soal cangkul lama).
const BESI_RELATION: float = 0.25
const MIN_TRUST: float = 0.5
## Skor "tetap menjalani rutinitas dulu". Pilihan lain harus mengalahkannya.
const ROUTINE_SCORE: float = 0.3
## Pilihan yang baru gagal dihukum selama ini (detik nyata) supaya tidak bolak-balik.
const FAIL_PENALTY_SECONDS: float = 40.0

var act: Act = Act.NONE
var helper_id: String = ""
var reason: String = ""
var switches: int = 0
var last_scores: Array[Dictionary] = []
var _penalty_until: Dictionary = {}


## 0..1: makin sore makin mendesak; hujan atau tanah masih basah menaikkannya.
static func urgency(hour: float, raining: bool, wetness: float) -> float:
	var day: float = clampf((hour - 6.0) / 12.0, 0.0, 1.0)
	var weather: float = 0.35 if raining else clampf(wetness, 0.0, 1.0) * 0.25
	return clampf(0.4 + 0.3 * day + weather, 0.0, 1.0)


## ctx: has_nails, hour, raining, wetness, now,
##      besi: {available, dist}, helpers: [{id, available, dist}], besi_relation (opsional)
func score_options(ctx: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var now: float = float(ctx.get("now", 0.0))
	var u: float = urgency(float(ctx.get("hour", 9.0)), bool(ctx.get("raining", false)), float(ctx.get("wetness", 0.0)))
	out.append({"act": Act.NONE, "who": "", "score": ROUTINE_SCORE, "why": "Belum mendesak; kerja ladang dulu."})
	if bool(ctx.get("has_nails", false)):
		out.append({"act": Act.REPAIR, "who": "", "score": 0.6 + u, "why": "Paku sudah ada. Langsung perbaiki pagar."})
		return _sorted(out)
	var helpers: Array = ctx.get("helpers", []) as Array
	var any_helper: bool = false
	for h: Variant in helpers:
		var d: Dictionary = h as Dictionary
		var hid: String = str(d.get("id", ""))
		var trust: float = float(HELPER_TRUST.get(hid, 0.0))
		if not bool(d.get("available", false)) or trust < MIN_TRUST or _penalized("helper:" + hid, now):
			continue
		any_helper = true
		var s: float = 0.55 * u + trust * 0.5 - float(d.get("dist", 0.0)) / 1500.0 - 0.1
		out.append({"act": Act.ASK_HELPER, "who": hid, "score": s, "why": "Gengsi ke bengkel. Minta tolong orang yang ia percaya."})
	var besi: Dictionary = ctx.get("besi", {}) as Dictionary
	if bool(besi.get("available", false)) and not _penalized("besi", now):
		var rel: float = float(ctx.get("besi_relation", BESI_RELATION))
		var s2: float = 0.9 * u + (rel - 0.5) * 0.8 - float(besi.get("dist", 0.0)) / 3000.0 + (0.0 if any_helper else 0.25)
		out.append({"act": Act.FETCH_BESI, "who": "PakBesi", "score": s2, "why": "Butuh paku. Menemui Pak Besi sendiri."})
	return _sorted(out)


## Pilih atau pertahankan rencana. Mengembalikan true bila rencana berganti.
## changed = ada perubahan nyata (paku datang, penolong/bengkel tak tersedia).
func decide(ctx: Dictionary, changed: bool = false) -> bool:
	last_scores = score_options(ctx)
	if act == Act.WAIT_HELPER and not changed:
		return false
	if act != Act.NONE and not changed and _still_valid(ctx):
		return false
	var best: Dictionary = last_scores[0]
	var new_act: Act = best["act"] as Act
	var new_who: String = str(best["who"])
	if new_act == act and new_who == helper_id:
		return false
	act = new_act
	helper_id = new_who
	reason = str(best["why"])
	if act != Act.NONE:
		switches += 1
	return true


func fail(now: float) -> void:
	if act == Act.ASK_HELPER or act == Act.WAIT_HELPER:
		_penalty_until["helper:" + helper_id] = now + FAIL_PENALTY_SECONDS
	elif act == Act.FETCH_BESI:
		_penalty_until["besi"] = now + FAIL_PENALTY_SECONDS
	act = Act.NONE
	helper_id = ""


func finish() -> void:
	act = Act.NONE
	helper_id = ""


func _still_valid(ctx: Dictionary) -> bool:
	match act:
		Act.REPAIR:
			return bool(ctx.get("has_nails", false))
		Act.FETCH_BESI:
			return not bool(ctx.get("has_nails", false)) and bool((ctx.get("besi", {}) as Dictionary).get("available", false))
		Act.ASK_HELPER:
			if bool(ctx.get("has_nails", false)):
				return false
			for h: Variant in ctx.get("helpers", []) as Array:
				if str((h as Dictionary).get("id", "")) == helper_id:
					return bool((h as Dictionary).get("available", false))
			return false
	return true


func _penalized(key: String, now: float) -> bool:
	return float(_penalty_until.get(key, -INF)) > now


static func _sorted(a: Array[Dictionary]) -> Array[Dictionary]:
	a.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["score"]) > float(y["score"]))
	return a

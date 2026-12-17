extends RefCounted
## Nilai reaksi tidak mengubah damage. Durasi terpisah dari animasi serang pemain.

static func profile(stage: int, critical: bool, heavy: bool, boss: bool) -> Dictionary:
	var index: int = clampi(stage, 0, 3)
	var duration: float = [0.22, 0.11, 0.17, 0.30][index]
	var impulse: float = [1.0, 0.42, 0.72, 1.12][index]
	var recoil: float = [2.0, 1.0, 2.0, 3.0][index]
	if critical:
		recoil += 1.0
	if boss:
		duration = minf(duration, 0.12)
		impulse *= 0.18
		recoil = minf(recoil, 1.0)
	elif heavy:
		duration = minf(duration, 0.18)
		impulse *= 0.40
		recoil = minf(recoil, 2.0)
	return {"duration": duration, "impulse": impulse, "recoil": recoil,
		"guard": 1.20 if boss else (0.70 if heavy else 0.08)}

static func can_interrupt(stage: int, heavy: bool, boss: bool, protected_attack: bool, punish: bool, guarded: bool) -> bool:
	if guarded:
		return false
	if boss:
		return stage >= 3 and (punish or not protected_attack)
	if heavy:
		return stage >= 3 or punish
	return true

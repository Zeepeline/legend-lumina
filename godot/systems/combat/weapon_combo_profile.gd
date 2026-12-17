extends RefCounted

const Motion = preload("res://assets/rig_3d_v2/v2_action_motion.gd")

static func clip(kind: String, stage: int) -> String:
	return "weapon_" + kind + ("_%d" % stage if stage > 1 else "")

static func time_before(kind: String, stage: int, frame: int) -> float:
	var result: float = 0.0
	for index: int in range(frame):
		result += Motion.frame_duration(clip(kind, stage), index)
	return result

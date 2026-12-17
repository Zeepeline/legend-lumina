extends SceneTree
## Regresi pukulan V2 (jab/cross/uppercut): kepalan harus maju ke depan, bukan ke
## belakang badan (bahu < 0 = maju), dan kedua telapak tetap menapak lantai.

const ActionMotion: GDScript = preload("res://assets/rig_3d_v2/v2_action_motion.gd")
const BAKE_TOOL: GDScript = preload("res://tools/bake_3d_to_2d_pixel_v2.gd")
const HAND_L: Vector3 = Vector3(-5.2, 12.15, 0.08)
const HAND_R: Vector3 = Vector3(5.2, 12.15, 0.08)
## [anim, tulang lengan bawah (3 = kiri, 5 = kanan), titik kepalan, frame impact]
const CASES: Array = [["jab", 3, HAND_L, 3], ["cross", 5, HAND_R, 3], ["uppercut", 5, HAND_R, 4]]

var _failures: Array[String] = []


func _initialize() -> void:
	var mesh_path: String = str(BAKE_TOOL.get_script_constant_map()["MESH_JSON_PATH"])
	if not FileAccess.file_exists(mesh_path):
		print("SKIP test_v2_punch_motion: mesh V2 tidak ada di %s" % mesh_path)
		quit(0)
		return
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(mesh_path)) as Dictionary
	var piv: Array[Vector3] = []
	for p: Array in data["pivots"] as Array:
		piv.append(Vector3(float(p[0]), float(p[1]), float(p[2])))
	var verts: Array = data["verts"] as Array
	for c: Array in CASES:
		_check(str(c[0]), int(c[1]), c[2] as Vector3, int(c[3]), piv, verts, mesh_path)
	for f: String in _failures:
		print_rich("[color=red]FAIL: %s[/color]" % f)
	if _failures.is_empty():
		print_rich("[color=green]PASS test_v2_punch_motion[/color]")
	quit(0 if _failures.is_empty() else 1)


func _check(anim: String, fore: int, hand: Vector3, impact: int, piv: Array[Vector3], verts: Array, mesh_path: String) -> void:
	var n: int = ActionMotion.frame_count(anim)
	if n != 8:
		_failures.append("%s harus 8 frame (gameplay bergantung pada indeks frame), dapat %d" % [anim, n])
		return
	for f: int in range(n):
		var w: Array[Transform3D] = ActionMotion.transforms(float(f) / float(n) * TAU, anim, piv, mesh_path)
		var fist: Vector3 = w[fore] * hand
		# +Z = depan. Kepalan pukulan tidak boleh berayun ke belakang badan.
		if fist.z < -0.5:
			_failures.append("%s f%d: kepalan di belakang badan (z=%.1f)" % [anim, f, fist.z])
		var foot_l: float = INF
		var foot_r: float = INF
		for row: Array in verts:
			var bone: int = int(row[3])
			if bone != 7 and bone != 9:
				continue
			var y: float = (w[bone] * Vector3(float(row[0]), float(row[1]), float(row[2]))).y
			if bone == 7:
				foot_l = minf(foot_l, y)
			else:
				foot_r = minf(foot_r, y)
		# Satu unit ~ 1.3 px; lebih dari 0.5 unit terbaca sebagai kaki terangkat/menendang.
		if maxf(foot_l, foot_r) > 0.5:
			_failures.append("%s f%d: kaki terangkat (L=%.2f R=%.2f)" % [anim, f, foot_l, foot_r])
		if f == impact:
			if anim == "uppercut":
				if fist.y < 26.0 or fist.z < 3.0:
					_failures.append("uppercut f%d: kepalan tidak naik ke depan dagu (%s)" % [f, str(fist)])
			elif fist.z < 10.0:
				_failures.append("%s f%d: pukulan tidak menjangkau ke depan (z=%.1f)" % [anim, f, fist.z])

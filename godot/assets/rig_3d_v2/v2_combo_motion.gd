extends RefCounted
## Koreografi jurus Rantai Jurus untuk rig V2, di-port dari eksperimen Arka V3
## (V3.1: gesit & akrobat, V3.2: pendekar dua tangan, V3.3: kilat, langit, naga, gema, meteor).
## Mesh & pivot V2 identik dengan V3, jadi transformasi tulang dipakai apa adanya.
## Gerak akar (maju / samping / tinggi) TIDAK dibake ke sprite: Player menerapkannya saat runtime
## lewat `root()` supaya tabrakan dunia tetap dihormati dan bayangan tetap di tanah.

const Arka35 = preload("res://assets/rig_3d_v2/arka_v35.gd")
const FRAME_TIME: float = 0.05
## Satuan 3D -> piksel layar (sama dengan CAM_SC bake V2).
const ROOT_PX: float = 1.14
const SOURCE: Dictionary = {
	"combo_gesit": "gesit", "combo_akrobat": "akrobat", "combo_pendekar": "dua", "combo_lumina": "lumina",
	"combo_kilat": "kilat", "combo_langit": "langit", "combo_naga": "naga",
	"combo_bangkit": "bangkit", "combo_gema": "gema", "combo_meteor": "meteor",
}
## Ritme satu serangan per tap diatur terpisah dari atlas lengkap di core/kombo.json.
const PALM: Vector3 = Vector3(5.18, 12.15, 0.08)
const SPACE: float = 3.85

static var _feet: Array[Vector3] = []
static var _bones: Array[int] = []


const RULES = preload("res://core/kombo.json")

static func ragam(anim: String) -> Dictionary:
	if not anim.begins_with("combo_ragam_"):
		return {}
	var key := anim.trim_prefix("combo_")
	var style := key.rsplit("_", true, 1)[0]
	var slot := int(key.right(1)) - 1
	if slot == 3:
		return RULES.data.pamungkas.get(key, {})
	if slot >= 0 and slot < 3 and RULES.data.dasar.has(style):
		return RULES.data.dasar[style][slot]
	return {}


static func has(anim: String) -> bool:
	if anim.begins_with("combo_ragam_"):
		return not ragam(anim).is_empty()
	return anim == "combo_alih" or SOURCE.has(anim) or _is_new_clip(anim)


static func _is_new_clip(anim: String) -> bool:
	return anim.begins_with("combo_") and Arka35.CLIPS.has(anim.trim_prefix("combo_"))


static func count(anim: String) -> int:
	if anim.begins_with("combo_ragam_"):
		return ragam(anim).pose.size()
	if _is_new_clip(anim):
		return Arka35.count(anim.trim_prefix("combo_"))
	# Atlas sambungan berasal langsung dari V3.4, di luar daftar bake V2.
	if anim == "combo_alih": return 48
	var src: String = str(SOURCE[anim])
	if V31_KEYS.has(src) or src == "dua":
		return 32
	return int(((V33_CLIPS[src] as Array).back() as Array)[0])


static func frame_duration(_anim: String, _frame: int) -> float:
	if _anim.begins_with("combo_ragam_"):
		var times: Array = ragam(_anim).waktu
		return (float(times[_frame + 1]) - float(times[_frame])) * 0.001
	if _anim == "combo_alih": return 0.045
	return 0.06 if _anim in ["combo_gesit", "combo_akrobat", "combo_lumina"] else FRAME_TIME


## Gerak akar pada frame (boleh pecahan): x = maju, y = ke samping, z = tinggi (satuan 3D).
static func root(anim: String, frame: float) -> Vector3:
	var src: String = anim.trim_prefix("combo_") if _is_new_clip(anim) else str(SOURCE.get(anim, ""))
	if src == "" or V31_KEYS.has(src):
		return Vector3.ZERO
	var n: int = count(anim)
	var f0: int = clampi(floori(frame), 0, n)
	var f1: int = clampi(f0 + 1, 0, n)
	var u: float = clampf(frame - float(f0), 0.0, 1.0)
	return _root_at(src, f0).lerp(_root_at(src, f1), u)


static func _root_at(src: String, f: int) -> Vector3:
	if Arka35.CLIPS.has(src):
		var key := Arka35.sample(src, f)
		return Vector3(key[16], key[17], key[18])
	if src == "dua":
		var p: Array[float] = _sample_v32(f)
		return Vector3(p[13], p[14], p[15])
	var q: Array[float] = _sample_v33(src, f)
	return Vector3(q[14], q[15], q[16])


static func transforms(t: float, anim: String, piv: Array[Vector3], mesh_path: String) -> Array[Transform3D]:
	if _is_new_clip(anim):
		return Arka35.transforms(t, anim.trim_prefix("combo_"), piv, mesh_path)
	var src: String = str(SOURCE[anim])
	var n: int = count(anim)
	var f: int = roundi(t * float(n) / TAU) % n
	_load_feet(mesh_path)
	var w: Array[Transform3D] = []
	if V31_KEYS.has(src):
		w = _body(_sample_v31(src, f), piv)
		_finish(w, piv)
	elif src == "dua":
		w = _transforms_v32(_sample_v32(f), piv)
		_finish(w, piv)
	else:
		var p: Array[float] = _sample_v33(src, f)
		w = _body(p, piv)
		for i: int in 10:
			w[i] = w[i].translated_local(-piv[i])
		# Putaran di ruang model, dengan panggul sebagai pusat salto.
		var rot: Basis = Basis(Vector3.UP, deg_to_rad(p[17])) * Basis(Vector3.RIGHT, deg_to_rad(p[18]))
		var spin: Transform3D = Transform3D(rot, piv[0] - rot * piv[0])
		for i: int in 10:
			w[i] = spin * w[i]
		var drop: float = _ground(w) * (1.0 - clampf(p[16] / 6.0, 0.0, 1.0))
		for i: int in 10:
			w[i].origin.y -= drop
		if src == "langit" and f in [26, 27, 28]:
			_plant(w, piv, 4)
		if src == "meteor" and f in [31, 32, 33, 34]:
			_plant(w, piv, 2)
			_plant(w, piv, 4)
	return w


static func _load_feet(mesh_path: String) -> void:
	if not _feet.is_empty():
		return
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(mesh_path)) as Dictionary
	for v_var: Variant in data["verts"] as Array:
		var v: Array = v_var as Array
		if float(v[1]) < 2.25 and int(v[3]) in [7, 9]:
			_feet.append(Vector3(float(v[0]), float(v[1]), float(v[2])))
			_bones.append(int(v[3]))


static func _ground(w: Array[Transform3D]) -> float:
	var ground: float = INF
	for i: int in _feet.size():
		ground = minf(ground, (w[_bones[i]] * _feet[i]).y)
	return ground


## Lepas offset pivot lalu turunkan kaki ke lantai.
static func _finish(w: Array[Transform3D], piv: Array[Vector3]) -> void:
	for i: int in 10:
		w[i] = w[i].translated_local(-piv[i])
	var ground: float = _ground(w)
	for i: int in 10:
		w[i].origin.y -= ground


## Tubuh bersama V3.1/V3.3: p[1..13] = condong, pilin, paha L/R, lutut L/R, lengan L/R, bukaan L/R, siku L/R, miring.
static func _body(p: Array[float], piv: Array[Vector3]) -> Array[Transform3D]:
	var w: Array[Transform3D] = []
	w.resize(10)
	var chest: Basis = Basis(Vector3.FORWARD, p[13]) * Basis(Vector3.UP, p[2]) * Basis(Vector3.RIGHT, p[1])
	w[0] = Transform3D(chest, piv[0])
	# Leher menyeimbangkan kemiringan dan menjaga pandangan saat bahu memuntir.
	var head: Basis = Basis(Vector3.FORWARD, p[13] * 0.33) * Basis(Vector3.UP, p[2] * 0.23) * Basis(Vector3.RIGHT, p[1] * 0.27)
	w[1] = Transform3D(head, w[0] * (piv[1] - piv[0]))
	for side: int in 2:
		var arm: int = 2 + side * 2
		var leg: int = 6 + side * 2
		w[arm] = w[0] * Transform3D(Basis(Vector3.FORWARD, p[9 + side]) * Basis(Vector3.RIGHT, p[7 + side]), piv[arm] - piv[0])
		w[arm + 1] = w[arm] * Transform3D(Basis(Vector3.RIGHT, p[11 + side]), piv[arm + 1] - piv[arm])
		var hip: Transform3D = Transform3D(Basis(Vector3.UP, -p[2] * 0.18), piv[0])
		w[leg] = hip * Transform3D(Basis(Vector3.RIGHT, p[3 + side]), piv[leg] - piv[0])
		w[leg + 1] = w[leg] * Transform3D(Basis(Vector3.RIGHT, p[5 + side]), piv[leg + 1] - piv[leg])
	return w


static func _sample_keys(keys: Array, f: int) -> Array[float]:
	var p: Array[float] = [float(f)]
	for k: int in range(1, keys.size()):
		var a: Array = keys[k - 1] as Array
		var b: Array = keys[k] as Array
		if f > int(b[0]):
			continue
		var u: float = float(f - int(a[0])) / float(int(b[0]) - int(a[0]))
		for j: int in range(1, a.size()):
			p.append(lerpf(float(a[j]), float(b[j]), u))
		break
	return p


static func _sample_v31(src: String, f: int) -> Array[float]:
	return _sample_keys(V31_KEYS[src] as Array, f)


static func _sample_v32(f: int) -> Array[float]:
	return _sample_keys(V32_KEYS, f)


static func _sample_v33(src: String, f: int) -> Array[float]:
	var keys: Array = V33_CLIPS[src] as Array
	var p: Array[float] = [float(f)]
	for k: int in range(1, keys.size()):
		var a: Array = keys[k - 1] as Array
		var b: Array = keys[k] as Array
		if f > int(b[0]):
			continue
		var u: float = float(f - int(a[0])) / float(int(b[0]) - int(a[0]))
		var pa: Array = V33_POSE[str(a[1])] as Array
		var pb: Array = V33_POSE[str(b[1])] as Array
		for j: int in 13:
			p.append(lerpf(float(pa[j]), float(pb[j]), u))
		for j: int in range(2, 7):
			p.append(lerpf(float(a[j]), float(b[j]), u))
		break
	return p


## Tangan V3.3 menapak lantai (tumpuan salto / pendaratan meteor) dengan IK dua ruas.
static func _plant(w: Array[Transform3D], piv: Array[Vector3], i: int) -> void:
	var sign_x: float = 1.0 if i == 4 else -1.0
	var hand: Vector3 = Vector3(sign_x * PALM.x, PALM.y, PALM.z)
	var shoulder: Vector3 = w[i] * piv[i]
	var upper: Vector3 = piv[i + 1] - piv[i]
	var lower: Vector3 = hand - piv[i + 1]
	var target: Vector3 = Vector3(shoulder.x + sign_x * 0.7, 1.4, shoulder.z + 2.2)
	var reach: Vector3 = (target - shoulder).limit_length(upper.length() + lower.length() - 0.05)
	var d: float = reach.length()
	var axis: Vector3 = reach / d
	var along: float = (d * d + upper.length_squared() - lower.length_squared()) / (2.0 * d)
	var bend: Vector3 = Vector3(sign_x, -0.2, -1.0).slide(axis).normalized()
	var elbow: Vector3 = axis * along + bend * sqrt(maxf(0.0, upper.length_squared() - along * along))
	w[i] = Transform3D(Basis(Quaternion(upper.normalized(), elbow.normalized())), shoulder).translated_local(-piv[i])
	w[i + 1] = Transform3D(Basis(Quaternion(lower.normalized(), (reach - elbow).normalized())), shoulder + elbow).translated_local(-piv[i + 1])


## V3.2 Pendekar dua tangan: kedua telapak mengikuti satu lintasan dengan jarak antartangan tetap.
static func _transforms_v32(p: Array[float], piv: Array[Vector3]) -> Array[Transform3D]:
	var w: Array[Transform3D] = []
	w.resize(10)
	var chest: Basis = Basis(Vector3.FORWARD, p[7]) * Basis(Vector3.UP, p[2]) * Basis(Vector3.RIGHT, p[1])
	w[0] = Transform3D(chest, piv[0])
	var head: Basis = Basis(Vector3.FORWARD, p[7] * 0.34) * Basis(Vector3.UP, p[2] * 0.24) * Basis(Vector3.RIGHT, p[1] * 0.29)
	w[1] = Transform3D(head, w[0] * (piv[1] - piv[0]))
	_two_hand_arms(w, piv, p)
	for side: int in 2:
		var leg: int = 6 + side * 2
		var hip: Transform3D = Transform3D(Basis(Vector3.UP, -p[2] * 0.18), piv[0])
		w[leg] = hip * Transform3D(Basis(Vector3.RIGHT, p[3 + side]), piv[leg] - piv[0])
		w[leg + 1] = w[leg] * Transform3D(Basis(Vector3.RIGHT, p[5 + side]), piv[leg + 1] - piv[leg])
	return w


static func _palm(side: int) -> Vector3:
	return Vector3(-PALM.x, PALM.y, PALM.z) if side == 0 else PALM


static func _align(v: Vector3, to: Vector3) -> Basis:
	return Basis(Quaternion(v.normalized(), to.normalized()))


static func _two_hand_arms(w: Array[Transform3D], piv: Array[Vector3], p: Array[float]) -> void:
	var middle: Vector3 = w[0] * ((piv[2] + piv[4]) * 0.5 - piv[0])
	var center: Vector3 = middle + Vector3(p[8], p[9], p[10])
	var angle: float = deg_to_rad(p[11])
	var half_span: Vector3 = Vector3(p[12], cos(angle), sin(angle)).normalized() * (SPACE * 0.5)
	# Dekatkan kedua target bersama agar panjang ruas dan jarak antartangan tetap.
	for _pass: int in 5:
		for side: int in 2:
			var i: int = 2 + 2 * side
			var shoulder: Vector3 = w[0] * (piv[i] - piv[0])
			var reach: float = piv[i].distance_to(piv[i + 1]) + piv[i + 1].distance_to(_palm(side)) - 0.14
			var delta: Vector3 = center + half_span * float(side * 2 - 1) - shoulder
			center += delta.limit_length(reach) - delta
	for side: int in 2:
		var i: int = 2 + 2 * side
		var s: float = float(2 * side - 1)
		var shoulder: Vector3 = w[0] * (piv[i] - piv[0])
		var goal: Vector3 = center + half_span * s
		var axis_arm: Vector3 = (goal - shoulder).normalized()
		var d: float = shoulder.distance_to(goal)
		var upper: Vector3 = piv[i + 1] - piv[i]
		var lower: Vector3 = _palm(side) - piv[i + 1]
		var along: float = (upper.length_squared() - lower.length_squared() + d * d) / (2.0 * d)
		var pole: Vector3 = Vector3(s * 1.25, -1.0, -0.45).slide(axis_arm).normalized()
		var elbow: Vector3 = shoulder + axis_arm * along + pole * sqrt(maxf(0.0, upper.length_squared() - along * along))
		w[i] = Transform3D(_align(upper, elbow - shoulder), shoulder)
		w[i + 1] = Transform3D(_align(lower, goal - elbow), elbow)


# --- DATA KOREOGRAFI (disalin apa adanya dari eksperimen/arka_v31, v32, v33 gerak.gd) ---
const V31_KEYS: Dictionary = {
"gesit":[
 [0,.12,.15,-.47,.04,.64,.36,-.48,-.36,.27,-.25,-1.96,-2.12,0],
 [2,.33,-.22,-.89,-.38,1.36,1.14,-.27,-.61,.35,-.16,-2.18,-1.86,.14],
 [4,.41,.03,-1.0,.48,.92,.53,-.93,.25,.12,-.32,-1.25,-1.85,.02],
 [5,.22,.54,-.78,.38,.74,.28,-1.76,-.2,-.36,-.2,-.1,-2.01,-.06],
 [6,.16,.49,-.73,.26,.78,.33,-1.64,-.33,-.3,-.22,-.29,-2.12,-.04],
 [8,.1,.32,-.54,.15,.6,.3,-.52,-.02,.26,-.33,-1.86,-2.12,.1],
 [9,.21,-.1,-.46,-.52,.47,1.24,-.52,-.88,.3,-.12,-1.88,-1.4,.05],
 [10,.23,-.64,.29,-.72,.21,.7,-.2,-1.75,.27,.49,-2.07,-.1,.02],
 [11,.19,-.54,.29,-.72,.21,.7,-.25,-1.71,.27,.4,-2.07,-.19,.02],
 [13,.36,-.18,-.23,-.94,1.18,1.4,-.5,-.31,.15,-.14,-2.25,-1.87,-.39],
 [15,.55,.33,-.91,-.55,1.48,1.43,-.75,.46,.08,-.46,-1.91,-1.16,-.32],
 [17,.31,.23,-.53,-.44,.9,1.3,-.69,-.19,.12,-.37,-1.85,-1.54,-.07],
 [18,-.09,-.49,-.34,.3,.24,.28,-.34,-1.67,.35,-.17,-1.95,-1.19,.16],
 [19,-.16,-.57,-.43,.38,.32,.29,-.31,-1.89,.29,-.09,-1.98,-1.03,.13],
 [21,.09,-.22,-.65,.26,.84,.31,-.31,-.92,.21,-.28,-2.1,-1.62,.01],
 [23,.31,.12,-.87,-.17,1.22,.88,-.21,-.61,.35,-.26,-2.05,-1.62,.09],
 [25,-.13,.22,-.85,.31,.35,.11,-.82,-.57,.51,-.36,-1.41,-1.51,.03],
 [27,.02,.18,-.67,.04,.77,.54,-.4,-.34,.27,-.24,-2.07,-2.2,-.12],
 [29,.19,.13,-.51,.02,.72,.44,-.47,-.34,.24,-.22,-2.07,-2.1,-.04],
 [32,.12,.15,-.47,.04,.64,.36,-.48,-.36,.27,-.25,-1.96,-2.12,0]],
"akrobat":[
 [0,.13,.23,-.32,.16,.48,.28,-.73,-.31,.33,-.42,-1.02,-1.51,0],
 [2,.48,.01,-.94,.43,.8,.6,.93,-1.33,.28,-.15,-.54,-.94,.05],
 [4,.68,-.39,-1.21,-.64,1.78,1.56,.97,1.24,.64,-.71,-.38,-.33,.12],
 [5,.44,-.53,-1.01,-.42,1.54,1.36,.52,.65,.78,-.92,-.57,-.47,.12],
 [6,-.04,.15,-1.39,.39,1.54,.51,-1.75,-1.35,.58,-.43,-.73,-.86,-.12],
 [8,-.19,.41,-1.77,-.57,1.86,1.32,-1.31,-1.56,1.09,-.98,-1.14,-.78,-.31],
 [10,-.22,.18,-1.31,-1.78,1.86,1.8,-.49,-.34,.62,-.56,-2.04,-1.87,-.36],
 [12,-.51,-.41,-.26,-1.89,1.36,.52,.54,-.64,1.26,-.74,-.52,-1.25,-.29],
 [13,-.65,-.53,.34,-1.88,1.2,.06,.45,-.36,1.38,-.78,-.45,-1.71,-.24],
 [14,-.52,-.47,.51,-1.66,.8,.08,.44,-.41,1.23,-.62,-.6,-1.62,-.22],
 [16,-.23,.12,.13,-1.67,.4,1.32,-.77,-.45,.85,-.91,-.77,-.56,.18],
 [18,.31,.51,-.24,-.65,.45,.76,-.57,.42,.56,-1.2,-.7,-.46,.17],
 [19,.74,.32,-1.25,-.46,2.07,1.26,-.55,1.31,.47,-.78,-.37,-.33,.34],
 [21,.58,.07,-1.17,-.55,1.88,1.45,-.44,.94,.42,-.69,-.42,-.45,.22],
 [23,.21,-.35,-.69,-.14,.83,.68,-1.27,-.5,.35,-.55,-.77,-1.71,.04],
 [25,-.19,-.26,-1.09,.25,1.52,.16,-1.31,-1.04,.34,-.64,-.77,-.75,-.12],
 [27,-.08,.3,-.63,-.18,.45,1.01,-.98,-.51,.67,-.75,-1.03,-1.21,-.06],
 [29,.34,.28,-.83,-.33,1.16,.91,-.64,-.25,.48,-.39,-1.2,-1.52,.06],
 [32,.13,.23,-.32,.16,.48,.28,-.73,-.31,.33,-.42,-1.02,-1.51,0]],
"lumina":[
 [0,.03,.06,-.27,.15,.31,.2,-.22,-.83,.31,-.16,-.73,-.82,0],
 [3,.15,.4,-.45,.09,.68,.43,-1.01,-.29,.22,-.38,-.72,-1.37,.02],
 [5,.29,.67,-.69,-.22,.94,.73,-1.39,.67,.32,-.9,-.31,-1.07,.07],
 [7,.38,.68,-.88,-.35,1.26,1.07,-1.38,.71,.31,-1.11,-.27,-1.08,.13],
 [9,.48,.28,-1.11,.54,1.23,.44,-.88,-.25,.41,-.63,-.89,-.92,.04],
 [10,.25,-.55,-.96,.54,1.21,.3,.9,-1.67,.46,.39,-.54,-.13,-.15],
 [11,.28,-.64,-.98,.43,1.22,.28,.89,-1.45,.47,.5,-.55,-.1,-.2],
 [13,.3,-.62,-.82,.24,1.02,.33,.32,-.89,.42,.4,-.54,-.39,-.07],
 [15,.15,-.36,-.72,-.36,1.14,1.29,-.47,-.61,.24,.14,-.8,-.82,.07],
 [16,.08,-.1,-.67,-.39,1.01,1.19,-.81,-.89,.18,-.04,-.84,-.65,.1],
 [17,-.16,.21,-.29,.26,.29,.22,.46,-2.24,.67,-.42,-.66,-.29,.08],
 [18,-.19,.35,-.24,.29,.23,.19,.53,-2.37,.81,-.49,-.52,-.29,.09],
 [20,-.02,.21,-.4,.12,.63,.43,.38,-2.06,.82,-.64,-.43,-.53,.06],
 [22,.07,-.05,-.47,-.16,.68,.95,-.53,-1.27,.38,-.61,-1.01,-.67,.01],
 [24,.27,-.3,-.8,-.31,1.21,1.24,-.84,-.87,.39,-.31,-.95,-.71,-.06],
 [26,-.12,.02,-.65,.24,.28,.27,-.87,-.94,.41,-.34,-.74,-.59,.08],
 [29,.12,.12,-.54,-.04,.82,.62,-.32,-.73,.43,-.16,-.72,-.87,-.04],
 [32,.03,.06,-.27,.15,.31,.2,-.22,-.83,.31,-.16,-.73,-.82,0]]}

const V32_KEYS: Array = [
 [0,.12,.16,-.59,.12,.78,.38,.03, 1,-4,7,42,.36,-12,0,0],
 [2,.28,.36,-.87,.14,1.17,.51,.08, 2,-3,6,21,.49,-13,0,0],
 [4,.22,.39,-.89,-.32,1.4,1.14,.13, 2,1,8,4,.36,-15,1,0],
 [6,.04,.33,-.94,-.44,1.58,1.37,.15, 2,5,8,-19,.24,-15,2,0],
 [7,.01,.31,-.92,-.48,1.56,1.4,.14, 2,6,8,-26,.24,-15,2,0],
 [8,.03,.30,-1.03,-.37,1.47,1.23,.12, 2,6,8,-24,.24,-14,2,0],
 [9,.20,.19,-1.22,.39,1.32,.42,.04, 1,4,8,18,.30,-6,1,1],
 [10,.47,-.26,-1.08,.69,1.22,.15,-.14, -1,-1,9,88,-.18,5,-1,0],
 [11,.56,-.43,-1.14,.73,1.42,.21,-.22, -3,-5,7,125,-.45,8,-2,0],
 [12,.54,-.48,-1.18,.62,1.54,.25,-.24, -4,-5,6,122,-.48,9,-2,0],
 [14,.44,-.51,-1.1,.34,1.47,.47,-.17, -4,-5,5,126,-.51,9,-2,0],
 [16,.31,-.54,-.97,-.5,1.45,1.34,-.17, -4,-6,5,130,-.61,5,-3,0],
 [17,.38,-.48,-.92,-.69,1.58,1.52,-.19, -4,-5,6,120,-.52,4,-3,0],
 [18,.09,.03,-.29,-1.12,.54,1.43,-.02, 0,1,9,38,.21,9,0,5],
 [19,-.13,.21,.19,-1.42,.45,1.58,.16, 2,5,8,4,.36,11,1,8],
 [20,-.16,.28,.27,-1.28,.51,1.48,.21, 2,6,8,-23,.28,12,2,8],
 [21,-.12,.24,.16,-.91,.49,1.29,.16, 2,6,8,-19,.26,12,2,5],
 [22,.03,.28,-.09,-.73,.49,.99,.05, 2,2,8,5,.42,12,2,1],
 [23,.43,.16,-.57,-1.06,1.41,1.49,-.1, 1,-4,7,56,.33,12,2,0],
 [24,.41,.13,-.61,-1.11,1.46,1.52,-.08, 1,-5,7,68,.32,11,2,0],
 [25,.19,.08,-.52,-.84,1.14,1.21,-.05, 1,-4,7,62,.32,8,1,0],
 [27,-.14,.01,-.73,.16,.41,.41,0, 0,-3,8,57,.28,-5,0,4],
 [29,.28,.17,-.93,.04,1.18,.67,.03, 1,-5,7,51,.32,-12,0,0],
 [32,.12,.16,-.59,.12,.78,.38,.03, 1,-4,7,42,.36,-12,0,0]]

const V33_POSE: Dictionary = {
"siap":[.12,.14,-.55,.03,.78,.32,-.62,-.42,.28,-.28,-1.36,-1.68,0],
"rendah":[.62,-.29,-1.26,-.56,1.82,1.44,.97,1.24,.64,-.71,-.38,-.33,.12],
"tarik":[.42,.61,-1.09,.14,1.45,.54,-1.17,.38,.15,-.67,-.83,-1.68,.22],
"kilat":[.97,-.37,-1.36,.72,1.62,.15,1.18,-.81,.33,-.29,-.23,-1.78,-.23],
"silang":[.75,.57,.66,-1.34,.17,1.68,-.95,1.13,.27,-.38,-1.72,-.32,.32],
"rem":[.51,-.46,-1.29,.52,1.56,.22,.91,-1.41,.85,-.21,-.57,-.31,-.35],
"buka":[.01,-.26,-.75,.12,1.14,.21,-.11,.24,1.42,-1.32,-.27,-.25,-.17],
"undur":[-.22,.06,-.92,.18,.71,.45,-1.1,-.79,.47,-.66,-.72,-1.14,.06],
"tolak":[-.12,.11,-1.51,.25,1.55,.33,-2.32,-1.7,.68,-.68,-.51,-.55,-.17],
"sayap":[-.28,-.18,-1.36,.37,1.58,.53,-.34,.17,1.42,-1.71,-.34,-.19,-.41],
"putar":[-.35,.31,-.02,-1.86,1.52,.18,.09,-.56,1.43,-.75,-.43,-1.63,-.33],
"lipat":[.63,-.08,-1.95,-1.81,2.14,2.05,-1.05,-.96,.26,-.23,-1.22,-1.37,0],
"ulur":[.21,.21,.33,-1.32,.16,1.34,-1.79,-.4,.61,-1.43,-.39,-.34,.28],
"tumpu":[.98,.24,-1.42,.25,2.24,1.12,1.34,-.93,1.15,-.24,-.37,-.28,.53],
"pertama":[.27,.62,-.86,.39,1,.22,-1.81,-.11,-.23,-.38,-.11,-2.12,.05],
"kedua":[.32,-.66,.28,-.86,.28,.84,-.13,-1.85,.31,.19,-2.12,-.08,-.15],
"elak":[.71,.41,-1.09,-.85,1.91,1.72,-.82,.31,.08,-.41,-1.81,-1.27,.41],
"naik":[-.21,-.58,-.55,.34,.31,.22,-.46,-2.58,.41,-.21,-1.85,-.31,.24],
"puncak":[-.23,-.48,-1.59,.13,1.34,.41,.67,-2.86,.93,-.35,-.86,-.23,.23],
"rentang":[.03,.12,-.43,.19,.85,.7,-.33,-.31,1.85,-1.85,-.28,-.32,0],
"pusat":[.56,.02,-.97,-.78,1.47,1.39,-.96,-.98,-.49,.49,-1.59,-1.61,0],
"terbang":[-.19,.04,-.63,-.18,.96,.44,.16,.19,.98,-.98,-.21,-.29,.04],
"atas":[-.23,.13,-.53,-1.23,.83,1.51,-2.85,-2.9,.42,-.44,-.35,-.31,.12],
"jatuh":[.64,-.21,-1.33,.39,1.37,.26,-1.28,-1.67,.16,-.23,-.34,-.19,.14],
"tanah":[1.04,.08,-1.07,-1.25,2.14,2.32,-.89,-.97,.26,-.25,-.31,-.22,.04],
"sinar":[-.28,-.06,-.31,-.43,.54,.75,-.32,-.38,2.34,-2.34,-.25,-.26,.06]
}

const V33_CLIPS: Dictionary = {
"bangkit":[
 [0,"siap",0,0,0,0,0],[5,"elak",-2,0,0,-13,0],[9,"pusat",-2,0,0,0,0],
 [13,"terbang",-2,0,6,0,0],[18,"sinar",-2,0,13,0,0],[22,"rentang",-2,0,15,0,0],
 [25,"sayap",-2,0,16,44,0],[28,"putar",0,0,18,164,-12],[30,"lipat",1,0,19,258,-90],
 [32,"lipat",2,0,20,346,-180],[34,"lipat",2,0,20,413,-288],[36,"ulur",3,0,18,532,-360],
 [38,"pusat",4,0,17,670,-360],[40,"pusat",4,0,16,720,-360],[42,"sinar",4,0,19,720,-360],
 [45,"sinar",4,0,18,720,-360],[49,"terbang",3,0,13,720,-360],[53,"terbang",1,0,5,720,-360],
 [56,"rendah",0,0,0,720,-360],[60,"siap",0,0,0,720,-360]],
"kilat":[
 [0,"siap",0,0,0,0,0],[2,"tarik",-5,0,0,0,0],[3,"rendah",-8,0,0,0,0],
 [5,"kilat",13,10,1,29,0],[6,"rem",17,11,0,44,0],[7,"elak",16,10,0,80,0],
 [9,"silang",-12,0,2,180,0],[10,"rem",-17,-4,0,208,0],[11,"rendah",-17,-6,0,250,0],
 [13,"kilat",6,-12,1,335,0],[14,"kedua",16,-10,0,360,0],[16,"rem",17,-9,0,360,0],
 [18,"buka",14,-6,0,360,0],[20,"undur",6,-3,4,360,0],[22,"tarik",0,0,0,360,0],[24,"siap",0,0,0,360,0]],
"langit":[
 [0,"siap",0,0,0,0,0],[3,"buka",-4,1,0,-28,0],[6,"rendah",-9,1,0,-40,0],
 [8,"tolak",-7,0,9,0,0],[10,"sayap",-5,0,17,68,0],[13,"putar",0,1,23,203,0],
 [15,"sayap",3,1,25,301,0],[16,"ulur",4,1,25,348,9],[18,"lipat",6,1,24,360,70],
 [20,"lipat",8,1,22,360,178],[22,"lipat",10,1,17,360,276],[24,"ulur",12,1,9,360,342],
 [26,"tumpu",14,1,0,360,360],[28,"tumpu",14,1,0,360,360],[30,"buka",12,0,0,360,360],
 [33,"undur",4,0,4,360,360],[35,"tarik",0,0,0,360,360],[36,"siap",0,0,0,360,360]],
"naga":[
 [0,"siap",0,0,0,0,0],[4,"tarik",-8,2,0,-13,0],[7,"pertama",-2,1,0,0,0],
 [9,"siap",-1,1,0,0,0],[11,"kedua",3,-2,0,8,0],[13,"elak",1,-5,0,0,0],
 [15,"pertama",5,-2,0,0,0],[16,"tarik",4,0,0,0,0],[18,"kedua",8,0,0,0,0],
 [20,"buka",7,1,0,-53,0],[22,"putar",6,1,6,-193,0],[24,"putar",9,0,5,-347,0],
 [26,"rendah",7,0,0,-360,0],[28,"pusat",6,0,0,-360,0],[30,"naik",9,0,5,-360,0],
 [32,"puncak",10,0,10,-360,0],[34,"puncak",11,0,9,-360,0],[37,"rem",12,0,0,-360,0],
 [39,"buka",10,0,0,-360,0],[41,"undur",5,0,3,-360,0],[44,"siap",0,0,0,-360,0]],
"gema":[
 [0,"siap",0,0,0,0,0],[4,"pusat",-3,0,0,0,0],[7,"rentang",-3,0,0,0,0],
 [10,"tarik",-6,0,0,26,0],[12,"pertama",0,0,0,0,0],[14,"elak",1,0,0,-26,0],
 [16,"silang",2,0,1,-72,0],[18,"sayap",3,0,6,-164,0],[20,"putar",4,0,8,-270,0],
 [22,"putar",5,0,4,-360,0],[24,"rendah",5,0,0,-360,0],[26,"naik",6,0,0,-360,0],
 [28,"buka",6,0,0,-360,0],[31,"pusat",2,0,0,-360,0],[33,"rentang",1,0,3,-360,0],
 [35,"rentang",1,0,2,-360,0],[37,"tarik",0,0,0,-360,0],[40,"siap",0,0,0,-360,0]],
"meteor":[
 [0,"siap",0,0,0,0,0],[4,"buka",-3,0,0,-18,0],[8,"rendah",-5,0,0,-25,0],
 [10,"tolak",-4,0,10,-12,0],[13,"atas",-3,0,20,0,0],[16,"terbang",-2,0,25,42,0],
 [19,"pusat",0,0,27,105,0],[22,"lipat",1,0,27,217,0],[25,"atas",2,0,27,330,0],
 [27,"atas",3,0,26,360,0],[29,"jatuh",6,0,19,360,0],[31,"tanah",10,0,0,360,0],
 [34,"tanah",10,0,0,360,0],[37,"tumpu",10,0,0,360,0],[40,"buka",9,0,0,360,0],
 [43,"undur",5,0,4,360,0],[46,"tarik",0,0,0,360,0],[48,"siap",0,0,0,360,0]]
}

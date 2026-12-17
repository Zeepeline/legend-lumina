extends RefCounted
## Bagian bersama seluruh tool bake V2 (badan, layer busana, anchor senjata), supaya pose dan
## bentuk tangan/kaki selalu sama persis di ketiganya:
## - loco_transforms(): pose idle/walk/run. Pose aksi ada di v2_action_motion.gd.
## - enlarge_extremities(): "cheat scale" C2, kepalan & telapak diperbesar agar terbaca di pixel art.
## - hand_part(): wajah poligon kepalan dapat part sendiri agar bisa diberi garis tepi.

const HAND_SCALE: float = 1.4
const FOOT_SCALE: float = 1.15
## Part wajah kepalan = part lengan (2 kiri / 3 kanan) + 5.
const HAND_PART_OFFSET: int = 5
const HAND_BONES: Array[int] = [3, 5]
const FOOT_BONES: Array[int] = [7, 9]


## V2_NO_CHEAT=1 mematikan C2 (hanya untuk uji regresi terhadap bentuk asli).
static func cheat_enabled() -> bool:
	return OS.get_environment("V2_NO_CHEAT") != "1"


## Salinan verteks bind pose dengan kepalan & telapak diperbesar. Rig dan pose tidak berubah;
## bobot memudar ke pergelangan/betis sehingga tidak ada sambungan patah.
static func enlarge_extremities(verts: Array[Vector3], bones: PackedInt32Array) -> Array[Vector3]:
	var out: Array[Vector3] = verts.duplicate()
	if not cheat_enabled():
		return out
	var center: Dictionary = {}
	for b: int in HAND_BONES:
		center[b] = _centroid(verts, bones, b, 13.2)
	for b: int in FOOT_BONES:
		var c: Vector3 = _centroid(verts, bones, b, 2.4)
		center[b] = Vector3(c.x, 0.0, c.z) # skala dari lantai agar telapak tetap menapak
	for i: int in range(verts.size()):
		var p: Vector3 = verts[i]
		if bones[i] in [2, 3, 4, 5]:
			var arm_weight: float = smoothstep(13.2, 14.6, p.y)
			var shoulder: float = smoothstep(19.0, 23.0, p.y)
			p.z *= 1.0 + arm_weight * lerpf(0.18, 0.12, shoulder)
			p.x += signf(p.x) * arm_weight * lerpf(0.15, 0.32, shoulder)
			out[i] = p
		elif bones[i] == 0:
			p.z *= 1.0 + 0.05 * smoothstep(16.0, 22.0, p.y) * (1.0 - smoothstep(24.0, 27.0, p.y))
			out[i] = p
		var k: float = 1.0
		if HAND_BONES.has(bones[i]):
			k = lerpf(1.0, HAND_SCALE, clampf((14.6 - p.y) / 1.6, 0.0, 1.0))
		elif FOOT_BONES.has(bones[i]):
			k = lerpf(1.0, FOOT_SCALE, clampf((3.4 - p.y) / 1.4, 0.0, 1.0))
		else:
			continue
		var origin: Vector3 = center[bones[i]]
		out[i] = origin + (p - origin) * k
	return out


## Part untuk satu wajah: lengan (2/3) menjadi kepalan (7/8) bila semua verteksnya di bawah pergelangan.
## `verts` harus bind pose asli (sebelum diperbesar).
static func hand_part(part: int, face: PackedInt32Array, verts: Array[Vector3], bones: PackedInt32Array) -> int:
	if not cheat_enabled() or (part != 2 and part != 3):
		return part
	for vi: int in face:
		if not HAND_BONES.has(bones[vi]) or verts[vi].y > 13.4:
			return part
	return part + HAND_PART_OFFSET


static func _centroid(verts: Array[Vector3], bones: PackedInt32Array, bone: int, max_y: float) -> Vector3:
	var acc: Vector3 = Vector3.ZERO
	var n: int = 0
	for i: int in range(verts.size()):
		if bones[i] == bone and verts[i].y < max_y:
			acc += verts[i]
			n += 1
	return acc / float(maxi(n, 1))


static func loco_transforms(t: float, anim: String, piv: Array[Vector3]) -> Array[Transform3D]:
	var bob_y: float = 0.0
	var root_pitch: float = 0.0
	var torso_pitch: float = 0.0
	var torso_twist: float = 0.0
	var head_pitch: float = 0.0
	var arm_lx: float = 0.0; var arm_rx: float = 0.0
	var arm_lz: float = 0.0; var arm_rz: float = 0.0
	var elb_lx: float = -0.06; var elb_rx: float = -0.06
	var leg_lx: float = 0.0; var leg_rx: float = 0.0
	var knee_lx: float = 0.0; var knee_rx: float = 0.0

	if anim == "idle":
		var s: float = sin(t)
		var c: float = cos(t)
		bob_y = s * 0.28
		leg_lx = -0.12
		leg_rx = 0.12
		torso_pitch = 0.012 * s
		head_pitch = -torso_pitch
		arm_lx = 0.025 * s; arm_rx = 0.025 * s
		arm_lz = 0.06; arm_rz = -0.06
		elb_lx = -0.08 - 0.02 * c
		elb_rx = -0.08 - 0.02 * c
	elif anim == "walk":
		var s: float = sin(t)
		var c: float = cos(t)
		var a: float = cos(t - PI * 0.25)
		bob_y = -0.55 - 0.42 * cos(2.0 * t)
		torso_pitch = 0.055
		torso_twist = 0.055 * a
		head_pitch = -0.055
		leg_lx = -s * 0.56
		leg_rx =  s * 0.56
		knee_lx = maxf(0.0,  c) * 0.62
		knee_rx = maxf(0.0, -c) * 0.62
		arm_lx =  0.42 * a
		arm_rx = -0.42 * a
		arm_lz =  0.08; arm_rz = -0.08
		elb_lx = -0.12 - 0.10 * maxf(0.0, -arm_lx / 0.42)
		elb_rx = -0.12 - 0.10 * maxf(0.0, -arm_rx / 0.42)
	elif anim == "run":
		var s: float = sin(t)
		var c: float = cos(t)
		var a: float = cos(t - PI * 0.25)
		bob_y = -0.50 - 1.10 * cos(2.0 * t + PI * 0.25)
		# Condong ringan dari pinggul, dengan pandangan tetap ke depan.
		torso_pitch = deg_to_rad(10.0)
		torso_twist = 0.24 * a
		head_pitch = deg_to_rad(1.0) - torso_pitch
		leg_lx = -s * 1.02
		leg_rx =  s * 1.02
		knee_lx = maxf(0.0,  c) * 1.20
		knee_rx = maxf(0.0, -c) * 1.20
		# Sudut ayun terhadap vertikal agar kepalan tetap di bawah dagu
		# ketika badan lebih tegak. Pangkal lengan mengikuti bahu.
		var arm_rest: float = deg_to_rad(25.0) - torso_pitch
		arm_lx = arm_rest + 0.81 * a
		arm_rx = arm_rest - 0.81 * a
		elb_lx = -1.20 + 0.24 * maxf(0.0, -a)
		elb_rx = -1.20 + 0.24 * maxf(0.0, a)
	var root_z: float = 0.0
	var m_root: Transform3D = Transform3D(Basis(Vector3.RIGHT, root_pitch), Vector3(0.0, piv[0].y + bob_y, root_z))
	var w_tr: Array[Transform3D] = []
	w_tr.resize(10)
	w_tr[0] = m_root * Transform3D(Basis(Vector3.UP, torso_twist) * Basis(Vector3.RIGHT, torso_pitch), Vector3.ZERO)
	w_tr[1] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, head_pitch), piv[1] - piv[0])
	w_tr[2] = w_tr[0] * Transform3D(Basis(Vector3.FORWARD, arm_lz) * Basis(Vector3.RIGHT, arm_lx), piv[2] - piv[0])
	w_tr[3] = w_tr[2] * Transform3D(Basis(Vector3.RIGHT, elb_lx), piv[3] - piv[2])
	w_tr[4] = w_tr[0] * Transform3D(Basis(Vector3.FORWARD, arm_rz) * Basis(Vector3.RIGHT, arm_rx), piv[4] - piv[0])
	w_tr[5] = w_tr[4] * Transform3D(Basis(Vector3.RIGHT, elb_rx), piv[5] - piv[4])
	w_tr[6] = m_root * Transform3D(Basis(Vector3.RIGHT, leg_lx), piv[6] - piv[0])
	w_tr[7] = w_tr[6] * Transform3D(Basis(Vector3.RIGHT, knee_lx), piv[7] - piv[6])
	w_tr[8] = m_root * Transform3D(Basis(Vector3.RIGHT, leg_rx), piv[8] - piv[0])
	w_tr[9] = w_tr[8] * Transform3D(Basis(Vector3.RIGHT, knee_rx), piv[9] - piv[8])

	var s_tr: Array[Transform3D] = []
	s_tr.resize(10)
	for i: int in range(10):
		s_tr[i] = w_tr[i] * Transform3D(Basis.IDENTITY, -piv[i])
	return s_tr

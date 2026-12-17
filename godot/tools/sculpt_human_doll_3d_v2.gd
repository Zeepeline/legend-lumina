@tool
extends SceneTree
## Sculpted Parametric Human Base Doll 3D (V2 — Separated Pipeline, Iterasi 2)
## 100% Static-Typed GDScript (0 file Python).
## Tidak menyentuh file utama milik pemilik; seluruh output ke godot/assets/rig_3d_v2/ & scratch/.
## Perbaikan Iterasi 2 sesuai audit human_doll_critic:
## 1. Leher dipendekkan ~50% (dagu y=26.9, bahu y=24.8), kepala diperlebar & dibulatkan organik + hidung & dagu jelas di profil W + mata 3D halus per-piksel!
## 2. Telapak kaki diperpanjang & dilebarkan (+60% panjang, sol rata menapak penuh y=0, tumit & punggung kaki natural).
## 3. Bahu melandai 38° organik & sambungan pinggul-paha menyatu halus tanpa cekungan seam sendi boneka.
## 4. Tangan & jempol diberi volume membulat solid (tidak lancip seperti jarum) + kurva betis halus bebas duri 1px.

const OUT_OBJ_PATH: String = "res://assets/rig_3d_v2/human_doll_3d_v2.obj"
const OUT_JSON_PATH: String = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/human_doll_3d_v2_data.json"
const OUT_AUDIT_IDLE: String = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/v2_3d_turnaround_idle.png"
const OUT_AUDIT_POSES: String = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/v2_3d_walk_poses.png"

# 10 Bone Bind-Pose Pivots (proporsi sehat berisi, bukan kurus, bahu & pinggul natural!)
const BIND_PIV: Array[Vector3] = [
	Vector3( 0.0, 14.5,  0.00), # 0 torso (root)
	Vector3( 0.0, 26.6, -0.15), # 1 head (neck pivot)
	Vector3(-4.45, 23.8, -0.32),# 2 armL_up (shoulder L)
	Vector3(-4.95, 18.2, -0.32),# 3 armL_lo (elbow L)
	Vector3( 4.45, 23.8, -0.32),# 4 armR_up (shoulder R)
	Vector3( 4.95, 18.2, -0.32),# 5 armR_lo (elbow R)
	Vector3(-2.28, 13.4,  0.00),# 6 legL_up (hip L)
	Vector3(-2.28,  7.4,  0.08),# 7 legL_lo (knee L)
	Vector3( 2.28, 13.4,  0.00),# 8 legR_up (hip R)
	Vector3( 2.28,  7.4,  0.08),# 9 legR_lo (knee R)
]

const COL_SKIN_BASE: Color = Color(246.0 / 255.0, 198.0 / 255.0, 156.0 / 255.0, 1.0)
const COL_EYE_W: Color     = Color(240.0 / 255.0, 246.0 / 255.0, 254.0 / 255.0, 1.0)
const COL_EYE_B1: Color    = Color( 32.0 / 255.0, 134.0 / 255.0, 196.0 / 255.0, 1.0)
const COL_EYE_B2: Color    = Color( 18.0 / 255.0,  76.0 / 255.0, 120.0 / 255.0, 1.0)
const COL_EYE_HI: Color    = Color(252.0 / 255.0, 254.0 / 255.0, 255.0 / 255.0, 1.0)

var _verts: Array[Vector3] = []
var _v_b0: PackedInt32Array = PackedInt32Array()
var _v_w0: PackedFloat32Array = PackedFloat32Array()
var _v_b1: PackedInt32Array = PackedInt32Array()
var _v_w1: PackedFloat32Array = PackedFloat32Array()
var _v_part: PackedInt32Array = PackedInt32Array() # 0=torso, 1=head, 2=armL, 3=armR, 4=legL, 5=legR

var _faces: Array = [] # [i0, i1, i2, i3, Color, part_id]

func _init() -> void:
	print_rich("[b]sculpt_human_doll_3d_v2 (Iterasi 2):[/b] Memahat anatomi manusia 3D organik...")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/rig_3d_v2"))

	_build_head()
	_build_ear(-1.0)
	_build_ear( 1.0)
	_build_neck()
	_build_torso()
	_build_arm(-1.0, 2, 3, 2)
	_build_arm( 1.0, 4, 5, 3)
	_build_leg(-1.0, 6, 7, 4)
	_build_leg( 1.0, 8, 9, 5)

	print_rich("  - Total mesh: [b]%d[/b] verts, [b]%d[/b] quads" % [_verts.size(), _faces.size()])
	_export_obj()
	_export_json()
	_render_3d_audits()
	print_rich("[b]SELESAI sculpt_human_doll_3d_v2 (Iterasi 2)[/b]")
	quit(0)


func _add_vert(p: Vector3, b0: int, w0: float, b1: int, w1: float, part_id: int) -> int:
	var idx: int = _verts.size()
	_verts.append(p)
	_v_b0.append(b0)
	_v_w0.append(w0)
	_v_b1.append(b1)
	_v_w1.append(w1)
	_v_part.append(part_id)
	return idx


func _add_quad(i0: int, i1: int, i2: int, i3: int, col: Color, part_id: int) -> void:
	_faces.append([i0, i1, i2, i3, col, part_id])


func _build_loft_rings(rings: Array, segs: int, part_id: int, cap_bottom: bool, cap_top: bool) -> void:
	var nr: int = rings.size()
	var grid: Array = []
	for ri: int in range(nr):
		var rd: Dictionary = rings[ri] as Dictionary
		var row: PackedInt32Array = PackedInt32Array()
		row.resize(segs)
		var pts: Array = rd["pts"] as Array
		var b0: int = int(rd["b0"])
		var w0: float = float(rd["w0"])
		var b1: int = int(rd["b1"])
		var w1: float = float(rd["w1"])
		for si: int in range(segs):
			row[si] = _add_vert(pts[si] as Vector3, b0, w0, b1, w1, part_id)
		grid.append(row)

	for ri: int in range(nr - 1):
		var r0: PackedInt32Array = grid[ri] as PackedInt32Array
		var r1: PackedInt32Array = grid[ri + 1] as PackedInt32Array
		for si: int in range(segs):
			var sn: int = (si + 1) % segs
			_add_quad(r0[si], r0[sn], r1[sn], r1[si], COL_SKIN_BASE, part_id)

	if cap_bottom:
		var r0: PackedInt32Array = grid[0] as PackedInt32Array
		var rd0: Dictionary = rings[0] as Dictionary
		var avg: Vector3 = Vector3.ZERO
		for si: int in range(segs):
			avg += _verts[r0[si]]
		avg /= float(segs)
		avg.y -= float(rd0.get("cap_drop", 0.08))
		var ci: int = _add_vert(avg, int(rd0["b0"]), float(rd0["w0"]), int(rd0["b1"]), float(rd0["w1"]), part_id)
		for si: int in range(segs):
			var sn: int = (si + 1) % segs
			_add_quad(ci, r0[sn], r0[si], r0[si], COL_SKIN_BASE, part_id)

	if cap_top:
		var rt: PackedInt32Array = grid[nr - 1] as PackedInt32Array
		var rdt: Dictionary = rings[nr - 1] as Dictionary
		var avg: Vector3 = Vector3.ZERO
		for si: int in range(segs):
			avg += _verts[rt[si]]
		avg /= float(segs)
		avg.y += float(rdt.get("cap_rise", 0.08))
		var ci: int = _add_vert(avg, int(rdt["b0"]), float(rdt["w0"]), int(rdt["b1"]), float(rdt["w1"]), part_id)
		for si: int in range(segs):
			var sn: int = (si + 1) % segs
			_add_quad(rt[si], rt[sn], ci, ci, COL_SKIN_BASE, part_id)


func _build_head() -> void:
	# Kepala bulat-lebar stylized JRPG persis referensi (y = 27.1 .. 38.9, tinggi 11.8, lebar ~10.8)
	# Ubun-ubun bulat lembut (bukan runcing telur!), pipi & rahang penuh lembut, hidung & dagu terbaca di profil W!
	var segs: int = 32
	var n_v: int = 22
	var rings: Array = []
	var y_mid: float = 32.85
	var y_half: float = 5.38

	for ri: int in range(n_v + 1):
		var t: float = float(ri) / float(n_v) # 0 = chin, 1 = crown
		var phi: float = lerpf(-PI * 0.47, PI * 0.47, t)
		var sin_p: float = sin(phi)
		var cos_p: float = cos(phi)
		# Super-ellipsoid lembut (p=2.35): puncak ubun-ubun membulat penuh (tidak runcing / bebas jambul 1px!)
		var sgn: float = 1.0 if sin_p >= 0.0 else -1.0
		var y: float = y_mid + sgn * pow(absf(sin_p), 0.90) * y_half
		var radial: float = pow(maxf(0.001, cos_p), 0.84)

		# Rahang & dagu lebih tegas-ramping manis pada 35 deg (tidak bulat melebar!)
		var jaw_taper: float = 1.0 if t >= 0.38 else lerpf(0.74, 1.0, smoothstep(0.02, 0.38, t))
		var rx: float = 5.06 * radial * jaw_taper
		var rz_front: float = 4.92 * radial * lerpf(0.84, 1.0, smoothstep(0.0, 0.34, t))
		var rz_back: float  = 5.20 * radial * lerpf(0.76, 1.0, smoothstep(0.0, 0.40, t))
		var z_shift: float = lerpf(0.38, -0.20, smoothstep(0.06, 0.65, t))

		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			var sx: float = sin(th)
			var cz: float = cos(th)
			var rz: float = rz_front if cz >= 0.0 else rz_back
			var px: float = rx * sx
			var pz: float = z_shift + rz * cz
			if cz > 0.20:
				var front_w: float = pow(cz, 2.6)
				# Hidung mungil 1px jelas di profil W (y ~ 30.5, x = 0)
				var nose_w: float = exp(-pow(px / 0.90, 2.0)) * exp(-pow((y - 30.50) / 0.78, 2.0))
				pz += nose_w * 0.74 * front_w
				# Dagu lembut (y ~ 28.0) agar garis rahang-dagu di W terbaca alami
				var chin_w: float = exp(-pow(px / 1.75, 2.0)) * exp(-pow((y - 28.15) / 0.95, 2.0))
				pz += chin_w * 0.28 * front_w
				# Pipi membulat manis
				var cheek_l: float = exp(-pow((px + 2.85) / 1.55, 2.0)) * exp(-pow((y - 30.2) / 1.45, 2.0))
				var cheek_r: float = exp(-pow((px - 2.85) / 1.55, 2.0)) * exp(-pow((y - 30.2) / 1.45, 2.0))
				pz += (cheek_l + cheek_r) * 0.22
			pts.append(Vector3(px, y, pz))

		rings.append({
			"pts": pts,
			"b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0,
			"cap_drop": 0.05, "cap_rise": 0.03,
		})

	_build_loft_rings(rings, segs, 1, true, true)


func _build_ear(side: float) -> void:
	# Telinga kompak halus tepat di ketinggian mata (menyembul 1 px tipis di S/N, bebas bentuk telinga elf!)
	var segs: int = 12
	var n_v: int = 8
	var rings: Array = []
	var cx: float = side * 4.88
	var cy: float = 31.45
	var cz: float = -0.78

	for ri: int in range(n_v + 1):
		var t: float = float(ri) / float(n_v)
		var phi: float = lerpf(-PI * 0.45, PI * 0.45, t)
		var y: float = cy + sin(phi) * 1.08
		var cp: float = cos(phi)
		var rx: float = 0.68 * cp
		var rz: float = 0.92 * cp
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			pts.append(Vector3(cx + rx * sin(th), y, cz + rz * cos(th)))
		rings.append({"pts": pts, "b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0, "cap_drop": 0.03, "cap_rise": 0.03})

	_build_loft_rings(rings, segs, 6, true, true)


func _build_neck() -> void:
	# Leher PENDEK & ALAMI (~50% lebih pendek dari iterasi 1: dagu 27.1 ke bahu 25.4!)
	var segs: int = 18
	var specs: Array = [
		# [y, rx, rz, z_off, w_head]
		[24.6, 2.45, 2.20, -0.22, 0.00],
		[25.4, 1.90, 1.85, -0.24, 0.20],
		[26.2, 1.72, 1.75, -0.24, 0.55],
		[27.0, 1.78, 1.82, -0.20, 0.85],
		[27.9, 2.05, 2.05, -0.14, 1.00],
	]
	var rings: Array = []
	for sp_var: Variant in specs:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2])
		var z0: float = float(sp[3]); var wh: float = float(sp[4])
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			pts.append(Vector3(rx * sin(th), y, z0 + rz * cos(th)))
		rings.append({"pts": pts, "b0": 0, "w0": 1.0 - wh, "b1": 1, "w1": wh})

	_build_loft_rings(rings, segs, 0, false, false)


func _build_torso() -> void:
	# Torso berlekuk anatomi organik S-curve (dada membusung, pinggang meramping + lumbar cekung, bokong bulat tegas!)
	var segs: int = 28
	var specs: Array = [
		# [y, rx, rz_front, rz_back, z_off]
		[11.9, 1.20, 1.35, 1.55, -0.08], # pangkal selangkangan halus
		[12.7, 3.35, 2.15, 2.55, -0.10], # dasar pelvis mulus menyambung paha
		[13.8, 3.85, 2.40, 2.76, -0.12], # puncak bokong bulat halus bebas sudut di W/NW!
		[15.2, 3.76, 2.38, 2.76, -0.12], # pinggul atas
		[16.7, 3.22, 2.18, 2.40, -0.14], # transisi masuk ke pinggang
		[18.2, 3.02, 2.12, 2.12, -0.08], # pinggang meramping + cekungan punggung bawah (lumbar)!
		[19.8, 3.46, 2.46, 2.40,  0.02], # rusuk bawah
		[21.4, 3.92, 2.94, 2.72,  0.12], # dada bawah atletis halus di depan lengan (W/SW)
		[22.8, 4.10, 3.02, 2.86,  0.10], # dada utama bidang + punggung atas melengkung
		[23.9, 3.90, 2.74, 2.74,  0.00], # garis klavikula
		[24.8, 3.12, 2.36, 2.42, -0.12], # lereng bahu trapezius melandai halus (tidak kotak!)
		[25.5, 2.38, 2.04, 2.10, -0.18], # trapezius atas
		[26.1, 1.88, 1.84, 1.88, -0.22], # sambung mulus ke leher
	]
	var rings: Array = []
	for sp_var: Variant in specs:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1])
		var rzf: float = float(sp[2]); var rzb: float = float(sp[3]); var z0: float = float(sp[4])
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			var sx: float = sin(th); var cz: float = cos(th)
			var rz: float = rzf if cz >= 0.0 else rzb
			var px: float = rx * sx
			var pz: float = z0 + rz * cz
			if cz > 0.25 and y >= 20.4 and y <= 23.8:
				var pec: float = exp(-pow((absf(px) - 1.55) / 1.35, 2.0)) * exp(-pow((y - 22.0) / 1.25, 2.0))
				pz += pec * 0.20 * cz
			if cz < -0.25 and y >= 12.8 and y <= 15.8:
				# Dua gundukan glute lembut agar bokong bulat alami di W/NW/N (tanpa lancip!)
				var glute: float = exp(-pow((absf(px) - 1.45) / 1.45, 2.0)) * exp(-pow((y - 14.0) / 1.20, 2.0))
				pz += glute * 0.05 * cz
			if cz < -0.5 and y >= 15.2 and y <= 23.2:
				var spine_g: float = exp(-pow(px / 0.85, 2.0))
				pz += spine_g * 0.16
			pts.append(Vector3(px, y, pz))
		rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "cap_drop": 0.14, "cap_rise": 0.08})

	_build_loft_rings(rings, segs, 0, true, true)


func _build_arm(side: float, b_up: int, b_lo: int, part_id: int) -> void:
	# Tangan mitten chibi (r≈1.5) agar terbaca 3-4 px saat lengan diangkat; lengan & tangan kokoh proporsional (tetap solid 3-4 px & bebas termakan outline saat memakai outfit modular!)
	var segs: int = 18
	# [y, cx_off, z_off, rx, rz, w_lo, w_torso]
	var specs: Array = [
		[10.45, 5.00,  0.14, 1.40, 1.46, 1.00, 0.00], # ujung jari bulat solid
		[11.30, 5.18,  0.14, 1.80, 1.82, 1.00, 0.00], # kepalan bawah kokoh
		[12.15, 5.24,  0.08, 1.88, 1.90, 1.00, 0.00], # telapak bawah kokoh
		[12.95, 5.22,  0.00, 1.74, 1.76, 1.00, 0.00], # telapak atas
		[13.70, 5.14, -0.08, 1.42, 1.46, 1.00, 0.00], # pergelangan tangan solid (tidak menipis!)
		[14.70, 5.10, -0.18, 1.50, 1.52, 1.00, 0.00], # lengan bawah
		[16.05, 5.04, -0.26, 1.52, 1.54, 0.95, 0.00], # otot lengan bawah
		[17.40, 5.00, -0.30, 1.46, 1.48, 0.75, 0.00], # bawah siku
		[18.20, 4.95, -0.32, 1.42, 1.44, 0.50, 0.00], # sendi siku
		[19.40, 4.86, -0.32, 1.42, 1.44, 0.18, 0.00], # atas siku
		[21.00, 4.74, -0.30, 1.44, 1.46, 0.00, 0.00], # bisep/trisep
		[22.40, 4.50, -0.28, 1.38, 1.38, 0.00, 0.14], # deltoid bawah
		[23.45, 4.05, -0.28, 1.40, 1.38, 0.00, 0.42], # deltoid melandai halus
		[24.30, 3.35, -0.26, 1.26, 1.24, 0.00, 0.72], # menyatu penuh ke lereng bahu
		[24.80, 2.70, -0.24, 0.96, 0.98, 0.00, 0.92], # jangkar dalam klavikula
	]

	var rings: Array = []
	for sp_var: Variant in specs:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var cx: float = side * float(sp[1]); var z0: float = float(sp[2])
		var rx: float = float(sp[3]); var rz: float = float(sp[4])
		var w_lo: float = float(sp[5]); var w_t: float = float(sp[6])
		var b0: int = b_up; var w0: float = 1.0; var b1: int = b_up; var w1: float = 0.0
		if w_t > 0.001:
			b0 = b_up; w0 = 1.0 - w_t; b1 = 0; w1 = w_t
		elif w_lo > 0.001:
			b0 = b_lo; w0 = w_lo; b1 = b_up; w1 = 1.0 - w_lo
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			var sx: float = sin(th); var cz: float = cos(th)
			var px: float = cx + rx * sx
			var pz: float = z0 + rz * cz
			if y <= 13.0:
				var inward: float = -side * sx
				if inward > 0.0:
					px += side * inward * 0.10
			pts.append(Vector3(px, y, pz))
		rings.append({"pts": pts, "b0": b0, "w0": w0, "b1": b1, "w1": w1, "cap_drop": 0.14, "cap_rise": 0.06})

	_build_loft_rings(rings, segs, part_id, true, true)

	# Ibu jari membulat rapi & jelas di sisi dalam telapak (terbaca di S/N!)
	var t_segs: int = 10
	var t_specs: Array = [
		[11.75, 4.56, 1.04, 0.36, 0.36],
		[12.20, 4.62, 1.02, 0.44, 0.44],
		[12.68, 4.76, 0.86, 0.46, 0.46],
		[13.10, 4.92, 0.58, 0.46, 0.46],
	]
	var t_rings: Array = []
	for sp_var: Variant in t_specs:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var cx: float = side * float(sp[1]); var z0: float = float(sp[2])
		var rx: float = float(sp[3]); var rz: float = float(sp[4])
		var pts: Array = []
		for si: int in range(t_segs):
			var th: float = (float(si) / float(t_segs)) * TAU
			pts.append(Vector3(cx + rx * sin(th), y, z0 + rz * cos(th)))
		t_rings.append({"pts": pts, "b0": b_lo, "w0": 1.0, "b1": b_lo, "w1": 0.0, "cap_drop": 0.08, "cap_rise": 0.06})
	_build_loft_rings(t_rings, t_segs, part_id, true, true)


func _build_leg(side: float, b_up: int, b_lo: int, part_id: int) -> void:
	# Kaki atletis berlekuk S-curve organik (paha depan, cekungan belakang lutut, betis belakang melengkung, pergelangan ramping!)
	var segs: int = 20
	# [y, cx_off, z_off, rx, rz_front, rz_back, w_lo, w_torso]
	var specs: Array = [
		[ 1.60, 2.40, -0.14, 1.04, 1.08, 1.06, 1.00, 0.00], # pergelangan bawah ramping
		[ 2.50, 2.40, -0.18, 1.06, 1.10, 1.12, 1.00, 0.00], # pergelangan ramping tegas
		[ 3.80, 2.38, -0.22, 1.20, 1.18, 1.44, 1.00, 0.00], # betis bawah melengkung keluar di belakang
		[ 5.20, 2.36, -0.24, 1.32, 1.26, 1.60, 0.95, 0.00], # puncak otot betis melengkung di profil W/NW!
		[ 6.45, 2.34, -0.08, 1.28, 1.36, 1.34, 0.75, 0.00], # bawah lutut
		[ 7.45, 2.32,  0.14, 1.34, 1.48, 1.22, 0.50, 0.00], # lutut (tempurung depan + cekungan belakang!)
		[ 8.90, 2.32,  0.18, 1.52, 1.72, 1.50, 0.16, 0.00], # paha bawah melengkung ke depan
		[10.70, 2.32,  0.14, 1.70, 1.94, 1.78, 0.00, 0.00], # paha tengah berisi
		[12.20, 2.30,  0.00, 1.86, 2.02, 2.10, 0.00, 0.18], # paha atas menyambung ke bokong
		[13.45, 2.22, -0.14, 1.98, 2.08, 2.38, 0.00, 0.50], # transisi pinggul-bokong
		[14.65, 1.98, -0.18, 2.00, 2.06, 2.34, 0.00, 0.85], # menyatu penuh ke pelvis
	]

	var rings: Array = []
	for sp_var: Variant in specs:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var cx: float = side * float(sp[1]); var z0: float = float(sp[2])
		var rx: float = float(sp[3]); var rzf: float = float(sp[4]); var rzb: float = float(sp[5])
		var w_lo: float = float(sp[6]); var w_t: float = float(sp[7])
		var b0: int = b_up; var w0: float = 1.0; var b1: int = b_up; var w1: float = 0.0
		if w_t > 0.001:
			b0 = b_up; w0 = 1.0 - w_t; b1 = 0; w1 = w_t
		elif w_lo > 0.001:
			b0 = b_lo; w0 = w_lo; b1 = b_up; w1 = 1.0 - w_lo
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			var sx: float = sin(th); var cz: float = cos(th)
			var rz: float = rzf if cz >= 0.0 else rzb
			pts.append(Vector3(cx + rx * sx, y, z0 + rz * cz))
		rings.append({"pts": pts, "b0": b0, "w0": w0, "b1": b1, "w1": w1, "cap_drop": 0.05, "cap_rise": 0.10})

	_build_loft_rings(rings, segs, part_id, false, true)

	# TELAPAK KAKI MELEBAR KELUAR & MENAPAK DATAR (persis pijakan stabil pada referensi!)
	var f_segs: int = 20
	var foot_yaw: float = side * 0.28 # ±16° flare keluar natural saat berdiri
	var cyaw: float = cos(foot_yaw)
	var syaw: float = sin(foot_yaw)
	var fx0: float = side * 2.52
	var fz0: float = -0.08
	# [y, z_center, rx, rz_front, rz_back]
	var f_specs: Array = [
		[0.00,  0.92, 1.66, 2.58, 2.02], # tapak datar lebar menapak tanah y=0!
		[0.36,  0.94, 1.72, 2.60, 2.06], # tepi bawah kaki padat
		[0.82,  0.78, 1.56, 2.30, 1.90], # punggung jari kaki
		[1.28,  0.42, 1.36, 1.74, 1.60], # punggung kaki tengah
		[1.70,  0.08, 1.24, 1.34, 1.32], # transisi pergelangan
		[2.15, -0.05, 1.18, 1.22, 1.24], # menyatu penuh ke betis
	]
	var f_rings: Array = []
	for sp_var: Variant in f_specs:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var zc: float = float(sp[1]); var rx: float = float(sp[2])
		var rzf: float = float(sp[3]); var rzb: float = float(sp[4])
		var pts: Array = []
		for si: int in range(f_segs):
			var th: float = (float(si) / float(f_segs)) * TAU
			var sx: float = sin(th); var cz: float = cos(th)
			var rz: float = rzf if cz >= 0.0 else rzb
			var width_mod: float = 0.84 if cz < 0.0 else 1.06
			var lx: float = rx * width_mod * sx
			var lz: float = zc + rz * cz
			var wx: float = fx0 + (lx * cyaw + lz * syaw)
			var wz: float = fz0 + (-lx * syaw + lz * cyaw)
			pts.append(Vector3(wx, y, wz))
		f_rings.append({"pts": pts, "b0": b_lo, "w0": 1.0, "b1": b_lo, "w1": 0.0, "cap_drop": 0.00, "cap_rise": 0.02})
	_build_loft_rings(f_rings, f_segs, part_id, true, false)


func _compute_vertex_normals(v_pos: Array[Vector3]) -> Array[Vector3]:
	var nrms: Array[Vector3] = []
	nrms.resize(v_pos.size())
	for i: int in range(v_pos.size()):
		nrms[i] = Vector3.ZERO
	for fc_var: Variant in _faces:
		var fc: Array = fc_var as Array
		var i0: int = int(fc[0]); var i1: int = int(fc[1]); var i2: int = int(fc[2]); var i3: int = int(fc[3])
		var fn: Vector3 = (v_pos[i1] - v_pos[i0]).cross(v_pos[i3] - v_pos[i0])
		if i3 == i2:
			fn = (v_pos[i1] - v_pos[i0]).cross(v_pos[i2] - v_pos[i0])
		nrms[i0] += fn; nrms[i1] += fn; nrms[i2] += fn
		if i3 != i2:
			nrms[i3] += fn
	for i: int in range(nrms.size()):
		var l: float = nrms[i].length()
		nrms[i] = (nrms[i] / l) if l > 1e-6 else Vector3.UP
	return nrms


func _export_obj() -> void:
	var nrms: Array[Vector3] = _compute_vertex_normals(_verts)
	var lines: PackedStringArray = PackedStringArray()
	lines.append("# Legenda Lumina — Sculpted Parametric Human Base Doll 3D (V2 Iterasi 2)")
	lines.append("o HumanDoll3D_V2")
	for v: Vector3 in _verts:
		lines.append("v %.4f %.4f %.4f" % [v.x, v.y, v.z])
	for n: Vector3 in nrms:
		lines.append("vn %.4f %.4f %.4f" % [n.x, n.y, n.z])
	for fc_var: Variant in _faces:
		var fc: Array = fc_var as Array
		var i0: int = int(fc[0]) + 1; var i1: int = int(fc[1]) + 1
		var i2: int = int(fc[2]) + 1; var i3: int = int(fc[3]) + 1
		if i3 == i2:
			lines.append("f %d//%d %d//%d %d//%d" % [i0, i0, i1, i1, i2, i2])
		else:
			lines.append("f %d//%d %d//%d %d//%d %d//%d" % [i0, i0, i1, i1, i2, i2, i3, i3])
	var f: FileAccess = FileAccess.open(ProjectSettings.globalize_path(OUT_OBJ_PATH), FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(lines) + "\n")
		f.close()
		print_rich("  - Exported OBJ -> [b]%s[/b]" % OUT_OBJ_PATH)


func _export_json() -> void:
	var vs: Array = []
	vs.resize(_verts.size())
	for i: int in range(_verts.size()):
		var v: Vector3 = _verts[i]
		vs[i] = [
			snappedf(v.x, 0.001), snappedf(v.y, 0.001), snappedf(v.z, 0.001),
			_v_b0[i], snappedf(_v_w0[i], 0.001),
			_v_b1[i], snappedf(_v_w1[i], 0.001),
			_v_part[i],
		]
	var fs: Array = []
	fs.resize(_faces.size())
	for i: int in range(_faces.size()):
		var fc: Array = _faces[i] as Array
		var c: Color = fc[4] as Color
		fs[i] = [
			int(fc[0]), int(fc[1]), int(fc[2]), int(fc[3]),
			int(roundf(c.r * 255.0)), int(roundf(c.g * 255.0)), int(roundf(c.b * 255.0)),
			int(fc[5]),
		]
	var pivs: Array = []
	for p: Vector3 in BIND_PIV:
		pivs.append([p.x, p.y, p.z])
	var f: FileAccess = FileAccess.open(OUT_JSON_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"pivots": pivs, "verts": vs, "faces": fs}))
		f.close()
		print_rich("  - Exported JSON -> [b]%s[/b]" % OUT_JSON_PATH)


func _compute_skin_transforms(t: float, anim: String) -> Array[Transform3D]:
	var bob_y: float = 0.0
	var torso_pitch: float = 0.0
	var torso_twist: float = 0.0
	var head_pitch: float = 0.0
	var arm_lx: float = 0.0; var arm_rx: float = 0.0
	var arm_lz: float = 0.0; var arm_rz: float = 0.0
	var elb_lx: float = -0.06; var elb_rx: float = -0.06
	var leg_lx: float = 0.0; var leg_rx: float = 0.0
	var knee_lx: float = 0.0; var knee_rx: float = 0.0

	if anim == "walk":
		var s: float = sin(t)
		var c: float = cos(t)
		bob_y = absf(c) * 0.72 - 0.25
		torso_pitch = 0.06
		torso_twist = s * 0.08
		head_pitch = -0.03
		leg_lx = -s * 0.45
		leg_rx =  s * 0.45
		knee_lx = maxf(0.0,  c) * 0.50 + maxf(0.0, -s) * 0.08
		knee_rx = maxf(0.0, -c) * 0.50 + maxf(0.0,  s) * 0.08
		arm_lx =  s * 0.38
		arm_rx = -s * 0.38
		elb_lx = -0.14 - maxf(0.0, -s) * 0.22
		elb_rx = -0.14 - maxf(0.0,  s) * 0.22
	elif anim == "run":
		var s: float = sin(t)
		var c: float = cos(t)
		bob_y = absf(c) * 1.35 - 0.55
		torso_pitch = 0.18
		torso_twist = s * 0.12
		head_pitch = -0.10
		leg_lx = -s * 0.72
		leg_rx =  s * 0.72
		knee_lx = maxf(0.0,  c) * 0.90 + maxf(0.0, -s) * 0.18
		knee_rx = maxf(0.0, -c) * 0.90 + maxf(0.0,  s) * 0.18
		arm_lx =  s * 0.62
		arm_rx = -s * 0.62
		arm_lz = -0.08
		arm_rz =  0.08
		elb_lx = -0.46 - maxf(0.0, -s) * 0.22
		elb_rx = -0.46 - maxf(0.0,  s) * 0.22

	var m_root: Transform3D = Transform3D(Basis.IDENTITY, Vector3(0.0, BIND_PIV[0].y + bob_y, 0.0))
	var w_tr: Array[Transform3D] = []
	w_tr.resize(10)
	w_tr[0] = m_root * Transform3D(Basis(Vector3.UP, torso_twist) * Basis(Vector3.RIGHT, torso_pitch), Vector3.ZERO)
	w_tr[1] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, head_pitch), BIND_PIV[1] - BIND_PIV[0])
	w_tr[2] = w_tr[0] * Transform3D(Basis(Vector3.FORWARD, arm_lz) * Basis(Vector3.RIGHT, arm_lx), BIND_PIV[2] - BIND_PIV[0])
	w_tr[3] = w_tr[2] * Transform3D(Basis(Vector3.RIGHT, elb_lx), BIND_PIV[3] - BIND_PIV[2])
	w_tr[4] = w_tr[0] * Transform3D(Basis(Vector3.FORWARD, arm_rz) * Basis(Vector3.RIGHT, arm_rx), BIND_PIV[4] - BIND_PIV[0])
	w_tr[5] = w_tr[4] * Transform3D(Basis(Vector3.RIGHT, elb_rx), BIND_PIV[5] - BIND_PIV[4])
	w_tr[6] = m_root * Transform3D(Basis(Vector3.RIGHT, leg_lx), BIND_PIV[6] - BIND_PIV[0])
	w_tr[7] = w_tr[6] * Transform3D(Basis(Vector3.RIGHT, knee_lx), BIND_PIV[7] - BIND_PIV[6])
	w_tr[8] = m_root * Transform3D(Basis(Vector3.RIGHT, leg_rx), BIND_PIV[8] - BIND_PIV[0])
	w_tr[9] = w_tr[8] * Transform3D(Basis(Vector3.RIGHT, knee_rx), BIND_PIV[9] - BIND_PIV[8])

	var s_tr: Array[Transform3D] = []
	s_tr.resize(10)
	for i: int in range(10):
		s_tr[i] = w_tr[i] * Transform3D(Basis.IDENTITY, -BIND_PIV[i])
	return s_tr


func _render_smooth_3d(yaw: float, t: float, anim: String, pw: int, ph: int) -> Image:
	var s_tr: Array[Transform3D] = _compute_skin_transforms(t, anim)
	var nv: int = _verts.size()
	var sv: Array[Vector3] = []
	sv.resize(nv)
	var cy: float = cos(yaw)
	var sy: float = sin(yaw)
	for i: int in range(nv):
		var p: Vector3 = _verts[i]
		var sp: Vector3 = s_tr[_v_b0[i]] * p
		var w1: float = _v_w1[i]
		if w1 > 0.001:
			sp = sp * _v_w0[i] + (s_tr[_v_b1[i]] * p) * w1
		sv[i] = Vector3(sp.x * cy - sp.z * sy, sp.y, sp.x * sy + sp.z * cy)

	var vnrms: Array[Vector3] = _compute_vertex_normals(sv)
	var zbuf: PackedFloat32Array = PackedFloat32Array()
	zbuf.resize(pw * ph)
	for k: int in range(pw * ph):
		zbuf[k] = -1e9
	var im: Image = Image.create(pw, ph, false, Image.FORMAT_RGBA8)
	im.fill(Color(0.11, 0.13, 0.17, 1.0))

	var light_main: Vector3 = Vector3(-0.35, 0.55, 0.76).normalized()
	var light_rim: Vector3  = Vector3( 0.65, 0.25, -0.40).normalized()
	var sc: float = float(ph) / 45.0
	var cx_p: float = float(pw) * 0.5
	var foot_p: float = float(ph) - 3.0 * sc

	for fc_var: Variant in _faces:
		var fc: Array = fc_var as Array
		var i0: int = int(fc[0]); var i1: int = int(fc[1]); var i2: int = int(fc[2]); var i3: int = int(fc[3])
		var v0: Vector3 = sv[i0]; var v1: Vector3 = sv[i1]; var v2: Vector3 = sv[i2]; var v3: Vector3 = sv[i3]
		var fn: Vector3 = (v1 - v0).cross(v3 - v0)
		if i3 == i2:
			fn = (v1 - v0).cross(v2 - v0)
		if fn.z <= 0.0:
			continue
		var part_id: int = int(fc[5])
		var p0: Vector3 = Vector3(cx_p + v0.x * sc, foot_p - v0.y * sc, v0.z)
		var p1: Vector3 = Vector3(cx_p + v1.x * sc, foot_p - v1.y * sc, v1.z)
		var p2: Vector3 = Vector3(cx_p + v2.x * sc, foot_p - v2.y * sc, v2.z)
		var p3: Vector3 = Vector3(cx_p + v3.x * sc, foot_p - v3.y * sc, v3.z)
		_raster_smooth_tri(p0, p1, p2, vnrms[i0], vnrms[i1], vnrms[i2], _verts[i0], _verts[i1], _verts[i2], part_id, light_main, light_rim, pw, ph, zbuf, im)
		if i3 != i2:
			_raster_smooth_tri(p0, p2, p3, vnrms[i0], vnrms[i2], vnrms[i3], _verts[i0], _verts[i2], _verts[i3], part_id, light_main, light_rim, pw, ph, zbuf, im)
	return im


func _eval_3d_face_color(obj_p: Vector3, n: Vector3, l_main: Vector3, l_rim: Vector3) -> Color:
	# Mata 3D analitik per-piksel: halus, simetris, bebas kotak poligon kasar!
	if obj_p.z > 2.6:
		var ax: float = absf(obj_p.x)
		# Bentuk oval-bulat mata di sekitar x = ±2.15, y = 31.65 (rx=0.92, ry=1.35)
		var ex: float = (ax - 2.18) / 0.94
		var ey: float = (obj_p.y - 31.65) / 1.38
		var ed2: float = ex * ex + ey * ey
		if ed2 <= 1.0:
			# Iris biru berada di sisi dalam mata (ax < 2.25)
			var ix: float = (ax - 1.88) / 0.62
			var iy: float = (obj_p.y - 31.62) / 1.15
			var id2: float = ix * ix + iy * iy
			if id2 <= 1.0:
				# Kilau putih kecil di sudut kiri-atas iris
				var hx: float = (ax - 2.02) / 0.24
				var hy: float = (obj_p.y - 32.15) / 0.28
				if hx * hx + hy * hy <= 1.0:
					return COL_EYE_HI
				if obj_p.y >= 32.05:
					return COL_EYE_B2
				return COL_EYE_B1
			return COL_EYE_W
	var ndl: float = clampf(n.dot(l_main), 0.0, 1.0)
	var rim: float = pow(1.0 - clampf(n.z, 0.0, 1.0), 2.2) * clampf(n.dot(l_rim), 0.0, 1.0) * 0.14
	# Bayangan 3D hangat & lembut (warm peach-caramel, tidak gelap/kusam!)
	var t_lit: float = clampf(ndl * 0.85 + rim + 0.15, 0.0, 1.0)
	var col_sh: Color = Color(214.0 / 255.0, 142.0 / 255.0, 104.0 / 255.0, 1.0)
	var col_hi: Color = Color(255.0 / 255.0, 232.0 / 255.0, 194.0 / 255.0, 1.0)
	if t_lit < 0.55:
		return col_sh.lerp(COL_SKIN_BASE, t_lit / 0.55)
	return COL_SKIN_BASE.lerp(col_hi, (t_lit - 0.55) / 0.45)


func _raster_smooth_tri(p0: Vector3, p1: Vector3, p2: Vector3, n0: Vector3, n1: Vector3, n2: Vector3, o0: Vector3, o1: Vector3, o2: Vector3, part_id: int, l_main: Vector3, l_rim: Vector3, pw: int, ph: int, zbuf: PackedFloat32Array, im: Image) -> void:
	var min_x: int = clampi(int(floorf(minf(p0.x, minf(p1.x, p2.x)))), 0, pw - 1)
	var max_x: int = clampi(int(ceilf(maxf(p0.x, maxf(p1.x, p2.x)))), 0, pw - 1)
	var min_y: int = clampi(int(floorf(minf(p0.y, minf(p1.y, p2.y)))), 0, ph - 1)
	var max_y: int = clampi(int(ceilf(maxf(p0.y, maxf(p1.y, p2.y)))), 0, ph - 1)
	var area: float = (p1.x - p0.x) * (p2.y - p0.y) - (p2.x - p0.x) * (p1.y - p0.y)
	if absf(area) < 1e-5:
		return
	var inv_a: float = 1.0 / area
	for y: int in range(min_y, max_y + 1):
		var fy: float = float(y) + 0.5
		for x: int in range(min_x, max_x + 1):
			var fx: float = float(x) + 0.5
			var w0: float = ((p1.x - fx) * (p2.y - fy) - (p2.x - fx) * (p1.y - fy)) * inv_a
			var w1: float = ((p2.x - fx) * (p0.y - fy) - (p0.x - fx) * (p2.y - fy)) * inv_a
			var w2: float = 1.0 - w0 - w1
			if w0 >= -0.001 and w1 >= -0.001 and w2 >= -0.001:
				var z: float = w0 * p0.z + w1 * p1.z + w2 * p2.z
				var idx: int = y * pw + x
				if z > zbuf[idx]:
					zbuf[idx] = z
					var n: Vector3 = (n0 * w0 + n1 * w1 + n2 * w2).normalized()
					if part_id == 1:
						var op: Vector3 = o0 * w0 + o1 * w1 + o2 * w2
						im.set_pixel(x, y, _eval_3d_face_color(op, n, l_main, l_rim))
					else:
						var ndl: float = clampf(n.dot(l_main), 0.0, 1.0)
						var rim: float = pow(1.0 - clampf(n.z, 0.0, 1.0), 2.2) * clampf(n.dot(l_rim), 0.0, 1.0) * 0.14
						var t_lit: float = clampf(ndl * 0.85 + rim + 0.15, 0.0, 1.0)
						var col_sh: Color = Color(214.0 / 255.0, 142.0 / 255.0, 104.0 / 255.0, 1.0)
						var col_hi: Color = Color(255.0 / 255.0, 232.0 / 255.0, 194.0 / 255.0, 1.0)
						if t_lit < 0.55:
							im.set_pixel(x, y, col_sh.lerp(COL_SKIN_BASE, t_lit / 0.55))
						else:
							im.set_pixel(x, y, COL_SKIN_BASE.lerp(col_hi, (t_lit - 0.55) / 0.45))


func _render_3d_audits() -> void:
	var cw: int = 200
	var ch: int = 280
	var angles5: Array[float] = [0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI]
	var sheet_idle: Image = Image.create(cw * 5, ch, false, Image.FORMAT_RGBA8)
	for i: int in range(5):
		var cell: Image = _render_smooth_3d(angles5[i], 0.0, "idle", cw, ch)
		sheet_idle.blit_rect(cell, Rect2i(0, 0, cw, ch), Vector2i(i * cw, 0))
	sheet_idle.save_png(OUT_AUDIT_IDLE)
	print_rich("  - Saved 3D Idle Audit -> [b]%s[/b]" % OUT_AUDIT_IDLE)

	var sheet_poses: Image = Image.create(cw * 4, ch, false, Image.FORMAT_RGBA8)
	sheet_poses.blit_rect(_render_smooth_3d(PI * 0.25, PI * 0.5, "walk", cw, ch), Rect2i(0, 0, cw, ch), Vector2i(0, 0))
	sheet_poses.blit_rect(_render_smooth_3d(PI * 0.50, PI * 0.5, "walk", cw, ch), Rect2i(0, 0, cw, ch), Vector2i(cw, 0))
	sheet_poses.blit_rect(_render_smooth_3d(PI * 0.25, PI * 0.5, "run",  cw, ch), Rect2i(0, 0, cw, ch), Vector2i(cw * 2, 0))
	sheet_poses.blit_rect(_render_smooth_3d(PI * 0.50, PI * 0.5, "run",  cw, ch), Rect2i(0, 0, cw, ch), Vector2i(cw * 3, 0))
	sheet_poses.save_png(OUT_AUDIT_POSES)
	print_rich("  - Saved 3D Walk/Run Audit -> [b]%s[/b]" % OUT_AUDIT_POSES)

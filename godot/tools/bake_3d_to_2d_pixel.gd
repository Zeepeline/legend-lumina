@tool
extends SceneTree
## 3D-to-2D Pixel-Art Sprite Baker (100% Static-Typed GDScript, 0 file Python)
## Merender mesh 3D Catmull-Clark + LBS (target_doll_3d_data.json) menjadi sprite 2D Pixel Art bersih:
## - Resolusi asli 48x48 (tinggi karakter 42 px, 1:1 dengan gambar target)
## - 3-Step Pastel Toon Shading terkunci tepat ke palet 9 warna gambar referensi (0 warna buram, 0 semi-alpha)
## - 1-Pixel Outer Silhouette Outline (#542C1C) + 1-Pixel Internal Depth/Part Crease (dagu, lengan, kaki silang)
## - Output siap game: target_doll_2d_idle_5dir.png & target_doll_2d_walk_5dir.png + preview audit offline.

const MESH_JSON_PATH: String = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/scratch/target_doll_3d_data.json"
const REF_IMG_PATH: String = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/.user_uploaded/media_1796731166122_cb10b00e.jpg"

const OUT_IDLE_8DIR: String = "res://assets/rig_3d/target_doll_2d_idle_8dir.png"
const OUT_WALK_8DIR: String = "res://assets/rig_3d/target_doll_2d_walk_8dir.png"
const OUT_RUN_8DIR: String  = "res://assets/rig_3d/target_doll_2d_run_8dir.png"
const OUT_RUN_4X: String    = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/scratch/pixel2d_run_strip_4x.png"
const OUT_SHEETS_JSON: String = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/scratch/pixel2d_8dir_sheets.json"
const OUT_VS_REF_5X: String = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/scratch/pixel2d_vs_ref_5x.png"
const OUT_WALK_4X: String = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/scratch/pixel2d_walk_strip_4x.png"

const CELL_W: int = 48
const CELL_H: int = 48
const SS: int = 2 # 2x2 supersampling untuk siluet 1px super bersih tanpa lubang

# Palet tepat 9 warna hangat persis gambar referensi pemilik (tidak terlalu pucat/terang!):
const PAL_SKIN_HI: Color  = Color(252.0/255.0, 228.0/255.0, 188.0/255.0, 1.0)
const PAL_SKIN_MID: Color = Color(246.0/255.0, 196.0/255.0, 152.0/255.0, 1.0)
const PAL_SKIN_SH: Color  = Color(212.0/255.0, 134.0/255.0,  94.0/255.0, 1.0)
const PAL_LINE_IN: Color  = Color(115.0/255.0,  64.0/255.0,  44.0/255.0, 1.0)
const PAL_LINE_OUT: Color = Color( 84.0/255.0,  44.0/255.0,  28.0/255.0, 1.0)
const PAL_EYE_W1: Color   = Color(232.0/255.0, 242.0/255.0, 250.0/255.0, 1.0)
const PAL_EYE_W2: Color   = Color(180.0/255.0, 212.0/255.0, 234.0/255.0, 1.0)
const PAL_EYE_B1: Color   = Color( 30.0/255.0, 128.0/255.0, 188.0/255.0, 1.0)
const PAL_EYE_B2: Color   = Color( 20.0/255.0,  82.0/255.0, 108.0/255.0, 1.0)

# 10 Bone Bind-Pose Pivots (sama persis dengan viewer 3D)
const BIND_PIV: Array[Vector3] = [
	Vector3( 0.0, 14.0, 0.0), # 0 torso
	Vector3( 0.0, 28.0, 0.0), # 1 head
	Vector3(-5.4, 24.2, 0.0), # 2 armL_up
	Vector3(-5.4, 18.0, 0.0), # 3 armL_lo
	Vector3( 5.4, 24.2, 0.0), # 4 armR_up
	Vector3( 5.4, 18.0, 0.0), # 5 armR_lo
	Vector3(-2.5, 12.0, 0.0), # 6 legL_up
	Vector3(-2.5,  6.8, 0.0), # 7 legL_lo
	Vector3( 2.5, 12.0, 0.0), # 8 legR_up
	Vector3( 2.5,  6.8, 0.0), # 9 legR_lo
]

var _verts_pos: Array[Vector3] = []
var _verts_b0: PackedInt32Array = PackedInt32Array()
var _verts_w0: PackedFloat32Array = PackedFloat32Array()
var _verts_b1: PackedInt32Array = PackedInt32Array()
var _verts_w1: PackedFloat32Array = PackedFloat32Array()

var _faces_i: PackedInt32Array = PackedInt32Array() # 4 ints per face
var _faces_col: Array[Color] = []
var _faces_part: PackedInt32Array = PackedInt32Array()
var _faces_eye: PackedByteArray = PackedByteArray()

func _init() -> void:
	print_rich("[b]bake_3d_to_2d_pixel:[/b] Memuat smooth 3D LBS mesh...")
	if not _load_mesh():
		quit(1)
		return

	var angles5: Array[float] = [0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI]

	# 1. Bake Idle 4 frame x 8 arah (S, SW, W, NW, N, NE, E, SE)
	var idle_n: int = 4
	var idle_8: Image = Image.create(CELL_W * idle_n, CELL_H * 8, false, Image.FORMAT_RGBA8)
	var idle_f0_5: Array[Image] = []
	for ai: int in range(5):
		for fi: int in range(idle_n):
			var phase_t: float = (float(fi) / float(idle_n)) * (TAU / 2.5)
			var im: Image = _render_frame(angles5[ai], phase_t, "idle")
			if ai == 0 or ai == 4:
				_enforce_lr_symmetry(im)
			if fi == 0:
				idle_f0_5.append(im)
			idle_8.blit_rect(im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
	_fill_mirrored_east_rows(idle_8, idle_n)
	idle_8.save_png(ProjectSettings.globalize_path(OUT_IDLE_8DIR))

	# 2. Bake Walk 8 frame x 8 arah (telapak lurus natural saat melangkah -> bebas jalan penguin!)
	var walk_n: int = 8
	var walk_8: Image = Image.create(CELL_W * walk_n, CELL_H * 8, false, Image.FORMAT_RGBA8)
	for ai: int in range(5):
		for fi: int in range(walk_n):
			var phase_t: float = (float(fi) / float(walk_n)) * (TAU / 6.0)
			var im: Image = _render_frame(angles5[ai], phase_t, "walk")
			walk_8.blit_rect(im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
	_fill_mirrored_east_rows(walk_8, walk_n)
	walk_8.save_png(ProjectSettings.globalize_path(OUT_WALK_8DIR))

	# 3. Bake Run 8 frame x 8 arah (condong maju energik + ayunan lengan/lutut tinggi!)
	var run_n: int = 8
	var run_8: Image = Image.create(CELL_W * run_n, CELL_H * 8, false, Image.FORMAT_RGBA8)
	for ai: int in range(5):
		for fi: int in range(run_n):
			var phase_t: float = (float(fi) / float(run_n)) * (TAU / 9.5)
			var im: Image = _render_frame(angles5[ai], phase_t, "run")
			run_8.blit_rect(im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
	_fill_mirrored_east_rows(run_8, run_n)
	run_8.save_png(ProjectSettings.globalize_path(OUT_RUN_8DIR))

	# 4. Preview audit offline (5 sudut Idle vs Ref, Walk 5 sudut, Run 5 sudut)
	_save_vs_ref_preview(idle_f0_5)
	_save_strip_preview(walk_8, walk_n, 5, OUT_WALK_4X)
	_save_strip_preview(run_8, run_n, 5, OUT_RUN_4X)

	# 5. Ekspor bundle PNG base64 untuk Interactive 2D Pixel-Art Animator HTML
	var b_idle: String = Marshalls.raw_to_base64(idle_8.save_png_to_buffer())
	var b_walk: String = Marshalls.raw_to_base64(walk_8.save_png_to_buffer())
	var b_run: String  = Marshalls.raw_to_base64(run_8.save_png_to_buffer())
	var fj: FileAccess = FileAccess.open(OUT_SHEETS_JSON, FileAccess.WRITE)
	if fj != null:
		fj.store_string(JSON.stringify({
			"cell_w": CELL_W, "cell_h": CELL_H,
			"dirs": ["S", "SW", "W", "NW", "N", "NE", "E", "SE"],
			"idle": {"frames": idle_n, "fps": 5,  "png": "data:image/png;base64," + b_idle},
			"walk": {"frames": walk_n, "fps": 10, "png": "data:image/png;base64," + b_walk},
			"run":  {"frames": run_n,  "fps": 14, "png": "data:image/png;base64," + b_run},
		}))
		fj.close()

	print_rich("[b]SELESAI:[/b] 8-Dir 2D Pixel Sheets -> Idle (%df), Walk (%df), Run (%df)" % [idle_n, walk_n, run_n])
	quit(0)


func _load_mesh() -> bool:
	var f: FileAccess = FileAccess.open(MESH_JSON_PATH, FileAccess.READ)
	if f == null:
		push_error("Gagal membuka JSON mesh: %s" % MESH_JSON_PATH)
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		push_error("Format JSON mesh tidak valid")
		return false
	var d: Dictionary = parsed as Dictionary
	var vs: Array = d["verts"] as Array
	var fs: Array = d["faces"] as Array

	var nv: int = vs.size()
	_verts_pos.resize(nv)
	_verts_b0.resize(nv)
	_verts_w0.resize(nv)
	_verts_b1.resize(nv)
	_verts_w1.resize(nv)
	for i: int in range(nv):
		var v: Array = vs[i] as Array
		var pos: Vector3 = Vector3(float(v[0]), float(v[1]), float(v[2]))
		var b0: int = int(v[3])
		var w0: float = float(v[4])
		var b1: int = int(v[5])
		var w1: float = float(v[6])
		# Proporsi 1.0x sehat + perbaikan bentuk kepala (elipsoid halus bebas "big brain" di N/SW/SE) + kurva tubuh realistis:
		var b_dom: int = b0 if w0 >= w1 else b1
		if b_dom == 1:
			# Bentuk kepala jadi kubah oval bulat halus persis referensi (bebas "big brain" & bebas runcing!):
			var h_blend: float = smoothstep(27.5, 29.8, pos.y)
			var hc: Vector3 = Vector3(0.0, 34.8, 0.0)
			var rel: Vector3 = pos - hc
			rel.x *= 0.91
			rel.z *= 0.91
			rel.y *= 0.95
			# Bulatkan penampang horizontal memakai super-elipsoid lembut (ubun-ubun membulat rata, nol sudut diagonal SW/SE/NW/NE!)
			var r_xz: float = sqrt(rel.x * rel.x + rel.z * rel.z)
			if r_xz > 0.01:
				var ny: float = clampf(absf(rel.y) / 6.8, 0.0, 0.97)
				var ideal_r: float = 5.45 * pow(maxf(0.01, 1.0 - pow(ny, 2.6)), 1.0 / 2.6)
				var target_r: float = lerpf(r_xz, ideal_r, 0.62)
				var sc_r: float = target_r / r_xz
				rel.x *= sc_r
				rel.z *= sc_r
			pos = pos.lerp(hc + rel, h_blend)
		elif b_dom == 2 or b_dom == 3:
			pos.x = -5.7 + (pos.x - (-5.7)) * 0.98
			pos.z *= 0.98
		elif b_dom == 4 or b_dom == 5:
			pos.x = 5.7 + (pos.x - 5.7) * 0.98
			pos.z *= 0.98
		elif b_dom == 6 or b_dom == 7:
			# Kurva paha -> betis -> pergelangan alami; telapak lurus natural (sedikit keluar 8° -> bebas jalan penguin saat diagonal!)
			var ankle_t: float = exp(-pow((pos.y - 3.6) / 1.3, 2.0))
			var calf_t: float = exp(-pow((pos.y - 6.6) / 1.8, 2.0))
			var k_leg: float = 0.95 * (1.0 - 0.16 * ankle_t + 0.05 * calf_t)
			var lx: float = (pos.x - (-2.55)) * k_leg
			var lz: float = pos.z * k_leg
			if pos.y <= 3.8:
				var fb: float = 1.0 - smoothstep(1.6, 3.8, pos.y)
				var ang: float = -0.14 * fb
				var ca: float = cos(ang); var sa: float = sin(ang)
				var rlx: float = lx * ca - lz * sa - 0.35 * fb
				var rlz: float = lx * sa + lz * ca
				lx = rlx; lz = rlz
			pos.x = -2.55 + lx
			pos.z = lz
		elif b_dom == 8 or b_dom == 9:
			var ankle_t: float = exp(-pow((pos.y - 3.6) / 1.3, 2.0))
			var calf_t: float = exp(-pow((pos.y - 6.6) / 1.8, 2.0))
			var k_leg: float = 0.95 * (1.0 - 0.16 * ankle_t + 0.05 * calf_t)
			var lx: float = (pos.x - 2.55) * k_leg
			var lz: float = pos.z * k_leg
			if pos.y <= 3.8:
				var fb: float = 1.0 - smoothstep(1.6, 3.8, pos.y)
				var ang: float = 0.14 * fb
				var ca: float = cos(ang); var sa: float = sin(ang)
				var rlx: float = lx * ca - lz * sa + 0.35 * fb
				var rlz: float = lx * sa + lz * ca
				lx = rlx; lz = rlz
			pos.x = 2.55 + lx
			pos.z = lz
		elif b_dom == 0:
			# Kurva pinggang natural (meramping halus di y=17.5 antara dada & pinggul!)
			var waist_t: float = exp(-pow((pos.y - 17.5) / 2.6, 2.0))
			pos.x *= (1.0 - 0.09 * waist_t)
			var chest_z: float = 0.96 if (pos.z > 0.0 and pos.y >= 20.0 and pos.y <= 25.5) else 1.00
			pos.z *= chest_z * (1.0 - 0.07 * waist_t)
		_verts_pos[i] = pos
		_verts_b0[i] = b0
		_verts_w0[i] = w0
		_verts_b1[i] = b1
		_verts_w1[i] = w1

	var nf: int = fs.size()
	_faces_i.resize(nf * 4)
	_faces_col.resize(nf)
	_faces_part.resize(nf)
	_faces_eye.resize(nf)
	for i: int in range(nf):
		var fc: Array = fs[i] as Array
		var i0: int = int(fc[0]); var i1: int = int(fc[1]); var i2: int = int(fc[2]); var i3: int = int(fc[3])
		_faces_i[i * 4 + 0] = i0
		_faces_i[i * 4 + 1] = i1
		_faces_i[i * 4 + 2] = i2
		_faces_i[i * 4 + 3] = i3
		var c: Color = Color(float(fc[4]) / 255.0, float(fc[5]) / 255.0, float(fc[6]) / 255.0, 1.0)
		_faces_col[i] = c
		_faces_eye[i] = 1 if _is_eye_col(c) else 0
		# Part group: 0=torso, 1=head, 2=armL, 3=armR, 4=legL, 5=legR
		var b_dom: int = _verts_b0[i0]
		if _verts_w1[i0] > _verts_w0[i0]:
			b_dom = _verts_b1[i0]
		_faces_part[i] = _bone_to_part(b_dom)
	print_rich("  - Loaded [b]%d[/b] verts, [b]%d[/b] faces" % [nv, nf])
	return true


func _bone_to_part(b: int) -> int:
	match b:
		0: return 0
		1: return 1
		2, 3: return 2
		4, 5: return 3
		6, 7: return 4
		8, 9: return 5
		_: return 0


func _is_eye_col(c: Color) -> bool:
	return (c.b > c.r + 0.04) or (c.r > 0.88 and c.g > 0.90 and c.b > 0.92)


func _compute_skin_transforms(t: float, anim: String) -> Array[Transform3D]:
	var bob_y: float = 0.0
	var torso_pitch: float = 0.0
	var torso_twist: float = 0.0
	var head_pitch: float = 0.0
	var arm_lx: float = 0.0; var arm_rx: float = 0.0
	var elb_lx: float = 0.0; var elb_rx: float = 0.0
	var leg_lx: float = 0.0; var leg_rx: float = 0.0
	var knee_lx: float = 0.0; var knee_rx: float = 0.0

	if anim == "idle":
		var br: float = sin(t * 2.5)
		bob_y = br * 0.35
		elb_lx = -0.04; elb_rx = -0.04
	elif anim == "walk":
		var w: float = t * 6.0
		var s: float = sin(w)
		var c: float = cos(w)
		bob_y = absf(c) * 0.85 - 0.25
		torso_pitch = 0.05
		torso_twist = s * 0.07
		head_pitch = -0.02
		leg_lx = -s * 0.48
		leg_rx =  s * 0.48
		knee_lx = maxf(0.0,  c) * 0.54 + maxf(0.0, -s) * 0.10
		knee_rx = maxf(0.0, -c) * 0.54 + maxf(0.0,  s) * 0.10
		arm_lx =  s * 0.42
		arm_rx = -s * 0.42
		elb_lx = -0.14 - maxf(0.0, -s) * 0.28
		elb_rx = -0.14 - maxf(0.0,  s) * 0.28
	elif anim == "run":
		var w: float = t * 9.5
		var s: float = sin(w)
		var c: float = cos(w)
		bob_y = absf(c) * 1.65 - 0.60
		torso_pitch = 0.18
		torso_twist = s * 0.14
		head_pitch = -0.08
		leg_lx = -s * 0.78
		leg_rx =  s * 0.78
		knee_lx = maxf(0.0,  c) * 0.96 + maxf(0.0, -s) * 0.22
		knee_rx = maxf(0.0, -c) * 0.96 + maxf(0.0,  s) * 0.22
		arm_lx =  s * 0.82
		arm_rx = -s * 0.82
		elb_lx = -0.68 - maxf(0.0, -s) * 0.28
		elb_rx = -0.68 - maxf(0.0,  s) * 0.28

	var m_root: Transform3D = Transform3D(Basis.IDENTITY, Vector3(0.0, BIND_PIV[0].y + bob_y, 0.0))
	var w_tr: Array[Transform3D] = []
	w_tr.resize(10)
	w_tr[0] = m_root * Transform3D(Basis(Vector3.UP, torso_twist) * Basis(Vector3.RIGHT, torso_pitch), Vector3.ZERO)
	w_tr[1] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, head_pitch), Vector3(0.0, BIND_PIV[1].y - BIND_PIV[0].y, 0.0))

	w_tr[2] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, arm_lx), Vector3(BIND_PIV[2].x, BIND_PIV[2].y - BIND_PIV[0].y, 0.0))
	w_tr[3] = w_tr[2] * Transform3D(Basis(Vector3.RIGHT, elb_lx), Vector3(0.0, BIND_PIV[3].y - BIND_PIV[2].y, 0.0))

	w_tr[4] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, arm_rx), Vector3(BIND_PIV[4].x, BIND_PIV[4].y - BIND_PIV[0].y, 0.0))
	w_tr[5] = w_tr[4] * Transform3D(Basis(Vector3.RIGHT, elb_rx), Vector3(0.0, BIND_PIV[5].y - BIND_PIV[4].y, 0.0))

	w_tr[6] = m_root * Transform3D(Basis(Vector3.RIGHT, leg_lx), Vector3(BIND_PIV[6].x, BIND_PIV[6].y - BIND_PIV[0].y, 0.0))
	w_tr[7] = w_tr[6] * Transform3D(Basis(Vector3.RIGHT, knee_lx), Vector3(0.0, BIND_PIV[7].y - BIND_PIV[6].y, 0.0))

	w_tr[8] = m_root * Transform3D(Basis(Vector3.RIGHT, leg_rx), Vector3(BIND_PIV[8].x, BIND_PIV[8].y - BIND_PIV[0].y, 0.0))
	w_tr[9] = w_tr[8] * Transform3D(Basis(Vector3.RIGHT, knee_rx), Vector3(0.0, BIND_PIV[9].y - BIND_PIV[8].y, 0.0))

	var s_tr: Array[Transform3D] = []
	s_tr.resize(10)
	for i: int in range(10):
		s_tr[i] = w_tr[i] * Transform3D(Basis.IDENTITY, -BIND_PIV[i])
	return s_tr


func _render_frame(yaw: float, t: float, anim: String) -> Image:
	var s_tr: Array[Transform3D] = _compute_skin_transforms(t, anim)
	var nv: int = _verts_pos.size()
	var cam_v: Array[Vector3] = []
	cam_v.resize(nv)

	var cy: float = cos(yaw)
	var sy: float = sin(yaw)
	for i: int in range(nv):
		var p: Vector3 = _verts_pos[i]
		var w0: float = _verts_w0[i]
		var w1: float = _verts_w1[i]
		var sp: Vector3 = s_tr[_verts_b0[i]] * p
		if w1 > 0.001:
			sp = sp * w0 + (s_tr[_verts_b1[i]] * p) * w1
		# Rotasi kamera ortogonal di sumbu Y (pitch = 0° agar 1:1 dengan referensi)
		var rx: float = sp.x * cy - sp.z * sy
		var rz: float = sp.x * sy + sp.z * cy
		cam_v[i] = Vector3(rx, sp.y, rz)

	# Buffer supersampling 2x2 (96x96)
	var sw: int = CELL_W * SS
	var sh: int = CELL_H * SS
	var sz: int = sw * sh
	var zbuf: PackedFloat32Array = PackedFloat32Array()
	var cbuf: PackedInt32Array = PackedInt32Array() # 0 = empty, 1..9 = palette idx
	var pbuf: PackedInt32Array = PackedInt32Array() # part ID (0..5)
	zbuf.resize(sz)
	cbuf.resize(sz)
	pbuf.resize(sz)
	for k: int in range(sz):
		zbuf[k] = -1e9
		cbuf[k] = 0
		pbuf[k] = -1

	# Cahaya pastel tetap dari kiri-atas-depan (persis pencahayaan gambar target!)
	var light_dir: Vector3 = Vector3(-0.32, 0.52, 0.79).normalized()

	# Pemetaan ke koordinat piksel: y=0 (telapak kaki) -> baris 44 (sisakan 3 px bawah untuk outline+padding), cx = 24.0
	var cx_s: float = float(CELL_W) * 0.5 * float(SS)
	var foot_y_s: float = 44.5 * float(SS)
	var sc_s: float = 1.0 * float(SS)

	var nf: int = _faces_col.size()
	for fi: int in range(nf):
		var i0: int = _faces_i[fi * 4 + 0]
		var i1: int = _faces_i[fi * 4 + 1]
		var i2: int = _faces_i[fi * 4 + 2]
		var i3: int = _faces_i[fi * 4 + 3]
		var v0: Vector3 = cam_v[i0]
		var v1: Vector3 = cam_v[i1]
		var v2: Vector3 = cam_v[i2]
		var v3: Vector3 = cam_v[i3]

		var nrm: Vector3 = (v1 - v0).cross(v3 - v0)
		if nrm.z <= 0.0:
			continue # back-face cull (mata digambar presisi pixel-locked dari anchor kepala 3D!)
		var nl: float = nrm.length()
		if nl < 1e-6:
			continue
		nrm /= nl

		# Hitung indeks palet 3-Step Pastel Toon (1..3 kulit murni — mata tidak lagi bleber dari poligon 3D!)
		var base_c: Color = PAL_SKIN_MID if _faces_eye[fi] == 1 else _faces_col[fi]
		var pal_idx: int = _shade_to_palette(base_c, false, nrm, light_dir)
		var part_id: int = _faces_part[fi]

		var p0: Vector3 = Vector3(cx_s + v0.x * sc_s, foot_y_s - v0.y * sc_s, v0.z)
		var p1: Vector3 = Vector3(cx_s + v1.x * sc_s, foot_y_s - v1.y * sc_s, v1.z)
		var p2: Vector3 = Vector3(cx_s + v2.x * sc_s, foot_y_s - v2.y * sc_s, v2.z)
		var p3: Vector3 = Vector3(cx_s + v3.x * sc_s, foot_y_s - v3.y * sc_s, v3.z)

		_raster_tri(p0, p1, p2, pal_idx, part_id, sw, sh, zbuf, cbuf, pbuf)
		_raster_tri(p0, p2, p3, pal_idx, part_id, sw, sh, zbuf, cbuf, pbuf)

	# Downsample 2x2 ke 48x48 dengan Majority Vote ketat (>= 3 dari 4 sub-piksel untuk lengan/kaki agar ramping persis referensi!)
	var g_col: PackedInt32Array = PackedInt32Array()
	var g_part: PackedInt32Array = PackedInt32Array()
	var g_z: PackedFloat32Array = PackedFloat32Array()
	g_col.resize(CELL_W * CELL_H)
	g_part.resize(CELL_W * CELL_H)
	g_z.resize(CELL_W * CELL_H)

	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var gi: int = py * CELL_W + px
			var best_z: float = -1e9
			var best_c: int = 0
			var best_p: int = -1
			var solid_cnt: int = 0
			for oy: int in range(SS):
				for ox: int in range(SS):
					var si: int = (py * SS + oy) * sw + (px * SS + ox)
					var sc: int = cbuf[si]
					if sc > 0:
						solid_cnt += 1
						var sz_v: float = zbuf[si]
						if sz_v > best_z:
							best_z = sz_v
							best_c = sc
							best_p = pbuf[si]
			if solid_cnt >= 2:
				g_col[gi] = best_c
				g_part[gi] = best_p
				g_z[gi] = best_z
			else:
				g_col[gi] = 0
				g_part[gi] = -1
				g_z[gi] = -1e9

	# Stamp MATA PIXEL-ART PRESISI (100% konsisten ukuran, bentuk, & tinggi Y di S, SW, W, serta semua 8 frame Walk!)
	_stamp_consistent_eyes(g_col, g_part, s_tr[1], yaw)

	# Buat Image 48x48 + 1-Pixel Crisp Outer Outline + 1-Pixel Internal Depth/Part Crease!
	var pal_table: Array[Color] = [
		Color(0, 0, 0, 0),
		PAL_SKIN_HI,  # 1
		PAL_SKIN_MID, # 2
		PAL_SKIN_SH,  # 3
		PAL_LINE_IN,  # 4
		PAL_LINE_OUT, # 5
		PAL_EYE_W1,   # 6
		PAL_EYE_W2,   # 7
		PAL_EYE_B1,   # 8
		PAL_EYE_B2,   # 9
	]

	var out_col: PackedInt32Array = g_col.duplicate()

	# A. Internal 1px Depth / Part Creases (dagu di atas leher, lengan di depan torso, kaki silang saat Walk!)
	for py: int in range(1, CELL_H - 1):
		for px: int in range(1, CELL_W - 1):
			var gi: int = py * CELL_W + px
			var c_here: int = g_col[gi]
			if c_here == 0 or c_here >= 6:
				continue # jangan pernah timpa piksel mata!
			var p_here: int = g_part[gi]
			var z_here: float = g_z[gi]
			var is_crease: bool = false
			var is_strong_crease: bool = false

			# Cek 4 tetangga: jika tetangga lebih DEPAN secara signifikan & berbeda bagian tubuh -> garis pemisah 1px!
			var nbs: Array[Vector2i] = [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]
			for nb: Vector2i in nbs:
				var ni: int = (py + nb.y) * CELL_W + (px + nb.x)
				if g_col[ni] == 0:
					continue
				var p_nb: int = g_part[ni]
				var z_nb: float = g_z[ni]
				if p_nb != p_here:
					# 1) Garis dagu tegas: kepala (1) tepat di atas torso/leher (0) — hanya tampak depan/serong/samping (bukan tengkuk belakang NW/N!)
					if yaw <= PI * 0.55 and p_nb == 1 and p_here == 0 and nb.y == -1 and z_nb > z_here + 0.12:
						is_strong_crease = true
					# 2) Garis pemisah lengan vs torso di tampak depan/belakang (S/N) di bawah bahu
					elif (p_nb == 2 or p_nb == 3) and p_here == 0 and nb.y == 0 and py >= 22:
						is_crease = true
					# 3) Lengan (2/3) di depan torso (0) atau kaki (4/5) saat samping/serong/walk
					elif (p_nb == 2 or p_nb == 3) and (p_here == 0 or p_here == 4 or p_here == 5) and z_nb > z_here + 1.1:
						is_crease = true
					# 4) Kaki depan menyilang di depan kaki belakang saat Walk
					elif ((p_nb == 4 and p_here == 5) or (p_nb == 5 and p_here == 4)) and z_nb > z_here + 1.4:
						is_crease = true
			if is_strong_crease:
				out_col[gi] = 5 # PAL_LINE_OUT (garis dagu tegas persis referensi)
			elif is_crease:
				out_col[gi] = 4 # PAL_LINE_IN (garis pemisah bagian tubuh hangat 1px)

	# B. Outer 1-Pixel Silhouette Outline (4-connected, tipis 1px persis pixel art!)
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var gi: int = py * CELL_W + px
			if g_col[gi] != 0:
				continue
			var touches_solid: bool = false
			if px > 0 and g_col[gi - 1] != 0: touches_solid = true
			elif px < CELL_W - 1 and g_col[gi + 1] != 0: touches_solid = true
			elif py > 0 and g_col[gi - CELL_W] != 0: touches_solid = true
			elif py < CELL_H - 1 and g_col[gi + CELL_W] != 0: touches_solid = true
			if touches_solid:
				out_col[gi] = 5 # PAL_LINE_OUT (#542C1C)

	var im: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var ci: int = out_col[py * CELL_W + px]
			if ci > 0:
				im.set_pixel(px, py, pal_table[ci])
	return im


func _stamp_consistent_eyes(g_col: PackedInt32Array, g_part: PackedInt32Array, head_tr: Transform3D, yaw: float) -> void:
	# Hanya tampak S (0), SW (PI/4), dan W (PI/2) yang memperlihatkan mata
	if yaw > PI * 0.55:
		return
	var cy: float = cos(yaw)
	var sy: float = sin(yaw)
	var h_ref: Vector3 = head_tr * Vector3(0.0, 34.4, 0.0)
	var h_rx: float = h_ref.x * cy - h_ref.z * sy
	var cx: int = int(roundf(float(CELL_W) * 0.5 + h_rx))
	var ey: int = int(roundf(44.5 - h_ref.y)) # posisi mata lebih seimbang di tengah-bawah wajah (tidak turun ke mulut!)

	# Pola mata 2x3 yang 100% natural, searah pandangan, & konsisten di S, SW, W, serta semua 8 frame Walk:
	# [dx, dy, pal_idx] (6=putih atas, 7=putih bawah, 8=biru cerah, 9=biru gelap atas)
	var stamps: Array = []
	if yaw < 0.30:
		# S (Depan): simetris menatap lurus ke depan (putih luar, biru dalam, jembatan hidung 2px)
		stamps = [
			[-3, -1, 6], [-2, -1, 9],   [1, -1, 9], [2, -1, 6],
			[-3,  0, 6], [-2,  0, 8],   [1,  0, 8], [2,  0, 6],
			[-3,  1, 7], [-2,  1, 8],   [1,  1, 8], [2,  1, 7],
		]
	elif yaw < 1.15:
		# SW (Serong Kiri-Depan): KEDUA mata menatap searah ke kiri-depan ([biru, putih] + [biru, putih]) -> 100% natural tidak juling!
		stamps = [
			[-4, -1, 9], [-3, -1, 6],   [-1, -1, 9], [0, -1, 6],
			[-4,  0, 8], [-3,  0, 6],   [-1,  0, 8], [0,  0, 6],
			[-4,  1, 8], [-3,  1, 7],   [-1,  1, 8], [0,  1, 7],
		]
	else:
		# W (Samping Kiri): satu mata 2x3 menatap ke kiri ([biru, putih]) pada tinggi Y yang PERSIS sama dengan S & SW!
		stamps = [
			[-5, -1, 9], [-4, -1, 6],
			[-5,  0, 8], [-4,  0, 6],
			[-5,  1, 8], [-4,  1, 7],
		]

	for st_var: Variant in stamps:
		var st: Array = st_var as Array
		var px: int = cx + int(st[0])
		var py: int = ey + int(st[1])
		if px >= 1 and px < CELL_W - 1 and py >= 1 and py < CELL_H - 1:
			var gi: int = py * CELL_W + px
			if g_col[gi] > 0 and g_part[gi] == 1:
				g_col[gi] = int(st[2])


func _shade_to_palette(base_col: Color, is_eye: bool, nrm: Vector3, light_dir: Vector3) -> int:
	if is_eye:
		# Kunci tepat ke 4 warna mata referensi
		if base_col.r > 0.80:
			return 6 # PAL_EYE_W1
		if base_col.b > 0.80 and base_col.r > 0.55:
			return 7 # PAL_EYE_W2
		if base_col.b > 0.55:
			return 8 # PAL_EYE_B1
		return 9 # PAL_EYE_B2

	# 3-Step Pastel Toon Shading yang diselaraskan tepat ke kontras hangat gambar referensi:
	# Dominan warm peach midtone (#F6C498), highlight (#FCE4BC) hanya di puncak cahaya, & shadow (#D4865E) tegas memahat lekuk tubuh!
	var lum_tex: float = base_col.r * 0.35 + base_col.g * 0.45 + base_col.b * 0.20
	var ndl: float = clampf(nrm.dot(light_dir), 0.0, 1.0)
	var tone: float = lum_tex * 0.68 + (0.38 + 0.62 * ndl) * 0.32
	if tone >= 0.895:
		return 1 # PAL_SKIN_HI (highlight puncak dahi/dada/tulang kering)
	if tone >= 0.775:
		return 2 # PAL_SKIN_MID (warm peach dominan persis referensi)
	return 3 # PAL_SKIN_SH (warm shadow pemahat kurva otot/pinggang/pipi)


func _raster_tri(p0: Vector3, p1: Vector3, p2: Vector3, col_idx: int, part_id: int, sw: int, sh: int, zbuf: PackedFloat32Array, cbuf: PackedInt32Array, pbuf: PackedInt32Array) -> void:
	var min_x: int = clampi(int(floorf(minf(p0.x, minf(p1.x, p2.x)))), 0, sw - 1)
	var max_x: int = clampi(int(ceilf(maxf(p0.x, maxf(p1.x, p2.x)))), 0, sw - 1)
	var min_y: int = clampi(int(floorf(minf(p0.y, minf(p1.y, p2.y)))), 0, sh - 1)
	var max_y: int = clampi(int(ceilf(maxf(p0.y, maxf(p1.y, p2.y)))), 0, sh - 1)

	var area: float = (p1.x - p0.x) * (p2.y - p0.y) - (p2.x - p0.x) * (p1.y - p0.y)
	if absf(area) < 1e-5:
		return
	var inv_area: float = 1.0 / area

	for y: int in range(min_y, max_y + 1):
		var fy: float = float(y) + 0.5
		for x: int in range(min_x, max_x + 1):
			var fx: float = float(x) + 0.5
			var w0: float = ((p1.x - fx) * (p2.y - fy) - (p2.x - fx) * (p1.y - fy)) * inv_area
			var w1: float = ((p2.x - fx) * (p0.y - fy) - (p0.x - fx) * (p2.y - fy)) * inv_area
			var w2: float = 1.0 - w0 - w1
			if w0 >= -0.001 and w1 >= -0.001 and w2 >= -0.001:
				var z: float = w0 * p0.z + w1 * p1.z + w2 * p2.z
				var idx: int = y * sw + x
				if z > zbuf[idx]:
					zbuf[idx] = z
					cbuf[idx] = col_idx
					pbuf[idx] = part_id


func _enforce_lr_symmetry(im: Image) -> void:
	for y: int in range(CELL_H):
		for x: int in range(CELL_W / 2):
			var mx: int = CELL_W - 1 - x
			im.set_pixel(mx, y, im.get_pixel(x, y))


func _save_vs_ref_preview(idle_frames: Array[Image]) -> void:
	var scale: int = 5
	var pw: int = CELL_W * 5 * scale
	var ph: int = CELL_H * 2 * scale
	var out: Image = Image.create(pw, ph, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.11, 0.13, 0.17, 1.0))

	# Baris atas: ekstrak 5 sudut referensi asli 48x48
	var ref_src: Image = Image.load_from_file(REF_IMG_PATH)
	if ref_src != null and not ref_src.is_empty():
		if ref_src.get_format() != Image.FORMAT_RGBA8:
			ref_src.convert(Image.FORMAT_RGBA8)
		var ref_5: Array[Image] = _extract_ref_5_cells(ref_src)
		for i: int in range(mini(5, ref_5.size())):
			var big: Image = ref_5[i].duplicate() as Image
			big.resize(CELL_W * scale, CELL_H * scale, Image.INTERPOLATE_NEAREST)
			out.blit_rect(big, Rect2i(0, 0, CELL_W * scale, CELL_H * scale), Vector2i(i * CELL_W * scale, 0))

	# Baris bawah: hasil 3D->2D Pixel kita!
	for i: int in range(5):
		var big2: Image = idle_frames[i].duplicate() as Image
		big2.resize(CELL_W * scale, CELL_H * scale, Image.INTERPOLATE_NEAREST)
		out.blit_rect(big2, Rect2i(0, 0, CELL_W * scale, CELL_H * scale), Vector2i(i * CELL_W * scale, CELL_H * scale))

	out.save_png(OUT_VS_REF_5X)


func _fill_mirrored_east_rows(sheet: Image, frame_n: int) -> void:
	# Mirror: NW(3)->NE(5), W(2)->E(6), SW(1)->SE(7)
	var pairs: Array[Vector2i] = [Vector2i(3, 5), Vector2i(2, 6), Vector2i(1, 7)]
	for pr: Vector2i in pairs:
		var src_row: int = pr.x
		var dst_row: int = pr.y
		for fi: int in range(frame_n):
			var cell: Image = sheet.get_region(Rect2i(fi * CELL_W, src_row * CELL_H, CELL_W, CELL_H))
			cell.flip_x()
			sheet.blit_rect(cell, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, dst_row * CELL_H))


func _save_strip_preview(sheet: Image, frame_n: int, dir_rows: int, out_path: String) -> void:
	var scale: int = 4
	var crop: Image = sheet.get_region(Rect2i(0, 0, CELL_W * frame_n, CELL_H * dir_rows))
	var out: Image = Image.create(CELL_W * frame_n * scale, CELL_H * dir_rows * scale, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.11, 0.13, 0.17, 1.0))
	crop.resize(CELL_W * frame_n * scale, CELL_H * dir_rows * scale, Image.INTERPOLATE_NEAREST)
	out.blend_rect(crop, Rect2i(0, 0, crop.get_width(), crop.get_height()), Vector2i.ZERO)
	out.save_png(out_path)


func _extract_ref_5_cells(src: Image) -> Array[Image]:
	var sw: int = src.get_width(); var sh: int = src.get_height()
	var col_has: PackedByteArray = PackedByteArray()
	col_has.resize(sw)
	for x: int in range(sw):
		var cnt: int = 0
		for y: int in range(sh):
			var c: Color = src.get_pixel(x, y)
			if not (c.r > 0.62 and c.b > 0.62 and c.g < 0.42):
				cnt += 1
		col_has[x] = 1 if cnt > 12 else 0
	var segs: Array[Vector2i] = []
	var in_s: bool = false; var st: int = 0
	for x: int in range(sw):
		if col_has[x] == 1 and not in_s:
			in_s = true; st = x
		elif col_has[x] == 0 and in_s:
			in_s = false
			if x - st > 30: segs.append(Vector2i(st, x - 1))
	if in_s and sw - st > 30: segs.append(Vector2i(st, sw - 1))
	var min_y: int = sh; var max_y: int = 0
	for s: Vector2i in segs:
		for y: int in range(sh):
			for x: int in range(s.x, s.y + 1):
				var c: Color = src.get_pixel(x, y)
				if not (c.r > 0.62 and c.b > 0.62 and c.g < 0.42):
					if y < min_y: min_y = y
					if y > max_y: max_y = y
	var px_size: float = float(max_y - min_y + 1) / 42.0
	var out: Array[Image] = []
	for s: Vector2i in segs:
		var im: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
		var cx_src: float = float(s.x + s.y) * 0.5
		for gy: int in range(42):
			var sy: int = clampi(int(roundf(float(min_y) + (float(gy) + 0.5) * px_size)), 0, sh - 1)
			for gx: int in range(CELL_W):
				var sx: int = int(roundf(cx_src + float(gx - CELL_W / 2) * px_size))
				if sx < s.x or sx > s.y: continue
				var c: Color = src.get_pixel(sx, sy)
				if not (c.r > 0.62 and c.b > 0.62 and c.g < 0.42):
					im.set_pixel(gx, gy + 4, c)
		out.append(im)
	return out

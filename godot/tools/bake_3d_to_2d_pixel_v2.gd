@tool
extends SceneTree
## 3D-to-2D Pixel-Art Sprite Baker (V2 — Separated Pipeline)
## 100% Static-Typed GDScript (0 file Python).
## Merender mesh 3D organik (human_doll_3d_v2_data.json) menjadi sprite 2D Pixel Art 48x48 super bersih:
## - Tidak menyentuh file utama milik pemilik; seluruh output ke godot/assets/rig_3d_v2/ & scratch/.
## - Smooth-normal 3-Step Warm Pastel Toon Shading (0 bercak/blotch tekstur!)
## - 1-Pixel Crisp Outer Outline (#542C1C) + 1-Pixel Internal Depth/Part Crease (#73402C)
## - Mata 2x3 pixel-locked konsisten di S, SW, W (& cermin SE, E).

const MESH_JSON_PATH: String = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/human_doll_3d_v2_data.json"
const REF_IMG_PATH: String   = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/.user_uploaded/media_1796731166122_cb10b00e.jpg"

const OUT_IDLE_8DIR: String = "res://assets/rig_3d_v2/human_doll_2d_v2_idle_8dir.png"
const OUT_WALK_8DIR: String = "res://assets/rig_3d_v2/human_doll_2d_v2_walk_8dir.png"
const OUT_RUN_8DIR: String  = "res://assets/rig_3d_v2/human_doll_2d_v2_run_8dir.png"

const OUT_VS_REF_5X: String = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/v2_2d_vs_ref_5x.png"
const OUT_WALK_4X: String   = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/v2_2d_walk_strip_4x.png"
const OUT_RUN_4X: String    = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/v2_2d_run_strip_4x.png"

const CELL_W: int = 48
const CELL_H: int = 48
const SS: int = 3 # 3x3 supersampling (9 sub-piksel) agar tangan & kaki selalu tajam, solid, tidak blur/menipis saat bergerak!

const PAL_SKIN_HI: Color  = Color(252.0 / 255.0, 228.0 / 255.0, 188.0 / 255.0, 1.0)
const PAL_SKIN_MID: Color = Color(246.0 / 255.0, 196.0 / 255.0, 152.0 / 255.0, 1.0)
const PAL_SKIN_SH: Color  = Color(212.0 / 255.0, 134.0 / 255.0,  94.0 / 255.0, 1.0)
const PAL_LINE_IN: Color  = Color(115.0 / 255.0,  64.0 / 255.0,  44.0 / 255.0, 1.0)
const PAL_LINE_OUT: Color = Color( 84.0 / 255.0,  44.0 / 255.0,  28.0 / 255.0, 1.0)
const PAL_EYE_W1: Color   = Color(232.0 / 255.0, 242.0 / 255.0, 250.0 / 255.0, 1.0)
const PAL_EYE_W2: Color   = Color(180.0 / 255.0, 212.0 / 255.0, 234.0 / 255.0, 1.0)
const PAL_EYE_B1: Color   = Color( 30.0 / 255.0, 128.0 / 255.0, 188.0 / 255.0, 1.0)
const PAL_EYE_B2: Color   = Color( 20.0 / 255.0,  82.0 / 255.0, 108.0 / 255.0, 1.0)

var _bind_piv: Array[Vector3] = []
var _verts_pos: Array[Vector3] = []
var _verts_b0: PackedInt32Array = PackedInt32Array()
var _verts_w0: PackedFloat32Array = PackedFloat32Array()
var _verts_b1: PackedInt32Array = PackedInt32Array()
var _verts_w1: PackedFloat32Array = PackedFloat32Array()

var _faces_i: PackedInt32Array = PackedInt32Array()
var _faces_part: PackedInt32Array = PackedInt32Array()

func _init() -> void:
	print_rich("[b]bake_3d_to_2d_pixel_v2:[/b] Memuat mesh 3D organik V2...")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/rig_3d_v2"))
	if not _load_mesh():
		quit(1)
		return

	var angles5: Array[float] = [0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI]

	# 1. Idle 4 frame x 8 arah
	var idle_n: int = 4
	var idle_8: Image = Image.create(CELL_W * idle_n, CELL_H * 8, false, Image.FORMAT_RGBA8)
	var idle_f0_5: Array[Image] = []
	for ai: int in range(5):
		for fi: int in range(idle_n):
			var phase_t: float = (float(fi) / float(idle_n)) * TAU
			var im: Image = _render_frame(angles5[ai], phase_t, "idle")
			if ai == 0 or ai == 4:
				_enforce_lr_symmetry(im)
			if fi == 0:
				idle_f0_5.append(im)
			idle_8.blit_rect(im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
	_fill_mirrored_east_rows(idle_8, idle_n)
	idle_8.save_png(ProjectSettings.globalize_path(OUT_IDLE_8DIR))

	# 2. Walk 8 frame x 8 arah
	var walk_n: int = 8
	var walk_8: Image = Image.create(CELL_W * walk_n, CELL_H * 8, false, Image.FORMAT_RGBA8)
	for ai: int in range(5):
		for fi: int in range(walk_n):
			var phase_t: float = (float(fi) / float(walk_n)) * TAU
			var im: Image = _render_frame(angles5[ai], phase_t, "walk")
			walk_8.blit_rect(im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
	_fill_mirrored_east_rows(walk_8, walk_n)
	walk_8.save_png(ProjectSettings.globalize_path(OUT_WALK_8DIR))

	# 3. Run 8 frame x 8 arah
	var run_n: int = 8
	var run_8: Image = Image.create(CELL_W * run_n, CELL_H * 8, false, Image.FORMAT_RGBA8)
	for ai: int in range(5):
		for fi: int in range(run_n):
			var phase_t: float = (float(fi) / float(run_n)) * TAU
			var im: Image = _render_frame(angles5[ai], phase_t, "run")
			run_8.blit_rect(im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
	_fill_mirrored_east_rows(run_8, run_n)
	run_8.save_png(ProjectSettings.globalize_path(OUT_RUN_8DIR))

	# 4. Preview audit offline
	_save_vs_ref_preview(idle_f0_5)
	_save_strip_preview(walk_8, walk_n, 5, OUT_WALK_4X)
	_save_strip_preview(run_8, run_n, 5, OUT_RUN_4X)

	print_rich("[b]SELESAI bake_3d_to_2d_pixel_v2:[/b] Idle(%df), Walk(%df), Run(%df)" % [idle_n, walk_n, run_n])
	quit(0)


func _load_mesh() -> bool:
	var f: FileAccess = FileAccess.open(MESH_JSON_PATH, FileAccess.READ)
	if f == null:
		push_error("Gagal membuka JSON mesh V2: %s" % MESH_JSON_PATH)
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		push_error("Format JSON mesh V2 tidak valid")
		return false
	var d: Dictionary = parsed as Dictionary
	var pivs: Array = d["pivots"] as Array
	_bind_piv.clear()
	for p_var: Variant in pivs:
		var pa: Array = p_var as Array
		_bind_piv.append(Vector3(float(pa[0]), float(pa[1]), float(pa[2])))

	var vs: Array = d["verts"] as Array
	var nv: int = vs.size()
	_verts_pos.resize(nv)
	_verts_b0.resize(nv)
	_verts_w0.resize(nv)
	_verts_b1.resize(nv)
	_verts_w1.resize(nv)
	for i: int in range(nv):
		var v: Array = vs[i] as Array
		_verts_pos[i] = Vector3(float(v[0]), float(v[1]), float(v[2]))
		_verts_b0[i] = int(v[3])
		_verts_w0[i] = float(v[4])
		_verts_b1[i] = int(v[5])
		_verts_w1[i] = float(v[6])

	var fs: Array = d["faces"] as Array
	var nf: int = fs.size()
	_faces_i.resize(nf * 4)
	_faces_part.resize(nf)
	for i: int in range(nf):
		var fc: Array = fs[i] as Array
		_faces_i[i * 4 + 0] = int(fc[0])
		_faces_i[i * 4 + 1] = int(fc[1])
		_faces_i[i * 4 + 2] = int(fc[2])
		_faces_i[i * 4 + 3] = int(fc[3])
		_faces_part[i] = int(fc[7])
	print_rich("  - Loaded V2 mesh: [b]%d[/b] verts, [b]%d[/b] quads" % [nv, nf])
	return true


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

	if anim == "idle":
		var br: float = sin(t)
		bob_y = br * 0.28
		elb_lx = -0.06; elb_rx = -0.06
	elif anim == "walk":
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

	var m_root: Transform3D = Transform3D(Basis.IDENTITY, Vector3(0.0, _bind_piv[0].y + bob_y, 0.0))
	var w_tr: Array[Transform3D] = []
	w_tr.resize(10)
	w_tr[0] = m_root * Transform3D(Basis(Vector3.UP, torso_twist) * Basis(Vector3.RIGHT, torso_pitch), Vector3.ZERO)
	w_tr[1] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, head_pitch), _bind_piv[1] - _bind_piv[0])
	w_tr[2] = w_tr[0] * Transform3D(Basis(Vector3.FORWARD, arm_lz) * Basis(Vector3.RIGHT, arm_lx), _bind_piv[2] - _bind_piv[0])
	w_tr[3] = w_tr[2] * Transform3D(Basis(Vector3.RIGHT, elb_lx), _bind_piv[3] - _bind_piv[2])
	w_tr[4] = w_tr[0] * Transform3D(Basis(Vector3.FORWARD, arm_rz) * Basis(Vector3.RIGHT, arm_rx), _bind_piv[4] - _bind_piv[0])
	w_tr[5] = w_tr[4] * Transform3D(Basis(Vector3.RIGHT, elb_rx), _bind_piv[5] - _bind_piv[4])
	w_tr[6] = m_root * Transform3D(Basis(Vector3.RIGHT, leg_lx), _bind_piv[6] - _bind_piv[0])
	w_tr[7] = w_tr[6] * Transform3D(Basis(Vector3.RIGHT, knee_lx), _bind_piv[7] - _bind_piv[6])
	w_tr[8] = m_root * Transform3D(Basis(Vector3.RIGHT, leg_rx), _bind_piv[8] - _bind_piv[0])
	w_tr[9] = w_tr[8] * Transform3D(Basis(Vector3.RIGHT, knee_rx), _bind_piv[9] - _bind_piv[8])

	var s_tr: Array[Transform3D] = []
	s_tr.resize(10)
	for i: int in range(10):
		s_tr[i] = w_tr[i] * Transform3D(Basis.IDENTITY, -_bind_piv[i])
	return s_tr


func _compute_vertex_normals(cam_v: Array[Vector3]) -> Array[Vector3]:
	var nrms: Array[Vector3] = []
	nrms.resize(cam_v.size())
	for i: int in range(cam_v.size()):
		nrms[i] = Vector3.ZERO
	var nf: int = _faces_part.size()
	for fi: int in range(nf):
		var i0: int = _faces_i[fi * 4 + 0]
		var i1: int = _faces_i[fi * 4 + 1]
		var i2: int = _faces_i[fi * 4 + 2]
		var i3: int = _faces_i[fi * 4 + 3]
		var fn: Vector3 = (cam_v[i1] - cam_v[i0]).cross(cam_v[i3] - cam_v[i0])
		if i3 == i2:
			fn = (cam_v[i1] - cam_v[i0]).cross(cam_v[i2] - cam_v[i0])
		nrms[i0] += fn
		nrms[i1] += fn
		nrms[i2] += fn
		if i3 != i2:
			nrms[i3] += fn
	for i: int in range(nrms.size()):
		var l: float = nrms[i].length()
		nrms[i] = (nrms[i] / l) if l > 1e-6 else Vector3.FORWARD
	return nrms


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
		var rx: float = sp.x * cy - sp.z * sy
		var rz: float = sp.x * sy + sp.z * cy
		cam_v[i] = Vector3(rx, sp.y, rz)

	var vnrms: Array[Vector3] = _compute_vertex_normals(cam_v)
	# Pencahayaan 3-step toon selaras referensi:
	# - S & N memakai cahaya atas-depan terpusat agar bayangan 100% simetris alami (highlight di dahi/dada/tulang kering!)
	# - SW, W, NW memakai cahaya kiri-atas-depan lembut agar bayangan memahat sisi belakang secara natural tanpa terlalu gelap!
	var is_sn: bool = (yaw < 0.15) or (yaw > PI - 0.15)
	var light_dir: Vector3 = Vector3(0.0, 0.50, 0.86).normalized() if is_sn else Vector3(-0.22, 0.52, 0.82).normalized()
	var v_ndl: PackedFloat32Array = PackedFloat32Array()
	v_ndl.resize(nv)
	for i: int in range(nv):
		v_ndl[i] = clampf(vnrms[i].dot(light_dir), 0.0, 1.0)

	var sw: int = CELL_W * SS
	var sh: int = CELL_H * SS
	var sz: int = sw * sh
	var zbuf: PackedFloat32Array = PackedFloat32Array()
	var cbuf: PackedInt32Array = PackedInt32Array()
	var pbuf: PackedInt32Array = PackedInt32Array()
	zbuf.resize(sz)
	cbuf.resize(sz)
	pbuf.resize(sz)
	for k: int in range(sz):
		zbuf[k] = -1e9
		cbuf[k] = 0
		pbuf[k] = -1

	var cx_s: float = float(CELL_W) * 0.5 * float(SS)
	var foot_y_s: float = 44.5 * float(SS)
	var sc_s: float = 1.04 * float(SS)

	var nf: int = _faces_part.size()
	for fi: int in range(nf):
		var i0: int = _faces_i[fi * 4 + 0]
		var i1: int = _faces_i[fi * 4 + 1]
		var i2: int = _faces_i[fi * 4 + 2]
		var i3: int = _faces_i[fi * 4 + 3]
		var v0: Vector3 = cam_v[i0]; var v1: Vector3 = cam_v[i1]; var v2: Vector3 = cam_v[i2]; var v3: Vector3 = cam_v[i3]
		var fn: Vector3 = (v1 - v0).cross(v3 - v0)
		if i3 == i2:
			fn = (v1 - v0).cross(v2 - v0)
		if fn.z <= 0.0:
			continue

		var part_id: int = _faces_part[fi]
		var p0: Vector3 = Vector3(cx_s + v0.x * sc_s, foot_y_s - v0.y * sc_s, v0.z)
		var p1: Vector3 = Vector3(cx_s + v1.x * sc_s, foot_y_s - v1.y * sc_s, v1.z)
		var p2: Vector3 = Vector3(cx_s + v2.x * sc_s, foot_y_s - v2.y * sc_s, v2.z)
		var p3: Vector3 = Vector3(cx_s + v3.x * sc_s, foot_y_s - v3.y * sc_s, v3.z)

		_raster_toon_tri(p0, p1, p2, v_ndl[i0], v_ndl[i1], v_ndl[i2], part_id, sw, sh, zbuf, cbuf, pbuf)
		if i3 != i2:
			_raster_toon_tri(p0, p2, p3, v_ndl[i0], v_ndl[i2], v_ndl[i3], part_id, sw, sh, zbuf, cbuf, pbuf)

	# Downsample 2x2 ke 48x48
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
			if solid_cnt >= 4:
				g_col[gi] = best_c
				g_part[gi] = best_p
				g_z[gi] = best_z
			else:
				g_col[gi] = 0
				g_part[gi] = -1
				g_z[gi] = -1e9

	# Bersihkan piksel duri 1px nyasar (misal di ubun-ubun atau tepi betis) sebelum mata & outline!
	_prune_1px_spurs(g_col, g_part, g_z)
	_stamp_consistent_eyes(g_col, g_part, s_tr[1], yaw)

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

	# A. Internal 1px Depth / Part Creases
	for py: int in range(1, CELL_H - 1):
		for px: int in range(1, CELL_W - 1):
			var gi: int = py * CELL_W + px
			var c_here: int = g_col[gi]
			if c_here == 0 or c_here >= 6:
				continue
			var p_here: int = g_part[gi]
			var z_here: float = g_z[gi]
			var is_crease: bool = false
			var is_strong_crease: bool = false
			var nbs: Array[Vector2i] = [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]
			for nb: Vector2i in nbs:
				var ni: int = (py + nb.y) * CELL_W + (px + nb.x)
				if g_col[ni] == 0:
					continue
				var p_nb: int = g_part[ni]
				var z_nb: float = g_z[ni]
				if p_nb != p_here:
					if yaw <= PI * 0.55 and p_nb == 1 and p_here == 0 and nb.y == -1 and z_nb > z_here + 0.15:
						is_strong_crease = true
					elif (p_nb == 2 or p_nb == 3) and p_here == 0 and nb.y == 0 and py >= 24:
						is_crease = true
					elif (p_nb == 2 or p_nb == 3) and (p_here == 0 or p_here == 4 or p_here == 5) and py >= 23 and z_nb > z_here + 1.1:
						is_crease = true
					elif ((p_nb == 4 and p_here == 5) or (p_nb == 5 and p_here == 4)) and z_nb > z_here + 1.2:
						is_crease = true
			if is_strong_crease:
				out_col[gi] = 5
			elif is_crease:
				out_col[gi] = 4

	# B. Outer 1-Pixel Crisp Silhouette Outline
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
				out_col[gi] = 5

	var im: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var ci: int = out_col[py * CELL_W + px]
			if ci > 0:
				im.set_pixel(px, py, pal_table[ci])
	return im


func _raster_toon_tri(p0: Vector3, p1: Vector3, p2: Vector3, l0: float, l1: float, l2: float, part_id: int, sw: int, sh: int, zbuf: PackedFloat32Array, cbuf: PackedInt32Array, pbuf: PackedInt32Array) -> void:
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
					var ndl: float = l0 * w0 + l1 * w1 + l2 * w2
					var pal_idx: int = 2
					if ndl >= 0.78:
						pal_idx = 1 # PAL_SKIN_HI (dahi, dada, tulang kering)
					elif ndl < 0.36:
						pal_idx = 3 # PAL_SKIN_SH (bayangan tepi lembut)
					cbuf[idx] = pal_idx
					pbuf[idx] = part_id


func _prune_1px_spurs(g_col: PackedInt32Array, g_part: PackedInt32Array, g_z: PackedFloat32Array) -> void:
	# Hapus piksel 1px terisolasi yang hanya punya <= 1 tetangga ortogonal (menghilangkan jambul/duri betis 1px!)
	var to_clear: Array[int] = []
	for py: int in range(1, CELL_H - 1):
		for px: int in range(1, CELL_W - 1):
			var gi: int = py * CELL_W + px
			if g_col[gi] == 0:
				continue
			# Jangan pangkas area telapak kaki (py >= 41) agar ujung jari kaki tetap tegas
			if py >= 41:
				continue
			var n_cnt: int = 0
			if g_col[gi - 1] > 0: n_cnt += 1
			if g_col[gi + 1] > 0: n_cnt += 1
			if g_col[gi - CELL_W] > 0: n_cnt += 1
			if g_col[gi + CELL_W] > 0: n_cnt += 1
			if n_cnt <= 1:
				to_clear.append(gi)
	for gi: int in to_clear:
		g_col[gi] = 0
		g_part[gi] = -1
		g_z[gi] = -1e9


func _stamp_consistent_eyes(g_col: PackedInt32Array, g_part: PackedInt32Array, head_tr: Transform3D, yaw: float) -> void:
	if yaw > PI * 0.55:
		return
	var cy: float = cos(yaw)
	var sy: float = sin(yaw)
	var h_ref: Vector3 = head_tr * Vector3(0.0, 31.8, 0.0)
	var h_rx: float = h_ref.x * cy - h_ref.z * sy
	var cx: int = int(roundf(float(CELL_W) * 0.5 + h_rx * 1.04))
	var ey: int = int(roundf(44.5 - h_ref.y * 1.04))

	var stamps: Array = []
	if yaw < 0.30:
		stamps = [
			[-3, -1, 6], [-2, -1, 9],   [1, -1, 9], [2, -1, 6],
			[-3,  0, 6], [-2,  0, 8],   [1,  0, 8], [2,  0, 6],
			[-3,  1, 7], [-2,  1, 8],   [1,  1, 8], [2,  1, 7],
		]
	elif yaw < 1.15:
		stamps = [
			[-4, -1, 9], [-3, -1, 6],   [-1, -1, 9], [0, -1, 6],
			[-4,  0, 8], [-3,  0, 6],   [-1,  0, 8], [0,  0, 6],
			[-4,  1, 8], [-3,  1, 7],   [-1,  1, 8], [0,  1, 7],
		]
	else:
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


func _enforce_lr_symmetry(im: Image) -> void:
	for y: int in range(CELL_H):
		for x: int in range(CELL_W / 2):
			var mx: int = CELL_W - 1 - x
			im.set_pixel(mx, y, im.get_pixel(x, y))


func _fill_mirrored_east_rows(sheet: Image, frame_n: int) -> void:
	var pairs: Array[Vector2i] = [Vector2i(3, 5), Vector2i(2, 6), Vector2i(1, 7)]
	for pr: Vector2i in pairs:
		var src_row: int = pr.x
		var dst_row: int = pr.y
		for fi: int in range(frame_n):
			var cell: Image = sheet.get_region(Rect2i(fi * CELL_W, src_row * CELL_H, CELL_W, CELL_H))
			cell.flip_x()
			sheet.blit_rect(cell, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, dst_row * CELL_H))


func _save_vs_ref_preview(idle_frames: Array[Image]) -> void:
	var scale: int = 5
	var pw: int = CELL_W * 5 * scale
	var ph: int = CELL_H * 2 * scale
	var out: Image = Image.create(pw, ph, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.11, 0.13, 0.17, 1.0))

	var ref_src: Image = Image.load_from_file(REF_IMG_PATH)
	if ref_src != null and not ref_src.is_empty():
		if ref_src.get_format() != Image.FORMAT_RGBA8:
			ref_src.convert(Image.FORMAT_RGBA8)
		var ref_5: Array[Image] = _extract_ref_5_cells(ref_src)
		for i: int in range(mini(5, ref_5.size())):
			var big: Image = ref_5[i].duplicate() as Image
			big.resize(CELL_W * scale, CELL_H * scale, Image.INTERPOLATE_NEAREST)
			out.blit_rect(big, Rect2i(0, 0, CELL_W * scale, CELL_H * scale), Vector2i(i * CELL_W * scale, 0))

	for i: int in range(5):
		var big2: Image = idle_frames[i].duplicate() as Image
		big2.resize(CELL_W * scale, CELL_H * scale, Image.INTERPOLATE_NEAREST)
		out.blit_rect(big2, Rect2i(0, 0, CELL_W * scale, CELL_H * scale), Vector2i(i * CELL_W * scale, CELL_H * scale))
	out.save_png(OUT_VS_REF_5X)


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

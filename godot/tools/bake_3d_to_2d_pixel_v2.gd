@tool
extends SceneTree
const ActionMotion = preload("res://assets/rig_3d_v2/v2_action_motion.gd")
const BakeRig = preload("res://tools/v2_items/v2_bake_rig.gd")
## 3D-to-2D Pixel-Art Sprite Baker (V2 — Separated Pipeline)
## 100% Static-Typed GDScript (0 file Python).
## Merender mesh 3D organik (human_doll_3d_v2_data.json) menjadi sprite 2D Pixel Art 48x48 super bersih:
## - Tidak menyentuh file utama milik pemilik; seluruh output ke godot/assets/rig_3d_v2/ & scratch/.
## - Smooth-normal 3-Step Warm Pastel Toon Shading (0 bercak/blotch tekstur!)
## - 1-Pixel Crisp Outer Outline (#542C1C) + 1-Pixel Internal Depth/Part Crease (#73402C)
## - Mata 2x3 pixel-locked konsisten di S, SW, W (& cermin SE, E).

const MESH_JSON_PATH: String = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/human_doll_3d_v2_data.json"
const REF_IMG_PATH: String   = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/.user_uploaded/media_1796731166122_cb10b00e.jpg"

## V2_BASE_OUT (opsional) mengalihkan hasil bake ke folder lain (staging/uji regresi); preview dilewati.
var out_base_dir: String = OS.get_environment("V2_BASE_OUT") if OS.get_environment("V2_BASE_OUT") != "" else "res://assets/rig_3d_v2/"

const OUT_VS_REF_5X: String = "/Users/herlambang/Documents/legend-lumina/docs/previews/human_doll_v2_35deg_clean_unlit.png"
const OUT_WALK_4X: String   = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/v2_2d_walk_strip_4x.png"
const OUT_RUN_4X: String    = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/v2_2d_run_strip_4x.png"

var CELL_W: int = 48
var CELL_H: int = 48
const SS: int = 3 # 3x3 supersampling (9 sub-piksel) agar tangan & kaki selalu tajam, solid, tidak blur/menipis saat bergerak!
const CAM_PITCH_RAD: float = deg_to_rad(35.0)
const CAM_SC: float = 1.14
var CAM_FOOT_Y: float = 43.0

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
	if OS.get_environment("ONLY_ACTIONS") == "1":
		CELL_W = 80
		CELL_H = 80
		CAM_FOOT_Y = 59.0
	print_rich("[b]bake_3d_to_2d_pixel_v2:[/b] Memuat mesh 3D organik V2...")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/rig_3d_v2"))
	if not _load_mesh():
		quit(1)
		return

	var angles5: Array[float] = [0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI]

	var only_actions: bool = (OS.get_environment("ONLY_ACTIONS") == "1")
	if not only_actions:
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
		idle_8.save_png(ProjectSettings.globalize_path(_sheet_path("idle")))

		# 2. Walk 8 frame x 8 arah
		var walk_n: int = 8
		var walk_8: Image = Image.create(CELL_W * walk_n, CELL_H * 8, false, Image.FORMAT_RGBA8)
		for ai: int in range(5):
			for fi: int in range(walk_n):
				var phase_t: float = (float(fi) / float(walk_n)) * TAU
				var im: Image = _render_frame(angles5[ai], phase_t, "walk")
				walk_8.blit_rect(im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
		_fill_mirrored_east_rows(walk_8, walk_n)
		walk_8.save_png(ProjectSettings.globalize_path(_sheet_path("walk")))

		# 3. Run 8 frame x 8 arah
		var run_n: int = 8
		var run_8: Image = Image.create(CELL_W * run_n, CELL_H * 8, false, Image.FORMAT_RGBA8)
		for ai: int in range(5):
			for fi: int in range(run_n):
				var phase_t: float = (float(fi) / float(run_n)) * TAU
				var im: Image = _render_frame(angles5[ai], phase_t, "run")
				run_8.blit_rect(im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
		_fill_mirrored_east_rows(run_8, run_n)
		run_8.save_png(ProjectSettings.globalize_path(_sheet_path("run")))

		# 4. Preview audit offline + 8 frame GIF jalan 8-arah serentak (4x nearest)
		if OS.get_environment("V2_BASE_OUT") == "":
			_save_vs_ref_preview(idle_f0_5)
			_save_strip_preview(walk_8, walk_n, 5, OUT_WALK_4X)
			_save_strip_preview(run_8, run_n, 5, OUT_RUN_4X)
			_save_walk_gif_frames(walk_8, walk_n)
		print_rich("[b]SELESAI bake_3d_to_2d_pixel_v2:[/b] Idle(%df), Walk(%df), Run(%df)" % [idle_n, walk_n, run_n])
	else:
		# 5 Animasi Aksi & Tempur 8-arah penuh (tanpa mirror cacat pada attack!)
		var angles8: Array[float] = [0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI, -PI * 0.75, -PI * 0.5, -PI * 0.25]
		var act_specs: Array = ActionMotion.bake_specs()
		for sp_var: Variant in act_specs:
			var sp: Array = sp_var as Array
			var aname: String = str(sp[0])
			var fn_cnt: int = int(sp[1])
			var sheet: Image = Image.create(CELL_W * fn_cnt, CELL_H * 8, false, Image.FORMAT_RGBA8)
			for ai: int in range(8):
				for fi: int in range(fn_cnt):
					var phase_t: float = (float(fi) / float(fn_cnt)) * TAU
					var im: Image = _render_frame(angles8[ai], phase_t, aname)
					sheet.blit_rect(im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
			sheet.save_png(ProjectSettings.globalize_path(_sheet_path(aname)))
			print_rich("  - Baked Base Action: [b]%s[/b] (%df x 8 dir)" % [aname, fn_cnt])
		print_rich("[b]SELESAI bake_3d_to_2d_pixel_v2 (ACTIONS)[/b]")
	quit(0)


func _sheet_path(anim: String) -> String:
	return out_base_dir + "human_doll_2d_v2_%s_8dir.png" % anim


func _save_walk_gif_frames(walk_8: Image, walk_n: int) -> void:
	var dir_path: String = "/tmp/v2_walk_gif"
	DirAccess.make_dir_recursive_absolute(dir_path)
	var sc: int = 4
	# 8 arah disusun 4 kolom x 2 baris (S, SW, W, NW di atas; N, NE, E, SE di bawah)
	for fi: int in range(walk_n):
		var frame_im: Image = Image.create(CELL_W * 4, CELL_H * 2, false, Image.FORMAT_RGBA8)
		frame_im.fill(Color("#1A1D29"))
		for di: int in range(8):
			var gx: int = di % 4
			var gy: int = di / 4
			var cell: Image = walk_8.get_region(Rect2i(fi * CELL_W, di * CELL_H, CELL_W, CELL_H))
			frame_im.blend_rect(cell, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(gx * CELL_W, gy * CELL_H))
		frame_im.resize(CELL_W * 4 * sc, CELL_H * 2 * sc, Image.INTERPOLATE_NEAREST)
		frame_im.save_png("%s/walk_%02d.png" % [dir_path, fi + 1])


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
		_faces_part[i] = BakeRig.hand_part(int(fc[7]), _faces_i.slice(i * 4, i * 4 + 4), _verts_pos, _verts_b0)
	_verts_pos = BakeRig.enlarge_extremities(_verts_pos, _verts_b0)
	print_rich("  - Loaded V2 mesh: [b]%d[/b] verts, [b]%d[/b] quads" % [nv, nf])
	return true


func _compute_skin_transforms(t: float, anim: String) -> Array[Transform3D]:
	if ActionMotion.is_pose(anim):
		return ActionMotion.transforms(t, anim, _bind_piv, MESH_JSON_PATH)
	return BakeRig.loco_transforms(t, anim, _bind_piv)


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
	var cp: float = cos(CAM_PITCH_RAD)
	var sp_p: float = sin(CAM_PITCH_RAD)
	for i: int in range(nv):
		var p: Vector3 = _verts_pos[i]
		var w0: float = _verts_w0[i]
		var w1: float = _verts_w1[i]
		var sp: Vector3 = s_tr[_verts_b0[i]] * p
		if w1 > 0.001:
			sp = sp * w0 + (s_tr[_verts_b1[i]] * p) * w1
		var rx: float = sp.x * cy - sp.z * sy
		var rz: float = sp.x * sy + sp.z * cy
		# Kamera orthogonal miring ke bawah 35 derajat:
		var py_cam: float = sp.y * cp - rz * sp_p
		var pz_cam: float = sp.y * sp_p + rz * cp
		cam_v[i] = Vector3(rx, py_cam, pz_cam)

	# Abaikan 3D lighting (unlit flat-clean) agar model bersih, less shadow, & nol kesan blur!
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
	var foot_y_s: float = CAM_FOOT_Y * float(SS)
	var sc_s: float = CAM_SC * float(SS)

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

		_raster_toon_tri(p0, p1, p2, part_id, sw, sh, zbuf, cbuf, pbuf)
		if i3 != i2:
			_raster_toon_tri(p0, p2, p3, part_id, sw, sh, zbuf, cbuf, pbuf)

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

	# Bersihkan piksel duri 1px nyasar (kecuali telinga part_id=6 & kaki py>=41) sebelum anatomi, mata & outline!
	_prune_1px_spurs(g_col, g_part, g_z)
	_apply_anatomy_shading(g_col, g_part, s_tr, yaw)
	if ActionMotion.uses_rotated_eyes(anim):
		_stamp_rotated_eyes(g_col, g_part, s_tr[1], yaw)
	else:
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

	# A. Selective Internal 1px Lineart & Depth Creases (jiwa gaya pixel art referensi!)
	for py: int in range(1, CELL_H - 1):
		for px: int in range(1, CELL_W - 1):
			var gi: int = py * CELL_W + px
			var c_here: int = g_col[gi]
			if c_here == 0 or c_here >= 5:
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
				if p_nb >= 7 and p_here < 7:
					# Kepalan (7/8): garis pergelangan tipis di lengannya sendiri, garis tegas di bagian tubuh
					# lain di belakangnya (garis ada di piksel belakang, jadi kepalan tidak mengecil).
					if p_here == p_nb - BakeRig.HAND_PART_OFFSET:
						is_crease = true
					elif z_nb > z_here - 0.3:
						is_strong_crease = true
				if p_nb != p_here:
					# 1. Garis dagu memisahkan kepala (1) dari leher/torso (0)
					if yaw <= PI * 0.60 and p_nb == 1 and p_here == 0 and nb.y == -1 and z_nb > z_here + 0.08:
						is_strong_crease = true
					# 2. Garis gelap tegas pemisah lengan (2/3) vs pinggang/torso (0) mulai dari ketiak (py >= 21) — hanya bila lengan sejajar/di depan!
					elif (p_nb == 2 or p_nb == 3) and p_here == 0 and nb.y == 0 and py >= 21 and z_nb > z_here - 0.65:
						is_strong_crease = true
					# 3. Lengan melintas di depan torso/kaki pada SW/W/NW/Walk -> tepi dalam tegas
					elif (p_nb == 2 or p_nb == 3) and (p_here == 0 or p_here == 4 or p_here == 5) and py >= 22 and z_nb > z_here + 0.75:
						is_strong_crease = true
					elif (p_here == 2 or p_here == 3) and p_nb == 0 and py >= 23 and z_nb > z_here + 0.85:
						is_crease = true
					# 4. Telinga di SW/W/NW digambar kurva C halus lewat _apply_anatomy_shading (bukan 1 titik hitam kaku!)
					elif p_here == 6 and p_nb == 1 and yaw >= 0.45 and yaw <= PI - 0.45 and nb.x == -1 and py >= 11 and py <= 13:
						pass
					# 5. Garis pemisah antar kaki kiri (4) & kanan (5) saat bersilangan atau berdekatan
					elif ((p_nb == 4 and p_here == 5) or (p_nb == 5 and p_here == 4)) and z_nb > z_here + 0.75:
						is_strong_crease = true
			if is_strong_crease:
				out_col[gi] = 5
			elif is_crease:
				out_col[gi] = 4

	# B. Outer 1-Pixel Crisp Silhouette Outline (tanpa menimpa kelopak mata)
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


func _raster_toon_tri(p0: Vector3, p1: Vector3, p2: Vector3, part_id: int, sw: int, sh: int, zbuf: PackedFloat32Array, cbuf: PackedInt32Array, pbuf: PackedInt32Array) -> void:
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
					cbuf[idx] = 2 # Unlit flat clean PAL_SKIN_MID (nol 3D lighting, nol shadow tepi!)
					pbuf[idx] = part_id


func _prune_1px_spurs(g_col: PackedInt32Array, g_part: PackedInt32Array, g_z: PackedFloat32Array) -> void:
	# Hapus piksel 1px terisolasi yang hanya punya <= 1 tetangga ortogonal (menghilangkan jambul/duri betis 1px!)
	var to_clear: Array[int] = []
	for py: int in range(1, CELL_H - 1):
		for px: int in range(1, CELL_W - 1):
			var gi: int = py * CELL_W + px
			if g_col[gi] == 0:
				continue
			# Jangan pangkas telinga (part_id=6), kepalan (7/8), atau area telapak kaki (py >= 41)
			if g_part[gi] >= 6 or py >= 41:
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


## Pass Pixel-Art Anatomy Shading berbasis proyeksi tulang 3D (ikut bergerak mulus di Idle, Walk, & Run!).
## Menggambar garis-garis lekukan tubuh otentik persis referensi:
## selangka V-curve, otot dada, rusuk/pinggang, garis perut+pusar, V-panggul, belikat, tulang belakang, bokong bulat (), lutut, & kurva C telinga!
func _apply_anatomy_shading(g_col: PackedInt32Array, g_part: PackedInt32Array, s_tr: Array[Transform3D], yaw: float) -> void:
	var cy: float = cos(yaw)
	var sy: float = sin(yaw)
	var cp: float = cos(CAM_PITCH_RAD)
	var sp_p: float = sin(CAM_PITCH_RAD)

	# Helper proyeksi titik 3D dari tulang tertentu ke piksel 2D (48x48) pada kamera orthogonal 35 deg
	var proj := func(bone_idx: int, local_p: Vector3) -> Vector2i:
		var wp: Vector3 = s_tr[bone_idx] * local_p
		var rx: float = wp.x * cy - wp.z * sy
		var rz: float = wp.x * sy + wp.z * cy
		var py_cam: float = wp.y * cp - rz * sp_p
		return Vector2i(int(roundf(float(CELL_W) * 0.5 + rx * CAM_SC)), int(roundf(CAM_FOOT_Y - py_cam * CAM_SC)))

	var set_if_part := func(pt: Vector2i, want_part: int, col_idx: int) -> void:
		if pt.x < 1 or pt.x >= CELL_W - 1 or pt.y < 1 or pt.y >= CELL_H - 1:
			return
		var gi: int = pt.y * CELL_W + pt.x
		if g_col[gi] > 0 and (want_part < 0 or g_part[gi] == want_part):
			g_col[gi] = col_idx

	# 0. Kurva telinga tipis pada profil W (agar telinga tetap terbaca bersih)
	if yaw >= 1.15 and yaw <= 2.00:
		var ear_p: Vector2i = proj.call(1, Vector3(5.0, 31.4, -0.82))
		set_if_part.call(Vector2i(ear_p.x + 1, ear_p.y), -1, 3)

	# 1. Aksen bayangan leher super tipis (1 baris saja tepat di bawah dagu, less shadow!)
	if yaw < PI * 0.62:
		var neck_p: Vector2i = proj.call(0, Vector3(0.0, 25.3, 1.5))
		for dx: int in range(-1, 2):
			set_if_part.call(Vector2i(neck_p.x + dx, neck_p.y), 0, 3)


func _stamp_rotated_eyes(g_col: PackedInt32Array, g_part: PackedInt32Array, head_tr: Transform3D, yaw: float) -> void:
	if head_tr.basis.y.y > 0.97:
		_stamp_consistent_eyes(g_col, g_part, head_tr, yaw)
		return
	var cy: float = cos(yaw)
	var sy: float = sin(yaw)
	var cp: float = cos(CAM_PITCH_RAD)
	var sp: float = sin(CAM_PITCH_RAD)
	var face: Vector3 = head_tr.basis * Vector3(0.0, 0.0, 1.0)
	var visible_dot: float = face.y * sp + (face.x * sy + face.z * cy) * cp
	if visible_dot < 0.3:
		return
	# Piksel wajah ikut sumbu kepala, bukan ditempel ulang di bawah kotak kepala.
	for eye_x: float in [-2.0, 2.0]:
		for dy: int in range(3):
			for dx: int in range(2):
				var v: Vector3 = head_tr * Vector3(eye_x + (float(dx) - 0.5) * 0.8, 32.2 - float(dy) * 0.85, 3.4)
				var px: int = roundi(float(CELL_W) * 0.5 + (v.x * cy - v.z * sy) * CAM_SC)
				var py: int = roundi(CAM_FOOT_Y - (v.y * cp - (v.x * sy + v.z * cy) * sp) * CAM_SC)
				if px >= 0 and px < CELL_W and py >= 0 and py < CELL_H:
					var gi: int = py * CELL_W + px
					if g_col[gi] > 0 and g_part[gi] == 1:
						g_col[gi] = 9 if dy == 0 else (8 if dx == 1 else 6)


func _stamp_consistent_eyes(g_col: PackedInt32Array, g_part: PackedInt32Array, head_tr: Transform3D, yaw: float) -> void:
	if absf(yaw) > PI * 0.58:
		return
	var cy: float = cos(yaw)
	var sy: float = sin(yaw)
	var cp: float = cos(CAM_PITCH_RAD)
	var sp_p: float = sin(CAM_PITCH_RAD)
	var h_ref: Vector3 = head_tr * Vector3(0.0, 31.15, 0.0)
	var h_rx: float = h_ref.x * cy - h_ref.z * sy
	var h_rz: float = h_ref.x * sy + h_ref.z * cy
	var h_py: float = h_ref.y * cp - h_rz * sp_p
	var cx: int = int(roundf(float(CELL_W) * 0.5 + h_rx * CAM_SC))

	# Kunci posisi vertikal mata (ey) langsung ke bounding box piksel kepala aktual (part_id == 1)
	# Pada sudut 35 deg, ubun-ubun lebih luas di atas mata sehingga mata diukur tepat dari dagu (head_bot_y - 3)!
	var head_top_y: int = CELL_H
	var head_bot_y: int = -1
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var gi: int = py * CELL_W + px
			if g_col[gi] > 0 and g_part[gi] == 1:
				if py < head_top_y:
					head_top_y = py
				if py > head_bot_y:
					head_bot_y = py
	var ey: int = int(roundf(CAM_FOOT_Y - h_py * CAM_SC))
	if head_top_y < CELL_H and head_bot_y >= head_top_y:
		ey = head_bot_y - 3

	# Mata 4-px tinggi (termasuk garis kelopak gelap col 5 di dy=-2!) persis karakter JRPG referensi:
	# - S: jembatan hidung 2 px bersih di tengah (x=cx-1, cx), mata kiri (cx-3,cx-2) & kanan (cx+1,cx+2) 100% simetris!
	# - SW: kedua mata menatap serong kiri natural dengan kelopak atas tegas
	# - W: mata profil samping tajam 4 px dengan kelopak atas tegas
	var stamps: Array = []
	if absf(yaw) < 0.30:
		stamps = [
			[-3, -2, 5], [-2, -2, 5],   [1, -2, 5], [2, -2, 5], # kelopak mata gelap atas
			[-3, -1, 6], [-2, -1, 9],   [1, -1, 9], [2, -1, 6], # atas iris (biru tua dalam + sklera luar)
			[-3,  0, 6], [-2,  0, 8],   [1,  0, 8], [2,  0, 6], # tengah iris (biru cerah)
			[-3,  1, 7], [-2,  1, 8],   [1,  1, 8], [2,  1, 7], # bawah iris
		]
	elif absf(yaw) < 1.15:
		stamps = [
			[-4, -2, 5], [-3, -2, 5],   [-1, -2, 5], [0, -2, 5],
			[-4, -1, 9], [-3, -1, 6],   [-1, -1, 9], [0, -1, 6],
			[-4,  0, 8], [-3,  0, 6],   [-1,  0, 8], [0,  0, 6],
			[-4,  1, 8], [-3,  1, 7],   [-1,  1, 8], [0,  1, 7],
		]
	else:
		stamps = [
			[-4, -2, 5], [-3, -2, 5],
			[-4, -1, 9], [-3, -1, 6],
			[-4,  0, 8], [-3,  0, 6],
			[-4,  1, 8], [-3,  1, 7],
		]

	for st_var: Variant in stamps:
		var st: Array = st_var as Array
		var px: int = cx + (-int(st[0]) - 1 if yaw < 0.0 else int(st[0]))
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

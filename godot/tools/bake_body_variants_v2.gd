@tool
extends SceneTree
## Body Archetypes, Skin Tones & Face Styles Baker (V2 — 35° Orthogonal)
## 100% Static-Typed GDScript (0 file Python).
## Membake 6 tipe tubuh (normal, athletic, slim, child, heavy, hulking) x Idle(4f)/Walk(8f) x 8 arah
## ke res://assets/rig_3d_v2/bodies/ + 4 warna kulit (light, peach, tan, deep)
## + 6 gaya wajah (default, sharp, cute, glasses, mustache, beard) + showcase & GIF!

const MESH_JSON_PATH: String = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/human_doll_3d_v2_data.json"
const OUT_BODIES_DIR: String = "res://assets/rig_3d_v2/bodies/"
const LAYERS_DIR: String = "res://assets/rig_3d_v2/layers/"
const OUT_VARIETY_PNG: String = "/Users/herlambang/Documents/legend-lumina/docs/previews/v2_character_variety_35deg.png"
const GIF_FRAMES_DIR: String = "/tmp/v2_body_var_gif"

const CELL_W: int = 48
const CELL_H: int = 48
const SS: int = 3
const CAM_PITCH_RAD: float = deg_to_rad(35.0)
const CAM_SC: float = 1.14
const CAM_FOOT_Y: float = 43.0

# 4 Palet Warna Kulit: [HI, MID, SH, LINE_IN, LINE_OUT]
const SKIN_TONES: Dictionary = {
	"light": [Color("#FFF0D8"), Color("#FAD6B4"), Color("#D69672"), Color("#824C36"), Color("#542C1C")],
	"peach": [Color("#FCE4BC"), Color("#F6C498"), Color("#D4865E"), Color("#73402C"), Color("#542C1C")],
	"tan":   [Color("#E8BA88"), Color("#CE9260"), Color("#9C6038"), Color("#5C321E"), Color("#3E1E14")],
	"deep":  [Color("#B87E56"), Color("#925A38"), Color("#683820"), Color("#402014"), Color("#2A140E")],
}

const PAL_EYE_W1: Color = Color("#E8F2FA")
const PAL_EYE_W2: Color = Color("#B4D4EA")
const PAL_EYE_B1: Color = Color("#1E80BC")
const PAL_EYE_B2: Color = Color("#14526C")

# 6 Archetype Tipe Tubuh: [torso_x, arm_scale, leg_x, body_y, head_scale, arm_x_off]
const BODY_SPECS: Dictionary = {
	"normal":   [1.00, 1.00, 1.00, 1.00, 1.00, 0.00],
	"athletic": [1.16, 1.16, 1.08, 1.05, 0.96, 0.55],
	"slim":     [0.88, 0.90, 0.92, 1.03, 0.98, -0.35],
	"child":    [0.86, 0.86, 0.86, 0.74, 0.95, -0.30],
	"heavy":    [1.14, 1.24, 1.12, 1.05, 0.94, 0.65],
	"hulking":  [1.18, 1.34, 1.16, 1.08, 0.90, 0.85],
}

var _base_piv: Array[Vector3] = []
var _base_pos: Array[Vector3] = []
var _base_b0: PackedInt32Array = PackedInt32Array()
var _base_w0: PackedFloat32Array = PackedFloat32Array()
var _base_b1: PackedInt32Array = PackedInt32Array()
var _base_w1: PackedFloat32Array = PackedFloat32Array()
var _base_part: PackedInt32Array = PackedInt32Array()
var _faces_i: PackedInt32Array = PackedInt32Array()
var _faces_part: PackedInt32Array = PackedInt32Array()

func _init() -> void:
	var all_bodies: Array[String] = ["normal", "athletic", "slim", "child", "heavy", "hulking"]
	var only_env: String = OS.get_environment("ONLY_BODIES").strip_edges()
	var target_bodies: Array[String] = []
	if only_env.is_empty():
		target_bodies = all_bodies
	else:
		for tok: String in only_env.split(",", false):
			var b: String = tok.strip_edges()
			if BODY_SPECS.has(b):
				target_bodies.append(b)
			else:
				push_warning("bake_body_variants_v2: tipe tubuh tidak dikenal di ONLY_BODIES: %s" % b)
		if target_bodies.is_empty():
			push_error("bake_body_variants_v2: ONLY_BODIES tidak berisi tipe tubuh valid: %s" % only_env)
			quit(1)
			return

	print_rich("[b]bake_body_variants_v2:[/b] Membake %d tipe tubuh (%s) + 4 warna kulit + 6 gaya wajah (35 deg)..." % [target_bodies.size(), ", ".join(target_bodies)])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_BODIES_DIR))
	if not _load_mesh():
		quit(1)
		return

	var body_sheets_idle: Dictionary = {}
	var body_sheets_walk: Dictionary = {}
	for bname: String in target_bodies:
		var res_var: Dictionary = _build_deformed_body(bname)
		var b_idle: Image = _bake_body_anim(res_var, "idle", 4, "peach", "default")
		var b_walk: Image = _bake_body_anim(res_var, "walk", 8, "peach", "default")
		b_idle.save_png(ProjectSettings.globalize_path(OUT_BODIES_DIR + "body_%s_idle_8dir.png" % bname))
		b_walk.save_png(ProjectSettings.globalize_path(OUT_BODIES_DIR + "body_%s_walk_8dir.png" % bname))
		body_sheets_idle[bname] = res_var
		body_sheets_walk[bname] = b_walk
		var hdy: int = int(res_var["head_dy"])
		var bb_i: Vector4i = _measure_cell_bounds(b_idle, 4)
		var bb_w: Vector4i = _measure_cell_bounds(b_walk, 8)
		print_rich("  - Baked body archetype: [b]%s[/b] (Idle 4f + Walk 8f x 8 dir, head_dy=%d, idle_bbox=[%d..%d, %d..%d], walk_bbox=[%d..%d, %d..%d])" % [
			bname, hdy, bb_i.x, bb_i.z, bb_i.y, bb_i.w, bb_w.x, bb_w.z, bb_w.y, bb_w.w
		])

	if only_env.is_empty():
		_render_variety_showcase(body_sheets_idle)
		_render_body_variants_walk_gif(body_sheets_idle)
	else:
		print_rich("  - ONLY_BODIES aktif ([b]%s[/b]): lewati showcase & GIF." % only_env)
	print_rich("[b]SELESAI bake_body_variants_v2[/b]")
	quit(0)


func _measure_cell_bounds(sheet: Image, fn_cnt: int) -> Vector4i:
	var min_x: int = CELL_W
	var min_y: int = CELL_H
	var max_x: int = -1
	var max_y: int = -1
	for row: int in range(8):
		for col: int in range(fn_cnt):
			var ox: int = col * CELL_W
			var oy: int = row * CELL_H
			for y: int in range(CELL_H):
				for x: int in range(CELL_W):
					if sheet.get_pixel(ox + x, oy + y).a > 0.01:
						if x < min_x: min_x = x
						if y < min_y: min_y = y
						if x > max_x: max_x = x
						if y > max_y: max_y = y
	return Vector4i(min_x, min_y, max_x, max_y)


func _load_mesh() -> bool:
	var f: FileAccess = FileAccess.open(MESH_JSON_PATH, FileAccess.READ)
	if f == null:
		push_error("Gagal buka JSON mesh V2: %s" % MESH_JSON_PATH)
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return false
	var d: Dictionary = parsed as Dictionary
	var pivs: Array = d["pivots"] as Array
	_base_piv.clear()
	for p_var: Variant in pivs:
		var pa: Array = p_var as Array
		_base_piv.append(Vector3(float(pa[0]), float(pa[1]), float(pa[2])))
	var vs: Array = d["verts"] as Array
	var nv: int = vs.size()
	_base_pos.resize(nv)
	_base_b0.resize(nv); _base_w0.resize(nv)
	_base_b1.resize(nv); _base_w1.resize(nv)
	_base_part.resize(nv)
	for i: int in range(nv):
		var v: Array = vs[i] as Array
		_base_pos[i] = Vector3(float(v[0]), float(v[1]), float(v[2]))
		_base_b0[i] = int(v[3]); _base_w0[i] = float(v[4])
		_base_b1[i] = int(v[5]); _base_w1[i] = float(v[6])
		_base_part[i] = int(v[7])
	var fs: Array = d["faces"] as Array
	var nf: int = fs.size()
	_faces_i.resize(nf * 4)
	_faces_part.resize(nf)
	for i: int in range(nf):
		var fc: Array = fs[i] as Array
		_faces_i[i * 4 + 0] = int(fc[0]); _faces_i[i * 4 + 1] = int(fc[1])
		_faces_i[i * 4 + 2] = int(fc[2]); _faces_i[i * 4 + 3] = int(fc[3])
		_faces_part[i] = int(fc[7])
	return true


func _build_deformed_body(bname: String) -> Dictionary:
	var sp: Array = BODY_SPECS[bname] as Array
	var tx: float = float(sp[0])
	var arm_s: float = float(sp[1])
	var lx: float = float(sp[2])
	var by: float = float(sp[3])
	var hs: float = float(sp[4])
	var arm_off: float = float(sp[5])

	var neck_y_orig: float = _base_piv[1].y
	var neck_y_new: float = neck_y_orig * by

	var pivs: Array[Vector3] = []
	pivs.resize(10)
	for i: int in range(10):
		var bp: Vector3 = _base_piv[i]
		if i == 1:
			pivs[i] = Vector3(bp.x, neck_y_new, bp.z)
		elif i == 2 or i == 3:
			pivs[i] = Vector3(bp.x * tx - arm_off, bp.y * by, bp.z)
		elif i == 4 or i == 5:
			pivs[i] = Vector3(bp.x * tx + arm_off, bp.y * by, bp.z)
		elif i >= 6:
			pivs[i] = Vector3(bp.x * lx, bp.y * by, bp.z)
		else:
			pivs[i] = Vector3(bp.x, bp.y * by, bp.z)

	var nv: int = _base_pos.size()
	var pos: Array[Vector3] = []
	pos.resize(nv)
	for i: int in range(nv):
		var p: Vector3 = _base_pos[i]
		var pid: int = _base_part[i]
		if pid == 1 or pid == 6:
			# Kepala & telinga: skalakan dari pivot leher agar tetap imut & proporsional
			var rel: Vector3 = p - Vector3(0.0, neck_y_orig, 0.0)
			pos[i] = Vector3(rel.x * hs, neck_y_new + rel.y * hs, rel.z * hs)
		elif pid == 2 or pid == 3:
			var sgn: float = -1.0 if pid == 2 else 1.0
			var piv_orig: Vector3 = _base_piv[2 if pid == 2 else 4]
			var rel_a: Vector3 = p - piv_orig
			pos[i] = Vector3(piv_orig.x * tx + sgn * arm_off + rel_a.x * arm_s, (piv_orig.y + rel_a.y) * by, piv_orig.z + rel_a.z * arm_s)
		elif pid == 4 or pid == 5:
			var piv_l: Vector3 = _base_piv[6 if pid == 4 else 8]
			var rel_l: Vector3 = p - piv_l
			pos[i] = Vector3(piv_l.x * lx + rel_l.x * lx, p.y * by, p.z * lx)
		else:
			pos[i] = Vector3(p.x * tx, p.y * by, p.z * lerpf(1.0, tx, 0.5))

	return {"pivs": pivs, "pos": pos, "head_dy": int(roundf((neck_y_orig - neck_y_new) * cos(CAM_PITCH_RAD) * CAM_SC)), "name": bname}


func _compute_skin_transforms(pivs: Array[Vector3], t: float, anim: String) -> Array[Transform3D]:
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
		bob_y = br * 0.52
		arm_lx = br * 0.04; arm_rx = br * 0.04
		arm_lz = -br * 0.03; arm_rz = br * 0.03
		elb_lx = -0.06 - maxf(0.0, br) * 0.04
		elb_rx = -0.06 - maxf(0.0, br) * 0.04
	elif anim == "walk":
		var s: float = sin(t); var c: float = cos(t)
		bob_y = absf(c) * 1.15 - 0.45
		torso_pitch = 0.07; torso_twist = s * 0.11; head_pitch = -0.04
		leg_lx = -s * 0.48; leg_rx = s * 0.48
		knee_lx = maxf(0.0, c) * 0.56 + maxf(0.0, -s) * 0.10
		knee_rx = maxf(0.0, -c) * 0.56 + maxf(0.0, s) * 0.10
		arm_lx = s * 0.42; arm_rx = -s * 0.42
		arm_lz = -0.03; arm_rz = 0.03
		elb_lx = -0.16 - maxf(0.0, -s) * 0.24
		elb_rx = -0.16 - maxf(0.0, s) * 0.24

	var m_root: Transform3D = Transform3D(Basis.IDENTITY, Vector3(0.0, pivs[0].y + bob_y, 0.0))
	var w_tr: Array[Transform3D] = []
	w_tr.resize(10)
	w_tr[0] = m_root * Transform3D(Basis(Vector3.UP, torso_twist) * Basis(Vector3.RIGHT, torso_pitch), Vector3.ZERO)
	w_tr[1] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, head_pitch), pivs[1] - pivs[0])
	w_tr[2] = w_tr[0] * Transform3D(Basis(Vector3.FORWARD, arm_lz) * Basis(Vector3.RIGHT, arm_lx), pivs[2] - pivs[0])
	w_tr[3] = w_tr[2] * Transform3D(Basis(Vector3.RIGHT, elb_lx), pivs[3] - pivs[2])
	w_tr[4] = w_tr[0] * Transform3D(Basis(Vector3.FORWARD, arm_rz) * Basis(Vector3.RIGHT, arm_rx), pivs[4] - pivs[0])
	w_tr[5] = w_tr[4] * Transform3D(Basis(Vector3.RIGHT, elb_rx), pivs[5] - pivs[4])
	w_tr[6] = m_root * Transform3D(Basis(Vector3.RIGHT, leg_lx), pivs[6] - pivs[0])
	w_tr[7] = w_tr[6] * Transform3D(Basis(Vector3.RIGHT, knee_lx), pivs[7] - pivs[6])
	w_tr[8] = m_root * Transform3D(Basis(Vector3.RIGHT, leg_rx), pivs[8] - pivs[0])
	w_tr[9] = w_tr[8] * Transform3D(Basis(Vector3.RIGHT, knee_rx), pivs[9] - pivs[8])

	var s_tr: Array[Transform3D] = []
	s_tr.resize(10)
	for i: int in range(10):
		s_tr[i] = w_tr[i] * Transform3D(Basis.IDENTITY, -pivs[i])
	return s_tr


func _bake_body_anim(body_d: Dictionary, anim: String, fn_cnt: int, skin_tone: String, face_style: String) -> Image:
	var angles5: Array[float] = [0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI]
	var sheet: Image = Image.create(CELL_W * fn_cnt, CELL_H * 8, false, Image.FORMAT_RGBA8)
	for ai: int in range(5):
		for fi: int in range(fn_cnt):
			var phase_t: float = (float(fi) / float(fn_cnt)) * TAU
			var im: Image = _render_body_frame(body_d, angles5[ai], phase_t, anim, skin_tone, face_style)
			if anim == "idle" and (ai == 0 or ai == 4):
				_enforce_lr_symmetry(im)
			sheet.blit_rect(im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, ai * CELL_H))
	for pr: Vector2i in [Vector2i(3, 5), Vector2i(2, 6), Vector2i(1, 7)]:
		for fi: int in range(fn_cnt):
			var cell: Image = sheet.get_region(Rect2i(fi * CELL_W, pr.x * CELL_H, CELL_W, CELL_H))
			cell.flip_x()
			sheet.blit_rect(cell, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(fi * CELL_W, pr.y * CELL_H))
	return sheet


func _render_body_frame(body_d: Dictionary, yaw: float, t: float, anim: String, skin_tone: String, face_style: String) -> Image:
	var pivs: Array[Vector3] = body_d["pivs"] as Array[Vector3]
	var vpos: Array[Vector3] = body_d["pos"] as Array[Vector3]
	var s_tr: Array[Transform3D] = _compute_skin_transforms(pivs, t, anim)
	var nv: int = vpos.size()
	var cam_v: Array[Vector3] = []
	cam_v.resize(nv)
	var cy: float = cos(yaw); var sy: float = sin(yaw)
	var cp: float = cos(CAM_PITCH_RAD); var sp_p: float = sin(CAM_PITCH_RAD)
	for i: int in range(nv):
		var p: Vector3 = vpos[i]
		var sp: Vector3 = s_tr[_base_b0[i]] * p
		if _base_w1[i] > 0.001:
			sp = sp * _base_w0[i] + (s_tr[_base_b1[i]] * p) * _base_w1[i]
		var rx: float = sp.x * cy - sp.z * sy
		var rz: float = sp.x * sy + sp.z * cy
		cam_v[i] = Vector3(rx, sp.y * cp - rz * sp_p, sp.y * sp_p + rz * cp)

	# Vertex normals
	var nrms: Array[Vector3] = []
	nrms.resize(nv)
	for i: int in range(nv): nrms[i] = Vector3.ZERO
	var nf: int = _faces_part.size()
	for fi: int in range(nf):
		var i0: int = _faces_i[fi * 4 + 0]; var i1: int = _faces_i[fi * 4 + 1]
		var i2: int = _faces_i[fi * 4 + 2]; var i3: int = _faces_i[fi * 4 + 3]
		var fn: Vector3 = (cam_v[i1] - cam_v[i0]).cross(cam_v[i3] - cam_v[i0]) if i3 != i2 else (cam_v[i1] - cam_v[i0]).cross(cam_v[i2] - cam_v[i0])
		nrms[i0] += fn; nrms[i1] += fn; nrms[i2] += fn
		if i3 != i2: nrms[i3] += fn
	for i: int in range(nv):
		var l: float = nrms[i].length()
		nrms[i] = (nrms[i] / l) if l > 1e-6 else Vector3.FORWARD

	var is_sn: bool = (yaw < 0.15) or (yaw > PI - 0.15)
	var light_dir: Vector3 = Vector3(0.0, 0.18, 0.98).normalized() if is_sn else Vector3(-0.22, 0.22, 0.95).normalized()
	var v_ndl: PackedFloat32Array = PackedFloat32Array()
	v_ndl.resize(nv)
	for i: int in range(nv): v_ndl[i] = clampf(nrms[i].dot(light_dir), 0.0, 1.0)

	var sw: int = CELL_W * SS; var sh: int = CELL_H * SS; var sz: int = sw * sh
	var zbuf: PackedFloat32Array = PackedFloat32Array(); zbuf.resize(sz)
	var cbuf: PackedInt32Array = PackedInt32Array(); cbuf.resize(sz)
	var pbuf: PackedInt32Array = PackedInt32Array(); pbuf.resize(sz)
	for k: int in range(sz):
		zbuf[k] = -1e9; cbuf[k] = 0; pbuf[k] = -1

	var cx_s: float = float(CELL_W) * 0.5 * float(SS)
	var foot_y_s: float = CAM_FOOT_Y * float(SS)
	var sc_s: float = CAM_SC * float(SS)
	for fi: int in range(nf):
		var i0: int = _faces_i[fi * 4 + 0]; var i1: int = _faces_i[fi * 4 + 1]
		var i2: int = _faces_i[fi * 4 + 2]; var i3: int = _faces_i[fi * 4 + 3]
		var v0: Vector3 = cam_v[i0]; var v1: Vector3 = cam_v[i1]; var v2: Vector3 = cam_v[i2]; var v3: Vector3 = cam_v[i3]
		var fn: Vector3 = (v1 - v0).cross(v3 - v0) if i3 != i2 else (v1 - v0).cross(v2 - v0)
		if fn.z <= 0.0: continue
		var pid: int = _faces_part[fi]
		var p0: Vector3 = Vector3(cx_s + v0.x * sc_s, foot_y_s - v0.y * sc_s, v0.z)
		var p1: Vector3 = Vector3(cx_s + v1.x * sc_s, foot_y_s - v1.y * sc_s, v1.z)
		var p2: Vector3 = Vector3(cx_s + v2.x * sc_s, foot_y_s - v2.y * sc_s, v2.z)
		var p3: Vector3 = Vector3(cx_s + v3.x * sc_s, foot_y_s - v3.y * sc_s, v3.z)
		_raster_tri(p0, p1, p2, v_ndl[i0], v_ndl[i1], v_ndl[i2], pid, sw, sh, zbuf, cbuf, pbuf)
		if i3 != i2:
			_raster_tri(p0, p2, p3, v_ndl[i0], v_ndl[i2], v_ndl[i3], pid, sw, sh, zbuf, cbuf, pbuf)

	var g_col: PackedInt32Array = PackedInt32Array(); g_col.resize(CELL_W * CELL_H)
	var g_part: PackedInt32Array = PackedInt32Array(); g_part.resize(CELL_W * CELL_H)
	var g_z: PackedFloat32Array = PackedFloat32Array(); g_z.resize(CELL_W * CELL_H)
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var gi: int = py * CELL_W + px
			var best_z: float = -1e9; var best_c: int = 0; var best_p: int = -1; var cnt: int = 0
			for oy: int in range(SS):
				for ox: int in range(SS):
					var si: int = (py * SS + oy) * sw + (px * SS + ox)
					if cbuf[si] > 0:
						cnt += 1
						if zbuf[si] > best_z:
							best_z = zbuf[si]; best_c = cbuf[si]; best_p = pbuf[si]
			if cnt >= 4:
				g_col[gi] = best_c; g_part[gi] = best_p; g_z[gi] = best_z
			else:
				g_col[gi] = 0; g_part[gi] = -1; g_z[gi] = -1e9

	_stamp_face_style(g_col, g_part, yaw, face_style)

	var out_col: PackedInt32Array = g_col.duplicate()
	# Selective internal creases (dagu, lengan-torso, kaki-kaki)
	for py: int in range(1, CELL_H - 1):
		for px: int in range(1, CELL_W - 1):
			var gi: int = py * CELL_W + px
			if g_col[gi] == 0 or g_col[gi] >= 5: continue
			var p_here: int = g_part[gi]; var z_here: float = g_z[gi]
			for nb: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
				var ni: int = (py + nb.y) * CELL_W + (px + nb.x)
				if g_col[ni] == 0: continue
				var p_nb: int = g_part[ni]; var z_nb: float = g_z[ni]
				if p_nb != p_here:
					if yaw <= PI * 0.60 and p_nb == 1 and p_here == 0 and nb.y == -1 and z_nb > z_here + 0.08:
						out_col[gi] = 5
					elif (p_nb == 2 or p_nb == 3) and p_here == 0 and nb.y == 0 and z_nb > z_here - 0.65:
						out_col[gi] = 5
					elif ((p_nb == 4 and p_here == 5) or (p_nb == 5 and p_here == 4)) and z_nb > z_here + 0.75:
						out_col[gi] = 5

	# Outer 1-px outline
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var gi: int = py * CELL_W + px
			if g_col[gi] != 0: continue
			var touch: bool = false
			if px > 0 and g_col[gi - 1] != 0: touch = true
			elif px < CELL_W - 1 and g_col[gi + 1] != 0: touch = true
			elif py > 0 and g_col[gi - CELL_W] != 0: touch = true
			elif py < CELL_H - 1 and g_col[gi + CELL_W] != 0: touch = true
			if touch: out_col[gi] = 5

	var sk: Array = SKIN_TONES.get(skin_tone, SKIN_TONES["peach"]) as Array
	var pal: Array[Color] = [
		Color(0, 0, 0, 0),
		sk[0] as Color, sk[1] as Color, sk[2] as Color, sk[3] as Color, sk[4] as Color,
		PAL_EYE_W1, PAL_EYE_W2, PAL_EYE_B1, PAL_EYE_B2,
		Color("#78523A"), # 10: facial hair mid (mustache/beard)
		Color("#4C3020"), # 11: facial hair dark / glasses frame
		Color("#A8E0F8"), # 12: glasses lens glint
	]
	var im: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var ci: int = out_col[py * CELL_W + px]
			if ci > 0: im.set_pixel(px, py, pal[ci])
	return im


func _raster_tri(p0: Vector3, p1: Vector3, p2: Vector3, l0: float, l1: float, l2: float, pid: int, sw: int, sh: int, zbuf: PackedFloat32Array, cbuf: PackedInt32Array, pbuf: PackedInt32Array) -> void:
	var min_x: int = clampi(int(floorf(minf(p0.x, minf(p1.x, p2.x)))), 0, sw - 1)
	var max_x: int = clampi(int(ceilf(maxf(p0.x, maxf(p1.x, p2.x)))), 0, sw - 1)
	var min_y: int = clampi(int(floorf(minf(p0.y, minf(p1.y, p2.y)))), 0, sh - 1)
	var max_y: int = clampi(int(ceilf(maxf(p0.y, maxf(p1.y, p2.y)))), 0, sh - 1)
	var area: float = (p1.x - p0.x) * (p2.y - p0.y) - (p2.x - p0.x) * (p1.y - p0.y)
	if absf(area) < 1e-5: return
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
				var idx: int = y * sw + x
				if z > zbuf[idx]:
					zbuf[idx] = z
					var ndl: float = l0 * w0 + l1 * w1 + l2 * w2
					var ci: int = 2
					if ndl >= (0.80 if pid == 1 else 0.78): ci = 1
					elif ndl < (0.30 if (pid == 1 or pid == 6) else 0.34): ci = 3
					cbuf[idx] = ci; pbuf[idx] = pid


func _stamp_face_style(g_col: PackedInt32Array, g_part: PackedInt32Array, yaw: float, face_style: String) -> void:
	if yaw > PI * 0.58:
		return
	var head_bot_y: int = -1
	var head_min_x: int = CELL_W; var head_max_x: int = -1
	for py: int in range(CELL_H):
		for px: int in range(CELL_W):
			var gi: int = py * CELL_W + px
			if g_col[gi] > 0 and g_part[gi] == 1:
				if py > head_bot_y: head_bot_y = py
				if px < head_min_x: head_min_x = px
				if px > head_max_x: head_max_x = px
	if head_bot_y < 0:
		return
	var cx: int = int(roundf(float(head_min_x + head_max_x) * 0.5))
	var ey: int = head_bot_y - 3

	var stamps: Array = []
	if yaw < 0.30:
		# Mata S (default / sharp / cute)
		if face_style == "sharp":
			stamps = [
				[-3, -2, 5], [-2, -2, 5], [-1, -1, 5], [0, -1, 5], [1, -2, 5], [2, -2, 5],
				[-3, -1, 6], [-2, -1, 9], [1, -1, 9], [2, -1, 6],
				[-3,  0, 7], [-2,  0, 8], [1,  0, 8], [2,  0, 7],
			]
		elif face_style == "cute":
			stamps = [
				[-3, -2, 5], [-2, -2, 5], [1, -2, 5], [2, -2, 5],
				[-3, -1, 6], [-2, -1, 6], [1, -1, 6], [2, -1, 6],
				[-3,  0, 6], [-2,  0, 8], [1,  0, 8], [2,  0, 6],
				[-3,  1, 7], [-2,  1, 9], [1,  1, 9], [2,  1, 7],
			]
		else:
			stamps = [
				[-3, -2, 5], [-2, -2, 5], [1, -2, 5], [2, -2, 5],
				[-3, -1, 6], [-2, -1, 9], [1, -1, 9], [2, -1, 6],
				[-3,  0, 6], [-2,  0, 8], [1,  0, 8], [2,  0, 6],
				[-3,  1, 7], [-2,  1, 8], [1,  1, 8], [2,  1, 7],
			]
		if face_style == "glasses":
			stamps.append_array([
				[-4, -1, 11], [-4, 0, 11], [3, -1, 11], [3, 0, 11],
				[-1, -1, 11], [0, -1, 11], [-3, 1, 11], [-2, 1, 11], [1, 1, 11], [2, 1, 11],
				[-3, -1, 12], [1, -1, 12],
			])
		elif face_style == "mustache":
			stamps.append_array([[-2, 2, 10], [-1, 2, 11], [0, 2, 11], [1, 2, 10]])
		elif face_style == "beard":
			stamps.append_array([
				[-2, 2, 10], [-1, 2, 10], [0, 2, 10], [1, 2, 10],
				[-3, 2, 11], [2, 2, 11], [-2, 3, 11], [-1, 3, 10], [0, 3, 10], [1, 3, 11],
			])
	elif yaw < 1.15:
		stamps = [
			[-4, -2, 5], [-3, -2, 5], [-1, -2, 5], [0, -2, 5],
			[-4, -1, 9], [-3, -1, 6], [-1, -1, 9], [0, -1, 6],
			[-4,  0, 8], [-3,  0, 6], [-1,  0, 8], [0,  0, 6],
			[-4,  1, 8], [-3,  1, 7], [-1,  1, 8], [0,  1, 7],
		]
		if face_style == "glasses":
			stamps.append_array([[-2, -1, 11], [1, -1, 11], [-4, 1, 11], [-3, 1, 11], [-1, 1, 11], [0, 1, 11]])
		elif face_style == "mustache":
			stamps.append_array([[-3, 2, 10], [-2, 2, 11], [-1, 2, 10]])
		elif face_style == "beard":
			stamps.append_array([[-3, 2, 10], [-2, 2, 10], [-1, 2, 11], [-3, 3, 11], [-2, 3, 10], [-1, 3, 11]])
	else:
		stamps = [
			[-4, -2, 5], [-3, -2, 5],
			[-4, -1, 9], [-3, -1, 6],
			[-4,  0, 8], [-3,  0, 6],
			[-4,  1, 8], [-3,  1, 7],
		]
		if face_style == "glasses":
			stamps.append_array([[-2, -1, 11], [-4, 1, 11], [-3, 1, 11]])
		elif face_style == "mustache":
			stamps.append_array([[-4, 2, 11], [-3, 2, 10]])
		elif face_style == "beard":
			stamps.append_array([[-4, 2, 10], [-3, 2, 11], [-4, 3, 11], [-3, 3, 11]])

	for st_var: Variant in stamps:
		var st: Array = st_var as Array
		var px: int = cx + int(st[0]); var py: int = ey + int(st[1])
		if px >= 1 and px < CELL_W - 1 and py >= 1 and py < CELL_H - 1:
			var gi: int = py * CELL_W + px
			if g_col[gi] > 0 and (g_part[gi] == 1 or int(st[2]) >= 10):
				g_col[gi] = int(st[2])


func _enforce_lr_symmetry(im: Image) -> void:
	for y: int in range(CELL_H):
		for x: int in range(CELL_W / 2):
			im.set_pixel(CELL_W - 1 - x, y, im.get_pixel(x, y))


func _recolor_and_blend_off(dst: Image, layer: Image, pal: Array, dy_off: int) -> void:
	if layer == null or layer.is_empty(): return
	var sel_out: Color = (pal[2] as Color).darkened(0.32).lerp(Color(0.18, 0.14, 0.28, 1.0), 0.22)
	for y: int in range(CELL_H):
		var ty: int = y + dy_off
		if ty < 0 or ty >= CELL_H: continue
		for x: int in range(CELL_W):
			var c: Color = layer.get_pixel(x, y)
			if c.a < 0.5: continue
			var mapped: Color = c
			if c.r < 0.35 and c.g < 0.25: mapped = sel_out
			elif c.r > c.b + 0.15: mapped = (pal[3] as Color) if c.r > 0.80 else (pal[4] as Color)
			else:
				if c.r > 0.80: mapped = pal[0] as Color
				elif c.r > 0.58: mapped = pal[1] as Color
				else: mapped = pal[2] as Color
			dst.set_pixel(x, ty, mapped)


func _render_variety_showcase(bodies: Dictionary) -> void:
	# 6 Karakter Variatif (4 Tipe Tubuh x 4 Warna Kulit x 6 Gaya Wajah x 6 Rambut x Outfit) x 5 Sudut @ 4x!
	var chars: Array[Dictionary] = [
		{"body": "normal",   "skin": "peach", "face": "default",  "hair": "spiky",    "hpal": [Color("#9a6a42"), Color("#684228"), Color("#3e2218"), Color("#f6d268"), Color("#a67028")], "top": "tunic",        "tpal": [Color("#72c478"), Color("#3c8c58"), Color("#204c3c"), Color("#f6d268"), Color("#a67028")]},
		{"body": "athletic", "skin": "tan",   "face": "beard",    "hair": "short",    "hpal": [Color("#8292a8"), Color("#526076"), Color("#2e364a"), Color("#fae072"), Color("#b47e24")], "top": "iron_armor",   "tpal": [Color("#e8f2fc"), Color("#a2b4ca"), Color("#586882"), Color("#c84648"), Color("#78202c")]},
		{"body": "slim",     "skin": "light", "face": "cute",     "hair": "long",     "hpal": [Color("#fae290"), Color("#d8a84c"), Color("#926228"), Color("#fae074"), Color("#b47c26")], "top": "mage_robe",    "tpal": [Color("#9e72d4"), Color("#6c44a4"), Color("#3c2268"), Color("#fae074"), Color("#b47c26")]},
		{"body": "normal",   "skin": "deep",  "face": "sharp",    "hair": "rogue",    "hpal": [Color("#606a82"), Color("#3c445a"), Color("#202436"), Color("#d8584c"), Color("#8e2828")], "top": "leather_vest", "tpal": [Color("#5c6878"), Color("#3e4858"), Color("#242a38"), Color("#c89858"), Color("#7e5628")]},
		{"body": "slim",     "skin": "tan",   "face": "glasses",  "hair": "ponytail", "hpal": [Color("#d86848"), Color("#a43c2c"), Color("#601e1c"), Color("#f6d268"), Color("#a67028")], "top": "tunic",        "tpal": [Color("#6498d4"), Color("#3e6ea8"), Color("#22406e"), Color("#f6d268"), Color("#a67028")]},
		{"body": "child",    "skin": "peach", "face": "cute",     "hair": "bob",      "hpal": [Color("#d47c48"), Color("#a24c28"), Color("#602418"), Color("#f6cf6c"), Color("#a46a28")], "top": "",             "tpal": []},
	]
	var angles5: Array[float] = [0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI]
	var sc: int = 4
	var out: Image = Image.create(CELL_W * 5 * sc, CELL_H * chars.size() * sc, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.11, 0.13, 0.17, 1.0))

	for ci: int in range(chars.size()):
		var cfg: Dictionary = chars[ci]
		var bd: Dictionary = bodies[str(cfg["body"])] as Dictionary
		var hdy: int = int(bd["head_dy"])
		var hair: String = str(cfg["hair"])
		var top_s: String = str(cfg["top"])
		for ai: int in range(5):
			var cell: Image = Image.create(CELL_W, CELL_H, false, Image.FORMAT_RGBA8)
			# FootShadow elips
			for dy: int in range(-3, 4):
				for dx: int in range(-9, 10):
					if (float(dx * dx) / 81.0) + (float(dy * dy) / 9.0) <= 1.0:
						cell.set_pixel(24 + dx, 43 + dy, Color(0.06, 0.07, 0.10, 1.0))
			var src_r: Rect2i = Rect2i(0, ai * CELL_H, CELL_W, CELL_H)
			if hair == "long" or hair == "ponytail":
				var hb: Image = Image.load_from_file(ProjectSettings.globalize_path(LAYERS_DIR + "hair_%s_back_idle_8dir.png" % hair))
				if hb != null: _recolor_and_blend_off(cell, hb.get_region(src_r), cfg["hpal"] as Array, hdy)
			var body_im: Image = _render_body_frame(bd, angles5[ai], 0.0, "idle", str(cfg["skin"]), str(cfg["face"]))
			if ai == 0 or ai == 4: _enforce_lr_symmetry(body_im)
			cell.blend_rect(body_im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i.ZERO)
			if top_s != "" and str(cfg["body"]) != "child":
				var tim: Image = Image.load_from_file(ProjectSettings.globalize_path(LAYERS_DIR + "top_%s_idle_8dir.png" % top_s))
				if tim != null: _recolor_and_blend_off(cell, tim.get_region(src_r), cfg["tpal"] as Array, 0)
			var hf_path: String = LAYERS_DIR + ("hair_%s_front_idle_8dir.png" % hair if (hair == "long" or hair == "ponytail") else "hair_%s_idle_8dir.png" % hair)
			var hf: Image = Image.load_from_file(ProjectSettings.globalize_path(hf_path))
			if hf != null: _recolor_and_blend_off(cell, hf.get_region(src_r), cfg["hpal"] as Array, hdy)
			cell.resize(CELL_W * sc, CELL_H * sc, Image.INTERPOLATE_NEAREST)
			out.blend_rect(cell, Rect2i(0, 0, CELL_W * sc, CELL_H * sc), Vector2i(ai * CELL_W * sc, ci * CELL_H * sc))

	out.save_png(OUT_VARIETY_PNG)
	print_rich("  - Saved Character Variety Showcase -> [b]%s[/b]" % OUT_VARIETY_PNG)


func _render_body_variants_walk_gif(bodies: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(GIF_FRAMES_DIR)
	var line_up: Array[Dictionary] = [
		{"body": "child",    "skin": "peach", "face": "cute"},
		{"body": "slim",     "skin": "light", "face": "glasses"},
		{"body": "normal",   "skin": "tan",   "face": "sharp"},
		{"body": "athletic", "skin": "deep",  "face": "beard"},
	]
	var sc: int = 4
	for fi: int in range(8):
		var phase_t: float = (float(fi) / 8.0) * TAU
		var fr: Image = Image.create(CELL_W * 4, CELL_H, false, Image.FORMAT_RGBA8)
		fr.fill(Color(0.11, 0.13, 0.17, 1.0))
		for ci: int in range(4):
			var cfg: Dictionary = line_up[ci]
			var bd: Dictionary = bodies[str(cfg["body"])] as Dictionary
			for dy: int in range(-3, 4):
				for dx: int in range(-9, 10):
					if (float(dx * dx) / 81.0) + (float(dy * dy) / 9.0) <= 1.0:
						fr.set_pixel(ci * CELL_W + 24 + dx, 43 + dy, Color(0.06, 0.07, 0.10, 1.0))
			var im: Image = _render_body_frame(bd, 0.0, phase_t, "walk", str(cfg["skin"]), str(cfg["face"]))
			fr.blend_rect(im, Rect2i(0, 0, CELL_W, CELL_H), Vector2i(ci * CELL_W, 0))
		fr.resize(CELL_W * 4 * sc, CELL_H * sc, Image.INTERPOLATE_NEAREST)
		fr.save_png("%s/body_var_%02d.png" % [GIF_FRAMES_DIR, fi + 1])

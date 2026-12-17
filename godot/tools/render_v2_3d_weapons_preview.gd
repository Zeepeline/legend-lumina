@tool
extends SceneTree
## 3D Preview Renderer: V2 Sculpted Human Model Holding Real Owner Weapons (Sword, Spear, Axe)
## 100% Static-Typed GDScript (0 file Python).
## Mengekstrusi sprite senjata asli pemilik (32x32 *_src.png) menjadi mesh 3D nyata yang digenggam
## tepat di dalam kepalan tangan kanan (Bone 5) Base Doll 3D V2, lalu merender 5 sudut (S, SW, W, NW, N) & Walk!

const MESH_JSON_PATH: String = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/human_doll_3d_v2_data.json"
const WEAPONS_DIR: String    = "res://assets/rig/weapons/"
const OUT_3D_TURN: String    = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/v2_3d_weapons_turnaround.png"
const OUT_3D_WALK: String    = "/Users/herlambang/.gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/v2_3d_weapons_walk.png"

const COL_SKIN_BASE: Color = Color(246.0 / 255.0, 198.0 / 255.0, 156.0 / 255.0, 1.0)
const COL_SKIN_SH: Color   = Color(214.0 / 255.0, 142.0 / 255.0, 104.0 / 255.0, 1.0)
const COL_SKIN_HI: Color   = Color(255.0 / 255.0, 232.0 / 255.0, 194.0 / 255.0, 1.0)
const COL_EYE_W: Color     = Color(240.0 / 255.0, 246.0 / 255.0, 254.0 / 255.0, 1.0)
const COL_EYE_B1: Color    = Color( 32.0 / 255.0, 134.0 / 255.0, 196.0 / 255.0, 1.0)
const COL_EYE_B2: Color    = Color( 18.0 / 255.0,  76.0 / 255.0, 120.0 / 255.0, 1.0)
const COL_EYE_HI: Color    = Color(252.0 / 255.0, 254.0 / 255.0, 255.0 / 255.0, 1.0)

var _bind_piv: Array[Vector3] = []
var _base_pos: Array[Vector3] = []
var _base_b0: PackedInt32Array = PackedInt32Array()
var _base_w0: PackedFloat32Array = PackedFloat32Array()
var _base_b1: PackedInt32Array = PackedInt32Array()
var _base_w1: PackedFloat32Array = PackedFloat32Array()
var _base_fi: PackedInt32Array = PackedInt32Array()
var _base_part: PackedInt32Array = PackedInt32Array()

# Active combined mesh (Base Doll + 3D Extruded Weapon)
var _v: Array[Vector3] = []
var _vb0: PackedInt32Array = PackedInt32Array()
var _vw0: PackedFloat32Array = PackedFloat32Array()
var _vb1: PackedInt32Array = PackedInt32Array()
var _vw1: PackedFloat32Array = PackedFloat32Array()
var _fi: PackedInt32Array = PackedInt32Array()
var _fcol: Array[Color] = []
var _fpart: PackedInt32Array = PackedInt32Array() # 0..5 body, 10=weapon

func _init() -> void:
	print_rich("[b]render_v2_3d_weapons_preview:[/b] Merender pratinjau 3D karakter memegang senjata asli...")
	if not _load_base():
		quit(1)
		return

	var cw: int = 200
	var ch: int = 280
	var angles5: Array[float] = [0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI]
	var weapons: Array = [
		# [id, pitch_x, yaw_y, roll_z, grip_y_px_offset, scale]
		["iron_sword",  1.15,  0.18, -0.18, 17.5, 0.90],
		["iron_spear",  0.52,  0.12, -0.08, 19.0, 1.00],
		["battle_axe",  1.10,  0.16, -0.15, 17.0, 0.92],
	]

	# 1. Turnaround 3 Senjata x 5 Sudut (S, SW, W, NW, N)
	var sheet_turn: Image = Image.create(cw * 5, ch * weapons.size(), false, Image.FORMAT_RGBA8)
	# 2. Walk Poses (SW & W) untuk 3 Senjata (6 panel)
	var sheet_walk: Image = Image.create(cw * 6, ch, false, Image.FORMAT_RGBA8)

	for wi: int in range(weapons.size()):
		var wspec: Array = weapons[wi] as Array
		var wid: String = str(wspec[0])
		_reset_to_base()
		if wid == "iron_spear":
			_append_long_spear_3d(float(wspec[1]), float(wspec[2]), float(wspec[3]))
		else:
			_append_extruded_weapon(wid, float(wspec[1]), float(wspec[2]), float(wspec[3]), float(wspec[4]), float(wspec[5]))
		print_rich("  - Rendering 3D [b]%s[/b] (%d verts)..." % [wid, _v.size()])
		for ai: int in range(5):
			var cell: Image = _render_smooth_3d(angles5[ai], 0.0, "idle", cw, ch)
			sheet_turn.blit_rect(cell, Rect2i(0, 0, cw, ch), Vector2i(ai * cw, wi * ch))
		var w_sw: Image = _render_smooth_3d(PI * 0.25, PI * 0.5, "walk", cw, ch)
		var w_w: Image  = _render_smooth_3d(PI * 0.50, PI * 0.5, "walk", cw, ch)
		sheet_walk.blit_rect(w_sw, Rect2i(0, 0, cw, ch), Vector2i((wi * 2) * cw, 0))
		sheet_walk.blit_rect(w_w,  Rect2i(0, 0, cw, ch), Vector2i((wi * 2 + 1) * cw, 0))

	sheet_turn.save_png(OUT_3D_TURN)
	sheet_walk.save_png(OUT_3D_WALK)
	print_rich("  - Saved 3D Turnaround -> [b]%s[/b]" % OUT_3D_TURN)
	print_rich("  - Saved 3D Walk Poses -> [b]%s[/b]" % OUT_3D_WALK)
	print_rich("[b]SELESAI render_v2_3d_weapons_preview[/b]")
	quit(0)


func _load_base() -> bool:
	var f: FileAccess = FileAccess.open(MESH_JSON_PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return false
	var d: Dictionary = parsed as Dictionary
	for p_var: Variant in (d["pivots"] as Array):
		var pa: Array = p_var as Array
		_bind_piv.append(Vector3(float(pa[0]), float(pa[1]), float(pa[2])))
	var vs: Array = d["verts"] as Array
	_base_pos.resize(vs.size())
	_base_b0.resize(vs.size()); _base_w0.resize(vs.size())
	_base_b1.resize(vs.size()); _base_w1.resize(vs.size())
	for i: int in range(vs.size()):
		var v: Array = vs[i] as Array
		_base_pos[i] = Vector3(float(v[0]), float(v[1]), float(v[2]))
		_base_b0[i] = int(v[3]); _base_w0[i] = float(v[4])
		_base_b1[i] = int(v[5]); _base_w1[i] = float(v[6])
	var fs: Array = d["faces"] as Array
	_base_fi.resize(fs.size() * 4)
	_base_part.resize(fs.size())
	for i: int in range(fs.size()):
		var fc: Array = fs[i] as Array
		_base_fi[i * 4 + 0] = int(fc[0]); _base_fi[i * 4 + 1] = int(fc[1])
		_base_fi[i * 4 + 2] = int(fc[2]); _base_fi[i * 4 + 3] = int(fc[3])
		_base_part[i] = int(fc[7])
	return true


func _reset_to_base() -> void:
	_v = _base_pos.duplicate()
	_vb0 = _base_b0.duplicate(); _vw0 = _base_w0.duplicate()
	_vb1 = _base_b1.duplicate(); _vw1 = _base_w1.duplicate()
	_fi = _base_fi.duplicate()
	_fpart = _base_part.duplicate()
	_fcol.clear()
	_fcol.resize(_base_part.size())
	for i: int in range(_base_part.size()):
		_fcol[i] = COL_SKIN_BASE


func _add_v(p: Vector3, b0: int) -> int:
	var idx: int = _v.size()
	_v.append(p)
	_vb0.append(b0); _vw0.append(1.0); _vb1.append(b0); _vw1.append(0.0)
	return idx


func _add_q(i0: int, i1: int, i2: int, i3: int, c: Color, part_id: int) -> void:
	_fi.append(i0); _fi.append(i1); _fi.append(i2); _fi.append(i3)
	_fcol.append(c)
	_fpart.append(part_id)


func _add_box_local(grip: Vector3, rot: Basis, center_l: Vector3, half: Vector3, c: Color) -> void:
	var corners: Array[Vector3] = [
		Vector3(-half.x, -half.y, -half.z), Vector3( half.x, -half.y, -half.z),
		Vector3( half.x,  half.y, -half.z), Vector3(-half.x,  half.y, -half.z),
		Vector3(-half.x, -half.y,  half.z), Vector3( half.x, -half.y,  half.z),
		Vector3( half.x,  half.y,  half.z), Vector3(-half.x,  half.y,  half.z),
	]
	var ids: Array[int] = []
	for p: Vector3 in corners:
		ids.append(_add_v(grip + rot * (center_l + p), 5))
	_add_q(ids[4], ids[5], ids[6], ids[7], c, 10)
	_add_q(ids[1], ids[0], ids[3], ids[2], c, 10)
	_add_q(ids[5], ids[1], ids[2], ids[6], c, 10)
	_add_q(ids[0], ids[4], ids[7], ids[3], c, 10)
	_add_q(ids[7], ids[6], ids[2], ids[3], c, 10)
	_add_q(ids[0], ids[1], ids[5], ids[4], c, 10)


func _append_long_spear_3d(pitch_x: float, yaw_y: float, roll_z: float) -> void:
	# Tombak panjang realistis (~46 unit = lebih tinggi dari karakter!) dengan palet asli iron_spear_src.png:
	# - Batang kayu ramping panjang dari y=-13 (bawah tangan, dekat tanah) sampai y=+24 (tinggi di atas kepala)
	# - Buttcap besi di pangkal bawah, rumbai merah & kerah emas di leher tombak, + mata tombak daun tajam (y=+24..+33)!
	var grip: Vector3 = Vector3(5.65, 11.95, 0.40)
	var rot: Basis = Basis(Vector3.UP, yaw_y) * Basis(Vector3.FORWARD, roll_z) * Basis(Vector3.RIGHT, pitch_x)
	var col_wood: Color   = Color("#9a6534")
	var col_wood_d: Color = Color("#6e4420")
	var col_gold: Color   = Color("#e8b848")
	var col_red: Color    = Color("#d62834")
	var col_iron: Color   = Color("#d8e4f0")
	var col_iron_d: Color = Color("#8c9eb2")

	# Buttcap besi bawah (y = -14.2 .. -12.8)
	_add_box_local(grip, rot, Vector3(0.0, -13.5, 0.0), Vector3(0.62, 0.8, 0.62), col_iron_d)
	# Batang kayu panjang ramping (y = -12.8 .. +22.5 -> panjang batang 35.3 unit!)
	_add_box_local(grip, rot, Vector3(0.0,   4.8, 0.0), Vector3(0.55, 17.7, 0.55), col_wood)
	# Lilitan pegangan di tangan (y = -1.8 .. +1.8)
	_add_box_local(grip, rot, Vector3(0.0,   0.0, 0.0), Vector3(0.66,  1.8, 0.66), col_wood_d)
	# Rumbai merah khas iron_spear (y = +19.2 .. +22.4)
	_add_box_local(grip, rot, Vector3(0.0,  20.8, 0.0), Vector3(0.95,  1.6, 1.10), col_red)
	# Kerah emas penyambung mata tombak (y = +22.4 .. +24.2)
	_add_box_local(grip, rot, Vector3(0.0,  23.3, 0.0), Vector3(0.82,  0.9, 0.85), col_gold)
	# Mata tombak daun panjang tajam (y = +24.2 .. +33.0 -> total panjang tombak = 47.2 unit!)
	_add_box_local(grip, rot, Vector3(0.0,  25.6, 0.0), Vector3(0.45,  1.4, 1.45), col_iron)
	_add_box_local(grip, rot, Vector3(0.0,  28.2, 0.0), Vector3(0.36,  1.5, 1.15), col_iron)
	_add_box_local(grip, rot, Vector3(0.0,  30.6, 0.0), Vector3(0.28,  1.2, 0.72), col_iron)
	_add_box_local(grip, rot, Vector3(0.0,  32.4, 0.0), Vector3(0.20,  0.8, 0.35), col_iron)


func _append_extruded_weapon(wid: String, pitch_x: float, yaw_y: float, roll_z: float, grip_y_px: float, sc: float) -> void:
	var im: Image = Image.load_from_file(ProjectSettings.globalize_path(WEAPONS_DIR + "%s_src.png" % wid))
	if im == null or im.is_empty():
		return
	var w: int = im.get_width()
	var h: int = im.get_height()
	var grip: Vector3 = Vector3(5.65, 11.95, 0.40)
	# Rotasi alami senjata di dalam kepalan tangan kanan (Bone 5)
	var rot: Basis = Basis(Vector3.UP, yaw_y) * Basis(Vector3.FORWARD, roll_z) * Basis(Vector3.RIGHT, pitch_x)
	var half_t: float = 0.36 * sc

	# Hanya buat sisi yang terbuka (voxel culling) agar cepat & rapi!
	for py: int in range(h):
		for px: int in range(w):
			var c: Color = im.get_pixel(px, py)
			if c.a < 0.5:
				continue
			# Pemetaan piksel 32x32 -> ruang lokal senjata (ujung atas = +Y, lebar bilah = Z agar tampak lebar dari samping!)
			var lz0: float = (float(px) - 16.0) * sc
			var lz1: float = (float(px + 1) - 16.0) * sc
			var ly0: float = (grip_y_px - float(py + 1)) * sc
			var ly1: float = (grip_y_px - float(py)) * sc
			var lx0: float = -half_t
			var lx1: float =  half_t

			var pts: Array[Vector3] = [
				grip + rot * Vector3(lx0, ly0, lz0), # 0
				grip + rot * Vector3(lx1, ly0, lz0), # 1
				grip + rot * Vector3(lx1, ly1, lz0), # 2
				grip + rot * Vector3(lx0, ly1, lz0), # 3
				grip + rot * Vector3(lx0, ly0, lz1), # 4
				grip + rot * Vector3(lx1, ly0, lz1), # 5
				grip + rot * Vector3(lx1, ly1, lz1), # 6
				grip + rot * Vector3(lx0, ly1, lz1), # 7
			]
			var ids: Array[int] = []
			for p: Vector3 in pts:
				ids.append(_add_v(p, 5))

			# Sisi kiri & kanan plat (+X dan -X) selalu terbuka
			_add_q(ids[5], ids[1], ids[2], ids[6], c, 10) # +X
			_add_q(ids[0], ids[4], ids[7], ids[3], c, 10) # -X
			# Tepi luar saja
			if px + 1 >= w or im.get_pixel(px + 1, py).a < 0.5:
				_add_q(ids[4], ids[5], ids[6], ids[7], c, 10) # +Z
			if px - 1 < 0 or im.get_pixel(px - 1, py).a < 0.5:
				_add_q(ids[1], ids[0], ids[3], ids[2], c, 10) # -Z
			if py - 1 < 0 or im.get_pixel(px, py - 1).a < 0.5:
				_add_q(ids[7], ids[6], ids[2], ids[3], c, 10) # +Y
			if py + 1 >= h or im.get_pixel(px, py + 1).a < 0.5:
				_add_q(ids[0], ids[1], ids[5], ids[4], c, 10) # -Y


func _compute_skin_transforms(t: float, anim: String) -> Array[Transform3D]:
	var bob_y: float = 0.0; var torso_pitch: float = 0.0; var torso_twist: float = 0.0; var head_pitch: float = 0.0
	var arm_lx: float = 0.0; var arm_rx: float = -0.12 # sedikit angkat lengan kanan siaga memegang senjata!
	var elb_lx: float = -0.06; var elb_rx: float = -0.32 # tekuk siku kanan alami agar genggaman tampak realistis!
	var leg_lx: float = 0.0; var leg_rx: float = 0.0; var knee_lx: float = 0.0; var knee_rx: float = 0.0

	if anim == "walk":
		var s: float = sin(t); var c: float = cos(t)
		bob_y = absf(c) * 0.72 - 0.25
		torso_pitch = 0.06; torso_twist = s * 0.08; head_pitch = -0.03
		leg_lx = -s * 0.45; leg_rx = s * 0.45
		knee_lx = maxf(0.0, c) * 0.50 + maxf(0.0, -s) * 0.08
		knee_rx = maxf(0.0, -c) * 0.50 + maxf(0.0, s) * 0.08
		arm_lx = s * 0.38
		arm_rx = -0.14 - s * 0.26
		elb_lx = -0.14 - maxf(0.0, -s) * 0.22
		elb_rx = -0.36 - maxf(0.0, s) * 0.16

	var m_root: Transform3D = Transform3D(Basis.IDENTITY, Vector3(0.0, _bind_piv[0].y + bob_y, 0.0))
	var w_tr: Array[Transform3D] = []
	w_tr.resize(10)
	w_tr[0] = m_root * Transform3D(Basis(Vector3.UP, torso_twist) * Basis(Vector3.RIGHT, torso_pitch), Vector3.ZERO)
	w_tr[1] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, head_pitch), _bind_piv[1] - _bind_piv[0])
	w_tr[2] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, arm_lx), _bind_piv[2] - _bind_piv[0])
	w_tr[3] = w_tr[2] * Transform3D(Basis(Vector3.RIGHT, elb_lx), _bind_piv[3] - _bind_piv[2])
	w_tr[4] = w_tr[0] * Transform3D(Basis(Vector3.RIGHT, arm_rx), _bind_piv[4] - _bind_piv[0])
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


func _compute_normals(sv: Array[Vector3]) -> Array[Vector3]:
	var nrms: Array[Vector3] = []
	nrms.resize(sv.size())
	for i: int in range(sv.size()):
		nrms[i] = Vector3.ZERO
	var nf: int = _fpart.size()
	for qi: int in range(nf):
		var i0: int = _fi[qi * 4 + 0]; var i1: int = _fi[qi * 4 + 1]
		var i2: int = _fi[qi * 4 + 2]; var i3: int = _fi[qi * 4 + 3]
		var fn: Vector3 = (sv[i1] - sv[i0]).cross(sv[i3] - sv[i0])
		if i3 == i2:
			fn = (sv[i1] - sv[i0]).cross(sv[i2] - sv[i0])
		nrms[i0] += fn; nrms[i1] += fn; nrms[i2] += fn
		if i3 != i2:
			nrms[i3] += fn
	for i: int in range(nrms.size()):
		var l: float = nrms[i].length()
		nrms[i] = (nrms[i] / l) if l > 1e-6 else Vector3.UP
	return nrms


func _render_smooth_3d(yaw: float, t: float, anim: String, pw: int, ph: int) -> Image:
	var s_tr: Array[Transform3D] = _compute_skin_transforms(t, anim)
	var nv: int = _v.size()
	var sv: Array[Vector3] = []
	sv.resize(nv)
	var cy: float = cos(yaw); var sy: float = sin(yaw)
	for i: int in range(nv):
		var p: Vector3 = _v[i]
		var sp: Vector3 = s_tr[_vb0[i]] * p
		if _vw1[i] > 0.001:
			sp = sp * _vw0[i] + (s_tr[_vb1[i]] * p) * _vw1[i]
		sv[i] = Vector3(sp.x * cy - sp.z * sy, sp.y, sp.x * sy + sp.z * cy)

	var vnrms: Array[Vector3] = _compute_normals(sv)
	var zbuf: PackedFloat32Array = PackedFloat32Array()
	zbuf.resize(pw * ph)
	for k: int in range(pw * ph):
		zbuf[k] = -1e9
	var im: Image = Image.create(pw, ph, false, Image.FORMAT_RGBA8)
	im.fill(Color(0.11, 0.13, 0.17, 1.0))

	var l_main: Vector3 = Vector3(-0.35, 0.55, 0.76).normalized()
	var l_rim: Vector3  = Vector3( 0.65, 0.25, -0.40).normalized()
	var sc: float = float(ph) / 56.0
	var cx_p: float = float(pw) * 0.5
	var foot_p: float = float(ph) - 4.0 * sc

	var nf: int = _fpart.size()
	for qi: int in range(nf):
		var i0: int = _fi[qi * 4 + 0]; var i1: int = _fi[qi * 4 + 1]
		var i2: int = _fi[qi * 4 + 2]; var i3: int = _fi[qi * 4 + 3]
		var v0: Vector3 = sv[i0]; var v1: Vector3 = sv[i1]; var v2: Vector3 = sv[i2]; var v3: Vector3 = sv[i3]
		var fn: Vector3 = (v1 - v0).cross(v3 - v0)
		if i3 == i2:
			fn = (v1 - v0).cross(v2 - v0)
		if fn.z <= 0.0:
			continue
		var part_id: int = _fpart[qi]
		var fc: Color = _fcol[qi]
		var p0: Vector3 = Vector3(cx_p + v0.x * sc, foot_p - v0.y * sc, v0.z)
		var p1: Vector3 = Vector3(cx_p + v1.x * sc, foot_p - v1.y * sc, v1.z)
		var p2: Vector3 = Vector3(cx_p + v2.x * sc, foot_p - v2.y * sc, v2.z)
		var p3: Vector3 = Vector3(cx_p + v3.x * sc, foot_p - v3.y * sc, v3.z)
		var fn_n: Vector3 = fn.normalized()
		_raster_tri(p0, p1, p2, vnrms[i0], vnrms[i1], vnrms[i2], _v[i0], _v[i1], _v[i2], fn_n, fc, part_id, l_main, l_rim, pw, ph, zbuf, im)
		if i3 != i2:
			_raster_tri(p0, p2, p3, vnrms[i0], vnrms[i2], vnrms[i3], _v[i0], _v[i2], _v[i3], fn_n, fc, part_id, l_main, l_rim, pw, ph, zbuf, im)
	return im


func _eval_face(obj_p: Vector3, n: Vector3, l_main: Vector3, l_rim: Vector3) -> Color:
	if obj_p.z > 2.6:
		var ax: float = absf(obj_p.x)
		var ex: float = (ax - 2.18) / 0.94
		var ey: float = (obj_p.y - 31.65) / 1.38
		if ex * ex + ey * ey <= 1.0:
			var ix: float = (ax - 1.88) / 0.62
			var iy: float = (obj_p.y - 31.62) / 1.15
			if ix * ix + iy * iy <= 1.0:
				var hx: float = (ax - 2.02) / 0.24
				var hy: float = (obj_p.y - 32.15) / 0.28
				if hx * hx + hy * hy <= 1.0:
					return COL_EYE_HI
				return COL_EYE_B2 if obj_p.y >= 32.05 else COL_EYE_B1
			return COL_EYE_W
	var ndl: float = clampf(n.dot(l_main), 0.0, 1.0)
	var rim: float = pow(1.0 - clampf(n.z, 0.0, 1.0), 2.2) * clampf(n.dot(l_rim), 0.0, 1.0) * 0.14
	var t_lit: float = clampf(ndl * 0.85 + rim + 0.15, 0.0, 1.0)
	return COL_SKIN_SH.lerp(COL_SKIN_BASE, t_lit / 0.55) if t_lit < 0.55 else COL_SKIN_BASE.lerp(COL_SKIN_HI, (t_lit - 0.55) / 0.45)


func _raster_tri(p0: Vector3, p1: Vector3, p2: Vector3, n0: Vector3, n1: Vector3, n2: Vector3, o0: Vector3, o1: Vector3, o2: Vector3, fn_n: Vector3, fc: Color, part_id: int, l_main: Vector3, l_rim: Vector3, pw: int, ph: int, zbuf: PackedFloat32Array, im: Image) -> void:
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
					if part_id == 10:
						var w_lit: float = 0.72 + 0.34 * clampf(fn_n.dot(l_main), 0.0, 1.0)
						im.set_pixel(x, y, Color(clampf(fc.r * w_lit, 0.0, 1.0), clampf(fc.g * w_lit, 0.0, 1.0), clampf(fc.b * w_lit, 0.0, 1.0), 1.0))
					elif part_id == 1:
						var n: Vector3 = (n0 * w0 + n1 * w1 + n2 * w2).normalized()
						im.set_pixel(x, y, _eval_face(o0 * w0 + o1 * w1 + o2 * w2, n, l_main, l_rim))
					else:
						var n: Vector3 = (n0 * w0 + n1 * w1 + n2 * w2).normalized()
						var ndl: float = clampf(n.dot(l_main), 0.0, 1.0)
						var rim: float = pow(1.0 - clampf(n.z, 0.0, 1.0), 2.2) * clampf(n.dot(l_rim), 0.0, 1.0) * 0.14
						var t_lit: float = clampf(ndl * 0.85 + rim + 0.15, 0.0, 1.0)
						im.set_pixel(x, y, COL_SKIN_SH.lerp(COL_SKIN_BASE, t_lit / 0.55) if t_lit < 0.55 else COL_SKIN_BASE.lerp(COL_SKIN_HI, (t_lit - 0.55) / 0.45))

@tool
extends RefCounted
## Pembangun mesh item busana V2: cangkang dari tubuh dasar, loft, bola, kotak, helai meruncing.
## Dipakai skrip bentuk per item di tools/v2_items/shapes/ dan dibaca rasterizer bake_modular_layers_v2.gd.

# Tubuh dasar (diisi sekali lewat setup): cangkang baju menempel ke permukaannya.
var base_pos: Array[Vector3] = []
var base_nrm: Array[Vector3] = []
var base_b0: PackedInt32Array = PackedInt32Array()
var base_w0: PackedFloat32Array = PackedFloat32Array()
var base_b1: PackedInt32Array = PackedInt32Array()
var base_w1: PackedFloat32Array = PackedFloat32Array()
var base_part: PackedInt32Array = PackedInt32Array()
var base_fi: PackedInt32Array = PackedInt32Array()

# Mesh item yang sedang dibangun.
var iv: Array[Vector3] = []
var ib0: PackedInt32Array = PackedInt32Array()
var iw0: PackedFloat32Array = PackedFloat32Array()
var ib1: PackedInt32Array = PackedInt32Array()
var iw1: PackedFloat32Array = PackedFloat32Array()
var ifi: PackedInt32Array = PackedInt32Array() # 4 ints/quad
var imat: PackedInt32Array = PackedInt32Array() # 0=main, 1=trim_hi, 2=trim_sh
var isid: PackedInt32Array = PackedInt32Array() # strand/part ID per quad (0=default, 1..99=strand, 100+part=outfit part)
const PART_SID_BASE: int = 100
var cur_sid: int = 0
var next_sid: int = 1


static func _bone_to_part_sid(bone_id: int) -> int:
	if bone_id == 0:
		return PART_SID_BASE + 0 # torso
	if bone_id == 1:
		return PART_SID_BASE + 1 # head
	if bone_id == 2 or bone_id == 3:
		return PART_SID_BASE + 2 # left arm / pauldron / gauntlet
	if bone_id == 4 or bone_id == 5:
		return PART_SID_BASE + 3 # right arm / pauldron / gauntlet
	if bone_id == 6 or bone_id == 7:
		return PART_SID_BASE + 4 # left leg
	if bone_id == 8 or bone_id == 9:
		return PART_SID_BASE + 5 # right leg
	return 0


func setup(pos: Array[Vector3], nrm: Array[Vector3], b0: PackedInt32Array, w0: PackedFloat32Array,
		b1: PackedInt32Array, w1: PackedFloat32Array, part: PackedInt32Array, fi: PackedInt32Array) -> void:
	base_pos = pos
	base_nrm = nrm
	base_b0 = b0
	base_w0 = w0
	base_b1 = b1
	base_w1 = w1
	base_part = part
	base_fi = fi


func clear() -> void:
	iv.clear()
	ib0.clear(); iw0.clear(); ib1.clear(); iw1.clear()
	ifi.clear(); imat.clear(); isid.clear()
	cur_sid = 0
	next_sid = 1


func alloc_sid() -> int:
	var s: int = next_sid
	next_sid += 1
	return s


func add_iv(p: Vector3, b0: int, w0: float, b1: int, w1: float) -> int:
	var idx: int = iv.size()
	iv.append(p)
	ib0.append(b0); iw0.append(w0); ib1.append(b1); iw1.append(w1)
	return idx


func add_iq(i0: int, i1: int, i2: int, i3: int, mat_id: int) -> void:
	ifi.append(i0); ifi.append(i1); ifi.append(i2); ifi.append(i3)
	imat.append(mat_id)
	isid.append(cur_sid)


func add_shell_from_base(pred: Callable, inflate_spec: Variant, mat_fn: Callable) -> void:
	# Membuat cangkang 3D mulus (mendukung inflate konstan float atau Callable(p)->float bertingkat!)
	var prev_sid: int = cur_sid
	var v_map: Dictionary = {}
	var nf: int = base_fi.size() / 4
	var is_fn: bool = (inflate_spec is Callable)
	var inf_f: float = 0.0 if is_fn else float(inflate_spec)
	var inf_c: Callable = (inflate_spec as Callable) if is_fn else Callable()
	for fi: int in range(nf):
		var i0: int = base_fi[fi * 4 + 0]; var i1: int = base_fi[fi * 4 + 1]
		var i2: int = base_fi[fi * 4 + 2]; var i3: int = base_fi[fi * 4 + 3]
		var mid: Vector3 = (base_pos[i0] + base_pos[i1] + base_pos[i2] + base_pos[i3]) * 0.25
		var part_id: int = base_part[i0]
		if not (pred.call(mid, part_id) as bool):
			continue
		var ids: Array[int] = [i0, i1, i2, i3]
		var out_ids: Array[int] = [0, 0, 0, 0]
		for k: int in range(4):
			var bi: int = ids[k]
			if not v_map.has(bi):
				var infl: float = float(inf_c.call(base_pos[bi])) if is_fn else inf_f
				var p: Vector3 = base_pos[bi] + base_nrm[bi] * infl
				v_map[bi] = add_iv(p, base_b0[bi], base_w0[bi], base_b1[bi], base_w1[bi])
			out_ids[k] = int(v_map[bi])
		var mat_id: int = int(mat_fn.call(mid, part_id))
		cur_sid = PART_SID_BASE + part_id
		add_iq(out_ids[0], out_ids[1], out_ids[2], out_ids[3], mat_id)
	cur_sid = prev_sid


func add_loft(rings: Array, segs: int, mat_id: int, cap_bot: bool, cap_top: bool) -> void:
	var prev_sid: int = cur_sid
	if cur_sid == 0 and rings.size() > 0:
		var rd_first: Dictionary = rings[0] as Dictionary
		cur_sid = _bone_to_part_sid(int(rd_first.get("b0", -1)))
	var nr: int = rings.size()
	var grid: Array = []
	for ri: int in range(nr):
		var rd: Dictionary = rings[ri] as Dictionary
		var row: PackedInt32Array = PackedInt32Array()
		row.resize(segs)
		var pts: Array = rd["pts"] as Array
		var b0: int = int(rd["b0"]); var w0: float = float(rd["w0"])
		var b1: int = int(rd["b1"]); var w1: float = float(rd["w1"])
		for si: int in range(segs):
			row[si] = add_iv(pts[si] as Vector3, b0, w0, b1, w1)
		grid.append(row)
	for ri: int in range(nr - 1):
		var r0: PackedInt32Array = grid[ri] as PackedInt32Array
		var r1: PackedInt32Array = grid[ri + 1] as PackedInt32Array
		var m_r: int = int((rings[ri] as Dictionary).get("mat", mat_id))
		for si: int in range(segs):
			var sn: int = (si + 1) % segs
			add_iq(r0[si], r0[sn], r1[sn], r1[si], m_r)
	if cap_bot:
		var r0: PackedInt32Array = grid[0] as PackedInt32Array
		var rd0: Dictionary = rings[0] as Dictionary
		var avg: Vector3 = Vector3.ZERO
		for si: int in range(segs): avg += iv[r0[si]]
		avg /= float(segs)
		var ci: int = add_iv(avg, int(rd0["b0"]), float(rd0["w0"]), int(rd0["b1"]), float(rd0["w1"]))
		for si: int in range(segs):
			add_iq(ci, r0[(si + 1) % segs], r0[si], r0[si], int(rd0.get("mat", mat_id)))
	if cap_top:
		var rt: PackedInt32Array = grid[nr - 1] as PackedInt32Array
		var rdt: Dictionary = rings[nr - 1] as Dictionary
		var avg: Vector3 = Vector3.ZERO
		for si: int in range(segs): avg += iv[rt[si]]
		avg /= float(segs)
		var ci: int = add_iv(avg, int(rdt["b0"]), float(rdt["w0"]), int(rdt["b1"]), float(rdt["w1"]))
		for si: int in range(segs):
			add_iq(rt[si], rt[(si + 1) % segs], ci, ci, int(rdt.get("mat", mat_id)))
	cur_sid = prev_sid


func add_sphere(center: Vector3, radii: Vector3, b0: int, w0: float, b1: int, w1: float, mat_id: int, segs: int = 12, n_v: int = 8) -> void:
	var rings: Array = []
	for ri: int in range(n_v + 1):
		var t: float = float(ri) / float(n_v)
		var phi: float = lerpf(-PI * 0.46, PI * 0.46, t)
		var y: float = center.y + sin(phi) * radii.y
		var cp: float = cos(phi)
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			pts.append(Vector3(center.x + radii.x * cp * sin(th), y, center.z + radii.z * cp * cos(th)))
		rings.append({"pts": pts, "b0": b0, "w0": w0, "b1": b1, "w1": w1, "mat": mat_id})
	add_loft(rings, segs, mat_id, true, true)


func add_box(center: Vector3, half: Vector3, basis_rot: Basis, b0: int, mat_id: int) -> void:
	var prev_sid: int = cur_sid
	if cur_sid == 0:
		cur_sid = _bone_to_part_sid(b0)
	var corners: Array[Vector3] = [
		Vector3(-half.x, -half.y, -half.z), Vector3( half.x, -half.y, -half.z),
		Vector3( half.x,  half.y, -half.z), Vector3(-half.x,  half.y, -half.z),
		Vector3(-half.x, -half.y,  half.z), Vector3( half.x, -half.y,  half.z),
		Vector3( half.x,  half.y,  half.z), Vector3(-half.x,  half.y,  half.z),
	]
	var ids: Array[int] = []
	for c: Vector3 in corners:
		ids.append(add_iv(center + basis_rot * c, b0, 1.0, b0, 0.0))
	# 6 faces outward CCW
	add_iq(ids[4], ids[5], ids[6], ids[7], mat_id) # +Z
	add_iq(ids[1], ids[0], ids[3], ids[2], mat_id) # -Z
	add_iq(ids[5], ids[1], ids[2], ids[6], mat_id) # +X
	add_iq(ids[0], ids[4], ids[7], ids[3], mat_id) # -X
	add_iq(ids[7], ids[6], ids[2], ids[3], mat_id) # +Y
	add_iq(ids[0], ids[1], ids[5], ids[4], mat_id) # -Y
	cur_sid = prev_sid


func add_tapered_strand(base_pos: Vector3, tip_pos: Vector3, base_r: Vector2, mid_bend: Vector3, b0: int, w0: float, b1: int, w1: float, mat_id: int, tip_min: float = 0.08) -> void:
	# Helai rambut / jambul / pita meruncing organik 3D dengan strand ID unik untuk crease 1-px!
	cur_sid = alloc_sid()
	var segs: int = 8
	var axis: Vector3 = (tip_pos - base_pos).normalized()
	var up_ref: Vector3 = Vector3.UP if absf(axis.y) < 0.9 else Vector3.FORWARD
	var side_u: Vector3 = axis.cross(up_ref).normalized()
	var side_v: Vector3 = side_u.cross(axis).normalized()
	var rings: Array = []
	for ri: int in range(5):
		var t: float = float(ri) / 4.0
		var c_pos: Vector3 = base_pos.lerp(tip_pos, t) + mid_bend * sin(t * PI)
		var taper: float = maxf(pow(1.0 - t, 0.55), tip_min) if t < 0.99 else tip_min
		var ru: float = base_r.x * taper
		var rv: float = base_r.y * taper
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			pts.append(c_pos + side_u * (ru * cos(th)) + side_v * (rv * sin(th)))
		rings.append({"pts": pts, "b0": b0, "w0": w0, "b1": b1, "w1": w1, "mat": mat_id})
	add_loft(rings, segs, mat_id, true, true)

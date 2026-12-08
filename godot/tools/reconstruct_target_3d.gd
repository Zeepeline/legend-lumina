@tool
extends SceneTree
## 5-View Visual Hull -> Region-Aware Catmull-Clark Organic 3D Mesh + Linear Blend Skinning (LBS)
## 100% GDScript (0 file Python):
## 1. Mempertahankan 100% proporsi & siluet 5-View Visual Hull (tangan terpisah dari badan).
## 2. Region-tagged Shared-Vertex Mesh: menyambung mulus di bahu/pinggul/leher, tetapi MUSTAHIL menempel/menyangkut
##    antara lengan bawah-pinggul atau paha kiri-kanan saat berjalan.
## 3. Catmull-Clark Subdivision Surface (1 pass) + Taubin Polish -> kulit 3D bulat halus organik (bukan kotak Minecraft!).
## 4. Region-aware LBS weights -> semua sendi (leher, bahu, siku, pinggul, lutut) menyambung 100% saat Walk/Run.

const SRC_IMG_PATH: String = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/.user_uploaded/media_1796728418954_88e9bd0d.jpg"
const OUT_JSON_PATH: String = "/Users/herlambang/.gemini/antigravity/brain/4c379091-ece8-454f-8591-072584fd84dc/scratch/target_doll_3d_data.json"
const OUT_OBJ_PATH: String = "res://assets/rig_3d/target_doll_3d.obj"

const GRID_W: int = 24
const GRID_H: int = 44
const CX: int = 12

# Vertex region tags:
# 0 = shared/core (torso, head, shoulder joint, hip joint)
# 1 = armL (below armpit, y <= 22)
# 2 = armR (below armpit, y <= 22)
# 3 = legL (below crotch, y <= 11)
# 4 = legR (below crotch, y <= 11)

func _init() -> void:
	print_rich("[b]reconstruct_target_3d (Catmull-Clark Smooth + Region LBS):[/b] Memuat gambar target...")
	var src: Image = Image.load_from_file(SRC_IMG_PATH)
	if src == null or src.is_empty():
		push_error("Gagal memuat gambar target: %s" % SRC_IMG_PATH)
		quit(1)
		return
	if src.get_format() != Image.FORMAT_RGBA8:
		src.convert(Image.FORMAT_RGBA8)

	var views: Array[Image] = _extract_5_views(src)
	if views.size() != 5:
		push_error("Gagal mengekstrak 5 sudut")
		quit(1)
		return

	# 1. Mask isi bersih 5 sudut + celah pemisah tangan/lengan vs badan di S(0) & N(4)
	var masks: Array = []
	for vi: int in range(5):
		var m: PackedByteArray = PackedByteArray()
		m.resize(GRID_W * GRID_H)
		var im: Image = views[vi]
		for py: int in range(GRID_H):
			var y_up: int = (GRID_H - 1) - py
			for px: int in range(GRID_W):
				var c: Color = im.get_pixel(px, py)
				if c.a > 0.5:
					var is_out: bool = (c.r < 0.48 and c.g < 0.30 and c.b < 0.22)
					var touches_bg: bool = false
					if is_out:
						for nb: Vector2i in [Vector2i(-1,0), Vector2i(1,0), Vector2i(0,-1), Vector2i(0,1)]:
							var nx: int = px + nb.x; var ny: int = py + nb.y
							if nx < 0 or nx >= GRID_W or ny < 0 or ny >= GRID_H or im.get_pixel(nx, ny).a < 0.5:
								touches_bg = true
								break
					var is_arm_body_gap: bool = (vi == 0 or vi == 4) and is_out and y_up >= 11 and y_up <= 24 and abs(px - CX) >= 4 and abs(px - CX) <= 7
					m[py * GRID_W + px] = 0 if ((is_out and touches_bg) or is_arm_body_gap) else 1
				else:
					m[py * GRID_W + px] = 0
		masks.append(m)

	# 2. 5-View Visual Hull ASLI (tangan terpisah dari badan)
	var vox: Dictionary = {}
	var cos45: float = 0.70710678
	for y: int in range(GRID_H):
		var py: int = (GRID_H - 1) - y
		for z: int in range(-11, 12):
			for x: int in range(-11, 12):
				var u_s: float = float(CX) + float(x)
				var u_n: float = float(CX) - float(x)
				var u_w: float = float(CX) - float(z)
				var u_sw: float = float(CX) + (float(x) * cos45 - float(z) * cos45)
				var u_se: float = float(CX) + (-float(x) * cos45 - float(z) * cos45)
				var u_nw: float = float(CX) + (-float(x) * cos45 - float(z) * cos45)
				var u_ne: float = float(CX) + (float(x) * cos45 - float(z) * cos45)

				var ok_s: bool = _sample_mask(masks[0] as PackedByteArray, u_s, py, false)
				var ok_n: bool = _sample_mask(masks[4] as PackedByteArray, u_n, py, false)
				var ok_w: bool = _sample_mask(masks[2] as PackedByteArray, u_w, py, false)
				var ok_sw: bool = _sample_mask(masks[1] as PackedByteArray, u_sw, py, true)
				var ok_se: bool = _sample_mask(masks[1] as PackedByteArray, u_se, py, true)
				var ok_nw: bool = _sample_mask(masks[3] as PackedByteArray, u_nw, py, true)
				var ok_ne: bool = _sample_mask(masks[3] as PackedByteArray, u_ne, py, true)

				var ok_sn: bool = (ok_s and ok_n) if (y >= 11 and y <= 24 and abs(x) >= 4 and abs(x) <= 7) else (ok_s or ok_n)
				if ok_sn and ok_w:
					var diag_hits: int = int(ok_sw) + int(ok_se) + int(ok_nw) + int(ok_ne)
					if diag_hits >= 3:
						vox[Vector3i(x, y, z)] = true

	# 3. Bangun Region-Tagged Shared-Vertex Control Cage
	var dirs6: Array = [
		{"d": Vector3i( 0,  0,  1), "q": [[0,0,1],[1,0,1],[1,1,1],[0,1,1]]},
		{"d": Vector3i( 0,  0, -1), "q": [[1,0,0],[0,0,0],[0,1,0],[1,1,0]]},
		{"d": Vector3i( 1,  0,  0), "q": [[1,0,1],[1,0,0],[1,1,0],[1,1,1]]},
		{"d": Vector3i(-1,  0,  0), "q": [[0,0,0],[0,0,1],[0,1,1],[0,1,0]]},
		{"d": Vector3i( 0,  1,  0), "q": [[0,1,1],[1,1,1],[1,1,0],[0,1,0]]},
		{"d": Vector3i( 0, -1,  0), "q": [[0,0,0],[1,0,0],[1,0,1],[0,0,1]]},
	]

	var vert_map: Dictionary = {} # Vector4i(vx, vy, vz, region_key) -> int index
	var verts: Array[Vector3] = []
	var v_regions: PackedInt32Array = PackedInt32Array()
	var faces: Array = [] # [i0, i1, i2, i3, Color]

	for p_var: Variant in vox.keys():
		var p: Vector3i = p_var as Vector3i
		var py: int = (GRID_H - 1) - p.y
		var vox_reg: int = _voxel_region(p)
		for di: int in range(6):
			var spec: Dictionary = dirs6[di] as Dictionary
			var d: Vector3i = spec["d"] as Vector3i
			var nb_p: Vector3i = p + d
			if vox.has(nb_p) and _regions_compatible(vox_reg, _voxel_region(nb_p)):
				continue
			var qlist: Array = spec["q"] as Array
			var idxs: Array[int] = []
			for qi: int in range(4):
				var qp: Array = qlist[qi] as Array
				var vx: int = p.x + int(qp[0])
				var vy: int = p.y + int(qp[1])
				var vz: int = p.z + int(qp[2])
				# Di sendi bahu (vy >= 23) & sendi pinggul (vy >= 12), satukan ke region 0 agar menyambung organik!
				var r_key: int = vox_reg
				if (vox_reg == 1 or vox_reg == 2) and vy >= 23:
					r_key = 0
				elif (vox_reg == 3 or vox_reg == 4) and vy >= 12:
					r_key = 0
				var vk: Vector4i = Vector4i(vx, vy, vz, r_key)
				if not vert_map.has(vk):
					var ni: int = verts.size()
					vert_map[vk] = ni
					verts.append(Vector3(float(vx) - 0.5, float(vy), float(vz) - 0.5))
					v_regions.append(r_key)
				idxs.append(int(vert_map[vk]))
			var col: Color = _sample_clean_color(views, p, py, di)
			faces.append([idxs[0], idxs[1], idxs[2], idxs[3], col])

	print_rich("  - Control Cage: [b]%d[/b] verts, [b]%d[/b] faces" % [verts.size(), faces.size()])

	# 4. Pre-subdivision Soft Smoothing (meluruhkan tangga 90° voxel sebelum Catmull-Clark, tanpa mengecilkan volume!)
	verts = _soft_organic_smooth(verts, faces, 3, 0.45, -0.30, false)

	# 5. CATMULL-CLARK SUBDIVISION SURFACE (1 pass -> kulit 3D bulat halus organik)
	var sub: Dictionary = _catmull_clark(verts, v_regions, faces)
	verts = sub["verts"] as Array[Vector3]
	v_regions = sub["regions"] as PackedInt32Array
	faces = sub["faces"] as Array

	# 6. Post-subdivision Soft Organic Polish (kepala lebih lembut membulat bebas tangga + tubuh/pinggul organik mulus!)
	verts = _soft_organic_smooth(verts, faces, 6, 0.48, -0.36, true)

	# 6b. Sedikit panjangkan lengan & tangan (1.30x dari bahu y=24.2) agar ujung jari jelas melewati pinggul secara natural (3D & 2D sinkron!)
	for vi: int in range(verts.size()):
		if v_regions[vi] == 1 or v_regions[vi] == 2:
			var vp: Vector3 = verts[vi]
			if vp.y < 24.2:
				vp.y = 24.2 - (24.2 - vp.y) * 1.30
				verts[vi] = vp

	print_rich("  - Catmull-Clark Organic Mesh: [b]%d[/b] verts, [b]%d[/b] faces" % [verts.size(), faces.size()])

	# 7. Hitung Linear Blend Skinning (LBS) Bone Weights yang 100% region-aware!
	var out_verts: Array = []
	for vi: int in range(verts.size()):
		var v: Vector3 = verts[vi]
		var reg: int = v_regions[vi]
		var bw: Array = _compute_lbs_weights(v, reg)
		out_verts.append([
			snappedf(v.x, 0.001), snappedf(v.y, 0.001), snappedf(v.z, 0.001),
			int(bw[0]), snappedf(float(bw[1]), 0.001),
			int(bw[2]), snappedf(float(bw[3]), 0.001),
		])

	var out_faces: Array = []
	for fc_var: Variant in faces:
		var fc: Array = fc_var as Array
		var c: Color = fc[4] as Color
		out_faces.append([
			int(fc[0]), int(fc[1]), int(fc[2]), int(fc[3]),
			int(roundf(c.r * 255.0)), int(roundf(c.g * 255.0)), int(roundf(c.b * 255.0)),
		])

	# Simpan JSON untuk Viewer 3D LBS
	var f_json: FileAccess = FileAccess.open(OUT_JSON_PATH, FileAccess.WRITE)
	if f_json != null:
		f_json.store_string(JSON.stringify({
			"vox_count": vox.size(),
			"verts": out_verts,
			"faces": out_faces,
		}))
		f_json.close()

	# Simpan juga file 3D .obj organik halus sungguhan untuk Godot 4.7.2!
	var obj_lines: PackedStringArray = PackedStringArray()
	obj_lines.append("# Legenda Lumina - Catmull-Clark Organic 3D Base Doll (1:1 Target)")
	var obj_scale: float = 0.05
	for v: Vector3 in verts:
		obj_lines.append("v %.4f %.4f %.4f" % [v.x * obj_scale, v.y * obj_scale, v.z * obj_scale])
	for fc_var: Variant in faces:
		var fc: Array = fc_var as Array
		obj_lines.append("f %d %d %d %d" % [int(fc[0]) + 1, int(fc[1]) + 1, int(fc[2]) + 1, int(fc[3]) + 1])
	var f_obj: FileAccess = FileAccess.open(ProjectSettings.globalize_path(OUT_OBJ_PATH), FileAccess.WRITE)
	if f_obj != null:
		f_obj.store_string("\n".join(obj_lines) + "\n")
		f_obj.close()

	print_rich("[b]SELESAI:[/b] Organic Smooth Mesh (%d verts, %d faces) -> JSON & %s" % [verts.size(), faces.size(), OUT_OBJ_PATH])
	quit(0)


func _voxel_region(p: Vector3i) -> int:
	# Lengan di bawah ketiak (y <= 22, |x| >= 5): terpisah ketat dari torso & paha!
	if p.y >= 10 and p.y <= 22 and abs(p.x) >= 5:
		return 1 if p.x < 0 else 2
	# Kaki di bawah selangkangan (y <= 11): kaki kiri vs kanan terpisah ketat!
	if p.y <= 11:
		return 3 if p.x < 0 else 4
	return 0


func _regions_compatible(r1: int, r2: int) -> bool:
	if r1 == r2:
		return true
	if r1 == 0 or r2 == 0:
		return true
	return false


func _soft_organic_smooth(verts: Array[Vector3], faces: Array, iters: int, lam: float, mu: float, extra_head: bool) -> Array[Vector3]:
	var n: int = verts.size()
	var adj: Array = []
	adj.resize(n)
	for i: int in range(n):
		adj[i] = {}
	for fc_var: Variant in faces:
		var fc: Array = fc_var as Array
		for k: int in range(4):
			var a: int = int(fc[k])
			var b: int = int(fc[(k + 1) % 4])
			(adj[a] as Dictionary)[b] = true
			(adj[b] as Dictionary)[a] = true
	var pinned: PackedByteArray = PackedByteArray()
	pinned.resize(n)
	for i: int in range(n):
		pinned[i] = 1 if verts[i].y <= 0.05 else 0

	# Simpan radius rata-rata kepala agar smoothing kepala tetap mempertahankan ukuran 1:1
	var head_c: Vector3 = Vector3(0.0, 34.5, 0.0)
	var head_r0: float = 0.0
	var head_cnt: int = 0
	if extra_head:
		for v: Vector3 in verts:
			if v.y >= 28.0:
				head_r0 += (v - head_c).length()
				head_cnt += 1
		if head_cnt > 0:
			head_r0 /= float(head_cnt)

	var cur: Array[Vector3] = verts
	for _it: int in range(iters):
		cur = _laplacian_step_regional(cur, adj, pinned, lam, extra_head)
		cur = _laplacian_step_regional(cur, adj, pinned, mu, extra_head)

	# Kompensasi volume kepala agar kepala mulus lembut TANPA menyusut dari referensi!
	if extra_head and head_cnt > 0:
		var head_r1: float = 0.0
		for v: Vector3 in cur:
			if v.y >= 28.0:
				head_r1 += (v - head_c).length()
		head_r1 /= float(head_cnt)
		if head_r1 > 0.1:
			var sc: float = clampf(head_r0 / head_r1, 1.0, 1.07)
			for i: int in range(n):
				if cur[i].y >= 27.2:
					var blend: float = smoothstep(27.2, 29.2, cur[i].y)
					var d: Vector3 = cur[i] - head_c
					cur[i] = head_c + d * lerpf(1.0, sc, blend)
	return cur


func _laplacian_step_regional(verts: Array[Vector3], adj: Array, pinned_floor: PackedByteArray, factor: float, extra_head: bool) -> Array[Vector3]:
	var nxt: Array[Vector3] = []
	nxt.resize(verts.size())
	for i: int in range(verts.size()):
		var nbs: Dictionary = adj[i] as Dictionary
		if nbs.is_empty():
			nxt[i] = verts[i]
			continue
		var avg: Vector3 = Vector3.ZERO
		for nb_i: Variant in nbs.keys():
			avg += verts[int(nb_i)]
		avg /= float(nbs.size())
		var f_use: float = factor
		if extra_head and verts[i].y >= 27.8:
			# Kepala lebih halus & lembut (lebih kuat saat shrink, lebih ringan saat un-smooth)
			f_use = factor * 1.18 if factor > 0.0 else factor * 0.72
		var p: Vector3 = verts[i] + (avg - verts[i]) * f_use
		if pinned_floor[i] == 1:
			p.y = 0.0
		nxt[i] = p
	return nxt


func _catmull_clark(verts: Array[Vector3], v_regions: PackedInt32Array, faces: Array) -> Dictionary:
	var n_v: int = verts.size()
	var n_f: int = faces.size()

	# 1. Face points & per-vertex incident faces + smooth skin color accumulation
	var face_pts: Array[Vector3] = []
	face_pts.resize(n_f)
	var v_face_sum: Array[Vector3] = []
	var v_face_cnt: PackedInt32Array = PackedInt32Array()
	var v_col_sum: Array[Color] = []
	var v_col_cnt: PackedInt32Array = PackedInt32Array()
	v_face_sum.resize(n_v)
	v_face_cnt.resize(n_v)
	v_col_sum.resize(n_v)
	v_col_cnt.resize(n_v)
	for i: int in range(n_v):
		v_face_sum[i] = Vector3.ZERO
		v_col_sum[i] = Color(0, 0, 0, 0)

	# Edge map: Vector2i(min_v, max_v) -> Array of adjacent face indices
	var edge_faces: Dictionary = {}

	for fi: int in range(n_f):
		var fc: Array = faces[fi] as Array
		var i0: int = int(fc[0]); var i1: int = int(fc[1]); var i2: int = int(fc[2]); var i3: int = int(fc[3])
		var col: Color = fc[4] as Color
		var is_eye: bool = _is_eye_col(col)
		var fp: Vector3 = (verts[i0] + verts[i1] + verts[i2] + verts[i3]) * 0.25
		face_pts[fi] = fp
		var idxs: Array[int] = [i0, i1, i2, i3]
		for k: int in range(4):
			var vi: int = idxs[k]
			var vj: int = idxs[(k + 1) % 4]
			v_face_sum[vi] += fp
			v_face_cnt[vi] += 1
			if not is_eye:
				v_col_sum[vi] = Color(v_col_sum[vi].r + col.r, v_col_sum[vi].g + col.g, v_col_sum[vi].b + col.b, 1.0)
				v_col_cnt[vi] += 1
			var ek: Vector2i = Vector2i(mini(vi, vj), maxi(vi, vj))
			if not edge_faces.has(ek):
				edge_faces[ek] = [fi]
			else:
				(edge_faces[ek] as Array).append(fi)

	# 2. Edge points & per-vertex incident edge midpoints
	var v_edge_sum: Array[Vector3] = []
	var v_edge_cnt: PackedInt32Array = PackedInt32Array()
	v_edge_sum.resize(n_v)
	v_edge_cnt.resize(n_v)
	for i: int in range(n_v):
		v_edge_sum[i] = Vector3.ZERO

	var edge_idx_map: Dictionary = {} # Vector2i -> new vertex index
	var new_verts: Array[Vector3] = []
	var new_regions: PackedInt32Array = PackedInt32Array()

	# Reserve 0..n_v-1 for updated original vertices
	new_verts.resize(n_v)
	new_regions.resize(n_v)
	for i: int in range(n_v):
		new_regions[i] = v_regions[i]

	# Add face points (n_v .. n_v + n_f - 1)
	for fi: int in range(n_f):
		var fc: Array = faces[fi] as Array
		new_verts.append(face_pts[fi])
		new_regions.append(_combine_regions([
			v_regions[int(fc[0])], v_regions[int(fc[1])], v_regions[int(fc[2])], v_regions[int(fc[3])]
		]))

	# Add edge points
	for ek_var: Variant in edge_faces.keys():
		var ek: Vector2i = ek_var as Vector2i
		var va: Vector3 = verts[ek.x]
		var vb: Vector3 = verts[ek.y]
		var mid: Vector3 = (va + vb) * 0.5
		v_edge_sum[ek.x] += mid; v_edge_cnt[ek.x] += 1
		v_edge_sum[ek.y] += mid; v_edge_cnt[ek.y] += 1
		var efs: Array = edge_faces[ek] as Array
		var ep: Vector3 = mid
		if efs.size() == 2:
			ep = (va + vb + face_pts[int(efs[0])] + face_pts[int(efs[1])]) * 0.25
		if va.y <= 0.05 and vb.y <= 0.05:
			ep.y = 0.0
		edge_idx_map[ek] = new_verts.size()
		new_verts.append(ep)
		new_regions.append(_combine_regions([v_regions[ek.x], v_regions[ek.y]]))

	# 3. Update original vertices with Catmull-Clark stencil
	for i: int in range(n_v):
		var nf_i: int = v_face_cnt[i]
		var ne_i: int = v_edge_cnt[i]
		if nf_i > 0 and ne_i == nf_i:
			var q: Vector3 = v_face_sum[i] / float(nf_i)
			var r: Vector3 = v_edge_sum[i] / float(ne_i)
			var fn: float = float(nf_i)
			var p: Vector3 = (q + r * 2.0 + verts[i] * (fn - 3.0)) / fn
			if verts[i].y <= 0.05:
				p.y = 0.0
			new_verts[i] = p
		else:
			new_verts[i] = verts[i]

	# 4. Build 4 smooth child quads per original face (blend skin shading smoothly, keep eyes sharp!)
	var new_faces: Array = []
	for fi: int in range(n_f):
		var fc: Array = faces[fi] as Array
		var i0: int = int(fc[0]); var i1: int = int(fc[1]); var i2: int = int(fc[2]); var i3: int = int(fc[3])
		var col: Color = fc[4] as Color
		var is_eye: bool = _is_eye_col(col)
		var f_idx: int = n_v + fi
		var e01: int = int(edge_idx_map[Vector2i(mini(i0, i1), maxi(i0, i1))])
		var e12: int = int(edge_idx_map[Vector2i(mini(i1, i2), maxi(i1, i2))])
		var e23: int = int(edge_idx_map[Vector2i(mini(i2, i3), maxi(i2, i3))])
		var e30: int = int(edge_idx_map[Vector2i(mini(i3, i0), maxi(i3, i0))])
		var corners: Array[int] = [i0, i1, i2, i3]
		var quads: Array = [
			[i0, e01, f_idx, e30],
			[i1, e12, f_idx, e01],
			[i2, e23, f_idx, e12],
			[i3, e30, f_idx, e23],
		]
		for k: int in range(4):
			var c_out: Color = col
			var ci: int = corners[k]
			if not is_eye and v_col_cnt[ci] > 0:
				var avg_c: Color = Color(
					v_col_sum[ci].r / float(v_col_cnt[ci]),
					v_col_sum[ci].g / float(v_col_cnt[ci]),
					v_col_sum[ci].b / float(v_col_cnt[ci]),
					1.0
				)
				c_out = col.lerp(avg_c, 0.55)
			var q: Array = quads[k] as Array
			new_faces.append([int(q[0]), int(q[1]), int(q[2]), int(q[3]), c_out])

	return {"verts": new_verts, "regions": new_regions, "faces": new_faces}


func _combine_regions(regs: Array[int]) -> int:
	for r: int in regs:
		if r != 0:
			return r
	return 0


func _is_eye_col(c: Color) -> bool:
	return (c.b > c.r + 0.04) or (c.r > 0.88 and c.g > 0.90 and c.b > 0.92)


## Linear Blend Skinning (LBS) 100% region-aware — nol jari nyangkut paha, nol sendi putus!
## Bone IDs: 0=torso, 1=head, 2=armL_up, 3=armL_lo, 4=armR_up, 5=armR_lo, 6=legL_up, 7=legL_lo, 8=legR_up, 9=legR_lo
func _compute_lbs_weights(v: Vector3, reg: int) -> Array:
	var x: float = v.x
	var y: float = v.y

	# 1. Lengan Kiri (reg=1) & Lengan Kanan (reg=2) di bawah ketiak: PASTI 100% tulang lengan (sampai ujung jari!)
	if reg == 1 or reg == 2:
		var b_up: int = 2 if reg == 1 else 4
		var b_lo: int = 3 if reg == 1 else 5
		if y >= 19.5:
			return [b_up, 1.0, 0, 0.0]
		if y >= 16.5:
			var u_e: float = smoothstep(16.5, 19.5, y)
			return [b_up, u_e, b_lo, 1.0 - u_e]
		return [b_lo, 1.0, b_up, 0.0]

	# 2. Kaki Kiri (reg=3) & Kaki Kanan (reg=4) di bawah selangkangan:
	#    Transisi pinggul KONTINU (y = 9.0..14.2) agar menyambung natural ke pinggul/bokong tanpa menonjol runcing!
	if reg == 3 or reg == 4:
		var b_up: int = 6 if reg == 3 else 8
		var b_lo: int = 7 if reg == 3 else 9
		if y >= 9.2:
			var leg_w: float = 1.0 - smoothstep(9.2, 14.2, y)
			# Di sisi dalam selangkangan dekat x=0 & y tinggi, serahkan sebagian ke pelvis/torso agar tidak mencuat
			var inner_keep: float = lerpf(1.0, smoothstep(0.2, 1.8, absf(x)), smoothstep(9.6, 12.2, y))
			leg_w = clampf(leg_w * inner_keep, 0.0, 1.0)
			return [b_up, leg_w, 0, 1.0 - leg_w]
		if y >= 5.6:
			var u_k: float = smoothstep(5.6, 8.8, y)
			return [b_up, u_k, b_lo, 1.0 - u_k]
		return [b_lo, 1.0, b_up, 0.0]

	# 3. Region 0 (Core: Kepala, Torso, Sendi Bahu, Sendi Pinggul)
	# 3a. Kepala & transisi leher (y >= 26.8)
	if y >= 29.2:
		return [1, 1.0, 0, 0.0]
	if y >= 26.8:
		var u_n: float = smoothstep(26.8, 29.2, y)
		return [1, u_n, 0, 1.0 - u_n]

	# 3b. Sendi Bahu (y = 22.0..26.8, |x| >= 4.0)
	if absf(x) >= 4.0 and y >= 22.0 and y < 26.8:
		var b_up: int = 2 if x < 0.0 else 4
		var arm_w: float = smoothstep(4.0, 5.5, absf(x)) * (1.0 - smoothstep(24.5, 26.6, y))
		arm_w = clampf(arm_w, 0.0, 1.0)
		return [b_up, arm_w, 0, 1.0 - arm_w]

	# 3c. Sendi Pinggul (y <= 14.2) — formula PERSIS sama dengan reg 3/4 di atas sehingga 0% patahan!
	if y <= 14.2:
		var b_up: int = 6 if x < 0.0 else 8
		var leg_w: float = 1.0 - smoothstep(9.2, 14.2, y)
		var inner_keep: float = lerpf(1.0, smoothstep(0.2, 1.8, absf(x)), smoothstep(9.6, 12.2, y))
		leg_w = clampf(leg_w * inner_keep, 0.0, 1.0)
		return [b_up, leg_w, 0, 1.0 - leg_w]

	return [0, 1.0, 0, 0.0]


func _is_magenta(c: Color) -> bool:
	return c.r > 0.62 and c.b > 0.62 and c.g < 0.42


func _extract_5_views(src: Image) -> Array[Image]:
	var sw: int = src.get_width()
	var sh: int = src.get_height()
	var col_has: PackedByteArray = PackedByteArray()
	col_has.resize(sw)
	for x: int in range(sw):
		var cnt: int = 0
		for y: int in range(sh):
			if not _is_magenta(src.get_pixel(x, y)):
				cnt += 1
		col_has[x] = 1 if cnt > 12 else 0

	var segs: Array[Vector2i] = []
	var in_seg: bool = false
	var seg_start: int = 0
	for x: int in range(sw):
		if col_has[x] == 1 and not in_seg:
			in_seg = true; seg_start = x
		elif col_has[x] == 0 and in_seg:
			in_seg = false
			if x - seg_start > 30:
				segs.append(Vector2i(seg_start, x - 1))
	if in_seg and sw - seg_start > 30:
		segs.append(Vector2i(seg_start, sw - 1))
	if segs.size() != 5:
		return []

	var min_y: int = sh
	var max_y: int = 0
	for s: Vector2i in segs:
		for y: int in range(sh):
			for x: int in range(s.x, s.y + 1):
				if not _is_magenta(src.get_pixel(x, y)):
					if y < min_y: min_y = y
					if y > max_y: max_y = y

	var px_size: float = float(max_y - min_y + 1) / 42.0
	var palette: Array[Color] = [
		Color(255.0/255.0, 236.0/255.0, 198.0/255.0, 1.0),
		Color(250.0/255.0, 208.0/255.0, 168.0/255.0, 1.0),
		Color(220.0/255.0, 148.0/255.0, 106.0/255.0, 1.0),
		Color(115.0/255.0,  64.0/255.0,  44.0/255.0, 1.0),
		Color( 84.0/255.0,  44.0/255.0,  28.0/255.0, 1.0),
		Color(232.0/255.0, 242.0/255.0, 250.0/255.0, 1.0),
		Color(180.0/255.0, 212.0/255.0, 234.0/255.0, 1.0),
		Color( 30.0/255.0, 128.0/255.0, 188.0/255.0, 1.0),
		Color( 20.0/255.0,  82.0/255.0, 108.0/255.0, 1.0),
	]

	var out: Array[Image] = []
	for si: int in range(5):
		var s: Vector2i = segs[si]
		var cx_src: float = float(s.x + s.y) * 0.5
		var im: Image = Image.create(GRID_W, GRID_H, false, Image.FORMAT_RGBA8)
		for gy: int in range(GRID_H):
			var sy_f: float = float(min_y) + (float(gy - 1) + 0.5) * px_size
			for gx: int in range(GRID_W):
				var sx0: int = int(roundf(cx_src + float(gx - CX) * px_size))
				if sx0 < s.x - 1 or sx0 > s.y + 1:
					continue
				sx0 = clampi(sx0, 0, sw - 1)
				var sy0: int = clampi(int(roundf(sy_f)), 0, sh - 1)
				var mag_cnt: int = 0
				var best_counts: PackedInt32Array = PackedInt32Array()
				best_counts.resize(palette.size())
				var total_s: int = 0
				for oy: int in range(-2, 3):
					for ox: int in range(-2, 3):
						var xx: int = clampi(sx0 + ox, 0, sw - 1)
						var yy: int = clampi(sy0 + oy, 0, sh - 1)
						var c: Color = src.get_pixel(xx, yy)
						total_s += 1
						if _is_magenta(c):
							mag_cnt += 1
						else:
							best_counts[_nearest_pal(c, palette)] += 1
				if mag_cnt > total_s / 2:
					continue
				var best_i: int = 0
				var best_v: int = -1
				for pi: int in range(palette.size()):
					if best_counts[pi] > best_v:
						best_v = best_counts[pi]
						best_i = pi
				im.set_pixel(gx, gy, palette[best_i])
		if si == 0 or si == 4:
			for gy: int in range(GRID_H):
				for gx: int in range(CX):
					var mir_x: int = clampi(2 * CX - gx, 0, GRID_W - 1)
					im.set_pixel(gx, gy, im.get_pixel(mir_x, gy))
		out.append(im)
	return out


func _nearest_pal(c: Color, pal: Array[Color]) -> int:
	var best_i: int = 0
	var best_d: float = 9999.0
	for i: int in range(pal.size()):
		var p: Color = pal[i]
		var dr: float = c.r - p.r; var dg: float = c.g - p.g; var db: float = c.b - p.b
		var d: float = dr * dr + dg * dg + db * db
		if d < best_d:
			best_d = d; best_i = i
	return best_i


func _sample_mask(mask: PackedByteArray, u: float, py: int, relaxed: bool) -> bool:
	if py < 0 or py >= GRID_H: return false
	var ix: int = int(roundf(u))
	if ix >= 0 and ix < GRID_W and mask[py * GRID_W + ix] == 1: return true
	if relaxed:
		for dx: int in [-1, 1]:
			var nx: int = ix + dx
			if nx >= 0 and nx < GRID_W and mask[py * GRID_W + nx] == 1: return true
	return false


func _sample_clean_color(views: Array[Image], p: Vector3i, py: int, di: int) -> Color:
	var skin_main: Color = Color(250.0/255.0, 208.0/255.0, 168.0/255.0, 1.0)
	var skin_mid: Color = Color(224.0/255.0, 158.0/255.0, 118.0/255.0, 1.0)
	var col: Color = skin_main

	if di == 0:
		col = _safe_col(views[0], CX + p.x, py, skin_main)
	elif di == 1:
		col = _safe_col(views[4], CX - p.x, py, skin_main)
	elif di == 2 or di == 3:
		col = _safe_col(views[2], CX - p.z, py, skin_main)
		if p.y >= 29 and (col.b > col.r + 0.04 or (col.r > 0.88 and col.g > 0.90 and col.b > 0.92)):
			return skin_main
		if col.r < 0.48 and col.g < 0.30 and col.b < 0.22:
			return skin_mid
		return col.lerp(skin_main, 0.55)
	else:
		col = _safe_col(views[0], CX + p.x, py, skin_main)
		if col.b > col.r + 0.04 or (col.r > 0.88 and col.g > 0.90 and col.b > 0.92):
			return skin_main

	if col.r < 0.48 and col.g < 0.30 and col.b < 0.22:
		var v_idx: int = 0 if (di == 0 or di >= 4) else 4
		var ux: int = (CX + p.x) if (di == 0 or di >= 4) else (CX - p.x)
		for oy: int in [-1, 0, 1]:
			for ox: int in [-1, 0, 1]:
				var c2: Color = _safe_col(views[v_idx], ux + ox, py + oy, Color(0, 0, 0, 0))
				if c2.a > 0.5 and not (c2.r < 0.48 and c2.g < 0.30 and c2.b < 0.22) and not (c2.b > c2.r + 0.04):
					return c2
		return skin_mid
	return col


func _safe_col(im: Image, x: int, y: int, fallback: Color) -> Color:
	if x < 0 or x >= GRID_W or y < 0 or y >= GRID_H:
		return fallback
	var c: Color = im.get_pixel(x, y)
	return c if c.a > 0.5 else fallback

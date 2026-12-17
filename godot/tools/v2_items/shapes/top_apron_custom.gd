@tool
extends RefCounted
## Bentuk 3D item `top_apron`: Kemeja Kerja + Celemek Kerja Asli
## (kemeja dasar & lengan memakai mat = 0; bib depan celemek, rok celemek bawah pinggul depan/samping,
## saku celemek menonjol, tali bahu tegas >= 0.55 lebar, serta tali menyilang X + pita ikat belakang N(4)
## memakai mat = 1 kontras!).
## Menggunakan PART_SID_BASE terpisah (torso/arm_l/arm_r) untuk pass 2b 1px seam!
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# 1. Kemeja kerja dasar (mat = 0) + bib celemek depan, tali bahu, tali pinggang, & silang X belakang (mat = 1)
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			if mid.z > 1.0 and mid.y > 23.4 + absf(mid.x) * 1.15:
				return false
			return mid.y >= 14.0 and mid.y <= 25.4
		if part_id == 2 or part_id == 3:
			# Lengan kemeja kerja sampai siku (murni mat = 0, otomatis pakai PART_SID_BASE lengan -> 1px seam!)
			return mid.y >= 18.6 and mid.y <= 24.9
		return false

	var inflate_fn: Callable = func(p: Vector3) -> float:
		if absf(p.x) > 3.9 and p.y < 24.8:
			return 0.52 # lengan kemeja kerja
		# Bib celemek depan sedikit lebih menonjol di atas kemeja
		if p.z > 0.5 and absf(p.x) <= 2.95 and p.y >= 15.6 and p.y <= 23.0:
			return 0.68
		return 0.48

	var mat_fn: Callable = func(mid: Vector3, part_id: int) -> int:
		if part_id == 0:
			# Bib celemek depan lebar & kontras penuh di dada
			if mid.z > 0.45 and absf(mid.x) <= 2.85 and mid.y >= 15.5 and mid.y <= 22.8:
				return 1
			# Tali ikat pinggang celemek melingkar sampai belakang
			if mid.y >= 15.7 and mid.y <= 17.0:
				return 1
			# Tali bahu celemek tegas di bahu depan & atas
			if absf(absf(mid.x) - 2.10) <= 0.68 and mid.y >= 22.3 and mid.y <= 25.4:
				return 1
			# Tali bahu menyilang membentuk huruf X di punggung (terbaca ikonik di N/NW/NE!)
			if mid.z < -0.5 and mid.y >= 16.5 and mid.y <= 24.8:
				if absf((mid.y - 20.6) - mid.x * 1.35) <= 0.85:
					return 1
				if absf((mid.y - 20.6) + mid.x * 1.35) <= 0.85:
					return 1
		return 0

	mb.add_shell_from_base(pred, inflate_fn, mat_fn)

	# 2. Tali bahu celemek 3D tegas (>= 0.60 half-width) menempel rata bahu + simpul pita & ekor tali di punggung (N(4))
	mb.cur_sid = 0
	for sx: float in [-1.0, 1.0]:
		# Segmen depan tali bahu (menyambung bib ke bahu, mengikuti lengkung dada atas)
		mb.add_box(Vector3(sx * 2.10, 23.25, 2.55), Vector3(0.60, 1.20, 0.52), Basis(Vector3.RIGHT, deg_to_rad(-30.0)), 0, 1)
		# Segmen puncak bahu (menempel rata tanpa mencuat ke atas di SW/SE!)
		mb.add_box(Vector3(sx * 2.10, 24.55, 0.05), Vector3(0.60, 0.42, 1.95), Basis.IDENTITY, 0, 1)
		# Dua ujung pita tali celemek menggantung miring di belakang pinggang (N(4))
		mb.add_box(Vector3(sx * 1.05, 14.2, -3.48), Vector3(0.58, 1.75, 0.38), Basis(Vector3.FORWARD, deg_to_rad(sx * 16.0)), 0, 1)
	# Simpul pita ikat celemek di tengah punggung bawah
	mb.add_box(Vector3(0.0, 16.3, -3.55), Vector3(1.00, 0.76, 0.52), Basis.IDENTITY, 0, 1)

	# 3. Rok celemek bawah depan+samping (mat = 1, jatuh sampai pinggul bawah y=10.8!) & ujung kemeja belakang (mat = 0)
	mb.cur_sid = V2ItemMesh.PART_SID_BASE + 0
	var segs: int = 20
	var ring_specs: Array = [
		[10.8, 4.25, 3.22],
		[12.6, 4.18, 3.14],
		[14.4, 4.08, 3.04],
		[16.0, 3.96, 2.92],
	]
	var grid: Array = []
	for sp_var: Variant in ring_specs:
		var sp: Array = sp_var as Array
		var base_y: float = float(sp[0])
		var rx: float = float(sp[1])
		var rz: float = float(sp[2])
		var row: PackedInt32Array = PackedInt32Array()
		row.resize(segs)
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			var sn: float = sin(th)
			var cs: float = cos(th)
			var is_front: bool = (cs >= -0.18)
			# Panel depan+samping = rok celemek lebih panjang & sedikit lebih keluar; belakang = hem kemeja rapi lebih pendek
			var r_off: float = 0.24 if is_front else -0.05
			var y_back_lift: float = 0.0 if is_front else clampf((14.4 - base_y) * 0.45, 0.0, 1.55)
			row[si] = mb.add_iv(Vector3((rx + r_off) * sn, base_y + y_back_lift, -0.06 + (rz + r_off) * cs), 0, 1.0, 0, 0.0)
		grid.append(row)
	for ri: int in range(grid.size() - 1):
		var r0: PackedInt32Array = grid[ri] as PackedInt32Array
		var r1: PackedInt32Array = grid[ri + 1] as PackedInt32Array
		for si: int in range(segs):
			var sn_i: int = (si + 1) % segs
			var th_mid: float = ((float(si) + 0.5) / float(segs)) * TAU
			var quad_mat: int = 1 if cos(th_mid) >= -0.18 else 0
			mb.add_iq(r0[si], r0[sn_i], r1[sn_i], r1[si], quad_mat)
	mb.cur_sid = 0

	# 4. Saku kerja celemek menonjol 3D di depan pinggul (mat = 1)
	mb.add_box(Vector3(0.0, 13.75, 3.45), Vector3(2.15, 1.38, 0.46), Basis.IDENTITY, 0, 1)

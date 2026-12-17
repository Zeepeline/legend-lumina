@tool
extends RefCounted
## Bentuk 3D item `top_victorian_corset`: Jaket Korset / Bolero Aristokrat Victorian Punk
## (bahu puff-shoulder lembut ala Victorian, kerah renda/cravat tinggi di leher, pinggang korset tegas
## dengan sabuk & tali korset kuningan timbul, serta peplum pendek melingkar di pinggul yang menyatu di atas
## `bottom_skirt` maupun `bottom_pants`).
## Menggunakan PART_SID_BASE terpisah (torso/arm_l/arm_r) untuk pass 2b 1px seam!
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# 1. Badan korset jam-pasir (pinggang ramping, dada bolero tegap) + lengan panjang ber-manset kuningan!
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			return mid.y >= 14.2 and mid.y <= 25.8
		if part_id == 2 or part_id == 3:
			return mid.y >= 13.2 and mid.y <= 25.0
		return false

	var inflate_fn: Callable = func(p: Vector3) -> float:
		if absf(p.x) > 3.9 and p.y < 24.8:
			if p.y <= 15.0:
				return 0.74 # manset pergelangan rapi
			if p.y >= 21.5:
				return 0.82 # lengan atas menyambung mulus ke puff-shoulder
			return 0.50 # lengan bawah ramping elegan
		# Siluet jam-pasir korset: ramping ketat di perut/pinggang (y=15.5..19.5), sedikit penuh di dada atas
		var waist_t: float = clampf((p.y - 16.0) / 5.5, 0.0, 1.0)
		return lerpf(0.40, 0.68, waist_t)

	var mat_fn: Callable = func(mid: Vector3, part_id: int) -> int:
		if part_id == 0:
			# Garis sabuk pinggang korset ramping 1 px
			if mid.y >= 15.70 and mid.y <= 16.20:
				return 1
			# Garis tali korset ramping 1-2 px di tengah perut depan (bukan blok lebar!)
			if mid.z > 1.5 and absf(mid.x) <= 0.42 and mid.y >= 16.25 and mid.y <= 19.60:
				return 1
			# Garis tali korset ramping di punggung (arah N)
			if mid.z < -1.5 and absf(mid.x) <= 0.38 and mid.y >= 16.25 and mid.y <= 20.40:
				return 1
		if part_id == 2 or part_id == 3:
			# Manset renda/kuningan tipis 1 px di pergelangan
			if mid.y >= 13.40 and mid.y <= 13.98:
				return 1
		return 0

	mb.add_shell_from_base(pred, inflate_fn, mat_fn)

	# 2. Bahu puff-shoulder lembut ala Victorian (bone lengan -> arm_l_sid / arm_r_sid agar pass 2b menggambar seam 1px!)
	mb.cur_sid = 0
	for si: int in range(2):
		var sx: float = -1.0 if si == 0 else 1.0
		var arm_b: int = 2 if si == 0 else 4
		# Volume puff-shoulder membulat lembut & ikonik Victorian (mempertegas siluet jam-pasir!)
		mb.add_sphere(Vector3(sx * 5.05, 23.95, -0.08), Vector3(2.18, 1.96, 2.08), arm_b, 0.52, 0, 0.48, 0, 14, 8)
		# Lipatan bawah puff-shoulder halus bermaterial kain utama (mat=0)
		mb.add_sphere(Vector3(sx * 5.05, 22.05, -0.08), Vector3(1.56, 0.45, 1.54), arm_b, 0.72, 0, 0.28, 0, 12, 6)

	# 3. Kerah V/renda leher tipis 1-2 px rapi: dinding kain utama (mat=0) + lis tepi atas tipis (mat=1), cap dalam mat=0!
	mb.cur_sid = 0
	var c_segs: int = 18
	var c_rings: Array = []
	for sp_var: Variant in [
		[24.20, 4.55, 4.00, 0], # pangkal kerah bolero (mat=0)
		[26.18, 4.39, 3.91, 1], # awal lis renda tepi atas tipis (~1 px mat=1)
		[26.70, 4.48, 4.00, 1], # bibir luar renda (mat=1)
		[26.68, 4.24, 3.78, 0], # tepi dalam kerah -> cap_top memakai mat=0 agar tidak membentuk kubah kuning!
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0])
		var rx: float = float(sp[1])
		var rz: float = float(sp[2])
		var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(c_segs):
			var th: float = (float(si) / float(c_segs)) * TAU
			var cz: float = cos(th)
			var ruffle: float = 1.0 + (0.05 * cos(th * 8.0) if y >= 26.0 else 0.0)
			var front_dip: float = -1.75 * pow(maxf(0.0, cz), 2.0) if y >= 25.0 else 0.0
			var back_lift: float = 0.55 * pow(maxf(0.0, -cz), 2.0) if y >= 25.5 else 0.0
			pts.append(Vector3(rx * ruffle * sin(th), y + front_dip + back_lift, -0.18 + rz * ruffle * cz))
		c_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(c_rings, c_segs, 0, true, true)

	# Aksen bros renda mungil di pangkal kerah V (1-2 px rapi, bukan blok besar!) + garis tali korset ramping + gesper tipis!
	mb.add_sphere(Vector3(0.0, 22.8, 4.15), Vector3(0.48, 0.46, 0.36), 0, 1.0, 0, 0.0, 1, 10, 6)
	# Dua garis tali pengikat korset tipis di tengah perut depan
	mb.add_box(Vector3(0.0, 18.8, 4.18), Vector3(0.52, 0.20, 0.30), Basis.IDENTITY, 0, 1)
	mb.add_box(Vector3(0.0, 17.5, 4.18), Vector3(0.48, 0.20, 0.30), Basis.IDENTITY, 0, 1)
	# Gesper sabuk korset ramping di pinggang depan
	mb.add_box(Vector3(0.0, 15.95, 4.30), Vector3(0.52, 0.42, 0.34), Basis.IDENTITY, 0, 1)

	# 4. Peplum pendek melingkar di pinggul (mengembang anggun di atas `bottom_skirt` maupun `bottom_pants`!)
	mb.cur_sid = 0
	var p_segs: int = 22
	var p_rings: Array = []
	for sp_var: Variant in [
		[11.80, 4.82, 3.55, 1], # lis tepi bawah peplum tipis 1 px!
		[12.30, 4.74, 3.49, 0], # bidang lipit peplum bawah (mat=0)
		[14.20, 4.30, 3.16, 0], # bidang tengah peplum (mat=0)
		[15.60, 3.92, 2.88, 0], # pangkal peplum menyambung ke sabuk korset tipis (mat=0)
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0])
		var rx: float = float(sp[1])
		var rz: float = float(sp[2])
		var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(p_segs):
			var th: float = (float(si) / float(p_segs)) * TAU
			var sn: float = sin(th)
			var cs: float = cos(th)
			var pleat: float = 1.0 + (0.06 * cos(th * 6.0) if y < 14.5 else 0.0)
			var v_dip: float = (-0.55 * cs * cs) if y < 13.5 else 0.0
			pts.append(Vector3(rx * pleat * sn, y + v_dip, -0.10 + rz * pleat * cs))
		p_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(p_rings, p_segs, 0, false, false)

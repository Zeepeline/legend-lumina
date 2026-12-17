@tool
extends RefCounted
## Bentuk 3D item `top_victorian_coat`: Mantel Ekor Victorian Punk (tailcoat dengan kerah tegak tinggi,
## dada rompi/lapel kontras berkancing ganda & rantai saku kuningan, manset lengan ber-trim kuningan,
## serta ekor mantel terbelah memanjang di belakang dan terbuka di depan).
## Menggunakan PART_SID_BASE terpisah (torso/arm_l/arm_r) untuk pass 2b 1px seam!
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# 1. Badan tailcoat pas-badan + lengan panjang sampai manset pergelangan (PART_SID_BASE otomatis memisah torso/arm_l/arm_r!)
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			# Depan berhenti rapi di pinggul (y >= 14.2) agar celana kontras di bawahnya terlihat jelas!
			return mid.y >= 14.2 and mid.y <= 25.8
		if part_id == 2 or part_id == 3:
			return mid.y >= 13.0 and mid.y <= 25.0
		return false

	var inflate_fn: Callable = func(p: Vector3) -> float:
		if absf(p.x) > 3.9 and p.y < 24.8:
			if p.y <= 15.2:
				return 0.82 # manset Victorian sedikit mekar di pergelangan
			if p.y >= 22.0:
				return 0.72 # bahu jas tegas terstruktur
			return 0.60
		var chest_t: float = clampf((p.y - 16.5) / 7.5, 0.0, 1.0)
		return lerpf(0.54, 0.72, chest_t)

	var mat_fn: Callable = func(mid: Vector3, part_id: int) -> int:
		if part_id == 0:
			# Garis sabuk pinggang belakang & samping tipis 1 px
			if mid.y >= 15.65 and mid.y <= 16.15:
				return 1
			# Garis lapel / baris kancing halus 1 px di tengah dada (75-80% dada tampil kain mantel pekat!)
			if mid.z > 1.8 and mid.y >= 16.4 and mid.y <= 23.8 and absf(mid.x) <= 0.38:
				return 1
		if part_id == 2 or part_id == 3:
			# Manset lengan tipis 1 px di pergelangan (bahu murni kain mantel!)
			if mid.y >= 13.2 and mid.y <= 13.85:
				return 1
		return 0

	mb.add_shell_from_base(pred, inflate_fn, mat_fn)

	# 2. Kerah tegak tinggi Victorian: dinding kain utama (mat=0) + lis tepi atas tipis 1 px (mat=1), cap dalam mat=0!
	mb.cur_sid = 0
	var c_segs: int = 18
	var c_rings: Array = []
	for sp_var: Variant in [
		[24.20, 4.75, 4.15, 0], # pangkal kerah mantel (dinding utama mat=0)
		[26.35, 4.59, 4.05, 1], # awal lis tepi atas tipis (~1 px mat=1)
		[26.90, 4.66, 4.14, 1], # bibir luar atas kerah (mat=1)
		[26.87, 4.38, 3.86, 0], # tepi dalam kerah -> cap_top memakai mat=0 agar tidak banjir kuning dari kamera 35°!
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
			var front_dip: float = -2.35 * pow(maxf(0.0, cz), 1.8) if y >= 25.0 else 0.0
			var back_lift: float = 0.65 * pow(maxf(0.0, -cz), 2.0) if y >= 25.5 else 0.0
			pts.append(Vector3(rx * sin(th), y + front_dip + back_lift, -0.20 + rz * cz))
		c_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(c_rings, c_segs, 0, true, true)

	# 3. Aksen dada 3D ramping & elegan: gesper tipis, kancing kecil, bahu jas terstruktur kain utama (mat=0)!
	mb.cur_sid = 0
	# Gesper pinggang ramping
	mb.add_box(Vector3(0.0, 15.88, 4.38), Vector3(0.48, 0.40, 0.30), Basis.IDENTITY, 0, 1)
	for sx: float in [-1.0, 1.0]:
		# Sepasang kancing ganda mungil tajam di samping garis lapel tengah
		mb.add_box(Vector3(sx * 1.45, 21.1, 4.44), Vector3(0.30, 0.30, 0.28), Basis.IDENTITY, 0, 1)
		mb.add_box(Vector3(sx * 1.45, 18.6, 4.44), Vector3(0.30, 0.30, 0.28), Basis.IDENTITY, 0, 1)
		# Bahu jas terstruktur bermaterial kain utama (mat=0) pada bone lengan (arm_l_sid / arm_r_sid -> pass 2b seam tajam!)
		var arm_b: int = 2 if sx < 0.0 else 4
		mb.add_sphere(Vector3(sx * 4.75, 24.0, -0.10), Vector3(1.32, 0.62, 1.42), arm_b, 0.65, 0, 0.35, 0, 10, 6)

	# 4. Ekor mantel (coattails) panjang elegan di belakang (N/NW/NE/W/E) & terbuka lebar di depan (S/SW/SE)!
	#    Dua panel ekor dengan celah belahan belakang (split vent) tegas di punggung bawah!
	mb.cur_sid = 0
	var t_segs: int = 12
	for sx: float in [-1.0, 1.0]:
		var t_rings: Array = []
		for sp_var: Variant in [
			[ 6.00, sx * 2.85, 1.72, 0.86, -5.20, 1], # lis tepi bawah ekor tipis 1 px!
			[ 6.55, sx * 2.77, 1.80, 0.87, -5.06, 0], # bidang ekor bawah (belahan tengah jelas!)
			[10.80, sx * 2.35, 2.08, 0.92, -4.35, 0], # bidang ekor tengah
			[14.80, sx * 2.05, 2.20, 0.95, -3.55, 0], # pangkal ekor menyambung mulus ke pinggang mantel!
		]:
			var sp: Array = sp_var as Array
			var y: float = float(sp[0])
			var cx: float = float(sp[1])
			var rx: float = float(sp[2])
			var rz: float = float(sp[3])
			var zc: float = float(sp[4])
			var m: int = int(sp[5])
			var pts: Array = []
			for si: int in range(t_segs):
				var th: float = (float(si) / float(t_segs)) * TAU
				var sn: float = sin(th)
				var cs: float = cos(th)
				var wrap_z: float = 0.72 * maxf(0.0, sx * sn) * clampf((y - 7.0) / 8.0, 0.0, 1.0)
				pts.append(Vector3(cx + rx * sn, y, zc + rz * cs + wrap_z))
			t_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
		mb.add_loft(t_rings, t_segs, 0, true, true)

	# Sayap cutaway samping-pinggul (menyambungkan garis pinggang depan ke ekor belakang di W/E/SW/SE!)
	for sx: float in [-1.0, 1.0]:
		var side_rot: Basis = Basis(Vector3.UP, deg_to_rad(sx * 16.0)) * Basis(Vector3.FORWARD, deg_to_rad(-sx * 8.0))
		mb.add_box(Vector3(sx * 4.05, 12.6, -1.65), Vector3(0.62, 2.25, 1.85), side_rot, 0, 0)
		mb.add_box(Vector3(sx * 4.12, 10.45, -2.05), Vector3(0.58, 0.28, 1.60), side_rot, 0, 1)

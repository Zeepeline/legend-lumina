@tool
extends RefCounted
## Bentuk 3D item `top_heavy_plate`: Zirah Besar Ksatria (Greatplate baja tebal + gorget + tassets + pauldron baja raksasa + jubah perang penuh).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# 1. Cangkang Breastplate baja tebal berlapis + lengan PENUH hingga sarung tangan baja (gauntlets)
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			return mid.y >= 13.0 and mid.y <= 26.0
		if part_id == 2 or part_id == 3:
			return mid.y >= 9.5 and mid.y <= 25.0
		return false

	var inflate_fn: Callable = func(p: Vector3) -> float:
		if absf(p.x) > 3.9 and p.y < 24.8:
			if p.y <= 13.6:
				return 0.86 # sarung tangan baja (gauntlet) menutupi seluruh kepalan & jari
			if p.y <= 18.2:
				return 0.78 # pelindung lengan bawah baja (vambrace)
			return 0.84 # lengan atas zirah kokoh (rerebrace)
		var chest_t: float = clampf((p.y - 17.2) / 6.8, 0.0, 1.0)
		var base_inf: float = lerpf(0.90, 1.06, chest_t)
		if p.z > 0.5 and p.y >= 19.0 and p.y <= 24.8:
			base_inf += 0.24 # dada cuirass baja bidang membusung gagah
		return base_inf

	var mat_fn: Callable = func(mid: Vector3, part_id: int) -> int:
		if part_id == 0:
			if mid.y >= 15.8 and mid.y <= 17.3:
				return 1 # sabuk perang emas tebal
			if mid.y >= 24.9:
				return 1 # lis atas kerah gorget
		if part_id == 2 or part_id == 3:
			if mid.y >= 17.5 and mid.y <= 18.7:
				return 1 # lis pelindung siku baja (couter)
			if mid.y >= 13.1 and mid.y <= 14.3:
				return 1 # lis manset pergelangan gauntlet
		return 0

	mb.add_shell_from_base(pred, inflate_fn, mat_fn)

	# 2. Pelat dada baja depan (plastron berbidang) + aksen tulang dada & gesper sabuk emas berat
	mb.add_box(Vector3(0.0, 21.8, 4.55), Vector3(3.35, 2.45, 1.00), Basis(Vector3.RIGHT, deg_to_rad(-8.0)), 0, 0)
	mb.add_box(Vector3(0.0, 22.1, 5.20), Vector3(0.52, 2.05, 0.38), Basis(Vector3.RIGHT, deg_to_rad(-8.0)), 0, 1)
	mb.add_box(Vector3(0.0, 16.55, 5.25), Vector3(1.25, 0.90, 0.60), Basis.IDENTITY, 0, 1)

	# 3. Gorget pelindung leher tinggi (dasar baja, bibir atas lis emas tipis)
	var g_segs: int = 16
	var g_rings: Array = []
	for sp_var: Variant in [
		[24.4, 4.55, 4.10, 0],
		[25.6, 4.30, 3.85, 0],
		[26.6, 4.00, 3.55, 1],
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2]); var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(g_segs):
			var th: float = (float(si) / float(g_segs)) * TAU
			pts.append(Vector3(rx * sin(th), y, -0.15 + rz * cos(th)))
		g_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(g_rings, g_segs, 0, true, true)

	# 4. Pelindung pinggul berlapis (Tassets baja berlis emas bawah, berbelah tengah)
	for sx: float in [-1.0, 1.0]:
		var t_rot: Basis = Basis(Vector3.UP, deg_to_rad(sx * 18.0)) * Basis(Vector3.FORWARD, deg_to_rad(-sx * 12.0))
		mb.add_box(Vector3(sx * 3.15, 13.7, 3.00), Vector3(1.90, 2.10, 0.76), t_rot, 0, 0)
		mb.add_box(Vector3(sx * 3.35, 11.7, 3.20), Vector3(1.94, 0.52, 0.78), t_rot, 0, 1)
		var s_rot: Basis = Basis(Vector3.FORWARD, deg_to_rad(-sx * 14.0))
		mb.add_box(Vector3(sx * 4.95, 13.9, 0.15), Vector3(0.78, 2.20, 2.35), s_rot, 0, 0)
		mb.add_box(Vector3(sx * 5.15, 11.8, 0.15), Vector3(0.80, 0.52, 2.40), s_rot, 0, 1)

	# 5. Pauldron bahu BAJA RAKSASA & berlapis (dominan baja berkilau + puncak gagah + lis trim emas rapi!)
	for si: int in range(2):
		var sx: float = -1.0 if si == 0 else 1.0
		var arm_b: int = 2 if si == 0 else 4
		# Kubah pauldron baja raksasa (memperlebar bahu jauh dibanding top_iron_armor!)
		mb.add_sphere(Vector3(sx * 5.75, 24.35, -0.10), Vector3(3.05, 2.48, 2.88), arm_b, 0.40, 0, 0.60, 0, 16, 10)
		# Puncak bahu baja meruncing sedikit ke atas-luar (siluet vanguard gagah!)
		mb.add_sphere(Vector3(sx * 6.35, 26.05, -0.10), Vector3(1.85, 1.12, 2.15), arm_b, 0.35, 0, 0.65, 0, 14, 8)
		# Lis trim emas tipis di tepi bawah kubah utama (aksen mewah tanpa menenggelamkan baja!)
		mb.add_sphere(Vector3(sx * 6.20, 22.35, -0.10), Vector3(2.50, 0.72, 2.45), arm_b, 0.52, 0, 0.48, 1, 14, 6)
		# Pelat lapis bawah (lame baja) melindungi lengan atas
		mb.add_sphere(Vector3(sx * 5.95, 21.15, -0.10), Vector3(2.25, 1.05, 2.25), arm_b, 0.62, 0, 0.38, 0, 14, 8)
		# Pelindung siku 3D (couter baja) & manset gauntlet pergelangan
		var fore_b: int = 3 if si == 0 else 5
		mb.add_sphere(Vector3(sx * 5.35, 18.0, -0.30), Vector3(1.25, 1.05, 1.25), fore_b, 0.65, arm_b, 0.35, 0, 10, 6)
		mb.add_sphere(Vector3(sx * 5.25, 13.7, 0.10), Vector3(1.20, 0.72, 1.20), fore_b, 1.0, fore_b, 0.0, 1, 10, 6)

	# 6. Jubah perang penuh mengalir tebal & rapi di belakang (lebih lebar & panjang dari half-cape, bebas kait tipis di SW/SE!)
	var c_segs: int = 18
	var c_rings: Array = []
	for sp_var: Variant in [
		[ 6.2, 6.05, 1.18, -5.5],
		[11.0, 5.75, 1.15, -5.0],
		[16.0, 5.30, 1.08, -4.5],
		[21.0, 4.85, 0.98, -3.9],
		[25.0, 4.40, 0.85, -3.3],
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2]); var zc: float = float(sp[3])
		var pts: Array = []
		for si: int in range(c_segs):
			var th: float = (float(si) / float(c_segs)) * TAU
			var sn: float = sin(th)
			var arch_y: float = (1.15 * sn * sn) if y < 8.0 else 0.0
			var wave_z: float = 0.34 * cos(th * 5.0) if y < 18.0 else 0.0
			pts.append(Vector3(rx * sn, y + arch_y, zc + rz * cos(th) + wave_z))
		c_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": 1})
	mb.add_loft(c_rings, c_segs, 1, true, true)

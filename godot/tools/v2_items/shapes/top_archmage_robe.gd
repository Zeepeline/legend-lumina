@tool
extends RefCounted
## Bentuk 3D item `top_archmage_robe`: Jubah Agung Penyihir (jubah panjang berlapis emas + kerah tinggi & mantel bahu + lengan penuh & sarung tangan sihir + jubah belakang mengalir).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# 1. Badan jubah + lengan penuh sampai sarung tangan sihir (0 kulit lengan/tangan terbuka!)
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			return mid.y >= 13.0 and mid.y <= 25.8
		if part_id == 2 or part_id == 3:
			return mid.y >= 9.5 and mid.y <= 25.0
		return false

	var inflate_fn: Callable = func(p: Vector3) -> float:
		if absf(p.x) > 3.9 and p.y < 24.8:
			if p.y <= 13.5:
				return 0.72 # sarung tangan sihir rapat menutupi telapak & jari
			if p.y <= 17.5:
				return 0.84 # lengan lonceng penyihir yang megah & tegas
			return 0.72
		return 0.68

	var mat_fn: Callable = func(mid: Vector3, part_id: int) -> int:
		if part_id == 0:
			# Stola rune emas vertikal di tengah dada + sabuk pinggang emas
			if mid.z > 1.2 and absf(mid.x) <= 0.92 and mid.y >= 13.0:
				return 1
			if mid.y >= 15.6 and mid.y <= 17.0:
				return 1
		if part_id == 2 or part_id == 3:
			# Manset emas lengan lonceng & pergelangan sarung tangan
			if mid.y >= 13.3 and mid.y <= 15.0:
				return 1
		return 0

	mb.add_shell_from_base(pred, inflate_fn, mat_fn)

	# 2. Kerah tinggi penyihir agung & mantel bahu lebar berlis emas (siluet Archmage megah!)
	var c_segs: int = 18
	var c_rings: Array = []
	for sp_var: Variant in [
		[21.4, 6.25, 4.65, 1], # tepi bawah mantel bahu berlis emas
		[22.7, 5.95, 4.40, 0], # bidang mantel bahu
		[24.6, 5.20, 4.10, 0], # pangkal kerah
		[26.8, 4.65, 4.25, 1], # bibir kerah tinggi di belakang & samping leher
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2]); var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(c_segs):
			var th: float = (float(si) / float(c_segs)) * TAU
			var cz: float = cos(th)
			# Bagian depan kerah turun V rapi, bagian belakang naik megah
			var front_dip: float = -1.65 * pow(maxf(0.0, cz), 2.0) if y >= 25.5 else 0.0
			var back_lift: float = 0.85 * pow(maxf(0.0, -cz), 2.0) if y >= 25.5 else 0.0
			pts.append(Vector3(rx * sin(th), y + front_dip + back_lift, -0.25 + rz * cz))
		c_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(c_rings, c_segs, 0, true, true)

	# 3. Bros permata dada & gesper sabuk kristal emas
	mb.add_sphere(Vector3(0.0, 23.0, 4.55), Vector3(1.10, 1.15, 0.72), 0, 1.0, 0, 0.0, 1, 10, 6)
	mb.add_box(Vector3(0.0, 16.3, 4.80), Vector3(1.18, 0.85, 0.55), Basis.IDENTITY, 0, 1)

	# 4. Rok bawah jubah agung melebar rapi berlis emas bawah
	var r_segs: int = 18
	var r_rings: Array = []
	for sp_var: Variant in [
		[ 4.8, 5.25, 3.75, 1], # tepi bawah jubah berlis emas
		[ 6.2, 5.10, 3.65, 0],
		[10.2, 4.65, 3.35, 0],
		[15.4, 4.15, 2.95, 0],
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2]); var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(r_segs):
			var th: float = (float(si) / float(r_segs)) * TAU
			pts.append(Vector3(rx * sin(th), y, -0.10 + rz * cos(th)))
		r_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(r_rings, r_segs, 0, false, false)

	# 5. Jubah belakang panjang berkilau emas mengalir di punggung
	var k_segs: int = 16
	var k_rings: Array = []
	for sp_var: Variant in [
		[ 5.8, 5.75, 1.08, -5.3],
		[11.2, 5.45, 1.05, -4.8],
		[17.5, 5.05, 0.98, -4.3],
		[23.8, 4.55, 0.88, -3.5],
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2]); var zc: float = float(sp[3])
		var pts: Array = []
		for si: int in range(k_segs):
			var th: float = (float(si) / float(k_segs)) * TAU
			var sn: float = sin(th)
			var arch: float = (0.95 * sn * sn) if y < 7.5 else 0.0
			pts.append(Vector3(rx * sn, y + arch, zc + rz * cos(th)))
		k_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": 1})
	mb.add_loft(k_rings, k_segs, 1, true, true)

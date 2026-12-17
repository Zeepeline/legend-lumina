@tool
extends RefCounted
## Bentuk 3D item `hair_greathelm`: Ketopong Zirah Ksatria penuh (kubah baja mulus + visor gelap tajam + lis salib + jambul berkibar gagah).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# 1. Cangkang penuh ketopong baja membungkus kepala + celah visor horizontal gelap (tajam di S, SW, SE tanpa takik tepi!)
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id != 1:
			return false
		if mid.y < 27.6:
			return false
		# Celah visor horizontal tegas di depan mata (tinggi 1.35 unit -> 1-2px terisi outline gelap solid, 0 lubang transparan & 0 takik tepi!)
		if mid.z > 2.45 and absf(mid.x) < 3.05 and mid.y >= 31.80 and mid.y <= 33.15:
			return false
		return true

	var inflate_fn: Callable = func(p: Vector3) -> float:
		var crown_t: float = clampf((p.y - 33.0) / 5.2, 0.0, 1.0)
		var inf: float = lerpf(0.90, 1.12, crown_t)
		# Pelindung rahang & dagu depan (bevor) kokoh sedikit menonjol ke depan
		if p.z > 1.8 and p.y < 31.55:
			inf += 0.22
		if p.z < -1.5:
			inf += 0.16
		return inf

	var mat_fn: Callable = func(mid: Vector3, _part_id: int) -> int:
		# Lis alis emas tegas tepat di atas visor
		if mid.y >= 33.50 and mid.y <= 34.55 and mid.z > 0.2:
			return 1
		# Lis tepi bawah rahang/leher
		if mid.y <= 28.65:
			return 1
		# Lis vertikal tengah (gaya ketopong salib/vanguard)
		if mid.z > 2.0 and absf(mid.x) <= 0.78 and (mid.y <= 31.50 or mid.y >= 34.50):
			return 1
		return 0

	mb.add_shell_from_base(pred, inflate_fn, mat_fn)

	# 2. Pelindung pipi samping (menutup telinga & menjamin kontur samping mulus di SW/W/E/SE)
	mb.cur_sid = mb.alloc_sid()
	for sx: float in [-1.0, 1.0]:
		mb.add_sphere(Vector3(sx * 5.20, 31.3, 0.05), Vector3(1.24, 2.52, 2.55), 1, 1.0, 0, 0.0, 0, 10, 6)

	# 3. Dudukan punggung ketopong (crest fin logam emas di puncak helm, bebas tepi y=0 namun tetap gagah)
	mb.cur_sid = mb.alloc_sid()
	var fin_segs: int = 8
	var fin_rings: Array = []
	for sp_var: Variant in [
		[34.8,  4.4, 0.74, 0.88],
		[37.8,  2.8, 0.82, 1.00],
		[39.2,  0.2, 0.86, 1.08],
		[38.2, -3.0, 0.82, 1.00],
		[35.4, -5.5, 0.74, 0.88],
	]:
		var sp: Array = sp_var as Array
		var cy: float = float(sp[0]); var cz: float = float(sp[1]); var rx: float = float(sp[2]); var ry: float = float(sp[3])
		var pts: Array = []
		for si: int in range(fin_segs):
			var th: float = (float(si) / float(fin_segs)) * TAU
			pts.append(Vector3(rx * cos(th), cy + ry * sin(th), cz))
		fin_rings.append({"pts": pts, "b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": 1})
	mb.add_loft(fin_rings, fin_segs, 1, true, true)

	# 4. Jambul ksatria (knight plume) TEBAL & BERKIBAR DRAMATIS ke belakang (margin aman y>=1 semua 8 arah!)
	mb.add_tapered_strand(Vector3(0.0, 38.7,  0.6), Vector3(0.0, 38.0, -6.6), Vector2(1.64, 1.74), Vector3(0.0, 1.92, -0.3), 1, 1.0, 0, 0.0, 1, 0.30)
	mb.add_tapered_strand(Vector3(0.0, 38.3, -2.0), Vector3(0.0, 32.8, -9.0), Vector2(1.68, 1.74), Vector3(0.0, 1.60, -1.0), 1, 1.0, 0, 0.0, 1, 0.24)
	mb.add_tapered_strand(Vector3(0.0, 34.8, -5.8), Vector3(0.0, 28.0, -8.4), Vector2(1.46, 1.46), Vector3(0.0, 0.42, -1.0), 1, 1.0, 0, 0.0, 2, 0.20)

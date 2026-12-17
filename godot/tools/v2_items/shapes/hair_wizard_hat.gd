@tool
extends RefCounted
## Bentuk 3D item `hair_wizard_hat`: Topi Penyihir Runcing (pinggiran lebar melengkung + pita emas + kerucut lancip melengkung ke belakang + rambut samping rapi di bawah topi).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# 1. Cangkang rambut rapi membingkai belakang & sisi kepala di bawah pinggiran topi (agar tidak tampak botak di bawah topi!)
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id != 1:
			return false
		if mid.y < 28.0 or mid.y > 34.6:
			return false
		if mid.z > 1.85 and absf(mid.x) < 3.70 and mid.y <= 33.8:
			return false
		return true

	mb.add_shell_from_base(pred, 0.72, func(_m: Vector3, _p: int) -> int: return 0)

	# 2. Pinggiran topi lebar bergelombang halus (wide wizard brim, duduk pas di dahi agar kerucut menjulang tajam di semua 8 arah!)
	mb.cur_sid = mb.alloc_sid()
	var b_segs: int = 18
	var b_rings: Array = []
	for sp_var: Variant in [
		[33.9, 8.35, 7.65, 1], # tepi luar pinggiran topi (lis emas tipis!)
		[34.1, 7.90, 7.25, 0], # batas lis emas tipis ke bidang brim
		[34.6, 6.85, 6.40, 0], # bidang pinggiran topi
		[35.0, 5.28, 5.12, 0], # pangkal mahkota topi (menutupi lebar kepala base mesh)
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2]); var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(b_segs):
			var th: float = (float(si) / float(b_segs)) * TAU
			var sn: float = sin(th); var cs: float = cos(th)
			var wave: float = (-0.18 * cs * cs - 0.28 * sn * sn) if rx > 6.5 else 0.0
			pts.append(Vector3(rx * sn, y + wave, -0.30 + rz * cs))
		b_rings.append({"pts": pts, "b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(b_rings, b_segs, 0, true, true)

	# 3. Kerucut topi penyihir RUNCING TAJAM menjulang tegas di semua 8 arah (bebas y=0 di S/SW/SE & runcing jelas di N/NW/NE!)
	mb.cur_sid = mb.alloc_sid()
	var c_segs: int = 14
	var c_rings: Array = []
	for sp_var: Variant in [
		[34.9,  0.00, -0.25, 5.18, 5.04, 1], # pita topi emas bawah
		[35.7,  0.00, -0.28, 4.90, 4.76, 1], # pita topi emas atas (ramping & elegan)
		[37.1,  0.06, -0.30, 4.10, 3.98, 0], # tubuh kerucut bawah (menutup kepala y=37)
		[38.6,  0.18, -0.32, 2.95, 2.86, 0], # bahu kerucut menyempit tajam (menutup puncak kepala 38.24)
		[40.2,  0.40, -0.34, 1.82, 1.76, 0], # leher kerucut ramping
		[41.6,  0.66, -0.44, 1.02, 0.98, 0], # ujung kerucut meruncing stabil di SS=3
		[43.1,  1.00, -0.52, 0.38, 0.36, 1], # ujung lancip tajam berlis emas di semua 8 arah (0 sel y=0 di idle/walk/run)!
	]:
		var sp: Array = sp_var as Array
		var cy: float = float(sp[0]); var cx: float = float(sp[1]); var cz: float = float(sp[2])
		var rx: float = float(sp[3]); var rz: float = float(sp[4]); var m: int = int(sp[5])
		var pts: Array = []
		for si: int in range(c_segs):
			var th: float = (float(si) / float(c_segs)) * TAU
			pts.append(Vector3(cx + rx * sin(th), cy, cz + rz * cos(th)))
		c_rings.append({"pts": pts, "b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(c_rings, c_segs, 0, true, true)

	# 4. Gesper bintang/kotak emas di depan pita topi
	mb.add_box(Vector3(0.0, 35.45, 4.78), Vector3(1.10, 0.85, 0.52), Basis.IDENTITY, 1, 1)

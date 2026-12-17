@tool
extends RefCounted
## Bentuk 3D item `hair_tophat`: Topi Tinggi Victorian Punk (rambut pendek rapi di pelipis & tengkuk +
## pinggiran topi oval melengkung naik di kanan-kiri bebas menutupi mata + mahkota silinder tegak
## berpinggang ramping dan melebar rata di puncak + pita kuningan tebal + sepasang lensa goggles mini).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# 1. Rambut pendek rapi membingkai belakang & pelipis bawah di bawah pinggiran topi (wajah & mata 100% bebas!)
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id != 1:
			return false
		if mid.y < 29.0 or mid.y > 35.4:
			return false
		# Buka wajah depan cukup lebar agar kedua mata ekspresif dan bebas dari rambut/brim!
		if mid.z > 1.35 and absf(mid.x) < 4.10 and mid.y <= 34.8:
			return false
		return true

	mb.add_shell_from_base(pred, 0.58, func(_m: Vector3, _p: int) -> int: return 0)

	# 2. Pinggiran topi (brim) oval melengkung naik di kanan-kiri (duduk di atas alis -> mata 100% terlihat!)
	mb.cur_sid = mb.alloc_sid()
	var b_segs: int = 22
	var b_rings: Array = []
	for sp_var: Variant in [
		[34.95, 7.25, 5.80, 0], # tepi bawah luar brim (ramping di depan-belakang agar tidak menutup mata!)
		[35.45, 7.35, 5.85, 0], # bibir luar brim melengkung naik di kiri-kanan
		[35.45, 5.90, 5.15, 0], # bidang atas brim
		[35.40, 4.75, 4.45, 0], # pangkal pertemuan brim dengan mahkota silinder
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0])
		var rx: float = float(sp[1])
		var rz: float = float(sp[2])
		var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(b_segs):
			var th: float = (float(si) / float(b_segs)) * TAU
			var sn: float = sin(th)
			var cs: float = cos(th)
			# Lengkungan khas Top Hat Victorian: sisi kiri-kanan melengkung naik, depan sedikit terangkat di atas mata!
			var side_curl: float = (0.78 * sn * sn) if rx > 5.4 else 0.0
			var front_lift: float = (0.38 * maxf(0.0, cs)) if rx > 5.4 else 0.0
			pts.append(Vector3(rx * sn, y + side_curl + front_lift, -0.35 + rz * cs))
		b_rings.append({"pts": pts, "b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(b_rings, b_segs, 0, true, true)

	# 3. Mahkota silinder tegak Victorian: ramping di pinggang lalu MELEBAR TEGAS ke puncak RATA (bukan bowler bulat!)
	#    Tinggi puncak y = 39.75 dengan radius rata rx = 4.90, rz = 4.45 (cek bebas y == 0 di idle/walk/run!)
	mb.cur_sid = mb.alloc_sid()
	var c_segs: int = 20
	var c_rings: Array = []
	for sp_var: Variant in [
		[35.25, 4.78, 4.48, 0], # pangkal mahkota di atas kepala
		[36.30, 4.32, 4.08, 0], # pinggang silinder sedikit menyempit (bell-crown elegan!)
		[37.55, 4.48, 4.20, 0], # dinding silinder tegak mulai melebar
		[38.80, 4.72, 4.38, 0], # melebar tegas menuju puncak stovepipe
		[39.70, 4.92, 4.50, 0], # bibir puncak RATA dan tajam (siluet Top Hat sejati!)
	]:
		var sp: Array = sp_var as Array
		var cy: float = float(sp[0])
		var rx: float = float(sp[1])
		var rz: float = float(sp[2])
		var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(c_segs):
			var th: float = (float(si) / float(c_segs)) * TAU
			pts.append(Vector3(rx * sin(th), cy, -0.35 + rz * cos(th)))
		c_rings.append({"pts": pts, "b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(c_rings, c_segs, 0, true, true)

	# 4. Pita kuningan tebal menonjol melingkari pangkal mahkota (kontras tinggi di 8 arah!)
	mb.cur_sid = mb.alloc_sid()
	var p_rings: Array = []
	for sp_var: Variant in [
		[35.40, 4.96, 4.66, 1],
		[36.10, 4.76, 4.48, 1],
		[36.80, 4.62, 4.36, 1],
	]:
		var sp: Array = sp_var as Array
		var cy: float = float(sp[0])
		var rx: float = float(sp[1])
		var rz: float = float(sp[2])
		var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(c_segs):
			var th: float = (float(si) / float(c_segs)) * TAU
			pts.append(Vector3(rx * sin(th), cy, -0.35 + rz * cos(th)))
		p_rings.append({"pts": pts, "b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(p_rings, c_segs, 1, true, true)

	# 5. Sepasang lensa goggles kuningan mini terpisah jelas di sisi depan pita topi (O-O Victorian Punk!)
	mb.cur_sid = mb.alloc_sid()
	for sx: float in [-1.0, 1.0]:
		# Bingkai kuningan menonjol
		mb.add_sphere(Vector3(sx * 1.80, 36.45, 4.25), Vector3(1.20, 1.18, 0.85), 1, 1.0, 0, 0.0, 1, 12, 8)
		# Lensa kaca gelap jelas di tengah bingkai (TRIM_SH)
		mb.add_sphere(Vector3(sx * 1.80, 36.45, 4.86), Vector3(0.76, 0.72, 0.42), 1, 1.0, 0, 0.0, 2, 10, 6)
	# Jembatan hidung tipis di antara kedua lensa + paku samping pita
	mb.add_box(Vector3(0.0, 36.48, 4.45), Vector3(0.55, 0.28, 0.38), Basis.IDENTITY, 1, 1)
	for sx: float in [-1.0, 1.0]:
		mb.add_box(Vector3(sx * 4.78, 36.10, -0.10), Vector3(0.42, 0.62, 0.62), Basis.IDENTITY, 1, 2)

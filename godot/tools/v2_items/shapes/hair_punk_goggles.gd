@tool
extends RefCounted
## Bentuk 3D item `hair_punk_goggles`: Rambut Victorian Punk (mahkota berjambul tajam bertekstur +
## pelipis/samping lebih rapi bergaya undercut + tengkuk berhelai + kacamata goggles kuningan ganda
## dengan dua lensa terpisah jelas dan tali pengikat melingkar rapi penuh di belakang kepala).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# 1. Cangkang rambut undercut Victorian Punk:
	#    Samping/pelipis rapat rapi, tengkuk penuh bertekstur, dahi bebas untuk poni & goggles.
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id != 1:
			return false
		# Telinga & pelipis bawah terbuka bersih (undercut vibe!)
		if absf(mid.x) > 4.20 and mid.y >= 29.8 and mid.y <= 34.4 and mid.z >= -1.2 and mid.z <= 1.6:
			return false
		if mid.z > 0.6:
			var brow_y: float = 35.6 - 0.08 * mid.x * mid.x
			return mid.y >= brow_y
		return mid.y >= 29.8

	var inflate_fn: Callable = func(p: Vector3) -> float:
		var t_y: float = clampf((p.y - 33.4) / 4.8, 0.0, 1.0)
		var st_y: float = t_y * t_y * (3.0 - 2.0 * t_y)
		var base_inf: float = lerpf(0.38, 0.80, st_y)
		if p.y < 36.5 and absf(p.x) > 3.2:
			base_inf = 0.34
		if p.z < -1.8:
			base_inf += 0.14 # sedikit lebih rapat di belakang agar tali goggles terlihat penuh di N!
		return base_inf

	mb.add_shell_from_base(pred, inflate_fn, func(_m: Vector3, _p: int) -> int: return 0)

	# 2. Mahkota rambut berjambul tajam bertekstur ala Victorian Punk (tiap helai punya strand ID unik!)
	# Jambul puncak utama meruncing dinamis ke atas-belakang (siluet punk tajam, bebas y == 0!)
	mb.add_tapered_strand(Vector3(0.0, 37.3, 2.0), Vector3(0.0, 39.9, -3.0), Vector2(2.05, 1.50), Vector3(0.0, 1.50, -0.25), 1, 1.0, 0, 0.0, 0, 0.14)
	mb.add_tapered_strand(Vector3(0.0, 37.5, -0.8), Vector3(0.0, 39.1, -6.4), Vector2(1.90, 1.38), Vector3(0.0, 1.05, -0.35), 1, 1.0, 0, 0.0, 0, 0.14)
	# Lapisan jambul kiri-kanan miring tajam ke atas-luar-belakang (bertekstur tajam, bukan helm polos!)
	for sx: float in [-1.0, 1.0]:
		mb.add_tapered_strand(
			Vector3(sx * 1.65, 37.2, 1.4),
			Vector3(sx * 3.85, 39.4, -2.5),
			Vector2(1.70, 1.28),
			Vector3(sx * 0.55, 1.05, -0.15),
			1, 1.0, 0, 0.0, 0, 0.14
		)
		mb.add_tapered_strand(
			Vector3(sx * 2.40, 36.8, -0.7),
			Vector3(sx * 4.80, 38.2, -4.5),
			Vector2(1.60, 1.22),
			Vector3(sx * 0.62, 0.72, -0.25),
			1, 1.0, 0, 0.0, 0, 0.14
		)
		# Helai pelipis pendek tajam membingkai undercut
		mb.add_tapered_strand(
			Vector3(sx * 3.85, 36.2, 1.6),
			Vector3(sx * 4.60, 33.8, 0.4),
			Vector2(1.18, 0.86),
			Vector3(sx * 0.20, 0.05, 0.05),
			1, 1.0, 0, 0.0, 0, 0.22
		)

	# 3. Poni punk tajam mengintip di bawah goggles (mata 100% bebas!)
	mb.add_tapered_strand(Vector3(0.0, 35.3, 4.1), Vector3(0.0, 33.9, 5.05), Vector2(1.30, 0.80), Vector3(0.0, 0.08, 0.22), 1, 1.0, 0, 0.0, 0, 0.14)
	for sx: float in [-1.0, 1.0]:
		mb.add_tapered_strand(
			Vector3(sx * 2.65, 35.3, 3.7),
			Vector3(sx * 3.80, 33.7, 4.45),
			Vector2(1.35, 0.85),
			Vector3(sx * 0.22, 0.05, 0.25),
			1, 1.0, 0, 0.0, 0, 0.14
		)

	# 4. Ujung tengkuk berhelai punk tajam di belakang (3 helai berlapis di N/NW/NE!)
	mb.add_tapered_strand(Vector3(0.0, 32.3, -4.2), Vector3(0.0, 28.4, -5.8), Vector2(1.70, 1.18), Vector3(0.0, -0.10, -0.30), 1, 1.0, 0, 0.0, 0, 0.14)
	for sx: float in [-1.0, 1.0]:
		mb.add_tapered_strand(
			Vector3(sx * 2.25, 32.5, -3.8),
			Vector3(sx * 3.50, 28.9, -5.5),
			Vector2(1.52, 1.12),
			Vector3(sx * 0.30, -0.10, -0.25),
			1, 1.0, 0, 0.0, 0, 0.14
		)

	# 5. Tali pengikat goggles melingkar PENUH di luar rambut (terbaca tegas & rapi melingkar di N/NW/NE/W/E!)
	mb.cur_sid = mb.alloc_sid()
	var s_segs: int = 22
	var s_rings: Array = []
	for sp_var: Variant in [
		[35.05, 5.48, 5.52, 2], # lis bawah tali goggles
		[35.42, 5.66, 5.72, 1], # pita utama tali goggles (tampak penuh di luar rambut belakang N!)
		[36.22, 5.56, 5.62, 1], # tepi atas tali goggles
	]:
		var sp: Array = sp_var as Array
		var sy: float = float(sp[0])
		var rx: float = float(sp[1])
		var rz: float = float(sp[2])
		var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(s_segs):
			var th: float = (float(si) / float(s_segs)) * TAU
			var cs: float = cos(th)
			var tilt_y: float = -0.35 * maxf(0.0, -cs)
			pts.append(Vector3(rx * sin(th), sy + tilt_y, -0.22 + rz * cs))
		s_rings.append({"pts": pts, "b0": 1, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(s_rings, s_segs, 1, true, true)

	# 6. Kacamata goggles kuningan GANDA TERPISAH JELAS di dahi/atas poni (O-O ikonik di S/SW/SE/W/E!)
	mb.cur_sid = mb.alloc_sid()
	for sx: float in [-1.0, 1.0]:
		# Bingkai tabung goggles kuningan bulat tegas (TRIM_HI)
		mb.add_sphere(Vector3(sx * 2.05, 36.15, 4.78), Vector3(1.36, 1.42, 1.00), 1, 1.0, 0, 0.0, 1, 12, 8)
		# Lensa gelap lebar di tengah bingkai (TRIM_SH) agar dua lensa bulat terbaca jelas pada 48x48!
		mb.add_sphere(Vector3(sx * 2.05, 36.15, 5.48), Vector3(0.88, 0.88, 0.46), 1, 1.0, 0, 0.0, 2, 10, 6)
		# Engsel kuningan samping
		mb.add_box(Vector3(sx * 5.25, 35.75, 1.35), Vector3(0.55, 0.72, 0.72), Basis.IDENTITY, 1, 1)
	# Jembatan hidung tipis di antara dua lensa
	mb.add_box(Vector3(0.0, 36.18, 5.02), Vector3(0.58, 0.30, 0.40), Basis.IDENTITY, 1, 1)
	# Gesper kuningan rapi di belakang tali goggles (terbaca keren di arah N!)
	mb.add_box(Vector3(0.0, 35.42, -5.85), Vector3(1.15, 0.90, 0.48), Basis.IDENTITY, 1, 2)
	mb.add_box(Vector3(0.0, 35.42, -5.98), Vector3(0.58, 0.56, 0.36), Basis.IDENTITY, 1, 1)

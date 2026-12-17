@tool
extends RefCounted
## Bentuk 3D item `top_archer_cloak`: Jubah Pemanah lengkap (tunik kulit pengintai + bracer & sarung tangan panah + selempang + jubah bahu + quiver panah 3D di punggung).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# 1. Tunik kulit pengintai + lengan penuh dengan pelindung lengan (bracer) & sarung tangan panah hingga kepalan
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id == 0:
			return mid.y >= 12.8 and mid.y <= 26.2
		if part_id == 2 or part_id == 3:
			return mid.y >= 9.5 and mid.y <= 25.0
		return false

	var inflate_fn: Callable = func(p: Vector3) -> float:
		if absf(p.x) > 3.9 and p.y < 24.8:
			if p.y <= 13.6:
				return 0.72 # sarung tangan panah kulit menutup rapat jari & telapak
			if p.y <= 18.0:
				return 0.66 # bracer kulit pelindung tali busur di lengan bawah
			return 0.64 # lengan tunik pemanah
		var chest_t: float = clampf((p.y - 16.5) / 7.5, 0.0, 1.0)
		return lerpf(0.66, 0.78, chest_t)

	var mat_fn: Callable = func(mid: Vector3, part_id: int) -> int:
		if part_id == 0:
			# Sabuk pinggang kulit & kantong kecil pemanah
			if mid.y >= 15.6 and mid.y <= 17.0:
				return 1
			# Selempang quiver diagonal di dada depan & punggung
			if absf((mid.y - 20.5) - mid.x * 1.15) <= 1.05:
				return 1
			# Lipatan kerah mantel bahu
			if mid.y >= 24.2:
				return 1
		if part_id == 2 or part_id == 3:
			# Lis kulit bracer lengan bawah & pergelangan sarung tangan
			if mid.y >= 13.2 and mid.y <= 15.6:
				return 1
		return 0

	mb.add_shell_from_base(pred, inflate_fn, mat_fn)

	# 2. Syal/kerah mantel pengintai melingkari bahu & leher
	var c_segs: int = 16
	var c_rings: Array = []
	for sp_var: Variant in [
		[22.6, 5.65, 4.75, 0],
		[24.4, 5.20, 4.35, 0],
		[26.0, 4.35, 3.75, 1],
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2]); var m: int = int(sp[3])
		var pts: Array = []
		for si: int in range(c_segs):
			var th: float = (float(si) / float(c_segs)) * TAU
			pts.append(Vector3(rx * sin(th), y, -0.25 + rz * cos(th)))
		c_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": m})
	mb.add_loft(c_rings, c_segs, 0, true, true)

	# 3. Pelindung bahu kulit asimetris di bahu kiri (lengan penahan busur) + gesper pinggang
	mb.add_sphere(Vector3(-5.15, 24.0, -0.05), Vector3(2.25, 1.75, 2.20), 2, 0.48, 0, 0.52, 1, 12, 8)
	mb.add_box(Vector3(0.0, 16.3, 4.85), Vector3(1.10, 0.78, 0.48), Basis.IDENTITY, 0, 1)

	# 4. Jubah pengintai ramping mengalir di belakang (ringkas & lincah!)
	var k_segs: int = 16
	var k_rings: Array = []
	for sp_var: Variant in [
		[ 8.2, 4.95, 0.95, -5.0],
		[13.5, 4.80, 0.95, -4.6],
		[19.0, 4.55, 0.90, -4.2],
		[24.4, 4.20, 0.80, -3.5],
	]:
		var sp: Array = sp_var as Array
		var y: float = float(sp[0]); var rx: float = float(sp[1]); var rz: float = float(sp[2]); var zc: float = float(sp[3])
		var pts: Array = []
		for si: int in range(k_segs):
			var th: float = (float(si) / float(k_segs)) * TAU
			var sn: float = sin(th)
			var notch: float = (0.95 * sn * sn) if y < 10.0 else 0.0
			pts.append(Vector3(rx * sn, y + notch, zc + rz * cos(th)))
		k_rings.append({"pts": pts, "b0": 0, "w0": 1.0, "b1": 0, "w1": 0.0, "mat": 0})
	mb.add_loft(k_rings, k_segs, 0, true, true)

	# 5. Quiver (tabung anak panah kulit) melintang diagonal di punggung + 3 ekor bulu panah mencuat di atas bahu kanan!
	var q_axis: Vector3 = Vector3(0.52, 0.85, 0.06).normalized()
	var q_side: Vector3 = Vector3(0.85, -0.52, 0.0).normalized()
	var q_norm: Vector3 = q_side.cross(q_axis).normalized()
	var q_rot: Basis = Basis(q_side, q_axis, q_norm)
	var q_base: Vector3 = Vector3(-1.8, 15.2, -5.25)
	# Tabung kulit quiver
	mb.add_box(q_base + q_rot * Vector3(0.0, 5.2, 0.0), Vector3(1.45, 5.4, 1.35), q_rot, 0, 1)
	# Mulut quiver
	mb.add_box(q_base + q_rot * Vector3(0.0, 10.5, 0.0), Vector3(1.62, 0.65, 1.50), q_rot, 0, 0)
	# 3 batang anak panah + bulu fletching mencuat di atas bahu kanan
	for a_off: Vector2 in [Vector2(-0.55, 0.25), Vector2(0.0, -0.25), Vector2(0.55, 0.20)]:
		var p_shaft: Vector3 = q_base + q_rot * Vector3(a_off.x, 12.2, a_off.y)
		mb.add_box(p_shaft, Vector3(0.28, 1.9, 0.28), q_rot, 0, 1)
		var p_fletch: Vector3 = q_base + q_rot * Vector3(a_off.x, 13.7, a_off.y)
		mb.add_box(p_fletch, Vector3(0.72, 0.95, 0.42), q_rot, 0, 0)

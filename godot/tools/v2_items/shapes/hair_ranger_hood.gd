@tool
extends RefCounted
## Bentuk 3D item `hair_ranger_hood`: Tudung Pengintai Pemanah (kain tudung dominan berlis tepi tipis, ujung runcing di belakang, wajah tetap terlihat).
## Dipanggil tools/bake_modular_layers_v2.gd lewat V2ItemDef.shape_path.

const V2ItemMesh = preload("res://tools/v2_items/v2_item_mesh.gd")


static func build(mb: V2ItemMesh) -> void:
	# 1. Cangkang tudung membungkus kepala & sisi pipi, menyisakan bukaan wajah melengkung di depan
	var pred: Callable = func(mid: Vector3, part_id: int) -> bool:
		if part_id != 1:
			return false
		if mid.y < 27.6:
			return false
		# Bukaan wajah depan agar mata & ekspresi Arka tetap terlihat tajam di bawah naungan tudung
		if mid.z > 1.95 and absf(mid.x) < 3.60 and mid.y >= 28.0 and mid.y <= 34.4:
			return false
		return true

	var inflate_fn: Callable = func(p: Vector3) -> float:
		var crown_t: float = clampf((p.y - 32.0) / 6.0, 0.0, 1.0)
		var inf: float = lerpf(0.92, 1.24, crown_t)
		# Bibiran naungan tudung di atas dahi sedikit maju ke depan (+Z)
		if p.z > 1.4 and p.y >= 34.2:
			inf += 0.36
		if p.z < -1.0:
			inf += 0.28
		return inf

	var mat_fn: Callable = func(mid: Vector3, _part_id: int) -> int:
		# Lis tepi tipis hanya di bibir bukaan depan & kerah bawah (kain tudung utama tetap dominan mat=0!)
		if mid.z > 2.35 and mid.y >= 34.3 and mid.y <= 35.2:
			return 1
		if mid.y <= 28.55:
			return 1
		return 0

	mb.add_shell_from_base(pred, inflate_fn, mat_fn)

	# 2. Ujung runcing tudung pemanah (pointed ranger hood tail) mengalir elegan ke belakang
	mb.cur_sid = mb.alloc_sid()
	var segs: int = 10
	var rings: Array = []
	for sp_var: Variant in [
		[35.4, -3.0, 3.85, 2.95, 0],
		[35.0, -5.6, 2.95, 2.25, 0],
		[33.8, -8.0, 1.85, 1.45, 0],
		[32.2, -9.8, 0.72, 0.65, 1],
	]:
		var sp: Array = sp_var as Array
		var cy: float = float(sp[0]); var cz: float = float(sp[1])
		var rx: float = float(sp[2]); var ry: float = float(sp[3]); var m: int = int(sp[4])
		var pts: Array = []
		for si: int in range(segs):
			var th: float = (float(si) / float(segs)) * TAU
			pts.append(Vector3(rx * cos(th), cy + ry * sin(th), cz))
		rings.append({"pts": pts, "b0": 1, "w0": 0.88, "b1": 0, "w1": 0.12, "mat": m})
	mb.add_loft(rings, segs, 0, true, true)
